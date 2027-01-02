extends RefCounted
## ZONE VII: rift_bearing_vault — CHILLED SUB-SHRINE RIFT-WATCH BEARING VAULT (y = -3.4 m)!
## Sits +0.60 m DRY above Lower Lake Qiblai (-780.48 m), insulated beneath a solid 1.20 m basalt slab!
## Houses:
##   - Colossal 3D Topographic Scout Bearing Relief Table (Lower Lake Qiblai, Strongwall, Gihon,
##     Komodo & glowing Goldclaw BF-13 raid pins physically updated by Cross-Zone Link #1!)
##   - Knotted Lizardman Band Tally-Cord Wall (ord_crimson_tally_cord)
##   - Beacon-Order & Violet Storm Liaison Study + Dispatch Box (revealing the 4-hour twilight blind spot!)
##   - Dry Wadi Escape Postern & 22-riser East Crypt Ascent Stair (-3.40 -> 0.00 m into Badgir Hospice!)
## Split cleanly across x = 0.0 for airtight N-S Longitudinal Section Cut (Shot 19)!

const Parts := preload("res://sekrid_monastery/sk_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Subterranean Dressed Flagstone Basalt Floor at y = -3.40 m & Seamless Bedrock Poché Base (-5.60..-3.91 m)!
	# Split cleanly at x = 0.0 for airtight N-S Longitudinal Section Cut!
	k.call("bx", "sk.basalt", Vector3( -7.0, -3.65,  0.0), Vector3(14.0, 0.50, 20.0), true)
	k.call("bx", "sk.basalt", Vector3(  7.0, -3.65,  0.0), Vector3(14.0, 0.50, 20.0), true)
	k.call("bx", "sk.basalt", Vector3( 18.0, -3.65,  0.0), Vector3( 8.0, 0.50, 12.0), true)
	k.call("bx", "sk.basalt", Vector3( 22.0, -3.65, 12.0), Vector3( 8.0, 0.50, 12.0), true)

	# Interior ReflectionProbe (warm sandstone-amber subterranean fill preventing pitch-black >3 m basalt voids under --no-gi!)
	z.call("probe", Vector3(4.0, -1.4, 2.0), Vector3(40.0, 4.6, 26.0), {
		"interior": true, "ambc": Color(0.36, 0.28, 0.20), "ambe": 0.42, "box": true,
	})

	k.call("bx", "sk.poche", Vector3( -7.0, -4.85,  0.0), Vector3(14.0, 1.90, 20.4), false)
	k.call("bx", "sk.poche", Vector3(  7.0, -4.85,  0.0), Vector3(14.0, 1.90, 20.4), false)
	k.call("bx", "sk.poche", Vector3( -0.06,-4.85,  0.0), Vector3( 0.14, 1.90, 20.8), false)
	k.call("bx", "sk.poche", Vector3( 18.0, -4.85,  0.0), Vector3( 8.0, 1.90, 12.0), false)
	k.call("bx", "sk.poche", Vector3( 22.0, -4.85, 12.0), Vector3( 8.0, 1.90, 12.0), false)

	# ---- 2. Chilled Basalt Vault Perimeter Walls (h = 4.00 m -> top +0.60 m; Zone VIII owns z=-10.0!)
	k.call("wall", "sk.basalt", Vector3(-14.0, -3.4,  10.0), Vector3( 14.0, -3.4,  10.0), 4.0, 0.70, [])
	k.call("wall", "sk.basalt", Vector3(-14.0, -3.4, -10.0), Vector3(-14.0, -3.4,  10.0), 4.0, 0.70, [])
	k.call("wall", "sk.basalt", Vector3( 14.0, -3.4, -10.0), Vector3( 14.0, -3.4,  10.0), 4.0, 0.65, [
		{"u": 10.0, "w": 3.0, "y": -0.02, "h": 3.02, "orders": 1, "head": "point"},
	])
	# Section-cut poché plug on south wall at x = -0.06
	k.call("bx", "sk.poche", Vector3(-0.06, -1.40, 10.0), Vector3(0.14, 3.90, 0.48), false)

	# Coffered Dark-Timber & Dressed Sandstone Vault Ceiling at y = +0.44..+0.64 m (legible masonry coffers, ZERO floating wire strip!)
	k.call("bx", "sk.teak", Vector3( -7.0, 0.54, 0.0), Vector3(14.4, 0.20, 20.4), true)
	k.call("bx", "sk.teak", Vector3(  7.0, 0.54, 0.0), Vector3(14.4, 0.20, 20.4), true)
	# FOUR MONUMENTAL CHAMFERED LOAD-BEARING BASALT PIERS AT (±6.8, ±5.2) CARRYING COURTYARD/FOUNTAIN LOAD ABOVE!
	for px_v: float in [-6.8, 6.8]:
		for pz_v: float in [-5.2, 5.2]:
			k.call("bx",  "sk.basalt.d", Vector3(px_v, -3.22, pz_v), Vector3(1.14, 0.36, 1.14), false)
			k.call("bx",  "sk.sand.d",   Vector3(px_v, -2.96, pz_v), Vector3(0.96, 0.18, 0.96), false)
			k.call("cyl", "sk.basalt",   Vector3(px_v, -1.42, pz_v), 0.38, 3.08, 8, true)
			k.call("cyl", "sk.bronze.c", Vector3(px_v, -0.06, pz_v), 0.43, 0.10, 8, false)
			k.call("bx",  "sk.sand.d",   Vector3(px_v,  0.14, pz_v), Vector3(1.06, 0.26, 1.06), false)
			k.call("bx",  "sk.basalt",   Vector3(px_v,  0.35, pz_v), Vector3(1.24, 0.18, 1.24), false)
		# Longitudinal heavy carved cedar-cased stone vault beam spanning N-S across piers & wall buttresses (x = ±6.8)
		k.call("bx", "sk.sand.d",   Vector3(px_v,  0.22,  0.0), Vector3(0.68, 0.40, 19.2), false)
		k.call("bx", "sk.cedar",    Vector3(px_v,  0.00,  0.0), Vector3(0.54, 0.16, 19.0), false)
		k.call("bx", "sk.basalt",   Vector3(px_v, -1.54,  9.36), Vector3(0.92, 3.80, 0.72), true)
		k.call("bx", "sk.basalt",   Vector3(px_v, -1.54, -9.36), Vector3(0.92, 3.80, 0.72), true)
	# Heavy dressed sandstone & carved cedar transverse vault ribs + wall buttresses tying piers cleanly to E/W walls!
	for rz: float in [-5.2, 0.0, 5.2]:
		k.call("bx", "sk.basalt",   Vector3(-13.30, -1.54, rz), Vector3(0.84, 3.80, 0.96), true)
		k.call("bx", "sk.basalt",   Vector3( 13.30, -1.54, rz), Vector3(0.84, 3.80, 0.96), true)
		k.call("bx", "sk.sand.d",   Vector3(  0.00,  0.23, rz), Vector3(26.8, 0.38, 0.68), false)
		k.call("bx", "sk.cedar",    Vector3(  0.00,  0.01, rz), Vector3(26.4, 0.16, 0.52), false)

	# ---- 3. BEACON & VIOLET STORM LIAISON STUDY (X[14..22], Z[-6..+6], y=-3.4..+0.4 m!)
	k.call("wall", "sk.basalt", Vector3(14.0, -3.4, -6.0), Vector3(22.0, -3.4, -6.0), 3.8, 0.60, [])
	k.call("wall", "sk.basalt", Vector3(22.0, -3.4, -6.0), Vector3(22.0, -3.4,  6.0), 3.8, 0.60, [])
	k.call("wall", "sk.basalt", Vector3(14.0, -3.4,  6.0), Vector3(22.0, -3.4,  6.0), 3.8, 0.60, [
		{"u": 6.0, "w": 2.4, "y": -0.02, "h": 2.92, "orders": 1, "head": "flat"},
	])
	k.call("bx", "sk.basalt.d", Vector3(18.0, 0.34, 0.0), Vector3(8.4, 0.20, 12.4), true)
	# Twin courier dispatch desks & brass Beacon Liaison Dispatch Box!
	Parts.writing_desk(k, Vector3(18.2, -3.40, -3.8), 2.4)
	Parts.archival_chest(k, Vector3(16.2, -3.40, -4.4), "sk.bronze.d", "sk.brass")

	# ---- 4. DRY WADI ESCAPE POSTERN & EAST CRYPT ASCENT STAIR (X[18..26], Z[6..18], -3.4 -> 0.0 m, 22 risers!)
	# Zone I badgir_rest_hospice owns z = +18.0 doorway at x = +22.0!
	k.call("wall", "sk.basalt", Vector3(18.0, -3.4,  6.0), Vector3(18.0, -3.4, 18.0), 6.8, 0.60, [])
	k.call("wall", "sk.basalt", Vector3(26.0, -3.4,  6.0), Vector3(26.0, -3.4, 18.0), 6.8, 0.60, [])
	k.call("wall", "sk.basalt", Vector3(22.0, -3.4,  6.0), Vector3(26.0, -3.4,  6.0), 6.8, 0.60, [])
	k.call("bx",   "sk.basalt", Vector3(20.0,  1.88, 6.0), Vector3(4.2, 3.00, 0.60), true) # Seals above z=6 doorway
	k.call("bx",   "sk.basalt.d", Vector3(22.0, 3.34, 12.0), Vector3(8.4, 0.20, 12.4), true)
	# Flight 1 (West lane x=20.0): climbs South z=7.8 -> z=11.0 (-3.40 -> -1.70 m, 11 risers @ 15.45 cm!)
	k.call("stair_flight", "sk.basalt", Vector3(20.0, -3.40, 7.80), Vector3(20.0, -1.70, 11.00), 2.4, 11)
	# Mid landing at -1.70 m (z=11.0..13.6)
	k.call("bx", "sk.basalt", Vector3(22.0, -1.84, 12.30), Vector3(7.2, 0.28, 2.70), true)
	k.call("bx", "sk.basalt", Vector3(23.8, -2.65, 12.30), Vector3(0.50, 1.50, 0.50), true)
	# Flight 2 (East lane x=23.6): climbs South z=13.5 -> z=16.7 (-1.70 -> 0.00 m, 11 risers @ 15.45 cm!)
	k.call("stair_flight", "sk.basalt", Vector3(23.6, -1.70, 13.50), Vector3(23.6, 0.00, 16.70), 2.4, 11)
	# Top Postern landing at y = 0.00 m (z = 16.6 .. 18.2, x = 20.4 .. 25.2) meeting badgir_rest_hospice flush!
	k.call("bx", "sk.basalt", Vector3(22.0, -1.76, 18.00), Vector3(8.2, 3.30, 0.65), true) # Seals subterranean foundation wall below Hospice floor!
	k.call("bx", "sk.basalt", Vector3(22.4, -0.14, 17.35), Vector3(4.8, 0.28, 1.60), true)
	k.call("bx", "sk.basalt", Vector3(22.4, -1.80, 17.35), Vector3(0.60, 3.20, 0.60), true)
	k.call("bx", "sk.basalt", Vector3(20.0,  0.52, 16.60), Vector3(0.24, 1.04, 2.40), true)

	# ---- 5. HERO PROPS: COLOSSAL 3D SCOUT BEARING RELIEF TABLE, TRAVERTINE WALKWAYS & KNOTTED TALLY-CORD ARCHIVE!
	# Dressed travertine strategic-map carpet & axial stone walkways + inlaid cast-bronze azimuth ring (fixes P0-6 floor void!)
	k.call("bx", "sk.trav", Vector3(0.0, -3.376,  0.0), Vector3(7.2, 0.024, 5.8), false)
	k.call("bx", "sk.sand", Vector3(0.0, -3.386, -6.2), Vector3(3.2, 0.016, 6.2), false)
	k.call("bx", "sk.sand", Vector3(0.0, -3.386,  6.2), Vector3(3.2, 0.016, 6.2), false)
	k.call("bx", "sk.sand", Vector3(-8.2, -3.386, 0.0), Vector3(9.0, 0.016, 2.4), false)
	k.call("bx", "sk.sand", Vector3( 8.2, -3.386, 0.0), Vector3(9.0, 0.016, 2.4), false)
	var compass_p: Array[Vector2] = [Vector2(4.02, 0.00), Vector2(4.02, 0.042), Vector2(3.84, 0.042), Vector2(3.84, 0.00)]
	k.call("lathe_at", "sk.bronze.c", Vector2(0.0, 0.0), compass_p, 32, -3.412)
	var table_rig: Dictionary = Parts.scout_bearing_table(k, z, Vector3(0.0, -3.40, 0.0), lmask)
	# Legged scout council benches, carved council stools & slender cast-bronze tripod fire braziers flanking the Relief Table!
	Parts.legged_bench(k, Vector3(-6.2, -3.40, 0.0), 4.4, true)
	Parts.legged_bench(k, Vector3( 6.2, -3.40, 0.0), 4.4, true)
	for st_c: Vector3 in [Vector3(-3.0, -3.40, 0.0), Vector3(3.0, -3.40, 0.0), Vector3(-1.4, -3.40, -2.35), Vector3(1.4, -3.40, -2.35)]:
		k.call("cyl", "sk.teak", st_c + Vector3(0.0, 0.24, 0.0), 0.16, 0.48, 8, true)
		k.call("cyl", "sk.oak",  st_c + Vector3(0.0, 0.50, 0.0), 0.24, 0.06, 12, false)
	for br_x: float in [-4.8, 4.8]:
		for br_z: float in [-4.2, 4.2]:
			Parts.bronze_tripod_brazier(k, z, Vector3(br_x, -3.40, br_z), lmask)
	# Recessed Monsoon-Teak Chart & Scroll Cubbies + Bronze Scroll Chests & Woven Scroll Baskets flanking the north archway!
	for sx_c: float in [-9.6, 9.6]:
		k.call("bx", "sk.teak",  Vector3(sx_c, -1.90, -9.28), Vector3(4.2, 3.00, 0.64), true)
		k.call("bx", "sk.brass", Vector3(sx_c, -0.36, -9.28), Vector3(4.3, 0.08, 0.70), false)
		for row_s in 3:
			var sy := -2.85 + float(row_s) * 0.84
			k.call("bx", "sk.oak", Vector3(sx_c, sy, -9.22), Vector3(3.9, 0.07, 0.56), false)
			for col_s in 4:
				var px := sx_c + (float(col_s) - 1.5) * 0.86
				k.call("cyl", "sk.parch" if (row_s + col_s) % 2 == 0 else "sk.saffron", Vector3(px, sy + 0.16, -9.16), 0.065, 0.24, 8, false)
	Parts.archival_chest(k, Vector3(-4.6, -3.40, -8.8), "sk.bronze.d", "sk.brass")
	Parts.archival_chest(k, Vector3( 4.6, -3.40, -8.8), "sk.bronze.d", "sk.brass")
	for bx_sc: float in [-3.4, 3.4]:
		k.call("cyl", "sk.reed",  Vector3(bx_sc, -3.14, -8.8), 0.24, 0.52, 10, true)
		k.call("cyl", "sk.parch", Vector3(bx_sc - 0.07, -2.86, -8.8), 0.045, 0.42, 8, false)
		k.call("cyl", "sk.parch", Vector3(bx_sc + 0.08, -2.84, -8.76), 0.045, 0.46, 8, false)
	Parts.tally_cord_rack(k, Vector3(-13.30, -3.40, -2.5), 4.8)
	Parts.tally_cord_rack(k, Vector3(  0.00, -3.40,  9.30), 5.6)
	Parts.writing_desk(k, Vector3(-10.2, -3.40, 6.4), 2.4)
	Parts.writing_desk(k, Vector3( 10.2, -3.40, 6.4), 2.4)
	# Perimeter bronze dado stringcourse & glowing wall vigil cups breaking up outer vault stone bays (Shot 16!)
	var mats_v: RefCounted = z.get("mats")
	var m_wax_v: Material = mats_v.call("mat", "sk.wax") as Material
	var m_flm_v: Material = mats_v.call("mat", "sk.glow.amber") as Material
	k.call("bx", "sk.bronze.c", Vector3(-13.56, -2.26,  0.0), Vector3(0.10, 0.08, 18.8), false)
	k.call("bx", "sk.bronze.c", Vector3( 13.56, -2.26, -5.8), Vector3(0.10, 0.08,  7.4), false)
	k.call("bx", "sk.bronze.c", Vector3( 13.56, -2.26,  5.8), Vector3(0.10, 0.08,  7.4), false)
	k.call("bx", "sk.bronze.c", Vector3(  0.00, -2.26,  9.56), Vector3(26.6, 0.08, 0.10), false)
	k.call("bx", "sk.bronze.c", Vector3( -7.80, -2.26, -9.56), Vector3(11.0, 0.08, 0.10), false)
	k.call("bx", "sk.bronze.c", Vector3(  7.80, -2.26, -9.56), Vector3(11.0, 0.08, 0.10), false)
	for wp_s: Vector3 in [
		Vector3(-13.35, -2.02, -7.2), Vector3(-13.35, -2.02,  3.0),
		Vector3( -9.60, -2.02,  9.35), Vector3(  9.60, -2.02,  9.35),
		Vector3( -3.10, -2.02, -9.35), Vector3(  3.10, -2.02, -9.35),
		Vector3(  6.20, -2.02, -9.35),
	]:
		k.call("cyl", "sk.bronze.c", wp_s, 0.11, 0.16, 10, false)
		Parts.tapered_flame(z, wp_s + Vector3(0.0, 0.09, 0.0), 1.25, m_wax_v, m_flm_v, lmask, true)
	# Pure numeric bearing degree plaques on north/south relief table edges (ZERO English!)
	Parts.num_plaque(z, Vector3(0.0, -2.36, -1.62), Vector3(-35.0,   0.0, 0.0), "0",   lmask)
	Parts.num_plaque(z, Vector3(0.0, -2.36,  1.62), Vector3(-35.0, 180.0, 0.0), "180", lmask)

	# ---- 6. Focused Warm Brass Table Lamps (2 lamps within budget!)
	Parts.hanging_lamp(z, Vector3(0.0, -0.58, 0.0), 0.42, "sk.glow.amber", "bronze")
	z.call("lamp", Vector3(0.0, -0.66, 0.0), Color(1.00, 0.74, 0.38), 9.4, 38.0, true)
	Parts.hanging_lamp(z, Vector3(18.2, -0.65, -1.5), 0.22, "sk.glow.candle", "bronze")
	z.call("lamp", Vector3(18.2, -0.85, -1.5), Color(1.00, 0.66, 0.28), 5.6, 22.0, false)

	z.set_meta("bearing_rig", table_rig)

	# ---- 7. Interactive Prompts ([E] & [Alt])
	z.call("u", "scout_bearing_table", Vector3(0.0, -2.2, 2.2), "Study the 3D Rift-Watch Scout Bearing Relief Table", func() -> void:
		host.call("action_study_bearing_table")
	, "look")
	z.call("u", "tally_cord_wall", Vector3(-12.2, -2.0, -2.5), "Decode the Knotted Lizardman Band Tally-Cords", func() -> void:
		host.call("note", "tally_cord_wall")
	, "read")
	z.call("u", "beacon_dispatch_box", Vector3(18.2, -2.2, -2.8), "Read the Order of the Beacon Liaison Dispatch Box", func() -> void:
		host.call("note", "beacon_dispatch_box")
	, "read")
