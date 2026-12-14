extends SceneTree
## Rendered screenshots of Practice mode: setup, Find it before and after a wrong click,
## Name it before and after an answer, and the session summary. Progress goes to a
## throwaway file. Usage (needs a display):
##   godot --path . --script tests/capture_practice.gd -- <output-dir>

var output := ""
var viewer


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	output = args[0] if not args.is_empty() else OS.get_user_data_dir().path_join("practice-captures")
	DirAccess.make_dir_recursive_absolute(output)
	call_deferred("capture")


func save_image(name: String) -> void:
	for i in 30:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output.path_join(name + ".png"))
	print("Screenshot: ", output.path_join(name + ".png"))


## A point where a ray meets a solid part outside the item, nearest the view's middle.
func point_off(item: Dictionary) -> Vector2:
	var size: Vector2 = viewer.viewport.size
	var best := Vector2(-1, -1)
	for y in range(8, int(size.y), 8):
		for x in range(8, int(size.x), 8):
			var hit: Dictionary = viewer.model.ray_hit(viewer.orbit.camera, Vector2(x, y))
			if not hit.is_empty() and not item.meshes.has(int(hit.collider.get_meta("mesh_index"))):
				if best.x < 0 or Vector2(x, y).distance_to(size / 2) < best.distance_to(size / 2):
					best = Vector2(x, y)
	return best


func answer_current(right: bool) -> void:
	var session = viewer.practice_session
	var prompt: Dictionary = session.current()
	if prompt.type == "name":
		for button in viewer.practice_choices.get_children():
			if (button.get_meta("practice_base") == prompt.base) == right:
				button.pressed.emit()
				return
	else:
		var item: Dictionary = session.item(prompt.base)
		if right:
			viewer.practice_answer(true, "")
		else:
			viewer.on_viewport_clicked(point_off(item))


func capture() -> void:
	viewer = load("res://scenes/main.tscn").instantiate()
	root.add_child(viewer)
	await process_frame
	while viewer.loading:
		await process_frame
	if viewer.model.body.id != "female":
		await viewer.switch_body("female")
	viewer.practice_store.path = "user://practice-capture-" + Crypto.new().generate_random_bytes(8).hex_encode() + ".json"
	viewer.practice_store.persist = true
	viewer.practice_session.rng.seed = 11
	await viewer.open_practice()
	await save_image("01-setup")
	viewer.start_practice_session()
	var session = viewer.practice_session
	var found_find := false
	var found_name := false
	while not session.finished():
		var prompt: Dictionary = session.current()
		if prompt.type == "find" and not found_find:
			found_find = true
			await save_image("02-find")
			answer_current(false)
			await save_image("03-find-wrong")
		elif prompt.type == "name" and not found_name:
			found_name = true
			await save_image("04-name")
			answer_current(false)
			await save_image("05-name-answered")
		else:
			answer_current(true)
		viewer.practice_next()
		await process_frame
	await save_image("06-summary")
	viewer.practice_badges.button_pressed = true
	viewer.toggle_practice_badges()
	await save_image("06-badges")
	viewer.practice_badges.button_pressed = false
	var hub = viewer.practice_hub
	hub.map.button_pressed = true
	hub.refresh()
	await save_image("06-mastery")
	hub.show_history()
	await save_image("06-history")
	for deck in [1, 2, 3, 4, 6, 7, 8, 9, 10]:
		viewer.practice_deck.select(deck)
		viewer.show_practice_setup()
		viewer.start_practice_session()
		await save_image("06-quiz-" + str(deck))
		if deck == 6:
			hub.submit_case()
		else:
			viewer.practice_choose(session.current().base)
		await save_image("06-answer-" + str(deck))
	viewer.practice_deck.select(2)
	hub.level.select(2)
	hub.mode.select(2)
	viewer.show_practice_setup()
	viewer.start_practice_session()
	await save_image("06-exam")
	await viewer.end_practice()
	await save_image("07-restored")
	DirAccess.remove_absolute(viewer.practice_store.path)
	DirAccess.remove_absolute(viewer.practice_store.path + ".bak")
	quit()
