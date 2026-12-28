extends SceneTree
# Draws the sea chart details over the plain map.
class Ink extends Control:
	var base := ImageTexture.create_from_image(Image.load_from_file("res://shared/items/world_base.png"))
	func _draw():
		var W := 1024.0; var H := 512.0
		draw_texture(base, Vector2.ZERO)
		for i in 24: draw_line(Vector2(i * W / 24, 24), Vector2(i * W / 24, H - 24), Color(1, 1, 1, 0.13 if i % 2 else 0.2), 1.2, true)
		for i in range(1, 12): draw_line(Vector2(0, i * H / 12), Vector2(W, i * H / 12), Color(1, 0.85, 0.5, 0.75) if i == 6 else Color(1, 1, 1, 0.13), 2.2 if i == 6 else 1.2, true)
		var f := ThemeDB.fallback_font
		var say := func(t, at, s, c, turn := 0.0):
			draw_set_transform(at, turn); var w: float = f.get_string_size(t, 0, -1, s).x
			draw_string_outline(f, Vector2(-w / 2, 0), t, 0, -1, s, 5, Color(0.05, 0.2, 0.42, 0.6) if c.b > 0.5 else Color(1, 0.95, 0.7, 0.5)); draw_string(f, Vector2(-w / 2, 0), t, 0, -1, s, c); draw_set_transform(Vector2.ZERO)
		var pale := Color(0.9, 0.97, 1.0); var brown := Color(0.3, 0.14, 0.05)
		for d in int(marks.size()): 
			var m = marks[d]; say.call(m[0], Vector2(m[1], m[2]), m[3], pale if m[4] else brown, m[5])
		# dotted trip with a cross
		var trip := PackedVector2Array(); var a := Vector2(90, 330); var b := Vector2(180, 440); var c := Vector2(330, 400); var e := Vector2(424, 300)
		for i in 41: trip.append(a.bezier_interpolate(b, c, e, i / 40.0))
		for i in range(0, 40, 2): draw_line(trip[i], trip[i + 1], Color(1, 0.96, 0.8), 3.5, true)
		for s in [-1, 1]: draw_line(e + Vector2(-9, -9 * s), e + Vector2(9, 9 * s), Color(0.9, 0.12, 0.1), 5, true)
		# sea serpents
		for at in [Vector2(120, 270), Vector2(690, 390), Vector2(420, 175)]:
			for k in 3: draw_arc(at + Vector2(k * 17, 0), 7.0 - k, PI, TAU, 12, Color(0.55, 0.9, 0.62), 5.0 - k, true)
			draw_circle(at + Vector2(-13, -11), 5.5, Color(0.55, 0.9, 0.62)); draw_line(at + Vector2(-8, 0), at + Vector2(-11, -10), Color(0.55, 0.9, 0.62), 4.5, true)
			draw_circle(at + Vector2(-15, -12), 1.5, Color(0.05, 0.1, 0.15))
			for k in 4: draw_line(at + Vector2(-14 + k * 14, 4), at + Vector2(-5 + k * 14, 4), Color(1, 1, 1, 0.6), 1.5, true)
		# compass
		var o := Vector2(505, 395)
		for i in 8:
			var r := 24.0 if i % 2 == 0 else 13.0; var d := Vector2.UP.rotated(i * PI / 4); var n := d.orthogonal() * 4
			draw_colored_polygon([o + d * r, o + n, o - n], Color(1, 0.9, 0.6) if i else Color(1, 0.3, 0.2))
		draw_arc(o, 17, 0, TAU, 32, Color(1, 0.9, 0.6, 0.8), 1.5, true)
	var marks := [["LOST SOCKS", 90, 222, 20, true, 0.0], ["SEA OF", 100, 200, 14, true, 0.0], ["NICE HOUSES", 245, 105, 17, false, 0.08], ["SNACKS", 330, 330, 18, false, 0.5], ["BIG NAPS", 560, 230, 19, false, 0.0], ["GRANDMAS", 770, 130, 24, false, -0.05], ["MIND THE DOG", 905, 385, 13, false, 0.0], ["OCEAN OF ALIBIS", 465, 260, 13, true, 0.0], ["BRR", 512, 488, 20, true, 0.0]]
func _init(): run()
func run():
	var v := SubViewport.new(); v.size = Vector2i(1024, 512); v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(v); v.add_child(Ink.new())
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	var im := v.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.save_png("res://shared/items/world.png"); quit()
