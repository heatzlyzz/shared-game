class_name Face
extends RefCounted
## Blinks, glances around and shows a mood on any model with a Head, eyes, lids and brows.

## How far the lids are shut (0 to 1), how angry the brows are (below 0 is worried), how high they are, and an open mouth.
## Models may have the mouths Smile, Oh, Worry and Grit (clenched teeth), and one of them shows.
const MOODS := {
	"calm": [0.0, 0.0, 0.0, false],
	"happy": [0.14, -0.1, 0.01, false],
	"sly": [0.36, 0.2, -0.004, false],
	"worried": [0.05, -0.34, 0.012, false],
	"scared": [-0.2, -0.36, 0.026, true],
	"angry": [0.24, 0.42, -0.012, false],
	"sleepy": [0.6, -0.08, -0.004, false],
	"asleep": [1.0, -0.12, 0.0, false],
	"snore": [1.0, -0.2, 0.006, true],
	"searching": [0.3, 0.2, 0.01, false],
}
## Small expressions: a mood, and which brow goes up (1 is the left one).
const WHIMS := [["happy", 0.0], ["happy", 1.0], ["sly", 0.0], ["sly", -1.0], ["searching", 1.0], ["calm", 1.0], ["calm", -1.0]]
const MOUTHS := ["MouthOh", "MouthWorry", "MouthGrit"]
## How far the lower lid comes up to meet the upper one.
const UNDER_ANGLE := 0.5
const BLINK_SECONDS := 0.17
const MOST_YAW := 1.05
const MOST_PITCH := 0.55

var mood := "calm"
## A global position to look at. Vector3.INF looks around on its own.
var target := Vector3.INF
## Added to where the head points, for nodding and drooping.
var nod := 0.0
var head: Node3D
## Now and then a small expression of its own while calm: a squint, a grin, one raised brow.
var is_lively := false
## Opens the mouth, whatever the mood is.
var is_talking := false

var _parts := {}
var _homes := {}
var _shut_angle := 1.0
var _shut := 0.0
var _brows := 0.0
var _lift := 0.0
var _look := Vector2.ZERO
var _glance := Vector2.ZERO
var _until_glance := 1.0
var _until_blink := randf_range(1.0, 4.0)
## Seconds until the next small expression, and which mood and raised brow it is.
var _until_whim := randf_range(3.0, 8.0)
var _whim := ["", 0.0]
var _raised := 0.0


## "shut_angle" is how far a lid turns to close the eye.
func _init(parts: Dictionary, shut_angle: float) -> void:
	_shut_angle = shut_angle
	head = parts["Head"]
	for part_name in ["LidL", "LidR", "UnderL", "UnderR", "EyeL", "EyeR", "BrowL", "BrowR", "MouthSmile"] + MOUTHS:
		if parts.has(part_name):
			hang(parts[part_name], head)
			_parts[part_name] = parts[part_name]
			_homes[part_name] = parts[part_name].position
	for mouth: String in MOUTHS:
		if _parts.has(mouth):
			_parts[mouth].hide()


## Makes a part follow another one, without moving it.
static func hang(part: Node3D, onto: Node3D) -> void:
	var at := part.position - onto.position
	part.get_parent().remove_child(part)
	onto.add_child(part)
	part.position = at


## Where a part is when it does not move.
func stay_at(part_name: String, at: Vector3) -> void:
	if _homes.has(part_name):
		_homes[part_name] = at


func update(delta: float) -> void:
	var feeling: Array = MOODS[_whim_or_mood(delta)]
	var weight := minf(1.0, delta * 11.0)
	_until_blink -= delta
	if _until_blink < 0.0:
		_until_blink = randf_range(1.6, 5.0) if randf() > 0.2 else 0.3
	var blink := clampf(1.0 - absf(_until_blink - BLINK_SECONDS / 2.0) / (BLINK_SECONDS / 2.0), 0.0, 1.0)
	_shut = lerpf(_shut, feeling[0], weight)
	_brows = lerpf(_brows, feeling[1], weight)
	_lift = lerpf(_lift, feeling[2], weight)
	_raised = lerpf(_raised, _whim[1], minf(1.0, delta * 8.0))
	var goal := _wanted_look(delta)
	_look = _look.lerp(goal, minf(1.0, delta * 7.0))
	head.rotation = Vector3(_look.y * 0.8 + nod, _look.x * 0.8, -_look.x * 0.06)
	# the eyes get there before the head does
	var eyes := (goal - _look * 0.8).limit_length(0.42)
	for side in ["L", "R"]:
		var way := 1.0 if side == "L" else -1.0
		_parts["Lid" + side].rotation.x = lerpf(_shut * _shut_angle, _shut_angle, blink)
		if _parts.has("Under" + side):
			var cheer := 0.3 if feeling == MOODS["happy"] else 0.0
			_parts["Under" + side].rotation.x = -UNDER_ANGLE * clampf(maxf(_parts["Lid" + side].rotation.x / _shut_angle, cheer), 0.0, 1.0)
		if _parts.has("Eye" + side):
			var eye: Node3D = _parts["Eye" + side]
			eye.rotation = eye.rotation.lerp(Vector3(eyes.y, eyes.x, 0.0), minf(1.0, delta * 20.0))
		if _parts.has("Brow" + side):
			_parts["Brow" + side].rotation.z = way * _brows
			_parts["Brow" + side].position.y = _homes["Brow" + side].y + _lift - blink * 0.004 + maxf(0.0, way * _raised) * 0.013
	if _parts.has("MouthOh"):
		var shown := "MouthOh" if feeling[3] or is_talking else ("MouthGrit" if mood == "angry" else ("MouthWorry" if feeling[1] < -0.3 else ""))
		_parts["MouthSmile"].visible = not _parts.has(shown)
		for mouth: String in MOUTHS:
			if _parts.has(mouth):
				_parts[mouth].visible = mouth == shown


## The mood, unless something crosses its mind.
func _whim_or_mood(delta: float) -> String:
	if not is_lively or mood != "calm" or is_talking:
		_whim = ["", 0.0]
		return mood
	_until_whim -= delta
	if _until_whim < 0.0:
		var is_over: bool = _whim[0] != ""
		_until_whim = randf_range(3.5, 9.0) if is_over else randf_range(1.0, 2.0)
		_whim = ["", 0.0] if is_over else WHIMS.pick_random()
	return _whim[0] if _whim[0] != "" else mood


## Yaw and pitch toward the target, or some idle direction.
func _wanted_look(delta: float) -> Vector2:
	if target.is_finite() and head.is_inside_tree():
		var way := head.get_parent_node_3d().global_transform.affine_inverse() * target - head.position
		var yaw := atan2(way.x, way.z)
		if absf(yaw) < 2.2:
			return Vector2(clampf(yaw, -MOST_YAW, MOST_YAW), clampf(-atan2(way.y - 0.2, Vector2(way.x, way.z).length()), -MOST_PITCH, MOST_PITCH))
		return Vector2.ZERO
	_until_glance -= delta
	if _until_glance < 0.0:
		_until_glance = randf_range(1.0, 3.5)
		_glance = Vector2(randf_range(-0.5, 0.5), randf_range(-0.08, 0.12)) if randf() < 0.6 else Vector2.ZERO
	return Vector2.ZERO if mood in ["asleep", "snore"] else _glance
