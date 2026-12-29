class_name SkillTree
extends CanvasLayer
## The screen for spending skill points. Opens over the menu and over the results of a night.

signal closed

const SIDE := 288.0

var _sounds := SoundBox.new()
var _board := SkillBoard.new()
var _points := UiLook.ink_label("", 54, UiLook.RUST)
var _points_words := UiLook.ink_label("", 17)
var _card := VBoxContainer.new()
var _sheet := SideSheet.new("Skills", SIDE, false)
var _picture := Control.new()
var _branch := _words(14)
var _name := _words(23, UiLook.RUST)
var _info := _words(17, UiLook.INK, false)
var _state := _words(16)
var _shown := ""


func _init() -> void:
	layer = 6
	add_to_group("covers_toasts")
	var paper := ColorRect.new()
	paper.color = SkillBoard.BLUE
	add_child(paper)
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paper.draw.connect(_draw_grid.bind(paper))
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_right = 4.0 - SIDE
	center.add_child(_board)
	for id: String in Skills.ALL:
		var button := Button.new()
		button.name = id
		button.theme_type_variation = "Ghost"
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.size = Vector2.ONE * _board.radius(id) * 2.1
		button.position = _board.spot(id) - button.size / 2.0
		button.mouse_entered.connect(_point_at.bind(id))
		button.mouse_exited.connect(func():
			if _board.hovered == id:
				_board.hovered = "")
		button.pressed.connect(learn.bind(id))
		_board.add_child(button)
	_build_side()


func _ready() -> void:
	add_child(_sounds)
	_refresh()
	_show_help()
	_sheet.offset_transform_enabled = true
	_sheet.offset_transform_position.x = SIDE
	create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(_sheet, "offset_transform_position:x", 0.0, 0.35)


func _process(_delta: float) -> void:
	_picture.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	closed.emit()
	queue_free()


func learn(id: String) -> void:
	if Skills.learn(id):
		_board.celebrate(id)
		_sounds.play("level_up" if Skills.is_mastered(Skills.ALL[id]["branch"]) else "upgrade")
		_refresh()
		UiLook.pop(_points, 0.35)
	else:
		_sounds.play("button" if Skills.has(id) else "locked")
	_describe(id)


## Words in the middle of the note.
static func _words(font_size: int, color := UiLook.INK, fat := true) -> Label:
	var made := UiLook.ink_label("", font_size, color, fat)
	made.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return made


func _build_side() -> void:
	add_child(_sheet)
	_sheet.done.connect(close)
	var purse := HBoxContainer.new()
	purse.add_theme_constant_override("separation", 14)
	purse.add_child(_points)
	purse.add_child(_points_words)
	_sheet.body.add_child(purse)
	_sheet.body.add_child(XpBar.new(Career.xp, SIDE - 66.0))
	_sheet.body.add_child(SideSheet.dashes())
	_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_card.add_theme_constant_override("separation", 8)
	_card.alignment = BoxContainer.ALIGNMENT_CENTER
	_sheet.body.add_child(_card)
	_picture.custom_minimum_size = Vector2(0, 150)
	_picture.draw.connect(_draw_picture)
	for part: Control in [_picture, _branch, _name, _info, _state]:
		_card.add_child(part)
	for label: Label in [_name, _info, _state]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = SIDE - 66.0


func _point_at(id: String) -> void:
	_board.hovered = id
	_sounds.play("hover", -10.0)
	_describe(id)


func _describe(id: String) -> void:
	var is_new := id != _shown
	_shown = id
	var skill: Dictionary = Skills.ALL[id]
	var color := SkillBoard.color_of(id)
	if is_new:
		UiLook.swing(_card, 0.02 if randf() > 0.5 else -0.02)
	_branch.text = Skills.BRANCHES[skill["branch"]]["name"]
	_branch.add_theme_color_override("font_color", color.darkened(0.5))
	_name.text = skill["name"]
	_info.text = skill["info"]
	var price := "%d point%s" % [skill["cost"], "" if skill["cost"] == 1 else "s"]
	var tone := UiLook.FADED
	if Skills.has(id):
		_state.text = "Learned"
		tone = UiLook.LEAF
	elif not Skills.is_reachable(id):
		_state.text = "Learn %s first" % " or ".join(skill["needs"].map(func(other): return Skills.ALL[other]["name"]))
	elif Skills.can_learn(id):
		_state.text = "Click to learn: %s" % price
		tone = UiLook.RUST
	else:
		_state.text = "Costs %s. You have %d." % [price, Skills.points()]
	_state.add_theme_color_override("font_color", tone)


func _show_help() -> void:
	_shown = ""
	_branch.text = ""
	_name.text = "Pick a skill"
	_info.text = "Every level gives you a point. Click a skill to learn it. It is yours for good."
	_state.text = "%d of %d learned" % [Career.skills.size(), Skills.ALL.size()]


## The skill on the card, large.
func _draw_picture() -> void:
	var at := _picture.size / 2.0
	var id := _shown
	var color := SkillBoard.color_of(id) if id != "" else UiLook.SUN
	var is_lit := id == "" or Skills.has(id)
	var fill := color if is_lit else Color("f3e6cb")
	SkillBoard.cut(_picture, at + Vector2(2, 7), 68.0, Color(0.2, 0.12, 0.05, 0.3))
	SkillBoard.cut(_picture, at, 68.0, UiLook.INK)
	SkillBoard.cut(_picture, at, 65.5, Color.WHITE if is_lit else color)
	SkillBoard.cut(_picture, at, 57.0, fill)
	SkillBoard.cut(_picture, at - Vector2(0, 7), 43.0, fill.lightened(0.2))
	if id != "":
		SkillIcon.draw(_picture, id, at, 72.0, UiLook.INK, fill)
	else:
		StarRow.star(_picture, at, 27.0, UiLook.INK, sin(Time.get_ticks_msec() / 700.0) * 0.2)


func _refresh() -> void:
	var left := Skills.points()
	_points.text = str(left)
	_points.add_theme_color_override("font_color", UiLook.RUST if left > 0 else UiLook.FADED)
	_points_words.text = "skill point%s\nto spend" % ("" if left == 1 else "s")


## Squared paper, like for the plan of a house, with a line of chalk around it.
func _draw_grid(on: Control) -> void:
	for along: Array in [[on.size.x, true], [on.size.y, false]]:
		for i in ceili(along[0] / 27.0):
			var at := i * 27.0
			var color := Color(SkillBoard.CHALK, 0.1 if i % 5 == 0 else 0.045)
			on.draw_line(Vector2(at, 0) if along[1] else Vector2(0, at), Vector2(at, on.size.y) if along[1] else Vector2(on.size.x, at), color, 1.5)
