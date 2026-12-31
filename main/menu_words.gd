class_name MenuWords
extends Node
## A secret: a word does something when it is typed in the menu, on no field at all.

const WORD := "GOOSE"

signal hopped

var sounds: SoundBox

var _typed := ""


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo() or event.unicode < 32:
		return
	_typed = (_typed + char(event.unicode).to_upper()).right(WORD.length())
	if _typed == WORD:
		_typed = ""
		say()


func say() -> void:
	Secrets.find("word")
	hopped.emit()
	for i in 4:
		create_tween().tween_callback(sounds.play.bind("honk", -12.0 - i * 2.0, 0.12)).set_delay(0.28 * i + 0.1 * (i % 2))
