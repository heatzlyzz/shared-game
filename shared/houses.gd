class_name Houses
extends RefCounted
## The houses of every town, cheapest first in each. Snooze Circle belongs to Grandpa Gus and his brothers,
## Mitten Peak to their cousins in the mountains. Towns says which house stands where.

const STREET_MODELS := "res://world/street/models/%s.glb"
const FURNITURE := "res://world/furniture/%s.tscn"
## What stands in the empty corners of Greta's chalet: a piece of furniture, or a street model with its size.
## The other houses have their own things in their scenes, written by art/rooms/houses.py.
const THINGS := {
	"chalet": [["rocking_chair"], ["skis", Vector3(1.3, 1.9, 0.5), 1.0], ["iron_stove"]],
}
## "hue" turns the colors of the walls and furniture, "pay" multiplies the pay,
## "speed" and "spot" say how fast this grandpa walks and notices you.
## "who" is "grandma" for the ladies. "door" is "locked" where somebody has to climb in, or "tree_house" where only the zipline leads inside. "quirk" is the challenge only this house has (see gameplay/quirks), "lamps" the color of its lights.
const ALL := {
	"cottage": {"name": "Gus's Cottage", "grandpa": "Grandpa Gus", "dog": "Biscuit", "cost": 0, "pay": 1.0,
		"speed": 1.25, "spot": 0.8, "hue": 0.0, "pajamas": Color("6b99e6"), "fur": Color.WHITE, "info": "A heavy sleeper. A good first job."},
	"townhouse": {"name": "Gordon's Townhouse", "grandpa": "Grandpa Gordon", "dog": "Waffles", "cost": 150, "pay": 1.25,
		"speed": 1.35, "spot": 0.75, "hue": 0.42, "pajamas": Color("e07a9b"), "fur": Color(1.0, 0.86, 0.72), "door": "tree_house", "info": "Pays 25% more. All locked up, but there is a zipline!",
		"quirk": "Squeaky toys on the floor. Watch your feet!", "lamps": Color(1.0, 0.86, 0.88)},
	"manor": {"name": "Gerald's Goose Manor", "grandpa": "Grandpa Gerald", "dog": "Gravy", "cost": 400, "pay": 1.5,
		"speed": 1.45, "spot": 0.7, "hue": 0.2, "pajamas": Color("4f9e6b"), "fur": Color(0.62, 0.5, 0.45), "info": "Pays 50% more. Guard geese honk at anybody who walks.",
		"quirk": "Guard geese inside. Sneak past them!", "lamps": Color(0.92, 1.0, 0.86)},
	"lighthouse": {"name": "Gill's Lighthouse", "grandpa": "Grandpa Gill", "dog": "Barnacle", "cost": 800, "pay": 2.0,
		"speed": 1.55, "spot": 0.65, "hue": 0.55, "pajamas": Color("d8453e"), "fur": Color(0.75, 0.82, 0.95), "door": "locked", "info": "Pays double. Locked door, sweeping beam, light sleeper.",
		"quirk": "The beam sweeps the rooms, and Gill gets up twice.", "lamps": Color(0.82, 0.93, 1.0)},
	"mansion": {"name": "Goldie's Mansion", "grandpa": "Grandpa Goldie", "dog": "Sir Woofs", "cost": 1500, "pay": 3.0,
		"speed": 1.7, "spot": 0.6, "hue": 0.75, "pajamas": Color("8a55c4"), "fur": Color(1.0, 0.95, 0.6), "door": "locked", "info": "Pays triple. Locked door, and lasers in the doorways!",
		"quirk": "Laser alarms in the doorways. Sneak under them!", "lamps": Color(1.0, 0.85, 0.6)},
	"chalet": {"name": "Greta's Cuckoo Chalet", "grandpa": "Grandma Greta", "who": "grandma", "dog": "Strudel", "cost": 0, "pay": 1.6,
		"speed": 1.4, "spot": 0.75, "hue": 0.0, "pajamas": Color("d86a5c"), "fur": Color(1.0, 0.9, 0.78), "door": "locked", "info": "Pays 60% more. Locked door, thin floors, loud clock.",
		"quirk": "Thin floors: steps are louder. While the clock strikes, nobody hears you!", "lamps": Color(1.0, 0.82, 0.6)},
	"toyworks": {"name": "Gunther's Toyworks", "grandpa": "Grandpa Gunther", "dog": "Sprocket", "cost": 600, "pay": 1.9,
		"speed": 1.5, "spot": 0.7, "hue": 0.35, "pajamas": Color("3f9a6a"), "fur": Color(0.85, 0.68, 0.5), "door": "locked", "info": "Pays 90% more. Locked door, wind-up soldiers inside.",
		"quirk": "Toy soldiers drum when they SEE you. Stay behind them!", "lamps": Color(1.0, 0.94, 0.72)},
	"igloo": {"name": "Gudrun's Grand Igloo", "grandpa": "Grandma Gudrun", "who": "grandma", "dog": "Haddock", "cost": 1000, "pay": 2.4,
		"speed": 1.6, "spot": 0.65, "hue": 0.55, "pajamas": Color("5fb4d8"), "fur": Color(0.8, 0.88, 1.0), "info": "Pays 140% more. Ice puddles on every floor.",
		"quirk": "Ice puddles! Sneak over them, or slide into the furniture.", "lamps": Color(0.78, 0.92, 1.0)},
	"observatory": {"name": "Galileo's Observatory", "grandpa": "Grandpa Galileo", "dog": "Comet", "cost": 2200, "pay": 3.6,
		"speed": 1.75, "spot": 0.58, "hue": 0.72, "pajamas": Color("4a55b8"), "fur": Color(0.7, 0.72, 0.9), "info": "Pays 260% more. Lamps that spring on when you walk by.",
		"quirk": "Moon lamps light up when somebody walks by. Sneak past!", "lamps": Color(0.88, 0.84, 1.0)},
	# Soggy Bottom
	"houseboat": {"name": "Gulliver's Houseboat", "grandpa": "Grandpa Gulliver", "dog": "Anchovy", "cost": 0, "pay": 2.8,
		"speed": 1.5, "spot": 0.66, "hue": 0.0, "pajamas": Color("3c5f9a"), "fur": Color(0.95, 0.85, 0.66), "info": "Pays 180% more. The floor moves. So does everything on it.",
		"quirk": "When the bell rings, a wave comes: crouch! Things on bare planks slide away, rugs hold them.", "lamps": Color(1.0, 0.9, 0.72)},
	"submarine": {"name": "The S.S. Gherkin", "grandpa": "Captain Dill", "dog": "Sprat", "cost": 3400, "pay": 3.2,
		"speed": 1.55, "spot": 0.62, "hue": 0.0, "pajamas": Color("5a8a4a"), "fur": Color(0.72, 0.66, 0.6), "info": "Pays 220% more. A submarine that dived once, into a parking lot.",
		"quirk": "PING! When the green ring comes, stand still. Tea in the sonar keeps it quiet.", "lamps": Color(1.0, 0.92, 0.74)},
}


## The houses there are to visit. One that stands in no town yet does not count.
static func open() -> Array:
	return ALL.keys().filter(func(id): return Towns.ALL.keys().any(func(town): return Towns.ALL[town]["order"].has(id)))


static func count() -> int:
	return open().size()


static func build(id: String) -> Node3D:
	var house: Node3D = load(HousePlan.of(id)["scene"]).instantiate()
	house.name = "House"
	if THINGS.has(id):
		_furnish(house, id)
	var hue: float = ALL[id]["hue"]
	house.ready.connect(func():
		Textures.dress(house)
		for light: Light3D in house.find_children("*", "Light3D", true, false):
			light.light_color *= ALL[id].get("lamps", Color.WHITE)
		if hue == 0.0:
			return
		# These houses chose the colors of their rooms themselves. Only the furniture everybody has gets another color.
		var done := {}
		for model in house.find_children("Model", "Node3D", true, false):
			if model.scene_file_path.begins_with("res://world/furniture/") and not (model.scene_file_path.contains("plant") or model.scene_file_path.contains("tub") or model.scene_file_path.contains("goose")):
				_repaint(model, hue, done))
	return house


## Puts this family's own things into the empty corners.
static func _furnish(house: Node3D, id: String) -> void:
	for i in THINGS[id].size():
		var thing: Array = THINGS[id][i]
		var node: Node3D
		if thing.size() == 1:
			node = load(FURNITURE % thing[0]).instantiate()
		else:
			node = StaticBody3D.new()
			var model: Node3D = load(STREET_MODELS % thing[0]).instantiate()
			model.scale = Vector3.ONE * thing[2]
			node.add_child(model)
			var shape := CollisionShape3D.new()
			shape.shape = BoxShape3D.new()
			shape.shape.size = thing[1]
			shape.position.y = thing[1].y / 2.0
			node.add_child(shape)
		node.transform = house.get_node("Corner%d" % i).transform
		house.add_child(node)


## Gives every painted, colorful surface another hue. Wood, metal and white things stay as they are.
static func _repaint(node: Node, hue: float, done: Dictionary) -> void:
	var mesh := node as MeshInstance3D
	if mesh and mesh.mesh:
		for i in mesh.mesh.get_surface_count():
			var material := mesh.get_active_material(i)
			if not done.has(material):
				done[material] = _repainted(material, hue)
			if done[material] != material:
				mesh.set_surface_override_material(i, done[material])
	for child in node.get_children(true):
		_repaint(child, hue, done)


static func _repainted(material: Material, hue: float) -> Material:
	if material is StandardMaterial3D and not material.emission_enabled and material.metallic < 0.3:
		var color: Color = material.albedo_color
		var is_wood := color.h > 0.03 and color.h < 0.115
		if color.s > 0.3 and not is_wood:
			var paint: StandardMaterial3D = material.duplicate()
			paint.albedo_color = _turn(color, hue)
			return paint
	return material


static func _turn(color: Color, hue: float) -> Color:
	return Color.from_hsv(fposmod(color.h + hue, 1.0), color.s, color.v, color.a)
