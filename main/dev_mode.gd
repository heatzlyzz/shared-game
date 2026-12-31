class_name DevMode
extends CanvasLayer
## Tricks for the makers of the game: flying, a stopped clock, everything unlocked, any house and night.
## Only there when a file called "dev mode.txt" lies next to the game. F1 opens the menu, F2 flies.

const KEY_FILE := "dev mode.txt"
## The real progress waits here until it is asked back.
const KEPT := ".mine"
const PRESENT := 1000

## Read by the job and the homeowner. Only the host decides about those.
static var is_unseen := false
static var is_clock_stopped := false

var is_open := false

var _sheet := PanelContainer.new()
var _note := UiLook.ink_label("", 15, UiLook.RUST)
var _badge := UiLook.chip("", UiLook.SUN, 14)
var _buttons := {}
var _house := 0
var _night := 0
var _mode := 0
var _may_act := false
var _clicks := SoundBox.new()


static func is_allowed() -> bool:
	return OS.get_environment("UNBURGLARS_DEV") != "" or FileAccess.file_exists(OS.get_executable_path().get_base_dir().path_join(KEY_FILE))


func _ready() -> void:
	layer = 40
	add_child(_clicks)
	_sheet.add_theme_stylebox_override("panel", UiLook.paper("note"))
	add_child(_sheet)
	_sheet.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_sheet.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_sheet.grow_vertical = Control.GROW_DIRECTION_BOTH
	_sheet.offset_right = -24
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 400
	box.add_theme_constant_override("separation", 7)
	_sheet.add_child(box)
	box.add_child(UiLook.ink_label("Dev mode", 28))
	_button(box, "fly", fly)
	_button(box, "unseen", func(): is_unseen = not is_unseen)
	_button(box, "clock", func(): is_clock_stopped = not is_clock_stopped)
	_button(box, "wake", _wake)
	box.add_child(UiLook.ink_label("Play any night", 18, UiLook.PLUM))
	_button(box, "house", func(): _house = (_house + 1) % Houses.open().size())
	_button(box, "night", func(): _night = (_night + 1) % (Night.TWISTS.size() + 1))
	_button(box, "mode", func(): _mode = (_mode + 1) % Modes.ALL.size())
	_button(box, "go", _go, "Gold")
	box.add_child(UiLook.ink_label("My things", 18, UiLook.PLUM))
	_button(box, "money", _give_money)
	_button(box, "unlock", _unlock)
	_button(box, "undo", _undo)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.custom_minimum_size = Vector2(400, 22)
	box.add_child(_note)
	_sheet.hide()
	add_child(_badge)
	_badge.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_badge.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_badge.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_badge.offset_bottom = -8
	_badge.hide()


func _button(box: Control, id: String, action: Callable, style := "") -> void:
	var button := Button.new()
	button.theme_type_variation = style
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 36
	button.add_theme_font_size_override("font_size", 16)
	button.pressed.connect(func():
		_note.text = ""
		action.call()
		_refresh())
	box.add_child(button)
	_buttons[id] = button


func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null:
		return
	if key.pressed and not key.echo and key.physical_keycode == KEY_F1:
		toggle()
	elif key.pressed and not key.echo and key.physical_keycode == KEY_F2:
		fly()
	elif not is_open:
		return
	elif key.pressed and event.is_action_pressed("ui_cancel"):
		close()
	# While the menu is open, no key may do something in the game behind it.
	get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	var player := _player()
	_badge.visible = player != null and player.is_flying
	if _badge.visible:
		_badge.find_children("*", "Label", true, false)[0].text = "Flying   Space up   Ctrl down   Shift fast   F2 stop"


func toggle() -> void:
	if is_open:
		close()
	elif not Settings.curtain.visible and not Pointer.is_borrowed():
		open()


func open() -> void:
	is_open = true
	var player := _player()
	_may_act = player != null and player.can_act
	if player:
		player.can_act = false
	Pointer.borrow(self)
	_note.text = ""
	_refresh()
	_sheet.show()


func close() -> void:
	if not is_open:
		return
	is_open = false
	_sheet.hide()
	var player := _player()
	if player and _may_act:
		player.can_act = true
	Pointer.give_back(self)


func fly() -> void:
	var player := _player()
	if player == null or not (player.can_act or is_open and _may_act):
		return
	if not player.is_flying:
		player.start_flying()
	elif not player.stop_flying():
		_say("You cannot land in here. Fly to an open spot first.")


func _say(line: String) -> void:
	_note.text = line
	_clicks.play("locked", -4.0)


func _wake() -> void:
	var owner_ := _job().extras.homeowner
	owner_.wake(_job().player.global_position)


## Ends whatever is going on, and starts this night right away.
func _go() -> void:
	var args := Modes.job_args(Houses.open()[_house], Modes.ALL.keys()[_mode])
	if _night > 0:
		args["twist"] = Night.TWISTS.keys()[_night - 1]
		args["round"] = maxi(2, args["round"]) # the first job is always a calm one
	_keep_progress()
	close()
	if _player() == null:
		Net.play_alone()
	Net.start_job(args)


func _give_money() -> void:
	_keep_progress()
	Career.money += PRESENT
	Career.save()
	_show_changes()


func _unlock() -> void:
	_keep_progress()
	Career.houses = Houses.open()
	for id in Career.houses:
		Career.stars[id] = 3
	for slot: String in Wardrobe.ITEMS:
		for id: String in Wardrobe.ITEMS[slot]:
			if not Career.owned.has(slot + "/" + id):
				Career.owned.append(slot + "/" + id)
	Career.skills = Skills.ALL.keys()
	Career.gear = Gear.ALL.keys()
	Career.burglars = Burglars.ALL.keys()
	for id in Career.levels:
		Career.levels[id] = Career.MAX_LEVEL
	Career.save()
	_show_changes()


## Back to the progress from before the first present.
func _undo() -> void:
	var path := Career._path()
	if not FileAccess.file_exists(path + KEPT):
		return
	Career.reset()
	if DirAccess.copy_absolute(path + KEPT, path) != OK:
		_say("That did not work. Your old progress is still kept.")
		return
	Career.load_save()
	DirAccess.remove_absolute(path + KEPT)
	_show_changes()


func _keep_progress() -> void:
	var path := Career._path()
	if FileAccess.file_exists(path + KEPT):
		return
	Career.save()
	DirAccess.copy_absolute(path, path + KEPT)


## Friends hear about new skills and tools. The street and the menu start again, so that every sign is right.
func _show_changes() -> void:
	Net.share_skills()
	Net.share_kit()
	if _job() != null:
		_note.text = "Done!"
		return
	if _player() == null:
		close()
		Settings.curtain.change_scene(Net.MENU)
	elif Net.is_host():
		close()
		Net.go_to_street()


func _refresh() -> void:
	var player := _player()
	var job := _job()
	var is_working: bool = job != null and job.phase == Job.Phase.WORK
	var is_boss: bool = Net.is_host()
	_label("fly", "Fly (F2): %s" % _on(player != null and player.is_flying), player != null and _may_act)
	_label("unseen", "Nobody notices the crew: %s" % _on(is_unseen), is_boss)
	_label("clock", "Clock stopped: %s" % _on(is_clock_stopped), is_boss)
	_label("wake", "Wake Grandpa up", is_boss and is_working and job.extras.homeowner.state == Homeowner.State.ASLEEP)
	_label("house", "House: %s" % Houses.ALL[Houses.open()[_house]]["name"], is_boss)
	_label("night", "Night: %s" % ("Surprise me" if _night == 0 else Night.TWISTS.values()[_night - 1]["name"]), is_boss)
	_label("mode", "Mode: %s" % Modes.ALL.values()[_mode]["name"], is_boss)
	_label("go", "Start this night", is_boss)
	_label("money", "Take $%d (you have $%d)" % [PRESENT, Career.money], true)
	_label("unlock", "Unlock everything", true)
	_label("undo", "Give me my real progress back", FileAccess.file_exists(Career._path() + KEPT))


func _label(id: String, text: String, is_on: bool) -> void:
	_buttons[id].text = text
	_buttons[id].disabled = not is_on


func _on(is_on: bool) -> String:
	return "ON" if is_on else "off"


func _player() -> Player:
	return get_tree().get_first_node_in_group("player") as Player


func _job() -> Job:
	return get_tree().get_first_node_in_group("job") as Job
