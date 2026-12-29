class_name Toasts
extends CanvasLayer
## Slides a taped card in from the right when a trophy is won. One at a time.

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
	var paper := CutPaper.make(UiLook.PAPER, 18, 10)
	paper.behind = [UiLook.SUN]
	paper.tape = ["tl", "tr"]
	paper.edge_width = 2.0
	card.add_theme_stylebox_override("panel", paper)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	card.add_child(row)
	var sticker := TrophyIcon.new(true, 72, true, Trophies.ALL.find_key(trophy))
	sticker.custom_minimum_size.x = 84
	row.add_child(sticker)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", -2)
	row.add_child(words)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	for line in [["Trophy won!", 15, UiLook.LEAF], [trophy["name"], 23, UiLook.INK], ["Collect $%d in the menu" % trophy["pay"], 15, UiLook.RUST]]:
		words.add_child(UiLook.ink_label(line[0], line[1], line[2]))
	card.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	card.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	card.offset_right = 460
	# Between the looks and the chat of a job. In the menu it stays down, away from the logo and the face of the burglar.
	card.offset_top = get_viewport().get_visible_rect().size.y - 132.0 if get_tree().has_group("low_toasts") else 112.0
	card.offset_transform_enabled = true
	card.offset_transform_rotation = -0.02
	UiLook.swing(card, 0.12, -0.02)
	_tween = card.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(card, "offset_right", -20.0, 0.45)
	_tween.tween_interval(SHOW_SECONDS)
	_tween.tween_property(card, "offset_right", 460.0, 0.35).set_ease(Tween.EASE_IN)
	_tween.tween_callback(func():
		card.queue_free()
		_show_next())
