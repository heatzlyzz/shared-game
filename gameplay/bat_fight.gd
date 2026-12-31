class_name BatFight
extends Node
## He is sure now, and he has a bat. He runs after the burglar and swings: slow enough to see it coming, so weave out of the way.
## While the bat comes, the night goes into slow motion for the whole crew, and a baseball rolls over a strip of paper:
## pressing the key in the green gets the burglar out of the way.
## The first bonk knocks somebody over. After the second one they are locked up in a wardrobe until a friend picks the lock.
## With nobody left to do that, the night is over. Who plays alone gets to pick the lock from the inside, once a night. After enough misses his back gives up.
## Something thrown at him makes him see stars. While he swings he hits it instead: a home run, straight back to who threw it.
## The host moves him and decides who is hit.

const PACE := 2.75
## This close he starts to swing, and this far the bat reaches.
const STARTS_AT := 1.6
const REACH := 1.85
const HALF_ARC := deg_to_rad(52.0)
## Wind-up until the bat comes, and how long he needs after a miss or a hit.
const WIND := 0.72
const MISS_REST := 1.35
## He spins all the way around after a perfect one.
const DIZZY_REST := 2.8
const SLOW := 0.4
## Real seconds to get into slow motion and out of it.
const SLOW_DOWN := 0.12
const SPEED_UP := 0.3
const HIT_REST := 3.4
## While he winds up he still turns, but not in the last moment.
const AIMS_UNTIL := 0.42
const TURN := 3.2
const BACK_HURTS := 4
const LOST_SECONDS := 3.5
## Around a corner or up the stairs he still hears where they run, for so long.
const HEARS_SECONDS := 2.2
const LONGEST := 26.0
const SEES := 9.0
const BONKS := 2
## Nobody gets hit while weaving, or while still getting up.
const WEAVE_MSEC := 420
const DOWN_MSEC := 4600
const GRUDGE := 6.0
## The locks in these houses are old.
const LOCK_HOLDS := 50.0
const PINS := 3
const PIN_SECONDS := 1.15
const LOCK_LINES := ["Stay in there and think about it!", "That will keep you busy!", "One down. Now, where is my pillow?"]
## Seconds he sees stars. Every time he gets used to it a little more.
const DAZED := [2.6, 1.8, 1.0]
## How close to him something has to fly to hit him, and how close for his bat.
const TOUCHES := 0.6
const BATS_AT := 1.7
const BATS_ARC := deg_to_rad(80.0)
## The owner, as somebody who throws things.
const BATTER := -1
const OUCHES := ["Ow! Who threw that?!", "My poor noggin!", "I felt that one!", "That was MY %s!"]
const RETURNS := ["Return to sender!", "Out of the park!", "Still got it!"]
const BATTLE_CRIES := ["Out! OUT of my house!", "Come here, you raccoon!"]
const WHIFFS := ["Hold still!", "Strike one!", "Ooh, my hip!", "That was a warm-up!"]
const HITS := ["HOME RUN!", "And stay down!", "Right in the stripes!"]

var job: Job
## Peer id -> bonks so far tonight.
var bonks := {}

var _pace := 0.0
var _wind := -1.0
var _rest := 0.0
var _lost := 0.0
var _total := 0.0
var _misses := 0
var _repath := 0.0
## Peer id -> nobody can hit them until then.
var _safe := {}
var _hint := PanelContainer.new()
var _words := KeyHints.new(20)
var _bar := WeaveBar.new()
var _bar_y := 0.0
## Peer id -> how well they weaved out of the way of this swing.
var _weaved := {}
## Seconds of slow motion left, in the time of the night.
var _slow_left := 0.0
var _is_slow := false
var _swings := 0
var _dazes := 0
## Busy carrying somebody off.
var _is_locking := false
## Playing alone: whether the one lock of the night was used, and how many of its pins are up.
var _was_locked_alone := false
var _pins := 0
## Host only: hiding spot -> seconds its lock still holds.
var _locks := {}
## Counts up with every swing, so the whoosh of one that ended early stays away.
var _swing_number := 0


func _ready() -> void:
	Net.roster_changed.connect(_look_who_is_left, CONNECT_DEFERRED)
	job.player.weaved.connect(func(): _tell_weave.rpc_id(1, _bar.result))
	job.player.can_weave = _press
	var layer := CanvasLayer.new()
	add_child(layer)
	var note := UiLook.paper("note")
	note.tape = ["top"]
	note.content_margin_top = 11
	note.content_margin_left = 20
	note.content_margin_right = 20
	_hint.add_theme_stylebox_override("panel", note)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words.on_paper = true
	_hint.add_child(_words)
	layer.add_child(_hint)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hint.offset_top = 150
	_hint.hide()
	layer.add_child(_bar)
	_bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_bar.position += Vector2(0, 92)
	_bar_y = _bar.position.y


func _exit_tree() -> void:
	if _is_slow:
		Engine.time_scale = 1.0


## The night is over, at full speed.
func shut() -> void:
	_slow_left = 0.0
	if _is_slow:
		Engine.time_scale = 1.0
	_is_slow = false
	_bar.stop()
	_hint.hide()


## Space. During a swing there is one try, and only the green counts.
func _press() -> bool:
	if not _bar.is_running():
		return true
	var result := _bar.press()
	var is_good := result in [WeaveBar.Result.GOOD, WeaveBar.Result.PERFECT]
	job.sounds.play("perfect_1" if is_good else "wrong_1", -5.0)
	return is_good


func _process(delta: float) -> void:
	if job.phase != Job.Phase.WORK:
		return
	for spot: HidingSpot in _locks.keys():
		_locks[spot] -= delta
		if _locks[spot] <= 0.0:
			_locks.erase(spot)
			job.tools._change.rpc(spot.index, 0)
	_slow_left -= delta
	if _slow_left > 0.0 or _is_slow:
		var real := delta / maxf(0.05, Engine.time_scale)
		_is_slow = true
		Engine.time_scale = move_toward(Engine.time_scale, SLOW, real / SLOW_DOWN) if _slow_left > 0.0 else move_toward(Engine.time_scale, 1.0, real / SPEED_UP)
		_is_slow = _slow_left > 0.0 or Engine.time_scale < 1.0
	_hint.visible = _bar.visible and not job.player.is_hidden
	# Out of the way of the words about the lock.
	_bar.position.y = _bar_y - (95.0 if job.player.is_hidden else 0.0)
	if _hint.visible:
		_words.text = "[Space] weave when the ball is in the green"
		if _bar.visible and not _bar.is_running():
			_words.text = ["", "Too early!", "Out of the way!", "PERFECT!", "Too late!"][_bar.result]
		_hint.size = Vector2.ZERO


# --- the host ---

func begin(who: Node3D) -> void:
	var owner_ := job.extras.homeowner
	owner_.watched = who
	owner_.state = Homeowner.State.CHASING
	owner_.suspicion = 0.0
	_pace = owner_.speed
	owner_.stop()
	_wind = -1.0
	_rest = 0.7 # he has to lift it first
	_lost = 0.0
	_total = 0.0
	_misses = 0
	_swings = 0
	_dazes = 0
	_repath = 0.0
	owner_.say((BATTLE_CRIES + weapon()["cries"]).pick_random(), "angry", true)
	job.extras.say_to_all("%s has %s! Run, hide, weave, or throw something!" % [owner_.info["grandpa"], weapon()["name"]])
	job.tape.mark("seen", job.crew.id_of(who), who.global_position, owner_.info["grandpa"], 4.0)


## The bat is on its way.
func is_swinging() -> bool:
	return _wind >= 0.0


## What he swings in this house.
func weapon() -> Dictionary:
	return Bat.KINDS[Bat.of_house(job.house_id)]


## Something flies through the house. True if he stops it, one way or the other.
func is_stopped(index: int, by: int) -> bool:
	var owner_ := job.extras.homeowner
	if by == BATTER or not owner_.visible or not owner_.state in [Homeowner.State.SEARCHING, Homeowner.State.LEAVING, Homeowner.State.CHASING, Homeowner.State.ANSWERING, Homeowner.State.ON_PHONE]:
		return false
	var item := job.items[index]
	var way := item.global_position - owner_.global_position
	if way.y < 0.0 or way.y > 2.0:
		return false
	way.y = 0.0
	if _wind >= 0.0 and way.length() < BATS_AT and owner_.global_basis.z.angle_to(way) < BATS_ARC:
		_home_run(index, by)
		return true
	if way.length() < TOUCHES:
		_daze(index, by)
		return true
	return false


## He hits that, and not the burglar in front of him.
func _home_run(index: int, by: int) -> void:
	var owner_ := job.extras.homeowner
	var item := job.items[index]
	_wind = -1.0
	_rest = MISS_REST
	_misses += 1
	owner_.say(RETURNS.pick_random(), "huh")
	var thrower := job.crew.find(by)
	var goal := owner_.global_position + owner_.global_basis.z * 4.0 + Vector3.UP
	if thrower and not thrower.is_hidden:
		goal = Catches.chest(thrower)
	item.linear_velocity = Catches.lob(item.global_position, goal).limit_length(11.0)
	item.angular_velocity = Vector3(9, 4, 0)
	job.catches.was_thrown(index, BATTER)
	_show_home_run.rpc(item.global_position)


func _daze(index: int, by: int) -> void:
	var owner_ := job.extras.homeowner
	var item := job.items[index]
	var thrower := job.crew.find(by)
	var line: String = OUCHES.pick_random()
	line = line % item.item_name if line.contains("%s") else line
	if owner_.state != Homeowner.State.CHASING:
		if thrower == null:
			return
		begin(thrower) # now he knows that somebody is there
	elif thrower and not thrower.is_hidden:
		owner_.watched = thrower
	owner_.stop()
	_rest = DAZED[mini(_dazes, DAZED.size() - 1)]
	_dazes += 1
	_lost = 0.0
	_wind = -1.0
	owner_.say(line, "huh")
	var back := (item.global_position - owner_.global_position) * Vector3(1, 0, 1)
	item.linear_velocity = back.normalized() * 1.2 + Vector3.UP * 1.6
	_show_daze.rpc(by, owner_.global_position + Vector3.UP * 1.75, _rest)


## Every step of the chase.
func chase(delta: float) -> void:
	var owner_ := job.extras.homeowner
	if _is_locking:
		owner_.stop()
		return
	_total += delta
	if _wind >= 0.0:
		_swing(delta)
		return
	_rest -= delta
	if _rest > 0.0:
		owner_.stop()
		if is_instance_valid(owner_.watched) and _rest < 0.6:
			owner_.turn_toward(owner_.watched.global_position, delta, 4.0)
		return
	if _misses >= BACK_HURTS or _total > LONGEST:
		_give_up("Ow, my back! ...You win. Good night.")
		return
	var target := _target()
	_lost = 0.0 if target else _lost + delta
	_repath -= delta
	if target == null:
		if _lost < HEARS_SECONDS and _can_hear(owner_.watched) and _repath <= 0.0:
			_repath = 0.25
			owner_.walk_to(owner_.watched.global_position)
		if _lost > LOST_SECONDS:
			_give_up("Hmph. Too fast for me.")
			return
	else:
		owner_.watched = target
		var way := target.global_position - owner_.global_position
		if Vector2(way.x, way.z).length() < STARTS_AT and absf(way.y) < 0.9:
			if _is_safe(target): # he lets them get up first
				owner_.stop()
				owner_.turn_toward(target.global_position, delta, 4.0)
				return
			owner_.stop()
			_wind = 0.0
			_weaved.clear()
			_show_wind.rpc(job.crew.id_of(target), randf(), WeaveBar.width(_swings))
			_swings += 1
			return
		if _repath <= 0.0 or not owner_.is_moving:
			_repath = 0.25
			owner_.walk_to(target.global_position)
	owner_.speed = PACE
	owner_._follow_path(delta)
	owner_.speed = _pace


## Whoever he was after, or anybody else he sees when that one is gone.
func _target() -> Node3D:
	var owner_ := job.extras.homeowner
	if is_instance_valid(owner_.watched) and _sees(owner_.watched):
		return owner_.watched
	var best: Node3D = null
	for somebody in job.crew.everyone():
		if _sees(somebody) and (best == null or somebody.global_position.distance_to(owner_.global_position) < best.global_position.distance_to(owner_.global_position)):
			best = somebody
	return best


func _sees(somebody: Node3D) -> bool:
	var owner_ := job.extras.homeowner
	if DevMode.is_unseen or somebody.is_hidden or not somebody.visible or somebody.global_position.distance_to(owner_.global_position) > SEES:
		return false
	return HousePlan.is_indoors(job.house_id, somebody.global_position) and _is_clear(somebody)


func _can_hear(somebody: Node3D) -> bool:
	return is_instance_valid(somebody) and not DevMode.is_unseen and not somebody.is_hidden and HousePlan.is_indoors(job.house_id, somebody.global_position)


func _is_clear(somebody: Node3D) -> bool:
	var query := PhysicsRayQueryParameters3D.create(job.extras.homeowner.global_position + Vector3.UP * 1.4, somebody.eye_position())
	query.exclude = [job.player.get_rid()] + job.items.map(func(item): return item.get_rid())
	return job.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _is_safe(somebody: Node3D) -> bool:
	return Time.get_ticks_msec() < _safe.get(job.crew.id_of(somebody), 0)


func _swing(delta: float) -> void:
	var owner_ := job.extras.homeowner
	_wind += delta
	if _wind < AIMS_UNTIL and is_instance_valid(owner_.watched):
		owner_.turn_toward(owner_.watched.global_position, delta, TURN)
	if _wind < WIND:
		return
	_wind = -1.0
	var hit := []
	for somebody in job.crew.everyone():
		if not somebody.is_hidden and _is_in_arc(somebody.global_position) and not _is_safe(somebody) and not _weaved.has(job.crew.id_of(somebody)) and _is_clear(somebody):
			hit.append(somebody)
	_smash()
	if hit.is_empty():
		_misses += 1
		var is_perfect := _weaved.values().has(WeaveBar.Result.PERFECT)
		_rest = DIZZY_REST if is_perfect else MISS_REST
		owner_.say("Whoa... whoa... who's spinning?!" if is_perfect else WHIFFS.pick_random(), "huh")
		_show_miss.rpc(_weaved.keys(), is_perfect, owner_.global_position + owner_.global_basis.z * 1.0 + Vector3.UP * 1.5)
		return
	_rest = HIT_REST
	owner_.say(HITS.pick_random(), "angry")
	for somebody: Node3D in hit:
		var id := job.crew.id_of(somebody)
		bonks[id] = bonks.get(id, 0) + 1
		_safe[id] = Time.get_ticks_msec() + DOWN_MSEC
		job.tools.knocks.count[id] = job.tools.knocks.count.get(id, 0) + 1
		job.tape.mark("bonk", id, somebody.global_position, "bat", 7.0)
		_show_bonk.rpc(id, somebody.eye_position(), owner_.global_position, bonks[id])
		if bonks[id] >= BONKS:
			owner_.watched = somebody
			_out(id)


func _is_in_arc(at: Vector3) -> bool:
	var owner_ := job.extras.homeowner
	var way := at - owner_.global_position
	if absf(way.y) > 1.0:
		return false
	way.y = 0.0
	return way.length() < REACH and (way.length() < 0.3 or owner_.global_basis.z.angle_to(way) < HALF_ARC)


## The bat does not care whose furniture it is.
func _smash() -> void:
	var owner_ := job.extras.homeowner
	var knocks := job.tools.knocks
	for thing in knocks.things:
		if thing.is_painting or thing.is_lying() or not _is_in_arc(thing.global_position):
			continue
		var way := thing.global_position - owner_.global_position
		var angle := atan2(way.x, way.z)
		var free := knocks._free_way(thing, angle)
		if free > 0:
			knocks._show_knock.rpc(thing.index, free, angle, Knocks.OWNER)
			return


func _give_up(line: String) -> void:
	var owner_ := job.extras.homeowner
	owner_.speed = _pace
	owner_.believe(line)


## Lets the second bonk sink in, and then it is over. Or somebody goes into the wardrobe.
func _out(id: int) -> void:
	_is_locking = true
	await get_tree().create_timer(1.3).timeout
	var spot := _free_spot(id)
	var is_alone := Net.players.size() < 2 and not _was_locked_alone
	if spot and (is_alone or not _free_friends().is_empty()):
		await get_tree().create_timer(Emotes.FALLS["tumble_back"]["seconds"] - 1.4).timeout
	_is_locking = false
	if job.phase != Job.Phase.WORK or not Net.players.has(id):
		return
	if spot == null or spot.state != 0 or (_free_friends().is_empty() and not is_alone):
		job.extras.homeowner.catch_them()
		return
	_was_locked_alone = _was_locked_alone or is_alone
	_pins = 0
	_locks[spot] = LOCK_HOLDS
	_lock_up.rpc(spot.index, id)
	job.extras.say_to_all("Locked %s! Pick the lock: press [E] when the ball is in the green." % spot.words if is_alone else "%s is locked %s! A friend has to pick the lock." % [_name(id), spot.words])
	_give_up(LOCK_LINES.pick_random())


## Who could still let somebody out.
func _free_friends() -> Array:
	return job.crew.everyone().filter(func(somebody: Node3D) -> bool:
		var id := job.crew.id_of(somebody)
		return bonks.get(id, 0) < BONKS and Net.players.has(id))


## The nearest one that is empty. A wardrobe if there is one: it has doors to lock.
func _free_spot(id: int) -> HidingSpot:
	var somebody := job.crew.find(id)
	var best: HidingSpot = null
	var nearest := INF
	for thing in job.tools.things:
		if somebody and thing is HidingSpot and thing.state == 0:
			var way: Vector3 = thing.global_position - somebody.global_position
			var far := Vector2(way.x, way.z).length() + absf(way.y) * 6.0 + (0.0 if thing.words.contains("wardrobe") else 60.0)
			if far < nearest:
				nearest = far
				best = thing
	return best


## Somebody left the game. If only the locked ones are still here, it is over.
func _look_who_is_left() -> void:
	if Net.is_host() and job.phase == Job.Phase.WORK and not _locks.is_empty() and _free_friends().is_empty():
		job.extras.homeowner.catch_them()


## Called on every computer. "by" is only known to the host, and 0 when the lock gave up by itself.
func was_freed(id: int, by: int) -> void:
	if not Net.is_host():
		return
	for spot: HidingSpot in _locks.keys():
		if spot.state == 0:
			_locks.erase(spot)
	if not Net.players.has(id):
		return
	bonks[id] = BONKS - 1 # no second chance is free
	_safe[id] = Time.get_ticks_msec() + DOWN_MSEC
	_show_free.rpc(id, by)
	job.extras.say_to_all("%s got %s out! Shh, now sneak." % [_name(by), _name(id)] if by != 0 else ("Click! You are out. Next time will be the last!" if _pins >= PINS else "The old lock broke. %s is free!" % _name(id)))


## What E does for whoever is inside.
func locked_words() -> String:
	if Net.players.size() > 1:
		return "Locked in! [E] bang on it, so a friend finds you"
	return "[E] now! In the green!" if _bar.is_running() else "Locked in! [E] pick the lock  %d / %d" % [_pins, PINS]


## Whoever is inside pressed E.
func rattle(index: int) -> void:
	if Net.players.size() > 1:
		_show_banging.rpc(index)
	elif not _bar.is_running():
		_bar.start(randf(), WeaveBar.width(_pins + 1), PIN_SECONDS)
	elif _press():
		_pins += 1
		if _pins >= PINS:
			job.tools._change.rpc(index, 0)


func _name(id: int) -> String:
	return Net.players.get(id, {}).get("name", "Somebody")


## They duck and jump aside on their own computer. The host only has to know when.
@rpc("any_peer", "call_local", "reliable")
func _tell_weave(result: int) -> void:
	if Net.is_host():
		var id := Net.sender()
		if _wind >= 0.0 and result in [WeaveBar.Result.GOOD, WeaveBar.Result.PERFECT]:
			_weaved[id] = result
		_safe[id] = maxi(_safe.get(id, 0), Time.get_ticks_msec() + WEAVE_MSEC)


# --- everybody ---

@rpc("authority", "call_local", "reliable")
func _lock_up(index: int, id: int) -> void:
	var spot := job.tools.things[index] as HidingSpot
	if id == Net.my_id():
		var player := job.player
		if player.hauling:
			player.wants_to_let_go.emit()
		if player.held_item:
			var item := player.held_item
			player.release()
			player.dropped.emit(item)
	spot.state = id
	spot.is_locked = true
	spot.set_state(id)
	job.sounds.play_at("bump_hard", spot.global_position + Vector3.UP * 0.8, -2.0)
	Wobbly.shout(job, "CLICK!", spot.way_out + Vector3.UP * 1.5, UiLook.CORAL)


## So that friends hear, and see through the walls, where to go.
@rpc("any_peer", "call_local", "reliable")
func _show_banging(index: int) -> void:
	if index < 0 or index >= job.tools.things.size() or job.phase != Job.Phase.WORK:
		return
	var spot := job.tools.things[index] as HidingSpot
	if spot and spot.is_locked and spot.state == Net.sender() and spot.state != Net.my_id():
		job.sounds.play_at("bump_hard", spot.way_out + Vector3.UP, -4.0, 0.1)
		Wobbly.shout(job, "KNOCK KNOCK!", spot.way_out + Vector3.UP * 1.5, UiLook.SUN)


@rpc("authority", "call_local", "reliable")
func _show_free(id: int, by: int) -> void:
	var somebody := job.crew.find(id)
	if somebody:
		job.sounds.play_at("unlock", somebody.global_position + Vector3.UP, 0.0)
		Wobbly.shout(job, "FREE!", somebody.global_position + Vector3.UP * 1.8, UiLook.MINT)
	if by != 0 and by == Net.my_id():
		Settings.win_trophy("jailbreak")

@rpc("authority", "call_local", "reliable")
func _show_wind(id: int, place: float, wide: float) -> void:
	job.extras.homeowner.model.swing(WIND)
	_swing_number += 1
	var number := _swing_number
	if id == Net.my_id():
		_bar.start(place, wide, WIND)
	_slow_left = WIND + 0.06
	job.sounds.play_at("bat_lift", job.extras.homeowner.global_position + Vector3.UP * 1.4, -4.0, 0.06)
	await get_tree().create_timer(WIND - 0.1).timeout
	if job.phase == Job.Phase.WORK and number == _swing_number:
		job.sounds.play_at("bat_swing", job.extras.homeowner.global_position + Vector3.UP * 1.2, 0.0, 0.08)


## The swing ends early, and so does the slow motion.
@rpc("authority", "call_local", "reliable")
func _show_home_run(at: Vector3) -> void:
	_swing_number += 1
	_slow_left = 0.0
	_bar.stop()
	job.extras.homeowner.model.hurry()
	job.sounds.play_at("bat_swing", at, -2.0, 0.08)
	job.sounds.play_at(_bonk_sound(), at, 0.0, 0.08)
	Wobbly.shout(job, "HOME RUN!", at + Vector3.DOWN * 0.35, UiLook.SUN)
	Effects.stars(job, at)


@rpc("authority", "call_local", "reliable")
func _show_daze(by: int, head: Vector3, seconds: float) -> void:
	job.extras.homeowner.model.stagger(seconds)
	job.sounds.play_at("bonk", head, 0.0, 0.1)
	Wobbly.shout(job, "BOINK!", head + Vector3.DOWN * 0.55, UiLook.MINT)
	Effects.stars(job, head + Vector3.UP * 0.15)
	if by == Net.my_id():
		Settings.win_trophy("beaned")


func _bonk_sound() -> String:
	return SoundBox.variant("pan_bonk") if Bat.of_house(job.house_id) == "pan" else "bat_bonk"


@rpc("authority", "call_local", "reliable")
func _show_miss(weavers: Array, is_perfect: bool, at: Vector3) -> void:
	Wobbly.shout(job, "PERFECT!" if is_perfect else "WHIFF!", at, UiLook.MINT)
	if is_perfect:
		job.extras.homeowner.model.spin()
		Effects.stars(job, job.extras.homeowner.global_position + Vector3.UP * 1.9)
	if weavers.has(Net.my_id()):
		Settings.win_trophy("weave")


@rpc("authority", "call_local", "reliable")
func _show_bonk(id: int, head: Vector3, from: Vector3, times: int) -> void:
	job.sounds.play_at(_bonk_sound(), head, 2.0, 0.08)
	Wobbly.shout(job, "BONK!" if times < BONKS else "KNOCKOUT!", head + Vector3.UP * 0.25, UiLook.CORAL)
	Effects.stars(job, head)
	Effects.puff(job, head + Vector3.DOWN * 0.8, 0.5)
	if id == Net.my_id():
		job.player.knock_over((job.player.global_position - from) * Vector3(1, 0, 1))
		if times < BONKS:
			job.extras.hud.say("Ouch! One more like that, and you are done for.")
	elif times < BONKS:
		job.extras.hud.say("%s got %s! One more, and they are done for." % [Net.players.get(id, {}).get("name", "Somebody"), weapon()["it"]])
