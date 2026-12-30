extends Node3D
## What makes the street feel lived in, close to where players walk: sleeping cars, a kiosk, a hot dog cart,
## lights overhead, two lanes with washing, a night watchman who watches nothing, and a bus that thinks better of it.

const Decor := preload("res://world/street/street_decor.gd")
const Watchman := preload("res://world/street/watchman.gd")
const Snore := preload("res://world/street/snore.gd")
## Parked in the bays: model, degrees round the circle, facing the other way.
const CARS := {"snooze": [["car_snooze", 36.0, false], ["car_bed", 150.0, false], ["car_pickle", 210.0, true]], "mitten": [["car_snooze", 36.0, false], ["car_mound", 150.0, false], ["car_pickle", 210.0, true]]}
const PLATES := {"car_snooze": "ZZZ 123", "car_bed": "BED 1", "car_pickle": "PCK 7"}
const RING := 9.66
const KIOSK := Vector3(-6.75, 0, 9.35)
const CART := Vector3(1.9, 0, 4.15)
const BULBS := [Color(2.3, 1.5, 0.6), Color(2.0, 0.45, 0.32), Color(0.4, 1.5, 1.35), Color(2.2, 1.2, 0.3), Color(1.7, 0.6, 1.2)]
const WALLS := [Color("e8c98f"), Color("a9cfc4"), Color("d99a86"), Color("c9b6dd")]
const ROOFS := [Color("8f3a2c"), Color("2f4a72"), Color("376b56"), Color("5d4468")]
## One round of the bus: it comes, it thinks, it goes back.
const BUS_ROUND := 46.0

var watchman: Node3D

var _set: StreetSet
var _random := RandomNumberGenerator.new()
var _car: Node3D
var _lamps: Array[Node3D] = []
var _glows: Array[StandardMaterial3D] = []
## How far the car has opened its eyes, and for how long it stays awake.
var _awake := 0.0
var _awake_left := 0.0
var _cart: Node3D
var _bus: Node3D
var _bus_sign: Label3D
var _time := 0.0


func _ready() -> void:
	_set = get_parent()
	_random.seed = 77
	_park()
	_add_stands()
	_add_lights()
	for side: float in [-1.0, 1.0]:
		_add_lane(side)
	_add_watch()
	_add_bus()
	if not _set.is_snowy():
		_add_leaves()


func _process(delta: float) -> void:
	_time += delta
	_awake_left -= delta
	var camera := get_viewport().get_camera_3d()
	if camera and camera.global_position.distance_to(_car.global_position) < 2.6:
		_awake_left = maxf(_awake_left, 1.2)
	_awake = move_toward(_awake, 1.0 if _awake_left > 0.0 else 0.0, delta * 5.0)
	_car.scale = Vector3(1.0, 1.0 + (0.022 * sin(_time * 1.6)) * (1.0 - _awake), 1.0)
	for i in _lamps.size():
		# One lamp is quicker than the other.
		var on := smoothstep(0.25 * i, 0.75 + 0.25 * i, _awake)
		_lamps[i].visible = on > 0.01
		_glows[i].emission_energy_multiplier = 2.5 * on
		(_lamps[i].get_child(0) as OmniLight3D).light_energy = 0.9 * on
	_drive_bus()


## Something loud happened: everybody looks up for a moment.
func wake(seconds := 4.0) -> void:
	_awake_left = seconds
	watchman.wake(seconds)


## The sleeping car, for those who want to honk it.
func car_spot() -> Vector3:
	return _car.global_position


## The sausage turns over in its bun.
func poke() -> void:
	var tween := create_tween()
	for i in 6:
		tween.tween_property(_cart, "rotation:z", 0.05 * (1.0 if i % 2 else -1.0) * (1.0 - i / 6.0), 0.07)
	tween.tween_property(_cart, "rotation:z", 0.0, 0.07)


func _on_ring(degrees: float, far: float) -> Vector3:
	return Vector3(sin(deg_to_rad(degrees)), 0, cos(deg_to_rad(degrees))) * far


func _park() -> void:
	for spot: Array in CARS[_set.town]:
		var at := _on_ring(spot[1], RING)
		var turn := deg_to_rad(spot[1]) + (PI if spot[2] else 0.0)
		var car := _set.piece(spot[0], at, turn)
		_set.wall_box(at + Vector3.UP * 0.8, Vector3(3.6, 1.6, 2.1) if spot[0] == "car_mound" else Vector3(3.2, 1.6, 1.45), turn)
		if PLATES.has(spot[0]):
			var plate := _words(car, PLATES[spot[0]], Vector3(1.69 if spot[0] == "car_pickle" else 1.68 if spot[0] == "car_snooze" else 1.47, 0.36 if spot[0] == "car_snooze" else 0.42 if spot[0] == "car_pickle" else 0.5, 0.0), 0.0013, Color(0.16, 0.13, 0.12))
			plate.rotation.y = PI / 2.0
		if spot[0] == "car_pickle":
			for side: float in [-1.0, 1.0]:
				var words := _words(car, "PRIZE PICKLES\n(ONE MISSING)", Vector3(-0.42, 1.19, side * 0.852), 0.0018, Color(0.62, 0.12, 0.1))
				words.rotation.y = 0.0 if side > 0.0 else PI
		elif spot[0] == "car_mound":
			_words(car, "FREE\nCAR", Vector3(0.862, 1.85, 0.12), 0.0017, Color(0.2, 0.12, 0.1)).rotation.y = PI / 2.0
		elif spot[0] == "car_snooze":
			_car = car
			for side: float in [-1.0, 1.0]:
				_add_lamp(Vector3(1.47, 0.75, side * 0.44))
			var snore := Snore.new()
			snore.position = Vector3(1.1, 1.35, 0)
			car.add_child(snore)
		if _set.is_snowy() and spot[0] == "car_snooze":
			var snow := _set.piece("car_snow", Vector3.ZERO, 0.0)
			snow.get_parent().remove_child(snow)
			car.add_child(snow)


## The sleeping car's headlight, switched on: a glow over the glass and light on the road.
func _add_lamp(at: Vector3) -> void:
	var glass := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = 0.139
	ball.height = 0.278
	ball.radial_segments = 24
	ball.rings = 12
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.95, 0.75)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.85, 0.5)
	glass.mesh = ball
	glass.material_override = glow
	glass.scale.x = 0.42
	glass.position = at
	glass.visible = false
	_car.add_child(glass)
	var light := OmniLight3D.new()
	light.position.x = 1.2
	light.light_color = Color(1.0, 0.88, 0.6)
	light.omni_range = 3.5
	glass.add_child(light)
	_lamps.append(glass)
	_glows.append(glow)


func _add_stands() -> void:
	var out := KIOSK.normalized()
	var turn := atan2(out.x, out.z) + PI
	var kiosk := _set.piece("kiosk", KIOSK, turn)
	_set.wall_cylinder(KIOSK, 1.35, 2.6)
	var words := _words(kiosk, "YESTERDAY'S NEWS", Vector3(0, 2.42, 1.5), 0.0022, Color(0.62, 0.12, 0.1))
	words.rotation.x = deg_to_rad(-14.0)
	_set.lamp_at(KIOSK - out * 1.5 + Vector3.UP * 1.95, 1.5, 4.5)
	var cart_turn := 0.35
	_cart = _set.piece("hotdog", CART, cart_turn)
	_set.wall_box(CART + Vector3.UP * 0.7, Vector3(1.9, 1.4, 1.0), cart_turn)
	_words(_cart, "BACK AT BREAKFAST", Vector3(0.3, 0.27, 0.468), 0.0012, Color(0.3, 0.13, 0.1)).rotation.z = deg_to_rad(-5.0)
	_words(_cart, "HOT DOGS", Vector3(0, 0.72, 0.425), 0.0036, Color(0.7, 0.15, 0.1))
	var snore := Snore.new()
	snore.position = Vector3(-0.75, 1.8, 0.1)
	snore.size = 0.75
	_cart.add_child(snore)


## Strings of bulbs from the lamps to the middle, and flags of light along the pavement.
func _add_lights() -> void:
	var bulbs: Array[Transform3D] = []
	var middle := Vector3(0, 4.35, 0)
	for i in 6:
		var angle := TAU / 12.0 * (i * 2 + 1) + 0.13
		var lamp := Vector3(sin(angle) * 12.2, 3.85, cos(angle) * 12.2)
		_hang(lamp, middle, 0.62, bulbs)
	# A thin mast carries the knot in the middle.
	var mast := MeshInstance3D.new()
	mast.mesh = CylinderMesh.new()
	mast.mesh.top_radius = 0.02
	mast.mesh.bottom_radius = 0.03
	mast.mesh.height = 1.0
	mast.position = middle - Vector3.UP * 0.45
	mast.material_override = _plain(Color(0.06, 0.06, 0.08))
	add_child(mast)
	var glass := SphereMesh.new()
	glass.radius = 0.062
	glass.height = 0.15
	glass.radial_segments = 8
	glass.rings = 5
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.vertex_color_use_as_albedo = true
	glow.disable_fog = true
	var all := MultiMesh.new()
	all.transform_format = MultiMesh.TRANSFORM_3D
	all.use_colors = true
	all.mesh = glass
	all.instance_count = bulbs.size()
	for i in bulbs.size():
		all.set_instance_transform(i, bulbs[i])
		all.set_instance_color(i, BULBS[i % BULBS.size()])
	var node := MultiMeshInstance3D.new()
	node.multimesh = all
	node.material_override = glow
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _hang(from: Vector3, to: Vector3, sag: float, bulbs: Array[Transform3D]) -> void:
	_set.wire(from, to, sag / 4.0)
	var count := int(from.distance_to(to) / 0.62)
	for i in count:
		var t := (i + 0.5) / count
		bulbs.append(Transform3D(Basis.from_euler(Vector3(_random.randf_range(-0.25, 0.25), 0, _random.randf_range(-0.25, 0.25))), from.lerp(to, t) + Vector3.DOWN * (sag * 4.0 * t * (1.0 - t) / 4.0 + 0.1)))


## A little street between the gardens, closed for the night, with neighbours on both sides.
func _add_lane(side: float) -> void:
	var is_snowy := _set.is_snowy()
	var fence: Array[Transform3D] = []
	for z: float in [-1.85, 1.85]:
		for i in 11:
			var turn := PI / 2.0 * (1.0 - signf(z)) + _random.randf_range(-0.04, 0.04)
			fence.append(Transform3D(Basis(Vector3.UP, turn), Vector3(side * (14.9 + i * 1.03), 0, z)))
		_set.wall_box(Vector3(side * 20.0, 0.4, z), Vector3(11.4, 0.8, 0.15), 0.0)
	_set.crowd("fence_log" if is_snowy else "fence_picket", fence)
	for x: float in [16.4, 24.6]:
		var z := 1.55 * (1.0 if x < 20.0 else -1.0) * side
		_set.piece("lamp_post", Vector3(side * x, 0, z), 0.0)
		_set.wall_cylinder(Vector3(side * x, 0, z), 0.16, 3.0)
		if x < 20.0:
			_set.lamp_at(Vector3(side * x, 3.2, z), 2.4, 7.0)
	_set.piece("lamp_post", Vector3(side * 34.0, 0, 1.9), 0.0)
	var block := _set.piece("road_block", Vector3(side * 26.4, 0, 0), -side * PI / 2.0)
	StreetSet.keep_small(block, 60.0)
	_set.wall_box(Vector3(side * 26.4, 1.0, 0), Vector3(0.5, 2.0, 3.8), 0.0)
	_words(block, "ROAD ASLEEP" if side < 0.0 else "MIND THE CAT", Vector3(0, 0.5, 0.108), 0.0022, Color(0.32, 0.12, 0.12)).rotation.z = deg_to_rad(4.0)
	# washing over the lane, on two crooked poles
	for x: float in [21.6]:
		StreetSet.keep_small(_set.piece("washing", Vector3(side * x, 0, 0), PI / 2.0 * side), 60.0)
		for z: float in [-3.5, 3.5]:
			var pole := MeshInstance3D.new()
			pole.mesh = CylinderMesh.new()
			pole.mesh.top_radius = 0.045
			pole.mesh.bottom_radius = 0.07
			pole.mesh.height = 4.4
			pole.mesh.radial_segments = 8
			pole.position = Vector3(side * x, 2.2, z)
			pole.rotation.x = signf(z) * 0.02
			pole.material_override = Textures.make("wood", Color(0.45, 0.3, 0.2))
			add_child(pole)
	for k in 3:
		for z: float in [-1.0, 1.0]:
			var x := side * (31.8 + k * 9.6 + (2.0 if z > 0.0 else 0.0))
			var bend := sin((absf(x) - 26.0) * 0.11) * 2.2
			var at := Vector3(x, 0, bend + z * 6.4)
			var house := _set.piece("cabin" if is_snowy else "far_house", at, (PI if z > 0.0 else 0.0) + _random.randf_range(-0.12, 0.12), _random.randf_range(0.95, 1.2))
			StreetSet.keep_cheap(house)
			if not is_snowy:
				paint_house(house, k * 2 + (1 if z > 0.0 else 0) + (3 if side > 0.0 else 0))


static func paint_house(house: Node3D, i: int) -> void:
	for mesh: MeshInstance3D in house.find_children("*", "MeshInstance3D", true, false):
		for k in mesh.mesh.get_surface_count():
			var id := mesh.mesh.surface_get_material(k).resource_name
			if id == "ClayCream":
				mesh.set_surface_override_material(k, Textures.make("siding" if i % 2 else "plaster", WALLS[i % WALLS.size()]))
			elif id.begins_with("ClayRoofRed"): # every other tile is a little lighter
				var roof: Color = ROOFS[(i + 1) % ROOFS.size()]
				mesh.set_surface_override_material(k, Textures.make("shingles", roof.lightened(0.12) if id.ends_with("2") else roof))


func _add_watch() -> void:
	var at := Vector3(-5.15, 0, 17.0)
	var box := _set.piece("sentry", at, PI / 2.0)
	_set.wall_box(at + Vector3.UP * 1.2, Vector3(1.0, 2.4, 1.15), 0.0)
	_words(box, "NIGHT WATCH", Vector3(0, 2.2, 0.5), 0.0021, Color(0.12, 0.2, 0.42))
	_words(box, "never sleeps", Vector3(0, 2.09, 0.5), 0.0012, Color(0.12, 0.2, 0.42))
	watchman = Watchman.new()
	watchman.position = at + Vector3(0.12, 0.1, 0)
	watchman.rotation.y = PI / 2.0
	add_child(watchman)
	var cap := _set.piece("watch_cap", Vector3.ZERO, 0.0)
	watchman.wear(cap)
	StreetSet.keep_small(watchman, 30.0)


func _add_bus() -> void:
	_bus = _set.piece("bus", Vector3(1.35, 0, 90), PI / 2.0)
	_bus_sign = _words(_bus, "", Vector3(3.24, 2.72, 0), 0.0036, Color(2.0, 1.2, 0.3))
	_bus_sign.rotation.y = PI / 2.0
	_bus_sign.shaded = false


func _drive_bus() -> void:
	var now := fmod(_time + BUS_ROUND * 0.62, BUS_ROUND)
	_bus.visible = now < 26.0
	var there := 31.5
	var z := there
	if now < 10.0:
		z = lerpf(96.0, there, 1.0 - pow(1.0 - now / 10.0, 2.2))
	elif now > 16.0:
		z = lerpf(there, 96.0, pow((now - 16.0) / 10.0, 1.8))
	_bus.position = Vector3(1.35 + pow(maxf(z - 54.0, 0.0), 2.0) * 0.018, 0.02 * absf(sin(z * 1.7)), z)
	_bus.rotation = Vector3(0, PI / 2.0 - minf(0.9, maxf(z - 54.0, 0.0) * 0.036), 0.025 * smoothstep(9.0, 10.0, now) * (1.0 - smoothstep(10.0, 10.8, now)))
	_bus_sign.text = "SOON" if now < 9.6 else "HMM..." if now < 13.0 else "NO."


## Leaves and petals that the wind carries over the road.
func _add_leaves() -> void:
	var node := GPUParticles3D.new()
	node.amount = 70
	node.lifetime = 9.0
	node.preprocess = 9.0
	node.visibility_aabb = AABB(Vector3(-20, -1, -20), Vector3(40, 6, 40))
	var flight := ParticleProcessMaterial.new()
	flight.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	flight.emission_box_extents = Vector3(13, 0.5, 13)
	flight.direction = Vector3(1, 0.12, 0.3)
	flight.spread = 14.0
	flight.initial_velocity_min = 0.5
	flight.initial_velocity_max = 1.4
	flight.gravity = Vector3(0, -0.03, 0)
	flight.angular_velocity_min = -150.0
	flight.angular_velocity_max = 150.0
	flight.angle_max = 360.0
	flight.scale_min = 0.6
	flight.scale_max = 1.3
	flight.turbulence_enabled = true
	flight.turbulence_noise_strength = 0.6
	flight.turbulence_noise_scale = 3.0
	var colors := Gradient.new()
	colors.colors = PackedColorArray([Color("f0a6bd"), Color("e08a35"), Color("c9b23f"), Color("f6c8d6")])
	colors.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
	flight.color_initial_ramp = GradientTexture1D.new()
	flight.color_initial_ramp.gradient = colors
	node.process_material = flight
	var leaf := PrismMesh.new()
	leaf.size = Vector3(0.1, 0.14, 0.008)
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	leaf.material = paint
	node.draw_pass_1 = leaf
	node.position.y = 0.7
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _plain(color: Color) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	return paint


func _words(onto: Node3D, text: String, at: Vector3, size: float, color: Color) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font = UiLook.heading()
	label.font_size = 64
	label.pixel_size = size
	label.modulate = color
	label.outline_size = 0
	label.shaded = true
	label.double_sided = false
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	label.position = at
	onto.add_child(label)
	return label
