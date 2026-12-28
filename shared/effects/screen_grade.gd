class_name ScreenGrade
extends CanvasLayer
## Finishing touch over the 3D picture: light vignette, cool shadows, warm lights.
## Sits below every menu, so text and photos stay clean. The player adds one by itself.

## 0 to 1: reddens the edges while somebody is hunting for you.
var danger := 0.0
## 1 while looking through the owl goggles.
var goggles := 0.0:
	set(value):
		goggles = value
		_material.set_shader_parameter("goggles", value)

var _material := ShaderMaterial.new()
var _shown_danger := 0.0


func _init(amount := 1.0, vignette := 0.26) -> void:
	layer = -1
	_material.shader = preload("res://shared/effects/grade.gdshader")
	_material.set_shader_parameter("amount", amount)
	_material.set_shader_parameter("vignette", vignette)
	var cover := ColorRect.new()
	cover.material = _material
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cover)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	if _shown_danger != danger:
		_shown_danger = move_toward(_shown_danger, danger, delta)
		_material.set_shader_parameter("danger", _shown_danger)
