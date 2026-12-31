extends Control
## Start menu: two big signs on the left, your burglar on the right. Click them to change clothes.
## Everything else is on a big sheet of paper that comes in from the left.

const LOOK_AWAY := deg_to_rad(-3.0)
const SWAY := deg_to_rad(0.8)
const ZOOM_SECONDS := 0.65
## By then the camera is close enough to walk into the hideout.
const HIDEOUT_AFTER := 0.36
## Every model of a burglar is shown this tall in the menu.
const TALL := 1.56
const CLOSE_SIZE := 1.7
const EDGE := 32
const GOLD := UiLook.SUN
const CORAL := UiLook.CORAL
## How wide the signs are, and the big sheets.
const SIGNS := 432.0
const SHEETS := {"multi": 560.0, "trophies": 664.0, "settings": 664.0}
const SHEET_SECONDS := 0.34
const LIGHT := 5.0
const SPLASH_SECONDS := 2.0
const INTRO := "res://movies/intro.tscn"

## What the burglar does while the mouse is on a sign: gesture and mood.
const REACTIONS := {"play": ["cheer", "happy"], "single": ["cheer", "happy"], "multi": ["wave", "happy"], "trophies": ["cheer", "happy"], "skills": ["", "sly"], "shop": ["", "sly"], "settings": ["", "worried"], "quit": ["scared", "scared"]}
## How far the camera looks aside on every page.
const LEANS := {"single": 0.0, "multi": 0.03, "trophies": -0.02, "settings": -0.015}

static var _splash_shown := false
## The menu opens where you left to play.
static var _last_tab := "single"

var _time := 0.0
var _is_dressing := false
## 0 is the normal menu, 1 is close to the burglar.
var _zoom := 0.0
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
var _shade := TextureRect.new()
## The page that is open.
var _tab := ""
var _signs := {}
var _skills_button: SignButton
## Where the free room for the burglar starts. Glides when the sheet gets wider.
var _free_from := EDGE + SIGNS
var _mugshot := Mugshot.new()
var _pages := {}
var _address := LineEdit.new()
var _status := Label.new()
var _side := VBoxContainer.new()
var _money: Label
var _wardrobe := HideoutScreen.new()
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
	_free_from = lerpf(_free_from, SHEETS.get(_tab, EDGE + SIGNS), 1.0 - exp(-9.0 * delta))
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
		return _camera.global_position
	return _camera.project_position(get_viewport().get_mouse_position(), 1.6)


func _unhandled_input(event: InputEvent) -> void:
	if not _is_dressing:
		if event.is_action_pressed("ui_cancel"):
			show_tab("single")
		return
	if event.is_action_pressed("ui_cancel"):
		close_wardrobe()


## Opens "single", which is the front page, "multi", "trophies" or "settings".
func show_tab(id: String) -> void:
	if id == _tab:
		return
	if _tab != "":
		_sounds.play("whoosh", -16.0)
		_slide(_pages[_tab], _way_out(_tab), false, SHEET_SECONDS)
	_tab = id
	if id in ["single", "multi"]:
		_last_tab = id
	_lean_goal = LEANS[id]
	_slide(_pages[id], _way_out(id), true, SHEET_SECONDS)


func _way_out(id: String) -> Vector2:
	return Vector2(-SHEETS.get(id, 120.0), 0)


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
	shop.closed.connect(_show_look)
	add_child(shop)


## The red dots on the signs.
func _name_skills() -> void:
	_skills_button.badge = maxi(0, Skills.points())
	_signs["trophies"].badge = Trophies.waiting()


## Zooms in on the burglar and walks on into the hideout.
func open_wardrobe() -> void:
	if _is_dressing:
		return
	_is_dressing = true
	get_viewport().gui_release_focus()
	_touch.hide()
	_sounds.play("whoosh", -8.0)
	_tween_to("zoom", self, "_zoom", 1.0).parallel().tween_callback(func():
		if _is_dressing:
			_wardrobe.open("hat")).set_delay(HIDEOUT_AFTER)
	_slide(_pages[_tab], _way_out(_tab), false)
	_slide(_corner_logo, Vector2(0, -60), false)


func close_wardrobe() -> void:
	if not _is_dressing:
		return
	_is_dressing = false
	_wardrobe.close()
	_show_look()
	_touch.show()
	_tween_to("zoom", self, "_zoom", 0.0)
	_slide(_pages[_tab], _way_out(_tab), true)
	_slide(_corner_logo, Vector2(0, -60), true)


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

	# From here on the hideout goes on with the same view.
	var distance := CLOSE_SIZE / 2.0 / tan(deg_to_rad(_camera.fov / 2.0))
	var aside := (0.5 - (HideoutScreen.TABS + size.x - HideoutScreen.SHEET) / 2.0 / size.x) * CLOSE_SIZE * size.x / size.y
	var close := _stage.position + Vector3.UP * 0.95 + _camera.basis * Vector3(aside, 0, distance)
	_camera.position = _camera_home.lerp(close, _zoom)
	_camera.rotation.y += (_lean + SWAY * sin(_time * 0.35)) * (1.0 - _zoom)

	var to_camera := _camera_home - _stage.position
	_avatar.rotation.y = lerp_angle(atan2(to_camera.x, to_camera.z), LOOK_AWAY, _zoom) + 0.08 * sin(_time * 0.7)
	_shade.modulate.a = (1.0 - _zoom) * (1.0 if _tab == "single" else 0.4)
	_hint.modulate.a = 1.0 - _zoom
	# Above the head, but not over the logo.
	_hint.position.x = minf((_touch.size.x - _hint.size.x) / 2.0, _corner_logo.position.x - 6.0 - _hint.size.x - _touch.position.x)
	_camera.attributes.dof_blur_amount = 0.03 + 0.05 * _zoom


func _add_burglar() -> void:
	add_child(_stage)
	_stage.add_child(_avatar)
	_stage.scale = Vector3.ONE * TALL / Mugshot.measure()["all"].end.y
	_avatar.set_look(Career.look)
	_key_light = _add_light(Vector3(-1.5, 2.4, 2.4), Color(1, 0.88, 0.72), LIGHT)
	var rim := _add_light(Vector3(1.6, 2.2, -1.6), Color(0.55, 0.65, 1), 9.0)
	var words := MenuWords.new()
	words.stage = _stage
	words.sounds = _sounds
	words.lamps = [_key_light, rim]
	words.hopped.connect(_hop.bind(1.15))
	add_child(words)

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
	_side.add_theme_constant_override("separation", 14)
	_side.custom_minimum_size.x = SIGNS
	add_child(_side)
	_side.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	_side.offset_left = EDGE
	_side.offset_right = EDGE + SIGNS
	_side.alignment = BoxContainer.ALIGNMENT_CENTER
	_side.add_child(_title())
	var is_new := Career.round_number == 1
	var play := SignButton.new("Single Player", "one", true, "Gold")
	play.name = "Play"
	play.add_line("Un-burgle your first house" if is_new else "Go on with job %d" % Career.round_number, 104, 33)
	play.pressed.connect(play_alone)
	play.hang = -0.012
	_react_to(play, "play")
	_side.add_child(play)
	var multi := _tab_sign("multi", SignButton.new("Multiplayer", "crew", true, "BigTab"))
	multi.add_line("Up to %d burglars, twice the noise" % Net.MAX_PLAYERS, 90, 28)
	multi.hang = 0.008
	multi.has_strings = true
	_side.add_child(multi)
	_side.add_child(_case_file())
	_side.add_child(_small_signs())
	_pages = {"single": _side, "multi": _multi_page(), "trophies": _trophy_page(), "settings": _settings_page()}
	for id: String in _pages:
		_pages[id].hide()
		_pages[id].modulate.a = 0.0
		if _pages[id] is SideSheet:
			_pages[id].done.connect(show_tab.bind("single"))
			add_child(_pages[id])


func _small_signs() -> Control:
	var row := _row(7)
	_skills_button = SignButton.new("Skills", "skills")
	_skills_button.name = "Skills"
	_skills_button.pressed.connect(open_skills)
	var shop := SignButton.new("Shop", "shop")
	shop.pressed.connect(open_shop)
	var movie := SignButton.new("Intro", "movie")
	movie.name = "Intro"
	movie.tooltip_text = "Watch the intro movie again"
	movie.visible = Career.seen_intro
	movie.pressed.connect(watch_intro)
	var quit := SignButton.new("Quit", "quit")
	quit.pressed.connect(get_tree().quit)
	for small: SignButton in [shop, _skills_button, _tab_sign("trophies", SignButton.new("Trophies", "trophy")), movie, _tab_sign("settings", SignButton.new("Settings", "settings")), quit]:
		small.hang = 0.016 * sin(row.get_child_count() * 2.3 + 0.6)
		small.custom_minimum_size.x = 0
		small.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(small)
	_name_skills()
	for named: Array in [[_skills_button, "skills"], [shop, "shop"], [quit, "quit"]]:
		_react_to(named[0], named[1])
	return row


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


## A strip of paper with your burglar and how far you are.
func _case_file() -> Control:
	var strip := Control.new()
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.custom_minimum_size = Vector2(SIGNS, 142)
	var paper := CutPaper.make(UiLook.PAPER)
	paper.shadow = 7.0
	paper.stain = Vector2(0.9, 0.24)
	strip.draw.connect(func(): strip.draw_style_box(paper, Rect2(26, 12, strip.size.x - 26, strip.size.y - 22)))
	strip.add_child(_mugshot)
	_mugshot.position = Vector2(2, -4)
	_mugshot.offset_transform_enabled = true
	_mugshot.offset_transform_rotation = -0.06
	_mugshot.take(Career.look)
	var verdict := InkStamp.new("NOT GUILTY", UiLook.BLOOD, 14, -0.2)
	verdict.position = Vector2(14, 84)
	_mugshot.add_child(verdict)
	var facts := VBoxContainer.new()
	facts.add_theme_constant_override("separation", 7)
	facts.alignment = BoxContainer.ALIGNMENT_CENTER
	strip.add_child(facts)
	facts.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	facts.offset_left = 148
	facts.offset_right = -20
	facts.offset_top = 18
	facts.offset_bottom = -16
	var numbers := _row(5)
	facts.add_child(numbers)
	_money = _fact(numbers, "money", "$%d" % Career.money, UiLook.LEAF)
	numbers.add_child(SideSheet.gap())
	_fact(numbers, "house", "%d/%d" % [Career.house_count(), Houses.count()])
	numbers.add_child(SideSheet.gap())
	_fact(numbers, "star", "%d/%d" % [Career.star_count(), Houses.count() * 3])
	if Career.round_number == 1:
		var about := UiLook.ink_label("Put the stolen things back, exactly like on the photo.", 16, UiLook.INK, false)
		about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		facts.add_child(about)
	else:
		facts.add_child(XpBar.new(Career.xp, 0))
	return strip


## A picture and a number. Returns the label of the number.
func _fact(row: Control, picture: String, text: String, color := UiLook.INK) -> Label:
	var icon := UiIcon.new(picture, 24, UiLook.INK, UiLook.SUN)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)
	var value := UiLook.ink_label(text, 19, color)
	row.add_child(value)
	return value


func _multi_page() -> Control:
	var sheet := SideSheet.new("Multiplayer", SHEETS["multi"])
	var page := sheet.body
	page.add_theme_constant_override("separation", 16)
	var name_row := _row(14)
	page.add_child(name_row)
	name_row.add_child(UiLook.ink_label("Your name", 19))
	var player_name := LineEdit.new()
	player_name.text = Career.player_name
	player_name.max_length = 16
	player_name.custom_minimum_size.y = 44
	player_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_name.text_changed.connect(func(text: String):
		Career.player_name = text.strip_edges() if text.strip_edges() != "" else "Burglar"
		Career.save())
	name_row.add_child(player_name)
	page.add_child(SideSheet.dashes())
	page.add_child(_choice("Your place", "Friends come to you with your address.", "house", _button("Host a game", host, "Gold")))
	page.add_child(SideSheet.dashes())
	var visit := _row(10)
	_address.text = Career.last_address
	_address.secret = Career.hides_address
	_address.add_to_group("addresses")
	_address.placeholder_text = "192.168..."
	_address.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_address.text_submitted.connect(func(_text): join())
	visit.add_child(_address)
	var knock := _button("Join", join, "Gold")
	knock.custom_minimum_size.x = 116
	visit.add_child(knock)
	page.add_child(_choice("Their place", "Type the address your friend sees on the street.", "crew", visit))
	page.add_child(SideSheet.dashes())
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status.custom_minimum_size.y = 48
	_status.add_theme_font_size_override("font_size", 17)
	page.add_child(_status)
	_show_status("Up to %d burglars on the same Wi-Fi." % Net.MAX_PLAYERS)
	return sheet


## A big picture with a title, a line of help and something to click beside it.
func _choice(title: String, about: String, picture: String, action: Control) -> Control:
	var row := _row(20)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var icon := UiIcon.new(picture, 84)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 3)
	row.add_child(box)
	box.add_child(UiLook.ink_label(title, 24))
	var help := UiLook.ink_label(about, 16, UiLook.FADED, false)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(help)
	action.custom_minimum_size.y = 52
	if action is Button:
		action.add_theme_font_size_override("font_size", 21)
	box.add_child(action)
	return row


func _trophy_page() -> Control:
	var sheet := SideSheet.new("Trophies", SHEETS["trophies"])
	var album := TrophyPage.new()
	album.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sheet.body.add_child(album)
	album.collected.connect(func():
		_sounds.play("cash")
		_hop(0.85)
		_name_skills()
		_money.text = "$%d" % Career.money)
	return sheet


func _settings_page() -> Control:
	var sheet := SideSheet.new("Settings", SHEETS["settings"])
	var page := _row(26)
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sheet.body.add_child(page)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(left)
	left.add_child(SettingsBox.new(24))
	var help := UiLook.ink_label("Fancy has reflections and light in the air. Fast is for slower computers.", 15, UiLook.FADED, false)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(SideSheet.gap())
	left.add_child(help)
	left.add_child(SideSheet.gap())
	var again := _button("Start over", Callable(), "Poor")
	again.pressed.connect(func():
		if again.text == "Start over":
			again.text = "Lose everything? Click again"
		else:
			Career.reset()
			get_tree().reload_current_scene())
	left.add_child(again)
	page.add_child(SideSheet.dashes(true))
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 10)
	page.add_child(right)
	right.add_child(UiLook.ink_label("Keys", 24, UiLook.RUST))
	right.add_child(ControlsList.new(16, 12))
	return sheet


func _add_wardrobe() -> void:
	add_child(_wardrobe)
	_wardrobe.closed.connect(close_wardrobe)


## The burglar in the menu wears what you have on.
func _show_look() -> void:
	_mugshot.take(Career.look)
	_avatar.set_look(Career.look)
	_hop(0.92)


## Squashes the burglar for a moment.
func _hop(height: float) -> void:
	_avatar.scale = _avatar.build * Vector3(2.0 - height, height, 2.0 - height)
	_tween_to("hop", _avatar, "scale", _avatar.build, 0.6, Tween.TRANS_ELASTIC)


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
	var page: Control = _pages[_tab]
	page.modulate.a = 0.0
	_slide(page, _way_out(_tab), true)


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


func _tab_sign(id: String, sign_post: SignButton) -> SignButton:
	sign_post.pressed.connect(show_tab.bind(id))
	_react_to(sign_post, id)
	_signs[id] = sign_post
	return sign_post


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
