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
	"gary": {"name": "Thief of thieves", "info": "Scare Grabby Gary so badly that he drops his money.", "pay": 30},
	"naughty": {"name": "Babysitter", "info": "Bring ten naughty things home.", "pay": 75},
	"dares": {"name": "Double dare", "info": "Do ten dares.", "pay": 75},
	"excuse": {"name": "Of course I live here", "info": "Answer the question right when you get caught.", "pay": 30},
	"weave": {"name": "Swing and a miss", "info": "Weave out of the way of a swing.", "pay": 30},
	"beaned": {"name": "Right on the noggin", "info": "Hit an angry owner with something you throw.", "pay": 30},
	"jailbreak": {"name": "Jailbreak", "info": "Pick the lock when a friend is locked up.", "pay": 40},
	"catch": {"name": "Safe hands", "info": "Catch something a friend throws to you.", "pay": 30},
	"prank": {"name": "Wrong number", "info": "Make an owner answer a prank call from the truck.", "pay": 30},
	"concert": {"name": "Night music", "info": "Play the whole tune on a piano, and nobody wakes up.", "pay": 40},
	"shoo": {"name": "Lights out, ghost", "info": "Chase the ghost away with your flashlight.", "pay": 30},
	"family": {"name": "Family reunion", "info": "Let the ghost and an owner who is up run into each other.", "pay": 40},
	"mop": {"name": "Just a mop", "info": "Get attacked by cleaning equipment.", "pay": 20},
	"fright": {"name": "Nerves of steel", "info": "Finish a Fright Night with everything back.", "pay": 50},
	"fetch": {"name": "Drop it!", "info": "Pull something out of the dog's mouth.", "pay": 30},
	"storm": {"name": "Rolling thunder", "info": "Finish a stormy night without waking anybody.", "pay": 30},
	"dark": {"name": "Night vision", "info": "Get everything back during a power cut.", "pay": 30},
	"ghost": {"name": "Ghost", "info": "Earn three stars in one night.", "pay": 50},
	"geese": {"name": "Golden gaggle", "info": "Pet five golden geese.", "pay": 75},
	"houses": {"name": "Key collector", "info": "Unlock every house in Snooze Circle.", "pay": 200},
	"stars": {"name": "Star of Snooze Circle", "info": "Earn all 15 stars in Snooze Circle.", "pay": 300},
	"peak": {"name": "Snow tyres", "info": "Drive the truck to Mitten Peak.", "pay": 50},
	"clock": {"name": "Perfect timing", "info": "Put something back while the cuckoo clock strikes.", "pay": 40},
	"slide": {"name": "Triple axel", "info": "Slide over three ice puddles in one night without waking anybody.", "pay": 40},
	"peak_houses": {"name": "Mountain goat", "info": "Unlock every house on Mitten Peak.", "pay": 400},
	"peak_stars": {"name": "Northern star", "info": "Earn all 12 stars on Mitten Peak.", "pay": 500},
	"harbor": {"name": "Sea legs", "info": "Drive the truck to Soggy Bottom.", "pay": 100},
	"sonar": {"name": "Just a fish", "info": "Let the sonar pass five times in one night without a blip.", "pay": 80},
	"harbor_stars": {"name": "Admiral of the bathtub", "info": "Earn all 6 stars in Soggy Bottom.", "pay": 600},
	"skills": {"name": "Black belt burglar", "info": "Fill a whole branch of the skill tree.", "pay": 150},
	"nosy": {"name": "Nosy parker", "info": "Find three secrets. Knock on things. Look up. Look behind.", "pay": 60},
	"secrets": {"name": "Too hot to handle", "info": "Find every secret. Our lips are sealed.", "pay": 200},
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
	if stars[0] and Modes.now() == "fright":
		Settings.win_trophy("fright")
	if stars.count(true) == 3:
		Settings.win_trophy("ghost")
	for town: Array in [["snooze", "stars"], ["mitten", "peak_stars"], ["soggy", "harbor_stars"]]:
		if Towns.stars(town[0]) >= Towns.houses(town[0]).size() * 3:
			Settings.win_trophy(town[1])


## Things that misbehaved, and still came home.
static func count_naughty(more: int) -> void:
	if more > 0:
		Career.records["naughty"] = int(Career.records.get("naughty", 0)) + more
		Career.save()
	if int(Career.records.get("naughty", 0)) >= 10:
		Settings.win_trophy("naughty")


static func waiting() -> int:
	return Career.trophies.values().count(false)
