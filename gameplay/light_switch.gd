class_name LightSwitch
extends Usable
## The switch beside a door. Burglars are much harder to see in the dark.

## Materials that shine, and must go dark with the lights.
const SHINING := ["glow", "shade"]

const MeshKit := preload("res://world/lib/mesh_kit.gd")

var room: Node3D
## No electricity tonight.
var is_dead := false

var _lights: Array[Light3D] = []
var _shining := []
var _lever: Node3D

static var _dark: StandardMaterial3D


func _ready() -> void:
	var kit := MeshKit.new(4)
	kit.box("paint", Vector3(0.085, 0.13, 0.015), Vector3.ZERO, UiLook.CREAM, 0.006)
	kit.commit(self)
	_lever = Node3D.new()
	add_child(_lever)
	var lever_kit := MeshKit.new(5)
	lever_kit.box("paint", Vector3(0.028, 0.05, 0.022), Vector3(0, 0.012, 0.012), Color.WHITE, 0.006)
	lever_kit.commit(_lever)


## Everything that shines in this room, except fire.
func collect() -> void:
	for light: Light3D in room.find_children("*", "Light3D", true, false):
		if not is_fire(light) and light.visible:
			_lights.append(light)
	for mesh: MeshInstance3D in room.find_children("*", "MeshInstance3D", true, false):
		if is_fire(mesh) or mesh.mesh == null:
			continue
		for i in mesh.mesh.get_surface_count():
			var material := mesh.get_active_material(i)
			if material == null:
				continue
			var id := material.resource_path.get_file().get_basename() + material.resource_name.to_lower()
			if SHINING.any(func(word): return id.begins_with(word)):
				_shining.append([mesh, i, mesh.get_surface_override_material(i)])


func has_lights() -> bool:
	return not _lights.is_empty()


func prompt(_player: Player) -> String:
	if is_dead:
		return "Click. Nothing. The power is out."
	return "[E] lights %s" % ("on" if state == 1 else "off")


func wanted_state(_player_id: int) -> int:
	return -1 if is_dead else 1 - state


func sound() -> String:
	return "switch"


func noise(_is_sneaking: bool) -> float:
	return 1.0


func set_state(value: int) -> void:
	super(value)
	if _dark == null:
		_dark = StandardMaterial3D.new()
		_dark.albedo_color = Color("8f8778")
	_lever.rotation.x = 0.5 if value == 1 else 0.0
	for light in _lights:
		light.visible = value == 0
	for shine in _shining:
		shine[0].set_surface_override_material(shine[1], shine[2] if value == 0 else _dark)


static func is_fire(node: Node) -> bool:
	while node:
		if node.name.to_lower().contains("fire") or node.scene_file_path.contains("fireplace"):
			return true
		node = node.get_parent()
	return false
