class_name HeatMeter
extends PanelContainer
## Gut feeling: how close the thing in your hands is to where it belongs. Never the exact spot.

const STEPS := [[1.3, "HOT!", UiLook.CORAL], [2.8, "Warm", UiLook.SUN], [5.0, "Chilly", UiLook.SKY], [INF, "Cold", Color("9aa5d6")]]

var _words := UiLook.label(17, UiLook.INK)
var _look := UiLook.panel(UiLook.SKY, 14, 3)
var _step := -1


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_look.content_margin_top = 2
	_look.content_margin_bottom = 2
	add_theme_stylebox_override("panel", _look)
	_words.add_theme_constant_override("outline_size", 0)
	add_child(_words)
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
	_look.bg_color = STEPS[step][2]
	UiLook.pop(self, 0.22)


func stop() -> void:
	_step = -1
	hide()
