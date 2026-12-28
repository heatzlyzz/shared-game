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

@onready var _street: StreetSet = $StreetSet


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	add_child(_sounds)
	add_child(movie)
	var info: Dictionary = Houses.ALL[HOUSE]
	_grandpa = HomeownerModel.new(info["pajamas"])
	_dog = DogModel.new(info["fur"])
	_pickle.mesh = Grabbable.ItemModels.get_mesh(PICKLE)
	for actor: Node3D in [_burglar, _grandpa, _dog, _pickle]:
		add_child(actor)
		actor.hide()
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
	movie.begin()
	_sounds.start_loop("night_ambience", -14.0)
	_sounds.start_loop("sneaky_music", -11.0)
	await _the_street()
	await _the_front_page()
	await _the_truck()
	await _the_plan()
	await _the_way_there()
	await _the_porch()
	await _the_title()
	Career.seen_intro = true
	Career.save()
	if is_rerun:
		is_rerun = false
		Settings.curtain.change_scene(Net.MENU)
	else:
		Net.go_to_street()


func _the_street() -> void:
	_street.truck.hide()
	var studio := _card(["presents", 24, UiLook.CREAM])
	var logo := TextureRect.new()
	logo.texture = preload("res://main/logos/afterblitz.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(520, 300)
	var stack := studio.get_child(0)
	stack.add_child(logo)
	stack.move_child(logo, 0)
	var show_card := func(part: float): studio.modulate.a = smoothstep(0.08, 0.2, part) * (1.0 - smoothstep(0.72, 0.85, part))
	await movie.shoot(4.6, Vector3(-7, 12.5, 25), Vector3(-1.5, 5.2, 18), Vector3(0, 1, -4), Vector3(1, 2.2, -8), 46, 42, show_card)
	studio.queue_free()


func _the_front_page() -> void:
	if movie.is_skipped:
		return
	var holder := CenterContainer.new()
	movie.add_child(holder)
	movie.move_child(holder, 0)
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.04, 0.1, 0.72)
	movie.add_child(shade)
	movie.move_child(shade, 0)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var paper := Newspaper.new(Career.look)
	holder.add_child(paper)
	await get_tree().process_frame
	paper.arrive()
	_sounds.play("whoosh", -3.0)
	await movie.wait(3.3)
	if not movie.is_skipped:
		paper.apologize()
		_sounds.play("bump_hard", -4.0)
	await movie.wait(1.6)
	await movie.fade(true, 0.25)
	holder.queue_free()
	shade.queue_free()


func _the_truck() -> void:
	if movie.is_skipped:
		return
	var truck := _street.truck
	var parked := truck.position
	truck.show()
	truck.rotation.y = PI
	_sounds.play("truck_start", -2.0)
	movie.fade(false, 0.3)
	var drive := func(part: float):
		var rolled := 1.0 - pow(1.0 - part, 2.2)
		truck.position = Vector3(parked.x, 0.02 * absf(sin(rolled * 40.0)), lerpf(37.0, 17.6, rolled))
		# It dips when it stops.
		truck.rotation.x = -0.03 * smoothstep(0.75, 0.9, part) * (1.0 - smoothstep(0.92, 1.0, part))
	await movie.shoot(3.4, Vector3(0.4, 0.7, 10.6), Vector3(-0.6, 1.1, 10.2), Vector3(4.2, 1.6, 22), Vector3(4.4, 1.7, 16.5), 48, 44, drive)
	truck.position = parked
	truck.rotation = Vector3.ZERO


func _the_plan() -> void:
	if movie.is_skipped:
		return
	var at := Vector3(4.7, 0, 12.9)
	_burglar.position = at
	_burglar.rotation.y = PI
	_burglar.show()
	_pickle.show()
	_burglar.face.mood = "worried"
	_burglar.face.target = at + Vector3(0, 0.95, -0.5)
	movie.focus(4.0)
	movie.say("One stolen pickle. Very heavy on the conscience.", 2.4)
	await movie.shoot(2.5, at + Vector3(1.15, 1.3, -2.1), at + Vector3(0.95, 1.38, -1.75), at + Vector3.UP * 1.1, at + Vector3.UP * 1.25, 40, 36)
	if movie.is_skipped:
		return
	_burglar.face.mood = "happy"
	_burglar.face.target = Vector3(12.9, 1.5, 7.4)
	movie.say("Tonight, everything goes back. Exactly where it was.", 2.4, UiLook.SUN)
	await movie.shoot(2.5, at + Vector3(0.75, 1.45, -1.75), at + Vector3(0.6, 1.45, -1.55), at + Vector3.UP * 1.35, at + Vector3.UP * 1.38, 38, 34)


func _the_way_there() -> void:
	if movie.is_skipped:
		return
	var goal := _porch(7.0)
	var start := goal + (Vector3(4.7, 0, 13.2) - goal).normalized() * 5.2
	var way := (goal - start).normalized()
	_burglar.face.mood = "sly"
	_burglar.face.target = Vector3.INF
	_burglar.rotation.y = atan2(way.x, way.z)
	_is_sneaking = true
	_speed = 1.15
	movie.focus(0.0)
	var walk := func(part: float): _burglar.position = start.lerp(goal, part)
	var aside := way.cross(Vector3.UP)
	await movie.shoot(4.5, start + way * 3.2 + aside * -2.4 + Vector3.UP * 0.8, goal + way * 1.6 + aside * -2.6 + Vector3.UP * 1.0, start + Vector3.UP * 0.8, goal + Vector3.UP * 0.8, 44, 42, walk)
	_speed = 0.0


func _the_porch() -> void:
	if movie.is_skipped:
		return
	var out := _porch(1.0).normalized()
	var grandpa_at := _porch(3.75)
	_grandpa.position = grandpa_at + Vector3.UP * 0.3
	_grandpa.rotation.y = atan2(-out.x, -out.z)
	_dog.position = grandpa_at + out.cross(Vector3.UP) * 0.62 - out * 0.3 + Vector3.UP * 0.3
	_dog.rotation.y = _grandpa.rotation.y
	_grandpa.show()
	_dog.show()
	var burglar_at := grandpa_at - out * 3.0
	_burglar.position = burglar_at
	_burglar.rotation.y = atan2(out.x, out.z)
	_burglar.face.target = grandpa_at + Vector3.UP * 1.75
	_grandpa.face.target = burglar_at + Vector3.UP * 1.3
	_dog.face.target = burglar_at + Vector3.UP * 0.9
	_dog.face.mood = "angry"
	_grandpa.face.mood = "sleepy"
	_burglar.hide()
	_pickle.hide()
	_sounds.play("door", -2.0)
	_sounds.stop_loop("sneaky_music")
	movie.say("Grandpa Gus: Who goes there?!", 2.2, UiLook.SKY)
	var side := out.cross(Vector3.UP)
	var wake := func(part: float): _grandpa.face.mood = "sleepy" if part < 0.35 else "angry"
	await movie.shoot(2.4, grandpa_at - out * 3.1 + side * 0.9 + Vector3.UP * 0.9, grandpa_at - out * 2.3 + side * 0.6 + Vector3.UP * 1.5, grandpa_at + side * 0.42 + Vector3.UP * 0.72, grandpa_at + side * 0.15 + Vector3.UP * 1.5, 46, 40, wake)
	if movie.is_skipped:
		return
	_is_sneaking = false
	_burglar.face.mood = "scared"
	_burglar.show()
	_pickle.show()
	_sounds.play("alert", -3.0)
	await movie.shoot(1.3, burglar_at + out * 2.3 + side * 0.4 + Vector3.UP * 1.45, burglar_at + out * 1.7 + side * 0.3 + Vector3.UP * 1.45, burglar_at + Vector3.UP * 1.2, burglar_at + Vector3.UP * 1.32, 44, 34)
	if movie.is_skipped:
		return
	_burglar.face.mood = "happy"
	movie.say("Uh... pickle delivery?", 2.0, UiLook.SUN)
	await movie.shoot(2.0, burglar_at + out * 1.7 + side * 0.3 + Vector3.UP * 1.45, burglar_at + out * 1.66 + side * 0.3 + Vector3.UP * 1.45, burglar_at + Vector3.UP * 1.32, burglar_at + Vector3.UP * 1.32, 34)


func _the_title() -> void:
	if movie.is_skipped:
		return
	_burglar.hide()
	_pickle.hide()
	_grandpa.hide()
	_dog.hide()
	_title = _card(["THE", 44, Color.WHITE], ["UN-BURGLARS", 104, UiLook.SUN], ["Steal nothing. Put everything back.", 25, UiLook.CREAM])
	_sounds.play("perfect", -2.0)
	UiLook.pop(_title, 0.45)
	await movie.shoot(3.6, Vector3(0, 2.2, 15.5), Vector3(0, 4.6, 16.5), Vector3(0, 3.0, 0), Vector3(0, 8.5, 0), 50, 48)
	await movie.fade(true, 0.3)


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
