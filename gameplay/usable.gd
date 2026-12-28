class_name Usable
extends Node3D
## Something in the house that E works on. HouseTools finds the nearest one, and the host decides what happens.

const REACH := 1.35
## Something this much lower or higher than somebody's feet is on another floor.
const LOWEST := -0.6
const HIGHEST := 2.4

## Same number on every computer.
var index := 0
## What "state" means is up to each kind of thing.
var state := 0


## What E would do for this player, like "[E] climb through". Empty when it is no use to them.
func prompt(_player: Player) -> String:
	return ""


## False when the prompt only explains why it does not work.
func can_use(_player: Player) -> bool:
	return true


## Seconds E has to be held down. 0 is a tap.
func hold_seconds(_player: Player) -> float:
	return 0.0


## The state that using it asks for, or -1 when only the user themself does something.
func wanted_state(_player_id: int) -> int:
	return -1


## What everybody hears when it is used.
func sound() -> String:
	return "rustle"


## Host only: how loud it was.
func noise(_is_sneaking: bool) -> float:
	return 0.0


## Happens on the computer of whoever used it.
func used_by(_player: Player) -> void:
	pass


## Happens for everybody.
func set_state(value: int) -> void:
	state = value


## Never through a floor or a ceiling.
func distance_to(somebody: Node3D) -> float:
	var offset := global_position - somebody.global_position
	if offset.y < LOWEST or offset.y > HIGHEST:
		return INF
	offset.y = 0.0
	return offset.length()
