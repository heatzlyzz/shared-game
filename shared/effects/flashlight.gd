extends SpotLight3D
## A torch beam with a soft hot middle and faint reflector rings. It trails a little behind
## the eyes, and shows a hint of a cone and dust in the air.

const LAG := 16.0
const MAX_LAG := 0.1
const FULL_ENERGY := 7.0
const CONE_LENGTH := 3.2

static var _pattern: ImageTexture

## How strong the cone looks. Lower while both hands carry something.
var cone_strength := 1.0

var _trail := Quaternion.IDENTITY
var _time := 0.0
var _cone_material := ShaderMaterial.new()


func _ready() -> void:
	if _pattern == null:
		_pattern = _draw_pattern()
	light_projector = _pattern
	light_energy = FULL_ENERGY
	_add_cone()
	_add_dust()
	visibility_changed.connect(_click)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	var eyes: Quaternion = get_parent().global_basis.get_rotation_quaternion()
	_trail = _trail.slerp(eyes, 1.0 - exp(-LAG * delta))
	var angle := _trail.angle_to(eyes)
	if angle > MAX_LAG:
		_trail = eyes.slerp(_trail, MAX_LAG / angle)
	var sway := Quaternion.from_euler(Vector3(sin(_time * 1.3) * 0.004, sin(_time * 0.9 + 1.0) * 0.005 + 0.02, 0.0))
	quaternion = eyes.inverse() * _trail * sway
	_cone_material.set_shader_parameter("strength", 0.17 * cone_strength)


## The bulb takes a moment to settle when switched on.
func _click() -> void:
	if not is_visible_in_tree():
		return
	_trail = get_parent().global_basis.get_rotation_quaternion()
	light_energy = FULL_ENERGY * 0.3
	var tween := create_tween()
	tween.tween_property(self, "light_energy", FULL_ENERGY * 1.15, 0.05)
	tween.tween_property(self, "light_energy", FULL_ENERGY, 0.12)


static func _draw_pattern() -> ImageTexture:
	const SIZE := 256
	var image := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGB8)
	for y in SIZE:
		for x in SIZE:
			var at := Vector2(x + 0.5, y + 0.5) / SIZE * 2.0 - Vector2.ONE
			var far := at.length()
			# Nothing off the shelf is perfectly round.
			var wobble := 1.0 + 0.025 * sin(at.angle() * 3.0 + 1.0) + 0.012 * sin(at.angle() * 7.0)
			var r := far * wobble
			var light := 0.72 * exp(-pow(r / 0.33, 2.0)) # hot middle
			light += 0.34 * smoothstep(1.0, 0.62, r) # wide spill
			light += 0.05 * exp(-pow((r - 0.5) / 0.035, 2.0)) # reflector rings
			light += 0.035 * exp(-pow((r - 0.7) / 0.05, 2.0))
			light -= 0.045 * exp(-pow((r - 0.41) / 0.04, 2.0))
			light *= smoothstep(1.0, 0.9, far)
			var warm := smoothstep(0.1, 0.9, r)
			image.set_pixel(x, y, Color(light, light * lerpf(1.0, 0.93, warm), light * lerpf(1.0, 0.78, warm)))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


func _add_cone() -> void:
	var shape := CylinderMesh.new()
	shape.top_radius = 0.035
	shape.bottom_radius = 0.72
	shape.height = CONE_LENGTH
	shape.radial_segments = 40
	shape.rings = 6
	shape.cap_top = false
	shape.cap_bottom = false
	_cone_material.shader = preload("res://shared/effects/beam.gdshader")
	var cone := MeshInstance3D.new()
	cone.mesh = shape
	cone.material_override = _cone_material
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Starts at the lens of the torch in the right hand.
	cone.position = Vector3(0.02, -0.06, -0.5 - CONE_LENGTH / 2.0)
	cone.rotation.x = PI / 2.0
	add_child(cone)


func _add_dust() -> void:
	var motion := ParticleProcessMaterial.new()
	motion.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	motion.emission_box_extents = Vector3(1.8, 1.1, 1.9)
	motion.gravity = Vector3(0, -0.006, 0)
	motion.direction = Vector3(0.4, 1, 0.2)
	motion.spread = 180.0
	motion.initial_velocity_min = 0.01
	motion.initial_velocity_max = 0.05
	motion.scale_min = 0.4
	motion.scale_max = 1.3
	var fade := Gradient.new()
	fade.offsets = [0.0, 0.25, 0.7, 1.0]
	fade.colors = [Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)]
	motion.color_ramp = GradientTexture1D.new()
	motion.color_ramp.gradient = fade
	var speck := QuadMesh.new()
	speck.size = Vector2.ONE * 0.007
	speck.material = ShaderMaterial.new()
	speck.material.shader = preload("res://shared/effects/dust.gdshader")
	var dust := GPUParticles3D.new()
	dust.amount = 150
	dust.lifetime = 7.0
	dust.preprocess = 5.0
	dust.local_coords = false
	dust.process_material = motion
	dust.draw_pass_1 = speck
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dust.position.z = -2.2
	dust.visibility_aabb = AABB(Vector3(-4, -4, -4), Vector3(8, 8, 8))
	add_child(dust)
