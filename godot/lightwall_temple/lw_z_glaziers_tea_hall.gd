extends RefCounted
## ZONE III: glaziers_tea_hall — SHARED XANADU × GLAZIER SAMOVAR TEA HALL (gz-tea-hall, y = 0.0 m, h = 6.2 m)!
## Heart of Cultural Synthesis:
##   - Battered Potala lime-whitewash south cliff front, alecap-purple parapet (#5a3a5e),
##     stepped-lozenge cholet bands (rose/teal/saffron), cusped cedar arches & 3 glowing trapezoid moonglass windows
##   - Tungang Red home-lamps hanging above Xanadui crimson carpets, teal bolsters & steaming Brass Samovar
##   - Elected Steward's Faded-Orange Sash & Glass "Shine" Bead Niche
##   - Glazed Wet-Slurry Drainage Floor Grating carrying milky silica water safely beneath the floor out to cliff edge!

const Parts := preload("res://lightwall_temple/lw_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Tea Hall & Jharokha Porch Floors (y = 0.00 m) + Massive Cliff Retaining Base Below!
	# tea_hall_main X[+10..+28], Z[-8..+4]
	k.call("bx", "lw.stone", Vector3(19.0, -0.25, -2.0), Vector3(18.0, 0.50, 12.0), true)
	k.call("bx", "lw.poche", Vector3(19.0, -6.86, -2.0), Vector3(18.0, 12.70, 12.0), false)
	# tea_terrace_porch X[+10..+28], Z[+4..+8]
	k.call("bx", "lw.stone",     Vector3(19.0, -0.25, 6.0), Vector3(18.0, 0.50, 4.0), true)
	k.call("bx", "lw.whitewash", Vector3(19.0, -5.36, 6.0), Vector3(17.9, 9.68, 3.9), false)
	k.call("bx", "lw.purple",    Vector3(19.0, -0.68, 8.06), Vector3(18.0, 0.56, 0.24), false)
	Parts.cholet_frieze(k, Vector3(10.6, 0.0, 8.04), Vector3(27.4, 0.0, 8.04), -1.30, Vector3(0, 0, 1))

	# ---- 2. Tea Hall South Potala Facade (z = +4.0, h = 6.2 m) with Cusped Portal & 3 Glowing Moonglass Trapezoids!
	k.call("wall", "lw.whitewash", Vector3(10.0, 0.0, 4.0), Vector3(28.0, 0.0, 4.0), 6.2, 0.62, [
		{"u": 9.0, "w": 4.2, "y": -0.02, "h": 3.50, "orders": 1, "head": "point"},
	])
	# West wall link from band1_landing (x = +10.0, z[+2..+4], open doorway at z = +3.0!) & East solid corner return (x = +28.0, z[+2..+4]!)
	k.call("wall", "lw.whitewash", Vector3(10.0, 0.0, 2.0), Vector3(10.0, 0.0, 4.0), 6.2, 0.58, [
		{"u": 1.0, "w": 1.8, "y": -0.02, "h": 3.00, "orders": 0, "head": "flat"},
	])
	k.call("wall", "lw.whitewash", Vector3(28.0, 0.0, 2.0), Vector3(28.0, 0.0, 4.0), 6.2, 0.58, [])
	Parts.cusped_portal(k, Vector3(19.0, 0.0, 4.0), 4.2, 3.50, 0.62, true)
	Parts.cholet_frieze(k, Vector3(10.5, 0.0, 4.36), Vector3(27.5, 0.0, 4.36), 5.10, Vector3(0, 0, 1))
	# Three glowing trapezoid sliced-potch moonglass windows (both exterior south face & interior north face glow!)
	var dusk_mat := StandardMaterial3D.new()
	dusk_mat.albedo_color = Color(0.94, 0.88, 0.74)
	dusk_mat.roughness = 0.24
	dusk_mat.emission_enabled = true
	dusk_mat.emission = Color(0.96, 0.84, 0.60)
	dusk_mat.emission_energy_multiplier = 1.05
	var win_meshes: Array[MeshInstance3D] = []
	for wx: float in [13.5, 24.5]:
		win_meshes.append(Parts.trapezoid_moonglass_window(k, z, Vector3(wx, 2.85, 4.36), 2.10, 2.40, true, lmask, dusk_mat))
		win_meshes.append(Parts.trapezoid_moonglass_window(k, z, Vector3(wx, 2.85, 3.64), 2.10, 2.40, true, lmask, dusk_mat))
	win_meshes.append(Parts.trapezoid_moonglass_window(k, z, Vector3(19.0, 4.46, 4.36), 2.50, 1.24, true, lmask, dusk_mat))
	win_meshes.append(Parts.trapezoid_moonglass_window(k, z, Vector3(19.0, 4.46, 3.64), 2.50, 1.24, true, lmask, dusk_mat))
	z.set_meta("tea_moonglass_mat", dusk_mat)
	z.set_meta("tea_windows", win_meshes)

	# ---- 3. Cusped Cedar Tea Loggia & Jharokha Porch (z ∈ [+4, +8])
	# Solid parapets along south z = 7.80 & east x = 27.80 (WalkAudit leaks=0!)
	k.call("bx", "lw.whitewash", Vector3(19.0, 0.54, 7.80), Vector3(18.0, 1.08, 0.44), true)
	k.call("bx", "lw.purple",    Vector3(19.0, 1.14, 7.80), Vector3(18.1, 0.16, 0.50), false)
	k.call("bx", "lw.whitewash", Vector3(27.80, 0.54, 6.0), Vector3(0.44, 1.08, 3.6), true)
	k.call("bx", "lw.purple",    Vector3(27.80, 1.14, 6.0), Vector3(0.50, 0.16, 3.7), false)
	# Carved cedar loggia columns, East sun-baffle cedar jali lattice (blocks harsh midday floor wedge!) & overhanging alecap-purple porch roof!
	for cx: float in [11.2, 16.2, 21.8, 26.8]:
		k.call("bx", "lw.carv.w", Vector3(cx, 3.10, 7.62), Vector3(0.32, 4.20, 0.32), true)
		k.call("bx", "lw.gilt",   Vector3(cx, 5.24, 7.62), Vector3(0.42, 0.14, 0.42), false)
	# East Porch carved walnut-and-cedar jali lattice screen (x = 27.72, y = 1.18..5.45, z = 4.18..7.62)
	k.call("bx", "lw.walnut", Vector3(27.72, 3.30, 5.90), Vector3(0.22, 4.28, 3.56), true)
	for jz: float in [4.60, 5.25, 5.90, 6.55, 7.20]:
		k.call("bx", "lw.cedar", Vector3(27.58, 3.30, jz), Vector3(0.08, 4.10, 0.10), false)
	for jy: float in [1.90, 2.75, 3.60, 4.45]:
		k.call("bx", "lw.cedar", Vector3(27.58, jy, 5.90), Vector3(0.08, 0.10, 3.40), false)
	k.call("bx", "lw.walnut", Vector3(19.0, 5.56, 6.10), Vector3(18.2, 0.30, 4.30), true)
	k.call("bx", "lw.purple", Vector3(19.0, 5.96, 6.10), Vector3(18.5, 0.50, 4.60), false)
	k.call("bx", "lw.gilt",   Vector3(19.0, 6.25, 6.10), Vector3(18.7, 0.08, 4.75), false)
	# Porch jharokha tea benches (SEATS tea_7 & tea_8!)
	for px: float in [15.2, 22.8]:
		k.call("bx", "lw.carv.w",   Vector3(px, 0.24, 5.6), Vector3(2.4, 0.44, 0.78), true)
		k.call("bx", "lw.rug.teal", Vector3(px, 0.50, 5.6), Vector3(2.3, 0.09, 0.72), false)

	# ---- 4. Tea Hall Interior Ceiling (y = +6.20 m), Wall-to-Wall Corbel Beams, Unified Wainscoting & Pilasters!
	k.call("bx", "lw.walnut", Vector3(19.0, 6.36, -2.0), Vector3(18.4, 0.32, 12.4), true)
	# Wall-to-wall N-S load-bearing rafters seated cleanly on stepped cedar corbels + E-W collar tie-beams!
	for bx_t: float in [13.0, 16.0, 19.0, 22.0, 25.0]:
		Parts.corbel_beam(k, Vector3(bx_t, 0.0, -7.85), Vector3(bx_t, 0.0, 3.85), 6.20, 0.32, 0.36, "lw.cedar", "lw.walnut", "lw.gilt")
	for bz_t: float in [-5.4, 1.85]:
		Parts.corbel_beam(k, Vector3(10.15, 0.0, bz_t), Vector3(27.85, 0.0, bz_t), 6.18, 0.28, 0.24, "lw.walnut", "lw.carv.w", "lw.bronze.d")
	# Unified continuous dark cedar wainscoting (y = 0..1.38 m) + gilt dado rail around East, North & West walls (clears z=0.4 East stair doorway!)
	k.call("bx", "lw.cedar",  Vector3(27.60, 0.69, -6.55), Vector3(0.12, 1.38, 2.20), true)
	k.call("bx", "lw.cedar",  Vector3(27.60, 0.69, -1.90), Vector3(0.12, 1.38, 2.20), true)
	k.call("bx", "lw.cedar",  Vector3(27.60, 0.69,  2.65), Vector3(0.12, 1.38, 1.90), true)
	k.call("bx", "lw.gilt",   Vector3(27.58, 1.40, -6.55), Vector3(0.10, 0.06, 2.24), false)
	k.call("bx", "lw.gilt",   Vector3(27.58, 1.40, -1.90), Vector3(0.10, 0.06, 2.24), false)
	k.call("bx", "lw.gilt",   Vector3(27.58, 1.40,  2.65), Vector3(0.10, 0.06, 1.94), false)
	# North wall wainscoting flanking Register portal (x = 19.0, w = 2.8)
	k.call("bx", "lw.cedar",  Vector3(13.90, 0.69, -7.60), Vector3(6.90, 1.38, 0.12), true)
	k.call("bx", "lw.cedar",  Vector3(24.10, 0.69, -7.60), Vector3(6.90, 1.38, 0.12), true)
	k.call("bx", "lw.gilt",   Vector3(13.90, 1.40, -7.58), Vector3(6.94, 0.06, 0.10), false)
	k.call("bx", "lw.gilt",   Vector3(24.10, 1.40, -7.58), Vector3(6.94, 0.06, 0.10), false)
	# West wall wainscoting flanking Count-Wall portal (z = -4.5, w = 3.0)
	k.call("bx", "lw.cedar",  Vector3(10.38, 0.69,  0.50), Vector3(0.12, 1.38, 6.40), true)
	k.call("bx", "lw.gilt",   Vector3(10.40, 1.40,  0.50), Vector3(0.10, 0.06, 6.44), false)
	# Full-height carved walnut wall pilasters aligned 100% dead-center under E-W collar tie-beams (-5.4 & 1.85) + corner piers!
	for pz_e: float in [-7.45, -5.4, 1.85, 3.45]:
		k.call("bx", "lw.walnut", Vector3(27.54, 3.10, pz_e), Vector3(0.28, 6.18, 0.30), false)
		k.call("bx", "lw.gilt",   Vector3(27.50, 5.50, pz_e), Vector3(0.32, 0.10, 0.34), false)
	for px_n: float in [13.0, 16.0, 22.0, 25.0]:
		k.call("bx", "lw.walnut", Vector3(px_n, 3.10, -7.54), Vector3(0.30, 6.18, 0.28), false)
	# Dressed stone & gilt-edged hearth border + patterned Xanadui teal threshold runners (ZERO pitch-black floor bands in Shot 05!)
	k.call("bx", "lw.stone.d",  Vector3(19.0, -0.006, -2.4), Vector3(7.10, 0.028, 6.90), false)
	k.call("bx", "lw.gilt",     Vector3(19.0, -0.002, -2.4), Vector3(6.68, 0.024, 6.48), false)
	k.call("bx", "lw.stone.d",  Vector3(19.0, -0.006,  2.3), Vector3(2.40, 0.028, 2.80), false)
	k.call("bx", "lw.rug.teal", Vector3(19.0, -0.001,  2.3), Vector3(1.88, 0.024, 2.60), false)
	k.call("bx", "lw.stone.d",  Vector3(19.0, -0.006, -6.8), Vector3(2.60, 0.028, 1.90), false)
	k.call("bx", "lw.rug.teal", Vector3(19.0, -0.001, -6.8), Vector3(2.04, 0.024, 1.72), false)
	# Continuous cholet friezes unifying East & North upper walls cleanly!
	Parts.cholet_frieze(k, Vector3(27.58, 0.0, -7.4), Vector3(27.58, 0.0, 3.4), 4.82, Vector3(-1, 0, 0))
	Parts.cholet_frieze(k, Vector3(10.8, 0.0, -7.62), Vector3(17.2, 0.0, -7.62), 4.82, Vector3(0, 0, 1))
	Parts.cholet_frieze(k, Vector3(20.8, 0.0, -7.62), Vector3(27.2, 0.0, -7.62), 4.82, Vector3(0, 0, 1))
	# Boldly corbelled carved walnut tea-brick & celadon-vessel shelves densely stocked with glazed caddies & tea-bricks (05)!
	for sb_x: float in [13.25, 14.10, 14.90, 15.75]:
		k.call("bx", "lw.walnut", Vector3(sb_x, 1.44, -7.36), Vector3(0.14, 0.32, 0.44), false)
		k.call("bx", "lw.gilt",   Vector3(sb_x, 1.54, -7.14), Vector3(0.16, 0.06, 0.06), false)
		k.call("bx", "lw.walnut", Vector3(sb_x, 2.24, -7.36), Vector3(0.14, 0.32, 0.44), false)
		k.call("bx", "lw.gilt",   Vector3(sb_x, 2.34, -7.14), Vector3(0.16, 0.06, 0.06), false)
	k.call("bx", "lw.carv.w", Vector3(14.5, 1.62, -7.40), Vector3(2.96, 0.12, 0.48), false)
	k.call("bx", "lw.carv.w", Vector3(14.5, 2.42, -7.40), Vector3(2.96, 0.12, 0.48), false)
	for ti_s in 8:
		var tx_s := 13.22 + float(ti_s) * 0.36
		var m_jar: String = ["lw.celadon", "lw.copper", "lw.lacquer", "lw.brass"][ti_s % 4]
		Parts.sculpted_jar(k, Vector3(tx_s, 1.68, -7.40), 0.34 + float(ti_s % 3) * 0.06, 0.11, m_jar, "lw.gilt", false)
		if ti_s % 3 == 0:
			Parts.sculpted_jar(k, Vector3(tx_s, 2.48, -7.40), 0.30, 0.10, "lw.celadon", "lw.brass", false)
		else:
			k.call("bx",  "lw.walnut" if ti_s % 2 == 0 else "lw.oak", Vector3(tx_s, 2.58, -7.40), Vector3(0.24, 0.18 + float(ti_s % 2) * 0.08, 0.22), false)
			k.call("bx",  "lw.gilt", Vector3(tx_s, 2.70 + float(ti_s % 2) * 0.04, -7.40), Vector3(0.18, 0.04, 0.18), false)
	# Woven crimson & gilt highland wall hanging flanking the Register portal on North wall!
	k.call("bx", "lw.gilt", Vector3(23.5, 4.15, -7.54), Vector3(2.10, 0.10, 0.10), false)
	k.call("bx", "lw.rug",  Vector3(23.5, 2.78, -7.56), Vector3(1.88, 2.60, 0.06), false)
	k.call("bx", "lw.gilt", Vector3(23.5, 1.48, -7.54), Vector3(1.96, 0.08, 0.08), false)

	# ---- 5. HERO SYNTHESIS CENTERPIECE: Steaming Xanadui Brass Samovar Hearth + Carpets, Tea Trays & Rich Clutter!
	Parts.samovar_tea_hearth(k, Vector3(19.0, 0.00, -2.4), z, lmask)
	# Grounded low carved walnut tea trays with brass teapots & celadon cups beside the seating bolsters (clear of SEATS!)
	for tr_p: Vector3 in [Vector3(17.75, 0.00, -1.05), Vector3(20.25, 0.00, -1.05), Vector3(17.75, 0.00, -3.75), Vector3(20.25, 0.00, -3.75)]:
		k.call("bx",  "lw.walnut",  tr_p + Vector3(0, 0.12, 0), Vector3(0.76, 0.20, 0.56), false)
		k.call("bx",  "lw.brass",   tr_p + Vector3(0, 0.23, 0), Vector3(0.68, 0.02, 0.48), false)
		Parts.sculpted_jar(k, tr_p + Vector3(-0.14, 0.24, 0.0), 0.24, 0.10, "lw.copper", "lw.brass", false)
		k.call("cyl", "lw.celadon", tr_p + Vector3( 0.14, 0.29,  0.10), 0.055, 0.10, 8, false)
		k.call("cyl", "lw.celadon", tr_p + Vector3( 0.14, 0.29, -0.10), 0.055, 0.10, 8, false)
	# Glowing coal trivet & copper kettle + carved cedar firewood box + perimeter tea credenzas & stacked reed tea-bales!
	k.call("cyl", "lw.iron",        Vector3(18.0, 0.12, -2.4), 0.26, 0.22, 10, false)
	k.call("cyl", "lw.brazier.coal",Vector3(18.0, 0.24, -2.4), 0.18, 0.04, 10, false)
	Parts.sculpted_jar(k, Vector3(18.0, 0.26, -2.4), 0.28, 0.14, "lw.copper", "lw.brass", false)
	# Low perimeter tea-host credenza & woven reed tea-brick bales enriching foreground & east margins (05!)
	Parts.desk(k, Vector3(13.6, 0.0, 2.8), 2.40, 0.82, false)
	Parts.sculpted_jar(k, Vector3(13.1, 0.83, 2.8), 0.36, 0.15, "lw.brass", "lw.gilt", false)
	Parts.sculpted_jar(k, Vector3(13.9, 0.83, 2.7), 0.28, 0.11, "lw.celadon", "lw.brass", false)
	Parts.sculpted_jar(k, Vector3(14.3, 0.83, 2.9), 0.24, 0.10, "lw.celadon", "lw.brass", false)
	k.call("bx",  "lw.reed",    Vector3(23.2, 0.28, 2.6), Vector3(1.10, 0.56, 0.78), true)
	k.call("bx",  "lw.reed",    Vector3(23.3, 0.76, 2.6), Vector3(0.88, 0.40, 0.64), false)
	k.call("bx",  "lw.oak",     Vector3(25.8, 0.36, -6.5), Vector3(1.16, 0.72, 0.92), true)
	k.call("bx",  "lw.oak",     Vector3(25.9, 0.94, -6.6), Vector3(0.84, 0.44, 0.66), false)
	Parts.sculpted_jar(k, Vector3(24.6, 0.00, -6.6), 0.84, 0.26, "lw.celadon", "lw.brass", true)
	k.call("bx",  "lw.oak",     Vector3(25.8, 0.34,  2.2), Vector3(1.10, 0.68, 0.96), true)
	Parts.sculpted_jar(k, Vector3(25.8, 0.68,  2.2), 0.52, 0.22, "lw.celadon", "lw.brass", false)
	k.call("bx",  "lw.carv.w",  Vector3(12.2, 0.26, -0.4), Vector3(0.76, 0.46, 1.85), true)
	k.call("bx",  "lw.rug",     Vector3(12.2, 0.53, -0.4), Vector3(0.66, 0.08, 1.72), false)
	Parts.sculpted_jar(k, Vector3(12.4, 0.00, -2.0), 0.72, 0.22, "lw.copper", "lw.brass", true)
	# Foreground-left tea-caddy serving table + SCULPTED celadon pitcher + brass teapot + woven leaf-basket grounding Shot 05 bottom-left!
	k.call("bx",  "lw.walnut",  Vector3(15.0, 0.34,  0.55), Vector3(1.12, 0.68, 0.76), true)
	k.call("bx",  "lw.gilt",    Vector3(15.0, 0.70,  0.55), Vector3(1.18, 0.05, 0.82), false)
	Parts.sculpted_jar(k, Vector3(14.7,  0.72, 0.55), 0.42, 0.14, "lw.celadon", "lw.brass", false)
	Parts.sculpted_jar(k, Vector3(15.25, 0.72, 0.50), 0.30, 0.12, "lw.brass", "lw.gilt", false)
	k.call("cyl", "lw.reed",    Vector3(13.85, 0.24, 0.72), 0.28, 0.48, 10, true)

	# ---- 6. Elected Steward's Faded-Orange Sash & Glass "Shine" Shrine Cabinet (East wall x = +27.1, z = -4.2!)
	k.call("bx", "lw.walnut",      Vector3(27.18, 1.92, -4.2), Vector3(0.76, 3.84, 2.36), true)
	k.call("bx", "lw.carv.w",      Vector3(26.78, 3.92, -4.2), Vector3(0.32, 0.18, 2.60), false)
	k.call("bx", "lw.gilt",        Vector3(26.76, 4.04, -4.2), Vector3(0.36, 0.08, 2.68), false)
	for sz_c: float in [-5.24, -3.16]:
		k.call("bx", "lw.carv.w",  Vector3(26.78, 1.92, sz_c), Vector3(0.24, 3.68, 0.22), false)
		k.call("bx", "lw.gilt",    Vector3(26.76, 3.62, sz_c), Vector3(0.28, 0.12, 0.26), false)
	k.call("bx", "lw.rug.teal",    Vector3(26.78, 2.08, -4.2), Vector3(0.06, 2.40, 1.62), false)
	k.call("bx", "lw.gilt",        Vector3(26.74, 3.30, -4.2), Vector3(0.14, 0.10, 1.78), false)
	k.call("bx", "lw.stone.d",     Vector3(26.86, 0.43, -4.2), Vector3(0.62, 0.82, 1.88), false)
	# Sculpted diagonal draped faded-orange brocade Steward's Sash hung from carved gilt pegs with fringed ends & delicate shine beads!
	var mats_th: RefCounted = z.get("mats")
	var m_sash: Material = mats_th.call("mat", "lw.sash.orange") as Material
	var m_gilt_th: Material = mats_th.call("mat", "lw.gilt") as Material
	var m_moon_th: Material = mats_th.call("mat", "lw.moonglass.w") as Material
	var sash_n := Node3D.new(); sash_n.position = Vector3(26.70, 2.15, -4.2); z.add_child(sash_n)
	Parts._add_m(sash_n, Parts._bm(0.14, 0.08, 0.92), m_gilt_th, Vector3(-0.04, 0.86, 0.0), Vector3.ZERO, lmask, false)
	# Left & right draped diagonal cloth sashes crossing gracefully like an authentic ceremonial baldric!
	Parts._add_m(sash_n, Parts._bm(0.05, 1.76, 0.26), m_sash, Vector3(-0.04, 0.00,  0.14), Vector3( 0.24, 0.0, 0.0), lmask, false)
	Parts._add_m(sash_n, Parts._bm(0.05, 1.68, 0.26), m_sash, Vector3(-0.06, -0.02, -0.14), Vector3(-0.22, 0.0, 0.0), lmask, false)
	Parts._add_m(sash_n, Parts._bm(0.06, 0.14, 0.28), m_gilt_th, Vector3(-0.05, -0.84,  0.34), Vector3(0.0, 0.0, 0.0), lmask, false)
	Parts._add_m(sash_n, Parts._bm(0.06, 0.14, 0.28), m_gilt_th, Vector3(-0.07, -0.82, -0.32), Vector3(0.0, 0.0, 0.0), lmask, false)
	for bi in 3:
		var sp_b := SphereMesh.new(); sp_b.radius = 0.042; sp_b.height = 0.084; sp_b.radial_segments = 10; sp_b.rings = 5
		Parts._add_m(sash_n, sp_b, m_moon_th, Vector3(-0.08, 0.22 - float(bi) * 0.24, 0.0), Vector3.ZERO, lmask, false)

	# ---- 7. Served × Serving Crossing: Recessed Basalt-Curbed Longitudinal Forged-Iron Wet-Slurry Drain Channel (z = -6.2)!
	# Deep wet bluish-white silica channel running cleanly beneath longitudinal iron drain bars (ZERO zebra-tape cross-stripes!)
	k.call("bx", "lw.basalt.d", Vector3(14.5, 0.018, -6.62), Vector3(7.9, 0.036, 0.18), false)
	k.call("bx", "lw.basalt.d", Vector3(14.5, 0.018, -5.78), Vector3(7.9, 0.036, 0.18), false)
	k.call("bx", "lw.slate",    Vector3(14.5, 0.008, -6.20), Vector3(7.8, 0.016, 0.68), false)
	k.call("bx", "lw.slurry",   Vector3(14.5, 0.016, -6.20), Vector3(7.6, 0.014, 0.50), false)
	for rz_g: float in [-6.40, -6.28, -6.16, -6.04, -5.96]:
		k.call("bx", "lw.iron", Vector3(14.5, 0.028, rz_g), Vector3(7.7, 0.018, 0.035), false)
	for gi in 8:
		k.call("bx", "lw.iron", Vector3(11.1 + float(gi) * 0.96, 0.026, -6.20), Vector3(0.06, 0.020, 0.64), false)

	# ---- 8. Tungang RED Home-Lamps + Warm Golden-Amber Samovar Hearth Glow (3 lamps within Zone III budget!)
	var l1: OmniLight3D = z.call("lamp", Vector3(19.0, 3.8, -2.4), Color(1.00, 0.62, 0.22), 8.4, 18.0, true)
	z.call("lights_too", l1, ["count_wall_temple", "register_monks"])
	var l2: OmniLight3D = z.call("lamp", Vector3(14.2, 3.9, -3.4), Color(1.00, 0.64, 0.24), 3.2, 12.0, false)
	l2.omni_attenuation = 1.35
	var l3: OmniLight3D = z.call("lamp", Vector3(24.5, 3.8, -3.2), Color(1.00, 0.58, 0.22), 5.6, 16.0, false)
	z.call("lights_too", l3, ["wheel_walk_terrace"])
	# Iconic Tungang RED Lamp-Code home-lanterns hung at rich eye-catching height (y = 3.55 m!) over tea tables & doorway!
	Parts.lamp_code_lantern(z, Vector3(19.0, 3.60, -2.4), 6.18, "red")
	Parts.lamp_code_lantern(z, Vector3(15.2, 3.55, -2.4), 6.18, "red")
	Parts.lamp_code_lantern(z, Vector3(22.8, 3.55, -2.4), 6.18, "red")
	Parts.lamp_code_lantern(z, Vector3(11.4, 3.35, -4.5), 6.18, "red")

	# ---- 9. Interactive Prompts ([E] & [Alt]) — Gadgets #5 & #6 + Wet Slurry Channel!
	z.call("u", "tea_hall_samovar", Vector3(19.0, 1.25, -2.4), "Pour Spiced Highland Tea from the Brass Samovar", func() -> void:
		host.call("action_pour_samovar_tea")
	)
	z.call("u", "steward_sash_display", Vector3(26.4, 1.90, -4.2), "Inspect the Elected Steward's Faded-Orange Sash & Glass 'Shine'", func() -> void:
		host.call("note", "steward_sash_display")
	)
	z.call("u", "slurry_floor_grate", Vector3(14.5, 0.25, -6.2), "Examine the Wet-Slurry Silica Drainage Grating", func() -> void:
		host.call("note", "slurry_floor_grate")
	)
