extends Control
## Start menu: how to play on the left, your burglar on the right. Click them to change clothes.

const LOOK_AWAY := deg_to_rad(-3.0)
const SWAY := deg_to_rad(0.8)
const ZOOM_SECONDS := 0.65
## Where the wardrobe camera looks for each kind of clothing: at the "head" or at "all" of the burglar, how far above the
## middle of that, how much fits (both in heights of it), and how far the burglar turns.
const CLOSE_UPS := {"hat": ["head", 0.37, 2.85, 0.25], "face": ["head", 0.19, 2.45, 0.12], "outfit": ["all", 0.05, 1.63, 0.25], "back": ["all", 0.05, 1.63, PI - 0.6]}
## Every model of a burglar is shown this tall in the menu.
const TALL := 1.56
const EDGE := 32
const GOLD := UiLook.SUN
const CORAL := UiLook.CORAL
## How wide the signs are, and the sheet of paper below them on the pages that need room.
const SIGNS := 404.0
const WIDE := 604.0
const WIDE_PAGES: Array[String] = ["trophies", "settings"]
const SHEET_HEIGHT := 314.0
const LIGHT := 5.0
const SPLASH_SECONDS := 2.0
const INTRO := "res://movies/intro.tscn"

## What the burglar does while the mouse is on a sign: gesture and mood.
const REACTIONS := {"play": ["cheer", "happy"], "single": ["cheer", "happy"], "multi": ["wave", "happy"], "trophies": ["cheer", "happy"], "skills": ["", "sly"], "shop": ["", "sly"], "settings": ["", "worried"], "quit": ["scared", "scared"]}
## How far the camera looks aside on every page.
const LEANS := {"single": 0.0, "multi": 0.03, "trophies": -0.03, "settings": -0.015}

static var _splash_shown := false
## The menu opens where you left to play.
static var _last_tab := "single"

var _time := 0.0
var _is_dressing := false
## 0 is the normal menu, 1 is close to the burglar.
var _zoom := 0.0
var _look_height := 1.5
var _look_size := 1.3
var _turn := 0.0
var _worn := {}
var _wave := 0.0
var _pointed_at := ""
var _lean := 0.0
var _lean_goal := 0.0
## What is moving right now -> its tween.
var _moves := {}
## Holds the burglar and the lights on them.
var _stage := Node3D.new()
var _avatar := Avatar.new()
var _key_light: SpotLight3D
var _touch := Button.new()
var _hint := Label.new()
var _drag_hint := Label.new()
var _shade := TextureRect.new()
var _tabs := {}
var _skills_button: SignButton
var _sheet := PanelContainer.new()
## Where the free room for the burglar starts. Glides when the sheet gets wider.
var _free_from := EDGE + SIGNS
var _mugshot := Mugshot.new()
var _pages := {}
var _address := LineEdit.new()
var _status := Label.new()
var _side := VBoxContainer.new()
var _money: Label
var _wardrobe := WardrobePanel.new()
var _corner_logo := _logo()
var _sounds := SoundBox.new()

@onready var _camera: Camera3D = $Camera
@onready var _camera_home := _camera.position


func _ready() -> void:
	add_to_group("low_toasts")
	Pointer.play_with(Input.MOUSE_MODE_VISIBLE)
	add_child(_sounds)
	_sounds.start_loop("menu_music", -12.0)
	_sounds.start_loop("night_ambience", -20.0)
	_add_shade()
	_add_burglar()
	_add_left_side()
	_add_wardrobe()
	_add_corner_logo()
	Net.failed.connect(_on_failed)
	show_tab(_last_tab)
	if Net.message != "":
		_on_failed(Net.message)
		Net.message = ""
	if _splash_shown:
		_slide_in()
	else:
		_splash_shown = true
		_show_splash()


func _process(delta: float) -> void:
	_time += delta
	_free_from = lerpf(_free_from, _side.get_rect().end.x, 1.0 - exp(-9.0 * delta))
	_place_camera()
	var is_waving := not _is_dressing and (_touch.is_hovered() or fmod(_time, 11.0) > 9.4)
	_wave = move_toward(_wave, float(is_waving), delta * 4.0)
	var reaction: Array = ["wave", "happy"] if _wave > 0.0 else REACTIONS.get(_pointed_at if not _is_dressing else "", ["", "calm"])
	_avatar.one_arm = reaction[0] == "wave"
	_avatar.gesture = reaction[0]
	_avatar.face.mood = reaction[1]
	_lean = lerpf(_lean, _lean_goal, 1.0 - exp(-4.0 * delta))
	_avatar.face.target = _burglar_looks_at()
	_avatar.animate(delta, 0.0)
	_key_light.light_energy = move_toward(_key_light.light_energy, LIGHT * (1.7 if _touch.is_hovered() else 1.0), delta * 20.0)


## Follows the mouse with their eyes.
func _burglar_looks_at() -> Vector3:
	if _is_dressing:
		return _camera.global_position if absf(_turn) < 1.2 else Vector3.INF
	return _camera.project_position(get_viewport().get_mouse_position(), 1.6)


func _unhandled_input(event: InputEvent) -> void:
	if not _is_dressing:
		if event.is_action_pressed("ui_cancel"):
			show_tab(_last_tab)
		return
	if event.is_action_pressed("ui_cancel"):
		close_wardrobe()
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_stop("turn")
		_turn += event.relative.x * 0.01


## Opens "single", "multi", "trophies" or "settings".
func show_tab(id: String) -> void:
	if _pages[id].visible:
		_tabs[id].set_pressed_no_signal(true)
		return
	if _sheet.is_inside_tree() and _sheet.modulate.a > 0.0 and _side.modulate.a == 1.0:
		_sounds.play("whoosh", -20.0)
	for other in _pages:
		_pages[other].visible = other == id
		_tabs[other].set_pressed_no_signal(other == id)
	if id in ["single", "multi"]:
		_last_tab = id
	_lean_goal = LEANS[id]
	_sheet.add_theme_stylebox_override("panel", _paper_for(id))
	_sheet.custom_minimum_size.x = WIDE if id in WIDE_PAGES else SIGNS
	_side.offset_right = EDGE + _sheet.custom_minimum_size.x
	# A new sheet is pushed in from the left.
	_sheet.modulate.a = 0.0
	_slide(_sheet, Vector2(-46, 0), true, 0.32)
	_sheet.offset_transform_rotation = -0.03
	_tween_to("tilt", _sheet, "offset_transform_rotation", 0.0, 0.5, Tween.TRANS_BACK)


## Every page is on its own kind of paper.
func _paper_for(id: String) -> CutPaper:
	var paper := CutPaper.make(UiLook.PAPER, 18, 16)
	paper.tape = ["tl", "tr"]
	paper.shadow = 7.0
	match id:
		"single":
			paper.color = Color("f0dcae")
			paper.behind = [Color("fffaf0")]
			paper.stain = Vector2(0.86, 0.2)
		"multi":
			paper.lines = 23.0
			paper.lines_from = 30.0
		"trophies":
			paper.color = Color("ecd9b4")
			paper.behind = [Color("d6bd8e"), Color("e3cda3")]
			paper.set_content_margin_all(12)
			paper.content_margin_top = 15
		"settings":
			paper.fold = 20.0
			paper.content_margin_top = 18
	return paper


func play_alone() -> void:
	Net.play_alone()
	if Career.seen_intro:
		Net.go_to_street()
	else:
		Settings.curtain.change_scene(INTRO)


func watch_intro() -> void:
	load("res://movies/intro.gd").is_rerun = true
	Settings.curtain.change_scene(INTRO)


func host() -> void:
	var problem := Net.host()
	if problem == "":
		Net.go_to_street()
	else:
		_show_status(problem, true)


func join() -> void:
	Career.last_address = _address.text.strip_edges().left(64)
	Career.save()
	var problem := Net.join(_address.text)
	_show_status("Knocking on the door..." if problem == "" else problem, problem != "")


func open_skills() -> void:
	var tree := SkillTree.new()
	tree.closed.connect(_name_skills)
	add_child(tree)


func open_shop() -> void:
	var shop := ShopScreen.new()
	shop.bought.connect(func(): _money.text = "$%d" % Career.money)
	shop.closed.connect(_wardrobe.put_back)
	add_child(shop)


## The red dots on the signs.
func _name_skills() -> void:
	_skills_button.badge = maxi(0, Skills.points())
	_tabs["trophies"].badge = Trophies.waiting()


func open_wardrobe() -> void:
	if _is_dressing:
		return
	_is_dressing = true
	get_viewport().gui_release_focus()
	_touch.hide()
	_sounds.play("whoosh", -8.0)
	_tween_to("zoom", self, "_zoom", 1.0)
	_slide(_side, Vector2(-120, 0), false)
	_slide(_corner_logo, Vector2(0, -60), false)
	_slide(_wardrobe, Vector2(120, 0), true)
	_wardrobe.open("hat")


## Clothes that were only tried on stay behind.
func close_wardrobe() -> void:
	if not _is_dressing:
		return
	_is_dressing = false
	_wardrobe.put_back()
	_touch.show()
	_sounds.play("whoosh", -10.0)
	_turn = wrapf(_turn, -PI, PI)
	_tween_to("zoom", self, "_zoom", 0.0)
	_tween_to("turn", self, "_turn", 0.0)
	_slide(_side, Vector2(-120, 0), true)
	_slide(_corner_logo, Vector2(0, -60), true)
	_slide(_wardrobe, Vector2(120, 0), false)


func _on_failed(why: String) -> void:
	close_wardrobe()
	show_tab("multi")
	_show_status(why, true)


func _show_status(text: String, is_bad := false) -> void:
	_status.text = text
	_status.add_theme_color_override("font_color", UiLook.BLOOD if is_bad else UiLook.FADED)


## Moves between the menu view and the close-up. Works for any window size.
func _place_camera() -> void:
	_camera.transform = Transform3D(Basis(Vector3.UP, LOOK_AWAY), _camera_home)
	# The burglar stands on the street, in the middle of the free space on the right.
	var free_x := (_free_from + size.x) / 2.0 + 10.0
	var ray := _camera.project_ray_normal(Vector2(free_x, size.y * 0.94))
	_stage.position = _camera_home - ray * _camera_home.y / ray.y
	var head := _camera.unproject_position(_stage.position + Vector3.UP * 1.95)
	_touch.size = Vector2(0.42, 0.86) * size.y
	_touch.position = Vector2(head.x - _touch.size.x / 2.0, size.y * 0.97 - _touch.size.y)

	var distance := _look_size / 2.0 / tan(deg_to_rad(_camera.fov / 2.0))
	var aside := (0.5 - _wardrobe.position.x / 2.0 / size.x) * _look_size * size.x / size.y
	var close := _stage.position + Vector3.UP * _look_height * _avatar.build.y + _camera.basis * Vector3(aside, 0, distance)
	_camera.position = _camera_home.lerp(close, _zoom)
	_camera.rotation.y += (_lean + SWAY * sin(_time * 0.35)) * (1.0 - _zoom)

	var to_camera := _camera_home - _stage.position
	_avatar.rotation.y = lerp_angle(atan2(to_camera.x, to_camera.z), LOOK_AWAY, _zoom) + _turn + 0.08 * sin(_time * 0.7)
	_shade.modulate.a = 1.0 - _zoom
	_hint.modulate.a = 1.0 - _zoom
	# Above the head, but not over the logo.
	_hint.position.x = minf((_touch.size.x - _hint.size.x) / 2.0, _corner_logo.position.x - 6.0 - _hint.size.x - _touch.position.x)
	_drag_hint.modulate.a = _zoom
	_drag_hint.position = Vector2((_wardrobe.position.x - _drag_hint.size.x) / 2.0, size.y - 52.0)
	_camera.attributes.dof_blur_amount = 0.03 + 0.05 * _zoom


func _add_burglar() -> void:
	add_child(_stage)
	_stage.add_child(_avatar)
	_stage.scale = Vector3.ONE * TALL / Mugshot.measure()["all"].end.y
	_avatar.set_look(Career.look)
	_key_light = _add_light(Vector3(-1.5, 2.4, 2.4), Color(1, 0.88, 0.72), LIGHT)
	_add_light(Vector3(1.6, 2.2, -1.6), Color(0.55, 0.65, 1), 9.0)

	_touch.name = "Burglar"
	_touch.theme_type_variation = "Ghost"
	_touch.focus_mode = Control.FOCUS_NONE
	_touch.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_touch.pressed.connect(open_wardrobe)
	add_child(_touch)
	_hint.text = "Click to customize"
	_hint.theme_type_variation = "Hint"
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_touch.add_child(_hint)
	_drag_hint.text = "Drag to turn"
	_drag_hint.theme_type_variation = "Hint"
	_drag_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_drag_hint)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_touch.mouse_entered.connect(func():
		_hint.theme_type_variation = "HintOn"
		_hop(0.95))
	_touch.mouse_exited.connect(func(): _hint.theme_type_variation = "Hint")


func _add_light(from: Vector3, color: Color, energy: float) -> SpotLight3D:
	var light := SpotLight3D.new()
	light.light_color = color
	light.light_energy = energy
	light.spot_range = 6.0
	light.spot_angle = 26.0
	light.shadow_enabled = true
	light.shadow_bias = 0.06
	light.shadow_normal_bias = 3.0
	light.shadow_blur = 2.0
	_stage.add_child(light)
	light.look_at_from_position(from, Vector3.UP * 0.95)
	return light


## Darkens the left of the street, so the text stands out.
func _add_shade() -> void:
	var colors := Gradient.new()
	colors.offsets = [0.0, 0.5]
	colors.colors = [Color(0.03, 0.03, 0.04, 0.85), Color(0.03, 0.03, 0.04, 0)]
	var texture := GradientTexture2D.new()
	texture.gradient = colors
	_shade.texture = texture
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shade)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _add_left_side() -> void:
	_side.add_theme_constant_override("separation", 8)
	_side.custom_minimum_size.x = SIGNS
	add_child(_side)
	_side.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	_side.offset_left = EDGE
	_side.alignment = BoxContainer.ALIGNMENT_CENTER
	_side.add_child(_title())
	for tab in [["single", "Single Player", "one", -0.012], ["multi", "Multiplayer", "crew", 0.009]]:
		var sign_post := _tab(tab[0], SignButton.new(tab[1], tab[2], true, "BigTab"))
		sign_post.hang = tab[3]
		sign_post.has_strings = tab[0] == "multi"
		sign_post.custom_minimum_size.x = SIGNS
		sign_post.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_side.add_child(sign_post)

	_sheet.custom_minimum_size = Vector2(SIGNS, SHEET_HEIGHT)
	_sheet.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_side.add_child(_sheet)
	_pages = {"single": _single_page(), "multi": _multi_page(), "settings": _settings_page(), "trophies": TrophyPage.new()}
	_pages["trophies"].collected.connect(func():
		_sounds.play("cash")
		_hop(0.85)
		_name_skills()
		_money.text = "$%d" % Career.money)
	for id in _pages:
		_pages[id].hide()
		_sheet.add_child(_pages[id])

	var bottom := _row(8)
	bottom.custom_minimum_size.x = SIGNS
	bottom.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_side.add_child(bottom)
	_skills_button = SignButton.new("Skills", "skills")
	_skills_button.name = "Skills"
	_skills_button.pressed.connect(open_skills)
	var shop := SignButton.new("Shop", "shop")
	shop.pressed.connect(open_shop)
	var quit := SignButton.new("Quit", "quit")
	quit.pressed.connect(get_tree().quit)
	for small: SignButton in [_tab("trophies", SignButton.new("Trophies", "trophy")), _skills_button, shop, _tab("settings", SignButton.new("Settings", "settings")), quit]:
		small.hang = 0.016 * sin(bottom.get_child_count() * 2.3 + 0.6)
		small.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bottom.add_child(small)
	_name_skills()
	for named: Array in [[_skills_button, "skills"], [shop, "shop"], [quit, "quit"]]:
		_react_to(named[0], named[1])


## Your burglar notices what you point at.
func _react_to(button: Button, what: String) -> void:
	button.mouse_entered.connect(func(): _pointed_at = what)
	button.mouse_exited.connect(func():
		if _pointed_at == what:
			_pointed_at = "")


## "THE BURGLARS", corrected by somebody in a hurry.
func _title() -> Control:
	var title := VBoxContainer.new()
	title.add_theme_constant_override("separation", -20)
	title.add_child(_big_text("THE", 30, Color.WHITE))
	var row := _row(2)
	title.add_child(row)
	var un := _big_text("UN-", 46, CORAL)
	un.offset_transform_enabled = true
	un.offset_transform_rotation = deg_to_rad(-9.0)
	row.add_child(un)
	row.add_child(_big_text("BURGLARS", 46, GOLD))
	return title


## The case file of your burglar.
func _single_page() -> Control:
	var page := _page()
	var top := _row(18)
	page.add_child(top)
	top.add_child(_mugshot)
	_mugshot.offset_transform_enabled = true
	_mugshot.offset_transform_rotation = -0.05
	_mugshot.take(Career.look)
	var verdict := InkStamp.new("NOT GUILTY", UiLook.BLOOD, 14, -0.2)
	verdict.position = Vector2(14, 84)
	_mugshot.add_child(verdict)
	var facts := VBoxContainer.new()
	facts.add_theme_constant_override("separation", 1)
	facts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(facts)
	for fact in [["job", "Job", str(Career.round_number)], ["money", "Money", "$%d" % Career.money], ["house", "Houses", "%d / %d" % [Career.house_count(), Houses.ALL.size()]], ["star", "Stars", "%d / %d" % [Career.star_count(), Houses.ALL.size() * 3]]]:
		var value := _fact(facts, fact[0], fact[1], fact[2])
		if fact[1] == "Money":
			_money = value
	if Career.round_number == 1:
		var about := UiLook.ink_label("Sneak in at night and put the stolen things back exactly where the photo shows them.", 15, UiLook.INK, false)
		about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		page.add_child(about)
	else:
		page.add_child(XpBar.new(Career.xp, 0))
	var play := SignButton.new("Play" if Career.round_number == 1 else "Continue", "play", true, "Gold")
	play.name = "Play"
	play.pressed.connect(play_alone)
	_react_to(play, "play")
	play.icon_picture.paint(UiLook.INK, Color("ee5a45"))
	play.custom_minimum_size.y = 64
	play.add_theme_font_size_override("font_size", 27)
	play.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var buttons := _row(10)
	buttons.add_child(play)
	if Career.seen_intro:
		var movie := SignButton.new("Intro", "movie")
		movie.name = "Intro"
		movie.tooltip_text = "Watch the intro movie again"
		movie.pressed.connect(watch_intro)
		buttons.add_child(movie)
	page.add_child(buttons)
	return page


## A line in the case file: picture, word and number over a dotted line. Returns the label of the number.
func _fact(parent: Control, picture: String, title: String, text: String) -> Label:
	var row := _row(9)
	row.custom_minimum_size.y = 36
	row.draw.connect(func():
		var x := 0.0
		while x < row.size.x:
			row.draw_rect(Rect2(x, row.size.y - 2.0, 3.0, 2.0), Color(UiLook.KRAFT_EDGE, 0.38))
			x += 7.0)
	parent.add_child(row)
	var icon := UiIcon.new(picture, 25, UiLook.INK, UiLook.SUN)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)
	var words := UiLook.ink_label(title, 16, UiLook.FADED, false)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(words)
	var value := UiLook.ink_label(text, 21, UiLook.LEAF if picture == "money" else UiLook.INK)
	row.add_child(value)
	return value


func _multi_page() -> Control:
	var page := _page()
	var name_row := _row(10)
	page.add_child(name_row)
	name_row.add_child(UiLook.ink_label("Your name", 17))
	var player_name := LineEdit.new()
	player_name.text = Career.player_name
	player_name.max_length = 16
	player_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_name.text_changed.connect(func(text: String):
		Career.player_name = text.strip_edges() if text.strip_edges() != "" else "Burglar"
		Career.save())
	name_row.add_child(player_name)
	var choices := _row(12)
	page.add_child(choices)
	choices.add_child(_choice("Your place", "Friends come to you", "house", Color("d7efd6"), _button("Host a game", host, "Gold")))
	var visit := VBoxContainer.new()
	visit.add_theme_constant_override("separation", 7)
	_address.text = Career.last_address
	_address.secret = Career.hides_address
	_address.add_to_group("addresses")
	visit.add_child(_address)
	visit.add_child(_button("Join", join, "Gold"))
	choices.add_child(_choice("Their place", "Type their address", "crew", Color("fbdcd0"), visit))
	_address.placeholder_text = "192.168..."
	_address.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_address.text_submitted.connect(func(_text): join())
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status.custom_minimum_size.y = 40
	_status.add_theme_font_size_override("font_size", 15)
	page.add_child(_status)
	_show_status("Up to %d burglars on the same Wi-Fi." % Net.MAX_PLAYERS)
	return page


## A colored note with a picture, a title, a line of help and something to click.
func _choice(title: String, about: String, picture: String, color: Color, action: Control) -> Control:
	var card := PanelContainer.new()
	var look := CutPaper.make(color, 10, 10)
	look.content_margin_top = 13
	look.tape = ["top"]
	look.edge = color.darkened(0.45)
	look.shadow = 4.0
	card.add_theme_stylebox_override("panel", look)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size.x = 174
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	card.add_child(box)
	var icon := UiIcon.new(picture, 34)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	for line: Label in [UiLook.ink_label(title, 19), UiLook.ink_label(about, 14, UiLook.FADED, false)]:
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(line)
	action.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	box.add_child(action)
	return card


func _settings_page() -> Control:
	var page := _row(20)
	var left := _page()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(left)
	left.add_child(_heading("Settings"))
	left.add_child(SettingsBox.new())
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(gap)
	var again := _button("Start over", Callable(), "Poor")
	again.pressed.connect(func():
		if again.text == "Start over":
			again.text = "Lose everything? Click again"
		else:
			Career.reset()
			get_tree().reload_current_scene())
	left.add_child(again)
	page.add_child(VSeparator.new())
	var right := _page()
	page.add_child(right)
	right.add_child(_heading("Keys"))
	right.add_child(ControlsList.new(14))
	return page


func _heading(text: String) -> Label:
	return UiLook.ink_label(text, 21, UiLook.RUST)


func _add_wardrobe() -> void:
	add_child(_wardrobe)
	_wardrobe.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_wardrobe.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_wardrobe.grow_vertical = Control.GROW_DIRECTION_BOTH
	_wardrobe.offset_right = -EDGE
	_wardrobe.modulate.a = 0.0
	_wardrobe.hide()
	_wardrobe.look_changed.connect(_dress)
	_wardrobe.slot_opened.connect(_frame)
	_wardrobe.closed.connect(close_wardrobe)
	_wardrobe.bought.connect(func():
		_sounds.play("cash")
		_hop(0.85))
	_wardrobe.too_expensive.connect(func(): _sounds.play("locked"))


func _dress(look: Dictionary) -> void:
	if look != _worn:
		_worn = look.duplicate()
		_mugshot.take(Career.look)
		_avatar.set_look(look)
		_hop(0.92)


## Squashes the burglar for a moment.
func _hop(height: float) -> void:
	_avatar.scale = _avatar.build * Vector3(2.0 - height, height, 2.0 - height)
	_tween_to("hop", _avatar, "scale", _avatar.build, 0.6, Tween.TRANS_ELASTIC)


## Points the camera at the part of the burglar that is being dressed.
func _frame(slot: String) -> void:
	_turn = wrapf(_turn, -PI, PI)
	var spot: Array = CLOSE_UPS[slot]
	var box: AABB = Mugshot.measure()[spot[0]]
	var grow := _stage.scale.x
	_tween_to("height", self, "_look_height", (box.get_center().y + box.size.y * spot[1]) * grow)
	_tween_to("size", self, "_look_size", maxf(box.size.y * spot[2], box.size.x * 1.9) * grow)
	_tween_to("turn", self, "_turn", spot[3])


func _add_corner_logo() -> void:
	add_child(_corner_logo)
	_corner_logo.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_corner_logo.offset_left = -EDGE - 150
	_corner_logo.offset_right = -EDGE
	_corner_logo.offset_top = 14
	_corner_logo.offset_bottom = 134


func _show_splash() -> void:
	var cover := ColorRect.new()
	cover.color = Color("17131a")
	cover.focus_mode = Control.FOCUS_ALL
	add_child(cover)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.grab_focus()
	var logo := _logo()
	cover.add_child(logo)
	logo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 70)
	var tween := cover.create_tween()
	tween.tween_property(logo, "modulate:a", 1.0, 0.35).from(0.0)
	tween.tween_interval(SPLASH_SECONDS)
	tween.tween_callback(_slide_in)
	tween.tween_property(cover, "modulate:a", 0.0, 0.4)
	tween.tween_callback(cover.queue_free)
	cover.gui_input.connect(func(event):
		if (event is InputEventMouseButton or event is InputEventKey) and event.pressed:
			tween.custom_step(SPLASH_SECONDS + 0.35))


func _slide_in() -> void:
	_side.modulate.a = 0.0
	_slide(_side, Vector2(-90, 0), true)


## Fades a panel in from aside, or out to it. Panels that are leaving cannot be clicked.
func _slide(what: Control, aside: Vector2, is_coming: bool, seconds := ZOOM_SECONDS) -> void:
	what.offset_transform_enabled = true
	what.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_ENABLED if is_coming else Control.MOUSE_BEHAVIOR_DISABLED
	if is_coming:
		what.show()
		if what.modulate.a == 0.0:
			what.offset_transform_position = aside
	var tween := _tween_to(what, what, "offset_transform_position", Vector2.ZERO if is_coming else aside, seconds)
	tween.parallel().tween_property(what, "modulate:a", float(is_coming), seconds * 0.7)
	if not is_coming:
		tween.tween_callback(what.hide)


## Replaces whatever was still moving under the same name.
func _tween_to(id: Variant, what: Object, property: String, value: Variant, seconds := ZOOM_SECONDS, feel := Tween.TRANS_CUBIC) -> Tween:
	_stop(id)
	_moves[id] = create_tween().set_trans(feel).set_ease(Tween.EASE_OUT)
	_moves[id].tween_property(what, property, value, seconds)
	return _moves[id]


func _stop(id: Variant) -> void:
	if _moves.has(id):
		_moves[id].kill()


func _logo() -> TextureRect:
	var logo := TextureRect.new()
	logo.texture = preload("res://main/logos/afterblitz.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return logo


func _tab(id: String, tab: SignButton) -> SignButton:
	tab.pressed.connect(show_tab.bind(id))
	tab.toggle_mode = true
	_react_to(tab, id)
	_tabs[id] = tab
	return tab


func _page() -> VBoxContainer:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 10)
	page.alignment = BoxContainer.ALIGNMENT_CENTER
	return page


func _row(gap: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", gap)
	return row


## Styles are in ui_theme.tres and UiLook.dress_theme().
func _button(text: String, action := Callable(), style := "") -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = style
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 42
	button.add_theme_font_size_override("font_size", 17)
	if action.is_valid():
		button.pressed.connect(action)
	return button


func _text(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _big_text(text: String, font_size: int, color: Color) -> Label:
	var label := _text(text, font_size, color)
	label.theme_type_variation = "Title"
	return label
