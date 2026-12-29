class_name Polaroid
extends Control
## A printed photo with a thick white edge and a few words below it. Lies a little crooked, and may have tape, a clip or thumbs on it.

const EDGE := 12.0
const FOOT := 40.0

## The photo itself, for the magnifying glass.
var picture := TextureRect.new()
var caption := ""
var corner_note := ""
## "tape", "clip", "thumbs" for the hands that hold it, or "".
var holder := ""
## How many more photos lie below this one.
var others := 0

var _paper := CutPaper.make(Color("fffaf0"))
var _front := Control.new()


func _init(words: String, texture: Texture2D, room: Vector2, turn := 0.0) -> void:
	caption = words
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = room + Vector2(EDGE * 2.0, EDGE + FOOT)
	custom_minimum_size = size
	pivot_offset = size / 2.0
	rotation_degrees = turn
	_paper.edge = Color("b9a88c")
	_paper.wobble = 0.8
	_paper.corner = 4.0
	_paper.shadow = 10.0
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.position = Vector2(EDGE, EDGE)
	picture.size = room
	add_child(picture)
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front.size = size
	_front.draw.connect(_draw_front)
	add_child(_front)


func write(words: String, note := "") -> void:
	if words != caption or note != corner_note:
		caption = words
		corner_note = note
		queue_redraw()


func _draw() -> void:
	for i in range(others, 0, -1):
		var turn := 0.018 * i * (1.0 if i % 2 else -1.3)
		draw_set_transform(size / 2.0 + Vector2(5.0 * i, 2.0 * i), turn)
		draw_style_box(_paper, Rect2(-size / 2.0, size))
		draw_rect(Rect2(-size / 2.0 + Vector2(EDGE, EDGE), picture.size), Color("3a3148"))
	draw_set_transform(Vector2.ZERO)
	draw_style_box(_paper, Rect2(Vector2.ZERO, size))
	var line := size.y - 13.0
	var font_size := 19 if size.x > 500.0 else 17
	var room := size.x - EDGE * 2.0 - 8.0
	var is_middle := corner_note == ""
	draw_string(UiLook.handwriting(), Vector2(EDGE + 4.0, line), caption, HORIZONTAL_ALIGNMENT_CENTER if is_middle else HORIZONTAL_ALIGNMENT_LEFT, room, font_size, UiLook.INK)
	if not is_middle:
		draw_string(UiLook.handwriting(), Vector2(EDGE + 4.0, line), corner_note, HORIZONTAL_ALIGNMENT_RIGHT, room, font_size - 2, UiLook.RUST)


func _draw_front() -> void:
	var photo := Rect2(picture.position, picture.size)
	# The edge of the paper throws a thin shadow on the photo, and the lamp shines on it.
	_front.draw_rect(photo, Color(0.1, 0.06, 0.12, 0.55), false, 2.0)
	_front.draw_line(photo.position + Vector2(1, 2.5), Vector2(photo.end.x - 1, photo.position.y + 2.5), Color(0.05, 0.02, 0.1, 0.35), 3.0)
	match holder:
		"clip": _draw_clip(Vector2(size.x * 0.24, -10))
		"tape":
			for side: float in [-1.0, 1.0]:
				_draw_tape(Vector2(size.x / 2.0 + side * (size.x / 2.0 - 9.0), 8.0), 0.72 * side)
		"thumbs":
			for side: float in [-1.0, 1.0]:
				_draw_thumb(Vector2(size.x / 2.0 + side * (size.x / 2.0 + 14.0), size.y * 0.64), side)


func _draw_tape(at: Vector2, turn: float) -> void:
	_front.draw_set_transform(at, turn)
	var strip := PackedVector2Array([Vector2(-36, -10), Vector2(-33, -5), Vector2(-37, 0), Vector2(-33, 5), Vector2(-36, 10), Vector2(36, 10), Vector2(33, 5), Vector2(37, 0), Vector2(33, -5), Vector2(36, -10)])
	_front.draw_colored_polygon(strip, Color(1.0, 0.86, 0.5, 0.8))
	_front.draw_line(Vector2(-34, -4), Vector2(34, -4), Color(1, 1, 1, 0.35), 3.0, true)
	_front.draw_set_transform(Vector2.ZERO)


func _draw_clip(at: Vector2) -> void:
	var bend := PackedVector2Array()
	for part: Array in [[Vector2(0, 38), 7.0, 0.0, PI], [Vector2(-1.5, 10), 8.5, PI, TAU], [Vector2(1.0, 48), 10.0, 0.0, PI]]:
		for i in 9:
			bend.append(at + part[0] + Vector2.from_angle(lerpf(part[2], part[3], i / 8.0)) * part[1])
	bend.append(at + Vector2(-9, 20))
	_front.draw_polyline(Transform2D(0.0, Vector2(2, 3)) * bend, Color(0.05, 0.03, 0.1, 0.35), 4.0, true)
	_front.draw_polyline(bend, UiLook.INK, 5.4, true)
	_front.draw_polyline(bend, Color("c9d0e4"), 3.0, true)


## A gloved thumb on the edge of the photo.
func _draw_thumb(at: Vector2, side: float) -> void:
	_front.draw_set_transform(at, side * 0.32, Vector2(-side, 1.0))
	for layer: Array in [[22.0, UiLook.INK], [19.0, Color("4a4766")]]:
		_front.draw_circle(Vector2(26, 0), layer[0], layer[1], true, -1.0, true)
		var wide: float = layer[0]
		_front.draw_colored_polygon(PackedVector2Array([Vector2(24, -wide), Vector2(-50, 4 - wide), Vector2(-50, 24 + wide), Vector2(24, wide)]), layer[1])
	_front.draw_arc(Vector2(25, -1), 13.5, -1.9, -0.5, 10, Color(1, 1, 1, 0.22), 4.0, true)
	for x: float in [-4.0, 5.0]:
		_front.draw_arc(Vector2(x, 2), 13.0, -0.7, 0.7, 8, Color(UiLook.INK, 0.6), 2.0, true)
	_front.draw_set_transform(Vector2.ZERO)
