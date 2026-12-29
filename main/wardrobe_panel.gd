class_name WardrobePanel
extends PanelContainer
## A clothes rail: pick a hat, face, outfit and back. Things you do not own yet can be tried on and bought.

signal look_changed(look: Dictionary)
signal slot_opened(slot: String)
signal bought
signal too_expensive
signal closed

const COLUMNS := 4
## Two and a bit, so it is clear that there is more below.
const ROWS := 2.4
const CARD := Vector2(112, 138)
const PICTURE := Vector2(100, 76)
const GAP := 8
## Room above every row for the rail and the hooks.
const RAIL := 20
## How each kind of clothing is photographed: what to look at, how far above its middle, how much fits (in heights of it), which way to turn.
const PICTURES := {"hat": ["head", 0.45, 1.58, 0.4], "face": ["head", 0.1, 1.09, 0.3], "outfit": ["body", 0.0, 1.13, 0.35], "back": ["all", -0.05, 0.64, PI - 0.5]}
## The little sign on a card: its paper, its words.
const TAGS := {"worn": [UiLook.LEAF, Color.WHITE], "owned": [Color("e9dcc0"), UiLook.FADED], "price": [UiLook.SUN, UiLook.INK], "poor": [Color("f0d2c4"), UiLook.BLOOD]}
const PICTURES_OF_SLOTS := {"hat": "hat", "face": "mask", "outfit": "shirt", "back": "sack"}

var _slot := "hat"
var _tried := Career.look.duplicate()
var _scroll := ScrollContainer.new()
## "hat/crown" -> who wears it on the picture.
var _models := {}
var _photographed := Burglars.mine()
var _tabs := {}
var _grids := {}
## "hat/crown" -> its button.
var _cards := {}
var _last_money := Career.money
var _money := UiLook.ink_label("", 20)
var _name := UiLook.ink_label("", 22)
var _note := UiLook.ink_label("", 15, UiLook.FADED, false)
var _buy := Button.new()


func _ready() -> void:
	var paper := CutPaper.make(UiLook.PAPER, 20, 18)
	paper.behind = [Color("e6cf9f")]
	paper.tape = ["tl", "tr"]
	paper.shadow = 9.0
	add_theme_stylebox_override("panel", paper)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	box.add_child(_top_row())
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", GAP)
	box.add_child(tabs)
	var scroll := _scroll
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(COLUMNS * (CARD.x + GAP) + 6, ROWS * (CARD.y + RAIL))
	box.add_child(scroll)
	var shelf := MarginContainer.new()
	shelf.add_theme_constant_override("margin_top", RAIL)
	shelf.add_theme_constant_override("margin_bottom", 8)
	shelf.add_theme_constant_override("margin_left", 3)
	scroll.add_child(shelf)
	for slot: String in Wardrobe.ITEMS:
		var tab := _button(open.bind(slot), "SmallTab")
		tab.text = Wardrobe.SLOT_NAMES[slot]
		tab.toggle_mode = true
		tab.custom_minimum_size.y = 44
		tab.add_theme_font_size_override("font_size", 16)
		UiLook.add_picture(tab, PICTURES_OF_SLOTS[slot], 27)
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(tab)
		_tabs[slot] = tab
		var grid := GridContainer.new()
		grid.columns = COLUMNS
		grid.add_theme_constant_override("h_separation", GAP)
		grid.add_theme_constant_override("v_separation", RAIL)
		grid.sort_children.connect(grid.queue_redraw)
		grid.draw.connect(_draw_rails.bind(grid))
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
	var is_new := slot != _slot
	_slot = slot
	slot_opened.emit(slot)
	_refresh()
	_show_worn()
	if is_new:
		_push_along()


## Leaves everything that was only tried on.
func put_back() -> void:
	_tried = Career.look.duplicate()
	_photograph()
	_refresh()
	_show_worn()


## Rolls the rails until what you wear can be seen.
func _show_worn() -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	_scroll.scroll_vertical = 0
	var card: Control = _cards[_slot + "/" + Career.look[_slot]]
	if card.position.y + CARD.y > _scroll.size.y - RAIL:
		_scroll.scroll_vertical = roundi(card.position.y - RAIL * 0.5)


## Everything on the rails swings when it is pushed along.
func _push_along() -> void:
	for card: Control in _grids[_slot].get_children():
		card.offset_transform_enabled = true
		UiLook.swing(card, randf_range(0.05, 0.11))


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
		_stamp_sold(_cards[slot + "/" + _tried[slot]])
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
	UiLook.show_change(_money, Career.money - _last_money)
	_last_money = Career.money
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
	card.find_child("Picture", true, false).modulate = Color(0.8, 0.76, 0.72, 0.7) if is_too_expensive else Color.WHITE
	price.text = "Wearing" if is_worn else ("Owned" if is_owned else "$%d" % cost)
	var tag: Array = TAGS["worn" if is_worn else ("owned" if is_owned else ("poor" if is_too_expensive else "price"))]
	var look := CutPaper.make(tag[0], 9, 0)
	look.shadow = 0.0
	look.corner = 5.0
	look.wobble = 0.8
	look.grain = 0.0
	look.edge = Color(tag[0]).darkened(0.5)
	look.edge_width = 1.3
	price.add_theme_stylebox_override("normal", look)
	price.add_theme_color_override("font_color", tag[1])


func _top_row() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var back := _button(closed.emit, "SmallTab")
	back.name = "BackButton"
	back.text = "Menu"
	back.custom_minimum_size = Vector2(104, 44)
	UiLook.add_picture(back, "back")
	row.add_child(back)
	var title := UiLook.ink_label("Wardrobe", 27, UiLook.RUST)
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
	_buy.custom_minimum_size = Vector2(176, 54)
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
	var title := UiLook.ink_label(item["name"], 13, UiLook.INK, false)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var price := UiLook.ink_label("", 14)
	price.name = "Price"
	price.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(price)
	if slot == "outfit":
		card.add_child(_swatches(item))
	for child in card.find_children("*", "Control", true, false):
		child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.draw.connect(_draw_hook.bind(card))
	card.ready.connect(func(): card.offset_transform_pivot_ratio = Vector2(0.5, -0.07))
	card.mouse_entered.connect(func(): UiLook.swing(card, 0.07 if randf() > 0.5 else -0.07))
	return card


## The hook from the rail through the hole in the card.
func _draw_hook(card: Button) -> void:
	var top := Vector2(CARD.x / 2.0, 0)
	card.draw_circle(top + Vector2(0, 8), 4.6, Color("6b5638"), true, -1.0, true)
	for layer: Array in [[4.6, Color("3c4159")], [2.2, Color("c3cbe0")]]:
		card.draw_polyline(PackedVector2Array([top + Vector2(0, 8), top + Vector2(0.5, -4), top + Vector2(3.4, -7)]), layer[1], layer[0], true)
		card.draw_arc(top + Vector2(0, -11), 5.2, -PI * 1.1, 0.9, 14, layer[1], layer[0], true)


## One wooden rail for every row of cards.
func _draw_rails(grid: GridContainer) -> void:
	var rows := {}
	for card: Control in grid.get_children():
		if card.visible:
			rows[card.position.y] = true
	# An empty rail below fills up a short list.
	var last: float = rows.keys().max() if not rows.is_empty() else 0.0
	if rows.size() < 3:
		rows[last + CARD.y + RAIL] = true
		for x: float in [CARD.x * 0.5, CARD.x * 1.5 + GAP, CARD.x * 3.5 + GAP * 3]:
			_draw_hanger(grid, Vector2(x, last + CARD.y + RAIL - 10.0))
	for y: float in rows:
		var rail := Rect2(-3, y - 14.0, COLUMNS * (CARD.x + GAP) - 2.0, 7.0)
		grid.draw_rect(Rect2(rail.position + Vector2(0, 3), rail.size), Color(0.2, 0.12, 0.05, 0.25))
		grid.draw_rect(rail, Color("5a3717"))
		grid.draw_rect(rail.grow(-1.5), Color("b98250"))
		grid.draw_rect(Rect2(rail.position + Vector2(2, 1.8), Vector2(rail.size.x - 4.0, 1.4)), Color(1, 1, 1, 0.35))


## An empty clothes hanger, waiting for something nice.
func _draw_hanger(on: Control, at: Vector2) -> void:
	on.draw_arc(at, 5.2, -PI * 1.1, 0.9, 14, Color("5d6479"), 2.6, true)
	on.draw_line(at + Vector2(3, 4), at + Vector2(0, 11), Color("5d6479"), 2.6, true)
	var wood := PackedVector2Array([at + Vector2(-34, 31), at + Vector2(-30, 25), at + Vector2(0, 11), at + Vector2(30, 25), at + Vector2(34, 31)])
	for layer: Array in [[8.0, Color("5a3717")], [4.6, Color("c98f58")]]:
		on.draw_polyline(wood, layer[1], layer[0], true)
	on.draw_line(at + Vector2(-32, 32), at + Vector2(32, 32), Color("5d6479"), 2.2, true)


func _stamp_sold(card: Button) -> void:
	var sold := InkStamp.new("SOLD!", UiLook.BLOOD, 26)
	card.add_child(sold)
	sold.position = (CARD - sold.size) / 2.0 - Vector2(0, 14)
	sold.slam()
	var tween := sold.create_tween()
	tween.tween_interval(1.5)
	tween.tween_property(sold, "modulate:a", 0.0, 0.5)
	tween.tween_callback(sold.queue_free)


## A tiny photo studio with one burglar, used for a single picture.
func _studio(slot: String, id: String) -> SubViewport:
	var view := SubViewport.new()
	view.size = PICTURE * 2.0
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var model := Avatar.new()
	model.set_look(_look_for(slot, id))
	model.rotation.y = PICTURES[slot][3]
	view.add_child(model)
	_models[slot + "/" + id] = model
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_aim(camera, slot, model.build.y)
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


func _look_for(slot: String, id: String) -> Dictionary:
	var look := {"who": Burglars.mine(), "hat": "none", "face": "none", "outfit": "classic", "back": "none"}
	look[slot] = id
	return look


## New pictures when somebody else goes to work.
func _photograph() -> void:
	if _photographed == Burglars.mine():
		return
	_photographed = Burglars.mine()
	for key: String in _models:
		_models[key].set_look(_look_for(key.get_slice("/", 0), key.get_slice("/", 1)))
		var view: SubViewport = _models[key].get_parent()
		_aim(view.get_camera_3d(), key.get_slice("/", 0), _models[key].build.y)
		view.render_target_update_mode = SubViewport.UPDATE_ONCE


## Some burglars are taller than others.
func _aim(camera: Camera3D, slot: String, tall: float) -> void:
	var box: AABB = Mugshot.measure()[PICTURES[slot][0]]
	camera.position = Vector3(0, (box.get_center().y + box.size.y * PICTURES[slot][1]) * tall, 3)
	camera.size = box.size.y * PICTURES[slot][2] * tall


func _swatches(item: Dictionary) -> Control:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	column.position = Vector2(9, 10)
	for part in ["Shirt", "Stripe", "Pants", "Glove"]:
		var dot := Panel.new()
		var style := StyleBoxFlat.new()
		style.bg_color = item[part]
		style.border_color = UiLook.INK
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
