extends RefCounted
## Loads the model for each kind of item and gives it its finish.
## The shapes come from Blender: art/blender/items/<kind>.py makes shared/items/<kind>.glb.
## The first word of a material's name in Blender picks the finish here.

const Mat := preload("res://shared/items/item_materials.gd")
const GLOW := {
	"Glow Shine": 0.4, "Glow Bulb": 2.5, "Glow Dial": 0.9, "Glow Face": 0.05, "Glow Water": 0.05,
	"Glow Windows": 1.6, "Glow Milk": 0.22, "Glow Eye": 0.1,
	"Glow Scales": 0.12, "Glow Fins": 0.12, "Glow Belly": 0.12, "Glow Webs": 0.2, "Glow Pickle": 0.12, "Glow Warts": 0.12,
}
## See-through things are drawn from the inside out.
const GLASS_ORDER := {"Glass Water": 1, "Glass Bubbles": 2, "Glass Bowl": 3, "Glass Rim": 4}

static var _meshes := {}


## Copies of an item share the same mesh.
static func get_mesh(kind: String) -> Mesh:
	if not _meshes.has(kind):
		var scene: Node = load("res://shared/items/%s.glb" % kind).instantiate()
		var part: MeshInstance3D = scene.find_children("*", "MeshInstance3D", true, false)[0]
		var mesh := part.mesh
		scene.free()
		for i in mesh.get_surface_count():
			mesh.surface_set_material(i, _finish(mesh.surface_get_material(i)))
		_meshes[kind] = mesh
	return _meshes[kind]


static func _finish(plain: BaseMaterial3D) -> Material:
	var label := plain.resource_name
	var color := plain.albedo_color
	match label:
		"Glaze World": return Mat.world_map()
		"Glaze Porcelain": return Mat.painted_porcelain()
		"Glow Shade": return Mat.lampshade()
	match label.get_slice(" ", 0):
		"Plush": return Mat.fabric(color)
		"Glaze": return Mat.ceramic(color)
		"Plastic": return Mat.plastic(color)
		"Gloss": return Mat.gloss(color)
		"Weathered": return Mat.weathered(color)
		"Metal": return Mat.metal(color)
		"Wood": return Mat.wood(color)
		"Clay": return Mat.clay(color)
		"Matte": return Mat.matte(color)
		"Glass": return Mat.glass(color, GLASS_ORDER.get(label, 1), 0.25 if label == "Glass Water" else 1.0)
		"Glow": return Mat.glow(color, GLOW.get(label, 0.3))
	return plain
