class_name HouseMap
extends Control
## One floor of the house from above on the truck computer, with everybody in it. Needs the skill "map".
## Whoever is on the other floor shows faintly, with an arrow up or down.

## Just below the ceiling.
const HEIGHT := 2.3
const FAINT := 0.35

var job: Job
var story := 0
var view_size := Vector2(960, 540)

var _camera: Camera3D
var _middle := Vector2.ZERO
## How many meters fit from top to bottom.
var _wide := 18.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func aim(camera: Camera3D, the_story := 0) -> void:
	_camera = camera
	story = the_story
	# The same for both floors, so that they line up.
	var house := HousePlan.bounds(job.house_id)
	_middle = house.get_center()
	_wide = maxf(house.size.y + 3.2, (house.size.x + 2.0) * view_size.y / view_size.x)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = _wide
	camera.near = 0.01
	camera.global_transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(_middle.x, HousePlan.UPSTAIRS * story + HEIGHT, _middle.y))


func _process(_delta: float) -> void:
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	if _camera == null or job == null:
		return
	var time := Time.get_ticks_msec() / 1000.0
	for room in job.house.get_node("Rooms").get_children():
		if HousePlan.story_at(room.global_position.y) != story:
			continue
		var at := _spot(room.get_node("PhotoTarget").global_position)
		_tag(at + Vector2(0, -34), Job.room_name(room).capitalize())
	for item in job.items:
		if HousePlan.is_indoors(job.house_id, item.global_position) and _is_here(item.global_position):
			StarRow.star(self, _spot(item.global_position), 8.0, UiLook.INK)
			StarRow.star(self, _spot(item.global_position), 5.6, UiLook.SUN)
	var extras := job.extras
	var owner_is_up := extras.homeowner.visible
	var faces := ExtrasHud.PORTRAITS
	var who: String = extras.homeowner.info.get("who", "grandpa")
	var bed := extras.homeowner.global_position if owner_is_up else extras.homeowner.bedroom
	if owner_is_up and _is_here(bed):
		var way := extras.homeowner.global_basis.z
		var cone := PackedVector2Array([_spot(bed)])
		for i in 9:
			cone.append(_spot(bed + way.rotated(Vector3.UP, lerpf(-0.5, 0.5, i / 8.0)) * 3.0))
		draw_colored_polygon(cone, Color(UiLook.SUN, 0.3))
	_face(bed, faces["%s_%s" % [who, "asleep" if not owner_is_up else ("angry" if extras.homeowner.suspicion > 0.0 else "awake")]], UiLook.CORAL if owner_is_up and fmod(time, 0.6) < 0.3 else UiLook.CREAM)
	_face(extras.dog.global_position, faces[extras.dog.state], UiLook.CREAM)
	for somebody in job.crew.everyone():
		var id := job.crew.id_of(somebody)
		if HousePlan.is_indoors(job.house_id, somebody.global_position) and Net.players.has(id):
			var at := _spot(somebody.global_position)
			var strength := 1.0 if _is_here(somebody.global_position) else FAINT
			draw_circle(at, 9.0, Color(UiLook.INK, strength), true, -1.0, true)
			draw_circle(at, 6.5, Color(UiLook.MINT if id == Net.my_id() else UiLook.SKY, strength), true, -1.0, true)
			_words(at + Vector2(0, 24), Net.players[id]["name"], Color(UiLook.MINT, strength), 13)
			_arrow(at + Vector2(16, 0), somebody.global_position)


func _is_here(at: Vector3) -> bool:
	return HousePlan.story_at(at.y) == story


## Up or down, beside somebody who is on the other floor.
func _arrow(spot: Vector2, at: Vector3) -> void:
	if _is_here(at):
		return
	var way := -1.0 if story == 0 else 1.0
	var points := PackedVector2Array([spot + Vector2(0, 7 * way), spot + Vector2(6, -4 * way), spot + Vector2(-6, -4 * way)])
	draw_colored_polygon(points, UiLook.SUN)


## From a place in the house to a place on this picture.
func _spot(at: Vector3) -> Vector2:
	var across := (at.x - _middle.x) / _wide
	var down := (at.z - _middle.y) / _wide
	return Vector2(size.x / 2.0 + across * size.y, size.y / 2.0 + down * size.y)


func _face(where: Vector3, picture: Texture2D, ring: Color) -> void:
	var at := _spot(where)
	var strength := 1.0 if _is_here(where) else FAINT
	draw_circle(at, 19.0, Color(UiLook.INK, strength), true, -1.0, true)
	draw_circle(at, 17.0, Color(ring, strength), true, -1.0, true)
	draw_circle(at, 14.5, Color(UiLook.NIGHT, strength), true, -1.0, true)
	draw_texture_rect(picture, Rect2(at - Vector2(14, 14), Vector2(28, 28)), false, Color(1, 1, 1, strength))
	_arrow(at + Vector2(25, 0), where)


## The name of a room on a piece of paper.
func _tag(at: Vector2, text: String) -> void:
	var wide := UiLook.heading().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 14.0
	var paper := UiLook.paper("note")
	paper.shadow = 2.0
	paper.corner = 3.0
	draw_style_box(paper, Rect2(at - Vector2(wide / 2.0, 15), Vector2(wide, 21)))
	draw_string(UiLook.heading(), at - Vector2(wide / 2.0, 0), text, HORIZONTAL_ALIGNMENT_CENTER, wide, 13, UiLook.INK)


func _words(at: Vector2, text: String, color: Color, font_size: int) -> void:
	draw_string_outline(UiLook.heading(), at - Vector2(80, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 160, font_size, 6, Color(UiLook.INK, color.a))
	draw_string(UiLook.heading(), at - Vector2(80, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 160, font_size, color)
