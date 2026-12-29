class_name Wobbly
extends Usable
## Something loose: a chair, a stool, a plant. Bump into it and it wobbles, bump again and it falls over.
## Paintings hang crooked instead. E puts either of them right. Knocks decides what happens.

## Scene -> its name, how loud it falls, and what the burglar says to it.
const THINGS := {
	"office_chair": ["office chair", 15.0, "Sorry, chair. No hard feelings."],
	"dining_chair": ["chair", 15.0, "Sorry, chair. You were in the dark."],
	"stool": ["stool", 12.0, "That stool attacked first."],
	"piano_stool": ["piano stool", 12.0, "That was the wrong note."],
	"bath_stool": ["bath stool", 12.0, "Slippery little stool."],
	"laundry_basket": ["laundry basket", 7.0, "Great. Socks everywhere."],
	"plant_large": ["plant", 13.0, "Timber! ...Shh, plant."],
	"globe": ["globe", 16.0, "Oops. I dropped the world."],
	"easel": ["easel", 14.0, "Now it is modern art."],
	"dress_form": ["dress form", 12.0, "Pardon me, madam."],
	"rocking_horse": ["rocking horse", 14.0, "Whoa, boy. Whoa!"],
	"armor": ["suit of armor", 30.0, "Of all the things to bump into."],
}
## So many ways to fall.
const WAYS := 8
const CROOKED := 0.24
const FALL_SECONDS := 0.55

var what := ""
var loudness := 0.0
var sorry := ""
var is_painting := false
## Top to bottom.
var height := 1.0

var _base := Vector3.ZERO
## Its corners, measured from the middle of its foot.
var _corners: Array[Vector3] = []
## What moves -> where it stands when all is well.
var _rest := {}
var _move: Tween


func setup(thing: Node3D, info: Array) -> void:
	what = info[0]
	loudness = info[1]
	sorry = info[2]
	is_painting = info.size() > 3
	_base = thing.global_position
	global_position = _base
	var parts: Array = [thing] if is_painting else thing.get_children()
	for part in parts:
		if part is Node3D:
			_rest[part] = part.global_transform
	height = 0.0
	for mesh: VisualInstance3D in thing.find_children("*", "VisualInstance3D", true, false):
		if mesh is Light3D:
			continue
		var box := mesh.get_aabb()
		for i in 8:
			var corner := mesh.global_transform * box.get_endpoint(i) - _base
			_corners.append(corner)
			height = maxf(height, corner.y)


## How far it sticks out to this side.
func reach(way: Vector3) -> float:
	return _corners.reduce(func(most, corner): return maxf(most, corner.dot(way)), 0.0)


static func way_of(number: int) -> Vector3:
	return Vector3.BACK.rotated(Vector3.UP, TAU * number / WAYS)


## The room it needs to lie down that way.
func lying_box(way: Vector3) -> Transform3D:
	var side := way.cross(Vector3.UP)
	var size := Vector3((reach(side) + reach(-side)) * 0.9, reach(way) + reach(-way), height)
	var middle := _base + way * (reach(way) + height / 2.0) + side * (reach(side) - reach(-side)) / 2.0
	return Transform3D(Basis(way.cross(Vector3.DOWN) * size.x, Vector3.UP * size.y, way * size.z), middle + Vector3.UP * size.y / 2.0)


func is_lying() -> bool:
	return state != 0


func prompt(player: Player) -> String:
	if state == 0:
		return ""
	if is_painting:
		return "[E] hang it straight again"
	return "[E] set the %s up again" % what if _is_free(player) else ""


func can_use(player: Player) -> bool:
	return prompt(player) != ""


func wanted_state(_player_id: int) -> int:
	return 0 if state != 0 else -1


func sound() -> String:
	return "put_down"


func noise(is_sneaking: bool) -> float:
	return 0.5 if is_sneaking else 2.0


## It would come up right under whoever stands here.
func _is_free(player: Player) -> bool:
	return Vector2(player.global_position.x - _base.x, player.global_position.z - _base.z).length() > 0.32 + minf(reach(Vector3.RIGHT), reach(Vector3.BACK))


## 0 stands, or hangs straight. Anything else is the way it fell, counted from 1.
func set_state(value: int) -> void:
	if value == state:
		return
	var was := state
	super(value)
	if _move:
		_move.kill()
	_move = create_tween()
	if is_painting:
		var goal := 0.0 if value == 0 else (CROOKED if value % 2 == 1 else -CROOKED)
		_move.tween_method(_hang, CROOKED * (1.0 if was % 2 == 1 else -1.0) if was != 0 else 0.0, goal, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	elif value > 0:
		var way := way_of(value - 1)
		_move.tween_method(func(angle: float): _lean(way, angle), 0.0, PI / 2.0, FALL_SECONDS).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		_move.tween_callback(func(): _lean(way, PI / 2.0, true))
		global_position = lying_box(way).origin * Vector3(1, 0, 1) + Vector3.UP * _base.y
	else:
		var way := way_of(was - 1)
		_lean(way, 0.0, true)
		_move.tween_method(func(angle: float): _lean(way, angle), PI / 2.0, 0.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		global_position = _base


## Rocks to and fro, and stays up. This time.
func wobble(way: Vector3) -> void:
	if state != 0 or is_painting:
		return
	if _move:
		_move.kill()
	_move = create_tween()
	_move.tween_method(func(time: float): _lean(way, 0.3 * sin(time * 11.0) * exp(-time * 2.6)), 0.0, 1.7, 1.7)
	_move.tween_callback(func(): _lean(way, 0.0))


## Tips it over the edge of its foot. The invisible shapes only follow when it is done, in one go.
func _lean(way: Vector3, angle: float, with_shapes := false) -> void:
	var to := way if angle >= 0.0 else -way
	var edge := _base + to * reach(to)
	var turn := Transform3D(Basis.IDENTITY, edge) * Transform3D(Basis(Vector3.UP.cross(to).normalized(), absf(angle))) * Transform3D(Basis.IDENTITY, -edge)
	for part: Node3D in _rest:
		if part is CollisionShape3D == with_shapes:
			part.global_transform = turn * _rest[part]


func _hang(angle: float) -> void:
	for part: Node3D in _rest:
		part.global_transform = _rest[part] * Transform3D(Basis(Vector3.BACK, angle))


## A word that pops up in the air, like in a comic. Never so close that it does not fit in the picture.
static func shout(parent: Node, word: String, at: Vector3, color := UiLook.SUN) -> void:
	var label := Label3D.new()
	label.text = word
	label.font = UiLook.heading()
	label.font_size = 72
	label.outline_size = 26
	label.outline_modulate = UiLook.INK
	label.modulate = color
	label.pixel_size = 0.0032
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.render_priority = 5
	label.outline_render_priority = 4
	parent.add_child(label)
	var eye := parent.get_viewport().get_camera_3d()
	if eye and eye.global_position.distance_to(at) < 2.2:
		at = eye.global_position - eye.global_basis.z * 1.6 + eye.global_basis.y * 0.36
	label.global_position = at
	label.scale = Vector3.ONE * 0.2
	var tween := label.create_tween()
	tween.tween_property(label, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(label, "position:y", label.position.y + 0.25, 0.9)
	tween.tween_property(label, "transparency", 1.0, 0.25)
	tween.tween_callback(label.queue_free)
