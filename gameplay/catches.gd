class_name Catches
extends Node
## Throw something to a friend, and they catch it out of the air: no noise, and no walking.
## They have to face it, with nothing in their hands. The host decides who catches what.

const REACH := 1.0
## Farther than this, nobody aims at a friend any more.
const FARTHEST := 6.5
const NEAREST := 1.5
const AIM := deg_to_rad(14.0)
const LONGEST_FLIGHT := 2.5
## Right after a throw it is still in the hands.
const LEAVES_HANDS := 0.1
const LINES := ["%s caught the %s! Nice throw, %s.", "%s has the %s. What an arm, %s!", "Hop! %s caught the %s from %s."]

var job: Job
## Item number -> [who threw it, for how long it flies]
var _flying := {}


func _ready() -> void:
	job.player.pass_to = friend_ahead
	if not Net.is_host():
		set_physics_process(false)
		return
	for i in job.items.size():
		job.items[i].body_entered.connect(func(body):
			if not body is Player: # bouncing off a tummy is fine
				_flying.erase(i))


## Host only.
func was_thrown(index: int, by: int) -> void:
	_flying[index] = [by, 0.0]


## The friend this player is looking at, who could catch something now. Or null.
func friend_ahead() -> Node3D:
	var player := job.player
	var eyes := player.eye_position()
	var best: Node3D = null
	var smallest := AIM
	for friend in job.crew.everyone():
		if friend == player or not _is_free(friend):
			continue
		var way := chest(friend) - eyes
		var off := (-player.camera.global_basis.z).angle_to(way)
		if off < smallest and way.length() > NEAREST and way.length() < FARTHEST and _is_clear(eyes, chest(friend)):
			smallest = off
			best = friend
	return best


static func chest(somebody: Node3D) -> Vector3:
	return somebody.eye_position() + Vector3.DOWN * 0.3


## The speed that brings something from here to there in a nice curve.
static func lob(from: Vector3, to: Vector3) -> Vector3:
	var way := to - from
	var seconds := clampf(way.length() / 6.0, 0.3, 0.85)
	var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
	return way / seconds + Vector3.UP * gravity * seconds * 0.5


func _is_free(somebody: Node3D) -> bool:
	if somebody.is_hidden or somebody.emote != "":
		return false
	var id := job.crew.id_of(somebody)
	if id == Modes.witness() or job.holders().values().has(id) or job.heavy.is_hauling(id):
		return false
	if somebody is Player:
		return somebody.held_item == null and somebody.hauling == null and not somebody.is_climbing
	return not (Net.moves.get(id, []).size() > 5 and bool(Net.moves[id][5]))


func _is_clear(from: Vector3, to: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [job.player.get_rid()] + job.items.map(func(item): return item.get_rid())
	return job.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _physics_process(delta: float) -> void:
	if job.phase != Job.Phase.WORK:
		return
	for index: int in _flying.keys():
		var flight: Array = _flying[index]
		flight[1] += delta
		if flight[1] > LONGEST_FLIGHT or job.holders().has(index):
			_flying.erase(index)
			continue
		if flight[1] < LEAVES_HANDS:
			continue
		var item := job.items[index]
		if job.fight.is_stopped(index, flight[0]):
			if _flying.get(index) == flight: # not on its way back
				_flying.erase(index)
			continue
		for somebody in job.crew.everyone():
			if job.crew.id_of(somebody) != flight[0] and _can_catch(somebody, item):
				_flying.erase(index)
				_catch(index, job.crew.id_of(somebody), flight[0])
				break


func _can_catch(somebody: Node3D, item: Grabbable) -> bool:
	var middle := chest(somebody)
	if item.global_position.distance_to(middle) > REACH or not _is_free(somebody):
		return false
	var comes_from := -item.linear_velocity * Vector3(1, 0, 1)
	var looks := Vector3.FORWARD.rotated(Vector3.UP, somebody.global_rotation.y)
	return looks.dot(comes_from.normalized()) > 0.25 and _is_clear(middle, item.global_position)


func _catch(index: int, id: int, by: int) -> void:
	job.hand_over(index, id)
	job.story.note(id)["catches"] += 1
	job.play_for_all(job.items[index].sound("lift"), job.items[index].global_position)
	job.play_for_all("pop", job.items[index].global_position, -4.0)
	job.extras.say_to_all(LINES.pick_random() % [_name(id), job.items[index].item_name, _name(by)])
	_caught.rpc(index, id)


func _name(id: int) -> String:
	if id == BatFight.BATTER:
		return job.extras.homeowner.info["grandpa"]
	return Net.players.get(id, {}).get("name", "Somebody")


@rpc("authority", "call_local", "reliable")
func _caught(index: int, id: int) -> void:
	if id != Net.my_id() or job.phase != Job.Phase.WORK:
		return
	if job.player.take(job.items[index]):
		Settings.win_trophy("catch")
	else:
		job.drop_caught(index)
