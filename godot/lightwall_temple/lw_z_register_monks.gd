extends RefCounted
## ZONE V: register_monks — OIDONG HISTORY MONKS' REGISTER OF THE VEINS (gz-register-room) & PIGMENT MILL!
## Elevated +0.40 m above Band 1 (h = 5.8 m -> ceiling +6.20 m, 4.00 m solid cliff rock cover below Band 2!):
##   - Wall-to-wall Order-Blue (#2a4f8a) gilt-edged enamel Register of the Veins plaques (0% English — KScript!)
##   - Long-Watch contemplation alcoves & crackle-celadon ink/tea benches (SEATS reg_1..4!)
##   - Object Met Three Times #3: Anomalous Fire-Opal Flawed Moonglass Slab laid quietly beside wet enamel brushes
##   - Edge-Runner Opal-Spoil Pigment Mill vault grinding waste potch into luminous Order-Blue & purple wall washes!

const Parts := preload("res://lightwall_temple/lw_parts.gd")
const KScript := preload("res://krator/kscript_plaques.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Elevated Register & Pigment Mill Floors (y = +0.40 m) + Solid Cliff Poché Split Cleanly at z = -10.52!
	k.call("bx", "lw.stone",    Vector3(19.0, 0.15, -14.26), Vector3(18.0, 0.50,  7.48), true)
	k.call("bx", "lw.stone",    Vector3(19.0, 0.15,  -9.26), Vector3(18.0, 0.50,  2.52), true)
	k.call("bx", "lw.basalt",   Vector3(19.0, 0.15, -21.00), Vector3(18.0, 0.50,  6.00), true)
	k.call("bx", "lw.poche",    Vector3(19.0, -6.66, -17.26), Vector3(18.0, 13.10, 13.48), false)
	k.call("bx", "lw.poche",    Vector3(19.0, -6.66,  -9.26), Vector3(18.0, 13.10,  2.52), false)

	# ---- 2. Perimeter & Dividing Walls (West x=+10 owned by Zone IV; Zone V owns South, East, North & z=-18!)
	# South wall z = -8.0 (doorway from Glaziers' Tea Hall at x = +19.0 + 3 smooth steps 0.0 -> +0.4 m!)
	k.call("wall", "lw.whitewash", Vector3(10.0, 0.0, -8.0), Vector3(28.0, 0.0, -8.0), 6.2, 0.62, [
		{"u": 9.0, "w": 2.8, "y": -0.02, "h": 3.52, "orders": 1, "head": "point"},
	])
	Parts.cusped_portal(k, Vector3(19.0, 0.0, -8.0), 2.8, 3.52, 0.62, true)
	k.call("stair_flight", "lw.stone", Vector3(19.0, 0.00, -6.5), Vector3(19.0, 0.40, -8.02), 2.6, 3)

	# East cliff wall (x = +28.0, z[-24..-8]) + grounded East cliff-shoulder poché welded flush to x=+31.00 (ZERO bottom notch or outer step in Section 20!)
	k.call("wall", "lw.cliff",   Vector3(28.0, 0.4, -24.0), Vector3(28.0, 0.4,  -8.0), 5.8, 0.68, [])
	k.call("bx",   "lw.poche",   Vector3(29.48, -1.51, -17.26), Vector3(3.04, 23.40, 13.48), false)
	k.call("bx",   "lw.poche",   Vector3(29.48, -1.51,  -9.26), Vector3(3.04, 23.40,  2.52), false)
	k.call("wall", "lw.cliff.d", Vector3(10.0, 0.4, -24.0), Vector3(28.0, 0.4, -24.0), 5.8, 0.68, [])
	# Archive-to-Pigment-Mill dividing wall (z = -18.0, wide 3.2 m portal at x = +19.0!)
	k.call("wall", "lw.stone.d", Vector3(10.0, 0.4, -18.0), Vector3(28.0, 0.4, -18.0), 5.8, 0.58, [
		{"u": 9.0, "w": 3.2, "y": -0.02, "h": 3.40, "orders": 1, "head": "point"},
	])
	Parts.cusped_portal(k, Vector3(19.0, 0.4, -18.0), 3.2, 3.40, 0.58, true)

	# Solid Ceiling Slab (y = +6.20 m -> 4.00 m rock overburden under Band 2 Heliograph Lookout, flush to x = +28.0!)
	k.call("bx", "lw.walnut", Vector3(19.0, 6.36, -17.36), Vector3(18.0, 0.32, 13.68), true)
	k.call("bx", "lw.walnut", Vector3(19.0, 6.36,  -9.16), Vector3(18.0, 0.32,  2.72), true)
	# Wall-to-wall load-bearing ceiling beams anchored into 4 evenly-spaced East rock pilasters framing 3 WIDE plaque bays cleanly (ZERO plaque-pilaster clipping in Shot 10!)
	for bz_a: float in [-8.8, -11.78, -14.74, -17.46]:
		Parts.corbel_beam(k, Vector3(10.18, 0.0, bz_a), Vector3(27.60, 0.0, bz_a), 6.20, 0.34, 0.36, "lw.cedar", "lw.walnut", "lw.bronze.d")
		k.call("bx", "lw.walnut", Vector3(27.54, 3.25, bz_a), Vector3(0.30, 5.70, 0.36), false)
		k.call("bx", "lw.gilt",   Vector3(27.48, 5.65, bz_a), Vector3(0.36, 0.10, 0.42), false)
	Parts.corbel_beam(k, Vector3(10.18, 0.0, -21.0), Vector3(27.60, 0.0, -21.0), 6.20, 0.38, 0.40, "lw.walnut", "lw.walnut", "lw.bronze.d")
	# Sculpted Carved-Cedar & Gilt Coffered Ceiling Medallion + Hanging Octagonal Bronze Temple Chandelier (ZERO fake skylight under Band 2 slab!)
	var mats_ch: RefCounted = z.get("mats")
	var m_brz_ch: Material = mats_ch.call("mat", "lw.bronze.d") as Material
	var m_brass_ch: Material = mats_ch.call("mat", "lw.brass") as Material
	var m_gilt_ch: Material = mats_ch.call("mat", "lw.gilt") as Material
	var m_amb_ch: Material = mats_ch.call("mat", "lw.lamp.amber") as Material
	var m_cel_ch: Material = mats_ch.call("mat", "lw.celadon") as Material
	# Stepped carved timber coffer surround framed cleanly between z = -11.8 and z = -14.8 beams
	k.call("bx", "lw.cedar",   Vector3(19.0, 6.13, -12.02), Vector3(3.30, 0.14, 0.18), false)
	k.call("bx", "lw.cedar",   Vector3(19.0, 6.13, -14.38), Vector3(3.30, 0.14, 0.18), false)
	k.call("bx", "lw.cedar",   Vector3(17.42, 6.13, -13.20), Vector3(0.18, 0.14, 2.30), false)
	k.call("bx", "lw.cedar",   Vector3(20.58, 6.13, -13.20), Vector3(0.18, 0.14, 2.30), false)
	k.call("bx", "lw.celadon", Vector3(19.0, 6.16, -13.20), Vector3(2.96, 0.08, 2.16), false)
	k.call("bx", "lw.gilt",    Vector3(19.0, 6.08, -13.20), Vector3(0.76, 0.10, 0.76), false)
	# Hanging Octagonal Forged-Bronze & Warm-Amber Temple Chandelier suspended above Archivist Desk (y = 4.62 m)
	var chan := Node3D.new(); chan.name = "RegisterBronzeChandelier"; chan.position = Vector3(19.0, 4.62, -13.20); z.add_child(chan)
	var ch_rod := CylinderMesh.new(); ch_rod.top_radius = 0.032; ch_rod.bottom_radius = 0.032; ch_rod.height = 1.54; ch_rod.radial_segments = 8
	Parts._add_m(chan, ch_rod, m_brz_ch, Vector3(0.0, 0.77, 0.0), Vector3.ZERO, lmask, false)
	var ch_hub := CylinderMesh.new(); ch_hub.top_radius = 0.14; ch_hub.bottom_radius = 0.22; ch_hub.height = 0.24; ch_hub.radial_segments = 10
	Parts._add_m(chan, ch_hub, m_gilt_ch, Vector3(0.0, 0.04, 0.0), Vector3.ZERO, lmask, false)
	var ch_fin := CylinderMesh.new(); ch_fin.top_radius = 0.12; ch_fin.bottom_radius = 0.02; ch_fin.height = 0.28; ch_fin.radial_segments = 10
	Parts._add_m(chan, ch_fin, m_cel_ch, Vector3(0.0, -0.22, 0.0), Vector3.ZERO, lmask, false)
	var ch_ring := TorusMesh.new(); ch_ring.inner_radius = 0.78; ch_ring.outer_radius = 0.90; ch_ring.rings = 16
	Parts._add_m(chan, ch_ring, m_brz_ch, Vector3(0.0, 0.0, 0.0), Vector3.ZERO, lmask, false)
	var ch_gilt := TorusMesh.new(); ch_gilt.inner_radius = 0.80; ch_gilt.outer_radius = 0.88; ch_gilt.rings = 16
	Parts._add_m(chan, ch_gilt, m_gilt_ch, Vector3(0.0, 0.06, 0.0), Vector3.ZERO, lmask, false)
	for ci_c in 8:
		var ca := float(ci_c) * TAU / 8.0
		var cx := cos(ca) * 0.84; var cz := sin(ca) * 0.84
		# Radial forged spoke + warm amber glass candle cup!
		var spk := BoxMesh.new(); spk.size = Vector3(0.76, 0.04, 0.04)
		Parts._add_m(chan, spk, m_brass_ch, Vector3(cos(ca) * 0.42, 0.02, sin(ca) * 0.42), Vector3(0.0, -ca, 0.0), lmask, false)
		var cup := CylinderMesh.new(); cup.top_radius = 0.075; cup.bottom_radius = 0.055; cup.height = 0.07; cup.radial_segments = 8
		Parts._add_m(chan, cup, m_brass_ch, Vector3(cx, 0.09, cz), Vector3.ZERO, lmask, false)
		var glb := CylinderMesh.new(); glb.top_radius = 0.052; glb.bottom_radius = 0.046; glb.height = 0.16; glb.radial_segments = 8
		Parts._add_m(chan, glb, m_amb_ch, Vector3(cx, 0.20, cz), Vector3.ZERO, lmask, false)
		if ci_c % 2 == 0:
			var ch_chain := CylinderMesh.new(); ch_chain.top_radius = 0.014; ch_chain.bottom_radius = 0.014; ch_chain.height = 1.62; ch_chain.radial_segments = 6
			Parts._add_m(chan, ch_chain, m_brass_ch, Vector3(cx * 0.56, 0.78, cz * 0.56), Vector3(-sin(ca) * 0.34, 0.0, cos(ca) * 0.34), lmask, false)

	# ---- 3. WALL-TO-WALL ORDER-BLUE (#2a4f8a) ENAMEL REGISTER & DENSELY PACKED ARCHIVAL SCROLL BOOKCASES!
	var mats_ref: RefCounted = z.get("mats")
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var register_titles := [
		["Laitwal Band One", "Potch Seam North"],
		["Great Potch Line", "Fifth Treaty Tally"],
		["Sinter Cove Weir", "Deep Vein Watch"],
	]
	# East wall monumental enamel gallery: 3 centered wall bays STRICTLY between pilasters [-17.46, -14.74, -11.78, -8.8] -> >= 0.22 m margin on ALL sides (0% clipping!)
	k.call("bx", "lw.order.blue", Vector3(27.56, 1.02, -13.2), Vector3(0.12, 1.24, 8.8), false)
	k.call("bx", "lw.gilt",       Vector3(27.52, 1.66, -13.2), Vector3(0.16, 0.08, 8.9), false)
	var bay_zs := [-16.10, -13.26, -10.29]
	for pi in 3:
		var pz: float = float(bay_zs[pi])
		var pair: Array = register_titles[pi]
		Parts.enamel_quad(z, KScript.order_sign_mat(str(pair[0]), str(pair[1]), Color(0.165, 0.310, 0.541)), 1.92, 1.26, Vector3(27.54, 2.75, pz), Vector3(0.0, -PI * 0.5, 0.0), lmask, m_gilt)
		Parts.enamel_quad(z, Parts.glazier_enamel_mat("timetable" if pi % 2 == 0 else "treaty"), 1.78, 1.02, Vector3(27.54, 4.28, pz), Vector3(0.0, -PI * 0.5, 0.0), lmask, m_gilt)
	# North archive wall flanking pigment-mill portal (z = -17.58): twin Order-blue vein registers facing +Z!
	for nx: float in [13.8, 24.2]:
		Parts.enamel_quad(z, KScript.order_sign_mat("Register of Veins", str(nx), Color(0.165, 0.310, 0.541)), 2.72, 1.44, Vector3(nx, 2.75, -17.58), Vector3.ZERO, lmask, m_gilt)

	# Dress South Archive Wall (z = -8.40, right side of Shot 10!) with walnut wainscoting & 90%-FULL loaded archival bookcases!
	k.call("bx", "lw.cedar", Vector3(14.0, 1.05, -8.38), Vector3(6.60, 1.26, 0.12), true)
	k.call("bx", "lw.cedar", Vector3(24.0, 1.05, -8.38), Vector3(6.60, 1.26, 0.12), true)
	k.call("bx", "lw.gilt",  Vector3(14.0, 1.70, -8.40), Vector3(6.66, 0.06, 0.12), false)
	k.call("bx", "lw.gilt",  Vector3(24.0, 1.70, -8.40), Vector3(6.66, 0.06, 0.12), false)
	Parts.cholet_frieze(k, Vector3(10.8, 0.4, -8.40), Vector3(17.1, 0.4, -8.40), 4.55, Vector3(0, 0, -1))
	Parts.cholet_frieze(k, Vector3(20.9, 0.4, -8.40), Vector3(27.2, 0.4, -8.40), 4.55, Vector3(0, 0, -1))
	var book_mats := ["lw.order.blue", "lw.lacquer", "lw.walnut", "lw.cholet.r", "lw.purple", "lw.oak", "lw.cholet.s"]
	for bc_x: float in [14.2, 23.8]:
		# Tall recessed dark-walnut archival bookcase with vertical dividers & realistic thin bound leather/enamel ledgers + scroll cubbies!
		k.call("bx", "lw.walnut", Vector3(bc_x, 2.25, -8.62), Vector3(3.40, 3.70, 0.54), true)
		k.call("bx", "lw.gilt",   Vector3(bc_x, 4.14, -8.66), Vector3(3.56, 0.10, 0.62), false)
		for vx_b: float in [-1.62, -0.54, 0.54, 1.62]:
			k.call("bx", "lw.cedar", Vector3(bc_x + vx_b, 2.25, -8.84), Vector3(0.10, 3.60, 0.16), false)
		for sy_b: float in [1.05, 1.65, 2.25, 2.85, 3.45]:
			k.call("bx", "lw.cedar", Vector3(bc_x, sy_b, -8.72), Vector3(3.26, 0.07, 0.52), false)
			var shelf_i := int(round((sy_b - 1.05) / 0.60))
			# Populate each of the 3 bays with realistic thin bound ledgers, horizontal folio stacks, or rolled parchment scrolls!
			for bay_i in 3:
				var bay_x0 := bc_x - 1.50 + float(bay_i) * 1.08
				if (bay_i + shelf_i) % 4 == 3:
					# Horizontal stacked archive folio pile + rolled parchment tubes!
					for st_i in 4:
						var sm_k: String = book_mats[(bay_i * 2 + shelf_i + st_i) % book_mats.size()]
						k.call("bx", sm_k, Vector3(bay_x0 + 0.24, sy_b + 0.065 + float(st_i) * 0.062, -8.80), Vector3(0.42, 0.052, 0.30), false)
					for sc_j in 3:
						k.call("cyl", "lw.parch", Vector3(bay_x0 + 0.64 + float(sc_j) * 0.11, sy_b + 0.21, -8.82), 0.042, 0.34, 8, false)
				else:
					# Tight realistic row of thin bound ledgers (4.5-6.5 cm spine thickness, varied heights & gilt spine bands!)
					var bx_cur := bay_x0 + 0.05
					for bi in 11:
						var bw := 0.048 + float((bi * 3 + shelf_i) % 3) * 0.012
						if bx_cur + bw > bay_x0 + 0.96:
							break
						var bh := 0.26 + float((bi * 5 + bay_i * 3 + shelf_i) % 5) * 0.028
						var bm_k: String = book_mats[(bi * 3 + bay_i + shelf_i * 2) % book_mats.size()]
						k.call("bx", bm_k, Vector3(bx_cur + bw * 0.5, sy_b + 0.035 + bh * 0.5, -8.81), Vector3(bw, bh, 0.26), false)
						if bi % 3 == 0:
							k.call("bx", "lw.gilt", Vector3(bx_cur + bw * 0.5, sy_b + 0.035 + bh * 0.72, -8.945), Vector3(bw + 0.004, 0.022, 0.012), false)
						bx_cur += bw + 0.014

	# ---- 4. OBJECT MET THREE TIMES #3: Central Archivist Desk, Flawed Moonglass Slab & Scholarly Floor Clutter!
	k.call("bx", "lw.rug.teal", Vector3(19.0, 0.414, -13.2), Vector3(7.4, 0.020, 5.8), false)
	Parts.desk(k, Vector3(18.8, 0.40, -13.2), 3.60, 1.35, true)
	# Crackle-celadon enamel inkpots, unrolled parchment survey charts, stacked Order-blue folios, brass calipers & desk lamps!
	for iz: float in [-14.2, -12.2]:
		k.call("cyl", "lw.celadon",    Vector3(18.8, 1.28, iz), 0.11, 0.16, 12, false)
		k.call("cyl", "lw.order.blue", Vector3(18.8, 1.37, iz), 0.08, 0.04, 10, false)
		k.call("bx",  "lw.parch",      Vector3(18.35, 1.24, iz + 0.26), Vector3(0.52, 0.03, 0.62), false)
		k.call("bx",  "lw.order.blue", Vector3(19.18, 1.28, iz - 0.18), Vector3(0.36, 0.09, 0.44), false)
		k.call("bx",  "lw.lacquer",    Vector3(19.20, 1.37, iz - 0.18), Vector3(0.32, 0.07, 0.40), false)
	# Warm glowing brass archivist desk oil-lamps at both ends of desk + opal-caliper tray
	for lz_d: float in [-14.70, -11.70]:
		k.call("cyl", "lw.brass",      Vector3(19.15, 1.36, lz_d), 0.11, 0.22, 10, false)
		k.call("cyl", "lw.lamp.amber", Vector3(19.15, 1.54, lz_d), 0.08, 0.18, 10, false)
		k.call("cyl", "lw.brass",      Vector3(19.15, 1.66, lz_d), 0.14, 0.06, 10, false)
	# THE FLAWED MOONGLASS SLAB CRACKED AROUND AN ANOMALOUS BRIGHT-FIRE CRYSTAL OPAL (on central archivist desk!)
	k.call("bx",  "lw.walnut",     Vector3(18.8, 1.25, -13.2), Vector3(0.84, 0.06, 1.06), false)
	k.call("bx",  "lw.pane.raw",   Vector3(18.8, 1.30, -13.2), Vector3(0.72, 0.05, 0.94), false)
	k.call("bx",  "lw.opal.seam",  Vector3(18.8, 1.33, -13.2), Vector3(0.64, 0.03, 0.08), false)
	k.call("cyl", "lw.opal.ember", Vector3(18.8, 1.36, -13.2), 0.15, 0.14, 6, false)
	# Long-Watch Reading Benches snug beside the Archivist Desk (aligned cleanly with SEATS reg_1..4!)
	for sz: float in [-12.2, -14.2]:
		k.call("bx", "lw.walnut",     Vector3(17.1, 0.62, sz), Vector3(0.68, 0.44, 1.18), true)
		k.call("bx", "lw.order.blue", Vector3(17.1, 0.86, sz), Vector3(0.64, 0.07, 1.12), false)
		k.call("bx", "lw.walnut",     Vector3(20.5, 0.62, sz), Vector3(0.68, 0.44, 1.18), true)
		k.call("bx", "lw.order.blue", Vector3(20.5, 0.86, sz), Vector3(0.64, 0.07, 1.12), false)
	# Scholarly perimeter clutter: woven parchment-scroll baskets, stacked ledger crates, archive chests & right-aisle scholar's folio-cart (Shot 10!)
	Parts.archival_chest(k, Vector3(13.2, 0.40, -16.8), "lw.order.blue", "lw.gilt")
	Parts.archival_chest(k, Vector3(24.8, 0.40, -16.6), "lw.walnut", "lw.brass")
	k.call("bx",  "lw.walnut",     Vector3(23.5, 0.72, -10.5), Vector3(1.10, 0.64, 0.62), true)
	k.call("bx",  "lw.gilt",       Vector3(23.5, 1.06, -10.5), Vector3(1.16, 0.05, 0.68), false)
	k.call("bx",  "lw.order.blue", Vector3(23.3, 1.14, -10.5), Vector3(0.42, 0.10, 0.36), false)
	k.call("bx",  "lw.lacquer",    Vector3(23.8, 1.13, -10.5), Vector3(0.36, 0.08, 0.32), false)
	k.call("bx",  "lw.oak",        Vector3(15.2, 0.64, -10.8), Vector3(0.64, 0.48, 0.56), true)
	k.call("bx",  "lw.order.blue", Vector3(15.2, 0.92, -10.8), Vector3(0.46, 0.08, 0.38), false)
	k.call("bx",  "lw.lacquer",    Vector3(15.2, 1.00, -10.8), Vector3(0.40, 0.07, 0.34), false)
	for sc_p: Vector3 in [Vector3(15.2, 0.40, -16.8), Vector3(25.6, 0.40, -10.4), Vector3(12.2, 0.40, -10.4)]:
		k.call("cyl", "lw.reed",  sc_p + Vector3(0, 0.30, 0), 0.30, 0.60, 10, true)
		k.call("cyl", "lw.parch", sc_p + Vector3(-0.08, 0.66,  0.04), 0.055, 0.42, 8, false)
		k.call("cyl", "lw.parch", sc_p + Vector3( 0.09, 0.64, -0.05), 0.055, 0.38, 8, false)
		k.call("cyl", "lw.parch", sc_p + Vector3( 0.00, 0.68,  0.08), 0.050, 0.44, 8, false)
	# FOREGROUND MUSEUM SPECIMEN STAND: Cracked Translucent Moonglass-Potch Slab w/ Glowing Volcanic Fire-Opal Flaw, Brass Clamps & Loupe (Shot 10!)
	k.call("bx",  "lw.stone.d",    Vector3(14.8, 0.49, -10.2), Vector3(0.62, 0.18, 0.62), true)
	k.call("bx",  "lw.walnut",     Vector3(14.8, 0.98, -10.2), Vector3(0.24, 0.94, 0.24), true)
	k.call("bx",  "lw.carv.w",     Vector3(14.8, 1.46, -10.2), Vector3(0.96, 0.10, 0.72), false)
	k.call("bx",  "lw.rug",        Vector3(14.8, 1.52, -10.2), Vector3(0.84, 0.03, 0.60), false)
	# Cracked sea-glass moonglass slab held by brass specimen clamps with glowing diagonal fire-opal & turquoise vein inclusion!
	k.call("bx",  "lw.pane.raw",   Vector3(14.80, 1.58, -10.20), Vector3(0.68, 0.07, 0.46), false)
	k.call("bx",  "lw.opal.seam",  Vector3(14.80, 1.62, -10.20), Vector3(0.62, 0.03, 0.06), false)
	k.call("cyl", "lw.opal.fire",  Vector3(14.82, 1.64, -10.20), 0.11, 0.10, 5, false)
	k.call("cyl", "lw.opal.ember", Vector3(14.70, 1.63, -10.16), 0.07, 0.08, 5, false)
	for clx: float in [14.44, 15.16]:
		k.call("bx", "lw.gilt", Vector3(clx, 1.59, -10.20), Vector3(0.06, 0.12, 0.14), false)
	k.call("cyl", "lw.brass", Vector3(15.12, 1.59, -9.98), 0.08, 0.04, 12, false)

	# ---- 5. EDGE-RUNNER OPAL-SPOIL PIGMENT MILL VAULT (Z[-24..-18])!
	k.call("bx", "lw.cliff.d", Vector3(10.44, 3.29, -20.15), Vector3(0.24, 5.78, 3.74), true)
	k.call("bx", "lw.cliff",   Vector3(10.54, 3.29, -21.98), Vector3(0.36, 5.78, 0.42), false)
	k.call("bx", "lw.cliff.d", Vector3(10.44, 4.84, -23.05), Vector3(0.24, 2.64, 1.72), false)
	# COFFERED INDUSTRIAL TIMBER CEILING & SHAFT THRUST-BEARING FRAMING (fixes featureless flat ceiling in Shot 11!)
	for mz_b: float in [-19.20, -22.80]:
		Parts.corbel_beam(k, Vector3(10.52, 0.0, mz_b), Vector3(27.56, 0.0, mz_b), 6.18, 0.36, 0.40, "lw.walnut", "lw.walnut", "lw.bronze.d")
		k.call("bx", "lw.cliff", Vector3(27.50, 3.25, mz_b), Vector3(0.44, 5.70, 0.44), false)
	# Twin N-S thrust-bearing girders flanking the rotating crown-gear shaft & anchored cleanly to North/South mill walls!
	for mx_g: float in [17.55, 20.45]:
		k.call("bx", "lw.walnut",   Vector3(mx_g, 5.96, -21.00), Vector3(0.34, 0.42, 5.60), false)
		k.call("bx", "lw.bronze.d", Vector3(mx_g, 5.74, -21.00), Vector3(0.38, 0.05, 5.60), false)
		k.call("bx", "lw.iron",     Vector3(mx_g, 5.96, -21.00), Vector3(0.40, 0.46, 0.14), false)
	# Subtle crushed cobalt & violet pigment dust spill patches around the stone mill curb (authentic working wear in Shot 11!)
	for pd_s: Array in [[17.6, -21.4, 0.85, 0.52, "lw.order.blue"], [20.5, -20.2, 0.78, 0.48, "lw.purple"], [19.4, -22.7, 0.92, 0.46, "lw.order.blue"]]:
		k.call("bx", str(pd_s[4]), Vector3(float(pd_s[0]), 0.408, float(pd_s[1])), Vector3(float(pd_s[2]), 0.012, float(pd_s[3])), false)
	var mill_rig := Parts.edge_runner_pigment_mill(k, z, Vector3(19.0, 0.40, -21.0), lmask)
	z.set_meta("pigment_mill_rig", mill_rig)
	# Carved basalt wall pilasters & STRUCTURALLY BRACKETED wooden drying rack holding varied SCULPTED mineral pigment amphorae!
	for px_m: float in [15.2, 22.8]:
		k.call("bx", "lw.cliff", Vector3(px_m, 3.25, -23.56), Vector3(0.54, 5.65, 0.44), false)
	# Vertical walnut wall battens & corbel brackets anchoring both pigment shelves solidly to north rock wall (ZERO floating shelves!)
	for br_x: float in [17.0, 19.0, 21.0]:
		k.call("bx", "lw.walnut", Vector3(br_x, 1.76, -23.62), Vector3(0.14, 1.56, 0.12), false)
		k.call("bx", "lw.walnut", Vector3(br_x, 1.24, -23.44), Vector3(0.12, 0.24, 0.42), false)
		k.call("bx", "lw.walnut", Vector3(br_x, 2.04, -23.44), Vector3(0.12, 0.24, 0.42), false)
	k.call("bx", "lw.walnut", Vector3(19.0, 1.38, -23.42), Vector3(4.60, 0.12, 0.56), true)
	k.call("bx", "lw.walnut", Vector3(19.0, 2.18, -23.42), Vector3(4.60, 0.12, 0.56), true)
	for ji in 6:
		var jx := 17.15 + float(ji) * 0.74
		var jmat: String = ["lw.order.blue", "lw.celadon", "lw.purple"][ji % 3]
		Parts.sculpted_jar(k, Vector3(jx, 1.44, -23.42), 0.46 + float(ji % 2) * 0.08, 0.16, "lw.celadon", jmat, false)
		if ji % 2 == 0:
			Parts.sculpted_jar(k, Vector3(jx, 2.24, -23.42), 0.42 + float(ji % 3) * 0.05, 0.15, jmat, "lw.brass", false)
		else:
			k.call("bx", "lw.oak", Vector3(jx, 2.38, -23.42), Vector3(0.32, 0.28, 0.28), false)
			k.call("bx", jmat,     Vector3(jx, 2.54, -23.42), Vector3(0.24, 0.05, 0.22), false)
	# Hanging mineral-wash linen test tapestries on carved walnut hanging dowels & gilt finials
	for sw_spec: Array in [[13.2, "lw.order.blue"], [24.8, "lw.purple"]]:
		var swx: float = float(sw_spec[0])
		k.call("bx", "lw.walnut", Vector3(swx, 4.02, -23.54), Vector3(1.16, 0.09, 0.12), false)
		k.call("bx", "lw.gilt",   Vector3(swx, 4.02, -23.48), Vector3(1.22, 0.05, 0.05), false)
		k.call("bx", str(sw_spec[1]), Vector3(swx, 3.05, -23.56), Vector3(0.92, 1.84, 0.06), false)
		k.call("bx", "lw.walnut", Vector3(swx, 2.12, -23.54), Vector3(1.06, 0.07, 0.10), false)
	# Stacked celadon pigment vats, open spoil crates, raw azurite burlap sacks, copper rinse buckets & conical crushed mineral heaps!
	for vx: float in [24.2, 25.4]:
		k.call("cyl", "lw.celadon",    Vector3(vx, 0.88, -22.2), 0.44, 0.94, 14, true)
		k.call("cyl", "lw.order.blue" if vx < 24.8 else "lw.purple", Vector3(vx, 1.37, -22.2), 0.38, 0.05, 14, false)
	k.call("bx", "lw.oak",   Vector3(24.6, 0.74, -19.3), Vector3(1.46, 0.68, 1.12), true)
	k.call("bx", "lw.potch", Vector3(24.6, 1.12, -19.3), Vector3(1.24, 0.16, 0.90), false)
	# Cleanly separated woven raw-mineral baskets (zero overlap!), wooden scoop & copper bucket enriching Shot 11 foreground!
	k.call("cyl", "lw.reed",   Vector3(16.50, 0.66, -19.05), 0.28, 0.52, 10, true)
	k.call("cyl", "lw.reed",   Vector3(17.35, 0.62, -18.55), 0.25, 0.44, 10, true)
	k.call("cyl", "lw.copper", Vector3(17.95, 0.58, -19.15), 0.18, 0.36, 12, true)
	k.call("bx",  "lw.birch",  Vector3(17.40, 0.46, -19.45), Vector3(0.46, 0.05, 0.12), false)
	# East mortar-and-pestle mineral sorting bench + tapered conical mineral spoil heaps & coopered pigment buckets!
	Parts.desk(k, Vector3(26.8, 0.40, -21.0), 2.80, 0.84, true)
	k.call("cyl", "lw.stone.d", Vector3(26.7, 1.36, -20.5), 0.22, 0.26, 10, false)
	k.call("cyl", "lw.order.blue", Vector3(26.7, 1.48, -20.5), 0.16, 0.06, 10, false)
	k.call("cyl", "lw.celadon", Vector3(26.7, 1.40, -21.5), 0.16, 0.32, 10, false)
	for dm: Array in [[16.9, -22.3, "lw.order.blue", 0.36], [21.3, -22.0, "lw.purple", 0.34], [17.4, -19.4, "lw.celadon", 0.32], [18.5, -19.2, "lw.order.blue", 0.26]]:
		var hp := MeshInstance3D.new()
		var hcm := CylinderMesh.new(); hcm.top_radius = 0.04; hcm.bottom_radius = float(dm[3]); hcm.height = 0.20; hcm.radial_segments = 9
		hp.mesh = hcm; hp.position = Vector3(float(dm[0]), 0.50, float(dm[1])); hp.layers = lmask
		hp.material_override = mats_ref.call("mat", str(dm[2])) as Material
		hp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(hp)
	for pb: Array in [[16.0, -21.8, "lw.order.blue"], [16.3, -19.8, "lw.purple"], [22.2, -20.0, "lw.celadon"], [21.9, -22.2, "lw.order.blue"], [23.1, -21.0, "lw.purple"]]:
		k.call("cyl", "lw.oak", Vector3(float(pb[0]), 0.68, float(pb[1])), 0.32, 0.56, 12, true)
		k.call("cyl", str(pb[2]), Vector3(float(pb[0]), 0.98, float(pb[1])), 0.28, 0.06, 12, false)
	# Stacked burlap indigo-dye sacks & wooden paddle leaning cleanly on far floor behind mill tub (kills bare far-floor strip in Shot 11!)
	k.call("bx",  "lw.reed",  Vector3(22.9, 0.62, -22.6), Vector3(0.86, 0.44, 0.64), true)
	k.call("bx",  "lw.reed",  Vector3(22.9, 1.00, -22.5), Vector3(0.72, 0.34, 0.54), false)
	k.call("bx",  "lw.birch", Vector3(21.4, 0.88, -22.8), Vector3(0.10, 1.06, 0.04), false)

	# ---- 6. WARM HANGING CHANDELIER POOL + ENAMEL GALLERY + AMBER PIGMENT MILL LIGHTING (EXACTLY 3 lamps!)
	# Focused golden-amber SpotLight3D seated inside the bronze temple chandelier pouring directly onto Archivist Desk & Flawed Opal!
	var r_spot := SpotLight3D.new()
	r_spot.name = "RegisterChandelierSpot"
	r_spot.position = Vector3(19.0, 4.44, -13.2)
	r_spot.look_at_from_position(r_spot.position, Vector3(18.8, 0.4, -13.2), Vector3.FORWARD)
	r_spot.light_color = Color(1.00, 0.80, 0.48)
	r_spot.light_energy = 11.2
	r_spot.spot_range = 10.5
	r_spot.spot_attenuation = 0.55
	r_spot.spot_angle = 35.0
	r_spot.spot_angle_attenuation = 1.65
	r_spot.shadow_enabled = true
	r_spot.shadow_bias = 0.03
	r_spot.light_cull_mask = lmask | (1 << 19)
	r_spot.shadow_caster_mask = lmask | (1 << 19)
	z.add_child(r_spot)
	var r_l2: OmniLight3D = z.call("lamp", Vector3(24.6, 3.6, -13.0), Color(1.00, 0.72, 0.34), 4.6, 15.0, false)
	z.call("lights_too", r_l2, ["count_wall_temple", "glaziers_tea_hall"])
	# Offset slightly off the wooden mill shaft so the timber post doesn't blow out orange while still warming the basalt walls!
	var mill_l: OmniLight3D = z.call("lamp", Vector3(17.4, 3.70, -20.2), Color(1.00, 0.68, 0.28), 8.8, 24.0, false)
	mill_l.omni_attenuation = 1.15
	# Warm hanging Archive pendant lanterns + flanking AMBER Pigment Mill lanterns STRICTLY CLEAR of central king-post drive shaft!
	Parts.lamp_code_lantern(z, Vector3(16.2, 4.15, -13.2), 6.18, "amber")
	Parts.lamp_code_lantern(z, Vector3(21.8, 4.15, -13.2), 6.18, "amber")
	Parts.lamp_code_lantern(z, Vector3(16.2, 3.85, -21.0), 6.18, "amber")
	Parts.lamp_code_lantern(z, Vector3(21.8, 3.85, -21.0), 6.18, "amber")
	Parts.lamp_code_lantern(z, Vector3(16.8, 3.85, -18.8), 6.18, "amber")
	Parts.lamp_code_lantern(z, Vector3(21.2, 3.85, -18.8), 6.18, "amber")

	# ---- 7. Interactive Prompts ([E] & [Alt]) — Gadgets #10, #11, #12 + Register Chest!
	z.call("u", "register_veins_wall", Vector3(26.8, 2.2, -13.0), "Read the Order-Blue Enamel Register of the Veins", func() -> void:
		host.call("note", "register_veins_wall")
	)
	z.call("u", "pigment_mill", Vector3(19.0, 1.5, -21.0), "Turn the Edge-Runner Opal-Spoil Pigment Mill", func() -> void:
		host.call("action_turn_pigment_mill")
	)
	z.call("u", "flawed_opal_slab", Vector3(18.8, 1.5, -13.2), "Examine the Anomalous Fire-Opal Flawed Moonglass Slab", func() -> void:
		host.call("action_inspect_flawed_opal")
	)
	z.call("u", "register_enamel_chest", Vector3(13.2, 1.1, -16.8), "Open the Register of the Veins Enamel Tally Box", func() -> void:
		host.call("action_open_register_chest")
	, "loot")
