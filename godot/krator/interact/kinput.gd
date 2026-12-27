## THE ACTION MAP (2026-12-17; the full map 2026-12-22): the player's actions as named InputMap actions with a key and a
## gamepad button (or stick axis) each, so a host asks for "k_interact" (not KEY_E) and the player can rebind it. Registered
## at run time: project.godot has no [input] section. The hosts' own key constants move over a few at a time
## (godot/krator/interact/README.md).
##   KInput.ensure()                          # once: every action here in the InputMap, with the player's saved bindings
##   Input.is_action_just_pressed("k_interact") / event.is_action_pressed("k_interact")
##   KInput.move_vector()                     # left stick (analogue, dead zone applied) or WASD / arrows (full): x right, y back
##   KInput.look_vector()                     # right stick, radians a second (sensitivity and invert-Y applied); the mouse stays the host's
##   KInput.note(event)                       # from a host's _input: which device was used last
##   hud.set_prompt(text, sub, KInput.glyph("k_interact"))   # "E" on the keyboard, "X" on a pad
##   KInput.rebind("k_interact", event); KInput.save()
##   KInput.set_setting("pad_invert_y", true); KInput.save()
## Saved to user://krator_input.cfg ([keys], [keys2] and [pad]: action -> keycode / button index; [axes]: action -> axis * 2
## + (1 when positive); [settings]). The idea is Cogito's input helper and its dynamic input icons (MIT;
## THIRD_PARTY_NOTICES.md); no code of it is here.
class_name KInput
extends RefCounted

const CFG := "user://krator_input.cfg"
## action -> [default key (KEY_NONE: none), default pad button (-1: none), label]
const ACTIONS := {
	"k_interact": [KEY_E, JOY_BUTTON_X, "Interact"],
	"k_throw": [KEY_G, JOY_BUTTON_Y, "Throw"],
	"k_drop": [KEY_Q, JOY_BUTTON_B, "Set Down"],
	"k_cancel": [KEY_ESCAPE, JOY_BUTTON_BACK, "Cancel"],
	"k_pick_turn": [KEY_SPACE, JOY_BUTTON_A, "Turn the Lock"],
	"k_jump": [KEY_SPACE, JOY_BUTTON_A, "Jump"],
	"k_sprint": [KEY_SHIFT, JOY_BUTTON_LEFT_STICK, "Sprint"],
	"k_attack": [KEY_1, JOY_BUTTON_RIGHT_SHOULDER, "Attack"],
	"k_block": [KEY_2, JOY_BUTTON_LEFT_SHOULDER, "Block"],
	"k_dodge": [KEY_3, JOY_BUTTON_RIGHT_STICK, "Dodge"],
	"k_menu": [KEY_ESCAPE, JOY_BUTTON_START, "Menu"],
	"k_map": [KEY_M, JOY_BUTTON_DPAD_UP, "Map"],
	"k_clock_slower": [KEY_COMMA, JOY_BUTTON_DPAD_LEFT, "Clock Slower"],
	"k_clock_faster": [KEY_PERIOD, JOY_BUTTON_DPAD_RIGHT, "Clock Faster"],
	"k_reveal": [KEY_ALT, JOY_BUTTON_LEFT_SHOULDER, "Show What Can Be Used (hold)"],       # (khighlight.gd: outlines while it is held)
	"k_goods": [KEY_CTRL, JOY_BUTTON_RIGHT_SHOULDER, "Show What Can Be Taken (hold)"],     # (... only of what holds things and what can be taken)
	"k_bag": [KEY_I, JOY_BUTTON_DPAD_UP, "Inventory"],
}
## analogue action -> [default keys (first: primary, second: alternate), default stick axis, its sign, label]
const AXES := {
	"k_move_left": [[KEY_A, KEY_LEFT], JOY_AXIS_LEFT_X, -1, "Move Left"],
	"k_move_right": [[KEY_D, KEY_RIGHT], JOY_AXIS_LEFT_X, 1, "Move Right"],
	"k_move_forward": [[KEY_W, KEY_UP], JOY_AXIS_LEFT_Y, -1, "Move Forward"],
	"k_move_back": [[KEY_S, KEY_DOWN], JOY_AXIS_LEFT_Y, 1, "Move Back"],
	"k_look_left": [[], JOY_AXIS_RIGHT_X, -1, "Look Left"],
	"k_look_right": [[], JOY_AXIS_RIGHT_X, 1, "Look Right"],
	"k_look_up": [[], JOY_AXIS_RIGHT_Y, -1, "Look Up"],
	"k_look_down": [[], JOY_AXIS_RIGHT_Y, 1, "Look Down"],
}
## the player's input and feel settings, saved beside the bindings
const SETTINGS := {
	"pad_deadzone": 0.2,          # left stick (move): below it nothing, above it rescaled to 0..1
	"pad_look_deadzone": 0.15,    # right stick (look)
	"pad_look_sens": 2.6,         # radians a second at full deflection
	"pad_invert_y": false,
	"shake_scale": 1.0,           # KCamFeel: 0 turns camera shake off (accessibility)
	"rumble": 1.0,                # KRumble: 0 turns pad vibration off
}
## a pad button's name as the common pads print it (Xbox layout: the Godot default's positions)
const PAD_NAMES := {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_BACK: "View",
	JOY_BUTTON_START: "Menu", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_LEFT_STICK: "LS", JOY_BUTTON_RIGHT_STICK: "RS", JOY_BUTTON_DPAD_UP: "D-Up", JOY_BUTTON_DPAD_DOWN: "D-Down",
	JOY_BUTTON_DPAD_LEFT: "D-Left", JOY_BUTTON_DPAD_RIGHT: "D-Right",
}
const AXIS_NAMES := {
	JOY_AXIS_LEFT_X: "L-Stick", JOY_AXIS_LEFT_Y: "L-Stick", JOY_AXIS_RIGHT_X: "R-Stick", JOY_AXIS_RIGHT_Y: "R-Stick",
	JOY_AXIS_TRIGGER_LEFT: "LT", JOY_AXIS_TRIGGER_RIGHT: "RT",
}

static var pad_last := false
static var settings: Dictionary = SETTINGS.duplicate()
static var _ready_done := false


static func _add_key(a: String, key: int) -> void:
	if key == KEY_NONE or key < 0:
		return
	var k := InputEventKey.new()
	k.physical_keycode = key as Key
	InputMap.action_add_event(a, k)


static func _fresh(a: String, deadzone: float) -> void:
	if InputMap.has_action(a):
		InputMap.action_erase_events(a)
	else:
		InputMap.add_action(a)
	InputMap.action_set_deadzone(a, deadzone)


## every action in the InputMap, the defaults overlaid by the saved bindings; safe to call again
static func ensure(path: String = CFG) -> void:
	var cf := ConfigFile.new()
	var have := cf.load(path) == OK
	settings = SETTINGS.duplicate()
	if have:
		for s: String in SETTINGS:
			var v: Variant = cf.get_value("settings", s, SETTINGS[s])
			settings[s] = bool(v) if SETTINGS[s] is bool else clampf(float(v), 0.0, 20.0)
	for a: String in ACTIONS:
		var d: Array = ACTIONS[a]
		var key := int(cf.get_value("keys", a, d[0])) if have else int(d[0])
		var btn := int(cf.get_value("pad", a, d[1])) if have else int(d[1])
		_fresh(a, 0.5)
		_add_key(a, key)
		if btn >= 0:
			var j := InputEventJoypadButton.new()
			j.button_index = btn as JoyButton
			j.device = -1
			InputMap.action_add_event(a, j)
	for a: String in AXES:
		var d: Array = AXES[a]
		var keys: Array = d[0]
		var k1 := int(keys[0]) if keys.size() > 0 else int(KEY_NONE)
		var k2 := int(keys[1]) if keys.size() > 1 else int(KEY_NONE)
		var ax := int(d[1]) * 2 + (1 if int(d[2]) > 0 else 0)
		if have:
			k1 = int(cf.get_value("keys", a, k1))
			k2 = int(cf.get_value("keys2", a, k2))
			ax = int(cf.get_value("axes", a, ax))
		_fresh(a, float(settings["pad_look_deadzone"] if a.begins_with("k_look") else settings["pad_deadzone"]))
		_add_key(a, k1)
		_add_key(a, k2)
		if ax >= 0:
			var m := InputEventJoypadMotion.new()
			m.axis = (ax >> 1) as JoyAxis
			m.axis_value = 1.0 if (ax & 1) == 1 else -1.0
			m.device = -1
			InputMap.action_add_event(a, m)
	_ready_done = true


## ensure(), unless it has run already (a host that only reads the actions)
static func ensure_once() -> void:
	if not _ready_done:
		ensure()


## every action's name, the buttons then the axes (a rebinding screen lists them)
static func all() -> Array:
	return ACTIONS.keys() + AXES.keys()


static func label(a: String) -> String:
	if ACTIONS.has(a):
		return str(ACTIONS[a][2])
	if AXES.has(a):
		return str(AXES[a][3])
	return a


static func _event(a: String, pad: bool) -> InputEvent:
	if not InputMap.has_action(a):
		return null
	for e: InputEvent in InputMap.action_get_events(a):
		if pad and (e is InputEventJoypadButton or e is InputEventJoypadMotion):
			return e
		if not pad and e is InputEventKey:
			return e
	return null


## the alternate key of an analogue action (the arrows beside WASD), or null
static func _key2(a: String) -> InputEventKey:
	if not InputMap.has_action(a):
		return null
	var n := 0
	for e: InputEvent in InputMap.action_get_events(a):
		if e is InputEventKey:
			n += 1
			if n == 2:
				return e as InputEventKey
	return null


## the key or button that does it now, as the prompt shows it (the device used last, or the one asked)
static func glyph(a: String, pad: Variant = null) -> String:
	if not _ready_done:
		ensure()
	var p: bool = pad_last if pad == null else bool(pad)
	var e := _event(a, p)
	if e is InputEventJoypadButton:
		return str(PAD_NAMES.get((e as InputEventJoypadButton).button_index, "Btn %d" % (e as InputEventJoypadButton).button_index))
	if e is InputEventJoypadMotion:
		return str(AXIS_NAMES.get((e as InputEventJoypadMotion).axis, "Axis %d" % (e as InputEventJoypadMotion).axis))
	if e is InputEventKey:
		var kc := (e as InputEventKey).physical_keycode
		return OS.get_keycode_string(kc) if kc != KEY_NONE else "?"
	return "?"


## which device the player used last (a host's _input passes every event)
static func note(e: InputEvent) -> void:
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf((e as InputEventJoypadMotion).axis_value) > 0.4):
		pad_last = true
	elif e is InputEventKey or e is InputEventMouseButton:
		pad_last = false


## a pad is plugged in and was the device used last (rumble and pad prompts ask this)
static func pad_active() -> bool:
	return pad_last and Input.get_connected_joypads().size() > 0


## the action now on this key, button or stick direction (the other device's binding kept); false for anything else.
## A button action takes a key or a pad button; an analogue action takes a key (its primary) or a stick direction.
static func rebind(a: String, e: InputEvent) -> bool:
	var axis_action := AXES.has(a)
	if not ACTIONS.has(a) and not axis_action:
		return false
	var ok := e is InputEventKey or (e is InputEventJoypadMotion if axis_action else e is InputEventJoypadButton)
	if not ok:
		return false
	if not _ready_done:
		ensure()
	var pad := not (e is InputEventKey)
	var old := _event(a, pad)
	var others: Array = []   # what stays, in its order (the new primary key goes before the alternate key)
	for o: InputEvent in InputMap.action_get_events(a):
		if o != old:
			others.append(o)
	var n: InputEvent
	if e is InputEventJoypadButton:
		var j := InputEventJoypadButton.new()
		j.button_index = (e as InputEventJoypadButton).button_index
		j.device = -1
		n = j
	elif e is InputEventJoypadMotion:
		var m := InputEventJoypadMotion.new()
		m.axis = (e as InputEventJoypadMotion).axis
		m.axis_value = 1.0 if (e as InputEventJoypadMotion).axis_value >= 0.0 else -1.0
		m.device = -1
		n = m
	else:
		var k := InputEventKey.new()
		k.physical_keycode = (e as InputEventKey).physical_keycode if (e as InputEventKey).physical_keycode != KEY_NONE else (e as InputEventKey).keycode
		n = k
	InputMap.action_erase_events(a)
	InputMap.action_add_event(a, n)
	for o: InputEvent in others:
		InputMap.action_add_event(a, o)
	return true


static func save(path: String = CFG) -> int:
	var cf := ConfigFile.new()
	for a: String in ACTIONS:
		var k := _event(a, false)
		var j := _event(a, true)
		cf.set_value("keys", a, int((k as InputEventKey).physical_keycode) if k != null else int(KEY_NONE))
		cf.set_value("pad", a, int((j as InputEventJoypadButton).button_index) if j is InputEventJoypadButton else -1)
	for a: String in AXES:
		var k := _event(a, false)
		var k2 := _key2(a)
		var m := _event(a, true)
		cf.set_value("keys", a, int((k as InputEventKey).physical_keycode) if k != null else int(KEY_NONE))
		cf.set_value("keys2", a, int(k2.physical_keycode) if k2 != null else int(KEY_NONE))
		if m is InputEventJoypadMotion:
			cf.set_value("axes", a, int((m as InputEventJoypadMotion).axis) * 2 + (1 if (m as InputEventJoypadMotion).axis_value > 0.0 else 0))
		else:
			cf.set_value("axes", a, -1)
	for s: String in SETTINGS:
		cf.set_value("settings", s, settings.get(s, SETTINGS[s]))
	return cf.save(path)


## back to the defaults (and the saved file removed)
static func reset(path: String = CFG) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	ensure(path)


static func get_setting(s: String) -> Variant:
	if not _ready_done:
		ensure()
	return settings.get(s, SETTINGS.get(s))


## a setting changed now (save() keeps it); the dead zones reach the InputMap at once
static func set_setting(s: String, v: Variant) -> void:
	if not SETTINGS.has(s):
		return
	if not _ready_done:
		ensure()
	settings[s] = bool(v) if SETTINGS[s] is bool else clampf(float(v), 0.0, 20.0)
	if s == "pad_deadzone" or s == "pad_look_deadzone":
		for a: String in AXES:
			if a.begins_with("k_look") == (s == "pad_look_deadzone"):
				InputMap.action_set_deadzone(a, float(settings[s]))


## a stick's reading with a round dead zone: nothing below it, rescaled to 0..1 above it, never longer than 1 (pure)
static func stick_response(raw: Vector2, deadzone: float) -> Vector2:
	var l := raw.length()
	var dz := clampf(deadzone, 0.0, 0.95)
	if l <= dz or l <= 0.0:
		return Vector2.ZERO
	return raw / l * clampf((l - dz) / (1.0 - dz), 0.0, 1.0)


## the look rate in radians a second from a stick reading already past its dead zone: a squared response for fine aim,
## the sensitivity, and invert-Y (pure). x > 0 turns right, y > 0 looks down (as mouse motion does).
static func look_rate(v: Vector2, sens: float, invert_y: bool) -> Vector2:
	var l := minf(v.length(), 1.0)
	if l <= 0.0:
		return Vector2.ZERO
	var out := v / v.length() * (l * l) * sens
	if invert_y:
		out.y = -out.y
	return out


## the move input: x right, y back (forward is negative), length 0..1. A stick gives its deflection, keys give 1.
static func move_vector() -> Vector2:
	if not _ready_done:
		ensure()
	return Input.get_vector("k_move_left", "k_move_right", "k_move_forward", "k_move_back", float(settings["pad_deadzone"]))


## the pad's look input in radians a second (zero with no pad): feed it, times dt, to the camera's own look function
static func look_vector() -> Vector2:
	if not _ready_done:
		ensure()
	var v := Input.get_vector("k_look_left", "k_look_right", "k_look_up", "k_look_down", float(settings["pad_look_deadzone"]))
	return look_rate(v, float(settings["pad_look_sens"]), bool(settings["pad_invert_y"]))
