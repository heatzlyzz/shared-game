class_name Dares
extends Node
## Every night there is one silly thing that nobody has to do. It pays extra. The host decides whether it is done.

enum State { OPEN, DONE, FAILED }

## "keep" dares hold until the end, the others are done at once.
const ALL := {
	"dance": {"line": "Dance beside the sleeping %s", "pay": 40},
	"throw": {"line": "Throw something right onto its spot", "pay": 60},
	"dark": {"line": "Finish with all flashlights off", "pay": 40, "keep": true},
	"early": {"line": "Everything back with half a minute left", "pay": 50, "keep": true},
	"tidy": {"line": "Knock nothing over all night", "pay": 30, "keep": true},
	"hush": {"line": "Keep the noise under half", "pay": 40, "keep": true},
	"window": {"line": "Climb in with something in your hands", "pay": 30},
	"whistle": {"line": "Whistle right beside %s", "pay": 40},
	"hide": {"line": "Hide for 12 seconds in one go", "pay": 30},
	"drop": {"line": "Never drop anything hard", "pay": 30, "keep": true},
}
const NEAR_BED := 3.2
const DANCE_SECONDS := 3.0
const HIDE_SECONDS := 12.0
const DARK_GRACE := 12.0
const EARLY_SECONDS := 30.0
const FLIGHT := 1.5

var job: Job
var id := ""
var state := State.OPEN
var note: DareNote

var _count := {}
var _age := 0.0
## Item number -> where it was thrown from.
var _flying := {}
var _climbed_with := false


## "" for a night without one.
static func pick(night_seed: int, round_number: int) -> String:
	if round_number < 2 or Net.job_args.has("run") or Net.job_args.has("daily") or Modes.now() == "relaxed":
		return ""
	var able := ALL.keys().filter(func(dare): return (dare != "early" or Modes.now() != "rush") and (dare != "dark" or Modes.now() != "fright"))
	return able[posmod(hash([night_seed, "dare"]), able.size())]


static func words(dare: String, house: String) -> String:
	var line: String = ALL[dare]["line"]
	return line % Houses.ALL[house]["grandpa"] if line.contains("%s") else line


func _ready() -> void:
	id = pick(job.night_seed(), job.round_number())
	if id == "":
		set_physics_process(false)
		return
	note = DareNote.new(words(id, job.house_id), reward())
	add_child(note)


func reward() -> int:
	return roundi(ALL[id]["pay"] * Houses.ALL[job.house_id]["pay"]) if id != "" else 0


## What it adds to the pay.
func pay() -> int:
	return reward() if state == State.DONE else 0


func _physics_process(delta: float) -> void:
	note.visible = job.phase == Job.Phase.WORK and not job.hud.is_photo_visible() and not job.pc.is_open and not job.pause.is_open
	if job.phase != Job.Phase.WORK or state != State.OPEN:
		return
	_age += delta
	if id == "window":
		_watch_window()
	if Net.is_host() and job.extras.is_active:
		_judge(delta)


func _judge(delta: float) -> void:
	match id:
		"dance":
			var bed := job.extras.homeowner.bedroom
			_count_up(func(somebody): return somebody.emote == "dance" and somebody.global_position.distance_to(bed) < NEAR_BED and job.extras.homeowner.state == Homeowner.State.ASLEEP, delta, DANCE_SECONDS)
		"hide":
			_count_up(func(somebody): return somebody.is_hidden, delta, HIDE_SECONDS)
		"dark":
			if _age > DARK_GRACE and job.crew.everyone().any(func(somebody): return somebody.is_light_on()):
				_settle.rpc(State.FAILED)
		"hush":
			if job.extras.noise >= Extras.MAX_NOISE / 2.0:
				_settle.rpc(State.FAILED)
		"tidy":
			if job.tools.knocks.count.values().any(func(times): return times > 0):
				_settle.rpc(State.FAILED)
		"drop":
			if Net.players.keys().any(func(peer): return job.story.note(peer)["drops"] > 0):
				_settle.rpc(State.FAILED)
		"throw":
			for index: int in _flying.keys():
				var item := job.items[index]
				if job.holders().has(index):
					_flying.erase(index)
				elif item.linear_velocity.length() < 0.1:
					if item.global_position.distance_to(_flying[index]) > FLIGHT and job.counted_off(item) <= Job.HOME_DISTANCE:
						_settle.rpc(State.DONE)
					_flying.erase(index)


## Host only. Somebody threw this.
func was_thrown(index: int) -> void:
	if id == "throw":
		await get_tree().create_timer(0.3).timeout
		_flying[index] = _flying.get(index, job.items[index].global_position)


## Host only.
func was_whistled(at: Vector3) -> void:
	if id == "whistle" and state == State.OPEN and job.extras.homeowner.state == Homeowner.State.ASLEEP and at.distance_to(job.extras.homeowner.bedroom) < NEAR_BED:
		_settle.rpc(State.DONE)


func _count_up(does: Callable, delta: float, seconds: float) -> void:
	for somebody in job.crew.everyone():
		_count[somebody] = _count.get(somebody, 0.0) + delta if does.call(somebody) else 0.0
		if _count[somebody] >= seconds:
			_settle.rpc(State.DONE)
			return


## Every player watches their own climbing.
func _watch_window() -> void:
	if job.player.is_climbing:
		_climbed_with = job.player.held_item != null
	elif _climbed_with:
		_climbed_with = false
		if HousePlan.is_indoors(job.house_id, job.player.global_position):
			_ask_done.rpc_id(1)


@rpc("any_peer", "call_local", "reliable")
func _ask_done() -> void:
	if Net.is_host() and id == "window" and state == State.OPEN and job.phase == Job.Phase.WORK:
		_settle.rpc(State.DONE)


## Host only, just before the end: what had to hold all night did.
func close(caught: bool, distances: PackedFloat32Array) -> void:
	if id == "" or state != State.OPEN or not ALL[id].has("keep"):
		return
	var is_all_back := Array(distances).all(func(off): return off <= Job.CLOSE_DISTANCE)
	# Doing nothing is not a dare.
	var is_done := not caught and is_all_back and (id != "early" or job.time_left >= EARLY_SECONDS)
	_settle.rpc(State.DONE if is_done else State.FAILED)


@rpc("authority", "call_local", "reliable")
func _settle(now: State) -> void:
	if state != State.OPEN:
		return
	state = now
	note.stamp(now == State.DONE)
	job.sounds.play("perfect" if now == State.DONE else "locked", -5.0)
	if now == State.DONE:
		Career.records["dares"] = int(Career.records.get("dares", 0)) + 1
		if Career.records["dares"] >= 10:
			Settings.win_trophy("dares")


## The note under the looks: open for a while, then only a small tab.
class DareNote extends CanvasLayer:
	const OPEN_SECONDS := 11.0

	var _panel := PanelContainer.new()
	var _words := UiLook.ink_label("", 15, UiLook.INK, false)
	var _title := UiLook.ink_label("", 15, UiLook.PLUM)
	var _left := OPEN_SECONDS

	func _init(line: String, reward: int) -> void:
		layer = 1
		var paper := UiLook.paper("note")
		paper.tape = ["top"]
		paper.content_margin_left = 14
		paper.content_margin_right = 14
		paper.content_margin_top = 9
		paper.content_margin_bottom = 9
		_panel.add_theme_stylebox_override("panel", paper)
		_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panel.rotation_degrees = 1.2
		add_child(_panel)
		var lines := VBoxContainer.new()
		lines.add_theme_constant_override("separation", 0)
		_panel.add_child(lines)
		_title.text = "Dare: +$%d" % reward
		_words.text = line
		_words.custom_minimum_size.x = 168
		_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lines.add_child(_title)
		lines.add_child(_words)

	func _ready() -> void:
		_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		_panel.offset_right = -18
		_panel.offset_left = -18
		_panel.offset_top = 108

	func _process(delta: float) -> void:
		if visible:
			_left -= delta
		if _words.visible != (_left > 0.0):
			_words.visible = _left > 0.0
			_panel.reset_size()

	func stamp(is_done: bool) -> void:
		_left = 6.0
		var mark := InkStamp.new("DONE" if is_done else "FAILED", UiLook.LEAF if is_done else UiLook.BLOOD, 20, -0.12)
		_title.text = "Dare: " + ("done!" if is_done else "failed")
		_title.modulate = Color.WHITE
		add_child(mark)
		_words.show()
		mark.position = _panel.position + Vector2(_panel.size.x / 2.0, 52) - mark.size / 2.0
		mark.slam()
		var tween := mark.create_tween()
		tween.tween_interval(5.0)
		tween.tween_property(mark, "modulate:a", 0.0, 0.4)
