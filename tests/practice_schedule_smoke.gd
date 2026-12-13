extends SceneTree
## Practice spacing and progress storage, without loading anatomy: box moves and
## intervals, due dates, which items a session picks, the days-in-a-row count, and a
## progress file that round-trips, rejects bad data and keeps an unreadable copy.

const Schedule = preload("res://scripts/practice_schedule.gd")
const Store = preload("res://scripts/practice_store.gd")

var failures := 0


func check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		failures += 1


func _initialize() -> void:
	call_deferred("run")


func keys(prefix: String, count: int) -> Array[String]:
	var result: Array[String] = []
	for i in count:
		result.append("%s%02d" % [prefix, i])
	return result


func run() -> void:
	# Boxes and intervals.
	var day := Schedule.day_number(2026, 12, 12)
	check(Schedule.day_number(2026, 12, 13) == day + 1 and Schedule.day_number(2027, 1, 1) == day + 20, "Day numbers count calendar days")
	var entry := Schedule.new_entry()
	check(Schedule.is_due(entry, day), "A new entry is due at once")
	var expected_due := [1, 3, 7, 16, 35, 35]
	for i in expected_due.size():
		entry = Schedule.answer(entry, true, day)
		check(int(entry.box) == mini(i + 1, 5), "A right answer moves up one box, to at most 5")
		check(int(entry.due) == day + int(expected_due[i]), "Box %d comes back after %d days" % [entry.box, expected_due[i]])
	check(int(entry.seen) == 6 and int(entry.correct) == 6 and int(entry.last) == day, "Answers are counted")
	entry = Schedule.answer(entry, false, day + 40)
	check(int(entry.box) == 1 and int(entry.due) == day + 41 and int(entry.correct) == 6 and int(entry.seen) == 7, "A wrong answer drops to box 1, due the next day")
	check(not Schedule.is_due(entry, day + 40) and Schedule.is_due(entry, day + 41), "Due from its due day on")

	# Session picking.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var all := keys("new", 30)
	var first := Schedule.pick({}, all, day, 10, rng)
	check(first.size() == 10, "With nothing due, a first session is all new items")
	var unique := {}
	for key in first:
		unique[key] = true
	check(unique.size() == 10, "No item appears twice in a session")
	var entries := {}
	var due := keys("due", 6)
	for i in due.size():
		entries[due[i]] = {"box": 2, "due": day - i, "seen": 1, "correct": 1, "last": day - 5}
	var later := keys("later", 5)
	for i in later.size():
		entries[later[i]] = {"box": 3, "due": day + 1 + i, "seen": 2, "correct": 2, "last": day - 1}
	var candidates: Array[String] = due + later + keys("new", 20)
	var mixed := Schedule.pick(entries, candidates, day, 10, rng)
	var counts := {"due": 0, "later": 0, "new": 0}
	for key in mixed:
		counts[key.rstrip("0123456789")] += 1
	check(mixed.size() == 10 and counts.due == 6 and counts.new == 3 and counts.later == 1, "Due items first, at most 3 new, then the soonest not-yet-due item: %s" % str(counts))
	check(mixed.has("later00") and not mixed.has("later01"), "Items not yet due are taken soonest first")
	var many_due := {}
	for key in keys("due", 14):
		many_due[key] = {"box": 1, "due": day - int(key.right(2)), "seen": 1, "correct": 0, "last": day - 20}
	var oldest := Schedule.pick(many_due, keys("due", 14), day, 10, rng)
	check(oldest.size() == 10 and oldest.has("due13") and not oldest.has("due00") and not oldest.has("due03"), "When more are due than fit, the oldest come first")
	check(Schedule.pick(entries, [] as Array[String], day, 10, rng).is_empty(), "No candidates give an empty session")
	var short := Schedule.pick({}, keys("new", 4), day, 10, rng)
	check(short.size() == 4, "A small pool gives a short session")

	# Days in a row.
	check(Schedule.streak_after(0, -1, day) == 1, "The first day practised starts a run of 1")
	check(Schedule.streak_after(4, day - 1, day) == 5, "Practising the next day extends the run")
	check(Schedule.streak_after(4, day, day) == 4, "Practising again the same day keeps the run")
	check(Schedule.streak_after(4, day - 2, day) == 1, "A missed day starts again at 1")

	# Storage round trip.
	var path := "user://practice-test-" + Crypto.new().generate_random_bytes(8).hex_encode() + ".json"
	var store := Store.new()
	store.path = path
	check(store.load_progress().is_empty() and store.items.is_empty(), "A missing file is an empty start")
	store.items["find:anatomy.aorta|aorta"] = Schedule.answer(Schedule.new_entry(), true, day)
	store.streak = 3
	store.last_day = day
	store.days = 9
	check(store.save().is_empty() and FileAccess.file_exists(path), "Progress saves")
	var reread := Store.new()
	reread.path = path
	check(reread.load_progress().is_empty(), "Saved progress reads back without a notice")
	check(reread.items == store.items and reread.streak == 3 and reread.last_day == day and reread.days == 9, "Saved progress reads back unchanged")
	store.days += 1
	check(store.save().is_empty(), "The same writer can save repeatedly")
	check("changed elsewhere" in reread.save(), "A stale writer cannot overwrite progress")
	check(reread.load_progress().is_empty() and reread.days == store.days, "The newer progress survives")
	var portable := ProjectSettings.globalize_path(path + ".export.json")
	check(store.export_progress(portable).is_empty() and not store.export_progress(portable).is_empty(), "Export never replaces another file")
	check(DirAccess.make_dir_absolute(path + ".lock") == OK and store.save().is_empty(), "Abandoned empty lock recovered")
	var owner := store.acquire(path + ".lock")
	check(not owner.is_empty() and "locked" in store.save(), "Live writer stays protected")
	DirAccess.remove_absolute(owner)
	DirAccess.remove_absolute(path + ".lock")
	store.days += 3
	check(store.replace_progress(portable).is_empty() and store.days == reread.days, "Portable progress imports")
	check(not store.replace_progress(portable + ".invalid").is_empty() and store.days == reread.days, "Failed import leaves progress intact")
	for key in reread.items["find:anatomy.aorta|aorta"]:
		check(reread.items["find:anatomy.aorta|aorta"][key] is int, "Read values are whole numbers: " + key)

	# Invalid data is refused, and an unreadable file is copied aside first.
	check(not Store.valid({"schema_version": 1, "items": {"x": {"box": 6, "due": 0, "seen": 0, "correct": 0, "last": 0}}, "streak": 0, "last_day": 0, "days": 0}), "A box above 5 is invalid")
	check(not Store.valid({"schema_version": 1, "items": {"x": {"box": 1, "due": 0, "seen": 1, "correct": 2, "last": 0}}, "streak": 0, "last_day": 0, "days": 0}), "More right answers than answers is invalid")
	check(not Store.valid({"schema_version": 2, "items": {}, "streak": 0, "last_day": 0, "days": 0}), "An unknown schema version is invalid")
	check(not Store.valid({"schema_version": 1, "items": {"x": {"box": 1.5, "due": 0, "seen": 1, "correct": 1, "last": 0}}, "streak": 0, "last_day": 0, "days": 0}), "Fractional values are invalid")
	var broken := FileAccess.open(path, FileAccess.WRITE)
	broken.store_string("{not json")
	broken.close()
	var damaged := Store.new()
	damaged.path = path
	var notice := damaged.load_progress()
	check("Recovered" in notice and damaged.items == store.items, "A damaged file recovers the last good backup")
	check(FileAccess.file_exists(path + ".unreadable") and FileAccess.get_file_as_string(path + ".unreadable") == "{not json", "The unreadable file is kept as a copy")
	damaged.items["name:anatomy.aorta|aorta"] = Schedule.new_entry()
	check(damaged.save().is_empty() and Store.valid(JSON.parse_string(FileAccess.get_file_as_string(path))), "Progress saves again after the copy is kept")
	var memory := Store.new()
	memory.path = path + ".never"
	memory.persist = false
	memory.items["x"] = Schedule.new_entry()
	check(memory.save().is_empty() and not FileAccess.file_exists(path + ".never"), "In-memory progress writes nothing")
	for file in [path, path + ".unreadable", path + ".bak", portable]:
		DirAccess.remove_absolute(file)

	if failures == 0:
		print("PASS practice schedule and store")
	quit(1 if failures else 0)
