class_name ControlsList
extends GridContainer
## Every key of the game, drawn as keys.

const KEYS := [["WASD", "Walk"], ["Shift", "Sneak"], ["Click", "Pick up, put down"], ["Right click", "Throw"], ["E", "Use, climb, hide"], ["F", "Flashlight"],
	["Tab", "Peek at the photo"], ["N", "Owl goggles"], ["Q", "Dog treat"], ["V", "Whistle"], ["Esc", "Pause"]]


func _init(font_size := 14) -> void:
	columns = 2
	add_theme_constant_override("h_separation", 14)
	add_theme_constant_override("v_separation", 5)
	for key in KEYS:
		var hint := KeyHints.new(font_size)
		hint.alignment = BoxContainer.ALIGNMENT_BEGIN
		hint.text = "[%s] %s" % key
		add_child(hint)
