extends SceneTree
## Longsong monastery navmesh reachability test (HANDOFF-MONASTERY.md §1, PLAN-MONASTERY.md M1/M3):
## Loads the baked navmesh tiles (godot/data/oidong-valley/longsong/monastery-nav/), waits for NavigationServer3D
## map sync by the clock, and checks reachability from the Great Gate to:
##   - the Great Stair / Hall of Pillars / Debate Court
##   - the Vault chambers (Deep Stair, Warden's Gate, Open Vault, Closed Vault, Procrastinator Hall)
##   - every room in interiors.json
## Run:
##   & <godot> --headless --path godot --script res://tests/oidong_monastery_nav_test.gd '--' '--no-flora' '--no-villages' '--no-shrines'

const ValleyMonastery := preload("res://oidong/ov_monastery.gd")

var scene: Node3D = null
var phase := 0
var wait_t0 := 0
var last_poll := 0
var passes := 0
var fails := 0


func ok(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		print("  PASS  %s" % label)
	else:
		fails += 1
		print("  FAIL  %s%s" % [label, (" — " + detail) if detail != "" else ""])


func _initialize() -> void:
	print("=== oidong_monastery_nav_test ===")
	scene = (load("res://oidong.tscn") as PackedScene).instantiate()
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	if phase < 6:
		phase += 1
		return false
	var m: RefCounted = scene.get("monastery")
	if m == null:
		ok("monastery loaded", false, "monastery is null")
		quit(1)
		return true
	var nav_polys: int = int((scene.get("metrics") as Dictionary).get("monastery_nav_polygons", 0))
	if nav_polys <= 0:
		ok("navmesh tiles loaded", false, "0 polygons — run bake_monastery_nav.gd first")
		quit(1)
		return true
	var map: RID = (m.get("node") as Node3D).get_world_3d().navigation_map
	if phase == 6:
		wait_t0 = Time.get_ticks_msec()
		last_poll = wait_t0
		phase = 7
		print("  waiting for NavigationServer3D map sync (%d polygons)..." % nav_polys)
		return false
	if phase == 7:
		var now := Time.get_ticks_msec()
		if now - last_poll < 1000:
			return false
		last_poll = now
		var elapsed_s := float(now - wait_t0) * 0.001
		var iter_id := NavigationServer3D.map_get_iteration_id(map)
		var gate_w: Vector3 = m.call("to_world", Vector3(0.0, -7.5, -196.0))
		var debate_w: Vector3 = m.call("to_world", Vector3(0.0, 40.0, 51.0))
		var proc_w: Vector3 = m.call("to_world", Vector3(0.0, -62.0, 145.0))
		var d_gate := NavigationServer3D.map_get_closest_point(map, gate_w).distance_to(gate_w)
		var d_debate := NavigationServer3D.map_get_closest_point(map, debate_w).distance_to(debate_w)
		var d_proc := NavigationServer3D.map_get_closest_point(map, proc_w).distance_to(proc_w)
		# the Deep Stair's head too: the map syncs in steps, and a step that has the three points above can still lack the Red
		# Palace (2026-12-07: "synced" at iteration 2 with the head 30 m from any polygon, 494 rooms reached; 665 at iteration 3)
		var deep_w: Vector3 = m.call("to_world", Vector3(44.0, 40.0, 98.2))
		var d_deep := NavigationServer3D.map_get_closest_point(map, deep_w).distance_to(deep_w)
		if iter_id > 0 and d_gate < 3.0 and d_debate < 3.0 and d_proc < 3.0 and d_deep < 3.0 and elapsed_s >= 5.0:
			print("  map synced in %.1f s (iteration %d, gate=%.2fm, debate=%.2fm, proc=%.2fm)" % [elapsed_s, iter_id, d_gate, d_debate, d_proc])
			phase = 8
		elif elapsed_s > 900.0:
			print("  map sync timeout at %.1f s (iter=%d, gate=%.2fm, debate=%.2fm, proc=%.2fm)" % [elapsed_s, iter_id, d_gate, d_debate, d_proc])
			phase = 8
		else:
			if int(elapsed_s) % 10 == 0:
				print("  ... %.0f s (iter=%d, gate=%.1fm, debate=%.1fm, proc=%.1fm)" % [elapsed_s, iter_id, d_gate, d_debate, d_proc])
			return false
	_run_checks(m, map, nav_polys)
	print("=== oidong_monastery_nav_test: %d pass, %d fail ===" % [passes, fails])
	quit(0 if fails == 0 else 1)
	return true


func _run_checks(m: RefCounted, map: RID, nav_polys: int) -> void:
	ok("navmesh loaded (%d polygons)" % nav_polys, nav_polys > 10000)
	var gate_p := Vector3(0.0, -7.5, -196.0)
	var gate_w: Vector3 = m.call("to_world", gate_p)
	var gate_snap := NavigationServer3D.map_get_closest_point(map, gate_w)
	ok("Great Gate snaps onto navmesh (err %.2f m)" % gate_snap.distance_to(gate_w), gate_snap.distance_to(gate_w) < 2.5)

	# Key landmarks: Great Stair, Debate Court, Hall of Pillars, Vault chambers
	var landmarks := [
		["Hall of Pillars (base.k-1.pillars)", Vector3(0.0, 35.5, 15.0), true],
		["Debate Court (top of Great Stair)", Vector3(0.0, 40.0, 51.0), true],
		["Deep Stair top entry", Vector3(44.0, 40.0, 98.2), true],
		["Deep Stair bottom (y=-14)", Vector3(44.0, -14.0, 98.2), true],
		["Warden's Gate (y=-14)", Vector3(40.0, -14.0, 88.0), true],
		["Open Vault (y=-14)", Vector3(-16.0, -14.0, 88.0), true],
		["Closed Vault (y=-14)", Vector3(-32.0, -14.0, 114.0), true],
		["Procrastinator Hall (y=-62)", Vector3(0.0, -62.0, 145.0), true],
	]
	for lm_v: Variant in landmarks:
		var lm: Array = lm_v
		var pw: Vector3 = m.call("to_world", lm[1] as Vector3)
		var snap := NavigationServer3D.map_get_closest_point(map, pw)
		var pth: PackedVector3Array = ValleyMonastery.path(map, gate_snap, snap)
		var end_err := pth[pth.size() - 1].distance_to(snap) if pth.size() > 0 else INF
		var snap_err := snap.distance_to(pw)
		var reached := pth.size() >= 2 and end_err <= 0.6 and snap_err <= 2.5
		ok("Gate -> %s (pts=%d, snap=%.2fm, end=%.2fm)" % [str(lm[0]), pth.size(), snap_err, end_err], reached)

	# All interiors.json rooms
	var rooms: Array = (m.get("imeta") as Dictionary).get("rooms", [])
	var reached_n := 0
	var missed: Array = []
	var by_prefix := {}
	for r_v: Variant in rooms:
		var r: Dictionary = r_v
		var b: Array = r.get("box", [])
		if b.size() != 6:
			continue
		var rc := Vector3(0.5 * (float(b[0]) + float(b[3])), float(b[1]) + 0.1, 0.5 * (float(b[2]) + float(b[5])))
		var rw: Vector3 = m.call("to_world", rc)
		var snap := NavigationServer3D.map_get_closest_point(map, rw)
		var pth: PackedVector3Array = ValleyMonastery.path(map, gate_snap, snap)
		var end_err := pth[pth.size() - 1].distance_to(snap) if pth.size() > 0 else INF
		if pth.size() >= 2 and end_err <= 0.6 and snap.distance_to(rw) <= 3.0:
			reached_n += 1
		else:
			var rid := str(r.get("id", ""))
			missed.append(rid)
			var pfx := rid.get_slice(".", 0)
			by_prefix[pfx] = int(by_prefix.get(pfx, 0)) + 1
	var pct := 100.0 * float(reached_n) / maxf(1.0, float(rooms.size()))
	print("  INFO  rooms reached: %d / %d (%.1f%%); missed by prefix: %s" % [reached_n, rooms.size(), pct, str(by_prefix)])
	if missed.size() > 0:
		print("  INFO  first 20 missed rooms: %s" % str(missed.slice(0, 20)))
	ok("majority of monastery rooms reached from Great Gate (%d / %d, %.1f%%)" % [reached_n, rooms.size(), pct], reached_n >= int(rooms.size() * 0.85))
