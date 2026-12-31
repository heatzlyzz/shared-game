class_name ModeCard
extends Button
## One way to play, as a card on the wall of plans: a picture, the name and what it is about.

const SIZE := Vector2(214, 226)
const PICTURE := Rect2(11, 18, 192, 116)
## The middle of the empty calendar page in the picture of the daily job, from 0 to 1.
const DAY := Vector2(0.5, 0.49)

var mode := "classic"
var is_locked := false
var is_picked := false:
	set(value):
		is_picked = value
		queue_redraw()

## Taken with art/pictures/modes.gd.
var _picture: Texture2D
var _time := 0.0
var _near := 0.0


func _init(id: String, locked: bool) -> void:
	mode = id
	_picture = load("res://nights/pictures/%s.png" % id)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	is_locked = locked
	name = id.capitalize()
	var info: Dictionary = Modes.ALL[id]
	size = SIZE
	pivot_offset = SIZE / 2.0
	focus_mode = Control.FOCUS_NONE
	for state: String in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
		var look := CutPaper.make(info["color"] if state != "hover" else Color(info["color"]).lightened(0.12))
		look.edge = UiLook.INK
		look.edge_width = 2.0
		look.shadow = 12.0 if state == "hover" else 7.0
		look.pins = ["top"]
		add_theme_stylebox_override(state, look)
	var ink := UiLook.CREAM if info.has("is_dark") else UiLook.INK
	_words(info["name"], 21, Rect2(6, 140, SIZE.x - 12, 32), ink, true)
	_words("Needs a friend" if locked else info["short"], 15, Rect2(12, 171, SIZE.x - 24, 44), UiLook.BLOOD if locked else ink, locked)


func _process(delta: float) -> void:
	_time += delta
	var near := move_toward(_near, 1.0 if is_picked or is_hovered() else 0.0, delta * 4.0)
	if is_picked or near != _near:
		_near = near
		queue_redraw()


func _words(text: String, font_size: int, place: Rect2, color: Color, fat: bool) -> void:
	var made := UiLook.ink_label(text, font_size, color, fat)
	made.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	made.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	made.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	made.add_theme_constant_override("line_spacing", -3)
	made.clip_text = true # or it would grow before it knows how wide it is
	made.position = place.position
	made.size = place.size
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(made)


func _draw() -> void:
	if is_picked:
		var glow := 5.0 + 1.5 * sin(_time * 5.0)
		draw_rect(Rect2(Vector2.ZERO, SIZE).grow(5.0), UiLook.SUN, false, glow)
	# The camera leans in on the card under the mouse.
	var part := Rect2(Vector2.ZERO, _picture.get_size())
	# The card is a bit narrower than the picture, so both sides lose a little.
	var wide := part.size.y * PICTURE.size.x / PICTURE.size.y
	part = Rect2((part.size.x - wide) / 2.0, 0, wide, part.size.y)
	var shown := Rect2(part.position + part.size * 0.04 * _near, part.size * (1.0 - 0.08 * _near))
	draw_texture_rect_region(_picture, PICTURE, shown)
	if mode == "daily":
		var date := Time.get_datetime_dict_from_datetime_string(JobOfTheDay.today(), false)
		var at := PICTURE.position + (DAY * _picture.get_size() - shown.position) / shown.size * PICTURE.size
		draw_string(UiLook.heading(), at + Vector2(-40, 15), str(date["day"]), HORIZONTAL_ALIGNMENT_CENTER, 80, 42, UiLook.INK)
	draw_rect(PICTURE, UiLook.INK, false, 2.5)
	if is_locked:
		draw_rect(PICTURE, Color(0.08, 0.09, 0.2, 0.6))
		draw_arc(PICTURE.get_center() + Vector2(0, -12), 13, PI, TAU, 20, UiLook.CREAM, 6.0, true)
		draw_rect(Rect2(PICTURE.get_center() + Vector2(-20, -12), Vector2(40, 32)), UiLook.SUN)
		draw_circle(PICTURE.get_center() + Vector2(0, 1), 5.0, UiLook.INK, true, -1.0, true)
