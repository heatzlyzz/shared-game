class_name LookPicture
extends SubViewport
## A tiny photo studio with your burglar in it, for one picture on a card. Costs nothing until it takes a photo.

## What to look at: the "head", the "body" or "all" of a burglar, how far above its middle, how much fits (in heights of it), and which way to turn.
const VIEWS := {
	"who": ["all", 0.07, 1.22, 0.3], "build": ["all", 0.12, 1.34, 0.3], "hat": ["head", 0.42, 1.62, 0.4], "face": ["head", 0.08, 1.14, 0.3],
	"nose": ["head", 0.0, 0.92, 0.75], "brows": ["head", 0.16, 0.86, 0.12], "hair": ["head", 0.2, 1.42, 0.5], "outfit": ["all", 0.02, 1.08, 0.3], "pattern": ["body", 0.02, 1.02, 0.25],
	"back": ["all", 0.02, 1.08, PI - 0.55], "move": ["all", 0.02, 1.08, 0.3],
}
## Everybody gets the same picture size, but a tall hat needs room.
const PIXELS := Vector2i(330, 270)

var model := Avatar.new()
## Keeps moving, for the card under the mouse.
var is_live := false:
	set(value):
		is_live = value
		render_target_update_mode = SubViewport.UPDATE_ALWAYS if value else SubViewport.UPDATE_ONCE

var _camera := Camera3D.new()
var _slot := "hat"
var _time := 0.0


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	size = PIXELS
	own_world_3d = true
	transparent_bg = true
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(model)
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.environment = Environment.new()
	_camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_camera.environment.ambient_light_color = Color(0.8, 0.8, 1)
	_camera.environment.ambient_light_energy = 0.62
	add_child(_camera)
	for lamp: Array in [[Vector3(-0.65, -0.6, 0), Color(1, 0.94, 0.84), 1.0], [Vector3(-0.4, 2.6, 0), Color(0.6, 0.72, 1), 0.6]]:
		var light := DirectionalLight3D.new()
		light.rotation = lamp[0]
		light.light_color = lamp[1]
		light.light_energy = lamp[2]
		add_child(light)


func _process(delta: float) -> void:
	if not is_live:
		return
	_time += delta
	model.rotation.y = VIEWS[_slot][3] + 0.45 * sin(_time * 2.2)
	model.animate(delta, 0.0)


## Takes a photo of this look, from where that kind of thing is seen best. "move" is one of Emotes.ALL.
func shoot(look: Dictionary, slot: String, move := "") -> void:
	_slot = slot
	_time = 0.0
	model.set_look(look)
	model.rotation.y = VIEWS[slot][3]
	model.emotes = Emotes.new()
	model.emotes.goal = move
	model.face.mood = "calm"
	for i in 45 if move != "" else 6:
		model.animate(0.03, 0.0)
	var box: AABB = Mugshot.measure()[VIEWS[slot][0]]
	var rise := Mugshot.rise(model)
	var fits: float = box.size.y * VIEWS[slot][2]
	# Pictures of everybody show who is small. The others follow the head, or step back for somebody tall.
	if slot in ["who", "build"]:
		rise = 0.0
	elif VIEWS[slot][0] == "all":
		fits += maxf(0.0, rise)
		rise = maxf(0.0, rise) / 2.0
	_camera.position = Vector3(0, box.get_center().y + box.size.y * VIEWS[slot][1] + rise, 4)
	_camera.size = fits
	render_target_update_mode = SubViewport.UPDATE_ONCE
