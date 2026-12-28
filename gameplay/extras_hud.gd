class_name ExtrasHud
extends CanvasLayer
## Shows how grandpa and the dog feel, the noise meter, treats and messages.

const PORTRAITS := {
	"asleep": preload("res://gameplay/portraits/grandpa_asleep.png"),
	"awake": preload("res://gameplay/portraits/grandpa_awake.png"),
	"angry": preload("res://gameplay/portraits/grandpa_angry.png"),
	Dog.State.NAPPING: preload("res://gameplay/portraits/biscuit_nap.png"),
	Dog.State.WANDERING: preload("res://gameplay/portraits/biscuit_calm.png"),
	Dog.State.GROWLING: preload("res://gameplay/portraits/biscuit_growl.png"),
	Dog.State.HAPPY: preload("res://gameplay/portraits/biscuit_happy.png"),
}
const DOG_MOODS := {
	Dog.State.NAPPING: "Napping", Dog.State.WANDERING: "Sniffing around",
	Dog.State.GROWLING: "Growling! Back off!", Dog.State.HAPPY: "Loves you!",
}
const CALM := Color(0.45, 0.95, 0.6)
const WORRIED := Color(1.0, 0.8, 0.3)
const DANGER := Color(1.0, 0.36, 0.3)
const MESSAGE_SECONDS := 3.5

var _grandpa := {}
var _dog := {}
var _bar := ProgressBar.new()
var _fill := StyleBoxFlat.new()
var _treats := TreatRow.new()
var _message := PanelContainer.new()
var _message_text := Label.new()
var _message_time := 0.0
var _alarm := ColorRect.new()
var _time := 0.0


func _init(grandpa_name: String, dog_name: String, warning_level: float, fur: Color) -> void:
	_alarm.material = ShaderMaterial.new()
	_alarm.material.shader = preload("res://gameplay/alarm.gdshader")
	_alarm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_alarm)
	_alarm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 12)
	add_child(cards)
	cards.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	cards.grow_vertical = Control.GROW_DIRECTION_BEGIN
	cards.offset_left = 18
	cards.offset_bottom = -18
	_grandpa = _card(cards, grandpa_name)
	_dog = _card(cards, dog_name)
	_dog["face"].self_modulate = Color.WHITE.lerp(fur, 0.7)

	_fill.set_corner_radius_all(2)
	_bar.add_theme_stylebox_override("fill", _fill)
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(170, 18)
	_grandpa["box"].add_child(_bar)
	var mark := ColorRect.new() # the snoring stops here
	mark.color = Color(1, 1, 1, 0.75)
	_bar.add_child(mark)
	mark.anchor_left = warning_level / 100.0
	mark.anchor_right = mark.anchor_left
	mark.anchor_bottom = 1.0
	mark.offset_right = 2
	_dog["box"].add_child(_treats)

	add_child(_message)
	_message.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_message.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_message.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_message.offset_top = -150
	_message.offset_bottom = -150
	_message_text.add_theme_font_size_override("font_size", 22)
	_message_text.add_theme_color_override("font_color", Color(1, 0.88, 0.5))
	_message.add_child(_message_text)
	_message.hide()


func say(line: String) -> void:
	_message_text.text = line
	_message_time = MESSAGE_SECONDS


func message() -> String:
	return _message_text.text if _message_time > 0.0 else ""


func update(noise: float, warning_level: float, homeowner: Homeowner, dog: Dog, treats: int) -> void:
	var mood := "Fast asleep  zZz"
	var face := "asleep"
	var color := CALM.lerp(WORRIED, clampf(noise / warning_level, 0.0, 1.0))
	if homeowner.suspicion > 0.0:
		mood = "HE SEES YOU!" if fmod(_time, 0.4) < 0.28 else ""
		face = "angry"
		color = DANGER
	elif homeowner.state == Homeowner.State.WAKING:
		mood = "Waking up. HIDE!"
		face = "awake"
		color = DANGER
	elif homeowner.state == Homeowner.State.SEARCHING:
		mood = "Searching the house"
		face = "awake"
		color = DANGER
	elif homeowner.state == Homeowner.State.LEAVING:
		mood = "Going back to bed"
		face = "awake"
		color = WORRIED
	elif noise >= warning_level:
		mood = "Stopped snoring..."
		color = WORRIED.lerp(DANGER, (noise - warning_level) / (100.0 - warning_level))
	_show(_grandpa, face, mood, color)
	_bar.value = noise
	_fill.bg_color = color
	var dog_color: Color = {Dog.State.GROWLING: DANGER, Dog.State.HAPPY: Color(1.0, 0.6, 0.75)}.get(dog.state, CALM)
	_show(_dog, dog.state, DOG_MOODS[dog.state], dog_color)
	_treats.show_count(treats)
	_alarm.material.set_shader_parameter("amount", clampf(homeowner.suspicion * 1.2, 0.0, 0.9))


func _process(delta: float) -> void:
	_time += delta
	_message_time -= delta
	_message.visible = _message_time > 0.0
	_message.modulate.a = clampf(_message_time * 3.0, 0.0, 1.0)
	for card: Dictionary in [_grandpa, _dog]:
		card["pop"] = move_toward(card["pop"], 0.0, delta * 4.0)
		card["face"].scale = Vector2.ONE * (1.0 + 0.25 * card["pop"] + 0.015 * sin(_time * 2.0))


func _show(card: Dictionary, face: Variant, mood: String, color: Color) -> void:
	if card["shown"] != face:
		card["shown"] = face
		card["face"].texture = PORTRAITS[face]
		card["pop"] = 1.0
	card["mood"].text = mood
	card["mood"].add_theme_color_override("font_color", color)
	card["frame"].border_color = color


func _card(parent: Control, title: String) -> Dictionary:
	var panel := PanelContainer.new()
	var frame: StyleBoxFlat = ThemeDB.get_project_theme().get_stylebox("panel", "PanelContainer").duplicate()
	frame.set_content_margin_all(10)
	frame.set_border_width_all(3)
	panel.add_theme_stylebox_override("panel", frame)
	parent.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)
	var face := TextureRect.new()
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.custom_minimum_size = Vector2(84, 84)
	face.pivot_offset = Vector2(42, 42)
	row.add_child(face)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 170
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(box)
	var name_label := Label.new()
	name_label.text = title
	box.add_child(name_label)
	var mood := Label.new()
	mood.add_theme_font_size_override("font_size", 15)
	box.add_child(mood)
	return {"face": face, "mood": mood, "box": box, "frame": frame, "shown": null, "pop": 0.0}


## Little bones, one for each treat left.
class TreatRow extends Control:
	const BONE := Color(0.98, 0.9, 0.72)
	var count := 0

	func _init() -> void:
		custom_minimum_size = Vector2(170, 22)

	func show_count(amount: int) -> void:
		if amount != count:
			count = amount
			queue_redraw()

	func _draw() -> void:
		for i in count:
			var at := Vector2(4 + i * 36, 11)
			draw_rect(Rect2(at + Vector2(4, -3), Vector2(18, 6)), BONE)
			for end: float in [4.0, 22.0]:
				for side: float in [-3.5, 3.5]:
					draw_circle(at + Vector2(end, side), 4.0, BONE, true, -1.0, true)
		var note := "Q: give a treat" if count > 0 else "No treats left"
		draw_string(get_theme_default_font(), Vector2(8 + count * 36, 16), note, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.82, 0.79, 0.73))
