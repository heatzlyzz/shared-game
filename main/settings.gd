extends Node
## Loads the save, applies the settings, and looks after what every scene needs:
## button sounds, the curtain between scenes, and messages about new trophies.

## Slower than this for a while, and the fancy graphics go off.
const SLOW_FRAME := 1.0 / 35.0
const PATIENCE := 6.0
## How loud each kind is with its slider all the way up.
const LOUDEST := {"Music": 0.5, "Sounds": 0.5}

var curtain := Curtain.new()

var _sounds := SoundBox.new()
var _toasts := Toasts.new()
var _slow := 0.0


func _enter_tree() -> void:
	# Only things that move with the physics are smoothed between its steps. They switch it on themselves.
	get_tree().root.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for bus in Career.volumes:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	# Keeps many sounds at once from crackling.
	AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	Career.load_save()
	UiLook.dress_theme(ThemeDB.get_project_theme())
	for bus in Career.volumes:
		set_volume(bus, Career.volumes[bus])
	if Career.is_fullscreen:
		set_fullscreen(true)
	get_tree().node_added.connect(_on_node_added)


func _ready() -> void:
	add_child(_sounds)
	add_child(curtain)
	add_child(_toasts)
	if DevMode.is_allowed():
		add_child(DevMode.new())


func _process(delta: float) -> void:
	if not Career.is_fancy or not get_window().has_focus() or curtain.visible or get_viewport().get_camera_3d() == null:
		_slow = 0.0
		return
	# One long stop, like dragging the window, says nothing about the computer.
	_slow = maxf(0.0, _slow + (minf(delta, 0.25) if delta > SLOW_FRAME else -delta))
	if _slow > PATIENCE:
		_slow = 0.0
		set_fancy(false)
		Career.save()


func set_fancy(is_on: bool) -> void:
	Career.is_fancy = is_on
	for world in get_tree().get_nodes_in_group("worlds"):
		_dress(world.environment)


## Lights and air of a scene, nice or quick.
func _dress(air: Environment) -> void:
	var is_on := Career.is_fancy
	air.ssil_enabled = is_on
	air.ssil_radius = 4.0
	air.ssil_intensity = 0.9
	air.ssr_enabled = is_on
	air.ssr_max_steps = 40
	air.volumetric_fog_enabled = is_on


func set_volume(bus: String, volume: float) -> void:
	Career.volumes[bus] = volume
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume * LOUDEST.get(bus, 1.0), 0.001)))
	AudioServer.set_bus_mute(index, volume <= 0.0)


func set_fullscreen(is_on: bool) -> void:
	Career.is_fullscreen = is_on
	get_window().mode = Window.MODE_FULLSCREEN if is_on else Window.MODE_WINDOWED


## Hands out a trophy, unless this burglar already has it.
func win_trophy(id: String) -> void:
	if Career.trophies.has(id):
		return
	Career.trophies[id] = false
	Career.save()
	_sounds.play("unlock", -4.0)
	_toasts.show_trophy(id)


func _on_node_added(node: Node) -> void:
	if node is WorldEnvironment and node.get_viewport() == get_window():
		node.add_to_group("worlds")
		_dress(node.environment)
	if node is BaseButton:
		node.pressed.connect(_sounds.play.bind("button"))
		node.mouse_entered.connect(func():
			if not node.disabled:
				_sounds.play("hover", -6.0))
		if node is Button and node.theme_type_variation != &"Ghost":
			UiLook.make_lively(node)
