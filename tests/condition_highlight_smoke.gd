extends SceneTree
## Show affected anatomy tints exactly the structures a condition names in this body,
## selects its focus and frames them, fades what covers them, saves nothing, and clears
## with an unrelated selection, Clear, a view change or a body change.

var failures := 0


func check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		failures += 1


func _initialize() -> void:
	call_deferred("run")


func button(dialog: Window, text: String) -> Button:
	for child in dialog.find_children("*", "Button", true, false):
		if child is Button and child.text == text:
			return child
	return null


func run() -> void:
	var viewer = load("res://scenes/main.tscn").instantiate()
	root.add_child(viewer)
	await process_frame
	while viewer.loading:
		await process_frame
	if viewer.model.body.id != "female":
		await viewer.switch_body("female")
	var content = viewer.study_content
	var model = viewer.model
	var structures: Dictionary = model.structures

	# The listed structures come from the condition's explicit lists only.
	var ids: Array[String] = content.condition_structures("condition.aortic-stenosis", structures)
	var valve: String = content.structure_id("anatomy.heart.valve.aortic", structures)
	check(not ids.is_empty() and ids[0] == valve, "Aortic stenosis lists its focus, the aortic valve, first")
	check(ids.has(content.structure_id("anatomy.heart", structures)), "It also lists the heart it shows on")
	for id in ids:
		check(not structures[id].mesh_nodes.is_empty(), "Every listed structure has geometry: " + id)
	check(content.condition_structures("condition.missing", structures).is_empty(), "An unknown condition lists nothing")
	# Both collateral ligaments of each knee, from the MCL and LCL cards.
	var ligaments: Array[String] = content.condition_structures("condition.collateral-ligament-injury", structures)
	var expected: Array[String] = content.structure_ids("anatomy.mcl", structures) + content.structure_ids("anatomy.lcl", structures)
	check(ligaments.size() == expected.size() and expected.all(func(id): return ligaments.has(id)), "Collateral ligament injury lists every mapped MCL and LCL")

	# The dialog offers the action and opening it changes nothing.
	var saved: Dictionary = model.export_state().duplicate(true)
	var dialog: Window = viewer.show_condition("condition.aortic-stenosis")
	await process_frame
	check(dialog != null and button(dialog, "Show affected anatomy") != null, "The condition dialog offers Show affected anatomy")
	check(model.related_ids.is_empty() and not viewer.related_banner.visible, "Opening the dialog tints nothing")
	dialog.custom_action.emit("affected")
	await process_frame
	check(model.related_ids == ids, "The tint covers exactly the condition's structures")
	check(model.selected_id == valve and model.isolated_id.is_empty(), "Its focus is selected and nothing is isolated")
	check(viewer.related_banner.visible and "Aortic stenosis" in viewer.related_note.text and "not depicted" in viewer.related_note.text, "A banner names the condition and the limits")
	check(model.export_state() == saved, "Showing affected anatomy changes no saved anatomy state")
	check(not viewer.current_view().has("related"), "The tint is not part of the saved view")
	# Tinted meshes draw differently from plain ones and layers in front fade.
	var heart_mesh := int(structures[content.structure_id("anatomy.heart", structures)].mesh_nodes[0])
	check(model.related_meshes.has(heart_mesh) and model.meshes[heart_mesh].get_surface_override_material(0).emission_enabled, "Tinted parts are drawn with the related tint")
	var faded := 0
	for index in model.meshes:
		if model.effective_visibility(index) == "faded":
			faded += 1
	check(faded > 0, "Layers covering the heart fade")
	# Covering layers never fade a tinted part (a tinted wall in front of the selected
	# focus may still fade, as for any covered selection).
	var layers: Dictionary = model.revealed_layers()
	for index in model.related_meshes:
		check(not layers.has(index), "No tinted part fades as a covering layer")
	# The camera frames all the tinted structures.
	var bounds: AABB = model.bounds_for(ids[0])
	for id in ids:
		bounds = bounds.merge(model.bounds_for(id))
	check(viewer.orbit.target.distance_to(bounds.get_center()) < 0.01, "The camera centres on the tinted structures")

	# Selecting a tinted structure keeps the tint; an unrelated one clears it.
	viewer.select_structure(ids[-1])
	check(model.related_ids == ids, "Selecting a tinted structure keeps the tint")
	var liver: String = content.structure_id("anatomy.liver", structures)
	viewer.select_structure(liver)
	check(model.related_ids.is_empty() and not viewer.related_banner.visible, "Selecting unrelated anatomy clears the tint")
	# Clear and Whole body clear it.
	check(viewer.show_affected_anatomy("condition.aortic-stenosis"), "Showing again works")
	viewer.related_clear.pressed.emit()
	check(model.related_ids.is_empty() and not viewer.related_banner.visible and model.selected_id == valve, "Clear removes the tint and keeps the selection")
	viewer.show_affected_anatomy("condition.aortic-stenosis")
	viewer.whole_body()
	check(model.related_ids.is_empty(), "Whole body clears the tint")
	# Inspect alone replaces it.
	viewer.show_affected_anatomy("condition.aortic-stenosis")
	viewer.inspect_alone()
	check(model.related_ids.is_empty() and model.isolated_id == valve, "Inspect alone clears the tint")
	viewer.return_to_context()
	# A body change clears it.
	viewer.show_affected_anatomy("condition.aortic-stenosis")
	await viewer.switch_body("male")
	check(model.related_ids.is_empty() and viewer.related_condition.is_empty() and not viewer.related_banner.visible, "Changing body clears the tint")
	check(not viewer.show_affected_anatomy("condition.endometriosis"), "A condition this body does not offer shows nothing")
	print("Condition highlight failures: ", failures)
	quit(0 if failures == 0 else 1)
