class_name ChatVote
extends Node
## The viewers of a stream decide what happens to the burglars. They type 1, 2 or 3 in the chat.
## Any player in the crew may be the one who streams: every game sends its own counts to the host, who adds them up.

const FIRST_REST := 20.0
const REST := 32.0
const VOTE_SECONDS := 20.0
const HICCUPS := 6
const HICCUP_REST := 2.4
const MOST_VOTES := 99999
## kind: does it help the burglars, or not?
const EVENTS := {
	"phone": {"name": "The phone rings", "is_nice": false, "line": "RIIING! Who calls at this hour?!"},
	"hiccups": {"name": "Hiccups for everyone", "is_nice": false, "line": "Uh oh... hic!"},
	"fuse": {"name": "Blow a fuse", "is_nice": false, "line": "Pop! There go the lights."},
	"geese": {"name": "Honk!", "is_nice": false, "line": "HONK! Nobody knows where that goose is."},
	"balloons": {"name": "Balloon party", "is_nice": false, "line": "Surprise! Balloons. Do not run into them."},
	"sleepwalk": {"name": "Take him for a walk", "is_nice": false, "line": "He is up... and fast asleep. Out of his way!"},
	"gary": {"name": "Send Grabby Gary", "is_nice": false, "line": "Your viewers told Gary where you are."},
	"ghost": {"name": "Wake the ghost", "is_nice": false, "line": "Your viewers woke somebody in a bedsheet."},
	"earplugs": {"name": "Earplugs for the owner", "is_nice": true, "line": "Earplugs in. All that noise is forgotten."},
	"thunder": {"name": "One big thunder", "is_nice": true, "line": "KABOOM! Nobody can hear you now, run!"},
	"biscuits": {"name": "Two dog biscuits", "is_nice": true, "line": "Two biscuits fell out of the sky."},
	"late": {"name": "The sun sleeps in", "is_nice": true, "line": "The sun hit snooze: 20 seconds more."},
}

var job: Job
var options: Array = []
var counts := PackedInt32Array([0, 0, 0])
var left := 0.0
var card: VoteCard

var _rest := FIRST_REST
## Player -> their chat's counts.
var _sums := {}
## Players whose game reads a chat.
var _streamers := {}
var _mine := PackedInt32Array([0, 0, 0])
var _voted := {}
## Who voted last, for each of the three. Somebody has to be blamed.
var _voters := PackedStringArray(["", "", ""])
var _send_timer := 0.0
var _last_event := ""


func _ready() -> void:
	card = VoteCard.new()
	add_child(card)
	StreamChat.the().said.connect(_on_said)
	StreamChat.the().changed.connect(_greet)
	job.started.connect(func(_items): _greet())
	job.finished.connect(func(_results, _pay): _stop())


## Tells the host that this player has a chat.
func _greet() -> void:
	if job.phase == Job.Phase.WORK and StreamChat.the().state != StreamChat.State.OFF:
		_hello.rpc_id(1)


func is_open() -> bool:
	return not options.is_empty()


## One vote for each viewer. Voting again changes it.
func _on_said(who: String, text: String) -> void:
	if not is_open():
		return
	var word := text.strip_edges().trim_prefix("!").left(2).strip_edges()
	if not word in ["1", "2", "3"]:
		return
	var pick := int(word) - 1
	if _voted.has(who):
		_mine[_voted[who]] -= 1
	_voted[who] = pick
	_mine[pick] += 1
	_voters[pick] = who


func _process(delta: float) -> void:
	if job.phase != Job.Phase.WORK:
		return
	if is_open():
		left = maxf(0.0, left - delta)
		card.show_counts(counts, left / VOTE_SECONDS)
		_send_timer -= delta
		if _send_timer <= 0.0 and StreamChat.is_live():
			_send_timer = 0.4
			_send_counts.rpc_id(1, _mine, _voters)
	if not Net.is_host() or not job.extras.is_active:
		return
	if is_open():
		if left <= 0.0:
			_decide()
	elif not _streamers.is_empty():
		_rest -= delta
		if _rest <= 0.0:
			_rest = REST
			_open.rpc(pick_options())


## Always something nasty and something nice.
func pick_options() -> Array:
	var nasty: Array = EVENTS.keys().filter(func(id): return not EVENTS[id]["is_nice"] and _can(id))
	var nice: Array = EVENTS.keys().filter(func(id): return EVENTS[id]["is_nice"] and _can(id))
	nasty.shuffle()
	nice.shuffle()
	var found: Array = [nasty[0], nasty[1], nice[0]] if randf() < 0.6 else [nasty[0], nice[0], nice[1]]
	found.shuffle()
	return found


func _can(id: String) -> bool:
	if id == _last_event:
		return false
	match id:
		"balloons": return not job.night.has_balloons()
		"sleepwalk": return job.extras.homeowner.state == Homeowner.State.ASLEEP
		"gary": return job.rival.state == Rival.State.AWAY
		"ghost": return job.haunting.state == Haunting.State.AWAY
		"fuse": return not job.night.has("power_cut")
	return true


func _decide() -> void:
	var best := 0
	for i in 3:
		if counts[i] > counts[best]:
			best = i
	if counts[best] <= 0:
		_close.rpc("", "")
		return
	var id: String = options[best]
	_last_event = id
	_close.rpc(id, _voters[best])
	_happen(id)


@rpc("any_peer", "call_local", "reliable")
func _hello() -> void:
	if Net.is_host() and Net.players.has(Net.sender()):
		_streamers[Net.sender()] = true


@rpc("any_peer", "call_local", "unreliable_ordered")
func _send_counts(votes: PackedInt32Array, voters: PackedStringArray) -> void:
	var id := Net.sender()
	if not Net.is_host() or not is_open() or votes.size() != 3 or voters.size() != 3 or not Net.players.has(id):
		return
	_sums[id] = votes
	var is_name := RegEx.create_from_string("^[A-Za-z0-9_]{1,25}$")
	for i in 3:
		if is_name.search(voters[i]):
			_voters[i] = voters[i]
	var sum := PackedInt32Array([0, 0, 0])
	for key in _sums:
		for i in 3:
			sum[i] += clampi(_sums[key][i], 0, MOST_VOTES)
	_show_counts.rpc(sum)


@rpc("authority", "call_local", "unreliable_ordered")
func _show_counts(sum: PackedInt32Array) -> void:
	if sum.size() == 3:
		counts = sum


@rpc("authority", "call_local", "reliable")
func _open(ids: Array) -> void:
	options = ids
	counts = PackedInt32Array([0, 0, 0])
	_mine = PackedInt32Array([0, 0, 0])
	_voted.clear()
	_sums.clear()
	_voters = PackedStringArray(["", "", ""])
	left = VOTE_SECONDS
	job.sounds.play("alert", -8.0)
	card.open(ids.map(func(id): return EVENTS[id]["name"]))


@rpc("authority", "call_local", "reliable")
func _close(id: String, voter: String) -> void:
	var place := options.find(id)
	options = []
	card.close(place, voter)
	if id == "":
		return
	job.extras.hud.say(EVENTS[id]["line"])
	match id:
		"thunder":
			job.night.boom()
		"balloons":
			job.night.add_balloons(hash([job.night_seed(), "chat"]))
		"hiccups":
			_hiccup()


## The part that only the host decides.
func _happen(id: String) -> void:
	var extras := job.extras
	match id:
		"phone":
			var room: Node3D = job.rooms.pick_random()
			for i in 3:
				if not extras.is_active:
					return
				job.play_for_all("phone", room.global_position + Vector3.UP, 0.0)
				extras.add_noise(17.0, room.global_position + Vector3.UP * 0.5, true)
				await get_tree().create_timer(1.6).timeout
		"geese":
			for somebody in job.crew.everyone():
				job.play_for_all("honk", somebody.global_position, 0.0)
				extras.add_noise(14.0, somebody.global_position, true)
		"fuse":
			for thing in job.tools.things:
				if thing is LightSwitch and thing.state == 0:
					job.tools._change.rpc(thing.index, 1)
			job.play_for_all("switch", job.player.global_position, 2.0)
		"earplugs":
			extras.noise = 0.0
		"biscuits":
			extras.treats += 2
		"late":
			job.time_left += 20.0
		"gary":
			job.rival.come()
		"ghost":
			job.haunting.come()
		"sleepwalk":
			extras.homeowner.sleepwalk()


## Every burglar hops at each hiccup, and that can be heard. Hiding helps.
func _hiccup() -> void:
	for i in HICCUPS:
		await get_tree().create_timer(HICCUP_REST, false).timeout
		if job.phase != Job.Phase.WORK:
			return
		var player := job.player
		if player.can_act and not player.is_hidden and not player.is_climbing and player.is_on_floor():
			player.velocity.y = 1.7
		if Net.is_host():
			for somebody in job.crew.everyone():
				job.play_for_all("hiccup", somebody.global_position + Vector3.UP * 1.3, -3.0)
				if not somebody.is_hidden:
					job.extras.add_noise(5.0, somebody.global_position)


func _stop() -> void:
	options = []
	card.hide()
