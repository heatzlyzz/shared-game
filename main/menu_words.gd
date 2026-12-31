class_name MenuWords
extends Node
## A secret: some words do something when they are typed in the menu, on no field at all.

const WORDS := ["HEAT", "GOOSE"]
const GLOW_SECONDS := 6.0

signal hopped

var stage: Node3D
var sounds: SoundBox
## The lamps on the burglar.
var lamps: Array[Light3D] = []

var _typed := ""
var _warm: Array[Color] = []
var _tween: Tween


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo() or event.unicode < 32:
		return
	_typed = (_typed + char(event.unicode).to_upper()).right(8)
	for word: String in WORDS:
		if _typed.ends_with(word):
			_typed = ""
			say(word)
			return


func say(word: String) -> void:
	Secrets.find("word")
	hopped.emit()
	if word == "GOOSE":
		for i in 4:
			create_tween().tween_callback(sounds.play.bind("honk", -12.0 - i * 2.0, 0.12)).set_delay(0.28 * i + 0.1 * (i % 2))
		return
	sounds.play("whoosh", -14.0)
	if _warm.is_empty():
		for lamp in lamps:
			_warm.append(lamp.light_color)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_glow, 0.0, 1.0, 0.4)
	_tween.tween_interval(GLOW_SECONDS)
	_tween.tween_method(_glow, 1.0, 0.0, 1.5)
	var flames := HeatFlames.new(1.0, 3.0)
	flames.position = Vector3(-0.55, 0.0, -0.45)
	stage.add_child(flames)
	flames.burn(GLOW_SECONDS)
	get_tree().create_timer(GLOW_SECONDS + 3.0).timeout.connect(flames.queue_free)
	HeatFlames.rise(stage, Vector3(0.75, 1.0, 0.1), 0.24)


func _glow(violet: float) -> void:
	for i in lamps.size():
		lamps[i].light_color = _warm[i].lerp(HeatFlames.VIOLET, violet * 0.85)
