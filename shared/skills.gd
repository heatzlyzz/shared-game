class_name Skills
extends RefCounted
## The skill tree. Every job gives experience, every level gives one point, and points are never lost.

const BRANCHES := {
	"shadow": {"name": "Shadow", "info": "Nobody sees you, nobody hears you.", "color": UiLook.SKY},
	"brain": {"name": "Brains", "info": "Know where everything goes.", "color": UiLook.PINK},
	"hands": {"name": "Hands", "info": "Quick, careful and well paid.", "color": UiLook.SUN},
}
## "needs" is the skill below it in the tree. "at" is its place in the branch: aside, and how high up.
const ALL := {
	"soles": {"branch": "shadow", "name": "Soft soles", "info": "Your footsteps make 40% less noise.", "cost": 1, "needs": "", "at": Vector2(0, 0)},
	"tiptoe": {"branch": "shadow", "name": "Tiptoe turbo", "info": "Sneak 35% faster.", "cost": 1, "needs": "soles", "at": Vector2(-1, 1)},
	"windows": {"branch": "shadow", "name": "Window whisperer", "info": "Open windows twice as fast, and almost without a sound.", "cost": 1, "needs": "soles", "at": Vector2(1, 1)},
	"pajamas": {"branch": "shadow", "name": "Midnight pajamas", "info": "It takes twice as long before they are sure they see you.", "cost": 2, "needs": "tiptoe", "at": Vector2(-1, 2)},
	"talker": {"branch": "shadow", "name": "Smooth talker", "info": "Once a night, talk your way out of being caught.", "cost": 2, "needs": "windows", "at": Vector2(1, 2)},
	"focus": {"branch": "brain", "name": "Good look", "info": "3 more seconds for every photo.", "cost": 1, "needs": "", "at": Vector2(0, 0)},
	"gut": {"branch": "brain", "name": "Gut feeling", "info": "Feel whether you are cold, warm or hot while carrying something.", "cost": 1, "needs": "focus", "at": Vector2(-1, 1)},
	"memory": {"branch": "brain", "name": "Photo memory", "info": "1 more peek at the photo.", "cost": 1, "needs": "focus", "at": Vector2(1, 1)},
	"map": {"branch": "brain", "name": "House map", "info": "The truck computer shows where everybody is, live.", "cost": 2, "needs": "gut", "at": Vector2(-1, 2)},
	"haggler": {"branch": "brain", "name": "Haggler", "info": "Photos on the truck computer cost half.", "cost": 2, "needs": "memory", "at": Vector2(1, 2)},
	"gentle": {"branch": "hands", "name": "Butter gloves", "info": "Things you bump or drop make half the noise.", "cost": 1, "needs": "", "at": Vector2(0, 0)},
	"quick": {"branch": "hands", "name": "Quick feet", "info": "Walk 15% faster inside.", "cost": 1, "needs": "gentle", "at": Vector2(-1, 1)},
	"steady": {"branch": "hands", "name": "Steady hands", "info": "A little further off still counts as perfect.", "cost": 1, "needs": "gentle", "at": Vector2(1, 1)},
	"insured": {"branch": "hands", "name": "Un-insurance", "info": "Half of the time, a mistake costs you no upgrade.", "cost": 2, "needs": "quick", "at": Vector2(-1, 2)},
	"tips": {"branch": "hands", "name": "Big tipper", "info": "Every job pays 20% more.", "cost": 2, "needs": "steady", "at": Vector2(1, 2)},
}
const PERFECT_XP := 10
const CLOSE_XP := 4
const STAR_XP := 15


static func has(id: String) -> bool:
	return Career.skills.has(id)


## Does the player with this peer id know it?
static func knows(peer: int, id: String) -> bool:
	return Net.players.has(peer) and Net.players[peer].get("skills", []).has(id)


## Does anybody in the crew know it? The answer is the same on every computer.
static func crew_knows(id: String) -> bool:
	return Net.players.keys().any(func(peer): return knows(peer, id))


## Experience to get from this level to the next.
static func xp_for(from_level: int) -> int:
	return 65 + 15 * from_level


static func level(xp: int) -> int:
	var reached := 1
	while xp >= xp_for(reached):
		xp -= xp_for(reached)
		reached += 1
	return reached


## How far along the level is, as [experience in this level, needed for the next].
static func progress(xp: int) -> Array[int]:
	var at := 1
	while xp >= xp_for(at):
		xp -= xp_for(at)
		at += 1
	return [xp, xp_for(at)]


static func points() -> int:
	if Career.skills.size() == ALL.size():
		return 0
	var spent := 0
	for id in Career.skills:
		spent += ALL[id]["cost"]
	return level(Career.xp) - 1 - spent


static func is_reachable(id: String) -> bool:
	return ALL[id]["needs"] == "" or has(ALL[id]["needs"])


static func can_learn(id: String) -> bool:
	return not has(id) and is_reachable(id) and points() >= ALL[id]["cost"]


static func learn(id: String) -> bool:
	if not can_learn(id):
		return false
	Career.skills.append(id)
	Career.save()
	Net.share_skills()
	var branch: String = ALL[id]["branch"]
	if ALL.keys().filter(func(other): return ALL[other]["branch"] == branch).all(has):
		Settings.win_trophy("skills")
	return true


## Experience for a finished night. Harder houses teach more.
static func earned(results: Array, stars: Array[bool], pay_factor: float) -> int:
	var sum := STAR_XP * stars.count(true)
	for result in results:
		sum += {"PERFECT": PERFECT_XP, "CLOSE": CLOSE_XP, "WRONG": 0}[result["grade"]]
	return roundi(sum * sqrt(pay_factor))


## Only skills that exist, for what friends or a save file claim.
static func clean(from: Variant) -> Array:
	var kept := []
	if from is Array:
		for id in from:
			if id is String and ALL.has(id) and not kept.has(id):
				kept.append(id)
	return kept
