@tool
extends "res://world/lib/piece.gd"
## Steel filing cabinet, 0.48 wide and 1.05 tall. Nothing on top.

@export var color := Color("6d7f6c")


func _build() -> void:
	kit.box("paint", Vector3(0.48, 1.05, 0.56), Vector3(0, 0.525, 0.28), color, 0.01)
	for i in 3:
		var y := 0.19 + i * 0.335
		kit.box("paint", Vector3(0.43, 0.31, 0.02), Vector3(0, y, 0.562), color, 0.007)
		kit.rod("metal", Vector3(-0.07, y + 0.03, 0.592), Vector3(0.07, y + 0.03, 0.592), 0.008, BRASS)
		kit.box("metal", Vector3(0.12, 0.05, 0.006), Vector3(0, y + 0.1, 0.573), BRASS, 0.002)
		kit.box("paper", Vector3(0.1, 0.034, 0.002), Vector3(0, y + 0.1, 0.577), CREAM, 0.0)
