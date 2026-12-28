class_name Dog
extends Walker
## Grandpa's dog. Naps, wanders and barks at strangers who come too close. Loves treats.

signal barked(at: Vector3)

enum State { NAPPING, WANDERING, GROWLING, HAPPY }

const GROWL_DISTANCE := 1.5
const SNEAK_GROWL_DISTANCE := 0.8
const GROWL_SECONDS := 1.8
const HAPPY_SECONDS := 40.0
const BARK_REST := 5.0

var state := State.NAPPING
var job: Job
## Who the dog is bothered by, or in love with.
var friend: Node3D
var fur := Color.WHITE
var model: DogModel

var _timer := 5.0
var _rest := 0.0
var _time := 0.0
var _speech: Label3D


func _ready() -> void:
	speed = 0.8
	_build()


func give_treat(from: Node3D) -> void:
	friend = from
	stop()
	state = State.HAPPY
	_timer = HAPPY_SECONDS
	_speech.text = "<3"
	job.play_for_all("treat_crunch", global_position)
	job.play_for_all("dog_happy", global_position)


## Somebody whistled.
func come(to: Vector3) -> void:
	if state in [State.NAPPING, State.WANDERING]:
		state = State.WANDERING
		_timer = 6.0
		walk_to(to)


func fall_silent() -> void:
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	_time += delta
	if is_puppet:
		_follow_host(delta)
		_animate(delta)
		return
	_timer -= delta
	_rest = maxf(0.0, _rest - delta)
	match state:
		State.NAPPING:
			_speech.text = "z" if fmod(_time, 2.0) < 1.0 else "zZ"
			if _is_bothered():
				_start_growling()
			elif _timer <= 0.0:
				_wander()
		State.WANDERING:
			_speech.text = ""
			_follow_path(delta)
			if _is_bothered():
				_start_growling()
			elif not is_moving and _timer <= 0.0:
				if randf() < 0.3:
					state = State.NAPPING
					_timer = randf_range(5.0, 9.0)
				else:
					_wander()
		State.GROWLING:
			turn_toward(friend.global_position, delta)
			if not _is_bothered():
				_wander()
			elif _timer <= 0.0:
				_bark()
		State.HAPPY:
			_follow_friend(delta)
			if _timer <= 0.0 or not is_instance_valid(friend):
				_wander()
	_animate(delta)


func _is_bothered() -> bool:
	if _rest > 0.0:
		return false
	for somebody in job.crew.everyone():
		if somebody.is_hidden:
			continue
		var limit := SNEAK_GROWL_DISTANCE if somebody.is_sneaking else GROWL_DISTANCE
		var who := job.crew.id_of(somebody)
		limit *= (0.6 if Skills.knows(who, "animal") else 1.0) * (0.5 if Gear.knows(who, "perfume") else 1.0) * (Burglars.DOG if Burglars.of(who) == "cat" else 1.0)
		if global_position.distance_to(somebody.global_position) < limit:
			friend = somebody
			return true
	return false


func _start_growling() -> void:
	stop()
	state = State.GROWLING
	_timer = GROWL_SECONDS * (2.0 if Skills.knows(job.crew.id_of(friend), "belly") else 1.0)
	_speech.text = "Grrr..."
	job.play_for_all("dog_growl", global_position)


func _bark() -> void:
	_rest = BARK_REST
	job.play_for_all("dog_bark", global_position)
	barked.emit(global_position)
	_wander()
	_speech.text = "WOOF!"


func _wander() -> void:
	state = State.WANDERING
	_timer = randf_range(3.0, 6.0)
	walk_to(random_floor_point())
	if randf() < 0.6:
		job.play_for_all("dog_sniff", global_position, -4.0)


func _follow_friend(delta: float) -> void:
	if not is_instance_valid(friend):
		return
	var distance := global_position.distance_to(friend.global_position)
	if distance > 1.4 and fmod(_time, 0.5) < delta:
		walk_to(friend.global_position)
	elif distance < 1.0:
		stop()
	_follow_path(delta)


func _animate(delta: float) -> void:
	var face := model.face
	var is_near := is_instance_valid(friend) and state in [State.GROWLING, State.HAPPY]
	face.target = friend.eye_position() if is_near else Vector3.INF
	face.mood = {State.NAPPING: "asleep", State.GROWLING: "angry", State.HAPPY: "happy"}.get(state, "calm")
	var wag: float = {State.HAPPY: 16.0, State.WANDERING: 6.0}.get(state, 0.0)
	model.animate(delta, walked, is_moving, state == State.NAPPING, wag, state == State.GROWLING)


func _build() -> void:
	model = DogModel.new(fur)
	add_child(model)
	_speech = _speech_label(0.8)


## What guests need to know to show the dog.
func get_sync() -> Array:
	return [global_position, rotation.y, state, is_moving, _speech.text]


func apply_sync(data: Array) -> void:
	_target_position = data[0]
	_target_yaw = data[1]
	state = data[2]
	is_moving = data[3]
	_speech.text = data[4]
