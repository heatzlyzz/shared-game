extends Node3D
## Joins a room (world/), the shared player and the rules (gameplay/).


func _ready() -> void:
	$Player.global_transform = $Room/PlayerSpawn.global_transform


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://main/main.tscn")
