extends RefCounted
## Spaced review for Practice mode (ADR 0009): each item sits in a Leitner box from 0
## (new) to 5 (mastered) and comes back after that box's interval. Pure logic: days are
## local calendar day numbers, and nothing here reads files or the scene.

const INTERVALS := [0, 1, 3, 7, 16, 35]
const MAX_BOX := 5
const SESSION_SIZE := 10
const NEW_WHEN_DUE := 3 # New items allowed in a session that also has reviews due.


## Today's local calendar day, counted from 1970-01-01.
static func today() -> int:
	var date := Time.get_date_dict_from_system()
	return day_number(int(date.year), int(date.month), int(date.day))


static func day_number(year: int, month: int, day: int) -> int:
	var seconds := Time.get_unix_time_from_datetime_dict({"year": year, "month": month, "day": day, "hour": 0, "minute": 0, "second": 0})
	return int(floor(seconds / 86400.0))


static func new_entry() -> Dictionary:
	return {"box": 0, "due": 0, "seen": 0, "correct": 0, "last": -1}


static func is_due(entry: Dictionary, day: int) -> bool:
	return int(entry.due) <= day


## The entry after an answer on `day`: a right answer moves it up one box, a wrong one
## back to box 1, and it is next due after the new box's interval.
static func answer(entry: Dictionary, correct: bool, day: int) -> Dictionary:
	var next := entry.duplicate()
	next.seen = int(entry.seen) + 1
	next.correct = int(entry.correct) + (1 if correct else 0)
	next.box = mini(int(entry.box) + 1, MAX_BOX) if correct else 1
	next.due = day + int(INTERVALS[next.box])
	next.last = day
	return next


## Item keys for one session, in priority order (callers shuffle). Due reviews come first, oldest first.
## New items fill the rest, at most NEW_WHEN_DUE when reviews are due. If the session is
## still short, items not yet due come next (soonest first), then any remaining new items.
static func pick(entries: Dictionary, candidates: Array[String], day: int, size: int, rng: RandomNumberGenerator) -> Array[String]:
	var due: Array[String] = []
	var ahead: Array[String] = []
	var fresh: Array[String] = []
	for key in candidates:
		if not entries.has(key):
			fresh.append(key)
		elif is_due(entries[key], day):
			due.append(key)
		else:
			ahead.append(key)
	var by_due := func(a: String, b: String) -> bool:
		var first := int(entries[a].due)
		var second := int(entries[b].due)
		return first < second or (first == second and a < b)
	due.sort_custom(by_due)
	ahead.sort_custom(by_due)
	shuffle(fresh, rng)
	var result: Array[String] = due.slice(0, size)
	var new_allowed := size - result.size() if due.is_empty() else mini(NEW_WHEN_DUE, size - result.size())
	var used := mini(new_allowed, fresh.size())
	result.append_array(fresh.slice(0, used))
	for key in ahead:
		if result.size() >= size:
			break
		result.append(key)
	for key in fresh.slice(used):
		if result.size() >= size:
			break
		result.append(key)
	return result


## Fisher-Yates with the given generator, so tests can fix the order.
static func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held = items[i]
		items[i] = items[j]
		items[j] = held


## Days practised in a row, given the previous streak and last practised day.
static func streak_after(streak: int, last_day: int, day: int) -> int:
	if last_day == day:
		return maxi(streak, 1)
	if last_day == day - 1:
		return streak + 1
	return 1
