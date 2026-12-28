extends Node
## Loads the save, sets the volumes and gives every button its sounds.

var _sounds := SoundBox.new()


func _enter_tree() -> void:
	for bus in Career.volumes:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	# Keeps many sounds at once from crackling.
	AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	Career.load_save()
	for bus in Career.volumes:
		set_volume(bus, Career.volumes[bus])
	get_tree().node_added.connect(_on_node_added)


func _ready() -> void:
	add_child(_sounds)


func set_volume(bus: String, volume: float) -> void:
	Career.volumes[bus] = volume
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.001)))
	AudioServer.set_bus_mute(index, volume <= 0.0)


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		node.pressed.connect(_sounds.play.bind("button"))
		node.mouse_entered.connect(func():
			if not node.disabled:
				_sounds.play("hover", -6.0))
