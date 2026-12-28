class_name WardrobePanel
extends PanelContainer
## Pick a hat, face, outfit and back. Things you do not own yet can be tried on and bought.

signal look_changed(look: Dictionary)
signal slot_opened(slot: String)
signal bought
signal too_expensive
signal closed

const COLUMNS := 4
## Two and a half, so it is clear that there is more below.
const ROWS := 2.5
const CARD := Vector2(112, 146)
const PICTURE := Vector2(100, 84)
const GAP := 8
## How each kind of clothing is photographed: height to look at, how much fits, which way to turn.
const PICTURES := {"hat": [1.52, 0.86, 0.4], "face": [1.24, 0.6, 0.3], "outfit": [0.79, 0.84, 0.35], "back": [0.7, 1.0, PI - 0.5]}
const GOLD := UiLook.SUN
const GREEN := UiLook.MINT
const RED := UiLook.CORAL
const SOFT := Color("c3cdf2")

var _slot := "hat"
var _tried := Career.look.duplicate()
var _tabs := {}
var _grids := {}
## "hat/crown" -> its button.
var _cards := {}
var _money := _label("", 19, GREEN)
var _name := _label("", 21, Color.WHITE)
var _note := _label("", 15, SOFT)
var _buy := Button.new()


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	box.add_child(_top_row())
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", GAP)
	box.add_child(tabs)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(COLUMNS * (CARD.x + GAP) + 6, ROWS * (CARD.y + GAP) - GAP)
	box.add_child(scroll)
	var shelf := MarginContainer.new()
	scroll.add_child(shelf)
	for slot: String in Wardrobe.ITEMS:
		var tab := _button(open.bind(slot), "SmallTab")
		tab.text = Wardrobe.SLOT_NAMES[slot]
		tab.toggle_mode = true
		tab.custom_minimum_size.y = 40
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(tab)
		_tabs[slot] = tab
		var grid := GridContainer.new()
		grid.columns = COLUMNS
		grid.add_theme_constant_override("h_separation", GAP)
		grid.add_theme_constant_override("v_separation", GAP)
		shelf.add_child(grid)
		_grids[slot] = grid
		for id: String in Wardrobe.ITEMS[slot]:
			_cards[slot + "/" + id] = _card(slot, id)
			grid.add_child(_cards[slot + "/" + id])
	box.add_child(_bottom_row())
	_refresh()


## Shows the hats, faces, outfits or backs. Things only tried on go back on the shelf.
func open(slot: String) -> void:
	if slot != _slot:
		_tried = Career.look.duplicate()
	_slot = slot
	slot_opened.emit(slot)
	_refresh()


## Leaves everything that was only tried on.
func put_back() -> void:
	_tried = Career.look.duplicate()
	_refresh()


## Tries on the next or previous thing.
func browse(slot: String, step: int) -> void:
	if slot != _slot:
		open(slot)
	var ids: Array = Wardrobe.ITEMS[slot].keys().filter(func(id): return _cards[slot + "/" + id].visible)
	try_on(slot, ids[posmod(ids.find(_tried[slot]) + step, ids.size())])


## Things you own are kept on.
func try_on(slot: String, id: String) -> void:
	_tried[slot] = id
	_keep(slot)
	_refresh()


func buy(slot: String) -> void:
	if Career.buy_clothes(slot, _tried[slot]):
		_keep(slot)
		bought.emit()
	elif not _is_owned(slot, _tried[slot]):
		too_expensive.emit()
		_shake(_money)
	_refresh()


func _keep(slot: String) -> void:
	if _is_owned(slot, _tried[slot]):
		Career.look[slot] = _tried[slot]
		Career.save()


func _is_owned(slot: String, id: String) -> bool:
	return Career.owned.has(slot + "/" + id)


func _refresh() -> void:
	_money.text = "$%d" % Career.money
	for slot: String in _grids:
		_grids[slot].visible = slot == _slot
		_tabs[slot].set_pressed_no_signal(slot == _slot)
		for id: String in Wardrobe.ITEMS[slot]:
			_refresh_card(slot, id)
	var item: Dictionary = Wardrobe.ITEMS[_slot][_tried[_slot]]
	var missing: int = item["cost"] - Career.money
	_name.text = item["name"]
	_buy.text = "Buy for $%d" % item["cost"]
	_buy.disabled = _is_owned(_slot, _tried[_slot])
	_buy.theme_type_variation = "Gold"
	if _buy.disabled:
		_note.text = "Yours to keep"
		_buy.text = "Wearing it"
	elif missing > 0:
		_note.text = "Just trying it on. You need $%d more." % missing
		_buy.theme_type_variation = "Poor"
	else:
		_note.text = "Just trying it on"
	look_changed.emit(_tried)


func _refresh_card(slot: String, id: String) -> void:
	var card: Button = _cards[slot + "/" + id]
	var cost: int = Wardrobe.ITEMS[slot][id]["cost"]
	var price: Label = card.find_child("Price", true, false)
	var is_worn: bool = Career.look[slot] == id
	var is_owned := _is_owned(slot, id)
	var is_too_expensive := not is_owned and Career.money < cost
	# What comes with a burglar is not for sale here.
	card.visible = is_owned or not Wardrobe.ITEMS[slot][id].has("from")
	card.set_pressed_no_signal(_tried[slot] == id)
	card.theme_type_variation = "CardWorn" if is_worn else ("CardTooExpensive" if is_too_expensive else "Card")
	card.find_child("Picture", true, false).modulate = Color(0.5, 0.52, 0.66, 0.8) if is_too_expensive else Color.WHITE
	price.text = "Wearing" if is_worn else ("Owned" if is_owned else "$%d" % cost)
	price.add_theme_color_override("font_color", GOLD if is_worn else (SOFT if is_owned else (RED if is_too_expensive else GREEN)))


func _top_row() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var back := _button(closed.emit, "SmallTab")
	back.name = "BackButton"
	back.text = "‹  Menu"
	back.custom_minimum_size = Vector2(88, 40)
	row.add_child(back)
	var title := _label("Wardrobe", 24, GOLD)
	title.theme_type_variation = "Heading"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)
	_money.theme_type_variation = "Money"
	row.add_child(_money)
	return row


func _bottom_row() -> Control:
	var row := HBoxContainer.new()
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", -2)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_child(_name)
	words.add_child(_note)
	row.add_child(words)
	_buy.custom_minimum_size = Vector2(160, 50)
	_buy.focus_mode = Control.FOCUS_NONE
	_buy.pressed.connect(func(): buy(_slot))
	row.add_child(_buy)
	return row


func _card(slot: String, id: String) -> Button:
	var item: Dictionary = Wardrobe.ITEMS[slot][id]
	var card := _button(try_on.bind(slot, id), "Card")
	card.name = "%s_%s" % [slot, id]
	card.toggle_mode = true
	card.custom_minimum_size = CARD
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var studio := _studio(slot, id)
	card.add_child(studio)
	var picture := TextureRect.new()
	picture.name = "Picture"
	picture.texture = studio.get_texture()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = PICTURE
	box.add_child(picture)
	box.add_child(_label(item["name"], 13, Color.WHITE))
	var price := _label("", 14, SOFT)
	price.name = "Price"
	box.add_child(price)
	for label: Label in [box.get_child(1), price]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if slot == "outfit":
		card.add_child(_swatches(item))
	for child in card.find_children("*", "Control", true, false):
		child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return card


## A tiny photo studio with one burglar, used for a single picture.
func _studio(slot: String, id: String) -> SubViewport:
	var view := SubViewport.new()
	view.size = PICTURE * 2.0
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var model := Avatar.new()
	var look := {"hat": "none", "face": "none", "outfit": "classic", "back": "none"}
	look[slot] = id
	model.set_look(look)
	model.rotation.y = PICTURES[slot][2]
	view.add_child(model)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.position = Vector3(0, PICTURES[slot][0], 3)
	camera.size = PICTURES[slot][1]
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


func _swatches(item: Dictionary) -> Control:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	column.position = Vector2(9, 10)
	for part in ["Shirt", "Stripe", "Pants", "Glove"]:
		var dot := Panel.new()
		var style := StyleBoxFlat.new()
		style.bg_color = item[part]
		style.border_color = Color(1, 1, 1, 0.5)
		style.set_border_width_all(1)
		style.set_corner_radius_all(2)
		dot.add_theme_stylebox_override("panel", style)
		dot.custom_minimum_size = Vector2(14, 14)
		column.add_child(dot)
	return column


func _shake(what: Control) -> void:
	what.offset_transform_enabled = true
	var tween := what.create_tween()
	for x: float in [-7, 6, -4, 3, 0]:
		tween.tween_property(what, "offset_transform_position:x", x, 0.05)


func _button(action: Callable, style: String) -> Button:
	var button := Button.new()
	button.theme_type_variation = style
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	return button


func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
