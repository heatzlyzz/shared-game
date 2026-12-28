class_name ShopFront
extends Node3D
## The Crooked Crowbar from outside: the building, what is on show in its windows, and lights that never quite behave.
## Faces +Z.

const HOUSE := preload("res://world/street/models/burglar_shop.glb")
const THINGS := preload("res://world/street/models/gear.glb")
## What stands in the windows: where it is, and how large.
const ON_SHOW := {
	"lampshade": [Vector3(-2.2, 1.0, 2.42), 1.05, 0.0], "music_box": [Vector3(-1.72, 1.0, 2.5), 1.25, 0.25], "perfume": [Vector3(-1.25, 1.0, 2.44), 1.5, -0.2],
	"treats": [Vector3(1.24, 1.0, 2.42), 1.05, 0.1], "goggles": [Vector3(1.74, 1.0, 2.5), 1.3, -0.15], "oil_can": [Vector3(2.22, 1.0, 2.42), 1.1, 0.3],
}

var is_snowy := false

var _neon := OmniLight3D.new()
var _tubes: Array[StandardMaterial3D] = []
var _bulbs: Array[StandardMaterial3D] = []
var _time := randf() * 10.0


func _ready() -> void:
	var house := HOUSE.instantiate()
	Textures.dress(house, true)
	add_child(house)
	for mesh: MeshInstance3D in house.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var paint := mesh.get_active_material(i) as StandardMaterial3D
			var color := paint.resource_name
			if color.begins_with("ClayRoofPurple") and is_snowy:
				var snow := StandardMaterial3D.new()
				snow.albedo_color = Color("dfe8fa") if color == "ClayRoofPurple" else Color("c9d6f2")
				snow.roughness = 0.9
				mesh.set_surface_override_material(i, snow)
			elif color == "NeonRed" or color == "NeonGold" or color == "NeonRose" or color == "LampGlow":
				var own := paint.duplicate() as StandardMaterial3D
				own.set_meta("bright", own.emission_energy_multiplier)
				mesh.set_surface_override_material(i, own)
				(_tubes if color == "NeonRed" or color == "NeonGold" else _bulbs).append(own)
	var things := THINGS.instantiate()
	for id: String in ON_SHOW:
		var thing: Node3D = things.find_child(id, true, false)
		thing.owner = null
		thing.get_parent().remove_child(thing)
		Textures.dress(thing, true)
		var holder := Node3D.new()
		holder.position = ON_SHOW[id][0]
		holder.scale = Vector3.ONE * ON_SHOW[id][1]
		holder.rotation.y = ON_SHOW[id][2]
		holder.add_child(thing)
		add_child(holder)
	things.free()
	var words := Label3D.new()
	words.text = "THE CROOKED CROWBAR"
	words.font = UiLook.heading()
	words.font_size = 96
	words.outline_size = 18
	words.pixel_size = 0.00335
	words.modulate = Color(1.0, 0.88, 0.5)
	words.outline_modulate = Color("2a1038")
	words.position = Vector3(0, 3.12, 2.375)
	words.rotation.z = deg_to_rad(1.2)
	add_child(words)
	_neon.position = Vector3(1.4, 4.3, 3.1)
	_neon.light_color = Color(1.0, 0.25, 0.2)
	_neon.omni_range = 4.5
	add_child(_neon)
	for lamp: Array in [[Vector3(-1.72, 1.9, 2.75), 1.5, 2.2], [Vector3(1.72, 1.9, 2.75), 1.5, 2.2], [Vector3(0, 2.2, 3.4), 1.7, 5.0]]:
		var light := OmniLight3D.new()
		light.position = lamp[0]
		light.light_color = Color(1.0, 0.74, 0.42)
		light.light_energy = lamp[1]
		light.omni_range = lamp[2]
		light.distance_fade_enabled = true
		light.distance_fade_begin = 30.0
		add_child(light)


func _process(delta: float) -> void:
	_time += delta
	# The neon hums along, and has a hiccup every few seconds.
	var hiccup := fposmod(_time, 7.3)
	var on := 0.25 if hiccup < 0.07 or (hiccup > 0.16 and hiccup < 0.21) else 1.0 + 0.05 * sin(_time * 11.0)
	for tube in _tubes:
		tube.emission_energy_multiplier = tube.get_meta("bright") * on
	_neon.light_energy = 1.7 * on
	for i in _bulbs.size():
		_bulbs[i].emission_energy_multiplier = _bulbs[i].get_meta("bright") * (1.0 if (int(_time * 1.6) + i) % 2 == 0 else 0.3)
