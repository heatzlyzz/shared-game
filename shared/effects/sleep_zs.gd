class_name SleepZs
extends Node3D
## Letters Z that drift up from somebody asleep. Set `is_asleep` to start or stop them.

const COUNT := 3
const LIFE := 3.6

var is_asleep := true

var _letters: Array[Label3D] = []
var _time := 0.0
var _strength := 0.0


func _init(size := 1.0) -> void:
	scale = Vector3.ONE * size
	var font := SystemFont.new()
	font.font_names = ["Arial Rounded MT Bold", "Arial Black", "Sans-Serif"]
	font.font_weight = 900
	for i in COUNT:
		var letter := Label3D.new()
		letter.text = "Z"
		letter.font = font
		letter.font_size = 72
		letter.outline_size = 22
		letter.pixel_size = 0.0024
		letter.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		letter.outline_modulate = Color(0.16, 0.14, 0.34)
		add_child(letter)
		_letters.append(letter)


func _process(delta: float) -> void:
	_time += delta
	_strength = move_toward(_strength, 1.0 if is_asleep else 0.0, delta * 1.5)
	visible = _strength > 0.0
	if not visible:
		return
	for i in COUNT:
		var age := fposmod(_time / LIFE + float(i) / COUNT, 1.0)
		var letter := _letters[i]
		letter.position = Vector3(sin(age * 5.0 + i) * 0.07 + age * 0.12, age * 0.6, 0.0)
		letter.scale = Vector3.ONE * lerpf(0.45, 1.25, age)
		var alpha := smoothstep(0.0, 0.15, age) * smoothstep(1.0, 0.6, age) * _strength
		letter.modulate = Color(0.8, 0.85, 1.0, alpha)
		letter.outline_modulate.a = alpha
