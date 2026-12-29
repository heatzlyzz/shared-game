class_name Skills
extends RefCounted
## The skill tree. Every job gives experience, every level gives one point, and points are never lost.

const BRANCHES := {
	"shadow": {"name": "Shadow", "info": "Nobody sees you, nobody hears you.", "color": UiLook.SKY},
	"brain": {"name": "Brains", "info": "Know where everything goes.", "color": UiLook.PINK},
	"hands": {"name": "Hands", "info": "Quick, careful and precise.", "color": UiLook.SUN},
	"charm": {"name": "Charm", "info": "Dogs, grandpas and good excuses.", "color": Color("ff8a66")},
	"business": {"name": "Business", "info": "Crime does not pay. This does.", "color": UiLook.MINT},
}
## Six skills in every branch, always in this order: the first one, two rows of two, and the big one at the end.
## "needs" is what leads to it. One of those is enough.
const ALL := {
	"soles": {"branch": "shadow", "name": "Soft soles", "info": "Your footsteps make 40% less noise.", "cost": 1, "needs": []},
	"tiptoe": {"branch": "shadow", "name": "Tiptoe turbo", "info": "Sneak 35% faster.", "cost": 1, "needs": ["soles"]},
	"windows": {"branch": "shadow", "name": "Window whisperer", "info": "Open windows twice as fast, and almost without a sound.", "cost": 1, "needs": ["soles"]},
	"pajamas": {"branch": "shadow", "name": "Midnight pajamas", "info": "It takes twice as long before they are sure they see you.", "cost": 2, "needs": ["tiptoe"]},
	"climber": {"branch": "shadow", "name": "Slippery eel", "info": "Climb through windows twice as fast.", "cost": 1, "needs": ["windows"]},
	"ghost": {"branch": "shadow", "name": "Living ghost", "info": "They have to come 25% closer before they can see you.", "cost": 3, "needs": ["pajamas", "climber"]},

	"focus": {"branch": "brain", "name": "Good look", "info": "2 more seconds per room at every peek, for the whole crew.", "cost": 1, "needs": []},
	"gut": {"branch": "brain", "name": "Gut feeling", "info": "Feel whether you are cold, warm or hot while carrying something.", "cost": 1, "needs": ["focus"]},
	"memory": {"branch": "brain", "name": "Photo memory", "info": "1 more peek at the photo.", "cost": 1, "needs": ["focus"]},
	"map": {"branch": "brain", "name": "House map", "info": "The truck computer shows where everybody is, live.", "cost": 2, "needs": ["gut"]},
	"haggler": {"branch": "brain", "name": "Haggler", "info": "Photos on the truck computer cost half.", "cost": 2, "needs": ["memory"]},
	"recall": {"branch": "brain", "name": "Total recall", "info": "1 more peek, and every peek lasts twice as long.", "cost": 3, "needs": ["map", "haggler"]},

	"gentle": {"branch": "hands", "name": "Butter gloves", "info": "Things you bump or drop make half the noise.", "cost": 1, "needs": []},
	"quick": {"branch": "hands", "name": "Quick feet", "info": "Walk 15% faster inside.", "cost": 1, "needs": ["gentle"]},
	"steady": {"branch": "hands", "name": "Steady hands", "info": "A little further off still counts as perfect, for the whole crew.", "cost": 1, "needs": ["gentle"]},
	"fuse": {"branch": "hands", "name": "Fuse fingers", "info": "Light switches make no sound, and nobody comes to look at the dark.", "cost": 1, "needs": ["quick"]},
	"arms": {"branch": "hands", "name": "Long arms", "info": "Pick things up and put them down from 35% further away.", "cost": 1, "needs": ["steady"]},
	"magnet": {"branch": "hands", "name": "Magic touch", "info": "What you put down close to its place slides to the perfect spot.", "cost": 3, "needs": ["fuse", "arms"]},

	"animal": {"branch": "charm", "name": "Dog person", "info": "You can come 40% closer before the dog growls.", "cost": 1, "needs": []},
	"belly": {"branch": "charm", "name": "Who's a good boy?", "info": "The dog growls twice as long before it barks at you.", "cost": 1, "needs": ["animal"]},
	"songbird": {"branch": "charm", "name": "Songbird", "info": "Whistle twice as often. It lures them just as well with half the noise.", "cost": 1, "needs": ["animal"]},
	"lullaby": {"branch": "charm", "name": "Lullaby", "info": "The noise meter calms down 50% faster, for the whole crew.", "cost": 2, "needs": ["belly"]},
	"talker": {"branch": "charm", "name": "Smooth talker", "info": "Once a night, talk your way out of being caught.", "cost": 2, "needs": ["songbird"]},
	"sandman": {"branch": "charm", "name": "Sandman", "info": "The first time all that noise should wake them up, they turn over and sleep on. Helps the whole crew.", "cost": 3, "needs": ["lullaby", "talker"]},

	"school": {"branch": "business", "name": "Night school", "info": "Every night gives 25% more experience.", "cost": 1, "needs": []},
	"early": {"branch": "business", "name": "Early bird", "info": "15 more seconds before sunrise, for the whole crew.", "cost": 1, "needs": ["school"]},
	"bargain": {"branch": "business", "name": "Bargain hunter", "info": "Camera, memory and watch upgrades cost 20% less.", "cost": 1, "needs": ["school"]},
	"tips": {"branch": "business", "name": "Big tipper", "info": "Every job pays 20% more.", "cost": 2, "needs": ["early"]},
	"insured": {"branch": "business", "name": "Un-insurance", "info": "Half of the time, a mistake costs you no upgrade.", "cost": 2, "needs": ["bargain"]},
	"lawyer": {"branch": "business", "name": "Good lawyer", "info": "Getting caught costs you a tenth of your pay instead of half.", "cost": 3, "needs": ["tips", "insured"]},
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
	return 75 + 5 * from_level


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
	return ALL[id]["needs"].is_empty() or ALL[id]["needs"].any(has)


## The six skills of a branch, in order.
static func in_branch(branch: String) -> Array:
	return ALL.keys().filter(func(id): return ALL[id]["branch"] == branch)


static func is_mastered(branch: String) -> bool:
	return in_branch(branch).all(has)


static func can_learn(id: String) -> bool:
	return not has(id) and is_reachable(id) and points() >= ALL[id]["cost"]


static func learn(id: String) -> bool:
	if not can_learn(id):
		return false
	Career.skills.append(id)
	Career.save()
	Net.share_skills()
	if is_mastered(ALL[id]["branch"]):
		Settings.win_trophy("skills")
	return true


## Experience for a finished night. Harder houses teach more.
static func earned(results: Array, stars: Array[bool], pay_factor: float) -> int:
	var sum := STAR_XP * stars.count(true)
	for result in results:
		sum += {"PERFECT": PERFECT_XP, "CLOSE": CLOSE_XP, "WRONG": 0}[result["grade"]]
	return roundi(sum * sqrt(pay_factor) * (1.25 if has("school") else 1.0))


## Only skills that exist, for what friends or a save file claim.
static func clean(from: Variant) -> Array:
	var kept := []
	if from is Array:
		for id in from:
			if id is String and ALL.has(id) and not kept.has(id):
				kept.append(id)
	return kept
