extends SceneTree
## Southern Xanadu Open-World Site Survey Probe (HANDOFF-GEMINI-OPAL-STRONGWALL-SOUTH-2026-12-19.md step 1):
## Loads `res://xanadu_open.tscn` with `--drawn`, settlement mounts off, and Opal Valley (`opal_sites`) + flora ON
## (`--no-grass`), samples `region.height_at`, `region.lake_at`, `idx.rivers`, post-carve `region_streams`, `idx.trails`,
## `opal_sites.report()`, and `flora` tree picks across all 15 southern places:
##   - Table rows (4): Strongwall, House of the Tempest, Lāitwāl, Rēnbō-Phāl (via `region.drawn_point(id)`)
##   - Proposed ≈ rows (11): Ōpal-Phōrḍ, Opal Valley Mines, Kōlḍ-Lōḍ, Strongwall posts G1-G3 & R1-R3,
##     Tempest's west-brow lookout, and Golden Tears' Rift camp (via `world_map.build().forward`)
## Writes int16 decimetre grids (`shots/south-survey/grids/<slug>-ground.{bin,json}`), `shots/south-survey/report.json`,
## `shots/south-survey/shot_batch_main.json`, and `shots/south-survey/shot_batch_posts.json`.
## Everything is written under gitignored `shots/south-survey/`; `godot/data` stays strictly read-only.
##
## Run under GPU lane lock:
##   python tools/harness.py lock --lane auto --stall 90 -- <godot> --headless --path godot --script res://tools/south_survey.gd '--' --drawn --no-lake-towns --no-erehwon --no-pher --no-thalaba --no-viridian --no-caves-of-ice --no-south-sites --no-strongbow --no-town-lods --no-grass --no-rocks --no-oh --no-twins-sites --no-gh

const KRand := preload("res://tests/rand/krand.gd")
const STEP := 4.0
const OUT_DIR_REL := "shots/south-survey"
const GRID_DIR_REL := "shots/south-survey/grids"

const SITES := [
	# 4 places already in towns.json / index.json (table_row = true)
	{"slug": "strongwall", "id": "sxan7r1sln", "name": "Strongwall", "kind": "fort", "table_row": true,
		"shape": "rect", "x0": -400.0, "x1": 400.0, "z0": -400.0, "z1": 400.0, "radius": 0.0, "group": "main"},
	{"slug": "tempest", "id": "stempest0001", "name": "House of the Tempest", "kind": "monastery", "table_row": true,
		"shape": "rect", "x0": -550.0, "x1": 550.0, "z0": -450.0, "z1": 450.0, "radius": 0.0, "group": "main"},
	{"slug": "laitwal", "id": "slaitwal0001", "name": "Lāitwāl", "kind": "town", "table_row": true,
		"shape": "rect", "x0": -800.0, "x1": 800.0, "z0": -700.0, "z1": 1100.0, "radius": 0.0, "group": "main"},
	{"slug": "renbo_phal", "id": "siridesc0001", "name": "Rēnbō-Phāl", "kind": "monastery", "table_row": true,
		"shape": "rect", "x0": -500.0, "x1": 500.0, "z0": -500.0, "z1": 500.0, "radius": 0.0, "group": "main"},
	# 11 proposed places (≈ world_map.build().forward sphere coordinates)
	{"slug": "opal_ford", "id": "sopalford01", "name": "Ōpal-Phōrḍ", "kind": "town", "table_row": false,
		"sphere": [-223704.5, -52247.2],
		"shape": "rect", "x0": -900.0, "x1": 900.0, "z0": -900.0, "z1": 900.0, "radius": 0.0, "group": "main"},
	{"slug": "opal_mines", "id": "sjuarjbku0", "name": "Opal Valley Mines", "kind": "village", "table_row": false,
		"sphere": [-216596.4, -49669.8],
		"shape": "rect", "x0": -700.0, "x1": 700.0, "z0": -700.0, "z1": 700.0, "radius": 0.0, "group": "main"},
	{"slug": "koldlod", "id": "sxangold01", "name": "Kōlḍ-Lōḍ", "kind": "village", "table_row": false,
		"sphere": [-230258.7, -48652.6],
		"shape": "rect", "x0": -1200.0, "x1": 1200.0, "z0": -1200.0, "z1": 1200.0, "radius": 0.0, "group": "main"},
	{"slug": "post_g1", "id": "sswpostg1", "name": "The Brow post (G1)", "kind": "outpost", "table_row": false,
		"sphere": [-229492.6, -50430.4],
		"shape": "disc", "x0": -220.0, "x1": 220.0, "z0": -220.0, "z1": 220.0, "radius": 220.0, "group": "posts"},
	{"slug": "post_g2", "id": "sswpostg2", "name": "The Cold post (G2)", "kind": "outpost", "table_row": false,
		"sphere": [-230194.7, -49880.8],
		"shape": "disc", "x0": -220.0, "x1": 220.0, "z0": -220.0, "z1": 220.0, "radius": 220.0, "group": "posts"},
	{"slug": "post_g3", "id": "sswpostg3", "name": "The Lode post (G3)", "kind": "outpost", "table_row": false,
		"sphere": [-229806.7, -48775.4],
		"shape": "disc", "x0": -220.0, "x1": 220.0, "z0": -220.0, "z1": 220.0, "radius": 220.0, "group": "posts"},
	{"slug": "post_r1", "id": "sswpostr1", "name": "The Fan post (R1)", "kind": "outpost", "table_row": false,
		"sphere": [-230650.1, -51701.8],
		"shape": "disc", "x0": -220.0, "x1": 220.0, "z0": -220.0, "z1": 220.0, "radius": 220.0, "group": "posts"},
	{"slug": "post_r2", "id": "sswpostr2", "name": "The Bench-end post (R2)", "kind": "outpost", "table_row": false,
		"sphere": [-230702.5, -52625.3],
		"shape": "disc", "x0": -220.0, "x1": 220.0, "z0": -220.0, "z1": 220.0, "radius": 220.0, "group": "posts"},
	{"slug": "post_r3", "id": "sswpostr3", "name": "The Rift post (R3)", "kind": "outpost", "table_row": false,
		"sphere": [-231952.0, -52755.4],
		"shape": "disc", "x0": -220.0, "x1": 220.0, "z0": -220.0, "z1": 220.0, "radius": 220.0, "group": "posts"},
	{"slug": "tempest_lookout", "id": "stempestlk01", "name": "Tempest's west-brow lookout", "kind": "outpost", "table_row": false,
		"sphere": [-233667.5, -53274.4],
		"shape": "disc", "x0": -220.0, "x1": 220.0, "z0": -220.0, "z1": 220.0, "radius": 220.0, "group": "posts"},
	{"slug": "tears_camp", "id": "stearscamp01", "name": "Golden Tears' Rift camp", "kind": "outpost", "table_row": false,
		"sphere": [-237157.7, -52157.5],
		"shape": "disc", "x0": -300.0, "x1": 300.0, "z0": -300.0, "z1": 300.0, "radius": 300.0, "group": "posts"},
]

var scene: Node3D = null
var frame := 0
var flora_wait_t0 := 0
var out_abs := ""
var grid_abs := ""


func _initialize() -> void:
	OS.low_processor_usage_mode_sleep_usec = 0
	flora_wait_t0 = Time.get_ticks_msec()
	var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	out_abs = repo + "/" + OUT_DIR_REL
	grid_abs = repo + "/" + GRID_DIR_REL
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 12:
		return false
	var fl: Node = scene.get("flora")
	if fl != null and not bool(fl.get("lib_ok")) and (Time.get_ticks_msec() - flora_wait_t0) < 120000:
		return false

	var region: RefCounted = scene.get("region")
	if region == null or not bool(region.get("drawn")):
		push_error("south_survey: drawn ground not active (pass '--' --drawn)")
		quit(1)
		return true

	DirAccess.make_dir_recursive_absolute(grid_abs)

	var opal_node: Node = scene.get("opal_sites")
	var opal_rep: Dictionary = opal_node.call("report") if opal_node != null else {}
	var opal_sphere := _convert_opal_report(region, opal_rep)

	var site_pins := {}
	var report_sites: Array = []
	for spec_v: Variant in SITES:
		var spec: Dictionary = spec_v
		var res := _survey_site(region, spec, opal_sphere)
		report_sites.append(res)
		var sp: Array = res["sphere_xz"]
		site_pins[str(spec["slug"])] = {"sp": Vector2(float(sp[0]), float(sp[1])), "sc": Vector2(float((res["scene_xz"] as Array)[0]), float((res["scene_xz"] as Array)[1])), "h": float(res["pin_height_m"])}

	var strongwall_transects := _probe_strongwall_transects(region, site_pins["strongwall"]["sc"])
	var strongwall_frames := _probe_strongwall_frames(region, site_pins["strongwall"]["sc"])
	var tempest_frames := _probe_tempest_frames(region, site_pins["tempest"]["sc"])
	var laitwal_analysis := _probe_laitwal(region, site_pins["laitwal"]["sc"], site_pins["renbo_phal"]["sc"], site_pins["opal_mines"]["sc"])
	var koldlod_frames := _probe_koldlod_frames(region, site_pins["koldlod"]["sc"])
	var koldlod_flora := _probe_koldlod_flora(region, fl, site_pins["koldlod"]["sc"])
	var opal_ford_frames := _probe_opal_ford_frames(region, site_pins["opal_ford"]["sc"], opal_sphere)
	var opal_mines_frames := _probe_opal_mines_frames(region, site_pins["opal_mines"]["sc"], opal_sphere)
	var outpost_pads := _probe_outpost_pads(region, site_pins)
	var sightlines := _probe_watch_sightlines(region, site_pins)

	# Determine dusk hour where sun altitude sits in 4..12 deg
	var sun_probe := _probe_sun_hours()
	var dusk_hour := float(sun_probe["chosen_dusk_hour"])

	# Write shot batches (main 7x3 = 21 shots, posts 8x3 = 24 shots)
	var main_jobs: Array = []
	var post_jobs: Array = []
	var shot_views: Array = []
	for s_v: Variant in report_sites:
		var s: Dictionary = s_v
		var slug := str(s["slug"])
		var kind := str(s["kind"])
		var psc := Vector2(float((s["scene_xz"] as Array)[0]), float((s["scene_xz"] as Array)[1]))
		var aim_sc := psc
		var back := 650.0
		var rise := 280.0
		match slug:
			"strongwall":
				aim_sc = psc + Vector2(0.0, 40.0)
				back = 820.0; rise = 340.0
			"tempest":
				back = 820.0; rise = 330.0
			"laitwal":
				aim_sc = psc + Vector2(0.0, 120.0)
				back = 1250.0; rise = 520.0
			"renbo_phal":
				back = 760.0; rise = 300.0
			"opal_ford":
				# Frame halfway between town pin and riftmouth cataract if present
				var cat := _find_opal_rec(opal_sphere, "riftmouth.cataract")
				if not cat.is_empty():
					var csc := Vector2(float((cat["scene_at"] as Array)[0]), float((cat["scene_at"] as Array)[2]))
					aim_sc = psc.lerp(csc, 0.38)
				back = 1150.0; rise = 460.0
			"opal_mines":
				var ad0 := _find_opal_rec(opal_sphere, "middlebed.adit.0")
				if not ad0.is_empty():
					var asc := Vector2(float((ad0["scene_at"] as Array)[0]), float((ad0["scene_at"] as Array)[2]))
					aim_sc = psc.lerp(asc, 0.25)
				back = 980.0; rise = 390.0
			"koldlod":
				back = 1400.0; rise = 560.0
			_:
				back = 420.0 if kind == "outpost" else 650.0
				rise = 185.0 if kind == "outpost" else 280.0

		var vrec: Dictionary = scene.call("_view_rec", str(s["name"]), aim_sc, back, rise, 6.0)
		var vp: Array = scene.call("_view_points", vrec)
		var eye3: Vector3 = vp[0]
		var at3: Vector3 = vp[1]
		var view_entry := {
			"slug": slug,
			"name": str(s["name"]),
			"group": str(s["group"]),
			"back_m": back,
			"rise_m": rise,
			"scene_eye": [snappedf(eye3.x, 0.5), snappedf(eye3.y, 0.5), snappedf(eye3.z, 0.5)],
			"scene_at": [snappedf(at3.x, 0.5), snappedf(at3.y, 0.5), snappedf(at3.z, 0.5)],
		}
		shot_views.append(view_entry)
		var target_arr: Array = main_jobs if str(s["group"]) == "main" else post_jobs
		for h_pair: Array in [["noon", 12.0], ["dusk", dusk_hour], ["night", 22.0]]:
			var fn := "%s/%s_%s.png" % [out_abs, slug, str(h_pair[0])]
			target_arr.append({
				"out": fn,
				"eye": view_entry["scene_eye"],
				"at": view_entry["scene_at"],
				"hour": float(h_pair[1]),
				"hide_ui": true,
				"wait": 90,
			})

	_write_json(out_abs + "/shot_batch_main.json", main_jobs)
	_write_json(out_abs + "/shot_batch_posts.json", post_jobs)

	var full_report := {
		"format": "krator-south-survey",
		"version": 1,
		"from": "godot/tools/south_survey.gd",
		"world": (region.get("idx") as Dictionary).get("world", {}),
		"tree_line_m": snappedf(float(scene.call("tree_line_m", region.get("meta"))), 0.5),
		"sun_probe": sun_probe,
		"opal_sites": {
			"want": opal_rep.get("want", []),
			"placed": opal_rep.get("placed", {}),
			"outside": int(opal_rep.get("outside", -1)),
			"notes": opal_rep.get("notes", []),
			"records": opal_sphere,
		},
		"sites": report_sites,
		"strongwall_transects": strongwall_transects,
		"strongwall_frames": strongwall_frames,
		"tempest_frames": tempest_frames,
		"laitwal_analysis": laitwal_analysis,
		"koldlod_frames": koldlod_frames,
		"koldlod_flora": koldlod_flora,
		"opal_ford_frames": opal_ford_frames,
		"opal_mines_frames": opal_mines_frames,
		"outpost_pads": outpost_pads,
		"watch_sightlines": sightlines,
		"shot_views": shot_views,
	}
	_write_json(out_abs + "/report.json", full_report)

	print("=== SOUTH SURVEY COMPLETE ===")
	print("  tree_line_m=%.1f | dusk_hour=%.2f | opal outside=%d placed=%s" % [
		float(full_report["tree_line_m"]), dusk_hour, int(opal_rep.get("outside", -1)), str(opal_rep.get("placed", {}))])
	for s_v2: Variant in report_sites:
		var s2: Dictionary = s_v2
		var fp: Dictionary = s2["footprint_stats"]
		print("  %-16s (%-12s) sp=[%9.1f,%8.1f] h=%7.2f m | relief=%6.1f (%.1f..%.1f) | sl=%.3f (p95=%.3f) | opal<1km=%d" % [
			str(s2["slug"]), str(s2["id"]),
			float((s2["sphere_xz"] as Array)[0]), float((s2["sphere_xz"] as Array)[1]), float(s2["pin_height_m"]),
			float(fp["relief_m"]), float(fp["min_m"]), float(fp["max_m"]),
			float(fp["mean_slope"]), float(fp["p95_slope"]),
			int(s2["opal_within_1km_count"]),
		])
	print("  koldlod_flora: tree_picks=%d/%d (%.1f%%)" % [
		int(koldlod_flora.get("tree_picks", 0)), int(koldlod_flora.get("samples", 0)),
		100.0 * float(koldlod_flora.get("tree_share", 0.0))])
	print("  wrote %s/report.json, shot_batch_main.json (%d), shot_batch_posts.json (%d)" % [OUT_DIR_REL, main_jobs.size(), post_jobs.size()])
	quit(0)
	return true


func _write_json(path: String, data: Variant) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data, "  ") + "\n")
	f.close()


func _percentile(vals: Array, p: float) -> float:
	if vals.is_empty():
		return 0.0
	var cp := vals.duplicate()
	cp.sort()
	return float(cp[clampi(int(roundf(p * float(cp.size() - 1))), 0, cp.size() - 1)])


func _in_fp(x: float, z: float, shape: String, rad: float) -> bool:
	if shape == "disc":
		return (x * x + z * z) <= rad * rad
	return true


func _in_box_or_disc(dx: float, dz: float, x0: float, x1: float, z0: float, z1: float, shape: String, rad: float) -> bool:
	if shape == "disc":
		return (dx * dx + dz * dz) <= rad * rad
	return dx >= x0 and dx <= x1 and dz >= z0 and dz <= z1


func _convert_opal_report(region: RefCounted, opal_rep: Dictionary) -> Array:
	var out: Array = []
	for r_v: Variant in (opal_rep.get("records", []) as Array):
		var R: Dictionary = r_v
		var at: Array = R.get("at", [0.0, 0.0, 0.0])
		var sp: Vector2 = region.call("scene_to_sphere", float(at[0]), float(at[2]))
		var rec := {
			"id": str(R.get("id", "")),
			"kind": str(R.get("kind", "")),
			"station": str(R.get("station", "")),
			"scene_at": [snappedf(float(at[0]), 0.1), snappedf(float(at[1]), 0.1), snappedf(float(at[2]), 0.1)],
			"sphere_at": [snappedf(sp.x, 0.1), snappedf(float(at[1]), 0.1), snappedf(sp.y, 0.1)],
		}
		for k: String in ["r", "drop", "bed_drop", "pools", "step", "length", "w0", "w1", "t"]:
			if R.has(k):
				rec[k] = snappedf(float(R[k]), 0.01) if (R[k] is float or R[k] is int) else R[k]
		for k2: String in ["out", "down", "dir", "up"]:
			if R.has(k2):
				rec[k2] = R[k2]
		if R.has("lip"):
			var lp: Array = R["lip"]
			var lsp: Vector2 = region.call("scene_to_sphere", float(lp[0]), float(lp[2]))
			rec["lip_sphere"] = [snappedf(lsp.x, 0.1), snappedf(float(lp[1]), 0.1), snappedf(lsp.y, 0.1)]
		if R.has("foot"):
			var ft: Array = R["foot"]
			var fsp: Vector2 = region.call("scene_to_sphere", float(ft[0]), float(ft[2]))
			rec["foot_sphere"] = [snappedf(fsp.x, 0.1), snappedf(float(ft[1]), 0.1), snappedf(fsp.y, 0.1)]
		if R.has("cut"):
			var ct: Array = R["cut"]
			var csp: Vector2 = region.call("scene_to_sphere", float(ct[0]), float(ct[1]))
			rec["cut_info"] = {
				"lip_sphere_xz": [snappedf(csp.x, 0.1), snappedf(csp.y, 0.1)],
				"lip_h": snappedf(float(ct[2]), 0.1),
				"dir": [snappedf(float(ct[3]), 0.001), snappedf(float(ct[4]), 0.001)],
				"half_w": float(ct[5]), "depth": float(ct[6]), "pool_extra": float(ct[7]),
				"pool_run": float(ct[8]), "gorge_run": float(ct[9]),
			}
		if R.has("basin"):
			var b: Array = R["basin"]
			var bsp: Vector2 = region.call("scene_to_sphere", float(b[0]), float(b[1]))
			rec["basin_info"] = {
				"centre_sphere_xz": [snappedf(bsp.x, 0.1), snappedf(bsp.y, 0.1)],
				"r": float(b[2]), "level": snappedf(float(b[3]), 0.1), "depth": float(b[4]), "reach": float(b[5]),
			}
		if R.has("snout"):
			var sn: Array = R["snout"]
			var snsp: Vector2 = region.call("scene_to_sphere", float(sn[0]), float(sn[1]))
			rec["snout_sphere_xz"] = [snappedf(snsp.x, 0.1), snappedf(snsp.y, 0.1)]
		out.append(rec)
	return out


func _find_opal_rec(opal_sphere: Array, rid: String) -> Dictionary:
	for r_v: Variant in opal_sphere:
		var r: Dictionary = r_v
		if str(r["id"]) == rid:
			return r
	return {}


func _survey_site(region: RefCounted, spec: Dictionary, opal_sphere: Array) -> Dictionary:
	var tid := str(spec["id"])
	var slug := str(spec["slug"])
	var pin_sp: Vector2
	if bool(spec["table_row"]):
		pin_sp = region.call("drawn_point", tid)
	else:
		var sa: Array = spec["sphere"]
		pin_sp = Vector2(float(sa[0]), float(sa[1]))
	var pin_sc: Vector2 = region.call("sphere_to_scene", pin_sp.x, pin_sp.y)
	var pin_h := float(region.call("height_at", pin_sc.x, pin_sc.y))
	var datum_m := roundf(pin_h)

	var x0 := float(spec["x0"])
	var x1 := float(spec["x1"])
	var z0 := float(spec["z0"])
	var z1 := float(spec["z1"])
	var shape := str(spec["shape"])
	var rad := float(spec["radius"])

	var nx := int(roundf((x1 - x0) / STEP)) + 1
	var nz := int(roundf((z1 - z0) / STEP)) + 1
	var buf := PackedByteArray()
	buf.resize(nx * nz * 2)
	var heights := PackedFloat32Array()
	heights.resize(nx * nz)

	var grid_lo := INF
	var grid_hi := -INF
	var fp_min := INF
	var fp_max := -INF
	var fp_cells := 0
	var lake_cells := 0
	var fp_heights: Array = []

	var i := 0
	for iz in range(nz):
		var z := z0 + float(iz) * STEP
		for ix in range(nx):
			var x := x0 + float(ix) * STEP
			var gx := pin_sc.x + x
			var gz := pin_sc.y + z
			var h := float(region.call("height_at", gx, gz))
			heights[i] = h
			var rel_y := h - datum_m
			var q := -32768
			if is_finite(rel_y):
				q = clampi(int(roundf(rel_y * 10.0)), -32767, 32767)
				grid_lo = minf(grid_lo, rel_y)
				grid_hi = maxf(grid_hi, rel_y)
			buf.encode_s16(i * 2, q)

			if is_finite(h) and _in_fp(x, z, shape, rad):
				fp_cells += 1
				fp_min = minf(fp_min, h)
				fp_max = maxf(fp_max, h)
				fp_heights.append(h)
				var L: Dictionary = region.call("lake_at", gx, gz)
				if not L.is_empty():
					lake_cells += 1
			i += 1

	var slope_sum := 0.0
	var slope_max := 0.0
	var slopes: Array = []
	for iz in range(1, nz - 1):
		var z := z0 + float(iz) * STEP
		for ix in range(1, nx - 1):
			var x := x0 + float(ix) * STEP
			if not _in_fp(x, z, shape, rad):
				continue
			var dhdx := (heights[iz * nx + (ix + 1)] - heights[iz * nx + (ix - 1)]) / (2.0 * STEP)
			var dhdz := (heights[(iz + 1) * nx + ix] - heights[(iz - 1) * nx + ix]) / (2.0 * STEP)
			var sl := sqrt(dhdx * dhdx + dhdz * dhdz)
			slope_sum += sl
			slope_max = maxf(slope_max, sl)
			slopes.append(sl)

	# Gradient at pin (8 m baseline)
	var pdhdx := (float(region.call("height_at", pin_sc.x + 8.0, pin_sc.y)) - float(region.call("height_at", pin_sc.x - 8.0, pin_sc.y))) / 16.0
	var pdhdz := (float(region.call("height_at", pin_sc.x, pin_sc.y + 8.0)) - float(region.call("height_at", pin_sc.x, pin_sc.y - 8.0))) / 16.0
	var psl := sqrt(pdhdx * pdhdx + pdhdz * pdhdz)
	var down_brg := fposmod(rad_to_deg(atan2(-pdhdx, pdhdz)), 360.0) # 0 = north (-z), 90 = east (+x)

	var out_base := "%s/%s-ground" % [grid_abs, slug]
	var fbin := FileAccess.open(out_base + ".bin", FileAccess.WRITE)
	fbin.store_buffer(buf)
	fbin.close()
	_write_json(out_base + ".json", {
		"format": "krator-%s-town-ground" % slug,
		"version": 1,
		"from": "godot/tools/south_survey.gd",
		"table_id": tid,
		"table_row": bool(spec["table_row"]),
		"name": str(spec["name"]),
		"frame": "north-aligned at pin: +x east, -z north, +z south; y metres relative to datum_m",
		"sphere_xz": [snappedf(pin_sp.x, 0.1), snappedf(pin_sp.y, 0.1)],
		"scene_xz": [snappedf(pin_sc.x, 0.1), snappedf(pin_sc.y, 0.1)],
		"pin_height_m": snappedf(pin_h, 0.02),
		"datum_m": datum_m,
		"shape": shape, "radius_m": rad,
		"x0": x0, "x1": x1, "z0": z0, "z1": z1,
		"step": STEP, "nx": nx, "nz": nz,
		"unit": "int16 decimetres over datum_m, row-major z then x (-32768 = no ground)",
		"lo": snappedf(grid_lo, 0.1), "hi": snappedf(grid_hi, 0.1),
	})

	var rivers_idx := _trace_idx_features(region, pin_sc, "rivers", x0, x1, z0, z1, shape, rad, 2500.0)
	var trails_idx := _trace_idx_features(region, pin_sc, "trails", x0, x1, z0, z1, shape, rad, 12000.0)
	var streams_carved := _trace_region_streams(region, pin_sc, x0, x1, z0, z1, shape, rad, 2500.0)
	var nearest_lake := _nearest_lake_scan(region, pin_sc, 3500.0)

	# Opal Valley runtime features within 1,500 m
	var opal_near: Array = []
	var opal_1km := 0
	for ov: Variant in opal_sphere:
		var orec: Dictionary = ov
		var osp: Array = orec["sphere_at"]
		var dx := float(osp[0]) - pin_sp.x
		var dz := float(osp[2]) - pin_sp.y
		var d := sqrt(dx * dx + dz * dz)
		if d <= 1500.0:
			if d <= 1000.0:
				opal_1km += 1
			opal_near.append({
				"id": str(orec["id"]),
				"kind": str(orec["kind"]),
				"station": str(orec["station"]),
				"dist_m": snappedf(d, 0.5),
				"rel_xz": [snappedf(dx, 0.5), snappedf(dz, 0.5)],
				"dy_m": snappedf(float(osp[1]) - pin_h, 0.1),
				"bearing_deg": snappedf(fposmod(rad_to_deg(atan2(dx, -dz)), 360.0), 0.1),
			})
	opal_near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist_m"]) < float(b["dist_m"]))

	return {
		"slug": slug,
		"id": tid,
		"name": str(spec["name"]),
		"kind": str(spec["kind"]),
		"group": str(spec["group"]),
		"table_row": bool(spec["table_row"]),
		"sphere_xz": [snappedf(pin_sp.x, 0.1), snappedf(pin_sp.y, 0.1)],
		"scene_xz": [snappedf(pin_sc.x, 0.1), snappedf(pin_sc.y, 0.1)],
		"pin_height_m": snappedf(pin_h, 0.02),
		"pin_slope": snappedf(psl, 0.0005),
		"pin_downhill_bearing_deg": snappedf(down_brg, 0.1),
		"datum_m": datum_m,
		"grid_bin": "%s/%s-ground.bin" % [GRID_DIR_REL, slug],
		"grid_json": "%s/%s-ground.json" % [GRID_DIR_REL, slug],
		"footprint_stats": {
			"cells": fp_cells,
			"min_m": snappedf(fp_min, 0.02),
			"max_m": snappedf(fp_max, 0.02),
			"median_m": snappedf(_percentile(fp_heights, 0.5), 0.02),
			"relief_m": snappedf(fp_max - fp_min, 0.02),
			"mean_slope": snappedf(slope_sum / float(maxi(1, slopes.size())), 0.0005),
			"median_slope": snappedf(_percentile(slopes, 0.5), 0.0005),
			"p95_slope": snappedf(_percentile(slopes, 0.95), 0.0005),
			"max_slope": snappedf(slope_max, 0.0005),
			"lake_poly_cells": lake_cells,
			"lake_poly_share": snappedf(float(lake_cells) / float(maxi(1, fp_cells)), 0.0005),
		},
		"nearest_lake_3500m": nearest_lake,
		"idx_rivers_2500m": rivers_idx,
		"carved_streams_2500m": streams_carved,
		"idx_trails_12km": trails_idx,
		"opal_within_1km_count": opal_1km,
		"opal_within_1500m": opal_near,
	}


func _nearest_lake_scan(region: RefCounted, pin_sc: Vector2, max_r: float) -> Dictionary:
	var best_d := INF
	var best_info := {}
	for r_i in range(0, int(max_r / 80.0) + 1):
		var r := float(r_i) * 80.0
		var n := 1 if r == 0.0 else maxi(12, int(TAU * r / 120.0))
		for k in range(n):
			var a := TAU * float(k) / float(n)
			var p := pin_sc + Vector2(sin(a), -cos(a)) * r
			var L: Dictionary = region.call("lake_at", p.x, p.y)
			if not L.is_empty():
				if r < best_d:
					best_d = r
					var sp: Vector2 = region.call("scene_to_sphere", p.x, p.y)
					best_info = {
						"found": true,
						"id": str(L.get("id", "")),
						"level_m": snappedf(float(L.get("level", 0.0)), 0.02),
						"dist_m": snappedf(r, 1.0),
						"bearing_deg": snappedf(fposmod(rad_to_deg(a), 360.0), 0.1),
						"sphere_xz": [snappedf(sp.x, 0.1), snappedf(sp.y, 0.1)],
					}
		if best_d < INF:
			return best_info
	return {"found": false, "max_r_m": max_r}


func _trace_idx_features(region: RefCounted, pin_sc: Vector2, kind: String, x0: float, x1: float, z0: float, z1: float, shape: String, rad: float, reach_m: float) -> Array:
	var out: Array = []
	var arr: Array = (region.get("idx") as Dictionary).get(kind, [])
	for item_v: Variant in arr:
		var item: Dictionary = item_v
		var pts: Array = item.get("pts", [])
		if pts.is_empty():
			continue
		var min_d := INF
		var closest_rel := Vector2.ZERO
		var closest_h := NAN
		var fp_pts := 0
		for p_v: Variant in pts:
			var p: Array = p_v
			var sc: Vector2 = region.call("sphere_to_scene", float(p[0]), float(p[1]))
			var rel := sc - pin_sc
			var d := rel.length()
			if d < min_d:
				min_d = d
				closest_rel = rel
				closest_h = float(region.call("height_at", sc.x, sc.y))
			if _in_box_or_disc(rel.x, rel.y, x0, x1, z0, z1, shape, rad):
				fp_pts += 1
		if min_d > reach_m:
			continue
		var pe: Array = pts[pts.size() - 1]
		var sce: Vector2 = region.call("sphere_to_scene", float(pe[0]), float(pe[1]))
		var rele := sce - pin_sc
		out.append({
			"id": str(item.get("id", "")),
			"name": str(item.get("name", item.get("to", ""))),
			"closest_dist_m": snappedf(min_d, 0.5),
			"closest_rel_xz": [snappedf(closest_rel.x, 0.5), snappedf(closest_rel.y, 0.5)],
			"closest_ground_y": snappedf(closest_h, 0.05),
			"inside_footprint_pts": fp_pts,
			"end_dist_m": snappedf(rele.length(), 0.5),
			"end_rel_xz": [snappedf(rele.x, 0.5), snappedf(rele.y, 0.5)],
			"end_bearing_deg": snappedf(fposmod(rad_to_deg(atan2(rele.x, -rele.y)), 360.0), 0.1),
		})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["closest_dist_m"]) < float(b["closest_dist_m"]))
	return out


func _trace_region_streams(region: RefCounted, pin_sc: Vector2, x0: float, x1: float, z0: float, z1: float, shape: String, rad: float, reach_m: float) -> Array:
	var out: Array = []
	var groot: Node3D = region.get("root")
	var anchor: Node3D = scene.get("anchor")
	var r_to_sc := anchor.global_transform.affine_inverse() * groot.global_transform if (anchor != null and groot != null) else Transform3D.IDENTITY
	for S_v: Variant in (region.get("region_streams") as Array):
		var S: Dictionary = S_v
		var pts: Array = S.get("pts", [])
		var min_d := INF
		var closest_rel := Vector2.ZERO
		var closest_y := NAN
		var fp_pts := 0
		for p_v: Variant in pts:
			var p: Array = p_v
			var s3 := r_to_sc * Vector3(float(p[0]), 0.0, float(p[1]))
			var rel := Vector2(s3.x, s3.z) - pin_sc
			var d := rel.length()
			if d < min_d:
				min_d = d
				closest_rel = rel
				closest_y = float(region.call("height_at", s3.x, s3.z))
			if _in_box_or_disc(rel.x, rel.y, x0, x1, z0, z1, shape, rad):
				fp_pts += 1
		if min_d <= reach_m:
			out.append({
				"id": str(S.get("id", "")),
				"name": str(S.get("name", "")),
				"closest_dist_m": snappedf(min_d, 0.5),
				"closest_rel_xz": [snappedf(closest_rel.x, 0.5), snappedf(closest_rel.y, 0.5)],
				"closest_ground_y": snappedf(closest_y, 0.05),
				"inside_footprint_pts": fp_pts,
			})
	return out


func _probe_strongwall_transects(region: RefCounted, pin_sc: Vector2) -> Dictionary:
	var ns := {}
	for dx: float in [-120.0, 0.0, 120.0]:
		var rows: Array = []
		for dz in range(-900, 901, 50):
			rows.append([dz, snappedf(float(region.call("height_at", pin_sc.x + dx, pin_sc.y + float(dz))), 0.1)])
		ns["dx_%d" % int(dx)] = rows
	var ew := {}
	for dz2: float in [-100.0, 0.0, 100.0, 200.0]:
		var rows2: Array = []
		for dx2 in range(-600, 601, 50):
			rows2.append([dx2, snappedf(float(region.call("height_at", pin_sc.x + float(dx2), pin_sc.y + dz2)), 0.1)])
		ew["dz_%d" % int(dz2)] = rows2
	return {"ns": ns, "ew": ew}


func _probe_strongwall_frames(region: RefCounted, pin_sc: Vector2) -> Array:
	var out: Array = []
	for dz: float in [0.0, 60.0, 120.0, 180.0, 240.0]:
		for dx: float in [-80.0, 0.0, 80.0]:
			for rot_deg: float in [0.0, 90.0]:
				var c := pin_sc + Vector2(dx, dz)
				var hw := 107.0 if rot_deg == 90.0 else 95.5
				var hd := 95.5 if rot_deg == 90.0 else 107.0
				var lo := INF; var hi := -INF; var sum := 0.0; var n := 0
				for u in range(-int(hw), int(hw) + 1, 20):
					for v in range(-int(hd), int(hd) + 1, 20):
						var h := float(region.call("height_at", c.x + float(u), c.y + float(v)))
						lo = minf(lo, h); hi = maxf(hi, h); sum += h; n += 1
				var back_h := float(region.call("height_at", c.x, c.y + hd + 120.0))
				var front_h := float(region.call("height_at", c.x, c.y - hd - 120.0))
				var csp: Vector2 = region.call("scene_to_sphere", c.x, c.y)
				out.append({
					"offset_xz": [dx, dz], "rot_deg": rot_deg,
					"centre_sphere": [snappedf(csp.x, 0.1), snappedf(csp.y, 0.1)],
					"mean_h": snappedf(sum / float(maxi(1, n)), 0.1),
					"min_h": snappedf(lo, 0.1), "max_h": snappedf(hi, 0.1),
					"relief_m": snappedf(hi - lo, 0.1),
					"north_120m_h": snappedf(front_h, 0.1),
					"south_120m_h": snappedf(back_h, 0.1),
					"scarp_rise_behind_m": snappedf(back_h - (sum / float(maxi(1, n))), 0.1),
				})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["relief_m"]) < float(b["relief_m"]))
	return out.slice(0, 12)


func _probe_tempest_frames(region: RefCounted, pin_sc: Vector2) -> Array:
	var out: Array = []
	for rot_deg: float in [0.0, 15.0, 30.0, 45.0, 60.0, 75.0, 90.0, 105.0, 120.0, 135.0, 150.0, 165.0]:
		var r := deg_to_rad(rot_deg)
		var ex := Vector2(cos(r), sin(r))
		var ez := Vector2(-sin(r), cos(r))
		var lo := INF; var hi := -INF; var sum := 0.0; var n := 0
		for u in range(-150, 151, 25):
			for v in range(-105, 106, 25):
				var p := pin_sc + ex * float(u) + ez * float(v)
				var h := float(region.call("height_at", p.x, p.y))
				lo = minf(lo, h); hi = maxf(hi, h); sum += h; n += 1
		out.append({
			"rot_deg": rot_deg, "mean_h": snappedf(sum / float(maxi(1, n)), 0.1),
			"min_h": snappedf(lo, 0.1), "max_h": snappedf(hi, 0.1), "relief_m": snappedf(hi - lo, 0.1),
		})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["relief_m"]) < float(b["relief_m"]))
	return out


func _probe_laitwal(region: RefCounted, pin_sc: Vector2, renbo_sc: Vector2, mines_sc: Vector2) -> Dictionary:
	var ns: Array = []
	for dz in range(-800, 3001, 100):
		var h := float(region.call("height_at", pin_sc.x, pin_sc.y + float(dz)))
		ns.append([dz, snappedf(h, 0.1)])
	# Candidate shifts south onto the flat bench (lower Xanadui z=-8..+125, Glazier tiers z=-74..-194)
	var cands: Array = []
	for dz_c: float in [0.0, 100.0, 160.0, 220.0, 280.0, 360.0]:
		var c := pin_sc + Vector2(0.0, dz_c)
		var b_lo := INF; var b_hi := -INF; var b_sum := 0.0; var bn := 0
		for x in range(-180, 181, 30):
			for z in range(-8, 126, 22):
				var h := float(region.call("height_at", c.x + float(x), c.y + float(z)))
				b_lo = minf(b_lo, h); b_hi = maxf(b_hi, h); b_sum += h; bn += 1
		var w_lo := INF; var w_hi := -INF
		for x2 in range(-160, 161, 40):
			for z2 in range(-194, -73, 40):
				var h2 := float(region.call("height_at", c.x + float(x2), c.y + float(z2)))
				w_lo = minf(w_lo, h2); w_hi = maxf(w_hi, h2)
		var csp: Vector2 = region.call("scene_to_sphere", c.x, c.y)
		cands.append({
			"dz_south_m": dz_c,
			"origin_sphere": [snappedf(csp.x, 0.1), snappedf(csp.y, 0.1)],
			"bench_mean_h": snappedf(b_sum / float(maxi(1, bn)), 0.1),
			"bench_relief_m": snappedf(b_hi - b_lo, 0.1),
			"wall_tier_min_h": snappedf(w_lo, 0.1),
			"wall_tier_max_h": snappedf(w_hi, 0.1),
			"wall_rise_over_bench_m": snappedf(w_hi - (b_sum / float(maxi(1, bn))), 0.1),
		})
	# Scan 3 km box south/west/east for basin floor
	var min_basin_h := INF
	var min_basin_sp := Vector2.ZERO
	var basin_cells_below_m115 := 0
	var basin_cells_below_m130 := 0
	var basin_tot := 0
	for dz_b in range(-200, 3001, 48):
		for dx_b in range(-2200, 2201, 48):
			var p := pin_sc + Vector2(float(dx_b), float(dz_b))
			var h := float(region.call("height_at", p.x, p.y))
			basin_tot += 1
			if h < -115.0: basin_cells_below_m115 += 1
			if h < -130.0: basin_cells_below_m130 += 1
			if h < min_basin_h:
				min_basin_h = h
				min_basin_sp = region.call("scene_to_sphere", p.x, p.y)
	var min_between_h := INF
	for k in range(0, 21):
		var q := pin_sc.lerp(renbo_sc, float(k) / 20.0)
		min_between_h = minf(min_between_h, float(region.call("height_at", q.x, q.y)))
	var min_to_mines_h := INF
	for k2 in range(0, 21):
		var q2 := pin_sc.lerp(mines_sc, float(k2) / 20.0)
		min_to_mines_h = minf(min_to_mines_h, float(region.call("height_at", q2.x, q2.y)))
	return {
		"ns_transect_m": ns,
		"bench_shift_candidates": cands,
		"basin_scan_3km": {
			"lowest_h_m": snappedf(min_basin_h, 0.1),
			"lowest_sphere_xz": [snappedf(min_basin_sp.x, 0.1), snappedf(min_basin_sp.y, 0.1)],
			"cells_below_m115": basin_cells_below_m115,
			"cells_below_m130": basin_cells_below_m130,
			"total_cells": basin_tot,
			"dist_laitwal_to_renbo_m": snappedf(pin_sc.distance_to(renbo_sc), 1.0),
			"dist_laitwal_to_mines_m": snappedf(pin_sc.distance_to(mines_sc), 1.0),
			"min_h_laitwal_to_renbo_m": snappedf(min_between_h, 0.1),
			"min_h_laitwal_to_mines_m": snappedf(min_to_mines_h, 0.1),
		},
	}


func _probe_koldlod_frames(region: RefCounted, pin_sc: Vector2) -> Array:
	var out: Array = []
	for rot_deg: float in [0.0, 30.0, 60.0, 90.0, 120.0, 150.0, 180.0, 210.0, 240.0, 270.0, 300.0, 330.0]:
		var r := deg_to_rad(rot_deg)
		var ez := Vector2(-sin(r), cos(r)) # local +z (adit camp = +510, mill camp = -440)
		var ex := Vector2(cos(r), sin(r))
		var adit_sc := pin_sc + ex * (-90.0) + ez * 510.0
		var mill_sc := pin_sc + ex * 30.0 + ez * (-440.0)
		var adit_h := float(region.call("height_at", adit_sc.x, adit_sc.y))
		var mill_h := float(region.call("height_at", mill_sc.x, mill_sc.y))
		var adit_back := float(region.call("height_at", adit_sc.x + ez.x * 160.0, adit_sc.y + ez.y * 160.0))
		var drop := adit_h - mill_h
		var asp: Vector2 = region.call("scene_to_sphere", adit_sc.x, adit_sc.y)
		var msp: Vector2 = region.call("scene_to_sphere", mill_sc.x, mill_sc.y)
		out.append({
			"rot_deg": rot_deg,
			"adit_h_m": snappedf(adit_h, 0.1),
			"mill_h_m": snappedf(mill_h, 0.1),
			"adit_minus_mill_m": snappedf(drop, 0.1),
			"outcrop_behind_adit_rise_m": snappedf(adit_back - adit_h, 0.1),
			"adit_sphere": [snappedf(asp.x, 0.1), snappedf(asp.y, 0.1)],
			"mill_sphere": [snappedf(msp.x, 0.1), snappedf(msp.y, 0.1)],
		})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["adit_minus_mill_m"]) > float(b["adit_minus_mill_m"]))
	return out


func _probe_koldlod_flora(region: RefCounted, fl: Node, pin_sc: Vector2) -> Dictionary:
	if fl == null or not bool(fl.get("lib_ok")):
		return {"flora_ready": false}
	var tree_picks := 0
	var tree_sp := {}
	var cluster_sp := {}
	var alpine_sum := 0.0
	var subalpine_sum := 0.0
	var h_min := INF; var h_max := -INF
	const N := 400
	for k in range(N):
		var h := KRand.cell(9111665, k, 23)
		var a := TAU * KRand.unit(h)
		var rr := 1150.0 * sqrt(KRand.unit(KRand.mix32(h + 1)))
		var p := pin_sc + Vector2(cos(a), sin(a)) * rr
		var y := float(region.call("height_at", p.x, p.y))
		h_min = minf(h_min, y); h_max = maxf(h_max, y)
		var Z: Dictionary = fl.call("zones", p.x, p.y, y)
		alpine_sum += float(Z.get("alpine", 0.0))
		subalpine_sum += float(Z.get("subalpine", 0.0))
		var tsp: String = fl.call("_tree_species", p.x, p.y, y, KRand.unit(KRand.mix32(h + 2)) * 0.25, KRand.unit(KRand.mix32(h + 3)))
		if tsp != "":
			tree_picks += 1
			tree_sp[tsp] = int(tree_sp.get(tsp, 0)) + 1
		var csp: String = fl.call("_cluster_species", p.x, p.y, y, KRand.unit(KRand.mix32(h + 4)) * 0.6, KRand.unit(KRand.mix32(h + 5)))
		if csp != "":
			cluster_sp[csp] = int(cluster_sp.get(csp, 0)) + 1
	return {
		"flora_ready": true,
		"samples": N,
		"global_tree_line_m": snappedf(float(scene.call("tree_line_m", region.get("meta"))), 0.5),
		"sampled_h_min_m": snappedf(h_min, 0.1),
		"sampled_h_max_m": snappedf(h_max, 0.1),
		"mean_alpine_zone": snappedf(alpine_sum / float(N), 0.001),
		"mean_subalpine_zone": snappedf(subalpine_sum / float(N), 0.001),
		"tree_picks": tree_picks,
		"tree_share": snappedf(float(tree_picks) / float(N), 0.001),
		"tree_species_counts": tree_sp,
		"cluster_species_counts": cluster_sp,
	}


func _probe_opal_ford_frames(region: RefCounted, pin_sc: Vector2, opal_sphere: Array) -> Dictionary:
	var cat := _find_opal_rec(opal_sphere, "riftmouth.cataract")
	var cat_sc := Vector2(float((cat["scene_at"] as Array)[0]), float((cat["scene_at"] as Array)[2])) if not cat.is_empty() else pin_sc
	var cdir := Vector2(float((cat["dir"] as Array)[0]), float((cat["dir"] as Array)[1])) if (not cat.is_empty() and cat.has("dir")) else Vector2(-1, 0)
	var foot_sc := cat_sc + cdir * 420.0
	var cands: Array = []
	for off_v: Vector2 in [Vector2(0, 0), Vector2(-300, -150), Vector2(-450, -250), Vector2(-550, -100), Vector2(-250, 200), Vector2(-600, -350)]:
		var c := pin_sc + off_v
		var csp: Vector2 = region.call("scene_to_sphere", c.x, c.y)
		var lo := INF; var hi := -INF; var sum := 0.0; var n := 0
		for x in range(-220, 221, 44):
			for z in range(-220, 221, 44):
				var h := float(region.call("height_at", c.x + float(x), c.y + float(z)))
				lo = minf(lo, h); hi = maxf(hi, h); sum += h; n += 1
		cands.append({
			"offset_xz": [off_v.x, off_v.y],
			"centre_sphere": [snappedf(csp.x, 0.1), snappedf(csp.y, 0.1)],
			"mean_h": snappedf(sum / float(maxi(1, n)), 0.1),
			"relief_440m": snappedf(hi - lo, 0.1),
			"dist_to_cataract_lip_m": snappedf(c.distance_to(cat_sc), 1.0),
			"dist_to_gorge_end_m": snappedf(c.distance_to(foot_sc), 1.0),
		})
	return {"cataract_found": not cat.is_empty(), "cataract": cat, "candidates": cands}


func _probe_opal_mines_frames(region: RefCounted, pin_sc: Vector2, opal_sphere: Array) -> Dictionary:
	var adits: Array = []
	var sinters: Array = []
	for ov: Variant in opal_sphere:
		var r: Dictionary = ov
		if str(r["kind"]) == "adit": adits.append(r)
		elif str(r["kind"]) == "sinter_terraces": sinters.append(r)
	var cands: Array = []
	for a_v: Variant in adits:
		var a: Dictionary = a_v
		var asc := Vector2(float((a["scene_at"] as Array)[0]), float((a["scene_at"] as Array)[2]))
		var out_d := Vector2(float((a["out"] as Array)[0]), float((a["out"] as Array)[1])) if a.has("out") else Vector2(0, -1)
		var yard_sc := asc + out_d * 80.0
		var ysp: Vector2 = region.call("scene_to_sphere", yard_sc.x, yard_sc.y)
		var min_sinter_d := INF
		for s_v: Variant in sinters:
			var s: Dictionary = s_v
			var ssc := Vector2(float((s["scene_at"] as Array)[0]), float((s["scene_at"] as Array)[2]))
			min_sinter_d = minf(min_sinter_d, yard_sc.distance_to(ssc))
		cands.append({
			"adit_id": str(a["id"]),
			"adit_sphere": a["sphere_at"],
			"yard_80m_out_sphere": [snappedf(ysp.x, 0.1), snappedf(ysp.y, 0.1)],
			"yard_h": snappedf(float(region.call("height_at", yard_sc.x, yard_sc.y)), 0.1),
			"nearest_sinter_m": snappedf(min_sinter_d, 1.0),
		})
	return {"adits": adits, "sinters": sinters, "yard_candidates": cands}


func _probe_outpost_pads(region: RefCounted, site_pins: Dictionary) -> Array:
	var out: Array = []
	for slug: String in ["post_g1", "post_g2", "post_g3", "post_r1", "post_r2", "post_r3", "tempest_lookout", "tears_camp"]:
		var sc: Vector2 = site_pins[slug]["sc"]
		var lo := INF; var hi := -INF; var sum := 0.0; var n := 0
		for x in range(-20, 21, 4):
			for z in range(-20, 21, 4):
				var h := float(region.call("height_at", sc.x + float(x), sc.y + float(z)))
				lo = minf(lo, h); hi = maxf(hi, h); sum += h; n += 1
		out.append({
			"slug": slug,
			"pin_h": snappedf(float(site_pins[slug]["h"]), 0.1),
			"pad_40m_min_h": snappedf(lo, 0.1),
			"pad_40m_max_h": snappedf(hi, 0.1),
			"pad_40m_relief_m": snappedf(hi - lo, 0.1),
			"pad_40m_mean_slope": snappedf((hi - lo) / 40.0, 0.005),
		})
	return out


func _probe_watch_sightlines(region: RefCounted, site_pins: Dictionary) -> Array:
	var pairs := [
		["gold_line", "strongwall", "post_g1"],
		["gold_line", "post_g1", "post_g2"],
		["gold_line", "post_g2", "post_g3"],
		["gold_line", "post_g3", "koldlod"],
		["rift_line", "strongwall", "post_r1"],
		["rift_line", "post_r1", "post_r2"],
		["rift_line", "post_r2", "post_r3"],
		["rift_line", "post_r3", "tempest"],
		["rift_line", "tempest", "tempest_lookout"],
		["cross", "post_g1", "strongwall"],
		["cross", "post_r3", "tears_camp"],
	]
	var out: Array = []
	for p: Array in pairs:
		var a_sc: Vector2 = site_pins[str(p[1])]["sc"]
		var b_sc: Vector2 = site_pins[str(p[2])]["sc"]
		var ah := float(site_pins[str(p[1])]["h"]) + 12.0
		var bh := float(site_pins[str(p[2])]["h"]) + 12.0
		var dist := a_sc.distance_to(b_sc)
		var steps := maxi(2, int(dist / 20.0))
		var worst_clr := INF
		var worst_t := 0.0
		for k in range(1, steps):
			var t := float(k) / float(steps)
			var q := a_sc.lerp(b_sc, t)
			var line_y := lerpf(ah, bh, t)
			var gy := float(region.call("height_at", q.x, q.y))
			var clr := line_y - gy
			if clr < worst_clr:
				worst_clr = clr
				worst_t = t
		out.append({
			"line": str(p[0]),
			"from": str(p[1]), "to": str(p[2]),
			"dist_m": snappedf(dist, 1.0),
			"clear": worst_clr > 0.0,
			"min_clearance_m": snappedf(worst_clr, 0.1),
			"pinch_frac": snappedf(worst_t, 0.01),
		})
	return out


func _probe_sun_hours() -> Dictionary:
	var sky: Node = scene.get("sky")
	if sky == null:
		return {"chosen_dusk_hour": 16.33, "samples": []}
	var orig_h := float(sky.hour)
	var samples: Array = []
	var best_h := 16.33
	var best_score := INF
	for hr: float in [12.0, 16.0, 16.33, 16.75, 17.0, 17.25, 17.5, 17.75, 18.0, 22.0]:
		sky.hour = hr
		sky._update()
		var st: Dictionary = sky.get("state")
		var alt := float(st.get("sunAlt", 0.0))
		samples.append({"hour": hr, "sun_alt_deg": snappedf(alt, 0.2)})
		if hr >= 15.5 and hr <= 19.0 and alt >= 3.0 and alt <= 14.0:
			var sc := absf(alt - 8.0)
			if sc < best_score:
				best_score = sc
				best_h = hr
	sky.hour = orig_h
	sky._update()
	return {"chosen_dusk_hour": best_h, "samples": samples}
