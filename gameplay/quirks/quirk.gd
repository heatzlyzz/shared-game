class_name Quirk
extends Node3D
## What makes one house different from the others. The host decides, and everybody sees the same.
## HouseTools calls begin() once the round has started and physics is running.

var job: Job
var tools: HouseTools
## Same numbers on every computer.
var random := RandomNumberGenerator.new()


static func make(house_id: String) -> Quirk:
	match house_id:
		"townhouse": return SqueakyToys.new()
		"manor": return GuardGeese.new()
		"lighthouse": return LighthouseBeam.new()
		"mansion": return DoorLasers.new()
		"chalet": return CuckooClock.new()
		"toyworks": return ToySoldiers.new()
		"igloo": return IcePuddles.new()
		"observatory": return MoonLamps.new()
		"houseboat": return RockingBoat.new()
		"submarine": return Sonar.new()
	return null


func begin(_skip: Array[RID]) -> void:
	pass


## Host only: how loud a noise really is in this house.
func change_noise(amount: float) -> float:
	return amount


## Somewhere on the floor with nothing in the way, or null.
func free_floor(room: Node3D, size: Vector3, skip: Array[RID]) -> Variant:
	var shape := BoxShape3D.new()
	shape.size = size
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.exclude = skip
	var room_size: Vector2 = room.get_node("Shell").size
	for attempt in 30:
		var at := room.global_position + Vector3(random.randf_range(-0.44, 0.44) * room_size.x, 0.0, random.randf_range(-0.44, 0.44) * room_size.y)
		query.transform = Transform3D(Basis.IDENTITY, at + Vector3.UP * (size.y / 2.0 + 0.06))
		if get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty() and tools.has_floor(at):
			return at
	return null
