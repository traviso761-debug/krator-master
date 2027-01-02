extends RefCounted
## ZONE VIII: wadi_memorial_crypt — CRYPT OF THE FALLEN & RESONANT CHIME CISTERN (y = -3.4 m)!
## Separated from the +2.4 m Victory Dukhang & Trophy Reliquary by an EXACT 1.40 m solid basalt slab!
## Houses:
##   - RESONANT CHIME CISTERN dead-plumb (0.0000 m) beneath the Battlefield Oath-Stone (0.0, -22.0),
##     with pale submerged stone bed, shimmering monsoon rainwater & 8 cast-bronze resonant chimes!
##   - Fallen-Defenders' Ossuary Reliquary Wall (xanadu_court_reliquary_wall) with crimson vigil candles
##   - SECRET DEVISER ACOUSTIC-PLATE PROOF VAULT dead-plumb (-21.5, -22.0) beneath the Cracked
##     Rare Deviser Brass Acoustic Horn — pierced by the vertical Light-Chute (Cross-Zone Link #3!)
##     illuminating the Abbot's Sealed 800-Year Battle & Deviser Compact Chest!
##   - North-West Crypt Switchback Descent Stairwell (+2.40 -> -3.40 m, 38 risers @ 15.26 cm!)
## Split cleanly across BOTH x = 0.0 AND z = -22.0 for airtight orthographic section cuts!

const SkPlan := preload("res://sekrid_monastery/sk_plan.gd")
const Parts := preload("res://sekrid_monastery/sk_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Subterranean Dressed Flagstone Basalt Floor at y = -3.40 m & Seamless Bedrock Poché (-5.60..-3.91 m)!
	# Edge-to-edge quadrants across BOTH x = 0.0 AND z = -22.0!
	k.call("bx", "sk.basalt", Vector3( -7.0, -3.65, -16.0), Vector3(14.0, 0.50, 12.0), true)
	k.call("bx", "sk.basalt", Vector3(  7.0, -3.65, -16.0), Vector3(14.0, 0.50, 12.0), true)
	k.call("bx", "sk.basalt", Vector3( -7.0, -3.65, -30.0), Vector3(14.0, 0.50, 16.0), true)
	k.call("bx", "sk.basalt", Vector3(  7.0, -3.65, -30.0), Vector3(14.0, 0.50, 16.0), true)
	# Deviser Proof Vault floor (split at z = -22.0!) & NW Descent Stairwell floor
	k.call("bx", "sk.basalt", Vector3(-20.0, -3.65, -19.0), Vector3(12.0, 0.50,  6.0), true)
	k.call("bx", "sk.basalt", Vector3(-20.0, -3.65, -25.0), Vector3(12.0, 0.50,  6.0), true)
	k.call("bx", "sk.basalt", Vector3(-10.0, -3.65, -42.0), Vector3( 8.0, 0.50,  8.0), true)

	# Interior ReflectionProbe (balanced cool-stone & warm-amber subterranean fill preventing >3 m pitch-black ceiling flanks!)
	z.call("probe", Vector3(-6.0, -1.2, -24.0), Vector3(44.0, 5.2, 34.0), {
		"interior": true, "ambc": Color(0.28, 0.24, 0.21), "ambe": 0.34, "box": true,
	})

	# Continuous bedrock poché beneath Crypt & Proof Vault (seamless in Shots 19 & 20!)
	k.call("bx", "sk.poche", Vector3( -7.0, -4.85, -24.0), Vector3(14.0, 1.90, 28.4), false)
	k.call("bx", "sk.poche", Vector3(  7.0, -4.85, -24.0), Vector3(14.0, 1.90, 28.4), false)
	k.call("bx", "sk.poche", Vector3( -0.06,-4.85, -24.0), Vector3( 0.14, 1.90, 28.8), false)
	k.call("bx", "sk.poche", Vector3(-20.0, -4.85, -22.0), Vector3(12.0, 1.90, 12.4), false)
	k.call("bx", "sk.poche", Vector3( -6.0, -4.85, -21.98), Vector3(39.8, 1.90, 0.14), false)
	k.call("bx", "sk.poche", Vector3(-10.0, -4.85, -42.0), Vector3( 8.0, 1.90,  8.0), false)

	# ---- 2. Chime Cistern Crypt Perimeter Walls (h = 4.40 m -> top +1.00 m; owns z=-10.0!)
	# South wall (z = -10.0): grand 4.2 m archway linking cleanly to Rift-Watch Bearing Vault!
	k.call("wall", "sk.basalt", Vector3(-14.0, -3.4, -10.0), Vector3( 14.0, -3.4, -10.0), 4.4, 0.70, [
		{"u": 14.0, "w": 4.2, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	# West wall (x = -14.0): 3.2 m archway west into Secret Deviser Proof Vault at z = -22.0!
	k.call("wall", "sk.basalt", Vector3(-14.0, -3.4, -38.0), Vector3(-14.0, -3.4, -10.0), 4.4, 0.70, [
		{"u": 16.0, "w": 3.2, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	# East wall (x = +14.0): solid cyclopean basalt holding Fallen-Defenders' Ossuary Reliquary Wall!
	k.call("wall", "sk.basalt", Vector3( 14.0, -3.4, -38.0), Vector3( 14.0, -3.4, -10.0), 4.4, 0.70, [])
	# North wall (z = -38.0): doorway at x = -8.0 into NW Crypt Descent Stairwell!
	k.call("wall", "sk.basalt", Vector3(-14.0, -3.4, -38.0), Vector3( 14.0, -3.4, -38.0), 4.4, 0.70, [
		{"u": 6.0, "w": 2.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	# Section-cut poché plugs at x = -0.06 & z = -21.98!
	k.call("bx", "sk.poche", Vector3(-0.06,  0.40, -10.0), Vector3(0.14, 1.10, 0.48), false)
	k.call("bx", "sk.poche", Vector3(-0.06, -1.20, -38.0), Vector3(0.14, 4.30, 0.48), false)
	k.call("bx", "sk.poche", Vector3( 14.0, -1.20, -21.98), Vector3(0.48, 4.30, 0.14), false)

	# Coffered Dark-Timber & Carved Stone Crypt Ceiling at y = +0.84..+1.04 m (split at x = 0.0 & z = -22.0!)
	k.call("bx", "sk.teak", Vector3( -7.0, 0.94, -16.0), Vector3(14.4, 0.20, 12.2), true)
	k.call("bx", "sk.teak", Vector3(  7.0, 0.94, -16.0), Vector3(14.4, 0.20, 12.2), true)
	k.call("bx", "sk.teak", Vector3( -7.0, 0.94, -30.0), Vector3(14.4, 0.20, 16.4), true)
	k.call("bx", "sk.teak", Vector3(  7.0, 0.94, -30.0), Vector3(14.4, 0.20, 16.4), true)
	# Heavy dressed stone & carved cedar transverse/longitudinal vault ribs tying Chime Cistern piers cleanly to all 4 Crypt walls!
	for rz: float in [-32.0, -23.75, -20.25, -13.0]:
		k.call("bx", "sk.basalt", Vector3(-13.30, -1.20, rz), Vector3(0.84, 4.20, 0.88), true)
		k.call("bx", "sk.basalt", Vector3( 13.30, -1.20, rz), Vector3(0.84, 4.20, 0.88), true)
		k.call("bx", "sk.sand.d", Vector3(  0.00,  0.70, rz), Vector3(26.8, 0.36, 0.58), false)
		k.call("bx", "sk.cedar",  Vector3(  0.00,  0.46, rz), Vector3(26.4, 0.14, 0.44), false)
	for rx_c: float in [-1.75, 1.75]:
		k.call("bx", "sk.sand.d", Vector3(rx_c,  0.71, -24.0), Vector3(0.58, 0.34, 27.2), false)
		k.call("bx", "sk.cedar",  Vector3(rx_c,  0.44, -24.0), Vector3(0.44, 0.14, 26.8), false)

	# ---- 3. SECRET DEVISER ACOUSTIC-PLATE PROOF VAULT (X[-26..-14], Z[-28..-16], y=-3.4..+1.0 m!)
	k.call("wall", "sk.basalt", Vector3(-26.0, -3.4, -28.0), Vector3(-26.0, -3.4, -16.0), 4.4, 0.70, [])
	k.call("wall", "sk.basalt", Vector3(-26.0, -3.4, -28.0), Vector3(-14.0, -3.4, -28.0), 4.4, 0.65, [])
	k.call("wall", "sk.basalt", Vector3(-26.0, -3.4, -16.0), Vector3(-14.0, -3.4, -16.0), 4.4, 0.65, [])
	# Proof Vault Ceiling cleanly split AROUND the REAL 1.50 x 1.50 m OPEN LIGHT-CHUTE at (-21.5, -22.0)!
	k.call("bx", "sk.teak", Vector3(-24.225, 0.94, -18.95), Vector3(3.95, 0.20, 6.10), true)
	k.call("bx", "sk.teak", Vector3(-24.225, 0.94, -25.05), Vector3(3.95, 0.20, 6.10), true)
	k.call("bx", "sk.teak", Vector3(-17.275, 0.94, -18.95), Vector3(6.95, 0.20, 6.10), true)
	k.call("bx", "sk.teak", Vector3(-17.275, 0.94, -25.05), Vector3(6.95, 0.20, 6.10), true)
	k.call("bx", "sk.teak", Vector3(-21.500, 0.94, -18.575), Vector3(1.50, 0.20, 5.35), true)
	k.call("bx", "sk.teak", Vector3(-21.500, 0.94, -25.425), Vector3(1.50, 0.20, 5.35), true)
	k.call("bx", "sk.poche",Vector3(-26.0, -1.20, -21.98), Vector3(0.48, 4.30, 0.14), false)

	# Hollow Cast-Bronze Octagonal Ceiling Collar framing the OPEN 1.50 x 1.50 m Light-Chute directly under Deviser Horn!
	var chute_p := Vector3(SkPlan.LIGHT_CHUTE_XZ.x, -3.40, SkPlan.LIGHT_CHUTE_XZ.y)
	var col_p: Array[Vector2] = [Vector2(1.06, 0.00), Vector2(1.06, 0.26), Vector2(0.76, 0.26), Vector2(0.76, 0.00)]
	k.call("lathe_at", "sk.bronze.c", Vector2(chute_p.x, chute_p.z), col_p, 8, 0.74)
	# Gleaming travertine & gilt collector plinth supporting Abbot's Sealed 800-Year Battle & Deviser Compact Chest!
	k.call("bx", "sk.trav",   chute_p + Vector3(0.0, 0.012, 0.0), Vector3(2.80, 0.048, 2.20), false)
	k.call("bx", "sk.basalt", chute_p + Vector3(0.0, 0.24, 0.0), Vector3(1.80, 0.48, 1.30), true)
	k.call("bx", "sk.gilt",   chute_p + Vector3(0.0, 0.49, 0.0), Vector3(1.88, 0.04, 1.38), false)
	Parts.archival_chest(k, chute_p + Vector3(0.0, 0.50, 0.0), "sk.bronze.c", "sk.gilt")
	# Continuous Additive Volumetric Golden Light-Chute Shaft plunging ALL THE WAY DOWN from +2.32 m flush to Proof Vault floor (-3.40 m -> ZERO mid-air cutoff in Shot 20!)
	var vault_beam := MeshInstance3D.new()
	var vbcm := CylinderMesh.new(); vbcm.top_radius = 0.28; vbcm.bottom_radius = 0.88; vbcm.height = 5.72; vbcm.radial_segments = 18
	vbcm.cap_top = false; vbcm.cap_bottom = false
	vault_beam.mesh = vbcm; vault_beam.material_override = Parts.volumetric_beam_mat(Color(1.0, 0.86, 0.44), 0.82)
	vault_beam.position = chute_p + Vector3(0.0, 2.86, 0.0); vault_beam.layers = lmask
	vault_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; vault_beam.visible = false
	z.add_child(vault_beam)

	# ---- 4. NORTH-WEST CRYPT SWITCHBACK DESCENT STAIRWELL (X[-14..-6], Z[-46..-38], +2.40 -> -3.40 m, 38 risers!)
	k.call("wall", "sk.basalt", Vector3(-14.0, -3.4, -46.0), Vector3(-14.0, -3.4, -38.0), 9.6, 0.65, [])
	k.call("wall", "sk.basalt", Vector3(-14.0, -3.4, -46.0), Vector3( -6.0, -3.4, -46.0), 9.6, 0.65, [])
	k.call("wall", "sk.basalt", Vector3( -6.0, -3.4, -46.0), Vector3( -6.0, -3.4, -38.0), 9.6, 0.65, [])
	# Upper south doorway from dukhang_west_vestibule (x = -14..-8, y = +2.40..+6.20 m; Zone III owns x=-8..+8!)
	k.call("wall", "sk.basalt", Vector3(-14.0,  2.4, -38.0), Vector3( -8.0,  2.4, -38.0), 3.8, 0.65, [
		{"u": 3.0, "w": 2.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	# Seal strip between crypt ceiling (+1.0) and upper floor (+2.4) on z = -38.0 (x = -14..-6)
	k.call("bx", "sk.basalt", Vector3(-10.0, 1.70, -38.0), Vector3(8.2, 1.38, 0.65), true)
	k.call("bx", "sk.teak",     Vector3(-10.0, 6.32, -42.2), Vector3(8.4, 0.24, 8.2), true)
	k.call("bx", "sk.eave.red", Vector3(-10.2, 6.58, -42.3), Vector3(8.6, 0.26, 8.4), false)

	# Upper entry landing at +2.40 m (x = -13.6 .. -9.2, z = -39.4 .. -38.0)
	k.call("bx", "sk.basalt", Vector3(-11.4, 2.26, -38.75), Vector3(4.2, 0.28, 1.60), true)
	k.call("bx", "sk.basalt", Vector3(-12.6, -0.60, -38.75), Vector3(0.55, 5.50, 0.55), true)
	# Flight 1 (West lane x=-11.8): descends North z=-39.4 -> z=-44.2 (+2.40 -> -0.50 m, 19 risers @ 15.26 cm!)
	k.call("stair_flight", "sk.basalt", Vector3(-11.8, 2.40, -39.40), Vector3(-11.8, -0.50, -44.20), 2.8, 19)
	# Mid landing at -0.50 m (z = -45.7 .. -44.1, x = -13.6 .. -6.4)
	k.call("bx", "sk.basalt", Vector3(-10.0, -0.64, -44.95), Vector3(7.2, 0.28, 1.70), true)
	k.call("bx", "sk.basalt", Vector3(-12.0, -2.10, -44.95), Vector3(0.55, 2.70, 0.55), true)
	k.call("bx", "sk.basalt", Vector3( -8.0, -2.10, -44.95), Vector3(0.55, 2.70, 0.55), true)
	# Flight 2 (East lane x=-8.0): climbs North z=-39.4 -> z=-44.2 (-3.40 -> -0.50 m, 19 risers @ 15.26 cm; ZERO flush floor tread!)
	k.call("stair_flight", "sk.basalt", Vector3(-8.0, -3.40, -39.40), Vector3(-8.0, -0.50, -44.20), 2.8, 19)
	# Center masonry divider spine between the two switchback flights
	k.call("bx", "sk.basalt.d", Vector3(-9.90, -0.50, -41.70), Vector3(0.28, 5.60, 4.40), true)

	# ---- 5. HERO PROPS: RESONANT CHIME CISTERN (PLUMB UNDER OATH-STONE!), PROCESSIONAL PAVING, KNEELING BENCHES & OSSUARY!
	# Dressed travertine cistern surround & sandstone axial processional walkways (breaks up dark basalt floor — fixes P0-6!)
	k.call("bx", "sk.trav", Vector3(0.0, -3.376, -22.0), Vector3(8.2, 0.024, 8.2), false)
	k.call("bx", "sk.sand", Vector3(0.0, -3.386, -14.2), Vector3(3.0, 0.016, 7.2), false)
	k.call("bx", "sk.sand", Vector3(0.0, -3.386, -31.2), Vector3(3.0, 0.016, 10.2), false)
	k.call("bx", "sk.sand", Vector3(-8.4, -3.386, -22.0), Vector3(8.4, 0.016, 2.6), false)
	k.call("bx", "sk.sand", Vector3( 7.4, -3.386, -22.0), Vector3(6.6, 0.016, 2.6), false)
	for br_cx: float in [-4.6, 4.6]:
		for br_cz: float in [-26.6, -17.4]:
			Parts.bronze_tripod_brazier(k, z, Vector3(br_cx, -3.40, br_cz), lmask)
	# Carved basalt & teak memorial vigil benches framing the Chime Cistern sanctuary!
	for kb_x: float in [-5.8, 5.8]:
		Parts.legged_bench(k, Vector3(kb_x, -3.40, -29.2), 2.8, false)
		Parts.legged_bench(k, Vector3(kb_x, -3.40, -14.6), 2.8, false)
	Parts.chime_cistern(k, z, Vector3(SkPlan.OATH_STONE_XZ.x, -3.40, SkPlan.OATH_STONE_XZ.y), lmask)
	# Fallen-Defenders' Ossuary Reliquary Wall along East wall (x = +13.45, z = -29..-15) with tapered vigil flames!
	Parts.wall_of_the_fallen(k, z, Vector3(13.45, -3.40, -22.0), -1.0, 12.0, lmask)
	var mats_ref: RefCounted = z.get("mats")
	var m_wax: Material = mats_ref.call("mat", "sk.wax") as Material
	var m_flm: Material = mats_ref.call("mat", "sk.glow.candle") as Material
	var m_flm_r: Material = mats_ref.call("mat", "sk.glow.crimson") as Material
	# Carved Basalt Ossuary Funerary Urn Niches & Memorial Steles along NORTH Wall (clearly framed in Shot 17!)
	for nx: float in [-3.2, 1.8, 6.8]:
		k.call("bx", "sk.basalt.d", Vector3(nx, -2.92, -37.25), Vector3(3.40, 0.96, 0.88), true)
		k.call("bx", "sk.gilt",     Vector3(nx, -2.42, -37.22), Vector3(3.48, 0.06, 0.92), false)
		k.call("bx", "sk.oxblood",  Vector3(nx, -1.20, -37.48), Vector3(2.80, 2.30, 0.24), false)
		k.call("bx", "sk.band",     Vector3(nx, -0.32, -37.32), Vector3(2.60, 0.28, 0.06), false)
		# Three patinated cast-bronze funerary urns + sleek beeswax candles with tapered amber flames!
		for ui in 3:
			var ux := nx + (float(ui) - 1.0) * 0.92
			var urn_p: Array[Vector2] = [Vector2(0.14, 0.00), Vector2(0.24, 0.22), Vector2(0.22, 0.44), Vector2(0.12, 0.56), Vector2(0.16, 0.64)]
			k.call("lathe_at", "sk.bronze.v" if ui == 1 else "sk.bronze.c", Vector2(ux, -37.18), urn_p, 12, -2.38)
			Parts.tapered_flame(z, Vector3(ux, -2.39, -36.88), 1.05, m_wax, m_flm, lmask, true)
	# Carved Basalt Memorial Steles & Funerary Urn Plinths lining WEST Wall flanking the Proof Vault Archway!
	for wz: float in [-28.8, -25.2, -18.8, -15.4]:
		k.call("bx", "sk.basalt.d", Vector3(-13.15, -2.94, wz), Vector3(0.84, 0.92, 2.20), true)
		k.call("bx", "sk.bronze.c", Vector3(-13.15, -2.45, wz), Vector3(0.90, 0.06, 2.26), false)
		k.call("bx", "sk.basalt",   Vector3(-13.38, -1.42, wz), Vector3(0.32, 1.96, 1.48), false)
		k.call("bx", "sk.bronze.v", Vector3(-13.18, -1.20, wz), Vector3(0.05, 0.26, 1.18), false)
		k.call("bx", "sk.gilt",     Vector3(-13.18, -1.72, wz), Vector3(0.05, 0.14, 1.18), false)
		for vc_i in 2:
			var vz := wz + (float(vc_i) - 0.5) * 0.88
			var up2: Array[Vector2] = [Vector2(0.12, 0.00), Vector2(0.20, 0.18), Vector2(0.18, 0.36), Vector2(0.10, 0.48)]
			k.call("lathe_at", "sk.bronze.c", Vector2(-12.92, vz), up2, 10, -2.42)
			Parts.tapered_flame(z, Vector3(-12.82, -2.42, vz + 0.28), 0.95, m_wax, m_flm, lmask, true)
	# Two Carved Basalt Memorial Urn Shrines along the SOUTH Crypt Wall (breaking dark far-left wall bay in Shot 17!)
	for sx_s: float in [-9.6, -5.2]:
		k.call("bx", "sk.basalt.d", Vector3(sx_s, -2.92, -10.75), Vector3(3.00, 0.96, 0.86), true)
		k.call("bx", "sk.bronze.c", Vector3(sx_s, -2.42, -10.78), Vector3(3.08, 0.06, 0.92), false)
		k.call("bx", "sk.oxblood",  Vector3(sx_s, -1.24, -10.50), Vector3(2.40, 2.18, 0.22), false)
		k.call("bx", "sk.band",     Vector3(sx_s, -0.38, -10.64), Vector3(2.24, 0.24, 0.06), false)
		for ui_s in 2:
			var ux_s := sx_s + (float(ui_s) - 0.5) * 1.10
			var up3: Array[Vector2] = [Vector2(0.13, 0.00), Vector2(0.22, 0.20), Vector2(0.20, 0.42), Vector2(0.11, 0.54)]
			k.call("lathe_at", "sk.bronze.v" if ui_s == 0 else "sk.bronze.c", Vector2(ux_s, -10.82), up3, 10, -2.38)
			Parts.tapered_flame(z, Vector3(ux_s, -2.39, -11.12), 1.05, m_wax, m_flm, lmask, true)
	# Carved basalt vigil altar before the East Ossuary wall with bronze offering bowls & tapered crimson vigil flames!
	k.call("bx", "sk.basalt", Vector3(11.6, -2.96, -22.0), Vector3(1.10, 0.88, 3.20), true)
	k.call("bx", "sk.gilt",   Vector3(11.6, -2.50, -22.0), Vector3(1.16, 0.06, 3.26), false)
	for ci in 5:
		var cz := -23.2 + float(ci) * 0.60
		k.call("cyl", "sk.bronze.c", Vector3(11.6, -2.42, cz), 0.085, 0.10, 10, false)
		Parts.tapered_flame(z, Vector3(11.6, -2.37, cz), 1.15, m_wax, m_flm_r, lmask, true)

	# ---- 6. Crypt Lighting (3 lamps within budget — warm focused uplight & vigil glow!)
	Parts.hanging_lamp(z, Vector3(0.0, -0.68, -22.0), 0.84, "sk.glow.amber", "bronze")
	z.call("lamp", Vector3(0.0, -0.92, -22.0), Color(0.98, 0.82, 0.58), 6.8, 28.0, true)
	z.call("lamp", Vector3(9.6, -1.00, -24.0), Color(1.00, 0.52, 0.22), 6.2, 22.0, false)
	var chute_lamp: OmniLight3D = z.call("lamp", chute_p + Vector3(0.0, 2.60, 0.0), Color(1.00, 0.84, 0.44), 4.8, 16.0, false)

	z.set_meta("crypt_rig", {
		"vault_beam": vault_beam,
		"chute_lamp": chute_lamp,
	})

	# ---- 7. Interactive Prompts ([E] & [Alt])
	z.call("u", "chime_cistern", Vector3(0.0, -2.2, -19.0), "Ring the Resonant Chimes above the Oath-Stone Cistern", func() -> void:
		host.call("action_ring_cistern_chimes")
	)
	z.call("u", "ossuary_wall", Vector3(11.0, -2.2, -22.0), "Light a Crimson Vigil Candle at the Fallen-Defenders' Ossuary", func() -> void:
		host.call("action_light_ossuary_candle")
	)
	z.call("u", "deviser_compact_chest", chute_p + Vector3(1.1, 1.2, 0.0), "Open the Abbot's Sealed 800-Year Battle & Deviser Compact Chest", func() -> void:
		host.call("action_open_deviser_compact")
	, "loot")
