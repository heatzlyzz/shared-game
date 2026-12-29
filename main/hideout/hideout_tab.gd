class_name HideoutTab
extends Button
## A strip of colored paper that sticks out from the left edge of the screen. The open one is pulled out further.

const PAINTS := [Color("e9b44c"), Color("e08a6d"), Color("8fbfa0"), Color("c98fae"), Color("86aecb"), Color("d9785f"), Color("a99bd0"), Color("b9a071"), Color("7fb3a6")]
const WIDE := 118.0
const HIGH := 50.0

var _icon: UiIcon
var _out := 0.0
var _paper := CutPaper.make(Color.WHITE)
var _title := ""


func _init(title: String, picture: String, number: int) -> void:
	_title = title
	theme_type_variation = "Ghost"
	toggle_mode = true
	focus_mode = Control.FOCUS_NONE
	size = Vector2(WIDE + 18.0, HIGH)
	custom_minimum_size = size
	tooltip_text = ""
	for look in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		add_theme_stylebox_override(look, StyleBoxEmpty.new())
	_paper.color = PAINTS[number % PAINTS.size()]
	_paper.edge = Color(_paper.color).darkened(0.55)
	_paper.edge_width = 1.8
	_paper.shadow = 5.0
	_paper.wobble = 1.2
	_icon = UiIcon.new(picture, 30)
	_icon.position = Vector2(10, 9)
	add_child(_icon)


func _process(delta: float) -> void:
	var goal := 18.0 if button_pressed else (8.0 if is_hovered() else 0.0)
	if absf(_out - goal) < 0.05:
		return
	_out = lerpf(_out, goal, 1.0 - exp(-16.0 * delta))
	_icon.position.x = 10.0 + _out
	queue_redraw()


func _draw() -> void:
	var paint: Color = _paper.color
	if button_pressed:
		_paper.color = Color("fffaf0")
	elif is_hovered():
		_paper.color = paint.lightened(0.2)
	draw_style_box(_paper, Rect2(-30, 0, WIDE + 30.0 + _out, HIGH))
	_paper.color = paint
	draw_string(UiLook.heading(), Vector2(46.0 + _out, HIGH / 2.0 + 6.0), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UiLook.INK)
