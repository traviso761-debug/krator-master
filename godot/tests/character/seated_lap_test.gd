extends SceneTree
## One who sits in a long coat over trousers, headless:
##   <godot> --headless --path godot --script res://tests/character/seated_lap_test.gd
## Skyroost's elders (2026-12-24): skin through the trousers at both knees, and the coat in ragged wings over the lap, its dark
## inside to the eye. The skin an outfit hides is the kit's to say (KCharFigure._hidden_by), whatever the base's own git-ignored
## table holds. Seated, on a stool or on the ground, the coat lies on the lap (_lay_lap) in all three steps, the full, the cheap
## and the far one: no strip of it folded back on itself or under the ground, each joint turned the way its strip runs. Whoever
## gets up, walks or crouches has it hanging again, and in the cheap and the far step as it was fitted, straight down from a
## waist that leans, not as the posture bends it. In a boat (seat_clearance) it keeps inside the hull. A sitter who leans and
## shifts in the far step has it laid again before a leg has gone LATE from under it: told as seldom as a hanging skirt, knees and
## trousers came through (2026-12-27).
const ELDERS := [["the man", "mpfb_male", 11498], ["the woman", "mpfb_female", 11356]]
const SEATS := {"ual_sit_talk": "on a stool", "monk_debate_listen_seated": "cross-legged"}
const HANGS := ["idle_4", "walk", "ual_crouch", "ual_crouch_walk"]
const DT := 1.0 / 60.0
const FOLD := 130.0                      # degrees between two segments: more is a strip folded back (its sharpest turn is where it
                                         # comes down on the ground beside the hips and runs out along it, 119)
const TURN := 45.0                       # degrees a joint may be off its strip (the full step's posture leans them 26)
const HULL := 0.22
const LATE := 0.022                      # metres
var f := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _step(fig: KCharFigure, how: String, secs: float) -> void:
	fig.cloth = how == "full"
	for i in roundi(secs / DT):
		if how == "full":
			fig._process(DT)
		else:
			fig.step_crowd_lod(DT, how == "cheap")


## the coat's strips as they are drawn (not a cape's): how many, how many lie on the lap; the sharpest turn from one segment to the
## next; the most a joint past the first two is turned off the way to the next one (the top ones turn with the body, by design);
## how far the hem is from where its strip ends; the lowest point over the ground; how far under the knees the back's hem hangs;
## the farthest out along `side` from the hips;
## the most a hem is off its place as fitted, hung from where the strip's top is, turned the way the garment faces but not leant
## with the joint it hangs from; and how far off that it would be, leant with it
func _look(fig: KCharFigure, side := Vector3.ZERO) -> Dictionary:
	var sk: Skeleton3D = fig.skeleton
	var hip := sk.get_bone_global_pose(int(fig.get("_hips"))).origin
	var knee := sk.get_bone_global_pose(sk.find_bone("LeftLeg")).origin.y
	var r := {"n": 0, "laid": 0, "fold": 0.0, "turn": 0.0, "hem": 0.0, "low": INF, "back": -INF, "out": 0.0, "fit": 0.0, "leant": 0.0}
	var cl: Dictionary = fig.get("_cloth")
	for key: String in cl:
		if not cl[key]["on"]:
			continue
		for ch: Dictionary in cl[key]["chains"]:
			var bones: Array = ch["bones"]
			var R: Array = ch["rest"]
			var n := bones.size()
			if ch["whole"] or n < 2 or R.size() != n + 1:
				continue
			var at := []
			var way := []
			for k in n:
				var g := sk.get_bone_global_pose(int(bones[k]))
				at.append(g.origin)
				way.append(g.basis.orthonormalized() * ((R[k + 1] as Vector3) - (R[k] as Vector3)))
			at.append((at[n - 1] as Vector3) + (way[n - 1] as Vector3))
			r["n"] += 1
			r["laid"] += int(bool(ch.get("laid", false)))
			for k in range(1, n):
				r["fold"] = maxf(r["fold"], rad_to_deg(((at[k] as Vector3) - at[k - 1]).angle_to((at[k + 1] as Vector3) - at[k])))
				if k > 1 and k < n - 1:
					r["turn"] = maxf(r["turn"], rad_to_deg((way[k] as Vector3).angle_to((at[k + 1] as Vector3) - at[k])))
			if ch.has("x") and (ch["x"] as Array).size() == n + 1 and ch.get("laid", false):
				r["hem"] = maxf(r["hem"], (at[n] as Vector3).distance_to(ch["x"][n]))
			var last: Vector3 = ch["p"][n]
			if absf(atan2(last.x, last.z)) > deg_to_rad(140.0):
				r["back"] = maxf(r["back"], knee - (at[n] as Vector3).y)
			for k in range(1, n + 1):
				r["low"] = minf(r["low"], (at[k] as Vector3).y + sk.position.y)
				r["out"] = maxf(r["out"], ((at[k] as Vector3) - hip).dot(side))
			var M: Transform3D = sk.get_bone_global_pose(int(ch["parent"])) * (ch["pbind"] as Transform3D)
			var faces := Basis(Vector3.UP, atan2(M.basis.z.x, M.basis.z.z)).scaled(Vector3.ONE * M.basis.z.length())
			var fitted: Vector3 = M * (ch["p"][0] as Vector3) + faces * ((ch["p"][n] as Vector3) - (ch["p"][0] as Vector3))
			r["fit"] = maxf(r["fit"], (at[n] as Vector3).distance_to(fitted))
			r["leant"] = maxf(r["leant"], (M * (ch["p"][n] as Vector3)).distance_to(fitted))
	return r


## how much of a lap the shader is told of, on the coat and on the trousers (kcLp): the least and the most of each
func _told(fig: KCharFigure) -> Array:
	var out := [[INF, -INF], [INF, -INF]]
	for m: ShaderMaterial in fig.get("_push_mats"):
		var on := String(m.get_meta("cloth", ""))
		var i := 0 if on.contains("deel") else (1 if on.contains("trousers") else -1)
		if i >= 0:
			var v: Variant = m.get_shader_parameter("kcLp")
			out[i] = [minf(out[i][0], float(v if v != null else 0.0)), maxf(out[i][1], float(v if v != null else 0.0))]
	return out


## the regions of the skin the worn outfit hides (the hide texture's marks)
func _hidden(fig: KCharFigure) -> int:
	var n := 0
	var live: Dictionary = fig.get("_live")
	for id: String in live:
		var mi := live[id] as MeshInstance3D
		if mi == null or not mi.visible:
			continue
		for s in mi.get_surface_override_material_count():
			var m := mi.get_active_material(s) as ShaderMaterial
			var t: Texture2D = m.get_shader_parameter("hide_tex") if m != null else null
			var im := t.get_image() if t != null else null
			for x in (im.get_width() if im != null else 0):
				n += int(im.get_pixel(x, 0).r > 0.5)
	return n


func _skin(who: String, fig: KCharFigure, rec: Dictionary) -> void:
	# what a checkout has whose base was built before the outfit: a table that knows nothing of it (the base is loaded first)
	fig.apply(rec)
	for cache: Dictionary in [KCharFigure._cache, KCharFigure._lite_cache]:
		for glb: String in cache:
			for b: Dictionary in cache[glb]:
				b["cover"] = []
				b.erase("cover_by_item")
	var bare: Dictionary = rec.duplicate(true)
	(bare["armour"] as Dictionary)["legs"] = null
	fig.apply(bare)
	var without := _hidden(fig)
	fig.apply(rec)
	var all := _hidden(fig)
	ok("%s: the trousers hide the skin under them, with the base's own table empty" % who, all > without, "%d regions hidden, %d without them" % [all, without])


func _seats(who: String, fig: KCharFigure, how: String) -> void:
	for clip: String in SEATS:
		fig.play(clip)
		_step(fig, how, 2.5)
		var r := _look(fig)
		ok("%s %s, the %s step: the coat lies on the lap, no strip folded or under the ground" % [who, SEATS[clip], how],
			r["n"] >= 10 and r["laid"] == r["n"] and r["fold"] < FOLD and r["low"] > -0.06,
			"%d of %d strips laid, the sharpest turn %.0f degrees, the lowest point %.3f m" % [r["laid"], r["n"], r["fold"], r["low"]])
		ok("  and each joint is turned the way its strip runs", r["turn"] < TURN and r["hem"] < 0.12,
			"%.0f degrees off at most, a hem %.3f m from its strip's end" % [r["turn"], r["hem"]])
		if SEATS[clip] == "on a stool":
			ok("  and its back is sat on, not hung down behind the calves", r["back"] < 0.17, "%.3f m under the knees" % r["back"])
		var t := _told(fig)
		ok("  and the shader is told so of the coat, not of the trousers", t[0][0] > 0.99 and t[0][1] < 1.01 and t[1][0] > -0.01 and t[1][1] < 0.01, str(t))
		fig.play("idle_4")
		_step(fig, how, 0.6 if how == "full" else 1.0)      # (a crowd's strip falls to its place: CHAIN_FALL)
		r = _look(fig)
		t = _told(fig)
		ok("  and up again, it hangs%s" % ("" if how == "full" else " as it was fitted"),
			r["laid"] == 0 and absf(t[0][1]) < 0.01 and (how == "full" or r["fit"] < 0.03), "%d laid, a hem %.3f m off its fitted place; leant with the waist %.3f" % [r["laid"], r["fit"], r["leant"]])


## the hip joints, knees and ankles from the hips, as the figure measures them when it lays the lap (KCharFigure._lap_was)
func _legs(fig: KCharFigure) -> PackedVector3Array:
	var sk: Skeleton3D = fig.skeleton
	var hip := sk.get_bone_global_pose(int(fig.get("_hips"))).origin
	var out := PackedVector3Array()
	for i: int in [0, 1, 2, 4, 5, 6]:
		out.append(sk.get_bone_global_pose(int(fig.get("_cq_j")[i])).origin - hip)
	return out


## the most a hip joint, a knee or an ankle is from where the coat was last laid on it, and from where it was at the start, in
## `secs` of the clip in the far step (metres)
func _late(fig: KCharFigure, secs: float) -> Array:
	var start := _legs(fig)
	var late := 0.0
	var went := 0.0
	for i in roundi(secs / DT):
		_step(fig, "far", DT)
		var laid: PackedVector3Array = fig.get("_lap_was")
		var at := _legs(fig)
		for k in at.size():
			late = maxf(late, at[k].distance_to(laid[k]) * fig.size)
			went = maxf(went, at[k].distance_to(start[k]) * fig.size)
	return [late, went]


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	if not KratorSimCrowd.has_character_pieces():
		print("SKIP  no character pieces")
		return true
	for e: Array in ELDERS:
		var who: String = e[0]
		var fig: KCharFigure = KratorSimCrowd.create_cached_figure(e[1])
		root.add_child(fig)
		fig.set_process(false)
		var rec: Dictionary = KratorSimCrowd.build_cultural_record(int(e[2]), fig.kit, "beast_riders", "noble")
		var lacks := ""
		for slot: String in ["torso", "legs", "feet"]:
			var id := str((rec["armour"] as Dictionary).get(slot, ""))
			if not FileAccess.file_exists("res://data/characters/pieces/%s/%s.glb" % [e[1], id]):
				lacks = id
		if lacks != "":
			print("SKIP  %s: %s is not built here" % [who, lacks])
			fig.queue_free()
			continue
		_skin(who, fig, rec)
		for how: String in ["full", "cheap", "far"]:
			_seats(who, fig, how)
		fig.play("sit")
		_late(fig, 1.0)                                   # (it sits down)
		var w := _late(fig, 5.0)
		ok("%s leans and shifts on a seat, the far step: the coat is laid again before a leg is out from under it" % who, w[0] < LATE and w[1] > 2.0 * LATE,
			"a joint %.1f cm at most from where it was laid, %.1f from where it began" % [100.0 * w[0], 100.0 * w[1]])
		# what is no seat, and what is one from end to end, looked at eight times a second
		for clip: String in HANGS + ["sit_f"]:
			fig.play(clip)
			_step(fig, "cheap", 0.25)
			var laid := 0
			var n := 0
			for i in 20:
				_step(fig, "cheap", 0.125)
				var r := _look(fig)
				laid += int(r["laid"] > 0)
				n += 1
			ok("%s: %s" % [who, "sit_f is a seat all through" if clip == "sit_f" else clip + " is no seat"], laid == (n if clip == "sit_f" else 0), "laid at %d of %d looks" % [laid, n])
		# on a boat's bench, its side a hand from the hips
		for how: String in ["full", "cheap"]:
			fig.seat_clearance = {"outboard_dir": Vector3.RIGHT, "outboard_max": HULL}
			fig.play("idle_4")
			_step(fig, how, 0.6)
			fig.play("ual_sit_talk")
			_step(fig, how, 2.0)
			var r := _look(fig, Vector3.RIGHT)
			ok("%s on a boat's bench, the %s step: the coat keeps inside its side" % [who, how], r["laid"] == r["n"] and r["out"] < HULL + 0.03, "%.3f m out, the side at %.2f" % [r["out"], HULL])
			fig.seat_clearance = {}
		fig.queue_free()
	print("seated_lap_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
