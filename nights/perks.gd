class_name Perks
extends RefCounted
## What the crew can take along between two houses of a Long Night. Each one helps, and each one has a price.
## They only last until the end of that night. NightShift and LongNight make them work.

const ALL := {
	"espresso": {"name": "Triple Espresso", "good": "Everybody walks 25% faster.", "bad": "Shaky hands: all noise is 35% louder."},
	"slippers": {"name": "Bunny Slippers", "good": "All noise is 35% softer.", "bad": "They are huge. Everybody walks 15% slower."},
	"rooster": {"name": "Bribed Rooster", "good": "Sunrise comes 30 seconds later.", "bad": "He wants 25% of your pay. In corn."},
	"parrot": {"name": "Parrot Witness", "good": "He remembers it all: 2 more looks at the photos.", "bad": "He also talks. Loudly. All night."},
	"ruler": {"name": "Rubber Ruler", "good": "PERFECT is a lot less strict.", "bad": "It came in a set: one more thing to put back."},
	"lawyer": {"name": "Cousin Larry, Lawyer", "good": "Makes one strike disappear.", "bad": "So does half of your money."},
	"milk": {"name": "Warm Milk", "good": "Sleepy owners: slower, and slow to notice you.", "bad": "All that milk... they get up for the bathroom."},
	"sausages": {"name": "Pocket Sausages", "good": "4 more dog biscuits in every house.", "bad": "The dog can smell you. He follows you around."},
	"danger": {"name": "Danger Money", "good": "Every house pays 50% more.", "bad": "Every house has one more twist."},
	"radio": {"name": "Getaway Radio", "good": "Loud music: nobody hears you for 40 seconds.", "bad": "Then it stops, and the owner is half awake."},
}
const FAST := 1.25
const SLOW := 0.85
const LOUD := 1.35
const SOFT := 0.65
const LATE_SECONDS := 30.0
const ROOSTER_CUT := 0.75
const MORE_LOOKS := 2
const PARROT_REST := 26.0
const PARROT_NOISE := 13.0
## Added to how far off still counts as perfect.
const RUBBER := 0.17
const LAWYER_CUT := 0.5
const DROWSY_SPEED := 0.75
const DROWSY_EYES := 1.5
const SAUSAGES := 4
const SNIFF_REST := 11.0
const DANGER_PAY := 1.5
const RADIO_SECONDS := 40.0
const RADIO_NOISE := 50.0
const PARROT_LINES := ["Parrot: \"BURGLARS! PRETTY BURGLARS!\"", "Parrot: \"THE LAMP GOES LEFT! LEFT!\"", "Parrot: \"NOBODY IS HERE! NOBODY!\"", "Parrot: \"I SAW NOTHING! NOTHING! NOTHING!\"", "Parrot: \"SHHH! SHHH! SHHH!\"", "Parrot: \"WHO WANTS A CRACKER?\""]


## Three to choose from. The same for everybody, and never one the crew already has.
static func offer(taken: Array, strikes: int, number: int) -> Array:
	var random := RandomNumberGenerator.new()
	random.seed = number
	var left := ALL.keys().filter(func(id): return not taken.has(id) and (id != "lawyer" or strikes > 0))
	var found := []
	while found.size() < 3 and not left.is_empty():
		found.append(left.pop_at(random.randi() % left.size()))
	return found
