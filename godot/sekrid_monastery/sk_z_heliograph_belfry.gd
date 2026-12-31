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
	# Signal code-book desk & spare silvered speculum mirror storage rack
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
	# Four soaring corner Belfry canopy piers (embedded 4 cm into deck -> ZERO coplanar with parapet!)
	for px: float in [18.5, 31.5]:
		for pz: float in [4.5, 17.5]:
			k.call("bx", "sk.crimson", Vector3(px, 17.28, pz), Vector3(0.92, 5.04, 0.92), true)
			k.call("bx", "sk.saffron", Vector3(px, 19.64, pz), Vector3(1.10, 0.18, 1.10), false)
	k.call("bx", "sk.teak",     Vector3(25.0, 19.90, 11.0), Vector3(14.2, 0.30, 14.2), false)
	k.call("bx", "sk.eave.red", Vector3(25.0, 20.22, 11.0), Vector3(16.6, 0.36, 16.6), false)
	k.call("bx", "sk.eave.red", Vector3(25.0, 20.72, 11.0), Vector3(10.4, 0.44, 10.4), false)
	# Open-air cast-bronze Belfry Watch-Bell suspended right-side-up under a carved timber yoke + braided pull-rope!
	k.call("bx",  "sk.teak",     Vector3(25.0, 19.45, 11.0), Vector3(4.2, 0.28, 0.28), false)
	k.call("bx",  "sk.cedar",    Vector3(25.0, 18.92, 11.0), Vector3(1.16, 0.34, 0.38), false)
	k.call("cyl", "sk.bronze.c", Vector3(25.0, 19.16, 11.0), 0.055, 0.54, 8, false)
	var bell_p: Array[Vector2] = [Vector2(0.58, 0.00), Vector2(0.50, 0.16), Vector2(0.36, 0.56), Vector2(0.20, 0.78)]
	k.call("lathe_at", "sk.bronze.c", Vector2(25.0, 11.0), bell_p, 18, 17.90)
	k.call("cyl", "sk.bronze.d", Vector3(25.0, 17.88, 11.0), 0.10, 0.20, 10, false)
	# Braided hemp watch-bell pull rope dropping cleanly beside the clapper to chest height!
	k.call("cyl", "sk.reed",     Vector3(25.48, 17.20, 11.0), 0.024, 2.35, 8, false)
	k.call("cyl", "sk.brass",    Vector3(25.48, 15.98, 11.0), 0.065, 0.14, 10, false)

	# ---- 5. TWO LIVE ANIMATED SPECULUM HELIOGRAPH RIGS & CRIMSON SPYGLASS!
	# Inlaid brass azimuth compass ring around Rig #1 on the travertine deck (flush +1.5 cm proud -> ZERO coplanar!)
	var ring_p: Array[Vector2] = [Vector2(1.42, 0.00), Vector2(1.42, 0.032), Vector2(1.24, 0.032), Vector2(1.24, 0.00)]
	k.call("lathe_at", "sk.brass", Vector2(28.0, 7.6), ring_p, 24, 14.788)
	# Rig #1: Aimed NNE (yaw=2.76) straight over the open North parapet toward East Volcano Head House (sflasheye01)!
	var rig1: Dictionary = Parts.heliograph_rig(k, z, Vector3(28.0, 14.80, 7.6), 2.76, lmask)
	# Rig #2: Aimed South-Southwest across Lower Lake Qiblai toward Kirstabal & Gold Beacon!
	var rig2: Dictionary = Parts.heliograph_rig(k, z, Vector3(23.0, 14.80, 15.2), 0.35, lmask)
	# Crimson Speculum Lookout Spyglass overlooking Lower Lake Qiblai & Great Cataract plume!
	Parts.crimson_spyglass(k, z, Vector3(28.8, 14.80, 15.5), 0.55, lmask)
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
	z.call("u", "crimson_spyglass", Vector3(28.2, 16.2, 14.8), "Sight Lower Lake Qiblai & Great Cataract through Spyglass", func() -> void:
		host.call("action_use_spyglass")
	, "look")
