class_name NightGoggles
extends OmniLight3D
## The owl goggles: a soft light that only the wearer can see, and a green picture. Grandpa notices nothing.

var is_on := false:
	set(value):
		is_on = value
		visible = value
		grade.goggles = float(value)
var grade: ScreenGrade


func _init(picture: ScreenGrade) -> void:
	grade = picture
	light_color = Color(0.8, 1.0, 0.75)
	light_energy = 0.9
	light_specular = 0.0
	omni_range = 15.0
	omni_attenuation = 0.55
	hide()
