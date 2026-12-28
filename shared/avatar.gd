class_name Avatar
extends Node3D
## The burglar as others see them, dressed in a chosen look. Faces +Z.

const MODEL := preload("res://shared/models/burglar.glb")
const HIP_HEIGHT := 0.55
const STEP_SPEED := 6.5

var _upper := Node3D.new()
var _parts := {}
var _walked := 0.0
var _time := 0.0
var _crouch := 0.0


func _init() -> void:
	add_child(_upper)
	var source := MODEL.instantiate()
	for part in source.find_children("*", "MeshInstance3D", true, false):
		part.owner = null
		part.get_parent().remove_child(part)
		_parts[String(part.name)] = part
		(self if String(part.name).begins_with("Leg") else _upper).add_child(part)
	source.free()
	set_look(Wardrobe.DEFAULT_LOOK)


func set_look(look: Dictionary) -> void:
	for part_name: String in _parts:
		var split := part_name.split("_")
		if split.size() == 2:
			_parts[part_name].visible = look.get(split[0].to_lower(), "") == split[1]
	var colors: Dictionary = Wardrobe.ITEMS["outfit"][look["outfit"]]
	var painted := {}
	for part: MeshInstance3D in _parts.values():
		for i in part.mesh.get_surface_count():
			var material := part.mesh.surface_get_material(i)
			if colors.has(material.resource_name):
				if not painted.has(material.resource_name):
					painted[material.resource_name] = material.duplicate()
					painted[material.resource_name].albedo_color = colors[material.resource_name]
				part.set_surface_override_material(i, painted[material.resource_name])


## Call every frame with how fast the burglar is moving.
func animate(delta: float, speed: float, sneaking := false, holding := false) -> void:
	_time += delta
	_walked += speed * delta
	_crouch = move_toward(_crouch, 1.0 if sneaking else 0.0, delta * 5.0)
	var amount := clampf(speed / 2.0, 0.0, 1.0)
	var swing := sin(_walked * STEP_SPEED) * 0.65 * amount
	var leg_scale := 1.0 - 0.42 * _crouch
	var drop := HIP_HEIGHT * (1.0 - leg_scale)
	for side in ["L", "R"]:
		var way := 1.0 if side == "L" else -1.0
		var leg: Node3D = _parts["Leg" + side]
		leg.rotation.x = swing * way
		leg.scale.y = leg_scale
		leg.position.y = HIP_HEIGHT - drop
		var arm: Node3D = _parts["Arm" + side]
		var rest := -1.25 if holding else -0.55 * _crouch
		arm.rotation.x = lerpf(arm.rotation.x, rest - (0.0 if holding else swing * way * 0.9), minf(1.0, delta * 14.0))
		arm.rotation.z = way * (0.04 + 0.03 * sin(_time * 1.8))
	_upper.position.y = -drop + absf(sin(_walked * STEP_SPEED)) * 0.045 * amount + sin(_time * 1.8) * 0.006
	_upper.rotation.x = 0.28 * _crouch
	_upper.rotation.z = sin(_walked * STEP_SPEED) * 0.04 * amount
