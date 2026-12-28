class_name SoundBox
extends Node
## Plays the game's sounds by name, for example play("camera_shutter").
## The name is the file name in res://world/sounds/ without ".wav".
## Unknown names are ignored. Add this node to the scene before using it.

const FOLDER := "res://world/sounds/"
const FADE_SECONDS := 0.25
const SILENT_DB := -60.0

var _loops: Dictionary[String, AudioStreamPlayer] = {}
var _streams: Dictionary[String, AudioStream] = {}


## Play a sound everywhere at once, for menus and jingles. Sounds may overlap.
func play(sound: String, volume_db := 0.0, pitch_spread := 0.0) -> void:
	var stream := _find(sound, false)
	if stream == null:
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = &"Sounds"
	player.volume_db = volume_db
	player.pitch_scale = _random_pitch(pitch_spread)
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()


## Play a sound at a place in the house, given as a global position.
func play_at(sound: String, at: Vector3, volume_db := 0.0, pitch_spread := 0.05) -> void:
	var stream := _find(sound, false)
	if stream == null:
		return
	var player := AudioStreamPlayer3D.new()
	player.stream = stream
	player.bus = &"Sounds"
	player.volume_db = volume_db
	player.pitch_scale = _random_pitch(pitch_spread)
	player.unit_size = 4.0
	player.max_distance = 40.0
	player.top_level = true
	player.position = at
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()


## Start music or background sound. Calling it again only changes the volume.
func start_loop(sound: String, volume_db := -12.0) -> void:
	var player: AudioStreamPlayer = _loops.get(sound)
	if player == null:
		var stream := _find(sound, true)
		if stream == null:
			return
		player = AudioStreamPlayer.new()
		player.stream = stream
		player.bus = &"Music" if sound.ends_with("music") else &"Sounds"
		player.volume_db = SILENT_DB
		add_child(player)
		player.play()
		_loops[sound] = player
	_fade(player, volume_db)


## Fade a loop out and stop it.
func stop_loop(sound: String) -> void:
	var player: AudioStreamPlayer = _loops.get(sound)
	if player == null:
		return
	_loops.erase(sound)
	if is_inside_tree():
		_fade(player, SILENT_DB).tween_callback(player.queue_free)
	else:
		player.queue_free()


func _fade(player: AudioStreamPlayer, volume_db: float) -> Tween:
	# Only one fade may control a player at a time.
	if player.has_meta("fade"):
		(player.get_meta("fade") as Tween).kill()
	var tween := player.create_tween()
	tween.tween_property(player, "volume_db", volume_db, FADE_SECONDS)
	player.set_meta("fade", tween)
	return tween


func _random_pitch(spread: float) -> float:
	return maxf(0.05, 1.0 + randf_range(-spread, spread))


func _find(sound: String, looping: bool) -> AudioStream:
	if not is_inside_tree():
		return null
	var key := sound + (":loop" if looping else "")
	if not _streams.has(key):
		_streams[key] = _load_stream(sound, looping)
	return _streams[key]


func _load_stream(sound: String, looping: bool) -> AudioStream:
	var path := FOLDER + sound + ".wav"
	if not ResourceLoader.exists(path):
		return null
	var stream := load(path) as AudioStream
	# Make sure loops loop, and that anything played once really ends.
	var wav := stream as AudioStreamWAV
	if wav != null and looping != (wav.loop_mode != AudioStreamWAV.LOOP_DISABLED):
		wav = wav.duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD if looping else AudioStreamWAV.LOOP_DISABLED
		wav.loop_begin = 0
		wav.loop_end = roundi(wav.get_length() * wav.mix_rate) - 1
		return wav
	return stream
