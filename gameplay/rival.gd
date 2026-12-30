class_name Rival
extends Walker
## Grabby Gary, the burglar who stole all of this in the first place. He comes back for more: he sneaks in,
## takes something and walks out with it. Scare him, and he drops everything, some of his money too.

enum State { AWAY, COMING, TAKING, LEAVING, SCARED, FLEEING }

const ID := -7
const REWARD := 15
const FIRST_VISIT := 22.0
const REST := Vector2(35.0, 50.0)
const SNEAK_SPEED := 1.25
const CARRY_SPEED := 1.7
const FLEE_SPEED := 4.0
const BOO_DISTANCE := 1.35
const HIT_DISTANCE := 0.75
const HIT_SPEED := 2.5
const WHISTLE_DISTANCE := 6.0
const TAKE_SECONDS := 1.6
const SCARED_SECONDS := 0.9
const REACH := 1.1
const SHRIEK_NOISE := 10.0
const LOOK := {"hat": "top", "face": "mustache", "outfit": "royal", "back": "sack", "who": "rookie", "build": "tall", "nose": "long", "brows": "one", "hair": "bald"}
const DOOR_X := HousePlan.DOOR.x
## From behind the hedge to the front door.
const OUTSIDE := [Vector3(DOOR_X - 7.5, 0, 6.3), Vector3(DOOR_X, 0, 5.6), Vector3(DOOR_X, 0, 1.3)]
const DUMP := Vector3(DOOR_X - 2.6, 0.05, 6.2)
const TAUNTS := ["Finders keepers!", "Mine again!", "Lovely. I'll take it.", "Stole it once, stole it twice!"]

var job: Job
var state := State.AWAY
var avatar := Avatar.new()

var _wait := FIRST_VISIT
var _comes_by_himself := false
var _target := -1
var _carried := -1
var _is_paid := false
var _sync := 0.0
var _speech: Label3D
var _is_inside := false
var _last_walked := 0.0


func _ready() -> void:
	name = "Rival"
	is_puppet = not Net.is_host()
	_comes_by_himself = job.night.has("rival")
	avatar.set_look(Wardrobe.clean(LOOK))
	add_child(avatar)
	_speech = _speech_label(2.25)
	_speech.modulate = Color("ffd9f2")
	hide()
	job.finished.connect(func(_results, _pay): set_physics_process(false))


## Somebody sent for him.
func come() -> void:
	if state == State.AWAY:
		_wait = 0.0
		_comes_by_himself = true


func _physics_process(delta: float) -> void:
	if job.phase != Job.Phase.WORK:
		return
	if is_puppet:
		if visible:
			_follow_host(delta)
		_animate(delta)
		return
	match state:
		State.AWAY:
			_wait -= delta
			if _comes_by_himself and _wait <= 0.0:
				_try_to_come()
		State.COMING:
			speed = SNEAK_SPEED
			_go(delta)
			_look_for_trouble()
			if state == State.COMING and not is_moving:
				_arrive()
		State.TAKING:
			_wait -= delta
			if _can_take(_target):
				turn_toward(job.items[_target].global_position, delta)
			_look_for_trouble()
			if state == State.TAKING and _wait <= 0.0:
				_take()
		State.LEAVING, State.FLEEING:
			speed = CARRY_SPEED if state == State.LEAVING else FLEE_SPEED
			_go(delta)
			if state == State.LEAVING:
				_look_for_trouble()
			if state != State.SCARED and not is_moving:
				_walk_out()
		State.SCARED:
			_wait -= delta
			if _wait <= 0.0:
				state = State.FLEEING
				_leave()
	_carry()
	_animate(delta)
	_sync -= delta
	if Net.is_online and _sync <= 0.0:
		_sync = 1.0 / Extras.SYNCS_PER_SECOND
		_receive.rpc(global_position, rotation.y, state, is_moving, visible)


func _go(delta: float) -> void:
	_follow_path(delta)
	_is_inside = HousePlan.is_indoors(job.house_id, global_position)


## Something that lies free, inside, and that he can walk to.
func _can_take(index: int) -> bool:
	return index >= 0 and not job.holders().has(index) and not job.items[index].is_big and HousePlan.is_indoors(job.house_id, job.items[index].global_position)


func _try_to_come() -> void:
	_wait = 4.0
	var loot := range(job.items.size()).filter(_can_take)
	if loot.is_empty() or not job.extras.is_active:
		return
	_target = loot.pick_random()
	global_position = OUTSIDE[0]
	reset_physics_interpolation()
	_path = PackedVector3Array(OUTSIDE.slice(1))
	is_moving = true
	_is_paid = false
	state = State.COMING
	_appear.rpc(true)
	job.extras.say_to_all("Psst... Grabby Gary is back for more! Chase him off!")
	job.play_for_all("gary_snicker", global_position + Vector3.UP * 1.5)


func _arrive() -> void:
	if not _can_take(_target):
		var loot := range(job.items.size()).filter(_can_take)
		if loot.is_empty():
			_say.rpc("Nothing here? Pfff.")
			_go_home(State.LEAVING)
			return
		_target = loot.pick_random()
	var at := job.items[_target].global_position
	if HousePlan.story_at(at.y) == HousePlan.story_at(global_position.y) and Vector2(at.x - global_position.x, at.z - global_position.z).length() < REACH:
		_start_taking()
		return
	var before := global_position
	walk_to(at)
	if not is_moving or _path[-1].distance_to(before) < 0.25:
		_start_taking() # as close as he gets: he has long arms


func _start_taking() -> void:
	stop()
	state = State.TAKING
	_wait = TAKE_SECONDS
	_say.rpc("Ooooh...")
	job.play_for_all("gary_snicker", global_position + Vector3.UP * 1.5, -4.0)


func _take() -> void:
	var is_near: bool = _can_take(_target) and job.items[_target].global_position.distance_to(global_position) < REACH + 1.6
	if not is_near:
		_go_home(State.LEAVING)
		return
	_carried = _target
	job.holders()[_carried] = ID
	job.items[_carried].gravity_scale = 0.0
	job.items[_carried].sleeping = false
	_say.rpc(TAUNTS.pick_random())
	job.extras.say_to_all("Gary has the %s! Stop him!" % job.items[_carried].item_name)
	_go_home(State.LEAVING)


func _go_home(how: State) -> void:
	state = how
	_leave()


## To the front door, and then across the lawn.
func _leave() -> void:
	if _is_inside:
		walk_to(OUTSIDE[2])
	if not _is_inside or not is_moving:
		_walk_out()


func _walk_out() -> void:
	var way := Vector2(global_position.x - OUTSIDE[0].x, global_position.z - OUTSIDE[0].z)
	if way.length() < 0.3:
		_vanish()
		return
	_path = PackedVector3Array([OUTSIDE[1], OUTSIDE[0]] if absf(global_position.x - DOOR_X) < 0.6 and global_position.z < OUTSIDE[1].z - 0.2 else [OUTSIDE[0]])
	if _is_inside and global_position.distance_to(OUTSIDE[2]) > 0.8:
		_path = PackedVector3Array([OUTSIDE[2]])
	is_moving = true
	_is_inside = false


func _vanish() -> void:
	if _carried >= 0:
		var index := _carried
		let_go()
		job.items[index].set_down(DUMP)
		job.extras.say_to_all("Gary could not fit the %s in his pocket. It is in the front garden." % job.items[index].item_name)
	state = State.AWAY
	stop()
	_wait = randf_range(REST.x, REST.y)
	_appear.rpc(false)


## Puts whatever he has back into the world.
func let_go() -> void:
	if _carried < 0:
		return
	job.items[_carried].gravity_scale = 1.0
	job.holders().erase(_carried)
	_carried = -1


func _carry() -> void:
	if _carried < 0:
		return
	var item := job.items[_carried]
	var way := avatar.hands_position() - item.global_position
	if way.length() > 1.0:
		item.global_position = avatar.hands_position()
		way = Vector3.ZERO
	item.linear_velocity = way * 14.0
	item.angular_velocity *= 0.8
	item.hush(0.3)


## A burglar right behind him, something that flies at him, or grandpa.
func _look_for_trouble() -> void:
	for somebody in job.crew.everyone():
		var way := somebody.global_position - global_position
		if not somebody.is_hidden and absf(way.y) < 1.2 and Vector2(way.x, way.z).length() < BOO_DISTANCE:
			scare("BOO! Gary nearly jumped out of his socks.")
			return
	for i in job.items.size():
		var item := job.items[i]
		if i != _carried and not job.holders().has(i) and item.linear_velocity.length() > HIT_SPEED and item.global_position.distance_to(global_position + Vector3.UP) < HIT_DISTANCE:
			job.play_for_all("bonk", item.global_position)
			scare("BONK! Right on Gary's hat.")
			return
	var owner_of_it := job.extras.homeowner
	if owner_of_it.state == Homeowner.State.SEARCHING and owner_of_it.global_position.distance_to(global_position) < 2.2:
		scare("%s ran into Gary. Gary ran faster." % owner_of_it.info["grandpa"])


func hear_whistle(at: Vector3) -> void:
	if state in [State.COMING, State.TAKING, State.LEAVING] and at.distance_to(global_position) < WHISTLE_DISTANCE:
		scare("Gary thought that whistle was the police!")


func scare(line: String) -> void:
	if state in [State.AWAY, State.SCARED, State.FLEEING]:
		return
	let_go()
	stop()
	state = State.SCARED
	_wait = SCARED_SECONDS
	_say.rpc("AAAH!")
	job.play_for_all("gary_scream", global_position + Vector3.UP * 1.5)
	job.extras.add_noise(SHRIEK_NOISE, global_position)
	job.extras.say_to_all(line + ("" if _is_paid else " He lost $%d!" % REWARD))
	if not _is_paid:
		_is_paid = true
		_pay.rpc(global_position)


@rpc("authority", "call_local", "reliable")
func _pay(at: Vector3) -> void:
	Career.money += REWARD
	Career.save()
	Effects.stars(job, at + Vector3.UP * 1.2)
	job.sounds.play("cash", -6.0)
	Settings.win_trophy("gary")


@rpc("authority", "call_local", "reliable")
func _appear(is_here: bool) -> void:
	visible = is_here
	_speech.text = ""
	if is_here:
		global_position = OUTSIDE[0]
		_target_position = OUTSIDE[0]


@rpc("authority", "call_local", "reliable")
func _say(line: String) -> void:
	_speech.text = line
	await get_tree().create_timer(2.2).timeout
	if _speech.text == line:
		_speech.text = ""


@rpc("authority", "call_remote", "unreliable_ordered")
func _receive(at: Vector3, yaw: float, now: State, moves: bool, is_here: bool) -> void:
	_target_position = at
	_target_yaw = yaw
	state = now
	is_moving = moves
	visible = is_here


func _animate(delta: float) -> void:
	if not visible:
		return
	var pace := (walked - _last_walked) / delta
	_last_walked = walked
	avatar.gesture = "hands_up" if state in [State.SCARED, State.FLEEING] else ""
	avatar.face.mood = "scared" if state in [State.SCARED, State.FLEEING] else ("happy" if state in [State.LEAVING, State.TAKING] else "calm")
	avatar.animate(delta, pace, state == State.COMING, state == State.LEAVING)
