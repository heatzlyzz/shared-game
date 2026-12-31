class_name Night
extends Node3D
## What is special about tonight. Everybody works it out from the same numbers, so it is the same for the whole crew.

const TWISTS := {
	"calm": {"name": "A quiet night", "info": "Nothing special. Just you, a photo and a snoring grandpa.", "pay": 1.0},
	"storm": {"name": "Thunderstorm", "short": "Thunder hides every noise.", "info": "Nobody hears you while the thunder rolls. Wait for the flash, then run!", "pay": 1.0},
	"power_cut": {"name": "Power cut", "short": "All the lights are out.", "info": "All the lights are out. Good for hiding, bad for reading labels. Pays 20% more.", "pay": 1.2},
	"snack": {"name": "Midnight snack", "short": "Somebody comes out for a snack.", "info": "%s skipped dinner. Somebody will come out for a snack, however quiet you are. Pays 30%% more.", "pay": 1.3},
	"sleepwalk": {"name": "Sleepwalker", "short": "Do not bump into the sleeper!", "info": "%s walks around fast asleep and sees nothing. Do not bump into him! Pays 30%% more.", "pay": 1.3},
	"party": {"name": "Birthday leftovers", "short": "Balloons! Never run.", "info": "Balloons everywhere. Sneak and they float away. Run, and BANG! Pays 25% more.", "pay": 1.25},
	"rival": {"name": "Grabby Gary", "short": "The thief is back! Scare him.", "info": "The thief who stole all this comes back for more. Sneak up on him, whistle, or throw something! Pays 25% more.", "pay": 1.25},
	"haunted": {"name": "Haunted house", "short": "Shine your light at the ghost! [F]", "info": "Great-Uncle Mortimer is back, and he wears a bedsheet. Shine your flashlight on him before he gets to you! Pays 30% more.", "pay": 1.3},
	"creaky": {"name": "Creaky old floor", "short": "Twice as many loose boards.", "info": "Twice as many loose floorboards. Watch your step. Pays 20% more.", "pay": 1.2},
}
const THUNDER_SECONDS := 4.0
const FLASH_DELAY := 0.7
## Seconds until he gets up in his sleep, and between two walks.
const WALK_REST := 14.0

var job: Job
var id := "calm"
## On strange nights more than one thing is special.
var also: Array = []
## Above 0 while thunder covers every noise.
var thunder := 0.0
## How loud everything is tonight. Changed by what the crew took along.
var loudness := 1.0

var _next_thunder := 9.0
var _is_snack_due := false
var _next_walk := 9.0
var _balloons: Balloons
var _flash: DirectionalLight3D


static func pick(night_seed: int, round_number: int) -> String:
	if round_number <= 1:
		return "calm" # the first job is hard enough
	var random := RandomNumberGenerator.new()
	random.seed = hash([night_seed, round_number, "twist"])
	return ["calm", "storm", "power_cut", "snack", "creaky", "sleepwalk", "party", "rival", "haunted"][random.randi() % 9]


## Is this going on tonight?
func has(twist: String) -> bool:
	return id == twist or also.has(twist)


## A title, a line and a short line for everything that is special tonight. The titles are short when there are many.
func notes() -> Array:
	return ([id] + also).filter(func(twist): return twist != "calm").map(func(twist): return [("Tonight: %s" if also.is_empty() else "%s") % TWISTS[twist]["name"], _info(twist), TWISTS[twist]["short"]])


func _info(twist: String) -> String:
	var line: String = TWISTS[twist]["info"]
	if twist == "sleepwalk" and Houses.ALL[job.house_id].get("who", "") == "grandma":
		line = line.replace("into him", "into her")
	return line % Houses.ALL[job.house_id]["grandpa"] if twist in ["snack", "sleepwalk"] else line


func pay() -> float:
	return also.reduce(func(sum, twist): return sum * TWISTS[twist]["pay"], TWISTS[id]["pay"])


## What is left of a noise by the time it reaches grandpa's ears.
func muffle(amount: float) -> float:
	return 0.0 if thunder > 0.0 else amount * loudness


func _ready() -> void:
	if has("storm"):
		_add_rain()
	job.started.connect(_on_started)


func _on_started(_items: Array) -> void:
	_is_snack_due = has("snack")
	if has("party"):
		await add_balloons(job.night_seed())
	if has("storm"):
		job.sounds.start_loop("mountain_wind" if job.yard.is_snowy else "rain", -17.0)


func has_balloons() -> bool:
	return _balloons != null


func add_balloons(balloon_seed: int) -> void:
	if _balloons:
		return
	_balloons = Balloons.new()
	_balloons.name = "Balloons"
	_balloons.job = job
	add_child(_balloons)
	await get_tree().physics_frame
	_balloons.begin(balloon_seed)


## One clap of thunder out of a clear sky.
func boom() -> void:
	thunder = THUNDER_SECONDS * 2.0
	job.sounds.play("thunder", -1.0)


func _process(delta: float) -> void:
	thunder -= delta
	if job.phase != Job.Phase.WORK or not Net.is_host():
		return
	if has("storm"):
		_next_thunder -= delta
		if _next_thunder <= 0.0:
			_next_thunder = randf_range(13.0, 19.0)
			_strike.rpc()
	if has("sleepwalk"):
		if job.extras.homeowner.state == Homeowner.State.ASLEEP and job.extras.is_active:
			_next_walk -= delta
			if _next_walk <= 0.0:
				_next_walk = WALK_REST
				job.extras.homeowner.sleepwalk()
	if _is_snack_due and job.time_left < job.night_length * 0.55 and job.extras.homeowner.state == Homeowner.State.ASLEEP:
		_is_snack_due = false
		job.extras.get_snack()


@rpc("authority", "call_local", "reliable")
func _strike() -> void:
	var tween := create_tween()
	for level: float in [2.2, 0.3, 1.6, 0.0]:
		tween.tween_property(_flash, "light_energy", level, 0.07 if level > 0.0 else 0.5)
	await get_tree().create_timer(FLASH_DELAY).timeout
	thunder = THUNDER_SECONDS
	job.sounds.play("thunder", -3.0)
	job.extras.hud.say("Thunder! Nobody can hear you now!")


func _add_rain() -> void:
	_flash = DirectionalLight3D.new()
	_flash.light_color = Color(0.8, 0.88, 1.0)
	_flash.light_energy = 0.0
	_flash.shadow_enabled = true
	add_child(_flash)
	_flash.look_at_from_position(Vector3(0.8, 1.0, -0.5) * 10.0, Vector3.ZERO)
	if job.yard.is_snowy:
		# up in the mountains a storm brings more snow
		add_child(Snowfall.new(AABB(Vector3(-13, 0, -19), Vector3(33, 8, 42)), 3400, HousePlan.bounds(job.house_id).grow(0.9), 8.0))
		return
	var drop := QuadMesh.new()
	drop.size = Vector2(0.014, 0.55)
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	look.albedo_color = Color(0.72, 0.82, 1.0, 0.3)
	drop.material = look
	# Falls all around the house and never inside it.
	var home := HousePlan.bounds(job.house_id).grow(0.9)
	var garden := Rect2(-8.7, -15.3, 24.0, 32.5)
	for area: Rect2 in [Rect2(garden.position.x, home.end.y, garden.size.x, garden.end.y - home.end.y), Rect2(garden.position.x, home.position.y, home.position.x - garden.position.x, home.size.y),
			Rect2(home.end.x, home.position.y, garden.end.x - home.end.x, home.size.y), Rect2(garden.position, Vector2(garden.size.x, home.position.y - garden.position.y))]:
		var rain := CPUParticles3D.new()
		rain.mesh = drop
		rain.position = Vector3(area.get_center().x, 7, area.get_center().y)
		rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		rain.emission_box_extents = Vector3(area.size.x / 2.0, 0.1, area.size.y / 2.0)
		rain.amount = maxi(1, int(area.get_area() * 1.75))
		rain.lifetime = 0.55
		rain.preprocess = 0.6
		rain.direction = Vector3.DOWN
		rain.spread = 1.5
		rain.gravity = Vector3.ZERO
		rain.initial_velocity_min = 12.0
		rain.initial_velocity_max = 14.0
		rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(rain)
