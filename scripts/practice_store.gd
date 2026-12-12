extends RefCounted
## Practice progress on this computer (ADR 0009). One JSON file beside preferences and
## saved views; no accounts and nothing is sent anywhere. A file that cannot be read is
## copied aside before progress starts again, so the student's history is never lost.

const MAX_BYTES := 4 * 1024 * 1024
const MAX_ITEMS := 20000
var path := "user://practice.json"
var persist := true # Scripted checks without their own path keep progress in memory only.
var items: Dictionary = {} # Item key -> {box, due, seen, correct, last}
var streak := 0
var last_day := -1
var days := 0
var notice := ""


static func valid_entry(entry: Variant) -> bool:
	if not entry is Dictionary or entry.size() != 5:
		return false
	for key in ["box", "due", "seen", "correct", "last"]:
		var value = entry.get(key)
		if not (value is int or value is float) or not is_finite(float(value)) or float(value) != floorf(float(value)):
			return false
	return int(entry.box) >= 0 and int(entry.box) <= 5 and int(entry.seen) >= 0 and int(entry.correct) >= 0 and int(entry.correct) <= int(entry.seen)


static func valid(data: Variant) -> bool:
	if not data is Dictionary or data.get("schema_version") != 1 or not data.get("items") is Dictionary:
		return false
	if data.items.size() > MAX_ITEMS:
		return false
	for key in ["streak", "last_day", "days"]:
		var value = data.get(key)
		if not (value is int or value is float) or float(value) != floorf(float(value)):
			return false
	for key in data.items:
		if not key is String or key.length() > 512 or not valid_entry(data.items[key]):
			return false
	return true


## Read progress. Returns a notice for the student, or "" when all is well.
func load_progress() -> String:
	items.clear()
	streak = 0
	last_day = -1
	days = 0
	notice = ""
	if not persist or not FileAccess.file_exists(path):
		return notice
	var file := FileAccess.open(path, FileAccess.READ)
	var parser := JSON.new()
	var readable := file != null and file.get_length() <= MAX_BYTES
	if readable:
		readable = parser.parse(file.get_as_text()) == OK and valid(parser.data)
		file.close()
	if not readable:
		var copy := path + ".unreadable"
		var copied := DirAccess.copy_absolute(path, copy) == OK
		notice = "Practice progress could not be read; a copy was kept as %s. Progress starts again." % copy.get_file() if copied else "Practice progress could not be read and will not be saved this session."
		persist = copied
		return notice
	var data: Dictionary = parser.data
	for key in data.items:
		var entry: Dictionary = data.items[key]
		items[key] = {"box": int(entry.box), "due": int(entry.due), "seen": int(entry.seen), "correct": int(entry.correct), "last": int(entry.last)}
	streak = int(data.streak)
	last_day = int(data.last_day)
	days = int(data.days)
	return notice


func save() -> String:
	if not persist:
		return ""
	var data := {"schema_version": 1, "items": items, "streak": streak, "last_day": last_day, "days": days}
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return "Practice progress could not be saved."
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	var error := file.get_error()
	file.close()
	if error == OK:
		error = DirAccess.rename_absolute(path + ".tmp", path)
	return "" if error == OK else "Practice progress could not be saved."
