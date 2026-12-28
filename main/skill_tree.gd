class_name SkillTree
extends CanvasLayer
## The screen for spending skill points. Opens over the menu and over the results of a night.

signal closed

const SIDE := 250.0

var _sounds := SoundBox.new()
var _board := SkillBoard.new()
var _points := UiLook.label(40, UiLook.SUN)
var _points_words := UiLook.label(15, UiLook.CREAM)
var _card := PanelContainer.new()
var _box := UiLook.panel(UiLook.NIGHT, 22, 3)
var _picture := Control.new()
var _branch := UiLook.label(14, UiLook.CREAM)
var _name := UiLook.label(23, UiLook.CREAM)
var _info := UiLook.label(17, UiLook.CREAM, false)
var _state := UiLook.label(16, UiLook.SUN)
var _shown := ""


func _init() -> void:
	layer = 6
	add_to_group("covers_toasts")
	var sky := TextureRect.new()
	var colors := GradientTexture2D.new()
	colors.fill_to = Vector2(0, 1)
	colors.gradient = Gradient.new()
	colors.gradient.colors = PackedColorArray([Color("0d1130"), Color("222a63")])
	sky.texture = colors
	sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(sky)
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sky.draw.connect(_draw_stars.bind(sky))
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var all := HBoxContainer.new()
	all.add_theme_constant_override("separation", 6)
	center.add_child(all)
	all.add_child(_board)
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
	_build_side(all)


func _ready() -> void:
	add_child(_sounds)
	_refresh()
	_show_help()
	UiLook.pop(_card)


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


func _build_side(all: Control) -> void:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 16)
	all.add_child(margin)
	var side := VBoxContainer.new()
	side.custom_minimum_size.x = SIDE
	side.add_theme_constant_override("separation", 10)
	margin.add_child(side)
	var title := UiLook.label(30, UiLook.SUN)
	title.text = "Skills"
	side.add_child(title)
	side.add_child(XpBar.new(Career.xp, SIDE))
	var purse := HBoxContainer.new()
	purse.alignment = BoxContainer.ALIGNMENT_CENTER
	purse.add_theme_constant_override("separation", 12)
	purse.add_child(_points)
	_points_words.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	purse.add_child(_points_words)
	side.add_child(purse)
	_card.add_theme_stylebox_override("panel", _box)
	_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(_card)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 7)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	_card.add_child(words)
	_picture.custom_minimum_size = Vector2(0, 122)
	_picture.draw.connect(_draw_picture)
	for part: Control in [_picture, _branch, _name, _info, _state]:
		words.add_child(part)
	for label: Label in [_name, _info, _state]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = SIDE - 38.0
	var done := Button.new()
	done.name = "Done"
	done.text = "Done"
	done.theme_type_variation = "Gold"
	done.custom_minimum_size = Vector2(0, 54)
	done.pressed.connect(close)
	UiLook.make_lively(done)
	side.add_child(done)


func _point_at(id: String) -> void:
	_board.hovered = id
	_sounds.play("hover", -10.0)
	_describe(id)


func _describe(id: String) -> void:
	_shown = id
	var skill: Dictionary = Skills.ALL[id]
	var color := SkillBoard.color_of(id)
	_box.border_color = color
	_branch.text = Skills.BRANCHES[skill["branch"]]["name"]
	_branch.add_theme_color_override("font_color", color)
	_name.text = skill["name"]
	_info.text = skill["info"]
	var price := "%d point%s" % [skill["cost"], "" if skill["cost"] == 1 else "s"]
	var tone := Color("a9b4e4")
	if Skills.has(id):
		_state.text = "Learned"
		tone = UiLook.MINT
	elif not Skills.is_reachable(id):
		_state.text = "Learn %s first" % " or ".join(skill["needs"].map(func(other): return Skills.ALL[other]["name"]))
	elif Skills.can_learn(id):
		_state.text = "Click to learn: %s" % price
		tone = UiLook.SUN
	else:
		_state.text = "Costs %s. You have %d." % [price, Skills.points()]
	_state.add_theme_color_override("font_color", tone)


func _show_help() -> void:
	_shown = ""
	_box.border_color = UiLook.CREAM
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
	var fill := color if is_lit else Color("2a3570")
	SkillBoard.hexagon(_picture, at + Vector2(0, 5), 58.0, Color(0.02, 0.03, 0.1, 0.5))
	SkillBoard.hexagon(_picture, at, 58.0, UiLook.INK)
	SkillBoard.hexagon(_picture, at, 55.0, UiLook.CREAM if is_lit else color)
	SkillBoard.hexagon(_picture, at, 50.0, UiLook.INK)
	SkillBoard.hexagon(_picture, at, 47.5, fill.darkened(0.16))
	SkillBoard.hexagon(_picture, at - Vector2(0, 4), 41.0, fill)
	SkillBoard.hexagon(_picture, at - Vector2(0, 9), 29.0, fill.lightened(0.2 if is_lit else 0.05))
	if id != "":
		SkillIcon.draw(_picture, id, at, 60.0, UiLook.INK if is_lit else UiLook.CREAM, fill)
	else:
		StarRow.star(_picture, at, 27.0, UiLook.INK, sin(Time.get_ticks_msec() / 700.0) * 0.2)


func _refresh() -> void:
	var left := Skills.points()
	_points.text = str(left)
	_points.add_theme_color_override("font_color", UiLook.SUN if left > 0 else Color("8d98cc"))
	_points_words.text = "skill point%s\nto spend" % ("" if left == 1 else "s")


func _draw_stars(sky: Control) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 4
	for i in 160:
		var at := Vector2(random.randf(), random.randf()) * sky.size
		if absf(at.x - sky.size.x / 2.0 - 438.0) < SIDE / 2.0:
			continue # behind words they look like stray dots
		sky.draw_circle(at, random.randf_range(0.5, 1.6), Color(1, 0.97, 0.88, random.randf_range(0.15, 0.7)), true, -1.0, true)
