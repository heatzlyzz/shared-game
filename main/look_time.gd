class_name LookTime
extends RefCounted
## The time for looking at photos again. Every room has its own, and it only runs while that room is shown.

var per_room := 5.0
## Seconds left for each room.
var left: Array[float] = []


func _init(rooms: int, seconds: float) -> void:
	per_room = seconds
	left.resize(rooms)
	left.fill(seconds)


## Uses up time of one room. Returns the room to show now, or -1 when every room is used up.
func tick(room: int, delta: float) -> int:
	left[room] = maxf(0.0, left[room] - delta)
	return room if left[room] > 0.0 else flip(room, 1, -1)


## The next room in that direction that has time left.
func flip(room: int, step: int, otherwise := 0) -> int:
	for i in range(1, left.size()):
		var other := posmod(room + step * i, left.size())
		if left[other] > 0.0:
			return other
	return otherwise


func total() -> float:
	var sum := 0.0
	for seconds in left:
		sum += seconds
	return sum
