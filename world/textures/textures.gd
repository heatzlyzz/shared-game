class_name Textures
extends RefCounted
## The game's shared surfaces, made by art/textures/make.py. All of them are neutral, so any
## colour works on top. dress() puts them on a model by looking at the names of its materials.

const DIR := "res://world/textures/%s_%s.webp"
## How many metres one picture covers.
const METRES := {"wood": 1.0, "floor": 2.4, "siding": 1.2, "brick": 1.1, "plaster": 2.0, "shingles": 1.0,
	"asphalt": 2.0, "concrete": 2.0, "paving": 2.0, "fabric": 0.6, "knit": 0.22, "carpet": 1.2, "leather": 0.5,
	"metal": 1.2, "steel": 0.6, "tiles": 0.75, "bark": 0.8, "grass": 2.0, "soil": 1.0, "painted": 1.0}
## Average brightness of the colour pictures, so that a tint comes out as asked.
const MEAN := 0.45
## Surfaces with fibres, which should run along every board.
const BOARDS := ["wood", "painted"]
## Beginning of a material's name (small letters) -> surface. Longer names go first.
const RULES := [
	["snow", "plaster"], ["roof", "shingles"], ["brick", "brick"], ["chimney", "brick"], ["wood", "wood"], ["bark", "bark"], ["door", "wood"],
	["stone", "concrete"], ["clay stone", "concrete"], ["soil", "soil"], ["clay soil", "soil"], ["clay", "plaster"],
	["iron", "steel"], ["clay_brick", "plaster"], ["brass", "steel"], ["gold", "steel"], ["steel", "steel"], ["metal", "steel"],
	["trim", "painted"], ["plush", "fabric"], ["sack", "fabric"], ["pajamas", "knit"], ["stripes", "knit"], ["shirt", "knit"], ["stripe", "knit"],
	["cream", "fabric"], ["mustard", "fabric"], ["red", "fabric"], ["teal", "fabric"], ["sky", "fabric"], ["pink", "fabric"],
]
const SOFT := ["sofa", "armchair", "bed", "dog_bed", "dining_chair", "office_chair", "settle"]
## In the street, colours are paint on boards and metal rather than cloth.
const OUTSIDE := {"cream": "siding", "pink": "siding", "mint": "siding", "lilac": "siding", "white": "siding",
	"teal": "painted", "mustard": "painted", "red": "painted", "sky": "painted"}

static var _made := {}


## A material for shapes without texture positions: the picture is laid on from three sides.
## shaded: the model brings its own soft shade (vertex colours) and, for boards, its own texture positions.
static func make(surface: String, color: Color, outside := false, roughness := 1.0, shaded := false) -> StandardMaterial3D:
	var key := [surface, color, outside, roughness, shaded]
	if not _made.has(key):
		var material := StandardMaterial3D.new()
		_fill(material, surface, color, roughness)
		material.uv1_triplanar = not (shaded and surface in BOARDS)
		material.vertex_color_use_as_albedo = shaded
		material.uv1_world_triplanar = outside
		_made[key] = material
	return _made[key]


## Gives every plain material of a model its surface. Things that glow or are see-through stay as they are.
static func dress(model: Node, outside := false) -> void:
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var old := mesh.get_active_material(i) as StandardMaterial3D
			if old == null or old.resource_name.is_empty() or old.emission_enabled or old.albedo_texture or old.transparency:
				continue
			var surface := _surface_for(old.resource_name.to_lower(), outside, _is_soft(mesh))
			if surface:
				var shaded := (mesh.mesh as ArrayMesh).surface_get_format(i) & Mesh.ARRAY_FORMAT_COLOR != 0 if mesh.mesh is ArrayMesh else false
				var new := make(surface, old.albedo_color, false, 1.0, shaded)
				new.resource_name = old.resource_name
				mesh.set_surface_override_material(i, new)


static func _surface_for(name: String, outside: bool, soft: bool) -> String:
	if outside:
		for start: String in OUTSIDE:
			if name.begins_with(start):
				return OUTSIDE[start]
	if not outside and not soft and (name.begins_with("teal") or name.begins_with("cream")):
		return "painted" if name.begins_with("teal") else "" # painted doors, paper
	for rule in RULES:
		if name.begins_with(rule[0]):
			return rule[1]
	return ""


## Sofas and beds wear cloth where cabinets wear paint.
static func _is_soft(node: Node) -> bool:
	while node:
		if node.scene_file_path.get_file().get_basename() in SOFT:
			return true
		node = node.get_parent()
	return false


static func _fill(material: StandardMaterial3D, surface: String, color: Color, roughness: float) -> void:
	material.albedo_texture = load(DIR % [surface, "c"])
	var tint := color.srgb_to_linear() * (1.0 / MEAN)
	tint.a = color.a
	material.albedo_color = tint.linear_to_srgb()
	material.normal_enabled = true
	material.normal_texture = load(DIR % [surface, "n"])
	material.roughness_texture = load(DIR % [surface, "r"])
	material.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	material.roughness = roughness
	material.ao_enabled = true
	material.ao_texture = material.roughness_texture
	material.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	material.ao_light_affect = 0.35
	if surface == "steel":
		material.metallic = 0.75
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	material.uv1_scale = Vector3.ONE / float(METRES[surface])
