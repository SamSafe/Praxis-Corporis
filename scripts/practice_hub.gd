extends Node
## Practice-specific controls and session presentation, owned by the viewer.
const Learning = preload("res://scripts/practice_learning.gd")
const Quiz = preload("res://scripts/practice_quiz.gd")
const Schedule = preload("res://scripts/practice_schedule.gd")
const Accessibility = preload("res://scripts/ui_accessibility.gd")
const KINDS := ["", "atlas", "card", "condition", "route", "mixed", "case", "heart", "vision", "motor", "vignette"]
var viewer
var session
var store
var rules
var mode: OptionButton
var level: OptionButton
var system: OptionButton
var branch: OptionButton
var tools: HFlowContainer
var map: Button
var studied: CheckBox
var compare: Button
var details: Label
var clock_label: Label
var deadline := 0
var started := 0
var topic := ""
var round_mode := ""
var answer_log: Array[String] = []


func selector(parent: Control, title: String, options: Array) -> OptionButton:
	var menu := OptionButton.new()
	for option in options:
		menu.add_item(option)
	menu.tooltip_text = title
	Accessibility.describe(menu, title)
	parent.add_child(menu)
	menu.item_selected.connect(func(_index: int): refresh())
	return menu


func build(host, layout: Control, top: Control) -> void:
	viewer = host
	session = viewer.practice_session
	store = viewer.practice_store
	rules = session.learning
	clock_label = viewer.make_label("", 16, viewer.UI_ACCENT)
	top.add_child(clock_label)
	clock_label.hide()
	var row: Control = viewer.practice_setup
	mode = selector(row, "Round type", Learning.MODES)
	level = selector(row, "Difficulty", Learning.LEVELS)
	level.select(1)
	system = selector(row, "Study system", ["All systems"] + rules.systems.keys())
	branch = selector(row, "Circulation branch", ["Left lung", "Right lung"])
	tools = HFlowContainer.new()
	tools.add_theme_constant_override("h_separation", 8)
	layout.add_child(tools)
	map = viewer.make_button("Mastery map", refresh, tools)
	map.toggle_mode = true
	studied = CheckBox.new()
	studied.text = "Attempted only"
	studied.toggled.connect(func(_on: bool): show_map())
	tools.add_child(studied)
	viewer.make_button("History", show_history, tools)
	viewer.make_button("Export progress", file_dialog.bind(false), tools)
	viewer.make_button("Import progress", file_dialog.bind(true), tools)
	viewer.make_button("Restore backup", confirm_replace.bind(store.path + ".bak", true), tools)
	details = viewer.make_label("", 14, viewer.UI_BODY)
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(details)
	details.hide()


func refresh() -> void:
	if viewer.practice_active and viewer.practice_setup.visible:
		viewer.show_practice_setup(store.notice)


func deck() -> String:
	return KINDS[viewer.practice_deck.selected]


func tracing() -> bool:
	return deck() in ["heart", "vision", "motor"] and mode.selected < 3


func selected_system() -> String:
	return system.text if system.visible and system.selected > 0 else ""


func configure() -> void:
	stop_clock()
	compare.hide()
	details.hide()
	tools.show()
	var challenge := mode.selected >= 3
	var labels := ["Beginner · 2 distractors", "Standard · 3 distractors", "Advanced · 4 distractors"] if deck() == "case" and not challenge else Learning.LEVELS
	for i in labels.size():
		level.set_item_text(i, labels[i])
	viewer.practice_deck.visible = not challenge
	viewer.practice_length.visible = not challenge and not tracing()
	viewer.practice_due.visible = not challenge and not tracing()
	system.visible = not challenge and deck() in ["", "card", "condition", "mixed", "case", "vignette"]
	branch.visible = not challenge and deck() == "heart"
	viewer.practice_find_check.visible = not challenge and deck().is_empty()
	viewer.practice_name_check.visible = viewer.practice_find_check.visible
	if tracing() and mode.selected == 1:
		mode.select(0)
	mode.set_item_disabled(1, tracing())
	show_map()


func candidates(day: int) -> Array[String]:
	if mode.selected >= 3:
		var xp: int = Quiz.progress(store.items, day).xp
		return rules.challenge(mode.selected, day, 1 + int(xp / 100))
	if tracing():
		return rules.trace(deck(), branch.selected == 1)
	var keys: Array[String]
	if deck() in ["case", "vignette"]:
		if deck() == "case":
			keys = rules.case_ids.duplicate()
		else:
			for id in rules.vignettes:
				if session.by_base.has("vignette|" + id):
					keys.append("vignette:vignette|" + id)
		if viewer.practice_due.button_pressed:
			keys = keys.filter(func(k): return store.items.has(k) and Schedule.is_due(store.items[k], day))
	else:
		keys = session.candidates_for(viewer.practice_types(), deck(), store.items, day, viewer.practice_due.button_pressed)
	return rules.filter(keys, store.items, selected_system(), mode.selected == 1)


func hint() -> String:
	match mode.selected:
		1: return "Revisit past misses, ranked by error rate and review level."
		2: return "Timed exam · 30 seconds per question in one shared timer. Results appear at the end. Unanswered questions count toward the total."
		3: return "Daily challenge · five systems, five questions. Score 80% to earn the daily medal."
		4: return "Weekly challenge · one card from each system. New set every Monday. Score 80% for gold."
		5: return "Milestone · a cross-system test that grows with your level. Score 80% for a medal."
	match deck():
		"case": return "Linked anatomy · read the draft summary and select all anatomy explicitly linked in Study."
		"vignette": return "Clinical cases · match a fictional vignette to the best study topic. For learning only."
		"heart": return "Trace a full circuit through the selected lung, starting at the vena cava."
		"vision", "motor": return rules.paths[deck()].scope
		_: return ""


func start(day: int, direct: Array[String]) -> bool:
	var keys := candidates(day) if direct.is_empty() else direct
	if keys.is_empty():
		return false
	var fixed := tracing() or mode.selected >= 3
	var count: int = keys.size() if fixed else viewer.practice_length.get_selected_id()
	session.exam = mode.selected == 2
	session.start(store.items, viewer.practice_types(), day, count, deck(), false, keys, fixed or mode.selected == 1)
	topic = mode.text if mode.selected >= 3 else viewer.practice_deck.text
	if not direct.is_empty():
		topic = "Map review"
	if not selected_system().is_empty():
		topic += " · " + selected_system()
	if deck() == "heart" and tracing():
		topic += " · " + branch.text
	round_mode = mode.text + " · " + level.text.get_slice(" · ", 0)
	tools.hide()
	details.hide()
	clear_map()
	answer_log.clear()
	started = Time.get_ticks_msec()
	if session.exam:
		deadline = started + session.prompts.size() * 30000
		clock_label.show()
		_process(0)
	return true


func stop_clock() -> void:
	deadline = 0
	clock_label.hide()


func _process(_delta: float) -> void:
	if deadline == 0:
		return
	var left := ceili((deadline - Time.get_ticks_msec()) / 1000.0)
	if left <= 0:
		stop_clock()
		session.index = session.prompts.size()
		viewer.show_practice_summary()
	else:
		clock_label.text = "%d:%02d" % [int(left / 60), left % 60]


func clear_map() -> void:
	map.set_pressed_no_signal(false)
	studied.hide()
	if not viewer.model.mastery_colors.is_empty():
		viewer.model.mastery_colors.clear()
		viewer.model.set_practice_mask({})


func show_map() -> void:
	if not map.button_pressed:
		clear_map()
		return
	var colors: Dictionary = rules.map_colors(session, store.items, selected_system())
	studied.show()
	viewer.model.mastery_colors = colors
	var solid := {}
	for mesh in colors:
		if mesh == -1:
			continue
		if studied.button_pressed:
			if colors[mesh] != Learning.PALETTE[0]:
				solid[mesh] = true
		elif viewer.model.tissues.get(mesh) != "skin" or selected_system() == "Integumentary":
			solid[mesh] = true
	if solid.is_empty():
		solid[-1] = true
	viewer.model.set_practice_mask(solid)
	var scores: Dictionary = rules.system_scores(store.items)
	var lines: Array[String] = []
	for key in scores:
		lines.append("%s %.1f%%" % [key, scores[key]])
	details.text = "Best level per part · grey unseen   /   orange 1–2   /   blue 3–4   /   green 5. Click a solid part to practise it.\nStudy card mastery · " + "   ·   ".join(lines)
	if solid.has(-1):
		details.text = "No mapped parts match this filter on this reference.\n" + details.text
	details.show()


func pick(position: Vector2) -> void:
	var hit: Dictionary = viewer.model.ray_hit(viewer.orbit.camera, position)
	if hit.is_empty():
		return
	var mesh: int = hit.collider.get_meta("mesh_index")
	if not viewer.model.mastery_colors.has(mesh):
		return
	var key := ""
	if rules.atlas_by_mesh.has(mesh):
		key = "atlas:" + str(rules.atlas_by_mesh[mesh])
	elif rules.mesh_cards.has(mesh):
		key = "card:card|" + str(rules.mesh_cards[mesh])
	if key.is_empty():
		return
	mode.select(0)
	configure()
	viewer.start_practice_session([key] as Array[String])


func complete(day: int) -> String:
	stop_clock()
	compare.hide()
	viewer.practice_meter.value = viewer.practice_meter.max_value
	tools.show()
	var total: int = session.prompts.filter(func(p): return not p.retry).size()
	var elapsed := clampi(int((Time.get_ticks_msec() - started) / 1000), 0, 31536000)
	var summary := {"day": day, "topic": topic, "mode": round_mode, "score": session.score, "total": total, "seconds": elapsed}
	var best := -1
	for row in store.history:
		if row.topic == topic and row.mode == round_mode and row.total == total:
			best = maxi(best, row.score)
	store.history.append(summary)
	if store.history.size() > store.HISTORY_LIMIT:
		store.history.pop_front()
	var error: String = store.save()
	var lines: Array[String] = []
	if error != "":
		lines.append(error)
	if session.score > best:
		lines.append("Personal best · %d/%d in %d s" % [session.score, total, elapsed])
	if mode.selected >= 3 and session.score * 5 >= total * 4:
		lines.append("Challenge medal earned · " + mode.text)
	if session.exam:
		for i in range(answer_log.size(), total):
			var prompt: Dictionary = session.prompts[i]
			var answer: String = session.item(prompt.base).label
			if prompt.type == "case":
				var names: Array[String] = []
				for card in rules.content.conditions[prompt.base].related_anatomy:
					names.append(session.item("card|" + card).label)
				answer += " · " + ", ".join(names)
			answer_log.append("%d. Unanswered · %s" % [i + 1, answer])
		lines.append_array(answer_log)
	return "\n".join(lines)


func show_history() -> void:
	if details.visible and not map.button_pressed:
		details.hide()
		return
	clear_map()
	var lines: Array[String] = ["Recent sessions · " + str(store.history.size()) + " saved"]
	var best := {}
	for row in store.history:
		var key := "%s · %s · %d" % [row.topic, row.mode, row.total]
		best[key] = maxi(best.get(key, 0), row.score)
	for i in range(store.history.size() - 1, maxi(-1, store.history.size() - 11), -1):
		var row: Dictionary = store.history[i]
		var key := "%s · %s · %d" % [row.topic, row.mode, row.total]
		lines.append("%s   %s   %s   %d/%d   %d s   ·   best %d/%d" % [Time.get_date_string_from_unix_time(int(row.day) * 86400), row.topic, row.mode, row.score, row.total, row.seconds, best[key], row.total])
	details.text = "\n".join(lines)
	details.show()


func show_comparison() -> void:
	var prompt: Dictionary = session.current()
	if not viewer.practice_answered or session.exam or prompt.is_empty():
		return
	var id: String = prompt.base if prompt.type == "case" else prompt.base.get_slice("|", 1)
	var condition: Dictionary = viewer.study_content.condition(id)
	if condition.is_empty():
		return
	var sections: Array[String] = ["REFERENCE ANATOMY"]
	var sources: Array = condition.source_ids.duplicate()
	for card in condition.related_anatomy:
		var record: Dictionary = viewer.study_content.card(card)
		sections.append("%s\n%s\n%s" % [session.item("card|" + card).label, record.overview, record.function])
		for source in record.source_ids:
			if source not in sources:
				sources.append(source)
	sections.append("CONDITION\n" + condition.summary + "\n" + condition.location)
	sections.append("REFERENCE LOCATION ONLY\n" + condition.not_depicted)
	sections.append("DRAFT · HUMAN REVIEW PENDING")
	for source in sources:
		var entry: Dictionary = rules.content.sources[source]
		sections.append(entry.title + "\n" + entry.url)
	var dialog := preload("res://scripts/information_dialog.gd").new()
	dialog.theme = viewer.theme
	dialog.title = condition.title + " · anatomy comparison"
	dialog.message = "\n\n".join(sections)
	viewer.add_child(dialog)
	viewer.scale_text(dialog)
	dialog.open(Vector2i(780, 560))


func file_dialog(importing: bool) -> void:
	var dialog := FileDialog.new()
	dialog.title = "Import practice progress" if importing else "Export practice progress"
	dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE if importing else FileDialog.FILE_MODE_SAVE_FILE
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.use_native_dialog = true
	dialog.add_filter("*.json", "Practice progress", "application/json")
	dialog.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	if not importing:
		dialog.current_file = "Practice-" + Time.get_date_string_from_system() + ".json"
	dialog.file_selected.connect(func(path: String):
		if importing:
			confirm_replace(path)
		else:
			var error: String = store.export_progress(path)
			viewer.practice_feedback.text = "Export complete." if error.is_empty() else error
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	viewer.add_child(dialog)
	dialog.popup_file_dialog()


func confirm_replace(path: String, backup: bool = false) -> void:
	if backup:
		path = store.path + ".bak"
	var preview: Dictionary = store.read_data(path)
	if preview.is_empty():
		viewer.practice_feedback.text = "No valid progress found. Nothing was changed."
		return
	var dialog := ConfirmationDialog.new()
	dialog.title = "Restore backup" if backup else "Import progress"
	dialog.dialog_text = "Replace current progress with %d questions and %d rounds?\nYour previous progress will become the backup." % [preview.items.size(), preview.get("history", []).size()]
	dialog.confirmed.connect(func():
		var error: String = store.replace_progress(path)
		viewer.show_practice_setup("Progress restored." if error.is_empty() else error)
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	viewer.add_child(dialog)
	dialog.popup_centered()


func path_question(prompt: Dictionary) -> void:
	var parts: PackedStringArray = prompt.base.split("|")
	var ids: Array[String] = []
	var trail: Array[String] = []
	var title := ""
	if prompt.type == "nerve":
		var path: Dictionary = rules.paths[parts[0]]
		title = path.title
		for step in path.steps.slice(0, int(parts[1])):
			trail.append(step[0])
		var card: String = path.steps[int(parts[1]) - 1][1]
		if card != "":
			ids = viewer.study_content.structure_ids(card, viewer.model.structures)
	else:
		var route: Dictionary = rules.content.routes[parts[1]]
		title = route.title + " · " + branch.text
		for key in rules.trace("heart", branch.selected == 1):
			var current := str(key).get_slice("|", 2)
			trail.append(route.nodes[current].title)
			if current == parts[2]:
				break
		var node: Dictionary = route.nodes[parts[2]]
		if node.coverage == "supplied_mesh" and viewer.study_content.route_available(parts[1], viewer.model.body):
			ids.append(node.geometry[viewer.model.body.id].id)
	viewer.practice_prompt.text = "%s · What follows %s?" % [title, trail.back()]
	viewer.practice_feedback.text = " → ".join(trail)
	if ids.is_empty():
		viewer.practice_feedback.text += "\nConceptual step · no exact highlight."
	else:
		viewer.model.set_related(ids)
		viewer.orbit.focus(viewer.model.bounds_for(ids[0]).grow(0.06))


func make_answers(prompt: Dictionary) -> void:
	if prompt.type == "vignette":
		viewer.practice_prompt.text = "Which condition best matches this study case?\n" + session.item(prompt.base).clue
	if prompt.type == "case":
		var condition: Dictionary = rules.content.conditions[prompt.base]
		viewer.practice_prompt.text = "Case · " + str(condition.title) + "\n" + str(condition.summary)
		viewer.practice_feedback.text = "Select all reference structures linked to this condition in Study."
		for card in rules.case_options(prompt.base, session.rng, 2 + level.selected):
			var toggle: Button = viewer.make_button(session.item("card|" + card).label, func(): pass, viewer.practice_choices)
			toggle.toggle_mode = true
			toggle.set_meta("card", card)
		var submit: Button = viewer.make_button("Submit selection", submit_case, viewer.practice_choices)
		submit.theme_type_variation = "PrimaryButton"
		return
	if tracing() and prompt.type in ["route", "nerve"]:
		path_question(prompt)
	if level.selected == 2:
		if prompt.type == "route" and not tracing() and session.item(prompt.base).excluded.size() > 1:
			var side := "left" if prompt.base.ends_with("|left-artery") else "right"
			viewer.practice_prompt.text += " Follow the " + side + " lung branch."
		var field := LineEdit.new()
		field.placeholder_text = "Type your answer"
		field.custom_minimum_size.x = 300
		field.max_length = 256
		Accessibility.describe(field, "Typed answer")
		viewer.practice_choices.add_child(field)
		field.text_submitted.connect(func(_text): submit_text(field))
		viewer.make_button("Submit", submit_text.bind(field), viewer.practice_choices)
		viewer.make_button("Skip", submit_text.bind(field, true), viewer.practice_choices)
		return
	var options: Array = []
	if prompt.type == "vignette":
		for id in rules.vignettes:
			var other: String = "vignette|" + id
			if other != prompt.base and session.by_base.has(other):
				options.append(other)
		Schedule.shuffle(options, session.rng)
		options = options.slice(0, 3)
		options.append(prompt.base)
		Schedule.shuffle(options, session.rng)
	elif prompt.type == "nerve":
		var path: String = prompt.base.get_slice("|", 0)
		for i in rules.paths[path].steps.size():
			var other := path + "|" + str(i)
			if other != prompt.base and i != int(prompt.base.get_slice("|", 1)) - 1:
				options.append(other)
		Schedule.shuffle(options, session.rng)
		options = options.slice(0, 3)
		options.append(prompt.base)
		Schedule.shuffle(options, session.rng)
	else:
		options = session.make_choices(prompt.base) if prompt.type == "name" else session.quiz.options(prompt.base, session.rng)
	if level.selected == 0 and options.size() > 2:
		options.erase(prompt.base)
		options = [options[0], prompt.base]
		Schedule.shuffle(options, session.rng)
	for base in options:
		var choice: Button = viewer.make_button(session.item(base).label, viewer.practice_choose.bind(base), viewer.practice_choices)
		choice.set_meta("practice_base", base)


func submit_text(field: LineEdit, skip: bool = false) -> void:
	if viewer.practice_answered or not field.is_inside_tree() or (field.text.strip_edges().is_empty() and not skip):
		return
	var prompt: Dictionary = session.current()
	var answer: String = session.item(prompt.base).label
	var correct: bool = not skip and rules.matches(field.text, answer)
	prompt.given = "Skipped" if skip else field.text.strip_edges()
	field.editable = false
	for child in viewer.practice_choices.get_children():
		if child is Button:
			child.disabled = true
	viewer.practice_answer(correct, "Answer · " + answer)


func submit_case() -> void:
	if viewer.practice_answered:
		return
	var prompt: Dictionary = session.current()
	var targets: Array = rules.content.conditions[prompt.base].related_anatomy
	var missed: Array[String] = []
	var extra: Array[String] = []
	var names: Array[String] = []
	var chosen: Array[String] = []
	for button in viewer.practice_choices.get_children():
		button.disabled = true
		if not button.has_meta("card"):
			continue
		if button.button_pressed:
			chosen.append(button.text)
		if button.get_meta("card") in targets:
			names.append(button.text)
			if not button.button_pressed:
				missed.append(button.text)
			if not session.exam:
				button.theme_type_variation = "PrimaryButton"
				button.disabled = false
		elif button.button_pressed:
			extra.append(button.text)
	var notes: Array[String] = []
	if not missed.is_empty():
		notes.append("Missed · " + ", ".join(missed))
	if not extra.is_empty():
		notes.append("Extra · " + ", ".join(extra))
	prompt.solution = rules.content.conditions[prompt.base].title + " · " + ", ".join(names)
	prompt.given = "None selected" if chosen.is_empty() else ", ".join(chosen)
	viewer.practice_answer(notes.is_empty(), "\n".join(notes))


func reveal_case(id: String) -> String:
	var condition: Dictionary = rules.content.conditions[id]
	var ids: Array[String] = []
	var missing: Array[String] = []
	for card in condition.related_anatomy:
		var mapped: Array[String] = viewer.study_content.structure_ids(card, viewer.model.structures)
		if mapped.is_empty():
			missing.append(session.item("card|" + card).label)
		ids.append_array(mapped)
	if not ids.is_empty():
		viewer.model.set_related(ids)
		var bounds: AABB = viewer.model.bounds_for(ids[0])
		for other in ids:
			bounds = bounds.merge(viewer.model.bounds_for(other))
		viewer.orbit.focus(bounds.grow(0.07))
	return "Reference anatomy only · " + condition.not_depicted + ("\nText only · " + ", ".join(missing) if not missing.is_empty() else "")
