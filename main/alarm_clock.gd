class_name AlarmClock
extends Control
## A chunky alarm clock. Behind the numbers it is night, and the sun comes up as the time runs out.
## In the last seconds it rings and hops about.

const ROOM := Vector2(140, 108)
const HURRY := 10

## Seconds left, and how many there were at the start.
var left := 0.0
var from := 1.0
## Written below the clock, "" for nothing.
var words := ""

var _time := 0.0


func _init(what := "") -> void:
	words = what
	custom_minimum_size = ROOM + Vector2(0, 20.0 if what != "" else 0.0)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## The most it was ever set to counts as the whole night.
func set_time(seconds: float) -> void:
	left = maxf(0.0, seconds)
	from = maxf(from, left)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var seconds := ceili(left)
	var is_ringing := seconds <= HURRY
	var shake := sin(_time * 46.0) if is_ringing else 0.0
	var hop := absf(sin(_time * 11.0)) * 4.0 if is_ringing else 0.0
	draw_set_transform(Vector2(ROOM.x / 2.0, 62.0 - hop), shake * 0.05)
	var red := Color("e0523f")
	# Feet, handle, hammer and bells.
	for side: float in [-1.0, 1.0]:
		draw_line(Vector2(side * 42, 30), Vector2(side * 52, 45), UiLook.INK, 13.0, true)
		draw_circle(Vector2(side * 52, 45), 6.5, UiLook.INK, true, -1.0, true)
		draw_line(Vector2(side * 43, 31), Vector2(side * 51, 43), Color("9fa8c4"), 7.0, true)
	draw_arc(Vector2(0, -38), 14.0, PI, TAU, 16, UiLook.INK, 8.0, true)
	draw_arc(Vector2(0, -38), 14.0, PI, TAU, 16, Color("9fa8c4"), 3.4, true)
	for side: float in [-1.0, 1.0]:
		var ring := Vector2(side * 36, -34) + Vector2(shake * 2.0 * side, 0)
		draw_line(Vector2(side * 30, -22), ring, UiLook.INK, 7.0, true)
		_bell(ring, side * 0.5)
	var hammer := Vector2(shake * 12.0, -40)
	draw_line(Vector2(0, -26), hammer, UiLook.INK, 5.0, true)
	draw_circle(hammer, 5.6, UiLook.INK, true, -1.0, true)
	draw_circle(hammer, 3.2, UiLook.CREAM, true, -1.0, true)
	# The body, with light on its upper edge.
	_block(Rect2(-68, -27, 136, 66), Color(0.04, 0.03, 0.1, 0.4), 20)
	_block(Rect2(-68, -31, 136, 64), UiLook.INK, 21)
	_block(Rect2(-64.5, -27.5, 129, 57), red.darkened(0.3), 18)
	_block(Rect2(-64.5, -27.5, 129, 52), red, 18)
	draw_line(Vector2(-48, -24), Vector2(48, -24), red.lightened(0.45), 3.0, true)
	var face := Rect2(-55, -19, 110, 40)
	_block(face.grow(3.5), UiLook.INK, 12)
	_sky(face)
	var text := "%d:%02d" % [floori(seconds / 60.0), seconds % 60]
	var ink := Color("ff8d6d") if is_ringing and fmod(_time, 0.4) < 0.2 else Color("fff7e4")
	draw_string_outline(UiLook.heading(), Vector2(-55, 12), text, HORIZONTAL_ALIGNMENT_CENTER, 110, 33, 9, UiLook.INK)
	draw_string(UiLook.heading(), Vector2(-55, 12), text, HORIZONTAL_ALIGNMENT_CENTER, 110, 33, ink)
	draw_line(Vector2(-46, -14), Vector2(-20, -14), Color(1, 1, 1, 0.3), 3.0, true)
	if is_ringing:
		for side: float in [-1.0, 1.0]:
			for i in 3:
				var way := Vector2.from_angle(-PI / 2.0 + side * (0.75 + i * 0.32))
				var far := 62.0 + 5.0 * sin(_time * 20.0 + i)
				draw_line(way * far, way * (far + 11.0), UiLook.INK, 7.0, true)
				draw_line(way * far, way * (far + 11.0), UiLook.SUN, 3.4, true)
	draw_set_transform(Vector2(ROOM.x / 2.0, ROOM.y + 7.0), -0.015)
	if words != "" or is_ringing:
		var note := CutPaper.make(UiLook.SUN if is_ringing else UiLook.PAPER)
		note.shadow = 3.0
		note.corner = 3.0
		draw_style_box(note, Rect2(-56, -11, 112, 22))
		draw_string(UiLook.heading(), Vector2(-56, 5), "hurry!" if is_ringing else words, HORIZONTAL_ALIGNMENT_CENTER, 112, 13, UiLook.BLOOD if is_ringing else UiLook.INK)
	draw_set_transform(Vector2.ZERO)


func _bell(at: Vector2, turn: float) -> void:
	for layer: Array in [[18.0, UiLook.INK], [14.6, UiLook.SUN]]:
		var dome := PackedVector2Array()
		for i in 15:
			dome.append(at + Vector2.from_angle(PI + turn + PI * i / 14.0) * layer[0])
		var base := Vector2.from_angle(PI / 2.0 + turn) * (4.0 if layer[0] > 16.0 else 1.0)
		dome.append(at + Vector2.from_angle(turn) * layer[0] + base)
		dome.append(at + Vector2.from_angle(PI + turn) * layer[0] + base)
		draw_colored_polygon(dome, layer[1])
	draw_arc(at, 10.0, PI + turn + 0.4, PI + turn + 1.3, 8, Color("fff0b8"), 3.2, true)


## From night to dawn, with a hill and a sleeping house.
func _sky(face: Rect2) -> void:
	var dawn := 1.0 - clampf(left / from, 0.0, 1.0)
	var glow := smoothstep(0.35, 1.0, dawn)
	var up := Color("1d2658").lerp(Color("6a5fb0"), glow)
	var down := Color("39478f").lerp(Color("ff9b5c"), glow)
	var frame := PackedVector2Array([face.position, Vector2(face.end.x, face.position.y), face.end, Vector2(face.position.x, face.end.y)])
	draw_polygon(frame, PackedColorArray([up, up, down, down]))
	for i in 7:
		var star := face.position + Vector2(8 + i * 16, 6 + (i * 7) % 11)
		draw_circle(star, 1.3, Color(1, 1, 0.9, (1.0 - glow) * (0.5 + 0.4 * sin(_time * 2.0 + i))), true, -1.0, true)
	var sun := Vector2(face.position.x + 22 + dawn * 24, face.end.y + 13 - dawn * 27)
	for ring: Array in [[17.0, Color(1.0, 0.72, 0.3, 0.35)], [11.5, UiLook.SUN]]:
		var disc := PackedVector2Array()
		for i in 24:
			disc.append(sun + Vector2.from_angle(TAU * i / 24.0) * ring[0])
		for piece in Geometry2D.intersect_polygons(disc, frame):
			# A sliver at the edge of the sky cannot be painted.
			if not Geometry2D.triangulate_polygon(piece).is_empty():
				draw_colored_polygon(piece, ring[1])
	var hill := PackedVector2Array()
	for i in 12:
		var x := face.position.x + face.size.x * i / 11.0
		hill.append(Vector2(x, face.end.y - 5.0 - 3.4 * sin(i * 0.75 + 0.6)))
	hill.append(face.end)
	hill.append(Vector2(face.position.x, face.end.y))
	draw_colored_polygon(hill, Color("16204a").lerp(Color("5a3f6d"), glow))


func _block(rect: Rect2, paint: Color, radius: int) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = paint
	box.set_corner_radius_all(radius)
	draw_style_box(box, rect)
