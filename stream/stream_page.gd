class_name StreamPage
extends CanvasLayer
## For people who stream: lets the chat vote, and keeps addresses off the screen.

var _channel := LineEdit.new()
var _state: Label
var _button := Button.new()


static func open(from: Node) -> void:
	from.get_tree().root.add_child(StreamPage.new())


func _init() -> void:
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
	list.add_child(UiLook.ink_label("For streamers", 28, UiLook.BLOOD))
	list.add_child(_text("Let your Twitch chat mess with the job. Viewers type 1, 2 or 3. The game only reads the chat: no login, no password."))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	list.add_child(row)
	_channel.placeholder_text = "your channel name"
	_channel.text = Career.stream_channel
	_channel.max_length = 60
	_channel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_channel.text_submitted.connect(func(_words): _switch())
	row.add_child(_channel)
	_button.theme_type_variation = "Gold"
	_button.custom_minimum_size.x = 120
	_button.pressed.connect(_switch)
	row.add_child(_button)
	_state = _text("")
	list.add_child(_state)
	var hide_it := CheckButton.new()
	hide_it.text = "Hide addresses on my screen"
	hide_it.button_pressed = Career.hides_address
	for part in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		hide_it.add_theme_color_override(part, UiLook.INK)
	hide_it.add_theme_constant_override("outline_size", 0)
	hide_it.toggled.connect(func(is_on):
		Career.hides_address = is_on
		Career.save()
		get_tree().call_group("addresses", "queue_redraw")
		get_tree().set_group("addresses", "secret", is_on))
	list.add_child(hide_it)
	var done := Button.new()
	done.text = "Done"
	done.pressed.connect(queue_free)
	list.add_child(done)
	StreamChat.the().changed.connect(_show_state)
	_show_state()
	UiLook.pop(card)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		queue_free()


func _switch() -> void:
	var chat := StreamChat.the()
	if chat.state != StreamChat.State.OFF:
		chat.close()
	elif chat.open(_channel.text):
		Career.stream_channel = chat.channel
		_channel.text = chat.channel
		Career.save()
	else:
		_state.text = "That is not a channel name. It is the last part of twitch.tv/name."


func _show_state() -> void:
	var chat := StreamChat.the()
	_button.text = "Turn on" if chat.state == StreamChat.State.OFF else "Turn off"
	_channel.editable = chat.state == StreamChat.State.OFF
	_state.text = ["The chat is not connected.", "Looking for the chat of %s..." % chat.channel, "Connected to %s. The first vote starts during your next job." % chat.channel][chat.state]


func _text(words: String) -> Label:
	var made := UiLook.ink_label(words, 15, UiLook.INK, false)
	made.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return made
