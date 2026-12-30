extends SceneTree
## Skywatch's sim audit (godot/skywatch/AUDIT-PLAN.md), headless:
##   godot --headless --path godot --script res://tests/skywatch_sim_audit_test.gd '--' --days=2 [--out=<dir>] [--warn-only]
## Every citizen and every good is followed a sim minute at a time through whole days, and checked: citizens walk, never
## jump, get to work, sleep in beds at home, eat, drink, shop and keep company; goods change hands only between holders
## that stand together, are never lost, are used where they are used and lie in containers they fit. The tracer only reads
## the sim (and its read-only helpers): the sim does what it would do without it. Logs go to --out (CSV).

const KItemsS := preload("res://krator/items/kitems.gd")
const KInventoryS := preload("res://krator/items/kinventory.gd")

# ---- the rules' numbers (AUDIT-PLAN.md; the owner may move them) ----
static var WALK_M_PER_MIN: float = KGamePace.town_m_per_min()                     # the one town pace (RECONCILE step 2)
static var CART_M_PER_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_CART_MPS)
static var TELEPORT_M: float = 1.25 * WALK_M_PER_MIN + 3.0        # C1
static var CART_TELEPORT_M: float = 1.25 * CART_M_PER_MIN + 3.0
const HOP_M := 4.0                                     # C2
const CART_HOP_M := 6.0
const PATH_RATIO := 3.0                                # C3
const COMMUTE_WARN_M := 800.0                          # C4
const COMMUTE_FAIL_M := 1200.0
const ERRAND_M := 600.0                                # C5
const STUCK_TICKS := 10                                # C6a
const LATE_TICKS := 2.0                                # C6b
const LONG_TASK_MIN := 720.0                           # C6c
## C6d: a walk longer than 2.4 km (30 minutes at the old pace's 80 m a game minute): kept as that distance on the one pace
## (RECONCILE step 2), where any walk past 130 m takes 30 game minutes
static var LONG_WALK_MIN: float = 2400.0 / WALK_M_PER_MIN
const WORK_MIN_DAY := 240.0                            # C7
const SLEEP_MIN_DAY := 300.0                           # C8
const MEALS_DAY := 2                                   # C9
const DRINKS_DAY := 1
const NEED_MAX := 95.0
const SOCIAL_SHARE := 0.80                             # C10
const SHOP_WITHIN_MIN := 1440.0                        # C11
## C11, I6: shopping reaches the larder within 90 minutes (180 hoarded) of other business, and the walk home from the shop:
## at the old pace the walk was minutes; at the one pace a farmhouse's is two hours
const BAG_HOME_MIN := 90.0
const BAG_MAX_MIN := 180.0                             # I6
## C13: as long as a cart may be unloaded (the sim's CART_UNLOAD_MIN, after which its drover shifts the rest himself), and three minutes: a
## quarter of an hour at the old pace, when the porters walked 80 m a game minute and were back in 12
static var CART_STAND_LADEN_MIN: int = ceili(float((load("res://skywatch/sw_sim_layer.gd") as Script).get("CART_UNLOAD_MIN"))) + 3
const HAND_M := 12.0                                   # I2, I3
const CART_HAND_M := 25.0                              # a cart's bay to the store it serves: a drover's carry across its yard
const CARAVAN_HAND_M := 60.0                           # a caravan's wagons in their lane to its own depot
const RESIDUAL := 1e-3                                 # I1
const EPS := 1e-4

const ERRAND_ACTS := ["EAT", "DRINK", "BUY", "SOCIALIZE", "RELAX", "CONTEMPLATE"]
const PORTER_ROLE := "Mesa Undercroft Porter"
const TRADE_TOOLS := ["msh_xanadu_spear", "msh_xanadu_oval_shield", "sickle", "hoe", "pruning_shears", "mortar_pestle", "axe", "saw",
	"goad", "hammer", "smith_tongs", "shuttle", "baker_peel", "censer", "quill", "abacus_ledger", "brass_spyglass", "brass_astrolabe"]

var sw: Node3D = null
var sim: Node3D = null
var frame := 0
var days := 2
var out_dir := "user://skywatch_audit"
var warn_only := false
var cart_prev_pids: Dictionary = {}     # cart index -> its places a tick ago
var cart_cur_pids: Dictionary = {}
# rules whose findings are fixed: these fail the test even with --warn-only, so nothing slips back
const LOCKED := ["C1 teleport", "C1 cart teleport", "C3 route", "C4 commute", "C5 errand", "C6a stuck walking", "C6b overdue task",
	"C6c long task", "C6d long walk", "C7 work", "C8 off bed", "C8 housed past beds", "C9 meals", "C9 need", "C10 social", "C11 no shopper", "C11 bag slow home", "C12 tool off work", "C12 tool astray",
	"C12 empty-handed", "C12 tool not held", "C12 item undrawn", "C13 porter idle", "C13 cart stands laden", "I1 lost", "I2 teleport", "I4 no containers", "I4 over containers", "I5 cart over", "I5 wagon over", "I6 over lift", "I6 bag hoarded", "I7 conjured"]
var locked_failed := 0
var passed := 0
var failed := 0
var warned := 0
var summary: Dictionary = {}

var cits: Array = []
var places: Dictionary = {}
var carts: Array = []
var caravans: Array = []
var ledger: Dictionary = {}
var goods: Array = []
var place_pts: Dictionary = {}        # pid -> Array[Vector3] (door, centre, spots)
var bay_pts: Dictionary = {}          # pid -> its cart bays' positions
var last_act: Array = []              # each citizen's act and place in the tick before (a meal is booked as the task ends)
var last_place: Array = []
var bedless_homes: Dictionary = {}    # home with no bed spots and no walkable interior -> sleeper minutes (drawn hidden indoors)
var recipe_out: Dictionary = {}       # pid -> {good: true}

# logs
var f_cit: FileAccess
var f_veh: FileAccess
var f_items: FileAccess
var f_xfer: FileAccess
var f_ev: FileAccess

# per citizen state
var prev_pos: Array = []
var was_pos: Array = []                # each citizen's position a tick ago (a load handed over as a task ends is handed where it stood)
var prev_moving: Array = []
var prev_task: Array = []
var stuck_run: Array = []
var run_key: Array = []
var run_start: Array = []
var bag_since: Array = []
var bag_walk: Array = []          # the walk home from where the bag was taken, game minutes
var day_acc: Array = []             # [ci][day] -> {work, sleep_bed, sleep_off, sleep_away, meals0, drinks0, ...}
var social_out: Array = []
var porter_loaded: Array = []       # [ci][day] -> bool
var hand_by_role: Dictionary = {}   # role -> {item: minutes}
var undrawn_items: Dictionary = {}  # item -> minutes held
var tool_mismatch: Dictionary = {}  # role -> "owned X, held Y"
var kit_roles: Dictionary = {}  # roles whose people own a work kit

# offenders: rule -> Array of [score, text]
var off: Dictionary = {}

# items
var prev_hold: Dictionary = {}      # holder -> {good: qty}
var prev_ledger: Dictionary = {}    # flow -> {good: qty}
var xfer_tot: Dictionary = {}       # kind -> units
var xfer_kg: Dictionary = {}
var teleport_by_route: Dictionary = {}   # "from>to good" -> [n, units, max m]
var remote_consume: Dictionary = {}      # "place good" -> units
var conjured: Dictionary = {}            # "holder good" -> units
var hh_short_since: Dictionary = {}      # home pid -> minute it fell under 1.8 days
var cart_stand: Array = []
var prev_cart_pos: Array = []
var cart_was_pos: Array = []
var prev_cart_moving: Array = []
var item_lives: Dictionary = {}          # chosen trace subjects -> lines
var watch_cits: Array = []
var t0_min := 0.0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--days="):
			days = maxi(1, int(a.substr(7)))
		elif a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a == "--warn-only":
			warn_only = true
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func _process(_dt: float) -> bool:
	frame += 1
	if sw == null:
		return false
	var s: Variant = sw.get("sim_layer")
	if not (s is Node3D) or ((s as Node3D).get("citizens") as Array).is_empty() or frame < 6:
		if frame > 20000:
			print("FAIL  the scene never built its sim")
			quit(1)
			return true
		return false
	sim = s
	sw.set("clock_rate", 0.0)
	sw.set_process(false)
	sim.set_process(false)
	var t_wall := Time.get_ticks_msec()
	_run()
	print("      wall time of the audit: %.0f s" % (float(Time.get_ticks_msec() - t_wall) / 1000.0))
	var mv: Dictionary = (sim.get("metrics") as Dictionary).get("mover", {})
	if not mv.is_empty():
		print("      mover: %d catch-ups (max %.0f m, mean %.0f m), warps %s; e.g. %s" % [int(mv["catchups"]), float(mv["catchup_m_max"]), float(mv["catchup_m_mean"]), str(mv["warps"]), ", ".join(PackedStringArray(mv["examples"]))])
	print("skywatch_sim_audit_test: %d passed, %d failed, %d warnings" % [passed, failed, warned])
	quit(0 if (failed == 0 or (warn_only and locked_failed == 0)) else 1)
	return true


# ======================================================================================================================
# the run
# ======================================================================================================================

func _run() -> void:
	cits = sim.get("citizens")
	places = sim.get("places")
	carts = sim.get("carts")
	caravans = sim.get("caravans")
	ledger = sim.get("ledger")
	goods = sim.get("ALL_GOODS")
	for pid: String in places:
		var p: Dictionary = places[pid]
		var pts: Array = [p["door"], p["pos"]]
		for sp: Variant in (p["spots"] as Array):
			pts.append(sp)
		place_pts[pid] = pts
		var outs: Dictionary = {}
		for g: Variant in ((p["recipe"] as Dictionary).get("out", {}) as Dictionary):
			outs[str(g)] = true
		recipe_out[pid] = outs

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	f_cit = _open("citizens.csv", "t,idx,x,y,z,act,place,moving,hidden,arrived,hand_r,hand_l,carry_good,carry_kg")
	f_veh = _open("vehicles.csv", "t,id,x,y,z,state,place,good,qty")
	f_items = _open("items.csv", "t,good,holder,delta,qty,x,y,z")
	f_xfer = _open("transfers.csv", "t,good,qty,from,to,dist_m,kind")
	f_ev = _open("events.csv", "t,idx,old_act,old_place,new_act,new_place,path_m,straight_m,route,walk_min")

	# the clock: 22:00 of the scene's day, two settling hours untraced, then midnight to midnight
	var day0: float = floorf(float(sim.get("_current_sky_day")))
	sim.call("jump_to_clock", day0, 22.0)
	for _i: int in range(120):
		sim.call("step_minutes", 1.0)
	t0_min = float(sim.get("sim_minute"))
	print("      traced from day %.0f %02d:%02d for %d days; %d citizens, %d places, %d carts, %d caravans" % [floorf(t0_min / 1440.0),
		int(fposmod(t0_min, 1440.0) / 60.0), int(fposmod(t0_min, 60.0)), days, cits.size(), places.size(), carts.size(), caravans.size()])

	_init_state()
	_check_commutes()
	var ticks: int = days * 1440
	var t_wall := Time.get_ticks_msec()
	for tick: int in range(ticks):
		sim.call("step_minutes", 1.0)
		var t: float = float(sim.get("sim_minute"))
		var d_i: int = clampi(int(floorf((t - t0_min - 0.5) / 1440.0)), 0, days - 1)
		_observe_citizens(t, d_i)
		_observe_vehicles(t)
		_observe_items(t)
		if tick % 60 == 59:
			_observe_hourly(t)
		if tick % 360 == 359:
			print("      ... %d of %d minutes (%.0f s)" % [tick + 1, ticks, float(Time.get_ticks_msec() - t_wall) / 1000.0])
	var t_end: float = float(sim.get("sim_minute"))
	_close_runs(t_end)
	for fa: FileAccess in [f_cit, f_veh, f_items, f_xfer, f_ev]:
		fa.close()
	_judge(t_end)
	_negatives()
	var sf := FileAccess.open(out_dir.path_join("summary.json"), FileAccess.WRITE)
	sf.store_string(JSON.stringify(summary, "  "))
	sf.close()
	print("      logs in ", ProjectSettings.globalize_path(out_dir))


func _open(name: String, header: String) -> FileAccess:
	var fa := FileAccess.open(out_dir.path_join(name), FileAccess.WRITE)
	fa.store_line(header)
	return fa


func _init_state() -> void:
	var n: int = cits.size()
	for arr: Array in [prev_pos, prev_moving, prev_task, stuck_run, run_key, run_start, bag_since, bag_walk, day_acc, social_out, porter_loaded, cart_stand]:
		arr.clear()
	for ci: int in range(n):
		var c: Dictionary = cits[ci]
		prev_pos.append(c["pos"])
		was_pos.append(c["pos"])
		prev_moving.append(bool(c["moving"]))
		prev_task.append(_task_sig(c))
		last_act.append(str(c["act"]))
		last_place.append(str(c["place_id"]))
		stuck_run.append(0)
		run_key.append(str(c["act"]) + "|" + str(c["place_id"]))
		run_start.append(t0_min)
		bag_since.append(-1.0 if (c.get("bag", {}) as Dictionary).is_empty() else t0_min)
		bag_walk.append(_walk_home_min(c))
		var per_day: Array = []
		for _d: int in range(days):
			per_day.append({"work": 0.0, "sleep_bed": 0.0, "sleep_off": 0.0, "sleep_away": 0.0, "meals": 0, "drinks": 0, "max_eat": 0.0, "max_drink": 0.0,
				"meals0": -1, "drinks0": -1})
		day_acc.append(per_day)
		social_out.append(false)
		var pl: Array = []
		for _d2: int in range(days):
			pl.append(false)
		porter_loaded.append(pl)
	for ki: int in range(carts.size()):
		cart_stand.append(0)
		prev_cart_pos.append((carts[ki] as Dictionary)["pos"])
		cart_was_pos.append((carts[ki] as Dictionary)["pos"])
		prev_cart_moving.append(bool((carts[ki] as Dictionary).get("moving", false)))
	prev_hold = _holders()
	prev_ledger = _ledger_copy()
	# who to follow for the day-in-the-life traces: one of each of a few trades
	var want_roles: Array = []
	for ci2: int in range(n):
		var r: String = str((cits[ci2] as Dictionary)["role"])
		var key: String = ""
		for kw: String in ["Porter", "Baker", "Farmer", "Smith", "Astronomer", "Guard", "Weaver", "Stallholder"]:
			if r.contains(kw):
				key = kw
				break
		if (cits[ci2] as Dictionary)["dependant"]:
			key = "dependant"
		if key != "" and not want_roles.has(key):
			want_roles.append(key)
			watch_cits.append(ci2)
	watch_cits.append(1)   # Ambro


func _task_sig(c: Dictionary) -> String:
	return "%s|%s|%.3f|%.3f" % [str(c["act"]), str(c["place_id"]), float(c["travel_start_min"]), float(c["task_end_min"])]


func _off(rule: String, score: float, text: String) -> void:
	if not off.has(rule):
		off[rule] = []
	(off[rule] as Array).append([score, text])


func _cid(ci: int) -> String:
	var c: Dictionary = cits[ci]
	return "%s (%s, %s)" % [str(c["id"]), str(c["name"]), str(c["role"])]


static func _hm(t: float) -> String:
	return "d%d %02d:%02d" % [int(floorf(t / 1440.0)), int(fposmod(t, 1440.0) / 60.0), int(fposmod(t, 60.0))]


static func _v(p: Vector3) -> String:
	return "(%.1f, %.1f, %.1f)" % [p.x, p.y, p.z]


# ======================================================================================================================
# citizens
# ======================================================================================================================

func _nav_len(src_pid: String, dst_pid: String) -> Dictionary:
	var sp: Dictionary = places[src_pid]
	var dp: Dictionary = places[dst_pid]
	if src_pid == dst_pid:
		return {"m": 0.0, "route": true}
	var route: Array = sim.call("find_nav_route", str(sp["nav_id"]), str(dp["nav_id"]), false)
	var pts: Array = [sp["door"]]
	var nav: Dictionary = sim.get("nav_nodes")
	for nid: Variant in route:
		pts.append((nav[str(nid)] as Dictionary)["pos"])
	pts.append(dp["door"])
	var m := 0.0
	for i: int in range(1, pts.size()):
		m += (pts[i - 1] as Vector3).distance_to(pts[i] as Vector3)
	return {"m": m, "route": not route.is_empty(), "straight": (sp["door"] as Vector3).distance_to(dp["door"] as Vector3)}


func _check_commutes() -> void:
	var lens: Array = []
	for ci: int in range(cits.size()):
		var c: Dictionary = cits[ci]
		var w: String = str(c["work_id"])
		if w == "" or not places.has(w):
			continue
		var r: Dictionary = _nav_len(str(c["home_id"]), w)
		lens.append(float(r["m"]))
		if float(r["m"]) > COMMUTE_WARN_M:
			_off("C4 commute" if float(r["m"]) > COMMUTE_FAIL_M else "C4w commute", float(r["m"]), "%s home %s to work %s: %.0f m by the ways (%.0f m straight)" % [_cid(ci), str(c["home_id"]), w, float(r["m"]), float(r["straight"])])
		if not bool(r["route"]) and str(c["home_id"]) != w:
			_off("C3 route", 0.0, "%s: no nav route home %s to work %s" % [_cid(ci), str(c["home_id"]), w])
	lens.sort()
	if not lens.is_empty():
		summary["commute_m"] = {"n": lens.size(), "median": lens[lens.size() / 2], "p90": lens[int(lens.size() * 0.9)], "max": lens[-1]}


func _observe_citizens(t: float, d_i: int) -> void:
	var lines := PackedStringArray()
	var hold_fn: Callable = Callable(sim, "_hold_spec_for_citizen")
	for ci: int in range(cits.size()):
		var c: Dictionary = cits[ci]
		var pos: Vector3 = c["pos"]
		var moving: bool = bool(c["moving"])
		var act: String = str(c["act"])
		var pid: String = str(c["place_id"])
		var arrived: bool = t >= float(c["travel_end_min"])
		var hidden: bool = bool(c.get("hidden", false))
		var d: float = pos.distance_to(prev_pos[ci] as Vector3)

		# C1, C2: never a jump
		if d > TELEPORT_M:
			_off("C1 teleport", d, "%s at %s: %.0f m in a minute, %s to %s (%s at %s)" % [_cid(ci), _hm(t), d, _v(prev_pos[ci]), _v(pos), act, pid])
		elif not moving and not bool(prev_moving[ci]) and d > HOP_M and _task_sig(c) == str(prev_task[ci]):
			_off("C2 hop", d, "%s at %s: %.1f m while standing, %s to %s (%s at %s)" % [_cid(ci), _hm(t), d, _v(prev_pos[ci]), _v(pos), act, pid])

		# a new task: the event, C3, C5, C6d
		var sig: String = _task_sig(c)
		if sig != str(prev_task[ci]):
			var old: PackedStringArray = str(prev_task[ci]).split("|")
			var pts: Array = c["path_pts"]
			var path_m: float = float(c["path_total_m"])
			var straight: float = (pts[0] as Vector3).distance_to(pts[-1] as Vector3) if pts.size() >= 2 else 0.0
			var src_pid: String = old[1]
			var route_ok: bool = src_pid == pid or pts.size() > 2
			var walk_min: float = float(c["travel_end_min"]) - float(c["travel_start_min"])
			f_ev.store_line("%.0f,%d,%s,%s,%s,%s,%.1f,%.1f,%d,%.2f" % [t, ci, old[0], src_pid, act, pid, path_m, straight, int(route_ok), walk_min])
			if not route_ok:
				_off("C3 route", straight, "%s at %s: %s to %s with no nav route (straight %.0f m)" % [_cid(ci), _hm(t), src_pid, pid, straight])
			elif straight > 20.0 and path_m > PATH_RATIO * straight:
				_off("C3 detour", path_m / straight, "%s at %s: %s to %s, path %.0f m for %.0f m straight" % [_cid(ci), _hm(t), src_pid, pid, path_m, straight])
			if ERRAND_ACTS.has(act) and pid != str(c["home_id"]) and path_m > ERRAND_M:
				_off("C5 errand", path_m, "%s at %s: %s at %s, %.0f m from %s" % [_cid(ci), _hm(t), act, pid, path_m, src_pid])
			if walk_min > LONG_WALK_MIN:
				_off("C6d long walk", walk_min, "%s at %s: %.0f min to %s (%.0f m)" % [_cid(ci), _hm(t), walk_min, pid, path_m])
			if not moving and pts.size() < 2 and d > HOP_M:
				_off("C2 in-place", d, "%s at %s: a new task (%s) in %s set it %.1f m away with no walk" % [_cid(ci), _hm(t), act, pid, d])
			if watch_cits.has(ci):
				_life("cit %d" % ci, "%s  %s at %s (%.0f m, %.1f min walk)" % [_hm(t), act, pid, path_m, walk_min])
			prev_task[ci] = sig

		# C6a, C6b, C6c: never stuck
		if moving and d < 0.2:
			stuck_run[ci] = int(stuck_run[ci]) + 1
			if int(stuck_run[ci]) == STUCK_TICKS:
				_off("C6a stuck walking", 0.0, "%s at %s: walking with no progress for %d min at %s (%s to %s)" % [_cid(ci), _hm(t), STUCK_TICKS, _v(pos), act, pid])
		else:
			stuck_run[ci] = 0
		var late: float = t - float(c["task_end_min"])
		if late > LATE_TICKS:
			_off("C6b overdue task", late, "%s at %s: %s at %s %.0f min past its end" % [_cid(ci), _hm(t), act, pid, late])
		var rk: String = act + "|" + pid
		if rk != str(run_key[ci]):
			_close_run(ci, t)
			run_key[ci] = rk
			run_start[ci] = t

		# day accounts: C7, C8, C9, C10
		var acc: Dictionary = (day_acc[ci] as Array)[d_i]
		if int(acc["meals0"]) < 0:
			acc["meals0"] = int(c.get("meals_count", 0))
			acc["drinks0"] = int(c.get("drinks_count", 0))
		acc["meals"] = int(c.get("meals_count", 0)) - int(acc["meals0"])
		acc["drinks"] = int(c.get("drinks_count", 0)) - int(acc["drinks0"])
		var needs: Dictionary = c["needs"]
		acc["max_eat"] = maxf(float(acc["max_eat"]), float(needs["eat"]))
		acc["max_drink"] = maxf(float(acc["max_drink"]), float(needs["drink"]))
		var is_porter: bool = str(c["role"]) == PORTER_ROLE
		# (a hero's work is wherever the hero works; the High Priest's is his contemplation)
		if (act == "WORK" or (act == "CONTEMPLATE" and str(c.get("hero_kind", "")) == "ambro")) and arrived and (pid == str(c["work_id"]) or bool(c.get("is_hero", false)) or (is_porter and pid in ["sw_mesa_cliff_vault", "sw_mesa_optics_cellar", "sw_mesa_almanac_depository", "sw_mesa_provisions_cellar", "sw_ephemeris_library", "sw_summit_observatory"])):
			acc["work"] = float(acc["work"]) + 1.0
		# (the rear of a crate carries half of it: the load is on the lead's books, the mate's hands are on it too)
		var p_loaded: bool = is_porter and (float(c.get("porter_cargo_qty", 0.0)) > 0.0 or str(c.get("team_role", "")) == "mate")
		if act == "WORK" and not arrived and p_loaded:
			acc["work"] = float(acc["work"]) + 1.0     # (a porter on the carry is at work: the walk is the work)
		if act == "SLEEP" and arrived:
			var hp: Dictionary = places[pid]
			var drawn_beds: bool = not (hp.get("bed_spots", []) as Array).is_empty() or bool(hp["walkable_interior"])
			if pid != str(c["home_id"]):
				acc["sleep_away"] = float(acc["sleep_away"]) + 1.0
			elif hidden and not drawn_beds:
				# a home with no interior: its sleepers are indoors, not drawn; in bed as far as the sim knows
				acc["sleep_bed"] = float(acc["sleep_bed"]) + 1.0
				bedless_homes[pid] = int(bedless_homes.get(pid, 0)) + 1
			elif hidden:
				acc["sleep_off"] = float(acc["sleep_off"]) + 1.0
			else:
				acc["sleep_bed"] = float(acc["sleep_bed"]) + 1.0
		if act in ["SOCIALIZE", "RELAX"] and arrived and pid != str(c["home_id"]):
			social_out[ci] = true
		if p_loaded:
			(porter_loaded[ci] as Array)[d_i] = true

		# C12: the hands
		var hs: Dictionary = hold_fn.call(c)
		var hr: String = str(hs.get("R", ""))
		var hl: String = str(hs.get("L", ""))
		# at an eyepiece both hands are empty by rule; the tool waits on its rack
		var peering: bool = str(sim.call("_clip_for_citizen_activity", c)) == "peer_eyepiece"
		if act == "WORK" and arrived and not peering and str(c.get("porter_cargo_good", "")) == "" and str(c.get("carrying_good", "")) == "":
			var role: String = str(c["role"])
			if not hand_by_role.has(role):
				hand_by_role[role] = {}
			var hb: Dictionary = hand_by_role[role]
			var key_h: String = (hr + "+" + hl) if (hr != "" or hl != "") else "(empty)"
			hb[key_h] = int(hb.get(key_h, 0)) + 1
			var tn: String = str(c.get("tool_name", ""))
			if not (c.get("kit", {}) as Dictionary).is_empty():
				kit_roles[role] = true
			if tn != "" and tn != "satchel" and tn != hr and tn != hl and not tool_mismatch.has(role):
				tool_mismatch[role] = "owns %s (worn, bought, replaced), holds %s at work" % [tn, key_h]
		elif act != "WORK" and not bool(c.get("is_hero", false)) and str(c.get("carrying_good", "")) == "" and str(c.get("porter_cargo_good", "")) == "":
			# (a good being carried shows as its own hand prop, a basket of apricots, not the kit's basket)
			var kit_off: Dictionary = c.get("kit", {}) as Dictionary
			for it: String in [hr, hl]:
				if it != "" and (TRADE_TOOLS.has(it) or kit_off.values().has(it)):
					_off("C12 tool off work", 0.0, "%s at %s: %s held while %s at %s" % [_cid(ci), _hm(t), it, act, pid])
		for it2: String in [hr, hl]:
			if it2 != "" and not KItemsS.has_item(it2):
				undrawn_items[it2] = int(undrawn_items.get(it2, 0)) + 1

		# I6: a bag in hand
		var bag: Dictionary = c.get("bag", {})
		if bag.is_empty():
			if float(bag_since[ci]) >= 0.0:
				var held: float = t - float(bag_since[ci])
				if held > BAG_HOME_MIN + float(bag_walk[ci]):
					_off("C11 bag slow home", held, "%s: shopping carried %.0f min before it reached the larder (from %s)" % [_cid(ci), held, _hm(float(bag_since[ci]))])
				bag_since[ci] = -1.0
		elif float(bag_since[ci]) < 0.0:
			bag_since[ci] = t
			bag_walk[ci] = _walk_home_min(c)
		var inv: RefCounted = c.get("inv")
		var carry_kg := 0.0
		if inv != null:
			carry_kg = float(inv.call("load_kg"))
			var lift: float = KInventoryS.lift_cap_kg(float((c["combat"] as Dictionary)["strength"]))
			if carry_kg > lift + 0.5:
				_off("I6 over lift", carry_kg - lift, "%s at %s: carries %.0f kg, can lift %.0f kg" % [_cid(ci), _hm(t), carry_kg, lift])

		var cg: String = str(c.get("porter_cargo_good", ""))
		if cg == "":
			cg = str(c.get("carrying_good", ""))
		lines.append("%.0f,%d,%.2f,%.2f,%.2f,%s,%s,%d,%d,%d,%s,%s,%s,%.1f" % [t, ci, pos.x, pos.y, pos.z, act, pid, int(moving), int(hidden), int(arrived), hr, hl, cg, carry_kg])
		was_pos[ci] = prev_pos[ci]
		prev_pos[ci] = pos
		prev_moving[ci] = moving
	f_cit.store_string("\n".join(lines) + "\n")


func _close_run(ci: int, t: float) -> void:
	var dur: float = t - float(run_start[ci])
	var k: PackedStringArray = str(run_key[ci]).split("|")
	if dur > LONG_TASK_MIN:
		_off("C6c long task", dur, "%s: %s at %s for %.1f h from %s" % [_cid(ci), k[0], k[1], dur / 60.0, _hm(float(run_start[ci]))])


## the walk home from where a citizen stands, game minutes (the straight line and a third, at the one pace)
func _walk_home_min(c: Dictionary) -> float:
	var places: Dictionary = sim.get("places") if sim != null else {}
	var hid: String = str(c.get("home_id", ""))
	if not places.has(hid):
		return 0.0
	var dp: Vector3 = (places[hid] as Dictionary)["door"] as Vector3
	var p: Vector3 = c["pos"] as Vector3
	return Vector2(p.x, p.z).distance_to(Vector2(dp.x, dp.z)) * 1.3 / WALK_M_PER_MIN


func _close_runs(t: float) -> void:
	for ci: int in range(cits.size()):
		_close_run(ci, t)
		if float(bag_since[ci]) >= 0.0 and t - float(bag_since[ci]) > BAG_MAX_MIN + float(bag_walk[ci]):
			_off("I6 bag hoarded", t - float(bag_since[ci]), "%s: still carries %s from %s" % [_cid(ci), str((cits[ci] as Dictionary)["bag"]), _hm(float(bag_since[ci]))])


func _life(key: String, line: String) -> void:
	if not item_lives.has(key):
		item_lives[key] = []
	(item_lives[key] as Array).append(line)


# ======================================================================================================================
# vehicles
# ======================================================================================================================

func _observe_vehicles(t: float) -> void:
	var lines := PackedStringArray()
	var cap_fn := Callable(sim, "_cart_load_max")
	for ki: int in range(carts.size()):
		var ct: Dictionary = carts[ki]
		cart_prev_pids[ki] = cart_cur_pids.get(ki, [])
		cart_cur_pids[ki] = [str(ct.get("src_id", "")), str(ct.get("dst_id", "")), str(ct.get("bay_pid", "")), str(ct.get("place_id", ""))]
		var p: Vector3 = ct["pos"]
		var mv: bool = bool(ct.get("moving", false))
		var d: float = p.distance_to(prev_cart_pos[ki] as Vector3)
		if d > CART_TELEPORT_M:
			_off("C1 cart teleport", d, "cart %d at %s: %.0f m in a minute %s to %s (%s)" % [ki, _hm(t), d, _v(prev_cart_pos[ki]), _v(p), str(ct["state"])])
		elif not mv and not bool(prev_cart_moving[ki]) and d > CART_HOP_M and not (float(ct.get("arrive_min", 0.0)) > t - 1.0 and d <= float(ct["path_total_m"]) + 3.0):
			# (a short trip that began and ended since the last look is no hop)
			_off("C2 cart hop", d, "cart %d at %s: %.1f m while standing %s to %s (%s at %s)" % [ki, _hm(t), d, _v(prev_cart_pos[ki]), _v(p), str(ct["state"]), str(ct.get("bay_pid", ct.get("place_id", "")))])
		cart_was_pos[ki] = prev_cart_pos[ki]
		prev_cart_pos[ki] = p
		prev_cart_moving[ki] = mv
		var g: String = str(ct.get("good", ""))
		var q: float = float(ct.get("qty", 0.0))
		if g != "" and q > 0.0:
			var mx: float = float(cap_fn.call(ct, g))
			if q > mx + 1e-3:
				_off("I5 cart over", q - mx, "cart %d at %s: %.1f of %s, holds %.1f" % [ki, _hm(t), q, g, mx])
			if not mv and t >= float(ct.get("travel_end_min", 0.0)):
				cart_stand[ki] = int(cart_stand[ki]) + 1
				if int(cart_stand[ki]) == CART_STAND_LADEN_MIN + 1:
					_off("C13 cart stands laden", 0.0, "cart %d at %s: %.1f %s on it, standing %d min at %s (%s)" % [ki, _hm(t), q, g, CART_STAND_LADEN_MIN, str(ct.get("place_id", "")), str(ct["state"])])
			else:
				cart_stand[ki] = 0
		else:
			cart_stand[ki] = 0
		lines.append("%.0f,cart%d,%.2f,%.2f,%.2f,%s,%s,%s,%.2f" % [t, ki, p.x, p.y, p.z, str(ct["state"]), str(ct.get("place_id", "")), g, q])
	var sec_fn := Callable(sim, "_wagon_sec_cap")
	for vi: int in range(caravans.size()):
		var cv: Dictionary = caravans[vi]
		if not bool(cv.get("visible", false)):
			continue
		var cp: Vector3 = cv.get("pos", Vector3.ZERO)
		for sec: Variant in (cv.get("load", []) as Array):
			var sd: Dictionary = sec
			if str(sd["good"]) != "" and float(sd["qty"]) > float(sec_fn.call(str(sd["good"]))) + 1e-3:
				_off("I5 wagon over", float(sd["qty"]), "caravan %d at %s: %.1f %s in a section" % [vi, _hm(t), float(sd["qty"]), str(sd["good"])])
		lines.append("%.0f,cv%d,%.2f,%.2f,%.2f,%s,%s,%s,%.2f" % [t, vi, cp.x, cp.y, cp.z, str(cv["state"]), str(cv.get("depot_id", "")), str(cv.get("good", "")), float(cv.get("qty", 0.0))])
	f_veh.store_string("\n".join(lines) + "\n")


# ======================================================================================================================
# items
# ======================================================================================================================

## every holder of goods and what it holds: a place's stock and pantry, a citizen's bag and load, a cart, a caravan
## trading at its depot (a caravan away, or loading its manifest at home, is off the map)
func _holders() -> Dictionary:
	var h: Dictionary = {}
	for pid: String in places:
		var p: Dictionary = places[pid]
		for src: String in ["stock", "pantry"]:
			var m: Dictionary = {}
			var sd: Dictionary = p[src]
			for g: Variant in sd:
				var q: float = float(sd[g])
				if absf(q) > 1e-6:
					m[str(g)] = q
			if not m.is_empty():
				h["p:%s:%s" % [pid, src]] = m
	for ci: int in range(cits.size()):
		var c: Dictionary = cits[ci]
		var m2: Dictionary = {}
		var pg: String = str(c.get("porter_cargo_good", ""))
		if pg != "" and float(c.get("porter_cargo_qty", 0.0)) > 0.0:
			m2[pg] = float(c["porter_cargo_qty"])
		var bag: Dictionary = c.get("bag", {})
		for g2: Variant in bag:
			m2[str(g2)] = float(m2.get(str(g2), 0.0)) + float(bag[g2])
		if not m2.is_empty():
			h["c:%d" % ci] = m2
	for ki: int in range(carts.size()):
		var ct: Dictionary = carts[ki]
		if str(ct.get("good", "")) != "" and float(ct.get("qty", 0.0)) > 0.0:
			h["k:%d" % ki] = {str(ct["good"]): float(ct["qty"])}
	for vi: int in range(caravans.size()):
		var cv: Dictionary = caravans[vi]
		if not bool(cv.get("visible", false)) or str(cv.get("state", "")) == "away":
			continue
		var m3: Dictionary = {}
		for sec: Variant in (cv.get("load", []) as Array):
			var sd2: Dictionary = sec
			if str(sd2["good"]) != "":
				m3[str(sd2["good"])] = float(m3.get(str(sd2["good"]), 0.0)) + float(sd2["qty"])
		h["v:%d" % vi] = m3
	return h


func _holder_pts(key: String) -> Array:
	var parts: PackedStringArray = key.split(":")
	match parts[0]:
		"p":
			return place_pts.get(parts[1], [])
		"c":
			return [(cits[int(parts[1])] as Dictionary)["pos"], was_pos[int(parts[1])]]
		"k":
			return [(carts[int(parts[1])] as Dictionary)["pos"], cart_was_pos[int(parts[1])]]
		"v":
			var out: Array = []
			var cv: Dictionary = caravans[int(parts[1])]
			for wp: Variant in (cv.get("wagon_poses", []) as Array):
				out.append((wp as Dictionary)["pos"])
			if out.is_empty():
				out.append(cv.get("pos", Vector3.ZERO))
			return out
	return []


## a cart's place is its bays too: the bays of the depot it is at, loads from or delivers to
func _cart_place_pts(ki: int, pid: String) -> Array:
	var ct: Dictionary = carts[ki]
	var pts: Array = (place_pts.get(pid, []) as Array).duplicate()
	# its places now and a tick ago (a cart that unloads and takes its next job in the same minute has moved on in its record)
	var its: Array = [str(ct.get("src_id", "")), str(ct.get("dst_id", "")), str(ct.get("bay_pid", "")), str(ct.get("place_id", ""))]
	its.append_array(cart_prev_pids.get(ki, []) as Array)
	if pid in its:
		if not bay_pts.has(pid):
			var bp: Array = []
			for i: int in range(carts.size()):
				bp.append((sim.call("_depot_dock_slot", pid, i) as Dictionary)["pos"])
			bay_pts[pid] = bp
		pts.append_array(bay_pts[pid] as Array)
	return pts


func _dist(a: String, b: String) -> float:
	var pa_l: Array = _holder_pts(a)
	var pb_l: Array = _holder_pts(b)
	if a.begins_with("k:") and b.begins_with("p:"):
		pb_l = _cart_place_pts(int(a.substr(2)), b.split(":")[1])
	elif b.begins_with("k:") and a.begins_with("p:"):
		pa_l = _cart_place_pts(int(b.substr(2)), a.split(":")[1])
	var best := 1e9
	for pa: Variant in pa_l:
		for pb: Variant in pb_l:
			best = minf(best, (pa as Vector3).distance_to(pb as Vector3))
	return best


## how far apart two holders may stand and hand a good over: a citizen at a store, 12 m; a cart in its bay and its
## store, 25 m; a caravan's six wagons in their lane and their own depot, 60 m (its people carry across the yard); two
## vehicles, 50 m (a load through the store between them in one minute)
func _hand_limit(a: String, b: String) -> float:
	var va: bool = a.begins_with("k:") or a.begins_with("v:")
	var vb: bool = b.begins_with("k:") or b.begins_with("v:")
	if va and vb:
		return 2.0 * CART_HAND_M
	for pr: Array in [[a, b], [b, a]]:
		if str(pr[0]).begins_with("v:") and str(pr[1]).begins_with("p:"):
			var cv: Dictionary = caravans[int(str(pr[0]).substr(2))]
			if str(pr[1]).split(":")[1] == str(cv.get("depot_id", "")):
				return CARAVAN_HAND_M
	return CART_HAND_M if (va or vb) else HAND_M


func _ledger_copy() -> Dictionary:
	var o: Dictionary = {}
	for k: String in ["made", "imported", "exported", "consumed", "spoiled"]:
		o[k] = (ledger[k] as Dictionary).duplicate()
	return o


func _observe_items(t: float) -> void:
	var now: Dictionary = _holders()
	var led: Dictionary = _ledger_copy()
	# the changes, by good
	var by_good: Dictionary = {}   # good -> {gain: [[key, q]], lose: [[key, q]], town: sum}
	var keys: Dictionary = {}
	for k: Variant in now:
		keys[k] = true
	for k2: Variant in prev_hold:
		keys[k2] = true
	var item_lines := PackedStringArray()
	for key_v: Variant in keys:
		var key: String = key_v
		# a caravan coming onto the map with its manifest, or going off it, is the road's business
		if key.begins_with("v:") and not (prev_hold.has(key) and now.has(key)):
			continue
		var a: Dictionary = prev_hold.get(key, {})
		var b: Dictionary = now.get(key, {})
		var gs: Dictionary = {}
		for g: Variant in a:
			gs[g] = true
		for g2: Variant in b:
			gs[g2] = true
		for g_v: Variant in gs:
			var g3: String = g_v
			var dq: float = float(b.get(g3, 0.0)) - float(a.get(g3, 0.0))
			if absf(dq) < EPS:
				continue
			if not by_good.has(g3):
				by_good[g3] = {"gain": [], "lose": [], "town": 0.0}
			var bg: Dictionary = by_good[g3]
			if dq > 0.0:
				(bg["gain"] as Array).append([key, dq])
			else:
				(bg["lose"] as Array).append([key, -dq])
			if not key.begins_with("v:"):
				bg["town"] = float(bg["town"]) + dq
			var hp: Array = _holder_pts(key)
			var hv: Vector3 = (hp[0] as Vector3) if not hp.is_empty() else Vector3.ZERO
			item_lines.append("%.0f,%s,%s,%.4f,%.4f,%.1f,%.1f,%.1f" % [t, g3, key, dq, float(b.get(g3, 0.0)), hv.x, hv.y, hv.z])
	if not item_lines.is_empty():
		f_items.store_string("\n".join(item_lines) + "\n")

	# I1: never lost: the town's change of each good is what its books say was made, landed, sent, eaten and spoiled
	for g4: String in goods:
		var fl: Dictionary = {}
		for k3: String in ["made", "imported", "exported", "consumed", "spoiled"]:
			fl[k3] = float((led[k3] as Dictionary).get(g4, 0.0)) - float((prev_ledger[k3] as Dictionary).get(g4, 0.0))
		var town_d: float = float((by_good.get(g4, {"town": 0.0}) as Dictionary)["town"])
		var expect: float = float(fl["made"]) + float(fl["imported"]) - float(fl["exported"]) - float(fl["consumed"]) - float(fl["spoiled"])
		if absf(town_d - expect) > RESIDUAL:
			_off("I1 lost", absf(town_d - expect), "%s at %s: the town's %s changed by %.4f, its books by %.4f" % [g4, _hm(t), g4, town_d, expect])
		if by_good.has(g4):
			_match(t, g4, by_good[g4] as Dictionary, fl)
	prev_hold = now
	prev_ledger = led
	for ci: int in range(cits.size()):
		last_act[ci] = str((cits[ci] as Dictionary)["act"])
		last_place[ci] = str((cits[ci] as Dictionary)["place_id"])


## who gave to whom: hand-overs between holders that stand together first; then what a works made; then what is left
## of the gains from what is left of the losses, however far (a teleport); a gain from nobody is conjured; a loss to
## nobody is used up (eaten, a recipe's input, sold to the road), where someone eats or works, or not
func _match(t: float, g: String, bg: Dictionary, fl: Dictionary) -> void:
	var gain: Array = bg["gain"]
	var lose: Array = bg["lose"]
	var pairs: Array = []
	for gi: int in range(gain.size()):
		for li: int in range(lose.size()):
			pairs.append([_dist(str((gain[gi] as Array)[0]), str((lose[li] as Array)[0])), gi, li])
	pairs.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	# 1. hand-overs
	var hands: Array = []
	for pr: Array in pairs:
		var ga: Array = gain[int(pr[1])]
		var la: Array = lose[int(pr[2])]
		if float(pr[0]) > _hand_limit(str(ga[0]), str(la[0])):
			continue
		var q: float = minf(float(ga[1]), float(la[1]))
		if q < EPS:
			continue
		ga[1] = float(ga[1]) - q
		la[1] = float(la[1]) - q
		hands.append([str(la[0]), str(ga[0]), q, float(pr[0])])
	# 1a. a greedy match by distance can cross two hand-overs (a cart into the dock's store as a porter sets a load in and
	# another porter takes one off a cart down the queue): what is left is matched by swapping partners with a hand-over made
	for pr0: Array in pairs:
		var ga0: Array = gain[int(pr0[1])]
		var la0: Array = lose[int(pr0[2])]
		for h: Array in hands:
			var q0: float = minf(minf(float(ga0[1]), float(la0[1])), float(h[2]))
			if q0 < EPS:
				continue
			var d1: float = _dist(str(la0[0]), str(h[1]))
			var d2: float = _dist(str(h[0]), str(ga0[0]))
			if d1 <= _hand_limit(str(la0[0]), str(h[1])) and d2 <= _hand_limit(str(h[0]), str(ga0[0])):
				h[2] = float(h[2]) - q0
				ga0[1] = float(ga0[1]) - q0
				la0[1] = float(la0[1]) - q0
				hands.append([str(la0[0]), str(h[1]), q0, d1])
				hands.append([str(h[0]), str(ga0[0]), q0, d2])
	for h2: Array in hands:
		if float(h2[2]) > EPS:
			_xfer(t, g, float(h2[2]), str(h2[0]), str(h2[1]), float(h2[3]), "hand")
	# 1b. through a store both stand at (one sets it in as the other takes it out, the same minute: the store's count is unchanged)
	for pr1: Array in pairs:
		var ga1: Array = gain[int(pr1[1])]
		var la1: Array = lose[int(pr1[2])]
		var q1: float = minf(float(ga1[1]), float(la1[1]))
		if q1 < EPS:
			continue
		var via_k: String = _store_between(str(la1[0]), str(ga1[0]), g)
		if via_k == "":
			continue
		ga1[1] = float(ga1[1]) - q1
		la1[1] = float(la1[1]) - q1
		_xfer(t, g, q1, str(la1[0]), str(ga1[0]), float(pr1[0]), "hand")
	# 2. made at its works
	var made_left: float = float(fl["made"])
	for ga2: Array in gain:
		if made_left < EPS or float(ga2[1]) < EPS:
			continue
		var k: String = ga2[0]
		var at_works: bool = k.begins_with("p:") and k.ends_with(":stock") and (recipe_out.get(k.split(":")[1], {}) as Dictionary).has(g)
		if not at_works and (k.begins_with("c:") or k.begins_with("k:")):
			# bought off the works' bench, or loaded onto a cart in its bay, the minute it was made
			for wp: String in recipe_out:
				var wk: String = "p:%s:stock" % wp
				if (recipe_out[wp] as Dictionary).has(g) and _dist(k, wk) <= _hand_limit(k, wk):
					at_works = true
					break
		if at_works:
			var q2: float = minf(made_left, float(ga2[1]))
			ga2[1] = float(ga2[1]) - q2
			made_left -= q2
			_xfer(t, g, q2, "(works)", k, 0.0, "made")
	# 2b. rotted in the stores (the sim's nightly spoilage, booked as spoiled)
	var rot_left: float = float(fl["spoiled"])
	for la5: Array in lose:
		if rot_left < EPS:
			break
		var k5: String = la5[0]
		if float(la5[1]) < EPS or not (k5.begins_with("p:") and k5.ends_with(":stock")):
			continue
		var q5: float = minf(rot_left, float(la5[1]))
		la5[1] = float(la5[1]) - q5
		rot_left -= q5
		_xfer(t, g, q5, k5, "(rotted)", 0.0, "spoiled")
	# 3. what is left moves, however far
	for pr2: Array in pairs:
		var ga3: Array = gain[int(pr2[1])]
		var la3: Array = lose[int(pr2[2])]
		var q3: float = minf(float(ga3[1]), float(la3[1]))
		if q3 < EPS:
			continue
		ga3[1] = float(ga3[1]) - q3
		la3[1] = float(la3[1]) - q3
		_xfer(t, g, q3, str(la3[0]), str(ga3[0]), float(pr2[0]), "teleport")
	# 4. from nobody, to nobody
	for ga4: Array in gain:
		if float(ga4[1]) > EPS:
			_xfer(t, g, float(ga4[1]), "(nowhere)", str(ga4[0]), 0.0, "conjured")
	for la4: Array in lose:
		if float(la4[1]) > EPS:
			var k4: String = la4[0]
			var local: bool = _consumer_near(k4, t)
			_xfer(t, g, float(la4[1]), k4, "(used)", 0.0, "used" if local else "used-remote")


## a store holding the good that both a giver and a taker stand within hand's reach of
func _store_between(a: String, b: String, g: String) -> String:
	if a.begins_with("p:") or b.begins_with("p:"):
		return ""
	var pls: Dictionary = sim.get("places")
	for pid: String in pls:
		if not ((pls[pid] as Dictionary)["stock"] as Dictionary).has(g):
			continue
		var pk: String = "p:%s:stock" % pid
		if _dist(a, pk) <= _hand_limit(a, pk) and _dist(pk, b) <= _hand_limit(pk, b):
			return pk
	return ""


## the places that use what a place holds: itself, and, of one of the sim's stores, whatever has its door within NEAR_STORE_M of the store's: it
## draws on the store as on its own back room (the sim's _draw_good_from_place_or_warehouses)
var _users_of: Dictionary = {}
func _users(pid: String) -> Dictionary:
	if not _users_of.has(pid):
		var by: Dictionary = {pid: true}
		var rule: Dictionary = (sim.get_script() as Script).get_script_constant_map()
		if pid in (rule["HAUL_STORES"] as Array):
			var door: Vector3 = (places[pid] as Dictionary)["door"]
			for q: String in places:
				if ((places[q] as Dictionary)["door"] as Vector3).distance_to(door) <= float(rule["NEAR_STORE_M"]):
					by[q] = true
		_users_of[pid] = by
	return _users_of[pid]


## a loss to nobody is a use: someone eating, buying or working there, or a works whose recipe takes the good
func _consumer_near(key: String, t: float) -> bool:
	if not key.begins_with("p:"):
		return true
	var pid: String = key.split(":")[1]
	var users: Dictionary = _users(pid)
	for ci: int in range(cits.size()):
		var c: Dictionary = cits[ci]
		if users.has(str(c["place_id"])) and t >= float(c["travel_end_min"]) and str(c["act"]) in ["EAT", "WORK", "BUY", "DRINK"]:
			return true
		if users.has(str(last_place[ci])) and str(last_act[ci]) in ["EAT", "WORK", "BUY", "DRINK"]:
			return true
	# a caravan's people buy at the shops and taverns (an export sale): one of them at the place is a buyer there
	for v_v: Variant in (sim.get("visitors") as Array):
		var v: Dictionary = v_v
		if bool(v.get("in_town", false)) and str(v.get("place_id", "")) == pid:
			return true
	# a caravan loading at its depot takes what it buys there
	for cv: Dictionary in caravans:
		if str(cv.get("depot_id", "")) == pid and str(cv.get("state", "")) in ["trading", "outbound"]:
			return true
	return false


func _xfer(t: float, g: String, q: float, from: String, to: String, dist: float, kind: String) -> void:
	f_xfer.store_line("%.0f,%s,%.4f,%s,%s,%.1f,%s" % [t, g, q, from, to, dist, kind])
	var kg: float = q * _unit_kg(g)
	xfer_tot[kind] = float(xfer_tot.get(kind, 0.0)) + q
	xfer_kg[kind] = float(xfer_kg.get(kind, 0.0)) + kg
	match kind:
		"teleport":
			var rk: String = "%s > %s  %s" % [_hname(from), _hname(to), g]
			var e: Array = teleport_by_route.get(rk, [0, 0.0, 0.0, 1e9, ""])
			e[0] = int(e[0]) + 1
			e[1] = float(e[1]) + q
			e[2] = maxf(float(e[2]), dist)
			if float(e[3]) > t:
				e[3] = t
				e[4] = "first %s, %.0f m" % [_hm(t), dist]
			teleport_by_route[rk] = e
		"used-remote":
			var uk: String = "%s  %s" % [_hname(from), g]
			remote_consume[uk] = float(remote_consume.get(uk, 0.0)) + q
		"conjured":
			var ck: String = "%s  %s" % [_hname(to), g]
			conjured[ck] = float(conjured.get(ck, 0.0)) + q


var _kg_cache: Dictionary = {}
func _unit_kg(g: String) -> float:
	if not _kg_cache.has(g):
		var cat: GDScript = load("res://skywatch/sw_item_catalog.gd")
		_kg_cache[g] = float(cat.call("get_item_unit_kg", g))
	return float(_kg_cache[g])


## a holder's name for the report: a citizen by role (their many loads read as one route), a place by id
func _hname(key: String) -> String:
	if key.begins_with("c:"):
		var c: Dictionary = cits[int(key.substr(2))]
		return "citizen(%s)" % str(c["role"])
	if key.begins_with("k:"):
		return "cart"
	if key.begins_with("v:"):
		return "caravan(%s)" % str((caravans[int(key.substr(2))] as Dictionary).get("convoy_kind", ""))
	return key.substr(2) if key.begins_with("p:") else key


# ======================================================================================================================
# hourly: storage, larders
# ======================================================================================================================

func _observe_hourly(t: float) -> void:
	# C12: every tool is a thing: in its owner's hand only at work, else kept at its owner's work place (or home)
	var tl_list: Variant = sim.get("tools")
	if tl_list is Array:
		var cits: Array = sim.get("citizens")
		for tl: Dictionary in (tl_list as Array):
			var oc: Dictionary = cits[int(tl["owner"])]
			var keep: String = str(sim.call("_tool_keep_place", oc))
			if int(tl["carrier"]) >= 0:
				if str(oc["act"]) != "WORK" or str(oc["place_id"]) != keep:
					_off("C12 tool astray", 0.0, "%s at %s: %s in hand while %s at %s" % [str(tl["id"]), _hm(t), str(tl["kind"]), str(oc["act"]), str(oc["place_id"])])
			elif str(tl["at"]) != keep:
				_off("C12 tool astray", 0.0, "%s at %s: %s of %s lies at %s, kept at %s" % [str(tl["id"]), _hm(t), str(tl["kind"]), _cid(int(tl["owner"])), str(tl["at"]), keep])
	# I4: every place's goods in its containers
	for pid: String in places:
		var u: Dictionary = sim.call("get_place_storage_usage", pid)
		if u.is_empty():
			continue
		if float(u.get("overflow_units", 0.0)) > 0.01:
			_off("I4 over containers", float(u["overflow_units"]), "%s at %s: %.1f units past its containers %s" % [pid, _hm(t), float(u["overflow_units"]), str(u["over_goods"])])
		if bool(u.get("unbounded", false)):
			_off("I4 no containers", 0.0, "%s at %s: holds goods and has no containers drawn" % [pid, _hm(t)])
	# C11: a household short of food sends a shopper
	var hh: Array = sim.get("households")
	for h: Dictionary in hh:
		var hid: String = str(h["home_id"])
		if not places.has(hid) or bool((places[hid] as Dictionary)["mess"]):
			continue
		var fd: float = float(sim.call("_household_food_days", hid))
		var any_shop: bool = false
		for m: Variant in (h.get("members", []) as Array):
			var c: Dictionary = cits[int(m)]
			if (str(c["act"]) == "BUY" and str(c.get("errand_kind", "")) == "food") or not (c.get("bag", {}) as Dictionary).is_empty():
				any_shop = true
		if fd < 1.8 and not any_shop:
			if not hh_short_since.has(hid):
				hh_short_since[hid] = t
			elif t - float(hh_short_since[hid]) > SHOP_WITHIN_MIN and float(hh_short_since[hid]) >= 0.0:
				_off("C11 no shopper", fd, "%s (%d members): under 1.8 days of food since %s, %.2f days now, nobody has gone to buy" % [hid, (h.get("members", []) as Array).size(), _hm(float(hh_short_since[hid])), fd])
				hh_short_since[hid] = -1e9
		elif fd >= 1.8 or any_shop:
			hh_short_since.erase(hid)


# ======================================================================================================================
# the verdicts
# ======================================================================================================================

func _rule(name: String, hard: bool = true, show: int = 10) -> void:
	var lst: Array = off.get(name, [])
	lst.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	var worst: Array = []
	for i: int in range(mini(show, lst.size())):
		worst.append(str((lst[i] as Array)[1]))
	summary[name] = {"count": lst.size(), "worst": worst}
	if lst.is_empty():
		passed += 1
		print("PASS  ", name)
		return
	if hard:
		failed += 1
		if LOCKED.has(name):
			locked_failed += 1
		print("FAIL  %s: %d%s" % [name, lst.size(), "  (a fixed rule: fails even with --warn-only)" if LOCKED.has(name) else ""])
	else:
		warned += 1
		print("WARN  %s: %d" % [name, lst.size()])
	for w: String in worst:
		print("        ", w)


func _judge(t_end: float) -> void:
	# the day accounts into offenders
	var work_days_total := 0
	for ci: int in range(cits.size()):
		var c: Dictionary = cits[ci]
		var accs: Array = day_acc[ci]
		var tot_work := 0.0
		var need_work := 0.0
		var sleep_bed := 0.0
		var sleep_off := 0.0
		var sleep_away := 0.0
		var meals := 0
		var drinks := 0
		var max_e := 0.0
		var max_d := 0.0
		for d_i: int in range(days):
			var a: Dictionary = accs[d_i]
			tot_work += float(a["work"])
			sleep_bed += float(a["sleep_bed"])
			sleep_off += float(a["sleep_off"])
			sleep_away += float(a["sleep_away"])
			meals += int(a["meals"])
			drinks += int(a["drinks"])
			max_e = maxf(max_e, float(a["max_eat"]))
			max_d = maxf(max_d, float(a["max_drink"]))
			var wday: int = posmod(int(floorf(t0_min / 1440.0)) + d_i, 7)
			if not bool(c["dependant"]) and str(c["work_id"]) != "" and wday != int(c["rest_day"]):
				need_work += WORK_MIN_DAY
				work_days_total += 1
		if tot_work < need_work:
			_off("C7 work", need_work - tot_work, "%s: %.1f h at work (%s) in %d days, wants %.0f h" % [_cid(ci), tot_work / 60.0, str(c["work_id"]), days, need_work / 60.0])
		if sleep_bed < SLEEP_MIN_DAY * days:
			_off("C8 sleep", SLEEP_MIN_DAY * days - sleep_bed, "%s: %.1f h asleep in a bed at home (%s) in %d days; %.1f h hidden for want of a bed, %.1f h asleep away" % [_cid(ci), sleep_bed / 60.0, str(c["home_id"]), days, sleep_off / 60.0, sleep_away / 60.0])
		if sleep_off > 0.0:
			_off("C8 off bed", sleep_off, "%s: %.1f h asleep at home with no bed slot (%s)" % [_cid(ci), sleep_off / 60.0, str(c["home_id"])])
		if meals < MEALS_DAY * days or drinks < DRINKS_DAY * days:
			_off("C9 meals", float(MEALS_DAY * days - meals), "%s: %d meals and %d drinks in %d days" % [_cid(ci), meals, drinks, days])
		if max_e >= NEED_MAX or max_d >= NEED_MAX:
			_off("C9 need", maxf(max_e, max_d), "%s: hunger rose to %.0f, thirst to %.0f" % [_cid(ci), max_e, max_d])
		if str(c["role"]) == PORTER_ROLE:
			for d2: int in range(days):
				var wday2: int = posmod(int(floorf(t0_min / 1440.0)) + d2, 7)
				if wday2 != int(c["rest_day"]) and not bool((porter_loaded[ci] as Array)[d2]):
					_off("C13 porter idle", 0.0, "%s: carried no load on traced day %d" % [_cid(ci), d2])
	var soc_n := 0
	for s: Variant in social_out:
		if bool(s):
			soc_n += 1
	var soc_share: float = float(soc_n) / float(maxi(1, cits.size()))
	summary["C10 social_share"] = soc_share
	if soc_share < SOCIAL_SHARE:
		_off("C10 social", soc_share, "%.0f%% of citizens kept company outside home in %d days (wants %.0f%%)" % [soc_share * 100.0, days, SOCIAL_SHARE * 100.0])
		var by_role := {}
		for ci_s: int in range(cits.size()):
			if not bool(social_out[ci_s]):
				var cs: Dictionary = cits[ci_s]
				var rk_s: String = "%s/%s" % [str(cs["role"]), str(cs.get("age_bracket", ""))]
				by_role[rk_s] = int(by_role.get(rk_s, 0)) + 1
		var rks: Array = by_role.keys()
		rks.sort_custom(func(x: Variant, y: Variant) -> bool: return int(by_role[x]) > int(by_role[y]))
		var parts: PackedStringArray = []
		for rk2: Variant in rks.slice(0, 12):
			parts.append("%s %d" % [str(rk2), int(by_role[rk2])])
		print("        kept no company out, by role: " + ", ".join(parts))

	# C12: every trade with a kit has it in hand at work, holds the tool it owns, and holds only drawn items
	for role_k: Variant in hand_by_role:
		var hbk: Dictionary = hand_by_role[role_k]
		if kit_roles.has(role_k) and hbk.size() == 1 and hbk.has("(empty)"):
			_off("C12 empty-handed", float(hbk["(empty)"]), "%s works with empty hands" % str(role_k))
	for role_m: Variant in tool_mismatch:
		_off("C12 tool not held", 0.0, "%s %s" % [str(role_m), str(tool_mismatch[role_m])])
	for it_u: Variant in undrawn_items:
		_off("C12 item undrawn", float(undrawn_items[it_u]), "%s is held but not in the item table" % str(it_u))

	# C8: a home houses no more than its beds (the caravanserai was the uncapped fallback)
	var pl_b: Dictionary = sim.get("places")
	for pid_b: String in pl_b:
		var pb: Dictionary = pl_b[pid_b]
		var nres: int = (pb.get("residents", []) as Array).size()
		if nres > int(pb.get("beds", 0)):
			_off("C8 housed past beds", float(nres - int(pb.get("beds", 0))), "%s: %d residents, %d beds" % [pid_b, nres, int(pb.get("beds", 0))])

	print("\n==== citizens ====")
	for r: String in ["C1 teleport", "C1 cart teleport", "C2 hop", "C2 in-place", "C2 cart hop", "C3 route", "C4 commute",
			"C5 errand", "C6a stuck walking", "C6b overdue task", "C6c long task", "C6d long walk", "C7 work", "C8 sleep", "C8 off bed", "C8 housed past beds", "C9 meals",
			"C9 need", "C10 social", "C11 no shopper", "C11 bag slow home", "C12 tool off work", "C12 tool astray", "C12 empty-handed", "C12 tool not held", "C12 item undrawn",
			"C13 porter idle", "C13 cart stands laden"]:
		_rule(r)
	_rule("C4w commute", false)
	_rule("C3 detour", false)
	summary["C8 homes_without_beds_drawn"] = bedless_homes.size()
	print("      C8 housing: %d jobs left open and %d dependants not settled for want of a free bed" % [int(sim.get("_jobs_unfilled_no_bed")), int(sim.get("_dependants_unhoused"))])
	print("      C8 homes whose sleepers are hidden indoors (no bed spots, no walkable interior): %d, %d sleeper-minutes" % [bedless_homes.size(),
		bedless_homes.values().reduce(func(a: int, b: int) -> int: return a + b, 0)])
	print("      commutes: ", summary.get("commute_m", {}))
	print("      C12 what each trade holds at work (minutes):")
	var roles: Array = hand_by_role.keys()
	roles.sort()
	var empty_roles: Array = []
	for role: String in roles:
		var hb: Dictionary = hand_by_role[role]
		print("        %-36s %s" % [role, str(hb)])
		if hb.size() == 1 and hb.has("(empty)"):
			empty_roles.append(role)
	summary["C12 hands_by_role"] = hand_by_role
	summary["C12 roles_empty_handed_at_work"] = empty_roles
	summary["C12 owned_tool_not_held"] = tool_mismatch
	summary["C12 items_not_in_table"] = undrawn_items
	print("      C12 trades empty-handed at work: ", empty_roles)
	print("      C12 owned tool not the one held: ", tool_mismatch)
	print("      C12 held items not in the item table (minutes): ", undrawn_items)

	print("\n==== items ====")
	print("      transfers (units): ", xfer_tot)
	print("      transfers (kg):    ", xfer_kg)
	summary["transfers_units"] = xfer_tot
	summary["transfers_kg"] = xfer_kg
	var tr: Array = teleport_by_route.keys()
	tr.sort_custom(func(a: String, b: String) -> bool: return float((teleport_by_route[a] as Array)[1]) > float((teleport_by_route[b] as Array)[1]))
	for k: String in tr:
		var e: Array = teleport_by_route[k]
		_off("I2 teleport", float(e[1]), "%s: %d times, %.1f units, up to %.0f m (%s)" % [k, int(e[0]), float(e[1]), float(e[2]), str(e[4])])
	for k2: String in remote_consume:
		_off("I3 used remote", float(remote_consume[k2]), "%s: %.2f units used with nobody eating, buying or working there" % [k2, float(remote_consume[k2])])
	for k3: String in conjured:
		_off("I7 conjured", float(conjured[k3]), "%s: %.2f units appeared from no holder and no recipe" % [k3, float(conjured[k3])])
	for r2: String in ["I1 lost", "I2 teleport", "I3 used remote", "I4 over containers", "I4 no containers", "I5 cart over", "I5 wagon over",
			"I6 over lift", "I6 bag hoarded", "I7 conjured"]:
		_rule(r2, true, 14)
	var lr: Dictionary = sim.call("get_ledger_report")
	print("      the ledger at the end: ok %s, max residual %.5f" % [str(lr["ok"]), float(lr["max_abs_residual"])])
	summary["ledger_ok"] = bool(lr["ok"])
	var met: Dictionary = sim.get("metrics")
	for mk: String in ["meals_eaten", "cooked_meals", "eaten_out", "drinks_had", "errands_completed", "porter_hauls", "cart_deliveries", "caravan_trades", "bags_brought_home", "route_failures", "team_hauls"]:
		summary["metric " + mk] = met.get(mk, 0)
	print("      metrics: ", {"meals": met.get("meals_eaten"), "eaten_out": met.get("eaten_out"), "errands": met.get("errands_completed"), "porter_hauls": met.get("porter_hauls"),
		"cart_deliveries": met.get("cart_deliveries"), "caravan_trades": met.get("caravan_trades"), "bags_home": met.get("bags_brought_home"), "route_failures": met.get("route_failures")})

	print("\n==== a day in the life ====")
	for ci2: int in watch_cits:
		var key: String = "cit %d" % ci2
		print("  ", _cid(ci2), " home ", (cits[ci2] as Dictionary)["home_id"], ", work ", (cits[ci2] as Dictionary)["work_id"])
		var ln: Array = item_lives.get(key, [])
		for l: String in ln.slice(0, 60):
			print("      ", l)
		summary["life " + key] = {"who": _cid(ci2), "home": (cits[ci2] as Dictionary)["home_id"], "work": (cits[ci2] as Dictionary)["work_id"], "events": ln}


# ======================================================================================================================
# negatives: each rule catches its fault
# ======================================================================================================================

func _neg(what: String, caught: bool) -> void:
	if caught:
		passed += 1
		print("PASS  NEG ", what)
	else:
		failed += 1
		print("FAIL  NEG ", what)


func _negatives() -> void:
	print("\n==== negatives ====")
	var saved_off: Dictionary = off.duplicate(true)
	var saved_tot: Dictionary = xfer_tot.duplicate()
	var saved_tp: Dictionary = teleport_by_route.duplicate(true)
	var saved_cj: Dictionary = conjured.duplicate()
	var t: float = float(sim.get("sim_minute"))
	f_xfer = FileAccess.open(out_dir.path_join("neg_transfers.csv"), FileAccess.WRITE)
	f_cit = FileAccess.open(out_dir.path_join("neg_citizens.csv"), FileAccess.WRITE)
	f_ev = FileAccess.open(out_dir.path_join("neg_events.csv"), FileAccess.WRITE)
	f_items = FileAccess.open(out_dir.path_join("neg_items.csv"), FileAccess.WRITE)
	off.clear()

	# C1: a citizen set 200 m off between two ticks
	var c0: Dictionary = cits[10]
	var keep_pos: Vector3 = c0["pos"]
	prev_pos[10] = keep_pos
	c0["pos"] = keep_pos + Vector3(200.0, 0.0, 0.0)
	_observe_citizens(t, 0)
	_neg("a citizen moved 200 m in a minute is a teleport", off.has("C1 teleport"))
	c0["pos"] = keep_pos
	prev_pos[10] = keep_pos

	# I2 and I1: a unit of salt taken from one store and put in another 100 m and more away, then a unit lost
	prev_hold = _holders()
	prev_ledger = _ledger_copy()
	var far_a := ""
	var far_b := ""
	for pa: String in places:
		if (places[pa] as Dictionary)["store"] and float(((places[pa] as Dictionary)["stock"] as Dictionary).get("salt", 0.0)) > 2.0:
			far_a = pa
			break
	for pb: String in places:
		if pb != far_a and ((places[pb] as Dictionary)["door"] as Vector3).distance_to((places[far_a] as Dictionary)["door"] as Vector3) > 100.0:
			far_b = pb
			break
	var sa: Dictionary = (places[far_a] as Dictionary)["stock"]
	var sb: Dictionary = (places[far_b] as Dictionary)["stock"]
	sa["salt"] = float(sa["salt"]) - 1.0
	sb["salt"] = float(sb.get("salt", 0.0)) + 1.0
	teleport_by_route.clear()
	_observe_items(t)
	_neg("a unit of salt moved %s to %s in a minute is a teleport" % [far_a, far_b], not teleport_by_route.is_empty())
	sa["salt"] = float(sa["salt"]) - 1.0
	_observe_items(t)
	_neg("a unit of salt gone with nothing on the books is lost", off.has("I1 lost"))
	sa["salt"] = float(sa["salt"]) + 2.0
	sb["salt"] = float(sb["salt"]) - 1.0
	# I7: a unit from nowhere
	prev_hold = _holders()
	prev_ledger = _ledger_copy()
	conjured.clear()
	sb["salt"] = float(sb["salt"]) + 1.0
	_observe_items(t)
	_neg("a unit of salt from no holder and no recipe is conjured", not conjured.is_empty())
	sb["salt"] = float(sb["salt"]) - 1.0

	# I3: what leaves a store with nobody in it: used by who eats at the stall beside its door, whose back room it is, and by nobody once the eater
	# is at a table across the town
	var was: Array = [cits, last_place, last_act, caravans, sim.get("visitors"), c0["place_id"], c0["act"], c0["travel_end_min"]]
	var beside: Array = _users("sw_customs_warehouse").keys()
	beside.erase("sw_customs_warehouse")
	cits = [c0]
	last_place = [""]
	last_act = [""]
	caravans = []
	sim.set("visitors", [])
	c0["act"] = "EAT"
	c0["travel_end_min"] = t - 5.0
	c0["place_id"] = "sw_stall_23"
	_neg("rice out of the customs warehouse is used by who eats at the stall beside it (%s)" % ", ".join(beside), _consumer_near("p:sw_customs_warehouse:stock", t))
	c0["place_id"] = "sw_haveli_west"
	_neg("rice out of the customs warehouse with nobody there or beside it is a remote use", not _consumer_near("p:sw_customs_warehouse:stock", t))
	cits = was[0]
	last_place = was[1]
	last_act = was[2]
	caravans = was[3]
	sim.set("visitors", was[4])
	c0["place_id"] = was[5]
	c0["act"] = was[6]
	c0["travel_end_min"] = was[7]

	# I4: five units past a store's room
	var room: float = float(sim.call("get_place_remaining_units_for_good", far_a, "salt", "stock"))
	var had: float = float(sa["salt"])
	sa["salt"] = had + room + 5.0
	_observe_hourly(t)
	_neg("five units of salt past %s's containers are an overflow" % far_a, off.has("I4 over containers"))
	sa["salt"] = had

	for fa: FileAccess in [f_xfer, f_cit, f_ev, f_items]:
		fa.close()
	off = saved_off
	xfer_tot = saved_tot
	teleport_by_route = saved_tp
	conjured = saved_cj
