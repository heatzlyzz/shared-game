class_name DogModel
extends Node3D
## How the dog looks and moves. Dog decides what it does. Faces +Z.

const MODEL := preload("res://gameplay/models/dog.glb")

var face: Face

var _parts := {}
var _body := Node3D.new()
var _time := 0.0
var _lying := 0.0
var _ears := 0.0


func _init(fur := Color.WHITE) -> void:
	add_child(_body)
	var source := MODEL.instantiate()
	var all: Array[Node3D] = []
	for part in source.find_children("*", "MeshInstance3D", true, false):
		part.owner = null
		part.get_parent().remove_child(part)
		_parts[String(part.name)] = part
		(self if String(part.name).begins_with("Leg") else _body).add_child(part)
		all.append(part)
	source.free()
	Walker._paint(all, "Fur", fur, true)
	face = Face.new(_parts, 1.3)
	for side in ["L", "R"]:
		Face.hang(_parts["Ear" + side], face.head)


## "wag" is how many times faster than calm the tail goes, and "growl" puts the ears back.
func animate(delta: float, walked: float, is_moving: bool, is_lying: bool, wag := 0.0, growl := false) -> void:
	_time += delta
	_lying = lerpf(_lying, float(is_lying), minf(1.0, delta * 6.0))
	var step := walked * 16.0
	_body.position.y = lerpf(absf(sin(step)) * 0.02 * float(is_moving), -0.13, _lying)
	_body.scale.y = 1.0 + 0.03 * _lying * sin(_time * 2.0)
	_body.rotation.z = 0.05 * sin(_time * wag) if wag > 10.0 else 0.0
	face.nod = lerpf(0.0, 0.5, _lying) + (0.2 + 0.02 * sin(_time * 40.0) if growl else 0.0)
	_parts["Tail"].rotation.z = sin(_time * wag) * 0.6 if wag > 0.0 else lerpf(_parts["Tail"].rotation.z, 0.0, minf(1.0, delta * 5.0))
	# Ears flop with every step.
	_ears = lerpf(_ears, -0.5 if growl else (0.3 * absf(sin(step)) if is_moving else 0.04 * sin(_time * 1.3)), minf(1.0, delta * 12.0))
	for side in ["L", "R"]:
		_parts["Ear" + side].rotation.z = (1.0 if side == "L" else -1.0) * maxf(_ears, 0.0)
		_parts["Ear" + side].rotation.x = minf(_ears, 0.0)
	for leg in ["LegFrontL", "LegBackL", "LegFrontR", "LegBackR"]:
		_parts[leg].rotation.x = sin(step + (PI if leg in ["LegBackL", "LegFrontR"] else 0.0)) * 0.6 if is_moving else 0.0
		_parts[leg].scale.y = lerpf(1.0, 0.35, _lying)
	face.update(delta)
