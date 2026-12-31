class_name ExtrasHud
extends CanvasLayer
## Grandpa and the dog as cards beside the clock, and messages: what grandpa says comes in a speech bubble.

const PORTRAITS := {
	"grandpa_asleep": preload("res://gameplay/portraits/grandpa_asleep.png"),
	"grandpa_awake": preload("res://gameplay/portraits/grandpa_awake.png"),
	"grandpa_angry": preload("res://gameplay/portraits/grandpa_angry.png"),
	"grandma_asleep": preload("res://gameplay/portraits/grandma_asleep.png"),
	"grandma_awake": preload("res://gameplay/portraits/grandma_awake.png"),
	"grandma_angry": preload("res://gameplay/portraits/grandma_angry.png"),
	Dog.State.NAPPING: preload("res://gameplay/portraits/biscuit_nap.png"),
	Dog.State.WANDERING: preload("res://gameplay/portraits/biscuit_calm.png"),
	Dog.State.GROWLING: preload("res://gameplay/portraits/biscuit_growl.png"),
	Dog.State.HAPPY: preload("res://gameplay/portraits/biscuit_happy.png"),
}
const DOG_MOODS := {
	Dog.State.NAPPING: "Napping", Dog.State.WANDERING: "Sniffing",
	Dog.State.GROWLING: "Back off!", Dog.State.HAPPY: "Loves you!",
	Dog.State.FETCHING: "Up to something", Dog.State.PLAYING: "Catch me!",
}
const CALM := UiLook.MINT
const WORRIED := UiLook.SUN
const DANGER := UiLook.CORAL
## Distance of the badges from the clock in the middle.
const SIDE := 189.0
## At the start of a night both strips of paper are out for a while, so everybody knows who is who.
const HELLO_SECONDS := 7.0
## Quieter than this is not worth any words.
const QUIET := 24.0
const MESSAGE_SECONDS := 3.5

var _grandpa := MoodBadge.new()
var _dog := MoodBadge.new()
var _message := PanelContainer.new()
var _message_text := UiLook.ink_label("", 18)
## What grandpa says, with his face beside it.
var _speech := Control.new()
var _bubble := SpeechBubble.new()
var _name := ""
var _line := ""
var _message_time := 0.0
var _alarm := ColorRect.new()
var _hello := HELLO_SECONDS
var _news := 0.0
var _dog_state := -1


func _init(grandpa_name: String, _dog_name: String, warning_level: float, fur: Color) -> void:
	_name = grandpa_name
	_alarm.material = ShaderMaterial.new()
	_alarm.material.shader = preload("res://gameplay/alarm.gdshader")
	_alarm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_alarm)
	_alarm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	for badge: MoodBadge in [_grandpa, _dog]:
		add_child(badge)
		badge.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		badge.position.x += -SIDE if badge == _grandpa else SIDE
		badge.position.y = 10
	_grandpa.is_flipped = true
	_grandpa.notch = warning_level / 100.0
	_dog.tint = Color.WHITE.lerp(fur, 0.7)

	add_child(_message)
	_message.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_message.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_message.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_message.offset_top = -70
	_message.offset_bottom = -70
	var note := UiLook.paper("note")
	note.tape = ["tl", "tr"]
	note.content_margin_left = 32
	note.content_margin_right = 32
	note.content_margin_top = 9
	note.content_margin_bottom = 9
	_message.add_theme_stylebox_override("panel", note)
	_message.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_message_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.add_child(_message_text)
	_message.hide()
	add_child(_speech)
	_speech.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speech.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_speech.draw.connect(_draw_speaker)
	_bubble.points_down = false
	_speech.add_child(_bubble)
	_speech.hide()


func say(line: String) -> void:
	_line = line
	_message_time = MESSAGE_SECONDS
	if line.begins_with(_name + ": "):
		var spoken := line.trim_prefix(_name + ": ")
		var wide := ThemeDB.get_project_theme().default_font.get_string_size(spoken, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		_bubble.size = Vector2(minf(wide + 34.0, 430.0), 50.0 if wide < 390.0 else 72.0)
		_bubble.position = Vector2(-_bubble.size.x / 2.0 + 34.0, -78.0 - _bubble.size.y)
		_bubble.say(spoken)
		_message_text.text = ""
	else:
		_message_text.text = line
		_message.reset_size()


func message() -> String:
	return _line if _message_time > 0.0 else ""


func update(noise: float, warning_level: float, homeowner: Homeowner, dog: Dog, treats: int) -> void:
	var who: String = homeowner.info.get("who", "grandpa")
	var is_her := who == "grandma"
	_grandpa.mood = "Asleep  zZz"
	_grandpa.words = "Noise"
	_grandpa.amount = noise / 100.0
	_grandpa.is_alarmed = false
	var face := "asleep"
	var color := CALM.lerp(WORRIED, clampf(noise / warning_level, 0.0, 1.0))
	if homeowner.suspicion > 0.0:
		_grandpa.mood = "SHE SEES YOU!" if is_her else "HE SEES YOU!"
		_grandpa.words = "Get out of sight!"
		_grandpa.amount = -1.0
		_grandpa.is_alarmed = true
		face = "angry"
		color = DANGER
	elif homeowner.state == Homeowner.State.CHASING:
		_grandpa.mood = "BATTER UP!"
		_grandpa.words = "Run or weave!"
		_grandpa.amount = -1.0
		_grandpa.is_alarmed = true
		face = "angry"
		color = DANGER
	elif homeowner.state == Homeowner.State.WAKING:
		_grandpa.mood = "HIDE!"
		_grandpa.words = "She is getting up" if is_her else "He is getting up"
		_grandpa.amount = -1.0
		_grandpa.is_alarmed = true
		face = "awake"
		color = DANGER
	elif homeowner.state == Homeowner.State.SEARCHING:
		_grandpa.mood = "Searching"
		_grandpa.words = "Stay in the dark"
		_grandpa.amount = -1.0
		face = "awake"
		color = DANGER
	elif homeowner.state == Homeowner.State.ANSWERING:
		_grandpa.mood = "Phone!"
		_grandpa.words = "Out of the way!"
		_grandpa.amount = -1.0
		face = "awake"
		color = WORRIED
	elif homeowner.state == Homeowner.State.ON_PHONE:
		_grandpa.mood = "On the phone"
		_grandpa.words = "Sees nobody. Go!"
		_grandpa.amount = -1.0
		face = "awake"
		color = CALM
	elif homeowner.state == Homeowner.State.SLEEPWALKING:
		_grandpa.mood = "Sleepwalking!"
	elif homeowner.state == Homeowner.State.LEAVING:
		_grandpa.mood = "Off to bed"
		_grandpa.words = "Nearly safe"
		_grandpa.amount = -1.0
		face = "awake"
		color = WORRIED
	elif noise >= warning_level:
		_grandpa.mood = "Waking up..."
		color = WORRIED.lerp(DANGER, (noise - warning_level) / (100.0 - warning_level))
	_grandpa.face = PORTRAITS[who + "_" + face]
	_grandpa.color = color
	_dog.face = PORTRAITS[{Dog.State.FETCHING: Dog.State.WANDERING, Dog.State.PLAYING: Dog.State.HAPPY}.get(dog.state, dog.state)]
	_dog.mood = DOG_MOODS[dog.state]
	_dog.color = {Dog.State.GROWLING: DANGER, Dog.State.HAPPY: UiLook.PINK, Dog.State.PLAYING: UiLook.SUN}.get(dog.state, CALM)
	_dog.is_alarmed = dog.state == Dog.State.GROWLING
	_dog.bones = treats
	_dog.words = {Dog.State.GROWLING: "Q: biscuit, now!" if treats > 0 else "Back away slowly", Dog.State.HAPPY: "Best friends", Dog.State.PLAYING: "Q: swap for a biscuit" if treats > 0 else "V: whistle"}.get(dog.state, "Q: give a biscuit")
	if dog.state != _dog_state:
		_dog_state = dog.state
		_news = 3.0
	_grandpa.is_open = _hello > 0.0 or noise > QUIET or homeowner.state != Homeowner.State.ASLEEP
	_dog.is_open = _hello > 0.0 or dog.state in [Dog.State.GROWLING, Dog.State.PLAYING] or _news > 0.0 and dog.state == Dog.State.HAPPY
	_alarm.material.set_shader_parameter("amount", 0.45 if homeowner.state == Homeowner.State.CHASING else clampf(homeowner.suspicion * 1.2, 0.0, 0.9))


func _process(delta: float) -> void:
	_hello -= delta
	_news -= delta
	_message_time -= delta
	_message.visible = _message_time > 0.0 and _message_text.text != ""
	_speech.visible = _message_time > 0.0 and _message_text.text == ""
	for part: Control in [_message, _speech]:
		part.modulate.a = clampf(_message_time * 3.0, 0.0, 1.0)
	if _speech.visible:
		_speech.queue_redraw()


## The face of who is talking, left of the bubble.
func _draw_speaker() -> void:
	var at := _bubble.position + Vector2(-54.0, _bubble.size.y / 2.0 + 2.0)
	for layer: Array in [[31.0, UiLook.INK], [28.0, UiLook.SUN]]:
		_speech.draw_circle(at, layer[0], layer[1], true, -1.0, true)
	if _grandpa.face:
		_speech.draw_texture_rect(_grandpa.face, Rect2(at - Vector2(27, 27), Vector2(54, 54)), false)
