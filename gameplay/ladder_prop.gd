class_name LadderProp
extends Node3D
## The ladder from the shop: 3.6 m tall, its foot at the origin, the climbing side facing +Z.
## Turn it a little around X to lean it against something behind it (toward -Z).

const HEIGHT := 3.6


func _init() -> void:
	var model := preload("res://world/street/models/ladder.glb").instantiate()
	Textures.dress(model, true)
	add_child(model)


## Stands the foot here and rests the top against that point. The foot should be a meter or so away from it.
func lean(foot: Vector3, top: Vector3) -> void:
	var up := (top - foot).normalized()
	var front := (foot - top).slide(Vector3.UP).normalized()
	var side := up.cross(front).normalized()
	global_transform = Transform3D(Basis(side, up, side.cross(up)), foot)
