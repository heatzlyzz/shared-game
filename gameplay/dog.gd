class_name Dog
extends Walker
## Grandpa's dog. Naps, wanders and barks at strangers who come too close. Loves treats.
## Some nights the dog snatches one of the things and runs off with it. Take it back, trade it for a biscuit,
## or whistle: then the dog brings it. The host decides everything.

signal barked(at: Vector3)
signal stole(item: Grabbable)

enum State { NAPPING, WANDERING, GROWLING, HAPPY, FETCHING, PLAYING }

const GROWL_DISTANCE := 1.5
const SNEAK_GROWL_DISTANCE := 0.8
const GROWL_SECONDS := 1.8
const HAPPY_SECONDS := 40.0
const BARK_REST := 5.0
## Holds things like a burglar does, see Job.holders().
const ID := -8
## Seconds into the night, how likely it is, and how long the fun lasts.
const STEALS_AFTER := Vector2(22.0, 55.0)
const STEALS_CHANCE := 0.65
const PLAY_SECONDS := 24.0
const CALM_SPEED := 0.8
const RUN_SPEED := 2.35
const FETCH_SPEED := 1.5
const SNATCH := 0.65
## No higher than this above the floor: the dog has short legs.
const HIGHEST := 1.0
const RUNS_FROM := 2.8
const MOUTH := Vector3(0, 0.33, 0.4)
const WAITS := 4.0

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
var _steal_in := INF
var _wanted := -1
var _loot := -1
## Somebody whistled: brings it, and does not run away for a while.
var _is_called := false
var _waits := 0.0
var _think := 0.0


func _ready() -> void:
	speed = CALM_SPEED
	_build()


## Host only, when the night starts. The first job is quiet.
func plan_mischief() -> void:
	if not job.is_first() and randf() < STEALS_CHANCE:
		_steal_in = randf_range(STEALS_AFTER.x, STEALS_AFTER.y)


## Wiggling makes it hard to aim at: near enough is good enough.
func loot_near(player: Player) -> Grabbable:
	if _loot < 0 or player.held_item:
		return null
	var way := job.items[_loot].global_position + Vector3.UP * 0.12 - player.eye_position()
	return job.items[_loot] if way.length() < 2.4 and (-player.camera.global_basis.z).angle_to(way) < deg_to_rad(24.0) else null


func has_loot() -> bool:
	return _loot >= 0


## Small, loose, inside, and low enough. Things that already stand in their place only when there is nothing else.
func _find_loot() -> int:
	var astray := []
	var tidy := []
	for i in job.items.size():
		var item := job.items[i]
		if item.is_big or job.holders().has(i) or job.mischief.naughty.has(i) or not HousePlan.is_indoors(job.house_id, item.global_position):
			continue
		if item.global_position.y - _on_floor(item.global_position).y > HIGHEST or item.linear_velocity.length() > 0.5:
			continue
		(tidy if job.off_by(item) < Job.CLOSE_DISTANCE else astray).append(i)
	return astray.pick_random() if not astray.is_empty() else (tidy.pick_random() if not tidy.is_empty() else -1)


func _fetch() -> void:
	_wanted = _find_loot()
	if _wanted < 0:
		_steal_in = 8.0 # nothing here yet
		return
	_steal_in = INF
	state = State.FETCHING
	_timer = 25.0
	_think = 0.0
	_speech.text = "?!"


func _go_fetch(delta: float) -> void:
	var item := job.items[_wanted]
	if job.holders().has(_wanted) or item.global_position.y - _on_floor(item.global_position).y > HIGHEST or _timer <= 0.0:
		_steal_in = 12.0
		_wander()
		return
	_think -= delta
	if _think <= 0.0:
		_think = 0.5
		walk_to(item.global_position)
	speed = FETCH_SPEED
	_follow_path(delta)
	speed = CALM_SPEED
	var way := item.global_position - global_position
	var far := Vector2(way.x, way.z).length()
	if absf(way.y) < HIGHEST + 0.2 and (far < SNATCH or not is_moving and far < SNATCH + 0.7):
		_snatch()
	elif not is_moving:
		_steal_in = 12.0 # out of reach after all
		_wander()


func _snatch() -> void:
	_loot = _wanted
	var item := job.items[_loot]
	job.holders()[_loot] = ID
	item.gravity_scale = 0.0
	item.sleeping = false
	stop()
	state = State.PLAYING
	_timer = PLAY_SECONDS
	_is_called = false
	_think = 0.0
	_speech.text = "Mine!"
	job.play_for_all("dog_happy", global_position)
	job.extras.say_to_all("%s has the %s! Snatch it back, whistle [V], or give a biscuit [Q]." % [Houses.ALL[job.house_id]["dog"], item.item_name])
	stole.emit(item)


## Out of the mouth. "is_taken" when it goes straight into somebody's hands.
func drop(is_taken := false) -> void:
	if _loot < 0:
		return
	var item := job.items[_loot]
	job.holders().erase(_loot)
	if not is_taken:
		item.gravity_scale = 1.0
		item.linear_velocity = Vector3.ZERO
	item.hush(0.8)
	_loot = -1
	_is_called = false
	if state == State.PLAYING:
		_rest = BARK_REST # no hard feelings
		_wander()


## Somebody pulls it out of the mouth. Called before it lands in their hands.
func lose(id: int) -> void:
	drop(true)
	_speech.text = "Aww..."
	job.play_for_all("dog_growl", global_position, -8.0)
	job.extras.won_back.rpc_id(id)


func _play(delta: float) -> void:
	_carry()
	if _timer <= 0.0:
		job.extras.say_to_all("%s got tired of the %s." % [Houses.ALL[job.house_id]["dog"], job.items[_loot].item_name])
		drop()
		return
	_think -= delta
	if _is_called:
		if is_moving:
			speed = RUN_SPEED
			_follow_path(delta)
			speed = CALM_SPEED
			return
		_waits -= delta
		if is_instance_valid(friend):
			turn_toward(friend.global_position, delta)
		if _waits <= 0.0:
			_is_called = false
		return
	var chaser := _nearest_burglar()
	if _think <= 0.0:
		if chaser and chaser.global_position.distance_to(global_position) < RUNS_FROM:
			_think = 0.7
			walk_to(_away_from(chaser))
		elif not is_moving:
			_think = randf_range(0.6, 1.4)
			walk_to(random_floor_point())
			if randf() < 0.5:
				job.play_for_all("squeak", global_position, -8.0)
	speed = RUN_SPEED
	_follow_path(delta)
	speed = CALM_SPEED


func _nearest_burglar() -> Node3D:
	var best: Node3D = null
	for somebody in job.crew.everyone():
		if not somebody.is_hidden and (best == null or somebody.global_position.distance_to(global_position) < best.global_position.distance_to(global_position)):
			best = somebody
	return best


## The best of a few spots: far from them, and not on a way that leads past them.
func _away_from(chaser: Node3D) -> Vector3:
	var best := global_position
	var highest := -INF
	var out := (global_position - chaser.global_position) * Vector3(1, 0, 1)
	for i in 5:
		var spot := random_floor_point()
		walk_to(spot)
		if _path.is_empty():
			continue
		var first := (_path[0] - global_position) * Vector3(1, 0, 1)
		var worth := minf(spot.distance_to(chaser.global_position), 7.0) + 4.0 * first.normalized().dot(out.normalized())
		if worth > highest:
			highest = worth
			best = spot
	return best


func _carry() -> void:
	var item := job.items[_loot]
	var size := ((item.get_node("Shape") as CollisionShape3D).shape as BoxShape3D).size
	var goal := global_transform * (MOUTH + Vector3(0, -size.y * 0.55, size.z * 0.35))
	goal.y = maxf(goal.y, global_position.y + 0.03)
	var way := goal - item.global_position
	if way.length() > 0.7:
		item.global_position = goal
		way = Vector3.ZERO
	item.linear_velocity = way * 18.0
	item.angular_velocity = Vector3.UP * angle_difference(item.global_rotation.y, global_rotation.y) * 10.0
	item.hush(0.3)


func give_treat(from: Node3D) -> void:
	drop()
	friend = from
	stop()
	state = State.HAPPY
	_timer = HAPPY_SECONDS
	_speech.text = "<3"
	job.play_for_all("treat_crunch", global_position)
	job.play_for_all("dog_happy", global_position)


## Somebody whistled.
func come(to: Vector3) -> void:
	if state == State.PLAYING:
		_is_called = true
		_waits = WAITS
		friend = _nearest_to(to)
		_speech.text = "!"
		walk_to(to)
	if state in [State.NAPPING, State.WANDERING]:
		state = State.WANDERING
		_timer = 6.0
		walk_to(to)


func _nearest_to(at: Vector3) -> Node3D:
	var all := job.crew.everyone()
	all.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.global_position.distance_to(at) < b.global_position.distance_to(at))
	return all[0]


func fall_silent() -> void:
	if not is_puppet:
		drop()
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	_time += delta
	if is_puppet:
		_follow_host(delta)
		_animate(delta)
		return
	_timer -= delta
	_rest = maxf(0.0, _rest - delta)
	_steal_in -= delta
	if _steal_in <= 0.0 and state in [State.NAPPING, State.WANDERING]:
		_fetch()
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
		State.FETCHING:
			_go_fetch(delta)
		State.PLAYING:
			_play(delta)
		State.HAPPY:
			_follow_friend(delta)
			if _timer <= 0.0 or not is_instance_valid(friend):
				_wander()
	_animate(delta)


func _is_bothered() -> bool:
	if _rest > 0.0 or DevMode.is_unseen:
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
	face.mood = {State.NAPPING: "asleep", State.GROWLING: "angry", State.HAPPY: "happy", State.PLAYING: "happy"}.get(state, "calm")
	var wag: float = {State.HAPPY: 16.0, State.WANDERING: 6.0, State.FETCHING: 9.0, State.PLAYING: 18.0}.get(state, 0.0)
	model.animate(delta, walked, is_moving, state == State.NAPPING, wag, state == State.GROWLING)


func _build() -> void:
	model = DogModel.new(fur)
	add_child(model)
	_speech = _speech_label(0.8)


## What guests need to know to show the dog.
func get_sync() -> Array:
	return [global_position, rotation.y, state, is_moving, _speech.text, _loot]


func apply_sync(data: Array) -> void:
	_target_position = data[0]
	_target_yaw = data[1]
	state = data[2]
	is_moving = data[3]
	_speech.text = data[4]
	_loot = data[5]
