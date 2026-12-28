class_name Gear
extends RefCounted
## Things from the burglar shop. Bought once, kept for good. "info" is what it does, "how" is how to use it.
## Ask has() for the player here, knows() for anybody in the crew.

const ALL := {
	"ladder": {"name": "Trusty ladder", "cost": 120, "info": "Climb in through upstairs windows.", "how": "Hold E below a window upstairs."},
	"oil_can": {"name": "Squeak-ex oil", "cost": 60, "info": "Loose floorboards never creak under your feet.", "how": "Works by itself."},
	"treats": {"name": "Big bag of treats", "cost": 80, "info": "The crew starts every night with 3 more dog treats.", "how": "Q near the dog."},
	"perfume": {"name": "Eau de Bacon", "cost": 100, "info": "You smell like breakfast: the dog lets you come twice as close.", "how": "Works by itself."},
	"claw": {"name": "Grabby arm", "cost": 140, "info": "Pick up and place things from much further away.", "how": "Works by itself."},
	"stethoscope": {"name": "Snore-o-scope", "cost": 160, "info": "See grandpa's heartbeat through the walls when he is near.", "how": "Works by itself."},
	"goggles": {"name": "Owl goggles", "cost": 220, "info": "See in the dark without turning on a light.", "how": "Press N to put them on."},
	"music_box": {"name": "Sheep music box", "cost": 260, "info": "Once a night, just before grandpa would wake up, it lulls him back to sleep.", "how": "Works by itself, for the whole crew."},
	"lampshade": {"name": "Lampshade hat", "cost": 300, "info": "Stand still and grandpa thinks you are a lamp, unless he comes really close.", "how": "Do not move a muscle!"},
}
const MORE_TREATS := 3
## Seconds without moving before somebody looks like a lamp, and from how close he still sees through it.
const LAMP_SECONDS := 0.8
const LAMP_DISTANCE := 1.7


static func has(id: String) -> bool:
	return Career.gear.has(id) or Burglars.brings(Career.look["who"], id)


## Does the player with this peer id have it?
static func knows(peer: int, id: String) -> bool:
	return Net.players.has(peer) and (Net.players[peer].get("gear", []).has(id) or Burglars.brings(Burglars.of(peer), id))


## Does anybody in the crew have it? The answer is the same on every computer.
static func crew_knows(id: String) -> bool:
	return Net.players.keys().any(func(peer): return knows(peer, id))


## Only things that exist, for what friends or a save file claim.
static func clean(from: Variant) -> Array:
	var kept := []
	if from is Array:
		for id in from:
			if id is String and ALL.has(id) and not kept.has(id):
				kept.append(id)
	return kept
