extends "res://world/street/street_life.gd"
## Everything that moves by itself on Mitten Peak: falling snow, cable cars, and geese that skate.

const Mountain := preload("res://world/street/mountain_decor.gd")
const CARS := 6
const CAR_SPEED := 2.6
const SKATERS := [[2.75, 0.85, 0.0, "goose_awake"], [2.05, -1.05, 2.0, "goose_awake"], [3.05, 0.6, 3.4, "goose_awake"]]
## Chimneys: house, right of the door, height, in front of the house's middle.
const CHIMNEYS := [["chalet", 2.3, 6.9, -0.8], ["toyworks", -2.9, 8.2, -0.8], ["igloo", 1.4, 5.0, 0.2]]

var _cars: Array[Node3D] = []
var _skaters: Array[Node3D] = []


func _ready() -> void:
	_set = get_parent()
	_random.seed = 5
	add_child(Snowfall.new(AABB(Vector3(-30, 0, -30), Vector3(60, 13, 60)), 4200))
	for i in CARS:
		_cars.append(_set.piece("gondola", Vector3.ZERO, 0.0))
	for skater in SKATERS:
		_skaters.append(_set.piece(skater[3], Vector3.ZERO, 0.0, 0.9))
	for pipe: Array in CHIMNEYS:
		_smoke(pipe)
	_steam()


func _process(delta: float) -> void:
	_time += delta
	for i in _cars.size():
		_move_car(_cars[i], fposmod(_time * CAR_SPEED + i * 2.0 * _length() / CARS, 2.0 * _length()))
	for i in _skaters.size():
		var skater: Array = SKATERS[i]
		var turned: float = skater[2] + _time * skater[1]
		var way: float = signf(skater[1])
		var node := _skaters[i]
		var far: float = skater[0] + 0.12 * sin(_time * 1.7 + i)
		node.position = Vector3(sin(turned) * far, 0.1, cos(turned) * far)
		# Every now and then one spins.
		var spin := smoothstep(0.0, 1.0, clampf(fposmod(_time + i * 5.0, 15.0) - 13.4, 0.0, 1.5) / 1.5) * TAU * 2.0
		node.rotation = Vector3(0.12, turned + way * PI / 2.0 + spin, 0)
		node.rotate_object_local(Vector3.BACK, 0.16 * way + 0.1 * sin(_time * 3.4 + i))


func _length() -> float:
	var sum := 0.0
	for i in Mountain.CABLE.size() - 1:
		sum += Mountain.CABLE[i].distance_to(Mountain.CABLE[i + 1])
	return sum


## Up along one side, back along the other.
func _move_car(car: Node3D, along: float) -> void:
	var is_back := along > _length()
	var left := 2.0 * _length() - along if is_back else along
	var side := -1.0 if is_back else 1.0
	for i in Mountain.CABLE.size() - 1:
		var part: float = Mountain.CABLE[i].distance_to(Mountain.CABLE[i + 1])
		if left <= part or i == Mountain.CABLE.size() - 2:
			var from := Mountain.cable_point(i, side)
			var to := Mountain.cable_point(i + 1, side)
			car.position = from.lerp(to, clampf(left / part, 0.0, 1.0))
			car.rotation = Vector3(0, atan2(to.x - from.x, to.z - from.z), 0.05 * sin(_time * 1.3 + along * 0.02))
			return
		left -= part


## Warm air over the mug on the cocoa stand.
func _steam() -> void:
	var steam := _particles(16, 2.6, _dot_material(Color(0.95, 0.95, 1.0, 0.3)), 0.5)
	steam.position = Vector3(0, 4.15, -16.2)
	var flight: ParticleProcessMaterial = steam.process_material
	flight.direction = Vector3(0.2, 1, 0)
	flight.spread = 12.0
	flight.initial_velocity_min = 0.35
	flight.initial_velocity_max = 0.6
	flight.gravity = Vector3(0.12, 0.05, 0.0)
