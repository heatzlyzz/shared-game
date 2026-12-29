class_name PcBox
extends StyleBox
## A raised or pushed-in block, the way the truck computer draws its buttons and windows.

var color := Color("d9d2c3")
var is_in := false


static func make(fill: Color, pushed := false, sides := 10.0, ends := 5.0) -> PcBox:
	var box := PcBox.new()
	box.color = fill
	box.is_in = pushed
	box.content_margin_left = sides
	box.content_margin_right = sides
	box.content_margin_top = ends
	box.content_margin_bottom = ends
	return box


func _draw(to: RID, rect: Rect2) -> void:
	var light := color.lightened(0.55)
	var dark := color.darkened(0.45)
	RenderingServer.canvas_item_add_rect(to, rect, UiLook.INK)
	var face := rect.grow(-2.0)
	RenderingServer.canvas_item_add_rect(to, face, dark if is_in else light)
	RenderingServer.canvas_item_add_rect(to, Rect2(face.position + Vector2(3, 3), face.size - Vector2(3, 3)), light if is_in else dark)
	RenderingServer.canvas_item_add_rect(to, face.grow(-3.0), color)
