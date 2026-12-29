class_name CrewPhoto
extends SubViewport
## Everybody together in one picture, proud of themselves.

const GESTURES := ["cheer", "hero"]
const APART := 0.82

var _burglars: Array[Avatar] = []


func _init(room: Vector2, looks: Array, is_happy: bool, wall := UiLook.SKY) -> void:
	size = Vector2i(room * 2.0)
	own_world_3d = true
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = wall.darkened(0.15)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color.WHITE
	world.environment.ambient_light_energy = 0.55
	add_child(world)
	for i in looks.size():
		var burglar := Avatar.new()
		burglar.set_look(looks[i])
		burglar.gesture = GESTURES[i % 2] if is_happy else "hands_up"
		burglar.face.mood = "happy" if is_happy else "scared"
		burglar.position = Vector3((i - (looks.size() - 1) / 2.0) * APART, 0, -0.25 * (i % 2))
		add_child(burglar)
		_burglars.append(burglar)
	var flash := DirectionalLight3D.new()
	flash.rotation = Vector3(-0.4, 0.35, 0)
	add_child(flash)
	var camera := Camera3D.new()
	var wide := maxf(1.5, looks.size() * APART + 0.5)
	camera.fov = 24
	# Wide enough for everybody, and high enough for one with a tall hat.
	camera.position = Vector3(0, 1.12, maxf(4.7, wide / (room.x / room.y) / 2.0 / tan(deg_to_rad(12.0)) + 0.4))
	add_child(camera)


func _process(delta: float) -> void:
	for burglar in _burglars:
		burglar.animate(delta, 0.0)
