@tool
extends "res://world/lib/piece.gd"
## Sash window with sill and curtains. The lower half slides up. Origin is the middle of the hole, the room is at +Z.

const H := 1.3

@export var width := 1.9
@export var curtain_color := Color("8c3b32")
@export var curtains := true
@export var valance := true
const SLIDE := 0.56

## 0 is shut, 1 is open.
var openness := 0.0:
	set(value):
		openness = value
		if _sash:
			_sash.position.y = openness * SLIDE

var _sash: Node3D


func _build() -> void:
	var trim := Color("e2d7c2")
	var w := width
	for side: float in [-1.0, 1.0]:
		kit.box("paint", Vector3(0.1, H + 0.2, 0.05), Vector3((w / 2 + 0.05) * side, 0, 0.02), trim, 0.01)
		kit.box("paint", Vector3(0.05, H, 0.07), Vector3((w / 2 - 0.025) * side, 0, -0.05), trim, 0.006)
	kit.box("paint", Vector3(w + 0.24, 0.12, 0.06), Vector3(0, H / 2 + 0.06, 0.02), trim, 0.012)
	kit.box("paint", Vector3(w + 0.26, 0.045, 0.2), Vector3(0, -H / 2, 0.0), trim, 0.012)
	kit.box("paint", Vector3(w, 0.05, 0.07), Vector3(0, H / 2 - 0.025, -0.05), trim, 0.006)
	_pane(kit, 0.02, H / 2 - 0.05, -0.085)
	if is_instance_valid(_sash):
		_sash.free()
	_sash = Node3D.new()
	add_child(_sash, false, Node.INTERNAL_MODE_BACK)
	var sash_kit := MeshKit.new(3)
	_pane(sash_kit, -H / 2 + 0.03, 0.05, -0.045)
	for side: float in [-0.25, 0.25]: # finger lifts
		sash_kit.box("metal", Vector3(0.09, 0.02, 0.03), Vector3(side * w, -H / 2 + 0.06, -0.015), BRASS, 0.006)
	sash_kit.commit(_sash)
	openness = openness
	if curtains:
		_curtains()


## One half of the window: a frame with panes between y0 and y1.
func _pane(to: MeshKit, y0: float, y1: float, z: float) -> void:
	var trim := Color("e2d7c2")
	var w := width - 0.1
	var middle := (y0 + y1) / 2.0
	for y: float in [y0 + 0.025, y1 - 0.025]:
		to.box("paint", Vector3(w, 0.05, 0.035), Vector3(0, y, z), trim, 0.006)
	for side: float in [-1.0, 1.0]:
		to.box("paint", Vector3(0.05, y1 - y0, 0.035), Vector3((w / 2 - 0.025) * side, middle, z), trim, 0.006)
	var count := maxi(2, roundi(w / 0.45))
	for i in range(1, count):
		to.box("paint", Vector3(0.022, y1 - y0, 0.026), Vector3(w * (float(i) / count - 0.5), middle, z), trim, 0.004)
	to.quad("glass", Vector2(w, y1 - y0), Vector3(0, middle, z))


func _curtains() -> void:
	var reach := width / 2 + 0.33
	var rod_y := H / 2 + 0.17
	kit.rod("metal", Vector3(-reach - 0.07, rod_y, 0.12), Vector3(reach + 0.07, rod_y, 0.12), 0.014, BRASS)
	for side: float in [-1.0, 1.0]:
		kit.ball("metal", 0.032, Vector3((reach + 0.09) * side, rod_y, 0.12), BRASS)
		kit.rod("metal", Vector3((reach - 0.08) * side, rod_y, 0.0), Vector3((reach - 0.08) * side, rod_y, 0.12), 0.009, BRASS)
		var full := 0.26 * width
		var hang := func(u: float, v: float) -> Vector3:
			# gathered by a tie-back two thirds of the way down
			var pinch := exp(-pow((v - 0.68) / 0.2, 2.0))
			var wide := lerpf(full, full * 0.5, pinch) + 0.05 * v
			var wave := sin(u * TAU * 5.5) * (0.035 - 0.012 * pinch) + sin(u * TAU * 2.0 + v * 3.0) * 0.012
			return Vector3(side * (reach - (1.0 - u) * wide), rod_y + 0.02 - v * 1.72, 0.12 + wave)
		kit.sheet("fabric", 54, 16, hang, curtain_color)
		kit.box("metal", Vector3(full * 0.5 + 0.05, 0.035, 0.1), Vector3((reach - full * 0.25) * side, rod_y - 1.15, 0.12), BRASS, 0.016)
	if valance:
		var swag := func(u: float, v: float) -> Vector3:
			var scallop := 0.2 + 0.05 * absf(sin(u * PI * 5.0))
			return Vector3(lerpf(-reach, reach, u), rod_y + 0.05 - v * scallop, 0.16 + 0.02 * sin(u * TAU * 24.0) * (0.4 + v))
		kit.sheet("fabric", 144, 5, swag, curtain_color.darkened(0.12))
