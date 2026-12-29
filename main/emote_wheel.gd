class_name EmoteWheel
extends CanvasLayer
## Hold G for a paper wheel with funny moves. Your own burglar shows each of them. Move the mouse to one and let go.
## A short press repeats the last one.

## An empty text means: the last one again.
signal picked(id: String)

const RADIUS := 236.0
const INNER := 74.0
const CELL := Vector2i(150, 170)
const PICTURE := Vector2(112, 127)
const AIM_FAR := 90.0
const AIM_NEAR := 24.0
const TAP_SECONDS := 0.22

var is_open := false
var can_open := func() -> bool: return true
var has_full_hands := func() -> bool: return false

var _face := Control.new()
var _shown := 0.0
var _aim := Vector2.ZERO
var _chosen := -1
var _held := 0.0
var _warm := PackedFloat32Array()
var _studio: SubViewport
var _models: Array[Avatar] = []
var _sounds := SoundBox.new()
var _ids := Emotes.ALL.keys()


func _ready() -> void:
	layer = 4
	add_child(_sounds)
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_face)
	_face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_face.draw.connect(_draw_wheel)
	_warm.resize(_ids.size())
	hide()


## Before anybody else: while the wheel is open the mouse chooses, and does not look around.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("emote") and not is_open and can_open.call():
		_open()
		get_viewport().set_input_as_handled()
	elif not is_open:
		return
	elif event.is_action_released("emote"):
		_close(true)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		_aim = (_aim + event.relative).limit_length(AIM_FAR)
		_choose(posmod(roundi((_aim.angle() + PI / 2.0) / TAU * _ids.size()), _ids.size()) if _aim.length() > AIM_NEAR else -1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel") or event is InputEventMouseButton and event.pressed:
		_close(event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT)
		get_viewport().set_input_as_handled()


func _open() -> void:
	is_open = true
	_aim = Vector2.ZERO
	_chosen = -1
	_held = 0.0
	if _studio == null:
		_build_studio()
	for model in _models:
		model.set_look(Career.look)
	_studio.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	show()
	_sounds.play("rustle", -10.0)


func _close(use_it: bool) -> void:
	is_open = false
	if not use_it or has_full_hands.call():
		return
	if _chosen >= 0:
		_sounds.play("pop", -8.0)
		picked.emit(_ids[_chosen])
	elif _held < TAP_SECONDS:
		picked.emit("")


func _choose(index: int) -> void:
	if index != _chosen:
		_chosen = index
		if index >= 0:
			_sounds.play("hover", -10.0)


func _process(delta: float) -> void:
	if not visible:
		return
	_held += delta
	if is_open and not can_open.call():
		_close(false)
	_shown = move_toward(_shown, 1.0 if is_open else 0.0, delta * 7.0)
	if _shown == 0.0:
		hide()
		_studio.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	for i in _ids.size():
		_warm[i] = lerpf(_warm[i], 1.0 if i == _chosen else 0.0, 1.0 - exp(-16.0 * delta))
		_models[i].emotes.goal = _ids[i]
		_models[i].animate(delta, 0.0)
	_face.queue_redraw()


func _draw_wheel() -> void:
	var middle := _face.size / 2.0
	var pop := 1.0 - pow(1.0 - _shown, 3.0)
	var slice := TAU / _ids.size()
	var is_full: bool = has_full_hands.call()
	_face.draw_rect(Rect2(Vector2.ZERO, _face.size), Color(0.04, 0.04, 0.12, 0.35 * pop))
	_face.draw_set_transform(middle, (1.0 - pop) * -0.5, Vector2.ONE * (0.75 + 0.25 * pop))
	var picture := _studio.get_texture()
	for i in _ids.size():
		var way := Vector2.from_angle(i * slice - PI / 2.0)
		var out := way * (5.0 + 14.0 * _warm[i])
		var piece := PackedVector2Array()
		for step in 11:
			var angle := (i - 0.5 + 0.016 + step / 10.0 * 0.968) * slice - PI / 2.0
			piece.append(out + Vector2.from_angle(angle) * (RADIUS + 2.2 * sin(step * 2.3 + i * 1.7)))
		for step in 6:
			var angle := (i + 0.5 - 0.03 - step / 5.0 * 0.94) * slice - PI / 2.0
			piece.append(out + Vector2.from_angle(angle) * (INNER + 1.2 * sin(step * 1.9 + i)))
		_face.draw_colored_polygon(Transform2D(0.0, Vector2(2, 6)) * piece, Color(0.03, 0.02, 0.08, 0.4))
		_face.draw_colored_polygon(piece, UiLook.PAPER.lerp(UiLook.SUN, _warm[i]) if not is_full else UiLook.PAPER.darkened(0.25))
		var edge := piece.duplicate()
		edge.append(piece[0])
		_face.draw_polyline(edge, Color("7d5f38").lerp(UiLook.INK, _warm[i]), 2.0 + _warm[i], true)
		var big := PICTURE * (1.0 + 0.14 * _warm[i])
		var at := out + way * 160.0
		_face.draw_texture_rect_region(picture, Rect2(at - big / 2.0, big), Rect2(Vector2(i * CELL.x * 2, 0), CELL * 2), Color.WHITE if not is_full else Color(1, 1, 1, 0.5))
	_face.draw_circle(Vector2(0, 5), INNER - 7.0, Color(0.03, 0.02, 0.08, 0.4), true, -1.0, true)
	_face.draw_circle(Vector2.ZERO, INNER - 7.0, UiLook.KRAFT_EDGE, true, -1.0, true)
	_face.draw_circle(Vector2.ZERO, INNER - 9.0, Color("fffaf0"), true, -1.0, true)
	var words: String = "Hands full! Put it down first." if is_full else (Emotes.ALL[_ids[_chosen]]["name"] if _chosen >= 0 else "Point the mouse, let go")
	var lines := UiLook.heading().get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_CENTER, 108.0, 15)
	_face.draw_multiline_string(UiLook.heading(), Vector2(-54.0, -lines.y / 2.0 + UiLook.heading().get_ascent(15)), words, HORIZONTAL_ALIGNMENT_CENTER, 108.0, 15, -1, UiLook.INK if _chosen >= 0 or is_full else UiLook.FADED)
	if _chosen >= 0:
		_face.draw_circle(_aim.normalized() * (INNER - 14.0), 4.5, UiLook.RUST, true, -1.0, true)
	_face.draw_set_transform(Vector2.ZERO)


## One row of your own burglar, each doing another move, for the pictures on the wheel.
func _build_studio() -> void:
	_studio = SubViewport.new()
	_studio.size = Vector2i(CELL.x * 2 * _ids.size(), CELL.y * 2)
	_studio.own_world_3d = true
	_studio.transparent_bg = true
	_studio.msaa_3d = Viewport.MSAA_4X
	add_child(_studio)
	var tall := 2.15
	var wide := tall * CELL.x / CELL.y
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = tall
	camera.position = Vector3((_ids.size() - 1) / 2.0 * wide, 0.92, 6)
	camera.environment = Environment.new()
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color(0.85, 0.85, 1)
	camera.environment.ambient_light_energy = 0.75
	_studio.add_child(camera)
	var light := DirectionalLight3D.new()
	light.rotation = Vector3(-0.6, -0.5, 0)
	light.light_color = Color(1, 0.95, 0.86)
	_studio.add_child(light)
	for i in _ids.size():
		var model := Avatar.new()
		model.position.x = i * wide
		model.rotation.y = 0.35 if _ids[i] != "dead" else 1.35
		_studio.add_child(model)
		_models.append(model)
