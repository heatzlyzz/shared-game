class_name JobHud
extends CanvasLayer
## Photo, timer and results screens for a round.

## A skill can change what the upgrades cost.
signal skills_changed
signal continue_pressed
signal menu_pressed
signal bought
signal leveled

const GRADE_COLORS := {"PERFECT": UiLook.MINT, "CLOSE": UiLook.SUN, "WRONG": UiLook.CORAL}

## A tip goes away once it has been on screen for this long.
const TIP_MS := 9000

## Hot or cold, for who has that skill.
var heat := HeatMeter.new()

var _photo := TextureRect.new()
var _status := _label(24)
var _help := KeyHints.new(18)
var _top := PanelContainer.new()
var _clock := _label(36)
var _money := _label(20)
var _facts := KeyHints.new(16)
var _corner := VBoxContainer.new()
var _tip := PanelContainer.new()
var _tip_text := KeyHints.new(18)
var _tip_shown := 0
var _results := PanelContainer.new()
var _card := PanelContainer.new()
var _magnifier := Magnifier.new()


func _ready() -> void:
	_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_photo.hide()
	add_child(_photo)
	_photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var top := VBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_top = 12
	top.add_child(_status)
	top.add_child(_help)
	_add_work_panels()
	var background := StyleBoxFlat.new()
	background.bg_color = Color(UiLook.INK, 0.97)
	background.set_content_margin_all(16)
	_results.add_theme_stylebox_override("panel", background)
	_results.hide()
	add_child(_results)
	_results.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_magnifier)
	add_child(heat)
	heat.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	heat.grow_horizontal = Control.GROW_DIRECTION_BOTH
	heat.offset_top = 40
	heat.offset_bottom = 40


func set_status(status: String, help: String) -> void:
	_status.text = status
	_help.text = help


## While working: the time until sunrise, money, looks at the photo left, and what to do next.
func set_work(seconds: float, money: int, peeks: int, held: String, tip: String) -> void:
	var left := maxi(0, ceili(seconds))
	_status.text = ""
	_help.text = ""
	_top.show()
	_clock.text = "%d:%02d" % [floori(left / 60.0), left % 60]
	_clock.add_theme_color_override("font_color", GRADE_COLORS["WRONG"] if left <= 10 else UiLook.CREAM)
	_corner.show()
	_money.text = "$%d" % money
	_facts.text = "[Tab] photo x%d" % peeks
	var line := held if held != "" else tip
	if _tip_text.text != line:
		_tip_text.text = line
		_tip_shown = Time.get_ticks_msec()
	_tip.visible = line != "" and not is_photo_visible() and Time.get_ticks_msec() - _tip_shown < TIP_MS


func show_photo(texture: Texture2D, can_magnify := false) -> void:
	_magnifier.pictures.assign([_photo] if can_magnify else [])
	_photo.texture = texture
	_photo.show()


## Names of the things to look for, and pairs of a title and a line about tonight.
func show_job_card(names: Array[String], notes: Array) -> void:
	for old in _card.get_children():
		old.queue_free()
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	_card.add_child(column)
	var row := _row(8)
	column.add_child(row)
	var find := UiLook.label(16, UiLook.CREAM)
	find.text = "Find in the photo:"
	row.add_child(find)
	for thing in names:
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", _chip(UiLook.SUN))
		var words := UiLook.label(15, UiLook.INK)
		words.add_theme_constant_override("outline_size", 0)
		words.text = thing
		chip.add_child(words)
		row.add_child(chip)
	for note in notes:
		var twist := _row(10)
		column.add_child(twist)
		var tonight := UiLook.label(16, UiLook.PINK)
		tonight.text = note[0]
		twist.add_child(tonight)
		var about := UiLook.label(15, UiLook.CREAM, false)
		about.text = note[1]
		twist.add_child(about)
	_card.size = Vector2.ZERO
	_card.show()


func hide_photo() -> void:
	_card.hide()
	_photo.hide()


func is_photo_visible() -> bool:
	return _photo.visible


func show_results(results: Array, pay: int, lost: String, caught: bool, stars: Array[bool], before: Texture2D, after: Texture2D, xp := 0, is_insured := false) -> void:
	var any_wrong := not stars[0]
	set_status("", "")
	_top.hide()
	_corner.hide()
	_tip.hide()
	heat.stop()
	_magnifier.pictures.clear()
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 6)
	_results.add_child(column)

	var title := UiLook.label(32, UiLook.CORAL if caught or any_wrong else UiLook.SUN)
	title.text = ("Caught! Your lawyer saved most of the pay." if Skills.has("lawyer") else "Caught! Only half pay.") if caught else ("They noticed something..." if any_wrong else "Nobody will ever know!")
	column.add_child(title)
	column.add_child(StarRow.new(stars, ["Everything back", "All perfect", "Nobody woke up"]))

	var middle := _row(18)
	column.add_child(middle)
	for pair in [["Before", before, -1.5], ["After you", after, 1.5]]:
		middle.add_child(_polaroid(pair[0], pair[1], pair[2]))

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 18, 3))
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	middle.add_child(card)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 2)
	card.add_child(lines)
	for result in results:
		var row := _row(10)
		row.alignment = BoxContainer.ALIGNMENT_BEGIN
		var badge := PanelContainer.new()
		badge.add_theme_stylebox_override("panel", _chip(GRADE_COLORS[result["grade"]]))
		badge.custom_minimum_size.x = 84
		var grade := UiLook.label(13, UiLook.INK)
		grade.add_theme_constant_override("outline_size", 0)
		grade.text = result["grade"].capitalize()
		badge.add_child(grade)
		row.add_child(badge)
		var thing := UiLook.label(15, UiLook.CREAM, false)
		thing.text = result["name"].capitalize()
		thing.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		thing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		thing.custom_minimum_size.x = 128
		row.add_child(thing)
		var earned := UiLook.label(16, UiLook.SUN if result["pay"] > 0 else Color("8c97c9"))
		earned.text = "$%d" % result["pay"]
		row.add_child(earned)
		lines.add_child(row)
	lines.add_child(HSeparator.new())
	var total := UiLook.label(20, UiLook.SUN)
	total.text = "You earned $%d" % pay
	lines.add_child(total)
	if any_wrong:
		var bad := UiLook.label(14, UiLook.CORAL)
		bad.text = "%s drops to level %d!" % [Career.UPGRADES[lost]["name"], Career.levels[lost]] if lost != "" else ("The un-insurance pays for your mistake!" if is_insured else "No upgrades left to lose!")
		lines.add_child(bad)

	var gains := _row(16)
	column.add_child(gains)
	var money := UiLook.label(18, UiLook.MINT)
	gains.add_child(money)
	gains.add_child(_level_row(xp))
	var shop := _row(12)
	column.add_child(shop)
	var buttons := {}
	for id in Career.UPGRADES:
		var button := Button.new()
		button.custom_minimum_size = Vector2(290, 50)
		button.pressed.connect(func():
			if Career.buy(id):
				bought.emit()
			_refresh_shop(buttons, money))
		buttons[id] = button
		shop.add_child(button)
	_refresh_shop(buttons, money)
	skills_changed.connect(func(): _refresh_shop(buttons, money))

	var actions := _row(12)
	column.add_child(actions)
	var choices := [["Back to the street", continue_pressed], ["Menu", menu_pressed]]
	if not Net.is_host():
		choices.pop_front()
		var wait := _label(16)
		wait.text = "The host picks the next house..."
		actions.add_child(wait)
	for action in choices:
		var button := Button.new()
		button.text = action[0]
		button.custom_minimum_size = Vector2(230, 46)
		if action[1] == continue_pressed:
			button.theme_type_variation = "Gold"
		button.pressed.connect(func(): action[1].emit())
		actions.add_child(button)
	_results.show()


## The level bar filling up, and the way to the skill tree.
func _level_row(xp: int) -> Control:
	var row := _row(12)
	var gained := UiLook.label(18, UiLook.SUN)
	gained.text = "+%d XP" % xp
	row.add_child(gained)
	var bar := XpBar.new(Career.xp - xp, 270)
	row.add_child(bar)
	var button := Button.new()
	button.name = "Skills"
	button.custom_minimum_size = Vector2(190, 40)
	var refresh := func():
		var points := Skills.points()
		button.text = "Skill tree (%d)" % points if points > 0 else "Skill tree"
		button.theme_type_variation = "Gold" if points > 0 else "SmallTab"
	refresh.call()
	button.pressed.connect(func():
		var tree := SkillTree.new()
		tree.closed.connect(refresh)
		tree.closed.connect(func(): skills_changed.emit())
		add_sibling(tree))
	row.add_child(button)
	bar.level_reached.connect(func():
		leveled.emit()
		UiLook.pop(button, 0.5))
	create_tween().tween_callback(func(): bar.grow(xp)).set_delay(0.9)
	return row


## A printed photo with a white edge, lying a little crooked.
func _polaroid(caption: String, texture: Texture2D, turn: float) -> Control:
	var paper := PanelContainer.new()
	var look := UiLook.panel(Color("fffaf0"), 6, 0)
	look.bg_color.a = 1.0
	look.content_margin_left = 10
	look.content_margin_right = 10
	look.content_margin_top = 10
	look.content_margin_bottom = 4
	paper.add_theme_stylebox_override("panel", look)
	paper.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	paper.resized.connect(func(): paper.pivot_offset = paper.size / 2.0)
	paper.rotation_degrees = turn
	# containers put their children straight again
	paper.sort_children.connect(func(): paper.rotation_degrees = turn)
	var side := VBoxContainer.new()
	paper.add_child(side)
	var picture := TextureRect.new()
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.custom_minimum_size = Vector2(368, 207)
	side.add_child(picture)
	_magnifier.pictures.append(picture)
	var words := UiLook.label(17, UiLook.NIGHT)
	words.add_theme_constant_override("outline_size", 0)
	words.text = caption
	side.add_child(words)
	return paper


func _chip(color: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(10)
	box.content_margin_left = 8
	box.content_margin_right = 8
	box.content_margin_top = 2
	box.content_margin_bottom = 2
	return box


func _refresh_shop(buttons: Dictionary, money: Label) -> void:
	money.text = "You have $%d" % Career.money
	for id in buttons:
		var info: Dictionary = Career.UPGRADES[id]
		var price := "MAX" if Career.levels[id] >= Career.MAX_LEVEL else "$%d" % Career.cost(id)
		buttons[id].text = "%s (level %d)  %s\n%s" % [info["name"], Career.levels[id], price, info["info"]]
		buttons[id].disabled = not Career.can_buy(id)


func _add_work_panels() -> void:
	add_child(_top)
	_top.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 26))
	_top.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_top.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_top.offset_top = 18
	_clock.custom_minimum_size.x = 130
	_top.add_child(_clock)
	_top.hide()
	add_child(_corner)
	_corner.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_corner.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_corner.offset_top = 18
	_corner.offset_right = -20
	_corner.add_theme_constant_override("separation", 8)
	var purse := PanelContainer.new()
	purse.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 16, 3, UiLook.SUN))
	purse.size_flags_horizontal = Control.SIZE_SHRINK_END
	_money.add_theme_color_override("font_color", UiLook.SUN)
	purse.add_child(_money)
	_corner.add_child(purse)
	_facts.alignment = BoxContainer.ALIGNMENT_END
	_corner.add_child(_facts)
	_corner.hide()
	add_child(_card)
	_card.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 18, 3))
	_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_card.offset_top = -20
	_card.offset_bottom = -20
	_card.hide()
	add_child(_tip)
	_tip.add_theme_stylebox_override("panel", UiLook.panel(UiLook.INK, 14, 0))
	_tip.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_tip.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_tip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_tip.offset_top = -22
	_tip.offset_bottom = -22
	_tip.add_child(_tip_text)
	_tip.hide()


static func _row(separation: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", separation)
	return row


static func _label(font_size: int) -> Label:
	return UiLook.label(font_size)
