class_name NightShift
extends Node
## A job that is not a normal job: a house of a Long Night, or the job of the day. It is a part of the job, changes
## what is different, and keeps its own books, so the normal career does not notice anything.

var job: Job


## What Net.job_args asks for, or null for a normal job.
static func make(for_job: Job) -> NightShift:
	var shift: NightShift = null
	if Net.job_args.has("run"):
		shift = LongShift.new()
	elif Net.job_args.has("daily"):
		shift = DailyShift.new()
	if shift:
		shift.job = for_job
		shift.name = "Shift" # friends reach it by name
	return shift


func title() -> String:
	return ""


## Goes on without the newspaper and the prizes?
func is_in_a_hurry() -> bool:
	return false


## Multiplies the pay for each thing.
func pay_factor() -> float:
	return 1.0


## What the money tag shows.
func money() -> int:
	return Career.money


## Host only, at the very end, while everything still stands where it stood.
func remember(_caught: bool) -> void:
	pass


## Everybody writes down how it went. Returns the pay.
func book(_results: Array, _caught: bool, _stars: Array[bool], _xp: int) -> int:
	return 0


## Instead of the usual case file.
func show_page(_results: Array, _before: Texture2D, _after: Texture2D) -> void:
	pass


## For the pause menu of the host.
func leave_words() -> String:
	return ""


func leave() -> void:
	Net.go_to_street()
