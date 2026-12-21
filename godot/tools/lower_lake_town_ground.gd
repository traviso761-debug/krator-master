extends SceneTree
## Full-footprint terrain sampler for Kirstabal (`sl758m2396`, 660 m Chiang Mai wall + Lake Qiblai harbour)
## and The Landing (`slanding001`, relocated to Lake Qiblai's drawn outlet `-227432.8, -55820.8`).
## Writes:
##   res://data/lower-lake-survey/kirstabal-city-ground.{bin,json}
##   res://data/lower-lake-survey/landing-city-ground.{bin,json}
##   res://data/lower-lake-survey/landing-city-mask.bin  (uint8 on 8 m grid: 0=dry, 1=lake, 2=river)
##
## Run headless on GPU lane lock:
##   python <harness.py> lock --desc "gemini gemini/lower-lake: sample Kirstabal and Landing ground" --lane auto --stall 90 -- <godot> --headless --path godot --script res://tools/lower_lake_town_ground.gd '--' --drawn --no-qiblai --no-gihon --no-lake-towns --no-erehwon --no-pher --no-thalaba --no-viridian --no-caves-of-ice --no-south-sites --no-strongbow --no-town-lods --no-flora --no-grass --no-life --no-rocks --no-oh --no-twins-sites

const LAKE_QIBLAI_Y := -780.48
const OUT_DIR := "res://data/lower-lake-survey"

const KS_PIN_SPHERE := Vector2(-221797.7, -55821.6)
const KS_ROT_RAD := 0.6981317   # +40.0 deg (water_bearing = 320 deg: +x NE shore, +z SE inland, -z NW lake)

const LD_ORIGIN_SPHERE := Vector2(-227432.8, -55820.8)   # drawn outlet (xd.river.16 head)
const LD_OLD_PIN_SPHERE := Vector2(-226589.9, -54648.2)
const LD_ROT_RAD := -0.3083     # -17.66 deg (+x ESE into Lake Qiblai, -x WNW downstream, -z N bank, +z S bank)

# Qiblai outer wall box in sphere coords (origin -228240,-54940, outer_half=804)
const QB_WALL_MIN := Vector2(-229044.0, -55744.0)
const QB_WALL_MAX := Vector2(-227436.0, -54136.0)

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
		push_error("lower_lake_town_ground: drawn ground not active (pass '--' --drawn)")
		quit(1)
		return true

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var ks_ok := _sample_kirstabal(region)
	var ld_ok := _sample_landing(region)
	print("lower_lake_town_ground: done ks_ok=%s ld_ok=%s" % [str(ks_ok), str(ld_ok)])
	quit(0 if (ks_ok and ld_ok) else 1)
	return true


func _is_wet_or_river(region: RefCounted, sx: float, sz: float, river_pad: float = 16.0) -> int:
	if not (region.call("lake_at", sx, sz) as Dictionary).is_empty():
		return 1
	if region.has_method("in_river") and bool(region.call("in_river", sx, sz, river_pad)):
		return 2
	return 0


func _sample_kirstabal(region: RefCounted) -> bool:
	var pin_sc: Vector2 = region.call("sphere_to_scene", KS_PIN_SPHERE.x, KS_PIN_SPHERE.y)
	var basis := Basis(Vector3.UP, KS_ROT_RAD)
	var base_sc3 := Vector3(pin_sc.x, 0.0, pin_sc.y)
	var best_u_shift := 0.0
	var best_v_shore := 0.0
	var best_score := INF

	for u_off_i in range(-200, 201, 40):
		var u_off := float(u_off_i)
		var b_sc3 := base_sc3 + basis * Vector3(u_off, 0.0, 0.0)
		var v_shore := INF
		for iv in range(-320, 321, 4):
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
		var wet := 0
		var riv := 0
		var harb_wet := 0
		var harb_tot := 0
		var h_min := INF
		var h_max := -INF
		for v_c in range(94, 787, 69):
			for u_c in range(-350, 351, 70):
				var qc := l_sc3 + basis * Vector3(float(u_c), 0.0, float(v_c))
				var fl := _is_wet_or_river(region, qc.x, qc.z, 18.0)
				if fl == 1:
					wet += 1
				elif fl == 2:
					riv += 1
				var hy := float(region.call("height_at", qc.x, qc.z))
				h_min = minf(h_min, hy)
				h_max = maxf(h_max, hy)
		for v_h in [-40.0, -100.0, -180.0, -260.0]:
			for u_h in [-240.0, -120.0, 0.0, 120.0]:
				var qh := l_sc3 + basis * Vector3(u_h, 0.0, v_h)
				harb_tot += 1
				if not (region.call("lake_at", qh.x, qh.z) as Dictionary).is_empty():
					harb_wet += 1
		var score := float(wet) * 20000.0 + float(riv) * 15000.0 + float(harb_tot - harb_wet) * 5000.0 + (h_max - h_min) * 3.0 + absf(u_off) * 0.5
		if score < best_score:
			best_score = score
			best_u_shift = u_off
			best_v_shore = v_shore

	if best_score == INF:
		print("KIRSTABAL: no shoreline crossing found in scan")
		return false

	var land3 := base_sc3 + basis * Vector3(best_u_shift, 0.0, best_v_shore)
	var org_sc := Vector2(land3.x, land3.z)
	var org_sp: Vector2 = region.call("scene_to_sphere", org_sc.x, org_sc.y)
	var xf := Transform3D(basis, Vector3(org_sc.x, 0.0, org_sc.y))
	var xf_inv := xf.affine_inverse()

	# 501 x 501 grid, step=4.0, half=1000.0, c0=0.0, c1=440.0 -> u in [-1000,+1000], v in [-560,+1440]
	var half := 1000.0
	var c0 := 0.0
	var c1 := 440.0
	var step := 4.0
	var gn := int(round(2.0 * half / step)) + 1
	var bin_buf := PackedByteArray()
	bin_buf.resize(gn * gn * 2)
	var sq_wet := 0
	var sq_riv := 0
	var sq_min := INF
	var sq_max := -INF
	for j in range(gn):
		var lv := c1 - half + float(j) * step
		for i in range(gn):
			var lu := c0 - half + float(i) * step
			var wp := xf * Vector3(lu, 0.0, lv)
			var hy := float(region.call("height_at", wp.x, wp.z))
			var q := clampi(int(round((hy - LAKE_QIBLAI_Y) * 10.0)), -32767, 32767)
			bin_buf.encode_s16((j * gn + i) * 2, q)
			if absf(lu) <= 350.0 and lv >= 94.0 and lv <= 786.0:
				sq_min = minf(sq_min, hy)
				sq_max = maxf(sq_max, hy)
				if (i % 4 == 0) and (j % 4 == 0):
					var fl := _is_wet_or_river(region, wp.x, wp.z, 8.0)
					if fl == 1:
						sq_wet += 1
					elif fl == 2:
						sq_riv += 1

	var idx: Dictionary = region.get("idx")
	var riv17_loc: Array = []
	var riv19_loc: Array = []
	for r_v: Variant in (idx.get("rivers", []) as Array):
		var r: Dictionary = r_v
		var rid := str(r.get("id", ""))
		if rid != "xd.river.17" and rid != "xd.river.19":
			continue
		for p_v: Variant in (r.get("pts", []) as Array):
			var p: Array = p_v
			var sc: Vector2 = region.call("sphere_to_scene", float(p[0]), float(p[1]))
			var loc3 := xf_inv * Vector3(sc.x, 0.0, sc.y)
			if absf(loc3.x) <= half + 400.0 and loc3.z >= c1 - half - 400.0 and loc3.z <= c1 + half + 400.0:
				var pair := [snappedf(loc3.x, 0.1), snappedf(loc3.z, 0.1)]
				if rid == "xd.river.17":
					riv17_loc.append(pair)
				else:
					riv19_loc.append(pair)

	var f := FileAccess.open(OUT_DIR + "/kirstabal-city-ground.bin", FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(bin_buf)
	f.close()

	var pin_loc := xf_inv * Vector3(pin_sc.x, 0.0, pin_sc.y)
	var meta := {
		"slug": "kirstabal",
		"id": "sl758m2396",
		"origin_sphere": [snappedf(org_sp.x, 0.1), snappedf(org_sp.y, 0.1)],
		"pin_sphere": [KS_PIN_SPHERE.x, KS_PIN_SPHERE.y],
		"pin_local": [snappedf(pin_loc.x, 0.1), snappedf(pin_loc.z, 0.1)],
		"rot_rad": KS_ROT_RAD,
		"datum_m": LAKE_QIBLAI_Y,
		"nx": gn,
		"nz": gn,
		"x0": c0 - half,
		"z0": c1 - half,
		"step": step,
		"half": half,
		"c0": c0,
		"c1": c1,
		"u_shift": best_u_shift,
		"v_shore": best_v_shore,
		"sq_min_m": snappedf(sq_min, 0.01),
		"sq_max_m": snappedf(sq_max, 0.01),
		"sq_span_m": snappedf(sq_max - sq_min, 0.01),
		"sq_wet_samples": sq_wet,
		"sq_riv_samples": sq_riv,
		"river17_local": riv17_loc,
		"river19_local": riv19_loc,
	}
	var jf := FileAccess.open(OUT_DIR + "/kirstabal-city-ground.json", FileAccess.WRITE)
	jf.store_string(JSON.stringify(meta, "  ") + "\n")
	jf.close()
	print("KIRSTABAL: origin_sphere=%s u_shift=%.0f v_shore=%.0f sq=[%.1f..%.1f] span=%.1f wet=%d riv=%d r17=%d r19=%d" % [
		str(meta["origin_sphere"]), best_u_shift, best_v_shore, sq_min, sq_max, sq_max - sq_min, sq_wet, sq_riv, riv17_loc.size(), riv19_loc.size()])
	return true


func _sample_landing(region: RefCounted) -> bool:
	var org_sc: Vector2 = region.call("sphere_to_scene", LD_ORIGIN_SPHERE.x, LD_ORIGIN_SPHERE.y)
	var old_pin_sc: Vector2 = region.call("sphere_to_scene", LD_OLD_PIN_SPHERE.x, LD_OLD_PIN_SPHERE.y)
	var basis := Basis(Vector3.UP, LD_ROT_RAD)
	var xf := Transform3D(basis, Vector3(org_sc.x, 0.0, org_sc.y))
	var xf_inv := xf.affine_inverse()

	# 451 x 451 height grid, step=4.0, half=900.0, c0=-150.0, c1=-60.0 -> x in [-1050,+750], z in [-960,+840]
	var half := 900.0
	var c0 := -150.0
	var c1 := -60.0
	var step := 4.0
	var gn := int(round(2.0 * half / step)) + 1
	var bin_buf := PackedByteArray()
	bin_buf.resize(gn * gn * 2)
	var h_min := INF
	var h_max := -INF
	for j in range(gn):
		var lz := c1 - half + float(j) * step
		for i in range(gn):
			var lx := c0 - half + float(i) * step
			var wp := xf * Vector3(lx, 0.0, lz)
			var hy := float(region.call("height_at", wp.x, wp.z))
			h_min = minf(h_min, hy)
			h_max = maxf(h_max, hy)
			var q := clampi(int(round((hy - LAKE_QIBLAI_Y) * 10.0)), -32767, 32767)
			bin_buf.encode_s16((j * gn + i) * 2, q)

	# 8 m wet/river mask (0=dry, 1=lake, 2=river)
	var mstep := 8.0
	var mn := int(round(2.0 * half / mstep)) + 1
	var mask_buf := PackedByteArray()
	mask_buf.resize(mn * mn)
	var n_lake := 0
	var n_riv := 0
	for j in range(mn):
		var lz := c1 - half + float(j) * mstep
		for i in range(mn):
			var lx := c0 - half + float(i) * mstep
			var wp := xf * Vector3(lx, 0.0, lz)
			var fl := _is_wet_or_river(region, wp.x, wp.z, 12.0)
			mask_buf[j * mn + i] = fl
			if fl == 1:
				n_lake += 1
			elif fl == 2:
				n_riv += 1

	# Collect xd.river.16 and xd.river.0 local polylines
	var idx: Dictionary = region.get("idx")
	var riv16_loc: Array = []
	var riv0_loc: Array = []
	for r_v: Variant in (idx.get("rivers", []) as Array):
		var r: Dictionary = r_v
		var rid := str(r.get("id", ""))
		if rid != "xd.river.16" and rid != "xd.river.0":
			continue
		for p_v: Variant in (r.get("pts", []) as Array):
			var p: Array = p_v
			var sc: Vector2 = region.call("sphere_to_scene", float(p[0]), float(p[1]))
			var loc3 := xf_inv * Vector3(sc.x, 0.0, sc.y)
			if loc3.x >= c0 - half - 300.0 and loc3.x <= c0 + half + 300.0 and loc3.z >= c1 - half - 300.0 and loc3.z <= c1 + half + 300.0:
				var pair := [snappedf(loc3.x, 0.1), snappedf(loc3.z, 0.1)]
				if rid == "xd.river.16":
					riv16_loc.append(pair)
				else:
					riv0_loc.append(pair)

	# Transform Qiblai's outer wall box corners into Landing local frame
	var qb_poly: Array = []
	for corner: Vector2 in [
		Vector2(QB_WALL_MIN.x, QB_WALL_MIN.y),
		Vector2(QB_WALL_MAX.x, QB_WALL_MIN.y),
		Vector2(QB_WALL_MAX.x, QB_WALL_MAX.y),
		Vector2(QB_WALL_MIN.x, QB_WALL_MAX.y),
	]:
		var csc: Vector2 = region.call("sphere_to_scene", corner.x, corner.y)
		var cl := xf_inv * Vector3(csc.x, 0.0, csc.y)
		qb_poly.append([snappedf(cl.x, 0.1), snappedf(cl.z, 0.1)])

	var f := FileAccess.open(OUT_DIR + "/landing-city-ground.bin", FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(bin_buf)
	f.close()
	var mf := FileAccess.open(OUT_DIR + "/landing-city-mask.bin", FileAccess.WRITE)
	if mf == null:
		return false
	mf.store_buffer(mask_buf)
	mf.close()

	var pin_loc := xf_inv * Vector3(old_pin_sc.x, 0.0, old_pin_sc.y)
	var meta := {
		"slug": "landing",
		"id": "slanding001",
		"origin_sphere": [LD_ORIGIN_SPHERE.x, LD_ORIGIN_SPHERE.y],
		"old_pin_sphere": [LD_OLD_PIN_SPHERE.x, LD_OLD_PIN_SPHERE.y],
		"pin_local": [snappedf(pin_loc.x, 0.1), snappedf(pin_loc.z, 0.1)],
		"rot_rad": LD_ROT_RAD,
		"datum_m": LAKE_QIBLAI_Y,
		"nx": gn,
		"nz": gn,
		"x0": c0 - half,
		"z0": c1 - half,
		"step": step,
		"half": half,
		"c0": c0,
		"c1": c1,
		"mask_bin": "landing-city-mask.bin",
		"mask_nx": mn,
		"mask_nz": mn,
		"mask_step": mstep,
		"lake_cells_8m": n_lake,
		"river_cells_8m": n_riv,
		"h_min_m": snappedf(h_min, 0.01),
		"h_max_m": snappedf(h_max, 0.01),
		"river16_local": riv16_loc,
		"river0_local": riv0_loc,
		"qiblai_wall_local": qb_poly,
		"qiblai_wall_sphere_box": [QB_WALL_MIN.x, QB_WALL_MIN.y, QB_WALL_MAX.x, QB_WALL_MAX.y],
	}
	var jf := FileAccess.open(OUT_DIR + "/landing-city-ground.json", FileAccess.WRITE)
	jf.store_string(JSON.stringify(meta, "  ") + "\n")
	jf.close()
	print("LANDING: origin_sphere=%s h=[%.1f..%.1f] lake8m=%d riv8m=%d r16=%d r0=%d qb_poly=%s" % [
		str(meta["origin_sphere"]), h_min, h_max, n_lake, n_riv, riv16_loc.size(), riv0_loc.size(), str(qb_poly)])
	return true
