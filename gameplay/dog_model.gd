class_name DogModel
extends Node3D
## How the dog looks and moves. Dog decides what it does. Faces +Z.

const MODEL := preload("res://gameplay/models/dog.glb")
const HIP := 0.2
const THIGH := 0.075
const SHIN := 0.095
const PAW := 0.03
const LEGS := ["FrontL", "FrontR", "BackL", "BackR"]

var face: Face

var _parts := {}
var _body := Node3D.new()
var _time := 0.0
var _lying := 0.0
var _ears := 0.0
var _ear_speed := 0.0
var _gait := Gait.new(PackedVector3Array([Vector3(0.08, 0, 0.14), Vector3(-0.08, 0, 0.14), Vector3(0.08, 0, -0.16), Vector3(-0.08, 0, -0.16)]), PackedFloat32Array([0.25, 0.75, 0.0, 0.5]))
var _last := Transform3D.IDENTITY
var _walked := 0.0
var _speed := 0.0
var _bend := 0.0


func _init(fur := Color.WHITE) -> void:
	add_child(_body)
	var source := MODEL.instantiate()
	var all: Array[Node3D] = []
	for part in source.find_children("*", "MeshInstance3D", true, false):
		part.owner = null
		part.get_parent().remove_child(part)
		_parts[String(part.name)] = part
		(self if String(part.name).begins_with("Leg") or String(part.name).begins_with("Shin") else _body).add_child(part)
		all.append(part)
	source.free()
	Walker._paint(all, "Fur", fur, true)
	face = Face.new(_parts, 1.3)
	for side in ["L", "R"]:
		Face.hang(_parts["Ear" + side], face.head)
	for leg: String in LEGS:
		Face.hang(_parts["Shin" + leg], _parts["Leg" + leg])
	_gait.ball = 0.0
	_gait.heel = 0.0
	_gait.ankle = PAW
	_gait.strike = 0.0
	_gait.push = 0.0
	_gait.most_at_once = 2


## "wag" is how many times faster than calm the tail goes, and "growl" puts the ears back.
func animate(delta: float, walked: float, _is_moving: bool, is_lying: bool, wag := 0.0, growl := false) -> void:
	_time += delta
	_lying = lerpf(_lying, float(is_lying), minf(1.0, delta * 6.0))
	var far := clampf(walked - _walked, 0.0, 0.3)
	_walked = walked
	var went := Gait.moved(self, _last, far / maxf(delta, 0.001), delta)
	if is_inside_tree():
		_last = global_transform
	_speed = lerpf(_speed, far / maxf(delta, 0.001), 1.0 - exp(-6.0 * delta))
	_bend = lerpf(_bend, clampf(went[1] / maxf(delta, 0.001) * 0.1, -0.3, 0.3), 1.0 - exp(-7.0 * delta))
	# One paw after the other when walking, two at a time across when trotting.
	var trot := smoothstep(0.9, 1.4, _speed)
	_gait.delays[0] = lerpf(0.25, 0.5, trot)
	_gait.delays[1] = lerpf(0.75, 1.0, trot)
	_gait.duty = lerpf(0.64, 0.46, trot)
	_gait.stride = lerpf(0.32, 0.46, trot)
	_gait.lift = lerpf(0.05, 0.07, trot)
	_gait.update(delta, went[0], went[1])
	var amount := _gait.amount
	var angle := _gait.phase * TAU
	var height := lerpf(HIP - 0.018 * amount + lerpf(0.004, 0.012, trot) * cos(angle * 2.0 - 2.4) * amount, HIP - 0.13, _lying)
	var roll := 0.05 * sin(_time * wag) if wag > 10.0 else 0.0
	_body.rotation = Vector3(0.025 * sin(angle * 2.0) * amount, 0.05 * cos(angle) * amount * (1.0 - trot) + _bend * 0.3, 0.035 * cos(angle - 1.0) * amount * (1.0 - trot) + roll)
	_body.scale.y = 1.0 + 0.03 * _lying * sin(_time * 2.0)
	_body.position = Vector3(0, height, 0) - _body.basis * Vector3(0, HIP, 0)
	for i in 4:
		var leg: Node3D = _parts["Leg" + LEGS[i]]
		var is_front := i < 2
		var way := 1.0 if i % 2 == 0 else -1.0
		leg.position = _body.transform * Vector3(0.075 * way, HIP, 0.14 if is_front else -0.16)
		# Lying down, the front paws point forward and the back ones are tucked in.
		var to := _gait.ankle_at(i).lerp(Vector3(0.085 * way, 0.036, 0.28) if is_front else Vector3(0.12 * way, 0.036, -0.06), _lying)
		Gait.reach(leg, _parts["Shin" + LEGS[i]], null, to, THIGH, SHIN, Basis.IDENTITY, 1.0 if is_front else -1.0)
	face.nod = lerpf(0.05 * sin(angle * 2.0 + 0.8) * amount, 0.5, _lying) + (0.2 + 0.02 * sin(_time * 40.0) if growl else 0.0)
	var tail: Node3D = _parts["Tail"]
	tail.rotation.z = lerpf(tail.rotation.z, sin(_time * wag) * 0.6 if wag > 0.0 else 0.12 * cos(angle - 1.0) * amount, minf(1.0, delta * 18.0))
	tail.rotation.y = -_bend * 1.4
	tail.rotation.x = lerpf(tail.rotation.x, 0.5 if growl else -0.35 * trot, minf(1.0, delta * 5.0))
	# Ears are heavy: they flop on after every step.
	var goal := -0.5 if growl else (0.12 + 0.28 * cos(angle * 2.0)) * amount * (0.6 + 0.6 * trot) + 0.04 * sin(_time * 1.3)
	var step := minf(delta, 0.04)
	_ear_speed += ((goal - _ears) * 170.0 - _ear_speed * 12.0) * step
	_ears += _ear_speed * step
	for side in ["L", "R"]:
		_parts["Ear" + side].rotation.z = (1.0 if side == "L" else -1.0) * maxf(_ears, 0.0)
		_parts["Ear" + side].rotation.x = minf(_ears, 0.0)
	face.update(delta)
