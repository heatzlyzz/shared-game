class_name Job
extends Node3D
## One round: study the photo, carry everything from the truck back inside, drive off and get paid.
## The host decides what happens. With friends online, their copies follow the host's.

signal started(items: Array)
signal finished(results: Array, pay: int)

enum Phase { PHOTO, WORK, RESULTS }

const PERFECT_DISTANCE := 0.25
const STEADY_DISTANCE := 0.35
## This close, a thing is as good as home.
const HOME_DISTANCE := 0.6
## A little off only costs money: up to here, on the same floor. Anything further away is in the wrong place.
const CLOSE_DISTANCE := 1.5
## How far off something counts that is in the garden, the truck or on another floor.
const LOST := 99.0
## From this close, the skill "magnet" does the rest.
const MAGNET_DISTANCE := 0.6
const PERFECT_PAY := 20
## What is left of it at CLOSE_DISTANCE. In between, every centimeter costs a little.
const LEAST_PAY := 4
const EXIT_DISTANCE := 1.7
const COMPUTER_DISTANCE := 1.1
## With friends, everybody gets at least this long to study each photo.
const STUDY_SECONDS := 9.0
const MAX_ITEMS := 8
## The things of one night are spread over this many rooms at most.
const MAX_ROOMS := 6
const EXTRA_ROOM_SECONDS := 9.0
## Carrying things in from the truck takes a while.
const WALK_SECONDS := 25.0
## And up and down the stairs.
const STAIRS_SECONDS := 15.0
## The very first night is longer.
const FIRST_JOB_SECONDS := 30.0
const REACH := 4.5
const SYNCS_PER_SECOND := 20.0
const PHOTO_SIZE := Vector2i(2304, 1296)
const WIDEST_PHOTO := 68.0
## Something huge pays more, and nobody has to hit the spot to the centimeter.
const BIG_PAY := 3
const BIG_SLACK := 0.6
const ITEM := preload("res://shared/grabbable.tscn")

var phase := Phase.PHOTO
var time_left := 0.0
var peeks_left := 0
## Seconds left of the look at the photos, for all rooms together.
var peek_time := 0.0
var items: Array[Grabbable] = []
## Rooms used this round, and the photo of each.
var rooms: Array[Node3D] = []
var photos: Array[Texture2D] = []
var photo_index := 0
var sounds := SoundBox.new()
var house_id := "cottage"
var house: Node3D
var yard := Yard.new()
var crew := Crew.new()
var pc := TruckPc.new()
var pause: PauseMenu
var tools := HouseTools.new()
var night := Night.new()
## What happened tonight, for the owner and the awards.
var story := NightLog.new()
## Only in a Long Night or the job of the day: they keep their own books.
var shift: NightShift
## Remembers where everybody was, for the replay after the job.
var tape: NightTape
## Pianos and couches.
var heavy := HeavyLifting.new()
## Things that misbehave, the thief who comes back, and tonight's dare.
var mischief := Mischief.new()
var rival := Rival.new()
var prank := PrankCall.new()
var dares := Dares.new()
## The question that gets a burglar out of trouble.
var excuse := Excuse.new()
## Things that fly from friend to friend.
var catches := Catches.new()
## Grandpa and his baseball bat.
var fight := BatFight.new()
## Sore feet, and what the doctor takes for them.
var falls := Falls.new()
## Somebody in a bedsheet, and other things that go bump.
var haunting := Haunting.new()
var scares := Scares.new()
## Seconds from the start of the work until sunrise.
var night_length := 1.0
## Added to how far off still counts as perfect.
var slack := 0.0

var _round := 1
var _guide := JobGuide.new()
var _round_seconds := 0.0
var _random := RandomNumberGenerator.new()
var _last_tick := 0
## In Rush Hour: things that gave their extra seconds already.
var _paid_time := {}
var _rush_timer := 0.0
var _was_blind := false
## While looking at the photos again, or null.
var _peek: LookTime
## Who is done with studying the photos.
var _done: Array = []
## Everybody has loaded the job. Only the host can tell, and tells the others.
var _is_everyone_here := false
var _photos_ready := false
var _sync_timer := 0.0
## Item number -> peer id of whoever carries it.
var _holders := {}
## Item number -> peer id of whoever had it last. Bumps are their fault.
var _last_holders := {}
## Item number -> where the host last had it. Only used by guests.
var _targets := {}

@onready var player: Player = $Player
@onready var hud: JobHud = $JobHud
@onready var extras: Extras = $Extras


func _init() -> void:
	# The house comes first, so everything else can find it when it starts.
	house_id = Net.job_args.get("house", "cottage")
	house = Houses.build(house_id)
	add_child(house)
	yard.house_id = house_id
	yard.house = house
	add_child(yard)


func _ready() -> void:
	add_to_group("job")
	add_child(sounds)
	_round = Net.job_args.get("round", Career.round_number)
	_round_seconds = Net.job_args.get("round_seconds", Career.round_seconds())
	_random.seed = Net.job_args.get("seed", randi())
	# Friends reach these by name, so the names must be the same on every computer.
	night.name = "Night"
	tools.name = "Tools"
	night.job = self
	night.id = Net.job_args.get("twist", Night.pick(_random.seed, _round))
	night.also = Net.job_args.get("also", [])
	add_child(night)
	var vote := ChatVote.new()
	vote.name = "ChatVote"
	vote.job = self
	add_child(vote)
	shift = NightShift.make(self)
	if shift:
		add_child(shift)
	_show_night_sky()
	var place := Net.players.keys().find(Net.my_id())
	player.global_position = yard.spawn_point(maxi(place, 0))
	player.can_act = false
	crew.player = player
	crew.sounds = sounds
	add_child(crew)
	hud.continue_pressed.connect(func(): Net.go_to_street())
	hud.menu_pressed.connect(func(): Net.quit_to_menu())
	hud.bought.connect(func(): sounds.play("upgrade"))
	hud.leveled.connect(func(): sounds.play("level_up", -3.0))
	pause = PauseMenu.new(player, true, shift)
	add_child(pause)
	pause.resumed.connect(_on_resumed)
	Pointer.play_with(Input.MOUSE_MODE_CAPTURED)
	_connect_player()
	_place_items_at_home()
	for room in rooms:
		photos.append(await _take_photo(room))
	await get_tree().physics_frame
	_move_items_to_truck()
	add_child(pc)
	pc.setup(self)
	time_left = maxf(STUDY_SECONDS, Net.job_args.get("photo_seconds", Career.photo_seconds())) * rooms.size() + NightPlan.MORE_SECONDS
	_photos_ready = true
	sounds.play("camera_shutter")
	sounds.start_loop("night_ambience", -16.0)
	Pointer.play_with(Input.MOUSE_MODE_VISIBLE)
	var names: Array[String] = []
	names.assign(rooms.map(where_is))
	_was_blind = is_blind()
	hud.set_photos(names, await _covers() if _was_blind else photos)
	Net.roster_changed.connect(_open_eyes)
	hud.photo_picked.connect(pick_photo)
	hud.photo_button_pressed.connect(func():
		if phase == Phase.PHOTO:
			_press_ready()
		else:
			close_peek())
	hud.show_photo(0, true)
	_show_job_card()
	hud.plan.closed.connect(_on_plan_closed)
	hud.plan.open(self)
	sounds.play("rustle")
	Net.say_ready()


func _process(delta: float) -> void:
	if not _photos_ready or phase == Phase.RESULTS:
		return
	if phase == Phase.PHOTO:
		_photo_phase(delta)
		return
	if not (DevMode.is_clock_stopped and Net.is_host()):
		time_left -= delta
	_tick_last_seconds()
	if _peek:
		_run_peek(delta)
	var help := "" if _guide.is_coaching() else "Take the things from the truck and put them back"
	if is_near_exit():
		help = "[E] drive off and get paid"
	elif is_near_computer():
		help = "[E] use the computer"
	hud.set_work(time_left, shift.money() if shift else Career.money, peeks_left, _held_text(), help)
	var in_hands := player.hauling if player.hauling else player.held_item
	if in_hands and not is_blind() and (Skills.has("gut") or is_first()) and HousePlan.is_indoors(house_id, player.global_position):
		hud.heat.feel(off_by(in_hands))
	else:
		hud.heat.stop()
	if time_left <= 0.0 and Net.is_host():
		finish()


func _physics_process(delta: float) -> void:
	if phase != Phase.WORK:
		return
	if Net.is_host():
		_carry_for_friends()
		if Modes.now() == "rush":
			_give_time(delta)
		_sync_timer -= delta
		if Net.is_online and _sync_timer <= 0.0:
			_sync_timer = 1.0 / SYNCS_PER_SECOND
			_send_items()
	else:
		_follow_host(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _peek:
			close_peek()
		elif hud.plan.is_open and phase == Phase.WORK:
			hud.plan.close()
		elif phase == Phase.RESULTS:
			if not shift: # those pages have a button for it
				Net.quit_to_menu()
		else:
			pause.toggle()
	elif pause.is_open:
		return
	elif hud.plan.is_open:
		if event.is_action_pressed("house_plan") or event.is_action_pressed("ui_accept"):
			hud.plan.close()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("house_plan") and _photos_ready and not _peek and not pc.is_open and (phase == Phase.PHOTO or phase == Phase.WORK and player.can_act):
		_open_plan()
	elif _peek or phase == Phase.PHOTO and _photos_ready:
		if event.is_action_pressed("ui_accept") and phase == Phase.PHOTO:
			_press_ready()
		elif event.is_action_pressed("peek") and _peek:
			close_peek()
		elif wants_next(event) != 0:
			_flip_photo(wants_next(event))
	elif phase == Phase.WORK and not pc.is_open:
		if event.is_action_pressed("peek") and peeks_left > 0 and player.can_act:
			_open_peek()
		elif event.is_action_pressed("finish") and is_near_exit():
			_ask_finish.rpc_id(1)
		elif event.is_action_pressed("finish") and is_near_computer():
			pc.open()
			get_viewport().set_input_as_handled()


## Ends the round and pays out. Call with caught = true to halve the pay. Only the host does this.
func finish(caught := false) -> void:
	if phase != Phase.WORK or not Net.is_host():
		return
	var distances := PackedFloat32Array()
	heavy.drop_all()
	rival.let_go()
	extras.dog.drop()
	for item in items:
		distances.append(counted_off(item))
	if Net.is_online:
		_send_items()
	story.publish()
	dares.close(caught, distances)
	if shift:
		shift.remember(caught)
	tape.publish(caught)
	_end.rpc(distances, caught, not extras.homeowner.was_woken)


## How far this is from where it belongs, in meters that count.
func off_by(item: Grabbable) -> float:
	var way := item.global_position - item.home
	if not item.is_big:
		return way.length()
	if absf(way.y) < 0.4: # still in the hands
		way.y = 0.0
	return way.length() * BIG_SLACK


## The same, for the pay: whatever never came back to its floor of the house is lost, however close it lies.
func counted_off(item: Grabbable) -> float:
	var off := off_by(item)
	var is_astray := HousePlan.story_at(item.global_position.y) != HousePlan.story_at(item.home.y) or not HousePlan.is_indoors(house_id, item.global_position)
	return LOST if off > HOME_DISTANCE and is_astray else off


## Close enough to be paid for. Nobody takes that away again.
func is_back(item: Grabbable) -> bool:
	return counted_off(item) <= CLOSE_DISTANCE


## In Eyewitness only one of the crew sees the photos.
func is_blind() -> bool:
	return Modes.witness() != 0 and Modes.witness() != Net.my_id()


## Where a thing waits in the beginning, and where it goes when it got lost.
func truck_spot(index: int) -> Transform3D:
	if not items[index].is_big:
		return yard.item_spot(index)
	return yard.big_spot(items.slice(0, index).filter(func(item): return item.is_big).size())


## How far off still counts as perfect tonight. One pair of steady hands helps the whole crew.
func perfect_distance() -> float:
	return (STEADY_DISTANCE if Skills.crew_knows("steady") else PERFECT_DISTANCE) + slack


## The very first job is kinder: more time, softer steps, a warm feeling near the right spot, and one free excuse.
func is_first() -> bool:
	return _round == 1 and not shift


## Item number -> peer id of whoever carries it now. Only the host knows.
func holders() -> Dictionary:
	return _holders


func round_number() -> int:
	return _round


## Host only. A thing jumps out of the hands of whoever carries it.
func slip_from_hands(index: int, velocity: Vector3) -> void:
	var id: int = _holders.get(index, 0)
	if id == 0:
		return
	_holders.erase(index)
	if id == Net.my_id():
		player.release()
	else:
		_too_late.rpc_id(id, index)
	items[index].gravity_scale = 1.0
	await get_tree().physics_frame
	items[index].hush(1.5)
	items[index].linear_velocity = velocity


## Host only. Something in the air is now in the hands of this burglar.
func hand_over(index: int, id: int) -> void:
	_holders[index] = id
	_last_holders[index] = id
	items[index].gravity_scale = 0.0
	items[index].sleeping = false


## It hit this player at a bad moment: tells the host to let it fall.
func drop_caught(index: int) -> void:
	_ask_let_go.rpc_id(1, index, false, Vector3.ZERO, 0.0)
	items[index].gravity_scale = 1.0


func last_holder(item: Grabbable) -> int:
	return _last_holders.get(items.find(item), 0)


func is_near_exit() -> bool:
	return player.global_position.distance_to(yard.exit_point()) < EXIT_DISTANCE


func is_near_computer(distance := COMPUTER_DISTANCE) -> bool:
	return player.global_position.distance_to(yard.computer_point()) < distance


## Plays a sound at a place in the house for everybody.
func play_for_all(sound: String, at: Vector3, volume_db := 0.0) -> void:
	if Net.is_host():
		_play_at.rpc(SoundBox.variant(sound), at, volume_db)


static func room_name(room: Node3D) -> String:
	return room.name.capitalize().to_lower()


## The name, and "upstairs" when it is.
func where_is(room: Node3D) -> String:
	return room_name(room) + (" upstairs" if HousePlan.story_at(room.global_position.y) == 1 else "")


## The same number for everybody in this job.
func night_seed() -> int:
	return _random.seed


## The curtain stays closed until the photos are taken.
func is_loaded() -> bool:
	return _photos_ready


## Can this player walk and grab now, as far as the menus are concerned?
func may_act() -> bool:
	return phase == Phase.WORK and not pause.is_open and not excuse.is_mine


## Gives control back after the photo or the pause menu.
func _on_resumed() -> void:
	player.can_act = may_act()
	if phase == Phase.WORK:
		Pointer.play_with(Input.MOUSE_MODE_CAPTURED)


@rpc("authority", "call_local", "reliable")
func _start_work() -> void:
	if phase != Phase.PHOTO:
		return
	hud.plan.close()
	phase = Phase.WORK
	time_left = _round_seconds + WALK_SECONDS + EXTRA_ROOM_SECONDS * (rooms.size() - 1) + STAIRS_SECONDS * (HousePlan.stories(house_id) - 1) + (FIRST_JOB_SECONDS if is_first() else 0.0)
	if Net.job_args.has("seconds"):
		time_left = Net.job_args["seconds"]
	peeks_left = 0 if is_blind() else (Modes.WITNESS_LOOKS if Modes.witness() != 0 else Career.peeks())
	player.has_full_hands = Modes.witness() == Net.my_id()
	hud.hide_photo()
	if pause.is_open:
		pause.close()
	else:
		_on_resumed()
	sounds.start_loop(quiet_music(), -18.0)
	night_length = time_left
	_guide.job = self
	add_child(_guide)
	tools.job = self
	add_child(tools)
	story.name = "Story"
	story.job = self
	add_child(story)
	tape = NightTape.new()
	tape.name = "Tape"
	tape.job = self
	add_child(tape)
	heavy.name = "Heavy"
	heavy.job = self
	add_child(heavy)
	for part: Node in [mischief, rival, dares, excuse, catches, fight, prank, falls, haunting, scares]:
		part.job = self
	mischief.name = "Mischief"
	rival.name = "Rival"
	dares.name = "Dares"
	excuse.name = "Excuse"
	catches.name = "Catches"
	fight.name = "Fight"
	prank.name = "Prank"
	falls.name = "Falls"
	add_child(mischief)
	add_child(rival)
	add_child(dares)
	add_child(excuse)
	add_child(catches)
	add_child(fight)
	add_child(prank)
	add_child(falls)
	haunting.name = "Haunting"
	scares.name = "Scares"
	add_child(haunting)
	add_child(scares)
	var saver := ShadowSaver.new()
	saver.job = self
	add_child(saver)
	started.emit(items)


## What plays while grandpa sleeps.
func quiet_music() -> String:
	return "spooky_music" if night.has("haunted") else "sneaky_music"


## Nobody works any more. Everything that was open closes.
func close_up() -> void:
	excuse.shut()
	fight.shut()
	pc.close()
	if pause.is_open:
		pause.close()
	close_peek()
	hud.plan.close()
	phase = Phase.RESULTS
	player.can_act = false
	if player.held_item:
		player.release()
	player.hauling = null
	hud.hide_photo()
	for loop: String in ["sneaky_music", "spooky_music", "rain", "mountain_wind"]:
		sounds.stop_loop(loop)


@rpc("authority", "call_local", "reliable")
func _end(distances: PackedFloat32Array, caught: bool, was_quiet: bool) -> void:
	if phase == Phase.RESULTS:
		return
	# The rooster only crows for a burglar who ran out of night.
	if time_left <= 0.5 and not caught:
		sounds.play("sunrise")
	close_up()
	var results := []
	var pay := 0
	var any_wrong := false
	var shown_room := 0
	var factor: float = shift.pay_factor() if shift else Houses.ALL[house_id]["pay"] * night.pay() * Modes.pay()
	for i in items.size():
		var result := _judge(items[i], distances[i], factor)
		if result["grade"] == "WRONG" and not any_wrong:
			any_wrong = true
			shown_room = i % rooms.size()
		pay += result["pay"]
		results.append(result)
	var stars: Array[bool] = [not any_wrong, results.all(func(result): return result["grade"] == "PERFECT"), was_quiet and not caught and Modes.now() != "relaxed"]
	var xp := Skills.earned(results, stars, Houses.ALL[house_id]["pay"])
	if Burglars.mine() == Burglars.ROOKIE:
		xp = roundi(xp * Burglars.LEARNER)
	var is_insured := false
	var lost := ""
	if shift:
		pay = shift.book(results, caught, stars, xp)
	else:
		if caught:
			pay = floori(pay * (0.9 if Skills.has("lawyer") else 0.5))
		if not caught:
			pay += dares.pay()
		if Skills.has("tips"):
			pay = roundi(pay * 1.2)
		if Burglars.crew_has("baker"):
			pay = roundi(pay * Burglars.CAKE)
		falls.bill = mini(falls.bill, pay)
		pay -= falls.bill
		Career.money += pay
		Modes.book(pay)
		Career.stars[house_id] = maxi(Career.stars.get(house_id, 0), stars.count(true))
		is_insured = any_wrong and Skills.has("insured") and randf() < 0.5
		lost = Career.downgrade() if any_wrong and not is_insured and not is_first() else ""
		Career.xp += xp
		if Net.is_host():
			Career.round_number += 1
		Career.save()
		Trophies.check_night(stars, night.id)
		Trophies.count_naughty(mischief.count_home())
	finished.emit(results, pay)
	var after := await _take_photo(rooms[shown_room])
	var movie := NightEnd.new()
	movie.job = self
	if not (shift and shift.is_in_a_hurry()):
		movie.news = MorningPaper.write(Houses.ALL[house_id], results, stars, caught)
		movie.awards = story.awards
	add_child(movie)
	await movie.play(caught)
	movie.queue_free()
	await Replay.show_best(self)
	Pointer.play_with(Input.MOUSE_MODE_VISIBLE)
	var sound := "perfect"
	if lost != "":
		sound = "downgrade"
	elif any_wrong or caught:
		sound = "wrong"
	elif results.any(func(result): return result["grade"] == "CLOSE"):
		sound = "close"
	sounds.play(sound)
	if shift:
		shift.show_page(results, photos[shown_room], after)
		return
	hud.show_results(results, pay, lost, caught, stars, photos[shown_room], after, xp, is_insured, story.complaints(results), 0 if caught else dares.pay(), falls.bill)


## What one thing earned, for the results. "share" is how much of the full pay is left, "off" how many meters it was off.
func _judge(item: Grabbable, distance: float, factor: float) -> Dictionary:
	var full := roundi(PERFECT_PAY * factor * (BIG_PAY if item.is_big else 1))
	var result := {"name": item.item_name, "grade": "WRONG", "pay": 0, "full": full, "share": 0.0, "off": distance / (BIG_SLACK if item.is_big else 1.0)}
	if distance <= perfect_distance():
		result.merge({"grade": "PERFECT", "pay": full, "share": 1.0}, true)
	elif distance <= CLOSE_DISTANCE:
		var share := remap(distance, perfect_distance(), CLOSE_DISTANCE, 1.0, float(LEAST_PAY) / PERFECT_PAY)
		result.merge({"grade": "CLOSE", "pay": clampi(roundi(full * share), mini(1, full), maxi(1, full - 1)), "share": share}, true)
	return result


@rpc("any_peer", "call_local", "reliable")
func _ask_finish() -> void:
	var friend := crew.find(Net.sender())
	if Net.is_host() and phase == Phase.WORK and friend and friend.global_position.distance_to(yard.exit_point()) < EXIT_DISTANCE + 1.0:
		play_for_all("truck_start", yard.TRUCK_AT)
		finish()


@rpc("authority", "call_local", "unreliable")
func _play_at(sound: String, at: Vector3, volume_db: float) -> void:
	sounds.play_at(sound, at, volume_db)


# --- carrying things together ---

func _connect_player() -> void:
	player.grabbed.connect(func(item):
		sounds.play(item.sound("lift"), -5.0, 0.05)
		_ask_grab.rpc_id(1, items.find(item)))
	player.placed.connect(func(item):
		sounds.play_at(item.sound("set"), item.global_position)
		_ask_let_go.rpc_id(1, items.find(item), true, item.global_position, item.rotation.y))
	player.thrown.connect(func(item):
		sounds.play("whoosh", -6.0)
		_ask_let_go.rpc_id(1, items.find(item), false, item.linear_velocity, 0.0))
	player.dropped.connect(func(item):
		_ask_let_go.rpc_id(1, items.find(item), false, Vector3.ZERO, 0.0))
	player.stepped.connect(func(sneaking):
		sounds.play("footstep_%d" % randi_range(1, 4), -24.0 if sneaking else -14.0, 0.08))


@rpc("any_peer", "call_local", "reliable")
func _ask_grab(index: int) -> void:
	if not Net.is_host() or index < 0 or index >= items.size():
		return
	var id := Net.sender()
	if _holders.get(index, 0) == Dog.ID:
		extras.dog.lose(id)
	if not _holders.has(index):
		_holders[index] = id
		_last_holders[index] = id
		if id != Net.my_id():
			items[index].gravity_scale = 0.0
			items[index].sleeping = false
	elif _holders[index] != id and id != Net.my_id():
		_too_late.rpc_id(id, index)
	elif _holders[index] != id:
		_too_late(index)


## Somebody else was faster.
@rpc("authority", "call_remote", "reliable")
func _too_late(index: int) -> void:
	if player.held_item == items[index]:
		player.release()
		items[index].gravity_scale = 0.0 if Net.is_host() else 1.0


@rpc("any_peer", "call_local", "reliable")
func _ask_let_go(index: int, place: bool, value: Vector3, yaw: float) -> void:
	var id := Net.sender()
	if not Net.is_host() or _holders.get(index, 0) != id:
		return
	_holders.erase(index)
	if not place and value.length() > 3.0:
		dares.was_thrown(index)
		catches.was_thrown(index, id)
	var is_magic: bool = place and Skills.knows(id, "magnet") and value.distance_to(items[index].home) < MAGNET_DISTANCE
	if id == Net.my_id():
		if is_magic:
			await get_tree().physics_frame
			items[index].set_down(items[index].home - Vector3.UP * 0.005, yaw)
		return
	var friend := crew.find(id)
	var item := items[index]
	item.gravity_scale = 1.0
	if friend == null or not value.is_finite():
		return
	if not place:
		item.linear_velocity = value.limit_length(Player.PASS_SPEED)
	elif value.distance_to(friend.eye_position()) < REACH:
		await get_tree().physics_frame
		item.set_down((item.home if is_magic else value) - Vector3.UP * 0.005, yaw)


## The host moves things that friends are carrying.
func _carry_for_friends() -> void:
	for index: int in _holders.keys():
		if _holders[index] == Net.my_id():
			if player.held_item != items[index]:
				_holders.erase(index)
			continue
		if _holders[index] == Rival.ID or _holders[index] == Dog.ID:
			continue # they carry it themselves
		var friend := crew.find(_holders[index])
		if friend == null:
			items[index].gravity_scale = 1.0
			_holders.erase(index)
			continue
		var offset: Vector3 = friend.hold_position() - items[index].global_position
		if offset.length() > Player.MAX_HOLD_DISTANCE:
			# Left behind a wall while the friend climbed through a window.
			items[index].global_position = friend.hold_position()
			offset = Vector3.ZERO
		items[index].linear_velocity = offset * Player.HOLD_STRENGTH
		items[index].angular_velocity *= 0.8


func _send_items() -> void:
	var data := PackedFloat32Array()
	for item in items:
		var at := item.global_position
		var turn := item.global_basis.get_rotation_quaternion()
		data.append_array([at.x, at.y, at.z, turn.x, turn.y, turn.z, turn.w])
	_receive_items.rpc(data, time_left)


@rpc("authority", "call_remote", "unreliable_ordered")
func _receive_items(data: PackedFloat32Array, host_time: float) -> void:
	if phase != Phase.WORK or data.size() != items.size() * 7:
		return
	time_left = host_time
	for i in items.size():
		var d := data.slice(i * 7, i * 7 + 7)
		_targets[i] = Transform3D(Basis(Quaternion(d[3], d[4], d[5], d[6]).normalized()), Vector3(d[0], d[1], d[2]))


func _follow_host(delta: float) -> void:
	var weight := minf(1.0, delta * 16.0)
	for i: int in _targets:
		var item := items[i]
		if item == player.held_item:
			item.global_position = item.global_position.lerp(player.hold_position(), weight)
		else:
			item.global_transform = item.global_transform.interpolate_with(_targets[i], weight)


# --- the modes ---

## In Rush Hour everything that comes home gives more time, once.
func _give_time(delta: float) -> void:
	_rush_timer -= delta
	if _rush_timer > 0.0:
		return
	_rush_timer = 0.25
	for i in items.size():
		if not _paid_time.has(i) and not _holders.has(i) and not heavy.is_carried(items[i]) and counted_off(items[i]) <= HOME_DISTANCE:
			_paid_time[i] = true
			_more_time.rpc(Modes.RUSH_BONUS)


@rpc("authority", "call_local", "reliable")
func _more_time(seconds: float) -> void:
	time_left += seconds
	sounds.play("perfect", -5.0)
	extras.hud.say("That is the spot! +%d seconds" % roundi(seconds))


## What everybody sees who is not the eyewitness.
func _covers() -> Array[Texture2D]:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1152, 648)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	viewport.add_child(SecretPhoto.new(Net.players[Modes.witness()]["name"]))
	for i in 3:
		await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	viewport.queue_free()
	image.generate_mipmaps()
	var covers: Array[Texture2D] = []
	for i in rooms.size():
		covers.append(ImageTexture.create_from_image(image))
	return covers


## The eyewitness left. Somebody has to know where everything goes.
func _open_eyes() -> void:
	if not _was_blind or is_blind() or phase == Phase.RESULTS:
		return
	_was_blind = false
	var names: Array[String] = []
	names.assign(rooms.map(where_is))
	hud.set_photos(names, photos)
	if phase == Phase.WORK:
		peeks_left = Career.peeks()
		extras.hud.say("The eyewitness is gone. The photos are yours now: [Tab]")
	else:
		hud.show_photo(photo_index, true)


# --- setting up ---

func _place_items_at_home() -> void:
	var kinds := _shuffled(ItemKinds.small())
	var count := mini(Net.job_args.get("items", 3 + _round), MAX_ITEMS)
	var choices := house.get_node("Rooms").get_children().filter(func(room): return room.get_node("Spots").get_child_count() >= 3)
	# The first job starts in the first room, with one more. Later jobs go all through the house, and hardly any room gets two.
	var others := _shuffled(choices.slice(1))
	var order := [choices[0]] + others if _round == 1 else _shuffled([choices[0]] + _on_both_floors(others))
	order = _on_both_floors(order)
	if Net.job_args.get("big", 0) > 0: # not every room has space for a piano
		var roomy := order.filter(func(room): return not BigSpots.of(house_id, room.name).is_empty()).slice(0, Net.job_args["big"])
		order = roomy + order.filter(func(room): return not room in roomy)
	rooms.assign(order.slice(0, mini(Net.job_args.get("rooms", 2 if _round == 1 else MAX_ROOMS), count)))
	var spots := rooms.map(func(room): return _far_apart(_shuffled(room.get_node("Spots").get_children())))
	var huge := _pick_huge(count)
	for i in count:
		var item: Grabbable = ITEM.instantiate()
		item.name = "Item%d" % i
		item.kind = huge[i][0] if huge.has(i) else kinds[i]
		add_child(item)
		item.noise_made.connect(_on_noise_made.bind(item))
		item.home = huge[i][1] if huge.has(i) else spots[i % rooms.size()].pop_front().global_position
		item.set_down(item.home, huge[i][2] if huge.has(i) else 0.0)
		if not Net.is_host():
			item.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
			item.freeze = true
		items.append(item)


## Takes turns between downstairs and upstairs, as long as there are rooms on both.
func _on_both_floors(list: Array) -> Array:
	var floors := [[], []]
	for room in list:
		floors[HousePlan.story_at(room.global_position.y)].append(room)
	var story := HousePlan.story_at(list[0].global_position.y) if not list.is_empty() else 0
	var result := []
	while result.size() < list.size():
		if not floors[story].is_empty():
			result.append(floors[story].pop_front())
		story = 1 - story
	return result


## The same places, so that each one is as far as possible from those before it.
func _far_apart(spots: Array) -> Array:
	var result := [spots.pop_front()]
	while not spots.is_empty():
		var best: Node3D = null
		var most := -1.0
		for spot: Node3D in spots:
			var nearest: float = result.map(func(other): return spot.global_position.distance_to(other.global_position)).min()
			if nearest > most:
				most = nearest
				best = spot
		spots.erase(best)
		result.append(best)
	return result


## Which of tonight's things are huge: number -> [kind, place, turn]. The same on every computer.
func _pick_huge(count: int) -> Dictionary:
	var found := {}
	var random := RandomNumberGenerator.new()
	random.seed = hash([night_seed(), "huge"])
	var kinds := ItemKinds.big()
	var free: Array = []
	for i in rooms.size():
		for spot: Array in BigSpots.of(house_id, rooms[i].name):
			free.append([i, spot])
	while found.size() < Net.job_args.get("big", 0) and not free.is_empty() and not kinds.is_empty():
		var pick: Array = free.pop_at(random.randi() % free.size())
		# Things belong to the rooms in turn, so it takes the last number that belongs to this room.
		var number := -1
		for i in range(pick[0], count, rooms.size()):
			if not found.has(i):
				number = i
		if number < 0:
			continue
		var at := Vector3(pick[1][0], rooms[pick[0]].global_position.y, pick[1][1])
		found[number] = [kinds.pop_at(random.randi() % kinds.size()), at, pick[1][2]]
		free = free.filter(func(other): return Vector2(other[1][0], other[1][1]).distance_to(Vector2(at.x, at.z)) > 1.9)
	return found


## Same seed, same order, on every computer.
func _shuffled(list: Array) -> Array:
	var result := list.duplicate()
	for i in range(result.size() - 1, 0, -1):
		var other := _random.randi_range(0, i)
		var kept: Variant = result[i]
		result[i] = result[other]
		result[other] = kept
	return result


func _move_items_to_truck() -> void:
	for i in items.size():
		var spot := truck_spot(i)
		items[i].set_down(spot.origin, spot.basis.get_euler().y)


func _show_night_sky() -> void:
	var settings: Environment = house.get_node("WorldEnvironment").environment
	var sky := Sky.new()
	sky.sky_material = ShaderMaterial.new()
	sky.sky_material.shader = preload("res://world/street/sky.gdshader")
	sky.sky_material.set_shader_parameter("aurora", 1.0 if yard.is_snowy else 0.0)
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	settings.sky = sky
	settings.background_mode = Environment.BG_SKY
	settings.volumetric_fog_density = 0.012
	settings.volumetric_fog_albedo = Color(0.85, 0.88, 1.0)
	settings.volumetric_fog_ambient_inject = 0.0
	if Haunting.is_fright():
		settings.volumetric_fog_density = 0.022
		settings.volumetric_fog_albedo = Color(0.72, 0.95, 0.9)
	settings.volumetric_fog_length = 32.0
	settings.volumetric_fog_sky_affect = 0.0
	settings.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED


# --- photos and small things ---

func _photo_phase(delta: float) -> void:
	var is_alone := Net.players.size() <= 1
	if Net.is_host() and not _is_everyone_here and Net.is_everyone_ready():
		_welcome_all.rpc()
	var is_loading := not _is_everyone_here
	# Alone there is no hurry.
	if not is_alone and not is_loading:
		time_left -= delta
	var button := "I'm ready"
	var missing := Net.players.keys().filter(func(id): return not _done.has(id)).size()
	if is_loading:
		button = "Friends are coming"
	elif _done.has(Net.my_id()):
		button = "Waiting for %d more" % missing
	var help := "[A][D] %d of %d [M] map" % [hud.rooms_seen(), rooms.size()] if rooms.size() > 1 else "[Enter] ready [M] map"
	if is_blind():
		help = "No peeking!"
	hud.set_look(-1.0 if is_alone else time_left, null, button, is_loading or _done.has(Net.my_id()), help)
	if Net.is_host() and not is_loading and (missing == 0 or time_left <= 0.0):
		_start_work.rpc()


## This player has seen enough. The work starts once everybody has.
func _press_ready() -> void:
	if _is_everyone_here and not _done.has(Net.my_id()):
		sounds.play("button")
		_ask_start.rpc_id(1)


@rpc("any_peer", "call_local", "reliable")
func _ask_start() -> void:
	if Net.is_host() and phase == Phase.PHOTO and not _done.has(Net.sender()):
		_show_done.rpc(_done + [Net.sender()])


@rpc("authority", "call_local", "reliable")
func _welcome_all() -> void:
	_is_everyone_here = true


@rpc("authority", "call_local", "reliable")
func _show_done(ids: Array) -> void:
	_done = ids


## 1 for the next photo, -1 for the one before, 0 for anything else.
static func wants_next(event: InputEvent) -> int:
	if event.is_action_pressed("move_right"):
		return 1
	if event.is_action_pressed("move_left"):
		return -1
	if event is InputEventMouseButton and event.pressed:
		return {MOUSE_BUTTON_WHEEL_UP: -1, MOUSE_BUTTON_WHEEL_DOWN: 1, MOUSE_BUTTON_LEFT: 1, MOUSE_BUTTON_RIGHT: -1}.get(event.button_index, 0)
	return 0


## Looks at all the photos again, from the nearest room on. Nobody walks meanwhile, and the night goes on.
func _open_peek() -> void:
	peeks_left -= 1
	_peek = LookTime.new(rooms.size(), Career.look_seconds() * (2.0 if Skills.has("recall") else 1.0))
	peek_time = _peek.total()
	player.can_act = false
	Pointer.borrow(hud)
	pick_photo(_nearest_room_index())


## The model of the house again. During the work nobody walks meanwhile, and the night goes on.
func _open_plan() -> void:
	sounds.play("rustle")
	if phase == Phase.WORK:
		player.can_act = false
		Pointer.borrow(hud.plan)
	hud.plan.open(self)


func _on_plan_closed() -> void:
	sounds.play("rustle")
	if phase == Phase.WORK:
		Pointer.give_back(hud.plan)
		player.can_act = may_act()


func _run_peek(delta: float) -> void:
	var room := _peek.tick(photo_index, delta)
	peek_time = _peek.total()
	if room < 0:
		close_peek()
		return
	if room != photo_index:
		pick_photo(room)
	hud.set_look(-1.0, _peek, "Put away", false, "[A][D] room [Tab] away" if rooms.size() > 1 else "[Tab] put away")


func close_peek() -> void:
	if _peek == null:
		return
	_peek = null
	peek_time = 0.0
	hud.hide_photo()
	Pointer.give_back(hud)
	player.can_act = may_act()


## Beside the photo: what was stolen from this room, and what is special about tonight.
func _show_job_card() -> void:
	var names: Array[String] = []
	for i in range(photo_index, items.size(), rooms.size()):
		names.append(items[i].item_name.capitalize())
	var notes := []
	if Houses.ALL[house_id].has("door"):
		notes.append(["Locked up", "The door AND the windows. Use the tree house zipline!" if Houses.ALL[house_id]["door"] == "tree_house" else "The front door is locked. Find a window!"])
	if Houses.ALL[house_id].has("quirk"):
		notes.append([Houses.ALL[house_id]["name"], Houses.ALL[house_id]["quirk"]])
	if not shift and Modes.now() != "classic":
		notes.push_front([Modes.ALL[Modes.now()]["name"], Modes.ALL[Modes.now()]["about"], Modes.ALL[Modes.now()]["short"]])
	notes.append_array(night.notes())
	var dare := Dares.pick(night_seed(), _round)
	if dare != "":
		notes.append(["Dare: +$%d" % roundi(Dares.ALL[dare]["pay"] * Houses.ALL[house_id]["pay"]), Dares.words(dare, house_id) + ".", Dares.words(dare, house_id) + "."])
	hud.show_job_card(shift.title() if shift else "Job %d" % _round, where_is(rooms[photo_index]), names, notes)


func _flip_photo(step: int) -> void:
	if rooms.size() > 1:
		pick_photo(_peek.flip(photo_index, step, photo_index) if _peek else posmod(photo_index + step, rooms.size()))


## Shows the photo of one room, before the work or while peeking.
func pick_photo(index: int) -> void:
	if _peek and _peek.left[index] <= 0.0:
		return
	photo_index = index
	sounds.play("camera_shutter", -8.0)
	hud.show_photo(photo_index, phase == Phase.PHOTO)
	_show_job_card()


## Peeking starts with the room you are standing in, or the closest one used this round.
func _nearest_room_index() -> int:
	var best := 0
	var best_distance := INF
	var here := HousePlan.room_at(house_id, player.global_position)
	for i in rooms.size():
		if rooms[i].name == here:
			return i
		var way: Vector3 = rooms[i].get_node("PhotoTarget").global_position - player.global_position
		# A room on this floor is closer than one right above it.
		var distance := Vector3(way.x, way.y * 4.0, way.z).length()
		if distance < best_distance:
			best = i
			best_distance = distance
	return best


## Which room the carried item belongs in.
func _held_text() -> String:
	var item := player.hauling if player.hauling else player.held_item
	if item == null or rooms.size() == 1 or is_blind():
		return ""
	return "The %s goes in the %s" % [item.item_name, where_is(rooms[items.find(item) % rooms.size()])]


func _tick_last_seconds() -> void:
	var second := ceili(time_left)
	if second != _last_tick and second <= 10 and second > 0:
		sounds.play("tick")
	_last_tick = second


func _on_noise_made(loudness: float, at: Vector3, item: Grabbable) -> void:
	if item.is_big:
		play_for_all("piano_crash" if item.kind == "piano" else "couch_bump", at, -3.0)
		return
	# The harder it lands, the louder it is, and what it is made of can always be heard.
	play_for_all(item.sound("hit"), at, lerpf(-9.0, 2.0, clampf(loudness / 6.0, 0.0, 1.0)))
	if loudness > 3.0:
		play_for_all("bump_hard", at, -7.0)


## Zooms in as far as it can with everything of this room still in the picture.
func _aim_photo(camera: Camera3D, room: Node3D) -> void:
	camera.look_at(room.get_node("PhotoTarget").global_position)
	camera.fov = WIDEST_PHOTO
	var corners := AABB()
	for i in range(rooms.find(room), items.size(), rooms.size()):
		var points: Array[Vector3] = [items[i].home + Vector3.UP * 0.15]
		if items[i].is_big:
			for side: float in [-1.0, 1.0]:
				points.append(items[i].home + items[i].global_basis.x * items[i].half_length() * side + Vector3.UP * 0.8)
		for point in points:
			var at := camera.to_local(point)
			var flat := Vector3(at.x / -at.z, at.y / -at.z, 0.0)
			corners = AABB(flat, Vector3.ZERO) if corners == AABB() else corners.expand(flat)
	var middle := corners.get_center()
	var half := maxf(corners.size.y / 2.0, corners.size.x / 2.0 * PHOTO_SIZE.y / PHOTO_SIZE.x) * 1.3 + 0.16
	camera.look_at(camera.to_global(Vector3(middle.x, middle.y, -1.0)))
	camera.fov = clampf(rad_to_deg(atan(half)) * 2.0, 34.0, WIDEST_PHOTO)


func _take_photo(room: Node3D) -> Texture2D:
	var flashlight_was_on := player.flashlight.visible
	player.flashlight.hide()
	var viewport := SubViewport.new()
	viewport.size = PHOTO_SIZE
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	var camera := Camera3D.new()
	viewport.add_child(camera)
	camera.global_position = room.get_node("PhotoCamera").global_position
	_aim_photo(camera, room)
	var flash := OmniLight3D.new()
	flash.light_energy = 1.5
	flash.omni_range = 14.0
	flash.omni_attenuation = 0.6
	camera.add_child(flash)
	camera.current = true
	for i in 3:
		await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	viewport.queue_free()
	image.generate_mipmaps() # for the small photos
	player.flashlight.visible = flashlight_was_on
	return ImageTexture.create_from_image(image)
