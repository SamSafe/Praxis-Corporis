extends RefCounted
## Authored learning text never derives relationships from mesh proximity or names.

var data: Dictionary = {}
var error := ""
# Body-specific source structure ID -> card ID, from explicit card geometry
# mappings. Mapped structures are confirmed against the loaded body before use.
var aliases: Dictionary = {}
# The assistant cross-check lists every source in the bundle, so it may exceed
# the per-record citation limit.
const MAX_CHECKED_SOURCES := 512


func _init() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://content/study_content.json"))
	error = load_data(parsed)


func load_data(parsed: Variant) -> String:
	data = {}
	aliases = {}
	var mapped := {}
	if not parsed is Dictionary or parsed.get("schema_version") != 1 or not parsed.get("cards") is Dictionary or not parsed.get("sources") is Dictionary:
		return "Study content has an unsupported format."
	if not draft_record(parsed) or not nonempty_text(parsed.get("revision"), 128):
		return "Study content has missing review evidence."
	for id in parsed.sources:
		var source = parsed.sources[id]
		if not nonempty_text(id, 128) or not source is Dictionary or not nonempty_text(source.get("title"), 256) or not safe_url(source.get("url")):
			return "Study content contains an invalid source."
	var assistance = parsed.get("assistant_checks")
	if not assistance is Dictionary or assistance.get("actor") != "assistant" or assistance.get("kind") != "preliminary_source_cross_check" or not nonempty_text(assistance.get("checked_on"), 10) or not nonempty_text(assistance.get("scope")) or not valid_sources(assistance, parsed.sources, MAX_CHECKED_SOURCES):
		return "Study content has invalid preliminary source-check metadata."
	for id in parsed.cards:
		var record = parsed.cards[id]
		if not nonempty_text(id, 256) or not record is Dictionary or not draft_record(record) or not nonempty_text(record.get("overview")) or not nonempty_text(record.get("function")):
			return "Study content contains an invalid explanation."
		if not string_list(record.get("related")) or not valid_sources(record, parsed.sources):
			return "Study content contains an invalid relationship or citation."
		if record.has("not_modelled"):
			# A structure some or all bodies lack: text, sources and conditions, plus
			# nearby structures to locate where the loaded body has no geometry for it.
			var note = record.not_modelled
			if not note is Dictionary or not nonempty_text(note.get("title"), 128) or not nonempty_text(note.get("note"), 512) or not string_list(note.get("near"), false, 8):
				return "Study content contains an invalid unmodelled structure."
		if record.has("geometry"):
			# Explicit per-body source mappings for cards whose structures have no
			# shared ID. A mapped structure may belong to only one card.
			if not record.geometry is Dictionary or record.geometry.is_empty():
				return "Study content contains an invalid structure mapping."
			# A body may map one structure, or a list for paired or split parts
			# such as the left and right eye.
			for reference in record.geometry:
				var mappings := mapping_list(record.geometry[reference])
				if not nonempty_text(reference, 64) or mappings.is_empty():
					return "Study content contains an invalid structure mapping."
				for mapping in mappings:
					if not valid_mapping(mapping) or mapped.has(mapping.id) or parsed.cards.has(mapping.id):
						return "Study content contains an invalid structure mapping."
					mapped[mapping.id] = id
	var routes = parsed.get("routes", {})
	if not routes is Dictionary:
		return "Study routes have an unsupported format."
	for id in routes:
		if not valid_route(routes[id], parsed.sources):
			return "Study content contains an invalid route."
	var conditions = parsed.get("conditions", {})
	if not conditions is Dictionary:
		return "Condition information has an unsupported format."
	for id in conditions:
		var condition = conditions[id]
		if not nonempty_text(id, 128) or not condition is Dictionary or not draft_record(condition) or not valid_sources(condition, parsed.sources):
			return "Condition information has missing review evidence or citations."
		if not nonempty_text(condition.get("title"), 128) or not nonempty_text(condition.get("summary")) or not nonempty_text(condition.get("location")):
			return "Condition information contains invalid text."
		if not string_list(condition.get("related_anatomy"), false) or not string_list(condition.get("display_on"), false) or condition.get("focus_id") not in condition.related_anatomy or condition.get("geometry_mode") != "reference_location_only":
			return "Condition information has unsupported geometry or anatomy mappings."
		if condition.has("not_depicted") and not nonempty_text(condition.not_depicted, 512):
			return "Condition information contains invalid text."
	for id in parsed.cards:
		for near in parsed.cards[id].get("not_modelled", {}).get("near", []):
			if not parsed.cards.has(near) or parsed.cards[near].has("not_modelled"):
				return "Study content contains an invalid unmodelled structure."
	data = parsed.duplicate(true)
	aliases = mapped
	return ""


## One body's card geometry as a list: a single mapping or a non-empty array.
## Returns [] for anything else so callers fail closed.
static func mapping_list(value: Variant) -> Array:
	if value is Dictionary:
		return [value]
	if value is Array and not value.is_empty() and value.size() <= 64:
		return value
	return []


static func valid_mapping(mapping: Variant) -> bool:
	return mapping is Dictionary and nonempty_text(mapping.get("id"), 256) and nonempty_text(mapping.get("source_name"), 256) and mapping.get("ontology") is String


static func nonempty_text(value: Variant, limit: int = 4096) -> bool:
	return value is String and not value.strip_edges().is_empty() and value.length() <= limit


static func safe_url(value: Variant) -> bool:
	if not nonempty_text(value, 2048) or not value.begins_with("https://") or value.contains(" ") or value.contains("\n") or value.contains("\r"):
		return false
	var authority: String = value.trim_prefix("https://").get_slice("/", 0)
	return authority.contains(".") and not authority.contains("@") and not authority.contains("\\")


static func draft_record(record: Dictionary) -> bool:
	# New review stages need their own evidence before the UI can claim them.
	# Assistant cross-checks never qualify as human source or expert review.
	return record.get("review_status") == "draft" and record.get("human_source_review") == "pending" and record.get("expert_review") == "pending"


static func string_list(value: Variant, allow_empty: bool = true, limit: int = 64) -> bool:
	if not value is Array or value.size() > limit or (not allow_empty and value.is_empty()):
		return false
	var unique := {}
	for item in value:
		if not nonempty_text(item, 256) or unique.has(item):
			return false
		unique[item] = true
	return true


static func valid_sources(record: Dictionary, sources: Dictionary, limit: int = 64) -> bool:
	if not string_list(record.get("source_ids"), false, limit):
		return false
	for source in record.source_ids:
		if not sources.has(source):
			return false
	return true


static func valid_route(value: Variant, sources: Dictionary) -> bool:
	if not value is Dictionary or not draft_record(value) or not valid_sources(value, sources) or not nonempty_text(value.get("title"), 128) or not nonempty_text(value.get("scope")):
		return false
	if not string_list(value.get("reference_ids"), false) or not value.get("nodes") is Dictionary or value.nodes.is_empty() or value.nodes.size() > 64 or not value.nodes.has(value.get("start")):
		return false
	for id in value.nodes:
		var node = value.nodes[id]
		if not nonempty_text(id, 128) or not node is Dictionary or not nonempty_text(node.get("title"), 128) or not nonempty_text(node.get("text")) or not valid_sources(node, sources):
			return false
		if not string_list(node.get("next"), false) or not node.get("geometry") is Dictionary:
			return false
		if node.get("coverage") not in ["supplied_mesh", "context_only"] or not node.get("gap") is String or (node.coverage == "context_only" and not nonempty_text(node.gap)):
			return false
		for reference in value.reference_ids:
			var mapping = node.geometry.get(reference)
			if not mapping is Dictionary or not nonempty_text(mapping.get("id"), 256) or not nonempty_text(mapping.get("source_name"), 256) or not mapping.get("ontology") is String:
				return false
		for next in node.next:
			if not value.nodes.has(next):
				return false
	# Every branch must be reachable and offer a route back to the start.
	for start in value.nodes:
		var visited := {}
		var pending: Array = [start]
		while not pending.is_empty():
			var current: String = pending.pop_back()
			if visited.has(current):
				continue
			visited[current] = true
			pending.append_array(value.nodes[current].next)
		if not visited.has(value.start) or (start == value.start and visited.size() != value.nodes.size()):
			return false
	return true


func route(id: String) -> Dictionary:
	return data.get("routes", {}).get(id, {})


func route_available(id: String, body: Dictionary) -> bool:
	var record := route(id)
	if record.is_empty() or body.get("id") not in record.reference_ids:
		return false
	var structures := {}
	for structure in body.get("structures", []):
		structures[structure.id] = structure
	for node in record.nodes.values():
		var mapping: Dictionary = node.geometry[body.id]
		var structure: Dictionary = structures.get(mapping.id, {})
		if structure.get("source_name") != mapping.source_name or structure.get("ontology") != mapping.ontology:
			return false
	return true


## Card ID for a structure ID: shared IDs are card IDs; mapped source IDs resolve
## through their card's explicit geometry.
func concept_id(id: String) -> String:
	return str(aliases.get(id, id))


func card(id: String) -> Dictionary:
	return data.get("cards", {}).get(concept_id(id), {})


## Structure in the loaded body for a card or anatomy ID, or "" if the body has
## none. A mapping only applies while its source name and ontology still match.
func structure_id(id: String, structures: Dictionary) -> String:
	var found := structure_ids(id, structures)
	# The first matching mapping is the card's focus in this body.
	return found[0] if not found.is_empty() else ""


## Every structure in the loaded body for a card or anatomy ID, in mapping order.
func structure_ids(id: String, structures: Dictionary) -> Array[String]:
	var result: Array[String] = []
	if structures.has(id):
		result.append(id)
		return result
	for value in data.get("cards", {}).get(id, {}).get("geometry", {}).values():
		for mapping in mapping_list(value):
			var structure: Dictionary = structures.get(mapping.id, {})
			if not structure.is_empty() and structure.get("source_name") == mapping.source_name and structure.get("ontology") == mapping.ontology and not result.has(str(mapping.id)):
				result.append(str(mapping.id))
	return result


## Structure for a related card, on the same side as `beside` when the card maps a left
## and a right structure: the left gluteus maximus relates to the left femur.
func structure_id_beside(id: String, structures: Dictionary, beside: String) -> String:
	var side := side_of(str(structures.get(beside, {}).get("label", "")))
	if not side.is_empty():
		for candidate in structure_ids(id, structures):
			if side_of(str(structures[candidate].get("label", ""))) == side:
				return candidate
	return structure_id(id, structures)


## The structure whose card describes `id`: itself when it has a card, else the nearest
## ancestor in the loaded body's hierarchy that has one (a part such as the head of the
## pancreas shows the pancreas card). "" when neither it nor an ancestor has a card.
func card_holder(id: String, structures: Dictionary) -> String:
	var current := id
	for depth in 32:
		if not structures.has(current):
			return ""
		if not card(current).is_empty():
			return current
		var parent := str(structures[current].get("parent", ""))
		if parent.is_empty() or parent == current:
			return ""
		current = parent
	return ""


## "left" or "right" when a display label names one side, else "".
static func side_of(label: String) -> String:
	var words := label.to_lower().replace(",", " ").split(" ", false)
	if words.has("left") and not words.has("right"):
		return "left"
	if words.has("right") and not words.has("left"):
		return "right"
	return ""


## True for a card that the loaded body (given by its structures) does not model.
## Without structures, any card marked not_modelled counts as unmodelled.
func unmodelled(id: String, structures: Dictionary = {}) -> bool:
	return card(id).has("not_modelled") and structure_id(id, structures).is_empty()


func unmodelled_title(id: String) -> String:
	return str(card(id).get("not_modelled", {}).get("title", ""))


## Unmodelled cards that name this anatomy as a nearby structure to locate.
func unmodelled_near(anatomy_id: String, structures: Dictionary = {}) -> Array[String]:
	var result: Array[String] = []
	var concept := concept_id(anatomy_id)
	for id in data.get("cards", {}):
		if concept in data.cards[id].get("not_modelled", {}).get("near", []) and unmodelled(str(id), structures):
			result.append(str(id))
	return result


## The first nearby structure with geometry in the loaded body, or "".
func stand_in(id: String, structures: Dictionary) -> String:
	for near in card(id).get("not_modelled", {}).get("near", []):
		var structure := structure_id(str(near), structures)
		if not structure.is_empty() and not structures[structure].get("mesh_nodes", []).is_empty():
			return structure
	return ""


## Unmodelled cards whose title contains every word of the query.
func find_unmodelled(query: String, structures: Dictionary = {}) -> Array[String]:
	var result: Array[String] = []
	var words := query.to_lower().strip_edges().split(" ", false)
	if words.is_empty():
		return result
	for id in data.get("cards", {}):
		var title := unmodelled_title(str(id)).to_lower()
		if title.is_empty() or not unmodelled(str(id), structures):
			continue
		var matched := true
		for word in words:
			matched = matched and title.contains(word)
		if matched:
			result.append(str(id))
	return result


## Conditions offered on the loaded body whose title contains every word of the
## query (already lower-cased and space-normalized), in title order.
func find_conditions(query: String, structures: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var words := query.split(" ", false)
	if words.is_empty():
		return result
	for id in data.get("conditions", {}):
		var title := str(condition(id).get("title", "")).to_lower()
		var matched := true
		for word in words:
			matched = matched and title.contains(word)
		if matched and condition_available(str(id), structures):
			result.append(str(id))
	result.sort_custom(func(a: String, b: String) -> bool: return str(condition(a).title) < str(condition(b).title))
	return result


func condition(id: String) -> Dictionary:
	return data.get("conditions", {}).get(id, {})


func conditions_for(anatomy_id: String) -> Array[String]:
	var result: Array[String] = []
	var concept := concept_id(anatomy_id)
	for id in data.get("conditions", {}):
		if concept in condition(id).display_on:
			result.append(str(id))
	return result


func condition_available(id: String, structures: Dictionary) -> bool:
	var record := condition(id)
	if record.is_empty():
		return false
	for related in record.related_anatomy:
		# Anatomy this body does not model has text only; its conditions stay readable.
		if unmodelled(related, structures):
			continue
		var structure := structure_id(related, structures)
		if structure.is_empty() or structures[structure].get("mesh_nodes", []).is_empty():
			return false
	return true


## Structure to inspect for a condition: its focus, or for unmodelled anatomy the
## nearest supplied structure. "" when the body has neither.
func condition_focus(id: String, structures: Dictionary) -> String:
	var focus := str(condition(id).get("focus_id", ""))
	return stand_in(focus, structures) if unmodelled(focus, structures) else structure_id(focus, structures)


## Every structure with geometry in the loaded body that a condition names, its focus
## first: the related anatomy, then the cards it shows on, each in mapping order (both
## sides of a paired card). Display only; nothing is inferred beyond the explicit lists.
func condition_structures(id: String, structures: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var record := condition(id)
	if record.is_empty():
		return result
	var focus := condition_focus(id, structures)
	if not focus.is_empty() and not structures[focus].get("mesh_nodes", []).is_empty():
		result.append(focus)
	for anatomy in record.related_anatomy + record.display_on:
		for structure in structure_ids(str(anatomy), structures):
			if not result.has(structure) and not structures[structure].get("mesh_nodes", []).is_empty():
				result.append(structure)
	return result


func condition_text(id: String, structures: Dictionary = {}) -> String:
	var record := condition(id)
	if record.is_empty():
		return "Condition information is unavailable."
	var result: String = str(record.summary) + "\n\nReference location\n" + str(record.location)
	if unmodelled(str(record.focus_id), structures):
		result += "\n\nNO 3D MODEL\nNo open source supplies a model of the %s for this body, so it is not shown. Where the current body has nearby anatomy, inspecting locates that instead." % unmodelled_title(str(record.focus_id)).to_lower()
	else:
		result += "\n\nREFERENCE ANATOMY ONLY\nThe supplied geometry is unreviewed reference anatomy. " + str(record.get("not_depicted", "Disease-related tissue changes, motion and flow are not depicted."))
	result += "\n\nDraft learning text · human source and medical review pending.\n\nSources"
	for source in record.source_ids:
		result += "\n\n%s\n%s" % [data.sources[source].title, data.sources[source].url]
	return result


func text(id: String, structures: Dictionary = {}) -> String:
	var record := card(id)
	if record.is_empty():
		return "No authored explanation for this structure yet."
	if record.has("not_modelled") and unmodelled(concept_id(id), structures):
		return "%s\n\nFunction\n%s\n\nNo 3D model\n%s\n\nDraft learning text · human source and medical review pending." % [record.overview, record.function, record.not_modelled.note]
	return "%s\n\nFunction\n%s\n\nDraft learning text · human source and medical review pending.\nThe supplied geometry may omit structures or internal surfaces." % [record.overview, record.function]


func credits(id: String) -> String:
	var links: Array[String] = []
	for source in card(id).get("source_ids", []):
		links.append(str(data.sources[source].url))
	return "" if links.is_empty() else "Study text: private draft; human source and medical review pending. Sources: " + " · ".join(links)
