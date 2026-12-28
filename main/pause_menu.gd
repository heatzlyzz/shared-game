class_name PauseMenu
extends CanvasLayer
## Opens with Esc on the street and in a job. The game keeps running, because friends may be playing.

signal resumed

var is_open := false

var _player: Player
var _mouse_before := Input.MOUSE_MODE_CAPTURED
var _panel := PanelContainer.new()
var _mug := Control.new()
var _tip := UiLook.ink_label("", 16, UiLook.INK, false)


func _init(player: Player, can_leave_job := false) -> void:
	_player = player
	layer = 5
	add_to_group("covers_toasts")
	hide()
	var shade := ColorRect.new()
	shade.color = Color(UiLook.INK, 0.65)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# A clipboard with two sheets.
	var board := CutPaper.make(Color("a06a3a"), 20, 18)
	board.content_margin_top = 42
	board.content_margin_bottom = 26
	board.lip = 8.0
	board.corner = 14.0
	board.edge = Color("3f2410")
	board.edge_width = 2.6
	board.shadow = 12.0
	_panel.add_theme_stylebox_override("panel", board)
	center.add_child(_panel)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 14)
	_panel.add_child(columns)
	var clip := Control.new()
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.draw.connect(_draw_clip.bind(clip))
	_panel.add_child(clip)

	var box := _sheet(columns, "Taking a breather", 290)
	_mug.custom_minimum_size.y = 104
	_mug.draw.connect(_draw_mug.bind(_mug))
	box.add_child(_mug)
	if Net.is_online:
		var note := UiLook.ink_label("Your friends keep playing!", 16, UiLook.PLUM)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(note)
	_button(box, "Keep going", close, "Gold")
	if can_leave_job and Net.is_host():
		_button(box, "Give up this job (no pay)", Net.go_to_street)
	_button(box, "Main menu", func(): Net.quit_to_menu())
	var settings := _sheet(columns, "Settings", 270)
	settings.add_child(SettingsBox.new())
	settings.add_child(_reminder())
	var keys := _sheet(columns, "Keys", 0)
	keys.add_child(ControlsList.new(15))


func _process(_delta: float) -> void:
	if visible:
		_mug.queue_redraw()


func open() -> void:
	is_open = true
	_mouse_before = Input.mouse_mode
	_player.can_act = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	show()
	_tip.text = Curtain.TIPS.pick_random()
	UiLook.pop(_panel)


## Whoever opened it decides on "resumed" whether the player may move again.
func close() -> void:
	is_open = false
	hide()
	Career.save()
	Input.mouse_mode = _mouse_before
	resumed.emit()


func toggle() -> void:
	if is_open:
		close()
	else:
		open()


## A sticky note with something useful, scribbled in a hurry.
func _reminder() -> Control:
	var note := PanelContainer.new()
	var look := CutPaper.make(Color("ffe680"), 16, 8)
	look.content_margin_top = 14
	look.edge = Color("b08a2a")
	look.edge_width = 1.4
	look.corner = 3.0
	look.shadow = 5.0
	look.fold = 18.0
	look.pins = ["top"]
	note.add_theme_stylebox_override("panel", look)
	note.offset_transform_enabled = true
	note.offset_transform_rotation = -0.02
	note.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
	_tip.add_theme_font_override("font", UiLook.handwriting())
	_tip.add_theme_constant_override("line_spacing", -4)
	_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip.custom_minimum_size = Vector2(230, 78)
	note.add_child(_tip)
	return note


## A piece of paper on the clipboard with a title. Returns what to fill.
func _sheet(parent: Control, title: String, wide: float) -> VBoxContainer:
	var paper := PanelContainer.new()
	var look := CutPaper.make(UiLook.PAPER, 18, 16)
	look.shadow = 4.0
	look.corner = 4.0
	paper.add_theme_stylebox_override("panel", look)
	parent.add_child(paper)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = wide
	box.add_theme_constant_override("separation", 10)
	paper.add_child(box)
	box.add_child(UiLook.ink_label(title, 25, UiLook.RUST))
	return box


func _button(box: Control, text: String, action: Callable, style := "") -> void:
	var button := Button.new()
	button.theme_type_variation = style
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 50
	button.pressed.connect(action)
	box.add_child(button)


## The metal clip in the middle of the upper edge.
func _draw_clip(on: Control) -> void:
	var at := Vector2(on.size.x / 2.0, -26)
	var ink := Color("2c3046")
	for part: Array in [[Rect2(-92, 0, 184, 24), Color("8d95ad")], [Rect2(-40, -22, 80, 28), Color("a9b1c8")]]:
		var rect: Rect2 = part[0]
		rect.position += at
		var plate := CutPaper.make(part[1])
		plate.edge = ink
		plate.edge_width = 2.4
		plate.wobble = 0.0
		plate.grain = 0.0
		plate.corner = 9.0
		plate.shadow = 4.0
		on.draw_style_box(plate, rect)
		on.draw_line(rect.position + Vector2(12, 6), Vector2(rect.end.x - 12, rect.position.y + 6), Color(1, 1, 1, 0.5), 3.0, true)
	on.draw_circle(at + Vector2(0, -8), 8.0, ink, true, -1.0, true)
	on.draw_circle(at + Vector2(0, -8), 5.4, Color("a06a3a"), true, -1.0, true)
	for s: float in [-1.0, 1.0]:
		on.draw_circle(at + Vector2(s * 74, 13), 4.6, ink, true, -1.0, true)
		on.draw_circle(at + Vector2(s * 74, 12.4), 3.0, Color("d9deeb"), true, -1.0, true)


## A mug of coffee and a donut that somebody already tasted.
func _draw_mug(on: Control) -> void:
	var time := Time.get_ticks_msec() / 1000.0
	var ink := UiLook.INK
	var at := Vector2(on.size.x / 2.0 - 42, 62)
	on.draw_set_transform(at + Vector2(0, 37), 0.0, Vector2(1, 0.2))
	on.draw_circle(Vector2(8, 0), 48.0, Color(0.3, 0.2, 0.1, 0.18), true, -1.0, true)
	on.draw_circle(Vector2(92, -8), 36.0, Color(0.3, 0.2, 0.1, 0.18), true, -1.0, true)
	on.draw_set_transform(at)
	for i in 3:
		var steam := PackedVector2Array()
		for j in 9:
			steam.append(Vector2(-14 + i * 14 + 3.4 * sin(j * 0.9 + time * 2.4 + i * 2.0), -30 - j * 3.4))
		on.draw_polyline(steam, Color(UiLook.FADED, 0.34), 3.4, true)
	on.draw_arc(Vector2(30, 6), 14.0, -1.7, 1.7, 20, ink, 11.0, true)
	on.draw_arc(Vector2(30, 6), 14.0, -1.6, 1.6, 20, Color("d9503f"), 6.4, true)
	var cup := PackedVector2Array([Vector2(-29, -24), Vector2(29, -24), Vector2(27, 30), Vector2(20, 36), Vector2(-20, 36), Vector2(-27, 30)])
	on.draw_colored_polygon(cup, Color("e0604c"))
	on.draw_colored_polygon(PackedVector2Array([Vector2(-29, -24), Vector2(-17, -24), Vector2(-15, 36), Vector2(-20, 36), Vector2(-27, 30)]), Color("f28a72"))
	for y: float in [-4.0, 12.0]:
		on.draw_line(Vector2(-27, y), Vector2(27, y), UiLook.CREAM, 6.0)
	cup.append(cup[0])
	on.draw_polyline(cup, ink, 3.0, true)
	for layer: Array in [[31.0, 9.0, ink], [28.0, 6.4, Color("f7c9b8")], [25.0, 4.8, Color("5a3117")]]:
		var rim := PackedVector2Array()
		for i in 28:
			rim.append(Vector2(0, -24) + Vector2(cos(TAU * i / 28.0) * layer[0], sin(TAU * i / 28.0) * layer[1]))
		on.draw_colored_polygon(rim, layer[2])
	# the donut, with a bite out of it
	on.draw_set_transform(at + Vector2(92, 15), -0.12)
	on.draw_arc(Vector2.ZERO, 17.0, -0.35, TAU - 1.25, 34, ink, 24.0, true)
	on.draw_arc(Vector2.ZERO, 17.0, -0.28, TAU - 1.32, 34, Color("e2a45c"), 18.6, true)
	on.draw_arc(Vector2.ZERO, 17.0, -0.24, TAU - 1.36, 34, Color("ff9cc0"), 13.0, true)
	for i in 13:
		var spot := Vector2.from_angle(i * 0.38 - 0.1) * (14.0 + 6.0 * (i % 2))
		on.draw_line(spot, spot + Vector2.from_angle(i * 2.1) * 4.0, [UiLook.SUN, Color.WHITE, UiLook.SKY][i % 3], 2.4, true)
	on.draw_set_transform(Vector2.ZERO)
