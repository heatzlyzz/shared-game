class_name Bat
extends MeshInstance3D
## A big wooden baseball bat, turned on a lathe. The hand holds it at the origin, the fat end points along +Z.

## Along the bat, how thick it is there. The knob comes first.
const SHAPE: Array[Vector2] = [Vector2(-0.125, 0.0), Vector2(-0.123, 0.024), Vector2(-0.112, 0.034), Vector2(-0.098, 0.033), Vector2(-0.086, 0.021), Vector2(-0.07, 0.0185),
	Vector2(0.06, 0.02), Vector2(0.14, 0.0215), Vector2(0.142, 0.025), Vector2(0.156, 0.025), Vector2(0.158, 0.022), Vector2(0.26, 0.029), Vector2(0.38, 0.043), Vector2(0.48, 0.056), Vector2(0.58, 0.0625),
	Vector2(0.68, 0.0635), Vector2(0.73, 0.06), Vector2(0.757, 0.049), Vector2(0.771, 0.031), Vector2(0.775, 0.0)]
const SIDES := 28
const WOOD := Color("d9a05b")
const TAPE := Color("33406e")
const RING := Color("d8503f")


func _init() -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in SHAPE.size():
		for k in SIDES + 1:
			var angle := TAU * k / SIDES
			tool.set_color(_paint(SHAPE[i].x, angle))
			tool.set_smooth_group(0)
			tool.add_vertex(Vector3(cos(angle) * SHAPE[i].y, sin(angle) * SHAPE[i].y, SHAPE[i].x))
	for i in SHAPE.size() - 1:
		for k in SIDES:
			var a := i * (SIDES + 1) + k
			var b := a + SIDES + 1
			for corner: int in [a, a + 1, b, a + 1, b + 1, b]:
				tool.add_index(corner)
	tool.generate_normals()
	mesh = tool.commit()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.48
	material.rim_enabled = true
	material.rim = 0.25
	material_override = material


func _paint(along: float, angle: float) -> Color:
	if along > -0.08 and along < 0.141:
		return TAPE
	if along > 0.141 and along < 0.157:
		return RING
	return WOOD.lightened(0.1 * sin(angle * 3.0 + along * 9.0)).darkened(0.12 if along > 0.75 or along < -0.1 else 0.0)
