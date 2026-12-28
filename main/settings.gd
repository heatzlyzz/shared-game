extends Node
## Loads the save, applies the settings, and looks after what every scene needs:
## button sounds, the curtain between scenes, and messages about new trophies.

var curtain := Curtain.new()

var _sounds := SoundBox.new()
var _toasts := Toasts.new()


func _enter_tree() -> void:
	# Only things that move with the physics are smoothed between its steps. They switch it on themselves.
	get_tree().root.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for bus in Career.volumes:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	# Keeps many sounds at once from crackling.
	AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	Career.load_save()
	for bus in Career.volumes:
		set_volume(bus, Career.volumes[bus])
	if Career.is_fullscreen:
		set_fullscreen(true)
	get_tree().node_added.connect(_on_node_added)


func _ready() -> void:
	add_child(_sounds)
	add_child(curtain)
	add_child(_toasts)


func set_volume(bus: String, volume: float) -> void:
	Career.volumes[bus] = volume
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.001)))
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
	if node is BaseButton:
		node.pressed.connect(_sounds.play.bind("button"))
		node.mouse_entered.connect(func():
			if not node.disabled:
				_sounds.play("hover", -6.0))
		if node is Button and node.theme_type_variation != &"Ghost":
			UiLook.make_lively(node)
