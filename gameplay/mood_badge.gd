class_name MoodBadge
extends Control
## A paper card with somebody's face in a round window, their mood in words, and below that either a meter or a line.
## The meter is a row of bars that get taller. The ring around the face fills up with it.

const ROOM := Vector2(212, 84)
const FACE := Vector2(41, 42)
const RADIUS := 39.0
const RING := 8.0
const BARS := 10

var face: Texture2D:
	set(value):
		if value != face:
			face = value
			_pop = 1.0
var tint := Color.WHITE
var color := UiLook.MINT
var mood := ""
## What the meter measures, or the whole second line when there is no meter.
var words := ""
## 0 to 1, or -1 for no meter. From the notch on it is dangerous.
var amount := -1.0
var notch := 1.0
## Dog treats left, -1 for somebody who does not eat them.
var bones := -1
var is_alarmed := false

var _pop := 0.0
var _shown := 0.0
var _time := 0.0


func _init() -> void:
	custom_minimum_size = ROOM
	size = ROOM
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_time += delta
	_pop = move_toward(_pop, 0.0, delta * 3.0)
	_shown = lerpf(_shown, maxf(0.0, amount), minf(1.0, delta * 9.0))
	queue_redraw()


func _draw() -> void:
	var beat := absf(sin(_time * 7.0)) if is_alarmed else 0.0
	draw_set_transform(Vector2(0, 0), 0.012 * sin(_time * 24.0) * (1.0 if is_alarmed else 0.0))
	var paper := UiLook.paper("note")
	paper.color = UiLook.PAPER.lerp(Color("ffb09c"), 0.45 + 0.4 * beat) if is_alarmed else UiLook.PAPER
	paper.edge = UiLook.BLOOD if is_alarmed else Color("8a6a3c")
	paper.edge_width = 2.6 if is_alarmed else 1.6
	draw_style_box(paper, Rect2(30, 12, ROOM.x - 30, 60))
	var room := ROOM.x - 92.0
	_text(mood, Vector2(86, 35), room, 17, UiLook.BLOOD if is_alarmed else UiLook.INK)
	if amount >= 0.0:
		_text(words, Vector2(86, 61), 42.0, 13, UiLook.INK)
		_meter(Vector2(130, 62))
	elif bones >= 0:
		_bone(Vector2(93, 56))
		_text("x%d" % bones, Vector2(108, 61), 26.0, 14, UiLook.INK)
		_text(words, Vector2(134, 61), room - 52.0, 13, UiLook.RUST)
	else:
		_text(words, Vector2(86, 61), room, 13, UiLook.INK)
	_window(1.0 + 0.2 * sin(_pop * PI) + 0.02 * beat)


func _window(grow: float) -> void:
	draw_set_transform(FACE, 0.12 * sin(_time * 22.0) * _pop, Vector2.ONE * grow)
	draw_circle(Vector2(0, 4), RADIUS, Color(0.04, 0.03, 0.1, 0.4), true, -1.0, true)
	draw_circle(Vector2.ZERO, RADIUS, UiLook.INK, true, -1.0, true)
	draw_arc(Vector2.ZERO, RADIUS - 2.5 - RING / 2.0, 0, TAU, 48, Color("fffaf0"), RING, true)
	var full := _shown if amount >= 0.0 else 1.0
	if full > 0.01:
		draw_arc(Vector2.ZERO, RADIUS - 2.5 - RING / 2.0, -PI / 2.0, -PI / 2.0 + TAU * minf(full, 1.0), 48, color, RING, true)
	if amount >= 0.0 and notch < 1.0:
		var way := Vector2.from_angle(-PI / 2.0 + TAU * notch)
		draw_line(way * (RADIUS - RING - 3.0), way * RADIUS, UiLook.INK, 3.4, true)
	var inside := RADIUS - RING - 2.5
	draw_circle(Vector2.ZERO, inside, UiLook.INK, true, -1.0, true)
	draw_circle(Vector2.ZERO, inside - 2.0, UiLook.NIGHT.lerp(color, 0.4), true, -1.0, true)
	if face:
		var wide := inside * 1.95
		draw_texture_rect(face, Rect2(-wide / 2.0, -wide / 2.0 + 1.0, wide, wide), false, tint)
	draw_set_transform(Vector2.ZERO)


## Bars that get taller, with "!" at the end.
func _meter(from: Vector2) -> void:
	for i in BARS:
		var bar := Rect2(from.x + i * 7.0, from.y - 5.0 - i * 1.3, 5.6, 5.0 + i * 1.3)
		var is_on := _shown * BARS > i + 0.25
		draw_rect(bar.grow(1.0), UiLook.INK if is_on else Color(UiLook.FADED, 0.55))
		var paint := UiLook.LEAF if i < notch * BARS * 0.6 else (UiLook.SUN if i < notch * BARS else UiLook.CORAL)
		draw_rect(bar, paint if is_on else Color("fffaf0"))
	_text("!", Vector2(from.x + BARS * 7.0 + 1.0, from.y), 8.0, 17, UiLook.BLOOD)


func _text(text: String, at: Vector2, room: float, font_size: int, paint: Color) -> void:
	while font_size > 13 and UiLook.heading().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > room:
		font_size -= 1
	draw_string(UiLook.heading(), at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, paint)


func _bone(at: Vector2) -> void:
	for layer: Array in [[UiLook.INK, 2.0], [Color("fffdf4"), 0.0]]:
		draw_line(at - Vector2(6, 0), at + Vector2(6, 0), layer[0], 5.0 + layer[1] * 2.0, true)
		for x: float in [-7.0, 7.0]:
			for y: float in [-2.8, 2.8]:
				draw_circle(at + Vector2(x, y), 3.4 + layer[1], layer[0], true, -1.0, true)
