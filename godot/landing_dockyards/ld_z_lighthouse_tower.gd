extends RefCounted
## ZONE II: lighthouse_tower — South Pierhead Octagonal Lighthouse (+3.6 -> +18.5 m Lantern Belfry),
## Rotating Bronze & Tungang-Glass Fresnel Oil-Beacon Lens (Cross-Zone Link #2!),
## Lower Quay Contraband Stone Stair (+2.4 -> +0.2 m), Under-Pier Vaulted Arches & Monsoon Tide Gauge,
## Blue-Glass Smuggler Signal Lantern (Role Gate: landing.contraband_quay_whisper!),
## and Pierhead Sub-Lighthouse Sluice Vault (+0.2 m) with Sluice-to-Vestibule Stone Stair!

const Parts := preload("res://landing_dockyards/ld_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var mats: RefCounted = z.get("mats")
	var lmask := int(z.call("layers"))

	# ---- 1. Lower Quay Contraband Stone Stair (x[12..28], z[-13..-10], y = +2.4 -> +0.2 m!)
	# Top landing at x[12..16], y = 2.40 (connects south into pier_root_apron at x=14.5, z=-10.0!)
	k.call("bx", "ld.basalt",     Vector3(14.0,  2.15, -11.5), Vector3(4.0, 0.50, 3.0), true)
	k.call("bx", "ld.poche",      Vector3(14.0, -0.86, -11.5), Vector3(3.92, 5.48, 2.92), false)
	# 15-riser coastal wet-basalt stone stair descending East (+2.40 -> +0.20 m, x = 16.0 -> 20.8!)
	k.call("stair_flight", "ld.basalt.wet", Vector3(16.0, 2.40, -11.5), Vector3(20.8, 0.20, -11.5), 2.55, 15)
	k.call("bx", "ld.basalt.d",   Vector3(18.4, -0.60, -11.5), Vector3(4.8, 2.20, 2.90), false)
	# Damp lower-quay contraband landing apron (x[20.8..28.0], z[-13..-10], y = +0.20 m!)
	k.call("bx", "ld.basalt.wet", Vector3(24.4, -0.05, -11.5), Vector3(7.2, 0.50, 3.0), true)
	k.call("bx", "ld.poche",      Vector3(24.4, -2.05, -11.5), Vector3(7.12, 3.48, 2.92), false)
	# Outer lakeside parapet wall along z = -12.78 (inset 4 cm onto stone deck -> zero coplanar!)
	k.call("bx", "ld.basalt.d",   Vector3(14.0,  2.85, -12.78), Vector3(4.0, 0.96, 0.36), true)
	k.call("bx", "ld.basalt.d",   Vector3(18.4,  1.85, -12.78), Vector3(4.8, 2.85, 0.36), true)
	k.call("bx", "ld.basalt.d",   Vector3(24.4,  0.65, -12.78), Vector3(7.2, 0.92, 0.36), true)
	k.call("bx", "ld.basalt.d",   Vector3(12.22, 2.85, -11.5),  Vector3(0.36, 0.96, 2.56), true)
	k.call("bx", "ld.basalt.d",   Vector3(27.78, 0.65, -11.5),  Vector3(0.36, 0.92, 2.56), true)
	# Solid masonry pier flank sealing the shadow pocket beneath the upper Pier Stair (x = 18.8..24.0, z = -10.12 -> ZERO dark void in 06!)
	k.call("bx", "ld.basalt.d",   Vector3(21.4,  1.25, -10.02), Vector3(5.2, 2.90, 0.44), true)
	# Coded Blue-Glass Smuggler Signal Lantern on basalt bollard + tarped covert crate & coiled nets!
	k.call("cyl", "ld.basalt.d",  Vector3(23.6,  0.54, -12.35), 0.28, 0.68, 10, true)
	k.call("cyl", "ld.bronze.d",  Vector3(23.6,  0.96, -12.35), 0.16, 0.14, 10, false)
	k.call("cyl", "ld.glow.blue", Vector3(23.6,  1.16, -12.35), 0.13, 0.28, 10, false)
	k.call("cyl", "ld.bronze.d",  Vector3(23.6,  1.34, -12.35), 0.19, 0.08, 10, false)
	k.call("bx",  "ld.timbar",    Vector3(21.9,  0.52, -12.15), Vector3(0.95, 0.64, 0.72), true)
	k.call("cyl", "ld.rope",      Vector3(22.6,  0.34, -10.85), 0.32, 0.24, 10, false)

	# ---- 2. Under-Pier Vaulted Arches & Tide Gauge Gallery (x[24..52], z[-10..2], y = +0.20 m, h = 2.85 m -> top 3.05 m!)
	# Split cleanly at z = -2.0 for airtight E-W Section Cut A!
	k.call("bx", "ld.basalt.wet", Vector3(38.0, -0.05, -6.0), Vector3(28.0, 0.50, 8.0), true)
	k.call("bx", "ld.basalt.wet", Vector3(38.0, -0.05,  0.0), Vector3(28.0, 0.50, 4.0), true)
	k.call("bx", "ld.poche",      Vector3(38.0, -2.05, -6.0), Vector3(27.92, 3.48, 7.92), false)
	k.call("bx", "ld.poche",      Vector3(38.0, -2.05,  0.0), Vector3(27.92, 3.48, 3.92), false)
	# Perimeter walls of Under-Pier Vault (north harbor water-arches with solid low parapet + iron storm-grates!)
	k.call("wall", "ld.basalt", Vector3(24.0, 0.2, -10.0), Vector3(52.0, 0.2, -10.0), 2.85, 0.62, [
		{"u":  2.0, "w": 2.4, "y": -0.02, "h": 2.52, "orders": 1, "head": "point"},  # Entry from contraband_quay_stair!
		{"u":  9.5, "w": 4.2, "y":  0.96, "h": 1.62, "orders": 1, "head": "point"},  # Water-view arch #1
		{"u": 17.0, "w": 4.2, "y":  0.96, "h": 1.62, "orders": 1, "head": "point"},  # Water-view arch #2
		{"u": 24.5, "w": 4.2, "y":  0.96, "h": 1.62, "orders": 1, "head": "point"},  # Water-view arch #3
	])
	# Forged-iron storm-surge vertical tide-grate bars across the 3 north water arches!
	for ax_c: float in [33.5, 41.0, 48.5]:
		for bi in 5:
			var bx_bar := ax_c - 1.40 + float(bi) * 0.70
			k.call("bx", "ld.iron", Vector3(bx_bar, 1.88, -10.0), Vector3(0.06, 1.66, 0.06), false)
		k.call("bx", "ld.iron", Vector3(ax_c, 1.65, -10.0), Vector3(4.10, 0.06, 0.07), false)
	# Grounded carved wet-basalt seawall dado curb sealing the north water-arch masonry base cleanly to the dark stone floor!
	k.call("bx", "ld.basalt.d", Vector3(39.7, 0.35, -9.54), Vector3(23.4, 0.34, 0.42), true)
	k.call("wall", "ld.basalt", Vector3(24.0, 0.2,   2.0), Vector3(52.0, 0.2,   2.0), 2.85, 0.62, [])
	k.call("wall", "ld.basalt", Vector3(24.0, 0.2, -10.0), Vector3(24.0, 0.2,   2.0), 2.85, 0.62, [])
	k.call("bx", "ld.basalt.d", Vector3(24.0, 1.625, -10.0), Vector3(0.76, 2.86, 0.76), true)
	k.call("bx", "ld.basalt.d", Vector3(52.0, 1.625, -9.45), Vector3(0.84, 2.86, 1.40), true)
	# Structural vaulted stone cross-piers & springer ribs supporting the monumental +3.60 m pier deck overhead!
	for px: float in [31.0, 38.0, 45.0]:
		k.call("bx", "ld.basalt.d", Vector3(px, 1.62, -8.2), Vector3(0.95, 2.84, 1.25), true)
		k.call("bx", "ld.basalt.d", Vector3(px, 1.62,  0.4), Vector3(0.95, 2.84, 1.25), true)
		k.call("bx", "ld.basalt",   Vector3(px, 2.84, -4.0), Vector3(0.86, 0.42, 11.2), false)
		k.call("bx", "ld.basalt.d", Vector3(px, 2.52, -7.2), Vector3(0.92, 0.48, 0.85), false)
		k.call("bx", "ld.basalt.d", Vector3(px, 2.52, -0.6), Vector3(0.92, 0.48, 0.85), false)
	# Under-Pier Monsoon High-Water & Cataract Brass Tide Gauge bolted to pier x = 38.0 (crisp high-res numeric marks!)
	k.call("bx", "ld.bronze.d", Vector3(38.52, 1.50, -8.2), Vector3(0.08, 2.30, 0.46), false)
	Parts.num_plaque(z, Vector3(38.58, 0.66, -8.2), Vector3(0, 90, 0), "0.0",  lmask, Color(0.70, 0.96, 1.00), 0.78)
	Parts.num_plaque(z, Vector3(38.58, 1.52, -8.2), Vector3(0, 90, 0), "+1.8", lmask, Color(1.00, 0.88, 0.42), 0.78)
	Parts.num_plaque(z, Vector3(38.58, 2.28, -8.2), Vector3(0, 90, 0), "+2.6", lmask, Color(1.00, 0.60, 0.34), 0.78)
	Parts.hanging_lamp(z, Vector3(34.5, 2.48, -4.0), 3.04, "ld.glow.blue", "iron")
	Parts.hanging_lamp(z, Vector3(41.2, 2.48, -6.2), 3.04, "ld.glow.fire", "iron")
	Parts.hanging_lamp(z, Vector3(48.5, 2.48, -4.0), 3.04, "ld.glow.fire", "iron")

	# ---- 3. Pierhead Sub-Lighthouse Sluice Vault (x[52..64], z[-9..3], y = +0.20 m, h = 2.85 m -> top 3.05 m!)
	k.call("bx", "ld.basalt.wet", Vector3(58.0, -0.05, -5.5), Vector3(12.0, 0.50, 7.0), true)
	k.call("bx", "ld.basalt.wet", Vector3(58.0, -0.05,  0.5), Vector3(12.0, 0.50, 5.0), true)
	k.call("bx", "ld.poche",      Vector3(58.0, -2.05, -5.5), Vector3(11.92, 3.48, 6.92), false)
	k.call("bx", "ld.poche",      Vector3(58.0, -2.05,  0.5), Vector3(11.92, 3.48, 4.92), false)
	# Vault perimeter walls (west arch from under_pier_arches at z=-3.0; south arch to sluice_stair at x=56.0!)
	k.call("wall", "ld.basalt", Vector3(52.0, 0.2, -9.0), Vector3(52.0, 0.2,  3.0), 2.85, 0.68, [
		{"u": 6.0, "w": 3.2, "y": -0.02, "h": 2.52, "orders": 1, "head": "point"},
	])
	k.call("wall", "ld.basalt", Vector3(64.0, 0.2, -9.0), Vector3(64.0, 0.2,  3.0), 2.85, 0.68, [])
	k.call("wall", "ld.basalt", Vector3(52.0, 0.2, -9.0), Vector3(64.0, 0.2, -9.0), 2.85, 0.68, [])
	k.call("wall", "ld.basalt", Vector3(52.0, 0.2,  3.0), Vector3(64.0, 0.2,  3.0), 2.85, 0.68, [
		{"u": 4.0, "w": 2.2, "y": -0.02, "h": 2.52, "orders": 1, "head": "point"},  # To lighthouse_sluice_stair at x=56.0!
	])
	# Sluice Vault props: copper oil-feed cistern drum, brass hand-pump, heavy iron mooring chain chest!
	k.call("cyl", "ld.copper", Vector3(61.5, 1.02, -6.5), 0.72, 1.64, 14, true)
	k.call("cyl", "ld.brass",  Vector3(61.5, 1.88, -6.5), 0.76, 0.10, 14, false)
	k.call("bx",  "ld.iron",   Vector3(61.2, 0.62, -1.2), Vector3(1.40, 0.84, 1.10), true)
	k.call("cyl", "ld.rope",   Vector3(59.6, 0.44, -6.8), 0.48, 0.44, 12, false)
	Parts.hanging_lamp(z, Vector3(58.0, 2.48, -3.0), 3.04, "ld.glow.fire", "iron")

	# ---- 4. Pierhead Sluice-to-Vestibule Stone Stair Turret (x[54..64], z[3..7], y = +0.20 -> +3.60 m!)
	k.call("bx", "ld.basalt.d", Vector3(59.0, -0.05, 5.0), Vector3(10.0, 0.50, 4.0), true)
	k.call("bx", "ld.poche",    Vector3(59.0, -2.05, 5.0), Vector3( 9.92, 3.48, 3.92), false)
	k.call("wall", "ld.lime.d", Vector3(54.0, 0.2, 3.0), Vector3(54.0, 0.2, 7.0), 6.6, 0.55, [])
	k.call("wall", "ld.lime.d", Vector3(64.0, 0.2, 3.0), Vector3(64.0, 0.2, 7.0), 6.6, 0.55, [])
	k.call("wall", "ld.lime.d", Vector3(54.0, 0.2, 7.0), Vector3(64.0, 0.2, 7.0), 6.6, 0.55, [])
	k.call("bx", "ld.lime.d",   Vector3(59.0, 6.94, 5.0), Vector3(10.6, 0.30, 4.6), true)
	k.call("bx", "ld.kashi",    Vector3(59.0, 7.16, 5.0), Vector3( 9.8, 0.14, 3.8), false)
	# Flight 1 (south lane z=5.8, climbs East x=56.6->60.8, y=0.20->1.90, 11 risers @ 15.45 cm!)
	k.call("stair_flight", "ld.basalt", Vector3(56.6, 0.20, 5.8), Vector3(60.8, 1.90, 5.8), 1.65, 11)
	# East intermediate landing at y = 1.90 m (x[60.8..63.6], z[3.3..6.7], braced on solid stone!)
	k.call("bx", "ld.basalt.d", Vector3(62.2, 1.76, 5.0), Vector3(2.85, 0.28, 3.45), true)
	k.call("bx", "ld.basalt.d", Vector3(62.2, 0.90, 5.0), Vector3(1.10, 1.44, 1.10), true)
	# Flight 2 (north lane z=4.1, climbs West x=60.8->56.6, y=1.90->3.60, 11 risers @ 15.45 cm!)
	k.call("stair_flight", "ld.basalt", Vector3(60.8, 1.90, 4.1), Vector3(56.6, 3.60, 4.1), 1.65, 11)
	# West upper landing at y = 3.60 m (x[54.3..56.7], z[3.42..5.06]) meeting Lighthouse slab cleanly at z=3.42!
	k.call("bx", "ld.lime.d",   Vector3(55.5, 3.46, 4.24), Vector3(2.45, 0.28, 1.64), true)

	# ---- 5. SOUTH PIERHEAD OCTAGONAL LIGHTHOUSE TOWER (x[52..64], z[-9..3], y = +3.60 -> +18.50 m!)
	# Exact 0.55 m structural stone slab over Pier Sluice Vault (y = +3.05 .. +3.60 m, split at z = -2.0; spans full south wall to z=+3.42!)
	k.call("bx", "ld.lime", Vector3(58.0, 3.325, -5.5), Vector3(12.0, 0.55, 7.0), true)
	k.call("bx", "ld.lime", Vector3(58.0, 3.325,  0.71), Vector3(12.0, 0.55, 5.42), true)
	# Tower Shaft Perimeter Walls (+3.60 -> +17.95 m = 14.35 m height) with arched pierhead portal, sluice door & lookout slits!
	k.call("wall", "ld.lime", Vector3(52.0, 3.6, -9.0), Vector3(52.0, 3.6,  3.0), 14.35, 0.72, [
		{"u": 6.0, "w": 2.8, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},  # Pierhead portal from South Pier!
		{"u": 6.0, "w": 1.6, "y":  5.20, "h": 2.20, "orders": 1, "head": "point"},
		{"u": 6.0, "w": 1.6, "y": 10.20, "h": 2.20, "orders": 1, "head": "point"},
	])
	k.call("wall", "ld.lime", Vector3(64.0, 3.6, -9.0), Vector3(64.0, 3.6,  3.0), 14.35, 0.72, [
		{"u": 6.0, "w": 1.6, "y":  4.40, "h": 2.20, "orders": 1, "head": "point"},
		{"u": 6.0, "w": 1.6, "y":  9.60, "h": 2.20, "orders": 1, "head": "point"},
	])
	k.call("wall", "ld.lime", Vector3(52.0, 3.6, -9.0), Vector3(64.0, 3.6, -9.0), 14.35, 0.72, [
		{"u": 6.0, "w": 1.8, "y":  6.80, "h": 2.20, "orders": 1, "head": "point"},
		{"u": 6.0, "w": 1.8, "y": 11.40, "h": 2.20, "orders": 1, "head": "point"},
	])
	k.call("wall", "ld.lime", Vector3(52.0, 3.6,  3.0), Vector3(64.0, 3.6,  3.0), 14.35, 0.72, [
		{"u": 4.0, "w": 2.2, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},  # Entry from sluice stair at x=56.0!
		{"u": 6.0, "w": 1.6, "y":  8.00, "h": 2.20, "orders": 1, "head": "point"},
	])
	# Matched exterior corner chamfer buttresses, stepped corbelled lantern gallery cornice & turquoise Xanadui string-courses!
	for cx: float in [52.2, 63.8]:
		for cz: float in [-8.8, 2.8]:
			k.call("bx", "ld.lime.d", Vector3(cx, 10.8, cz), Vector3(1.50, 14.6, 1.50), false)
	for band_y: float in [8.2, 13.0, 17.4]:
		k.call("bx", "ld.kashi", Vector3(58.0, band_y, -9.38), Vector3(11.4, 0.44, 0.08), false)
		k.call("bx", "ld.kashi", Vector3(58.0, band_y,  3.38), Vector3(11.4, 0.44, 0.08), false)
		k.call("bx", "ld.kashi", Vector3(51.62, band_y, -3.0), Vector3(0.08, 0.44, 11.4), false)
		k.call("bx", "ld.kashi", Vector3(64.38, band_y, -3.0), Vector3(0.08, 0.44, 11.4), false)
	k.call("bx", "ld.lime.d", Vector3(58.0, 17.92, -9.46), Vector3(12.6, 0.56, 0.36), false)
	k.call("bx", "ld.lime.d", Vector3(58.0, 17.92,  3.46), Vector3(12.6, 0.56, 0.36), false)
	k.call("bx", "ld.lime.d", Vector3(51.54, 17.92, -3.0), Vector3(0.36, 0.56, 12.6), false)
	k.call("bx", "ld.lime.d", Vector3(64.46, 17.92, -3.0), Vector3(0.36, 0.56, 12.6), false)

	# Central hollow vertical oil-hoist well & brass supply riser column (x[55.6..60.4], z[-5.4..-0.6])
	for sx: float in [55.6, 60.4]:
		for sz: float in [-5.4, -0.6]:
			k.call("bx", "ld.lime.d", Vector3(sx, 11.05, sz), Vector3(0.55, 14.8, 0.55), true)
	k.call("cyl", "ld.copper", Vector3(58.0, 11.0, -3.0), 0.14, 14.8, 10, false)
	k.call("cyl", "ld.iron",   Vector3(57.2, 11.0, -3.0), 0.04, 14.6, 8, false)
	# Lighthouse Vestibule oil tanks & keeper's log desk on +3.60 m floor
	k.call("cyl", "ld.drum",   Vector3(58.8, 4.10, -4.4), 0.34, 1.00, 12, true)
	k.call("cyl", "ld.drum",   Vector3(57.8, 4.10, -4.4), 0.34, 1.00, 12, true)
	k.call("bx",  "ld.teak",   Vector3(58.0, 4.08, -1.6), Vector3(1.80, 0.96, 0.78), true)

	# FOUR CRISP PERIMETER SWITCHBACK STONE FLIGHTS (+3.60 -> +18.50 m, 96 risers @ 15.52 cm, 29.2 cm tread!)
	k.call("stair_flight", "ld.lime.d", Vector3(54.0,  3.60,  1.35), Vector3(61.0,  7.32,  1.35), 2.15, 24)
	k.call("bx", "ld.lime.d", Vector3(62.30,  7.18,  1.25), Vector3(2.70, 0.28, 2.70), true)
	k.call("stair_flight", "ld.lime.d", Vector3(62.25,  7.32,  0.05), Vector3(62.25, 11.04, -6.85), 2.15, 24)
	k.call("bx", "ld.lime.d", Vector3(62.25, 10.90, -7.75), Vector3(2.75, 0.28, 1.90), true)
	k.call("stair_flight", "ld.lime.d", Vector3(61.00, 11.04, -7.65), Vector3(54.15, 14.76, -7.65), 2.15, 24)
	k.call("bx", "ld.lime.d", Vector3(53.25, 14.62, -7.55), Vector3(1.90, 0.28, 2.30), true)
	k.call("stair_flight", "ld.lime.d", Vector3(53.55, 14.76, -6.50), Vector3(53.55, 18.50,  0.45), 2.15, 24)

	# ---- 6. 360-DEG FRESNEL OIL-BEACON LANTERN BELFRY (+18.50 m -> +24.70 m + Verdigris Copper Dome to +27.8 m!)
	k.call("bx", "ld.lime", Vector3(59.4, 18.225, -3.0), Vector3( 9.2, 0.55, 12.4), true)
	k.call("bx", "ld.lime", Vector3(53.4, 18.225,  1.81), Vector3( 2.8, 0.55,  2.78), true)
	k.call("bx", "ld.lime", Vector3(53.4, 18.225, -7.85), Vector3( 2.8, 0.55,  2.70), true)
	# Brass stairwell safety rail bordering the Flight 4 hatch!
	k.call("bx", "ld.brass", Vector3(54.85, 19.35, -3.0), Vector3(0.10, 0.12, 6.80), true)
	for rz: float in [-6.2, -3.0, 0.2]:
		k.call("cyl", "ld.bronze.d", Vector3(54.85, 18.92, rz), 0.06, 0.86, 8, false)
	# 360-deg Carved Stone & Turquoise Observation Parapet Balustrade (y = 18.5..19.6 m!)
	k.call("bx", "ld.lime.d", Vector3(58.0, 19.04, -8.80), Vector3(12.2, 1.08, 0.44), true)
	k.call("bx", "ld.lime.d", Vector3(58.0, 19.04,  2.80), Vector3(12.2, 1.08, 0.44), true)
	k.call("bx", "ld.lime.d", Vector3(52.20, 19.04, -3.0), Vector3(0.44, 1.08, 11.2), true)
	k.call("bx", "ld.lime.d", Vector3(63.80, 19.04, -3.0), Vector3(0.44, 1.08, 11.2), true)
	# Octagonal Cast-Bronze Lantern Cage Columns with Stone Plinths, Molded Bronze Capitals & Octagonal Ring Architrave!
	var belfry_c := Vector3(58.0, 18.50, -3.0)
	var ring_pts: Array[Vector3] = []
	for ci in 8:
		var ca := float(ci) * TAU / 8.0 + PI / 8.0
		var cp_base := belfry_c + Vector3(cos(ca) * 3.15, 0.0, sin(ca) * 3.15)
		ring_pts.append(cp_base + Vector3(0, 5.42, 0))
		k.call("cyl", "ld.lime.d",   cp_base + Vector3(0, 0.24, 0), 0.30, 0.48, 8, true)    # Stone plinth base
		k.call("cyl", "ld.bronze.d", cp_base + Vector3(0, 2.95, 0), 0.16, 4.96, 12, true)   # Smooth cast bronze column
		k.call("cyl", "ld.brass",    cp_base + Vector3(0, 5.38, 0), 0.28, 0.22, 12, false)  # Molded bronze capital
	# Continuous octagonal cast-bronze ring architrave beam tying all 8 columns cleanly into the ribbed dome!
	for ci in 8:
		var p0: Vector3 = ring_pts[ci]
		var p1: Vector3 = ring_pts[(ci + 1) % 8]
		var mid := (p0 + p1) * 0.5
		var seg_l := p0.distance_to(p1) + 0.16
		var ang := atan2(p1.x - p0.x, p1.z - p0.z)
		Parts._mi_box(z, mats.call("mat", "ld.bronze.d"), mid + Vector3(0, 0.16, 0), Vector3(0.32, 0.34, seg_l), lmask, Vector3(0, ang, 0), false)
	# Keeper's brass oil-can & observation spyglass stand on the east belfry deck
	k.call("cyl", "ld.copper", belfry_c + Vector3(2.2, 0.32, 1.4), 0.16, 0.54, 10, false)
	k.call("cyl", "ld.brass",  belfry_c + Vector3(2.2, 0.62, 1.4), 0.08, 0.12, 10, false)
	# Ribbed Verdigris-Copper Octagonal Lantern Dome & Brass Lightning Finial (+24.0 -> +28.2 m)!
	var dome_prof: Array[Vector2] = [
		Vector2(3.65, 0.00), Vector2(3.45, 0.85), Vector2(2.85, 1.90),
		Vector2(1.85, 2.85), Vector2(0.72, 3.55), Vector2(0.18, 3.90),
	]
	k.call("lathe_at", "ld.verdigris", Vector2(58.0, -3.0), dome_prof, 8, 24.0)
	k.call("cyl", "ld.gilt", Vector3(58.0, 28.55, -3.0), 0.10, 1.50, 10, false)
	k.call("cyl", "ld.gilt", Vector3(58.0, 28.10, -3.0), 0.34, 0.24, 12, false)

	# HERO GADGET #4 (CROSS-ZONE LINK #2): Rotating Bronze Fresnel Oil-Beacon Lens!
	k.call("cyl", "ld.basalt.d", belfry_c + Vector3(0, 0.16, 0), 1.46, 0.32, 12, true)
	k.call("cyl", "ld.bronze.d", belfry_c + Vector3(0, 0.94, 0), 1.18, 1.32, 16, true)
	var beacon_rig := Parts.fresnel_beacon_rig(z, belfry_c + Vector3(0, 0.24, 0), lmask)
	z.set_meta("beacon_rig", beacon_rig)

	# ---- 7. Lighthouse & Under-Pier Lighting (5 OmniLight3D within budget; KLampGlow lights wider harbor!)
	var l_beac: OmniLight3D = z.call("lamp", Vector3(58.0, 21.2, -3.0), Color(1.00, 0.82, 0.40), 7.8, 44.0, true)
	z.call("lights_too", l_beac, ["south_pier", "portage_serai"])
	z.call("lamp", Vector3(58.0, 11.4, -3.0), Color(1.00, 0.72, 0.34), 3.4, 16.0, false)
	z.call("lamp", Vector3(58.0,  6.2, -3.0), Color(1.00, 0.70, 0.32), 3.6, 15.0, false)
	z.call("lamp", Vector3(24.5,  2.0, -11.6), Color(0.24, 0.72, 1.00), 4.4, 16.0, false)  # Smuggler blue-glass lantern!
	z.call("lamp", Vector3(41.2,  2.35, -5.8), Color(1.00, 0.72, 0.34), 5.6, 26.0, false)  # Under-pier Tide Gauge & Sluice Vault!

	# ---- 8. Interactive Prompts ([E] & [Alt])
	z.call("u", "lighthouse_beacon", Vector3(58.0, 20.4, -3.0), "Ignite & Rotate the Fresnel Oil-Beacon Lens", func() -> void:
		host.call("action_toggle_beacon")
	, "use", {"reach": 4.2, "shapes": [beacon_rig["root"]]})
	z.call("u", "tide_gauge", Vector3(38.6, 1.5, -8.2), "Read the Monsoon High-Water & Cataract Gauge", func() -> void:
		host.call("note", "tide_gauge")
	, "look")
	z.call("u", "smuggler_lantern", Vector3(23.6, 1.1, -12.3), "Inspect the Lower-Quay Blue-Glass Signal Lantern", func() -> void:
		host.call("action_inspect_smuggler_lantern")
	)
	z.call("u", "sluice_vault", Vector3(61.2, 1.2, -1.2), "Check the Pierhead Sluice & Beacon Oil Pumps", func() -> void:
		host.call("note", "sluice_vault")
	, "look")
