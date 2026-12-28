class_name Wardrobe
extends RefCounted
## Every piece of clothing. Hats, faces and backs are parts of burglar.glb, outfits are colors.

const DEFAULT_LOOK := {"hat": "beanie", "face": "mask", "outfit": "classic", "back": "sack"}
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
	},
	"face": {
		"none": {"name": "Just a face", "cost": 0},
		"mask": {"name": "Burglar mask", "cost": 0},
		"mustache": {"name": "Big mustache", "cost": 50},
		"shades": {"name": "Night shades", "cost": 70},
		"stars": {"name": "Star glasses", "cost": 110},
	},
	"outfit": {
		"classic": {"name": "Classic stripes", "cost": 0, "Shirt": Color("21212b"), "Stripe": Color("f0ede6"), "Pants": Color("292e45"), "Glove": Color("1a1a1f")},
		"candy": {"name": "Candy cane", "cost": 40, "Shirt": Color("c9252d"), "Stripe": Color("fff4ea"), "Pants": Color("7a1f28"), "Glove": Color("f4f0e8")},
		"banana": {"name": "Going bananas", "cost": 60, "Shirt": Color("f2b51d"), "Stripe": Color("ffe27a"), "Pants": Color("6b4a1c"), "Glove": Color("4a3214")},
		"mint": {"name": "Mint stripes", "cost": 60, "Shirt": Color("1f7f78"), "Stripe": Color("c9f2de"), "Pants": Color("1d3f4a"), "Glove": Color("e9f7ef")},
		"ninja": {"name": "Midnight ninja", "cost": 100, "Shirt": Color("15151c"), "Stripe": Color("23232f"), "Pants": Color("121218"), "Glove": Color("a3202a")},
		"royal": {"name": "Royal velvet", "cost": 220, "Shirt": Color("5b2a86"), "Stripe": Color("e8b93c"), "Pants": Color("35194f"), "Glove": Color("e8b93c")},
	},
	"back": {
		"none": {"name": "Nothing", "cost": 0},
		"sack": {"name": "Loot sack", "cost": 0},
		"cape": {"name": "Hero cape", "cost": 90},
		"teddy": {"name": "Teddy buddy", "cost": 150},
	},
}


## Swaps anything unknown for the default. Looks also arrive from other players.
static func clean(look: Variant) -> Dictionary:
	var result := DEFAULT_LOOK.duplicate()
	if look is Dictionary:
		for slot in result:
			var id: Variant = look.get(slot)
			if id is String and ITEMS[slot].has(id):
				result[slot] = id
	return result
