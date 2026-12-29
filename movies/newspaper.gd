class_name Newspaper
extends PanelContainer
## The front page of the morning after, with a photo of the burglar and a note scribbled over it.

const INK := Color("2b2622")
const PAPER := Color("efe6d0")

## Larger than this does not fit between the black bars.
const MOST := Vector2(1010, 500)
const PHOTO := Vector2(300, 236)
## The last line of the page. Always something else that nobody needs to know.
const SMALL_ADS := [
	"FOR SALE: ladder, hardly used at night.", "LOST: one sock. FOUND: one sock. Not the same one.",
	"WANTED: quiet shoes. Call loudly.", "FREE to a good home: goose. Please. Anybody.",
	"LESSONS in tiptoeing. Third floor, creaky stairs.", "THE COOKIES by the window were for everybody. Thank you.",
]

var _note := Label.new()
var _is_news := false


## "news" can have a "headline", a "story" and the "note" for apologize().
func _init(look: Dictionary, news := {}) -> void:
	var paper := CutPaper.make(PAPER, 30, 18)
	paper.edge = Color("b7a988")
	paper.corner = 3.0
	paper.shadow = 14.0
	paper.behind = [Color("e2d7bc"), Color("e9dfc6")]
	add_theme_stylebox_override("panel", paper)
	_is_news = not news.is_empty()
	custom_minimum_size = Vector2(860 if _is_news else 700, 0)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 6)
	add_child(page)
	page.add_child(_print("THE GOOSE LANE GAZETTE", 42 if _is_news else 36))
	page.add_child(_rule(4))
	page.add_child(_below_title())
	page.add_child(_rule(2))
	var words: String = news.get("headline", "EVERY HOUSE ROBBED!")
	var headline := _print(words, 52 if words.length() < 23 else 40)
	headline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	headline.add_theme_constant_override("line_spacing", -8)
	page.add_child(headline)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 22)
	page.add_child(columns)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 2)
	columns.add_child(left)
	left.add_child(_photo(look))
	left.add_child(_print("Have you seen this mask?", 14, false))
	var story := _print(news["story"] if news.has("story") else "Lamps, clocks and one prize pickle are missing.\n\n\"Who steals a pickle?\" asks Grandpa Gus.\n\nThe dog saw everything. The dog got a treat. The dog says nothing.", 20 if _is_news else 18, false)
	story.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	story.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	story.size_flags_vertical = Control.SIZE_FILL
	columns.add_child(story)
	page.add_child(_rule(2))
	page.add_child(_print(SMALL_ADS[words.length() % SMALL_ADS.size()], 15, false))
	var creases := Control.new()
	creases.mouse_filter = Control.MOUSE_FILTER_IGNORE
	creases.draw.connect(_draw_creases.bind(creases))
	add_child(creases)
	_note = UiLook.label(50 if _is_news else 58, UiLook.CORAL)
	_note.add_theme_font_override("font", UiLook.handwriting())
	_note.add_theme_color_override("font_color", UiLook.BLOOD)
	_note.add_theme_color_override("font_outline_color", PAPER)
	_note.add_theme_constant_override("outline_size", 20)
	_note.text = news.get("note", "Oops. Sorry!")
	_note.offset_transform_enabled = true
	_note.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	_note.offset_transform_rotation = -0.13
	_note.offset_transform_position = Vector2(70, 105)
	_note.hide()
	add_child(_note)


## Lands on the table, spinning a little.
func arrive() -> void:
	pivot_offset = size / 2.0
	var fit := minf(1.0, minf(MOST.x / size.x, MOST.y / size.y))
	if _is_news:
		# Across the bottom of the photo, so it covers none of the words.
		_note.offset_transform_position = Vector2(30.0 + PHOTO.x / 2.0 - size.x / 2.0, size.y / 2.0 - 104.0)
	var tween := create_tween().set_parallel()
	scale = Vector2.ONE * 1.9
	modulate.a = 0.0
	rotation = -0.9
	tween.tween_property(self, "modulate:a", 1.0, 0.15)
	tween.tween_property(self, "scale", Vector2.ONE * 0.94 * fit, 0.5).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "rotation", -0.025, 0.5).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	# then drifts closer, like somebody leaning in to read
	tween.chain().tween_property(self, "scale", Vector2.ONE * fit, 4.5)


func apologize() -> void:
	_note.show()
	_note.offset_transform_scale = Vector2.ONE * 2.2
	create_tween().tween_property(_note, "offset_transform_scale", Vector2.ONE, 0.16).set_ease(Tween.EASE_IN)


## It was folded twice to fit through the letterbox.
func _draw_creases(on: Control) -> void:
	var half := on.size / 2.0
	for i in 6:
		var far := float(i) * 3.0
		on.draw_line(Vector2(-28, half.y + far), Vector2(on.size.x + 28, half.y + far), Color(0.2, 0.14, 0.08, 0.05), 3.0)
		on.draw_line(Vector2(half.x + far, -16), Vector2(half.x + far, on.size.y + 16), Color(0.2, 0.14, 0.08, 0.035), 3.0)
	on.draw_line(Vector2(-28, half.y - 2), Vector2(on.size.x + 28, half.y - 2), Color(1, 1, 1, 0.4), 2.0)
	on.draw_line(Vector2(half.x - 2, -16), Vector2(half.x - 2, on.size.y + 16), Color(1, 1, 1, 0.3), 2.0)


func _below_title() -> Control:
	var row := HBoxContainer.new()
	for words in ["Five cents", "Mostly true since 1911", "Weather: dark"]:
		var part := _print(words, 15, false)
		part.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		part.horizontal_alignment = [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][row.get_child_count()]
		row.add_child(part)
	return row


func _photo(look: Dictionary) -> Control:
	var frame := SubViewportContainer.new()
	frame.custom_minimum_size = PHOTO
	frame.stretch = true
	frame.material = ShaderMaterial.new()
	frame.material.shader = preload("res://movies/newsprint.gdshader")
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


func _rule(thick: float) -> Control:
	var line := ColorRect.new()
	line.color = INK
	line.custom_minimum_size.y = thick
	return line
