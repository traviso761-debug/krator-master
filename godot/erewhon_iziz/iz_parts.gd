extends RefCounted
## HERO ARCHITECTURAL PARTS & CANONICAL IZIZ PROPS LIBRARY (`iz_parts.gd`).
## Built to Citadel & The Black Ninth Craft Standard:
##   - Solid collided geometry on all walkable-floor props (LookAudit insides = 0!)
##   - Zero English text anywhere in 3D (pure geometric Izani straight-cut bars & Sun-and-Orb reliefs!)
##   - Bold high-contrast brass suspension rods/rings on chandeliers (zero floating fixtures!)
##   - Four-pane glass vitrines via kit.glass_vitrine() (zero alpha self-sorting!)
##   - Canonical iz_six_wheeler Courier, iz_catulus survey drone on hydraulic cradle, Twins 3.5x3.2 m
##     orange choke-gauge, Vinzenda IX bust lararium w/ victory laurel, ribbed verdigris-copper dome,
##     crater map table, Quiet-Copy optical bench, repaired Ancient radio, heliograph & 0.5 t pouch cage!


## 1. Straight-cut 27-letter Izani geometric frieze & Sun-and-Orb relief (ZERO English text!)
static func add_izani_frieze(kit: RefCounted, center: Vector3, length: float, along_x := true, face_sign := 1.0) -> void:
	var th := 0.08
	var sz := Vector3(length, 0.42, th) if along_x else Vector3(th, 0.42, length)
	kit.call("bx", "iz.orange.d", center, sz, false)
	var b_sz := Vector3(length + 0.06, 0.07, th + 0.04) if along_x else Vector3(th + 0.04, 0.07, length + 0.06)
	kit.call("bx", "iz.gilt.m", center + Vector3(0.0, 0.22, 0.0), b_sz, false)
	kit.call("bx", "iz.gilt.m", center + Vector3(0.0, -0.22, 0.0), b_sz, false)
	# Varied straight-cut angular geometric Izani capital epigraphy (6 distinct non-Latin geometric glyphs, proud by 2.5 cm!)
	var n_glyphs := maxi(3, int(length / 0.65))
	var step := (length - 0.5) / float(n_glyphs)
	var off_n := Vector3(0.0, 0.0, face_sign * 0.055) if along_x else Vector3(face_sign * 0.055, 0.0, 0.0)
	var seed_off := int(absf(center.x * 3.0 + center.z * 5.0))
	for i in n_glyphs:
		var u := -((length - 0.5) * 0.5) + (float(i) + 0.5) * step
		var gp := center + (Vector3(u, 0.0, 0.0) if along_x else Vector3(0.0, 0.0, u)) + off_n
		var pat := (i * 5 + seed_off) % 6
		var v_sz := Vector3(0.038, 0.22, 0.03) if along_x else Vector3(0.03, 0.22, 0.038)
		var h_sz := Vector3(0.18, 0.038, 0.03) if along_x else Vector3(0.03, 0.038, 0.18)
		var s_off := Vector3(0.075, 0.0, 0.0) if along_x else Vector3(0.0, 0.0, 0.075)
		if pat == 0:
			# Twin-pillar portal glyph (|| with top lintel)
			kit.call("bx", "iz.gilt", gp - s_off, v_sz, false)
			kit.call("bx", "iz.gilt", gp + s_off, v_sz, false)
			kit.call("bx", "iz.gilt", gp + Vector3(0.0, 0.09, 0.0), h_sz, false)
		elif pat == 1:
			# Trident solar fork (central spine + twin upper prongs)
			kit.call("bx", "iz.gilt", gp, v_sz, false)
			kit.call("bx", "iz.gilt", gp + Vector3(0.0, -0.02, 0.0), h_sz, false)
			kit.call("bx", "iz.gilt", gp - s_off + Vector3(0.0, 0.05, 0.0), Vector3(0.036, 0.12, 0.03) if along_x else Vector3(0.03, 0.12, 0.036), false)
			kit.call("bx", "iz.gilt", gp + s_off + Vector3(0.0, 0.05, 0.0), Vector3(0.036, 0.12, 0.03) if along_x else Vector3(0.03, 0.12, 0.036), false)
		elif pat == 2:
			# Stepped bracket & corner dot
			kit.call("bx", "iz.gilt", gp - s_off, v_sz, false)
			kit.call("bx", "iz.gilt", gp + Vector3(0.0, 0.09, 0.0), h_sz, false)
			kit.call("bx", "iz.gilt", gp + Vector3(0.0, -0.09, 0.0), h_sz * Vector3(0.7, 1.0, 0.7), false)
		elif pat == 3:
			# Double-barred Imperial spear glyph
			kit.call("bx", "iz.gilt", gp, v_sz, false)
			kit.call("bx", "iz.gilt", gp + Vector3(0.0, 0.06, 0.0), h_sz, false)
			kit.call("bx", "iz.gilt", gp + Vector3(0.0, -0.06, 0.0), h_sz * Vector3(0.75, 1.0, 0.75), false)
		elif pat == 4:
			# Squared solar sigil frame with inner bar
			var d_sz := Vector3(0.16, 0.16, 0.028) if along_x else Vector3(0.028, 0.16, 0.16)
			kit.call("bx", "iz.gilt", gp, d_sz, false)
			kit.call("bx", "iz.orange.d", gp + off_n * 0.25, Vector3(0.08, 0.08, 0.02) if along_x else Vector3(0.02, 0.08, 0.08), false)
		else:
			# Asymmetric angular crook-stela
			kit.call("bx", "iz.gilt", gp + s_off, v_sz, false)
			kit.call("bx", "iz.gilt", gp + Vector3(0.0, 0.09, 0.0), h_sz, false)
			kit.call("bx", "iz.gilt", gp - s_off + Vector3(0.0, -0.05, 0.0), Vector3(0.036, 0.12, 0.03) if along_x else Vector3(0.03, 0.12, 0.036), false)


## 2. Chased Imperial Sun-and-Orb Wall Medallion (8 gilt sun rays + central sovereign orb)
static func add_sun_orb_medallion(kit: RefCounted, center: Vector3, radius: float, face_dir := Vector3(0, 0, 1)) -> void:
	var f := face_dir.normalized()
	var up := Vector3.UP
	var side := up.cross(f).normalized()
	var b := Basis(side, up, f)
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(b, center))
	kit.call("bx", "iz.teal.d", Vector3(0, 0, 0.02), Vector3(radius * 2.1, radius * 2.1, 0.05), false)
	kit.call("hcyl", "iz.gilt", Vector3(0, 0, 0.06), radius * 0.44, 0.08, "z", 16, false)
	kit.call("hcyl", "iz.orange", Vector3(0, 0, 0.09), radius * 0.24, 0.05, "z", 14, false)
	for i in 8:
		var ang := float(i) * TAU / 8.0
		var dx := cos(ang); var dy := sin(ang)
		kit.call("beam", "iz.gilt", Vector3(dx * radius * 0.42, dy * radius * 0.42, 0.07),
			Vector3(dx * radius * 0.96, dy * radius * 0.96, 0.07), radius * 0.13, 0.05, false)
	k.call("pop")


## 3. Warm Electric Filament Wall Sconce (#ffcf8a) — Art Deco fluted brass bracket + frosted globe
static func add_electric_sconce(kit: RefCounted, pos: Vector3, out_dir: Vector3, scale_k := 1.0) -> void:
	var f := out_dir.normalized()
	var side := Vector3.UP.cross(f).normalized()
	var b := Basis(side, Vector3.UP, f)
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(b, pos))
	kit.call("bx", "iz.brass", Vector3(0, 0, 0.03 * scale_k), Vector3(0.18 * scale_k, 0.42 * scale_k, 0.06 * scale_k), false)
	kit.call("bx", "iz.orange.d", Vector3(0, 0, 0.065 * scale_k), Vector3(0.10 * scale_k, 0.30 * scale_k, 0.02 * scale_k), false)
	kit.call("beam", "iz.brass", Vector3(0, -0.06 * scale_k, 0.05 * scale_k), Vector3(0, 0.02 * scale_k, 0.26 * scale_k), 0.04 * scale_k, 0.04 * scale_k, false)
	kit.call("cyl", "iz.brass", Vector3(0, 0.04 * scale_k, 0.26 * scale_k), 0.09 * scale_k, 0.06 * scale_k, 12, false)
	kit.call("cyl", "iz.glow.elec", Vector3(0, 0.19 * scale_k, 0.26 * scale_k), 0.10 * scale_k, 0.24 * scale_k, 12, false)
	kit.call("cyl", "iz.gilt", Vector3(0, 0.33 * scale_k, 0.26 * scale_k), 0.06 * scale_k, 0.05 * scale_k, 10, false)
	k.call("pop")


## 4. Standing Art Deco Brass Electric Torchere Standard
static func add_electric_torchere(kit: RefCounted, base_pos: Vector3, h := 2.25, solid := true) -> void:
	kit.call("bx", "iz.marble.d", base_pos + Vector3(0, 0.10, 0), Vector3(0.46, 0.20, 0.46), solid)
	kit.call("bx", "iz.gilt.m", base_pos + Vector3(0, 0.23, 0), Vector3(0.36, 0.06, 0.36), false)
	kit.call("cyl", "iz.bronze", base_pos + Vector3(0, 0.26 + (h - 0.62) * 0.5, 0), 0.055, h - 0.62, 12, solid)
	kit.call("cyl", "iz.brass", base_pos + Vector3(0, h - 0.34, 0), 0.18, 0.08, 14, false)
	kit.call("cyl", "iz.glow.elec", base_pos + Vector3(0, h - 0.14, 0), 0.16, 0.32, 14, false)
	kit.call("cyl", "iz.gilt", base_pos + Vector3(0, h + 0.05, 0), 0.09, 0.06, 12, false)


## 4b. MASON'S KIT ARTICULATION HELPERS (Citadel / Black Ninth standard: zero flat box rooms or phantom lights!)
static func add_corbelled_beam(kit: RefCounted, center: Vector3, span_len: float, along_x := true, mat_beam := "iz.hardwood.l", mat_corbel := "iz.hardwood", mat_pad := "iz.trav") -> void:
	var b_sz := Vector3(span_len, 0.26, 0.24) if along_x else Vector3(0.24, 0.26, span_len)
	kit.call("bx", mat_beam, center, b_sz, false)
	var half := span_len * 0.5
	for s: float in [-1.0, 1.0]:
		var u1 := s * (half - 0.34)
		var u2 := s * (half - 0.16)
		var c1 := center + (Vector3(u1, -0.22, 0.0) if along_x else Vector3(0.0, -0.22, u1))
		var c2 := center + (Vector3(u2, -0.44, 0.0) if along_x else Vector3(0.0, -0.44, u2))
		var p_sz1 := Vector3(0.66, 0.20, 0.28) if along_x else Vector3(0.28, 0.20, 0.66)
		var p_sz2 := Vector3(0.34, 0.24, 0.32) if along_x else Vector3(0.32, 0.24, 0.34)
		kit.call("bx", mat_corbel, c1, p_sz1, false)
		kit.call("bx", mat_corbel, c2, p_sz2, false)
		# Carved stone/timber pad receiving the corbel load on the wall pier
		var ps := center + (Vector3(s * (half - 0.08), -0.62, 0.0) if along_x else Vector3(0.0, -0.62, s * (half - 0.08)))
		var ps_sz := Vector3(0.20, 0.14, 0.42) if along_x else Vector3(0.42, 0.14, 0.20)
		kit.call("bx", mat_pad, ps, ps_sz, false)


## Articulated 4-legged industrial/artisan workbench with lower shelf, cross-stretchers & brass drawer pulls (ZERO plain boxes!)
static func add_legged_workbench(kit: RefCounted, pos: Vector3, w: float, d: float, h := 0.92, yaw_rad := 0.0, top_mat := "iz.iron") -> void:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	var hw := w * 0.5 - 0.10
	var hd := d * 0.5 - 0.10
	# Four stout chamfered hardwood legs with iron foot shoes
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			kit.call("bx", "iz.hardwood", Vector3(sx * hw, (h - 0.06) * 0.5, sz * hd), Vector3(0.11, h - 0.06, 0.11), false)
			kit.call("bx", "iz.iron",     Vector3(sx * hw, 0.06, sz * hd), Vector3(0.13, 0.12, 0.13), false)
	# Lower slatted tool shelf + side stretchers
	kit.call("bx", "iz.hardwood.l", Vector3(0.0, 0.26, 0.0), Vector3(w - 0.24, 0.06, d - 0.22), false)
	for sx: float in [-1.0, 1.0]:
		kit.call("bx", "iz.hardwood", Vector3(sx * hw, 0.26, 0.0), Vector3(0.07, 0.09, d - 0.18), false)
	# Under-top recessed apron with twin tool drawers & brass pull handles
	kit.call("bx", "iz.hardwood", Vector3(0.0, h - 0.18, 0.0), Vector3(w - 0.18, 0.20, d - 0.18), false)
	var n_dr := maxi(2, int(w / 1.15))
	var dr_w := (w - 0.36) / float(n_dr) - 0.08
	for di in n_dr:
		var dx := -(w - 0.36) * 0.5 + (float(di) + 0.5) * ((w - 0.36) / float(n_dr))
		kit.call("bx", "iz.hardwood.l", Vector3(dx, h - 0.18,  d * 0.5 - 0.08), Vector3(dr_w, 0.15, 0.04), false)
		kit.call("bx", "iz.brass",      Vector3(dx, h - 0.18,  d * 0.5 - 0.05), Vector3(0.18, 0.035, 0.04), false)
		kit.call("bx", "iz.hardwood.l", Vector3(dx, h - 0.18, -d * 0.5 + 0.08), Vector3(dr_w, 0.15, 0.04), false)
		kit.call("bx", "iz.brass",      Vector3(dx, h - 0.18, -d * 0.5 + 0.05), Vector3(0.18, 0.035, 0.04), false)
	# Thick overhanging tabletop slab + steel/brass wear edge
	kit.call("bx", "iz.hardwood.l", Vector3(0.0, h - 0.045, 0.0), Vector3(w, 0.07, d), false)
	kit.call("bx", top_mat,         Vector3(0.0, h + 0.015, 0.0), Vector3(w + 0.04, 0.045, d + 0.04), false)
	k.call("sol_box", -w * 0.5, 0.0, -d * 0.5, w * 0.5, h + 0.04, d * 0.5)
	k.call("pop")


## Carved Legate Council Armchair (4 tapered legs, brass stretchers, upholstered seat, armrests & slatted back — ZERO cubes!)
static func add_council_chair(kit: RefCounted, pos: Vector3, yaw_rad := 0.0, cush_mat := "iz.crimson") -> void:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	for sx: float in [-0.30, 0.30]:
		for sz: float in [-0.30, 0.30]:
			kit.call("cyl", "iz.mahogany", Vector3(sx, 0.24, sz), 0.036, 0.48, 8, false)
			kit.call("cyl", "iz.gilt.m",   Vector3(sx, 0.05, sz), 0.040, 0.10, 8, false)
	# Brass H-stretcher bracing legs cleanly above carpet
	kit.call("bx", "iz.mahogany", Vector3(-0.30, 0.18, 0.0), Vector3(0.04, 0.04, 0.58), false)
	kit.call("bx", "iz.mahogany", Vector3( 0.30, 0.18, 0.0), Vector3(0.04, 0.04, 0.58), false)
	kit.call("bx", "iz.brass",    Vector3( 0.00, 0.18, 0.0), Vector3(0.58, 0.035, 0.035), false)
	# Seat frame + plush upholstered cushion
	kit.call("bx", "iz.mahogany", Vector3(0.0, 0.49, 0.0), Vector3(0.70, 0.09, 0.68), false)
	kit.call("bx", cush_mat,      Vector3(0.0, 0.56, 0.02), Vector3(0.62, 0.08, 0.60), false)
	# Carved armrests + turned front supports
	for sx: float in [-0.31, 0.31]:
		kit.call("cyl", "iz.mahogany", Vector3(sx, 0.64,  0.26), 0.030, 0.24, 8, false)
		kit.call("bx",  "iz.mahogany", Vector3(sx, 0.77, -0.02), Vector3(0.08, 0.055, 0.64), false)
		kit.call("bx",  "iz.mahogany", Vector3(sx, 0.90, -0.32), Vector3(0.075, 0.86, 0.075), false) # rear backrest stiles
	# Crown rail + vertical carved slats & gilt crest rail
	kit.call("bx", "iz.mahogany", Vector3(0.0, 1.30, -0.32), Vector3(0.72, 0.12, 0.08), false)
	kit.call("bx", "iz.gilt.m",   Vector3(0.0, 1.37, -0.32), Vector3(0.74, 0.04, 0.09), false)
	for bx_s: float in [-0.16, 0.0, 0.16]:
		kit.call("bx", "iz.hardwood.l", Vector3(bx_s, 0.92, -0.32), Vector3(0.07, 0.66, 0.04), false)
	k.call("sol_box", -0.38, 0.0, -0.38, 0.38, 1.36, 0.38)
	k.call("pop")


static func add_room_trim(kit: RefCounted, p0: Vector3, p1: Vector3, y_floor: float, y_ceil: float, mat_plinth := "iz.trav", mat_dado := "iz.hardwood", out_sign := 1.0, gaps: Array = []) -> void:
	var dv := p1 - p0
	var L := Vector2(dv.x, dv.z).length()
	if L < 0.4:
		return
	var along_x := absf(dv.x) >= absf(dv.z)
	var mid := (p0 + p1) * 0.5
	var n_off := (Vector3(0, 0, out_sign * 0.04) if along_x else Vector3(out_sign * 0.04, 0, 0))
	# Full-length crown cornice sits cleanly above doorways
	if y_ceil > y_floor + 2.4:
		var sz_c := Vector3(L, 0.14, 0.12) if along_x else Vector3(0.12, 0.14, L)
		kit.call("bx", mat_plinth, Vector3(mid.x, y_ceil - 0.10, mid.z) + n_off, sz_c, false)
	# Split plinth & dado rail around all doorway/fixture gap intervals [u_min, u_max]
	var u_start := minf(p0.x, p1.x) if along_x else minf(p0.z, p1.z)
	var u_end := maxf(p0.x, p1.x) if along_x else maxf(p0.z, p1.z)
	var sorted_gaps: Array = []
	for g_v: Variant in gaps:
		var g: Array = g_v
		sorted_gaps.append([minf(float(g[0]), float(g[1])), maxf(float(g[0]), float(g[1]))])
	sorted_gaps.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var spans: Array = []
	var cur := u_start
	for g_v: Variant in sorted_gaps:
		var g: Array = g_v
		var g0 := clampf(float(g[0]), u_start, u_end)
		var g1 := clampf(float(g[1]), u_start, u_end)
		if g0 > cur + 0.15:
			spans.append([cur, g0])
		cur = maxf(cur, g1)
	if cur < u_end - 0.15:
		spans.append([cur, u_end])
	for sp_v: Variant in spans:
		var sp: Array = sp_v
		var sl := float(sp[1]) - float(sp[0])
		var sm := (float(sp[0]) + float(sp[1])) * 0.5
		var pt := Vector3(sm, 0.0, mid.z) if along_x else Vector3(mid.x, 0.0, sm)
		var sz_p := Vector3(sl, 0.28, 0.09) if along_x else Vector3(0.09, 0.28, sl)
		var sz_d := Vector3(sl, 0.09, 0.08) if along_x else Vector3(0.08, 0.09, sl)
		kit.call("bx", mat_plinth, Vector3(pt.x, y_floor + 0.14, pt.z) + n_off, sz_p, false)
		kit.call("bx", mat_dado,   Vector3(pt.x, y_floor + 1.12, pt.z) + n_off, sz_d, false)


static func add_window_tracery(kit: RefCounted, center: Vector3, w: float, h: float, along_x := true, frame_mat := "iz.hardwood", pane_mat := "iz.glow.win", cols := 3, rows := 2) -> void:
	var p_sz := Vector3(w, h, 0.06) if along_x else Vector3(0.06, h, w)
	kit.call("bx", pane_mat, center, p_sz, false)
	# Perimeter deep frame & projecting sill
	var fb_sz := Vector3(w + 0.14, 0.10, 0.16) if along_x else Vector3(0.16, 0.10, w + 0.14)
	kit.call("bx", frame_mat, center + Vector3(0, -h * 0.5, 0), fb_sz, false)
	kit.call("bx", frame_mat, center + Vector3(0,  h * 0.5, 0), fb_sz, false)
	for ci in range(1, cols):
		var u := -w * 0.5 + float(ci) * (w / float(cols))
		var mp := center + (Vector3(u, 0, 0) if along_x else Vector3(0, 0, u))
		var m_sz := Vector3(0.08, h, 0.13) if along_x else Vector3(0.13, h, 0.08)
		kit.call("bx", frame_mat, mp, m_sz, false)
	for ri in range(1, rows):
		var v := -h * 0.5 + float(ri) * (h / float(rows))
		var rp := center + Vector3(0, v, 0)
		var r_sz := Vector3(w, 0.08, 0.13) if along_x else Vector3(0.13, 0.08, w)
		kit.call("bx", frame_mat, rp, r_sz, false)


static func add_ceiling_lantern(kit: RefCounted, ceil_y: float, pos_xz: Vector2, style := "diplomat", drop := 0.72) -> void:
	var cx := pos_xz.x; var cz := pos_xz.y
	var body_y := ceil_y - drop
	if style == "vault":
		# Rugged riveted iron-caged subterranean vault bulkhead pendant (ZERO parlor look!)
		kit.call("cyl", "iz.iron", Vector3(cx, ceil_y - 0.06, cz), 0.24, 0.12, 10, false)
		kit.call("cyl", "iz.iron", Vector3(cx, (ceil_y + body_y + 0.16) * 0.5, cz), 0.035, maxf(0.14, drop - 0.22), 8, false)
		kit.call("cyl", "iz.iron", Vector3(cx, body_y + 0.14, cz), 0.26, 0.08, 12, false)
		kit.call("cyl", "iz.glow.elec", Vector3(cx, body_y - 0.02, cz), 0.13, 0.24, 10, false)
		for ci in 4:
			var a := float(ci) * PI * 0.5
			kit.call("bx", "iz.iron", Vector3(cx + cos(a) * 0.18, body_y - 0.04, cz + sin(a) * 0.18), Vector3(0.035, 0.34, 0.035), false)
		kit.call("cyl", "iz.iron", Vector3(cx, body_y - 0.20, cz), 0.19, 0.05, 10, false)
	elif style == "workshop":
		# Industrial verdigris-enamel bell pendant — stem terminates cleanly INTO shade canopy (ZERO poke-through!)
		kit.call("cyl", "iz.iron", Vector3(cx, ceil_y - 0.05, cz), 0.16, 0.10, 10, false)
		var stem_h := maxf(0.14, drop - 0.22)
		kit.call("cyl", "iz.iron", Vector3(cx, ceil_y - 0.08 - stem_h * 0.5, cz), 0.028, stem_h, 8, false)
		kit.call("cyl", "iz.copper.verd", Vector3(cx, body_y + 0.08, cz), 0.36, 0.16, 14, false)
		kit.call("cyl", "iz.brass", Vector3(cx, body_y + 0.18, cz), 0.10, 0.08, 10, false)
		kit.call("cyl", "iz.glow.elec", Vector3(cx, body_y - 0.05, cz), 0.14, 0.16, 10, false)
	elif style == "emerald":
		# Green-shaded espionage attic overhead banker pendant
		kit.call("cyl", "iz.brass", Vector3(cx, ceil_y - 0.05, cz), 0.16, 0.08, 10, false)
		kit.call("cyl", "iz.brass", Vector3(cx, ceil_y - drop * 0.45, cz), 0.025, maxf(0.12, drop * 0.80), 8, false)
		kit.call("bx", "iz.green.shade", Vector3(cx, body_y + 0.06, cz), Vector3(0.56, 0.14, 0.36), false)
		kit.call("bx", "iz.glow.green", Vector3(cx, body_y - 0.03, cz), Vector3(0.42, 0.08, 0.24), false)
	else:
		# Art Deco multi-arm brass & warm-filament diplomatic chandelier lantern
		kit.call("cyl", "iz.gilt", Vector3(cx, ceil_y - 0.06, cz), 0.26, 0.10, 12, false)
		kit.call("cyl", "iz.brass", Vector3(cx, ceil_y - drop * 0.48, cz), 0.032, maxf(0.14, drop * 0.88), 10, false)
		kit.call("cyl", "iz.gilt", Vector3(cx, body_y + 0.08, cz), 0.48, 0.08, 14, false)
		kit.call("cyl", "iz.glow.elec", Vector3(cx, body_y - 0.08, cz), 0.22, 0.24, 12, false)
		for ai in 4:
			var a := float(ai) * PI * 0.5 + PI * 0.25
			kit.call("cyl", "iz.brass", Vector3(cx + cos(a) * 0.46, body_y + 0.06, cz + sin(a) * 0.46), 0.07, 0.06, 10, false)
			kit.call("cyl", "iz.glow.elec", Vector3(cx + cos(a) * 0.46, body_y + 0.19, cz + sin(a) * 0.46), 0.08, 0.18, 10, false)


static func add_caged_vault_sconce(kit: RefCounted, pos: Vector3, out_dir: Vector3) -> void:
	var f := out_dir.normalized()
	var side := Vector3.UP.cross(f).normalized()
	var b := Basis(side, Vector3.UP, f)
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(b, pos))
	kit.call("bx", "iz.iron", Vector3(0, 0, 0.04), Vector3(0.28, 0.46, 0.08), false)
	kit.call("bx", "iz.brass", Vector3(0, 0, 0.09), Vector3(0.22, 0.38, 0.03), false)
	kit.call("cyl", "iz.glow.elec", Vector3(0, 0.0, 0.19), 0.095, 0.24, 10, false)
	# Heavy riveted wrought-iron protective cage bars wrapping the glowing bulb
	for sx: float in [-0.11, 0.0, 0.11]:
		kit.call("bx", "iz.iron", Vector3(sx, 0.0, 0.29), Vector3(0.025, 0.30, 0.025), false)
	for sy: float in [-0.14, 0.0, 0.14]:
		kit.call("bx", "iz.iron", Vector3(0.0, sy, 0.22), Vector3(0.25, 0.028, 0.18), false)
	k.call("pop")


static func add_arch_banner(kit: RefCounted, pos: Vector3, out_dir: Vector3, livery_mat := "iz.crimson", style := "sun") -> void:
	var f := out_dir.normalized()
	var side := Vector3.UP.cross(f).normalized()
	var b := Basis(side, Vector3.UP, f)
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(b, pos))
	# Gilt crossbar & finial orbs
	kit.call("bx", "iz.gilt", Vector3(0, 1.32, 0.05), Vector3(1.56, 0.09, 0.09), false)
	for sx: float in [-0.82, 0.82]:
		kit.call("cyl", "iz.gilt", Vector3(sx, 1.32, 0.05), 0.075, 0.10, 10, false)
	# Main woven banner body + lower swallowtail hem trim
	kit.call("bx", livery_mat, Vector3(0, 0.06, 0.04), Vector3(1.28, 2.38, 0.05), false)
	kit.call("bx", "iz.gilt.m", Vector3(0, -1.16, 0.05), Vector3(1.30, 0.14, 0.06), false)
	# Bold flanking vertical trim stripes
	for sx: float in [-0.52, 0.52]:
		kit.call("bx", "iz.gilt", Vector3(sx, 0.06, 0.07), Vector3(0.08, 2.26, 0.025), false)
	if style == "getmastarz":
		# House Getmastarz: gilt chevron & anvil-crown foundry emblem on crimson
		kit.call("bx", "iz.gilt", Vector3(0, 0.25, 0.08), Vector3(0.68, 0.14, 0.03), false)
		kit.call("bx", "iz.gilt", Vector3(0, -0.05, 0.08), Vector3(0.46, 0.14, 0.03), false)
		kit.call("bx", "iz.orange", Vector3(0, 0.55, 0.08), Vector3(0.32, 0.32, 0.03), false)
	elif style == "goldanda":
		# House Goldanda: gilt twin balance-scales & teal jewel emblem
		kit.call("bx", "iz.gilt", Vector3(0, 0.34, 0.08), Vector3(0.76, 0.07, 0.03), false)
		kit.call("bx", "iz.gilt", Vector3(0, 0.08, 0.08), Vector3(0.08, 0.68, 0.03), false)
		for sx: float in [-0.30, 0.30]:
			kit.call("hcyl", "iz.gilt", Vector3(sx, 0.12, 0.08), 0.15, 0.03, "z", 12, false)
	else:
		# Imperial Iziz 8-ray Sun-and-Orb medallion
		add_sun_orb_medallion(kit, Vector3(0, 0.22, 0.06), 0.42, Vector3(0, 0, 1))
	k.call("pop")


## 5. Multi-Tier Electric Great Chandelier (`iziz_court_great_chandelier`) with BOLD brass suspension rods!
static func add_electric_chandelier(kit: RefCounted, top_y: float, hang_y: float, center_xz: Vector2) -> void:
	var cx := center_xz.x; var cz := center_xz.y
	# Ceiling rose medallion & central bold brass downrod (r = 0.055 m -> clearly visible, NEVER floating!)
	kit.call("cyl", "iz.gilt", Vector3(cx, top_y - 0.10, cz), 0.58, 0.18, 16, false)
	kit.call("cyl", "iz.brass", Vector3(cx, (top_y + hang_y) * 0.5, cz), 0.055, top_y - hang_y, 12, false)
	# Upper crown ring (r = 1.65 m) + 4 diagonal brass chains/rods from ceiling rose
	for i in 8:
		var a0 := float(i) * TAU / 8.0
		var a1 := float(i + 1) * TAU / 8.0
		var p0 := Vector3(cx + cos(a0) * 1.65, hang_y + 0.85, cz + sin(a0) * 1.65)
		var p1 := Vector3(cx + cos(a1) * 1.65, hang_y + 0.85, cz + sin(a1) * 1.65)
		kit.call("beam", "iz.brass", p0, p1, 0.08, 0.14, false)
		kit.call("beam", "iz.gilt.m", Vector3(cx, hang_y + 1.95, cz), p0, 0.042, 0.042, false)
		# Upper glowing electric globe on brass cup
		kit.call("cyl", "iz.gilt", p0 + Vector3(0, 0.08, 0), 0.10, 0.08, 10, false)
		kit.call("cyl", "iz.glow.elec", p0 + Vector3(0, 0.25, 0), 0.11, 0.28, 12, false)
	# Lower grand Art Deco ring (r = 2.45 m) + 8 radial spokes + 8 electric globes + central sun-orb lantern!
	for i in 12:
		var a0 := float(i) * TAU / 12.0
		var a1 := float(i + 1) * TAU / 12.0
		var p0 := Vector3(cx + cos(a0) * 2.45, hang_y, cz + sin(a0) * 2.45)
		var p1 := Vector3(cx + cos(a1) * 2.45, hang_y, cz + sin(a1) * 2.45)
		kit.call("beam", "iz.gilt", p0, p1, 0.11, 0.20, false)
		if i % 2 == 0:
			kit.call("beam", "iz.brass", Vector3(cx, hang_y, cz), p0, 0.055, 0.075, false)
			kit.call("beam", "iz.brass", Vector3(cx + cos(a0) * 1.65, hang_y + 0.85, cz + sin(a0) * 1.65), p0, 0.042, 0.042, false)
		kit.call("cyl", "iz.bronze", p0 + Vector3(0, -0.10, 0), 0.11, 0.10, 10, false)
		kit.call("cyl", "iz.glow.elec", p0 + Vector3(0, -0.28, 0), 0.13, 0.30, 12, false)
	# Central frosted-glass glowing orb bowl at chandelier nadir
	kit.call("cyl", "iz.gilt", Vector3(cx, hang_y + 0.08, cz), 0.42, 0.16, 16, false)
	kit.call("cyl", "iz.glow.elec", Vector3(cx, hang_y - 0.24, cz), 0.36, 0.46, 16, false)
	kit.call("cyl", "iz.gilt", Vector3(cx, hang_y - 0.56, cz), 0.12, 0.18, 12, false)


## 6. Canonical `iz_six_wheeler` Courier Convoy Truck (cream faceted hull, Iziz orange stripe,
##    gold 8-rayed Sun flanks, 6 balloon tyres, teal glasshouse cab, scalloped awning & palace orb mast!)
static func add_six_wheeler_courier(kit: RefCounted, pos: Vector3, yaw_rad := 0.0) -> void:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	# 6 giant balloon tyres (front steered axle z=+2.1, tandem rear z=-0.85 & z=-2.20, track +/-1.12, r=0.62, w=0.46)
	for sx: float in [-1.0, 1.0]:
		for wz: float in [2.10, -0.85, -2.20]:
			kit.call("hcyl", "iz.rubber", Vector3(sx * 1.12, 0.62, wz), 0.62, 0.46, "x", 16, false)
			kit.call("hcyl", "iz.cream.paint", Vector3(sx * 1.14, 0.62, wz), 0.36, 0.48, "x", 12, false)
			kit.call("hcyl", "iz.orange.paint", Vector3(sx * 1.17, 0.62, wz), 0.15, 0.49, "x", 10, false)
	# Narrow iron underbody keel + side running-gear housings between front & middle wheels
	kit.call("bx", "iz.iron", Vector3(0.0, 0.94, 0.0), Vector3(1.10, 0.62, 6.10), false)
	for sx: float in [-1.0, 1.0]:
		kit.call("bx", "iz.gunmetal", Vector3(sx * 0.92, 0.90, 0.62), Vector3(0.42, 0.72, 0.84), false)
		kit.call("bx", "iz.iron", Vector3(sx * 1.22, 1.28, 0.62), Vector3(0.18, 0.05, 0.64), false)
	# Faceted armored hull: lower flared dark-cream belt + upper desert-cream armored hull + vivid Iziz orange stripe!
	kit.call("bx", "iz.sand.d", Vector3(0.0, 1.44, 0.0), Vector3(2.58, 0.38, 6.45), false)
	kit.call("bx", "iz.cream.paint", Vector3(0.0, 1.82, 0.02), Vector3(2.50, 0.40, 6.35), false)
	for sx: float in [-1.0, 1.0]:
		kit.call("bx", "iz.orange.paint", Vector3(sx * 1.27, 1.88, -0.05), Vector3(0.04, 0.11, 6.18), false)
		# Gold 8-rayed Imperial Sun emblem on both flanks behind front wheel!
		add_sun_orb_medallion(kit, Vector3(sx * 1.28, 1.76, 0.40), 0.24, Vector3(sx, 0, 0))
	# Front grille, hood louver vents, tow eyes & headlamps (+Z forward)
	kit.call("bx", "iz.iron", Vector3(0.0, 1.05, 3.16), Vector3(1.06, 0.34, 0.12), false)
	for gx in 5:
		kit.call("bx", "iz.steel", Vector3(-0.36 + float(gx) * 0.18, 1.05, 3.23), Vector3(0.04, 0.30, 0.04), false)
	for sx: float in [-1.0, 1.0]:
		kit.call("hcyl", "iz.glow.elec", Vector3(sx * 0.96, 1.48, 3.22), 0.11, 0.08, "z", 10, false)
		kit.call("hcyl", "iz.glow.red", Vector3(sx * 1.02, 1.48, -3.22), 0.08, 0.06, "z", 10, false)
	# Slanted teal glasshouse cab (`z in [-1.20, +1.70]`, `y = 2.02..2.64`)
	kit.call("bx", "iz.cream.paint", Vector3(0.0, 2.32, 0.25), Vector3(1.92, 0.60, 2.45), false)
	kit.call("bx", "iz.sand.d", Vector3(0.0, 2.64, 0.20), Vector3(1.76, 0.08, 2.15), false)
	# Teal cab glazing recessed proudly by 2 cm on front & sides
	kit.call("bx", "iz.glass.teal", Vector3(0.0, 2.34, 1.49), Vector3(1.64, 0.44, 0.04), false)
	for sx: float in [-1.0, 1.0]:
		kit.call("bx", "iz.glass.teal", Vector3(sx * 0.97, 2.34, 0.32), Vector3(0.04, 0.42, 1.85), false)
	# Roof amber beacon + Palace Orb on brass mast + whip aerial!
	kit.call("cyl", "iz.glow.amber", Vector3(0.0, 2.75, 1.05), 0.09, 0.14, 10, false)
	kit.call("cyl", "iz.gilt", Vector3(0.75, 2.96, -0.20), 0.024, 0.64, 8, false)
	kit.call("cyl", "iz.gilt", Vector3(0.75, 3.30, -0.20), 0.10, 0.16, 12, false)
	kit.call("cyl", "iz.iron", Vector3(-0.74, 3.00, -0.82), 0.014, 0.72, 6, false)
	# Rear cargo bay deck, side rails, striped orange-and-cream Courier awning on 4 posts, and cargo crates!
	kit.call("bx", "iz.iron", Vector3(0.0, 2.04, -2.18), Vector3(2.26, 0.06, 1.96), false)
	for sx: float in [-1.0, 1.0]:
		for zp: float in [-1.35, -3.05]:
			kit.call("cyl", "iz.gunmetal", Vector3(sx * 1.02, 2.54, zp), 0.028, 0.96, 8, false)
		kit.call("bx", "iz.gunmetal", Vector3(sx * 1.06, 2.28, -2.20), Vector3(0.05, 0.05, 1.82), false)
	# 7 alternating Iziz-orange and cream canvas stripes across awning roof + rear valance!
	for si in 7:
		var sx0 := -1.05 + float(si) * (2.10 / 7.0)
		var sw := 2.10 / 7.0
		var sk := "iz.awning.o" if si % 2 == 0 else "iz.awning.c"
		kit.call("bx", sk, Vector3(sx0 + sw * 0.5, 3.04, -2.20), Vector3(sw - 0.006, 0.06, 1.86), false)
		kit.call("bx", sk, Vector3(sx0 + sw * 0.5, 2.93, -3.13), Vector3(sw - 0.006, 0.18, 0.04), false)
	# Cargo crates & lung-salt canisters aboard bay
	kit.call("bx", "iz.crate", Vector3(-0.46, 2.28, -1.96), Vector3(0.72, 0.44, 0.58), false)
	kit.call("bx", "iz.crate", Vector3(0.42, 2.24, -2.52), Vector3(0.64, 0.36, 0.62), false)
	kit.call("cyl", "iz.brass", Vector3(0.44, 2.26, -1.72), 0.13, 0.38, 10, false)
	kit.call("cyl", "iz.brass", Vector3(0.14, 2.26, -1.72), 0.13, 0.38, 10, false)
	# Solid bounding collider so WalkAudit/LookAudit never step inside the truck!
	k.call("sol_box", -1.42, 0.0, -3.32, 1.42, 3.15, 3.30)
	k.call("pop")


## 7. Canonical `iz_catulus` Hound-Sized Survey Drone on Compact Hydraulic `iziz_mech_cradle`
##    (Strictly hound-sized 0.6x1.2x1.1 m — ZERO 13 m siege mechs!)
static func add_catulus_drone_cradle(kit: RefCounted, parent_zone: Node3D, pos: Vector3, yaw_rad := 0.0) -> Dictionary:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	# Compact service cradle baseplate (2.4 x 2.8 m) with Iziz orange hazard curbing & 4 orange gantry columns (2.9 m H)
	kit.call("bx", "iz.gunmetal", Vector3(0.0, 0.07, 0.0), Vector3(2.40, 0.14, 2.80), true)
	for s: float in [-1.0, 1.0]:
		kit.call("bx", "iz.orange.paint", Vector3(0.0, 0.08, s * 1.43), Vector3(2.40, 0.12, 0.06), false)
		kit.call("bx", "iz.steel", Vector3(s * 0.42, 0.18, 0.0), Vector3(0.36, 0.08, 1.40), false)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			kit.call("bx", "iz.orange.paint", Vector3(sx * 1.08, 1.50, sz * 1.24), Vector3(0.16, 2.86, 0.16), true)
	# Overhead gantry cross-beams + traveling chain-hoist trolley, brass pulley wheel, lift chain & steel oil drip pan!
	for sz: float in [-1.0, 1.0]:
		kit.call("bx", "iz.steel", Vector3(0.0, 2.96, sz * 1.24), Vector3(2.38, 0.16, 0.18), false)
	for sx: float in [-1.0, 1.0]:
		kit.call("bx", "iz.steel", Vector3(sx * 1.08, 2.96, 0.0), Vector3(0.18, 0.16, 2.62), false)
	kit.call("bx", "iz.iron", Vector3(0.0, 2.80, 0.0), Vector3(0.16, 0.18, 2.50), false)
	# Traveling hoist carriage + handwheel + vertical drop chain & brass shackle gripping Catulus dorsal harness!
	kit.call("bx", "iz.orange.paint", Vector3(0.0, 2.64, -0.06), Vector3(0.46, 0.24, 0.54), false)
	kit.call("hcyl", "iz.brass", Vector3(0.28, 2.64, -0.06), 0.20, 0.05, "x", 12, false)
	kit.call("cyl", "iz.steel", Vector3(0.0, 2.12, -0.06), 0.025, 0.88, 8, false)
	kit.call("bx", "iz.gilt", Vector3(0.0, 1.66, -0.06), Vector3(0.18, 0.14, 0.12), false)
	kit.call("cyl", "iz.iron", Vector3(0.32, 1.98, -0.06), 0.014, 1.24, 6, false) # pull chain hanging beside gantry
	# Steel oil drip pan & wheeled hydraulic jack under the cradle
	kit.call("bx", "iz.gunmetal", Vector3(0.0, 0.175, 0.0), Vector3(1.10, 0.04, 1.32), false)
	kit.call("bx", "iz.lacquer.b", Vector3(0.0, 0.20, 0.0), Vector3(0.96, 0.015, 1.18), false)
	kit.call("bx", "iz.orange.paint", Vector3(-0.78, 0.22, 0.85), Vector3(0.36, 0.16, 0.62), false)
	kit.call("beam", "iz.steel", Vector3(-0.78, 0.26, 1.12), Vector3(-0.78, 0.96, 1.68), 0.032, 0.032, false)
	# Hydraulic lift sling columns cradling the Catulus belly at y = 0.65 m
	for sx: float in [-1.0, 1.0]:
		kit.call("cyl", "iz.brass", Vector3(sx * 0.34, 0.44, 0.0), 0.055, 0.60, 10, false)
	kit.call("bx", "iz.iron", Vector3(0.0, 0.72, 0.0), Vector3(0.76, 0.08, 0.56), false)

	# THE `iz_catulus` HOUND-SIZED SURVEY DRONE (standing on the cradle lift at y_body = 1.24 m!)
	var by := 1.26
	# Capsule body (r=0.17, L=0.52) in light steel + vivid Iziz orange waist band + cream stripe
	kit.call("hcyl", "iz.steel", Vector3(0.0, by, -0.04), 0.17, 0.54, "z", 16, false)
	kit.call("hcyl", "iz.orange.paint", Vector3(0.0, by, 0.06), 0.178, 0.12, "z", 16, false)
	kit.call("hcyl", "iz.cream.paint", Vector3(0.0, by, -0.18), 0.182, 0.04, "z", 16, false)
	# Dorsal chamfered gunmetal instrument pack with orange side rails & geometric numeral 'III' (3 vertical gilt bars)
	kit.call("bx", "iz.gunmetal", Vector3(0.0, by + 0.22, -0.10), Vector3(0.24, 0.15, 0.34), false)
	kit.call("bx", "iz.orange.paint", Vector3(0.0, by + 0.22, -0.10), Vector3(0.26, 0.07, 0.22), false)
	for ni in 3:
		kit.call("bx", "iz.gilt", Vector3(-0.05 + float(ni) * 0.05, by + 0.23, 0.08), Vector3(0.018, 0.08, 0.015), false)
	# Tail whip aerial with red beacon tip & 3 scarlet/gold scout feathers!
	kit.call("beam", "iz.iron", Vector3(0.06, by + 0.18, -0.30), Vector3(0.06, by + 0.78, -0.48), 0.016, 0.016, false)
	kit.call("cyl", "iz.glow.red", Vector3(0.06, by + 0.80, -0.49), 0.028, 0.05, 10, false)
	kit.call("bx", "iz.crimson", Vector3(0.09, by + 0.62, -0.44), Vector3(0.02, 0.14, 0.06), false)
	kit.call("bx", "iz.gilt", Vector3(0.09, by + 0.56, -0.46), Vector3(0.02, 0.12, 0.05), false)
	# Four articulated quadruped legs (fore knees bent back, hind knees bent forward + rubber pads!)
	var legs := [[1.0, 1.0], [-1.0, 1.0], [1.0, -1.0], [-1.0, -1.0]]
	for L: Array in legs:
		var sx := float(L[0]); var sz := float(L[1])
		var hip := Vector3(sx * 0.18, by - 0.06, sz * 0.22)
		var knee := Vector3(sx * 0.22, by - 0.34, sz * (0.14 if sz > 0.0 else 0.30))
		var foot := Vector3(sx * 0.22, 0.26, sz * 0.28)
		kit.call("hcyl", "iz.iron", hip, 0.055, 0.09, "x", 10, false)
		kit.call("beam", "iz.steel", hip, knee, 0.065, 0.075, false)
		kit.call("bx", "iz.orange.paint", (hip + knee) * 0.5 + Vector3(sx * 0.036, 0, 0), Vector3(0.014, 0.14, 0.05), false)
		kit.call("cyl", "iz.gunmetal", knee, 0.042, 0.08, 10, false)
		kit.call("beam", "iz.gunmetal", knee, foot, 0.042, 0.042, false)
		kit.call("cyl", "iz.rubber", foot + Vector3(0, -0.04, 0), 0.055, 0.07, 10, false)
	# Solid center collider preventing WalkAudit from stepping into the drone cradle
	k.call("sol_box", -0.82, 0.14, -0.92, 0.82, 1.85, 0.92)
	k.call("pop")

	# Live articulated optical head node (rotates & glows brighter when calibrated via [E] Cross-Zone Link #2!)
	var head_piv := Node3D.new()
	head_piv.name = "CatulusHeadRig"
	head_piv.position = pos + Basis(Vector3.UP, yaw_rad) * Vector3(0.0, by + 0.04, 0.28)
	head_piv.rotation.y = yaw_rad
	parent_zone.add_child(head_piv)

	var m_st := StandardMaterial3D.new(); m_st.albedo_color = Color(0.56, 0.60, 0.64); m_st.metallic = 0.72; m_st.roughness = 0.34
	var m_or := StandardMaterial3D.new(); m_or.albedo_color = Color.html("#e07a2a"); m_or.roughness = 0.42
	var m_lens := StandardMaterial3D.new()
	m_lens.albedo_color = Color(1.0, 0.72, 0.22)
	m_lens.emission_enabled = true
	m_lens.emission = Color(1.0, 0.64, 0.14)
	m_lens.emission_energy_multiplier = 2.4

	var mi_h := MeshInstance3D.new(); var bm_h := BoxMesh.new(); bm_h.size = Vector3(0.24, 0.19, 0.22)
	mi_h.mesh = bm_h; mi_h.material_override = m_st; mi_h.position = Vector3(0, 0.02, 0.10); mi_h.layers = int(parent_zone.call("layers"))
	head_piv.add_child(mi_h)
	var mi_c := MeshInstance3D.new(); var bm_c := BoxMesh.new(); bm_c.size = Vector3(0.22, 0.035, 0.18)
	mi_c.mesh = bm_c; mi_c.material_override = m_or; mi_c.position = Vector3(0, 0.125, 0.10); mi_c.layers = int(parent_zone.call("layers"))
	head_piv.add_child(mi_c)
	var mi_l := MeshInstance3D.new(); var cm_l := CylinderMesh.new(); cm_l.top_radius = 0.056; cm_l.bottom_radius = 0.062; cm_l.height = 0.06
	mi_l.mesh = cm_l; mi_l.material_override = m_lens; mi_l.position = Vector3(0, 0.02, 0.22); mi_l.rotation.x = PI * 0.5; mi_l.layers = int(parent_zone.call("layers"))
	head_piv.add_child(mi_l)

	return {"head": head_piv, "lens_mat": m_lens, "base_yaw": yaw_rad}


## 8. Twins Pass 3.50 x 3.20 m Choke-Gauge Frame (painted vivid Iziz orange on shipping arch!)
static func add_twins_choke_gauge(kit: RefCounted, center_bot: Vector3, along_z := true) -> void:
	var w := 3.50; var h := 3.20
	var hw := w * 0.5
	var k: RefCounted = kit.get("k")
	var b := Basis(Vector3.UP, PI * 0.5) if along_z else Basis.IDENTITY
	k.call("push", Transform3D(b, center_bot))
	# Vivid Iziz-Orange steel side gauge posts & overhead 3.20 m limit bar protruding proud of the 0.48 m sandstone wall!
	for sx: float in [-1.0, 1.0]:
		kit.call("bx", "iz.orange.paint", Vector3(sx * (hw + 0.11), h * 0.5, 0.0), Vector3(0.22, h, 0.64), true)
		for bi in 5:
			kit.call("bx", "iz.iron", Vector3(sx * (hw + 0.11), 0.35 + float(bi) * 0.62, 0.34), Vector3(0.20, 0.14, 0.03), false)
			kit.call("bx", "iz.iron", Vector3(sx * (hw + 0.11), 0.35 + float(bi) * 0.62, -0.34), Vector3(0.20, 0.14, 0.03), false)
	kit.call("bx", "iz.orange.paint", Vector3(0.0, h + 0.12, 0.0), Vector3(w + 0.46, 0.24, 0.68), false)
	# Hanging bronze gauge telltale plumb bars along the 3.20 m underside
	for gi in 7:
		var gx := -1.35 + float(gi) * 0.45
		kit.call("bx", "iz.gilt", Vector3(gx, h - 0.07, 0.0), Vector3(0.05, 0.14, 0.05), false)
	k.call("pop")


## 9. Extraterritorial Boundary Stele (`Diplomacy_TierB_FondacoLimitStele`) & Protecting-Power Mast
static func add_boundary_stele(kit: RefCounted, pos: Vector3, yaw_rad := 0.0) -> void:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	kit.call("bx", "iz.ashlar.d", Vector3(0, 0.18, 0), Vector3(1.50, 0.36, 1.04), true)
	kit.call("bx", "iz.trav", Vector3(0, 0.46, 0), Vector3(1.22, 0.20, 0.80), true)
	kit.call("bx", "iz.sand", Vector3(0, 1.46, 0), Vector3(0.96, 1.80, 0.44), true)
	# Carved Tocharian border pilasters & Iziz orange stepped crown
	for sx: float in [-1.0, 1.0]:
		kit.call("bx", "iz.orange.d", Vector3(sx * 0.50, 1.46, 0), Vector3(0.10, 1.74, 0.50), false)
	kit.call("bx", "iz.orange", Vector3(0, 2.44, 0), Vector3(1.12, 0.18, 0.54), false)
	kit.call("bx", "iz.gilt.m", Vector3(0, 2.60, 0), Vector3(0.76, 0.14, 0.38), false)
	add_sun_orb_medallion(kit, Vector3(0, 1.90, 0.21), 0.24, Vector3(0, 0, 1))
	add_izani_frieze(kit, Vector3(0, 1.24, 0.22), 0.78, true, 1.0)
	add_izani_frieze(kit, Vector3(0, 0.80, 0.22), 0.78, true, 1.0)
	k.call("pop")


static func add_embassy_mast(kit: RefCounted, parent_zone: Node3D, pos: Vector3) -> Dictionary:
	# Stepped octagonal sandstone & bronze plinth + 14.5 m tapered bronze mast + Sovereign Sun-and-Orb finial!
	kit.call("bx", "iz.ashlar.d", pos + Vector3(0, 0.28, 0), Vector3(2.40, 0.56, 2.40), true)
	kit.call("bx", "iz.orange.d", pos + Vector3(0, 0.66, 0), Vector3(1.85, 0.22, 1.85), true)
	kit.call("cyl", "iz.bronze", pos + Vector3(0, 1.20, 0), 0.26, 0.96, 12, true)
	kit.call("cyl", "iz.hardwood", pos + Vector3(0, 7.60, 0), 0.13, 12.2, 12, true)
	for ry: float in [2.6, 5.4, 8.2, 11.0, 13.4]:
		kit.call("cyl", "iz.gilt", pos + Vector3(0, ry, 0), 0.16, 0.14, 12, false)
	kit.call("cyl", "iz.gilt", pos + Vector3(0, 14.05, 0), 0.24, 0.42, 14, false)
	kit.call("bx", "iz.gilt", pos + Vector3(0, 14.48, 0), Vector3(0.06, 0.56, 0.06), false)
	# Animated Iziz Sun-and-Orb pennant + Protecting-Power signal yardarm
	var flag_n := Node3D.new()
	flag_n.name = "EmbassyMastPennant"
	flag_n.position = pos + Vector3(0.14, 12.4, 0.0)
	parent_zone.add_child(flag_n)
	var m_o := StandardMaterial3D.new(); m_o.albedo_color = Color.html("#e07a2a"); m_o.roughness = 0.72; m_o.cull_mode = BaseMaterial3D.CULL_DISABLED
	var m_g := StandardMaterial3D.new(); m_g.albedo_color = Color.html("#d2a84a"); m_g.metallic = 0.65; m_g.roughness = 0.36; m_g.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi_f := MeshInstance3D.new(); var bm_f := BoxMesh.new(); bm_f.size = Vector3(3.40, 1.55, 0.04)
	mi_f.mesh = bm_f; mi_f.material_override = m_o; mi_f.position = Vector3(1.70, 0.0, 0.0); mi_f.layers = int(parent_zone.call("layers"))
	flag_n.add_child(mi_f)
	var mi_s := MeshInstance3D.new(); var cm_s := CylinderMesh.new(); cm_s.top_radius = 0.38; cm_s.bottom_radius = 0.38; cm_s.height = 0.07
	mi_s.mesh = cm_s; mi_s.material_override = m_g; mi_s.position = Vector3(1.45, 0.0, 0.0); mi_s.rotation.x = PI * 0.5; mi_s.layers = int(parent_zone.call("layers"))
	flag_n.add_child(mi_s)
	return {"flag": flag_n, "base_y": pos.y + 12.4}


## 10. Emperor Vinzenda IX Bust Lararium with Fresh Hook-Recapture Victory Laurel (`iziz_vassal_bust_niche`)
static func add_vinzenda_lararium(kit: RefCounted, pos: Vector3, yaw_rad := 0.0) -> void:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	# Banded sandstone & Iziz orange brick pedestal + veined marble cornice
	kit.call("bx", "iz.sand.d", Vector3(0, 0.52, -0.02), Vector3(1.56, 1.04, 0.72), true)
	for sy: float in [0.28, 0.68]:
		kit.call("bx", "iz.orange", Vector3(0, sy, -0.01), Vector3(1.60, 0.08, 0.76), false)
	kit.call("bx", "iz.marble", Vector3(0, 1.10, 0.0), Vector3(1.68, 0.12, 0.80), true)
	kit.call("bx", "iz.gilt", Vector3(0, 0.48, 0.36), Vector3(0.76, 0.22, 0.04), false)
	# Teal-tiled arched niche flanked by fluted marble pilasters & stepped Art Deco gilt pediment
	kit.call("bx", "iz.marble.w", Vector3(0, 2.02, -0.26), Vector3(1.56, 1.72, 0.18), true)
	kit.call("bx", "iz.teal", Vector3(0, 2.02, -0.15), Vector3(1.04, 1.56, 0.06), false)
	for sx: float in [-0.62, 0.62]:
		kit.call("bx", "iz.marble", Vector3(sx, 2.00, 0.0), Vector3(0.28, 1.68, 0.54), true)
		kit.call("bx", "iz.gilt", Vector3(sx, 2.88, 0.0), Vector3(0.34, 0.09, 0.58), false)
	kit.call("bx", "iz.marble", Vector3(0, 3.00, 0.0), Vector3(1.70, 0.14, 0.66), false)
	kit.call("bx", "iz.gilt", Vector3(0, 3.16, -0.02), Vector3(1.20, 0.14, 0.56), false)
	kit.call("bx", "iz.orange", Vector3(0, 3.30, -0.04), Vector3(0.68, 0.12, 0.44), false)
	# Sculpted Emperor Vinzenda IX bust on turned bronze socle (shoulders, collar, neck, head + Victory Laurel!)
	kit.call("cyl", "iz.bronze", Vector3(0, 1.28, 0.06), 0.16, 0.24, 14, false)
	kit.call("bx", "iz.alabaster", Vector3(0, 1.54, 0.06), Vector3(0.56, 0.28, 0.28), false)
	kit.call("bx", "iz.crimson", Vector3(0, 1.58, 0.09), Vector3(0.58, 0.10, 0.26), false)
	kit.call("cyl", "iz.alabaster", Vector3(0, 1.76, 0.06), 0.09, 0.18, 12, false)
	kit.call("cyl", "iz.alabaster", Vector3(0, 1.98, 0.07), 0.14, 0.28, 14, false)
	# Fresh green-and-gilt Hook-Recapture Victory Laurel wreath crowning the Emperor's brow & draped below!
	kit.call("cyl", "iz.laurel", Vector3(0, 2.08, 0.07), 0.165, 0.07, 14, false)
	kit.call("cyl", "iz.gilt", Vector3(0, 2.12, 0.07), 0.155, 0.035, 14, false)
	for sx: float in [-0.36, 0.36]:
		kit.call("bx", "iz.laurel", Vector3(sx, 1.26, 0.36), Vector3(0.14, 0.36, 0.08), false)
	kit.call("bx", "iz.laurel", Vector3(0, 1.12, 0.38), Vector3(0.84, 0.12, 0.08), false)
	# Electric niche bulb suspended from pediment soffit
	kit.call("cyl", "iz.glow.elec", Vector3(0, 2.74, 0.12), 0.07, 0.14, 10, false)
	k.call("pop")


## 11. Imperial Legate's Audience Throne Dais (`iziz_vassal_governor_throne`)
static func add_legate_throne_dais(kit: RefCounted, pos: Vector3, yaw_rad := 0.0) -> void:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	# Two-step marble dais with gilt nosings & crimson carpet runner
	kit.call("bx", "iz.marble", Vector3(0, 0.09, 0.0), Vector3(4.20, 0.18, 2.80), true)
	kit.call("bx", "iz.gilt", Vector3(0, 0.17, 1.40), Vector3(4.20, 0.04, 0.06), false)
	kit.call("bx", "iz.marble.w", Vector3(0, 0.27, -0.22), Vector3(3.30, 0.18, 2.20), true)
	kit.call("bx", "iz.gilt", Vector3(0, 0.35, 0.88), Vector3(3.30, 0.04, 0.06), false)
	kit.call("bx", "iz.crimson", Vector3(0, 0.368, -0.10), Vector3(1.50, 0.02, 1.95), false)
	# Corner bronze electric torchere standards flanking the throne
	for sx: float in [-1.25, 1.25]:
		add_electric_torchere(kit, Vector3(sx, 0.36, 0.45), 1.95, true)
	# Hyper-mahogany & gilt curule Legate's throne with crimson velvet cushion & stepped Art Deco Sun-Orb back
	kit.call("bx", "iz.mahogany", Vector3(0, 0.56, -0.45), Vector3(1.26, 0.40, 0.84), true)
	kit.call("bx", "iz.teal", Vector3(0, 0.56, -0.02), Vector3(0.84, 0.22, 0.03), false)
	kit.call("bx", "iz.crimson", Vector3(0, 0.80, -0.45), Vector3(1.08, 0.12, 0.72), false)
	for sx: float in [-0.56, 0.56]:
		kit.call("bx", "iz.gilt", Vector3(sx, 0.90, -0.44), Vector3(0.14, 0.30, 0.82), false)
		kit.call("cyl", "iz.gilt", Vector3(sx, 1.10, -0.04), 0.07, 0.12, 10, false)
	kit.call("bx", "iz.mahogany", Vector3(0, 1.38, -0.92), Vector3(1.36, 2.04, 0.16), true)
	kit.call("bx", "iz.crimson", Vector3(0, 1.54, -0.82), Vector3(1.02, 1.32, 0.04), false)
	add_sun_orb_medallion(kit, Vector3(0, 2.15, -0.82), 0.42, Vector3(0, 0, 1))
	k.call("pop")


## 12. Art Deco Sun-Ray Bronze Lectern (`iziz_vassal_lectern`)
static func add_sun_ray_lectern(kit: RefCounted, pos: Vector3, yaw_rad := 0.0) -> void:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	kit.call("bx", "iz.marble", Vector3(0, 0.05, 0), Vector3(0.76, 0.10, 0.66), true)
	kit.call("bx", "iz.gilt", Vector3(0, 0.13, 0), Vector3(0.60, 0.06, 0.52), false)
	kit.call("cyl", "iz.bronze", Vector3(0, 0.62, 0), 0.11, 0.92, 12, true)
	add_sun_orb_medallion(kit, Vector3(0, 0.94, 0.10), 0.24, Vector3(0, 0, 1))
	kit.call("bx_rot", "iz.mahogany", Vector3(0, 1.20, 0.02), Vector3(0.84, 0.06, 0.56), Vector3(0.36, 0, 0), false)
	kit.call("bx_rot", "iz.parch", Vector3(0, 1.24, 0.02), Vector3(0.66, 0.04, 0.42), Vector3(0.36, 0, 0), false)
	# Crisp geometric brass & crimson Imperial ledger/azimuth markings (zero English!)
	kit.call("bx_rot", "iz.orange.d", Vector3(0, 1.268, 0.01), Vector3(0.48, 0.012, 0.03), Vector3(0.36, 0, 0), false)
	kit.call("bx_rot", "iz.brass",    Vector3(0, 1.266, 0.01), Vector3(0.03, 0.012, 0.30), Vector3(0.36, 0, 0), false)
	kit.call("bx_rot", "iz.crimson",  Vector3(0.18, 1.258, 0.11), Vector3(0.10, 0.018, 0.10), Vector3(0.36, 0, 0), false)
	kit.call("bx", "iz.crimson", Vector3(-0.08, 0.98, 0.28), Vector3(0.08, 0.26, 0.03), false)
	k.call("sol_box", -0.45, 0.0, -0.35, 0.45, 1.45, 0.35)
	k.call("pop")


## 13. Diplomatic Banquet Klinae Couch + Silver Service Table (varied cushions & tableware, z=1.28 knee clearance!)
static func add_banquet_klinae(kit: RefCounted, pos: Vector3, yaw_rad := 0.0, variant_i := 0) -> void:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	var cush_k: String = ["iz.crimson", "iz.silk.teal", "iz.banner.o", "iz.crimson"][variant_i % 4]
	var bols_k: String = ["iz.orange", "iz.gilt", "iz.teal", "iz.awning.c"][variant_i % 4]
	# Carved mahogany frame + bronze feet + upholstered mattress + padded bolster & rolled armrest
	for sx: float in [-0.92, 0.92]:
		for sz: float in [-0.38, 0.38]:
			kit.call("cyl", "iz.bronze", Vector3(sx, 0.18, sz), 0.055, 0.36, 10, false)
	kit.call("bx", "iz.mahogany", Vector3(0, 0.40, 0), Vector3(2.04, 0.14, 0.92), true)
	kit.call("bx", cush_k, Vector3(0, 0.54, 0), Vector3(1.94, 0.16, 0.84), false)
	kit.call("bx", "iz.mahogany", Vector3(0, 0.72, -0.44), Vector3(2.06, 0.62, 0.10), true)
	kit.call("bx", "iz.gilt.m", Vector3(0, 1.04, -0.44), Vector3(2.08, 0.05, 0.12), false)
	kit.call("hcyl", bols_k, Vector3(-0.82 if variant_i % 2 == 0 else 0.82, 0.68, 0.0), 0.12, 0.76, "z", 12, false)
	# Low veined-marble dining table set cleanly forward (z = 1.28 -> 0.87 m knee clearance, ZERO clipping!)
	kit.call("bx", "iz.marble", Vector3(0, 0.56, 1.28), Vector3(1.48, 0.08, 0.66), true)
	kit.call("bx", "iz.gilt", Vector3(0, 0.51, 1.28), Vector3(1.50, 0.03, 0.68), false)
	for sx: float in [-0.56, 0.56]:
		kit.call("bx", "iz.bronze", Vector3(sx, 0.26, 1.28), Vector3(0.10, 0.52, 0.48), false)
	# Rich diplomatic feast staging: silver platters, gilt ewers, glowing beeswax candlesticks, stacked wine craters & bread bowls!
	kit.call("cyl", "iz.steel", Vector3(-0.22 + float(variant_i % 2) * 0.34, 0.62, 1.28), 0.24, 0.04, 14, false)
	kit.call("cyl", "iz.gilt", Vector3(0.28, 0.68, 1.18), 0.055, 0.16, 10, false)
	kit.call("cyl", "iz.gilt", Vector3(0.46, 0.68, 1.36), 0.055, 0.16, 10, false)
	kit.call("cyl", "iz.bronze", Vector3(0.56, 0.72, 1.18), 0.04, 0.22, 8, false)
	kit.call("cyl", "iz.cream",  Vector3(0.56, 0.90, 1.18), 0.024, 0.16, 8, false)
	kit.call("cyl", "iz.glow.flame", Vector3(0.56, 1.01, 1.18), 0.022, 0.07, 8, false)
	if variant_i % 2 == 0:
		kit.call("cyl", "iz.terra", Vector3(-0.56, 0.80, 1.30), 0.11, 0.38, 12, false)
		kit.call("cyl", "iz.orange", Vector3(-0.18, 0.68, 1.28), 0.13, 0.10, 10, false)
		kit.call("cyl", "iz.gilt.m", Vector3(-0.34, 0.65, 1.14), 0.11, 0.07, 10, false)
		kit.call("cyl", "iz.crimson", Vector3(0.08, 0.67, 1.40), 0.09, 0.08, 10, false)
	else:
		kit.call("cyl", "iz.celadon", Vector3(-0.52, 0.78, 1.24), 0.12, 0.34, 12, false)
		kit.call("bx", "iz.parch", Vector3(-0.12, 0.62, 1.32), Vector3(0.38, 0.03, 0.26), false)
		kit.call("cyl", "iz.laurel", Vector3(0.14, 0.68, 1.26), 0.12, 0.09, 10, false)
		kit.call("cyl", "iz.brass", Vector3(-0.32, 0.74, 1.42), 0.07, 0.26, 10, false)
	k.call("pop")


## Sloped load-bearing battered masonry wall talus apron (guaranteed right-handed det=+1 outward batter -> zero coplanar, zero inverted normals!)
static func add_battered_talus(kit: RefCounted, p0: Vector3, p1: Vector3, h: float, base_proj: float, body_k := "iz.ashlar", cap_k := "iz.orange", out_dir := Vector3(0, 0, 1)) -> void:
	var seg := p1 - p0
	var length := Vector2(seg.x, seg.z).length()
	if length < 0.2:
		return
	var out_n := Vector3(out_dir.x, 0.0, out_dir.z).normalized()
	var side_v := Vector3.UP.cross(out_n).normalized()
	var mid := (p0 + p1) * 0.5
	var tilt := atan2(base_proj, h)
	var slope_h := Vector2(base_proj, h).length()
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(side_v, Vector3.UP, out_n), Vector3(mid.x, p0.y, mid.z)))
	# Lower stone footing shoe (embedded 3 cm below grade -> zero y=0.00 coplanar!) + tilted battered ashlar slope + beveled cap drip course
	kit.call("bx", body_k, Vector3(0.0, 0.16, base_proj * 0.52), Vector3(length, 0.38, base_proj * 1.04), false)
	kit.call("bx_rot", body_k, Vector3(0.0, h * 0.5, base_proj * 0.40), Vector3(length - 0.06, slope_h, maxf(0.28, base_proj * 0.78)), Vector3(-tilt, 0.0, 0.0), false)
	kit.call("bx", cap_k, Vector3(0.0, h + 0.09, base_proj * 0.20), Vector3(length + 0.06, 0.18, maxf(0.24, base_proj * 0.44)), false)
	k.call("pop")


## 14. Rival Noble Factor Counter (Getmastarz crimson/brass vs Goldanda teal/gilt) + Balance Scale + Fresh Lead Seal (#1)
static func add_factor_counter(kit: RefCounted, pos: Vector3, livery_k: String, length := 5.6, yaw_rad := 0.0, with_seal := false) -> void:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	kit.call("bx", "iz.hardwood", Vector3(0, 0.48, 0), Vector3(length, 0.96, 0.92), true)
	kit.call("bx", livery_k, Vector3(0, 0.48, 0.47), Vector3(length - 0.24, 0.68, 0.04), false)
	kit.call("bx", "iz.trav", Vector3(0, 0.99, 0.0), Vector3(length + 0.14, 0.08, 1.04), true)
	kit.call("bx", "iz.brass", Vector3(0, 0.93, 0.50), Vector3(length + 0.06, 0.04, 0.04), false)
	# Agate-beam brass assay balance scale in center
	kit.call("bx", "iz.marble.d", Vector3(0, 1.07, 0), Vector3(0.44, 0.08, 0.30), false)
	kit.call("cyl", "iz.brass", Vector3(0, 1.38, 0), 0.032, 0.56, 10, false)
	kit.call("bx", "iz.gilt", Vector3(0, 1.64, 0), Vector3(0.76, 0.035, 0.035), false)
	for sx: float in [-0.34, 0.34]:
		kit.call("cyl", "iz.brass", Vector3(sx, 1.44, 0), 0.012, 0.36, 6, false)
		kit.call("cyl", "iz.gilt", Vector3(sx, 1.24, 0), 0.13, 0.04, 12, false)
	# Open ledger books, stacks of gold quds / Talents & bankers' brass electric lamp
	kit.call("bx", "iz.parch", Vector3(-1.45, 1.06, 0.06), Vector3(0.54, 0.06, 0.38), false)
	kit.call("bx", "iz.parch", Vector3(1.55, 1.06, -0.04), Vector3(0.48, 0.06, 0.34), false)
	for ci in 4:
		kit.call("cyl", "iz.gilt", Vector3(0.72 + float(ci) * 0.10, 1.09, 0.14), 0.036, 0.11, 10, false)
	# Bankers' electric desk lamp
	kit.call("cyl", "iz.brass", Vector3(-2.10, 1.24, -0.14), 0.03, 0.40, 10, false)
	kit.call("bx", "iz.green.shade", Vector3(-2.10, 1.46, -0.14), Vector3(0.32, 0.12, 0.20), false)
	kit.call("bx", "iz.glow.elec", Vector3(-2.10, 1.40, -0.14), Vector3(0.24, 0.05, 0.14), false)
	# Object Met Three Times #1: Freshly cast lead 0.5 t Imperial Diplomatic Pouch Seal beside balance!
	if with_seal:
		kit.call("bx", "iz.velvet", Vector3(0.54, 1.045, -0.18), Vector3(0.32, 0.03, 0.24), false)
		kit.call("cyl", "iz.lead", Vector3(0.54, 1.08, -0.18), 0.075, 0.04, 14, false)
		kit.call("cyl", "iz.gilt", Vector3(0.54, 1.105, -0.18), 0.045, 0.015, 12, false)
	k.call("pop")


## 15. Two Horns 4% Split-Tally Wooden Notch Board (richly detailed BOTH faces -> never a blank plank!)
static func add_two_horns_tally_board(kit: RefCounted, pos: Vector3, yaw_rad := 0.0) -> void:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	kit.call("bx", "iz.hardwood", Vector3(0, 1.38, 0), Vector3(1.68, 1.28, 0.12), false)
	kit.call("bx", "iz.orange.d", Vector3(0, 2.02, 0.0), Vector3(1.78, 0.16, 0.20), false)
	kit.call("bx", "iz.gilt", Vector3(0, 2.12, 0.0), Vector3(1.60, 0.05, 0.16), false)
	for sx: float in [-0.76, 0.76]:
		kit.call("bx", "iz.hardwood", Vector3(sx, 0.96, 0), Vector3(0.14, 1.92, 0.14), true)
		kit.call("bx", "iz.trav", Vector3(sx, 0.10, 0), Vector3(0.32, 0.20, 0.42), true)
	# Double-sided cream parchment customs tariff plaque + hanging notched cedar split-tally sticks on BOTH sides!
	for fz: float in [-1.0, 1.0]:
		kit.call("bx", "iz.parch", Vector3(0, 1.66, fz * 0.07), Vector3(1.42, 0.34, 0.025), false)
		kit.call("bx", "iz.orange", Vector3(0, 1.76, fz * 0.088), Vector3(1.22, 0.05, 0.015), false)
		kit.call("bx", "iz.teal", Vector3(-0.34, 1.60, fz * 0.088), Vector3(0.56, 0.06, 0.015), false)
		kit.call("bx", "iz.crimson", Vector3(0.42, 1.60, fz * 0.088), Vector3(0.20, 0.16, 0.015), false)
		for ti in 6:
			var tx := -0.55 + float(ti) * 0.22
			kit.call("bx", "iz.crate", Vector3(tx, 1.16, fz * 0.085), Vector3(0.07, 0.44, 0.035), false)
			kit.call("bx", "iz.crimson", Vector3(tx, 1.34, fz * 0.105), Vector3(0.04, 0.07, 0.02), false)
			kit.call("bx", "iz.gilt", Vector3(tx, 1.02, fz * 0.105), Vector3(0.06, 0.04, 0.02), false)
	# Hanging brass customs tally bell on right post
	kit.call("cyl", "iz.brass", Vector3(0.92, 1.76, 0.0), 0.10, 0.18, 12, false)
	k.call("pop")


## 16. Legate's Inlaid Crater & Catch-Road Map Table (`iziz_court_map_table`) + Live Catulus Telemetry Beacon!
static func add_crater_map_table(kit: RefCounted, parent_zone: Node3D, pos: Vector3) -> Dictionary:
	# Fluted hyper-mahogany legs with bronze shoes, H-stretcher, gilt-moulded apron & veined marble slab
	for sx: float in [-1.52, 1.52]:
		for sz: float in [-0.84, 0.84]:
			kit.call("cyl", "iz.bronze", pos + Vector3(sx, 0.06, sz), 0.08, 0.12, 12, false)
			kit.call("cyl", "iz.mahogany", pos + Vector3(sx, 0.44, sz), 0.075, 0.68, 12, false)
	for sx: float in [-1.52, 1.52]:
		kit.call("bx", "iz.hardwood", pos + Vector3(sx, 0.24, 0.0), Vector3(0.06, 0.06, 1.64), false)
	kit.call("bx", "iz.bronze", pos + Vector3(0.0, 0.24, 0.0), Vector3(3.04, 0.06, 0.06), false)
	kit.call("bx", "iz.mahogany", pos + Vector3(0.0, 0.80, 0.0), Vector3(3.40, 0.14, 2.04), true)
	kit.call("bx", "iz.gilt", pos + Vector3(0.0, 0.88, 0.0), Vector3(3.48, 0.03, 2.12), false)
	kit.call("bx", "iz.marble", pos + Vector3(0.0, 0.93, 0.0), Vector3(3.56, 0.08, 2.20), true)
	# Contoured opus-sectile relief: Ring Sea (teal), stepped Crater Rim & Central Peak, Islands, Catch Road, Lake Erehwon
	kit.call("cyl", "iz.teal", pos + Vector3(-0.35, 0.985, 0.05), 0.84, 0.03, 24, false)
	kit.call("cyl", "iz.sand.d", pos + Vector3(-0.35, 1.005, 0.05), 0.56, 0.04, 20, false)
	kit.call("cyl", "iz.sand", pos + Vector3(-0.35, 1.030, 0.05), 0.36, 0.04, 18, false)
	kit.call("cyl", "iz.orange.d", pos + Vector3(-0.35, 1.055, 0.05), 0.14, 0.05, 14, false) # Central Citadel mesa
	kit.call("cyl", "iz.trav", pos + Vector3(-0.88, 1.005, -0.34), 0.18, 0.03, 12, false) # Outer Ring Isle
	kit.call("cyl", "iz.water.lake", pos + Vector3(1.08, 0.985, -0.35), 0.48, 0.03, 18, false)
	kit.call("beam", "iz.bronze", pos + Vector3(-0.15, 1.01, 0.0), pos + Vector3(1.02, 1.01, -0.32), 0.08, 0.028, false)
	# Engraved brass compass rose + open dividers + unrolled parchment campaign dossier on map edges!
	kit.call("cyl", "iz.gilt", pos + Vector3(1.18, 0.985, 0.52), 0.18, 0.02, 16, false)
	kit.call("beam", "iz.brass", pos + Vector3(0.45, 0.99, 0.62), pos + Vector3(0.74, 0.99, 0.44), 0.022, 0.022, false)
	kit.call("beam", "iz.brass", pos + Vector3(0.45, 0.99, 0.62), pos + Vector3(0.78, 0.99, 0.72), 0.022, 0.022, false)
	kit.call("bx", "iz.parch", pos + Vector3(-1.26, 0.985, -0.56), Vector3(0.62, 0.03, 0.48), false)
	kit.call("bx", "iz.crimson", pos + Vector3(-1.12, 1.005, -0.44), Vector3(0.08, 0.02, 0.08), false) # wax seal
	# Strategic campaign front pins: Hook (gilt-orange victory), Voth (crimson threat), Talia, Pylon, Erehwon!
	var pins := [
		[Vector3(-0.42, 1.10, -0.24), "iz.orange"],  # Newly recaptured Hook!
		[Vector3(-0.82, 1.10,  0.22), "iz.crimson"], # Voth counter-push!
		[Vector3( 0.16, 1.10, -0.10), "iz.gilt"],    # Talia (Historians Keepwell)
		[Vector3(-0.08, 1.10,  0.28), "iz.gilt"],    # Pylon
		[Vector3( 1.02, 1.10, -0.32), "iz.teal"],    # Erehwon Mission!
	]
	for pv: Array in pins:
		var pp: Vector3 = pos + (pv[0] as Vector3)
		kit.call("cyl", "iz.bronze", pp + Vector3(0, -0.02, 0), 0.015, 0.16, 8, false)
		kit.call("cyl", str(pv[1]), pp + Vector3(0, 0.08, 0), 0.052, 0.095, 10, false)
	# Rolled parchment maps & brass tube at SW corner
	kit.call("hcyl", "iz.parch", pos + Vector3(-1.35, 1.01, 0.72), 0.042, 0.62, "x", 10, false)
	kit.call("hcyl", "iz.parch", pos + Vector3(-1.32, 1.01, 0.84), 0.038, 0.54, "x", 10, false)

	# Cross-Zone Link #2: Live Catulus Telemetry Beacon Lamp on table edge!
	var m_b := StandardMaterial3D.new()
	m_b.albedo_color = Color(1.0, 0.70, 0.20)
	m_b.emission_enabled = true
	m_b.emission = Color(1.0, 0.60, 0.12)
	m_b.emission_energy_multiplier = 0.8
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new(); sm.radius = 0.075; sm.height = 0.15
	mi.mesh = sm; mi.material_override = m_b
	mi.position = pos + Vector3(1.42, 1.06, 0.76)
	mi.layers = int(parent_zone.call("layers"))
	parent_zone.add_child(mi)
	kit.call("cyl", "iz.brass", pos + Vector3(1.42, 1.00, 0.76), 0.09, 0.06, 12, false)
	return {"beacon_mat": m_b}


## 17. Imperial Legate's Brass Armillary Sphere on Mahogany Plinth
static func add_brass_armillary(kit: RefCounted, pos: Vector3) -> void:
	kit.call("bx", "iz.mahogany", pos + Vector3(0, 0.45, 0), Vector3(0.76, 0.90, 0.76), true)
	kit.call("bx", "iz.marble", pos + Vector3(0, 0.94, 0), Vector3(0.84, 0.08, 0.84), false)
	kit.call("cyl", "iz.bronze", pos + Vector3(0, 1.12, 0), 0.09, 0.28, 12, false)
	var c := pos + Vector3(0, 1.66, 0)
	kit.call("cyl", "iz.gilt", c, 0.11, 0.18, 12, false)
	# Three intersecting faceted celestial brass rings (12 segments each)
	for ring_i in 3:
		var r := 0.46 - float(ring_i) * 0.05
		var rot := Vector3(0.0, float(ring_i) * 0.65, float(ring_i) * 0.78)
		var b := Basis.from_euler(rot)
		for si in 12:
			var a0 := float(si) * TAU / 12.0
			var a1 := float(si + 1) * TAU / 12.0
			var p0 := c + b * Vector3(cos(a0) * r, sin(a0) * r, 0.0)
			var p1 := c + b * Vector3(cos(a1) * r, sin(a1) * r, 0.0)
			kit.call("beam", "iz.brass" if ring_i != 1 else "iz.gilt", p0, p1, 0.032, 0.032, false)


## 18. Watch Intelligence "Quiet-Copy" Optical Bench (Green-Shaded Lamp, Disassembled Republic Spyglass,
##     Deviser Sonic Rubbing, Cracked Crescent-Nick Lead Seal #2 & Live Radio Cipher Ticker!)
static func add_quiet_copy_bench(kit: RefCounted, parent_zone: Node3D, pos: Vector3) -> Dictionary:
	kit.call("bx", "iz.hardwood", pos + Vector3(0, 0.42, 0), Vector3(1.10, 0.84, 4.40), true)
	kit.call("bx", "iz.velvet", pos + Vector3(0, 0.855, 0), Vector3(0.98, 0.03, 4.24), false)
	# Focused green-shaded brass optical desk lamp!
	kit.call("cyl", "iz.brass", pos + Vector3(-0.34, 1.12, -0.40), 0.035, 0.52, 10, false)
	kit.call("bx", "iz.green.shade", pos + Vector3(-0.22, 1.40, -0.40), Vector3(0.36, 0.14, 0.52), false)
	kit.call("bx", "iz.glow.green", pos + Vector3(-0.22, 1.32, -0.40), Vector3(0.28, 0.05, 0.42), false)
	# Disassembled Iron Republic prism spyglass (brass tube halves, exposed glass prism lenses, caliper)
	kit.call("hcyl", "iz.brass", pos + Vector3(0.08, 0.92, -0.82), 0.058, 0.46, "z", 12, false)
	kit.call("hcyl", "iz.gunmetal", pos + Vector3(0.22, 0.91, -0.24), 0.048, 0.34, "z", 12, false)
	kit.call("cyl", "iz.glass.clear", pos + Vector3(-0.08, 0.91, -0.32), 0.068, 0.05, 12, false)
	kit.call("cyl", "iz.glow.crt", pos + Vector3(0.06, 0.91, -0.02), 0.055, 0.04, 10, false)
	# Rare Devisers sonic-resonator charcoal rubbing parchment sheet
	kit.call("bx", "iz.parch", pos + Vector3(0.04, 0.885, 0.68), Vector3(0.64, 0.025, 0.86), false)
	kit.call("cyl", "iz.iron", pos + Vector3(0.04, 0.905, 0.68), 0.22, 0.015, 16, false)
	# Object Met Three Times #2: Cracked & Re-Soldered Crescent-Nick Lead Diplomatic Pouch Seal!
	kit.call("bx", "iz.lacquer.b", pos + Vector3(-0.18, 0.89, 1.48), Vector3(0.36, 0.04, 0.30), false)
	kit.call("cyl", "iz.lead", pos + Vector3(-0.18, 0.93, 1.48), 0.085, 0.045, 14, false)
	kit.call("bx", "iz.glow.red", pos + Vector3(-0.14, 0.955, 1.50), Vector3(0.07, 0.015, 0.02), false) # crescent nick highlight
	# Cross-Zone Link #3: Live Ancient-Radio Cipher Ticker with animated fresh paper strip!
	kit.call("bx", "iz.gunmetal", pos + Vector3(0.18, 1.02, -1.62), Vector3(0.42, 0.32, 0.46), false)
	kit.call("cyl", "iz.brass", pos + Vector3(0.18, 1.22, -1.62), 0.10, 0.08, 12, false)
	var strip := MeshInstance3D.new()
	var bm_s := BoxMesh.new(); bm_s.size = Vector3(0.14, 0.02, 0.56)
	var ms := StandardMaterial3D.new(); ms.albedo_color = Color(0.92, 0.86, 0.70); ms.emission_enabled = true; ms.emission = Color(0.28, 0.88, 0.56); ms.emission_energy_multiplier = 0.2
	strip.mesh = bm_s; strip.material_override = ms
	strip.position = pos + Vector3(0.18, 0.90, -1.24)
	strip.layers = int(parent_zone.call("layers"))
	parent_zone.add_child(strip)
	return {"ticker_strip": strip, "ticker_mat": ms}


## 19. Salvagers' Repaired Ancient-Radio Relay Console (`iziz_vassal_ancient_radio`, +11.0 m — WARM AMBER VACUUM-TUBE RIG!)
static func add_ancient_radio_console(kit: RefCounted, parent_zone: Node3D, pos: Vector3, yaw_rad := 0.0) -> Dictionary:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	# Heavy turned mahogany operator's desk with under-drawer & brass pulls
	for sx: float in [-0.96, 0.96]:
		for sz: float in [-0.38, 0.38]:
			kit.call("cyl", "iz.mahogany", Vector3(sx, 0.40, sz), 0.06, 0.80, 12, false)
	kit.call("bx", "iz.mahogany", Vector3(0, 0.84, 0), Vector3(2.24, 0.09, 0.98), true)
	kit.call("bx", "iz.hardwood", Vector3(0, 0.72, 0.0), Vector3(1.94, 0.16, 0.78), false)
	# Reclaimed Ancient alloy transceiver cabinet with stepped brass face bezel, 6 tuning dials & toggle switches
	kit.call("bx", "iz.gunmetal", Vector3(-0.22, 1.24, -0.08), Vector3(1.30, 0.74, 0.56), true)
	kit.call("bx", "iz.ancient",  Vector3(-0.22, 1.24, -0.10), Vector3(1.24, 0.68, 0.54), false)
	kit.call("bx", "iz.bronze",   Vector3(-0.22, 1.64, -0.08), Vector3(1.26, 0.07, 0.48), false)
	# Recessed dark brass scope bezel & crisp vertical/horizontal calibration hairlines over warm amber dial!
	kit.call("bx", "iz.iron", Vector3(-0.26, 1.35, 0.19), Vector3(0.84, 0.44, 0.04), false)
	kit.call("bx", "iz.brass", Vector3(-0.26, 1.35, 0.232), Vector3(0.02, 0.34, 0.012), false)
	kit.call("bx", "iz.brass", Vector3(-0.26, 1.35, 0.232), Vector3(0.72, 0.02, 0.012), false)
	for di in 6:
		kit.call("hcyl", "iz.brass", Vector3(-0.74 + float(di) * 0.20, 1.02, 0.22), 0.042, 0.05, "z", 12, false)
	# Brass frequency plaque + warm-amber brass banker's task lamp + coiled leather/brass headphones + logbook on desk!
	kit.call("bx", "iz.parch", Vector3(-0.68, 0.90, 0.32), Vector3(0.46, 0.03, 0.30), false)
	kit.call("cyl", "iz.leather", Vector3(0.24, 0.94, 0.34), 0.085, 0.07, 10, false) # headphone earcup 1
	kit.call("cyl", "iz.leather", Vector3(0.42, 0.94, 0.30), 0.085, 0.07, 10, false) # headphone earcup 2
	kit.call("beam", "iz.brass", Vector3(0.24, 0.96, 0.34), Vector3(0.42, 0.96, 0.30), 0.02, 0.02, false)
	kit.call("cyl", "iz.brass", Vector3(-0.98, 1.18, 0.14), 0.028, 0.54, 10, false)
	kit.call("cyl", "iz.copper.warm", Vector3(-0.90, 1.44, 0.16), 0.16, 0.10, 12, false)
	kit.call("cyl", "iz.glow.amber", Vector3(-0.90, 1.38, 0.16), 0.09, 0.08, 10, false)
	# Salvaged iron battery pack, 5 warm-amber glowing vacuum tubes in brass sockets, braided copper patch cables!
	kit.call("bx", "iz.iron", Vector3(0.72, 1.12, -0.06), Vector3(0.50, 0.48, 0.46), true)
	for ti in 5:
		var tx := 0.52 + float(ti) * 0.10
		kit.call("cyl", "iz.brass", Vector3(tx, 1.39, -0.06), 0.038, 0.06, 10, false)
		kit.call("cyl", "iz.glow.amber", Vector3(tx, 1.50, -0.06), 0.030, 0.18, 10, false)
	kit.call("beam", "iz.copper.warm", Vector3(0.48, 1.20, -0.04), Vector3(0.36, 1.34, 0.08), 0.026, 0.026, false)
	kit.call("beam", "iz.copper.warm", Vector3(0.48, 1.08, 0.04), Vector3(0.36, 1.14, 0.12), 0.022, 0.022, false)
	k.call("pop")

	# Live WARM AMBER Vacuum-Tube Oscilloscope Panel (never harsh cold cyan-white!)
	var m_crt := StandardMaterial3D.new()
	m_crt.albedo_color = Color(0.98, 0.64, 0.22)
	m_crt.emission_enabled = true
	m_crt.emission = Color(1.00, 0.58, 0.16)
	m_crt.emission_energy_multiplier = 1.45
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = Vector3(0.74, 0.34, 0.035)
	mi.mesh = bm; mi.material_override = m_crt
	mi.position = pos + Basis(Vector3.UP, yaw_rad) * Vector3(-0.26, 1.35, 0.21)
	mi.rotation.y = yaw_rad
	mi.layers = int(parent_zone.call("layers"))
	parent_zone.add_child(mi)
	return {"crt_mat": m_crt}


## 20. Gimbaled Roof Optical Heliograph (`iziz_court_heliograph`, +22.0 m — Brass Azimuth Ring, U-Yoke & Sighting Tube!)
static func add_heliograph_rig(kit: RefCounted, parent_zone: Node3D, pos: Vector3) -> Dictionary:
	kit.call("bx", "iz.ashlar", pos + Vector3(0, 0.36, 0), Vector3(1.44, 0.72, 1.44), true)
	kit.call("bx", "iz.orange.d", pos + Vector3(0, 0.76, 0), Vector3(1.52, 0.10, 1.52), false)
	# Engraved circular brass azimuth dial ring + heavy bronze tripod/column pedestal
	kit.call("cyl", "iz.brass", pos + Vector3(0, 0.85, 0), 0.58, 0.08, 16, false)
	kit.call("cyl", "iz.iron",  pos + Vector3(0, 0.90, 0), 0.44, 0.04, 16, false)
	kit.call("cyl", "iz.bronze", pos + Vector3(0, 1.16, 0), 0.13, 0.56, 12, true)
	# Animated gimbaled U-trunnion mirror yoke facing Lake Erehwon & Strongbow Lift
	var yoke := Node3D.new()
	yoke.name = "HeliographGimbal"
	yoke.position = pos + Vector3(0, 1.56, 0)
	parent_zone.add_child(yoke)
	var m_br := StandardMaterial3D.new(); m_br.albedo_color = Color.html("#cfa450"); m_br.metallic = 0.86; m_br.roughness = 0.28
	var m_ir := StandardMaterial3D.new(); m_ir.albedo_color = Color.html("#3c3632"); m_ir.metallic = 0.80; m_ir.roughness = 0.38
	var m_mir := StandardMaterial3D.new(); m_mir.albedo_color = Color(0.95, 0.92, 0.82); m_mir.metallic = 0.94; m_mir.roughness = 0.12; m_mir.emission_enabled = true; m_mir.emission = Color(1.0, 0.88, 0.56); m_mir.emission_energy_multiplier = 0.45
	var zlay := int(parent_zone.call("layers"))
	# U-shaped twin brass trunnion cradle arms & elevation handwheel
	var mi_ub := MeshInstance3D.new(); var bm_ub := BoxMesh.new(); bm_ub.size = Vector3(1.02, 0.08, 0.12)
	mi_ub.mesh = bm_ub; mi_ub.material_override = m_br; mi_ub.position = Vector3(0, -0.34, 0); mi_ub.layers = zlay; yoke.add_child(mi_ub)
	for sx: float in [-0.48, 0.48]:
		var mi_ua := MeshInstance3D.new(); var bm_ua := BoxMesh.new(); bm_ua.size = Vector3(0.08, 0.44, 0.10)
		mi_ua.mesh = bm_ua; mi_ua.material_override = m_br; mi_ua.position = Vector3(sx, -0.14, 0); mi_ua.layers = zlay; yoke.add_child(mi_ua)
	var mi_wh := MeshInstance3D.new(); var cm_wh := CylinderMesh.new(); cm_wh.top_radius = 0.14; cm_wh.bottom_radius = 0.14; cm_wh.height = 0.04
	mi_wh.mesh = cm_wh; mi_wh.material_override = m_ir; mi_wh.position = Vector3(-0.56, 0.04, 0); mi_wh.rotation.z = PI * 0.5; mi_wh.layers = zlay; yoke.add_child(mi_wh)
	# Octagonal signaling mirror + heavy brass bezel + central peep-shutter + side brass sighting telescope!
	var mi_d := MeshInstance3D.new(); var cm_d := CylinderMesh.new(); cm_d.top_radius = 0.40; cm_d.bottom_radius = 0.40; cm_d.height = 0.05; cm_d.radial_segments = 8
	mi_d.mesh = cm_d; mi_d.material_override = m_mir; mi_d.rotation.x = PI * 0.42; mi_d.layers = zlay; yoke.add_child(mi_d)
	var mi_r := MeshInstance3D.new(); var cm_r := CylinderMesh.new(); cm_r.top_radius = 0.46; cm_r.bottom_radius = 0.46; cm_r.height = 0.06; cm_r.radial_segments = 8
	mi_r.mesh = cm_r; mi_r.material_override = m_br; mi_r.position = Vector3(0, -0.02, -0.02); mi_r.rotation.x = PI * 0.42; mi_r.layers = zlay; yoke.add_child(mi_r)
	var mi_t := MeshInstance3D.new(); var cm_t := CylinderMesh.new(); cm_t.top_radius = 0.048; cm_t.bottom_radius = 0.058; cm_t.height = 0.78
	mi_t.mesh = cm_t; mi_t.material_override = m_br; mi_t.position = Vector3(0.56, 0.10, 0.0); mi_t.rotation.x = PI * 0.5; mi_t.layers = zlay; yoke.add_child(mi_t)
	var mi_ey := MeshInstance3D.new(); var cm_ey := CylinderMesh.new(); cm_ey.top_radius = 0.068; cm_ey.bottom_radius = 0.068; cm_ey.height = 0.10
	mi_ey.mesh = cm_ey; mi_ey.material_override = m_ir; mi_ey.position = Vector3(0.56, 0.10, -0.38); mi_ey.rotation.x = PI * 0.5; mi_ey.layers = zlay; yoke.add_child(mi_ey)
	return {"yoke": yoke, "mirror_mat": m_mir}


## 21. Subterranean 0.5 t Customs-Immune Diplomatic Pouch Weigh-Cage (498/500 kg + Tampered Crescent-Nick Black Crate #3!)
static func add_pouch_weigh_cage(kit: RefCounted, pos: Vector3, ceil_y: float) -> void:
	# Overhead heavy iron steelyard suspension beam anchored directly into vault ceiling!
	var beam_y := ceil_y - 0.34
	kit.call("bx", "iz.iron", Vector3(pos.x, beam_y, pos.z), Vector3(3.60, 0.22, 0.26), false)
	for sx: float in [-1.50, 1.50]:
		kit.call("bx", "iz.iron", Vector3(pos.x + sx, (pos.y + ceil_y) * 0.5, pos.z), Vector3(0.22, ceil_y - pos.y, 0.22), true)
	# Heavy steelyard balance lever + sliding bronze 500 kg counterweight near far limit (498 kg!)
	kit.call("bx", "iz.brass", Vector3(pos.x + 0.35, beam_y - 0.22, pos.z), Vector3(2.80, 0.09, 0.09), false)
	kit.call("cyl", "iz.gilt", Vector3(pos.x + 1.58, beam_y - 0.48, pos.z), 0.16, 0.34, 12, false)
	# Four bold suspension chains down to iron-barred weigh-cage platform
	var plat_y := pos.y + 0.24
	for sx: float in [-1.05, 1.05]:
		for sz: float in [-0.85, 0.85]:
			kit.call("beam", "iz.iron", Vector3(pos.x + sx * 0.65, beam_y - 0.24, pos.z + sz * 0.35),
				Vector3(pos.x + sx, plat_y + 1.50, pos.z + sz), 0.045, 0.045, false)
			kit.call("bx", "iz.iron", Vector3(pos.x + sx, plat_y + 0.78, pos.z + sz), Vector3(0.08, 1.56, 0.08), false)
	kit.call("bx", "iz.iron", Vector3(pos.x, plat_y, pos.z), Vector3(2.30, 0.12, 1.90), true)
	# Side iron cage rails
	for ry: float in [0.65, 1.35]:
		kit.call("bx", "iz.iron", Vector3(pos.x, plat_y + ry, pos.z - 0.85), Vector3(2.20, 0.05, 0.05), false)
		kit.call("bx", "iz.iron", Vector3(pos.x - 1.05, plat_y + ry, pos.z), Vector3(0.05, 0.05, 1.75), false)
		kit.call("bx", "iz.iron", Vector3(pos.x + 1.05, plat_y + ry, pos.z), Vector3(0.05, 0.05, 1.75), false)
	# Legal rare-earth ore crates stacked on the left & back of the weigh-cage
	kit.call("bx", "iz.crate", Vector3(pos.x - 0.48, plat_y + 0.36, pos.z - 0.28), Vector3(0.84, 0.60, 0.72), true)
	kit.call("bx", "iz.crate", Vector3(pos.x + 0.42, plat_y + 0.36, pos.z - 0.34), Vector3(0.76, 0.60, 0.68), true)
	kit.call("bx", "iz.crate", Vector3(pos.x - 0.42, plat_y + 0.90, pos.z - 0.28), Vector3(0.72, 0.48, 0.62), false)
	# Object Met Three Times #3: TAMPERED BLACK-LACQUER CONTRABAND CRATE WITH CRESCENT-NICK LEAD SEAL!
	kit.call("bx", "iz.lacquer.b", Vector3(pos.x + 0.36, plat_y + 0.34, pos.z + 0.34), Vector3(0.86, 0.56, 0.62), true)
	kit.call("bx", "iz.brass", Vector3(pos.x + 0.36, plat_y + 0.63, pos.z + 0.34), Vector3(0.88, 0.03, 0.06), false)
	kit.call("hcyl", "iz.lead", Vector3(pos.x + 0.36, plat_y + 0.44, pos.z + 0.66), 0.085, 0.04, "z", 14, false)
	kit.call("bx", "iz.glow.red", Vector3(pos.x + 0.40, plat_y + 0.46, pos.z + 0.685), Vector3(0.065, 0.018, 0.015), false)


## 22. Reusable Lived-In Embassy Clutter: Crate Stacks, Actuator Racks, Bookshelves, Watch Bunks, Palms!
static func add_crate_stack(kit: RefCounted, pos: Vector3, style := "ore", yaw_rad := 0.0) -> void:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	var c1 := "iz.crate"
	var band := "iz.orange.paint" if style == "mech" else ("iz.teal" if style == "ore" else "iz.iron")
	kit.call("bx", c1, Vector3(-0.42, 0.36, 0.0), Vector3(0.82, 0.72, 0.74), true)
	kit.call("bx", band, Vector3(-0.42, 0.36, 0.38), Vector3(0.84, 0.12, 0.025), false)
	kit.call("bx", c1, Vector3(0.46, 0.32, 0.06), Vector3(0.76, 0.64, 0.68), true)
	kit.call("bx", band, Vector3(0.46, 0.32, 0.41), Vector3(0.78, 0.10, 0.025), false)
	kit.call("bx", c1, Vector3(-0.08, 0.96, -0.04), Vector3(0.68, 0.50, 0.60), false)
	if style == "ore":
		kit.call("bx", "iz.glow.ore", Vector3(-0.08, 1.24, -0.04), Vector3(0.36, 0.08, 0.28), false)
	k.call("pop")


static func add_actuator_rack(kit: RefCounted, pos: Vector3, length := 4.4, yaw_rad := 0.0) -> void:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	var hw := length * 0.5
	for sx: float in [-hw, 0.0, hw]:
		for sz: float in [-0.42, 0.42]:
			kit.call("bx", "iz.iron", Vector3(sx, 1.35, sz), Vector3(0.10, 2.70, 0.10), true)
	for sy: float in [0.45, 1.30, 2.15]:
		kit.call("bx", "iz.hardwood", Vector3(0, sy, 0), Vector3(length + 0.14, 0.08, 0.90), false)
	# Varied authentic salvage assemblies: brass hydraulics, spoked flywheels, copper coils, orange armor plates & tool bins!
	var n_bays := maxi(3, int(length / 1.1))
	for i in n_bays:
		var rx := -hw + 0.55 + float(i) * ((length - 1.10) / float(maxi(1, n_bays - 1)))
		if i % 2 == 0:
			# Brass hydraulic piston + spoked iron gear wheel on lower/mid shelf
			kit.call("hcyl", "iz.bronze", Vector3(rx, 0.66, 0.0), 0.13, 0.68, "z", 12, false)
			kit.call("hcyl", "iz.steel", Vector3(rx, 0.66, 0.36), 0.055, 0.32, "z", 10, false)
			kit.call("hcyl", "iz.brass", Vector3(rx, 1.54, 0.0), 0.24, 0.10, "x", 14, false)
			kit.call("bx", "iz.iron", Vector3(rx, 1.54, 0.0), Vector3(0.14, 0.44, 0.06), false)
		else:
			# Coiled copper servo bundle + orange riveted drone armor housing
			kit.call("cyl", "iz.copper.warm", Vector3(rx, 0.72, 0.0), 0.24, 0.42, 12, false)
			kit.call("bx", "iz.orange.paint", Vector3(rx, 1.52, 0.0), Vector3(0.46, 0.32, 0.44), false)
			kit.call("bx", "iz.gunmetal", Vector3(rx, 1.52, 0.23), Vector3(0.32, 0.16, 0.04), false)
		kit.call("bx", "iz.crate" if i % 2 == 0 else "iz.gunmetal", Vector3(rx, 2.40, 0.0), Vector3(0.58, 0.38, 0.54), false)
		if i % 2 == 1:
			kit.call("bx", "iz.orange.paint", Vector3(rx, 2.40, 0.28), Vector3(0.42, 0.10, 0.03), false)
	k.call("sol_box", -hw - 0.08, 0.0, -0.48, hw + 0.08, 2.70, 0.48)
	k.call("pop")


static func add_bookshelf(kit: RefCounted, pos: Vector3, w := 2.4, h := 2.7, yaw_rad := 0.0) -> void:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	kit.call("bx", "iz.mahogany", Vector3(0, h * 0.5, -0.18), Vector3(w, h, 0.10), true)
	for sx: float in [-w * 0.5 + 0.06, w * 0.5 - 0.06]:
		kit.call("bx", "iz.mahogany", Vector3(sx, h * 0.5, 0.02), Vector3(0.12, h, 0.44), true)
	kit.call("bx", "iz.gilt.m", Vector3(0, h + 0.05, 0.04), Vector3(w + 0.12, 0.10, 0.52), false)
	var rows := 5
	var bcols := ["iz.crimson", "iz.teal.d", "iz.orange.d", "iz.leather", "iz.parch"]
	for ri in rows:
		var sy := 0.26 + float(ri) * ((h - 0.42) / float(rows))
		kit.call("bx", "iz.hardwood.l", Vector3(0, sy, 0.02), Vector3(w - 0.16, 0.05, 0.40), false)
		var nb := int((w - 0.30) / 0.14)
		for bi in nb:
			var bx_x := -(w - 0.34) * 0.5 + float(bi) * 0.14 + 0.05
			var bh := 0.24 + float((bi * 7 + ri * 3) % 4) * 0.03
			kit.call("bx", bcols[(bi + ri * 2) % bcols.size()], Vector3(bx_x, sy + 0.03 + bh * 0.5, 0.04), Vector3(0.10, bh, 0.28), false)
	k.call("pop")


static func add_courtyard_palm(kit: RefCounted, pos: Vector3, h := 5.8) -> void:
	# Stepped sandstone & teal-tile courtyard planter + herb bushes + curved ringed palm trunk + 14 layered drooping fronds!
	kit.call("bx", "iz.sand", pos + Vector3(0, 0.32, 0), Vector3(1.80, 0.64, 1.80), true)
	kit.call("bx", "iz.teal", pos + Vector3(0, 0.36, 0), Vector3(1.86, 0.22, 1.86), false)
	kit.call("bx", "iz.orange", pos + Vector3(0, 0.62, 0), Vector3(1.88, 0.08, 1.88), false)
	kit.call("bx", "iz.soil", pos + Vector3(0, 0.655, 0), Vector3(1.52, 0.05, 1.52), false)
	# Lush planted desert-rosemary & laurel herb tufts around palm root
	for hi in 4:
		var ha := float(hi) * PI * 0.5 + 0.4
		kit.call("cyl", "iz.laurel", pos + Vector3(cos(ha) * 0.50, 0.80, sin(ha) * 0.50), 0.24, 0.32, 8, false)
	var prev := pos + Vector3(0, 0.64, 0)
	for si in 6:
		var t := float(si + 1) / 6.0
		var nxt := pos + Vector3(sin(t * 1.9) * 0.46, 0.64 + (h - 0.85) * t, cos(t * 1.6) * 0.28 - 0.28)
		var r := lerpf(0.22, 0.12, t)
		kit.call("beam", "iz.palm.bark", prev, nxt, r * 2.0, r * 2.0, si < 2)
		# Ringed palm bark leaf-scar collar every segment!
		kit.call("cyl", "iz.sand.d", nxt, r * 1.24, 0.10, 10, false)
		prev = nxt
	# Green crownshaft bulb + 2-tier 14 cascading curved palm fronds (inner upright + outer drooping!)
	kit.call("cyl", "iz.laurel", prev + Vector3(0, 0.16, 0), 0.20, 0.42, 10, false)
	for fi in 8:
		var ang := float(fi) * TAU / 8.0
		var mid := prev + Vector3(cos(ang) * 1.35, 0.62, sin(ang) * 1.35)
		var tip := prev + Vector3(cos(ang) * 2.55, -0.45, sin(ang) * 2.55)
		kit.call("beam", "iz.foliage", prev + Vector3(0, 0.22, 0), mid, 0.42, 0.08, false)
		kit.call("beam", "iz.foliage", mid, tip, 0.26, 0.06, false)
	for ui in 6:
		var ang := (float(ui) + 0.5) * TAU / 6.0
		var mid := prev + Vector3(cos(ang) * 0.95, 1.05, sin(ang) * 0.95)
		var tip := prev + Vector3(cos(ang) * 1.80, 0.55, sin(ang) * 1.80)
		kit.call("beam", "iz.laurel", prev + Vector3(0, 0.30, 0), mid, 0.32, 0.07, false)
		kit.call("beam", "iz.laurel", mid, tip, 0.18, 0.05, false)


static func add_watch_bunk(kit: RefCounted, pos: Vector3, yaw_rad := 0.0) -> void:
	var k: RefCounted = kit.get("k")
	k.call("push", Transform3D(Basis(Vector3.UP, yaw_rad), pos))
	for sx: float in [-0.95, 0.95]:
		for sz: float in [-0.45, 0.45]:
			kit.call("bx", "iz.hardwood", Vector3(sx, 1.02, sz), Vector3(0.09, 2.04, 0.09), true)
	for by: float in [0.46, 1.42]:
		kit.call("bx", "iz.hardwood.l", Vector3(0, by, 0), Vector3(1.96, 0.08, 0.94), false)
		kit.call("bx", "iz.awning.c", Vector3(0, by + 0.11, 0), Vector3(1.86, 0.14, 0.86), false)
		kit.call("bx", "iz.orange.d", Vector3(0.26, by + 0.19, 0), Vector3(1.18, 0.04, 0.84), false)
		kit.call("bx", "iz.cream", Vector3(-0.70, by + 0.20, 0), Vector3(0.36, 0.10, 0.66), false)
	k.call("sol_box", -1.00, 0.0, -0.50, 1.00, 2.04, 0.50)
	k.call("pop")
