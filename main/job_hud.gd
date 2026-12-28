class_name JobHud
extends CanvasLayer
## Photo, timer and results screens for a round.

signal continue_pressed
signal menu_pressed
signal bought

const GRADE_COLORS := {"PERFECT": UiLook.MINT, "CLOSE": UiLook.SUN, "WRONG": UiLook.CORAL}

## A tip goes away once it has been on screen for this long.
const TIP_MS := 9000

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
	_tip.visible = not is_photo_visible() and Time.get_ticks_msec() - _tip_shown < TIP_MS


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
	_corner.hide()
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
