class_name DailyPage
extends NightPage
## How the job of the day went: the points one after the other, and the best so far.

signal again_pressed
signal street_pressed

const PHOTO := Vector2(322, 181)
const LINE_SECONDS := 0.45

var _total: Label


func fill(day: String, results: Array, lines: Array, is_scored: bool, before: Texture2D, after: Texture2D) -> void:
	var score := JobOfTheDay.sum(lines)
	var house: Dictionary = Houses.ALL[JobOfTheDay.plan(day)["house"]]
	_sticker = "Job of the day: %s" % JobOfTheDay.nice(day)
	_words(house["name"], 27, Rect2(40, 50, 660, 40))
	_photo("Before", before, PHOTO, Vector2(34, 104), -1.6, "clip")
	_photo("After you", after, PHOTO, Vector2(374, 110), 1.3, "tape")
	var list := UiLook.paper("note")
	list.tape = ["top"]
	list.lines = 27.0
	list.lines_from = 34.0
	_sheet(Rect2(40, 356, 330, 252), list)
	var end := _add_results(results, Rect2(58, 368, 298, 216), 27.0, 0.5, 0.2)

	var bill := UiLook.paper("sheet")
	bill.lines = 0.0
	bill.shadow = 8.0
	_sheet(Rect2(748, 60, 372, 306), bill)
	_words("Points", 24, Rect2(772, 72, 324, 34), UiLook.RUST)
	for i in lines.size():
		var y := 118.0 + i * 31.0
		var is_bad: bool = lines[i][1] < 0
		var parts := [_words(lines[i][0], 17, Rect2(772, y, 240, 30), UiLook.BLOOD if is_bad else UiLook.INK, false),
			_words(str(lines[i][1]), 19, Rect2(1000, y, 96, 30), UiLook.BLOOD if is_bad else (UiLook.LEAF if lines[i][1] > 0 else UiLook.FADED), true, HORIZONTAL_ALIGNMENT_RIGHT)]
		for part: Control in parts:
			_appear(part, end + i * LINE_SECONDS)
	end += lines.size() * LINE_SECONDS
	_total = _words("0", 54, Rect2(772, 284, 324, 72), UiLook.INK, true, HORIZONTAL_ALIGNMENT_CENTER)
	create_tween().tween_method(func(sum: float): _total.text = str(roundi(sum)), 0.0, float(score), 0.7).set_delay(end)
	var stamp := InkStamp.new("IT COUNTS" if is_scored else "PRACTICE", UiLook.LEAF if is_scored else Color("2f62a8"), 24, 0.12)
	stamp.position = Vector2(1024, 92) - stamp.size / 2.0
	_stage.add_child(stamp)
	_slam(stamp, end + 0.7, -3.0)

	_add_record(day, score, is_scored, results.size())
	if Net.is_host():
		var again := _button("Again", "Practice again" if not is_scored else "Practice it", "", Rect2(796, 492, 276, 50))
		again.pressed.connect(func(): again_pressed.emit())
		var street := _button("Next", "Back to the street", "Gold", Rect2(748, 404, 372, 66))
		street.pressed.connect(func(): street_pressed.emit())
	else:
		_wait_note("The host decides what is next...", Rect2(748, 420, 372, 54))
	_add_menu_button(Rect2(859, 564, 150, 38))


func _add_record(day: String, score: int, is_scored: bool, items: int) -> void:
	var record := JobOfTheDay.record()
	_story("\"%s\"" % JobOfTheDay.verdict(score, items), 21, Rect2(396, 362, 316, 64), UiLook.RUST, true, HORIZONTAL_ALIGNMENT_CENTER)
	var look := UiLook.paper("note")
	look.pins = ["top"]
	_sheet(Rect2(396, 436, 316, 172), look)
	var is_best: bool = is_scored and record.get("best_day", "") == day
	var rows := [["Today", str(record.get("score", 0))], ["Best ever", str(record.get("best", 0))], ["Days in a row", str(JobOfTheDay.streak(day))], ["Paid", "$%d" % floori(record.get("score", 0) / float(JobOfTheDay.DOLLAR))]]
	for i in rows.size():
		var y := 450.0 + i * 28.0
		_words(rows[i][0], 17, Rect2(416, y, 160, 28), UiLook.INK, false)
		_words(rows[i][1], 19, Rect2(570, y, 122, 28), UiLook.LEAF, true, HORIZONTAL_ALIGNMENT_RIGHT)
	_words("A new job at midnight", 15, Rect2(416, 572, 276, 26), UiLook.PLUM, true, HORIZONTAL_ALIGNMENT_CENTER)
	if is_best:
		var stamp := InkStamp.new("NEW BEST", UiLook.LEAF, 18, -0.12)
		stamp.position = Vector2(556, 464) - stamp.size / 2.0
		_stage.add_child(stamp)
		_slam(stamp, 4.4, -4.0)
