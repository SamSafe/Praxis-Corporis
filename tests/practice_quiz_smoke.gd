extends SceneTree

const Quiz = preload("res://scripts/practice_quiz.gd")
const Schedule = preload("res://scripts/practice_schedule.gd")
var failures := 0


class Catalogue extends Node3D:
	var body: Dictionary
	var structures := {}


func check_catalogues() -> void:
	var bodies: Array = []
	for file in ["sample_pack", "spinal_studies", "bodyparts3d_bone_study", "bodyparts3d_complete_body"]:
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/" + file + ".json"))
		bodies.append_array(data.get("bodies", [data]))
	var total := 0
	for body in bodies:
		var catalogue := Catalogue.new()
		catalogue.body = body
		for record in body.structures:
			catalogue.structures[record.id] = record
		var bank := Quiz.new()
		bank.build_atlas(catalogue)
		check(bank.decks.atlas.size() >= 4, "Atlas available on " + body.id)
		total += bank.decks.atlas.size()
		catalogue.free()
	print("Atlas questions across ", bodies.size(), " catalogues: ", total)


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	check_catalogues()
	var viewer = load("res://scenes/main.tscn").instantiate()
	root.add_child(viewer)
	root.size = Vector2i(1280, 800)
	await process_frame
	while viewer.loading:
		await process_frame
	viewer.practice_store.persist = false
	await viewer.open_practice()
	var session = viewer.practice_session
	var quiz = session.quiz
	var data: Dictionary = viewer.study_content.data
	check(quiz.decks.card.size() == data.cards.size(), "Every card has a quiz")
	check(quiz.decks.condition.size() == data.conditions.size(), "Every condition has a quiz")
	check(quiz.decks.route.size() == 18, "Every route edge has a quiz")
	check(quiz.decks.atlas.size() > 50, "Atlas has distinct labels")
	session.rng.seed = 47
	for base in quiz.records:
		var choices: Array = quiz.options(base, session.rng)
		var labels := {}
		check(choices.size() == 4 and choices.has(base), "Four options including the answer " + base)
		for choice in choices:
			var label: String = quiz.records[choice].label
			check(not labels.has(label) and not label.is_empty(), "Unique labels " + base)
			labels[label] = true
			check(choice == base or label not in quiz.records[base].excluded, "No alternate correct route " + base)
		check(not quiz.question(base).is_empty(), "Nonempty question " + base)
	viewer.practice_length.select(0)
	for deck in range(1, Quiz.DECKS.size()):
		viewer.practice_deck.select(deck)
		viewer.show_practice_setup()
		viewer.start_practice_session()
		check(session.prompts.size() == 5, "Length applied")
		if Quiz.KINDS[deck] == "mixed":
			var kinds: Array = session.prompts.map(func(p: Dictionary): return p.type)
			check("route" in kinds and "condition" in kinds and "card" in kinds, "All topics in a fresh mix")
		var attempts := 0
		while not session.finished() and attempts < 7:
			var prompt: Dictionary = session.current()
			var buttons: Array = viewer.practice_choices.get_children()
			for button in buttons:
				if (button.get_meta("practice_base") == prompt.base) == (attempts > 0):
					button.pressed.emit()
					break
			check(viewer.practice_answered, "Choice answered")
			viewer.practice_next()
			attempts += 1
			await process_frame
		check(attempts == 6 and session.score == 4, "One retry without extra score")
	var items: Dictionary = viewer.practice_store.items
	var day := Schedule.today()
	var stats := Quiz.progress(items, day)
	check(stats.xp == 200 and "First steps" in stats.badges, "XP and badges survive rounds")
	viewer.practice_due.button_pressed = true
	check(viewer.practice_start_button.disabled, "Caught up")
	var due_key: String = session.prompts[0].key
	items[due_key].due = day
	viewer.show_practice_setup()
	viewer.start_practice_session()
	check(session.prompts.size() == 1 and session.current().key == due_key, "Due only")
	await viewer.end_practice()
	print("Quiz bank: ", quiz.decks.mixed.size(), " text, ", quiz.decks.atlas.size(), " atlas")
	quit(1 if failures else 0)
