class_name Excuse
extends Node
## Caught! But whoever really lives here can answer a question about the house. Once a night for every burglar.
## The host asks and judges. The whole crew hears the question, so friends can shout the answer, right or wrong.

const SECONDS := 9.0
## An answer from far away takes a moment to arrive.
const LATE := 0.6
## He is looked at from a bit below, so that his face stays above the card.
const LOOK_DOWN := 0.3
## How long everybody looks at the right answer.
const TOLD_SECONDS := 1.5
const ANSWERS := 3
## What he can ask about. Things about the photos come up most.
const ABOUT := ["item", "item", "item", "dog", "name", "room", "count"]
const RIGHT := ["Hm. Correct. Carry on, then.", "Oh! It's you. Lock the door later.", "Right. I need new glasses.", "Of course. Good night, dear."]

var job: Job
var card := ExcuseCard.new()
## The one at this computer has to answer.
var is_mine := false

var _who := 0
var _right := 0
var _left := 0.0
var _is_told := false
var _had := {}
var _last := ""


func _ready() -> void:
	add_child(card)
	card.picked.connect(pick)


## Host only: is he waiting for an answer?
func is_busy() -> bool:
	return _who != 0


## Host only. False when this burglar has had a question already.
func ask(id: int) -> bool:
	if _had.has(id) or is_busy():
		return false
	_had[id] = true
	_who = id
	_is_told = false
	_left = SECONDS + LATE
	var question := make()
	_right = question[2]
	_open.rpc(id, question[0], PackedStringArray(question[1]))
	return true


## A question, three answers, and which one is right.
func make(about := "") -> Array:
	var pool := ABOUT.filter(func(what): return what != _last)
	pool.shuffle()
	if about != "":
		pool = [about]
	for what: String in pool + ["dog"]:
		var found := _question(what)
		if found.is_empty():
			continue
		_last = what
		var wrong: Array = found[2]
		wrong.shuffle()
		var answers := [found[1]] + wrong.slice(0, ANSWERS - 1)
		answers.shuffle()
		return [found[0], answers, answers.find(found[1])]
	return []


## The question, the right answer, and wrong ones. Empty when it can not be asked here.
func _question(about: String) -> Array:
	var info: Dictionary = Houses.ALL[job.house_id]
	match about:
		"dog":
			return ["If you live here, what is my dog called?", info["dog"], _others("dog")]
		"name":
			var short := func(whole): return whole.get_slice(" ", 1)
			return ["Oh yes? Then what is MY name?", short.call(info["grandpa"]), _others("grandpa").map(short)]
		"count":
			var many := job.items.size()
			return ["How many of my things were stolen?", str(many), [many - 1, many + 1, many + 2].map(func(n): return str(n))]
		"room":
			var here := HousePlan.room_at(job.house_id, job.extras.homeowner.global_position)
			var rooms := job.house.get_node("Rooms").get_children()
			if rooms.size() < ANSWERS or not rooms.any(func(room): return room.name == here):
				return []
			return ["Quick, which room is this?", here.capitalize(), rooms.map(func(room): return String(room.name)).filter(func(room): return room != here).map(func(room): return room.capitalize())]
		"item":
			var count := job.rooms.size()
			var room := randi() % count
			var inside := range(job.items.size()).filter(func(i): return i % count == room)
			var outside := range(job.items.size()).filter(func(i): return i % count != room)
			if inside.is_empty() or outside.size() < ANSWERS - 1:
				return []
			var named := func(i): return "The " + job.items[i].item_name
			return ["What belongs in my %s?" % job.where_is(job.rooms[room]), named.call(inside.pick_random()), outside.map(named)]
	return []


## What the other houses have there.
func _others(what: String) -> Array:
	return Houses.ALL.keys().filter(func(id): return id != job.house_id).map(func(id): return Houses.ALL[id][what])


func pick(answer: int) -> void:
	if is_mine:
		is_mine = false
		card.choose(answer)
		_answer.rpc_id(1, answer)


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_mine or not event.is_pressed() or event.is_echo() or job.pause.is_open:
		return
	var key := (event as InputEventKey).physical_keycode
	for first in [KEY_1, KEY_KP_1]:
		if key >= first and key < first + ANSWERS:
			get_viewport().set_input_as_handled()
			pick(key - first)


func _process(delta: float) -> void:
	if card.is_asking and is_mine:
		_face_him(delta)
	if _who == 0 or _is_told or not Net.is_host():
		return
	_left -= delta
	if job.crew.find(_who) == null: # they left the game, which is one way out
		_judge(_right)
	elif _left <= 0.0:
		_judge(-1)


## Nobody looks at the wallpaper while being shouted at.
func _face_him(delta: float) -> void:
	var player := job.player
	if player.is_climbing or player.slip < 1.0 or player.emotes.is_showing():
		return
	var way := job.extras.homeowner.global_position + Vector3.UP * 1.45 - player.camera.global_position
	var weight := minf(1.0, delta * 7.0)
	player.rotation.y = lerp_angle(player.rotation.y, atan2(-way.x, -way.z), weight)
	player.camera.rotation.x = lerpf(player.camera.rotation.x, clampf(atan2(way.y, Vector2(way.x, way.z).length()) - LOOK_DOWN, -1.0, 1.0), weight)


@rpc("any_peer", "call_local", "reliable")
func _answer(answer: int) -> void:
	if Net.is_host() and Net.sender() == _who and not _is_told:
		_judge(answer)


func _judge(answer: int) -> void:
	_is_told = true
	_tell.rpc(answer, _right)
	await get_tree().create_timer(TOLD_SECONDS).timeout
	var asked := _who
	_who = 0
	if job.phase != Job.Phase.WORK:
		return
	if answer == _right:
		job.extras.homeowner.believe(RIGHT.pick_random())
	elif job.crew.find(asked):
		job.fight.begin(job.crew.find(asked))
	else:
		job.extras.homeowner.believe("...Where did they go?")


@rpc("authority", "call_local", "reliable")
func _open(id: int, question: String, answers: PackedStringArray) -> void:
	if job.phase != Job.Phase.WORK:
		return
	is_mine = id == Net.my_id()
	if is_mine:
		job.pc.close()
		job.close_peek()
		job.hud.plan.close()
		job.player.can_act = false
		Pointer.borrow(card)
	card.open("" if is_mine else String(Net.players.get(id, {}).get("name", "?")), Houses.ALL[job.house_id], question, answers)
	job.sounds.play("wrong_1", -8.0)


@rpc("authority", "call_local", "reliable")
func _tell(answer: int, right: int) -> void:
	if not card.is_asking:
		return
	card.tell(answer, right)
	job.sounds.play("perfect_1" if answer == right else "wrong_2", -4.0)
	if answer == right and card.is_for_me:
		Settings.win_trophy("excuse")
	_let_go()


## The night is over, whatever the answer was going to be.
func shut() -> void:
	card.hide()
	card.is_asking = false
	_let_go()


func _let_go() -> void:
	is_mine = false
	if card in Pointer._menus:
		Pointer.give_back(card)
		job.player.can_act = job.may_act()
