class_name MoodBadge
extends Control
## Somebody's face in a round window. The ring around it fills up with the noise. When something is going on, a strip of
## paper rolls out beside it, with their mood in words and below that either a meter or a line.

const ROOM := Vector2(238, 84)
const FACE := Vector2(41, 42)
const RADIUS := 39.0
const RING := 8.0
const BARS := 10
const PAPER := 208.0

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
## The strip of paper is out.
var is_open := true
## The paper comes out on the left instead of on the right.
var is_flipped := false

var _pop := 0.0
var _shown := 0.0
var _time := 0.0
var _out := 0.0


func _init() -> void:
	custom_minimum_size = ROOM
	size = ROOM
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_time += delta
	_pop = move_toward(_pop, 0.0, delta * 3.0)
	_shown = lerpf(_shown, maxf(0.0, amount), minf(1.0, delta * 9.0))
	_out = move_toward(_out, 1.0 if is_open or is_alarmed else 0.0, delta * 4.5)
	queue_redraw()


func _draw() -> void:
	var beat := absf(sin(_time * 7.0)) if is_alarmed else 0.0
	var far := 1.0 - pow(1.0 - _out, 3.0)
	if far > 0.12:
		_draw_paper(far, beat)
	_window(1.0 + 0.2 * sin(_pop * PI) + 0.02 * beat)
	if bones >= 0:
		_draw_bones()


func _middle() -> Vector2:
	return Vector2(ROOM.x - FACE.x, FACE.y) if is_flipped else FACE


func _draw_paper(far: float, beat: float) -> void:
	draw_set_transform(Vector2.ZERO, 0.012 * sin(_time * 24.0) * (1.0 if is_alarmed else 0.0))
	var paper := UiLook.paper("note")
	paper.color = UiLook.PAPER.lerp(Color("ffb09c"), 0.45 + 0.4 * beat) if is_alarmed else UiLook.PAPER
	paper.edge = UiLook.BLOOD if is_alarmed else Color("8a6a3c")
	paper.edge_width = 2.6 if is_alarmed else 1.6
	paper.shadow = 4.0
	var long := PAPER * far
	draw_style_box(paper, Rect2(ROOM.x - 30.0 - long if is_flipped else 30.0, 14, long, 56))
	var alpha := clampf(far * 4.0 - 3.0, 0.0, 1.0)
	if alpha <= 0.0:
		return
	var x := 12.0 if is_flipped else 86.0
	var room := ROOM.x - 98.0
	_text(mood, Vector2(x, 37), room, 18, Color(UiLook.BLOOD if is_alarmed else UiLook.INK, alpha))
	if amount >= 0.0:
		_text(words, Vector2(x, 60), 42.0, 13, Color(UiLook.INK, alpha))
		_meter(Vector2(x + 44, 61), alpha)
	else:
		_text(words, Vector2(x, 60), room, 14, Color(UiLook.RUST if bones >= 0 else UiLook.INK, alpha))


## Always there, on the rim of the window: how many treats are left.
func _draw_bones() -> void:
	var at := _middle() + Vector2(0, 38)
	for layer: Array in [[UiLook.INK, 0.0], [UiLook.PAPER, 2.0]]:
		var pill := StyleBoxFlat.new()
		pill.bg_color = layer[0]
		pill.set_corner_radius_all(11)
		draw_style_box(pill, Rect2(at - Vector2(27, 11), Vector2(54, 22)).grow(-layer[1]))
	_bone(at + Vector2(-11, 0))
	_text("x%d" % bones, at + Vector2(3, 5), 22.0, 14, UiLook.INK)


func _window(grow: float) -> void:
	draw_set_transform(_middle(), 0.12 * sin(_time * 22.0) * _pop, Vector2.ONE * grow)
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
func _meter(from: Vector2, alpha: float) -> void:
	for i in BARS:
		var bar := Rect2(from.x + i * 7.0, from.y - 5.0 - i * 1.3, 5.6, 5.0 + i * 1.3)
		var is_on := _shown * BARS > i + 0.25
		draw_rect(bar.grow(1.0), Color(UiLook.INK, alpha) if is_on else Color(UiLook.FADED, 0.55 * alpha))
		var paint := UiLook.LEAF if i < notch * BARS * 0.6 else (UiLook.SUN if i < notch * BARS else UiLook.CORAL)
		draw_rect(bar, Color(paint if is_on else Color("fffaf0"), alpha))
	_text("!", Vector2(from.x + BARS * 7.0 + 1.0, from.y), 8.0, 17, Color(UiLook.BLOOD, alpha))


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
