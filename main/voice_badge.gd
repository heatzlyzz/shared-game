class_name VoiceBadge
extends CanvasLayer
## Shows that our own microphone is open, on top of everything else. And the picture above whoever talks.

const PICTURE := """<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 32 32">
<circle cx="16" cy="16" r="14.4" fill="%s" stroke="#241a2e" stroke-width="2.4"/>
<rect x="12" y="5.4" width="8.4" height="13.6" rx="4.2" fill="#fff6dd" stroke="#241a2e" stroke-width="1.9"/>
<path d="M13.4 10h5.4M13.4 13h5.4" stroke="#241a2e" stroke-width="1.1"/>
<path d="M8.6 14.6c0 9.6 15 9.6 15 0M16.1 22v4M11.6 26.6h9.2" fill="none" stroke="#241a2e" stroke-width="2.3" stroke-linecap="round"/></svg>"""
const LIVE := "#ff5d5d"
const TALK := "#7fe0a0"
const BROKEN_SECONDS := 3.0

static var _pictures := {}

var _chip := Control.new()
var _shown := 0.0
var _broken := 0.0


static func picture(color: String) -> Texture2D:
	if not _pictures.has(color):
		var image := Image.new()
		image.load_svg_from_string(PICTURE % color)
		image.generate_mipmaps()
		_pictures[color] = ImageTexture.create_from_image(image)
	return _pictures[color]


## For above a burglar. Walls hide it, just like the burglar.
static func over_head() -> Sprite3D:
	var icon := Sprite3D.new()
	icon.texture = picture(TALK)
	icon.pixel_size = 0.0028
	icon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	icon.shaded = false
	icon.hide()
	return icon


func _init() -> void:
	layer = 95
	_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chip.draw.connect(_draw_chip)
	add_child(_chip)
	_chip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_chip.position -= Vector2(30, 28)


func _process(delta: float) -> void:
	_broken = BROKEN_SECONDS if Voice.is_broken else maxf(0.0, _broken - delta)
	_shown = move_toward(_shown, 1.0 if Voice.is_live else 0.0, delta * 9.0)
	# While the microphone is open this is never hidden, not even for the first frame.
	visible = Voice.is_live or _shown > 0.0 or _broken > 0.0
	if visible:
		_chip.queue_redraw()


func _draw_chip() -> void:
	var font := UiLook.heading()
	if not Voice.is_live and _broken > 0.0:
		_draw_words(font, "No mic", Vector2(22, 6), 1.0)
		return
	var ring := clampf(Voice.level * 5.0, 0.0, 1.0) if Voice.is_sending else 0.0
	_chip.draw_circle(Vector2.ZERO, 20.0 + ring * 9.0, Color(LIVE, 0.34), true, -1.0, true)
	_chip.draw_texture_rect(picture(LIVE), Rect2(-18, -18, 36, 36), false)
	_draw_words(font, "LIVE" if Voice.is_sending else "", Vector2(0, -27), 0.5)


## "part" of the words is left of the place.
func _draw_words(font: Font, words: String, place: Vector2, part: float) -> void:
	var at := place - Vector2(font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x * part, 0)
	_chip.draw_string_outline(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 8, UiLook.INK)
	_chip.draw_string(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UiLook.CREAM)
