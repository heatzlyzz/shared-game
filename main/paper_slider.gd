class_name PaperSlider
extends HSlider
## A slider drawn on paper: a line in ink, colored in with a marker, and a cardboard knob.

const KNOB := Vector2(22, 26)

var _words := ""


func _init(least: float, most: float, now: float) -> void:
	min_value = least
	max_value = most
	step = 0.05
	value = now
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size.y = KNOB.y + 4.0
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for style in ["slider", "grabber_area", "grabber_area_highlight"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	# The real knob cannot be seen, but it decides how the mouse moves it.
	var clear := ImageTexture.create_from_image(Image.create_empty(int(KNOB.x), int(KNOB.y), false, Image.FORMAT_RGBA8))
	for icon in ["grabber", "grabber_highlight", "grabber_disabled"]:
		add_theme_icon_override(icon, clear)
	value_changed.connect(func(_now): queue_redraw())
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)


func _draw() -> void:
	var middle := size.y / 2.0
	var from := KNOB.x / 2.0
	var until := size.x - KNOB.x / 2.0
	var at := lerpf(from, until, ratio)
	var trough := PackedVector2Array([Vector2(from - 5, middle - 5), Vector2(until + 4, middle - 6), Vector2(until + 6, middle + 5), Vector2(from - 6, middle + 6)])
	draw_colored_polygon(trough, Color("fffdf6"))
	if at > from + 1.0:
		draw_colored_polygon(PackedVector2Array([trough[0], Vector2(at, middle - 5.5), Vector2(at, middle + 5.5), trough[3]]), UiLook.SUN)
		var x := from
		while x < at - 4.0: # strokes of the marker
			draw_line(Vector2(x, middle + 4.5), Vector2(x + 6.0, middle - 4.5), Color("e79a1c", 0.65), 2.4, true)
			x += 9.0
	trough.append(trough[0])
	draw_polyline(trough, UiLook.INK, 2.0, true)
	for i in 9:
		draw_line(Vector2(lerpf(from, until, (i + 1) / 10.0), middle + 7.5), Vector2(lerpf(from, until, (i + 1) / 10.0), middle + (11.5 if i == 4 else 9.5)), Color(UiLook.INK, 0.45), 1.4, true)
	var is_hot := Rect2(Vector2.ZERO, size).has_point(get_local_mouse_position())
	var knob := CutPaper.make(UiLook.KRAFT.lightened(0.25) if is_hot else UiLook.KRAFT)
	knob.lip = 4.0
	knob.corner = 5.0
	knob.wobble = 0.8
	knob.shadow = 2.0
	knob.edge = UiLook.INK
	knob.edge_width = 2.0
	draw_style_box(knob, Rect2(Vector2(at, middle) - KNOB / 2.0, KNOB))
	for i in 3:
		draw_line(Vector2(at - 4 + i * 4, middle - 6), Vector2(at - 4 + i * 4, middle + 3), Color(UiLook.KRAFT_EDGE, 0.8), 1.6, true)
