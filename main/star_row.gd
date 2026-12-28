class_name StarRow
extends Control
## Three stars that pop in one after the other. Each one is for something else, written below it.

const POINTS := 5

var earned: Array[bool] = [false, false, false]
var words: Array[String] = ["", "", ""]
var radius := 27.0
var gap := 142.0

var _shown := 0.0


func _init(which: Array[bool], labels: Array[String]) -> void:
	earned = which
	words = labels
	custom_minimum_size = Vector2(gap * 3, radius * 2 + 34)


func _process(delta: float) -> void:
	if _shown < 4.0:
		_shown += delta * 2.2
		queue_redraw()


func _draw() -> void:
	for i in earned.size():
		var middle := Vector2(size.x / 2.0 + (i - 1) * gap, radius + (0.0 if i == 1 else 6.0))
		var pop := clampf(_shown - i * 0.8, 0.0, 1.0)
		var turn := (i - 1) * 0.12
		if earned[i]:
			star(self, middle + Vector2(1, 4), radius, Color(0.05, 0.03, 0.1, 0.35), turn)
		star(self, middle, radius, UiLook.INK if earned[i] else Color(UiLook.FADED, 0.8), turn)
		star(self, middle, radius * 0.82, Color("e9cf9f") if not earned[i] else Color("fffaf0"), turn)
		if earned[i] and pop > 0.0:
			# overshoots a little, then settles
			var big := 1.0 + 0.45 * sin(pop * PI) if pop < 1.0 else 1.0
			star(self, middle, radius * 0.82 * big * minf(1.0, pop * 3.0), UiLook.SUN, (i - 1) * 0.12)
			star(self, middle + Vector2(-2, -3), radius * 0.45 * big * minf(1.0, pop * 3.0), Color("ffe08a"), (i - 1) * 0.12)
		var font := UiLook.heading()
		var color := UiLook.INK if earned[i] else Color("7a5a35")
		draw_string(font, Vector2(middle.x - gap / 2.0, radius * 2 + 28), words[i], HORIZONTAL_ALIGNMENT_CENTER, gap, 14, color)


## A chubby star with rounded points.
static func star(on: CanvasItem, middle: Vector2, big: float, color: Color, turn := 0.0) -> void:
	if big < 1.0:
		return
	var points := PackedVector2Array()
	for i in 60:
		var angle := i / 60.0 * TAU
		var wave := absf(fposmod(angle * POINTS / TAU, 1.0) - 0.5) * 2.0
		var far := lerpf(0.56, 1.0, smoothstep(0.0, 1.0, wave))
		points.append(middle + Vector2.from_angle(angle - PI / 2.0 + turn) * big * far)
	on.draw_colored_polygon(points, color)
