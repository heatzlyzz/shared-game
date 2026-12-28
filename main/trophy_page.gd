class_name TrophyPage
extends VBoxContainer
## All trophies in the start menu. Point at one to read about it, click a new one to collect its money.

signal collected

var _title := UiLook.label(18, UiLook.SUN)
var _info := UiLook.label(14, UiLook.CREAM, false)


func _init() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 4)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 7)
	grid.add_theme_constant_override("v_separation", 7)
	add_child(grid)
	for id in Trophies.ALL:
		grid.add_child(_make_button(id))
	add_child(_title)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.custom_minimum_size = Vector2(330, 42)
	add_child(_info)
	_show_count()


func _make_button(id: String) -> Button:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(50, 58)
	var icon := TrophyIcon.new(Career.trophies.has(id), 38, Career.trophies.get(id, true) == false)
	button.add_child(icon)
	icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_paint(button, id)
	button.mouse_entered.connect(_describe.bind(id))
	button.mouse_exited.connect(_show_count)
	button.pressed.connect(func():
		if Career.collect(id):
			_paint(button, id)
			icon.is_fresh = false
			_describe(id)
			collected.emit())
	return button


## New ones glow until they are collected.
func _paint(button: Button, id: String) -> void:
	button.theme_type_variation = "Gold" if Career.trophies.get(id, true) == false else "SmallTab"


func _describe(id: String) -> void:
	var trophy: Dictionary = Trophies.ALL[id]
	_title.text = trophy["name"]
	var state := "Pays $%d" % trophy["pay"]
	if Career.trophies.has(id):
		state = "Won!" if Career.trophies[id] else "Click to collect $%d!" % trophy["pay"]
	_info.text = "%s  %s" % [trophy["info"], state]


func _show_count() -> void:
	_title.text = "%d of %d trophies" % [Career.trophies.size(), Trophies.ALL.size()]
	_info.text = "Click the shiny ones to collect their money!" if Trophies.waiting() > 0 else "Point at a trophy to see how to win it."
