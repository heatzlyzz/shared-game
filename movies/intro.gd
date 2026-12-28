extends Node3D
## How it all began: a front page, a guilty conscience, and one prize pickle.
## Plays before the first job, and from the menu.

const PICKLE := "gherkin"
const HOUSE := "cottage"

## Set by the menu, to come back there afterward.
static var is_rerun := false

var movie := Movie.new()

var _sounds := SoundBox.new()
var _burglar := Avatar.new()
var _grandpa: HomeownerModel
var _dog: DogModel
var _pickle := MeshInstance3D.new()
var _speed := 0.0
var _is_sneaking := false
var _is_carrying := true
var _last_step := 0.0
var _walked := 0.0
var _grandpa_walked := 0.0
var _title: Control
var _key := SpotLight3D.new()

@onready var _street: StreetSet = $StreetSet


func _ready() -> void:
	Pointer.play_with(Input.MOUSE_MODE_HIDDEN)
	add_child(_sounds)
	add_child(movie)
	var info: Dictionary = Houses.ALL[HOUSE]
	_grandpa = HomeownerModel.new(info["pajamas"])
	_dog = DogModel.new(info["fur"])
	_pickle.mesh = Grabbable.ItemModels.get_mesh(PICKLE)
	for actor: Node3D in [_burglar, _grandpa, _dog, _pickle]:
		add_child(actor)
		actor.hide()
	_key.spot_angle = 34.0
	_key.spot_range = 9.0
	_key.spot_angle_attenuation = 0.6
	_key.shadow_enabled = true
	_key.shadow_blur = 2.0
	add_child(_key)
	_burglar.set_look(Career.look)
	_play()


func _process(delta: float) -> void:
	_burglar.animate(delta, _speed, _is_sneaking, _is_carrying)
	_walked += _speed * delta
	if _burglar.visible and _walked - _last_step > 0.55:
		_last_step = _walked
		_sounds.play_at("footstep_%d" % randi_range(1, 4), _burglar.global_position, -8.0)
	_pickle.global_transform = Transform3D(_burglar.global_basis, _burglar.hands_position() - Vector3.UP * 0.12)
	_grandpa.animate(delta, _grandpa_walked, false)
	_dog.animate(delta, 0.0, false, false, 0.0, _dog.face.mood == "angry")


func _play() -> void:
	# Everything here moves with the picture, not with the physics.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	movie.begin()
	_key.light_energy = 0.0
	_sounds.start_loop("night_ambience", -14.0)
	await _the_studio()
	_sounds.start_loop("sneaky_music", -9.0)
	await _last_night()
	await _the_front_page()
	await _the_truck()
	await _the_porch()
	await _the_title()
	Career.seen_intro = true
	Career.save()
	if is_rerun:
		is_rerun = false
		Settings.curtain.change_scene(Net.MENU)
	else:
		Net.go_to_street()


## The studio's logo, on black.
func _the_studio() -> void:
	_street.truck.hide()
	movie.fade(true, 0.0)
	var card := _card(["presents", 24, UiLook.CREAM])
	var logo := TextureRect.new()
	logo.texture = preload("res://main/logos/afterblitz.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(520, 300)
	var stack := card.get_child(0)
	stack.add_child(logo)
	stack.move_child(logo, 0)
	card.modulate.a = 0.0
	var tween := card.create_tween()
	tween.tween_property(card, "modulate:a", 1.0, 0.5)
	tween.tween_interval(1.3)
	tween.tween_property(card, "modulate:a", 0.0, 0.4)
	await movie.wait(2.3)
	card.queue_free()


## The burglar tiptoes away from the first house with a pickle, very pleased about it.
func _last_night() -> void:
	if movie.is_skipped:
		return
	var out := _porch(1.0).normalized()
	var side := out.cross(Vector3.UP)
	var start := _porch(4.6)
	var goal := start - out * 3.4 + side * 0.7
	var way := (goal - start).normalized()
	_burglar.position = start
	_burglar.rotation.y = atan2(way.x, way.z)
	_burglar.face.mood = "sly"
	_burglar.face.target = Vector3.INF
	_burglar.show()
	_pickle.show()
	_is_sneaking = true
	_speed = 1.1
	_light(goal, Vector3(0, 3.4, 0) - out * 3.0 - side * 2.0, Color(0.75, 0.84, 1.0), 7.0)
	var caption := _caption("LAST NIGHT")
	movie.focus(9.0)
	movie.fade(false, 0.6)
	var walk := func(part: float):
		_burglar.position = start.lerp(goal, part)
		caption.modulate.a = 1.0 - smoothstep(0.55, 0.7, part)
		if part > 0.62:
			_burglar.face.mood = "happy"
	await movie.shoot(3.6, goal + way * 3.0 - side * 0.7 + Vector3.UP * 0.75, goal + way * 1.9 - side * 0.5 + Vector3.UP * 1.15, start + Vector3.UP * 0.95, goal + Vector3.UP * 1.12, 40, 36, walk)
	_speed = 0.0
	await movie.fade(true, 0.3)
	caption.queue_free()
	_burglar.hide()
	_pickle.hide()


func _the_front_page() -> void:
	if movie.is_skipped:
		return
	var holder := CenterContainer.new()
	movie.add_child(holder)
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	movie.put_behind(holder)
	var table := ColorRect.new()
	table.color = Color("1b2147")
	movie.add_child(table)
	table.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	movie.put_behind(table)
	var paper := Newspaper.new(Career.look)
	holder.add_child(paper)
	await get_tree().process_frame
	paper.arrive()
	_sounds.play("whoosh", -3.0)
	movie.fade(false, 0.15)
	await movie.wait(3.1)
	if not movie.is_skipped:
		paper.apologize()
		_sounds.play("bump_hard", -4.0)
	await movie.wait(2.1)
	await movie.fade(true, 0.3)
	holder.queue_free()
	table.queue_free()


## The truck pulls up, and out comes a burglar with a bad conscience.
func _the_truck() -> void:
	if movie.is_skipped:
		return
	var truck := _street.truck
	var parked := truck.position
	truck.show()
	truck.rotation.y = PI
	_sounds.play("truck_start", -2.0)
	movie.focus(0.0)
	var caption := _caption("TONIGHT")
	movie.fade(false, 0.4)
	var drive := func(part: float):
		var rolled := 1.0 - pow(1.0 - minf(1.0, part * 1.15), 2.4)
		truck.position = Vector3(parked.x, 0.012 * absf(sin(rolled * 30.0)), lerpf(38.0, 17.6, rolled))
		# It dips when it stops.
		truck.rotation.x = -0.025 * smoothstep(0.7, 0.86, part) * (1.0 - smoothstep(0.88, 1.0, part))
		caption.modulate.a = 1.0 - smoothstep(0.7, 0.85, part)
	await movie.shoot(3.6, Vector3(-0.6, 1.0, 9.6), Vector3(0.6, 1.5, 9.9), Vector3(3.9, 1.7, 22), Vector3(4.4, 1.6, 16.5), 46, 42, drive)
	await movie.fade(true, 0.2)
	caption.queue_free()
	if movie.is_skipped:
		return
	truck.position = parked
	truck.rotation = Vector3.ZERO
	var at := Vector3(4.7, 0, 12.7)
	_burglar.position = at
	_burglar.rotation.y = PI
	_is_sneaking = false
	_burglar.show()
	_pickle.show()
	_burglar.face.mood = "worried"
	_burglar.face.target = at + Vector3(0, 0.95, -0.5)
	_light(at + Vector3.UP, Vector3(-1.6, 1.7, -2.4), Color(1.0, 0.86, 0.66), 9.0)
	movie.focus(4.0)
	movie.fade(false, 0.25)
	movie.say("One stolen pickle. Very heavy on the conscience.", 2.7)
	var decide := func(part: float):
		if part > 0.52 and _burglar.face.mood == "worried":
			_burglar.face.mood = "happy"
			_burglar.face.target = at + Vector3(0.9, 1.5, -3.0)
			movie.say("Tonight, everything goes back. Exactly where it was.", 2.5, UiLook.SUN)
	# One long shot, slowly closer.
	await movie.shoot(5.4, at + Vector3(1.0, 1.25, -2.6), at + Vector3(0.62, 1.42, -1.75), at + Vector3.UP * 1.08, at + Vector3.UP * 1.32, 40, 35, decide)
	await movie.fade(true, 0.3)


func _the_porch() -> void:
	if movie.is_skipped:
		return
	var out := _porch(1.0).normalized()
	var side := out.cross(Vector3.UP)
	var grandpa_at := _porch(3.75)
	var burglar_at := grandpa_at - out * 3.0
	_grandpa.position = grandpa_at + Vector3.UP * 0.3
	_grandpa.rotation.y = atan2(-out.x, -out.z)
	_dog.position = grandpa_at + side * 0.62 - out * 0.3 + Vector3.UP * 0.3
	_dog.rotation.y = _grandpa.rotation.y
	_burglar.position = burglar_at
	_burglar.rotation.y = atan2(out.x, out.z)
	_burglar.face.target = grandpa_at + Vector3.UP * 1.75
	_burglar.face.mood = "scared"
	_grandpa.face.target = burglar_at + Vector3.UP * 1.3
	_grandpa.face.mood = "sleepy"
	_dog.face.target = burglar_at + Vector3.UP * 0.9
	_dog.face.mood = "angry"
	for actor: Node3D in [_grandpa, _dog, _burglar, _pickle]:
		actor.show()
	_light(grandpa_at + Vector3.UP * 1.2, Vector3(0, 1.4, 0) - out * 2.8 + side * 1.8, Color(1.0, 0.84, 0.62), 1.4)
	_sounds.stop_loop("sneaky_music")
	_sounds.play("door", -2.0)
	movie.focus(0.0)
	movie.fade(false, 0.25)
	var wake := func(part: float):
		if part > 0.45 and _grandpa.face.mood == "sleepy":
			_grandpa.face.mood = "angry"
			movie.say("Grandpa Gus: Who goes there?!", 1.65, UiLook.SKY)
			_sounds.play("alert", -4.0)
	# Over the burglar's shoulder, so it is clear who is looking at whom.
	await movie.shoot(3.2, burglar_at - out * 1.5 + side * 0.95 + Vector3.UP * 1.75, burglar_at - out * 0.7 + side * 0.85 + Vector3.UP * 1.7, grandpa_at + Vector3.UP * 1.1, grandpa_at + side * 0.1 + Vector3.UP * 1.35, 44, 38, wake)
	if movie.is_skipped:
		return
	_light(burglar_at + Vector3.UP * 1.1, Vector3(0, 1.0, 0) + out * 2.4 + side * 1.4, Color(1.0, 0.88, 0.7), 1.4)
	var stammer := func(part: float):
		if part > 0.32 and _burglar.face.mood == "scared":
			_burglar.face.mood = "happy"
			movie.say("Uh... pickle delivery?", 2.4, UiLook.SUN)
	await movie.shoot(3.6, burglar_at + out * 2.2 + side * 0.5 + Vector3.UP * 1.45, burglar_at + out * 1.75 + side * 0.4 + Vector3.UP * 1.45, burglar_at + Vector3.UP * 1.22, burglar_at + Vector3.UP * 1.32, 40, 35, stammer)
	await movie.fade(true, 0.2)


func _the_title() -> void:
	if movie.is_skipped:
		return
	for actor: Node3D in [_burglar, _pickle, _grandpa, _dog]:
		actor.hide()
	_key.light_energy = 0.0
	movie.fade(false, 0.35)
	_title = _card(["THE", 44, Color.WHITE], ["UN-BURGLARS", 104, UiLook.SUN], ["Steal nothing. Put everything back.", 25, UiLook.CREAM])
	_sounds.play("perfect", -2.0)
	UiLook.pop(_title, 0.45)
	await movie.shoot(3.6, Vector3(0, 2.6, 16.0), Vector3(0, 5.2, 17.5), Vector3(0, 3.0, 0), Vector3(0, 7.0, 0), 50, 48)
	await movie.fade(true, 0.4)


## A soft lamp for the faces, like on a real film set.
func _light(at: Vector3, from: Vector3, color: Color, energy: float) -> void:
	_key.light_color = color
	_key.light_energy = energy
	_key.look_at_from_position(at + from, at)


## Tells when this happens, in the upper left corner.
func _caption(text: String) -> Label:
	var words := UiLook.label(34, UiLook.CREAM)
	words.text = text
	words.position = Vector2(48, 92)
	movie.add_child(words)
	return words


## A point in front of the first house, this far before the middle of it.
func _porch(before: float) -> Vector3:
	var angle := TAU / 6.0 * (_street.order().find(HOUSE) + 1)
	return Vector3(sin(angle), 0, cos(angle)) * (StreetSet.HOUSE_DISTANCE - before)


## Words in the middle of the screen: pairs of text, size and color.
func _card(...lines: Array) -> Control:
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	movie.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", -8)
	center.add_child(stack)
	for line: Array in lines:
		var words := UiLook.label(line[1], line[2])
		words.add_theme_constant_override("outline_size", 6 + line[1] / 6)
		words.text = line[0]
		stack.add_child(words)
	return center
