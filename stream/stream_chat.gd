class_name StreamChat
extends Node
## Reads the public chat of a Twitch channel. It needs no account and no password, and it cannot write anything.
## Nothing is connected until the player types a channel name and turns it on.

signal said(who: String, text: String)
signal changed

enum State {OFF, JOINING, LIVE}

const SERVER := "wss://irc-ws.chat.twitch.tv:443"
## The name Twitch gives to everybody who only reads.
const GUEST := "justinfan%d"
const MAX_LINE := 600
const MAX_LINES_PER_FRAME := 200
const PATIENCE := 12.0

static var _only: StreamChat

var state := State.OFF
var channel := ""

var _socket: WebSocketPeer
var _said_hello := false
var _wait := 0.0
var _tries := 0


static func the() -> StreamChat:
	if _only == null:
		_only = StreamChat.new()
		Settings.add_child(_only)
	return _only


static func is_live() -> bool:
	return _only != null and _only.state == State.LIVE


## The channel in what somebody typed: a name, or the address of the page.
static func clean(typed: String) -> String:
	var word := typed.strip_edges().to_lower().trim_suffix("/").get_file().trim_prefix("@").trim_prefix("#")
	var allowed := RegEx.create_from_string("^[a-z0-9_]{2,25}$")
	return word if allowed.search(word) else ""


func open(typed: String) -> bool:
	close()
	channel = clean(typed)
	if channel == "":
		return false
	_tries = 0
	_connect()
	return true


func close() -> void:
	if _socket:
		_socket.close()
	_socket = null
	_set_state(State.OFF)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _connect() -> void:
	_socket = WebSocketPeer.new()
	_said_hello = false
	_wait = PATIENCE
	if _socket.connect_to_url(SERVER) != OK:
		_try_later()
		return
	_set_state(State.JOINING)


func _process(delta: float) -> void:
	if state == State.OFF:
		return
	_wait -= delta
	if _socket == null:
		if _wait <= 0.0:
			_connect()
		return
	_socket.poll()
	match _socket.get_ready_state():
		WebSocketPeer.STATE_OPEN:
			if not _said_hello:
				_said_hello = true
				_socket.send_text("NICK " + GUEST % randi_range(10000, 99999))
				_socket.send_text("JOIN #" + channel)
			while _socket and _socket.get_available_packet_count() > 0:
				hear(_socket.get_packet().get_string_from_utf8())
			if state == State.JOINING and _wait <= 0.0:
				_try_later()
		WebSocketPeer.STATE_CLOSED:
			_try_later()
		_:
			if _wait <= 0.0:
				_try_later()


func _try_later() -> void:
	_tries += 1
	if _socket:
		_socket.close()
	_socket = null
	_wait = minf(60.0, 3.0 * _tries)
	_set_state(State.JOINING)


## What the server sent: one or more lines.
func hear(packet: String) -> void:
	for line in packet.split("\n", false).slice(0, MAX_LINES_PER_FRAME):
		line = line.strip_edges().left(MAX_LINE)
		if line.begins_with("PING"):
			if _socket:
				_socket.send_text("PONG" + line.substr(4))
			continue
		# :name!name@name.tmi.twitch.tv PRIVMSG #channel :words
		match line.get_slice(" ", 1):
			"366":
				_tries = 0
				_set_state(State.LIVE)
			"PRIVMSG":
				var end := line.find("!")
				var text := line.find(" :")
				if line.begins_with(":") and end > 1 and text > end:
					said.emit(line.substr(1, end - 1).left(25), line.substr(text + 2))


func _set_state(value: State) -> void:
	if state != value:
		state = value
		changed.emit()
