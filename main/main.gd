extends Control
## Start menu: choose which game to play.


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$Menu/Grandpa.pressed.connect(_play.bind("res://main/grandpa.tscn"))
	$Menu/NightShift.pressed.connect(_play.bind("res://main/night_shift.tscn"))
	$Menu/Grandpa.grab_focus()


func _play(scene: String) -> void:
	get_tree().change_scene_to_file(scene)
