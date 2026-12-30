class_name FrontDoor
extends Usable
## Some people do lock their front door at night. Then somebody has to find another way in, and turn the key
## from the inside for everybody else. Gary has a key. Nobody knows since when.

enum { LOCKED, OPEN }

const QUIET_SECONDS := 1.4
const FAST_SECONDS := 0.35
const CLOSED_TURN := PI
const GARY_DISTANCE := 1.5

var job: Job
## Is there no window to climb through either? Then the outside prompt talks about the tree house.
var has_tree_house := false

var _leaf: Node3D
var _open_turn := 0.0
var _shape := CollisionShape3D.new()
var _plate := Node3D.new()


func _ready() -> void:
	global_position = Vector3(HousePlan.DOOR.x, 1.0, HousePlan.DOOR.y - 0.12)
	_leaf = job.house.find_child("FrontDoor", true, false)
	_open_turn = _leaf.rotation.y
	# The floor for walking is measured with the door open, or grandpa and Gary would think there is no way out.
	_leaf.get_node("Collision").set_deferred("disabled", true)
	_leaf.rotation.y = CLOSED_TURN
	var body := StaticBody3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.1, 2.4, 0.12)
	_shape.shape = box
	body.position = Vector3(0, 0.2, 0)
	body.add_child(_shape)
	add_child(body)
	add_child(_plate)
	_add_padlock()


func is_locked() -> bool:
	return state == LOCKED


func prompt(player: Player) -> String:
	if not is_locked():
		return ""
	if _is_inside(player):
		return "[E] hold to turn the key quietly" if player.is_sneaking else "[E] hold to unlock the door (clunk!)"
	return "Locked, and so are the windows. But that tree house..." if has_tree_house else "Locked! Try the windows around the house."


func can_use(player: Player) -> bool:
	return is_locked() and _is_inside(player)


func hold_seconds(player: Player) -> float:
	return QUIET_SECONDS if player.is_sneaking else FAST_SECONDS


func wanted_state(_player_id: int) -> int:
	return OPEN


func sound() -> String:
	return "unlock"


func noise(is_sneaking: bool) -> float:
	return 1.0 if is_sneaking else 12.0


func set_state(value: int) -> void:
	super(value)
	_shape.set_deferred("disabled", not is_locked())
	_leaf.get_node("Collision").set_deferred("disabled", is_locked())
	_plate.visible = is_locked()


func _process(delta: float) -> void:
	var gary: Node3D = job.rival
	var is_wide := not is_locked() or (gary != null and gary.visible and gary.global_position.distance_to(global_position * Vector3(1, 0, 1)) < GARY_DISTANCE)
	_leaf.rotation.y = lerp_angle(_leaf.rotation.y, _open_turn if is_wide else CLOSED_TURN, 1.0 - exp(-7.0 * delta))


func _is_inside(somebody: Node3D) -> bool:
	return somebody.global_position.z < global_position.z


## Big and golden, so that everybody sees from the truck what is going on.
func _add_padlock() -> void:
	var kit := preload("res://world/lib/mesh_kit.gd").new(3)
	var gold := Color("f0b43c")
	var steel := Color("8d93a6")
	var at := Vector3(-0.3, 0.12, 0.26)
	for turn: float in [-14.0, 14.0]:
		kit.box("metal", Vector3(1.12, 0.05, 0.025), Vector3(0, 0.12, 0.2), steel, 0.01, Vector3(0, 0, turn))
	at.x = 0.0
	kit.box("metal", Vector3(0.23, 0.2, 0.085), at, gold, 0.035)
	for i in 9:
		var from := PI * i / 9.0
		var to := PI * (i + 1) / 9.0
		kit.rod("metal", at + Vector3(cos(from) * 0.075, 0.12 + sin(from) * 0.085, 0), at + Vector3(cos(to) * 0.075, 0.12 + sin(to) * 0.085, 0), 0.017, steel)
	kit.ball("paint", 0.026, at + Vector3(0, 0.02, 0.043), Color("3a2a20"), Vector3(1, 1, 0.3), 10)
	kit.box("paint", Vector3(0.018, 0.06, 0.012), at + Vector3(0, -0.02, 0.043), Color("3a2a20"), 0.004)
	kit.commit(_plate)
