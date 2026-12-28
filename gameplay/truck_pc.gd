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
var _panel := PanelContainer.new()
var _name := UiLook.label(20, UiLook.MINT)
var _live := UiLook.label(16, UiLook.CORAL)
var _clock := UiLook.label(19, UiLook.CREAM)
var _money := UiLook.label(19, UiLook.SUN)
var _tabs: Array[Button] = []
var _buy: Button
var _map := HouseMap.new()
## One for each floor.
var _map_tabs: Array[Button] = []
var _magnifier := Magnifier.new()


func setup(job: Job) -> void:
	_job = job
	layer = 3
	add_to_group("covers_toasts")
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
	glass.albedo_color = Color(0.7, 1.1, 0.85)
	job.yard.screen.material_override = glass
	_build()
	_show_room(0)


func look_cost() -> int:
	var full := FIRST_LOOK_COST + EXTRA_LOOK_COST * _looks
	return ceili(full / 2.0) if Skills.has("haggler") else full


func open() -> void:
	is_open = true
	_job.player.can_act = false
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_job.sounds.play("computer")
	show()
	UiLook.pop(_panel)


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


## Goes straight to one camera, also while the photos are up.
func pick_room(index: int) -> void:
	_end_look()
	_job.sounds.play("camera_switch")
	_show_room(index)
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
	_map.hide()
	_camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	_camera.near = 0.05
	_camera.look_at_from_position(room.get_node("PhotoCamera").global_position, room.get_node("PhotoTarget").global_position)


## Looks down into one floor of the house, just below the ceiling.
func show_map(story := 0) -> void:
	_end_look()
	_job.sounds.play("camera_switch")
	_map.aim(_camera, story)
	_map.show()
	_update_text()


func _update_text() -> void:
	var looking := _look_left > 0.0
	if looking:
		_name.text = "Photo: %s  %d" % [Job.room_name(_job.rooms[_photo_index]), ceili(_look_left)]
	else:
		_name.text = _map_name(_map.story) if _map.visible else "Camera %d: %s" % [_index + 1, Job.room_name(_job.house.get_node("Rooms").get_child(_index))]
	_live.visible = not looking and fmod(Time.get_ticks_msec() / 1000.0, 1.2) < 0.8
	for i in _tabs.size():
		_tabs[i].set_pressed_no_signal(i == _index and not looking and not _map.visible)
	for i in _map_tabs.size():
		_map_tabs[i].set_pressed_no_signal(_map.visible and _map.story == i and not looking)
	var left := maxi(0, ceili(_job.time_left))
	_clock.text = "Sunrise in %d:%02d" % [floori(left / 60.0), left % 60]
	_money.text = "  $%d" % Career.money
	var missing := look_cost() - Career.money
	_buy.text = "See the photos\nagain  $%d" % look_cost() if missing <= 0 or looking else "Photos: $%d\nYou need $%d more" % [look_cost(), missing]
	_buy.disabled = looking or missing > 0


func _map_name(story: int) -> String:
	if HousePlan.stories(_job.house_id) == 1:
		return "House map"
	return ["Map downstairs", "Map upstairs"][story]


func _build() -> void:
	var shade := ColorRect.new()
	shade.color = Color(UiLook.INK, 0.8)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 26, 4))
	center.add_child(_panel)
	var all := VBoxContainer.new()
	all.add_theme_constant_override("separation", 10)
	_panel.add_child(all)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	all.add_child(bar)
	var title := UiLook.label(24, UiLook.SUN)
	title.text = "Truck computer"
	bar.add_child(title)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(gap)
	for label: Label in [_clock, _money]:
		bar.add_child(label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	all.add_child(row)
	var frame := Control.new()
	var is_large := _job.house.get_node("Rooms").get_child_count() > 6
	frame.custom_minimum_size = Vector2(736, 414) if is_large else Vector2(800, 450)
	row.add_child(frame)
	for picture: TextureRect in [_feed, _photo]:
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.add_child(picture)
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_feed.texture = _view.get_texture()
	_feed.material = ShaderMaterial.new()
	_feed.material.shader = preload("res://gameplay/camera_screen.gdshader")
	frame.add_child(_map)
	frame.move_child(_map, 1)
	_map.job = _job
	_map.view_size = FEED_SIZE
	_map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map.hide()
	_photo.hide()
	_magnifier.pictures.append(_photo)
	_name.position = Vector2(18, 12)
	frame.add_child(_name)
	_live.position = Vector2(frame.custom_minimum_size.x - 94, 12)
	_live.text = "● LIVE"
	frame.add_child(_live)

	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 230
	right.add_theme_constant_override("separation", 8)
	row.add_child(right)
	var count := _job.house.get_node("Rooms").get_child_count()
	var tabs := GridContainer.new()
	tabs.add_theme_constant_override("h_separation", 8)
	tabs.add_theme_constant_override("v_separation", 8 if count <= 6 else 5)
	# More than six rooms go into two columns.
	tabs.columns = 1 if count <= 6 else 2
	right.add_child(tabs)
	for i in count:
		var tab := _button(tabs, "%d  %s" % [i + 1, Job.room_name(_job.house.get_node("Rooms").get_child(i)).capitalize()], pick_room.bind(i), "SmallTab")
		tab.toggle_mode = true
		tab.alignment = HORIZONTAL_ALIGNMENT_LEFT
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_tabs.append(tab)
	if Skills.has("map"):
		for story in HousePlan.stories(_job.house_id):
			var map_tab := _button(right, _map_name(story), show_map.bind(story), "SmallTab")
			map_tab.toggle_mode = true
			map_tab.alignment = HORIZONTAL_ALIGNMENT_LEFT
			_map_tabs.append(map_tab)
	var space := Control.new()
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(space)
	_buy = _button(right, "", buy_look, "Gold")
	_buy.custom_minimum_size.y = 66
	_button(right, "Close", close)
	var keys := KeyHints.new(15)
	keys.text = "[A][D] next camera [E] close"
	all.add_child(keys)
	add_child(_magnifier)


func _button(parent: Control, text: String, action: Callable, style := "") -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = style
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 42
	button.pressed.connect(action)
	parent.add_child(button)
	return button
