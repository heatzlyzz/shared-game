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
	# A strip of paper, colored in with a marker.
	var strip := CutPaper.make(Color("fffdf6"))
	strip.edge = UiLook.INK
	strip.edge_width = 2.2
	strip.corner = 4.0
	strip.shadow = 3.0
	strip.grain = 0.0
	draw_style_box(strip, bar.grow(1))
	var full := Rect2(bar.position + Vector2(1, 1.5), Vector2((bar.size.x - 3.0) * minf(part, 1.0), bar.size.y - 3.0))
	draw_rect(full, UiLook.MINT)
	var x := full.position.x + 16.0
	while x < full.end.x - 7.0:
		draw_line(Vector2(x, full.end.y), Vector2(x + 7.0, full.position.y), Color("3fbb84"), 2.6, true)
		x += 11.0
	for i in 9:
		var tick := bar.position.x + bar.size.x * (i + 1) / 10.0
		draw_line(Vector2(tick, bar.end.y - 1.0), Vector2(tick, bar.end.y - (7.0 if i == 4 else 4.5)), Color(UiLook.INK, 0.4), 1.4, true)
	draw_string(UiLook.heading(), Vector2(bar.position.x + 10, bar.end.y - 5), "%d / %d" % [progress[0], progress[1]], HORIZONTAL_ALIGNMENT_CENTER, bar.size.x - 10, 14, UiLook.INK)
	var at := Vector2(22, size.y / 2.0)
	StarRow.star(self, at + Vector2(0, 3), 25, Color(0.05, 0.03, 0.1, 0.35))
	StarRow.star(self, at, 25, UiLook.INK)
	StarRow.star(self, at, 22, UiLook.SUN)
	draw_string(UiLook.heading(), at + Vector2(-20, 6), str(level), HORIZONTAL_ALIGNMENT_CENTER, 40, 16, UiLook.INK)

