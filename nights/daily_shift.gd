class_name DailyShift
extends NightShift
## The job of the day. The first try of each player counts, whatever the others did before.

var day: String = Net.job_args.get("daily", "")
var is_scored := false
var score := 0

var _seconds := 0.0
var _lines := []


func _ready() -> void:
	is_scored = JobOfTheDay.is_open(day)
	job.started.connect(func(_items):
		job.peeks_left = JobOfTheDay.LOOKS
		if is_scored:
			JobOfTheDay.begin(day)
		job.extras.hud.say("This one counts. Good luck!" if is_scored else "Just practice. Go wild."))


func title() -> String:
	return "Job of the day" if is_scored else "Job of the day (practice)"


func remember(_caught: bool) -> void:
	_note.rpc(job.time_left)


## Everybody gets points for the same number of seconds.
@rpc("authority", "call_local", "reliable")
func _note(seconds: float) -> void:
	_seconds = seconds


func book(results: Array, caught: bool, stars: Array[bool], xp: int) -> int:
	_lines = JobOfTheDay.points(results, caught, stars[2], _seconds)
	score = JobOfTheDay.sum(_lines)
	if not is_scored:
		return 0
	var pay := floori(score / float(JobOfTheDay.DOLLAR))
	Career.money += pay
	Career.xp += xp
	JobOfTheDay.finish(day, score)
	return pay


func show_page(results: Array, before: Texture2D, after: Texture2D) -> void:
	var page := DailyPage.new()
	job.hud.show_page(page)
	page.fill(day, results, _lines, is_scored, before, after)
	job.hud.show_pictures(page.pictures)
	page.again_pressed.connect(func(): Net.start_job(JobOfTheDay.job_args(day)))
	page.street_pressed.connect(Net.go_to_street)
	page.menu_pressed.connect(func(): Net.quit_to_menu())


func leave_words() -> String:
	return "Give up (that was your try)" if is_scored else "Stop practicing"
