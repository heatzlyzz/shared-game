class_name PerkCard
extends Button
## Something to take along: what it is, what is good about it, and what is not.

const ROOM := Vector2(352, 210)

var perk := ""
## Names of friends who would like this one.
var wishes: Array[String] = []

var _is_taken := false


func _init(what: String, turn: float) -> void:
	perk = what
	name = what
	size = ROOM
	custom_minimum_size = ROOM
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var box := CutPaper.make(Color("fff3c4") if state == "hover" else (UiLook.SUN if state.ends_with("pressed") else UiLook.PAPER))
		box.tape = ["top"]
		box.shadow = 8.0
		add_theme_stylebox_override(state, box)
	UiLook.make_lively(self)
	offset_transform_rotation = turn
	var picture := PerkPicture.new(what, 84.0)
	picture.position = Vector2(14, 20)
	add_child(picture)
	var info: Dictionary = Perks.ALL[what]
	var title := UiLook.ink_label(info["name"], 21, UiLook.RUST)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.position = Vector2(110, 22)
	title.size = Vector2(232, 78)
	add_child(title)
	for line: Array in [["good", UiLook.LEAF, 108.0], ["bad", UiLook.BLOOD, 156.0]]:
		var words := UiLook.ink_label(info[line[0]], 15, line[1], false)
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_theme_constant_override("line_spacing", -3)
		words.position = Vector2(42, line[2])
		words.size = Vector2(300, 44)
		add_child(words)
	for part in find_children("*", "Control", true, false):
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE


func take() -> void:
	_is_taken = true
	var stamp := InkStamp.new("TAKEN ALONG", UiLook.LEAF, 28, -0.12)
	stamp.position = Vector2((ROOM.x - stamp.size.x) / 2.0, ROOM.y - stamp.size.y * 0.75)
	add_child(stamp)
	stamp.slam()


func wish(who: String) -> void:
	wishes.append(who)
	queue_redraw()


func _draw() -> void:
	for sign_at: Array in [[Vector2(25, 130), UiLook.LEAF, true], [Vector2(25, 178), UiLook.BLOOD, false]]:
		draw_circle(sign_at[0], 11.0, UiLook.INK, true, -1.0, true)
		draw_circle(sign_at[0], 9.0, sign_at[1], true, -1.0, true)
		draw_line(sign_at[0] - Vector2(5, 0), sign_at[0] + Vector2(5, 0), Color.WHITE, 3.0, true)
		if sign_at[2]:
			draw_line(sign_at[0] - Vector2(0, 5), sign_at[0] + Vector2(0, 5), Color.WHITE, 3.0, true)
	draw_line(Vector2(16, 101), Vector2(ROOM.x - 16, 101), Color(UiLook.FADED, 0.5), 1.6, true)
	for i in wishes.size():
		var room := Rect2(ROOM.x - 112.0 - i * 108.0, -14.0, 104.0, 24.0)
		draw_rect(room, UiLook.INK)
		draw_rect(room.grow(-2.0), UiLook.SKY)
		draw_string(UiLook.heading(), Vector2(room.position.x + 4.0, 4.0), wishes[i].left(11) + "?", HORIZONTAL_ALIGNMENT_CENTER, 96.0, 13, UiLook.INK)
