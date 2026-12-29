class_name HomeownerModel
extends Node3D
## How grandpa or grandma looks and moves. Homeowner decides what he does. Faces +Z.

const MODELS := {"grandpa": preload("res://gameplay/models/homeowner.glb"), "grandma": preload("res://gameplay/models/homeowner_grandma.glb")}
const HIP_HEIGHT := 0.62
const THIGH := 0.25
const SHIN := 0.27
const ANKLE := 0.1
## How far the body bends to sit up in bed.
const SIT_UP := 1.15

var face: Face
## 1 leans in and shakes the free fist.
var anger := 0.0
var light := SpotLight3D.new()

var _parts := {}
var _body := Node3D.new()
var _time := 0.0
var _dreaming := 0.0
var _gait := Gait.new(PackedVector3Array([Vector3(0.12, 0, 0), Vector3(-0.12, 0, 0)]), PackedFloat32Array([0.0, 0.5]))
var _last := Transform3D.IDENTITY
var _walked := 0.0
var _lean := 0.0
var _puff := 0.0


func _init(pajamas := Color(0.42, 0.6, 0.9), view_angle := 32.0, who := "grandpa") -> void:
	add_child(_body)
	var source: Node = MODELS[who].instantiate()
	var all: Array[Node3D] = []
	for part in source.find_children("*", "MeshInstance3D", true, false):
		part.owner = null
		part.get_parent().remove_child(part)
		_parts[String(part.name)] = part
		(self if String(part.name).begins_with("Leg") or String(part.name).begins_with("Shin") or String(part.name).begins_with("Foot") else _body).add_child(part)
		all.append(part)
	source.free()
	Walker._paint(all, "Pajamas", pajamas)
	face = Face.new(_parts, 1.18)
	for thing in ["Glasses", "Moustache"]:
		if _parts.has(thing):
			Face.hang(_parts[thing], face.head)
	for side in ["L", "R"]:
		Face.hang(_parts["Foot" + side], _parts["Shin" + side])
		Face.hang(_parts["Shin" + side], _parts["Leg" + side])
	Face.hang(_parts["ForeL"], _parts["ArmL"])
	# Slippers: hardly off the floor, and flat.
	_gait.stride = 0.9
	_gait.duty = 0.54
	_gait.lift = 0.05
	_gait.strike = 0.16
	_gait.push = 0.55
	_gait.ball = 0.12
	_gait.heel = 0.08
	_gait.ankle = ANKLE
	_gait.longest = 0.38
	_gait.highest = 0.26
	light.position = Vector3(-0.05, -0.075, 0.54)
	light.rotation_degrees = Vector3(-8, 180, 0)
	light.light_color = Color(1, 0.9, 0.65)
	light.light_energy = 6.0
	light.spot_range = 8.0
	light.spot_angle = view_angle
	light.shadow_enabled = true
	_parts["ArmR"].add_child(light)


func animate(delta: float, walked: float, _is_moving: bool) -> void:
	_time += delta
	var far := clampf(walked - _walked, 0.0, 0.3)
	_walked = walked
	var went := Gait.moved(self, _last, far / maxf(delta, 0.001), delta)
	if is_inside_tree():
		_last = global_transform
	_gait.update(delta, went[0], went[1])
	var amount := _gait.amount
	var angle := _gait.phase * TAU
	# He shuffles with a stiff back, from one leg to the other.
	var sway := cos(angle - PI * _gait.duty) * 0.034 * amount + 0.012 * sin(_time * 0.6) * (1.0 - amount)
	var height := HIP_HEIGHT - 0.006 - amount * (0.03 + 0.012 * cos(angle * 2.0 - 0.7))
	for i in 2:
		height = minf(height, Gait.highest_hip(Vector3(0.115 - 0.23 * i + sway, 0, 0), _gait.ankle_at(i), THIGH + SHIN - 0.002))
	for i in 2:
		var side: String = ["L", "R"][i]
		_parts["Leg" + side].position = Vector3(0.115 - 0.23 * i + sway, height, 0)
		Gait.reach(_parts["Leg" + side], _parts["Shin" + side], _parts["Foot" + side], _gait.ankle_at(i), THIGH, SHIN, _gait.foot_basis(i))
	_lean = lerpf(_lean, 0.03 + 0.07 * amount + 0.1 * anger, 1.0 - exp(-6.0 * delta))
	_body.rotation = Vector3(_lean, cos(angle) * 0.07 * amount, -sway * 1.7)
	_body.position = Vector3(sway, height + 0.004 * sin(_time * 1.6), 0) - _body.basis * Vector3(0, HIP_HEIGHT, 0)
	var arm: Node3D = _parts["ArmL"]
	arm.rotation.x = lerpf(cos(angle - 0.3) * 0.38 * amount, -1.5, anger)
	arm.rotation.z = lerpf(0.0, 0.25, anger)
	_parts["ForeL"].rotation.x = lerpf(-0.15 - 0.2 * amount + 0.18 * cos(angle - 1.2) * amount, -1.35 + 0.3 * sin(_time * 17.0), anger)
	# The flashlight keeps still, whatever the rest of him does.
	_parts["ArmR"].rotation = -_body.rotation * 0.8
	face.nod = 0.0
	face.update(delta)
	_flutter()
	if not face.target.is_finite():
		face.head.rotation -= _body.rotation * 0.7


## Every snore blows the moustache up, and anger makes it bristle.
func _flutter() -> void:
	if not _parts.has("Moustache"):
		return
	var puff := 0.0
	if face.mood == "snore":
		puff = 0.3 + 0.12 * sin(_time * 43.0)
	elif face.mood == "angry":
		puff = 0.12 + 0.05 * sin(_time * 29.0)
	_puff = lerpf(_puff, puff, 0.3)
	_parts["Moustache"].rotation.x = -_puff


## Call after animate(). Arms out in front, eyes shut, and the flashlight stays off.
func dream(is_dreaming: bool, delta: float) -> void:
	_dreaming = move_toward(_dreaming, 1.0 if is_dreaming else 0.0, delta * 4.0)
	light.visible = _dreaming < 0.5
	if _dreaming <= 0.0:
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
	_parts["Cord"].hide()  # its knot would poke through the quilt
	face.mood = "asleep"


## "up" is 0 flat on the pillow, 1 sitting up in alarm. "breath" goes from -1 to 1.
func rest(delta: float, up: float, breath: float) -> void:
	_time += delta
	var bend := Basis(Vector3.RIGHT, up * SIT_UP)
	_body.transform = Transform3D(bend, Vector3(0, HIP_HEIGHT, 0) - bend * Vector3(0, HIP_HEIGHT, 0))
	_body.position.z += 0.006 * breath * (1.0 - up)
	# Arms under the blanket, where nobody sees that they are gone. Sitting up, one hand reaches for the glasses that are not there.
	_parts["ArmL"].rotation = Vector3(0.1 - 1.2 * up, 0.0, -0.12 - 0.3 * up)
	_parts["ForeL"].rotation.x = -0.1 - 1.3 * up
	# His gown is flattened under there, or its pockets would come through.
	_parts["Body"].scale = Vector3(lerpf(0.84, 1.0, up), 1.0, lerpf(0.6, 1.0, up))
	_parts["ArmL"].visible = up > 0.2
	_parts["ArmR"].visible = up > 0.2
	face.mood = ("snore" if breath > 0.25 else "asleep") if up < 0.1 else ("sleepy" if up < 0.6 else "scared")
	face.nod = lerpf(-0.12 + 0.03 * breath, 0.0, up)
	face.update(delta)
	_flutter()
	face.head.rotation.y += -0.42 * (1.0 - up)
	face.head.rotation.z += 0.12 * (1.0 - up)
