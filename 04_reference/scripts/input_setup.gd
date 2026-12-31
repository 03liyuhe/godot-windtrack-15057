extends RefCounted
# InputSetup: registers the named input actions used by the game.

const ACTIONS := ["move_left", "move_right", "jump", "dash", "slide", "restart", "pause", "ghost", "track_1", "track_2", "track_3"]

static func ensure_actions() -> void:
	for a in ACTIONS:
		if not InputMap.has_action(a):
			InputMap.add_action(a)
	_ensure("move_left", [KEY_A, KEY_LEFT])
	_ensure("move_right", [KEY_D, KEY_RIGHT])
	_ensure("jump", [KEY_SPACE, KEY_W, KEY_UP])
	_ensure("dash", [KEY_SHIFT])
	_ensure("slide", [KEY_S, KEY_DOWN])
	_ensure("restart", [KEY_R])
	_ensure("pause", [KEY_P])
	_ensure("ghost", [KEY_G])
	_ensure("track_1", [KEY_1])
	_ensure("track_2", [KEY_2])
	_ensure("track_3", [KEY_3])

static func _ensure(action: String, keys: Array) -> void:
	var existing := InputMap.action_get_events(action)
	if existing.size() > 0:
		return
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)

