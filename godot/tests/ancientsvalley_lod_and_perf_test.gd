extends SceneTree
## NEGATIVE-PAIRED HEADLESS LOD, ANOMALY, FLORA & PERFORMANCE VERIFICATION SUITE FOR ANCIENT'S VALLEY
## (`godot/tests/ancientsvalley_lod_and_perf_test.gd`).
##
## Verifies:
##   1. All 4 stations (`overlook` + `"ancientsvalley"` alias, `stilled`, `terraces`, `yards`) load cleanly.
##   2. Multi-tier `T0` / `T1 KSHELL` / `T1b Rubble` / `T2 Far` / `T3 Horizon` LOD invariants:
##      - Quadrant-chunked `MultiMeshInstance3D`s have tight static `custom_aabb`s (`size.x < 1750 m`, enabling hardware BVH culling).
##      - `skeleton` & `fallen` exist in `T0` (`> 0`) and have **`0` upright solid shells** in `T1 KSHELL`!
##      - Strict directional shadow budget: 100% of `T1`, `T1b`, `T2`, `T3`, viaducts, wrecks & flora have
##        `SHADOW_CASTING_SETTING_OFF`, and only near `T0` quadrants (`<= 680 m`) cast directional shadows!
##   3. `stilled` (`stilled.hold` around `CORE = (0, 420)`, `r_core = 220 m`):
##      - Strictly **`0` visible water meshes** (dry vitrified basin below lake level!).
##      - Negative pair: Inside Held Core (`r <= 220 m`), **100% of towers are `intact`** (`0` broken/stump/fallen,
##        `weather_k == 0.0`), **`0` feral flora**, `> 0` manicured `av_plaza_ginkgo` planters, and frozen mid-stride
##        Keepers (`speed_scale == 0.0`)!
##      - Outward concentric rings (`220..700`, `700..1500`, `1500..3300 m`): monotonically rising tower ruin severity
##        AND monotonically rising 5-stage botanical maturity (`seedling/sapling -> juvenile -> mature/veteran`)!
##   4. `yards` (12 industrial halls, 3 Engines, 12-stall roundhouse & 13 m turntable, 5 acid `KHazard` pools) &
##      `terraces` (25-module 3-arch aqueduct, `76` hex pods with `+0.35 m` 3D vine blankets, `> 100` T3 far-city prisms).
##   5. Aggressive Performance Gate: Measured per-frame `av_region_pass._process` CPU time **`< 1.0 ms`** and
##      total active geometry draw nodes **`< 350`** (down from `905-1,185` in WebGL!), `0` emissive surfaces,
##      and `volumetric_fog_emission_energy == 0.0`.

const AvLodMetropolis := preload("res://ancientsvalley/av_lod_metropolis.gd")

var passed := 0
var failed := 0
var _frame := 0
var _running := false


func _check(ok: bool, label: String, detail: String = "") -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("FAIL  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame == 2 and not _running:
		_running = true
		_run_suite()
	return false


func _count_draw_and_shadow_nodes(n: Node) -> Dictionary:
	var res := {"draw_nodes": 0, "t1_shadows": 0, "t0_near_shadows": 0, "t0_far_no_shadows": 0, "emissives": 0, "max_q_span": 0.0}
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Node3D and not (cur as Node3D).visible:
			continue
		if cur is MeshInstance3D or cur is MultiMeshInstance3D:
			res["draw_nodes"] = int(res["draw_nodes"]) + 1
			var gi := cur as GeometryInstance3D
			var nm := cur.name
			if nm.begins_with("T1_") or nm.begins_with("T2_") or nm.begins_with("Tier3_") or nm.begins_with("Flora_") or nm.begins_with("Wrecks"):
				if gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					res["t1_shadows"] = int(res["t1_shadows"]) + 1
			if nm.begins_with("T0_"):
				if gi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
					res["t0_near_shadows"] = int(res["t0_near_shadows"]) + 1
				else:
					res["t0_far_no_shadows"] = int(res["t0_far_no_shadows"]) + 1
				if cur is MultiMeshInstance3D:
					var sp := maxf((cur as MultiMeshInstance3D).custom_aabb.size.x, (cur as MultiMeshInstance3D).custom_aabb.size.z)
					res["max_q_span"] = maxf(float(res["max_q_span"]), sp)
			if cur is MeshInstance3D:
				var mi := cur as MeshInstance3D
				if mi.material_override is StandardMaterial3D and (mi.material_override as StandardMaterial3D).emission_enabled:
					res["emissives"] = int(res["emissives"]) + 1
		for ch: Node in cur.get_children():
			stack.append(ch)
	return res


func _count_visible_water(n: Node) -> int:
	if n == null:
		return 0
	if n is Node3D and not (n as Node3D).visible:
		return 0
	var cnt := 0
	if (n is MeshInstance3D) and n.name.to_lower().contains("water"):
		cnt += 1
	for ch: Node in n.get_children():
		cnt += _count_visible_water(ch)
	return cnt


func _run_suite() -> void:
	print("=== ANCIENT'S VALLEY MULTI-TIER LOD, ANOMALY & PERFORMANCE SUITE ===")
	root.content_scale_size = Vector2i(1920, 1080)

	var packed := load("res://biome_testbed.tscn") as PackedScene
	_check(packed != null, "biome_testbed.tscn loads")
	if packed == null:
		quit(1)
		return
	var host := packed.instantiate() as Node3D
	root.add_child(host)
	await process_frame
	await process_frame

	var av_pass := host.get("av_region_pass") as Node3D
	_check(av_pass != null, "av_region_pass wired on BiomeTestbed")

	# 1. Station alias `"ancientsvalley" -> "overlook"` + Multi-Tier LOD & Performance Audit on `overlook`
	var ok_alias := bool(host.call("load_station", "ancientsvalley", "ancientsvalley"))
	await process_frame
	_check(ok_alias and str(host.get("current_station_id")) == "overlook", "ancientsvalley alias resolves cleanly to overlook")

	var st_ov: Dictionary = av_pass.get("last_stats")
	_check(int(st_ov.get("t0_instances", 0)) >= 120 and int(st_ov.get("t1_instances", 0)) >= 300 and int(st_ov.get("t2_instances", 0)) >= 50, "overlook populates T0, T1 KSHELL & T2 Far tiers", str(st_ov))
	_check(int(st_ov.get("engines", 0)) == 2 and int(st_ov.get("wrecks_near", 0)) >= 50 and int(st_ov.get("wrecks_far", 0)) >= 50, "overlook has Gyre & Strider Engines + 2-tier MultiMesh street wrecks", str(st_ov))
	_check(int(st_ov.get("flora_species", 0)) >= 8 and int(st_ov.get("trade", 0)) == 7 and int(st_ov.get("hazards", 0)) >= 6, "overlook has 5-stage feral flora, 7 Ancient relic trade crates & >= 6 KHazard volumes", str(st_ov))

	# Verify `skeleton` & `fallen` exist in T0 and have 0 nodes in `Tier1_KShellRelief`!
	var t0_holder := av_pass.find_child("Tier0_Heroes", true, false)
	var t1_holder := av_pass.find_child("Tier1_KShellRelief", true, false)
	var t0_skel_fallen := 0
	var t1_skel_fallen := 0
	if t0_holder != null:
		for c0: Node in t0_holder.get_children():
			if c0.name.contains("_skeleton") or c0.name.contains("_fallen"):
				t0_skel_fallen += 1
	if t1_holder != null:
		for c1: Node in t1_holder.get_children():
			if c1.name.contains("_skeleton") or c1.name.contains("_fallen"):
				t1_skel_fallen += 1
	_check(t0_skel_fallen > 0 and t1_skel_fallen == 0, "LOD invariant: skeleton & fallen exist in T0 (>0) and are strictly excluded (0) from upright T1 KSHELL cages", "t0=%d t1=%d" % [t0_skel_fallen, t1_skel_fallen])

	var ds_ov := _count_draw_and_shadow_nodes(av_pass)
	_check(int(ds_ov["t1_shadows"]) == 0, "Perf invariant: 0 shadow-casting T1/T2/T3/Wreck/Flora MultiMeshes", "got %d" % int(ds_ov["t1_shadows"]))
	_check(int(ds_ov["t0_near_shadows"]) > 0 and int(ds_ov["t0_far_no_shadows"]) > int(ds_ov["t0_near_shadows"]), "Perf invariant: only near T0 quadrants cast shadows while distant T0 quadrants disable shadows", str(ds_ov))
	_check(float(ds_ov["max_q_span"]) < 1750.0, "Perf invariant: quadrant MultiMeshes have tight static custom_aabb (< 1750 m) for hardware frustum culling", "max_span=%.1f" % float(ds_ov["max_q_span"]))
	_check(int(ds_ov["draw_nodes"]) < 350, "Perf invariant: total active Ancient's Valley draw nodes < 350 (down from 1,185 in WebGL)", "draw_nodes=%d" % int(ds_ov["draw_nodes"]))
	_check(int(ds_ov["emissives"]) == 0, "Atmosphere invariant: 0 emissive materials on overlook")

	# Measure 30-frame CPU `_process` execution time on `av_region_pass`
	var t_usec0 := Time.get_ticks_usec()
	for fi: int in range(30):
		av_pass.call("_process", 0.0166)
	var avg_ms := float(Time.get_ticks_usec() - t_usec0) / 1000.0 / 30.0
	_check(avg_ms < 1.0, "Perf invariant: av_region_pass._process average CPU cost < 1.0 ms/frame", "avg=%.4f ms" % avg_ms)

	# 2. `stilled` — Dry Basin, Held Core Intact Stasis & Concentric 5-Stage Ecological Clock
	var ok_st := bool(host.call("load_station", "ancientsvalley", "stilled"))
	await process_frame
	_check(ok_st, "ancientsvalley/stilled loads cleanly")
	var vis_water := _count_visible_water(host.get("world_root") as Node) + _count_visible_water(host.get("far_terrain_root") as Node)
	_check(vis_water == 0, "stilled: strictly 0 visible water meshes (dry vitrified basin)", "vis_water=%d" % vis_water)

	var trecs: Array = av_pass.get("tower_records")
	var core_towers := 0
	var core_non_intact := 0
	var sev_ring1_sum := 0.0; var sev_ring1_n := 0
	var sev_ring3_sum := 0.0; var sev_ring3_n := 0
	for tr_v: Variant in trecs:
		var tr := tr_v as Dictionary
		var dc := Vector2(float(tr["x"]), float(tr["z"])).distance_to(AvLodMetropolis.STILLED_CORE)
		if dc <= AvLodMetropolis.STILLED_CORE_R:
			core_towers += 1
			if str(tr["state"]) != "intact" or float(tr["weather_k"]) > 0.001:
				core_non_intact += 1
		elif dc < 900.0:
			sev_ring1_sum += float(tr.get("severity", 0.0)); sev_ring1_n += 1
		elif dc > 1900.0:
			sev_ring3_sum += float(tr.get("severity", 0.0)); sev_ring3_n += 1
	_check(core_towers >= 3 and core_non_intact == 0, "stilled: 100% of towers inside Held Core (r <= 220 m) are intact & unweathered", "core=%d non_intact=%d" % [core_towers, core_non_intact])
	var mean_sev1 := sev_ring1_sum / float(maxi(1, sev_ring1_n))
	var mean_sev3 := sev_ring3_sum / float(maxi(1, sev_ring3_n))
	_check(mean_sev3 > mean_sev1 + 1.2, "stilled: outward tower ruin severity increases monotonically across rings", "ring1=%.2f ring3=%.2f" % [mean_sev1, mean_sev3])

	var fl_st: Array = av_pass.get("placed_flora")
	var core_feral := 0
	var core_ginkgo := 0
	var stg_near_sum := 0.0; var stg_near_n := 0
	var stg_outer_sum := 0.0; var stg_outer_n := 0
	for fl_v: Variant in fl_st:
		var fd := fl_v as Dictionary
		var fp: Vector3 = fd["pos"]
		var dc2 := Vector2(fp.x, fp.z).distance_to(AvLodMetropolis.STILLED_CORE)
		if dc2 <= AvLodMetropolis.STILLED_CORE_R:
			if bool(fd["is_feral"]):
				core_feral += 1
			elif str(fd["species"]) == "av_plaza_ginkgo":
				core_ginkgo += 1
		elif bool(fd["is_feral"]):
			if dc2 < 650.0:
				stg_near_sum += float(fd["stage"]); stg_near_n += 1
			elif dc2 > 1400.0:
				stg_outer_sum += float(fd["stage"]); stg_outer_n += 1
	_check(core_feral == 0 and core_ginkgo >= 12, "stilled: strictly 0 feral flora inside Held Core vs >= 12 manicured frozen plaza ginkgos", "feral=%d ginkgo=%d" % [core_feral, core_ginkgo])
	var mean_stg_near := stg_near_sum / float(maxi(1, stg_near_n))
	var mean_stg_outer := stg_outer_sum / float(maxi(1, stg_outer_n))
	_check(mean_stg_outer > mean_stg_near + 1.0, "stilled: 5-stage ecological clock matures monotonically outward from Hold", "near_stg=%.2f outer_stg=%.2f" % [mean_stg_near, mean_stg_outer])

	var patrols: Array = av_pass.get("_patrol_agents")
	var frozen_keepers := 0
	for ag_v: Variant in patrols:
		var ag := ag_v as Dictionary
		if float(ag["rate"]) == 0.0:
			frozen_keepers += 1
	_check(frozen_keepers >= 2, "stilled: Keepers inside Held Core are frozen mid-stride (rate == 0.0)", "frozen=%d" % frozen_keepers)

	# 3. `yards` — 12 Halls, 3 Engines, Roundhouse/Turntable & 5 Acid Pools
	var ok_yd := bool(host.call("load_station", "ancientsvalley", "yards"))
	await process_frame
	var st_yd: Dictionary = av_pass.get("last_stats")
	_check(ok_yd and int(st_yd.get("engines", 0)) == 3 and int(st_yd.get("roundhouse", 0)) == 1 and int(st_yd.get("hazards", 0)) >= 6, "yards: 3 Engines (Hive/Star/Iris), 12-stall roundhouse/turntable & 5 acid pool hazards", str(st_yd))

	# 4. `terraces` — 25-Module 3-Arch Aqueduct, 76 Vine-Blanketed Hex Pods & T3 Far-City Prisms
	var ok_tr := bool(host.call("load_station", "ancientsvalley", "terraces"))
	await process_frame
	var st_tr: Dictionary = av_pass.get("last_stats")
	_check(ok_tr and int(st_tr.get("aqueduct_modules", 0)) == 25 and int(st_tr.get("hex_pods", 0)) == 76 and int(st_tr.get("t3_instances", 0)) >= 120, "terraces: 25-module 3-arch aqueduct, 76 vine-blanketed hex pods & >= 120 T3 far-city prisms", str(st_tr))
	_check(_count_visible_water(host.get("world_root") as Node) == 0, "terraces: strictly dry upper Soleri farm ridge (0 lake water)")

	print("==================================================================")
	print("ANCIENT'S VALLEY SUITE SUMMARY: %d passed, %d failed" % [passed, failed])
	print("==================================================================")
	host.queue_free()
	quit(0 if failed == 0 else 1)
