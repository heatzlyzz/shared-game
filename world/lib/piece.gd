@tool
extends Node3D
## Base for shapes made in code. A piece draws itself in `_build()` with `kit`,
## stands on y = 0 and faces +Z. Collision lives in the furniture scenes, not here.
## Shapes are made on load, so scenes only store positions and settings.

const MeshKit := preload("res://world/lib/mesh_kit.gd")

const WALNUT := Color("6b4128")
const OAK := Color("a06a3c")
const DARK_WOOD := Color("4a2c1d")
const CREAM := Color("d8cbb2")
const BRASS := Color("c99a4b")
const IRON := Color("2b2a2c")
const BOOK_COLORS: Array[Color] = [Color("7d2e2a"), Color("2c4a5e"), Color("3e5a3a"),
		Color("b98a3e"), Color("5b3a56"), Color("a8593a"), Color("cdbd9b"), Color("27363f"),
		Color("8a6a4a"), Color("4f7672")]

var kit: MeshKit
var _built: Array[Node] = []


func _ready() -> void:
	rebuild()


func rebuild() -> void:
	for child in _built:
		if is_instance_valid(child):
			child.free()
	_built.clear()
	kit = MeshKit.new(hash(String(name)))
	_build()
	_built.append_array(kit.commit(self))
	if not _built.is_empty():
		_finish(_built[0] as MeshInstance3D)


func _build() -> void:
	pass


## Last touches once the mesh exists.
func _finish(_mesh: MeshInstance3D) -> void:
	pass


## Row of books from x0 to x1, standing on height y with spines at z.
func books(x0: float, x1: float, y: float, z: float, max_height := 0.3, random_seed := 1) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = random_seed
	var x := x0
	while true:
		var w := rng.randf_range(0.022, 0.05)
		if x + w > x1:
			break
		var h := rng.randf_range(0.68, 1.0) * max_height
		var d := rng.randf_range(0.15, 0.2)
		var color := BOOK_COLORS[rng.randi() % BOOK_COLORS.size()]
		var push := rng.randf_range(0.0, 0.025)
		var center := Vector3(x + w * 0.5, y + h * 0.5, z - d * 0.5 - push)
		kit.box("cloth", Vector3(w - 0.002, h, d), center, color, 0.005)
		kit.box("paper", Vector3(w - 0.01, 0.004, d - 0.02), center + Vector3(0, h * 0.5, 0), CREAM, 0.0)
		var band := BRASS if color.get_luminance() < 0.4 else DARK_WOOD
		for at: float in ([0.32, 0.38, -0.36] if rng.randf() < 0.6 else [0.25]):
			kit.box("metal", Vector3(w - 0.001, 0.005, 0.004),
					center + Vector3(0, h * at, d * 0.5 - 0.0015), band, 0.0)
		x += w + 0.001


## A few books lying flat.
func book_stack(pos: Vector3, count: int, random_seed := 1) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = random_seed
	var y := pos.y
	for i in count:
		var h := rng.randf_range(0.022, 0.04)
		var size := Vector3(rng.randf_range(0.19, 0.24), h, rng.randf_range(0.14, 0.17))
		var turned := Vector3(0, rng.randf_range(-14, 14), 0)
		var at := Vector3(pos.x, y + h * 0.5, pos.z)
		kit.box("cloth", size, at, BOOK_COLORS[rng.randi() % BOOK_COLORS.size()], 0.004, turned)
		kit.box("paper", Vector3(size.x - 0.01, h - 0.01, size.z + 0.001), at, CREAM, 0.0, turned)
		y += h
	return y


func candle(pos: Vector3, height := 0.12, lit := false) -> void:
	kit.cylinder("metal", 0.04, 0.045, 0.012, pos, BRASS)
	kit.cylinder("paint", 0.022, 0.021, height, pos + Vector3.UP * 0.012, CREAM, 14)
	if lit:
		var tip := pos + Vector3.UP * (height + 0.035)
		kit.ball("glow", 0.009, tip, Color(1.0, 0.62, 0.22), Vector3(1, 2.4, 1), 8)
