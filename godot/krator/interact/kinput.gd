## THE ACTION MAP (2026-12-17): the player's actions as named InputMap actions with a key and a gamepad button each, so a
## host asks for "k_interact" (not KEY_E) and the player can rebind it. Begun with the actions the interaction contract
## needs; the hosts' other key constants move over a few at a time (godot/krator/interact/README.md).
##   KInput.ensure()                          # once: every action here in the InputMap, with the player's saved bindings
##   Input.is_action_just_pressed("k_interact") / event.is_action_pressed("k_interact")
##   KInput.note(event)                       # from a host's _input: which device was used last
##   hud.set_prompt(text, sub, KInput.glyph("k_interact"))   # "E" on the keyboard, "X" on a pad
##   KInput.rebind("k_interact", event); KInput.save()
## Saved to user://krator_input.cfg ([keys] and [pad]: action -> keycode / button index). The idea is Cogito's input
## helper and its dynamic input icons (MIT; THIRD_PARTY_NOTICES.md); no code of it is here.
class_name KInput
extends RefCounted

const CFG := "user://krator_input.cfg"
## action -> [default key, default pad button, label]
const ACTIONS := {
	"k_interact": [KEY_E, JOY_BUTTON_X, "Interact"],
	"k_throw": [KEY_G, JOY_BUTTON_Y, "Throw"],
	"k_drop": [KEY_Q, JOY_BUTTON_B, "Set Down"],
	"k_cancel": [KEY_ESCAPE, JOY_BUTTON_BACK, "Cancel"],
	"k_pick_turn": [KEY_SPACE, JOY_BUTTON_A, "Turn the Lock"],
	"k_reveal": [KEY_ALT, JOY_BUTTON_LEFT_SHOULDER, "Show What Can Be Used (hold)"],       # (khighlight.gd: outlines while it is held)
	"k_goods": [KEY_CTRL, JOY_BUTTON_RIGHT_SHOULDER, "Show What Can Be Taken (hold)"],     # (... only of what holds things and what can be taken)
	"k_bag": [KEY_I, JOY_BUTTON_DPAD_UP, "Inventory"],
}
## a pad button's name as the common pads print it (Xbox layout: the Godot default's positions)
const PAD_NAMES := {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_BACK: "View",
	JOY_BUTTON_START: "Menu", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_LEFT_STICK: "LS", JOY_BUTTON_RIGHT_STICK: "RS", JOY_BUTTON_DPAD_UP: "D-Up", JOY_BUTTON_DPAD_DOWN: "D-Down",
	JOY_BUTTON_DPAD_LEFT: "D-Left", JOY_BUTTON_DPAD_RIGHT: "D-Right",
}

static var pad_last := false
static var _ready_done := false


## every action in the InputMap, the defaults overlaid by the saved bindings; safe to call again
static func ensure(path: String = CFG) -> void:
	var cf := ConfigFile.new()
	var have := cf.load(path) == OK
	for a: String in ACTIONS:
		var d: Array = ACTIONS[a]
		var key := int(cf.get_value("keys", a, d[0])) if have else int(d[0])
		var btn := int(cf.get_value("pad", a, d[1])) if have else int(d[1])
		if InputMap.has_action(a):
			InputMap.action_erase_events(a)
		else:
			InputMap.add_action(a)
		var k := InputEventKey.new()
		k.physical_keycode = key as Key
		InputMap.action_add_event(a, k)
		var j := InputEventJoypadButton.new()
		j.button_index = btn as JoyButton
		j.device = -1
		InputMap.action_add_event(a, j)
	_ready_done = true


static func _event(a: String, pad: bool) -> InputEvent:
	if not InputMap.has_action(a):
		return null
	for e: InputEvent in InputMap.action_get_events(a):
		if pad and e is InputEventJoypadButton:
			return e
		if not pad and e is InputEventKey:
			return e
	return null


## the key or button that does it now, as the prompt shows it (the device used last, or the one asked)
static func glyph(a: String, pad: Variant = null) -> String:
	if not _ready_done:
		ensure()
	var p: bool = pad_last if pad == null else bool(pad)
	var e := _event(a, p)
	if e is InputEventJoypadButton:
		return str(PAD_NAMES.get((e as InputEventJoypadButton).button_index, "Btn %d" % (e as InputEventJoypadButton).button_index))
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


## the action now on this key or button (the other device's binding kept); false for anything else
static func rebind(a: String, e: InputEvent) -> bool:
	if not ACTIONS.has(a) or not (e is InputEventKey or e is InputEventJoypadButton):
		return false
	if not _ready_done:
		ensure()
	var pad := e is InputEventJoypadButton
	var old := _event(a, pad)
	if old != null:
		InputMap.action_erase_event(a, old)
	var n: InputEvent
	if pad:
		var j := InputEventJoypadButton.new()
		j.button_index = (e as InputEventJoypadButton).button_index
		j.device = -1
		n = j
	else:
		var k := InputEventKey.new()
		k.physical_keycode = (e as InputEventKey).physical_keycode if (e as InputEventKey).physical_keycode != KEY_NONE else (e as InputEventKey).keycode
		n = k
	InputMap.action_add_event(a, n)
	return true


static func save(path: String = CFG) -> int:
	var cf := ConfigFile.new()
	for a: String in ACTIONS:
		var k := _event(a, false)
		var j := _event(a, true)
		if k != null:
			cf.set_value("keys", a, int((k as InputEventKey).physical_keycode))
		if j != null:
			cf.set_value("pad", a, int((j as InputEventJoypadButton).button_index))
	return cf.save(path)


## back to the defaults (and the saved file removed)
static func reset(path: String = CFG) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	ensure(path)
