class_name PurpleFire
extends Node
## A secret: when HEAT_CAUTION warms himself at a fireplace, the fire turns purple.
## Every computer looks for itself, and all see the same burglars in the same places.

const REACH := 2.0
const LOOK_EVERY := 0.2
## Stands there this long, and the fire says hello.
const HELLO_AFTER := 1.5

var job: Job

## {place, flames, light, warm (its own color), violet, seconds}
var _fires: Array[Dictionary] = []
var _wait := 0.0


func _ready() -> void:
	for place in job.house.find_children("*", "StaticBody3D", true, false):
		if place.scene_file_path.ends_with("/fireplace.tscn"):
			var light: Light3D = place.get_node("FireLight")
			_fires.append({"place": place, "flames": place.get_node("Fire").find_children("*", "MeshInstance3D", true, false), "light": light, "warm": light.light_color, "violet": 0.0, "goal": 0.0, "seconds": 0.0})


func _process(delta: float) -> void:
	_wait -= delta
	if _wait <= 0.0:
		_wait = LOOK_EVERY
		for fire in _fires:
			fire["goal"] = 1.0 if _hot_one_at(fire["place"]) else 0.0
	for fire in _fires:
		var before: float = fire["seconds"]
		fire["seconds"] = before + delta if fire["goal"] > 0.0 else 0.0
		if before < HELLO_AFTER and fire["seconds"] >= HELLO_AFTER:
			_hello(fire["place"])
		if fire["violet"] != fire["goal"]:
			fire["violet"] = move_toward(fire["violet"], fire["goal"], delta * 1.4)
			fire["light"].light_color = (fire["warm"] as Color).lerp(HeatFlames.VIOLET, fire["violet"])
			for flame: GeometryInstance3D in fire["flames"]:
				flame.set_instance_shader_parameter("violet", fire["violet"])


## Is somebody close to this fire who is dressed as HEAT_CAUTION?
func _hot_one_at(place: Node3D) -> bool:
	for who in job.crew.everyone():
		var at := place.to_local(who.global_position)
		if at.z > 0.0 and absf(at.y) < 1.0 and at.length() < REACH and not who.is_hidden and _look_of(who).get("who", "") == "heat":
			return true
	return false


func _look_of(who: Node3D) -> Dictionary:
	return Career.look if who == job.player else Net.players.get(job.crew.id_of(who), {}).get("look", {})


## Quiet, so that nobody wakes up from it.
func _hello(place: Node3D) -> void:
	job.sounds.play_at("whoosh", place.global_position + Vector3.UP * 0.5, -18.0)
	HeatFlames.rise(place, Vector3(0, 0.62, 0.45), 0.17)
	if job.player.global_position.distance_to(place.global_position) < 5.0:
		Secrets.find("fire")
