extends SceneTree

const InformationDialog = preload("res://scripts/information_dialog.gd")

var viewer
var hub
var session
var failures := 0


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _initialize() -> void:
	call_deferred("run")


func start(deck: int, mode: int = 0, level: int = 1) -> void:
	viewer.practice_deck.select(deck)
	hub.mode.select(mode)
	hub.level.select(level)
	viewer.show_practice_setup()
	viewer.start_practice_session()


func select_correct() -> void:
	var prompt: Dictionary = session.current()
	for child in viewer.practice_choices.get_children():
		if child.get_meta("practice_base", "") == prompt.base:
			child.pressed.emit()
			return
	check(false, "Missing correct option " + str(prompt))


func run() -> void:
	viewer = load("res://scenes/main.tscn").instantiate()
	root.add_child(viewer)
	root.size = Vector2i(1280, 800)
	await process_frame
	while viewer.loading:
		await process_frame
	viewer.practice_store.persist = false
	var state: Dictionary = viewer.export_view_state().duplicate(true)
	await viewer.open_practice()
	hub = viewer.practice_hub
	session = viewer.practice_session
	var rules = session.learning
	var day: int = hub.Schedule.today()
	check(rules.system_by_card.size() == viewer.study_content.data.cards.size(), "All cards indexed")
	check(rules.systems.size() == 11 and rules.case_ids.size() == 282, "All systems and clinical cases")
	check(rules.matches("kneecap", "Patella") and rules.matches("patela", "Patella"), "Alias and typo accepted")
	check(not rules.matches("right lung", "Left lung") and not rules.matches("T2", "T3") and not rules.matches("MCL", "ACL"), "Distinct structures rejected")
	check(not rules.matches("knee", "Collateral ligament injury (knee)") and not rules.matches("ilium", "Ileum"), "A location or a different structure is not an alias")
	check(rules.matches("COPD", "Chronic obstructive pulmonary disease (COPD)"), "Acronyms are accepted")
	check(rules.challenge(4, day, 1).size() == 11 and rules.challenge(3, day, 1) == rules.challenge(3, day, 5), "Weekly coverage and stable daily challenge")
	check(rules.trace("heart", false) != rules.trace("heart", true), "Left and right circulation differ")
	viewer.practice_length.select(0)
	hub.system.select(1)
	start(2, 0, 0)
	check(viewer.practice_choices.get_child_count() == 2, "Beginner choices")
	for prompt in session.prompts:
		check(rules.system_for(prompt.key) == hub.system.text, "System selection")
	var missed: String = session.current().key
	viewer.practice_answer(false, "Test")
	viewer.practice_next()
	while not session.finished():
		select_correct()
		viewer.practice_next()
	check(hub.store.history.size() == 1, "Round saved")
	start(2, 1)
	check(session.prompts.size() == 1 and session.current().key == missed, "Weak spots target misses")
	select_correct()
	viewer.practice_next()
	hub.system.select(0)
	start(2, 2, 2)
	var field: LineEdit = viewer.practice_choices.get_child(0)
	field.text = session.item(session.current().base).label
	field.text_submitted.emit(field.text)
	check(session.index == 1 and session.score == 1 and "score" not in viewer.practice_title.text and viewer.practice_feedback.text.is_empty(), "Exam hides score and feedback")
	hub.deadline = 1
	hub._process(0)
	check("1 of 5" in viewer.practice_prompt.text and "Unanswered" in viewer.practice_feedback.text and hub.deadline == 0, "Timed exam ends")
	hub.mode.select(0)
	viewer.practice_deck.select(4)
	viewer.show_practice_setup()
	var branch := "route:route|heart-lung|pulmonary-trunk|left-artery"
	viewer.start_practice_session([branch] as Array[String])
	check("left lung branch" in viewer.practice_prompt.text, "Typed branch is explicit")
	field = viewer.practice_choices.get_child(0)
	field.text = "Right pulmonary artery"
	field.text_submitted.emit(field.text)
	check(session.score == 0 and session.current().key == branch, "Wrong branch cannot change the scheduled item")
	start(6)
	var targets: Array = rules.content.conditions[session.current().base].related_anatomy
	for child in viewer.practice_choices.get_children():
		if child.has_meta("card"):
			child.button_pressed = child.get_meta("card") in targets
	hub.submit_case()
	check(session.score == 1 and "Reference anatomy" in viewer.practice_feedback.text, "Case exact set and anatomy feedback")
	viewer.practice_next()
	hub.submit_case()
	check("Missed" in viewer.practice_feedback.text, "Partial selection shows misses")
	start(10)
	check("study case" in viewer.practice_prompt.text and viewer.practice_choices.get_child_count() == 4, "Clinical vignette")
	select_correct()
	check("Normal function" in viewer.practice_feedback.text, "Clinical comparison")
	hub.compare.pressed.emit()
	var comparison_seen := false
	for child in viewer.get_children():
		if child is InformationDialog and "anatomy comparison" in child.title:
			comparison_seen = "REFERENCE ANATOMY" in child.message and "https://" in child.message
			child.hide()
			child.queue_free()
	check(comparison_seen, "Comparison gives reference anatomy and source links")
	for topic in [7, 8, 9]:
		start(topic)
		var length: int = session.prompts.size()
		check(length >= 6 and "What follows" in viewer.practice_prompt.text, "Guided pathway")
		for i in length:
			select_correct()
			viewer.practice_next()
		check(session.finished() and session.score == length, "Complete trace")
	for challenge in [3, 4, 5]:
		start(2, challenge)
		for i in session.prompts.size():
			select_correct()
			viewer.practice_next()
		check("medal earned" in viewer.practice_feedback.text, "Medal earned")
	viewer.practice_badges.button_pressed = true
	viewer.toggle_practice_badges()
	check(viewer.practice_gallery.get_child_count() == 10, "Ten illustrated medals")
	hub.show_history()
	check("best" in hub.details.text, "Best scores")
	hub.map.button_pressed = true
	hub.refresh()
	check(viewer.model.mastery_colors.size() > 100 and "Study card mastery" in hub.details.text, "Map overlay")
	hub.studied.button_pressed = true
	check(not viewer.model.practice_meshes.is_empty(), "Attempted-only overlay")
	await viewer.end_practice()
	check(viewer.model.mastery_colors.is_empty() and viewer.export_view_state() == state, "Map leaves no view edits")
	print("Learning checks: ", failures, " failures")
	quit(1 if failures else 0)
