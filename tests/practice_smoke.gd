extends SceneTree
## Practice mode end to end on both reference bodies: the item pool (study-card parts,
## unambiguous labels, geometry), every Find it prompt clickable, a session of Find it
## and Name it prompts answered right and wrong through the real click and choice
## paths, saved progress, the summary, and exploration restored exactly on exit with
## nothing saved changed.

const PracticeSession = preload("res://scripts/practice_session.gd")
const PracticeStore = preload("res://scripts/practice_store.gd")

var failures := 0


func check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		failures += 1


func _initialize() -> void:
	call_deferred("run")


## A point on screen where a ray first meets the prompt's item, or (-1, -1).
func point_on(viewer, item: Dictionary) -> Vector2:
	var model = viewer.model
	var camera: Camera3D = viewer.orbit.camera
	for mesh in item.meshes:
		var instance: MeshInstance3D = model.meshes[mesh]
		for local in model.sample_points(mesh, 24):
			var point: Vector3 = instance.global_transform * local
			if camera.is_position_behind(point):
				continue
			var screen := camera.unproject_position(point)
			var hit: Dictionary = model.ray_hit(camera, screen)
			if not hit.is_empty() and item.meshes.has(int(hit.collider.get_meta("mesh_index"))):
				return screen
	return Vector2(-1, -1)


## A point on screen where a ray first meets a solid part outside the item, or (-1, -1).
func point_off(viewer, item: Dictionary) -> Vector2:
	var model = viewer.model
	var size: Vector2 = viewer.viewport.size
	for y in range(8, int(size.y), 8):
		for x in range(8, int(size.x), 8):
			var hit: Dictionary = model.ray_hit(viewer.orbit.camera, Vector2(x, y))
			if not hit.is_empty() and not item.meshes.has(int(hit.collider.get_meta("mesh_index"))):
				return Vector2(x, y)
	return Vector2(-1, -1)


func run() -> void:
	var viewer = load("res://scenes/main.tscn").instantiate()
	root.add_child(viewer)
	if not viewer.has_method("open_practice"):
		push_error("The viewer script did not load")
		quit(1)
		return
	# A desktop-sized window: Find it judges whether a part is big enough to click in pixels.
	root.size = Vector2i(1440, 900)
	await process_frame
	while viewer.loading:
		await process_frame
	var path := "user://practice-smoke-" + Crypto.new().generate_random_bytes(8).hex_encode() + ".json"
	viewer.practice_store.path = path
	viewer.practice_store.persist = true
	for body in ["female", "male"]:
		if viewer.model.body.id != body:
			await viewer.switch_body(body)
		await check_body(viewer, body)
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + ".bak")
	if failures == 0:
		print("PASS practice mode")
	quit(1 if failures else 0)


func check_body(viewer, body: String) -> void:
	var model = viewer.model
	# Start from an explored state: a selection, a camera and a history entry.
	viewer.select_structure(viewer.study_content.structure_id("anatomy.heart", model.structures))
	await process_frame
	var view: Dictionary = viewer.current_view().duplicate(true)
	var saved: Dictionary = model.export_state().duplicate(true)
	var back: Array = viewer.back_views.duplicate(true)
	var panels := [viewer.explorer_panel.visible, viewer.details_panel.visible]

	await viewer.open_practice()
	var session = viewer.practice_session
	check(viewer.practice_active and viewer.practice_panel.visible and viewer.practice_start_button.visible, "%s: Practice opens on its setup" % body)
	check(not viewer.search.visible and not viewer.body_choice.visible and not viewer.anatomy_labels.visible and not viewer.details_panel.visible, "%s: Exploring controls and surface labels are put aside" % body)
	check(session.pool.size() > 200, "%s: The pool holds the study-card parts (%d)" % [body, session.pool.size()])
	var labels := {}
	for item in session.pool:
		var label: String = item.label.to_lower()
		check(not labels.has(label), "%s: Each practice label names one item: %s" % [body, item.label])
		labels[label] = true
		check(not item.meshes.is_empty() and item.meshes.size() <= PracticeSession.MAX_MESHES, "%s: Each item has geometry and is one part: %s" % [body, item.label])
		check(not viewer.study_content.card(item.card).is_empty(), "%s: Each item comes from a study card: %s" % [body, item.label])
	check(not labels.has("body"), "%s: The whole body is not an item" % body)

	# Every part that Find it would ask for can be clicked, and so can something else.
	var finds := 0
	for item in session.pool:
		session.prompts.clear()
		session.prompts.append({"type": "find", "base": item.base, "key": "find:" + item.base, "retry": false})
		session.index = 0
		viewer.show_practice_prompt()
		if session.current().type != "find":
			check(session.current().key == "find:" + item.base, "Fallback keeps the original review key")
			check(viewer.practice_prompt.text == "Name the highlighted part", "%s: A part Find it cannot ask for is named instead: %s" % [body, item.label])
			continue
		finds += 1
		check(point_on(viewer, item).x >= 0, "%s: A part to find can be clicked: %s" % [body, item.label])
		check(point_off(viewer, item).x >= 0, "%s: Something else can be clicked by mistake: %s" % [body, item.label])
	check(finds > 200, "%s: Most parts can be asked as Find it (%d)" % [body, finds])
	await viewer.end_practice()
	await viewer.open_practice()
	check(session.current().is_empty(), "Reopening setup discards the abandoned question")

	viewer.start_practice_session()
	check(session.prompts.size() == 10 and not session.finished(), "%s: A session has 10 prompts" % body)
	var bases := {}
	for prompt in session.prompts:
		bases[prompt.base] = true
	check(bases.size() == 10, "%s: No part is asked twice in a session" % body)

	var seen := {"find_right": 0, "find_wrong": 0, "name_right": 0, "name_wrong": 0}
	var guard := 0
	while not session.finished() and guard < 30:
		guard += 1
		var prompt: Dictionary = session.current()
		var item: Dictionary = session.item(prompt.base)
		check(model.selected_id.is_empty(), "%s: Nothing is selected while a prompt is open" % body)
		if prompt.type == "find":
			check(viewer.practice_prompt.text == "Find: " + item.label, "%s: Find it names its part" % body)
			for mesh in item.meshes:
				check(model.effective_visibility(mesh) == "visible", "%s: The part to find is solid" % body)
			var skin_faded := true
			var other_solid := false
			for mesh in model.meshes:
				if item.meshes.has(mesh) or model.states[mesh].visibility != "visible":
					continue
				if str(model.tissues.get(mesh, "")) == "skin":
					skin_faded = skin_faded and model.effective_visibility(mesh) == "faded"
				elif model.effective_visibility(mesh) == "visible":
					other_solid = true
			check(skin_faded, "%s: The skin over the part is faded" % body)
			check(other_solid, "%s: Other anatomy stays solid, so a wrong click is possible" % body)
			# Alternate right and wrong answers through the real click path.
			var wrong: bool = seen.find_wrong <= seen.find_right and not prompt.retry
			var position: Vector2 = point_off(viewer, item) if wrong else point_on(viewer, item)
			check(viewer.viewport.size.x >= 600, "%s: The test runs at a desktop view size" % body)
			check(viewer.practice_screen_extent(item) >= viewer.PRACTICE_MIN_PIXELS, "%s: A part to find is big enough to click: %s" % [body, item.label])
			check(position.x >= 0, "%s: The part (or another solid part) can be clicked: %s" % [body, item.label])
			if position.x < 0:
				break
			viewer.on_viewport_clicked(position)
			check(viewer.practice_answered, "%s: A click on a solid part answers Find it" % body)
			var correct: bool = session.results.back().correct
			check(correct == not wrong, "%s: The click is judged by the part it hit" % body)
			seen["find_wrong" if wrong else "find_right"] += 1
			check(model.related_ids == item.structures, "%s: The answer is shown in teal" % body)
			if wrong:
				check(not model.selected_id.is_empty() and model.effective_visibility(int(model.structures[model.selected_id].source_node)) != "faded", "%s: The part clicked by mistake stays visible" % body)
				check(viewer.practice_feedback.text.begins_with("That is "), "%s: A wrong click names what was clicked" % body)
		else:
			check(viewer.practice_prompt.text == "Name the highlighted part", "%s: Name it asks for the highlighted part" % body)
			check(model.related_ids == item.structures, "%s: The part to name is tinted" % body)
			var buttons: Array = viewer.practice_choices.get_children()
			check(buttons.size() >= 2 and buttons.size() <= 4, "%s: Name it offers 2-4 choices" % body)
			var offered := {}
			var answer: Button = null
			var distractor: Button = null
			for button in buttons:
				var label: String = button.text.to_lower()
				check(not offered.has(label), "%s: Choices are all different" % body)
				offered[label] = true
				if button.get_meta("practice_base") == prompt.base:
					answer = button
				else:
					distractor = button
			check(answer != null and answer.text == item.label, "%s: The right name is offered" % body)
			check(not viewer.practice_prompt.text.contains(item.label), "%s: The prompt does not give the name away" % body)
			var wrong: bool = seen.name_wrong <= seen.name_right and distractor != null and not prompt.retry
			(distractor if wrong else answer).pressed.emit()
			check(viewer.practice_answered and session.results.back().correct == not wrong, "%s: A choice is judged by its name" % body)
			seen["name_wrong" if wrong else "name_right"] += 1
			check(answer.theme_type_variation == "PrimaryButton", "%s: The right name is marked after answering" % body)
		check(viewer.practice_next_button.visible, "%s: Next appears after an answer" % body)
		var result: Dictionary = session.results.back()
		if not result.retry:
			var entry: Dictionary = viewer.practice_store.items[result.key]
			# Every part in these sessions is new: right or wrong, it goes to box 1, due tomorrow.
			check(int(entry.box) == 1 and result.box == 1 and int(entry.seen) == 1 and int(entry.correct) == (1 if result.correct else 0), "%s: A new part's first answer puts it in box 1" % body)
			check(int(entry.last) == viewer.practice_day and int(entry.due) == viewer.practice_day + 1, "%s: A box-1 part is due tomorrow" % body)
		viewer.practice_next_button.pressed.emit()
		await process_frame
	check(session.finished(), "%s: The session finishes" % body)
	check(seen.find_right + seen.name_right > 0 and seen.find_wrong + seen.name_wrong > 0, "%s: Both right and wrong answers were exercised: %s" % [body, str(seen)])
	var wrong_first: int = session.results.filter(func(r: Dictionary) -> bool: return not r.retry and not r.correct).size()
	check(session.prompts.size() == 10 + wrong_first, "%s: Each wrong first answer comes back once" % body)
	check(viewer.practice_title.text.ends_with("session complete") and "right first time" in viewer.practice_prompt.text, "%s: The summary shows the score" % body)
	if wrong_first > 0:
		check("To revisit:" in viewer.practice_feedback.text, "%s: The summary lists parts to revisit" % body)

	# Progress was saved to the chosen file and reads back.
	var reread := PracticeStore.new()
	reread.path = viewer.practice_store.path
	check(reread.load_progress().is_empty() and reread.items == viewer.practice_store.items and reread.items.size() >= 10, "%s: Progress is saved after each answer" % body)
	check(reread.streak == 1 and reread.last_day == viewer.practice_day, "%s: Today counts as a day practised" % body)

	# Leaving restores exploration exactly.
	await viewer.end_practice()
	await process_frame
	check(not viewer.practice_active and not viewer.practice_panel.visible, "%s: Practice ends" % body)
	check(viewer.search.visible and viewer.body_choice.visible and viewer.practice_button.visible and viewer.anatomy_labels.visible, "%s: Exploring controls return" % body)
	check([viewer.explorer_panel.visible, viewer.details_panel.visible] == panels, "%s: Panels return as they were" % body)
	check(model.practice_meshes.is_empty() and model.related_ids.is_empty(), "%s: No practice tint or mask is left" % body)
	check(viewer.current_view() == view, "%s: The selection and camera are restored" % body)
	check(model.export_state() == saved, "%s: No saved anatomy state changed" % body)
	check(viewer.back_views == back, "%s: Back history is unchanged" % body)

	# Escape also leaves, and clicks no longer answer anything.
	await viewer.open_practice()
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	viewer._unhandled_key_input(escape)
	for frame in 3:
		await process_frame
	check(not viewer.practice_active and viewer.current_view() == view, "%s: Escape ends practice and restores the view" % body)
