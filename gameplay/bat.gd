class_name Bat
extends MeshInstance3D
## What the owner of the house swings. Every house has its own: a baseball bat, a frying pan, an oar...
## The hand holds it at the origin, the far end points along +Z. They all reach equally far.

## House -> what hangs next to the bed there. The others have the bat.
const HOUSES := {"manor": "umbrella", "lighthouse": "oar", "mansion": "gold", "chalet": "pan", "toyworks": "mallet", "igloo": "pin", "observatory": "telescope", "houseboat": "oar", "submarine": "gherkin"}
const KINDS := {
	"bat": {"name": "a bat", "it": "the bat", "cries": ["Batter up!", "I was champion in 1961!"]},
	"gold": {"name": "a golden bat", "it": "the golden bat", "cries": ["Solid gold, you rascal!", "Only the best for burglars!"]},
	"umbrella": {"name": "an umbrella", "it": "the umbrella", "cries": ["Heavy showers tonight!", "En garde, goose thief!"]},
	"oar": {"name": "an oar", "it": "the oar", "cries": ["Man overboard!", "All hands on deck!"]},
	"pan": {"name": "a frying pan", "it": "the frying pan", "cries": ["Who ordered pancakes?", "Breakfast is served!"]},
	"mallet": {"name": "a giant toy mallet", "it": "the mallet", "cries": ["Some assembly required!", "Playtime is over!"]},
	"pin": {"name": "a rolling pin", "it": "the rolling pin", "cries": ["I will flatten you like a cookie!", "Out of my kitchen!"]},
	"gherkin": {"name": "a giant gherkin", "it": "the gherkin", "cries": ["You are in a pickle now!", "Dive! Dive! Dive!"]},
	"telescope": {"name": "a telescope", "it": "the telescope", "cries": ["I will show you some stars!", "I saw you coming for miles!"]},
}
const SIDES := 28
const WOOD := Color("d9a05b")
const TAPE := Color("33406e")
const RING := Color("d8503f")
const CREAM := Color("f6ead0")
const BRASS := Color("e0ac48")
const IRON := Color("41454f")

var kind := ""
var _count := 0


func _init(which := "bat") -> void:
	become(which)


static func of_house(house: String) -> String:
	return HOUSES.get(house, "bat")


## The house that belongs to this info from Houses.ALL.
static func of_info(info: Dictionary) -> String:
	for house: String in Houses.ALL:
		if Houses.ALL[house]["name"] == info.get("name", ""):
			return of_house(house)
	return "bat"


func become(which: String) -> void:
	if which == kind:
		return
	kind = which
	_count = 0
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	match kind:
		"pan": _pan(tool)
		"oar": _oar(tool)
		"mallet": _mallet(tool)
		"pin": _pin(tool)
		"telescope": _telescope(tool)
		"umbrella": _umbrella(tool)
		"gherkin": _gherkin(tool)
		_: _bat(tool)
	tool.generate_normals()
	mesh = tool.commit()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.3 if kind in ["gold", "pan", "telescope"] else 0.48
	material.metallic = 0.35 if kind in ["gold", "telescope"] else 0.0
	material.rim_enabled = true
	material.rim = 0.25
	material_override = material


func _bat(tool: SurfaceTool) -> void:
	var wood := Color("ffc928") if kind == "gold" else WOOD
	_turned(tool, [[-0.125, 0.0], [-0.123, 0.024], [-0.112, 0.034], [-0.098, 0.033], [-0.086, 0.021], [-0.07, 0.0185],
		[0.06, 0.02], [0.14, 0.0215], [0.142, 0.025], [0.156, 0.025], [0.158, 0.022], [0.26, 0.029], [0.38, 0.043], [0.48, 0.056], [0.58, 0.0625],
		[0.68, 0.0635], [0.73, 0.06], [0.757, 0.049], [0.771, 0.031], [0.775, 0.0]], func(along: float, angle: float) -> Color:
			if along > -0.08 and along < 0.141:
				return Color("7a2f4a") if kind == "gold" else TAPE
			if along > 0.141 and along < 0.157:
				return CREAM if kind == "gold" else RING
			return wood.lightened(0.1 * sin(angle * 3.0 + along * 9.0)).darkened(0.12 if along > 0.75 or along < -0.1 else 0.0))


func _pan(tool: SurfaceTool) -> void:
	_turned(tool, [[-0.125, 0.0], [-0.122, 0.018], [-0.11, 0.025], [-0.08, 0.022], [0.0, 0.0195], [0.14, 0.022], [0.155, 0.021], [0.157, 0.015], [0.33, 0.015], [0.36, 0.0]],
		func(along: float, _angle: float) -> Color: return Color("a8543a") if along < 0.156 else IRON.lightened(0.15))
	# A round pan with a rolled rim, its flat bottom to the front.
	var pan := Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(0, 0.025, 0.53))
	_turned(tool, [[0.041, 0.0], [0.041, 0.146], [0.036, 0.16], [-0.011, 0.19], [-0.013, 0.199], [-0.007, 0.203], [0.0, 0.196], [0.046, 0.166], [0.052, 0.15], [0.052, 0.0]],
		func(along: float, _angle: float) -> Color: return Color("e07a4a") if along > 0.045 else (IRON.lightened(0.2) if along < -0.003 else IRON), pan)


func _oar(tool: SurfaceTool) -> void:
	_turned(tool, [[-0.13, 0.0], [-0.127, 0.02], [-0.112, 0.028], [-0.09, 0.025], [-0.08, 0.019], [0.139, 0.02], [0.141, 0.024], [0.18, 0.024], [0.182, 0.02], [0.5, 0.021], [0.56, 0.0]],
		func(along: float, angle: float) -> Color: return Color("3a6ea5") if along > 0.14 and along < 0.181 else WOOD.lightened(0.08 * sin(angle * 3.0 + along * 7.0)))
	_turned(tool, [[0.44, 0.0], [0.45, 0.03], [0.5, 0.068], [0.56, 0.088], [0.64, 0.096], [0.659, 0.0965], [0.661, 0.0965], [0.719, 0.095], [0.721, 0.095], [0.76, 0.09], [0.782, 0.074], [0.79, 0.0]],
		func(along: float, _angle: float) -> Color: return Color("d8503f") if along > 0.66 and along < 0.72 else (CREAM if along > 0.5 else WOOD), Transform3D.IDENTITY, Vector2(1.0, 0.22))


func _mallet(tool: SurfaceTool) -> void:
	_turned(tool, [[-0.125, 0.0], [-0.122, 0.02], [-0.108, 0.029], [-0.09, 0.025], [-0.08, 0.02], [0.14, 0.021], [0.142, 0.02], [0.62, 0.021], [0.7, 0.0]],
		func(along: float, _angle: float) -> Color: return Color("3f9a6a") if along < 0.141 else (CREAM if int(floor(along * 16.0)) % 2 == 0 else Color("e8b83a")))
	var head := Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(0, 0, 0.62))
	_turned(tool, [[-0.17, 0.0], [-0.169, 0.085], [-0.158, 0.106], [-0.14, 0.112], [-0.122, 0.108], [-0.12, 0.092], [-0.031, 0.09], [-0.029, 0.096], [0.029, 0.096], [0.031, 0.09], [0.12, 0.092], [0.122, 0.108], [0.14, 0.112], [0.158, 0.106], [0.169, 0.085], [0.17, 0.0]],
		func(along: float, _angle: float) -> Color: return Color("e8b83a") if absf(along) > 0.121 else (CREAM if absf(along) < 0.03 else Color("d8503f")), head)


func _pin(tool: SurfaceTool) -> void:
	_turned(tool, [[-0.125, 0.0], [-0.122, 0.02], [-0.105, 0.03], [-0.085, 0.026], [-0.05, 0.019], [0.1, 0.02], [0.14, 0.024], [0.16, 0.02], [0.161, 0.052], [0.172, 0.064], [0.2, 0.068], [0.219, 0.068], [0.221, 0.068], [0.239, 0.068], [0.241, 0.068],
		[0.579, 0.068], [0.581, 0.068], [0.599, 0.068], [0.601, 0.068], [0.63, 0.067], [0.655, 0.062], [0.665, 0.05], [0.666, 0.018], [0.7, 0.019], [0.74, 0.027], [0.765, 0.026], [0.778, 0.016], [0.78, 0.0]],
		func(along: float, angle: float) -> Color:
			if along < 0.1605 or along > 0.6655:
				return Color("4f93c4")
			if (along > 0.22 and along < 0.24) or (along > 0.58 and along < 0.6):
				return Color("4f93c4")
			return Color("ecc48c").lightened(0.1 * sin(angle * 4.0 + along * 8.0)))


func _telescope(tool: SurfaceTool) -> void:
	_turned(tool, [[-0.125, 0.0], [-0.124, 0.024], [-0.115, 0.032], [-0.1, 0.032], [-0.092, 0.021], [0.14, 0.022], [0.142, 0.036], [0.165, 0.036], [0.167, 0.034], [0.35, 0.034], [0.352, 0.05], [0.378, 0.05], [0.38, 0.047],
		[0.6, 0.047], [0.602, 0.06], [0.63, 0.06], [0.7, 0.064], [0.742, 0.074], [0.77, 0.074], [0.772, 0.062], [0.752, 0.06], [0.75, 0.0]],
		func(along: float, _angle: float) -> Color:
			if along > 0.7455 and along < 0.7525:
				return Color("a9dcf0")
			return Color("5a3d7a") if (along > 0.166 and along < 0.351) or (along > 0.379 and along < 0.601) else BRASS)


func _gherkin(tool: SurfaceTool) -> void:
	# A fork to hold it by, and the pride of the year 1987.
	_turned(tool, [[-0.125, 0.0], [-0.122, 0.022], [-0.11, 0.028], [-0.09, 0.024], [-0.08, 0.018], [0.14, 0.02], [0.142, 0.03], [0.16, 0.03], [0.162, 0.0]],
		func(along: float, _angle: float) -> Color: return Color("c94f3f") if along < 0.141 else BRASS)
	var rings := []
	for i in 27:
		var part := i / 26.0
		var along := lerpf(0.155, 0.79, part)
		var wide := 0.083 * pow(sin(PI * clampf(part * 0.985 + 0.0075, 0.0, 1.0)), 0.42) * (1.0 + 0.045 * sin(i * 2.4)) if i > 0 and i < 26 else 0.0
		rings.append([Transform3D(Basis.IDENTITY, Vector3(0.022 * sin(part * PI), 0, along)), Vector2.ONE * wide, along])
	_rings(tool, rings, 0.05, func(along: float, angle: float) -> Color:
		return Color("6f9f45").lightened(0.16 * maxf(0.0, sin(angle * 7.0))).darkened(0.12 * maxf(0.0, sin(along * 60.0 + angle * 3.0))))


func _umbrella(tool: SurfaceTool) -> void:
	# The crook of the handle, then the stick.
	var bend := []
	for i in 13:
		var angle := PI * 1.05 * i / 12.0
		var at := Vector3(0, 0.05 - cos(angle) * 0.05, -0.1 - sin(angle) * 0.05)
		bend.push_front([Transform3D(Basis(Vector3.RIGHT, angle), at), Vector2.ONE * (0.0165 if i < 12 else 0.0), WOOD.darkened(0.25)])
	_rings(tool, bend)
	_turned(tool, [[-0.1, 0.0165], [0.14, 0.018], [0.141, 0.024], [0.16, 0.024], [0.162, 0.016], [0.79, 0.01], [0.8, 0.0]],
		func(along: float, _angle: float) -> Color: return BRASS if along > 0.1405 else WOOD.darkened(0.25))
	# Rolled up, but not very tidily.
	var cloth := []
	for ring: Array in [[0.17, 0.024], [0.18, 0.058], [0.24, 0.066], [0.34, 0.06], [0.419, 0.05], [0.421, 0.055], [0.449, 0.054], [0.451, 0.049], [0.58, 0.036], [0.7, 0.02], [0.75, 0.011]]:
		cloth.append([Transform3D(Basis(Vector3.BACK, ring[0] * 2.2), Vector3(0, 0, ring[0])), Vector2.ONE * ring[1], CREAM if ring[0] > 0.42 and ring[0] < 0.45 else Color("3f8f5e")])
	_rings(tool, cloth, 0.16)


## Turned on a lathe. Each step: how far along, and how thick. "paint" gets both how far along and around it is.
func _turned(tool: SurfaceTool, shape: Array, paint: Callable, place := Transform3D.IDENTITY, wide := Vector2.ONE) -> void:
	_rings(tool, shape.map(func(step: Array) -> Array: return [place * Transform3D(Basis.IDENTITY, Vector3(0, 0, step[0])), wide * step[1], step[0]]), 0.0, paint)


## Rings one after the other: where, how wide, and a color, or a number for "paint". "folds" pulls every other rib in.
func _rings(tool: SurfaceTool, rings: Array, folds := 0.0, paint := Callable()) -> void:
	for ring: Array in rings:
		for k in SIDES + 1:
			var angle := TAU * k / SIDES
			var fat := 1.0 + folds * cos(angle * 7.0)
			var color: Color = paint.call(ring[2], angle) if paint.is_valid() else (ring[2] as Color).darkened(0.25 if folds > 0.0 and fat < 1.0 else 0.0)
			tool.set_color(color)
			tool.set_smooth_group(0)
			tool.add_vertex((ring[0] as Transform3D) * Vector3(cos(angle) * ring[1].x * fat, sin(angle) * ring[1].y * fat, 0))
	for i in rings.size() - 1:
		for k in SIDES:
			var a := _count + i * (SIDES + 1) + k
			var b := a + SIDES + 1
			for corner: int in [a, b, a + 1, a + 1, b, b + 1]:
				tool.add_index(corner)
	_count += rings.size() * (SIDES + 1)
