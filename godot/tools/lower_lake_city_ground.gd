extends SceneTree
## Full-footprint terrain sampler for canonical Qiblai (1,608 m mandala + SE oilfield/mission)
## and canonical Gihon (1,060 m Chiang Mai wall + Lake Qiblai harbour + Sitār Ḍrāi riverfront).
## Writes:
##   res://data/lower-lake-survey/qiblai-city-ground.{bin,json}
##   res://data/lower-lake-survey/gihon-city-ground.{bin,json}
##
## Run headless on GPU lane lock:
##   python tools/harness.py lock --lane auto --stall 90 -- <godot> --headless --path godot --script res://tools/lower_lake_city_ground.gd '--' --drawn --no-qiblai --no-gihon --no-lake-towns --no-erehwon --no-pher --no-thalaba --no-viridian --no-caves-of-ice --no-south-sites --no-strongbow --no-town-lods --no-flora --no-grass --no-life --no-rocks --no-oh --no-twins-sites

const LAKE_QIBLAI_Y := -780.48
const OUT_DIR := "res://data/lower-lake-survey"
const QB_PIN_SPHERE := Vector2(-228512.7, -56050.3)
const GH_PIN_SPHERE := Vector2(-224226.1, -54926.1)
const GH_ROT_RAD := 0.1745329252   # +10.0 deg (water_bearing = 350 deg)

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
		push_error("lower_lake_city_ground: drawn ground not active (pass '--' --drawn)")
		quit(1)
		return true

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var qb_ok := _sample_qiblai(region)
	var gh_ok := _sample_gihon(region)
	print("lower_lake_city_ground: done qb_ok=%s gh_ok=%s" % [str(qb_ok), str(gh_ok)])
	quit(0 if (qb_ok and gh_ok) else 1)
	return true


func _is_wet_or_river(region: RefCounted, sx: float, sz: float, river_pad: float = 24.0) -> int:
	if not (region.call("lake_at", sx, sz) as Dictionary).is_empty():
		return 1
	if region.has_method("in_river") and bool(region.call("in_river", sx, sz, river_pad)):
		return 2
	return 0


func _sample_qiblai(region: RefCounted) -> bool:
	var pin_sc: Vector2 = region.call("sphere_to_scene", QB_PIN_SPHERE.x, QB_PIN_SPHERE.y)
	# Scan dry south-bank centres south of Nahr ash-Shalālāt (xd.river.16) and west of Lake Qiblai (x_sphere <= -227312)
	var best_sp := Vector2(-228200.0, -54860.0)
	var best_sc := INF
	var best_info := {}
	var xs := range(-229200, -227800, 120)
	var zs := range(-55400, -53600, 120)
	for sz_i: int in zs:
		for sx_i: int in xs:
			var cand_sp := Vector2(float(sx_i), float(sz_i))
			var cand_sc: Vector2 = region.call("sphere_to_scene", cand_sp.x, cand_sp.y)
			# Quick reject if east edge enters Lake Qiblai or north edge hits xd.river.16
			var wet := 0
			var riv := 0
			var h_min := INF
			var h_max := -INF
			for dz: float in [-820.0, -550.0, -275.0, 0.0, 275.0, 550.0, 820.0]:
				for dx: float in [-820.0, -550.0, -275.0, 0.0, 275.0, 550.0, 820.0]:
					var wx := cand_sc.x + dx
					var wz := cand_sc.y + dz
					var flag := _is_wet_or_river(region, wx, wz, 22.0)
					if flag == 1:
						wet += 1
					elif flag == 2:
						riv += 1
					var hy := float(region.call("height_at", wx, wz))
					h_min = minf(h_min, hy)
					h_max = maxf(h_max, hy)
			if wet > 0 or riv > 0:
				continue
			var span := h_max - h_min
			var dist := cand_sp.distance_to(QB_PIN_SPHERE)
			# Strongly prefer low relief span and proximity to skm4jjo2vl pin
			var score := span * 12.0 + dist
			if score < best_sc:
				best_sc = score
				best_sp = cand_sp
				best_info = {"wet_coarse": wet, "riv_coarse": riv, "h_min": h_min, "h_max": h_max, "span": span, "dist_to_pin": dist}

	# Fine-check selected candidate on 40 m grid across ±820 m; if any river/lake hit, scan slightly south/west
	var org_sc: Vector2 = region.call("sphere_to_scene", best_sp.x, best_sp.y)
	if best_info.is_empty():
		print("qiblai scan: NO completely dry coarse candidate found; falling back to lowest-wet scan")
		best_sc = INF
		for sz_i: int in range(-55200, -53000, 160):
			for sx_i: int in range(-229800, -227900, 160):
				var cand_sp2 := Vector2(float(sx_i), float(sz_i))
				var cand_sc2: Vector2 = region.call("sphere_to_scene", cand_sp2.x, cand_sp2.y)
				var bad := 0
				var h_min2 := INF
				var h_max2 := -INF
				for dz: float in range(-820, 821, 164):
					for dx: float in range(-820, 821, 164):
						var wx := cand_sc2.x + float(dx)
						var wz := cand_sc2.y + float(dz)
						if _is_wet_or_river(region, wx, wz, 16.0) != 0:
							bad += 1
						var hy2 := float(region.call("height_at", wx, wz))
						h_min2 = minf(h_min2, hy2)
						h_max2 = maxf(h_max2, hy2)
				var score2 := float(bad) * 5000.0 + (h_max2 - h_min2) * 10.0 + cand_sp2.distance_to(QB_PIN_SPHERE)
				if score2 < best_sc:
					best_sc = score2
					best_sp = cand_sp2
					best_info = {"bad_coarse": bad, "h_min": h_min2, "h_max": h_max2, "span": h_max2 - h_min2, "dist_to_pin": cand_sp2.distance_to(QB_PIN_SPHERE)}
		org_sc = region.call("sphere_to_scene", best_sp.x, best_sp.y)

	# Also verify dense 651x651 grid (step = 4.0 m, x,z in [-1300, +1300])
	var half := 1300.0
	var step := 4.0
	var gn := int(round(2.0 * half / step)) + 1
	var bin_buf := PackedByteArray()
	bin_buf.resize(gn * gn * 2)
	var wall_wet := 0
	var wall_riv := 0
	var wall_min := INF
	var wall_max := -INF
	var wall_hs: Array[float] = []
	for j in range(gn):
		var lz := -half + float(j) * step
		var wz := org_sc.y + lz
		for i in range(gn):
			var lx := -half + float(i) * step
			var wx := org_sc.x + lx
			var hy := float(region.call("height_at", wx, wz))
			var q := clampi(int(round((hy - LAKE_QIBLAI_Y) * 10.0)), -32767, 32767)
			bin_buf.encode_s16((j * gn + i) * 2, q)
			if absf(lx) <= 812.0 and absf(lz) <= 812.0:
				wall_min = minf(wall_min, hy)
				wall_max = maxf(wall_max, hy)
				if (i % 4 == 0) and (j % 4 == 0):
					wall_hs.append(hy)
					var fl := _is_wet_or_river(region, wx, wz, 8.0)
					if fl == 1:
						wall_wet += 1
					elif fl == 2:
						wall_riv += 1
	wall_hs.sort()
	var wall_med := wall_hs[wall_hs.size() / 2] if not wall_hs.is_empty() else LAKE_QIBLAI_Y + 10.0
	var wall_p75 := wall_hs[int(wall_hs.size() * 0.75)] if not wall_hs.is_empty() else wall_med

	# Collect xd.river.16 and xd.trail.1 points in local frame
	var idx: Dictionary = region.get("idx")
	var riv16_loc: Array = []
	for r_v: Variant in (idx.get("rivers", []) as Array):
		var r: Dictionary = r_v
		if str(r.get("id", "")) == "xd.river.16":
			for p_v: Variant in (r.get("pts", []) as Array):
				var p: Array = p_v
				var sc: Vector2 = region.call("sphere_to_scene", float(p[0]), float(p[1]))
				var rel := sc - org_sc
				if absf(rel.x) <= half + 300.0 and absf(rel.y) <= half + 300.0:
					riv16_loc.append([snappedf(rel.x, 0.1), snappedf(rel.y, 0.1)])
	var trail1_end_loc := [0.0, 0.0]
	for tr_v: Variant in (idx.get("trails", []) as Array):
		var tr: Dictionary = tr_v
		if str(tr.get("id", "")) == "xd.trail.1":
			var pts: Array = tr.get("pts", [])
			if not pts.is_empty():
				var lp: Array = pts[-1]
				var t_sc: Vector2 = region.call("sphere_to_scene", float(lp[0]), float(lp[1]))
				var t_rel := t_sc - org_sc
				trail1_end_loc = [snappedf(t_rel.x, 0.1), snappedf(t_rel.y, 0.1)]

	var bin_path := OUT_DIR + "/qiblai-city-ground.bin"
	var f := FileAccess.open(bin_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(bin_buf)
	f.close()

	var pin_rel := pin_sc - org_sc
	var meta := {
		"slug": "qiblai",
		"id": "skm4jjo2vl",
		"origin_sphere": [snappedf(best_sp.x, 0.1), snappedf(best_sp.y, 0.1)],
		"pin_sphere": [QB_PIN_SPHERE.x, QB_PIN_SPHERE.y],
		"pin_local": [snappedf(pin_rel.x, 0.1), snappedf(pin_rel.y, 0.1)],
		"rot_rad": 0.0,
		"datum_m": LAKE_QIBLAI_Y,
		"nx": gn,
		"nz": gn,
		"x0": -half,
		"z0": -half,
		"step": step,
		"half": half,
		"c0": 0.0,
		"c1": 0.0,
		"wall_min_m": snappedf(wall_min, 0.01),
		"wall_max_m": snappedf(wall_max, 0.01),
		"wall_med_m": snappedf(wall_med, 0.01),
		"wall_p75_m": snappedf(wall_p75, 0.01),
		"wall_span_m": snappedf(wall_max - wall_min, 0.01),
		"wall_wet_samples": wall_wet,
		"wall_riv_samples": wall_riv,
		"trail1_end_local": trail1_end_loc,
		"river16_local": riv16_loc,
		"scan_info": best_info,
	}
	var jf := FileAccess.open(OUT_DIR + "/qiblai-city-ground.json", FileAccess.WRITE)
	jf.store_string(JSON.stringify(meta, "  ") + "\n")
	jf.close()
	print("QIBLAI: origin_sphere=%s span=%.1f m [%.1f..%.1f] med=%.1f wet=%d riv=%d trail_end=%s" % [
		str(meta["origin_sphere"]), wall_max - wall_min, wall_min, wall_max, wall_med, wall_wet, wall_riv, str(trail1_end_loc)])
	return true


func _sample_gihon(region: RefCounted) -> bool:
	var pin_sc: Vector2 = region.call("sphere_to_scene", GH_PIN_SPHERE.x, GH_PIN_SPHERE.y)
	# Frame: rot_rad = +10.0 deg (water_bearing = 350 deg): +x (u) east along shore, +z (v) south inland, -z north into Lake Qiblai
	var basis := Basis(Vector3.UP, GH_ROT_RAD)
	# Candidate shore base near (-224020, -55150); snap landing_sphere onto exact -780.48 m Lake Qiblai waterline
	var cand_sp := Vector2(-224020.0, -55150.0)
	var cand_sc: Vector2 = region.call("sphere_to_scene", cand_sp.x, cand_sp.y)
	var best_u_shift := 0.0
	var best_v_shore := 0.0
	var best_score := INF
	for u_off: float in [-200.0, -100.0, 0.0, 100.0, 200.0, 300.0, 400.0, 550.0, 700.0]:
		var b_sc3 := Vector3(cand_sc.x, 0.0, cand_sc.y) + basis * Vector3(u_off, 0.0, 0.0)
		# Walk along local v (-400 .. +400) to find the exact dry/wet waterline
		var v_shore := INF
		for iv in range(-400, 401, 4):
			var p3 := b_sc3 + basis * Vector3(0.0, 0.0, float(iv))
			var wet_here := not (region.call("lake_at", p3.x, p3.z) as Dictionary).is_empty()
			var p_n := b_sc3 + basis * Vector3(0.0, 0.0, float(iv - 8))
			var wet_n := not (region.call("lake_at", p_n.x, p_n.z) as Dictionary).is_empty()
			if (not wet_here) and wet_n:
				v_shore = float(iv)
				break
		if v_shore == INF:
			continue
		var l_sc3 := b_sc3 + basis * Vector3(0.0, 0.0, v_shore)
		# Check outer city square u in [-550, +550], v in [150, 1250] for 0 lake / 0 river hits
		var wet := 0
		var riv := 0
		var harb_wet := 0
		var harb_tot := 0
		var h_min := INF
		var h_max := -INF
		for v_c: float in range(150, 1251, 110):
			for u_c: float in range(-550, 551, 110):
				var qc := l_sc3 + basis * Vector3(u_c, 0.0, v_c)
				var fl := _is_wet_or_river(region, qc.x, qc.z, 18.0)
				if fl == 1:
					wet += 1
				elif fl == 2:
					riv += 1
				var hy := float(region.call("height_at", qc.x, qc.z))
				h_min = minf(h_min, hy)
				h_max = maxf(h_max, hy)
		for v_h: float in [-80.0, -160.0, -260.0, -360.0]:
			for u_h: float in [-400.0, -200.0, 0.0, 200.0, 350.0]:
				var qh := l_sc3 + basis * Vector3(u_h, 0.0, v_h)
				harb_tot += 1
				if not (region.call("lake_at", qh.x, qh.z) as Dictionary).is_empty():
					harb_wet += 1
		var score := float(wet) * 20000.0 + float(riv) * 15000.0 + float(harb_tot - harb_wet) * 5000.0 + (h_max - h_min) * 3.0 + absf(u_off) * 0.5
		if score < best_score:
			best_score = score
			best_u_shift = u_off
			best_v_shore = v_shore

	var land3 := Vector3(cand_sc.x, 0.0, cand_sc.y) + basis * Vector3(best_u_shift, 0.0, best_v_shore)
	var org_sc := Vector2(land3.x, land3.z)
	var org_sp: Vector2 = region.call("scene_to_sphere", org_sc.x, org_sc.y)
	var xf := Transform3D(basis, Vector3(org_sc.x, 0.0, org_sc.y))
	var xf_inv := xf.affine_inverse()

	# Sample 601x601 grid, step=4.0, half=1200.0, c0=0.0, c1=600.0 -> u in [-1200,+1200], v in [-600,+1800]
	var half := 1200.0
	var c0 := 0.0
	var c1 := 600.0
	var step := 4.0
	var gn := int(round(2.0 * half / step)) + 1
	var bin_buf := PackedByteArray()
	bin_buf.resize(gn * gn * 2)
	var city_wet := 0
	var city_riv := 0
	var city_min := INF
	var city_max := -INF
	for j in range(gn):
		var lv := c1 - half + float(j) * step
		for i in range(gn):
			var lu := c0 - half + float(i) * step
			var wp := xf * Vector3(lu, 0.0, lv)
			var hy := float(region.call("height_at", wp.x, wp.z))
			var q := clampi(int(round((hy - LAKE_QIBLAI_Y) * 10.0)), -32767, 32767)
			bin_buf.encode_s16((j * gn + i) * 2, q)
			if absf(lu) <= 546.0 and lv >= 154.0 and lv <= 1246.0:
				city_min = minf(city_min, hy)
				city_max = maxf(city_max, hy)
				if (i % 5 == 0) and (j % 5 == 0):
					var fl := _is_wet_or_river(region, wp.x, wp.z, 8.0)
					if fl == 1:
						city_wet += 1
					elif fl == 2:
						city_riv += 1

	# Collect xd.river.18 (Sitār Ḍrāi) points in Gihon local (u, v) frame
	var idx: Dictionary = region.get("idx")
	var riv18_loc: Array = []
	for r_v: Variant in (idx.get("rivers", []) as Array):
		var r: Dictionary = r_v
		if str(r.get("id", "")) == "xd.river.18":
			for p_v: Variant in (r.get("pts", []) as Array):
				var p: Array = p_v
				var sc: Vector2 = region.call("sphere_to_scene", float(p[0]), float(p[1]))
				var loc3 := xf_inv * Vector3(sc.x, 0.0, sc.y)
				if loc3.x >= -half - 200.0 and loc3.x <= half + 200.0 and loc3.z >= -600.0 and loc3.z <= 1900.0:
					riv18_loc.append([snappedf(loc3.x, 0.1), snappedf(loc3.z, 0.1)])

	var bin_path := OUT_DIR + "/gihon-city-ground.bin"
	var f := FileAccess.open(bin_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(bin_buf)
	f.close()

	var pin_loc := xf_inv * Vector3(pin_sc.x, 0.0, pin_sc.y)
	var meta := {
		"slug": "gihon",
		"id": "sgihon00001",
		"origin_sphere": [snappedf(org_sp.x, 0.1), snappedf(org_sp.y, 0.1)],
		"pin_sphere": [GH_PIN_SPHERE.x, GH_PIN_SPHERE.y],
		"pin_local": [snappedf(pin_loc.x, 0.1), snappedf(pin_loc.z, 0.1)],
		"rot_rad": GH_ROT_RAD,
		"datum_m": LAKE_QIBLAI_Y,
		"nx": gn,
		"nz": gn,
		"x0": c0 - half,
		"z0": c1 - half,
		"step": step,
		"half": half,
		"c0": c0,
		"c1": c1,
		"city_min_m": snappedf(city_min, 0.01),
		"city_max_m": snappedf(city_max, 0.01),
		"city_span_m": snappedf(city_max - city_min, 0.01),
		"city_wet_samples": city_wet,
		"city_riv_samples": city_riv,
		"u_shift": best_u_shift,
		"v_shore": best_v_shore,
		"river18_local": riv18_loc,
	}
	var jf := FileAccess.open(OUT_DIR + "/gihon-city-ground.json", FileAccess.WRITE)
	jf.store_string(JSON.stringify(meta, "  ") + "\n")
	jf.close()
	print("GIHON: origin_sphere=%s u_shift=%.0f v_shore=%.0f city=[%.1f..%.1f] (span=%.1f) wet=%d riv=%d riv18_pts=%d" % [
		str(meta["origin_sphere"]), best_u_shift, best_v_shore, city_min, city_max, city_max - city_min, city_wet, city_riv, riv18_loc.size()])
	return true
