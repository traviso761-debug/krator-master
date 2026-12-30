extends "res://citadel/cd_kit.gd"
## THE PLEASURE DOME OF THE BAY — BESPOKE ARCHITECTURAL MASONRY KIT
## Extends cd_kit.gd (which extends sn_kit.gd) with zero-overlap radial wedge voussoirs,
## stacked-slat see-through sea-gate arch tunnels (ref 11), fluted orb pedestals (ref 08),
## black-and-gold fretwork grille doors (ref 08), tall cusped window tracery (ref 10),
## 3-tier electrified crystal chandeliers (ref 05), sculptural sweeping curved stairs (refs 04 & 05),
## Greek-key marble runner strips (ref 06), marble feast tables (ref 01), and gnarled planter trees (ref 04).

const Bd := preload("res://bay_dome/bd_kit.gd")


func bd_piece(nm: String, far := 0.0) -> Bd:
	if not parts.has(nm):
		parts[nm] = Bd.new()
		part_far[nm] = far
	return parts[nm]


## Helper: lay a Greek-key marble runner strip between points `a` and `b` on floor `y` with exact UV.x in [0..1]
## across width `w` and UV.y in metres along length!
func runner_strip(key: String, a: Vector2, b: Vector2, y: float, w: float) -> void:
	var d := b - a
	var L := d.length()
	if L < 0.05:
		return
	var fwd := d / L
	var side := Vector2(-fwd.y, fwd.x) * (w * 0.5)
	var bf := buf(key)
	var base := bf.v.size()
	var N := (xf.basis * Vector3.UP).normalized()
	var T := (xf.basis * Vector3(side.x, 0.0, side.y)).normalized()
	var p0 := a - side
	var p1 := a + side
	var p2 := b + side
	var p3 := b - side
	var pts := [Vector3(p0.x, y, p0.y), Vector3(p1.x, y, p1.y), Vector3(p2.x, y, p2.y), Vector3(p3.x, y, p3.y)]
	var uvs := [Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, L), Vector2(0.0, L)]
	for j in 4:
		bf.v.append(xf * (pts[j] as Vector3))
		bf.n.append(N)
		bf.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
		bf.u.append(uvs[j])
	var cw := (bf.v[base + 1] - bf.v[base]).cross(bf.v[base + 2] - bf.v[base]).dot(N) < 0.0
	bf.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3] if cw else [base, base + 2, base + 1, base, base + 3, base + 2]))


## True trapezoidal radial wedge voussoirs in the current wall frame (x along wall, y up, z out).
## Draws an arched ring of `n_blocks` alternating keys (e.g. ["cal","cal","blk"] for 2:1 or ["cal","blk"] for checker)
## with depth z_front..z_back, optional elliptical flattening `y_scale`, and thin spun-gold inner/outer rim fillets!
func wedge_voussoirs(keys: Array, cx: float, y_spring: float, r_in: float, r_out: float, z_front: float, z_back: float, n_blocks: int, pointed := 0.14, gold := "gilt", phase := 0, y_scale := 1.0) -> void:
	for j in n_blocks:
		var a0 := PI * float(j) / float(n_blocks)
		var a1 := PI * float(j + 1) / float(n_blocks)
		var p_in0 := _arch_pt(cx, y_spring, r_in, a0, pointed, y_scale)
		var p_in1 := _arch_pt(cx, y_spring, r_in, a1, pointed, y_scale)
		var p_out0 := _arch_pt(cx, y_spring, r_out, a0, pointed, y_scale)
		var p_out1 := _arch_pt(cx, y_spring, r_out, a1, pointed, y_scale)
		var key := str(keys[(j + phase) % keys.size()])
		# Front face (+z)
		quad(key, Vector3(p_in0.x, p_in0.y, z_front), Vector3(p_in1.x, p_in1.y, z_front), Vector3(p_out1.x, p_out1.y, z_front), Vector3(p_out0.x, p_out0.y, z_front), Vector3.BACK)
		# Back face (-z)
		quad(key, Vector3(p_in1.x, p_in1.y, z_back), Vector3(p_in0.x, p_in0.y, z_back), Vector3(p_out0.x, p_out0.y, z_back), Vector3(p_out1.x, p_out1.y, z_back), Vector3.FORWARD)
		# Intrados (inner underside facing arch center)
		var t_in := (p_in1 - p_in0).normalized()
		var n_in := Vector3(t_in.y, -t_in.x, 0.0)
		quad(key, Vector3(p_in0.x, p_in0.y, z_front), Vector3(p_in0.x, p_in0.y, z_back), Vector3(p_in1.x, p_in1.y, z_back), Vector3(p_in1.x, p_in1.y, z_front), n_in)
		# Extrados (outer rim)
		var t_out := (p_out1 - p_out0).normalized()
		var n_out := Vector3(-t_out.y, t_out.x, 0.0)
		quad(key, Vector3(p_out0.x, p_out0.y, z_front), Vector3(p_out1.x, p_out1.y, z_front), Vector3(p_out1.x, p_out1.y, z_back), Vector3(p_out0.x, p_out0.y, z_back), n_out)

	if gold != "":
		var inner_pts := PackedVector3Array()
		var outer_pts := PackedVector3Array()
		for j in n_blocks + 1:
			var a := PI * float(j) / float(n_blocks)
			var pi := _arch_pt(cx, y_spring, r_in - 0.012, a, pointed, y_scale)
			var po := _arch_pt(cx, y_spring, r_out + 0.012, a, pointed, y_scale)
			inner_pts.append(Vector3(pi.x, pi.y, z_front + 0.015))
			outer_pts.append(Vector3(po.x, po.y, z_front + 0.015))
		tube(gold, inner_pts, 0.028, 6, true)
		tube(gold, outer_pts, 0.032, 6, true)


## Solid architectural masonry spandrels filling cleanly between an elliptical/pointed arch extrados
## and a horizontal upper beam `y_top` so gallery & colonnade arcades carry load solidly with zero floating gaps!
func arch_spandrels(key: String, x_left: float, x_right: float, cx: float, y_spring: float, y_top: float, r_out: float, z_front: float, z_back: float, n_seg := 16, pointed := 0.0, y_scale := 1.0) -> void:
	for j in n_seg:
		var a0 := PI * float(j) / float(n_seg)
		var a1 := PI * float(j + 1) / float(n_seg)
		var p0 := _arch_pt(cx, y_spring, r_out, a0, pointed, y_scale)
		var p1 := _arch_pt(cx, y_spring, r_out, a1, pointed, y_scale)
		var ya := minf(p0.y, y_top - 0.01)
		var yb := minf(p1.y, y_top - 0.01)
		quad(key, Vector3(p0.x, ya, z_front), Vector3(p1.x, yb, z_front), Vector3(p1.x, y_top, z_front), Vector3(p0.x, y_top, z_front), Vector3.BACK)
		quad(key, Vector3(p1.x, yb, z_back), Vector3(p0.x, ya, z_back), Vector3(p0.x, y_top, z_back), Vector3(p1.x, y_top, z_back), Vector3.FORWARD)
	# Haunch piers from x_left -> cx - r_out and cx + r_out -> x_right
	if cx - r_out > x_left + 0.02:
		bx(key, x_left, y_spring, z_back, cx - r_out + 0.02, y_top, z_front)
	if x_right > cx + r_out + 0.02:
		bx(key, cx + r_out - 0.02, y_spring, z_back, x_right, y_top, z_front)


static func _arch_pt(cx: float, ys: float, r: float, a: float, pointed: float, y_scale := 1.0) -> Vector2:
	# Smooth Persian pointed-arch / elliptical lift; clamp sin(a) >= 0 to prevent float32 NaN at a=PI
	var s := maxf(0.0, sin(a))
	var lift := (1.0 + pointed * pow(s, 1.6)) * y_scale
	return Vector2(cx - cos(a) * r, ys + s * r * lift)


## Fluted white marble pedestal topped with a gleaming veined black marble orb (ref 08).
func orb_pedestal(h_ped := 1.25, r_ped := 0.42, r_orb := 0.44) -> String:
	var nm := "orb_ped_%d_%d" % [int(h_ped * 100), int(r_orb * 100)]
	if has_part(nm):
		return nm
	var p := bd_piece(nm, 160.0)
	# Stepped black & white plinth base
	p.prism("blk", ring(16, r_ped * 1.32), 0.0, 0.14)
	p.prism("cal", ring(16, r_ped * 1.20), 0.14, 0.24)
	p.lathe("gilt", PackedVector2Array([Vector2(r_ped * 1.16, 0.24), Vector2(r_ped * 1.20, 0.27), Vector2(r_ped * 1.04, 0.30)]), 24)
	# Fluted white marble drum shaft
	p.loft("cal", [
		[fluted(r_ped, 20, 0.08), 0.29],
		[fluted(r_ped * 0.96, 20, 0.08), h_ped - 0.18],
	])
	# Capital necking, black collar & spun-gold rim
	p.lathe("gilt", PackedVector2Array([Vector2(r_ped * 0.98, h_ped - 0.18), Vector2(r_ped * 1.08, h_ped - 0.14), Vector2(r_ped * 1.04, h_ped - 0.10)]), 24)
	p.prism("cal", ring(24, r_ped * 1.18), h_ped - 0.10, h_ped - 0.03)
	p.prism("blk.p", ring(24, r_ped * 1.22), h_ped - 0.03, h_ped + 0.03)
	p.lathe("gilt", PackedVector2Array([Vector2(r_orb * 0.42, h_ped + 0.03), Vector2(r_orb * 0.48, h_ped + 0.07), Vector2(r_orb * 0.36, h_ped + 0.11)]), 20)
	# Glossy black marble orb
	p.ball("blk.p", Vector3(0.0, h_ped + 0.07 + r_orb, 0.0), r_orb, 22)
	p.sol_cyl(Vector3.ZERO, r_ped * 1.25, h_ped + r_orb * 1.8)
	return nm


## Stacked-slat receding see-through arch frame (ref 11) — used for the Submerged Sea-Gate tunnel!
## Built in local space: centered on X=0, base at Y=0, thickness along Z [-dz/2..+dz/2].
func slat_arch_frame(w_outer: float, w_inner: float, h_spring: float, h_total: float, dz := 0.42, n_slats := 26) -> String:
	var nm := "slat_arch_%d_%d_%d" % [int(w_outer * 10), int(w_inner * 10), n_slats]
	if has_part(nm):
		return nm
	var p := bd_piece(nm, 180.0)
	var slat_h := (h_total / float(n_slats)) * 0.56
	var r_arch := w_inner * 0.5
	var arch_h := maxf(0.5, h_total - h_spring)
	for j in n_slats:
		var y0 := float(j) / float(n_slats) * h_total
		var y1 := y0 + slat_h
		var ym := (y0 + y1) * 0.5
		# Alternate white Calacatta with occasional dark marble accent slats (2:1 white over black)
		var mat_k := "cal" if (j % 3 != 2) else "blk"
		if ym < h_spring:
			# Left and right stepped jamb slats
			var x_out := w_outer * 0.5
			var x_in := w_inner * 0.5
			p.bx(mat_k, -x_out, y0, -dz * 0.5, -x_in, y1, dz * 0.5, 0.015)
			p.bx(mat_k, x_in, y0, -dz * 0.5, x_out, y1, dz * 0.5, 0.015)
		else:
			var t := clampf((ym - h_spring) / arch_h, 0.0, 1.0)
			if t < 0.86:
				var x_in := r_arch * sqrt(maxf(0.0, 1.0 - t * t))
				var x_out := lerpf(w_outer * 0.5, w_outer * 0.42, t)
				if x_in > 0.12:
					p.bx(mat_k, -x_out, y0, -dz * 0.5, -x_in, y1, dz * 0.5, 0.015)
					p.bx(mat_k, x_in, y0, -dz * 0.5, x_out, y1, dz * 0.5, 0.015)
				else:
					p.bx(mat_k, -x_out, y0, -dz * 0.5, x_out, y1, dz * 0.5, 0.015)
			else:
				var x_out := lerpf(w_outer * 0.42, w_outer * 0.30, (t - 0.86) / 0.14)
				p.bx(mat_k, -x_out, y0, -dz * 0.5, x_out, y1, dz * 0.5, 0.015)
	# Vertical gilt tie-rods threading through the stacked slats (ref 11!)
	for sx: float in [-1.0, 1.0]:
		var rx := sx * (w_inner * 0.5 + (w_outer - w_inner) * 0.25)
		p.tube("gilt", PackedVector3Array([Vector3(rx, 0.0, 0.0), Vector3(rx, h_spring + arch_h * 0.72, 0.0)]), 0.025, 8)
	p.sol_box(-w_outer * 0.5, 0.0, -dz * 0.5, -w_inner * 0.5, h_spring, dz * 0.5)
	p.sol_box(w_inner * 0.5, 0.0, -dz * 0.5, w_outer * 0.5, h_spring, dz * 0.5)
	return nm


## Pierced black-and-gold fretwork grille double door leaf (ref 08).
## Hinge at local X = 0, spans X in [0..w] (or [-w..0] when mirrored), height [0..h].
func build_grille_leaf(w: float, h: float, thick := 0.10) -> void:
	var ht := thick * 0.5
	# Outer black lacquer stile & rail frame
	bx("lacq.k", 0.0, 0.0, -ht, 0.14, h, ht, 0.008)
	bx("lacq.k", w - 0.14, 0.0, -ht, w, h, ht, 0.008)
	bx("lacq.k", 0.14, 0.0, -ht, w - 0.14, 0.22, ht, 0.008)
	bx("lacq.k", 0.14, h - 0.18, -ht, w - 0.14, h, ht, 0.008)
	# Gold trim molding outlining the leaf
	bx("gilt", 0.13, 0.20, -ht - 0.01, w - 0.13, 0.24, ht + 0.01, 0.005)
	bx("gilt", 0.13, h - 0.20, -ht - 0.01, w - 0.13, h - 0.16, ht + 0.01, 0.005)
	bx("gilt", 0.12, 0.20, -ht - 0.01, 0.16, h - 0.16, ht + 0.01, 0.005)
	bx("gilt", w - 0.16, 0.20, -ht - 0.01, w - 0.12, h - 0.16, ht + 0.01, 0.005)
	# Vertical & stepped Art-Deco / Xanadui geometric gold grille bars (ref 08)
	for j in range(1, 5):
		var gx := lerpf(0.18, w - 0.18, float(j) / 5.0)
		bx("gilt", gx - 0.018, 0.22, -ht * 0.55, gx + 0.018, h - 0.18, ht * 0.55)
	for k in range(1, 6):
		var gy := lerpf(0.55, h - 0.55, float(k) / 6.0)
		bx("gilt", 0.16, gy - 0.018, -ht * 0.55, w - 0.16, gy + 0.018, ht * 0.55)
	# Upper diagonal fret diamond inside arch top
	var ym := h * 0.78
	var xm := w * 0.5
	var r_d := minf(w * 0.34, 0.52)
	var dpts := PackedVector3Array([
		Vector3(xm, ym - r_d, 0.0), Vector3(xm + r_d, ym, 0.0),
		Vector3(xm, ym + r_d, 0.0), Vector3(xm - r_d, ym, 0.0), Vector3(xm, ym - r_d, 0.0)
	])
	tube("gilt", dpts, 0.024, 6, true)
	# Central hammered-gold medallion half-boss near lock stile
	lathe_z("gbeat", Vector3(w - 0.16, h * 0.44, 0.0), 0.34, 0.075, 20, true)
	lathe_z("gilt", Vector3(w - 0.16, h * 0.44, 0.04), 0.20, 0.055, 16, true)


## Tall arched panoramic lake window tracery with slender black iron glazing bars & upper rose/cusp (ref 10).
## Built in local wall frame: centered on X=0, sill Y=0, width w, height h, thickness z in [-0.14..+0.14].
func tall_window_tracery(w: float, h: float, mullions := 3, transoms := 5) -> String:
	var nm := "win_tr_%d_%d_%d" % [int(w * 10), int(h * 10), mullions]
	if has_part(nm):
		return nm
	var p := bd_piece(nm, 220.0)
	var hw := w * 0.5
	var ys := h - hw * 1.02
	# Glass sheet inside window
	var win_poly := outline("persian", w - 0.08, h - 0.04, 10)
	p.plate("win.glass", win_poly, 0.0)
	# Outer black iron frame along arch perimeter
	var frame3 := PackedVector3Array()
	for pt: Vector2 in win_poly:
		frame3.append(Vector3(pt.x, pt.y, 0.0))
	p.tube("iron.k", frame3, 0.042, 6, true)
	# Slender black vertical mullions (ref 10)
	for j in range(1, mullions + 1):
		var x := lerpf(-hw + 0.08, hw - 0.08, float(j) / float(mullions + 1))
		var top_y := ys + sqrt(maxf(0.0, hw * hw - x * x)) * 1.02
		p.bx("iron.k", x - 0.022, 0.02, -0.04, x + 0.022, top_y, 0.04)
	# Horizontal slender glazing bars
	for k in range(1, transoms + 1):
		var y := lerpf(0.25, ys, float(k) / float(transoms + 1))
		p.bx("iron.k", -hw + 0.04, y - 0.016, -0.032, hw - 0.04, y + 0.016, 0.032)
	# Upper gothic/Moorish cusped rosette oculus in arch tympanum + thin gold inner ring!
	var r_rose := hw * 0.42
	var yc := ys + hw * 0.46
	var rose_pts := PackedVector3Array()
	for j in 21:
		var a := TAU * float(j) / 20.0
		rose_pts.append(Vector3(cos(a) * r_rose, yc + sin(a) * r_rose, 0.0))
	p.tube("iron.k", rose_pts, 0.026, 6)
	var rose_g := PackedVector3Array()
	for j in 17:
		var a := TAU * float(j) / 16.0
		rose_g.append(Vector3(cos(a) * (r_rose * 0.65), yc + sin(a) * (r_rose * 0.65), 0.0))
	p.tube("gilt", rose_g, 0.015, 6)
	# Six spokes in upper rose
	for j in 6:
		var a := TAU * float(j) / 6.0
		p.tube("iron.k", PackedVector3Array([Vector3(0.0, yc, 0.0), Vector3(cos(a) * r_rose, yc + sin(a) * r_rose, 0.0)]), 0.016, 5)
	return nm


## Monumental 3-tier Electrified Crystal-and-Gold Chandelier (ref 05).
## Origin at bottom finial of chandelier; chain rises up to `chain_h` above origin!
func chandelier_part(r_main := 3.8, chain_h := 22.0) -> String:
	var nm := "chandelier_%d" % int(r_main * 10)
	if has_part(nm):
		return nm
	var p := bd_piece(nm, 260.0)
	# Central gilt suspension chain + ceiling boss
	p.tube("gilt", PackedVector3Array([Vector3(0.0, 0.3, 0.0), Vector3(0.0, chain_h, 0.0)]), 0.055, 8)
	for j in 16:
		var cy := lerpf(3.8, chain_h - 0.8, float(j) / 15.0)
		p.ball("gilt", Vector3(0.0, cy, 0.0), 0.11, 10)
	# Sculpted crystal & gold lower finial drop
	p.lathe("gilt", PackedVector2Array([
		Vector2(0.0, -0.45), Vector2(0.14, -0.15), Vector2(0.28, 0.20),
		Vector2(0.18, 0.55), Vector2(0.42, 1.05), Vector2(0.22, 1.45), Vector2(0.10, 3.6)
	]), 20)
	p.ball("lamp.crys", Vector3(0.0, -0.58, 0.0), 0.22, 12)

	# Three dramatic concentric crystal & gold tiers: [radius, y, n_bulbs, n_chains]
	var tiers := [
		[r_main * 0.55, 0.85, 16, 8],
		[r_main, 2.05, 32, 12],
		[r_main * 0.68, 3.45, 20, 8],
	]
	for t_rec: Array in tiers:
		var r: float = t_rec[0]
		var y: float = t_rec[1]
		var nb: int = t_rec[2]
		var nc: int = t_rec[3]
		# Double gilt structural hoop with black marble inlay band
		p.lathe("gilt", PackedVector2Array([
			Vector2(r - 0.08, y - 0.10), Vector2(r + 0.08, y - 0.10),
			Vector2(r + 0.10, y + 0.0), Vector2(r + 0.08, y + 0.12),
			Vector2(r - 0.08, y + 0.12), Vector2(r - 0.10, y + 0.0), Vector2(r - 0.08, y - 0.10)
		]), 48)
		p.lathe("blk.p", PackedVector2Array([
			Vector2(r - 0.05, y + 0.12), Vector2(r + 0.05, y + 0.12),
			Vector2(r + 0.05, y + 0.22), Vector2(r - 0.05, y + 0.22)
		]), 48)
		# Radial gilt stay rods to hub
		for j in nc:
			var a := TAU * float(j) / float(nc)
			p.tube("gilt", PackedVector3Array([Vector3(cos(a) * r, y + 0.08, sin(a) * r), Vector3(0.0, y + 2.4, 0.0)]), 0.018, 6)
		# Glowing electrified crystal pearl lamps + dangling crystal drops around hoop
		for j in nb:
			var a := TAU * (float(j) + 0.5) / float(nb)
			var bx0 := cos(a) * r
			var bz0 := sin(a) * r
			# Upright electrified pearl globe
			p.tube("gilt", PackedVector3Array([Vector3(bx0, y + 0.12, bz0), Vector3(bx0, y + 0.34, bz0)]), 0.016, 5)
			p.ball("lamp.crys", Vector3(bx0, y + 0.44, bz0), 0.13, 10, 1.35)
			# Hanging faceted crystal prism below ring
			p.ball("lamp.amber", Vector3(bx0 * 0.96, y - 0.28, bz0 * 0.96), 0.085, 8, 2.2)
	return nm


## Monolithic veined white Calacatta marble feast table (ref 01) + black lacquer tray & gilt goblets.
func feast_table(w := 2.4, d := 1.05, h := 0.86, dressed := true) -> String:
	var nm := "feast_tbl_%d_%d_%s" % [int(w * 10), int(d * 10), "d" if dressed else "p"]
	if has_part(nm):
		return nm
	var p := bd_piece(nm, 120.0)
	var hw := w * 0.5
	var hd := d * 0.5
	# Thick monolithic Calacatta slab tabletop with gold under-fillet
	p.bx("cal.p", -hw, h - 0.14, -hd, hw, h, hd, 0.016)
	p.bx("gilt", -hw + 0.03, h - 0.165, -hd + 0.03, hw - 0.03, h - 0.138, hd - 0.03, 0.004)
	# Twin sculptural fluted Calacatta & black marble pedestal legs
	for sx: float in [-1.0, 1.0]:
		var lx := sx * (hw - 0.42)
		p.bx("blk.p", lx - 0.24, 0.0, -hd * 0.72, lx + 0.24, 0.10, hd * 0.72, 0.01)
		p.bx("cal", lx - 0.18, 0.10, -hd * 0.58, lx + 0.18, h - 0.16, hd * 0.58, 0.015)
	if dressed:
		# Black lacquer centerpiece tray + gilded banquet platters + chased copper/gold wine ewer + jewel fruit bowl + goblets
		var tw := minf(0.62, hw * 0.65)
		p.bx("lacq.k", -tw, h, -0.34, tw, h + 0.042, 0.34, 0.008)
		p.bx("gilt", -tw - 0.02, h + 0.026, -0.36, tw + 0.02, h + 0.052, 0.36, 0.004)
		# Central celadon fruit bowl heaped with ruby pomegranates & golden figs/dates
		p.lathe_at("celadon", Vector2(0.0, 0.0), PackedVector2Array([Vector2(0.0, h + 0.042), Vector2(0.14, h + 0.05), Vector2(0.26, h + 0.17), Vector2(0.24, h + 0.19), Vector2(0.0, h + 0.11)]), 16)
		for fi in 6:
			var fa := TAU * float(fi) / 6.0
			p.ball("fruit.ruby" if fi % 2 == 0 else "fruit.gold", Vector3(cos(fa) * 0.11, h + 0.19 + (0.04 if fi % 3 == 0 else 0.0), sin(fa) * 0.11), 0.055, 8)
		p.ball("fruit.ruby", Vector3(0.0, h + 0.24, 0.0), 0.06, 8)
		# Tall hammered gilt wine ewer beside platter
		if hw > 0.85:
			p.lathe_at("gilt", Vector2(-tw * 0.66, -0.06), PackedVector2Array([
				Vector2(0.0, h + 0.042), Vector2(0.08, h + 0.05), Vector2(0.11, h + 0.18),
				Vector2(0.05, h + 0.30), Vector2(0.07, h + 0.38), Vector2(0.04, h + 0.40)
			]), 12)
			# Gleaming silver low sweetmeat platter on opposite side
			p.lathe_at("silver", Vector2(tw * 0.68, 0.04), PackedVector2Array([
				Vector2(0.0, h + 0.042), Vector2(0.18, h + 0.052), Vector2(0.22, h + 0.085), Vector2(0.0, h + 0.065)
			]), 14)
		# Chased golden goblets along guest places
		var g_xs := [-0.36, 0.36] if hw < 0.85 else [-0.88, -0.42, 0.42, 0.88]
		for gx: float in g_xs:
			p.lathe_at("gilt", Vector2(gx, 0.20 if gx > 0.0 else -0.20), PackedVector2Array([Vector2(0.0, h), Vector2(0.055, h + 0.01), Vector2(0.02, h + 0.09), Vector2(0.065, h + 0.20), Vector2(0.055, h + 0.21), Vector2(0.0, h + 0.14)]), 12)
	p.sol_box(-hw, 0.0, -hd, hw, h, hd)
	return nm


## Cushioned divan bench with veined marble plinth, white silk mattress piped in black, and gilded bolsters (ref 10).
func royal_divan(w := 2.6, d := 1.05, h := 0.52, cloth_key := "silk.wh", bolster_key := "silk.tq") -> String:
	var nm := "divan_%d_%s_%s" % [int(w * 10), cloth_key, bolster_key]
	if has_part(nm):
		return nm
	var p := bd_piece(nm, 110.0)
	var hw := w * 0.5
	var hd := d * 0.5
	p.bx("blk.p", -hw, 0.0, -hd, hw, 0.26, hd, 0.012)
	p.bx("gilt", -hw - 0.01, 0.24, -hd - 0.01, hw + 0.01, 0.28, hd + 0.01, 0.004)
	# Mattress cushion
	p.bx(cloth_key, -hw + 0.04, 0.27, -hd + 0.04, hw - 0.04, h, hd - 0.04, 0.06)
	# Backrest cushions
	p.bx(cloth_key, -hw + 0.06, h - 0.04, -hd + 0.04, hw - 0.06, h + 0.44, -hd + 0.26, 0.055)
	p.bx("velv.bk", -hw + 0.04, h + 0.42, -hd + 0.03, hw - 0.04, h + 0.48, -hd + 0.27, 0.015)
	# Side bolsters
	for sx: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(sx * (hw - 0.22), h + 0.14, -hd * 0.45)))
		p.lathe(bolster_key, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.13, 0.04), Vector2(0.15, 0.18), Vector2(0.15, 0.62), Vector2(0.13, 0.76), Vector2(0.0, 0.80)]), 14)
		p.pop()
	p.sol_box(-hw, 0.0, -hd, hw, h + 0.4, hd)
	return nm


## Sculptural gnarled olive/fig tree in a stepped black or white marble planter (ref 04).
func planter_tree_part(planter_key := "blk.p", tree_h := 4.4, seed_val := 11) -> String:
	var nm := "ptree_%s_%d_%d" % [planter_key, int(tree_h * 10), seed_val]
	if has_part(nm):
		return nm
	var p := bd_piece(nm, 160.0)
	# 3-step concentric veined marble planter basin with gold collar (ref 04!)
	p.lathe(planter_key, PackedVector2Array([
		Vector2(1.08, 0.0), Vector2(1.08, 0.22), Vector2(0.95, 0.24),
		Vector2(0.95, 0.44), Vector2(0.84, 0.46), Vector2(0.84, 0.68),
		Vector2(0.74, 0.70), Vector2(0.74, 0.54)
	]), 28)
	p.lathe("gilt", PackedVector2Array([Vector2(0.85, 0.65), Vector2(0.88, 0.68), Vector2(0.82, 0.71)]), 28)
	p.flat("soil.p", ring(20, 0.75), 0.60, true)

	# Sculptural gnarled twisting olive / courtyard citrus trunk + open visible multi-forked branches!
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var stem_pts := PackedVector3Array()
	var stem_r := []
	for j in 9:
		var t := float(j) / 8.0
		var ang := t * 2.1 + float(seed_val) * 0.7
		var lean := sin(t * PI) * 0.28
		stem_pts.append(Vector3(cos(ang) * lean, 0.54 + t * (tree_h * 0.54), sin(ang) * lean))
		stem_r.append(lerpf(0.20, 0.078, t))
	p.tube("bark.ol", stem_pts, stem_r, 8, true)

	# 5 primary gnarled limbs forking into secondary twigs so twisting interior architecture breathes cleanly through the crown!
	var top_p := stem_pts[stem_pts.size() - 1]
	for b in 5:
		var ba := TAU * float(b) / 5.0 + float(seed_val) * 0.4 + rng.randf_range(-0.18, 0.18)
		var br_len := rng.randf_range(0.95, 1.55)
		var br_h := rng.randf_range(0.70, 1.35)
		var start_p := stem_pts[mini(stem_pts.size() - 1, 5 + (b % 3))]
		var mid_p := start_p + Vector3(cos(ba) * br_len * 0.55, br_h * 0.58, sin(ba) * br_len * 0.55)
		var tip_p := start_p + Vector3(cos(ba) * br_len, br_h, sin(ba) * br_len)
		p.tube("bark.ol", PackedVector3Array([start_p, mid_p, tip_p]), [0.085, 0.052, 0.022], 6, true)

		# Two secondary forked twigs per primary limb
		for sub in 2:
			var sa := ba + (0.55 if sub == 0 else -0.52)
			var twig_tip := mid_p + Vector3(cos(sa) * 0.78, rng.randf_range(0.42, 0.82), sin(sa) * 0.78)
			p.tube("bark.ol", PackedVector3Array([mid_p, twig_tip]), [0.044, 0.018], 5, true)
			# Airy small irregular silver-green & sunlit-sage leaf tufts (spaced so branches read through!)
			for c in 3:
				var ca := sa + float(c) * 2.1 + rng.randf_range(-0.2, 0.2)
				var off := Vector3(cos(ca) * rng.randf_range(0.18, 0.36), rng.randf_range(-0.08, 0.24), sin(ca) * rng.randf_range(0.18, 0.36))
				var cr := rng.randf_range(0.24, 0.38)
				var fk := "fol.ol.lt" if ((b + sub + c) % 2 == 0) else "fol.ol"
				p.ball(fk, twig_tip + off, cr, 8, rng.randf_range(0.54, 0.78))
		# Outer limb tip airy tufts + delicate courtyard blossom / golden citrus notes
		for c in 3:
			var ca := ba + float(c) * 2.05
			var off := Vector3(cos(ca) * 0.30, rng.randf_range(-0.06, 0.22), sin(ca) * 0.30)
			var cr := rng.randf_range(0.26, 0.42)
			var fk := "fol.ol.lt" if (c == 0) else "fol.ol"
			p.ball(fk, tip_p + off, cr, 8, rng.randf_range(0.52, 0.74))
		# Subtle golden citrus / ivory blossom tucked in the foliage
		p.ball("fol.citrus" if b % 2 == 0 else "fol.flw", tip_p + Vector3(0.12, -0.06, 0.08), 0.075, 6)

	# Open airy upper central crown (3 small staggered puffs, zero heavy mushroom cap!)
	for u in 3:
		var ua := TAU * float(u) / 3.0 + float(seed_val)
		var up := top_p + Vector3(cos(ua) * 0.42, 1.05 + float(u) * 0.16, sin(ua) * 0.42)
		p.ball("fol.ol.lt" if u == 0 else "fol.ol", up, rng.randf_range(0.32, 0.44), 8, 0.62)
	p.sol_cyl(Vector3.ZERO, 1.05, 2.2)
	return nm


## Sculptural curved sweeping staircase rising along a circular arc inside the rotunda (refs 04 & 05)!
## Veined black marble treads (`blk.p`), thin spun-gold nosings (`gilt`), smooth curved white marble soffit underside,
## pierced white marble inner & outer balustrade cheeks (`cal`) topped with continuous gold handrails (`gilt`),
## and smooth convex-hull walk colliders so CharacterBody3D glides effortlessly from bottom to top!
func sweeping_stair(c: Vector2, r_in: float, r_out: float, y0: float, y1: float, a0: float, a1: float, n_steps: int) -> void:
	var rise := (y1 - y0) / float(n_steps)
	var da := (a1 - a0) / float(n_steps)
	var dir_s := signf(da)

	# 1. Treads & risers (veined black marble with gold nosing strips)
	for j in n_steps:
		var t0 := a0 + da * float(j)
		var t1 := a0 + da * float(j + 1)
		var yb := y0 + rise * float(j)
		var yt := yb + rise
		var p_in0 := c + Vector2(cos(t0), sin(t0)) * r_in
		var p_out0 := c + Vector2(cos(t0), sin(t0)) * r_out
		var p_in1 := c + Vector2(cos(t1), sin(t1)) * r_in
		var p_out1 := c + Vector2(cos(t1), sin(t1)) * r_out

		# Tread top (glossy veined black marble)
		quad("blk.p", Vector3(p_in0.x, yt, p_in0.y), Vector3(p_out0.x, yt, p_out0.y), Vector3(p_out1.x, yt, p_out1.y), Vector3(p_in1.x, yt, p_in1.y), Vector3.UP)
		# Riser front face (white Calacatta contrast or black with gold lip)
		var tang := Vector2(-sin(t0), cos(t0)) * (-dir_s)
		var nr := Vector3(tang.x, 0.0, tang.y)
		quad("blk", Vector3(p_in0.x, yb, p_in0.y), Vector3(p_out0.x, yb, p_out0.y), Vector3(p_out0.x, yt, p_out0.y), Vector3(p_in0.x, yt, p_in0.y), nr)
		# Thin spun-gold nosing edge along every tread lip
		var lip0 := Vector3(p_in0.x, yt - 0.022, p_in0.y) + nr * 0.015
		var lip1 := Vector3(p_out0.x, yt - 0.022, p_out0.y) + nr * 0.015
		tube("gilt", PackedVector3Array([lip0 + Vector3(0.0, 0.016, 0.0), lip1 + Vector3(0.0, 0.016, 0.0)]), 0.016, 5, true)

	# 2. Smooth curved soffit underside + continuous white marble stringer cheeks & gold handrails!
	var segs := n_steps
	var sof_in := PackedVector3Array()
	var sof_out := PackedVector3Array()
	var str_in_bot := PackedVector3Array()
	var str_in_top := PackedVector3Array()
	var str_out_bot := PackedVector3Array()
	var str_out_top := PackedVector3Array()
	var rail_in := PackedVector3Array()
	var rail_out := PackedVector3Array()

	for j in segs + 1:
		var frac := float(j) / float(segs)
		var a := lerpf(a0, a1, frac)
		var y := lerpf(y0, y1, frac)
		var ca := cos(a)
		var sa := sin(a)
		var pin := Vector3(c.x + ca * r_in, y, c.y + sa * r_in)
		var pout := Vector3(c.x + ca * r_out, y, c.y + sa * r_out)
		sof_in.append(pin - Vector3(0.0, 0.34, 0.0))
		sof_out.append(pout - Vector3(0.0, 0.34, 0.0))
		str_in_bot.append(pin - Vector3(0.0, 0.34, 0.0))
		str_in_top.append(pin + Vector3(0.0, 0.28, 0.0))
		str_out_bot.append(pout - Vector3(0.0, 0.34, 0.0))
		str_out_top.append(pout + Vector3(0.0, 0.28, 0.0))
		rail_in.append(pin + Vector3(0.0, 1.02, 0.0))
		rail_out.append(pout + Vector3(0.0, 1.02, 0.0))

	# Smooth curved soffit underneath the flight (banded white marble)
	sheet("cal", [sof_in, sof_out], false, dir_s)
	# Continuous white marble stringer ribbons on both sides
	sheet("cal", [str_in_bot, str_in_top], false, -dir_s, true)
	sheet("cal", [str_out_bot, str_out_top], false, dir_s, true)
	# Gold stringer trim & sweeping handrails
	tube("gilt", rail_in, 0.042, 8, true)
	tube("gilt", rail_out, 0.042, 8, true)
	tube("gilt", sof_in, 0.032, 6, true)

	# Fluted white marble balusters along inner & outer arcs (ref 05!)
	var bal_every := maxi(1, n_steps / 24)
	for j in range(0, segs + 1, bal_every):
		var frac := float(j) / float(segs)
		var a := lerpf(a0, a1, frac)
		var y := lerpf(y0, y1, frac)
		var p_i := Vector3(c.x + cos(a) * (r_in + 0.05), y, c.y + sin(a) * (r_in + 0.05))
		var p_o := Vector3(c.x + cos(a) * (r_out - 0.05), y, c.y + sin(a) * (r_out - 0.05))
		tube("cal", PackedVector3Array([p_i + Vector3(0.0, 0.14, 0.0), p_i + Vector3(0.0, 1.00, 0.0)]), 0.034, 6)
		tube("cal", PackedVector3Array([p_o + Vector3(0.0, 0.14, 0.0), p_o + Vector3(0.0, 1.00, 0.0)]), 0.034, 6)

	# Sculpted newel posts at foot of stair with black marble finials
	for rr: float in [r_in + 0.05, r_out - 0.05]:
		var p_newel := Vector3(c.x + cos(a0) * rr, y0, c.y + sin(a0) * rr)
		push(Transform3D(Basis.IDENTITY, p_newel))
		lathe("cal", PackedVector2Array([Vector2(0.14, 0.0), Vector2(0.14, 0.16), Vector2(0.10, 0.24), Vector2(0.09, 1.02), Vector2(0.13, 1.08), Vector2(0.13, 1.15)]), 14)
		ball("blk.p", Vector3(0.0, 1.26, 0.0), 0.12, 12)
		pop()

	# Smooth convex-hull walk ramp colliders (slices <= 8 deg so CharacterBody3D never catches!) + inner rail guard
	var m := maxi(6, ceili(absf(a1 - a0) / deg_to_rad(8.0)))
	for i in m:
		var f0 := float(i) / float(m)
		var f1 := float(i + 1) / float(m)
		var t0 := lerpf(a0, a1, f0)
		var t1 := lerpf(a0, a1, f1)
		var ya := lerpf(y0, y1, f0)
		var yb := lerpf(y0, y1, f1)
		var pts := PackedVector3Array()
		for rr: float in [r_in + 0.04, r_out - 0.04]:
			var p0 := c + Vector2(cos(t0), sin(t0)) * rr
			var p1 := c + Vector2(cos(t1), sin(t1)) * rr
			pts.append(Vector3(p0.x, ya + 0.04, p0.y))
			pts.append(Vector3(p0.x, ya - 0.36, p0.y))
			pts.append(Vector3(p1.x, yb + 0.04, p1.y))
			pts.append(Vector3(p1.x, yb - 0.36, p1.y))
		sol_hull(pts)
		# Inner balustrade guard collider
		var gpts := PackedVector3Array()
		for dr: float in [-0.05, 0.06]:
			var p0 := c + Vector2(cos(t0), sin(t0)) * (r_in + dr)
			var p1 := c + Vector2(cos(t1), sin(t1)) * (r_in + dr)
			gpts.append(Vector3(p0.x, ya, p0.y))
			gpts.append(Vector3(p0.x, ya + 1.05, p0.y))
			gpts.append(Vector3(p1.x, yb, p1.y))
			gpts.append(Vector3(p1.x, yb + 1.05, p1.y))
		sol_hull(gpts)
