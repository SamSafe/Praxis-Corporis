extends SceneTree
## Exercise the new overlays, case answers and pathways on every prepared body.
var failures := 0


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	var viewer = load("res://scenes/main.tscn").instantiate()
	root.add_child(viewer)
	await process_frame
	while viewer.loading:
		await process_frame
	viewer.practice_store.persist = false
	var hub = viewer.practice_hub
	var session = viewer.practice_session
	check(viewer.pack.bodies.size() == 8, "All eight reference assets must be prepared")
	for body in viewer.pack.bodies:
		if viewer.model.body.id != body.id:
			await viewer.switch_body(body.id)
		check(viewer.model.body.id == body.id, "Switch to " + body.id)
		var before: Dictionary = viewer.export_view_state().duplicate(true)
		await viewer.open_practice()
		viewer.practice_deck.select(1)
		hub.map.button_pressed = true
		hub.refresh()
		check(viewer.model.mastery_colors.size() > 1 and session.quiz.decks.atlas.size() > 3, "Map and atlas on " + body.id)
		for deck in [1, 2, 6, 7, 8, 9, 10]:
			viewer.practice_deck.select(deck)
			viewer.show_practice_setup()
			viewer.start_practice_session()
			var prompt: Dictionary = session.current()
			check(not prompt.is_empty() and viewer.model.mastery_colors.is_empty(), "Round starts " + body.id)
			if deck == 6:
				hub.submit_case()
			else:
				viewer.practice_choose(prompt.base)
			check(viewer.practice_answered and not viewer.practice_feedback.text.is_empty(), "Feedback " + body.id)
			await process_frame
		await viewer.end_practice()
		check(viewer.export_view_state() == before, "Restored " + body.id)
		print("Checked ", body.id, " · ", session.quiz.decks.atlas.size(), " atlas prompts")
	quit(1 if failures else 0)
