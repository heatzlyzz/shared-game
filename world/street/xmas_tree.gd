class_name XmasTree
extends Node3D
## The Christmas tree on its island in the frozen pond of Mitten Peak. Its bulbs breathe in turns.
## Shake it with a snowball: snow slides off, the glass jingles and the bulbs flicker.

const MODEL := preload("res://world/street/models/xmas_tree.glb")
const BULB := preload("res://world/street/bulb.gdshader")
## Name of a bulb's surface -> where it is in the round of colours.
const TURNS := {"BulbAmber": 0.0, "BulbRed": 1.3, "BulbTeal": 2.5, "BulbPink": 3.8, "BulbBlue": 5.0}
## The boughs begin at this height and reach this far, up to the tip.
const LOW := 1.55
const TIP := 8.1
const WIDE := 2.6
const FLICKER_SECONDS := 1.5
## Words on presents: text, where, turn, size.
const LABELS := [["NOT STOLEN", Vector3(0.09, 0.595, 1.455), 1.5, 0.00115, Color(0.62, 0.12, 0.1)], ["(ask anybody)", Vector3(0.12, 0.485, 1.453), 1.5, 0.00072, Color(0.35, 0.2, 0.16)]]

## Only looks, for seeing it from far away: no lamps and no walls.
var is_far := false

var _model: Node3D
var _bulbs: Array[ShaderMaterial] = []
var _shaken := 0.0
var _swing := 0.0
var _swing_speed := 0.0
var _way := Vector3.RIGHT


func _init(from_afar := false) -> void:
	is_far = from_afar
	name = "XmasTree"


func _ready() -> void:
	_model = MODEL.instantiate()
	Textures.dress(_model, true)
	add_child(_model)
	for mesh: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var old := mesh.get_active_material(i) as BaseMaterial3D
			if TURNS.has(old.resource_name):
				var glass := ShaderMaterial.new()
				glass.shader = BULB
				glass.set_shader_parameter("color", old.albedo_color)
				glass.set_shader_parameter("phase", TURNS[old.resource_name])
				mesh.set_surface_override_material(i, glass)
				_bulbs.append(glass)
			elif old.resource_name.begins_with("Many plain"):
				# the lamps are in the middle: their light comes through the boughs
				var glowing := old.duplicate() as StandardMaterial3D
				glowing.backlight_enabled = true
				glowing.backlight = Color(0.62, 0.5, 0.34)
				mesh.set_surface_override_material(i, glowing)
	StreetSet.bring_to_life(_model, 0.003)
	if is_far:
		StreetSet.keep_cheap(_model)
		set_process(false)
		return
	# three lamps for the whole tree: a warm pool on the snow, one behind the boughs, and a little one for the star
	_lamp(Vector3(0, 1.5, 0), Color(1.0, 0.66, 0.32), 3.6, 8.5)
	_lamp(Vector3(0.05, 4.6, 0), Color(1.0, 0.7, 0.36), 3.2, 6.5)
	_lamp(Vector3(0.2, 8.6, 0.9), Color(1.0, 0.8, 0.45), 1.5, 3.2)
	for line: Array in LABELS:
		_write(line)


func _process(delta: float) -> void:
	if _shaken <= 0.0 and absf(_swing) + absf(_swing_speed) < 0.0004:
		return
	_shaken = maxf(0.0, _shaken - delta / FLICKER_SECONDS)
	for glass in _bulbs:
		glass.set_shader_parameter("shaken", minf(1.0, _shaken * 2.0))
	_swing_speed += (-90.0 * _swing - 3.2 * _swing_speed) * delta
	_swing += _swing_speed * delta
	_model.basis = Basis(_way, _swing)


## Is this point on the tree, its tub or the presents?
static func holds(at: Vector3) -> bool:
	return Vector2(at.x, at.z).length() < (1.85 if at.y < LOW else WIDE + 0.15) and at.y > 0.1 and at.y < TIP + 1.2


## A snowball landed here. `from` is where it came from, seen from there.
func knock(at: Vector3, sounds: SoundBox) -> void:
	var out := Vector3(at.x, 0, at.z).normalized()
	_way = Vector3.UP.cross(-out).normalized()
	_swing_speed = minf(_swing_speed + 0.22, 0.4)
	_shaken = 1.0
	sounds.play_at("jingle", at, -9.0, 0.06)
	# what lay on the boughs comes down on this side
	var tween := create_tween()
	for i in 5:
		var high := maxf(LOW + 0.2, at.y - 0.4 - i * 0.55)
		var side := out.rotated(Vector3.UP, sin(i * 2.4 + at.y * 9.0) * 0.5) * reach(high) * 0.95
		tween.tween_callback(func(): Effects.snow(self, Vector3(side.x, high, side.z), Vector3.DOWN + out * 0.4)).set_delay(0.09)


## How far the boughs reach at a height.
static func reach(high: float) -> float:
	return lerpf(WIDE, 0.35, clampf((high - LOW) / (TIP - LOW), 0.0, 1.0))


## Snowballs and the lost ball bounce off this. Points of a cone, wide end down.
static func shape() -> ConvexPolygonShape3D:
	var points := PackedVector3Array()
	for high: float in [LOW + 0.25, LOW + 0.7, TIP]:
		for i in 14:
			points.append(Vector3(sin(TAU * i / 14.0), 0, cos(TAU * i / 14.0)) * (reach(high) - 0.2) + Vector3.UP * high)
	var cone := ConvexPolygonShape3D.new()
	cone.points = points
	return cone


func _lamp(at: Vector3, color: Color, energy: float, far: float) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = energy
	light.omni_range = far
	light.omni_attenuation = 1.2
	light.light_volumetric_fog_energy = 0.7
	add_child(light)


func _write(line: Array) -> void:
	var words := Label3D.new()
	words.text = line[0]
	words.font = UiLook.heading()
	words.font_size = 72
	words.pixel_size = line[3]
	words.modulate = line[4]
	words.outline_size = 0
	words.shaded = true
	words.double_sided = false
	words.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	words.position = line[1]
	words.rotation = Vector3(0, deg_to_rad(line[2]), deg_to_rad(3.0))
	_model.add_child(words)
