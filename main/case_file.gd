class_name CaseFile
extends Control
## The end of a night: an open case file on the table. Photos of before and after, a list that gets stamped one thing after
## the other, stars, pay, experience, things to spend it on, and one big button to go on.

signal next_pressed
signal menu_pressed
signal skills_pressed
signal bought
signal leveled

const STAGE := Vector2(1152, 648)
const PHOTO := Vector2(322, 181)
const FIRST_STAMP := 0.7
const STAMP_SECONDS := 0.3
const FOLDER := Color("dcb273")
## What the owner says when there is nothing to complain about.
const HAPPY := ["I slept wonderfully. And somebody dusted!", "Everything is where it belongs. Suspicious.", "What a boring night. My favorite kind."]
const AWAKE := "I heard something. It was probably me."
const RUDE := "There was somebody in my house! With MY things!"

## Both photos, for the magnifying glass.
var pictures: Array[TextureRect] = []
var sounds := SoundBox.new()
## What tonight's dare paid. It is part of the pay.
var dare := 0
## What the doctor took for falling down. It is already off the pay.
var doctor := 0

var _stage := Control.new()
var _front := Control.new()
var _cards := {}
var _purse := MoneyTag.new(150.0)
var _total := UiLook.ink_label("", 29, UiLook.LEAF)
var _skills := Button.new()
var _title := ""
var _job := ""
var _is_flawless := false
var _time := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(Desk.new())
	_stage.size = STAGE
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.draw.connect(_draw_folder)
	add_child(_stage)
	add_child(sounds)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	_stage.position = (size - STAGE) / 2.0
	_time += delta
	if _is_flawless and _time < 7.0:
		_front.queue_redraw()


## Puts everything in the file. "results" has a name, a grade and the pay of each thing.
## "complaints" is what the owner says about it.
func fill(results: Array, pay: int, lost: String, caught: bool, stars: Array[bool], before: Texture2D, after: Texture2D, xp: int, is_insured: bool, complaints := []) -> void:
	var any_wrong := not stars[0]
	_is_flawless = stars.all(func(star): return star)
	_job = "Case %d: %s" % [Net.job_args.get("round", 1), Houses.ALL[Net.job_args.get("house", "cottage")]["name"]]
	_title = "Nobody will ever know!"
	if caught:
		_title = "Caught! Your lawyer helped." if Skills.has("lawyer") else "Caught! Only half pay."
	elif any_wrong:
		_title = "They noticed something..."
	for pair: Array in [["Before", before, Vector2(40, 98), -1.4, "clip"], ["After you", after, Vector2(374, 102), 1.2, "tape"]]:
		var photo := Polaroid.new(pair[0], pair[1], PHOTO, pair[3])
		photo.position = pair[2]
		photo.holder = pair[4]
		_stage.add_child(photo)
		_deal(photo, 0.1 + 0.22 * pictures.size(), Vector2(0, -420), 0.1 if pictures.is_empty() else -0.12)
		pictures.append(photo.picture)
	var row := StarRow.new(stars, ["Everything back", "All perfect", "Nobody woke up"])
	row.position = Vector2(748.0 + (374.0 - row.custom_minimum_size.x) / 2.0, 43)
	_stage.add_child(row)
	var end := _add_list(results, pay, lost, any_wrong, is_insured)
	_add_xp(xp)
	_add_shop(lost, end)
	_add_choices()
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front.draw.connect(_draw_confetti)
	_stage.add_child(_front)
	var verdict := InkStamp.new("CAUGHT" if caught else ("SUSPICIOUS" if any_wrong else ("NEVER HAPPENED" if _is_flawless else "CASE CLOSED")), UiLook.BLOOD if caught or any_wrong else UiLook.LEAF, 25, -0.08)
	verdict.position = Vector2(712.0 - verdict.size.x / 2.0 - 8.0, 72) - verdict.size / 2.0
	_stage.add_child(verdict)
	_slam(verdict, end, -3.0)
	if complaints.is_empty():
		complaints = [RUDE if caught else (AWAKE if not stars[2] and Modes.now() != "relaxed" else HAPPY[Net.job_args.get("round", 1) % HAPPY.size()])]
	var says := OwnerSays.new(complaints, Houses.ALL[Net.job_args.get("house", "cottage")].get("who", "grandpa"), 676.0)
	says.sounds = sounds
	says.position = Vector2(40, 341)
	_stage.add_child(says)
	create_tween().tween_callback(says.begin).set_delay(end + 0.7)
	refresh()


## After buying something, or learning a skill that changes the prices.
func refresh() -> void:
	_purse.set_money(Career.money)
	for id: String in _cards:
		_cards[id].show_level(Career.levels[id], "" if Career.levels[id] >= Career.MAX_LEVEL else "$%d" % Career.cost(id), Career.can_buy(id))
	var points := Skills.points()
	_skills.text = "Skill tree (%d)" % points if points > 0 else "Skill tree"
	_skills.theme_type_variation = "Gold" if points > 0 else "SmallTab"


## The sheet with everything that was carried. Returns when the last stamp has come down.
func _add_list(results: Array, pay: int, lost: String, any_wrong: bool, is_insured: bool) -> float:
	var sheet := PanelContainer.new()
	var paper := UiLook.paper("note")
	paper.tape = ["top"]
	var high := 27.0 if results.size() < 8 else 24.0
	paper.lines = high
	paper.lines_from = 40.0
	paper.behind = [Color("efe0c0")]
	paper.shadow = 8.0
	sheet.add_theme_stylebox_override("panel", paper)
	sheet.position = Vector2(744, 150)
	sheet.custom_minimum_size = Vector2(378, 0)
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(sheet)
	_deal(sheet, 0.2, Vector2(460, 0), 0.05)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 0)
	sheet.add_child(lines)
	var gap := Control.new()
	gap.custom_minimum_size.y = 5
	lines.add_child(gap)
	for i in results.size():
		var line := Control.new()
		line.custom_minimum_size = Vector2(350, high)
		lines.add_child(line)
		var thing := UiLook.ink_label(str(results[i]["name"]).capitalize(), 16, UiLook.INK, false)
		thing.add_theme_font_override("font", UiLook.handwriting())
		thing.clip_text = true
		thing.position = Vector2(4, 0)
		thing.size = Vector2(150, high)
		line.add_child(thing)
		var stamp := InkStamp.grade(results[i], i)
		stamp.position = Vector2(203 + 4.0 * sin(i * 1.7), high / 2.0) - stamp.size / 2.0
		line.add_child(stamp)
		var earned := _money_line(results[i], high)
		line.add_child(earned)
		_slam(stamp, FIRST_STAMP + i * STAMP_SECONDS, -7.0)
		_appear(earned, FIRST_STAMP + i * STAMP_SECONDS + 0.15)
	var end := FIRST_STAMP + results.size() * STAMP_SECONDS + 0.1
	lines.add_child(HSeparator.new())
	_total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_total.text = "You earned $0"
	lines.add_child(_total)
	create_tween().tween_method(func(sum: float): _total.text = "You earned $%d" % roundi(sum), 0.0, float(pay), maxf(0.3, end - FIRST_STAMP)).set_delay(FIRST_STAMP)
	if dare > 0 or doctor > 0:
		var extra := []
		if dare > 0:
			extra.append("With $%d for the dare!" % dare)
		if doctor > 0:
			extra.append("Minus $%d for the doctor" % doctor)
		var bold := UiLook.ink_label("  ".join(extra), 15 if extra.size() == 1 else 13, UiLook.PLUM if dare > 0 else UiLook.BLOOD)
		bold.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lines.add_child(bold)
		_appear(bold, end)
	if any_wrong:
		var bad := UiLook.ink_label("%s drops to level %d!" % [Career.UPGRADES[lost]["name"], Career.levels[lost]] if lost != "" else ("The un-insurance pays for your mistake!" if is_insured else "First job, so nothing of yours breaks." if Net.job_args.get("round", 1) == 1 else "No upgrades left to lose!"), 14, UiLook.BLOOD)
		bad.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lines.add_child(bad)
		_appear(bad, end)
	return end


## "$14 of $20", or only "$20" when nothing was taken off.
func _money_line(result: Dictionary, high: float) -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 4)
	row.position = Vector2(250, 0)
	row.size = Vector2(97, high)
	row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	row.add_child(UiLook.ink_label("$%d" % result["pay"], 17, UiLook.LEAF if result["pay"] > 0 else UiLook.FADED))
	if result["pay"] < result["full"]:
		row.add_child(UiLook.ink_label("of $%d" % result["full"], 15, UiLook.RUST, false))
	return row


func _add_xp(xp: int) -> void:
	var gained := UiLook.ink_label("+%d XP" % xp, 21, UiLook.PLUM)
	gained.position = Vector2(44, 407)
	gained.size.y = 40
	_stage.add_child(gained)
	var bar := XpBar.new(Career.xp - xp, 296)
	bar.position = Vector2(152, 407)
	bar.size = bar.custom_minimum_size
	_stage.add_child(bar)
	_skills.name = "Skills"
	_skills.position = Vector2(480, 404)
	_skills.size = Vector2(236, 46)
	_skills.focus_mode = Control.FOCUS_NONE
	_skills.pressed.connect(func(): skills_pressed.emit())
	UiLook.make_lively(_skills)
	_stage.add_child(_skills)
	bar.level_reached.connect(func():
		leveled.emit()
		UiLook.pop(_skills, 0.5))
	create_tween().tween_callback(func(): bar.grow(xp)).set_delay(0.9)


func _add_shop(lost: String, end: float) -> void:
	var i := 0
	for id: String in Career.UPGRADES:
		var card := UpgradeCard.new(id)
		card.position = Vector2(38, 459 + i * 59)
		card.pressed.connect(func():
			if Career.buy(id):
				bought.emit()
				card.cheer()
			refresh())
		_stage.add_child(card)
		_cards[id] = card
		_deal(card, 0.5 + 0.1 * i, Vector2(-720, 0), 0.0)
		if id == lost:
			var stamp := InkStamp.new("-1 LEVEL", UiLook.BLOOD, 16, -0.14)
			stamp.position = Vector2(492.0 - stamp.size.x, 12)
			card.add_child(stamp)
			_slam(stamp, end + 0.35, -3.0)
			card.pressed.connect(stamp.hide)
		i += 1


func _add_choices() -> void:
	var have := UiLook.ink_label("You have", 19)
	have.position = Vector2(800, 474)
	_stage.add_child(have)
	_purse.position = Vector2(918, 465)
	_stage.add_child(_purse)
	if Net.is_host():
		var next := _button("Next", "Back to the street", "Gold", Rect2(748, 522, 372, 64))
		next.add_theme_font_size_override("font_size", 24)
		next.pressed.connect(func(): next_pressed.emit())
	else:
		var note := PanelContainer.new()
		var paper := UiLook.paper("note")
		paper.tape = ["tl", "tr"]
		note.add_theme_stylebox_override("panel", paper)
		note.position = Vector2(748, 526)
		note.size = Vector2(372, 56)
		var wait := UiLook.ink_label("The host picks the next house...", 17)
		wait.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		note.add_child(wait)
		_stage.add_child(note)
		var blink := wait.create_tween().set_loops()
		blink.tween_property(wait, "modulate:a", 0.45, 0.8)
		blink.tween_property(wait, "modulate:a", 1.0, 0.8)
	_button("Menu", "Menu", "SmallTab", Rect2(859, 594, 150, 38)).pressed.connect(func(): menu_pressed.emit())


func _button(what: String, words: String, style: String, place: Rect2) -> Button:
	var button := Button.new()
	button.name = what
	button.text = words
	button.theme_type_variation = style
	button.position = place.position
	button.size = place.size
	button.focus_mode = Control.FOCUS_NONE
	UiLook.make_lively(button)
	_stage.add_child(button)
	return button


## Something lands on the table: it comes from "far" away, turned a little.
func _deal(what: Control, after: float, far: Vector2, turn: float) -> void:
	what.offset_transform_enabled = true
	what.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	what.offset_transform_position = far
	what.offset_transform_rotation = turn
	what.modulate.a = 0.0
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(what, "offset_transform_position", Vector2.ZERO, 0.42).set_delay(after)
	tween.tween_property(what, "offset_transform_rotation", 0.0, 0.42).set_delay(after)
	tween.tween_property(what, "modulate:a", 1.0, 0.12).set_delay(after)


func _slam(stamp: InkStamp, after: float, volume: float) -> void:
	stamp.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_interval(after)
	tween.tween_callback(stamp.slam)
	tween.tween_interval(0.15)
	tween.tween_callback(func(): sounds.play("thud", volume, 0.12))


func _appear(what: Control, after: float) -> void:
	what.modulate.a = 0.0
	create_tween().tween_property(what, "modulate:a", 1.0, 0.12).set_delay(after)


func _draw_folder() -> void:
	var tab := CutPaper.make(FOLDER.lightened(0.1))
	tab.edge = UiLook.KRAFT_EDGE
	tab.corner = 14.0
	tab.edge_width = 2.2
	_stage.draw_style_box(tab, Rect2(34, 5, 440, 60))
	var folder := CutPaper.make(FOLDER)
	folder.edge = UiLook.KRAFT_EDGE
	folder.edge_width = 2.2
	folder.corner = 12.0
	folder.shadow = 12.0
	_stage.draw_style_box(folder, Rect2(14, 38, 1124, 604))
	var sticker := CutPaper.make(Color("fffaf0"))
	sticker.shadow = 0.0
	sticker.corner = 3.0
	sticker.edge = UiLook.BLOOD
	_stage.draw_style_box(sticker, Rect2(52, 10, 404, 25))
	_stage.draw_string(UiLook.heading(), Vector2(58, 28), _job, HORIZONTAL_ALIGNMENT_CENTER, 392, 15, UiLook.INK)
	# The crease in the middle.
	_stage.draw_line(Vector2(730, 42), Vector2(730, 636), Color(FOLDER.darkened(0.45), 0.5), 3.0, true)
	_stage.draw_line(Vector2(733, 42), Vector2(733, 636), Color(FOLDER.lightened(0.4), 0.6), 2.0, true)
	var is_good := not _title.begins_with("Caught") and not _title.begins_with("They")
	_stage.draw_string(UiLook.heading(), Vector2(42, 84), _title, HORIZONTAL_ALIGNMENT_LEFT, 480, 28, UiLook.INK if is_good else UiLook.BLOOD)


## Bits of paper for a night with three stars.
func _draw_confetti() -> void:
	if not _is_flawless:
		return
	var random := RandomNumberGenerator.new()
	random.seed = 5
	for i in 90:
		var born := random.randf_range(1.8, 3.4)
		var x := random.randf_range(0, STAGE.x)
		var speed := random.randf_range(170, 300)
		var paint: Color = [UiLook.SUN, UiLook.CORAL, UiLook.MINT, UiLook.SKY, UiLook.PINK, UiLook.CREAM][i % 6]
		var y := (_time - born) * speed - 30.0
		if y < -20.0 or y > STAGE.y + 20.0:
			continue
		_front.draw_set_transform(Vector2(x + sin(_time * 3.0 + i) * 16.0, y), _time * 3.0 + i, Vector2(1.0, 0.35 + 0.65 * absf(sin(_time * 5.0 + i))))
		_front.draw_rect(Rect2(-6, -4, 12, 8), paint)
	_front.draw_set_transform(Vector2.ZERO)
