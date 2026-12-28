class_name TrophyIcon
extends Control
## A cup with a star on it. Gray until it is won.

var is_won := false
## Won, but its money is still waiting. Drawn dark, for on a golden button.
var is_fresh := false:
	set(value):
		is_fresh = value
		queue_redraw()


func _init(won: bool, wide := 46.0, fresh := false) -> void:
	is_won = won
	is_fresh = fresh
	custom_minimum_size = Vector2(wide, wide)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var unit := size.y / 46.0
	var gold := UiLook.SUN if is_won else Color("4a5690")
	var dark := Color("c98a1c") if is_won else Color("36417a")
	if is_fresh:
		gold = UiLook.NIGHT
		dark = UiLook.INK
	var at := func(x: float, y: float) -> Vector2: return Vector2(size.x / 2.0 + x * unit, y * unit)
	for side: float in [-1.0, 1.0]:
		draw_arc(at.call(side * 13.0, 13.0), 6.5 * unit, 0, TAU, 24, dark, 3.4 * unit, true)
	draw_colored_polygon(PackedVector2Array([at.call(-14, 4), at.call(14, 4), at.call(12, 19), at.call(5, 27), at.call(-5, 27), at.call(-12, 19)]), gold)
	draw_rect(Rect2(at.call(-15.5, 2.5), Vector2(31, 4.5) * unit), dark)
	draw_rect(Rect2(at.call(-2.5, 26), Vector2(5, 8) * unit), dark)
	draw_rect(Rect2(at.call(-9, 33), Vector2(18, 4) * unit), gold)
	draw_rect(Rect2(at.call(-12, 37), Vector2(24, 6) * unit), dark)
	StarRow.star(self, at.call(0, 15), 7.5 * unit, UiLook.CREAM if is_won else Color("5c69a8"))
