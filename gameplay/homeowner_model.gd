class_name HomeownerModel
extends Node3D
## How grandpa or grandma looks and moves. Homeowner decides what he does. Faces +Z.

const MODELS := {"grandpa": preload("res://gameplay/models/homeowner.glb"), "grandma": preload("res://gameplay/models/homeowner_grandma.glb")}
const HIP_HEIGHT := 0.62
const THIGH := 0.25
const SHIN := 0.37
## How far the body bends to sit up in bed.
const SIT_UP := 1.15

var face: Face
## 1 leans in and shakes the free fist.
var anger := 0.0
var light := SpotLight3D.new()

var _parts := {}
var _body := Node3D.new()
var _time := 0.0
var _amount := 0.0
var _dreaming := 0.0


func _init(pajamas := Color(0.42, 0.6, 0.9), view_angle := 32.0, who := "grandpa") -> void:
	add_child(_body)
	var source: Node = MODELS[who].instantiate()
	var all: Array[Node3D] = []
	for part in source.find_children("*", "MeshInstance3D", true, false):
		part.owner = null
		part.get_parent().remove_child(part)
		_parts[String(part.name)] = part
		(self if String(part.name).begins_with("Leg") or String(part.name).begins_with("Shin") else _body).add_child(part)
		all.append(part)
	source.free()
	Walker._paint(all, "Pajamas", pajamas)
	face = Face.new(_parts, 0.62)
	for side in ["L", "R"]:
		Face.hang(_parts["Shin" + side], _parts["Leg" + side])
	Face.hang(_parts["ForeL"], _parts["ArmL"])
	light.position = Vector3(-0.05, -0.075, 0.54)
	light.rotation_degrees = Vector3(-8, 180, 0)
	light.light_color = Color(1, 0.9, 0.65)
	light.light_energy = 6.0
	light.spot_range = 8.0
	light.spot_angle = view_angle
	light.shadow_enabled = true
	_parts["ArmR"].add_child(light)


func animate(delta: float, walked: float, is_moving: bool) -> void:
	_time += delta
	_amount = lerpf(_amount, float(is_moving), minf(1.0, delta * 9.0))
	var step := walked * 7.0
	var reach := 0.0
	for side in ["L", "R"]:
		var phase := step + (0.0 if side == "L" else PI)
		# He shuffles: small steps, with a stiff knee.
		var thigh := sin(phase) * 0.4 * _amount
		var knee := 0.05 + maxf(0.0, -cos(phase)) * 0.6 * _amount
		_parts["Leg" + side].rotation.x = thigh
		_parts["Shin" + side].rotation.x = knee
		reach = maxf(reach, THIGH * cos(thigh) + SHIN * cos(thigh + knee))
	for side in ["L", "R"]:
		_parts["Leg" + side].position.y = reach
	_body.position.y = reach - HIP_HEIGHT + 0.004 * sin(_time * 1.6)
	_body.rotation = Vector3(0.05 + 0.1 * anger, sin(step) * 0.06 * _amount, sin(step) * 0.05 * _amount)
	var arm: Node3D = _parts["ArmL"]
	arm.rotation.x = lerpf(-sin(step) * 0.45 * _amount, -1.5, anger)
	arm.rotation.z = lerpf(0.0, 0.25, anger)
	_parts["ForeL"].rotation.x = lerpf(-0.15 - 0.2 * _amount, -1.35 + 0.3 * sin(_time * 17.0), anger)
	face.update(delta)


## Call after animate(). Arms out in front, eyes shut, and the flashlight stays off.
func dream(is_dreaming: bool, delta: float) -> void:
	_dreaming = move_toward(_dreaming, 1.0 if is_dreaming else 0.0, delta * 4.0)
	light.visible = _dreaming < 0.5
	if _dreaming <= 0.0:
		_parts["ArmR"].rotation = Vector3.ZERO
		return
	var bob := 0.07 * sin(_time * 2.1)
	_parts["ArmL"].rotation = _parts["ArmL"].rotation.lerp(Vector3(-1.45 + bob, 0.0, -0.08), _dreaming)
	_parts["ForeL"].rotation.x = lerpf(_parts["ForeL"].rotation.x, -0.08, _dreaming)
	_parts["ArmR"].rotation = Vector3(-0.35 - bob, 0.0, 0.08) * _dreaming
	face.mood = "snore" if sin(_time * 1.75) > 0.25 else "asleep"
	face.target = Vector3.INF
	face.head.rotation.x += (0.16 + 0.06 * sin(_time * 1.75)) * _dreaming


## For lying in bed, on the back. Sleeper turns the whole model.
func lie_down() -> void:
	light.hide()
	_parts["ArmR"].rotation = Vector3(1.25, 0.0, 0.1)
	if _parts.has("Glasses"):
		_parts["Glasses"].hide()
	face.mood = "asleep"


## "up" is 0 flat on the pillow, 1 sitting up in alarm. "breath" goes from -1 to 1.
func rest(delta: float, up: float, breath: float) -> void:
	var bend := Basis(Vector3.RIGHT, up * SIT_UP)
	_body.transform = Transform3D(bend, Vector3(0, HIP_HEIGHT, 0) - bend * Vector3(0, HIP_HEIGHT, 0))
	_body.position.z += 0.006 * breath * (1.0 - up)
	# Arms under the blanket. Sitting up, one hand reaches for the glasses that are not there.
	_parts["ArmL"].rotation = Vector3(0.1 - 1.2 * up, 0.0, -0.12 - 0.3 * up)
	_parts["ForeL"].rotation.x = -0.1 - 1.3 * up
	face.mood = ("snore" if breath > 0.25 else "asleep") if up < 0.1 else ("sleepy" if up < 0.6 else "scared")
	face.nod = lerpf(-0.12 + 0.03 * breath, 0.0, up)
	face.update(delta)
	face.head.rotation.y += -0.42 * (1.0 - up)
	face.head.rotation.z += 0.12 * (1.0 - up)
