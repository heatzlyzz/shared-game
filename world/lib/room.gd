extends Node3D
## Root of every room. Puts the room's meshes on their own render layer, so that its
## soft fill light (which casts no shadows) does not shine through walls into the next room.
## Characters and loose items stay on layer 1, which all lights reach.

@export_range(2, 20) var render_layer := 2


func _ready() -> void:
	_assign(self)


func _assign(node: Node) -> void:
	if node is GeometryInstance3D:
		node.layers = 1 << (render_layer - 1)
	for child in node.get_children(true):
		_assign(child)
