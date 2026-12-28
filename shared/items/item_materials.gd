extends RefCounted
## Surfaces the items are made of. Each one is made once and then shared.

const WORLD_MAP := [
	"............####....................",
	"......####.#####.....#.....####.....",
	".##########.###....###############..",
	".#...######......##.##############..",
	"......#####......################...",
	"......#####......##.##.#########.#..",
	".......###......#########.#####.....",
	"........##......########..##.##.....",
	"..........###....#######..#..#.#....",
	"..........#####....####......####...",
	"..........#####....####.......###...",
	"...........###.....###.#.....#####..",
	"...........##......##........##.##..",
	"...........#......................#.",
	"...........#........................",
	"....................................",
	"..################################..",
	"####################################",
]

static var _made := {}


## Shiny molded plastic or enamel.
static func plastic(color: Color) -> StandardMaterial3D:
	return _shared("plastic", color, func(m: StandardMaterial3D) -> void:
		m.roughness = 0.32
		m.clearcoat_enabled = true
		m.clearcoat = 0.5
		m.clearcoat_roughness = 0.15)


## Glazed pottery.
static func ceramic(color: Color) -> StandardMaterial3D:
	return _shared("ceramic", color, func(m: StandardMaterial3D) -> void:
		m.roughness = 0.2
		m.clearcoat_enabled = true
		m.clearcoat = 1.0
		m.clearcoat_roughness = 0.05)


## Not fully metallic, so it still shows its color in a dark room.
static func metal(color: Color, roughness := 0.28) -> StandardMaterial3D:
	return _shared("metal%s" % roughness, color, func(m: StandardMaterial3D) -> void:
		m.metallic = 0.45
		m.metallic_specular = 0.8
		m.roughness = roughness)


static func matte(color: Color) -> StandardMaterial3D:
	return _shared("matte", color, func(m: StandardMaterial3D) -> void: m.roughness = 0.85)


## Plush and cloth.
static func fabric(color: Color) -> StandardMaterial3D:
	return _shared("fabric", color, func(m: StandardMaterial3D) -> void:
		m.roughness = 1.0
		m.rim_enabled = true
		m.rim = 0.5
		m.rim_tint = 0.7
		m.normal_enabled = true
		m.normal_scale = 0.8
		m.normal_texture = _noise(0.09, true)
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * 9.0)


static func wood(color: Color) -> StandardMaterial3D:
	return _shared("wood", color, func(m: StandardMaterial3D) -> void:
		m.roughness = 0.45
		m.albedo_texture = _noise(0.03, false, 0.5)
		m.uv1_triplanar = true
		m.uv1_scale = Vector3(2.0, 22.0, 2.0)
		m.clearcoat_enabled = true
		m.clearcoat = 0.3)


## Terracotta, stone and other rough things.
static func clay(color: Color) -> StandardMaterial3D:
	return _shared("clay", color, func(m: StandardMaterial3D) -> void:
		m.roughness = 0.9
		m.albedo_texture = _noise(0.05, false, 0.2)
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * 8.0)


static func glass(color: Color, order := 1) -> StandardMaterial3D:
	return _shared("glass%d" % order, color, func(m: StandardMaterial3D) -> void:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.04
		m.metallic_specular = 0.9
		m.render_priority = order)


## Gives off a soft light of its own.
static func glow(color: Color, strength: float) -> StandardMaterial3D:
	return _shared("glow%s" % strength, color, func(m: StandardMaterial3D) -> void:
		m.roughness = 0.9
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = strength
		m.cull_mode = BaseMaterial3D.CULL_DISABLED)


## Lit from inside: brightest around the bulb, darker toward the rims.
static func lampshade() -> StandardMaterial3D:
	return _shared("lampshade", Color(1.0, 0.9, 0.7), func(m: StandardMaterial3D) -> void:
		var light := Gradient.new()
		light.offsets = [0.0, 0.55, 1.0]
		light.colors = [Color(0.5, 0.2, 0.05), Color(1.0, 0.7, 0.32), Color(0.75, 0.4, 0.13)]
		var texture := GradientTexture2D.new()
		texture.gradient = light
		texture.fill_from = Vector2.ZERO
		texture.fill_to = Vector2.DOWN
		m.roughness = 0.9
		m.emission_enabled = true
		m.emission = Color.WHITE
		m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		m.emission_texture = texture
		m.emission_energy_multiplier = 0.85
		m.cull_mode = BaseMaterial3D.CULL_DISABLED)


static func world_map() -> StandardMaterial3D:
	return _shared("world", Color.WHITE, func(m: StandardMaterial3D) -> void:
		m.roughness = 0.35
		m.clearcoat_enabled = true
		m.clearcoat = 0.6
		m.albedo_texture = _paint(384, 192, _world_color))


static func painted_porcelain() -> StandardMaterial3D:
	return _shared("porcelain", Color.WHITE, func(m: StandardMaterial3D) -> void:
		m.roughness = 0.18
		m.clearcoat_enabled = true
		m.clearcoat = 1.0
		m.clearcoat_roughness = 0.05
		m.albedo_texture = _paint(512, 256, _porcelain_color))


static func _shared(finish: String, color: Color, setup: Callable) -> StandardMaterial3D:
	var key := finish + color.to_html()
	if not _made.has(key):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		setup.call(material)
		_made[key] = material
	return _made[key]


static func _noise(frequency: float, bumps: bool, contrast := 1.0) -> ImageTexture:
	var key := "noise%s%s" % [frequency, bumps]
	if not _made.has(key):
		var noise := FastNoiseLite.new()
		noise.frequency = frequency
		var image := noise.get_seamless_image(128, 128)
		image.convert(Image.FORMAT_RGBA8)
		if bumps:
			image.bump_map_to_normal_map(6.0)
		else:
			# Fade it toward gray, then brighten, so it only shades the color a little.
			image.adjust_bcs(1.0, contrast, 1.0)
			image.adjust_bcs(1.7, 1.0, 1.0)
		image.generate_mipmaps()
		_made[key] = ImageTexture.create_from_image(image)
	return _made[key]


static func _paint(width: int, height: int, pick_color: Callable) -> ImageTexture:
	var image := Image.create_empty(width, height, false, Image.FORMAT_RGB8)
	for y in height:
		for x in width:
			image.set_pixel(x, y, pick_color.call(Vector2((x + 0.5) / width, (y + 0.5) / height)))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


static func _land(column: int, row: int) -> float:
	return 1.0 if WORLD_MAP[clampi(row, 0, 17)][posmod(column, 36)] == "#" else 0.0


static func _world_color(uv: Vector2) -> Color:
	# Blend the coarse map between cells, then wobble it so coasts look natural.
	var wobble := Vector2(sin(uv.y * 90.0) + sin(uv.x * 170.0 + 2.0), sin(uv.x * 130.0) + sin(uv.y * 75.0 + uv.x * 60.0)) * 0.13
	var spot := uv * Vector2(36, 18) - Vector2(0.5, 0.5) + wobble
	var column := floori(spot.x)
	var row := floori(spot.y)
	var part := spot - Vector2(column, row)
	var land := lerpf(
		lerpf(_land(column, row), _land(column + 1, row), part.x),
		lerpf(_land(column, row + 1), _land(column + 1, row + 1), part.x), part.y)
	var sea := Color(0.08, 0.36, 0.72).lerp(Color(0.25, 0.65, 0.88), smoothstep(0.1, 0.45, land))
	var north := absf(uv.y - 0.5) * 2.0
	var ground := Color(0.88, 0.72, 0.36).lerp(Color(0.27, 0.62, 0.25), smoothstep(0.12, 0.42, absf(north - 0.24) + 0.1))
	ground = ground.lerp(Color(0.95, 0.97, 1.0), smoothstep(0.72, 0.84, north))
	return sea.lerp(ground, smoothstep(0.44, 0.52, land))


static func _porcelain_color(uv: Vector2) -> Color:
	var height := 1.0 - uv.y
	var ink := 0.0
	# Flowers around the belly.
	var cell := Vector2(fposmod(uv.x * 5.0, 1.0) - 0.5, (height - 0.5) * 3.3)
	var reach := 0.27 + 0.1 * cos(cell.angle() * 6.0)
	ink = maxf(ink, smoothstep(reach + 0.02, reach - 0.02, cell.length()) * smoothstep(0.09, 0.12, cell.length()))
	ink = maxf(ink, smoothstep(0.06, 0.04, cell.length()))
	var gap := Vector2(fposmod(uv.x * 5.0 + 0.5, 1.0) - 0.5, (height - 0.5) * 3.3)
	ink = maxf(ink, smoothstep(0.02, 0.0, absf(gap.x) + absf(gap.y) * 0.35 - 0.1) * 0.85)
	# Pointed leaves at the foot and shoulder, and plain bands between.
	var leaf := absf(fposmod(uv.x * 14.0, 1.0) - 0.5) * 2.0
	if height > 0.16 and height < 0.32:
		ink = maxf(ink, smoothstep(0.04, -0.04, leaf - (0.32 - height) / 0.16))
	if height > 0.68 and height < 0.78:
		ink = maxf(ink, smoothstep(0.04, -0.04, leaf - (height - 0.68) / 0.1))
	for band: float in [0.15, 0.345, 0.655, 0.79, 0.93]:
		ink = maxf(ink, smoothstep(0.013, 0.008, absf(height - band)))
	return Color(0.95, 0.96, 0.98).lerp(Color(0.06, 0.16, 0.62), ink)
