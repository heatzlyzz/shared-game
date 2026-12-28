class_name PhotoDesk
extends Control
## The photos of all rooms: one large, the others in a row below it, with the job note beside them.
## Before the work they lie on the table. While working they are held up below the clock.

signal picked(index: int)
## The button beside the photo: ready to go, or put the photos away.
signal button_pressed

const STAGE := Vector2(1152, 648)
const ON_TABLE := Vector2(872, 490)
const IN_HANDS := Vector2(696, 392)
const NOTE := 208.0

## The large photo, for the magnifying glass.
var picture: TextureRect

var _names: Array[String] = []
var _photos: Array[Texture2D] = []
var _seen := {}
var _index := 0
var _is_on_table := false
var _stage := Control.new()
var _desk := Desk.new()
var _shade := ColorRect.new()
var _photo: Polaroid
var _strip := PhotoStrip.new()
var _clock := AlarmClock.new("to look")
var _note := PanelContainer.new()
var _lines := VBoxContainer.new()
var _keys := PanelContainer.new()
var _help := KeyHints.new(15)
var _button := Button.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.color = Color(0.03, 0.03, 0.1, 0.6)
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
	_note.custom_minimum_size.x = NOTE
	_note.rotation_degrees = 1.0
	_lines.add_theme_constant_override("separation", 2)
	_note.add_child(_lines)
	_help.on_paper = true
	_keys.add_theme_stylebox_override("panel", UiLook.paper("note"))
	_keys.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_keys.add_child(_help)
	_button.theme_type_variation = "Gold"
	_button.focus_mode = Control.FOCUS_NONE
	_button.size = Vector2(NOTE, 58)
	_button.pressed.connect(func(): button_pressed.emit())
	_strip.picked.connect(func(index): picked.emit(index))
	for thing: Control in [_strip, _clock, _keys, _button, _note]:
		_stage.add_child(thing)
	hide()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(_delta: float) -> void:
	_stage.position = (size - STAGE) / 2.0


func set_rooms(names: Array[String], photos: Array[Texture2D]) -> void:
	_names = names
	_photos = photos


## Shows one room, on the table before the work or in the hands while working.
func show_photo(index: int, is_on_table: bool) -> void:
	var was_open := visible
	var is_forward := index > _index
	_index = index
	if not was_open or is_on_table != _is_on_table:
		_is_on_table = is_on_table
		_seen.clear()
		_lay_out()
	if _photo:
		_photo.queue_free()
	var room := ON_TABLE if is_on_table else IN_HANDS
	_photo = Polaroid.new("", _photos[index], room, -0.3 if is_on_table else -0.6)
	_photo.others = mini(3, _photos.size() - 1)
	_photo.write("The %s, as it was" % _names[index], "photo %d of %d" % [index + 1, _photos.size()] if _photos.size() > 1 else "")
	picture = _photo.picture
	_stage.add_child(_photo)
	_stage.move_child(_photo, 0)
	var there := Vector2(14, 10) if is_on_table else Vector2(62, 118)
	_photo.position = there + (Vector2(60.0 if is_forward else -60.0, 0.0) if was_open else Vector2(0, 300))
	_photo.create_tween().tween_property(_photo, "position", there, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	show()
	mark_seen()


func mark_seen() -> void:
	_seen[_index] = true


func seen_count() -> int:
	return _seen.size()


## What changes while looking. "seconds" is -1 when nobody is in a hurry, "time" is null when no room has its own time.
func update(seconds: float, time: LookTime, button: String, is_waiting: bool, help: String) -> void:
	_clock.visible = _is_on_table and seconds >= 0.0
	_clock.set_time(seconds)
	_strip.update(_index, _seen, time)
	_button.text = button
	_button.disabled = is_waiting
	if _help.text != help:
		_help.text = help
	_keys.reset_size()
	var side := _note.position.x
	_keys.position = Vector2(side + (NOTE - _keys.size.x) / 2.0, _button.position.y - _keys.size.y - 12.0)
	if _is_on_table:
		_note.position.y = 140.0 if _clock.visible else 22.0


func _lay_out() -> void:
	_desk.visible = _is_on_table
	_shade.visible = not _is_on_table
	# The clock, grandpa and the dog stay in the light.
	_shade.offset_top = 104.0
	var side := 929.0 if _is_on_table else 812.0
	var frame := (ON_TABLE if _is_on_table else IN_HANDS).x + Polaroid.EDGE * 2.0
	_clock.position = Vector2(side + (NOTE - AlarmClock.ROOM.x) / 2.0, 8)
	_note.position = Vector2(side, 128)
	_button.position = Vector2(side, 580)
	_strip.visible = _photos.size() > 1
	_strip.set_rooms(_names, _photos, frame)
	_strip.position = Vector2((14.0 if _is_on_table else 62.0) + (frame - _strip.size.x) / 2.0, 566.0 if _is_on_table else 572.0)


## The job note: a number, the room, what was stolen from it, and pairs of a title and a line about tonight.
func write_note(job: int, room: String, names: Array[String], notes: Array) -> void:
	for old in _lines.get_children():
		_lines.remove_child(old)
		old.queue_free()
	_line("Job %d" % job, 21, UiLook.RUST)
	_line("Where do these go in the %s?" % room if not names.is_empty() else "Nothing is missing in the %s." % room, 15, UiLook.INK)
	for thing in names:
		var row := UiLook.ink_label("- " + thing, 17, Color("22357e"))
		row.add_theme_font_override("font", UiLook.handwriting())
		_lines.add_child(row)
		row.custom_minimum_size.y = 26
	for note: Array in notes:
		var gap := HSeparator.new()
		gap.add_theme_constant_override("separation", 7)
		_lines.add_child(gap)
		_line(note[0], 15, UiLook.PLUM)
		_line(note[1], 14, UiLook.INK, false)
	_note.reset_size()


func _line(text: String, font_size: int, color: Color, fat := true) -> void:
	var words := UiLook.ink_label(text, font_size, color, fat)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.custom_minimum_size.x = NOTE - 30.0
	words.add_theme_constant_override("line_spacing", -3)
	_lines.add_child(words)
