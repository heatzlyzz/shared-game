class_name JobBoard
extends Node3D
## A wooden board in the street with two jobs that are not in any house: the Long Night, and the job of the day.

const AT := Vector3(5.0, 0, 10.6)
const TURN := -0.95
## Where to stand to read it.
const SPOT := AT + Vector3(-1.05, 0, 0.75)
const DISTANCE := 1.9
const WOOD := Color("7a4d2b")
const PAPERS := [[-0.52, Color("22285c"), "THE\nLONG\nNIGHT", "8 houses.\n3 strikes.\n0 sleep.", Color("ffd45e"), 0.03],
	[0.52, Color("f4e6c6"), "JOB OF\nTHE DAY", "", Color("a53c1c"), -0.035]]


func _init() -> void:
	position = AT
	rotation.y = TURN


func _ready() -> void:
	for x: float in [-1.12, 1.12]:
		_box(Vector3(0.12, 2.35, 0.12), Vector3(x, 1.17, 0), WOOD.darkened(0.25))
	_box(Vector3(2.12, 1.4, 0.07), Vector3(0, 1.42, 0), Color("b98a58"))
	for y: float in [0.7, 2.14]:
		_box(Vector3(2.2, 0.1, 0.13), Vector3(0, y, 0), WOOD)
	for side: float in [-1.0, 1.0]: # a small roof
		var roof := _box(Vector3(2.66, 0.05, 0.42), Vector3(0, 2.4, side * 0.17), Color("933f2c"))
		roof.rotation.x = side * 0.5
	for paper: Array in PAPERS:
		var sheet := _box(Vector3(0.88, 1.2, 0.012), Vector3(paper[0], 1.42, 0.045), paper[1])
		sheet.rotation.z = paper[5]
		_words(paper[2], Vector3(0, 0.24, 0.012), 0.0024, paper[4], sheet)
		var below: String = paper[3] if paper[3] != "" else JobOfTheDay.nice(JobOfTheDay.today()).to_upper().replace(" ", "\n")
		_words(below, Vector3(0, -0.33, 0.012), 0.0015 if paper[3] != "" else 0.0019, paper[4] if paper[3] != "" else Color("33251c"), sheet)
		var pin := MeshInstance3D.new()
		pin.mesh = SphereMesh.new()
		pin.mesh.radius = 0.028
		pin.mesh.height = 0.056
		pin.material_override = _paint(Color("e0402f"))
		pin.position = Vector3(0, 0.55, 0.02)
		sheet.add_child(pin)
	var lamp := SpotLight3D.new()
	lamp.light_color = Color(1.0, 0.86, 0.6)
	lamp.light_energy = 3.2
	lamp.spot_range = 4.0
	lamp.spot_angle = 48.0
	add_child(lamp)
	lamp.position = Vector3(0, 2.6, 1.3)
	lamp.rotation.x = -0.85
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(2.4, 2.4, 0.25)
	shape.position.y = 1.2
	wall.add_child(shape)
	add_child(wall)


func _box(size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var made := MeshInstance3D.new()
	made.mesh = BoxMesh.new()
	made.mesh.size = size
	made.material_override = _paint(color)
	made.position = at
	add_child(made)
	return made


func _paint(color: Color) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	paint.roughness = 0.85
	return paint


func _words(text: String, at: Vector3, size: float, color: Color, on: Node3D) -> void:
	var label := Label3D.new()
	label.text = text
	label.font = UiLook.heading()
	label.font_size = 80
	label.pixel_size = size
	label.modulate = color
	label.outline_size = 0
	label.line_spacing = -14.0
	label.shaded = true
	label.double_sided = false
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	label.position = at
	on.add_child(label)
