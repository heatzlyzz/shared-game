class_name Newspaper
extends PanelContainer
## The front page of the morning after, with a photo of the burglar and a note scribbled over it.

const INK := Color("2b2622")
const PAPER := Color("efe6d0")

## Taller than this does not fit between the black bars.
const MOST_HEIGHT := 500.0
const PHOTO := Vector2(270, 230)

var _note := Label.new()
var _is_news := false


## "news" can have a "headline", a "story" and the "note" for apologize().
func _init(look: Dictionary, news := {}) -> void:
	var paper := StyleBoxFlat.new()
	paper.bg_color = PAPER
	paper.set_content_margin_all(26)
	paper.shadow_color = Color(0, 0, 0, 0.5)
	paper.shadow_size = 24
	add_theme_stylebox_override("panel", paper)
	_is_news = not news.is_empty()
	custom_minimum_size = Vector2(820 if _is_news else 660, 0)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 8)
	add_child(page)
	page.add_child(_print("THE GOOSE LANE GAZETTE", 38))
	page.add_child(_rule())
	page.add_child(_print("Five cents      Mostly true since 1911      Weather: dark", 14, false))
	page.add_child(_rule())
	var headline := _print(news.get("headline", "EVERY HOUSE ROBBED!"), 50 if String(news.get("headline", "")).length() < 22 else 36)
	headline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	headline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page.add_child(headline)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 18)
	page.add_child(columns)
	columns.add_child(_photo(look))
	var story := _print(news["story"] if news.has("story") else "Lamps, clocks and one prize pickle are missing.\n\n\"Who steals a pickle?\" asks Grandpa Gus.\n\nThe dog saw everything. The dog got a treat. The dog says nothing.", 18, false)
	story.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(story)
	_note = UiLook.label(46 if _is_news else 58, UiLook.CORAL)
	_note.add_theme_color_override("font_outline_color", PAPER)
	_note.add_theme_constant_override("outline_size", 16)
	_note.text = news.get("note", "Oops. Sorry!")
	_note.offset_transform_enabled = true
	_note.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	_note.offset_transform_rotation = -0.16
	_note.offset_transform_position = Vector2(70, 105)
	_note.hide()
	add_child(_note)


## Spins in from far away.
func arrive() -> void:
	pivot_offset = size / 2.0
	var fit := minf(1.0, MOST_HEIGHT / size.y)
	if _is_news:
		# Across the bottom of the photo, so it covers none of the words.
		_note.offset_transform_position = Vector2(26.0 + PHOTO.x / 2.0 - size.x / 2.0, size.y / 2.0 - 70.0)
	var tween := create_tween().set_parallel()
	scale = Vector2.ONE * 0.2
	rotation = -TAU * 0.75
	tween.tween_property(self, "scale", Vector2.ONE * 0.88 * fit, 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "rotation", -0.05, 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# then drifts closer, like somebody leaning in to read
	tween.chain().tween_property(self, "scale", Vector2.ONE * 0.95 * fit, 4.5)


func apologize() -> void:
	_note.show()
	_note.offset_transform_scale = Vector2.ONE * 2.2
	create_tween().tween_property(_note, "offset_transform_scale", Vector2.ONE, 0.16).set_ease(Tween.EASE_IN)


func _photo(look: Dictionary) -> Control:
	var frame := SubViewportContainer.new()
	frame.custom_minimum_size = PHOTO
	frame.stretch = true
	var view := SubViewport.new()
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	frame.add_child(view)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color(0.62, 0.62, 0.6)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color.WHITE
	world.environment.ambient_light_energy = 0.6
	# old newspapers have no colors
	world.environment.adjustment_enabled = true
	world.environment.adjustment_saturation = 0.0
	world.environment.adjustment_contrast = 1.25
	view.add_child(world)
	var burglar := Avatar.new()
	burglar.set_look(look)
	burglar.gesture = "hands_up"
	burglar.face.mood = "scared"
	burglar.rotation.y = 0.15
	view.add_child(burglar)
	for i in 30:
		burglar.animate(0.05, 0.0)
	var flash := DirectionalLight3D.new()
	flash.rotation = Vector3(-0.35, 0.25, 0)
	view.add_child(flash)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 0.96 * burglar.build.y + 0.4, 3.3)
	camera.rotation.x = -0.03
	camera.fov = 21
	view.add_child(camera)
	return frame


func _print(text: String, font_size: int, fat := true) -> Label:
	var words := UiLook.label(font_size, INK, fat)
	words.add_theme_constant_override("outline_size", 0)
	words.text = text
	return words


func _rule() -> Control:
	var line := ColorRect.new()
	line.color = INK
	line.custom_minimum_size.y = 3
	return line
