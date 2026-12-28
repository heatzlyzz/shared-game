class_name SqueakyToys
extends Quirk
## The dog never cleans up. Step on a toy and it squeaks, even when you sneak.

const COUNT := 13
const TOUCH := 0.24
const LOUD := 17.0
const SOFT := 6.0
const COLORS: Array[Color] = [Color("ff6a55"), Color("ffc640"), Color("63dca4"), Color("86c8ff"), Color("ff9cc0")]
const MeshKit := preload("res://world/lib/mesh_kit.gd")

var toys: Array[Node3D] = []
var _touching := {}


func begin(skip: Array[RID]) -> void:
	var rooms := job.house.get_node("Rooms").get_children()
	for i in COUNT:
		var spot: Variant = free_floor(rooms[i % rooms.size()], Vector3(0.35, 0.3, 0.35), skip)
		# Never two on one heap, and never in front of the way in.
		if spot == null or toys.any(func(toy): return toy.position.distance_to(spot) < 0.9) or spot.distance_to(Vector3(Yard.DOOR_X, 0, Yard.WALL_Z)) < 1.3:
			continue
		var toy := _make_toy(i)
		toy.position = spot
		toy.rotation.y = random.randf() * TAU
		add_child(toy)
		toys.append(toy)


func _physics_process(_delta: float) -> void:
	if job.phase != Job.Phase.WORK or not Net.is_host():
		return
	for somebody in job.crew.everyone():
		for i in toys.size():
			var way: Vector3 = toys[i].global_position - somebody.global_position
			var is_on: bool = not somebody.is_hidden and absf(way.y) < 0.35 and Vector2(way.x, way.z).length() < TOUCH
			var key := [somebody.get_instance_id(), i]
			if is_on and not _touching.has(key):
				_touching[key] = true
				_squeak.rpc(i)
				job.play_for_all("squeak", toys[i].global_position, -8.0 if somebody.is_sneaking else 0.0)
				job.extras.add_noise(SOFT if somebody.is_sneaking else LOUD, toys[i].global_position, true)
			elif not is_on:
				_touching.erase(key)


@rpc("authority", "call_local", "unreliable")
func _squeak(index: int) -> void:
	if index >= toys.size():
		return
	var tween := toys[index].create_tween()
	tween.tween_property(toys[index], "scale", Vector3(1.35, 0.35, 1.35), 0.07)
	tween.tween_property(toys[index], "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## A rubber duck, a bone or a ball with a stripe.
func _make_toy(number: int) -> Node3D:
	var toy := Node3D.new()
	var kit := MeshKit.new(number + 1)
	var color := COLORS[number % COLORS.size()]
	match number % 3:
		0:
			kit.lathe("paint", PackedVector2Array([Vector2(0, 0), Vector2(0.07, 0.005), Vector2(0.1, 0.04), Vector2(0.085, 0.085), Vector2(0.03, 0.1), Vector2(0, 0.1)]), Vector3.ZERO, Color("ffc640"))
			kit.ball("paint", 0.055, Vector3(0, 0.135, 0.045), Color("ffc640"))
			kit.lathe_at("paint", PackedVector2Array([Vector2(0.024, 0), Vector2(0.022, 0.03), Vector2(0, 0.04)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.13, 0.09)), Color("ff7a2e"))
			kit.ball("paint", 0.035, Vector3(0, 0.09, -0.09), Color("ffc640"))
			for side: float in [-1.0, 1.0]:
				kit.ball("paint", 0.01, Vector3(0.026 * side, 0.15, 0.09), UiLook.INK)
		1:
			kit.rod("paint", Vector3(-0.09, 0.035, 0), Vector3(0.09, 0.035, 0), 0.022, color)
			for x: float in [-0.1, 0.1]:
				for z: float in [-0.028, 0.028]:
					kit.ball("paint", 0.036, Vector3(x, 0.036, z), color)
		2:
			kit.ball("paint", 0.075, Vector3(0, 0.075, 0), color)
			kit.lathe("paint", PackedVector2Array([Vector2(0.0735, 0.06), Vector2(0.077, 0.066), Vector2(0.077, 0.084), Vector2(0.0735, 0.09)]), Vector3.ZERO, UiLook.CREAM)
	kit.commit(toy)
	return toy
