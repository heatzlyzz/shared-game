class_name Toasts
extends CanvasLayer
## Slides a card in from the right when a trophy is won. One at a time.

const SHOW_SECONDS := 3.6

var _waiting: Array[String] = []
var _is_showing := false
var _tween: Tween


func _init() -> void:
	layer = 80


## Waits while something important covers the screen.
func _process(_delta: float) -> void:
	var is_covered := get_tree().get_nodes_in_group("covers_toasts").any(func(layer): return layer.visible)
	if is_covered == visible:
		visible = not is_covered
		if _tween and _tween.is_valid():
			if is_covered:
				_tween.pause()
			else:
				_tween.play()


func show_trophy(id: String) -> void:
	_waiting.append(id)
	if not _is_showing:
		_show_next()


func _show_next() -> void:
	if _waiting.is_empty():
		_is_showing = false
		return
	_is_showing = true
	var trophy: Dictionary = Trophies.ALL[_waiting.pop_front()]
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 18, 3, UiLook.SUN))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	card.add_child(row)
	row.add_child(TrophyIcon.new(true, 54))
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", -2)
	row.add_child(words)
	for line in [["Trophy won!", 14, UiLook.MINT], [trophy["name"], 21, UiLook.SUN], ["Collect $%d in the menu" % trophy["pay"], 14, UiLook.CREAM]]:
		var label := UiLook.label(line[1], line[2])
		label.text = line[0]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		words.add_child(label)
	card.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	card.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	card.offset_right = 460
	card.offset_top = 178 # below the tip
	_tween = card.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(card, "offset_right", -20.0, 0.45)
	_tween.tween_interval(SHOW_SECONDS)
	_tween.tween_property(card, "offset_right", 460.0, 0.35).set_ease(Tween.EASE_IN)
	_tween.tween_callback(func():
		card.queue_free()
		_show_next())
