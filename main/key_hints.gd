class_name KeyHints
extends HBoxContainer
## A line of help where keys look like keys: "[E] open the window   [Q] treat".

var font_size := 18
## Dark words, for on paper.
var on_paper := false
var text := "":
	set(value):
		if value != text:
			text = value
			_rebuild()


func _init(size_of_font := 18) -> void:
	font_size = size_of_font
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 7)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _rebuild() -> void:
	for child in get_children():
		child.queue_free()
	for piece in text.split("["):
		var parts := piece.split("]")
		if parts.size() == 2:
			_add_key(parts[0])
		var words := parts[-1].strip_edges()
		if words != "":
			var label := UiLook.label(font_size, UiLook.INK if on_paper else UiLook.CREAM, false)
			if on_paper:
				label.add_theme_constant_override("outline_size", 0)
			label.text = words + ("  " if parts.size() == 2 else "")
			add_child(label)


func _add_key(key_name: String) -> void:
	var cap := PanelContainer.new()
	var box := UiLook.panel(UiLook.CREAM, 7, 0)
	box.bg_color = UiLook.CREAM
	box.border_width_bottom = 4
	box.border_color = Color("c9a672")
	box.shadow_size = 0
	box.content_margin_left = 9
	box.content_margin_right = 9
	box.content_margin_top = 1
	box.content_margin_bottom = 4
	cap.add_theme_stylebox_override("panel", box)
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var label := UiLook.label(font_size - 2, UiLook.INK)
	label.add_theme_constant_override("outline_size", 0)
	label.text = key_name
	cap.add_child(label)
	add_child(cap)
