cd "/c/Users/degro/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/scratch-workspaces/645f3234-f486-486c-afd7-17897d12f9f4/6455c14e-0999-4af9-8b25-8b6662d27948/scratch-2026-12-27-f1f2bf/shared-game" || exit
# ---------- curtain: safer against overlapping changes
cat > main/curtain.tmp <<'E'
func change_scene(path: String) -> void:
	_next = path
	if _is_busy:
		return
	_is_busy = true
	show()
	_words.text = TIPS.pick_random()
	# The old scene stands still, so nothing in it can start a second trip.
	if get_tree().current_scene:
		get_tree().current_scene.set_deferred("process_mode", PROCESS_MODE_DISABLED)
	await _move(0.0, CLOSE_SECONDS).finished
	var going_to := _next
	var before := _swap(going_to)
	while not _has_arrived(before):
		await get_tree().process_frame
		if _next != going_to and get_tree().current_scene != null:
			# Somebody left while it was still loading.
			going_to = _next
			before = _swap(going_to)
	_is_busy = false
	_move(1.0, OPEN_SECONDS).chain().tween_callback(hide)


## Returns the id of the scene that is leaving.
func _swap(path: String) -> int:
	var old := get_tree().current_scene
	var id := old.get_instance_id() if old else 0
	get_tree().change_scene_to_file(path)
	return id


func _has_arrived(before: int) -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.get_instance_id() != before and (not scene.has_method("is_loaded") or scene.is_loaded())


func _move(open: float, seconds: float) -> Tween:
	var size := get_viewport().get_visible_rect().size
	_shade.material.set_shader_parameter("aspect", size.x / size.y)
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel()
	_tween.tween_method(_set_open, _open, open, seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(_tip, "modulate:a", 1.0 - open, 0.12).set_delay(0.0 if open > 0.0 else seconds * 0.7)
	return _tween


func _set_open(value: float) -> void:
	_open = value
	_shade.material.set_shader_parameter("open", value)
E
{ sed '/^func change_scene/,$d' main/curtain.gd; cat main/curtain.tmp; } > main/curtain.new && mv main/curtain.new main/curtain.gd && rm main/curtain.tmp
sed -i 's/^var _is_busy := false/var _is_busy := false\nvar _open := 1.0\nvar _tween: Tween/' main/curtain.gd

# ---------- truck computer
cat > pcbuild.tmp <<'E'
func _build() -> void:
	var shade := ColorRect.new()
	shade.color = Color(UiLook.INK, 0.8)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 26, 4))
	center.add_child(_panel)
	var all := VBoxContainer.new()
	all.add_theme_constant_override("separation", 10)
	_panel.add_child(all)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	all.add_child(bar)
	var title := UiLook.label(24, UiLook.SUN)
	title.text = "Truck computer"
	bar.add_child(title)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(gap)
	for label: Label in [_clock, _money]:
		bar.add_child(label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	all.add_child(row)
	var frame := Control.new()
	frame.custom_minimum_size = Vector2(800, 450)
	row.add_child(frame)
	for picture: TextureRect in [_feed, _photo]:
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.add_child(picture)
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_feed.texture = _view.get_texture()
	_feed.material = ShaderMaterial.new()
	_feed.material.shader = preload("res://gameplay/camera_screen.gdshader")
	_photo.hide()
	_magnifier.pictures.append(_photo)
	_name.position = Vector2(18, 12)
	frame.add_child(_name)
	_live.position = Vector2(706, 12)
	_live.text = "● LIVE"
	frame.add_child(_live)

	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 230
	right.add_theme_constant_override("separation", 8)
	row.add_child(right)
	for i in _job.house.get_node("Rooms").get_child_count():
		var tab := _button(right, "%d  %s" % [i + 1, Job.room_name(_job.house.get_node("Rooms").get_child(i)).capitalize()], pick_room.bind(i), "SmallTab")
		tab.toggle_mode = true
		tab.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_tabs.append(tab)
	var space := Control.new()
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(space)
	_buy = _button(right, "", buy_look, "Gold")
	_buy.custom_minimum_size.y = 66
	_button(right, "Close", close)
	var keys := KeyHints.new(15)
	keys.text = "[A][D] next camera [E] close"
	all.add_child(keys)
	add_child(_magnifier)


func _button(parent: Control, text: String, action: Callable, style := "") -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = style
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 42
	button.pressed.connect(action)
	parent.add_child(button)
	return button
E
cat > pctext.tmp <<'E'
func _update_text() -> void:
	var looking := _look_left > 0.0
	if looking:
		_name.text = "Photo: %s  %d" % [Job.room_name(_job.rooms[_photo_index]), ceili(_look_left)]
	else:
		_name.text = "Camera %d: %s" % [_index + 1, Job.room_name(_job.house.get_node("Rooms").get_child(_index))]
	_live.visible = not looking and fmod(Time.get_ticks_msec() / 1000.0, 1.2) < 0.8
	for i in _tabs.size():
		_tabs[i].set_pressed_no_signal(i == _index and not looking)
	var left := maxi(0, ceili(_job.time_left))
	_clock.text = "Sunrise in %d:%02d" % [floori(left / 60.0), left % 60]
	_money.text = "  $%d" % Career.money
	var missing := look_cost() - Career.money
	_buy.text = "See the photos\nagain  $%d" % look_cost() if missing <= 0 or looking else "Photos: $%d\nYou need $%d more" % [look_cost(), missing]
	_buy.disabled = looking or missing > 0


E
{ sed '/^func _update_text/,$d' gameplay/truck_pc.gd; cat pctext.tmp pcbuild.tmp; } > pc.new && mv pc.new gameplay/truck_pc.gd && rm pcbuild.tmp pctext.tmp
perl -0pi -e 's/var _name := Label\.new\(\)\nvar _status := Label\.new\(\)\nvar _buy := Button\.new\(\)\n/var _panel := PanelContainer.new()\nvar _name := UiLook.label(20, UiLook.MINT)\nvar _live := UiLook.label(16, UiLook.CORAL)\nvar _clock := UiLook.label(19, UiLook.CREAM)\nvar _money := UiLook.label(19, UiLook.SUN)\nvar _tabs: Array[Button] = []\nvar _buy: Button\n/; s/(\t_job\.sounds\.play\("computer"\)\n\tshow\(\)\n)/$1\tUiLook.pop(_panel)\n/; s/\t_name\.text = Job\.room_name\(room\)\.to_upper\(\)\n//; s/(\nfunc _process)/\n## Goes straight to one camera, also while the photos are up.\nfunc pick_room(index: int) -> void:\n\t_end_look()\n\t_job.sounds.play("camera_switch")\n\t_show_room(index)\n\t_update_text()\n\n$1/' gameplay/truck_pc.gd

# ---------- sounds of usable things belong to the things
perl -0pi -e 's/(## Host only: how loud it was\.)/## What everybody hears when it is used.\nfunc sound() -> String:\n\treturn "rustle"\n\n\n$1/' gameplay/usable.gd
perl -0pi -e 's/(func noise\(is_sneaking)/func sound() -> String:\n\treturn "window"\n\n\n$1/; s/(func used_by\(player: Player\) -> void:\n)(.*?)(\tvar target := )/$1$2\tSettings.win_trophy("window")\n$3/s' gameplay/climb_window.gd
perl -0pi -e 's/(func noise\(_is_sneaking)/func sound() -> String:\n\treturn "switch"\n\n\n$1/' gameplay/light_switch.gd
cat > gameplay/golden_goose.gd <<'E'
class_name GoldenGoose
extends Usable
## A goose of solid gold asleep somewhere in the house. Pet her once a night, softly, for some extra money.

const PAY := 15
const MODEL := preload("res://world/street/models/goose_asleep.glb")

var _body: Node3D
var _time := 0.0


func _ready() -> void:
	_body = MODEL.instantiate()
	_body.scale = Vector3.ONE * 0.62
	add_child(_body)
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color("ffc23a")
	gold.metallic = 0.35
	gold.roughness = 0.3
	gold.emission_enabled = true
	gold.emission = Color("b06a10")
	gold.emission_energy_multiplier = 0.35
	for mesh: MeshInstance3D in _body.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = gold


## She breathes.
func _process(delta: float) -> void:
	_time += delta
	_body.scale = Vector3(0.62, 0.62 * (1.0 + 0.035 * sin(_time * 2.2)), 0.62)


func prompt(player: Player) -> String:
	if state != 0:
		return ""
	return "[E] pet the golden goose" if player.is_sneaking else "[E] pet the golden goose (sneak, or she honks!)"


func hold_seconds(_player: Player) -> float:
	return 0.7


func wanted_state(_player_id: int) -> int:
	return 1 if state == 0 else -1


func sound() -> String:
	return "honk"


func noise(is_sneaking: bool) -> float:
	return 0.5 if is_sneaking else 22.0


## The whole crew shares the luck.
func set_state(value: int) -> void:
	var is_new := value == 1 and state == 0
	super(value)
	if not is_new:
		return
	Effects.stars(self, global_position + Vector3.UP * 0.3)
	Career.money += PAY
	Career.geese += 1
	Career.save()
	Settings.win_trophy("goose")
	if Career.geese >= 5:
		Settings.win_trophy("geese")
E
perl -0pi -e 's/"window" if thing is ClimbWindow else \("switch" if thing is LightSwitch else "rustle"\)/thing.sound()/; s/(\t_add_boards\(skip\)\n)/$1\t_add_goose(skip)\n/' gameplay/house_tools.gd
cat >> gameplay/house_tools.gd <<'E'


## Somewhere else every night, but in the same place on every computer.
func _add_goose(skip: Array[RID]) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash([job.night_seed(), "goose"])
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.5, 0.5, 0.5)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.exclude = skip
	var rooms := job.house.get_node("Rooms").get_children()
	for attempt in 200:
		var room: Node3D = rooms[random.randi() % rooms.size()]
		var size: Vector2 = room.get_node("Shell").size
		# Along a wall, where nobody trips over her.
		var spot := Vector2(random.randf_range(-0.5, 0.5) * (size.x - 0.9), (size.y - 0.9) / 2.0 * (1.0 if random.randf() < 0.5 else -1.0))
		if random.randf() < 0.5:
			spot = Vector2((size.x - 0.9) / 2.0 * (1.0 if random.randf() < 0.5 else -1.0), random.randf_range(-0.5, 0.5) * (size.y - 0.9))
		var at := room.global_position + Vector3(spot.x, 0.0, spot.y)
		query.transform = Transform3D(Basis.IDENTITY, at + Vector3.UP * 0.3)
		if not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty() or _blocks_doorway(room, at):
			continue
		var goose := GoldenGoose.new()
		goose.position = at
		goose.rotation.y = random.randf() * TAU
		add_child(goose)
		things.append(goose)
		return


func _blocks_doorway(room: Node3D, at: Vector3) -> bool:
	for shell in room.find_children("*", "Node3D", true, false):
		if shell is Shell:
			for door: Vector3 in shell.doorways:
				var middle: Vector3 = shell.to_global(shell._point(int(door.x), door.y, 0.0, 0.0))
				if Vector2(middle.x - at.x, middle.z - at.z).length() < door.z / 2.0 + 0.6:
					return true
	return false
E
perl -0pi -e 's/(\n## The curtain stays closed)/\n## The same number for everybody in this job.\nfunc night_seed() -> int:\n\treturn _random.seed\n\n$1/; s/(\tfinished\.emit\(results, pay\)\n)/\tTrophies.check_night(stars, night.id)\n$1/; s/(\ttools\.job = self\n)/\t_guide.job = self\n\tadd_child(_guide)\n$1/; s/(var night := Night\.new\(\)\n)/$1/; s/(var _round := 1\n)/$1var _guide := JobGuide.new()\n/' main/job.gd
perl -0pi -e 's/(\tif value == Net\.my_id\(\):\n)/$1\t\tif job.extras.homeowner.state != Homeowner.State.ASLEEP:\n\t\t\tSettings.win_trophy("hide")\n/' gameplay/hiding_spot.gd
perl -0pi -e 's/(\t\tdog\.give_treat\(somebody\)\n)/$1\t\t_won_treat.rpc_id(id)\n/; s/(\@rpc\("authority", "call_remote", "unreliable_ordered"\)\nfunc _receive_house)/\@rpc("authority", "call_local", "reliable")\nfunc _won_treat() -> void:\n\tSettings.win_trophy("treat")\n\n\n$1/' gameplay/extras.gd
perl -0pi -e 's/(\thouses\.append\(id\)\n\tsave\(\)\n)(\treturn true)/$1\tif houses.size() == Houses.ALL.size():\n\t\tSettings.win_trophy("houses")\n$2/' shared/career.gd
cat > main/job_guide.gd <<'E'
class_name JobGuide
extends CanvasLayer
## On the left while working: what still has to go inside, and on the very first job what to do next.
## Never tells whether something stands in the right place. That is what the photo is for.

const REFRESH := 0.2

var job: Job

var _timer := 0.0
var _box := VBoxContainer.new()
var _list := VBoxContainer.new()
var _title := UiLook.label(16, UiLook.SUN)
var _rows: Array[Row] = []
var _coach := PanelContainer.new()
var _coach_words := KeyHints.new(18)
var _has_lifted := false


func _ready() -> void:
	layer = 1
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 16, 3))
	panel.position = Vector2(20, 18)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	panel.add_child(_box)
	_box.add_theme_constant_override("separation", 3)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_box.add_child(_title)
	_box.add_child(_list)
	_list.add_theme_constant_override("separation", 0)
	for item in job.items:
		var row := Row.new(item.item_name.capitalize())
		_list.add_child(row)
		_rows.append(row)
	_coach.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 18, 3, UiLook.SUN))
	_coach.add_child(_coach_words)
	add_child(_coach)
	_coach.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_coach.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_coach.offset_top = 158
	_coach.hide()
	_refresh()


func _process(delta: float) -> void:
	visible = job.phase == Job.Phase.WORK and not job.hud.is_photo_visible() and not job.pc.is_open and not job.pause.is_open
	_timer -= delta
	if visible and _timer <= 0.0:
		_timer = REFRESH
		_refresh()


func _refresh() -> void:
	var inside := 0
	for i in _rows.size():
		var item := job.items[i]
		var is_mine := job.player.held_item == item
		var is_in := Yard.is_indoors(item.global_position)
		_rows[i].show_state(is_in and not is_mine, is_mine)
		inside += int(is_in and not is_mine)
	_title.text = "Brought inside  %d / %d" % [inside, _rows.size()]
	if Net.job_args.get("round", Career.round_number) == 1:
		_coach_words.text = _next_step(inside)
		_coach.visible = true
		_coach.size = Vector2.ZERO


## The first job, one step at a time.
func _next_step(inside: int) -> String:
	var held := job.player.held_item
	_has_lifted = _has_lifted or held != null
	if held:
		if not Yard.is_indoors(job.player.global_position):
			return "Carry it into the house. [Shift] sneaks"
		return "Put it where the photo showed it. [Click] put down [Tab] peek"
	if inside == _rows.size():
		return "All inside! Go back to the front of the truck and press [E]"
	if not _has_lifted:
		return "Look at something on the truck's shelves. [Click] picks it up"
	return "Get the next thing from the truck"


## One thing to bring back, with a box that gets ticked.
class Row extends Control:
	var _name := ""
	var _is_in := false
	var _is_held := false

	func _init(item_name: String) -> void:
		_name = item_name
		custom_minimum_size = Vector2(170, 23)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func show_state(is_in: bool, is_held: bool) -> void:
		if is_in != _is_in or is_held != _is_held:
			_is_in = is_in
			_is_held = is_held
			queue_redraw()

	func _draw() -> void:
		var color := UiLook.MINT if _is_in else (UiLook.SUN if _is_held else Color("8f9bd0"))
		draw_circle(Vector2(8, 12), 7.0, color, _is_in or _is_held, -1.0 if _is_in or _is_held else 2.0, true)
		if _is_in:
			draw_polyline(PackedVector2Array([Vector2(4.6, 12), Vector2(7.2, 14.8), Vector2(11.6, 8.8)]), UiLook.INK, 2.2, true)
		var words := UiLook.CREAM if not _is_in else Color(UiLook.CREAM, 0.6)
		draw_string(ThemeDB.get_project_theme().default_font if ThemeDB.get_project_theme().default_font else ThemeDB.fallback_font, Vector2(24, 17), _name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UiLook.SUN if _is_held else words)
E
# ---------- street display + multiplayer page
perl -0pi -e 's/\t_money\.text = "\$%d     Job %d".*?(?=\tfor id in _signs:)/\tfor old in _facts.get_children():\n\t\told.queue_free()\n\tvar row := _chip_row()\n\trow.add_child(UiLook.chip("\$%d" % Career.money, UiLook.SUN, 18))\n\trow.add_child(UiLook.chip("Job %d" % Career.round_number, UiLook.CREAM, 18))\n\trow.add_child(UiLook.chip("%d of %d stars" % [Career.star_count(), Houses.ALL.size() * 3], UiLook.PINK, 18))\n\tif Net.is_online:\n\t\tvar friends := _chip_row()\n\t\tvar title := UiLook.label(16, UiLook.CREAM)\n\t\ttitle.text = "Crew"\n\t\tfriends.add_child(title)\n\t\tfor id in Net.players:\n\t\t\tfriends.add_child(UiLook.chip(Net.players[id]["name"], UiLook.MINT if id == Net.my_id() else UiLook.SKY, 16))\n\t\tif Net.is_host() and Net.players.size() < Net.MAX_PLAYERS and not Net.local_addresses().is_empty():\n\t\t\tvar join := UiLook.label(15, UiLook.CREAM, false)\n\t\t\tjoin.text = "Friends can join at  %s" % "  or  ".join(Net.local_addresses())\n\t\t\t_facts.add_child(join)\n/s; s/\t_money = Label\.new\(\)\n\ttop\.add_child\(_money\)\n/\ttop.add_theme_stylebox_override("panel", UiLook.panel(UiLook.NIGHT, 18, 3))\n\ttop.add_child(_facts)\n\t_facts.add_theme_constant_override("separation", 7)\n/; s/var _money[^\n]*\n/var _facts := VBoxContainer.new()\n/; s/func _build_hud/func _chip_row() -> HBoxContainer:\n\tvar row := HBoxContainer.new()\n\trow.add_theme_constant_override("separation", 7)\n\t_facts.add_child(row)\n\treturn row\n\n\nfunc _build_hud/' world/street/street.gd
grep -n "_money\|_facts" world/street/street.gd
perl -0pi -e 's/\tpage\.add_child\(_button\("Host a game", host, "Gold"\)\)\n/\tvar choices := _row(8)\n\tpage.add_child(choices)\n\tchoices.add_child(_choice("Your place", "Friends come to you", _button("Host a game", host, "Gold")))\n\tvar visit := VBoxContainer.new()\n\t_address.text = Career.last_address\n\tvisit.add_child(_address)\n\tvisit.add_child(_button("Join", join, "Gold"))\n\tchoices.add_child(_choice("Their place", "Type the host\x27s address", visit))\n/; s/\tvar join_row := _row\(8\)\n\tpage\.add_child\(join_row\)\n//; s/\tjoin_row\.add_child\(_address\)\n\tjoin_row\.add_child\(_button\("Join", join\)\)\n//; s/"Host\x27s address"/"192.168..."/; s/(\nfunc _settings_page)/\n## A small card with a title, a line of help and something to click.\nfunc _choice(title: String, about: String, action: Control) -> Control:\n\tvar card := PanelContainer.new()\n\tvar look := UiLook.panel(UiLook.INK, 14, 2, Color("4a5690"))\n\tlook.shadow_size = 0\n\tlook.content_margin_left = 9\n\tlook.content_margin_right = 9\n\tcard.add_theme_stylebox_override("panel", look)\n\tcard.size_flags_horizontal = Control.SIZE_EXPAND_FILL\n\tvar box := VBoxContainer.new()\n\tcard.add_child(box)\n\tbox.add_child(_text(title, 18, GOLD))\n\tbox.add_child(_text(about, 13, SOFT))\n\taction.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END\n\tbox.add_child(action)\n\treturn card\n\n$1/; s/(\tvar problem := Net\.join\(_address\.text\)\n)/\tCareer.last_address = _address.text.strip_edges().left(64)\n\tCareer.save()\n$1/' main/main.gd
sed -i 's/^static var geese := 0/static var geese := 0\n## Where this player last joined a friend.\nstatic var last_address := ""/; s/"trophies", "geese"\]/"trophies", "geese", "last_address"]/; s/"geese": geese}/"geese": geese, "last_address": last_address}/; s/^\tgeese = maxi(0.*/&\n\tlast_address = str(file.get_value(SECTION, "last_address", "")).left(64)/' shared/career.gd
grep -n "last_address" shared/career.gd main/main.gd
grep -n "whistle\|func _init\|func save\|OS.get" art/sounds/gen.gd | head; grep -rn "honk\|\"window\"" --include=*.gd --include=*.tscn . | head; find . -name whistle.wav -not -path './.godot/*'; git diff --stat | tail -1