class_name JobHud
extends CanvasLayer
## Photo, timer and results screens for a round.

signal continue_pressed
signal menu_pressed
signal bought

const GRADE_COLORS := {"PERFECT": Color(0.798, 0.768, 0.714), "CLOSE": Color(0.86, 0.714, 0.375), "WRONG": Color(1, 0.4, 0.35)}

var _photo := TextureRect.new()
var _status := _label(24)
var _help := _label(18)
var _top := PanelContainer.new()
var _clock := _label(30)
var _facts := _label(16)
var _tip := PanelContainer.new()
var _tip_text := _label(18)
var _results := PanelContainer.new()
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
	background.bg_color = Color(0.069, 0.066, 0.061, 0.97)
	background.set_content_margin_all(16)
	_results.add_theme_stylebox_override("panel", background)
	_results.hide()
	add_child(_results)
	_results.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_magnifier)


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
	_clock.add_theme_color_override("font_color", GRADE_COLORS["WRONG"] if left <= 10 else Color(0.86, 0.722, 0.51))
	_facts.text = "$%d      Tab: peek (%d left)" % [money, peeks]
	_tip.visible = not is_photo_visible()
	_tip_text.text = held if held != "" else tip


func show_photo(texture: Texture2D, can_magnify := false) -> void:
	_magnifier.pictures.assign([_photo] if can_magnify else [])
	_photo.texture = texture
	_photo.show()


func hide_photo() -> void:
	_photo.hide()


func is_photo_visible() -> bool:
	return _photo.visible


func show_results(results: Array, pay: int, any_wrong: bool, lost: String, caught: bool, before: Texture2D, after: Texture2D) -> void:
	set_status("", "")
	_top.hide()
	_tip.hide()
	_magnifier.pictures.clear()
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 8)
	_results.add_child(column)

	var title := _label(30)
	title.text = "CAUGHT! Half pay." if caught else ("They noticed..." if any_wrong else "Nobody will ever know!")
	column.add_child(title)

	var photos := _row(16)
	column.add_child(photos)
	for pair in [["Before", before], ["After you", after]]:
		var side := VBoxContainer.new()
		var caption := _label(16)
		caption.text = pair[0]
		side.add_child(caption)
		var picture := TextureRect.new()
		picture.texture = pair[1]
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.custom_minimum_size = Vector2(400, 225)
		side.add_child(picture)
		_magnifier.pictures.append(picture)
		photos.add_child(side)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 40)
	column.add_child(grid)
	for result in results:
		var line := _label(16)
		line.text = "%s: %s  $%d" % [result["name"].capitalize(), result["grade"], result["pay"]]
		line.add_theme_color_override("font_color", GRADE_COLORS[result["grade"]])
		grid.add_child(line)

	var total := _label(20)
	total.text = "You earned $%d" % pay
	if lost != "":
		total.text += "    DOWNGRADE: %s is now level %d" % [Career.UPGRADES[lost]["name"], Career.levels[lost]]
		total.add_theme_color_override("font_color", GRADE_COLORS["WRONG"])
	elif any_wrong:
		total.text += "    No upgrades left to lose!"
	column.add_child(total)

	var money := _label(18)
	column.add_child(money)
	var shop := _row(12)
	column.add_child(shop)
	var buttons := {}
	for id in Career.UPGRADES:
		var button := Button.new()
		button.custom_minimum_size = Vector2(270, 56)
		button.pressed.connect(func():
			if Career.buy(id):
				bought.emit()
			_refresh_shop(buttons, money))
		buttons[id] = button
		shop.add_child(button)
	_refresh_shop(buttons, money)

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
		button.custom_minimum_size = Vector2(200, 46)
		button.pressed.connect(func(): action[1].emit())
		actions.add_child(button)
	_results.show()


func _refresh_shop(buttons: Dictionary, money: Label) -> void:
	money.text = "You have $%d" % Career.money
	for id in buttons:
		var info: Dictionary = Career.UPGRADES[id]
		var price := "MAX" if Career.levels[id] >= Career.MAX_LEVEL else "$%d" % Career.cost(id)
		buttons[id].text = "%s (level %d)  %s\n%s" % [info["name"], Career.levels[id], price, info["info"]]
		buttons[id].disabled = not Career.can_buy(id)


func _add_work_panels() -> void:
	add_child(_top)
	_top.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_top.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_top.offset_top = 14
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.add_child(_clock)
	box.add_child(_facts)
	_top.add_child(box)
	_top.hide()
	add_child(_tip)
	_tip.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_tip.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_tip.offset_top = 122
	_tip.add_child(_tip_text)
	_tip.hide()


static func _row(separation: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", separation)
	return row


static func _label(font_size: int) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	return label
