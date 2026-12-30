class_name SecretPhoto
extends Control
## What everybody but the eyewitness gets to see: a big hand in front of the photo.

const ROOM := Vector2(1152, 648)
const GLOVE := Color("f2b53c")

var who := ""


func _init(witness_name: String) -> void:
	who = witness_name
	size = ROOM
	_words("TOP SECRET", 84, 34.0, UiLook.CORAL)
	_words("Only %s gets to see this photo." % who, 34, 492.0, UiLook.CREAM)
	_words("Ask them where everything goes!", 34, 540.0, UiLook.SUN)


func _words(text: String, font_size: int, y: float, color: Color) -> void:
	var made := UiLook.label(font_size, color)
	made.text = text
	made.position = Vector2(0, y)
	made.size = Vector2(ROOM.x, font_size * 1.4)
	add_child(made)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, ROOM), Color("232c5a"))
	for i in 14:
		draw_line(Vector2(i * 130.0 - 500.0, ROOM.y), Vector2(i * 130.0 + 150.0, 0), Color("1c2350"), 42.0)
	# A glove that says stop: four fingers, a thumb, a palm and a striped sleeve.
	var middle := Vector2(576, 372)
	for part: Array in [[UiLook.INK, 9.0], [GLOVE, 0.0]]:
		var fat: float = part[1]
		for finger: Array in [[-72, -112, -10], [-25, -142, -3], [25, -140, 4], [70, -106, 12]]:
			_sausage(middle + Vector2(finger[0] * 0.8, -20), middle + Vector2(finger[0] + finger[2], finger[1]), 25.0 + fat, part[0])
		_sausage(middle + Vector2(52, 40), middle + Vector2(134, -32), 25.0 + fat, part[0])
		draw_circle(middle + Vector2(0, 22), 84.0 + fat, part[0], true, -1.0, true)
	for i in 3:
		draw_line(middle + Vector2(-48 + i * 48, -26), middle + Vector2(-46 + i * 46, 8), GLOVE.darkened(0.25), 5.0, true)
	# Two eyes that would love to look, left and right of it.
	for side: float in [-1.0, 1.0]:
		var at := middle + Vector2(side * 330, -20)
		draw_circle(at, 62, UiLook.INK, true, -1.0, true)
		draw_circle(at, 54, Color.WHITE, true, -1.0, true)
		draw_circle(at + Vector2(-side * 24, 6), 25, UiLook.INK, true, -1.0, true)
		draw_circle(at + Vector2(-side * 24 - 8, -3), 8, Color.WHITE, true, -1.0, true)
		draw_line(at + Vector2(-side * 60, -96), at + Vector2(side * 40, -76), UiLook.INK, 14.0, true)


func _sausage(from: Vector2, to: Vector2, radius: float, color: Color) -> void:
	draw_line(from, to, color, radius * 2.0, true)
	draw_circle(from, radius, color, true, -1.0, true)
	draw_circle(to, radius, color, true, -1.0, true)
