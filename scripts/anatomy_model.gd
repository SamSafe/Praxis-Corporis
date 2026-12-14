extends Node3D
## One physical mesh state per source node, shared by all ancestor selections.

signal state_changed
signal appearance_changed
signal load_progress(stage: String, fraction: float)

const SourceIndexExtension = preload("res://scripts/source_index_extension.gd")
const ContentBundle = preload("res://scripts/content_bundle.gd")
const PreparedSelection = preload("res://scripts/prepared_selection.gd")
const TissueAppearance = preload("res://scripts/tissue_appearance.gd")
const LOAD_CANCELED := "Reference opening canceled."

var body: Dictionary = {}
var structures: Dictionary = {}
var meshes: Dictionary = {}
var baseline: Dictionary = {}
var baseline_world: Dictionary = {}
var states: Dictionary = {}
var materials: Dictionary = {}
# Rendered materials, one per distinct appearance. Thousands of parts share a few dozen
# appearances; giving each part its own material made the renderer rebind material state
# for every draw, which dominated the complete body's frame time on the CPU.
var shared_materials: Dictionary = {}
var tissues: Dictionary = {} # Mesh index -> illustrative tissue class; display only.
var reveal_selection := true
var reveal_cache_id := "<unset>"
var reveal_cache: Dictionary = {}
# Parts in front of a deep selection from the chosen view, drawn faded while that
# structure stays selected. Display only, like the outer-layer reveal.
var view_reveal_id := ""
var view_reveal: Dictionary = {}
var sight_samples: Dictionary = {} # (mesh index, count) -> local sample points
var colliders: Dictionary = {}
var node_labels: Dictionary = {} # Source node index -> structure label, built on first use.
var selected_id := ""
var isolated_id := ""
var isolated_meshes: Dictionary = {}
# Structures a condition names, tinted apart from the selection. Display only: never saved,
# never in undo history, and cleared with the body.
var related_ids: Array[String] = []
var related_meshes: Dictionary = {}
var mastery_colors: Dictionary = {} # Transient practice overlay, keyed by mesh index.
var selected_meshes: Dictionary = {}
# Practice mode (ADR 0009): while set, visible anatomy outside these meshes is drawn faded
# and becomes click-through. Display only, like the related tint.
var practice_meshes: Dictionary = {}
var undo_stack: Array[Dictionary] = []
var redo_stack: Array[Dictionary] = []
var original_ghosts: Dictionary = {}
var show_original_positions := true
var ghost_material: StandardMaterial3D
var source_scene: Node3D
var load_seconds := 0.0
var loading := false
var load_wait_frames := 0
var resource_operation_intervals_ms: Dictionary = {}
var prepared_selection_batches := 0
var preparing_cache := false # Explicit offline preparation; ordinary launches require compiled picking shapes.
var hash_worker: Thread
var pending_resource_path := ""
var staged_scene: Node3D
var cancel_requested := false
## Nodes of replaced or abandoned scenes, children before parents, freed a few per frame.
var retiring: Array[Node] = []
## Materials of retiring scenes. Their meshes hold the last references; freeing a mesh
## would otherwise release a material before the renderer drops the mesh's instance.
var retiring_materials: Array[Material] = []
var tissue_task := -1 # Worker classifying the incoming body's tissues, or -1.
const RETIRE_BUDGET_USEC := 4000


func _exit_tree() -> void:
	# A worker only reads a file. Join before releasing its owning object.
	if hash_worker != null and hash_worker.is_started():
		hash_worker.wait_to_finish()
	drain_pending_resource()
	finish_tissue_task()
	if is_instance_valid(staged_scene):
		staged_scene.free()
	staged_scene = null
	free_retiring(-1)


func finish_tissue_task() -> void:
	if tissue_task >= 0:
		WorkerThreadPool.wait_for_task_completion(tissue_task)
		tissue_task = -1


## Freeing a whole body (meshes, materials, picking shapes) in one call held the swap
## frame for 115-235 ms. A detached scene is instead freed leaves first, within a
## per-frame budget; nothing references it once it leaves the tree.
func retire(scene: Node) -> void:
	if scene.is_inside_tree():
		scene.get_parent().remove_child(scene)
	var order: Array[Node] = []
	var stack: Array[Node] = [scene]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		order.append(node)
		stack.append_array(node.get_children())
	# `order` lists parents before children; popping from its end frees children first.
	retiring.append_array(order)
	set_process(true)


func free_retiring(budget_usec: int) -> void:
	var started := Time.get_ticks_usec()
	while not retiring.is_empty() and (budget_usec < 0 or Time.get_ticks_usec() - started < budget_usec):
		var node = retiring.pop_back()
		if is_instance_valid(node):
			node.free()
	if retiring.is_empty():
		retiring_materials.clear()


func _process(_delta: float) -> void:
	# Frees never overlap a load's worker-thread resource creation (see load_body).
	if loading:
		return
	free_retiring(RETIRE_BUDGET_USEC)
	if retiring.is_empty():
		set_process(false)


static func source_hash(path: String) -> String:
	return FileAccess.get_sha256(path)


func load_body(record: Dictionary) -> String:
	if loading:
		return "A reference is already loading."
	# A switch right after another finishes freeing the previous body first, so freed
	# geometry never races the worker threads that create the next body's resources.
	free_retiring(-1)
	loading = true
	cancel_requested = false
	var error: String = await prepare_body(record)
	drain_pending_resource()
	finish_tissue_task()
	if is_instance_valid(staged_scene):
		staged_scene.free()
		staged_scene = null
	loading = false
	cancel_requested = false
	return error


func cancel_load() -> void:
	if loading:
		cancel_requested = true


func drain_pending_resource() -> void:
	if not pending_resource_path.is_empty():
		# The engine retains a request until it is collected, including on shutdown.
		ResourceLoader.load_threaded_get(pending_resource_path)
		pending_resource_path = ""


func prepare_body(record: Dictionary) -> String:
	var picking_scale := float(record.get("picking_scale", 1.0))
	if picking_scale not in [1.0, 100.0]:
		return "Unsupported picking coordinate scale in this reference."
	var started := Time.get_ticks_msec()
	resource_operation_intervals_ms.clear()
	prepared_selection_batches = 0
	var wait_frames := 0
	var path := "res://" + str(record.asset_path)
	if not FileAccess.file_exists(path):
		if OS.has_feature("template"):
			return "Anatomy is missing from this build. Re-extract the application together with anatomy.pck."
		return "Anatomy files are missing. Run python3 tools/fetch_assets.py, then reopen the viewer."
	load_progress.emit("Checking source file", -1.0)
	if cancel_requested:
		return LOAD_CANCELED
	hash_worker = Thread.new()
	if hash_worker.start(source_hash.bind(path)) != OK:
		hash_worker = null
		return "Could not start source verification. Try loading the reference again."
	while hash_worker.is_alive():
		await get_tree().process_frame
		wait_frames += 1
	var actual_hash: String = hash_worker.wait_to_finish()
	hash_worker = null
	if cancel_requested:
		return LOAD_CANCELED
	if actual_hash != str(record.sha256):
		if OS.has_feature("template"):
			return "Anatomy differs from the expected reference. Re-extract the complete private build."
		return "The anatomy file differs from the pinned sample. Run the asset verification tool."
	print("Loading ", record.id, " reference")
	var cache_path := ContentBundle.prepared_scene_path(record.id, record.sha256)
	var next_scene: Node3D
	var node_map := {}
	var from_cache := false
	if FileAccess.file_exists(cache_path):
		load_progress.emit("Loading anatomy", 0.0)
		var operation_started := Time.get_ticks_usec()
		var request_error := ResourceLoader.load_threaded_request(cache_path, "PackedScene", false)
		record_resource_operation("request", operation_started)
		if request_error != OK:
			return "Could not start reading prepared anatomy (Godot error %d)." % request_error
		pending_resource_path = cache_path
		var progress := []
		operation_started = Time.get_ticks_usec()
		var resource_status := ResourceLoader.load_threaded_get_status(cache_path, progress)
		record_resource_operation("status", operation_started)
		while resource_status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			load_progress.emit("Loading anatomy", float(progress[0]) if not progress.is_empty() else 0.0)
			await get_tree().process_frame
			wait_frames += 1
			operation_started = Time.get_ticks_usec()
			resource_status = ResourceLoader.load_threaded_get_status(cache_path, progress)
			record_resource_operation("status", operation_started)
		if resource_status != ResourceLoader.THREAD_LOAD_LOADED:
			return LOAD_CANCELED if cancel_requested else "Prepared anatomy could not be read. Re-prepare the source or re-extract the complete private build."
		# This call is nonblocking only after THREAD_LOAD_LOADED.
		operation_started = Time.get_ticks_usec()
		var cached := ResourceLoader.load_threaded_get(cache_path) as PackedScene
		pending_resource_path = ""
		record_resource_operation("collect", operation_started)
		if cancel_requested:
			return LOAD_CANCELED
		load_progress.emit("Preparing view", -1.0)
		await get_tree().process_frame
		wait_frames += 1
		if cancel_requested:
			return LOAD_CANCELED
		if cached:
			operation_started = Time.get_ticks_usec()
			var instance := cached.instantiate()
			record_resource_operation("instantiate", operation_started)
			next_scene = instance as Node3D
			if next_scene == null:
				instance.free()
			elif next_scene.get_meta("source_sha256", "") == record.sha256 and next_scene.get_meta("engine", "") == Engine.get_version_info().string and next_scene.get_meta("prepared_geometry_version", 0) == ContentBundle.PREPARED_GEOMETRY_VERSION:
				staged_scene = next_scene
				operation_started = Time.get_ticks_usec()
				index_cached_nodes(next_scene, node_map)
				record_resource_operation("index", operation_started)
				from_cache = true
			else:
				next_scene.free()
				next_scene = null
	if not from_cache:
		if OS.has_feature("template"):
			return "Prepared anatomy does not match this application version. Re-extract the complete private build."
		# The first development import remains an offline preparation step.
		load_progress.emit("Preparing source geometry — first import may take several minutes", -1.0)
		await get_tree().process_frame
		wait_frames += 1
		if cancel_requested:
			return LOAD_CANCELED
		var extension := SourceIndexExtension.new()
		GLTFDocument.register_gltf_document_extension(extension, true)
		var document := GLTFDocument.new()
		var gltf := GLTFState.new()
		gltf.handle_binary_image_mode = GLTFState.HANDLE_BINARY_IMAGE_MODE_EMBED_AS_UNCOMPRESSED
		var error := document.append_from_file(path, gltf)
		if error != OK:
			GLTFDocument.unregister_gltf_document_extension(extension)
			return "Could not read anatomy file (Godot error %d)." % error
		next_scene = document.generate_scene(gltf) as Node3D
		GLTFDocument.unregister_gltf_document_extension(extension)
		if next_scene:
			staged_scene = next_scene
			index_cached_nodes(next_scene, node_map)
	if next_scene == null:
		return "The anatomy file did not produce a 3D scene."
	load_progress.emit("Checking anatomy", -1.0)
	if cancel_requested:
		return LOAD_CANCELED
	var mapping_error := validate_scene(record, node_map, next_scene)
	if not mapping_error.is_empty():
		next_scene.free()
		staged_scene = null
		return mapping_error
	var next_structures := {}
	for concept in record.structures:
		next_structures[str(concept.id)] = concept
	var root_record: Dictionary = next_structures[str(record.root_id)]
	# Classifying 1,000-2,200 meshes by name took 37-123 ms in the swap frame.
	var next_tissues := {}
	tissue_task = WorkerThreadPool.add_task(TissueAppearance.fill_tissues.bind(next_structures, next_tissues), false, "Classify tissues")
	var anatomy_root: Node = node_map[int(root_record.source_node)]
	# Sampling-site roots are removed only from the staged scene.
	for child in next_scene.get_children():
		if child != anatomy_root:
			child.free()
	var next_materials := {}
	var next_colliders := {}
	var next_shapes := {}
	if not preparing_cache:
		var selection: Dictionary = await load_prepared_selection(record, root_record)
		if selection.has("error"):
			next_scene.free()
			staged_scene = null
			return selection.error
		next_shapes = selection.shapes
		wait_frames += selection.yield_frames
	load_progress.emit("Preparing selection", 0.0)
	var selection_batch_started := Time.get_ticks_usec()
	for index in root_record.mesh_nodes:
		if cancel_requested:
			return LOAD_CANCELED
		var mesh: MeshInstance3D = node_map[int(index)]
		var overrides: Array[StandardMaterial3D] = []
		for surface in mesh.mesh.get_surface_count():
			var source_material := mesh.get_active_material(surface) as StandardMaterial3D
			var material := source_material.duplicate() as StandardMaterial3D if source_material else StandardMaterial3D.new()
			material.roughness = maxf(material.roughness, 0.6)
			overrides.append(material)
		next_materials[int(index)] = overrides
		var collider := mesh.get_node_or_null("InspectionCollider") as StaticBody3D
		if collider == null:
			collider = StaticBody3D.new()
			collider.name = "InspectionCollider"
			collider.collision_layer = 1
			collider.collision_mask = 0
			collider.set_meta("mesh_index", int(index))
			var pieces: Array = [mesh.mesh.create_trimesh_shape()] if preparing_cache else next_shapes[int(index)]
			for piece in pieces:
				var shape := CollisionShape3D.new()
				shape.shape = piece
				if preparing_cache and picking_scale != 1.0:
					# Normalize collision arithmetic for tiny source triangles, then invert the
					# representation transform. Display meshes and source coordinates stay exact.
					var faces: PackedVector3Array = shape.shape.get_faces()
					shape.shape.set_faces(Transform3D(Basis.from_scale(Vector3.ONE * picking_scale), Vector3.ZERO) * faces)
				shape.scale = Vector3.ONE / picking_scale
				collider.add_child(shape)
			mesh.add_child(collider)
		next_colliders[int(index)] = collider
		# Bound work between yields; one mesh remains an indivisible geometry operation.
		if Time.get_ticks_usec() - selection_batch_started >= 8000 or next_materials.size() % 40 == 0:
			load_progress.emit("Preparing selection", float(next_materials.size()) / root_record.mesh_nodes.size())
			await get_tree().process_frame
			wait_frames += 1
			selection_batch_started = Time.get_ticks_usec()
	# No fallible mapping or preparation step remains before replacing the old scene.
	load_progress.emit("Opening reference", -1.0)
	if cancel_requested:
		return LOAD_CANCELED
	clear_body()
	body = record
	source_scene = next_scene
	staged_scene = null
	add_child(source_scene)
	structures = next_structures
	materials = next_materials
	finish_tissue_task()
	tissues = next_tissues
	colliders = next_colliders
	for index in root_record.mesh_nodes:
		var mesh: MeshInstance3D = node_map[int(index)]
		meshes[int(index)] = mesh
		baseline[int(index)] = mesh.transform
		baseline_world[int(index)] = mesh.global_transform
		states[int(index)] = {"visibility": "visible", "offset": Vector3.ZERO}
	if not from_cache:
		source_scene.set_meta("source_sha256", record.sha256)
		source_scene.set_meta("engine", Engine.get_version_info().string)
		source_scene.set_meta("prepared_geometry_version", ContentBundle.PREPARED_GEOMETRY_VERSION)
		assign_cache_owners(source_scene)
		var packed := PackedScene.new()
		if packed.pack(source_scene) == OK:
			var cache_error := ResourceSaver.save(packed, cache_path)
			if cache_error != OK:
				push_warning("Could not save the local geometry cache; next load will import again.")
	load_seconds = (Time.get_ticks_msec() - started) / 1000.0
	load_wait_frames = wait_frames
	print("Prepared %d meshes in %.2fs; %d frames while loading" % [meshes.size(), load_seconds, wait_frames])
	state_changed.emit()
	return ""


func record_resource_operation(operation: String, started_usec: int) -> void:
	# Measures time inside each call, including synchronization; not isolated CPU/GPU cost.
	if not resource_operation_intervals_ms.has(operation):
		resource_operation_intervals_ms[operation] = []
	resource_operation_intervals_ms[operation].append((Time.get_ticks_usec() - started_usec) / 1000.0)


func load_prepared_selection(record: Dictionary, root_record: Dictionary) -> Dictionary:
	var count := ContentBundle.selection_batch_count(record.id, record.sha256)
	if count == 0 or count > root_record.mesh_nodes.size():
		return {"error": "Prepared picking shapes are missing or incompatible. Re-extract the complete private build or run the source preparation tool."}
	var expected := {}
	for index in root_record.mesh_nodes:
		expected[int(index)] = true
	var shapes := {}
	var piece_totals := {}
	var yield_frames := 0
	for batch_index in count:
		if cancel_requested:
			return {"error": LOAD_CANCELED}
		load_progress.emit("Loading selection", float(batch_index) / count)
		var path := ContentBundle.selection_batch_path(record.id, record.sha256, batch_index)
		if not FileAccess.file_exists(path):
			return {"error": "Prepared picking shapes are missing. Re-extract the complete private build or run the source preparation tool."}
		var started := Time.get_ticks_usec()
		var error := ResourceLoader.load_threaded_request(path, "Resource", false)
		record_resource_operation("request", started)
		if error != OK:
			return {"error": "Could not read prepared picking shapes. Re-extract the complete private build or run the source preparation tool."}
		pending_resource_path = path
		var status := ResourceLoader.THREAD_LOAD_IN_PROGRESS
		while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			# Yield before each poll so queued shape initialization is spread across groups.
			await get_tree().process_frame
			yield_frames += 1
			started = Time.get_ticks_usec()
			status = ResourceLoader.load_threaded_get_status(path)
			record_resource_operation("status", started)
		if status != ResourceLoader.THREAD_LOAD_LOADED:
			return {"error": LOAD_CANCELED if cancel_requested else "Prepared picking shapes could not be read. Re-extract the complete private build or run the source preparation tool."}
		started = Time.get_ticks_usec()
		var batch := ResourceLoader.load_threaded_get(path) as PreparedSelection
		pending_resource_path = ""
		record_resource_operation("collect", started)
		if cancel_requested:
			return {"error": LOAD_CANCELED}
		if batch == null or batch.source_sha256 != record.sha256 or batch.engine != Engine.get_version_info().string or batch.mesh_nodes.is_empty() or batch.mesh_nodes.size() != batch.shapes.size() or batch.piece_counts.size() != batch.mesh_nodes.size():
			return {"error": "Prepared picking shapes do not match the source reference."}
		if batch.coordinate_scale != float(record.get("picking_scale", 1.0)):
			return {"error": "Prepared picking coordinates do not match this reference. Re-prepare the source or re-extract the complete build."}
		for i in batch.mesh_nodes.size():
			var index: int = batch.mesh_nodes[i]
			var total: int = batch.piece_counts[i]
			if not expected.has(index) or not batch.shapes[i] is ConcavePolygonShape3D or total < 1 or piece_totals.get(index, total) != total or shapes.get(index, []).size() >= total:
				return {"error": "Prepared picking shapes do not match the source mesh catalogue."}
			piece_totals[index] = total
			if not shapes.has(index):
				shapes[index] = []
			shapes[index].append(batch.shapes[i])
		prepared_selection_batches += 1
	if shapes.size() != expected.size():
		return {"error": "Prepared picking shapes omit source meshes."}
	for index in shapes:
		if shapes[index].size() != piece_totals[index]:
			return {"error": "Prepared picking shapes omit pieces of a source mesh."}
	return {"shapes": shapes, "yield_frames": yield_frames}


func validate_scene(record: Dictionary, mapping: Dictionary, scene: Node3D) -> String:
	var root_record := {}
	for concept in record.structures:
		if not mapping.has(int(concept.source_node)):
			return "The catalogue does not match imported node %d (%s)." % [concept.source_node, concept.source_name]
		if concept.id == record.root_id:
			root_record = concept
	if root_record.is_empty():
		return "The catalogue does not declare its anatomy root."
	var anatomy_root: Node = mapping[int(root_record.source_node)]
	if anatomy_root.get_parent() != scene:
		return "The declared anatomy root is outside the expected source hierarchy."
	for concept in record.structures:
		var source_node: Node = mapping[int(concept.source_node)]
		if source_node != anatomy_root and not anatomy_root.is_ancestor_of(source_node):
			return "A catalogue structure is outside the anatomy root."
		for index in concept.mesh_nodes:
			var mesh := mapping.get(int(index)) as MeshInstance3D
			if mesh == null or mesh.mesh == null or not root_record.mesh_nodes.has(index):
				return "A declared mesh is missing from the imported anatomy."
			if mesh != anatomy_root and not anatomy_root.is_ancestor_of(mesh):
				return "A declared mesh is outside the anatomy root."
	return ""


func index_cached_nodes(node: Node, mapping: Dictionary) -> void:
	if node.has_meta("source_index"):
		mapping[int(node.get_meta("source_index"))] = node
	for child in node.get_children():
		index_cached_nodes(child, mapping)


func assign_cache_owners(node: Node) -> void:
	for child in node.get_children():
		if child.name == "InspectionCollider":
			# Runtime picking shapes are rebuilt in batches instead of loaded as one resource burst.
			child.owner = null
			for shape in child.get_children():
				shape.owner = null
		else:
			child.owner = source_scene
			assign_cache_owners(child)


func clear_body() -> void:
	if is_instance_valid(source_scene):
		retiring_materials.append_array(shared_materials.values())
		for overrides in materials.values():
			retiring_materials.append_array(overrides)
		retire(source_scene)
	source_scene = null
	structures.clear()
	node_labels.clear()
	meshes.clear()
	baseline.clear()
	baseline_world.clear()
	states.clear()
	materials.clear()
	shared_materials.clear()
	tissues.clear()
	reveal_cache_id = "<unset>"
	reveal_cache.clear()
	view_reveal_id = ""
	view_reveal.clear()
	sight_samples.clear()
	colliders.clear()
	undo_stack.clear()
	redo_stack.clear()
	for ghost in original_ghosts.values():
		ghost.free()
	original_ghosts.clear()
	selected_id = ""
	isolated_id = ""
	isolated_meshes.clear()
	related_ids.clear()
	related_meshes.clear()
	mastery_colors.clear()
	selected_meshes.clear()
	practice_meshes.clear()
	body = {}
	appearance_changed.emit()


func bounds_for(id: String) -> AABB:
	var bounds := AABB()
	var first := true
	if not structures.has(id):
		return bounds
	for index in structures[id].mesh_nodes:
		var mesh: MeshInstance3D = meshes[int(index)]
		var box: AABB = mesh.global_transform * mesh.get_aabb()
		bounds = box if first else bounds.merge(box)
		first = false
	return bounds


func select(id: String) -> void:
	selected_id = id if structures.has(id) else ""
	selected_meshes.clear()
	if not selected_id.is_empty():
		for index in structures[selected_id].mesh_nodes:
			selected_meshes[int(index)] = true
	if view_reveal_id != selected_id:
		view_reveal_id = ""
		view_reveal.clear()
	refresh_appearance()
	state_changed.emit()


func set_isolation(id: String) -> bool:
	if not id.is_empty() and (not structures.has(id) or structures[id].mesh_nodes.is_empty()):
		return false
	isolated_id = id
	isolated_meshes.clear()
	if not id.is_empty():
		for index in structures[id].mesh_nodes:
			isolated_meshes[int(index)] = true
	refresh_appearance()
	state_changed.emit()
	return true


## Keep these meshes solid and fade all other visible anatomy (empty clears the mask).
func set_practice_mask(indices: Dictionary) -> void:
	practice_meshes = indices.duplicate()
	reveal_cache_id = "<unset>"
	refresh_appearance()


## Tint these structures as related to the selection (empty clears the tint); all other
## visible anatomy is drawn faded around them.
func set_related(ids: Array[String]) -> void:
	related_ids.clear()
	related_meshes.clear()
	for id in ids:
		if structures.has(id):
			related_ids.append(id)
			for index in structures[id].mesh_nodes:
				related_meshes[int(index)] = true
	reveal_cache_id = "<unset>"
	refresh_appearance()


func effective_visibility(index: int) -> String:
	# A temporary view mask reveals a supplied selection without editing inspection
	# states. Baseline geometry, saved displacements and undo history are untouched.
	if not isolated_id.is_empty():
		return "visible" if isolated_meshes.has(index) else "hidden"
	# Practice keeps one kind of tissue solid; the rest is faded, click-through context.
	if not practice_meshes.is_empty() and states[index].visibility == "visible" and not practice_meshes.has(index) and not related_meshes.has(index) and not selected_meshes.has(index):
		return "faded"
	# While a condition's structures are tinted, everything else is drawn faded as context.
	# The selection stays solid beside them.
	if not related_meshes.is_empty() and states[index].visibility == "visible" and not related_meshes.has(index) and not selected_meshes.has(index):
		return "faded"
	# While a part is selected, the layers in front of it are drawn faded (and so
	# become click-through) so it can be seen: the skin and breasts for any internal
	# part, and also muscle, bone, ligament and cartilage when the selection is an organ,
	# vessel or nerve.
	# Display only: stored states, saved views and undo history are unchanged.
	if reveal_selection and states[index].visibility == "visible" and (revealed_layers().has(index)
			or (view_reveal_id == selected_id and view_reveal.has(index))):
		return "faded"
	return states[index].visibility


const OUTER_LAYERS := ["skin", "muscle", "bone", "ligament", "cartilage"]
# Covering layers that fade for any selection beneath them, structural or not.
const SURFACE_LAYERS := ["skin", "breast"]


## Meshes drawn faded to reveal the current selection, cached per selection.
func revealed_layers() -> Dictionary:
	if reveal_cache_id == selected_id:
		return reveal_cache
	reveal_cache_id = selected_id
	reveal_cache = {}
	if (selected_id.is_empty() or not structures.has(selected_id)) and related_meshes.is_empty():
		return reveal_cache
	var selected := {}
	var structural := false
	if structures.has(selected_id):
		for index in structures[selected_id].mesh_nodes:
			selected[int(index)] = true
			if tissues.get(int(index), "") in OUTER_LAYERS:
				structural = true
	var selected_tissue: String = tissues.get(int(structures[selected_id].mesh_nodes[0]) if structures.has(selected_id) and not structures[selected_id].mesh_nodes.is_empty() else -1, "")
	if not related_meshes.is_empty():
		# A condition's structures: outer layers stay only when every one is itself an
		# outer layer (a muscle or bone condition); otherwise they fade like for an organ.
		structural = true
		for index in related_meshes:
			selected[index] = true
		for index in selected:
			if not tissues.get(index, "") in OUTER_LAYERS:
				structural = false
		selected_tissue = ""
	if selected_tissue == "skin":
		return reveal_cache
	for index in tissues:
		var tissue: String = tissues[index]
		if selected.has(index) or not meshes.has(index):
			continue
		# A part of the breast keeps the rest of the breast around it; only the skin fades.
		if tissue == "breast" and selected_tissue == "breast":
			continue
		if tissue in SURFACE_LAYERS or (not structural and tissue in OUTER_LAYERS):
			reveal_cache[index] = true
	return reveal_cache


func refresh_appearance() -> void:
	var highlighted := {}
	if structures.has(selected_id):
		for index in structures[selected_id].mesh_nodes:
			highlighted[int(index)] = true
	for index in meshes:
		var mesh: MeshInstance3D = meshes[index]
		var visibility := effective_visibility(index)
		mesh.visible = visibility != "hidden"
		# Faded anatomy is intentionally click-through, to reach structures behind it.
		colliders[index].collision_layer = 1 if visibility == "visible" else 0
		mesh.transform = baseline[index]
		mesh.position += states[index].offset
		var is_highlighted := highlighted.has(index)
		var is_related := not is_highlighted and related_meshes.has(index)
		for surface in mesh.mesh.get_surface_count():
			var material: StandardMaterial3D = materials[index][surface]
			var original := mesh.mesh.surface_get_material(surface) as StandardMaterial3D
			var tissue: String = tissues.get(index, "")
			material.albedo_color = TissueAppearance.base_color(tissue, original.albedo_color if original else Color(0.7, 0.65, 0.6))
			TissueAppearance.apply_finish(material, tissue)
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if visibility == "faded" else BaseMaterial3D.TRANSPARENCY_DISABLED
			material.albedo_color.a = 0.14 if visibility == "faded" else 1.0
			# Faded layers stack many times over (hundreds of see-through muscles and bones in
			# front of a selected organ), so per-pixel lighting on them dominated the frame.
			# At 14% opacity, lighting at the vertices looks the same and costs far less.
			material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX if visibility == "faded" else BaseMaterial3D.SHADING_MODE_PER_PIXEL
			material.emission_enabled = is_highlighted or is_related
			if not mastery_colors.is_empty():
				var tone: Color = mastery_colors.get(index, Color("53657b"))
				material.albedo_color = Color(tone.r, tone.g, tone.b, material.albedo_color.a)
				material.emission_enabled = true
				material.emission = tone * 0.25
			elif is_related:
				# Structures a condition names: a cool tint, distinct from the warm selection.
				var cool := material.albedo_color.lerp(Color(0.3, 0.78, 0.74), 0.6)
				material.albedo_color = Color(cool.r, cool.g, cool.b, material.albedo_color.a)
				material.emission = Color(0.02, 0.13, 0.12)
				material.rim_enabled = true
				material.rim = 0.5
				material.rim_tint = 0.2
			if is_highlighted:
				# Tint rather than repaint, so the selected part keeps its shading and tissue cue.
				var tint := material.albedo_color.lerp(Color(1.0, 0.66, 0.3), 0.42)
				material.albedo_color = Color(tint.r, tint.g, tint.b, material.albedo_color.a)
				material.emission = Color(0.2, 0.085, 0.015)
				material.rim_enabled = true
				material.rim = 0.65
				material.rim_tint = 0.15
			mesh.set_surface_override_material(surface, shared_material(material))
		refresh_original_ghost(index)
	appearance_changed.emit()


## The rendered material for a part's configured appearance. Parts that look the same
## draw with the same material; a cached material is never changed after it is made.
func shared_material(material: StandardMaterial3D) -> StandardMaterial3D:
	var key := [material.albedo_color, material.albedo_texture, material.vertex_color_use_as_albedo,
		material.roughness, material.metallic, material.metallic_specular, material.rim_enabled,
		material.rim, material.rim_tint, material.transparency, material.shading_mode,
		material.emission_enabled, material.emission, material.cull_mode, material.normal_enabled,
		material.normal_texture]
	if not shared_materials.has(key):
		shared_materials[key] = material.duplicate()
	return shared_materials[key]


func refresh_original_ghost(index: int) -> void:
	var show: bool = show_original_positions and states[index].offset != Vector3.ZERO and effective_visibility(index) != "hidden"
	if show and not original_ghosts.has(index):
		if ghost_material == null:
			ghost_material = StandardMaterial3D.new()
			ghost_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			ghost_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			ghost_material.albedo_color = Color(0.24, 0.76, 0.84, 0.18)
		var ghost := MeshInstance3D.new()
		ghost.name = "OriginalPosition_%d" % index
		ghost.mesh = meshes[index].mesh
		ghost.material_override = ghost_material
		ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# No collision or source index: an inspection overlay is never anatomy to pick.
		add_child(ghost)
		ghost.global_transform = baseline_world[index]
		original_ghosts[index] = ghost
	if original_ghosts.has(index):
		original_ghosts[index].visible = show


func checkpoint() -> void:
	redo_stack.clear()
	undo_stack.append(states.duplicate(true))
	if undo_stack.size() > 40:
		undo_stack.pop_front()


func set_visibility(id: String, visibility: String) -> void:
	if not structures.has(id) or visibility not in ["visible", "hidden", "faded"]:
		return
	var changed := false
	for index in structures[id].mesh_nodes:
		if states[int(index)].visibility != visibility:
			changed = true
			break
	if not changed:
		return
	checkpoint()
	for index in structures[id].mesh_nodes:
		states[int(index)].visibility = visibility
	refresh_appearance()
	state_changed.emit()


func offset_selection(delta: Vector3, record_history: bool = false) -> bool:
	if not structures.has(selected_id) or not delta.is_finite():
		return false
	var offsets := {}
	for index in structures[selected_id].mesh_nodes:
		var key := int(index)
		var next: Vector3 = (states[key].offset + delta).clamp(Vector3.ONE * -10.0, Vector3.ONE * 10.0)
		if next != states[key].offset:
			offsets[key] = next
	if offsets.is_empty():
		return false
	if record_history:
		checkpoint()
	for index in offsets:
		states[index].offset = offsets[index]
	refresh_appearance()
	state_changed.emit()
	return true


func restore(id: String = "anatomy.body") -> void:
	if not structures.has(id):
		return
	var changed := false
	for index in structures[id].mesh_nodes:
		var state: Dictionary = states[int(index)]
		if state.visibility != "visible" or state.offset != Vector3.ZERO:
			changed = true
			break
	if not changed:
		return
	checkpoint()
	for index in structures[id].mesh_nodes:
		states[int(index)] = {"visibility": "visible", "offset": Vector3.ZERO}
	refresh_appearance()
	state_changed.emit()


func undo() -> void:
	if undo_stack.is_empty():
		return
	redo_stack.append(states.duplicate(true))
	states = undo_stack.pop_back()
	refresh_appearance()
	state_changed.emit()


func redo() -> void:
	if redo_stack.is_empty():
		return
	undo_stack.append(states.duplicate(true))
	states = redo_stack.pop_back()
	refresh_appearance()
	state_changed.emit()


func pick(camera: Camera3D, position: Vector2) -> String:
	var hit := ray_hit(camera, position)
	if hit.is_empty():
		return ""
	var index: int = hit.collider.get_meta("mesh_index")
	for id in structures:
		if int(structures[id].source_node) == index:
			return id
	return ""


## The label of what a viewer at `eye` mostly sees in front of structure `id`, or "" when
## it is in sight (see `sight`). Hidden and faded anatomy is click-through, so it never
## counts as covering.
func covering(id: String, eye: Vector3) -> String:
	var view := sight(id, eye)
	if float(view.seen) >= IN_SIGHT or view.blockers.is_empty():
		return ""
	return label_for_node(most_crossed(view.blockers))


## The mesh most sample rays crossed (see `sight`).
func most_crossed(blockers: Dictionary) -> int:
	var most := -1
	for index in blockers:
		if most < 0 or int(blockers[index]) > int(blockers[most]):
			most = int(index)
	return most


## Share of sample rays that must reach a structure first for it to count as in sight.
const IN_SIGHT := 0.3
const SIGHT_SAMPLES := 24


## How much of structure `id` an eye at `eye` sees. Rays go to up to 24 points on its own
## surfaces (spread over up to eight of its meshes); `seen` is the share whose first hit is
## the structure itself, and `blockers` (mesh index -> ray count) the opaque parts crossed
## by the others before they reach it. A ray that never meets the structure (one that
## slips through a gap between neighbouring parts) proves nothing and is not counted.
## Returns {seen: 1.0, blockers: {}} when no ray can be checked. With `give_up` set, it
## stops once more than that many parts are in front and returns {seen: 0.0, pruned: true}.
func sight(id: String, eye: Vector3, samples: int = SIGHT_SAMPLES, give_up: int = -1) -> Dictionary:
	var result := {"seen": 1.0, "blockers": {}}
	if not structures.has(id) or structures[id].mesh_nodes.is_empty():
		return result
	var own := {}
	var shown: Array[int] = []
	for index in structures[id].mesh_nodes:
		own[int(index)] = true
		if meshes[int(index)].visible and shown.size() < 8:
			shown.append(int(index))
	if shown.is_empty():
		return result
	var space := get_world_3d().direct_space_state
	var per_mesh := ceili(float(samples) / shown.size())
	var reached := 0
	var clear := 0
	var blockers := {}
	for index in shown:
		var mesh: MeshInstance3D = meshes[index]
		for local in sample_points(index, per_mesh):
			var point: Vector3 = mesh.global_transform * local
			# A long segment, as for picking: the engine rejects hits when triangle size times
			# segment length is tiny, so short rays miss millimetre-scale source triangles.
			var query := PhysicsRayQueryParameters3D.create(eye, eye + (point - eye).normalized() * 30.0, 1)
			var limit := eye.distance_to(point) + 0.003
			var crossed := {}
			var arrived := false
			for step in 32:
				var hit := space.intersect_ray(query)
				if hit.is_empty() or eye.distance_to(hit.position) > limit:
					break
				var hit_index := int(hit.collider.get_meta("mesh_index"))
				if own.has(hit_index):
					arrived = true
					break
				crossed[hit_index] = true
				if give_up >= 0 and crossed.size() > give_up:
					arrived = true # Blocked enough already: count it without walking further.
					break
				query.exclude = query.exclude + [hit.rid]
			if not arrived:
				continue
			reached += 1
			if crossed.is_empty():
				clear += 1
			for blocker in crossed:
				blockers[blocker] = int(blockers.get(blocker, 0)) + 1
			if give_up >= 0 and blockers.size() > give_up:
				return {"seen": 0.0, "blockers": blockers, "pruned": true}
	if reached > 0:
		result.seen = float(clear) / reached
		result.blockers = blockers
	result.reached = reached
	return result


## Up to `count` vertices spread over a mesh's first surface (local space), cached.
func sample_points(index: int, count: int) -> PackedVector3Array:
	var key := Vector2i(index, count)
	if sight_samples.has(key):
		return sight_samples[key]
	var points := PackedVector3Array()
	var mesh: Mesh = meshes[index].mesh
	if mesh and mesh.get_surface_count() > 0:
		var vertices: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var step := maxf(float(vertices.size()) / count, 1.0)
		var at := step * 0.5
		while int(at) < vertices.size() and points.size() < count:
			points.append(vertices[int(at)])
			at += step
	if points.is_empty():
		points.append(meshes[index].get_aabb().get_center())
	sight_samples[key] = points
	return points


## Fade `blockers` in front of the selected structure `id` (display only).
func set_view_reveal(id: String, blockers: Dictionary) -> void:
	if id != selected_id and not id.is_empty():
		return
	view_reveal_id = id if not blockers.is_empty() else ""
	view_reveal = blockers.duplicate() if not blockers.is_empty() else {}
	refresh_appearance()


func label_for_node(index: int) -> String:
	if node_labels.is_empty():
		for key in structures:
			node_labels[int(structures[key].source_node)] = str(structures[key].label)
	return str(node_labels.get(index, "other anatomy"))


func ray_hit(camera: Camera3D, position: Vector2) -> Dictionary:
	var origin := camera.project_ray_origin(position)
	var normal := camera.project_ray_normal(position)
	# A cut-away view moves the near plane forward: start the ray at that plane, so
	# picking and labels reach the anatomy the cut exposes, not what it removed.
	if camera.near > 0.0021:
		origin += normal * (camera.near / maxf(normal.dot(-camera.global_basis.z), 0.05))
	var query := PhysicsRayQueryParameters3D.create(origin, origin + normal * 30.0, 1)
	return get_world_3d().direct_space_state.intersect_ray(query)


func export_state() -> Dictionary:
	var changes := {}
	for id in structures:
		var index := int(structures[id].source_node)
		if not states.has(index):
			continue
		var state: Dictionary = states[index]
		var offset: Vector3 = state.offset
		if state.visibility != "visible" or offset != Vector3.ZERO:
			changes[id] = {"visibility": state.visibility, "offset": [offset.x, offset.y, offset.z]}
	return changes


func apply_saved_state(changes: Dictionary) -> String:
	# Validate every change first; a malformed file must not partly alter the body.
	var validation := validate_saved_changes(changes, body)
	if not validation.is_empty():
		return validation
	var next := states.duplicate(true)
	for index in next:
		next[index] = {"visibility": "visible", "offset": Vector3.ZERO}
	for id in changes:
		var index := int(structures[id].source_node)
		var change: Dictionary = changes[id]
		var offset: Array = change.offset
		next[index] = {"visibility": change.visibility, "offset": Vector3(float(offset[0]), float(offset[1]), float(offset[2]))}
	if next == states:
		return ""
	checkpoint()
	states = next
	refresh_appearance()
	state_changed.emit()
	return ""


func validate_saved_changes(changes: Dictionary, reference: Dictionary) -> String:
	var available := {}
	for structure in reference.structures:
		available[str(structure.id)] = structure
	for id in changes:
		if not available.has(id):
			return "Saved view refers to anatomy missing from this sample pack."
		var structure: Dictionary = available[id]
		if not structure.mesh_nodes.has(structure.source_node) or not changes[id] is Dictionary:
			return "Saved view contains an invalid mesh state."
		var change: Dictionary = changes[id]
		var offset = change.get("offset")
		if change.get("visibility") not in ["visible", "hidden", "faded"] or not offset is Array or offset.size() != 3:
			return "Saved view contains an invalid visibility or displacement."
		for coordinate in offset:
			if not (coordinate is float or coordinate is int) or not is_finite(float(coordinate)) or absf(float(coordinate)) > 10.0:
				return "Saved displacement is outside the supported inspection range."
	return ""
