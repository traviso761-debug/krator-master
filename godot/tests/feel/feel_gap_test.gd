extends SceneTree
## Input and game feel (docs/FEATURE-GAP-2026-12-21.md, "Game feel"; 2026-12-22), headless, each check with a negative:
##   python tools/harness.py lock --desc "feature-gap feel: headless test (normal priority)" --lane auto --stall 60 -- C:/Users/travi/Downloads/Godot_v4.7.2-stable_win64_console.exe --headless --path godot -s res://tests/feel/feel_gap_test.gd
##  - the action map: every action registered, the keyboard defaults what the hosts' raw keys were, pad defaults,
##    rebinding and the settings saved and loaded, reset to the default
##  - analogue speed: a half-pushed stick walks at half speed, a full one (and a key) at the walk speed; a
##    normalised-direction walker would fail it
##  - acceleration: the speed ramps and never passes the top speed
##  - the jump rule: coyote time lets a jump through 0.1 s off the edge and refuses it at 0.3 s; a press just before
##    landing fires on landing, an old one does not; no second jump in the air
##  - camera shake: nothing at trauma 0, bounded at trauma 1, nothing at accessibility scale 0; look-ahead bounded
##  - rumble: nothing without an active pad
##  - the easing helper: end points, no overshoot from the critically damped smoother

const KInputS := preload("res://krator/interact/kinput.gd")
const WW := preload("res://krator/world_walk.gd")
const KCamFeelS := preload("res://krator/feel/kcam_feel.gd")
const KRumbleS := preload("res://krator/feel/krumble.gd")
const KEaseS := preload("res://krator/feel/kease.gd")

const CFG := "user://feel_gap_test_input.cfg"

var passes := 0
var fails := 0
var done := false


func _ok(c: bool, msg: String) -> void:
	print(("PASS " if c else "FAIL ") + msg)
	if c:
		passes += 1
	else:
		fails += 1


func _key(kc: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = kc as Key
	e.pressed = true
	return e


func _btn(b: int) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = b as JoyButton
	e.pressed = true
	return e


func _axis(a: int, v: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = a as JoyAxis
	e.axis_value = v
	return e


func _input_map() -> void:
	KInputS.reset(CFG)
	var missing: Array = []
	for a: String in KInputS.all():
		if not InputMap.has_action(a):
			missing.append(a)
	var wanted := ["k_move_left", "k_move_right", "k_move_forward", "k_move_back", "k_look_left", "k_look_right", "k_look_up",
		"k_look_down", "k_jump", "k_sprint", "k_interact", "k_attack", "k_block", "k_dodge", "k_menu", "k_map",
		"k_clock_slower", "k_clock_faster"]
	for a: String in wanted:
		if not InputMap.has_action(a):
			missing.append(a)
	_ok(missing.is_empty() and KInputS.all().size() >= wanted.size(), "every action is in the InputMap after ensure (%d actions, missing %s)" % [KInputS.all().size(), str(missing)])
	_ok(not InputMap.has_action("k_fly_to_the_moon"), "(negative) an action that is not in the map is not registered")
	# the keyboard as the hosts' raw keys had it: WASD and arrows move, Space jumps, Shift sprints, E / Q / G / Esc
	var keys := {
		"k_move_forward": [KEY_W, KEY_UP], "k_move_back": [KEY_S, KEY_DOWN], "k_move_left": [KEY_A, KEY_LEFT],
		"k_move_right": [KEY_D, KEY_RIGHT], "k_jump": [KEY_SPACE], "k_sprint": [KEY_SHIFT], "k_interact": [KEY_E],
		"k_drop": [KEY_Q], "k_throw": [KEY_G], "k_cancel": [KEY_ESCAPE], "k_map": [KEY_M],
	}
	var bad: Array = []
	for a: String in keys:
		for kc: int in keys[a]:
			if not _key(kc).is_action_pressed(a):
				bad.append("%s/%s" % [a, OS.get_keycode_string(kc)])
	_ok(bad.is_empty(), "the keyboard defaults are unchanged: WASD + arrows, Space, Shift, E, Q, G, Esc, M (wrong: %s)" % str(bad))
	_ok(not _key(KEY_W).is_action_pressed("k_move_back") and not _key(KEY_SPACE).is_action_pressed("k_sprint"), "(negative) W does not move back, Space does not sprint")
	# the pad: sticks and buttons
	_ok(_axis(JOY_AXIS_LEFT_X, -1.0).is_action_pressed("k_move_left") and _axis(JOY_AXIS_LEFT_Y, -1.0).is_action_pressed("k_move_forward")
		and _axis(JOY_AXIS_RIGHT_X, 1.0).is_action_pressed("k_look_right") and _axis(JOY_AXIS_RIGHT_Y, 1.0).is_action_pressed("k_look_down")
		and _btn(JOY_BUTTON_A).is_action_pressed("k_jump") and _btn(JOY_BUTTON_LEFT_STICK).is_action_pressed("k_sprint")
		and _btn(JOY_BUTTON_RIGHT_SHOULDER).is_action_pressed("k_attack") and _btn(JOY_BUTTON_X).is_action_pressed("k_interact"),
		"the pad defaults: left stick moves, right stick looks, A jumps, LS sprints, RB attacks, X interacts")
	_ok(not _axis(JOY_AXIS_LEFT_X, 1.0).is_action_pressed("k_move_left") and not _axis(JOY_AXIS_RIGHT_X, 1.0).is_action_pressed("k_move_right"), "(negative) the stick pushed right is not move-left; the right stick does not move")
	_ok(KInputS.glyph("k_jump", false) == "Space" and KInputS.glyph("k_jump", true) == "A" and KInputS.glyph("k_look_left", true) == "R-Stick", "glyphs: Space / A to jump, R-Stick to look (%s, %s, %s)" % [KInputS.glyph("k_jump", false), KInputS.glyph("k_jump", true), KInputS.glyph("k_look_left", true)])
	# rebinding and settings, saved and loaded
	var r1 := KInputS.rebind("k_jump", _key(KEY_J))
	var r2 := KInputS.rebind("k_move_forward", _key(KEY_I))
	var r3 := KInputS.rebind("k_look_left", _axis(JOY_AXIS_LEFT_X, -1.0))
	var r4 := KInputS.rebind("k_jump", _axis(JOY_AXIS_LEFT_X, -1.0))
	KInputS.set_setting("pad_invert_y", true)
	KInputS.set_setting("pad_look_sens", 4.0)
	KInputS.set_setting("shake_scale", 0.0)
	KInputS.save(CFG)
	KInputS.ensure("user://feel_gap_test_no_such_file.cfg")   # the defaults again (not the saved file)
	var mid := _key(KEY_SPACE).is_action_pressed("k_jump") and not bool(KInputS.get_setting("pad_invert_y"))
	KInputS.ensure(CFG)
	_ok(r1 and r2 and r3 and mid and _key(KEY_J).is_action_pressed("k_jump") and not _key(KEY_SPACE).is_action_pressed("k_jump")
		and _key(KEY_I).is_action_pressed("k_move_forward") and _key(KEY_UP).is_action_pressed("k_move_forward") and not _key(KEY_W).is_action_pressed("k_move_forward")
		and _axis(JOY_AXIS_LEFT_X, -1.0).is_action_pressed("k_look_left") and _btn(JOY_BUTTON_A).is_action_pressed("k_jump"),
		"rebindings saved and loaded: J jumps (A still does), I moves forward beside the up arrow, the look axis moved")
	_ok(bool(KInputS.get_setting("pad_invert_y")) and absf(float(KInputS.get_setting("pad_look_sens")) - 4.0) < 1e-6 and float(KInputS.get_setting("shake_scale")) == 0.0, "settings saved and loaded: invert-Y on, look sensitivity 4.0, shake scale 0")
	_ok(not r4, "(negative) a stick direction is refused for a button action")
	KInputS.reset(CFG)
	_ok(_key(KEY_SPACE).is_action_pressed("k_jump") and not _key(KEY_J).is_action_pressed("k_jump") and not bool(KInputS.get_setting("pad_invert_y")) and float(KInputS.get_setting("shake_scale")) == 1.0, "(negative) reset: J no longer jumps, Space does, the settings are the defaults")
	# dead zone and look response (pure)
	var in_dz := KInputS.stick_response(Vector2(0.15, 0.05), 0.2)
	var half := KInputS.stick_response(Vector2(0.6, 0.0), 0.2)
	var over := KInputS.stick_response(Vector2(1.0, 1.0), 0.2)
	_ok(in_dz == Vector2.ZERO and absf(half.x - 0.5) < 1e-5 and over.length() <= 1.0 + 1e-5, "dead zone: nothing inside it, 0.6 reads 0.5 past a 0.2 zone, a corner is no longer than 1 (%.3f, %.3f)" % [half.x, over.length()])
	var lr := KInputS.look_rate(Vector2(0.0, 1.0), 2.6, false)
	var lri := KInputS.look_rate(Vector2(0.0, 1.0), 2.6, true)
	var lrh := KInputS.look_rate(Vector2(0.5, 0.0), 2.6, false)
	_ok(absf(lr.y - 2.6) < 1e-5 and absf(lri.y + 2.6) < 1e-5 and absf(lrh.x - 0.65) < 1e-5 and KInputS.look_rate(Vector2.ZERO, 2.6, false) == Vector2.ZERO, "pad look: full deflection is the sensitivity, invert-Y flips it, half deflection is a quarter (%.2f, %.2f, %.3f)" % [lr.y, lri.y, lrh.x])


## what a normalised-direction walker does (the old code): any input, however small, walks at the top speed
func _normalised_speed(iv: Vector2, top: float) -> float:
	return (Vector3(iv.x, 0.0, iv.y).normalized() * top).length() if iv.length() > 0.0 else 0.0


func _analogue() -> void:
	var top := 6.0   # world_walk's speed
	var h := WW.move_velocity(Vector2(0.0, -0.5), 0.7, top)
	var f := WW.move_velocity(Vector2(0.0, -1.0), 0.7, top)
	var d := WW.move_velocity(Vector2(0.70710678, -0.70710678), 0.0, top)
	_ok(absf(h.length() - top * 0.5) < 1e-4 and absf(f.length() - top) < 1e-4 and absf(d.length() - top) < 1e-4 and absf(h.y) < 1e-6,
		"analogue speed: magnitude 0.5 walks at half speed, 1.0 (and a key diagonal) at the walk speed (%.3f, %.3f, %.3f of %.1f)" % [h.length(), f.length(), d.length(), top])
	_ok(absf(_normalised_speed(Vector2(0.0, -0.5), top) - top * 0.5) > 1.0, "(negative) a normalised-direction walker gives %.1f m/s at magnitude 0.5: the half-speed check catches it" % _normalised_speed(Vector2(0.0, -0.5), top))
	_ok(WW.analog_speed(3.0, top) == top and WW.analog_speed(-1.0, top) == 0.0 and WW.move_velocity(Vector2.ZERO, 0.0, top) == Vector3.ZERO, "the speed is clamped: no input stands still, an over-long input is the walk speed, never more")
	# the same through the InputMap: the stick's strength, past the dead zone, is the walk's share of the top speed
	KInputS.reset(CFG)
	var dz := float(KInputS.get_setting("pad_deadzone"))
	Input.action_press("k_move_forward", dz + (1.0 - dz) * 0.5)
	var mv_half := KInputS.move_vector()
	Input.action_press("k_move_forward", 1.0)
	var mv_full := KInputS.move_vector()
	Input.action_press("k_move_forward", dz * 0.5)
	var mv_dead := KInputS.move_vector()
	Input.action_release("k_move_forward")
	var mv_none := KInputS.move_vector()
	_ok(absf(WW.move_velocity(mv_half, 0.0, top).length() - top * 0.5) < 1e-3 and absf(WW.move_velocity(mv_full, 0.0, top).length() - top) < 1e-3 and mv_full.y < 0.0,
		"through the action map: a stick halfway past its dead zone walks at half speed, a full one at the walk speed (%.3f, %.3f)" % [mv_half.length(), mv_full.length()])
	_ok(mv_dead == Vector2.ZERO and mv_none == Vector2.ZERO, "(negative) a stick inside its dead zone, or released, does not move the walker")
	# acceleration: a ramp, never over the top; the stop is short
	var v := Vector3.ZERO
	var first := WW.hvel_step(v, f, top, 1.0 / 60.0).length()
	var peak := 0.0
	for i: int in 30:
		v = WW.hvel_step(v, f, top, 1.0 / 60.0)
		peak = maxf(peak, v.length())
	var at_top := v.length()
	var steps_to_stop := 0
	while v.length() > 1e-4 and steps_to_stop < 200:
		v = WW.hvel_step(v, Vector3.ZERO, top, 1.0 / 60.0)
		steps_to_stop += 1
	_ok(first > 0.0 and first < top * 0.5 and absf(at_top - top) < 1e-4 and peak <= top + 1e-4, "acceleration: the first step is part speed (%.2f), the top speed is reached and never passed (%.3f, peak %.3f)" % [first, at_top, peak])
	_ok(steps_to_stop > 1 and float(steps_to_stop) / 60.0 <= WW.DECEL_TIME + 0.02, "deceleration: stopped in %.3f s (at most %.2f)" % [float(steps_to_stop) / 60.0, WW.DECEL_TIME])
	# turn smoothing: a quarter turn swings, at the same speed, without overshooting the new heading
	var side := WW.move_velocity(Vector2(1.0, 0.0), 0.7, top)
	var tv := f
	var one := WW.hvel_step(tv, side, top, 1.0 / 60.0)
	for i: int in 30:
		tv = WW.hvel_step(tv, side, top, 1.0 / 60.0)
	_ok(absf(one.length() - top) < 1e-3 and one.angle_to(f) > 0.01 and one.angle_to(side) > 0.01 and tv.distance_to(side) < 1e-3, "turn smoothing: a quarter turn swings at full speed and settles on the new heading (%.2f rad after one step)" % one.angle_to(f))


func _jump_run(air_before_press: float, dt: float = 1.0 / 60.0) -> bool:
	var st := {"air": 0.0, "buf": 0.0, "jumped": false}
	WW.jump_step(st, true, false, false, dt)   # standing
	var t := 0.0
	while t + dt < air_before_press - 1e-6:   # walked off the edge: falling, no press
		if WW.jump_step(st, false, false, false, dt):
			return true
		t += dt
	return WW.jump_step(st, false, true, true, air_before_press - t)


func _buffer_run(press_before_land: float, dt: float = 1.0 / 60.0) -> bool:
	var st := {"air": 0.0, "buf": 0.0, "jumped": true}   # in the air from a jump, long past the coyote window
	st["air"] = 1.0
	if WW.jump_step(st, false, true, true, dt):   # the press, in the air
		return true
	var t := 0.0
	while t + dt < press_before_land - 1e-6:   # the key let go, still falling
		if WW.jump_step(st, false, false, false, dt):
			return true
		t += dt
	return WW.jump_step(st, true, false, false, press_before_land - t)   # landing


func _jump() -> void:
	var st := {"air": 0.0, "buf": 0.0, "jumped": false}
	_ok(WW.jump_step(st, true, true, true, 1.0 / 60.0) and not WW.jump_step({"air": 0.0, "buf": 0.0, "jumped": false}, true, false, false, 1.0 / 60.0), "on the floor a press jumps; no press, no jump")
	_ok(WW.jump_step({"air": 0.0, "buf": 0.0, "jumped": false}, true, false, true, 1.0 / 60.0), "on the floor a held key jumps (as the walker did before)")
	_ok(_jump_run(0.1), "coyote time: a press 0.1 s after leaving the floor jumps (window %.2f s)" % WW.COYOTE)
	_ok(not _jump_run(0.3), "(negative) coyote time: a press 0.3 s after leaving the floor is refused")
	var held_off := {"air": 0.0, "buf": 0.0, "jumped": false}
	WW.jump_step(held_off, true, false, false, 1.0 / 60.0)
	_ok(not WW.jump_step(held_off, false, false, true, 0.05), "(negative) a key only held (pressed long ago) does not jump off the floor")
	# no second jump: after a jump the coyote window is spent
	var dj := {"air": 0.0, "buf": 0.0, "jumped": false}
	var j1 := WW.jump_step(dj, true, true, true, 1.0 / 60.0)
	WW.jump_step(dj, false, false, false, 0.03)
	var j2 := WW.jump_step(dj, false, true, true, 0.03)
	_ok(j1 and not j2, "(negative) no second jump in the air inside the coyote window")
	_ok(_buffer_run(0.08), "jump buffer: a press 0.08 s before landing jumps on landing (window %.2f s)" % WW.JUMP_BUFFER)
	_ok(not _buffer_run(0.3), "(negative) jump buffer: a press 0.3 s before landing is forgotten")
	_ok(WW.JUMP_V == 5.2 and WW.COYOTE >= 0.12 and WW.COYOTE <= 0.15 and absf(WW.JUMP_BUFFER - 0.12) < 0.03, "the jump's take-off speed is unchanged (%.1f m/s); the windows are %.2f and %.2f s" % [WW.JUMP_V, WW.COYOTE, WW.JUMP_BUFFER])


func _shake() -> void:
	var z := KCamFeelS.shake(0.0, 3.7, 1.0)
	_ok((z["rot"] as Vector3) == Vector3.ZERO and (z["off"] as Vector3) == Vector3.ZERO, "shake: nothing at trauma 0")
	var max_rot := 0.0
	var max_off := 0.0
	var over := 0
	var moved := 0
	for i: int in 2000:
		var s := KCamFeelS.shake(1.0, float(i) * 0.0137, 1.0)
		var r: Vector3 = s["rot"]
		var o: Vector3 = s["off"]
		if absf(r.x) > KCamFeelS.MAX_PITCH + 1e-6 or absf(r.y) > KCamFeelS.MAX_YAW + 1e-6 or absf(r.z) > KCamFeelS.MAX_ROLL + 1e-6 or absf(o.x) > KCamFeelS.MAX_OFFSET + 1e-6 or absf(o.y) > KCamFeelS.MAX_OFFSET + 1e-6 or o.z != 0.0:
			over += 1
		if r.length() > 0.003:
			moved += 1
		max_rot = maxf(max_rot, r.length())
		max_off = maxf(max_off, o.length())
	_ok(over == 0 and moved > 1000, "shake: bounded at trauma 1 over 2000 samples (largest %.4f rad, %.3f m; %d moved)" % [max_rot, max_off, moved])
	var half := KCamFeelS.shake(0.5, 1.234, 1.0)
	var full := KCamFeelS.shake(1.0, 1.234, 1.0)
	_ok(((half["rot"] as Vector3) * 4.0).distance_to(full["rot"] as Vector3) < 1e-6 and (full["rot"] as Vector3).length() > 0.0, "shake is trauma squared: half the trauma is a quarter of the shake")
	var off0 := KCamFeelS.shake(1.0, 1.234, 0.0)
	_ok((off0["rot"] as Vector3) == Vector3.ZERO and (off0["off"] as Vector3) == Vector3.ZERO, "shake: nothing at accessibility scale 0, even at trauma 1")
	# the shared trauma and a camera
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.global_position = Vector3(10.0, 2.0, 0.0)
	KCamFeelS.clear()
	KCamFeelS.shake_scale = 1.0
	var rest := cam.global_transform
	KCamFeelS.apply(cam, 1.0 / 60.0)   # (the listener is the camera now)
	_ok(cam.global_transform.is_equal_approx(rest), "a camera with no trauma is not moved")
	var far := KCamFeelS.add_trauma(0.8, Vector3(500.0, 0.0, 0.0), 40.0)
	var near := KCamFeelS.add_trauma(0.8, Vector3(12.0, 2.0, 0.0), 40.0)
	_ok(far == 0.0 and near > 0.6 and near < 0.8 and KCamFeelS.falloff(40.0, 40.0) == 0.0 and KCamFeelS.falloff(0.0, 40.0) == 1.0, "add_trauma: a blast 490 m off with a 40 m reach adds nothing, one 2 m off adds %.2f of 0.8" % near)
	var off := KCamFeelS.apply(cam, 1.0 / 60.0)
	var shaken := not cam.global_transform.is_equal_approx(rest)
	cam.position -= off
	_ok(shaken and cam.position.distance_to(rest.origin) < 1e-5 and off.length() <= KCamFeelS.MAX_OFFSET * 1.5, "with trauma the camera is shaken; taking the returned offset out puts it back (%.4f m)" % off.length())
	cam.global_transform = rest
	KCamFeelS.shake_scale = 0.0
	KCamFeelS.trauma = 1.0
	var off_s := KCamFeelS.apply(cam, 1.0 / 60.0)
	_ok(off_s == Vector3.ZERO and cam.global_transform.is_equal_approx(rest) and KCamFeelS.trauma < 1.0, "(negative) at scale 0 a camera at trauma 1 is not moved, and the trauma still decays")
	KCamFeelS.shake_scale = 1.0
	var tr := 1.0
	var n := 0
	while tr > 0.0 and n < 1000:
		tr = KCamFeelS.decay(tr, 1.0 / 60.0)
		n += 1
	_ok(tr == 0.0 and n > 20 and n < 120, "trauma decays to nothing (from 1 in %.2f s)" % (float(n) / 60.0))
	KCamFeelS.clear()
	cam.queue_free()
	# look-ahead
	var la_walk := KCamFeelS.look_ahead(Vector3(1.43, -3.0, 0.0))
	var la_fast := KCamFeelS.look_ahead(Vector3(300.0, 50.0, -400.0))
	_ok(la_fast.length() <= KCamFeelS.LEAD_MAX + 1e-5 and la_fast.y == 0.0 and la_walk.y == 0.0 and absf(la_walk.x - 1.43 * KCamFeelS.LEAD_GAIN) < 1e-5 and KCamFeelS.look_ahead(Vector3.ZERO) == Vector3.ZERO,
		"look-ahead: level, along the motion, bounded (%.2f m at 500 m/s, %.2f m at a walk, 0 at rest)" % [la_fast.length(), la_walk.length()])
	var lead := Vector3.ZERO
	var lead_max := 0.0
	for i: int in 240:
		lead = KCamFeelS.lead_step(lead, Vector3(300.0, 0.0, -400.0), 1.0 / 60.0)
		lead_max = maxf(lead_max, lead.length())
	var one_step := KCamFeelS.lead_step(Vector3.ZERO, Vector3(300.0, 0.0, -400.0), 1.0 / 60.0).length()
	_ok(lead_max <= KCamFeelS.LEAD_MAX + 1e-5 and lead.length() > KCamFeelS.LEAD_MAX * 0.95 and one_step < KCamFeelS.LEAD_MAX * 0.2, "the eased lead stays inside the bound and does not jump there (one step %.3f m, settled %.3f m)" % [one_step, lead.length()])


func _rumble() -> void:
	var pads := Input.get_connected_joypads().size()
	var was := KInputS.pad_last
	var before := KRumbleS.plays
	KRumbleS.intensity = 1.0
	KInputS.pad_last = false
	var kb := KRumbleS.play("hit")
	_ok(not kb and KRumbleS.plays == before and KRumbleS.device() == -1, "rumble: a no-op while the keyboard is the device in use (%d pad(s) connected)" % pads)
	if pads == 0:
		KInputS.pad_last = true
		var np := KRumbleS.play("land", 1.0)
		_ok(not np and KRumbleS.plays == before and not KInputS.pad_active(), "rumble: a no-op with no pad connected, even if a pad was noted last")
	else:
		print("SKIP rumble with no pad connected: this machine has %d pad(s); not vibrated from a test" % pads)
	KInputS.pad_last = was
	var s := KRumbleS.strengths("hit", 1.0, 1.0)
	var s_half := KRumbleS.strengths("hit", 0.5, 1.0)
	var named := true
	for ev: String in ["hit", "block", "land", "thunder", "cart_rut"]:
		var e := KRumbleS.strengths(ev, 1.0, 1.0)
		named = named and e.z > 0.0 and e.x <= 1.0 and e.y <= 1.0 and (e.x > 0.0 or e.y > 0.0)
	_ok(named and absf(s_half.y - s.y * 0.5) < 1e-6, "rumble events: hit, block, land, thunder and cart rut each have strengths in 0..1 and a time; the scale scales them")
	_ok(KRumbleS.strengths("hit", 1.0, 0.0) == Vector3.ZERO and KRumbleS.strengths("no_such_event", 1.0, 1.0) == Vector3.ZERO, "(negative) intensity 0 or an unknown event is no vibration")


func _ease() -> void:
	var bad: Array = []
	for c: String in ["linear", "in_quad", "out_quad", "in_out_quad", "in_cubic", "out_cubic", "in_out_cubic", "out_expo", "out_back", "smoothstep", "smootherstep"]:
		if absf(KEaseS.curve(c, 0.0)) > 1e-6 or absf(KEaseS.curve(c, 1.0) - 1.0) > 1e-6 or absf(KEaseS.curve(c, 2.0) - 1.0) > 1e-6:
			bad.append(c)
	_ok(bad.is_empty() and KEaseS.in_quad(0.5) < 0.5 and KEaseS.out_quad(0.5) > 0.5 and absf(KEaseS.in_out_cubic(0.5) - 0.5) < 1e-6 and KEaseS.out_back(0.7) > 1.0, "easing: every curve runs 0 to 1 (clamped); in is slow first, out is fast first, back overshoots (wrong: %s)" % str(bad))
	var x := 0.0
	var vel := 0.0
	var peak := 0.0
	for i: int in 120:
		var r := KEaseS.smooth_damp(x, 1.0, vel, 0.2, 1.0 / 60.0)
		x = r.x
		vel = r.y
		peak = maxf(peak, x)
	var a := KEaseS.damp(0.0, 1.0, 5.0, 0.1)
	var b := KEaseS.damp(KEaseS.damp(0.0, 1.0, 5.0, 0.05), 1.0, 5.0, 0.05)
	_ok(peak <= 1.0 + 1e-6 and absf(x - 1.0) < 1e-3 and absf(a - b) < 1e-6, "the critically damped smoother reaches the target without overshoot (peak %.5f); damp is the same in one step or two" % peak)
	_ok(absf(lerpf(0.0, 1.0, 0.5) - KEaseS.damp(0.0, 1.0, 5.0, 0.1)) > 0.05, "(negative) a fixed lerp weight is not the frame-rate-independent damp (%.3f against 0.500)" % a)


func _process(_dt: float) -> bool:
	if done:
		return true
	done = true
	_input_map()
	_analogue()
	_jump()
	_shake()
	_rumble()
	_ease()
	KInputS.reset(CFG)   # (the test's file removed)
	KInputS.ensure()
	print("RESULT pass=%d fail=%d" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
