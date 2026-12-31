class_name Haunting
extends Node3D
## Great-Uncle Mortimer used to live in every one of these houses, or so he says. He floats through the walls after a
## burglar and shouts BOO: whatever they carry flies out of their hands, and the scream can be heard.
## He can not stand light: a flashlight right on him sends him away. But then grandpa sees the flashlight, too.
## Hidden burglars and burglars outside are safe. And grandpa is more afraid of him than anybody.
## The host moves him.

enum State { AWAY, DRIFTING, BOO, SHY }

const REACH := 1.05
const SPEED := 1.15
const FRIGHT_SPEED := 1.4
## Under the beam he can hardly move.
const LIT_SPEED := 0.25
const BEAM_LENGTH := 7.0
const BEAM_ANGLE := 17.0
const LIT_SECONDS := 0.85
const FIRST_VISIT := 24.0
const REST := Vector2(26.0, 40.0)
const FRIGHT_FIRST := 13.0
const FRIGHT_REST := Vector2(13.0, 22.0)
## He gets bored after this long.
const LONGEST := 24.0
const FAR := 6.5
const BOO_SECONDS := 1.0
const SHY_SECONDS := 0.9
const SCREAM := 13.0
const REWARD := 5
const MEETS := 2.4
const HUM_EVERY := 2.6
## How long he fills the whole view of whoever he got.
const IN_FACE := 0.75
const GREETING := "Brrr, so cold all of a sudden... Something comes through the wall! Shine your light on it! [F]"
const SHOOED := ["Too bright! He is off to haunt a coat rack.", "Shooed! That sheet needs a wash anyway.", "\"Do you MIND?!\" says the bedsheet."]
const BOOED := ["%s screamed like a kettle.", "%s jumped right out of both socks.", "BOO! %s will need new trousers."]
const MEETING := ["M-M-MORTIMER?! Back to bed!", "A GHOST! Not again!", "Nope. Nope nope nope."]

var job: Job
var state := State.AWAY
var model := GhostModel.new()
## Host only: how often he got somebody, and how often he was chased off.
var boos := 0
var shooed := 0

var _wait := FIRST_VISIT
var _comes_by_himself := false
var _age := 0.0
var _lit := 0.0
var _lit_by := 0
var _target: Node3D
var _to := Vector3.ZERO
var _yaw := 0.0
var _hum := 0.0
var _sync := 0.0
var _has_greeted := false
var _in_face := 0.0


func _ready() -> void:
	_comes_by_himself = job.night.has("haunted")
	if is_fright():
		_wait = FRIGHT_FIRST
	add_child(model)
	model.snap_to(0.0)
	hide()
	job.finished.connect(func(_results, _pay): _leave_stage())


static func is_fright() -> bool:
	return Modes.now() == "fright"


## Somebody called him.
func come() -> void:
	if state == State.AWAY:
		_comes_by_himself = true
		_wait = 0.0


func _physics_process(delta: float) -> void:
	if job.phase != Job.Phase.WORK or not Net.is_host():
		return
	match state:
		State.AWAY:
			_wait -= delta
			if _comes_by_himself and _wait <= 0.0:
				_try_to_come()
		State.DRIFTING:
			_drift(delta)
		State.BOO, State.SHY:
			_wait -= delta
			if _wait <= 0.0:
				_vanish()
	_sync -= delta
	if Net.is_online and _sync <= 0.0 and state != State.AWAY:
		_sync = 1.0 / Extras.SYNCS_PER_SECOND
		_receive.rpc(_to, _yaw, _lit)


## Burglars he can get at.
func _prey() -> Array[Node3D]:
	return job.crew.everyone().filter(func(one: Node3D) -> bool: return not one.is_hidden and HousePlan.is_indoors(job.house_id, one.global_position))


func _try_to_come() -> void:
	_wait = 2.0
	var prey := _prey()
	if prey.is_empty() or not job.extras.is_active or DevMode.is_unseen:
		return
	_target = prey.pick_random()
	var at := _target.global_position
	# Mostly where they look, so that they see him come.
	var ahead := _aim(_target).slide(Vector3.UP).normalized().rotated(Vector3.UP, randf_range(-1.1, 1.1))
	_to = Vector3(at.x, HousePlan.UPSTAIRS * HousePlan.story_at(at.y), at.z) + ahead * FAR
	_yaw = atan2(-ahead.x, -ahead.z)
	_age = 0.0
	_lit = 0.0
	_hum = 0.0
	_enter.rpc(State.DRIFTING, _to, _yaw, 0)
	if not _has_greeted:
		_has_greeted = true
		job.extras.say_to_all(GREETING)


func _drift(delta: float) -> void:
	_age += delta
	if not is_instance_valid(_target) or not _target in _prey():
		var prey := _prey()
		if prey.is_empty() or _age > LONGEST:
			_vanish()
			return
		prey.sort_custom(func(a, b): return a.global_position.distance_to(_to) < b.global_position.distance_to(_to))
		_target = prey[0]
	if _age > LONGEST:
		_vanish()
		return
	_hum -= delta
	if _hum <= 0.0:
		_hum = HUM_EVERY
		job.play_for_all("ghost_hum", _to + Vector3.UP * 1.2, -3.0)
	var by := _lit_by_whom()
	_lit = move_toward(_lit, LIT_SECONDS if by else 0.0, delta * (1.0 if by else 0.5))
	if by and _lit >= LIT_SECONDS:
		_shoo(by)
		return
	var goal := Vector3(_target.global_position.x, HousePlan.UPSTAIRS * HousePlan.story_at(_target.global_position.y), _target.global_position.z)
	var way := goal - _to
	var pace := LIT_SPEED if by else (FRIGHT_SPEED if is_fright() else SPEED)
	_to += way.limit_length(pace * delta)
	_yaw = rotate_toward(_yaw, atan2(way.x, way.z), 2.5 * delta)
	if _meets_owner():
		return
	if way.length() < REACH:
		_boo(_target)


## Who has him in the beam right now, or null.
func _lit_by_whom() -> Node3D:
	for one in job.crew.everyone():
		if not one.is_light_on() or one.is_hidden:
			continue
		var eyes: Vector3 = one.eye_position()
		var way := _to + Vector3.UP * 1.05 - eyes
		if way.length() > BEAM_LENGTH or rad_to_deg(_aim(one).angle_to(way)) > BEAM_ANGLE + 12.0 / maxf(0.6, way.length()):
			continue
		var line := PhysicsRayQueryParameters3D.create(eyes, eyes + way)
		line.exclude = [job.player.get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(line)
		if hit.is_empty() or hit["collider"] is Grabbable:
			return one
	return null


static func _aim(one: Node3D) -> Vector3:
	return -one.camera.global_basis.z if one is Player else Basis.from_euler(Vector3(one.pitch, one.rotation.y, 0.0)) * Vector3.FORWARD


func _shoo(by: Node3D) -> void:
	shooed += 1
	_wait = SHY_SECONDS
	_enter.rpc(State.SHY, _to, _yaw, job.crew.id_of(by))
	job.play_for_all("ghost_squeal", _to + Vector3.UP * 1.3, -2.0)
	job.extras.say_to_all(SHOOED.pick_random() + ("" if job.shift else " +$%d" % REWARD))


func _boo(who: Node3D) -> void:
	boos += 1
	var id := job.crew.id_of(who)
	_wait = BOO_SECONDS
	_enter.rpc(State.BOO, _to, _yaw, id)
	var at := who.global_position
	job.play_for_all("ghost_boo", at + Vector3.UP * 1.4, 0.0)
	job.extras.add_noise(SCREAM, at)
	job.extras.say_to_all(BOOED.pick_random() % Net.players.get(id, {"name": "Somebody"})["name"])
	var held: Variant = job.holders().find_key(id)
	if held != null:
		var away := (at - _to).slide(Vector3.UP).normalized()
		job.slip_from_hands(held, away * 1.4 + Vector3.UP * 1.8)


## Grandpa is the only one who believes in ghosts.
func _meets_owner() -> bool:
	var owner_ := job.extras.homeowner
	if not owner_.state in [Homeowner.State.SEARCHING, Homeowner.State.CHASING, Homeowner.State.ANSWERING] or job.excuse.is_busy() or job.fight.is_swinging():
		return false
	var way := owner_.global_position - _to
	if absf(way.y) > 1.2 or way.slide(Vector3.UP).length() > MEETS:
		return false
	owner_.believe(MEETING.pick_random())
	_wait = BOO_SECONDS
	_enter.rpc(State.BOO, _to, atan2(way.x, way.z), 0)
	job.play_for_all("ghost_boo", _to + Vector3.UP * 1.4, -3.0)
	job.play_for_all(owner_.voice("surprised"), owner_.global_position + Vector3.UP * 1.4, 2.0)
	_met_owner.rpc()
	return true


@rpc("authority", "call_local", "reliable")
func _met_owner() -> void:
	Settings.win_trophy("family")


func _vanish() -> void:
	var rest := FRIGHT_REST if is_fright() else REST
	_wait = randf_range(rest.x, rest.y)
	_comes_by_himself = job.night.has("haunted")
	_enter.rpc(State.AWAY, _to, _yaw, 0)


## who: the one he got, or the one with the flashlight.
@rpc("authority", "call_local", "reliable")
func _enter(now: State, at: Vector3, yaw: float, who: int) -> void:
	state = now
	_to = at
	_yaw = yaw
	match now:
		State.DRIFTING:
			global_position = at
			rotation.y = yaw
			model.snap_to(0.0)
			model.strength = 1.0
			show()
		State.SHY:
			Effects.puff(job, at + Vector3.UP * 0.9, 0.7)
			if not job.shift:
				Career.money += REWARD
				Career.save()
				job.sounds.play("cash", -10.0)
			if who == Net.my_id():
				Settings.win_trophy("shoo")
		State.BOO:
			if who == Net.my_id():
				job.player.startle(1.0)
				if Career.has_scares:
					_in_face = IN_FACE


@rpc("authority", "call_remote", "unreliable_ordered")
func _receive(at: Vector3, yaw: float, lit: float) -> void:
	_to = at
	_yaw = yaw
	_lit = lit


func _process(delta: float) -> void:
	if not visible:
		return
	var is_seen := state in [State.DRIFTING, State.BOO]
	model.strength = 1.0 if is_seen else 0.0
	model.arms = 1.0 if state == State.BOO else (0.0 if _lit > 0.05 else 0.35 + 0.3 * sin(Time.get_ticks_msec() * 0.0013))
	model.mouth = 1.0 if state == State.BOO else (0.5 if state == State.SHY else 0.18)
	model.shy = 1.0 if state == State.SHY else clampf(_lit / LIT_SECONDS, 0.0, 1.0) * 0.7
	model.drag = 1.0 if state == State.DRIFTING and _lit <= 0.05 else 0.0
	_in_face -= delta
	if _in_face > 0.0 and job.phase == Job.Phase.WORK:
		# Right in front of the eyes, and coming closer.
		var camera := job.player.camera
		var part := 1.0 - _in_face / IN_FACE
		var at := camera.global_transform * Vector3(0.03 * sin(part * 40.0), 0.0, -lerpf(1.25, 0.72, ease(part, 0.3)))
		global_position = at - Vector3.UP * 1.36
		rotation.y = camera.global_rotation.y
	else:
		var weight := 1.0 if _in_face > -delta * 1.5 and _in_face <= 0.0 else 1.0 - exp(-10.0 * delta)
		global_position = global_position.lerp(_to, weight)
		rotation.y = lerp_angle(rotation.y, _yaw, weight)
	model.animate(delta)
	if not is_seen and model.is_gone():
		hide()


func _leave_stage() -> void:
	state = State.AWAY
	_in_face = 0.0
	hide()
	set_physics_process(false)
