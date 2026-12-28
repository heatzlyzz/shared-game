class_name JobGuide
extends CanvasLayer
## On the left while working: what still has to go inside, and on the very first job what to do next.
## Never tells whether something stands in the right place. That is what the photo is for.

const REFRESH := 0.2

var job: Job

var _timer := 0.0
var _box := VBoxContainer.new()
var _list := VBoxContainer.new()
var _title := UiLook.label(16, UiLook.SUN)
var _rows: Array[Row] = []
var _coach := PanelContainer.new()
var _coach_words := KeyHints.new(18)
var _has_lifted := false


func _ready() -> void:
	layer = 1
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 16, 3))
	panel.position = Vector2(20, 18)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	panel.add_child(_box)
	_box.add_theme_constant_override("separation", 3)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_box.add_child(_title)
	_box.add_child(_list)
	_list.add_theme_constant_override("separation", 0)
	for item in job.items:
		var row := Row.new(item.item_name.capitalize())
		_list.add_child(row)
		_rows.append(row)
	_coach.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 18, 3, UiLook.SUN))
	_coach.add_child(_coach_words)
	add_child(_coach)
	_coach.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_coach.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_coach.offset_top = 158
	_coach.hide()
	_refresh()


func _process(delta: float) -> void:
	visible = job.phase == Job.Phase.WORK and not job.hud.is_photo_visible() and not job.pc.is_open and not job.pause.is_open
	_timer -= delta
	if visible and _timer <= 0.0:
		_timer = REFRESH
		_refresh()


func _refresh() -> void:
	var inside := 0
	for i in _rows.size():
		var item := job.items[i]
		var is_mine := job.player.held_item == item
		var is_in := HousePlan.is_indoors(job.house_id, item.global_position)
		_rows[i].show_state(is_in and not is_mine, is_mine)
		inside += int(is_in and not is_mine)
	_title.text = "Brought inside  %d / %d" % [inside, _rows.size()]
	if is_coaching():
		_coach_words.text = _next_step(inside)
		_coach.visible = true
		_coach.size = Vector2.ZERO


func is_coaching() -> bool:
	return Net.job_args.get("round", Career.round_number) == 1


## The first job, one step at a time.
func _next_step(inside: int) -> String:
	var held := job.player.held_item
	_has_lifted = _has_lifted or held != null
	if held:
		if not HousePlan.is_indoors(job.house_id, job.player.global_position):
			return "Carry it into the house. [Shift] sneaks"
		return "Put it where the photo showed it. [Click] put down [Tab] peek"
	if inside == _rows.size():
		return "All inside! Go back to the front of the truck and press [E]"
	if not _has_lifted:
		return "Look at something on the truck's shelves. [Click] picks it up"
	return "Get the next thing from the truck"


## One thing to bring back, with a box that gets ticked.
class Row extends Control:
	var _name := ""
	var _is_in := false
	var _is_held := false

	func _init(item_name: String) -> void:
		_name = item_name
		custom_minimum_size = Vector2(170, 23)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func show_state(is_in: bool, is_held: bool) -> void:
		if is_in != _is_in or is_held != _is_held:
			_is_in = is_in
			_is_held = is_held
			queue_redraw()

	func _draw() -> void:
		var color := UiLook.MINT if _is_in else (UiLook.SUN if _is_held else Color("8f9bd0"))
		draw_circle(Vector2(8, 12), 7.0, color, _is_in or _is_held, -1.0 if _is_in or _is_held else 2.0, true)
		if _is_in:
			draw_polyline(PackedVector2Array([Vector2(4.6, 12), Vector2(7.2, 14.8), Vector2(11.6, 8.8)]), UiLook.INK, 2.2, true)
		var words := UiLook.CREAM if not _is_in else Color(UiLook.CREAM, 0.6)
		draw_string(ThemeDB.get_project_theme().default_font if ThemeDB.get_project_theme().default_font else ThemeDB.fallback_font, Vector2(24, 17), _name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UiLook.SUN if _is_held else words)
