class_name JobGuide
extends CanvasLayer
## On the left while working: a notepad with what still has to go inside. It folds up when nothing changes.
## On the very first job a note and an arrow say what to do next, and on the next two jobs a note tells about each new thing once.
## Never tells whether something stands in the right place. That is what the photo is for.

const REFRESH := 0.2
const TIP_SECONDS := 8.0
const LAST_TIP_ROUND := 3
## How long the list stays open after something changed.
const OPEN_SECONDS := 6.0
const FOLDS_PER_SECOND := 5.0

var job: Job

var _timer := 0.0
var _box := VBoxContainer.new()
var _list := VBoxContainer.new()
var _title := UiLook.ink_label("", 15, UiLook.RUST)
var _rows: Array[Row] = []
var _coach := PanelContainer.new()
var _coach_words := KeyHints.new(17)
var _has_lifted := false
var _arrow := GuideArrow.new()
## Tips already given, and how long the current one stays.
var _told := {}
var _tip_left := 0.0
var _open_left := 10.0
## 1 is the whole list, 0 only the title.
var _open := 1.0
var _state := ""
var _fold := Control.new()
var _panel := PanelContainer.new()


func _ready() -> void:
	layer = 1
	var pad := UiLook.paper("pad")
	pad.lines = 0.0
	pad.content_margin_top = 20
	pad.shadow = 8.0
	pad.behind = [Color("efe0c0")]
	_panel.add_theme_stylebox_override("panel", pad)
	_panel.position = Vector2(18, 20)
	_panel.rotation_degrees = -1.2
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	_panel.add_child(_box)
	_box.add_theme_constant_override("separation", 2)
	_box.add_child(_title)
	_box.add_child(_fold)
	_fold.clip_contents = true
	_fold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fold.add_child(_list)
	_list.add_theme_constant_override("separation", 0)
	for item in job.items:
		var row := Row.new(item.item_name.capitalize())
		_list.add_child(row)
		_rows.append(row)
	var note := UiLook.paper("note")
	note.tape = ["tl", "tr"]
	note.content_margin_left = 32
	note.content_margin_right = 32
	note.content_margin_top = 8
	note.content_margin_bottom = 8
	_coach.add_theme_stylebox_override("panel", note)
	_coach.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coach_words.on_paper = true
	_coach.add_child(_coach_words)
	add_child(_coach)
	_coach.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_coach.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_coach.offset_top = 146
	_coach.hide()
	_arrow.is_on_top = true
	_arrow.scale = Vector3.ONE * 0.6
	add_child(_arrow)
	_refresh()


func _process(delta: float) -> void:
	visible = job.phase == Job.Phase.WORK and not job.hud.is_photo_visible() and not job.pc.is_open and not job.pause.is_open
	_tip_left -= delta
	_timer -= delta
	_open_left -= delta
	var near_truck := job.player.global_position.distance_to(Yard.TRUCK_AT) < 3.2
	var goal := 1.0 if _open_left > 0.0 or near_truck or is_coaching() else 0.0
	_open = move_toward(_open, goal, delta * FOLDS_PER_SECOND)
	var room := _list.get_combined_minimum_size()
	_list.size = room
	_fold.custom_minimum_size = Vector2(maxf(172.0, room.x), room.y * smoothstep(0.0, 1.0, _open))
	_panel.size = Vector2.ZERO
	if visible and _timer <= 0.0:
		_timer = REFRESH
		_refresh()


func _refresh() -> void:
	var inside := 0
	for i in _rows.size():
		var item := job.items[i]
		var is_mine := job.player.held_item == item or job.player.hauling == item
		var is_in := HousePlan.is_indoors(job.house_id, item.global_position)
		_rows[i].show_state(is_in and not is_mine, is_mine)
		inside += int(is_in and not is_mine)
	_title.text = "Brought inside  %d / %d" % [inside, _rows.size()]
	var state := "%d %s" % [inside, job.player.held_item]
	if state != _state:
		if _state != "":
			_open_left = maxf(_open_left, OPEN_SECONDS)
		_state = state
	if is_coaching():
		var is_up := job.extras.homeowner.is_awake()
		_show_coach("He is up! Go to a wardrobe, bed or desk: [E] hides you" if is_up else _next_step(inside))
		_arrow.lead(job.player.global_position, [] as Array[Vector3] if is_up else _next_spots(inside))
	elif _round() <= LAST_TIP_ROUND:
		_give_tip()


func is_coaching() -> bool:
	return job.is_first()


func _round() -> int:
	return Net.job_args.get("round", Career.round_number)


func _show_coach(words: String) -> void:
	if words != _coach_words.text:
		_coach_words.text = words
		_coach.reset_size()
		if words != "":
			UiLook.pop(_coach, 0.22)
	_coach.visible = words != ""


## Every tip once, when it matters.
func _give_tip() -> void:
	var dog := job.extras.dog
	var held := job.player.held_item
	var door := job.tools.door
	var is_shut := door != null and door.is_locked()
	var is_in := HousePlan.is_indoors(job.house_id, job.player.global_position)
	var tips := {
		"door": [is_shut and not is_in and held != null, "Locked up tight! The tree house has a zipline into the house" if is_shut and door.has_tree_house else "The front door is locked! Climb in through a window"],
		"key": [is_shut and is_in, "You are in! Unlock the front door from the inside: then everything fits through"],
		"hide": [job.extras.homeowner.is_awake(), "Somebody is up! Go to a wardrobe, bed or desk: [E] hides you"],
		"treat": [dog.state == Dog.State.GROWLING and job.extras.treats > 0, "Get close to the dog: [Q] gives a treat, and it loves you"],
		"rooms": [held == null and _told.is_empty(), "%d rooms tonight. Which room does each thing belong in?" % job.rooms.size()],
		"peek": [held != null and HousePlan.is_indoors(job.house_id, job.player.global_position), "Forgot where it goes? [Tab] shows the photos again"],
	}
	for id: String in tips:
		if tips[id][0] and not _told.has(id) and (_tip_left <= 0.0 or id == "hide"):
			_told[id] = true
			_tip_left = TIP_SECONDS
			_show_coach(tips[id][1])
	if _tip_left <= 0.0:
		_show_coach("")


## The first job, one step at a time.
func _next_step(inside: int) -> String:
	var held := job.player.held_item
	_has_lifted = _has_lifted or held != null
	if held:
		if not HousePlan.is_indoors(job.house_id, job.player.global_position):
			var door := job.tools.door
			if door and door.is_locked():
				return "Locked! Climb the tree and ride the zipline in. Lean with A and D" if door.has_tree_house else "Locked! Climb in through a window, then unlock the door"
			return "Carry it into the house. Hold [Shift] to tiptoe"
		return "Where was it in the photo? [Click] puts it down [Tab] shows the photo"
	if inside == _rows.size():
		return "All inside! Go back to the truck: [E] drives off and gets you paid"
	if not _has_lifted:
		return "Everything here has to go back. Look at something: [Click] picks it up"
	return "Get the next thing from the truck"


## Where the arrow goes: things in the truck, the front door, or the way out. Never where something belongs.
func _next_spots(inside: int) -> Array[Vector3]:
	var spots: Array[Vector3] = []
	if job.player.held_item:
		if not HousePlan.is_indoors(job.house_id, job.player.global_position):
			spots.append(job.tools.way_in(job.player.global_position))
	elif inside == _rows.size():
		spots.append(job.yard.exit_point() + Vector3.UP * 1.5)
	else:
		for item in job.items:
			if not HousePlan.is_indoors(job.house_id, item.global_position):
				spots.append(item.global_position + Vector3.UP * 0.3)
	return spots


## One thing to bring back. A pencil ticks its box and crosses out the name. What is in the hands is marked in yellow.
class Row extends Control:
	var _name := ""
	var _is_in := false
	var _is_held := false
	var _drawn := 0.0
	var _long := 0.0

	func _init(item_name: String) -> void:
		_name = item_name
		_long = UiLook.handwriting().get_string_size(_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		custom_minimum_size = Vector2(maxf(172.0, _long + 32.0), 24)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func show_state(is_in: bool, is_held: bool) -> void:
		if is_in != _is_in or is_held != _is_held:
			_is_in = is_in
			_is_held = is_held
			_drawn = 0.0
			queue_redraw()

	func _process(delta: float) -> void:
		if _is_in and _drawn < 1.0:
			_drawn = minf(1.0, _drawn + delta * 2.2)
			queue_redraw()

	func _draw() -> void:
		var pencil := Color("3d4466")
		if _is_held:
			draw_colored_polygon(PackedVector2Array([Vector2(20, 4), Vector2(_long + 32, 2), Vector2(_long + 29, 21), Vector2(18, 22)]), Color(1.0, 0.83, 0.2, 0.75))
		draw_polyline(PackedVector2Array([Vector2(2, 6), Vector2(14.6, 5), Vector2(15, 18), Vector2(2.6, 18.6), Vector2(1.6, 5.4)]), UiLook.INK, 1.9, true)
		draw_string(UiLook.handwriting(), Vector2(25, 18), _name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(UiLook.INK, 0.55) if _is_in else UiLook.INK)
		if _is_in:
			_scribble([Vector2(4, 11), Vector2(8, 16), Vector2(18, 1)], minf(1.0, _drawn * 2.0), UiLook.LEAF, 3.2)
			_scribble([Vector2(23, 13), Vector2(23 + _long * 0.5, 11), Vector2(29 + _long, 13.5)], clampf(_drawn * 2.0 - 1.0, 0.0, 1.0), pencil, 2.0)

	## The first part of a line, as far as the pencil has come.
	func _scribble(points: Array, part: float, color: Color, width: float) -> void:
		var left := part * (points.size() - 1)
		for i in points.size() - 1:
			if left <= 0.0:
				return
			draw_line(points[i], points[i].lerp(points[i + 1], minf(1.0, left)), color, width, true)
			left -= 1.0
