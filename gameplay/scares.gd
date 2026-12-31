class_name Scares
extends Node3D
## Little things that go bump in the night. None of them is dangerous: lamps that go out, somebody who knocks from the
## inside of a wardrobe, a whisper in the ear, a tall shape behind a window, a piano that plays by itself, and a mop.
## Normal nights have one or two, Fright Night is full of them. The host picks. Whoever switched scares off only keeps the dark.

const FIRST_JOB_WITH := 3
const KINDS := ["lights", "knock", "whisper", "shape", "music"]
const FRIGHT_REST := Vector2(11.0, 19.0)
const SOONEST := 18.0
const MOP_CHANCE := 0.35
const MOP_NEAR := 1.5
const MOP_NOISE := 9.0
const STRINGS := 60
const STRING_PIECES := 7
const SHAPE_SECONDS := 14.0
## The shape is gone after somebody looked at it this long, or came this close.
const STARE := 0.55
const SHAPE_NEAR := 2.6
const WINDOW_FAR := 8.0
const KNOCKS := 3
const EERIE := [0.5, 0.5946, 0.7071, 0.6674]
const WHISPERS := ["\"...that lamp was more to the left...\"", "\"...wipe your feet...\"", "\"...psst. Nice sack...\"", "\"...I know what you un-did...\""]
const DARKNESS := ["The lamp went out. All by itself.", "Who switched that off?", "Must be the bulb. It is always the bulb. Right?"]
const LOST_SIGHT := ["Was somebody standing there?!", "There was somebody. Now there is not.", "That was a tree. Trees can wear hats."]
const MOP_WORDS := ["AAAH! ...It is a mop.", "A GHO... no. A mop.", "Attacked by cleaning equipment!"]

var job: Job
## Kind -> how often it happened tonight, on this computer.
var seen := {}

var _plan: Array[float] = []
var _wait := 0.0
var _is_full := false
var _last := ""
var _mop_spot: HidingSpot
var _mop_fell := false
var _shape: Node3D
var _shape_left := 0.0
var _stared := 0.0
var _was_seen := false


func _ready() -> void:
	_is_full = Haunting.is_fright()
	_wait = 7.0
	job.finished.connect(func(_results, _pay): _clear())
	if not Net.is_host() or Modes.now() == "relaxed" or not _is_full and (job.round_number() < FIRST_JOB_WITH or not Career.has_scares):
		return
	if not _is_full:
		for i in randi_range(1, 2):
			_plan.append(randf_range(SOONEST, maxf(SOONEST + 1.0, job.night_length * 0.75)))
		_plan.sort()
	# The furniture is found two steps after the start.
	for i in 6:
		await get_tree().physics_frame
	var wardrobes := job.tools.things.filter(func(thing): return thing is HidingSpot and thing.words.contains("wardrobe"))
	if not wardrobes.is_empty() and (_is_full or randf() < MOP_CHANCE):
		_mop_spot = wardrobes.pick_random()


func _process(delta: float) -> void:
	if job.phase != Job.Phase.WORK:
		return
	_watch_shape(delta)
	if not Net.is_host() or not job.extras.is_active:
		return
	if _mop_spot and not _mop_fell:
		_watch_mop()
	if _is_full:
		_wait -= delta
		if _wait <= 0.0:
			_wait = randf_range(FRIGHT_REST.x, FRIGHT_REST.y)
			happen()
	elif not _plan.is_empty() and job.night_length - job.time_left > _plan[0]:
		_plan.pop_front()
		happen()


## Host only. One scare for one burglar who is in the house. Returns what it was, or "".
func happen(only := "") -> String:
	var inside := job.crew.everyone().filter(func(one): return not one.is_hidden and HousePlan.is_indoors(job.house_id, one.global_position))
	if inside.is_empty():
		return ""
	var who: Node3D = inside.pick_random()
	var kinds := KINDS.filter(func(kind): return kind != _last)
	kinds.shuffle()
	for kind: String in ([only] if only != "" else kinds):
		if _begin(kind, who):
			_last = kind
			return kind
	return ""


func _begin(kind: String, who: Node3D) -> bool:
	var id := job.crew.id_of(who)
	var at := who.global_position
	match kind:
		"lights":
			var room := HousePlan.room_at(job.house_id, at)
			for thing in job.tools.things:
				if thing is LightSwitch and thing.state == 0 and not thing.is_dead and thing.room.name == room:
					_blink(thing, id)
					return true
			return false
		"knock":
			var best: HidingSpot = null
			for thing in job.tools.things:
				if thing is HidingSpot and thing.state == 0 and HousePlan.story_at(thing.global_position.y) == HousePlan.story_at(at.y) and (best == null or thing.distance_to(who) < best.distance_to(who)):
					best = thing
			if best == null or best.distance_to(who) > 9.0:
				return false
			_knock.rpc(best.global_position + Vector3.UP * 0.7)
			return true
		"whisper":
			_whisper.rpc_id(id)
			return true
		"shape":
			var window := _window_for(who)
			if window == null:
				return false
			_show_shape.rpc_id(id, _behind(window), atan2(window.inward.x, window.inward.z))
			return true
		"music":
			for gadget in job.tools.gadgets:
				if gadget.kind == "piano" and HousePlan.story_at(gadget.global_position.y) == HousePlan.story_at(at.y):
					_play_alone.rpc(gadget.index)
					return true
			return false
	return false


## Off, on, off: the lamp has the hiccups.
func _blink(lamp: LightSwitch, id: int) -> void:
	for step: Array in [[1, 0.09], [0, 0.16], [1, 0.07], [0, 0.5], [1, 0.05], [0, 0.12], [1, 0.0]]:
		if job.phase != Job.Phase.WORK or lamp.state == step[0]:
			return
		job.tools._change.rpc(lamp.index, step[0])
		job.play_for_all("switch", lamp.global_position, -12.0)
		if step[1] > 0.0:
			await get_tree().create_timer(step[1]).timeout
	_lights_out.rpc_id(id)


@rpc("authority", "call_local", "reliable")
func _lights_out() -> void:
	_count("lights")
	_sting(-7.0)
	job.extras.hud.say(DARKNESS.pick_random())


@rpc("authority", "call_local", "reliable")
func _knock(at: Vector3) -> void:
	_count("knock")
	if not Career.has_scares:
		return
	for i in KNOCKS:
		job.sounds.play_at("ghost_knock", at, 1.0 + i, 0.02)
		await get_tree().create_timer(0.62 if i < KNOCKS - 1 else 1.1).timeout
	if job.phase == Job.Phase.WORK and job.player.global_position.distance_to(at) < 9.0:
		job.extras.hud.say(["Knock, knock, knock. From the INSIDE?", "Something in there wants out.", "Nobody home. Please, nobody be home."].pick_random())


## Goes around the head, from one ear to the other.
@rpc("authority", "call_local", "reliable")
func _whisper() -> void:
	_count("whisper")
	if not Career.has_scares:
		return
	var voice := AudioStreamPlayer3D.new()
	voice.stream = load("res://world/sounds/ghost_whisper.wav")
	voice.bus = &"Sounds"
	voice.volume_db = -1.0
	voice.unit_size = 2.0
	job.player.camera.add_child(voice)
	voice.position = Vector3(-0.7, 0, 0.3)
	voice.play()
	var tween := voice.create_tween()
	tween.tween_method(func(turn: float): voice.position = Vector3(-cos(turn) * 0.7, 0, sin(turn) * 0.8), 0.0, PI, 1.9)
	tween.tween_interval(0.4)
	tween.tween_callback(voice.queue_free)
	job.extras.hud.say(WHISPERS.pick_random())


@rpc("authority", "call_local", "reliable")
func _play_alone(index: int) -> void:
	_count("music")
	if not Career.has_scares or index < 0 or index >= job.tools.things.size():
		return
	var piano := job.tools.things[index]
	for note: float in EERIE:
		if job.phase != Job.Phase.WORK:
			return
		job.sounds.play_at("piano_note", piano.global_position, 0.0, 0.0, note)
		await get_tree().create_timer(0.55).timeout
	if job.player.global_position.distance_to(piano.global_position) < 10.0:
		job.extras.hud.say(["Nobody sits at that piano.", "Who is playing? WHO IS PLAYING?"].pick_random())


# --- the shape behind the window ---

## A window downstairs that this burglar could look out of.
func _window_for(who: Node3D) -> ClimbWindow:
	var eyes: Vector3 = who.eye_position()
	var best: ClimbWindow = null
	var most := 0.2
	for thing in job.tools.things:
		if not thing is ClimbWindow or thing.is_upstairs() or eyes.y > 2.4:
			continue
		var way: Vector3 = thing.global_position - eyes
		if way.length() > WINDOW_FAR or way.length() < SHAPE_NEAR + 0.6 or way.dot(-thing.inward) < 0.0:
			continue
		if not _can_see(eyes, _behind(thing)):
			continue
		var fit := Haunting._aim(who).dot(way.normalized())
		if fit > most:
			most = fit
			best = thing
	return best


## The window itself does not hide anybody, but a wall or a wardrobe does.
func _can_see(eyes: Vector3, feet: Vector3) -> bool:
	var head := feet + Vector3.UP * 1.6
	var line := PhysicsRayQueryParameters3D.create(eyes, eyes.lerp(head, 0.8))
	line.exclude = [job.player.get_rid()]
	for i in 3:
		var hit := get_world_3d().direct_space_state.intersect_ray(line)
		if hit.is_empty():
			return true
		if hit["position"].distance_to(head) > 1.7:
			return false
		line.exclude = line.exclude + [hit["rid"]]
	return true


## Where the shape stands behind a window.
static func _behind(window: ClimbWindow) -> Vector3:
	var at := window.outside - window.inward * 0.25
	return Vector3(at.x, 0.0, at.z)


@rpc("authority", "call_local", "reliable")
func _show_shape(at: Vector3, yaw: float) -> void:
	_count("shape")
	if not Career.has_scares or _shape:
		return
	_shape = _make_shape()
	job.add_child(_shape)
	_shape.global_position = at
	_shape.rotation.y = yaw
	_shape_left = SHAPE_SECONDS
	_stared = 0.0
	_was_seen = false


## A long coat and a tall hat, and nothing in between that anybody could describe later.
static func _make_shape() -> Node3D:
	var figure := Node3D.new()
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color("0b0a1c")
	dark.roughness = 1.0
	dark.rim_enabled = true
	dark.rim = 0.5
	for piece: Array in [[0.34, 0.22, 1.25, 0.62], [0.24, 0.2, 0.3, 1.38], [0.33, 0.33, 0.035, 1.78], [0.2, 0.215, 0.34, 1.96]]:
		var tube := CylinderMesh.new()
		tube.bottom_radius = piece[0]
		tube.top_radius = piece[1]
		tube.height = piece[2]
		_add(figure, tube, Vector3(0, piece[3], 0), dark)
	var head := SphereMesh.new()
	head.radius = 0.165
	head.height = 0.36
	_add(figure, head, Vector3(0, 1.66, 0), dark)
	# A short cape, and a collar turned up to the ears.
	for piece: Array in [[0.43, 0.3, 0.34, 1.16], [0.3, 0.13, 0.17, 1.415], [0.12, 0.2, 0.2, 1.53]]:
		var cape := CylinderMesh.new()
		cape.bottom_radius = piece[0]
		cape.top_radius = piece[1]
		cape.height = piece[2]
		_add(figure, cape, Vector3(0, piece[3], 0), dark)
	return figure


static func _add(to: Node3D, mesh: Mesh, at: Vector3, look: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.material_override = look
	to.add_child(part)
	return part


func _watch_shape(delta: float) -> void:
	if _shape == null:
		return
	_shape_left -= delta
	var camera := job.player.camera
	var way := _shape.global_position + Vector3.UP * 1.6 - camera.global_position
	var is_looking := (-camera.global_basis.z).dot(way.normalized()) > 0.9
	if is_looking and _can_see(camera.global_position, _shape.global_position):
		if not _was_seen:
			_was_seen = true
			_sting(-3.0)
			job.player.startle(0.35)
		_stared += delta
	if _stared > STARE or _shape_left <= 0.0 or way.slide(Vector3.UP).length() < SHAPE_NEAR:
		if _was_seen:
			job.extras.hud.say(LOST_SIGHT.pick_random())
		_shape.queue_free()
		_shape = null


# --- the mop ---

func _watch_mop() -> void:
	for one in job.crew.everyone():
		var way := _mop_spot.way_out - one.global_position
		if not one.is_hidden and absf(way.y) < 1.0 and way.slide(Vector3.UP).length() < MOP_NEAR:
			_mop_fell = true
			_drop_mop.rpc(_mop_spot.index)
			job.extras.add_noise(MOP_NOISE, _mop_spot.global_position, true)
			return


## It leaned on top of the wardrobe, and now it does not.
@rpc("authority", "call_local", "reliable")
func _drop_mop(index: int) -> void:
	if index < 0 or index >= job.tools.things.size() or not job.tools.things[index] is HidingSpot:
		return
	_count("mop")
	var spot: HidingSpot = job.tools.things[index]
	var out := -spot.view.basis.z
	var mop := _make_mop()
	add_child(mop)
	var floor_y := spot.way_out.y
	# The foot of the stick stays beside the wardrobe, and the wet end comes down.
	var foot := Vector3(spot.view.origin.x, floor_y, spot.view.origin.z) + spot.view.basis.x * 0.42 + out * 0.08
	mop.global_transform = Transform3D(Basis(Vector3.UP, atan2(out.x, out.z)), foot)
	var tween := mop.create_tween()
	tween.tween_property(mop, "rotation:x", 1.47, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(mop, "rotation:x", 1.36, 0.09)
	tween.tween_property(mop, "rotation:x", 1.47, 0.09)
	await get_tree().create_timer(0.4).timeout
	job.sounds.play_at("thud", foot + out, 0.0)
	if job.phase != Job.Phase.WORK or job.player.is_hidden or job.player.global_position.distance_to(foot) > 3.0:
		return
	_sting(-3.0)
	job.player.startle(0.7)
	job.extras.hud.say(MOP_WORDS.pick_random())
	Settings.win_trophy("mop")


static func _make_mop() -> Node3D:
	var mop := Node3D.new()
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("b98352")
	var cotton := StandardMaterial3D.new()
	cotton.albedo_color = Color("eef0f5")
	cotton.roughness = 1.0
	var clamp_look := StandardMaterial3D.new()
	clamp_look.albedo_color = Color("d9503f")
	var stick := CylinderMesh.new()
	stick.top_radius = 0.016
	stick.bottom_radius = 0.016
	stick.height = 1.5
	_add(mop, stick, Vector3(0, 0.75, 0), wood)
	var clip := CylinderMesh.new()
	clip.top_radius = 0.06
	clip.bottom_radius = 0.03
	clip.height = 0.1
	_add(mop, clip, Vector3(0, 1.48, 0), clamp_look)
	var random := RandomNumberGenerator.new()
	random.seed = 5
	# Each string goes up out of the clamp, bends over and hangs down around it.
	var piece := CapsuleMesh.new()
	piece.radius = 0.011
	piece.height = 0.075
	piece.radial_segments = 6
	piece.rings = 2
	var strings := MultiMesh.new()
	strings.transform_format = MultiMesh.TRANSFORM_3D
	strings.mesh = piece
	strings.instance_count = STRINGS * STRING_PIECES
	for i in STRINGS:
		var turn := Basis(Vector3.UP, random.randf() * TAU)
		var lean := random.randf_range(0.1, 0.9)
		var at := Vector3(0, 1.52, 0) + turn * Vector3(0, 0, random.randf_range(0.0, 0.045))
		for j in STRING_PIECES:
			var way := turn * Basis(Vector3.RIGHT, lean)
			strings.set_instance_transform(i * STRING_PIECES + j, Transform3D(way, at + way.y * 0.03))
			at += way.y * 0.058
			lean = minf(lean + random.randf_range(0.3, 0.75), 3.0)
	var mop_head := MultiMeshInstance3D.new()
	mop_head.multimesh = strings
	mop_head.material_override = cotton
	mop.add_child(mop_head)
	return mop


func _count(kind: String) -> void:
	seen[kind] = seen.get(kind, 0) + 1


func _sting(volume_db: float) -> void:
	if Career.has_scares:
		job.sounds.play("ghost_sting", volume_db)


func _clear() -> void:
	if _shape:
		_shape.queue_free()
		_shape = null
