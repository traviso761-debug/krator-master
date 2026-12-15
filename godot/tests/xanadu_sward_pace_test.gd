extends SceneTree
## THE SWARD KEEPS PACE WITH THE EYE (the owner, 2026-12-13: "camera often can way outrun the pace of grass drawing").
## Flies the eye in a straight line over the open country round Erehwon at the host's Free Fly speeds (esper.gd: 40 m/s a
## unit of speed, the host's 0.5x / 1x / 2x / 4x, and 4x with Shift, 296 m/s), 6 m over the drawn ground, and measures each
## frame how much of the sward's near ring round the eye is drawn:
##   deficit  NEAR_R less the radius round the eye that the drawn near ring covers (0: the whole near ring is there; the
##            ring's blades fade out from 33 m, so a deficit over ~23 m is bare ground in front of the eye). The near ring's
##            ground counts as covered where the fill (the mid ring's cell drawn in its place while its cells build) is drawn;
##            the near ring alone is reported beside it
## and the frame times while flying, against a hover of HOVER_S at the start point first (the world's own cost there). Each
## flight starts from a settled world, as tests/xanadu_open_perf.gd's stops do: the ground and the plants standing, the towns
## in range built and the jump settle (JUMP_SETTLE_S) played out. GPU, never headless (frame times):
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --script res://tests/xanadu_sward_pace_test.gd '--' --drawn --out=<dir>
## --speeds=<m/s>[,<m/s>], --secs=<s> and --jump-settle=<s> narrow a run (--workers=<n> sets the sward's cell workers; --no-sward flies with it off, for the frames' floor; --heading=<n> flies every run on the full run's nth heading, so one speed's runs compare; --probe times every processing node's _process in the flight and the worker tasks live, into the report and pace.json's probe; --skip=<a,b> puts keys into the scene's perf_skip); pace.json goes into --out. With --gate the run
## fails when, at a speed of GATE_SPEED or under, the near ring's deficit passes BARE_M on more than GATE_FRAC of the flying
## frames; --gate-negative runs the same flights with the sward's cell workers held at one and its look-ahead off, and must
## fail. Each speed flies its own heading from the meadow point, so no run starts on ground an earlier run built.

const SPEEDS := [20.0, 40.0, 80.0, 160.0, 296.0]
const NEAR_R := 56.0
const BARE_M := 23.0                 # a deficit over this leaves bare ground inside the near ring's 33 m fade
const GATE_SPEED := 160.0
const GATE_FRAC := 0.02
const HOVER_S := 3.0
const JUMP_SETTLE_S := 20.0
var speeds: Array = SPEEDS.duplicate()
var secs := 10.0
var jump_settle_s := JUMP_SETTLE_S
var out_dir := ""
var gate := false
var gate_negative := false

var scene: Node3D = null
var region: RefCounted = null
var P := Vector2.INF                 # the meadow point (scene frame)
var run_i := -1
var phase := ""                       # "settle", "towns", "jump", "hover", "fly"
var phase_t0 := 0
var settle_frames := 0
var fly_t := 0.0
var shot_taken := false
var fly_p := Vector2.ZERO            # scene frame
var fly_dir := Vector2.ZERO
var t_prev := 0
var rows: Array = []                 # this run's per-frame [ms, near deficit, mid deficit, phases]
var hover_ms: Array = []
var results: Array = []
var fails := 0
# the frame's phases by the engine's signals (tests/xanadu_open_perf.gd's split)
var ph_proc := 0
var ph_pre := 0
var ph_post := 0
# the old module's shown eye (a module with no pace_cover): the eye its last applied build was made for
var _was_busy := false
var _shown_eye := Vector3.INF
var _batch_t0 := 0
var batches: Array = []


var workers_arg := -1                 # --workers=N: the sward's cell workers (a tuning run)
var no_sward := false                 # --no-sward: the same flights with the sward off (the frames' floor)
var heading_arg := -1                 # --heading=N: every flight on the full run's Nth heading (runs of one speed compared)
var skip_arg: Array = []              # --skip=a,b: keys put into the scene's perf_skip (xanadu_open.gd), a part switched off
# --probe: each node that processes timed in the flight. Every such node is given its own process_priority (its order kept) and
# a probe node after it that stamps the clock; a probe's stamp less the one before it is the node's _process
var probe_on := false
var probe_t: Array = []              # this frame's stamps, one a probe (0: the first, before every node)
var probe_names: PackedStringArray = []
var probe_ms: Array = []              # per probe slot, the flight's per-frame costs (ms)
var probe_tail: Array = []            # per frame: last probe to frame_pre_draw (deferred calls, deletes, servers)
var probe_head: Array = []            # per frame: process_frame to the first probe
var probe_nodes: Array = []
var probe_live := {}                  # worker task -> the flight's frames it was live in
var probe_wx: Array = []              # per frame: the weather cells' eye sample (ms), its map worker live, last map ms, draws


class Probe extends Node:
	var slot := 0
	var buf: Array
	func _process(_d: float) -> void:
		buf[slot] = Time.get_ticks_usec()


func _probe_setup() -> void:
	var all: Array = []
	var stack: Array = [root]
	var order := 0
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Probe:
			continue
		if n.is_processing() or n.is_processing_internal():
			all.append([n.process_priority, order, n])
		order += 1
		var kids := n.get_children(true)
		for i in range(kids.size() - 1, -1, -1):
			stack.append(kids[i])
	all.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0] or (x[0] == y[0] and x[1] < y[1]))
	probe_t = []
	probe_t.resize(all.size() + 1)
	probe_t.fill(0)
	probe_names = ["(head: nodes new since the probe, at priority 0 or less)"]
	var p0 := Probe.new()
	p0.slot = 0
	p0.buf = probe_t
	p0.process_priority = 5   # after the nodes that came since (priority 0): the head is their time
	root.add_child(p0)
	probe_nodes = [p0]
	for i in all.size():
		var n: Node = all[i][2]
		n.process_priority = 10 + 2 * i
		var p := Probe.new()
		p.slot = i + 1
		p.buf = probe_t
		p.process_priority = 11 + 2 * i
		root.add_child(p)
		probe_nodes.append(p)
		var sc: Script = n.get_script()
		probe_names.append("%s [%s%s]" % [str(root.get_path_to(n)), n.get_class(), (" " + sc.resource_path.get_file()) if sc != null else ""])
	probe_ms = []
	for i in probe_names.size():
		probe_ms.append([])
	probe_tail = []
	probe_head = []
	probe_live = {}
	probe_wx = []
	print("probe: %d processing nodes" % all.size())


## the frame just drawn: each slot's cost
func _probe_take() -> void:
	if probe_t.is_empty() or probe_t[0] == 0:
		return
	probe_head.append((probe_t[0] - ph_proc) / 1000.0)
	for i in range(1, probe_t.size()):
		(probe_ms[i] as Array).append((probe_t[i] - probe_t[i - 1]) / 1000.0)
	probe_tail.append((ph_pre - probe_t[probe_t.size() - 1]) / 1000.0)
	# the worker tasks live this frame (a GDScript worker slows the main thread's script: the hand-over's finding)
	var fl: Object = scene.get("flora")
	var live := {}
	if fl != null:
		for k: String in ["_task", "_lib_task", "_oh_task"]:
			if int(fl.get(k)) != -1:
				live["flora" + k] = true
	for k: String in ["lake_towns", "pher_mount", "thalaba_mount", "erehwon_mount", "caves_of_ice_mount", "south_sites_mount"]:
		var m: Variant = scene.get(k)
		if m != null and int((m as Object).get("_task")) >= 0:
			live[k] = true
	if _busy(_grass()):
		live["sward"] = true
	var wx: Variant = scene.get("wx")
	if wx != null:
		var ws: Dictionary = (wx as Object).get("stats")
		if bool(ws.get("map_live", false)):
			live["wx_map"] = true
		probe_wx.append([float(ws.get("eye_us", 0)) / 1000.0, bool(ws.get("map_live", false)), float(ws.get("map_ms", 0.0)), int(ws.get("map_draws", 0))])
	for k: String in live.keys():
		probe_live[k] = int(probe_live.get(k, 0)) + 1


func _probe_report(v: float) -> Dictionary:
	var rowsp: Array = []
	for i in range(1, probe_ms.size()):
		var a: Array = probe_ms[i]
		if a.is_empty():
			continue
		var s := 0.0
		for x in a:
			s += x
		rowsp.append([s / a.size(), _pct(a, 0.5), _pct(a, 0.99), probe_names[i]])
	rowsp.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	var top: Array = []
	print("  probe at %d m/s: head p50 %.2f, tail (deferred, deletes, servers) p50 %.2f mean %.2f" % [int(v), _pct(probe_head, 0.5), _pct(probe_tail, 0.5),
		probe_tail.reduce(func(s: float, x: float) -> float: return s + x, 0.0) / maxf(1.0, probe_tail.size())])
	print("  live workers (frames): %s of %d" % [str(probe_live), probe_head.size()])
	if not probe_wx.is_empty():
		var e_on: Array = probe_wx.filter(func(x: Array) -> bool: return x[1]).map(func(x: Array) -> float: return x[0])
		var e_off: Array = probe_wx.filter(func(x: Array) -> bool: return not x[1]).map(func(x: Array) -> float: return x[0])
		print("  weather cells: the eye's sample p50 %.2f ms with the map's worker live (%d frames), %.2f ms without (%d); map draws %d -> %d, last map %.1f ms" % [
			_pct(e_on, 0.5), e_on.size(), _pct(e_off, 0.5), e_off.size(), int(probe_wx[0][3]), int(probe_wx[probe_wx.size() - 1][3]), float(probe_wx[probe_wx.size() - 1][2])])
	for k in mini(15, rowsp.size()):
		print("    mean %7.2f  p50 %7.2f  p99 %7.2f  %s" % rowsp[k])
		top.append({"mean": snappedf(rowsp[k][0], 0.01), "p50": snappedf(rowsp[k][1], 0.01), "p99": snappedf(rowsp[k][2], 0.01), "node": rowsp[k][3]})
	for p: Node in probe_nodes:
		p.queue_free()
	probe_nodes = []
	probe_t = []
	return {"head_p50": snappedf(_pct(probe_head, 0.5), 0.01), "tail_p50": snappedf(_pct(probe_tail, 0.5), 0.01), "live": probe_live.duplicate(), "top": top}


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.get_slice("=", 1)
		elif a.begins_with("--speeds="):
			speeds = Array(a.get_slice("=", 1).split(",")).map(func(s: String) -> float: return float(s))
		elif a.begins_with("--secs="):
			secs = float(a.get_slice("=", 1))
		elif a.begins_with("--jump-settle="):
			jump_settle_s = float(a.get_slice("=", 1))
		elif a == "--no-sward":
			no_sward = true
		elif a.begins_with("--heading="):
			heading_arg = int(a.get_slice("=", 1))
		elif a == "--probe":
			probe_on = true
		elif a.begins_with("--skip="):
			skip_arg = Array(a.get_slice("=", 1).split(","))
		elif a.begins_with("--workers="):
			workers_arg = int(a.get_slice("=", 1))
		elif a == "--gate":
			gate = true
		elif a == "--gate-negative":
			gate = true
			gate_negative = true
	if out_dir != "":
		DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	process_frame.connect(func() -> void: ph_proc = Time.get_ticks_usec())
	RenderingServer.frame_pre_draw.connect(func() -> void: ph_pre = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(func() -> void: ph_post = Time.get_ticks_usec())
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


## the meadow point (tests/xanadu_open_perf.gd's): the first land point 3-9 km round Erehwon in no footprint
func _meadow() -> Vector2:
	var er := Vector2.ZERO
	for r_v: Variant in (scene.get("towns_table") as Array):
		if str((r_v as Dictionary)["id"]) == "s57bkv9741":
			er = Vector2(float(r_v["sx"]), float(r_v["sz"]))
	var fl: Object = scene.get("flora")
	for r: float in [3000.0, 4500.0, 6000.0, 9000.0]:
		for k in 24:
			var a := TAU * k / 24.0
			var q := er + Vector2(r * cos(a), r * sin(a))
			if (region.call("lake_at", q.x, q.y) as Dictionary).is_empty() and (fl == null or not bool(fl.call("_in_house", q.x, q.y, 300.0))):
				return q
	return er + Vector2(3000.0, 0.0)


func _grass() -> Node:
	return scene.get("grass")


func _busy(g: Node) -> bool:
	if g.has_method("is_busy"):
		return bool(g.call("is_busy"))
	return int(g.get("_task_id")) >= 0 or not (g.get("_staged_res") as Dictionary).is_empty()


## the towns whose detail radius holds the eye and that are not built (tests/xanadu_open_perf.gd's _towns_pending)
func _towns_pending() -> int:
	var cg: Vector3 = (scene.get("cam") as Camera3D).global_position
	var n := 0
	var lt: Variant = scene.get("lake_towns")
	if lt != null:
		for T_v: Variant in ((lt as Object).get("towns") as Array):
			var T: Dictionary = T_v
			if T["node"] == null and not bool(T.get("failed", false)) \
					and float((lt as Object).call("_centre_global", T).distance_to(cg)) < float(T["mount_r"]):
				n += 1
	for k: String in ["pher_mount", "thalaba_mount", "erehwon_mount", "caves_of_ice_mount"]:
		var m: Variant = scene.get(k)
		if m != null and (m as Object).get("node") == null and not bool((m as Object).get("_failed")) \
				and float((m as Object).call("distance_to", cg)) < float((m as Object).get("mount_r")):
			n += 1
	var sm: Variant = scene.get("south_sites_mount")
	if sm != null:
		for S_v: Variant in ((sm as Object).get("sites") as Array):
			var S: Dictionary = S_v
			if S["node"] == null and not bool(S.get("failed", false)) \
					and float((sm as Object).call("_centre_global", S).distance_to(cg)) < float(S["mount_r"]):
				n += 1
	return n


func _process(_dt: float) -> bool:
	if scene == null:
		return false
	if region == null:
		region = scene.get("region")
		if region == null or _grass() == null:
			region = null
			return false
		scene.set("clock_rate", 0.0)
		var host: Object = scene.get("host")
		if host != null:
			host.call("set_chrome", false)
		if workers_arg > 0:
			_grass().set("workers_max", workers_arg)
		if no_sward:
			_grass().set("enabled", false)
		for k: String in skip_arg:
			(scene.get("perf_skip") as Dictionary)[k] = true
		if gate_negative:
			_grass().set("workers_max", 1)
			_grass().set("lookahead_s", 0.0)
		P = _meadow()
		print("meadow point %s" % str(P))
		_next()
		return false
	var g := _grass()
	_track_shown(g)
	var now := Time.get_ticks_usec()
	var ms := (now - t_prev) / 1000.0
	var ph := [snappedf((ph_pre - ph_proc) / 1000.0, 0.1), snappedf((ph_post - ph_pre) / 1000.0, 0.1), snappedf((now - ph_post) / 1000.0, 0.1)]
	t_prev = now
	match phase:
		"settle":
			settle_frames += 1
			var fl: Object = scene.get("flora")
			var fl_ok := fl == null or not bool(fl.call("stale"))
			if (settle_frames > 10 and bool(region.call("is_settled")) and fl_ok and not _busy(g)) or Time.get_ticks_msec() - phase_t0 > 90000:
				phase = "towns"
				phase_t0 = Time.get_ticks_msec()
			return false
		"towns":
			if _towns_pending() == 0 or Time.get_ticks_msec() - phase_t0 > 300000:
				phase = "jump"
				phase_t0 = Time.get_ticks_msec()
			return false
		"jump":
			if Time.get_ticks_msec() - phase_t0 > int(jump_settle_s * 1000.0) and not _busy(g):
				phase = "hover"
				phase_t0 = Time.get_ticks_msec()
				hover_ms = []
			return false
		"hover":
			hover_ms.append(ms)
			if Time.get_ticks_msec() - phase_t0 > int(HOVER_S * 1000.0):
				phase = "fly"
				fly_t = 0.0
				shot_taken = false
				rows = []
				batches = []
				if g.has_method("pace_reset"):
					g.call("pace_reset")
				if probe_on:
					_probe_setup()
			return false
	if probe_on:
		_probe_take()
	# fly: the eye moves by the frame's real time (as esper.gd's free fly does)
	var step := minf(ms / 1000.0, 0.1)
	var v: float = speeds[run_i]
	fly_t += step
	fly_p += fly_dir * v * step
	_place_eye()
	var eye: Vector3 = g.call("_eye")
	var dn := 0.0
	var dm := 0.0
	var dno := -1.0
	if g.has_method("pace_cover"):
		var pcv: Variant = g.call("pace_cover", eye)
		var pc: Vector3 = Vector3(pcv.x, pcv.y, pcv.x) if pcv is Vector2 else pcv
		dn = maxf(0.0, NEAR_R - pc.x)
		dm = maxf(0.0, 124.0 - pc.y)
		dno = maxf(0.0, NEAR_R - pc.z)
	elif _shown_eye != Vector3.INF:
		dn = Vector2(eye.x - _shown_eye.x, eye.z - _shown_eye.z).length()
		dm = dn
	else:
		dn = NEAR_R
		dm = 124.0
	var parts: Dictionary = ((scene.get("metrics") as Dictionary).get("last_us", {}) as Dictionary).duplicate()
	rows.append([ms, dn, dm, ph, parts, dno if dno >= 0.0 else dn])
	# a shot half way along each flight (the sward as the flier sees it: near ring, fill or bare)
	if out_dir != "" and not shot_taken and fly_t >= secs * 0.5:
		shot_taken = true
		var img := root.get_viewport().get_texture().get_image()
		if img != null:
			img.save_png(out_dir.path_join("pace_%d.png" % int(speeds[run_i])))
	if fly_t >= secs:
		_finish()
		_next()
		if run_i >= speeds.size():
			_report()
			quit(1 if fails > 0 else 0)
			return true
	return false


## the old module (no pace_cover): its shown eye is the eye of the build whose upload just finished
func _track_shown(g: Node) -> void:
	if g.has_method("pace_cover"):
		if phase == "fly":
			var st: Dictionary = g.call("pace_stats")
			for b: Variant in (st.get("new_batches", []) as Array):
				batches.append(b)
		return
	var busy := _busy(g)
	if busy and not _was_busy:
		_batch_t0 = Time.get_ticks_usec()
	if _was_busy and not busy:
		_shown_eye = g.get("_last_cam")
		if phase == "fly":
			batches.append((Time.get_ticks_usec() - _batch_t0) / 1000.0)
	_was_busy = busy


func _place_eye() -> void:
	var o: Vector2 = region.get("origin")
	var lx := fly_p.x - o.x
	var lz := fly_p.y - o.y
	var y := float(scene.call("height_at", lx, lz)) + 6.0
	var at := Vector3(lx + fly_dir.x * 60.0, y - 3.0, lz + fly_dir.y * 60.0)
	scene.call("_look_from", Vector3(lx, y, lz), at)


func _next() -> void:
	run_i += 1
	if run_i >= speeds.size():
		return
	# each run its own heading (72 degrees apart), from 400 m out along it, so no run starts on ground built before
	var a := TAU * float(run_i if heading_arg < 0 else heading_arg) / 5.0 + 0.3
	fly_dir = Vector2(cos(a), sin(a))
	fly_p = P + fly_dir * 400.0
	scene.call("jump_to", fly_p.x, fly_p.y, 6.0, false)
	scene.set("walk_mode", false)
	_place_eye()
	var g := _grass()
	g.call("rebuild_now", g.call("_eye"))
	_shown_eye = g.call("_eye")
	_was_busy = false
	phase = "settle"
	settle_frames = 0
	phase_t0 = Time.get_ticks_msec()


static func _pct(a: Array, q: float) -> float:
	if a.is_empty():
		return 0.0
	var s := a.duplicate()
	s.sort()
	return float(s[clampi(int(q * float(s.size() - 1) + 0.5), 0, s.size() - 1)])


func _finish() -> void:
	var v: float = speeds[run_i]
	var ms: Array = rows.map(func(r: Array) -> float: return r[0])
	var dn: Array = rows.map(func(r: Array) -> float: return r[1])
	var dm: Array = rows.map(func(r: Array) -> float: return r[2])
	var dno: Array = rows.map(func(r: Array) -> float: return r[5])
	var bare_no := 0
	for d: float in dno:
		if d > BARE_M:
			bare_no += 1
	var bare := 0
	for d: float in dn:
		if d > BARE_M:
			bare += 1
	var frac := float(bare) / maxf(1.0, float(dn.size()))
	var bt: Array = batches.map(func(b: Variant) -> float: return float(b) if not (b is Dictionary) else float((b as Dictionary).get("ms", 0.0)))
	# the slowest frames, by phase: nodes (the scripts' _process), render (the submit), present (and the OS, physics)
	var slow := rows.duplicate()
	slow.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]))
	var worst: Array = []
	for k in mini(5, slow.size()):
		worst.append({"ms": snappedf(float(slow[k][0]), 0.1), "nodes_render_present": slow[k][3], "parts_us": slow[k][4]})
	var r := {"speed_mps": v, "frames": rows.size(),
		"hover_ms_p50": snappedf(_pct(hover_ms, 0.5), 0.01), "hover_ms_p99": snappedf(_pct(hover_ms, 0.99), 0.01),
		"frame_ms_p50": snappedf(_pct(ms, 0.5), 0.01), "frame_ms_p90": snappedf(_pct(ms, 0.9), 0.01),
		"frame_ms_p99": snappedf(_pct(ms, 0.99), 0.01), "frame_ms_max": snappedf(_pct(ms, 1.0), 0.01),
		"nodes_ms_p50": snappedf(_pct(rows.map(func(x: Array) -> float: return x[3][0]), 0.5), 0.01),
		"render_ms_p50": snappedf(_pct(rows.map(func(x: Array) -> float: return x[3][1]), 0.5), 0.01),
		"near_deficit_p50": snappedf(_pct(dn, 0.5), 0.1), "near_deficit_p90": snappedf(_pct(dn, 0.9), 0.1),
		"near_deficit_max": snappedf(_pct(dn, 1.0), 0.1), "near_bare_frac": snappedf(frac, 0.001),
		"near_only_deficit_p50": snappedf(_pct(dno, 0.5), 0.1), "near_only_bare_frac": snappedf(float(bare_no) / maxf(1.0, float(dno.size())), 0.001),
		"mid_deficit_p50": snappedf(_pct(dm, 0.5), 0.1), "mid_deficit_p90": snappedf(_pct(dm, 0.9), 0.1),
		"batches": batches.size(), "batch_ms_p50": snappedf(_pct(bt, 0.5), 0.1), "batch_ms_max": snappedf(_pct(bt, 1.0), 0.1),
		"worst_frames": worst}
	var g := _grass()
	if g.has_method("pace_stats"):
		var st: Dictionary = g.call("pace_stats")
		st.erase("new_batches")
		r["module"] = st
	if gate and v <= GATE_SPEED:
		var good := frac <= GATE_FRAC
		r["gate"] = "pass" if good else "FAIL"
		if not good:
			fails += 1
	if probe_on:
		r["probe"] = _probe_report(v)
	results.append(r)
	print("%5.0f m/s  hover p50 %5.2f | fly frames %4d p50 %6.2f p90 %6.2f p99 %7.2f max %7.1f (nodes p50 %5.2f, render %5.2f) | near deficit p50 %5.1f p90 %5.1f max %5.1f bare %4.1f%% (near alone p50 %5.1f, bare %4.1f%%) | mid p50 %5.1f | batches %d p50 %.1f ms max %.1f ms%s" % [
		v, r["hover_ms_p50"], r["frames"], r["frame_ms_p50"], r["frame_ms_p90"], r["frame_ms_p99"], r["frame_ms_max"],
		r["nodes_ms_p50"], r["render_ms_p50"], r["near_deficit_p50"], r["near_deficit_p90"], r["near_deficit_max"], 100.0 * frac,
		r["near_only_deficit_p50"], 100.0 * float(r["near_only_bare_frac"]), r["mid_deficit_p50"], r["batches"], r["batch_ms_p50"], r["batch_ms_max"], ("  gate " + str(r["gate"])) if r.has("gate") else ""])
	if r.has("module"):
		print("        module %s" % JSON.stringify(r["module"]))
	print("        worst frames %s" % JSON.stringify(worst))


func _report() -> void:
	if out_dir != "":
		var f := FileAccess.open(out_dir.path_join("pace.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify({"negative": gate_negative, "secs": secs, "runs": results}, "  "))
		f.close()
	if gate:
		if gate_negative:
			print("negative run (one worker, no look-ahead): %s" % ("FAILED as it must" if fails > 0 else "PASSED, which it must not"))
		else:
			print("%s: the near ring kept up at every speed to %.0f m/s" % ["PASS" if fails == 0 else "FAIL", GATE_SPEED])
