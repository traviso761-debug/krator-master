extends RefCounted
## ZONE III: victory_dukhang — SHADOWED OXBLOOD COMPRESSION NARTHEX (h = 3.1 m) ->
## MONUMENTAL 11.4 m CRIMSON-OCHRE VICTORY DUKHANG ASSEMBLY HALL (CROWNING SINGLE GILT CREST)!
## Houses:
##   - Untouched split dark-basalt Battlefield Oath-Stone of Sekriḍ dead-center at (0.0, +2.4, -22.0),
##     EXACT 0.0000 m plumb over the Resonant Chime Cistern beneath a solid 1.40 m basalt slab!
##   - Four-Armed Flashing Eye Statue Altar in the north apse (STATUES.md:22)
##   - Towering gilded & crimson-lacquer Walls of the Fallen (Xanadu syllabary bands, ZERO English!)
##   - Animated South Clerestory Louver Shutters & Crimson Sun-Shaft Beams (Cross-Zone Link #2!)
##   - Dawn-to-Dusk Eyes-Open Vigil Cushions & flickering butter-lamp candle tiers!
## Split cleanly across BOTH x = 0.0 AND z = -22.0 for airtight orthographic section cuts!

const SkPlan := preload("res://sekrid_monastery/sk_plan.gd")
const Parts := preload("res://sekrid_monastery/sk_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Solid 1.40 m Basalt & Honed-Travertine Dukhang Floor Slab (y = +1.00 .. +2.40 m!)
	# Edge-to-edge quadrants across BOTH x = 0.0 AND z = -22.0 -> ZERO section-cut floor seams!
	k.call("bx", "sk.trav", Vector3( -7.0, 1.70, -19.0), Vector3(14.0, 1.40,  6.0), true)
	k.call("bx", "sk.trav", Vector3(  7.0, 1.70, -19.0), Vector3(14.0, 1.40,  6.0), true)
	k.call("bx", "sk.trav", Vector3( -7.0, 1.70, -27.0), Vector3(14.0, 1.40, 10.0), true)
	k.call("bx", "sk.trav", Vector3(  7.0, 1.70, -27.0), Vector3(14.0, 1.40, 10.0), true)
	# Narthex, Flashing Eye Sanctuary Apse & NW Vestibule floor slabs (edge-to-edge at x = 0.0!)
	k.call("bx", "sk.basalt", Vector3( -2.0, 1.70, -14.0), Vector3( 4.0, 1.40,  4.0), true)
	k.call("bx", "sk.basalt", Vector3(  2.0, 1.70, -14.0), Vector3( 4.0, 1.40,  4.0), true)
	k.call("bx", "sk.trav",   Vector3( -4.0, 1.70, -35.0), Vector3( 8.0, 1.40,  6.0), true)
	k.call("bx", "sk.trav",   Vector3(  4.0, 1.70, -35.0), Vector3( 8.0, 1.40,  6.0), true)
	k.call("bx", "sk.sand",   Vector3(-11.0, 1.70, -35.0), Vector3( 6.0, 1.40,  6.0), true)

	# Continuous section-cut poché strips inside the 1.40 m Dukhang slab behind x = 0.0 & z = -21.98!
	k.call("bx", "sk.poche", Vector3(-0.06, 1.68, -25.0), Vector3(0.14, 1.32, 26.0), false)
	k.call("bx", "sk.poche", Vector3( 0.00, 1.68, -21.98), Vector3(27.8, 1.32, 0.14), false)

	# Interior ReflectionProbe blocking blue sky reflections on floor/metal inside the shadowy crimson Dukhang!
	z.call("probe", Vector3(0.0, 7.6, -24.5), Vector3(30.0, 12.6, 28.0), {
		"interior": true, "ambc": Color(0.18, 0.055, 0.035), "ambe": 0.12, "box": true,
	})

	# ---- 2. SHADOWED OXBLOOD COMPRESSION NARTHEX (X[-4..+4], Z[-16..-12], y = 2.4..5.5 m, h = 3.1 m!)
	k.call("wall", "sk.oxblood", Vector3(-4.0, 2.4, -12.0), Vector3( 4.0, 2.4, -12.0), 3.1, 0.65, [
		{"u": 4.0, "w": 4.2, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.oxblood", Vector3(-4.0, 2.4, -16.0), Vector3(-4.0, 2.4, -12.0), 3.1, 0.60, [
		{"u": 2.0, "w": 2.2, "y": -0.02, "h": 2.68, "orders": 1, "head": "flat"},
	])
	k.call("wall", "sk.oxblood", Vector3( 4.0, 2.4, -16.0), Vector3( 4.0, 2.4, -12.0), 3.1, 0.60, [
		{"u": 2.0, "w": 2.2, "y": -0.02, "h": 2.68, "orders": 1, "head": "flat"},
	])
	# Tight low teak coffered ceiling at +5.50 m (exterior eave canopy aligns cleanly at +6.38 m in open_kora_court!)
	k.call("bx", "sk.teak",  Vector3(-2.0, 5.62, -14.0), Vector3(4.0, 0.24, 4.40), true)
	k.call("bx", "sk.teak",  Vector3( 2.0, 5.62, -14.0), Vector3(4.0, 0.24, 4.40), true)
	k.call("bx", "sk.cedar", Vector3(-2.0, 5.44, -14.0), Vector3(0.22, 0.16, 3.60), false)
	k.call("bx", "sk.cedar", Vector3( 2.0, 5.44, -14.0), Vector3(0.22, 0.16, 3.60), false)
	k.call("bx", "sk.poche", Vector3(-0.06, 5.68, -14.0), Vector3(0.14, 0.34, 4.20), false)

	# ---- 3. MONUMENTAL 11.4 m CRIMSON-OCHRE DUKHANG ASSEMBLY HALL & FLASHING EYE APSE!
	# South wall (owns z = -16.0, x = -14..+14, y = 2.4..13.8 m): Narthex portal + 3 HIGH CLERESTORY LOUVER WINDOWS!
	k.call("wall", "sk.crimson", Vector3(-14.0, 2.4, -16.0), Vector3( 14.0, 2.4, -16.0), 11.4, 0.72, [
		{"u": 14.0, "w": 4.0, "y": -0.02, "h": 2.92, "orders": 1, "head": "point"},
		{"u":  7.0, "w": 3.4, "y":  5.60, "h": 3.60, "orders": 1, "head": "point"},
		{"u": 14.0, "w": 4.2, "y":  5.60, "h": 3.80, "orders": 1, "head": "point"},
		{"u": 21.0, "w": 3.4, "y":  5.60, "h": 3.60, "orders": 1, "head": "point"},
	])
	# West wall (owns x = -14.0, z = -32..-16): portal to Shang-Bronze Reliquary at z = -22.0!
	k.call("wall", "sk.crimson", Vector3(-14.0, 2.4, -32.0), Vector3(-14.0, 2.4, -16.0), 11.4, 0.72, [
		{"u": 10.0, "w": 3.2, "y": -0.02, "h": 3.62, "orders": 1, "head": "point"},
	])
	# East wall (owns x = +14.0, z = -32..-16): portals to Mirror Workshop (z=-22) & Refectory (z=-30)!
	k.call("wall", "sk.crimson", Vector3( 14.0, 2.4, -32.0), Vector3( 14.0, 2.4, -16.0), 11.4, 0.72, [
		{"u":  2.0, "w": 2.2, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
		{"u": 10.0, "w": 3.2, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
	])
	# North wall flanking the Flashing Eye Sanctuary Apse (shortened cleanly into corner piers -> ZERO open end-cap backs!)
	k.call("wall", "sk.crimson", Vector3(-13.6, 2.4, -32.0), Vector3( -8.4, 2.4, -32.0), 11.4, 0.70, [
		{"u": 2.6, "w": 2.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.crimson", Vector3(  8.4, 2.4, -32.0), Vector3( 13.6, 2.4, -32.0), 11.4, 0.70, [])
	# Solid corner triumphal archway piers sealing all wall joints at x=+-8 & x=+-14, z=-32 AND outer front corners x=+-14, z=-16!
	for px_c: float in [-13.9, -8.0, 8.0, 13.9]:
		k.call("bx", "sk.crimson", Vector3(px_c, 8.08, -32.0), Vector3(1.16, 11.40, 1.16), true)
		k.call("bx", "sk.oxblood", Vector3(px_c, 2.94, -32.0), Vector3(1.28,  1.08, 1.28), false)
		k.call("bx", "sk.saffron", Vector3(px_c, 3.52, -32.0), Vector3(1.34,  0.10, 1.34), false)
		k.call("bx", "sk.gilt",    Vector3(px_c, 12.82, -32.0), Vector3(1.36, 0.22, 1.36), false)
	for px_f: float in [-14.0, 14.0]:
		k.call("bx", "sk.crimson", Vector3(px_f, 8.08, -16.0), Vector3(0.92, 11.40, 0.92), true)
		k.call("bx", "sk.oxblood", Vector3(px_f, 2.94, -16.0), Vector3(1.00,  1.08, 1.00), false)
	# North Apse (flashing_eye_sanctuary: X[-8..+8], Z[-38..-32], h = 11.4 m!)
	k.call("wall", "sk.crimson", Vector3( -8.0, 2.4, -38.0), Vector3(  8.0, 2.4, -38.0), 11.4, 0.72, [])
	k.call("wall", "sk.crimson", Vector3( -8.0, 2.4, -38.0), Vector3( -8.0, 2.4, -32.4), 11.4, 0.65, [
		{"u": 2.8, "w": 2.2, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.crimson", Vector3(  8.0, 2.4, -38.0), Vector3(  8.0, 2.4, -32.4), 11.4, 0.65, [])
	# NW Vestibule (dukhang_west_vestibule: X[-14..-8], Z[-38..-32], h = 4.6 m -> ceiling +7.0 m!)
	# Owns x=-14.0 postern to Acoustic Archive; Zone VIII owns z=-38.0 doorway into NW Crypt Stair!
	k.call("wall", "sk.oxblood", Vector3(-14.0, 2.4, -38.0), Vector3(-14.0, 2.4, -32.4), 4.6, 0.65, [
		{"u": 2.8, "w": 2.0, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},
	])
	k.call("bx", "sk.teak", Vector3(-11.2, 7.12, -35.0), Vector3(6.0, 0.24, 6.2), true)
	k.call("bx", "sk.eave.red", Vector3(-11.3, 7.38, -35.0), Vector3(6.2, 0.26, 6.4), false)

	# Section-cut poché plugs in Dukhang walls & ceilings!
	k.call("bx", "sk.poche", Vector3(-0.06,  6.70, -16.0), Vector3(0.14,  2.40, 0.50), false)
	k.call("bx", "sk.poche", Vector3(-0.06,  8.10, -38.0), Vector3(0.14, 11.20, 0.50), false)
	k.call("bx", "sk.poche", Vector3(-14.0,  9.90, -21.98), Vector3(0.50,  7.60, 0.14), false)
	k.call("bx", "sk.poche", Vector3( 14.0,  9.90, -21.98), Vector3(0.50,  7.60, 0.14), false)

	# ---- 4. DUKHANG MONSOON-TEAK COLONNADE, COFFERED CEILING & CONTINUOUS WALL ARCHITECTURAL ARTICULATION!
	# Six soaring dark-teak & crimson-saffron pillars framing the Battlefield Oath-Stone nave!
	for sx: float in [-8.2, 8.2]:
		for pz: float in [-19.2, -25.4, -31.0]:
			k.call("bx",  "sk.oxblood", Vector3(sx, 2.88, pz), Vector3(1.16, 0.96, 1.16), true)
			k.call("bx",  "sk.saffron", Vector3(sx, 3.40, pz), Vector3(1.24, 0.10, 1.24), false)
			k.call("cyl", "sk.teak",    Vector3(sx, 8.07, pz), 0.44, 9.56, 12, true)
			k.call("cyl", "sk.gilt",    Vector3(sx, 12.18, pz), 0.49, 0.12, 12, false)
			k.call("bx",  "sk.saffron", Vector3(sx, 12.60, pz), Vector3(1.24, 0.42, 1.24), false)
			k.call("bx",  "sk.gilt",    Vector3(sx, 12.92, pz), Vector3(1.42, 0.22, 1.42), false)
		# Longitudinal upper crimson-and-teak nave tie-beam carrying ceiling coffers
		k.call("bx", "sk.cedar",   Vector3(sx, 13.32, -24.0), Vector3(0.72, 0.62, 15.8), false)
		k.call("bx", "sk.saffron", Vector3(sx, 12.94, -24.0), Vector3(0.84, 0.12, 15.8), false)
	# Transverse ceiling beams across the 28 m nave + 3-tier carved timber bracket corbels & ceiling coffers!
	for bz: float in [-19.2, -25.4, -31.0]:
		Parts.corbelled_beam(k, Vector3(0.0, 13.32, bz), 27.1, true, "sk.cedar", "sk.teak")
	for bx_cof: float in [-11.0, -4.0, 0.0, 4.0, 11.0]:
		k.call("bx", "sk.teak", Vector3(bx_cof, 13.58, -24.0), Vector3(0.24, 0.24, 15.4), false)
	# Coffered ceiling slabs at y = +13.80 m (split cleanly at x = 0.0 & z = -22.0!)
	k.call("bx", "sk.teak", Vector3(-7.0, 13.88, -19.0), Vector3(14.6, 0.28,  6.4), true)
	k.call("bx", "sk.teak", Vector3( 7.0, 13.88, -19.0), Vector3(14.6, 0.28,  6.4), true)
	k.call("bx", "sk.teak", Vector3(-7.0, 13.88, -27.0), Vector3(14.6, 0.28, 10.4), true)
	k.call("bx", "sk.teak", Vector3( 7.0, 13.88, -27.0), Vector3(14.6, 0.28, 10.4), true)
	k.call("bx", "sk.teak", Vector3(-4.0, 13.88, -35.0), Vector3( 8.6, 0.28,  6.4), true)
	k.call("bx", "sk.teak", Vector3( 4.0, 13.88, -35.0), Vector3( 8.6, 0.28,  6.4), true)
	# Deep red-tiled monsoon roof skirt split cleanly at x = 0.0 AND z = -22.0 (sunlit Gilt Crown is owned by open_kora_court!)
	k.call("bx", "sk.eave.red", Vector3(-7.4, 14.16, -19.0), Vector3(14.8, 0.22,  6.0), false)
	k.call("bx", "sk.eave.red", Vector3( 7.4, 14.16, -19.0), Vector3(14.8, 0.22,  6.0), false)
	k.call("bx", "sk.eave.red", Vector3(-7.4, 14.16, -27.2), Vector3(14.8, 0.22, 10.4), false)
	k.call("bx", "sk.eave.red", Vector3( 7.4, 14.16, -27.2), Vector3(14.8, 0.22, 10.4), false)
	k.call("bx", "sk.eave.red", Vector3(-4.3, 14.16, -35.5), Vector3( 8.6, 0.22,  6.2), false)
	k.call("bx", "sk.eave.red", Vector3( 4.3, 14.16, -35.5), Vector3( 8.6, 0.22,  6.2), false)
	k.call("bx", "sk.poche",    Vector3(-0.06, 14.04, -26.8), Vector3(0.14, 0.42, 22.8), false)
	k.call("bx", "sk.poche",    Vector3( 0.00, 14.04, -21.98), Vector3(28.4, 0.42, 0.14), false)

	# Continuous Oxblood Dado, Saffron Cap Rail, Glazed Teal Solar Frieze & Upper Cornice around Dukhang & Apse!
	k.call("bx", "sk.oxblood", Vector3( -8.0, 2.94, -16.42), Vector3(11.4, 1.08, 0.14), false)
	k.call("bx", "sk.saffron", Vector3( -8.0, 3.52, -16.45), Vector3(11.4, 0.08, 0.16), false)
	k.call("bx", "sk.oxblood", Vector3(  8.0, 2.94, -16.42), Vector3(11.4, 1.08, 0.14), false)
	k.call("bx", "sk.saffron", Vector3(  8.0, 3.52, -16.45), Vector3(11.4, 0.08, 0.16), false)
	k.call("bx", "sk.oxblood", Vector3( 11.0, 2.94, -31.58), Vector3( 5.0, 1.08, 0.14), false)
	k.call("bx", "sk.saffron", Vector3( 11.0, 3.52, -31.55), Vector3( 5.0, 0.08, 0.16), false)
	k.call("bx", "sk.oxblood", Vector3(  7.62, 2.94, -35.0), Vector3( 0.14, 1.08, 5.4), false)
	k.call("bx", "sk.saffron", Vector3(  7.59, 3.52, -35.0), Vector3( 0.16, 0.08, 5.4), false)
	k.call("bx", "sk.teal",    Vector3(-13.60, 7.60, -24.0), Vector3(0.08, 0.52, 15.2), false)
	k.call("bx", "sk.teal",    Vector3( 13.60, 7.60, -24.0), Vector3(0.08, 0.52, 15.2), false)
	k.call("bx", "sk.saffron", Vector3(-13.55, 7.94, -24.0), Vector3(0.12, 0.14, 15.2), false)
	k.call("bx", "sk.saffron", Vector3( 13.55, 7.94, -24.0), Vector3(0.12, 0.14, 15.2), false)
	k.call("bx", "sk.teal",    Vector3( -7.62, 7.60, -35.0), Vector3(0.08, 0.52,  5.2), false)
	k.call("bx", "sk.teal",    Vector3(  7.62, 7.60, -35.0), Vector3(0.08, 0.52,  5.2), false)
	# Monastic Silk-Brocade Thangka Wall Hangings in high nave & apse bays!
	Parts.monastic_thangka(k, Vector3(-13.58, 10.10, -26.8),  1.0, 1.65, 2.80)
	Parts.monastic_thangka(k, Vector3( 13.58, 10.10, -26.8), -1.0, 1.65, 2.80)
	Parts.monastic_thangka(k, Vector3( -7.62,  9.80, -35.0),  1.0, 1.50, 2.50)
	Parts.monastic_thangka(k, Vector3(  7.62,  9.80, -35.0), -1.0, 1.50, 2.50)

	# Deeply Recessed Carved Crimson, Teak, Silk-Brocade & Gilt Apse Sanctuary Reredos behind Four-Armed Flashing Eye Statue!
	k.call("bx", "sk.oxblood", Vector3( 0.0, 6.45, -37.46), Vector3(10.2, 8.10, 0.36), false)
	k.call("bx", "sk.carv.w",  Vector3( 0.0, 6.30, -37.29), Vector3( 7.6, 6.90, 0.12), false)
	k.call("bx", "sk.brocade", Vector3( 0.0, 6.20, -37.22), Vector3( 6.4, 5.80, 0.04), false)
	k.call("bx", "sk.gilt",    Vector3( 0.0, 10.56, -37.32), Vector3(10.8, 0.28, 0.56), false)
	k.call("bx", "sk.saffron", Vector3( 0.0, 10.86, -37.34), Vector3( 8.6, 0.24, 0.44), false)
	k.call("bx", "sk.teal",    Vector3( 0.0, 9.98, -37.22), Vector3( 9.2, 0.64, 0.14), false)
	for rx_r: float in [-4.6, 4.6]:
		k.call("bx",  "sk.oxblood", Vector3(rx_r, 3.00, -37.06), Vector3(0.86, 1.20, 0.86), true)
		k.call("cyl", "sk.gilt",    Vector3(rx_r, 6.80, -37.06), 0.26, 6.60, 12, true)
		k.call("bx",  "sk.saffron", Vector3(rx_r, 10.24, -37.06), Vector3(0.82, 0.30, 0.82), false)
	for rz_r: float in [4.2, 6.2, 8.2]:
		k.call("bx", "sk.band", Vector3(0.0, rz_r, -37.22), Vector3(8.4, 0.32, 0.08), false)

	# ---- 5. HERO CENTERPIECES: BATTLEFIELD OATH-STONE, FOUR-ARMED FLASHING EYE STATUE & WALLS OF THE FALLEN!
	var oath_n: Node3D = Parts.oath_stone(k, z, Vector3(SkPlan.OATH_STONE_XZ.x, 2.40, SkPlan.OATH_STONE_XZ.y), lmask)
	var statue_rig: Dictionary = Parts.flashing_eye_statue(k, z, Vector3(0.0, 2.40, -35.0), lmask)

	# Towering Walls of the Fallen flanking West & East walls (north & south of side portals!)
	Parts.wall_of_the_fallen(k, z, Vector3(-13.45, 2.40, -27.6),  1.0, 6.4, lmask)
	Parts.wall_of_the_fallen(k, z, Vector3( 13.45, 2.40, -26.8), -1.0, 4.8, lmask)
	Parts.wall_of_the_fallen(k, z, Vector3(-13.45, 2.40, -18.2),  1.0, 3.6, lmask)
	Parts.wall_of_the_fallen(k, z, Vector3( 13.45, 2.40, -18.2), -1.0, 3.6, lmask)

	# Crimson-ochre vigil runner carpets, saffron meditation cushions & low carved teak chant-book lecterns!
	k.call("bx", "sk.rug", Vector3(-4.2, 2.416, -24.0), Vector3(2.8, 0.022, 11.6), false)
	k.call("bx", "sk.rug", Vector3( 4.2, 2.416, -24.0), Vector3(2.8, 0.022, 11.6), false)
	for cz: float in [-19.4, -22.0, -24.6, -27.2]:
		for sx: float in [-4.2, 4.2]:
			k.call("bx", "sk.saffron.c", Vector3(sx, 2.48, cz), Vector3(0.92, 0.12, 0.78), false)
			# Low carved monsoon-teak chant lectern + open sacred folio directly before each vigil cushion!
			var lp_ch := Vector3(sx, 2.40, cz - 0.74)
			k.call("bx", "sk.teak",  lp_ch + Vector3(0.0, 0.19, 0.0), Vector3(0.62, 0.38, 0.30), true)
			k.call("bx", "sk.oak",   lp_ch + Vector3(0.0, 0.40, 0.0), Vector3(0.70, 0.04, 0.36), false)
			k.call("bx", "sk.parch", lp_ch + Vector3(0.0, 0.43, 0.0), Vector3(0.50, 0.03, 0.26), false)
	# Tiered butter-lamp offering stands & hammered copper ritual ewers framing the nave & apse sanctuary!
	Parts.offerings_stand(k, z, Vector3(-5.8, 2.40, -17.3), lmask)
	Parts.offerings_stand(k, z, Vector3( 5.8, 2.40, -17.3), lmask)
	Parts.offerings_stand(k, z, Vector3(-5.8, 2.40, -35.8), lmask)
	Parts.offerings_stand(k, z, Vector3( 5.8, 2.40, -35.8), lmask)
	for ew_x: float in [-5.8, 5.8]:
		var ew_p: Array[Vector2] = [Vector2(0.18, 0.00), Vector2(0.28, 0.24), Vector2(0.24, 0.54), Vector2(0.12, 0.72), Vector2(0.18, 0.84)]
		k.call("lathe_at", "sk.copper", Vector2(ew_x, -32.6), ew_p, 12, 2.40)
		k.k.call("sol_cyl", Vector3(ew_x, 2.40, -32.6), 0.28, 0.84)
	# Symmetrical Narthex disarmament threshold bronze offering bowls + rich articulated crimson/saffron threshold walls (Shot 05!)
	for d_sx: float in [-2.95, 2.95]:
		k.call("cyl", "sk.oxblood", Vector3(d_sx, 2.86, -15.32), 0.34, 0.92, 10, true)
		k.call("cyl", "sk.bronze.c",Vector3(d_sx, 3.16, -15.32), 0.36, 0.06, 12, false)
		k.call("cyl", "sk.brass",   Vector3(d_sx, 3.38, -15.32), 0.40, 0.12, 12, false)
		k.call("cyl", "sk.soot",    Vector3(d_sx, 3.44, -15.32), 0.30, 0.04, 10, false)
		k.call("cyl", "sk.ember",   Vector3(d_sx, 3.47, -15.32), 0.12, 0.04, 8, false)
		# Articulated warm crimson wall panels, saffron dado rail & glazed teal frieze lining Narthex inner face (z=-15.58)!
		k.call("bx", "sk.crimson", Vector3(d_sx, 4.46, -15.58), Vector3(1.66, 1.84, 0.06), false)
		k.call("bx", "sk.saffron", Vector3(d_sx, 3.52, -15.56), Vector3(1.76, 0.09, 0.10), false)
		k.call("bx", "sk.teal",    Vector3(d_sx, 5.14, -15.54), Vector3(1.64, 0.28, 0.08), false)
		k.call("bx", "sk.gilt",    Vector3(d_sx, 4.96, -15.54), Vector3(1.70, 0.06, 0.10), false)
	# Warm transverse cedar ceiling cross-beams & gilt molding catching Narthex lantern light (Shot 05!)
	for nz_cb: float in [-12.75, -14.00, -15.25]:
		k.call("bx", "sk.cedar",   Vector3(0.0, 5.38, nz_cb), Vector3(7.30, 0.18, 0.20), false)
		k.call("bx", "sk.saffron", Vector3(0.0, 5.27, nz_cb), Vector3(7.24, 0.05, 0.24), false)

	# ---- 6. CROSS-ZONE LINK #2: ANIMATED SOUTH CLERESTORY LOUVERS, CARVED LATTICE & REFINED VOLUMETRIC SUN-SHAFTS!
	# Anchored DIRECTLY at the 3 real South Clerestory stained-glass panes (recessed behind teak lattice mullions!)
	var louver_leaves: Array[Node3D] = []
	var sun_beams: Array[MeshInstance3D] = []
	var beam_mat: ShaderMaterial = Parts.volumetric_beam_mat(Color(1.00, 0.74, 0.38), 0.42)

	for wx: float in [-7.0, 0.0, 7.0]:
		var pw := 3.2 if wx != 0.0 else 4.0
		# Rich stained-glass panes recessed inside south wall behind multi-bar carved monsoon-teak lattice (NO '+' cross!)
		var pane := MeshInstance3D.new()
		var pbm := BoxMesh.new(); pbm.size = Vector3(pw, 3.4, 0.08)
		pane.mesh = pbm; pane.material_override = mats_ref.call("mat", "sk.glass.prism") as Material
		pane.position = Vector3(wx, 9.80, -15.96); pane.layers = lmask
		pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(pane)
		# Multi-bar carved monsoon-teak lattice grille framing the stained glass cleanly
		for m_i in 4:
			var mx_lat := wx + (float(m_i) - 1.5) * (pw * 0.22)
			k.call("bx", "sk.teak", Vector3(mx_lat, 9.75, -16.16), Vector3(0.08, 3.30, 0.12), false)
		for h_y: float in [8.85, 9.65, 10.45]:
			k.call("bx", "sk.cedar", Vector3(wx, h_y, -16.18), Vector3(pw - 0.16, 0.08, 0.10), false)
		# Pivoting dark-teak louvered shutters
		var luv := Node3D.new()
		luv.position = Vector3(wx, 9.80, -16.36)
		z.add_child(luv)
		for si in 5:
			var slat := MeshInstance3D.new()
			var sbm := BoxMesh.new(); sbm.size = Vector3(3.1 if wx != 0.0 else 3.9, 0.52, 0.07)
			slat.mesh = sbm; slat.material_override = mats_ref.call("mat", "sk.teak") as Material
			slat.position = Vector3(0.0, (float(si) - 2.0) * 0.62, 0.0); slat.layers = lmask
			luv.add_child(slat)
		louver_leaves.append(luv)
		# Refined narrow parallel volumetric sun-shafts raking onto Oath-Stone & runners (clear of camera 06!)
		var p_top := Vector3(wx, 9.65, -16.18)
		var p_bot := Vector3(wx * 0.72, 2.75, -21.85)
		var axis_v := p_top - p_bot
		var b_len := axis_v.length()
		var b_y := axis_v.normalized()
		var b_x := Vector3.RIGHT.cross(b_y)
		if b_x.length() < 0.01:
			b_x = Vector3.FORWARD.cross(b_y)
		b_x = b_x.normalized()
		var b_z := b_x.cross(b_y).normalized()
		var bm_mi := MeshInstance3D.new()
		var bcm := CylinderMesh.new()
		bcm.top_radius = 0.64 if wx == 0.0 else 0.48
		bcm.bottom_radius = 1.06 if wx == 0.0 else 0.80
		bcm.height = b_len
		bcm.radial_segments = 18
		bcm.cap_top = false; bcm.cap_bottom = false
		bm_mi.mesh = bcm; bm_mi.material_override = beam_mat
		bm_mi.transform = Transform3D(Basis(b_x, b_y, b_z), (p_top + p_bot) * 0.5)
		bm_mi.layers = lmask; bm_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if wx != 0.0:
			bm_mi.set_meta("hide_in_cross_cut", true)
		z.add_child(bm_mi); sun_beams.append(bm_mi)

	# ---- 7. Dramatic 3-Tier Dukhang & Narthex Lighting (6 active lamps within 25-lamp budget!)
	# 1 Shadowed Hero Clerestory Sun-Beam Lamp + 1 Warm Oath-Stone Cleft Accent + 1 Statue Altar Golden Key +
	# 2 Broad Nave/Fallen-Wall Crimson Chandeliers + 1 Dedicated Warm Oxblood Narthex Threshold Lamp (fixes Shot 05!)
	var clerestory_lamp: OmniLight3D = z.call("lamp", Vector3(0.0, 8.60, -19.6), Color(1.00, 0.72, 0.36), 7.4, 26.0, true)
	var oath_lamp: OmniLight3D = z.call("lamp", Vector3(0.0, 4.65, -20.8), Color(1.00, 0.78, 0.36), 5.0, 12.5, false)
	var altar_lamp: OmniLight3D = z.call("lamp", Vector3(0.0, 8.60, -32.2), Color(1.00, 0.78, 0.40), 7.4, 22.0, false)
	var narthex_lamp: OmniLight3D = z.call("lamp", Vector3(0.0, 4.44, -13.9), Color(1.00, 0.64, 0.26), 4.4, 13.5, false)
	Parts.hanging_lamp(z, Vector3(-4.2, 8.60, -22.0), 13.70, "sk.glow.crimson", "crimson")
	var ch_w: OmniLight3D = z.call("lamp", Vector3(-6.2, 7.60, -24.5), Color(1.00, 0.54, 0.22), 5.6, 22.0, false)
	Parts.hanging_lamp(z, Vector3( 4.2, 8.60, -22.0), 13.70, "sk.glow.crimson", "crimson")
	var ch_e: OmniLight3D = z.call("lamp", Vector3( 6.2, 7.60, -24.5), Color(1.00, 0.54, 0.22), 5.6, 22.0, false)
	# Three rhythmic Narthex bronze-cage temple lanterns (central boss lantern motivates narthex_lamp cleanly -> ZERO unmotivated hotspot!)
	Parts.hanging_lamp(z, Vector3( 0.00, 4.94, -13.9), 5.50, "sk.glow.crimson", "bronze")
	Parts.hanging_lamp(z, Vector3(-2.55, 4.86, -14.0), 5.50, "sk.glow.crimson", "bronze")
	Parts.hanging_lamp(z, Vector3( 2.55, 4.86, -14.0), 5.50, "sk.glow.crimson", "bronze")
	Parts.hanging_lamp(z, Vector3(-4.6, 8.40, -34.2), 13.70, "sk.glow.candle", "crimson")
	Parts.hanging_lamp(z, Vector3( 4.6, 8.40, -34.2), 13.70, "sk.glow.candle", "crimson")

	z.set_meta("dukhang_rig", {
		"louvers": louver_leaves,
		"beams": sun_beams,
		"beam_mat": beam_mat,
		"clerestory_lamp": clerestory_lamp,
		"oath_lamp": oath_lamp,
		"altar_lamp": altar_lamp,
		"narthex_lamp": narthex_lamp,
		"vigil_lamps": [ch_w, ch_e],
		"statue": statue_rig,
	})

	# ---- 8. Interactive Prompts ([E] & [Alt])
	z.call("u", "oath_stone", Vector3(0.0, 3.6, -19.8), "Lay palm on the Battlefield Oath-Stone of Sekriḍ", func() -> void:
		host.call("action_touch_oath_stone")
	, "use", {"shapes": [oath_n]})
	z.call("u", "flashing_eye_statue", Vector3(0.0, 3.6, -32.2), "Place a Copper Eye-Disc before the Four-Armed Flashing Eye Statue", func() -> void:
		host.call("action_offer_eye_disc")
	, "use", {"shapes": [statue_rig["root"]]})
	z.call("u", "wall_of_the_fallen", Vector3(-12.2, 3.8, -27.2), "Trace the carved syllabary bands on the Wall of the Fallen", func() -> void:
		host.call("action_read_fallen_wall")
	, "read")
