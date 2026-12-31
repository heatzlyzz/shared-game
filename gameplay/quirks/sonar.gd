class_name Sonar
extends Quirk
## Grandpa Dill never switched off his sonar. Every half minute it goes PING, and a green ring runs through the whole
## submarine. Whoever moves when it passes makes the horn go off; whoever stands still is just another fish. The screen
## in the control room shows where everybody is, and a cup of tea in the wires keeps it quiet for a while.
## The sweeps follow the clock of the night, so they come at the same moment on every computer. Everybody watches
## their own feet and tells the host.

const EVERY := Vector2(25.0, 36.0)
const FIRST := 22.0
const WARNING := 3.0
## How fast the ring grows and how far it goes, in meters.
const SPEED := 5.0
const REACH := 14.0
## Faster than this is moving. Looking around is fine.
const STILL := 0.35
const NOISE := 24.0
const TEA_SECONDS := 50.0
## Meters from the middle of the screen to its edge.
const RANGE := 9.5
const FLOORS := 2
const GREEN := Color(0.4, 1.0, 0.5)

## Seconds into the night.
var sweeps: PackedFloat32Array = []
var console: Node3D
## How big the ring is now, or less than 0 when there is none.
var radius := -1.0
var is_muted := false
## How many times the one at this computer was caught, for the tests and the first hint.
var caught := 0
## How many times it went past without a blip.
var passed := 0

var _next := 0
var _is_warned := false
var _dry_again := -1.0
var _origin := Vector3.ZERO
var _ring: MeshInstance3D
var _paint: ShaderMaterial
var _screen: ShaderMaterial
var _light := OmniLight3D.new()
var _fastest := 0.0


func begin(_skip: Array[RID]) -> void:
	var at := FIRST
	for i in 50:
		sweeps.append(at)
		at += random.randf_range(EVERY.x, EVERY.y)
	for thing: Node3D in job.house.find_children("SonarConsole*", "StaticBody3D", true, false):
		console = thing
	_origin = Vector3(console.global_position.x, 0, console.global_position.z)
	_screen = console.get_node("Model").screen.material_override
	_ring = MeshInstance3D.new()
	var tube := CylinderMesh.new()
	tube.top_radius = 1.0
	tube.bottom_radius = 1.0
	tube.height = 1.0
	tube.radial_segments = 96
	tube.rings = 1
	tube.cap_top = false
	tube.cap_bottom = false
	_ring.mesh = tube
	_paint = ShaderMaterial.new()
	_paint.shader = preload("res://gameplay/quirks/sonar_ring.gdshader")
	_ring.material_override = _paint
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.visible = false
	add_child(_ring)
	_light.light_color = GREEN
	_light.light_energy = 0.5
	_light.omni_range = 2.4
	add_child(_light)
	_light.global_position = console.to_global(Vector3(0, 1.25, 0.45))


## Seconds since the work began, the same for everybody.
func _worked() -> float:
	return job.night_length - job.time_left


## Tea in the wires. A sweep that is on its way goes out too.
func pour_tea() -> void:
	is_muted = true
	_dry_again = _worked() + TEA_SECONDS
	radius = -1.0
	_ring.visible = false
	job.sounds.play_at("alarm", _light.global_position, -10.0, 0.0, 0.5)
	Effects.puff(job, _light.global_position, 0.6)


func _process(_delta: float) -> void:
	_draw_screen()
	if job.phase != Job.Phase.WORK:
		_ring.visible = false
		radius = -1.0
		return
	var worked := _worked()
	if is_muted and worked > _dry_again:
		is_muted = false
		job.sounds.play_at("sonar_ping", _light.global_position, -8.0, 0.0, 1.3)
	_light.light_energy = 0.12 if is_muted else 0.45 + 0.1 * sin(Time.get_ticks_msec() * 0.004)
	if _next < sweeps.size():
		var left := sweeps[_next] - worked
		if left < WARNING and not _is_warned:
			_is_warned = true
			if not is_muted:
				job.extras.hud.say("PING! Sonar! Stand still while the green ring passes you." if _next < 2 else "PING! Freeze!")
				job.sounds.play_at("sonar_ping", _light.global_position, 2.0, 0.0)
				if HousePlan.is_indoors(job.house_id, job.player.global_position):
					job.sounds.play("sonar_ping", -14.0)
		if left <= 0.0:
			_is_warned = false
			_next += 1
			if not is_muted:
				radius = 0.0
	if radius < 0.0:
		return
	var before := radius
	radius = worked - sweeps[_next - 1]
	radius *= SPEED
	_look_at_player(before)
	var fade := smoothstep(REACH, REACH * 0.7, radius)
	_ring.visible = radius < REACH
	_ring.global_transform = Transform3D(Basis.from_scale(Vector3(maxf(radius, 0.01), HousePlan.UPSTAIRS * FLOORS, maxf(radius, 0.01))), _origin + Vector3.UP * HousePlan.UPSTAIRS * FLOORS / 2.0)
	_paint.set_shader_parameter("strength", fade)
	if radius >= REACH:
		radius = -1.0


func _physics_process(delta: float) -> void:
	# The fastest of the last moment, so that a step that ends just in time still counts.
	var way := job.player.velocity
	way.y = 0.0
	_fastest = maxf(way.length(), _fastest - 12.0 * delta)


## Did the ring just pass the one at this computer, and did they move?
func _look_at_player(before: float) -> void:
	var player := job.player
	var far := Vector2(player.global_position.x - _origin.x, player.global_position.z - _origin.z).length()
	if far < before or far >= radius:
		return
	if player.is_hidden or player.is_climbing or not HousePlan.is_indoors(job.house_id, player.global_position):
		return
	if _fastest < STILL:
		job.sounds.play("sonar_ping", -22.0)
		passed += 1
		if passed == 5 and caught == 0:
			Settings.win_trophy("sonar")
		return
	caught += 1
	job.extras.hud.say("BLIP! It saw you move." if caught > 1 else "BLIP! It saw you move. Next time, stand still.")
	_blip.rpc_id(1)


@rpc("any_peer", "call_local", "reliable")
func _blip() -> void:
	var somebody := job.crew.find(Net.sender())
	if Net.is_host() and somebody and job.phase == Job.Phase.WORK:
		job.play_for_all("alarm", _light.global_position, 0.0)
		job.extras.add_noise(NOISE, somebody.global_position, true)


## Up on the screen is where one looks when standing in front of it.
func _draw_screen() -> void:
	var dots: Array[Vector4] = []
	if job.phase == Job.Phase.WORK:
		for somebody in job.crew.everyone():
			if not somebody.is_hidden:
				dots.append(_dot(somebody.global_position, 0.0))
		if job.extras.homeowner:
			dots.append(_dot(job.extras.homeowner.global_position, 1.0))
		if job.extras.dog:
			dots.append(_dot(job.extras.dog.global_position, 2.0))
	while dots.size() < 8:
		dots.append(Vector4.ZERO)
	_screen.set_shader_parameter("dots", dots.slice(0, 8))
	_screen.set_shader_parameter("ping", clampf(radius / RANGE, 0.0, 1.0) if radius >= 0.0 else 0.0)
	_screen.set_shader_parameter("muted", 1.0 if is_muted else 0.0)


func _dot(at: Vector3, kind: float) -> Vector4:
	var way := console.global_basis.inverse() * (at - console.global_position)
	var on := Vector2(way.x, -way.z) / RANGE
	return Vector4(on.limit_length(0.9).x, on.limit_length(0.9).y, 1.0, kind)
