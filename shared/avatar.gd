class_name Avatar
extends Node3D
## The burglar as others see them, dressed in a chosen look. Faces +Z.
## Walks on real knees (see gait.gd), and has a face (see face.gd) and gestures.

const MODEL := preload("res://shared/models/burglar.glb")
## Hats, faces and backs of the burglars from the shop.
const MORE := preload("res://shared/models/burglar_more.glb")
## The heads of those burglars: Head_cat, BrowL_cat and so on.
const PEOPLE := preload("res://shared/models/burglar_people.glb")
## Hair, noses and brows from which everybody may choose: Hair_afro, Nose_hook and so on.
const STYLES := preload("res://shared/models/burglar_styles.glb")
## Which head part is chosen by which slot of the look.
const STYLED := {"Hair": "hair", "Hat_none": "hair", "Nose": "nose", "BrowL": "brows", "BrowR": "brows"}
## Hats that are hair themselves, and the only hair that fits under them.
const HAIR_HATS := {"heat": "bald", "wild": "professor", "curlers": "granny"}
const KIT := "Kit_"
const HEAD_PARTS := ["Head", "BrowL", "BrowR", "LidL", "LidR", "UnderL", "UnderR", "MouthSmile", "MouthOh", "MouthWorry", "Hat_none", "Face_mask", "Nose", "Hair"]
## Where an ankle is on the plain body.
const ANKLE := Vector3(0.115, 0.1, -0.004)
## What hangs loose, and on what.
const LOOSE := {"Bobble": "Hat_beanie", "Streamers": "Hat_party", "Propeller": "Hat_propeller", "HenHead": "Hat_chicken", "MaskTails": "Face_mask", "SackBag": "Back_sack", "CapeCloth": "Back_cape", "Teddy": "Back_teddy"}
## How each one walks: length of a step, how high the feet and body go, sway, lean, arms, how far apart the feet are,
## how hard they come down and how far they stay on their toes.
const WALKS := {
	"rookie": {"step": 1.0, "lift": 0.1, "bob": 0.03, "sway": 0.022, "lean": 0.05, "arms": 1.0, "wide": 1.0, "stomp": 0.0, "toes": 0.0},
	"cat": {"step": 1.08, "lift": 0.08, "bob": 0.016, "sway": 0.034, "lean": 0.03, "arms": 0.7, "wide": 0.45, "stomp": 0.0, "toes": 0.16},
	"muscle": {"step": 1.1, "lift": 0.14, "bob": 0.03, "sway": 0.045, "lean": 0.02, "arms": 1.15, "wide": 1.3, "stomp": 0.045, "toes": 0.0},
	"professor": {"step": 0.92, "lift": 0.08, "bob": 0.026, "sway": 0.014, "lean": 0.15, "arms": 0.5, "wide": 0.9, "stomp": 0.0, "toes": 0.0},
	"acrobat": {"step": 1.12, "lift": 0.15, "bob": 0.055, "sway": 0.02, "lean": -0.03, "arms": 1.25, "wide": 0.8, "stomp": 0.0, "toes": 0.24},
	"granny": {"step": 0.62, "lift": 0.04, "bob": 0.014, "sway": 0.038, "lean": 0.14, "arms": 0.45, "wide": 1.2, "stomp": 0.0, "toes": 0.0},
	"baker": {"step": 0.8, "lift": 0.07, "bob": 0.034, "sway": 0.06, "lean": -0.06, "arms": 0.8, "wide": 1.15, "stomp": 0.02, "toes": 0.0},
	"dot": {"step": 0.85, "lift": 0.12, "bob": 0.04, "sway": 0.012, "lean": 0.1, "arms": 0.35, "wide": 0.8, "stomp": 0.0, "toes": 0.1},
	"heat": {"step": 1.12, "lift": 0.11, "bob": 0.038, "sway": 0.036, "lean": 0.0, "arms": 1.15, "wide": 1.05, "stomp": 0.0, "toes": 0.05},
}
## What the left arm does out of boredom, and how much the head tips. Like GESTURES.
const FIDGETS := {
	"rookie": [-0.35, 1.2, -2.3, 0.75, 0.1],
	"cat": [-1.0, 0.25, -1.7, -0.2, -0.12],
	"muscle": [-0.25, 1.35, -2.1, 0.2, 0.0],
	"professor": [-0.95, 0.1, -1.95, -0.55, 0.14],
	"acrobat": [-0.2, 2.6, -0.25, 0.1, -0.15],
	"granny": [-0.55, 0.5, -1.9, 0.3, 0.08],
	"baker": [-0.7, 0.25, -1.1, -0.9, -0.08],
	"dot": [-1.0, 0.1, -2.05, -0.5, 0.05],
	"heat": [-0.4, 0.9, -2.2, 0.4, -0.1],
}
## How far the hips go down to sneak, for plain legs.
const DUCK := 0.15
const FIDGET_SECONDS := 1.9
## For the left side: how far the arm goes forward and out, and how far the elbow bends forward and in.
const GESTURES := {
	"hold": [-0.72, 0.02, -0.75, -0.6],
	"wave": [-0.1, 2.1, -0.2, 0.5],
	"lob": [-0.1, 2.1, -0.2, 0.5],
	"cheer": [-0.35, 2.55, -0.3, 0.1],
	"scared": [-1.15, 0.42, -1.55, -0.45],
	"hands_up": [-0.45, 1.8, -0.35, 0.8],
	"think": [-0.75, 0.0, -1.85, -0.75],
	"tiptoe": [-0.5, 0.34, -1.8, -0.12],
	"hero": [0.15, 0.62, -0.75, -1.25],
}

var face: Face
## The bent body, see body_shape.gd.
var shape: BodyShape
## How big this one is, set by the look. Before that everybody has their eyes at the same height.
var build := Vector3.ONE
## One of GESTURES, or "" to just swing the arms.
var gesture := ""
## A funny move, see emotes.gd. Goes over everything else.
var emotes := Emotes.new()
## Wave and think with one arm only.
var one_arm := false
## Shuffles the feet when turning on the spot. Not for a burglar on a turntable.
var steps_to_turn := false
## Sits on a bench facing this way (a global turn), or stands with NAN.
var seat_turn := NAN

var _upper := Node3D.new()
var _parts := {}
## Head parts of everybody, by name.
var _heads := {}
## The plain meshes, and where they are on the plain body or on the plain head.
var _plain := {}
var _rest := {}
## How far straps lie off the body because of a coat.
var _thick := 0.0
var _time := randf() * 10.0
var _crouch := 0.0
## The same, but with a spring: ducks a little too deep and comes back.
var _sink := 0.0
var _sink_speed := 0.0
var _gait := Gait.new(PackedVector3Array([Vector3(ANKLE.x, 0, ANKLE.z), Vector3(-ANKLE.x, 0, ANKLE.z)]), PackedFloat32Array([0.0, 0.5]))
var _walk: Dictionary = WALKS["rookie"]
var _who := "rookie"
var _last := Transform3D.IDENTITY
var _speed := 0.0
## Where the hips are, and how far they may go up or down in this frame.
var _height := 0.0
var _step := 1.0
## Leaning forward and sideways, and things that follow late: angle and how fast it changes.
var _lean := Vector2.ZERO
var _late := Vector2.ZERO
var _late_speed := Vector2.ZERO
var _was_acting := false
var _until_fidget := randf_range(3.0, 9.0)
## Side -> arm forward, arm out, elbow forward, elbow in.
var _arms := {"L": Vector4.ZERO, "R": Vector4.ZERO}


func _init() -> void:
	add_child(_upper)
	var source := MODEL.instantiate()
	for part in source.find_children("*", "MeshInstance3D", true, false):
		part.owner = null
		part.get_parent().remove_child(part)
		_parts[String(part.name)] = part
		(self if String(part.name).begins_with("Leg") or String(part.name).begins_with("Shin") or String(part.name).begins_with("Foot") else _upper).add_child(part)
	source.free()
	var more := MORE.instantiate()
	for part: Node3D in more.find_children("*", "MeshInstance3D", true, false):
		part.owner = null
		part.get_parent().remove_child(part)
		_parts[String(part.name)] = part
		_upper.add_child(part)
	more.free()
	for scene: PackedScene in [PEOPLE, STYLES]:
		var people := scene.instantiate()
		for part: MeshInstance3D in people.find_children("*", "MeshInstance3D", true, false):
			_heads[String(part.name)] = part.mesh
		people.free()
	for part_name in ["Hair_bald", "Hat_none_bald"]:
		_heads[part_name] = ArrayMesh.new()
	for part_name: String in HEAD_PARTS:
		_heads[part_name + "_" + Burglars.ROOKIE] = _parts[part_name].mesh
	for part_name: String in _parts:
		_plain[part_name] = _parts[part_name].mesh
		_rest[part_name] = _parts[part_name].position
	for part_name: String in LOOSE:
		Face.hang(_parts[part_name], _parts[LOOSE[part_name]])
	face = Face.new(_parts, 1.5)
	face.is_lively = true
	for part_name: String in _parts:
		if part_name.begins_with("Hat_") or part_name.begins_with("Face_") or part_name in ["Hair", "Nose"]:
			Face.hang(_parts[part_name], face.head)
	for side in ["L", "R"]:
		Face.hang(_parts["Foot" + side], _parts["Shin" + side])
		Face.hang(_parts["Shin" + side], _parts["Leg" + side])
		Face.hang(_parts["Fore" + side], _parts["Arm" + side])
	# Kit_heat_ShinL is something for the left shin that comes with that outfit.
	for part_name: String in _parts:
		if part_name.begins_with(KIT):
			if part_name.contains("_Foot"):
				_parts[part_name].hide()
			Face.hang(_parts[part_name], _parts[part_name.get_slice("_", 2)])
			_parts[part_name].position = Vector3.ZERO
	set_look(Wardrobe.DEFAULT_LOOK)


func set_look(look: Dictionary) -> void:
	for part_name: String in _parts:
		var split := part_name.split("_")
		if split.size() == 2:
			_parts[part_name].visible = look.get(split[0].to_lower(), "") == split[1]
	if look["hat"] == "heat":  # a ski mask covers the whole face
		for part_name: String in _parts:
			if part_name.begins_with("Face_"):
				_parts[part_name].hide()
	# A beard and a cape cover what somebody wears round the neck.
	for part_name: String in _parts:
		if part_name.begins_with("Front_"):
			_parts[part_name].visible = part_name.ends_with("_" + look["outfit"]) and look["face"] != "beard"
		elif part_name.begins_with("Rear_"):
			_parts[part_name].visible = part_name.ends_with("_" + look["outfit"]) and look["back"] != "cape"
		elif part_name.begins_with(KIT) and not part_name.contains("_Foot"):
			_parts[part_name].visible = part_name.get_slice("_", 1) == look["outfit"]
	for foot: String in ["FootL", "FootR"]:
		if not _plain.has("Own" + foot):
			_plain["Own" + foot] = _plain[foot]
		_plain[foot] = _plain.get("%s%s_%s" % [KIT, look["outfit"], foot], _plain["Own" + foot])
	# Any hat squashes the hair.
	_parts["Hat_none"].visible = look["hat"] == "none"
	_who = look.get("who", Burglars.ROOKIE)
	_walk = WALKS.get(_who, WALKS["rookie"])
	for part_name: String in HEAD_PARTS:
		var chosen: String = look.get(STYLED.get(part_name, ""), Looks.OWN)
		if part_name == "Hair":
			chosen = HAIR_HATS.get(look["hat"], chosen)
		_plain[part_name] = _heads.get(part_name + "_" + chosen, _heads[part_name + "_" + _who])
	shape = BodyShape.of(_who, look.get("build", "own"))
	_thick = Wardrobe.ITEMS["outfit"][look["outfit"]].get("thick", 0.0)
	_put_on_shape()
	Paint.dress(_parts, look)


## Bends everything that shows into the shape of this burglar.
func _put_on_shape() -> void:
	var wide: float = ANKLE.x * shape.leg_apart * lerpf(1.0, float(_walk["wide"]), 0.6)
	_gait.homes = PackedVector3Array([Vector3(wide, 0, ANKLE.z), Vector3(-wide, 0, ANKLE.z)])
	build = Vector3.ONE * shape.build
	scale = build
	_height = 0.0
	for part_name: String in _parts:
		var part: MeshInstance3D = _parts[part_name]
		var holder: String = LOOSE.get(part_name, "")
		if part.visible and (holder == "" or _parts[holder].visible):
			_bend(part, part_name, holder)


func _bend(part: MeshInstance3D, part_name: String, holder: String) -> void:
	var plain: Mesh = _plain[part_name]
	if part_name.begins_with(KIT):
		var limb := part_name.get_slice("_", 2)
		if limb.begins_with("Arm"):
			part.mesh = shape.bend_arm(plain, false, 1.0 if limb.ends_with("L") else -1.0)
		elif limb.begins_with("Fore"):
			part.mesh = shape.bend_arm(plain, true, 1.0 if limb.ends_with("L") else -1.0)
		else:
			part.mesh = shape.bend_leg(plain, limb.begins_with("Shin"))
		return
	var way := 1.0 if part_name.ends_with("L") else -1.0
	var mirrored := Vector3(way, 1, 1)
	match part_name.trim_suffix("L").trim_suffix("R"):
		"Leg", "Shin":
			part.mesh = shape.bend_leg(plain, part_name.begins_with("Shin"))
			if part_name.begins_with("Shin"):
				part.position = Vector3(0, -shape.thigh, 0)
		"Foot":
			part.mesh = shape.bend_foot(plain)
			part.position = Vector3(0, -shape.thigh, 0)
		"Arm", "Fore":
			part.mesh = shape.bend_arm(plain, part_name.begins_with("Fore"), way)
			part.position = (shape.elbow() if part_name.begins_with("Fore") else shape.shoulder()) * mirrored
		"Eye", "Lid", "Under":
			var size: float = shape.eyes[0 if way > 0.0 else 1]
			part.mesh = plain
			part.scale = Vector3.ONE * size * shape.head_size()
			# Small eyes would drown in the head.
			part.position = shape.head_point(_rest[part_name] - _rest["Head"]) + Vector3(0, 0, (1.0 - size) * 0.075) * shape.head_size()
		_:
			var on_head := part == face.head or face.head.is_ancestor_of(part)
			var at: Vector3 = _rest[part_name] - (_rest["Head"] if on_head else Vector3.ZERO)
			part.mesh = shape.bend(plain, at, on_head, _thick if part_name.begins_with("Back_") else 0.0)
			if part == face.head:
				part.position = shape.neck()
			elif holder != "":
				part.position = _place(at, on_head) - _place(_rest[holder] - (_rest["Head"] if on_head else Vector3.ZERO), on_head)
			else:
				part.position = _place(at, on_head)
	face.stay_at(part_name, part.position)


func _place(at: Vector3, on_head: bool) -> Vector3:
	return shape.head_point(at) if on_head else shape.body_point(at)


## A point on the inside of a glove, in global space: 0 is the elbow, 1 the tips of the fingers.
func palm(side: String, far := 0.8) -> Vector3:
	var fore: MeshInstance3D = _parts["Fore" + side]
	var box := fore.mesh.get_aabb()
	return fore.global_transform * Vector3(box.get_center().x, box.position.y * far, box.get_center().z)


## Where something carried in both hands belongs, in global space.
func hands_position() -> Vector3:
	return to_global(_upper.transform * (shape.body_point(Vector3(0, 0.74, 0)) + Vector3(0, 0, 0.44 + shape.belly)))


## Call every frame with how fast the burglar is moving.
func animate(delta: float, speed: float, sneaking := false, holding := false) -> void:
	_time += delta
	var is_seated := not is_nan(seat_turn)
	if is_seated:
		global_rotation.y = seat_turn
		speed = 0.0
	_crouch = move_toward(_crouch, 1.0 if sneaking and not is_seated else 0.0, delta * 5.0)
	var tick := minf(delta, 0.04)
	_sink_speed += (((1.0 if sneaking and not is_seated else 0.0) - _sink) * 120.0 - _sink_speed * 16.0) * tick
	_sink = clampf(_sink + _sink_speed * tick, -0.12, 1.15)
	var went := Gait.moved(self, _last, speed, delta)
	if is_inside_tree():
		_last = global_transform
	var turned: float = went[1] if speed > 0.15 or steps_to_turn else 0.0
	_lean_along(delta, speed, turned)
	_plan_steps(speed / build.z)
	_step = 1.9 * delta
	_gait.update(delta, went[0], turned)
	var amount := _gait.amount
	var angle := _gait.phase * TAU
	emotes.update(delta)
	if emotes.mood != "":
		face.mood = emotes.mood
	elif _was_acting:
		face.mood = "calm"
	_was_acting = emotes.mood != ""
	_place_body(angle, amount)
	var pose := gesture
	if pose == "":
		pose = "hold" if holding else ("tiptoe" if _crouch > 0.5 else "")
	var bored := _fidget(delta, pose == "" and amount == 0.0 and emotes.id == "")
	for side in ["L", "R"]:
		_move_arm(side, pose if not one_arm or side == "L" else "", angle, amount, bored, delta)
	face.nod = bored * FIDGETS.get(_who, FIDGETS["rookie"])[4]
	face.update(delta)
	if not face.target.is_finite():
		# The head stays steadier than the body.
		face.head.rotation -= _upper.rotation * 0.75
	face.head.rotation += emotes.head
	_move_loose(delta, amount)
	emotes.lie_down([_upper, _parts["LegL"], _parts["LegR"]])


## Leans into speeding up, stopping and turning.
func _lean_along(delta: float, speed: float, turned: float) -> void:
	var push := clampf((speed - _speed) * 9.0, -1.0, 1.0)
	_speed = lerpf(_speed, speed, 1.0 - exp(-7.0 * delta))
	var roll := clampf(turned / maxf(delta, 0.001) * _speed * 0.018, -0.2, 0.2)
	_lean = _lean.lerp(Vector2(push * 0.16, -roll), 1.0 - exp(-8.0 * delta))


## Longer, higher steps with both feet off the floor when fast, and careful high ones when sneaking.
func _plan_steps(speed: float) -> void:
	var legs := shape.reach
	speed /= legs
	# Big shoes on short legs roll less, or the heel would come up to the hip.
	var roll := minf(1.0, 0.95 * legs / shape.foot)
	roll *= roll
	var run := smoothstep(1.6, 3.4, speed) * (1.0 - _crouch)
	_gait.stride = legs * lerpf(clampf(0.55 + 0.34 * speed, 0.6, 2.2) * float(_walk["step"]), clampf(0.4 + 0.36 * speed, 0.5, 1.2), _crouch)
	_gait.duty = lerpf(lerpf(0.62, 0.36, run), 0.66, _crouch)
	# Never further than the legs can reach.
	_gait.stride = minf(_gait.stride, legs * lerpf(0.5, 0.42, _crouch) / _gait.duty)
	_gait.behind = 0.1 * run
	_gait.lift = legs * lerpf(float(_walk["lift"]) * (1.0 + 0.5 * run), 0.17, _crouch)
	_gait.strike = roll * lerpf(0.42, 0.0, _crouch)
	_gait.push = roll * lerpf(0.5, 0.62, run)
	_gait.tiptoe = roll * lerpf(float(_walk["toes"]) * _gait.amount, 0.3, _crouch)
	_gait.ball = 0.27 * shape.foot
	_gait.steepest = roll * lerpf(0.55, 0.42, _crouch)
	_gait.highest = ANKLE.y * shape.foot + legs * lerpf(0.127, 0.1, _crouch)
	_gait.heel = 0.09 * shape.foot
	_gait.ankle = ANKLE.y * shape.foot
	_gait.longest = 0.3 * legs


## Hips sink when a foot lands and rise over the standing leg. Legs reach for their feet.
func _place_body(angle: float, amount: float) -> void:
	var run := inverse_lerp(0.62, 0.36, _gait.duty) * (1.0 - _crouch)
	var beat := fposmod(_gait.phase * 2.0, 1.0)
	var idle := 1.0 - amount
	var sway := cos(angle - PI * _gait.duty) * float(_walk["sway"]) * amount * (1.0 - 0.4 * run) * (1.0 + 0.9 * _crouch) + clampf(sin(_time * 0.55) * 1.6, -1.0, 1.0) * 0.016 * idle + emotes.hips.x * shape.reach
	var twist := cos(angle) * (0.14 + 0.08 * run) * amount
	var height := lerpf(lerpf(shape.hip - 0.004, shape.hip - 0.028 * shape.reach, amount), shape.hip - DUCK * shape.reach, _sink)
	# Low when a foot has just landed, high over the standing leg.
	var bounce := -cos(TAU * (beat - lerpf(0.12, 0.38, run))) * amount
	height += bounce * float(_walk["bob"]) * 1.3 * shape.reach * (1.0 - 0.2 * _crouch)
	height += emotes.hips.y * shape.reach
	height -= float(_walk["stomp"]) * shape.reach * 1.7 * minf(1.0, beat * 7.0) * exp(-beat * 6.0) * amount * (1.0 - _crouch)
	var hips := {}
	var i := 0
	for side in ["L", "R"]:
		var way := 1.0 if i == 0 else -1.0
		var hip := Vector3(0.1 * shape.leg_apart * way + sway, 0.0, -0.1 * shape.leg_apart * way * sin(-twist * 0.7) - 0.1 * _sink * shape.reach + emotes.hips.z * shape.reach)
		hips[side] = [hip, _gait.ankle_at(i) + emotes.feet[i] * shape.reach]
		height = minf(height, Gait.highest_hip(hip, hips[side][1], 2.0 * shape.thigh - 0.01))
		i += 1
	if not is_nan(seat_turn):
		# Too short for the bench, so the feet dangle.
		height = 0.57
		for side in ["L", "R"]:
			var way := 1.0 if side == "L" else -1.0
			hips[side][1] = hips[side][0] + Vector3(0.0, height - 0.15 + 0.02 * way * sin(_time * 2.6), 0.2 + 0.07 * way * sin(_time * 2.6))
	if _height > 0.0:
		height = clampf(height, _height - _step, _height + _step)
	_height = height
	i = 0
	for side in ["L", "R"]:
		var leg: Node3D = _parts["Leg" + side]
		leg.position = hips[side][0] + Vector3(0, height, 0)
		var shin: Node3D = _parts["Shin" + side]
		var was := shin.quaternion
		Gait.reach(leg, _parts["Shin" + side], _parts["Foot" + side], hips[side][1], shape.thigh, shape.thigh, _gait.foot_basis(i))
		shin.quaternion = was.slerp(shin.quaternion, minf(1.0, 24.0 * _step / maxf(0.001, was.angle_to(shin.quaternion))))  # no knee snaps
		i += 1
	var breath := sin(_time * 1.8)
	_upper.rotation = Vector3(0.56 * _sink + (float(_walk["lean"]) + 0.16 * run) * amount + 0.035 * bounce * (1.0 - run) + _lean.x, twist * (1.25 - 0.5 * _crouch), -sway * 2.1 + _lean.y) + emotes.lean
	# Soft like a toy: a little flatter when landing, a little longer when rising.
	var soft := bounce * (0.03 + 0.022 * run) + 0.008 * breath - 0.03 * clampf(_sink_speed * 0.12, -1.0, 1.0) - 0.03 * _sink
	_upper.scale = Vector3(1.0 - soft * 0.5, 1.0 + soft, 1.0 - soft * 0.5)
	# Bends at the hips, not at the floor.
	_upper.position = Vector3(sway, height, -0.1 * _sink * shape.reach + emotes.hips.z * shape.reach) - _upper.basis * Vector3(0, shape.hip, 0)


## From 0 to 1 and back, now and then, while nothing happens.
func _fidget(delta: float, is_bored: bool) -> float:
	_until_fidget -= delta
	if _until_fidget < -FIDGET_SECONDS or (not is_bored and _until_fidget < 0.0):
		_until_fidget = randf_range(5.0, 12.0)
	return smoothstep(0.0, 0.5, sin(clampf(-_until_fidget / FIDGET_SECONDS, 0.0, 1.0) * PI))


func _move_arm(side: String, pose: String, angle: float, amount: float, bored: float, delta: float) -> void:
	var way := 1.0 if side == "L" else -1.0
	var run := inverse_lerp(0.62, 0.36, _gait.duty) * amount * (1.0 - _crouch)
	# Opposite to the leg, with the lower arm a moment later.
	var goal := Vector4(cos(angle) * way * (0.62 + 0.16 * run) * float(_walk["arms"]) * amount + 0.36 * run, 0.08 + 0.02 * sin(_time * 1.8) + 0.08 * run,
			-0.18 - (0.34 + 0.95 * run) * amount + 0.38 * cos(angle - 0.9) * way * amount, -0.2 * run)
	if pose != "":
		var values: Array = GESTURES[pose]
		goal = Vector4(values[0], values[1], values[2], values[3])
		match pose:
			"hold":
				goal.x += 0.05 * sin(angle * 2.0) * amount
			"wave":
				goal.w += 0.55 * sin(_time * 9.0)
			"cheer":
				goal.y += 0.22 * sin(_time * 11.0 + way)
			"scared", "hands_up":
				goal.x += 0.03 * sin(_time * 38.0 + way)
			"tiptoe":
				# Paws in front of the chest: one reaches out while the other comes back.
				goal.x += 0.34 * cos(angle) * way * amount + 0.03 * sin(_time * 2.2 + way)
				goal.z += 0.36 * sin(angle) * way * amount + 0.05 * sin(_time * 2.2 + 1.0 + way)
				goal.w += 0.12 * sin(angle) * amount
	elif bored > 0.0 and side == "L":
		var idea: Array = FIDGETS.get(_who, FIDGETS["rookie"])
		goal = goal.lerp(Vector4(idea[0], idea[1], idea[2] + 0.12 * sin(_time * 10.0), idea[3]), bored)
	goal = emotes.arm(side, goal)
	# Arms that hang go around a belly, not through it.
	goal.y += shape.out * clampf(1.0 - goal.y / 1.5, 0.0, 1.0)
	goal.y = minf(goal.y, shape.highest)
	var by: Vector4 = (goal - _arms[side]) * (1.0 - exp(-13.0 * delta))
	# Quick, but never a snap.
	_arms[side] += by * minf(1.0, 15.0 * delta / maxf(by.length(), 0.001))
	var now: Vector4 = _arms[side]
	_parts["Arm" + side].rotation = Vector3(now.x, 0.0, way * now.y)
	_parts["Fore" + side].rotation = Vector3(now.z, 0.0, way * now.w)


## The sack, the cape, the tail and the bobble come along a little late, and swing on after stopping.
func _move_loose(delta: float, amount: float) -> void:
	var step := minf(delta, 0.04)
	var bounce := (_upper.position.y + 0.03) * 5.0 * amount
	var goal := Vector2(minf(_speed, 5.0) * 0.045 + _lean.x * 1.5 + bounce, -_upper.rotation.z * 2.2 - _upper.rotation.y * 0.6)
	_late_speed += ((goal - _late) * 120.0 - _late_speed * 8.0) * step
	_late = (_late + _late_speed * step).clampf(-0.6, 0.6)
	_parts["SackBag"].rotation = Vector3(maxf(-0.03, _late.x * 0.6), 0, _late.y * 0.7)
	_parts["Teddy"].rotation = Vector3(maxf(0.0, _late.x * 0.35), 0, _late.y * 0.6)
	_parts["CapeCloth"].rotation = Vector3(maxf(0.0, _late.x * 1.1 + 0.02 * sin(_time * 1.6)), 0, _late.y * 0.4)
	_parts["MaskTails"].rotation = Vector3(_late.x * 0.9, 0, _late.y)
	_parts["Bobble"].rotation = Vector3(-_late.x * 0.9, 0, _late.y * 1.3)
	_parts["Streamers"].rotation = Vector3(-_late.x * 0.5, 0, _late.y)
	_parts["HenHead"].rotation = Vector3(-_late.x * 0.5, 0.25 * sin(_time * 0.8), 0)
	_parts["Propeller"].rotation.y += (0.8 + _speed * 5.0) * delta
	_swing(_parts["Back_tail"], shape.body_point(Vector3(0, 0.46, -0.205)), Vector3(_late.x * 0.25, 0.28 * sin(_time * 1.5) - _late.y, _late.y * 0.6))
	_swing(_parts["Back_ladder"], shape.body_point(Vector3(0, 0.96, -0.245)), Vector3(0, 0, _late.y * 0.25))
	_swing(_parts["Back_handbag"], shape.body_point(Vector3(-0.05, 0.76, -0.345)), Vector3(maxf(0.0, _late.x * 0.5), 0, _late.y * 0.8))


## Turns a part around a point.
static func _swing(part: Node3D, around: Vector3, by: Vector3) -> void:
	if part.visible:
		part.basis = Basis.from_euler(by)
		part.position = around - part.basis * around
