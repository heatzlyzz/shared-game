class_name NightMoments
extends RefCounted
## Finds what was funny about one house, for the last page of a Long Night. Only the host has the notes for it.

const KNOCKS := ["{who} walked into the furniture {n} times in {house}.", "{house}: {who} against the furniture, {n} to 0 for the furniture."]
const DROPS := ["{who} dropped things {n} times in {house}. The floor is fine, thanks.", "Butterfingers! {who} dropped things {n} times in {house}."]
const HIDDEN := ["{who} hid for {n} seconds in {house}, and nearly moved in.", "{n} seconds of being furniture. Well played, {who}."]
const CAUGHT := ["{owner} caught {who} red-handed with a {it}.", "{owner}: \"PUT THAT...\" {who}: \"...back?\""]
const EMPTY := ["{owner} caught {who}. \"I live here,\" said {who}.", "{owner} caught {who}, who said: \"Free carpet inspection!\""]
const LYING := ["We left a {it} lying down in {house}. It was tired."]
const ROOM := ["{house} now has a {it} in the {room}. Trust us.", "Somebody put the {it} in the {room}. Nobody says who.", "{owner} will need the {it} soon, and will not think of the {room}."]
const GARDEN := ["The {it} from {house} lives in the garden now.", "Look for the {it} between the flowers, {owner}!", "The {it} got some fresh air. It is still getting it."]
const TRUCK := ["We drove off with the {it}. That is just burgling!"]
const FLAWLESS := ["{house}: all perfect, nobody woke up. Who ARE these people?", "In {house} not even the dust noticed.", "{owner} slept like a baby. With visitors."]
const MOST := 3


## Returns {score, kind, text} for each.
static func collect(job: Job, caught: bool) -> Array:
	var words := {"house": Houses.ALL[job.house_id]["name"], "owner": Houses.ALL[job.house_id]["grandpa"]}
	var number := job.night_seed() % 97
	var found := []
	var add := func(score: float, kind: String, lines: Array, more: Dictionary):
		found.append({"score": score, "kind": kind, "text": String(lines[(number + found.size()) % lines.size()]).format(words.merged(more))})
	for id: int in Net.players:
		var note := job.story.note(id)
		var who: String = Net.players[id]["name"]
		for count: Array in [["knocks", KNOCKS, 2, 1.0], ["drops", DROPS, 2, 1.3], ["hidden", HIDDEN, 18, 0.16]]:
			if note[count[0]] >= count[2]:
				add.call(note[count[0]] * count[3], count[0], count[1], {"who": who, "n": roundi(note[count[0]])})
	var watched := job.extras.homeowner.watched
	if caught and is_instance_valid(watched):
		var id := job.crew.id_of(watched)
		var held: Variant = job.holders().find_key(id)
		add.call(9.0, "caught", EMPTY if held == null else CAUGHT, {"who": Net.players.get(id, {"name": "somebody"})["name"], "it": job.items[held].item_name if held != null else ""})
	var is_perfect := true
	for i in job.items.size():
		var item := job.items[i]
		var away := item.global_position.distance_to(item.home)
		is_perfect = is_perfect and away <= job.perfect_distance()
		var place := job.story.place_of(i)
		if away <= Job.CLOSE_DISTANCE or place == HousePlan.room_at(job.house_id, item.home) or place == "hands":
			continue
		var lines: Array = {"garden": GARDEN, "truck": TRUCK}.get(place, ROOM)
		add.call({"garden": 4.5, "truck": 2.5}.get(place, 5.0) + i * 0.1, "lost", lines, {"it": item.item_name, "room": place.capitalize().to_lower()})
	var lying := job.story.lying()
	if lying != "":
		add.call(3.6, "lying", LYING, {"it": lying})
	if is_perfect and not caught and not job.extras.homeowner.was_woken:
		add.call(3.0, "flawless", FLAWLESS, {})
	found.sort_custom(func(a, b): return a["score"] > b["score"])
	return found.slice(0, MOST)
