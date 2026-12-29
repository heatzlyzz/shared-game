extends Node3D
## Three letters Z that rise from whoever sleeps here, one after the other.

const ROUND := 3.6

var size := 1.0
var is_on := true

var _letters: Array[Label3D] = []
var _time := randf() * ROUND


func _ready() -> void:
	for i in 3:
		var letter := Label3D.new()
		letter.text = "z" if i == 0 else "Z"
		letter.font = UiLook.heading()
		letter.font_size = 72
		letter.outline_size = 18
		letter.outline_modulate = Color("2a2350")
		letter.modulate = Color(0.85, 0.92, 1.0)
		letter.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		letter.visibility_range_end = 22.0
		add_child(letter)
		_letters.append(letter)


func _process(delta: float) -> void:
	_time += delta
	for i in 3:
		var part := fmod(_time / ROUND + i / 3.0, 1.0)
		var letter := _letters[i]
		letter.visible = is_on
		letter.position = Vector3(0.16 * sin(part * 7.0 + i) + 0.18 * part, 0.95 * part, 0.0) * size
		letter.pixel_size = (0.0016 + 0.0028 * part) * size
		letter.modulate.a = smoothstep(0.0, 0.15, part) * (1.0 - smoothstep(0.7, 1.0, part))
		letter.outline_modulate.a = letter.modulate.a
