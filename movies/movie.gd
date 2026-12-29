class_name Movie
extends CanvasLayer
## A short scene made with the game's own world: black bars, a camera of its own, spoken lines, and a way to skip it.
## Use it like this:  movie.begin()  await movie.shoot(...)  movie.end()

## Never sent. Waiting for it stops a movie whose scene was left halfway.
signal _never

const BAR := 0.105
const SKIP_AFTER := 0.5
## The click that brings the window back to the front does not skip anything.
const WAKE_MSEC := 400

var camera := Camera3D.new()
var is_skipped := false

var _time := 0.0
var _open := 0.0
var _bars: Array[ColorRect] = []
var _black := ColorRect.new()
var _line: Label
var _line_left := 0.0
var _hint := KeyHints.new(15)
var _hidden: Array[Node] = []
var _camera_before: Camera3D
var _is_running := false
var _back_at := -WAKE_MSEC


func _init() -> void:
	layer = 60
	for i in 2:
		var bar := ColorRect.new()
		bar.color = Color.BLACK
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bars.append(bar)
		add_child(bar)
	_black.color = Color.BLACK
	_black.modulate.a = 0.0
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_black)
	_black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_line = UiLook.label(27)
	add_child(_line)
	add_child(_hint)
	_hint.text = "[Enter] skip"
	camera.attributes = CameraAttributesPractical.new()
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(camera)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_back_at = Time.get_ticks_msec()


func _process(delta: float) -> void:
	_time += delta
	# Some of them decide every frame whether to be seen.
	if _is_running:
		for other in _hidden:
			if is_instance_valid(other):
				other.hide()
	_open = move_toward(_open, 1.0 if _is_running else 0.0, delta * 3.5)
	var screen := get_viewport().get_visible_rect().size
	var height := screen.y * BAR * smoothstep(0.0, 1.0, _open)
	_bars[0].size = Vector2(screen.x, height)
	_bars[1].size = Vector2(screen.x, height + 1.0)
	_bars[1].position.y = screen.y - height
	_line.size = Vector2(screen.x, 44)
	_line.position = Vector2(0, screen.y * (1.0 - BAR) - 62.0)
	_line_left -= delta
	_line.visible = _line_left > 0.0
	_hint.position = Vector2(screen.x - _hint.size.x - 18.0, screen.y * BAR / 2.0 - _hint.size.y / 2.0)
	_hint.visible = _is_running and _time > SKIP_AFTER


func _input(event: InputEvent) -> void:
	if not _is_running or event is InputEventMouseMotion:
		return
	var wants: bool = event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel") or event is InputEventMouseButton and event.pressed
	if wants and _time > SKIP_AFTER and Time.get_ticks_msec() - _back_at > WAKE_MSEC:
		is_skipped = true
	get_viewport().set_input_as_handled()


## Puts everything else on the screen away and takes over the picture.
func begin() -> void:
	_is_running = true
	_time = 0.0
	_camera_before = get_viewport().get_camera_3d()
	for other: CanvasLayer in get_tree().current_scene.find_children("*", "CanvasLayer", true, false):
		if other != self and other.visible:
			other.hide()
			_hidden.append(other)
	camera.make_current()


## Gives everything back.
func end() -> void:
	_is_running = false
	_line_left = 0.0
	_black.modulate.a = 0.0
	for other in _hidden:
		if is_instance_valid(other):
			other.show()
	_hidden.clear()
	if is_instance_valid(_camera_before):
		_camera_before.make_current()


## One shot: the camera glides between two places while looking from one point to another. "each_frame" gets 0 to 1.
func shoot(seconds: float, from: Vector3, to: Vector3, look_from: Vector3, look_to: Vector3, fov := 42.0, fov_to := 0.0, each_frame := Callable()) -> void:
	var passed := 0.0
	while not is_skipped:
		var part := clampf(passed / seconds, 0.0, 1.0)
		# Eases in and out a little, but never stands still in the middle of a movement.
		var smooth := lerpf(part, smoothstep(0.0, 1.0, part), 0.6)
		if each_frame.is_valid():
			each_frame.call(part)
		camera.look_at_from_position(from.lerp(to, smooth), look_from.lerp(look_to, smooth))
		camera.fov = lerpf(fov, fov_to if fov_to > 0.0 else fov, smooth)
		if passed >= seconds:
			return
		await _next_frame()
		passed += get_process_delta_time()


func wait(seconds: float) -> void:
	var passed := 0.0
	while passed < seconds and not is_skipped:
		await _next_frame()
		passed += get_process_delta_time()


func _next_frame() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		await _never


## Blurs everything farther away than this. 0 keeps all of it sharp.
func focus(distance: float) -> void:
	camera.attributes.dof_blur_far_enabled = distance > 0.0
	camera.attributes.dof_blur_far_distance = distance
	camera.attributes.dof_blur_far_transition = maxf(distance, 0.1)
	camera.attributes.dof_blur_amount = 0.06


func say(line: String, seconds := 2.4, color := UiLook.CREAM) -> void:
	_line.text = line
	_line.add_theme_color_override("font_color", color)
	_line_left = seconds


## To black, or back from it.
func fade(to_black: bool, seconds := 0.35) -> void:
	var tween := create_tween()
	tween.tween_property(_black, "modulate:a", 1.0 if to_black else 0.0, seconds)
	await wait(seconds)


## Below the black, the bars and the lines.
func put_behind(what: Control) -> void:
	move_child(what, 0)
