extends RefCounted
## The lake towns' plinths, stepped contour terraces, and stone terrace stairs (2026-12-08..09).
## A lake town packed onto the drawn world's steep shore (settlements/xanadu-lake layout.own: Weaver first) stands each house above
## its downhill slope:
##   - Atitlan houses (L.has("base")) step down in their own walls and take only a flush stone skirt below `base`.
##   - Regular houses and inline works in a terrace run (L.has("terrace"), 89zq xlTerraceLots) join into one continuous stepped
##     battered stone retaining wall per row: each house stands on its own terrace bay, wide gaps are bridged by >= 5.5 m stepped
##     terrace plots kept proud of the front slope, adjacent stepped bays are joined along the front terrace walkway by dressed
##     flagstone inter-bay steps, and elevated runs carry battered-wall-hugging stone access flights down to the street/hillside.
##   - Solo regular houses, works, and civic landmarks take a stepped battered stone terrace with flagstone coping, downhill ledge,
##     and a wall-hugging stone access flight wherever the terrace deck stands above surrounding ground.
##   build(lots, h, mat, deck_mat = null, ways = []) -> {mesh, body, n, max_drop, stairs, walk}

const PAD := 0.35            # uphill / base support margin round a house (m)
const FRONT_PAD := 1.45      # walkable downhill terrace deck in front of regular houses & landmarks (m)
const SIDE_PAD := 0.55       # outer end ledge of a terrace run or solo plinth (m)
const SEAM_CLEAR := 0.25     # clearance outside a lower house's wall before a higher terrace step rises (m)
const GAP_MIN_LEN := 5.0     # minimum along-row gap before splitting into intermediate terrace plots (m)
const GAP_MIN_PLOT_W := 5.5  # minimum width of each intermediate terrace plot so inter-bay steps always fit cleanly (m)
const GAP_STEP_W := 8.5      # target width of intermediate terrace plots across an along-row gap (m)
const GAP_STEP_DY := 3.8     # target vertical rise per intermediate terrace plot (m)
const GAP_DEPTH := 7.0       # max depth into the hillside of an intermediate open terrace plot (m)
const GAP_MIN_WALL := 1.15   # minimum front wall reveal above terrain on intermediate gap plots (m)
const SINK := 0.65           # buried footing depth under the lowest ground sample (m)
const MIN_DROP := 0.25       # a drop under this needs no plinth
const SAMPLES := 4           # edge sampled SAMPLES + 1 points a side
const STRIPS := 3            # depth strips stepping down the slope so buried uphill halves never poke out
const BATTER := 0.055        # retaining wall faces lean in by this share of their height
const COPE_H := 0.16         # dressed stone coping thickness at the terrace rim (m)
const COPE_OUT := 0.09       # coping overhang proud of the wall top (m)

const EXT_STAIR_W := 1.18    # clear tread width of exterior wall-hugging stone access stairs (m)
const IB_STAIR_W := 1.18     # tread width of inter-bay connecting steps inside FRONT_PAD (m)
const WALK_IN := 0.62        # walker centreline inset from terrace front rim F_pts (m)
const LAND_LEN := 1.35       # top stone landing length on exterior wall-hugging stairs (m)
const RISER_MAX := 0.21      # maximum visual stone step riser height (m; <= 0.35 m rule)
const STAIR_GRADE := 0.74    # target stair slope rise/run (~36.5 deg, well under esper.gd's 54 deg)
const GRADE_TOL := 0.34      # height difference walkable directly from ground without a stair (m)


## the lowest ground under a footprint of w x d turned by ry about (x, z), PAD round
static func ground_min(h: Callable, x: float, z: float, w: float, d: float, ry: float) -> float:
	var c := cos(ry)
	var s := sin(ry)
	var hw := w * 0.5 + PAD
	var hd := d * 0.5 + PAD
	var lo := INF
	for i in range(SAMPLES + 1):
		for j in range(SAMPLES + 1):
			var lx := -hw + 2.0 * hw * float(i) / SAMPLES
			var lz := -hd + 2.0 * hd * float(j) / SAMPLES
			lo = minf(lo, float(h.call(x + lx * c + lz * s, z - lx * s + lz * c)))
	return lo


static func build(lots: Array, h: Callable, mat: Material, deck_mat: Material = null, ways: Array = []) -> Dictionary:
	var dmat: Material = deck_mat if deck_mat != null else mat
	var st_wall := SurfaceTool.new()
	st_wall.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_wall.set_material(mat)
	var st_deck := SurfaceTool.new()
	st_deck.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_deck.set_material(dmat)
	var has_wall := false
	var has_deck := false

	var body := StaticBody3D.new()
	body.name = "PlinthColliders"
	var n := 0
	var n_stairs := 0
	var max_drop := 0.0
	var walk_meta := {"access_routes": [], "run_walks": [], "house_routes": []}
	var guard := _make_site_guard(lots, ways)

	var runs := {}
	var solos: Array = []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("water", false)) or bool(L.get("ruin", false)) or bool(L.get("bridge", false)) or bool(L.get("gate", false)) or bool(L.get("garden", false)) or bool(L.get("walk_through", false)) or bool(L.get("hollow_cave", false)):
			continue
		if L.has("terrace") and not L.has("base"):
			var tid := str(L["terrace"])
			if not runs.has(tid):
				runs[tid] = []
			(runs[tid] as Array).append(L)
		else:
			solos.append(L)

	# 1. Build continuous shared-joint stepped terrace runs (with intermediate gap plots, inter-bay steps & wall-hugging access stairs)
	var run_ids := runs.keys()
	run_ids.sort_custom(func(a: Variant, b: Variant) -> bool:
		var sa := str(a); var sb := str(b)
		if sa.begins_with("t") and sb.begins_with("t") and sa.substr(1).is_valid_int() and sb.substr(1).is_valid_int():
			return int(sa.substr(1)) < int(sb.substr(1))
		return sa < sb)
	for tid_v: Variant in run_ids:
		var tid := str(tid_v)
		var rlist: Array = runs[tid_v]
		if rlist.size() < 2:
			solos.append_array(rlist)
			continue
		rlist.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a.get("tord", 0)) < int(b.get("tord", 0)))
		var sub_runs := _split_obstructed_run(rlist, guard)
		for sr_i in range(sub_runs.size()):
			var sr: Array = sub_runs[sr_i]
			if sr.size() < 2:
				solos.append_array(sr)
				continue
			var stid := tid if sub_runs.size() == 1 else ("%s_%d" % [tid, sr_i])
			var res := _build_terrace_run(stid, sr, h, st_wall, st_deck, body, guard, walk_meta)
			if int(res["n"]) > 0 or int(res["stairs"]) > 0:
				has_wall = true
				has_deck = true
				n += int(res["n"])
				n_stairs += int(res["stairs"])
				max_drop = maxf(max_drop, float(res["max_drop"]))

	# 2. Build solo plinths (Atitlan flush skirts, market stall bases, solo regular houses, works, civic landmarks)
	for L_v: Variant in solos:
		var L: Dictionary = L_v
		var x := float(L["x"])
		var z := float(L["z"])
		var is_atl := L.has("base")
		var is_stall := str(L.get("kind", "")) == "stall"
		var y := float(L.get("base", L["y"]))
		var w := float(L["w"])
		var d := float(L["d"])
		var ry := float(L.get("pry", L.get("ry", 0.0))) if not is_atl else float(L.get("ry", 0.0))
		if (not is_atl) and (not L.has("pry")):
			var vf := Vector2(sin(ry), cos(ry))
			if float(h.call(x + vf.x * d * 0.5, z + vf.y * d * 0.5)) > float(h.call(x - vf.x * d * 0.5, z - vf.y * d * 0.5)):
				ry += PI
		var u := Vector2(cos(ry), -sin(ry))
		var v := Vector2(sin(ry), cos(ry))
		var c := Vector2(x, z)
		var g := ground_min(h, x, z, w, d, ry)
		var drop := y - g
		var built_house_stair := false
		if is_atl and str(L.get("kind", "")) == "house":
			var key_s := str(L.get("key", ""))
			var is_atl_kit := key_s.begins_with("xa_atl_")
			var form_s := str(L.get("form", "flat"))
			if not (is_atl_kit and form_s == "cellar"):
				var entry_y := float(L["y"]) if ((not is_atl_kit) and form_s in ["flat", "cellar"]) else y
				var hs := _ensure_house_door_stair(L, c, u, v, w, d, entry_y, is_atl_kit, h, st_wall, st_deck, body, guard, walk_meta)
				if hs > 0:
					built_house_stair = true
					has_wall = true
					has_deck = true
					n_stairs += hs
					max_drop = maxf(max_drop, entry_y - g)
		if drop < MIN_DROP:
			if built_house_stair:
				n += 1
			continue
		var top := y - 0.04
		var spad := 0.0 if is_atl else (0.20 if is_stall else SIDE_PAD)
		var fpad := 0.0 if is_atl else (0.25 if is_stall else _front_pad_for(guard, str(L.get("id", "")), c, u, v, w * 0.5, d * 0.5, y))
		var bpad := 0.0 if is_atl else (0.20 if is_stall else PAD)
		var b0 := c - u * (w * 0.5 + spad) - v * (d * 0.5 + bpad)
		var b1 := c + u * (w * 0.5 + spad) - v * (d * 0.5 + bpad)
		var f1 := c + u * (w * 0.5 + spad) + v * (d * 0.5 + fpad)
		var f0 := c - u * (w * 0.5 + spad) + v * (d * 0.5 + fpad)
		var batter := 0.0 if is_atl else BATTER
		var drew := _emit_stepped_bay(st_wall, st_deck if not is_atl else st_wall, body, h, y, top, b0, b1, f1, f0, v, batter, true, true, not is_atl)
		if drew:
			has_wall = true
			if not is_atl:
				has_deck = true
			n += 1
			max_drop = maxf(max_drop, drop)
			if (not is_atl) and (not is_stall) and drop >= 0.45:
				var sid := "solo " + str(L.get("id", L.get("key", "lot")))
				var is_civic_or_work := str(L.get("kind", "")) in ["civic", "work"]
				n_stairs += _ensure_bay_access(sid, f0, f1, v, top, 0.0, 0.0, true, true, is_civic_or_work, h, st_wall, st_deck, body, guard, walk_meta)

	if n == 0 or (not has_wall and not has_deck):
		body.free()
		return {"mesh": null, "body": null, "n": 0, "max_drop": 0.0, "stairs": 0, "walk": walk_meta}

	var arr_mesh := ArrayMesh.new()
	if has_wall:
		st_wall.generate_tangents()
		st_wall.commit(arr_mesh)
	if has_deck:
		st_deck.generate_tangents()
		st_deck.commit(arr_mesh)
	var mi := MeshInstance3D.new()
	mi.name = "Plinths"
	mi.mesh = arr_mesh
	return {"mesh": mi, "body": body, "n": n, "max_drop": max_drop, "stairs": n_stairs, "walk": walk_meta}


const GUARD_CELL := 32.0

## Precompute building TownCollider OBBs (0.9*w x 0.9*d) and street segments in 32 m spatial hash grids so large cities (2,400+ lots) build in < 2 s
static func _make_site_guard(lots: Array, ways: Array) -> Dictionary:
	var obbs: Array = []
	var obb_grid := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("water", false)) or bool(L.get("ruin", false)) or bool(L.get("bridge", false)) or bool(L.get("gate", false)) or str(L.get("kind", "")) == "stall":
			continue
		var ry := float(L.get("ry", 0.0))
		var c := Vector2(float(L["x"]), float(L["z"]))
		var hw := float(L["w"]) * 0.45
		var hd := float(L["d"]) * 0.45
		var r_ext := hypot_v2(hw, hd) + 3.0
		var idx := obbs.size()
		obbs.append({
			"id": str(L.get("id", "")),
			"c": c,
			"u": Vector2(cos(ry), -sin(ry)),
			"v": Vector2(sin(ry), cos(ry)),
			"hw": hw,
			"hd": hd,
			"y0": float(L.get("base", L["y"])),
			"y1": float(L["y"]) + float(L.get("h", 8.0)),
		})
		var ix0 := floori((c.x - r_ext) / GUARD_CELL)
		var ix1 := floori((c.x + r_ext) / GUARD_CELL)
		var iz0 := floori((c.y - r_ext) / GUARD_CELL)
		var iz1 := floori((c.y + r_ext) / GUARD_CELL)
		for gx in range(ix0, ix1 + 1):
			for gz in range(iz0, iz1 + 1):
				var cell_k := Vector2i(gx, gz)
				if not obb_grid.has(cell_k):
					obb_grid[cell_k] = []
				(obb_grid[cell_k] as Array).append(idx)

	var segs: Array = []
	var way_grid := {}
	var w_pad := 28.0
	for w_v: Variant in ways:
		var w: Dictionary = w_v
		var pts: Array = w.get("pts", [])
		for k in range(1, pts.size()):
			var a := pts[k - 1] as Array
			var b := pts[k] as Array
			var pa := Vector2(float(a[0]), float(a[1]))
			var pb := Vector2(float(b[0]), float(b[1]))
			var s_idx := segs.size()
			segs.append([pa, pb])
			var wx0 := floori((minf(pa.x, pb.x) - w_pad) / GUARD_CELL)
			var wx1 := floori((maxf(pa.x, pb.x) + w_pad) / GUARD_CELL)
			var wz0 := floori((minf(pa.y, pb.y) - w_pad) / GUARD_CELL)
			var wz1 := floori((maxf(pa.y, pb.y) + w_pad) / GUARD_CELL)
			for gx in range(wx0, wx1 + 1):
				for gz in range(wz0, wz1 + 1):
					var cell_k := Vector2i(gx, gz)
					if not way_grid.has(cell_k):
						way_grid[cell_k] = []
					(way_grid[cell_k] as Array).append(s_idx)
	return {"obbs": obbs, "obb_grid": obb_grid, "ways": segs, "way_grid": way_grid}


static func hypot_v2(a: float, b: float) -> float:
	return sqrt(a * a + b * b)


static func _hits_building(guard: Dictionary, p: Vector2, margin: float = 0.48, y_at: float = INF, ignore_id: String = "") -> bool:
	var cell_k := Vector2i(floori(p.x / GUARD_CELL), floori(p.y / GUARD_CELL))
	var ogrid: Dictionary = guard.get("obb_grid", {})
	if not ogrid.has(cell_k):
		return false
	var obbs: Array = guard["obbs"]
	for idx_v: Variant in (ogrid[cell_k] as Array):
		var O: Dictionary = obbs[int(idx_v)]
		if ignore_id != "" and str(O["id"]) == ignore_id:
			continue
		if y_at != INF and (y_at >= float(O["y1"]) - 0.10 or y_at + 2.20 <= float(O["y0"])):
			continue
		var d := p - (O["c"] as Vector2)
		if absf(d.dot(O["u"] as Vector2)) < float(O["hw"]) + margin and absf(d.dot(O["v"] as Vector2)) < float(O["hd"]) + margin:
			return true
	return false


## Trim FRONT_PAD where a lower-row building stands directly against this house's downhill front so coping/decks never poke into its roof/wall
static func _front_pad_for(guard: Dictionary, lot_id: String, c: Vector2, u: Vector2, v: Vector2, hw: float, hd: float, lot_y: float) -> float:
	var fpad := FRONT_PAD
	for su: float in [-0.8, -0.4, 0.0, 0.4, 0.8]:
		var base_p := c + u * (hw * su) + v * hd
		var d_out := 0.16
		while d_out <= fpad + 0.01:
			if _hits_building(guard, base_p + v * d_out, 0.56, lot_y, lot_id):
				fpad = minf(fpad, maxf(0.22, d_out))
				break
			d_out += 0.10
	return fpad


## Pick the cleanest walker inset inside F_pts (default WALK_IN = 0.62 m, adjusting into the clear alley when FRONT_PAD was trimmed)
static func _walk_inset(guard: Dictionary, f_pt: Vector2, in_dir: Vector2, y_here: float) -> float:
	if not _hits_building(guard, f_pt + in_dir * WALK_IN, 0.44, y_here):
		return WALK_IN
	for cand: float in [0.45, 0.30, 0.16, 0.78, 0.05]:
		if not _hits_building(guard, f_pt + in_dir * cand, 0.42, y_here):
			return cand
	return 0.20


static func _min_way_dist(guard: Dictionary, p: Vector2) -> float:
	var best := 999.0
	var cell_k := Vector2i(floori(p.x / GUARD_CELL), floori(p.y / GUARD_CELL))
	var wgrid: Dictionary = guard.get("way_grid", {})
	var segs: Array = guard["ways"]
	if wgrid.has(cell_k):
		for idx_v: Variant in (wgrid[cell_k] as Array):
			var S: Array = segs[int(idx_v)]
			var q := Geometry2D.get_closest_point_to_segment(p, S[0] as Vector2, S[1] as Vector2)
			best = minf(best, p.distance_to(q))
		return best
	for S_v: Variant in segs:
		var S: Array = S_v
		var q := Geometry2D.get_closest_point_to_segment(p, S[0] as Vector2, S[1] as Vector2)
		best = minf(best, p.distance_to(q))
	return best


## Split a terrace run across any wide gap where a third building stands across the front terrace walkway corridor
static func _split_obstructed_run(rlist: Array, guard: Dictionary) -> Array:
	var out: Array = []
	var cur: Array = [rlist[0]]
	for i in range(rlist.size() - 1):
		var A: Dictionary = rlist[i]
		var B: Dictionary = rlist[i + 1]
		var rya := float(A.get("pry", A.get("ry", 0.0)))
		var ryb := float(B.get("pry", B.get("ry", 0.0)))
		var ua := Vector2(cos(rya), -sin(rya)); var va := Vector2(sin(rya), cos(rya))
		var ub := Vector2(cos(ryb), -sin(ryb)); var vb := Vector2(sin(ryb), cos(ryb))
		var ra := Vector2(float(A["x"]), float(A["z"])) + ua * (float(A["w"]) * 0.5)
		var lb := Vector2(float(B["x"]), float(B["z"])) - ub * (float(B["w"]) * 0.5)
		var fa := ra + va * (float(A["d"]) * 0.5 + 0.85)
		var fb := lb + vb * (float(B["d"]) * 0.5 + 0.85)
		var id_a := str(A.get("id", ""))
		var id_b := str(B.get("id", ""))
		var blocked := false
		if fa.distance_to(fb) > 2.0:
			for kt in range(1, 12):
				var p := fa.lerp(fb, float(kt) / 12.0)
				for O_v: Variant in (guard["obbs"] as Array):
					var O: Dictionary = O_v
					var oid := str(O["id"])
					if oid == id_a or oid == id_b:
						continue
					var d := p - (O["c"] as Vector2)
					if absf(d.dot(O["u"] as Vector2)) < float(O["hw"]) + 0.50 and absf(d.dot(O["v"] as Vector2)) < float(O["hd"]) + 0.50:
						blocked = true
						break
				if blocked:
					break
		if blocked:
			out.append(cur)
			cur = [B]
		else:
			cur.append(B)
	out.append(cur)
	return out


## Helper: build a joint segment (B, F) at position `mk` along cross-row axis `vk` covering the given front/back points
static func _joint_bf(mk: Vector2, vk: Vector2, front_pts: Array, back_pts: Array) -> Array[Vector2]:
	var pf := -INF
	for p_v: Variant in front_pts:
		pf = maxf(pf, ((p_v as Vector2) - mk).dot(vk))
	var pb := INF
	for p_v: Variant in back_pts:
		pb = minf(pb, ((p_v as Vector2) - mk).dot(vk))
	return [mk + vk * pb, mk + vk * pf]


## Build one ordered terrace run [L_0 .. L_{m-1}] as a continuous ribbon of house bays + intermediate stepped gap bays,
## joined along the front terrace deck by inter-bay stone steps and served from ground by wall-hugging stone access flights.
static func _build_terrace_run(tid: String, rlist: Array, h: Callable, st_wall: SurfaceTool, st_deck: SurfaceTool,
		body: StaticBody3D, guard: Dictionary, walk_meta: Dictionary) -> Dictionary:
	var m := rlist.size()
	var U: Array[Vector2] = []
	var V: Array[Vector2] = []
	var C: Array[Vector2] = []
	var FP: Array[float] = []
	for i in range(m):
		var L: Dictionary = rlist[i]
		var ry := float(L.get("pry", L.get("ry", 0.0)))
		var ui := Vector2(cos(ry), -sin(ry))
		var vi := Vector2(sin(ry), cos(ry))
		var ci := Vector2(float(L["x"]), float(L["z"]))
		U.append(ui)
		V.append(vi)
		C.append(ci)
		FP.append(_front_pad_for(guard, str(L.get("id", "")), ci, ui, vi, float(L["w"]) * 0.5, float(L["d"]) * 0.5, float(L["y"])))

	var joints: Array = []
	var bays: Array = []

	var L0: Dictionary = rlist[0]
	var hw0 := float(L0["w"]) * 0.5 + SIDE_PAD
	var hd0 := float(L0["d"]) * 0.5
	joints.append([
		C[0] - U[0] * hw0 - V[0] * (hd0 + PAD),
		C[0] - U[0] * hw0 + V[0] * (hd0 + FP[0]),
	])

	for i in range(m):
		var A: Dictionary = rlist[i]
		var wa := float(A["w"]) * 0.5
		var da := float(A["d"]) * 0.5
		var ya := float(A["y"])

		if i == m - 1:
			var hwm := wa + SIDE_PAD
			joints.append([
				C[i] + U[i] * hwm - V[i] * (da + PAD),
				C[i] + U[i] * hwm + V[i] * (da + FP[i]),
			])
			bays.append({"y": ya, "v": V[i], "is_house": true, "house_i": i})
			break

		var B: Dictionary = rlist[i + 1]
		var wb := float(B["w"]) * 0.5
		var db := float(B["d"]) * 0.5
		var yb := float(B["y"])
		var vk := (V[i] + V[i + 1]).normalized()
		if vk.length_squared() < 0.25:
			vk = V[i]
		var uk := (U[i] + U[i + 1]).normalized()
		if uk.length_squared() < 0.25:
			uk = U[i]

		var ra := C[i] + U[i] * (wa + SEAM_CLEAR)
		var lb := C[i + 1] - U[i + 1] * (wb + SEAM_CLEAR)
		var rfa := ra + V[i] * (da + FP[i])
		var rba := ra - V[i] * (da + PAD)
		var lfb := lb + V[i + 1] * (db + FP[i + 1])
		var lbb := lb - V[i + 1] * (db + PAD)
		var gap_len := (lb - ra).dot(uk)

		if gap_len < GAP_MIN_LEN:
			var mk := lb if ya >= yb else ra
			joints.append(_joint_bf(mk, vk, [rfa, lfb], [rba, lbb]))
			bays.append({"y": ya, "v": V[i], "is_house": true, "house_i": i})
		else:
			var j_ra := _joint_bf(ra, vk, [rfa], [rba])
			var j_lb := _joint_bf(lb, vk, [lfb], [lbb])
			joints.append(j_ra)
			bays.append({"y": ya, "v": V[i], "is_house": true, "house_i": i})

			var f_ra := j_ra[1] as Vector2
			var f_lb := j_lb[1] as Vector2
			var b_ra_g := f_ra - vk * minf((f_ra - (j_ra[0] as Vector2)).length(), GAP_DEPTH + FRONT_PAD)
			var b_lb_g := f_lb - vk * minf((f_lb - (j_lb[0] as Vector2)).length(), GAP_DEPTH + FRONT_PAD)
			var max_by_w := maxi(1, int(floor(gap_len / GAP_MIN_PLOT_W)))
			var want_steps := int(ceil(maxf(gap_len / GAP_STEP_W, absf(yb - ya) / GAP_STEP_DY)))
			var n_steps := clampi(want_steps, 1, mini(3, max_by_w))
			for s in range(n_steps):
				var t0 := float(s) / float(n_steps)
				var t1 := float(s + 1) / float(n_steps)
				var b_l := b_ra_g.lerp(b_lb_g, t0)
				var f_l := f_ra.lerp(f_lb, t0)
				var b_r := b_ra_g.lerp(b_lb_g, t1)
				var f_r := f_ra.lerp(f_lb, t1)
				joints.append([j_lb[0] if s == n_steps - 1 else b_r, f_r])

				var y_lin := lerpf(ya, yb, float(s + 1) / float(n_steps + 1))
				var g_front := _ground_max_front(h, b_l, b_r, f_r, f_l)
				var y_hi := maxf(ya, yb)
				var y_lo := minf(ya, yb)
				var y_step := clampf(maxf(y_lin, g_front + GAP_MIN_WALL), y_lo, maxf(y_hi, g_front + GAP_MIN_WALL))
				bays.append({"y": y_step, "v": vk, "is_house": false, "b0": b_l, "b1": b_r})

	var nb := bays.size()
	var B_pts: Array[Vector2] = []
	var F_pts: Array[Vector2] = []
	for k in range(nb + 1):
		B_pts.append(joints[k][0] as Vector2)
		F_pts.append(joints[k][1] as Vector2)

	var nf: Array[Vector2] = []
	var in_dirs: Array[Vector2] = []
	var seg_lens: Array[float] = []
	var tops := PackedFloat32Array()
	tops.resize(nb)
	for i in range(nb):
		var seg := F_pts[i + 1] - F_pts[i]
		seg_lens.append(seg.length())
		var n2 := Vector2(-seg.y, seg.x).normalized()
		var vd: Vector2 = bays[i]["v"]
		if n2.length_squared() < 0.25:
			n2 = vd
		elif n2.dot(vd) < 0.0:
			n2 = -n2
		nf.append(n2)
		in_dirs.append(-n2)
		tops[i] = float(bays[i]["y"]) - 0.04

	var miters: Array[Vector2] = []
	for k in range(nb + 1):
		if k == 0:
			var e0 := (F_pts[0] - B_pts[0]).normalized()
			var s0 := Vector2(e0.y, -e0.x)
			if s0.dot(-U[0]) < 0.0:
				s0 = -s0
			miters.append(nf[0] + s0)
		elif k == nb:
			var em := (F_pts[nb] - B_pts[nb]).normalized()
			var sm := Vector2(em.y, -em.x)
			if sm.dot(U[m - 1]) < 0.0:
				sm = -sm
			miters.append(nf[nb - 1] + sm)
		else:
			var mt := (nf[k - 1] + nf[k]).normalized()
			if mt.length_squared() < 0.25:
				mt = nf[k]
			var d := maxf(0.65, mt.dot(nf[k]))
			miters.append(mt / d)

	var n := 0
	var n_stairs := 0
	var max_drop := 0.0
	for i in range(nb):
		var B_info: Dictionary = bays[i]
		var y := float(B_info["y"])
		var top := tops[i]
		var bi0: Vector2 = B_info.get("b0", B_pts[i])
		var bi1: Vector2 = B_info.get("b1", B_pts[i + 1])
		var g := _ground_min_quad(h, bi0, bi1, F_pts[i + 1], F_pts[i])
		var drop := y - g
		if drop < MIN_DROP:
			continue
		var drew := _emit_run_bay(st_wall, st_deck, body, h, y, top, bi0, bi1, F_pts[i + 1], F_pts[i], B_info["v"] as Vector2, miters[i], miters[i + 1], i == 0, i == nb - 1)
		if drew:
			if bool(B_info["is_house"]):
				n += 1
			max_drop = maxf(max_drop, drop)

	# 2. Emit inter-bay connecting stone steps along the front terrace strip wherever adjacent bays step by > GRADE_TOL
	var left_used := PackedFloat32Array(); left_used.resize(nb); left_used.fill(0.0)
	var right_used := PackedFloat32Array(); right_used.resize(nb); right_used.fill(0.0)
	var joint_wps: Array = []
	joint_wps.resize(nb)
	for k in range(1, nb):
		var in_j := (in_dirs[k - 1] + in_dirs[k]).normalized()
		if in_j.length_squared() < 0.25:
			in_j = in_dirs[k]
		var p_j := F_pts[k] + in_j * WALK_IN
		var g_j := float(h.call(p_j.x, p_j.y))
		var y_L := maxf(tops[k - 1], g_j)
		var y_R := maxf(tops[k], g_j)
		if absf(y_R - y_L) <= GRADE_TOL:
			joint_wps[k] = [Vector3(p_j.x, maxf(y_L, y_R), p_j.y)]
			continue
		var lo_idx := (k - 1) if y_R > y_L else k
		var hi_idx := k if y_R > y_L else (k - 1)
		var y_hi := maxf(y_L, y_R)
		var both_hi := (lo_idx > 0 and tops[lo_idx - 1] > tops[lo_idx] + GRADE_TOL) and (lo_idx + 1 < nb and tops[lo_idx + 1] > tops[lo_idx] + GRADE_TOL)
		var f_seam := F_pts[k]
		var f_far := F_pts[k - 1] if lo_idx == k - 1 else F_pts[k + 1]
		var u_away := (f_far - f_seam).normalized()
		var in_lo := in_dirs[lo_idx]
		var max_run := maxf(0.75, seg_lens[lo_idx] * 0.44 if both_hi else (seg_lens[lo_idx] - 1.25))

		var run_m := max_run
		var p_end_probe := f_seam + u_away * max_run + in_lo * WALK_IN
		var y_foot := maxf(tops[lo_idx], float(h.call(p_end_probe.x, p_end_probe.y)))
		var d_try := 0.45
		while d_try <= max_run + 0.001:
			var p_try := f_seam + u_away * d_try + in_lo * WALK_IN
			var y_lo_at := maxf(tops[lo_idx], float(h.call(p_try.x, p_try.y)))
			if y_hi - STAIR_GRADE * d_try <= y_lo_at:
				run_m = d_try
				y_foot = y_lo_at
				break
			d_try += 0.25

		var rise := y_hi - y_foot
		if rise <= 0.28:
			joint_wps[k] = [Vector3(p_j.x, maxf(y_L, y_R), p_j.y)]
			continue

		var f_hi_far := F_pts[hi_idx + 1] if lo_idx < hi_idx else F_pts[hi_idx]
		var u_into_hi := (f_hi_far - f_seam).normalized()
		_emit_interbay_stair(st_wall, st_deck, body, f_seam, u_away, u_into_hi, in_lo, run_m, y_foot, y_hi, tops[lo_idx])
		n_stairs += 1

		if lo_idx == k - 1:
			right_used[lo_idx] = maxf(right_used[lo_idx], run_m)
		else:
			left_used[lo_idx] = maxf(left_used[lo_idx], run_m)

		var foot_d := minf(seg_lens[lo_idx] - 0.52, run_m + 0.35)
		var f_foot_pt := f_seam + u_away * foot_d
		var p_foot_wp := f_foot_pt + in_lo * _walk_inset(guard, f_foot_pt, in_lo, tops[lo_idx])
		var y_foot_wp := maxf(tops[lo_idx], float(h.call(p_foot_wp.x, p_foot_wp.y)))
		var head_d := minf(seg_lens[hi_idx] * 0.45, 0.52)
		var f_head_pt := f_seam + u_into_hi * head_d
		var p_head_wp := f_head_pt + in_dirs[hi_idx] * _walk_inset(guard, f_head_pt, in_dirs[hi_idx], y_hi)
		var wp_lo := Vector3(p_foot_wp.x, y_foot_wp, p_foot_wp.y)
		var wp_hi := Vector3(p_head_wp.x, y_hi, p_head_wp.y)
		if lo_idx == k - 1:
			joint_wps[k] = [wp_lo, wp_hi]
		else:
			joint_wps[k] = [wp_hi, wp_lo]

	# Record monotonic along-row walkway across all bays 0 .. nb-1, flagging flat deck midpoints for exact deck-Y checks
	var rw_pts: Array = []
	var flat_mask: Array = []
	for i in range(nb):
		var s_a := minf(seg_lens[i] - 0.50, left_used[i] + 0.50)
		var s_b := maxf(s_a, seg_lens[i] - right_used[i] - 0.50)
		var u_seg := (F_pts[i + 1] - F_pts[i]).normalized()
		var f_mid := F_pts[i] + u_seg * ((s_a + s_b) * 0.5)
		var p_flat := f_mid + in_dirs[i] * _walk_inset(guard, f_mid, in_dirs[i], tops[i])
		var y_flat := maxf(tops[i], float(h.call(p_flat.x, p_flat.y)))
		rw_pts.append(Vector3(p_flat.x, y_flat, p_flat.y))
		flat_mask.append(true)
		if i + 1 < nb:
			for jwp_v: Variant in (joint_wps[i + 1] as Array):
				rw_pts.append(jwp_v as Vector3)
				flat_mask.append(false)
	(walk_meta["run_walks"] as Array).append({"id": tid, "waypoints": rw_pts, "flat_mask": flat_mask})

	# 3. Ensure ground-to-terrace physical access for this terrace run (wall-hugging stone flight, or verified at-grade entry)
	n_stairs += _ensure_run_access(tid, bays, F_pts, nf, tops, left_used, right_used, h, st_wall, st_deck, body, guard, walk_meta)
	return {"n": n, "max_drop": max_drop, "stairs": n_stairs}


## Emit dressed flagstone inter-bay steps + smooth sloped ConvexPolygonShape3D ramp inside FRONT_PAD on the lower bay
static func _emit_interbay_stair(st_wall: SurfaceTool, st_deck: SurfaceTool, body: StaticBody3D,
		f_seam: Vector2, u_away: Vector2, u_into_hi: Vector2, in_lo: Vector2,
		run_m: float, y_foot: float, y_hi: float, top_lo: float) -> void:
	var n_st := maxi(2, int(ceil((y_hi - y_foot) / RISER_MAX)))
	var w_in := in_lo * IB_STAIR_W
	var out_hint := -in_lo
	var base_y := minf(top_lo, y_foot) - 0.14
	for s in range(n_st):
		var t0 := float(s) / float(n_st)
		var t1 := float(s + 1) / float(n_st)
		# Step s runs from d1 (farther down) up to d0 (closer to seam), at top height y_s
		var d_near := lerpf(run_m, 0.0, t1)
		var d_far := lerpf(run_m, 0.0, t0)
		var y_s := lerpf(y_foot, y_hi, t1)
		var y_prev := lerpf(y_foot, y_hi, t0)
		var p_nf := f_seam + u_away * d_near
		var p_ff := f_seam + u_away * d_far
		var p_nb := p_nf + w_in
		var p_fb := p_ff + w_in
		var bot_s := minf(base_y, y_prev - 0.18)
		_emit_prism(st_wall, st_deck, p_nb, p_fb, p_ff, p_nf, p_nb, p_fb, p_ff, p_nf, y_s, bot_s, true, true)
		# Riser face dressed in flagstone
		var R0 := Vector3(p_ff.x, y_prev, p_ff.y)
		var R1 := Vector3(p_fb.x, y_prev, p_fb.y)
		var R2 := Vector3(p_fb.x, y_s, p_fb.y)
		var R3 := Vector3(p_ff.x, y_s, p_ff.y)
		_quad(st_deck, R0, R1, R2, R3, Vector3(u_away.x, 0.0, u_away.y))
		# Outer rim nosing
		_quad(st_wall, Vector3(p_nf.x, bot_s, p_nf.y), Vector3(p_ff.x, bot_s, p_ff.y), R3, Vector3(p_nf.x, y_s, p_nf.y),
			Vector3(out_hint.x, 0.0, out_hint.y))

	# Smooth 10-vertex sloped ramp collider: reaches full y_hi right at f_seam AND extends a flat 0.22 m lip into hi_idx (zero vertical step lip!)
	var c_foot_f := f_seam + u_away * run_m
	var c_foot_b := c_foot_f + w_in
	var c_seam_f := f_seam
	var c_seam_b := c_seam_f + w_in
	var c_lip_f := f_seam + u_into_hi * 0.22
	var c_lip_b := c_lip_f + w_in
	var yf_c := y_foot - 0.06
	var bot_f := yf_c - 0.38
	var bot_h := y_hi - 0.38
	var pts := PackedVector3Array([
		Vector3(c_lip_b.x, y_hi, c_lip_b.y),
		Vector3(c_lip_f.x, y_hi, c_lip_f.y),
		Vector3(c_seam_b.x, y_hi, c_seam_b.y),
		Vector3(c_seam_f.x, y_hi, c_seam_f.y),
		Vector3(c_foot_f.x, yf_c, c_foot_f.y),
		Vector3(c_foot_b.x, yf_c, c_foot_b.y),
		Vector3(c_lip_b.x, bot_h, c_lip_b.y),
		Vector3(c_lip_f.x, bot_h, c_lip_f.y),
		Vector3(c_foot_f.x, bot_f, c_foot_f.y),
		Vector3(c_foot_b.x, bot_f, c_foot_b.y),
	])
	var sh := ConvexPolygonShape3D.new()
	sh.points = pts
	var cs := CollisionShape3D.new()
	cs.shape = sh
	body.add_child(cs)


## Ensure ground-to-deck walkability for a terrace run: place a wall-hugging stone stair on its best elevated bay (and a second
## stair on the opposite half of long >= 5-house runs), or record its verified at-grade front entry if the run sits near grade.
static func _ensure_run_access(tid: String, bays: Array, F_pts: Array[Vector2], nf: Array[Vector2], tops: PackedFloat32Array,
		left_used: PackedFloat32Array, right_used: PackedFloat32Array, h: Callable, st_wall: SurfaceTool, st_deck: SurfaceTool,
		body: StaticBody3D, guard: Dictionary, walk_meta: Dictionary) -> int:
	var nb := bays.size()
	var best_stair: Dictionary = {}
	var best_grade: Dictionary = {}

	for i in range(nb):
		if not bool((bays[i] as Dictionary)["is_house"]):
			continue
		var cand_s := _plan_wall_stair(F_pts[i], F_pts[i + 1], nf[i], tops[i], left_used[i], right_used[i], i == 0, i == nb - 1, h, guard)
		if not cand_s.is_empty():
			if best_stair.is_empty() or float(cand_s["score"]) < float(best_stair["score"]):
				cand_s["bay_i"] = i
				best_stair = cand_s
		var cand_g := _plan_grade_entry(F_pts[i], F_pts[i + 1], nf[i], tops[i], left_used[i], right_used[i], h, guard)
		if not cand_g.is_empty():
			if best_grade.is_empty() or float(cand_g["err"]) < float(best_grade["err"]):
				best_grade = cand_g

	var built := 0
	if not best_stair.is_empty():
		_emit_wall_stair(st_wall, st_deck, body, h, best_stair)
		(walk_meta["access_routes"] as Array).append({
			"id": "run " + tid,
			"kind": "stair",
			"top_y": float(best_stair["top"]),
			"waypoints": best_stair["waypoints"],
		})
		built += 1
		# On long terrace runs (nb >= 6 bays), add a second access stair on the far half if elevated there too
		if nb >= 6:
			var first_i := int(best_stair["bay_i"])
			var second_stair: Dictionary = {}
			for j in range(nb):
				if (not bool((bays[j] as Dictionary)["is_house"])) or abs(j - first_i) < 3:
					continue
				var c2 := _plan_wall_stair(F_pts[j], F_pts[j + 1], nf[j], tops[j], left_used[j], right_used[j], j == 0, j == nb - 1, h, guard)
				if not c2.is_empty() and (second_stair.is_empty() or float(c2["score"]) < float(second_stair["score"])):
					second_stair = c2
			if not second_stair.is_empty():
				_emit_wall_stair(st_wall, st_deck, body, h, second_stair)
				built += 1
		return built

	if not best_grade.is_empty():
		(walk_meta["access_routes"] as Array).append({
			"id": "run " + tid,
			"kind": "grade",
			"top_y": float(best_grade["top"]),
			"waypoints": best_grade["waypoints"],
		})
	return 0


static func _ensure_bay_access(label: String, f_left: Vector2, f_right: Vector2, out_n: Vector2, top: float,
		l_used: float, r_used: float, allow_left_ext: bool, allow_right_ext: bool, prefer_stair: bool,
		h: Callable, st_wall: SurfaceTool, st_deck: SurfaceTool, body: StaticBody3D,
		guard: Dictionary, walk_meta: Dictionary) -> int:
	var cand_g := _plan_grade_entry(f_left, f_right, out_n, top, l_used, r_used, h, guard)
	var cand_s := _plan_wall_stair(f_left, f_right, out_n, top, l_used, r_used, allow_left_ext, allow_right_ext, h, guard)
	if (not prefer_stair) and (not cand_g.is_empty()):
		(walk_meta["access_routes"] as Array).append({
			"id": label,
			"kind": "grade",
			"top_y": float(cand_g["top"]),
			"waypoints": cand_g["waypoints"],
		})
		return 0
	if not cand_s.is_empty():
		_emit_wall_stair(st_wall, st_deck, body, h, cand_s)
		(walk_meta["access_routes"] as Array).append({
			"id": label,
			"kind": "stair",
			"top_y": float(cand_s["top"]),
			"waypoints": cand_s["waypoints"],
		})
		return 1
	if not cand_g.is_empty():
		(walk_meta["access_routes"] as Array).append({
			"id": label,
			"kind": "grade",
			"top_y": float(cand_g["top"]),
			"waypoints": cand_g["waypoints"],
		})
	return 0


static func _plan_grade_entry(f_left: Vector2, f_right: Vector2, out_n: Vector2, top: float,
		l_used: float, r_used: float, h: Callable, guard: Dictionary) -> Dictionary:
	var seg := f_right - f_left
	var seg_len := seg.length()
	if seg_len < 1.2:
		return {}
	var u_hat := seg / seg_len
	var in_n := -out_n
	var s_min := minf(seg_len * 0.45, l_used + 0.55)
	var s_max := maxf(s_min + 0.2, seg_len - r_used - 0.55)
	var best := {}
	for frac: float in [0.5, 0.2, 0.8]:
		var s := lerpf(s_min, s_max, frac)
		var f_pt := f_left + u_hat * s
		var p_out := f_pt + out_n * 0.95
		var p_in := f_pt + in_n * WALK_IN
		if _hits_building(guard, p_out, 0.48) or _hits_building(guard, p_in, 0.48):
			continue
		var g_out := float(h.call(p_out.x, p_out.y))
		var g_in := float(h.call(p_in.x, p_in.y))
		var surf_in := maxf(top, g_in)
		var err := absf(surf_in - g_out)
		if err <= GRADE_TOL:
			if best.is_empty() or err < float(best["err"]):
				best = {
					"err": err,
					"top": surf_in,
					"waypoints": [
						Vector3(p_out.x, g_out, p_out.y),
						Vector3(p_in.x, surf_in, p_in.y),
					],
				}
	return best


## Plan a battered-wall-hugging stone flight parallel to f_left..f_right that touches down cleanly onto ground clear of buildings/ways
static func _plan_wall_stair(f_left: Vector2, f_right: Vector2, out_n: Vector2, top: float,
		l_used: float, r_used: float, allow_left_ext: bool, allow_right_ext: bool,
		h: Callable, guard: Dictionary) -> Dictionary:
	var seg := f_right - f_left
	var seg_len := seg.length()
	if seg_len < 2.2:
		return {}
	var u_hat := seg / seg_len
	var in_n := -out_n
	var best := {}

	for dir_s: float in [1.0, -1.0]:
		# Landing sits on the flat unobstructed portion of the bay
		var s_land_end := (seg_len - maxf(0.30, r_used + 0.25)) if dir_s > 0.0 else maxf(0.30, l_used + 0.25)
		var s_land_start := s_land_end - dir_s * LAND_LEN
		if s_land_start < l_used + 0.15 or s_land_start > seg_len - r_used - 0.15:
			continue
		var s_land_mid := (s_land_start + s_land_end) * 0.5
		var f_land_mid := f_left + u_hat * s_land_mid
		var p_deck := f_land_mid + in_n * WALK_IN
		if _hits_building(guard, p_deck, 0.45):
			continue

		var max_overhang_foot := (5.5 if allow_left_ext else 0.45) if dir_s > 0.0 else (5.5 if allow_right_ext else 0.45)
		var max_run := (s_land_start + max_overhang_foot) if dir_s > 0.0 else ((seg_len - s_land_start) + max_overhang_foot)
		if max_run < 1.2:
			continue

		var run_m := 1.2
		while run_m <= max_run + 0.001:
			var s_foot := s_land_start - dir_s * run_m
			var f_foot_base := f_left + u_hat * s_foot
			var g_probe := float(h.call((f_foot_base + out_n * 0.85).x, (f_foot_base + out_n * 0.85).y))
			var b_foot := BATTER * clampf(top - g_probe, 0.0, 14.0)
			var p_foot := f_foot_base + out_n * (b_foot + EXT_STAIR_W * 0.5)
			var p_land := f_land_mid + out_n * (EXT_STAIR_W * 0.5)
			var p_entry := p_foot - u_hat * (dir_s * 0.90)
			var g_foot := float(h.call(p_foot.x, p_foot.y))
			var g_entry := float(h.call(p_entry.x, p_entry.y))
			var rise := top - g_foot
			if rise >= 0.34:
				var grade := rise / run_m
				if grade >= 0.46 and grade <= 0.88 and g_entry <= g_foot + 0.52:
					var clear := not _hits_building(guard, p_entry, 0.50)
					var min_wc := _min_way_dist(guard, p_entry)
					if clear:
						for kt in range(5):
							var qp := p_foot.lerp(p_land, float(kt) / 4.0)
							if _hits_building(guard, qp, 0.50):
								clear = false
								break
							min_wc = minf(min_wc, _min_way_dist(guard, qp))
					if clear and min_wc >= 1.25:
						# Prefer ~0.74 grade, minimal overhang past bay ends, and generous way clearance
						var over_pen := maxf(0.0, -s_foot) + maxf(0.0, s_foot - seg_len)
						var way_pen := maxf(0.0, 2.8 - min_wc) * 2.5
						var score := absf(grade - STAIR_GRADE) * 4.0 + over_pen * 0.35 + way_pen
						if best.is_empty() or score < float(best["score"]):
							best = {
								"score": score,
								"f_left": f_left,
								"u_hat": u_hat,
								"out_n": out_n,
								"top": top,
								"dir_s": dir_s,
								"s_land_start": s_land_start,
								"s_land_end": s_land_end,
								"s_foot": s_foot,
								"run_m": run_m,
								"g_foot": g_foot,
								"b_foot": b_foot,
								"waypoints": [
									Vector3(p_entry.x, g_entry, p_entry.y),
									Vector3(p_foot.x, g_foot + 0.03, p_foot.y),
									Vector3(p_land.x, top, p_land.y),
									Vector3(p_deck.x, top, p_deck.y),
								],
							}
						if grade <= STAIR_GRADE:
							break
			run_m += 0.40
	return best


## Emit the stone landing buttress, battered masonry spandrel, dressed flagstone steps, and sloped ramp + landing colliders
static func _emit_wall_stair(st_wall: SurfaceTool, st_deck: SurfaceTool, body: StaticBody3D, h: Callable, S: Dictionary) -> void:
	var f_left: Vector2 = S["f_left"]
	var u_hat: Vector2 = S["u_hat"]
	var out_n: Vector2 = S["out_n"]
	var top := float(S["top"])
	var dir_s := float(S["dir_s"])
	var s_ls := float(S["s_land_start"])
	var s_le := float(S["s_land_end"])
	var s_foot := float(S["s_foot"])
	var run_m := float(S["run_m"])
	var g_foot := float(S["g_foot"])
	var b_foot := float(S["b_foot"])

	# 1. Top landing masonry block (tucked 0.08 m into main wall so there is zero seam)
	var sa := minf(s_ls, s_le)
	var sb := maxf(s_ls, s_le)
	var l_bl := f_left + u_hat * sa - out_n * 0.08
	var l_br := f_left + u_hat * sb - out_n * 0.08
	var l_fr := f_left + u_hat * sb + out_n * EXT_STAIR_W
	var l_fl := f_left + u_hat * sa + out_n * EXT_STAIR_W
	var g_land := _ground_min_quad(h, l_bl, l_br, l_fr, l_fl)
	var bot_land := minf(g_land, g_foot) - SINK
	var b_off_l := out_n * (BATTER * 0.65 * maxf(0.0, top - bot_land))
	_emit_prism(st_wall, st_deck, l_bl, l_br, l_fr, l_fl, l_bl, l_br, l_fr + b_off_l, l_fl + b_off_l, top, bot_land, false, true)
	_add_convex_collider(body, l_bl, l_br, l_fr, l_fl, l_bl, l_br, l_fr + b_off_l, l_fl + b_off_l, top, bot_land)
	_emit_coping_edge(st_deck, l_fl, l_fr, top, out_n)
	if dir_s > 0.0:
		_emit_coping_edge(st_deck, l_fr, l_br, top, u_hat)
	else:
		_emit_coping_edge(st_deck, l_bl, l_fl, top, -u_hat)

	# 2. Stepped masonry spandrel + dressed flagstone treads from s_foot (y_foot) up to s_ls (top)
	var y_foot := g_foot + 0.03
	var rise := maxf(0.25, top - y_foot)
	var n_st := maxi(2, int(ceil(rise / RISER_MAX)))
	for k in range(n_st):
		var t0 := float(k) / float(n_st)
		var t1 := float(k + 1) / float(n_st)
		var s0 := lerpf(s_foot, s_ls, t0)
		var s1 := lerpf(s_foot, s_ls, t1)
		var sa_k := minf(s0, s1)
		var sb_k := maxf(s0, s1)
		var bat_k := lerpf(b_foot, 0.0, (t0 + t1) * 0.5)
		var q_bl := f_left + u_hat * sa_k - out_n * 0.06
		var q_br := f_left + u_hat * sb_k - out_n * 0.06
		var q_fr := f_left + u_hat * sb_k + out_n * (bat_k + EXT_STAIR_W)
		var q_fl := f_left + u_hat * sa_k + out_n * (bat_k + EXT_STAIR_W)
		var y_s := lerpf(y_foot, top, t1)
		var gk := _ground_min_quad(h, q_bl, q_br, q_fr, q_fl)
		var bot_k := minf(gk, y_s - 0.25) - SINK
		var bo := out_n * (BATTER * 0.5 * maxf(0.0, y_s - bot_k))
		_emit_prism(st_wall, st_deck, q_bl, q_br, q_fr, q_fl, q_bl, q_br, q_fr + bo, q_fl + bo, y_s, bot_k, false, true)

	# 3. Continuous 10-vertex sloped ramp collider: reaches full `top` right at s_ls AND extends a flat 0.20 m lip onto landing
	var c_foot_in := f_left + u_hat * s_foot - out_n * 0.04
	var c_foot_out := f_left + u_hat * s_foot + out_n * (b_foot + EXT_STAIR_W)
	var c_seam_in := f_left + u_hat * s_ls - out_n * 0.04
	var c_seam_out := f_left + u_hat * s_ls + out_n * EXT_STAIR_W
	var s_head_c := s_ls + dir_s * 0.20
	var c_head_in := f_left + u_hat * s_head_c - out_n * 0.04
	var c_head_out := f_left + u_hat * s_head_c + out_n * EXT_STAIR_W
	var yf_c := g_foot - 0.05
	var pts := PackedVector3Array([
		Vector3(c_head_in.x, top, c_head_in.y),
		Vector3(c_head_out.x, top, c_head_out.y),
		Vector3(c_seam_in.x, top, c_seam_in.y),
		Vector3(c_seam_out.x, top, c_seam_out.y),
		Vector3(c_foot_out.x, yf_c, c_foot_out.y),
		Vector3(c_foot_in.x, yf_c, c_foot_in.y),
		Vector3(c_head_in.x, top - 0.45, c_head_in.y),
		Vector3(c_head_out.x, top - 0.45, c_head_out.y),
		Vector3(c_foot_out.x, yf_c - 0.45, c_foot_out.y),
		Vector3(c_foot_in.x, yf_c - 0.45, c_foot_in.y),
	])
	var sh := ConvexPolygonShape3D.new()
	sh.points = pts
	var cs := CollisionShape3D.new()
	cs.shape = sh
	body.add_child(cs)


## Ensure exterior stone stoop + walkable steps up to an elevated slope-sunk house front entrance (undercroft door at L["base"],
## or upper front threshold at L["y"] on fixed 'flat'/'cellar' houses), and record physical walk routes for non-Atitlan houses.
static func _ensure_house_door_stair(L: Dictionary, c: Vector2, u: Vector2, v: Vector2, w: float, d: float,
		entry_y: float, is_atl_kit: bool, h: Callable, st_wall: SurfaceTool, st_deck: SurfaceTool,
		body: StaticBody3D, guard: Dictionary, walk_meta: Dictionary) -> int:
	var lot_id := str(L.get("id", ""))
	var form_s := str(L.get("form", "flat"))
	var hd := d * 0.5
	var top_s := entry_y - 0.04
	var stoop_w := minf(1.85, w * 0.68) if is_atl_kit else 2.15
	var stoop_d := 1.00 if is_atl_kit else 1.24
	if _hits_building(guard, c + v * (hd + stoop_d * 0.82), 0.42, INF, lot_id):
		stoop_d = 0.88
	var p_stoop := c + v * (hd + stoop_d * 0.55)
	var g_stoop := float(h.call(p_stoop.x, p_stoop.y))
	var p_probe := c + v * (hd + stoop_d + 0.50)
	var g_probe := float(h.call(p_probe.x, p_probe.y))
	var need_rise := top_s - minf(g_stoop, g_probe)
	var min_trigger := 0.42 if is_atl_kit else 0.34

	if need_rise < min_trigger:
		var emitted := 0
		if (not is_atl_kit) and (form_s == "cellar" or top_s - g_stoop >= 0.14):
			_emit_house_stoop_only(st_wall, st_deck, body, h, c, u, v, hd, stoop_w, stoop_d, top_s)
			emitted = 1
		if not is_atl_kit:
			var p_out := c + v * (hd + 2.50)
			if _hits_building(guard, p_out, 0.46, INF, lot_id):
				for lat: float in [1.8, -1.8, 3.0, -3.0]:
					var cand_o := c + v * (hd + 1.35) + u * lat
					if not _hits_building(guard, cand_o, 0.44, INF, lot_id):
						p_out = cand_o
						break
			var g_out := float(h.call(p_out.x, p_out.y))
			var surf_y := maxf(top_s, g_stoop) if emitted > 0 else g_stoop
			(walk_meta["house_routes"] as Array).append({
				"id": lot_id,
				"kind": "grade",
				"top_y": surf_y,
				"waypoints": [
					Vector3(p_out.x, g_out, p_out.y),
					Vector3(p_stoop.x, surf_y, p_stoop.y),
				],
			})
		return emitted

	var plan := _plan_house_stair(lot_id, c, u, v, w, hd, stoop_w, stoop_d, top_s, is_atl_kit, h, guard, false)
	if plan.is_empty():
		plan = _plan_house_stair(lot_id, c, u, v, w, hd, stoop_w, stoop_d, top_s, is_atl_kit, h, guard, true)
	if plan.is_empty():
		if not is_atl_kit:
			_emit_house_stoop_only(st_wall, st_deck, body, h, c, u, v, hd, stoop_w, stoop_d, top_s)
		return 0

	_emit_house_stair(st_wall, st_deck, body, h, plan)
	if not is_atl_kit:
		(walk_meta["house_routes"] as Array).append({
			"id": lot_id,
			"kind": "stair",
			"top_y": top_s,
			"waypoints": plan["waypoints"],
		})
	return 1


static func _plan_house_stair(lot_id: String, c: Vector2, u: Vector2, v: Vector2, w: float, hd: float,
		stoop_w: float, stoop_d: float, top_s: float, is_atl_kit: bool,
		h: Callable, guard: Dictionary, relaxed: bool) -> Dictionary:
	var p_stoop := c + v * (hd + stoop_d * 0.55)
	if _hits_building(guard, p_stoop, 0.36, INF, lot_id):
		return {}
	var max_grade := 1.04 if relaxed else 0.88
	var min_grade := 0.38 if relaxed else 0.45
	var need_way_d := 0.0 if relaxed else (0.80 if is_atl_kit else 1.15)
	var margin_b := 0.38 if relaxed else 0.46
	var best := {}

	# 1. Straight-out downhill flight (+v from front edge of stoop)
	var fw := minf(1.46, stoop_w)
	var max_straight := 5.6 if relaxed else 4.2
	var run_s := 0.85
	while run_s <= max_straight + 0.001:
		var p_foot := c + v * (hd + stoop_d + run_s)
		var p_entry := p_foot + v * 0.82
		var g_foot := float(h.call(p_foot.x, p_foot.y))
		var g_entry := float(h.call(p_entry.x, p_entry.y))
		var rise := top_s - g_foot
		if rise >= 0.26:
			var grade := rise / run_s
			if grade >= min_grade and grade <= max_grade and (relaxed or g_entry <= g_foot + 0.58):
				var clear := not _hits_building(guard, p_entry, margin_b, INF, lot_id)
				var min_wc := _min_way_dist(guard, p_entry)
				if clear:
					for kt in range(5):
						var qp := p_stoop.lerp(p_foot, float(kt) / 4.0)
						if _hits_building(guard, qp, margin_b, INF, lot_id):
							clear = false
							break
						min_wc = minf(min_wc, _min_way_dist(guard, qp))
				if clear and min_wc >= need_way_d:
					var way_pen := maxf(0.0, 2.2 - min_wc) * 2.0
					var len_pen := maxf(0.0, run_s - 2.2) * 0.55
					var score := absf(grade - STAIR_GRADE) * 4.0 + way_pen + len_pen
					if best.is_empty() or score < float(best["score"]):
						best = {
							"mode": "straight",
							"score": score,
							"c": c, "u": u, "v": v, "hd": hd,
							"stoop_w": stoop_w, "stoop_d": stoop_d,
							"fw": fw, "top": top_s,
							"run_m": run_s, "g_foot": g_foot,
							"waypoints": [
								Vector3(p_entry.x, g_entry, p_entry.y),
								Vector3(p_foot.x, g_foot + 0.03, p_foot.y),
								Vector3(p_stoop.x, top_s, p_stoop.y),
							],
						}
					if grade <= STAIR_GRADE and not relaxed:
						break
		run_s += 0.35

	# 2. Wall-hugging L-turn side flights (descending left or right off the stoop along the house's front skirt)
	var max_side := w * 0.5 + (5.5 if relaxed else 3.8)
	for dir_s: float in [1.0, -1.0]:
		var p_turn := c - u * (dir_s * stoop_w * 0.24) + v * (hd + stoop_d * 0.55)
		var run_m := 0.95
		while run_m <= max_side + 0.001:
			var s_foot := stoop_w * 0.5 + run_m
			var p_foot := c - u * (dir_s * s_foot) + v * (hd + stoop_d * 0.55)
			var p_entry := p_foot - u * (dir_s * 0.82)
			var g_foot := float(h.call(p_foot.x, p_foot.y))
			var g_entry := float(h.call(p_entry.x, p_entry.y))
			var rise := top_s - g_foot
			if rise >= 0.26:
				var grade := rise / run_m
				if grade >= min_grade and grade <= max_grade and (relaxed or g_entry <= g_foot + 0.62):
					var clear := not _hits_building(guard, p_entry, margin_b, INF, lot_id)
					var min_wc := _min_way_dist(guard, p_entry)
					if clear:
						for kt in range(6):
							var qp := p_turn.lerp(p_foot, float(kt) / 5.0)
							if _hits_building(guard, qp, margin_b, INF, lot_id):
								clear = false
								break
							min_wc = minf(min_wc, _min_way_dist(guard, qp))
					if clear and min_wc >= need_way_d:
						var over_pen := maxf(0.0, s_foot - w * 0.5) * 0.40
						var way_pen := maxf(0.0, 2.0 - min_wc) * 1.8
						var score := absf(grade - STAIR_GRADE) * 4.0 + over_pen + way_pen + 0.12
						if best.is_empty() or score < float(best["score"]):
							best = {
								"mode": "side",
								"score": score,
								"c": c, "u": u, "v": v, "hd": hd,
								"stoop_w": stoop_w, "stoop_d": stoop_d,
								"dir_s": dir_s, "top": top_s,
								"run_m": run_m, "g_foot": g_foot,
								"waypoints": [
									Vector3(p_entry.x, g_entry, p_entry.y),
									Vector3(p_foot.x, g_foot + 0.03, p_foot.y),
									Vector3(p_turn.x, top_s, p_turn.y),
									Vector3(p_stoop.x, top_s, p_stoop.y),
								],
							}
						if grade <= STAIR_GRADE and not relaxed:
							break
			run_m += 0.35
	return best


static func _emit_house_stoop_only(st_wall: SurfaceTool, st_deck: SurfaceTool, body: StaticBody3D, h: Callable,
		c: Vector2, u: Vector2, v: Vector2, hd: float, stoop_w: float, stoop_d: float, top_s: float) -> void:
	var hw := stoop_w * 0.5
	var s_bl := c - u * hw + v * (hd - 0.18)
	var s_br := c + u * hw + v * (hd - 0.18)
	var s_fr := c + u * hw + v * (hd + stoop_d)
	var s_fl := c - u * hw + v * (hd + stoop_d)
	var g_st := _ground_min_quad(h, s_bl, s_br, s_fr, s_fl)
	var bot_st := minf(g_st, top_s - 0.30) - SINK
	var bo := v * (BATTER * 0.5 * maxf(0.0, top_s - bot_st))
	_emit_prism(st_wall, st_deck, s_bl, s_br, s_fr, s_fl, s_bl, s_br, s_fr + bo, s_fl + bo, top_s, bot_st, false, true)
	_add_convex_collider(body, s_bl, s_br, s_fr, s_fl, s_bl, s_br, s_fr + bo, s_fl + bo, top_s, bot_st)
	_emit_coping_edge(st_deck, s_fl, s_fr, top_s, v)


static func _emit_house_stair(st_wall: SurfaceTool, st_deck: SurfaceTool, body: StaticBody3D, h: Callable, S: Dictionary) -> void:
	var c: Vector2 = S["c"]
	var u: Vector2 = S["u"]
	var v: Vector2 = S["v"]
	var hd := float(S["hd"])
	var stoop_w := float(S["stoop_w"])
	var stoop_d := float(S["stoop_d"])
	var top_s := float(S["top"])
	var run_m := float(S["run_m"])
	var g_foot := float(S["g_foot"])
	var mode := str(S["mode"])

	var hw := stoop_w * 0.5
	var s_bl := c - u * hw + v * (hd - 0.18)
	var s_br := c + u * hw + v * (hd - 0.18)
	var s_fr := c + u * hw + v * (hd + stoop_d)
	var s_fl := c - u * hw + v * (hd + stoop_d)
	var g_st := _ground_min_quad(h, s_bl, s_br, s_fr, s_fl)
	var bot_st := minf(minf(g_st, g_foot), top_s - 0.35) - SINK
	var bo_st := v * (BATTER * 0.55 * maxf(0.0, top_s - bot_st))
	_emit_prism(st_wall, st_deck, s_bl, s_br, s_fr, s_fl, s_bl, s_br, s_fr + bo_st, s_fl + bo_st, top_s, bot_st, false, true)
	_add_convex_collider(body, s_bl, s_br, s_fr, s_fl, s_bl, s_br, s_fr + bo_st, s_fl + bo_st, top_s, bot_st)

	var y_foot := g_foot + 0.03
	var rise := maxf(0.24, top_s - y_foot)
	var n_st := maxi(2, int(ceil(rise / RISER_MAX)))
	var yf_c := g_foot - 0.05

	if mode == "straight":
		var fhw := float(S["fw"]) * 0.5
		_emit_coping_edge(st_deck, s_bl, s_fl, top_s, -u)
		_emit_coping_edge(st_deck, s_fr, s_br, top_s, u)
		for k in range(n_st):
			var t0 := float(k) / float(n_st)
			var t1 := float(k + 1) / float(n_st)
			var d0 := hd + stoop_d + run_m * (1.0 - t1)
			var d1 := hd + stoop_d + run_m * (1.0 - t0)
			var q_bl := c - u * fhw + v * (d0 - 0.04)
			var q_br := c + u * fhw + v * (d0 - 0.04)
			var q_fr := c + u * fhw + v * d1
			var q_fl := c - u * fhw + v * d1
			var y_s := lerpf(y_foot, top_s, t1)
			var gk := _ground_min_quad(h, q_bl, q_br, q_fr, q_fl)
			var bot_k := minf(gk, y_s - 0.25) - SINK
			_emit_prism(st_wall, st_deck, q_bl, q_br, q_fr, q_fl, q_bl, q_br, q_fr, q_fl, y_s, bot_k, false, true)
		var c_head_l := c - u * fhw + v * (hd + stoop_d - 0.22)
		var c_head_r := c + u * fhw + v * (hd + stoop_d - 0.22)
		var c_seam_l := c - u * fhw + v * (hd + stoop_d)
		var c_seam_r := c + u * fhw + v * (hd + stoop_d)
		var c_foot_l := c - u * fhw + v * (hd + stoop_d + run_m)
		var c_foot_r := c + u * fhw + v * (hd + stoop_d + run_m)
		var pts_s := PackedVector3Array([
			Vector3(c_head_l.x, top_s, c_head_l.y), Vector3(c_head_r.x, top_s, c_head_r.y),
			Vector3(c_seam_l.x, top_s, c_seam_l.y), Vector3(c_seam_r.x, top_s, c_seam_r.y),
			Vector3(c_foot_r.x, yf_c, c_foot_r.y), Vector3(c_foot_l.x, yf_c, c_foot_l.y),
			Vector3(c_head_l.x, top_s - 0.45, c_head_l.y), Vector3(c_head_r.x, top_s - 0.45, c_head_r.y),
			Vector3(c_foot_r.x, yf_c - 0.45, c_foot_r.y), Vector3(c_foot_l.x, yf_c - 0.45, c_foot_l.y),
		])
		var sh_s := ConvexPolygonShape3D.new()
		sh_s.points = pts_s
		var cs_s := CollisionShape3D.new()
		cs_s.shape = sh_s
		body.add_child(cs_s)
	else:
		var dir_s := float(S["dir_s"])
		_emit_coping_edge(st_deck, s_fl, s_fr, top_s, v)
		if dir_s > 0.0:
			_emit_coping_edge(st_deck, s_fr, s_br, top_s, u)
		else:
			_emit_coping_edge(st_deck, s_bl, s_fl, top_s, -u)
		var s_ls := -dir_s * hw
		var s_foot := -dir_s * (hw + run_m)
		for k in range(n_st):
			var t0 := float(k) / float(n_st)
			var t1 := float(k + 1) / float(n_st)
			var u0 := lerpf(s_foot, s_ls, t0)
			var u1 := lerpf(s_foot, s_ls, t1)
			var ua := minf(u0, u1)
			var ub := maxf(u0, u1)
			var q_bl := c + u * ua + v * (hd - 0.06)
			var q_br := c + u * ub + v * (hd - 0.06)
			var q_fr := c + u * ub + v * (hd + stoop_d)
			var q_fl := c + u * ua + v * (hd + stoop_d)
			var y_s := lerpf(y_foot, top_s, t1)
			var gk := _ground_min_quad(h, q_bl, q_br, q_fr, q_fl)
			var bot_k := minf(gk, y_s - 0.25) - SINK
			var bo := v * (BATTER * 0.45 * maxf(0.0, y_s - bot_k))
			_emit_prism(st_wall, st_deck, q_bl, q_br, q_fr, q_fl, q_bl, q_br, q_fr + bo, q_fl + bo, y_s, bot_k, false, true)
		var s_head := s_ls + dir_s * 0.22
		var c_head_in := c + u * s_head + v * (hd - 0.04)
		var c_head_out := c + u * s_head + v * (hd + stoop_d)
		var c_seam_in := c + u * s_ls + v * (hd - 0.04)
		var c_seam_out := c + u * s_ls + v * (hd + stoop_d)
		var c_foot_in := c + u * s_foot + v * (hd - 0.04)
		var c_foot_out := c + u * s_foot + v * (hd + stoop_d)
		var pts_w := PackedVector3Array([
			Vector3(c_head_in.x, top_s, c_head_in.y), Vector3(c_head_out.x, top_s, c_head_out.y),
			Vector3(c_seam_in.x, top_s, c_seam_in.y), Vector3(c_seam_out.x, top_s, c_seam_out.y),
			Vector3(c_foot_out.x, yf_c, c_foot_out.y), Vector3(c_foot_in.x, yf_c, c_foot_in.y),
			Vector3(c_head_in.x, top_s - 0.45, c_head_in.y), Vector3(c_head_out.x, top_s - 0.45, c_head_out.y),
			Vector3(c_foot_out.x, yf_c - 0.45, c_foot_out.y), Vector3(c_foot_in.x, yf_c - 0.45, c_foot_in.y),
		])
		var sh_w := ConvexPolygonShape3D.new()
		sh_w.points = pts_w
		var cs_w := CollisionShape3D.new()
		cs_w.shape = sh_w
		body.add_child(cs_w)


## Highest ground along the front edge (t_depth in [0.78, 1.0]) of a gap terrace step so the front wall never dips underground
static func _ground_max_front(h: Callable, bl: Vector2, br: Vector2, fr: Vector2, fl: Vector2) -> float:
	var hi := -INF
	for i in range(SAMPLES + 1):
		var u := float(i) / float(SAMPLES)
		var p_back := bl.lerp(br, u)
		var p_front := fl.lerp(fr, u)
		for tv: float in [0.78, 1.0]:
			var p := p_back.lerp(p_front, tv)
			hi = maxf(hi, float(h.call(p.x, p.y)))
	return hi


## Emit one bay of a continuous terrace run, stepped in STRIPS across depth from B (uphill) to F (downhill)
static func _emit_run_bay(st_wall: SurfaceTool, st_deck: SurfaceTool, body: StaticBody3D, h: Callable, y: float, top: float,
		b0: Vector2, b1: Vector2, f1: Vector2, f0: Vector2, v_down: Vector2, m_left: Vector2, m_right: Vector2,
		left_outer: bool, right_outer: bool) -> bool:
	var any := false
	for k in range(STRIPS):
		var t0 := float(k) / float(STRIPS)
		var t1 := float(k + 1) / float(STRIPS)
		var q_bl := b0.lerp(f0, t0)
		var q_br := b1.lerp(f1, t0)
		var q_fr := b1.lerp(f1, t1)
		var q_fl := b0.lerp(f0, t1)
		var gk := _ground_min_quad(h, q_bl, q_br, q_fr, q_fl)
		if y - gk < MIN_DROP:
			continue
		any = true
		var bot := gk - SINK
		var hgt := top - bot
		var is_front := (k == STRIPS - 1)
		var is_back := (k == 0)

		var b_bl := q_bl
		var b_br := q_br
		var b_fr := q_fr + (m_right * (BATTER * hgt) if is_front else Vector2.ZERO)
		var b_fl := q_fl + (m_left * (BATTER * hgt) if is_front else Vector2.ZERO)
		if left_outer and not is_front:
			var sl := (f0 - b0).normalized()
			var nl := Vector2(sl.y, -sl.x)
			if nl.dot(q_bl - q_br) < 0.0:
				nl = -nl
			b_bl += nl * (BATTER * hgt)
			b_fl += nl * (BATTER * hgt)
		elif left_outer and is_front:
			var sl := (f0 - b0).normalized()
			var nl := Vector2(sl.y, -sl.x)
			if nl.dot(q_bl - q_br) < 0.0:
				nl = -nl
			b_bl += nl * (BATTER * hgt)
		if right_outer and not is_front:
			var sr := (f1 - b1).normalized()
			var nr := Vector2(sr.y, -sr.x)
			if nr.dot(q_br - q_bl) < 0.0:
				nr = -nr
			b_br += nr * (BATTER * hgt)
			b_fr += nr * (BATTER * hgt)
		elif right_outer and is_front:
			var sr := (f1 - b1).normalized()
			var nr := Vector2(sr.y, -sr.x)
			if nr.dot(q_br - q_bl) < 0.0:
				nr = -nr
			b_br += nr * (BATTER * hgt)

		_emit_prism(st_wall, st_deck, q_bl, q_br, q_fr, q_fl, b_bl, b_br, b_fr, b_fl, top, bot, is_back, is_front)
		_add_convex_collider(body, q_bl, q_br, q_fr, q_fl, b_bl, b_br, b_fr, b_fl, top, bot)

		if is_front:
			_emit_coping_edge(st_deck, q_fl, q_fr, top, v_down)
		if left_outer:
			_emit_coping_edge(st_deck, q_bl, q_fl, top, q_bl - q_br)
		if right_outer:
			_emit_coping_edge(st_deck, q_fr, q_br, top, q_br - q_bl)
	return any


## Emit a solo stepped plinth bay (flush Atitlan skirt when `with_coping` is false, or battered coped terrace when true)
static func _emit_stepped_bay(st_wall: SurfaceTool, st_deck: SurfaceTool, body: StaticBody3D, h: Callable, y: float, top: float,
		b0: Vector2, b1: Vector2, f1: Vector2, f0: Vector2, v_down: Vector2, batter: float,
		left_outer: bool, right_outer: bool, with_coping: bool) -> bool:
	var u_dir := (b1 - b0).normalized()
	var any := false
	for k in range(STRIPS):
		var t0 := float(k) / float(STRIPS)
		var t1 := float(k + 1) / float(STRIPS)
		var q_bl := b0.lerp(f0, t0)
		var q_br := b1.lerp(f1, t0)
		var q_fr := b1.lerp(f1, t1)
		var q_fl := b0.lerp(f0, t1)
		var gk := _ground_min_quad(h, q_bl, q_br, q_fr, q_fl)
		if y - gk < MIN_DROP:
			continue
		any = true
		var bot := gk - SINK
		var hgt := top - bot
		var is_front := (k == STRIPS - 1)
		var is_back := (k == 0)
		var off := batter * hgt
		var b_bl := q_bl + (-u_dir * off if left_outer else Vector2.ZERO) + (-v_down * off if is_back else Vector2.ZERO)
		var b_br := q_br + (u_dir * off if right_outer else Vector2.ZERO) + (-v_down * off if is_back else Vector2.ZERO)
		var b_fr := q_fr + (u_dir * off if right_outer else Vector2.ZERO) + (v_down * off if is_front else Vector2.ZERO)
		var b_fl := q_fl + (-u_dir * off if left_outer else Vector2.ZERO) + (v_down * off if is_front else Vector2.ZERO)
		_emit_prism(st_wall, st_deck, q_bl, q_br, q_fr, q_fl, b_bl, b_br, b_fr, b_fl, top, bot, is_back, is_front)
		_add_convex_collider(body, q_bl, q_br, q_fr, q_fl, b_bl, b_br, b_fr, b_fl, top, bot)
		if with_coping:
			if is_front:
				_emit_coping_edge(st_deck, q_fl, q_fr, top, v_down)
			if left_outer:
				_emit_coping_edge(st_deck, q_bl, q_fl, top, -u_dir)
			if right_outer:
				_emit_coping_edge(st_deck, q_fr, q_br, top, u_dir)
	return any


static func _ground_min_quad(h: Callable, bl: Vector2, br: Vector2, fr: Vector2, fl: Vector2) -> float:
	var lo := INF
	for i in range(SAMPLES + 1):
		var u := float(i) / float(SAMPLES)
		var p_back := bl.lerp(br, u)
		var p_front := fl.lerp(fr, u)
		for j in range(3):
			var v := float(j) * 0.5
			var p := p_back.lerp(p_front, v)
			lo = minf(lo, float(h.call(p.x, p.y)))
	return lo


static func _emit_prism(st_wall: SurfaceTool, st_deck: SurfaceTool,
		tbl: Vector2, tbr: Vector2, tfr: Vector2, tfl: Vector2,
		bbl: Vector2, bbr: Vector2, bfr: Vector2, bfl: Vector2,
		top: float, bot: float, draw_back: bool, _draw_front: bool) -> void:
	var T0 := Vector3(tbl.x, top, tbl.y)
	var T1 := Vector3(tbr.x, top, tbr.y)
	var T2 := Vector3(tfr.x, top, tfr.y)
	var T3 := Vector3(tfl.x, top, tfl.y)
	var B0 := Vector3(bbl.x, bot, bbl.y)
	var B1 := Vector3(bbr.x, bot, bbr.y)
	var B2 := Vector3(bfr.x, bot, bfr.y)
	var B3 := Vector3(bfl.x, bot, bfl.y)
	var c := (T0 + T1 + T2 + T3) * 0.25
	_quad(st_deck, T0, T1, T2, T3, Vector3.UP)
	_quad(st_wall, B3, B2, T2, T3, ((T3 + T2) * 0.5 - c))
	_quad(st_wall, B0, B3, T3, T0, ((T0 + T3) * 0.5 - c))
	_quad(st_wall, B2, B1, T1, T2, ((T2 + T1) * 0.5 - c))
	if draw_back:
		_quad(st_wall, B1, B0, T0, T1, ((T1 + T0) * 0.5 - c))


static func _emit_coping_edge(st_deck: SurfaceTool, a: Vector2, b: Vector2, top: float, out_dir2: Vector2) -> void:
	var seg := b - a
	if seg.length_squared() < 1e-4:
		return
	var n2 := Vector2(-seg.y, seg.x).normalized()
	if n2.dot(out_dir2) < 0.0:
		n2 = -n2
	var oa := a + n2 * COPE_OUT
	var ob := b + n2 * COPE_OUT
	var y_hi := top + 0.01
	var y_lo := top - COPE_H
	var A_top := Vector3(a.x, y_hi, a.y)
	var B_top := Vector3(b.x, y_hi, b.y)
	var OB_top := Vector3(ob.x, y_hi, ob.y)
	var OA_top := Vector3(oa.x, y_hi, oa.y)
	var A_bot := Vector3(a.x, y_lo, a.y)
	var B_bot := Vector3(b.x, y_lo, b.y)
	var OB_bot := Vector3(ob.x, y_lo, ob.y)
	var OA_bot := Vector3(oa.x, y_lo, oa.y)
	var n3 := Vector3(n2.x, 0.0, n2.y)
	var u3 := Vector3(seg.x, 0.0, seg.y).normalized()
	_quad(st_deck, A_top, B_top, OB_top, OA_top, Vector3.UP)
	_quad(st_deck, OA_bot, OB_bot, OB_top, OA_top, n3)
	_quad(st_deck, A_bot - Vector3(0, 0.04, 0), B_bot - Vector3(0, 0.04, 0), OB_bot, OA_bot, n3 - Vector3(0, 0.4, 0))
	_quad(st_deck, A_bot, OA_bot, OA_top, A_top, -u3)
	_quad(st_deck, OB_bot, B_bot, B_top, OB_top, u3)


static func _add_convex_collider(body: StaticBody3D,
		tbl: Vector2, tbr: Vector2, tfr: Vector2, tfl: Vector2,
		bbl: Vector2, bbr: Vector2, bfr: Vector2, bfl: Vector2,
		top: float, bot: float) -> void:
	var pts := PackedVector3Array([
		Vector3(tbl.x, top, tbl.y), Vector3(tbr.x, top, tbr.y),
		Vector3(tfr.x, top, tfr.y), Vector3(tfl.x, top, tfl.y),
		Vector3(bbl.x, bot, bbl.y), Vector3(bbr.x, bot, bbr.y),
		Vector3(bfr.x, bot, bfr.y), Vector3(bfl.x, bot, bfl.y),
	])
	var sh := ConvexPolygonShape3D.new()
	sh.points = pts
	var cs := CollisionShape3D.new()
	cs.shape = sh
	body.add_child(cs)


static func _quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, out_hint: Vector3) -> void:
	var cr := (p1 - p0).cross(p2 - p0)
	if cr.length_squared() < 1e-10:
		return
	var cw := cr.dot(out_hint) < 0.0
	var nw := (-cr if cw else cr).normalized()
	var du := (p1 - p0).length()
	var dv := (p3 - p0).length()
	var q := [p0, p1, p2, p3]
	var uv := [Vector2(0.0, 0.0), Vector2(du, 0.0), Vector2(du, dv), Vector2(0.0, dv)]
	var order := [[0, 1, 2], [0, 2, 3]] if cw else [[0, 2, 1], [0, 3, 2]]
	for tri_v: Variant in order:
		for k_v: Variant in (tri_v as Array):
			var k := int(k_v)
			st.set_normal(nw)
			st.set_uv(uv[k])
			st.add_vertex(q[k])
