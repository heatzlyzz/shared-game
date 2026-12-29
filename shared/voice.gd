extends Node
## Talking to each other. Voices come from where somebody stands, and grandpa has ears too.
## Everything goes through the host, over the same connection as the game. Nothing is ever written to disk.
## The microphone is only open while is_live, and never before the player chose "push" or "open" in the settings.

## The host noticed somebody talking out loud.
signal was_loud(noise: float, at: Vector3)

const MODES := ["off", "push", "open"]
## Packets a second one player may send, and how many at once after a hiccup.
const MOST_PACKETS := 30.0
const MOST_AT_ONCE := 12.0
## Farther away than this nobody hears it, so it is not even sent.
const REACH := 26.0
## Held back a moment, so packets that come late still fit in.
const HOLD_SECONDS := 0.07
## An open microphone sends nothing below this, and a little longer after somebody stops.
const GATE := 0.012
const GATE_SECONDS := 0.4
const WALL_DB := -7.0
const WALL_TONE := 1400.0
const FREE_TONE := 9000.0
## Whispering stays below the first one. Shouting reaches the second.
const WHISPER := 0.035
const SHOUT := 0.3
const SHOUT_NOISE := 9.0
## The noise of a voice is counted this often.
const NOISE_SECONDS := 0.5

## Our own microphone is open right now.
var is_live := false
## Our own voice is being heard right now, and how loud it is.
var is_sending := false
var level := 0.0
## The microphone could not be opened.
var is_broken := false
## Peer id -> true for those we do not want to hear.
var muted := {}
## Set by the scene we are in.
var crew: Crew
## Tests put a function here that returns 16 kHz samples. The microphone then stays closed.
var source := Callable()

var _waiting := PackedFloat32Array()
var _code := VoiceCode.new()
var _rumble := 0.0
var _gate := 0.0
var _in_front := true
var _crew_size := 1
## Peer id -> [packets left, time of the last one].
var _allowance := {}
## Peer id -> Mouth.
var _mouths := {}
## Peer id -> [seconds counted, loudest].
var _loud := {}


## Somebody who can be heard.
class Mouth:
	var player := AudioStreamPlayer3D.new()
	var stream := AudioStreamGenerator.new()
	var icon: Sprite3D
	var last := 0
	var level := 0.0
	var wall := 0.0
	var look_again := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(VoiceBadge.new())
	Net.roster_changed.connect(_forget_the_gone)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_in_front = false
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_in_front = true
	elif what == NOTIFICATION_PREDELETE and is_live and not source.is_valid():
		AudioServer.set_input_device_active(false)


func _process(delta: float) -> void:
	var wants := _wants_to_talk()
	if not wants and Career.voice_mode == "push":
		is_broken = false # the next press tries again
	_set_live(wants)
	if is_live:
		_listen(delta)
	if Net.players.size() != _crew_size: # going home alone does not tell us
		_crew_size = Net.players.size()
		_forget_the_gone()
	for id: int in _mouths:
		_place(id, _mouths[id], delta)


## Is this one talking right now? Works for ourselves too.
func is_talking(id: int) -> bool:
	if id == Net.my_id():
		return is_sending
	return _mouths.has(id) and Time.get_ticks_msec() - _mouths[id].last < 220


func set_mode(mode: String) -> void:
	Career.voice_mode = mode if mode in MODES else "off"
	is_broken = false
	Career.save()


func mute(id: int, is_quiet: bool) -> void:
	if is_quiet:
		muted[id] = true
		if _mouths.has(id):
			_mouths[id].player.stop()
			_mouths[id].last = 0
	else:
		muted.erase(id)


# --- our own microphone ---

func _wants_to_talk() -> bool:
	if Career.voice_mode == "off" or not _in_front or not _has_listener():
		return false
	if Career.voice_mode == "open":
		return true
	return Input.is_action_pressed("talk") and not get_viewport().gui_get_focus_owner() is LineEdit


## Friends, or else grandpa.
func _has_listener() -> bool:
	if not is_instance_valid(crew) or not crew.is_inside_tree():
		return false
	return Net.players.size() > 1 or (Career.voice_wakes and Net.is_host() and not was_loud.get_connections().is_empty())


func _set_live(is_on: bool) -> void:
	if is_on == is_live or (is_on and is_broken):
		return
	if not source.is_valid():
		var is_open := AudioServer.set_input_device_active(is_on) == OK
		is_broken = is_on and not is_open
		if is_on and not is_open:
			return
		if is_on: # nothing from before
			AudioServer.get_input_frames(AudioServer.get_input_frames_available())
	is_live = is_on
	is_sending = false
	level = 0.0
	_gate = 0.0
	_code = VoiceCode.new()
	_waiting.clear()


func _listen(delta: float) -> void:
	_waiting.append_array(source.call(delta) if source.is_valid() else _from_microphone())
	# After a long hiccup only the newest second counts.
	if _waiting.size() > VoiceCode.RATE:
		_waiting = _waiting.slice(_waiting.size() - VoiceCode.RATE)
	while _waiting.size() >= VoiceCode.SAMPLES:
		var samples := _waiting.slice(0, VoiceCode.SAMPLES)
		_waiting = _waiting.slice(VoiceCode.SAMPLES)
		level = VoiceCode.loudness(samples)
		_gate = GATE_SECONDS if level > GATE else _gate - VoiceCode.SAMPLES / float(VoiceCode.RATE)
		is_sending = Career.voice_mode == "push" or _gate > 0.0
		if is_sending:
			var packet := _code.pack(samples)
			if Net.is_host():
				_pass_on(Net.my_id(), packet)
			else:
				_to_host.rpc_id(1, packet)


## Everything new, mixed down to one channel at 16 kHz.
func _from_microphone() -> PackedFloat32Array:
	var mix_rate := AudioServer.get_input_mix_rate()
	var ratio := mix_rate / VoiceCode.RATE
	var samples := PackedFloat32Array()
	var count := int(AudioServer.get_input_frames_available() / ratio)
	if count <= 0 or ratio < 1.0:
		return samples
	var frames := AudioServer.get_input_frames(int(count * ratio))
	count = int(frames.size() / ratio)
	samples.resize(count)
	for i in count:
		var from := int(i * ratio)
		var until := maxi(from + 1, int((i + 1) * ratio))
		var sum := 0.0
		for j in range(from, until):
			sum += frames[j].x + frames[j].y
		var sample := sum * 0.5 / (until - from) * Career.mic_gain
		_rumble += 0.03 * (sample - _rumble)
		samples[i] = clampf(sample - _rumble, -1.0, 1.0)
	return samples


# --- on the way ---

@rpc("any_peer", "call_remote", "unreliable_ordered", 3)
func _to_host(packet: PackedByteArray) -> void:
	if Net.is_host() and _is_welcome(Net.sender(), packet):
		_pass_on(Net.sender(), packet)


@rpc("authority", "call_remote", "unreliable_ordered", 3)
func _from_host(id: int, packet: PackedByteArray) -> void:
	if _is_welcome(id, packet):
		_hear(id, VoiceCode.unpack(packet))


## Wrong size, unknown sender or far too many: that goes straight in the bin.
func _is_welcome(id: int, packet: PackedByteArray) -> bool:
	if not VoiceCode.is_packet(packet) or not Net.players.has(id) or id == Net.my_id():
		return false
	var now := Time.get_ticks_msec() / 1000.0
	var left: Array = _allowance.get(id, [MOST_AT_ONCE, now])
	left[0] = minf(MOST_AT_ONCE, left[0] + (now - left[1]) * MOST_PACKETS)
	left[1] = now
	_allowance[id] = left
	if left[0] < 1.0:
		return false
	left[0] -= 1.0
	return true


## The host hands a voice to everybody who is close enough, and to grandpa.
func _pass_on(id: int, packet: PackedByteArray) -> void:
	var talker := _find(id)
	if talker == null:
		return
	for friend: int in Net.players:
		if friend != id and friend != Net.my_id() and _is_near(talker, _find(friend)):
			_from_host.rpc_id(friend, id, packet)
	var samples := VoiceCode.unpack(packet)
	if id != Net.my_id() and _is_near(talker, _find(Net.my_id())):
		_hear(id, samples)
	_count_noise(id, VoiceCode.loudness(samples), talker.global_position)


## Only the host gets here, once for every packet.
func _count_noise(id: int, how_loud: float, at: Vector3) -> void:
	var so_far: Array = _loud.get_or_add(id, [0.0, 0.0])
	so_far[0] += VoiceCode.SAMPLES / float(VoiceCode.RATE)
	so_far[1] = maxf(so_far[1], how_loud)
	if so_far[0] < NOISE_SECONDS:
		return
	_loud.erase(id)
	var noise := SHOUT_NOISE * clampf(inverse_lerp(WHISPER, SHOUT, so_far[1]), 0.0, 1.0)
	if Career.voice_wakes and noise > 0.0:
		was_loud.emit(noise, at)


# --- hearing the others ---

func _hear(id: int, samples: PackedFloat32Array) -> void:
	if muted.has(id) or _find(id) == null:
		return
	if not _mouths.has(id):
		_mouths[id] = _new_mouth()
	var mouth: Mouth = _mouths[id]
	mouth.level = VoiceCode.loudness(samples)
	var is_first := Time.get_ticks_msec() - mouth.last > 300 or not mouth.player.playing
	mouth.last = Time.get_ticks_msec()
	if is_first:
		_place(id, mouth, 1.0)
		mouth.player.play()
	var out := mouth.player.get_stream_playback() as AudioStreamGeneratorPlayback
	if is_first:
		_push(out, PackedVector2Array(), int(HOLD_SECONDS * VoiceCode.RATE))
	var frames := PackedVector2Array()
	frames.resize(samples.size())
	for i in samples.size():
		frames[i] = Vector2.ONE * samples[i] * (minf(1.0, i / 80.0) if is_first else 1.0)
	_push(out, frames, 0)


## Too much at once is thrown away: a late voice is worse than a hole in it.
func _push(out: AudioStreamGeneratorPlayback, frames: PackedVector2Array, silence: int) -> void:
	if silence > 0:
		frames.resize(silence)
	if out.can_push_buffer(frames.size()):
		out.push_buffer(frames)


func _new_mouth() -> Mouth:
	var mouth := Mouth.new()
	mouth.stream.mix_rate_mode = AudioStreamGenerator.MIX_RATE_CUSTOM
	mouth.stream.mix_rate = VoiceCode.RATE
	mouth.stream.buffer_length = 0.35
	mouth.player.stream = mouth.stream
	mouth.player.bus = &"Voice"
	mouth.player.unit_size = 3.5
	mouth.player.max_distance = REACH
	mouth.player.max_db = 4.0
	mouth.player.top_level = true
	add_child(mouth.player)
	mouth.icon = VoiceBadge.over_head()
	mouth.player.add_child(mouth.icon)
	return mouth


## The voice follows its burglar, and gets dull and soft behind a wall.
func _place(id: int, mouth: Mouth, delta: float) -> void:
	var talker := _find(id) as RemotePlayer
	var is_on := is_talking(id) and talker != null
	mouth.icon.visible = is_on and not talker.is_hidden
	if talker == null:
		mouth.player.stop()
		return
	talker.talk(mouth.level if is_on else 0.0)
	if not is_on:
		return
	mouth.player.global_position = talker.eye_position()
	mouth.icon.position = Vector3.UP * 0.86
	mouth.look_again -= delta
	if mouth.look_again <= 0.0:
		mouth.look_again = 0.2
		mouth.wall = 1.0 if _is_behind_wall(talker) else 0.0
	var weight := minf(1.0, delta * 8.0)
	mouth.player.volume_db = lerpf(mouth.player.volume_db, WALL_DB * mouth.wall, weight)
	mouth.player.attenuation_filter_cutoff_hz = lerpf(mouth.player.attenuation_filter_cutoff_hz, WALL_TONE if mouth.wall > 0.0 else FREE_TONE, weight)


func _is_behind_wall(talker: RemotePlayer) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(crew.player.eye_position(), talker.eye_position())
	ray.exclude = [crew.player.get_rid()]
	var hit := crew.get_world_3d().direct_space_state.intersect_ray(ray)
	return not hit.is_empty() and not hit["collider"] is Grabbable


func _find(id: int) -> Node3D:
	return crew.find(id) if is_instance_valid(crew) and crew.is_inside_tree() else null


func _is_near(one: Node3D, other: Node3D) -> bool:
	return one != null and other != null and one.global_position.distance_to(other.global_position) < REACH


func _forget_the_gone() -> void:
	_loud.clear()
	for id: int in _mouths.keys():
		if _is_gone(id):
			_mouths[id].player.queue_free()
			_mouths.erase(id)
	for list: Dictionary in [_allowance, muted]:
		for id: int in list.keys():
			if _is_gone(id):
				list.erase(id)


## Back home alone we are number 1 ourselves, just like the host was.
func _is_gone(id: int) -> bool:
	return not Net.players.has(id) or id == Net.my_id()
