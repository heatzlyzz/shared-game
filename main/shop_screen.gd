class_name ShopScreen
extends CanvasLayer
## The burglar shop: a real room with things on the shelves to keep, and burglars in a line-up to hire.
## Opens over the menu and over the street. ShopRoom is the room, this is everything written over it.

signal closed
## Something was bought, or somebody else goes to work.
signal bought

const STAGE := Vector2(1152, 648)
const CARD := Rect2(790, 84, 338, 546)
const PREVIEW := Vector2(302, 232)
const TABS := {"gear": "Gear", "burglars": "Burglars"}
const AREAS := {"gear": Vector2(158, 146), "burglars": Vector2(128, 330)}
const SOFT := Color("c3cdf2")
const SHARPEST := 2.0
## What Fingers says about everything.
const TALK := {
	"gear": "Welcome! Everything fell off a truck. Your truck, probably.",
	"burglars": "Shoulders back, everybody! We have a customer.",
	"ladder": "Eleven steps to success. Mind the third one.",
	"oil_can": "One drop, and the noisiest floor keeps its mouth shut.",
	"treats": "Ninety percent bacon. Ten percent dog happiness.",
	"perfume": "Dogs adore it. Your friends will stand a bit further away.",
	"claw": "Reaches the top shelf. Trust me, I am very short.",
	"stethoscope": "Borrowed from a doctor. He will not hear of it.",
	"goggles": "Real owl technology! No owls were asked.",
	"music_box": "The sheep never misses a note. I checked. All night.",
	"lampshade": "My best disguise. I once stood in a hallway for a week.",
	"rookie": "New here? We all start with a stripy sweater.",
	"cat": "Quiet as a whisker. Do not mention dogs.",
	"muscle": "Carries a piano like a sandwich. Also stomps like one.",
	"professor": "He forgets his keys, but never a photo.",
	"acrobat": "Bring a net. Or do not, she never falls.",
	"granny": "Sweet old lady. Count your spoons afterwards.",
	"baker": "He pays rent in buns. I have not seen my feet since May.",
	"dot": "Shh. She fined me four dollars for breathing.",
	"heat": "Jumped off my roof to say hello. Landed smiling.",
	"bought": ["Sold! No refunds, I do not know you.", "A fine choice! Now I can buy a door.", "Pleasure doing business. Which business? Exactly."],
	"hired": ["Off you go! Bring back nothing!", "Great pick. The others are only a little hurt."],
	"poor": ["Come back when your pockets jingle.", "I take money. That there is a button."],
}

var tab := ""
var chosen := {"gear": "ladder", "burglars": ""}

var _sounds := SoundBox.new()
var _room := ShopRoom.new()
var _window := SubViewport.new()
var _picture := TextureRect.new()
var _stage := Control.new()
var _bubble := SpeechBubble.new()
var _money := UiLook.label(24, UiLook.INK)
var _last_money := Career.money
var _purse := PanelContainer.new()
var _tabs := {}
## "gear/ladder" -> its tag.
var _cards := {}
var _view := _studio_view(PREVIEW)
var _on_show: Node3D
var _on_show_size := Vector3.ONE
var _card := PanelContainer.new()
var _rays := Control.new()
var _turn := 0.0
## How far the thing on the card has popped up, 0 to 1.
var _arrive := 1.0
var _cheer := 0.0
var _name := UiLook.label(25, UiLook.SUN)
var _job := UiLook.label(15, UiLook.SKY)
var _lines := VBoxContainer.new()
var _buy := Button.new()
var _note := UiLook.label(14, SOFT, false)


func _init() -> void:
	layer = 6
	add_to_group("covers_toasts")
	chosen["burglars"] = Burglars.mine()
	_window.own_world_3d = true
	_window.msaa_3d = Viewport.MSAA_4X
	_window.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_window.add_child(_room)
	add_child(_window)
	_picture.texture = _window.get_texture()
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(_picture)
	_picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_picture.mouse_filter = Control.MOUSE_FILTER_STOP
	_stage.size = STAGE
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	for kind: String in TABS:
		for id: String in _all(kind):
			var tag := PriceTag.new(_all(kind)[id]["name"], AREAS[kind])
			tag.name = id
			tag.pick_wide = 66.0 if kind == "burglars" else 0.0
			tag.pressed.connect(func():
				_sounds.play("button", -6.0)
				choose(id))
			tag.mouse_entered.connect(func():
				_room.hovered = kind + "/" + id
				_sounds.play("hover", -12.0))
			tag.mouse_exited.connect(func():
				if _room.hovered == kind + "/" + id:
					_room.hovered = "")
			_stage.add_child(tag)
			_cards[kind + "/" + id] = tag
	_stage.add_child(_bubble)
	_stage.add_child(_side())
	_stage.add_child(_top())


func _ready() -> void:
	add_child(_sounds)
	get_viewport().disable_3d = true # nobody can see the street from in here
	tree_exiting.connect(func(): get_viewport().disable_3d = false)
	get_viewport().size_changed.connect(_fit)
	_fit()
	open("gear")
	_stage.modulate.a = 0.0
	_picture.modulate = Color(0.0, 0.0, 0.0)
	var tween := create_tween().set_parallel()
	tween.tween_property(_picture, "modulate", Color.WHITE, 0.35)
	tween.tween_property(_stage, "modulate:a", 1.0, 0.3).set_delay(0.1)
	_sounds.play("door", -6.0)


func _process(delta: float) -> void:
	_turn += delta
	_arrive = minf(1.0, _arrive + delta * 3.2)
	if _on_show:
		_on_show.scale = _on_show_size * Tween.interpolate_value(0.72, 0.28, _arrive, 1.0, Tween.TRANS_BACK, Tween.EASE_OUT)
	_cheer -= delta
	_rays.queue_redraw()
	_place_tags()
	if _on_show is Avatar:
		_on_show.rotation.y = 0.35 + sin(_turn * 0.8) * 0.55
		_on_show.gesture = "cheer" if _cheer > 0.0 else ""
		_on_show.face.mood = "happy" if _cheer > 0.0 else "calm"
		_on_show.animate(delta, 0.0)
	elif _on_show:
		_on_show.rotation.y = 0.6 * sin(_turn * 0.9) if chosen["gear"] == "ladder" else _turn * 0.9
		_on_show.position.y = sin(_turn * 1.8) * 0.02 + 0.12 * maxf(0.0, _cheer) * absf(sin(_turn * 9.0))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	closed.emit()
	queue_free()


## Shows the "gear" or the "burglars".
func open(kind: String) -> void:
	var is_first := tab == ""
	if kind != tab and not is_first:
		_sounds.play("whoosh", -10.0)
	var is_new := kind != tab
	tab = kind
	if is_new and not is_first:
		_push_card()
	for other: String in TABS:
		_tabs[other].set_pressed_no_signal(other == kind)
	if is_new:
		_room.look_at_part(kind, is_first)
		_bubble.points_down = true
		_bubble.position = Vector2(24, 92)
		_bubble.size = Vector2(214, 126)
	choose(chosen[kind], TALK[kind] if is_new else "")


## Puts one thing or burglar on the card.
func choose(id: String, words := "") -> void:
	chosen[tab] = id
	_room.chosen = tab + "/" + id
	# Whoever comes next does not cheer for what was bought before.
	_cheer = 0.0
	_room.cheering = 0.0
	if _on_show:
		_on_show.queue_free()
	_on_show = ShopRoom.model_of(tab, id)
	_view.add_child(_on_show)
	_on_show_size = _on_show.scale
	_frame(_view, tab, id)
	_arrive = 0.0
	UiLook.swing(_card, 0.012 if randf() > 0.5 else -0.012)
	_turn = 0.0
	_say(words if words != "" else TALK[id])
	_refresh()


## Buys what is on the card. A burglar you know already goes to work.
func buy() -> void:
	var id: String = chosen[tab]
	var is_burglar := tab == "burglars"
	var is_new := not _is_owned(tab, id)
	var worked := false
	if is_new:
		worked = Career.hire(id) if is_burglar else Career.buy_gear(id)
	elif is_burglar and Burglars.mine() != id:
		Career.become(id)
		worked = true
	if not worked:
		_sounds.play("locked")
		_shake(_purse)
		if is_new:
			_say(TALK["poor"].pick_random(), "worried")
		return
	_sounds.play("cash" if is_new else "upgrade")
	_cheer = 1.6
	_room.cheering = 1.6
	_say(TALK["hired" if is_burglar else "bought"].pick_random())
	_burst()
	if Net.players.has(Net.my_id()):
		Net.share_kit()
	bought.emit()
	_refresh()


func _say(text: String, feeling := "sly") -> void:
	_room.talking = _bubble.say(text)
	_room.feeling = feeling


func _all(kind: String) -> Dictionary:
	return Gear.ALL if kind == "gear" else Burglars.ALL


func _is_owned(kind: String, id: String) -> bool:
	return Career.gear.has(id) if kind == "gear" else Career.burglars.has(id)


## The room fills the whole window, as sharp as the screen. Everything written stays in the middle.
func _fit() -> void:
	var view := get_viewport().get_visible_rect().size
	var sharp := clampf(get_viewport().get_screen_transform().get_scale().x, 1.0, SHARPEST)
	_window.size = Vector2i(view * sharp)
	_room.fit_to(view * sharp, sharp)
	_stage.position = (view - STAGE) / 2.0
	_stage.set_meta("sharp", sharp)


func _place_tags() -> void:
	var sharp: float = _stage.get_meta("sharp")
	for key: String in _cards:
		var tag: PriceTag = _cards[key]
		var kind := key.get_slice("/", 0)
		tag.visible = kind == tab and _room.has_arrived()
		if tag.visible:
			tag.position = _room.spot_of(key) / sharp - _stage.position + Vector2(-tag.size.x / 2.0, -tag.size.y + (40.0 if kind == "gear" else 52.0))


func _refresh() -> void:
	UiLook.show_change(_purse, Career.money - _last_money)
	_last_money = Career.money
	_money.text = "$%d" % Career.money
	for key: String in _cards:
		_refresh_card(key.get_slice("/", 0), key.get_slice("/", 1))
	var id: String = chosen[tab]
	var about: Dictionary = _all(tab)[id]
	var is_burglar := tab == "burglars"
	var is_owned := _is_owned(tab, id)
	var missing: int = about["cost"] - Career.money
	_name.text = about["name"]
	_job.text = about["job"] if is_burglar else "Yours to keep, for every night"
	for old in _lines.get_children():
		_lines.remove_child(old)
		old.queue_free()
	if is_burglar:
		_line("+", about["good"], UiLook.MINT)
		if about["bad"] != "":
			_line("–", about["bad"], UiLook.CORAL)
	else:
		_line("", about["info"], UiLook.CREAM)
		_line("", about["how"], UiLook.SKY)
	_buy.disabled = false
	_buy.theme_type_variation = "Gold"
	_note.text = ""
	if is_owned and not is_burglar:
		_buy.text = "In your bag"
		_buy.disabled = true
	elif is_owned and Burglars.mine() == id:
		_buy.text = "At work"
		_buy.disabled = true
	elif is_owned:
		_buy.text = "Send to work"
		_note.text = "Everybody keeps their own clothes."
	else:
		_buy.text = ("Hire for $%d" if is_burglar else "Buy for $%d") % about["cost"]
		if missing > 0:
			_buy.theme_type_variation = "Poor"
			_note.text = "You need $%d more." % missing
		elif tab == "gear" and Gear.has(id):
			_note.text = "%s brings one already." % Burglars.ALL[Burglars.mine()]["name"]
		elif is_burglar:
			_note.text = "Their clothes are yours too, for the wardrobe."
	_note.visible = _note.text != ""


func _line(sign_text: String, words: String, color: Color) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	if sign_text != "":
		var mark := UiLook.ink_label(sign_text, 22, UiLook.ink(color))
		mark.custom_minimum_size.x = 18
		mark.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(mark)
	var text := UiLook.ink_label(words, 16, UiLook.INK if sign_text != "" else UiLook.ink(color), false)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if sign_text != "" else HORIZONTAL_ALIGNMENT_CENTER
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	_lines.add_child(row)


func _refresh_card(kind: String, id: String) -> void:
	var tag: PriceTag = _cards[kind + "/" + id]
	var cost: int = _all(kind)[id]["cost"]
	var is_owned := _is_owned(kind, id)
	tag.is_poor = not is_owned and Career.money < cost
	tag.set_pressed_no_signal(kind == tab and chosen[kind] == id)
	tag.price = "$%d" % cost
	tag.price_color = Color("b23a2e") if tag.is_poor else Color("1f7a48")
	tag.stamp = "At work" if kind == "burglars" and Burglars.mine() == id else ("Yours" if is_owned else "")


func _top() -> Control:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	bar.position = Vector2(24, 16)
	bar.size = Vector2(STAGE.x - 48, 50)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sign := PanelContainer.new()
	sign.add_theme_stylebox_override("panel", UiLook.sign_paper())
	sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sign.add_child(UiLook.ink_label("The Crooked Crowbar", 26, UiLook.RUST))
	bar.add_child(sign)
	var gap := Control.new()
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(gap)
	for kind: String in TABS:
		var button := _button(TABS[kind], open.bind(kind), "SmallTab")
		button.name = "Tab_" + kind
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(138, 44)
		UiLook.make_lively(button)
		UiLook.add_picture(button, "shop" if kind == "gear" else "crew")
		bar.add_child(button)
		_tabs[kind] = button
	_purse.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_money.theme_type_variation = "Money"
	_money.add_theme_constant_override("outline_size", 0)
	_money.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	_purse.add_child(_money)
	bar.add_child(_purse)
	var done := _button("Done", close, "SmallTab")
	done.name = "Done"
	done.custom_minimum_size = Vector2(112, 48)
	UiLook.add_picture(done, "back")
	UiLook.make_lively(done)
	bar.add_child(done)
	return bar


func _side() -> Control:
	var card := _card
	card.offset_transform_enabled = true
	card.offset_transform_pivot_ratio = Vector2(0.5, 0.0)
	card.add_theme_stylebox_override("panel", UiLook.paper("sheet"))
	card.position = CARD.position
	card.size = CARD.size
	card.custom_minimum_size = CARD.size
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	card.add_child(column)
	_view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	card.add_child(_view)
	_rays.custom_minimum_size = PREVIEW
	_rays.clip_contents = true
	_rays.draw.connect(_draw_rays)
	column.add_child(_rays)
	var picture := TextureRect.new()
	picture.texture = _view.get_texture()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_rays.add_child(picture)
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.add_child(_name)
	column.add_child(_job)
	_lines.add_theme_constant_override("separation", 4)
	_lines.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lines.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(_lines)
	column.add_child(_note)
	_buy.name = "Buy"
	_buy.focus_mode = Control.FOCUS_NONE
	_buy.custom_minimum_size.y = 54
	_buy.pressed.connect(buy)
	UiLook.make_lively(_buy)
	column.add_child(_buy)
	UiLook.on_paper(card)
	_note.add_theme_color_override("font_color", UiLook.FADED)
	return card


## Slow beams of light behind what is on the card.
func _draw_rays() -> void:
	var room := _rays.size
	var middle := room * Vector2(0.5, 0.52)
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("4a2f7e")
	paper.set_corner_radius_all(14)
	_rays.draw_style_box(paper, Rect2(Vector2.ZERO, room))
	for i in 12:
		var way := i * TAU / 12.0 + _turn * 0.12
		_rays.draw_colored_polygon(PackedVector2Array([middle, middle + Vector2.from_angle(way) * room.x, middle + Vector2.from_angle(way + TAU / 24.0) * room.x]), Color(1.0, 0.8, 0.45, 0.13))
	for ring: Array in [[104.0, 0.1], [78.0, 0.13], [50.0, 0.16]]:
		_rays.draw_circle(middle, ring[0], Color(1.0, 0.85, 0.55, ring[1]), true, -1.0, true)
	for i in 9:
		var glint := maxf(0.0, sin(_turn * 1.7 + i * 2.1))
		StarRow.star(_rays, Vector2(fposmod(i * 71.0 + 20.0, room.x), fposmod(i * 47.0 + 24.0, room.y)), 5.0 * glint + 0.3, Color(1, 0.93, 0.7, glint * 0.85), i)


## Coins and stars fly off the card when something is sold.
func _burst() -> void:
	for i in 18:
		var bit := Control.new()
		bit.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var color: Color = [UiLook.SUN, UiLook.CREAM, UiLook.MINT][i % 3]
		bit.draw.connect(func(): StarRow.star(bit, Vector2.ZERO, 11.0, color))
		_stage.add_child(bit)
		var from := CARD.position + Vector2(CARD.size.x / 2.0, 130)
		bit.position = from
		var way := Vector2.from_angle(TAU * i / 18.0) * randf_range(110, 210)
		var tween := bit.create_tween().set_parallel()
		tween.tween_property(bit, "position", from + way + Vector2(0, 50), 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(bit, "rotation", randf_range(-5, 5), 0.8)
		tween.tween_property(bit, "scale", Vector2.ZERO, 0.8).set_ease(Tween.EASE_IN)
		tween.chain().tween_callback(bit.queue_free)


## Points the camera of the card so that everything of this kind fits.
func _frame(view: SubViewport, kind: String, id: String) -> void:
	var camera := view.get_child(0) as Camera3D
	camera.rotation = Vector3.ZERO
	if kind == "burglars":
		var tall := _tall(_on_show)
		camera.position = Vector3(0, tall * 0.505, 4)
		camera.size = maxf(tall * 1.12, 1.75)
		return
	var box := AABB(Vector3(-0.2, 0, -0.2), Vector3(0.4, 0.1, 0.4))
	for mesh: MeshInstance3D in (view.get_child(view.get_child_count() - 1) as Node3D).find_children("*", "MeshInstance3D", true, false):
		var place: Transform3D = (mesh.get_parent() as Node3D).transform * mesh.transform if mesh.get_parent() != _on_show else mesh.transform
		box = box.merge(place * mesh.get_aabb())
	camera.rotation.x = -0.24
	camera.position = Vector3(0, box.get_center().y, 0) + Vector3(0, sin(0.24), cos(0.24)) * 3.0
	camera.size = maxf(box.size.y * 1.12, maxf(box.size.x, box.size.z) / view.size.x * view.size.y * 1.1) + 0.06


## How tall somebody is, hat included.
func _tall(who: Node3D) -> float:
	var top := 0.0
	for mesh: MeshInstance3D in who.find_children("*", "MeshInstance3D", true, false):
		if mesh.is_visible_in_tree():
			top = maxf(top, (who.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()).end.y)
	return top * who.scale.y


## The card is pulled off and a new one is pushed in from the right.
func _push_card() -> void:
	_card.offset_transform_position.x = 420.0
	_card.create_tween().tween_property(_card, "offset_transform_position:x", 0.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## A little photo studio. The camera is its first child.
func _studio_view(room: Vector2) -> SubViewport:
	var view := SubViewport.new()
	view.size = room * 2.0
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.environment = Environment.new()
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color(0.75, 0.78, 1)
	camera.environment.ambient_light_energy = 0.7
	view.add_child(camera)
	var light := DirectionalLight3D.new()
	light.rotation = Vector3(-0.7, -0.6, 0)
	light.light_color = Color(1, 0.94, 0.84)
	view.add_child(light)
	return view


func _button(text: String, action: Callable, style: String) -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = style
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	return button


func _shake(what: Control) -> void:
	what.offset_transform_enabled = true
	var tween := what.create_tween()
	for x: float in [-7, 6, -4, 3, 0]:
		tween.tween_property(what, "offset_transform_position:x", x, 0.05)
