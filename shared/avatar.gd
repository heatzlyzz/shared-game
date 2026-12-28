class_name Avatar
extends Node3D
## The burglar as others see them, dressed in a chosen look. Faces +Z.
## Walks on real knees, and has a face (see face.gd) and gestures.

const MODEL := preload("res://shared/models/burglar.glb")
## Hats, faces and backs of the burglars from the shop.
const MORE := preload("res://shared/models/burglar_more.glb")
const HIP_HEIGHT := 0.55
const THIGH := 0.225
const SHIN := 0.325
const TOES := 0.17
const STEP_SPEED := 6.5
## For the left side: how far the arm goes forward and out, and how far the elbow bends forward and in.
const GESTURES := {
	"hold": [-0.72, 0.02, -0.75, -0.6],
	"wave": [-0.1, 2.1, -0.2, 0.5],
	"cheer": [-0.35, 2.55, -0.3, 0.1],
	"scared": [-1.15, 0.42, -1.55, -0.45],
	"hands_up": [-0.2, 1.75, -0.1, 1.2],
	"think": [-0.75, 0.0, -1.85, -0.75],
	"tiptoe": [-0.85, 0.3, -1.25, 0.15],
	"hero": [0.15, 0.62, -0.75, -1.25],
}

var face: Face
## How wide and tall this one is, set by the look.
var build := Vector3.ONE
## One of GESTURES, or "" to just swing the arms.
var gesture := ""
## Wave and think with one arm only.
var one_arm := false

var _upper := Node3D.new()
var _parts := {}
var _walked := 0.0
var _time := randf() * 10.0
var _crouch := 0.0
var _amount := 0.0
## Side -> arm forward, arm out, elbow forward, elbow in.
var _arms := {"L": Vector4.ZERO, "R": Vector4.ZERO}


func _init() -> void:
	add_child(_upper)
	var source := MODEL.instantiate()
	for part in source.find_children("*", "MeshInstance3D", true, false):
		part.owner = null
		part.get_parent().remove_child(part)
		_parts[String(part.name)] = part
		(self if String(part.name).begins_with("Leg") or String(part.name).begins_with("Shin") else _upper).add_child(part)
	source.free()
	var more := MORE.instantiate()
	for part: Node3D in more.find_children("*", "MeshInstance3D", true, false):
		part.owner = null
		part.get_parent().remove_child(part)
		_parts[String(part.name)] = part
		_upper.add_child(part)
	more.free()
	face = Face.new(_parts, 1.04)
	for part_name: String in _parts:
		if part_name.begins_with("Hat_") or part_name.begins_with("Face_"):
			Face.hang(_parts[part_name], face.head)
	for side in ["L", "R"]:
		Face.hang(_parts["Shin" + side], _parts["Leg" + side])
		Face.hang(_parts["Fore" + side], _parts["Arm" + side])
	set_look(Wardrobe.DEFAULT_LOOK)


func set_look(look: Dictionary) -> void:
	for part_name: String in _parts:
		var split := part_name.split("_")
		if split.size() == 2:
			_parts[part_name].visible = look.get(split[0].to_lower(), "") == split[1]
	var who: Dictionary = Burglars.ALL[look.get("who", Burglars.ROOKIE)]
	var body: Vector2 = who["size"]
	build = Vector3(body.x, body.y, body.x)
	scale = build
	# Wide and small people still have a normal head.
	face.head.scale = Vector3.ONE * body.y / build if body.x > body.y else Vector3.ONE
	var colors: Dictionary = Wardrobe.ITEMS["outfit"][look["outfit"]].duplicate()
	colors.merge(who.get("colors", {}))
	var painted := {}
	for part: MeshInstance3D in _parts.values():
		for i in part.mesh.get_surface_count():
			var material := part.mesh.surface_get_material(i)
			if colors.has(material.resource_name):
				if not painted.has(material.resource_name):
					painted[material.resource_name] = material.duplicate()
					painted[material.resource_name].albedo_color = colors[material.resource_name]
				part.set_surface_override_material(i, painted[material.resource_name])


## Where something carried in both hands belongs, in global space.
func hands_position() -> Vector3:
	return to_global(_upper.transform * Vector3(0, 0.88, 0.42))


## Call every frame with how fast the burglar is moving.
func animate(delta: float, speed: float, sneaking := false, holding := false) -> void:
	_time += delta
	_walked += speed * delta
	_crouch = move_toward(_crouch, 1.0 if sneaking else 0.0, delta * 5.0)
	_amount = lerpf(_amount, clampf(speed / 2.0, 0.0, 1.0), minf(1.0, delta * 10.0))
	var step := _walked * STEP_SPEED
	_move_legs(step)
	var pose := gesture
	if pose == "":
		pose = "hold" if holding else ("tiptoe" if _crouch > 0.5 else "")
	for side in ["L", "R"]:
		_move_arm(side, pose if not one_arm or side == "L" else "", step, delta)
	_upper.position.y += sin(_time * 1.8) * 0.005
	_upper.rotation = Vector3(0.34 * _crouch + 0.07 * _amount, sin(step) * 0.1 * _amount, sin(step) * 0.035 * _amount)
	_upper.scale = Vector3(1.0, 1.0 + 0.006 * sin(_time * 1.8), 1.0)
	face.nod = -0.26 * _crouch
	face.update(delta)


## Swings the thighs, bends the knees, and keeps the lower foot on the ground.
func _move_legs(step: float) -> void:
	var reach := 0.0
	for side in ["L", "R"]:
		var phase := step + (0.0 if side == "L" else PI)
		var thigh := sin(phase) * 0.62 * _amount
		var knee := 0.06 + maxf(0.0, -cos(phase)) * 1.05 * _amount
		thigh = lerpf(thigh, thigh * 0.55 - 1.2, _crouch)
		knee = lerpf(knee, knee * 0.8 + 1.5, _crouch)
		_parts["Leg" + side].rotation.x = thigh
		_parts["Shin" + side].rotation.x = knee
		var low := THIGH * cos(thigh) + SHIN * cos(thigh + knee) + TOES * maxf(0.0, sin(thigh + knee)) * 0.7
		reach = maxf(reach, low)
	for side in ["L", "R"]:
		_parts["Leg" + side].position.y = reach
	_upper.position.y = reach - HIP_HEIGHT


func _move_arm(side: String, pose: String, step: float, delta: float) -> void:
	var way := 1.0 if side == "L" else -1.0
	var goal := Vector4(-sin(step) * way * 0.6 * _amount, 0.05 + 0.025 * sin(_time * 1.8), -0.18 - 0.5 * _amount, 0.0)
	if pose != "":
		var values: Array = GESTURES[pose]
		goal = Vector4(values[0], values[1], values[2], values[3])
		match pose:
			"wave":
				goal.w += 0.55 * sin(_time * 9.0)
			"cheer":
				goal.y += 0.22 * sin(_time * 11.0 + way)
			"scared", "hands_up":
				goal.x += 0.03 * sin(_time * 38.0 + way)
			"tiptoe":
				goal.x += 0.14 * sin(step) * way
	_arms[side] = _arms[side].lerp(goal, minf(1.0, delta * 11.0))
	var now: Vector4 = _arms[side]
	_parts["Arm" + side].rotation = Vector3(now.x, 0.0, way * now.y)
	_parts["Fore" + side].rotation = Vector3(now.z, 0.0, way * now.w)
