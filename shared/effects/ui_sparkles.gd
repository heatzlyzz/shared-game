class_name UiSparkles
extends Control
## Twinkling four-pointed stars around whatever it is a child of, for perfect results.

const COUNT := 7

var _stars: Array[Vector4] = [] # x, y (0 to 1), size, start time
var _time := 0.0
var _tint := Color(1, 0.93, 0.6)


func _init(tint := Color(1, 0.93, 0.6), wait := 0.0) -> void:
	_tint = tint
	_time = -wait
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for i in COUNT:
		# Mostly at the ends, so the words stay readable.
		var side := randf_range(-0.06, 0.1) if i % 2 == 0 else randf_range(0.9, 1.06)
		_stars.append(Vector4(side, randf_range(-0.1, 1.1), randf_range(5.0, 10.0), i * 0.13 + randf() * 0.1))


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for star in _stars:
		var age := _time - star.w
		if age < 0.0:
			continue
		# One bright pop, then a calm twinkle now and then.
		var pop := sin(clampf(age / 0.7, 0.0, 1.0) * PI) * 1.3
		var twinkle := pow(maxf(0.0, sin(age * 1.7 + star.w * 40.0)), 6.0) * 0.6 * smoothstep(0.7, 1.4, age)
		var reach := star.z * maxf(pop, twinkle)
		if reach > 0.4:
			_draw_star(Vector2(star.x, star.y) * size, reach, 0.3 * sin(star.w * 90.0) + age * 0.15)


func _draw_star(at: Vector2, reach: float, turn: float) -> void:
	var points := PackedVector2Array()
	for i in 8:
		points.append(at + Vector2.from_angle(turn + i * PI / 4.0) * (reach if i % 2 == 0 else reach * 0.28))
	draw_circle(at, reach * 0.7, Color(_tint, 0.14), true, -1.0, true)
	draw_colored_polygon(points, _tint)
	draw_circle(at, reach * 0.24, Color.WHITE, true, -1.0, true)
