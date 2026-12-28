class_name CreakyBoard
extends Node3D
## A loose floorboard. Walk over it and it creaks; sneak and it only whispers.

const MeshKit := preload("res://world/lib/mesh_kit.gd")
const SIZE := Vector2(0.95, 0.32)
const LOUD := 15.0
const SOFT := 2.0

var _on_it := {}


func _ready() -> void:
	var kit := MeshKit.new(hash(position))
	for i in 2:
		var z := (i - 0.5) * 0.155
		kit.box("wood", Vector3(SIZE.x - 0.12 * i, 0.012, 0.145), Vector3(0.05 * i, 0.008, z), Color("8a5a34"), 0.004, Vector3(0, 1.6 - 3.0 * i, 0.5 - i))
		for side: float in [-0.4, 0.38]:
			kit.cylinder("metal", 0.009, 0.007, 0.004, Vector3(side, 0.015, z), Color("4a4a52"), 8)
	kit.commit(self)


## Host only. Returns the noise of anybody who just stepped on it.
func step_noise(everyone: Array[Node3D]) -> float:
	var loudest := 0.0
	for somebody in everyone:
		var at := to_local(somebody.global_position)
		var is_on := absf(at.x) < SIZE.x / 2.0 + 0.1 and absf(at.z) < SIZE.y / 2.0 + 0.1 and absf(at.y) < 0.4
		if is_on and not _on_it.has(somebody):
			loudest = maxf(loudest, SOFT if somebody.is_sneaking else LOUD)
		if is_on:
			_on_it[somebody] = true
		else:
			_on_it.erase(somebody)
	return loudest
