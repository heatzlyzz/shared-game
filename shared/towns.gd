class_name Towns
extends RefCounted
## The towns the box truck can drive to. Each has its own houses, weather and way of building.

## "order" goes clockwise from the entrance, with "" for a spot without a house. "stars" opens the town.
const ALL := {
	"snooze": {"name": "Snooze Circle", "info": "Quiet lawns, geese, and five sleepy grandpas.", "stars": 0, "is_snowy": false,
		"order": ["cottage", "lighthouse", "mansion", "manor", "townhouse"]},
	"mitten": {"name": "Mitten Peak", "info": "Snow, northern lights, and four new houses that pay more.", "stars": 4, "is_snowy": true,
		"order": ["chalet", "toyworks", "", "igloo", "observatory"]},
	"soggy": {"name": "Soggy Bottom", "info": "A crooked harbor. The houses float, dive and smell of fish.", "stars": 8, "is_snowy": false, "is_harbor": true,
		"order": ["houseboat", "submarine"]},
}


## The town a house stands in.
static func of(house: String) -> String:
	for id in ALL:
		if ALL[id]["order"].has(house):
			return id
	return "snooze"


## The houses of a town, cheapest first.
static func houses(id: String) -> Array:
	return Houses.ALL.keys().filter(func(house): return ALL[id]["order"].has(house))


static func is_open(id: String) -> bool:
	return Career.star_count() >= ALL[id]["stars"]


## Where the truck goes next.
static func after(id: String) -> String:
	var ids := ALL.keys()
	return ids[(ids.find(id) + 1) % ids.size()]


## Stars earned in one town.
static func stars(id: String) -> int:
	var sum := 0
	for house in houses(id):
		sum += Career.stars.get(house, 0)
	return sum
