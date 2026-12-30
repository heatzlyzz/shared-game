class_name NightPlan
extends Control
## The burglars' plan: a cardboard model of the house on the desk, before the photos. With [M] it can be looked at again,
## also during the work. It never shows more than what the crew knew beforehand, and where you are.

signal closed

const STAGE := Vector2(1152, 648)
## Friends get this much longer to look, because of the plan.
const MORE_SECONDS := 8.0

var job: Job
var is_open := false

var _desk := Desk.new()
var _picture := TextureRect.new()
var _marks := Control.new()
var _title := PanelContainer.new()
var _name := UiLook.ink_label("", 25, UiLook.RUST)
var _about := UiLook.ink_label("", 16)
var _keys := PanelContainer.new()
var _hint := KeyHints.new(15)
var _button := Button.new()
var _model: HouseModel
## Where the mouse was at first. The model starts straight from the front.
var _mouse_from := INF
var _is_dragging := false


func _init() -> void:
	hide()
	add_to_group("covers_toasts")
	mouse_filter = Control.MOUSE_FILTER_STOP
	for part: Control in [_desk, _picture, _marks, _title, _keys, _button]:
		add_child(part)
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	for part: Control in [_picture, _marks, _title, _keys]:
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for part: Control in [_picture, _marks]:
		part.size = STAGE
	_marks.draw.connect(_draw_marks)
	_title.add_theme_stylebox_override("panel", UiLook.sign_paper())
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", -2)
	lines.add_child(_name)
	lines.add_child(_about)
	_title.add_child(lines)
	_title.rotation_degrees = -0.8
	_hint.on_paper = true
	_hint.text = "[Scroll] zoom  [Drag] move  [Mouse] turn  [M] close"
	_keys.add_theme_stylebox_override("panel", UiLook.paper("note"))
	_keys.add_child(_hint)
	_button.theme_type_variation = "Gold"
	_button.focus_mode = Control.FOCUS_NONE
	_button.custom_minimum_size = Vector2(236, 56)
	_button.pressed.connect(close)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func open(the_job: Job) -> void:
	job = the_job
	if _model == null:
		_model = HouseModel.new(job)
		var sharp := clampf(get_window().size.y / STAGE.y, 1.0, 2.0)
		_model.size = Vector2i(STAGE * sharp)
		add_child(_model)
		_picture.texture = _model.get_texture()
		var house: Dictionary = Houses.ALL[job.house_id]
		_name.text = house["name"]
		_about.text = {"": "In through the front door", "locked": "Front door locked: in through a window", "tree_house": "All locked: up the tree, down the zipline"}[house.get("door", "")]
	if job.phase == Job.Phase.PHOTO:
		_model.restart()
	else:
		_model.finish()
	_model.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_mouse_from = INF
	_is_dragging = false
	_model.zoom_out()
	is_open = true
	show()


func close() -> void:
	if not is_open:
		return
	is_open = false
	hide()
	_model.render_target_update_mode = SubViewport.UPDATE_DISABLED
	closed.emit()


## The wheel zooms in on what is under the mouse, and holding a button pulls the model along.
func _gui_input(event: InputEvent) -> void:
	if not is_open:
		return
	var corner := (size - STAGE) / 2.0
	if event is InputEventMouseButton:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			if event.pressed:
				_model.zoom_by(1.25 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 0.8, (event.position - corner) / STAGE)
		elif event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
			_is_dragging = event.pressed
	elif event is InputEventMagnifyGesture:
		_model.zoom_by(event.factor, (event.position - corner) / STAGE)
	elif event is InputEventMouseMotion and _is_dragging and _model.is_zoomed():
		_model.drag((event.position - event.relative - corner) / STAGE, (event.position - corner) / STAGE)
		_mouse_from += event.relative.x # pulling does not turn it
	else:
		return
	accept_event()


func _process(delta: float) -> void:
	if not is_open:
		return
	var corner := (size - STAGE) / 2.0
	_picture.position = corner
	_marks.position = corner
	_title.reset_size()
	_title.position = corner + Vector2(22, 14)
	_keys.reset_size()
	_button.reset_size()
	_button.position = corner + STAGE - _button.size - Vector2(70, 14)
	_keys.position = corner + Vector2(22, STAGE.y - _keys.size.y - 18)
	var is_before := job.phase == Job.Phase.PHOTO
	_button.text = "See the photos" if is_before else "Put away"
	if is_before and Net.players.size() > 1:
		_button.text += " (%d)" % ceili(maxf(job.time_left, 0.0))
	var mouse := get_local_mouse_position().x
	if _mouse_from == INF:
		_mouse_from = mouse
	_model.run(delta, (mouse - _mouse_from) / maxf(size.x, 1.0) * 2.0 / _model.zoom)
	_marks.queue_redraw()


func _draw_marks() -> void:
	if _model == null or not _model.is_done():
		return
	var taken: Array[Rect2] = []
	var faces := ExtrasHud.PORTRAITS
	var house := Houses.ALL[job.house_id] as Dictionary
	var bed := _bed()
	if bed.is_finite():
		_face(bed, faces["%s_asleep" % house.get("who", "grandpa")], taken)
	var basket := job.house.get_node_or_null("DogBed") as Node3D
	if basket:
		_face(basket.global_position, faces[Dog.State.NAPPING], taken)
	if _model.tree_from.is_finite():
		var from := _model.spot_on(0, _model.tree_from) * STAGE
		var to := _model.spot_on(1, _model.tree_to) * STAGE
		_marks.draw_dashed_line(from, to, HouseModel.DOOR, 4.0, 12.0)
	_sign(_model.spot_on(_model.entry_story, _model.entry) * STAGE, taken)
	var is_inside := job.phase == Job.Phase.WORK and HousePlan.is_indoors(job.house_id, job.player.global_position)
	var me := _model.spot(job.player.global_position) * STAGE
	if is_inside:
		taken.append(Rect2(me - Vector2(16, 10), Vector2(32, 38)))
	var counts := {}
	if not job.is_blind():
		for i in job.items.size():
			var room := String(job.rooms[i % job.rooms.size()].name)
			counts[room] = counts.get(room, 0) + 1
	for room: String in _model.rooms:
		var place: Dictionary = _model.rooms[room]
		_tag(_model.spot_on(place["story"], place["at"] + Vector3(0, 0.4, 0)) * STAGE, room.capitalize(), counts.get(room, 0), taken)
	if is_inside:
		_pin(me)


func _bed() -> Vector3:
	var room := job.house.get_node_or_null("Rooms/Bedroom/Furniture")
	if room:
		for thing in room.get_children():
			if thing.name in ["Bed", "Hammock"]:
				return thing.global_position
	return Vector3.INF


func _face(where: Vector3, picture: Texture2D, taken: Array[Rect2]) -> void:
	var at := _model.spot(where) * STAGE
	_marks.draw_circle(at + Vector2(1, 3), 22.0, Color(0.1, 0.05, 0.0, 0.35), true, -1.0, true)
	_marks.draw_circle(at, 21.0, UiLook.INK, true, -1.0, true)
	_marks.draw_circle(at, 19.0, UiLook.CREAM, true, -1.0, true)
	_marks.draw_texture_rect(picture, Rect2(at - Vector2(17, 17), Vector2(34, 34)), false)
	for i in 3:
		var drift := sin(Time.get_ticks_msec() / 500.0 + i) * 1.5
		_marks.draw_string(UiLook.heading(), at + Vector2(16 + i * 8 + drift, -13 - i * 8), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 13 + i * 3, UiLook.INK)
	taken.append(Rect2(at - Vector2(23, 25), Vector2(60, 48)))


## The name of a room, with a red cross for each thing that belongs there.
func _tag(at: Vector2, text: String, things: int, taken: Array[Rect2]) -> void:
	var letters := roundi(lerpf(14.0, 20.0, clampf(_model.zoom - 1.0, 0.0, 1.0)))
	var big := letters / 14.0
	var words := UiLook.heading().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, letters).x
	var room := Vector2(words + (14.0 + (things * 15.0 + 3.0 if things > 0 else 0.0)) * big, 23.0 * big)
	var box := _free(Rect2(at - room / 2.0, room), taken)
	var paper := UiLook.paper("note")
	paper.shadow = 2.0
	paper.corner = 3.0
	_marks.draw_style_box(paper, box)
	_marks.draw_string(UiLook.heading(), box.position + Vector2(7, 16.5) * big, text, HORIZONTAL_ALIGNMENT_LEFT, -1, letters, UiLook.INK)
	for i in things:
		var middle := box.position + Vector2(words + (17.0 + i * 15.0) * big, 11.5 * big)
		for way: Vector2 in [Vector2(4.5, 4.5), Vector2(4.5, -4.5)]:
			_marks.draw_line(middle - way * big, middle + way * big, UiLook.BLOOD, 3.2 * big, true)


## Moves a tag up or down until it covers nothing that is there already.
func _free(box: Rect2, taken: Array[Rect2]) -> Rect2:
	for step: float in [0, -14, 14, -28, 28, -42, 42, -56, 56]:
		var tried := Rect2(box.position + Vector2(0, step), box.size)
		if not taken.any(func(other: Rect2) -> bool: return other.intersects(tried)):
			box = tried
			break
	taken.append(box)
	return box


## An arrow to the way in. It bounces a little.
func _sign(at: Vector2, taken: Array[Rect2]) -> void:
	var tip := at + Vector2(0, -6.0 - absf(sin(Time.get_ticks_msec() / 260.0)) * 6.0)
	for look: Array in [[4.0, UiLook.INK], [0.0, UiLook.SUN]]:
		var more: float = look[0]
		_marks.draw_colored_polygon(PackedVector2Array([tip + Vector2(0, more * 1.4), tip + Vector2(-13 - more, -16 - more * 0.4), tip + Vector2(-6 - more, -16 - more * 0.4), tip + Vector2(-6 - more, -32 - more),
			tip + Vector2(6 + more, -32 - more), tip + Vector2(6 + more, -16 - more * 0.4), tip + Vector2(13 + more, -16 - more * 0.4)]), look[1])
	taken.append(Rect2(at - Vector2(18, 48), Vector2(36, 48)))


func _pin(at: Vector2) -> void:
	_marks.draw_circle(at, 9.0, UiLook.INK, true, -1.0, true)
	_marks.draw_circle(at, 6.5, UiLook.MINT, true, -1.0, true)
	_marks.draw_string_outline(UiLook.heading(), at + Vector2(-40, 24), "You", HORIZONTAL_ALIGNMENT_CENTER, 80, 15, 6, UiLook.INK)
	_marks.draw_string(UiLook.heading(), at + Vector2(-40, 24), "You", HORIZONTAL_ALIGNMENT_CENTER, 80, 15, UiLook.MINT)
