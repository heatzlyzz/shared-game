class_name BoardScreen
extends CanvasLayer
## Reading the board in the street: two posters, and a button on each. Everybody can read, the host decides.

signal closed

const STAGE := Vector2(1152, 648)
const NIGHT_PAPER := Rect2(40, 34, 526, 562)
const DAY_PAPER := Rect2(590, 44, 522, 552)
const RULES := ["8 houses in a row, no going home.", "Every house is harder and stranger.", "Take one odd thing along each time.", "3 strikes and the night is over."]

var _stage := Control.new()
var _sounds := SoundBox.new()
var _is_leaving := false


func _init() -> void:
	layer = 6
	add_to_group("covers_toasts")
	var shade := ColorRect.new()
	shade.color = Color("4a2f1c")
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.draw.connect(_draw_planks.bind(shade))
	_stage.size = STAGE
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	_add_night()
	_add_day()
	var back := _button("Close", "Walk on", "SmallTab", Rect2(491, 603, 170, 38))
	back.pressed.connect(close)


func _ready() -> void:
	add_child(_sounds)
	get_viewport().size_changed.connect(_fit)
	_fit()
	_stage.modulate.a = 0.0
	create_tween().tween_property(_stage, "modulate:a", 1.0, 0.18)
	_sounds.play("rustle", -4.0)


func _fit() -> void:
	_stage.position = (get_viewport().get_visible_rect().size - STAGE) / 2.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	if _is_leaving:
		return
	closed.emit()
	queue_free()


func _start(args: Dictionary) -> void:
	if _is_leaving or not Net.is_host():
		return
	_is_leaving = true
	_sounds.play("truck_start")
	Net.start_job(args)


func _add_night() -> void:
	var look := CutPaper.make(Color("22285c"))
	look.edge = UiLook.SUN
	look.edge_width = 3.0
	look.shadow = 12.0
	look.pins = ["tl", "tr"]
	var poster := _panel(NIGHT_PAPER, look, -0.008)
	poster.draw.connect(_draw_night.bind(poster))
	_label("The Long Night", 46, Rect2(20, 26, 486, 62), UiLook.SUN, true, poster)
	_label("One truck. No breaks. No plan.", 18, Rect2(20, 86, 486, 28), UiLook.CREAM, false, poster)
	for i in RULES.size():
		_label(RULES[i], 18, Rect2(20, 288 + i * 30, 486, 30), UiLook.CREAM, false, poster)
	var best: Dictionary = Career.records.get("long_night", {})
	var words := "Nobody has ever made it to the morning. Yet."
	if not best.is_empty():
		words = "Your best:  %d houses,  $%d\n%s" % [best["houses"], best["money"], best["rank"]]
	_label(words, 19, Rect2(20, 418, 486, 56), UiLook.MINT, true, poster)
	if Net.is_host():
		var go := _button("LongNight", "Start the night", "Gold", Rect2(123, 484, 280, 58), poster)
		go.add_theme_font_size_override("font_size", 24)
		go.pressed.connect(func(): _start(LongNight.job_args(LongNight.fresh(randi()))))
	else:
		_label("The host starts the night.", 18, Rect2(20, 498, 486, 30), UiLook.SUN, true, poster)


func _add_day() -> void:
	var day := JobOfTheDay.today()
	var plan := JobOfTheDay.plan(day)
	var house: Dictionary = Houses.ALL[plan["house"]]
	var record := JobOfTheDay.record()
	var is_open := JobOfTheDay.is_open(day)
	var look := CutPaper.make(UiLook.PAPER)
	look.edge = Color("8a6a3c")
	look.shadow = 12.0
	look.pins = ["top"]
	look.stain = Vector2(0.86, 0.78)
	var poster := _panel(DAY_PAPER, look, 0.009)
	_label("Job of the day", 40, Rect2(20, 24, 482, 54), UiLook.RUST, true, poster)
	_label("%s. The same job for every burglar in the world." % JobOfTheDay.nice(day), 16, Rect2(20, 76, 482, 26), UiLook.INK, false, poster)
	_label(house["name"], 30, Rect2(20, 116, 482, 42), UiLook.INK, true, poster)
	_label("%d things, %d rooms" % [plan["items"], plan["rooms"]], 18, Rect2(20, 158, 482, 28), UiLook.INK, false, poster)
	_label(" + ".join(plan["twists"].map(func(id): return Night.TWISTS[id]["name"])), 20, Rect2(20, 188, 482, 32), UiLook.PLUM, true, poster)
	if house.has("quirk"):
		_label(house["quirk"], 16, Rect2(40, 222, 442, 46), UiLook.INK, false, poster)
	_label("One try. It counts from the first step,\neven if you run away." if is_open else "Today's try:  %d points" % record["score"], 19, Rect2(20, 282, 482, 56), UiLook.BLOOD if is_open else UiLook.LEAF, true, poster)
	_label("After that you can practice as often as you like." if is_open else "You can still practice. A new job comes at midnight.", 16, Rect2(20, 340, 482, 26), UiLook.INK, false, poster)
	if not record.is_empty():
		_label("Best ever:  %d points, on %s" % [record["best"], JobOfTheDay.nice(record["best_day"])] if record["best_day"] != "" else "No points yet. It can only get better.", 17, Rect2(20, 382, 482, 28), UiLook.INK, true, poster)
		var streak := JobOfTheDay.streak(day)
		if streak > 0:
			_label("%d %s in a row" % [streak, "day" if streak == 1 else "days"], 17, Rect2(20, 410, 482, 28), UiLook.INK, true, poster)
	if Net.is_host():
		var go := _button("Daily", "Take the job" if is_open else "Practice", "Gold" if is_open else "", Rect2(121, 474, 280, 58), poster)
		go.add_theme_font_size_override("font_size", 24)
		go.pressed.connect(func(): _start(JobOfTheDay.job_args(day)))
	else:
		_label("The host takes the job.", 18, Rect2(20, 488, 482, 30), UiLook.RUST, true, poster)


func _panel(place: Rect2, look: CutPaper, turn: float) -> Panel:
	var made := Panel.new()
	made.add_theme_stylebox_override("panel", look)
	made.position = place.position
	made.size = place.size
	made.pivot_offset = place.size / 2.0
	made.rotation = turn
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(made)
	return made


func _label(text: String, font_size: int, place: Rect2, color: Color, fat: bool, on: Control) -> void:
	var made := UiLook.ink_label(text, font_size, color, fat)
	made.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	made.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	made.position = place.position
	made.custom_minimum_size.x = place.size.x
	made.size = place.size
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	on.add_child(made)


func _button(what: String, words: String, style: String, place: Rect2, on: Control = _stage) -> Button:
	var button := Button.new()
	button.name = what
	button.text = words
	button.theme_type_variation = style
	button.position = place.position
	button.size = place.size
	button.focus_mode = Control.FOCUS_NONE
	UiLook.make_lively(button)
	on.add_child(button)
	return button


## The old boards behind the posters.
func _draw_planks(on: Control) -> void:
	var y := 0.0
	var i := 0
	while y < on.size.y:
		on.draw_rect(Rect2(0, y, on.size.x, 80), Color("a9794a").darkened(0.06 * (i % 3)))
		for line in 4:
			var at := y + 14.0 + line * 17.0
			on.draw_line(Vector2(0, at), Vector2(on.size.x, at + 5.0 * sin(i * 2.0 + line)), Color("7d5530", 0.35), 1.6, true)
		on.draw_line(Vector2(0, y + 79), Vector2(on.size.x, y + 79), Color("3f2712"), 4.0)
		y += 81.0
		i += 1


## A street full of dark houses, one lamp after the other, and a truck that has to pass them all.
func _draw_night(on: Control) -> void:
	on.draw_circle(Vector2(438, 156), 25.0, Color("fff2c2"), true, -1.0, true)
	on.draw_circle(Vector2(427, 149), 21.0, Color("22285c"), true, -1.0, true)
	for at: Vector2 in [Vector2(60, 138), Vector2(130, 124), Vector2(212, 150), Vector2(300, 128), Vector2(368, 142), Vector2(484, 128)]:
		StarRow.star(on, at, 5.0, UiLook.CREAM)
	for i in LongNight.HOUSES:
		var x := 30.0 + i * 59.0
		var tall := 42.0 + 14.0 * absf(sin(i * 1.9 + 0.6))
		var paint := Color("3c4690").lerp(Color("5a3a7a"), i / 7.0)
		on.draw_rect(Rect2(x, 256 - tall, 46, tall), paint)
		on.draw_colored_polygon(PackedVector2Array([Vector2(x - 6, 256 - tall), Vector2(x + 23, 232 - tall), Vector2(x + 52, 256 - tall)]), paint.darkened(0.35))
		on.draw_rect(Rect2(x + 9, 266 - tall, 11, 12), UiLook.SUN if i % 3 == 1 else Color("171c42"))
		on.draw_rect(Rect2(x + 26, 266 - tall, 11, 12), Color("171c42"))
	on.draw_rect(Rect2(14, 256, on.size.x - 28, 20), Color("151936"))
	for i in 13:
		on.draw_rect(Rect2(28 + i * 38, 265, 20, 2.5), Color(UiLook.CREAM, 0.6))
	on.draw_rect(Rect2(66, 232, 42, 28), UiLook.CREAM)
	on.draw_rect(Rect2(108, 242, 18, 18), UiLook.CORAL)
	on.draw_rect(Rect2(112, 245, 10, 7), UiLook.SKY)
	for x: float in [78.0, 114.0]:
		on.draw_circle(Vector2(x, 261), 6.0, UiLook.INK, true, -1.0, true)
	on.draw_colored_polygon(PackedVector2Array([Vector2(127, 252), Vector2(196, 243), Vector2(196, 268)]), Color(UiLook.SUN, 0.35))
