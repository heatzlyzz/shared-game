class_name SettingsBox
extends VBoxContainer
## Volume, mouse speed and full screen, for on paper. Used by the start menu and the pause menu.

const PICTURES := {"Music": "music", "Sounds": "sound", "Mouse": "mouse"}


func _init(space := 7) -> void:
	add_theme_constant_override("separation", space)
	for bus: String in ["Music", "Sounds"]:
		_slider(bus, 0.0, 1.0, Career.volumes[bus], func(value): Settings.set_volume(bus, value))
	_slider("Mouse", 0.3, 2.5, Career.mouse_speed, func(value): Career.mouse_speed = value)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	add_child(row)
	var full := _switch(row, "screen", Career.is_fullscreen)
	full.text = "Full screen" if Career.is_fullscreen else "Window"
	full.toggled.connect(func(is_on):
		Settings.set_fullscreen(is_on)
		full.text = "Full screen" if is_on else "Window"
		Career.save())
	var fancy := _switch(row, "spark", Career.is_fancy)
	fancy.name = "Fancy"
	fancy.text = "Fancy" if Career.is_fancy else "Fast"
	fancy.tooltip_text = "Fancy has reflections and light in the air. Fast is for slower computers."
	fancy.toggled.connect(func(is_on):
		Settings.set_fancy(is_on)
		fancy.text = "Fancy" if is_on else "Fast"
		Career.save())
	var scares := _switch(row, "ghost", Career.has_scares)
	scares.name = "Scares"
	scares.text = "Scares" if Career.has_scares else "No scares"
	scares.tooltip_text = "Without scares nothing jumps at you, and nobody whispers in the dark."
	scares.toggled.connect(func(is_on):
		Career.has_scares = is_on
		scares.text = "Scares" if is_on else "No scares"
		Career.save())
	var pages := HBoxContainer.new()
	pages.add_theme_constant_override("separation", 8)
	add_child(pages)
	pages.add_child(_page_button("Voice", "Voice...", VoicePage.open))
	pages.add_child(_page_button("Stream", "Streaming...", StreamPage.open))


## Opens a page of its own: one for talking, one for people who stream.
func _page_button(id: String, text: String, open: Callable) -> Button:
	var button := Button.new()
	button.name = id
	button.text = text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.theme_type_variation = "SmallTab"
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 46
	button.add_theme_font_size_override("font_size", 15)
	button.pressed.connect(func(): open.call(self))
	return button


## A button with a small picture that stays down while it is on.
func _switch(row: Control, picture: String, is_on: bool) -> Button:
	var button := Button.new()
	button.toggle_mode = true
	button.button_pressed = is_on
	button.theme_type_variation = "SmallTab"
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 46
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 15)
	UiLook.add_picture(button, picture)
	row.add_child(button)
	return button


func _slider(title: String, least: float, most: float, value: float, change: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	add_child(row)
	var icon := UiIcon.new(PICTURES.get(title, "sound"), 28)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)
	var words := UiLook.ink_label(title, 17, UiLook.INK, false)
	words.custom_minimum_size.x = 64
	row.add_child(words)
	var slider := PaperSlider.new(least, most, value)
	slider.value_changed.connect(change)
	slider.drag_ended.connect(func(_changed): Career.save())
	row.add_child(slider)
