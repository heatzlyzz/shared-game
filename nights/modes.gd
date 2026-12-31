class_name Modes
extends RefCounted
## The ways to play a job. The host picks one at the door of a house, and it travels along in Net.job_args.
## The Long Night and the job of the day are on the same page, but bring their own rules (see NightShift).

const ALL := {
	"classic": {"name": "Classic", "short": "Look, remember, put it back.", "color": Color("f7ead0"), "pay": 1.0,
		"about": "Study the photos, then put every stolen thing back where it was. From job 2 on there may be something huge."},
	"moving": {"name": "Moving Day", "short": "Two huge things to carry.", "color": Color("f2a08c"), "pay": 1.2,
		"about": "A couch and a piano! Alone you can only drag them, and that is loud. Two of you can lift. Pays 20% more."},
	"witness": {"name": "Eyewitness", "short": "One sees, the others carry.", "color": Color("a9d8e8"), "pay": 1.5, "crew": 2,
		"about": "Only one of you sees the photos, and that one has no hands free. Explain it to the others! Pays 50% more."},
	"rush": {"name": "Rush Hour", "short": "Every right spot buys time.", "color": Color("ffd166"), "pay": 1.3,
		"about": "The night is almost over. Everything you put in the right spot gives you 20 more seconds. Pays 30% more."},
	"chaos": {"name": "Chaos Night", "short": "Three strange things at once.", "color": Color("c3a5e6"), "pay": 1.0,
		"about": "Thunder, balloons, sleepwalkers... three strange things in one night. Every one of them pays extra."},
	"fright": {"name": "Fright Night", "short": "A ghost, and no lights on.", "color": Color("3d3470"), "pay": 1.5, "is_dark": true,
		"about": "All lamps are off, and somebody in a bedsheet floats through the walls. Your flashlight scares him, but it wakes suspicion. Pays 50% more."},
	"relaxed": {"name": "Sweet Dreams", "short": "Nobody wakes up. No hurry.", "color": Color("a8dcb5"), "pay": 0.5,
		"about": "Everybody took a sleeping pill. Make all the noise you want, and take your time. Pays half."},
	"long": {"name": "The Long Night", "short": "8 houses. 3 strikes.", "color": Color("5a66b0"), "is_dark": true,
		"about": "Eight houses in a row, each one harder. Take one odd thing along after every house. No house of your own needed."},
	"daily": {"name": "Job of the Day", "short": "One try, same for everybody.", "color": Color("ffe9a8"),
		"about": "The same job for every burglar in the world. Your first try today counts, and a new one comes at midnight."},
}
const RUSH_SECONDS := 70.0
const RUSH_STAIRS := 15.0
const RUSH_BONUS := 20.0
const RELAXED_SECONDS := 1800.0
const WITNESS_SECONDS := 30.0
const WITNESS_LOOKS := 9
const CHAOS := 3
## How often there is something huge in a normal job.
const HUGE_ALONE := 0.4
const HUGE_WITH_FRIENDS := 0.75


## The mode of the job that is going on.
static func now() -> String:
	return Net.job_args.get("mode", "classic")


static func pay() -> float:
	return ALL[now()].get("pay", 1.0)


static func can_play(mode: String, crew: int) -> bool:
	return crew >= ALL[mode].get("crew", 1)


## The one who sees the photos in Eyewitness, or 0. When they leave, everybody else gets to see them.
static func witness() -> int:
	var id: int = Net.job_args.get("witness", 0)
	return id if Net.players.has(id) else 0


## Everything all computers need to know about this job.
static func job_args(house: String, mode: String) -> Dictionary:
	var night_seed := randi()
	var round_number := Career.round_number
	var crew := Net.players.size()
	var random := RandomNumberGenerator.new()
	random.seed = hash([night_seed, "mode"])
	var args := {"house": house, "seed": night_seed, "round": round_number, "mode": mode, "big": 0,
		"photo_seconds": Career.photo_seconds(), "round_seconds": Career.round_seconds()}
	match mode:
		"classic":
			if round_number == 2 or round_number > 2 and random.randf() < (HUGE_ALONE if crew < 2 else HUGE_WITH_FRIENDS):
				args["big"] = 1
		"moving":
			args["big"] = 2
			args["items"] = clampi(2 + round_number, 4, 6)
			args["rooms"] = 3
		"witness":
			var ids := Net.players.keys()
			ids.sort()
			args["witness"] = ids[round_number % ids.size()]
			args["round_seconds"] += WITNESS_SECONDS
		"rush":
			args["rooms"] = 4
			args["seconds"] = RUSH_SECONDS + RUSH_STAIRS * (HousePlan.stories(house) - 1)
		"chaos":
			var twists := Night.TWISTS.keys().filter(func(id): return id != "calm")
			var picked := []
			for i in CHAOS:
				picked.append(twists.pop_at(random.randi() % twists.size()))
			args["twist"] = picked[0]
			args["also"] = picked.slice(1)
		"fright":
			args["twist"] = "haunted"
		"relaxed":
			args["twist"] = "calm"
			args["seconds"] = RELAXED_SECONDS
	return args


# --- the save ---

static func last() -> String:
	var id: String = Career.records.get("mode", {}).get("id", "classic")
	return id if ALL.has(id) else "classic"


static func remember(mode: String) -> void:
	Career.records["mode"] = {"id": mode}
	Career.save()


## The most money ever made in one night of this mode.
static func best(mode: String) -> int:
	return Career.records.get("mode_best", {}).get(mode, 0)


static func book(pay_now: int) -> void:
	var kept: Dictionary = Career.records.get("mode_best", {})
	kept[now()] = maxi(kept.get(now(), 0), pay_now)
	Career.records["mode_best"] = kept
