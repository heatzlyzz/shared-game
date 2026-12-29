class_name HideoutScreen
extends Control
## Where you make the burglar your own: a turntable in front of a mirror, and a sheet of paper with everything to put on.
## Everything is tried on at once. What is yours or free stays on, the rest can be bought or goes back on the shelf.

signal look_changed(look: Dictionary)
signal closed

## Name, picture, the slots on that page, and what the camera looks at: how high, how much fits, how far the burglar turns.
const PAGES := {
	"who": ["Burglar", "one", ["who"], [0.9, 2.55, 0.15]],
	"body": ["Body", "body", ["skin", "build"], [0.9, 2.45, 0.35]],
	"face": ["Face", "mask", ["eyes", "face", "nose", "brows"], [1.36, 1.02, 0.12]],
	"hair": ["Hair", "hair", ["hair_color", "hair"], [1.42, 1.3, 0.5]],
	"hat": ["Hats", "hat", ["hat"], [1.5, 1.42, 0.3]],
	"outfit": ["Clothes", "shirt", ["outfit", "pattern"], [0.85, 1.95, 0.28]],
	"dye": ["Colors", "dye", ["dye_shirt", "dye_stripe", "dye_pants", "dye_glove", "dye_shoe"], [0.86, 2.3, 0.2]],
	"back": ["Back", "sack", ["back"], [0.9, 2.1, PI - 0.6]],
	"move": ["Moves", "move", ["move"], [0.9, 2.7, 0.1]],
}
## Some slots are worth a closer look than their page.
const CLOSER := {"dye_shoe": [0.62, 1.75, 0.55], "dye_pants": [0.7, 1.9, 0.2], "nose": [1.34, 0.9, 0.75]}
const HEADINGS := {"skin": "Skin", "build": "Build", "eyes": "Eyes", "face": "On the face", "nose": "Nose", "brows": "Eyebrows", "hair_color": "Hair color", "hair": "Haircut", "outfit": "Outfit", "pattern": "Pattern",
	"dye_shirt": "Shirt", "dye_stripe": "Stripes", "dye_pants": "Pants", "dye_glove": "Gloves", "dye_shoe": "Shoes"}
const SWATCHES := ["skin", "eyes", "hair_color", "dye_shirt", "dye_stripe", "dye_pants", "dye_glove", "dye_shoe"]
const MATERIALS := {"skin": "Skin", "eyes": "Iris", "hair_color": "Hair", "dye_shirt": "Shirt", "dye_stripe": "Stripe", "dye_pants": "Pants", "dye_glove": "Glove", "dye_shoe": "Shoe"}
const BORN := {"Skin": Color("efb795"), "Iris": Color("4d9150"), "Hair": Color("a8562c")}
const SHEET := 462.0
const TABS := 128.0
## Room for the tools below the burglar.
const LIFT := 0.075
const COLUMNS := 3
## Pages with few things on them have taller cards.
const CARDS := {"who": 116.0, "body": 172.0, "back": 158.0, "move": 158.0, "outfit": 158.0}
## The room begins behind the ends of the tabs, and stops at the paper.
const ROOM_FROM := 98.0
const MOST_UNDO := 40
const SHOOT_MS := 7
const GLIDE_SECONDS := 0.7
const REACT_SECONDS := 1.9
## What the burglar thinks of it: mood, gesture and words.
const OPINIONS := {
	"hat/chicken": ["worried", "", "It is asleep. Nobody move."], "hat/crown": ["sly", "hero", "Finally, some respect."], "hat/propeller": ["happy", "cheer", "Ready for takeoff!"], "hat/none": ["worried", "", "Drafty up here."],
	"hat/party": ["happy", "cheer", "Whose birthday is it?"], "hat/top": ["sly", "", "Good evening. I bring your spoons."], "face/none": ["worried", "", "Everybody can see me!"], "face/mustache": ["sly", "think", "I am a completely different person."],
	"face/shades": ["sly", "", "I can see nothing. Perfect."], "face/beard": ["happy", "", "Smells like soup."], "back/teddy": ["happy", "", "He is my lookout."], "back/cape": ["sly", "hero", "The hero nobody called."], "back/none": ["calm", "", "My back thanks you."],
	"outfit/ninja": ["sly", "tiptoe", "You see nothing."], "outfit/banana": ["worried", "", "Do not leave the peel around."], "outfit/royal": ["sly", "hero", "Bow. Quietly."], "nose/clown": ["worried", "", "Honk. I hate it. Honk."], "nose/long": ["sly", "", "I smell cheese. Two houses away."],
	"build/tiny": ["angry", "", "Who moved the ceiling?"], "build/tall": ["happy", "", "The air is nice up here."], "build/round": ["happy", "", "More of me to love."], "build/strong": ["sly", "hero", "Doors open by themselves now."],
	"hair/bald": ["worried", "", "Faster in the wind."], "hair/afro": ["happy", "", "There is room for snacks in here."], "hair/mohawk": ["sly", "", "My mother may not see this."],
}
const LINES := {
	"dye_shoe": [["happy", "Look at those toes!"], ["worried", "My feet look loud."], ["happy", "These want to run."]],
	"hat": [["happy", "This one gets me."], ["worried", "My ears disagree."]], "face": [["sly", "Mysterious."], ["happy", "I would trust this face."]], "outfit": [["happy", "Fits like I stole it."], ["sly", "Very not suspicious."]],
	"back": [["happy", "Comfy."], ["worried", "Is there something on my back?"]], "skin": [["happy", "Glowing."]], "hair": [["happy", "Hello, gorgeous."], ["worried", "Did you use the kitchen scissors?"]], "hair_color": [["happy", "Dramatic!"], ["sly", "It is natural. Mostly."]],
	"eyes": [["sly", "I see you."]], "nose": [["worried", "It itches."], ["happy", "Nosy. Good."]], "brows": [["sly", "Hmm."]], "pattern": [["happy", "Loud, but quiet."]], "build": [["happy", "Everything still works."]],
	"dye_shirt": [["happy", "I like it. Do not wash it."], ["worried", "Is that my color?"]], "dye_pants": [["happy", "Good pockets, too."]], "dye_glove": [["happy", "No fingerprints, all style."]], "dye_stripe": [["sly", "Fast stripes."]],
	"who": [["happy", "Reporting for duty."]], "surprise": [["scared", "What did you do?!"], ["happy", "I am a masterpiece."], ["worried", "Is there a mirror? Oh no. Three."]],
}

var avatar: Avatar
var is_open := false

var _tried: Dictionary = Career.look.duplicate()
var _page := ""
## What was put on last, and what the button at the bottom is about.
var _slot := "hat"
var _undo: Array[Dictionary] = []
var _sounds := SoundBox.new()
var _window := SubViewport.new()
var _view := TextureRect.new()
var _room: HideoutRoom
var _sheet := Control.new()
var _paper := CutPaper.make(UiLook.PAPER)
var _title := UiLook.ink_label("", 34, UiLook.RUST)
var _money := UiLook.ink_label("", 20)
var _last_money := Career.money
var _scroll := ScrollContainer.new()
var _shelf := VBoxContainer.new()
var _name := UiLook.ink_label("", 21)
var _note := UiLook.ink_label("", 16, UiLook.FADED, false)
var _buy := Button.new()
var _tabs := {}
var _tab_column := Control.new()
var _tools := HBoxContainer.new()
var _undo_button: Button
var _photos: Array[OutfitPhoto] = []
## The photos hang beside the mirror, so that nothing stands in front of the feet.
var _photo_strip := VBoxContainer.new()
var _bubble := SpeechBubble.new()
## "hat/crown" -> its card or dab of color, on the open page.
var _choices := {}
var _pictures: Array[LookPicture] = []
## Pictures still to be taken: [picture, look, slot, move].
var _to_shoot: Array = []
var _names := {}
## Who the burglar on show is, on the first page.
var _facts := VBoxContainer.new()
var _glide: Tween
var _zoom := 1.0
var _spin := 0.0
var _is_dragging := false
var _react_left := 0.0
var _hop: Tween
var _move_left := 0.0


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	hide()


func _ready() -> void:
	add_child(_sounds)
	_window.own_world_3d = true
	_window.msaa_3d = Viewport.MSAA_4X
	_window.mesh_lod_threshold = 0.0
	_window.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_window)
	_room = HideoutRoom.new()
	_window.add_child(_room)
	_room.camera.make_current()
	_room.process_mode = Node.PROCESS_MODE_DISABLED
	_room.lift = LIFT
	avatar = _room.avatar
	var wall := ColorRect.new()
	wall.color = Color("3a2a22")
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wall)
	wall.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.texture = _window.get_texture()
	_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.offset_left = ROOM_FROM
	_view.offset_right = TABS - ROOM_FROM - SHEET
	# The tabs stick to a board along the edge.
	var board := CutPaper.make(Color("8a5a34"))
	board.edge = Color("3f2410")
	board.edge_width = 2.2
	board.shadow = 10.0
	var plank := Control.new()
	plank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(plank)
	plank.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	plank.draw.connect(func(): plank.draw_style_box(board, Rect2(-60, -30, ROOM_FROM + 66.0, plank.size.y + 60)))
	_add_tabs()
	_add_tools()
	add_child(_bubble)
	_bubble.size = Vector2(222, 74)
	_bubble.hide()
	_add_sheet()
	resized.connect(_fit)
	_fit()


# --- coming in and going out ---

func open(page := "hat") -> void:
	if is_open:
		show_page(page)
		return
	is_open = true
	_tried = Career.look.duplicate()
	_undo.clear()
	_page = ""
	_zoom = 1.0
	_spin = 0.0
	_last_money = Career.money
	show()
	mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED
	_window.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_room.process_mode = Node.PROCESS_MODE_INHERIT
	_fit()
	# Starts close, where the menu's camera stopped, and glides back.
	_room.height = 1.0
	_room.fits = 1.7
	_room.turn = 0.0
	avatar.set_look(_tried)
	show_page(page)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.22)
	for part: Array in [[_sheet, Vector2(120, 0)], [_tab_column, Vector2(-120, 0)], [_tools, Vector2(0, 90)], [_photo_strip, Vector2(160, 0)]]:
		_arrive(part[0], part[1])
	get_tree().create_timer(0.25).timeout.connect(func():
		if is_open:
			get_viewport().disable_3d = true)


func close() -> void:
	if not is_open:
		return
	put_back()
	is_open = false
	_to_shoot.clear()
	_sounds.play("whoosh", -10.0)
	get_viewport().disable_3d = false
	mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(func():
		if not is_open:
			hide()
			_window.render_target_update_mode = SubViewport.UPDATE_DISABLED
			_room.process_mode = Node.PROCESS_MODE_DISABLED)
	closed.emit()


func _exit_tree() -> void:
	if is_open:
		get_viewport().disable_3d = false


func _arrive(what: Control, from: Vector2) -> void:
	what.offset_transform_enabled = true
	what.offset_transform_position = from
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(what, "offset_transform_position", Vector2.ZERO, 0.45).set_delay(0.1)


# --- putting things on ---

func show_page(page: String) -> void:
	if page == _page:
		return
	put_back()
	_page = page
	_slot = PAGES[page][2][0]
	_title.text = PAGES[page][0]
	UiLook.swing(_title, 0.03)
	for id: String in _tabs:
		_tabs[id].set_pressed_no_signal(id == page)
	_fill_shelf()
	_frame(PAGES[page][3])
	_refresh()


## Leaves everything that was only tried on.
func put_back() -> void:
	if _tried == Career.look:
		return
	_tried = Career.look.duplicate()
	_dress()


func try_on(slot: String, id: String) -> void:
	_slot = slot
	if slot == "move":
		_do_move(id)
		_refresh()
		return
	if slot == "who":
		_pick_burglar(id)
		return
	if _tried.get(slot, Looks.OWN) != id:
		_remember()
	_tried[slot] = id
	_keep()
	_dress()
	_react(slot, id)
	if CLOSER.has(slot):
		_frame(CLOSER[slot])
	elif slot == "build":
		_frame(PAGES[_page][3])
	_refresh()
	# The other pictures show the burglar as they are now.
	_shoot_all(slot)


## Puts on the next or previous thing.
func browse(slot: String, step: int) -> void:
	var ids := _ids(slot)
	try_on(slot, ids[posmod(ids.find(_worn_in(_tried, slot)) + step, ids.size())])


func buy(slot := _slot) -> void:
	var id: String = _worn_in(_tried, slot)
	var is_sold := Career.hire(id) if slot == "who" else (_is_owned(slot, id) or Career.buy_clothes(slot, id))
	if is_sold:
		_keep()
		if slot == "who":
			_tried = Career.look.duplicate()
		_sounds.play("cash")
		_cheer()
		if _choices.has(slot + "/" + id):
			_stamp_sold(_choices[slot + "/" + id])
	else:
		_sounds.play("locked")
		_shake(_money)
	_refresh()


func undo() -> void:
	if _undo.is_empty():
		return
	var before: Dictionary = _undo.pop_back()
	if not Career.burglars.has(before["who"]):
		return
	Career.become(before["who"])
	_wear(before)


## The dice: something new everywhere, but only things that cost nothing.
func surprise() -> void:
	_remember()
	var look := Looks.surprise(Career.look)
	for slot: String in Wardrobe.ITEMS:
		look[slot] = Wardrobe.ITEMS[slot].keys().filter(func(id): return _is_owned(slot, id)).pick_random()
	_wear(look)
	_spin = 9.0
	_say(LINES["surprise"].pick_random())


func save_outfit(index: int) -> void:
	Career.outfits[index] = Career.look.duplicate()
	Career.save()
	_photos[index].show_look(Career.outfits[index])
	_sounds.play("camera_shutter", -6.0)


func wear_outfit(index: int) -> void:
	var look: Dictionary = Career.outfits[index]
	if look.is_empty():
		save_outfit(index)
		return
	_remember()
	if Career.burglars.has(look["who"]):
		Career.become(look["who"])
	_wear(look)
	_cheer()


## Puts on a whole look, as far as it is yours.
func _wear(look: Dictionary) -> void:
	_tried = Career.look.duplicate()
	for slot: String in Wardrobe.ITEMS.keys() + Looks.slots():
		var id: String = look.get(slot, Looks.OWN)
		if _is_owned(slot, id):
			_tried[slot] = id
	_keep()
	_dress()
	_refresh()
	_shoot_all()


func _pick_burglar(id: String) -> void:
	if Career.burglars.has(id):
		if Career.look["who"] != id:
			_remember()
			Career.become(id)
		_tried = Career.look.duplicate()
	else:
		_tried = Wardrobe.clean(Burglars.first_look(id))
	_dress()
	_react("who", id)
	_frame(PAGES[_page][3])
	_refresh()


func _remember() -> void:
	if _undo.is_empty() or _undo.back() != Career.look:
		_undo.append(Career.look.duplicate())
	if _undo.size() > MOST_UNDO:
		_undo.pop_front()


## What is yours or costs nothing stays on.
func _keep() -> void:
	if _tried["who"] != Career.look["who"]:
		return
	for slot: String in Wardrobe.ITEMS.keys() + Looks.slots():
		var id: String = _tried.get(slot, Looks.OWN)
		if _is_owned(slot, id):
			Career.look[slot] = id
	Career.save()


func _is_owned(slot: String, id: String) -> bool:
	if slot == "who":
		return Career.burglars.has(id)
	return slot == "move" or not Wardrobe.ITEMS.has(slot) or Career.owned.has(slot + "/" + id)


func _dress() -> void:
	avatar.set_look(_tried)
	_squash(0.93)
	look_changed.emit(_tried)


func _worn_in(look: Dictionary, slot: String) -> String:
	return look.get(slot, Looks.OWN) if slot != "move" else avatar.emotes.goal


func _ids(slot: String) -> Array:
	match slot:
		"who": return Burglars.ALL.keys()
		"move": return Emotes.ALL.keys()
	return Wardrobe.ITEMS[slot].keys() if Wardrobe.ITEMS.has(slot) else Looks.choices(slot).keys()


func _name_of(slot: String, id: String) -> String:
	match slot:
		"who": return Burglars.ALL[id]["name"]
		"move": return Emotes.ALL[id]["name"]
	return Wardrobe.ITEMS[slot][id]["name"] if Wardrobe.ITEMS.has(slot) else Looks.name_of(slot, id)


## What it costs, or 0. Clothes that come with a burglar cost nothing, but you have to hire them.
func _cost(slot: String, id: String) -> int:
	return Burglars.ALL[id]["cost"] if slot == "who" else (Wardrobe.ITEMS[slot][id]["cost"] if Wardrobe.ITEMS.has(slot) else 0)


## The burglar who brings this, or "".
func _brought_by(slot: String, id: String) -> String:
	return Wardrobe.ITEMS[slot][id].get("from", "") if Wardrobe.ITEMS.has(slot) and not _is_owned(slot, id) else ""


# --- the sheet of paper on the right ---

func _refresh() -> void:
	UiLook.show_change(_money, Career.money - _last_money)
	_last_money = Career.money
	_money.text = "$%d" % Career.money
	_undo_button.disabled = _undo.is_empty()
	for key: String in _choices:
		var slot := key.get_slice("/", 0)
		var id := key.get_slice("/", 1)
		var is_on: bool = _worn_in(_tried, slot) == id
		if _choices[key] is DyeDot:
			_choices[key].is_chosen = is_on
			continue
		var card: ChoiceCard = _choices[key]
		var cost := _cost(slot, id)
		if _is_owned(slot, id):
			card.set_state("worn" if is_on else "free")
		elif _brought_by(slot, id) != "":
			card.set_state("locked", Burglars.ALL[_brought_by(slot, id)]["name"].get_slice(" ", 1))
		else:
			card.set_state("tried" if is_on else ("price" if Career.money >= cost else "poor"), "$%d" % cost)
	for slot: String in _names:
		_names[slot].text = _name_of(slot, _worn_in(_tried, slot))
	if _page == "who":
		_tell_facts()
	_describe()


## The bottom of the sheet: what you have on, and what it takes to keep it.
func _describe() -> void:
	var id := _worn_in(_tried, _slot)
	_buy.show()
	_buy.disabled = false
	_buy.theme_type_variation = "Gold"
	if _slot == "move":
		_name.text = _name_of(_slot, id) if id != "" else "Funny moves"
		_note.text = "Hold G in the game. Everybody sees it."
		_buy.hide()
		return
	_name.text = _name_of(_slot, id)
	var cost := _cost(_slot, id)
	var friend := _brought_by(_slot, id)
	if _is_owned(_slot, id):
		_note.text = "At work for you." if _slot == "who" else ("Yours to keep." if Wardrobe.ITEMS.has(_slot) else "Free, and saved.")
		_buy.hide()
	elif friend != "":
		_note.text = "Only %s brings this. Hire them, and it is yours." % Burglars.ALL[friend]["name"]
		_buy.text = "Meet them"
	else:
		var missing := cost - Career.money
		_note.text = "Just trying it on. You need $%d more." % missing if missing > 0 else ("Hire them, and you can be them." if _slot == "who" else "Just trying it on.")
		_buy.text = ("Hire for $%d" if _slot == "who" else "Buy for $%d") % cost
		if missing > 0:
			_buy.theme_type_variation = "Poor"


## What the burglar on show is good and bad at.
func _tell_facts() -> void:
	_facts.add_theme_constant_override("separation", -1)
	for old in _facts.get_children():
		old.queue_free()
	var about: Dictionary = Burglars.ALL[_tried["who"]]
	_facts.add_child(UiLook.ink_label(about["job"], 20, UiLook.RUST))
	for line: Array in [[about["good"], UiLook.LEAF, "+"], [about["bad"], UiLook.BLOOD, "-"]]:
		if line[0] == "":
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.add_child(UiLook.ink_label(line[2], 20, line[1]))
		var words := UiLook.ink_label(line[0], 15, UiLook.INK, false)
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(words)
		_facts.add_child(row)


func _press_buy() -> void:
	var friend := _brought_by(_slot, _worn_in(_tried, _slot))
	if friend != "":
		show_page("who")
		try_on("who", friend)
	else:
		buy()


func _fill_shelf() -> void:
	for old in _shelf.get_children():
		_shelf.remove_child(old)
		if old != _facts:
			old.queue_free()
	_choices.clear()
	_names.clear()
	_to_shoot.clear()
	var number := 0
	for slot: String in PAGES[_page][2]:
		if HEADINGS.has(slot):
			_shelf.add_child(_heading(slot))
		var holder: Container
		if SWATCHES.has(slot):
			holder = HFlowContainer.new()
			holder.add_theme_constant_override("h_separation", 2)
			holder.add_theme_constant_override("v_separation", 2)
		else:
			holder = GridContainer.new()
			holder.columns = COLUMNS
			holder.add_theme_constant_override("h_separation", 6)
			holder.add_theme_constant_override("v_separation", 8)
		_shelf.add_child(holder)
		for id: String in _ids(slot):
			var choice: Button
			if SWATCHES.has(slot):
				choice = DyeDot.new(Looks.color_of(slot, id, _born_with(slot)), id == Looks.OWN)
				choice.mouse_entered.connect(func(): _names[slot].text = _name_of(slot, id))
				choice.mouse_exited.connect(func(): _names[slot].text = _name_of(slot, _worn_in(_tried, slot)))
			else:
				choice = ChoiceCard.new(_name_of(slot, id), _picture(number), number, CARDS.get(_page, ChoiceCard.WIDE.y))
				number += 1
			choice.name = "%s_%s" % [slot, id]
			choice.pressed.connect(try_on.bind(slot, id))
			holder.add_child(choice)
			_choices[slot + "/" + id] = choice
	if _page == "who":
		_shelf.add_child(_facts)
	_scroll.scroll_vertical = 0
	_shoot_all()


func _heading(slot: String) -> Control:
	var row := HBoxContainer.new()
	row.add_child(UiLook.ink_label(HEADINGS[slot], 18))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(gap)
	if SWATCHES.has(slot):
		var chosen := UiLook.ink_label("", 15, UiLook.FADED, false)
		row.add_child(chosen)
		_names[slot] = chosen
	return row


func _born_with(slot: String) -> Color:
	var colors: Dictionary = Wardrobe.ITEMS["outfit"][_tried["outfit"]].duplicate()
	colors.merge(Burglars.ALL[_tried["who"]].get("colors", {}))
	return colors.get(MATERIALS[slot], BORN.get(MATERIALS[slot], Color.WHITE))


# --- pictures on the cards ---

func _picture(index: int) -> LookPicture:
	while _pictures.size() <= index:
		var made := LookPicture.new()
		_pictures.append(made)
		add_child(made)
	return _pictures[index]


## New pictures of everything on this page. A few every frame, so nothing stutters.
func _shoot_all(except := "") -> void:
	_to_shoot = _to_shoot.filter(func(job): return job[2] == except)
	for key: String in _choices:
		var slot := key.get_slice("/", 0)
		var id := key.get_slice("/", 1)
		if not _choices[key] is ChoiceCard or slot == except:
			continue
		var look := _tried.duplicate()
		if slot == "who":
			look = Career.look if Career.look["who"] == id else Career.looks.get(id, Wardrobe.clean(Burglars.first_look(id)))
		elif slot != "move":
			look[slot] = id
		if slot in ["hair", "brows", "nose", "face"]:
			look["hat"] = "none"
		if slot in ["brows", "nose"]:
			look["face"] = "none"
		_to_shoot.append([_choices[key].picture, look, slot, id if slot == "move" else ""])


func _process(delta: float) -> void:
	if not visible:
		return
	# The first picture of a body takes longer, because all clothes have to be cut to fit.
	var until := Time.get_ticks_msec() + SHOOT_MS
	while not _to_shoot.is_empty() and Time.get_ticks_msec() < until:
		var job: Array = _to_shoot.pop_front()
		job[0].shoot(job[1], job[2], job[3])
	_room.turn += _spin * delta
	_spin *= exp(-3.2 * delta)
	_react_left -= delta
	_move_left -= delta
	if _react_left <= 0.0:
		avatar.face.mood = "calm"
		avatar.gesture = ""
		_bubble.hide()
	if _move_left <= 0.0:
		avatar.emotes.goal = ""
	if _react_left <= REACT_SECONDS * 0.45:
		avatar.face.target = _room.camera.global_position if absf(wrapf(_room.turn, -PI, PI)) < 1.2 else Vector3.INF
	avatar.animate(delta, 0.0)
	_place_bubble()


# --- the burglar and the camera ---

func _react(slot: String, id: String) -> void:
	var opinion: Array = OPINIONS.get(slot + "/" + id, [])
	if opinion.is_empty():
		var line: Array = LINES.get(slot, [["happy", "Nice."]]).pick_random()
		opinion = [line[0], "", line[1]]
	_say([opinion[0], opinion[2]], opinion[1])
	# Looks at what is new.
	var part: Vector3 = {"dye_shoe": Vector3(0, 0.1, 0.9), "dye_pants": Vector3(0, 0.4, 0.8), "outfit": Vector3(0, 0.6, 0.8), "dye_shirt": Vector3(0, 0.6, 0.8), "dye_glove": Vector3(0.5, 0.6, 0.6), "hat": Vector3(0, 2.6, 0.9), "back": Vector3(1.4, 1.0, -0.4)}.get(slot, Vector3.INF)
	if part.is_finite():
		avatar.face.target = avatar.to_global(part)


func _say(line: Array, gesture := "") -> void:
	avatar.face.mood = line[0]
	avatar.gesture = gesture
	_react_left = REACT_SECONDS
	_bubble.show()
	_bubble.say(line[1])


func _cheer() -> void:
	_say(["happy", ["Mine! All mine!", "Worth every coin.", "Now nobody will recognize me."].pick_random()], "cheer")
	_squash(0.85)


func _do_move(id: String) -> void:
	avatar.emotes.goal = "" if avatar.emotes.goal == id else id
	_move_left = minf(Emotes.ALL[id]["seconds"], 6.0)
	_react_left = 0.0
	_sounds.play(Emotes.ALL[id]["sound"], -12.0)


func _squash(tall: float) -> void:
	if _hop:
		_hop.kill()
	avatar.scale = avatar.build * Vector3(2.0 - tall, tall, 2.0 - tall)
	_hop = create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_hop.tween_property(avatar, "scale", avatar.build, 0.6)


## Glides to a part of the burglar.
func _frame(view: Array) -> void:
	if _glide:
		_glide.kill()
	_spin = 0.0
	_zoom = 1.0
	_room.turn = wrapf(_room.turn, -PI, PI)
	_glide = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# Up to the head of tall and small people. A view of everything steps back a little instead.
	var rise := Mugshot.rise(avatar)
	var is_head: bool = view[0] > 1.2
	_glide.tween_property(_room, "height", view[0] + rise * (1.0 if is_head else 0.45), GLIDE_SECONDS)
	_glide.tween_property(_room, "fits", view[1] + (0.0 if is_head else maxf(0.0, rise) * 0.8), GLIDE_SECONDS)
	_glide.tween_property(_room, "turn", view[2], GLIDE_SECONDS)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_is_dragging = event.pressed
			if event.pressed and _glide:
				_glide.kill()
			mouse_default_cursor_shape = Control.CURSOR_DRAG if event.pressed else Control.CURSOR_ARROW
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			_zoom_by(0.88 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.14)
	elif event is InputEventMouseMotion and _is_dragging:
		_room.turn += event.relative.x * 0.011
		_spin = clampf(event.velocity.x * 0.004, -7.0, 7.0)


func _zoom_by(factor: float) -> void:
	if _glide:
		_glide.kill()
	_glide = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var fits := clampf(_room.fits * factor, 0.7, HideoutRoom.MOST)
	# From far away the whole burglar is in the middle.
	var middle := lerpf(_room.height, 0.95, clampf((fits - _room.fits) * 0.9, 0.0, 1.0))
	_glide.tween_property(_room, "fits", fits, 0.25)
	_glide.tween_property(_room, "height", middle, 0.25)


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_open or not event.pressed:
		return
	var key: int = event.physical_keycode if event.physical_keycode else event.keycode
	var pages := PAGES.keys()
	if event.is_action_pressed("ui_cancel"):
		close()
	elif key >= KEY_1 and key < KEY_1 + pages.size():
		show_page(pages[key - KEY_1])
	elif key == KEY_PAGEDOWN or key == KEY_E:
		show_page(pages[posmod(pages.find(_page) + 1, pages.size())])
	elif key == KEY_PAGEUP or key == KEY_Q:
		show_page(pages[posmod(pages.find(_page) - 1, pages.size())])
	elif key == KEY_A or key == KEY_D:
		_spin = 3.4 if key == KEY_D else -3.4
	elif key == KEY_Z and not event.is_echo():
		undo()
	elif key == KEY_R and not event.is_echo():
		surprise()
	elif key in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT] and get_viewport().gui_get_focus_owner() == null and not _choices.is_empty():
		var worn := _slot + "/" + _worn_in(_tried, _slot)
		(_choices.get(worn, _choices.values()[0]) as Control).grab_focus()
	else:
		return
	get_viewport().set_input_as_handled()


# --- building it ---

func _fit() -> void:
	if _room == null:
		return
	var sharp := clampf(get_viewport().get_screen_transform().get_scale().x, 1.0, 2.0) if is_inside_tree() else 1.0
	_window.size = Vector2i(_view.size.max(Vector2(64, 64)) * sharp)
	var free := (TABS + size.x - SHEET) / 2.0
	_photo_strip.position = size - Vector2(SHEET + 10.0, 14.0) - _photo_strip.get_combined_minimum_size()
	# The burglar stands in the middle of the room.
	_room.aside = (free - _view.position.x) / maxf(1.0, _view.size.x) * 2.0 - 1.0
	_tools.position = Vector2(free - _tools.get_combined_minimum_size().x / 2.0, size.y - _tools.get_combined_minimum_size().y - 12.0)


func _place_bubble() -> void:
	if not _bubble.visible:
		return
	var head := _room.camera.unproject_position(avatar.to_global(Vector3(0, 1.62 + Mugshot.rise(avatar), 0))) / Vector2(_window.size) * _view.size + _view.position
	var free := size.x - SHEET - 12.0
	var is_close := head.y < 60.0 and not _slot in ["hat", "face", "hair", "eyes", "nose", "brows", "hair_color", "skin"]
	if is_close:
		# The head is out of sight. Stay in the corner, away from what is new.
		_bubble.position = Vector2(TABS + 20.0, 14.0)
		return
	_bubble.position = Vector2(clampf(head.x - 80.0, TABS + 14.0, free - _bubble.size.x), clampf(head.y - 162.0, 14.0, size.y * 0.5))


func _add_sheet() -> void:
	add_child(_sheet)
	_sheet.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	_sheet.offset_left = -SHEET
	_sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	_paper.edge_width = 2.0
	_paper.shadow = 14.0
	_paper.behind = [Color("d9bd88")]
	_sheet.draw.connect(func():
		# Goes on past the edges of the screen, so only the left side is cut.
		_sheet.draw_style_box(_paper, Rect2(0, -30, _sheet.size.x + 40, _sheet.size.y + 60))
		_sheet.draw_line(Vector2(24, _sheet.size.y - 86), Vector2(_sheet.size.x - 22, _sheet.size.y - 87), Color(UiLook.KRAFT_EDGE, 0.35), 2.0, true))
	var top := HBoxContainer.new()
	_sheet.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 26
	top.offset_right = -20
	top.offset_top = 14
	top.offset_bottom = 62
	top.add_theme_constant_override("separation", 12)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_title)
	_money.theme_type_variation = "Money"
	_money.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(_money)
	var done := Button.new()
	done.name = "BackButton"
	done.text = "Done"
	done.theme_type_variation = "SmallTab"
	done.custom_minimum_size = Vector2(98, 44)
	done.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UiLook.add_picture(done, "back")
	done.pressed.connect(close)
	top.add_child(done)
	_sheet.add_child(_scroll)
	_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scroll.offset_left = 22
	_scroll.offset_right = -8
	_scroll.offset_top = 70
	_scroll.offset_bottom = -90
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_shelf.custom_minimum_size.x = SHEET - 44.0
	_shelf.add_theme_constant_override("separation", 3)
	_scroll.add_child(_shelf)
	var words := VBoxContainer.new()
	_sheet.add_child(words)
	words.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	words.offset_left = 26
	words.offset_right = -190
	words.offset_top = -80
	words.offset_bottom = -8
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", -2)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.add_theme_constant_override("line_spacing", -2)
	words.add_child(_name)
	words.add_child(_note)
	_buy.custom_minimum_size = Vector2(160, 54)
	_buy.pressed.connect(_press_buy)
	_sheet.add_child(_buy)
	_buy.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_buy.offset_left = -180
	_buy.offset_right = -20
	_buy.offset_top = -72
	_buy.offset_bottom = -18


## Tabs of colored paper that stick out from behind the left edge of the screen.
func _add_tabs() -> void:
	add_child(_tab_column)
	_tab_column.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	var step := 58.0
	var ids := PAGES.keys()
	for i in ids.size():
		var tab := HideoutTab.new(PAGES[ids[i]][0], PAGES[ids[i]][1], i)
		tab.name = "Page_" + ids[i]
		tab.position = Vector2(0, (i - ids.size() / 2.0) * step)
		tab.pressed.connect(func():
			tab.set_pressed_no_signal(true)
			show_page(ids[i]))
		_tab_column.add_child(tab)
		_tabs[ids[i]] = tab


func _add_tools() -> void:
	add_child(_tools)
	_tools.add_theme_constant_override("separation", 10)
	_tools.alignment = BoxContainer.ALIGNMENT_CENTER
	for tool: Array in [["Surprise", "dice", surprise, "Something new everywhere [R]"], ["Undo", "undo", undo, "One step back [Z]"]]:
		var button := Button.new()
		button.name = tool[0]
		button.text = tool[0]
		button.theme_type_variation = "SmallTab"
		button.custom_minimum_size = Vector2(0, 46)
		button.size_flags_vertical = Control.SIZE_SHRINK_END
		button.focus_mode = Control.FOCUS_NONE
		button.tooltip_text = tool[3]
		button.add_theme_font_size_override("font_size", 16)
		UiLook.add_picture(button, tool[1], 25)
		button.pressed.connect(tool[2])
		_tools.add_child(button)
		if tool[1] == "undo":
			_undo_button = button
	for i in Career.outfits.size():
		var photo := OutfitPhoto.new(i)
		photo.show_look(Career.outfits[i])
		photo.wear.connect(wear_outfit.bind(i))
		photo.keep.connect(save_outfit.bind(i))
		_photos.append(photo)
		_photo_strip.add_child(photo)
	_photo_strip.add_theme_constant_override("separation", 6)
	add_child(_photo_strip)


func _stamp_sold(card: Control) -> void:
	var sold := InkStamp.new("SOLD!", UiLook.BLOOD, 26)
	card.add_child(sold)
	sold.position = (ChoiceCard.WIDE - sold.size) / 2.0 - Vector2(0, 14)
	sold.slam()
	var tween := sold.create_tween()
	tween.tween_interval(1.5)
	tween.tween_property(sold, "modulate:a", 0.0, 0.5)
	tween.tween_callback(sold.queue_free)


func _shake(what: Control) -> void:
	what.offset_transform_enabled = true
	var tween := what.create_tween()
	for x: float in [-7, 6, -4, 3, 0]:
		tween.tween_property(what, "offset_transform_position:x", x, 0.05)
