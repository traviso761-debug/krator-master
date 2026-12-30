extends RefCounted
## THE GRAND PAVILION — GREAT STEPPED PODIUM, 24-COLUMN OUTER PERISTYLE,
## CHECKERED PORTAL (refs 01 & 08), GRAND ROTUNDA (refs 02, 03, 04, 05, 06, 10, 12),
## TWO SWEEPING STAIRS, UPPER RING GALLERY, 32-GORE TURQUOISE & CRYSTAL SKYLIGHT DOME,
## GLAZED OCULUS LANTERN & 3-TIER ELECTRIFIED CRYSTAL CHANDELIER!

const Plan := preload("res://bay_dome/bd_plan.gd")
const Bd := preload("res://bay_dome/bd_kit.gd")


## Returns dictionary containing interactive door pivot nodes {"door_l", "door_r"}
static func build(k: Bd, interact_parent: Node3D, mats: Object) -> Dictionary:
	_build_stepped_podium(k)
	_build_outer_peristyle(k)
	var doors := _build_checkered_portal(k, interact_parent, mats)
	_build_rotunda_floor_and_pool(k)
	_build_inner_black_columns(k)
	_build_rotunda_drums_and_windows(k)
	_build_sweeping_stairs_and_gallery(k)
	_build_skylight_dome_and_oculus(k)
	_build_chandelier_and_furnishings(k)
	return doors


static func _build_stepped_podium(k: Bd) -> void:
	# 12 smooth circular stepped marble rings rising from Y_PLAZA (+7.05) to Y_PODIUM (+9.05),
	# outer R = 28.60 m stepping cleanly inward to peristyle deck R = 24.60 m!
	var yp := Plan.Y_PLAZA
	var yd := Plan.Y_PODIUM
	var n_steps := 12
	var n_seg := 64
	var rise := (yd - yp) / float(n_steps)
	var dr := (Plan.R_PODIUM_BASE - Plan.R_PODIUM_TOP) / float(n_steps)

	# Solid retaining base drum below plaza down to undercroft floor (R = 24.6 m, closed around east/west/south,
	# leaving clean north openings for Sea-Gate canal & twin NW/NE undercroft descent stairs!)
	for j in 32:
		var a0 := TAU * float(j) / 32.0
		var a1 := TAU * float(j + 1) / 32.0
		var am := (a0 + a1) * 0.5
		var p_mid := Vector2(cos(am), sin(am)) * 24.6
		# Leave North face open for Sea-Gate channel & twin undercroft entries (z < -18)
		if p_mid.y < -17.5:
			continue
		var pa := Vector2(cos(a0), sin(a0)) * 24.8
		var pb := Vector2(cos(a1), sin(a1)) * 24.8
		var nm := Vector3(cos(am), 0.0, sin(am))
		k.quad("band", Vector3(pa.x, -1.5, pa.y), Vector3(pb.x, -1.5, pb.y), Vector3(pb.x, yp + 0.1, pb.y), Vector3(pa.x, yp + 0.1, pa.y), nm)

	# 12 circular stepped marble rings (white-over-black 2:1 with gold nosing fillets every 3rd step!)
	for s in n_steps:
		var r_out := Plan.R_PODIUM_BASE - float(s) * dr
		var r_in := r_out - dr - 0.04
		var y0 := yp + float(s) * rise
		var y1 := y0 + rise
		var mat_k := "cal.p" if (s % 3 != 2) else "blk.p"
		for j in n_seg:
			var a0 := TAU * float(j) / float(n_seg)
			var a1 := TAU * float(j + 1) / float(n_seg)
			var am := (a0 + a1) * 0.5
			var mid := Vector2(cos(am), sin(am)) * r_out
			# Keep twin NW/NE undercroft descent stair slots & North Sea-Gate channel clear!
			if mid.y < -19.0 and absf(mid.x) < 16.5:
				continue
			var po0 := Vector2(cos(a0), sin(a0)) * r_out
			var po1 := Vector2(cos(a1), sin(a1)) * r_out
			var pi0 := Vector2(cos(a0), sin(a0)) * r_in
			var pi1 := Vector2(cos(a1), sin(a1)) * r_in
			var n_out := Vector3(cos(am), 0.0, sin(am))
			# Tread top
			k.quad(mat_k, Vector3(pi0.x, y1, pi0.y), Vector3(po0.x, y1, po0.y), Vector3(po1.x, y1, po1.y), Vector3(pi1.x, y1, pi1.y), Vector3.UP)
			# Riser face
			k.quad(mat_k, Vector3(po0.x, y0 - 0.04, po0.y), Vector3(po1.x, y0 - 0.04, po1.y), Vector3(po1.x, y1, po1.y), Vector3(po0.x, y1, po0.y), n_out)
			if s % 3 == 2 or s == n_steps - 1:
				k.tube("gilt", PackedVector3Array([Vector3(po0.x, y1, po0.y), Vector3(po1.x, y1, po1.y)]), 0.022, 5)

	# Smooth conical walk-ramp convex hull colliders around the stepped podium (32 sectors!)
	for j in 32:
		var a0 := TAU * float(j) / 32.0
		var a1 := TAU * float(j + 1) / 32.0
		var am := (a0 + a1) * 0.5
		var mid := Vector2(cos(am), sin(am)) * Plan.R_PODIUM_BASE
		if mid.y < -19.0 and absf(mid.x) < 16.5:
			continue
		var p0_o := Vector2(cos(a0), sin(a0)) * (Plan.R_PODIUM_BASE + 0.1)
		var p1_o := Vector2(cos(a1), sin(a1)) * (Plan.R_PODIUM_BASE + 0.1)
		var p0_i := Vector2(cos(a0), sin(a0)) * (Plan.R_PODIUM_TOP - 0.1)
		var p1_i := Vector2(cos(a1), sin(a1)) * (Plan.R_PODIUM_TOP - 0.1)
		k.sol_hull(PackedVector3Array([
			Vector3(p0_o.x, yp + 0.02, p0_o.y), Vector3(p1_o.x, yp + 0.02, p1_o.y),
			Vector3(p0_i.x, yd + 0.02, p0_i.y), Vector3(p1_i.x, yd + 0.02, p1_i.y),
			Vector3(p0_o.x, yp - 0.45, p0_o.y), Vector3(p1_o.x, yp - 0.45, p1_o.y),
			Vector3(p0_i.x, yd - 0.45, p0_i.y), Vector3(p1_i.x, yd - 0.45, p1_i.y),
		]))

	# Outer Peristyle Ambulatory Floor Deck (R = 14.8..24.6 m, Y = +9.05 m) in ref 08 Coin-Inlaid Court Paving!
	var r_o := Bd.ring(64, Plan.R_PODIUM_TOP)
	var r_i := Bd.ring(64, Plan.R_ROTUNDA_IN)
	k.band("coin", r_o, r_i, yd, true)
	# Under-slab underside above undercroft/sea-gate so looking up from below is sealed!
	k.band("cal", r_o, r_i, yd - 0.55, false)
	for j in 32:
		var a0 := TAU * float(j) / 32.0
		var a1 := TAU * float(j + 1) / 32.0
		var d0 := Vector2(cos(a0), sin(a0))
		var d1 := Vector2(cos(a1), sin(a1))
		k.sol_floor(PackedVector2Array([d0 * Plan.R_ROTUNDA_IN, d0 * Plan.R_PODIUM_TOP, d1 * Plan.R_PODIUM_TOP, d1 * Plan.R_ROTUNDA_IN]), yd, 0.55)

	# Greek-Key Marble Runner (ref 06) sweeping right up the South podium steps, across the peristyle,
	# through the Checkered Portal, and into the heart of the Rotunda!
	k.runner_strip("runner", Vector2(0.0, Plan.R_PODIUM_TOP - 0.1), Vector2(0.0, 5.2), yd + 0.022, 3.85)


static func _build_outer_peristyle(k: Bd) -> void:
	# 24 Fluted White-over-Black Outer Peristyle Columns (R = 22.80 m, Y = +9.05 -> +17.85 m)
	# Carrying alternating-voussoir pointed arches (ref 03), pierced plaster ceiling tracery,
	# gilded architrave cornice, and an open-work stepped white-and-gold rooftop parapet!
	var yd := Plan.Y_PODIUM
	var y_top := Plan.Y_PERISTYLE_TOP
	var h_col := 5.85
	var n := Plan.PERISTYLE_N
	var r_p := Plan.R_PERISTYLE

	# Bespoke white fluted column with black plinth & gilt lotus capital
	var col_part := k.column("flute", h_col, 0.42, {"key": "cal", "base": "blk.p", "gold": "gilt", "bell": "gilt", "cap": 0.72, "name": "_peri"})
	# Offset ring by half-bay so Bay 0 frames due SOUTH (+Z, PI/2) right in front of the Checkered Portal!
	var a_off := PI * 0.5 - TAU / float(n * 2)
	var col_pts := Bd.ring(n, r_p, Vector2.ZERO, a_off)

	for j in n:
		var a := col_pts[j]
		var b := col_pts[(j + 1) % n]
		k.put(col_part, Transform3D(Basis.IDENTITY, Vector3(a.x, yd, a.y)))

		# Bay arch spandrels + alternating-voussoir wedge arches (ref 03!)
		var L := a.distance_to(b)
		var fr := Bd.wall_frame(a, b, Vector2.ZERO, yd)
		var y_span := y_top - yd
		k.push(fr)
		# Alternating white-over-black wedge voussoirs (2:1 white to black) with thin gold fillets
		k.wedge_voussoirs(["cal", "cal", "blk"], L * 0.5, h_col - 0.15, L * 0.40, L * 0.50, 0.42, -0.42, 15, 0.18, "gilt")
		# Spandrel masonry above arch haunches up to architrave
		k.bx("band.fine", -0.25, y_span - 1.35, -0.44, L + 0.25, y_span, 0.44, 0.015)
		# Gilded outer & inner architrave stringcourses
		k.bx("gilt", -0.28, y_span - 1.42, -0.48, L + 0.28, y_span - 1.28, 0.48)
		k.bx("gilt", -0.28, y_span - 0.12, -0.52, L + 0.28, y_span + 0.06, 0.52)
		# Recessed dark-and-gold medallion bosses in spandrels
		k.lathe_z("blk.p", Vector3(0.0, h_col + 1.05, -0.44), 0.34, 0.05, 16)
		k.lathe_z("gilt", Vector3(0.0, h_col + 1.05, -0.48), 0.20, 0.04, 14)
		k.pop()

	# Coffered Pierced White Plaster Arabesque Ceiling Vault (ref 03) spanning Peristyle -> Rotunda Drum!
	var r_ceil_out := Bd.ring(48, r_p + 0.42)
	var r_ceil_in := Bd.ring(48, Plan.R_ROTUNDA_OUT - 0.08)
	k.band("tracery", r_ceil_out, r_ceil_in, y_top - 0.55, false)
	# Radial gilded ceiling ribs aligning with every one of the 24 peristyle columns!
	for j in n:
		var cp := col_pts[j]
		var dir := cp.normalized()
		var p_out := dir * (r_p - 0.15)
		var p_in := dir * (Plan.R_ROTUNDA_OUT - 0.05)
		k.tube("gilt", PackedVector3Array([Vector3(p_out.x, y_top - 0.58, p_out.y), Vector3(p_in.x, y_top - 0.58, p_in.y)]), 0.08, 6)

	# Flat marble roof terrace over peristyle ambulatory + stepped open-work cresting parapet!
	k.band("cal", Bd.ring(48, r_p + 0.55), r_ceil_in, y_top + 0.04, true)
	k.sweep("gilt", Bd.ring(48, r_p + 0.56), PackedVector2Array([Vector2(-0.04, y_top - 0.05), Vector2(-0.10, y_top + 0.04), Vector2(0.04, y_top + 0.08)]), 0.0, {"closed": true, "at": Vector2.ZERO})
	k.crest("cal", Bd.ring(48, r_p + 0.36), y_top + 0.06, 0.88, 0.96, {"closed": true, "kind": "step"})


static func _build_checkered_portal(k: Bd, interact_parent: Node3D, mats: Object) -> Dictionary:
	# THE CHECKERED PORTAL (ref 01 + ref 08):
	# On the exact South (+Z) axis (z = +14.6..+19.8, Y = +9.05..+16.65 m).
	# 5 deep receding orders of alternating black-and-white checkered voussoirs & checkered jambs,
	# framed by black marble orbs on white fluted pedestals, housing interactive black-and-gold grille doors!
	var yd := Plan.Y_PODIUM
	var z_out := Plan.PORTAL_Z_OUT
	var z_in := Plan.PORTAL_Z_IN

	# Projecting white-over-black banded monumental portal surround framing the checkered orders
	# Offset inner X faces cleanly to ±3.64 (outside Order 0's r_out = 3.59) and front Z to z_out + 0.01 -> ZERO Z-fighting!
	k.bx("band", -4.48, yd, z_in - 0.4, -3.64, yd + 7.75, z_out + 0.02, 0.02)
	k.bx("band", 3.64, yd, z_in - 0.4, 4.48, yd + 7.75, z_out + 0.02, 0.02)
	k.bx("band", -4.48, yd + 7.05, z_in - 0.4, 4.48, yd + 7.95, z_out + 0.02, 0.02)
	k.bx("gilt", -4.56, yd + 7.88, z_in - 0.45, 4.56, yd + 8.06, z_out + 0.14)
	# Solid jamb colliders flanking the open 3.8 m doorway (clear walk path x in [-1.9..+1.9]!)
	k.sol_box(-4.48, yd, z_in - 0.4, -2.05, yd + 7.8, z_out + 0.15)
	k.sol_box(2.05, yd, z_in - 0.4, 4.48, yd + 7.8, z_out + 0.15)
	k.sol_box(-2.05, yd + 5.6, z_in - 0.4, 2.05, yd + 7.8, z_out + 0.15)

	# 5 Deep Receding Checkered Orders (ref 01!) stepping from outer w = 6.5 m down to inner doorway w = 4.1 m!
	var n_orders := 5
	var dz := (z_out - z_in) / float(n_orders)
	for ord in n_orders:
		var zf := z_out + 0.08 - float(ord) * dz
		var zb := zf - dz + 0.004
		var half_w := 3.25 - float(ord) * 0.30     # 3.25 -> 2.05 m half-width
		var r_in := half_w
		var r_out := half_w + 0.33
		var y_spr := yd + 4.35 - float(ord) * 0.16 # gentle stilted spring height

		# Alternating checkered jamb blocks running straight up both sides of every order!
		var n_jamb := 10
		var jh := (y_spr - yd) / float(n_jamb)
		for j in n_jamb:
			var ya := yd + float(j) * jh
			var yb := ya + jh
			var mk := "cal.p" if ((j + ord) % 2 == 0) else "blk.p"
			for sx: float in [-1.0, 1.0]:
				var x0 := minf(sx * r_in, sx * r_out)
				var x1 := maxf(sx * r_in, sx * r_out)
				k.bx(mk, x0, ya, zb, x1, yb, zf, 0.005)

		# Alternating checkered radial wedge voussoirs across the arch head of every order!
		k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.0)))
		k.wedge_voussoirs(["cal.p", "blk.p"], 0.0, y_spr, r_in, r_out, zf, zb, 19, 0.10, "gilt" if (ord == 0 or ord == n_orders - 1) else "", ord)
		k.pop()

	# Four Black Marble Orbs on Fluted White Marble Pedestals flanking the Checkered Portal (ref 08!)
	var orb_p := k.orb_pedestal(1.32, 0.44, 0.46)
	for sx: float in [-1.0, 1.0]:
		k.put(orb_p, Transform3D(Basis.IDENTITY, Vector3(sx * 3.85, yd, z_out + 0.72)))
		k.put(orb_p, Transform3D(Basis.IDENTITY, Vector3(sx * 5.65, yd, z_out + 2.35)))

	# Interactive Pierced Black-and-Gold Fretwork Grille Double Doors (ref 08!)
	# Mounted on hinged pivots at z = +15.8 m, x = ±1.96 m; open 72 deg by default so walkers & sightlines sweep straight in!
	var door_l := Node3D.new()
	door_l.name = "PortalDoorLeft"
	door_l.position = Vector3(-1.96, yd, z_in + 0.45)
	door_l.rotation.y = deg_to_rad(-72.0)
	interact_parent.add_child(door_l)
	var kl := Bd.new()
	kl.build_grille_leaf(1.94, 4.95, 0.10)
	kl.build(door_l, mats, null)

	var door_r := Node3D.new()
	door_r.name = "PortalDoorRight"
	door_r.position = Vector3(1.96, yd, z_in + 0.45)
	door_r.rotation.y = deg_to_rad(72.0)
	interact_parent.add_child(door_r)
	var kr := Bd.new()
	kr.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
	kr.build_grille_leaf(1.94, 4.95, 0.10)
	kr.pop()
	kr.build(door_r, mats, null)

	return {"door_l": door_l, "door_r": door_r}


static func _build_rotunda_floor_and_pool(k: Bd) -> void:
	# 16 Concentric White-over-Black Marble Rings stepping gently down from Y_PODIUM (+9.05)
	# to Y_POOL_FLOOR (+8.55) around the Central Luminous Turquoise Mirror-Pool (R = 4.65 m)!
	var yd := Plan.Y_PODIUM
	var r_pool := Plan.R_POOL
	var r_wall := Plan.R_ROTUNDA_IN + 0.12
	var n_rings := 16

	# 3 gentle concentric terraces: [r_min, r_max, y_level]
	var levels := [
		[r_pool, 7.20, Plan.Y_POOL_FLOOR],
		[7.20, 9.65, Plan.Y_POOL_FLOOR + 0.17],
		[9.65, 11.45, Plan.Y_POOL_FLOOR + 0.34],
		[11.45, r_wall, yd],
	]
	var level_at := func(r: float) -> float:
		for q: Array in levels:
			if r < float(q[1]) - 0.01:
				return float(q[2])
		return yd

	# Concentric alternating marble floor rings (2:1 white over black + razor-thin spun-gold inlay rings!)
	for j in n_rings:
		var r0 := lerpf(r_pool, r_wall, float(j) / float(n_rings))
		var r1 := lerpf(r_pool, r_wall, float(j + 1) / float(n_rings))
		var ym: float = level_at.call((r0 + r1) * 0.5)
		var mat_k := "cal.p" if (j % 3 != 1) else "blk.p"
		k.band(mat_k, Bd.ring(72, r1), Bd.ring(72, r0), ym, true)
		if j % 3 == 0:
			k.band("gilt", Bd.ring(72, r0 + 0.04), Bd.ring(72, r0), ym + 0.004, true)

	# Concentric marble step risers & gold nosings between terraces
	for q_idx in range(1, levels.size()):
		var r_step: float = levels[q_idx][0]
		var y_lo: float = levels[q_idx - 1][2]
		var y_hi: float = levels[q_idx][2]
		k.lathe("cal", PackedVector2Array([Vector2(r_step, y_lo), Vector2(r_step, y_hi)]), 72, 0.0, TAU, true)
		k.lathe("gilt", PackedVector2Array([Vector2(r_step - 0.02, y_hi - 0.02), Vector2(r_step - 0.03, y_hi + 0.005), Vector2(r_step + 0.03, y_hi + 0.005)]), 72, 0.0, TAU, true)

	# Walkable radial floor colliders across the entire rotunda (smooth ramps across the 17 cm shallow terraces!)
	for q: Array in levels:
		var r0: float = q[0]
		var r1: float = q[1]
		var yy: float = q[2]
		for j in 24:
			var a0 := TAU * float(j) / 24.0
			var a1 := TAU * float(j + 1) / 24.0
			var d0 := Vector2(cos(a0), sin(a0))
			var d1 := Vector2(cos(a1), sin(a1))
			k.sol_floor(PackedVector2Array([d0 * r0, d0 * r1, d1 * r1, d1 * r0]), yy, 0.55)

	# Radial Star Medallions inlaid in front of the West & East sweeping stair feet (ref 12!)
	for sx: float in [-1.0, 1.0]:
		var mc := Vector2(sx * 10.6, 5.2)
		var y_med := yd + 0.008
		k.flat("blk.p", Bd.ring(16, 1.55, mc), y_med, true)
		k.flat("cal.p", Bd.ring(16, 1.38, mc), y_med + 0.002, true)
		var star := PackedVector2Array()
		for i in 16:
			var a := TAU * float(i) / 16.0
			star.append(mc + Vector2(cos(a), sin(a)) * (1.32 if i % 2 == 0 else 0.56))
		k.flat("blk.p", star, y_med + 0.004, true)
		k.flat("gilt", Bd.ring(16, 0.44, mc), y_med + 0.006, true)

	# ---- Central Luminous Turquoise Mirror-Pool & 3-Tier Sculpted Marble-and-Gold Fountain (R = 4.65 m) ----
	var yp_fl := Plan.Y_POOL_FLOOR
	var y_wa := Plan.Y_POOL_WATER
	# Molded white-and-gold pool coping kerb (0.28 m high around basin)
	k.lathe("cal.p", PackedVector2Array([
		Vector2(r_pool + 0.36, yp_fl), Vector2(r_pool + 0.36, yp_fl + 0.28),
		Vector2(r_pool, yp_fl + 0.28), Vector2(r_pool, yp_fl - 0.72)
	]), 64)
	k.lathe("gilt", PackedVector2Array([
		Vector2(r_pool + 0.37, yp_fl + 0.26), Vector2(r_pool + 0.38, yp_fl + 0.30),
		Vector2(r_pool - 0.02, yp_fl + 0.30), Vector2(r_pool - 0.02, yp_fl + 0.26)
	]), 64)
	# Underwater cyan caustic cove strip tucked under the marble pool rim!
	k.lathe("lamp.cyan", PackedVector2Array([Vector2(r_pool - 0.04, y_wa - 0.14), Vector2(r_pool - 0.04, y_wa - 0.04)]), 48, 0.0, TAU, true)
	# Tiled turquoise pool floor & reflective luminous water surface
	k.flat("turq.muq", Bd.ring(48, r_pool), yp_fl - 0.68, true)
	k.flat("wa.pool", Bd.ring(64, r_pool - 0.01), y_wa, true)
	k.sol_floor(Bd.ring(16, r_pool), yp_fl - 0.68, 0.45)

	# Sculpted 3-Tier White Calacatta & Spun-Gold Lotus Fountain at Center (0, 0)
	var fc_tiers := [
		[1.95, y_wa + 0.52, 0.32],
		[1.22, y_wa + 1.48, 0.28],
		[0.64, y_wa + 2.32, 0.22],
	]
	# Central fluted pedestal stem
	k.lathe("cal.p", PackedVector2Array([
		Vector2(0.72, yp_fl - 0.68), Vector2(0.55, y_wa + 0.15),
		Vector2(0.42, y_wa + 0.52), Vector2(0.32, y_wa + 1.48),
		Vector2(0.20, y_wa + 2.32), Vector2(0.10, y_wa + 2.95), Vector2(0.0, y_wa + 3.12)
	]), 24)
	for tr: Array in fc_tiers:
		var r: float = tr[0]
		var y: float = tr[1]
		var dp: float = tr[2]
		k.loft("cal.p", [
			[Bd.ring(32, r * 0.28), y - dp],
			[Bd.fluted(r * 0.72, 16, 0.04, 0.0, 4, true), y - dp * 0.45],
			[Bd.fluted(r, 16, 0.05, 0.0, 4, true), y]
		])
		k.band("gilt", Bd.ring(32, r * 1.02), Bd.ring(32, r * 0.93), y + 0.01, true)
		k.flat("wa.casc", Bd.ring(32, r * 0.94), y - 0.02, true)
	# Arcing glistening turquoise fountain water jets from top spire & middle bowl!
	for j in 8:
		var a := TAU * float(j) / 8.0
		var dir := Vector3(cos(a), 0.0, sin(a))
		var jet := PackedVector3Array()
		for s in 8:
			var t := float(s) / 7.0
			jet.append(dir * (0.14 + t * 2.45) + Vector3(0.0, y_wa + 2.95 + sin(t * PI) * 0.85 - t * t * 3.0, 0.0))
		k.tube("wa.casc", jet, 0.026, 6)
	k.sol_cyl(Vector3(0.0, y_wa, 0.0), 1.95, 2.8)


static func _build_inner_black_columns(k: Bd) -> void:
	# 8 Monumental Slender Veined Black Marble Columns under Sculpted Gold Capitals (ref 12!)
	# TRUE STRUCTURAL CIRCULAR COLONNADE at R = 11.15 m carrying the inner ring beam of the Upper Ring Gallery!
	# Columns rise cleanly from Y_PODIUM (+9.05) to capital abacus (+14.65 m), where full-span segmental
	# alternating-voussoir arches (seated dead-center on EVERY capital!) and banded spandrel panels carry the
	# continuous gilded gallery entablature at Y = +16.55..+17.05 m — ZERO floating hoops, ZERO sightline blockage!
	var yd := Plan.Y_PODIUM
	var y_gal := Plan.Y_GALLERY
	var r_c := Plan.R_INNER_COLS
	var h_col := 5.55  # 9.05 + 0.05 + 5.55 = 14.65 m capital abacus top!
	var y_cap := yd + 0.05 + h_col
	var y_beam_bot := y_gal - 0.44  # 16.61 m soffit of continuous circular gallery ring beam!

	var blk_col := k.column("flute", h_col, 0.36, {"key": "blk.p", "base": "cal.p", "gold": "gilt", "bell": "gilt", "cap": 0.68, "name": "_rot_blk"})
	# Offset by PI/8 so South (+Z) and North (-Z) axes stay gloriously wide open!
	var pts := Bd.ring(8, r_c, Vector2.ZERO, PI / 8.0)
	for j in 8:
		var p := pts[j]
		var y_base := Plan.Y_POOL_FLOOR + 0.34
		# Raised white & gold octagonal plinth seat under each black column
		k.prism("cal.p", Bd.ring(8, 0.68, p, PI / 8.0), y_base, yd + 0.05)
		k.put(blk_col, Transform3D(Basis.IDENTITY, Vector3(p.x, yd + 0.05, p.y)))
		# Solid impost block directly atop capital abacus receiving both adjacent arch springings cleanly!
		k.prism("cal.p", Bd.ring(8, 0.56, p, PI / 8.0), y_cap - 0.06, y_cap + 0.14)
		k.prism("gilt", Bd.ring(8, 0.60, p, PI / 8.0), y_cap + 0.12, y_cap + 0.20)

		# Full-span structural segmental alternating-voussoir arch seated DEAD-CENTER on both column capitals!
		var q := pts[(j + 1) % 8]
		var L := p.distance_to(q)  # ~8.53 m
		var fr := Bd.wall_frame(p, q, Vector2.ZERO, 0.0)
		var r_in := L * 0.5 - 0.34    # inner spring kisses the capital impost cleanly!
		var r_out := r_in + 0.44      # extrados extends solidly over capital centerline
		# Elliptical flattening y_scale so extrados crown reaches exactly y_beam_bot - 0.02 (16.59 m) — tucked flush under gallery beam!
		var y_spr := y_cap + 0.14
		var ys_arch := (y_beam_bot - 0.04 - y_spr) / r_out  # ~0.415 graceful segmental arch!
		k.push(fr)
		k.wedge_voussoirs(["cal.p", "cal.p", "blk.p"], L * 0.5, y_spr, r_in, r_out, 0.28, -0.28, 19, 0.0, "gilt", 0, ys_arch)
		# Solid banded spandrel masonry filling between arch extrados & continuous gallery ring beam!
		k.arch_spandrels("band.fine", 0.0, L, L * 0.5, y_spr, y_beam_bot + 0.02, r_out - 0.02, 0.24, -0.24, 18, 0.0, ys_arch)
		# Gilded circular medallion bosses centered in left & right arch spandrels
		for sx_m: float in [0.14, 0.86]:
			k.lathe_z("blk.p", Vector3(L * sx_m, y_beam_bot - 0.62, 0.25), 0.28, 0.04, 14)
			k.lathe_z("gilt", Vector3(L * sx_m, y_beam_bot - 0.62, 0.28), 0.16, 0.03, 12)
		k.pop()

	# Continuous Circular Marble & Spun-Gold Gallery Ring Entablature carrying the Upper Ring Gallery cleanly 360 deg!
	k.lathe("band.fine", PackedVector2Array([
		Vector2(Plan.R_GALLERY_IN + 0.45, y_beam_bot), Vector2(Plan.R_GALLERY_IN, y_beam_bot),
		Vector2(Plan.R_GALLERY_IN, y_gal), Vector2(Plan.R_GALLERY_IN + 0.45, y_gal)
	]), 64, 0.0, TAU, true)
	k.lathe("gilt", PackedVector2Array([
		Vector2(Plan.R_GALLERY_IN + 0.05, y_beam_bot - 0.04), Vector2(Plan.R_GALLERY_IN - 0.08, y_beam_bot),
		Vector2(Plan.R_GALLERY_IN - 0.08, y_beam_bot + 0.08), Vector2(Plan.R_GALLERY_IN + 0.02, y_beam_bot + 0.10)
	]), 64, 0.0, TAU, true)
	k.lathe("gilt", PackedVector2Array([
		Vector2(Plan.R_GALLERY_IN + 0.05, y_gal - 0.08), Vector2(Plan.R_GALLERY_IN - 0.09, y_gal - 0.04),
		Vector2(Plan.R_GALLERY_IN - 0.09, y_gal + 0.04), Vector2(Plan.R_GALLERY_IN + 0.05, y_gal + 0.04)
	]), 64, 0.0, TAU, true)


static func _build_rotunda_drums_and_windows(k: Bd) -> void:
	# 12-Bay Monumental Circular Rotunda Drum (R_in = 14.80 m, R_out = 16.05 m -> 1.25 m REAL stone wall thickness!)
	# Continuous world-Y aligned 2:1 white-over-black banded marble (band) rising from Y = +9.05 to +22.45 m,
	# transitioning into bold Chevron Banding (chevron, ref 05) from +22.45 to +24.85 m!
	var yd := Plan.Y_PODIUM
	var y_gal := Plan.Y_GALLERY
	var y_chev := Plan.Y_SPRINGING - 2.40
	var y_spr := Plan.Y_SPRINGING

	var n_bays := 12
	var a_start := PI * 0.5 - TAU / float(n_bays * 2)  # Bay 0 centered due South (+Z)!
	var ring_in := Bd.ring(n_bays, Plan.R_ROTUNDA_IN / cos(PI / float(n_bays)), Vector2.ZERO, a_start)
	var ring_out := Bd.ring(n_bays, Plan.R_ROTUNDA_OUT / cos(PI / float(n_bays)), Vector2.ZERO, a_start)

	var win_lo := k.tall_window_tracery(4.15, 6.20, 3, 5)
	var win_hi := k.tall_window_tracery(3.85, 4.45, 3, 3)

	for j in n_bays:
		var a_in := ring_in[j]
		var b_in := ring_in[(j + 1) % n_bays]
		var a_out := ring_out[j]
		var b_out := ring_out[(j + 1) % n_bays]
		var L_in := a_in.distance_to(b_in)
		var L_out := a_out.distance_to(b_out)
		var mid_out := (a_out + b_out) * 0.5

		# ---- LOWER TIER (Y = +9.05 -> +17.05 m) ----
		if j == 0:
			# Bay 0 (South): Open Checkered Portal archway (w = 6.2 m, h = 7.2 m)
			var op_in := {"s": L_in * 0.5, "y": 0.0, "w": 6.10, "h": 7.10, "head": "persian", "n": 12, "orders": [], "rev": "cal", "deep": 1.30, "sill": ""}
			k.wall2(a_in, b_in, Vector2.ZERO, yd, y_gal, [op_in], [[yd, y_gal, "band"]], {"solid": false})
			var op_out := op_in.duplicate()
			op_out["s"] = L_out * 0.5
			k.wall2(b_out, a_out, mid_out * 3.0, yd, y_gal, [op_out], [[yd, y_gal, "band"]], {"solid": false})
		else:
			# Bays 1..11: 11 Tall Arched Panoramic Lake Windows with Black Glazing Bars & Rose Tracery (ref 10)!
			var w_lo := 4.15
			var h_lo := 6.20
			var sill_lo := 0.55
			var op_w := {"s": L_in * 0.5, "y": sill_lo, "w": w_lo, "h": h_lo, "head": "persian", "n": 12, "orders": [[0.10, -0.04, "gilt"]], "rev": "cal", "deep": 1.30}
			k.wall2(a_in, b_in, Vector2.ZERO, yd, y_gal, [op_w], [[yd, y_gal, "band"]], {"solid": true, "t": 1.25})
			var op_wo := op_w.duplicate()
			op_wo["s"] = L_out * 0.5
			op_wo["deep"] = 0.25
			k.wall2(b_out, a_out, mid_out * 3.0, yd, y_gal, [op_wo], [[yd, y_gal, "band"]], {"solid": false})

			# Place radial wedge voussoirs & tall black-mullion window tracery inside the 1.25 m reveal!
			var fr_in := Bd.wall_frame(a_in, b_in, Vector2.ZERO, yd)
			k.push(fr_in)
			k.wedge_voussoirs(["cal.p", "cal.p", "blk.p"], L_in * 0.5, sill_lo + h_lo - w_lo * 0.48, w_lo * 0.50, w_lo * 0.62, 0.04, -0.02, 15, 0.16, "gilt")
			k.put(win_lo, Transform3D(Basis.IDENTITY, Vector3(L_in * 0.5, sill_lo, -0.62)))
			k.pop()

			# Exterior window voussoirs facing the peristyle ambulatory!
			var fr_out := Bd.wall_frame(b_out, a_out, mid_out * 3.0, yd)
			k.push(fr_out)
			k.wedge_voussoirs(["cal.p", "cal.p", "blk.p"], L_out * 0.5, sill_lo + h_lo - w_lo * 0.48, w_lo * 0.50, w_lo * 0.62, 0.04, -0.02, 15, 0.16, "gilt")
			k.pop()

		# ---- UPPER GALLERY CLERESTORY TIER (Y = +17.05 -> +22.45 m) ----
		var w_hi := 3.85
		var h_hi := 4.45
		var sill_hi := 0.45
		var op_hi := {"s": L_in * 0.5, "y": sill_hi, "w": w_hi, "h": h_hi, "head": "persian", "n": 10, "orders": [[0.09, -0.04, "gilt"]], "rev": "cal", "deep": 1.30}
		k.wall2(a_in, b_in, Vector2.ZERO, y_gal, y_chev, [op_hi], [[y_gal, y_chev, "band"]], {"solid": true, "t": 1.25})
		var op_hio := op_hi.duplicate()
		op_hio["s"] = L_out * 0.5
		op_hio["deep"] = 0.25
		k.wall2(b_out, a_out, mid_out * 3.0, y_gal, y_chev, [op_hio], [[y_gal, y_chev, "band"]], {"solid": false})

		var fr_hi := Bd.wall_frame(a_in, b_in, Vector2.ZERO, y_gal)
		k.push(fr_hi)
		k.wedge_voussoirs(["cal.p", "cal.p", "blk.p"], L_in * 0.5, sill_hi + h_hi - w_hi * 0.48, w_hi * 0.50, w_hi * 0.60, 0.04, -0.02, 13, 0.16, "gilt")
		k.put(win_hi, Transform3D(Basis.IDENTITY, Vector3(L_in * 0.5, sill_hi, -0.62)))
		k.pop()

		var fr_hio := Bd.wall_frame(b_out, a_out, mid_out * 3.0, y_gal)
		k.push(fr_hio)
		k.wedge_voussoirs(["cal.p", "cal.p", "blk.p"], L_out * 0.5, sill_hi + h_hi - w_hi * 0.48, w_hi * 0.50, w_hi * 0.60, 0.04, -0.02, 13, 0.16, "gilt")
		k.pop()

		# Vertical spun-gold interior & exterior pilasters between every bay
		k.tube("gilt", PackedVector3Array([Vector3(a_in.x, yd, a_in.y), Vector3(a_in.x, y_spr, a_in.y)]), 0.11, 8)
		k.tube("gilt", PackedVector3Array([Vector3(a_out.x, yd, a_out.y), Vector3(a_out.x, y_spr, a_out.y)]), 0.11, 8)

	# ---- CHEVRON SPRINGING DRUM RING (Y = +22.45 -> +24.85 m, ref 05!) ----
	k.lathe("chevron", PackedVector2Array([Vector2(Plan.R_ROTUNDA_IN, y_chev), Vector2(Plan.R_ROTUNDA_IN, y_spr)]), 64, 0.0, TAU, true)
	k.lathe("chevron", PackedVector2Array([Vector2(Plan.R_ROTUNDA_OUT, y_chev), Vector2(Plan.R_ROTUNDA_OUT, y_spr)]), 64, 0.0, TAU, false)
	# Molded Spun-Gold Stringcourses & Cove Uplight Cornice Ring at Gallery (+17.05) & Springing (+24.85)!
	for yc: float in [y_gal, y_chev, y_spr]:
		k.lathe("gilt", PackedVector2Array([
			Vector2(Plan.R_ROTUNDA_IN, yc - 0.18), Vector2(Plan.R_ROTUNDA_IN - 0.24, yc - 0.06),
			Vector2(Plan.R_ROTUNDA_IN - 0.28, yc + 0.06), Vector2(Plan.R_ROTUNDA_IN, yc + 0.18)
		]), 64, 0.0, TAU, true)
		k.lathe("gilt", PackedVector2Array([
			Vector2(Plan.R_ROTUNDA_OUT, yc - 0.16), Vector2(Plan.R_ROTUNDA_OUT + 0.26, yc - 0.04),
			Vector2(Plan.R_ROTUNDA_OUT + 0.26, yc + 0.08), Vector2(Plan.R_ROTUNDA_OUT, yc + 0.18)
		]), 64, 0.0, TAU, false)
	# Luminous gold cove uplight ring tucked inside the +24.85 m springing cornice (feeds dome glass night glow!)
	k.lathe("lamp.amber", PackedVector2Array([Vector2(Plan.R_ROTUNDA_IN - 0.16, y_spr + 0.02), Vector2(Plan.R_ROTUNDA_IN - 0.02, y_spr + 0.14)]), 64, 0.0, TAU, true)


static func _build_sweeping_stairs_and_gallery(k: Bd) -> void:
	# TWO OPPOSING SCULPTURAL SWEEPING CURVED STAIRS (refs 04 & 05) + UPPER RING GALLERY (Y = +17.05 m)!
	# West stair curves along the West arc from South-West (+124 deg) up to North-West (+214 deg)
	# East stair mirrors along the East arc from South-East (+56 deg) up to North-East (-34 deg)
	var yd := Plan.Y_PODIUM
	var y_gal := Plan.Y_GALLERY
	var r_st_in := 11.85
	var r_st_out := 14.38

	# West sweeping stair (clockwise northward climb: 124 deg -> 214 deg, 90 deg arc, length ~20.5 m -> 21 deg comfortable rise!)
	k.sweeping_stair(Vector2.ZERO, r_st_in, r_st_out, yd, y_gal, deg_to_rad(124.0), deg_to_rad(214.0), 44)
	# East sweeping stair (counter-clockwise northward climb: 56 deg -> -34 deg)
	k.sweeping_stair(Vector2.ZERO, r_st_in, r_st_out, yd, y_gal, deg_to_rad(56.0), deg_to_rad(-34.0), 44)

	# ---- UPPER RING GALLERY FLOOR (Y = +17.05 m, R = 11.45..14.80 m) ----
	# Continuous full-circle upper gallery ring with neat stairhead openings cut where West & East stairs rise through!
	# Wait: where do the stairs pass underneath? The stairs start at y = +9.05 at 124°/56° and reach headroom height
	# (+14.8 m) around 188°/-8°, arriving at +17.05 m at 214°/-34°!
	# So we open the gallery floor deck cleanly over the final 28° approach throat (West: 184°..214°, East: -4°..-34°)
	# so a walker NEVER hits their head on the gallery slab when ascending the stairs!
	var n_seg := 64
	for j in n_seg:
		var a0 := TAU * float(j) / float(n_seg)
		var a1 := TAU * float(j + 1) / float(n_seg)
		var am := rad_to_deg(wrapf((a0 + a1) * 0.5, -PI, PI))
		# Leave stair-head emergence slots open on West (182..214 deg -> wrapf: -178..-146) and East (-34..-2 deg)!
		var in_west_slot := (am < -146.0 and am > -178.0)
		var in_east_slot := (am > -34.0 and am < -2.0)
		if in_west_slot or in_east_slot:
			continue

		var d0 := Vector2(cos(a0), sin(a0))
		var d1 := Vector2(cos(a1), sin(a1))
		var po0 := d0 * (Plan.R_ROTUNDA_IN + 0.08)
		var po1 := d1 * (Plan.R_ROTUNDA_IN + 0.08)
		var pi0 := d0 * Plan.R_GALLERY_IN
		var pi1 := d1 * Plan.R_GALLERY_IN

		# Top gallery floor (crazy-paving marble with gold joints!)
		k.quad("crazy", Vector3(pi0.x, y_gal, pi0.y), Vector3(po0.x, y_gal, po0.y), Vector3(po1.x, y_gal, po1.y), Vector3(pi1.x, y_gal, pi1.y), Vector3.UP)
		# Underside gallery ceiling soffit (pierced white plaster arabesque tracery, ref 03!)
		k.quad("tracery", Vector3(pi0.x, y_gal - 0.42, pi0.y), Vector3(pi1.x, y_gal - 0.42, pi1.y), Vector3(po1.x, y_gal - 0.42, po1.y), Vector3(po0.x, y_gal - 0.42, po0.y), Vector3.DOWN)
		# (Inner fascia & gilt moldings are handled by the continuous 360-deg gallery ring entablature in _build_inner_black_columns -> zero Z-fighting!)

		# Walkable floor collider for Upper Gallery
		k.sol_floor(PackedVector2Array([pi0, po0, po1, pi1]), y_gal, 0.44)

	# Continuous 360-deg Carved White Marble Gallery Balustrade & Spun-Gold Handrail along inner edge (R = 11.17 m)
	# Runs smoothly even across stairhead bays since sweeping stairs stay cleanly outside at R = 11.85..14.38 m!
	for j in n_seg:
		var a0 := TAU * float(j) / float(n_seg)
		var a1 := TAU * float(j + 1) / float(n_seg)
		var d0 := Vector2(cos(a0), sin(a0))
		var d1 := Vector2(cos(a1), sin(a1))
		var rb := Plan.R_GALLERY_IN + 0.12
		var b0 := Vector3(d0.x * rb, y_gal, d0.y * rb)
		var b1 := Vector3(d1.x * rb, y_gal, d1.y * rb)
		k.tube("cal", PackedVector3Array([b0 + Vector3(0.0, 0.12, 0.0), b1 + Vector3(0.0, 0.12, 0.0)]), 0.07, 6)
		k.tube("cal", PackedVector3Array([b0 + Vector3(0.0, 0.94, 0.0), b1 + Vector3(0.0, 0.94, 0.0)]), 0.07, 6)
		k.tube("gilt", PackedVector3Array([b0 + Vector3(0.0, 1.04, 0.0), b1 + Vector3(0.0, 1.04, 0.0)]), 0.036, 6)
		for m in 3:
			var bp := b0.lerp(b1, (float(m) + 0.5) / 3.0)
			k.tube("cal", PackedVector3Array([bp + Vector3(0.0, 0.12, 0.0), bp + Vector3(0.0, 0.94, 0.0)]), 0.032, 6)
		# Balustrade safety collider
		var s_in := Vector3(-d0.x, 0.0, -d0.y) * 0.08
		k.sol_hull(PackedVector3Array([
			b0 + s_in, b0 - s_in, b1 + s_in, b1 - s_in,
			b0 + s_in + Vector3(0, 1.08, 0), b0 - s_in + Vector3(0, 1.08, 0),
			b1 + s_in + Vector3(0, 1.08, 0), b1 - s_in + Vector3(0, 1.08, 0)
		]))


static func _build_skylight_dome_and_oculus(k: Bd) -> void:
	# THE SIGNATURE 32-GORE TURQUOISE & CRYSTAL SKYLIGHT DOME (Y = +24.85 -> +41.05 m)!
	# 16 Solid Gores (exterior: glazed turquoise Zsolnay tile `turq.dome`; interior: luminous Calacatta `cal.p`
	# with every 4th solid gore on N/S/E/W axes in dramatic veined Nero black `blk.p` per PLEASURE-DOME.md!)
	# alternating with 16 Ribbed Crystal Skylight Glass Gores (`skylight`), framed by 32 sweeping spun-gold ribs!
	var y_spr := Plan.Y_SPRINGING
	var y_oc := Plan.Y_OCULUS
	var h_dome := y_oc - y_spr
	var r_in := Plan.R_ROTUNDA_IN
	var r_out := Plan.R_ROTUNDA_OUT - 0.55  # 15.50 m exterior dome springing -> 0.70 m structural dome thickness at springing!
	var r_oc_in := 2.45
	var r_oc_out := 2.82
	var n_gores := Plan.DOME_GORES
	var rows := 18
	var sub := 3

	var dome_r := func(r0: float, r1: float, t: float) -> Vector2:
		# Graceful Persian pointed-dome curve closing cleanly onto the oculus ring (r1)
		var q := t * PI * 0.5
		var rr := lerpf(r1, r0, pow(cos(q), 0.88))
		var yy := y_spr + h_dome * sin(q)
		return Vector2(rr, yy)

	for g in n_gores:
		var a0 := TAU * float(g) / float(n_gores)
		var a1 := TAU * float(g + 1) / float(n_gores)
		var is_solid := (g % 2 == 0)

		if is_solid:
			# Interior lining: 3 white Calacatta to 1 dramatic black Nero accent gore on cardinal axes!
			var in_key := "blk.p" if (g % 8 == 0) else "cal.p"
			var rows_ext: Array = []
			var rows_int: Array = []
			var cheek0_ext := PackedVector3Array()
			var cheek0_int := PackedVector3Array()
			var cheek1_ext := PackedVector3Array()
			var cheek1_int := PackedVector3Array()
			for j in rows + 1:
				var t := float(j) / float(rows)
				var pe: Vector2 = dome_r.call(r_out, r_oc_out, t)
				var pi: Vector2 = dome_r.call(r_in, r_oc_in, t)
				var re := PackedVector3Array()
				var ri := PackedVector3Array()
				for i in sub + 1:
					var a := lerpf(a0, a1, float(i) / float(sub))
					re.append(Vector3(cos(a) * pe.x, pe.y, sin(a) * pe.x))
					ri.append(Vector3(cos(a) * pi.x, pi.y, sin(a) * pi.x))
				rows_ext.append(re)
				rows_int.append(ri)
				cheek0_ext.append(re[0])
				cheek0_int.append(ri[0])
				cheek1_ext.append(re[sub])
				cheek1_int.append(ri[sub])
			# Exterior glazed turquoise tile gore
			k.sheet("turq.dome", rows_ext, false, -1.0)
			# Interior veined white/black marble gore
			k.sheet(in_key, rows_int, false, 1.0)
			# Solid architectural gore edge cheeks so glass-to-stone transitions show true masonry thickness!
			k.rule("cal", cheek0_int, cheek0_ext, 1.0, false, 0.7)
			k.rule("cal", cheek1_ext, cheek1_int, 1.0, false, 0.7)
		else:
			# Ribbed Crystal Skylight Glass Gore spanning midway between solid ribs!
			var rows_gl: Array = []
			for j in rows + 1:
				var t := float(j) / float(rows)
				var pm: Vector2 = dome_r.call((r_in + r_out) * 0.5, (r_oc_in + r_oc_out) * 0.5, t)
				var rg := PackedVector3Array()
				for i in sub + 1:
					var a := lerpf(a0, a1, float(i) / float(sub))
					rg.append(Vector3(cos(a) * pm.x, pm.y, sin(a) * pm.x))
				rows_gl.append(rg)
			k.sheet("skylight", rows_gl, false, 1.0)

		# Sweeping Spun-Gold Exterior & Interior Structural Ribs along every gore seam (32 ribs!)
		var rib_ext := PackedVector3Array()
		var rib_int := PackedVector3Array()
		for j in rows + 1:
			var t := float(j) / float(rows)
			var pe: Vector2 = dome_r.call(r_out + 0.08, r_oc_out + 0.05, t)
			var pi: Vector2 = dome_r.call(r_in - 0.08, r_oc_in - 0.05, t)
			rib_ext.append(Vector3(cos(a0) * pe.x, pe.y, sin(a0) * pe.x))
			rib_int.append(Vector3(cos(a0) * pi.x, pi.y, sin(a0) * pi.x))
		k.tube("gilt", rib_ext, 0.11, 6, true)
		k.tube("gilt", rib_int, 0.095, 6, true)

	# Horizontal gilded structural purlin rings bracing the 16 crystal glass gores at 3 elevations
	for t_ring: float in [0.25, 0.52, 0.78]:
		var pm: Vector2 = dome_r.call((r_in + r_out) * 0.5, (r_oc_in + r_oc_out) * 0.5, t_ring)
		var ring_pts := PackedVector3Array()
		for j in 65:
			var a := TAU * float(j) / 64.0
			ring_pts.append(Vector3(cos(a) * pm.x, pm.y, sin(a) * pm.x))
		k.tube("gilt", ring_pts, 0.06, 6)

	# ---- Glazed Oculus Lantern Drum, Turquoise Mini-Cupola & Soaring Gilded Finial Spire (Y = +41.05..+48.60 m) ----
	k.lathe("gilt", PackedVector2Array([
		Vector2(r_oc_out + 0.22, y_oc - 0.18), Vector2(r_oc_out + 0.26, y_oc + 0.25),
		Vector2(r_oc_in - 0.16, y_oc + 0.25), Vector2(r_oc_in - 0.16, y_oc - 0.18)
	]), 48)
	# 16 slender gilt lantern colonnettes & crystal oculus cylinder
	for j in 16:
		var a := TAU * float(j) / 16.0
		var cp := Vector3(cos(a) * (r_oc_in + 0.12), y_oc + 0.22, sin(a) * (r_oc_in + 0.12))
		k.tube("gilt", PackedVector3Array([cp, cp + Vector3(0.0, 2.35, 0.0)]), 0.075, 6)
	k.lathe("skylight", PackedVector2Array([Vector2(r_oc_in + 0.04, y_oc + 0.22), Vector2(r_oc_in + 0.04, y_oc + 2.55)]), 32, 0.0, TAU, false)
	k.lathe("gilt", PackedVector2Array([Vector2(r_oc_out + 0.15, y_oc + 2.50), Vector2(r_oc_out + 0.24, y_oc + 2.72), Vector2(r_oc_in - 0.1, y_oc + 2.72)]), 32)
	# Miniature turquoise onion crown dome over oculus + gilded spoked rosette wheel inside + soaring spun-gold lotus spire!
	k.dome(["turq.dome"], Vector3(0.0, y_oc + 2.70, 0.0), Bd.dome_prof("onion", r_oc_out * 0.92, 2.45, 10), 16, {"rib": "gilt", "rw": 0.05})
	k.flat("skylight", Bd.ring(24, r_oc_in), y_oc + 2.66, false)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, y_oc + 0.28, 0.0)))
	k.put(k.wheel_part("gilt", 8, 0.18), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * (r_oc_in - 0.12)), Vector3.ZERO))
	k.pop()
	k.tube("gilt", PackedVector3Array([Vector3(0.0, y_oc + 5.05, 0.0), Vector3(0.0, Plan.Y_FINIAL_TOP, 0.0)]), [0.16, 0.025], 10, true)
	k.ball("gilt", Vector3(0.0, y_oc + 5.65, 0.0), 0.48, 14)
	k.ball("gilt", Vector3(0.0, y_oc + 6.45, 0.0), 0.30, 12)
	k.ball("lamp.beacon", Vector3(0.0, y_oc + 7.25, 0.0), 0.20, 10)


static func _build_chandelier_and_furnishings(k: Bd) -> void:
	var yd := Plan.Y_PODIUM
	var y_gal := Plan.Y_GALLERY

	# 1. Monumental 3-Tier Electrified Crystal-and-Gold Chandelier hung from oculus crown straight over the mirror-pool!
	var chand := k.chandelier_part(3.95, Plan.Y_OCULUS + 2.65 - 17.85)
	k.put(chand, Transform3D(Basis.IDENTITY, Vector3(0.0, 17.85, 0.0)))

	# 2. Four Airy Gnarled Olive / Courtyard Citrus Trees in Stepped Black Marble Planters (R = 8.45 m, cleanly inside the R = 11.15 m colonnade!)
	var ptree := k.planter_tree_part("blk.p", 4.5, 42)
	for a_deg: float in [45.0, 135.0, 225.0, 315.0]:
		var a := deg_to_rad(a_deg)
		k.put(ptree, Transform3D(Basis(Vector3.UP, a + 0.7), Vector3(cos(a) * 8.45, Plan.Y_POOL_FLOOR + 0.17, sin(a) * 8.45)))

	# 3. Ground Floor Monolithic White Marble Feast Tables (ref 01) & Royal Divans (ref 10)
	var tbl := k.feast_table(2.35, 1.02, 0.84, true)
	var divan := k.royal_divan(2.55, 1.02, 0.50, "silk.wh", "silk.tq")
	var divan_go := k.royal_divan(2.35, 0.96, 0.48, "silk.wh", "silk.go")
	# Ground-level royal viewing divans & banquet tables facing the central pool on North & West/East bays
	k.put(tbl, Transform3D(Basis.IDENTITY, Vector3(0.0, yd, -12.1)))
	k.put(divan, Transform3D(Basis.IDENTITY, Vector3(0.0, yd, -13.5)))
	for sx: float in [-1.0, 1.0]:
		k.put(tbl, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(sx * 7.85, Plan.Y_POOL_FLOOR + 0.17, 0.0)))
		k.put(divan_go, Transform3D(Basis(Vector3.UP, sx * PI * 0.5), Vector3(sx * 9.35, Plan.Y_POOL_FLOOR + 0.17, 0.0)))

	# 4. Upper Ring Gallery Royal Feast Tables, Silk-Bolstered Divans & Electrified Gilt Torchères (Y = +17.05 m)!
	for a_deg: float in [90.0, 60.0, 120.0, 30.0, 150.0, -90.0, -120.0, -60.0]:
		var a := deg_to_rad(a_deg)
		var pos_t := Vector3(cos(a) * 12.75, y_gal, sin(a) * 12.75)
		k.put(tbl, Transform3D(Basis(Vector3.UP, -a - PI * 0.5), pos_t))
		var pos_d := Vector3(cos(a) * 13.95, y_gal, sin(a) * 13.95)
		k.put(divan if (int(absf(a_deg)) % 60 == 0) else divan_go, Transform3D(Basis(Vector3.UP, -a - PI * 0.5), pos_d))

	# Upper Gallery Electrified Gold Lamp Standards between arched windows
	var tor_nm := "gallery_torchere"
	if not k.has_part(tor_nm):
		var tp := k.bd_piece(tor_nm, 160.0)
		tp.prism("blk.p", Bd.ring(8, 0.28), 0.0, 0.22)
		tp.tube("gilt", PackedVector3Array([Vector3(0.0, 0.22, 0.0), Vector3(0.0, 2.35, 0.0)]), 0.045, 8)
		tp.ball("lamp.amber", Vector3(0.0, 2.62, 0.0), 0.20, 10, 1.35)
		tp.sol_cyl(Vector3.ZERO, 0.25, 2.5)
	for j in 12:
		var a := TAU * float(j) / 12.0 + PI / 12.0
		var deg := rad_to_deg(wrapf(a, -PI, PI))
		if (deg < -144.0 and deg > -180.0) or (deg > -36.0 and deg < 0.0):
			continue
		k.put(tor_nm, Transform3D(Basis.IDENTITY, Vector3(cos(a) * 12.15, y_gal, sin(a) * 12.15)))
