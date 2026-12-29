class_name Sleeper
extends Node3D
## Grandpa or grandma in their own bed: breathes under a quilt, stirs when it gets noisy and sits up on waking.
## Homeowner decides when. Everybody's computer shows this on its own.

const QUILT := preload("res://world/furniture/models/sleep_quilt.glb")
## Which half of the bed, how high they lie, and where their feet are.
const PLACE := Vector3(-0.38, 0.74, 0.79)
const HIP := HomeownerModel.HIP_HEIGHT
## The same in a hammock, which hangs from this high.
const HAMMOCK_PLACE := Vector3(0, 1.0, 0.88)
## The head lies higher than the feet.
const TILT := 0.13
const ROPE := 1.42
const MeshKit := preload("res://world/lib/mesh_kit.gd")

var bed: Node3D

var _model: HomeownerModel
var _quilt: MeshInstance3D
var _place := PLACE
## Only in a hammock: everything that swings with it, and a blanket.
var _swing: Node3D
var _cover: Node3D
var _rise := 0.0
var _away := 0.0
var _time := 0.0


func _init(at: Node3D, info: Dictionary) -> void:
	bed = at
	_model = HomeownerModel.new(info["pajamas"], 10.0, info.get("who", "grandpa"))
	if at.name == "Hammock":
		_place = HAMMOCK_PLACE
	_model.position = _place
	_model.rotation.x = -PI / 2.0
	add_child(_model)
	_model.lie_down()
	if at.name == "Hammock":
		_hang()
		return
	var quilt := QUILT.instantiate()
	Textures.dress(quilt)
	add_child(quilt)
	quilt.position.y = 0.015
	_quilt = quilt.find_children("*", "MeshInstance3D", true, false)[0]


func _ready() -> void:
	global_transform = bed.global_transform


## Above the pillow, where the snoring comes from.
func head() -> Vector3:
	return bed.global_transform * Vector3(_place.x, 1.2, -0.62)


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
	if _swing:
		_cover.scale = Vector3(1.0, (1.0 + 0.05 * breath) * lerpf(1.0, 0.3, gone), lerpf(1.0, 0.62, up * (1.0 - gone)))
		return
	_shape("Up", up * (1.0 - gone))
	_shape("Empty", gone)
	_shape("Breath", breath * (1.0 - up) * (1.0 - gone))


## Turns a hammock around the ropes it hangs from.
func sway(angle: float) -> void:
	if _swing == null:
		return
	var turned := Transform3D(Basis(Vector3.BACK, angle), Vector3.UP * ROPE - Basis(Vector3.BACK, angle) * (Vector3.UP * ROPE))
	_swing.transform = turned
	var cloth: Node3D = bed.get_node("Model").cloth
	cloth.rotation.z = angle


## Puts the sleeper in the canvas, below a patchwork blanket.
func _hang() -> void:
	_swing = Node3D.new()
	add_child(_swing)
	var tilted := Node3D.new()
	tilted.transform = Transform3D(Basis(Vector3.RIGHT, TILT), _place + Vector3(0, -0.12, 0))
	_swing.add_child(tilted)
	_model.reparent(tilted, false)
	_model.position = Vector3(0, 0.05, 0)
	_cover = Node3D.new()
	_cover.position = Vector3(0, -0.03, 0.04)
	tilted.add_child(_cover)
	var kit := MeshKit.new(8)
	var patches: Array[Color] = [Color("c9483c"), Color("efe3c6"), Color("35598a"), Color("e0a63c"), Color("3f8f8a")]
	const LONG := 1.12
	for i in 5:
		for k in 6:
			for face in 2:
				kit.sheet("cloth", 4, 4, func(u: float, v: float) -> Vector3:
					var across := (i + (u if face == 0 else 1.0 - u)) / 5.0 * 2.0 - 1.0
					var along := (k + v) / 6.0
					var high := 0.4 * sqrt(minf(1.0, along / 0.2))
					return Vector3(across * lerpf(0.24, 0.36, smoothstep(0.0, 0.5, along)), high * pow(1.0 - pow(absf(across), 2.6), 0.6) - 0.01 * face - 0.02, -along * LONG), patches[(i * 2 + k) % 5])
	kit.commit(_cover)


func _shape(id: StringName, amount: float) -> void:
	_quilt.set_blend_shape_value(_quilt.find_blend_shape_by_name(id), amount)
