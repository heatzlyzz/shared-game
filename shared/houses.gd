class_name Houses
extends RefCounted
## The houses around the roundabout, cheapest first. All of them belong to Grandpa Gus and his brothers.

const SCENE := preload("res://world/house/house.tscn")
## "hue" turns the colors of the walls and furniture, "pay" multiplies the pay,
## "speed" and "spot" say how fast this grandpa walks and notices you.
const ALL := {
	"cottage": {"name": "Gus's Cottage", "grandpa": "Grandpa Gus", "dog": "Biscuit", "cost": 0, "pay": 1.0,
		"speed": 1.25, "spot": 0.8, "hue": 0.0, "pajamas": Color("6b99e6"), "fur": Color.WHITE, "info": "A heavy sleeper. A good first job."},
	"townhouse": {"name": "Gordon's Townhouse", "grandpa": "Grandpa Gordon", "dog": "Waffles", "cost": 150, "pay": 1.25,
		"speed": 1.35, "spot": 0.75, "hue": 0.42, "pajamas": Color("e07a9b"), "fur": Color(1.0, 0.86, 0.72), "info": "Pays 25% more. Gordon is a bit quicker."},
	"manor": {"name": "Gerald's Goose Manor", "grandpa": "Grandpa Gerald", "dog": "Gravy", "cost": 400, "pay": 1.5,
		"speed": 1.45, "spot": 0.7, "hue": 0.2, "pajamas": Color("4f9e6b"), "fur": Color(0.62, 0.5, 0.45), "info": "Pays 50% more. He guards his geese."},
	"lighthouse": {"name": "Gill's Lighthouse", "grandpa": "Grandpa Gill", "dog": "Barnacle", "cost": 800, "pay": 2.0,
		"speed": 1.55, "spot": 0.65, "hue": 0.55, "pajamas": Color("d8453e"), "fur": Color(0.75, 0.82, 0.95), "info": "Pays double. Gill is used to keeping watch."},
	"mansion": {"name": "Goldie's Mansion", "grandpa": "Grandpa Goldie", "dog": "Sir Woofs", "cost": 1500, "pay": 3.0,
		"speed": 1.7, "spot": 0.6, "hue": 0.75, "pajamas": Color("8a55c4"), "fur": Color(1.0, 0.95, 0.6), "info": "Pays triple. Goldie barely sleeps."},
}


static func build(id: String) -> Node3D:
	var house: Node3D = SCENE.instantiate()
	house.name = "House"
	var hue: float = ALL[id]["hue"]
	house.ready.connect(func():
		Textures.dress(house)
		if hue != 0.0:
			_repaint(house, hue, {}))
	return house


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
	if material is ShaderMaterial and material.resource_path.contains("wallpaper"):
		var paper: ShaderMaterial = material.duplicate()
		for part in ["base_color", "motif_color"]:
			paper.set_shader_parameter(part, _turn(paper.get_shader_parameter(part), hue))
		paper.set_shader_parameter("pattern", (int(paper.get_shader_parameter("pattern")) + 1 + int(hue * 10.0)) % 3)
		return paper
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
