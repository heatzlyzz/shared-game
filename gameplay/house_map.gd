class_name HouseMap
extends Control
## The whole house from above on the truck computer, with everybody in it. Needs the skill "map".

## Just below the ceiling.
const HEIGHT := 2.3
const MIDDLE := Vector2(3.4, -3.3)
const WIDE := 18.2

var job: Job
var view_size := Vector2(960, 540)

var _camera: Camera3D


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func aim(camera: Camera3D) -> void:
	_camera = camera
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = WIDE
	camera.near = 0.01
	camera.global_transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(MIDDLE.x, HEIGHT, MIDDLE.y))


func _process(_delta: float) -> void:
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	if _camera == null or job == null:
		return
	var time := Time.get_ticks_msec() / 1000.0
	for room in job.house.get_node("Rooms").get_children():
		var at := _spot(room.get_node("PhotoTarget").global_position)
		_words(at + Vector2(0, -30), Job.room_name(room).capitalize(), UiLook.CREAM, 13)
	for item in job.items:
		if Yard.is_indoors(item.global_position):
			draw_circle(_spot(item.global_position), 3.5, UiLook.SUN, true, -1.0, true)
	var extras := job.extras
	var owner_is_up := extras.homeowner.visible
	var faces := ExtrasHud.PORTRAITS
	var who: String = extras.homeowner.info.get("who", "grandpa")
	var bed := extras.homeowner.global_position if owner_is_up else extras.homeowner.bedroom
	if owner_is_up:
		var way := extras.homeowner.global_basis.z
		var cone := PackedVector2Array([_spot(bed)])
		for i in 9:
			cone.append(_spot(bed + way.rotated(Vector3.UP, lerpf(-0.5, 0.5, i / 8.0)) * 3.0))
		draw_colored_polygon(cone, Color(UiLook.SUN, 0.3))
	_face(_spot(bed), faces["%s_%s" % [who, "asleep" if not owner_is_up else ("angry" if extras.homeowner.suspicion > 0.0 else "awake")]], UiLook.CORAL if owner_is_up and fmod(time, 0.6) < 0.3 else UiLook.CREAM)
	_face(_spot(extras.dog.global_position), faces[extras.dog.state], UiLook.CREAM)
	for somebody in job.crew.everyone():
		var id := job.crew.id_of(somebody)
		if Yard.is_indoors(somebody.global_position) and Net.players.has(id):
			var at := _spot(somebody.global_position)
			draw_circle(at, 9.0, UiLook.INK, true, -1.0, true)
			draw_circle(at, 6.5, UiLook.MINT if id == Net.my_id() else UiLook.SKY, true, -1.0, true)
			_words(at + Vector2(0, 24), Net.players[id]["name"], UiLook.MINT, 13)


## From a place in the house to a place on this picture.
func _spot(at: Vector3) -> Vector2:
	var across := (at.x - MIDDLE.x) / WIDE
	var down := (at.z - MIDDLE.y) / WIDE
	# The camera shows WIDE meters from top to bottom.
	return Vector2(size.x / 2.0 + across * size.y, size.y / 2.0 + down * size.y)


func _face(at: Vector2, picture: Texture2D, ring: Color) -> void:
	draw_circle(at, 19.0, UiLook.INK, true, -1.0, true)
	draw_circle(at, 17.0, ring, true, -1.0, true)
	draw_circle(at, 14.5, UiLook.NIGHT, true, -1.0, true)
	draw_texture_rect(picture, Rect2(at - Vector2(14, 14), Vector2(28, 28)), false)


func _words(at: Vector2, text: String, color: Color, font_size: int) -> void:
	draw_string_outline(UiLook.heading(), at - Vector2(80, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 160, font_size, 6, UiLook.INK)
	draw_string(UiLook.heading(), at - Vector2(80, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 160, font_size, color)
