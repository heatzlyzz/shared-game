class_name StreetToys
extends Node3D
## Things to do while friends get ready: kick a ball, throw it into the bin, ring a bell, sit down, and poke whatever sleeps.
## The host decides what happens and tells everybody, so all see the same.

const ON_BENCH := Vector3(0.42, 0.0, 0.06)
## Where things stand: the hoop, its turn, the ball, the bell. The harbor has a layout of its own.
const PLACES := [Vector3(-1.75, 0, 4.55), -0.05, Vector3(-0.9, 0.4, 9.6), Vector3(7.0, 0, 12.7)]
const HARBOR_PLACES := [Vector3(-8.6, 0, 17.4), PI / 2.0, Vector3(-2.2, 0.4, 16.6), Vector3(7.0, 0, 12.7)]
const CAPTAIN := Vector3(-5.6, 0, 12.2)
const RING := Vector3(0, 2.35, 0.55)
const RING_SIZE := 0.33
const BALL_SIZE := 0.27
const REACH := 1.5
## Nobody gets the ball back from out here.
const TOO_FAR := 25.0
const SENDS_PER_SECOND := 20.0
const FORTUNES := ["Somebody will sneeze at the worst moment.", "Your left sock misses the right one.", "A goose thinks of you.", "Good news: the soup is still warm.", "You will find it in the last place you look. Under the cat.",
	"The coin says thanks. The goose does not.", "Beware of stairs that creak in E flat.", "Tonight, a lamp will be exactly where it was.", "Rich! ...Rich people will be home early.", "Ask again when the goose is awake."]
const ICE := ["Knock, knock.\nSomething knocks back.", "A fish shakes its head.", "It is still closed.", "The ice says: brrr.", "Somebody down there has a doorbell."]
const HEADLINES := ["PICKLE STILL MISSING\nPolice in a jam", "BURGLAR BREAKS IN,\nTIDIES UP, LEAVES", "GOOSE DENIES EVERYTHING", "MAN SLEEPS THROUGH\nOWN BIRTHDAY", "NIGHT WATCH AWARDED\nBEST PILLOW", "WEATHER: DARK,\nLATER LESS DARK"]
const SAUSAGE := ["Five more minutes.", "I'm not a morning sausage.", "Mustard... no... after you...", "Closed. Dreaming of buns."]
const CAR := ["HONK!  ...Oh. Only you.", "I'm parked. Shh.", "Is it Monday?", "Not without my coffee."]
const SALUTES := ["At ease. Has anybody seen my hair?", "I saw the rock. I simply disagreed with it.", "Women and geese first!", "The sea took my ship. A gull took the rest.", "Left is port. Or is it a drink?"]
const CHEERS := {1: "SWISH!", 3: "The bin is impressed.", 5: "FIVE! Call grandma!", 10: "TEN! The bin wants a break."}
## What the board shows near each toy: title, words, key.
const HINTS := {
	"ball": ["The lost ball", "Walk into it to kick. Aim at the bin and hope.", "[E] throw it"],
	"bell": ["Emergency bell", "Once for help, twice for cake.", "[E] ring it"],
	"coin": ["Wishing goose", "It takes coins and gives opinions.", "[E] make a wish"],
	"ice": ["Frozen pond", "Something lives down there. Rent free.", "[E] knock"],
	"kiosk": ["Yesterday's News", "Fresh every day, one day late.", "[E] read a headline"],
	"cart": ["Hot dog, asleep", "Please do not poke the sausage.", "[E] poke the sausage"],
	"car": ["Sleeping car", "Parked at nine, in bed by ten past.", "[E] honk its nose"],
	"captain": ["Captain Gorm Soggy", "Founder. Went down with the ship, came up for lunch.", "[E] salute"],
	"bench": ["A bench", "Room for two, and a cat.", "[E] sit down"],
	"heat": ["A warning sign", "The coldest thing in town, by the feel of it.", "[E] touch it"],
	"crate": ["A crate from Afterblitz", "Something hums inside. Something else hums along.", "[E] knock on the lid"],
	"sitting": ["Taking a break", "The houses will not run away.", "[WASD] get up"],
}

var crew: Crew
var player: Player
var sounds: SoundBox
var street: StreetSet
var score := 0
var secrets := StreetSecrets.new()
var hoop_at: Vector3 = PLACES[0]
var ball_at: Vector3 = PLACES[2]
var bell_at: Vector3 = PLACES[3]

## Seat number -> peer id.
var _seats := {}
## Every place to sit, and which way it faces.
var _places: Array[Transform3D] = []
var _ball := RigidBody3D.new()
var _bell: Node3D
var _board: Label3D
var _hoop: Transform3D
var _swing := 0.0
var _swing_speed := 0.0
var _target := Vector3.ZERO
var _target_spin := Quaternion.IDENTITY
var _last_y := 0.0
var _fall := 0.0
var _send_timer := 0.0
var _no_kick := 0.0
var _in_bin := 0.0
var _lonely := 0.0
var _thrower := 1
var _before := {} # who was sitting a moment ago
var _asked := {}
var _quiet := 0.0
## The seats this computer has acted on.
var _shown := {}


func _ready() -> void:
	name = "Toys"
	var places: Array = HARBOR_PLACES if street.is_harbor() else PLACES
	hoop_at = places[0]
	var turn: float = places[1]
	ball_at = places[2]
	bell_at = places[3]
	_target = ball_at
	_hoop = Transform3D(Basis(Vector3.UP, turn), hoop_at)
	var hoop := street.piece("hoop", hoop_at, turn)
	street.wall_cylinder(hoop_at + _hoop.basis * Vector3(0, 0, 0.55), 0.42, 0.8)
	street.wall_box(_hoop * Vector3(0, 2.68, 0), Vector3(1.2, 0.85, 0.08), turn)
	_board = _words("", Vector3(0, 3.2, 0.08), 0.0028)
	hoop.add_child(_board)
	street.piece("bell_post", bell_at, 0.0)
	street.wall_cylinder(bell_at, 0.2, 2.4)
	_bell = street.piece("bell", bell_at + Vector3(0.62, 2.56, 0), 0.0)
	var sign_ := _words("ONLY IN\nEMERGENCIES\n(or boredom)", bell_at + Vector3(-0.02, 1.35, 0.14), 0.0014)
	sign_.rotation.z = deg_to_rad(5.0)
	add_child(sign_)
	for bench: Transform3D in street.benches:
		for side: float in [-1.0, 1.0]:
			_places.append(bench.translated_local(ON_BENCH * Vector3(side, 1, 1)))
	secrets.toys = self
	add_child(secrets)
	_add_ball()
	_show_score()


## Which toy the player can use right here, or "".
func near() -> String:
	var at := player.global_position
	if _seats.values().has(Net.my_id()):
		return "sitting"
	if _flat(at, _ball.global_position) < REACH and _in_bin <= 0.0:
		return "ball"
	if _flat(at, bell_at + Vector3(0.4, 0, 0.3)) < REACH:
		return "bell"
	if _free_seat(at) >= 0:
		return "bench"
	if secrets.near(at) != "":
		return secrets.near(at)
	if street.is_harbor():
		return "captain" if _flat(at, CAPTAIN) < 2.1 else ""
	if _flat(at, StreetSet.Corner.KIOSK) < 3.2:
		return "kiosk"
	if _flat(at, StreetSet.Corner.CART) < 1.9:
		return "cart"
	if _flat(at, street.corner.car_spot()) < 2.5:
		return "car"
	if at.length() < (5.4 if street.is_snowy() else 3.9):
		return "ice" if street.is_snowy() else "coin"
	return ""


func use(toy: String) -> void:
	if toy != "sitting":
		_ask.rpc_id(1, toy)


@rpc("any_peer", "call_local", "reliable")
func _ask(toy: String) -> void:
	var id := Net.sender()
	var who := crew.find(id)
	if not Net.is_host() or who == null or Time.get_ticks_msec() < int(_asked.get(id, 0)):
		return
	_asked[id] = Time.get_ticks_msec() + 350
	match toy:
		"ball":
			_throw(who, id)
		"stand":
			for seat: int in _seats.keys():
				if _seats[seat] == id:
					_seats.erase(seat)
			_tell_state()
		"bench":
			var seat := _free_seat(who.global_position)
			if seat >= 0 and not _seats.values().has(id):
				_seats[seat] = id
				_tell_state()
		"bell", "coin", "ice", "kiosk", "cart", "car", "captain", "crate":
			tell(toy, randi() % 1000, id)
			if toy == "bell" and secrets.count_ring():
				tell("cake", randi() % 1000, id)
		"heat":
			secrets.hit_sign(id)


func tell(what: String, number: int, id: int) -> void:
	if Net.is_everyone_ready():
		_happen.rpc(what, number, id)
	else:
		_happen(what, number, id)


func _tell_state() -> void:
	if Net.is_everyone_ready():
		_take_state.rpc(score, _seats)
	else:
		_take_state(score, _seats)


@rpc("authority", "call_local", "reliable")
func _take_state(new_score: int, seats: Dictionary) -> void:
	score = new_score
	_show_score()
	var me := Net.my_id()
	var sat := _seat_of(_shown, me)
	_seats = seats.duplicate()
	var sits := _seat_of(_seats, me)
	if sits != sat:
		if sits >= 0:
			player.sit(_places[sits])
			sounds.play("rustle", -14.0)
		else:
			player.get_up()
	_shown = _seats.duplicate()


@rpc("authority", "call_local", "reliable")
func _happen(what: String, number: int, id: int) -> void:
	match what:
		"bell":
			_swing_speed += 7.0
			sounds.play_at("town_bell", bell_at + Vector3.UP * 2.2, 2.0)
			if not street.is_harbor():
				street.corner.wake()
			if number % 3 == 0:
				_later(0.9, func(): sounds.play_at("dog_bark", Vector3(-22, 1, -4), -4.0))
			pop(["Everybody up!", "False alarm.", "Who wants cake?", "Shhh!"][number % 4], bell_at + Vector3(0.6, 3.05, 0))
		"coin":
			_flip_coin(id, FORTUNES[number % FORTUNES.size()])
		"ice":
			sounds.play_at("thud", Vector3(0, 0.2, 0), -4.0)
			_later(0.8, func(): sounds.play_at("thud", Vector3(0, 0.2, 0), -12.0))
			_later(1.0, func(): pop(ICE[number % ICE.size()], Vector3(0, 2.4, 0)))
		"kiosk":
			sounds.play_at("rustle", StreetSet.Corner.KIOSK, 0.0)
			pop(HEADLINES[number % HEADLINES.size()], StreetSet.Corner.KIOSK.normalized() * 9.9 + Vector3.UP * 2.95, 5.0)
		"cart":
			sounds.play_at("squeak", StreetSet.Corner.CART + Vector3.UP, -4.0)
			pop(SAUSAGE[number % SAUSAGE.size()], StreetSet.Corner.CART + Vector3(-0.6, 2.05, 0.3))
			street.corner.poke()
		"car":
			sounds.play_at("honk", street.corner.car_spot(), -2.0)
			street.corner.wake(3.0)
			pop(CAR[number % CAR.size()], street.corner.car_spot() + Vector3.UP * 2.35)
		"captain":
			sounds.play_at("whistle", CAPTAIN + Vector3.UP * 3.0, -8.0)
			pop(SALUTES[number % SALUTES.size()], CAPTAIN + Vector3.UP * 3.7, 4.0)
		"splash":
			var at := Vector3(number % 100 - 50.0, -0.9, floorf(number / 100.0) - 50.0)
			sounds.play_at("whoosh", at, -4.0)
			Effects.puff(self, at, 1.2)
			pop("Plop.", at + Vector3.UP * 1.6, 1.5)
		"score":
			score = number
			_show_score()
			sounds.play_at("perfect", _hoop * RING, -4.0)
			pop(CHEERS.get(number, ["In!", "The bin says yum.", "Two points! Or one.", "Litter never looked better."][number % 4]), _hoop * Vector3(0, 3.75, 0.3))
			var tween := create_tween()
			tween.tween_property(_board, "scale", Vector3.ONE * 1.5, 0.12)
			tween.tween_property(_board, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		"burp":
			sounds.play_at("pop", _hoop * Vector3(0, 0.9, 0.55), 0.0)
		_:
			secrets.happen(what, number)


func _process(delta: float) -> void:
	_swing_speed += (-22.0 * _swing - 0.9 * _swing_speed) * delta
	_swing += _swing_speed * delta
	_bell.rotation.x = clampf(_swing, -1.1, 1.1)
	_quiet -= delta
	if _seats.values().has(Net.my_id()) and player.can_act and _quiet <= 0.0 and Input.get_vector("move_left", "move_right", "move_forward", "move_back").length() > 0.4:
		_quiet = 0.5
		_ask.rpc_id(1, "stand")
	for id: int in _before.keys():
		if not _seats.values().has(id):
			_before.erase(id)
			var gone := crew.find(id)
			if gone:
				gone.seat(NAN)
	for seat: int in _seats:
		var who := crew.find(_seats[seat])
		if who:
			who.seat(_places[seat].basis.get_euler().y)
			_before[_seats[seat]] = true


func _physics_process(delta: float) -> void:
	if Net.is_host():
		_run_ball(delta)
	else:
		_ball.global_position = _ball.global_position.lerp(_target, minf(1.0, delta * 16.0)) if _ball.global_position.distance_to(_target) < 4.0 else _target
		_ball.quaternion = _ball.quaternion.slerp(_target_spin, minf(1.0, delta * 16.0))
	# It bounced when it stops falling and rises.
	var fall := (_ball.global_position.y - _last_y) / delta
	if _fall < -1.1 and fall > -0.2:
		sounds.play_at("ball_bounce", _ball.global_position, clampf(-14.0 - _fall * 2.0, -14.0, 0.0), 0.12)
	_fall = lerpf(_fall, fall, 0.6)
	_last_y = _ball.global_position.y


## Only at the host: who kicks it, whether it is in, and where it goes when nobody can reach it.
func _run_ball(delta: float) -> void:
	_no_kick -= delta
	if _in_bin > 0.0:
		_in_bin -= delta
		_ball.global_position = _ball.global_position.lerp(_hoop * Vector3(0, 0.45, 0.55), minf(1.0, delta * 9.0))
		if _in_bin <= 0.0:
			_spit()
	else:
		_kick(delta)
		if secrets.is_sign_hit(_ball.global_position - _ball.linear_velocity * delta, _ball.global_position):
			secrets.hit_sign(_thrower)
		var at := _hoop.affine_inverse() * _ball.global_position - RING
		if _ball.linear_velocity.y < 0.0 and at.y < 0.05 and at.y > -0.25 and Vector2(at.x, at.z).length() < RING_SIZE:
			_in_bin = 1.5
			_ball.freeze = true
			score += 1
			tell("score", score, _thrower)
		_lonely = _lonely + delta if _ball.global_position.y > 0.5 and _ball.linear_velocity.length() < 0.2 else 0.0
		if _ball.global_position.y < -1.0:
			tell("splash", roundi(_ball.global_position.x) + 50 + (roundi(_ball.global_position.z) + 50) * 100, _thrower)
		if Vector2(_ball.global_position.x, _ball.global_position.z).length() > TOO_FAR or _ball.global_position.y < -1.0 or _lonely > 4.0:
			_put_back()
	_send_timer -= delta
	if _send_timer <= 0.0 and Net.is_online and Net.is_everyone_ready():
		var is_busy := _in_bin > 0.0 or _ball.linear_velocity.length() > 0.05
		_send_timer = 1.0 / SENDS_PER_SECOND if is_busy else 1.0
		_take_ball.rpc(_ball.global_position, _ball.quaternion)
		if not is_busy:
			for seat: int in _seats.keys():
				if not Net.players.has(_seats[seat]):
					_seats.erase(seat)
			_tell_state()


@rpc("authority", "call_remote", "unreliable_ordered")
func _take_ball(at: Vector3, spin: Quaternion) -> void:
	_target = at
	_target_spin = spin


func _kick(delta: float) -> void:
	for who: Node3D in crew.everyone():
		var was: Vector3 = who.get_meta("toy_was", who.global_position)
		var step := (who.global_position - was) / delta
		who.set_meta("toy_was", who.global_position)
		step.y = 0.0
		var way := _ball.global_position - who.global_position
		if way.y > 1.1 or _no_kick > 0.0:
			continue
		way.y = 0.0
		var speed := minf(step.length(), 6.0)
		if way.length() < 0.62 and speed > 0.7 and step.normalized().dot(way.normalized()) > 0.1:
			_no_kick = 0.22
			_thrower = crew.id_of(who)
			var kick := (way.normalized() + step.normalized() * 0.8).normalized() * (1.6 + speed * 1.25)
			_ball.linear_velocity = kick + Vector3.UP * (0.8 + speed * 0.42)
			_ball.angular_velocity = Vector3.UP.cross(kick) / BALL_SIZE


## Everybody is a little lucky: roughly at the ring when they look that way.
func _throw(who: Node3D, id: int) -> void:
	if _in_bin > 0.0 or _flat(who.global_position, _ball.global_position) > REACH + 0.8:
		return
	var ahead := -who.global_basis.z
	ahead.y = 0.0
	ahead = ahead.normalized()
	var from := who.global_position + Vector3.UP * 1.25 + ahead * 0.35
	var ring := _hoop * RING
	var way := ring - from
	var far := Vector2(way.x, way.z).length()
	var pull: float = ProjectSettings.get_setting("physics/3d/default_gravity")
	var goal := from + ahead * 5.0 - Vector3.UP * 1.0
	var is_aimed := far > 1.2 and far < 11.0 and ahead.dot(Vector3(way.x, 0, way.z).normalized()) > 0.72
	if is_aimed:
		var miss := Vector2.from_angle(randf() * TAU) * randf() * (0.24 + 0.055 * far)
		goal = ring + Vector3(miss.x, 0, miss.y)
	var seconds := (0.85 + 0.05 * far) if is_aimed else 0.8
	way = goal - from
	_ball.global_position = from
	_ball.linear_velocity = Vector3(way.x / seconds, (way.y + 0.5 * pull * seconds * seconds) / seconds, way.z / seconds)
	_ball.angular_velocity = -Vector3.UP.cross(ahead) * 6.0
	_no_kick = 0.6
	_thrower = id
	tell("throw", 0, id)


## The bin gives the ball back to whoever threw it.
func _spit() -> void:
	_ball.global_position = _hoop * Vector3(0, 1.15, 0.55)
	_ball.freeze = false
	var who := crew.find(_thrower)
	var way := (who.global_position if who else Vector3(0, 0, 11)) - _ball.global_position
	way.y = 0.0
	_ball.linear_velocity = way.limit_length(5.0) * 0.75 + Vector3.UP * 4.2
	_no_kick = 0.3
	tell("burp", 0, _thrower)


func _put_back() -> void:
	_lonely = 0.0
	_ball.global_position = ball_at + Vector3.UP * 1.5
	_ball.linear_velocity = Vector3.ZERO
	_ball.angular_velocity = Vector3.ZERO


func _add_ball() -> void:
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	shape.shape.radius = BALL_SIZE
	_ball.add_child(shape)
	var bouncy := PhysicsMaterial.new()
	bouncy.bounce = 0.66
	bouncy.friction = 0.7
	_ball.physics_material_override = bouncy
	_ball.mass = 0.4
	_ball.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	_ball.linear_damp = 0.05
	_ball.angular_damp = 1.6
	_ball.continuous_cd = true
	# Nobody trips over it: it feels the walls, but nothing feels the ball.
	_ball.collision_layer = 0
	_ball.collision_mask = 3
	_ball.position = ball_at
	if not Net.is_host():
		_ball.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		_ball.freeze = true
	add_child(_ball)
	var model := street.piece("ball_toy", Vector3.ZERO, 0.0)
	model.get_parent().remove_child(model)
	_ball.add_child(model)


func _flip_coin(id: int, fortune: String) -> void:
	var who := crew.find(id)
	var from := (who.global_position if who else Vector3(0, 0, 4)) + Vector3.UP * 1.1
	var coin := MeshInstance3D.new()
	coin.mesh = CylinderMesh.new()
	coin.mesh.top_radius = 0.07
	coin.mesh.bottom_radius = 0.07
	coin.mesh.height = 0.018
	coin.material_override = Textures.make("metal", Color("f0c24a"))
	add_child(coin)
	var goal := Vector3(from.x, 0, from.z).normalized() * 1.5 + Vector3.UP * 0.4
	sounds.play_at("whoosh", from, -14.0)
	var tween := create_tween()
	tween.tween_method(func(t: float):
		coin.global_position = from.lerp(goal, t) + Vector3.UP * 5.6 * t * (1.0 - t)
		coin.rotation = Vector3(t * 22.0, 0.4, 0), 0.0, 1.0, 0.95)
	tween.tween_callback(func():
		coin.queue_free()
		sounds.play_at("pop", goal, -4.0)
		Effects.puff(self, goal, 0.5)
		pop(fortune, Vector3(0, 3.6, 0) + Vector3(from.x, 0, from.z).normalized() * 1.2, 4.5))


## Words that jump up, hang there for a moment and go.
func pop(text: String, at: Vector3, seconds := 3.0, size := 0.0052) -> void:
	var label := _words(text, at, size)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.outline_size = 16
	label.shaded = false
	label.double_sided = true
	label.outline_modulate = Color("2a1f3d")
	label.modulate = Color(1.0, 0.94, 0.76)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.width = 700
	label.render_priority = 2
	add_child(label)
	label.scale = Vector3.ONE * 0.05
	var tween := create_tween()
	tween.tween_property(label, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "position:y", at.y + 0.25, seconds)
	tween.tween_property(label, "scale", Vector3.ONE * 0.05, 0.2)
	tween.tween_callback(label.queue_free)


func _words(text: String, at: Vector3, size: float) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font = UiLook.heading()
	label.font_size = 56
	label.pixel_size = size
	label.modulate = Color(0.25, 0.12, 0.12)
	label.outline_size = 0
	label.shaded = true
	label.double_sided = false
	label.position = at
	return label


func _show_score() -> void:
	_board.modulate = Color(1.0, 0.95, 0.8)
	_board.text = "SWISHES  %d" % score


## The closest empty place to sit within reach, or -1.
func _free_seat(at: Vector3) -> int:
	var best := -1
	var nearest := 1.35
	for i in _places.size():
		var far := _flat(at, _places[i].origin)
		if far < nearest and not _seats.has(i):
			nearest = far
			best = i
	return best


func _seat_of(seats: Dictionary, id: int) -> int:
	var seat: Variant = seats.find_key(id)
	return seat if seat != null else -1


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _later(seconds: float, what: Callable) -> void:
	create_tween().tween_callback(what).set_delay(seconds)
