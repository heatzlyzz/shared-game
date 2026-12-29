class_name Mugshot
extends Control
## A polaroid of your burglar in front of the lines that show how tall somebody is.

const WIDE := Vector2(124, 148)
const PICTURE := Rect2(9, 9, 106, 104)

static var _sizes := {}
static var _neck := 0.0

var _view := SubViewport.new()
var _camera := Camera3D.new()
var _model := Avatar.new()
var _name := UiLook.label(16, UiLook.INK, false)


func _init() -> void:
	custom_minimum_size = WIDE
	size = WIDE
	_view.size = PICTURE.size * 3.0
	_view.own_world_3d = true
	_view.transparent_bg = true
	_view.msaa_3d = Viewport.MSAA_4X
	add_child(_view)
	_view.add_child(_model)
	_model.rotation.y = 0.22
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.position.z = 3.0
	_camera.environment = Environment.new()
	_camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_camera.environment.ambient_light_color = Color(0.85, 0.85, 1)
	_camera.environment.ambient_light_energy = 0.7
	_view.add_child(_camera)
	var flash := DirectionalLight3D.new()
	flash.rotation = Vector3(-0.35, -0.25, 0)
	flash.light_color = Color(1, 0.96, 0.88)
	_view.add_child(flash)
	var picture := TextureRect.new()
	picture.texture = _view.get_texture()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.position = PICTURE.position
	picture.size = PICTURE.size
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(picture)
	_name.add_theme_font_override("font", UiLook.handwriting())
	_name.add_theme_constant_override("outline_size", 0)
	_name.position = Vector2(2, PICTURE.end.y + 1.0)
	_name.size = Vector2(WIDE.x - 4.0, WIDE.y - PICTURE.end.y - 4.0)
	add_child(_name)


## Boxes around the "head", the "body" and "all" of a burglar without extras, so that every picture fits the model.
static func measure() -> Dictionary:
	if not _sizes.is_empty():
		return _sizes
	var model := Avatar.new()
	model.set_look({"hat": "none", "face": "none", "outfit": "classic", "back": "none"})
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var place := Transform3D.IDENTITY
		var part: Node = mesh
		var is_shown := true
		while part != model:
			place = part.transform * place
			is_shown = is_shown and part.visible
			part = part.get_parent()
		if not is_shown:
			continue
		var box := place * mesh.get_aabb()
		_sizes["all"] = _sizes["all"].merge(box) if _sizes.has("all") else box
		if mesh.name in ["Head", "Body"]:
			_sizes[String(mesh.name).to_lower()] = box
	_neck = model.shape.neck().y * model.build.y
	model.free()
	var all: AABB = _sizes["all"]
	if not _sizes.has("head"):
		_sizes["head"] = AABB(all.position + Vector3.UP * all.size.y * 0.7, all.size * Vector3(1, 0.3, 1))
	if not _sizes.has("body"):
		_sizes["body"] = AABB(all.position + Vector3.UP * all.size.y * 0.27, all.size * Vector3(1, 0.48, 1))
	return _sizes


## How much higher this one carries their head than the plain burglar of measure(). Short people have less than 0.
static func rise(model: Avatar) -> float:
	measure()
	return model.shape.neck().y * model.build.y - _neck


## Takes a new photo.
func take(look: Dictionary) -> void:
	_model.set_look(look)
	var head: AABB = measure()["head"]
	_camera.position.y = head.get_center().y + head.size.y * 0.15 + rise(_model)
	_camera.size = head.size.y * 2.14
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	_name.text = Burglars.ALL[look.get("who", Burglars.ROOKIE)]["name"]
	_name.add_theme_font_size_override("font_size", 16 if _name.text.length() < 12 else 14)


func _draw() -> void:
	var card := CutPaper.make(Color("fffdf8"))
	card.corner = 3.0
	card.wobble = 0.7
	card.edge = Color("b3a68f")
	card.edge_width = 1.2
	card.shadow = 5.0
	card.tape = ["top"]
	card.grain = 0.3
	draw_style_box(card, Rect2(Vector2.ZERO, WIDE))
	draw_rect(PICTURE, Color("7f93b8"))
	for i in 6:
		var y := PICTURE.position.y + 10.0 + i * 17.0
		draw_rect(Rect2(PICTURE.position.x, y, PICTURE.size.x, 8.5), Color("94a7c9"))
		draw_line(Vector2(PICTURE.position.x, y), Vector2(PICTURE.position.x + (15 if i % 2 else 9), y), UiLook.INK, 1.4)
	draw_rect(PICTURE, Color(UiLook.INK, 0.55), false, 1.6)
