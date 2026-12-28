class_name HeatMeter
extends PanelContainer
## Gut feeling: how close the thing in your hands is to where it belongs. Never the exact spot.

const STEPS := [[1.3, "HOT!", UiLook.CORAL], [2.8, "Warm", UiLook.SUN], [5.0, "Chilly", UiLook.SKY], [INF, "Cold", Color("c3cdf2")]]

var _words := UiLook.ink_label("", 17)
var _look := UiLook.paper("tag")
var _glass := Control.new()
var _step := -1


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_look.edge = UiLook.INK
	_look.content_margin_left = 10
	add_theme_stylebox_override("panel", _look)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	add_child(row)
	_glass.custom_minimum_size = Vector2(15, 28)
	_glass.draw.connect(_draw_glass)
	row.add_child(_glass)
	row.add_child(_words)
	hide()


func feel(distance: float) -> void:
	var step := 0
	while distance > STEPS[step][0]:
		step += 1
	show()
	if step == _step:
		return
	_step = step
	_words.text = STEPS[step][1]
	_look.color = STEPS[step][2]
	_glass.queue_redraw()
	reset_size()
	UiLook.pop(self, 0.22)


func stop() -> void:
	_step = -1
	hide()


## A thermometer. The warmer, the higher.
func _draw_glass() -> void:
	var foot := Vector2(7.5, 21.5)
	for layer: Array in [[UiLook.INK, 6.6, 9.0], [Color("fffdf4"), 4.6, 5.0]]:
		_glass.draw_line(Vector2(7.5, 5), foot, layer[0], layer[2], true)
		_glass.draw_circle(Vector2(7.5, 5), layer[2] / 2.0, layer[0], true, -1.0, true)
		_glass.draw_circle(foot, layer[1], layer[0], true, -1.0, true)
	_glass.draw_circle(foot, 3.4, UiLook.BLOOD, true, -1.0, true)
	_glass.draw_line(foot, Vector2(7.5, 5.0 + 4.6 * maxi(0, _step)), UiLook.BLOOD, 2.6, true)
