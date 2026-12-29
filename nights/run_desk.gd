class_name RunDesk
extends NightPage
## Between two houses of a Long Night: how this one went, what comes next, and what to take along.

## Somebody wants this along.
signal picked(perk: String)
## Off to the last page.
signal done

const PHOTO := Vector2(238, 134)
const FIRST_STAMP := 0.5
const STAMP_SECONDS := 0.2
const TAKE_SECONDS := 1.1

var _run := {}
var _strikes := Control.new()
var _newest := 0.0
var _cards := {}


func fill(run: Dictionary, results: Array, before: Texture2D, after: Texture2D) -> void:
	_run = run
	var number: int = run["number"]
	var stop: Dictionary = run["stops"][-1]
	var is_over := LongNight.is_over(run)
	_sticker = "The Long Night: house %d of %d" % [number, LongNight.HOUSES]
	_words(Houses.ALL[stop["house"]]["name"], 26, Rect2(36, 44, 520, 36), UiLook.BLOOD if stop["strike"] else UiLook.INK)
	_photo("Before", before, PHOTO, Vector2(34, 92), -1.6, "clip")
	_photo("After you", after, PHOTO, Vector2(296, 97), 1.4, "tape")
	var list := UiLook.paper("note")
	list.tape = ["top"]
	list.lines = 23.0
	list.lines_from = 32.0
	list.shadow = 7.0
	_sheet(Rect2(572, 56, 284, 238), list)
	var end := _add_results(results, Rect2(588, 66, 256, 170), 23.0 if results.size() > 6 else 26.0, FIRST_STAMP, STAMP_SECONDS)
	var earned := _words("+ $%d" % stop["pay"], 23, Rect2(588, 258, 252, 32), UiLook.LEAF if stop["pay"] > 0 else UiLook.FADED, true, HORIZONTAL_ALIGNMENT_RIGHT)
	_appear(earned, end)
	var verdict := InkStamp.new(("CAUGHT" if stop["caught"] else "THEY NOTICED") if stop["strike"] else "NOBODY KNOWS", UiLook.BLOOD if stop["strike"] else UiLook.LEAF, 24, -0.08)
	verdict.position = Vector2(292, 262) - verdict.size / 2.0
	_stage.add_child(verdict)
	_slam(verdict, end + 0.15, -3.0)
	_add_purse(run, stop["strike"], end + 0.45)
	if is_over:
		_add_goodbye(run)
	else:
		_add_next(run)
	_add_menu_button(Rect2(972, 600, 150, 36))


## Money and strikes of the whole night.
func _add_purse(run: Dictionary, is_new_strike: bool, after: float) -> void:
	var look := UiLook.paper("tag")
	_sheet(Rect2(874, 56, 248, 238), look)
	_words("Tonight", 16, Rect2(892, 66, 212, 24))
	_words("$%d" % run["money"], 36, Rect2(892, 88, 212, 46), UiLook.LEAF)
	_words("Paid out at the end", 14, Rect2(892, 132, 212, 20), UiLook.INK, false)
	_words("Strikes", 16, Rect2(892, 166, 212, 24))
	_strikes.position = Vector2(893, 194)
	_strikes.size = Vector2(212, 56)
	_strikes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_newest = 0.0 if is_new_strike else 1.0
	_strikes.draw.connect(func(): NightPage.draw_strikes(_strikes, Vector2.ZERO, run["strikes"], 48.0, _newest))
	_stage.add_child(_strikes)
	_words("Three, and it is over", 14, Rect2(892, 252, 212, 20), UiLook.INK, false)
	if is_new_strike:
		var tween := create_tween()
		tween.tween_interval(after)
		tween.tween_callback(func(): sounds.play("wrong", -4.0))
		tween.tween_method(func(far: float):
			_newest = far
			_strikes.queue_redraw(), 0.0, 1.0, 0.25)


func _add_next(run: Dictionary) -> void:
	var next := run.duplicate(true)
	next["number"] += 1
	var twists := LongNight.twists_of(next).map(func(id): return Night.TWISTS[id]["name"])
	var look := UiLook.cardboard("Button", "normal")
	_sheet(Rect2(34, 306, 1088, 62), look)
	_words("Next: %s" % Houses.ALL[LongNight.house_of(next)]["name"], 20, Rect2(54, 308, 420, 30))
	_words("Bring back %d things" % LongNight.items_of(next), 15, Rect2(54, 334, 420, 24), UiLook.INK, false)
	_words(" + ".join(twists), 18, Rect2(480, 308, 622, 30), UiLook.BLOOD, true, HORIZONTAL_ALIGNMENT_RIGHT)
	_words("%s is %s" % [Houses.ALL[LongNight.house_of(next)]["grandpa"], ["awake for once and in a good mood", "a bit grumpy", "grumpy", "quite grumpy", "very grumpy", "very, very grumpy", "allergic to burglars"][clampi(next["number"] - 1, 0, 6)]], 15, Rect2(480, 334, 622, 24), UiLook.INK, false, HORIZONTAL_ALIGNMENT_RIGHT)
	var offers := LongNight.offers(run)
	for i in offers.size():
		var card := PerkCard.new(offers[i], [-0.012, 0.007, -0.006][i])
		card.position = Vector2(36 + i * 364, 382)
		card.pressed.connect(func():
			sounds.play("button", -4.0)
			picked.emit(card.perk))
		_stage.add_child(card)
		_cards[card.perk] = card
	_words("Take one thing along for the rest of the night." if Net.is_host() else "Point at what you would like. The host decides.", 18, Rect2(40, 602, 900, 32), UiLook.INK)
	_add_bag(run)


## What the crew already has with it.
func _add_bag(run: Dictionary) -> void:
	for i in run["perks"].size():
		var picture := PerkPicture.new(run["perks"][i], 30.0)
		picture.position = Vector2(560 + i * 38, 603)
		picture.mouse_filter = Control.MOUSE_FILTER_PASS
		picture.tooltip_text = Perks.ALL[run["perks"][i]]["name"]
		_stage.add_child(picture)


func _add_goodbye(run: Dictionary) -> void:
	var is_out: bool = run["strikes"] >= LongNight.STRIKES
	_words("Strike three!" if is_out else "Good morning!", 52, Rect2(40, 344, 1072, 74), UiLook.BLOOD if is_out else UiLook.LEAF, true, HORIZONTAL_ALIGNMENT_CENTER)
	_words("The whole street is awake. Time to go home." if is_out else "The sun is up, and nobody has a clue. The whole street, in one night!", 20, Rect2(40, 420, 1072, 34), UiLook.INK, false, HORIZONTAL_ALIGNMENT_CENTER)
	var next := _button("Last", "So, how was the night?", "Gold", Rect2(386, 482, 380, 68))
	next.add_theme_font_size_override("font_size", 24)
	next.pressed.connect(func(): done.emit())


func show_wish(perk: String, who: int) -> void:
	var friend: String = Net.players.get(who, {"name": "Friend"})["name"]
	for id: String in _cards:
		_cards[id].wishes.erase(friend)
		_cards[id].queue_redraw()
	if _cards.has(perk):
		_cards[perk].wish(friend)
		sounds.play("pick_up", -8.0)


func take(perk: String) -> void:
	for id: String in _cards:
		_cards[id].mouse_filter = Control.MOUSE_FILTER_IGNORE
		if id != perk:
			create_tween().tween_property(_cards[id], "modulate:a", 0.35, 0.2)
	if _cards.has(perk):
		_cards[perk].take()
		sounds.play("upgrade", -3.0)
