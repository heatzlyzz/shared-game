extends Node
## Playing together. The host runs the house, and everybody else follows along.
## Without friends online this still works: you are simply a host with no guests.

signal roster_changed
signal joined
signal failed(reason: String)

const VERSION := 19
const PORT := 24565
const MAX_PLAYERS := 4
const JOIN_SECONDS := 8.0
const STREET := "res://world/street/street.tscn"
const JOB := "res://main/job.tscn"
const MENU := "res://main/main.tscn"

## Peer id -> {"name", "look", "skills", "gear"}. The host is always id 1.
var players := {}
## Peer id -> [position, yaw, pitch (or how far they tip over on the zipline), sneaking, light on, holding, hidden, funny move].
var moves := {}
var is_online := false
var job_args := {}
## Shown on the start menu after being sent back there.
var message := ""

var _ready_peers := {}
var _in_job := false
var _joining := 0.0


func _ready() -> void:
	multiplayer.peer_disconnected.connect(_on_peer_left)
	multiplayer.connected_to_server.connect(func():
		_introduce.rpc_id(1, VERSION, Career.player_name, Career.look, Career.skills, Career.gear))
	multiplayer.connection_failed.connect(_fail.bind("Could not reach that game."))
	multiplayer.server_disconnected.connect(func():
		if _joining > 0.0:
			_fail("The game is full, or closed the door.")
		else:
			JobOfTheDay.forgive()
			quit_to_menu("The host left the game."))
	play_alone()


func _process(delta: float) -> void:
	if _joining > 0.0:
		_joining -= delta
		if _joining <= 0.0:
			_fail("Nobody answered. Check the address, and that the host's game is open.")


func play_alone() -> void:
	if is_online or _joining > 0.0:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	is_online = false
	_joining = 0.0
	_in_job = false
	moves.clear()
	_ready_peers.clear()
	players = {1: {"name": Career.player_name, "look": Career.look, "skills": Career.skills.duplicate(), "gear": Career.gear.duplicate()}}


## Returns an empty text when it worked, or what went wrong.
func host() -> String:
	play_alone()
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(PORT, MAX_PLAYERS - 1) != OK:
		return "Could not open a game. Is one already open on this computer?"
	multiplayer.multiplayer_peer = peer
	is_online = true
	return ""


func join(address: String) -> String:
	play_alone()
	var peer := ENetMultiplayerPeer.new()
	if address.strip_edges() == "" or peer.create_client(address.strip_edges(), PORT) != OK:
		return "That address does not look right."
	multiplayer.multiplayer_peer = peer
	is_online = true
	_joining = JOIN_SECONDS
	return ""


func is_host() -> bool:
	return not is_online or multiplayer.is_server()


func my_id() -> int:
	return multiplayer.get_unique_id()


## Who sent the message being handled right now.
func sender() -> int:
	var id := multiplayer.get_remote_sender_id()
	return id if id != 0 else my_id()


## Addresses friends on the same Wi-Fi can use.
func local_addresses() -> PackedStringArray:
	var found := PackedStringArray()
	for address in IP.get_local_addresses():
		if address.begins_with("192.168.") or address.begins_with("10.") or (address.begins_with("172.") and int(address.get_slice(".", 1)) in range(16, 32)):
			found.append(address)
	return found


func go_to_street() -> void:
	_go.rpc(false, {"town": Career.town})


func go_to_job(house: String, mode := "classic") -> void:
	start_job(Modes.job_args(house, mode))


## Takes everybody to a job. See LongNight.job_args() for what can be in there.
func start_job(args: Dictionary) -> void:
	_go.rpc(true, args)


func quit_to_menu(why := "") -> void:
	LongNight.settle()
	JobOfTheDay.stop()
	message = why
	play_alone()
	Settings.curtain.change_scene(MENU)


## Tells everybody what this player has learned by now.
func share_skills() -> void:
	_learn.rpc_id(1, Career.skills)


@rpc("any_peer", "call_local", "reliable")
func _learn(skills: Array) -> void:
	if is_host() and players.has(sender()):
		players[sender()]["skills"] = Skills.clean(skills)
		if is_online:
			_share_roster.rpc(players)


## Tells everybody who this player is now, and what they bought.
func share_kit() -> void:
	_equip.rpc_id(1, Career.look, Career.gear)


@rpc("any_peer", "call_local", "reliable")
func _equip(look: Dictionary, gear: Array) -> void:
	if is_host() and players.has(sender()):
		players[sender()]["look"] = Wardrobe.clean(look)
		players[sender()]["gear"] = Gear.clean(gear)
		if is_online:
			_share_roster.rpc(players)
		roster_changed.emit()


## Every player calls this once their copy of the scene has loaded.
func say_ready() -> void:
	_mark_ready.rpc_id(1)


func is_everyone_ready() -> bool:
	return players.keys().all(func(id): return _ready_peers.has(id))


func send_move(move: Array) -> void:
	if is_online and _joining <= 0.0:
		_receive_move.rpc(move)


@rpc("any_peer", "call_remote", "unreliable_ordered")
func _receive_move(move: Array) -> void:
	if move.size() == 8 and move[0] is Vector3 and move[0].is_finite() and move[1] is float and move[2] is float:
		moves[sender()] = move


@rpc("any_peer", "call_local", "reliable")
func _mark_ready() -> void:
	_ready_peers[sender()] = true


@rpc("any_peer", "call_remote", "reliable")
func _introduce(version: int, player_name: String, look: Dictionary, skills: Array, gear: Array) -> void:
	if not is_host():
		return
	var id := sender()
	if version != VERSION:
		_turn_away(id, "You two have different versions of the game.")
	elif _in_job:
		_turn_away(id, "They are busy un-burgling. Try again when they are back on the street.")
	else:
		players[id] = {"name": player_name.strip_edges().left(16), "look": Wardrobe.clean(look), "skills": Skills.clean(skills), "gear": Gear.clean(gear)}
		_welcome.rpc_id(id, {"town": Career.town})
		_share_roster.rpc(players)
		roster_changed.emit()


func _turn_away(id: int, why: String) -> void:
	_refuse.rpc_id(id, why)
	get_tree().create_timer(1.0).timeout.connect(func():
		if is_online and id in multiplayer.get_peers():
			multiplayer.multiplayer_peer.disconnect_peer(id))


@rpc("authority", "call_remote", "reliable")
func _refuse(why: String) -> void:
	_fail(why)


## `args` says which town everybody is in.
@rpc("authority", "call_remote", "reliable")
func _welcome(args: Dictionary) -> void:
	job_args = args
	_joining = 0.0
	joined.emit()
	Settings.curtain.change_scene(STREET)


@rpc("authority", "call_remote", "reliable")
func _share_roster(roster: Dictionary) -> void:
	players = roster
	roster_changed.emit()


@rpc("authority", "call_local", "reliable")
func _go(to_job: bool, args: Dictionary) -> void:
	_in_job = to_job
	job_args = args
	if not to_job and not is_host():
		JobOfTheDay.forgive() # the host gave up, not we
	JobOfTheDay.stop()
	LongNight.arrive(args)
	moves.clear()
	_ready_peers.clear()
	Settings.curtain.change_scene(JOB if to_job else STREET)


func _on_peer_left(id: int) -> void:
	moves.erase(id)
	_ready_peers.erase(id)
	if is_host() and players.erase(id):
		_share_roster.rpc(players)
		roster_changed.emit()


func _fail(why: String) -> void:
	play_alone()
	failed.emit(why)
