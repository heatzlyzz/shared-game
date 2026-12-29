class_name Sleeper
extends Node3D
## Grandpa or grandma in their own bed: breathes under a quilt, stirs when it gets noisy and sits up on waking.
## Homeowner decides when. Everybody's computer shows this on its own.

const QUILT := preload("res://world/furniture/models/sleep_quilt.glb")
## Which half of the bed, how high they lie, and where their feet are.
const PLACE := Vector3(-0.38, 0.74, 0.79)
const HIP := HomeownerModel.HIP_HEIGHT

var bed: Node3D

var _model: HomeownerModel
var _quilt: MeshInstance3D
var _rise := 0.0
var _away := 0.0
var _time := 0.0


func _init(at: Node3D, info: Dictionary) -> void:
	bed = at
	_model = HomeownerModel.new(info["pajamas"], 10.0, info.get("who", "grandpa"))
	_model.position = PLACE
	_model.rotation.x = -PI / 2.0
	add_child(_model)
	_model.lie_down()
	var quilt := QUILT.instantiate()
	Textures.dress(quilt)
	add_child(quilt)
	quilt.position.y = 0.015
	_quilt = quilt.find_children("*", "MeshInstance3D", true, false)[0]


func _ready() -> void:
	global_transform = bed.global_transform


## Above the pillow, where the snoring comes from.
func head() -> Vector3:
	return bed.global_transform * Vector3(PLACE.x, 1.2, -0.62)


## The free floor beside the bed. Vector3.INF as long as the paths through the house are not known.
func bedside() -> Vector3:
	var map := get_world_3d().navigation_map
	var best := Vector3.INF
	var shortest := 1.7
	for spot: Vector3 in [Vector3(-1.3, 0, 0.1), Vector3(-1.2, 0, 0.6), Vector3(1.3, 0, 0.1), Vector3(-0.4, 0, 1.5), Vector3(0.4, 0, 1.5)]:
		var wanted := bed.global_transform * spot
		var found := NavigationServer3D.map_get_closest_point(map, wanted)
		var off := Vector2(found.x - wanted.x, found.z - wanted.z).length() + (0.0 if spot.x < 0.0 else 0.15)
		if off < shortest and absf(found.y - wanted.y) < 0.6:
			shortest = off
			best = Vector3(found.x, wanted.y, found.z)
	return best


## "noise" is 0 to 1, how close they are to waking up.
func follow(state: Homeowner.State, noise: float, delta: float) -> void:
	_time += delta
	var is_in_bed := state in [Homeowner.State.ASLEEP, Homeowner.State.WAKING]
	if is_in_bed and not _model.visible:
		_rise = 1.0
	_model.visible = is_in_bed
	_away = move_toward(_away, 0.0 if is_in_bed else 1.0, delta * 3.0)
	var stir := smoothstep(0.55, 1.0, noise) * 0.16
	_rise = move_toward(_rise, 1.0 if state == Homeowner.State.WAKING else stir, delta * (1.5 if state == Homeowner.State.WAKING else 0.7))
	var breath := sin(_time * 1.75)
	var up := smoothstep(0.0, 1.0, _rise)
	_model.rest(delta, up, breath)
	# The blanket sinks onto the empty bed when they get out.
	var gone := smoothstep(0.0, 1.0, _away)
	_shape("Up", up * (1.0 - gone))
	_shape("Empty", gone)
	_shape("Breath", breath * (1.0 - up) * (1.0 - gone))


func _shape(id: StringName, amount: float) -> void:
	_quilt.set_blend_shape_value(_quilt.find_blend_shape_by_name(id), amount)
