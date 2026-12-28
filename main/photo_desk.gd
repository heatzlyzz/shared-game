class_name PhotoDesk
extends Control
## The photo of a room. Before the work it lies on the table, as large as possible, with the job note beside it.
## While working it is held up for a moment, below the clock.

const STAGE := Vector2(1152, 648)
const ON_TABLE := Vector2(878, 494)
const IN_HANDS := Vector2(818, 460)

## The photo that is shown now, for the magnifying glass.
var picture: TextureRect

var _stage := Control.new()
var _desk := Desk.new()
var _shade := ColorRect.new()
var _photo: Polaroid
var _clock := AlarmClock.new("to look")
var _note := PanelContainer.new()
var _lines := VBoxContainer.new()
var _keys := PanelContainer.new()
var _help := KeyHints.new(17)
var _pencil := Control.new()
var _is_on_table := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.color = Color(0.03, 0.03, 0.1, 0.5)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for back: Control in [_shade, _desk, _stage]:
		add_child(back)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.size = STAGE
	var pad := UiLook.paper("pad")
	pad.content_margin_top = 22
	pad.content_margin_left = 15
	pad.lines = 0.0
	pad.shadow = 9.0
	_note.add_theme_stylebox_override("panel", pad)
	_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_note.position = Vector2(931, 140)
	_note.custom_minimum_size.x = 208
	_note.rotation_degrees = 1.1
	_lines.add_theme_constant_override("separation", 3)
	_note.add_child(_lines)
	_clock.position = Vector2(966, 8)
	_help.on_paper = true
	var strip := UiLook.paper("note")
	strip.tape = ["tl", "tr"]
	strip.content_margin_left = 34
	strip.content_margin_right = 34
	_keys.add_theme_stylebox_override("panel", strip)
	_keys.add_child(_help)
	_keys.rotation_degrees = -0.4
	_pencil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pencil.draw.connect(func(): Desk.pencil(_pencil, Vector2(1010, 634), -0.14))
	for thing: Control in [_pencil, _clock, _note, _keys]:
		_stage.add_child(thing)
	hide()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(_delta: float) -> void:
	_stage.position = (size - STAGE) / 2.0
	if visible and _is_on_table:
		_keys.reset_size()
		_keys.position = Vector2(14.0 + (ON_TABLE.x + 24.0 - _keys.size.x) / 2.0, 588.0)


## On the table before the work, or in the hands while working.
func show_photo(texture: Texture2D, is_on_table: bool) -> void:
	var was_open := visible
	_is_on_table = is_on_table
	_desk.visible = is_on_table
	_shade.visible = not is_on_table
	for thing: Control in [_pencil, _clock, _note, _keys]:
		thing.visible = is_on_table
	if _photo:
		_photo.queue_free()
	_photo = Polaroid.new("", texture, ON_TABLE if is_on_table else IN_HANDS, -0.35 if is_on_table else -0.8)
	picture = _photo.picture
	_stage.add_child(_photo)
	_stage.move_child(_photo, 0)
	if is_on_table:
		_photo.position = Vector2(14, 16)
	else:
		_photo.holder = "thumbs"
		_photo.position = Vector2((STAGE.x - _photo.size.x) / 2.0, 142.0)
		_photo.write("This is how it was. Quick, remember it!")
	show()
	var there := _photo.position
	_photo.position += Vector2(70.0 if was_open else 0.0, 0.0 if was_open else 260.0) if is_on_table else Vector2(0, 420)
	var tween := _photo.create_tween()
	tween.tween_property(_photo, "position", there, 0.24).set_trans(Tween.TRANS_BACK if is_on_table else Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## What is written below the photo and on the clock.
func set_info(room: String, number: int, count: int, seconds: float, help: String) -> void:
	_clock.set_time(seconds)
	_help.text = help
	if _photo:
		_photo.others = count - 1
		_photo.write("The %s, before we came" % room, "photo %d of %d" % [number, count] if count > 1 else "")


## The job note: a number, the room, what was stolen from it, and pairs of a title and a line about tonight.
func write_note(job: int, room: String, names: Array[String], notes: Array) -> void:
	for old in _lines.get_children():
		_lines.remove_child(old)
		old.queue_free()
	_line("Job %d" % job, 22, UiLook.RUST)
	_line("Where do these go in the %s?" % room, 15, UiLook.INK)
	for thing in names:
		var row := Label.new()
		row.text = "- " + thing
		row.add_theme_font_override("font", UiLook.handwriting())
		row.add_theme_font_size_override("font_size", 17)
		row.add_theme_color_override("font_color", Color("22357e"))
		row.add_theme_constant_override("line_spacing", 0)
		row.custom_minimum_size.y = 27
		_lines.add_child(row)
	for note: Array in notes:
		var gap := HSeparator.new()
		gap.add_theme_constant_override("separation", 8)
		_lines.add_child(gap)
		_line(note[0], 15, UiLook.PLUM)
		_line(note[1], 14, UiLook.INK, false)
	_note.reset_size()


func _line(text: String, font_size: int, color: Color, fat := true) -> void:
	var words := UiLook.ink_label(text, font_size, color, fat)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.custom_minimum_size.x = 178
	words.add_theme_constant_override("line_spacing", -2)
	_lines.add_child(words)
