class_name PauseMenu
extends CanvasLayer
## Opens with Esc on the street and in a job. The game keeps running, because friends may be playing.

signal resumed

var is_open := false

var _player: Player
var _mouse_before := Input.MOUSE_MODE_CAPTURED


func _init(player: Player, can_leave_job := false) -> void:
	_player = player
	layer = 5
	hide()
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.029, 0.027, 0.6)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 300
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var title := Label.new()
	title.text = "Taking a breather"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.86, 0.689, 0.384))
	box.add_child(title)
	if Net.is_online:
		var note := Label.new()
		note.text = "Your friends keep playing!"
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(note)
	_button(box, "Keep going", close)
	if can_leave_job and Net.is_host():
		_button(box, "Give up this job (no pay)", Net.go_to_street)
	_button(box, "Main menu", func(): Net.quit_to_menu())


func open() -> void:
	is_open = true
	_mouse_before = Input.mouse_mode
	_player.can_act = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	show()


## Whoever opened it decides on "resumed" whether the player may move again.
func close() -> void:
	is_open = false
	hide()
	Input.mouse_mode = _mouse_before
	resumed.emit()


func toggle() -> void:
	if is_open:
		close()
	else:
		open()


func _button(box: Control, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 48
	button.pressed.connect(action)
	box.add_child(button)
