class_name Replay
extends Movie
## "Caught on camera": the funniest moment of the night again, as footage from a camera that nobody had noticed.

const INTRO := 0.35
const BEFORE := 1.75
const SLOW_FROM := 0.22
const SLOW_TO_FLY := 0.45
const SLOW_TO := 0.55
const SLOW := 0.3
const HOLD := 1.15
const AFTER := 1.2
const ASIDE := 1.7
const WIDEST := 66.0
const CLOSEST := 34.0
const SOUNDS := {"bonk": "bonk", "fall": "bump_hard", "wake": "alert", "sleepwalker": "alert", "seen": "alert", "caught": "alert", "hit": "bonk", "throw": "bump_hard", "drop": "bump_hard", "bark": "dog_bark", "steal": "dog_happy", "call": "phone", "close": "slipper_step"}
const SHOUTS := {"bonk": "BONK!", "fall": "CRASH!", "hit": "OOF!", "bark": "WOOF!", "steal": "MINE!", "call": "RIIING!", "wake": "HUH?", "sleepwalker": "HUH?!", "caught": "GOTCHA!", "throw": "WHEEE!", "seen": "!!", "drop": "OOPS!", "close": "shhh"}
## How far a head turns, and the height of a head from the floor.
const NECK := 1.2
const HEAD := 1.24
const REEL := 0.42
## Where the head of somebody sitting up in bed is.
const SITS := Vector3(-0.38, 1.55, 0.12)
## Half of what the picture shows around something small or somebody, in meters.
const SMALL := 1.25
const PERSON := 1.6

var job: Job
var tape: NightTape

var _pick := {}
var _crew := {}
var _owner: HomeownerModel
var _dog: DogModel
var _items: Array[MeshInstance3D] = []
var _held: Array[float] = []
## Numbers of the furniture and lights that have to go back to how they are now.
var _borrowed: Array[int] = []
var _walked := Vector2.ZERO
var _now := 0.0
var _was := -1.0
var _infrared := OmniLight3D.new()
var _stage := Node3D.new()
var _footage := ColorRect.new()
var _frame := EvidenceFrame.new()
var _place := UiLook.label(19)
var _clock := UiLook.label(19)
var _record := UiLook.label(19, UiLook.CORAL)
var _title := PanelContainer.new()
var _caption := Label.new()
var _stamp: InkStamp
var _slip := 0.0
var _is_slow := false
var _is_aside := false
## How long before the moment it slows down.
var _early := SLOW_FROM


## Plays the replay of this night, if there was anything to laugh at.
static func show_best(of: Job) -> void:
	if of.tape == null or of.tape.pick.is_empty():
		return
	var replay := Replay.new()
	replay.job = of
	replay.tape = of.tape
	of.add_child(replay)
	await replay.play()
	replay.queue_free()


func play() -> void:
	_pick = tape.pick
	_build_screen()
	_build_actors()
	_hide_real_ones(true)
	begin()
	job.sounds.play("camera_switch")
	var at: float = _pick["at"]
	var from := maxf(at - BEFORE, tape.first_clock())
	if _pick["item"] >= 0:
		_early = SLOW_TO_FLY
	_use_camera(_pick["camera"])
	_show(from, 0.0)
	await _run(from, from, INTRO)
	await _run(from, at - _early, at - _early - from)
	_is_slow = true
	var slow_end := minf(at + SLOW_TO, tape.clock)
	await _run(at - _early, slow_end, (SLOW_TO + SLOW_FROM) / SLOW)
	if not is_skipped:
		job.sounds.play("camera_shutter")
		_stamp.slam()
	await _run(slow_end, slow_end, HOLD)
	_is_slow = false
	if _pick.has("aside"):
		await _look_aside()
	else:
		await _run(slow_end, minf(slow_end + AFTER, tape.clock), AFTER)
	_black.modulate.a = 1.0
	await get_tree().process_frame
	_put_back()
	_hide_real_ones(false)
	end()


## The other camera: whoever heard it.
func _look_aside() -> void:
	if is_skipped:
		return
	var aside: Dictionary = _pick["aside"]
	_is_aside = true
	_frame.drawing = ""
	_stamp.hide()
	_caption.text = aside["caption"]
	var spot: Dictionary = aside["camera"]
	_use_camera(spot, clampf(rad_to_deg(2.0 * atan(PERSON / spot["from"].distance_to(spot["to"]))), 28.0, 50.0))
	job.sounds.play("camera_switch")
	job.sounds.play(job.extras.homeowner.voice("surprised"), -3.0)
	await _run(aside["at"] - 0.15, minf(aside["at"] + ASIDE, tape.clock), ASIDE)


## Plays the tape from one moment to another in so many seconds.
func _run(from: float, to: float, seconds: float) -> void:
	var passed := 0.0
	while not is_skipped and passed < seconds:
		await _next_frame()
		var delta := get_process_delta_time()
		passed += delta
		_show(lerpf(from, to, clampf(passed / seconds, 0.0, 1.0)), delta)


func _process(delta: float) -> void:
	super(delta)
	for bar in _bars:
		bar.hide()
	var screen := get_viewport().get_visible_rect().size
	_hint.position = Vector2(screen.x - _hint.size.x - 26.0, screen.y - EvidenceFrame.FOOT / 2.0 - _hint.size.y / 2.0)
	_slip = move_toward(_slip, 0.0, delta * 3.2)
	var material_ := _footage.material as ShaderMaterial
	material_.set_shader_parameter("slip", _slip)
	material_.set_shader_parameter("tick", floorf(_time * 14.0) / 14.0)
	var left: float = maxf(0.0, _pick["left"] + _pick["at"] - _now)
	var seconds := 6 * 3600 - left
	var date: Dictionary = _pick["date"]
	_clock.text = "%02d-%02d-%d   %02d:%02d:%02d.%02d" % [date["day"], date["month"], date["year"], int(seconds / 3600.0), int(seconds / 60.0) % 60, int(seconds) % 60, int(fmod(seconds, 1.0) * 100.0)]
	_record.text = "SLOW" if _is_slow else ("REC" if fmod(_time, 1.0) < 0.6 else "")


# --- the picture ---

func _show(at: float, delta: float) -> void:
	_now = at
	var moment := tape.read(at)
	var passed := clampf(at - _was, 0.0, 0.2) if _was >= 0.0 else 0.0
	_was = at
	_show_things(at)
	_show_crew(moment, at, passed)
	_show_owner(moment["owner"], at, passed)
	_show_dog(moment["dog"], passed)
	_show_items(moment, delta)
	var star: float = _pick["at"]
	if at >= star and at - passed < star and passed > 0.0:
		job.sounds.play(SOUNDS[_pick["kind"]], -2.0)
		if _pick["kind"] in ["bonk", "fall", "hit", "sleepwalker"]:
			Effects.stars(_stage, _target() + Vector3.UP * 0.2)
	_aim(at, delta)


func _show_crew(moment: Dictionary, at: float, passed: float) -> void:
	var crew: Dictionary = moment["crew"]
	for id: int in _crew:
		var burglar: Avatar = _crew[id]
		burglar.visible = crew.has(id) and not crew[id]["flags"] & NightTape.HIDES
		if not crew.has(id):
			continue
		var info: Dictionary = crew[id]
		var went: float = Vector2(info["place"].x - burglar.global_position.x, info["place"].z - burglar.global_position.z).length()
		burglar.global_position = info["place"]
		burglar.rotation.y = info["turn"] + PI
		var is_star: bool = id == _pick["who"] and at > _pick["at"] - 0.05
		burglar.gesture = "scared" if is_star and not info["flags"] & NightTape.HOLDS else ""
		burglar.face.mood = "scared" if is_star else "sly"
		burglar.face.target = burglar.global_position + Vector3.UP * 1.3 + Basis.from_euler(Vector3(info["nod"], info["turn"], 0.0)) * Vector3.FORWARD * 3.0
		# In the end they notice what is hanging there.
		if is_star and at > _pick["at"] + 0.25:
			var to_camera := camera.global_position - burglar.global_position
			if absf(angle_difference(burglar.rotation.y, atan2(to_camera.x, to_camera.z))) < NECK:
				burglar.face.target = camera.global_position
		if "emotes" in burglar:
			burglar.get("emotes").goal = info["emote"]
		burglar.rotation.x = -REEL * _reel(at) if is_star else 0.0
		if passed > 0.0:
			burglar.animate(passed, went / passed if went < NightTape.JUMP else 0.0, bool(info["flags"] & NightTape.SNEAKS), bool(info["flags"] & NightTape.HOLDS))
		var light: SpotLight3D = burglar.get_meta("light")
		light.visible = burglar.visible and bool(info["flags"] & NightTape.SHINES)
		light.global_transform = Transform3D(Basis.from_euler(Vector3(info["nod"], info["turn"], 0.0)), info["place"] + Vector3.UP * (0.55 if info["flags"] & NightTape.SNEAKS else 1.4))


## Rocks backward after a bonk, and comes back too far.
func _reel(at: float) -> float:
	var since: float = at - _pick["at"]
	return sin(minf(since * 8.0, TAU)) * exp(-since * 3.0) if since > 0.0 and _pick["kind"] in ["bonk", "fall"] else 0.0


func _show_owner(info: Dictionary, at: float, passed: float) -> void:
	var state: int = info["state"]
	_owner.visible = state in [Homeowner.State.SEARCHING, Homeowner.State.LEAVING, Homeowner.State.SLEEPWALKING, Homeowner.State.CHASING, Homeowner.State.ANSWERING, Homeowner.State.ON_PHONE]
	job.extras._sleeper.follow(state, 0.0, passed)
	if not _owner.visible:
		return
	_walked.x += minf(0.3, _owner.global_position.distance_to(info["place"]))
	_owner.global_position = info["place"]
	_owner.rotation.y = info["turn"]
	var is_cross: bool = info["sure"] > 0.0 or state == Homeowner.State.CHASING
	_owner.bat.visible = state not in [Homeowner.State.SLEEPWALKING, Homeowner.State.ON_PHONE]
	_owner.fury = 1.0 if state == Homeowner.State.CHASING else 0.0
	_owner.face.mood = "angry" if is_cross else ("sleepy" if state == Homeowner.State.LEAVING else "calm")
	_owner.face.target = _crew[_pick["who"]].global_position + Vector3.UP * 1.3 if is_cross and _crew.has(_pick["who"]) else Vector3.INF
	_owner.anger = 1.0 if info["sure"] > 0.35 or _pick["kind"] == "caught" and at > _pick["at"] - 0.3 else 0.0
	if passed > 0.0:
		_owner.animate(passed, _walked.x, true)
		_owner.dream(state == Homeowner.State.SLEEPWALKING, passed)
		_owner.phone(state == Homeowner.State.ON_PHONE, passed)


func _show_dog(info: Dictionary, passed: float) -> void:
	_walked.y += minf(0.3, _dog.global_position.distance_to(info["place"]))
	_dog.global_position = info["place"]
	_dog.rotation.y = info["turn"]
	var state: int = info["state"]
	_dog.face.mood = {Dog.State.NAPPING: "asleep", Dog.State.GROWLING: "angry", Dog.State.HAPPY: "happy", Dog.State.PLAYING: "happy"}.get(state, "calm")
	if passed > 0.0:
		_dog.animate(passed, _walked.y, true, state == Dog.State.NAPPING, 16.0 if state in [Dog.State.HAPPY, Dog.State.PLAYING] else 0.0, state == Dog.State.GROWLING)


## On the tape things float in front of somebody's eyes. Here they lie in the hands.
func _show_items(moment: Dictionary, delta: float) -> void:
	var crew: Dictionary = moment["crew"]
	var places: Array[Transform3D] = moment["items"]
	var holders := {}
	for id: int in crew:
		if not crew[id]["flags"] & NightTape.HOLDS or not _crew.has(id):
			continue
		var eyes: float = RemotePlayer.CROUCH_EYES if crew[id]["flags"] & NightTape.SNEAKS else RemotePlayer.STAND_EYES
		var hands: Vector3 = crew[id]["place"] + Vector3.UP * eyes + Basis.from_euler(Vector3(crew[id]["nod"], crew[id]["turn"], 0.0)) * RemotePlayer.HOLD_OFFSET
		var nearest := -1
		for i in places.size():
			if places[i].origin.distance_to(hands) < (places[nearest].origin.distance_to(hands) if nearest >= 0 else 1.1):
				nearest = i
		if nearest >= 0:
			holders[nearest] = id
	for i in places.size():
		_held[i] = move_toward(_held[i], 1.0 if holders.has(i) else 0.0, delta * 9.0) if delta > 0.0 else float(holders.has(i))
		if holders.has(i):
			_items[i].set_meta("holder", holders[i])
		var at := places[i]
		if _held[i] > 0.0:
			var burglar: Avatar = _crew[_items[i].get_meta("holder")]
			var size: Vector3 = ItemKinds.ALL[job.items[i].kind]["size"]
			var hands := Transform3D(Basis(Vector3.UP, burglar.rotation.y), burglar.hands_position() + burglar.global_basis.z.normalized() * size.z * 0.3 - Vector3.UP * size.y * 0.35)
			at = at.interpolate_with(hands, _held[i])
		_items[i].global_transform = at


## Lights and furniture as they were at that moment.
func _show_things(at: float) -> void:
	for index in _borrowed:
		var state := tape.state_of(index, at)
		_pose(job.tools.things[index], state[0], at - state[1], state[2])


func _pose(thing: Usable, state: int, since: float, before: int) -> void:
	if thing is Wobbly:
		if thing._move:
			thing._move.kill()
		if thing.is_painting:
			var goal := 0.0 if state == 0 else (Wobbly.CROOKED if state % 2 == 1 else -Wobbly.CROOKED)
			thing._hang(Tween.interpolate_value(0.0, goal, clampf(since, 0.0, 0.7), 0.7, Tween.TRANS_ELASTIC, Tween.EASE_OUT) if since < 0.7 and state != 0 else goal)
		elif state > 0:
			thing._lean(Wobbly.way_of(state - 1), Tween.interpolate_value(0.0, PI / 2.0, clampf(since, 0.0, Wobbly.FALL_SECONDS), Wobbly.FALL_SECONDS, Tween.TRANS_BOUNCE, Tween.EASE_OUT))
		else:
			thing._lean(Wobbly.way_of(maxi(0, before - 1)), PI / 2.0 * (1.0 - clampf(since / 0.4, 0.0, 1.0)) if before > 0 else 0.0)
	elif thing is LightSwitch and thing.state != state:
		thing.set_state(state)


func _put_back() -> void:
	for index in _borrowed:
		var state := tape.state_of(index, tape.clock)
		_pose(job.tools.things[index], state[0], 100.0, 0)
	_stage.queue_free()


# --- the camera ---

func _use_camera(spot: Dictionary, fov := 0.0) -> void:
	_slip = 1.0
	_place.text = spot["name"]
	camera.near = 0.04
	camera.look_at_from_position(spot["from"], spot["to"])
	camera.fov = fov if fov > 0.0 else _fov_for(spot)
	camera.set_meta("fov", camera.fov)
	camera.set_meta("to", spot["to"])
	_infrared.global_position = spot["from"]


## Wide enough for the way they came and where they went.
func _fov_for(spot: Dictionary) -> float:
	var widest := 0.0
	var way: Vector3 = (spot["to"] - spot["from"]).normalized()
	for off: float in [-1.2, -0.6, 0.0, 0.6, 1.2]:
		var crew: Dictionary = tape.read(minf(_pick["at"] + off, tape.clock))["crew"]
		if crew.has(_pick["who"]):
			for high: float in [0.0, 1.5]:
				widest = maxf(widest, way.angle_to(crew[_pick["who"]]["place"] + Vector3.UP * high - spot["from"]))
	return clampf(rad_to_deg(widest) * 2.0 + 14.0, 44.0, WIDEST)


## Hangs still, and zooms in on what matters while it goes slowly.
func _aim(at: float, delta: float) -> void:
	if _is_aside:
		return
	var target := _target()
	var slow := clampf((at - _pick["at"] + _early) / 0.5, 0.0, 1.0) if _is_slow or at > _pick["at"] else 0.0
	var smooth := smoothstep(0.0, 1.0, slow)
	var to: Vector3 = camera.get_meta("to")
	var around := SMALL if _pick["item"] >= 0 else PERSON
	var middle := target
	if _pick["kind"] == "fall":
		# What fell belongs in the picture too.
		var thing: Vector3 = _pick["place"] + Vector3.UP * 0.4
		middle = target.lerp(thing, 0.4)
		around += minf(1.2, target.distance_to(thing) * 0.35)
	camera.look_at(to.lerp(middle, 0.75 * smooth))
	var close: float = maxf(CLOSEST, camera.get_meta("fov") * 0.68)
	# From across a big room it needs a closer look.
	close = clampf(rad_to_deg(2.0 * atan(around / camera.global_position.distance_to(target))), 25.0, close)
	camera.fov = lerpf(camera.get_meta("fov"), close, smooth)
	if at < _pick["at"] + 0.1 and _frame.drawing == "":
		return
	if _frame.drawing == "":
		_frame.drawing = "arrow" if _pick["kind"] in ["close", "throw", "drop"] else "circle"
		_frame.word = SHOUTS[_pick["kind"]]
		_write_caption()
	_frame.drawn = move_toward(_frame.drawn, 1.0, delta * 2.1)
	if camera.is_position_behind(target):
		return
	_frame.spot = camera.unproject_position(target)
	var side := camera.unproject_position(target + camera.global_basis.x * 0.42)
	_frame.radius = clampf(side.distance_to(_frame.spot), 46.0, get_viewport().get_visible_rect().size.y * 0.24)


## What the marker goes around.
func _target() -> Vector3:
	var kind: String = _pick["kind"]
	if _pick["item"] >= 0:
		return _items[_pick["item"]].global_position + Vector3.UP * 0.1
	if kind == "wake":
		var up := smoothstep(0.0, 0.7, _now - _pick["at"])
		return _pick["place"].lerp(job.extras._sleeper.bed.global_transform * SITS, up)
	if kind == "close":
		return _pick["place"] + Vector3.UP * 0.6
	if kind in ["bark", "steal"]:
		return _dog.global_position + Vector3.UP * 0.35
	if kind in ["sleepwalker", "call"]:
		return _owner.global_position + Vector3.UP * 1.4
	var burglar: Avatar = _crew.get(_pick["who"])
	if burglar == null:
		return _pick["place"]
	var is_low: bool = tape.read(_now)["crew"].get(_pick["who"], {"flags": 0})["flags"] & NightTape.SNEAKS
	return burglar.global_position + burglar.global_basis.y * (HEAD - (0.35 if is_low else 0.0))


func _write_caption() -> void:
	_caption.text = _pick["caption"]
	_caption.visible_ratio = 0.0
	create_tween().tween_property(_caption, "visible_ratio", 1.0, 0.7)


# --- setting up ---

func _build_screen() -> void:
	_footage.material = ShaderMaterial.new()
	_footage.material.shader = preload("res://movies/replay/footage.gdshader")
	_footage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_footage)
	_footage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_frame)
	for info: Array in [[_place, 0.0, 0.0, Vector2(38, 30)], [_record, 1.0, 0.0, Vector2(-104, 30)], [_clock, 0.0, 1.0, Vector2(38, -EvidenceFrame.FOOT - 42)]]:
		add_child(info[0])
		_pin(info[0], info[1], info[2], info[3])
	_place.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_title.add_theme_stylebox_override("panel", UiLook.sign_paper())
	_title.add_child(UiLook.ink_label("Caught on camera", 24, UiLook.BLOOD))
	_title.rotation = -0.02
	add_child(_title)
	_title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_title.position.y = 8.0
	_caption.add_theme_font_override("font", UiLook.handwriting())
	_caption.add_theme_font_size_override("font_size", 30)
	_caption.add_theme_color_override("font_color", UiLook.INK)
	_caption.add_theme_constant_override("outline_size", 0)
	_caption.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption.clip_text = false
	add_child(_caption)
	_caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_caption.offset_left = 40.0
	_caption.offset_right = -150.0
	_caption.offset_top = -EvidenceFrame.FOOT
	_stamp = InkStamp.new("EVIDENCE No. %d" % _pick["number"], UiLook.BLOOD, 26, 0.12)
	_stamp.hide()
	add_child(_stamp)
	_pin(_stamp, 1.0, 1.0, Vector2(-_stamp.size.x - 44.0, -EvidenceFrame.FOOT - _stamp.size.y - 34.0))
	_hint.on_paper = true
	_hint.text = ""
	_hint.text = "[Enter] skip"
	move_child(_hint, -1)
	move_child(_black, -1)


## Hangs something this far from a corner of the screen.
func _pin(what: Control, right: float, bottom: float, step: Vector2) -> void:
	var room := what.size
	what.anchor_left = right
	what.anchor_right = right
	what.anchor_top = bottom
	what.anchor_bottom = bottom
	what.offset_left = step.x
	what.offset_top = step.y
	what.offset_right = step.x + room.x
	what.offset_bottom = step.y + room.y


func _build_actors() -> void:
	job.add_child(_stage)
	for id: int in tape._people:
		var burglar := Avatar.new()
		burglar.set_look(tape.person(id)["look"])
		_stage.add_child(burglar)
		var light := SpotLight3D.new()
		light.light_color = Color(1, 0.95, 0.82)
		light.light_energy = 3.0
		light.spot_range = 11.0
		light.spot_angle = 32.0
		_stage.add_child(light)
		burglar.set_meta("light", light)
		_crew[id] = burglar
	var info := job.extras.homeowner.info
	_owner = HomeownerModel.new(info["pajamas"], Homeowner.VIEW_ANGLE, info.get("who", "grandpa"))
	_owner.bat.become(Bat.of_info(info))
	_dog = DogModel.new(info["fur"])
	_stage.add_child(_owner)
	_stage.add_child(_dog)
	for item in job.items:
		var copy := MeshInstance3D.new()
		copy.mesh = (item.get_node("Model") as MeshInstance3D).mesh
		_stage.add_child(copy)
		_items.append(copy)
		_held.append(0.0)
	_infrared.light_color = Color(0.92, 0.95, 1.0)
	_infrared.light_energy = 0.46
	_infrared.omni_range = 11.0
	_infrared.omni_attenuation = 0.5
	_infrared.light_specular = 0.0
	_stage.add_child(_infrared)
	for node in _stage.find_children("*", "Node3D", true, false):
		node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var from := maxf(_pick["at"] - BEFORE, tape.first_clock())
	for index in tape.changed_since(from):
		if job.tools.things[index] is Wobbly or job.tools.things[index] is LightSwitch:
			_borrowed.append(index)


## Everybody who is really there steps out of the picture for a moment.
func _hide_real_ones(is_hidden: bool) -> void:
	for somebody: Node3D in job.crew.everyone() + ([] if is_hidden else job.crew._friends.values()):
		somebody.visible = not is_hidden
		if somebody is RemotePlayer:
			somebody.set_physics_process(not is_hidden)
	for item in job.items:
		item.visible = not is_hidden
	job.extras.dog.visible = not is_hidden
	# Otherwise it keeps putting the owner in bed, or out of it.
	job.extras.set_process(not is_hidden)
	if is_hidden:
		set_meta("owner_was", job.extras.homeowner.visible)
		job.extras.homeowner.hide()
	else:
		job.extras.homeowner.visible = get_meta("owner_was")
