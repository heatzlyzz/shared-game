class_name MoneyTag
extends Control
## How much money there is, on a price tag. It counts to the new amount, and shows for a moment what came in or went out.

const SECONDS := 0.7
const CHANGE_SECONDS := 1.8

var amount := 0

var _shown := 0.0
var _step := 0.0
var _change := 0
var _change_left := 0.0
var _is_new := true


func _init(wide := 128.0) -> void:
	custom_minimum_size = Vector2(wide, 46)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_money(money: int) -> void:
	if _is_new:
		_is_new = false
		_shown = money
	elif money != amount:
		_change = money - amount
		_change_left = CHANGE_SECONDS
		_step = absf(money - _shown) / SECONDS
	amount = money
	queue_redraw()


func _process(delta: float) -> void:
	if _change_left > 0.0 or _shown != amount:
		_change_left -= delta
		_shown = move_toward(_shown, amount, maxf(_step, 1.0) * delta)
		queue_redraw()


func _draw() -> void:
	var is_moving := _shown != amount
	var grow := 1.0 + (0.06 * absf(sin(_shown * 0.8)) if is_moving else 0.0)
	draw_set_transform(Vector2(size.x, size.y / 2.0), -0.035, Vector2.ONE * grow)
	var wide := size.x
	var tag := PackedVector2Array([Vector2(-wide, 0), Vector2(-wide + 17, -19), Vector2(-3, -18), Vector2(0, -15), Vector2(-1, 16), Vector2(-4, 19), Vector2(-wide + 17, 18)])
	draw_colored_polygon(Transform2D(0.0, Vector2(1, 5)) * tag, Color(0.04, 0.03, 0.1, 0.4))
	draw_colored_polygon(tag, UiLook.SUN)
	draw_polyline(PackedVector2Array([Vector2(-wide + 20, -14), Vector2(-6, -13)]), Color(1, 1, 1, 0.5), 2.4, true)
	draw_dashed_line(Vector2(-wide + 22, 13), Vector2(-7, 14), Color("a8690f"), 1.4, 5.0)
	tag.append(tag[0])
	draw_polyline(tag, UiLook.INK, 2.6, true)
	var hole := Vector2(-wide + 16, 0)
	var string := PackedVector2Array()
	for i in 9:
		string.append(hole + Vector2(-i * 3.6, -sin(i * 0.55) * 7.0 - i * 1.6))
	draw_circle(hole, 6.0, Color("7a4a10"), true, -1.0, true)
	draw_circle(hole, 3.2, UiLook.INK, true, -1.0, true)
	draw_polyline(string, UiLook.INK, 4.2, true)
	draw_polyline(string, UiLook.CREAM, 1.9, true)
	draw_string(UiLook.heading(), Vector2(-wide + 26, 9), "$%d" % roundi(_shown), HORIZONTAL_ALIGNMENT_CENTER, wide - 34, 25 if amount < 10000 else 21, UiLook.INK)
	draw_set_transform(Vector2.ZERO)
	if _change_left > 0.0:
		var rise := 1.0 - _change_left / CHANGE_SECONDS
		var paint := UiLook.LEAF if _change > 0 else UiLook.BLOOD
		var text := ("+$%d" if _change > 0 else "-$%d") % absi(_change)
		var at := Vector2(-96.0, 32.0 - 8.0 * rise)
		draw_string_outline(UiLook.heading(), at, text, HORIZONTAL_ALIGNMENT_RIGHT, 82.0, 20, 9, Color(UiLook.CREAM, minf(1.0, _change_left * 3.0)))
		draw_string(UiLook.heading(), at, text, HORIZONTAL_ALIGNMENT_RIGHT, 82.0, 20, Color(paint, minf(1.0, _change_left * 3.0)))
