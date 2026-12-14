extends RefCounted
## Learning rules share the session's existing question keys and Leitner boxes.
const Search = preload("res://scripts/anatomy_search.gd")
const Schedule = preload("res://scripts/practice_schedule.gd")
const EXTRA := ["Linked anatomy", "Trace circulation", "Trace vision", "Trace motor pathway", "Clinical cases"]
const MODES := ["Practice", "Weak spots", "Timed exam", "Daily challenge", "Weekly challenge", "Milestone"]
const LEVELS := ["Beginner · 2 choices", "Standard · 4 choices", "Advanced · type"]
const PALETTE := [Color("53657b"), Color("f09a58"), Color("f09a58"), Color("56a9ed"), Color("56a9ed"), Color("4ed8a3")]
var content: Dictionary = {}
var system_by_card := {}
var systems := {}
var mesh_cards := {}
var atlas_by_mesh := {}
var aliases := {}
var paths := {}
var vignettes := {}
var case_ids: Array[String] = []
var known_labels := {}


func _init() -> void:
	var source = JSON.parse_string(FileAccess.get_file_as_string("res://content/practice_content.json"))
	if source is Dictionary and source.get("review_status") == "draft":
		systems = source.systems
		aliases = source.aliases
		paths = source.paths
		vignettes = source.vignettes
		for system in systems:
			for id in systems[system]:
				system_by_card[id] = system


func build(session, model: Node3D, study: RefCounted) -> void:
	content = study.data
	mesh_cards.clear()
	atlas_by_mesh.clear()
	known_labels.clear()
	case_ids.clear()
	var quiz = session.quiz
	for part in session.pool:
		for mesh in part.meshes:
			mesh_cards[mesh] = part.card
		known_labels[normalize(part.label)] = true
	for id in content.get("cards", {}):
		for structure in study.structure_ids(id, model.structures):
			for mesh in model.structures[structure].mesh_nodes:
				if not mesh_cards.has(int(mesh)):
					mesh_cards[int(mesh)] = id
	for base in quiz.decks.atlas:
		var record: Dictionary = quiz.records[base]
		atlas_by_mesh[record.mesh] = base
	for base in quiz.records:
		known_labels[normalize(quiz.records[base].label)] = true
	for id in content.get("conditions", {}):
		var condition: Dictionary = content.conditions[id]
		if vignettes.has(id):
			var scenario: Dictionary = quiz.records["condition|" + id].duplicate(true)
			scenario.clue = vignettes[id]
			scenario.explanation = condition.summary
			session.by_base["vignette|" + id] = scenario
		if condition.related_anatomy.all(func(card): return quiz.records.has("card|" + card)):
			case_ids.append("case:" + id)
			session.by_base[id] = {"label": condition.title, "card": "", "explanation": condition.location}
	for path in paths:
		var steps: Array = paths[path].steps
		for i in steps.size():
			var base: String = path + "|" + str(i)
			session.by_base[base] = {"label": steps[i][0], "card": steps[i][1], "explanation": paths[path].scope}
			known_labels[normalize(steps[i][0])] = true


func system_for(key: String) -> String:
	var base := key.get_slice(":", 1)
	match key.get_slice(":", 0):
		"condition", "case", "vignette":
			var id := base.trim_prefix("condition|").trim_prefix("vignette|")
			return system_by_card.get(content.conditions[id].focus_id, "")
		"card":
			return system_by_card.get(base.trim_prefix("card|"), "")
		"route":
			return "Circulatory"
		"nerve":
			return "Nervous"
	return system_by_card.get(base.get_slice("|", 0), "")


func system_scores(items: Dictionary) -> Dictionary:
	var scores := {}
	for system in systems:
		var points := 0
		for card in systems[system]:
			points += int(items.get("card:card|" + card, {}).get("box", 0))
		scores[system] = snappedf(100.0 * points / (5 * systems[system].size()), 0.1)
	return scores


func map_colors(session, items: Dictionary, system: String) -> Dictionary:
	var colors := {-1: PALETTE[0]}
	var best := {}
	for part in session.pool:
		for type in ["find", "name"]:
			var box := int(items.get(type + ":" + part.base, {}).get("box", 0))
			for mesh in part.meshes:
				best[mesh] = maxi(best.get(mesh, 0), box)
	for mesh in mesh_cards.keys() + atlas_by_mesh.keys():
		var card: String = mesh_cards.get(mesh, "")
		if system != "" and system_by_card.get(card, "") != system:
			continue
		var stage := maxi(best.get(mesh, 0), int(items.get("card:card|" + card, {}).get("box", 0)))
		stage = maxi(stage, int(items.get("atlas:" + str(atlas_by_mesh.get(mesh, "")), {}).get("box", 0)))
		colors[mesh] = PALETTE[stage]
	return colors


static func weakness(entry: Dictionary) -> float:
	return (entry.seen - entry.correct) / float(maxi(1, entry.seen)) + 0.1 * (5 - entry.box)


func filter(keys: Array[String], items: Dictionary, system: String, weak: bool) -> Array[String]:
	var selected: Array[String] = []
	for key in keys:
		if system != "" and system_for(key) != system:
			continue
		if weak and (not items.has(key) or items[key].correct >= items[key].seen):
			continue
		selected.append(key)
	if weak:
		selected.sort_custom(func(a, b): return weakness(items[a]) > weakness(items[b]))
	return selected


static func week(day: int) -> int:
	return day - posmod(day + 3, 7)


func challenge(mode: int, day: int, level: int) -> Array[String]:
	var rng := RandomNumberGenerator.new()
	rng.seed = day if mode == 3 else (week(day) if mode == 4 else level * 10000)
	var names := systems.keys()
	Schedule.shuffle(names, rng)
	var result: Array[String] = []
	var count := 5 if mode == 3 else (names.size() if mode == 4 else mini(3 + level, names.size()))
	for system in names.slice(0, count):
		var cards: Array = systems[system]
		var id: String = cards[rng.randi_range(0, cards.size() - 1)]
		result.append("card:card|" + id)
	return result


func trace(path: String, right: bool) -> Array[String]:
	var result: Array[String] = []
	if paths.has(path):
		for i in range(1, paths[path].steps.size()):
			result.append("nerve:" + path + "|" + str(i))
	elif content.get("routes", {}).has("heart-lung"):
		var route: Dictionary = content.routes["heart-lung"]
		var current: String = route.start
		for i in route.nodes.size():
			var next: Array = route.nodes[current].next
			var target: String = next[1 if right and next.size() > 1 else 0]
			result.append("route:route|heart-lung|" + current + "|" + target)
			current = target
			if current == route.start:
				break
	return result


func case_options(id: String, rng: RandomNumberGenerator, count: int) -> Array:
	var targets: Array = content.conditions[id].related_anatomy
	var choices := targets.duplicate()
	var others: Array = content.cards.keys()
	Schedule.shuffle(others, rng)
	for card in others:
		if card not in choices and card not in content.conditions[id].display_on:
			choices.append(card)
		if choices.size() >= count + targets.size():
			break
	Schedule.shuffle(choices, rng)
	return choices


static func normalize(value: String) -> String:
	return Search.normalize_spaces(value.to_lower().replace("-", " ").replace(",", " ").replace(".", "").replace("’", "'"))


static func one_typo(a: String, b: String) -> bool:
	if a.length() < 5 or b.length() < 5 or absi(a.length() - b.length()) > 1:
		return false
	for digit in "0123456789":
		if digit in a or digit in b:
			return false
	if a.length() < b.length():
		return one_typo(b, a)
	for i in b.length():
		if a[i] != b[i]:
			if a.length() != b.length():
				return a.substr(i + 1) == b.substr(i)
			return a.substr(i + 1) == b.substr(i + 1) or (i + 1 < b.length() and a[i] == b[i + 1] and a[i + 1] == b[i] and a.substr(i + 2) == b.substr(i + 2))
	return true


func matches(value: String, label: String) -> bool:
	var given := normalize(value)
	var expected := normalize(label)
	if given.is_empty():
		return false
	var accepted := [expected]
	if "(" in expected and expected.ends_with(")"):
		accepted.append(expected.get_slice("(", 0).strip_edges())
		var extra := expected.get_slice("(", 1).trim_suffix(")")
		var original := label.get_slice("(", 1).trim_suffix(")")
		if extra == "mono" or (extra.length() <= 5 and original == original.to_upper()):
			accepted.append(extra)
	for name in accepted.duplicate():
		accepted.append_array(aliases.get(name, []))
	if given in accepted:
		return true
	if known_labels.has(given) or given in ["ilium", "ileum", "urethra", "ureter"]:
		return false
	for name in accepted:
		var tokens := given.split(" ")
		var correct: PackedStringArray = name.split(" ")
		if tokens.size() != correct.size():
			continue
		var changes := 0
		for i in tokens.size():
			if tokens[i] == correct[i]:
				continue
			if correct[i] in ["left", "right", "upper", "lower", "major", "minor", "medial", "lateral", "ileum", "ilium", "urethra", "ureter"] or not one_typo(tokens[i], correct[i]):
				changes = 2
				break
			changes += 1
		if changes == 1:
			return true
	return false
