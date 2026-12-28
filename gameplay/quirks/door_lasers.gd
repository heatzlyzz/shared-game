class_name DoorLasers
extends Quirk
## Goldie spent a fortune on burglar alarms. Beams cross some of the doorways, high enough to sneak under.

const COUNT := 5
const HEIGHTS: Array[float] = [1.0, 1.28, 1.56]
const NOISE := 34.0
const REST := 3.0
const MeshKit := preload("res://world/lib/mesh_kit.gd")

## Each has "middle", "along" (the direction of the beams), "half" (half the width) and "rest".
var gates: Array[Dictionary] = []


func begin(_skip: Array[RID]) -> void:
	var doors: Array[Dictionary] = []
	for shell in job.house.get_node("Rooms").find_children("*", "Node3D", true, false):
		if not shell is HouseTools.Shell:
			continue
		for door: Vector3 in shell.doorways:
			var wall := int(door.x)
			var middle: Vector3 = shell.to_global(shell._point(wall, door.y, 0.0, -0.05))
			# Two rooms share each doorway. The front door stays free.
			if doors.any(func(other): return other["middle"].distance_to(middle) < 0.6) or middle.distance_to(Vector3(Yard.DOOR_X, 0, Yard.WALL_Z)) < 1.0:
				continue
			doors.append({"middle": middle, "along": Vector3.RIGHT if wall % 2 == 0 else Vector3.BACK, "half": door.z / 2.0, "rest": 0.0})
	for i in mini(COUNT, doors.size()):
		var gate: Dictionary = doors.pop_at(random.randi() % doors.size())
		_build(gate)
		gates.append(gate)


func _physics_process(delta: float) -> void:
	for gate in gates:
		gate["rest"] -= delta
		if job.phase != Job.Phase.WORK or not Net.is_host() or gate["rest"] > 0.0:
			continue
		for somebody in job.crew.everyone():
			if somebody.is_sneaking or somebody.is_hidden:
				continue
			var way: Vector3 = somebody.global_position - gate["middle"]
			var along: float = absf(way.dot(gate["along"]))
			var across: float = absf(way.dot(gate["along"].cross(Vector3.UP)))
			if along < gate["half"] and across < 0.22 and absf(way.y) < 1.5:
				_trip.rpc(gates.find(gate))
				job.play_for_all("alarm", gate["middle"] + Vector3.UP * 1.3, 2.0)
				job.extras.add_noise(NOISE, gate["middle"], true)
				break


@rpc("authority", "call_local", "reliable")
func _trip(index: int) -> void:
	if index >= gates.size():
		return
	var gate := gates[index]
	gate["rest"] = REST
	var light: OmniLight3D = gate["light"]
	var tween := light.create_tween()
	for i in 4:
		tween.tween_property(light, "light_energy", 3.0, 0.12)
		tween.tween_property(light, "light_energy", 0.25, 0.2)


func _build(gate: Dictionary) -> void:
	var holder := Node3D.new()
	add_child(holder)
	holder.global_position = gate["middle"]
	holder.rotation.y = 0.0 if gate["along"] == Vector3.RIGHT else PI / 2.0
	var red := StandardMaterial3D.new()
	red.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	red.albedo_color = Color(2.4, 0.22, 0.3)
	var line := CylinderMesh.new()
	line.top_radius = 0.007
	line.bottom_radius = 0.007
	line.height = gate["half"] * 2.0
	line.radial_segments = 8
	line.rings = 0
	line.material = red
	var kit := MeshKit.new(3)
	for height in HEIGHTS:
		var beam := MeshInstance3D.new()
		beam.mesh = line
		beam.rotation.z = PI / 2.0
		beam.position.y = height
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(beam)
		for side: float in [-1.0, 1.0]:
			kit.box("paint", Vector3(0.05, 0.1, 0.09), Vector3(side * (gate["half"] - 0.025), height, 0), Color("ffc640"), 0.014)
			kit.ball("paint", 0.018, Vector3(side * (gate["half"] - 0.055), height, 0), Color("ff4a5a"))
	kit.commit(holder)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.2, 0.25)
	light.light_energy = 0.25
	light.omni_range = 1.8
	light.position.y = 1.25
	holder.add_child(light)
	gate["light"] = light
