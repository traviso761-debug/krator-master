extends Node
## The game's clock control (the owner, 2026-12-03, D12: "player can set clock with multiple levels of speed, like
## kenshi"; "'fast travel' = speeding up the game clock +/- hitching a ride on a ship or other transport"; "there is no
## instant teleport travel except maybe a high level relic"). ONE shared control every open-world scene takes, beside
## KGameMode (krator/game_mode.gd): pause, normal and faster steps, on keys and a small HUD row; the world runs at the
## level set. It does not move anything itself: the host steps its world through `advance`, which runs the world's own
## step in fixed sub-steps, so a world sped up is the same world as one walked at normal speed, only sooner.
##
## The hook, for any scene (the Xanadu sphere, the Party Yard; 01's xanadu_open.gd):
##   game_mode = KGameMode.attach(self, {..., "clock": {}})      # or KGameClock.attach(self, {}) alone
##   clock = game_mode.clock
##   func _process(dt): clock.advance(dt, func(d): world.step(d))   # every world step through it, in both modes
##   clock.event("encounter")     # anything of note: the speed drops back to normal (or pauses: the player's option)
##   clock.cap_fn = func(): return 2.0 if fighting else INF          # the most the level may be now
## Keys (while the host is in game mode, or always with no KGameMode): Space pause / go on, = faster, - slower.
## A host whose Space is taken (the Party Yard's tactical pause) passes {"pause_key": KEY_NONE}.
##
## PROPOSED to the Sim master (HANDOFF-06; the base rate and the steps are KGamePace's): `fight_cap`
## (the most while a fight is on), `on_event` (drop to "normal" or "pause"), `max_sub` (a sub-step's length).
class_name KGameClock

signal level_changed(level: int, scale: float)
signal dropped(why: String, to_level: int)

const GROUP := "krator_game_clock"

var levels: Array = KGamePace.LEVELS.duplicate()   # the steps: set in KGamePace, the one place
var level := 1
var on_event := "normal"           # "normal": an event drops the speed to 1x; "pause": it stops the clock
var fight_cap := 2.0               # the most a fight may run at (cap_fn's usual answer while one is on)
var max_sub := 0.25                # the longest sub-step, seconds of the world's time
var max_frame := 0.1               # the most real time one frame advances (a frame slower than this slows the world)
var cap_fn: Callable = Callable()  # () -> the most the scale may be now (INF: no cap)
var pause_key := KEY_SPACE
var faster_keys: Array = [KEY_EQUAL, KEY_KP_ADD]
var slower_keys: Array = [KEY_MINUS, KEY_KP_SUBTRACT]
var mode: Node = null              # the host's KGameMode, if any: keys only in game mode
var world_t := 0.0                 # seconds of the world's time advanced through this clock
var drops: Array = []              # [{why, from, to, t}]: every drop, for a test and a host's log
var hud: Control = null
var _resume := 1
var _btns: Array = []


static func attach(host: Node, o: Dictionary = {}) -> KGameClock:
	var c := KGameClock.new()
	c.name = "GameClock"
	if o.has("levels"):
		c.levels = (o["levels"] as Array).duplicate()
	c.level = clampi(int(o.get("level", 1)), 0, c.levels.size() - 1)
	c.on_event = str(o.get("on_event", c.on_event))
	c.fight_cap = float(o.get("fight_cap", c.fight_cap))
	c.max_sub = float(o.get("max_sub", c.max_sub))
	c.max_frame = float(o.get("max_frame", c.max_frame))
	c.pause_key = int(o.get("pause_key", KEY_SPACE))
	if o.get("cap_fn") is Callable:
		c.cap_fn = o["cap_fn"]
	c.mode = o.get("mode", null)
	c.add_to_group(GROUP)
	host.add_child(c)
	if bool(o.get("hud", true)):
		c._build_hud(host)
	return c


static func of(n: Node) -> KGameClock:
	if n == null or not n.is_inside_tree():
		return null
	return n.get_tree().get_first_node_in_group(GROUP) as KGameClock


## the scale the world runs at now: the level's, under the cap
func scale() -> float:
	var s := float(levels[level])
	if cap_fn.is_valid():
		s = minf(s, float(cap_fn.call()))
	return s


func is_paused() -> bool:
	return scale() <= 0.0


func set_level(i: int) -> void:
	i = clampi(i, 0, levels.size() - 1)
	if i == level:
		return
	if float(levels[i]) > 0.0:
		_resume = i
	level = i
	_sync_hud()
	level_changed.emit(level, scale())


func faster() -> void:
	set_level(level + 1)


func slower() -> void:
	set_level(maxi(level - 1, 0))


func toggle_pause() -> void:
	if float(levels[level]) <= 0.0:
		set_level(maxi(_resume, _normal()))
	else:
		_resume = level
		set_level(0)


## something of note happened (an encounter rolled, an arrival, a stop, an event): back to normal, or paused (the
## player's option); a clock already at normal or below is left as it is, unless the option is to pause
func event(why: String) -> void:
	var from := level
	var to := 0 if on_event == "pause" else _normal()
	if from <= to and not (on_event == "pause" and from != 0):
		return
	drops.append({"why": why, "from": from, "to": to, "t": world_t})
	set_level(to)
	dropped.emit(why, to)


func _normal() -> int:
	var i := levels.find(1.0)
	return i if i >= 0 else mini(1, levels.size() - 1)


## step the world by `dt` of real time at the scale set, in sub-steps of at most max_sub: `step` is called with each
## sub-step's length. A cap that falls mid-frame (a fight starting in a sub-step) holds the rest of the frame to it.
## -> the world's time advanced
func advance(dt: float, step: Callable) -> float:
	var total := 0.0
	var real_left := clampf(dt, 0.0, max_frame)   # (a slow frame slows the world: never more sub-steps, a slower frame, a spiral)
	var guard := 0
	while real_left > 1e-9 and guard < 4096:
		var s := scale()                 # (asked each sub-step: a fight or a drop inside the frame holds the rest of it)
		if s <= 0.0:
			break
		var d := minf(real_left * s, max_sub)
		step.call(d)
		total += d
		real_left -= d / s
		guard += 1
	world_t += total
	return total


# ------------------------------------------------------------------------------------------------ keys and the HUD row
func _unhandled_key_input(ev: InputEvent) -> void:
	var k := ev as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if mode != null and mode.has_method("is_game") and not bool(mode.call("is_game")):
		return
	if pause_key != KEY_NONE and k.keycode == pause_key:
		toggle_pause()
	elif k.keycode in faster_keys:
		faster()
	elif k.keycode in slower_keys:
		slower()
	else:
		return
	get_viewport().set_input_as_handled()


func _build_hud(host: Node) -> void:
	var layer := CanvasLayer.new()
	layer.name = "ClockHud"
	layer.layer = 5
	host.add_child(layer)
	var row := HBoxContainer.new()
	row.name = "ClockRow"
	row.anchor_left = 1.0
	row.anchor_right = 1.0
	row.offset_left = -360.0
	row.offset_right = -14.0
	row.offset_top = 12.0
	row.alignment = BoxContainer.ALIGNMENT_END
	layer.add_child(row)
	for i in levels.size():
		var b := Button.new()
		var s := float(levels[i])
		b.text = "II" if s <= 0.0 else ("%dx" % int(s) if s == floorf(s) else "%.1fx" % s)
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = "Pause (Space)" if s <= 0.0 else "The world at %s speed (= faster, - slower)" % b.text
		b.pressed.connect(func() -> void: set_level(i))
		row.add_child(b)
		_btns.append(b)
	hud = row
	_sync_hud()


func _sync_hud() -> void:
	for i in _btns.size():
		(_btns[i] as Button).set_pressed_no_signal(i == level)
