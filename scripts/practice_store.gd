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
var loaded_hash := ""
var history: Array = []
const HISTORY_LIMIT := 365


static func whole(value: Variant, low: int, high: int) -> bool:
	return (value is int or value is float) and is_finite(value) and value >= low and value <= high and floorf(value) == value


static func valid_round(row: Variant) -> bool:
	if not row is Dictionary or row.size() != 6 or not row.get("mode") is String or not row.get("topic") is String:
		return false
	return row.mode.length() <= 60 and row.topic.length() <= 128 and whole(row.get("day"), 0, 1000000) and whole(row.get("total"), 1, 100) and whole(row.get("score"), 0, int(row.total)) and whole(row.get("seconds"), 0, 31536000)


static func valid_entry(entry: Variant) -> bool:
	if not entry is Dictionary or entry.size() != 5:
		return false
	for key in ["box", "due", "seen", "correct", "last"]:
		var value = entry.get(key)
		if not (value is int or value is float) or not is_finite(float(value)) or float(value) != floorf(float(value)) or absf(value) > 100000000:
			return false
	return int(entry.box) >= 0 and int(entry.box) <= 5 and int(entry.seen) >= 0 and int(entry.correct) >= 0 and int(entry.correct) <= int(entry.seen)


static func valid(data: Variant) -> bool:
	if not data is Dictionary or data.get("schema_version") != 1 or not data.get("items") is Dictionary:
		return false
	var rounds = data.get("history", [])
	if not rounds is Array or rounds.size() > HISTORY_LIMIT or not rounds.all(valid_round):
		return false
	if data.items.size() > MAX_ITEMS:
		return false
	for key in ["streak", "last_day", "days"]:
		var value = data.get(key)
		if not whole(value, -1 if key == "last_day" else 0, 1000000):
			return false
	for key in data.items:
		if not key is String or key.length() > 512 or not valid_entry(data.items[key]):
			return false
	return true


static func read_data(source: String) -> Dictionary:
	var file := FileAccess.open(source, FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES:
		return {}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK or not valid(parser.data):
		return {}
	return parser.data


func snapshot() -> Dictionary:
	return {"schema_version": 1, "items": items, "streak": streak, "last_day": last_day, "days": days, "history": history}


func apply_data(data: Dictionary) -> void:
	items = {}
	history = data.get("history", []).duplicate(true)
	for key in data.items:
		var entry: Dictionary = data.items[key]
		items[key] = {"box": int(entry.box), "due": int(entry.due), "seen": int(entry.seen), "correct": int(entry.correct), "last": int(entry.last)}
	streak = int(data.streak)
	last_day = int(data.last_day)
	days = int(data.days)


func replace_progress(source: String) -> String:
	var incoming := read_data(source)
	if incoming.is_empty() or not persist:
		return "This progress file is unavailable or invalid. Nothing was changed."
	var previous := snapshot()
	apply_data(incoming)
	var error := save()
	if not error.is_empty():
		apply_data(previous)
	return error


func export_progress(destination: String) -> String:
	# Exports are always new files and cannot replace the active profile.
	if not destination.to_lower().ends_with(".json") or FileAccess.file_exists(destination) or destination.simplify_path().to_lower() == ProjectSettings.globalize_path(path).simplify_path().to_lower() or destination.begins_with("user://"):
		return "Choose a new JSON filename outside the active practice file."
	var data := snapshot()
	var text := JSON.stringify(data, "\t")
	if not valid(data) or text.to_utf8_buffer().size() > MAX_BYTES:
		return "Progress exceeds the storage limits."
	var output := FileAccess.open(destination, FileAccess.WRITE)
	if output == null:
		return "Cannot write the export."
	output.store_string(text)
	output.close()
	return "" if FileAccess.get_sha256(destination) == text.sha256_text() else "Could not finish the export."


## Prefer the last readable backup to an empty profile.
func load_progress() -> String:
	loaded_hash = ""
	apply_data({"items": {}, "days": 0, "last_day": -1, "streak": 0})
	notice = ""
	if not persist:
		return notice
	var exists := FileAccess.file_exists(path)
	if exists:
		loaded_hash = FileAccess.get_sha256(path)
		var current := read_data(path)
		if not current.is_empty():
			apply_data(current)
			return notice
		var copy := path + ".unreadable"
		if FileAccess.file_exists(copy):
			copy += "." + Crypto.new().generate_random_bytes(6).hex_encode()
		persist = DirAccess.copy_absolute(path, copy) == OK
		notice = "Practice progress could not be read. " + ("Original kept as " + copy.get_file() + "." if persist else "Saving is disabled.")
	if FileAccess.file_exists(path + ".bak"):
		var backup := read_data(path + ".bak")
		if not backup.is_empty():
			apply_data(backup)
			notice = (notice + " Recovered the last readable backup.").strip_edges()
		else:
			notice += " Backup unreadable."
	return notice


# A live writer always owns a nonempty directory. An empty directory is a
# legacy lock or an interrupted acquisition. Never delete another writer's marker.
func acquire(lock: String) -> String:
	if DirAccess.dir_exists_absolute(lock):
		for owner in DirAccess.get_files_at(lock):
			if not owner.is_valid_int() or int(owner) <= 0 or OS.is_process_running(int(owner)):
				return ""
			if DirAccess.remove_absolute(lock.path_join(owner)) != OK:
				return ""
		if DirAccess.remove_absolute(lock) != OK:
			return ""
	if DirAccess.make_dir_absolute(lock) != OK:
		return ""
	var marker := lock.path_join(str(OS.get_process_id()))
	var file := FileAccess.open(marker, FileAccess.WRITE)
	if file == null:
		return ""
	file.close()
	if DirAccess.get_files_at(lock).size() != 1:
		DirAccess.remove_absolute(marker)
		return ""
	return marker


func save() -> String:
	if not persist:
		return ""
	# Serialize the comparison and replacement across application instances.
	var lock := path + ".lock"
	var owner := acquire(lock)
	if owner.is_empty():
		return "Practice progress is locked. This answer has not been saved."
	var result := save_locked()
	DirAccess.remove_absolute(owner)
	DirAccess.remove_absolute(lock)
	return result


func save_locked() -> String:
	var exists := FileAccess.file_exists(path)
	var current := FileAccess.get_sha256(path) if exists else ""
	if current != loaded_hash or (exists and current.is_empty()):
		return "Progress changed elsewhere. This answer was not saved. End and reopen Practice."
	var data := snapshot()
	var text := JSON.stringify(data, "\t")
	if not valid(data) or text.to_utf8_buffer().size() > MAX_BYTES:
		return "Practice progress exceeds the storage limits."
	if exists and not read_data(path).is_empty():
		if DirAccess.copy_absolute(path, path + ".bak.tmp") != OK or FileAccess.get_sha256(path + ".bak.tmp") != current or DirAccess.rename_absolute(path + ".bak.tmp", path + ".bak") != OK:
			return "Could not preserve the previous progress. Nothing was replaced."
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return "Practice progress could not be saved."
	file.store_string(text)
	file.flush()
	var error := file.get_error()
	file.close()
	if error == OK:
		error = DirAccess.rename_absolute(path + ".tmp", path)
	if error == OK:
		loaded_hash = text.sha256_text()
	return "" if error == OK else "Practice progress could not be saved."
