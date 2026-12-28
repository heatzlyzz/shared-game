class_name MoodBadge
extends Control
## A round window with somebody's face. A ring around it fills up, and a small ribbon tells the mood.

const RADIUS := 44.0
const RING := 9.0

var face: Texture2D:
	set(value):
		if value != face:
			face = value
			_pop = 1.0
var tint := Color.WHITE
var color := UiLook.MINT
## How full the ring is, 0 to 1, and where its warning notch sits. No notch below 0.
var amount := 0.0
var notch := -1.0
## Bones under the badge, -1 for none.
var bones := -1

var _mood := UiLook.label(15)
var _ribbon := PanelContainer.new()
var _box := UiLook.panel(UiLook.INK, 12, 2)
var _pop := 0.0
var _shown := 0.0
var _time := 0.0


func _init() -> void:
	custom_minimum_size = Vector2(RADIUS, RADIUS) * 2.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.content_margin_left = 10
	_box.content_margin_right = 10
	_box.content_margin_top = 1
	_box.content_margin_bottom = 2
	_ribbon.add_theme_stylebox_override("panel", _box)
	_ribbon.add_child(_mood)
	add_child(_ribbon)


func set_mood(text: String, new_color: Color) -> void:
	_mood.text = text
	color = new_color
	_box.border_color = new_color


func _process(delta: float) -> void:
	_time += delta
	_pop = move_toward(_pop, 0.0, delta * 3.0)
	_shown = lerpf(_shown, amount, minf(1.0, delta * 9.0))
	_ribbon.size = Vector2.ZERO
	_ribbon.position = Vector2(RADIUS - _ribbon.size.x / 2.0, RADIUS * 2.0 - 6.0)
	queue_redraw()


func _draw() -> void:
	var is_alarmed := color == UiLook.CORAL
	var beat := 0.05 * absf(sin(_time * 7.0)) if is_alarmed else 0.0
	var grow := 1.0 + 0.22 * sin(_pop * PI) + beat
	var tilt := 0.12 * sin(_time * 22.0) * _pop
	draw_set_transform(Vector2(RADIUS, RADIUS), tilt, Vector2.ONE * grow)
	draw_circle(Vector2(0, 4), RADIUS, Color(0.03, 0.04, 0.12, 0.45), true, -1.0, true)
	draw_circle(Vector2.ZERO, RADIUS, UiLook.CREAM, true, -1.0, true)
	draw_circle(Vector2.ZERO, RADIUS - 3.0, UiLook.INK, true, -1.0, true)
	var inside := RADIUS - RING - 3.0
	draw_circle(Vector2.ZERO, inside, UiLook.NIGHT.lerp(color, 0.35), true, -1.0, true)
	if _shown > 0.01:
		draw_arc(Vector2.ZERO, RADIUS - 3.0 - RING / 2.0, -PI / 2.0, -PI / 2.0 + TAU * minf(_shown, 1.0), 64, color, RING - 1.0, true)
	if notch >= 0.0:
		var way := Vector2.from_angle(-PI / 2.0 + TAU * notch)
		draw_line(way * (RADIUS - RING - 4.0), way * (RADIUS + 2.0), UiLook.CREAM, 4.0, true)
	if face:
		var size_of_face := inside * 1.95
		draw_texture_rect(face, Rect2(-size_of_face / 2.0, -size_of_face / 2.0 + 1.0, size_of_face, size_of_face), false, tint)
	draw_set_transform(Vector2.ZERO)
	for i in bones:
		_draw_bone(Vector2(RADIUS + (i - (bones - 1) / 2.0) * 25.0, RADIUS * 2.0 + 30.0))


func _draw_bone(at: Vector2) -> void:
	for layer in [[UiLook.INK, 2.0], [UiLook.CREAM, 0.0]]:
		draw_line(at - Vector2(6, 0), at + Vector2(6, 0), layer[0], 5.0 + layer[1] * 2.0, true)
		for x: float in [-7.0, 7.0]:
			for y: float in [-2.8, 2.8]:
				draw_circle(at + Vector2(x, y), 3.4 + layer[1], layer[0], true, -1.0, true)
