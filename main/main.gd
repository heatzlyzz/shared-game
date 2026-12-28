extends Control
## Start menu: how to play on the left, your burglar on the right. Click them to change clothes.

const LOOK_AWAY := deg_to_rad(-3.0)
const SWAY := deg_to_rad(0.8)
const ZOOM_SECONDS := 0.65
## Where the wardrobe camera looks for each kind of clothing: height, how much fits, how far the burglar turns.
const CLOSE_UPS := {"hat": [1.5, 1.3, 0.25], "face": [1.42, 1.12, 0.12], "outfit": [0.88, 2.4, 0.25], "back": [0.88, 2.4, PI - 0.6]}
const EDGE := 32
const GOLD := UiLook.SUN
const CORAL := UiLook.CORAL
const SOFT := Color("c3cdf2")
const LIGHT := 5.0
const SPLASH_SECONDS := 2.0
const INTRO := "res://movies/intro.tscn"

static var _splash_shown := false

var _time := 0.0
var _is_dressing := false
## 0 is the normal menu, 1 is close to the burglar.
var _zoom := 0.0
var _look_height: float = CLOSE_UPS["hat"][0]
var _look_size: float = CLOSE_UPS["hat"][1]
var _turn := 0.0
var _worn := {}
var _wave := 0.0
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
var _skills_button: Button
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
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	add_child(_sounds)
	_sounds.start_loop("menu_music", -12.0)
	_sounds.start_loop("night_ambience", -20.0)
	_add_shade()
	_add_burglar()
	_add_left_side()
	_add_wardrobe()
	_add_corner_logo()
	Net.failed.connect(_on_failed)
	show_tab("single")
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
	_place_camera()
	var is_waving := not _is_dressing and (_touch.is_hovered() or fmod(_time, 11.0) > 9.4)
	_wave = move_toward(_wave, float(is_waving), delta * 4.0)
	_avatar.one_arm = true
	_avatar.gesture = "wave" if _wave > 0.0 else ""
	_avatar.face.mood = "happy" if _wave > 0.0 else "calm"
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
		return
	if event.is_action_pressed("ui_cancel"):
		close_wardrobe()
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_stop("turn")
		_turn += event.relative.x * 0.01


## Opens "single", "multi", "trophies" or "settings".
func show_tab(id: String) -> void:
	for other in _pages:
		var is_new: bool = other == id and not _pages[other].visible
		_pages[other].visible = other == id
		_tabs[other].set_pressed_no_signal(other == id)
		if is_new:
			_pages[other].modulate.a = 0.0
			_slide(_pages[other], Vector2(-18, 0), true, 0.25)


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


func _name_skills() -> void:
	_skills_button.text = "Skills" if Skills.points() <= 0 else "Skills %d" % Skills.points()
	_skills_button.theme_type_variation = "SmallTab" if Skills.points() <= 0 else "Gold"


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
	_status.add_theme_color_override("font_color", Color(1, 0.6, 0.52) if is_bad else SOFT)


## Moves between the menu view and the close-up. Works for any window size.
func _place_camera() -> void:
	_camera.transform = Transform3D(Basis(Vector3.UP, LOOK_AWAY), _camera_home)
	# The burglar stands on the street, in the middle of the free space on the right.
	var free_x := (_side.get_rect().end.x + size.x) / 2.0 + 10.0
	var ray := _camera.project_ray_normal(Vector2(free_x, size.y * 0.94))
	_stage.position = _camera_home - ray * _camera_home.y / ray.y
	var head := _camera.unproject_position(_stage.position + Vector3.UP * 1.95)
	_touch.size = Vector2(0.42, 0.86) * size.y
	_touch.position = Vector2(head.x - _touch.size.x / 2.0, size.y * 0.97 - _touch.size.y)

	var distance := _look_size / 2.0 / tan(deg_to_rad(_camera.fov / 2.0))
	var aside := (0.5 - _wardrobe.position.x / 2.0 / size.x) * _look_size * size.x / size.y
	var close := _stage.position + Vector3.UP * _look_height + _camera.basis * Vector3(aside, 0, distance)
	_camera.position = _camera_home.lerp(close, _zoom)
	_camera.rotation.y += SWAY * sin(_time * 0.35) * (1.0 - _zoom)

	var to_camera := _camera_home - _stage.position
	_avatar.rotation.y = lerp_angle(atan2(to_camera.x, to_camera.z), LOOK_AWAY, _zoom) + _turn + 0.08 * sin(_time * 0.7)
	_shade.modulate.a = 1.0 - _zoom
	_hint.modulate.a = 1.0 - _zoom
	_drag_hint.modulate.a = _zoom
	_drag_hint.position = Vector2((_wardrobe.position.x - _drag_hint.size.x) / 2.0, size.y - 52.0)
	_camera.attributes.dof_blur_amount = 0.03 + 0.05 * _zoom


func _add_burglar() -> void:
	add_child(_stage)
	_stage.add_child(_avatar)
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
	_side.add_theme_constant_override("separation", 10)
	_side.custom_minimum_size.x = 380
	add_child(_side)
	_side.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	_side.offset_left = EDGE
	_side.alignment = BoxContainer.ALIGNMENT_CENTER
	_side.add_child(_title())
	for tab in [["single", "Single Player"], ["multi", "Multiplayer"]]:
		_side.add_child(_tab(tab[0], tab[1], "BigTab"))

	var panel := PanelContainer.new()
	panel.custom_minimum_size.y = 262
	_side.add_child(panel)
	_pages = {"single": _single_page(), "multi": _multi_page(), "settings": _settings_page(), "trophies": TrophyPage.new()}
	_pages["trophies"].collected.connect(func():
		_sounds.play("cash")
		_hop(0.85)
		_money.text = "$%d" % Career.money)
	for id in _pages:
		_pages[id].hide()
		panel.add_child(_pages[id])

	var bottom := _row(6)
	_side.add_child(bottom)
	_skills_button = _button("Skills", open_skills, "SmallTab")
	_skills_button.name = "Skills"
	_name_skills()
	for button: Button in [_tab("trophies", "Trophies" if Trophies.waiting() == 0 else "Trophies !", "SmallTab"), _skills_button, _button("Shop", open_shop, "SmallTab"), _tab("settings", "Settings", "SmallTab"), _button("Quit", get_tree().quit, "SmallTab")]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bottom.add_child(button)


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


func _single_page() -> Control:
	var page := _page()
	var numbers := _row(8)
	page.add_child(numbers)
	for number in [["Job", str(Career.round_number)], ["Money", "$%d" % Career.money], ["Houses", "%d / %d" % [Career.house_count(), Houses.ALL.size()]], ["Stars", "%d / %d" % [Career.star_count(), Houses.ALL.size() * 3]]]:
		var stack := VBoxContainer.new()
		stack.add_theme_constant_override("separation", -4)
		stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var value := _text(number[1], 26, GOLD)
		stack.add_child(value)
		if number[0] == "Money":
			_money = value
		stack.add_child(_text(number[0], 14, SOFT))
		numbers.add_child(stack)
	var about := _text("Sneak in at night and put the stolen things back exactly where the photo shows them.", 15, SOFT)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(about)
	var play := _button("Play" if Career.round_number == 1 else "Continue", play_alone, "Gold")
	play.name = "Play"
	play.custom_minimum_size.y = 58
	play.add_theme_font_size_override("font_size", 25)
	play.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var buttons := _row(8)
	buttons.add_child(play)
	if Career.seen_intro:
		var movie := _button("Intro movie", watch_intro, "SmallTab")
		movie.name = "Intro"
		buttons.add_child(movie)
	page.add_child(buttons)
	return page


func _multi_page() -> Control:
	var page := _page()
	var name_row := _row(8)
	page.add_child(name_row)
	name_row.add_child(_text("Your name", 16, Color.WHITE))
	var player_name := LineEdit.new()
	player_name.text = Career.player_name
	player_name.max_length = 16
	player_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_name.text_changed.connect(func(text: String):
		Career.player_name = text.strip_edges() if text.strip_edges() != "" else "Burglar"
		Career.save())
	name_row.add_child(player_name)
	var choices := _row(8)
	page.add_child(choices)
	choices.add_child(_choice("Your place", "Friends come to you", _button("Host a game", host, "Gold")))
	var visit := VBoxContainer.new()
	_address.text = Career.last_address
	visit.add_child(_address)
	visit.add_child(_button("Join", join, "Gold"))
	choices.add_child(_choice("Their place", "Type their address", visit))
	_address.placeholder_text = "192.168..."
	_address.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_address.text_submitted.connect(func(_text): join())
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size.y = 42
	_status.add_theme_font_size_override("font_size", 15)
	page.add_child(_status)
	_show_status("Up to %d burglars on the same Wi-Fi." % Net.MAX_PLAYERS)
	return page


## A small card with a title, a line of help and something to click.
func _choice(title: String, about: String, action: Control) -> Control:
	var card := PanelContainer.new()
	var look := UiLook.panel(UiLook.INK, 14, 2, Color("4a5690"))
	look.shadow_size = 0
	look.content_margin_left = 9
	look.content_margin_right = 9
	card.add_theme_stylebox_override("panel", look)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size.x = 168
	var box := VBoxContainer.new()
	card.add_child(box)
	box.add_child(_text(title, 18, GOLD))
	box.add_child(_text(about, 13, SOFT))
	action.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	box.add_child(action)
	return card


func _settings_page() -> Control:
	var page := _page()
	page.add_theme_constant_override("separation", 9)
	page.add_child(SettingsBox.new())
	page.add_child(HSeparator.new())
	var keys := ControlsList.new(12)
	keys.add_theme_constant_override("v_separation", 2)
	page.add_child(keys)
	var again := _button("Start over")
	again.pressed.connect(func():
		if again.text == "Start over":
			again.text = "Lose everything? Click again"
		else:
			Career.reset()
			get_tree().reload_current_scene())
	page.add_child(again)
	return page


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
		_avatar.set_look(look)
		_hop(0.92)


## Squashes the burglar for a moment.
func _hop(height: float) -> void:
	_avatar.scale = _avatar.build * Vector3(2.0 - height, height, 2.0 - height)
	_tween_to("hop", _avatar, "scale", _avatar.build, 0.6, Tween.TRANS_ELASTIC)


## Points the camera at the part of the burglar that is being dressed.
func _frame(slot: String) -> void:
	_turn = wrapf(_turn, -PI, PI)
	_tween_to("height", self, "_look_height", CLOSE_UPS[slot][0])
	_tween_to("size", self, "_look_size", CLOSE_UPS[slot][1])
	_tween_to("turn", self, "_turn", CLOSE_UPS[slot][2])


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


func _tab(id: String, text: String, style: String) -> Button:
	var tab := _button(text, show_tab.bind(id), style)
	tab.toggle_mode = true
	_tabs[id] = tab
	return tab


func _page() -> VBoxContainer:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 12)
	page.alignment = BoxContainer.ALIGNMENT_CENTER
	return page


func _row(gap: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", gap)
	return row


## Styles are in ui_theme.tres.
func _button(text: String, action := Callable(), style := "") -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = style
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 42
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
