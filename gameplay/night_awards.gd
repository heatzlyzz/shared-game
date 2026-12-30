class_name NightAwards
extends RefCounted
## Silly prizes for a crew: everybody gets the one they deserve most, and no two get the same.

## What was counted -> the title, what is written below it, and how much of it is really a lot.
const PRIZES := {
	"knocks": ["Enemy of Furniture", "Bumped and bonked %d times. The chairs have a lawyer now.", 2.0],
	"catches": ["Safest Hands in Town", "Caught %d flying things. The circus called.", 1.5],
	"drops": ["Golden Butterfingers", "Dropped things %d times. Gravity says thanks.", 3.0],
	"hidden": ["Part of the Furniture", "Hid for %d seconds. The wardrobe misses you already.", 14.0],
	"carried": ["Moving Company of the Year", "Carried %d different things. Now ask for a tip.", 3.0],
	"sneaked": ["Tiptoe Champion", "Sneaked for %d seconds. Even the dust did not notice.", 45.0],
	"strolled": ["Evening Stroller", "Walked around for %d seconds, like it was a museum.", 110.0],
}
const NOTHING := [["Moral Support", "Carried nothing at all. But stood there very nicely."], ["More Moral Support", "Also carried nothing. A very supportive crew."],
	["Tourist", "Came along, looked around, carried nothing."], ["Lookout", "Looked out. For what, nobody knows."]]


## "notes" is what NightLog wrote down about each of these peer ids. Returns peer id -> [title, line].
static func pick(notes: Dictionary, ids: Array) -> Dictionary:
	var prizes := {}
	var claims := []
	var idle := 0
	for id: int in ids:
		var note: Dictionary = notes[id]
		if note["carried"].is_empty():
			prizes[id] = NOTHING[idle % NOTHING.size()]
			idle += 1
			continue
		for what: String in PRIZES:
			var amount: float = note[what].size() if note.get(what) is Dictionary else note.get(what, 0.0)
			claims.append([amount / PRIZES[what][2], id, what, amount])
	claims.sort_custom(func(a, b): return a[0] > b[0])
	var given := {}
	for claim: Array in claims:
		if not prizes.has(claim[1]) and not given.has(claim[2]):
			given[claim[2]] = true
			prizes[claim[1]] = [PRIZES[claim[2]][0], PRIZES[claim[2]][1] % maxi(1, roundi(claim[3]))]
	return prizes
