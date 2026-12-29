class_name LongNight
extends RefCounted
## The Long Night: one house after the other without going home, each a bit harder and stranger than the last.
## Three strikes, or the sunrise after the last house, end it. This is the book-keeping: the host decides,
## and everybody has the same "run", because it travels along with every job (see Net.job_args).

const HOUSES := 8
const STRIKES := 3
## For the first house, the second, and so on.
const ITEMS := [3, 4, 4, 5, 5, 6, 6, 7]
const ROOMS := [1, 2, 2, 2, 3, 3, 4, 4]
const TWISTS := [0, 1, 1, 2, 2, 2, 3, 3]
const LESS_SECONDS := 5.0
const SHORTEST := 45.0
const MORE_PAY := 0.15
## How much faster and sharper the owner of every next house is, on top of who they are.
const GRUMPY_SPEED := 0.03
const GRUMPY_EYES := 0.03
const MOMENTS := 4
## For how many houses went well.
const RANKS := [
	["Professional Doorbell", "Everybody knows when you are there."],
	["Lost Tourist", "Saw one nice house. Has no pictures."],
	["Apprentice Tiptoer", "The floor is starting to respect you."],
	["Sock Drawer Detective", "Knows where everything goes. Mostly."],
	["Regional Wardrobe Expert", "Has hidden in the finest furniture."],
	["Duke of Tiptoe", "Dukes do not knock things over. Much."],
	["Professor of Put-It-Back", "Teaches lamps where they live."],
	["Nearly a Legend", "Grandpas tell each other about you."],
	["The One Nobody Ever Saw", "Who? Exactly."],
]
const FLAWLESS := ["Ghost with a Day Job", "The whole night, and not one strike. Do you even exist?"]

## The night that is going on, or nothing.
static var run := {}
## Experience of this player only: not everybody learns equally fast.
static var _xp := 0


static func is_on() -> bool:
	return not run.is_empty()


static func fresh(night_seed: int) -> Dictionary:
	return {"seed": night_seed, "order": _route(night_seed), "number": 1, "strikes": 0, "money": 0, "perks": [], "stops": [], "moments": []}


## Mostly from sleepy owners to sharp ones. One house sleeps in peace every night.
static func _route(night_seed: int) -> Array:
	var random := RandomNumberGenerator.new()
	random.seed = night_seed
	var found := []
	for id: String in Houses.open():
		found.append([Houses.ALL[id]["speed"] + random.randf() * 0.25, id])
	found.pop_at(random.randi() % found.size())
	found.sort_custom(func(a, b): return a[0] < b[0])
	return found.map(func(pair): return pair[1])


static func house_of(of: Dictionary) -> String:
	return of["order"][of["number"] - 1]


static func items_of(of: Dictionary) -> int:
	return ITEMS[of["number"] - 1] + int(of["perks"].has("ruler"))


static func twists_of(of: Dictionary) -> Array:
	var random := RandomNumberGenerator.new()
	random.seed = hash([of["seed"], of["number"], "twists"])
	var left := Night.TWISTS.keys().filter(func(id): return id != "calm")
	var found := []
	for i in mini(TWISTS[of["number"] - 1] + int(of["perks"].has("danger")), left.size()):
		found.append(left.pop_at(random.randi() % left.size()))
	return found


## Everything the crew needs to know about the next house.
static func job_args(of: Dictionary) -> Dictionary:
	var number: int = of["number"]
	var twists := twists_of(of)
	return {"run": of, "house": house_of(of), "seed": hash([of["seed"], number]), "round": number + 1,
		"items": items_of(of), "rooms": ROOMS[number - 1],
		"twist": twists[0] if not twists.is_empty() else "calm", "also": twists.slice(1),
		"photo_seconds": Career.photo_seconds(),
		"round_seconds": maxf(SHORTEST, Career.round_seconds() - LESS_SECONDS * (number - 1)) + (Perks.LATE_SECONDS if of["perks"].has("rooster") else 0.0)}


static func pay_factor(of: Dictionary) -> float:
	return (1.0 + MORE_PAY * (of["number"] - 1)) * (Perks.ROOSTER_CUT if of["perks"].has("rooster") else 1.0) * (Perks.DANGER_PAY if of["perks"].has("danger") else 1.0)


## A strike is for being caught, or when more than a third of the things are in the wrong place.
static func is_strike(results: Array, caught: bool) -> bool:
	return caught or results.filter(func(result): return result["grade"] == "WRONG").size() * 3 > results.size()


## Writes down how this house went.
static func book(of: Dictionary, results: Array, caught: bool, pay: int, xp: int) -> void:
	var strike := is_strike(results, caught)
	of["stops"].append({"house": house_of(of), "pay": pay, "strike": strike, "caught": caught})
	of["strikes"] += int(strike)
	of["money"] += pay
	_xp += xp


static func is_over(of: Dictionary) -> bool:
	return of["strikes"] >= STRIKES or of["stops"].size() >= HOUSES


static func offers(of: Dictionary) -> Array:
	return Perks.offer(of["perks"], of["strikes"], hash([of["seed"], of["number"], "perks"]))


## Takes a perk along, and drives on to the next house.
static func go_on(of: Dictionary, perk: String) -> void:
	of["perks"].append(perk)
	if perk == "lawyer":
		of["strikes"] = maxi(0, of["strikes"] - 1)
		of["money"] = floori(of["money"] * Perks.LAWYER_CUT)
	of["number"] += 1


## Houses that went well.
static func score(of: Dictionary) -> int:
	return of["stops"].filter(func(stop): return not stop["strike"]).size()


static func rank(of: Dictionary) -> Array:
	return FLAWLESS if score(of) == HOUSES else RANKS[mini(score(of), RANKS.size() - 1)]


## The best ones, and not twice the same kind if there is something else.
static func best_moments(of: Dictionary) -> Array:
	var left: Array = of["moments"].duplicate()
	left.sort_custom(func(a, b): return a["score"] > b["score"])
	var found := []
	for is_picky: bool in [true, false]:
		for moment: Dictionary in left:
			if found.size() < MOMENTS and not found.has(moment) and not (is_picky and found.any(func(other): return other["kind"] == moment["kind"])):
				found.append(moment)
	return found.map(func(moment): return moment["text"])


# --- being paid ---

## Every job starts with this. Anything that is not a part of this night ends it.
static func arrive(args: Dictionary) -> void:
	if not args.has("run"):
		settle()
		return
	if is_on() and run["seed"] != args["run"]["seed"]:
		settle()
	run = args["run"].duplicate(true)


## Ends the night and pays for it, once. Also when somebody leaves in the middle.
## Returns the best night so far, and whether this one is better.
static func settle() -> Dictionary:
	var done := run
	run = {}
	var best: Dictionary = Career.records.get("long_night", {})
	if done.is_empty() or done["stops"].is_empty():
		_xp = 0
		return {"best": best, "is_record": false}
	Career.money += done["money"]
	Career.xp += _xp
	_xp = 0
	var mine := {"houses": score(done), "money": done["money"], "rank": rank(done)[0]}
	var is_record := best.is_empty() or [mine["houses"], mine["money"]] > [best["houses"], best["money"]]
	if is_record:
		Career.records["long_night"] = mine
	Career.save()
	return {"best": best, "is_record": is_record}
