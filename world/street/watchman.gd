extends Node3D
## The night watch: tips over a little further with every snore, catches himself, and has seen nothing.

const Snore := preload("res://world/street/snore.gd")
const LINES := ["I was resting one eye. Both of them.", "Halt! ...Oh. Nice sack.", "All quiet. I think.", "Burglars? Not on my shift.", "Nothing gets past... zzz...", "Moving house? At this hour? Good work.", "I counted the sheep. All there."]
const TIP_SECONDS := 7.0

var _model := HomeownerModel.new(Color(0.2, 0.3, 0.55))
var _snore := Snore.new()
var _speech := Label3D.new()
var _awake_left := 0.0
var _rest := 1.5
var _time := 0.0
var _line := 0


func _ready() -> void:
	add_child(_model)
	_model.scale = Vector3.ONE * 1.05
	_model.light.hide()
	_model.face.mood = "asleep"
	_snore.position = Vector3(0, 1.95, 0.2)
	add_child(_snore)
	_speech.font = UiLook.heading()
	_speech.font_size = 44
	_speech.outline_size = 14
	_speech.pixel_size = 0.0034
	_speech.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_speech.modulate = Color(1.0, 0.95, 0.8)
	_speech.position = Vector3(0, 2.55, 0.35)
	_speech.hide()
	add_child(_speech)


func wear(cap: Node3D) -> void:
	cap.get_parent().remove_child(cap)
	_model.face.head.add_child(cap)
	cap.position = _model.face.head.to_local(_model.to_global(Vector3(0, 1.66, 0.0)))


func wake(seconds: float) -> void:
	if _awake_left <= 0.0:
		_speech.text = LINES[_line % LINES.size()]
		_line += 1
	_awake_left = maxf(_awake_left, seconds)


func _process(delta: float) -> void:
	_time += delta
	_awake_left -= delta
	_rest -= delta
	var camera := get_viewport().get_camera_3d()
	var eye := camera.global_position if camera else Vector3.INF
	if eye.is_finite() and eye.distance_to(global_position + Vector3.UP * 1.5) < 2.9 and _rest < 0.0 and _awake_left <= 0.0:
		wake(3.4)
		_rest = 11.0
	var is_awake := _awake_left > 0.0
	_speech.visible = is_awake
	_snore.is_on = not is_awake
	var tip := fmod(_time, TIP_SECONDS) / TIP_SECONDS
	var lean := 0.0
	if not is_awake:
		# Slowly forward, then back with a jerk.
		lean = 0.3 * pow(minf(tip / 0.9, 1.0), 2.0) if tip < 0.9 else 0.3 * (1.0 - smoothstep(0.9, 0.94, tip)) - 0.05 * sin((tip - 0.9) * 10.0 * PI)
	_model.face.mood = ("scared" if _awake_left > 2.6 else "calm") if is_awake else ("scared" if tip > 0.92 else ("snore" if sin(_time * 1.75) > 0.2 else "asleep"))
	_model.face.target = eye if is_awake else Vector3.INF
	_model.animate(delta, 0.0, false)
	if not is_awake:
		_model.face.head.rotation.x += 0.28 + 0.06 * sin(_time * 1.75)
	_model.rotation.x = lerp_angle(_model.rotation.x, lean, 1.0 - exp(-14.0 * delta))
