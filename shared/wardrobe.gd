class_name Wardrobe
extends RefCounted
## Every piece of clothing. Hats, faces and backs are parts of burglar.glb and burglar_more.glb. Outfits are colors, a "pattern" (looks.gd), and for
## some an Outfit_ part with a cut of its own; "thick" is how far that keeps straps off the body.
## Things with "from" arrive with that burglar and cannot be bought.

const DEFAULT_LOOK := {"hat": "beanie", "face": "mask", "outfit": "classic", "back": "sack", "who": Burglars.ROOKIE}
const FREE: Array = ["hat/none", "hat/beanie", "face/none", "face/mask", "outfit/classic", "back/none", "back/sack"]
const SLOT_NAMES := {"hat": "Hat", "face": "Face", "outfit": "Outfit", "back": "Back"}
const ITEMS := {
	"hat": {
		"none": {"name": "Bare head", "cost": 0},
		"beanie": {"name": "Bobble beanie", "cost": 0},
		"party": {"name": "Party hat", "cost": 40},
		"propeller": {"name": "Propeller cap", "cost": 80},
		"top": {"name": "Fancy top hat", "cost": 120},
		"chicken": {"name": "Sleepy chicken", "cost": 200},
		"crown": {"name": "Royal crown", "cost": 300},
		"cat": {"name": "Cat ears", "cost": 0, "from": "cat"},
		"bandana": {"name": "Tough bandana", "cost": 0, "from": "muscle"},
		"wild": {"name": "Wild idea hair", "cost": 0, "from": "professor"},
		"plume": {"name": "Circus plume", "cost": 0, "from": "acrobat"},
		"curlers": {"name": "Hair curlers", "cost": 0, "from": "granny"},
		"chef": {"name": "Risen dough hat", "cost": 0, "from": "baker"},
		"heat": {"name": "Ski mask and headset", "cost": 0, "from": "heat"},
	},
	"face": {
		"none": {"name": "Just a face", "cost": 0},
		"mask": {"name": "Burglar mask", "cost": 0},
		"mustache": {"name": "Big mustache", "cost": 50},
		"shades": {"name": "Night shades", "cost": 70},
		"stars": {"name": "Star glasses", "cost": 110},
		"beard": {"name": "Mighty beard", "cost": 0, "from": "muscle"},
		"specs": {"name": "Reading glasses", "cost": 0, "from": "professor"},
		"jars": {"name": "Jam jar glasses", "cost": 0, "from": "dot"},
		"skull": {"name": "Half a skull", "cost": 0, "from": "heat"},
	},
	"outfit": {
		"classic": {"name": "Classic stripes", "cost": 0, "Shirt": Color("21212b"), "Stripe": Color("f0ede6"), "Pants": Color("292e45"), "Glove": Color("f2ac1e"), "Shoe": Color("d1332a")},
		"candy": {"name": "Candy cane", "cost": 40, "Shirt": Color("c9252d"), "Stripe": Color("fff4ea"), "Pants": Color("7a1f28"), "Glove": Color("f4f0e8"), "Shoe": Color("3f9b57")},
		"banana": {"name": "Going bananas", "cost": 60, "Shirt": Color("f2b51d"), "Stripe": Color("ffe27a"), "Pants": Color("6b4a1c"), "Glove": Color("4a3214"), "Shoe": Color("4f8f3a")},
		"mint": {"name": "Mint stripes", "cost": 60, "Shirt": Color("1f7f78"), "Stripe": Color("c9f2de"), "Pants": Color("1d3f4a"), "Glove": Color("e9f7ef"), "Shoe": Color("f2784b")},
		"ninja": {"name": "Midnight ninja", "cost": 100, "Shirt": Color("15151c"), "Stripe": Color("23232f"), "Pants": Color("121218"), "Glove": Color("a3202a"), "Shoe": Color("a3202a")},
		"royal": {"name": "Royal velvet", "cost": 220, "Denim": Color("c2286a"), "Shirt": Color("5b2a86"), "Stripe": Color("e8b93c"), "Pants": Color("35194f"), "Glove": Color("e8b93c"), "Shoe": Color("e8b93c")},
		"cat": {"name": "Alley cat", "cost": 0, "from": "cat", "Denim": Color("3f3560"), "Shirt": Color("2b2440"), "Stripe": Color("6d4fa0"), "Pants": Color("1d1a2b"), "Glove": Color("f4ead8"), "Shoe": Color("6d4fa0")},
		"muscle": {"name": "Gym day", "cost": 0, "from": "muscle", "Denim": Color("f2b632"), "Shirt": Color("b5342c"), "Stripe": Color("f2e6d0"), "Pants": Color("3a3f4a"), "Glove": Color("f2b632"), "Shoe": Color("f2b632")},
		"professor": {"name": "Tweedy", "cost": 0, "from": "professor", "Denim": Color("5a3d28"), "Shirt": Color("8a6a3e"), "Stripe": Color("c9a86a"), "Pants": Color("4a3c30"), "Glove": Color("efe2c4"), "Shoe": Color("8c3b2e")},
		"acrobat": {"name": "Big top", "cost": 0, "from": "acrobat", "Denim": Color("c2286a"), "Shirt": Color("0f8f8a"), "Stripe": Color("ffcf4a"), "Pants": Color("c2286a"), "Glove": Color("ffcf4a"), "Shoe": Color("ffcf4a")},
		"granny": {"name": "Sunday knit", "cost": 0, "from": "granny", "Denim": Color("e58aa6"), "Shirt": Color("a884c4"), "Stripe": Color("f3dcea"), "Pants": Color("6a5a7e"), "Glove": Color("e58aa6"), "Shoe": Color("7fb6d8")},
		"baker": {"name": "Flour power", "cost": 0, "from": "baker", "pattern": "checks", "Denim": Color("d1453b"), "Shirt": Color("f3e9da"), "Stripe": Color("8fc3d6"), "Pants": Color("3f5a78"), "Glove": Color("f1a6b4"), "Shoe": Color("8a5a34")},
		"dot": {"name": "Reading room", "cost": 0, "from": "dot", "pattern": "dots", "Denim": Color("b0503c"), "Shirt": Color("2f6e5c"), "Stripe": Color("f2dca0"), "Pants": Color("7a3b4c"), "Glove": Color("e8b04a"), "Shoe": Color("5a3140")},
		"heat": {"name": "Night ops", "vest": true, "cost": 0, "from": "heat", "thick": 0.034, "Denim": Color("6a35e0"), "Shirt": Color("4f1da8"), "Stripe": Color("8a3df0"), "Pants": Color("2c1748"), "Glove": Color("8a3df0"), "Shoe": Color("5a2bd0")},
		"hoodie": {"name": "Lazy hoodie", "cost": 90, "pattern": "plain", "thick": 0.012, "Shirt": Color("d8692f"), "Stripe": Color("f6e3c4"), "Pants": Color("4a5568"), "Glove": Color("4a5568"), "Shoe": Color("f2ead8")},
		"overalls": {"name": "Handy overalls", "cost": 120, "thick": 0.014, "Shirt": Color("c23b33"), "Stripe": Color("f5e6cf"), "Pants": Color("3d62a0"), "Glove": Color("e0b25a"), "Shoe": Color("7a4a2a")},
		"pajamas": {"name": "Borrowed pajamas", "cost": 140, "pattern": "stars", "thick": 0.01, "Shirt": Color("4a63ad"), "Stripe": Color("fbe9a9"), "Pants": Color("4a63ad"), "Glove": Color("f3efe6"), "Shoe": Color("ee8fa8")},
		"raincoat": {"name": "Puddle coat", "cost": 160, "pattern": "plain", "thick": 0.02, "Shirt": Color("f3b51f"), "Stripe": Color("ffe48a"), "Pants": Color("2f4a63"), "Glove": Color("2f4a63"), "Shoe": Color("d1332a")},
		"bathrobe": {"name": "Sunday bathrobe", "cost": 180, "pattern": "plain", "thick": 0.022, "Shirt": Color("7fc0b4"), "Stripe": Color("f8f1e4"), "Pants": Color("d8cbe6"), "Glove": Color("f8f1e4"), "Shoe": Color("e58aa6")},
		"tuxedo": {"name": "Best man's tuxedo", "cost": 250, "pattern": "plain", "thick": 0.018, "Shirt": Color("f4efe6"), "Stripe": Color("ffffff"), "Pants": Color("23232d"), "Glove": Color("f4efe6"), "Shoe": Color("23232d")},
	},
	"back": {
		"none": {"name": "Nothing", "cost": 0},
		"sack": {"name": "Loot sack", "cost": 0},
		"cape": {"name": "Hero cape", "cost": 90},
		"teddy": {"name": "Teddy buddy", "cost": 150},
		"tail": {"name": "Cat tail", "cost": 0, "from": "cat"},
		"ladder": {"name": "Folding ladder", "cost": 0, "from": "acrobat"},
		"handbag": {"name": "Heavy handbag", "cost": 0, "from": "granny"},
		"pin": {"name": "Rolling pin", "cost": 0, "from": "baker"},
		"books": {"name": "Overdue books", "cost": 0, "from": "dot"},
		"bones": {"name": "Crossed bones", "cost": 0, "from": "heat"},
	},
}


## Swaps anything unknown for the default. Looks also arrive from other players.
static func clean(look: Variant) -> Dictionary:
	var result := DEFAULT_LOOK.duplicate()
	if look is Dictionary:
		if look.get("who") is String and Burglars.ALL.has(look["who"]):
			result["who"] = look["who"]
		for slot in ITEMS:
			var id: Variant = look.get(slot)
			if id is String and ITEMS[slot].has(id):
				result[slot] = id
	Looks.copy_known(look if look is Dictionary else {}, result)
	return result
