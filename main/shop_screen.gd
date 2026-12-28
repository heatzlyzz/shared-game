class_name ShopScreen
extends CanvasLayer
## The burglar shop: things to keep on one tab, burglars to hire on the other. Opens over the menu and over the street.

signal closed
## Something was bought, or somebody else goes to work.
signal bought

const GAP := 10
const LEFT := 660.0
const TALL := 494.0
const PREVIEW := Vector2(348, 286)
const TABS := {"gear": "Gear", "burglars": "Burglars"}
const CARDS := {"gear": Vector2(213, 158), "burglars": Vector2(213, 242)}
const LADDER := preload("res://world/street/models/ladder.glb")
const THINGS := preload("res://world/street/models/gear.glb")
const SOFT := Color("c3cdf2")

var tab := ""
var chosen := {"gear": "ladder", "burglars": ""}

var _sounds := SoundBox.new()
var _panel := VBoxContainer.new()
var _money := UiLook.label(26, UiLook.MINT)
var _tabs := {}
var _grids := {}
## "gear/ladder" -> its button.
var _cards := {}
var _view := _studio_view(PREVIEW)
var _on_show: Node3D
var _turn := 0.0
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
	var shade := ColorRect.new()
	shade.color = Color(UiLook.INK, 0.94)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.add_theme_constant_override("separation", 12)
	center.add_child(_panel)
	_panel.add_child(_top())
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 16)
	_panel.add_child(body)
	var shelves := MarginContainer.new()
	shelves.custom_minimum_size = Vector2(LEFT, TALL)
	body.add_child(shelves)
	for kind: String in TABS:
		var grid := GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", GAP)
		grid.add_theme_constant_override("v_separation", GAP)
		shelves.add_child(grid)
		_grids[kind] = grid
		for id: String in _all(kind):
			_cards[kind + "/" + id] = _card(kind, id)
			grid.add_child(_cards[kind + "/" + id])
	body.add_child(_side())


func _ready() -> void:
	add_child(_sounds)
	open("gear")
	UiLook.pop(_panel)


func _process(delta: float) -> void:
	_turn += delta
	_cheer -= delta
	if _on_show is Avatar:
		_on_show.rotation.y = 0.35 + sin(_turn * 0.8) * 0.55
		_on_show.gesture = "cheer" if _cheer > 0.0 else ""
		_on_show.face.mood = "happy" if _cheer > 0.0 else "calm"
		_on_show.animate(delta, 0.0)
	elif _on_show:
		_on_show.rotation.y = _turn * 0.9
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
	if kind != tab and tab != "":
		_sounds.play("whoosh", -10.0)
	tab = kind
	for other: String in TABS:
		_grids[other].visible = other == kind
		_tabs[other].set_pressed_no_signal(other == kind)
	choose(chosen[kind])


## Puts one thing or burglar in the shop window.
func choose(id: String) -> void:
	chosen[tab] = id
	if _on_show:
		_on_show.queue_free()
	_on_show = _model(tab, id)
	_view.add_child(_on_show)
	_frame(_view, tab, id, true)
	_turn = 0.0
	_refresh()


## Buys what is in the window. A burglar you know already goes to work.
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
		_shake(_money)
		return
	_sounds.play("cash" if is_new else "upgrade")
	_cheer = 1.6
	if Net.players.has(Net.my_id()):
		Net.share_kit()
	bought.emit()
	_refresh()


func _all(kind: String) -> Dictionary:
	return Gear.ALL if kind == "gear" else Burglars.ALL


func _is_owned(kind: String, id: String) -> bool:
	return Career.gear.has(id) if kind == "gear" else Career.burglars.has(id)


func _refresh() -> void:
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


func _line(sign_text: String, words: String, color: Color) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	if sign_text != "":
		var mark := UiLook.label(22, color)
		mark.text = sign_text
		mark.custom_minimum_size.x = 18
		mark.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(mark)
	var text := UiLook.label(16, UiLook.CREAM if sign_text != "" else color, false)
	text.text = words
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if sign_text != "" else HORIZONTAL_ALIGNMENT_CENTER
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	_lines.add_child(row)


func _refresh_card(kind: String, id: String) -> void:
	var card: Button = _cards[kind + "/" + id]
	var cost: int = _all(kind)[id]["cost"]
	var is_owned := _is_owned(kind, id)
	var is_working := kind == "burglars" and Burglars.mine() == id
	var is_poor := not is_owned and Career.money < cost
	card.set_pressed_no_signal(kind == tab and chosen[kind] == id)
	card.theme_type_variation = "CardWorn" if is_working else ("CardTooExpensive" if is_poor else "Card")
	card.find_child("Picture", true, false).modulate = Color(0.85, 0.87, 0.95) if is_poor else Color.WHITE
	var price: Label = card.find_child("Price", true, false)
	price.text = "At work" if is_working else ("Yours" if is_owned else "$%d" % cost)
	price.add_theme_color_override("font_color", UiLook.SUN if is_working else (SOFT if is_owned else (UiLook.CORAL if is_poor else UiLook.MINT)))


func _top() -> Control:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 12)
	var title := UiLook.label(32, UiLook.SUN)
	title.text = "The Crooked Crowbar"
	bar.add_child(title)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(gap)
	for kind: String in TABS:
		var button := _button(TABS[kind], open.bind(kind), "SmallTab")
		button.name = "Tab_" + kind
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(124, 44)
		bar.add_child(button)
		_tabs[kind] = button
	_money.custom_minimum_size.x = 110
	bar.add_child(_money)
	var done := _button("Done", close, "Gold")
	done.name = "Done"
	done.custom_minimum_size = Vector2(120, 48)
	UiLook.make_lively(done)
	bar.add_child(done)
	return bar


func _side() -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 22, 3, UiLook.SUN))
	card.custom_minimum_size = Vector2(PREVIEW.x + 32, TALL)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	card.add_child(column)
	_view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	card.add_child(_view)
	var picture := TextureRect.new()
	picture.texture = _view.get_texture()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = PREVIEW
	column.add_child(picture)
	column.add_child(_name)
	column.add_child(_job)
	_lines.add_theme_constant_override("separation", 3)
	_lines.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lines.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(_lines)
	column.add_child(_note)
	_buy.name = "Buy"
	_buy.focus_mode = Control.FOCUS_NONE
	_buy.custom_minimum_size.y = 52
	_buy.pressed.connect(buy)
	UiLook.make_lively(_buy)
	column.add_child(_buy)
	return card


func _card(kind: String, id: String) -> Button:
	var card := _button("", func():
		_sounds.play("button", -6.0)
		choose(id), "Card")
	card.name = id
	card.toggle_mode = true
	card.custom_minimum_size = CARDS[kind]
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var room := Vector2(CARDS[kind].x - 24, CARDS[kind].y - 62)
	var view := _studio_view(room)
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var model := _model(kind, id)
	model.rotation.y = 0.4
	view.add_child(model)
	_frame(view, kind, id, false)
	card.add_child(view)
	var picture := TextureRect.new()
	picture.name = "Picture"
	picture.texture = view.get_texture()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = room
	box.add_child(picture)
	var title := UiLook.label(16)
	title.text = _all(kind)[id]["name"]
	box.add_child(title)
	var price := UiLook.label(16)
	price.name = "Price"
	box.add_child(price)
	for child in card.find_children("*", "Control", true, false):
		child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return card


## Burglars you hired are shown in the clothes they wear now.
func _model(kind: String, id: String) -> Node3D:
	if kind == "burglars":
		var avatar := Avatar.new()
		avatar.set_look(Career.look if Burglars.mine() == id else Career.looks.get(id, Burglars.first_look(id)))
		return avatar
	var holder := Node3D.new()
	var model: Node3D
	if id == "ladder":
		model = LADDER.instantiate()
		# Leaning, and only as large as everything else in the shop.
		model.transform = Transform3D(Basis.from_euler(Vector3(0, 0, 0.16)).scaled(Vector3.ONE * 0.13), Vector3(0.04, 0, 0))
	else:
		var all := THINGS.instantiate()
		model = all.find_child(id, true, false)
		model.owner = null
		model.get_parent().remove_child(model)
		all.free()
	Textures.dress(model, true)
	holder.add_child(model)
	return holder


## Points the camera so that everything of this kind fits.
func _frame(view: SubViewport, kind: String, id: String, is_large: bool) -> void:
	var camera := view.get_child(0) as Camera3D
	camera.rotation = Vector3.ZERO
	if kind == "burglars":
		camera.position = Vector3(0, (1.12 if id == "acrobat" else 0.97) if is_large else 1.3, 4)
		camera.size = (2.4 if id == "acrobat" else 2.08) if is_large else 1.36
		return
	var box := AABB(Vector3(-0.2, 0, -0.2), Vector3(0.4, 0.1, 0.4))
	for mesh: MeshInstance3D in (view.get_child(view.get_child_count() - 1) as Node3D).find_children("*", "MeshInstance3D", true, false):
		box = box.merge(_place_of(mesh) * mesh.get_aabb())
	camera.rotation.x = -0.24
	camera.position = Vector3(0, box.get_center().y, 0) + Vector3(0, sin(0.24), cos(0.24)) * 3.0
	camera.size = maxf(box.size.y * 1.12, maxf(box.size.x, box.size.z) / view.size.x * view.size.y * 1.1) + 0.06
	if id == "ladder" and not is_large:
		# A whole one would be too thin to see on a small card.
		camera.size *= 0.55


static func _place_of(mesh: Node3D) -> Transform3D:
	return (mesh.get_parent() as Node3D).transform * mesh.transform if mesh.get_parent().get_parent() is Node3D else mesh.transform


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
