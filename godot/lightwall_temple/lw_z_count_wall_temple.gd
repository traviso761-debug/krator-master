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

	# ---- 1. Floors (y = 0.00 m) & Massive Cliff Poché Below — SPLIT CLEANLY AT x = -0.02 & z = -10.52 FOR SECTIONS 19 & 20!
	# temple_entry_narthex X[-10..+10], Z[-2..+2]
	k.call("bx", "lw.basalt", Vector3(-5.01, -0.25, 0.0), Vector3( 9.98, 0.50, 4.0), true)
	k.call("bx", "lw.basalt", Vector3( 4.99, -0.25, 0.0), Vector3(10.02, 0.50, 4.0), true)
	# count_wall_nave X[-10..+10], Z[-22..-2]
	k.call("bx", "lw.stone", Vector3(-5.01, -0.25, -12.0), Vector3( 9.98, 0.50, 20.0), true)
	k.call("bx", "lw.stone", Vector3( 4.99, -0.25, -12.0), Vector3(10.02, 0.50, 20.0), true)
	# timetable_back_passage X[-10..+10], Z[-26..-22]
	k.call("bx", "lw.basalt.d", Vector3(-5.01, -0.25, -24.0), Vector3( 9.98, 0.50, 4.0), true)
	k.call("bx", "lw.basalt.d", Vector3( 4.99, -0.25, -24.0), Vector3(10.02, 0.50, 4.0), true)
	# Solid bedrock poché beneath Zone IV (y = -13.21 .. -0.52 m, split at BOTH x = -0.02 AND z = -10.52 -> solid in 19 & 20!)
	k.call("bx", "lw.poche", Vector3(-5.01, -6.86, -18.26), Vector3( 9.98, 12.68, 15.48), false)
	k.call("bx", "lw.poche", Vector3( 4.99, -6.86, -18.26), Vector3(10.02, 12.68, 15.48), false)
	k.call("bx", "lw.poche", Vector3(-5.01, -6.86,  -4.26), Vector3( 9.98, 12.68, 12.52), false)
	k.call("bx", "lw.poche", Vector3( 4.99, -6.86,  -4.26), Vector3(10.02, 12.68, 12.52), false)

	# Continuous ceremonial Xanadui woven runner carpet guiding procession straight from Narthex up to Timetable Dais!
	k.call("bx", "lw.basalt.d", Vector3(0.0, 0.008, -9.8), Vector3(2.26, 0.016, 16.0), false)
	k.call("bx", "lw.gilt",     Vector3(0.0, 0.014, -9.8), Vector3(2.04, 0.012, 15.8), false)
	k.call("bx", "lw.rug.teal", Vector3(0.0, 0.020, -9.8), Vector3(1.80, 0.012, 15.6), false)

	# ---- 2. POTALA SOUTH FRONT FACADE (z = +2.0, X[-10..+10], h = 10.8 m!)
	# Compressed 2.60 m portal into Narthex -> 4.15x compress-and-release into the 10.8 m Count-Wall Temple!
	k.call("wall", "lw.whitewash", Vector3(-10.0, 0.0, 2.0), Vector3(10.0, 0.0, 2.0), 10.8, 0.72, [
		{"u": 10.0, "w": 3.8, "y": -0.02, "h": 2.62, "orders": 1, "head": "point"},
	])
	# Section-cut poché plug inside z=+2.0 wall behind x = -0.02!
	k.call("bx", "lw.poche", Vector3(-0.14, 6.72, 2.0), Vector3(0.24, 8.06, 0.56), false)
	Parts.cusped_portal(k, Vector3(0.0, 0.0, 2.0), 3.8, 2.62, 0.72, true)
	# Iconic Band 1 Potala Exterior Parapet Band (#6e4876), Cholet Frieze & 3 Glowing Moonglass Clerestory Windows!
	k.call("bx", "lw.purple", Vector3(-5.01, 10.20, 2.54), Vector3( 9.98, 1.35, 0.30), false)
	k.call("bx", "lw.purple", Vector3( 4.99, 10.20, 2.54), Vector3(10.02, 1.35, 0.30), false)
	k.call("bx", "lw.gilt",   Vector3(-5.01, 10.94, 2.58), Vector3(10.04, 0.14, 0.34), false)
	k.call("bx", "lw.gilt",   Vector3( 4.99, 10.94, 2.58), Vector3(10.06, 0.14, 0.34), false)
	Parts.cholet_frieze(k, Vector3(-9.5, 0.0, 2.40), Vector3(9.5, 0.0, 2.40), 4.65, Vector3(0, 0, 1))
	# Exterior battered corner buttresses (authentic beta ~ 0.07 rad stepped Potala slope!)
	for bx_f: float in [-9.65, 9.65]:
		k.call("bx", "lw.whitewash", Vector3(bx_f, 1.80, 2.62), Vector3(1.10, 3.60, 0.48), true)
		k.call("bx", "lw.whitewash", Vector3(bx_f, 5.40, 2.56), Vector3(0.94, 3.60, 0.36), false)
		k.call("bx", "lw.whitewash", Vector3(bx_f, 8.80, 2.50), Vector3(0.80, 3.20, 0.24), false)

	var temple_glass_mat := StandardMaterial3D.new()
	temple_glass_mat.albedo_color = Color(0.86, 0.90, 0.98)
	temple_glass_mat.roughness = 0.20
	temple_glass_mat.emission_enabled = true
	temple_glass_mat.emission = Color(0.88, 0.92, 1.00)
	temple_glass_mat.emission_energy_multiplier = 1.05
	# Three grand trapezoid moonglass windows illuminating Upper Visitor Balcony & Nave! (Object Met Three Times #2!)
	for wx: float in [-6.2, 0.0, 6.2]:
		Parts.trapezoid_moonglass_window(k, z, Vector3(wx, 7.65, 2.40), 2.50, 2.70, true, lmask, temple_glass_mat)
		Parts.trapezoid_moonglass_window(k, z, Vector3(wx, 7.65, 1.60), 2.50, 2.70, true, lmask, temple_glass_mat)

	# Compressed Narthex-to-Nave divider wall (z = -2.0, y = 0.0..4.6 m, wide 4.8 m cusped opening -> 4.15x release!)
	k.call("wall", "lw.whitewash", Vector3(-10.0, 0.0, -2.0), Vector3(10.0, 0.0, -2.0), 4.6, 0.60, [
		{"u": 10.0, "w": 4.8, "y": -0.02, "h": 3.62, "orders": 1, "head": "point"},
	])
	Parts.cusped_portal(k, Vector3(0.0, 0.0, -2.0), 4.8, 3.62, 0.60, true)

	# ---- 3. SIDE PERIMETER WALLS (x = -10.0 & x = +10.0, h = 10.8 m) + THICKENED STRUCTURAL POCHÉ FOR SECTION 20!
	# West Wall (x = -10.0, Z[-22..+2]): Doorways at z = -19.5 (Mirror Hall) & z = +0.4, y = +5.2 (Visitor Balcony)
	k.call("wall", "lw.whitewash", Vector3(-10.0, 0.0, -22.0), Vector3(-10.0, 0.0, 2.0), 10.8, 0.72, [
		{"u": 2.5,  "w": 2.8, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
		{"u": 22.4, "w": 2.2, "y":  5.18, "h": 3.05, "orders": 1, "head": "flat"},
	])
	# Solid load-bearing poché core inside West wall (split at z = -10.52 -> solid masonry thickness in Section 20!)
	k.call("bx", "lw.poche", Vector3(-10.0, 5.40, -14.16), Vector3(0.56, 10.76, 7.28), false)
	k.call("bx", "lw.poche", Vector3(-10.0, 5.40,  -6.46), Vector3(0.56, 10.76, 8.12), false)
	Parts.cusped_portal(k, Vector3(-10.0, 0.0, -19.5), 2.8, 3.22, 0.72, false)
	# Dark carved walnut reveal lining Mirror Hall portal so zero pale sliver peeks inside arch in Shot 09!
	k.call("bx", "lw.walnut", Vector3(-10.0, 3.22, -19.5), Vector3(0.84, 0.14, 2.84), false)
	# East Wall (x = +10.0, Z[-22..+2]): Doorways at z = -4.5 (Tea Hall) & z = -13.0 (Oidong Register)
	k.call("wall", "lw.whitewash", Vector3(10.0, 0.0, -22.0), Vector3(10.0, 0.0, 2.0), 10.8, 0.72, [
		{"u": 17.5, "w": 3.0, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
		{"u":  9.0, "w": 2.8, "y": -0.02, "h": 3.50, "orders": 1, "head": "point"},
	])
	# Solid load-bearing poché core inside East wall between doorways (split at z = -10.52 -> crisp thickness in Section 20!)
	k.call("bx", "lw.poche", Vector3(10.0, 5.40, -10.96), Vector3(0.56, 10.76, 0.88), false)
	k.call("bx", "lw.poche", Vector3(10.0, 5.40,  -8.46), Vector3(0.56, 10.76, 4.12), false)
	Parts.cusped_portal(k, Vector3(10.0, 0.0, -4.5), 3.0, 3.42, 0.72, false)
	Parts.cusped_portal(k, Vector3(10.0, 0.0, -13.0), 2.8, 3.50, 0.72, false)
	# Smooth 3-riser celadon-inlaid stone threshold steps from Count-Wall Nave (0.0) up flush to Register Hall (+0.40 m at x=10.0)!
	k.call("stair_flight", "lw.stone", Vector3(8.5, 0.00, -13.0), Vector3(10.02, 0.40, -13.0), 2.6, 3)

	# North Sanctuary Wall (z = -22.0, X[-10..+10], h = 10.8 m) in rich carved tuff lw.cliff (ZERO pitch-black void!)
	k.call("wall", "lw.cliff", Vector3(-10.0, 0.0, -22.0), Vector3(10.0, 0.0, -22.0), 10.8, 0.74, [
		{"u": 3.8,  "w": 2.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
		{"u": 16.2, "w": 2.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("bx", "lw.poche", Vector3(-0.14, 5.40, -22.0), Vector3(0.24, 10.76, 0.56), false)

	# ---- 4. SKY-OPEN SPLAYED CLERESTORY LIGHTWELL & GILDED TIBETAN ROOF LANTERN PAVILION!
	# Opening: X[-2.6..+2.6], Z[-12.8..-6.8] -> Slices cleanly through BOTH Section 19 (x=0) & Section 20 (z=-10.5)!
	# Surrounding roof deck slabs (y = 10.80..11.24, split cleanly at x = -0.02 and z = -10.52, dressed in warm stone pavers + purple coping!)
	k.call("bx", "lw.walnut",  Vector3(-6.40, 10.94,  -4.16), Vector3(7.60, 0.30, 12.72), true)
	k.call("bx", "lw.walnut",  Vector3(-6.40, 10.94, -16.36), Vector3(7.60, 0.30, 11.68), true)
	k.call("bx", "lw.stone.d", Vector3(-6.40, 11.24,  -4.16), Vector3(7.40, 0.30, 12.52), false)
	k.call("bx", "lw.stone.d", Vector3(-6.40, 11.24, -12.36), Vector3(7.40, 0.30,  3.68), false)
	k.call("bx", "lw.poche",   Vector3(-6.40, 11.08,  -4.19), Vector3(7.20, 0.24, 12.44), false)
	k.call("bx", "lw.poche",   Vector3(-6.40, 11.08, -16.37), Vector3(7.20, 0.24, 11.62), false)
	k.call("bx", "lw.walnut",  Vector3( 6.40, 10.94,  -4.16), Vector3(7.60, 0.30, 12.72), true)
	k.call("bx", "lw.walnut",  Vector3( 6.40, 10.94, -16.36), Vector3(7.60, 0.30, 11.68), true)
	k.call("bx", "lw.stone.d", Vector3( 6.40, 11.24,  -4.16), Vector3(7.40, 0.30, 12.52), false)
	k.call("bx", "lw.stone.d", Vector3( 6.40, 11.24, -12.36), Vector3(7.40, 0.30,  3.68), false)
	k.call("bx", "lw.poche",   Vector3( 6.40, 11.08,  -4.19), Vector3(7.20, 0.24, 12.44), false)
	k.call("bx", "lw.poche",   Vector3( 6.40, 11.08, -16.37), Vector3(7.20, 0.24, 11.62), false)
	# Perimeter alecap-purple parapet coping edging the stone roof terrace (kills flat purple roof plane in Shot 17!)
	k.call("bx", "lw.purple", Vector3( 9.96, 11.50, -4.20), Vector3(0.42, 0.38, 12.70), false)
	k.call("bx", "lw.purple", Vector3(-9.96, 11.50, -4.20), Vector3(0.42, 0.38, 12.70), false)
	# South central roof bay X[-2.56..+2.56], Z[-6.8..+2.2]
	k.call("bx", "lw.walnut",  Vector3(-1.29, 10.94, -2.30), Vector3(2.54, 0.30, 9.00), true)
	k.call("bx", "lw.walnut",  Vector3( 1.27, 10.94, -2.30), Vector3(2.58, 0.30, 9.00), true)
	k.call("bx", "lw.stone.d", Vector3(-1.29, 11.24, -2.30), Vector3(2.54, 0.30, 9.00), false)
	k.call("bx", "lw.stone.d", Vector3( 1.27, 11.24, -2.30), Vector3(2.58, 0.30, 9.00), false)
	k.call("bx", "lw.poche",   Vector3(-1.28, 11.08, -2.30), Vector3(2.44, 0.24, 8.92), false)
	k.call("bx", "lw.poche",   Vector3( 1.22, 11.08, -2.30), Vector3(2.56, 0.24, 8.92), false)
	# North central roof bay X[-2.56..+2.56], Z[-22.2..-12.8]
	k.call("bx", "lw.cliff.d", Vector3(-1.29, 10.94, -17.50), Vector3(2.54, 0.30, 9.40), true)
	k.call("bx", "lw.cliff.d", Vector3( 1.27, 10.94, -17.50), Vector3(2.58, 0.30, 9.40), true)
	k.call("bx", "lw.poche",   Vector3(-1.28, 11.08, -17.50), Vector3(2.44, 0.24, 9.32), false)
	k.call("bx", "lw.poche",   Vector3( 1.22, 11.08, -17.50), Vector3(2.56, 0.24, 9.32), false)

	# Clean dressed-stone & purple north roof coping at z = -21.85 meeting band2_cliff_brow parapet cleanly (ZERO buried overhang in Section 19!)
	k.call("bx", "lw.purple", Vector3(-5.01, 11.46, -21.82), Vector3( 9.98, 0.36, 0.36), false)
	k.call("bx", "lw.purple", Vector3( 4.99, 11.46, -21.82), Vector3(10.02, 0.36, 0.36), false)
	# Carved red-cedar & gilt transverse ceiling coffer joists with 100% continuous load-bearing paths (ZERO mid-air beam ends in Shots 06 & 07!):
	# - Flanking the skylight opening (z = -6.8, -8.8, -11.0): bear cleanly from side walls (x = ±9.68) squarely INTO the continuous N-S skylight girders (x = ±2.68)!
	for jz_sk: float in [-6.8, -8.8, -11.0]:
		for jx_s: float in [-6.18, 6.18]:
			k.call("bx", "lw.cedar", Vector3(jx_s, 10.62, jz_sk), Vector3(7.00, 0.28, 0.26), false)
			k.call("bx", "lw.gilt",  Vector3(jx_s, 10.46, jz_sk), Vector3(7.00, 0.05, 0.30), false)
	# - Clear of the skylight opening (z = -3.4, -15.6, -20.0): span CONTINUOUSLY wall-to-wall (x = -9.68..+9.68, split cleanly at x = -0.02 for Section 19!)
	for jz_full: float in [-3.4, -15.6, -20.0]:
		k.call("bx", "lw.cedar", Vector3(-4.85, 10.62, jz_full), Vector3(9.66, 0.28, 0.26), false)
		k.call("bx", "lw.cedar", Vector3( 4.83, 10.62, jz_full), Vector3(9.70, 0.28, 0.26), false)
		k.call("bx", "lw.gilt",  Vector3(-4.85, 10.46, jz_full), Vector3(9.66, 0.05, 0.30), false)
		k.call("bx", "lw.gilt",  Vector3( 4.83, 10.46, jz_full), Vector3(9.70, 0.05, 0.30), false)

	# Splayed Coffered Lightwell Ring & Gilded Tibetan Clerestory Roof Lantern Pavilion (y = 10.68..14.6 m, visible in 01/04/06/19/20!)
	k.call("bx", "lw.carv.w", Vector3(-2.56, 11.04,  -8.68), Vector3(0.24, 0.72, 3.76), false)
	k.call("bx", "lw.carv.w", Vector3(-2.56, 11.04, -11.68), Vector3(0.24, 0.72, 2.24), false)
	k.call("bx", "lw.carv.w", Vector3( 2.56, 11.04,  -8.68), Vector3(0.24, 0.72, 3.76), false)
	k.call("bx", "lw.carv.w", Vector3( 2.56, 11.04, -11.68), Vector3(0.24, 0.72, 2.24), false)
	k.call("bx", "lw.carv.w", Vector3(-1.32, 11.04,  -6.84), Vector3(2.56, 0.72, 0.24), false)
	k.call("bx", "lw.carv.w", Vector3( 1.28, 11.04,  -6.84), Vector3(2.64, 0.72, 0.24), false)
	k.call("bx", "lw.carv.w", Vector3(-1.32, 11.04, -12.76), Vector3(2.56, 0.72, 0.24), false)
	k.call("bx", "lw.carv.w", Vector3( 1.28, 11.04, -12.76), Vector3(2.64, 0.72, 0.24), false)
	# Four whitewashed Potala corner piers + carved cedar intermediate mullions supporting the golden roof lantern!
	for lx_p: float in [-2.68, 2.68]:
		for lz_p: float in [-6.72, -12.88]:
			k.call("bx", "lw.whitewash", Vector3(lx_p, 12.42, lz_p), Vector3(0.56, 2.48, 0.56), true)
			k.call("bx", "lw.gilt",      Vector3(lx_p, 13.52, lz_p), Vector3(0.64, 0.14, 0.64), false)
	for lz_m: float in [-8.75, -10.85]:
		k.call("bx", "lw.cedar", Vector3(-2.68, 12.42, lz_m), Vector3(0.22, 2.20, 0.22), false)
		k.call("bx", "lw.cedar", Vector3( 2.68, 12.42, lz_m), Vector3(0.22, 2.20, 0.22), false)
	for lx_m: float in [-0.90, 0.90]:
		k.call("bx", "lw.cedar", Vector3(lx_m, 12.42,  -6.72), Vector3(0.22, 2.20, 0.22), false)
		k.call("bx", "lw.cedar", Vector3(lx_m, 12.42, -12.88), Vector3(0.22, 2.20, 0.22), false)
	# Glowing translucent sliced-moonglass clerestory lantern panes on all 4 vertical walls (seals LookAudit 100%!)
	var cl_w := MeshInstance3D.new(); var cl_wm := BoxMesh.new(); cl_wm.size = Vector3(0.10, 2.08, 5.72)
	cl_w.mesh = cl_wm; cl_w.position = Vector3(-2.68, 12.42, -9.80); cl_w.material_override = temple_glass_mat; cl_w.layers = lmask; cl_w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; z.add_child(cl_w)
	var cl_e := MeshInstance3D.new(); cl_e.mesh = cl_wm; cl_e.position = Vector3(2.68, 12.42, -9.80); cl_e.material_override = temple_glass_mat; cl_e.layers = lmask; cl_e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; z.add_child(cl_e)
	var cl_snm := BoxMesh.new(); cl_snm.size = Vector3(4.92, 2.08, 0.10)
	var cl_s := MeshInstance3D.new(); cl_s.mesh = cl_snm; cl_s.position = Vector3(0.0, 12.42,  -6.72); cl_s.material_override = temple_glass_mat; cl_s.layers = lmask; cl_s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; z.add_child(cl_s)
	var cl_n := MeshInstance3D.new(); cl_n.mesh = cl_snm; cl_n.position = Vector3(0.0, 12.42, -12.88); cl_n.material_override = temple_glass_mat; cl_n.layers = lmask; cl_n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; z.add_child(cl_n)
	# Overhanging Gilded Tibetan Pagoda Lantern Canopy (split at x = -0.02 so Section 19 cuts cleanly through!)
	k.call("bx", "lw.walnut", Vector3(-1.76, 13.72, -9.80), Vector3(3.48, 0.24, 7.20), true)
	k.call("bx", "lw.walnut", Vector3( 1.74, 13.72, -9.80), Vector3(3.52, 0.24, 7.20), true)
	k.call("bx", "lw.purple", Vector3(-1.86, 14.00, -9.80), Vector3(3.68, 0.32, 7.45), false)
	k.call("bx", "lw.purple", Vector3( 1.84, 14.00, -9.80), Vector3(3.72, 0.32, 7.45), false)
	k.call("bx", "lw.gilt",   Vector3(-1.96, 14.24, -9.80), Vector3(3.88, 0.16, 7.75), false)
	k.call("bx", "lw.gilt",   Vector3( 1.94, 14.24, -9.80), Vector3(3.92, 0.16, 7.75), false)
	k.call("bx", "lw.gilt",   Vector3(-1.16, 14.48, -9.80), Vector3(2.28, 0.30, 5.10), false)
	k.call("bx", "lw.gilt",   Vector3( 1.14, 14.48, -9.80), Vector3(2.32, 0.30, 5.10), false)
	k.call("cyl", "lw.gilt",  Vector3(-0.02, 14.96, -9.80), 0.16, 0.72, 10, false)

	# TRUE CITADEL LOAD-BEARING CEILING STRUCTURE:
	# 1. Four FULL-HEIGHT floor-to-ceiling dressed-stone structural piers framing the Count Wall & East bays (z = -4.95 & -18.05)!
	for fz_p: float in [-4.95, -18.05]:
		for fx_p: float in [-9.32, 9.32]:
			k.call("bx", "lw.stone.d", Vector3(fx_p, 0.35, fz_p), Vector3(0.86, 0.70, 0.80), true)
			k.call("bx", "lw.stone.d", Vector3(fx_p, 5.40, fz_p), Vector3(0.70, 10.76, 0.66), true)
			k.call("bx", "lw.gilt",    Vector3(fx_p, 6.72, fz_p), Vector3(0.80, 0.14, 0.76), false)
			k.call("bx", "lw.stone.d", Vector3(fx_p, 10.12, fz_p), Vector3(0.84, 0.36, 0.80), false)
	# 2. Primary full wall-to-wall load-bearing trusses seated DIRECTLY atop the floor-to-ceiling piers at z = -4.95 & z = -18.05!
	#    (ZERO floating corbel stubs on drywall, ZERO piers resting on Count Wall wood frame!)
	Parts.corbel_beam(k, Vector3(-9.32, 0.0,  -4.95), Vector3(9.32, 0.0,  -4.95), 10.80, 0.50, 0.52, "lw.cedar",  "lw.stone.d", "lw.gilt")
	Parts.corbel_beam(k, Vector3(-9.32, 0.0, -18.05), Vector3(9.32, 0.0, -18.05), 10.80, 0.54, 0.56, "lw.walnut", "lw.stone.d", "lw.gilt")
	# 3. Continuous dressed-stone entablature girder + carved cholet frieze + ORNATE TIBETAN MOONGLASS-LATTICE CLERESTORY SCREENS above Count Wall (fixes flat dark boards in Shots 06-08!)
	k.call("bx", "lw.stone.d", Vector3(-9.38, 7.06, -11.50), Vector3(0.56, 0.56, 13.60), false)
	k.call("bx", "lw.gilt",    Vector3(-9.34, 7.38, -11.50), Vector3(0.62, 0.08, 13.64), false)
	Parts.cholet_frieze(k, Vector3(-9.56, 0.0, -17.8), Vector3(-9.56, 0.0, -5.2), 7.82, Vector3(1, 0, 0))
	for uz_c: float in [-15.6, -11.5, -7.4]:
		k.call("bx", "lw.carv.w",     Vector3(-9.58, 9.02, uz_c), Vector3(0.14, 1.56, 3.20), false)
		k.call("bx", "lw.walnut",     Vector3(-9.54, 9.02, uz_c), Vector3(0.10, 1.24, 2.86), false)
		# Warm translucent moonglass lattice backing + carved cedar & gilt Tibetan geometric screen mullions!
		k.call("bx", "lw.moonglass.w",Vector3(-9.49, 9.02, uz_c), Vector3(0.03, 1.12, 2.72), false)
		k.call("bx", "lw.cedar",      Vector3(-9.46, 9.02, uz_c), Vector3(0.06, 0.08, 2.78), false)
		for mz_c: float in [-0.90, 0.0, 0.90]:
			k.call("bx", "lw.cedar",  Vector3(-9.46, 9.02, uz_c + mz_c), Vector3(0.06, 1.18, 0.08), false)
			k.call("bx", "lw.gilt",   Vector3(-9.43, 9.02, uz_c + mz_c), Vector3(0.04, 0.24, 0.24), false)
		k.call("bx", "lw.gilt",       Vector3(-9.52, 9.84, uz_c), Vector3(0.16, 0.07, 3.30), false)
	# Dressed stone-and-walnut dado wainscot, crimson-gilt vertical temple banner, sconce & framed plaque on flanking West & South plaster bays!
	k.call("bx", "lw.stone.d", Vector3(-9.58, 0.62, -3.40), Vector3(0.16, 1.24, 2.80), false)
	k.call("bx", "lw.walnut",  Vector3(-9.54, 1.28, -3.40), Vector3(0.22, 0.10, 2.86), false)
	k.call("bx", "lw.gilt",    Vector3(-9.52, 1.34, -3.40), Vector3(0.20, 0.03, 2.86), false)
	k.call("bx", "lw.walnut",  Vector3(-9.50, 6.45, -3.40), Vector3(0.24, 0.12, 1.34), false)
	k.call("bx", "lw.gilt",    Vector3(-9.42, 6.45, -3.40), Vector3(0.09, 0.09, 1.44), false)
	k.call("bx", "lw.rug",     Vector3(-9.48, 4.78, -3.40), Vector3(0.06, 3.20, 1.10), false)
	k.call("bx", "lw.gilt",    Vector3(-9.44, 3.16, -3.40), Vector3(0.08, 0.08, 1.16), false)
	Parts.caged_lantern(z, Vector3(-9.30, 2.55, -3.40), lmask, "lw.lamp.amber", Vector3(-1, 0, 0))
	# Foreground-left pilgrim ledger bench & brass votive pedestal along South-West perimeter (refines Shot 06 daylight floor without impeding crowd!)
	k.call("bx", "lw.stone.d", Vector3(-5.80, 0.24, -3.05), Vector3(2.20, 0.44, 0.68), true)
	k.call("bx", "lw.rug",     Vector3(-5.80, 0.50, -3.05), Vector3(2.04, 0.09, 0.56), false)
	k.call("bx", "lw.stone.d", Vector3(-4.25, 0.14, -3.05), Vector3(0.46, 0.28, 0.46), true)
	k.call("cyl","lw.brass",   Vector3(-4.25, 0.46, -3.05), 0.14, 0.36, 10, false)
	k.call("cyl","lw.parch",   Vector3(-4.25, 0.72, -3.05), 0.055, 0.22, 8, false)
	# North-West flanking bay above Glassworks archway (z = -19.8, y = 5.8): framed enamel plaque + stone corbel shelf matching North sanctuary wall!
	k.call("bx", "lw.stone.d", Vector3(-9.56, 4.25, -19.80), Vector3(0.22, 0.18, 2.60), false)
	k.call("bx", "lw.carv.w",  Vector3(-9.58, 6.05, -19.80), Vector3(0.14, 2.60, 1.96), false)
	Parts.enamel_quad(z, Parts.glazier_enamel_mat("assay"), 1.48, 2.02, Vector3(-9.48, 6.05, -19.80), Vector3(0.0, PI * 0.5, 0.0), lmask, (z.get("mats") as RefCounted).call("mat", "lw.gilt") as Material)
	Parts.caged_lantern(z, Vector3(-9.28, 4.60, -19.80), lmask, "lw.lamp.amber", Vector3(-1, 0, 0))
	# Lower South nave wall carved stone & walnut dado wainscot flanking entry arch!
	for sx_dw: float in [-5.85, 5.85]:
		k.call("bx", "lw.stone.d", Vector3(sx_dw, 0.62, -2.32), Vector3(6.40, 1.24, 0.16), false)
		k.call("bx", "lw.walnut",  Vector3(sx_dw, 1.28, -2.36), Vector3(6.46, 0.10, 0.22), false)
	# 4. TRUE CITADEL PILASTER-ALIGNED CEILING GRID (fixes P0 #1 & Major P1 #1 in Shots 06/07/08/18/20!):
	# - TWO GRAND FULL-SPAN PRIMARY N-S NAVE GIRDERS at x = ±4.50 bearing DEAD-CENTER atop the two tall cyan-inlaid North pilasters (x = ±4.50, z = -21.56) and running all the way to South wall (z = +1.64)!
	for gx_p: float in [-4.50, 4.50]:
		k.call("bx", "lw.walnut",  Vector3(gx_p, 10.45, -9.96), Vector3(0.46, 0.64, 23.24), false)
		k.call("bx", "lw.gilt",    Vector3(gx_p, 10.115,-9.96), Vector3(0.52, 0.05, 23.24), false)
		# Matching full-height dressed-stone pilaster capital & corbel collar on South nave wall (z = +1.62) mirroring the North pilasters!
		k.call("bx", "lw.stone.d", Vector3(gx_p,  7.72,  1.56), Vector3(0.68, 5.10, 0.48), false)
		k.call("bx", "lw.gilt",    Vector3(gx_p,  9.85,  1.52), Vector3(0.78, 0.14, 0.56), false)
		k.call("bx", "lw.stone.d", Vector3(gx_p, 10.00,  1.48), Vector3(0.72, 0.18, 0.64), false)
		k.call("bx", "lw.stone.d", Vector3(gx_p, 10.00, -21.48), Vector3(0.78, 0.18, 0.68), false)
	# - TWO SKYLIGHT TRIMMER BEAMS at x = ±2.68 mortised STRICTLY BETWEEN the primary E-W trusses (z = -4.95 and z = -18.05 -> ZERO cantilevered stubs or floating corbel blocks!)
	for lx_b: float in [-2.68, 2.68]:
		k.call("bx", "lw.walnut", Vector3(lx_b, 10.52, -11.50), Vector3(0.38, 0.50, 13.10), false)
		k.call("bx", "lw.gilt",   Vector3(lx_b, 10.25, -11.50), Vector3(0.44, 0.05, 13.10), false)
	# - Clean flush E-W skylight trimmer joist at z = -13.10 bearing across BOTH primary girders (x = ±4.50) & side walls (ZERO awkward corbel stub wedged between clerestory windows!)
	k.call("bx", "lw.cedar", Vector3(-4.85, 10.62, -13.10), Vector3(9.66, 0.28, 0.28), false)
	k.call("bx", "lw.cedar", Vector3( 4.83, 10.62, -13.10), Vector3(9.70, 0.28, 0.28), false)
	k.call("bx", "lw.gilt",  Vector3(-4.85, 10.46, -13.10), Vector3(9.66, 0.05, 0.32), false)
	k.call("bx", "lw.gilt",  Vector3( 4.83, 10.46, -13.10), Vector3(9.70, 0.05, 0.32), false)

	# ---- 5. THE MONUMENTAL INDIGO-RULED WHITE COUNT WALL (West Wall x = -9.54, Z[-17.6..-5.4], Y[0.4..6.4 m]!)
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
	var cw_frame_n := Node3D.new(); cw_frame_n.name = "CountWallFrameNode"; z.add_child(cw_frame_n)
	var m_carv: Material = mats_ref.call("mat", "lw.carv.w") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_wal: Material = mats_ref.call("mat", "lw.walnut") as Material
	var m_blu: Material = mats_ref.call("mat", "lw.order.blue") as Material
	Parts._add_m(cw_frame_n, Parts._bm(0.24, 0.24, 12.60), m_carv, Vector3(-9.46, 6.48, -11.50), Vector3.ZERO, lmask, false)
	Parts._add_m(cw_frame_n, Parts._bm(0.28, 0.08, 12.74), m_gilt, Vector3(-9.44, 6.64, -11.50), Vector3.ZERO, lmask, false)
	Parts._add_m(cw_frame_n, Parts._bm(0.24, 0.22, 12.60), m_carv, Vector3(-9.46, 0.32, -11.50), Vector3.ZERO, lmask, false)
	for cz_e: float in [-17.72, -5.28]:
		Parts._add_m(cw_frame_n, Parts._bm(0.24, 6.28, 0.24), m_carv, Vector3(-9.46, 3.40, cz_e), Vector3.ZERO, lmask, false)
	# TWELVE CRISP HORIZONTAL INDIGO COUNTING LINES (2 cm proud of Count Wall face -> razor-sharp gauge!)
	for li in 12:
		var ly := 0.85 + float(li) * 0.46
		var is_major := (li % 3 == 0)
		k.call("bx", "lw.indigo", Vector3(-9.45, ly, -11.50), Vector3(0.03, 0.080 if is_major else 0.038, 11.96), false)
	# Five vertical gilt quorum section dividers along the Count Wall (pure geometric tallies — ZERO English!)
	for qz: float in [-15.5, -13.5, -11.5, -9.5, -7.5]:
		k.call("bx", "lw.gilt", Vector3(-9.45, 3.40, qz), Vector3(0.025, 5.76, 0.04), false)

	# ---- 6. THE EIGHT LOW BRONZE-HOODED WAX COUNT-LAMPS (x = -2.2) + LAMP-OIL SERVICE TRAYS & VOTER REED MATS!
	var lamp_zs := [-6.8, -8.1, -9.4, -10.7, -12.0, -13.3, -14.6, -15.9]
	var cl_rig := Parts.wax_count_lamp_row(k, z, -2.2, lamp_zs, 0.0, lmask)
	# Grounded brass oil ewers, spare beeswax candle trays & woven reed voter floor mats along the Count-Wall assembly floor (06/08!)
	for tz_oil: float in [-5.85, -16.85]:
		k.call("bx",  "lw.stone.d", Vector3(-2.2, 0.06, tz_oil), Vector3(0.56, 0.12, 0.56), false)
		k.call("cyl", "lw.brass",   Vector3(-2.12, 0.28, tz_oil), 0.10, 0.30, 10, false)
		k.call("cyl", "lw.parch",   Vector3(-2.34, 0.22, tz_oil + 0.10), 0.038, 0.20, 8, false)
		k.call("cyl", "lw.parch",   Vector3(-2.34, 0.22, tz_oil - 0.10), 0.038, 0.18, 8, false)
	for rm_z: float in [-7.6, -11.5, -15.4]:
		k.call("bx", "lw.reed", Vector3(-5.9, 0.012, rm_z), Vector3(4.2, 0.018, 2.8), false)
	# Brass quorum tally-bead bowls on carved walnut stands flanking the voter zone
	for qtz: float in [-5.8, -17.0]:
		k.call("cyl", "lw.walnut",  Vector3(-6.4, 0.26, qtz), 0.20, 0.52, 10, false)
		k.call("cyl", "lw.brass",   Vector3(-6.4, 0.56, qtz), 0.24, 0.10, 12, false)
		k.call("cyl", "lw.celadon", Vector3(-6.4, 0.62, qtz), 0.16, 0.05, 10, false)

	# ---- 7. NORTH AXIAL SANCTUARY DAIS: Timetable Shrine, Book Lectern, Candelabra & Fluted Hammered-Copper Butter-Lamp Chalices!
	k.call("bx", "lw.basalt.d", Vector3(0.0, 0.14, -19.8), Vector3(7.6, 0.28, 3.6), true)
	k.call("bx", "lw.gilt",     Vector3(0.0, 0.30, -19.8), Vector3(7.4, 0.04, 3.4), false)
	var tt_rig := Parts.setpiece_timetable_shrine(k, z, Vector3(0.0, 0.32, -20.6), lmask)
	var book_n := Parts.steward_book_lectern(k, z, Vector3(0.0, 0.32, -18.5), lmask)
	# Grounded Dais liturgical SCULPTED celadon amphora urns & fluted burnished-copper/brass candelabra holding slender ivory beeswax tapers (fixes R7 P2 #3 in 09!)
	for dx_d: float in [-2.65, 2.65]:
		Parts.sculpted_jar(k, Vector3(dx_d, 0.32, -20.15), 0.70, 0.24, "lw.celadon", "lw.gilt", false)
		k.call("cyl", "lw.stone.d", Vector3(dx_d, 0.44, -18.90), 0.32, 0.24, 8, false)
		k.call("cyl", "lw.copper",  Vector3(dx_d, 0.68, -18.90), 0.12, 0.30, 12, false)
		k.call("cyl", "lw.gilt",    Vector3(dx_d, 0.85, -18.90), 0.18, 0.06, 12, false)
		k.call("cyl", "lw.brass",   Vector3(dx_d, 0.92, -18.90), 0.27, 0.08, 14, false)
		k.call("cyl", "lw.iron",    Vector3(dx_d, 0.97, -18.90), 0.22, 0.02, 14, false)
		for tx_c: float in [-0.11, 0.0, 0.11]:
			var th_c := 0.32 if tx_c == 0.0 else 0.22
			k.call("cyl", "lw.parch",      Vector3(dx_d + tx_c, 0.98 + th_c * 0.5, -18.90), 0.028, th_c, 8, false)
			k.call("cyl", "lw.lamp.amber", Vector3(dx_d + tx_c, 1.00 + th_c,       -18.90), 0.016, 0.08, 6, false)
	# Twin sculpted fluted hammered-copper & burnished-brass Tibetan butter-lamp chalices flanking the Dais (ZERO black cylinder stems or pale-pink disks in Shot 09!)
	for brx: float in [-4.5, 4.5]:
		k.call("cyl", "lw.stone.d", Vector3(brx, 0.16, -18.2), 0.46, 0.32, 8, true)
		k.call("cyl", "lw.brass",   Vector3(brx, 0.36, -18.2), 0.32, 0.08, 12, false)
		k.call("cyl", "lw.copper",  Vector3(brx, 0.58, -18.2), 0.16, 0.38, 12, false)
		k.call("cyl", "lw.gilt",    Vector3(brx, 0.78, -18.2), 0.25, 0.08, 12, false)
		k.call("cyl", "lw.copper",  Vector3(brx, 0.88, -18.2), 0.20, 0.12, 12, false)
		k.call("cyl", "lw.brass",   Vector3(brx, 1.02, -18.2), 0.42, 0.20, 16, false)
		k.call("cyl", "lw.gilt",    Vector3(brx, 1.13, -18.2), 0.45, 0.04, 16, false)
		k.call("cyl", "lw.iron",    Vector3(brx, 1.145,-18.2), 0.36, 0.02, 16, false)
		# Clustered slender cream beeswax votive tapers & warm golden amber wick flames rising from dark hammered-iron ash basin!
		for wi_b in 5:
			var wa := float(wi_b) * TAU / 5.0 + 0.3
			var wr := 0.0 if wi_b == 0 else 0.17
			var ch_b := 0.24 if wi_b == 0 else (0.17 if wi_b % 2 == 0 else 0.14)
			k.call("cyl", "lw.brass",      Vector3(brx + cos(wa) * wr, 1.17, -18.2 + sin(wa) * wr), 0.042, 0.04, 8, false)
			k.call("cyl", "lw.parch",      Vector3(brx + cos(wa) * wr, 1.19 + ch_b * 0.5, -18.2 + sin(wa) * wr), 0.024, ch_b, 8, false)
			k.call("cyl", "lw.lamp.amber", Vector3(brx + cos(wa) * wr, 1.21 + ch_b,       -18.2 + sin(wa) * wr), 0.015, 0.075, 6, false)
	# ARCHITECTURAL ARTICULATION ON NORTH SANCTUARY WALL (z = -21.55): Pilasters, Carved Niches, Dressed Arch Surrounds & Sconces!
	for npx: float in [-4.5, 4.5]:
		k.call("bx", "lw.stone.d",   Vector3(npx, 5.40, -21.56), Vector3(0.72, 10.60, 0.56), false)
		k.call("bx", "lw.stone",     Vector3(npx, 0.65, -21.44), Vector3(0.86,  1.30, 0.68), false)
		k.call("bx", "lw.opal.seam", Vector3(npx, 5.40, -21.24), Vector3(0.18,  6.80, 0.08), false)
		k.call("bx", "lw.gilt",      Vector3(npx, 9.85, -21.50), Vector3(0.88,  0.14, 0.68), false)
	# Dress BOTH North Sanctuary Tunnel Arches (x = ±6.20, z = -22.0) with carved stone jambs, stepping thresholds & lit back-wall shrines (ZERO black void in 06/09!)
	for nax: float in [-6.20, 6.20]:
		Parts.cusped_portal(k, Vector3(nax, 0.0, -22.0), 2.4, 3.22, 0.74, true)
		# Continuous stone stepping runner + steel mine-way threshold guide bars leading straight through BOTH arches!
		k.call("bx", "lw.stone.d",    Vector3(nax, 0.012, -23.4), Vector3(1.90, 0.024, 4.20), false)
		k.call("bx", "lw.rail.steel", Vector3(nax - 0.62, 0.028, -23.4), Vector3(0.07, 0.020, 4.10), false)
		k.call("bx", "lw.rail.steel", Vector3(nax + 0.62, 0.028, -23.4), Vector3(0.07, 0.020, 4.10), false)
		# Carved stone back-passage pier & glowing emerald-green way-lamp wall sconce visible right through each arch!
		k.call("bx", "lw.stone.d",    Vector3(nax, 1.85, -25.56), Vector3(1.65, 3.70, 0.24), false)
		k.call("bx", "lw.stone",      Vector3(nax + (0.72 if nax > 0.0 else -0.72), 1.85, -25.44), Vector3(0.24, 3.60, 0.34), false)
		k.call("bx", "lw.gilt",       Vector3(nax, 3.45, -25.44), Vector3(1.78, 0.10, 0.28), false)
		Parts.enamel_quad(z, Parts.glazier_enamel_mat("timetable"), 0.88, 1.18, Vector3(nax, 1.85, -25.42), Vector3.ZERO, lmask, m_gilt)
		Parts.caged_lantern(z, Vector3(nax, 2.78, -25.10), lmask, "lw.lamp.green", Vector3(0, 0, -1))
	# Dress North-West & North-East rock flank bays above rear portals (x = ±7.6) with corbelled stone shelves, votive bowls & relief niches!
	for fx_n: float in [-7.6, 7.6]:
		k.call("bx", "lw.stone.d", Vector3(fx_n, 4.15, -21.58), Vector3(3.10, 0.18, 0.26), false)
		for cb_o: float in [-1.18, 0.0, 1.18]:
			k.call("bx", "lw.stone.d", Vector3(fx_n + cb_o, 3.92, -21.62), Vector3(0.24, 0.32, 0.22), false)
		for vb_o: float in [-1.05, 1.05]:
			k.call("cyl", "lw.brass",  Vector3(fx_n + vb_o, 4.32, -21.56), 0.14, 0.16, 10, false)
			k.call("cyl", "lw.gilt",   Vector3(fx_n + vb_o, 4.41, -21.56), 0.10, 0.04, 10, false)
		k.call("bx", "lw.carv.w",  Vector3(fx_n, 6.20, -21.56), Vector3(2.40, 3.30, 0.14), false)
		k.call("bx", "lw.gilt",    Vector3(fx_n, 7.90, -21.54), Vector3(2.56, 0.10, 0.18), false)
		Parts.enamel_quad(z, Parts.glazier_enamel_mat("treaty" if fx_n < 0 else "timetable"), 1.72, 2.35, Vector3(fx_n, 6.20, -21.46), Vector3.ZERO, lmask, m_gilt)
		Parts.caged_lantern(z, Vector3(fx_n, 4.55, -21.26), lmask, "lw.lamp.amber", Vector3(0, 0, -1))
	# Flanking Tungang crimson-and-gilt vertical temple banners mounted on carved projecting wooden brackets!
	for bnx: float in [-3.1, 3.1]:
		k.call("bx", "lw.walnut", Vector3(bnx - 0.36, 6.25, -21.42), Vector3(0.10, 0.14, 0.36), false)
		k.call("bx", "lw.walnut", Vector3(bnx + 0.36, 6.25, -21.42), Vector3(0.10, 0.14, 0.36), false)
		k.call("bx", "lw.gilt",   Vector3(bnx, 6.25, -21.26), Vector3(1.06, 0.10, 0.10), false)
		k.call("bx", "lw.rug",    Vector3(bnx, 4.80, -21.28), Vector3(0.84, 2.75, 0.06), false)
		k.call("bx", "lw.gilt",   Vector3(bnx, 3.42, -21.26), Vector3(0.88, 0.08, 0.08), false)
	# Stepped cholet frieze bridging East Potala-whitewash wall cleanly!
	Parts.cholet_frieze(k, Vector3(9.60, 0.0, -21.0), Vector3(9.60, 0.0, -2.6), 4.65, Vector3(-1, 0, 0))
	# RICH LIVED-IN SANCTUARY FLOOR CLUTTER: East carpets + Oidong Scribe Tally Desks + delegate benches + wax taper chests!
	k.call("bx", "lw.rug",      Vector3(5.6, 0.014, -8.8),  Vector3(4.8, 0.020, 5.6), false)
	k.call("bx", "lw.rug.teal", Vector3(5.6, 0.014, -16.8), Vector3(4.8, 0.020, 4.4), false)
	# Twin carved walnut Oidong Scribe Tally Desks on the red sanctuary carpet (eliminates bare carpet void in 06/07/08!)
	for sz_d: float in [-7.6, -10.4]:
		Parts.desk(k, Vector3(5.5, 0.0, sz_d), 2.10, 0.88, true)
		k.call("bx",  "lw.parch",      Vector3(5.45, 0.84, sz_d + 0.24), Vector3(0.46, 0.04, 0.56), false)
		k.call("bx",  "lw.order.blue", Vector3(5.55, 0.87, sz_d - 0.34), Vector3(0.32, 0.10, 0.42), false)
		k.call("cyl", "lw.celadon",    Vector3(5.28, 0.90, sz_d - 0.12), 0.09, 0.16, 10, false)
		k.call("cyl", "lw.brass",      Vector3(5.72, 0.94, sz_d + 0.65), 0.09, 0.20, 10, false)
		k.call("cyl", "lw.lamp.amber", Vector3(5.72, 1.09, sz_d + 0.65), 0.065, 0.14, 10, false)
		k.call("bx",  "lw.walnut",     Vector3(6.65, 0.24, sz_d), Vector3(0.54, 0.46, 1.10), true)
		k.call("bx",  "lw.rug.teal",   Vector3(6.65, 0.50, sz_d), Vector3(0.48, 0.07, 1.02), false)
	# Low woven reed floor mats, beeswax taper supply chest & SCULPTED celadon amphora urn in South-East foreground (06/07!)
	Parts.archival_chest(k, Vector3(3.4, 0.0, -4.6), "lw.oak", "lw.brass", z, lmask, 0.0)
	Parts.sculpted_jar(k, Vector3(4.5, 0.0, -4.5), 0.72, 0.24, "lw.celadon", "lw.gilt", true)
	# Signature Moonglass Crystal Prism Condenser Orrery on carved obsidian plinth (East Sanctuary Teal Carpet!)
	Parts.KMeshyProps.place(z, "meshy_lightwall_prism_orrery", Vector3(6.35, 0.024, -16.8), -PI * 0.5, 2.05, true, true, lmask)
	for bz_d: float in [-8.8, -16.8]:
		k.call("bx", "lw.stone.d", Vector3(8.72, 0.24, bz_d), Vector3(0.86, 0.48, 3.40), true)
		k.call("bx", "lw.cedar",   Vector3(8.72, 0.50, bz_d), Vector3(0.92, 0.08, 3.48), false)
	for bx_s: float in [-5.8, 5.8]:
		k.call("bx", "lw.stone.d", Vector3(bx_s, 0.24, -2.92), Vector3(3.20, 0.48, 0.82), true)
		k.call("bx", "lw.cedar",   Vector3(bx_s, 0.50, -2.92), Vector3(3.28, 0.08, 0.88), false)
	Parts.enamel_quad(z, Parts.glazier_enamel_mat("timetable"), 2.20, 1.45, Vector3(9.58, 2.65, -8.8), Vector3(0.0, -PI * 0.5, 0.0), lmask, m_gilt)

	# Glaziers' Prism-Vote Token & Offering Chest on East Sanctuary Rug (dedicated Node3D for blue [Alt] outline in Shot 18!)
	var chest_n := Node3D.new()
	chest_n.name = "TempleOfferingChest"
	chest_n.position = Vector3(3.8, 0.0, -15.6)
	chest_n.rotation.y = -0.35
	z.add_child(chest_n)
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
	# Textured tuff rock masonry walls (lw.cliff) so looking through North arches reveals lit carved tunnel stone, NEVER black void!
	k.call("wall", "lw.cliff", Vector3(-10.0, 0.0, -26.0), Vector3(10.0, 0.0, -26.0), 4.4, 0.65, [
		{"u": 16.0, "w": 2.6, "y": -0.02, "h": 3.05, "orders": 1, "head": "flat"},
	])
	k.call("wall", "lw.cliff", Vector3(-10.0, 0.0, -26.0), Vector3(-10.0, 0.0, -22.0), 4.4, 0.60, [])
	k.call("wall", "lw.cliff", Vector3( 10.0, 0.0, -26.0), Vector3( 10.0, 0.0, -22.0), 4.4, 0.60, [
		{"u": 2.8, "w": 1.5, "y": -0.02, "h": 3.00, "orders": 1, "head": "flat"},
	])
	# Solid stone corner pier sealing the junction of z=-22.0 wall (thickness 0.74 -> -22.37) & East passage doorway (LookAudit backs=0, 0 coplanar!)
	k.call("bx", "lw.stone.d", Vector3(9.96, 2.20, -22.24), Vector3(0.76, 4.40, 0.36), true)
	# Smooth 3-step stone transition up (+0.40 m) into pigment_mill_vault at x = +10.0, z = -23.2!
	k.call("stair_flight", "lw.stone", Vector3(8.5, 0.00, -23.2), Vector3(10.02, 0.40, -23.2), 1.46, 3)
	k.call("bx", "lw.poche", Vector3(-0.14, 2.20, -26.0), Vector3(0.24, 4.32, 0.50), false)
	# Solid rock ceiling at y = +4.40 m + dark poché edge cap sealing hairline seam in Section 19 (4 cm clear of slab split)!
	k.call("bx", "lw.cliff", Vector3(-5.025, 4.55, -24.0), Vector3( 9.95, 0.30, 4.4), true)
	k.call("bx", "lw.cliff", Vector3( 4.975, 4.55, -24.0), Vector3(10.05, 0.30, 4.4), true)
	k.call("bx", "lw.poche", Vector3(-0.13,  4.55, -24.0), Vector3( 0.24, 0.34, 4.44), false)
	Parts.lamp_code_lantern(z, Vector3(0.0, 3.65, -24.0), 4.38, "green")

	# ---- 9. DRAMATIC TWO-MODE CATHEDRAL LIGHTING (EXACTLY 5 LAMPS -> 26/32 TOTAL BUDGET!)
	# Low-angle Shadow-Vote spots (y=0.36 aimed upward to y=3.85!) project towering, unmistakable raised-hand shadows 45-55% up the Count Wall!
	var vote_spots: Array[SpotLight3D] = []
	for vz: float in [-9.6, -13.4]:
		var sp := SpotLight3D.new()
		sp.name = "CountWallShadowSpot_%.0f" % absf(vz)
		sp.position = Vector3(0.40, 0.36, vz)
		sp.look_at_from_position(sp.position, Vector3(-9.54, 3.85, vz), Vector3.UP)
		sp.light_color = Color(1.00, 0.65, 0.22)
		sp.light_energy = 10.6
		sp.spot_range = 19.5
		sp.spot_attenuation = 0.42
		sp.spot_angle = 38.0
		sp.spot_angle_attenuation = 1.15
		sp.shadow_enabled = true
		sp.shadow_bias = 0.02
		sp.shadow_normal_bias = 0.20
		sp.shadow_blur = 0.42
		sp.light_cull_mask = lmask | (1 << 19)
		sp.shadow_caster_mask = lmask | (1 << 19)
		z.add_child(sp)
		vote_spots.append(sp)

	# (B) DEDICATED CATHEDRAL DAYLIGHT SHAFT pouring straight down from the sky-open splayed golden roof lantern (Shot 06!)
	var daylight_spot := SpotLight3D.new()
	daylight_spot.name = "CountWallDaylightShaft"
	daylight_spot.position = Vector3(0.0, 12.6, -9.8)
	daylight_spot.look_at_from_position(daylight_spot.position, Vector3(-1.4, 0.0, -10.5), Vector3.FORWARD)
	daylight_spot.light_color = Color(0.95, 0.96, 1.00)
	daylight_spot.light_energy = 11.5
	daylight_spot.spot_range = 18.5
	daylight_spot.spot_attenuation = 0.50
	daylight_spot.spot_angle = 32.0
	daylight_spot.spot_angle_attenuation = 1.55
	daylight_spot.shadow_enabled = true
	daylight_spot.shadow_bias = 0.03
	daylight_spot.shadow_normal_bias = 0.25
	daylight_spot.light_cull_mask = lmask | (1 << 19)
	daylight_spot.shadow_caster_mask = lmask | (1 << 19)
	z.add_child(daylight_spot)

	# Subtle translucent Fresnel atmospheric daylight sun-shaft descending from skylight lantern (hidden during Shadow-Vote!)
	var day_beam := MeshInstance3D.new()
	day_beam.name = "DaylightSkylightBeam"
	var db_cm := CylinderMesh.new()
	db_cm.top_radius = 1.95; db_cm.bottom_radius = 3.25; db_cm.height = 9.8; db_cm.radial_segments = 20; db_cm.cap_top = false; db_cm.cap_bottom = false
	day_beam.mesh = db_cm
	day_beam.position = Vector3(-0.4, 6.2, -10.0)
	day_beam.rotation = Vector3(0.0, 0.0, 0.11)
	var db_sh := Shader.new()
	db_sh.code = "shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;\nuniform vec4 tint : source_color = vec4(0.92, 0.95, 1.0, 1.0);\nuniform float strength = 0.11;\nvoid fragment() {\n\tfloat facing = abs(dot(normalize(NORMAL), normalize(VIEW)));\n\tfloat core = pow(facing, 3.0);\n\tfloat along = smoothstep(0.0, 0.22, UV.y) * smoothstep(1.0, 0.25, UV.y);\n\tALBEDO = tint.rgb * core * along * strength;\n}\n"
	var db_mat := ShaderMaterial.new(); db_mat.shader = db_sh
	day_beam.material_override = db_mat; day_beam.layers = lmask; day_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(day_beam)

	# (C) Soft upper moonglass skylight ambient fill (subtle in daylight so cathedral contrast pops; 0.02 in Shadow-Vote!)
	var sky_l1: OmniLight3D = z.call("lamp", Vector3( 0.0, 8.6, -10.5), Color(0.84, 0.90, 1.00), 2.4, 26.0, false)
	# (D) Warm sanctuary accent washing the carved North Sanctuary Wall, Timetable Shrine & flank relief niches!
	var shrine_l: OmniLight3D = z.call("lamp", Vector3(0.0, 5.2, -17.6), Color(1.00, 0.72, 0.36), 6.2, 22.0, true)
	z.call("lights_too", sky_l1, ["wheel_walk_terrace"])
	z.call("lights_too", shrine_l, ["potch_vein_gallery"])

	z.set_meta("temple_rig", {
		"vote_spots": vote_spots,
		"daylight_spot": daylight_spot,
		"daylight_beam": day_beam,
		"sky_lights": [sky_l1],
		"shrine_light": shrine_l,
		"glass_mat": temple_glass_mat,
		"flames": cl_rig["flames"],
		"flame_mat": cl_rig["flame_mat"],
		"bell": tt_rig["bell"],
	})
	# Bind real 3D nodes for crisp multi-color [Alt] highlight outlines (perimeter Count-Wall frame -> zero dense internal line noise!)
	z.set_meta("hl_shapes", {
		"count_lamps_bank": cl_rig["lamps"],
		"timetable_shrine": [tt_rig["root"]],
		"the_book_lectern": [book_n],
		"count_wall_screen": [cw_frame_n],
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
