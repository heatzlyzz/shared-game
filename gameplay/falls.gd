class_name Falls
extends CanvasLayer
## Falling down hurts: noise for the host, words for everybody, and a doctor who sends a bill the same night.
## Everybody pays their own bill. HEAT_CAUTION never gets one.

const NOISE := 9.0
const BIG_NOISE := 22.0
const TOUGH_NOISE := 2.0
const BUMPY_RIDE := 6.0
## Dollars for each meter, and the most for one night.
const PRICE := 4.0
const CHEAPEST := 5
const MOST := 40
const SHOWN := 4.5
const SMALL := ["%s twisted an ankle.", "%s landed. More or less.", "%s says ow, but quietly."]
const BIG := ["%s fell %s and made a burglar-shaped hole in the lawn.", "%s fell %s. The ground is fine.", "%s wanted to know how high that was: %s."]
const TOUGH := ["%s fell %s. The ground says ow.", "%s dropped %s and did not even blink."]
const FEATHER := ["%s rode in like a feather. The owl gives a 10.", "A perfect ride! Nobody heard %s come in."]
const TREATMENTS := ["1 plaster, extra large", "1 ice pack (used)", "Blowing on it, twice", "1 lollipop for being brave", "Saying \"there, there\""]

var job: Job
## What tonight's doctor costs this player, in dollars.
var bill := 0


func _ready() -> void:
	layer = 3
	job.player.landed.connect(_on_landed)
	job.player.rode_in.connect(func(is_perfect): _rode_in.rpc_id(1, is_perfect))


static func price(drop: float) -> int:
	return maxi(CHEAPEST, roundi((drop - Player.SAFE_DROP) * PRICE)) if drop > Player.BIG_DROP else 0


## The nights with books of their own have no doctor on duty.
func _on_landed(drop: float, is_tough: bool) -> void:
	if job.phase != Job.Phase.WORK:
		return
	var cost := 0 if is_tough or job.shift else mini(price(drop), MOST - bill)
	bill += cost
	job.sounds.play("thud", -9.0 if is_tough else -3.0, 0.08)
	if not is_tough:
		job.sounds.play("ouch", -7.0)
	Effects.puff(job, job.player.global_position, 0.7)
	if drop > Player.BIG_DROP and not is_tough:
		Effects.stars(job, job.player.global_position + Vector3.UP * 0.6)
	_fell.rpc_id(1, drop, is_tough)
	if cost > 0:
		_show_bill(cost, drop)


@rpc("any_peer", "call_local", "reliable")
func _fell(drop: float, is_tough: bool) -> void:
	var somebody := job.crew.find(Net.sender())
	if not Net.is_host() or somebody == null or not is_finite(drop) or job.phase != Job.Phase.WORK:
		return
	var is_big := drop > Player.BIG_DROP
	job.extras.add_noise(TOUGH_NOISE if is_tough else (BIG_NOISE if is_big else NOISE), somebody.global_position, is_big and not is_tough)
	var who: String = Net.players[Net.sender()]["name"]
	var far := "%.1f meters" % clampf(drop, 0.0, 40.0)
	if is_big:
		job.extras.say_to_all((TOUGH if is_tough else BIG).pick_random() % [who, far])
	elif not is_tough:
		job.extras.say_to_all(SMALL.pick_random() % who)


@rpc("any_peer", "call_local", "reliable")
func _rode_in(is_perfect: bool) -> void:
	var somebody := job.crew.find(Net.sender())
	if not Net.is_host() or somebody == null or job.phase != Job.Phase.WORK:
		return
	if is_perfect:
		job.extras.say_to_all(FEATHER.pick_random() % Net.players[Net.sender()]["name"])
	else:
		job.play_for_all("bump_soft", somebody.global_position, -4.0)
		job.extras.add_noise(BUMPY_RIDE, somebody.global_position, true)


## The doctor writes it down right away, and swings it in from the side.
func _show_bill(cost: int, drop: float) -> void:
	var sheet := PanelContainer.new()
	var paper := UiLook.paper("note")
	paper.tape = ["top"]
	paper.lines = 24.0
	paper.lines_from = 52.0
	paper.content_margin_left = 20
	paper.content_margin_right = 20
	paper.content_margin_top = 14
	paper.content_margin_bottom = 12
	sheet.add_theme_stylebox_override("panel", paper)
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 0)
	sheet.add_child(lines)
	lines.add_child(UiLook.ink_label("Dr. Ouch, open all night", 18, UiLook.BLOOD))
	for words: String in ["1 fall, %.1f meters" % drop, TREATMENTS.pick_random()]:
		var line := UiLook.ink_label(words, 16, UiLook.INK, false)
		line.add_theme_font_override("font", UiLook.handwriting())
		lines.add_child(line)
	var sum := UiLook.ink_label("$%d off tonight's pay" % cost, 19)
	sum.name = "Sum"
	lines.add_child(sum)
	add_child(sheet)
	sheet.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	sheet.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	sheet.grow_vertical = Control.GROW_DIRECTION_BOTH
	sheet.offset_right = 320
	UiLook.swing(sheet, 0.14, 0.03)
	var tween := sheet.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(sheet, "offset_right", -26.0, 0.45).set_delay(0.7)
	tween.tween_interval(SHOWN)
	tween.tween_property(sheet, "offset_right", 340.0, 0.35).set_ease(Tween.EASE_IN)
	tween.tween_callback(sheet.queue_free)
