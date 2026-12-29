class_name SkillBoard
extends Control
## The skills as a plan in chalk on blue paper: five columns of six stickers, joined by lines. Only draws; SkillTree does the rest.
## Everything is placed on a sheet of 868 by 648.

const SHEET := Vector2(868, 648)
const COLUMN := 164.0
const PITCH := 168.0
const ASIDE := 41.0
const ROWS: Array[float] = [166.0, 277.0, 388.0, 522.0]
const RADIUS := 29.0
const BIG_RADIUS := 41.0
const LEARN_SECONDS := 1.3
const CHALK := Color("dfe9f7")
const BLUE := Color("1f4272")
const DULL := Color("7f9cc4")

## The skill under the mouse, or "".
var hovered := ""

var _back := Control.new()
var _glows := Control.new()
var _front := Control.new()
var _glow_picture := GradientTexture2D.new()
var _fade_picture := GradientTexture2D.new()
var _plate := StyleBoxFlat.new()
var _spots := {}
var _lit := {}
var _near := {}
var _big := {}
## Skill -> seconds since it was learned, and branch -> seconds since all of it was.
var _fresh := {}
var _mastered := {}
var _time := 0.0


func _init() -> void:
	custom_minimum_size = SHEET
	size = SHEET
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow_picture.fill = GradientTexture2D.FILL_RADIAL
	_glow_picture.fill_from = Vector2(0.5, 0.5)
	_glow_picture.fill_to = Vector2(1.0, 0.5)
	_glow_picture.width = 128
	_glow_picture.height = 128
	_glow_picture.gradient = _gradient([0.0, 0.3, 0.62, 1.0], [0.8, 0.34, 0.09, 0.0])
	_fade_picture.fill_to = Vector2(0, 1)
	_fade_picture.gradient = _gradient([0.0, 0.14, 0.5, 1.0], [0.0, 0.24, 0.09, 0.0])
	_plate.set_corner_radius_all(7)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glows.material = add
	for layer: Control in [_back, _glows, _front]:
		layer.size = SHEET
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(layer)
	_back.draw.connect(_draw_back)
	_glows.draw.connect(_draw_glows)
	_front.draw.connect(_draw_front)
	var column := 0
	for branch: String in Skills.BRANCHES:
		var place := 0
		for id: String in Skills.in_branch(branch):
			var x := middle_of(column)
			if place in [1, 3]:
				x -= ASIDE
			elif place in [2, 4]:
				x += ASIDE
			_spots[id] = Vector2(x, ROWS[[0, 1, 1, 2, 2, 3][place]])
			_big[id] = place == 5
			_lit[id] = 1.0 if Skills.has(id) else 0.0
			_near[id] = 0.0
			place += 1
		column += 1


static func _gradient(at: Array, strength: Array) -> Gradient:
	var made := Gradient.new()
	made.offsets = PackedFloat32Array(at)
	made.colors = PackedColorArray(strength.map(func(alpha): return Color(1, 1, 1, alpha)))
	return made


static func middle_of(column: int) -> float:
	return SHEET.x / 2.0 + (column - 2) * PITCH


static func color_of(id: String) -> Color:
	return Skills.BRANCHES[Skills.ALL[id]["branch"]]["color"]


func spot(id: String) -> Vector2:
	return _spots[id]


func radius(id: String) -> float:
	return BIG_RADIUS if _big[id] else RADIUS


func celebrate(id: String) -> void:
	_fresh[id] = 0.0
	var branch: String = Skills.ALL[id]["branch"]
	if Skills.is_mastered(branch):
		_mastered[branch] = 0.0


func _process(delta: float) -> void:
	_time += delta
	for id: String in _spots:
		_lit[id] = move_toward(_lit[id], 1.0 if Skills.has(id) else 0.0, delta * 2.6)
		_near[id] = lerpf(_near[id], 1.0 if hovered == id else 0.0, 1.0 - exp(-14.0 * delta))
	for list: Dictionary in [_fresh, _mastered]:
		for id: String in list.keys():
			list[id] += delta
			if list[id] > (LEARN_SECONDS if list == _fresh else 2.6):
				list.erase(id)
	_glows.queue_redraw()
	_front.queue_redraw()


## Every column has a number, like the steps of a plan, and a chalk line towards the next.
func _draw_back() -> void:
	for column in 4:
		var x := (middle_of(column) + middle_of(column + 1)) / 2.0
		for i in 27:
			_back.draw_line(Vector2(x + 1.5 * sin(i * 1.3), 34 + i * 22.0), Vector2(x + 1.5 * sin(i * 1.3 + 0.5), 44 + i * 22.0), Color(CHALK, 0.22), 2.0, true)


func _draw_glows() -> void:
	var column := 0
	for branch: String in Skills.BRANCHES:
		var color: Color = Skills.BRANCHES[branch]["color"]
		var known := Skills.in_branch(branch).filter(Skills.has).size() / 6.0
		_shine(Vector2(middle_of(column), 52), 62.0, Color(color, 0.05 + 0.2 * known))
		if _mastered.has(branch):
			var part: float = _mastered[branch] / 2.6
			for i in 5:
				_shine(Vector2(middle_of(column), lerpf(620.0, 52.0, clampf(part * 1.8 - i * 0.06, 0.0, 1.0))), 110.0 - i * 14.0, Color(color, 0.8 * (1.0 - part)))
		column += 1
	for id: String in _spots:
		var color := color_of(id)
		var reach := radius(id)
		if _lit[id] > 0.0:
			_shine(_spots[id], reach * (2.15 + 0.1 * sin(_time * 1.8 + _spots[id].x)), Color(color, 0.22 * _lit[id]))
		elif Skills.can_learn(id):
			_shine(_spots[id], reach * 2.1, Color(color, 0.16 + 0.1 * sin(_time * 3.6)))
		if _near[id] > 0.01:
			_shine(_spots[id], reach * 2.0, Color(1, 1, 1, 0.2 * _near[id]))
		if _fresh.has(id):
			var part: float = _fresh[id] / LEARN_SECONDS
			_shine(_spots[id], reach * lerpf(2.0, 5.0, sqrt(part)), Color(color.lightened(0.4), 1.0 - part))


func _shine(at: Vector2, reach: float, color: Color) -> void:
	_glows.draw_texture_rect(_glow_picture, Rect2(at - Vector2.ONE * reach, Vector2.ONE * reach * 2.0), false, color)


func _draw_front() -> void:
	var column := 0
	for branch: String in Skills.BRANCHES:
		_draw_header(branch, middle_of(column))
		column += 1
	for id: String in _spots:
		for before: String in Skills.ALL[id]["needs"]:
			_draw_link(before, id)
	for id: String in _spots:
		_draw_node(id)
	for id: String in _fresh:
		_draw_sparks(id)
	column = 0
	for branch: String in Skills.BRANCHES:
		if _mastered.has(branch):
			_draw_mastered(branch, middle_of(column), _mastered[branch])
		column += 1


## The sign of the branch, its name, and a dot for every skill.
func _draw_header(branch: String, x: float) -> void:
	var color: Color = Skills.BRANCHES[branch]["color"]
	var ids := Skills.in_branch(branch)
	var is_done := Skills.is_mastered(branch)
	SkillIcon.draw(_front, branch, Vector2(x, 50), 44.0, color, BLUE)
	_text(Skills.BRANCHES[branch]["name"], Vector2(x, 96), 21, UiLook.SUN if is_done else UiLook.CREAM, 160.0)
	for i in ids.size():
		var at := Vector2(x + (i - 2.5) * 15.0, 111)
		_front.draw_circle(at, 5.4, UiLook.INK, true, -1.0, true)
		_front.draw_circle(at, 3.8, color if i < ids.filter(Skills.has).size() else Color("42689c"), true, -1.0, true)


func _draw_link(from_id: String, to_id: String) -> void:
	var from: Vector2 = _spots[from_id]
	var to: Vector2 = _spots[to_id]
	var way := (to - from).normalized()
	from += way * (radius(from_id) - 2.0)
	to -= way * (radius(to_id) - 2.0)
	var color := color_of(to_id)
	var flow := minf(_lit[from_id], _lit[to_id])
	# Drawn by hand, so never quite straight.
	var bend := (from + to) / 2.0 + way.orthogonal() * 4.0
	_front.draw_polyline(PackedVector2Array([from, from.lerp(bend, 0.6), bend, to.lerp(bend, 0.6), to]), Color(CHALK, 0.38), 3.0, true)
	if Skills.has(from_id) and flow < 1.0:
		# A path that is open: dashes wander along it.
		var length := from.distance_to(to)
		for i in ceili(length / 12.0) + 1:
			var a := clampf((i - 1.0 + fposmod(_time * 1.2, 1.0)) * 12.0, 0.0, length)
			var b := clampf(a + 5.0, 0.0, length)
			if b > a:
				_front.draw_line(from + way * a, from + way * b, Color(color, 0.85), 3.4, true)
	if flow > 0.0:
		var end := from.lerp(to, flow)
		_front.draw_line(from, end, UiLook.INK, 8.5, true)
		_front.draw_line(from, end, color, 4.6, true)
		var part := fposmod(_time * 0.55 + from.x * 0.013, 1.0)
		_front.draw_circle(from.lerp(end, part), 3.2, Color(1, 1, 1, sin(part * PI)), true, -1.0, true)


func _draw_node(id: String) -> void:
	var at: Vector2 = _spots[id]
	var color := color_of(id)
	var lit: float = _lit[id]
	var is_open := Skills.is_reachable(id)
	var can_learn := Skills.can_learn(id)
	var wide: float = radius(id) * (1.0 + 0.09 * _near[id])
	if _fresh.has(id):
		wide *= 1.0 + 0.3 * exp(-_fresh[id] * 5.0) * cos(_fresh[id] * 20.0)
	if can_learn:
		var beat := fposmod(_time * 0.7, 1.0)
		_outline(at, wide * (1.02 + 0.42 * beat), Color(color, 0.9 * (1.0 - beat)), 2.6)
	var edge := color if is_open else DULL
	if is_open and not can_learn:
		edge = color.lerp(DULL, 0.45)
	edge = edge.lerp(UiLook.CREAM, maxf(lit, 0.55 * _near[id]))
	var paper := Color("f3e6cb") if is_open else Color("37608f")
	var fill := paper.lerp(color, lit)
	if is_open:
		# A sticker with a white rim that casts a shadow.
		_cut(at + Vector2(1.5, 5), wide + 3.0, Color(0.03, 0.07, 0.16, 0.5))
		_cut(at, wide + 3.0, UiLook.INK)
		_cut(at, wide + 1.0, edge.lerp(Color.WHITE, lit))
		_cut(at, wide - 4.0, fill)
		_cut(at - Vector2(0, wide * 0.1), wide * 0.72, fill.lightened(0.16))
	else:
		# Only sketched so far.
		_cut(at, wide, fill)
		_outline(at, wide, edge, 2.2)
	if _big[id]:
		# The big ones wear a second frame with a star on every corner.
		_outline(at, wide + 7.5, edge if is_open else DULL, 2.2)
		for i in 6:
			var corner: Vector2 = at + Vector2.from_angle(PI / 6.0 + i * PI / 3.0) * (wide + 7.5)
			StarRow.star(_front, corner, 7.5, UiLook.INK)
			StarRow.star(_front, corner, 5.2, UiLook.SUN if lit > 0.5 else edge)
	var ink := UiLook.INK if lit > 0.5 else (UiLook.INK if is_open else Color("a9c0dd"))
	SkillIcon.draw(_front, id, at, wide * 1.02, ink, fill)
	if lit < 0.5:
		_draw_cost(id, at + Vector2(0.72, -0.72) * wide, can_learn, is_open)
	var words: PackedStringArray = _lines(Skills.ALL[id]["name"])
	var tone := UiLook.CREAM if is_open else Color("c3d3e8")
	if lit > 0.5:
		tone = color.lightened(0.45)
	var under := at + Vector2(0, radius(id) + (26.0 if _big[id] else 17.0))
	var letters := 15 if _big[id] else 13
	if not _big[id]:
		# A plate, so the lines do not run through the letters.
		var longest := 0.0
		for line in words:
			longest = maxf(longest, UiLook.heading().get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, letters).x)
		var middle: float = _spots[Skills.in_branch(Skills.ALL[id]["branch"])[0]].x
		var room := COLUMN / 2.0 - 8.0 - longest / 2.0
		under.x = clampf(under.x, middle - room, middle + room)
		_plate.bg_color = BLUE
		_front.draw_style_box(_plate, Rect2(under + Vector2(-longest / 2.0 - 5.0, -12), Vector2(longest + 10.0, words.size() * 14.0 + 3.0)))
	for i in words.size():
		_text(words[i], under + Vector2(0, i * 14.0), letters, tone, 150.0)


## What it costs, or a padlock while nothing leads there.
func _draw_cost(id: String, at: Vector2, can_learn: bool, is_open: bool) -> void:
	_front.draw_circle(at, 11.5, UiLook.INK, true, -1.0, true)
	if is_open:
		_front.draw_circle(at, 9.4, UiLook.SUN if can_learn else Color("b5c4da"), true, -1.0, true)
		_front.draw_string(UiLook.heading(), at + Vector2(-12, 5), str(Skills.ALL[id]["cost"]), HORIZONTAL_ALIGNMENT_CENTER, 24, 14, UiLook.INK)
	else:
		_front.draw_circle(at, 9.4, Color("55789f"), true, -1.0, true)
		_front.draw_arc(at + Vector2(0, -1.5), 3.0, PI, TAU, 10, Color("dbe5f2"), 1.8, true)
		_front.draw_rect(Rect2(at + Vector2(-4.2, -1.5), Vector2(8.4, 6.2)), Color("dbe5f2"))


func _draw_sparks(id: String) -> void:
	var part: float = _fresh[id] / LEARN_SECONDS
	var at: Vector2 = _spots[id]
	var color := color_of(id)
	_outline(at, radius(id) * lerpf(1.0, 2.9, sqrt(part)), Color(color.lightened(0.4), 1.0 - part), 5.0 * (1.0 - part) + 0.5)
	for i in 14:
		var way := Vector2.from_angle(i / 14.0 * TAU + 0.3) * radius(id) * lerpf(1.0, 2.4 + 0.5 * (i % 3), sqrt(part))
		StarRow.star(_front, at + way + Vector2(0, 40.0 * part * part), 7.5 * (1.0 - part) + 0.2, [UiLook.SUN, UiLook.CREAM, color][i % 3], part * 4.0)


## A ribbon across the column when all six are learned.
func _draw_mastered(branch: String, x: float, seconds: float) -> void:
	var show := smoothstep(0.0, 0.25, seconds) * (1.0 - smoothstep(2.1, 2.6, seconds))
	if show < 0.2:
		return
	var y := 332.0
	var half := 84.0 * show
	_front.draw_colored_polygon(PackedVector2Array([Vector2(x - half, y - 24), Vector2(x + half, y - 24), Vector2(x + half - 9, y), Vector2(x + half, y + 24), Vector2(x - half, y + 24), Vector2(x - half + 9, y)]), Color(UiLook.INK, show))
	_front.draw_rect(Rect2(x - half + 11, y - 19, maxf(0.0, half * 2.0 - 22.0), 38), Color(UiLook.SUN, show))
	if show > 0.8:
		_front.draw_string(UiLook.heading(), Vector2(x - 80, y - 2), Skills.BRANCHES[branch]["name"], HORIZONTAL_ALIGNMENT_CENTER, 160, 16, UiLook.INK)
		_front.draw_string(UiLook.heading(), Vector2(x - 80, y + 14), "mastered!", HORIZONTAL_ALIGNMENT_CENTER, 160, 15, UiLook.INK)
	for i in 18:
		var fall := seconds * (60.0 + 13.0 * (i % 5))
		StarRow.star(_front, Vector2(x - 74 + (i * 47) % 150, 130.0 + (i * 71) % 150 + fall), 6.0 * show + 0.1, [UiLook.SUN, UiLook.CREAM, Skills.BRANCHES[branch]["color"]][i % 3], seconds * 3.0 + i)


func _text(words: String, at: Vector2, font_size: int, color: Color, wide: float) -> void:
	var start := at - Vector2(wide / 2.0, 0)
	_front.draw_string_outline(UiLook.heading(), start, words, HORIZONTAL_ALIGNMENT_CENTER, wide, font_size, 6, UiLook.INK)
	_front.draw_string(UiLook.heading(), start, words, HORIZONTAL_ALIGNMENT_CENTER, wide, font_size, color)


## A name in one or two lines that are about as long as each other.
static func _lines(name: String) -> PackedStringArray:
	var words := name.split(" ")
	if words.size() == 1 or name.length() <= 8:
		return PackedStringArray([name])
	var best := PackedStringArray()
	for i in range(1, words.size()):
		var pair := PackedStringArray([" ".join(words.slice(0, i)), " ".join(words.slice(i))])
		if best.is_empty() or maxi(pair[0].length(), pair[1].length()) < maxi(best[0].length(), best[1].length()):
			best = pair
	return best


func _cut(at: Vector2, wide: float, color: Color) -> void:
	cut(_front, at, wide, color)


func _outline(at: Vector2, wide: float, color: Color, line: float) -> void:
	var points := cut_points(at, wide)
	points.append(points[0])
	points.append(points[1])
	_front.draw_polyline(points, color, line, true)


static func cut(on: CanvasItem, at: Vector2, wide: float, color: Color) -> void:
	var points := cut_points(at, wide)
	on.draw_colored_polygon(points, color)
	points.append(points[0])
	on.draw_polyline(points, color, 1.0, true)


## The outline of a sticker that was cut out by hand: nearly round.
static func cut_points(at: Vector2, wide: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 36:
		var angle := TAU * i / 36.0
		# Everything at the same place is cut in the same way.
		points.append(at + Vector2.from_angle(angle) * wide * (1.0 + 0.022 * sin(angle * 3.0 + at.x) + 0.02 * sin(angle * 5.0 + at.y)))
	return points
