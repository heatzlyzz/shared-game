class_name GoldenGoose
extends Usable
## A goose of solid gold, somewhere in the house. Pet her once a night, softly, for some extra money.

const PAY := 15
const MODEL := preload("res://world/street/models/goose_awake.glb")

var _body: Node3D
var _time := 0.0


func _ready() -> void:
	_body = MODEL.instantiate()
	_body.scale = Vector3.ONE * 0.62
	add_child(_body)
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color("ffc23a")
	gold.metallic = 0.35
	gold.roughness = 0.3
	gold.emission_enabled = true
	gold.emission = Color("b06a10")
	gold.emission_energy_multiplier = 0.35
	for mesh: MeshInstance3D in _body.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			if mesh.mesh.surface_get_material(i).resource_name.begins_with("Feather"):
				mesh.set_surface_override_material(i, gold)


## She breathes.
func _process(delta: float) -> void:
	_time += delta
	_body.scale = Vector3(0.62, 0.62 * (1.0 + 0.035 * sin(_time * 2.2)), 0.62)


func prompt(player: Player) -> String:
	if state != 0:
		return ""
	return "[E] pet the golden goose" if player.is_sneaking else "[E] pet the golden goose (sneak, or she honks!)"


func hold_seconds(_player: Player) -> float:
	return 0.7


func wanted_state(_player_id: int) -> int:
	return 1 if state == 0 else -1


func sound() -> String:
	return "honk"


func noise(is_sneaking: bool) -> float:
	return 0.5 if is_sneaking else 22.0


## The whole crew shares the luck.
func set_state(value: int) -> void:
	var is_new := value == 1 and state == 0
	super(value)
	if not is_new:
		return
	Effects.stars(self, global_position + Vector3.UP * 0.3)
	Career.money += PAY
	Career.geese += 1
	Career.save()
	Settings.win_trophy("goose")
	if Career.geese >= 5:
		Settings.win_trophy("geese")
