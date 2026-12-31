class_name MorningPaper
extends RefCounted
## Writes the front page about what the burglars did last night.


## results: what Job says about every item. Returns what Newspaper needs.
static func write(house: Dictionary, results: Array, stars: Array[bool], caught: bool) -> Dictionary:
	var who: String = house["grandpa"]
	var dog: String = house["dog"]
	var wrong := results.filter(func(result): return result["grade"] == "WRONG").map(func(result): return String(result["name"]))
	var close := results.filter(func(result): return result["grade"] == "CLOSE")
	if caught:
		return _page([
			["BURGLAR CAUGHT TIDYING UP", "%s woke up to a stranger in a mask holding a duster.\n\n\"I shouted: put that... back?\" says %s. \"And they DID.\"\n\nPolice are looking for somebody very polite." % [who, who], "Run!"],
			["MASKED STRANGER FLEES, HOUSE CLEANER THAN BEFORE", "\"I would like to offer them a job,\" says %s.\n\n%s was awake the whole time and has been told off." % [who, dog], "Awkward!"],
		])
	if not wrong.is_empty():
		var thing: String = wrong.pick_random()
		return _page([
			["%s FOUND IN THE WRONG PLACE" % thing.to_upper(), "\"It has never stood there. Never!\" says %s, who had to sit down.\n\nThe %s declined to comment.\n\n%s is helping the police with their biscuits." % [who, thing.to_lower(), dog], "Close enough?"],
			["%s WALKS BY ITSELF" % thing.to_upper(), "Experts say this is impossible. %s says the experts can come and look.\n\nTickets are five dollars. %s sells the snacks." % [who, dog], "Oops!"],
			["IS THIS HOUSE HAUNTED?", "First things vanish. Then they come back, but wrong.\n\n\"The ghost has no taste,\" says %s, pointing at the %s." % [who, thing.to_lower()], "Boo!"],
		])
	if stars.all(func(star): return star):
		return _page([
			["NOTHING HAPPENED LAST NIGHT", "Everything is exactly where it always was, reports %s.\n\n\"In thirty years I have never seen so little,\" says the inspector, deeply impressed.\n\nMore about nothing on pages 2 to 9." % who, "Perfect!"],
			["MIRACLE: EVERYTHING IS BACK", "%s slept like a baby and woke up with everything back in its place.\n\n%s got a treat from a stranger and will not say why." % [who, dog], "Nailed it!"],
		])
	if not stars[2]:
		return _page([
			["\"I HEARD SOMETHING,\" SAYS %s" % who.to_upper(), "\"It was the wind,\" says the wind expert.\n\n\"The wind does not say oops,\" says %s." % who, "Shhh!"],
			["NOISY NIGHT, NOTHING MISSING", "%s searched the whole house in slippers and found only more of the things that were gone.\n\n%s slept through all of it." % [who, dog], "Tiptoe next time!"],
		])
	var moved: Dictionary = close.pick_random() if not close.is_empty() else {"name": "clock", "off": 0.02}
	var almost: String = moved["name"]
	return _page([
		["%s MOVED BY %d CENTIMETERS" % [almost.to_upper(), roundi(moved["off"] * 100.0)], "\"I measured it,\" says %s. \"Twice.\"\n\nNeighbors have asked %s to find a hobby." % [who, who], "So close!"],
		["STOLEN THINGS RETURN, NOBODY SAID THANKS", "Everything is back at %s's, more or less.\n\nWhoever did it: the %s goes a bit more to the left." % [who, almost.to_lower()], "Almost!"],
	])


static func _page(pages: Array) -> Dictionary:
	var page: Array = pages.pick_random()
	return {"headline": page[0], "story": page[1], "note": page[2]}
