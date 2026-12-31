class_name LineOwl
extends Node3D
## Sleeps on the zipline with a nightcap on, and is not amused when somebody comes along.
## It flutters off to its side, and comes back when the cable is quiet again.

const MODEL := preload("res://gameplay/models/line_owl.glb")
## How far out and up it flies.
const AWAY := Vector2(1.5, 0.75)
const REST_SECONDS := 2.5
const SIZE := 1.15

## Somebody is riding, close by.
var is_bothered := false
## 1 flies off to the left of the riders, -1 to the right.
var side := 1.0

var _home := Transform3D.IDENTITY
var _parts := {}
var _time := 0.0
var _out := 0.0
var _rest := 0.0
var _sounds := SoundBox.new()


func _init() -> void:
	var model := MODEL.instantiate()
	add_child(model)
	add_child(_sounds)
	for part_name: String in ["Body", "Lids", "Eyes", "WingL", "WingR", "Cap"]:
		_parts[part_name] = model.find_child(part_name, true, false)


## "turn" is the way the zipline goes. The owl looks out over the garden.
func settle(at: Vector3, turn: float, which_side: float) -> void:
	side = which_side
	_home = Transform3D(Basis(Vector3.UP, turn + PI / 2.0 * side).scaled(Vector3.ONE * SIZE), at)
	global_transform = _home
	show()


func _process(delta: float) -> void:
	_time += delta
	if is_bothered:
		if _rest <= 0.0 and _out == 0.0:
			_sounds.play_at("owl", global_position, -9.0)
		_rest = REST_SECONDS
	_rest -= delta
	_out = move_toward(_out, 1.0 if _rest > 0.0 else 0.0, delta / (0.55 if _rest > 0.0 else 1.1))
	var far := smoothstep(0.0, 1.0, _out)
	var flap := sin(_time * 22.0) if _out > 0.0 else 0.0
	# It flies where it looks, which is +Z.
	global_transform = _home.translated_local(Vector3(0.12 * sin(_time * 2.1) * far, AWAY.y * far + 0.05 * flap * far, AWAY.x * far))
	_parts["Eyes"].visible = _out > 0.0
	_parts["Lids"].visible = _out <= 0.0
	var breath := 1.0 + 0.018 * sin(_time * 1.6) * (1.0 - far)
	_parts["Body"].scale = Vector3(breath, 1.0, breath)
	for wing: String in ["WingL", "WingR"]:
		var way := 1.0 if wing == "WingL" else -1.0
		_parts[wing].rotation.z = way * minf(1.0, _out * 6.0) * (1.25 + 0.75 * flap)
	_parts["Cap"].rotation.x = 0.1 * flap
