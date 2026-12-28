class_name CuckooClock
extends Quirk
## Greta's floors are thin, so every noise carries further. But her cuckoo clock is the loudest in the valley:
## while it strikes, nobody hears a thing.

const EVERY := 21.0
const STRIKES := 5.0
const LOUDER := 1.35
const MeshKit := preload("res://world/lib/mesh_kit.gd")

var is_striking := false
var _clock := Node3D.new()
var _bird := Node3D.new()
var _pendulum := Node3D.new()
var _glow := OmniLight3D.new()
var _big: Array[Node3D] = []


func begin(_skip: Array[RID]) -> void:
	# Two clocks that strike together, so one is always in earshot.
	_build()
	_place(_clock, "Hallway")
	var twin := _clock.duplicate()
	_big = [_clock, twin]
	_place(twin, "LivingRoom")
	job.player.placed.connect(func(item):
		if is_striking and HousePlan.is_indoors(job.house_id, item.global_position):
			Settings.win_trophy("clock"))


## High up on the first free piece of wall.
func _place(clock: Node3D, room_name: String) -> void:
	add_child(clock)
	var room: Node3D = job.house.get_node("Rooms").get_node(room_name)
	for shell in room.find_children("*", "Node3D", true, false):
		if not shell is HouseTools.Shell:
			continue
		var space := get_world_3d().direct_space_state
		for wall in 4:
			for along: float in [0.0, 1.1, -1.1, 1.9, -1.9]:
				if absf(along) > shell._length(wall) / 2.0 - 0.6:
					continue
				if (Array(shell.doorways) + Array(shell.windows)).any(func(hole): return int(hole.x) == wall and absf(hole.y - along) < hole.z / 2.0 + 0.5):
					continue
				var out: Vector3 = [Vector3.BACK, Vector3.LEFT, Vector3.FORWARD, Vector3.RIGHT][wall]
				var at: Vector3 = shell.to_global(shell._point(wall, along, 2.12, 0.0))
				var aside := out.cross(Vector3.UP)
				if [Vector3.ZERO, aside * 0.3, aside * -0.3, Vector3.DOWN * 0.7].any(func(off): return not space.intersect_ray(PhysicsRayQueryParameters3D.create(at + off + out * 1.2, at + off + out * 0.08)).is_empty()):
					continue
				clock.global_position = at + out * 0.02
				clock.rotation.y = atan2(out.x, out.z)
				return


func _process(delta: float) -> void:
	if job.phase != Job.Phase.WORK:
		return
	var worked := job.night_length - job.time_left
	var part := fposmod(worked, EVERY)
	var was_striking := is_striking
	is_striking = worked > EVERY and part < STRIKES
	if is_striking and not was_striking:
		job.extras.hud.say("CUCKOO! Nobody hears you. Go, go, go!")
	for clock in _big:
		var out := 0.0
		if is_striking:
			var beat := fmod(part, 1.0)
			out = smoothstep(0.0, 0.12, beat) * (1.0 - smoothstep(0.5, 0.72, beat))
		clock.get_node("Bird").position.z = 0.1 + 0.2 * out
		clock.get_node("Bird").rotation.x = 0.3 * out
		clock.get_node("Pendulum").rotation.z = sin(worked * 3.6) * 0.3
		clock.get_node("Glow").light_energy = move_toward(clock.get_node("Glow").light_energy, 1.4 if is_striking else 0.0, delta * 6.0)
	if is_striking and floori(part) != floori(part - delta) or is_striking and not was_striking:
		for clock in _big:
			job.sounds.play_at("cuckoo", clock.global_position, 2.0)


func change_noise(amount: float) -> float:
	return 0.0 if is_striking else amount * LOUDER


func _build() -> void:
	_bird.name = "Bird"
	_pendulum.name = "Pendulum"
	_glow.name = "Glow"
	var kit := MeshKit.new(3)
	var dark := Color("6b3f22")
	kit.box("wood", Vector3(0.42, 0.44, 0.17), Vector3(0, 0, 0.09), Color("9a6238"), 0.02)
	for side: float in [-1.0, 1.0]:
		kit.box("wood", Vector3(0.42, 0.045, 0.27), Vector3(side * 0.15, 0.31, 0.13), dark, 0.012, Vector3(0, 0, -side * 42.0))
		kit.box("paint", Vector3(0.08, 0.13, 0.02), Vector3(side * 0.115, 0.13, 0.18), Color("c8483a"), 0.008)
		for k in 3:
			kit.ball("leaf", 0.05, Vector3(side * (0.2 + 0.02 * k), 0.12 - k * 0.12, 0.16), Color("4f8f4a"), Vector3(0.6, 1.1, 0.3), 8)
		kit.rod("metal", Vector3(side * 0.12, -0.2, 0.1), Vector3(side * 0.12, -0.55 - 0.08 * side, 0.1), 0.005, Color("c9a04a"))
		kit.lathe("wood", PackedVector2Array([Vector2(0, 0), Vector2(0.03, 0.02), Vector2(0.036, 0.06), Vector2(0.02, 0.13), Vector2(0, 0.14)]), Vector3(side * 0.12, -0.67 - 0.08 * side, 0.1), dark)
	kit.lathe_at("paint", PackedVector2Array([Vector2(0, 0), Vector2(0.12, 0), Vector2(0.125, 0.015), Vector2(0, 0.02)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, -0.07, 0.17)), Color("fff3da"))
	for i in 12:
		var turned := TAU * i / 12.0
		kit.box("paint", Vector3(0.012, 0.026, 0.006), Vector3(sin(turned) * 0.098, -0.07 + cos(turned) * 0.098, 0.192), dark, 0.0, Vector3(0, 0, -rad_to_deg(turned)))
	kit.box("paint", Vector3(0.014, 0.075, 0.006), Vector3(0.018, -0.045, 0.194), dark, 0.0, Vector3(0, 0, -35))
	kit.box("paint", Vector3(0.012, 0.1, 0.006), Vector3(-0.03, -0.04, 0.196), dark, 0.0, Vector3(0, 0, 40))
	kit.box("paint", Vector3(0.15, 0.14, 0.01), Vector3(0, 0.13, 0.176), Color("2a1a14"), 0.0)
	kit.commit(_clock)
	var bird_kit := MeshKit.new(4)
	bird_kit.ball("paint", 0.045, Vector3(0, 0, 0), Color("ffc640"), Vector3(1, 1, 1.35), 14)
	bird_kit.ball("paint", 0.033, Vector3(0, 0.045, 0.045), Color("ffc640"), Vector3.ONE, 12)
	bird_kit.lathe_at("paint", PackedVector2Array([Vector2(0.013, 0), Vector2(0, 0.04)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.04, 0.072)), Color("ff7a2e"))
	for side: float in [-1.0, 1.0]:
		bird_kit.ball("paint", 0.007, Vector3(side * 0.02, 0.055, 0.07), UiLook.INK, Vector3.ONE, 6)
	bird_kit.commit(_bird)
	_bird.position = Vector3(0, 0.12, 0.1)
	var swing := MeshKit.new(5)
	swing.rod("metal", Vector3.ZERO, Vector3(0, -0.24, 0), 0.006, Color("c9a04a"))
	swing.ball("metal", 0.04, Vector3(0, -0.26, 0), Color("e0b552"), Vector3(1, 1, 0.4), 14)
	swing.commit(_pendulum)
	_pendulum.position = Vector3(0, -0.2, 0.06)
	_glow.light_color = Color(1.0, 0.78, 0.36)
	_glow.omni_range = 3.5
	_glow.light_energy = 0.0
	_glow.position = Vector3(0, 0.1, 0.5)
	for part: Node3D in [_bird, _pendulum, _glow]:
		_clock.add_child(part)
