class_name AwardTable
extends Control
## The night's silly prizes: a photo of every friend, and what they won, coming down one after the other.

const STAGE := Vector2(1152, 648)
const PHOTO := Vector2(196, 176)
const FIRST := 0.55
const EACH := 0.75
const GESTURES := ["cheer", "hero"]
const WALLS := [UiLook.SKY, UiLook.PINK, UiLook.MINT, UiLook.SUN]

var _stage := Control.new()
var _burglars: Array[Avatar] = []


## "awards" is peer id -> [title, line].
func _init(awards: Dictionary, sounds: SoundBox) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(Desk.new())
	_stage.size = STAGE
	add_child(_stage)
	var title := PanelContainer.new()
	title.add_theme_stylebox_override("panel", UiLook.cardboard("sign", "normal"))
	title.add_child(UiLook.ink_label("Tonight's awards", 32))
	_stage.add_child(title)
	title.position = Vector2(576, 112) - title.get_combined_minimum_size() / 2.0
	var ids := awards.keys()
	var wide := minf(270.0, 1060.0 / ids.size())
	for i in ids.size():
		var id: int = ids[i]
		var card := _card(id, awards[id], i, wide - 20.0)
		card.position = Vector2(576.0 + (i - (ids.size() - 1) / 2.0) * wide - card.size.x / 2.0, 158.0 + 10.0 * (i % 2))
		_stage.add_child(card)
		_drop(card, FIRST + i * EACH, sounds)


static func seconds(count: int) -> float:
	return FIRST + EACH * count + 2.6


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	_stage.position = (size - STAGE) / 2.0
	for burglar in _burglars:
		burglar.animate(delta, 0.0)


func _card(id: int, award: Array, number: int, wide: float) -> Control:
	var info: Dictionary = Net.players.get(id, {"name": Career.player_name, "look": Career.look})
	var card := Control.new()
	card.size = Vector2(wide, 380)
	card.pivot_offset = Vector2(wide / 2.0, 190)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var view := _portrait(info["look"], number)
	card.add_child(view)
	var photo := Polaroid.new(info["name"], view.get_texture(), PHOTO, -2.0 if number % 2 == 0 else 1.8)
	photo.holder = "tape"
	photo.position = Vector2((wide - photo.size.x) / 2.0, 0)
	card.add_child(photo)
	var note := PanelContainer.new()
	note.add_theme_stylebox_override("panel", UiLook.paper("note"))
	note.custom_minimum_size.x = wide
	note.position = Vector2(0, 222)
	card.add_child(note)
	var lines := VBoxContainer.new()
	note.add_child(lines)
	for text: Array in [[award[0], 20, UiLook.RUST, true], [award[1], 16, UiLook.INK, false]]:
		var words := UiLook.ink_label(text[0], text[1], text[2], text[3])
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.custom_minimum_size.x = wide - 34.0
		lines.add_child(words)
	return card


func _portrait(look: Dictionary, number: int) -> SubViewport:
	var view := SubViewport.new()
	view.size = Vector2i(PHOTO * 2.0)
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = WALLS[number % WALLS.size()].darkened(0.15)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color.WHITE
	world.environment.ambient_light_energy = 0.55
	view.add_child(world)
	var burglar := Avatar.new()
	burglar.set_look(look)
	burglar.gesture = GESTURES[number % GESTURES.size()]
	burglar.face.mood = "happy"
	view.add_child(burglar)
	_burglars.append(burglar)
	var flash := DirectionalLight3D.new()
	flash.rotation = Vector3(-0.4, 0.35, 0)
	view.add_child(flash)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 1.16, 3.6)
	camera.rotation.x = -0.02
	camera.fov = 22.5
	view.add_child(camera)
	return view


func _drop(card: Control, after: float, sounds: SoundBox) -> void:
	card.modulate.a = 0.0
	card.scale = Vector2.ONE * 1.8
	var tween := card.create_tween()
	tween.tween_interval(after)
	tween.tween_property(card, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(card, "modulate:a", 1.0, 0.1)
	tween.tween_callback(func(): sounds.play("thud", -2.0, 0.1))
