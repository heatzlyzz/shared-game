class_name JobOfTheDay
extends RefCounted
## One job for everybody on earth: house, things and twists come from the date and nothing else, so no internet is needed.
## The first try of the day counts, and is over once it has begun. After that it is for practice.

const PERFECT := 100
const QUIET := 150
const PER_SECOND := 2
const MOST_SPEED := 200
const PHOTO_SECONDS := 14.0
const ROUND_SECONDS := 75.0
const LOOKS := 2
## Points for one dollar.
const DOLLAR := 5
const DAY := 86400
const MONTHS := ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
const VERDICTS := [[0.92, "Flawless. Suspiciously flawless."], [0.75, "Grandpa would shake your hand."], [0.55, "Not bad for somebody in a mask."], [0.3, "They will notice. They will write letters."], [0.0, "Tomorrow is a new day. Luckily."]]

## Tests can pretend it is another day.
static var pretend := ""
## What the save said before today's try, in case the host walks out on us.
static var _before := {}
static var _is_trying := false


static func today() -> String:
	return pretend if pretend != "" else Time.get_date_string_from_system()


## "28 December"
static func nice(day: String) -> String:
	var date := Time.get_datetime_dict_from_datetime_string(day, false)
	return "%d %s" % [date["day"], MONTHS[date["month"] - 1]]


## The same on every computer. All nine houses get their turn before one comes back.
static func plan(day: String) -> Dictionary:
	var number := floori(Time.get_unix_time_from_datetime_string(day) / float(DAY))
	var count := Houses.open().size()
	var houses := _shuffled(Houses.open(), hash("round %d" % floori(number / float(count))))
	var twists := _shuffled(Night.TWISTS.keys().filter(func(id): return id != "calm"), hash("twists " + day))
	var random := RandomNumberGenerator.new()
	random.seed = hash("job " + day)
	return {"house": houses[number % count], "twists": twists.slice(0, random.randi_range(1, 2)), "items": random.randi_range(5, 7), "rooms": random.randi_range(4, 5), "seed": hash("things " + day)}


static func _shuffled(list: Array, with_seed: int) -> Array:
	var random := RandomNumberGenerator.new()
	random.seed = with_seed
	var left := list.duplicate()
	var found := []
	while not left.is_empty():
		found.append(left.pop_at(random.randi() % left.size()))
	return found


static func job_args(day: String) -> Dictionary:
	var what := plan(day)
	return {"daily": day, "house": what["house"], "seed": what["seed"], "round": 5, "items": what["items"], "rooms": what["rooms"],
		"twist": what["twists"][0], "also": what["twists"].slice(1), "photo_seconds": PHOTO_SECONDS, "round_seconds": ROUND_SECONDS}


## The lines on the bill, as pairs of words and points. "seconds" is what was left of the night.
static func points(results: Array, caught: bool, was_quiet: bool, seconds: float) -> Array:
	var count := func(grade: String) -> int: return results.filter(func(result): return result["grade"] == grade).size()
	var close: float = results.reduce(func(total, result): return total + (result["share"] if result["grade"] == "CLOSE" else 0.0), 0.0)
	var lines := [["%d x perfect" % count.call("PERFECT"), count.call("PERFECT") * PERFECT], ["%d x a little off" % count.call("CLOSE"), roundi(close * PERFECT)]]
	lines.append(["Nobody woke up", QUIET if was_quiet and not caught else 0])
	var is_all_back: bool = count.call("WRONG") == 0 and not caught
	lines.append(["%d seconds to spare" % roundi(maxf(0.0, seconds)) if is_all_back else "No points for speed", mini(MOST_SPEED, roundi(maxf(0.0, seconds)) * PER_SECOND) if is_all_back else 0])
	if caught:
		lines.append(["Caught! Half of it is gone", -floori(sum(lines) / 2.0)])
	return lines


static func sum(lines: Array) -> int:
	return lines.reduce(func(total, line): return total + line[1], 0)


static func most(items: int) -> int:
	return items * PERFECT + QUIET + MOST_SPEED


static func verdict(score: int, items: int) -> String:
	for step: Array in VERDICTS:
		if score >= step[0] * most(items):
			return step[1]
	return VERDICTS[-1][1]


# --- the save ---

## {day, score, streak, best, best_day}
static func record() -> Dictionary:
	return Career.records.get("daily", {})


## Is the try that counts still to come? Turning back the clock does not help.
static func is_open(day: String) -> bool:
	return day > String(record().get("day", ""))


## Days in a row, up to and with today or yesterday.
static func streak(day: String) -> int:
	return record().get("streak", 0) if not record().is_empty() and _days_between(record()["day"], day) <= 1 else 0


static func _days_between(from: String, to: String) -> int:
	return roundi((Time.get_unix_time_from_datetime_string(to) - Time.get_unix_time_from_datetime_string(from)) / float(DAY))


## The try that counts begins now. Running away does not give it back.
static func begin(day: String) -> void:
	_before = record().duplicate()
	_is_trying = true
	Career.records["daily"] = {"day": day, "score": 0, "streak": streak(day) + 1, "best": _before.get("best", 0), "best_day": _before.get("best_day", "")}
	Career.save()


static func finish(day: String, score: int) -> void:
	var kept := record()
	kept["score"] = score
	if score > kept["best"]:
		kept["best"] = score
		kept["best_day"] = day
	_is_trying = false
	Career.save()


## The host is gone, which is not our fault: the try comes back.
static func forgive() -> void:
	if not _is_trying:
		return
	_is_trying = false
	Career.records["daily"] = _before
	Career.save()


## Somebody left on purpose. It counts as it is.
static func stop() -> void:
	_is_trying = false
