class_name TrophyPage
extends VBoxContainer
## The sticker album with all trophies. Point at one to read about it, click a new one to collect its money.

signal collected

const COLUMNS := 9
const CELL := Vector2(64.5, 112)

var _title := UiLook.ink_label("", 23, UiLook.INK)
var _state := UiLook.ink_label("", 17, UiLook.RUST)
var _info := UiLook.ink_label("", 17, UiLook.FADED, false)
var _note := UiIcon.new("trophy", 50)


func _init() -> void:
	add_theme_constant_override("separation", 10)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	add_child(grid)
	for id in Trophies.ALL:
		grid.add_child(_make_button(id))
	add_child(SideSheet.gap())
	add_child(SideSheet.dashes())
	add_child(_make_note())
	_show_count()


## A strip of paper along the bottom, where the one under the mouse is explained.
func _make_note() -> Control:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 62
	row.add_theme_constant_override("separation", 16)
	_note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_note.paint(UiLook.INK, UiLook.SUN)
	row.add_child(_note)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", -5)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var top := HBoxContainer.new()
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_title)
	top.add_child(_state)
	words.add_child(top)
	words.add_child(_info)
	row.add_child(words)
	return row


func _make_button(id: String) -> Button:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = CELL
	button.name = "Trophy_" + id
	for state in ["normal", "hover", "pressed", "hover_pressed"]:
		var spot := CutPaper.make(Color("fff3d6") if state != "normal" else Color(1, 1, 1, 0.0))
		spot.edge = Color(UiLook.FADED, 0.55 if state != "normal" else 0.0)
		spot.shadow = 0.0
		spot.grain = 0.0
		button.add_theme_stylebox_override(state, spot)
	var is_fresh: bool = Career.trophies.get(id, true) == false
	var icon := TrophyIcon.new(Career.trophies.has(id), 66, is_fresh, id)
	button.add_child(icon)
	icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	var title := UiLook.ink_label(Trophies.ALL[id]["name"], 14, UiLook.INK if Career.trophies.has(id) else UiLook.FADED, false)
	title.add_theme_font_size_override("font_size", 13)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_constant_override("line_spacing", -4)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(title)
	title.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	title.offset_top = 70.0 - CELL.y
	var money := UiLook.chip("$%d" % Trophies.ALL[id]["pay"], Color("d93a2b"), 13, Color.WHITE)
	money.mouse_filter = Control.MOUSE_FILTER_IGNORE
	money.visible = is_fresh
	button.add_child(money)
	money.position = Vector2(40, 0)
	button.mouse_entered.connect(_describe.bind(id))
	button.mouse_exited.connect(_show_count)
	button.pressed.connect(func():
		if Career.collect(id):
			icon.is_fresh = false
			money.hide()
			_describe(id)
			_stick(button)
			collected.emit())
	return button


## A stamp comes down on what was just paid.
func _stick(button: Button) -> void:
	var paid := InkStamp.new("PAID", UiLook.LEAF, 24)
	button.add_child(paid)
	paid.position = (CELL - paid.size) / 2.0 - Vector2(0, 14)
	paid.slam()
	var tween := paid.create_tween()
	tween.tween_interval(1.6)
	tween.tween_property(paid, "modulate:a", 0.0, 0.4)
	tween.tween_callback(paid.queue_free)


func _describe(id: String) -> void:
	var trophy: Dictionary = Trophies.ALL[id]
	_title.text = trophy["name"]
	_info.text = trophy["info"]
	_state.text = "Pays $%d" % trophy["pay"]
	if Career.trophies.has(id):
		_state.text = "Won!" if Career.trophies[id] else "Click to collect $%d!" % trophy["pay"]


func _show_count() -> void:
	_title.text = "%d of %d trophies" % [Career.trophies.size(), Trophies.ALL.size()]
	_state.text = ""
	_info.text = "Click the shiny ones to collect their money!" if Trophies.waiting() > 0 else "Point at a sticker to see how to win it."
