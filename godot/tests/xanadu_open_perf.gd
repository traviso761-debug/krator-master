extends SceneTree
## The Xanadu sphere open: frame rate and shots at the `xanadu` route's four stops (tools/route_tracks/xanadu.json;
## settlements/xanadu/STACK-PLAN.md section 8) at its three hours (12:00, 16:20, 22:00). GPU only, on the RTX lane:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --script res://tests/xanadu_open_perf.gd -- --out=<dir>
## Never headless: frame times and looks from a headless run mean nothing (godot/CLAUDE.md). Vsync is off while it measures.
## X1 (the ground) has no towns mounted yet (02 mounts them from godot/data/xanadu-sphere/towns.json), so each stop's pose is
## taken from its site in the town table, not from a built block or view: city_block and door_transition at Erehwon's seat,
## water_ground on Mingal-Mējar's shore looking east across the lake, forest_edge inland of Gārdans-Brāit. The gate is >= 50 fps
## (frame time p50) at every stop and hour; the 1% worst frame is reported beside it. With --drawn the plants and the sward are
## on (P5): each stop waits for them to stand, a fifth stop (meadow) is in the open country where they are thickest, and each
## result carries the trees, clusters and blades drawn.
## THE JUMP SETTLE (the owner, 2026-12-11; tests/xanadu_open_perf.md): the gate teleports the camera kilometres between stops,
## which no player does (no teleport: travel is walking, riding or the clock). For about 15 s after such a jump the engine
## loses about 16 ms of main thread on a third of the frames while the plants drawn round the old stop give way to the new
## (inside the render server or driver: no script time, the plants' own work 3-6 us a frame). So after each jump to a new stop
## the gate waits JUMP_SETTLE_S seconds after everything has settled before it measures (--jump-settle=<s> to change it, 0
## to see the stall). The hours at one stop are not jumps. The plants' main-thread work is still held to FLORA_US_MAX.
## THE PLANTS' LIBRARY FIRST (2026-12-28): a tree stands only once the plants' library is read, and after an update it is built and the trees'
## far stand-ins are painted, some minutes. The 90 s a stop waits for its rings do not count while it is read, and a stop measured with no
## library fails: before, both were timed without a tree and passed the easier for it. (--lib-wait=<s>: the longest wait)

const GATE_FPS := 50.0
const WARM := 120
const MEASURE := 360
const JUMP_SETTLE_S := 20.0        # seconds after a jump to a new stop, once settled, before the warm-up (see above)
var jump_settle_s := JUMP_SETTLE_S
var jump_until := 0                # msec: the settle's end, after a jump
var lib_wait_s := 1800.0           # the longest a stop waits for the plants' library
var lib_t0 := 0                    # msec: the wait's start
var lib_told := 0                  # msec: when it last said so

var scene: Node3D = null
var region: RefCounted = null
var out_dir := ""
var stops: Array = []
var hours := [12.0, 16.33, 22.0]
var job := -1
var wait := 0
var times: Array = []
var t_prev := 0
var results: Array = []
var fails := 0
var drawn0 := 0
var settling := false
var towns_wait := false
var towns_t0 := 0
const TOWNS_WAIT_MS := 300000   # the longest a stop waits for its towns (a pack parse is ~2 min)
var settle_frames := 0
var settle_t0 := 0
const SPIKE_MS := 30.0
var spikes: Array = []
var spike_prev := {}
var ph_phys := -1
var ph_proc := 0
var ph_pre := 0
var ph_post := 0
var ph_last := {}


## --rs-light: none of the rendering server's figures read each frame (render times, draw counts, pipelines, video memory).
## With the rendering on its own thread (thread model 2, "Separate") each such read waits for the render thread to catch
## up, so the tool itself would hold the main thread back (2026-12-14)
var rs_light := OS.get_cmdline_user_args().has("--rs-light")


func _snap() -> Dictionary:
	if rs_light:
		return _snap_light()
	var s := {"process_ms": snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.1),
		"physics_ms": snappedf(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, 0.1),
		"pipe_mesh": Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_MESH),
		"pipe_surface": Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE),
		"pipe_draw": Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW),
		"pipe_spec": Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION),
		"objects": Performance.get_monitor(Performance.OBJECT_COUNT),
		"nodes": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"phys_active": Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS),
		"phys_pairs": Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS),
		"phys_islands": Performance.get_monitor(Performance.PHYSICS_3D_ISLAND_COUNT),
		"vram_tex": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED),
		"render_cpu_ms": snappedf(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()) + RenderingServer.get_frame_setup_time_cpu(), 0.1),
		"render_gpu_ms": snappedf(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()), 0.1)}
	# the plants' lattice: in flight, its centre (a centre that keeps moving is a lattice recomputed and applied again)
	var fl: Object = scene.get("flora")
	if fl != null:
		s["flora_task"] = 1 if int(fl.get("_task")) != -1 else 0
		s["flora_cx"] = snappedf((fl.get("_centre") as Vector2).x, 1.0)
		s["flora_eye"] = snappedf((fl.call("_eye") as Vector2).x, 1.0)
		s["flora_us"] = int((fl.get("process_us") as Dictionary).get("all", 0))
	_snap_region(s)
	return s


## --rs-light's frame snapshot: the main thread's own figures only
func _snap_light() -> Dictionary:
	var s := {"process_ms": snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.1),
		"physics_ms": snappedf(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, 0.1),
		"objects": Performance.get_monitor(Performance.OBJECT_COUNT), "nodes": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"phys_active": 0, "phys_pairs": 0, "phys_islands": 0, "render_cpu_ms": 0.0, "render_gpu_ms": 0.0}
	var fl: Object = scene.get("flora")
	if fl != null:
		s["flora_us"] = int((fl.get("process_us") as Dictionary).get("all", 0))
	_snap_region(s)
	return s


func _snap_region(s: Dictionary) -> void:
	var rs: Dictionary = region.get("stats")
	for k: String in ["ground_chunks", "tiles_loaded", "lakes_drawn", "streams_drawn", "sites_loaded", "collision_moves"]:
		s[k] = int(rs.get(k, 0))


func _initialize() -> void:
	KratorLook.dyn_res_hold = true   # a timing run: the 3D scale stays the tier's (--dyn-res times the controller)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.get_slice("=", 1)
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://../shots/xanadu-open")
	elif out_dir.is_relative_path():
		out_dir = ProjectSettings.globalize_path("res://..").path_join(out_dir).simplify_path()      # (from the repo's root, wherever the engine stands)
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	# --vsync: as the game ships (the project's vsync on); the hitch hunt (2026-12-04) found the spikes of an uncapped run
	# in the present and the swapchain's acquire, not in the scripts or the GPU's work
	var vs := OS.get_cmdline_user_args().has("--vsync")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vs else DisplayServer.VSYNC_DISABLED)
	print("vsync: %s" % ("on" if vs else "off"))
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	# the frame's phases by the engine's own signals (the monitors refresh about once a second: no use for one frame)
	physics_frame.connect(func() -> void: if ph_phys < 0: ph_phys = Time.get_ticks_usec())
	process_frame.connect(func() -> void: ph_proc = Time.get_ticks_usec())
	RenderingServer.frame_pre_draw.connect(func() -> void: ph_pre = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(func() -> void: ph_post = Time.get_ticks_usec())
	scene =(load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _h(x: float, z: float) -> float:
	return float(region.call("height_at", x, z))


## the route's stops in the scene frame: [id, eye (scene), target (scene)]
func _make_stops() -> void:
	var tw := {}
	for r_v: Variant in (scene.get("towns_table") as Array):
		var r: Dictionary = r_v
		tw[str(r["id"])] = Vector2(float(r["sx"]), float(r["sz"]))
	# city_block: over Erehwon's seat, from the lake side up into the town
	var er: Vector2 = tw.get("s57bkv9741", Vector2.ZERO)
	stops.append(["city_block", Vector3(er.x, _h(er.x, er.y + 320.0) + 38.0, er.y + 320.0), Vector3(er.x, _h(er.x, er.y - 200.0) + 15.0, er.y - 200.0)])
	# water_ground: Mingal-Mējar's shore (the first land walking west from its seat), east across the lake 1.5 km
	var fm: Vector2 = tw.get("xl.fish-market", Vector2(-49400.0, -20040.0))
	var shore := fm
	for k in range(0, 400):
		var p := fm + Vector2(-10.0 * k, 0.0)
		if _h(p.x, p.y) > -519.4 and _h(p.x + 30.0, p.y) < -520.5:
			shore = p
			break
	stops.append(["water_ground", Vector3(shore.x, maxf(_h(shore.x, shore.y), -520.0) + 3.2, shore.y), Vector3(shore.x + 1500.0, -519.5, shore.y)])
	# forest_edge: Gārdans-Brāit from inland (dz +45, at 4.5 m; target 20 m north at 8 m)
	var gd: Vector2 = tw.get("xl.garden", Vector2(-10000.0, -1980.0))
	stops.append(["forest_edge", Vector3(gd.x, maxf(_h(gd.x, gd.y + 45.0), -520.0) + 4.5, gd.y + 45.0), Vector3(gd.x, maxf(_h(gd.x, gd.y - 20.0), -520.0) + 8.0, gd.y - 20.0)])
	# door_transition: at Erehwon's citadel (the Vizier's block, citadel -424,-135), eye 1.7 m, 14 m short of the loggia
	var dv := er + Vector2(-424.0, -135.0)
	stops.append(["door_transition", Vector3(dv.x, _h(dv.x, dv.y + 16.5) + 1.7, dv.y + 16.5), Vector3(dv.x, _h(dv.x, dv.y + 2.5) + 2.4, dv.y + 2.5)])
	# meadow (01-FLORA-AIR-PLAN.md P5): the four stops above stand in towns' cores, kept bare of trees and the sward, so the
	# plants' heaviest case is a walker's eye in the open country: the first land point 3-9 km round Erehwon in no footprint
	# (xanadu_flora_test's country point), looking 80 m along the ring
	var fl: Object = scene.get("flora")
	if fl != null:
		var P := Vector2.INF
		var dir := Vector2.ZERO
		for r: float in [3000.0, 4500.0, 6000.0, 9000.0]:
			for k in 24:
				var a := TAU * k / 24.0
				var q := er + Vector2(r * cos(a), r * sin(a))
				if (region.call("lake_at", q.x, q.y) as Dictionary).is_empty() and not bool(fl.call("_in_house", q.x, q.y, 300.0)):
					P = q
					dir = Vector2(-sin(a), cos(a))
					break
			if P != Vector2.INF:
				break
		if P != Vector2.INF:
			var T := P + dir * 80.0
			stops.append(["meadow", Vector3(P.x, _h(P.x, P.y) + 1.7, P.y), Vector3(T.x, _h(T.x, T.y) + 1.2, T.y)])
	# theodiga (opt-in, --theodiga; PLAN-PROVINCE.md: "the xs01 performance test is held at Theodiga"): over the bench village's
	# crossroads looking down the province toward the town, its fields and the dock village, at 60 m; in the dam frame
	if OS.get_cmdline_user_args().has("--theodiga"):
		var anc: Variant = scene.get("anchor")
		var dw: Node3D = (anc as Node3D).get_node_or_null("TheodigaDam") if anc is Node3D else null
		if dw != null:
			var dx := Transform3D(Basis(Vector3.UP, dw.rotation.y), dw.position)
			var e3: Vector3 = dx * Vector3(1150.0, 720.0, -380.0)
			var t3: Vector3 = dx * Vector3(1050.0, 560.0, 200.0)
			stops.append(["theodiga", e3, t3])
			# facing the town's terrace walls from 300 m (the finest ground, krator/kground_fine.gd: --no-fine-ground to compare)
			stops.append(["theodiga-walls", dx * Vector3(250.0, 430.0, 330.0), dx * Vector3(560.0, 400.0, 290.0)])
	# twins tubes (opt-in, --twins-tubes): inside A1, at the summit skylight, and inside the Hall of the Tally-Marks
	if OS.get_cmdline_user_args().has("--twins-tubes"):
		var tt: Variant = scene.get("twins_tubes_mount")
		if tt != null:
			var a1e: Dictionary = (tt as Object).call("_find_leg", "a1_e")
			if not a1e.is_empty():
				var pts: Array = a1e["pts_scene"]
				if pts.size() >= 3:
					var mp: Array = pts[pts.size() / 2]
					var np: Array = pts[mini(pts.size() - 1, pts.size() / 2 + 1)]
					stops.append(["twins_a1", Vector3(float(mp[0]), float(mp[1]) + 3.2, float(mp[2])), Vector3(float(np[0]), float(np[1]) + 2.8, float(np[2]))])
				var sks: Array = a1e.get("skylights", [])
				if not sks.is_empty():
					var sk: Dictionary = sks[0]
					var sp: Array = sk["scene_pos"]
					stops.append(["twins_skylight", Vector3(float(sp[0]) - 14.0, float(sk["ground_y"]) + 14.0, float(sp[2]) + 12.0), Vector3(float(sp[0]), float(sk["floor_y"]) + 3.0, float(sp[2]))])
				var hs: Array = a1e.get("halls", [])
				if not hs.is_empty():
					var h0: Dictionary = hs[0]
					var hp: Array = h0["scene_pos"]
					stops.append(["twins_hall", Vector3(float(hp[0]) - 12.0, float(hp[1]) + 4.0, float(hp[2]) + 10.0), Vector3(float(hp[0]) + 4.0, float(hp[1]) + 2.5, float(hp[2]) - 4.0)])
	# --south: southern Xanadu stops (Strongwall, House of the Tempest, Lāitwāl)
	if OS.get_cmdline_user_args().has("--south"):
		var sw_p: Vector2 = tw.get("sxan7r1sln", Vector2.ZERO)
		if sw_p != Vector2.ZERO:
			var sw_c := Vector2(sw_p.x + 80.0, sw_p.y)
			stops.append(["strongwall", Vector3(sw_c.x, _h(sw_c.x, sw_c.y - 260.0) + 55.0, sw_c.y - 260.0), Vector3(sw_c.x, _h(sw_c.x, sw_c.y) + 12.0, sw_c.y)])
		var tp_p: Vector2 = tw.get("stempest0001", Vector2.ZERO)
		if tp_p != Vector2.ZERO:
			stops.append(["tempest", Vector3(tp_p.x + 190.0, _h(tp_p.x + 190.0, tp_p.y + 310.0) + 75.0, tp_p.y + 310.0), Vector3(tp_p.x, _h(tp_p.x, tp_p.y) + 16.0, tp_p.y)])
		var lw_p: Vector2 = tw.get("slaitwal0001", Vector2.ZERO)
		if lw_p != Vector2.ZERO:
			var lw_s := Vector2(lw_p.x, lw_p.y + 160.0)
			stops.append(["laitwal", Vector3(lw_s.x + 420.0, 195.0, lw_s.y + 920.0), Vector3(lw_s.x, -90.0, lw_s.y)])
	# qiblai (opt-in, --qiblai): inside Qiblai's SE outer mandala looking NW across lay rings, monasteries, Kora, Temple Mountain & walls
	if OS.get_cmdline_user_args().has("--qiblai"):
		var q_org: Vector2 = region.call("sphere_to_scene", -228240.0, -54940.0)
		var qe := Vector3(q_org.x + 560.0, _h(q_org.x + 560.0, q_org.y + 620.0) + 52.0, q_org.y + 620.0)
		var qt := Vector3(q_org.x - 40.0, _h(q_org.x - 40.0, q_org.y - 60.0) + 22.0, q_org.y - 60.0)
		stops.append(["qiblai", qe, qt])
	# gihon (opt-in, --gihon): from over Lake Qiblai harbour looking SSW over mole, lighthouse, quays, barges, walls, temple, gardens & Forbidden City / Mint
	if OS.get_cmdline_user_args().has("--gihon"):
		var g_org: Vector2 = region.call("sphere_to_scene", -224045.0, -55291.8)
		var gxf := Transform3D(Basis(Vector3.UP, 0.1745329252), Vector3(g_org.x, 0.0, g_org.y))
		var ge0 := gxf * Vector3(240.0, 0.0, -410.0)
		var gt0 := gxf * Vector3(-10.0, 0.0, 480.0)
		var ge := Vector3(ge0.x, maxf(_h(ge0.x, ge0.z), -780.48) + 48.0, ge0.z)
		var gt := Vector3(gt0.x, maxf(_h(gt0.x, gt0.z), -780.48) + 22.0, gt0.z)
		stops.append(["gihon", ge, gt])


func _process(_dt: float) -> bool:
	if scene == null:
		return false
	if abl_i >= 0:
		return _ablate_step()
	if region == null:
		region = scene.get("region")
		if region == null:
			return false
		_make_stops()
		# --only=<stop>[,<stop>] and --hours=<h>[,<h>]: a narrower run while hunting a cost (the gate itself runs them all)
		for a: String in OS.get_cmdline_user_args():
			if a.begins_with("--only="):
				var keep := a.get_slice("=", 1).split(",")
				stops = stops.filter(func(s: Array) -> bool: return keep.has(str(s[0])))
			elif a.begins_with("--hours="):
				hours = Array(a.get_slice("=", 1).split(",")).map(func(h: String) -> float: return float(h))
			elif a.begins_with("--jump-settle="):
				jump_settle_s = float(a.get_slice("=", 1))
			elif a.begins_with("--lib-wait="):
				lib_wait_s = float(a.get_slice("=", 1))
		scene.set("clock_rate", 0.0)
		job = -1
		_next()
		return false
	# the rings round the stop build over frames (never one long stall: the OS ghosts a window that stops answering)
	if settling:
		settle_frames += 1
		if _lib_reading() and Time.get_ticks_msec() - lib_t0 < int(lib_wait_s * 1000.0):
			settle_t0 = Time.get_ticks_msec()
			if settle_t0 - lib_told > 30000:
				lib_told = settle_t0
				print("  waiting for the plants' library: %d s" % ((settle_t0 - lib_t0) / 1000))
			return false
		if (settle_frames > 5 and bool(region.call("is_settled")) and _life_settled()) or Time.get_ticks_msec() - settle_t0 > 90000:
			settling = false
			var st0: Array = stops[job / hours.size()]
			_lplant_place(st0)
			print("  settled in %d ms %s at eye %s -> %s" % [Time.get_ticks_msec() - settle_t0, JSON.stringify(_life()), str(st0[1]), str(st0[2])])
			towns_wait = true
			towns_t0 = Time.get_ticks_msec()
		return false
	# the settlements in range built by the scene's own streaming before the jump settle (see _towns_pending)
	if towns_wait:
		var pend := _towns_pending()
		if pend == 0 or Time.get_ticks_msec() - towns_t0 > TOWNS_WAIT_MS:
			towns_wait = false
			print("  towns in range built in %d ms (%d still pending)" % [Time.get_ticks_msec() - towns_t0, pend])
			# a jump to a new stop (its first hour): the engine's post-jump stall plays out before the warm-up
			if job % hours.size() == 0 and jump_settle_s > 0.0:
				jump_until = Time.get_ticks_msec() + int(jump_settle_s * 1000.0)
				print("  jump settle: %.0f s before measuring (JUMP_SETTLE_S)" % jump_settle_s)
		return false
	if Time.get_ticks_msec() < jump_until:
		return false
	wait += 1
	if wait <= WARM:
		t_prev = Time.get_ticks_usec()
		drawn0 = Engine.get_frames_drawn()
		spike_prev = _snap()
		return false
	var now := Time.get_ticks_usec()
	var ms := float(now - t_prev) / 1000.0
	times.append(ms)
	# the last frame by phase (this script's _process runs first in a frame, before the nodes'): the nodes' _process and
	# the deferred calls, the render's submit, the present and the OS's events, the physics step
	var phys_at: int = ph_phys if ph_phys >= 0 else now
	ph_last = {"nodes_ms": snappedf((ph_pre - ph_proc) / 1000.0, 0.1), "render_ms": snappedf((ph_post - ph_pre) / 1000.0, 0.1),
		"present_ms": snappedf((phys_at - ph_post) / 1000.0, 0.1), "physics_ms": snappedf((now - phys_at) / 1000.0, 0.1),
		"script_ms": snappedf((ph_proc - t_prev) / 1000.0, 0.1)}
	ph_phys = -1
	t_prev = now
	# THE HITCHES: what changed over a long frame (pipelines compiled, ground chunks or tiles or water streamed, the main
	# thread's own time against the GPU's)
	_hide_tiles()
	var snap := _snap()
	flora_us_max = maxi(flora_us_max, int(snap.get("flora_us", 0)))
	# the monitors read a frame late: the spike before this frame takes this frame's process and physics times
	if not spikes.is_empty() and int((spikes[-1] as Dictionary)["frame"]) == times.size() - 1:
		spikes[-1]["process_next_ms"] = snap["process_ms"]
		spikes[-1]["physics_next_ms"] = snap["physics_ms"]
	if ms > SPIKE_MS:
		var d := {}
		for k: String in snap.keys():
			if not k.ends_with("_ms") and snap[k] != spike_prev.get(k, snap[k]):
				d[k] = snap[k] - spike_prev.get(k, 0)
		spikes.append({"frame": times.size(), "ms": snappedf(ms, 0.1), "process_ms": snap["process_ms"], "physics_ms": snap["physics_ms"], "render_cpu_ms": snap["render_cpu_ms"], "render_gpu_ms": snap["render_gpu_ms"], "prev_gpu_ms": spike_prev.get("render_gpu_ms", 0.0), "parts_us": ((scene.get("metrics") as Dictionary).get("last_us", {}) as Dictionary).duplicate(), "phases": ph_last.duplicate(), "changed": d, "phys": [snap["phys_active"], snap["phys_pairs"], snap["phys_islands"], snap["nodes"], 0.0 if rs_light else snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 1.0), 0.0 if rs_light else snappedf(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0, 1.0), snap.get("flora_us", 0)]})
	spike_prev = snap
	if times.size() < MEASURE:
		return false
	_finish_job()
	# --ablate: after the last stop, at its pose, each group hidden in turn and the render CPU measured without it
	if job + 1 >= stops.size() * hours.size() and (OS.get_cmdline_user_args().has("--ablate") or OS.get_cmdline_user_args().has("--ablate=settings") or OS.get_cmdline_user_args().has("--ablate=keys") or OS.get_cmdline_user_args().has("--ablate=ground")) and abl_i < 0:
		_ablate_start()
		return false
	_next()
	if job >= stops.size() * hours.size():
		_report()
		quit(1 if fails > 0 else 0)
		return true
	return false


## THE ABLATION (the render-CPU hunt, 2026-12-11): the groups under the scene and its anchor (and one level into the terrain
## and the water), each hidden for ABL_FRAMES after ABL_WARM, its render CPU and frame time against the baseline's (measured
## first and last, so a drift shows). A group is hidden and its processing stopped, so what falls is its drawing and its
## per-frame work (material parameters set, buffers uploaded) together
const ABL_WARM := 60
const ABL_FRAMES := 150
var abl_i := -1
var abl: Array = []                    # [name, Node3D or null for the baseline]
var abl_wait := 0
var abl_cpu: Array = []
var abl_ms: Array = []
var abl_gpu: Array = []
var abl_prims: Array = []
var abl_t := 0
var abl_res: Array = []


func _ablate_start() -> void:
	abl = [["(baseline)", null]]
	var anchor: Node3D = scene.get("anchor")
	var cands: Array = []
	for c: Node in scene.get_children():
		if c is Node3D and c != anchor and not (c is Camera3D):
			cands.append(c)
	for c: Node in anchor.get_children():
		if c is Node3D:
			cands.append(c)
			if str(c.name) in ["GodsHearthSites", "OidongHighRiftSites", "OpalValleySites", "TheodigaLevels"]:
				for k: Node in c.get_children():
					if k is Node3D:
						cands.append(k)
			# a town's parts (its furniture, gardens, lamps, stations) and its kit city's (the building MultiMeshes, the
			# lights, the doors): the city block's render CPU hunt, 2026-12-14
			if str(c.name) in ["ErehwonCity", "LakeTown", "QiblaiCity", "GihonCity"]:
				for k: Node in c.get_children():
					if k is Node3D:
						cands.append(k)
						if str(k.name) in ["Buildings", "GardenTiles", "OilfieldAndMission"]:
							for k2: Node in k.get_children():
								if k2 is Node3D:
									cands.append(k2)
			# Theodiga's (the frame holds the town, the town its parts and the villages, the buildings their kit city's); the
			# groups alone, never the batches in them (3,395 steps, over six hours)
			if str(c.name) == "TheodigaTownFrame":
				for t: Node in c.get_children():
					for k: Node in t.get_children():
						if k is Node3D:
							cands.append(k)
							if str(k.name) in ["Buildings", "TheodigaVillages"]:
								for k2: Node in k.get_children():
									if k2 is Node3D and not (k2 is CollisionObject3D or k2 is GeometryInstance3D):
										cands.append(k2)
	var abl_ground := OS.get_cmdline_user_args().has("--ablate=ground")
	if OS.get_cmdline_user_args().has("--ablate=settings"):
		cands = cands.filter(func(c: Node3D) -> bool: return str(c.name) in ["TerrainRoot", "XanaduWorld"])
	# --ablate=keys: the steps of --ablate-keys alone, each with a baseline beside it; a key named again is measured again
	# (hide:<path>[+<path>] the nodes at those paths under the anchor hidden, noshadow:<path>[+...] casting no shadow)
	# what limits the frame (2026-12-26): scale:<k> the 3D drawn at k of its size, the mesh LODs held as they were, so the
	# pixels alone fall; up:<bilinear|fsr1|fsr2>:<k> the same through that upscaler (<k> of the window; fsr2 without MSAA: it smooths over frames itself, the others with 2x); lodpx:<px> coarser meshes, so the triangles alone fall; atlas:<px> the sun's shadow map that size;
	# sunshadows no shadow from any directional light, set after the scene's own frame (sun_shadow is set back by it);
	# unshaded every surface without light. What the sun's shadows cost: shdist:<m> their reach, shblend:0 no blending between
	# the splits, shfilter:<0-5> the filter, splits2 two splits, noshadowin:<path>[+<path>] everything under those paths casting
	# none. lodin:<px>:<path>[+<path>] coarser meshes under those paths alone (<path>/<start>* as for hide). --ablate-shots: a picture of each step as it is first measured (step-<n>-<key>.png)
	var abl_keys := OS.get_cmdline_user_args().has("--ablate=keys")
	if abl_keys:
		cands = []
	if abl_ground:
		cands = cands.filter(func(c: Node3D) -> bool: return str(c.name) == "TerrainRoot")
	for c: Node3D in cands:
		if c.visible:
			abl.append([str(scene.get_path_to(c)), c])
	# the render settings, each turned off in turn (a string entry: the setting's name)
	var env: Environment = _env()
	var vp := root.get_viewport()
	var sun := _sun()
	var st := {"sdfgi": env.sdfgi_enabled if env else null, "vol_fog": env.volumetric_fog_enabled if env else null,
		"ssr": env.ssr_enabled if env else null, "ssao": env.ssao_enabled if env else null, "ssil": env.ssil_enabled if env else null,
		"glow": env.glow_enabled if env else null, "fog": env.fog_enabled if env else null, "msaa_3d": vp.msaa_3d,
		"taa": vp.use_taa, "scaling_3d": vp.scaling_3d_scale, "sun_shadow": sun.shadow_enabled if sun else null,
		"sun_mode": sun.directional_shadow_mode if sun else null, "sun_max": sun.directional_shadow_max_distance if sun else null,
		"objects_in_frame": Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)}
	print("  render state: ", JSON.stringify(st))
	results[-1]["render_state"] = st
	var keys: Array = ["sdfgi", "vol_fog", "ssr", "ssao", "ssil", "glow", "msaa", "sun_shadow", "sky_process", "root_process", "everything", "skip:super", "skip:rebase", "skip:region", "skip:air", "skip:water", "skip:town", "skip:strongbow", "skip:gate", "ground:1", "ground:2", "ground:4", "ground:8", "ground:16", "ground:31"]
	# --ablate=ground: the ground's GPU cost taken apart (2026-12-14): its five blocks switched off by the uniform and
	# compiled out, the shader cut to its base texture, the ground casting no shadow
	var keys_given := false
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--ablate-keys="):
			keys = Array(a.substr(14).split(",", false))   # (with --ablate=ground) the steps named, e.g. gshader:const24,msaa
			keys_given = true
	if abl_ground and not keys_given:
		keys = ["msaa", "msaa2", "gshader:const1", "gshader:const2", "gshader:const4", "gshader:const8", "gshader:const16", "gshader:const31", "gshader:base", "gshader:noshadow"]
	for k: String in keys:
		abl.append([k, k])
		if abl_ground or abl_keys:
			abl.append(["(baseline)", null])   # the GPU drifts up to 4 ms over a run: a baseline beside each step
	abl.append(["(baseline again)", null])
	abl_i = 0
	abl_wait = 0
	abl_cpu = []
	abl_ms = []
	abl_gpu = []
	abl_prims = []
	print("  ablating %d groups at the last stop" % (abl.size() - 2))


func _env() -> Environment:
	var sky: Object = scene.get("sky")
	if sky != null and sky.get("env") is Environment:
		return sky.get("env")
	var we := root.get_viewport().world_3d.environment if root.get_viewport().world_3d else null
	return we


func _sun() -> DirectionalLight3D:
	var sky: Object = scene.get("sky")
	return sky.get("sun") as DirectionalLight3D if sky != null else null


var abl_saved: Variant = null


## a render setting off (on = false) or back as it was (on = true); a setting's per-frame owner may set it again, so it is
## set every frame while measured
func _setting(k: String, on: bool) -> void:
	var env := _env()
	var vp := root.get_viewport()
	var sun := _sun()
	match k:
		"sdfgi":
			if env: env.sdfgi_enabled = abl_saved if on else false
		"vol_fog":
			if env: env.volumetric_fog_enabled = abl_saved if on else false
		"ssr":
			if env: env.ssr_enabled = abl_saved if on else false
		"ssao":
			if env: env.ssao_enabled = abl_saved if on else false
		"ssil":
			if env: env.ssil_enabled = abl_saved if on else false
		"glow":
			if env: env.glow_enabled = abl_saved if on else false
		"msaa":
			vp.msaa_3d = abl_saved if on else Viewport.MSAA_DISABLED
		"msaa2":
			vp.msaa_3d = abl_saved if on else Viewport.MSAA_2X
		"sunshadows":
			if on:
				_dark = false
				for lv: Array in (abl_saved as Array):
					(lv[0] as DirectionalLight3D).shadow_enabled = lv[1]
			elif not _dark:
				_dark = true
				if not RenderingServer.frame_pre_draw.is_connected(_no_sunshadows):
					RenderingServer.frame_pre_draw.connect(_no_sunshadows)
		"splits2":
			if sun: sun.directional_shadow_mode = abl_saved if on else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		_ when k.begins_with("shdist:"):
			if sun: sun.directional_shadow_max_distance = abl_saved if on else float(k.substr(7))
		_ when k.begins_with("shblend:"):
			if sun: sun.directional_shadow_blend_splits = abl_saved if on else k.substr(8) == "1"
		_ when k.begins_with("shfilter:"):
			if on or abl_wait == 0:
				RenderingServer.directional_soft_shadow_filter_set_quality(abl_saved if on else int(k.substr(9)))
		_ when k.begins_with("lodin:"):
			if on or abl_wait == 0:
				for nv: Array in (abl_saved as Array):
					if is_instance_valid(nv[0]):
						(nv[0] as GeometryInstance3D).lod_bias = nv[1] * (1.0 if on else vp.mesh_lod_threshold / float(k.get_slice(":", 1)))
		_ when k.begins_with("noshadowin:"):
			if on or abl_wait == 0:
				for nv: Array in (abl_saved as Array):
					if is_instance_valid(nv[0]):
						(nv[0] as GeometryInstance3D).cast_shadow = nv[1] if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		"unshaded":
			vp.debug_draw = abl_saved if on else Viewport.DEBUG_DRAW_UNSHADED
		_ when k.begins_with("scale:"):
			vp.scaling_3d_scale = abl_saved[0] * (1.0 if on else float(k.substr(6)))
			vp.mesh_lod_threshold = abl_saved[1] * (1.0 if on else float(k.substr(6)))
		_ when k.begins_with("up:"):
			var um := k.get_slice(":", 1)
			var uk := float(k.get_slice(":", 2))
			vp.scaling_3d_mode = abl_saved[2] if on else {"fsr1": Viewport.SCALING_3D_MODE_FSR, "fsr2": Viewport.SCALING_3D_MODE_FSR2, "bilinear": Viewport.SCALING_3D_MODE_BILINEAR}[um]
			vp.msaa_3d = abl_saved[3] if on else (Viewport.MSAA_DISABLED if um == "fsr2" else Viewport.MSAA_2X)
			vp.scaling_3d_scale = abl_saved[0] if on else uk   # of the window, whatever the look draws at
			vp.mesh_lod_threshold = abl_saved[1] * (1.0 if on else uk / float(abl_saved[0]))
		_ when k.begins_with("lodpx:"):
			vp.mesh_lod_threshold = abl_saved[1] if on else float(k.substr(6))
		_ when k.begins_with("atlas:"):
			if on or abl_wait == 0:
				RenderingServer.directional_shadow_atlas_set_size(abl_saved if on else int(k.substr(6)), true)
		"sun_shadow":
			if sun: sun.shadow_enabled = abl_saved if on else false
		"root_process":
			scene.set_process(on)
		_ when k.begins_with("hide:") or k.begins_with("noshadow:"):
			for nv: Array in (abl_saved as Array):
				if k.begins_with("hide:"):
					(nv[0] as Node3D).visible = nv[1] if on else false
				else:
					(nv[0] as GeometryInstance3D).cast_shadow = nv[2] if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_ when k.begins_with("ground:"):
			var gm: ShaderMaterial = (scene.get("region") as Object).get("mat_ground")
			gm.set_shader_parameter("perf_off", 0 if on else int(k.substr(7)))
		_ when k.begins_with("gshader:"):
			_ground_variant(k.substr(8), not on)
		_ when k.begins_with("ring:"):
			var rg: Object = scene.get("region")
			var lv_h := int(k.substr(5))
			for c_v: Variant in (rg.get("chunks") as Dictionary).values():
				var c: Dictionary = c_v
				if int(c["lv"]) == lv_h and c.get("node") is MeshInstance3D:
					(c["node"] as MeshInstance3D).visible = on
			if on:
				rg.call("_visibility")
		_ when k.begins_with("skip:"):
			var ps: Dictionary = scene.get("perf_skip")
			if on:
				ps.erase(k.substr(5))
			else:
				ps[k.substr(5)] = true
		"everything":
			scene.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
			for c: Node in scene.get_children():
				if c is Node3D and not (c is Camera3D):
					(c as Node3D).visible = on
		"sky_process":
			var sky: Node = scene.get("sky") as Node
			if sky: sky.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
		# the screen clouds (krator/sky_screen_clouds.gd, 2026-12-17): off is the sky's own march, as before
		"cloud_ta", "cloud_front", "cloud_screen":
			var sc: Object = _screen_clouds()
			if sc:
				var sv: Array = abl_saved if abl_saved is Array else [true, true]
				if k != "cloud_front":
					sc.set("ta_on", bool(sv[0]) if on else false)
				if k != "cloud_ta":
					sc.set("front_on", bool(sv[1]) if on else false)


func _screen_clouds() -> Object:
	var sky: Object = scene.get("sky")
	return sky.get("screen") if sky != null and "screen" in sky else null


## THE GROUND'S RINGS (--rings; the ground-geometry audit, 2026-12-14): per level the chunks drawn, those in the camera's
## view, their triangles (and the skirts' share), and any coarse chunk still drawn inside the finer ring's square (a
## fallback left under ground that is already built: drawn twice)
func _ring_audit() -> Dictionary:
	var rg: Object = scene.get("region")
	var cam_v: Variant = scene.get("cam")
	var planes: Array = (cam_v as Camera3D).get_frustum() if cam_v is Camera3D else []
	var ch: Dictionary = rg.get("chunks")
	var rows := {}
	for c_v: Variant in ch.values():
		var c: Dictionary = c_v
		var mi: Variant = c.get("node")
		if not (mi is MeshInstance3D) or not (mi as MeshInstance3D).is_visible_in_tree():
			continue
		var lv := int(c["lv"])
		var row: Dictionary = rows.get_or_add(lv, {"drawn": 0, "in_view": 0, "tris_in_view": 0, "skirt_tris_in_view": 0, "under_finer": 0, "under_finer_in_view": 0})
		row["drawn"] += 1
		var m := (mi as MeshInstance3D).mesh
		var tris := 0
		if m is ArrayMesh and (m as ArrayMesh).get_surface_count() > 0:
			tris = (m as ArrayMesh).surface_get_array_index_len(0) / 3
		var ab: AABB = (mi as MeshInstance3D).global_transform * m.get_aabb()
		var inside := true
		for pl: Plane in planes:
			var out := true
			for k in 8:
				if not pl.is_point_over(ab.get_endpoint(k)):
					out = false
					break
			if out:
				inside = false
				break
		# under the finer ring: its centre inside ring (lv - 1)'s square
		var under := false
		if lv > 0:
			var cm: float = rg.call("chunk_m", lv)
			var bx: Rect2 = rg.call("_ring_box", lv - 1)
			under = bx.has_point(Vector2(float(c["i"]) * cm + cm * 0.5, float(c["j"]) * cm + cm * 0.5))
		if under:
			row["under_finer"] += 1
		if inside:
			row["in_view"] += 1
			row["tris_in_view"] += tris
			row["skirt_tris_in_view"] += 2 * (4 * 65 - 4)
			if under:
				row["under_finer_in_view"] += 1
	var lvs := rows.keys()
	lvs.sort()
	var tot := 0
	for lv2: Variant in lvs:
		var r: Dictionary = rows[lv2]
		tot += int(r["tris_in_view"])
		print("    ring %d: %3d drawn, %3d in view, %8d tris in view (skirts %6d), %d drawn under the finer ring (%d in view)" % [
			int(lv2), r["drawn"], r["in_view"], r["tris_in_view"], r["skirt_tris_in_view"], r["under_finer"], r["under_finer_in_view"]])
	print("    rings: %d tris in view" % tot)
	return rows


## THE GROUND'S VARIANTS (--ablate=ground): "const31" the same shader with perf_off a constant (its five blocks compiled out,
## where the uniform only skips them and the compiler still sizes the shader for them), "base" a shader of the base texture
## alone (the floor: the ground's triangles, depth and MSAA), "noshadow" the ground's meshes casting no shadow
var _gs_orig: Shader = null
var _gs_cur := ""
var _gs_cast := {}
const GS_BASE := """shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque;
uniform sampler2D tex_base_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tex_base_tile = 1.9;
varying vec3 v_w;
void vertex() { v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() { ALBEDO = texture(tex_base_albedo, v_w.xz / tex_base_tile).rgb * 0.6; ROUGHNESS = 0.9; }
"""


func _ground_variant(kind: String, active: bool) -> void:
	var gm: ShaderMaterial = (scene.get("region") as Object).get("mat_ground")
	var want := kind if active else ""
	if want == _gs_cur or gm == null:
		return
	if _gs_orig == null:
		_gs_orig = gm.shader
	gm.shader = _gs_orig
	if _gs_cur == "farlite_off":
		(scene.get("region") as Object).call("set_far_lite", true)
	# the near build (xa_region_ground.gd THE NEAR BUILD) is off under every variant, so a variant reaches every chunk;
	# "nearlite_off" is the near build's own A/B
	var rg: Object = scene.get("region")
	if rg != null and rg.has_method("set_near_lite"):
		rg.call("set_near_lite", want == "" and not OS.get_cmdline_user_args().has("--no-near-lite"))
	for gi: Variant in _gs_cast.keys():
		if is_instance_valid(gi):
			(gi as GeometryInstance3D).cast_shadow = _gs_cast[gi]
	_gs_cast.clear()
	_gs_cur = want
	match want:
		_ when want.begins_with("const"):
			var sh := Shader.new()
			sh.code = _gs_orig.code.replace("uniform int perf_off = 0;", "const int perf_off = %d;" % int(want.substr(5)))
			gm.shader = sh
		"farlite_off":
			(scene.get("region") as Object).call("set_far_lite", false)
		"nearlite_off":
			pass   # (the near build is switched off above for every variant)
		"nodiscard":
			# the skylight hole's discard taken out (a shader with a discard can lose the GPU's early depth test, so the ground
			# would be shaded under the buildings too). Measured 2026-12-14 at city_block, water_ground and forest_edge, four
			# times each against a baseline beside it: no gain beyond the GPU's drift
			var sh4 := Shader.new()
			var a4 := "\tif (skylight_hole.z > 0.0 && length(v_w.xz - skylight_hole.xy) < skylight_hole.z) {\n\t\tdiscard;\n\t}\n"
			assert(_gs_orig.code.contains(a4))
			sh4.code = _gs_orig.code.replace(a4, "")
			gm.shader = sh4
		_ when want.begins_with("file="):
			var sh3 := Shader.new()   # another build of the ground's shader read from a file (an A/B: gshader:file=C:/.../x.gdshader)
			sh3.code = FileAccess.get_file_as_string(want.substr(5))
			gm.shader = sh3
		"base":
			var sh2 := Shader.new()
			sh2.code = GS_BASE
			gm.shader = sh2
		"noshadow":
			var tr: Node = (scene.get("anchor") as Node).get_node_or_null("TerrainRoot")
			if tr != null:
				for gi2: Node in tr.find_children("*", "GeometryInstance3D", true, false):
					_gs_cast[gi2] = (gi2 as GeometryInstance3D).cast_shadow
					(gi2 as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


var _dark := false


func _no_sunshadows() -> void:
	if _dark:
		for lv: Array in (abl_saved as Array):
			(lv[0] as DirectionalLight3D).shadow_enabled = false


func _setting_get(k: String) -> Variant:
	var env := _env()
	match k:
		"sdfgi": return env.sdfgi_enabled if env else false
		"vol_fog": return env.volumetric_fog_enabled if env else false
		"ssr": return env.ssr_enabled if env else false
		"ssao": return env.ssao_enabled if env else false
		"ssil": return env.ssil_enabled if env else false
		"glow": return env.glow_enabled if env else false
		"msaa", "msaa2": return root.get_viewport().msaa_3d
		"sunshadows": return root.find_children("*", "DirectionalLight3D", true, false).map(func(l: DirectionalLight3D) -> Array: return [l, l.shadow_enabled])
		"splits2": return _sun().directional_shadow_mode
		_ when k.begins_with("shdist:"): return _sun().directional_shadow_max_distance
		_ when k.begins_with("shblend:"): return _sun().directional_shadow_blend_splits
		_ when k.begins_with("shfilter:"): return int(KratorLook.TIERS["high"]["shadow_filter"])
		_ when k.begins_with("lodin:"):
			var ls: Array = []
			for np: String in k.get_slice(":", 2).split("+", false):
				var star := np.ends_with("*")
				var up: Node = (scene.get("anchor") as Node3D).get_node_or_null(np.get_base_dir() if star else np)
				if up == null:
					push_error("--ablate-keys: no such node %s" % np)
					continue
				var st := np.get_file().trim_suffix("*")
				for g: Node in up.get_children() if star else [up] + up.find_children("*", "GeometryInstance3D", true, false):
					if g is GeometryInstance3D and (not star or str(g.name).begins_with(st.trim_prefix("!")) != st.begins_with("!")):
						ls.append([g, (g as GeometryInstance3D).lod_bias])
			return ls
		_ when k.begins_with("noshadowin:"):
			var cs: Array = []
			for np: String in k.substr(11).split("+", false):
				var up: Node = (scene.get("anchor") as Node3D).get_node_or_null(np)
				if up == null:
					push_error("--ablate-keys: no such node %s" % np)
					continue
				for g: Node in [up] + up.find_children("*", "GeometryInstance3D", true, false):
					if g is GeometryInstance3D and (g as GeometryInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
						cs.append([g, (g as GeometryInstance3D).cast_shadow])
			return cs
		"unshaded": return root.get_viewport().debug_draw
		_ when k.begins_with("up:"):
			var uv := root.get_viewport()
			return [uv.scaling_3d_scale, uv.mesh_lod_threshold, uv.scaling_3d_mode, uv.msaa_3d]
		_ when k.begins_with("scale:") or k.begins_with("lodpx:"):
			return [root.get_viewport().scaling_3d_scale, root.get_viewport().mesh_lod_threshold]
		_ when k.begins_with("atlas:"):
			return 4096   # (xanadu/xa_look.gd "shadow_atlas")
		"sun_shadow": return _sun().shadow_enabled if _sun() else false
		"cloud_ta", "cloud_front", "cloud_screen":
			var sc: Object = _screen_clouds()
			return [sc.get("ta_on"), sc.get("front_on")] if sc else null
		_ when k.begins_with("hide:") or k.begins_with("noshadow:"):
			var out: Array = []
			for np: String in k.get_slice(":", 1).split("+", false):
				# (<path>/<start>*: the children there whose names start so, <path>/!<start>*: the others)
				if np.ends_with("*"):
					var up: Node = (scene.get("anchor") as Node3D).get_node_or_null(np.get_base_dir())
					var st := np.get_file().trim_suffix("*")
					for ch: Node in (up.get_children() if up != null else []):
						if ch is GeometryInstance3D and str(ch.name).begins_with(st.trim_prefix("!")) != st.begins_with("!") and (ch as Node3D).visible:
							out.append([ch, true, (ch as GeometryInstance3D).cast_shadow])
					continue
				var n3: Node = (scene.get("anchor") as Node3D).get_node_or_null(np)
				if n3 is Node3D and (k.begins_with("hide:") or n3 is GeometryInstance3D):
					out.append([n3, (n3 as Node3D).visible, (n3 as GeometryInstance3D).cast_shadow if n3 is GeometryInstance3D else 0])
				else:
					push_error("--ablate-keys: no such node %s" % np)
			return out
	return null


## --ablate-move: the camera walks (1.4 m/s) and turns (15 degrees a second) through each step, by the frame count at 60 a
## second, and ends it at the stop's own pose, so each step's picture is one place seen in motion: an upscaler or an
## anti-aliasing that gathers frames smears what moves, and a still camera hides it
func _ablate_move() -> void:
	var st: Array = stops[-1]
	var o: Vector2 = region.get("origin")
	var eye := Vector3(st[1].x - o.x, st[1].y, st[1].z - o.y)
	var dir := Vector3(st[2].x - o.x, st[2].y, st[2].z - o.y) - eye
	var left := float(ABL_WARM + ABL_FRAMES - abl_wait) / 60.0
	eye -= Vector3(dir.x, 0.0, dir.z).normalized() * 1.4 * left
	scene.call("_look_from", eye, eye + dir.rotated(Vector3.UP, deg_to_rad(15.0 * left)))


func _ablate_step() -> bool:
	if OS.get_cmdline_user_args().has("--ablate-move"):
		_ablate_move()
	var e: Array = abl[abl_i]
	if e[1] is String:
		if abl_wait == 0:
			abl_saved = _setting_get(e[1])
		_setting(e[1], false)
	elif abl_wait == 0 and e[1] != null:
		(e[1] as Node3D).visible = false
		(e[1] as Node3D).process_mode = Node.PROCESS_MODE_DISABLED
	abl_wait += 1
	var now := Time.get_ticks_usec()
	if abl_wait > ABL_WARM:
		var rsr := not rs_light
		abl_cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()) + RenderingServer.get_frame_setup_time_cpu() if rsr else 0.0)
		abl_ms.append(float(now - abl_t) / 1000.0)
		abl_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()) if rsr else 0.0)
		abl_prims.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) if rsr else 0.0)
	abl_t = now
	if abl_cpu.size() < ABL_FRAMES:
		return false
	var slow := 0   # the step's frames over SPIKE_MS (the stalls of a blocking call to the rendering server show here)
	for f_ms: float in abl_ms:
		if f_ms > SPIKE_MS:
			slow += 1
	abl_cpu.sort()
	abl_ms.sort()
	abl_gpu.sort()
	var cpu: float = abl_cpu[abl_cpu.size() / 2]
	var ms: float = abl_ms[abl_ms.size() / 2]
	var gpu: float = abl_gpu[abl_gpu.size() / 2]
	abl_prims.sort()
	var prims: float = abl_prims[abl_prims.size() / 2]
	abl_res.append({"group": e[0], "render_cpu_ms": snappedf(cpu, 0.01), "gpu_ms": snappedf(gpu, 0.01), "prims": int(prims), "frame_ms": snappedf(ms, 0.01), "slow": slow})
	print("    %-60s render cpu %6.2f ms  gpu %6.2f ms  frame %6.2f ms  prims %8d  slow %3d" % [str(e[0]).left(60), cpu, gpu, ms, int(prims), slow])
	if OS.get_cmdline_user_args().has("--ablate-shots") and not abl_res.slice(0, -1).any(func(x: Dictionary) -> bool: return x["group"] == e[0]):
		var shot: Image = root.get_viewport().get_texture().get_image()
		if shot != null:
			shot.save_png(out_dir.path_join("step-%02d-%s.png" % [abl_i, str(e[0]).get_slice("/", 0).validate_filename()]))
	if e[1] is String:
		_setting(e[1], true)
	elif e[1] != null:
		(e[1] as Node3D).visible = true
		(e[1] as Node3D).process_mode = Node.PROCESS_MODE_INHERIT
	abl_i += 1
	abl_wait = 0
	abl_cpu = []
	abl_ms = []
	abl_gpu = []
	abl_prims = []
	if abl_i >= abl.size():
		results[-1]["ablation"] = abl_res
		abl_i = -2
		_next()
		_report()
		quit(1 if fails > 0 else 0)
		return true
	return false


## --hide=<name>[,<name>]: those groups (a child of the scene or its anchor, by name) hidden and not processed for the whole
## run: a cost that comes and goes (one stop after another) is found by halving the groups, where --ablate measures too late
var _hid := false
func _hide_groups() -> void:
	if _hid:
		return
	_hid = true
	for a: String in OS.get_cmdline_user_args():
		# --hide-vis= only hides, --hide-proc= only stops processing: which half of a hidden group's cost it is
		if not (a.begins_with("--hide=") or a.begins_with("--hide-vis=") or a.begins_with("--hide-proc=")):
			continue
		var vis := not a.begins_with("--hide-proc=")
		var proc := not a.begins_with("--hide-vis=")
		var want := a.get_slice("=", 1).split(",")
		var anchor: Node = scene.get("anchor")
		for par: Node in [scene, anchor]:
			for c: Node in par.get_children():
				if str(c.name) in want and c is Node3D:
					if vis:
						(c as Node3D).visible = false
					if proc:
						c.process_mode = Node.PROCESS_MODE_DISABLED
					print("  hidden for the run: ", scene.get_path_to(c))


## --hide-tiles=<part>[;<part>]: the plants' tiles whose key holds a part ("ug|" the floor's clusters, "@s" the near heroes
## and their shadow casters, "@h" the hero ring, "|1@" the mid trees) hidden, each frame (the lattice makes new ones)
var _tiles_listed := false
func _hide_tiles() -> void:
	var fl: Object = scene.get("flora")
	if fl == null:
		return
	for a: String in OS.get_cmdline_user_args():
		if not a.begins_with("--hide-tiles="):
			continue
		var want := a.get_slice("=", 1).split(";")
		var pools: Dictionary = fl.get("tile_pools")
		if not _tiles_listed and times.size() == 1:
			_tiles_listed = true
			var in_pool := {}
			for tk: String in pools.keys():
				for m: Variant in (pools[tk] as Array):
					in_pool[m] = true
			var other := {}
			for c: Node in (fl as Node).get_children():
				if not in_pool.has(c):
					var k := "%s %s vis=%s" % [c.get_class(), str(c.name).left(18), str((c as Node3D).visible if c is Node3D else "-")]
					other[k] = int(other.get(k, 0)) + 1
			print("  flora children outside the tiles: ", JSON.stringify(other))
		for tkey: String in pools.keys():
			for w: String in want:
				if tkey.contains(w):
					for m: Variant in (pools[tkey] as Array):
						(m as Node3D).visible = false


func _next() -> void:
	_hide_groups()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--flora-stall-test=") and scene.get("flora") != null:
			(scene.get("flora") as Node).set_meta("perf_stall_us", int(a.get_slice("=", 1)))
	job += 1
	wait = 0
	times = []
	if job >= stops.size() * hours.size():
		return
	var st: Array = stops[job / hours.size()]
	var hr: float = hours[job % hours.size()]
	var eye: Vector3 = st[1]
	var at: Vector3 = st[2]
	scene.call("jump_to", eye.x, eye.z, eye.y - _h(eye.x, eye.z), false)
	settling = true
	settle_frames = 0
	settle_t0 = Time.get_ticks_msec()
	lib_t0 = settle_t0
	lib_told = settle_t0
	var o: Vector2 = region.get("origin")
	scene.set("walk_mode", false)
	scene.call("_look_from", Vector3(eye.x - o.x, eye.y, eye.z - o.y), Vector3(at.x - o.x, at.y, at.z - o.y))
	var sky: Object = scene.get("sky")
	sky.set("hour", hr)
	sky.call("_update")
	var host: Object = scene.get("host")
	if host != null:
		host.call("set_chrome", false)


## --lplant[=<radius m>]: KLPLANT's bushes (krator/lplant/README.md) in a disc round the stop's eye (40 m by default), on the
## region's ground and off its lakes, under the scene's anchor; the stop's earlier field is dropped. The gate then holds the
## new plants to the same 50 fps (the brief of 2026-12-15). KRATOR_LPLANT_GRAFT grafts twigs onto the kits' trees as well
var lplant_field: Node3D = null


func _lplant_place(st: Array) -> void:
	var r := -1.0
	for a: String in OS.get_cmdline_user_args():
		if a == "--lplant":
			r = 40.0
		elif a.begins_with("--lplant="):
			r = float(a.get_slice("=", 1))
	if r <= 0.0:
		return
	if lplant_field != null:
		lplant_field.free()
	var eye: Vector3 = st[1]
	var f: Node3D = preload("res://krator/lplant/lplant_field.gd").new()
	f.name = "LPlantField"
	var rg := region
	f.call("setup", "bush", 7, Vector2(eye.x, eye.z), r, func(x: float, z: float) -> float: return float(rg.call("height_at", x, z)),
		func(x: float, z: float) -> bool: return not (rg.call("lake_at", x, z) as Dictionary).is_empty())
	(scene.get("anchor") as Node3D).add_child(f)
	f.call("rebuild")
	lplant_field = f
	print("  lplant: %s" % JSON.stringify(f.get("stats")))


## the plants and the sward round the stop standing (01-FLORA-AIR-PLAN.md P5: the gate is measured with them on). The library
## reads on a worker (2.7 s warm, 12 s cold) and the sward builds on one: a stop measured before them measures a bare world
## (perf1, 2026-12-07: every stop passed with no tree or blade drawn)
## the settlements whose detail radius holds the eye and that are not built yet: the lake towns (each town's mount_r), the
## single-site mounts (Pher, Thalaba, Erehwon, Caves of Ice) and the south sites. The gate's settle (ground and life) does not
## wait for them and the mounts build one a task as the eye nears, so a stop measured whichever had finished (door_transition
## 1,009 or 4,237 draws run to run). They are counted, not built: mount_now on the main thread waits on a mount's in-flight
## pack task, which hung the gate at its first stop (2026-12-13)
func _towns_pending() -> int:
	var cam_v: Variant = scene.get("cam")
	if not (cam_v is Camera3D):
		return 0
	var cg: Vector3 = (cam_v as Camera3D).global_position
	var n := 0
	var lt: Variant = scene.get("lake_towns")
	if lt != null:
		for T_v: Variant in ((lt as Object).get("towns") as Array):
			var T: Dictionary = T_v
			if T["node"] == null and not bool(T.get("failed", false)) \
					and float((lt as Object).call("_centre_global", T).distance_to(cg)) < float(T["mount_r"]):
				n += 1
	for k: String in ["pher_mount", "thalaba_mount", "erehwon_mount", "caves_of_ice_mount", "qiblai_mount", "gihon_mount"]:
		var m: Variant = scene.get(k)
		if m != null and (m as Object).get("node") == null and not bool((m as Object).get("_failed")) \
				and float((m as Object).call("distance_to", cg)) < float((m as Object).get("mount_r")):
			n += 1
	var tt_m: Variant = scene.get("twins_tubes_mount")
	if tt_m != null:
		if bool((tt_m as Object).call("is_busy")):
			n += 1
		var tt_mounted: Dictionary = (tt_m as Object).get("mounted")
		var cam_sc: Vector2 = (tt_m as Object).call("_cam_to_scene2", cg)
		for L_v: Variant in ((tt_m as Object).get("legs") as Array):
			var L: Dictionary = L_v
			if not tt_mounted.has(str(L["id"])) and float((tt_m as Object).call("_leg_distance", L, cam_sc)) < minf(float(L.get("mount_r", 3800.0)), 1800.0):
				n += 1
	var tm: Variant = scene.get("theodiga_mount")
	if tm == null:
		var anc: Variant = scene.get("anchor")
		var dw: Node3D = (anc as Node3D).get_node_or_null("TheodigaDam") if anc is Node3D else null
		if dw != null and dw.has_meta("town_mount"):
			tm = dw.get_meta("town_mount")
	if tm != null and (tm as Object).get("node") == null and not bool((tm as Object).get("_failed")) \
			and float((tm as Object).call("distance_to", cg)) < float((tm as Object).get("mount_r")):
		n += 1
	var lw_n: Variant = scene.get("lightwall_mount")
	if lw_n != null and (lw_n as Object).get("node") == null and not bool((lw_n as Object).get("_failed")) \
			and float((lw_n as Object).call("distance_to", cg)) < float((lw_n as Object).get("mount_r")):
		n += 1
	var sm: Variant = scene.get("south_sites_mount")
	if sm != null:
		for S_v: Variant in ((sm as Object).get("sites") as Array):
			var S: Dictionary = S_v
			if S["node"] == null and not bool(S.get("failed", false)) \
					and float((sm as Object).call("_centre_global", S).distance_to(cg)) < float(S["mount_r"]):
				n += 1
	return n


## the plants' library is still being read, or Oidong's and the High Rift's part of it
func _lib_reading() -> bool:
	var fl: Object = scene.get("flora")
	return fl != null and (bool(fl.call("loading")) or int(fl.get("_oh_task")) != -1)


func _life_settled() -> bool:
	var fl: Object = scene.get("flora")
	if fl != null and bool(fl.call("stale")):
		return false
	var gr: Object = scene.get("grass")
	if gr != null and (int(gr.get("_task_id")) >= 0 or not (gr.get("_staged_res") as Dictionary).is_empty()):
		return false
	return true


func _life() -> Dictionary:
	var d := {}
	var fl: Object = scene.get("flora")
	if fl != null:
		var c: Dictionary = fl.get("counts")
		d["trees"] = int(c.get("trees", 0))
		d["clusters"] = int(c.get("clusters", 0))
		d["lib_ok"] = bool(fl.get("lib_ok"))
		# each node on the foliage and bark shaders takes 16 slots of the instance-uniform buffer (65536 by default): an
		# overflow draws nothing of the newest nodes and only prints an error, so the gate watches the count
		d["nodes"] = (fl as Node).get_child_count()
	var gr: Object = scene.get("grass")
	if gr != null:
		var g: Dictionary = gr.get("last_counts")
		d["blades"] = int(g.get("near", 0)) + int(g.get("mid", 0)) + int(g.get("far", 0))
	return d


## THE PLANTS' MAIN-THREAD WORK after a jump (the coordinator, 2026-12-11): the flora's _process may take no more than
## FLORA_US_MAX in any measured frame (its lattice is built on a worker; a build or swap on the main thread would show here).
## The negative: --flora-stall-test=<us> makes the flora busy-wait that long a frame, and the stop must fail
const FLORA_US_MAX := 3000
var flora_us_max := 0


func _finish_job() -> void:
	var st: Array = stops[job / hours.size()]
	var hr: float = hours[job % hours.size()]
	var s := times.duplicate()
	s.sort()
	var p50: float = s[s.size() / 2]
	var p99: float = s[int(s.size() * 0.99)]
	var fps := 1000.0 / p50
	var dc := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var name := "%s-%02d%02d" % [str(st[0]), int(hr), int(round(fmod(hr, 1.0) * 60.0))]
	var img: Image = root.get_viewport().get_texture().get_image()
	if img != null:   # (headless: no image; a --groups split still counts)
		img.save_png(out_dir.path_join(name + ".png"))
	# a window that stops drawing (occluded, minimised) still ticks: its frame times and shots mean nothing
	var drawn := Engine.get_frames_drawn() - drawn0
	var flora_ok := flora_us_max <= FLORA_US_MAX
	if not flora_ok:
		print("FLORA %s %.2f h: the plants' main-thread work reached %d us in a frame (at most %d)" % [str(st[0]), hr, flora_us_max, FLORA_US_MAX])
	var fl_o: Object = scene.get("flora")
	var lib_there := fl_o == null or bool(fl_o.get("lib_ok"))
	if not lib_there:
		print("PLANTS %s %.2f h: the plants' library was not read: this figure leaves the trees out" % [str(st[0]), hr])
	var good := fps >= GATE_FPS and drawn >= int(MEASURE * 0.95) and flora_ok and lib_there
	if not good:
		fails += 1
	var rs: Dictionary = region.get("stats")
	results.append({"stop": st[0], "hour": hr, "fps_p50": snappedf(fps, 0.1), "ms_p50": snappedf(p50, 0.01), "ms_p99": snappedf(p99, 0.01),
		"draw_calls": dc, "primitives": prims, "chunks": int(rs.get("ground_chunks", 0)), "shot": name + ".png", "frames_drawn": drawn, "pass": good,
		"life": _life(), "flora_us_max": flora_us_max, "spikes": spikes.duplicate()})
	flora_us_max = 0
	for sp: Dictionary in spikes:
		print("    spike frame %d: %.1f ms phases %s (gpu %.1f ms) %s" % [int(sp["frame"]), float(sp["ms"]), JSON.stringify(sp["phases"]), float(sp["render_gpu_ms"]), JSON.stringify(sp["changed"])])
	spikes = []
	if OS.get_cmdline_user_args().has("--rings"):
		results[-1]["rings"] = _ring_audit()
	var sn := _snap()
	results[-1]["render_gpu_ms"] = sn["render_gpu_ms"]
	results[-1]["render_cpu_ms"] = sn["render_cpu_ms"]
	# --groups: the drawn load split by group (tests/perf_groups.gd), the largest first
	if OS.get_cmdline_user_args().has("--groups") and ResourceLoader.exists("res://tests/perf_groups.gd"):
		var G: Dictionary = (load("res://tests/perf_groups.gd") as GDScript).call("count", scene)
		results[-1]["groups"] = G
		var ks: Array = G.keys()
		ks.sort_custom(func(x: String, y: String) -> bool: return int(G[x]["surfaces"]) > int(G[y]["surfaces"]))
		for k: String in ks.slice(0, 14):
			print("      %-34s %5d nodes %6d surfaces %8d instances %6d shadow" % [k, G[k]["nodes"], G[k]["surfaces"], G[k]["instances"], G[k]["shadow_surfaces"]])
	print("%s  %-16s %5.2f h  %6.1f fps (p50 %.2f ms, 1%% worst %.2f ms; gpu %.1f ms, render cpu %.1f ms)  %d draws, %d prims, %d of %d frames drawn" % ["PASS" if good else "FAIL", str(st[0]), hr, fps, p50, p99, float(sn["render_gpu_ms"]), float(sn["render_cpu_ms"]), dc, prims, drawn, MEASURE])


func _report() -> void:
	var doc := {"probe": "godot/tests/xanadu_open_perf.gd", "gate_fps": GATE_FPS, "adapter": RenderingServer.get_video_adapter_name(),
		"size": [root.get_viewport().get_visible_rect().size.x, root.get_viewport().get_visible_rect().size.y], "results": results}
	var f := FileAccess.open(out_dir.path_join("perf.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(doc, " "))
	f.close()
	print("xanadu_open_perf: %d of %d stops-and-hours at >= %.0f fps; %s" % [results.size() - fails, results.size(), GATE_FPS, out_dir.path_join("perf.json")])
