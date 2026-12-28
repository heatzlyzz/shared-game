class_name PhotoStrip
extends Control
## A row of small photos, one for each room. Click one to see it large. Rooms that were seen get a tick,
## and when the time for looking is limited, every photo has a bar with what is left of it.

signal picked(index: int)

const WIDEST := 98.0
const GAP := 6.0

var _thumbs: Array[Thumb] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_rooms(names: Array[String], photos: Array[Texture2D], room: float) -> void:
	for old in _thumbs:
		old.queue_free()
	_thumbs.clear()
	var wide := minf(WIDEST, (room - GAP * (photos.size() - 1)) / photos.size())
	var tall := (wide - 8.0) * 9.0 / 16.0 + 22.0
	size = Vector2(photos.size() * (wide + GAP) - GAP, tall)
	for i in photos.size():
		var thumb := Thumb.new(names[i], photos[i], Vector2(wide, tall))
		thumb.position.x = i * (wide + GAP)
		thumb.pressed.connect(func(): picked.emit(i))
		add_child(thumb)
		_thumbs.append(thumb)


## "time" is null when there is no hurry.
func update(shown: int, seen: Dictionary, time: LookTime) -> void:
	for i in _thumbs.size():
		_thumbs[i].show_state(i == shown, seen.has(i), time.left[i] / time.per_room if time else -1.0)


class Thumb extends Button:
	var _name := ""
	var _photo: Texture2D
	var _is_shown := false
	var _is_seen := false
	## What is left of its time, or -1.
	var _left := -1.0

	func _init(what: String, photo: Texture2D, room: Vector2) -> void:
		_name = what.capitalize().replace(" Upstairs", "")
		_photo = photo
		size = room
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			add_theme_stylebox_override(state, StyleBoxEmpty.new())

	func show_state(is_shown: bool, is_seen: bool, left: float) -> void:
		if is_shown != _is_shown or is_seen != _is_seen or left != _left:
			_is_shown = is_shown
			_is_seen = is_seen
			_left = left
			disabled = left == 0.0
			queue_redraw()

	func _draw() -> void:
		var paper := CutPaper.make(UiLook.SUN if _is_shown else (Color("fff3c4") if is_hovered() else Color("fffaf0")))
		paper.edge = UiLook.INK if _is_shown else Color("b9a88c")
		paper.edge_width = 2.6 if _is_shown else 1.4
		paper.corner = 3.0
		paper.shadow = 4.0
		draw_style_box(paper, Rect2(Vector2.ZERO, size))
		var picture := Rect2(4, 4, size.x - 8, size.y - 22)
		draw_texture_rect(_photo, picture, false, Color(0.45, 0.45, 0.55) if _left == 0.0 else Color.WHITE)
		draw_rect(picture, Color(UiLook.INK, 0.6), false, 1.5)
		# A long name is squeezed a little.
		var long := UiLook.heading().get_string_size(_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		var squeeze := minf(1.0, (size.x - 6.0) / long)
		draw_set_transform(Vector2((size.x - long * squeeze) / 2.0, size.y - 5), 0.0, Vector2(squeeze, 1.0))
		draw_string(UiLook.heading(), Vector2.ZERO, _name, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiLook.INK)
		draw_set_transform(Vector2.ZERO)
		if _left >= 0.0:
			var bar := Rect2(8, picture.end.y - 9, size.x - 16, 5)
			draw_rect(bar.grow(1.6), UiLook.INK)
			draw_rect(Rect2(bar.position, Vector2(bar.size.x * _left, bar.size.y)), UiLook.SUN)
		if _is_seen:
			var at := Vector2(size.x - 13, 13)
			draw_circle(at, 10.0, UiLook.INK, true, -1.0, true)
			draw_circle(at, 8.0, UiLook.MINT, true, -1.0, true)
			draw_polyline(PackedVector2Array([at + Vector2(-4, 0), at + Vector2(-1, 3.4), at + Vector2(4.4, -3.6)]), UiLook.INK, 2.6, true)
