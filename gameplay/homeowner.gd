class_name Homeowner
extends Walker
## Sleeps down the hall. Wakes up when it gets too noisy, then searches with a flashlight.

signal spoke(line: String)
signal caught_somebody
signal went_to_bed

enum State { ASLEEP, WAKING, SEARCHING, LEAVING, SLEEPWALKING, CHASING, ANSWERING, ON_PHONE }

const WAKE_SECONDS := 3.0
const SEARCH_STOPS := 4
const LOOK_SECONDS := 2.2
## Seconds he looks the other way after a good excuse.
const EXCUSED_SECONDS := 9.0
const EXCUSES := ["Uh... I'm the plumber?", "You are dreaming...", "Free carpet inspection!", "I'm your new lamp.", "Wrong house! Lovely curtains, though.", "I am the ghost of laundry past.", "Sock delivery!"]
## Closer than this, and a sleepwalker wakes up.
const BUMP_DISTANCE := 0.62
const SLEEPWALK_SPEED := 0.55
const SLEEPWALK_STOPS := 7
const VIEW_ANGLE := 32.0
## How far he sees somebody in the dark, and somebody in full light.
const VIEW_DISTANCE := 2.6
const LIT_VIEW_DISTANCE := 7.5
## Halfway up the stairs he can still see somebody, but not on another floor.
const OTHER_FLOOR := 1.9

var state := State.ASLEEP
## Whether he had to get up at all tonight.
var was_woken := false
var job: Job
## Who he is looking at.
var watched: Node3D
var bedroom := Vector3.ZERO
## Rises from 0 to 1 while the player is in the flashlight beam.
var suspicion := 0.0
## Set for each house: his name, pajamas and how fast he notices people.
var info: Dictionary = Houses.ALL["cottage"]
var model: HomeownerModel

var _timer := 0.0
var _stops_left := 0
var _noise_at := Vector3.ZERO
var _last_step := 0.0
var _speech: Label3D
var _excused := 0.0
## A washer or a television that somebody left on, and he is on his way to it.
var _chore: Gadget
var _is_watching_tv := false
## In the movie he only stands there and scolds.
var _scolds_at := Vector3.INF
## Peer ids of who has used up their excuse tonight.
var _talked := {}
## What he says on the phone, one line after the other.
var _talk := []


## Burglar -> where they were, and for how long they have not moved.
var _still := {}


func _ready() -> void:
	speed = info["speed"]
	_build()
	hide()


## Something loud happened. Starts waking up, with a warning first.
func wake(noise_at: Vector3) -> void:
	if Modes.now() == "relaxed":
		return
	_noise_at = noise_at
	if state == State.SLEEPWALKING:
		_wake_on_his_feet()
		return
	if state != State.ASLEEP:
		return
	state = State.WAKING
	was_woken = true
	_timer = WAKE_SECONDS
	spoke.emit("%s: Mmmh? Is somebody there?   HIDE!" % info["grandpa"])
	job.play_for_all(voice("surprised"), bedroom, 1.0)


## His or her own nonsense: sleepy, dreaming, surprised, angry or huh. Everybody hears the same one.
func voice(mood: String) -> String:
	return SoundBox.variant("%s_%s" % [info.get("who", "grandpa"), mood])


## Really up, and not just walking in a dream?
func is_awake() -> bool:
	return state in [State.WAKING, State.SEARCHING, State.LEAVING, State.CHASING, State.ANSWERING, State.ON_PHONE]


## The phone rings, see PrankCall. That is nobody's fault, so the star for not waking him stays.
func answer() -> void:
	if state == State.ASLEEP:
		state = State.WAKING
		_timer = WAKE_SECONDS
		spoke.emit("%s: Who calls at this hour?!   HIDE!" % info["grandpa"])
		job.play_for_all(voice("surprised"), bedroom, 1.0)
	elif state in [State.SEARCHING, State.LEAVING]:
		_go_answer()


func _go_answer() -> void:
	state = State.ANSWERING
	_speech.text = ["Coming, coming!", "Who calls at this hour?!", "Hold your horses!"].pick_random()
	walk_to(job.prank.stand)


func _answer(delta: float) -> void:
	if suspicion > 0.0 and is_instance_valid(watched):
		turn_toward(watched.global_position, delta, 2.0)
		return
	if is_moving:
		_follow_path(delta)
		return
	state = State.ON_PHONE
	suspicion = 0.0
	_talk = PrankCall.TALKS.pick_random().duplicate()
	_timer = 0.0


## Sees nobody. Turns around slowly, like everybody on the phone.
func _chat(delta: float) -> void:
	suspicion = 0.0
	for somebody: Node3D in job.crew.everyone():
		var way := somebody.global_position - global_position
		if not DevMode.is_unseen and not somebody.is_hidden and absf(way.y) < OTHER_FLOOR and Vector2(way.x, way.z).length() < PrankCall.BUMP:
			hang_up(somebody.global_position, "I will call you back!")
			return
	_timer -= delta
	rotation.y += 0.35 * sin(_timer * 1.1) * delta
	if _timer > 0.0:
		return
	if _talk.is_empty():
		_speech.text = "Hmph. Back to bed."
		state = State.LEAVING
		walk_to(bedroom)
		return
	_timer = PrankCall.TALK_LINE
	_speech.text = _talk.pop_front()
	job.play_for_all(voice(["huh", "surprised", "sleepy", "angry"].pick_random()), global_position + Vector3.UP * 1.4, -4.0)


## Something in the house is more important than the phone.
func hang_up(noise_at: Vector3, line := "Hold on. What was that?!") -> void:
	if state != State.ON_PHONE:
		return
	state = State.SEARCHING
	_stops_left = 2
	_timer = LOOK_SECONDS
	_excused = 0.8
	job.play_for_all(voice("huh"), global_position, 0.0)
	walk_to(noise_at)
	_speech.text = line


## Gets out of bed without waking up. He sees nothing, but do not bump into him.
func sleepwalk() -> void:
	if state != State.ASLEEP:
		return
	state = State.SLEEPWALKING
	global_position = bedroom
	reset_physics_interpolation()
	suspicion = 0.0
	_stops_left = SLEEPWALK_STOPS
	_timer = 0.0
	show()
	walk_to(random_floor_point())


func _dream_on(delta: float) -> void:
	for somebody: Node3D in job.crew.everyone():
		var way := somebody.global_position - global_position
		if not DevMode.is_unseen and not somebody.is_hidden and absf(way.y) < OTHER_FLOOR and Vector2(way.x, way.z).length() < BUMP_DISTANCE:
			_wake_on_his_feet()
			return
	if is_moving:
		var usual := speed
		speed *= SLEEPWALK_SPEED
		_follow_path(delta)
		speed = usual
		return
	if _stops_left <= 0:
		state = State.ASLEEP
		_speech.text = ""
		hide()
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = randf_range(1.5, 3.0)
	_stops_left -= 1
	_speech.text = Dreams.WALKING.pick_random()
	job.play_for_all(voice("dreaming"), global_position, -3.0)
	walk_to(bedroom if _stops_left == 0 else random_floor_point())


func _wake_on_his_feet() -> void:
	was_woken = true
	state = State.SEARCHING
	suspicion = 0.0
	_stops_left = SEARCH_STOPS
	_timer = LOOK_SECONDS
	stop()
	_excused = 1.4
	_speech.text = "HUH?!"
	job.play_for_all(voice("huh"), global_position, 1.0)
	spoke.emit("%s: %s   HIDE!" % [info["grandpa"], Dreams.WOKEN.pick_random() % _room_name()])


func _room_name() -> String:
	var best := "hallway"
	var shortest := INF
	for room: Node3D in job.house.get_node("Rooms").get_children():
		var away := room.global_position.distance_to(global_position)
		if away < shortest:
			shortest = away
			best = String(room.name).capitalize().to_lower()
	return best


func fall_silent() -> void:
	set_physics_process(false)


## Turns to somebody and shakes a fist, for the movie at the end of the night.
func scold(at: Vector3) -> void:
	rotation.y = atan2(at.x - global_position.x, at.z - global_position.z)
	model.anger = 1.0
	model.face.mood = "angry"
	model.face.target = at + Vector3.UP * 1.4
	_scolds_at = model.face.target
	_speech.text = ""


func _physics_process(delta: float) -> void:
	if _scolds_at.is_finite():
		model.face.mood = "angry"
		model.face.target = _scolds_at
		model.anger = 1.0
		model.animate(delta, walked, false)
		return
	if is_puppet:
		if visible:
			_follow_host(delta)
			_animate(delta)
		return
	if job.excuse.is_busy():
		# Waits for an answer, and sees nobody else meanwhile.
		suspicion = 1.0
		if is_instance_valid(watched):
			turn_toward(watched.global_position, delta, 3.0)
		_animate(delta)
		return
	match state:
		State.WAKING:
			_timer -= delta
			if _timer <= 0.0:
				_enter_room()
		State.SEARCHING:
			_search(delta)
			_look_for_player(delta)
		State.CHASING:
			job.fight.chase(delta)
		State.ANSWERING:
			_answer(delta)
			if state == State.ANSWERING:
				_look_for_player(delta)
		State.ON_PHONE:
			_chat(delta)
		State.LEAVING:
			_follow_path(delta)
			_look_for_player(delta)
			if not is_moving:
				state = State.ASLEEP
				hide()
				went_to_bed.emit()
		State.SLEEPWALKING:
			_dream_on(delta)
	if visible:
		_animate(delta)


func _enter_room() -> void:
	state = State.SEARCHING
	global_position = bedroom
	reset_physics_interpolation()
	suspicion = 0.0
	_stops_left = SEARCH_STOPS
	_timer = LOOK_SECONDS
	show()
	job.play_for_all("door", global_position)
	if job.prank.is_ringing:
		_go_answer()
	else:
		walk_to(_noise_at)


## The floor moved. For a moment there is only the wall to hold on to.
func stumble() -> void:
	if state != State.SEARCHING or suspicion > 0.0:
		return
	stop()
	_timer = LOOK_SECONDS
	_excused = maxf(_excused, 1.5)
	_speech.text = ["Whoa! Easy, old girl!", "Sea legs, do not fail me now!", "Who is driving this house?!"].pick_random()


## He heard something while he was up: goes there next, without counting it as one of his stops.
func investigate(at: Vector3) -> void:
	if state != State.SEARCHING or suspicion > 0.0:
		return
	_chore = null
	_is_watching_tv = false
	_speech.text = "What was that?!"
	job.play_for_all(voice("huh"), global_position, -2.0)
	_timer = LOOK_SECONDS
	walk_to(at)


func _search(delta: float) -> void:
	if suspicion > 0.0 and is_instance_valid(watched):
		# Stop and stare at whatever that is.
		turn_toward(watched.global_position, delta, 2.0)
		return
	if is_moving:
		_follow_path(delta)
		return
	if _chore:
		_do_chore(delta)
		return
	# Stand still and sweep the flashlight around.
	_timer -= delta
	rotation.y += sin(_timer * 2.6) * 1.3 * delta
	if _timer > 0.0:
		return
	_timer = LOOK_SECONDS
	_stops_left -= 1
	_chore = job.tools.running()
	if _chore:
		_stops_left = maxi(_stops_left, 1)
		_timer = 1.6
		_speech.text = "Did I leave the TV on?" if _chore.kind == "tv" else "What is that rumbling?"
		walk_to(_chore.stand)
		return
	if _stops_left > 0:
		_speech.text = ["Hello?", "Must be the wind...", "%s? Is that you?" % info["dog"], "I heard that!", "I have a slipper and I will use it!", "If you are a ghost, wipe your feet!", "Barbara?... No. Barbara has a key.", "My knees make less noise than that!"].pick_random()
		job.play_for_all(voice(["huh", "angry"].pick_random()), global_position, -4.0)
		walk_to(random_floor_point())
	else:
		_speech.text = "Hmph. Back to bed."
		job.play_for_all(voice("sleepy"), global_position, -2.0)
		state = State.LEAVING
		walk_to(bedroom)


## The washer gets switched off. The television gets watched first, and then nobody behind him matters.
func _do_chore(delta: float) -> void:
	if not is_instance_valid(_chore) or not _chore.is_on():
		_chore = null
		_is_watching_tv = false
		return
	turn_toward(_chore.furniture.global_position, delta, 4.0)
	if _chore.kind == "tv" and not _is_watching_tv:
		_is_watching_tv = true
		_timer = Gadget.SHOW_SECONDS
		_talk = Gadget.SHOW_LINES.duplicate()
	if _is_watching_tv:
		_excused = 0.6
		suspicion = 0.0
		if not _talk.is_empty() and _timer < Gadget.SHOW_SECONDS * _talk.size() / Gadget.SHOW_LINES.size():
			_speech.text = _talk.pop_front()
			job.play_for_all(voice(["huh", "sleepy"].pick_random()), global_position + Vector3.UP * 1.4, -4.0)
	_timer -= delta
	if _timer > 0.0:
		return
	_speech.text = "Well. That is enough fish." if _is_watching_tv else Gadget.WASH_LINES.pick_random()
	job.tools.switch_off(_chore)
	_is_watching_tv = false
	_chore = null
	_timer = LOOK_SECONDS


func _look_for_player(delta: float) -> void:
	_excused -= delta
	if _excused > 0.0:
		return
	var seen: Node3D = null
	for somebody in job.crew.everyone():
		if can_see(somebody) and not _is_lamp(somebody, delta):
			seen = somebody
	if seen:
		watched = seen
		if suspicion == 0.0:
			job.play_for_all("alert", watched.eye_position(), 2.0)
		var who := job.crew.id_of(seen)
		suspicion += delta / info["spot"] * (0.5 if Skills.knows(who, "pajamas") else 1.0) * Burglars.suspicion(who) * (Emotes.DEAD_DOUBT if seen.emote == "dead" else 1.0)
		if seen.emote != "dead":
			_speech.text = "!"
		elif not _speech.text in Emotes.RUG_LINES:
			_speech.text = Emotes.RUG_LINES.pick_random()
		if suspicion >= 1.0 and (Skills.knows(who, "talker") or job.is_first()) and not _talked.has(who):
			_talked[who] = true
			_excuse()
		elif suspicion >= 1.0:
			if job.excuse.ask(who):
				_speech.text = "Well?!"
				stop()
			else:
				job.fight.begin(seen)
	else:
		suspicion = maxf(0.0, suspicion - delta)


## Somebody with a lampshade on who does not move is just a lamp, unless he bumps into it.
func _is_lamp(somebody: Node3D, delta: float) -> bool:
	if not Gear.knows(job.crew.id_of(somebody), "lampshade"):
		return false
	var still: Array = _still.get(somebody, [somebody.global_position, 0.0])
	var moved: bool = somebody.global_position.distance_to(still[0]) > 0.2 * delta
	_still[somebody] = [somebody.global_position, 0.0 if moved else still[1] + delta]
	if _still[somebody][1] < Gear.LAMP_SECONDS or global_position.distance_to(somebody.global_position) < Gear.LAMP_DISTANCE:
		return false
	if suspicion == 0.0:
		_speech.text = "Nice lamp."
	return true


## Says something short above his head. "is_loud" is for when everybody should jump.
func say(line: String, mood: String, is_loud := false) -> void:
	_speech.text = line
	job.play_for_all(voice(mood), global_position + Vector3.UP * 1.4, 3.0 if is_loud else 0.0)


func catch_them() -> void:
	_speech.text = "PUT THAT... back?"
	caught_somebody.emit()


func _excuse() -> void:
	believe("Oh. Carry on, then.")
	spoke.emit("You: \"%s\"   %s: \"Oh. Carry on, then.\"" % [EXCUSES.pick_random(), info["grandpa"]])


## Falls for it, and shuffles off to bed.
func believe(line: String) -> void:
	suspicion = 0.0
	_excused = EXCUSED_SECONDS
	_speech.text = line
	job.play_for_all(voice("sleepy"), global_position)
	spoke.emit("%s: %s" % [info["grandpa"], line])
	state = State.LEAVING
	walk_to(bedroom)


func can_see(somebody: Node3D) -> bool:
	if DevMode.is_unseen or somebody.is_hidden or absf(somebody.global_position.y - global_position.y) > OTHER_FLOOR:
		return false
	var eyes := global_position + Vector3.UP * 1.5
	var target: Vector3 = somebody.eye_position()
	var to_player := target - eyes
	var reach := lerpf(VIEW_DISTANCE, LIT_VIEW_DISTANCE, job.tools.visibility(somebody))
	if Skills.knows(job.crew.id_of(somebody), "ghost"):
		reach *= 0.75
	if to_player.length() > reach:
		return false
	var flat := Vector3(to_player.x, 0.0, to_player.z)
	if flat.length() > 0.4 and rad_to_deg(global_basis.z.angle_to(flat)) > VIEW_ANGLE:
		return false
	var query := PhysicsRayQueryParameters3D.create(eyes, target)
	query.exclude = [job.player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit["collider"] is Grabbable


func _animate(delta: float) -> void:
	var face := model.face
	if state == State.CHASING:
		face.target = watched.eye_position() if is_instance_valid(watched) else Vector3.INF
		face.mood = "angry"
	elif suspicion > 0.0:
		var who := watched if is_instance_valid(watched) else job.player as Node3D
		face.target = who.eye_position()
		face.mood = "angry" if suspicion > 0.35 else "scared"  # first a fright, then a fist
	else:
		face.target = Vector3.INF
		if state != State.SLEEPWALKING:  # dream() closes the eyes
			face.mood = "sleepy" if state == State.LEAVING else "searching"
	model.anger = move_toward(model.anger, 1.0 if suspicion > 0.35 else 0.0, delta * 4.0)
	model.fury = move_toward(model.fury, 1.0 if state == State.CHASING else 0.0, delta * 4.0)
	model.bat.visible = state not in [State.SLEEPWALKING, State.ON_PHONE]
	# He stands still to stare, also halfway through a walk.
	model.animate(delta, walked, is_moving and not (state in [State.SEARCHING, State.ANSWERING] and suspicion > 0.0))
	model.dream(state == State.SLEEPWALKING, delta)
	model.phone(state == State.ON_PHONE, delta)
	if walked - _last_step > 0.45:
		_last_step = walked
		job.sounds.play_at("slipper_step", global_position, -4.0)


func _build() -> void:
	model = HomeownerModel.new(info["pajamas"], VIEW_ANGLE, info.get("who", "grandpa"))
	model.bat.become(Bat.of_info(info))
	add_child(model)
	_speech = _speech_label(2.05)


## What guests need to know to show him.
func get_sync() -> Array:
	return [global_position, rotation.y, state, suspicion, is_moving, _speech.text]


func apply_sync(data: Array) -> void:
	_target_position = data[0]
	_target_yaw = data[1]
	state = data[2]
	suspicion = data[3]
	is_moving = data[4]
	_speech.text = data[5]
	var is_up := state in [State.SEARCHING, State.LEAVING, State.SLEEPWALKING, State.CHASING, State.ANSWERING, State.ON_PHONE]
	if is_up and not visible:
		global_position = _target_position
		reset_physics_interpolation()
	visible = is_up
