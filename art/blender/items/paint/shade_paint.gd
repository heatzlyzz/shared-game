extends SceneTree
# The lampshade print: toile scenes of a night shift, lit from inside.
class Ink extends Control:
	func leafy(at: Vector2, turn: float, s: float, c: Color):
		draw_set_transform(at, turn, Vector2.ONE * s)
		draw_arc(Vector2(30, 0), 30, PI, PI * 1.75, 14, c, 2.0, true)
		for i in 6:
			var p := Vector2(30, 0) + Vector2.from_angle(PI + i * 0.36) * 30
			for k in [-1, 1]:
				var d := Vector2.from_angle(PI + i * 0.36 + PI / 2 + k * 0.8) * 11
				draw_colored_polygon([p, p + d * 0.5 + d.orthogonal() * 0.28, p + d, p + d * 0.5 - d.orthogonal() * 0.28], c)
		draw_set_transform(Vector2.ZERO)
	func _draw():
		draw_rect(Rect2(0, 0, 2048, 512), Color(0.95, 0.86, 0.68))
		var c := Color(0.75, 0.16, 0.12)
		for n in 8:
			var o := Vector2(n * 256 + 128, 170 + (n % 2) * 170)
			draw_set_transform(o)
			if n % 2 == 0: # house, tree and moon
				draw_rect(Rect2(-34, -10, 62, 44), c, false, 2.5); draw_colored_polygon([Vector2(-42, -10), Vector2(-3, -42), Vector2(36, -10)], c)
				for w in [Vector2(-25, 0), Vector2(9, 0)]: draw_rect(Rect2(w, Vector2(11, 13)), c, false, 2.0); draw_line(w + Vector2(5.5, 0), w + Vector2(5.5, 13), c, 1.5)
				draw_rect(Rect2(-8, 10, 12, 24), c); draw_rect(Rect2(14, -42, 9, 18), c)
				draw_line(Vector2(56, 34), Vector2(56, -8), c, 4.0, true)
				for k in 9: draw_circle(Vector2(56, -18) + Vector2.from_angle(k * 0.7) * (13.0 if k else 0.0), 9, c)
				draw_circle(Vector2(-58, -44), 13, c); draw_circle(Vector2(-52, -48), 12, Color(0.95, 0.86, 0.68))
			else: # someone tiptoeing home with a sack
				draw_circle(Vector2(4, -36), 9, c); draw_colored_polygon([Vector2(-5, -38), Vector2(-2, -48), Vector2(9, -48), Vector2(13, -38)], c)
				draw_polyline([Vector2(2, -26), Vector2(0, -8), Vector2(-3, 4)], c, 15, true)
				draw_polyline([Vector2(-3, 4), Vector2(-13, 18), Vector2(-24, 28), Vector2(-17, 33)], c, 6, true); draw_polyline([Vector2(-1, 4), Vector2(14, 13), Vector2(12, 32), Vector2(22, 32)], c, 6, true)
				draw_polyline([Vector2(4, -22), Vector2(18, -14), Vector2(30, -22)], c, 5, true); draw_polyline([Vector2(0, -22), Vector2(-9, -16), Vector2(-14, -28)], c, 5, true)
				draw_circle(Vector2(-28, -22), 17, c); draw_colored_polygon([Vector2(-26, -38), Vector2(-12, -34), Vector2(-20, -22)], c)
				draw_line(Vector2(-60, 35), Vector2(60, 35), c, 2.0)
				for k in 7: draw_line(Vector2(-54 + k * 18, 35), Vector2(-50 + k * 18, 27), c, 1.6, true)
			draw_set_transform(Vector2.ZERO)
			leafy(o + Vector2(-96, 70), -0.5, 1.0, c); leafy(o + Vector2(-60, -92), 0.6, 0.85, c); leafy(o + Vector2(88, -40), 2.4, 0.9, c)
		for y in [26, 486]: draw_rect(Rect2(0, y - 3, 2048, 5), c)
		for i in 128:
			for y in [40, 472]: draw_circle(Vector2(i * 16 + 8, y), 3, c)
func _init(): run()
func grab(node: Control, size: Vector2i) -> Image:
	var v := SubViewport.new(); v.size = size; v.msaa_2d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(v); v.add_child(node)
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	var im := v.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); return im
func run():
	var im: Image = await grab(Ink.new(), Vector2i(2048, 512)); im.save_png("res://shared/items/shade.png")
	var r := TextureRect.new(); r.texture = ImageTexture.create_from_image(Image.load_from_file("res://shared/items/world.png")); r.material = ShaderMaterial.new(); r.material.shader = load("res://tone.gdshader")
	im = await grab(r, Vector2i(1024, 512)); im.save_png("res://shared/items/world.png"); quit()
