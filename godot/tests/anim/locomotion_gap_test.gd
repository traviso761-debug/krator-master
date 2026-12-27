# Locomotion quality (docs/FEATURE-GAP-2026-12-21.md: blend spaces, root motion, foot IK): the maths alone, so it runs
# headless without the character piece files (git-ignored).
#   godot --headless --path godot -s res://tests/anim/locomotion_gap_test.gd     exits 0 when every check passes
# 1. Speed matching (krator/character/kchar_locomotion.gd): walk at 1.43 m/s at rate 1, every rate inside the clamp,
#    a clip with no root speed never a divisor; the natural speed a mover asks for.
# 2. Gait choice has hysteresis: a body on a boundary speed does not flicker (one clip, and the blend's pair).
# 3. The blend: weights in 0..1 summing to 1, the mix continuous across the pairs, the feet's speed equal to the
#    ground's, and both clips on one gait phase across a blend whatever their lengths and starting feet.
# 4. Foot placement (kchar_foot_ik.gd) on a synthetic stair: the pelvis comes down by the lower foot within limits,
#    nothing on flat ground, nothing in the excluded states.
# 5. Negatives: the naive rate divides by zero, a memoryless pick flickers, a second clip on its own clock drifts.
# 6. kchar_figure.gd and player_avatar.gd still compile with the new passes.
# Nothing here is seen on a body: the look is for a GPU run.
extends SceneTree

const L := preload("res://krator/character/kchar_locomotion.gd")
const F := preload("res://krator/character/kchar_foot_ik.gd")

var passes := 0
var fails := 0
var _done := false


func ok(c: bool, m: String) -> void:
	print(("ok   " if c else "FAIL ") + m)
	if c:
		passes += 1
	else:
		fails += 1


static func clips() -> Array:
	return [
		{"name": "idle", "group": "idle", "seconds": 4.0, "loop": true},
		{"name": "walk", "group": "move", "seconds": 1.0, "loop": true, "root_speed": [0.0, 0.0, 1.43]},
		{"name": "ual_jog", "group": "move", "seconds": 0.8, "loop": true, "root_speed": [0.0, 0.0, 3.4]},
		{"name": "run", "group": "move", "seconds": 0.66, "loop": true, "root_speed": [0.0, 0.0, 5.65]},
		{"name": "jog", "group": "move", "seconds": 0.8, "loop": true, "root_speed": [0.0, 0.0, 0.0]},
		{"name": "roll", "group": "move", "seconds": 1.0, "loop": false, "root_speed": [0.0, 0.0, 4.0]},
	]


static func mix(r: Dictionary) -> Dictionary:
	var m := {}
	if String(r["a"]) != "":
		m[String(r["a"])] = 1.0 - float(r["w"])
		if String(r["b"]) != "":
			m[String(r["b"])] = float(m.get(String(r["b"]), 0.0)) + float(r["w"])
	else:
		m["idle"] = 1.0
	return m


static func mix_delta(a: Dictionary, b: Dictionary) -> float:
	var d := 0.0
	for k in a:
		d = maxf(d, absf(float(a[k]) - float(b.get(k, 0.0))))
	for k in b:
		d = maxf(d, absf(float(b[k]) - float(a.get(k, 0.0))))
	return d


static func circ(a: float, b: float) -> float:
	var d := absf(fposmod(a - b, 1.0))
	return minf(d, 1.0 - d)


func _process(_dt: float) -> bool:
	if _done:
		return true
	_done = true
	_run()
	print("RESULT pass=%d fail=%d" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _run() -> void:
	var tab: Array = L.gaits(clips())
	ok(tab.size() == 3 and String(tab[0]["clip"]) == "walk" and String(tab[1]["clip"]) == "ual_jog" and String(tab[2]["clip"]) == "run",
		"gait table: walk, ual_jog (the zero-speed 'jog' passed over), run; the one-shot left out (%d gaits)" % tab.size())

	# ---- 1. speed matching
	ok(is_equal_approx(L.natural_speed(tab, "walk"), 1.43), "natural speed of walk = %.3f m/s" % L.natural_speed(tab, "walk"))
	ok(L.natural_speed(tab, "crawl") == 0.0 and L.speed_range(tab, "crawl").is_empty(), "a gait the body lacks wants 0 m/s")
	var child: Array = L.gaits(clips(), 0.7, 1.0 / sqrt(0.7))
	ok(absf(L.natural_speed(child, "walk") - 1.43 * sqrt(0.7)) < 1e-4, "a child's walk is slower by sqrt(stride): %.3f m/s" % L.natural_speed(child, "walk"))
	var p: Dictionary = L.pick(tab, 1.43)
	ok(String(p["clip"]) == "walk" and absf(float(p["rate"]) - 1.0) < 1e-4 and float(p["slip"]) < 1e-4,
		"1.43 m/s picks walk at rate %.3f, slip %.4f" % [float(p["rate"]), float(p["slip"])])
	var bw: Dictionary = L.blend(tab, 1.43)
	ok(String(bw["a"]) == "walk" and float(bw["w"]) < 1e-4 and absf(float(bw["rate"]) - 1.0) < 1e-4, "1.43 m/s blends to walk alone at rate %.3f" % float(bw["rate"]))
	ok(String(L.pick(tab, 0.1)["clip"]) == "" and int(L.blend(tab, 0.1)["index"]) == -1, "0.1 m/s stands")
	var bad := 0
	var prev_p := -1
	var prev_b := -1
	for k in 1300:
		var s := float(k) * 0.01
		var rp: Dictionary = L.pick(tab, s, prev_p)
		var rb: Dictionary = L.blend(tab, s, prev_b)
		prev_p = int(rp["index"])
		prev_b = int(rb["index"])
		for r in [float(rp["rate"]), float(rb["rate"])]:
			if is_nan(r) or is_inf(r) or ((r < L.RATE_LO - 1e-6 or r > L.RATE_HI + 1e-6) and r != 1.0):
				bad += 1
	ok(bad == 0, "0..13 m/s: every rate inside %.2f..%.2f (%d outside)" % [L.RATE_LO, L.RATE_HI, bad])
	var zero := 0.0
	var naive := 1.43 / zero
	var safe: float = L.match_rate(1.43, 0.0)
	ok(is_inf(naive) or is_nan(naive), "negative: the naive rate on root_speed 0 is not finite (%s)" % str(naive))
	ok(safe == 1.0 and L.match_rate(1.43, -2.0) == 1.0 and L.match_rate(NAN, 1.43) == 1.0 and L.match_rate(1.43, NAN) == 1.0,
		"match_rate on root_speed 0, negative, NaN = 1 (no division by zero)")
	ok(L.gaits([{"name": "walk", "loop": true, "seconds": 1.0, "root_speed": [0.0, 0.0, 0.0]}]).is_empty() and String(L.pick([], 2.0)["clip"]) == "",
		"a body whose walk has no root speed has no gait table, and pick falls back to the caller")
	ok(L.match_rate(9.0, 1.43) == L.RATE_HI and L.match_rate(0.3, 1.43) == L.RATE_LO, "the rate stops at the clamp's ends")

	# the real body's numbers, when the checkout has them (core/ is outside the Godot project)
	var real := ProjectSettings.globalize_path("res://").path_join("../core/charactermodels/data/mpfb_male/skeleton.json")
	var txt := FileAccess.get_file_as_string(real) if FileAccess.file_exists(real) else ""
	var js = JSON.parse_string(txt) if txt.length() > 256 else null
	if js is Dictionary and (js as Dictionary).has("clips"):
		var rt: Array = L.gaits(js["clips"])
		var rw: Dictionary = L.pick(rt, 1.43)
		var names := []
		for g in rt:
			names.append("%s %.2f" % [String(g["clip"]), float(g["speed"])])
		ok(String(rw["clip"]) == "walk" and float(rw["rate"]) >= L.RATE_LO and float(rw["rate"]) <= L.RATE_HI and float(rw["slip"]) < 1e-3,
			"mpfb_male (%s): town walk 1.43 m/s plays walk at rate %.3f, slip %.4f" % [", ".join(names), float(rw["rate"]), float(rw["slip"])])
	else:
		print("skip mpfb_male/skeleton.json not readable here")

	# ---- 2. hysteresis
	var up := -1.0
	for k in 400:
		var s2 := 1.43 + float(k) * 0.005
		var r2: Dictionary = L.pick(tab, s2, 0)
		if int(r2["index"]) != 0:
			up = s2
			break
	ok(up > 1.43 * L.RATE_HI, "walk gives way to the jog at %.3f m/s, past its range's end %.3f" % [up, 1.43 * L.RATE_HI])
	var flips := 0
	var naive_flips := 0
	var mem := 0
	var last_naive := -1
	var gm := sqrt(1.43 * 3.4)               # where a memoryless nearest-gait pick changes its mind
	for k in 200:
		var jit := 0.02 if k % 2 == 0 else -0.02
		var r3: Dictionary = L.pick(tab, up + jit, mem)
		if int(r3["index"]) != mem:
			flips += 1
			mem = int(r3["index"])
		var r4: Dictionary = L.pick(tab, gm + jit, -1)
		if last_naive >= 0 and int(r4["index"]) != last_naive:
			naive_flips += 1
		last_naive = int(r4["index"])
	ok(flips <= 1, "a body jittering +-0.02 m/s on the boundary changes clip %d time(s)" % flips)
	ok(naive_flips > 50, "negative: a pick with no memory flickers there (%d changes in 200 frames)" % naive_flips)
	var pair := 0
	var pair_flips := 0
	for k in 200:
		var r5: Dictionary = L.blend(tab, 3.4 + (0.03 if k % 2 == 0 else -0.03), pair)
		if int(r5["index"]) != pair:
			pair_flips += 1
			pair = int(r5["index"])
	ok(pair_flips <= 1, "the blend's pair on the jog's own speed +-0.03 m/s changes %d time(s)" % pair_flips)

	# ---- 3. the blend
	var w_bad := 0
	var jump := 0.0
	var slip := 0.0
	var foot_err := 0.0
	for dir in [1, -1]:
		var pm := {}
		var pv := -1
		for k in 1400:
			var s3 := 0.3 + float(k if dir > 0 else 1399 - k) * 0.005
			var r6: Dictionary = L.blend(tab, s3, pv)
			pv = int(r6["index"])
			var w := float(r6["w"])
			if w < 0.0 or w > 1.0 or absf((1.0 - w) + w - 1.0) > 1e-6:
				w_bad += 1
			var m := mix(r6)
			var tot := 0.0
			for c in m:
				tot += float(m[c])
			if absf(tot - 1.0) > 1e-6:
				w_bad += 1
			if not pm.is_empty():
				jump = maxf(jump, mix_delta(pm, m))
			pm = m
			if s3 <= 5.65 * L.RATE_HI:
				slip = maxf(slip, float(r6["slip"]))
				if String(r6["b"]) != "" and not bool(r6["b_idle"]):
					# the feet's speed: the blended stride length times the cycles per second
					var ga: Dictionary = tab[int(r6["index"])]
					var gb: Dictionary = tab[int(r6["index"]) + 1]
					var stride := lerpf(float(ga["speed"]) * float(ga["period"]), float(gb["speed"]) * float(gb["period"]), w)
					foot_err = maxf(foot_err, absf(stride * float(r6["dphase"]) - s3))
	ok(w_bad == 0, "blend weights lie in 0..1 and sum to 1 (%d bad)" % w_bad)
	# a pair's change steps the mix by the hysteresis band over the pair's width (0.10 at the narrowest pair)
	ok(jump < 3.0 * L.PAIR_HYST,"the mix is continuous up and down the speeds: the largest step %.3f (a pair's change, which the figure eases)" % jump)
	ok(slip < 1e-3 and foot_err < 1e-3, "inside the gaits' span the feet match the ground: slip %.5f, stride x cadence error %.5f m/s" % [slip, foot_err])
	var st: Dictionary = L.blend(tab, 0.6)
	ok(String(st["a"]) == "walk" and bool(st["b_idle"]) and float(st["w"]) > 0.3 and float(st["w"]) < 0.6 and float(st["rate"]) == L.RATE_LO,
		"0.6 m/s is the idle over a slow walk (idle weight %.2f)" % float(st["w"]))

	# phases across a blend: clips of different lengths that start on different feet
	var len_a := 1.03
	var len_b := 0.93
	var org_a := 0.12
	var org_b := 0.61
	var ta := 0.0
	var tb_naive := 0.0
	var worst := 0.0
	var worst_naive := 0.0
	var pv2 := -1
	var cycles := 0.0
	for k in 1200:
		var s4 := 1.5 + 1.8 * (0.5 - 0.5 * cos(float(k) * 0.01))     # walk to jog and back
		var r7: Dictionary = L.blend(tab, s4, pv2)
		pv2 = int(r7["index"])
		var dt := 1.0 / 60.0
		ta = fposmod(ta + float(r7["dphase"]) * dt * len_a, len_a)      # the player's clip
		cycles += float(r7["dphase"]) * dt
		var ph: float = L.phase_of(ta, len_a, org_a)
		var tb: float = L.clip_time(ph, len_b, org_b)                    # the second clip, read at the same phase
		worst = maxf(worst, circ(L.phase_of(tb, len_b, org_b), ph))
		tb_naive = fposmod(tb_naive + dt, len_b)                        # (a second clip left on its own clock)
		worst_naive = maxf(worst_naive, circ(L.phase_of(tb_naive, len_b, org_b), ph))
	ok(worst < 1e-4 and cycles > 10.0, "both clips share one gait phase over %.0f cycles of a blend: worst gap %.6f of a cycle" % [cycles, worst])
	ok(worst_naive > 0.25, "negative: a second clip on its own clock drifts %.2f of a cycle (the feet cross)" % worst_naive)
	ok(absf(L.phase_of(L.clip_time(0.37, 1.03, 0.9), 1.03, 0.9) - 0.37) < 1e-5, "clip_time and phase_of are inverses")
	var sig := PackedFloat32Array()
	var flat := PackedFloat32Array()
	for k in 16:
		sig.append(0.2 + 0.31 * cos(TAU * (float(k) / 16.0 - 0.3)) + 0.05 * cos(2.0 * TAU * float(k) / 16.0))
		flat.append(0.4)
	ok(absf(L.phase_origin(sig) - 0.3) < 1e-3 and L.phase_origin(flat) == 0.0,
		"a clip's phase origin is where its left foot is furthest ahead (%.3f for 0.3), 0 for a still clip" % L.phase_origin(sig))
	ok(L.lean_angle(3.0, 1.0) > 0.0 and L.lean_angle(3.0, -1.0) < 0.0 and L.lean_angle(0.0, 3.0) == 0.0
		and L.lean_angle(8.0, 9.0) == L.LEAN_MAX and absf(L.lean_angle(1.0, 0.5) - atan(0.5 / 9.81)) < 1e-5,
		"the lean follows the turn, none at a stand, at most %.2f rad" % L.LEAN_MAX)

	# ---- 4. foot placement on a synthetic stair (tread rise 0.17 m)
	var flat0: Dictionary = F.solve(0.0, 0.01)
	ok(not bool(flat0["engaged"]) and float(flat0["pelvis"]) == 0.0 and float(flat0["lift_l"]) == 0.0 and float(flat0["lift_r"]) == 0.0,
		"flat ground (1 cm of noise): disengaged, nothing moved")
	var down: Dictionary = F.solve(-0.17, 0.0)
	ok(bool(down["engaged"]) and absf(float(down["pelvis"]) + 0.17) < 1e-6 and float(down["lift_l"]) == 0.0 and absf(float(down["lift_r"]) - 0.17) < 1e-6,
		"down a step: the pelvis drops by the lower foot's offset (%.3f), the upper ankle lifts %.3f" % [float(down["pelvis"]), float(down["lift_r"])])
	var upst: Dictionary = F.solve(0.0, 0.17)
	ok(bool(upst["engaged"]) and float(upst["pelvis"]) == 0.0 and float(upst["lift_l"]) == 0.0 and absf(float(upst["lift_r"]) - 0.17) < 1e-6,
		"up a step: the pelvis stays on the root's foot, the leading ankle lifts 0.17")
	var both: Dictionary = F.solve(-0.34, -0.17)
	ok(float(both["pelvis"]) == -F.MAX_DROP and absf(float(both["lift_r"]) - (-0.17 + F.MAX_DROP)) < 1e-6 and float(both["lift_l"]) == 0.0,
		"two steps down: the drop stops at its limit %.2f" % F.MAX_DROP)
	var pit: Dictionary = F.solve(-2.0, NAN)
	ok(not bool(pit["engaged"]) and float(pit["pelvis"]) == 0.0, "a ledge (2 m down) and no ground are no footing: disengaged")
	ok(not bool(F.solve(0.02, 0.0)["engaged"]) and bool(F.solve(0.02, 0.0, true)["engaged"]) and not bool(F.solve(0.01, 0.0, true)["engaged"]),
		"the threshold has hysteresis: 2 cm keeps a hold it would not start")
	var base := {"on": true, "group": "move", "dist": 3.0}
	var excl := 0
	for k in ["seated", "riding", "swimming", "ragdoll", "digitigrade"]:
		var e := base.duplicate()
		e[k] = true
		if not F.allowed(e):
			excl += 1
	var work := base.duplicate()
	work["group"] = "work"
	var far := base.duplicate()
	far["dist"] = 20.0
	ok(F.allowed(base) and excl == 5 and not F.allowed(work) and not F.allowed(far) and not F.allowed({"group": "move"}),
		"allowed for a near walker; not seated, riding, swimming, ragdolled, digitigrade, in an activity's clip, past %.0f m, or off" % F.NEAR)
	ok(absf(F.slope_pitch(0.0, 0.12 * tan(deg_to_rad(10.0)), 0.12) - deg_to_rad(10.0)) < 1e-4 and F.slope_pitch(0.0, 0.17, 0.12) == 0.0
		and F.slope_pitch(0.0, 0.09, 0.12) == F.PITCH_MAX and F.slope_pitch(NAN, 0.0, 0.12) == 0.0,
		"a foot pitches to a 10 degree slope, not to a riser, and no further than %.2f rad" % F.PITCH_MAX)
	ok(absf(F.knee_angle(0.45, 0.42, 0.87) - PI) < 1e-3 and F.knee_angle(0.45, 0.42, 2.0) == PI and F.knee_angle(0.45, 0.42, 0.70) < 2.0,
		"the knee: straight at full reach and beyond it, bent for a lifted ankle (%.2f rad)" % F.knee_angle(0.45, 0.42, 0.70))

	# ---- 6. the figure and the avatar compile with the new passes
	for path in ["res://krator/character/kchar_figure.gd", "res://krator/player_avatar.gd"]:
		var sc = load(path)
		ok(sc is GDScript and (sc as GDScript).can_instantiate(), "%s compiles" % path)
	var fig_sc = load("res://krator/character/kchar_figure.gd")
	if fig_sc is GDScript:
		var has := {}
		for mth in (fig_sc as GDScript).get_script_method_list():
			has[String(mth["name"])] = true
		ok(has.has("loco_set") and has.has("loco_match") and has.has("loco_natural_speed") and has.has("_foot_ik") and has.has("_loco_blend"),
			"KCharFigure has loco_set, loco_match, loco_natural_speed, _loco_blend, _foot_ik")
