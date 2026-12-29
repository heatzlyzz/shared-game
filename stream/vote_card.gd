class_name VoteCard
extends CanvasLayer
## A paper card for the viewers: three things that can happen, how many want each, and how long is left.

const COLORS: Array[Color] = [Color("e2574c"), Color("2f9e8f"), Color("e0a526")]

var _card := PanelContainer.new()
var _title: Label
var _names: Array[Label] = []
var _numbers: Array[Label] = []
var _bars: Array[ProgressBar] = []
var _rows: Array[Control] = []
var _clock := ProgressBar.new()
var _tween: Tween


func _init() -> void:
	layer = 3
	_card.add_theme_stylebox_override("panel", UiLook.paper())
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_card)
	_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_card.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_card.grow_vertical = Control.GROW_DIRECTION_BOTH
	_card.offset_right = -16
	_card.offset_top += 26 # below the note beside a photo
	_card.offset_bottom += 26
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 3)
	list.custom_minimum_size.x = 226
	_card.add_child(list)
	_title = UiLook.ink_label("CHAT DECIDES", 18, UiLook.BLOOD)
	list.add_child(_title)
	for i in 3:
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 0)
		list.add_child(row)
		_rows.append(row)
		var words := HBoxContainer.new()
		words.add_theme_constant_override("separation", 7)
		row.add_child(words)
		words.add_child(UiLook.chip(str(i + 1), COLORS[i], 16, Color.WHITE))
		var called := UiLook.ink_label("", 14, UiLook.INK, false)
		called.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		called.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		words.add_child(called)
		_names.append(called)
		var number := UiLook.ink_label("0", 16)
		words.add_child(number)
		_numbers.append(number)
		var bar := _bar(COLORS[i], 7)
		row.add_child(bar)
		_bars.append(bar)
	_clock = _bar(UiLook.INK, 4)
	list.add_child(_clock)
	hide()


func open(names: Array) -> void:
	if _tween:
		_tween.kill()
	_title.text = "CHAT DECIDES: type 1, 2, 3"
	for i in 3:
		_names[i].text = names[i]
		_rows[i].modulate = Color.WHITE
	show_counts(PackedInt32Array([0, 0, 0]), 1.0)
	_card.modulate.a = 1.0
	_clock.show()
	_card.reset_size()
	show()
	UiLook.pop(_card)


func show_counts(counts: PackedInt32Array, part_left: float) -> void:
	var sum := maxi(1, counts[0] + counts[1] + counts[2])
	for i in 3:
		_numbers[i].text = str(counts[i])
		_bars[i].value = lerpf(_bars[i].value, float(counts[i]) / sum, 0.2)
	_clock.value = part_left


## Shows who is to blame, and goes away.
func close(winner: int, voter: String) -> void:
	_clock.hide()
	_title.text = "Chat is asleep too" if winner < 0 else ("Blame %s!" % voter if voter != "" else "Chat has spoken!")
	for i in 3:
		_rows[i].modulate = Color.WHITE if i == winner else Color(1, 1, 1, 0.3)
	_tween = create_tween()
	_tween.tween_interval(4.0)
	_tween.tween_property(_card, "modulate:a", 0.0, 0.4)
	_tween.tween_callback(hide)


func _bar(color: Color, height: float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.max_value = 1.0
	bar.step = 0.001
	bar.show_percentage = false
	bar.custom_minimum_size.y = height
	for part: Array in [["fill", color], ["background", Color(UiLook.INK, 0.13)]]:
		var box := StyleBoxFlat.new()
		box.bg_color = part[1]
		box.set_corner_radius_all(3)
		bar.add_theme_stylebox_override(part[0], box)
	return bar
