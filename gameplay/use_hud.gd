class_name UseHud
extends CanvasLayer
## What E does, a ring while it is held, and an eye that tells how well you can be seen.

var light := 0.0
var is_hidden := false
## How far the eyes are shut while slipping in or out of a hiding place.
var blink := 0.0

var _prompt := PanelContainer.new()
var _words := KeyHints.new(18)
var _eye := Eye.new()
var _slats := ColorRect.new()


func _init() -> void:
	_slats.material = ShaderMaterial.new()
	_slats.material.shader = preload("res://gameplay/hiding.gdshader")
	_slats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_slats)
	_slats.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var note := UiLook.paper("note")
	note.tape = ["top"]
	note.content_margin_top = 11
	note.content_margin_left = 18
	note.content_margin_right = 18
	_prompt.add_theme_stylebox_override("panel", note)
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words.on_paper = true
	_prompt.add_child(_words)
	add_child(_prompt)
	_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_prompt.offset_top = 90
	add_child(_eye)
	_eye.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_eye.position += Vector2(20, -80)


func show_prompt(text: String, progress: float) -> void:
	_words.text = text
	_prompt.visible = text != ""
	_prompt.size = Vector2.ZERO
	_eye.progress = progress


func _process(delta: float) -> void:
	_eye.light = lerpf(_eye.light, 0.0 if is_hidden else light, minf(1.0, delta * 6.0))
	_eye.is_hidden = is_hidden
	_eye.queue_redraw()
	var amount: float = _slats.material.get_shader_parameter("amount") if _slats.material.get_shader_parameter("amount") != null else 0.0
	amount = move_toward(amount, 1.0 if is_hidden else 0.0, delta * 4.0)
	_slats.material.set_shader_parameter("amount", amount)
	_slats.material.set_shader_parameter("blink", blink)
	_slats.visible = amount > 0.0 or blink > 0.0


## Shut in the dark, wide open in the light. Also draws the ring in the middle of the screen while E is held.
class Eye extends Control:
	var light := 0.0
	var is_hidden := false
	var progress := 0.0
	var _word := ""
	var _word_left := 6.0
	var _out := 1.0

	## The word only comes out when it is a new one.
	func _process(delta: float) -> void:
		var word := "Hiding" if is_hidden else ("In the dark" if light < 0.25 else ("Half dark" if light < 0.6 else "Easy to see"))
		if word != _word:
			_word = word
			_word_left = maxf(_word_left, 2.6)
		_word_left -= delta
		_out = move_toward(_out, 1.0 if _word_left > 0.0 else 0.0, delta * 5.0)

	func _init() -> void:
		size = Vector2(190, 60)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var middle := Vector2(32, 32)
		var color := UiLook.MINT.lerp(UiLook.SUN, clampf(light * 2.0, 0.0, 1.0)).lerp(UiLook.CORAL, clampf(light * 2.0 - 1.0, 0.0, 1.0))
		var font := UiLook.heading()
		if _out > 0.15:
			draw_style_box(UiLook.paper("note"), Rect2(24, 12, 24.0 + _out * (36.0 + font.get_string_size(_word, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x), 40))
		draw_circle(middle + Vector2(0, 3), 31, Color(0.03, 0.04, 0.12, 0.45), true, -1.0, true)
		draw_circle(middle, 31, UiLook.INK, true, -1.0, true)
		draw_circle(middle, 28, color, true, -1.0, true)
		draw_circle(middle, 23.5, UiLook.INK, true, -1.0, true)
		var open := lerpf(0.12, 1.0, clampf(light * 1.3, 0.0, 1.0))
		var lid := PackedVector2Array()
		for i in 25:
			var x := lerpf(-19.0, 19.0, i / 24.0)
			lid.append(middle + Vector2(x, -13.0 * open * (1.0 - pow(x / 19.0, 2.0)) - 0.4))
		for i in range(23, 0, -1):
			var x := lerpf(-19.0, 19.0, i / 24.0)
			lid.append(middle + Vector2(x, 12.0 * open * (1.0 - pow(x / 19.0, 2.0)) + 0.4))
		draw_colored_polygon(lid, UiLook.CREAM)
		if open > 0.35:
			draw_circle(middle, 8.0 * minf(1.0, open + 0.1), color.darkened(0.25), true, -1.0, true)
			draw_circle(middle, 4.2 * open, UiLook.INK, true, -1.0, true)
			draw_circle(middle + Vector2(2.4, -2.6), 1.7, Color.WHITE, true, -1.0, true)
		draw_string(font, Vector2(72, 38), _word, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(UiLook.BLOOD if light >= 0.6 and not is_hidden else UiLook.INK, clampf(_out * 4.0 - 3.0, 0.0, 1.0)))
		if progress > 0.0:
			var center := get_viewport_rect().size / 2.0 - global_position
			draw_arc(center, 25, 0, TAU, 48, Color(UiLook.INK, 0.7), 9, true)
			draw_arc(center, 25, -PI / 2.0, -PI / 2.0 + TAU * minf(1.0, progress), 48, UiLook.SUN, 5, true)
