class_name Moments
extends RefCounted
## Picks the funniest moment of a tape, finds a camera for it and writes something underneath.

## Things this many seconds apart belong together.
const TOGETHER := 2.5
## Below this it was simply a quiet night, and there is no replay.
const GOOD_ENOUGH := 4.0
## What happens somewhere else counts less.
const NEAR := 7.0
const ELSEWHERE := 0.6
const AGAIN := 0.5
const VARIETY := 0.18
## So many of the best ones may fail for want of a camera.
const TRIES := 8
## %1: who did it. %2: the thing, or whoever it happened to.
const CAPTIONS := {
	"bonk": ["Door frame: 1. %1: 0.", "%1 forgot how doors work.", "Measure twice, bonk once.", "The door was there all along."],
	"fall": ["%1 lost to the %2.", "The %2 started it.", "Sneaky. Very sneaky.", "%1 meets the %2."],
	"wake": ["Good morning, %2!", "%1 turned out to be an alarm clock.", "%2 has some questions."],
	"sleepwalker": ["Never wake a sleepwalker. Oops.", "%2 was having such a nice dream.", "Traffic accident in the hallway."],
	"seen": ["%2 sees everything.", "%1 was just passing by.", "Pretend to be a lamp."],
	"caught": ["%1 was only bringing it back!", "%2: 1. %1: 0.", "Smile, %1. You are on camera."],
	"close": ["Nobody in here. Just furniture.", "%1 stopped breathing for a while.", "%2 is getting warmer..."],
	"hit": ["Sorry, %2!", "%1 returned it to %2. Quickly.", "Special delivery for %2."],
	"throw": ["Express delivery by %1.", "The %2 can fly!", "%1 does not read \"fragile\"."],
	"drop": ["The %2 slipped.", "%1 has butter fingers.", "Gravity works. We checked."],
	"call": ["Wrong number.", "%2 has questions.", "It was for %2.", "%1 let it ring twice."],
	"steal": ["Finders keepers.", "%2: 1. Burglars: 0.", "Who is the thief now?", "%2 wanted one too."],
	"bark": ["%2 would like a word.", "%1 made a friend. Almost.", "%2 is on duty."],
}
## For when several things went wrong at once.
const CHAOS := ["Everything under control.", "%1 had a plan. This was not it.", "Quiet as a brass band.", "One small step, one big mess."]
const AND_AWAKE := ["...and good morning, %3!", "...%3 heard that.", "...and %3 is up."]


## {} when nothing was funny enough, or no camera saw it.
static func best(tape: NightTape) -> Dictionary:
	var found := []
	for moment in tape.moments:
		if moment["at"] > tape.first_clock() + 0.5:
			found.append([score(moment, tape.moments), moment])
	found.sort_custom(func(a, b): return a[0] > b[0])
	for candidate: Array in found.slice(0, TRIES):
		if candidate[0] < GOOD_ENOUGH:
			break
		var moment: Dictionary = candidate[1]
		var spot := CameraSpots.find(tape, moment)
		if not spot.is_empty():
			return _pick(tape, moment, spot, candidate[0])
	return {}


## Several things at once are funnier, and different things even more. The one in the middle should be a good one itself.
static func score(star: Dictionary, all: Array[Dictionary]) -> float:
	var sum: float = star["points"]
	var seen := {star["kind"]: true}
	for other in all:
		if is_same(other, star) or absf(other["at"] - star["at"]) > TOGETHER:
			continue
		var worth: float = other["points"]
		if seen.has(other["kind"]):
			worth *= AGAIN
		seen[other["kind"]] = true
		sum += worth * (1.0 if other["place"].distance_to(star["place"]) < NEAR else ELSEWHERE)
	return sum * (1.0 + VARIETY * (seen.size() - 1)) + star["points"] * 0.5 - 1.0


static func _pick(tape: NightTape, moment: Dictionary, spot: Dictionary, worth: float) -> Dictionary:
	var job := tape.job
	var random := RandomNumberGenerator.new()
	random.seed = hash([job.night_seed(), roundi(moment["at"] * 10.0)])
	var together := tape.moments.filter(func(other): return absf(other["at"] - moment["at"]) <= TOGETHER)
	var kinds := {}
	for other: Dictionary in together:
		kinds[other["kind"]] = other
	var lines: Array = CHAOS if kinds.size() >= 3 and not kinds.has("caught") else CAPTIONS[moment["kind"]]
	var who: String = tape.person(moment["who"]).get("name", "Somebody")
	var caption: String = lines[random.randi() % lines.size()]
	var picked := moment.duplicate()
	picked.merge({"camera": spot, "score": worth, "date": Time.get_date_dict_from_system(), "left": job.time_left + tape.clock - moment["at"], "number": random.randi_range(3, 98)})
	# A second camera shows who heard it.
	if kinds.has("wake") and moment["kind"] != "wake" and kinds["wake"]["at"] >= moment["at"] - 0.3:
		var bed := CameraSpots.find(tape, kinds["wake"])
		if not bed.is_empty():
			picked["aside"] = {"camera": bed, "at": kinds["wake"]["at"], "place": kinds["wake"]["place"],
				"caption": AND_AWAKE[random.randi() % AND_AWAKE.size()].replace("%3", kinds["wake"]["what"])}
	picked["caption"] = caption.replace("%1", who).replace("%2", moment["what"])
	return picked
