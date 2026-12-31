class_name Burglars
extends RefCounted
## Who you can be. Everybody has a body, something they are good at, and clothes they arrive in.
## Who somebody is travels along with their clothes, as look["who"].

const ROOKIE := "rookie"
## "looks" are the clothes that come with them, also for everybody else to wear.
const ALL := {
	"rookie": {"name": "The Rookie", "job": "That is you", "cost": 0, "good": "Learns fast: 10% more experience.", "bad": "",
		"look": {"hat": "beanie", "face": "mask", "outfit": "classic", "back": "sack"}},
	"cat": {"name": "Miss Mittens", "job": "Cat burglar", "cost": 250, "good": "Sneaks 25% faster.", "bad": "The dog notices her sooner.",
		"look": {"hat": "cat", "face": "mask", "outfit": "cat", "back": "tail"},
		"colors": {"Skin": Color("f3c9a8"), "Fold": Color("d99a80"), "Hair": Color("1d1a26"), "HairLight": Color("3a3450"), "Iris": Color("5fbf4a")}},
	"muscle": {"name": "Big Bruno", "job": "The muscle", "cost": 300, "good": "Things he bumps or drops make 60% less noise.", "bad": "Heavy feet: his steps are 30% louder.",
		"look": {"hat": "bandana", "face": "beard", "outfit": "muscle", "back": "none"},
		"colors": {"Skin": Color("b97a55"), "Fold": Color("8f5638"), "Blush": Color("b8644a"), "Hair": Color("2a1c16"), "HairLight": Color("4a3226"), "Iris": Color("5a3a20")}},
	"professor": {"name": "Professor Pocket", "job": "The brains", "cost": 400, "good": "2 more seconds per room at every peek, and 1 more peek.", "bad": "Walks 10% slower.",
		"look": {"hat": "wild", "face": "specs", "outfit": "professor", "back": "none"},
		"colors": {"Skin": Color("f5cdb2"), "Fold": Color("d8987f"), "Hair": Color("e9e6df"), "HairLight": Color("ffffff"), "Iris": Color("4a78b8")}},
	"acrobat": {"name": "Olga Loop", "job": "Circus acrobat", "cost": 450, "good": "Brings her own ladder, and climbs twice as fast.", "bad": "Born to be seen: noticed 15% sooner.", "brings": ["ladder"],
		"look": {"hat": "plume", "face": "stars", "outfit": "acrobat", "back": "ladder"},
		"colors": {"Skin": Color("8a5a40"), "Fold": Color("63392a"), "Blush": Color("a4503f"), "Hair": Color("3a1626"), "HairLight": Color("7a2a4a"), "Iris": Color("7a4a1e")}},
	"granny": {"name": "Nana Knuckles", "job": "Retired, almost", "cost": 600, "good": "Grandpa thinks he knows her: noticed much later. The dog gets 2 more treats.", "bad": "Walks 15% slower.",
		"look": {"hat": "curlers", "face": "specs", "outfit": "granny", "back": "handbag"},
		"colors": {"Skin": Color("f0bfa2"), "Fold": Color("c98a74"), "Hair": Color("b9b4c6"), "HairLight": Color("dcd8e6"), "Iris": Color("6a8fae")}},
	"baker": {"name": "Rollo Dumpling", "job": "Baker of the night shift", "cost": 500, "good": "Leaves a fresh cake behind: the family pays 15% more.", "bad": "Too round to sneak: 15% slower on tiptoe.",
		"look": {"hat": "chef", "face": "none", "outfit": "baker", "back": "pin"},
		"colors": {"Skin": Color("f4b795"), "Fold": Color("cf7f66"), "Hair": Color("d98a3a"), "HairLight": Color("f0b060"), "Iris": Color("6b4a2a")}},
	"dot": {"name": "Dot Quietly", "job": "Librarian", "cost": 550, "good": "Shhh! Everybody's footsteps are 20% quieter.", "bad": "Very short: climbs through windows half as fast.",
		"look": {"hat": "none", "face": "jars", "outfit": "dot", "back": "books"},
		"colors": {"Skin": Color("c98d63"), "Fold": Color("99603f"), "Hair": Color("8c8794"), "HairLight": Color("b9b3c0"), "Iris": Color("7a5a2a")}},
	"heat": {"name": "HEAT_CAUTION", "job": "Too hot to handle", "cost": 750, "good": "Falls from any height without a scratch.", "bad": "Heavy bones: walks 15% slower.",
		"look": {"hat": "heat", "face": "none", "outfit": "heat", "back": "bones"},
		"colors": {"Skin": Color("e2ab86"), "Fold": Color("b97558"), "Hair": Color("17151d"), "HairLight": Color("232028"), "Red": Color("7a35d8"), "Iris": Color("8f5cff")}},
}
const SNEAK := 1.25
const DOG := 1.45
const SOFT_HANDS := 0.4
const HEAVY_FEET := 1.3
const PHOTO_SECONDS := 2.0
const CLIMB := 0.5
const SHOW_OFF := 1.15
const FAMILIAR := 0.55
const LEARNER := 1.1
const WALK := {"professor": 0.9, "granny": 0.85, "heat": 0.85}
const NANA_TREATS := 2
const CAKE := 1.15
const ROUND_TIPTOE := 0.85
const SHUSH := 0.8
const SHORT_LEGS := 2.0


## The burglar the player with this peer id is.
static func of(peer: int) -> String:
	return Net.players[peer]["look"].get("who", ROOKIE) if Net.players.has(peer) else ROOKIE


static func mine() -> String:
	return Career.look["who"]


static func crew_has(who: String) -> bool:
	return Net.players.keys().any(func(peer): return of(peer) == who)


static func brings(who: String, gear: String) -> bool:
	return ALL[who].get("brings", []).has(gear)


## How fast grandpa becomes sure about this one. 1 is normal.
static func suspicion(peer: int) -> float:
	return {"acrobat": SHOW_OFF, "granny": FAMILIAR}.get(of(peer), 1.0)


## The clothes somebody arrives in.
static func first_look(who: String) -> Dictionary:
	var look: Dictionary = ALL[who]["look"].duplicate()
	look["who"] = who
	return look
