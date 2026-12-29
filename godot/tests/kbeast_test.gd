extends SceneTree
## KBeast (krator/kbeast.gd): a beast is a body with a front, not a bead on a line. Plain data, no scene.
##   & <godot> --headless --path godot --script res://tests/kbeast_test.gd
const KBeast := preload("res://krator/kbeast.gd")
var passed := 0
var failed := 0


func ok(what: String, on: bool, note: String = "") -> void:
	if on:
		passed += 1
	else:
		failed += 1
	print("%s  %s%s" % ["ok  " if on else "FAIL", what, ("  (" + note + ")") if note != "" else ""])


## a road: east 60 m, then a right angle south 60 m
func at(s: float) -> Dictionary:
	return {"pos": Vector2(s, 0.0), "dir": Vector2(1, 0)} if s < 60.0 else {"pos": Vector2(60.0, s - 60.0), "dir": Vector2(0, 1)}


func road(dt: float, seed: int) -> Dictionary:
	var b := {}
	var s := 0.0
	var out := {"v": 0.0, "turn": 0.0, "off": 0.0, "jump": 0.0, "line": 0.0, "last": Vector2.ZERO, "feet": 0.0}
	var prev := Vector2.INF
	var py := 0.0
	var n := 0
	while s < 110.0:
		s += 1.3 * dt
		var a := at(s)
		var r: Dictionary = KBeast.on_road(b, a["pos"], at(s + KBeast.AHEAD_M)["pos"], a["dir"], true, dt, 1.3, {"len": 4.8, "seed": seed})
		var p: Vector2 = r["pos"]
		if prev != Vector2.INF:
			out["jump"] = maxf(out["jump"], p.distance_to(prev) - 1.3 * KBeast.HURRY * dt)
			out["turn"] = maxf(out["turn"], absf(wrapf(float(r["yaw"]) - py, -PI, PI)) / dt)
			out["v"] = maxf(out["v"], p.distance_to(prev) / dt)
		out["off"] = maxf(out["off"], p.distance_to(a["pos"]))
		if s < 50.0:
			out["line"] = float(out["line"]) + p.y
			n += 1
		prev = p
		py = float(r["yaw"])
	out["line"] = float(out["line"]) / n
	out["last"] = prev
	return out


func _initialize() -> void:
	for dt: float in [1.0 / 60.0, 0.1, 0.5]:
		var o := road(dt, 3)
		ok("on a road at %.3f s a frame it goes no faster than its hurry, in no jump" % dt, o["jump"] < 0.01, "%.2f m/s" % o["v"])
		ok("... turns the corner as a long body does, not on the spot", o["turn"] < 1.2, "%.2f rad/s" % o["turn"])
		ok("... stays by its place", o["off"] < 4.0, "%.1f m at most" % o["off"])
		ok("... walks its own side of the road, off the line", o["line"] > 0.5 and o["line"] < 1.8, "%.2f m" % o["line"])
	ok("two beasts walk two lines", (road(0.1, 1)["last"] as Vector2).distance_to(road(0.1, 2)["last"]) > 0.05)
	ok("the same beast walks the same line again", (road(0.1, 1)["last"] as Vector2).is_equal_approx(road(0.1, 1)["last"]))
	# standing
	var b := {}
	KBeast.on_road(b, Vector2.ZERO, Vector2(3, 0), Vector2(1, 0), true, 0.1, 1.3)
	for _i: int in range(100):
		KBeast.on_road(b, Vector2.ZERO, Vector2(3, 0), Vector2(1, 0), false, 0.1, 1.3)
	var p0: Vector2 = b["bm_p"]
	var r1: Dictionary = KBeast.on_road(b, Vector2.ZERO, Vector2(3, 0), Vector2(1, 0), false, 0.1, 1.3)
	ok("at a stop it stands, its feet still", (r1["pos"] as Vector2).distance_to(p0) < 0.005 and not r1["moving"], "v %.3f" % r1["v"])
	var r2: Dictionary = KBeast.on_road(b, Vector2(5, 0), Vector2(8, 0), Vector2(1, 0), true, 0.0, 1.3)
	ok("with the clock held it does not stir", (r2["pos"] as Vector2).is_equal_approx(r1["pos"]) and not r2["moving"])
	var r3: Dictionary = KBeast.on_road(b, Vector2(400, 0), Vector2(403, 0), Vector2(1, 0), true, 60.0, 1.3)
	ok("with the clock run fast it is set by its place", (r3["pos"] as Vector2).distance_to(Vector2(400, 0)) < 2.0)
	# a herd in a pen
	var herd: Array = []
	for i: int in range(5):
		var h := {"id": "h%d" % i}
		KBeast.place(h, Vector2(-8.0 + 4.0 * i, 0.0), 1.0 * i)
		herd.append(h)
	var pen := {"c": Vector2.ZERO, "hx": 12.0, "hz": 6.0}
	var near := INF
	var out_m := 0.0
	var walked := 0
	var all := 0
	var vmax := 0.0
	var trod: Array = [0.0, 0.0, 0.0, 0.0, 0.0]
	for k: int in range(12000):
		for i2: int in range(5):
			var h2: Dictionary = herd[i2]
			var o2: Array = []
			for h3: Dictionary in herd:
				if h3["id"] != h2["id"]:
					o2.append(h3["bm_p"])
			var was: Vector2 = h2["bm_p"]
			var r4: Dictionary = KBeast.graze(h2, pen, o2, 0.1, 0.9, {"id": h2["id"], "len": 2.7})
			var p: Vector2 = r4["pos"]
			trod[i2] += p.distance_to(was)
			vmax = maxf(vmax, p.distance_to(was) / 0.1)
			for q: Vector2 in o2:
				near = minf(near, q.distance_to(p))
			out_m = maxf(out_m, maxf(absf(p.x) - 12.0, absf(p.y) - 6.0))
			walked += 1 if r4["moving"] else 0
			all += 1
	ok("a herd keeps to its pen", out_m < 1.0, "%.2f m over" % out_m)
	ok("... every one of it goes about", trod.min() > 10.0, "least %.0f m in 20 min" % trod.min())
	ok("... mostly feeding, not walking", float(walked) / all < 0.5 and walked > 0, "%.0f%% walking" % (100.0 * walked / all))
	ok("... at a walk", vmax < 0.95, "%.2f m/s" % vmax)
	ok("... not through one another", near > 1.35, "nearest %.2f m" % near)
	# two long ones set down across each other
	var two: Array = [{}, {}]
	KBeast.place(two[0], Vector2(0, 0), 0.0)
	KBeast.place(two[1], Vector2(1.2, 0.5), 1.4)
	for _m: int in range(900):
		for t: int in range(2):
			KBeast.graze(two[t], {"c": Vector2.ZERO, "hx": 12.0, "hz": 6.0}, [two[1 - t]["bm_p"]], 0.1, 0.5, {"id": "t%d" % t, "len": 4.8})
	var gap: float = (two[0]["bm_p"] as Vector2).distance_to(two[1]["bm_p"])
	ok("two lying across each other part", gap > 3.8, "%.1f m after 90 s" % gap)
	# legs: the clip runs at the rate of the ground covered, and stands when the beast does
	var ap := AnimationPlayer.new()
	var lib := AnimationLibrary.new()
	for nm: String in ["walk", "idle", "run"]:
		var an := Animation.new()
		an.length = 1000.0
		lib.add_animation(nm, an)
	ap.add_animation_library("", lib)
	root.add_child(ap)
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var rec := {"anim_player": ap, "species": "br_draught_millipede", "move_clip": "walk", "idle_clip": "idle", "stride_mps": 1.15}
	var clip: float = KBeast.walk_clip_ms("br_draught_millipede", 1.15)
	for v: float in [clip * 0.5, clip, clip * 1.6]:
		KBeast.legs(rec, v, 0.1)
		var t0 := ap.current_animation_position
		for _j: int in range(10):
			KBeast.legs(rec, v, 0.1)
		var covered: float = (ap.current_animation_position - t0) * clip
		ok("at %.2f m/s the legs cover the ground it does" % v, absf(covered - v) < 0.02 and ap.current_animation == "walk", "%.2f m of %.2f" % [covered, v])
	KBeast.legs(rec, 0.0, 0.1)
	ok("standing, it does not walk on the spot", ap.current_animation == "idle")
	var held := ap.current_animation_position
	KBeast.legs(rec, 1.3, 0.0)
	ok("with the clock held its legs are held", is_equal_approx(held, ap.current_animation_position))
	KBeast.legs(rec, 50.0, 0.1)
	var h0 := ap.current_animation_position
	KBeast.legs(rec, 50.0, 0.1)
	ok("a clock run fast never whirls its legs", ap.current_animation_position - h0 <= 0.201)
	ap.free()
	print("kbeast: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
