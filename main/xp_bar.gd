class_name XpBar
extends Control
## The level in a star, and a bar that fills up to the next one. Call grow() to see it move.

signal level_reached

const SPEED := 90.0

## What it shows now, and where it is going.
var shown := 0.0
var goal := 0.0


func _init(xp: int, wide := 260.0) -> void:
	shown = xp
	goal = xp
	custom_minimum_size = Vector2(wide, 40)


func grow(more: int) -> void:
	goal += more


func _process(delta: float) -> void:
	if shown < goal:
		var before := Skills.level(int(shown))
		shown = minf(goal, shown + maxf(SPEED, goal - shown) * delta)
		if Skills.level(int(shown)) > before:
			level_reached.emit()
		queue_redraw()


func _draw() -> void:
	var level := Skills.level(int(shown))
	var progress := Skills.progress(int(shown))
	var part := (progress[0] + shown - floorf(shown)) / progress[1]
	var bar := Rect2(26, size.y / 2.0 - 10.0, size.x - 28.0, 20.0)
	_pill(bar.grow(3), UiLook.CREAM)
	_pill(bar, UiLook.INK)
	var full := bar.grow(-3)
	full.size.x = maxf(full.size.y, full.size.x * minf(part, 1.0))
	_pill(full, UiLook.MINT)
	draw_rect(Rect2(full.position + Vector2(8, 2), Vector2(maxf(0.0, full.size.x - 16.0), 3)), Color(1, 1, 1, 0.35))
	draw_string_outline(UiLook.heading(), Vector2(bar.position.x + 10, bar.end.y - 5), "%d / %d" % [progress[0], progress[1]], HORIZONTAL_ALIGNMENT_CENTER, bar.size.x - 10, 13, 5, UiLook.INK)
	draw_string(UiLook.heading(), Vector2(bar.position.x + 10, bar.end.y - 5), "%d / %d" % [progress[0], progress[1]], HORIZONTAL_ALIGNMENT_CENTER, bar.size.x - 10, 13, UiLook.CREAM)
	var at := Vector2(22, size.y / 2.0)
	StarRow.star(self, at, 25, UiLook.CREAM)
	StarRow.star(self, at, 21, UiLook.SUN)
	draw_string(UiLook.heading(), at + Vector2(-20, 6), str(level), HORIZONTAL_ALIGNMENT_CENTER, 40, 16, UiLook.INK)


func _pill(rect: Rect2, color: Color) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(int(rect.size.y / 2.0))
	draw_style_box(box, rect)
