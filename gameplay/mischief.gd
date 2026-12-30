class_name Mischief
extends Node
## Some stolen things have a mind of their own. They wake up when somebody picks them up, and then they misbehave,
## until they are home again. The host decides, everybody sees and hears it.

enum Mood { ASLEEP, AWAKE, HOME }

const FIRST_ROUND := 3
## kind -> what it does.
const TRICKS := {
	"radio": "sing", "fish": "sing",
	"phone": "ring", "clock": "ring", "cuckoo": "ring",
	"duck": "wander", "goose": "wander", "flamingo": "wander", "gnome": "wander", "teddy": "wander",
	"fishbowl": "slip", "gherkin": "slip", "toilet": "slip",
}
const GREETINGS := {
	"sing": "The %s is alive! It sings when you hurry. Sneak, and it hums quietly.",
	"ring": "The %s is alive! It hates to be left alone, except at home.",
	"wander": "The %s is alive! Do not leave it alone where nobody looks.",
	"slip": "The %s is alive, and slippery! Stand still when it wiggles.",
}
const SING_REST := 6.0
const SING_NOISE := 9.0
const LONELY_SECONDS := 9.0
const RING_REST := 1.8
const RING_NOISE := 6.0
const WANDER_REST := 5.0
const HOPS := 7
const HOP_SECONDS := 0.75
## Seconds of walking until it jumps out of the hands, and how long before that it wiggles.
const SLIPPERY_SECONDS := 6.5
const WIGGLE_SECONDS := 2.2
const SLIP_NOISE := 8.0
const CALM_PACE := 0.5
const SEES := 9.0
const HOME_SECONDS := 0.6

var job: Job
## Item number -> Chatter, for everything that is naughty tonight.
var naughty := {}

var _timers := {}
var _home_for := {}
var _hops := {}
var _goals := {}
var _last_at := {}
var _met := {}


func _ready() -> void:
	for index in pick(job.items.map(func(item): return item.kind), job.night_seed(), job.round_number()):
		var chatter := Chatter.new(job.items[index])
		job.items[index].add_child(chatter)
		naughty[index] = chatter
		_timers[index] = 0.0
	job.finished.connect(func(_results, _pay): set_physics_process(false))


## The same ones on every computer: one in the third job, two later.
static func pick(kinds: Array, night_seed: int, round_number: int) -> Array:
	if round_number < FIRST_ROUND:
		return []
	var able := range(kinds.size()).filter(func(i): return TRICKS.has(kinds[i]))
	var random := RandomNumberGenerator.new()
	random.seed = hash([night_seed, "mischief"])
	var found := []
	while found.size() < (1 if round_number == FIRST_ROUND else 2) and not able.is_empty():
		found.append(able.pop_at(random.randi() % able.size()))
	return found


func _physics_process(delta: float) -> void:
	if not Net.is_host() or job.phase != Job.Phase.WORK:
		return
	for index: int in naughty:
		var item := job.items[index]
		var holder: int = job.holders().get(index, 0)
		var chatter: Chatter = naughty[index]
		if chatter.mood == Mood.ASLEEP:
			if holder != 0:
				_feel.rpc(index, Mood.AWAKE)
			continue
		if holder == 0 and _is_home(index, delta):
			if chatter.mood != Mood.HOME:
				_feel.rpc(index, Mood.HOME)
			continue
		if chatter.mood == Mood.HOME:
			_feel.rpc(index, Mood.AWAKE)
			_timers[index] = 0.0
		if holder == Rival.ID or holder == Dog.ID:
			continue
		if holder != 0:
			_face(item, job.crew.find(holder))
		match TRICKS[item.kind]:
			"sing": _sing(index, holder, delta)
			"ring": _ring(index, holder, delta)
			"wander": _wander(index, holder, delta)
			"slip": _slip(index, holder, delta)


## It has to rest there for a moment.
func _is_home(index: int, delta: float) -> bool:
	var item := job.items[index]
	var is_there := job.off_by(item) <= Job.CLOSE_DISTANCE and item.linear_velocity.length() < 0.3
	_home_for[index] = _home_for.get(index, 0.0) + delta if is_there else 0.0
	return _home_for[index] > HOME_SECONDS


## In the hands it turns around, to see who has it.
func _face(item: Grabbable, carrier: Node3D) -> void:
	if carrier:
		item.angular_velocity.y = clampf(angle_difference(item.global_rotation.y, carrier.rotation.y) * 9.0, -9.0, 9.0)


func _sing(index: int, holder: int, delta: float) -> void:
	if holder == 0:
		return
	_timers[index] += delta
	if _timers[index] < SING_REST:
		return
	_timers[index] = 0.0
	var singer := job.crew.find(holder)
	var is_soft: bool = singer != null and singer.is_sneaking
	var at := job.items[index].global_position
	_say.rpc(index, "hm hm hm..." if is_soft else "LA LA LAAA!")
	job.play_for_all("item_song", at, -16.0 if is_soft else -2.0)
	if not is_soft:
		job.extras.add_noise(SING_NOISE, at)


func _ring(index: int, holder: int, delta: float) -> void:
	if holder != 0:
		_timers[index] = 0.0
		return
	_timers[index] += delta
	if _timers[index] < LONELY_SECONDS or not HousePlan.is_indoors(job.house_id, job.items[index].global_position):
		return
	_timers[index] -= RING_REST
	var at := job.items[index].global_position
	_say.rpc(index, ["Hello?!", "RIIING!", "Pick me up!", "Anybody?!"].pick_random())
	job.play_for_all("cuckoo" if job.items[index].kind == "cuckoo" else "phone", at, -5.0)
	job.extras.add_noise(RING_NOISE, at)


## Hops around the house, but only while nobody looks.
func _wander(index: int, holder: int, delta: float) -> void:
	var item := job.items[index]
	if holder != 0 or not HousePlan.is_indoors(job.house_id, item.global_position) or is_watched(item):
		_timers[index] = 0.0 if holder != 0 else minf(_timers[index], WANDER_REST - 1.0)
		_hops.erase(index)
		return
	_timers[index] += delta
	if _timers[index] < WANDER_REST:
		return
	if not _hops.has(index):
		_hops[index] = 0
		_goals[index] = job.extras.dog.random_floor_point()
		job.play_for_all("giggle", item.global_position, -6.0)
	if _hops[index] >= HOPS:
		_hops.erase(index)
		_timers[index] = -WANDER_REST
		return
	_hops[index] += 1
	_timers[index] = WANDER_REST - HOP_SECONDS
	var path := NavigationServer3D.map_get_path(item.get_world_3d().navigation_map, item.global_position, _goals[index], true)
	var way := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
	for point in path:
		if Vector2(point.x - item.global_position.x, point.z - item.global_position.z).length() > 0.3:
			way = point - item.global_position
			break
	way.y = 0.0
	hop(index, way.normalized() * 1.25 + Vector3.UP * 2.1)
	job.play_for_all("boing", item.global_position, -20.0)


## Does anybody in the crew see it?
func is_watched(item: Grabbable) -> bool:
	for somebody in job.crew.everyone():
		if somebody.is_hidden:
			continue
		var eyes: Vector3 = somebody.eye_position()
		var way := item.global_position + Vector3.UP * 0.2 - eyes
		if way.length() < 0.9:
			return true
		if way.length() > SEES or (-somebody.global_basis.z).dot((way * Vector3(1, 0, 1)).normalized()) < 0.55:
			continue
		var ray := PhysicsRayQueryParameters3D.create(eyes, eyes + way)
		ray.collision_mask = 1
		var hit := item.get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.is_empty() or not hit["collider"] is StaticBody3D:
			return true
	return false


func _slip(index: int, holder: int, delta: float) -> void:
	var item := job.items[index]
	var at := item.global_position
	var moved: Vector3 = at - _last_at.get(index, at)
	_last_at[index] = at
	if holder == 0:
		_timers[index] = 0.0
		return
	var pace := Vector2(moved.x, moved.z).length() / delta
	var before: float = _timers[index]
	var carrier := job.crew.find(holder)
	if pace < CALM_PACE:
		_timers[index] = maxf(0.0, before - delta * 5.0)
		return
	_timers[index] += delta * (0.4 if carrier and carrier.is_sneaking else 1.0)
	var wiggles := SLIPPERY_SECONDS - WIGGLE_SECONDS
	if before < wiggles and _timers[index] >= wiggles:
		_say.rpc(index, "*wiggle wiggle*")
		job.play_for_all("squeak", at, -10.0)
	elif _timers[index] >= SLIPPERY_SECONDS:
		_timers[index] = 0.0
		_say.rpc(index, "WHEEE!")
		job.play_for_all("giggle", at)
		var way: Vector3 = -carrier.global_basis.z if carrier else Vector3.FORWARD
		job.extras.add_noise(SLIP_NOISE, at)
		job.slip_from_hands(index, way.rotated(Vector3.UP, randf_range(-0.7, 0.7)) * 1.6 + Vector3.UP * 2.6)


## One jump. It lands softly, or grandpa would be up all night.
func hop(index: int, speed: Vector3) -> void:
	await get_tree().physics_frame
	var item := job.items[index]
	if job.phase != Job.Phase.WORK or job.holders().has(index):
		return
	item.hush(1.2)
	item.global_basis = Basis(Vector3.UP, atan2(speed.x, speed.z))
	item.angular_velocity = Vector3.ZERO
	item.sleeping = false
	item.linear_velocity = speed


@rpc("authority", "call_local", "reliable")
func _feel(index: int, mood: Mood) -> void:
	var chatter: Chatter = naughty[index]
	var was := chatter.mood
	chatter.mood = mood
	var item := job.items[index]
	var trick: String = TRICKS[item.kind]
	if was == Mood.ASLEEP:
		job.sounds.play_at("boing", item.global_position, -6.0)
		chatter.say("!")
	if mood == Mood.AWAKE and not _met.has(trick):
		_met[trick] = true
		job.extras.hud.say(GREETINGS[trick] % item.item_name)
	elif mood == Mood.HOME:
		chatter.say("Home!")
		job.sounds.play_at("giggle", item.global_position, -9.0)


@rpc("authority", "call_local", "reliable")
func _say(index: int, line: String) -> void:
	naughty[index].say(line)


## How many of them came home tonight.
func count_home() -> int:
	return naughty.keys().filter(func(index): return naughty[index].mood == Mood.HOME).size()


## What a thing says, and the wobble that goes with it.
class Chatter extends Node3D:
	const SAY_SECONDS := 1.9
	const WOBBLE_SECONDS := 0.7

	var mood := Mood.ASLEEP
	var _item: Grabbable
	var _model: Node3D
	var _words := Label3D.new()
	var _left := 0.0

	func _init(item: Grabbable) -> void:
		_item = item
		_model = item.get_node("Model")
		name = "Chatter"

	func _ready() -> void:
		_words.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_words.font = UiLook.heading()
		_words.font_size = 44
		_words.outline_size = 16
		_words.outline_modulate = UiLook.INK
		_words.modulate = Color("fff3d0")
		_words.pixel_size = 0.0022
		_words.top_level = true
		_words.hide()
		add_child(_words)

	func say(line: String) -> void:
		_words.text = line
		_left = SAY_SECONDS
		_words.scale = Vector3.ONE * 0.3
		create_tween().tween_property(_words, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _process(delta: float) -> void:
		if _left <= 0.0:
			return
		_left -= delta
		var since := SAY_SECONDS - _left
		var squash := sin(since * 26.0) * 0.13 * maxf(0.0, 1.0 - since / WOBBLE_SECONDS)
		_model.scale = Vector3(1.0 - squash * 0.5, 1.0 + squash, 1.0 - squash * 0.5)
		_words.visible = _left > 0.0
		_words.global_position = _item.global_position + Vector3.UP * (float(ItemKinds.ALL[_item.kind]["size"].y) + 0.16)
