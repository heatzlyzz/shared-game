class_name InkStamp
extends Control
## A word in a frame, stamped on paper. Call slam() to see it come down.

const GRADES := {"PERFECT": UiLook.LEAF, "CLOSE": Color("c8641a"), "WRONG": UiLook.BLOOD}

var words := ""
var color := UiLook.BLOOD
var font_size := 20
var turn := -0.14


## What a thing on the list gets. When it is a little off, the stamp says how much.
static func grade(result: Dictionary, line: int) -> InkStamp:
	var what: String = result["grade"]
	if what == "CLOSE":
		var off: float = result["off"]
		what = "%d CM OFF" % roundi(off * 100.0) if off < 0.995 else "%.1f M OFF" % off
	return InkStamp.new(what, GRADES[result["grade"]], 14, 0.05 * sin(line * 2.3 + 0.8))


func _init(what: String, ink := UiLook.BLOOD, how_large := 20, crooked := -0.14) -> void:
	words = what
	color = ink
	font_size = how_large
	turn = crooked
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = _room()
	size = custom_minimum_size


func _room() -> Vector2:
	return UiLook.heading().get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size) + Vector2(font_size, font_size * 0.35)


func slam() -> void:
	show()
	offset_transform_enabled = true
	offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	offset_transform_scale = Vector2.ONE * 2.6
	modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(self, "offset_transform_scale", Vector2.ONE * 0.94, 0.16).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(self, "modulate:a", 1.0, 0.1)
	tween.tween_property(self, "offset_transform_scale", Vector2.ONE, 0.12)


func _draw() -> void:
	var room := _room()
	var half := room / 2.0
	draw_set_transform(size / 2.0, turn)
	var ink := Color(color, 0.92)
	# Pale paper shows through behind the word, so that it can be read on any picture.
	draw_rect(Rect2(-half * 0.97, room * 0.97), Color(UiLook.PAPER, 0.8))
	for edge: Array in [[0.0, font_size * 0.13], [font_size * 0.2, font_size * 0.05]]:
		var inner: Vector2 = half - Vector2.ONE * edge[0]
		var cut := font_size * 0.16
		var frame := PackedVector2Array([Vector2(-inner.x + cut, -inner.y), Vector2(inner.x - cut, -inner.y), Vector2(inner.x, -inner.y + cut), Vector2(inner.x, inner.y - cut), Vector2(inner.x - cut, inner.y), Vector2(-inner.x + cut, inner.y), Vector2(-inner.x, inner.y - cut), Vector2(-inner.x, -inner.y + cut), Vector2(-inner.x + cut, -inner.y)])
		draw_polyline(frame, ink, edge[1], true)
	draw_string(UiLook.heading(), Vector2(-half.x, font_size * 0.36), words, HORIZONTAL_ALIGNMENT_CENTER, room.x, font_size, ink)
	# Places where the ink did not reach the paper.
	var random := RandomNumberGenerator.new()
	random.seed = words.length() * 7 + font_size
	for i in int(room.x / 5.0):
		var at := Vector2(random.randf_range(-half.x, half.x), random.randf_range(-half.y, half.y))
		draw_line(at, at + Vector2(random.randf_range(1.5, 5.0), random.randf_range(-1.0, 1.0)), Color(UiLook.PAPER, 0.75), random.randf_range(0.8, 1.7), true)
	draw_set_transform(Vector2.ZERO)
