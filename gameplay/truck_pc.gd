class_name TruckPc
extends CanvasLayer
## The computer in the truck: live cameras in every room, and another look at the photo for money.

const FEED_SIZE := Vector2i(960, 540)
const FIRST_LOOK_COST := 15
const EXTRA_LOOK_COST := 10
## How often the little screen in the truck refreshes while nobody is using it.
const IDLE_REFRESH := 0.25

var is_open := false

var _job: Job
var _looks := 0
## While the photos are up, or null.
var _look: LookTime
var _index := 0
var _photo_index := 0
var _refresh_timer := 0.0
var _view := SubViewport.new()
var _camera := Camera3D.new()
var _feed := TextureRect.new()
var _photo := TextureRect.new()
var _panel := Control.new()
var _name := UiLook.ink_label("", 16, UiLook.CREAM)
var _live := UiLook.label(16, UiLook.CORAL)
var _clock := UiLook.ink_label("", 16)
var _money := UiLook.ink_label("", 16)
var _tabs: Array[Button] = []
var _buy: Button
var _map := HouseMap.new()
## One for each floor.
var _map_tabs: Array[Button] = []
var _magnifier := Magnifier.new()
## Behind the photos, and the small photos to pick from.
var _paper := ColorRect.new()
var _strip := PhotoStrip.new()
var _seen := {}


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
	Pointer.borrow(self)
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
	Pointer.give_back(self)
	if _job.phase == Job.Phase.WORK:
		_job.player.can_act = true


func buy_look() -> bool:
	if _look or Career.money < look_cost():
		return false
	Career.money -= look_cost()
	Career.save()
	_looks += 1
	_look = LookTime.new(_job.photos.size(), Career.look_seconds())
	_seen.clear()
	_strip.set_rooms(_room_names(), _job.photos, _photo.get_parent().size.x - 20.0)
	_strip.position = Vector2((_photo.get_parent().size.x - _strip.size.x) / 2.0, _photo.get_parent().size.y - _strip.size.y - 4.0)
	_paper.show()
	_photo.show()
	pick_photo(0)
	_job.sounds.play("cash")
	_update_text()
	return true


## Next or previous camera, or photo while looking at those.
func flip(step: int) -> void:
	_job.sounds.play("camera_switch")
	if _look:
		pick_photo(_look.flip(_photo_index, step, _photo_index))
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
	if _look:
		var room := _look.tick(_photo_index, delta)
		if room < 0:
			_end_look()
		elif room != _photo_index:
			pick_photo(room)
	_update_text()


func _unhandled_input(event: InputEvent) -> void:
	if not is_open:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("finish"):
		close()
	elif Job.wants_next(event) != 0 and (_look or not event is InputEventMouseButton):
		flip(Job.wants_next(event))
	else:
		return
	get_viewport().set_input_as_handled()


## One of the photos, while they are up.
func pick_photo(index: int) -> void:
	if _look and _look.left[index] > 0.0:
		_photo_index = index
		_seen[index] = true
		_photo.texture = _job.photos[index]


func _room_names() -> Array[String]:
	var names: Array[String] = []
	names.assign(_job.rooms.map(_job.where_is))
	return names


func _end_look() -> void:
	_look = null
	_photo.hide()
	_paper.hide()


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
	var looking := _look != null
	if looking:
		_name.text = "Photo %d of %d: %s   %d seconds" % [_photo_index + 1, _job.photos.size(), Job.room_name(_job.rooms[_photo_index]), ceili(_look.left[_photo_index])]
		_strip.update(_photo_index, _seen, _look)
	else:
		_name.text = _map_name(_map.story) if _map.visible else "Camera %d: %s" % [_index + 1, Job.room_name(_job.house.get_node("Rooms").get_child(_index))]
	_live.visible = not looking and fmod(Time.get_ticks_msec() / 1000.0, 1.2) < 0.8
	for i in _tabs.size():
		_tabs[i].set_pressed_no_signal(i == _index and not looking and not _map.visible)
	for i in _map_tabs.size():
		_map_tabs[i].set_pressed_no_signal(_map.visible and _map.story == i and not looking)
	var left := maxi(0, ceili(_job.time_left))
	_clock.text = "Sunrise in %d:%02d" % [floori(left / 60.0), left % 60]
	_money.text = "You have $%d" % Career.money
	var missing := look_cost() - Career.money
	_buy.text = "See the photos\nagain  $%d" % look_cost() if missing <= 0 or looking else "Photos: $%d\nYou need $%d more" % [look_cost(), missing]
	_buy.disabled = looking or missing > 0


func _map_name(story: int) -> String:
	if HousePlan.stories(_job.house_id) == 1:
		return "House map"
	return ["Map downstairs", "Map upstairs"][story]


## An old computer that fills most of the screen: a window with the picture, a list of rooms, and a bar with the time below.
func _build() -> void:
	var shade := ColorRect.new()
	shade.color = Color(UiLook.INK, 0.82)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.size = Vector2(1128, 634)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	add_child(_panel)
	var case := PcCase.new()
	_panel.add_child(case)
	case.size = _panel.size
	var desktop := Panel.new()
	desktop.position = Vector2(PcCase.RIM, PcCase.RIM)
	desktop.size = _panel.size - Vector2(PcCase.RIM * 2.0, PcCase.RIM + PcCase.CHIN)
	var teal := StyleBoxFlat.new()
	teal.bg_color = Color("3f8f8c")
	teal.set_corner_radius_all(8)
	desktop.add_theme_stylebox_override("panel", teal)
	_panel.add_child(desktop)
	var room := desktop.size
	var count := _job.house.get_node("Rooms").get_child_count()
	# More than six rooms go into two columns, beside a smaller picture.
	var is_large := count > 6
	var view := Vector2(720, 405) if is_large else Vector2(800, 450)

	var window := _window(desktop, Rect2(10, 10, view.x + 12, view.y + 42), "")
	_name.position = Vector2(12, 6)
	window.add_child(_name)
	var frame := Control.new()
	frame.position = Vector2(6, 36)
	frame.size = view
	window.add_child(frame)
	_paper.color = Color("2a2440")
	for picture: Control in [_feed, _paper, _photo]:
		if picture is TextureRect:
			picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.add_child(picture)
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_feed.texture = _view.get_texture()
	_feed.material = ShaderMaterial.new()
	_feed.material.shader = preload("res://gameplay/camera_screen.gdshader")
	frame.add_child(_map)
	frame.move_child(_map, 1) # below the photos
	_map.job = _job
	_map.view_size = FEED_SIZE
	_map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map.hide()
	# A click or the wheel on the photo shows the next one.
	_photo.mouse_filter = Control.MOUSE_FILTER_STOP
	_photo.gui_input.connect(func(event):
		if Job.wants_next(event) != 0:
			flip(Job.wants_next(event)))
	_photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_photo.offset_top = 6
	_photo.offset_bottom = -82
	_paper.add_child(_strip)
	_strip.picked.connect(func(index):
		_job.sounds.play("camera_switch")
		pick_photo(index))
	_photo.hide()
	_paper.hide()
	_magnifier.pictures.append(_photo)
	_live.position = Vector2(view.x - 82, 8)
	_live.text = "● LIVE"
	frame.add_child(_live)

	var left := view.x + 32
	var wide := room.x - left - 10
	var stories := HousePlan.stories(_job.house_id) if Skills.has("map") else 0
	var rows := ceili(count / 2.0) if is_large else count
	var tall := 41.0
	var list := _window(desktop, Rect2(left, 10, wide, 44 + rows * tall + ceili(stories / (2.0 if is_large else 1.0)) * tall), "Cameras")
	var tabs := GridContainer.new()
	tabs.columns = 2 if is_large else 1
	tabs.position = Vector2(7, 38)
	tabs.size.x = wide - 14
	tabs.add_theme_constant_override("h_separation", 5)
	tabs.add_theme_constant_override("v_separation", 5)
	list.add_child(tabs)
	for i in count:
		var tab := _button(tabs, "%d %s" % [i + 1, Job.room_name(_job.house.get_node("Rooms").get_child(i)).capitalize()], pick_room.bind(i))
		_tabs.append(tab)
	for story in stories:
		_map_tabs.append(_button(tabs, _map_name(story), show_map.bind(story)))
	for tab in _tabs + _map_tabs:
		tab.toggle_mode = true
		tab.alignment = HORIZONTAL_ALIGNMENT_LEFT
		tab.custom_minimum_size = Vector2((wide - 14.0 - 5.0 * (tabs.columns - 1)) / tabs.columns, 36)
		if is_large:
			tab.add_theme_font_size_override("font_size", 14)
	_buy = _button(desktop, "", buy_look, UiLook.SUN)
	_buy.position = Vector2(left, room.y - 170)
	_buy.size = Vector2(wide, 64)
	var off := _button(desktop, "Close", close, Color("e58a78"))
	off.position = Vector2(left, room.y - 98)
	off.size = Vector2(wide, 46)

	var bar := Panel.new()
	bar.add_theme_stylebox_override("panel", PcBox.make(Color("d9d2c3")))
	bar.position = Vector2(0, room.y - 42)
	bar.size = Vector2(room.x, 42)
	desktop.add_child(bar)
	var line := HBoxContainer.new()
	bar.add_child(line)
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	line.offset_left = 14
	line.offset_right = -16
	line.add_theme_constant_override("separation", 26)
	var keys := KeyHints.new(15)
	keys.on_paper = true
	keys.text = "[A][D] next camera [E] close"
	line.add_child(keys)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(gap)
	for label: Label in [_clock, _money]:
		line.add_child(label)

	var glass := ColorRect.new()
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glass.material = ShaderMaterial.new()
	glass.material.shader = preload("res://gameplay/pc_glass.gdshader")
	glass.position = desktop.position
	glass.size = desktop.size
	_panel.add_child(glass)
	add_child(_magnifier)


## A window on the desktop, with a purple bar on top.
func _window(parent: Control, place: Rect2, title: String) -> Panel:
	var window := Panel.new()
	window.add_theme_stylebox_override("panel", PcBox.make(Color("d9d2c3")))
	window.position = place.position
	window.size = place.size
	parent.add_child(window)
	var bar := ColorRect.new()
	bar.color = Color("6a4a9c")
	bar.position = Vector2(6, 6)
	bar.size = Vector2(place.size.x - 12, 27)
	window.add_child(bar)
	var words := UiLook.ink_label(title, 16, UiLook.CREAM)
	words.position = Vector2(12, 6)
	window.add_child(words)
	for i in 3:
		var dot := Panel.new()
		dot.add_theme_stylebox_override("panel", PcBox.make([UiLook.SUN, UiLook.MINT, UiLook.CORAL][i]))
		dot.size = Vector2(17, 17)
		dot.position = Vector2(place.size.x - 70 + i * 20, 11)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		window.add_child(dot)
	return window


func _button(parent: Control, text: String, action: Callable, color := Color("d9d2c3")) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.clip_text = true
	button.add_theme_font_size_override("font_size", 16)
	for state: Array in [["normal", color, false], ["hover", color.lightened(0.35), false], ["pressed", UiLook.SUN, true], ["hover_pressed", UiLook.SUN, true], ["disabled", Color("b7b2a8"), true]]:
		button.add_theme_stylebox_override(state[0], PcBox.make(state[1], state[2], 9, 4))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(state, UiLook.INK)
	button.add_theme_color_override("font_disabled_color", Color("4b4850"))
	button.pressed.connect(action)
	parent.add_child(button)
	return button
