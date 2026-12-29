class_name Crew
extends Node3D
## Everybody in this scene: the player at this computer, and friends who are online.

const SENDS_PER_SECOND := 20.0

var player: Player
var sounds: SoundBox

var _friends := {}
var _send_timer := 0.0


func _ready() -> void:
	Voice.crew = self
	Net.roster_changed.connect(_refresh)
	_refresh()


func _physics_process(delta: float) -> void:
	_send_timer -= delta
	if _send_timer <= 0.0 and Net.is_online:
		_send_timer = 1.0 / SENDS_PER_SECOND
		Net.send_move([player.global_position, player.rotation.y, player.camera.rotation.x, player.is_sneaking,
			player.is_light_on(), player.held_item != null, player.is_hidden])


func everyone() -> Array[Node3D]:
	var all: Array[Node3D] = [player]
	for friend in _friends.values():
		if friend.visible:
			all.append(friend)
	return all


## The player or friend with this peer id, or null.
func find(id: int) -> Node3D:
	return player if id == Net.my_id() else _friends.get(id)


func _refresh() -> void:
	for id in _friends.keys():
		if not Net.players.has(id):
			_friends[id].queue_free()
			_friends.erase(id)
	for id in Net.players:
		if id == Net.my_id():
			continue
		if not _friends.has(id):
			var friend := RemotePlayer.new()
			friend.id = id
			friend.sounds = sounds
			_friends[id] = friend
			add_child(friend)
		_friends[id].refresh()


## The peer id of the player or friend, or 0.
func id_of(somebody: Node3D) -> int:
	if somebody == player:
		return Net.my_id()
	var id: Variant = _friends.find_key(somebody)
	return id if id != null else 0
