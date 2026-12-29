class_name OutfitPhoto
extends Button
## A small photo of an outfit that was put aside. Click to wear it, or press the button under it to put today's outfit there.

signal wear
signal keep

const WIDE := Vector2(70, 98)

var _picture: LookPicture
var _is_empty := true
var _number := 0
var _save := Button.new()


func _init(number: int) -> void:
	_number = number
	name = "Outfit%d" % (number + 1)
	theme_type_variation = "Ghost"
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = WIDE
	for look in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		add_theme_stylebox_override(look, StyleBoxEmpty.new())
	_picture = LookPicture.new()
	add_child(_picture)
	pressed.connect(func(): wear.emit())
	offset_transform_enabled = true
	offset_transform_pivot_ratio = Vector2(0.5, 1.0)
	offset_transform_rotation = [-0.05, 0.03, -0.02][number % 3]
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	_save.name = "Save"
	_save.text = "Save"
	_save.theme_type_variation = "Ghost"
	_save.focus_mode = Control.FOCUS_NONE
	_save.add_theme_font_size_override("font_size", 13)
	for kind in ["font_color", "font_hover_color", "font_pressed_color"]:
		_save.add_theme_color_override(kind, UiLook.INK if kind == "font_color" else UiLook.RUST)
	for look in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		_save.add_theme_stylebox_override(look, StyleBoxEmpty.new())
	_save.position = Vector2(4, 68)
	_save.size = Vector2(62, 26)
	_save.tooltip_text = "Put what you wear now in this photo"
	_save.pressed.connect(func(): keep.emit())
	add_child(_save)


func show_look(look: Dictionary) -> void:
	_is_empty = look.is_empty()
	tooltip_text = "Put today's outfit aside" if _is_empty else "Wear this again"
	if not _is_empty:
		_picture.shoot(look, "who")
		UiLook.swing(self, 0.12, [-0.05, 0.03, -0.02][_number % 3])
	queue_redraw()


func _draw() -> void:
	var card := CutPaper.make(Color("fffdf8") if is_hovered() else Color("f3ead8"))
	card.corner = 3.0
	card.wobble = 0.6
	card.edge = UiLook.INK if is_hovered() else Color("8f8068")
	card.edge_width = 1.4
	card.shadow = 4.0
	card.grain = 0.2
	draw_style_box(card, Rect2(Vector2.ZERO, WIDE))
	var hole := Rect2(6, 6, 58, 62)
	draw_rect(hole, Color("5b6b8e") if not _is_empty else Color("d8ccb4"))
	if _is_empty:
		draw_string(UiLook.heading(), Vector2(6, 46), str(_number + 1), HORIZONTAL_ALIGNMENT_CENTER, 58, 26, Color(UiLook.FADED, 0.55))
	else:
		var part := LookPicture.PIXELS.y * hole.size.x / hole.size.y
		draw_texture_rect_region(_picture.get_texture(), hole, Rect2((LookPicture.PIXELS.x - part) / 2.0, 0, part, LookPicture.PIXELS.y))
	draw_rect(hole, Color(UiLook.INK, 0.5), false, 1.4)
