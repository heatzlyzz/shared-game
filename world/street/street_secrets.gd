class_name StreetSecrets
extends Node3D
## Things in town for those who look twice. Every one is remembered in Secrets.
## StreetToys asks the host and tells everybody, so all see the same; here is what happens then.

## Beside the lane on the right, on the pavement, and which way it looks.
const SIGN := Vector3(9.85, 0, -3.5)
const SIGN_TURN := -0.5
const SIGN_MIDDLE := Vector3(0, 2.0, 0)
## In the snow behind the kiosk, where nobody looks.
const CRATE := Vector3(-8.0, 0, 12.5)
const CRATE_TURN := 1.85
## On the back of the notice board: where, and its turn.
const TAG := Vector3(-5.3, 0, 13.3)
const TAG_TURN := 2.13 + PI
const REACH := 1.55
## Three rings of the bell in this many seconds.
const RINGS := 3
const RING_SECONDS := 6.0
const CAKE_STAYS := 25.0
const HEAT_REST := 2.5
## When the first delivery flies over, and the next ones.
const FIRST_FLIGHT := Vector2(70.0, 160.0)
const NEXT_FLIGHT := Vector2(200.0, 380.0)
const FLIGHT_SECONDS := 17.0
## It crosses the moon.
const MOON := Vector3(-0.45, 0.5, -0.74)
const FAR := 62.0
const ON_SIGN := ["Too hot to handle.", "You were cautioned.", "Still warm. HEAT_CAUTION must be close.", "The sign is not joking.", "Now it is hot. Well done."]
const IN_CRATE := ["HEATZLYZZ: It works!\nPYROTECKYT: Don't touch it.", "PYROTECKYT: Who is it?\nHEATZLYZZ: A player! Look busy!", "HEATZLYZZ: One more goose?\nPYROTECKYT: One more goose.", "PYROTECKYT: We are not in.\nHEATZLYZZ: He means the game is not in. Yet."]
const ON_CAKE := ["Three rings. Extra cake.", "Somebody ordered cake?", "Happy birthday, whoever!"]

var toys: StreetToys

var _sign: Node3D
var _sign_tween: Tween
var _flames := HeatFlames.new(0.95, 5.5)
var _lid: Node3D
var _cake: Node3D
var _rings: Array[float] = []
var _rest := 0.0
var _time := 0.0
var _next_flight := 0.0
var _flight: Node3D
var _flown := 0.0
var _way := 1.0
var _geese: Array[Node3D] = []
var _watched := 0.0


func _ready() -> void:
	name = "Secrets"
	_next_flight = randf_range(FIRST_FLIGHT.x, FIRST_FLIGHT.y)
	if toys.street.is_harbor():
		return
	_add_sign()
	_add_crate()
	_add_tag()


## Which of them can be used from here, or "".
func near(at: Vector3) -> String:
	if toys.street.is_harbor():
		return ""
	if Vector2(at.x - SIGN.x, at.z - SIGN.z).length() < REACH:
		return "heat"
	if Vector2(at.x - CRATE.x, at.z - CRATE.z).length() < REACH:
		return "crate"
	return ""


## Only at the host. Says whether this ring was the third one in a row.
func count_ring() -> bool:
	_rings = _rings.filter(func(when): return _time - when < RING_SECONDS)
	_rings.append(_time)
	if _rings.size() < RINGS or is_instance_valid(_cake):
		return false
	_rings.clear()
	return true


## Does something that flies from one point to the next hit the sign?
func is_sign_hit(from: Vector3, to: Vector3) -> bool:
	if _sign == null:
		return false
	return Geometry3D.get_closest_point_to_segment(SIGN + SIGN_MIDDLE, from, to).distance_to(SIGN + SIGN_MIDDLE) < 0.68


## Only at the host: something hit the sign.
func hit_sign(id: int) -> void:
	if Net.is_host() and _rest <= 0.0:
		_rest = HEAT_REST
		toys.tell("heat", randi() % 1000, id)


## Runs on every computer.
func happen(what: String, number: int) -> void:
	match what:
		"heat":
			_heat_up(number)
		"crate":
			_knock(number)
		"cake":
			_drop_cake(number)
		"flight":
			_take_off(number)


func _process(delta: float) -> void:
	_time += delta
	_rest -= delta
	if Net.is_host() and _time > _next_flight and _flight == null:
		_next_flight = _time + FLIGHT_SECONDS + randf_range(NEXT_FLIGHT.x, NEXT_FLIGHT.y)
		toys.tell("flight", randi() % 1000, 1)
	if _flight:
		_fly(delta)
	if _sign and not Secrets.has("tag"):
		_read_tag()


## A plain road sign, until something hits it.
func _add_sign() -> void:
	_sign = toys.street.piece("heat_sign", SIGN, SIGN_TURN)
	toys.street.wall_cylinder(SIGN, 0.1, 2.7)
	toys.street.wall_cylinder(SIGN + Vector3.UP * 1.5, 0.39, 1.0) # something to throw at
	_write(_sign, "CAUTION: HEAT", Vector3(0, 1.33, 0.09), 0.00135, Color(0.93, 0.88, 1.0)).rotation.z = deg_to_rad(-2.0)
	_flames.position = SIGN + Vector3.UP * 2.3
	add_child(_flames)


func _heat_up(number: int) -> void:
	var over := SIGN + Vector3(0, 2.75, 0)
	toys.sounds.play_at("thud", SIGN + SIGN_MIDDLE, -10.0)
	toys.sounds.play_at("whoosh", SIGN + SIGN_MIDDLE, -8.0)
	_flames.burn(6.0)
	HeatFlames.rise(self, over, 0.36)
	toys.pop(ON_SIGN[number % ON_SIGN.size()], over + Vector3.UP * 1.35, 3.5)
	if _sign_tween:
		_sign_tween.kill()
	_sign.rotation.y = SIGN_TURN
	_sign_tween = create_tween()
	_sign_tween.tween_property(_sign, "rotation:y", SIGN_TURN + TAU * 3.0, 2.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_find("sign", SIGN)


## The two who made all this live in here, or so it says on the label.
func _add_crate() -> void:
	var crate := toys.street.piece("makers_crate", CRATE, CRATE_TURN)
	toys.street.wall_box(CRATE + Vector3.UP * 0.45, Vector3(1.12, 0.9, 0.82), CRATE_TURN)
	_lid = toys.street.piece("crate_lid", Vector3.ZERO, 0.0)
	_lid.reparent(crate, false)
	_lid.position = Vector3(0, 0.87, -0.41)
	for line: Array in [["AFTERBLITZ", 0.66, 0.0012, Color(0.32, 0.12, 0.5)], ["From: HEATZLYZZ & PYROTECKYT", 0.565, 0.00043, Color(0.2, 0.13, 0.12)], ["HANDLE WITH SNACKS", 0.49, 0.00068, Color(0.62, 0.12, 0.1)]]:
		_write(crate, line[0], Vector3(-0.12, line[1], 0.43), line[2], line[3]).rotation.z = deg_to_rad(-2.5)


func _knock(number: int) -> void:
	toys.sounds.play_at("thud", CRATE + Vector3.UP * 0.5, -10.0)
	_lid.rotation.x = 0.0
	var tween := create_tween()
	tween.tween_interval(0.45)
	tween.tween_callback(func():
		toys.sounds.play_at("squeak", CRATE + Vector3.UP, -14.0)
		Effects.puff(self, CRATE + Vector3.UP * 1.0, 0.6)
		toys.pop(IN_CRATE[number % IN_CRATE.size()], CRATE + Vector3.UP * 1.65, 4.5, 0.003))
	tween.tween_property(_lid, "rotation:x", -0.55, 0.16).set_ease(Tween.EASE_OUT)
	for i in 3: # somebody peeps out, twice
		tween.tween_property(_lid, "rotation:x", -0.3 + 0.12 * (i % 2), 0.35)
	tween.tween_interval(2.6)
	tween.tween_property(_lid, "rotation:x", 0.0, 0.22).set_ease(Tween.EASE_IN)
	tween.tween_callback(func(): toys.sounds.play_at("thud", CRATE + Vector3.UP, -14.0))
	_find("crate", CRATE)


## Somebody has been here before.
func _add_tag() -> void:
	var wall := Node3D.new()
	wall.position = TAG
	wall.rotation.y = TAG_TURN
	add_child(wall)
	var violet := Color(0.6, 0.32, 1.0)
	for line: Array in [["HEAT", Vector3(0.05, 1.5, 0.075), 0.0042, 5.0], ["was here", Vector3(0.12, 1.24, 0.075), 0.002, 3.0], ["(and tidied up)", Vector3(0.1, 1.08, 0.075), 0.0011, -2.0]]:
		var words := _write(wall, line[0], line[1], line[2], violet)
		words.rotation.z = deg_to_rad(line[3])


func _read_tag() -> void:
	var camera := toys.player.camera
	var there := TAG + Vector3.UP * 1.35
	var way := there - camera.global_position
	if toys.player.global_position.distance_to(TAG) < 2.4 and way.dot(Vector3(sin(TAG_TURN), 0, cos(TAG_TURN))) < 0.0 and way.normalized().dot(-camera.global_basis.z) > 0.8:
		toys.sounds.play_at("whoosh", there, -18.0)
		HeatFlames.rise(self, there + Vector3(sin(TAG_TURN), 0, cos(TAG_TURN)) * 0.35 + Vector3.UP * 0.4, 0.16)
		_find("tag", TAG)


## Comes down on a napkin beside the bell.
func _drop_cake(number: int) -> void:
	if is_instance_valid(_cake):
		_cake.queue_free()
	var goal := toys.bell_at + Vector3(1.15, 0.0, 0.95)
	_cake = toys.street.piece("big_cake", goal + Vector3.UP * 13.0, 0.4)
	var napkin := toys.street.piece("napkin", Vector3.ZERO, 0.0)
	napkin.reparent(_cake, false)
	napkin.position = Vector3.UP * 1.0
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.75, 0.42)
	glow.light_energy = 1.2
	glow.omni_range = 3.0
	glow.position.y = 1.4
	_cake.add_child(glow)
	var cake := _cake
	var fall := cake.create_tween()
	fall.tween_method(func(t: float):
		cake.position = goal + Vector3(sin(t * 7.0) * 0.6 * (1.0 - t), 13.0 * (1.0 - t), 0)
		cake.rotation.z = cos(t * 7.0) * 0.12 * (1.0 - t), 0.0, 1.0, 4.2)
	fall.tween_callback(func():
		toys.sounds.play_at("thud", goal, -6.0)
		toys.sounds.play_at("jingle", goal + Vector3.UP, -8.0)
		Effects.puff(self, goal, 1.0)
		toys.pop(ON_CAKE[number % ON_CAKE.size()], goal + Vector3.UP * 2.6, 3.5)
		_find("cake", goal))
	fall.tween_property(cake, "scale", Vector3(1.12, 0.82, 1.12), 0.09)
	fall.tween_property(cake, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	fall.parallel().tween_property(napkin, "scale", Vector3(1.2, 0.02, 1.2), 0.7).set_ease(Tween.EASE_IN)
	fall.tween_callback(napkin.hide)
	fall.tween_interval(CAKE_STAYS)
	fall.tween_callback(func():
		toys.sounds.play_at("pop", goal, -6.0)
		Effects.puff(self, goal + Vector3.UP * 0.4, 1.2)
		toys.pop("Somebody ate it. Nobody saw it.", goal + Vector3.UP * 1.8, 3.0)
		cake.queue_free())


## The night delivery: four geese and a box truck, right across the moon.
func _take_off(number: int) -> void:
	if _flight:
		_flight.queue_free()
	_flight = Node3D.new()
	_geese.clear()
	_flown = 0.0
	_watched = 0.0
	_way = 1.0 if number % 2 == 0 else -1.0
	add_child(_flight)
	var truck := toys.street.piece("truck", Vector3.ZERO, 0.0)
	truck.reparent(_flight, false)
	StreetSet.keep_cheap(truck)
	var rope := MeshInstance3D.new()
	rope.mesh = BoxMesh.new()
	rope.mesh.size = Vector3(0.07, 0.07, 12.0)
	rope.position = Vector3(0, 1.7, 9.6)
	rope.material_override = _paint(Color(0.75, 0.6, 0.4))
	_flight.add_child(rope)
	for i in 4:
		var goose := toys.street.piece("goose_awake", Vector3.ZERO, 0.0, 2.0)
		goose.reparent(_flight, false)
		goose.position = Vector3(1.3 if i % 2 else -1.3, 0.7, 7.5 + i * 2.6)
		StreetSet.keep_cheap(goose)
		_geese.append(goose)
		for side: float in [-1.0, 1.0]:
			var wing := MeshInstance3D.new()
			wing.name = "Wing%d" % side
			wing.mesh = PrismMesh.new()
			wing.mesh.size = Vector3(1.0, 0.06, 0.42)
			wing.mesh.left_to_right = 0.5 - side * 0.5
			wing.position = Vector3(side * 0.15, 0.55, 0.0)
			wing.material_override = _paint(Color(0.95, 0.94, 0.9))
			goose.add_child(wing)
	var sparks := CPUParticles3D.new()
	sparks.amount = 60
	sparks.lifetime = 3.0
	sparks.local_coords = false
	sparks.mesh = SphereMesh.new()
	sparks.mesh.radius = 0.13
	sparks.mesh.height = 0.26
	sparks.mesh.radial_segments = 6
	sparks.mesh.rings = 3
	var glow := _paint(Color(2.2, 1.6, 0.7))
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sparks.mesh.material = glow
	sparks.position = Vector3(0, 0.6, -4.2)
	sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	sparks.emission_sphere_radius = 0.9
	sparks.gravity = Vector3.DOWN * 0.7
	sparks.scale_amount_min = 0.3
	sparks.scale_amount_curve = Curve.new()
	sparks.scale_amount_curve.add_point(Vector2(0, 1))
	sparks.scale_amount_curve.add_point(Vector2(1, 0))
	_flight.add_child(sparks)
	_fly(0.0)


func _fly(delta: float) -> void:
	var before := _flown
	_flown += delta / FLIGHT_SECONDS
	if _flown >= 1.0:
		_flight.queue_free()
		_flight = null
		return
	var middle := MOON.normalized() * FAR
	var along := MOON.cross(Vector3.UP).normalized() * _way
	var part := _flown * 2.0 - 1.0
	_flight.position = middle + along * part * 62.0 + Vector3.UP * (3.0 * (1.0 - part * part) + 0.8 * sin(_time * 1.7) - 0.5)
	# nose up at first, nose down in the end
	_flight.basis = Basis.looking_at(-(along + Vector3.UP * -part * 0.12).normalized(), Vector3.UP).rotated(along, 0.06 * sin(_time * 1.3))
	for i in _geese.size():
		var flap := sin(_time * 9.0 + i * 1.4)
		_geese[i].position.y = 0.7 + 0.16 * flap
		(_geese[i].get_node("Wing1") as Node3D).transform = Transform3D(Basis(Vector3.BACK, 0.65 * flap), Vector3(0.18, 0.55, 0)).translated_local(Vector3(0.5, 0, 0))
		(_geese[i].get_node("Wing-1") as Node3D).transform = Transform3D(Basis(Vector3.BACK, -0.65 * flap), Vector3(-0.18, 0.55, 0)).translated_local(Vector3(-0.5, 0, 0))
	for call_: Array in [[0.22, "honk"], [0.3, "honk"], [0.42, "jingle"], [0.66, "honk"]]:
		if before < call_[0] and _flown >= call_[0]:
			toys.sounds.play(call_[1], -24.0, 0.1)
	var camera := toys.player.camera
	if (_flight.global_position - camera.global_position).normalized().dot(-camera.global_basis.z) > 0.88 and toys.player.can_act:
		_watched += delta
		if _watched > 0.6 and _watched - delta <= 0.6 and Secrets.find("flight"):
			toys.sounds.play("jingle", -16.0)


## Counts for everybody who is close enough to see it.
func _find(id: String, at: Vector3) -> void:
	if toys.player.global_position.distance_to(at) < 16.0:
		Secrets.find(id)


func _write(onto: Node3D, text: String, at: Vector3, size: float, color: Color) -> Label3D:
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


func _paint(color: Color) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	return paint
