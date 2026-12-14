extends RefCounted
## Practice sessions combine spaced reviews with the active reference or study quiz.

const Schedule = preload("res://scripts/practice_schedule.gd")
const Quiz = preload("res://scripts/practice_quiz.gd")
var quiz := Quiz.new()
var learning := preload("res://scripts/practice_learning.gd").new()
var exam := false

const TYPES := ["find", "name"]
const MAX_MESHES := 40 # Larger groups (a whole system) are not one thing to find or name.
const CHOICES := 4

var pool: Array[Dictionary] = [] # {base, card, label, structures, meshes, tissue, center}
var by_base: Dictionary = {}
var prompts: Array[Dictionary] = [] # {type, base, key, retry}
var index := 0
var score := 0
var streak := 0
var best_streak := 0
var results: Array[Dictionary] = [] # {key, label, type, correct, retry, box}
var choices: Array[String] = [] # Bases offered for the current Name it prompt.
var rng := RandomNumberGenerator.new()


## The practice items of the loaded body: every structure a study card maps, grouped by
## card and label, so "Inferior vena cava" in three meshes is one item. A label shared by
## two cards is ambiguous and left out, as are structures without geometry and groups
## too large to be one answer. Item keys use card IDs and labels, not source node IDs,
## so progress carries across reference bodies.
func build_pool(model: Node3D, content: RefCounted) -> void:
	quiz.build(content.data)
	quiz.build_atlas(model)
	pool.clear()
	by_base.clear()
	var groups := {}
	var order: Array[String] = []
	var cards_for_label := {}
	for card in content.data.get("cards", {}):
		for structure in content.structure_ids(str(card), model.structures):
			var record: Dictionary = model.structures[structure]
			var label := str(record.get("label", "")).strip_edges()
			if label.is_empty() or record.mesh_nodes.is_empty() or structure == "anatomy.body":
				continue
			var base := "%s|%s" % [card, label.to_lower()]
			if not groups.has(base):
				groups[base] = {"base": base, "card": str(card), "label": label, "structures": [] as Array[String], "meshes": {}}
				order.append(base)
			var group: Dictionary = groups[base]
			if not group.structures.has(structure):
				group.structures.append(structure)
				for mesh in record.mesh_nodes:
					group.meshes[int(mesh)] = true
			var cards: Dictionary = cards_for_label.get(label.to_lower(), {})
			cards[str(card)] = true
			cards_for_label[label.to_lower()] = cards
	for base in order:
		var group: Dictionary = groups[base]
		if cards_for_label[group.label.to_lower()].size() > 1 or group.meshes.size() > MAX_MESHES:
			continue
		var tissue_counts := {}
		var bounds := AABB()
		var first := true
		for structure in group.structures:
			var box: AABB = model.bounds_for(structure)
			bounds = box if first else bounds.merge(box)
			first = false
		for mesh in group.meshes:
			var tissue := str(model.tissues.get(mesh, ""))
			tissue_counts[tissue] = int(tissue_counts.get(tissue, 0)) + 1
		var tissue := ""
		for name in tissue_counts:
			if tissue_counts[name] > int(tissue_counts.get(tissue, -1)):
				tissue = name
		group.tissue = tissue
		group.center = bounds.get_center()
		pool.append(group)
		by_base[base] = group
	learning.build(self, model, content)


static func key(type: String, base: String) -> String:
	return "%s:%s" % [type, base]


## Choose this session's prompts from the pool and the student's progress.
func candidates_for(types: Array, deck: String, entries: Dictionary, day: int, due_only: bool) -> Array[String]:
	var candidates: Array[String] = []
	if deck.is_empty():
		for part in pool:
			for type in types:
				if type in TYPES:
					candidates.append(key(type, part.base))
	else:
		for base in quiz.decks[deck]:
			candidates.append(key(quiz.records[base].kind, base))
	if due_only:
		return candidates.filter(func(k: String) -> bool: return entries.has(k) and Schedule.is_due(entries[k], day))
	return candidates


func start(entries: Dictionary, types: Array, day: int, size: int = Schedule.SESSION_SIZE, deck: String = "", due_only: bool = false, selected: Array[String] = [], ordered: bool = false) -> void:
	prompts.clear()
	results.clear()
	index = 0
	score = 0
	streak = 0
	best_streak = 0
	var candidates := selected if not selected.is_empty() else candidates_for(types, deck, entries, day, due_only)
	# One prompt per item: never find and name the same part in one session.
	var picked := candidates if ordered else Schedule.pick(entries, candidates, day, candidates.size(), rng)
	# In a mixed round without due reviews, sample each topic before filling
	# randomly. Otherwise the small circulation deck rarely gets a turn.
	if not ordered and deck == "mixed" and not picked.is_empty() and not entries.has(picked[0]):
		var featured: Array[String] = []
		var topics := {}
		for candidate in picked:
			if entries.has(candidate):
				break
			var topic := candidate.get_slice(":", 0)
			if not topics.has(topic):
				featured.append(candidate)
				topics[topic] = true
		for candidate in featured:
			picked.erase(candidate)
		picked = featured + picked
	var used := {}
	for chosen in picked:
		var parts := chosen.split(":", true, 1)
		if used.has(parts[1]):
			continue
		used[parts[1]] = true
		prompts.append({"type": parts[0], "base": parts[1], "key": chosen, "retry": false})
		if prompts.size() >= size:
			break
	# Interleave reviews and new items.
	if not ordered:
		Schedule.shuffle(prompts, rng)


func current() -> Dictionary:
	return prompts[index] if index < prompts.size() else {}


func item(base: String) -> Dictionary:
	return by_base.get(base, quiz.records.get(base, {}))


func finished() -> bool:
	return index >= prompts.size()


## Bases of up to three other items of the same tissue, nearest first and never sharing a
## mesh or a label with the answer, plus the answer, in shuffled order.
func make_choices(base: String) -> Array[String]:
	var answer := item(base)
	var near: Array[Dictionary] = []
	var others: Array[Dictionary] = []
	for other in pool:
		if other.base == base or other.label.to_lower() == answer.label.to_lower():
			continue
		var overlaps := false
		for mesh in other.meshes:
			if answer.meshes.has(mesh):
				overlaps = true
				break
		if overlaps:
			continue
		var entry := {"base": other.base, "distance": answer.center.distance_to(other.center)}
		if other.tissue == answer.tissue:
			near.append(entry)
		else:
			others.append(entry)
	var by_distance := func(a: Dictionary, b: Dictionary) -> bool: return a.distance < b.distance
	near.sort_custom(by_distance)
	others.sort_custom(by_distance)
	# Draw from the closest few so the same neighbours do not always appear.
	var shortlist: Array[Dictionary] = near.slice(0, 6)
	Schedule.shuffle(shortlist, rng)
	var picked: Array[String] = [base]
	for entry in shortlist + others:
		if picked.size() >= CHOICES:
			break
		var label: String = item(entry.base).label.to_lower()
		if picked.any(func(chosen: String) -> bool: return item(chosen).label.to_lower() == label):
			continue
		picked.append(entry.base)
	Schedule.shuffle(picked, rng)
	choices = picked
	return picked


## True when a picked mesh belongs to the prompt's item.
func found(mesh_index: int) -> bool:
	var prompt := current()
	return not prompt.is_empty() and item(prompt.base).meshes.has(mesh_index)


## Record an answer to the current prompt; returns the updated progress entry, or {} for
## a retry, which never changes the schedule. A wrong first answer comes back once at
## the end of the session.
func record(entries: Dictionary, correct: bool, day: int) -> Dictionary:
	var prompt := current()
	var entry := {}
	if not prompt.retry:
		entry = Schedule.answer(entries.get(prompt.key, Schedule.new_entry()), correct, day)
		if correct:
			score += 1
	streak = streak + 1 if correct else 0
	best_streak = maxi(best_streak, streak)
	results.append({"key": prompt.key, "label": item(prompt.base).label, "type": prompt.type, "correct": correct, "retry": prompt.retry, "box": int(entry.get("box", -1))})
	if not exam and not correct and not prompt.retry:
		prompts.append({"type": prompt.type, "base": prompt.base, "key": prompt.key, "retry": true})
	return entry


func advance() -> void:
	index += 1
	choices.clear()


## First-attempt prompts in this session.
func first_attempts() -> int:
	return results.filter(func(result: Dictionary) -> bool: return not result.retry).size()
