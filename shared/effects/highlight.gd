extends RefCounted
## Glows softly around one item at a time.

const FADE_IN := 9.0
const FADE_OUT := 7.0

var _item: Grabbable
var _strength := 0.0
var _rim := ShaderMaterial.new()
var _outline := ShaderMaterial.new()


func _init() -> void:
	_rim.shader = preload("res://shared/effects/highlight.gdshader")
	_outline.shader = preload("res://shared/effects/outline.gdshader")
	_outline.next_pass = _rim


## Call every frame with the item to show, or null.
func update(target: Grabbable, delta: float) -> void:
	if not is_instance_valid(_item):
		_item = null
	if target and target != _item:
		clear()
		_item = target
		_model().material_overlay = _outline
	if _item == null:
		return
	_strength = move_toward(_strength, 1.0 if target else 0.0, delta * (FADE_IN if target else FADE_OUT))
	_rim.set_shader_parameter("strength", _strength)
	_outline.set_shader_parameter("strength", _strength)
	if _strength <= 0.0:
		clear()


func clear() -> void:
	if is_instance_valid(_item):
		_model().material_overlay = null
	_item = null
	_strength = 0.0


func _model() -> MeshInstance3D:
	return _item.get_node("Model")
