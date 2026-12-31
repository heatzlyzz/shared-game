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
# --- written by art/rooms/houses.py ---
const TOWNHOUSE := {
	"scene": "res://world/house/townhouse/house.tscn",
	"rooms": {
		"LivingRoom": [Rect2(-2, -4, 4.4, 8), 0],
		"Hallway": [Rect2(2.6, -4, 2.6, 8), 0],
		"Study": [Rect2(5.4, -2, 4.2, 6), 0],
		"Kitchen": [Rect2(-2, -8.8, 7.2, 4.6), 0],
		"DiningRoom": [Rect2(5.4, -8.8, 4.2, 6.6), 0],
		"Landing": [Rect2(2.6, -4, 2.6, 8), 1],
		"Bedroom": [Rect2(5.4, -3.2, 4.2, 7.2), 1],
		"Bathroom": [Rect2(5.4, -8.8, 4.2, 5.4), 1],
		"SewingRoom": [Rect2(-2, -4, 4.4, 8), 1],
		"GuestRoom": [Rect2(-2, -8.8, 7.2, 4.6), 1]},
	"stairs": [{"rect": Rect2(2.6, -3, 1.15, 4.2), "bottom": Vector3(3.175, 0, 1.2), "top": Vector3(3.175, 3, -3)}],
}
const MANOR := {
	"scene": "res://world/house/manor/house.tscn",
	"rooms": {
		"LivingRoom": [Rect2(-4.5, -2.4, 5.9, 6.4), 0],
		"Hallway": [Rect2(1.6, -6, 4.8, 10), 0],
		"Study": [Rect2(-4.5, -10.6, 5.9, 8), 0],
		"Kitchen": [Rect2(6.6, -1.2, 4.6, 5.2), 0],
		"Conservatory": [Rect2(6.6, -6, 4.6, 4.6), 0],
		"Bathroom": [Rect2(1.6, -10.6, 2.8, 4.4), 0],
		"DiningRoom": [Rect2(4.6, -10.6, 6.6, 4.4), 0],
		"Gallery": [Rect2(1.6, -6, 4.8, 10), 1],
		"Bedroom": [Rect2(-4.5, -2.4, 5.9, 6.4), 1],
		"EggRoom": [Rect2(-4.5, -10.6, 5.9, 8), 1],
		"MusicRoom": [Rect2(6.6, -1.2, 4.6, 5.2), 1]},
	"stairs": [{"rect": Rect2(1.6, -3.55, 1.3, 4.2), "bottom": Vector3(2.25, 0, 0.65), "top": Vector3(2.25, 3, -3.55)}],
}
const LIGHTHOUSE := {
	"scene": "res://world/house/lighthouse/house.tscn",
	"rooms": {
		"LivingRoom": [Rect2(1.2, -2.4, 7.8, 6.4), 0],
		"Kitchen": [Rect2(-2.4, -2.4, 3.4, 6.4), 0],
		"Hallway": [Rect2(-2.4, -5.2, 11.4, 2.6), 0],
		"Study": [Rect2(-2.4, -10.2, 4.8, 4.8), 0],
		"Bathroom": [Rect2(2.6, -10.2, 3, 4.8), 0],
		"BoatRoom": [Rect2(5.8, -10.2, 3.2, 4.8), 0],
		"Landing": [Rect2(1.2, -5.2, 7.8, 2.6), 1],
		"Bedroom": [Rect2(1.2, -2.4, 3.8, 6.4), 1],
		"LampRoom": [Rect2(5.2, -2.4, 3.8, 6.4), 1]},
	"stairs": [{"rect": Rect2(2, -5.2, 4.2, 1.15), "bottom": Vector3(2, 0, -4.625), "top": Vector3(6.2, 3, -4.625)}],
}
const MANSION := {
	"scene": "res://world/house/mansion/house.tscn",
	"rooms": {
		"LivingRoom": [Rect2(-4.5, -5, 5.3, 9), 0],
		"Hallway": [Rect2(1, -5, 6, 9), 0],
		"Kitchen": [Rect2(7.2, -5, 4, 9), 0],
		"Study": [Rect2(-4.5, -10.6, 7.7, 5.4), 0],
		"DiningRoom": [Rect2(3.4, -10.6, 7.8, 5.4), 0],
		"Gallery": [Rect2(1, -5, 6, 9), 1],
		"Bedroom": [Rect2(-4.5, -5, 5.3, 9), 1],
		"GuestRoom": [Rect2(7.2, -5, 4, 9), 1],
		"Bathroom": [Rect2(-4.5, -10.6, 5.9, 5.4), 1],
		"Ballroom": [Rect2(1.6, -10.6, 9.6, 5.4), 1]},
	"stairs": [{"rect": Rect2(5.5, -2.9, 1.5, 4.3), "bottom": Vector3(6.25, 0, 1.4), "top": Vector3(6.25, 3, -2.9)}],
}
const TOYWORKS := {
	"scene": "res://world/house/toyworks/house.tscn",
	"rooms": {
		"LivingRoom": [Rect2(-4.5, -1.6, 5.5, 5.6), 0],
		"Hallway": [Rect2(1.2, -1.6, 5.8, 5.6), 0],
		"Kitchen": [Rect2(7.2, -1.6, 4, 5.6), 0],
		"Workshop": [Rect2(-4.5, -9.4, 7.5, 7.6), 0],
		"Study": [Rect2(3.2, -5.4, 4.2, 3.6), 0],
		"Bathroom": [Rect2(3.2, -9.4, 4.2, 3.8), 0],
		"Bedroom": [Rect2(7.6, -9.4, 3.6, 7.6), 0]},
	"stairs": [],
}
const IGLOO := {
	"scene": "res://world/house/igloo/house.tscn",
	"rooms": {
		"LivingRoom": [Rect2(0.4, -5.6, 7.2, 6), 0],
		"Hallway": [Rect2(2.8, 0.6, 2.4, 3.4), 0],
		"Pantry": [Rect2(0.4, 0.6, 2.2, 3.4), 0],
		"Sauna": [Rect2(5.4, 0.6, 2.2, 3.4), 0],
		"Kitchen": [Rect2(-4.2, -4.2, 4.4, 8.2), 0],
		"Study": [Rect2(-4.2, -9.6, 4.4, 5.2), 0],
		"FishingRoom": [Rect2(0.4, -9.6, 7.2, 3.8), 0],
		"Bathroom": [Rect2(7.8, -2, 3.6, 6), 0],
		"Bedroom": [Rect2(7.8, -9.6, 3.6, 7.4), 0]},
	"stairs": [],
}
const OBSERVATORY := {
	"scene": "res://world/house/observatory/house.tscn",
	"rooms": {
		"LivingRoom": [Rect2(-3.8, -3.4, 5, 7.4), 0],
		"Hallway": [Rect2(1.4, -3.4, 5.2, 7.4), 0],
		"Kitchen": [Rect2(6.8, -3.4, 4, 7.4), 0],
		"Study": [Rect2(-3.8, -9.4, 7.2, 5.8), 0],
		"Bathroom": [Rect2(3.6, -9.4, 3, 5.8), 0],
		"Bedroom": [Rect2(6.8, -9.4, 4, 5.8), 0],
		"MapRoom": [Rect2(1.4, -3.4, 5.2, 7.4), 1],
		"StarRoom": [Rect2(1.4, -9.4, 5.2, 5.8), 1]},
	"stairs": [{"rect": Rect2(1.4, -2.4, 1.2, 4.2), "bottom": Vector3(2, 0, 1.8), "top": Vector3(2, 3, -2.4)}],
}
const HOUSEBOAT := {
	"scene": "res://world/house/houseboat/house.tscn",
	"rooms": {
		"LivingRoom": [Rect2(2.4, -5.2, 5.6, 7), 0],
		"Hallway": [Rect2(-5.4, 2, 13.4, 2), 0],
		"Kitchen": [Rect2(-1.4, -1.8, 3.6, 3.6), 0],
		"EngineRoom": [Rect2(-5.4, -1.4, 3.8, 3.2), 0],
		"Bedroom": [Rect2(-5.4, -5.2, 3.8, 3.6), 0],
		"Bathroom": [Rect2(-1.4, -5.2, 3.6, 3.2), 0],
		"Wheelhouse": [Rect2(8.2, -4, 3.6, 8), 0]},
	"stairs": [],
}
const SUBMARINE := {
	"scene": "res://world/house/submarine/house.tscn",
	"rooms": {
		"LivingRoom": [Rect2(0.6, -1.8, 7.4, 5.8), 0],
		"Hallway": [Rect2(-5.4, -3.8, 17.2, 1.8), 0],
		"EngineRoom": [Rect2(-5.4, -1.8, 5.8, 4.8), 0],
		"TorpedoRoom": [Rect2(8.2, -1.8, 3.6, 4.8), 0],
		"PickleRoom": [Rect2(-5.4, -6.8, 3.6, 2.8), 0],
		"Kitchen": [Rect2(-1.6, -6.8, 4.8, 2.8), 0],
		"Bathroom": [Rect2(3.4, -6.8, 3.6, 2.8), 0],
		"Lookout": [Rect2(0.6, -1.8, 3.6, 5.8), 1],
		"Bedroom": [Rect2(4.4, -1.8, 3.6, 5.8), 1]},
	"stairs": [{"rect": Rect2(0.6, -0.85, 1.25, 4.05), "bottom": Vector3(1.225, 0, 3.2), "top": Vector3(1.225, 3, -0.85)}],
}
# --- up to here ---
## House -> its plan.
const ALL := {"cottage": COTTAGE, "chalet": CHALET, "townhouse": TOWNHOUSE, "manor": MANOR, "lighthouse": LIGHTHOUSE, "mansion": MANSION, "toyworks": TOYWORKS, "igloo": IGLOO, "observatory": OBSERVATORY, "houseboat": HOUSEBOAT, "submarine": SUBMARINE}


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
