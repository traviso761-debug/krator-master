extends RefCounted
## ZONE IV: count_wall_temple — THE GRAND HERO SPACE: HALF-UNDERGROUND COUNT-WALL TEMPLE & MEETING HALL!
##   - Compressed 2.6 m Dressed-Salvage Entry Narthex -> 4.15x dramatic release into 10.8 m Acoustic Vault!
##   - Southern half: battered Potala whitewash + glowing trapezoid moonglass clerestory windows + cholet frieze
##   - Northern half: carved opal-cliff bedrock acoustic click-ribs arching 10.8 m overhead!
##   - West Wall (x = -9.6, z[-17.5..-5.5]): THE MONUMENTAL INDIGO-RULED WHITE COUNT WALL!
##   - Floor (x = -2.2): 8 LOW BRONZE-HOODED WAX COUNT-LAMPS + 2 low shadow-casting Spot/Omni banks
##     aimed dead West onto the Count Wall so raised hands cast razor-sharp voting shadows (CROSS-ZONE LINK #2!)
##   - North Axial Dais (0, 0, -20.2): Laitwal_NeverComingTrainTimetableShrine + Swinging Bronze Station-Bell
##     + Steward's Celadon Lectern holding the Closed Book (ONLY place English prose appears, inside [E] modal!)
##   - Rock-Cut Rear Passage behind Timetable Shrine linking Glassworks, Register Monks & Potch Vein Gallery!

const Parts := preload("res://lightwall_temple/lw_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Floors (y = 0.00 m) & Massive Cliff Poché Below — SPLIT CLEANLY AT x = 0.0 FOR N-S SECTION CUT!
	# temple_entry_narthex X[-10..+10], Z[-2..+2]
	k.call("bx", "lw.basalt", Vector3(-5.0, -0.25, 0.0), Vector3(10.0, 0.50, 4.0), true)
	k.call("bx", "lw.basalt", Vector3( 5.0, -0.25, 0.0), Vector3(10.0, 0.50, 4.0), true)
	# count_wall_nave X[-10..+10], Z[-22..-2]
	k.call("bx", "lw.stone", Vector3(-5.0, -0.25, -12.0), Vector3(10.0, 0.50, 20.0), true)
	k.call("bx", "lw.stone", Vector3( 5.0, -0.25, -12.0), Vector3(10.0, 0.50, 20.0), true)
	# timetable_back_passage X[-10..+10], Z[-26..-22]
	k.call("bx", "lw.basalt.d", Vector3(-5.0, -0.25, -24.0), Vector3(10.0, 0.50, 4.0), true)
	k.call("bx", "lw.basalt.d", Vector3( 5.0, -0.25, -24.0), Vector3(10.0, 0.50, 4.0), true)
	# Solid bedrock poché beneath Zone IV (y = -13.21 .. -0.51 m, flush split at x = 0.0 -> zero vertical crack in section 20!)
	k.call("bx", "lw.poche", Vector3(-5.00, -6.86, -12.0), Vector3(10.00, 12.70, 28.0), false)
	k.call("bx", "lw.poche", Vector3( 5.00, -6.86, -12.0), Vector3(10.00, 12.70, 28.0), false)

	# Dressed-salvage pre-Cataclysm steel tie-plates inlaid flush (+1.5 cm) guiding axial procession from Narthex to Timetable Shrine!
	for tz: float in [-1.2, -3.6, -6.0, -8.4, -10.8, -13.2, -15.6]:
		k.call("bx", "lw.rail.steel", Vector3(0.0, 0.015, tz), Vector3(1.65, 0.03, 0.24), false)

	# ---- 2. POTALA SOUTH FRONT FACADE (z = +2.0, X[-10..+10], h = 10.8 m!)
	# Compressed 2.60 m portal into Narthex -> 4.15x compress-and-release into the 10.8 m Count-Wall Temple!
	k.call("wall", "lw.whitewash", Vector3(-10.0, 0.0, 2.0), Vector3(10.0, 0.0, 2.0), 10.8, 0.72, [
		{"u": 10.0, "w": 3.8, "y": -0.02, "h": 2.62, "orders": 1, "head": "point"},
	])
	# Section-cut poché plug inside z=+2.0 wall behind x = -0.08!
	k.call("bx", "lw.poche", Vector3(-0.08, 6.70, 2.0), Vector3(0.14, 8.10, 0.50), false)
	Parts.cusped_portal(k, Vector3(0.0, 0.0, 2.0), 3.8, 2.62, 0.72, true)
	# Iconic Band 1 Potala Exterior Parapet Band (#6e4876), Cholet Frieze & 3 Glowing Moonglass Clerestory Windows!
	k.call("bx", "lw.purple", Vector3(-5.0, 10.20, 2.54), Vector3(10.0, 1.35, 0.30), false)
	k.call("bx", "lw.purple", Vector3( 5.0, 10.20, 2.54), Vector3(10.0, 1.35, 0.30), false)
	k.call("bx", "lw.gilt",   Vector3(-5.0, 10.94, 2.58), Vector3(10.1, 0.14, 0.34), false)
	k.call("bx", "lw.gilt",   Vector3( 5.0, 10.94, 2.58), Vector3(10.1, 0.14, 0.34), false)
	Parts.cholet_frieze(k, Vector3(-9.5, 0.0, 2.40), Vector3(9.5, 0.0, 2.40), 4.65, Vector3(0, 0, 1))
	# Exterior battered corner buttresses (authentic beta ~ 0.07 rad stepped Potala slope!)
	for bx_f: float in [-9.65, 9.65]:
		k.call("bx", "lw.whitewash", Vector3(bx_f, 1.80, 2.62), Vector3(1.10, 3.60, 0.48), true)
		k.call("bx", "lw.whitewash", Vector3(bx_f, 5.40, 2.56), Vector3(0.94, 3.60, 0.36), false)
		k.call("bx", "lw.whitewash", Vector3(bx_f, 8.80, 2.50), Vector3(0.80, 3.20, 0.24), false)

	var temple_glass_mat := StandardMaterial3D.new()
	temple_glass_mat.albedo_color = Color(0.86, 0.90, 0.98)
	temple_glass_mat.roughness = 0.22
	temple_glass_mat.emission_enabled = true
	temple_glass_mat.emission = Color(0.88, 0.92, 1.00)
	temple_glass_mat.emission_energy_multiplier = 1.15
	# Three grand trapezoid moonglass windows illuminating Upper Visitor Balcony & Nave! (Object Met Three Times #2!)
	for wx: float in [-6.2, 0.0, 6.2]:
		Parts.trapezoid_moonglass_window(k, z, Vector3(wx, 7.65, 2.40), 2.50, 2.70, true, lmask, temple_glass_mat)
		Parts.trapezoid_moonglass_window(k, z, Vector3(wx, 7.65, 1.60), 2.50, 2.70, true, lmask, temple_glass_mat)

	# Compressed Narthex-to-Nave divider wall (z = -2.0, y = 0.0..4.6 m, wide 4.8 m cusped opening -> 4.15x release!)
	k.call("wall", "lw.whitewash", Vector3(-10.0, 0.0, -2.0), Vector3(10.0, 0.0, -2.0), 4.6, 0.60, [
		{"u": 10.0, "w": 4.8, "y": -0.02, "h": 3.62, "orders": 1, "head": "point"},
	])
	Parts.cusped_portal(k, Vector3(0.0, 0.0, -2.0), 4.8, 3.62, 0.60, true)

	# ---- 3. SIDE PERIMETER WALLS OF THE HALF-UNDERGROUND COUNT-WALL TEMPLE (x = -10.0 & x = +10.0, h = 10.8 m!)
	# West Wall (x = -10.0, Z[-22..+2]):
	#   - z = +0.4, y = +5.2: Doorway from temple_ascent_stair onto Upper Visitor Balcony!
	#   - z = -19.5, y = 0.0: Doorway into mirror_silvering_hall (north of the Indigo-Ruled Count Wall!)
	k.call("wall", "lw.whitewash", Vector3(-10.0, 0.0, -22.0), Vector3(-10.0, 0.0, 2.0), 10.8, 0.68, [
		{"u": 2.5,  "w": 2.8, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
		{"u": 22.4, "w": 2.2, "y":  5.18, "h": 3.05, "orders": 1, "head": "flat"},
	])
	Parts.cusped_portal(k, Vector3(-10.0, 0.0, -19.5), 2.8, 3.22, 0.68, false)
	# East Wall (x = +10.0, Z[-22..+2]):
	#   - z = -4.5, y = 0.0: Arched doorway into Glaziers' Tea Hall!
	#   - z = -13.0, y = 0.0: Arched doorway stepping up 3 steps (+0.4 m) into Oidong Register of the Veins!
	k.call("wall", "lw.whitewash", Vector3(10.0, 0.0, -22.0), Vector3(10.0, 0.0, 2.0), 10.8, 0.68, [
		{"u": 17.5, "w": 3.0, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
		{"u":  9.0, "w": 2.8, "y": -0.02, "h": 3.50, "orders": 1, "head": "point"},
	])
	Parts.cusped_portal(k, Vector3(10.0, 0.0, -4.5), 3.0, 3.42, 0.68, false)
	Parts.cusped_portal(k, Vector3(10.0, 0.0, -13.0), 2.8, 3.50, 0.68, false)
	# Smooth 3-riser celadon-inlaid stone threshold steps from Count-Wall Nave (0.0) up flush to Register Hall (+0.40 m at x=10.0)!
	k.call("stair_flight", "lw.stone", Vector3(8.5, 0.00, -13.0), Vector3(10.02, 0.40, -13.0), 2.6, 3)

	# North Sanctuary Wall (z = -22.0, X[-10..+10], h = 10.8 m) with twin arched side passages to Timetable Back Passage!
	k.call("wall", "lw.cliff.d", Vector3(-10.0, 0.0, -22.0), Vector3(10.0, 0.0, -22.0), 10.8, 0.70, [
		{"u": 3.8,  "w": 2.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
		{"u": 16.2, "w": 2.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("bx", "lw.poche", Vector3(-0.08, 5.40, -22.0), Vector3(0.14, 10.70, 0.48), false)

	# ---- 4. HALF-BUILT -> HALF-CARVED ACOUSTIC CLICK-RIB VAULT & CEILING (y = +10.80 m, flush split at x = 0.0!)
	k.call("bx", "lw.walnut", Vector3(-5.0, 10.94,  -6.0), Vector3(10.2, 0.30, 16.4), true)
	k.call("bx", "lw.walnut", Vector3( 5.0, 10.94,  -6.0), Vector3(10.2, 0.30, 16.4), true)
	k.call("bx", "lw.cliff.d",Vector3(-5.0, 11.40, -18.0), Vector3(10.4, 1.20,  8.4), true)
	k.call("bx", "lw.cliff.d",Vector3( 5.0, 11.40, -18.0), Vector3(10.4, 1.20,  8.4), true)
	# Solid cliff brow rising organically above the northern half of the Temple (flush at x = 0.0!)
	k.call("bx", "lw.cliff",  Vector3(-5.00, 16.05, -16.5), Vector3(10.00, 8.10, 11.2), false)
	k.call("bx", "lw.cliff",  Vector3( 5.00, 16.05, -16.5), Vector3(10.00, 8.10, 11.2), false)
	# Southern built roof parapet crown (z[-10..+2])
	k.call("bx", "lw.purple", Vector3(-5.0, 11.28, -4.0), Vector3(10.0, 0.36, 12.2), false)
	k.call("bx", "lw.purple", Vector3( 5.0, 11.28, -4.0), Vector3(10.0, 0.36, 12.2), false)
	# Deep Coffered Optical Moonglass Light-Wells set in ceiling bays!
	for lz_sky: float in [-6.5, -11.5]:
		k.call("bx", "lw.carv.w",    Vector3(0.0, 10.74, lz_sky), Vector3(3.86, 0.16, 2.46), false)
		k.call("bx", "lw.gilt",      Vector3(0.0, 10.64, lz_sky), Vector3(3.56, 0.08, 2.16), false)
		k.call("bx", "lw.moonglass", Vector3(0.0, 10.60, lz_sky), Vector3(3.10, 0.06, 1.72), false)
	# Carved Opal-Cliff Acoustic Click-Ribs in the Northern Rock-Cut Half (z = -10.0, -14.0, -18.0)!
	# West ribs now rest cleanly on stepped gilded stone corbel brackets atop the Count Wall cornice (ZERO dangling stumps!)
	for rz: float in [-10.0, -14.0, -18.0]:
		k.call("bx", "lw.cliff.d", Vector3( 9.25, 5.40, rz), Vector3(0.76, 10.60, 0.72), true)
		k.call("bx", "lw.cliff.d", Vector3(-9.25, 8.88, rz), Vector3(0.76,  3.64, 0.72), false)
		# Stepped gilded stone corbel brackets anchoring each West acoustic rib solidly onto Count-Wall frame (y = 6.66..7.06)!
		k.call("bx", "lw.gilt",    Vector3(-9.36, 6.72, rz), Vector3(0.56,  0.12, 0.92), false)
		k.call("bx", "lw.stone.d", Vector3(-9.30, 6.92, rz), Vector3(0.68,  0.28, 0.84), false)
		k.call("bx", "lw.cliff.d", Vector3(-8.20, 9.75, rz), Vector3(1.40,  1.10, 0.64), false)
		k.call("bx", "lw.cliff.d", Vector3( 8.20, 9.75, rz), Vector3(1.40,  1.10, 0.64), false)
		k.call("bx", "lw.cliff.d", Vector3( 0.00, 10.42, rz), Vector3(17.8, 0.62,  0.62), false)
		k.call("bx", "lw.opal.seam", Vector3(8.84, 5.40, rz), Vector3(0.08, 6.40, 0.22), false)
	# Warm wooden trusses spanning the Southern Potala Half (z = -5.5)!
	k.call("bx", "lw.cedar", Vector3(0.0, 10.42, -5.5), Vector3(18.6, 0.44, 0.42), false)
	k.call("bx", "lw.gilt",  Vector3(0.0, 10.16, -5.5), Vector3(18.6, 0.08, 0.46), false)

	# ---- 5. THE MONUMENTAL INDIGO-RULED WHITE COUNT WALL (West Wall x = -9.54, Z[-17.6..-5.4], Y[0.4..6.4 m]!)
	# Dedicated MeshInstance3D so KHighlight can outline the Count Wall cleanly in celadon green on [Alt]!
	var mats_ref: RefCounted = z.get("mats")
	var cw_screen_mi := MeshInstance3D.new()
	cw_screen_mi.name = "CountWallScreenMesh"
	var cw_bm := BoxMesh.new(); cw_bm.size = Vector3(0.14, 6.00, 12.20)
	cw_screen_mi.mesh = cw_bm
	cw_screen_mi.position = Vector3(-9.54, 3.40, -11.50)
	cw_screen_mi.material_override = mats_ref.call("mat", "lw.countwall") as Material
	cw_screen_mi.layers = lmask
	cw_screen_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(cw_screen_mi)
	# Carved cedar & gilt top/bottom/side frame surrounding the Count Wall
	k.call("bx", "lw.carv.w", Vector3(-9.46, 6.48, -11.50), Vector3(0.24, 0.24, 12.60), false)
	k.call("bx", "lw.gilt",   Vector3(-9.44, 6.64, -11.50), Vector3(0.28, 0.08, 12.74), false)
	k.call("bx", "lw.carv.w", Vector3(-9.46, 0.32, -11.50), Vector3(0.24, 0.22, 12.60), false)
	for cz_e: float in [-17.72, -5.28]:
		k.call("bx", "lw.carv.w", Vector3(-9.46, 3.40, cz_e), Vector3(0.24, 6.28, 0.24), false)
	# TWELVE CRISP HORIZONTAL INDIGO COUNTING LINES (2 cm proud of Count Wall face -> razor-sharp gauge!)
	for li in 12:
		var ly := 0.85 + float(li) * 0.46
		var is_major := (li % 3 == 0)
		k.call("bx", "lw.indigo", Vector3(-9.45, ly, -11.50), Vector3(0.03, 0.075 if is_major else 0.036, 11.96), false)
	# Five vertical gilt quorum section dividers along the Count Wall (pure geometric tallies — ZERO English!)
	for qz: float in [-15.5, -13.5, -11.5, -9.5, -7.5]:
		k.call("bx", "lw.gilt", Vector3(-9.45, 3.40, qz), Vector3(0.025, 5.76, 0.04), false)

	# ---- 6. THE EIGHT LOW BRONZE-HOODED WAX COUNT-LAMPS (x = -2.2, spaced evenly across Count Wall!)
	var lamp_zs := [-6.8, -8.1, -9.4, -10.7, -12.0, -13.3, -14.6, -15.9]
	var cl_rig := Parts.wax_count_lamp_row(k, z, -2.2, lamp_zs, 0.0, lmask)

	# ---- 7. NORTH AXIAL SANCTUARY DAIS: Never-Coming Train Timetable Shrine, Station-Bell & Steward's Book Lectern!
	k.call("bx", "lw.basalt.d", Vector3(0.0, 0.14, -19.8), Vector3(7.6, 0.28, 3.6), true)
	k.call("bx", "lw.gilt",     Vector3(0.0, 0.30, -19.8), Vector3(7.4, 0.04, 3.4), false)
	var tt_rig := Parts.setpiece_timetable_shrine(k, z, Vector3(0.0, 0.32, -20.6), lmask)
	var book_n := Parts.steward_book_lectern(k, z, Vector3(0.0, 0.32, -18.5), lmask)
	# Architectural articulation on the rock-cut North Sanctuary Wall (z = -21.55): stepped basalt pilasters, opal seams & banners!
	for npx: float in [-4.5, 4.5]:
		k.call("bx", "lw.cliff",     Vector3(npx, 5.40, -21.56), Vector3(0.68, 10.60, 0.56), false)
		k.call("bx", "lw.stone.d",   Vector3(npx, 0.65, -21.44), Vector3(0.92,  1.30, 0.68), false)
		k.call("bx", "lw.opal.seam", Vector3(npx, 5.40, -21.24), Vector3(0.18,  6.80, 0.08), false)
		k.call("bx", "lw.gilt",      Vector3(npx, 9.85, -21.50), Vector3(0.84,  0.14, 0.68), false)
	# Flanking Tungang crimson-and-gilt vertical temple banners framing Timetable Shrine!
	for bnx: float in [-3.1, 3.1]:
		k.call("bx", "lw.gilt",   Vector3(bnx, 6.25, -21.56), Vector3(0.96, 0.10, 0.12), false)
		k.call("bx", "lw.rug",    Vector3(bnx, 4.80, -21.58), Vector3(0.82, 2.75, 0.06), false)
		k.call("bx", "lw.gilt",   Vector3(bnx, 3.42, -21.56), Vector3(0.86, 0.08, 0.08), false)
	# Stepped cholet frieze bridging East Potala-whitewash wall to carved dark rock acoustic ribs!
	Parts.cholet_frieze(k, Vector3(9.60, 0.0, -21.0), Vector3(9.60, 0.0, -2.6), 4.65, Vector3(-1, 0, 0))
	# Side liturgical rugs & exact 1:1 UV Order-blue enamel plaque on East Wall!
	k.call("bx", "lw.rug",      Vector3(5.6, 0.014, -8.8),  Vector3(4.8, 0.020, 5.6), false)
	k.call("bx", "lw.rug.teal", Vector3(5.6, 0.014, -16.8), Vector3(4.8, 0.020, 4.4), false)
	Parts.enamel_quad(z, Parts.glazier_enamel_mat("timetable"), 2.20, 1.45, Vector3(9.58, 2.65, -8.8), Vector3(0.0, -PI * 0.5, 0.0), lmask, mats_ref.call("mat", "lw.gilt") as Material)

	# Glaziers' Prism-Vote Token & Offering Chest on East Sanctuary Rug (dedicated Node3D for blue [Alt] outline in Shot 18!)
	var chest_n := Node3D.new()
	chest_n.name = "TempleOfferingChest"
	chest_n.position = Vector3(3.8, 0.0, -15.6)
	chest_n.rotation.y = -0.35
	z.add_child(chest_n)
	var m_wal: Material = mats_ref.call("mat", "lw.walnut") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_blu: Material = mats_ref.call("mat", "lw.order.blue") as Material
	var ch_b := MeshInstance3D.new(); var ch_bm := BoxMesh.new(); ch_bm.size = Vector3(1.18, 0.68, 0.72)
	ch_b.mesh = ch_bm; ch_b.position = Vector3(0, 0.36, 0); ch_b.material_override = m_blu; ch_b.layers = lmask; chest_n.add_child(ch_b)
	var ch_l := MeshInstance3D.new(); var ch_lm := BoxMesh.new(); ch_lm.size = Vector3(1.24, 0.10, 0.78)
	ch_l.mesh = ch_lm; ch_l.position = Vector3(0, 0.74, 0); ch_l.material_override = m_gilt; ch_l.layers = lmask; chest_n.add_child(ch_l)
	for b_cx: float in [-0.40, 0.40]:
		var ch_s := MeshInstance3D.new(); var ch_sm := BoxMesh.new(); ch_sm.size = Vector3(0.09, 0.66, 0.76)
		ch_s.mesh = ch_sm; ch_s.position = Vector3(b_cx, 0.36, 0); ch_s.material_override = m_wal; ch_s.layers = lmask; chest_n.add_child(ch_s)
	var ch_sb := StaticBody3D.new(); var ch_cs := CollisionShape3D.new(); var ch_bs := BoxShape3D.new(); ch_bs.size = Vector3(1.24, 0.80, 0.78)
	ch_cs.shape = ch_bs; ch_cs.position = Vector3(0, 0.40, 0); ch_sb.add_child(ch_cs); chest_n.add_child(ch_sb)

	# ---- 8. ROCK-CUT REAR PASSAGE BEHIND TIMETABLE SHRINE (timetable_back_passage: X[-10..+10], Z[-26..-22], h = 4.4 m!)
	k.call("wall", "lw.cliff.d", Vector3(-10.0, 0.0, -26.0), Vector3(10.0, 0.0, -26.0), 4.4, 0.65, [
		{"u": 16.0, "w": 2.6, "y": -0.02, "h": 3.05, "orders": 1, "head": "flat"},
	])
	k.call("wall", "lw.cliff.d", Vector3(-10.0, 0.0, -26.0), Vector3(-10.0, 0.0, -22.0), 4.4, 0.60, [])
	k.call("wall", "lw.cliff.d", Vector3( 10.0, 0.0, -26.0), Vector3( 10.0, 0.0, -22.0), 4.4, 0.60, [
		{"u": 2.0, "w": 2.0, "y": -0.02, "h": 3.00, "orders": 1, "head": "flat"},
	])
	# Smooth 3-step stone transition up (+0.40 m) into pigment_mill_vault at x = +10.0, z = -24.0!
	k.call("stair_flight", "lw.stone", Vector3(8.5, 0.00, -24.0), Vector3(10.02, 0.40, -24.0), 1.9, 3)
	k.call("bx", "lw.poche", Vector3(-0.08, 2.20, -26.0), Vector3(0.14, 4.30, 0.46), false)
	# Solid rock ceiling at y = +4.40 m (flush split at x = 0.0!)
	k.call("bx", "lw.cliff.d", Vector3(-5.0, 4.55, -24.0), Vector3(10.2, 0.30, 4.4), true)
	k.call("bx", "lw.cliff.d", Vector3( 5.0, 4.55, -24.0), Vector3(10.2, 0.30, 4.4), true)
	Parts.lamp_code_lantern(z, Vector3(0.0, 3.65, -24.0), 4.38, "green")

	# ---- 9. DRAMATIC TWO-LAYER TEMPLE LIGHTING (5 lamps total -> stays cleanly inside 26/32 budget!)
	# THREE WIDE OVERLAPPING SHADOW-CASTING COUNT-LAMP SPOTLIGHTS aimed dead West (-X) across ALL 8 lamps
	# & voters onto the full 12.2 m Indigo-Ruled White Count Wall -> dramatic razor-sharp voting shadows!
	var vote_spots: Array[SpotLight3D] = []
	for vz: float in [-7.6, -11.5, -15.4]:
		var sp := SpotLight3D.new()
		sp.name = "CountWallShadowSpot_%.0f" % absf(vz)
		sp.position = Vector3(0.40, 1.15, vz * 0.92 - 0.9)
		sp.look_at_from_position(sp.position, Vector3(-9.50, 3.10, vz), Vector3.UP)
		sp.light_color = Color(1.00, 0.68, 0.22)
		sp.light_energy = 7.8
		sp.spot_range = 18.0
		sp.spot_attenuation = 0.35
		sp.spot_angle = 48.0
		sp.spot_angle_attenuation = 0.6
		sp.shadow_enabled = true
		sp.shadow_bias = 0.03
		sp.shadow_normal_bias = 0.35
		sp.shadow_blur = 0.6
		sp.light_cull_mask = lmask | (1 << 19)
		sp.shadow_caster_mask = lmask | (1 << 19)
		z.add_child(sp)
		vote_spots.append(sp)

	# Upper pearlescent moonglass skylight bounce (extinguishes cleanly when Shadow-Vote is called!)
	var sky_l1: OmniLight3D = z.call("lamp", Vector3( 0.0, 8.6, -10.5), Color(0.86, 0.91, 1.00), 6.2, 26.0, false)
	# Warm sanctuary accent over the Never-Coming Train Timetable Shrine & Steward's Lectern!
	var shrine_l: OmniLight3D = z.call("lamp", Vector3(0.0, 4.6, -18.8), Color(1.00, 0.74, 0.36), 5.6, 15.0, true)
	z.call("lights_too", sky_l1, ["wheel_walk_terrace"])
	z.call("lights_too", shrine_l, ["potch_vein_gallery"])

	z.set_meta("temple_rig", {
		"vote_spots": vote_spots,
		"sky_lights": [sky_l1],
		"shrine_light": shrine_l,
		"glass_mat": temple_glass_mat,
		"flames": cl_rig["flames"],
		"flame_mat": cl_rig["flame_mat"],
		"bell": tt_rig["bell"],
	})
	# Bind real 3D nodes for crisp multi-color [Alt] highlight outlines (yellow=use, green=read, blue=store!)
	z.set_meta("hl_shapes", {
		"count_lamps_bank": cl_rig["lamps"],
		"timetable_shrine": [tt_rig["root"]],
		"the_book_lectern": [book_n],
		"count_wall_screen": [cw_screen_mi],
		"temple_offering_chest": [chest_n],
	})

	# ---- 10. Interactive Prompts ([E] & [Alt]) — Gadgets #7, #8, #9 + Count Wall Read + Offering Chest!
	z.call("u", "count_lamps_bank", Vector3(-2.2, 0.65, -11.4), "Light the Eight Low Wax Count-Lamps & Call Shadow-Vote", func() -> void:
		host.call("action_toggle_count_lamps")
	, "use")
	z.call("u", "the_book_lectern", Vector3(0.0, 1.35, -18.5), "Open the Book on the Steward's Celadon Lectern", func() -> void:
		host.call("action_read_the_book")
	, "read")
	z.call("u", "timetable_shrine", Vector3(0.0, 1.75, -20.2), "Strike the Station-Bell at the Timetable of the Train That Never Comes", func() -> void:
		host.call("action_ring_timetable_bell")
	, "use")
	z.call("u", "count_wall_screen", Vector3(-9.0, 2.20, -11.5), "Examine the Indigo-Ruled White Shadow-Vote Count Wall", func() -> void:
		host.call("note", "count_wall_screen")
	, "read")
	z.call("u", "temple_offering_chest", Vector3(3.8, 0.90, -15.6), "Open the Count-Wall Prism-Vote Token Chest", func() -> void:
		host.call("action_open_temple_chest")
	, "loot")
