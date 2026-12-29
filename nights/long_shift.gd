class_name LongShift
extends NightShift
## One house of a Long Night. Makes the owner grumpier, lets the things from Perks work, and asks what to take along next.

## The same for everybody. LongNight.run is empty once it was paid, this stays for the last page.
var run := LongNight.run

var _desk: RunDesk
var _parrot := Perks.PARROT_REST * 0.6
var _sniff := 4.0
var _radio := 0.0
var _needs_bathroom := false
var _is_leaving := false


func _ready() -> void:
	var owner_info: Dictionary = job.extras.homeowner.info.duplicate()
	var grumpy: int = run["number"] - 1
	owner_info["speed"] *= (1.0 + LongNight.GRUMPY_SPEED * grumpy) * (Perks.DROWSY_SPEED if _have("milk") else 1.0)
	owner_info["spot"] *= (1.0 - LongNight.GRUMPY_EYES * grumpy) * (Perks.DROWSY_EYES if _have("milk") else 1.0)
	job.extras.homeowner.info = owner_info
	job.night.loudness = (Perks.LOUD if _have("espresso") else 1.0) * (Perks.SOFT if _have("slippers") else 1.0)
	job.player.pace = (Perks.FAST if _have("espresso") else 1.0) * (Perks.SLOW if _have("slippers") else 1.0)
	job.slack = Perks.RUBBER if _have("ruler") else 0.0
	job.started.connect(_on_started)


func _have(perk: String) -> bool:
	return run["perks"].has(perk)


func _on_started(_items: Array) -> void:
	job.hud.show_night(run["number"], run["strikes"])
	_needs_bathroom = _have("milk")
	if _have("parrot"):
		job.peeks_left += Perks.MORE_LOOKS
	if _have("sausages"):
		job.extras.treats += Perks.SAUSAGES
	if _have("radio"):
		_radio = Perks.RADIO_SECONDS
		job.night.thunder = maxf(job.night.thunder, _radio)
		job.sounds.start_loop("street_music", -7.0)
		job.extras.hud.say("The radio is on! Nobody hears you for %d seconds." % roundi(_radio))


func _process(delta: float) -> void:
	if job.phase != Job.Phase.WORK:
		if _radio > 0.0:
			_radio = 0.0
			job.sounds.stop_loop("street_music")
		return
	if _radio > 0.0:
		_radio -= delta
		if _radio <= 0.0:
			_stop_radio()
	if Net.is_host() and job.extras.is_active:
		_run_perks(delta)


func _stop_radio() -> void:
	job.sounds.stop_loop("street_music")
	job.extras.hud.say("The radio is out of batteries. Suddenly it is very quiet...")
	job.extras.noise = maxf(job.extras.noise, Perks.RADIO_NOISE)


func _run_perks(delta: float) -> void:
	var extras := job.extras
	var is_asleep := extras.homeowner.state == Homeowner.State.ASLEEP
	if _have("parrot"):
		_parrot -= delta
		if _parrot <= 0.0:
			_parrot = Perks.PARROT_REST * randf_range(0.8, 1.2)
			var perch: Node3D = job.crew.everyone().pick_random()
			_squawk.rpc(randi() % Perks.PARROT_LINES.size(), perch.global_position + Vector3.UP * 1.6)
			extras.add_noise(Perks.PARROT_NOISE, perch.global_position)
	if _have("sausages"):
		_sniff -= delta
		if _sniff <= 0.0:
			_sniff = Perks.SNIFF_REST
			var inside: Array = job.crew.everyone().filter(func(somebody): return HousePlan.is_indoors(job.house_id, somebody.global_position))
			if not inside.is_empty():
				extras.dog.come(inside.pick_random().global_position)
	if _needs_bathroom and is_asleep and job.time_left < job.night_length * 0.7:
		_needs_bathroom = false
		extras.get_up("Bathroom", "%s had too much warm milk. Bathroom trip! Hide!")


@rpc("authority", "call_local", "reliable")
func _squawk(line: int, at: Vector3) -> void:
	job.sounds.play_at("squeak", at, 3.0)
	job.extras.hud.say(Perks.PARROT_LINES[clampi(line, 0, Perks.PARROT_LINES.size() - 1)])


func title() -> String:
	return "House %d of %d" % [run["number"], LongNight.HOUSES]


func is_in_a_hurry() -> bool:
	return true


func pay_factor() -> float:
	return LongNight.pay_factor(run) * job.night.pay()


func money() -> int:
	return run["money"]


func remember(caught: bool) -> void:
	_note.rpc(NightMoments.collect(job, caught))


@rpc("authority", "call_local", "reliable")
func _note(moments: Array) -> void:
	run["moments"].append_array(moments)


func book(results: Array, caught: bool, _stars: Array[bool], xp: int) -> int:
	var pay: int = results.reduce(func(sum, result): return sum + result["pay"], 0)
	if caught:
		pay = floori(pay / 2.0)
	LongNight.book(run, results, caught, pay, xp)
	return pay


func show_page(results: Array, before: Texture2D, after: Texture2D) -> void:
	_desk = RunDesk.new()
	job.hud.show_page(_desk)
	_desk.fill(run, results, before, after)
	job.hud.show_pictures(_desk.pictures)
	_desk.picked.connect(func(perk): _choose.rpc_id(1, perk))
	_desk.done.connect(show_last_page)
	_desk.menu_pressed.connect(func(): Net.quit_to_menu())


# --- what to take along ---

## Friends point at what they would like. The host's word counts.
@rpc("any_peer", "call_local", "reliable")
func _choose(perk: String) -> void:
	if not Net.is_host() or _is_leaving or not Net.players.has(Net.sender()) or LongNight.is_over(run) or not LongNight.offers(run).has(perk):
		return
	if Net.sender() != Net.my_id():
		_show_wish.rpc(perk, Net.sender())
		return
	if _desk == null:
		return
	_is_leaving = true
	_take.rpc(perk)
	await get_tree().create_timer(RunDesk.TAKE_SECONDS).timeout
	var next := run.duplicate(true)
	LongNight.go_on(next, perk)
	Net.start_job(LongNight.job_args(next))


@rpc("authority", "call_local", "reliable")
func _show_wish(perk: String, who: int) -> void:
	if _desk:
		_desk.show_wish(perk, who)


@rpc("authority", "call_local", "reliable")
func _take(perk: String) -> void:
	if _desk:
		_desk.take(perk)


# --- the end ---

func leave_words() -> String:
	return "Call it a night (keep the money)"


func leave() -> void:
	_call_off.rpc()


@rpc("authority", "call_local", "reliable")
func _call_off() -> void:
	if job.phase == Job.Phase.RESULTS:
		return
	job.close_up()
	job.finished.emit([], 0)
	show_last_page()


func show_last_page() -> void:
	_desk = null
	Pointer.play_with(Input.MOUSE_MODE_VISIBLE)
	var page := RunPage.new()
	job.hud.show_page(page)
	page.fill(run, LongNight.settle())
	page.again_pressed.connect(func(): Net.start_job(LongNight.job_args(LongNight.fresh(randi()))))
	page.street_pressed.connect(Net.go_to_street)
	page.menu_pressed.connect(func(): Net.quit_to_menu())
