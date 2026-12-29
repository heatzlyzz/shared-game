class_name VoiceBox
extends VBoxContainer
## The microphone part of the settings: off, hold a key or always open, who to mute, and whether grandpa listens.

const CHOICES := [["off", "Off", "The microphone stays closed."], ["push", "Hold B", "Your microphone is open while you hold B."],
	["open", "Always", "Your microphone stays open. It sends when you talk."]]

var _friends := HFlowContainer.new()


func _init() -> void:
	add_theme_constant_override("separation", 5)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	add_child(row)
	var words := UiLook.ink_label("My mic", 16, UiLook.INK, false)
	words.custom_minimum_size.x = 58
	row.add_child(words)
	var group := ButtonGroup.new()
	for choice: Array in CHOICES:
		var button := _tab(row, choice[1], Career.voice_mode == choice[0])
		button.name = "Mic_" + choice[0]
		button.button_group = group
		button.tooltip_text = choice[2]
		button.pressed.connect(func(): Voice.set_mode(choice[0]))
	if Net.is_host():
		var ears := _tab(self, "", Career.voice_wakes)
		ears.name = "GrandpaHears"
		ears.text = _ears_text()
		ears.tooltip_text = "Loud talking adds to the noise in the house. Whispering hardly does. The host decides for everybody."
		ears.toggled.connect(func(is_on):
			Career.voice_wakes = is_on
			ears.text = _ears_text()
			Career.save())
	_friends.add_theme_constant_override("h_separation", 5)
	add_child(_friends)


func _enter_tree() -> void:
	Net.roster_changed.connect(_list_friends)
	_list_friends()


func _exit_tree() -> void:
	Net.roster_changed.disconnect(_list_friends)


func _ears_text() -> String:
	return "Grandpa hears you talk" if Career.voice_wakes else "Grandpa is deaf to talk"


func _list_friends() -> void:
	for child in _friends.get_children():
		_friends.remove_child(child)
		child.queue_free()
	for id: int in Net.players:
		if id == Net.my_id():
			continue
		var who: String = Net.players[id]["name"]
		var button := _tab(_friends, "", Voice.muted.has(id))
		button.name = "Mute_%d" % id
		button.text = _mute_text(who, Voice.muted.has(id))
		button.toggled.connect(func(is_on):
			Voice.mute(id, is_on)
			button.text = _mute_text(who, is_on))
	_friends.visible = _friends.get_child_count() > 0


func _mute_text(who: String, is_on: bool) -> String:
	return ("%s is muted" if is_on else "Mute %s") % who


func _tab(parent: Control, text: String, is_on: bool) -> Button:
	var button := Button.new()
	button.toggle_mode = true
	button.button_pressed = is_on
	button.theme_type_variation = "SmallTab"
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 34
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 14)
	button.text = text
	parent.add_child(button)
	return button
