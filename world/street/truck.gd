class_name Truck
extends Node3D
## The box truck of "Totally Normal Movers", with its sign on both sides. The open back faces -Z.
## It can shut its back, steer, and roll its wheels for the little movies.

const SIGN_SIZE := Vector2(4.3, 1.587)
const MeshKit := preload("res://world/lib/mesh_kit.gd")
const WHEEL := 0.42
## The back wheels are this far behind the middle. The truck turns around them.
const BACK_AXLE := -1.75
const WHEELBASE := 4.5
const SLATS := 9
const SLAT := 0.262
const DOOR_TOP := 2.82
## How far the ramp turns until it stands up against the door.
const RAMP_UP := deg_to_rad(94.0)

var _wheels := {}
var _ramp: Node3D
## The head of the goose on the dashboard.
var _nod: Node3D
var _time := 0.0
var _slats: Array[Node3D] = []
var _lights: Array[SpotLight3D] = []


func _ready() -> void:
	var model := preload("res://world/street/models/truck.glb").instantiate()
	Textures.dress(model, true)
	add_child(model)
	for part: Node3D in model.find_children("*", "MeshInstance3D", true, false):
		if String(part.name).begins_with("Wheel"):
			_wheels[String(part.name)] = part
			part.rotation_order = EULER_ORDER_YXZ
		elif part.name == "Ramp":
			_ramp = part
		elif part.name == "Nod":
			_nod = part
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			if mesh.mesh.surface_get_material(i).resource_name == "Glassy":
				mesh.set_surface_override_material(i, _glass())
	_nod.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cab := OmniLight3D.new()
	cab.light_color = Color(1.0, 0.8, 0.5)
	cab.light_energy = 0.7
	cab.omni_range = 1.5
	cab.position = Vector3(0, 2.1, 2.55)
	add_child(cab)
	var paint := StandardMaterial3D.new()
	paint.albedo_texture = preload("res://world/street/truck_sign.png")
	paint.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	paint.roughness = 0.6
	for side: float in [-1.0, 1.0]:
		var panel := MeshInstance3D.new()
		panel.mesh = QuadMesh.new()
		panel.mesh.size = SIGN_SIZE
		panel.material_override = paint
		panel.position = Vector3(side * 1.302, 1.7, -0.55)
		panel.rotation.y = side * PI / 2.0
		add_child(panel)
	_add_door()


func _process(delta: float) -> void:
	_time += delta
	_nod.rotation = Vector3(sin(_time * 4.3) * 0.1, sin(_time * 1.7) * 0.18, sin(_time * 5.9) * 0.05)


static func _glass() -> StandardMaterial3D:
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.75, 0.85, 0.95, 0.09)
	glass.roughness = 0.04
	glass.metallic_specular = 0.8
	return glass


## 0 is wide open, 1 is shut: first the door rolls down, then the ramp folds up against it.
func shut(part: float) -> void:
	var down := smoothstep(0.0, 1.0, clampf(part / 0.55, 0.0, 1.0)) * SLATS * SLAT
	for i in SLATS:
		# The lowest slat comes out first. The others wait rolled up under the roof.
		var y := DOOR_TOP + SLAT * (i + 0.5) - down
		_slats[i].visible = down > 0.0 and y < DOOR_TOP + SLAT * 0.45
		_slats[i].position.y = y
	var fold := clampf((part - 0.5) / 0.5, 0.0, 1.0)
	_ramp.rotation.x = RAMP_UP * (1.0 - pow(1.0 - fold, 2.0)) if fold < 0.8 else RAMP_UP * lerpf(0.96, 1.0, (fold - 0.8) / 0.2)


## Turns the wheels for this many meters driven, with the front ones at an angle.
func roll(meters: float, steer := 0.0) -> void:
	for id: String in _wheels:
		_wheels[id].rotation = Vector3(fposmod(meters / WHEEL, TAU), steer if id.begins_with("WheelFront") else 0.0, 0.0)


func light_up(is_on: bool) -> void:
	if _lights.is_empty() and is_on:
		for side: float in [-1.0, 1.0]:
			var light := SpotLight3D.new()
			light.light_color = Color(1.0, 0.88, 0.62)
			light.light_energy = 6.0
			light.spot_range = 15.0
			light.spot_angle = 30.0
			light.position = Vector3(side * 0.6, 1.12, 4.0)
			light.rotation = Vector3(deg_to_rad(-9.0), PI, 0)
			add_child(light)
			_lights.append(light)
	for light in _lights:
		light.visible = is_on


## A rolling door of painted slats, out of sight until it is needed.
func _add_door() -> void:
	for i in SLATS:
		var kit := MeshKit.new(20 + i)
		kit.box("paint", Vector3(2.24, SLAT - 0.012, 0.045), Vector3.ZERO, Color("18a394") if i % 2 == 0 else Color("1cb3a2"), 0.018)
		if i == 0:
			kit.box("paint", Vector3(2.24, 0.05, 0.06), Vector3(0, -SLAT / 2.0 + 0.02, 0), Color("23232b"), 0.01)
			kit.box("metal", Vector3(0.34, 0.05, 0.05), Vector3(0, 0.03, -0.04), Color("dfe6ec"), 0.012)
		var slat := Node3D.new()
		kit.commit(slat)
		slat.position = Vector3(0, DOOR_TOP, -2.9)
		slat.visible = false
		add_child(slat)
		_slats.append(slat)
