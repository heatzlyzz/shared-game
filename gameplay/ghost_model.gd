class_name GhostModel
extends Node3D
## How the ghost looks: a bedsheet, a nightcap, and nobody inside. Haunting decides what it does. Faces +Z.

const AROUND := 96
const DOWN := 56
const CAP := Color("7a5bc7")
const CAP_EDGE := Color("f2ecff")

## 0 to 1 each, and moved toward smoothly.
var arms := 0.2
var mouth := 0.15
var shy := 0.0
var strength := 1.0
var drag := 0.0

var _sheet := MeshInstance3D.new()
var _cloth := ShaderMaterial.new()
var _cap := Node3D.new()
var _tip := Node3D.new()
var _glow := OmniLight3D.new()
var _time := randf() * 10.0
var _shown := {"arms": 0.2, "mouth": 0.15, "shy": 0.0, "strength": 0.0, "drag": 0.0}

static var _grid: ArrayMesh


func _init() -> void:
	if _grid == null:
		_grid = _make_grid()
	_cloth.shader = preload("res://gameplay/bedsheet.gdshader")
	_sheet.mesh = _grid
	_sheet.material_override = _cloth
	_sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sheet.custom_aabb = AABB(Vector3(-1.2, -0.2, -1.2), Vector3(2.4, 2.4, 2.4))
	add_child(_sheet)
	_add_cap()
	_glow.light_color = Color("9fc4ff")
	_glow.omni_range = 2.6
	_glow.position = Vector3(0, 0.9, 0.5)
	add_child(_glow)
	animate(0.0)


## There at once, or gone at once.
func snap_to(how_much: float) -> void:
	strength = how_much
	_shown["strength"] = how_much
	animate(0.0)


func is_gone() -> bool:
	return _shown["strength"] <= 0.0


func animate(delta: float) -> void:
	_time += delta
	for part: Array in [["arms", arms, 7.0], ["mouth", mouth, 9.0], ["shy", shy, 6.0], ["strength", strength, 2.4], ["drag", drag, 2.0]]:
		_shown[part[0]] = move_toward(_shown[part[0]], part[1], part[2] * delta)
		_cloth.set_shader_parameter(part[0], _shown[part[0]])
	var lift := 0.06 * sin(_time * 1.9)
	_sheet.position.y = lift
	_cap.position = Vector3(0, (1.56 * (1.0 - 0.35 * _shown["shy"])) + lift, -0.02)
	_cap.visible = _shown["strength"] > 0.35
	_tip.rotation = Vector3(0.14 * sin(_time * 2.3) - 0.3 * _shown["drag"], 0, 0.16 * sin(_time * 1.6))
	_glow.light_energy = 0.75 * _shown["strength"] * (1.0 + 0.15 * sin(_time * 5.0))


func _add_cap() -> void:
	add_child(_cap)
	_cap.rotation = Vector3(-0.12, 0, -0.2)
	var band := TorusMesh.new()
	band.inner_radius = 0.125
	band.outer_radius = 0.205
	_part(_cap, band, Vector3(0, 0.0, 0), CAP_EDGE, Vector3(1, 1.15, 1))
	# The cone hangs over in three pieces, each smaller than the one before.
	var from := _cap
	var wide := 0.168
	for i in 3:
		var next := wide * [0.72, 0.6, 0.45][i] as float
		var piece := CylinderMesh.new()
		piece.bottom_radius = wide
		piece.top_radius = next
		piece.height = 0.15
		var joint := _tip if i == 1 else Node3D.new()
		from.add_child(joint)
		joint.position = Vector3(0, 0.0 if i == 0 else 0.145, 0)
		var bend := Node3D.new()
		joint.add_child(bend)
		bend.rotation.z = [0.0, -0.75, -0.8][i]
		_part(bend, piece, Vector3(0, 0.075, 0), CAP if i % 2 == 0 else CAP.lightened(0.14))
		var knee := SphereMesh.new()
		knee.radius = next
		knee.height = next * 2.0
		_part(bend, knee, Vector3(0, 0.15, 0), CAP if i % 2 == 1 else CAP.lightened(0.14))
		from = bend
		wide = next
	var bobble := SphereMesh.new()
	bobble.radius = 0.062
	bobble.height = 0.124
	_part(from, bobble, Vector3(0, 0.19, 0), CAP_EDGE)


func _part(parent: Node3D, mesh: Mesh, at: Vector3, color: Color, size := Vector3.ONE) -> void:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.position = at
	piece.scale = size
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	paint.roughness = 0.95
	paint.emission_enabled = true
	paint.emission = color * 0.2
	piece.material_override = paint
	parent.add_child(piece)


static func _make_grid() -> ArrayMesh:
	var spots := PackedVector3Array()
	var uvs := PackedVector2Array()
	var normals := PackedVector3Array()
	var corners := PackedInt32Array()
	for row in DOWN + 1:
		for i in AROUND + 1:
			var uv := Vector2(float(i) / AROUND, float(row) / DOWN)
			uvs.append(uv)
			spots.append(Vector3(sin((uv.x - 0.5) * TAU) * 0.4, 1.6 - uv.y * 1.4, cos((uv.x - 0.5) * TAU) * 0.4))
			normals.append(Vector3.UP)
			if row < DOWN and i < AROUND:
				var here := row * (AROUND + 1) + i
				var below := here + AROUND + 1
				corners.append_array([here, here + 1, below, here + 1, below + 1, below])
	var parts := []
	parts.resize(Mesh.ARRAY_MAX)
	parts[Mesh.ARRAY_VERTEX] = spots
	parts[Mesh.ARRAY_NORMAL] = normals
	parts[Mesh.ARRAY_TEX_UV] = uvs
	parts[Mesh.ARRAY_INDEX] = corners
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, parts)
	return mesh
