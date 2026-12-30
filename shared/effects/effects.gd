class_name Effects
extends RefCounted
## Short effects that clean up after themselves. `parent` is any node in the 3D scene.

const HARD_BUMP := 3.0
## Metres a sound ring travels for each point on the noise meter.
const REACH_PER_NOISE := 0.085

static var _soft_dot: GradientTexture2D
static var _star: ArrayMesh
static var _dust_mesh: QuadMesh
static var _snow_lump: SphereMesh


## A bump you can hear: a sound ring, and stars when it was a hard one.
static func bump(parent: Node, at: Vector3, loudness: float, noise: float) -> void:
	noise_ring(parent, at, noise)
	if loudness > HARD_BUMP:
		stars(parent, at)


## A ring that runs over the floor and furniture as far as the noise carried.
## `noise` is how much it adds to the noise meter.
static func noise_ring(parent: Node, at: Vector3, noise: float) -> void:
	var reach := clampf(0.7 + noise * REACH_PER_NOISE, 0.7, 5.5)
	var how_loud := smoothstep(4.0, 32.0, noise)
	var material := ShaderMaterial.new()
	material.shader = preload("res://shared/effects/noise_ring.gdshader")
	material.set_shader_parameter("reach", reach)
	material.set_shader_parameter("strength", lerpf(0.16, 0.6, how_loud))
	material.set_shader_parameter("tint", Color(0.66, 0.74, 1.0).lerp(Color(1.0, 0.5, 0.25), how_loud))
	var ball := SphereMesh.new()
	ball.radial_segments = 24
	ball.rings = 12
	ball.radius = reach * 1.12
	ball.height = ball.radius * 2.0
	ball.material = material
	var ring := MeshInstance3D.new()
	ring.mesh = ball
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(ring)
	ring.global_position = at + Vector3.UP * 0.03
	var tween := ring.create_tween()
	tween.tween_method(func(value: float): material.set_shader_parameter("progress", value), 0.0, 1.0, 0.45 + reach * 0.13) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(ring.queue_free)


## A soft puff of dust around the foot of something that was just put down.
static func puff(parent: Node, at: Vector3, width := 0.2) -> void:
	if _dust_mesh == null:
		var look := _particle_material()
		look.albedo_texture = _dot()
		look.proximity_fade_enabled = true
		look.proximity_fade_distance = 0.05
		_dust_mesh = QuadMesh.new()
		_dust_mesh.size = Vector2.ONE * 0.13
		_dust_mesh.material = look
	var dust := _burst(parent, at + Vector3.UP * 0.02, _dust_mesh, 12, 0.6)
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	dust.emission_ring_axis = Vector3.UP
	dust.emission_ring_height = 0.01
	dust.emission_ring_radius = width * 0.55
	dust.emission_ring_inner_radius = width * 0.45
	dust.direction = Vector3.UP
	dust.spread = 50.0
	dust.initial_velocity_min = 0.08
	dust.initial_velocity_max = 0.2
	dust.radial_accel_min = 0.5
	dust.radial_accel_max = 1.2
	dust.damping_min = 0.6
	dust.damping_max = 0.9
	dust.gravity = Vector3.UP * 0.1
	dust.scale_amount_min = 0.6
	dust.scale_amount_curve = _curve([Vector2(0, 0.35), Vector2(0.35, 1.0), Vector2(1, 1.25)])
	dust.color_ramp = _fade(Color(0.9, 0.84, 0.76, 0.42))


## Lumps and powder that jump off whatever a snowball lands on.
static func snow(parent: Node, at: Vector3, away: Vector3) -> void:
	if _snow_lump == null:
		_snow_lump = SphereMesh.new()
		_snow_lump.radius = 0.034
		_snow_lump.height = 0.058
		_snow_lump.radial_segments = 8
		_snow_lump.rings = 4
		var look := StandardMaterial3D.new()
		look.albedo_color = Color("eef4ff")
		look.roughness = 0.95
		_snow_lump.material = look
	var lumps := _burst(parent, at, _snow_lump, 18, 0.7)
	lumps.direction = away
	lumps.spread = 68.0
	lumps.initial_velocity_min = 1.0
	lumps.initial_velocity_max = 3.4
	lumps.gravity = Vector3.DOWN * 8.0
	lumps.scale_amount_min = 0.4
	lumps.scale_amount_max = 1.5
	lumps.scale_amount_curve = _curve([Vector2(0, 1.0), Vector2(0.6, 0.85), Vector2(1, 0.0)])
	puff(parent, at, 0.45)


## Cartoon stars for a hard knock.
static func stars(parent: Node, at: Vector3) -> void:
	if _star == null:
		_star = _make_star()
	var burst := _burst(parent, at + Vector3.UP * 0.12, _star, 8, 0.75)
	burst.direction = Vector3.UP
	burst.spread = 75.0
	burst.initial_velocity_min = 0.9
	burst.initial_velocity_max = 1.9
	burst.gravity = Vector3.DOWN * 3.2
	burst.damping_min = 0.8
	burst.damping_max = 1.4
	burst.angle_max = 72.0
	burst.angular_velocity_min = -260.0
	burst.angular_velocity_max = 260.0
	burst.scale_amount_min = 0.8
	burst.scale_amount_max = 1.6
	burst.scale_amount_curve = _curve([Vector2(0, 0.2), Vector2(0.15, 1.0), Vector2(0.6, 0.9), Vector2(1, 0.0)])


## Floating letters Z above a sleeper. Keep the result and set `is_asleep` on it.
static func zs(parent: Node, at: Vector3, size := 1.0) -> SleepZs:
	var letters := SleepZs.new(size)
	parent.add_child(letters)
	letters.position = at
	return letters


## Twinkling stars around a label or picture on the results screen.
static func sparkle_on(control: Control, wait := 0.0) -> void:
	control.add_child(UiSparkles.new(Color(1, 0.93, 0.6), wait))


static func _burst(parent: Node, at: Vector3, mesh: Mesh, amount: int, life: float) -> CPUParticles3D:
	var burst := CPUParticles3D.new()
	burst.mesh = mesh
	burst.amount = amount
	burst.lifetime = life
	burst.one_shot = true
	burst.explosiveness = 0.95
	burst.lifetime_randomness = 0.3
	burst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	burst.finished.connect(burst.queue_free)
	burst.emitting = false
	parent.add_child(burst)
	burst.global_position = at
	# Starts once the caller has finished setting it up.
	burst.set_deferred("emitting", true)
	return burst


static func _particle_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.billboard_keep_scale = true
	return material


static func _dot() -> GradientTexture2D:
	if _soft_dot == null:
		var fade := Gradient.new()
		fade.offsets = [0.0, 0.45, 1.0]
		fade.colors = [Color.WHITE, Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)]
		_soft_dot = GradientTexture2D.new()
		_soft_dot.gradient = fade
		_soft_dot.fill = GradientTexture2D.FILL_RADIAL
		_soft_dot.fill_from = Vector2(0.5, 0.5)
		_soft_dot.fill_to = Vector2(0.5, 0.0)
	return _soft_dot


static func _fade(color: Color) -> Gradient:
	var ramp := Gradient.new()
	ramp.offsets = [0.0, 0.3, 1.0]
	ramp.colors = [Color(color, color.a * 0.6), color, Color(color, 0.0)]
	return ramp


static func _curve(points: Array[Vector2]) -> Curve:
	var curve := Curve.new()
	curve.max_value = 1.5
	for point in points:
		curve.add_point(point)
	return curve


## A chubby five-pointed star with a darker edge.
static func _make_star() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for layer: Array in [[0.05, -0.001, Color(0.85, 0.42, 0.1)], [0.038, 0.0, Color(1.0, 0.85, 0.3)]]:
		for i in 10:
			tool.set_color(layer[2])
			tool.add_vertex(Vector3(0, 0, layer[1]))
			for step: int in [1, 0]:
				var reach: float = layer[0] * (1.0 if (i + step) % 2 == 0 else 0.56)
				var angle: float = PI / 2.0 + (i + step) * TAU / 10.0
				tool.add_vertex(Vector3(cos(angle) * reach, sin(angle) * reach, layer[1]))
	var look := _particle_material()
	look.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.cull_mode = BaseMaterial3D.CULL_DISABLED
	tool.set_material(look)
	return tool.commit()
