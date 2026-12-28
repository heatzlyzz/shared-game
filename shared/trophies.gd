class_name Trophies
extends RefCounted
## Everything a burglar can be proud of. The money is collected in the menu.

const ALL := {
	"first_job": {"name": "First un-heist", "info": "Finish a job.", "pay": 10},
	"window": {"name": "Doors are for guests", "info": "Climb through a window.", "pay": 10},
	"treat": {"name": "Best friends", "info": "Give the dog a treat.", "pay": 10},
	"goose": {"name": "Goose chase", "info": "Pet a golden goose.", "pay": 20},
	"hide": {"name": "Nobody in here", "info": "Hide while grandpa is up.", "pay": 20},
	"perfect": {"name": "Never even here", "info": "Put everything back perfectly.", "pay": 30},
	"storm": {"name": "Rolling thunder", "info": "Finish a stormy night without waking anybody.", "pay": 30},
	"dark": {"name": "Night vision", "info": "Get everything back during a power cut.", "pay": 30},
	"ghost": {"name": "Ghost", "info": "Earn three stars in one night.", "pay": 50},
	"geese": {"name": "Golden gaggle", "info": "Pet five golden geese.", "pay": 75},
	"houses": {"name": "Key collector", "info": "Unlock every house.", "pay": 200},
	"stars": {"name": "Star of Snooze Circle", "info": "Earn all 15 stars.", "pay": 300},
}


## Looks at a finished night. stars: everything back, all perfect, nobody woke up.
static func check_night(stars: Array[bool], twist: String) -> void:
	Settings.win_trophy("first_job")
	if stars[1]:
		Settings.win_trophy("perfect")
	if stars[2] and twist == "storm":
		Settings.win_trophy("storm")
	if stars[0] and twist == "power_cut":
		Settings.win_trophy("dark")
	if stars.count(true) == 3:
		Settings.win_trophy("ghost")
	if Career.star_count() >= Houses.ALL.size() * 3:
		Settings.win_trophy("stars")


static func waiting() -> int:
	return Career.trophies.values().count(false)
