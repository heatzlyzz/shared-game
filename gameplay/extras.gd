class_name Extras
extends Node3D
## Everything that can catch the player: noise meter, homeowner and dog.

const MAX_NOISE := 100.0
const NOISE_PER_LOUDNESS := 6.0
## Falling down the stairs, and every bump on the way.
const TUMBLE_NOISE := 10.0
const BUMP_NOISE := 5.0
const OUCHES := ["Ow. Ow. Ow. Ow.", "Who put stairs on these stairs?", "Rushing on the stairs? Sneaking is safer!", "Nailed it. With every step."]
const WALK_STEP_NOISE := 2.4
const SNEAK_STEP_NOISE := 0.3
const BARK_NOISE := 30.0
const QUIET_PER_SECOND := 4.0
const WARNING_LEVEL := 60.0
const TREAT_DISTANCE := 1.8
const START_TREATS := 2
const SYNCS_PER_SECOND := 15.0
## Louder than this, and a grandpa who is up goes to look.
const INVESTIGATE_NOISE := 9.0
## Everybody sleeps a bit deeper during the very first job.
const FIRST_JOB_NOISE := 0.6
const WHISTLE_NOISE := 26.0
const WHISTLE_REST := 4.0
## Closer to him than the first, a voice counts fully. From the second on, only a quarter of it does.
const VOICE_NEAR := Vector2(3.0, 12.0)
## How loud it still seems after the Sandman helped.
const SLEPT_ON_NOISE := 45.0
## What is left of a noise on the other side of a floor.
const THROUGH_FLOOR := 0.65
## Seconds between two things mumbled in a dream.
const DREAM_REST := Vector2(16.0, 30.0)
## How much noise is forgotten after the lullaby.
const AFTER_LULLABY := 25.0

var noise := 0.0
var treats := START_TREATS
var is_active := false
var homeowner := Homeowner.new()
var dog := Dog.new()
var hud: ExtrasHud

var _last_noise_at := Vector3.ZERO
var _snore_timer := 1.0
var _dream_timer := 11.0
var _warned := false
var _sync_timer := 0.0
## Silent dances are not completely silent.
var _dance_timer := 0.0
var _is_tense := false
var _whistle_rest := 0.0
## The Sandman helps once a night.
var _slept_on := false
var _zs: SleepZs
var _sleeper: Sleeper
var _heart: Heartbeat
var _played_lullaby := false

@onready var job: Job = get_parent()


func _ready() -> void:
	var info: Dictionary = Houses.ALL[job.house_id]
	homeowner.info = info
	dog.fur = info["fur"]
	hud = ExtrasHud.new(info["grandpa"], info["dog"], WARNING_LEVEL, info["fur"])
	hud.hide()
	add_child(hud)
	job.started.connect(_on_started)
	Voice.was_loud.connect(_on_voice)
	job.finished.connect(func(_results, _pay): _stop())


## Somebody in the crew talks out loud. Only the host gets this.
func _on_voice(amount: float, at: Vector3) -> void:
	var away := at.distance_to(homeowner.global_position if homeowner.visible else homeowner.bedroom)
	add_noise(amount * remap(clampf(away, VOICE_NEAR.x, VOICE_NEAR.y), VOICE_NEAR.x, VOICE_NEAR.y, 1.0, 0.25), at)


## Nobody hears what happens out in the yard, except for what is done to the house itself.
func add_noise(amount: float, at: Vector3, is_house := false) -> void:
	if Modes.now() == "relaxed" or DevMode.is_unseen:
		return
	if not is_active or not Net.is_host() or not (is_house or HousePlan.is_indoors(job.house_id, at)):
		return
	amount = job.night.muffle(amount) * (FIRST_JOB_NOISE if job.is_first() else 1.0)
	if not _is_same_floor(at):
		amount *= THROUGH_FLOOR
	if job.tools.quirk:
		amount = job.tools.quirk.change_noise(amount)
	if amount > 1.5:
		_show_noise.rpc(at, amount)
	_last_noise_at = at
	if homeowner.state == Homeowner.State.SEARCHING and amount >= INVESTIGATE_NOISE:
		homeowner.investigate(at)
	elif homeowner.state == Homeowner.State.ON_PHONE and amount >= PrankCall.LOUD:
		homeowner.hang_up(at)
	noise = minf(MAX_NOISE, noise + amount)
	if noise >= MAX_NOISE and homeowner.state == Homeowner.State.ASLEEP and not _played_lullaby and Gear.crew_knows("music_box"):
		_played_lullaby = true
		_warned = false
		noise = AFTER_LULLABY
		job.play_for_all("music_box", homeowner.bedroom + Vector3.UP, 2.0)
		_say.rpc("The music box plays a lullaby... he is fast asleep again.")
	if noise >= WARNING_LEVEL and not _warned:
		_warned = true
		_say.rpc("The snoring stopped... stay quiet!")
	if noise >= MAX_NOISE and not _slept_on and homeowner.state == Homeowner.State.ASLEEP and Skills.crew_knows("sandman"):
		_slept_on = true
		noise = SLEPT_ON_NOISE
		job.play_for_all(homeowner.voice("sleepy"), homeowner.bedroom, 2.0)
		_say.rpc("%s: Mmmh... five more minutes...   That was close!" % homeowner.info["grandpa"])
	elif noise >= MAX_NOISE:
		homeowner.wake(_last_noise_at)


func _on_started(items: Array) -> void:
	if Net.is_host():
		_bake_floor()
		treats += (Gear.MORE_TREATS if Gear.crew_knows("treats") else 0) + (Burglars.NANA_TREATS if Burglars.crew_has("granny") else 0)
	if Gear.has("stethoscope"):
		_heart = Heartbeat.new()
		add_child(_heart)
	for actor: Walker in [homeowner, dog]:
		actor.job = job
		actor.is_puppet = not Net.is_host()
		add_child(actor)
	_sleeper = Sleeper.new(job.house.get_node("Rooms/Bedroom/Furniture").get_children().filter(func(thing): return thing.name in ["Bed", "Hammock"])[0], homeowner.info)
	add_child(_sleeper)
	homeowner.bedroom = _sleeper.head() * Vector3(1, 0, 1) + Vector3(0, _sleeper.bed.global_position.y, 0)
	homeowner.global_position = homeowner.bedroom
	dog.global_position = _marker("DogBed", Vector3(1, 0, -1))
	homeowner.spoke.connect(func(line): _say.rpc(line))
	homeowner.caught_somebody.connect(_on_caught)
	homeowner.went_to_bed.connect(func():
		noise = 0.0
		_warned = false
		_say.rpc("Back to snoring. Phew!"))
	dog.barked.connect(func(at): add_noise(BARK_NOISE, at))
	job.player.stepped.connect(func(sneaking):
		if sneaking and is_active:
			job.sounds.tiptoe()
		_step.rpc_id(1, sneaking))
	job.player.tumbled.connect(func(is_first): _tumble.rpc_id(1, is_first))
	for item in items:
		item.noise_made.connect(func(loudness, at): add_noise(loudness * NOISE_PER_LOUDNESS * (0.5 if Skills.knows(job.last_holder(item), "gentle") else 1.0) * (Burglars.SOFT_HANDS if Burglars.of(job.last_holder(item)) == "muscle" else 1.0), at))
	# Navigation needs a couple of physics steps before paths can be found.
	_zs = Effects.zs(job, _sleeper.head(), 1.3)
	for i in 3:
		await get_tree().physics_frame
	if Net.is_host():
		for i in 120:
			var side := _sleeper.bedside()
			if side.is_finite():
				homeowner.bedroom = side
				break
			await get_tree().physics_frame
	if job.phase == Job.Phase.WORK:
		is_active = true
		if Net.is_host():
			dog.plan_mischief()
		job.player.snatch = dog.loot_near.bind(job.player)
		hud.show()


func _process(delta: float) -> void:
	_whistle_rest -= delta
	if not is_active:
		return
	if Net.is_host():
		_run_house(delta)
	_sleeper.follow(homeowner.state, noise / MAX_NOISE, delta)
	_zs.is_asleep = homeowner.state == Homeowner.State.ASLEEP and noise < WARNING_LEVEL
	job.player.grade.danger = 1.0 if homeowner.state in [Homeowner.State.WAKING, Homeowner.State.SEARCHING, Homeowner.State.CHASING] else 0.0
	hud.update(noise, WARNING_LEVEL, homeowner, dog, treats)
	_change_music(homeowner.is_awake())
	if _heart:
		_heart.listen(job.player.global_position, homeowner.global_position if homeowner.visible else homeowner.bedroom, homeowner.is_awake(), delta)


func _run_house(delta: float) -> void:
	if not homeowner.is_awake():
		noise = maxf(0.0, noise - QUIET_PER_SECOND * (1.5 if Skills.crew_knows("lullaby") else 1.0) * delta)
		if noise < WARNING_LEVEL * 0.7:
			_warned = false
		_snore(delta)
		_dream(delta)
	_dance_timer -= delta
	if _dance_timer <= 0.0:
		_dance_timer = Emotes.ALL["dance"]["every"]
		for somebody in job.crew.everyone():
			if somebody.emote == "dance":
				add_noise(Emotes.DANCE_NOISE, somebody.global_position)
	_sync_timer -= delta
	if Net.is_online and _sync_timer <= 0.0:
		_sync_timer = 1.0 / SYNCS_PER_SECOND
		_receive_house.rpc(noise, treats, homeowner.get_sync(), dog.get_sync())


func _unhandled_input(event: InputEvent) -> void:
	if is_active and job.player.can_act and event.is_action_pressed("treat"):
		_ask_treat.rpc_id(1)
	elif is_active and job.player.can_act and event.is_action_pressed("whistle") and _whistle_rest <= 0.0:
		_whistle_rest = WHISTLE_REST * (0.5 if Skills.has("songbird") else 1.0)
		_ask_whistle.rpc_id(1)


## Is that on the floor where the homeowner is, asleep or not?
func _is_same_floor(at: Vector3) -> bool:
	return HousePlan.story_at(at.y) == HousePlan.story_at(homeowner.global_position.y)


## Grandpa gets up all by himself. That is nobody's fault, so the star for not waking him stays.
func get_snack() -> void:
	get_up("Kitchen", "%s wants a midnight snack. Hide!")


## He goes to look at one room. The line has a %s for his name.
func get_up(room: String, line: String) -> void:
	if not is_active or homeowner.state != Homeowner.State.ASLEEP:
		return
	var woke_before := homeowner.was_woken
	var rooms := job.house.get_node("Rooms")
	var target := (rooms.get_node(room) if rooms.has_node(room) else rooms.get_child(0)) as Node3D
	homeowner.wake(target.global_position)
	homeowner.was_woken = woke_before
	_say.rpc(line % homeowner.info["grandpa"])


## A hammock swings when the house does.
func sway(angle: float) -> void:
	if _sleeper:
		_sleeper.sway(angle)


## Is grandpa staring at this burglar?
func is_watching(somebody: Node3D) -> bool:
	return homeowner.watched == somebody and (homeowner.suspicion > 0.0 or homeowner.state == Homeowner.State.CHASING and homeowner.global_position.distance_to(somebody.global_position) < 2.5)


## A message for one player only.
func tell(id: int, line: String) -> void:
	_say.rpc_id(id, line)


## A message for everybody. Only the host sends these.
func say_to_all(line: String) -> void:
	_say.rpc(line)


## When the lights go on or off while he is up, he comes to look.
func lights_changed(at: Vector3) -> void:
	if homeowner.state == Homeowner.State.SEARCHING and homeowner.global_position.distance_to(at) < 7.0 and _is_same_floor(at):
		homeowner.investigate(at)


func _snore(delta: float) -> void:
	_snore_timer -= delta
	if _snore_timer <= 0.0 and noise < WARNING_LEVEL:
		_snore_timer = 4.5
		job.play_for_all("snore", homeowner.global_position if homeowner.visible else homeowner.bedroom, -4.0)


func _dream(delta: float) -> void:
	_dream_timer -= delta
	if _dream_timer > 0.0 or noise > WARNING_LEVEL * 0.6 or hud.message() != "":
		return
	_dream_timer = randf_range(DREAM_REST.x, DREAM_REST.y)
	if homeowner.state == Homeowner.State.ASLEEP:
		job.play_for_all(homeowner.voice("dreaming"), homeowner.bedroom, -6.0)
		_say.rpc("%s, asleep: \"%s\"" % [homeowner.info["grandpa"], Dreams.LINES.pick_random()])


func _on_caught() -> void:
	if not is_active:
		return
	is_active = false
	homeowner.fall_silent()
	job.play_for_all("caught", job.player.eye_position())
	job.finish(true)


func _stop() -> void:
	is_active = false
	if _heart:
		_heart.hide()
	if job.player.goggles:
		job.player.goggles.is_on = false
	job.player.grade.danger = 0.0
	_change_music(false)
	hud.hide()
	homeowner.fall_silent()
	dog.fall_silent()


@rpc("authority", "call_local", "reliable")
func _say(line: String) -> void:
	hud.say(line)


@rpc("any_peer", "call_local", "unreliable")
func _step(sneaking: bool) -> void:
	var somebody := job.crew.find(Net.sender())
	if somebody:
		add_noise((SNEAK_STEP_NOISE if sneaking else WALK_STEP_NOISE) * (0.6 if Skills.knows(Net.sender(), "soles") else 1.0) * (Burglars.HEAVY_FEET if Burglars.of(Net.sender()) == "muscle" else 1.0) * (Burglars.SHUSH if Burglars.crew_has("dot") else 1.0) * job.tools.cover(somebody.global_position), somebody.global_position)


## Somebody rolls down the stairs.
@rpc("any_peer", "call_local", "reliable")
func _tumble(is_first: bool) -> void:
	var somebody := job.crew.find(Net.sender())
	if Net.is_host() and somebody and is_active:
		add_noise(TUMBLE_NOISE if is_first else BUMP_NOISE, somebody.global_position)
		if is_first:
			_say.rpc(OUCHES.pick_random())


@rpc("authority", "call_local", "unreliable")
func _show_noise(at: Vector3, amount: float) -> void:
	Effects.noise_ring(job, at, amount)


## Whistling lures grandpa and the dog to where you are. Then better be gone.
@rpc("any_peer", "call_local", "reliable")
func _ask_whistle() -> void:
	var somebody := job.crew.find(Net.sender())
	if not Net.is_host() or not is_active or somebody == null:
		return
	job.play_for_all("whistle", somebody.global_position + Vector3.UP * 1.4)
	add_noise(WHISTLE_NOISE * (0.5 if Skills.knows(Net.sender(), "songbird") else 1.0), somebody.global_position, true)
	dog.come(somebody.global_position)
	job.rival.hear_whistle(somebody.global_position)
	job.dares.was_whistled(somebody.global_position)


@rpc("any_peer", "call_local", "reliable")
func _ask_treat() -> void:
	var id := Net.sender()
	var somebody := job.crew.find(id)
	if not Net.is_host() or not is_active or treats <= 0 or somebody == null:
		return
	if dog.global_position.distance_to(somebody.global_position) < TREAT_DISTANCE:
		treats -= 1
		dog.give_treat(somebody)
		_won_treat.rpc_id(id)
		_say.rpc("%s loves %s now." % [Houses.ALL[job.house_id]["dog"], Net.players[id]["name"]])
	else:
		_say.rpc_id(id, "Get closer to the dog to give a treat.")


## They pulled something out of the dog's mouth.
@rpc("authority", "call_local", "reliable")
func won_back() -> void:
	Settings.win_trophy("fetch")


@rpc("authority", "call_local", "reliable")
func _won_treat() -> void:
	Settings.win_trophy("treat")


@rpc("authority", "call_remote", "unreliable_ordered")
func _receive_house(host_noise: float, host_treats: int, homeowner_data: Array, dog_data: Array) -> void:
	if is_active:
		noise = host_noise
		treats = host_treats
		homeowner.apply_sync(homeowner_data)
		dog.apply_sync(dog_data)


## Sneaky music while grandpa sleeps, nervous music while he is up.
func _change_music(is_tense: bool) -> void:
	if is_tense == _is_tense:
		return
	_is_tense = is_tense
	if is_tense:
		job.sounds.stop_loop(job.quiet_music())
		job.sounds.start_loop("tension_music", -13.0)
	else:
		job.sounds.stop_loop("tension_music")
		if job.phase == Job.Phase.WORK:
			job.sounds.start_loop(job.quiet_music(), -18.0)


func _marker(marker_name: String, fallback: Vector3) -> Vector3:
	var marker := job.house.get_node_or_null(marker_name) as Node3D
	return marker.global_position if marker else fallback


## Works out where characters can walk, from the furniture in this house.
func _bake_floor() -> void:
	var mesh := NavigationMesh.new()
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.cell_size = 0.1
	mesh.cell_height = 0.1
	mesh.agent_radius = 0.3
	mesh.agent_height = 1.6
	mesh.agent_max_climb = 0.2
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, source, job.house)
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	var map := get_world_3d().navigation_map
	NavigationServer3D.map_set_cell_size(map, 0.1)
	NavigationServer3D.map_set_cell_height(map, 0.1)
	var region := NavigationRegion3D.new()
	region.navigation_mesh = mesh
	add_child(region)
