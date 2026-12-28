class_name SettingsBox
extends VBoxContainer
## Volume, mouse speed and full screen. Used by the start menu and the pause menu.


func _init() -> void:
	add_theme_constant_override("separation", 6)
	for bus: String in Career.volumes:
		_slider(bus, 0.0, 1.0, Career.volumes[bus], func(value): Settings.set_volume(bus, value))
	_slider("Mouse", 0.3, 2.5, Career.mouse_speed, func(value): Career.mouse_speed = value)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	add_child(row)
	row.add_child(_name("Screen"))
	var full := Button.new()
	full.toggle_mode = true
	full.button_pressed = Career.is_fullscreen
	full.theme_type_variation = "SmallTab"
	full.focus_mode = Control.FOCUS_NONE
	full.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	full.text = "Full screen" if Career.is_fullscreen else "Window"
	full.toggled.connect(func(is_on):
		Settings.set_fullscreen(is_on)
		full.text = "Full screen" if is_on else "Window"
		Career.save())
	row.add_child(full)
	var fancy := Button.new()
	fancy.name = "Fancy"
	fancy.toggle_mode = true
	fancy.button_pressed = Career.is_fancy
	fancy.theme_type_variation = "SmallTab"
	fancy.focus_mode = Control.FOCUS_NONE
	fancy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fancy.text = "Fancy" if Career.is_fancy else "Fast"
	fancy.tooltip_text = "Fancy has reflections and light in the air. Fast is for slower computers."
	fancy.toggled.connect(func(is_on):
		Settings.set_fancy(is_on)
		fancy.text = "Fancy" if is_on else "Fast"
		Career.save())
	row.add_child(fancy)


func _slider(title: String, least: float, most: float, value: float, change: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	add_child(row)
	row.add_child(_name(title))
	var slider := HSlider.new()
	slider.min_value = least
	slider.max_value = most
	slider.step = 0.05
	slider.value = value
	slider.focus_mode = Control.FOCUS_NONE
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(change)
	slider.drag_ended.connect(func(_changed): Career.save())
	row.add_child(slider)


func _name(title: String) -> Label:
	var label := UiLook.label(15, UiLook.CREAM, false)
	label.text = title
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.custom_minimum_size.x = 70
	return label
