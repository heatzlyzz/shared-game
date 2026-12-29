class_name SideSheet
extends Control
## One big sheet of paper that comes in from the left or right edge of the screen, with a title and a way out. Fill "body".

signal done

const TOP := 78.0

var wide: float
var body := VBoxContainer.new()
## Sits between the title and the "Done" button.
var corner := HBoxContainer.new()
var done_button := Button.new()

var _is_left := true
var _paper := CutPaper.make(UiLook.PAPER)


func _init(title: String, width: float, is_left := true) -> void:
	wide = width
	_is_left = is_left
	mouse_filter = Control.MOUSE_FILTER_STOP
	_paper.edge_width = 2.0
	_paper.shadow = 14.0
	_paper.behind = [Color("d9bd88")]
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 34
	top.offset_right = -26
	top.offset_top = 16
	top.offset_bottom = 66
	var words := UiLook.ink_label(title, 36, UiLook.RUST)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(words)
	corner.add_theme_constant_override("separation", 10)
	top.add_child(corner)
	done_button.name = "BackButton"
	done_button.text = "Done"
	done_button.theme_type_variation = "SmallTab"
	done_button.focus_mode = Control.FOCUS_NONE
	done_button.custom_minimum_size = Vector2(98, 44)
	done_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UiLook.add_picture(done_button, "back")
	done_button.pressed.connect(func(): done.emit())
	top.add_child(done_button)
	body.add_theme_constant_override("separation", 12)
	add_child(body)
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.offset_left = 34
	body.offset_right = -30
	body.offset_top = TOP
	body.offset_bottom = -24
	set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE if is_left else Control.PRESET_RIGHT_WIDE)
	offset_right = width if is_left else 0.0
	offset_left = 0.0 if is_left else -width


func _draw() -> void:
	# Goes on past the edges of the screen, so only one side is cut.
	draw_style_box(_paper, Rect2(-120 if _is_left else 0, -30, size.x + 120, size.y + 60))


## A dashed line, as if to cut along.
static func dashes(is_upright := false) -> Control:
	var line := Control.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.custom_minimum_size = Vector2(3, 0) if is_upright else Vector2(0, 3)
	line.draw.connect(func():
		var long := line.size.y if is_upright else line.size.x
		for i in ceili(long / 16.0):
			var from := i * 16.0
			var to := minf(from + 9.0, long)
			line.draw_line(Vector2(1.5, from) if is_upright else Vector2(from, 1.5), Vector2(1.5, to) if is_upright else Vector2(to, 1.5), Color(UiLook.KRAFT_EDGE, 0.42), 2.4, true))
	return line


## Pushes whatever comes after it to the end.
static func gap() -> Control:
	var space := Control.new()
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return space
