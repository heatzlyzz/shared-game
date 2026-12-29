extends OmniLight3D
## Firelight. Only the brightness changes, so the shadow map is not redrawn.

var _time := 0.0

## How bright it is on average.
@onready var steady_energy := light_energy


func _process(delta: float) -> void:
	_time += delta
	var flicker := sin(_time * 9.1) * 0.06 + sin(_time * 14.7 + 1.3) * 0.05 + sin(_time * 3.3) * 0.08
	light_energy = steady_energy * (1.0 + flicker)
