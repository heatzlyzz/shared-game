extends RefCounted
## The fence round a yard. Every house has its own, mended by its owner with whatever was at hand.

const MeshKit := preload("res://world/lib/mesh_kit.gd")
const TALL := 1.75
const LOW := 0.85
const SNOW := Color("dfe9fb")
## low: the kind of front fence and its colours. tall: colours of the boards at the sides, and how their tops are cut.
## sign: what the owner had to say about it.
const STYLES := {
	"cottage": {"low": "picket", "paint": [Color("fff0d6")], "tall": [Color("c98f58"), Color("b67f4b"), Color("d69c63")], "top": "point", "sign": "WET PAINT\n(since 1987)"},
	"townhouse": {"low": "iron", "paint": [Color("23262e"), Color("e0b04a")], "tall": [Color("7fa39a"), Color("c96f52"), Color("e3c27a"), Color("6d86ad"), Color("c98f58")], "top": "flat", "sign": "POST NO BILLS\nBill, that means you"},
	"manor": {"low": "stone", "paint": [Color("9b98a6"), Color("aeaab6")], "tall": [Color("48684f"), Color("3f5d47"), Color("527459")], "top": "round", "sign": "GEESE BITE\n(all of them)"},
	"lighthouse": {"low": "rope", "paint": [Color("f3ead2"), Color("d9553f")], "tall": [Color("eee6d3"), Color("eee6d3"), Color("4f7fa8"), Color("4f7fa8")], "top": "round", "sign": "SEA: OTHER SIDE"},
	"mansion": {"low": "iron", "paint": [Color("e0b04a"), Color("fff0d6")], "tall": [Color("eadfc6"), Color("e2d5b8")], "top": "point", "sign": "THIS SIDE: MINE\nthat side: also mine"},
	"chalet": {"low": "logs", "paint": [Color("a8703f"), Color("8c5a32")], "tall": [Color("a8703f"), Color("96612f"), Color("b98050")], "top": "point", "sign": "NO YODELLING\nafter bedtime"},
	"toyworks": {"low": "crayon", "paint": [Color("d8453e"), Color("e9b44c"), Color("3f8f8c"), Color("6b8fd6"), Color("9a6bc0")], "tall": [Color("d8453e"), Color("e9b44c"), Color("3f8f8c"), Color("6b8fd6"), Color("9a6bc0")], "top": "point", "sign": "SOME ASSEMBLY\nWAS REQUIRED"},
	"igloo": {"low": "ice", "paint": [Color("bfe0f2"), Color("e6f3fb")], "tall": [Color("8fb4cc"), Color("a5c6da"), Color("7ea5c0")], "top": "round", "sign": "KEEP FROZEN"},
	"houseboat": {"low": "rope", "paint": [Color("f3ead2"), Color("3f8f8c")], "tall": [Color("3f7f86"), Color("4b8d92"), Color("eee6d3")], "top": "round", "sign": "NO PARKING\n(boats only)"},
	"submarine": {"low": "rope", "paint": [Color("f3ead2"), Color("5a8a4a")], "tall": [Color("55794f"), Color("64895b"), Color("eee6d3")], "top": "round", "sign": "PERISCOPE UP\nneighbors down"},
	"observatory": {"low": "picket", "paint": [Color("39457a"), Color("4a5890")], "tall": [Color("39457a"), Color("323d6c"), Color("435189")], "top": "point", "sign": "STARS: UP\ngrandpa: also up"},
}

var _kit: MeshKit
var _random: RandomNumberGenerator
var _look: Dictionary
var _is_snowy: bool
var _from: Vector2
var _way: Vector2
var _yaw: float


func _init(kit: MeshKit, random: RandomNumberGenerator, house_id: String, is_snowy: bool) -> void:
	_kit = kit
	_random = random
	_look = STYLES[house_id]
	_is_snowy = is_snowy


## A stretch of fence between two corners. +Z of its own space is the side of the yard.
func build(from: Vector2, to: Vector2, is_low: bool) -> void:
	_from = from
	_way = (to - from).normalized()
	_yaw = rad_to_deg(-_way.angle())
	if is_low:
		_low(from.distance_to(to))
	else:
		_tall(from.distance_to(to))


## Words painted on a board, for the caller to add.
func sign_at(from: Vector2, to: Vector2, along: float) -> Label3D:
	_from = from
	_way = (to - from).normalized()
	_yaw = rad_to_deg(-_way.angle())
	_box("wood", Vector3(1.5, 0.62, 0.03), along, 1.22, 0.06, Color("e9d3a4"), -3.0)
	for side: float in [-0.68, 0.68]:
		_kit.ball("metal", 0.018, _spot(along + side, 1.22 + side * -0.05, 0.08), Color("6c7078"), Vector3.ONE, 6)
	var words := Label3D.new()
	words.text = _look["sign"]
	words.font_size = 64
	words.pixel_size = 0.0021
	words.modulate = Color(0.45, 0.13, 0.1)
	words.outline_size = 0
	words.shaded = true
	words.position = _spot(along, 1.22, 0.085)
	words.rotation_degrees = Vector3(0, _yaw, -3.0)
	return words


func _spot(along: float, y: float, z := 0.0) -> Vector3:
	return Vector3(_from.x + _way.x * along, y, _from.y + _way.y * along) + Vector3(0, 0, z).rotated(Vector3.UP, deg_to_rad(_yaw))


func _box(mat: String, size: Vector3, along: float, y: float, z: float, color: Color, tilt := 0.0) -> void:
	# Hundreds of thin boards: only the thick pieces get round edges.
	_kit.box(mat, size, _spot(along, y, z), color, 0.012 if size.z > 0.1 else 0.0, Vector3(0, _yaw, tilt))


func _tall(length: float) -> void:
	var count := int(length / 0.225)
	var colors: Array = _look["tall"]
	var gap := length / count
	for i in count:
		var along := (i + 0.5) * gap
		var color: Color = colors[i % colors.size()] if _look["top"] != "flat" else colors[_random.randi() % colors.size()]
		color = color.darkened(_random.randf() * 0.14)
		var is_loose := i % 37 == 21 # hangs on its last nail
		var high := TALL * _random.randf_range(0.93, 1.04) - (0.1 if is_loose else 0.0)
		_box("wood", Vector3(0.19, high, 0.03), along, high / 2.0 + (0.06 if is_loose else 0.0), 0.02 if is_loose else 0.0, color, 9.0 if is_loose else _random.randf_range(-1.6, 1.6))
		if not is_loose:
			_top(along, high, color, 0.19)
		if i % 29 == 12:
			_peeper(along, _random.randf_range(0.75, 1.3), i)
		elif i % 23 == 8: # mended
			for tilt: float in [38.0, -34.0]:
				_box("wood", Vector3(0.62, 0.11, 0.022), along, 0.95, 0.035 + tilt * 0.0003, Color("e2bd84"), tilt)
				for end: float in [-0.25, 0.25]:
					_kit.ball("metal", 0.014, _spot(along + end * cos(deg_to_rad(tilt)), 0.95 + end * sin(deg_to_rad(tilt)), 0.052), Color("6c7078"), Vector3.ONE, 6)
	for y: float in [TALL * 0.25, TALL * 0.75]:
		_box("wood", Vector3(length, 0.09, 0.05), length / 2.0, y, -0.04, colors[0].darkened(0.25))
	var posts := int(length / 3.0)
	for i in posts + 1:
		var along := clampf(float(i) / posts * length, 0.07, length - 0.07)
		_box("wood", Vector3(0.14, TALL + 0.12, 0.14), along, TALL / 2.0 + 0.06, -0.03, colors[0].darkened(0.18))
		_box("wood", Vector3(0.21, 0.05, 0.21), along, TALL + 0.14, -0.03, colors[-1])
		_cap(along, TALL + 0.17, 0.12, -0.03)


## The end of a board: a point, a round head, or sawn off.
func _top(along: float, high: float, color: Color, wide: float) -> void:
	if _look["top"] == "point":
		_box("wood", Vector3(wide * 0.7, wide * 0.7, 0.026), along, high, 0.0, color, 45.0)
	elif _look["top"] == "round":
		_kit.cylinder("wood", wide * 0.49, wide * 0.49, 0.028, _spot(along, high, -0.014), color, 12, Vector3(90, _yaw, 0))
	if _is_snowy and _random.randf() < 0.6:
		_cap(along, high + (0.1 if _look["top"] != "flat" else 0.0), wide * 0.42)


func _cap(along: float, y: float, wide: float, z := 0.0) -> void:
	if _is_snowy:
		_kit.ball("paint", wide, _spot(along, y, z), SNOW, Vector3(1.0, 0.55, 0.75), 8)


## A knothole. Somebody on the other side is just as curious.
func _peeper(along: float, y: float, index: int) -> void:
	_kit.ball("paint", 0.075, _spot(along, y, 0.016), Color("1a1418"), _flat(1.15, 0.85, 0.06), 14)
	for side: float in [-0.028, 0.028]:
		_kit.ball("gloss", 0.025, _spot(along + side, y, 0.02), Color("fff4d2"), _flat(1.0, 1.15 if index % 2 else 0.6, 0.35), 10)
		_kit.ball("gloss", 0.011, _spot(along + side + 0.006, y - 0.002, 0.029), Color("14141a"), _flat(1.0, 1.1, 0.35), 8)


## Squash for a ball that lies flat against the fence, whichever way that runs.
func _flat(wide: float, high: float, deep: float) -> Vector3:
	return Vector3(wide, high, deep) if absf(_way.x) > 0.5 else Vector3(deep, high, wide)


func _low(length: float) -> void:
	var paint: Array = _look["paint"]
	match _look["low"]:
		"iron":
			for i in int(length / 0.17):
				var along := (i + 0.5) * 0.17
				var high := LOW * (0.86 + 0.12 * absf(sin(along * 1.9)))
				_kit.rod("metal", _spot(along, 0.0), _spot(along, high), 0.013, paint[0], 6)
				_kit.lathe("metal", PackedVector2Array([Vector2(0, 0), Vector2(0.03, 0.02), Vector2(0.026, 0.045), Vector2(0, 0.11)]), _spot(along, high - 0.01), paint[1], 6)
			for y: float in [0.14, 0.62]:
				_box("metal", Vector3(length, 0.035, 0.03), length / 2.0, y, 0.0, paint[0])
		"stone":
			for row in 3:
				var along := 0.0
				while along < length - 0.05:
					var wide := minf(_random.randf_range(0.34, 0.62), length - along)
					_kit.box("stone", Vector3(wide - 0.025, 0.225, 0.26 + _random.randf() * 0.04), _spot(along + wide / 2.0, 0.115 + row * 0.235), paint[_random.randi() % 2], 0.03, Vector3(0, _yaw, _random.randf_range(-1.5, 1.5)))
					along += wide
			_kit.box("stone", Vector3(length, 0.08, 0.36), _spot(length / 2.0, 0.74), paint[1].lightened(0.1), 0.03, Vector3(0, _yaw, 0))
		"rope":
			var posts := int(length / 1.5)
			var gap := length / posts
			for i in posts + 1:
				var along := clampf(i * gap, 0.08, length - 0.08)
				for band in 4: # like a small lighthouse
					_kit.cylinder("paint", 0.085 - band * 0.006, 0.079 - band * 0.006, 0.2, _spot(along, band * 0.2), paint[band % 2], 12)
				_kit.ball("glow", 0.055, _spot(along, 0.85), Color(1.0, 0.85, 0.5), Vector3.ONE, 10)
				if i == posts:
					break
				for y: float in [0.7, 0.42]:
					for k in 6:
						var ends: Array[Vector3] = []
						for t: float in [k / 6.0, (k + 1) / 6.0]:
							ends.append(_spot(along + t * gap, y - 0.5 * t * (1.0 - t)))
						_kit.rod("fabric", ends[0], ends[1], 0.022, Color("d9bd86"), 7)
		"logs":
			var pieces := int(length / 1.1)
			var gap := length / pieces
			for i in pieces:
				var color: Color = paint[i % 2]
				_kit.rod("wood", _spot((i + 0.06) * gap, 0.0, 0.03), _spot((i + 0.94) * gap, 0.72, 0.03), 0.055, color, 9)
				_kit.rod("wood", _spot((i + 0.94) * gap, 0.0, -0.05), _spot((i + 0.06) * gap, 0.72, -0.05), 0.055, color.lightened(0.08), 9)
				_kit.rod("wood", _spot((i - 0.02) * gap, 0.74), _spot((i + 1.02) * gap, 0.74 + _random.randf_range(-0.02, 0.02)), 0.07, paint[(i + 1) % 2], 9)
				_kit.ball("paint", 0.42, _spot((i + 0.5) * gap, 0.79), SNOW, Vector3(1.0, 0.16, 0.22), 10)
		"crayon":
			for i in int(length / 0.2):
				var along := (i + 0.5) * 0.2
				var high := LOW * _random.randf_range(0.6, 0.86)
				var color: Color = paint[i % paint.size()]
				_kit.cylinder("paint", 0.082, 0.082, high, _spot(along, 0.0), color, 10)
				_kit.cylinder("paint", 0.066, 0.025, 0.12, _spot(along, high), color.lightened(0.12), 10)
				_kit.cylinder("paper", 0.0845, 0.0845, high * 0.55, _spot(along, high * 0.18), color.darkened(0.3), 10)
		"ice":
			for row in 2:
				var along := 0.0
				while along < length - 0.05:
					var wide := minf(_random.randf_range(0.42, 0.6), length - along)
					_kit.box("gloss", Vector3(wide - 0.02, 0.33, 0.24), _spot(along + wide / 2.0, 0.17 + row * 0.34), paint[_random.randi() % 2], 0.05, Vector3(0, _yaw, _random.randf_range(-2.0, 2.0)))
					if row == 1 and _random.randf() < 0.7:
						_cap(along + wide / 2.0, 0.68, 0.2)
					along += wide
		_:
			var count := int(length / 0.19)
			for i in count:
				var along := (i + 0.5) * length / count
				var high := LOW * (0.78 + 0.14 * absf(cos(along * 1.45))) * _random.randf_range(0.98, 1.03)
				var color: Color = paint[i % paint.size()]
				_box("paint", Vector3(0.125, high, 0.03), along, high / 2.0, 0.0, color, _random.randf_range(-1.8, 1.8))
				_box("paint", Vector3(0.088, 0.088, 0.027), along, high, 0.0, color, 45.0)
				if _is_snowy:
					_cap(along, high + 0.05, 0.05)
			for y: float in [0.22, 0.56]:
				_box("wood", Vector3(length, 0.08, 0.04), length / 2.0, y, -0.035, paint[0].darkened(0.12))
	for along: float in [0.0, length]: # the gate posts
		var color: Color = paint[-1] if _look["low"] != "iron" else paint[0]
		var mat := "stone" if _look["low"] == "stone" else "paint"
		_box(mat, Vector3(0.2, 1.05, 0.2), along, 0.525, 0.0, color)
		_box(mat, Vector3(0.28, 0.06, 0.28), along, 1.08, 0.0, color.lightened(0.15))
		_kit.ball(mat, 0.1, _spot(along, 1.19), Color("e0b04a") if _look["low"] in ["iron", "picket"] else color, Vector3.ONE, 12)
		_cap(along, 1.27, 0.09)
