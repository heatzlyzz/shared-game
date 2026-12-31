class_name TruckPc
extends CanvasLayer
## The computer in the truck: live cameras in every room, prank calls, and another look at the photo for money.

const FEED_SIZE := Vector2i(960, 540)
const FIRST_LOOK_COST := 15
const EXTRA_LOOK_COST := 10
## How often the little screen in the truck refreshes while nobody is using it.
const IDLE_REFRESH := 0.25
const STAGE := Vector2(1152, 648)
const VIEW := Vector2(816, 459)
## The column beside the screen, and how much room the names of the cameras have.
const SIDE := 902.0
const WIDE := 232.0
const LIST_ROOM := 370.0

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
var _title := PanelContainer.new()
var _name := UiLook.ink_label("", 18)
var _live := UiLook.label(18, UiLook.CORAL)
var _clock := UiLook.ink_label("", 22)
var _money := MoneyTag.new(150.0)
var _tabs: Array[Button] = []
var _buy: Button
var _call: Button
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
	if _look or _job.is_blind() or Career.money < look_cost():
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
		_strip.update(_photo_index, _seen, _look)
	else:
		_name.text = _map_name(_map.story) if _map.visible else "Camera %d: %s" % [_index + 1, Job.room_name(_job.house.get_node("Rooms").get_child(_index))]
	_title.visible = not looking
	_title.reset_size()
	_live.visible = not looking and fmod(Time.get_ticks_msec() / 1000.0, 1.2) < 0.8
	for i in _tabs.size():
		_tabs[i].set_pressed_no_signal(i == _index and not looking and not _map.visible)
	for i in _map_tabs.size():
		_map_tabs[i].set_pressed_no_signal(_map.visible and _map.story == i and not looking)
	var left := maxi(0, ceili(_job.time_left))
	_clock.text = "Sunrise in %d:%02d" % [floori(left / 60.0), left % 60]
	_money.set_money(Career.money)
	var missing := look_cost() - Career.money
	_buy.text = "See the photos\nagain  $%d" % look_cost() if missing <= 0 or looking else "Photos: $%d\nYou need $%d more" % [look_cost(), missing]
	_buy.disabled = looking or missing > 0
	var trouble := _job.prank.trouble()
	_call.text = trouble if trouble != "" else ("Pick a camera to call" if looking or _map.visible else "Prank call this room (%d)" % _job.prank.left)
	_call.disabled = trouble != "" or looking or _map.visible
	if _job.is_blind():
		_buy.text = "The eyewitness\nhas the photos"
		_buy.disabled = true


## Rings the phone in the room on the screen.
func call_room() -> void:
	if not _call.disabled:
		_job.prank.dial(_index)


func _map_name(story: int) -> String:
	if HousePlan.stories(_job.house_id) == 1:
		return "House map"
	return ["Map downstairs", "Map upstairs"][story]


## The computer stands on the wooden table: a large picture on the left, and beside it a notepad with the rooms, the money
## and what more photos cost. Below the screen it says how long the night still is.
func _build() -> void:
	var table := Desk.new()
	table.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(table)
	_panel.size = STAGE
	add_child(_panel)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var case := PcCase.new()
	_panel.add_child(case)
	case.position = Vector2(14, 12)
	case.size = VIEW + Vector2(PcCase.RIM * 2.0, PcCase.RIM + PcCase.CHIN)
	_build_screen(case)
	_build_list()

	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 14)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(line)
	line.position = Vector2(18, 562)
	line.size = Vector2(case.size.x - 8.0, 58)
	var keys := KeyHints.new(16)
	keys.on_paper = true
	keys.text = "[A][D] next camera [E] close"
	_on_note(line, keys)
	_call = _button("", "Gold", Rect2(330, 566, 262, 50), call_room)
	_call.add_theme_font_size_override("font_size", 16)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(gap)
	_on_note(line, _clock)
	add_child(_magnifier)


func _on_note(row: Control, what: Control) -> void:
	var note := PanelContainer.new()
	note.add_theme_stylebox_override("panel", UiLook.paper("note"))
	note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.add_child(what)
	row.add_child(note)


## The picture behind the glass, with the name of the room on a strip of paper.
func _build_screen(case: PcCase) -> void:
	var frame := Control.new()
	frame.position = Vector2(PcCase.RIM, PcCase.RIM)
	frame.size = VIEW
	frame.clip_contents = true
	case.add_child(frame)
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
	var glass := ColorRect.new()
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glass.material = ShaderMaterial.new()
	glass.material.shader = preload("res://gameplay/pc_glass.gdshader")
	frame.add_child(glass)
	glass.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title.add_theme_stylebox_override("panel", UiLook.paper("note"))
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.position = Vector2(12, 10)
	_title.add_child(_name)
	frame.add_child(_title)
	_live.position = Vector2(VIEW.x - 88, 14)
	_live.text = "● LIVE"
	frame.add_child(_live)


func _build_list() -> void:
	var pad := PanelContainer.new()
	var paper := UiLook.paper("pad")
	paper.lines = 0.0
	paper.shadow = 8.0
	paper.behind = [Color("efe0c0")]
	pad.add_theme_stylebox_override("panel", paper)
	pad.position = Vector2(SIDE, 22)
	pad.custom_minimum_size.x = WIDE
	_panel.add_child(pad)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 2)
	pad.add_child(list)
	list.add_child(UiLook.ink_label("Cameras", 18, UiLook.RUST))
	var count := _job.house.get_node("Rooms").get_child_count()
	var stories := HousePlan.stories(_job.house_id) if Skills.has("map") else 0
	var tall := clampf(floorf(LIST_ROOM / (count + stories)) - 2.0, 27.0, 38.0)
	for i in count:
		_tabs.append(_tab(list, "%d  %s" % [i + 1, Job.room_name(_job.house.get_node("Rooms").get_child(i)).capitalize()], tall, pick_room.bind(i)))
	for story in stories:
		_map_tabs.append(_tab(list, _map_name(story), tall, show_map.bind(story)))
	_money.position = Vector2(SIDE + WIDE - _money.size.x - 14.0, 450)
	_panel.add_child(_money)
	_buy = _button("", "Gold", Rect2(SIDE, 506, WIDE, 66), buy_look)
	_buy.add_theme_font_size_override("font_size", 17)
	_button("Close", "SmallTab", Rect2(SIDE + 14, 584, WIDE - 82, 40), close)


## A line on the notepad. The room on the screen is marked in yellow.
func _tab(list: Control, text: String, tall: float, action: Callable) -> Button:
	var tab := Button.new()
	tab.text = text
	tab.focus_mode = Control.FOCUS_NONE
	tab.toggle_mode = true
	tab.alignment = HORIZONTAL_ALIGNMENT_LEFT
	tab.clip_text = true
	tab.custom_minimum_size = Vector2(0, tall)
	tab.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tab.add_theme_font_size_override("font_size", 16 if tall > 30.0 else 15)
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var marker := CutPaper.make(Color(UiLook.SUN, {"normal": 0.0, "hover": 0.35}.get(state, 0.95)), 9, 1)
		marker.edge_width = 0.0
		marker.shadow = 0.0
		marker.grain = 0.0
		marker.corner = 4.0
		tab.add_theme_stylebox_override(state, marker)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		tab.add_theme_color_override(state, UiLook.INK)
	tab.pressed.connect(action)
	list.add_child(tab)
	return tab


func _button(text: String, style: String, place: Rect2, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = style
	button.position = place.position
	button.size = place.size
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	UiLook.make_lively(button)
	_panel.add_child(button)
	return button
