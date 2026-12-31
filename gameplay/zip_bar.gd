class_name ZipBar
extends CanvasLayer
## Keeping your balance on the zipline: a strip of paper with a green part, and a little burglar on a coat hanger who slides along it.
## The key that helps lights up. By one hand, it shows how often that key still has to be pressed.

const WIDE := 400.0
const HIGH := 34.0
const KEY := 40.0
const STAYS := 1.1
const LEFT := "A"
const RIGHT := "D"

var balance: ZipBalance
## The key held down now: -1, 0 or 1.
var steer := 0.0
var is_running := false

var _face := Control.new()
var _shown := 0.0
var _at := 0.0
var _time := 0.0
var _left := INF


func _ready() -> void:
	layer = 2
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.modulate.a = 0.0
	_face.draw.connect(_draw_all)
	add_child(_face)
	_face.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_face.position += Vector2(0, -152)


## The ride is over: stamps what it was like on the paper.
func finish(is_perfect: bool) -> void:
	if _left < INF:
		return
	_left = STAYS
	var words := "SPLAT" if balance.has_fallen else ("PERFECT RIDE" if is_perfect else "PHEW!")
	var stamp := InkStamp.new(words, UiLook.LEAF if not balance.has_fallen else UiLook.BLOOD, 30, -0.06)
	stamp.position = -stamp.size / 2.0
	_face.add_child(stamp)
	stamp.slam()


func _process(delta: float) -> void:
	_time += delta
	_left -= delta
	_shown = move_toward(_shown, 1.0 if is_running and _left > 0.0 else 0.0, delta * 5.0)
	_at = lerpf(_at, balance.tip, 1.0 - exp(-18.0 * delta))
	_face.modulate.a = _shown
	_face.scale = Vector2.ONE * lerpf(0.85, 1.0, smoothstep(0.0, 1.0, _shown))
	_face.queue_redraw()


func _draw_all() -> void:
	var half := WIDE / 2.0
	_face.draw_style_box(UiLook.paper("note"), Rect2(-half - KEY - 34, -36, WIDE + 2.0 * KEY + 68, 72))
	var help := -signf(balance.tip) if absf(balance.tip) > 0.2 or balance.is_hanging() else 0.0
	for side: float in [-1.0, 1.0]:
		_key(Vector2(side * (half + KEY / 2.0 + 14.0), 0), LEFT if side < 0.0 else RIGHT, help == side, steer == side)
	if balance.is_hanging():
		_draw_grasp(LEFT if help < 0.0 else RIGHT)
		return
	var strip := Rect2(-half, -HIGH / 2.0, WIDE, HIGH)
	_box(strip.grow(2.5), UiLook.INK, 9)
	_box(strip, Color("d9785f"), 7)
	var middle := Rect2(-half * 0.78, -HIGH / 2.0, WIDE * 0.78, HIGH)
	_box(middle, Color("f0c95f"), 0)
	var green := Rect2(-half * ZipBalance.GREEN, -HIGH / 2.0, WIDE * ZipBalance.GREEN, HIGH)
	_box(green.grow_individual(2, 0, 2, 0), UiLook.INK, 0)
	_box(green, Color("4fbf6d"), 0)
	_face.draw_line(Vector2(0, -HIGH / 2.0 + 5), Vector2(0, HIGH / 2.0 - 5), Color("b9f08a"), 4.0, true)
	if balance.gust != 0.0:
		_draw_wind(balance.gust)
	_draw_burglar(Vector2(_at * (half - 12.0), -HIGH / 2.0 - 6.0), -_at * 0.7)


## Three curls of wind that run the way it blows.
func _draw_wind(way: float) -> void:
	for i in 3:
		var run := fposmod(_time * 1.8 + i / 3.0, 1.0)
		var at := Vector2(-way * lerpf(WIDE * 0.42, WIDE * 0.08, run), -9.0 + 9.0 * i)
		var ink := Color(UiLook.CREAM, sin(run * PI))
		_face.draw_line(at, at + Vector2(way * 34.0, 0), ink, 3.5, true)
		_face.draw_arc(at + Vector2(way * 34.0, -5.0), 5.0, PI / 2.0, PI / 2.0 - way * 4.0, 12, ink, 3.5, true)


## Hangs from the edge of the strip by a hook, and swings.
func _draw_burglar(hook: Vector2, turn: float) -> void:
	_face.draw_set_transform(hook, turn)
	for pass_: Array in [[UiLook.INK, 3.0], [Color.WHITE, 0.0]]:
		var grow: float = pass_[1]
		var is_edge := grow > 0.0
		_face.draw_line(Vector2(-11, 11), Vector2(-9, 26), pass_[0] if is_edge else Color("d99a2b"), 5.0 + 2.0 * grow, true)
		_face.draw_line(Vector2(11, 11), Vector2(9, 26), pass_[0] if is_edge else Color("d99a2b"), 5.0 + 2.0 * grow, true)
		_face.draw_line(Vector2(-5, 38), Vector2(-7, 48), pass_[0] if is_edge else Color("33406e"), 6.0 + 2.0 * grow, true)
		_face.draw_line(Vector2(5, 38), Vector2(7, 48), pass_[0] if is_edge else Color("33406e"), 6.0 + 2.0 * grow, true)
		_box(Rect2(-9, 24, 18, 17).grow(grow), pass_[0] if is_edge else Color("fffaf0"), 6)
		_face.draw_circle(Vector2(0, 18), 9.5 + grow, pass_[0] if is_edge else Color("f3c9a8"), true, -1.0, true)
	for y: float in [28.0, 35.0]:
		_face.draw_line(Vector2(-8.5, y), Vector2(8.5, y), Color("33406e"), 3.4)
	_box(Rect2(-9, 14.5, 18, 6), UiLook.INK, 3)
	_box(Rect2(-9.5, 7, 19, 6.5), Color("33406e"), 4)
	_face.draw_polyline(PackedVector2Array([Vector2(-14, 11), Vector2(0, 2), Vector2(14, 11), Vector2(-14, 11)]), UiLook.INK, 6.0, true)
	_face.draw_polyline(PackedVector2Array([Vector2(-14, 11), Vector2(0, 2), Vector2(14, 11), Vector2(-14, 11)]), Color("d8a463"), 2.6, true)
	_face.draw_circle(Vector2(0, -2), 5.5, UiLook.INK, true, -1.0, true)
	_face.draw_circle(Vector2(0, -2), 3.0, Color("e0b04a"), true, -1.0, true)
	_face.draw_set_transform(Vector2.ZERO)


## One hand slipped. Three quick presses, and a line that gets shorter.
func _draw_grasp(key: String) -> void:
	var font := UiLook.heading()
	_face.draw_string(font, Vector2(-WIDE / 2.0, 0), "One hand! Quick:", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, UiLook.BLOOD)
	for i in ZipBalance.PRESSES:
		_key(Vector2(62.0 + i * 52.0, -6.0), key, i == balance.presses, i < balance.presses)
	var left := clampf(balance.grasp / ZipBalance.GRASP_SECONDS, 0.0, 1.0)
	_box(Rect2(-WIDE / 2.0, 10, 200, 11), UiLook.INK, 5)
	_box(Rect2(-WIDE / 2.0 + 2, 12, 196.0 * left, 7), UiLook.CORAL, 3)


## A key cap. It glows when it helps, and is pressed in when it is down.
func _key(middle: Vector2, words: String, is_wanted: bool, is_down: bool) -> void:
	var pulse := 0.5 + 0.5 * sin(_time * 14.0)
	var push := 4.0 if is_down else 0.0
	var cap := Rect2(middle - Vector2.ONE * KEY / 2.0 + Vector2(0, push - 2.0), Vector2(KEY, KEY - 3.0))
	if is_wanted and not is_down:
		_box(cap.grow(5.0 + 2.0 * pulse), Color(UiLook.SUN, 0.75), 11)
	_box(Rect2(cap.position + Vector2(0, 5.0 - push), cap.size).grow(2.0), UiLook.INK, 8)
	_box(cap.grow(2.0), UiLook.INK, 8)
	_box(cap, UiLook.MINT if is_down else (UiLook.SUN if is_wanted else Color("fffdf4")), 6)
	_face.draw_string(UiLook.heading(), cap.position + Vector2(0, 27), words, HORIZONTAL_ALIGNMENT_CENTER, KEY, 21, UiLook.INK)


func _box(rect: Rect2, color: Color, corner: int) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(corner)
	box.anti_aliasing_size = 0.8
	_face.draw_style_box(box, rect)
