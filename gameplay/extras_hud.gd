class_name ExtrasHud
extends CanvasLayer
## Grandpa and the dog as round badges beside the clock, and messages. The ring around grandpa is the noise.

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
}
const CALM := UiLook.MINT
const WORRIED := UiLook.SUN
const DANGER := UiLook.CORAL
## Distance of the badges from the clock in the middle.
const SIDE := 185.0
const MESSAGE_SECONDS := 3.5

var _grandpa := MoodBadge.new()
var _dog := MoodBadge.new()
var _message := PanelContainer.new()
var _message_text := UiLook.label(22)
var _message_time := 0.0
var _alarm := ColorRect.new()
var _time := 0.0


func _init(_grandpa_name: String, _dog_name: String, warning_level: float, fur: Color) -> void:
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
	_grandpa.notch = warning_level / 100.0
	_dog.tint = Color.WHITE.lerp(fur, 0.7)

	add_child(_message)
	_message.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_message.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_message.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_message.offset_top = -84
	_message.offset_bottom = -84
	_message.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 20, 3, UiLook.SUN))
	_message.add_child(_message_text)
	_message.hide()


func say(line: String) -> void:
	_message_text.text = line
	_message_time = MESSAGE_SECONDS


func message() -> String:
	return _message_text.text if _message_time > 0.0 else ""


func update(noise: float, warning_level: float, homeowner: Homeowner, dog: Dog, treats: int) -> void:
	var who: String = homeowner.info.get("who", "grandpa")
	var mood := "Asleep  zZz"
	var face := "asleep"
	var color := CALM.lerp(WORRIED, clampf(noise / warning_level, 0.0, 1.0))
	if homeowner.suspicion > 0.0:
		mood = ("SHE SEES YOU!" if who == "grandma" else "HE SEES YOU!") if fmod(_time, 0.4) < 0.28 else ""
		face = "angry"
		color = DANGER
	elif homeowner.state == Homeowner.State.WAKING:
		mood = "HIDE!"
		face = "awake"
		color = DANGER
	elif homeowner.state == Homeowner.State.SEARCHING:
		mood = "Searching"
		face = "awake"
		color = DANGER
	elif homeowner.state == Homeowner.State.SLEEPWALKING:
		mood = "Sleepwalking!"
	elif homeowner.state == Homeowner.State.LEAVING:
		mood = "Off to bed"
		face = "awake"
		color = WORRIED
	elif noise >= warning_level:
		mood = "Shhh..."
		color = WORRIED.lerp(DANGER, (noise - warning_level) / (100.0 - warning_level))
	_grandpa.face = PORTRAITS[who + "_" + face]
	_grandpa.set_mood(mood, color)
	_grandpa.amount = noise / 100.0
	var dog_color: Color = {Dog.State.GROWLING: DANGER, Dog.State.HAPPY: UiLook.PINK}.get(dog.state, CALM)
	_dog.face = PORTRAITS[dog.state]
	_dog.set_mood(DOG_MOODS[dog.state], dog_color)
	_dog.amount = 1.0 if dog.state in [Dog.State.GROWLING, Dog.State.HAPPY] else 0.0
	_dog.bones = treats
	_alarm.material.set_shader_parameter("amount", clampf(homeowner.suspicion * 1.2, 0.0, 0.9))


func _process(delta: float) -> void:
	_time += delta
	_message_time -= delta
	_message.visible = _message_time > 0.0
	_message.modulate.a = clampf(_message_time * 3.0, 0.0, 1.0)

