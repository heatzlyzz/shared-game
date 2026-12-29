class_name OwnerSays
extends Control
## The owner looks at the morning after and has something to say about everything that is wrong, one line after the other.

const FACES := ExtrasHud.PORTRAITS
const REST := 2.6
const FACE := 33.0

var lines: Array = []
var who := "grandpa"
var sounds: SoundBox

var _bubble := SpeechBubble.new()
var _next := -1
var _left := 0.0
var _nod := 0.0


func _init(what: Array, owner_kind: String, wide: float) -> void:
	lines = what
	who = owner_kind
	size = Vector2(wide, 60)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bubble.points_down = false
	_bubble.position = Vector2(FACE * 2.0 + 26.0, 4)
	_bubble.size = Vector2(wide - _bubble.position.x, 52)
	add_child(_bubble)
	hide()


func begin() -> void:
	show()
	_say_next()


func _process(delta: float) -> void:
	if not visible:
		return
	_nod += delta
	queue_redraw()
	_left -= delta
	if _left <= 0.0 and lines.size() > 1:
		_say_next()


func _say_next() -> void:
	_next += 1
	_left = _bubble.say(lines[_next % lines.size()]) + REST
	_nod = 0.0
	# Everything is grumbled once. After that, it is only there to read.
	if _next < lines.size():
		sounds.play("%s_%s" % [who, "huh" if _next % 2 == 0 else "angry"], -5.0, 0.06)


func _draw() -> void:
	var at := Vector2(FACE + 2.0, 30.0 + 3.0 * absf(sin(_nod * 13.0)) * exp(-_nod * 2.0))
	for layer: Array in [[FACE, UiLook.INK], [FACE - 3.0, UiLook.CORAL]]:
		draw_circle(at, layer[0], layer[1], true, -1.0, true)
	draw_texture_rect(FACES[who + ("_awake" if _next % 2 == 0 else "_angry")], Rect2(at - Vector2.ONE * (FACE - 4.0), Vector2.ONE * (FACE - 4.0) * 2.0), false)
