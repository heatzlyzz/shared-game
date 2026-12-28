class_name TruckPc
extends CanvasLayer
## The computer in the truck: live cameras in every room, and another look at the photo for money.

const FEED_SIZE := Vector2i(960, 540)
const LOOK_SECONDS := 8.0
const FIRST_LOOK_COST := 15
const EXTRA_LOOK_COST := 10
## How often the little screen in the truck refreshes while nobody is using it.
const IDLE_REFRESH := 0.25

var is_open := false

var _job: Job
var _looks := 0
var _look_left := 0.0
var _index := 0
var _photo_index := 0
var _refresh_timer := 0.0
var _view := SubViewport.new()
var _camera := Camera3D.new()
var _feed := TextureRect.new()
var _photo := TextureRect.new()
var _name := Label.new()
var _status := Label.new()
var _buy := Button.new()
var _magnifier := Magnifier.new()


func setup(job: Job) -> void:
	_job = job
	layer = 3
	hide()
	_view.size = FEED_SIZE
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_view)
	_camera.fov = 74.0
	_view.add_child(_camera)
	_camera.current = true
	var glass := StandardMaterial3D.new()
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.albedo_texture = _view.get_texture()
	glass.albedo_color = Color(0.7, 1.4, 0.9)
	job.yard.screen.material_override = glass
	_build()
	_show_room(0)


func look_cost() -> int:
	return FIRST_LOOK_COST + EXTRA_LOOK_COST * _looks


func open() -> void:
	is_open = true
	_job.player.can_act = false
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_job.sounds.play("computer")
	show()


func close() -> void:
	if not is_open:
		return
	is_open = false
	_end_look()
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	hide()
	if _job.phase == Job.Phase.WORK:
		_job.player.can_act = true
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func buy_look() -> bool:
	if _look_left > 0.0 or Career.money < look_cost():
		return false
	Career.money -= look_cost()
	Career.save()
	_looks += 1
	_look_left = LOOK_SECONDS
	_photo_index = 0
	_photo.texture = _job.photos[0]
	_photo.show()
	_job.sounds.play("cash")
	_update_text()
	return true


## Next or previous camera, or photo while looking at those.
func flip(step: int) -> void:
	_job.sounds.play("camera_switch")
	if _look_left > 0.0:
		_photo_index = posmod(_photo_index + step, _job.photos.size())
		_photo.texture = _job.photos[_photo_index]
	else:
		_show_room(_index + step)
	_update_text()


func _process(delta: float) -> void:
	if not is_open:
		_refresh_timer -= delta
		if _refresh_timer <= 0.0 and _job.phase == Job.Phase.WORK and _job.is_near_computer(4.0):
			_refresh_timer = IDLE_REFRESH
			_view.render_target_update_mode = SubViewport.UPDATE_ONCE
		return
	if _look_left > 0.0:
		_look_left -= delta
		if _look_left <= 0.0:
			_end_look()
	_update_text()


func _unhandled_input(event: InputEvent) -> void:
	if not is_open:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("finish"):
		close()
	elif event.is_action_pressed("move_right"):
		flip(1)
	elif event.is_action_pressed("move_left"):
		flip(-1)
	else:
		return
	get_viewport().set_input_as_handled()


func _end_look() -> void:
	_look_left = 0.0
	_photo.hide()


func _show_room(index: int) -> void:
	var rooms := _job.house.get_node("Rooms").get_children()
	_index = posmod(index, rooms.size())
	var room: Node3D = rooms[_index]
	_camera.look_at_from_position(room.get_node("PhotoCamera").global_position, room.get_node("PhotoTarget").global_position)
	_name.text = Job.room_name(room).to_upper()


func _update_text() -> void:
	var looking := _look_left > 0.0
	if looking:
		_name.text = "PHOTO: %s   %d" % [Job.room_name(_job.rooms[_photo_index]).to_upper(), ceili(_look_left)]
	else:
		_name.text = "CAMERA %d: %s" % [_index + 1, Job.room_name(_job.house.get_node("Rooms").get_child(_index)).to_upper()]
	_status.text = "Sunrise in %d\nYou have $%d" % [ceili(_job.time_left), Career.money]
	_buy.text = "Look at the\nphotos again  $%d" % look_cost()
	_buy.disabled = looking or Career.money < look_cost()


func _build() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.01, 0.02, 0.04, 0.82)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	panel.add_child(row)

	var left := VBoxContainer.new()
	row.add_child(left)
	_name.add_theme_font_size_override("font_size", 22)
	_name.add_theme_color_override("font_color", Color(0.5, 1, 0.7))
	left.add_child(_name)
	var frame := Control.new()
	frame.custom_minimum_size = Vector2(800, 450)
	left.add_child(frame)
	for picture: TextureRect in [_feed, _photo]:
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.add_child(picture)
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_feed.texture = _view.get_texture()
	_feed.material = ShaderMaterial.new()
	_feed.material.shader = preload("res://gameplay/camera_screen.gdshader")
	_photo.hide()
	_magnifier.pictures.append(_photo)

	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 200
	right.add_theme_constant_override("separation", 12)
	row.add_child(right)
	var title := Label.new()
	title.text = "TRUCK PC"
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(1, 0.82, 0.36))
	right.add_child(title)
	right.add_child(_status)
	for button in [["Next  (D)", flip.bind(1)], ["Previous  (A)", flip.bind(-1)]]:
		_button(right, button[0], button[1])
	_buy.focus_mode = Control.FOCUS_NONE
	_buy.custom_minimum_size.y = 74
	_buy.pressed.connect(buy_look)
	right.add_child(_buy)
	_button(right, "Close  (E)", close)
	add_child(_magnifier)


func _button(parent: Control, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 46
	button.pressed.connect(action)
	parent.add_child(button)
