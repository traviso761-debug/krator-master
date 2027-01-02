extends RefCounted
## ZONE V: scriptorium_monastery — ABBOT'S TEA CLOISTER, SPECULUM MIRROR-POLISHING WORKSHOP,
## MONASTIC BUTTER-TEA KITCHEN & REFECTORY (+2.4 m), EAST STAIRWELL & UPPER PILGRIM DORMITORY (+7.2 m)!
## Houses:
##   - Abbot's sunlit monsoon Tea Cloister & Audience Verandah (Gate sekrid.oath_stone_night_vigil!)
##   - Speculum Mirror-Polishing Bench (Cross-Zone Link #3 -> burnish silver-tin mirror disc!)
##   - Knotted Tally-Cord Scriptorium & Abbot's Crimson Dispatch Trade Chest (KMoney wares!)
##   - Monastic Kitchen Hearth with copper cauldron, coopered butter-tea churns & teak refectory tables!
##   - Solid 0.50 m slab separating +2.4 m ground floor (ceiling +6.7 m) from +7.2 m Upper Pilgrim Dormitory
##     & Badgir Breeze Gallery overlooking the sunlit Rayed-Eye Quadrangle!
## Split cleanly across z = -22.0 for airtight E-W Transverse Section Cut (Shot 20)!

const Parts := preload("res://sekrid_monastery/sk_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Ground Floor Slabs at y = +2.40 m (split cleanly at z = -22.0 across mirror_workshop!)
	k.call("bx", "sk.trav", Vector3(25.0, 1.70,  -5.0), Vector3(14.0, 1.40, 22.0), true)
	k.call("bx", "sk.trav", Vector3(23.0, 1.70, -19.0), Vector3(18.0, 1.40,  6.0), true)
	k.call("bx", "sk.trav", Vector3(23.0, 1.70, -25.0), Vector3(18.0, 1.40,  6.0), true)
	k.call("bx", "sk.sand", Vector3(23.0, 1.70, -33.0), Vector3(18.0, 1.40, 10.0), true)
	k.call("bx", "sk.sand", Vector3(35.0, 1.70,  -6.0), Vector3( 6.0, 1.40, 20.0), true)
	# Continuous bedrock poché beneath Zone V ground floor (clear of beacon_liaison_alcove X[14..22] Z[-6..+6]!)
	k.call("bx", "sk.poche", Vector3(23.0, -1.70, -22.0), Vector3(18.0, 5.40, 12.4), false)
	k.call("bx", "sk.poche", Vector3(23.0, -1.70, -33.0), Vector3(18.0, 5.40, 10.0), false)
	k.call("bx", "sk.poche", Vector3(27.0, -1.70,  -5.0), Vector3(10.0, 5.40, 22.0), false)
	k.call("bx", "sk.poche", Vector3(35.0, -1.70,  -6.0), Vector3( 6.0, 5.40, 20.0), false)
	k.call("bx", "sk.poche", Vector3(23.0,  1.68, -21.98), Vector3(17.8, 1.32, 0.14), false)

	# ---- 2. Ground Floor Perimeter & Partition Walls (y = 2.4..6.7 m -> h = 4.3 m; 0.50 m slab under +7.2 m!)
	# South wall of abbot_tea_cloister (z = +6.0, x = +18..+32)
	k.call("wall", "sk.lime", Vector3(18.0, 2.4,   6.0), Vector3(32.0, 2.4,   6.0), 4.3, 0.60, [])
	# Upper fascia strip over Zone II Kora East roof (x = +18.0, y = 6.02..6.70)
	k.call("bx",   "sk.lime", Vector3(18.0, 6.36, -5.0), Vector3(0.60, 0.68, 22.0), true)
	# Partition between abbot_tea_cloister & mirror_workshop (owns z = -16.0, x = +14..+32!)
	k.call("wall", "sk.lime", Vector3(14.0, 2.4, -16.0), Vector3(32.0, 2.4, -16.0), 4.3, 0.60, [
		{"u": 10.0, "w": 3.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	# Partition between mirror_workshop & butter_tea_refectory (z = -28.0, x = +14..+32)
	k.call("wall", "sk.lime", Vector3(14.0, 2.4, -28.0), Vector3(32.0, 2.4, -28.0), 4.3, 0.60, [
		{"u": 10.0, "w": 3.2, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	# Close short west side of butter_tea_refectory (x = +14.0, z = -38..-32; Zone III owns z=-32..-16!)
	k.call("wall", "sk.lime", Vector3(14.0, 2.4, -38.0), Vector3(14.0, 2.4, -32.0), 4.3, 0.60, [])
	# North exterior wall of butter_tea_refectory (z = -38.0, x = +14..+32) with monsoon breeze windows!
	k.call("wall", "sk.crimson", Vector3(14.0, 2.4, -38.0), Vector3(32.0, 2.4, -38.0), 4.3, 0.65, [
		{"u":  5.0, "w": 2.4, "y": 1.25, "h": 2.00, "orders": 1, "head": "point"},
		{"u": 13.0, "w": 2.4, "y": 1.25, "h": 2.00, "orders": 1, "head": "point"},
	])
	# Pierced teak lattice screens in the refectory's two north windows (they look straight onto the wadi crag)
	for wx: float in [19.0, 27.0]:
		for bi in 5:
			k.call("bx", "sk.teak", Vector3(wx - 0.80 + float(bi) * 0.40, 4.33, -38.0), Vector3(0.06, 1.46, 0.09), false)
		for hy: float in [4.02, 4.52, 5.00]:
			k.call("bx", "sk.cedar", Vector3(wx, hy, -38.01), Vector3(2.30, 0.05, 0.07), false)
	# East wall separating Tea Cloister & Workshop from East Stairwell & hillside (x = +32.0, z = -38..+6)
	k.call("wall", "sk.crimson", Vector3(32.0, 2.4, -38.0), Vector3(32.0, 2.4, -16.0), 4.3, 0.65, [
		{"u":  5.0, "w": 2.4, "y": 1.25, "h": 2.00, "orders": 1, "head": "point"},
		{"u": 16.0, "w": 2.4, "y": 1.25, "h": 2.00, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.lime", Vector3(32.0, 2.4, -16.0), Vector3(32.0, 2.4, 6.0), 4.3, 0.60, [
		{"u": 10.0, "w": 2.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	k.call("bx", "sk.poche", Vector3(32.0, 3.02, -21.98), Vector3(0.46, 1.20, 0.14), false)
	k.call("bx", "sk.poche", Vector3(32.0, 6.18, -21.98), Vector3(0.46, 0.96, 0.14), false)

	# ---- 3. Solid 0.50 m Floor/Ceiling Slab at y = +6.70..+7.20 m (supports Upper Pilgrim Dormitory!)
	# Split cleanly at z = -22.0 for airtight E-W section cut (Shot 20)!
	k.call("bx", "sk.teak", Vector3(25.0, 6.95,  -6.0), Vector3(14.4, 0.50, 24.4), true)
	k.call("bx", "sk.teak", Vector3(23.0, 6.95, -19.0), Vector3(18.4, 0.50,  6.0), true)
	k.call("bx", "sk.teak", Vector3(23.0, 6.95, -25.0), Vector3(18.4, 0.50,  6.0), true)
	k.call("bx", "sk.poche", Vector3(23.0, 6.95, -21.98), Vector3(18.0, 0.42, 0.14), false)
	# Refectory roof (single-storey wing north of Dormitory: z = -38..-28, y = +6.70 m + red monsoon eaves!)
	k.call("bx", "sk.teak",     Vector3(23.0, 6.82, -33.0), Vector3(18.4, 0.24, 10.4), true)
	k.call("bx", "sk.eave.red", Vector3(23.2, 7.08, -33.0), Vector3(19.6, 0.26, 11.4), false)
	# Low red-tiled eave skirt covering x = +14..+18 west of Upper Dormitory (z = -28..-16, y = +7.26 m)
	k.call("bx", "sk.eave.red", Vector3(16.0, 7.32, -22.0), Vector3(4.2, 0.22, 12.2), false)

	# ---- 4. EAST MONASTIC SWITCHBACK STAIRWELL (X[32..38], Z[-16..+4], +2.40 -> +7.20 m, 30 risers!)
	k.call("wall", "sk.crimson", Vector3(38.0, 2.4, -16.0), Vector3(38.0, 2.4,  4.0), 9.0, 0.65, [
		{"u": 10.0, "w": 2.2, "y": 4.2, "h": 2.6, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.crimson", Vector3(32.0, 2.4, -16.0), Vector3(38.0, 2.4, -16.0), 9.0, 0.60, [])
	k.call("wall", "sk.crimson", Vector3(32.0, 2.4,   4.0), Vector3(38.0, 2.4,   4.0), 9.0, 0.60, [])
	k.call("bx", "sk.teak",     Vector3(35.0, 11.52, -6.0), Vector3(6.6, 0.24, 20.6), true)
	k.call("bx", "sk.eave.red", Vector3(35.0, 11.78, -6.0), Vector3(7.4, 0.26, 21.4), false)
	# Flight 1 (West lane x=33.5): climbs North z=-7.2 -> z=-11.55 (+2.40 -> +4.80 m, 15 risers @ 16.0 cm!)
	k.call("stair_flight", "sk.sand", Vector3(33.5, 2.40, -7.20), Vector3(33.5, 4.80, -11.55), 2.5, 15)
	# Mid landing at +4.80 m (z = -15.4 .. -11.55) supported by solid timber-cased piers
	k.call("bx", "sk.sand", Vector3(35.0, 4.66, -13.5), Vector3(5.6, 0.28, 4.0), true)
	k.call("bx", "sk.teak", Vector3(33.5, 3.50, -14.2), Vector3(0.50, 2.20, 0.50), true)
	k.call("bx", "sk.teak", Vector3(36.5, 3.50, -14.2), Vector3(0.50, 2.20, 0.50), true)
	# Flight 2 (East lane x=36.5): climbs South z=-11.55 -> z=-7.20 (+4.80 -> +7.20 m, 15 risers @ 16.0 cm!)
	k.call("stair_flight", "sk.sand", Vector3(36.5, 4.80, -11.55), Vector3(36.5, 7.20, -7.20), 2.5, 15)
	# Upper landing at +7.20 m (z = -7.20 .. -3.40) linking cleanly West into Pilgrim Dormitory!
	k.call("bx", "sk.sand", Vector3(35.0, 7.06, -5.30), Vector3(5.8, 0.28, 3.80), true)
	k.call("bx", "sk.teak", Vector3(36.5, 4.70, -4.40), Vector3(0.50, 4.60, 0.50), true)
	# Solid guardrail along open drop of upper landing
	k.call("bx", "sk.teak", Vector3(35.0, 7.72, -3.45), Vector3(5.4, 1.04, 0.22), true)

	# Interior ReflectionProbe (rich warm teak-and-ochre shadow floor so lanterns & morning sunbeam sculpt Workshop & Refectory!)
	z.call("probe", Vector3(25.0, 6.8, -16.0), Vector3(22.0, 9.8, 46.0), {
		"interior": true, "ambc": Color(0.15, 0.11, 0.07), "ambe": 0.095, "box": true,
	})

	# ---- 5. UPPER PILGRIM DORMITORY, MONKS' CELLS & BADGIR BREEZE GALLERY (X[18..32], Z[-28..+4], y=+7.2..+11.4 m!)
	# West arcade wall (x = +18.0) overlooking the sunlit Rayed-Eye Quadrangle & Dukhang Gilded Crown!
	k.call("wall", "sk.crimson", Vector3(18.0, 7.2, -28.0), Vector3(18.0, 7.2, 4.0), 4.2, 0.60, [
		{"u":  5.0, "w": 2.6, "y": 1.15, "h": 2.10, "orders": 1, "head": "point"},
		{"u": 13.0, "w": 2.6, "y": 1.15, "h": 2.10, "orders": 1, "head": "point"},
		{"u": 21.0, "w": 2.6, "y": 1.15, "h": 2.10, "orders": 1, "head": "point"},
		{"u": 27.5, "w": 2.6, "y": 1.15, "h": 2.10, "orders": 1, "head": "point"},
	])
	# East wall (x = +32.0): upper doorway from East Stairwell at z = -6.0!
	k.call("wall", "sk.crimson", Vector3(32.0, 7.2, -28.0), Vector3(32.0, 7.2, 4.0), 4.2, 0.60, [
		{"u":  6.0, "w": 2.4, "y": 1.15, "h": 2.10, "orders": 1, "head": "point"},
		{"u": 22.0, "w": 2.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	], true) # underside capped: it stands over the gap above the stairwell wall
	# North wall (z = -28.0, x = +18..+32); Zone VI owns south wall z = +4.0 at +7.2 m!
	k.call("wall", "sk.crimson", Vector3(18.0, 7.2, -28.0), Vector3(32.0, 7.2, -28.0), 4.2, 0.60, [
		{"u": 7.0, "w": 2.8, "y": 1.15, "h": 2.10, "orders": 1, "head": "point"},
	])
	# Dormitory ceiling & sweeping red-tiled monsoon roof SPLIT CLEANLY at z = -22.0 (fixes P1-7 floating speck in Shot 20!)
	k.call("bx", "sk.teak",     Vector3(25.0, 11.52, -25.10), Vector3(14.6, 0.24,  6.20), true)
	k.call("bx", "sk.teak",     Vector3(25.0, 11.52,  -8.90), Vector3(14.6, 0.24, 26.20), true)
	k.call("bx", "sk.eave.red", Vector3(25.0, 11.82, -25.50), Vector3(16.6, 0.30,  7.00), false)
	k.call("bx", "sk.eave.red", Vector3(25.0, 11.82,  -8.50), Vector3(16.6, 0.30, 27.00), false)
	k.call("bx", "sk.poche",    Vector3(25.0, 11.66, -21.98), Vector3(14.4, 0.44,  0.14), false)
	k.call("bx", "sk.poche",    Vector3(18.0,  9.30, -21.98), Vector3(0.46, 4.10,  0.14), false)
	k.call("bx", "sk.poche",    Vector3(32.0,  9.30, -21.98), Vector3(0.46, 4.10,  0.14), false)
	# Passive Badgir monsoon breeze shaft anchored solidly into roof slab (+11.44..+13.94 m -> ZERO gap & ZERO coplanar!)
	Parts.badgir_shaft(k, Vector3(25.0, 0.0, -24.5), 11.44, 13.94, 2.4)

	# Seal 1px sky T-junction pinholes along East crimson wall (x = 32.0) via masonry pilasters, wrapped dado & solid pier cores (fixes P2-1!)
	for pz_e: float in [-37.3, -34.7, -30.8, -28.0, -24.5, -19.5, -16.4]:
		k.call("bx", "sk.oxblood", Vector3(31.60, 4.55, pz_e), Vector3(0.24, 4.26, 0.44), false)
		k.call("bx", "sk.oxblood", Vector3(32.40, 4.55, pz_e), Vector3(0.24, 4.26, 0.44), false)
	# Opaque inner wall-core plates strictly on solid East wall piers (clear of windows z=-34.2..-31.8 & -23.2..-20.8!)
	k.call("bx", "sk.crimson", Vector3(32.00, 4.55, -36.15), Vector3(0.18, 4.22, 3.50), false)
	k.call("bx", "sk.crimson", Vector3(32.00, 4.55, -27.50), Vector3(0.18, 4.22, 8.20), false)
	k.call("bx", "sk.crimson", Vector3(32.00, 4.55, -18.35), Vector3(0.18, 4.22, 4.50), false)
	# Continuous wrapped Oxblood Dado + Saffron Cap Rail along Workshop, Refectory & Dormitory walls!
	k.call("bx", "sk.oxblood", Vector3(31.60, 2.94, -22.0), Vector3(0.14, 1.08, 11.4), false)
	k.call("bx", "sk.saffron", Vector3(31.57, 3.52, -22.0), Vector3(0.16, 0.08, 11.4), false)
	k.call("bx", "sk.oxblood", Vector3(31.60, 2.94, -33.0), Vector3(0.14, 1.08,  9.4), false)
	k.call("bx", "sk.saffron", Vector3(31.57, 3.52, -33.0), Vector3(0.16, 0.08,  9.4), false)
	k.call("bx", "sk.oxblood", Vector3(23.00, 2.94, -37.60), Vector3(17.4, 1.08, 0.14), false)
	k.call("bx", "sk.saffron", Vector3(23.00, 3.52, -37.57), Vector3(17.4, 0.08, 0.16), false)
	k.call("bx", "sk.oxblood", Vector3(18.38, 7.74, -12.0), Vector3(0.14, 1.08, 31.2), false)
	k.call("bx", "sk.saffron", Vector3(18.41, 8.32, -12.0), Vector3(0.16, 0.08, 31.2), false)
	k.call("bx", "sk.oxblood", Vector3(31.62, 7.74, -18.0), Vector3(0.14, 1.08, 19.2), false)
	k.call("bx", "sk.saffron", Vector3(31.59, 8.32, -18.0), Vector3(0.16, 0.08, 19.2), false)

	# Genuine 3-tier corbelled monsoon-teak ceiling beams + continuous wall-plates across Workshop & Refectory!
	k.call("bx", "sk.teak", Vector3(23.0, 6.54, -16.40), Vector3(17.4, 0.22, 0.24), false)
	k.call("bx", "sk.teak", Vector3(23.0, 6.54, -27.60), Vector3(17.4, 0.22, 0.24), false)
	k.call("bx", "sk.teak", Vector3(23.0, 6.54, -28.40), Vector3(17.4, 0.22, 0.24), false)
	k.call("bx", "sk.teak", Vector3(23.0, 6.54, -37.60), Vector3(17.4, 0.22, 0.24), false)
	for rx_w: float in [17.5, 22.5, 27.5]:
		Parts.corbelled_beam(k, Vector3(rx_w, 6.42, -22.0), 11.1, false, "sk.cedar", "sk.teak")
		Parts.corbelled_beam(k, Vector3(rx_w, 6.42, -33.0),  9.1, false, "sk.cedar", "sk.teak")
	for jz_w: float in [-25.0, -22.0, -19.0, -35.5, -33.0, -30.5]:
		k.call("bx", "sk.teak", Vector3(23.0, 6.60, jz_w), Vector3(17.2, 0.14, 0.16), false)
	# Open-Timber Collar-Beam & King-Post Trusses spanning the Upper Pilgrim Dormitory (fixes P1-4 black cubes!)
	k.call("bx", "sk.teak", Vector3(18.42, 11.24, -12.0), Vector3(0.24, 0.24, 31.2), false)
	k.call("bx", "sk.teak", Vector3(31.58, 11.24, -12.0), Vector3(0.24, 0.24, 31.2), false)
	k.call("bx", "sk.cedar",Vector3(25.00, 11.34, -12.0), Vector3(0.26, 0.26, 31.2), false) # Central ridge purlin
	for bz_d: float in [-23.0, -17.0, -11.0, -5.0, 0.5]:
		Parts.corbelled_beam(k, Vector3(25.0, 10.68, bz_d), 13.1, true, "sk.cedar", "sk.teak")
		# Central vertical king-post + flanking queen-posts tying tie-beam solidly up to ceiling ridge!
		k.call("bx", "sk.teak",  Vector3(25.0, 11.04, bz_d), Vector3(0.24, 0.64, 0.24), false)
		k.call("bx", "sk.cedar", Vector3(22.2, 11.06, bz_d), Vector3(0.18, 0.56, 0.20), false)
		k.call("bx", "sk.cedar", Vector3(27.8, 11.06, bz_d), Vector3(0.18, 0.56, 0.20), false)
		k.call("bx", "sk.brass", Vector3(25.0, 10.72, bz_d), Vector3(0.32, 0.14, 0.34), false)

	# ---- 6. INTERIOR FURNISHING: ABBOT'S TEA CLOISTER, MIRROR WORKSHOP, KITCHEN & DORMITORY!
	# (A) Abbot's Tea Cloister & Audience Room (X[18..32], Z[-16..+6], y=+2.4 m)
	k.call("bx", "sk.rug", Vector3(25.0, 2.416, -5.0), Vector3(7.6, 0.022, 11.0), false)
	k.call("bx", "sk.teak", Vector3(25.0, 2.74, -5.0), Vector3(2.8, 0.68, 1.4), true)
	k.call("bx", "sk.oak",  Vector3(25.0, 3.10, -5.0), Vector3(2.9, 0.06, 1.5), false)
	# Steaming brass butter-tea samovar pot & celadon cups on Abbot's low audience table
	k.call("cyl", "sk.brass",   Vector3(25.0, 3.34, -5.0), 0.18, 0.42, 12, false)
	k.call("cyl", "sk.celadon", Vector3(24.3, 3.20, -4.7), 0.07, 0.10, 10, false)
	k.call("cyl", "sk.celadon", Vector3(25.7, 3.20, -5.3), 0.07, 0.10, 10, false)
	for cz: float in [-6.4, -3.6]:
		k.call("bx", "sk.saffron.c", Vector3(24.2, 2.50, cz), Vector3(0.88, 0.14, 0.72), false)
		k.call("bx", "sk.saffron.c", Vector3(25.8, 2.50, cz), Vector3(0.88, 0.14, 0.72), false)
	Parts.writing_desk(k, Vector3(25.0, 2.40, 3.6), 3.0)

	# (B) Speculum Mirror-Polishing Workshop & Tally-Cord Scriptorium (X[14..32], Z[-28..-16], y=+2.4 m)
	k.call("bx", "sk.reed", Vector3(21.5, 2.414, -22.0), Vector3(4.2, 0.022, 3.2), false)
	var polish_wheel: Node3D = Parts.mirror_polishing_bench(k, z, Vector3(21.5, 2.40, -22.0), lmask)
	# Grounded workshop craft clutter: basalt quenching water tub, abrasive rouge-sand trough, tool rack, speculum crates & sun-spill!
	k.call("cyl", "sk.basalt",     Vector3(19.0, 2.74, -23.6), 0.44, 0.68, 12, true)
	k.call("cyl", "sk.bronze.c",   Vector3(19.0, 3.06, -23.6), 0.46, 0.06, 14, false)
	k.call("cyl", "sk.water.deep", Vector3(19.0, 3.07, -23.6), 0.36, 0.06, 12, false)
	k.call("cyl", "sk.oak",        Vector3(23.7, 2.66, -23.3), 0.24, 0.52, 10, true)
	k.call("cyl", "sk.crimson",    Vector3(23.7, 2.90, -23.3), 0.20, 0.06, 10, false)
	k.call("bx",  "sk.cedar",      Vector3(19.2, 2.68, -18.0), Vector3(1.12, 0.56, 0.72), true)
	for ing_i in 3:
		k.call("bx", "sk.speculum", Vector3(18.85 + float(ing_i) * 0.34, 3.02, -18.0), Vector3(0.26, 0.12, 0.46), false)
	# Artisan rouge-grinding trough on a 4-legged teak craft stand, packed mirror transit crates, abrasive sand amphorae & tool bench (Shot 12!)
	k.call("bx",  "sk.reed",       Vector3(25.2, 2.414, -18.3), Vector3(2.8, 0.022, 2.2), false)
	var rg_p := Vector3(25.2, 2.40, -18.3)
	for rsx: float in [-0.70, 0.70]:
		for rsz: float in [-0.32, 0.32]:
			k.call("bx", "sk.teak", rg_p + Vector3(rsx, 0.34, rsz), Vector3(0.10, 0.68, 0.10), false)
	k.call("bx",  "sk.cedar",      rg_p + Vector3(0.0, 0.20, 0.0), Vector3(1.44, 0.06, 0.66), false)
	k.call("bx",  "sk.oak",        rg_p + Vector3(0.0, 0.70, 0.0), Vector3(1.66, 0.07, 0.84), false)
	k.k.call("sol_box", rg_p.x - 0.82, rg_p.y, rg_p.z - 0.42, rg_p.x + 0.82, rg_p.y + 0.76, rg_p.z + 0.42)
	k.call("cyl", "sk.basalt.d",   Vector3(24.8, 3.24, -18.3), 0.24, 0.22, 12, false)
	k.call("cyl", "sk.crimson",    Vector3(24.8, 3.34, -18.3), 0.18, 0.06, 12, false)
	k.call("bx",  "sk.brass",      Vector3(25.6, 3.18, -18.2), Vector3(0.36, 0.06, 0.16), false)
	# Foreground/midground active mirror-craft clutter: polishing bucket & rag tray, rouge jars, open mirror shipping crate & grinding cradle!
	k.call("cyl", "sk.oak",        Vector3(20.0, 2.60, -23.1), 0.18, 0.40, 10, true) # Quenching bucket
	k.call("bx",  "sk.cedar",      Vector3(20.5, 2.48, -23.7), Vector3(0.54, 0.16, 0.36), true) # Emery tray
	k.call("bx",  "sk.linen",      Vector3(20.5, 2.58, -23.7), Vector3(0.36, 0.06, 0.24), false) # Polishing cloth pad
	k.call("bx",  "sk.cedar",      Vector3(23.6, 2.66, -19.8), Vector3(0.92, 0.52, 0.64), true) # Open speculum transit crate
	k.call("cyl", "sk.speculum",   Vector3(23.5, 2.98, -19.8), 0.26, 0.05, 16, false)
	k.call("cyl", "sk.terra",      Vector3(22.9, 2.66, -18.9), 0.16, 0.52, 10, true) # Crimson rouge jar
	k.call("cyl", "sk.crimson",    Vector3(22.9, 2.94, -18.9), 0.12, 0.06, 10, false)
	k.call("cyl", "sk.terra",      Vector3(23.4, 2.58, -18.7), 0.13, 0.36, 10, true)
	k.call("bx",  "sk.teak",       Vector3(26.6, 2.62, -21.2), Vector3(0.76, 0.44, 0.56), true) # Casting mold chest
	k.call("bx",  "sk.brass",      Vector3(26.6, 2.88, -21.2), Vector3(0.62, 0.08, 0.42), false)
	k.call("bx",  "sk.cedar",      Vector3(29.8, 2.72, -18.4), Vector3(1.24, 0.64, 0.88), true)
	k.call("bx",  "sk.oak",        Vector3(29.6, 3.22, -18.6), Vector3(0.84, 0.38, 0.62), false)
	k.call("cyl", "sk.terra",      Vector3(28.3, 2.74, -18.3), 0.22, 0.68, 10, true)
	k.call("cyl", "sk.reed",       Vector3(27.4, 2.66, -18.5), 0.20, 0.52, 10, true)
	Parts.legged_bench(k, Vector3(26.4, 2.40, -25.4), 2.2, false)
	# Dramatic morning daylight shaft slanting in through the open East Workshop window (sculpted chiaroscuro in Shot 12!)
	var ws_beam := MeshInstance3D.new()
	var wcm_b := CylinderMesh.new(); wcm_b.top_radius = 0.54; wcm_b.bottom_radius = 1.24; wcm_b.height = 5.40; wcm_b.radial_segments = 16
	wcm_b.cap_top = false; wcm_b.cap_bottom = false
	ws_beam.mesh = wcm_b; ws_beam.material_override = Parts.volumetric_beam_mat(Color(1.00, 0.86, 0.56), 0.56)
	ws_beam.position = Vector3(28.9, 3.55, -22.0); ws_beam.rotation = Vector3(0.0, 0.0, -0.96)
	ws_beam.layers = lmask; ws_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(ws_beam)
	Parts.tally_cord_rack(k, Vector3(27.5, 2.40, -16.65), 4.6)
	Parts.writing_desk(k, Vector3(28.5, 2.40, -22.0), 2.2)
	Parts.archival_chest(k, Vector3(17.2, 2.40, -26.2), "sk.carv.w", "sk.gilt") # Abbot's Dispatch & Mirror Trade Chest!
	# Wall Peg-Rack of 4 Gleaming Finished Silvered Speculum Signal Mirrors along North Workshop Wall (clearly visible in Shot 12!)
	k.call("bx", "sk.teak", Vector3(28.2, 4.35, -27.58), Vector3(4.2, 0.14, 0.12), false)
	var mats_ref: RefCounted = z.get("mats")
	var m_sp: Material = mats_ref.call("mat", "sk.speculum") as Material
	var m_gt: Material = mats_ref.call("mat", "sk.gilt") as Material
	var m_wax: Material = mats_ref.call("mat", "sk.wax") as Material
	var m_flm: Material = mats_ref.call("mat", "sk.glow.candle") as Material
	for mr_i in 4:
		var mx := 26.7 + float(mr_i) * 1.00
		var mfrm := MeshInstance3D.new()
		var mfcm := CylinderMesh.new(); mfcm.top_radius = 0.34; mfcm.bottom_radius = 0.34; mfcm.height = 0.05; mfcm.radial_segments = 16
		mfrm.mesh = mfcm; mfrm.material_override = m_gt
		mfrm.position = Vector3(mx, 4.35, -27.46); mfrm.rotation = Vector3(PI * 0.5, 0.0, 0.0); mfrm.layers = lmask
		z.add_child(mfrm)
		var mdisc := MeshInstance3D.new()
		var mdcm := CylinderMesh.new(); mdcm.top_radius = 0.28; mdcm.bottom_radius = 0.28; mdcm.height = 0.06; mdcm.radial_segments = 16
		mdisc.mesh = mdcm; mdisc.material_override = m_sp
		mdisc.position = Vector3(mx, 4.35, -27.44); mdisc.rotation = Vector3(PI * 0.5, 0.0, 0.0); mdisc.layers = lmask
		z.add_child(mdisc)
	# Workshop wall cabinet of spare silvered speculum mirror blanks & crimson rouge jars!
	k.call("bx", "sk.teak", Vector3(31.2, 3.65, -25.2), Vector3(0.70, 2.50, 3.40), true)
	for sh_i in 3:
		k.call("bx", "sk.oak", Vector3(31.0, 3.00 + float(sh_i) * 0.72, -25.2), Vector3(0.76, 0.08, 3.20), false)
		k.call("cyl", "sk.speculum", Vector3(30.95, 3.16 + float(sh_i) * 0.72, -24.4), 0.24, 0.06, 14, false)
		k.call("cyl", "sk.crimson",  Vector3(30.95, 3.18 + float(sh_i) * 0.72, -26.0), 0.14, 0.24, 10, false)
	z.set_meta("polish_wheel", polish_wheel)

	# (C) Monastic Kitchen & Butter-Tea Refectory (X[14..32], Z[-38..-28], y=+2.4 m)
	k.call("bx", "sk.rug", Vector3(19.5, 2.414, -33.2), Vector3(5.6, 0.022, 4.6), false)
	Parts.butter_tea_hearth(k, Vector3(26.5, 2.40, -36.5), z, lmask)
	# Rooftop kiln-brick chimney stack crowning the hearth flue cleanly above the Refectory roof (+7.10..+8.20 m!)
	k.call("bx", "sk.brick",   Vector3(26.5, 7.62, -36.70), Vector3(1.68, 1.06, 1.32), false)
	k.call("bx", "sk.saffron", Vector3(26.5, 8.18, -36.70), Vector3(1.88, 0.12, 1.48), false)
	Parts.refectory_table(k, Vector3(19.5, 2.40, -33.2), 4.2)
	Parts.archival_chest(k, Vector3(16.2, 2.40, -36.4), "sk.oak", "sk.brass")
	# Genuine legged refectory benches aligned cleanly to seated monks' exact positions (ZERO clipping!)
	Parts.legged_bench(k, Vector3(19.5, 2.40, -31.65), 4.0)
	Parts.legged_bench(k, Vector3(19.5, 2.40, -34.75), 4.0)
	# Prominent brass-banded coopered wooden Dongmo butter-tea churn stationed cleanly beside Kitchen Prep Island & Hearth (3+ m clear of seated diners — fixes P0!)
	var dc_p := Vector3(24.75, 2.40, -34.55)
	k.call("cyl", "sk.oak",   dc_p + Vector3(0.0, 0.60, 0.0), 0.22, 1.20, 14, true)
	k.call("cyl", "sk.brass", dc_p + Vector3(0.0, 0.26, 0.0), 0.236, 0.055, 14, false)
	k.call("cyl", "sk.brass", dc_p + Vector3(0.0, 0.64, 0.0), 0.236, 0.055, 14, false)
	k.call("cyl", "sk.brass", dc_p + Vector3(0.0, 1.02, 0.0), 0.236, 0.055, 14, false)
	k.call("cyl", "sk.teak",  dc_p + Vector3(0.0, 1.44, 0.0), 0.036, 0.66, 8, false)
	k.call("bx",  "sk.oak",   dc_p + Vector3(0.0, 1.76, 0.0), Vector3(0.32, 0.06, 0.07), false)
	k.call("cyl", "sk.oak",   Vector3(25.35, 2.58, -34.25), 0.17, 0.36, 10, true) # Wooden milk bucket beside churn
	# Subtle cool midday daylight window shaft entering the arched North Refectory window (warm-hearth vs cool-window contrast in Shot 13!)
	var rf_beam := MeshInstance3D.new()
	var rfcm := CylinderMesh.new(); rfcm.top_radius = 0.56; rfcm.bottom_radius = 1.12; rfcm.height = 4.20; rfcm.radial_segments = 16
	rfcm.cap_top = false; rfcm.cap_bottom = false
	rf_beam.mesh = rfcm; rf_beam.material_override = Parts.volumetric_beam_mat(Color(0.84, 0.92, 1.00), 0.30)
	rf_beam.position = Vector3(20.0, 3.82, -35.8); rf_beam.rotation = Vector3(-0.78, 0.0, 0.0)
	rf_beam.layers = lmask; rf_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(rf_beam)
	# Lived-in Kitchen Prep Island Table breaking up the empty right floor (stocked with stoneware crocks, tea bricks & mortar — Shot 13!)
	var kt_p := Vector3(26.6, 2.40, -32.3)
	for ksx: float in [-0.95, 0.95]:
		for ksz: float in [-0.42, 0.42]:
			k.call("bx", "sk.teak", kt_p + Vector3(ksx, 0.42, ksz), Vector3(0.11, 0.84, 0.11), false)
	k.call("bx", "sk.cedar", kt_p + Vector3(0.0, 0.22, 0.0), Vector3(1.94, 0.07, 0.82), false)
	k.call("bx", "sk.oak",   kt_p + Vector3(0.0, 0.87, 0.0), Vector3(2.16, 0.09, 1.06), false)
	k.k.call("sol_box", kt_p.x - 1.08, kt_p.y, kt_p.z - 0.54, kt_p.x + 1.08, kt_p.y + 0.92, kt_p.z + 0.54)
	k.call("cyl", "sk.terra",   kt_p + Vector3(-0.68, 1.08, -0.18), 0.16, 0.34, 10, false)
	k.call("cyl", "sk.celadon", kt_p + Vector3(-0.28, 1.00,  0.22), 0.12, 0.16, 10, false)
	k.call("cyl", "sk.basalt",  kt_p + Vector3( 0.18, 1.02,  0.08), 0.14, 0.20, 10, false) # Stone spice mortar
	k.call("bx",  "sk.brick",   kt_p + Vector3( 0.68, 1.02, -0.12), Vector3(0.42, 0.20, 0.28), false) # Pressed tea-brick stack
	k.call("bx",  "sk.brick",   kt_p + Vector3( 0.64, 1.22, -0.10), Vector3(0.38, 0.16, 0.24), false)
	k.call("cyl", "sk.copper",  kt_p + Vector3( 0.42, 0.44,  0.00), 0.18, 0.34, 10, false) # Under-shelf copper stockpot
	k.call("bx",  "sk.reed",    kt_p + Vector3(-0.48, 0.42,  0.00), Vector3(0.58, 0.30, 0.50), false) # Under-shelf basket
	# Organically clustered coopered tea/butter casks, bulging woven barley sacks & split firewood cradle near East wall (Shot 13!)
	for cask_pos: Vector3 in [Vector3(30.7, 2.84, -30.5), Vector3(30.4, 2.84, -31.8), Vector3(30.9, 2.84, -33.6)]:
		k.call("cyl", "sk.oak",   cask_pos, 0.34, 0.88, 12, true)
		k.call("cyl", "sk.brass", cask_pos - Vector3(0.0, 0.24, 0.0), 0.36, 0.05, 12, false)
		k.call("cyl", "sk.brass", cask_pos + Vector3(0.0, 0.24, 0.0), 0.36, 0.05, 12, false)
	# Bulging woven barley & salt sacks leaning beside the casks
	for sk_p: Vector3 in [Vector3(29.8, 2.74, -34.2), Vector3(30.6, 2.68, -34.9), Vector3(29.6, 2.68, -31.1)]:
		k.call("cyl", "sk.reed",  sk_p, 0.28, 0.66, 10, true)
		k.call("cyl", "sk.linen", sk_p + Vector3(0.0, 0.34, 0.0), 0.14, 0.12, 8, false)
	# Carved Open-Shelf Panelled Monsoon-Teak Larder Dresser stocked with spice jars, copper ewers & tea bricks (fixes Shot 13 cube!)
	k.call("bx", "sk.teak",    Vector3(27.8, 2.92, -28.68), Vector3(3.60, 1.04, 0.66), true)
	k.call("bx", "sk.cedar",   Vector3(27.8, 2.92, -29.02), Vector3(3.26, 0.80, 0.05), false)
	k.call("bx", "sk.oak",     Vector3(27.8, 3.47, -28.72), Vector3(3.74, 0.08, 0.76), false)
	k.call("bx", "sk.teak",    Vector3(27.8, 4.30, -28.44), Vector3(3.56, 1.62, 0.12), false) # Backboard
	for dx_l: float in [26.06, 27.80, 29.54]:
		k.call("bx", "sk.teak", Vector3(dx_l, 4.30, -28.70), Vector3(0.14, 1.62, 0.56), false)
	for sy_l: float in [3.98, 4.54]:
		k.call("bx", "sk.oak", Vector3(27.8, sy_l, -28.70), Vector3(3.52, 0.07, 0.54), false)
	k.call("bx", "sk.saffron", Vector3(27.8, 5.14, -28.72), Vector3(3.78, 0.12, 0.66), false)
	for pi_k in 4:
		var px_l := 26.48 + float(pi_k) * 0.86
		k.call("cyl", "sk.terra" if pi_k % 2 == 0 else "sk.copper", Vector3(px_l, 3.66, -28.76), 0.14, 0.30, 10, false)
		k.call("cyl", "sk.celadon" if pi_k % 2 == 0 else "sk.porcelain", Vector3(px_l, 4.14, -28.76), 0.12, 0.22, 10, false)
		k.call("bx",  "sk.brick" if pi_k % 2 == 0 else "sk.brass", Vector3(px_l, 4.70, -28.76), Vector3(0.32, 0.24, 0.26), false)

	# (D) Upper Pilgrim Dormitory & Monks' Cells (X[18..32], Z[-28..+4], y=+7.2 m)
	# Warm travertine deck infill over teak structural slab + full charpoy beds with teak bedside stools + privacy screens!
	k.call("bx", "sk.sand", Vector3(25.0, 7.212, -12.0), Vector3(12.8, 0.020, 30.8), false)
	for dz: float in [-23.5, -18.5, -13.5, -8.5, -1.5]:
		Parts.dormitory_cot(k, Vector3(20.2, 7.20, dz))
		if dz < -10.0 or dz > -3.0:
			Parts.dormitory_cot(k, Vector3(29.8, 7.20, dz))
	# Woven bamboo & carved teak bay privacy screens dividing the sleeping alcoves gracefully!
	for sz_scr: float in [-21.0, -16.0, -11.0, -4.8]:
		k.call("bx", "sk.teak", Vector3(20.4, 8.15, sz_scr), Vector3(2.40, 1.88, 0.09), true)
		k.call("bx", "sk.reed", Vector3(20.4, 8.15, sz_scr), Vector3(2.16, 1.62, 0.12), false)
		if sz_scr < -10.0 or sz_scr > -6.0:
			k.call("bx", "sk.teak", Vector3(29.6, 8.15, sz_scr), Vector3(2.40, 1.88, 0.09), true)
			k.call("bx", "sk.reed", Vector3(29.6, 8.15, sz_scr), Vector3(2.16, 1.62, 0.12), false)
	# Wall robe/pack peg-rails & woven pilgrim luggage chests at north end of Dormitory!
	for zp_d: float in [-19.0, -11.0, -3.0]:
		k.call("bx", "sk.teak",    Vector3(18.40, 8.95, zp_d), Vector3(0.08, 0.12, 1.40), false)
		k.call("bx", "sk.crimson", Vector3(18.46, 8.48, zp_d - 0.32), Vector3(0.08, 0.78, 0.34), false)
		k.call("bx", "sk.saffron", Vector3(18.46, 8.54, zp_d + 0.32), Vector3(0.08, 0.66, 0.28), false)
	Parts.archival_chest(k, Vector3(22.4, 7.20, -26.8), "sk.oak", "sk.brass")
	Parts.archival_chest(k, Vector3(27.6, 7.20, -26.8), "sk.cedar", "sk.brass")
	# Central Dormitory woven runner & communal pilgrim filtered-water & brass tea-urn stand
	k.call("bx", "sk.reed", Vector3(25.0, 7.232, -12.0), Vector3(3.0, 0.020, 26.0), false)
	k.call("cyl", "sk.teak",  Vector3(25.0, 7.56, -15.8), 0.42, 0.72, 12, true)
	k.call("cyl", "sk.oak",   Vector3(25.0, 7.95, -15.8), 0.48, 0.06, 12, false)
	k.call("cyl", "sk.brass", Vector3(25.0, 8.18, -15.8), 0.18, 0.42, 12, false)
	# Warm brass wall oil-sconces with sleek tapered flames rhythmically lining dormitory piers + flanking north window (Shot 14!)
	for z_sc: float in [-24.5, -19.0, -11.0, -3.0]:
		k.call("bx", "sk.brass", Vector3(18.42, 9.20, z_sc), Vector3(0.24, 0.08, 0.14), false)
		Parts.tapered_flame(z, Vector3(18.50, 9.24, z_sc), 1.05, m_wax, m_flm, lmask, true)
		k.call("bx", "sk.brass", Vector3(31.58, 9.20, z_sc), Vector3(0.24, 0.08, 0.14), false)
		Parts.tapered_flame(z, Vector3(31.50, 9.24, z_sc), 1.05, m_wax, m_flm, lmask, true)
	for x_nsc: float in [22.4, 27.6]:
		k.call("bx", "sk.brass", Vector3(x_nsc, 9.20, -27.58), Vector3(0.14, 0.08, 0.24), false)
		Parts.tapered_flame(z, Vector3(x_nsc, 9.24, -27.50), 1.15, m_wax, m_flm, lmask, true)

	# ---- 7. Calibrated Warm Teak-and-Brass Monastery Lanterns + Kitchen Hearth Fire (6 active lamps within 25-lamp budget!)
	for ls: Array in [
		[Vector3(25.0, 5.85,  -5.0), 6.68, Color(1.00, 0.72, 0.34), 5.0, 18.0, false], # Abbot's Tea Cloister
		[Vector3(21.5, 5.72, -22.0), 6.68, Color(1.00, 0.66, 0.26), 7.8, 15.5, true],  # Speculum Mirror-Polishing Workshop (focused warm lantern pool!)
		[Vector3(19.5, 5.85, -33.2), 6.68, Color(1.00, 0.70, 0.34), 3.6, 13.5, false], # Butter-Tea Refectory Table (soft dining fill!)
		[Vector3(25.0, 10.35,-10.0), 11.40,Color(1.00, 0.70, 0.32), 5.0, 18.0, true],  # Upper Pilgrim Dormitory South (shadowed!)
		[Vector3(25.0, 10.35,-23.0), 11.40,Color(1.00, 0.68, 0.30), 5.2, 18.0, false], # Upper Pilgrim Dormitory North (eliminates black back wall in Shot 14!)
	]:
		var lp: Vector3 = ls[0]
		Parts.hanging_lamp(z, lp, float(ls[1]), "sk.glow.candle", "tea")
		z.call("lamp", lp - Vector3(0, 0.16, 0), ls[2] as Color, float(ls[3]), float(ls[4]), bool(ls[5]))
	# Dedicated fiery orange-amber Kitchen Hearth Fire OmniLight washing warm firelight across Refectory floor & cauldron (Shot 13!)
	z.call("lamp", Vector3(26.5, 3.65, -35.4), Color(1.00, 0.40, 0.08), 8.2, 16.5, false)

	# ---- 8. Interactive Prompts ([E] & [Alt])
	z.call("u", "mirror_bench", Vector3(21.5, 3.5, -20.8), "Burnish a Silver-Tin Speculum Mirror Disc on the Polishing Bench", func() -> void:
		host.call("action_polish_speculum_mirror")
	, "use", {"shapes": [polish_wheel]})
	z.call("u", "abbot_dispatch_chest", Vector3(17.2, 3.2, -25.4), "Open the Abbot's Crimson Dispatch & Mirror Trade Chest", func() -> void:
		host.call("action_open_abbot_trade_chest")
	, "loot")
	z.call("u", "abbot_tea_table", Vector3(25.0, 3.3, -4.0), "Pour Salted Butter-Tea at the Abbot's Tea Cloister Table", func() -> void:
		host.call("action_drink_butter_tea")
	, "use")
	z.call("u", "butter_tea_kitchen", Vector3(26.5, 3.6, -35.2), "Inspect the Monastic Kitchen Hearth & Butter-Tea Churns", func() -> void:
		host.call("open_chest", "refectory_larder_chest")
		host.call("note", "butter_tea_kitchen")
	, "loot")
	z.call("u", "pilgrim_dormitory", Vector3(22.0, 8.2, -13.5), "Rest at the Upper Pilgrim Dormitory & Badgir Breeze Gallery", func() -> void:
		host.call("note", "pilgrim_dormitory")
	, "look")
