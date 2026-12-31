class_name Player
extends CharacterBody3D
## First-person un-burglar: walk, sneak, pick up, set down, throw, flashlight.

signal grabbed(item: Grabbable)
signal released(item: Grabbable)
## Ducked and jumped aside.
signal weaved
signal placed(item: Grabbable)
signal thrown(item: Grabbable)
signal dropped(item: Grabbable)
signal stepped(sneaking: bool)
## Fell on the stairs (true), and every bump after that (false).
signal tumbled(is_first: bool)
## Came down after falling this many meters. "is_tough" is somebody who does not mind.
signal landed(drop: float, is_tough: bool)
## In through the window on the zipline. Perfect is without ever leaning too far.
signal rode_in(is_perfect: bool)
## Something gave them a fright: 1 is a scream, less is a shiver.
signal startled(strength: float)
## Something too big for one pair of hands. HeavyLifting answers by setting "hauling".
signal wants_to_haul(item: Grabbable)
signal wants_to_let_go

const CameraFeel := preload("res://shared/effects/camera_feel.gd")
const HandsView := preload("res://shared/effects/hands_view.gd")
const Highlight := preload("res://shared/effects/highlight.gd")

const WALK_SPEED := 3.2
const SNEAK_SPEED := 1.4
## How far the head turns while hiding.
const HIDDEN_TURN := 0.75
const HIDDEN_NOD := 0.38
## How long slipping in or out of a hiding place takes. It is dark in the middle, and then the inside appears.
const SLIP_SECONDS := 0.46
## A slow frame must not skip the dark part in the middle, so there is always a picture before and after the inside appears.
const SLIP_STOPS: Array[float] = [0.4, 0.55]
const RUN_SPEED := 5.0
## What the skills "tiptoe" and "quick" do.
const TIPTOE := 1.35
const QUICK := 1.15
const SUGAR_PACE := 1.35
## What "arms" does to how far the hands reach.
const LONG_ARMS := 1.35
## The grabby arm from the shop reaches this much further.
const CLAW := 1.6
## Both together: long, but not across the whole room.
const BOTH_ARMS := 1.8
const MOUSE_SENSITIVITY := 0.0025
const THROW_SPEED := 6.0
## A throw to a friend may be a bit faster.
const PASS_SPEED := 9.0
const HOLD_STRENGTH := 14.0
const MAX_HOLD_DISTANCE := 1.8
## Something that lags behind this long is stuck, and slips out of the hands. A quick turn does not count.
const LOWEST_HOLD := 0.07
const SLIP_AWAY_SECONDS := 0.3
const WEDGED_SECONDS := 0.3
const STEP_LENGTH := 1.3
## How fast one or two people move with something big, and how tight they hold on to it.
const DRAG_PACE := 0.5
const SNEAKY_DRAG_PACE := 0.8
const TEAM_PACE := 0.8
const HAUL_ROOM := Vector2(0.2, 0.62)
const HAUL_PULL := 5.0
const STAND_HEIGHT := 1.55
const CROUCH_HEIGHT := 0.7
const FOLLOW_OFFSET := Vector3(0.55, 1.75, 0.0)
const FOLLOW_DISTANCE := 3.4
## Closer than this, the camera would look through the burglar.
const NEAREST := 1.0
const SPEED_UP := 26.0
## A floor steeper than this is a staircase. How likely each step on it goes wrong, and for how long after a fall everybody holds on tight.
const STAIRS := 0.94
const SLIP_DOWN := 0.06
const SLIP_UP := 0.035
const HANDS_FULL := 1.5
const SURE_SECONDS := 14.0
const TUMBLE_SPEED := 3.6
const BUMP_SECONDS := 0.36
## A quick step aside, with the head down.
const WEAVE_SECONDS := 0.3
const WEAVE_REST := 0.75
## Falling: up to here nothing happens, up to there it hurts a little, and further down it is head over heels.
const SAFE_DROP := 1.6
const BIG_DROP := 2.8
## After a knock with the bat only a real fall hurts on top of it.
const KNOCKED_DROP := 2.2
## Limping: how fast, and for how long after a small and a big fall.
const LIMP_PACE := 0.55
const LIMP_SECONDS := Vector2(4.0, 8.0)
const LIMP_DIP := 0.05
const FLY_SPEED := 6.0
const FLY_FAST := 16.0
const FLY_HIGHEST := 40.0
const WEAVE_SPEED := 6.2
const WEAVE_TILT := 0.2

## Shows the burglar from behind, for walking around outside.
@export var third_person := false

var held_item: Grabbable
## One end of something big, how many people hold it, and half its length.
var hauling: Grabbable
## Returns the friend who would catch a throw now, or null.
var pass_to := Callable()
var haul_hands := 1
var haul_reach := 0.0
## Whoever has the photos in their hands can not carry small things, but still help with big ones.
var has_full_hands := false
## Turned off while the photo or the results are on screen.
var can_act := true:
	set(value):
		can_act = value
		if value and hands:
			hands.refresh()
var is_sneaking := false
## On the way through a window.
var is_climbing := false
## Faster or slower than usual, for a whole night.
var pace := 1.0
var _held_for := 0.0
## In a wardrobe, or under a bed.
var is_hidden := false
## Through walls and all. Only dev mode does this.
var is_flying := false
## Something close that a click takes without looking right at it. Returns a Grabbable or null.
var snatch: Callable
var _hidden_yaw := 0.0
## 0 to 1 while slipping in or out, and where the camera came from.
var slip := 1.0
## Seconds of trying to walk without getting anywhere.
var _going_nowhere := 0.0
## The highest the feet have been since they last stood on something. A fall that is_safe does not count.
var _highest := 0.0
var _is_safe := true
## Seconds left of walking with a sore foot.
var limp := 0.0
## Seconds of cold pizza left in the legs.
var sugar := 0.0
## Seconds left of a hero's landing. Nobody walks meanwhile.
var _posing := 0.0
## While riding the zipline, and how far they tip over: 1 is all the way to the right, more is by one hand.
var ride: ZipRide
var tilt := 0.0
## Out of a hiding place, the body has to arrive first. Solid at once, it would sweep things off the desk on its way.
var _steps_to_solid := 0
var _slip_from := Transform3D.IDENTITY
var _slip_pitch := 0.0
## How well the feet hold on the floor. Ice makes it small.
var grip := 1.0
## Steps taken so far, with the part of the next one.
var stride := 0.0
## The picture finish. Set grade.danger when somebody is awake.
var grade := ScreenGrade.new()
var hands: HandsView
## Third person: half sideways, so that the work is not hidden behind the back.
const WORK_TURN := -1.05
## The funny move being done, or "", and who takes care of it.
var emote := ""
var emotes := EmoteView.new()
## Something both hands are busy with, one of Emotes.WORK. Nobody walks meanwhile.
var work := ""
## Third person: turn to where the camera looks.
var is_aiming := false
## Seconds since the fall began, below 0 on two feet.
var _tumbling := -1.0
var _tumble_way := Vector3.ZERO
var _next_bump := 0.0
var _sure_feet := 0.0
## Seconds since the last step aside began, which way it went, and the side it leans to.
var _weaving := 10.0
var _weave_way := Vector3.ZERO
var _weave_side := 1.0
## Asked first. When it returns false, they stay where they are.
var can_weave := Callable()
## Only for whoever bought them.
var goggles: NightGoggles

var _walked := 0.0
## How long the held item has been too far away.
var _lagging := 0.0
## Eye height, and where the last physics step began and ended. The picture glides between those.
var _eyes := STAND_HEIGHT
var _step_from := Vector3.ZERO
var _step_to := Vector3.ZERO
var _distance := FOLLOW_DISTANCE
var _follow_shape := SphereShape3D.new()
var _crouch := 0.0
var _avatar: Avatar
var _highlight := Highlight.new()

@onready var _shape: CollisionShape3D = $Shape
@onready var camera: Camera3D = $Camera
@onready var ray: RayCast3D = $Camera/Ray
@onready var hold_point: Marker3D = $Camera/HoldPoint
@onready var flashlight: SpotLight3D = $Camera/Flashlight
@onready var place_marker: MeshInstance3D = $PlaceMarker
@onready var crosshair: Control = $HUD/Crosshair
@onready var hint: Label = $HUD/Hint


func _ready() -> void:
	add_to_group("player")
	hint.add_theme_stylebox_override("normal", UiLook.paper("note"))
	hint.add_theme_color_override("font_color", UiLook.INK)
	hint.add_theme_constant_override("outline_size", 0)
	_follow_shape.radius = 0.22
	# Layer 2 is for thin things like lamp posts, which the street camera ignores.
	collision_mask |= 2
	# Feet stay on the stairs on the way down.
	floor_snap_length = 0.3
	floor_constant_speed = true
	add_child(grade)
	var feel := CameraFeel.new()
	feel.player = self
	add_child(feel)
	emotes.player = self
	add_child(emotes)
	if third_person:
		_avatar = Avatar.new()
		_avatar.rotation.y = PI
		add_child(_avatar)
		change_clothes()
		flashlight.hide()
		crosshair.hide()
		return
	hands = HandsView.new()
	hands.player = self
	camera.add_child(hands)
	placed.connect(_show_puff)
	if Gear.has("claw"):
		ray.target_position *= BOTH_ARMS if Skills.has("arms") else CLAW
	elif Skills.has("arms"):
		ray.target_position *= LONG_ARMS
	if Gear.has("goggles"):
		goggles = NightGoggles.new(grade)
		camera.add_child(goggles)


## After visiting the wardrobe or the shop.
func change_clothes() -> void:
	if _avatar:
		_avatar.set_look(Career.look)


func _process(delta: float) -> void:
	var glide := _glide()
	if third_person:
		_avatar.position = global_basis.inverse() * glide
		_follow(delta, global_position + glide)
	else:
		if slip < 1.0:
			_slip(delta, glide)
		else:
			camera.position = Vector3(0, _eyes, 0) + global_basis.inverse() * glide
	var target := look_target()
	crosshair.is_open = target != null
	_highlight.update(target, delta)


func _unhandled_input(event: InputEvent) -> void:
	if not can_act:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if not Pointer.is_settled() or slip < 1.0:
			return
		if emote != "":
			emotes.look(event.relative * MOUSE_SENSITIVITY * Career.mouse_speed)
			return
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY * Career.mouse_speed)
		camera.rotation.x = clampf(camera.rotation.x - event.relative.y * MOUSE_SENSITIVITY * Career.mouse_speed, -1.1 if third_person else -1.5, 0.5 if third_person else 1.5)
		if is_hidden:
			# There is no room to turn around in here.
			rotation.y = _hidden_yaw + clampf(angle_difference(_hidden_yaw, rotation.y), -HIDDEN_TURN, HIDDEN_TURN)
			camera.rotation.x = clampf(camera.rotation.x, -HIDDEN_NOD, HIDDEN_NOD)
	elif emote != "" and not Emotes.FALLS.has(emote) and event is InputEventMouseButton:
		emotes.stop()
	elif event.is_action_pressed("grab"):
		if hauling:
			wants_to_let_go.emit()
		elif held_item:
			put_down()
		else:
			grab()
	elif event.is_action_pressed("throw") and held_item:
		var friend: Node3D = pass_to.call() if pass_to.is_valid() else null
		release(Catches.lob(held_item.global_position, Catches.chest(friend)) if friend else -camera.global_basis.z * THROW_SPEED)
	elif event.is_action_pressed("dodge") and not event.is_echo():
		weave()
	elif event.is_action_pressed("flashlight") and not third_person and not is_hidden:
		flashlight.visible = not flashlight.visible
	elif event.is_action_pressed("goggles") and goggles:
		goggles.is_on = not goggles.is_on
		if goggles.is_on:
			flashlight.hide()


## From where the body is to where it should be seen between two physics steps.
func _glide() -> Vector3:
	if not global_position.is_equal_approx(_step_to) or _step_from.distance_to(_step_to) > 0.6:
		return Vector3.ZERO
	return _step_from.lerp(_step_to, Engine.get_physics_interpolation_fraction()) - _step_to


## Where the feet are in the picture that is being drawn.
func seen_position() -> Vector3:
	return global_position + _glide()


func _physics_process(delta: float) -> void:
	if not is_climbing and global_position.distance_to(_step_to) > 0.3:
		_is_safe = true # put here by the game
	_step_from = global_position
	_move(delta)
	_watch_fall()
	_step_to = global_position


## Remembers how high they were, and notices when the floor arrives.
func _watch_fall() -> void:
	if third_person or is_flying or is_hidden or _steps_to_solid > 0:
		_is_safe = true
	elif is_on_floor() and (not is_climbing or is_tumbling()):
		var drop := _highest - global_position.y
		var was_safe := _is_safe
		_highest = global_position.y
		_is_safe = false
		if not was_safe and drop > (KNOCKED_DROP if is_tumbling() else SAFE_DROP):
			_land(drop)
		elif emote == "drop":
			emotes.stop()
	elif is_climbing and not is_tumbling():
		_highest = global_position.y
		_is_safe = false
	else:
		_highest = maxf(_highest, global_position.y)


## A small fall leaves a sore foot, a big one goes on head over heels.
func _land(drop: float) -> void:
	var is_tough := Burglars.mine() == "heat"
	var way := velocity * Vector3(1, 0, 1)
	if is_tough:
		emotes.stop()
		if drop > BIG_DROP and not is_tumbling():
			_posing = Emotes.FALLS["hero"]["seconds"]
			velocity = Vector3.ZERO
			emotes.fall("hero")
	else:
		limp = LIMP_SECONDS.y if drop > BIG_DROP else maxf(limp, LIMP_SECONDS.x)
		if is_tumbling():
			pass
		elif drop > BIG_DROP:
			_start_fall(way.normalized() if way.length() > 0.2 else -global_basis.z, true)
		else:
			emotes.stop()
	landed.emit(drop, is_tough)


## Lets go of something high up. Gravity does the rest.
func drop(push: Vector3) -> void:
	is_climbing = false
	velocity = push
	_highest = global_position.y
	_is_safe = false
	emotes.fall("drop")


func _move(delta: float) -> void:
	_sure_feet -= delta
	_weaving += delta
	limp = maxf(0.0, limp - delta)
	if ride:
		ride.step(delta)
	if not third_person:
		camera.rotation.z = -_weave_side * WEAVE_TILT * sin(PI * clampf(_weaving / (WEAVE_SECONDS * 1.6), 0.0, 1.0))
	if is_tumbling():
		_tumble(delta)
		return
	if is_flying:
		_fly(delta)
		return
	if is_climbing or is_hidden:
		velocity = Vector3.ZERO
		is_sneaking = true
		if is_climbing:
			_update_height(delta)
		_carry_held_item()
		_update_hint(delta)
		return
	if _steps_to_solid > 0:
		_steps_to_solid -= 1
		_shape.disabled = _steps_to_solid > 0
		return
	var input := Vector2.ZERO
	if can_act:
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if _posing > 0.0:
		_posing -= delta
		if _posing <= 0.0:
			emotes.stop()
	if work != "" or _posing > 0.0 or emote == "drop":
		input = Vector2.ZERO
	var direction := global_basis * Vector3(input.x, 0.0, input.y)
	is_sneaking = can_act and work == "" and Input.is_action_pressed("sneak")
	var speed := RUN_SPEED
	if is_sneaking:
		speed = SNEAK_SPEED * (TIPTOE if Skills.has("tiptoe") else 1.0) * {"cat": Burglars.SNEAK, "baker": Burglars.ROUND_TIPTOE}.get(Burglars.mine(), 1.0)
	elif not third_person:
		speed = WALK_SPEED * (QUICK if Skills.has("quick") else 1.0) * Burglars.WALK.get(Burglars.mine(), 1.0)
	sugar = maxf(0.0, sugar - delta)
	speed *= pace * (SUGAR_PACE if sugar > 0.0 else 1.0) * _haul_pace() * (LIMP_PACE if limp > 0.0 and not is_sneaking else 1.0)
	var flat := Vector2(velocity.x, velocity.z)
	# On ice it is easy to get going, and hard to stop or turn.
	var hold := maxf(grip, 0.35) if input != Vector2.ZERO and flat.length() < 1.8 else grip
	flat = flat.move_toward(Vector2(direction.x, direction.z) * speed, SPEED_UP * hold * delta)
	if emote != "drop":
		velocity.x = flat.x
		velocity.z = flat.y
	if _weaving < WEAVE_SECONDS:
		is_sneaking = true
		var fast := _weave_way * WEAVE_SPEED * (1.0 - 0.6 * _weaving / WEAVE_SECONDS)
		velocity.x = fast.x
		velocity.z = fast.z
	if hauling:
		_hold_on()
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	_going_nowhere = _going_nowhere + delta if input != Vector2.ZERO and global_position.distance_to(_step_from) < 0.001 else 0.0
	if _going_nowhere > WEDGED_SECONDS:
		_going_nowhere = 0.0
		_wriggle_free()
	if not third_person:
		_update_height(delta)
	_count_steps(delta)
	_carry_held_item()
	_update_hint(delta)


func start_flying() -> void:
	if is_climbing or is_hidden or is_tumbling() or hauling or work != "" or slip < 1.0:
		return
	emotes.stop()
	is_flying = true
	_shape.disabled = true


## Only where there is room to stand and a floor below. False when there is not.
func stop_flying() -> bool:
	var space := get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _shape.shape
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	query.transform = Transform3D(Basis.IDENTITY, global_position + _shape.position + Vector3.UP * 0.05)
	var down := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.5, global_position + Vector3.DOWN * 80.0, collision_mask, [get_rid()])
	if not space.intersect_shape(query, 1).is_empty() or space.intersect_ray(down).is_empty():
		return false
	is_flying = false
	_shape.disabled = false
	velocity = Vector3.ZERO
	return true


## Where the camera looks, with Space and Ctrl for up and down. Makes no sound.
func _fly(delta: float) -> void:
	is_sneaking = true
	var way := Vector3.ZERO
	if can_act:
		var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		way = camera.global_basis * Vector3(input.x, 0.0, input.y)
		way.y += float(Input.is_physical_key_pressed(KEY_SPACE)) - float(Input.is_physical_key_pressed(KEY_CTRL))
	velocity = velocity.move_toward(way.limit_length() * (FLY_FAST if Input.is_action_pressed("sneak") else FLY_SPEED), 60.0 * delta)
	global_position += velocity * delta
	global_position.y = clampf(global_position.y, 0.02, FLY_HIGHEST)
	_update_height(delta)
	_carry_held_item()
	_update_hint(delta)


## Rushing on the stairs can go wrong, on the way down more than on the way up. Sneaking is always safe.
func _maybe_slip() -> void:
	var slope := get_floor_normal()
	if third_person or is_sneaking or hauling or emote != "" or _sure_feet > 0.0 or slope.y > STAIRS or slope.y < 0.6:
		return
	var is_going_down := velocity.dot(Vector3(slope.x, 0, slope.z)) > 0.0
	if randf() < (SLIP_DOWN if is_going_down else SLIP_UP) * (HANDS_FULL if held_item else 1.0):
		tumble(is_going_down)


## Ducks and jumps to the side, or wherever they were walking.
func weave() -> void:
	if is_flying or third_person or _weaving < WEAVE_REST or is_hidden or is_tumbling() or slip < 1.0:
		return
	if can_weave.is_valid() and not can_weave.call():
		return
	if ride or _posing > 0.0 or emote == "drop":
		return
	if hauling:
		wants_to_let_go.emit()
	if is_climbing: # through a window: pulling the head in has to do
		_weaving = 0.0
		weaved.emit()
		return
	emotes.stop()
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if input == Vector2.ZERO:
		input = Vector2(-_weave_side, 0) # the other way than last time
	_weave_side = signf(input.x) if absf(input.x) > 0.1 else -_weave_side
	_weave_way = (global_basis * Vector3(input.x, 0, input.y)).normalized()
	_weaving = 0.0
	weaved.emit()


## Something hit them so hard that they fly over backwards, away from it.
func knock_over(way: Vector3) -> void:
	if is_tumbling() or is_hidden:
		return
	if is_climbing: # half through a window, that has to be enough
		return
	_start_fall(way.normalized() if way.length() > 0.05 else global_basis.z, false)


## Head over heels down the slope under the feet.
func tumble(is_going_down: bool) -> void:
	var slope := get_floor_normal() * Vector3(1, 0, 1)
	_start_fall(slope.normalized() if slope.length() > 0.05 else -global_basis.z * (1.0 if is_going_down else -1.0), is_going_down)
	tumbled.emit(true)


func _start_fall(way: Vector3, is_going_down: bool) -> void:
	_tumble_way = way
	_tumbling = 0.0
	_next_bump = 0.0
	_sure_feet = SURE_SECONDS
	is_climbing = true
	if held_item:
		var item := held_item
		release()
		dropped.emit(item)
	# Rolls straight down the stairs, however they were running.
	rotation.y = atan2(-_tumble_way.x, -_tumble_way.z) + (0.0 if is_going_down else PI)
	emotes.fall("tumble" if is_going_down else "tumble_back")


func is_tumbling() -> bool:
	return _tumbling >= 0.0


func _tumble(delta: float) -> void:
	_tumbling += delta
	var pace_ := TUMBLE_SPEED * (1.0 - smoothstep(Emotes.ROLL_SECONDS * 0.75, Emotes.ROLL_SECONDS, _tumbling))
	var is_steep := is_on_floor() and get_floor_normal().y < STAIRS
	if not is_steep:
		pace_ *= 0.45
	velocity = Vector3(_tumble_way.x * pace_, velocity.y, _tumble_way.z * pace_)
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	_next_bump += delta
	if _next_bump > BUMP_SECONDS and _tumbling < Emotes.ROLL_SECONDS:
		_next_bump = 0.0
		tumbled.emit(false)
	if _tumbling > Emotes.FALLS["tumble"]["seconds"]:
		_tumbling = -1.0
		is_climbing = false
		velocity = Vector3.ZERO
		emotes.stop()


func _haul_pace() -> float:
	if hauling == null:
		return 1.0
	if haul_hands > 1:
		return 1.0 if is_sneaking else TEAM_PACE
	return SNEAKY_DRAG_PACE if is_sneaking else DRAG_PACE


## Nobody walks away from their end of the piano, or into it.
func _hold_on() -> void:
	var way := (hauling.global_position - global_position) * Vector3(1, 0, 1)
	var far := way.length()
	if far < 0.05:
		return
	way /= far
	var reach := haul_reach
	if reach == 0.0: # alone, any side will do
		reach = lerpf(hauling.half_depth(), hauling.half_length(), absf(way.dot(hauling.global_basis.x)))
	var toward := velocity.dot(way)
	var most := far - reach
	if most > HAUL_ROOM.y:
		velocity += way * (maxf(toward, (most - HAUL_ROOM.y) * HAUL_PULL) - toward)
	elif most < HAUL_ROOM.x:
		velocity += way * (minf(toward, (most - HAUL_ROOM.x) * HAUL_PULL) - toward)


## Squeezed in between furniture, the physics engine sometimes allows no way out at all. Then this finds the nearest free spot.
func _wriggle_free() -> void:
	var ways: Array = range(16).map(func(i: int): return Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 16.0))
	if ways.any(func(way: Vector3): return not test_move(global_transform, way * 0.1)):
		return
	var space := get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _shape.shape
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	for step in 10:
		for way: Vector3 in ways:
			var at := global_position + way * 0.1 * (step + 1)
			query.transform = Transform3D(Basis.IDENTITY, at + _shape.position + Vector3.UP * 0.05)
			if not space.intersect_shape(query, 1).is_empty():
				continue
			# Never to the other side of a wall.
			var line := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.9, at + Vector3.UP * 0.9, collision_mask, [get_rid()])
			if space.intersect_ray(line).is_empty():
				global_position = at + Vector3.UP * 0.02
				velocity = Vector3.ZERO
				return


## Moves along the points, over whatever is in the way. With a push at the end they jump off there.
func climb(points: PackedVector3Array, seconds: float, push := Vector3.ZERO) -> void:
	is_climbing = true
	var curve := Curve3D.new()
	for i in points.size():
		var along := Vector3.ZERO
		if i > 0 and i < points.size() - 1:
			along = (points[i + 1] - points[i - 1]) / 6.0
		curve.add_point(points[i], -along, along)
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_method(func(part: float): global_position = curve.sample_baked(part * curve.get_baked_length(), true), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		is_climbing = false
		velocity = push)


## Hangs from the zipline from now on. The ride decides where they are, until end_ride().
func begin_ride(what: ZipRide) -> void:
	ride = what
	tilt = 0.0
	is_climbing = true
	camera.rotation.x = 0.0
	emotes.fall("zip")


func end_ride() -> void:
	ride = null
	tilt = 0.0
	emotes.stop()


## With both hands up, whatever they carry is clamped between the knees.
static func between_knees(who: Node3D) -> Vector3:
	return who.global_position + who.global_basis * Vector3(0.28 * who.tilt, 0.34, -0.2)


## On a bench, facing its +Z. Only in the street.
func sit(place: Transform3D) -> void:
	is_climbing = true
	_jump_to(place.origin)


## One arm goes up to throw a snowball.
func throw_pose(is_up: bool) -> void:
	if _avatar:
		_avatar.one_arm = is_up
		_avatar.gesture = "lob" if is_up else ""


## A point on the inside of a glove. See Avatar.palm.
func palm(side: String, far := 0.8) -> Vector3:
	return _avatar.palm(side, far)


## Where the body is and which way it faces (+Z), as drawn.
func body_frame() -> Transform3D:
	return _avatar.get_global_transform_interpolated() if _avatar else get_global_transform_interpolated()


func get_up() -> void:
	is_climbing = false
	_jump_to(global_position + Basis(Vector3.UP, _avatar.seat_turn) * Vector3(0, 0, 0.85))


## Sits down facing this way, or gets up with NAN.
func seat(turn: float) -> void:
	_avatar.seat_turn = turn


## Disappears into a hiding spot, looking along -Z of view.
func hide_in(view: Transform3D, eyes: float) -> void:
	if is_tumbling(): # carried off before they could get up
		_tumbling = -1.0
		is_climbing = false
		emotes.stop()
	_start_slip(0.0)
	is_hidden = true
	# Whoever is under the desk must not shove the things on top of it.
	_shape.disabled = true
	flashlight.hide()
	if hands:
		hands.hide()
	_jump_to(view.origin)
	rotation.y = view.basis.get_euler().y
	_hidden_yaw = rotation.y
	_eyes = eyes


func come_out(at: Vector3) -> void:
	_start_slip(camera.rotation.x)
	is_hidden = false
	_jump_to(at)
	_steps_to_solid = 2
	_crouch = 1.0
	_eyes = CROUCH_HEIGHT
	if hands:
		hands.show()


## How dark it is while slipping in or out. Completely dark for a moment in the middle.
func slip_dark() -> float:
	return smoothstep(0.0, 0.34, slip) * (1.0 - smoothstep(0.62, 1.0, slip)) if slip < 1.0 else 0.0


func _start_slip(pitch: float) -> void:
	_slip_from = camera.global_transform
	_slip_pitch = pitch
	slip = 0.0


## The camera moves over by itself, and looks where the player will look.
func _slip(delta: float, glide: Vector3) -> void:
	var next := minf(1.0, slip + delta / SLIP_SECONDS)
	for stop in SLIP_STOPS:
		if slip < stop and next > stop:
			next = stop
			break
	slip = next
	var goal := global_transform * Transform3D(Basis(Vector3.RIGHT, _slip_pitch), Vector3(0, _eyes, 0) + global_basis.inverse() * glide)
	camera.global_transform = _slip_from.interpolate_with(goal, smoothstep(0.0, 1.0, slip))
	if slip >= 1.0:
		camera.transform = Transform3D(Basis.from_euler(Vector3(_slip_pitch, 0, 0)), camera.position)


## Moves at once, without gliding there.
func _jump_to(at: Vector3) -> void:
	global_position = at
	velocity = Vector3.ZERO
	_step_from = at
	_step_to = at


func grab() -> void:
	if is_hidden:
		return
	var target := ray.get_collider() as Grabbable
	if target == null and snatch.is_valid():
		target = snatch.call()
	if target == null:
		return
	if target.is_big:
		_highlight.clear()
		wants_to_haul.emit(target)
		return
	if has_full_hands:
		return
	_hold(target)
	grabbed.emit(target)


## Something a friend threw lands in these hands. False when they are busy after all.
func take(item: Grabbable) -> bool:
	if held_item or hauling or is_hidden or is_climbing:
		return false
	_hold(item)
	return true


func _hold(item: Grabbable) -> void:
	_highlight.clear()
	held_item = item
	_held_for = 0.0
	_lagging = 0.0
	add_collision_exception_with(item)
	ray.add_exception(item)
	item.gravity_scale = 0.0
	item.sleeping = false


## Sets the item exactly where the player is looking, or drops it if that is not a flat surface.
func put_down() -> void:
	var item := held_item
	var has_surface := _is_looking_at_surface()
	var at := ray.get_collision_point()
	release()
	if not has_surface:
		dropped.emit(item)
		return
	# Moving a physics item only sticks when done in step with the physics engine.
	await get_tree().physics_frame
	if is_instance_valid(item):
		item.set_down(at, rotation.y)
		placed.emit(item)


func release(throw_velocity := Vector3.ZERO) -> void:
	var item := held_item
	held_item = null
	if not is_instance_valid(item):
		return
	remove_collision_exception_with(item)
	ray.remove_exception(item)
	item.gravity_scale = 1.0
	if throw_velocity != Vector3.ZERO:
		item.linear_velocity = throw_velocity
		thrown.emit(item)
	released.emit(item)


func _is_looking_at_surface() -> bool:
	return ray.is_colliding() and not ray.get_collider() is Grabbable and ray.get_collision_normal().y > 0.7


func _carry_held_item() -> void:
	if held_item == null:
		return
	if not is_instance_valid(held_item):
		held_item = null
		return
	var offset := hold_position() - held_item.global_position
	if is_climbing and not held_item.freeze:
		# Tucked under an arm: it does not get stuck behind the window sill.
		held_item.global_position = hold_position() if ride else hold_point.global_position
		held_item.linear_velocity = Vector3.ZERO
		return
	_lagging = _lagging + get_physics_process_delta_time() if offset.length() > MAX_HOLD_DISTANCE else 0.0
	if _lagging > SLIP_AWAY_SECONDS:
		_lagging = 0.0
		var item := held_item
		release()
		dropped.emit(item)
		return
	# A guest's copy is frozen: the job moves it, and it has no speed of its own.
	if held_item.freeze:
		return
	# Moving it with physics means it can still bump into things.
	held_item.linear_velocity = offset * HOLD_STRENGTH
	held_item.angular_velocity *= 0.8


func _update_hint(delta: float) -> void:
	$HUD.visible = can_act and not emotes.is_showing()
	var can_place := can_act and held_item != null and _is_looking_at_surface()
	if can_place:
		place_marker.show_at(held_item, ray.get_collision_point(), rotation.y, delta)
	else:
		place_marker.hide_ghost()
	if not can_act:
		hint.text = ""
	elif hauling:
		hint.text = "Left click: let go" if haul_hands > 1 else ("Left click: let go    A friend can take the other end!" if Net.players.size() > 1 else "Left click: let go    Sneaking drags it quietly")
	elif held_item:
		_held_for += delta
		# Everybody knows after a few seconds. Putting something down is worth saying again.
		var friend: Node3D = pass_to.call() if pass_to.is_valid() else null
		if friend:
			hint.text = "Right click: throw it to %s" % Net.players.get(friend.id, {}).get("name", "your friend")
		else:
			hint.text = "Left click: put it here" if can_place else ("Left click: drop    Right click: throw" if _held_for < 5.0 else "")
	else:
		_held_for = 0.0
		var target := look_target()
		hint.text = ""
		if target and target.is_big:
			hint.text = "Left click: grab one end of the %s" % target.item_name
		elif target:
			hint.text = "You hold the photos! Tell the others where it goes" if has_full_hands else "Left click: pick up the %s" % target.item_name
	hint.visible = hint.text != ""
	_place_hint()


## Under the crosshair when there is something to pick up, out of the way in the corner while carrying.
func _place_hint() -> void:
	var is_carrying := held_item != null or hauling != null
	var spot := 1.0 if is_carrying else 0.5
	hint.anchor_left = spot
	hint.anchor_right = spot
	hint.anchor_top = spot
	hint.anchor_bottom = spot
	hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN if is_carrying else Control.GROW_DIRECTION_BOTH
	hint.offset_right = -22.0 if is_carrying else 0.0
	hint.offset_left = hint.offset_right
	hint.offset_top = -152.0 if is_carrying else 46.0
	hint.offset_bottom = hint.offset_top + 36.0


func _count_steps(delta: float) -> void:
	if not is_on_floor():
		return
	_walked += Vector2(velocity.x, velocity.z).length() * delta
	stride += Vector2(velocity.x, velocity.z).length() * delta / STEP_LENGTH
	if _walked >= STEP_LENGTH:
		_walked -= STEP_LENGTH
		stepped.emit(is_sneaking)
		_maybe_slip()


func _update_height(delta: float) -> void:
	_crouch = move_toward(_crouch, 1.0 if is_sneaking else 0.0, delta * 4.7)
	_eyes = lerpf(STAND_HEIGHT, CROUCH_HEIGHT, smoothstep(0.0, 1.0, _crouch))


## The item that a click would pick up, or null.
func look_target() -> Grabbable:
	return ray.get_collider() as Grabbable if can_act and held_item == null and hauling == null and not third_person and not is_hidden else null


## Dust from under something that was just put down, once it has settled into place.
func _show_puff(item: Grabbable) -> void:
	var size: Vector3 = ItemKinds.ALL[item.kind]["size"]
	create_tween().tween_callback(func():
		if is_instance_valid(item):
			Effects.puff(get_parent(), item.global_position, size.x)).set_delay(0.09)


## Jumps out of their skin. Nobody walks any faster or slower for it.
func startle(strength: float) -> void:
	startled.emit(strength)


func eye_position() -> Vector3:
	return camera.global_position


func is_light_on() -> bool:
	return flashlight.visible


func hold_position() -> Vector3:
	if ride:
		return between_knees(self)
	var at := hold_point.global_position
	# Looking down while sneaking must not press it into the floor, that is loud.
	return Vector3(at.x, maxf(at.y, global_position.y + LOWEST_HOLD), at.z)


## Keeps the camera over the shoulder, out of walls, and lets it drift back slowly after a tight spot.
func _follow(delta: float, at: Vector3) -> void:
	var space := get_world_3d().direct_space_state
	var head := at + Vector3.UP * FOLLOW_OFFSET.y
	var pivot := head + global_basis * Vector3(FOLLOW_OFFSET.x, 0, FOLLOW_OFFSET.z) * _free_part(space, head, global_basis * Vector3(FOLLOW_OFFSET.x, 0, FOLLOW_OFFSET.z))
	var back := camera.global_basis.z * FOLLOW_DISTANCE
	var free := maxf(0.3, _free_part(space, pivot, back) * FOLLOW_DISTANCE)
	_distance = free if free < _distance else lerpf(_distance, free, 1.0 - exp(-4.0 * delta))
	camera.global_position = pivot + camera.global_basis.z * _distance
	_avatar.visible = _distance > NEAREST or emotes.is_showing()
	if work != "" or is_aiming:
		_avatar.global_rotation.y = lerp_angle(_avatar.global_rotation.y, global_rotation.y + PI + (WORK_TURN if work != "" else 0.0), 1.0 - exp(-14.0 * delta))
	elif Vector2(velocity.x, velocity.z).length() > 0.3:
		_avatar.global_rotation.y = lerp_angle(_avatar.global_rotation.y, atan2(velocity.x, velocity.z), 1.0 - exp(-11.0 * delta))
	_avatar.emotes.goal = emote if emote != "" else work
	_avatar.animate(delta, Vector2(velocity.x, velocity.z).length(), is_sneaking)


## Which way the burglar faces, as a turn around the up axis.
func facing() -> float:
	return _avatar.global_rotation.y if _avatar else global_rotation.y + PI


## How far a camera can go from here before it touches a wall. 1 is all of the way.
func free_part(from: Vector3, way: Vector3) -> float:
	return _free_part(get_world_3d().direct_space_state, from, way)


## How much of the way a small ball can go before it touches something. 1 is all of it.
func _free_part(space: PhysicsDirectSpaceState3D, from: Vector3, way: Vector3) -> float:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _follow_shape
	query.transform.origin = from
	query.motion = way
	query.collision_mask = 1
	query.exclude = [get_rid()]
	return space.cast_motion(query)[0]
