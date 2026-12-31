class_name Gadget
extends Usable
## House things to mess with: flush, wash, wind, snack, play and watch. They are loud, and all of them are good for something.
## The host counts how often each was used ("state"), and everybody shows the same.

## Kind -> model file, how loud it is, seconds before it works again, and whether one in a house is enough.
const KINDS := {
	"toilet": {"noise": 20.0, "rest": 6.0},
	"washer": {"noise": 6.0, "rest": 0.5},
	"grandfather_clock": {"noise": 18.0, "rest": 0.0, "is_only": true},
	"fridge": {"noise": 2.0, "rest": 1.0, "is_only": true},
	"piano": {"noise": 8.0, "rest": 0.14, "is_only": true},
	"harp": {"noise": 12.0, "rest": 1.5},
	"tv": {"noise": 8.0, "rest": 0.6},
	"jack_box": {"noise": 13.0, "rest": 1.5},
	"periscope": {"noise": 3.0, "rest": 2.5, "is_only": true},
	"sonar_console": {"noise": 3.0, "rest": 0.0, "is_only": true},
}
## An old lullaby that everybody knows, as steps up from C.
const TUNE := [0, 0, 7, 7, 9, 9, 7, 5, 5, 4, 4, 2, 2, 0]
const TIP := 25
## A note played while sneaking.
const SOFT := 0.45
const WOUND_BACK := 20.0
const WASH_SECONDS := 28.0
## So close to a running washer, nobody hears feet.
const COVER_DISTANCE := 8.0
const COVER := 0.15
const PIZZA_SECONDS := 12.0
const BURP_AFTER := 4.5
const BURP_NOISE := 9.0
const PIZZA_LINES := ["Cold pizza! You feel FAST.", "Breakfast of champions. Run!", "That was somebody's leftover. Not any more."]
const SHOW_SECONDS := 9.0
const SHOW_LINES := ["Ooh. The fishing channel.", "Biiig one. Reel it in, Doug!", "Heh. Got away again.", "I have seen this one. Four times."]
const WASH_LINES := ["Laundry? At THIS hour?!", "Who washes one sock?!", "This machine runs on MY money!"]

var kind := ""
var furniture: Node3D
var job: Job
## Where somebody stands who works on it.
var stand := Vector3.ZERO

var _rest := 0.0
var _runs := 0.0
var _beat := 0.0
var _model: Node3D
var _base: Transform3D
var _light: OmniLight3D
var _show: ShaderMaterial
var _jiggle: Tween
## Burglars who had their pizza (host), and whether the one at this computer had it.
var _fed := {}
var _am_full := false


static func kind_of(node: Node) -> String:
	var id := node.scene_file_path.get_file().get_basename()
	return id if KINDS.has(id) and node is StaticBody3D else ""


func setup(node: Node3D, for_job: Job) -> void:
	furniture = node
	job = for_job
	kind = kind_of(node)
	_model = node.get_node("Model")
	_base = _model.transform
	var shape: CollisionShape3D = node.find_children("*", "CollisionShape3D", true, false)[0]
	var deep: float = shape.position.z + (shape.shape.size.z / 2.0 if shape.shape is BoxShape3D else 0.25)
	global_position = node.to_global(Vector3(0, 1.0 if kind != "tv" else 0.4, deep))
	stand = node.to_global(Vector3(0, 0, deep + (1.5 if kind == "tv" else 0.5)))
	stand.y = global_position.y - 0.9
	if kind == "tv":
		_light = OmniLight3D.new()
		_light.light_color = Color("7fb4ff")
		_light.omni_range = 4.0
		_light.light_energy = 0.0
		_light.visible = false
		add_child(_light)
		_light.global_position = node.to_global(Vector3(0, 0.45, deep + 0.35))


## A running thing calls the owner over when he is up.
func is_on() -> bool:
	return kind in ["washer", "tv"] and state % 2 == 1


## Not while it is still busy, and some things only once a night.
func is_ready() -> bool:
	return _rest <= 0.0 and not (kind in ["grandfather_clock", "sonar_console"] and state > 0)


func prompt(_player: Player) -> String:
	match kind:
		"toilet":
			return "[E] flush" if is_ready() else "Glug, glug, glug..."
		"washer":
			return "[E] stop the washer" if is_on() else "[E] start the washer (it hides your footsteps)"
		"grandfather_clock":
			return "[E] wind the clock back: +%d seconds, one BONG" % WOUND_BACK if state == 0 else ""
		"fridge":
			return "You are full of pizza." if _am_full else "[E] eat the cold pizza"
		"piano":
			var left := TUNE.size() - state
			return "[E] play a note (sneak to play softly)" if left == TUNE.size() or left <= 0 else "[E] next note: %d to go" % left
		"harp":
			return "[E] strum"
		"tv":
			return "[E] TV %s" % ("off" if is_on() else "on")
		"jack_box":
			return "[E] turn the crank"
		"periscope":
			return "[E] look for Grandpa" if is_ready() else ""
		"sonar_console":
			return "[E] pour tea into the sonar (it stays quiet for %d seconds)" % Sonar.TEA_SECONDS if state == 0 else "That was good tea."
	return ""


func can_use(_player: Player) -> bool:
	return is_ready() and not (kind == "fridge" and _am_full)


func noise(is_sneaking: bool) -> float:
	if is_on():
		return 1.0
	return KINDS[kind]["noise"] * (SOFT if is_sneaking and kind in ["piano", "harp"] else 1.0)


func wanted_state(player_id: int) -> int:
	if kind == "fridge" and _fed.has(player_id):
		return -1
	return state + 1


func used_by(player: Player) -> void:
	if kind == "fridge" and not _am_full:
		_am_full = true
		player.sugar = PIZZA_SECONDS
		job.extras.hud.say(PIZZA_LINES.pick_random())
	elif kind == "periscope":
		job.extras.hud.say(_sighting())


## Host only, right after somebody used it.
func was_used(player_id: int) -> void:
	if kind != "fridge" or _fed.has(player_id):
		return
	_fed[player_id] = true
	await get_tree().create_timer(BURP_AFTER).timeout
	var somebody := job.crew.find(player_id)
	if somebody and job.phase == Job.Phase.WORK:
		job.play_for_all("burp", somebody.global_position + Vector3.UP * 1.4, 2.0)
		job.extras.add_noise(BURP_NOISE, somebody.global_position)


func set_state(value: int) -> void:
	var was_on := is_on()
	super(value)
	_rest = KINDS[kind]["rest"]
	match kind:
		"toilet":
			_play("flush")
			_shake(0.02, 1.6)
			job.extras.hud.say(["Fwooosh. Very sneaky.", "At least you flushed.", "Somewhere, a pipe sings."].pick_random())
		"washer":
			_runs = WASH_SECONDS if is_on() else 0.0
			_beat = 0.0
			_play("switch")
		"grandfather_clock":
			_play("town_bell", 2.0, 0.55)
			_shake(0.012, 1.8)
			job.time_left += WOUND_BACK
			job.night_length += WOUND_BACK
			job.extras.hud.say("BONG! It is earlier now. +%d seconds" % WOUND_BACK)
		"fridge":
			_play("treat_crunch")
			_shake(0.008, 0.4)
		"piano":
			_play("piano_note", -3.0, pow(2.0, TUNE[(state - 1) % TUNE.size()] / 12.0))
			if state == TUNE.size():
				_finish_tune()
		"harp":
			_play("harp")
		"jack_box":
			_play("boing", 2.0)
			_pop()
		"periscope":
			_play("creak", -6.0, 1.4)
		"sonar_console":
			_play("flush", -8.0, 1.6)
			(job.tools.quirk as Sonar).pour_tea()
			job.extras.hud.say("Glug. The sonar sees only tea now.")
		"tv":
			_play("switch")
			if is_on() != was_on:
				_switch_tv()


## What the periscope shows: which room he is in. It has a few mirrors too many, so it sees through walls.
func _sighting() -> String:
	var owner_now: Homeowner = job.extras.homeowner
	var room := HousePlan.room_at(job.house_id, owner_now.global_position).capitalize()
	if room == "":
		return "Periscope: a gull. Only a gull."
	return "Periscope: Grandpa! %s, %s." % [room, "wide awake" if owner_now.is_awake() else "fast asleep"]


## The whole lullaby, and nobody complained: there is a tip under the lid.
func _finish_tune() -> void:
	var is_quiet: bool = not job.extras.homeowner.is_awake()
	_play("perfect_1", -4.0)
	if not is_quiet:
		job.extras.hud.say("Bravo! But somebody is up. No tip.")
		return
	Effects.puff(job, furniture.to_global(Vector3(0, 1.3, 0.2)), 0.5)
	Settings.win_trophy("concert")
	if job.shift:
		job.extras.hud.say("Bravo! He smiles in his sleep.")
		return
	Career.money += TIP
	Career.save()
	job.extras.hud.say("Bravo! You find a $%d tip under the lid." % TIP)


func _play(sound: String, volume_db := 0.0, pitch := 1.0) -> void:
	job.sounds.play_at(sound, global_position, volume_db, 0.0, pitch)


func _process(delta: float) -> void:
	_rest -= delta
	if not is_on() or job.phase != Job.Phase.WORK:
		if _light and job.phase != Job.Phase.WORK and is_on():
			_light.visible = false
		return
	_beat -= delta
	if kind == "washer":
		_runs -= delta
		var time := Time.get_ticks_msec() / 1000.0
		var wild := 1.0 + 1.2 * smoothstep(WASH_SECONDS * 0.4, 0.0, _runs) # the spin at the end
		_model.transform = _base * Transform3D(Basis(Vector3.BACK, sin(time * 31.0) * 0.011 * wild), Vector3(sin(time * 27.0) * 0.006, absf(sin(time * 23.0)) * 0.007, 0) * wild)
		if _beat <= 0.0:
			_beat = 1.98
			_play("washer", -2.0)
			if Net.is_host():
				job.extras.add_noise(2.0, global_position, true)
		if _runs <= 0.0 and Net.is_host():
			job.tools.switch_off(self)
	elif kind == "tv":
		_light.light_energy = 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.011) * sin(Time.get_ticks_msec() * 0.0037)
		if _beat <= 0.0:
			_beat = 2.9
			_play("tv_babble", -6.0)
			if Net.is_host():
				job.extras.add_noise(2.0, global_position, true)
	if not is_on():
		_model.transform = _base


func _switch_tv() -> void:
	_light.visible = is_on()
	var screen: MeshInstance3D = _model.find_child("Screen", true, false)
	if screen == null:
		return
	if _show == null:
		_show = ShaderMaterial.new()
		_show.shader = preload("res://world/materials/tv_show.gdshader")
	for i in screen.mesh.get_surface_count():
		if i == 0:
			screen.set_surface_override_material(i, _show if is_on() else null)


func _shake(amount: float, seconds: float) -> void:
	if _jiggle:
		_jiggle.kill()
	_model.transform = _base
	_jiggle = create_tween()
	_jiggle.tween_method(func(t: float): _model.transform = _base * Transform3D(Basis(Vector3.BACK, sin(t * seconds * 34.0) * amount * (1.0 - t)), Vector3.ZERO), 0.0, 1.0, seconds)
	_jiggle.tween_callback(func(): _model.transform = _base)


func _pop() -> void:
	if _jiggle:
		_jiggle.kill()
	_jiggle = create_tween()
	_jiggle.tween_method(func(t: float): _model.transform = _base * Transform3D(Basis.from_scale(Vector3(1.0 - 0.12 * sin(t * 20.0) * (1.0 - t), 1.0 + 0.22 * sin(t * 20.0) * (1.0 - t), 1.0)), Vector3.ZERO), 0.0, 1.0, 1.1)
	_jiggle.tween_callback(func(): _model.transform = _base)
