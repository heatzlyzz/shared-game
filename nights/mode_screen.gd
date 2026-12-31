class_name ModeScreen
extends CanvasLayer
## At the door of a house: what kind of night will it be? The host picks one of the cards.

signal closed

const STAGE := Vector2(1152, 648)
const COLUMNS := 5
const FIRST := Vector2(24, 78)
const STEP := Vector2(222, 240)

var house_id := "cottage"

var _stage := Control.new()
var _sounds := SoundBox.new()
var _cards: Array[ModeCard] = []
var _picked := 0
var _about: Label
var _best: Label
var _start: Button
var _is_leaving := false


func _init(house := "cottage") -> void:
	house_id = house
	layer = 6
	add_to_group("covers_toasts")
	var wall := ColorRect.new()
	wall.color = Color("b98a58")
	add_child(wall)
	wall.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wall.draw.connect(_draw_cork.bind(wall))
	_stage.size = STAGE
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	_add_title()
	var crew := Net.players.size()
	for id: String in Modes.ALL:
		var i := _cards.size()
		var card := ModeCard.new(id, not Modes.can_play(id, crew))
		var row := floori(i / float(COLUMNS))
		# The last row is shorter, and hangs in the middle.
		var missing := maxi(0, COLUMNS * (row + 1) - Modes.ALL.size())
		card.position = FIRST + STEP * Vector2(i % COLUMNS + missing / 2.0, row)
		card.rotation = 0.012 * sin(i * 2.3 + 0.7)
		card.pressed.connect(func():
			if _picked == i and not card.is_locked:
				start()
			else:
				pick(i))
		UiLook.make_lively(card)
		_stage.add_child(card)
		_cards.append(card)
	_add_foot()
	var last := Modes.ALL.keys().find(Modes.last())
	pick(last if not _cards[last].is_locked else 0, true)


func _ready() -> void:
	add_child(_sounds)
	get_viewport().size_changed.connect(_fit)
	Net.roster_changed.connect(close) # a card may be locked or open now
	_fit()
	_stage.modulate.a = 0.0
	create_tween().tween_property(_stage, "modulate:a", 1.0, 0.18)
	_sounds.play("rustle", -4.0)


func _fit() -> void:
	_stage.position = (get_viewport().get_visible_rect().size - STAGE) / 2.0


func _unhandled_input(event: InputEvent) -> void:
	var step := 0
	if event.is_action_pressed("ui_cancel"):
		close()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("finish"):
		start()
	elif event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		step = -1
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		step = 1
	elif event.is_action_pressed("move_forward") or event.is_action_pressed("move_back") or event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down"):
		step = COLUMNS
	else:
		return
	if step != 0:
		var goal := _picked + step
		if step == COLUMNS: # up and down go to the other row, right below
			goal = mini(_picked + COLUMNS, _cards.size() - 1) if _picked < COLUMNS else _picked - COLUMNS
		pick(posmod(goal, _cards.size()))
	if is_inside_tree():
		get_viewport().set_input_as_handled()


func pick(index: int, is_silent := false) -> void:
	_picked = index
	for i in _cards.size():
		_cards[i].is_picked = i == index
	var card := _cards[index]
	var info: Dictionary = Modes.ALL[card.mode]
	_about.text = info["about"]
	var best := Modes.best(card.mode)
	_best.text = "Your best night: $%d" % best if best > 0 else ""
	_start.disabled = card.is_locked
	_start.text = "Needs a friend" if card.is_locked else "Start"
	if not is_silent:
		_sounds.play("locked" if card.is_locked else "button", -4.0)


func start() -> void:
	var mode := _cards[_picked].mode
	if _is_leaving or not Net.is_host() or _cards[_picked].is_locked:
		return
	_is_leaving = true
	Modes.remember(mode)
	_sounds.play("door" if not mode in ["long", "daily"] else "truck_start")
	match mode:
		"long":
			Net.start_job(LongNight.job_args(LongNight.fresh(randi())))
		"daily":
			Net.start_job(JobOfTheDay.job_args(JobOfTheDay.today()))
		_:
			Net.go_to_job(house_id, mode)


func close() -> void:
	if _is_leaving:
		return
	_is_leaving = true
	closed.emit()
	queue_free()


func _add_title() -> void:
	var strip := PanelContainer.new()
	strip.add_theme_stylebox_override("panel", UiLook.sign_paper())
	strip.position = Vector2(30, 12)
	strip.size = Vector2(1092, 50)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(strip)
	var title := UiLook.ink_label("What kind of night at %s?" % Houses.ALL[house_id]["name"], 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	strip.add_child(title)


func _add_foot() -> void:
	var note := Panel.new()
	note.add_theme_stylebox_override("panel", UiLook.paper("note"))
	note.position = Vector2(30, 562)
	note.size = Vector2(690, 76)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(note)
	_about = UiLook.ink_label("", 16, UiLook.INK, false)
	_about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_about.position = Vector2(18, 6)
	_about.custom_minimum_size.x = 654
	_about.size = Vector2(654, 46)
	note.add_child(_about)
	_best = UiLook.ink_label("", 15, UiLook.LEAF)
	_best.position = Vector2(18, 51)
	_best.size = Vector2(654, 20)
	note.add_child(_best)
	_start = _button("Start", "Gold", Rect2(736, 566, 230, 66))
	_start.add_theme_font_size_override("font_size", 26)
	_start.pressed.connect(start)
	_button("Not now", "SmallTab", Rect2(982, 578, 140, 42)).pressed.connect(close)


func _button(words: String, style: String, place: Rect2) -> Button:
	var button := Button.new()
	button.name = words.replace(" ", "")
	button.text = words
	button.theme_type_variation = style
	button.position = place.position
	button.size = place.size
	button.focus_mode = Control.FOCUS_NONE
	UiLook.make_lively(button)
	_stage.add_child(button)
	return button


## Cork with crumbs, and a wooden frame.
func _draw_cork(on: Control) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 7
	for i in 700:
		var at := Vector2(random.randf() * on.size.x, random.randf() * on.size.y)
		on.draw_circle(at, random.randf_range(1.0, 3.2), Color("8a5f36", random.randf_range(0.15, 0.5)) if i % 3 else Color("e0b47c", 0.5), true, -1.0, true)
	on.draw_rect(Rect2(Vector2.ZERO, on.size), Color("6b4128"), false, 18.0)
	on.draw_rect(Rect2(Vector2.ZERO, on.size).grow(-9.0), Color("3f2712"), false, 3.0)
