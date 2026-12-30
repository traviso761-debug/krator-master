extends RefCounted
## STRONGBOW SCRAP XANADU & ANCIENT JOINERY (2026-12-30).
## Architectural grammar from kits/xanadu/PLAN-SCRAP.md:
##   - Reclaimed white shell panels in regular courses with recessed shadow joints (NEVER ramshackle scrap)
##   - Dressed I-girder / verdigris copper columns with cast bronze base & collar bands
##   - Pointed cholet arches and timber ceiling coffers over real plaster/tile walls
##   - Taut steel cable balustrades on square iron stanchions (`sb.cable`, non-shadow-casting)
##   - Hanging & bracketed flame oil lanterns (`sb.brz.l` cast:false, omni slightly below foot plate!)
##   - Real multi-part furniture & storytelling props (benches, balances, assay furnace, desks, vitrines,
##     6-groove millstone, burnt iron hinge pairs, inverted celadon cup, chalk rhyme marks, rope coils)

const Kit := preload("res://sanctum/sn_kit.gd")


static func V2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## Dressed Scrap Xanadu column: concrete/stone plinth, verdigris drum or fluted girder shaft, cast bronze collars, stepped capital.
static func column(k: Kit, p: Vector3, h: float, r := 0.28, style := "verd", solid := true) -> void:
	var nm := "sb_col_%s_%d_%d" % [style, int(h * 100), int(r * 100)]
	if not k.has_part(nm):
		var q := k.part(nm)
		var sk := "sb.verd" if style == "verd" else ("sb.girder" if style == "girder" else "sb.anc")
		var b := r * 1.32
		# Square stone plinth + bronze collar
		q.bx("sb.trav", -b, 0.0, -b, b, 0.28, b, 0.015, "b")
		q.bx("sb.brz", -r * 1.12, 0.28, -r * 1.12, r * 1.12, 0.40, r * 1.12, 0.008)
		if style == "girder":
			# Dressed H-girder encased in sleek riveted bronze collar straps (flush structural bands, not coat-rack shelves!)
			q.bx(sk, -r * 0.72, 0.40, -r * 0.24, r * 0.72, h - 0.36, r * 0.24, 0.006)
			q.bx(sk, -r * 0.24, 0.40, -r * 0.72, r * 0.24, h - 0.36, r * 0.72, 0.006)
			var nb := maxi(2, int(h / 2.2))
			for i in range(1, nb):
				var yy := 0.40 + (h - 0.76) * float(i) / float(nb)
				q.bx("sb.brz", -r * 0.78, yy - 0.04, -r * 0.78, r * 0.78, yy + 0.04, r * 0.78, 0.004)
		else:
			# Verdigris copper drum or white Ancient drum with cast bronze hoop bands
			q.lathe(sk, PackedVector2Array([V2(r, 0.40), V2(r, h - 0.36)]), 16)
			var nb := maxi(2, int(h / 1.35))
			for i in range(1, nb):
				var yy := 0.40 + (h - 0.76) * float(i) / float(nb)
				q.lathe("sb.brz", PackedVector2Array([V2(r, yy - 0.05), V2(r + 0.035, yy - 0.04), V2(r + 0.035, yy + 0.04), V2(r, yy + 0.05)]), 16)
		# Stepped bronze & timber capital
		q.bx("sb.brz", -r * 1.15, h - 0.36, -r * 1.15, r * 1.15, h - 0.22, r * 1.15, 0.01)
		q.bx("sb.wood.d", -b * 1.06, h - 0.22, -b * 1.06, b * 1.06, h, b * 1.06, 0.012, "t")
		if solid:
			q.sol_cyl(Vector3.ZERO, r * 1.18, minf(h, 3.2))
	k.put(nm, Transform3D(Basis.IDENTITY, p))


## Taut steel cable balustrade between two floor points a..b (h = 1.05 m), with square iron stanchions every ~2.2 m and cedar handrail.
static func cable_rail(k: Kit, a: Vector3, b: Vector3, h := 1.05, solid := true) -> void:
	var ab := b - a
	var L := ab.length()
	if L < 0.25:
		return
	var dir := ab / L
	var yaw := atan2(dir.x, dir.z)
	var posts := maxi(2, int(ceilf(L / 2.2)) + 1)
	for i in posts:
		var p := a.lerp(b, float(i) / float(posts - 1))
		k.push(k.at(p, yaw))
		k.bx("sb.girder", -0.045, 0.0, -0.045, 0.045, h - 0.05, 0.045, 0.005, "b")
		k.bx("sb.brz", -0.065, 0.0, -0.065, 0.065, 0.08, 0.065, 0.006, "b")
		k.pop()
	# Top cedar & bronze coping rail
	k.push(k.at(a, yaw))
	k.bx("sb.wood", -0.055, h - 0.06, 0.0, 0.055, h, L, 0.008)
	k.bx("sb.brz", -0.060, h - 0.085, 0.0, 0.060, h - 0.058, L, 0.004)
	k.pop()
	# 4 taut steel cable runs (non-shadow-casting `sb.cable`)
	for ci in 4:
		var cy := 0.20 + float(ci) * 0.20
		k.tube("sb.cable", PackedVector3Array([a + Vector3(0, cy, 0), b + Vector3(0, cy, 0)]), 0.011, 6)
	if solid:
		k.push(k.at((a + b) * 0.5, yaw))
		k.sol_box(-0.08, 0.0, -L * 0.5, 0.08, h + 0.05, L * 0.5)
		k.pop()


## Hanging or bracketed oil lantern (non-shadow-casting frame `sb.brz.l` + warm opal glass + flickering flame core).
## Returns the recommended OmniLight3D position (6 cm below foot plate per light.md to prevent lamp-ring artifacts!).
static func lantern(k: Kit, p: Vector3, hang_h := 0.85, kind := "flame") -> Vector3:
	var nm := "sb_lant_%s_%d" % [kind, int(hang_h * 100)]
	if not k.has_part(nm):
		var q := k.part(nm)
		k.shadeless(nm)
		var fk := "sb.coldlamp" if kind == "cold" else ("sb.elec" if kind == "elec" else "sb.flame")
		var gk := "sb.coldlamp" if kind == "cold" else "sb.opal"
		# Suspension rod / chain to ceiling
		if hang_h > 0.05:
			q.tube("sb.brz.l", PackedVector3Array([Vector3(0, 0.28, 0), Vector3(0, hang_h, 0)]), 0.012, 6)
			q.lathe("sb.brz.l", PackedVector2Array([V2(0.0, hang_h - 0.04), V2(0.09, hang_h - 0.03), V2(0.11, hang_h)]), 10)
		# Lantern hood, opal shade, 4 slender bronze ribs, foot plate
		q.lathe("sb.brz.l", PackedVector2Array([V2(0.0, 0.28), V2(0.04, 0.26), V2(0.17, 0.19), V2(0.19, 0.17), V2(0.14, 0.17)]), 12)
		q.lathe(gk, PackedVector2Array([V2(0.11, -0.06), V2(0.13, 0.06), V2(0.12, 0.17)]), 12)
		q.lathe(fk, PackedVector2Array([V2(0.0, -0.02), V2(0.038, 0.02), V2(0.032, 0.09), V2(0.0, 0.12)]), 8)
		q.lathe("sb.brz.l", PackedVector2Array([V2(0.0, -0.10), V2(0.13, -0.08), V2(0.13, -0.06), V2(0.0, -0.06)]), 12)
		for i in 4:
			var a := float(i) * PI * 0.5 + PI * 0.25
			var ca := cos(a) * 0.145
			var sa := sin(a) * 0.145
			q.tube("sb.brz.l", PackedVector3Array([Vector3(ca, -0.07, sa), Vector3(ca, 0.18, sa)]), 0.008, 4)
	k.put(nm, Transform3D(Basis.IDENTITY, p))
	return p + Vector3(0.0, -0.16, 0.0)


## Wall-mounted Last Lamp / bracketed iron-and-bronze oil lantern (non-shadow-casting bracket so zero vertical shadow stripes!).
static func wall_lamp(k: Kit, p: Vector3, yaw: float, kind := "flame") -> Vector3:
	k.push(k.at(p, yaw))
	k.bx("sb.brz.l", -0.05, -0.12, -0.02, 0.05, 0.22, 0.03, 0.005)
	k.tube("sb.brz.l", PackedVector3Array([Vector3(0, 0.14, 0.02), Vector3(0, 0.18, 0.42), Vector3(0, 0.08, 0.42)]), 0.015, 6)
	k.tube("sb.brz.l", PackedVector3Array([Vector3(0, -0.06, 0.02), Vector3(0, 0.16, 0.28)]), 0.012, 5)
	k.pop()
	var dir := Vector3(sin(yaw), 0.0, cos(yaw))
	return lantern(k, p + dir * 0.42 + Vector3(0.0, -0.18, 0.0), 0.0, kind)


## Wall plaque showing canonical Xanadui abugida sign material (no English!) in a chamfered bronze & cedar frame.
static func plaque(k: Kit, key: String, p: Vector3, yaw: float, w := 1.8, h := 0.72) -> void:
	k.push(k.at(p, yaw))
	k.bx("sb.wood.d", -w * 0.5 - 0.07, -h * 0.5 - 0.07, -0.05, w * 0.5 + 0.07, h * 0.5 + 0.07, 0.02, 0.012)
	k.bx("sb.brz", -w * 0.5 - 0.03, -h * 0.5 - 0.03, 0.01, w * 0.5 + 0.03, h * 0.5 + 0.03, 0.035, 0.006)
	k.panel(key, Vector3(-w * 0.5, -h * 0.5, 0.038), Vector3(w * 0.5, -h * 0.5, 0.038), Vector3(w * 0.5, h * 0.5, 0.038), Vector3(-w * 0.5, h * 0.5, 0.038), Vector3.BACK)
	k.pop()


## Multi-part cedar & iron trestle table / workbench (Sorting Floor, Devising Workshop, Members' Hall).
static func trestle_table(k: Kit, p: Vector3, yaw: float, w := 2.1, d := 0.88, h := 0.78, key := "sb.wood", solid := true) -> void:
	var nm := "sb_trestle_%s_%d_%d" % [key, int(w * 100), int(d * 100)]
	if not k.has_part(nm):
		var q := k.part(nm)
		k.stands(nm)
		# Heavy plank top with bronze corner straps
		q.bx(key, -w * 0.5, h - 0.06, -d * 0.5, w * 0.5, h, d * 0.5, 0.008)
		q.bx("sb.wood.d", -w * 0.46, h - 0.14, -d * 0.42, w * 0.46, h - 0.06, d * 0.42, 0.004)
		for sx: float in [-1.0, 1.0]:
			var lx := sx * (w * 0.42)
			for sz: float in [-1.0, 1.0]:
				q.bx("sb.wood.d", lx - 0.045, 0.0, sz * d * 0.38 - 0.045, lx + 0.045, h - 0.06, sz * d * 0.38 + 0.045, 0.005, "b")
			q.bx("sb.wood.d", lx - 0.035, 0.16, -d * 0.40, lx + 0.035, 0.23, d * 0.40, 0.004)
		# Long stretcher bar
		q.bx("sb.beam", -w * 0.42, 0.17, -0.035, w * 0.42, 0.23, 0.035, 0.004)
		if solid:
			q.sol_box(-w * 0.5, 0.0, -d * 0.5, w * 0.5, h, d * 0.5)
	k.put(nm, k.at(p, yaw))


## Waiting / dining bench with chamfered legs and stretcher.
static func bench(k: Kit, p: Vector3, yaw: float, w := 1.85, solid := true) -> void:
	var nm := "sb_bench_%d" % int(w * 100)
	if not k.has_part(nm):
		var q := k.part(nm)
		k.stands(nm)
		q.bx("sb.wood", -w * 0.5, 0.42, -0.20, w * 0.5, 0.47, 0.20, 0.007)
		for sx: float in [-1.0, 1.0]:
			q.bx("sb.wood.d", sx * (w * 0.42) - 0.035, 0.0, -0.18, sx * (w * 0.42) + 0.035, 0.42, 0.18, 0.004, "b")
		q.bx("sb.wood.d", -w * 0.42, 0.14, -0.03, w * 0.42, 0.20, 0.03, 0.004)
		if solid:
			q.sol_box(-w * 0.5, 0.0, -0.22, w * 0.5, 0.48, 0.22)
	k.put(nm, k.at(p, yaw))


## Clerk's sloped lectern desk with open parchment ledger & inkwell (Register / Licence Gate).
static func clerk_desk(k: Kit, p: Vector3, yaw: float, solid := true) -> void:
	var nm := "sb_clerk_desk"
	if not k.has_part(nm):
		var q := k.part(nm)
		k.stands(nm)
		q.bx("sb.wood.d", -0.62, 0.0, -0.38, 0.62, 0.92, 0.38, 0.01, "b")
		q.bx("sb.wood", -0.66, 0.92, -0.42, 0.66, 0.98, 0.42, 0.008)
		# Sloped writing box & open ledger pages
		q.bx("sb.wood", -0.48, 0.98, -0.30, 0.48, 1.09, 0.26, 0.006)
		q.bx("sb.parch", -0.36, 1.092, -0.22, -0.01, 1.115, 0.18, 0.002)
		q.bx("sb.parch", 0.01, 1.092, -0.22, 0.36, 1.115, 0.18, 0.002)
		q.lathe("sb.brz", PackedVector2Array([V2(0.0, 1.09), V2(0.032, 1.09), V2(0.032, 1.15), V2(0.020, 1.16)]), 10)
		if solid:
			q.sol_box(-0.66, 0.0, -0.42, 0.66, 1.05, 0.42)
	k.put(nm, k.at(p, yaw))


## Brass assay balance (3 in the Assay Hall, on travertine plinths).
static func assay_balance(k: Kit, p: Vector3, yaw: float, tilt := 0.05) -> void:
	k.push(k.at(p, yaw))
	k.bx("sb.trav", -0.42, 0.0, -0.30, 0.42, 0.86, 0.30, 0.012, "b")
	k.sol_box(-0.42, 0.0, -0.30, 0.42, 0.86, 0.30)
	k.lathe("sb.brz", PackedVector2Array([V2(0.0, 0.86), V2(0.14, 0.86), V2(0.10, 0.92), V2(0.03, 0.96), V2(0.025, 1.62), V2(0.05, 1.66), V2(0.0, 1.72)]), 12)
	var dy := sin(tilt) * 0.42
	k.tube("sb.brz", PackedVector3Array([Vector3(-0.42, 1.56 - dy, 0.0), Vector3(0.42, 1.56 + dy, 0.0)]), 0.016, 8, true)
	for s: float in [-1.0, 1.0]:
		var py := 1.16 + s * dy
		var top_y := 1.56 + s * dy
		var px := s * 0.40
		# Translate cleanly to pan centre px before lathing so each pan hangs squarely under its 3 chains!
		k.push(k.at(Vector3(px, 0.0, 0.0)))
		k.lathe("sb.brz", PackedVector2Array([V2(0.0, py), V2(0.15, py + 0.02), V2(0.16, py + 0.05), V2(0.14, py + 0.05), V2(0.0, py + 0.015)]), 14)
		if s < 0.0:
			k.lathe("sb.gilt", PackedVector2Array([V2(0.0, py + 0.02), V2(0.045, py + 0.02), V2(0.042, py + 0.08), V2(0.015, py + 0.10), V2(0.0, py + 0.11)]), 10)
		else:
			k.bx("sb.anc.dark", -0.055, py + 0.02, -0.055, 0.055, py + 0.11, 0.055, 0.01)
		k.pop()
		for ci in 3:
			var a := float(ci) * TAU / 3.0
			k.tube("sb.cable", PackedVector3Array([Vector3(px, top_y, 0.0), Vector3(px + cos(a) * 0.14, py + 0.04, sin(a) * 0.14)]), 0.005, 4)
	k.pop()


## Open-hearth brick-and-iron Assay Furnace with real arched firebox, glowing coals, crucible & riveted chimney hood.
static func assay_furnace(k: Kit, p: Vector3, yaw: float) -> Vector3:
	k.push(k.at(p, yaw))
	# Stone plinth + back & side masonry piers forming a genuine open firebox mouth facing +z!
	k.bx("sb.sand", -0.92, 0.0, -0.72, 0.92, 0.48, 0.72, 0.018, "b")
	k.bx("sb.sand", -0.92, 0.48, -0.72, 0.92, 1.32, -0.18, 0.015)          # back refractory wall
	k.bx("sb.sand", -0.92, 0.48, -0.22, -0.52, 1.32, 0.72, 0.015)          # left hearth jamb
	k.bx("sb.sand", 0.52, 0.48, -0.22, 0.92, 1.32, 0.72, 0.015)            # right hearth jamb
	k.bx("sb.sand", -0.92, 1.12, -0.22, 0.92, 1.36, 0.72, 0.015)           # hearth lintel
	k.bx("sb.brz", -0.96, 1.32, -0.76, 0.96, 1.40, 0.76, 0.008)            # cast bronze hearth cornice
	# Soot-darkened inner firebox chamber + 3D heaped charcoal & glowing ember chunks + iron grate bars!
	k.bx("sb.char", -0.52, 0.48, -0.18, 0.52, 1.12, 0.52, 0.0)
	k.bx("sb.coals", -0.44, 0.49, 0.02, 0.44, 0.60, 0.50, 0.025)
	for ci in 6:
		var cx := lerpf(-0.34, 0.34, float(ci) / 5.0)
		var cz := 0.18 + float(ci % 2) * 0.16
		var ch := 0.14 + float((ci * 3) % 3) * 0.06
		k.bx("sb.coals" if ci % 2 == 0 else "sb.char", cx - 0.11, 0.56, cz - 0.10, cx + 0.11, 0.56 + ch, cz + 0.10, 0.035)
	for gi in 5:
		var gx := lerpf(-0.40, 0.40, float(gi) / 4.0)
		k.bx("sb.brz", gx - 0.015, 0.50, 0.58, gx + 0.015, 0.86, 0.63, 0.002)
	# Assay crucible sitting right on the hearth apron + iron tongs
	k.push(k.at(Vector3(0.68, 1.40, 0.35)))
	k.lathe("sb.brz", PackedVector2Array([V2(0.0, 0.0), V2(0.07, 0.0), V2(0.09, 0.14), V2(0.075, 0.14), V2(0.05, 0.02), V2(0.0, 0.02)]), 12)
	k.pop()
	# Tapered iron-and-bronze fume hood with riveted bronze straps & wide cast-bronze ceiling collar flange!
	var b0 := PackedVector2Array([V2(-0.92, -0.72), V2(0.92, -0.72), V2(0.92, 0.72), V2(-0.92, 0.72)])
	var b1 := PackedVector2Array([V2(-0.34, -0.34), V2(0.34, -0.34), V2(0.34, 0.34), V2(-0.34, 0.34)])
	k.taper("sb.iron", b0, 1.62, b1, 2.95, {"top": false, "bot": false})
	k.bx("sb.brz", -0.95, 1.56, -0.75, 0.95, 1.65, 0.75, 0.008)
	k.bx("sb.brz", -0.66, 2.24, -0.56, 0.66, 2.32, 0.56, 0.006)
	k.bx("sb.brz", -0.38, 2.92, -0.38, 0.38, 3.00, 0.38, 0.006)
	k.prism("sb.iron", b1, 2.95, 4.95, {"top": false})
	k.bx("sb.brz", -0.56, 4.46, -0.56, 0.56, 4.64, 0.56, 0.012)            # wide bronze ceiling chimney collar!
	k.sol_box(-0.94, 0.0, -0.74, 0.94, 2.6, 0.74)
	k.pop()
	var dir := Vector3(sin(yaw), 0.0, cos(yaw))
	return p + dir * 0.78 + Vector3(0.0, 0.82, 0.0)


## Museum / Guild vitrine cabinet with bronze grille bars and display shelf (Vitrines wedge 9).
static func vitrine(k: Kit, p: Vector3, yaw: float, w := 1.45, d := 0.78, h := 2.15) -> void:
	var nm := "sb_vitrine_%d" % int(w * 100)
	if not k.has_part(nm):
		var q := k.part(nm)
		k.stands(nm)
		q.bx("sb.wood.d", -w * 0.5, 0.0, -d * 0.5, w * 0.5, 0.84, d * 0.5, 0.012, "b")
		q.bx("sb.brz", -w * 0.52, 0.84, -d * 0.52, w * 0.52, 0.90, d * 0.52, 0.008)
		q.bx("sb.wood.d", -w * 0.52, h - 0.14, -d * 0.52, w * 0.52, h, d * 0.52, 0.012)
		q.bx("sb.brz", -w * 0.54, h - 0.18, -d * 0.54, w * 0.54, h - 0.14, d * 0.54, 0.006)
		# Corner bronze stiles & display shelves
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				q.bx("sb.brz", sx * (w * 0.48) - 0.025, 0.90, sz * (d * 0.48) - 0.025, sx * (w * 0.48) + 0.025, h - 0.18, sz * (d * 0.48) + 0.025, 0.003)
		q.bx("sb.wood", -w * 0.44, 1.42, -d * 0.42, w * 0.44, 1.45, d * 0.42, 0.004)
		# Curated salvage relics inside
		q.lathe("sb.anc.dark", PackedVector2Array([V2(0.0, 0.90), V2(0.14, 0.90), V2(0.16, 1.05), V2(0.08, 1.24), V2(0.0, 1.28)]), 12)
		q.bx("sb.brz", -0.32, 1.45, -0.12, -0.08, 1.66, 0.12, 0.012)
		q.bx("sb.anc", 0.14, 1.45, -0.10, 0.36, 1.72, 0.10, 0.01)
		q.sol_box(-w * 0.52, 0.0, -d * 0.52, w * 0.52, h, d * 0.52)
	k.put(nm, k.at(p, yaw))


## Bookcase filled with stacked archival folios (Archive of Old Books, Factor's Room, Register).
static func bookcase(k: Kit, p: Vector3, yaw: float, w := 1.65, h := 2.35) -> void:
	var nm := "sb_bookcase_%d_%d" % [int(w * 100), int(h * 100)]
	if not k.has_part(nm):
		var q := k.part(nm)
		k.stands(nm)
		q.bx("sb.wood.d", -w * 0.5, 0.0, -0.22, w * 0.5, h, -0.16, 0.006, "b")
		for sx: float in [-1.0, 1.0]:
			q.bx("sb.wood.d", sx * (w * 0.5 - 0.04) - 0.04, 0.0, -0.22, sx * (w * 0.5 - 0.04) + 0.04, h, 0.22, 0.006, "b")
		var ns := maxi(3, int(h / 0.45))
		var book_keys := ["sb.maroon", "sb.ind", "sb.ochre", "sb.wood", "sb.felt"]
		for si in ns + 1:
			var sy := 0.12 + (h - 0.24) * float(si) / float(ns)
			q.bx("sb.wood", -w * 0.48, sy - 0.025, -0.20, w * 0.48, sy + 0.015, 0.20, 0.004)
			if si < ns:
				var bx0 := -w * 0.43
				var bi := 0
				while bx0 < w * 0.36:
					var bw := 0.065 + 0.025 * float((si * 7 + bi * 3) % 3)
					var bh := 0.22 + 0.09 * float((si * 5 + bi * 11) % 4) / 3.0
					q.bx(book_keys[(si + bi) % book_keys.size()], bx0, sy + 0.015, -0.15, bx0 + bw - 0.006, sy + 0.015 + bh, 0.15, 0.003)
					bx0 += bw + 0.005
					bi += 1
		q.sol_box(-w * 0.5, 0.0, -0.23, w * 0.5, h, 0.23)
	k.put(nm, k.at(p, yaw))


## Simple apprentice / bearer bed with cedar frame, felt mattress & woven blanket (Dormitory).
static func bed(k: Kit, p: Vector3, yaw: float) -> void:
	var nm := "sb_bed"
	if not k.has_part(nm):
		var q := k.part(nm)
		k.stands(nm)
		q.bx("sb.wood.d", -0.48, 0.0, -0.98, 0.48, 0.78, -0.91, 0.008, "b")
		q.bx("sb.wood.d", -0.48, 0.0, 0.91, 0.48, 0.52, 0.98, 0.008, "b")
		q.bx("sb.wood", -0.46, 0.26, -0.94, 0.46, 0.36, 0.94, 0.005)
		q.bx("sb.linen", -0.43, 0.36, -0.90, 0.43, 0.50, 0.90, 0.022)
		q.bx("sb.stripe", -0.44, 0.48, -0.25, 0.44, 0.535, 0.89, 0.016)
		q.bx("sb.linen", -0.34, 0.50, -0.84, 0.34, 0.60, -0.52, 0.025)
		q.sol_box(-0.48, 0.0, -0.98, 0.48, 0.65, 0.98)
	k.put(nm, k.at(p, yaw))


## Iron-bound strongbox / bullion chest (Strongroom, Refuge Vault, Carters' Carriage).
static func strongbox(k: Kit, p: Vector3, yaw: float, w := 0.92, d := 0.54, h := 0.56, key := "sb.wood.d") -> void:
	var nm := "sb_chest_%s_%d" % [key, int(w * 100)]
	if not k.has_part(nm):
		var q := k.part(nm)
		k.stands(nm)
		q.bx(key, -w * 0.5, 0.0, -d * 0.5, w * 0.5, h, d * 0.5, 0.012, "b")
		for sx: float in [-0.38, 0.0, 0.38]:
			q.bx("sb.iron", sx * w - 0.035, 0.02, -d * 0.515, sx * w + 0.035, h + 0.015, d * 0.515, 0.004)
		q.bx("sb.brz", -0.09, h * 0.55, d * 0.49, 0.09, h * 0.78, d * 0.53, 0.005)
		q.sol_box(-w * 0.5, 0.0, -d * 0.5, w * 0.5, h, d * 0.5)
	k.put(nm, k.at(p, yaw))


## Tied sack of yellow beans or dried rations (Members' Hall, Kitchen, Tea House, Cellar).
static func bean_sack(k: Kit, p: Vector3, yaw := 0.0, s := 1.0) -> void:
	var nm := "sb_sack"
	if not k.has_part(nm):
		var q := k.part(nm)
		k.stands(nm)
		q.lathe("sb.sack", PackedVector2Array([V2(0.0, 0.0), V2(0.24, 0.02), V2(0.29, 0.18), V2(0.26, 0.44), V2(0.14, 0.62), V2(0.09, 0.68), V2(0.15, 0.76), V2(0.0, 0.78)]), 12)
		q.lathe("sb.rope.m", PackedVector2Array([V2(0.095, 0.64), V2(0.115, 0.66), V2(0.115, 0.70), V2(0.095, 0.71)]), 10)
	k.put(nm, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), p))


## Six-groove tea-house millstone (HANDOFF §10: old millstone with 6 grooves cut on it, now a tea table).
static func millstone_table(k: Kit, p: Vector3) -> void:
	k.push(k.at(p))
	k.lathe("sb.sand", PackedVector2Array([V2(0.0, 0.0), V2(0.46, 0.0), V2(0.42, 0.56), V2(0.0, 0.56)]), 16)
	k.lathe("sb.mill", PackedVector2Array([V2(0.0, 0.56), V2(0.86, 0.56), V2(0.88, 0.60), V2(0.88, 0.78), V2(0.85, 0.81), V2(0.14, 0.81), V2(0.14, 0.72), V2(0.0, 0.72)]), 24)
	# 6 deeply recessed radial grooves across the top stone
	for gi in 6:
		var a := float(gi) * TAU / 6.0
		k.push(k.at(Vector3(0.0, 0.805, 0.0), a))
		k.bx("sb.char", 0.16, 0.0, -0.022, 0.84, 0.012, 0.022, 0.0)
		k.pop()
	# Brass teapot & celadon cups on the millstone
	k.lathe("sb.brz", PackedVector2Array([V2(0.0, 0.81), V2(0.09, 0.81), V2(0.12, 0.90), V2(0.09, 1.00), V2(0.05, 1.04), V2(0.0, 1.08)]), 12)
	for ci in 3:
		var ca := 0.5 + float(ci) * 2.1
		k.push(k.at(Vector3(cos(ca) * 0.44, 0.81, sin(ca) * 0.44)))
		k.lathe("sb.cup", PackedVector2Array([V2(0.0, 0.0), V2(0.032, 0.0), V2(0.045, 0.065), V2(0.040, 0.065), V2(0.028, 0.01), V2(0.0, 0.01)]), 10)
		k.pop()
	k.sol_cyl(Vector3.ZERO, 0.90, 0.84)
	k.pop()


## Burnt iron door hinge pair in the ash (HANDOFF §10: hundreds of doors burned 800 yrs ago; only pairs of iron hinges remain).
static func hinge_pair(k: Kit, p: Vector3, yaw: float) -> void:
	var nm := "sb_hinge_pair"
	if not k.has_part(nm):
		var q := k.part(nm)
		k.shadeless(nm)
		for side: float in [-0.24, 0.24]:
			q.bx("sb.iron", side - 0.11, 0.0, -0.025, side + 0.11, 0.018, 0.025, 0.002)
			q.bx("sb.iron", side - 0.02, 0.0, -0.09, side + 0.02, 0.024, 0.09, 0.003)
	k.put(nm, k.at(p, yaw))


## Plain wooden table inside the intact white stack (holds the single interactive inverted celadon cup from LIES!).
static func inverted_cup_table(k: Kit, p: Vector3) -> void:
	trestle_table(k, p, 0.25, 1.30, 0.70, 0.76, "sb.timber", true)


## Grounded Scrap Xanadu bazaar market stall with 4 distinct merchandise layouts (bowls, cloth bolts, brassware, spice chests).
static func bazaar_stall(k: Kit, p: Vector3, yaw: float, awning := "sb.stripe", rug := "sb.rug", variant := 0) -> Vector3:
	k.push(k.at(p, yaw))
	var v := variant % 4
	var w_st := 1.85 if v % 2 == 0 else 1.58
	var h_f := 2.88 if v % 2 == 0 else 2.66
	k.bx(rug, -w_st - 0.18, 0.0, -1.55, w_st + 0.18, 0.025, 1.55, 0.004)
	for sx: float in [-w_st + 0.18, w_st - 0.18]:
		for sz: float in [-1.05, 1.05]:
			k.bx("sb.wood.d", sx - 0.055, 0.0, sz - 0.055, sx + 0.055, h_f - 0.28 if sz < 0.0 else h_f, sz + 0.055, 0.005, "b")
	# Sloped woven cloth awning with bronze tie-bars
	k.bx(awning, -w_st, h_f - 0.26, -1.25, w_st, h_f - 0.10, 1.35, 0.015)
	k.bx("sb.brz", -w_st - 0.03, h_f - 0.32, 1.15, w_st + 0.03, h_f - 0.24, 1.24, 0.004)
	# Solid timber market counter + distinct merchandise per variant!
	k.bx("sb.wood" if v != 2 else "sb.timber", -w_st + 0.28, 0.0, 0.35, w_st - 0.28, 0.86, 1.02, 0.01, "b")
	k.bx("sb.wood.d", -w_st + 0.22, 0.86, 0.30, w_st - 0.22, 0.92, 1.08, 0.008)
	if v == 0:
		# Potter's stall: nested celadon bowls & tall glazed amphorae
		for bi in 4:
			k.push(k.at(Vector3(-0.95 + float(bi) * 0.42, 0.92, 0.68)))
			k.lathe("sb.cup", PackedVector2Array([V2(0, 0), V2(0.08, 0), V2(0.11, 0.11), V2(0.095, 0.11), V2(0, 0.018)]), 10)
			k.pop()
		k.push(k.at(Vector3(0.95, 0.92, 0.68)))
		k.lathe("sb.teal", PackedVector2Array([V2(0, 0), V2(0.12, 0), V2(0.18, 0.22), V2(0.08, 0.40), V2(0.11, 0.46), V2(0, 0.46)]), 12)
		k.pop()
	elif v == 1:
		# Cloth & silk draper: stacked bolts of maroon, indigo, brocade & cholet stripe fabric!
		var bolts := ["sb.red", "sb.ind", "sb.stripe", "sb.ochre", "sb.broc"]
		for bi in 5:
			var bx0 := -1.05 + float(bi) * 0.48
			k.bx(bolts[bi], bx0, 0.92, 0.44, bx0 + 0.38, 1.12 + float(bi % 2) * 0.14, 0.94, 0.025)
	elif v == 2:
		# Brassmith & Salvage broker: gleaming bronze kettles, brass balance weights & iron lockboxes
		for bi in 3:
			k.push(k.at(Vector3(-0.85 + float(bi) * 0.56, 0.92, 0.68)))
			k.lathe("sb.brz", PackedVector2Array([V2(0, 0), V2(0.11, 0), V2(0.16, 0.14), V2(0.12, 0.28), V2(0.06, 0.34), V2(0, 0.36)]), 12)
			k.pop()
		k.bx("sb.iron", 0.55, 0.92, 0.46, 1.15, 1.24, 0.92, 0.01)
	else:
		# Spice & Tea merchant: open wooden spice boxes heaped with ochre/red/green spices + stacked crates
		var spices := ["sb.ochre", "sb.red", "sb.leaf", "sb.sand"]
		for bi in 4:
			var bx0 := -1.12 + float(bi) * 0.58
			k.bx("sb.timber", bx0, 0.92, 0.46, bx0 + 0.48, 1.08, 0.92, 0.008)
			k.bx(spices[bi], bx0 + 0.04, 1.04, 0.50, bx0 + 0.44, 1.13, 0.88, 0.02)
	k.sol_box(-w_st, 0.0, -1.08, w_st, 1.2, 1.08)
	k.pop()
	var d := Vector3(sin(yaw), 0.0, cos(yaw))
	var r := Vector3(cos(yaw), 0.0, -sin(yaw))
	if v == 0 or v == 3:
		bean_sack(k, p - r * 1.15 - d * 0.35, yaw + 0.4, 0.92)
		strongbox(k, p + r * 1.05 - d * 0.40, yaw - 0.3, 0.72, 0.46, 0.46)
	else:
		strongbox(k, p - r * 1.05 - d * 0.35, yaw + 0.2, 0.82, 0.50, 0.52)
		rope_coil(k, p + r * 1.10 - d * 0.45, yaw + 0.6, "sb.rope.m" if v == 1 else "sb.rope.y")
	return lantern(k, p + d * 0.72 + Vector3(0.0, h_f - 0.56, 0.0), 0.30, "flame")


## Chalk tally / rhyme mark drawn on a dark ruin wall (Burned Run: I, II, III warning marks left by earlier licensed salvagers).
static func chalk_mark(k: Kit, p: Vector3, yaw: float, strokes := 1) -> void:
	k.push(k.at(p, yaw))
	for i in strokes:
		var sx := (float(i) - float(strokes - 1) * 0.5) * 0.11
		k.bx("sb.chalk", sx - 0.018, -0.18, 0.0, sx + 0.018, 0.18, 0.012, 0.002)
	# Horizontal tie stroke underneath
	k.bx("sb.chalk", -0.18, -0.24, 0.0, 0.18, -0.20, 0.012, 0.002)
	k.pop()


## Coiled hemp / yak-hair hauling rope on a floor or wall hook.
static func rope_coil(k: Kit, p: Vector3, yaw := 0.0, key := "sb.rope.m") -> void:
	var nm := "sb_coil_" + key
	if not k.has_part(nm):
		var q := k.part(nm)
		k.shadeless(nm)
		for ring in 4:
			var r := 0.14 + float(ring) * 0.036
			var pts := PackedVector3Array()
			for j in 17:
				var a := TAU * float(j) / 16.0
				pts.append(Vector3(cos(a) * r, 0.022 + float(ring % 2) * 0.018, sin(a) * r))
			q.tube(key, pts, 0.018, 6)
	k.put(nm, k.at(p, yaw))


## Glazed bean / herb planter trough for T3 Sunken Garden (beans ONLY in the bright mirror strip, ferns in shade!).
static func garden_bed(k: Kit, p: Vector3, yaw: float, w := 3.4, d := 1.4, crop := "beans") -> void:
	k.push(k.at(p, yaw))
	k.bx("sb.sand", -w * 0.5, 0.0, -d * 0.5, w * 0.5, 0.42, d * 0.5, 0.015, "b")
	k.bx("sb.soil", -w * 0.45, 0.36, -d * 0.43, w * 0.45, 0.43, d * 0.43, 0.0)
	if crop == "beans":
		# Bean poles & leafy climbing shoots in the warm mirror strip
		var np := maxi(3, int(w / 0.75))
		for i in np:
			var x := lerpf(-w * 0.38, w * 0.38, float(i) / float(maxi(1, np - 1)))
			for z: float in [-0.28, 0.28]:
				k.tube("sb.beam", PackedVector3Array([Vector3(x, 0.40, z), Vector3(x * 0.92, 1.85, z * 0.25)]), 0.018, 5)
				for li in 5:
					var ly := 0.58 + float(li) * 0.24
					var la := float(i * 1.7 + li * 1.3)
					k.push(k.at(Vector3(x, ly, z * 0.65), la))
					k.panel("sb.leaf", Vector3(-0.24, -0.14, 0), Vector3(0.24, -0.14, 0), Vector3(0.20, 0.22, 0.08), Vector3(-0.20, 0.22, 0.08), Vector3.BACK)
					k.pop()
	else:
		# Broad arching shade ferns outside the mirror strip
		var nf := maxi(4, int(w / 0.55))
		for i in nf:
			var x := lerpf(-w * 0.38, w * 0.38, float(i) / float(maxi(1, nf - 1)))
			for fi in 4:
				var a := float(fi) * PI * 0.5 + float(i) * 0.6
				k.push(k.at(Vector3(x, 0.44, 0.0), a))
				k.panel("sb.fern", Vector3(-0.18, 0.0, 0.04), Vector3(0.18, 0.0, 0.04), Vector3(0.22, 0.38, 0.48), Vector3(-0.22, 0.38, 0.48), Vector3(0, 0.7, -0.7))
				k.pop()
	k.sol_box(-w * 0.5, 0.0, -d * 0.5, w * 0.5, 0.45, d * 0.5)
	k.pop()


## Pointed Scrap Xanadu cholet arch spanning between two vertical piers at x = -w/2 .. +w/2, height y0..y1.
static func cholet_arch(k: Kit, p: Vector3, yaw: float, w: float, y0: float, y1: float, thick := 0.45, key := "sb.wash", trim := "sb.teal") -> void:
	k.push(k.at(p, yaw))
	var h := y1 - y0
	k.wall(key, V2(-w * 0.5 - 0.35, 0.0), V2(w * 0.5 + 0.35, 0.0), thick, y0, y1, [
		{"s": w * 0.5 + 0.35, "w": w, "h": h - 0.55, "y": y0, "head": "lancet", "rise": minf(w * 0.42, h * 0.36), "n": 5, "even": true}
	], {"at": V2(0.0, 10.0), "back": true, "revkey": trim, "solid": false})
	k.bx("sb.brz", -w * 0.5 - 0.36, y1 - 0.14, -thick - 0.04, w * 0.5 + 0.36, y1, 0.04, 0.008)
	k.pop()
