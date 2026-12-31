class_name Curtain
extends CanvasLayer
## Closes like a flashlight beam, changes the scene behind it, and opens again once that is ready.

const CLOSE_SECONDS := 0.32
const OPEN_SECONDS := 0.5
const TIPS: Array[String] = [
	"Sneaking makes almost no noise. Running late does.",
	"Windows are slower than the front door, but nobody sleeps behind them.",
	"Grandpa sees much less in the dark. Lights off!",
	"The dog forgives everything for a treat.",
	"Whistle in one room, work in another.",
	"A friend at the truck computer can watch grandpa for you.",
	"Hands full? Put it down before you hide.",
	"Thunder covers any noise. Wait for the flash.",
	"Loose floorboards only creak when you walk over them.",
	"Somewhere in the house sits a golden goose. She likes to be petted.",
	"A little off costs a little money. Exactly right pays all.",
	"Every job teaches you something. Spend the points in the skill tree.",
	"Four stars, and the box truck dares to drive up Mitten Peak.",
	"Eight stars, and the box truck drives to the harbor. Bring a towel.",
	"The sonar only sees what moves. Be a coat rack.",
	"A sonar full of tea is a very quiet sonar.",
	"When the cuckoo clock strikes, nobody hears a thing for five seconds.",
	"Toy soldiers only look forward. Walk behind them.",
	"On ice, sneak. Unless you were planning to arrive early.",
	"The moon lamps light up when something moves. So stop moving.",
]

var _next := ""
var _is_busy := false
var _open := 1.0
var _tween: Tween
var _shade := ColorRect.new()
var _tip := PanelContainer.new()
var _words := UiLook.ink_label("", 20, UiLook.INK, false)


func _init() -> void:
	layer = 90
	_shade.material = ShaderMaterial.new()
	_shade.material.shader = preload("res://main/curtain.gdshader")
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shade)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(_tip)
	# A note taped to the inside of the dark.
	var note := CutPaper.make(UiLook.PAPER, 30, 18)
	note.content_margin_top = 24
	note.tape = ["top"]
	note.fold = 22.0
	_tip.add_theme_stylebox_override("panel", note)
	_tip.offset_transform_enabled = true
	_tip.offset_transform_pivot_ratio = Vector2(0.5, 0.0)
	_tip.offset_transform_rotation = -0.012
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	_tip.add_child(row)
	var lamp := UiIcon.new("tip", 74, UiLook.INK, UiLook.SUN)
	lamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(lamp)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 4)
	row.add_child(lines)
	lines.add_child(UiLook.ink_label("Burglar's tip", 25, UiLook.RUST))
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_words.custom_minimum_size = Vector2(400, 60)
	lines.add_child(_words)
	_tip.modulate.a = 0.0
	hide()


func change_scene(path: String) -> void:
	_next = path
	if _is_busy:
		return
	_is_busy = true
	show()
	_words.text = TIPS.pick_random()
	# The old scene stands still, so nothing in it can start a second trip.
	if get_tree().current_scene:
		get_tree().current_scene.set_deferred("process_mode", PROCESS_MODE_DISABLED)
	await _move(0.0, CLOSE_SECONDS).finished
	var going_to := _next
	var before := _swap(going_to)
	while not _has_arrived(before):
		await get_tree().process_frame
		if _next != going_to and get_tree().current_scene != null:
			# Somebody left while it was still loading.
			going_to = _next
			before = _swap(going_to)
	_is_busy = false
	_move(1.0, OPEN_SECONDS).chain().tween_callback(hide)


## Returns the id of the scene that is leaving.
func _swap(path: String) -> int:
	var old := get_tree().current_scene
	var id := old.get_instance_id() if old else 0
	get_tree().change_scene_to_file(path)
	return id


func _has_arrived(before: int) -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.get_instance_id() != before and (not scene.has_method("is_loaded") or scene.is_loaded())


func _move(open: float, seconds: float) -> Tween:
	var size := get_viewport().get_visible_rect().size
	_shade.material.set_shader_parameter("aspect", size.x / size.y)
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel()
	_tween.tween_method(_set_open, _open, open, seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(_tip, "modulate:a", 1.0 - open, 0.12).set_delay(0.0 if open > 0.0 else seconds * 0.95)
	return _tween


func _set_open(value: float) -> void:
	_open = value
	_shade.material.set_shader_parameter("open", value)
