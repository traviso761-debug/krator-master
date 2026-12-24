extends SceneTree
## The step in which a clip that plays once comes to its end (krator/character/kchar_figure.gd), headless:
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "clip end test" -- \
##     godot --headless --path godot --script res://tests/character/clip_end_test.gd
## Every such clip on both bodies, stepped in full (as people near the camera are) through its end and back to the idle:
## no joint goes further in that step, or in the next, than it was going before. (That step showed the clip's bare pose,
## without the posture: the head flicked 10 cm forward for one frame.) Then one who stays down where a fall ends: nothing
## jumps as it ends and nothing creeps after; one laid down there at once lies the same; a player a host has stopped is
## left as it stands. The same step for a child, for the hem of a coat and, in the crowd's light step too, for hands on
## an axe. PASS or FAIL per check; a garment whose git-ignored piece is not in the checkout is skipped.
const Lap := preload("res://tests/character/crowd_lap_test.gd")
const BODIES := ["mpfb_male", "mpfb_female"]
const FALLS := ["knock_down", "fall_down", "die", "dead", "ual_death"]
const AXED := ["axe_chop", "blunt_swing", "slash_charged", "parry_2h"]      # those that hold an axe in both hands
const WORN := ["axe_chop", "attack", "throw", "ual_sit_up"]                 # those a dressed figure is put through
const JOINTS := ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand",
	"RightShoulder", "RightArm", "RightForeArm", "RightHand", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase",
	"RightUpLeg", "RightLeg", "RightFoot", "RightToeBase"]
const DT := 1.0 / 60.0
const STEP := 0.02               # metres a joint may go in the step a clip ends in, and in the next ...
const MORE := 1.5                # ... or this many times its longest of the three steps before (a clip that ends in a swing)
const HEM := 0.06                # and a hem (cloth in a swing goes as far in a step of its own accord)
const CREEP := 0.002             # and a joint in the second after a fall

var f := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	KratorSimCrowd._ensure_peoples()
	for body: String in BODIES:
		_bare(body)
	for row: Array in [["mpfb_male", 9, "beast_m_peasant_shirt", "voth_m_trade_kilt"], ["mpfb_female", 9, "beast_f_peasant_shirt", "voth_f_trade_skirt"],
			["mpfb_male", 0, "brn_m_noble_deel", "brn_m_trade_trousers"], ["mpfb_male", 0, "tng_m_bookman_coat", "brn_m_trade_trousers"],
			["mpfb_female", 0, "brn_f_noble_deel", "brn_f_trade_trousers"]]:
		_dressed(row)
	print("clip_end_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _bare(body: String) -> void:
	var fig: KCharFigure = KratorSimCrowd.create_cached_figure(body)
	root.add_child(fig)
	fig.set_process(false)
	var rec: Dictionary = KratorSimCrowd.build_cultural_record(8800, fig.kit, "beast_riders", "peasant", null)
	rec["hair"] = null
	for slot: String in rec["armour"]:
		rec["armour"][slot] = null
	fig.apply(rec)
	fig.cloth = false
	var once := []
	for c: Dictionary in fig.skel["clips"]:
		if c.get("loop", true) == false and fig.player.has_animation(String(c["name"])):
			once.append(String(c["name"]))
	var bad := PackedStringArray()
	var worst := [0.0, ""]
	for clip: String in once:
		var r := _through(fig, clip, true, _joints)
		if not _smooth(r, STEP):
			bad.append(clip)
		if not r.is_empty() and r["jump"] > worst[0]:
			worst = [r["jump"], "%s, %s" % [clip, JOINTS[r["at"]]]]
	ok("%s: back to the idle, no joint jumps in the step a clip ends in" % body, bad.is_empty() and once.size() > 100,
		"%d of %d clips; at most %.0f mm more than before it (%s)" % [bad.size(), once.size(), worst[0] * 1000.0, worst[1]])
	# hands on an axe (a stand-in for the tool itself: where the hands go is in props.json)
	var glb := "%s/%s" % [fig.dir, String(fig.props["axe"].get("glb", "pieces/props/axe.glb"))]
	if not KCharFigure._prop_cache.has(glb):
		KCharFigure._prop_cache[glb] = Node3D.new()
	fig.hold({"R": "axe", "both": true})
	for full: bool in [true, false]:
		var most := 0.0
		var what := ""
		var good := true
		for clip: String in AXED:
			var r := _through(fig, clip, full, _joints)
			good = good and _smooth(r, STEP)
			if not r.is_empty() and r["jump"] > most:
				most = r["jump"]
				what = "%s, %s" % [clip, JOINTS[r["at"]]]
		ok("%s: nor do hands on an axe, %s" % [body, "stepped in full" if full else "in the crowd's light step"], good, "at most %.0f mm more (%s)" % [most * 1000.0, what])
	fig.hold({})
	_falls(fig, body)
	fig.free()


## one who stays down where a fall ends (the fall is the clip to return to: krator/party/kparty_combat.gd)
func _falls(fig: KCharFigure, body: String) -> void:
	for clip: String in FALLS:
		if not fig.player.has_animation(clip):
			continue
		_stand(fig, true)
		fig.play(clip)
		fig.looping = clip
		_to_the_end(fig, clip, true)
		var was := _joints(fig)
		var most := 0.0
		for k in 30:
			var ran := fig.player.is_playing()
			fig._process(DT)
			var now := _joints(fig)
			most = maxf(most, _apart(was, now)[0])
			was = now
			if ran and not fig.player.is_playing():
				break
		var ended := not fig.player.is_playing()
		var lies := was
		for k in 60:
			fig._process(DT)
		var creep: float = _apart(lies, _joints(fig))[0]
		ok("%s: %s ends and the body stays as it lies" % [body, clip], ended and most <= STEP and creep <= CREEP,
			"at most %.0f mm in a step, %.1f mm in the second after" % [most * 1000.0, creep * 1000.0])
		if clip == "knock_down" and fig.has_method("stay_at_end"):
			_stand(fig, true)
			fig.play(clip)
			fig.call("stay_at_end")
			for k in 30:
				fig._process(DT)
			var same: float = _apart(lies, _joints(fig))[0]
			ok("%s: one laid down there at once lies the same" % body, same <= STEP, "%.0f mm" % (same * 1000.0))
		elif clip == "knock_down":
			ok("%s: one laid down there at once lies the same" % body, false, "no stay_at_end")
	# a player a host has stopped writes no pose: the posture may not be added to the one that stands, step after step
	_stand(fig, true)
	fig.player.stop()
	fig._process(DT)
	var stopped := _joints(fig)
	for k in 60:
		fig._process(DT)
	var moved: float = _apart(stopped.slice(0, 6), _joints(fig).slice(0, 6))[0]
	ok("%s: a stopped player's back and head are left as they stand" % body, moved <= CREEP, "%.1f mm in a second" % (moved * 1000.0))


func _dressed(row: Array) -> void:
	var who := "%s, %s, %s over %s" % [row[0], "grown" if row[1] == 0 else "%d years" % row[1], row[2], row[3]]
	var fig: KCharFigure = Lap.dressed(root, row)
	if fig == null:
		print("SKIP  ", who, ": a piece of it is not in this checkout")
		return
	fig.cloth = true
	for full: bool in [true, false]:
		var good := true
		var most := [0.0, 0.0]
		for clip: String in WORN:
			for e in 2:
				var r := _through(fig, clip, full, _joints if e == 0 else _hems)
				good = good and _smooth(r, STEP if e == 0 else HEM)
				most[e] = maxf(most[e], INF if r.is_empty() else float(r["jump"]))
		ok("%s: %s, no joint and no hem jumps" % [who, "in full" if full else "in the light step"], good,
			"at most %.0f mm more than before it, a hem %.0f mm" % [most[0] * 1000.0, most[1] * 1000.0])
	fig.free()


# ---- steps and measures

func _one_step(fig: KCharFigure, full: bool, dt: float) -> void:
	if full:
		fig._process(dt)
	else:
		fig.step_crowd_lod(dt, true)


func _stand(fig: KCharFigure, full: bool) -> void:
	fig.looping = "idle"
	fig.play("idle")
	for k in 8:
		_one_step(fig, full, 0.05)


## to a tenth of a second before the clip's end (the first step after play() only starts it)
func _to_the_end(fig: KCharFigure, clip: String, full: bool) -> void:
	var left := maxf(0.0, fig.player.get_animation(clip).length / fig.cadence - 0.1)
	_one_step(fig, full, DT)
	for k in 6:
		_one_step(fig, full, left / 6.0)


## the clip played through and back to the idle. Of the place that jumps the most as it ends: how far it goes in that step
## or in the next ("step"), at most in the three before ("before"), and the one over the other ("jump"); {} if it never ends
func _through(fig: KCharFigure, clip: String, full: bool, places: Callable) -> Dictionary:
	_stand(fig, full)
	fig.play(clip)
	_to_the_end(fig, clip, full)
	var at := []
	var end := -1
	for k in 40:
		_one_step(fig, full, DT)
		at.append(places.call(fig))
		if end < 0 and fig._clip != clip:
			end = k
		if end >= 0 and k > end:
			break
	if end < 4 or at.size() < end + 2:
		return {}
	var out := {"jump": -INF, "at": 0, "step": 0.0, "before": 0.0}
	for j in at[0].size():
		var go := func(k: int) -> float: return (at[k][j] as Vector3).distance_to(at[k - 1][j])
		var before: float = maxf(go.call(end - 3), maxf(go.call(end - 2), go.call(end - 1)))
		var step: float = maxf(go.call(end), go.call(end + 1))
		if step - before > out["jump"]:
			out = {"jump": step - before, "at": j, "step": step, "before": before}
	return out


func _smooth(r: Dictionary, step: float) -> bool:
	return not r.is_empty() and r["step"] <= maxf(step, MORE * r["before"])


func _joints(fig: KCharFigure) -> Array:
	var sk := fig.skeleton
	return JOINTS.map(func(n: String) -> Vector3: return sk.transform * sk.get_bone_global_pose(sk.find_bone(n)).origin)


## the last joint of every chain
func _hems(fig: KCharFigure) -> Array:
	var out := []
	for id: String in fig._cloth:
		for ch: Dictionary in fig._cloth[id]["chains"]:
			var bones: Array = ch["bones"]
			out.append(fig.skeleton.transform * fig.skeleton.get_bone_global_pose(bones[bones.size() - 1]).origin)
	return out


func _apart(a: Array, b: Array) -> Array:
	var most := [0.0, 0]
	for j in a.size():
		var d := (a[j] as Vector3).distance_to(b[j])
		if d > most[0]:
			most = [d, j]
	return most
