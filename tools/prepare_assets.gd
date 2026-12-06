extends SceneTree
## Prepare source geometry once; normal launches reuse the local compiled scenes.

const AnatomyModel = preload("res://scripts/anatomy_model.gd")
const ContentBundle = preload("res://scripts/content_bundle.gd")
const PreparedSelection = preload("res://scripts/prepared_selection.gd")


func _initialize() -> void:
	call_deferred("prepare")


func prepare() -> void:
	var catalogue := ContentBundle.catalogue()
	var model := AnatomyModel.new()
	root.add_child(model)
	for body in catalogue.bodies:
		# Migrate a pinned local cache without repeating the expensive raw GLB import.
		var cache_error := migrate_geometry_cache(body, model)
		if not cache_error.is_empty():
			push_error(cache_error)
			model.free()
			quit(1)
			return
		var existing := ContentBundle.prepared_files(body.id, body.sha256)
		model.preparing_cache = existing.is_empty()
		var manifest_path := ContentBundle.selection_manifest_path(body.id, body.sha256)
		if FileAccess.file_exists(manifest_path):
			var manifest = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
			if not manifest is Dictionary or manifest.get("coordinate_scale", 1.0) != float(body.get("picking_scale", 1.0)):
				model.preparing_cache = true
		for path in existing:
			if not FileAccess.file_exists(path):
				model.preparing_cache = true
		var error: String = await model.load_body(body)
		if not error.is_empty():
			push_error(error)
			model.free()
			quit(1)
			return
		if model.preparing_cache:
			error = save_selection_batches(body, model)
			if not error.is_empty():
				push_error(error)
				model.free()
				quit(1)
				return
		print("Prepared ", body.id, ": ", model.meshes.size(), " meshes in %.2fs" % model.load_seconds)
		await process_frame
	model.clear_body()
	model.free()
	quit()


func migrate_geometry_cache(record: Dictionary, model: Node3D) -> String:
	var target := ContentBundle.prepared_scene_path(record.id, record.sha256)
	var legacy := "res://assets/prepared/%s-%s.scn" % [record.id, str(record.sha256).left(12)]
	if FileAccess.file_exists(target) or not FileAccess.file_exists(legacy):
		return ""
	if FileAccess.get_sha256("res://" + str(record.asset_path)) != record.sha256:
		return "Pinned source differs while preparing geometry: " + str(record.id)
	var packed := ResourceLoader.load(legacy, "PackedScene") as PackedScene
	if packed == null:
		return "Could not read the prior local cache: " + legacy
	var instance := packed.instantiate()
	var scene := instance as Node3D
	if scene == null:
		instance.free()
		return "The prior cache is not a 3D scene."
	if scene.get_meta("source_sha256", "") != record.sha256 or scene.get_meta("engine", "") != Engine.get_version_info().string:
		scene.free()
		return "" # A fresh source import will create the current cache.
	var mapping := {}
	model.index_cached_nodes(scene, mapping)
	var error: String = model.validate_scene(record, mapping, scene)
	if not error.is_empty():
		scene.free()
		return error
	for node in mapping.values():
		if node is MeshInstance3D:
			var collider: Node = node.get_node_or_null("InspectionCollider")
			if collider != null:
				collider.free()
	scene.set_meta("prepared_geometry_version", ContentBundle.PREPARED_GEOMETRY_VERSION)
	var geometry := PackedScene.new()
	var save_error := geometry.pack(scene)
	if save_error == OK:
		save_error = ResourceSaver.save(geometry, target)
	scene.free()
	if save_error != OK:
		return "Could not prepare geometry-only cache (Godot error %d)." % save_error
	print("Prepared geometry-only cache: ", record.id)
	return ""


## Largest picking piece; a larger source mesh is split so one shape never stalls a frame.
const PIECE_TRIANGLES := 40000
const TRIANGLE_BUDGET := 80000
const MESH_LIMIT := 32


func write_selection_batch(record: Dictionary, nodes: Array[int], shapes: Array[Shape3D], pieces: Array[int], index: int) -> Error:
	var batch := PreparedSelection.new()
	batch.source_sha256 = record.sha256
	batch.engine = Engine.get_version_info().string
	batch.mesh_nodes = PackedInt32Array(nodes)
	batch.shapes = shapes.duplicate()
	batch.piece_counts = PackedInt32Array(pieces)
	batch.coordinate_scale = float(record.get("picking_scale", 1.0))
	return ResourceSaver.save(batch, ContentBundle.selection_batch_path(record.id, record.sha256, index))


## Split one picking shape into whole-triangle pieces of at most PIECE_TRIANGLES, in source order.
static func split_shape(shape: ConcavePolygonShape3D) -> Array[ConcavePolygonShape3D]:
	var faces := shape.get_faces()
	var triangles := faces.size() / 3
	var pieces: Array[ConcavePolygonShape3D] = [shape]
	if triangles <= PIECE_TRIANGLES:
		return pieces
	pieces.clear()
	var count := ceili(float(triangles) / PIECE_TRIANGLES)
	var size := ceili(float(triangles) / count)
	for start in range(0, triangles, size):
		var piece := ConcavePolygonShape3D.new()
		piece.backface_collision = shape.backface_collision
		piece.set_faces(faces.slice(start * 3, mini(start + size, triangles) * 3))
		pieces.append(piece)
	return pieces


func save_selection_batches(record: Dictionary, model: Node3D) -> String:
	var nodes: Array[int] = []
	var shapes: Array[Shape3D] = []
	var pieces: Array[int] = []
	var triangles := 0
	var batch_count := 0
	for index in model.meshes:
		var collision: CollisionShape3D = model.colliders[index].get_child(0)
		var split := split_shape(collision.shape as ConcavePolygonShape3D)
		for piece in split:
			var count := piece.get_faces().size() / 3
			if not nodes.is_empty() and (triangles + count > TRIANGLE_BUDGET or nodes.size() >= MESH_LIMIT):
				if write_selection_batch(record, nodes, shapes, pieces, batch_count) != OK:
					return "Could not save prepared picking shapes."
				batch_count += 1
				nodes.clear()
				shapes.clear()
				pieces.clear()
				triangles = 0
			nodes.append(int(index))
			shapes.append(piece)
			pieces.append(split.size())
			triangles += count
	if not nodes.is_empty():
		if write_selection_batch(record, nodes, shapes, pieces, batch_count) != OK:
			return "Could not save prepared picking shapes."
		batch_count += 1
	var manifest := {"schema_version": ContentBundle.SELECTION_SCHEMA, "reference_id": record.id, "source_sha256": record.sha256,
		"engine": Engine.get_version_info().string, "batch_count": batch_count,
		"coordinate_scale": float(record.get("picking_scale", 1.0)),
		"triangle_budget": TRIANGLE_BUDGET, "mesh_limit": MESH_LIMIT, "piece_triangles": PIECE_TRIANGLES,
		"limits": "Source meshes over the piece size are split into whole-triangle pieces in source order; no geometry is simplified."}
	var path := ContentBundle.selection_manifest_path(record.id, record.sha256)
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return "Could not write the prepared picking manifest."
	file.store_string(JSON.stringify(manifest, "\t", true, true))
	file.close()
	if DirAccess.rename_absolute(path + ".tmp", path) != OK:
		return "Could not replace the prepared picking manifest."
	print("Prepared picking groups: ", record.id, " / ", batch_count)
	return ""
