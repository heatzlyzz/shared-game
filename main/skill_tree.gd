class_name SkillTree
extends CanvasLayer
## Three little trees of skills to spend points on. Opens over the menu and over the results of a night.

signal closed

const BRANCH_SIZE := Vector2(330, 372)
const NODE := 66.0
const ASIDE := 82.0

var _sounds := SoundBox.new()
var _panel := VBoxContainer.new()
var _points := UiLook.label(20, UiLook.MINT)
var _name := UiLook.label(20, UiLook.SUN)
var _info := UiLook.label(16, UiLook.CREAM, false)
var _nodes := {}
var _boards: Array[Control] = []
## Skill id -> seconds since it was learned, for the little firework.
var _fresh := {}


func _init() -> void:
	layer = 6
	add_to_group("covers_toasts")
	var shade := ColorRect.new()
	shade.color = Color(UiLook.INK, 0.94)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.add_theme_constant_override("separation", 12)
	center.add_child(_panel)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 18)
	_panel.add_child(bar)
	var title := UiLook.label(34, UiLook.SUN)
	title.text = "Skill tree"
	bar.add_child(title)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(gap)
	bar.add_child(_points)
	bar.add_child(XpBar.new(Career.xp, 270))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	_panel.add_child(row)
	for id in Skills.BRANCHES:
		row.add_child(_branch(id))

	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 14)
	_panel.add_child(bottom)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 16, 2, Color("4a5690")))
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(card)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(words)
	words.add_child(_name)
	words.add_child(_info)
	var done := Button.new()
	done.name = "Done"
	done.text = "Done"
	done.theme_type_variation = "Gold"
	done.custom_minimum_size = Vector2(170, 66)
	done.pressed.connect(close)
	UiLook.make_lively(done)
	bottom.add_child(done)


func _ready() -> void:
	add_child(_sounds)
	_refresh()
	_show_help()
	UiLook.pop(_panel)


func _process(delta: float) -> void:
	for id in _fresh.keys():
		_fresh[id] += delta
		if _fresh[id] > 0.8:
			_fresh.erase(id)
	for board in _boards:
		board.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	closed.emit()
	queue_free()


func learn(id: String) -> void:
	if Skills.learn(id):
		_fresh[id] = 0.0
		_sounds.play("upgrade")
		_refresh()
	else:
		_sounds.play("button" if Skills.has(id) else "locked")
	_describe(id)


func _branch(id: String) -> Control:
	var branch: Dictionary = Skills.BRANCHES[id]
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 22, 3, branch["color"]))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	card.add_child(column)
	var title := UiLook.label(23, branch["color"])
	title.text = branch["name"]
	column.add_child(title)
	var about := UiLook.label(14, UiLook.CREAM, false)
	about.text = branch["info"]
	column.add_child(about)
	var board := Control.new()
	board.custom_minimum_size = BRANCH_SIZE - Vector2(32, 0)
	board.draw.connect(_draw_branch.bind(board, id))
	column.add_child(board)
	_boards.append(board)
	for skill in Skills.ALL:
		if Skills.ALL[skill]["branch"] == id:
			var button := Button.new()
			button.name = skill
			button.theme_type_variation = "Ghost"
			button.focus_mode = Control.FOCUS_NONE
			button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			button.size = Vector2.ONE * NODE
			button.position = _place(skill) - button.size / 2.0
			button.mouse_entered.connect(_describe.bind(skill))
			button.mouse_exited.connect(_show_help)
			button.pressed.connect(learn.bind(skill))
			board.add_child(button)
			_nodes[skill] = button
	return card


## Where a skill sits on its board. The first one is at the bottom, like the trunk of a tree.
func _place(id: String) -> Vector2:
	var at: Vector2 = Skills.ALL[id]["at"]
	return Vector2((BRANCH_SIZE.x - 32) / 2.0 + at.x * ASIDE, BRANCH_SIZE.y - 60.0 - at.y * 122.0)


func _draw_branch(board: Control, branch: String) -> void:
	var color: Color = Skills.BRANCHES[branch]["color"]
	var time := Time.get_ticks_msec() / 1000.0
	var ids := Skills.ALL.keys().filter(func(id): return Skills.ALL[id]["branch"] == branch)
	for id in ids:
		var below: String = Skills.ALL[id]["needs"]
		if below == "":
			continue
		var from := _place(below)
		var to := _place(id)
		var curve := Curve2D.new()
		curve.add_point(from, Vector2.ZERO, Vector2(0, -70 if from.x != to.x else -30))
		curve.add_point(to, Vector2(0, 60), Vector2.ZERO)
		var points := curve.get_baked_points()
		board.draw_polyline(points, UiLook.INK, 14.0, true)
		board.draw_polyline(points, color if Skills.has(id) else (color.darkened(0.45) if Skills.has(below) else Color("3a4680")), 7.0, true)
	for id in ids:
		var at := _place(id)
		var skill: Dictionary = Skills.ALL[id]
		var is_known := Skills.has(id)
		var can_learn := Skills.can_learn(id)
		var r := NODE / 2.0 * (1.08 if _nodes[id].is_hovered() else 1.0)
		if can_learn:
			var beat := 0.5 + 0.5 * sin(time * 4.0)
			board.draw_circle(at, r + 5.0 + 4.0 * beat, Color(color, 0.35 - 0.2 * beat), true, -1.0, true)
		var ring := UiLook.CREAM if is_known or can_learn else Color("56639f")
		var face := color if is_known else (Color("37427a") if Skills.is_reachable(id) else Color("272f5c"))
		board.draw_circle(at + Vector2(0, 5), r, Color(UiLook.INK, 0.7), true, -1.0, true)
		board.draw_circle(at, r, ring, true, -1.0, true)
		board.draw_circle(at, r - 4.0, face, true, -1.0, true)
		board.draw_arc(at, r - 8.0, PI * 1.15, PI * 1.75, 20, Color(1, 1, 1, 0.4 if is_known else 0.1), 3.0, true)
		var ink := UiLook.INK if is_known else (UiLook.CREAM if Skills.is_reachable(id) else Color("6d79b5"))
		SkillIcon.draw(board, id, at, r * 1.05, ink, face)
		if not is_known:
			var tag := at + Vector2(r * 0.72, r * 0.72)
			board.draw_circle(tag, 12.0, UiLook.INK, true, -1.0, true)
			board.draw_circle(tag, 9.5, UiLook.MINT if can_learn else Color("8791c4"), true, -1.0, true)
			board.draw_string(UiLook.heading(), tag + Vector2(-12, 5), str(skill["cost"]), HORIZONTAL_ALIGNMENT_CENTER, 24, 13, UiLook.INK)
		if _fresh.has(id):
			var part: float = _fresh[id] / 0.8
			for i in 10:
				var way := Vector2.from_angle(i / 10.0 * TAU + 0.3)
				StarRow.star(board, at + way * lerpf(r, r + 46.0, sqrt(part)), 8.0 * (1.0 - part), UiLook.SUN if i % 2 == 0 else UiLook.CREAM, part * 3.0)
		var under := at + Vector2(-75, NODE / 2.0 + 20.0)
		board.draw_string_outline(UiLook.heading(), under, skill["name"], HORIZONTAL_ALIGNMENT_CENTER, 150, 14, 6, UiLook.INK)
		board.draw_string(UiLook.heading(), under, skill["name"], HORIZONTAL_ALIGNMENT_CENTER, 150, 14, UiLook.CREAM if is_known or Skills.is_reachable(id) else Color("8791c4"))


func _describe(id: String) -> void:
	var skill: Dictionary = Skills.ALL[id]
	_name.text = skill["name"]
	var state := "Costs %d point%s" % [skill["cost"], "" if skill["cost"] == 1 else "s"]
	if Skills.has(id):
		state = "You know this!"
	elif not Skills.is_reachable(id):
		state = "Learn %s first" % Skills.ALL[skill["needs"]]["name"]
	elif Skills.can_learn(id):
		state = "Click to learn it!"
	_info.text = "%s  %s." % [skill["info"], state.trim_suffix("!")]


func _show_help() -> void:
	_name.text = "Every level gives you a point"
	_info.text = "Point at a skill to read about it. Skills stay with you, whatever goes wrong at work."


func _refresh() -> void:
	var left := Skills.points()
	_points.text = "%d point%s to spend" % [left, "" if left == 1 else "s"] if left > 0 else "No points left"
	_points.add_theme_color_override("font_color", UiLook.MINT if left > 0 else Color("9aa5d6"))
