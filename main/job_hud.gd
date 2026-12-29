class_name JobHud
extends CanvasLayer
## Photo, timer and results screens for a round.

## A skill can change what the upgrades cost.
signal skills_changed
signal continue_pressed
signal menu_pressed
signal bought
signal leveled
## Somebody clicked a small photo, or the button beside the large one.
signal photo_picked(index: int)
signal photo_button_pressed

## A tip goes away once it has been on screen for this long.
const TIP_MS := 9000

## Hot or cold, for who has that skill.
var heat := HeatMeter.new()

var _photo := PhotoDesk.new()
var _clock := AlarmClock.new("until sunrise")
var _money := MoneyTag.new()
var _peeks := Peeks.new()
var _tip := PanelContainer.new()
var _tip_text := KeyHints.new(17)
var _tip_shown := 0
var _results := Control.new()
var _magnifier := Magnifier.new()


func _ready() -> void:
	add_child(_photo)
	_photo.picked.connect(func(index): photo_picked.emit(index))
	_photo.button_pressed.connect(func(): photo_button_pressed.emit())
	_add_work_panels()
	_results.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_results.hide()
	add_child(_results)
	_results.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_magnifier)
	add_child(heat)
	heat.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	heat.grow_horizontal = Control.GROW_DIRECTION_BOTH
	heat.offset_top = 40
	heat.offset_bottom = 40


func set_photos(names: Array[String], photos: Array[Texture2D]) -> void:
	_photo.set_rooms(names, photos)


## While looking at photos, see PhotoDesk.update().
func set_look(seconds: float, time: LookTime, button: String, is_waiting: bool, help: String) -> void:
	_photo.update(seconds, time, button, is_waiting, help)


func rooms_seen() -> int:
	return _photo.seen_count()


## While working: the time until sunrise, money, looks at the photo left, and what to do next.
func set_work(seconds: float, money: int, peeks: int, held: String, tip: String) -> void:
	_clock.set_time(seconds)
	_money.set_money(money)
	_peeks.set_count(peeks)
	for part: Control in [_clock, _money, _peeks]:
		part.show()
	var line := held if held != "" else tip
	if _tip_text.text != line:
		_tip_text.text = line
		_tip.reset_size()
		_tip_shown = Time.get_ticks_msec()
	_tip.visible = line != "" and not is_photo_visible() and Time.get_ticks_msec() - _tip_shown < TIP_MS


## The photo of one room: on the table before the work, or held up while working.
func show_photo(index: int, is_on_table := false) -> void:
	_photo.show_photo(index, is_on_table)
	_magnifier.pictures.assign([_photo.picture])


## Names of the things to look for, and pairs of a title and a line about tonight.
func show_job_card(title: String, room: String, names: Array[String], notes: Array) -> void:
	_photo.write_note(title, room, names, notes)


func hide_photo() -> void:
	_photo.hide()


func is_photo_visible() -> bool:
	return _photo.visible


func show_results(results: Array, pay: int, lost: String, caught: bool, stars: Array[bool], before: Texture2D, after: Texture2D, xp := 0, is_insured := false, complaints := []) -> void:
	var file := CaseFile.new()
	show_page(file)
	file.fill(results, pay, lost, caught, stars, before, after, xp, is_insured, complaints)
	file.next_pressed.connect(func(): continue_pressed.emit())
	file.menu_pressed.connect(func(): menu_pressed.emit())
	file.bought.connect(func(): bought.emit())
	file.leveled.connect(func(): leveled.emit())
	file.skills_pressed.connect(func():
		var tree := SkillTree.new()
		tree.closed.connect(func():
			file.refresh()
			skills_changed.emit())
		add_sibling(tree))
	show_pictures(file.pictures)


## Puts a page over everything, instead of what was there before.
func show_page(page: Control) -> void:
	for part: Control in [_clock, _money, _peeks, _tip]:
		part.hide()
	heat.stop()
	for old in _results.get_children():
		old.queue_free()
	_results.add_child(page)
	_results.show()


## For the magnifying glass.
func show_pictures(pictures: Array[TextureRect]) -> void:
	_magnifier.pictures.assign(pictures)


func _add_work_panels() -> void:
	add_child(_clock)
	_clock.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_clock.position.y += 4
	add_child(_money)
	_money.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_money.position += Vector2(-18, 12)
	add_child(_peeks)
	_peeks.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_peeks.position += Vector2(-18, 64)
	add_child(_tip)
	var note := UiLook.paper("note")
	note.tape = ["tl", "tr"]
	note.content_margin_left = 30
	note.content_margin_right = 30
	_tip.add_theme_stylebox_override("panel", note)
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_tip.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_tip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_tip.offset_top = -14
	_tip.offset_bottom = -14
	_tip_text.on_paper = true
	_tip.add_child(_tip_text)
	for part: Control in [_clock, _money, _peeks, _tip]:
		part.hide()


## How many looks at the photo are left, as little photos.
class Peeks extends Control:
	var _count := -1

	func _init() -> void:
		size = Vector2(150, 44)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var key := KeyHints.new(15)
		key.on_paper = true
		key.text = "[Tab]"
		key.name = "Key"
		add_child(key)

	func set_count(count: int) -> void:
		if count != _count:
			_count = count
			queue_redraw()

	func _draw() -> void:
		var shown := maxi(1, _count)
		var wide := 66.0 + (28.0 + (shown - 1) * 15.0 if _count > 0 else 72.0)
		var from := size.x - wide
		var paper := UiLook.paper("note")
		draw_style_box(paper, Rect2(from, 2, wide, 38))
		get_node("Key").position = Vector2(from + 9, 6)
		if _count <= 0:
			draw_string(UiLook.heading(), Vector2(from + 58, 26), "no looks", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UiLook.FADED)
			return
		for i in _count:
			draw_set_transform(Vector2(from + 73 + i * 15, 21), 0.1 * (1.0 if i % 2 else -1.0))
			draw_rect(Rect2(-11, -13, 22, 26), UiLook.INK)
			draw_rect(Rect2(-9, -11, 18, 22), Color("fffdf4"))
			draw_rect(Rect2(-7, -9, 14, 12), Color("5f86c4"))
			draw_colored_polygon(PackedVector2Array([Vector2(-7, 3), Vector2(-1, -4), Vector2(3, 0), Vector2(5, -2), Vector2(7, 3)]), UiLook.LEAF)
		draw_set_transform(Vector2.ZERO)
