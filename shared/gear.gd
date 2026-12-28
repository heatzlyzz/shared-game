class_name Gear
extends RefCounted
## Things from the burglar shop. Ask has() for the player here, knows() for anybody in the crew.


static func has(id: String) -> bool:
	return knows(1, id)


static func knows(_peer: int, _id: String) -> bool:
	return false
