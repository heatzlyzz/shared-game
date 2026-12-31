class_name ShopRoom
extends Node3D
## The inside of The Crooked Crowbar: shelves with the gear, a wall where the burglars line up, and Fingers behind his counter.
## Looks only. ShopScreen shows it and says what is for sale.

const SHELVES := preload("res://world/street/models/shop_shelves.glb")
const WALL := preload("res://world/street/models/shop_lineup.glb")
const FINGERS := preload("res://world/street/models/fingers.glb")
const LADDER := preload("res://world/street/models/ladder.glb")
const THINGS := preload("res://world/street/models/gear.glb")
## Where the line-up stands, far to the right of the shelves.
const ASIDE := Vector3(9.4, 0, 0)
const SPACE := Vector2(0.62, 0.52)
const VIEWS := {"gear": [Vector3(-0.14, 1.86, 7.45), Vector3(-0.14, 1.79, 0)], "burglars": [ASIDE + Vector3(1.15, 1.75, 8.75), ASIDE + Vector3(1.15, 1.1, 0)]}
const FOV := 33.0
## Where Fingers stands: place, size, how far his tail is turned aside, how far it wags. Measured so that nothing of him goes
## through the counter, the walls, the floor or the burglars. Behind the counter he stands on a box to reach over it.
const KEEPER_SPOTS := {"gear": [Vector3(-2.77, 0.34, 0.19), 1.02, -1.75, 0.1], "burglars": [ASIDE + Vector3(-2.1, 0.012, 1.5), 1.0, 1.7, 0.2]}
const SLIDE_SECONDS := 0.55
const STANCES := {"rookie": "", "cat": "tiptoe", "muscle": "hero", "professor": "think", "acrobat": "cheer", "granny": "wave", "baker": "cheer", "dot": "think", "heat": "hero"}
## The short ones stand in front, between the tall ones on the step.
const LINE_UP := ["rookie", "cat", "granny", "muscle", "baker", "acrobat", "dot", "professor", "heat"]

var camera := Camera3D.new()
## "gear/ladder" -> what stands there.
var shown := {}
## What the mouse points at, and what is chosen: "gear/ladder".
var hovered := ""
var chosen := ""
## Fingers moves his mouth and hand for this many seconds.
var talking := 0.0
## How he feels about it, see Face.MOODS.
var feeling := "sly"
var cheering := 0.0

var _keeper := Node3D.new()
var _keeper_spot: Array = KEEPER_SPOTS["gear"]
var _face: Face
var _turn := Vector3.ZERO
var _brow_height := 0.0
var _parts := {}
var _homes := {}
var _spot := SpotLight3D.new()
var _view := "gear"
var _slide := 1.0
var _from: Array = VIEWS["gear"]
var _time := 0.0
var _size := Vector2(1152, 648)


func _init() -> void:
	var sky := WorldEnvironment.new()
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color("150d24")
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color(0.7, 0.62, 0.95)
	air.ambient_light_energy = 0.42
	air.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	air.glow_enabled = true
	air.glow_intensity = 0.5
	sky.environment = air
	add_child(sky)
	for piece: Array in [[SHELVES, Vector3.ZERO], [WALL, ASIDE]]:
		var model: Node3D = piece[0].instantiate()
		Textures.dress(model)
		model.position = piece[1]
		add_child(model)
	camera.fov = FOV
	add_child(camera)
	_add_lights()
	_add_keeper()
	var ids := Gear.ALL.keys()
	for i in ids.size():
		var thing := model_of("gear", ids[i])
		thing.position = Vector3(-1.41 + (i % 3) * 0.98, 0.585 + (2 - floori(i / 3.0)) * 0.86, 0.06)
		add_child(thing)
		_fit(thing, ids[i])
		_remember("gear/" + ids[i], thing)
	for i in LINE_UP.size():
		var burglar := model_of("burglars", LINE_UP[i])
		var is_in_front := i % 2 == 0
		burglar.position = ASIDE + Vector3(-1.32 + i * 0.44, 0.012 if is_in_front else 0.225, 1.3 if is_in_front else 0.4)
		add_child(burglar)
		_remember("burglars/" + LINE_UP[i], burglar)


## The model of one thing or burglar, standing on its origin. Burglars you hired wear what they wear now.
static func model_of(kind: String, id: String) -> Node3D:
	if kind == "burglars":
		var avatar := Avatar.new()
		avatar.set_look(Career.look if Burglars.mine() == id else Career.looks.get(id, Burglars.first_look(id)))
		return avatar
	var holder := Node3D.new()
	var model: Node3D
	if id == "ladder":
		model = LADDER.instantiate()
		model.transform = Transform3D(Basis.from_euler(Vector3(0, 0, 0.16)).scaled(Vector3.ONE * 0.13), Vector3(0.04, 0, 0))
	else:
		var all := THINGS.instantiate()
		model = all.find_child(id, true, false)
		model.owner = null
		model.get_parent().remove_child(model)
		all.free()
	Textures.dress(model, true)
	holder.add_child(model)
	return holder


## Goes to the shelves or to the line-up.
func look_at_part(kind: String, at_once := false) -> void:
	_from = [camera.position, _from[1].lerp(VIEWS[_view][1], _ease())]
	_view = kind
	_slide = 1.0 if at_once else 0.0


func has_arrived() -> bool:
	return _slide >= 1.0


## Where something is on a picture of this size: the middle of its foot.
func spot_of(key: String) -> Vector2:
	return camera.unproject_position(_homes[key][0] + (Vector3(0, 0, 0.27) if key.begins_with("gear") else Vector3(0, 0, 0.35)))


## Keeps the same part of the shop in view, however tall or wide the window is.
func fit_to(size: Vector2, scale_by: float) -> void:
	_size = size
	camera.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(FOV) / 2.0) * size.y / (648.0 * scale_by)))


func _process(delta: float) -> void:
	_time += delta
	talking = maxf(0.0, talking - delta)
	cheering = maxf(0.0, cheering - delta)
	_slide = minf(1.0, _slide + delta / SLIDE_SECONDS)
	var mouse := (get_viewport().get_mouse_position() / Vector2(get_viewport().get_visible_rect().size) - Vector2(0.5, 0.5)).clampf(-0.5, 0.5) if _slide >= 1.0 else Vector2.ZERO
	var place: Vector3 = _from[0].lerp(VIEWS[_view][0], _ease())
	camera.position = place
	camera.look_at(_from[1].lerp(VIEWS[_view][1], _ease()))
	_move_things(delta)
	_place_keeper()
	_move_keeper(delta, mouse)


func _ease() -> float:
	return smoothstep(0.0, 1.0, _slide)


func _move_things(delta: float) -> void:
	for key: String in shown:
		var thing: Node3D = shown[key]
		var home: Array = _homes[key]
		var is_chosen := key == chosen
		var is_near := is_chosen or key == hovered
		home[1] = lerpf(home[1], 1.0 if is_chosen else (0.55 if is_near else 0.0), 1.0 - exp(-9.0 * delta))
		var lift: float = home[1]
		if thing is Avatar:
			if not key.begins_with(_view):
				continue
			thing.position = home[0] + Vector3(0, 0, 0.42 * lift)
			thing.rotation.y = 0.12 * sin(_time * 0.7) * lift - thing.position.x * 0.02 + ASIDE.x * 0.02
			var is_happy := is_chosen and cheering > 0.0
			thing.gesture = "cheer" if is_happy else (STANCES[key.get_slice("/", 1)] if is_chosen else "")
			thing.face.mood = "happy" if is_near else "calm"
			thing.animate(delta, 0.0)
		else:
			thing.position = home[0] + Vector3(0, (0.03 + 0.012 * sin(_time * 2.4)) * lift + (0.13 * absf(sin(_time * 9.0)) * minf(1.0, cheering) if is_chosen else 0.0), 0.1 * lift)
			thing.rotation.y = lerp_angle(0.35, (0.5 * sin(_time * 1.3) if key == "gear/ladder" else _time * 1.1), lift) if is_near else lerp_angle(thing.rotation.y, 0.35, 1.0 - exp(-6.0 * delta))
			thing.scale = home[2] * (1.0 + 0.1 * lift)
	if chosen != "":
		var target: Vector3 = _homes[chosen][0]
		_spot.position = _spot.position.lerp(target + Vector3(0, 3.0, 2.6) if chosen.begins_with("burglars") else target + Vector3(0, 0.5, 2.8), 1.0 - exp(-8.0 * delta))
		_spot.look_at(target + Vector3(0, 0.9 if chosen.begins_with("burglars") else 0.2, 0))


func _move_keeper(delta: float, mouse: Vector2) -> void:
	var is_talking := talking > 0.0
	var chat := sin(_time * 17.0) * float(is_talking)
	var joy := minf(1.0, cheering)
	_parts["Body"].scale = Vector3(1.0 + 0.008 * sin(_time * 2.0), 1.0 + 0.012 * sin(_time * 2.0 + 0.8), 1.0 + 0.01 * sin(_time * 2.0))
	var turn := Vector3(-0.05 + mouse.y * 0.3 + 0.035 * chat, 0.32 + mouse.x * 0.55, 0.05 * sin(_time * 0.9) + 0.05 * sin(_time * 5.0) * float(is_talking))
	_face.mood = "happy" if joy > 0.0 else feeling
	_face.update(delta)
	_turn = _turn.lerp(turn, 1.0 - exp(-7.0 * delta))
	_face.head.rotation = _turn
	for side in ["L", "R"]:  # not through his visor
		_parts["Brow" + side].position.y = minf(_parts["Brow" + side].position.y, _brow_height + 0.008)
	if is_talking and joy == 0.0:
		var is_open := sin(_time * 17.0) + 0.6 * sin(_time * 7.3) > 0.1
		_parts["MouthOh"].visible = is_open
		_parts["MouthSmile"].visible = not is_open and feeling != "worried"
		_parts["MouthWorry"].visible = not is_open and feeling == "worried"
	_parts["Head"].position = _parts["Head"].get_meta("home") + Vector3.UP * (0.012 * chat + 0.05 * joy * absf(sin(_time * 9.0)))
	_parts["ArmL"].rotation = _parts["ArmL"].rotation.lerp(Vector3(-0.35 - 0.3 * sin(_time * 6.0), 0.25, 0.1) * float(is_talking) + Vector3(-1.5, 0, 0.5) * joy, 1.0 - exp(-8.0 * delta))
	_parts["ArmR"].rotation = _parts["ArmR"].rotation.lerp(Vector3(-1.5, 0, -0.5) * joy, 1.0 - exp(-8.0 * delta))
	_parts["Tail"].rotation = Vector3(0, _keeper_spot[2] + _keeper_spot[3] * sin(_time * 1.4), 0.4 * _keeper_spot[3] * sin(_time * 1.4 + 0.6))


func _fit(thing: Node3D, id: String) -> void:
	var box := AABB()
	for mesh: MeshInstance3D in thing.find_children("*", "MeshInstance3D", true, false):
		var place: Transform3D = mesh.transform if mesh.get_parent() == thing else (mesh.get_parent() as Node3D).transform * mesh.transform
		box = place * mesh.get_aabb() if box.size == Vector3.ZERO else box.merge(place * mesh.get_aabb())
	var grow := minf(SPACE.x / maxf(box.size.x, box.size.z), SPACE.y / box.size.y)
	if id == "ladder":
		grow *= 1.18
	thing.scale = Vector3.ONE * grow
	thing.position.y -= box.position.y * grow
	thing.rotation.y = 0.35


func _remember(key: String, thing: Node3D) -> void:
	shown[key] = thing
	_homes[key] = [thing.position, 0.0, thing.scale]


func _add_keeper() -> void:
	var model := FINGERS.instantiate()
	Textures.dress(model)
	_keeper.add_child(model)
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		_parts[String(part.name)] = part
		part.set_meta("home", part.position)
	_face = Face.new(_parts, 1.05)
	_brow_height = _parts["BrowL"].position.y
	add_child(_keeper)
	_place_keeper()


## He walks over while the camera is between the two halves and sees neither spot.
func _place_keeper() -> void:
	_keeper_spot = KEEPER_SPOTS["gear" if camera.position.x < 3.6 else "burglars"]
	_keeper.position = _keeper_spot[0]
	_keeper.scale = Vector3.ONE * _keeper_spot[1]


func _add_lights() -> void:
	var moon := DirectionalLight3D.new()
	moon.rotation = Vector3(-0.75, -0.55, 0)
	moon.light_color = Color(1.0, 0.86, 0.72)
	moon.light_energy = 0.62
	moon.shadow_enabled = true
	add_child(moon)
	for lamp: Array in [[Vector3(-3.0, 2.9, 1.3), Color(1.0, 0.72, 0.42), 2.4, 3.6], [Vector3(-0.45, 2.75, 1.6), Color(1.0, 0.84, 0.64), 1.5, 3.6], [Vector3(-0.45, 1.0, 1.8), Color(1.0, 0.82, 0.62), 1.1, 3.0], [Vector3(2.6, 2.4, 1.2), Color(0.6, 0.45, 1.0), 2.2, 3.6],
			[ASIDE + Vector3(0.2, 2.8, 2.0), Color(1.0, 0.86, 0.66), 2.0, 5.5], [ASIDE + Vector3(-1.3, 1.2, 4.2), Color(1.0, 0.75, 0.5), 1.3, 2.6]]:
		var light := OmniLight3D.new()
		light.position = lamp[0]
		light.light_color = lamp[1]
		light.light_energy = lamp[2]
		light.omni_range = lamp[3]
		add_child(light)
	for i in range(1, 5):
		for side: float in [-1.09, 1.71]:
			var mark := Label3D.new()
			mark.text = "%d cm" % (i * 50)
			mark.font = UiLook.heading()
			mark.font_size = 64
			mark.pixel_size = 0.0017
			mark.outline_size = 0
			mark.modulate = Color("17121f")
			mark.position = ASIDE + Vector3(side, 0.33 + i * 0.5, -0.3)
			add_child(mark)
	_spot.light_energy = 2.4
	_spot.light_color = Color(1.0, 0.93, 0.76)
	_spot.spot_range = 7.0
	_spot.spot_angle = 15.0
	_spot.spot_angle_attenuation = 0.6
	_spot.position = Vector3(0, 3, 3)
	add_child(_spot)
