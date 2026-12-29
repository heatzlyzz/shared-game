class_name Desk
extends ColorRect
## The burglar's wooden table that photos and case files lie on. Fills everything it is in.


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	material = ShaderMaterial.new()
	material.shader = preload("res://main/desk.gdshader")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(func(): material.set_shader_parameter("room", size))


## Marks left by a mug that nobody ever put on a coaster.
func _draw() -> void:
	mug(self, Vector2(size.x - 52.0, size.y - 34.0), 34.0)
	mug(self, Vector2(26.0, size.y - 14.0), 30.0)


static func mug(on: CanvasItem, at: Vector2, radius: float) -> void:
	for ring: Array in [[0.0, 0.3, 5.3, 4.0, 0.2], [-2.5, 2.4, 3.2, 2.0, 0.16], [2.5, 4.4, 1.6, 1.5, 0.2]]:
		on.draw_arc(at, radius + ring[0], ring[1], ring[1] + ring[2], 40, Color(0.12, 0.05, 0.03, ring[4]), ring[3], true)


## A pencil with bite marks. "at" is its point.
static func pencil(on: CanvasItem, at: Vector2, angle: float, long := 118.0, paint := UiLook.SUN) -> void:
	for layer: Array in [[Vector2(3, 6), Color(0.05, 0.03, 0.1, 0.35)], [Vector2.ZERO, Color.TRANSPARENT]]:
		var place := Transform2D(angle, at + layer[0])
		var is_shadow: bool = layer[1].a > 0.0
		var body := PackedVector2Array([Vector2(20, -6), Vector2(long - 20, -6), Vector2(long - 20, 6), Vector2(20, 6)])
		var tip := PackedVector2Array([Vector2(0, 0), Vector2(20, -6), Vector2(20, 6)])
		var rubber := PackedVector2Array([Vector2(long - 12, -6.5), Vector2(long - 2, -6), Vector2(long, 0), Vector2(long - 2, 6), Vector2(long - 12, 6.5)])
		var band := PackedVector2Array([Vector2(long - 22, -7), Vector2(long - 11, -7), Vector2(long - 11, 7), Vector2(long - 22, 7)])
		for part: Array in [[body, paint], [tip, Color("f0d2a2")], [rubber, Color("ff8fa0")], [band, Color("b9c1d6")]]:
			var shape := place * (part[0] as PackedVector2Array)
			on.draw_colored_polygon(shape, layer[1] if is_shadow else part[1])
			if not is_shadow:
				shape.append(shape[0])
				on.draw_polyline(shape, UiLook.INK, 1.8, true)
		if is_shadow:
			continue
		on.draw_colored_polygon(place * PackedVector2Array([Vector2(0, 0), Vector2(8, -2.4), Vector2(8, 2.4)]), UiLook.INK)
		on.draw_line(place * Vector2(22, -2.4), place * Vector2(long - 24, -2.4), Color(1, 1, 1, 0.45), 2.0, true)
		on.draw_line(place * Vector2(22, 3.2), place * Vector2(long - 24, 3.2), paint.darkened(0.25), 3.0, true)
		for x: float in [long - 40, long - 34, long - 28]:
			on.draw_arc(place * Vector2(x, -7), 3.0, angle + 0.3, angle + PI - 0.3, 6, Color("8a5a1c"), 1.8, true)
