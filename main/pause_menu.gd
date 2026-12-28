class_name PauseMenu
extends CanvasLayer
## Opens with Esc on the street and in a job. The game keeps running, because friends may be playing.

signal resumed

var is_open := false

var _player: Player
var _mouse_before := Input.MOUSE_MODE_CAPTURED
var _panel := PanelContainer.new()


func _init(player: Player, can_leave_job := false) -> void:
	_player = player
	layer = 5
	add_to_group("covers_toasts")
	hide()
	var shade := ColorRect.new()
	shade.color = Color(UiLook.INK, 0.65)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 26, 4))
	center.add_child(_panel)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 30)
	_panel.add_child(columns)
	var box := _column(columns, "Taking a breather", 300)
	if Net.is_online:
		var note := UiLook.label(15, UiLook.PINK)
		note.text = "Your friends keep playing!"
		box.add_child(note)
	_button(box, "Keep going", close, "Gold")
	if can_leave_job and Net.is_host():
		_button(box, "Give up this job (no pay)", Net.go_to_street)
	_button(box, "Main menu", func(): Net.quit_to_menu())
	var help := _column(columns, "Keys and settings", 330)
	help.add_child(ControlsList.new(15))
	help.add_child(HSeparator.new())
	help.add_child(SettingsBox.new())


func open() -> void:
	is_open = true
	_mouse_before = Input.mouse_mode
	_player.can_act = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	show()
	UiLook.pop(_panel)


## Whoever opened it decides on "resumed" whether the player may move again.
func close() -> void:
	is_open = false
	hide()
	Career.save()
	Input.mouse_mode = _mouse_before
	resumed.emit()


func toggle() -> void:
	if is_open:
		close()
	else:
		open()


func _column(parent: Control, title: String, wide: float) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = wide
	box.add_theme_constant_override("separation", 11)
	parent.add_child(box)
	var heading := UiLook.label(27, UiLook.SUN)
	heading.text = title
	box.add_child(heading)
	return box


func _button(box: Control, text: String, action: Callable, style := "") -> void:
	var button := Button.new()
	button.theme_type_variation = style
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 48
	button.pressed.connect(action)
	box.add_child(button)
