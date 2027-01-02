extends RefCounted
## ZONE VI: heliograph_belfry — SOARING SPECULUM HELIOGRAPH BELFRY & WATCH CROWN (+7.2 m / +14.8 m)!
## Houses:
##   - Solid battered Crimson-and-Whitewash Tower Masonry Base (y = 0.0 -> +7.2 m, cleanly bridging
##     above crypt_east_ascent_stair so the tower rises solidly from the ground!)
##   - Watch-Keepers' Signal Log Landing (+7.2 m, vaulted 7.1 m chamber with code-books & mirror racks)
##   - Three-Flight Belfry Tower Switchback Ascent Stair (+7.2 m -> +14.8 m, 48 risers <= 16.0 cm!)
##   - Open +14.8 m Speculum Heliograph Belfry Deck clearing ALL monastic gables (eye +16.4 m > +14.4 m crest!):
##       * Rig #1 — East Volcano Head-House Line (sflasheye01, Cross-Zone Link #1 with real distant return glint!)
##       * Rig #2 — Kirstabal & Gold Beacon Night-Line Liaison
##       * Crimson Speculum Spyglass overlooking shimmering Lower Lake Qiblai & Great Cataract plume
##       * Hanging Cast-Bronze Belfry Watch-Bell!

const Parts := preload("res://sekrid_monastery/sk_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. SOLID GROUNDED TOWER BASE MASONRY (y = 0.00..+6.88 m; clears crypt_east_ascent_stair & +7.05 landing!)
	# East solid masonry pier beside crypt_east_ascent_stair (X[26..32], Z[6..18], y=0..6.88)
	k.call("bx", "sk.oxblood", Vector3(29.0, 1.80, 12.0), Vector3(6.0, 3.60, 12.0), true)
	k.call("bx", "sk.lime",    Vector3(29.0, 5.24, 12.0), Vector3(6.0, 3.28, 12.0), true)
	# Solid masonry drum directly above crypt_east_ascent_stair ceiling (+3.42..+6.88 m, inset 0.06 off x=18.00!)
	k.call("bx", "sk.lime",    Vector3(22.04, 5.15, 12.0), Vector3(7.92, 3.46, 12.0), true)
	# Grounded solid foundation tower beneath belfry_ascent_stair (X[32..38], Z[4..18], y=0..6.88 -> below +7.05 floor!)
	k.call("bx", "sk.oxblood", Vector3(35.0, 1.80, 11.0), Vector3(6.0, 3.60, 14.0), true)
	k.call("bx", "sk.crimson", Vector3(35.0, 5.24, 11.0), Vector3(6.0, 3.28, 14.0), true)

	# ---- 2. WATCH-KEEPERS' SIGNAL LOG LANDING (+7.20 m .. +14.30 m, h = 7.1 m!)
	k.call("bx", "sk.trav", Vector3(25.0, 7.05, 11.0), Vector3(14.0, 0.30, 14.0), true)
	# Owns z = +4.0 doorway from Pilgrim Dormitory at x = +25.0!
	k.call("wall", "sk.crimson", Vector3(18.0, 7.2,  4.0), Vector3(32.0, 7.2,  4.0), 7.1, 0.65, [
		{"u": 7.0, "w": 3.2, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.crimson", Vector3(18.0, 7.2, 18.0), Vector3(32.0, 7.2, 18.0), 7.1, 0.65, [
		{"u": 7.0, "w": 3.2, "y": 1.35, "h": 3.40, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.crimson", Vector3(18.0, 7.2,  4.0), Vector3(18.0, 7.2, 18.0), 7.1, 0.65, [
		{"u": 7.0, "w": 3.0, "y": 1.35, "h": 3.20, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.crimson", Vector3(32.0, 7.2,  4.0), Vector3(32.0, 7.2, 18.0), 7.1, 0.65, [
		{"u": 7.0, "w": 2.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	# Solid corner quoin piers sealing Signal Landing outer wall corners seamlessly (eliminates SW corner seam in Shot 01!)
	for qc_b: Vector3 in [Vector3(18.0, 10.74, 18.0), Vector3(32.0, 10.74, 18.0), Vector3(18.0, 10.74, 4.0)]:
		k.call("bx", "sk.crimson", qc_b, Vector3(0.86, 7.08, 0.86), true)
	# Signal code-book desk, spare speculum mirror rack, warm dado & tall carved map backdrop visible through south window (Shot 01!)
	k.call("bx", "sk.oxblood", Vector3(25.0, 7.74, 4.42), Vector3(13.2, 1.08, 0.14), false)
	k.call("bx", "sk.saffron", Vector3(25.0, 8.32, 4.45), Vector3(13.2, 0.08, 0.16), false)
	k.call("bx", "sk.teak",    Vector3(25.0, 10.60, 4.48), Vector3(5.6, 2.80, 0.16), false)
	k.call("bx", "sk.parch",   Vector3(25.0, 10.60, 4.58), Vector3(5.0, 2.30, 0.05), false)
	k.call("bx", "sk.lake",    Vector3(24.6, 10.20, 4.62), Vector3(2.8, 0.90, 0.04), false)
	k.call("bx", "sk.gilt",    Vector3(25.0, 12.06, 4.52), Vector3(5.8, 0.12, 0.20), false)
	for bz_sl: float in [7.5, 11.0, 14.5]:
		Parts.corbelled_beam(k, Vector3(25.0, 14.04, bz_sl), 13.1, true, "sk.cedar", "sk.teak")
	Parts.writing_desk(k, Vector3(23.5, 7.20, 14.5), 2.8)
	Parts.tally_cord_rack(k, Vector3(21.5, 7.20, 4.65), 3.6)
	for si in 3:
		k.call("cyl", "sk.speculum", Vector3(19.6, 7.80 + float(si) * 0.56, 15.8), 0.34, 0.06, 16, false)

	# ---- 3. SOLID 0.50 m BELFRY DECK SLAB (+14.30 .. +14.80 m) & THREE-FLIGHT ASCENT STAIRWELL!
	k.call("bx", "sk.trav", Vector3(25.0, 14.55, 11.0), Vector3(14.6, 0.50, 14.6), true)
	k.call("bx", "sk.saffron", Vector3(25.0, 14.34, 18.42), Vector3(15.2, 0.24, 0.32), false)
	k.call("bx", "sk.saffron", Vector3(25.0, 14.34,  3.58), Vector3(15.2, 0.24, 0.32), false)
	k.call("bx", "sk.saffron", Vector3(17.58, 14.34, 11.0), Vector3(0.32, 0.24, 15.2), false)
	k.call("bx", "sk.teal",    Vector3(25.0, 13.85, 18.38), Vector3(14.4, 0.52, 0.14), false)
	k.call("bx", "sk.teal",    Vector3(17.62, 13.85, 11.0), Vector3(0.14, 0.52, 14.4), false)

	# Belfry Ascent Stairwell (X[32..38], Z[4..18], y = +7.20 -> +14.80 m, 48 risers <= 16.0 cm!)
	k.call("bx", "sk.sand", Vector3(35.0, 7.05, 11.0), Vector3(6.0, 0.30, 14.0), true)
	k.call("wall", "sk.crimson", Vector3(38.0, 7.2,  4.0), Vector3(38.0, 7.2, 18.0), 12.4, 0.65, [
		{"u": 7.0, "w": 2.4, "y": 3.2, "h": 2.6, "orders": 1, "head": "point"},
		{"u": 7.0, "w": 2.4, "y": 8.2, "h": 2.6, "orders": 1, "head": "point"},
	])
	# Opaque inner pier cores strictly clear of East Stairwell windows (z=9.8..12.2) sealing 1px T-junction specks!
	k.call("bx", "sk.crimson", Vector3(38.0, 13.40,  6.80), Vector3(0.18, 12.2, 5.20), false)
	k.call("bx", "sk.crimson", Vector3(38.0, 13.40, 15.20), Vector3(0.18, 12.2, 5.20), false)
	k.call("wall", "sk.crimson", Vector3(32.0, 7.2, 18.0), Vector3(38.0, 7.2, 18.0), 12.4, 0.65, [
		{"u": 3.0, "w": 2.2, "y": 8.2, "h": 2.4, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.crimson", Vector3(32.0, 7.2,  4.0), Vector3(38.0, 7.2,  4.0), 12.4, 0.65, [])
	k.call("wall", "sk.crimson", Vector3(32.0, 14.8, 4.0), Vector3(32.0, 14.8, 18.0), 4.8, 0.60, [
		{"u": 7.0, "w": 2.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("bx", "sk.teak",     Vector3(35.0, 19.72, 11.0), Vector3(6.6, 0.24, 14.6), true)
	k.call("bx", "sk.eave.red", Vector3(35.0, 19.98, 11.0), Vector3(7.4, 0.26, 15.4), false)

	# Flight 1 (West lane x=33.5): climbs South z=11.4 -> z=15.8 (+7.20 -> +9.60 m, 15 risers @ 16.0 cm!)
	k.call("stair_flight", "sk.sand", Vector3(33.5, 7.20, 11.40), Vector3(33.5, 9.60, 15.80), 2.5, 15)
	# Landing 1 (South z=15.8..17.6, y=+9.60 m)
	k.call("bx", "sk.sand", Vector3(35.0, 9.46, 16.70), Vector3(5.6, 0.28, 2.0), true)
	k.call("bx", "sk.teak", Vector3(36.5, 8.30, 16.70), Vector3(0.46, 2.20, 0.46), true)
	# Flight 2 (East lane x=36.5): climbs North z=15.8 -> z=8.3 (+9.60 -> +13.60 m, 25 risers @ 16.0 cm!)
	k.call("stair_flight", "sk.sand", Vector3(36.5, 9.60, 15.80), Vector3(36.5, 13.60, 8.30), 2.5, 25)
	# Landing 2 (North z=4.3..8.3, y=+13.60 m)
	k.call("bx", "sk.sand", Vector3(35.0, 13.46, 6.30), Vector3(5.6, 0.28, 4.1), true)
	k.call("bx", "sk.teak", Vector3(33.5, 10.30, 5.40), Vector3(0.48, 6.10, 0.48), true)
	k.call("bx", "sk.teak", Vector3(36.5, 10.30, 5.40), Vector3(0.48, 6.10, 0.48), true)
	# Flight 3 (West lane x=33.5): climbs South z=8.3 -> z=10.7 (+13.60 -> +14.80 m, 8 risers @ 15.0 cm!)
	k.call("stair_flight", "sk.sand", Vector3(33.5, 13.60, 8.30), Vector3(33.5, 14.80, 10.70), 2.5, 8)
	# Top Belfry Deck Landing (x=32.32..35.00, z=10.6..12.6, y=+14.80 m; flush beside x=32.30 deck -> ZERO overlap!)
	k.call("bx", "sk.sand", Vector3(33.66, 14.66, 11.60), Vector3(2.68, 0.28, 2.20), true)
	k.call("bx", "sk.teak", Vector3(34.8, 15.32, 11.60), Vector3(0.22, 1.04, 2.20), true)
	k.call("bx", "sk.teak", Vector3(33.66, 15.32, 12.62), Vector3(2.60, 1.04, 0.22), true)

	# ---- 4. OPEN +14.8 m SPECULUM HELIOGRAPH BELFRY DECK (360° UNOBSTRUCTED SIGNAL PANORAMA!)
	# Protective crimson-and-saffron perimeter parapets (embedded 2 cm into deck -> ZERO coplanar!)
	k.call("bx", "sk.oxblood", Vector3(25.0, 15.35, 18.0), Vector3(14.0, 1.14, 0.56), true)
	k.call("bx", "sk.oxblood", Vector3(25.0, 15.35,  4.0), Vector3(14.0, 1.14, 0.56), true)
	k.call("bx", "sk.oxblood", Vector3(18.0, 15.35, 11.0), Vector3( 0.56, 1.14, 14.0), true)
	k.call("bx", "sk.saffron", Vector3(25.0, 15.96, 18.0), Vector3(14.2, 0.10, 0.68), false)
	k.call("bx", "sk.saffron", Vector3(25.0, 15.96,  4.0), Vector3(14.2, 0.10, 0.68), false)
	k.call("bx", "sk.saffron", Vector3(18.0, 15.96, 11.0), Vector3( 0.68, 0.10, 14.2), false)
	# Four soaring corner Belfry canopy piers with carved teak perimeter tie-beams, rafters & corner knee-braces!
	for px: float in [18.5, 31.5]:
		for pz: float in [4.5, 17.5]:
			k.call("bx", "sk.crimson", Vector3(px, 17.28, pz), Vector3(0.92, 5.04, 0.92), true)
			k.call("bx", "sk.saffron", Vector3(px, 19.64, pz), Vector3(1.10, 0.18, 1.10), false)
			var sx_in := 1.0 if px < 25.0 else -1.0
			var sz_in := 1.0 if pz < 11.0 else -1.0
			k.call("bx", "sk.teak", Vector3(px + sx_in * 0.72, 19.16, pz), Vector3(0.96, 0.24, 0.28), false)
			k.call("bx", "sk.teak", Vector3(px, 19.16, pz + sz_in * 0.72), Vector3(0.28, 0.24, 0.96), false)
	# Exposed carved monsoon-cedar perimeter tie-beams, crossed painted coffer beams, warm oak ceiling boards & gilded roof boss (fixes flat charcoal ceiling in Shot 15!)
	k.call("bx", "sk.cedar",   Vector3(25.0, 19.52,  4.5), Vector3(12.4, 0.34, 0.32), false)
	k.call("bx", "sk.cedar",   Vector3(25.0, 19.52, 17.5), Vector3(12.4, 0.34, 0.32), false)
	k.call("bx", "sk.cedar",   Vector3(18.5, 19.52, 11.0), Vector3(0.32, 0.34, 12.4), false)
	k.call("bx", "sk.cedar",   Vector3(31.5, 19.52, 11.0), Vector3(0.32, 0.34, 12.4), false)
	k.call("bx", "sk.saffron", Vector3(25.0, 19.34,  4.5), Vector3(12.2, 0.06, 0.36), false)
	k.call("bx", "sk.saffron", Vector3(25.0, 19.34, 17.5), Vector3(12.2, 0.06, 0.36), false)
	k.call("bx", "sk.saffron", Vector3(18.5, 19.34, 11.0), Vector3(0.36, 0.06, 12.2), false)
	k.call("bx", "sk.saffron", Vector3(31.5, 19.34, 11.0), Vector3(0.36, 0.06, 12.2), false)
	for rz_bf: float in [7.7, 11.0, 14.3]:
		Parts.corbelled_beam(k, Vector3(25.0, 19.52, rz_bf), 12.8, true, "sk.cedar", "sk.teak")
	for rx_bf: float in [21.7, 25.0, 28.3]:
		k.call("bx", "sk.cedar",   Vector3(rx_bf, 19.62, 11.0), Vector3(0.24, 0.24, 12.8), false)
		k.call("bx", "sk.saffron", Vector3(rx_bf, 19.48, 11.0), Vector3(0.28, 0.05, 12.6), false)
	# Central gilded solar ceiling boss medallion crowning the coffered Belfry canopy
	k.call("cyl", "sk.gilt",     Vector3(25.0, 19.68, 11.0), 0.72, 0.08, 16, false)
	k.call("cyl", "sk.bronze.c", Vector3(25.0, 19.62, 11.0), 0.44, 0.08, 14, false)
	k.call("bx",  "sk.oak",      Vector3(25.0, 19.90, 11.0), Vector3(14.2, 0.30, 14.2), false)
	k.call("bx",  "sk.eave.red", Vector3(25.0, 20.22, 11.0), Vector3(16.6, 0.36, 16.6), false)
	k.call("bx",  "sk.eave.red", Vector3(25.0, 20.72, 11.0), Vector3(10.4, 0.44, 10.4), false)
	# Cast-bronze wind-vane finial perched cleanly at the NE Belfry parapet corner (31.5, 16.0, 4.5)
	k.call("cyl", "sk.bronze.d", Vector3(31.0, 16.60, 4.28), 0.032, 1.30, 8, false)
	k.call("bx",  "sk.gilt",     Vector3(31.0, 17.22, 4.28), Vector3(0.68, 0.14, 0.04), false)

	# GROUNDED CARVED MONSOON-TEAK A-FRAME BELL-YOKE TRUSS BAY ON WEST DECK (20.2, 14.80, 7.6) — FIXES P0-7!
	# Completely clear of Rig #1 sightline (x=28.0, z=7.6) AND leaves 1.80 m open air beneath Belfry canopy!
	var bell_base := Vector3(20.2, 14.80, 7.6)
	for sz_tr: float in [-0.94, 0.94]:
		k.call("bx", "sk.basalt.d", bell_base + Vector3(0.0, 0.18, sz_tr), Vector3(0.56, 0.38, 0.56), true)
		k.call("bx", "sk.teak",     bell_base + Vector3(0.0, 1.66, sz_tr), Vector3(0.24, 2.74, 0.24), true)
		k.call("bx", "sk.cedar",    bell_base + Vector3(0.0, 2.58, sz_tr * 0.62), Vector3(0.20, 0.22, 0.72), false)
	k.call("bx",  "sk.teak",     bell_base + Vector3(0.0, 3.06, 0.0), Vector3(0.32, 0.28, 2.32), false) # Heavy headstock crossbeam
	k.call("bx",  "sk.cedar",    bell_base + Vector3(0.0, 2.74, 0.0), Vector3(0.38, 0.32, 1.12), false) # Bell-yoke rocker
	k.call("bx",  "sk.bronze.c", bell_base + Vector3(0.0, 2.74, 0.0), Vector3(0.42, 0.10, 1.18), false) # Cast-bronze yoke strap
	k.call("cyl", "sk.bronze.c", bell_base + Vector3(0.0, 2.48, 0.0), 0.055, 0.42, 8, false)
	var bell_p: Array[Vector2] = [Vector2(0.56, 0.00), Vector2(0.48, 0.16), Vector2(0.34, 0.54), Vector2(0.20, 0.76)]
	k.call("lathe_at", "sk.bronze.c", Vector2(bell_base.x, bell_base.z), bell_p, 18, bell_base.y + 1.62)
	k.call("cyl", "sk.bronze.d", bell_base + Vector3(0.0, 1.60, 0.0), 0.095, 0.20, 10, false)
	# Braided hemp pull-rope tied off cleanly on a brass cleat on the south truss upright!
	k.call("cyl", "sk.reed",  bell_base + Vector3(0.0, 1.62, 0.58), 0.024, 1.72, 8, false)
	k.call("bx",  "sk.brass", bell_base + Vector3(0.14, 1.18, 0.84), Vector3(0.06, 0.16, 0.24), false)

	# Lived-in Belfry Watch Deck Clutter (inlaid sandstone/brass sighting mat + compass medallion, Signal Log Lectern, shutter rack, watch brazier, spyglass & transit crates!)
	k.call("bx",  "sk.sand",     Vector3(25.2, 14.812, 11.2), Vector3(4.6, 0.018, 6.2), false)
	k.call("bx",  "sk.bronze.d", Vector3(25.2, 14.826, 11.2), Vector3(4.4, 0.010, 0.12), false)
	var cr_p: Array[Vector2] = [Vector2(1.04, 0.00), Vector2(1.04, 0.036), Vector2(0.84, 0.036), Vector2(0.84, 0.00)]
	k.call("lathe_at", "sk.bronze.c", Vector2(25.2, 11.2), cr_p, 16, 14.796)
	# Carved Monsoon-Teak Signal Log Lectern & Brass Code-Slate Holder right beside Rig #1 (clearly framed in Shot 15!)
	var sl_p := Vector3(24.6, 14.80, 6.0)
	k.call("bx", "sk.basalt.d", sl_p + Vector3(0.0, 0.10, 0.0), Vector3(0.74, 0.20, 0.56), true)
	k.call("bx", "sk.teak",     sl_p + Vector3(0.0, 0.62, 0.0), Vector3(0.56, 0.88, 0.36), true)
	k.call("bx", "sk.cedar",    sl_p + Vector3(0.0, 1.12, 0.0), Vector3(0.92, 0.08, 0.66), false)
	k.call("bx", "sk.parch",    sl_p + Vector3(-0.14, 1.18, 0.0), Vector3(0.46, 0.04, 0.42), false)
	k.call("bx", "sk.brass",    sl_p + Vector3( 0.24, 1.19, 0.0), Vector3(0.18, 0.05, 0.34), false)
	# Spare Speculum Shutter-Slat & Signal Mirror Timber Rack against East Stairwell wall (visible on right of Shot 15!)
	k.call("bx", "sk.teak",     Vector3(31.25, 15.00, 8.8), Vector3(0.68, 0.40, 2.20), true)
	k.call("bx", "sk.cedar",    Vector3(31.42, 15.86, 8.8), Vector3(0.24, 1.48, 2.08), false)
	for sh_k in 3:
		var kz := 8.15 + float(sh_k) * 0.65
		k.call("bx",  "sk.brass",    Vector3(31.28, 15.96, kz), Vector3(0.08, 0.78, 0.46), false)
		k.call("cyl", "sk.speculum", Vector3(31.18, 15.46, kz), 0.20, 0.05, 14, false)
	# Grounded Cast-Bronze Lookout Brazier, Signal Shutter Crates & Brass Code-Chest framing the foreground deck (Shot 15!)
	Parts.bronze_tripod_brazier(k, z, Vector3(23.1, 14.80, 7.2), lmask)
	k.call("bx",  "sk.cedar",    Vector3(27.5, 15.08, 11.4), Vector3(1.12, 0.56, 0.74), true)
	k.call("bx",  "sk.brass",    Vector3(27.5, 15.38, 11.4), Vector3(1.16, 0.05, 0.78), false)
	k.call("bx",  "sk.oak",      Vector3(27.7, 15.56, 11.5), Vector3(0.66, 0.34, 0.52), false)
	k.call("cyl", "sk.speculum", Vector3(27.2, 15.43, 11.3), 0.24, 0.04, 14, false)
	# Watchman's lookout bench, rainwater clay jar & brass code chest on Belfry deck!
	Parts.legged_bench(k, Vector3(23.8, 14.80, 9.2), 2.4, true)
	k.call("cyl", "sk.terra", Vector3(21.6, 15.16, 4.9), 0.24, 0.72, 12, true)
	k.call("cyl", "sk.brass", Vector3(21.6, 15.54, 4.9), 0.16, 0.05, 10, false)
	Parts.archival_chest(k, Vector3(20.6, 14.80, 13.2), "sk.teak", "sk.brass")
	k.call("bx",  "sk.cedar",    Vector3(26.2, 15.10, 16.5), Vector3(1.24, 0.60, 0.78), true)
	k.call("cyl", "sk.speculum", Vector3(26.2, 15.44, 16.5), 0.30, 0.05, 16, false)
	Parts.legged_bench(k, Vector3(19.3, 14.80, 11.2), 2.4, true)

	# ---- 5. TWO LIVE ANIMATED SPECULUM HELIOGRAPH RIGS & CRIMSON SPYGLASS!
	# Inlaid brass azimuth compass ring around Rig #1 on the travertine deck (flush +1.5 cm proud -> ZERO coplanar!)
	var ring_p: Array[Vector2] = [Vector2(1.42, 0.00), Vector2(1.42, 0.032), Vector2(1.24, 0.032), Vector2(1.24, 0.00)]
	k.call("lathe_at", "sk.brass", Vector2(28.0, 7.6), ring_p, 24, 14.788)
	# Rig #1: Aimed NNE (yaw=2.76) straight over the open North parapet toward East Volcano Head House (sflasheye01)!
	var rig1: Dictionary = Parts.heliograph_rig(k, z, Vector3(28.0, 14.80, 7.6), 2.76, lmask)
	# Rig #2: Aimed South-Southwest across Lower Lake Qiblai toward Kirstabal & Gold Beacon!
	var rig2: Dictionary = Parts.heliograph_rig(k, z, Vector3(23.0, 14.80, 15.2), 0.35, lmask)
	# Crimson Speculum Lookout Spyglass positioned cleanly in view on Belfry deck overlooking East Volcano & Lake Qiblai!
	Parts.crimson_spyglass(k, z, Vector3(26.3, 14.80, 9.6), 2.55, lmask)
	# Pure numeric compass bearing plaques on Belfry parapets (ZERO English!)
	Parts.num_plaque(z, Vector3(28.5, 16.08, 4.32),  Vector3(0.0,   0.0, 0.0), "80",  lmask)
	Parts.num_plaque(z, Vector3(23.0, 16.08, 17.68), Vector3(0.0, 180.0, 0.0), "195", lmask)

	# ---- 6. Signal Log Landing Lantern (1 lamp within budget; open deck uses tropical sky!)
	Parts.hanging_lamp(z, Vector3(25.0, 12.60, 11.0), 14.28, "sk.glow.candle", "crimson")
	z.call("lamp", Vector3(25.0, 12.40, 11.0), Color(1.00, 0.72, 0.34), 6.2, 20.0, true)

	z.set_meta("belfry_rig", {
		"rig1": rig1,
		"rig2": rig2,
	})

	# ---- 7. Interactive Prompts ([E] & [Alt])
	z.call("u", "heliograph_volcano", Vector3(27.5, 16.2, 8.6), "Flash 3-Pulse Signal on East Volcano Speculum Heliograph", func() -> void:
		host.call("action_flash_volcano_heliograph")
	, "use", {"shapes": [rig1["pivot"]]})
	z.call("u", "heliograph_beacon", Vector3(23.0, 16.2, 14.2), "Signal Kirstabal & Gold Beacon Liaison on South Heliograph", func() -> void:
		host.call("action_flash_beacon_heliograph")
	, "use", {"shapes": [rig2["pivot"]]})
	z.call("u", "crimson_spyglass", Vector3(26.0, 16.2, 10.4), "Sight Lower Lake Qiblai & Great Cataract through Spyglass", func() -> void:
		host.call("action_use_spyglass")
	, "look")
