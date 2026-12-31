class_name ZipHandle
extends Node3D
## What a burglar hangs from on the zipline: a wheel, an old coat hanger, and a strap with a grip for each hand.
## hang() puts the burglar under the wheel, swinging along, and grip() then brings the grips to the hands, however long the arms are.

## From the cable down to the ends of the hanger, and half its width.
const DROP := 0.2
const WIDE := 0.27
## How far below the hanger the grips hang when nobody holds them.
const REST := 0.36
const SHORTEST := 0.26
## Fingers close around the grip from this far down the lower arm. RADIUS is the grip itself.
const KNUCKLES := 0.71
const RADIUS := 0.019
## Hands come in all sizes, and the grips are made for one this wide.
const HAND := 0.2
const LOOP := 0.15
## The part of a mesh format that says how its extra channels are packed.
const CUSTOM := 0xFFF << Mesh.ARRAY_FORMAT_CUSTOM_BASE
## Room between a hat and the hanger.
const HAT_ROOM := 0.05
const LEAN := 0.55
const HOLD_SECONDS := 0.4
## How a swinging burglar behaves: gravity over length, and how quickly it stops.
const SWING := 9.0
const CALM := 2.4
const MOST := 1.05

## 1 while both hands are up at the grips.
var hold := 0.0

var _wheel := MeshInstance3D.new()
var _straps := {}
var _grips := {}
var _long := 0.0
var _pitch := 0.0
var _pitch_speed := 0.0
var _speed := 0.0
var _last := Vector3.INF
## For each hand: the "arm", its meshes "open" and as a "fist", where the grip goes "at" and how big the hand is, "size".
var _fists := {}


func _init() -> void:
	var kit := preload("res://world/lib/mesh_kit.gd").new(2)
	# The wheel runs on the cable, in a bent iron fork.
	kit.cylinder("metal", 0.062, 0.062, 0.03, Vector3(0, 0.045, 0), Color("e0b04a"), 24, Vector3(0, 0, 90))
	kit.cylinder("metal", 0.018, 0.018, 0.075, Vector3(0, 0.045, 0), Color("8c93a8"), 12, Vector3(0, 0, 90))
	for side: float in [-1.0, 1.0]:
		kit.rod("metal", Vector3(side * 0.03, 0.05, 0), Vector3(side * 0.03, -0.05, 0), 0.008, Color("8c93a8"))
		kit.rod("metal", Vector3(side * 0.03, -0.05, 0), Vector3(0, -0.085, 0), 0.008, Color("8c93a8"))
	kit.rod("metal", Vector3(0, -0.08, 0), Vector3(0, -0.13, 0), 0.01, Color("c9cede"))
	# The hanger: two round shoulders and the bar for trousers.
	for side: float in [-1.0, 1.0]:
		kit.rod("wood", Vector3(0, -0.13, 0), Vector3(side * WIDE * 0.62, -0.155, 0), 0.021, Color("c98a4b"))
		kit.rod("wood", Vector3(side * WIDE * 0.62, -0.155, 0), Vector3(side * WIDE, -DROP, 0), 0.021, Color("c98a4b"))
		kit.box("fabric", Vector3(0.05, 0.055, 0.05), Vector3(side * WIDE, -DROP, 0), Color("d8453e"), 0.01)
	kit.rod("wood", Vector3(-WIDE, -DROP - 0.012, 0), Vector3(WIDE, -DROP - 0.012, 0), 0.011, Color("e3c28a"))
	kit.commit(_wheel)
	add_child(_wheel)
	for side: String in ["L", "R"]:
		_straps[side] = _part("rod", Color("d8453e"), "fabric")
		_grips[side] = _part("grip", Color("e3c28a"), "wood")
	let_go()


## With nobody on it, the grips just hang there.
func let_go() -> void:
	for side: String in ["L", "R"]:
		_place(side, _rest(side), Basis.IDENTITY)


## By one hand they dangle more upright again, and to and fro.
func _lean(tilt: float) -> float:
	var over := clampf((absf(tilt) - 1.0) * 2.5, 0.0, 1.0)
	return signf(tilt) * minf(1.0, absf(tilt)) * (LEAN * lerpf(1.0, 0.6, over) + 0.12 * over * sin(Time.get_ticks_msec() * 0.007))


static func _way(side: String) -> float:
	return 1.0 if side == "L" else -1.0


func _rest(side: String) -> Vector3:
	return Vector3(_way(side) * WIDE, -DROP - REST, 0)


## Puts the burglar where they hang. "stand" is where they would be on their own feet, "wheel" the place on the cable.
func hang(avatar: Avatar, stand: Transform3D, wheel: Vector3, tilt: float, is_riding: bool, delta: float) -> void:
	hold = move_toward(hold, 1.0 if is_riding else 0.0, delta / HOLD_SECONDS)
	_swing(stand.basis.z, wheel, delta)
	if _long == 0.0:
		_measure(avatar)
	avatar.emotes.tilt = tilt
	avatar.emotes.swing = _pitch
	var turned := stand.basis * Basis(Vector3.BACK, -_lean(tilt)) * Basis(Vector3.RIGHT, _pitch)
	var held := Transform3D(turned, wheel - turned.y * _long)
	var part := smoothstep(0.0, 1.0, hold)
	var now := Transform3D(stand.basis.slerp(turned, part), stand.origin.lerp(held.origin, part))
	avatar.global_transform = now.scaled_local(avatar.build)
	global_transform = Transform3D(turned if hold >= 1.0 else stand.basis.slerp(turned, part), wheel)
	visible = is_riding


## After the arms have moved: brings the grips to the gloves.
func grip(avatar: Avatar) -> void:
	var here := global_transform.affine_inverse()
	for side: String in ["L", "R"]:
		var free := avatar.emotes.free_hand(side)
		var part := smoothstep(0.5, 1.0, hold) * (1.0 - free)
		_close(side, part > 0.6)
		var hand: Dictionary = _fists[side]
		var held: Transform3D = here * hand["arm"].global_transform * Transform3D(Basis.IDENTITY, hand["at"])
		var size := lerpf(1.0, hand["size"], part)
		var at := _rest(side).lerp(held.origin, part)
		# Along the knuckles, with the loop up to the hanger.
		var z := Vector3.BACK.slerp(held.basis.z.normalized(), part)
		var up := (Vector3(_way(side) * WIDE, -DROP, 0) - at).normalized()
		var x := up.cross(z).normalized()
		_place(side, at, Basis(x, z.cross(x), z).scaled(Vector3.ONE * size))


## Where this hand holds on, in global space.
func held_at(side: String) -> Vector3:
	return _fists[side]["arm"].global_transform * _fists[side]["at"]


## Gives the hands back the way they were.
func _exit_tree() -> void:
	for side: String in _fists:
		_close(side, false)


func _close(side: String, is_closed: bool) -> void:
	for pair: Array in _fists[side]["meshes"]:
		var part: MeshInstance3D = pair[0]
		if is_instance_valid(part) and part.mesh == (pair[1] if is_closed else pair[2]):
			part.mesh = pair[2] if is_closed else pair[1]


## The gloves are modeled open. This rolls the fingers up around the grip, for both hands and whatever is worn on them.
func _make_fists(avatar: Avatar) -> void:
	for side: String in ["L", "R"]:
		var arm: MeshInstance3D = avatar._parts["Fore" + side]
		var box := arm.mesh.get_aabb()
		var way := _way(side)
		var knuckles := box.position.y * KNUCKLES
		# The fingers without the thumb: how thick they are, and where the middle one is.
		var low := Vector3.INF
		var high := -Vector3.INF
		for surface in arm.mesh.get_surface_count():
			for point: Vector3 in arm.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
				if point.y < box.position.y * 0.84:
					point.x *= way
					low = low.min(point)
					high = high.max(point)
		var size := (high.z - low.z) / HAND
		var radius := RADIUS * size
		var axis := Vector2(low.x - radius, knuckles)
		var middle := radius + (high.x - low.x) / 2.0
		var hand := {"arm": arm, "at": Vector3(axis.x * way, axis.y, (low.z + high.z) / 2.0), "size": size, "meshes": []}
		for part: MeshInstance3D in [arm] + arm.find_children("*", "MeshInstance3D", true, false):
			if part.mesh:
				var place := arm.global_transform.affine_inverse() * part.global_transform
				hand["meshes"].append([part, part.mesh, _roll(part.mesh, place, axis, middle, way)])
		_fists[side] = hand


static func _roll(open: Mesh, place: Transform3D, axis: Vector2, middle: float, way: float) -> ArrayMesh:
	var fist := ArrayMesh.new()
	var back := place.affine_inverse()
	for surface in open.get_surface_count():
		var arrays := open.surface_get_arrays(surface)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for i in points.size():
			var point := place * points[i]
			if point.y >= axis.y:
				continue
			var turn := (axis.y - point.y) / middle
			var out := point.x * way - axis.x
			points[i] = back * Vector3((axis.x + out * cos(turn)) * way, axis.y - out * sin(turn), point.z)
			if not normals.is_empty():
				normals[i] = back.basis * (Basis(Vector3.BACK, -turn * way) * (place.basis * normals[i]))
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_NORMAL] = normals
		fist.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, open.surface_get_format(surface) & CUSTOM)
		fist.surface_set_material(surface, open.surface_get_material(surface))
	return fist


## Hangs back when the wheel speeds up, and swings forward when it stops.
func _swing(ahead: Vector3, wheel: Vector3, delta: float) -> void:
	if delta <= 0.0:
		return
	var speed := (wheel - _last).dot(ahead) / delta if _last.is_finite() else 0.0
	_last = wheel
	speed = lerpf(_speed, clampf(speed, -6.0, 6.0), 1.0 - exp(-14.0 * delta))
	var push := (speed - _speed) / delta
	_speed = speed
	_pitch_speed += (push * 0.85 - SWING * sin(_pitch) - CALM * _pitch_speed) * minf(delta, 0.04)
	_pitch = clampf(_pitch + _pitch_speed * minf(delta, 0.04), -MOST, MOST)


## How far below the wheel the feet are, so that arms are long enough and hats do not touch the hanger.
func _measure(avatar: Avatar) -> void:
	_make_fists(avatar)
	var back := avatar.global_transform.orthonormalized().affine_inverse()
	var arm: Node3D = avatar._parts["ArmL"]
	var fore: Node3D = avatar._parts["ForeL"]
	var was := [arm.rotation, fore.rotation]
	arm.rotation = Vector3(Emotes.HANG.x, 0, minf(Emotes.HANG.y, avatar.shape.highest))
	fore.rotation = Vector3(Emotes.HANG.z, 0, Emotes.HANG.w)
	var hands := (back * held_at("L")).y
	arm.rotation = was[0]
	fore.rotation = was[1]
	var top := 0.0
	for part: MeshInstance3D in avatar.face.head.find_children("*", "MeshInstance3D", true, false) + [avatar.face.head]:
		if part.is_visible_in_tree() or part.visible and part.get_parent() == avatar.face.head:
			top = maxf(top, (back * part.global_transform * part.get_aabb()).end.y)
	_long = maxf(hands + SHORTEST, top + HAT_ROOM) + DROP


func _place(side: String, at: Vector3, turn: Basis) -> void:
	var top := Vector3(_way(side) * WIDE, -DROP, 0)
	_grips[side].transform = Transform3D(turn, at)
	var ring := at + turn.y * LOOP
	var along := ring - top
	var y := along.normalized() if along.length() > 0.001 else Vector3.DOWN
	var x := y.cross(Vector3.BACK).normalized()
	_straps[side].transform = Transform3D(Basis(x, y * maxf(0.01, along.length()), x.cross(y)), top)


## "rod" is a flat strap of one meter upward, "grip" a wooden handle in a loop, like on a gym machine.
func _part(kind: String, color: Color, material: String) -> MeshInstance3D:
	var kit := preload("res://world/lib/mesh_kit.gd").new(3)
	if kind == "rod":
		kit.box(material, Vector3(0.012, 1.0, 0.034), Vector3(0, 0.5, 0), color, 0.004)
	else:
		kit.rod(material, Vector3(0, 0, -0.135), Vector3(0, 0, 0.135), RADIUS, color)
		for side: float in [-1.0, 1.0]:
			kit.rod("fabric", Vector3(0, 0, side * 0.127), Vector3(0, LOOP, side * 0.012), 0.009, Color("d8453e"))
			kit.box("fabric", Vector3(0.046, 0.046, 0.016), Vector3(0, 0, side * 0.13), Color("b8352f"), 0.006)
		kit.box("metal", Vector3(0.02, 0.018, 0.046), Vector3(0, LOOP, 0), Color("c9cede"), 0.004)
	var made := MeshInstance3D.new()
	kit.commit(made)
	add_child(made)
	return made
