class_name Looks
extends RefCounted
## Everything about a burglar that is free to change: body, skin, hair, eyes, nose, and the color of each piece of clothing.
## These live in the same look as the clothes (wardrobe.gd). "own" is what this burglar was born with.

const OWN := "own"
## Slot -> its choices, in the order the screen shows them. A choice is a name, or a name and a color.
const CHOICES := {
	"build": {"own": "As born", "tiny": "Tiny", "slim": "Beanpole", "round": "Pear", "strong": "Wardrobe", "tall": "Lamp post"},
	"skin": {"own": "As born", "porcelain": ["Porcelain", Color("f6d5c3")], "peach": ["Peach", Color("efb795")], "honey": ["Honey", Color("d99a6c")], "olive": ["Olive", Color("c08f5f")], "caramel": ["Caramel", Color("a86b42")], "chestnut": ["Chestnut", Color("7d4a2e")], "cocoa": ["Cocoa", Color("57311f")], "ink": ["Midnight", Color("3b2219")], "mint": ["Seasick", Color("8fc7a0")], "blue": ["Out of breath", Color("8aa9d8")]},
	"hair": {"own": "As born", "bald": "None", "messy": "Just woke up", "curly": "Curls", "bun": "Bun", "pony": "Ponytail", "bob": "Bob", "mohawk": "Mohawk", "braids": "Braids", "afro": "Cloud"},
	"hair_color": {"own": "As born", "black": ["Soot", Color("1f1a1e")], "brown": ["Cocoa", Color("4f2d1c")], "ginger": ["Ginger", Color("c4562a")], "blond": ["Straw", Color("e3b95f")], "gray": ["Fog", Color("a7a5ad")], "white": ["Snow", Color("f3efe8")], "pink": ["Bubblegum", Color("ee7fae")], "teal": ["Lagoon", Color("2fa79d")], "purple": ["Plum", Color("7a4bb3")], "green": ["Frog", Color("6aa53a")]},
	"eyes": {"own": "As born", "brown": ["Brown", Color("6b3f22")], "hazel": ["Hazel", Color("9a7a35")], "green": ["Green", Color("4d9150")], "blue": ["Blue", Color("3f83c4")], "gray": ["Gray", Color("7f8b99")], "violet": ["Violet", Color("8357b8")], "gold": ["Gold", Color("dda52c")]},
	"nose": {"own": "As born", "button": "Button", "potato": "Potato", "long": "Snooper", "hook": "Hook", "clown": "Honk"},
	"brows": {"own": "As born", "thin": "Surprised", "thick": "Caterpillars", "angry": "Up to something", "one": "Teamwork"},
	"pattern": {"own": "Of the outfit", "stripes": "Stripes", "wide": "Wide stripes", "dots": "Dots", "checks": "Checks", "stars": "Stars", "plain": "Plain"},
}
## Pieces of clothing with a color of their own, over the outfit's. "own" or one of DYES.
const DYED := {"dye_shirt": "Shirt", "dye_stripe": "Stripe", "dye_pants": "Pants", "dye_glove": "Glove", "dye_shoe": "Shoe"}
const DYES := {"own": "Of the outfit", "ink": ["Ink", Color("21212b")], "cream": ["Cream", Color("f4ecdc")], "ash": ["Ash", Color("7c8190")], "red": ["Alarm red", Color("d1332a")], "orange": ["Orange", Color("ee7a28")], "yellow": ["Banana", Color("f2b51d")], "lime": ["Lime", Color("9cc63b")], "green": ["Pine", Color("2f7a4b")], "teal": ["Teal", Color("1f8f88")], "sky": ["Sky", Color("6db7e8")], "blue": ["Denim", Color("2f4f94")], "purple": ["Plum", Color("6a3d9e")], "pink": ["Bubblegum", Color("ee7fae")], "brown": ["Cocoa", Color("6b4527")]}


static func slots() -> Array:
	return CHOICES.keys() + DYED.keys()


static func choices(slot: String) -> Dictionary:
	return DYES if DYED.has(slot) else CHOICES.get(slot, {})


static func name_of(slot: String, id: String) -> String:
	var choice: Variant = choices(slot).get(id, "")
	return choice[0] if choice is Array else choice


## The color of a choice, or the given one for "own" and for choices without a color.
static func color_of(slot: String, id: String, own := Color.WHITE) -> Color:
	var choice: Variant = choices(slot).get(id)
	return choice[1] if choice is Array else own


## Copies the known choices from one look to another. Anything strange becomes "own".
static func copy_known(from: Dictionary, to: Dictionary) -> void:
	for slot: String in slots():
		var id: Variant = from.get(slot)
		to[slot] = id if id is String and choices(slot).has(id) else OWN


## A random burglar for the dice button.
static func surprise(look: Dictionary) -> Dictionary:
	var result := look.duplicate()
	for slot: String in slots():
		result[slot] = choices(slot).keys().pick_random()
	return result
