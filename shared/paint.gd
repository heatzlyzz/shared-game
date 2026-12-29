class_name Paint
extends RefCounted
## Colors a burglar: skin and hair of clay, clothes in the colors and the pattern of the look.

const PATTERNS := ["plain", "stripes", "wide", "dots", "checks", "stars"]
const PRINT := preload("res://shared/pattern.gdshader")
## Made of clay, with thumb marks. Everything else keeps the surface it was modeled with.
const CLAY := ["Skin", "Fold", "Hair", "HairLight", "Honk", "Glove", "BeardBrown", "BeardLight"]

static var _thumbs: NoiseTexture2D


## The color of every material that a look changes, by name: Skin, Hair, Iris, Shirt, Glove and so on.
static func colors_of(look: Dictionary) -> Dictionary:
	var colors := {}
	var own: Dictionary = Burglars.ALL[look.get("who", Burglars.ROOKIE)].get("colors", {})
	for source: Dictionary in [Wardrobe.ITEMS["outfit"][look["outfit"]], own]:
		for part in source:
			if source[part] is Color:
				colors[part] = source[part]
	for slot: String in Looks.DYED:
		var part: String = Looks.DYED[slot]
		colors[part] = Looks.color_of(slot, look.get(slot, Looks.OWN), colors[part])
	if look.get("skin", Looks.OWN) != Looks.OWN:
		var skin := Looks.color_of("skin", look["skin"])
		colors["Skin"] = skin
		colors["Fold"] = Color.from_hsv(fposmod(skin.h - 0.015, 1.0), minf(1.0, skin.s * 1.2), skin.v * 0.76)
	if look.get("hair_color", Looks.OWN) != Looks.OWN:
		var hair := Looks.color_of("hair_color", look["hair_color"])
		for part in ["Hair", "BeardBrown", "SilverHair"]:
			colors[part] = hair
		for part in ["HairLight", "BeardLight", "SnowHair"]:
			colors[part] = hair.lightened(0.18)
	if look.get("eyes", Looks.OWN) != Looks.OWN:
		colors["Iris"] = Looks.color_of("eyes", look["eyes"])
	return colors


## Which pattern is on the jumper. Printed, so that it stays clean however the arms are held.
static func pattern_of(look: Dictionary) -> String:
	var chosen: String = look.get("pattern", Looks.OWN)
	return chosen if PATTERNS.has(chosen) else Wardrobe.ITEMS["outfit"][look["outfit"]].get("pattern", "stripes")


static func dress(parts: Dictionary, look: Dictionary) -> void:
	var colors := colors_of(look)
	var pattern := pattern_of(look)
	var painted := {}
	# A coat hides the patch on the jumper under it.
	var has_coat: bool = Wardrobe.ITEMS["outfit"][look["outfit"]].has("thick")
	for part_name: String in parts:
		var part: MeshInstance3D = parts[part_name]
		var is_sleeve := part_name.begins_with("Arm") or part_name.begins_with("Fore")
		var is_printed: bool = is_sleeve or part_name == "Body" or part_name.begins_with("Outfit_")
		for i in part.mesh.get_surface_count():
			var material: Material = part.mesh.surface_get_material(i)
			var paint_name := material.resource_name
			var key := paint_name
			# Trimmings stay the color of the stripes, only what is knitted gets the pattern.
			var is_print := is_printed and (paint_name == "Shirt" or (paint_name == "Stripe" and not part_name.begins_with("Outfit_")))
			if has_coat and part_name == "Body" and paint_name in ["Denim", "Thread"]:
				if not painted.has("patch"):
					painted["patch"] = material.duplicate()
					painted["patch"].albedo_color = colors["Shirt"]
				part.set_surface_override_material(i, painted["patch"])
				continue
			if is_print:
				key = ("sleeve" if part_name.begins_with("Arm") else "cuff") if is_sleeve else "body"
			if not painted.has(key):
				painted[key] = _print(material, colors, pattern, key) if is_print else _paint(material, colors)
			part.set_surface_override_material(i, painted[key])


static func _paint(material: BaseMaterial3D, colors: Dictionary) -> Material:
	var paint_name := material.resource_name
	var is_clay := CLAY.has(paint_name)
	if not is_clay and not colors.has(paint_name):
		return null
	var result: BaseMaterial3D = material.duplicate()
	result.albedo_color = colors.get(paint_name, material.albedo_color)
	if is_clay:
		result.roughness = 0.88
		result.metallic_specular = 0.3
		result.normal_enabled = true
		result.normal_texture = _thumb_marks()
		result.normal_scale = 0.55
		result.uv1_triplanar = true
		result.uv1_scale = Vector3.ONE * 3.2
	return result


static func _print(material: BaseMaterial3D, colors: Dictionary, pattern: String, piece: String) -> Material:
	var result := ShaderMaterial.new()
	result.shader = PRINT
	result.set_shader_parameter("shirt", colors["Shirt"])
	result.set_shader_parameter("stripe", colors["Stripe"])
	result.set_shader_parameter("kind", PATTERNS.find(pattern))
	result.set_shader_parameter("is_sleeve", piece != "body")
	result.set_shader_parameter("start", 0.173 if piece == "cuff" else 0.0)
	if material.normal_enabled and material.normal_texture:
		result.set_shader_parameter("knit", material.normal_texture)
		result.set_shader_parameter("knit_depth", material.normal_scale)
	return result


## Soft dents, as if somebody had pressed the clay into shape with their thumbs.
static func _thumb_marks() -> NoiseTexture2D:
	if _thumbs == null:
		var noise := FastNoiseLite.new()
		noise.noise_type = FastNoiseLite.TYPE_CELLULAR
		noise.cellular_return_type = FastNoiseLite.RETURN_DISTANCE
		noise.frequency = 0.03
		noise.fractal_octaves = 2
		noise.domain_warp_enabled = true
		noise.domain_warp_amplitude = 18.0
		_thumbs = NoiseTexture2D.new()
		_thumbs.width = 256
		_thumbs.height = 256
		_thumbs.seamless = true
		_thumbs.as_normal_map = true
		_thumbs.bump_strength = 5.0
		_thumbs.noise = noise
	return _thumbs
