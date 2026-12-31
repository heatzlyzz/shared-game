class_name Crew
extends Node3D
## Everybody in this scene: the player at this computer, and friends who are online.

const SENDS_PER_SECOND := 20.0

var player: Player
var sounds: SoundBox

var _friends := {}
var _send_timer := 0.0
## Somebody -> the funny move they do and for how long.
var _acts := {}


func _ready() -> void:
	Voice.crew = self
	Net.roster_changed.connect(_refresh)
	_refresh()


func _physics_process(delta: float) -> void:
	for somebody in everyone():
		_play_along(somebody, delta)
	_send_timer -= delta
	if _send_timer <= 0.0 and Net.is_online:
		_send_timer = 1.0 / SENDS_PER_SECOND
		Net.send_move([player.global_position, player.rotation.y, player.tilt if player.emote == "zip" else player.camera.rotation.x, player.is_sneaking,
			player.is_light_on(), player.held_item != null or player.hauling != null, player.is_hidden, player.emote])


## The sounds of funny moves. Everybody hears them, whoever does them.
func _play_along(somebody: Node3D, delta: float) -> void:
	var act: Array = _acts.get(somebody, ["", 0.0])
	var is_new: bool = act[0] != somebody.emote
	var before := 0.0 if is_new else float(act[1])
	var now := before + delta
	_acts[somebody] = [somebody.emote, now]
	if somebody.emote == "" or sounds == null:
		return
	var about: Dictionary = Emotes.about(somebody.emote)
	var at := somebody.global_position + Vector3.UP * 0.8
	if is_new and about["sound"] != "":
		sounds.play_at(about["sound"], at, -8.0)
	if about.has("late") and before < about["late"] and now >= about["late"]:
		sounds.play_at(about["bump"], at, -9.0)
	var is_rolling: bool = not somebody.emote.begins_with("tumble") or now < Emotes.ROLL_SECONDS
	if is_rolling and about.has("every") and floori(before / about["every"]) != floori(now / about["every"]):
		sounds.play_at(about["tap"], at, -16.0, 0.12)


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
			_acts.erase(_friends[id])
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
