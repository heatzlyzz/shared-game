class_name RunPage
extends NightPage
## The last page of a Long Night, made for a screenshot: how far the crew came, what was funny, and what to call them now.

signal again_pressed
signal street_pressed

const PHOTO := Vector2(318, 186)


## "ending" is what LongNight.settle() returned.
func fill(run: Dictionary, ending: Dictionary) -> void:
	var score := LongNight.score(run)
	var is_out: bool = run["strikes"] >= LongNight.STRIKES
	_sticker = "The Long Night, %s" % JobOfTheDay.nice(JobOfTheDay.today())
	var people := Net.players.values()
	var view := CrewPhoto.new(PHOTO, people.map(func(info): return info["look"]), not is_out)
	add_child(view)
	_photo(" & ".join(people.map(func(info): return info["name"])).left(34), view.get_texture(), PHOTO, Vector2(38, 56), -1.4, "tape")
	pictures.clear() # nothing to look for in there

	var paper := UiLook.paper("sheet")
	paper.lines = 0.0
	_sheet(Rect2(406, 52, 712, 142), paper)
	_words("From now on, this crew is known as" if people.size() > 1 else "From now on, this burglar is known as", 16, Rect2(430, 62, 664, 24), UiLook.INK, false, HORIZONTAL_ALIGNMENT_CENTER)
	var rank := LongNight.rank(run)
	var title := _words(rank[0], 42, Rect2(420, 84, 684, 58), UiLook.RUST, true, HORIZONTAL_ALIGNMENT_CENTER)
	_words(rank[1], 18, Rect2(430, 148, 664, 28), UiLook.INK, false, HORIZONTAL_ALIGNMENT_CENTER)
	title.modulate.a = 0.0
	create_tween().tween_callback(func():
		title.modulate.a = 1.0
		UiLook.pop(title, 0.4)
		sounds.play("perfect" if not is_out else "close", -3.0)).set_delay(0.5)

	_fact(Rect2(406, 208, 226, 84), "Houses", "%d of %d" % [score, LongNight.HOUSES], UiLook.INK)
	_fact(Rect2(649, 208, 226, 84), "Money", "$%d" % run["money"], UiLook.LEAF)
	_fact(Rect2(892, 208, 226, 84), "Strikes", "", UiLook.BLOOD)
	var strikes := Control.new()
	strikes.position = Vector2(942, 242)
	strikes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strikes.draw.connect(func(): NightPage.draw_strikes(strikes, Vector2.ZERO, run["strikes"], 36.0))
	_stage.add_child(strikes)

	_add_route(run)
	_add_moments(run)
	_add_best(ending, 1.2)
	if Net.is_host():
		var again := _button("Again", "One more night", "Gold", Rect2(406, 576, 296, 56))
		again.add_theme_font_size_override("font_size", 24)
		again.pressed.connect(func(): again_pressed.emit())
		_button("Next", "Back to the street", "", Rect2(716, 576, 236, 56)).pressed.connect(func(): street_pressed.emit())
	else:
		_wait_note("The host decides: one more night?", Rect2(406, 576, 546, 54))
	_add_menu_button(Rect2(966, 584, 152, 44))


func _fact(at: Rect2, name_of: String, value: String, color: Color) -> void:
	_sheet(at, UiLook.paper("note"))
	_words(name_of, 15, Rect2(at.position + Vector2(14, 6), Vector2(at.size.x - 28, 22)), UiLook.FADED, true, HORIZONTAL_ALIGNMENT_CENTER)
	_words(value, 34, Rect2(at.position + Vector2(10, 28), Vector2(at.size.x - 20, 48)), color, true, HORIZONTAL_ALIGNMENT_CENTER)


## Every house of the night, and how it went.
func _add_route(run: Dictionary) -> void:
	var look := UiLook.paper("pad")
	look.lines = 0.0
	_sheet(Rect2(36, 312, 350, 322), look)
	_words("The route", 19, Rect2(56, 334, 200, 28), UiLook.RUST)
	for i in LongNight.HOUSES:
		var y := 366.0 + i * 32.0
		var is_done: bool = i < run["stops"].size()
		var line := _words("%d. %s" % [i + 1, Houses.ALL[run["order"][i]]["name"] if is_done else "?"], 16, Rect2(56, y, 236, 30), UiLook.INK if is_done else Color(UiLook.FADED, 0.6), false)
		line.add_theme_font_override("font", UiLook.handwriting())
		line.clip_text = true
		if is_done:
			var stop: Dictionary = run["stops"][i]
			var stamp := InkStamp.new("CAUGHT" if stop["caught"] else ("OOPS" if stop["strike"] else "$%d" % stop["pay"]), UiLook.BLOOD if stop["strike"] else UiLook.LEAF, 14, 0.05 * sin(i * 2.3))
			stamp.position = Vector2(334, y + 15) - stamp.size / 2.0
			_stage.add_child(stamp)
			_slam(stamp, 0.9 + i * 0.12, -10.0)


func _add_moments(run: Dictionary) -> void:
	var look := UiLook.paper("note")
	look.tape = ["tl", "tr"]
	look.behind = [Color("efe0c0")]
	_sheet(Rect2(406, 308, 712, 204), look)
	_words("What nobody will ever know", 19, Rect2(430, 316, 660, 28), UiLook.RUST)
	var moments := LongNight.best_moments(run)
	if moments.is_empty():
		moments = ["Nothing. Nothing funny happened at all. That is what we will tell them."]
	for i in moments.size():
		var line := _story("- " + moments[i], 16, Rect2(430, 346 + i * 40, 664, 40), Color("22357e"))
		line.add_theme_font_override("font", UiLook.handwriting())
		line.add_theme_constant_override("line_spacing", -9)
		line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_appear(line, 1.3 + i * 0.45)


func _add_best(ending: Dictionary, after: float) -> void:
	var best: Dictionary = ending["best"]
	var words := "Your first Long Night. Now there is something to beat!"
	if not best.is_empty():
		words = ("The best night was" if ending["is_record"] else "Best night so far:") + "  %d houses, $%d, %s" % [best["houses"], best["money"], best["rank"]]
	_words(words, 17, Rect2(412, 524, 706, 40), UiLook.INK)
	if ending["is_record"]:
		var stamp := InkStamp.new("NEW RECORD", UiLook.LEAF, 26, -0.1)
		stamp.position = Vector2(1030, 536) - stamp.size / 2.0
		_stage.add_child(stamp)
		_slam(stamp, after, -2.0)
