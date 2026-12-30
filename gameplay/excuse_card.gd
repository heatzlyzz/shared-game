class_name ExcuseCard
extends CanvasLayer
## The question, three answers to click (or press 1, 2, 3), and how long he is going to wait.

signal picked(answer: int)

const WIDE := 440.0
const SMALL := 0.74

var is_asking := false
## False for friends, who can only shout. Their card is small and at the side, they still have work to do.
var is_for_me := false

var _card := PanelContainer.new()
var _title := UiLook.ink_label("", 17, UiLook.BLOOD)
var _question := UiLook.ink_label("", 22)
var _buttons: Array[Button] = []
var _foot := UiLook.ink_label("", 14, UiLook.INK, false)
var _clock := ProgressBar.new()
var _left := 0.0


func _init() -> void:
	layer = 4 # above the cards, below the pause menu
	var note := UiLook.paper("note")
	note.tape = ["tl", "tr"]
	note.content_margin_left = 26
	note.content_margin_right = 26
	note.content_margin_top = 16
	note.content_margin_bottom = 14
	_card.add_theme_stylebox_override("panel", note)
	add_child(_card)
	var list := VBoxContainer.new()
	list.custom_minimum_size.x = WIDE
	list.add_theme_constant_override("separation", 7)
	_card.add_child(list)
	for words: Label in [_title, _question, _foot]:
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_question.custom_minimum_size.x = WIDE # or it wraps every letter before it has a size
	list.add_child(_title)
	list.add_child(_question)
	for i in Excuse.ANSWERS:
		var button := Button.new()
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 19)
		button.pressed.connect(func(): picked.emit(i))
		list.add_child(button)
		_buttons.append(button)
	_clock.max_value = 1.0
	_clock.step = 0.001
	_clock.show_percentage = false
	_clock.custom_minimum_size.y = 8
	for part: Array in [["fill", UiLook.CORAL], ["background", Color(UiLook.INK, 0.13)]]:
		var box := StyleBoxFlat.new()
		box.bg_color = part[1]
		box.set_corner_radius_all(4)
		_clock.add_theme_stylebox_override(part[0], box)
	list.add_child(_clock)
	list.add_child(_foot)
	hide()


## "friend" is the name of who has to answer, or empty when it is the one at this computer.
func open(friend: String, info: Dictionary, question: String, answers: PackedStringArray) -> void:
	is_for_me = friend == ""
	is_asking = true
	_left = Excuse.SECONDS
	_title.text = "%s got you! Talk your way out:" % info["grandpa"] if is_for_me else "%s got %s!" % [info["grandpa"], friend]
	_question.text = "\"%s\"" % question
	for i in _buttons.size():
		_buttons[i].text = "%d.  %s" % [i + 1, answers[i]]
		_buttons[i].disabled = false
		_buttons[i].modulate = Color.WHITE
		_buttons[i].mouse_filter = Control.MOUSE_FILTER_STOP if is_for_me else Control.MOUSE_FILTER_IGNORE
	_foot.text = "Click, or press 1, 2 or 3" if is_for_me else "Quick, shout the answer!"
	show()
	_place()
	UiLook.pop(_card)


func _place() -> void:
	scale = Vector2.ONE * (1.0 if is_for_me else SMALL)
	offset.y = 0.0 if is_for_me else get_viewport().get_visible_rect().size.y * (1.0 - SMALL)
	_card.reset_size()
	_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM if is_for_me else Control.PRESET_BOTTOM_LEFT)
	_card.grow_horizontal = Control.GROW_DIRECTION_BOTH if is_for_me else Control.GROW_DIRECTION_END
	_card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var up := 56.0 if is_for_me else 128.0
	_card.position -= Vector2(0 if is_for_me else -22, up)


## Said. Now hope.
func choose(answer: int) -> void:
	_foot.text = "..."
	for i in _buttons.size():
		_buttons[i].mouse_filter = Control.MOUSE_FILTER_IGNORE
		_buttons[i].modulate = Color.WHITE if i == answer else Color(1, 1, 1, 0.45)


## Green for the right one, red for a wrong pick, and then the card goes away.
func tell(answer: int, right: int) -> void:
	is_asking = false
	for i in _buttons.size():
		_buttons[i].mouse_filter = Control.MOUSE_FILTER_IGNORE
		_buttons[i].modulate = UiLook.MINT if i == right else (UiLook.CORAL if i == answer else Color(1, 1, 1, 0.35))
	_foot.text = "He believes it!" if answer == right else ("Too slow!" if answer < 0 else "Uh oh. Here comes the bat...")
	await get_tree().create_timer(Excuse.TOLD_SECONDS).timeout
	if not is_asking:
		hide()


func _process(delta: float) -> void:
	if is_asking:
		_left -= delta
		_clock.value = clampf(_left / Excuse.SECONDS, 0.0, 1.0)
