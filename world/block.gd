@tool
extends StaticBody3D
## Plain solid box for blocking out rooms. Swap for real models later.

@export var size := Vector3.ONE
@export var color := Color.GRAY


func _ready() -> void:
	var box := BoxMesh.new()
	box.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	box.material = material
	var mesh := MeshInstance3D.new()
	mesh.mesh = box
	add_child(mesh)
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	var shape := CollisionShape3D.new()
	shape.shape = box_shape
	add_child(shape)
