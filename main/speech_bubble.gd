class_name SpeechBubble
extends Control
## What somebody says, letter by letter, in a paper bubble with a tail.

const LETTERS_PER_SECOND := 46.0

## Which way the tail points: down below the bubble, or to its left.
var points_down := true

var _words := UiLook.label(16, UiLook.INK, false)
var _shown := 0.0
var _pop := 1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_words.add_theme_constant_override("outline_size", 0)
	_words.remove_theme_color_override("font_shadow_color")
	add_child(_words)
	_words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)


## Returns how many seconds the talking takes.
func say(text: String) -> float:
	_words.text = text
	_shown = 0.0
	_pop = 0.0
	return text.length() / LETTERS_PER_SECOND


func _process(delta: float) -> void:
	_shown += delta * LETTERS_PER_SECOND
	_words.visible_characters = int(_shown) if _shown < _words.text.length() else -1
	_pop = minf(1.0, _pop + delta * 5.0)
	pivot_offset = size * (Vector2(0.4, 1.0) if points_down else Vector2(0.0, 0.5))
	scale = Vector2.ONE * (1.0 - 0.12 * pow(1.0 - _pop, 2.0) + 0.05 * sin(_pop * PI))
	queue_redraw()


func _draw() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color("fff6e2")
	box.border_color = UiLook.INK
	box.set_border_width_all(3)
	box.set_corner_radius_all(18)
	box.shadow_color = Color(0.03, 0.01, 0.08, 0.4)
	box.shadow_size = 5
	box.shadow_offset = Vector2(0, 4)
	draw_style_box(box, Rect2(Vector2.ZERO, size))
	var tail := PackedVector2Array([Vector2(size.x * 0.34, size.y - 3.5), Vector2(size.x * 0.42, size.y + 20), Vector2(size.x * 0.52, size.y - 3.5)]) if points_down else PackedVector2Array([Vector2(3.5, size.y * 0.36), Vector2(-22, size.y * 0.5), Vector2(3.5, size.y * 0.7)])
	draw_colored_polygon(tail, Color("fff6e2"))
	draw_polyline(tail, UiLook.INK, 3.0, true)
