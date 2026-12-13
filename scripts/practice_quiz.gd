extends RefCounted
## Quiz clues and explanations come from the same draft records as Study.
const Schedule = preload("res://scripts/practice_schedule.gd")
const DECKS := ["3D practice", "Atlas labels", "Study cards", "Conditions", "Circulation", "Mixed quiz"]
const KINDS := ["", "atlas", "card", "condition", "route", "mixed"]
const TITLES := {
	"heart.septum": "Cardiac septum", "heart.chambers": "Heart chambers",
	"heart.valves": "Heart valves", "heart.papillary-muscles": "Papillary muscles",
	"coronary.lad": "Left anterior descending artery", "coronary.circumflex": "Circumflex artery",
	"coronary.right-branches": "Right coronary artery branches",
	"lung.right.lobes": "Right lung lobes", "lung.left.lobes": "Left lung lobes",
	"aorta.arch": "Aortic arch", "aorta.ascending": "Ascending aorta", "aorta.descending": "Descending aorta",
	"acl": "ACL", "pcl": "PCL", "mcl": "MCL", "lcl": "LCL"
}

var decks := {"card": [], "condition": [], "route": [], "atlas": [], "mixed": []}
var records := {}


static func title(id: String, card: Dictionary) -> String:
	if card.has("not_modelled"):
		return card.not_modelled.title
	var slug := id.trim_prefix("anatomy.")
	if TITLES.has(slug):
		return TITLES[slug]
	var words := slug.trim_prefix("heart.").split(".")
	words.reverse()
	var name := " ".join(words).replace("-", " ")
	if slug.begins_with("coronary."):
		name += " artery"
	return name.left(1).to_upper() + name.substr(1)


func add(kind: String, id: String, label: String, clue: String, explanation: String, excluded: Array = []) -> void:
	var base := kind + "|" + id
	records[base] = {"base": base, "kind": kind, "label": label, "clue": clue,
		"explanation": explanation, "excluded": excluded, "card": ""}
	decks[kind].append(base)
	if kind != "atlas":
		decks.mixed.append(base)


func build(data: Dictionary) -> void:
	records.clear()
	for deck in decks.values():
		deck.clear()
	for id in data.get("cards", {}):
		var card: Dictionary = data.cards[id]
		add("card", id, title(id, card), card.overview, card.function)
	for id in data.get("conditions", {}):
		var condition: Dictionary = data.conditions[id]
		add("condition", id, condition.title, condition.summary, condition.location)
	for id in data.get("routes", {}):
		var nodes: Dictionary = data.routes[id].nodes
		for step in nodes:
			var node: Dictionary = nodes[step]
			var valid: Array[String] = []
			for successor in node.next:
				valid.append(nodes[successor].title)
			for successor in node.next:
				var next: Dictionary = nodes[successor]
				add("route", id + "|" + step + "|" + successor, next.title,
					"Which step can follow %s on this route?" % node.title,
					next.text + (" " + next.gap if not next.gap.is_empty() else ""), valid)


## Only unambiguous leaf labels with a direct mesh mapping qualify.
func build_atlas(model: Node3D) -> void:
	var unique := {}
	for id in model.structures:
		var record: Dictionary = model.structures[id]
		var label := str(record.label).strip_edges().to_lower()
		if label.is_empty() or record.mesh_nodes.size() != 1 or int(record.mesh_nodes[0]) != int(record.source_node):
			continue
		unique[label] = "" if unique.has(label) else id
	for id in unique.values():
		if id == "":
			continue
		var record: Dictionary = model.structures[id]
		var identity := str(model.body.id) + "|" + str(id)
		add("atlas", identity, record.label, "Name the highlighted part", "")
		var entry: Dictionary = records[decks.atlas.back()]
		entry.structures = [str(id)] as Array[String]
		entry.mesh = int(record.source_node)


func question(base: String) -> String:
	var item: Dictionary = records[base]
	if item.kind in ["route", "atlas"]:
		return item.clue
	var prefix := "Which condition matches this summary?" if item.kind == "condition" else "Which study card matches this description?"
	var clue: String = item.clue
	# Hide exact occurrences of the answer while preserving the authored sentence.
	if item.label.length() > 3:
		clue = clue.replacen(item.label, "____")
	return prefix + "\n" + clue


func options(base: String, rng: RandomNumberGenerator) -> Array[String]:
	var answer: Dictionary = records[base]
	var candidates: Array = decks[answer.kind].duplicate()
	Schedule.shuffle(candidates, rng)
	var choices: Array[String] = [base]
	var labels := [answer.label.to_lower()]
	for other in candidates:
		var item: Dictionary = records[other]
		if item.label.to_lower() in labels or item.label in answer.excluded or item.clue == answer.clue and answer.kind != "atlas":
			continue
		if answer.kind == "card" and item.explanation == answer.explanation:
			continue
		if answer.kind == "atlas" and item.mesh == answer.mesh:
			continue
		choices.append(other)
		labels.append(item.label.to_lower())
		if choices.size() == 4:
			break
	Schedule.shuffle(choices, rng)
	return choices


## Lifetime achievements derive from saved first attempts, so retries cannot farm XP.
static func progress(items: Dictionary, day: int) -> Dictionary:
	var xp := 0
	var today := 0
	var counts := {}
	for key in items:
		var entry: Dictionary = items[key]
		xp += int(entry.correct) * 10
		if entry.last == day:
			today += 1
		if entry.correct > 0:
			var kind: String = key.get_slice(":", 0)
			counts[kind] = int(counts.get(kind, 0)) + 1
	var badges: Array[String] = []
	var goals: Array[String] = []
	for goal in [["First steps", "", 1], ["Explorer", "find", 10], ["Spotter", "name", 10],
			["Cartographer", "atlas", 20], ["Scholar", "card", 25], ["Casebook", "condition", 25],
			["Full circuit", "route", 18]]:
		var count := xp / 10 if goal[1] == "" else int(counts.get(goal[1], 0))
		if count >= goal[2]:
			badges.append(goal[0])
		else:
			var topics := {"": "correct", "find": "Find it", "name": "Name it", "atlas": "Atlas",
				"card": "Study", "condition": "Conditions", "route": "Circulation"}
			goals.append("%s\n%s · %d/%d" % [goal[0], topics[goal[1]], count, goal[2]])
	return {"xp": xp, "today": today, "badges": badges, "goals": goals}
