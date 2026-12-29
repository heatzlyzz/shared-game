class_name NightPage
extends Control
## An open folder on the burglar's table, with what the pages of the Long Night and the job of the day share.

signal menu_pressed

const STAGE := Vector2(1152, 648)
const FOLDER := Color("dcb273")
const STAMPS := {"PERFECT": UiLook.LEAF, "CLOSE": Color("c8641a"), "WRONG": UiLook.BLOOD}

## Photos for the magnifying glass.
var pictures: Array[TextureRect] = []
var sounds := SoundBox.new()

var _stage := Control.new()
var _sticker := ""


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(Desk.new())
	_stage.size = STAGE
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.draw.connect(_draw_stage)
	add_child(_stage)
	add_child(sounds)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(_delta: float) -> void:
	_stage.position = (size - STAGE) / 2.0


func _draw_stage() -> void:
	var tab := CutPaper.make(FOLDER.lightened(0.1))
	tab.edge = UiLook.KRAFT_EDGE
	tab.corner = 14.0
	tab.edge_width = 2.2
	_stage.draw_style_box(tab, Rect2(34, 5, 440, 60))
	var folder := CutPaper.make(FOLDER)
	folder.edge = UiLook.KRAFT_EDGE
	folder.edge_width = 2.2
	folder.corner = 12.0
	folder.shadow = 12.0
	_stage.draw_style_box(folder, Rect2(14, 38, 1124, 604))
	var paper := CutPaper.make(Color("fffaf0"))
	paper.shadow = 0.0
	paper.corner = 3.0
	paper.edge = UiLook.BLOOD
	_stage.draw_style_box(paper, Rect2(52, 10, 404, 25))
	_stage.draw_string(UiLook.heading(), Vector2(58, 28), _sticker, HORIZONTAL_ALIGNMENT_CENTER, 392, 15, UiLook.INK)


func _words(text: String, font_size: int, at: Rect2, color := UiLook.INK, fat := true, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var made := UiLook.ink_label(text, font_size, color, fat)
	made.position = at.position
	made.size = at.size
	made.horizontal_alignment = align
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(made)
	return made


## Like _words, but goes on in the next line.
func _story(text: String, font_size: int, at: Rect2, color := UiLook.INK, fat := false, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var made := _words("", font_size, at, color, fat, align)
	made.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	made.custom_minimum_size.x = at.size.x
	made.text = text
	made.size = at.size
	return made


func _sheet(at: Rect2, look: CutPaper) -> Panel:
	var made := Panel.new()
	made.add_theme_stylebox_override("panel", look)
	made.position = at.position
	made.size = at.size
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(made)
	return made


func _button(what: String, words: String, style: String, place: Rect2) -> Button:
	var button := Button.new()
	button.name = what
	button.text = words
	button.theme_type_variation = style
	button.position = place.position
	button.size = place.size
	button.focus_mode = Control.FOCUS_NONE
	UiLook.make_lively(button)
	_stage.add_child(button)
	return button


func _photo(caption: String, texture: Texture2D, room: Vector2, at: Vector2, turn: float, holder: String) -> void:
	var photo := Polaroid.new(caption, texture, room, turn)
	photo.position = at
	photo.holder = holder
	_stage.add_child(photo)
	pictures.append(photo.picture)


## What was carried, each with a stamp that comes down. Returns when the last one did.
func _add_results(results: Array, at: Rect2, row: float, first: float, each: float) -> float:
	for i in results.size():
		var y := at.position.y + i * row
		var thing := _words(str(results[i]["name"]).capitalize(), 16, Rect2(at.position.x, y, at.size.x - 116.0, row), UiLook.INK, false)
		thing.add_theme_font_override("font", UiLook.handwriting())
		thing.clip_text = true
		var stamp := InkStamp.new(results[i]["grade"], STAMPS[results[i]["grade"]], 14, 0.05 * sin(i * 2.3 + 0.8))
		stamp.position = Vector2(at.end.x - 58.0 + 5.0 * sin(i * 1.7), y + row / 2.0) - stamp.size / 2.0
		_stage.add_child(stamp)
		_slam(stamp, first + i * each, -7.0)
	return first + results.size() * each


func _slam(stamp: InkStamp, after: float, volume: float) -> void:
	stamp.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_interval(after)
	tween.tween_callback(stamp.slam)
	tween.tween_interval(0.15)
	tween.tween_callback(func(): sounds.play("thud", volume, 0.12))


func _appear(what: Control, after: float) -> void:
	what.modulate.a = 0.0
	create_tween().tween_property(what, "modulate:a", 1.0, 0.15).set_delay(after)


## For guests, in the place of the big button.
func _wait_note(words: String, place: Rect2) -> void:
	var look := UiLook.paper("note")
	look.tape = ["tl", "tr"]
	_sheet(place, look)
	var wait := _words(words, 17, place, UiLook.INK, true, HORIZONTAL_ALIGNMENT_CENTER)
	var blink := wait.create_tween().set_loops()
	blink.tween_property(wait, "modulate:a", 0.45, 0.8)
	blink.tween_property(wait, "modulate:a", 1.0, 0.8)


func _add_menu_button(place: Rect2) -> void:
	_button("Menu", "Menu", "SmallTab", place).pressed.connect(func(): menu_pressed.emit())


## Boxes for the strikes of a night, crossed out one by one.
static func draw_strikes(on: CanvasItem, at: Vector2, count: int, box: float, newest := 1.0) -> void:
	for i in LongNight.STRIKES:
		var room := Rect2(at + Vector2(i * box * 1.25, 0), Vector2.ONE * box)
		on.draw_rect(room, Color("fffaf0"))
		on.draw_rect(room, UiLook.INK, false, 2.4, true)
		if i < count:
			var far := (box * 0.36) * (newest if i == count - 1 else 1.0)
			var middle := room.get_center()
			for way: Vector2 in [Vector2(1, 0.92), Vector2(1, -1.05)]:
				on.draw_line(middle - way * far, middle + way * far, UiLook.BLOOD, box * 0.17, true)
