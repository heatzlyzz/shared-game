class_name Magnifier
extends Control
## Magnifying glass with a wooden handle that follows the mouse over photos.

const DIAMETER := 280.0
const ZOOM := 3.0

## Photos it works on. Hidden ones are skipped.
var pictures: Array[TextureRect] = []

var _glass := ColorRect.new()


func _init() -> void:
	size = Vector2(DIAMETER, DIAMETER)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glass.size = size
	_glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glass.material = ShaderMaterial.new()
	_glass.material.shader = preload("res://main/magnifier.gdshader")
	add_child(_glass)
	hide()


func _process(_delta: float) -> void:
	var mouse := get_viewport().get_mouse_position()
	hide()
	for picture in pictures:
		if not is_instance_valid(picture) or not picture.is_visible_in_tree() or picture.texture == null:
			continue
		var shown := _shown_rect(picture)
		# The photo may lie crooked.
		var at := picture.get_global_transform().affine_inverse() * mouse
		if shown.has_point(at):
			position = mouse - size / 2.0
			_glass.material.set_shader_parameter("photo", picture.texture)
			_glass.material.set_shader_parameter("center", (at - shown.position) / shown.size)
			_glass.material.set_shader_parameter("span", size / shown.size / ZOOM)
			show()
			return


## The handle goes to the lower right, and the glass throws a shadow on the table.
func _draw() -> void:
	var middle := size / 2.0
	draw_circle(middle + Vector2(5, 9), DIAMETER / 2.0, Color(0.04, 0.02, 0.08, 0.35), true, -1.0, true)
	draw_set_transform(middle, PI / 4.0)
	var from := DIAMETER / 2.0 - 5.0
	_stick(Rect2(from + 4, -13, 142, 26).grow(3), Color(0.04, 0.02, 0.08, 0.3), Vector2(8, 4))
	_stick(Rect2(from, -10, 24, 20), Color("8a5a1c"))
	_stick(Rect2(from + 20, -14, 118, 28), Color("3c1d14"))
	_stick(Rect2(from + 23, -11, 112, 22), Color("9c3f28"))
	draw_line(Vector2(from + 32, -5), Vector2(from + 122, -5), Color(1, 0.8, 0.6, 0.5), 4.0, true)
	for i in 4:
		draw_line(Vector2(from + 54 + i * 15, -11), Vector2(from + 54 + i * 15, 11), Color("6a2418"), 3.0, true)
	draw_set_transform(Vector2.ZERO)


func _stick(rect: Rect2, color: Color, offset := Vector2.ZERO) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(int(minf(rect.size.x, rect.size.y) / 2.0))
	rect.position += offset
	draw_style_box(box, rect)


## Where the photo really is in its own frame, without the empty bars around it.
static func _shown_rect(picture: TextureRect) -> Rect2:
	var photo := picture.texture.get_size()
	var shown := photo * minf(picture.size.x / photo.x, picture.size.y / photo.y)
	return Rect2((picture.size - shown) / 2.0, shown)
