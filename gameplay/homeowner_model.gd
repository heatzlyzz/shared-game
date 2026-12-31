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
## Where the free fist closes, from the elbow.
const FIST := Vector3(0.01, -0.258, 0.05)
## How long the bat needs to come around, and to get back up.
const HIT_SECONDS := 0.2
const AFTER_SECONDS := 0.55
const SPIN_SECONDS := 1.7
const UPPER_ARM := Vector3(0.09, -0.19, 0.005)
## Where the fist holds the phone, from the neck, and which way the elbow points.
const AT_EAR := Vector3(0.375, 0.17, 0.09)
const ELBOW_OUT := Vector3(0.75, -0.5, 0.45)

var face: Face
## 1 leans in and shakes the free fist.
var anger := 0.0
var light := SpotLight3D.new()
## 1 runs with the bat up in the air.
var fury := 0.0
## Hidden in bed, and in his dreams.
var bat := Bat.new()
var _dazed := 0.0
var _dazed_from := 1.0

var _parts := {}
var _body := Node3D.new()
var _time := 0.0
var _dreaming := 0.0
var _gait := Gait.new(PackedVector3Array([Vector3(0.12, 0, 0), Vector3(-0.12, 0, 0)]), PackedFloat32Array([0.0, 0.5]))
var _last := Transform3D.IDENTITY
var _walked := 0.0
var _lean := 0.0
var _puff := 0.0
## Seconds since the swing began, or below 0, and how long the wind-up takes.
var _swing := -1.0
var _wind := 0.7
## 1 to 0 while the swing carries him all the way around.
var _spin := 0.0
var _handset: Node3D
var _calling := 0.0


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
	bat.position = FIST
	bat.hide()
	_parts["ForeL"].add_child(bat)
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
	_dazed = maxf(0.0, _dazed - delta)
	var daze := sqrt(_dazed / _dazed_from)
	_body.rotation = Vector3(_lean - (0.2 + 0.1 * cos(_time * 5.0)) * daze, cos(angle) * 0.07 * amount, -sway * 1.7 + 0.17 * sin(_time * 5.0) * daze)
	_body.position = Vector3(sway, height + 0.004 * sin(_time * 1.6), 0) - _body.basis * Vector3(0, HIP_HEIGHT, 0)
	var arm: Node3D = _parts["ArmL"]
	arm.rotation.x = lerpf(cos(angle - 0.3) * 0.38 * amount, -1.5, anger)
	arm.rotation.z = lerpf(0.0, 0.25, anger)
	_parts["ForeL"].rotation.x = lerpf(-0.15 - 0.2 * amount + 0.18 * cos(angle - 1.2) * amount, -1.35 + 0.3 * sin(_time * 17.0), anger)
	_hold_bat(delta, amount, angle)
	# The flashlight keeps still, whatever the rest of him does.
	_parts["ArmR"].rotation = -_body.rotation * 0.8
	face.nod = 0.0
	face.update(delta)
	_flutter()
	if not face.target.is_finite():
		face.head.rotation -= _body.rotation * 0.7


## Winds up for so long, and then swings.
func swing(wind: float) -> void:
	_swing = 0.0
	_wind = wind


## Right now, whatever he was waiting for.
func hurry() -> void:
	if _swing >= 0.0:
		_swing = maxf(_swing, _wind - HIT_SECONDS * 0.6)


## Something hit his head. Rocks on his heels for so long.
func stagger(seconds: float) -> void:
	_swing = -1.0
	_dazed = seconds
	_dazed_from = maxf(seconds, 0.1)


## Nothing stopped the bat.
func spin() -> void:
	_spin = 1.0


## Over the shoulder on a walk, high up when he is furious, and then all the way around.
func _hold_bat(delta: float, amount: float, angle: float) -> void:
	if not bat.visible:
		return
	var arm: Node3D = _parts["ArmL"]
	var fore: Node3D = _parts["ForeL"]
	var bob := 0.05 * sin(angle * 2.0) * amount
	# Shoulder, elbow and wrist. The bat hardly turns in the fist: the whole arm rolls instead.
	var carry := [Vector3(-0.5 + bob, 0.0, 0.2), -1.75, 0.1]
	var up := [Vector3(-2.15 + bob * 2.0, 0.0, 0.3), -0.75, 0.25]
	var arm_now: Vector3 = (carry[0] as Vector3).lerp(up[0], fury)
	var fore_now := lerpf(carry[1], up[1], fury)
	var wrist := lerpf(carry[2], up[2], fury)
	if anger > 0.0 and fury < 1.0: # shakes it at somebody
		var shake := anger * (1.0 - fury)
		arm_now = arm_now.lerp(Vector3(-1.5, 0.0, 0.25), shake)
		fore_now = lerpf(fore_now, -0.75 + 0.2 * sin(_time * 17.0), shake)
	var twist := 0.0
	var roll := 0.42 # past his ear, not through it
	if _swing >= 0.0:
		_swing += delta
		var back := smoothstep(0.0, _wind * 0.6, _swing)
		var hit := clampf((_swing - _wind + HIT_SECONDS * 0.6) / HIT_SECONDS, 0.0, 1.0)
		hit = hit * hit * (3.0 - 2.0 * hit)
		var after := smoothstep(0.0, 1.0, (_swing - _wind - 0.25) / AFTER_SECONDS)
		var on := back * (1.0 - after)
		twist = (lerpf(1.0, -1.75, hit) + 0.03 * sin(_time * 40.0) * (1.0 - hit)) * on
		arm_now = arm_now.lerp(Vector3(-1.45, lerpf(0.75, -0.35, hit), 0.0), on)
		fore_now = lerpf(fore_now, lerpf(-0.75, -0.1, hit), on)
		wrist = lerpf(wrist, lerpf(-0.1, 0.35, hit), on)
		roll = lerpf(roll, lerpf(0.35, 1.5, minf(1.0, hit * 2.0)), on)
		if after >= 1.0:
			_swing = -1.0
	arm.basis = Basis.from_euler(arm_now) * Basis(Vector3.UP, roll)
	fore.rotation.x = fore_now
	bat.rotation.x = wrist
	_spin = move_toward(_spin, 0.0, delta / SPIN_SECONDS)
	twist -= TAU * 2.0 * (1.0 - pow(_spin, 2.0)) if _spin > 0.0 else 0.0
	_body.rotation.y += twist
	var turned := Basis.from_euler(_body.rotation)
	# Turns around his hips, not around the floor.
	_body.position += Basis.from_euler(_body.rotation - Vector3(0, twist, 0)) * Vector3(0, HIP_HEIGHT, 0) - turned * Vector3(0, HIP_HEIGHT, 0)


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


## Call after dream(). One hand holds the phone to his ear, the other one lets the flashlight hang.
func phone(is_calling: bool, delta: float) -> void:
	_calling = move_toward(_calling, 1.0 if is_calling else 0.0, delta * 3.5)
	if _handset:
		_handset.visible = is_calling and _calling > 0.5
	if _calling <= 0.0:
		return
	if _handset == null:
		var source := PrankCall.MODEL.instantiate()
		_handset = source.get_node("Handset")
		_handset.owner = null
		source.remove_child(_handset)
		source.free()
		_parts["ForeL"].add_child(_handset)
	var arm: Node3D = _parts["ArmL"]
	var fore: Node3D = _parts["ForeL"]
	var soft := smoothstep(0.0, 1.0, _calling)
	var neck := face.head.position
	var turn := Basis.from_euler(face.head.rotation)
	var fist := neck + turn * AT_EAR
	# Two bones to one point, with the elbow out.
	var way := fist - arm.position
	var upper := UPPER_ARM.length()
	var lower := FIST.length()
	var far := clampf(way.length(), 0.08, upper + lower - 0.005)
	var along := (upper * upper - lower * lower + far * far) / (2.0 * far)
	var aside := (ELBOW_OUT - way.normalized() * ELBOW_OUT.dot(way.normalized())).normalized()
	var elbow := way.normalized() * along + aside * sqrt(maxf(0.0, upper * upper - along * along))
	var arm_to := Basis(Quaternion(UPPER_ARM.normalized(), elbow.normalized()))
	var fore_to := Basis(Quaternion(FIST.normalized(), (arm_to.inverse() * (way - elbow)).normalized()))
	arm.basis = Basis(arm.basis.get_rotation_quaternion().slerp(arm_to.get_rotation_quaternion(), soft))
	fore.basis = Basis(fore.basis.get_rotation_quaternion().slerp(fore_to.get_rotation_quaternion(), soft))
	_parts["ArmR"].rotation.x += (0.75 + 0.1 * sin(_time * 1.3)) * soft
	# The keys face his cheek, and it leans toward his mouth.
	_handset.transform = Transform3D((arm.basis * fore.basis).inverse() * turn * Basis.from_euler(Vector3(0.3, -PI / 2.0, 0.0), EULER_ORDER_XYZ), FIST)
	face.head.rotation.z -= 0.08 * soft
	face.mood = ["searching", "angry", "scared", "sleepy"][int(_time / 1.6) % 4]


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
