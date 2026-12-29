class_name ChoiceCard
extends Button
## One thing to put on: a large picture of your burglar with it, its name, and what it costs. What you wear is circled with a marker.

const WIDE := Vector2(134, 138)
const BACKS := [Color("a9c9d6"), Color("e8b48d"), Color("b9cc9a"), Color("d9a8b4"), Color("c2b3da"), Color("e6cb84")]

var picture: LookPicture
## "worn", "tried", "free", "price", "poor" or "locked".
var state := "free"
var tag := ""
var title := ""

var _back: Color
var _circle := 0.0


func _init(words: String, view: LookPicture, number: int, tall := WIDE.y) -> void:
	title = words
	picture = view
	_back = BACKS[number % BACKS.size()]
	custom_minimum_size = Vector2(WIDE.x, tall)
	theme_type_variation = "Ghost"
	for look in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		add_theme_stylebox_override(look, StyleBoxEmpty.new())
	mouse_entered.connect(_wake.bind(true))
	mouse_exited.connect(_wake.bind(false))
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func set_state(now: String, words := "") -> void:
	if now == state and words == tag:
		return
	if now in ["worn", "tried"] and state not in ["worn", "tried"]:
		_circle = 0.0
	state = now
	tag = words
	queue_redraw()


func _wake(is_on: bool) -> void:
	picture.is_live = is_on
	queue_redraw()


func _process(delta: float) -> void:
	if _circle < 1.0 and state in ["worn", "tried"]:
		_circle = minf(1.0, _circle + delta * 3.2)
		queue_redraw()


func _draw() -> void:
	var is_near := is_hovered() or has_focus()
	# A taller card has a taller picture.
	var half := (size.y - 34.0) / 2.0
	var middle := Vector2(size.x / 2.0, half + 6.0)
	var spot := PackedVector2Array()
	for i in 40:
		var angle := TAU * i / 40.0
		spot.append(middle + Vector2.from_angle(angle) * Vector2(60, half) * (1.0 + 0.025 * sin(angle * 3.0 + _back.h * 40.0) + 0.02 * sin(angle * 5.0)))
	draw_colored_polygon(spot, _back.lightened(0.3) if is_near else (_back if state != "locked" else _back.lerp(Color("b9ac98"), 0.75)))
	var shown := Vector2(half * 2.0 + 4.0, half * 2.0 + 4.0) * Vector2(LookPicture.PIXELS.aspect(), 1.0) * (1.05 if is_near else 1.0)
	var dim := Color.WHITE if state != "locked" else Color(0.35, 0.33, 0.38, 0.85)
	draw_texture_rect(picture.get_texture(), Rect2(middle - shown / 2.0, shown), false, dim)
	if state in ["worn", "tried"]:
		_draw_circle_by_hand(middle, half, UiLook.LEAF if state == "worn" else UiLook.RUST)
	if has_focus() and not is_hovered():
		draw_polyline(spot + PackedVector2Array([spot[0]]), UiLook.INK, 2.5, true)
	var font := UiLook.heading()
	var words := title
	var font_size := 15
	while font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > size.x - 4.0 and font_size > 13:
		font_size -= 1
	var wide := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var line := size.y - 9.0
	if wide > size.x:
		# Too long even so: squeezed a little.
		draw_set_transform(Vector2(0, line), 0.0, Vector2(size.x / wide, 1.0))
		draw_string(font, Vector2.ZERO, words, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, UiLook.INK)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_string(font, Vector2((size.x - wide) / 2.0, line), words, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, UiLook.INK)
	if tag != "":
		_draw_tag()


## A quick loop with a marker, a bit past where it began.
func _draw_circle_by_hand(middle: Vector2, half: float, color: Color) -> void:
	var line := PackedVector2Array()
	var steps := roundi(46 * smoothstep(0.0, 1.0, _circle))
	for i in steps + 1:
		var part := i / 46.0
		var angle := -2.2 + part * TAU * 1.07
		line.append(middle + Vector2.from_angle(angle) * Vector2(63.0 - 3.0 * part, half + 3.0 - 2.5 * part))
	if line.size() > 1:
		draw_polyline(line, color, 4.0, true)
	if state == "worn" and _circle >= 1.0:
		draw_circle(Vector2(size.x - 17, 17), 11.5, UiLook.LEAF, true, -1.0, true)
		draw_polyline(PackedVector2Array([Vector2(size.x - 22.5, 17), Vector2(size.x - 18.5, 21.5), Vector2(size.x - 11, 12)]), Color.WHITE, 3.2, true)


## A price on a string, or a padlock.
func _draw_tag() -> void:
	var font := UiLook.heading()
	var wide := font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 24.0
	var at := Vector2(size.x - wide - 1.0, size.y - 50.0)
	var paint: Color = {"price": UiLook.SUN, "poor": Color("eed3c2"), "locked": Color("cfc4b2"), "tried": UiLook.SUN}.get(state, UiLook.SUN)
	var shape := PackedVector2Array([at + Vector2(9, 0), at + Vector2(wide, 1), at + Vector2(wide - 1, 22), at + Vector2(9, 22), at + Vector2(0, 11)])
	draw_colored_polygon(Transform2D(0, Vector2(1.5, 3)) * shape, Color(0.1, 0.05, 0.1, 0.25))
	draw_colored_polygon(shape, paint)
	draw_polyline(shape + PackedVector2Array([shape[0]]), Color("6b4513"), 1.6, true)
	draw_circle(at + Vector2(9.5, 11), 2.4, Color("6b4513"), true, -1.0, true)
	draw_string(font, at + Vector2(17, 16.5), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UiLook.BLOOD if state == "poor" else UiLook.INK)
