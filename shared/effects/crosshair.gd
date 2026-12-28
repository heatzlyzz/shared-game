extends Control
## A small dot that opens into a ring when there is something to pick up.

var is_open := false

var _open := 0.0


func _process(delta: float) -> void:
	var before := _open
	_open = lerpf(_open, 1.0 if is_open else 0.0, 1.0 - exp(-16.0 * delta))
	if absf(before - _open) > 0.0005:
		queue_redraw()


func _draw() -> void:
	var middle := size / 2.0
	draw_circle(middle, 3.4, Color(0, 0, 0, 0.35), true, -1.0, true)
	draw_circle(middle, 2.2, Color(1, 0.97, 0.9, 0.9), true, -1.0, true)
	if _open > 0.02:
		var radius := lerpf(4.0, 11.0, _open)
		draw_arc(middle, radius, 0.0, TAU, 40, Color(0, 0, 0, 0.3 * _open), 4.5, true)
		draw_arc(middle, radius, 0.0, TAU, 40, Color(1, 0.86, 0.5, 0.95 * _open), 2.2, true)
