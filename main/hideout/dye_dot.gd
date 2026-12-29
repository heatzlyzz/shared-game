class_name DyeDot
extends Button
## A round dab of color. The chosen one gets a ring and a tick. "own" is a dab in two halves: the color it already has.

const WIDE := 32.0

var color := Color.WHITE
var is_own := false
var is_chosen := false:
	set(value):
		if value and not is_chosen:
			_pop = 0.0
		is_chosen = value
		queue_redraw()

var _pop := 1.0


func _init(paint: Color, own := false) -> void:
	color = paint
	is_own = own
	custom_minimum_size = Vector2(WIDE, WIDE)
	theme_type_variation = "Ghost"
	for look in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		add_theme_stylebox_override(look, StyleBoxEmpty.new())
	for event: Signal in [mouse_entered, mouse_exited, focus_entered, focus_exited]:
		event.connect(queue_redraw)


func _process(delta: float) -> void:
	if _pop < 1.0:
		_pop = minf(1.0, _pop + delta * 4.0)
		queue_redraw()


func _draw() -> void:
	draw_set_transform(size / 2.0, 0.0, Vector2.ONE * WIDE / 38.0)
	var middle := Vector2.ZERO
	var wide := 14.0 + 1.6 * float(is_hovered() or has_focus()) + 3.0 * sin(_pop * PI)
	if is_chosen:
		draw_circle(middle, 18.6, UiLook.INK, true, -1.0, true)
		draw_circle(middle, 16.0, Color("fffaf0"), true, -1.0, true)
		wide = minf(wide, 13.6)
	elif has_focus():
		draw_circle(middle, 18.4, UiLook.INK, false, 2.0, true)
	draw_circle(middle + Vector2(0, 1.6), wide, Color(0.1, 0.06, 0.1, 0.3), true, -1.0, true)
	draw_circle(middle, wide, color, true, -1.0, true)
	if is_own:
		var half := PackedVector2Array()
		for i in 21:
			half.append(middle + Vector2.from_angle(PI * 0.25 + PI * i / 20.0) * wide)
		draw_colored_polygon(half, color.lightened(0.28) if color.get_luminance() < 0.7 else color.darkened(0.18))
	draw_arc(middle, wide * 0.68, PI * 1.08, PI * 1.45, 10, Color(1, 1, 1, 0.5), 2.4, true)
	draw_circle(middle, wide, color.darkened(0.5), false, 1.4, true)
	if is_chosen:
		draw_polyline(PackedVector2Array([middle + Vector2(-5.5, 0.5), middle + Vector2(-1.5, 5), middle + Vector2(6, -5)]), Color.WHITE if color.get_luminance() < 0.62 else UiLook.INK, 3.4, true)
