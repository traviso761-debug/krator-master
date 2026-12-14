extends SceneTree
## Esper's headless test (settlements/esper/PLAN.md section 8; Skywatch's harness shape, godot/tests/skywatch_test.gd):
##   & <godot> --headless --path godot --script res://tests/esper_test.gd
## Stage E1: the data files, the scene, the ground (heights, seams, collision under the walker), the water. Later stages add
## the town, the sim and the raids to this file. Every check prints PASS or FAIL; any FAIL exits 1.

const REQUIRED_FILES := ["res://data/esper/ground.json", "res://data/esper/near.bin", "res://data/esper/mid.bin", "res://data/esper/near_wet.bin",
	"res://data/esper/esper-laid.json", "res://data/catch-bowl/height.png", "res://esper.tscn"]

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var missing: Array = []
	for f: String in REQUIRED_FILES:
		if not FileAccess.file_exists(f):
			missing.append(f)
	ok("Esper's data and scene are present", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://esper.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	print("scene ready in ", Time.get_ticks_msec() - t0, " ms")


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_town()
	if frame == 4:
		_check_interiors()
		_check_desert()
		_check_sim()
		_check_raids()
		_check_heat()
		_check_hold()
	if frame == 5:
		var gs: Array = ((scene.get("town") as RefCounted).get("laid") as Dictionary)["gates"]
		var gn: Dictionary = gs[0]
		var gp := Vector2(float(gn["x"]), float(gn["z"]))
		var cen := Vector2(0, -20)
		var outd := (gp - cen).normalized()
		_start_walk([gp + outd * 55.0 + Vector2(-outd.y, outd.x) * 30.0, gp + outd * 22.0, gp - outd * 18.0, gp - outd * 60.0])
	if frame > 5 and _walk_pts.size() > 0:
		_step_walk()
	if frame == 2600 or (frame > 5 and _walk_done and frame >= 90):
		_check_walker_settled()
		_finish()
		return true
	return false


func _check_ground() -> void:
	var g: RefCounted = scene.get("ground")
	var m: Dictionary = scene.get("metrics")
	ok("the ground's data loads and builds in under 15 s (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)) and int(m.get("ground_ms", 99999)) < 15000)
	var datum: float = float((g.get("meta") as Dictionary).get("datum_m", 0.0))
	var hp: float = g.height_at(0.0, 0.0)
	ok("the pin stands at its datum (%.1f m against %.1f)" % [hp, datum], absf(hp - datum) < 6.0)
	# no NaN or wild values anywhere on a 25 m lattice over the near and mid rings, and the seams between rings close
	var bad := 0
	var worst_seam := 0.0
	for zi in range(-256, 257, 8):
		for xi in range(-256, 257, 8):
			var x: float = xi * 25.0
			var z: float = zi * 25.0
			var h: float = g.height_at(x, z)
			if is_nan(h) or h < 300.0 or h > 2500.0:
				bad += 1
	for s in [-1.0, 1.0]:
		for t in range(-1150, 1151, 50):
			var e: float = 1200.0 * s - 6.0 * s
			var a: float = g.call("_near_at", e, float(t))
			var b: float = g.call("_mid_at", e, float(t))
			worst_seam = maxf(worst_seam, absf(a - b))
	ok("no NaN or wild heights on a 200 m lattice over 12.8 km (%d bad)" % bad, bad == 0)
	ok("the near and mid rings meet within the skirt's 8 m (worst %.2f m)" % worst_seam, worst_seam < 6.0)
	var st: Dictionary = scene.get("stats")
	ok("the ground is chunked and the water is drawn (%d chunks, %.2f M tris, %d ribbons)" % [int(st.get("ground_chunks", 0)),
		float(st.get("ground_tris", 0)) / 1.0e6, int(st.get("water_ribbons", 0))],
		int(st.get("ground_chunks", 0)) >= 100 and int(st.get("ground_chunks", 0)) <= 400 and int(st.get("water_ribbons", 0)) == 2)
	# the leat falls every metre and stands above the town at the tanks (gravity water, godot/CLAUDE.md rule 2)
	var leat: Array = g.get("leat")
	var rises := 0
	for i in range(leat.size() - 1):
		if float((leat[i + 1] as Array)[2]) > float((leat[i] as Array)[2]) + 1e-6:
			rises += 1
	ok("the leat falls the whole way (%d rises) and reaches the tanks above the pin (%.1f m)" % [rises, float((leat[-1] as Array)[2])],
		rises == 0 and float((leat[-1] as Array)[2]) > hp + 2.0)


func _check_walker_settled() -> void:
	var w: CharacterBody3D = scene.get("walker")
	var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
	ok("the walker stands on the ground after 90 frames (on floor %s, %.2f m over it)" % [w.is_on_floor(), w.global_position.y - gy],
		w.is_on_floor() and absf(w.global_position.y - gy) < 0.6)


func _check_town() -> void:
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	var t: RefCounted = scene.get("town")
	var laid: Dictionary = t.get("laid")
	var want: int = (laid["lots"] as Array).size() + (laid["gates"] as Array).size() + int(st.get("towers", 0)) + 11
	# headless runs never use the cook cache (krator/cook.gd: off headless), so every kit texture is decoded fresh here; the
	# windowed load a player sees is timed by the perf gate (esper_perf.gd). This ceiling only catches a regression.
	ok("the town loads and builds headless, uncached, in under 90 s (%d ms)" % int(m.get("town_ms", -1)), bool(m.get("town_loaded", false)) and int(m.get("town_ms", 99999)) < 90000)
	ok("every laid building is a kit piece, none a massing box (%d placed, %d from kits, %d boxes)" % [int(st.get("lots_placed", 0)), int(st.get("kit_lots", 0)), int(st.get("massing_lots", 0))],
		int(st.get("lots_placed", 0)) == want and int(st.get("massing_lots", 1)) == 0, "want %d" % want)
	ok("the wall: %d runs built with %d merlons, %d scaffolded with %d poles, %d gate-houses, %d towers" % [int(st.get("wall_runs_built", 0)), int(st.get("merlons", 0)),
		int(st.get("wall_runs_scaffold", 0)), int(st.get("scaffold_poles", 0)), int(st.get("gate_houses", 0)), int(st.get("towers", 0))],
		int(st.get("wall_runs_built", 0)) >= 20 and int(st.get("wall_runs_scaffold", 0)) >= 20 and int(st.get("gate_houses", 0)) == 3 and int(st.get("merlons", 0)) > 200)
	ok("the gardens: %d plots, %d date palms, %d dead in the burnt plots" % [int(st.get("plots", 0)), int(st.get("palms", 0)), int(st.get("dead_palms", 0))],
		int(st.get("plots", 0)) >= 60 and int(st.get("palms", 0)) >= 300 and int(st.get("dead_palms", 0)) >= 20)
	# the gardens' shades (the owner, 2026-12-13): every plot within a short walk of one, none on a plot, a lot or a road
	var lz: Dictionary = t.get("laid")
	var shades: Array = []
	for L_v: Variant in (lz["lots"] as Array):
		if bool((L_v as Dictionary).get("field_shade", false)):
			shades.append(L_v)
	var far_plot := 0.0
	for f_v: Variant in (lz["fields"] as Array):
		var fp := Vector2(float(f_v["x"]), float(f_v["z"]))
		var nd := 1e9
		for sh_v: Variant in shades:
			nd = minf(nd, fp.distance_to(Vector2(float(sh_v["x"]), float(sh_v["z"]))))
		far_plot = maxf(far_plot, nd)
	var on_plot := 0
	for sh_v: Variant in shades:
		var sp := Vector2(float(sh_v["x"]), float(sh_v["z"]))
		for f_v: Variant in (lz["fields"] as Array):
			if bool(t.call("_in_rect", sp, f_v, 4.8)):
				on_plot += 1
	ok("the gardens' shades: %d (the Dasri way-shade), every plot within %.0f m of one, %d on a plot" % [shades.size(), far_plot, on_plot],
		shades.size() >= 40 and far_plot <= 70.0 and on_plot == 0 and int(st.get("field_shades", 0)) == shades.size())
	ok("no English Label3D in the world (godot/CLAUDE.md rule 4)", _count_class(scene, "Label3D") == 0)
	var fig_left := 0
	var city: KratorMultikitCity = t.get("city")
	for pk: String in city.protos.keys():
		for s_v: Variant in ((city.protos[pk] as Dictionary)["surfaces"] as Array):
			if str((s_v as Dictionary).get("fam", "")).ends_with("fig"):
				fig_left += 1
	ok("no box townsfolk baked into the kits (%d `fig` surfaces dropped, %d tris; %d left)" % [int(st.get("kit_folk_surfaces_dropped", 0)), int(st.get("kit_folk_tris_dropped", 0)), fig_left],
		fig_left == 0)   # (9280ab8dd took the figures out of the kits themselves, so a fresh pack has none to drop)
	# the static architecture (Skywatch's rule: the door and lamp rigs animate and toggle, and are paid for in the perf gate's draw calls)
	var rigs: int = 0
	for rn in ["EsperWorld/TownRoot/Buildings/Lights", "EsperWorld/TownRoot/Buildings/Doors"]:
		var rnode: Node = scene.get_node_or_null(rn)
		if rnode != null:
			rigs += _count_class(rnode, "MeshInstance3D")
	var mi_count: int = _count_class(scene.get_node("EsperWorld/TownRoot"), "MeshInstance3D") + _count_class(scene.get_node("EsperWorld/WallRoot"), "MeshInstance3D") - rigs
	print("  door and lamp rig meshes (measured in the perf gate): ", rigs)
	var brk := {}
	for ch in scene.get_node("EsperWorld/TownRoot").get_children():
		brk[str(ch.name)] = _count_class(ch, "MeshInstance3D")
	var bld: Node = scene.get_node_or_null("EsperWorld/TownRoot/Buildings")
	if bld != null:
		for ch2 in bld.get_children():
			brk["Buildings/" + str(ch2.name)] = _count_class(ch2, "MeshInstance3D")
	print("  MeshInstance3D by node: ", brk)
	var tms := {}
	for k: String in st.keys():
		if k.begins_with("ms_"):
			tms[k] = st[k]
	print("  build times: ", tms, "  gate doors opened: ", st.get("gate_doors", -1))
	ok("static MeshInstance3D in the town and wall roots under 1,200 (%d; the kits batched as %d MultiMeshes, %d after the 120 m cells; %d palm cells)" % [mi_count,
		int(st.get("multimesh_nodes", 0)), int(st.get("multimesh_nodes_chunked", 0)), int(st.get("palm_cells", 0))], mi_count < 1200)


## stage E3: the sim layer (settlements/esper/PLAN.md section 6), Skywatch's invariants (godot/CLAUDE.md rule 7)
## with the clock held (the host's Hold, how Esper opens) nobody is drawn walking: one caught mid-walk stands still, not
## walking in place; once the clock runs again they walk on
func _check_hold() -> void:
	var sim: Node3D = scene.get("sim")
	var crowd: Node = scene.get("crowd")
	if sim == null or crowd == null:
		return
	var cm := float(sim.get("clock_min"))
	var d := floorf(cm / 1440.0)
	var h := fposmod(cm, 1440.0) / 60.0
	var viewer := Vector3(0.0, 763.0, 0.0)
	sim.call("tick_frame", 0.016, d, h, viewer)
	sim.call("tick_frame", 0.016, d, h, viewer)          # (held: the same moment twice)
	var walking_held := 0
	var drawn := 0
	for e_v: Variant in (crowd.get("npcs") as Array):
		var e: Dictionary = e_v
		if e.has("world_pos"):
			drawn += 1
			if bool(e.get("moving", false)) and not bool(e.get("fight", false)):
				walking_held += 1
	sim.call("tick_frame", 0.016, d, h + 0.01, viewer)   # (the clock on: some walk again)
	var walking_on := 0
	for e_v2: Variant in (crowd.get("npcs") as Array):
		if bool((e_v2 as Dictionary).get("moving", false)):
			walking_on += 1
	ok("with the clock held nobody walks in place (%d of %d drawn walking); with it running again %d walk" % [walking_held, drawn, walking_on], walking_held == 0 and drawn > 0)


func _check_sim() -> void:
	var sim: Node3D = scene.get("sim")
	ok("the sim layer is built", sim != null)
	if sim == null:
		return
	var m: Dictionary = scene.get("metrics")
	var sm: Dictionary = sim.get("metrics")
	var cits: Array = sim.get("citizens")
	ok("the town's people: %d citizens in %d households, %d without a bed (%d ms)" % [cits.size(), int(sm.get("households", 0)), int(sm.get("homeless", -1)), int(m.get("sim_ms", -1))],
		cits.size() >= 700 and cits.size() <= 900 and int(sm.get("homeless", 1)) == 0)
	var roles := {}
	for c_v: Variant in cits:
		var r: String = str((c_v as Dictionary)["role"])
		roles[r] = int(roles.get(r, 0)) + 1
	print("  roles: ", roles, "  setup: nav %s ms, people %s ms, camels+pool %s ms, warm %s ms" % [sm.get("ms_nav"), sm.get("ms_people"), sm.get("ms_camels_pool"), sm.get("ms_warm")])
	ok("the lancers and the militia stand watch (%d lancers, %d militia)" % [int(roles.get("lancer", 0)), int(roles.get("militia", 0))], int(roles.get("lancer", 0)) == 20 and int(roles.get("militia", 0)) >= 15)
	sim.call("reset_ledger")
	var t0 := Time.get_ticks_msec()
	var d0: float = floor(float(sim.get("clock_min")) / 1440.0)
	# two days and a night, in hours, the camels placed each hour (the headway measured as they file in and out)
	var min_sep := 1e9
	var sleep_check := {}
	var day_out := {}
	var seat_peak := 0
	var seat_bad: Array = []
	var seat_acts := {}
	for hstep in range(1, 50):
		var tgt: float = (d0 + 1.0) * 1440.0 + float(hstep) * 60.0
		sim.call("step_minutes", tgt - float(sim.get("clock_min")))
		for sub in range(6):
			sim.call("step_minutes", 0.0)
		sim.call("_update_camels")
		var hr: int = hstep % 24
		if hr == 2 and sleep_check.is_empty():
			var asleep := 0
			for c_v: Variant in cits:
				if str((c_v as Dictionary)["act"]) == "SLEEP":
					asleep += 1
			sleep_check = {"asleep": asleep, "off_bed": int(sim.call("off_bed_sleepers"))}
		if hr == 10 and day_out.is_empty():
			var outd := 0
			var working := 0
			for c_v: Variant in cits:
				var cp: Dictionary = sim.call("citizen_pos", c_v)
				if bool(cp["outdoor"]):
					outd += 1
				if str((c_v as Dictionary)["act"]) == "WORK":
					working += 1
			day_out = {"out": outd, "work": working, "stacked": int(sim.call("stacked_pairs", 0.6))}
		var sr: Dictionary = sim.call("seat_report")
		if int(sr.get("sat", 0)) > seat_peak:
			seat_peak = int(sr.get("sat", 0))
			seat_acts = sr.get("by_act", {})
		seat_bad.append_array(sr.get("audit", []) as Array)
		seat_bad.append_array(sr.get("wrong", []) as Array)
	var ms := Time.get_ticks_msec() - t0
	sm = sim.get("metrics")
	var rep: Dictionary = sim.call("get_ledger_report")
	ok("two days run in %d ms (49 hours of %d citizens)" % [ms, cits.size()], ms < 60000)
	ok("at 2 in the night the town sleeps in its beds (%d asleep, %d off a bed)" % [int(sleep_check.get("asleep", 0)), int(sleep_check.get("off_bed", -1))],
		int(sleep_check.get("asleep", 0)) > int(cits.size() * 0.75) and int(sleep_check.get("off_bed", 1)) == 0)
	ok("at 10 in the morning the town works (%d at work, %d outdoors)" % [int(day_out.get("work", 0)), int(day_out.get("out", 0))],
		int(day_out.get("work", 0)) > 200 and int(day_out.get("out", 0)) > 30)
	var srep: Dictionary = sim.call("seat_report")
	ok("the furnished rooms' seats: %d (%d at a table, %d tables, %d hearths); at most %d sat at once %s; no seat held twice %s" % [int(srep.get("seats", 0)),
		int(srep.get("at_tables", 0)), int(srep.get("tables", 0)), int(srep.get("hearths", 0)), seat_peak, str(seat_acts), str(seat_bad.slice(0, 4))],
		int(srep.get("seats", 0)) >= 8 and seat_peak >= 3 and seat_bad.is_empty())
	ok("nobody stands inside anybody: %d pairs of people outdoors closer than 0.6 m" % int(day_out.get("stacked", -1)), int(day_out.get("stacked", 1)) == 0)
	ok("the people eat, drink and buy (%d meals, %d drinks; %.0f units bought in %d purchases, %.0f from the granary's dole; %d went hungry; wage %.2f), and the works make (%.0f units)" % [
		int(sm["meals"]), int(sm["drinks"]), float(sm.get("bought_units", 0.0)), int(sm["purchases"]), float(sm.get("dole_units", 0.0)), int(sm.get("hungry", 0)),
		float(sm.get("wage", 0.0)), float(sm["produced"])],
		int(sm["meals"]) > cits.size() * 2 and int(sm["drinks"]) > cits.size() and float(sm.get("bought_units", 0.0)) > float(sm.get("dole_units", 0.0))
		and int(sm.get("hungry", 0)) == 0 and float(sm["produced"]) > 100.0)
	# nobody stuck going from shop to shop: at most a tenth of the town is out buying at once
	var buying := 0
	for c_v: Variant in cits:
		if str((c_v as Dictionary)["act"]) == "BUY":
			buying += 1
	ok("nobody is stuck shopping (%d out buying at the end)" % buying, buying < cits.size() / 10)
	ok("caravans come, trade and go (%d arrived, %d traded, %d left)" % [int(sm["caravan_arrivals"]), int(sm["caravan_trades"]), int(sm["caravan_departures"])],
		int(sm["caravan_arrivals"]) >= 3 and int(sm["caravan_trades"]) == int(sm["caravan_arrivals"]) and int(sm["caravan_departures"]) >= 2)
	ok("the camels file at >= 4.8 m (closest %.2f m)" % float(sm["min_camel_sep"]), float(sm["min_camel_sep"]) >= 4.8 and float(sm["min_camel_sep"]) < 1e8)
	ok("every route found (%d failures)" % int(sm["route_failures"]), int(sm["route_failures"]) == 0)
	var goods: Dictionary = rep["goods"]
	var gl := ""
	for g: String in ["bread", "dates", "grain", "tools", "cloth", "salt"]:
		if goods.has(g):
			gl += " %s %.1f (made %.1f, eaten %.1f, in %.1f, out %.1f)" % [g, float(goods[g]["closing"]), float(goods[g]["made"]), float(goods[g]["consumed"]), float(goods[g]["imported"]), float(goods[g]["exported"])]
	print("  books:", gl)
	print("  food: no open shop %d times, hungry %d, food shops: %s" % [int(sm.get("no_food_shop", 0)), int(sm.get("hungry", 0)), _food_shops(sim)])
	ok("the ledger closes: goods residual %.5f, money %.5f" % [float(rep["max_abs_residual"]), float(rep["money_residual"])], bool(rep["ok"]))
	ok("no placeholder box NPCs (%d)" % int(sm["box_npcs_vis"]), int(sm["box_npcs_vis"]) == 0 and _count_class(scene.get_node("EsperWorld/PeopleRoot"), "MultiMeshInstance3D") == int((sim.get("camels_mmi") as Array).size()) + int((sim.get("riding_mmi") as Array).size()))


var _dbg_farm := {}


func _food_shops(sim: Node3D) -> String:
	var s := ""
	var places: Dictionary = sim.get("places")
	for id: String in places.keys():
		var p: Dictionary = places[id]
		var food := []
		for g: String in ["bread", "dates", "grain"]:
			if (p["shop"] as Array).has(g):
				food.append("%s %.0f" % [g, float((p["stock"] as Dictionary).get(g, 0.0))])
		if not food.is_empty():
			s += " %s[%s] till %.0f;" % [str(p["key"]), ", ".join(food), float(sim.call("till_t", id))]
	return s


## stage E4: the raids (settlements/esper/PLAN.md section 6): the bell, the gates, the take booked as stolen
func _check_raids() -> void:
	var sim: Node3D = scene.get("sim")
	if sim == null:
		return
	var band: Dictionary = sim.get("band")
	ok("the Bani Qaht are read from the tune with BF-05's appetite (%s, %d riders, wants %s)" % [band.get("name", "?"), int(band.get("riders_now", 0)), str(band.get("wants", []))],
		not band.is_empty() and str(band.get("template", "")) == "BF-05" and (band.get("wants", []) as Array).size() > 0 and (band.get("wants", []) as Array)[0] == "water")
	var cal: Array = sim.call("raid_calendar", 0, 120)
	var tight := 0
	for i in range(cal.size() - 1):
		if int(cal[i + 1]) - int(cal[i]) < int(band["cooldownDays"]):
			tight += 1
	ok("the raid calendar: %d raids in 120 days, none inside the %d-day cooldown (%d)" % [cal.size(), int(band["cooldownDays"]), tight], cal.size() >= 6 and cal.size() <= 30 and tight == 0)
	var t_live := Time.get_ticks_msec()
	var town: RefCounted = scene.get("town")
	var dead0: int = int((town.get("stats") as Dictionary).get("dead_palms", 0))
	# a forced raid on the outer gardens at 16:40, with the field hands out and the day's heaps at the field edges
	var day: float = floor(float(sim.get("clock_min")) / 1440.0) + 1.0
	sim.call("step_minutes", day * 1440.0 + 15.0 * 60.0 - float(sim.get("clock_min")))
	var guard := 0
	while not (sim.get("raid") as Dictionary).is_empty() and guard < 48:
		# a raid of the band's own calendar is in hand: let it run out first
		sim.call("step_minutes", 30.0)
		guard += 1
	if guard > 0:
		day += 1.0
		sim.call("step_minutes", day * 1440.0 + 15.0 * 60.0 - float(sim.get("clock_min")))
	sim.call("reset_ledger")
	var r: Dictionary = sim.call("make_raid", "fields", day * 1440.0 + 16.0 * 60.0 + 40.0)
	ok("a raid is made on the outer gardens (%d plots, the riders out %.0f min before contact, the bell at %.0f min)" % [(r.get("plots", []) as Array).size(),
		float(r.get("t_contact", 0)) - float(r.get("t_ride", 0)), float(r.get("t_contact", 0)) - float(r.get("t_spot", 0))],
		not r.is_empty() and (r["plots"] as Array).size() >= 3 and float(r["t_contact"]) - float(r["t_spot"]) >= 8.0)
	r["force_outcome"] = "mauled"
	var out_before := 0
	var cits: Array = sim.get("citizens")
	sim.call("step_minutes", float(r["t_spot"]) - 4.0 - float(sim.get("clock_min")))
	for c_v: Variant in cits:
		if not bool(sim.call("inside_wall", (sim.call("citizen_pos", c_v) as Dictionary)["pos"])):
			out_before += 1
		if str((c_v as Dictionary)["role"]) == "farmer":
			var k: String = str((c_v as Dictionary)["act"])
			_dbg_farm[k] = int(_dbg_farm.get(k, 0)) + 1
	var heaps := 0.0
	for fid: Variant in r["plots"]:
		for g: String in ["grain", "dates"]:
			heaps += float((((sim.get("places") as Dictionary)[fid] as Dictionary)["stock"] as Dictionary).get(g, 0.0))
	# the bell: riding in, still out of sight; then rung
	var seen := {"riders_mounted": 0}
	sim.call("step_minutes", 2.0)
	sim.call("_update_camels")
	seen["riders_mounted"] = int((sim.get("metrics") as Dictionary).get("raider_camels_drawn", 0))
	sim.call("step_minutes", float(r["t_spot"]) + 1.0 - float(sim.get("clock_min")))
	var acts := {}
	for c_v: Variant in cits:
		var a: String = str((c_v as Dictionary)["act"])
		acts[a] = int(acts.get(a, 0)) + 1
	print("  before the bell: %d people outside the wall, %.1f units in the target plots' heaps; at the bell: %s" % [out_before, heaps, str(acts)])
	print("  the field hands before the bell: ", _dbg_farm)
	ok("the bell rings: the town shelters, the militia goes to the wall, the lancers turn out (%d shelter, %d defend, %d sally or muster)" % [int(acts.get("SHELTER", 0)),
		int(acts.get("DEFEND", 0)), int(acts.get("SALLY", 0)) + int(acts.get("MUSTER", 0))],
		bool(sim.get("alarm")) and int(acts.get("SHELTER", 0)) > 600 and int(acts.get("DEFEND", 0)) >= 15 and int(acts.get("SALLY", 0)) + int(acts.get("MUSTER", 0)) >= 16)
	sim.call("step_minutes", float(r["t_shut"]) + 1.0 - float(sim.get("clock_min")))
	ok("the gates shut once the field hands are in: %d of %d outside before the bell, %d left outside at the shut, the doors %s" % [out_before, cits.size(), int(r["outside_at_shut"]),
		"shut" if not bool(sim.get("gates_open")) else "OPEN"], out_before >= 20 and int(r["outside_at_shut"]) == 0 and not bool(sim.get("gates_open")))
	# what is left in the plots once the hands are in (they carry their picked baskets in through the day and as they run
	# for the gate: es_sim_layer.gd _carry_crop), which is what the riders find
	var heaps_left := 0.0
	for fid2: Variant in r["plots"]:
		for g2: String in ["grain", "dates"]:
			heaps_left += float((((sim.get("places") as Dictionary)[fid2] as Dictionary)["stock"] as Dictionary).get(g2, 0.0))
	sim.call("step_minutes", float(r["t_contact"]) + 2.0 - float(sim.get("clock_min")))
	var raiders: Array = sim.call("raider_actors")
	var on_foot := 0
	for a_v: Variant in raiders:
		if not bool((a_v as Dictionary).get("mounted", false)):
			on_foot += 1
	sim.call("_update_camels")
	var sm: Dictionary = sim.get("metrics")
	var rep: Dictionary = sim.call("get_ledger_report")
	var stolen := 0.0
	for g: String in (rep["goods"] as Dictionary).keys():
		stolen += float(((rep["goods"] as Dictionary)[g] as Dictionary)["stolen"])
	var dead1: int = int((town.get("stats") as Dictionary).get("dead_palms", 0))
	print("  the raid: ", (sim.call("raid_report") as Dictionary)["raids"][-1])
	ok("they come on camels in file and go in on foot (%d mounted on the way, %d on foot at the gardens, camels %.2f m apart at the closest)" % [int(seen["riders_mounted"]), on_foot,
		float(sm.get("min_raider_camel_sep", 0.0))], int(seen["riders_mounted"]) > 0 and on_foot >= 20 and float(sm.get("min_raider_camel_sep", 0.0)) >= 4.8)
	ok("mauled: the heaps taken and booked as stolen (%.1f units of the %.1f left at the shut, %.1f before the bell), %d plots burnt (%d palms charred)" % [stolen,
		heaps_left, heaps, (r["burnt"] as Array).size(), dead1 - dead0],
		stolen > 0.0 and absf(stolen - heaps_left) < 0.01 + heaps_left * 0.05 and (r["burnt"] as Array).size() >= 2 and dead1 > dead0)
	ok("the ledger still closes with the take as stolen: goods %.5f, money %.5f" % [float(rep["max_abs_residual"]), float(rep["money_residual"])], bool(rep["ok"]))
	sim.call("step_minutes", float(r["t_clear"]) + 2.0 - float(sim.get("clock_min")))
	var left := 0
	for c_v: Variant in cits:
		if str((c_v as Dictionary)["act"]) in ["SHELTER", "DEFEND", "SALLY", "MUSTER"]:
			left += 1
	ok("the all-clear: the gates open and the town goes back to its day (%d still at raid posts)" % left, not bool(sim.get("alarm")) and bool(sim.get("gates_open")) and left == 0)
	# a second raid left to the town's own defence (the outcome from who is there), after the band is gone
	sim.call("step_minutes", float(r["t_gone"]) + 1.0 - float(sim.get("clock_min")))
	var r2: Dictionary = sim.call("make_raid", "fields", float(sim.get("clock_min")) + 120.0)
	sim.call("step_minutes", float(r2.get("t_gone", sim.get("clock_min"))) + 1.0 - float(sim.get("clock_min")))
	var rep2: Dictionary = sim.call("get_ledger_report")
	var dv: Dictionary = r2.get("defence", {})
	ok("a raid the town answers itself ends in one of the four (%s: %d lancers, %d militia against %d riders, ratio %.2f), the books closed" % [str(r2.get("outcome", "?")),
		int(dv.get("lancers", 0)), int(dv.get("militia", 0)), int(r2.get("riders", 0)), float(r2.get("ratio", 0.0))],
		str(r2.get("outcome", "")) in ["passed", "tolled", "mauled", "broken"] and int(r2.get("outside_at_shut", 1)) == 0 and bool(rep2["ok"]))
	# the band is about: the next train out waits for a group departure under an escort of lancers
	sim.call("step_minutes", 22.0 * 60.0)
	sm = sim.get("metrics")
	ok("after a raid the trains leave together under escort (%d escorted)" % int(sm.get("escorted_trains", 0)), int(sm.get("escorted_trains", 0)) >= 1)
	ok("the raids ran in %d ms" % (Time.get_ticks_msec() - t_live), true)


## the interiors (esper/es_interiors.gd): the reeve's house furnished, every khan and serai sleeper on a drawn bunk
func _check_interiors() -> void:
	var it: RefCounted = scene.get("interiors")
	var sim: Node3D = scene.get("sim")
	if it == null or sim == null:
		ok("the interiors are built", false)
		return
	var st: Dictionary = it.get("stats")
	var m: Dictionary = scene.get("metrics")
	var ld: KratorVehiclesLoader = it.get("loader")
	if ld != null:
		print("  catalog-props: ", ld.loaded_collections.get("catalog-props", {}))
	ok("the interiors: %d pieces from the catalog (%d bunks), %d colliders, %d missing, in %d ms" % [int(st.get("pieces", 0)), int(st.get("bunks", 0)), int(st.get("colliders", 0)),
		(st.get("missing", []) as Array).size(), int(m.get("interiors_ms", -1))],
		int(st.get("pieces", 0)) >= 50 and int(st.get("bunks", 0)) >= 40 and (st.get("missing", []) as Array).is_empty() and int(st.get("colliders", 0)) == int(st.get("pieces", 0)))
	# the bunks never overlap (in each building's own frame, quarter turns: footprints as boxes), and every sleeper whose
	# home is the khan or the serai has a bed on one
	var places: Dictionary = sim.get("places")
	var overlaps := 0
	var bunk_pos := {}
	for pid: String in places.keys():
		var bunks: Array = (places[pid] as Dictionary).get("bunks", [])
		for i in range(bunks.size()):
			var a: Dictionary = bunks[i]
			bunk_pos["%.2f,%.2f" % [(a["pos"] as Vector2).x, (a["pos"] as Vector2).y]] = true
			for j in range(i + 1, bunks.size()):
				var b: Dictionary = bunks[j]
				var ha := Vector2(0.5, 1.0) if absf(sin(float(a["ry_local"]))) < 0.5 else Vector2(1.0, 0.5)
				var hb := Vector2(0.5, 1.0) if absf(sin(float(b["ry_local"]))) < 0.5 else Vector2(1.0, 0.5)
				if absf(float(a["u"]) - float(b["u"])) < ha.x + hb.x - 0.01 and absf(float(a["v"]) - float(b["v"])) < ha.y + hb.y - 0.01:
					overlaps += 1
	var on_bunk := 0
	var off_bunk := 0
	for c_v: Variant in (sim.get("citizens") as Array):
		var c: Dictionary = c_v
		var home: Dictionary = places.get(str(c["home"]), {})
		if not str(home.get("key", "")) in ["vern_caravanserai", "ds_jabal_caravanserai"]:
			continue
		var bp: Vector2 = c["bed"]
		if bunk_pos.has("%.2f,%.2f" % [bp.x, bp.y]):
			on_bunk += 1
		else:
			off_bunk += 1
	ok("the khan and the serai sleep on drawn bunks (%d on a bunk, %d not; %d bunks overlapping)" % [on_bunk, off_bunk, overlaps], on_bunk >= 40 and off_bunk == 0 and overlaps == 0)
	# the furnished rooms: no two pieces in one room overlap (in the room's own frame, quarter turns), every piece in the box
	var recs: Array = st.get("records", [])
	var by_room := {}
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		if r.has("room") and r.has("u"):
			if not by_room.has(r["room"]):
				by_room[r["room"]] = []
			(by_room[r["room"]] as Array).append(r)
	var clash := 0
	var clash_eg := ""
	for rid: String in by_room.keys():
		var rs: Array = by_room[rid]
		for i in range(rs.size()):
			for j in range(i + 1, rs.size()):
				var a: Dictionary = rs[i]
				var b: Dictionary = rs[j]
				var ma: Dictionary = (ld.get_proto("catalog-props", str(a["key"]), 0) as Dictionary).get("meta", {})
				var mb: Dictionary = (ld.get_proto("catalog-props", str(b["key"]), 0) as Dictionary).get("meta", {})
				var ha := Vector2(float(ma.get("w", 1.0)), float(ma.get("d", 1.0))) * 0.5
				var hb := Vector2(float(mb.get("w", 1.0)), float(mb.get("d", 1.0))) * 0.5
				if int(a["q"]) % 2 == 1:
					ha = Vector2(ha.y, ha.x)
				if int(b["q"]) % 2 == 1:
					hb = Vector2(hb.y, hb.x)
				if absf(float(a["u"]) - float(b["u"])) < ha.x + hb.x - 0.02 and absf(float(a["v"]) - float(b["v"])) < ha.y + hb.y - 0.02:
					clash += 1
					if clash_eg == "":
						clash_eg = "%s: %s / %s" % [rid, a["key"], b["key"]]
	ok("the furnished rooms: %d (the reeve's, the khan's, the serai's and %d public houses), %d pieces overlapping%s" % [by_room.size(), int(st.get("public_rooms", 0)), clash,
		(" e.g. " + clash_eg) if clash_eg != "" else ""], int(st.get("public_rooms", 0)) >= 10 and clash == 0)


## the desert round the town (esper/es_desert.gd): every layer there, none of it on the town, its gardens or its tracks
func _check_desert() -> void:
	var d: Node3D = scene.get("desert")
	if d == null:
		ok("the desert is dressed", false, "no desert node")
		return
	# the rings round a point in the open desert north of the town (the camera starts in the market)
	d.call("rebuild", Vector3(40.0, float(scene.call("height_at", 40.0, -420.0)), -420.0))
	var ds: Dictionary = d.get("stats")
	var rocks: Node3D = d.get("rocks")
	rocks.call("_rebuild", Vector3(0.0, 0.0, 400.0))
	var boulders := 0
	for mmi_v: Variant in rocks.get("_mms"):
		var bm := (mmi_v as MultiMeshInstance3D).multimesh
		boulders += bm.visible_instance_count if bm.visible_instance_count >= 0 else bm.instance_count
	# the rings run on a WorkerThreadPool task, so no frame waits on them; the bound is a ring ready before the eye has
	# flown the next 30 m (about a second at fly speed), with margin for a loaded machine: 800 ms
	# nothing inside the walled town or a garden plot
	var bad := 0
	var laid: Dictionary = (scene.get("town") as RefCounted).get("laid")
	var zp := PackedVector2Array()
	for p_v: Variant in (laid.get("zone", []) as Array):
		zp.append(Vector2(float((p_v as Array)[0]), float((p_v as Array)[1])))
	# the places, from the records (a headless MultiMesh keeps no transforms): the outcrops and a ring's stones
	var pts := PackedVector2Array(d.get("outcrop_xz"))
	var res: Dictionary = d.call("_compute", Vector3(40.0, 0.0, -420.0))
	for arr_v: Variant in ((res["stones"] as Dictionary)["xfs"] as Array):
		for t_v: Variant in (arr_v as Array):
			var o3: Vector3 = (t_v as Transform3D).origin
			pts.append(Vector2(o3.x, o3.z))
	for o: Vector2 in pts:
		var in_zone := Geometry2D.is_point_in_polygon(o, zp)
		var in_ex := bool(d.call("_ex_at", o.x, o.y))
		if in_zone or in_ex:
			if bad == 0:
				print("  desert offender at (%.1f, %.1f) zone=%s ex=%s" % [o.x, o.y, in_zone, in_ex])
			bad += 1
	ok("the desert: %d boulders on the slopes, %d outcrops, %d stones and %d scrub round the eye (ring rebuilt in %.1f ms), %d on the town or its ground" % [
		boulders, int(ds.get("outcrops", 0)), int(ds.get("stones", 0)), int(ds.get("scrub", 0)), float(ds.get("ms_rebuild", 0.0)), bad],
		int(ds.get("outcrops", 0)) > 100 and int(ds.get("stones", 0)) > 100 and int(ds.get("scrub", 0)) > 50 and bad == 0 and float(ds.get("ms_rebuild", 9999.0)) < 800.0)


## heat (settlements/esper/PLAN.md section 6): the air from the region, the body's heat, seeking relief, the status window
func _check_heat() -> void:
	var sim: Node3D = scene.get("sim")
	if sim == null:
		return
	var cl: RefCounted = sim.get("climate")
	ok("the air comes from the region's temperature map (Esper's base %.1f °C; loaded %s)" % [float(cl.get("base_c")), str((sim.get("metrics") as Dictionary).get("climate_loaded"))],
		bool((sim.get("metrics") as Dictionary).get("climate_loaded", false)) and float(cl.get("base_c")) > 5.0 and float(cl.get("base_c")) < 40.0)
	var cits: Array = sim.get("citizens")
	var sm0: Dictionary = (sim.get("metrics") as Dictionary).duplicate()
	# a dead-heat afternoon: the region's deadheat weather (+14 °C) from 10:00 to 17:00
	var day: float = floor(float(sim.get("clock_min")) / 1440.0) + 1.0
	cl.set("weather", "deadheat")
	sim.call("step_minutes", day * 1440.0 + 10.0 * 60.0 - float(sim.get("clock_min")))
	var worst_struck := 0
	var at_relief := 0
	var peak_air := -99.0
	for hstep in range(14):
		sim.call("step_minutes", 30.0)
		var hs: Dictionary = sim.call("heat_summary")
		peak_air = maxf(peak_air, float(hs["air_c"]))
		worst_struck = maxi(worst_struck, int(hs["struck"]))
		if hstep == 9:
			for c_v: Variant in cits:
				var c: Dictionary = c_v
				if str(c["act"]) == "COOL_OFF" and str(((sim.get("places") as Dictionary).get(str(c["place"]), {}) as Dictionary).get("kind", "")) in ["shade", "sablah", "well", "bath"]:
					at_relief += 1
	var sm: Dictionary = sim.get("metrics")
	var cool: int = int(sm.get("cool_trips", 0)) - int(sm0.get("cool_trips", 0))
	var brk: int = int(sm.get("heat_breaks", 0)) - int(sm0.get("heat_breaks", 0))
	ok("a dead-heat afternoon (air to %.1f °C): %d trips to cool off, %d broke off work for it, %d at the shade, the gardens' shades, the tanks or the bath at 15:00, at most %d heat-struck at once" % [
		peak_air, cool, brk, at_relief, worst_struck], peak_air > 34.0 and cool > 50 and at_relief > 5 and worst_struck < int(cits.size() * 0.03))
	# a cold night: the region's gale (-14 °C), 22:00 to 05:00; the homes light their braziers, the night watch goes in to warm
	cl.set("weather", "gale")
	var sm1: Dictionary = (sim.get("metrics") as Dictionary).duplicate()
	sim.call("step_minutes", (day * 1440.0 + 22.0 * 60.0) - float(sim.get("clock_min")))
	var worst_cold := 0
	var night_air := 99.0
	for hstep2 in range(14):
		sim.call("step_minutes", 30.0)
		var hs2: Dictionary = sim.call("heat_summary")
		night_air = minf(night_air, float(hs2["air_c"]))
		worst_cold = maxi(worst_cold, int(hs2["cold"]))
	var warm: int = int((sim.get("metrics") as Dictionary).get("warm_trips", 0)) - int(sm1.get("warm_trips", 0))
	ok("a cold night (air down to %.1f °C): %d trips to warm up, at most %d cold at once (homes on their braziers)" % [night_air, warm, worst_cold],
		night_air < 10.0 and warm > 0 and worst_cold < int(cits.size() * 0.1))
	cl.set("weather", "clear")
	var sd: Dictionary = sim.call("get_citizen_status_data", 5)
	ok("the status window's data carries body heat (%s: %s, %s)" % [str(sd.get("name", "?")), str((sd.get("heat", {}) as Dictionary).get("label", "?")),
		str((sd.get("heat", {}) as Dictionary).get("where", "?"))], sd.has("heat") and sd.has("need_bars") and str(sd.get("name", "")) != "")
	# the walker in the open market at a dead-heat 15:00 warms; under the khan's roof it does not
	var host: Node = scene.get("host")
	cl.set("weather", "deadheat")
	sim.call("step_minutes", (day + 1.0) * 1440.0 + 14.0 * 60.0 - float(sim.get("clock_min")))
	scene.set("walk_mode", true)
	scene.call("_place_walker", 4.0, 40.0)
	host.set("walker_heat", 0.0)
	host.set("_last_clock_min", -1.0)
	host.call("_tick_walker_heat")
	sim.call("step_minutes", 40.0)
	host.call("_tick_walker_heat")
	var h_sun: float = float(host.get("walker_heat"))
	var w_sun: String = str(host.get("walker_where"))
	ok("the walker in the market at a dead-heat 14:40 heats up (%s, felt %.1f °C, heat %.2f)" % [w_sun, float(host.get("walker_felt")), h_sun], h_sun > 0.3)
	cl.set("weather", "clear")
	# the clock set back (a known issue): the town is not all out walking at once afterwards
	sim.call("jump_to", float(floor(float(sim.get("clock_min")) / 1440.0)), 10.0)
	var out_after := 0
	for c_v: Variant in cits:
		if bool((sim.call("citizen_pos", c_v) as Dictionary)["moving"]):
			out_after += 1
	ok("after the clock is set back, nobody is left walking from the old task (%d walking)" % out_after, out_after == 0)
	var rep: Dictionary = sim.call("get_ledger_report")
	ok("the ledger still closes after the heat runs: goods %.5f, money %.5f" % [float(rep["max_abs_residual"]), float(rep["money_residual"])], bool(rep["ok"]))


func _count_class(n: Node, cls: String) -> int:
	var c := 1 if n.is_class(cls) else 0
	for ch in n.get_children():
		c += _count_class(ch, cls)
	return c


var _walk_pts: Array = []
var _walk_i := 0
var _walk_done := false
var _walk_frames := 0


func _start_walk(pts: Array) -> void:
	_walk_pts = pts
	_walk_i = 1
	scene.call("_place_walker", (pts[0] as Vector2).x, (pts[0] as Vector2).y)


## drive the real walker (move_and_slide) through the north gate: outside, the gate, inside
func _step_walk() -> void:
	if _walk_done:
		return
	_walk_frames += 1
	var w: CharacterBody3D = scene.get("walker")
	var tgt: Vector2 = _walk_pts[_walk_i]
	var p := Vector2(w.global_position.x, w.global_position.z)
	if p.distance_to(tgt) < 1.2:
		_walk_i += 1
		if _walk_i >= _walk_pts.size():
			_walk_done = true
			ok("the walker passes the North Gate from the halt into the town (%d frames)" % _walk_frames, true)
			return
		tgt = _walk_pts[_walk_i]
	var d := (tgt - p).normalized()
	scene.set("yaw", atan2(-d.x, -d.y))
	w.velocity = Vector3(d.x * 6.0, -2.0, d.y * 6.0)
	w.move_and_slide()
	if _walk_frames > 2400:
		_walk_done = true
		var hit := ""
		for ci in range(w.get_slide_collision_count()):
			var kc := w.get_slide_collision(ci)
			var cn: Node = kc.get_collider() as Node
			hit += " | %s/%s shape %d at %s n %s" % [str(cn.get_parent().name) if cn != null and cn.get_parent() != null else "?", str(cn.name) if cn != null else "?", kc.get_collider_shape_index(), str(kc.get_position()), str(kc.get_normal())]
		ok("the walker passes the North Gate from the halt into the town", false, "stuck at %s heading for %s%s" % [str(p), str(tgt), hit])


func _finish() -> void:
	print("esper_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
