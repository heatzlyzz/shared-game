class_name Snowballs
extends Node3D
## Snowball fights in a snowy town. Hold the left mouse button to pack a ball, let go to throw it.
## The host says who throws and who is hit. Every computer flies the balls itself, which looks the same everywhere.

const RADIUS := 0.105
const FALL := 11.0
## From a quick flick to a well packed one.
const SLOWEST := 10.0
const FASTEST := 21.0
const PACK_SECONDS := 0.8
const REST_MSEC := 330
const LIFE := 5.0
const MOST_MARKS := 36
const MARK_SECONDS := 14.0
## Where a ball is held, seen from the feet.
const HAND := Vector3(-0.56, 1.36, -0.12)
## Whoever throws from further away than this from where they stand is not believed.
const ARM := 3.0
const BODY := 0.42
const TALL := 1.75
const LOW := 1.15
const CRIES := ["Splat!", "Bullseye!", "Right on the hat!", "Brrr!", "Cold!", "Snow way!"]
const FRIENDS := ["Hey! Same team!", "He did not even blink.", "More snow. Thanks.", "Rude."]
const SLEEPERS := ["Zzz... is it winter?", "Five more minutes!", "Who put the roof on?"]

var player: Player
var crew: Crew
var sounds: SoundBox
var street: StreetSet
var toys: StreetToys

## Balls in the air: number -> {node, speed, thrower, age}.
var _balls := {}
var _next := 0
var _asked := {}
## How often everybody hit somebody tonight.
var _hits := {}
## 0 to 1 while packing, below 0 with empty hands.
var _packed := -1.0
var _rest := 0.0
var _in_hand := MeshInstance3D.new()
var _aim := AimDot.new()
var _face := SnowOnScreen.new()
var _marks: Array[MeshInstance3D] = []
## Snowmen and other bystanders: [where, what they say].
var _bystanders := []
var _arms := {}

static var _ball_mesh: SphereMesh
static var _mark_mesh: ArrayMesh


func _ready() -> void:
	name = "Snowballs"
	_in_hand.mesh = _make_ball()
	_in_hand.top_level = true
	_in_hand.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_in_hand.hide()
	add_child(_in_hand)
	var screen := CanvasLayer.new()
	screen.layer = 0
	add_child(screen)
	screen.add_child(_aim)
	screen.add_child(_face)
	for thing in street.find_children("*", "Node3D", true, false):
		if str(thing.name).begins_with("Snowman"):
			_bystanders.append([thing, FRIENDS])
	_bystanders.append([street.corner.watchman, SLEEPERS])


func _process(delta: float) -> void:
	_rest = maxf(0.0, _rest - delta)
	var may := player.can_act and player.emote == "" and not player.is_hidden
	if _packed >= 0.0:
		if not may:
			_packed = -1.0
			player.throw_pose(false)
		else:
			_packed = minf(1.0, _packed + delta / PACK_SECONDS)
			if not Input.is_action_pressed("grab"):
				_let_go()
	_in_hand.visible = _packed >= 0.0
	_aim.visible = _packed >= 0.0
	_aim.packed = _packed
	if _packed >= 0.0:
		_in_hand.global_position = _hand()
		_in_hand.scale = Vector3.ONE * lerpf(0.45, 1.0, _packed)
	for id: int in _arms.keys():
		_arms[id] -= delta
		if _arms[id] <= 0.0:
			_arms.erase(id)
			_raise_arm(id, false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("grab") and player.can_act and player.emote == "" and _packed < 0.0 and _rest <= 0.0:
		_packed = 0.0
		player.throw_pose(true)
		sounds.play("snow_scoop", -10.0, 0.08)


func _physics_process(delta: float) -> void:
	for number: int in _balls.keys():
		_fly(number, delta)


func _hand() -> Vector3:
	var body := player.get_global_transform_interpolated()
	return body * (HAND - Vector3(0, 0.45 if player.is_sneaking else 0.0, 0))


## Throws at whatever the dot in the middle of the screen is on.
func _let_go() -> void:
	var speed := lerpf(SLOWEST, FASTEST, _packed)
	_packed = -1.0
	_rest = REST_MSEC / 1000.0 + 0.05
	var from := _hand()
	var eye := player.camera.global_position
	var way := -player.camera.global_basis.z
	# Nothing between the camera and the thrower counts.
	var start := eye + way * maxf(0.0, (from - eye).dot(way) + 0.3)
	var hit := _touch(start, start + way * 40.0)
	var goal: Vector3 = hit["position"] if hit else start + way * 24.0
	goal = _body_on_line(start, goal)
	var there := goal - from
	var seconds := minf(there.length() / speed, 1.1)
	_ask.rpc_id(1, from, there.normalized() * speed + Vector3.UP * FALL * 0.5 * seconds)


@rpc("any_peer", "call_local", "reliable")
func _ask(from: Vector3, speed: Vector3) -> void:
	var id := Net.sender()
	var who := crew.find(id)
	if not Net.is_host() or who == null or Time.get_ticks_msec() < int(_asked.get(id, 0)):
		return
	if not from.is_finite() or not speed.is_finite() or from.distance_to(who.global_position) > ARM:
		return
	_asked[id] = Time.get_ticks_msec() + REST_MSEC
	_next += 1
	speed = speed.limit_length(FASTEST + FALL)
	if Net.is_everyone_ready():
		_throw.rpc(_next, id, from, speed)
	else:
		_throw(_next, id, from, speed)


@rpc("authority", "call_local", "reliable")
func _throw(number: int, id: int, from: Vector3, speed: Vector3) -> void:
	var ball := MeshInstance3D.new()
	ball.mesh = _make_ball()
	add_child(ball)
	ball.global_position = from
	ball.reset_physics_interpolation()
	_balls[number] = {"node": ball, "speed": speed, "thrower": id, "age": 0.0}
	sounds.play_at("whoosh", from, -13.0, 0.15)
	_raise_arm(id, true)
	_arms[id] = 0.28


func _fly(number: int, delta: float) -> void:
	var ball: Dictionary = _balls[number]
	var node: Node3D = ball["node"]
	ball["age"] += delta
	var from := node.global_position
	var speed: Vector3 = ball["speed"]
	var to := from + speed * delta + Vector3.DOWN * FALL * delta * delta * 0.5
	ball["speed"] = speed + Vector3.DOWN * FALL * delta
	if Net.is_host():
		for somebody in crew.everyone():
			var id := crew.id_of(somebody)
			if id != ball["thrower"] and not somebody.is_hidden and _is_in_way(from, to, somebody.global_position, LOW if somebody.is_sneaking else TALL):
				_hits[ball["thrower"]] = int(_hits.get(ball["thrower"], 0)) + 1
				if Net.is_everyone_ready():
					_hit.rpc(number, id, ball["thrower"], _hits[ball["thrower"]])
				else:
					_hit(number, id, ball["thrower"], _hits[ball["thrower"]])
				return
	for one: Array in _bystanders:
		if _is_in_way(from, to, one[0].global_position, 1.75):
			toys.pop(one[1][number % one[1].size()], one[0].global_position + Vector3.UP * 2.25, 2.0)
			if one[0] == street.corner.watchman:
				street.corner.wake(3.0)
			_burst(number, to, Vector3.UP, false)
			return
	var hit := _touch(from, to)
	if hit:
		var normal: Vector3 = hit["normal"]
		if hit["position"].distance_to(street.corner.car_spot() + Vector3.UP * 0.8) < 1.9:
			street.corner.wake(3.0)
			sounds.play_at("honk", street.corner.car_spot(), -8.0)
		_burst(number, hit["position"], normal, true)
	elif to.y < 0.0:
		_burst(number, Vector3(to.x, 0.01, to.z), Vector3.UP, true)
	elif ball["age"] > LIFE:
		_burst(number, to, Vector3.UP, false)
	else:
		node.global_position = to
		node.rotate_x(9.0 * delta)


@rpc("authority", "call_local", "reliable")
func _hit(number: int, id: int, thrower: int, hits: int) -> void:
	var who := crew.find(id)
	if who == null:
		_drop(number)
		return
	var at := who.global_position + Vector3.UP * (0.85 if who.is_sneaking else 1.35)
	_burst(number, at, Vector3.UP, false)
	Effects.stars(self, at + Vector3.UP * 0.4)
	var tally := "" if hits < 2 else "\n%s: %d hits" % [Net.players.get(thrower, {}).get("name", "?"), hits]
	toys.pop(CRIES[number % CRIES.size()] + tally, who.global_position + Vector3.UP * 2.45, 1.8)
	if id == Net.my_id():
		_face.splat()
		sounds.play("snow_splat", -6.0, 0.06)


func _burst(number: int, at: Vector3, normal: Vector3, leaves_mark: bool) -> void:
	_drop(number)
	sounds.play_at("snow_splat", at, -2.0, 0.1)
	Effects.snow(self, at + normal * 0.05, normal)
	if leaves_mark:
		_add_mark(at, normal)


func _drop(number: int) -> void:
	if _balls.has(number):
		_balls[number]["node"].queue_free()
		_balls.erase(number)


## A flat splash of snow that slowly melts.
func _add_mark(at: Vector3, normal: Vector3) -> void:
	var mark := MeshInstance3D.new()
	mark.mesh = _make_mark()
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mark)
	var side := normal.cross(Vector3.UP if absf(normal.y) < 0.9 else Vector3.RIGHT).normalized()
	mark.global_transform = Transform3D(Basis(side, normal, side.cross(normal)).rotated(normal, randf() * TAU), at)
	mark.reset_physics_interpolation()
	_marks.append(mark)
	var tween := mark.create_tween()
	tween.tween_property(mark, "scale", Vector3.ONE * 0.01, 2.5).set_delay(MARK_SECONDS)
	tween.tween_callback(func():
		_marks.erase(mark)
		mark.queue_free())
	if _marks.size() > MOST_MARKS:
		_marks.pop_front().queue_free()


func _raise_arm(id: int, is_up: bool) -> void:
	var who := crew.find(id)
	if who:
		who.throw_pose(is_up)


func _touch(from: Vector3, to: Vector3) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 3, [player.get_rid()]))


## Friends and snowmen are not solid: finds the nearest one the dot is on, or a little beside it.
func _body_on_line(from: Vector3, to: Vector3) -> Vector3:
	var best := to
	var bodies: Array = _bystanders.map(func(one): return one[0])
	bodies.append_array(crew.everyone().filter(func(one): return one != player and not one.is_hidden))
	for body: Node3D in bodies:
		var feet := body.global_position
		var tall := LOW if "is_sneaking" in body and body.is_sneaking else TALL
		var near := Geometry3D.get_closest_points_between_segments(from, to, feet + Vector3.UP * 0.3, feet + Vector3.UP * (tall - 0.2))
		if near[0].distance_to(near[1]) < BODY + 0.2 and near[1].distance_to(from) < best.distance_to(from):
			best = near[1]
	return best


## Does the way from one point to the next pass through somebody standing here?
func _is_in_way(from: Vector3, to: Vector3, feet: Vector3, tall: float) -> bool:
	var near := Geometry3D.get_closest_points_between_segments(from, to, feet + Vector3.UP * BODY, feet + Vector3.UP * (tall - BODY * 0.6))
	return near[0].distance_to(near[1]) < BODY + RADIUS


static func _snow() -> StandardMaterial3D:
	var snow := StandardMaterial3D.new()
	snow.albedo_color = Color("eef4ff")
	snow.roughness = 0.95
	snow.emission_enabled = true
	snow.emission = Color("9fb6e8")
	snow.emission_energy_multiplier = 0.16
	return snow


## Pressed together by hand, so not quite round.
static func _make_ball() -> SphereMesh:
	if _ball_mesh == null:
		_ball_mesh = SphereMesh.new()
		_ball_mesh.radius = RADIUS
		_ball_mesh.height = RADIUS * 1.86
		_ball_mesh.radial_segments = 20
		_ball_mesh.rings = 10
		_ball_mesh.material = _snow()
	return _ball_mesh


## A low dome with a splashed edge, and crumbs around it. Up is away from the wall.
static func _make_mark() -> ArrayMesh:
	if _mark_mesh:
		return _mark_mesh
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var blobs := [[Vector2.ZERO, 0.19, 0.05]]
	for i in 9:
		var angle := i * 2.4
		blobs.append([Vector2.from_angle(angle) * (0.2 + 0.05 * (i % 3)), 0.03 + 0.012 * (i % 4), 0.02])
	const AROUND := 28
	for b in blobs.size():
		var middle: Vector2 = blobs[b][0]
		var rings := 4
		for ring in rings:
			for i in AROUND:
				for corner: Array in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
					var part := float(ring + corner[0]) / rings
					var turn: float = TAU * (i + corner[1]) / AROUND
					var edge: float = blobs[b][1] * (1.0 + (0.24 * sin(turn * 5.0) + 0.12 * sin(turn * 9.0 + 1.0) if b == 0 else 0.0) * part)
					var flat := middle + Vector2.from_angle(turn) * edge * part
					tool.set_smooth_group(0)
					tool.add_vertex(Vector3(flat.x, blobs[b][2] * sqrt(maxf(0.0, 1.0 - part * part)) + 0.004, flat.y))
	tool.index()
	tool.generate_normals()
	_mark_mesh = tool.commit()
	var snow := _snow()
	snow.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mark_mesh.surface_set_material(0, snow)
	return _mark_mesh


## A dot to aim with, and a ring that fills while the ball is packed.
class AimDot extends Control:
	var packed := 0.0:
		set(value):
			packed = value
			queue_redraw()

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var middle := size / 2.0
		draw_circle(middle, 4.5, Color(0.12, 0.1, 0.2, 0.7), true, -1.0, true)
		draw_circle(middle, 3.0, Color.WHITE, true, -1.0, true)
		draw_arc(middle, 15.0, 0.0, TAU, 40, Color(0.12, 0.1, 0.2, 0.45), 5.0, true)
		if packed > 0.02:
			draw_arc(middle, 15.0, -PI / 2.0, -PI / 2.0 + TAU * packed, 40, Color("dcecff") if packed < 1.0 else Color("ffd35c"), 3.0, true)


## Snow in your face: lumps that stick to the screen, slide down and are gone.
class SnowOnScreen extends Control:
	const SECONDS := 2.1
	var _lumps := []
	var _age := SECONDS

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		hide()

	func splat() -> void:
		_lumps.clear()
		for i in 11:
			var angle := i * 2.4 + randf() * 0.7
			var far := 0.13 + 0.36 * sqrt(i / 11.0)
			var outline := PackedVector2Array()
			var phase := randf() * TAU
			for k in 30:
				var turn := TAU * k / 30.0
				outline.append(Vector2.from_angle(turn) * (1.0 + 0.13 * sin(turn * 3.0 + phase) + 0.07 * sin(turn * 7.0 + phase)))
			_lumps.append([Vector2(0.5 + cos(angle) * far * 0.95, 0.46 + sin(angle) * far), randf_range(0.035, 0.105), randf_range(0.05, 0.22), outline])
		_age = 0.0
		show()

	func _process(delta: float) -> void:
		if not visible:
			return
		_age += delta
		visible = _age < SECONDS
		queue_redraw()

	func _draw() -> void:
		var fade := 1.0 - smoothstep(SECONDS * 0.45, SECONDS, _age)
		for lump: Array in _lumps:
			var at: Vector2 = lump[0] * size + Vector2(0, lump[2] * size.y * _age * _age * 0.35)
			var big: float = lump[1] * size.y * minf(1.0, 0.6 + _age * 9.0)
			for layer: Array in [[Vector2(0, 0.07), 1.0, Color("a9bfe6")], [Vector2.ZERO, 0.97, Color("eaf2ff")], [Vector2(-0.16, -0.2), 0.6, Color.WHITE]]:
				draw_set_transform(at + layer[0] * big, 0.0, Vector2.ONE * big * layer[1])
				draw_colored_polygon(lump[3], Color(layer[2], 0.93 * fade))
		draw_set_transform(Vector2.ZERO)
