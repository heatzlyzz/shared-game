extends Node3D
## Where every night starts: walk around the roundabout and pick a house to un-burgle.

const DOOR_DISTANCE := 2.6
## The driver's door of the truck, for going to another town.
const TRUCK_SPOT := Vector3(2.5, 0, 18.6)
const TRUCK_DISTANCE := 2.4
const TRUCK := "truck"
const SHOP := "shop"
const SHOP_DISTANCE := 2.3
const FIRST_HOUSE := "cottage"
const BOARD := "board"

var sounds := SoundBox.new()

var _near := ""
var _signs := {}
var _locks := {}
var _facts := VBoxContainer.new()
var _title: Label
var _info: Label
var _stars := StarCount.new()
var _action := KeyHints.new(19)
var _money := MoneyTag.new(140.0)
var _prompt: PanelContainer
var _crew := Crew.new()
var _toys := StreetToys.new()
var _time := 0.0
## Shows somebody who is new where to go.
var _arrow := GuideArrow.new()
var _welcome := PanelContainer.new()
var _newcomer_time := 0.0
var _pause: PauseMenu
var _shop: ShopScreen
var _board: BoardScreen
## Picking a mode for a house, or null.
var _modes: ModeScreen
## The arrival movie is on: keys belong to it.
var _is_arriving := false

@onready var street: StreetSet = $StreetSet
@onready var player: Player = $Player


func _enter_tree() -> void:
	var town: String = Net.job_args.get("town", Career.town)
	$StreetSet.town = town if Towns.ALL.has(town) else "snooze"


func _ready() -> void:
	Pointer.play_with(Input.MOUSE_MODE_CAPTURED)
	add_child(sounds)
	var is_snowy := street.is_snowy()
	sounds.start_loop("mountain_wind" if is_snowy else "night_ambience", -14.0)
	sounds.start_loop("mitten_music" if is_snowy else ("harbor_music" if street.is_harbor() else "street_music"), -16.0)
	# Friends start next to each other.
	player.global_position += Vector3(-1.2 * Net.players.keys().find(Net.my_id()), 0, 0)
	player.stepped.connect(func(sneaking): sounds.play("snow_step" if is_snowy else "footstep_%d" % randi_range(1, 4), -24.0 if sneaking else -14.0, 0.08))
	_pause = PauseMenu.new(player)
	add_child(_pause)
	_pause.resumed.connect(func(): player.can_act = true)
	_crew.player = player
	_crew.sounds = sounds
	add_child(_crew)
	_toys.crew = _crew
	_toys.player = player
	_toys.sounds = sounds
	_toys.street = street
	add_child(_toys)
	if is_snowy:
		var balls := Snowballs.new()
		balls.player = player
		balls.crew = _crew
		balls.sounds = sounds
		balls.street = street
		balls.toys = _toys
		add_child(balls)
	for id in street.doors:
		_add_sign(id)
	add_child(JobBoard.new())
	_build_hud()
	_refresh()
	Net.roster_changed.connect(_refresh)
	Net.say_ready()
	if street.town == "mitten":
		Settings.win_trophy("peak")
	elif street.is_harbor() and not Career.trophies.has("harbor"):
		_is_arriving = true
		await Arrival.play(street, player, sounds)
		_is_arriving = false
		Settings.win_trophy("harbor")


func _process(delta: float) -> void:
	_time += delta
	for lock: Node3D in _locks.values():
		lock.rotation.y = _time * 1.2
		lock.position.y = 3.3 + sin(_time * 2.0) * 0.08
	_lead_newcomer(delta)
	var near := ""
	for id in street.doors:
		if player.global_position.distance_to(street.doors[id]) < DOOR_DISTANCE:
			near = id
	if near == "" and player.global_position.distance_to(TRUCK_SPOT) < TRUCK_DISTANCE:
		near = TRUCK
	if near == "" and player.global_position.distance_to(StreetSet.SHOP) < SHOP_DISTANCE:
		near = SHOP
	if near == "":
		near = _toys.near()
	if near == "" and player.global_position.distance_to(JobBoard.SPOT) < JobBoard.DISTANCE:
		near = BOARD
	if near != _near:
		_near = near
		_refresh()


## Before the first job an arrow shows the way. Before the second one a note says what there is to do.
func _lead_newcomer(delta: float) -> void:
	_newcomer_time += delta
	var is_first := Career.round_number == 1
	var spots: Array[Vector3] = []
	if is_first and _near != FIRST_HOUSE and street.doors.has(FIRST_HOUSE):
		spots.append(street.doors[FIRST_HOUSE] + Vector3.UP * 3.0)
	_arrow.lead(player.global_position, spots)
	_welcome.visible = _near == "" and _shop == null and not _pause.is_open and (is_first or Career.round_number == 2 and _newcomer_time < 14.0)


func _unhandled_input(event: InputEvent) -> void:
	if _is_arriving:
		return
	if event.is_action_pressed("ui_cancel"):
		_pause.toggle()
	elif event.is_action_pressed("finish") and not _pause.is_open and _shop == null and _board == null and _modes == null and _near != "":
		if _near == BOARD:
			read_board()
			return
		if _near == SHOP:
			open_shop()
			return
		if StreetToys.HINTS.has(_near):
			_toys.use(_near)
		elif _near == TRUCK:
			drive()
		else:
			use_door(_near)


## Everybody shops for themselves, while the others walk on.
func open_shop() -> void:
	sounds.play("door")
	player.can_act = false
	_shop = ShopScreen.new()
	_shop.bought.connect(func():
		player.change_clothes()
		_refresh())
	_shop.closed.connect(func():
		Pointer.give_back(_shop)
		_shop = null
		player.can_act = true
		_refresh())
	add_child(_shop)
	Pointer.borrow(_shop)


## The Long Night and the job of the day.
func read_board() -> void:
	player.can_act = false
	_board = BoardScreen.new()
	_board.closed.connect(func():
		Pointer.give_back(_board)
		_board = null
		player.can_act = true)
	add_child(_board)
	Pointer.borrow(_board)


## What kind of night will it be?
func pick_mode(house: String) -> void:
	player.can_act = false
	_modes = ModeScreen.new(house)
	_modes.closed.connect(func():
		Pointer.give_back(_modes)
		_modes = null
		player.can_act = true)
	add_child(_modes)
	Pointer.borrow(_modes)


## Takes everybody to the next town, once there are enough stars.
func drive() -> void:
	var next := Towns.after(street.town)
	if not Net.is_host():
		return
	if not Towns.is_open(next):
		sounds.play("locked")
		return
	sounds.play("truck_start")
	Career.town = next
	Career.save()
	Net.go_to_street()


## Goes in, or buys the house first if it is still locked.
func use_door(id: String) -> void:
	if not Net.is_host():
		return
	if Career.owns(id):
		if Career.round_number == 1: # the first job is always the normal one
			sounds.play("door")
			Net.go_to_job(id)
		else:
			pick_mode(id)
	elif Career.buy_house(id):
		sounds.play("unlock")
		var lock: Node3D = _locks[id]
		_locks.erase(id)
		var tween := create_tween()
		tween.tween_property(lock, "scale", Vector3.ONE * 1.7, 0.18)
		tween.tween_property(lock, "scale", Vector3.ONE * 0.01, 0.25)
		tween.tween_callback(lock.queue_free)
		_refresh()
	else:
		sounds.play("locked")


func _add_sign(id: String) -> void:
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = street.doors[id] + Vector3.UP * 2.75
	label.font_size = 44
	label.outline_size = 14
	label.pixel_size = 0.006
	add_child(label)
	_signs[id] = label
	if not Career.owns(id):
		var lock: Node3D = load("res://world/street/models/padlock.glb").instantiate()
		lock.position = street.doors[id]
		add_child(lock)
		_locks[id] = lock


func _refresh() -> void:
	for old in _facts.get_children():
		old.queue_free()
	var row := _chip_row()
	_money.set_money(Career.money)
	row.add_child(UiLook.chip("Job %d" % Career.round_number, UiLook.CREAM, 18))
	row.add_child(UiLook.chip(Towns.ALL[street.town]["name"], UiLook.SKY, 18))
	row.add_child(UiLook.chip("%d of %d stars here" % [Towns.stars(street.town), Towns.houses(street.town).size() * 3], UiLook.PINK, 18))
	if Net.is_online:
		var friends := _chip_row()
		var title := UiLook.ink_label("Crew", 16)
		friends.add_child(title)
		for id in Net.players:
			friends.add_child(UiLook.chip(Net.players[id]["name"], UiLook.MINT if id == Net.my_id() else UiLook.SKY, 16))
		if Net.is_host() and Net.players.size() < Net.MAX_PLAYERS and not Net.local_addresses().is_empty():
			var join := UiLook.ink_label("", 15, UiLook.INK, false)
			join.text = "Friends can join at  %s" % ("your address (hidden for the stream)" if Career.hides_address else "  or  ".join(Net.local_addresses()))
			_facts.add_child(join)
	for id in _signs:
		var is_open: bool = Career.owns(id)
		_signs[id].text = Houses.ALL[id]["name"] if is_open else "%s\n$%d" % [Houses.ALL[id]["name"], Houses.ALL[id]["cost"]]
		_signs[id].modulate = Color(1, 0.95, 0.8) if is_open else Color(1, 0.8, 0.35)
	_prompt.visible = _near != ""
	if _near == "":
		return
	if StreetToys.HINTS.has(_near):
		var hint: Array = StreetToys.HINTS[_near]
		_title.text = hint[0]
		_info.text = hint[1]
		_stars.visible = false
		_action.text = hint[2]
		return
	if _near == TRUCK:
		_describe_truck()
		return
	if _near == BOARD:
		_title.text = "The job board"
		_info.text = "The Long Night, and the job of the day. No house keys needed."
		_stars.visible = false
		_action.text = "[E] read the board"
		return
	if _near == SHOP:
		_title.text = "The Crooked Crowbar"
		_info.text = "Ladders, gadgets and burglars. Fairly priced, mostly ours."
		_stars.visible = false
		_action.text = "[E] go shopping"
		return
	var house: Dictionary = Houses.ALL[_near]
	_title.text = house["name"]
	_stars.earned = Career.stars.get(_near, 0)
	_stars.visible = Career.owns(_near)
	_stars.queue_redraw()
	var action := "[E] sneak in"
	if not Net.is_host():
		action = "The host picks the house. Meet them here!"
	elif not Career.owns(_near):
		var missing: int = house["cost"] - Career.money
		action = "[E] unlock for $%d" % house["cost"] if missing <= 0 else "Locked: $%d. You need $%d more." % [house["cost"], missing]
	_info.text = house["info"]
	_action.text = action


func _describe_truck() -> void:
	var next := Towns.after(street.town)
	var town: Dictionary = Towns.ALL[next]
	_title.text = "Next stop: %s" % town["name"]
	_info.text = town["info"]
	_stars.visible = false
	if not Towns.is_open(next):
		_action.text = "The road opens with %d stars. You have %d." % [town["stars"], Career.star_count()]
	else:
		_action.text = "[E] drive there" if Net.is_host() else "The host drives. Meet them here!"


func _chip_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	_facts.add_child(row)
	return row


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	add_child(_arrow)
	_arrow.scale = Vector3.ONE * 3.0
	var note := UiLook.paper("note")
	note.tape = ["tl", "tr"]
	note.content_margin_left = 32
	note.content_margin_right = 32
	_welcome.add_theme_stylebox_override("panel", note)
	_welcome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_welcome.hide()
	var letter := KeyHints.new(18)
	letter.on_paper = true
	letter.text = "[WASD] Walk to Grandpa Gus's door, under the red arrow. He wants his things back!" if Career.round_number == 1 else "Nice work! Go back to Gus for more stars, or spend your money in the burglar shop."
	_welcome.add_child(letter)
	hud.add_child(_welcome)
	_welcome.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_welcome.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_welcome.offset_top = 92
	var top := PanelContainer.new()
	top.position = Vector2(20, 16)
	hud.add_child(top)
	var board := UiLook.paper("note")
	board.tape = ["tr"]
	board.content_margin_top = 10
	board.content_margin_bottom = 10
	top.add_theme_stylebox_override("panel", board)
	hud.add_child(_money)
	_money.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_money.position += Vector2(-22, 16)
	top.add_child(_facts)
	_facts.add_theme_constant_override("separation", 7)
	var help := KeyHints.new(16)
	help.text = "[WASD] walk [Shift] sneak " + ("[Click] make a snowball, throw it " if street.is_snowy() else "") + "[G] funny moves [E] use a door, the shop or the truck [Esc] pause"
	hud.add_child(help)
	help.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE, 14)
	_prompt = PanelContainer.new()
	var sign_board := UiLook.paper("note")
	sign_board.tape = ["tl", "tr"]
	sign_board.content_margin_left = 36
	sign_board.content_margin_right = 36
	sign_board.content_margin_top = 12
	sign_board.content_margin_bottom = 14
	_prompt.add_theme_stylebox_override("panel", sign_board)
	_action.on_paper = true
	hud.add_child(_prompt)
	_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_prompt.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_prompt.offset_top = -64
	_prompt.offset_bottom = -64
	var box := VBoxContainer.new()
	_prompt.add_child(box)
	_title = UiLook.label(27, UiLook.RUST)
	_info = UiLook.label(16, UiLook.INK, false)
	for words: Label in [_title, _info]:
		words.add_theme_constant_override("outline_size", 0)
	for part: Control in [_title, _stars, _info, _action]:
		box.add_child(part)
