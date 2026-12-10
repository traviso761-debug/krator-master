extends RefCounted
## The lake towns' plinths and stepped contour terraces (2026-12-08..09).
## A lake town packed onto the drawn world's steep shore (settlements/xanadu-lake layout.own: Weaver first) stands each house above
## its downhill slope:
##   - Atitlan houses (L.has("base")) step down in their own walls and take only a flush stone skirt below `base`.
##   - Regular houses and inline works in a terrace run (L.has("terrace"), 89zq xlTerraceLots) join into one continuous stepped
##     battered stone retaining wall per row: each house stands on its own terrace bay, and any gap between neighbours along a
##     climbing row is bridged by intermediate stepped stone terrace bays kept proud of the front slope so hillside grass never
##     slices the row back into separate wedges. Crowned with a projecting dressed flagstone coping course and paved terrace deck.
##   - Solo regular houses and civic landmarks take a stepped battered stone terrace with the same coping and downhill ledge.
##   build(lots, h, mat, deck_mat = null) -> {mesh: MeshInstance3D or null, body: StaticBody3D or null, n, max_drop}

const PAD := 0.35            # uphill / base support margin round a house (m)
const FRONT_PAD := 1.15      # walkable downhill terrace ledge in front of regular houses (m)
const SIDE_PAD := 0.55       # outer end ledge of a terrace run or solo plinth (m)
const SEAM_CLEAR := 0.25     # clearance outside a lower house's wall before a higher terrace step rises (m)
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


static func build(lots: Array, h: Callable, mat: Material, deck_mat: Material = null) -> Dictionary:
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
	var max_drop := 0.0

	var runs := {}
	var solos: Array = []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("water", false)) or bool(L.get("ruin", false)):
			continue
		if L.has("terrace") and not L.has("base"):
			var tid := str(L["terrace"])
			if not runs.has(tid):
				runs[tid] = []
			(runs[tid] as Array).append(L)
		else:
			solos.append(L)

	# 1. Build continuous shared-joint stepped terrace runs (with intermediate stepped gap bridges)
	var run_ids := runs.keys()
	run_ids.sort()
	for tid_v: Variant in run_ids:
		var rlist: Array = runs[tid_v]
		if rlist.size() < 2:
			solos.append_array(rlist)
			continue
		rlist.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a.get("tord", 0)) < int(b.get("tord", 0)))
		var res := _build_terrace_run(rlist, h, st_wall, st_deck, body)
		if int(res["n"]) > 0:
			has_wall = true
			has_deck = true
			n += int(res["n"])
			max_drop = maxf(max_drop, float(res["max_drop"]))

	# 2. Build solo plinths (Atitlan flush skirts, solo regular houses, civic landmarks)
	for L_v: Variant in solos:
		var L: Dictionary = L_v
		var x := float(L["x"])
		var z := float(L["z"])
		var is_atl := L.has("base")
		var y := float(L.get("base", L["y"]))
		var w := float(L["w"])
		var d := float(L["d"])
		var ry := float(L.get("pry", L.get("ry", 0.0))) if not is_atl else float(L.get("ry", 0.0))
		var g := ground_min(h, x, z, w, d, ry)
		var drop := y - g
		if drop < MIN_DROP:
			continue
		var top := y - 0.04
		var u := Vector2(cos(ry), -sin(ry))
		var v := Vector2(sin(ry), cos(ry))
		var c := Vector2(x, z)
		var spad := 0.0 if is_atl else SIDE_PAD
		var fpad := 0.0 if is_atl else FRONT_PAD
		var bpad := 0.0 if is_atl else PAD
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

	if n == 0 or (not has_wall and not has_deck):
		body.free()
		return {"mesh": null, "body": null, "n": 0, "max_drop": 0.0}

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
	return {"mesh": mi, "body": body, "n": n, "max_drop": max_drop}


## Helper: build a joint segment (B, F) at position `mk` along cross-row axis `vk` covering the given front/back points
static func _joint_bf(mk: Vector2, vk: Vector2, front_pts: Array, back_pts: Array) -> Array[Vector2]:
	var pf := -INF
	for p_v: Variant in front_pts:
		pf = maxf(pf, ((p_v as Vector2) - mk).dot(vk))
	var pb := INF
	for p_v: Variant in back_pts:
		pb = minf(pb, ((p_v as Vector2) - mk).dot(vk))
	return [mk + vk * pb, mk + vk * pf]


## Build one ordered terrace run [L_0 .. L_{m-1}] as a continuous ribbon of house bays + intermediate stepped gap bays
static func _build_terrace_run(rlist: Array, h: Callable, st_wall: SurfaceTool, st_deck: SurfaceTool, body: StaticBody3D) -> Dictionary:
	var m := rlist.size()
	var U: Array[Vector2] = []
	var V: Array[Vector2] = []
	var C: Array[Vector2] = []
	for i in range(m):
		var L: Dictionary = rlist[i]
		var ry := float(L.get("pry", L.get("ry", 0.0)))
		U.append(Vector2(cos(ry), -sin(ry)))
		V.append(Vector2(sin(ry), cos(ry)))
		C.append(Vector2(float(L["x"]), float(L["z"])))

	# Build a sequential list of bays across the entire run:
	# Each bay is {"y": float, "v": Vector2, "is_house": bool} bounded by shared joints J_0 .. J_nb (each [B_pt, F_pt])
	var joints: Array = []
	var bays: Array = []

	# Left outer joint of house 0
	var L0: Dictionary = rlist[0]
	var hw0 := float(L0["w"]) * 0.5 + SIDE_PAD
	var hd0 := float(L0["d"]) * 0.5
	joints.append([
		C[0] - U[0] * hw0 - V[0] * (hd0 + PAD),
		C[0] - U[0] * hw0 + V[0] * (hd0 + FRONT_PAD),
	])

	for i in range(m):
		var A: Dictionary = rlist[i]
		var wa := float(A["w"]) * 0.5
		var da := float(A["d"]) * 0.5
		var ya := float(A["y"])

		if i == m - 1:
			# Final house bay to right outer end
			var hwm := wa + SIDE_PAD
			joints.append([
				C[i] + U[i] * hwm - V[i] * (da + PAD),
				C[i] + U[i] * hwm + V[i] * (da + FRONT_PAD),
			])
			bays.append({"y": ya, "v": V[i], "is_house": true})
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
		var rfa := ra + V[i] * (da + FRONT_PAD)
		var rba := ra - V[i] * (da + PAD)
		var lfb := lb + V[i + 1] * (db + FRONT_PAD)
		var lbb := lb - V[i + 1] * (db + PAD)
		var gap_len := (lb - ra).dot(uk)

		if gap_len <= 1.4:
			# Close neighbours: place the single step seam just outside the LOWER house's wall so the lower terrace never extends uphill underground
			var mk := lb if ya >= yb else ra
			joints.append(_joint_bf(mk, vk, [rfa, lfb], [rba, lbb]))
			bays.append({"y": ya, "v": V[i], "is_house": true})
		else:
			# End House A's bay right at `ra`, then bridge `[ra .. lb]` with 1..3 broad stepped stone retaining-wall terrace plots!
			var j_ra := _joint_bf(ra, vk, [rfa], [rba])
			var j_lb := _joint_bf(lb, vk, [lfb], [lbb])
			joints.append(j_ra)
			bays.append({"y": ya, "v": V[i], "is_house": true})

			var f_ra := j_ra[1] as Vector2
			var f_lb := j_lb[1] as Vector2
			var b_ra_g := f_ra - vk * minf((f_ra - (j_ra[0] as Vector2)).length(), GAP_DEPTH + FRONT_PAD)
			var b_lb_g := f_lb - vk * minf((f_lb - (j_lb[0] as Vector2)).length(), GAP_DEPTH + FRONT_PAD)
			var n_steps := clampi(int(ceil(maxf(gap_len / GAP_STEP_W, absf(yb - ya) / GAP_STEP_DY))), 1, 3)
			for s in range(n_steps):
				var t0 := float(s) / float(n_steps)
				var t1 := float(s + 1) / float(n_steps)
				var b_l := b_ra_g.lerp(b_lb_g, t0)
				var f_l := f_ra.lerp(f_lb, t0)
				var b_r := b_ra_g.lerp(b_lb_g, t1)
				var f_r := f_ra.lerp(f_lb, t1)
				# Override the previous joint's back vertex only inside the gap chain; at s == n_steps - 1 restore j_lb for House B!
				if s == 0:
					# Insert a zero-width transition or let bay use custom b_l/b_r while keeping shared front F_pts!
					pass
				joints.append([j_lb[0] if s == n_steps - 1 else b_r, f_r])

				var t_bias := lerpf(t0, t1, 0.25 if ya >= yb else 0.75)
				var y_lin := lerpf(ya, yb, t_bias)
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
	for i in range(nb):
		var seg := F_pts[i + 1] - F_pts[i]
		var n2 := Vector2(-seg.y, seg.x).normalized()
		var vd: Vector2 = bays[i]["v"]
		if n2.length_squared() < 0.25:
			n2 = vd
		elif n2.dot(vd) < 0.0:
			n2 = -n2
		nf.append(n2)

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
	var max_drop := 0.0
	for i in range(nb):
		var B_info: Dictionary = bays[i]
		var y := float(B_info["y"])
		var top := y - 0.04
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
	return {"n": n, "max_drop": max_drop}


## Highest ground along the front edge (t_depth in [0.75, 1.0]) of a gap terrace step so the front wall never dips underground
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
