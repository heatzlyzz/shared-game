extends RefCounted
## Surfaces the items are made of. Each one is made once and then shared.

const ITEM := preload("res://shared/items/item.gdshader")
const GLASS := preload("res://shared/items/item_glass.gdshader")
const NOISE := preload("res://shared/items/noise.png")
const WORLD := preload("res://shared/items/world.png")
const PORCELAIN := preload("res://shared/items/porcelain.png")
const SHADE := preload("res://shared/items/shade.png")

static var _made := {}


## Shiny molded plastic or enamel. It goes pale where it is worn.
static func plastic(color: Color) -> Material:
	return _item("plastic", color, {"roughness": 0.34, "coat": 0.35, "grain": 0.02, "wear": Color(color.lerp(Color(0.95, 0.9, 0.82), 0.45), 0.35)})


## Eyes and gems, too small and precious to wear off.
static func gloss(color: Color) -> Material:
	return _item("gloss", color, {"roughness": 0.15, "coat": 1.0, "grain": 0.0})


## Glazed pottery. Thin on the edges, where the clay shows.
static func ceramic(color: Color) -> Material:
	return _item("ceramic", color, {"roughness": 0.18, "coat": 1.0, "grain": 0.03, "grain_size": Vector3.ONE * 14.0, "wear": Color(0.78, 0.6, 0.46, 0.25)})


static func metal(color: Color, roughness := 0.26) -> Material:
	return _item("metal%s" % roughness, color, {"roughness": roughness, "shine": 1.0, "grain": 0.04, "grain_size": Vector3.ONE * 11.0, "wear": Color(color.lerp(Color(0.75, 0.7, 0.62), 0.5), 0.7)})


static func matte(color: Color) -> Material:
	return _item("matte", color, {"roughness": 0.82, "grain": 0.07, "grain_size": Vector3.ONE * 9.0, "bumps": 0.25})


## Old outdoor paint that has flaked down to the bare material.
static func weathered(color: Color) -> Material:
	return _item("weathered", color, {"roughness": 0.78, "grain": 0.12, "grain_size": Vector3.ONE * 12.0, "bumps": 0.5, "age": -0.04, "wear": Color(color.lerp(Color(0.95, 0.88, 0.76), 0.5), 0.55)})


## Plush and cloth.
static func fabric(color: Color) -> Material:
	return _item("fabric", color, {"roughness": 1.0, "fuzz": 1.0, "grain": 0.06, "grain_size": Vector3.ONE * 30.0, "bumps": 0.9})


static func wood(color: Color) -> Material:
	return _item("wood", color, {"roughness": 0.42, "coat": 0.15, "grain": 0.26, "grain_size": Vector3(1.6, 15.0, 1.6), "wear": Color(color.lerp(Color(0.95, 0.75, 0.5), 0.5), 0.5)})


## Terracotta, stone and other rough things.
static func clay(color: Color) -> Material:
	return _item("clay", color, {"roughness": 0.92, "grain": 0.2, "grain_size": Vector3.ONE * 8.0, "bumps": 0.6, "wear": Color(color.lerp(Color(1.0, 0.86, 0.72), 0.5), 0.5)})


## Gives off a soft light of its own.
static func glow(color: Color, strength: float) -> Material:
	return _item("glow%s" % strength, color, {"roughness": 0.9, "grain": 0.0, "glow": strength})


static func world_map() -> Material:
	return _item("world", Color.WHITE, {"picture": WORLD, "roughness": 0.35, "coat": 0.6, "grain": 0.03})


static func painted_porcelain() -> Material:
	return _item("porcelain", Color.WHITE, {"picture": PORCELAIN, "roughness": 0.16, "coat": 1.0, "grain": 0.02})


static func glass(color: Color, order := 1, mirror := 1.0) -> Material:
	var key := "glass%d%s" % [order, color.to_html()]
	if not _made.has(key):
		var material := ShaderMaterial.new()
		material.shader = GLASS
		material.set_shader_parameter("tint", color)
		material.set_shader_parameter("mirror_strength", mirror)
		material.render_priority = order
		_made[key] = material
	return _made[key]


## Printed cloth lit from inside: brightest around the bulb.
static func lampshade() -> Material:
	return _item("shade", Color.WHITE, {"picture": SHADE, "roughness": 0.95, "grain": 0.05, "grain_size": Vector3.ONE * 40.0, "lamp": 1.0})


static func _item(finish: String, color: Color, settings: Dictionary) -> Material:
	var key := finish + color.to_html()
	if not _made.has(key):
		var material := ShaderMaterial.new()
		material.shader = ITEM
		material.set_shader_parameter("tint", color)
		material.set_shader_parameter("noise", NOISE)
		for setting: String in settings:
			material.set_shader_parameter(setting, settings[setting])
		_made[key] = material
	return _made[key]
