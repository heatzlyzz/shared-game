class_name EvidenceFrame
extends Control
## The white edge of the print, and what somebody drew on it with a red marker.

const SIDE := 20.0
const FOOT := 84.0
const MARKER := Color("e23a26")
const TURNS := 1.18

## "circle", "arrow" or "" for nothing yet.
var drawing := ""
var spot := Vector2.ZERO
var radius := 60.0
## Scribbled next to it, like "BONK!".
var word := ""
## 0 to 1 while the pen moves.
var drawn := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if drawing == "circle":
		_circle()
	elif drawing == "arrow":
		_arrow()
	if word != "" and drawing != "" and drawn > 0.75:
		_write()
	var inner := Rect2(SIDE, SIDE, size.x - SIDE * 2.0, size.y - SIDE - FOOT)
	for edge: Rect2 in [Rect2(0, 0, size.x, SIDE), Rect2(0, inner.end.y, size.x, FOOT), Rect2(0, 0, SIDE, size.y), Rect2(inner.end.x, 0, SIDE, size.y)]:
		draw_rect(edge, UiLook.PAPER)
	var random := RandomNumberGenerator.new()
	random.seed = 11
	for i in 90:
		var at := Vector2(random.randf() * size.x, size.y - random.randf() * FOOT)
		draw_line(at, at + Vector2(random.randf_range(-6, 6), random.randf_range(-2, 2)), Color(UiLook.FADED, 0.16), 1.0, true)
	# The print is a little thicker than the picture on it.
	draw_rect(inner.grow(1.5), Color(UiLook.INK, 0.75), false, 3.0)
	draw_rect(Rect2(Vector2.ONE, size - Vector2.ONE * 2.0), Color(UiLook.FADED, 0.5), false, 2.0)


## Once around and a bit further, not quite round, thicker where the hand slows down.
func _circle() -> void:
	var line := PackedVector2Array()
	var most := maxi(2, int(56 * drawn))
	for i in most:
		var part := i / 55.0
		var angle := -2.2 + part * TAU * TURNS
		var out := radius * (1.0 + 0.10 * part + 0.045 * sin(angle * 2.0 + 0.7) + 0.02 * sin(angle * 5.0))
		line.append(spot + Vector2(cos(angle) * out * 1.12, sin(angle) * out))
	_stroke(line)


func _write() -> void:
	var tall := int(clampf(size.y / 11.0, 34.0, 100.0))
	# On the side where there is room, and not over the arrow.
	var wide := UiLook.handwriting().get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, tall).x
	var need := radius * 1.35 + 34.0 + wide
	var side := 1.0 if drawing != "arrow" else -1.0
	if side > 0.0 and spot.x + need > size.x - SIDE:
		side = -1.0
	elif side < 0.0 and spot.x - need < SIDE:
		side = 1.0
	var at := spot + Vector2(side * (radius * 1.35 + 14.0) - (wide if side < 0.0 else 0.0), -radius * 0.55)
	at.y = clampf(at.y, SIDE + tall * 1.8, size.y - FOOT - tall)
	draw_set_transform(at, -0.14 * side)
	draw_string_outline(UiLook.handwriting(), Vector2.ZERO, word, HORIZONTAL_ALIGNMENT_LEFT, -1, tall, 9, Color(MARKER.darkened(0.45), 0.55))
	draw_string(UiLook.handwriting(), Vector2.ZERO, word, HORIZONTAL_ALIGNMENT_LEFT, -1, tall, MARKER)
	draw_set_transform(Vector2.ZERO)


func _arrow() -> void:
	var way := Vector2(0.72, -0.7) if spot.y > size.y * 0.42 else Vector2(0.72, 0.7)
	if spot.x > size.x * 0.62:
		way.x *= -1.0
	var tip := spot + way * radius * 0.6
	var tail := tip + way * clampf(size.y * 0.26, 90.0, 240.0)
	var line := PackedVector2Array()
	for i in maxi(2, int(18 * clampf(drawn / 0.6, 0.0, 1.0))):
		var part := i / 17.0
		line.append(tail.lerp(tip, part) + way.orthogonal() * sin(part * PI) * 16.0)
	_stroke(line)
	if drawn > 0.62:
		var part := clampf((drawn - 0.62) / 0.38, 0.0, 1.0)
		for side: float in [-1.0, 1.0]:
			_stroke(PackedVector2Array([tip, tip + (way.rotated(0.62 * side) * 46.0) * part]))


func _stroke(line: PackedVector2Array) -> void:
	if line.size() < 2:
		return
	var wide := clampf(size.y / 90.0, 5.0, 13.0)
	draw_polyline(line, Color(MARKER.darkened(0.45), 0.55), wide * 1.5, true)
	draw_polyline(line, MARKER, wide, true)
	for end: Vector2 in [line[0], line[-1]]:
		draw_circle(end, wide * 0.5, MARKER, true, -1.0, true)
