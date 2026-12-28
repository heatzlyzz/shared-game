class_name LighthouseBeam
extends Quirk
## The lamp of the lighthouse sweeps through one window after the other. In its light there is no hiding in the
## dark. Twice a night Gill gets up to check that it still turns.

const TURN_SECONDS := 11.0
const ENERGY := 17.0
const SHAFT_LENGTH := 5.5
## Parts of the night after which he gets up.
const ROUNDS: Array[float] = [0.3, 0.68]

var beams: Array[SpotLight3D] = []
var _directions: Array[float] = []
var _shafts: Array[ShaderMaterial] = []
var _rounds_done := 0


func begin(_skip: Array[RID]) -> void:
	for thing in tools.things:
		if not thing is ClimbWindow:
			continue
		var beam := SpotLight3D.new()
		beam.light_color = Color(1.0, 0.84, 0.46)
		beam.spot_range = 9.0
		beam.spot_angle = 30.0
		beam.spot_attenuation = 0.6
		beam.shadow_enabled = true
		beam.visible = false
		add_child(beam)
		beam.global_position = thing.global_position + thing.inward * 0.2 + Vector3.UP * 0.35
		beams.append(beam)
		_add_shaft(beam)
		var middle := HousePlan.bounds(job.house_id).get_center()
		var way: Vector3 = thing.global_position - Vector3(middle.x, 0, middle.y)
		_directions.append(atan2(way.x, way.z))
		beam.set_meta("inward", thing.inward)
	# From now on it counts as light like any lamp.
	var lights: Array[Light3D] = []
	lights.assign(beams)
	tools.add_lights(lights)


func _physics_process(_delta: float) -> void:
	if job.phase != Job.Phase.WORK:
		return
	var worked := job.night_length - job.time_left
	var angle := worked / TURN_SECONDS * TAU
	for i in beams.size():
		var off := angle_difference(_directions[i], angle)
		var strength := clampf(1.0 - absf(off) / 0.62, 0.0, 1.0)
		beams[i].visible = strength > 0.02
		beams[i].light_energy = ENERGY * smoothstep(0.0, 0.5, strength)
		_shafts[i].set_shader_parameter("strength", smoothstep(0.0, 0.5, strength))
		var inward: Vector3 = beams[i].get_meta("inward")
		var way := inward.rotated(Vector3.UP, -off * 1.3) + Vector3.DOWN * 0.32
		beams[i].look_at(beams[i].global_position + way)
	if Net.is_host() and _rounds_done < ROUNDS.size() and worked > job.night_length * ROUNDS[_rounds_done]:
		_rounds_done += 1
		job.extras.get_up("Study" if _rounds_done == 1 else "LivingRoom", "%s gets up to check the lamp. Hide!")


## A cone of glowing dust, so that you can see the beam coming.
func _add_shaft(beam: SpotLight3D) -> void:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.3
	cone.bottom_radius = 1.7
	cone.height = SHAFT_LENGTH
	cone.radial_segments = 40
	cone.cap_top = false
	cone.cap_bottom = false
	var dust := ShaderMaterial.new()
	dust.shader = preload("res://gameplay/quirks/beam_shaft.gdshader")
	cone.material = dust
	var shaft := MeshInstance3D.new()
	shaft.mesh = cone
	shaft.rotation.x = PI / 2.0
	shaft.position.z = -SHAFT_LENGTH / 2.0
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.add_child(shaft)
	_shafts.append(dust)
