class_name Magnifier
extends ColorRect
## Magnifying glass that follows the mouse over photos.

const DIAMETER := 280.0
const ZOOM := 3.0

## Photos it works on. Hidden ones are skipped.
var pictures: Array[TextureRect] = []


func _init() -> void:
	size = Vector2(DIAMETER, DIAMETER)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	material = ShaderMaterial.new()
	material.shader = preload("res://main/magnifier.gdshader")
	hide()


func _process(_delta: float) -> void:
	var mouse := get_viewport().get_mouse_position()
	hide()
	for picture in pictures:
		if not picture.is_visible_in_tree() or picture.texture == null:
			continue
		var shown := _shown_rect(picture)
		if shown.has_point(mouse):
			position = mouse - size / 2.0
			material.set_shader_parameter("photo", picture.texture)
			material.set_shader_parameter("center", (mouse - shown.position) / shown.size)
			material.set_shader_parameter("span", size / shown.size / ZOOM)
			show()
			return


## Where the photo really is, without the empty bars around it.
static func _shown_rect(picture: TextureRect) -> Rect2:
	var area := picture.get_global_rect()
	var photo := picture.texture.get_size()
	var shown := photo * minf(area.size.x / photo.x, area.size.y / photo.y)
	return Rect2(area.position + (area.size - shown) / 2.0, shown)
