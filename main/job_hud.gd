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
const TIP_MS := 7000
## The words under the clock, and the money when it changes, stay this long.
const SHOW_MS := 6000

## Hot or cold, for who has that skill.
var heat := HeatMeter.new()

## The model of the house, before the photos and with [M].
var plan := NightPlan.new()

var _photo := PhotoDesk.new()
var _clock := AlarmClock.new("until sunrise")
var _money := MoneyTag.new()
var _peeks := Peeks.new()
var _tip := PanelContainer.new()
var _tip_text := KeyHints.new(17)
var _tip_shown := 0
var _work_since := 0
var _money_shown := -SHOW_MS
var _last_money := -1
## Strikes and houses, only in a Long Night.
var _night := NightTag.new()
var _results := Control.new()
var _magnifier := Magnifier.new()


func _ready() -> void:
	# A trophy waits until the photo is away, or it would lie on the list.
	_photo.add_to_group("covers_toasts")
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
	add_child(plan)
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
	var now := Time.get_ticks_msec()
	if _last_money < 0:
		_work_since = now
	elif money != _last_money:
		_money_shown = now
	_last_money = money
	_clock.words = "until sunrise" if now - _work_since < SHOW_MS else ""
	_money.set_money(money)
	_money.visible = now - _money_shown < SHOW_MS
	_peeks.set_count(peeks)
	_clock.show()
	_peeks.show()
	var line := held if held != "" else tip
	if _tip_text.text != line:
		_tip_text.text = line
		_tip.reset_size()
		_tip_shown = Time.get_ticks_msec()
	heat.modulate.a = 0.0 if is_photo_visible() else 1.0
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
	return _photo.visible or plan.is_open


func show_results(results: Array, pay: int, lost: String, caught: bool, stars: Array[bool], before: Texture2D, after: Texture2D, xp := 0, is_insured := false, complaints := [], dare := 0, doctor := 0) -> void:
	var file := CaseFile.new()
	show_page(file)
	file.dare = dare
	file.doctor = doctor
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
	for part: Control in [_clock, _money, _peeks, _tip, _night]:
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
	_money.position += Vector2(-18, 58)
	add_child(_peeks)
	_peeks.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_peeks.position += Vector2(-18, 12)
	add_child(_night)
	_night.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_night.position += Vector2(-18, 58)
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
	for part: Control in [_clock, _money, _peeks, _tip, _night]:
		part.hide()


## In a Long Night: which house this is, and the strikes so far. The money comes to lie over it when it changes.
func show_night(number: int, strikes: int) -> void:
	_night.set_night(number, strikes)


class NightTag extends Control:
	var _number := 0
	var _strikes := 0

	func _init() -> void:
		custom_minimum_size = Vector2(172, 40)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_night(number: int, strikes: int) -> void:
		_number = number
		_strikes = strikes
		show()
		queue_redraw()

	func _draw() -> void:
		draw_style_box(UiLook.paper("note"), Rect2(0, 0, size.x, 36))
		draw_string(UiLook.heading(), Vector2(12, 24), "House %d" % _number, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UiLook.INK)
		NightPage.draw_strikes(self, Vector2(89, 8), _strikes, 20.0)


## How many looks at the photo are left: a photo with a number.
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
		var wide := 134.0 if _count > 0 else 138.0
		var from := size.x - wide
		var paper := UiLook.paper("note")
		draw_style_box(paper, Rect2(from, 2, wide, 38))
		get_node("Key").position = Vector2(from + 9, 6)
		if _count <= 0:
			draw_string(UiLook.heading(), Vector2(from + 58, 26), "no looks", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UiLook.FADED)
			return
		for i in mini(_count, 2):
			draw_set_transform(Vector2(from + 76 - i * 4, 21), 0.12 - i * 0.2)
			draw_rect(Rect2(-11, -13, 22, 26), UiLook.INK)
			draw_rect(Rect2(-9, -11, 18, 22), Color("fffdf4"))
			draw_rect(Rect2(-7, -9, 14, 12), Color("5f86c4"))
			draw_colored_polygon(PackedVector2Array([Vector2(-7, 3), Vector2(-1, -4), Vector2(3, 0), Vector2(5, -2), Vector2(7, 3)]), UiLook.LEAF)
		draw_set_transform(Vector2.ZERO)
		draw_string(UiLook.heading(), Vector2(from + 95, 28), "x%d" % _count, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UiLook.INK)
