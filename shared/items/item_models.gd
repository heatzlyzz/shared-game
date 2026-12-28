extends RefCounted
## Loads the model for each kind of item and gives it its finish.
## The shapes come from Blender: art/blender/items/<kind>.py makes shared/items/<kind>.glb.
## The first word of a material's name in Blender picks the finish here.
## The gumball machine has so many round parts that it looks better built right here instead.

const Mat := preload("res://shared/items/item_materials.gd")
const Builder := preload("res://shared/items/item_builder.gd")
const GLOW := {
	"Glow Shine": 0.4, "Glow Bulb": 2.5, "Glow Dial": 0.9, "Glow Face": 0.12, "Glow Water": 0.25,
	"Glow Scales": 0.3, "Glow Fins": 0.35,
}
## See-through things are drawn from the inside out.
const GLASS_ORDER := {"Glass Water": 1, "Glass Bubbles": 2, "Glass Bowl": 3, "Glass Rim": 4}

static var _meshes := {}


## Copies of an item share the same mesh.
static func get_mesh(kind: String) -> Mesh:
	if not _meshes.has(kind) and kind == "gumball":
		_meshes[kind] = _build_gumball()
	elif not _meshes.has(kind):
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
		"Metal": return Mat.metal(color)
		"Wood": return Mat.wood(color)
		"Clay": return Mat.clay(color)
		"Matte": return Mat.matte(color)
		"Glass": return Mat.glass(color, GLASS_ORDER.get(label, 1))
		"Glow": return Mat.glow(color, GLOW.get(label, 0.3))
	return plain


static func _build_gumball() -> ArrayMesh:
	var b := Builder.new()
	var ink := Mat.matte(Color(0.05, 0.05, 0.07))
	var red := Mat.plastic(Color(0.85, 0.05, 0.07))
	var chrome := Mat.metal(Color(0.82, 0.85, 0.9), 0.18)
	b.lathe(Builder.smooth([Vector2(0, 0), Vector2(0.1, 0), Vector2(0.11, 0.008), Vector2(0.106, 0.022), Vector2(0.088, 0.035), Vector2(0.075, 0.07), Vector2(0.072, 0.12), Vector2(0.08, 0.155), Vector2(0.096, 0.17), Vector2(0.096, 0.18), Vector2(0.06, 0.185)], 5), red, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, 48)
	b.ring(0.095, 0.006, chrome, Vector3(0, 0.178, 0))
	var middle := Vector3(0, 0.282, 0)
	# Pack the globe with gumballs, only drawing the ones that show.
	var colors := [Color(0.95, 0.12, 0.15), Color(1.0, 0.78, 0.05), Color(0.15, 0.55, 0.95), Color(0.2, 0.75, 0.3), Color(1.0, 0.45, 0.7), Color(1.0, 0.5, 0.08), Color(0.96, 0.96, 0.95)]
	var random := RandomNumberGenerator.new()
	random.seed = 7
	for i in 130:
		var up := 1.0 - 2.0 * (i + 0.5) / 130.0
		var angle := i * 2.39996
		var flat := sqrt(1.0 - up * up)
		if up < 0.42:
			var spot := Vector3(cos(angle) * flat, up, sin(angle) * flat) * random.randf_range(0.089, 0.094)
			b.ball(Vector3.ONE * 0.0155, Mat.plastic(colors[random.randi() % colors.size()]), middle + spot, Vector3.ZERO, 12)
	for i in 34:
		var spread := sqrt((i + 0.5) / 34.0) * 0.082
		b.ball(Vector3.ONE * 0.0155, Mat.plastic(colors[random.randi() % colors.size()]), middle + Vector3(cos(i * 2.4) * spread, 0.036 + random.randf() * 0.01, sin(i * 2.4) * spread), Vector3.ZERO, 12)
	b.ball(Vector3.ONE * 0.114, Mat.glass(Color(0.85, 0.95, 1.0, 0.09)), middle, Vector3.ZERO, 48)
	b.lathe(Builder.smooth([Vector2(0.066, 0.374), Vector2(0.07, 0.384), Vector2(0.062, 0.398), Vector2(0.04, 0.415), Vector2(0.014, 0.421), Vector2(0, 0.421)], 5), red)
	b.ring(0.067, 0.005, chrome, Vector3(0, 0.376, 0))
	b.ball(Vector3(0.015, 0.014, 0.015), chrome, Vector3(0, 0.432, 0), Vector3.ZERO, 20)
	# Coin plate, crank and a chute with one gumball waiting.
	b.soft_box(Vector3(0.075, 0.105, 0.03), 0.01, chrome, Vector3(0, 0.1, 0.069), Vector3.ZERO, 4)
	b.cylinder(0.024, 0.024, 0.012, chrome, Vector3(0, 0.122, 0.088), Vector3(90, 0, 0), 28)
	b.soft_box(Vector3(0.052, 0.014, 0.014), 0.006, red, Vector3(0, 0.122, 0.1), Vector3(0, 0, 25), 3)
	b.soft_box(Vector3(0.022, 0.004, 0.004), 0.001, ink, Vector3(0, 0.146, 0.0835), Vector3.ZERO, 1)
	b.soft_box(Vector3(0.044, 0.034, 0.012), 0.005, ink, Vector3(0, 0.074, 0.08), Vector3.ZERO, 3)
	b.soft_box(Vector3(0.05, 0.008, 0.034), 0.004, chrome, Vector3(0, 0.056, 0.095), Vector3(12, 0, 0), 3)
	b.ball(Vector3.ONE * 0.0135, Mat.plastic(Color(0.15, 0.55, 0.95)), Vector3(0.006, 0.073, 0.094), Vector3.ZERO, 16)
	return b.finish()
