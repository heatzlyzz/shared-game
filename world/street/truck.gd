class_name Truck
extends Node3D
## The box truck of "Totally Normal Movers", with its sign on both sides. The open back faces -Z.

const SIGN_SIZE := Vector2(4.3, 1.587)


func _ready() -> void:
	var model := preload("res://world/street/models/truck.glb").instantiate()
	Textures.dress(model, true)
	add_child(model)
	var paint := StandardMaterial3D.new()
	paint.albedo_texture = preload("res://world/street/truck_sign.png")
	paint.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	paint.roughness = 0.6
	for side: float in [-1.0, 1.0]:
		var panel := MeshInstance3D.new()
		panel.mesh = QuadMesh.new()
		panel.mesh.size = SIGN_SIZE
		panel.material_override = paint
		panel.position = Vector3(side * 1.302, 1.7, -0.55)
		panel.rotation.y = side * PI / 2.0
		add_child(panel)
