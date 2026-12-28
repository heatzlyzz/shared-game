extends StaticBody3D
## Lamps glow from inside, so their own shade must not block the light.


func _ready() -> void:
	for mesh: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
