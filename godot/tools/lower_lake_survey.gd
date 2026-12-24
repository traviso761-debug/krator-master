extends SceneTree
## Lower Lake site survey probe (HANDOFF-GEMINI-QIBLAI-GIHON-LOWER-LAKE-2026-12-19.md step 1):
## Loads `res://xanadu_open.tscn` with `--drawn` and all settlement mounts off, samples `region.height_at` and
## `region.lake_at` over each of the four Lower Lake footprints:
##   - Qiblai (`skm4jjo2vl`): 1.7 km square (-850..+850 x -850..+850 m, 4 m step)
##   - Gihon (`sgihon00001`): page extent (-1100..+1100 x -1000..+1000 m, 4 m step) + `gh_city.gd` sub-footprint
##   - Kirstabal (`sl758m2396`): radius 800 m (-800..+800 m grid, 4 m step, stats on r <= 800 m)
##   - The Landing (`slanding001`): radius 800 m (-800..+800 m grid, 4 m step, stats on r <= 800 m) + outlet probe
## Writes int16 decimetre grids (`res://data/lower-lake-survey/<slug>-ground.{bin,json}`, row-major z then x, as
## Theodiga's) and `res://data/lower-lake-survey/report.json` (relief, mean/p95 slope, lake/under-lake share,
## river crossings from both `idx.rivers` and meandered `region_streams`, shoreline bearings, and `xd.trail.1` end).
##
## Run under GPU lane lock:
##   python tools/harness.py lock --lane auto --stall 90 -- <godot> --headless --path godot --script res://tools/lower_lake_survey.gd '--' --drawn --no-lake-towns --no-erehwon --no-pher --no-thalaba --no-viridian --no-caves-of-ice --no-south-sites --no-strongbow --no-town-lods --no-flora --no-grass --no-life --no-rocks --no-oh --no-twins-sites

const LAKE_QIBLAI_Y := -780.48
const STEP := 4.0
const OUT_DIR := "res://data/lower-lake-survey"

const SITES := [
	{
		"slug": "qiblai",
		"id": "skm4jjo2vl",
		"name": "Qiblai",
		"kind": "city",
		"shape": "square",
		"x0": -850.0, "x1": 850.0,
		"z0": -850.0, "z1": 850.0,
		"radius": 0.0,
	},
	{
		"slug": "gihon",
		"id": "sgihon00001",
		"name": "Gihon",
		"kind": "city",
		"shape": "rect",
		"x0": -1100.0, "x1": 1100.0,
		"z0": -1000.0, "z1": 1000.0,
		"radius": 0.0,
	},
	{
		"slug": "kirstabal",
		"id": "sl758m2396",
		"name": "Kirstabal",
		"kind": "town",
		"shape": "disc",
		"x0": -800.0, "x1": 800.0,
		"z0": -800.0, "z1": 800.0,
		"radius": 800.0,
	},
	{
		"slug": "landing",
		"id": "slanding001",
		"name": "The Landing",
		"kind": "town",
		"shape": "disc",
		"x0": -800.0, "x1": 800.0,
		"z0": -800.0, "z1": 800.0,
		"radius": 800.0,
	},
]

var scene: Node3D = null
var frame := 0


func _initialize() -> void:
	OS.low_processor_usage_mode_sleep_usec = 0
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame != 12:
		return false
	var region: RefCounted = scene.get("region")
	if region == null or not bool(region.get("drawn")):
		push_error("lower_lake_survey: drawn ground not active (pass '--' --drawn)")
		quit(1)
		return true

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var report_sites: Array = []
	for spec_v: Variant in SITES:
		var spec: Dictionary = spec_v
		var res := _survey_site(region, spec)
		report_sites.append(res)

	var qiblai_candidates := _probe_qiblai_frames(region)
	var gihon_candidates := _probe_gihon_frames(region)
	var outlet_probe := _probe_point_disc(region, Vector2(-227432.8, -55820.8), 800.0, "drawn_outlet_nahr_ash_shalalat")
	var alph_mouth_probe := _probe_point_disc(region, Vector2(-226977.4, -56077.4), 800.0, "drawn_alph_mouth")

	var shot_views: Array = []
	for s_v2: Variant in report_sites:
		var s2: Dictionary = s_v2
		var psc := Vector2(float((s2["drawn_pin_scene"] as Array)[0]), float((s2["drawn_pin_scene"] as Array)[1]))
		var is_city := str(s2["kind"]) == "city"
		var back := 1350.0 if is_city else 820.0
		var rise := 600.0 if is_city else 360.0
		var vrec: Dictionary = scene.call("_view_rec", str(s2["name"]), psc, back, rise, 6.0)
		var vp: Array = scene.call("_view_points", vrec)
		var eye3: Vector3 = vp[0]
		var at3: Vector3 = vp[1]
		shot_views.append({
			"slug": str(s2["slug"]),
			"name": str(s2["name"]),
			"id": str(s2["id"]),
			"back_m": back,
			"rise_m": rise,
			"scene_eye": [snappedf(eye3.x, 0.5), snappedf(eye3.y, 0.5), snappedf(eye3.z, 0.5)],
			"scene_at": [snappedf(at3.x, 0.5), snappedf(at3.y, 0.5), snappedf(at3.z, 0.5)],
		})

	var full_report := {
		"format": "krator-lower-lake-survey",
		"version": 1,
		"from": "godot/tools/lower_lake_survey.gd",
		"lake_qiblai_level_m": LAKE_QIBLAI_Y,
		"world": (region.get("idx") as Dictionary).get("world", {}),
		"sites": report_sites,
		"shot_views": shot_views,
		"qiblai_frame_candidates": qiblai_candidates,
		"gihon_frame_candidates": gihon_candidates,
		"landing_outlet_probes": [outlet_probe, alph_mouth_probe],
	}
	var rf := FileAccess.open(OUT_DIR + "/report.json", FileAccess.WRITE)
	rf.store_string(JSON.stringify(full_report, "  ") + "\n")
	rf.close()

	print("=== LOWER LAKE SURVEY COMPLETE ===")
	for s_v: Variant in report_sites:
		var s: Dictionary = s_v
		var fp: Dictionary = s["footprint_stats"]
		print("  %-12s (%s) pin_sp=%s pin_h=%.2f m | relief=%.2f m (%.2f..%.2f) | mean_slope=%.3f (p95=%.3f) | under_lake=%.1f%% (in_lake_poly=%.1f%%)" % [
			str(s["name"]), str(s["id"]), JSON.stringify(s["drawn_pin_sphere"]), float(s["pin_height_m"]),
			float(fp["relief_m"]), float(fp["min_m"]), float(fp["max_m"]),
			float(fp["mean_slope"]), float(fp["p95_slope"]),
			100.0 * float(fp["under_lake_share"]), 100.0 * float(fp["lake_poly_share"]),
		])
	quit(0)
	return true


func _in_footprint(x: float, z: float, shape: String, rad: float) -> bool:
	if shape == "disc":
		return (x * x + z * z) <= rad * rad
	return true


func _percentile(vals: Array, p: float) -> float:
	if vals.is_empty():
		return 0.0
	var cp := vals.duplicate()
	cp.sort()
	var idx := clampi(int(roundf(p * float(cp.size() - 1))), 0, cp.size() - 1)
	return float(cp[idx])


func _survey_site(region: RefCounted, spec: Dictionary) -> Dictionary:
	var tid := str(spec["id"])
	var slug := str(spec["slug"])
	var pin_sp: Vector2 = region.call("drawn_point", tid)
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
	var dry_min := INF
	var dry_max := -INF
	var fp_cells := 0
	var under_lake := 0
	var in_lake_poly := 0
	var dry_cells := 0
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

			if is_finite(h) and _in_footprint(x, z, shape, rad):
				fp_cells += 1
				fp_min = minf(fp_min, h)
				fp_max = maxf(fp_max, h)
				fp_heights.append(h)
				var L: Dictionary = region.call("lake_at", gx, gz)
				var is_lpoly := not L.is_empty() and absf(float(L.get("level", 0.0)) - LAKE_QIBLAI_Y) < 5.0
				if is_lpoly:
					in_lake_poly += 1
				if h <= LAKE_QIBLAI_Y:
					under_lake += 1
				else:
					dry_cells += 1
					dry_min = minf(dry_min, h)
					dry_max = maxf(dry_max, h)
			i += 1

	# Compute finite-difference slopes over footprint (all cells and dry-only cells)
	var slope_sum := 0.0
	var slope_n := 0
	var dry_slope_sum := 0.0
	var dry_slope_n := 0
	var slopes: Array = []
	var dry_slopes: Array = []
	for iz in range(1, nz - 1):
		var z := z0 + float(iz) * STEP
		for ix in range(1, nx - 1):
			var x := x0 + float(ix) * STEP
			if not _in_footprint(x, z, shape, rad):
				continue
			var hc := heights[iz * nx + ix]
			var hx0 := heights[iz * nx + (ix - 1)]
			var hx1 := heights[iz * nx + (ix + 1)]
			var hz0 := heights[(iz - 1) * nx + ix]
			var hz1 := heights[(iz + 1) * nx + ix]
			var dhdx := (hx1 - hx0) / (2.0 * STEP)
			var dhdz := (hz1 - hz0) / (2.0 * STEP)
			var sl := sqrt(dhdx * dhdx + dhdz * dhdz)
			slope_sum += sl
			slope_n += 1
			slopes.append(sl)
			if hc > LAKE_QIBLAI_Y:
				dry_slope_sum += sl
				dry_slope_n += 1
				dry_slopes.append(sl)

	var out_base := "%s/%s-ground" % [OUT_DIR, slug]
	var fbin := FileAccess.open(out_base + ".bin", FileAccess.WRITE)
	fbin.store_buffer(buf)
	fbin.close()

	var grid_meta := {
		"format": "krator-%s-town-ground" % slug,
		"version": 1,
		"from": "godot/tools/lower_lake_survey.gd",
		"table_id": tid,
		"name": str(spec["name"]),
		"frame": "north-aligned at drawn pin: +x east, -z north, +z south; y in metres relative to datum_m",
		"drawn_pin_sphere": [snappedf(pin_sp.x, 0.1), snappedf(pin_sp.y, 0.1)],
		"origin_scene": [snappedf(pin_sc.x, 0.1), snappedf(pin_sc.y, 0.1)],
		"pin_height_m": snappedf(pin_h, 0.02),
		"datum_m": datum_m,
		"lake_level_m": LAKE_QIBLAI_Y,
		"rot_rad": 0.0,
		"shape": shape,
		"radius_m": rad,
		"x0": x0, "x1": x1, "z0": z0, "z1": z1,
		"step": STEP, "nx": nx, "nz": nz,
		"unit": "int16 decimetres over datum_m, row-major z then x (-32768 = no ground)",
		"lo": snappedf(grid_lo, 0.1),
		"hi": snappedf(grid_hi, 0.1),
	}
	var fj := FileAccess.open(out_base + ".json", FileAccess.WRITE)
	fj.store_string(JSON.stringify(grid_meta, "  ") + "\n")
	fj.close()

	var shore_rays := _scan_shoreline_rays(region, pin_sc, 2000.0)
	var rivers_idx := _trace_idx_features(region, pin_sc, "rivers", x0, x1, z0, z1, shape, rad, 2200.0)
	var trails_idx := _trace_idx_features(region, pin_sc, "trails", x0, x1, z0, z1, shape, rad, 2200.0)
	var streams_carved := _trace_region_streams(region, pin_sc, x0, x1, z0, z1, shape, rad, 2200.0)

	var sub_footprints := {}
	if slug == "qiblai":
		sub_footprints["godot_mandala_730m"] = _sub_box_stats(heights, nx, nz, x0, z0, -375.0, 375.0, -375.0, 375.0)
		sub_footprints["godot_oilfield_west"] = _sub_box_stats(heights, nx, nz, x0, z0, -590.0, -430.0, -110.0, 85.0)
		sub_footprints["page_outer_wall_1610m"] = _sub_box_stats(heights, nx, nz, x0, z0, -805.0, 805.0, -805.0, 805.0)
	elif slug == "gihon":
		sub_footprints["page_walled_square_1160m"] = _sub_box_stats(heights, nx, nz, x0, z0, -580.0, 580.0, -580.0, 580.0)
		sub_footprints["godot_gh_city_walled_470m"] = _sub_box_stats(heights, nx, nz, x0, z0, -245.0, 245.0, -205.0, 285.0)
		sub_footprints["godot_gh_city_with_quays"] = _sub_box_stats(heights, nx, nz, x0, z0, -260.0, 460.0, -300.0, 290.0)

	return {
		"slug": slug,
		"id": tid,
		"name": str(spec["name"]),
		"kind": str(spec["kind"]),
		"grid_bin": out_base + ".bin",
		"grid_json": out_base + ".json",
		"drawn_pin_sphere": [snappedf(pin_sp.x, 0.1), snappedf(pin_sp.y, 0.1)],
		"drawn_pin_scene": [snappedf(pin_sc.x, 0.1), snappedf(pin_sc.y, 0.1)],
		"pin_height_m": snappedf(pin_h, 0.02),
		"pin_above_lake_m": snappedf(pin_h - LAKE_QIBLAI_Y, 0.02),
		"datum_m": datum_m,
		"footprint": {"shape": shape, "x0": x0, "x1": x1, "z0": z0, "z1": z1, "radius_m": rad, "step_m": STEP, "nx": nx, "nz": nz},
		"footprint_stats": {
			"cells": fp_cells,
			"min_m": snappedf(fp_min, 0.02),
			"max_m": snappedf(fp_max, 0.02),
			"median_m": snappedf(_percentile(fp_heights, 0.5), 0.02),
			"relief_m": snappedf(fp_max - fp_min, 0.02),
			"dry_min_m": snappedf(dry_min if dry_cells > 0 else NAN, 0.02),
			"dry_max_m": snappedf(dry_max if dry_cells > 0 else NAN, 0.02),
			"dry_relief_m": snappedf((dry_max - dry_min) if dry_cells > 0 else 0.0, 0.02),
			"mean_slope": snappedf(slope_sum / float(maxi(1, slope_n)), 0.0005),
			"median_slope": snappedf(_percentile(slopes, 0.5), 0.0005),
			"p95_slope": snappedf(_percentile(slopes, 0.95), 0.0005),
			"dry_mean_slope": snappedf(dry_slope_sum / float(maxi(1, dry_slope_n)), 0.0005),
			"dry_p95_slope": snappedf(_percentile(dry_slopes, 0.95), 0.0005),
			"under_lake_cells": under_lake,
			"under_lake_share": snappedf(float(under_lake) / float(maxi(1, fp_cells)), 0.0005),
			"lake_poly_cells": in_lake_poly,
			"lake_poly_share": snappedf(float(in_lake_poly) / float(maxi(1, fp_cells)), 0.0005),
		},
		"sub_footprints": sub_footprints,
		"shoreline_rays": shore_rays,
		"idx_rivers": rivers_idx,
		"carved_streams": streams_carved,
		"idx_trails": trails_idx,
	}


func _sub_box_stats(heights: PackedFloat32Array, nx: int, nz: int, x0: float, z0: float, bx0: float, bx1: float, bz0: float, bz1: float) -> Dictionary:
	var lo := INF
	var hi := -INF
	var n := 0
	var wet := 0
	var sl_sum := 0.0
	var sl_n := 0
	for iz in range(1, nz - 1):
		var z := z0 + float(iz) * STEP
		if z < bz0 or z > bz1:
			continue
		for ix in range(1, nx - 1):
			var x := x0 + float(ix) * STEP
			if x < bx0 or x > bx1:
				continue
			var h := heights[iz * nx + ix]
			lo = minf(lo, h)
			hi = maxf(hi, h)
			n += 1
			if h <= LAKE_QIBLAI_Y:
				wet += 1
			var dhdx := (heights[iz * nx + (ix + 1)] - heights[iz * nx + (ix - 1)]) / (2.0 * STEP)
			var dhdz := (heights[(iz + 1) * nx + ix] - heights[(iz - 1) * nx + ix]) / (2.0 * STEP)
			sl_sum += sqrt(dhdx * dhdx + dhdz * dhdz)
			sl_n += 1
	return {
		"box": [bx0, bz0, bx1, bz1],
		"cells": n,
		"min_m": snappedf(lo, 0.02),
		"max_m": snappedf(hi, 0.02),
		"relief_m": snappedf(hi - lo, 0.02),
		"mean_slope": snappedf(sl_sum / float(maxi(1, sl_n)), 0.0005),
		"under_lake_share": snappedf(float(wet) / float(maxi(1, n)), 0.0005),
	}


## Scan 36 bearings (0 deg = north -z, 90 deg = east +x, clockwise) out to max_r to find the exact Lake Qiblai shoreline
func _scan_shoreline_rays(region: RefCounted, pin_sc: Vector2, max_r: float) -> Dictionary:
	var hits: Array = []
	var nearest_d := INF
	var nearest_brg := -1.0
	var nearest_rel := Vector2.INF
	for bi in range(36):
		var brg_deg := float(bi) * 10.0
		var rad_a := deg_to_rad(brg_deg)
		var dir := Vector2(sin(rad_a), -cos(rad_a))
		var prev_h := float(region.call("height_at", pin_sc.x, pin_sc.y))
		for step_i in range(1, int(max_r / 4.0) + 1):
			var d := float(step_i) * 4.0
			var p := pin_sc + dir * d
			var h := float(region.call("height_at", p.x, p.y))
			var L: Dictionary = region.call("lake_at", p.x, p.y)
			var is_lake := (not L.is_empty() and absf(float(L.get("level", 0.0)) - LAKE_QIBLAI_Y) < 5.0) or h <= LAKE_QIBLAI_Y
			if is_lake:
				var d_exact := d
				if prev_h > LAKE_QIBLAI_Y and h <= LAKE_QIBLAI_Y and prev_h > h:
					d_exact = d - 4.0 + 4.0 * (prev_h - LAKE_QIBLAI_Y) / (prev_h - h)
				var hit_rel := dir * d_exact
				hits.append({"bearing_deg": brg_deg, "dist_m": snappedf(d_exact, 0.5), "rel_xz": [snappedf(hit_rel.x, 0.5), snappedf(hit_rel.y, 0.5)], "lake_poly": not L.is_empty()})
				if d_exact < nearest_d:
					nearest_d = d_exact
					nearest_brg = brg_deg
					nearest_rel = hit_rel
				break
			prev_h = h
	return {
		"nearest_dist_m": snappedf(nearest_d, 0.5) if is_finite(nearest_d) else -1.0,
		"nearest_bearing_deg": nearest_brg,
		"nearest_rel_xz": [snappedf(nearest_rel.x, 0.5), snappedf(nearest_rel.y, 0.5)] if nearest_rel.is_finite() else [],
		"hits": hits,
	}


func _in_box_or_disc(dx: float, dz: float, x0: float, x1: float, z0: float, z1: float, shape: String, rad: float) -> bool:
	if shape == "disc":
		return (dx * dx + dz * dz) <= rad * rad
	return dx >= x0 and dx <= x1 and dz >= z0 and dz <= z1


func _trace_idx_features(region: RefCounted, pin_sc: Vector2, kind: String, x0: float, x1: float, z0: float, z1: float, shape: String, rad: float, reach_m: float) -> Array:
	var out: Array = []
	var arr: Array = (region.get("idx") as Dictionary).get(kind, [])
	for item_v: Variant in arr:
		var item: Dictionary = item_v
		var pts: Array = item.get("pts", [])
		if pts.is_empty():
			continue
		var near_count := 0
		var fp_pts: Array = []
		var sampled_near: Array = []
		var min_d := INF
		var closest_rel := Vector2.ZERO
		var closest_sp := Vector2.ZERO
		var closest_h := NAN
		for k in range(pts.size()):
			var p: Array = pts[k]
			var sp := Vector2(float(p[0]), float(p[1]))
			var sc: Vector2 = region.call("sphere_to_scene", sp.x, sp.y)
			var rel := sc - pin_sc
			var d := rel.length()
			if d <= reach_m:
				near_count += 1
				if d < min_d:
					min_d = d
					closest_rel = rel
					closest_sp = sp
					closest_h = float(region.call("height_at", sc.x, sc.y))
				if _in_box_or_disc(rel.x, rel.y, x0, x1, z0, z1, shape, rad):
					fp_pts.append([snappedf(rel.x, 0.5), snappedf(rel.y, 0.5), snappedf(float(region.call("height_at", sc.x, sc.y)), 0.1)])
				if near_count == 1 or k == pts.size() - 1 or k % 15 == 0:
					sampled_near.append([snappedf(rel.x, 0.5), snappedf(rel.y, 0.5), snappedf(float(region.call("height_at", sc.x, sc.y)), 0.1)])
		if near_count == 0:
			continue
		var p_start: Array = pts[0]
		var p_end: Array = pts[pts.size() - 1]
		var sc_end: Vector2 = region.call("sphere_to_scene", float(p_end[0]), float(p_end[1]))
		var rel_end := sc_end - pin_sc
		var rec := {
			"id": str(item.get("id", "")),
			"name": str(item.get("name", "")),
			"from": str(item.get("from", "")),
			"to": str(item.get("to", "")),
			"near_pts": near_count,
			"inside_footprint_pts": fp_pts.size(),
			"closest_dist_m": snappedf(min_d, 0.5),
			"closest_rel_xz": [snappedf(closest_rel.x, 0.5), snappedf(closest_rel.y, 0.5)],
			"closest_sphere_xz": [snappedf(closest_sp.x, 0.1), snappedf(closest_sp.y, 0.1)],
			"closest_ground_y": snappedf(closest_h, 0.05),
			"start_sphere": [snappedf(float(p_start[0]), 0.1), snappedf(float(p_start[1]), 0.1)],
			"end_sphere": [snappedf(float(p_end[0]), 0.1), snappedf(float(p_end[1]), 0.1)],
			"end_rel_xz": [snappedf(rel_end.x, 0.5), snappedf(rel_end.y, 0.5)],
			"end_ground_y": snappedf(float(region.call("height_at", sc_end.x, sc_end.y)), 0.05),
			"footprint_enter_rel": fp_pts[0] if not fp_pts.is_empty() else [],
			"footprint_exit_rel": fp_pts[fp_pts.size() - 1] if not fp_pts.is_empty() else [],
			"sampled_near_rel": sampled_near,
		}
		if kind == "trails" and pts.size() >= 20:
			var tail: Array = []
			for tk in range(maxi(0, pts.size() - 20), pts.size()):
				var tp: Array = pts[tk]
				var tsc: Vector2 = region.call("sphere_to_scene", float(tp[0]), float(tp[1]))
				var trel := tsc - pin_sc
				tail.append([snappedf(trel.x, 0.5), snappedf(trel.y, 0.5), snappedf(float(region.call("height_at", tsc.x, tsc.y)), 0.05)])
			rec["tail_20_rel"] = tail
		out.append(rec)
	return out


func _trace_region_streams(region: RefCounted, pin_sc: Vector2, x0: float, x1: float, z0: float, z1: float, shape: String, rad: float, reach_m: float) -> Array:
	var out: Array = []
	var groot: Node3D = region.get("root")
	var anchor: Node3D = scene.get("anchor")
	var r_to_sc := anchor.global_transform.affine_inverse() * groot.global_transform if (anchor != null and groot != null) else Transform3D.IDENTITY
	for S_v: Variant in (region.get("region_streams") as Array):
		var S: Dictionary = S_v
		var pts: Array = S.get("pts", [])
		var near_n := 0
		var fp_pts: Array = []
		var min_d := INF
		var closest_rel := Vector2.ZERO
		var closest_y := NAN
		for k in range(pts.size()):
			var p: Array = pts[k]
			var s3 := r_to_sc * Vector3(float(p[0]), 0.0, float(p[1]))
			var sc := Vector2(s3.x, s3.z)
			var rel := sc - pin_sc
			var d := rel.length()
			if d <= reach_m:
				near_n += 1
				if d < min_d:
					min_d = d
					closest_rel = rel
					closest_y = float(region.call("height_at", sc.x, sc.y))
				if _in_box_or_disc(rel.x, rel.y, x0, x1, z0, z1, shape, rad):
					fp_pts.append([snappedf(rel.x, 0.5), snappedf(rel.y, 0.5), snappedf(float(region.call("height_at", sc.x, sc.y)), 0.1)])
		if near_n > 0:
			out.append({
				"id": str(S.get("id", "")),
				"name": str(S.get("name", "")),
				"near_pts": near_n,
				"inside_footprint_pts": fp_pts.size(),
				"closest_dist_m": snappedf(min_d, 0.5),
				"closest_rel_xz": [snappedf(closest_rel.x, 0.5), snappedf(closest_rel.y, 0.5)],
				"closest_ground_y": snappedf(closest_y, 0.05),
				"footprint_enter_rel": fp_pts[0] if not fp_pts.is_empty() else [],
				"footprint_exit_rel": fp_pts[fp_pts.size() - 1] if not fp_pts.is_empty() else [],
			})
	return out


## Evaluate candidate north-aligned frames (north = -z, rot = 0) for Qiblai's qb_city.gd (wall_r = 365 m, oilfield x -580..-450)
func _probe_qiblai_frames(region: RefCounted) -> Array:
	var pin_sp: Vector2 = region.call("drawn_point", "skm4jjo2vl")
	var pin_sc: Vector2 = region.call("sphere_to_scene", pin_sp.x, pin_sp.y)
	# Gather river 16 (Nahr ash-Shalalat) and trail 1 scene points near Qiblai
	var riv_pts: Array[Vector2] = []
	var trail_pts: Array[Vector2] = []
	for r_v: Variant in ((region.get("idx") as Dictionary).get("rivers", []) as Array):
		var r: Dictionary = r_v
		if str(r.get("id", "")) == "xd.river.16":
			for p_v: Variant in (r["pts"] as Array):
				var p: Array = p_v
				var sc: Vector2 = region.call("sphere_to_scene", float(p[0]), float(p[1]))
				if sc.distance_to(pin_sc) < 2500.0:
					riv_pts.append(sc)
	for t_v: Variant in ((region.get("idx") as Dictionary).get("trails", []) as Array):
		var t: Dictionary = t_v
		if str(t.get("id", "")) == "xd.trail.1":
			for p_v: Variant in (t["pts"] as Array):
				var p: Array = p_v
				var sc: Vector2 = region.call("sphere_to_scene", float(p[0]), float(p[1]))
				if sc.distance_to(pin_sc) < 2500.0:
					trail_pts.append(sc)

	var offsets := [
		["at_pin", Vector2(0.0, 0.0)],
		["north_of_outlet_440m", Vector2(0.0, -440.0)],
		["nw_of_outlet", Vector2(-180.0, -450.0)],
		["south_of_outlet_450m", Vector2(0.0, 450.0)],
		["west_north_380m", Vector2(-240.0, -420.0)],
	]
	var out: Array = []
	for cand_v: Variant in offsets:
		var cand: Array = cand_v
		var label := str(cand[0])
		var off: Vector2 = cand[1]
		var c_sc := pin_sc + off
		var c_sp: Vector2 = region.call("scene_to_sphere", c_sc.x, c_sc.y)
		var ch := float(region.call("height_at", c_sc.x, c_sc.y))
		var lo := INF
		var hi := -INF
		var wet := 0
		var tot := 0
		for dz_i in range(-380, 381, 20):
			for dx_i in range(-380, 381, 20):
				var h := float(region.call("height_at", c_sc.x + float(dx_i), c_sc.y + float(dz_i)))
				lo = minf(lo, h)
				hi = maxf(hi, h)
				tot += 1
				if h <= LAKE_QIBLAI_Y:
					wet += 1
		var min_riv_d := INF
		for rp: Vector2 in riv_pts:
			var d_box := maxf(absf(rp.x - c_sc.x), absf(rp.y - c_sc.y))
			min_riv_d = minf(min_riv_d, d_box)
		# Distance from the 4 cardinal gates (0,-365), (365,0), (0,365), (-365,0) to xd.trail.1 and trail end
		var gates := {
			"north_gate": c_sc + Vector2(0.0, -365.0),
			"east_gate": c_sc + Vector2(365.0, 0.0),
			"south_gate": c_sc + Vector2(0.0, 365.0),
			"west_gate": c_sc + Vector2(-365.0, 0.0),
		}
		var gate_trail_d := {}
		var trail_end := trail_pts[trail_pts.size() - 1] if not trail_pts.is_empty() else pin_sc
		for gk: String in gates.keys():
			var gp: Vector2 = gates[gk]
			var best_td := INF
			for tp: Vector2 in trail_pts:
				best_td = minf(best_td, gp.distance_to(tp))
			gate_trail_d[gk] = {"nearest_trail_m": snappedf(best_td, 0.5), "to_trail_end_m": snappedf(gp.distance_to(trail_end), 0.5)}
		out.append({
			"label": label,
			"offset_from_pin_xz": [off.x, off.y],
			"centre_sphere": [snappedf(c_sp.x, 0.1), snappedf(c_sp.y, 0.1)],
			"centre_height_m": snappedf(ch, 0.02),
			"mandala_760m_min_m": snappedf(lo, 0.02),
			"mandala_760m_max_m": snappedf(hi, 0.02),
			"mandala_760m_relief_m": snappedf(hi - lo, 0.02),
			"mandala_wet_cells": wet,
			"river_chebyshev_dist_from_centre_m": snappedf(min_riv_d, 0.5),
			"river_outside_365m_wall": min_riv_d > 375.0,
			"gates_to_trail": gate_trail_d,
		})
	return out


## Evaluate shore-aligned waterfront frames for Gihon's gh_city.gd (quays at local z = -264, walled square around z = +40, half = 235)
func _probe_gihon_frames(region: RefCounted) -> Array:
	var pin_sp: Vector2 = region.call("drawn_point", "sgihon00001")
	var pin_sc: Vector2 = region.call("sphere_to_scene", pin_sp.x, pin_sp.y)
	var out: Array = []
	# Test bearings toward open water (around NNW..N, 310..360 deg) where local -z points out over Lake Qiblai
	for brg_deg: float in [315.0, 330.0, 340.0, 350.0, 0.0]:
		var b := deg_to_rad(brg_deg)
		var dir_water := Vector2(sin(b), -cos(b)) # local -z direction (toward Lake Qiblai)
		# Find shoreline along dir_water from pin_sc
		var shore_d := -1.0
		var prev_h := float(region.call("height_at", pin_sc.x, pin_sc.y))
		for step_i in range(1, 500):
			var d := float(step_i) * 4.0
			var p := pin_sc + dir_water * d
			var h := float(region.call("height_at", p.x, p.y))
			var L: Dictionary = region.call("lake_at", p.x, p.y)
			if (not L.is_empty() and absf(float(L.get("level", 0.0)) - LAKE_QIBLAI_Y) < 5.0) or h <= LAKE_QIBLAI_Y:
				shore_d = d
				if prev_h > LAKE_QIBLAI_Y and h <= LAKE_QIBLAI_Y and prev_h > h:
					shore_d = d - 4.0 + 4.0 * (prev_h - LAKE_QIBLAI_Y) / (prev_h - h)
				break
			prev_h = h
		if shore_d < 0.0:
			out.append({"water_bearing_deg": brg_deg, "shore_found": false})
			continue
		var shore_sc := pin_sc + dir_water * shore_d
		# In gh_city.gd, quays sit at local (0, -264) and lake boats at local z = -305..-460, so placing gh_city's origin
		# 264 m inland (-dir_water * 264) puts the Lake Gate quays (0, -264) right on the drawn -780.48 m shoreline!
		var origin_sc := shore_sc - dir_water * 264.0
		var origin_sp: Vector2 = region.call("scene_to_sphere", origin_sc.x, origin_sc.y)
		var ez := -dir_water # local +z points inland
		var ex := Vector2(ez.y, -ez.x) # right-handed +x along shore
		var rot_y := atan2(-ez.x, -ez.y) # Basis(Vector3.UP, rot_y) maps local (0,0,-1) -> (-sin(rot_y), 0, -cos(rot_y)); wait: verify Basis!
		# Check Basis(Vector3.UP, ry) * Vector3(0, 0, 1) = Vector3(sin(ry), 0, cos(ry)) == (ez.x, 0, ez.y) -> ry = atan2(ez.x, ez.y)
		rot_y = atan2(ez.x, ez.y)
		var quay_L := origin_sc + ex * (-68.0) + ez * (-264.0)
		var quay_C := origin_sc + ez * (-264.0)
		var quay_R := origin_sc + ex * (68.0) + ez * (-264.0)
		var boat_mid := origin_sc + ez * (-360.0)
		var wall_lo := INF
		var wall_hi := -INF
		var wall_wet := 0
		for u_i in range(-235, 236, 47):
			for v_i in range(-195, 276, 47):
				var wp := origin_sc + ex * float(u_i) + ez * float(v_i)
				var wh := float(region.call("height_at", wp.x, wp.y))
				wall_lo = minf(wall_lo, wh)
				wall_hi = maxf(wall_hi, wh)
				if wh <= LAKE_QIBLAI_Y:
					wall_wet += 1
		out.append({
			"water_bearing_deg": brg_deg,
			"shore_found": true,
			"pin_to_shore_m": snappedf(shore_d, 0.5),
			"rot_y_rad": snappedf(rot_y, 0.0005),
			"rot_y_deg": snappedf(rad_to_deg(rot_y), 0.1),
			"proposed_origin_sphere": [snappedf(origin_sp.x, 0.1), snappedf(origin_sp.y, 0.1)],
			"origin_shift_from_pin_m": snappedf(origin_sc.distance_to(pin_sc), 0.5),
			"origin_height_m": snappedf(float(region.call("height_at", origin_sc.x, origin_sc.y)), 0.02),
			"quays_heights_m": [
				snappedf(float(region.call("height_at", quay_L.x, quay_L.y)), 0.02),
				snappedf(float(region.call("height_at", quay_C.x, quay_C.y)), 0.02),
				snappedf(float(region.call("height_at", quay_R.x, quay_R.y)), 0.02),
			],
			"harbour_360m_out_height_m": snappedf(float(region.call("height_at", boat_mid.x, boat_mid.y)), 0.02),
			"harbour_360m_in_lake": not (region.call("lake_at", boat_mid.x, boat_mid.y) as Dictionary).is_empty(),
			"walled_square_min_m": snappedf(wall_lo, 0.02),
			"walled_square_max_m": snappedf(wall_hi, 0.02),
			"walled_square_relief_m": snappedf(wall_hi - wall_lo, 0.02),
			"walled_square_wet_samples": wall_wet,
		})
	return out


func _probe_point_disc(region: RefCounted, sp: Vector2, rad: float, label: String) -> Dictionary:
	var sc: Vector2 = region.call("sphere_to_scene", sp.x, sp.y)
	var ch := float(region.call("height_at", sc.x, sc.y))
	var lo := INF
	var hi := -INF
	var wet := 0
	var lpoly := 0
	var tot := 0
	var r_i := int(rad)
	for dz in range(-r_i, r_i + 1, 16):
		for dx in range(-r_i, r_i + 1, 16):
			if float(dx * dx + dz * dz) > rad * rad:
				continue
			var gx := sc.x + float(dx)
			var gz := sc.y + float(dz)
			var h := float(region.call("height_at", gx, gz))
			lo = minf(lo, h)
			hi = maxf(hi, h)
			tot += 1
			if h <= LAKE_QIBLAI_Y:
				wet += 1
			var L: Dictionary = region.call("lake_at", gx, gz)
			if not L.is_empty():
				lpoly += 1
	return {
		"label": label,
		"sphere_xz": [sp.x, sp.y],
		"centre_height_m": snappedf(ch, 0.02),
		"radius_m": rad,
		"min_m": snappedf(lo, 0.02),
		"max_m": snappedf(hi, 0.02),
		"relief_m": snappedf(hi - lo, 0.02),
		"under_lake_share": snappedf(float(wet) / float(maxi(1, tot)), 0.001),
		"lake_poly_share": snappedf(float(lpoly) / float(maxi(1, tot)), 0.001),
	}
