class_name Pointer
extends RefCounted
## The only place that changes the mouse. A scene says what the mouse does while playing (play_with), and a menu
## on top of it borrows the mouse (borrow) until it closes (give_back). Setting Input.mouse_mode anywhere else
## makes the mouse jump or disappear behind an open menu.

## After catching the mouse, Windows still reports the jump to the middle. The player should not look around by that.
const SETTLE_MSEC := 90

static var _playing := Input.MOUSE_MODE_VISIBLE
static var _menus: Array[Node] = []
static var _settled_at := 0


static func play_with(mode: Input.MouseMode) -> void:
	_playing = mode
	_apply()


static func borrow(menu: Node) -> void:
	if menu in _menus:
		return
	_menus.append(menu)
	# When the whole scene goes away, the next scene decides. Catching the mouse in between would make it jump.
	menu.tree_exiting.connect(_forget.bind(menu), CONNECT_ONE_SHOT)
	_apply()


static func give_back(menu: Node) -> void:
	if menu.tree_exiting.is_connected(_forget):
		menu.tree_exiting.disconnect(_forget)
	_menus.erase(menu)
	_apply()


## What the mouse should be doing now.
static func wanted() -> Input.MouseMode:
	return _playing if _menus.is_empty() else Input.MOUSE_MODE_VISIBLE


## False just after the mouse was caught.
static func is_settled() -> bool:
	return Time.get_ticks_msec() >= _settled_at


static func is_borrowed() -> bool:
	return not _menus.is_empty()


static func _forget(menu: Node) -> void:
	_menus.erase(menu)


static func _apply() -> void:
	var mode := wanted()
	if Input.mouse_mode == mode:
		return
	Input.mouse_mode = mode
	_settled_at = Time.get_ticks_msec() + SETTLE_MSEC
