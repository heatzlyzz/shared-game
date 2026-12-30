class_name ControlsList
extends GridContainer
## Every key of the game, drawn as keys. For on paper.

const KEYS := [["WASD", "Walk"], ["Shift", "Sneak"], ["Click", "Pick up, put down"], ["Right click", "Throw"], ["E", "Use, climb, hide"], ["F  N", "Flashlight, goggles"],
	["Tab  M", "Photos, house map"], ["Q  V", "Dog treat, whistle"], ["G", "Funny moves"], ["B", "Talk to friends"], ["Esc", "Pause"]]


func _init(font_size := 14, space := 1) -> void:
	columns = 2
	add_theme_constant_override("h_separation", 10)
	add_theme_constant_override("v_separation", space)
	for key: Array in KEYS:
		add_child(_cap(key[0], font_size))
		add_child(UiLook.ink_label(key[1], font_size, UiLook.INK, false))


func _cap(text: String, font_size: int) -> Control:
	var cap := PanelContainer.new()
	var look := CutPaper.make(Color("fffdf6"), 7, -2)
	look.lip = 3.0
	look.content_margin_bottom = 2
	look.corner = 4.0
	look.wobble = 0.6
	look.shadow = 0.0
	look.grain = 0.0
	look.edge = UiLook.INK
	cap.add_theme_stylebox_override("panel", look)
	cap.size_flags_horizontal = Control.SIZE_SHRINK_END
	cap.custom_minimum_size.x = 27
	var words := UiLook.ink_label(text, font_size - 1)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.add_theme_constant_override("line_spacing", 0)
	cap.add_child(words)
	return cap
