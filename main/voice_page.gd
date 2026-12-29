class_name VoicePage
extends CanvasLayer
## The settings for talking: off, hold a key or always open, how loud, whom to mute, and whether grandpa listens.

const CHOICES := [["off", "Off", "Your microphone is closed. You still hear your friends."], ["push", "Hold B", "Your microphone is only open while you hold B."],
	["open", "Always on", "Your microphone stays open while you play, and sends when you talk."]]

var _about := UiLook.ink_label("", 15, UiLook.INK, false)
var _friends := HFlowContainer.new()


static func open(from: Node) -> void:
	from.get_tree().root.add_child(VoicePage.new())


func _init() -> void:
	# Below the red light of the microphone, which nothing may cover.
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.05, 0.06, 0.15, 0.6)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var middle := CenterContainer.new()
	add_child(middle)
	middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiLook.paper("sheet"))
	middle.add_child(card)
	var list := VBoxContainer.new()
	list.custom_minimum_size.x = 440
	list.add_theme_constant_override("separation", 10)
	card.add_child(list)
	list.add_child(UiLook.ink_label("Talking to friends", 28, UiLook.BLOOD))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	list.add_child(row)
	var group := ButtonGroup.new()
	for choice: Array in CHOICES:
		var button := _tab(row, choice[1], Career.voice_mode == choice[0])
		button.name = "Mic_" + choice[0]
		button.button_group = group
		button.pressed.connect(func():
			Voice.set_mode(choice[0])
			_about.text = choice[2])
		if button.button_pressed:
			_about.text = choice[2]
	_about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(_about)
	_slider(list, "crew", "Friends", 0.0, 1.0, Career.volumes["Voice"], func(value): Settings.set_volume("Voice", value))
	_slider(list, "mic", "My mic", 0.3, 4.0, Career.mic_gain, func(value): Career.mic_gain = value)
	if Net.is_host():
		var ears := _tab(list, _ears_text(), Career.voice_wakes)
		ears.name = "GrandpaHears"
		ears.toggled.connect(func(is_on):
			Career.voice_wakes = is_on
			ears.text = _ears_text()
			Career.save())
	_friends.add_theme_constant_override("h_separation", 6)
	list.add_child(_friends)
	Net.roster_changed.connect(_list_friends)
	_list_friends()
	var done := Button.new()
	done.text = "Done"
	done.pressed.connect(queue_free)
	list.add_child(done)
	UiLook.pop(card)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		queue_free()


func _ears_text() -> String:
	return "Loud talking wakes people up" if Career.voice_wakes else "Nobody in the house hears you talk"


func _list_friends() -> void:
	for child in _friends.get_children():
		_friends.remove_child(child)
		child.queue_free()
	for id: int in Net.players:
		if id == Net.my_id():
			continue
		var who: String = Net.players[id]["name"]
		var button := _tab(_friends, _mute_text(who, Voice.muted.has(id)), Voice.muted.has(id))
		button.name = "Mute_%d" % id
		button.toggled.connect(func(is_on):
			Voice.mute(id, is_on)
			button.text = _mute_text(who, is_on))
	_friends.visible = _friends.get_child_count() > 0


func _mute_text(who: String, is_on: bool) -> String:
	return ("%s is muted" if is_on else "Mute %s") % who


func _slider(list: Control, picture: String, title: String, least: float, most: float, value: float, change: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	list.add_child(row)
	var icon := UiIcon.new(picture, 26)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)
	var words := UiLook.ink_label(title, 16, UiLook.INK, false)
	words.custom_minimum_size.x = 64
	row.add_child(words)
	var slider := PaperSlider.new(least, most, value)
	slider.name = title
	slider.value_changed.connect(change)
	slider.drag_ended.connect(func(_changed): Career.save())
	row.add_child(slider)


func _tab(parent: Control, text: String, is_on: bool) -> Button:
	var button := Button.new()
	button.toggle_mode = true
	button.button_pressed = is_on
	button.theme_type_variation = "SmallTab"
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 40
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 15)
	button.text = text
	parent.add_child(button)
	return button
