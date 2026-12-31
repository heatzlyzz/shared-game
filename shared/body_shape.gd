class_name BodyShape
extends RefCounted
## Bends the one body in burglar.glb into very different people. Whatever is worn is bent along, so every hat, mask, strap and sack fits everybody.
## Bodies are bent to rookie eye height, and Avatar.build then makes the whole burglar as big as they are.

## The body as it was modeled, in meters.
const HIP := 0.46
const NECK := 0.96
const LEG := 0.181
const ANKLE := 0.1
const EYES := 0.302
const EYES_HIGH := 1.262
## Heights where "wide", "deep" and "hunch" are given, from the hem to the neck, and where "skull" is, from the chin to the top.
const LEVELS := [0.42, 0.55, 0.69, 0.82, 0.96]
const SKULL := [0.08, 0.19, 0.3, 0.42, 0.54]
## Things further from the middle than this are pushed away by a thick body, but not stretched.
const BODY_REACH := 0.2
const HEAD_REACH := 0.24
const STEPS := 40

## Everything is 1 for the plain bean. "size" is how big all of it is, "legs", "torso" and "arms" are lengths, "leg" and "arm" are how thick,
## "apart" is how far the legs are from each other, "neck" is extra length and "hunch" how far the back bends forward, both in meters.
const PLAIN := {"size": 1.0, "legs": 1.0, "leg": 1.0, "apart": 1.0, "feet": 1.0, "torso": 1.0, "wide": [1, 1, 1, 1, 1], "deep": [1, 1, 1, 1, 1], "hunch": [0, 0, 0, 0, 0],
	"arms": 1.0, "arm": 1.0, "hands": 1.0, "neck": 0.0, "head": 1.0, "tall_head": 1.0, "skull": [1, 1, 1, 1, 1], "eyes": [1.0, 1.0]}
## Who has which body and head. The head stays when another body is chosen.
const PEOPLE := {
	"rookie": {"size": 0.98, "legs": 1.0, "leg": 0.82, "apart": 0.86, "feet": 1.24, "torso": 0.95, "wide": [0.86, 0.84, 0.8, 0.82, 0.86], "deep": [0.86, 0.88, 0.84, 0.86, 0.9], "arms": 1.2, "arm": 0.84, "hands": 1.2,
		"head": 1.08, "skull": [0.98, 1.01, 1, 0.99, 1], "eyes": [1, 1]},
	"cat": {"size": 0.98, "legs": 1.5, "leg": 0.62, "apart": 0.72, "feet": 0.86, "torso": 0.9, "wide": [0.92, 0.72, 0.52, 0.62, 0.7], "deep": [0.86, 0.72, 0.62, 0.74, 0.78], "arms": 1.12, "arm": 0.66, "hands": 0.84,
		"neck": 0.03, "head": 0.98, "tall_head": 0.98, "skull": [0.85, 0.95, 1.02, 1.03, 1.02], "eyes": [0.98, 0.98]},
	"muscle": {"size": 1.12, "legs": 0.72, "leg": 0.92, "apart": 0.96, "feet": 0.95, "torso": 1.32, "wide": [0.92, 1.08, 1.5, 1.95, 1.45], "deep": [0.92, 1.02, 1.42, 1.6, 1.2], "hunch": [0, 0, 0.01, 0.03, 0.05], "arms": 1.42, "arm": 1.5, "hands": 1.5,
		"neck": -0.05, "head": 0.8, "tall_head": 0.98, "skull": [1.09, 1.06, 1, 0.97, 0.98], "eyes": [0.8, 0.8]},
	"professor": {"size": 0.92, "legs": 0.86, "leg": 0.66, "apart": 0.74, "feet": 1.12, "torso": 1.02, "wide": [0.8, 0.74, 0.7, 0.68, 0.7], "deep": [0.8, 0.8, 0.8, 0.8, 0.8], "hunch": [0, -0.03, -0.035, 0.02, 0.1], "arms": 1.12, "arm": 0.64, "hands": 1.05,
		"neck": 0.05, "head": 1.12, "tall_head": 1.16, "skull": [0.88, 0.91, 0.99, 1.06, 1.07], "eyes": [1.04, 1.04]},
	"acrobat": {"size": 1.0, "legs": 2.0, "leg": 0.66, "apart": 0.8, "feet": 1.0, "torso": 0.92, "wide": [0.76, 0.62, 0.6, 0.78, 0.7], "deep": [0.76, 0.66, 0.64, 0.7, 0.72], "arms": 1.46, "arm": 0.66, "hands": 0.95,
		"neck": 0.12, "head": 0.84, "tall_head": 1.1, "skull": [1.06, 1, 0.98, 0.99, 1], "eyes": [1, 1]},
	"granny": {"size": 0.98, "legs": 0.64, "leg": 0.96, "apart": 1.05, "feet": 0.92, "torso": 1.06, "wide": [1.72, 1.5, 1.12, 0.92, 0.86], "deep": [1.55, 1.4, 1.1, 0.95, 0.9], "hunch": [0, 0, -0.01, 0.0, 0.05], "arms": 0.96, "arm": 0.82, "hands": 0.95,
		"head": 0.98, "tall_head": 0.88, "skull": [1.04, 1.08, 1.02, 0.99, 1], "eyes": [0.9, 0.9]},
	"baker": {"size": 1.06, "legs": 0.6, "leg": 1.0, "apart": 1.2, "feet": 1.0, "torso": 1.3, "wide": [1.5, 2.05, 2.15, 1.75, 1.1], "deep": [1.5, 2.1, 2.2, 1.7, 1.1], "arms": 0.86, "arm": 1.06, "hands": 0.96,
		"neck": -0.05, "head": 0.8, "tall_head": 0.92, "skull": [1.06, 1.06, 1, 0.95, 0.93], "eyes": [0.88, 0.88]},
	"dot": {"size": 0.7, "legs": 0.7, "leg": 0.78, "apart": 0.8, "feet": 1.25, "torso": 0.78, "wide": [0.95, 0.88, 0.76, 0.7, 0.74], "deep": [0.95, 0.88, 0.78, 0.74, 0.78], "arms": 0.82, "arm": 0.8, "hands": 1.0,
		"head": 1.24, "tall_head": 0.94, "skull": [0.94, 1.02, 1.03, 1.02, 1.01], "eyes": [1.14, 1.14]},
	"heat": {"size": 1.02, "legs": 1.3, "leg": 0.8, "apart": 0.96, "feet": 1.16, "torso": 1.04, "wide": [0.84, 0.8, 0.92, 1.14, 0.98], "deep": [0.84, 0.8, 0.86, 0.96, 0.92], "arms": 1.2, "arm": 0.96, "hands": 1.16,
		"neck": 0.02, "head": 0.97, "tall_head": 1.05, "skull": [0.97, 0.98, 0.99, 1, 1], "eyes": [0.96, 0.96]},
}
## The bodies anybody can choose, over their own.
const BUILDS := {
	"tiny": {"size": 0.74, "legs": 0.72, "leg": 0.8, "apart": 0.82, "feet": 1.2, "torso": 0.8, "wide": [0.95, 0.88, 0.78, 0.72, 0.76], "deep": [0.95, 0.88, 0.8, 0.76, 0.8], "arms": 0.84, "arm": 0.8, "hands": 1.0, "head": 1.18},
	"slim": {"size": 1.0, "legs": 1.45, "leg": 0.62, "apart": 0.7, "feet": 1.05, "torso": 1.16, "wide": [0.66, 0.62, 0.6, 0.66, 0.68], "deep": [0.68, 0.66, 0.64, 0.68, 0.72], "arms": 1.32, "arm": 0.62, "hands": 1.0, "neck": 0.06, "head": 0.9},
	"round": {"size": 1.0, "legs": 0.74, "leg": 1.0, "apart": 1.1, "feet": 1.0, "torso": 1.12, "wide": [1.6, 1.62, 1.26, 0.94, 0.86], "deep": [1.5, 1.6, 1.24, 0.95, 0.9], "arms": 0.96, "arm": 0.9, "hands": 1.0, "head": 0.94},
	"strong": {"size": 1.1, "legs": 0.8, "leg": 0.95, "apart": 0.98, "feet": 0.98, "torso": 1.26, "wide": [0.94, 1.08, 1.45, 1.78, 1.32], "deep": [0.92, 1.0, 1.3, 1.42, 1.1], "arms": 1.34, "arm": 1.36, "hands": 1.36, "neck": -0.03, "head": 0.86},
	"tall": {"size": 1.04, "legs": 1.95, "leg": 0.7, "apart": 0.8, "feet": 1.12, "torso": 1.1, "wide": [0.76, 0.7, 0.7, 0.8, 0.74], "deep": [0.76, 0.72, 0.7, 0.74, 0.76], "arms": 1.5, "arm": 0.7, "hands": 1.05, "neck": 0.08, "head": 0.84},
}
const OF_HEAD := ["tall_head", "skull", "eyes"]

static var _made := {}
static var _bent := {}

var id := ""
## How big the whole burglar is.
var build := 1.0
## Everything below is ready to use: lengths in meters at rookie eye height.
var hip := HIP
var thigh := LEG
var foot := 1.0
var leg_apart := 1.0
## The length of the legs next to the plain ones, for steps.
var reach := 1.0
## How far out the arms have to hang to miss the belly.
var out := 0.0
## How far the belly sticks out more than the arms are longer.
var belly := 0.0
## How far out an arm may turn before the hand would go through the head.
var highest := 3.0
var eyes := [1.0, 1.0]

var _all := {}
var _k := 1.0
## For each height: how wide, how deep, how far forward, and how fast those change.
var _body := []
var _head := []


## The shape of somebody in one of the bodies, "own" for theirs.
static func of(who: String, body := "own") -> BodyShape:
	var key := who + "/" + body
	if not _made.has(key):
		_made[key] = BodyShape.new(who, body)
	return _made[key]


func _init(who: String, body: String) -> void:
	id = who + "/" + body
	_all = PLAIN.duplicate()
	_all.merge(PEOPLE.get(who, {}), true)
	if BUILDS.has(body):
		var mine := _all
		_all = PLAIN.duplicate()
		_all.merge(BUILDS[body], true)
		for part: String in OF_HEAD:
			_all[part] = mine[part]
	var high: float = ANKLE * _all["feet"] + 2.0 * LEG * _all["legs"] + (NECK - HIP) * _all["torso"] + _all["neck"] + EYES * _all["head"] * _all["tall_head"]
	_k = EYES_HIGH / high
	build = _all["size"] / _k
	foot = _all["feet"] * _k
	thigh = LEG * _all["legs"] * _k
	hip = ANKLE * foot + 2.0 * thigh - 0.002
	reach = _all["legs"] * _k
	leg_apart = _all["apart"] * _k
	eyes = _all["eyes"]
	_body = _table(LEVELS, _all["wide"], _all["deep"], _all["hunch"])
	var deep: Array = _all["skull"].map(func(w): return lerpf(1.0, w, 0.55))
	_head = _table(SKULL, _all["skull"], deep, [0, 0, 0, 0, 0])
	# At rest a hand hangs this far out, next to the hips.
	var hand: float = shoulder().x + 0.146 * _all["arms"] * _k - 0.045 * _all["hands"] * _k
	var side := 0.0
	for y in [0.5, 0.56, 0.62, 0.68]:
		side = maxf(side, 0.236 * _at(_body, y)[0] * _k)
	out = clampf((side - hand) / (0.36 * _all["arms"] * _k), 0.0, 0.9)
	var beside: float = 0.262 * maxf(_at(_head, 0.2)[0], _at(_head, 0.35)[0]) * head_size() + 0.05 * _all["hands"] * _k - shoulder().x
	var up: float = neck().y + 0.2 * head_size() * _all["tall_head"] - shoulder().y
	highest = PI - 0.58 - maxf(0.0, atan2(beside, up))
	belly = maxf(0.0, 0.235 * maxf(_at(_body, 0.6)[1], _at(_body, 0.72)[1]) / maxf(0.3, _all["arms"]) - 0.235)


## Where a shoulder turns, for the left side.
func shoulder() -> Vector3:
	return body_point(Vector3(0.14, 0.88, 0))


func neck() -> Vector3:
	return body_point(Vector3(0, NECK, 0))


func elbow() -> Vector3:
	return Vector3(0.095, -0.145, -0.004) * _all["arms"] * _k


## A place on the plain body, on this one.
func body_point(at: Vector3) -> Vector3:
	if at == Vector3.ZERO:
		return at
	return _bend_point(at, _body, BODY_REACH, false)


## A place on the plain head (from the neck up), on this one.
func head_point(at: Vector3) -> Vector3:
	return _bend_point(at, _head, HEAD_REACH, true)


func head_size() -> float:
	return _all["head"] * _k


## The mesh of something on the body or the head. "at" is where its middle is on the plain one, "thick" makes room for a coat under it.
func bend(mesh: Mesh, at: Vector3, on_head: bool, thick := 0.0) -> Mesh:
	return _cached(mesh, "h" if on_head else "b%s" % thick, at, func(v: Vector3, n: Vector3): return _bend_both(v + _off(v, thick), n, _head if on_head else _body, HEAD_REACH if on_head else BODY_REACH, on_head), head_point(at) if on_head else body_point(at))


## Upper and lower legs, longer and thinner. The lower one fits the shoe.
func bend_leg(mesh: Mesh, is_lower: bool) -> Mesh:
	var long: float = _all["legs"] * _k
	var thick: float = _all["leg"] * _k
	var end := maxf(thick, foot * 0.8) if is_lower else thick
	return _cached(mesh, "s" if is_lower else "l", Vector3.ZERO, func(v: Vector3, n: Vector3):
		var wide := lerpf(thick, end, clampf(-v.y / LEG, 0.0, 1.0))
		var tall := long if v.y < 0.0 else thick
		return [Vector3(v.x * wide, v.y * tall, v.z * wide), Vector3(n.x / wide, n.y / tall, n.z / wide).normalized()], Vector3.ZERO)


func bend_foot(mesh: Mesh) -> Mesh:
	return _cached(mesh, "f", Vector3.ZERO, func(v: Vector3, n: Vector3): return [v * foot, n], Vector3.ZERO)


## Upper and lower arms. The hand has a size of its own.
func bend_arm(mesh: Mesh, is_lower: bool, way: float) -> Mesh:
	var along := (Vector3(0.037 * way, -0.135, 0.039) if is_lower else Vector3(0.095 * way, -0.145, -0.004))
	var length := along.length()
	along /= length
	var long: float = _all["arms"] * _k
	var thick: float = _all["arm"] * _k
	var hand: float = _all["hands"] * _k
	return _cached(mesh, "e" if is_lower else "a", Vector3.ZERO, func(v: Vector3, n: Vector3):
		var far := v.dot(along)
		if is_lower:
			var part := smoothstep(length - 0.07, length - 0.02, far)
			var wrist := along * length
			var arm := v * thick + along * far * (long - thick)
			return [arm.lerp(wrist * long + (v - wrist) * hand, part), n]
		# The round end inside the jumper is small, or it would stick out of the chest when the arm goes up.
		if far < 0.045:
			var small := thick * lerpf(0.55, 1.0, smoothstep(-0.05, 0.045, far))
			return [v * small + along * maxf(0.0, far) * (long - thick), n]
		return [v * thick + along * far * (long - thick), (n / thick + along * n.dot(along) * (1.0 / long - 1.0 / thick)).normalized()], Vector3.ZERO)


static func _off(v: Vector3, thick: float) -> Vector3:
	return Vector3(v.x, maxf(0.0, v.y - 0.8), v.z).normalized() * thick if thick > 0.0 else Vector3.ZERO

func _cached(mesh: Mesh, kind: String, at: Vector3, how: Callable, to: Vector3) -> Mesh:
	var key := [mesh.get_rid(), id, kind, at]
	if not _bent.has(key):
		_bent[key] = _bend_mesh(mesh, at, how, to)
	return _bent[key]


static func _bend_mesh(mesh: Mesh, at: Vector3, how: Callable, to: Vector3) -> Mesh:
	var result := ArrayMesh.new()
	for i in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(i)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var spots := PackedFloat32Array()
		spots.resize(points.size() * 3)
		for j in points.size():
			var plain := points[j] + at
			spots[j * 3] = plain.x
			spots[j * 3 + 1] = plain.y
			spots[j * 3 + 2] = plain.z
			var both: Array = how.call(plain, normals[j])
			points[j] = both[0] - to
			normals[j] = both[1]
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_NORMAL] = normals
		# Where everything was on the plain body, for pattern.gdshader.
		arrays[Mesh.ARRAY_CUSTOM0] = spots
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		result.surface_set_material(i, mesh.surface_get_material(i))
	return result


## Smooth lines through the given numbers: [width, depth, forward, change of width, change of depth, change of forward] for STEPS + 1 heights.
static func _table(levels: Array, wide: Array, deep: Array, forward: Array) -> Array:
	var rows := []
	for i in STEPS + 1:
		var y := lerpf(levels[0], levels[-1], float(i) / STEPS)
		var row := []
		for values: Array in [wide, deep, forward]:
			row.append(_smooth(levels, values, y))
		for values: Array in [wide, deep, forward]:
			row.append((_smooth(levels, values, y + 0.005) - _smooth(levels, values, y - 0.005)) / 0.01)
		rows.append(PackedFloat32Array(row))
	return [levels[0], levels[-1], rows]


static func _smooth(levels: Array, values: Array, y: float) -> float:
	y = clampf(y, levels[0], levels[-1])
	var i := 0
	while i < levels.size() - 2 and y > levels[i + 1]:
		i += 1
	return cubic_interpolate(values[i], values[i + 1], values[maxi(0, i - 1)], values[mini(values.size() - 1, i + 2)], (y - levels[i]) / (levels[i + 1] - levels[i]))


static func _at(table: Array, y: float) -> PackedFloat32Array:
	return table[2][clampi(roundi((y - table[0]) / (table[1] - table[0]) * STEPS), 0, STEPS)]


func _bend_point(at: Vector3, table: Array, most: float, on_head: bool) -> Vector3:
	return _bend_both(at, Vector3.UP, table, most, on_head)[0]


func _bend_both(v: Vector3, n: Vector3, table: Array, most: float, on_head: bool) -> Array:
	var part := clampf((v.y - table[0]) / (table[1] - table[0]), 0.0, 1.0) * STEPS
	var i := mini(int(part), STEPS - 1)
	var a: PackedFloat32Array = table[2][i]
	var b: PackedFloat32Array = table[2][i + 1]
	part -= i
	var wide := lerpf(a[0], b[0], part)
	var deep := lerpf(a[1], b[1], part)
	var far := Vector2(v.x, v.z).length()
	if far > most:
		wide = 1.0 + (wide - 1.0) * most / far
		deep = 1.0 + (deep - 1.0) * most / far
	var tall: float
	var y: float
	var size := _k
	if on_head:
		tall = _all["tall_head"]
		size *= _all["head"]
		y = v.y * tall + smoothstep(-0.005, 0.045, v.y) * _all["neck"] / _all["head"]
		if v.y < 0.045:
			tall += _all["neck"] / _all["head"] * 20.0
	else:
		tall = _all["torso"]
		if v.y < HIP:  # capes and coats end above the floor, however short the legs are
			tall = minf(tall, hip / _k / HIP)
		y = hip / _k + (v.y - HIP) * tall
	var inside: bool = v.y > table[0] and v.y < table[1]
	var slope: float = (n.x * v.x * a[3] / wide + n.z * (v.z * a[4] + a[5]) / deep) if inside else 0.0
	return [Vector3(v.x * wide, y, v.z * deep + lerpf(a[2], b[2], part)) * size, Vector3(n.x / wide, (n.y - slope) / maxf(tall, 0.2), n.z / deep).normalized()]
