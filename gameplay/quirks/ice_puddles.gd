class_name IcePuddles
extends Quirk
## An igloo is never quite dry. Walk onto a frozen puddle and you slide on, and a slide into a cupboard is loud.

const COUNT := 11
const GRIP := 0.07
const BUMP_SPEED := 1.6
const BUMP_NOISE := 16.0

var puddles: Array[Node3D] = []
var _sizes: Array[float] = []
var _speed := Vector3.ZERO
var _rest := 0.0
var _slid := {}


func begin(skip: Array[RID]) -> void:
	var rooms := job.house.get_node("Rooms").get_children()
	var ice := ShaderMaterial.new()
	ice.shader = preload("res://gameplay/quirks/ice.gdshader")
	for i in COUNT:
		var spot: Variant = free_floor(rooms[i % rooms.size()], Vector3(1.0, 0.3, 1.0), skip)
		if spot == null or puddles.any(func(other): return other.position.distance_to(spot) < 1.5):
			continue
		var wide := random.randf_range(0.62, 0.85)
		var puddle := MeshInstance3D.new()
		puddle.mesh = PlaneMesh.new()
		puddle.mesh.size = Vector2.ONE * wide * 2.3
		puddle.material_override = ice
		puddle.set_instance_shader_parameter("dice", random.randf())
		puddle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		puddle.position = spot + Vector3.UP * 0.006
		add_child(puddle)
		puddles.append(puddle)
		_sizes.append(wide)


func _physics_process(delta: float) -> void:
	_rest -= delta
	var player := job.player
	player.grip = 1.0
	if job.phase != Job.Phase.WORK or player.is_climbing or player.is_hidden:
		return
	var is_fast := Vector2(player.velocity.x, player.velocity.z).length() > 2.0
	for i in puddles.size():
		var way := player.global_position - puddles[i].global_position
		if absf(way.y) < 0.3 and Vector2(way.x, way.z).length() < _sizes[i] and not player.is_sneaking:
			player.grip = GRIP
			if is_fast and not _slid.has(i):
				_slid[i] = true
				job.sounds.play("slide", -8.0)
				if _slid.size() >= 3 and not job.extras.homeowner.was_woken:
					Settings.win_trophy("slide")
	# A sudden stop means something was in the way.
	var flat := Vector3(player.velocity.x, 0, player.velocity.z)
	if player.grip < 1.0 and _speed.length() > BUMP_SPEED and flat.length() < _speed.length() * 0.45 and player.is_on_wall() and _rest <= 0.0:
		_rest = 1.0
		_bump.rpc_id(1)
	_speed = flat


@rpc("any_peer", "call_local", "reliable")
func _bump() -> void:
	var somebody := job.crew.find(Net.sender())
	if Net.is_host() and somebody and job.phase == Job.Phase.WORK:
		job.play_for_all("thud", somebody.global_position, 0.0)
		job.play_for_all("bonk", somebody.global_position, -5.0)
		job.extras.add_noise(BUMP_NOISE, somebody.global_position)
