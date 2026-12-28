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
		remove_child(child)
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


## A chunky key cap: a light top on a darker block.
func _add_key(key_name: String) -> void:
	var cap := PanelContainer.new()
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := CutPaper.make(Color("fffdf4"), 9, 1)
	box.lip = 4.0
	box.corner = 5.0
	box.wobble = 0.0
	box.edge = UiLook.INK
	box.edge_width = 2.0
	box.shadow = 0.0
	box.content_margin_bottom = 6
	cap.add_theme_stylebox_override("panel", box)
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var label := UiLook.label(maxi(13, font_size - 2), UiLook.INK)
	label.add_theme_constant_override("outline_size", 0)
	label.text = key_name
	cap.add_child(label)
	add_child(cap)
