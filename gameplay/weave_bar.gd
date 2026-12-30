class_name WeaveBar
extends Control
## A strip of paper with a green part. A baseball rolls along it while the bat comes: press the key while it is in the green.
## The middle of the green is perfect, and makes him spin around.

const SIZE := Vector2(460, 40)
const PERFECT := 0.34
## The green is wide at first, and gets smaller with every swing of a chase.
const WIDEST := 0.27
const SMALLEST := 0.15
const SHRINK := 0.035
const FIRST := 0.42
const LAST := 0.9
const STAYS := 0.45

enum Result { NONE, EARLY, GOOD, PERFECT, LATE }

var result := Result.NONE
## From 0 to 1.
var at := 0.0

var _from := 0.5
var _wide := 0.2
var _seconds := 1.0
var _is_running := false
var _stay := 0.0


func _init() -> void:
	size = SIZE
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()


static func width(swing: int) -> float:
	return maxf(SMALLEST, WIDEST - SHRINK * swing)


## "place" from 0 to 1 is where the green is, "seconds" how long the ball needs.
func start(place: float, wide: float, seconds: float) -> void:
	_wide = wide
	_from = lerpf(FIRST, LAST - wide, place)
	_seconds = seconds
	at = 0.0
	result = Result.NONE
	_is_running = true
	modulate.a = 1.0
	show()


func is_running() -> bool:
	return _is_running


## The key was pressed. There is only one try for each swing.
func press() -> Result:
	if not _is_running:
		return Result.NONE
	_is_running = false
	_stay = STAYS
	var off := absf(at - _from - _wide / 2.0) / (_wide / 2.0)
	if off <= 1.0:
		result = Result.PERFECT if off < PERFECT else Result.GOOD
	else:
		result = Result.EARLY if at < _from else Result.LATE
	queue_redraw()
	return result


func stop() -> void:
	_is_running = false
	_stay = 0.0
	hide()


func _process(delta: float) -> void:
	if _is_running:
		at += delta / _seconds
		if at >= 1.0:
			at = 1.0
			_is_running = false
			_stay = STAYS
			result = Result.LATE
	elif visible:
		_stay -= delta / maxf(0.05, Engine.time_scale)
		modulate.a = clampf(_stay * 5.0, 0.0, 1.0)
		if _stay <= 0.0:
			hide()
	queue_redraw()


func _draw() -> void:
	draw_style_box(UiLook.paper("note"), Rect2(-12, -9, SIZE.x + 24, SIZE.y + 18))
	var strip := Rect2(0, 5, SIZE.x, SIZE.y - 10)
	_box(strip.grow(2.5), UiLook.INK, 9)
	_box(strip, Color("d9785f") if result in [Result.EARLY, Result.LATE] else Color("e9cfa4"), 7)
	var green := Rect2(_from * SIZE.x, 5, _wide * SIZE.x, SIZE.y - 10)
	_box(green.grow(2.0), UiLook.INK, 5)
	_box(green, Color("4fbf6d"), 4)
	var best := Rect2(green.position.x + green.size.x * (1.0 - PERFECT) / 2.0, 5, green.size.x * PERFECT, SIZE.y - 10)
	_box(best, Color("b9f08a"), 2)
	_ball(Vector2(clampf(at, 0.0, 1.0) * SIZE.x, SIZE.y / 2.0))


func _ball(middle: Vector2) -> void:
	var turn := at * 9.0
	draw_circle(middle, 18.5, UiLook.INK, true, -1.0, true)
	draw_circle(middle, 15.5, Color("fffaf0"), true, -1.0, true)
	for side: float in [0.0, PI]: # the red stitches
		var out := Vector2.from_angle(turn + side) * 18.0
		draw_arc(middle + out, 11.0, turn + side + PI - 0.95, turn + side + PI + 0.95, 14, Color("d8503f"), 2.4, true)


func _box(rect: Rect2, color: Color, corner: int) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(corner)
	box.anti_aliasing_size = 0.8
	draw_style_box(box, rect)
