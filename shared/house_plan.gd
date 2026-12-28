class_name HousePlan
extends RefCounted
## Where the rooms of every house are, seen from above. The inside, the outside, the truck computer and the people
## who live there all read this, so they always agree. The front door is always at DOOR, in the front wall.

const DOOR := Vector2(3.95, 4.1)
## How high the floor upstairs is.
const UPSTAIRS := 3.0
const WALL := 0.1
const COTTAGE := {
	"scene": "res://world/house/house.tscn",
	"rooms": { # name -> [x and z of the corner and the size, story]
		"LivingRoom": [Rect2(-4.5, -4.0, 9.0, 8.0), 0], "Kitchen": [Rect2(4.7, -4.0, 5.7, 8.0), 0], "Hallway": [Rect2(-4.5, -6.2, 10.6, 2.0), 0],
		"Bedroom": [Rect2(6.3, -9.6, 5.0, 5.4), 0], "Bathroom": [Rect2(1.3, -9.8, 4.8, 3.4), 0], "Study": [Rect2(-4.5, -10.6, 5.6, 4.2), 0]},
	"stairs": [], # each {"rect": Rect2, "bottom": Vector3, "top": Vector3}: the foot of the stairs and the landing
}
const CHALET := {
	"scene": "res://world/house/mountain/house.tscn",
	"rooms": {
		"LivingRoom": [Rect2(-4.5, -4.0, 5.8, 8.0), 0], "Hallway": [Rect2(1.5, -4.0, 4.6, 8.0), 0], "Kitchen": [Rect2(6.3, -4.0, 4.1, 8.0), 0],
		"Bedroom": [Rect2(6.3, -9.6, 5.0, 5.4), 0], "Bathroom": [Rect2(1.3, -9.8, 4.8, 5.6), 0], "Study": [Rect2(-4.5, -10.6, 5.6, 6.4), 0]},
	"stairs": [],
}
## House -> its plan. Houses that are missing here use the cottage.
const ALL := {"cottage": COTTAGE, "chalet": CHALET, "toyworks": CHALET, "igloo": CHALET, "observatory": CHALET}


static func of(house: String) -> Dictionary:
	return ALL.get(house, COTTAGE)


static func stories(house: String) -> int:
	return 1 + of(house)["rooms"].values().reduce(func(most, room): return maxi(most, room[1]), 0)


## Which story a height belongs to: 0 or 1. Halfway up the stairs is still downstairs.
static func story_at(height: float) -> int:
	return 1 if height > UPSTAIRS - 0.6 else 0


## The room at this place, or "" outside.
static func room_at(house: String, at: Vector3) -> String:
	var rooms: Dictionary = of(house)["rooms"]
	for id: String in rooms:
		if rooms[id][1] == story_at(at.y) and rooms[id][0].grow(WALL).has_point(Vector2(at.x, at.z)):
			return id
	return ""


static func is_indoors(house: String, at: Vector3) -> bool:
	return room_at(house, at) != ""


## The rectangle around all rooms of a story, walls included.
static func bounds(house: String, story := 0) -> Rect2:
	var all := Rect2()
	for room: Array in of(house)["rooms"].values():
		if room[1] == story:
			all = room[0] if all.size == Vector2.ZERO else all.merge(room[0])
	return all.grow(WALL)
