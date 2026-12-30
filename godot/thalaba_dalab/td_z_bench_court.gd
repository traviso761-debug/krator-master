extends RefCounted
## ZONE I: bench_court — Tiwanaku Toll Trilithon, East Bench Avenue & Sun-Basking Courtyard.
## Open crisp highland air (1,507 m Cfb, 12 °C), Giant-order scale throughout (>= 4.8 m clear),
## sealed Thalaba Shumar-stone street approach, battered rammed-earth gate wings, solid split
## E-W & N-S section cuts, and staggered highland Andean/Tibetan escarpments (0 horizon voids!).

const Parts := preload("res://thalaba_dalab/td_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# ---- 1. Continuous Walkable Ground Slabs (split cleanly at x = -19.01/-18.99 for solid N-S cut!)
	k.call("bx", "td.andesite", Vector3(-41.0,  -0.25, 0.0), Vector3(14.0,  0.50, 18.0), true)    # trilithon_gate [-48,-34] x [-9,+9]
	k.call("bx", "td.shumar",   Vector3(-26.505,-0.25, 0.0), Vector3(14.99, 0.50, 24.0), true)    # sun_courtyard west [-34,-19.01]
	k.call("bx", "td.shumar",   Vector3(-10.495,-0.25, 0.0), Vector3(16.99, 0.50, 24.0), true)    # sun_courtyard east [-18.99,-2]
	k.call("bx", "td.andesite", Vector3( 11.87, -0.25, -6.2), Vector3(27.66, 0.50, 3.8), true)    # flat y=0 north shoulder [-1.96,+25.7]
	k.call("bx", "td.andesite", Vector3(  8.0,  -0.25,  1.8), Vector3(20.0, 0.50, 12.4), true)    # east_causeway main [-2,+18] x [-4.4,+8.0]
	# Solid subterranean highland rock/earth poche flush under courtyard & avenue (split at x=-19.02/-18.98!)
	k.call("bx", "td.poche", Vector3(-26.51, -2.51, 0.0), Vector3(14.98, 4.00, 24.0), false)
	k.call("bx", "td.poche", Vector3(-10.49, -2.51, 0.0), Vector3(16.98, 4.00, 24.0), false)
	k.call("bx", "td.poche", Vector3(-41.0,  -2.51, 0.0), Vector3(14.0,  4.00, 18.0), false)

	# ---- 2. Gentle Giant-Order Ramp (+0.0 -> +0.60 m over x in [+18, +24.2], z in [-4.2, +7.8]) up to Giant Guardhouse!
	k.call("stair_flight", "td.andesite.d", Vector3(17.9, 0.0, 1.8), Vector3(24.18, 0.60, 1.8), 11.8, 6)
	k.call("bx", "td.andesite", Vector3(25.16, 0.15, 1.8), Vector3(1.88, 0.90, 11.8), true)
	k.call("bx", "td.andesite.d", Vector3(22.0, 0.22, -4.18), Vector3(8.2, 0.54, 0.24), true)

	# ---- 3. Axial Copper-and-Turquoise Radiating Eye Pavement Runner & Courtyard Medallion (strictly non-coplanar!)
	k.call("bx", "td.andesite.d", Vector3(-26.52, 0.016, 0.0), Vector3(14.8, 0.024, 3.20), false)
	k.call("bx", "td.andesite.d", Vector3(-10.48, 0.016, 0.0), Vector3(16.8, 0.024, 3.20), false)
	k.call("bx", "td.andesite.d", Vector3(  8.00, 0.016, 0.0), Vector3(19.6, 0.024, 3.20), false)
	k.call("cyl", "td.andesite.d", Vector3(-19.0, 0.032, 0.0), 3.74, 0.014, 24, false)
	k.call("cyl", "td.kashi",      Vector3(-19.0, 0.046, 0.0), 3.45, 0.014, 24, false)
	k.call("cyl", "td.copper",     Vector3(-19.0, 0.060, 0.0), 2.25, 0.014, 20, false)
	k.call("cyl", "td.shumar",     Vector3(-19.0, 0.072, 0.0), 1.35, 0.012, 16, false)
	k.call("cyl", "td.gilt",       Vector3(-19.0, 0.084, 0.0), 0.52, 0.012, 12, false)

	# ---- 4. Monumental Tiwanaku Toll Trilithon (x = -41.5, 4.8 m H x 3.4 m W clear!) & Battered Gate Wings!
	Parts.trilithon_gate(k, -41.5, 0.0, 0.0)
	for s: float in [-1.0, 1.0]:
		# Stepped cyclopean battered basalt plinth + rammed-earth body + cedar tie-lintels + overhanging turf cap!
		k.call("bx", "td.andesite.d", Vector3(-41.5, 0.65, s * 7.2), Vector3(2.10, 1.30, 5.40), true)
		k.call("bx", "td.earth",      Vector3(-41.5, 2.75, s * 7.2), Vector3(1.56, 2.95, 5.10), true)
		k.call("bx", "td.beam",       Vector3(-41.5, 2.25, s * 7.2), Vector3(1.74, 0.22, 5.20), false)
		k.call("bx", "td.beam",       Vector3(-41.5, 3.65, s * 7.2), Vector3(1.74, 0.22, 5.20), false)
		k.call("bx", "td.copper",     Vector3(-42.34, 2.95, s * 7.2), Vector3(0.08, 0.72, 1.35), false)
		k.call("bx", "td.turf",       Vector3(-41.5, 4.46, s * 7.2), Vector3(1.92, 0.44, 5.46), false)
		# Outer Thalaba street flank walls enclosing the west approach cleanly!
		k.call("bx", "td.andesite.d", Vector3(-49.2, 0.50, s * 9.5), Vector3(14.8, 1.00, 1.15), true)
		k.call("bx", "td.shumar.d",   Vector3(-49.2, 1.85, s * 9.5), Vector3(14.6, 1.72, 0.90), true)
		k.call("bx", "td.beam",       Vector3(-49.2, 2.82, s * 9.5), Vector3(14.8, 0.22, 1.06), false)
	# Courtyard corner connector walls sealing gaps between Trilithon yard, Healers' Hall, Clinic, Vat & Garden
	k.call("bx", "td.shumar.d", Vector3(-34.2, 1.50, -10.4), Vector3(0.95, 3.00, 3.20), true)
	k.call("bx", "td.shumar.d", Vector3(-34.2, 1.50,  10.4), Vector3(0.95, 3.00, 3.20), true)
	k.call("bx", "td.earth",    Vector3( -3.0, 1.80, -10.0), Vector3(2.05, 3.60, 4.00), true)
	k.call("bx", "td.turf",     Vector3( -3.0, 3.76, -10.0), Vector3(2.20, 0.30, 4.16), false)
	k.call("bx", "td.earth",    Vector3( -3.0, 1.80,  10.0), Vector3(2.05, 3.60, 4.00), true)
	k.call("bx", "td.turf",     Vector3( -3.0, 3.76,  10.0), Vector3(2.20, 0.30, 4.16), false)

	# ---- 5. Roadside Sulfur & Barley Weigh-Beam (x = -37.2, z = -5.8) [E]
	var wx := -37.2; var wz := -5.8
	k.call("bx", "td.andesite.d", Vector3(wx, 0.20, wz), Vector3(3.40, 0.40, 1.80), true)
	for sx: float in [-1.25, 1.25]:
		k.call("bx", "td.beam", Vector3(wx + sx, 1.55, wz), Vector3(0.24, 2.70, 0.24), true)
	k.call("bx", "td.beam", Vector3(wx, 2.95, wz), Vector3(2.90, 0.26, 0.28), false)
	k.call("bx", "td.iron", Vector3(wx, 2.48, wz), Vector3(2.20, 0.10, 0.10), false)
	for sx: float in [-0.88, 0.88]:
		k.call("cyl", "td.iron", Vector3(wx + sx, 1.72, wz), 0.032, 1.48, 6, false)
		k.call("bx", "td.cedar", Vector3(wx + sx, 0.96, wz), Vector3(0.76, 0.08, 0.76), false)
	k.call("bx", "td.sulfur",      Vector3(wx - 0.88, 1.20, wz), Vector3(0.54, 0.38, 0.54), false)
	k.call("bx", "td.cloth.ochre", Vector3(wx + 0.88, 1.22, wz), Vector3(0.56, 0.42, 0.52), false)
	k.call("bx", "td.sulfur",      Vector3(wx - 2.35, 0.42, wz + 0.30), Vector3(0.95, 0.84, 0.85), true)
	k.call("bx", "td.cloth.ochre", Vector3(wx + 2.35, 0.45, wz + 0.20), Vector3(1.10, 0.90, 0.90), true)

	# ---- 6. Dalab Pack-Lizard Hitching Rail & 2 Sculpted Pack-Lizards (x = -38.0, z = +6.0)
	k.call("bx", "td.beam", Vector3(-37.8, 0.55, 7.6), Vector3(6.40, 0.14, 0.14), false)
	for hx: float in [-40.8, -37.8, -34.8]:
		k.call("bx", "td.beam", Vector3(hx, 0.55, 7.6), Vector3(0.18, 1.10, 0.18), true)
	Parts.pack_lizard(k, Vector3(-39.2, 0.0, 5.8), 0.22)
	Parts.pack_lizard(k, Vector3(-35.6, 0.0, 6.2), -0.35)

	# ---- 7. Three South-Facing Cedar Sun-Basking Benches (strictly on solid masonry bay clear of x=-26 & x=-11 doors!)
	for bx: float in [-22.1, -18.5, -14.9]:
		Parts.sun_bench(k, Vector3(bx, 0.0, -10.2), 2.55, true)
	for px: float in [-30.4, -6.8]:
		k.call("bx", "td.andesite", Vector3(px, 0.42, -9.6), Vector3(1.85, 0.84, 1.65), true)
		k.call("bx", "td.soil",     Vector3(px, 0.86, -9.6), Vector3(1.45, 0.08, 1.25), false)
		Parts.hearth_sapling(k, Vector3(px, 0.88, -9.6), 0.72, false)

	# ---- 8. Dagod's Token Exchange Post Pavilion (x = -9.5, z = +7.5) [E] TradeWindow!
	var tx := -9.5; var tz := 7.6
	k.call("bx", "td.shumar.d", Vector3(tx, 0.14, tz), Vector3(5.60, 0.28, 4.20), true)
	for cx: float in [-2.45, 2.45]:
		for cz: float in [-1.75, 1.75]:
			k.call("bx", "td.carv.w", Vector3(tx + cx, 1.68, tz + cz), Vector3(0.28, 2.86, 0.28), true)
	k.call("bx", "td.beam",      Vector3(tx, 3.18, tz), Vector3(5.65, 0.34, 4.25), false)
	k.call("bx", "td.hide.roof", Vector3(tx, 3.48, tz), Vector3(6.10, 0.18, 4.70), false)
	k.call("bx", "td.copper",    Vector3(tx, 3.68, tz), Vector3(1.60, 0.24, 1.20), false)
	Parts.rayed_eye(k, Vector3(tx, 3.18, tz - 2.15), "z", 0.45, false, -1.0)
	k.call("bx",  "td.trav",   Vector3(tx, 0.68, tz - 1.10), Vector3(3.80, 0.92, 0.82), true)
	k.call("cyl", "td.kashi",  Vector3(tx - 0.80, 1.22, tz - 1.10), 0.22, 0.14, 12, false)
	k.call("cyl", "td.gilt",   Vector3(tx + 0.70, 1.22, tz - 1.10), 0.18, 0.12, 12, false)
	k.call("cyl", "td.copper", Vector3(tx - 2.10, 0.66, tz - 1.70), 0.38, 0.76, 12, true)
	k.call("cyl", "td.ember",  Vector3(tx - 2.10, 1.08, tz - 1.70), 0.28, 0.12, 10, false)
	Parts.hanging_lamp(k, Vector3(tx - 1.5, 2.55, tz - 1.3), 3.05, "td.glow.fire")
	Parts.hanging_lamp(k, Vector3(tx + 1.5, 2.55, tz - 1.3), 3.05, "td.glow.fire")
	k.call("bx", "td.andesite",   Vector3(-37.8, 0.34, 4.1), Vector3(1.90, 0.68, 0.82), true)
	k.call("bx", "td.water.rill", Vector3(-37.8, 0.64, 4.1), Vector3(1.62, 0.10, 0.56), false)

	# ---- 9. Sculpted Cahokian/Thracian Turf Mound ABOVE Seed Vault & Relic Shrine (100% split at z=-24.02/-23.98!)
	# Lower stone terrace over amphora_vault (x: 22..37.4, y: 0.72..1.92) split cleanly across z = -24.02 / -23.98!
	k.call("bx", "td.andesite", Vector3(29.7, 1.32, -19.89), Vector3(15.4, 1.20,  8.18), true)
	k.call("bx", "td.andesite", Vector3(29.7, 1.32, -32.11), Vector3(15.4, 1.20, 16.18), true)
	# Perimeter stone retaining parapet around Relic Shrine roof edge (east wall split across z=-24.02/-23.98!)
	k.call("bx", "td.andesite", Vector3(44.0,  0.96, -15.35), Vector3(13.2, 1.92,  0.60), true)
	k.call("bx", "td.andesite", Vector3(44.0,  0.96, -40.65), Vector3(13.2, 1.92,  0.60), true)
	k.call("bx", "td.andesite", Vector3(50.65, 0.96, -19.82), Vector3( 0.60, 1.92,  8.32), true)
	k.call("bx", "td.andesite", Vector3(50.65, 0.96, -32.18), Vector3( 0.60, 1.92, 16.32), true)
	# Stepped Earth & Turf Mound crowning cleanly ABOVE y = +1.94 (split across z=-24.02/-23.98 for solid E-W section!)
	k.call("bx", "td.earth",    Vector3(36.0, 2.58, -19.71), Vector3(28.0, 1.26,  8.52), true)
	k.call("bx", "td.earth",    Vector3(36.0, 2.58, -32.29), Vector3(28.0, 1.26, 16.52), true)
	k.call("bx", "td.turf",     Vector3(36.0, 3.68, -20.71), Vector3(23.6, 0.94,  6.52), false)
	k.call("bx", "td.turf",     Vector3(36.0, 3.68, -31.29), Vector3(23.6, 0.94, 14.52), false)
	k.call("bx", "td.turf",     Vector3(36.0, 4.52, -22.21), Vector3(16.8, 0.74,  3.52), false)
	k.call("bx", "td.turf",     Vector3(36.0, 4.52, -29.79), Vector3(16.8, 0.74, 11.52), false)
	k.call("bx", "td.andesite", Vector3(36.0, 5.24, -28.0),  Vector3( 3.6, 0.72,  3.6), false)
	Parts.rayed_eye(k, Vector3(36.0, 5.24, -26.15), "z", 0.72, false, 1.0)
	# Stone portal hood over the descending Seed Vault Dromos (x:[21.5,25.5], z = -8.0)
	k.call("bx", "td.andesite", Vector3(21.4, 1.45, -8.3),  Vector3(0.65, 2.90, 1.10), true)
	k.call("bx", "td.andesite", Vector3(25.6, 1.45, -8.3),  Vector3(0.65, 2.90, 1.10), true)
	k.call("bx", "td.carved",   Vector3(23.5, 2.95, -8.3),  Vector3(5.00, 0.65, 1.35), true)
	k.call("bx", "td.turf",     Vector3(23.5, 3.45, -11.5), Vector3(4.90, 0.55, 7.60), false)

	# ---- 10. SEALED SURROUNDING THALABA UPLAND TERRAIN & STEPPED HIGHLAND RIDGES (ZERO HORIZON VOIDS!)
	# Fill EVERY exterior gap around the compound while keeping all subterranean vault footprints 100% clear!
	# West-north & west-south flanks beside Trilithon yard (x:[-48.5..-34.2], z:[-42..-9.1] and [+9.1..+42])
	k.call("bx", "td.hill", Vector3(-41.35, -0.34, -25.6), Vector3(14.3, 0.56, 32.8), false)
	k.call("bx", "td.hill", Vector3(-41.35, -0.34,  25.6), Vector3(14.3, 0.56, 32.8), false)
	# North & south interstitial strips cleanly outside buildings (z:[-42..-36.4] & [+38.4..+42], split on x=-19!)
	k.call("bx", "td.hill",  Vector3(-26.75, -0.34, -39.2), Vector3(15.2, 0.56,  5.6), false)
	k.call("bx", "td.hill",  Vector3(  1.25, -0.34, -39.2), Vector3(40.2, 0.56,  5.6), false)
	k.call("bx", "td.poche", Vector3(-26.75, -2.51, -38.9), Vector3(15.2, 3.76,  6.2), false)
	k.call("bx", "td.poche", Vector3(  1.25, -2.51, -38.9), Vector3(40.2, 3.76,  6.2), false)
	k.call("bx", "td.hill", Vector3(-26.75, -0.34,  40.2), Vector3(15.2, 0.56,  3.6), false)
	k.call("bx", "td.hill", Vector3( 17.25, -0.34,  40.2), Vector3(72.2, 0.56,  3.6), false)
	# Southeast lawn south of Giant Hall & east of Gene-Garden (x:[22.4..52.8], z:[14.4..38.3])
	k.call("bx", "td.hill", Vector3( 37.60, -0.34,  26.35), Vector3(30.4, 0.56, 23.9), false)
	var in_open_world := host != null and bool(host.get("is_open_world"))
	if not in_open_world:
		# Massive continuous highland plateau skirts extending out to ±165 m in all 4 directions (standalone hub only)!
		k.call("bx", "td.hill", Vector3(-108.0, -0.36,   0.0), Vector3(119.0, 0.60, 320.0), false)
		k.call("bx", "td.hill", Vector3( 112.0,  0.18,   0.0), Vector3(118.0, 0.90, 320.0), false)
		k.call("bx", "td.hill", Vector3(   4.0, -0.36, -101.0), Vector3(106.0, 0.60, 118.0), false)
		k.call("bx", "td.hill", Vector3(   4.0, -0.36,  101.0), Vector3(106.0, 0.60, 118.0), false)
		# West cobblestone road apron approaching Trilithon from Thalaba Market (x:[-72..-48.1], z:[-8.8..+8.8])
		k.call("bx", "td.shumar.d", Vector3(-60.05, -0.26, 0.0), Vector3(23.9, 0.52, 17.6), false)
		# Thalaba's Three Circular Stone Threshing Floors to the West
		for tf_z: float in [-18.0, 0.0, 18.0]:
			k.call("cyl", "td.shumar.d",   Vector3(-64.0, -0.06, tf_z), 6.2, 0.34, 18, false)
			k.call("cyl", "td.cloth.ochre",Vector3(-64.0,  0.18, tf_z), 4.4, 0.12, 14, false)
		# Layered Thalaba Shumar-stone & timber-eaved hillside houses framing the street, Trilithon vista & flanks!
		var thal_houses := [
			[Vector3(-54.0, 2.7, -15.5), Vector3(13.0, 5.6,  9.5)],
			[Vector3(-54.0, 2.9,  15.5), Vector3(13.0, 6.0,  9.5)],
			[Vector3(-76.0, 3.2,  -7.5), Vector3(12.0, 6.4,  9.0)],
			[Vector3(-78.0, 3.8,   7.0), Vector3(13.0, 7.6, 10.0)],
			[Vector3(-92.0, 4.4,   0.0), Vector3(14.0, 8.8, 16.0)],
			[Vector3(-66.0, 3.2, -32.0), Vector3(14.0, 6.6, 11.0)],
			[Vector3(-66.0, 3.4,  32.0), Vector3(14.0, 7.0, 11.0)],
			[Vector3(-42.0, 2.8, -58.0), Vector3(16.0, 5.8, 10.0)],
			[Vector3(-18.0, 3.0, -58.0), Vector3(16.0, 6.2, 10.5)],
			[Vector3( 12.0, 3.4, -52.0), Vector3(15.0, 7.0, 10.5)],
			[Vector3( 66.0, 4.2, -26.0), Vector3(14.0, 8.2, 14.0)],
			[Vector3( 68.0, 4.0,  22.0), Vector3(16.0, 7.8, 14.0)],
			[Vector3(-42.0, 2.8,  50.0), Vector3(15.0, 6.0, 10.0)],
			[Vector3(  8.0, 3.0,  52.0), Vector3(18.0, 6.4, 10.5)],
		]
		for hb: Array in thal_houses:
			var p: Vector3 = hb[0]; var sz: Vector3 = hb[1]
			k.call("bx", "td.andesite.d", Vector3(p.x, 0.60, p.z), Vector3(sz.x + 0.36, 1.24, sz.z + 0.36), false)
			k.call("bx", "td.shumar",     p, sz, false)
			k.call("bx", "td.beam",       Vector3(p.x, p.y + sz.y * 0.14, p.z), Vector3(sz.x + 0.24, 0.22, sz.z + 0.24), false)
			# Recessed dark highland timber-framed window bays on east/west facades facing the Trilithon approach!
			for wz_o: float in [-sz.z * 0.24, sz.z * 0.24]:
				k.call("bx", "td.scrub", Vector3(p.x + sz.x * 0.50 + 0.02, p.y + 0.65, p.z + wz_o), Vector3(0.08, 1.15, 1.35), false)
				k.call("bx", "td.beam",  Vector3(p.x + sz.x * 0.50 + 0.07, p.y + 1.28, p.z + wz_o), Vector3(0.14, 0.14, 1.55), false)
			k.call("bx", "td.beam", p + Vector3(0, sz.y * 0.5 + 0.25, 0), Vector3(sz.x + 1.1, 0.52, sz.z + 1.1), false)
			k.call("bx", "td.turf", p + Vector3(0, sz.y * 0.5 + 0.62, 0), Vector3(sz.x + 0.3, 0.26, sz.z + 0.3), false)
		# Broad Natural Layered Highland Mesetas & Stepped Escarpments (incl. west ridge behind Trilithon vista!)
		var ridges := [
			[Vector3(-130, 0,    0), Vector3(48, 28, 92), -0.9],
			[Vector3(-115, 0, -110), Vector3(82, 22, 42), -1.2],
			[Vector3( -32, 0, -125), Vector3(96, 32, 46), -1.5],
			[Vector3(  58, 0, -120), Vector3(88, 36, 48), -1.8],
			[Vector3( 132, 0,  -95), Vector3(54, 28, 72), -2.1],
			[Vector3( 138, 0,   12), Vector3(52, 24, 96), -2.4],
			[Vector3( 122, 0,  112), Vector3(68, 28, 54), -2.7],
			[Vector3( -92, 0,  118), Vector3(94, 24, 48), -3.0],
		]
		for rg: Array in ridges:
			var rp: Vector3 = rg[0]; var rs: Vector3 = rg[1]; var by: float = float(rg[2])
			k.call("bx", "td.hill", Vector3(rp.x, by + rs.y * 0.28, rp.z), Vector3(rs.x, rs.y * 0.56, rs.z), false)
			k.call("bx", "td.crag", Vector3(rp.x + rs.x * 0.06, by + rs.y * 0.68, rp.z - rs.z * 0.08),
				Vector3(rs.x * 0.70, rs.y * 0.52, rs.z * 0.66), false)
			k.call("bx", "td.crag", Vector3(rp.x - rs.x * 0.08, by + rs.y * 1.02, rp.z - rs.z * 0.14),
				Vector3(rs.x * 0.40, rs.y * 0.34, rs.z * 0.40), false)
	# Unified sub-alley bedrock poche & paving strips between Healers', Vat Hall & Seed Vault (ZERO Shot 19 slits!)
	k.call("bx", "td.andesite.d", Vector3(-3.0, -0.22, -19.89), Vector3(2.40, 0.38,  8.18), false)
	k.call("bx", "td.andesite.d", Vector3(-3.0, -0.22, -30.11), Vector3(2.40, 0.38, 12.18), false)
	k.call("bx", "td.poche",      Vector3(-3.0, -2.44, -19.89), Vector3(2.56, 3.92,  8.18), false)
	k.call("bx", "td.poche",      Vector3(-3.0, -2.44, -30.11), Vector3(2.56, 3.92, 12.18), false)
	k.call("bx", "td.poche",      Vector3(21.5, -2.46, -19.89), Vector3(1.80, 3.88,  8.18), false)
	k.call("bx", "td.poche",      Vector3(21.5, -2.46, -30.11), Vector3(1.80, 3.88, 12.18), false)

	# ---- 11. Courtyard Braziers & Warm Firelight (clear of seated sun-basking benches & bonsai planters!)
	var braziers := [
		Vector3(-34.8, 0.0, -4.2), Vector3(-34.8, 0.0,  4.2),
		Vector3(-31.8, 0.0, -4.8), Vector3(  1.5, 0.0, -5.8),
		Vector3( 16.5, 0.0,  5.6),
	]
	for bp: Vector3 in braziers:
		k.call("cyl", "td.andesite.d", bp + Vector3(0, 0.55, 0), 0.36, 1.10, 8, true)
		k.call("cyl", "td.copper",     bp + Vector3(0, 1.22, 0), 0.44, 0.28, 10, false)
		k.call("cyl", "td.ember",      bp + Vector3(0, 1.38, 0), 0.34, 0.12, 10, false)
	z.call("lamp", Vector3(-9.5, 2.6, 7.6),   Color(1.0, 0.66, 0.28), 2.6, 14.0, false)
	z.call("lamp", Vector3(-37.2, 2.5, -5.2), Color(1.0, 0.70, 0.34), 2.0, 13.0, false)
	z.call("lamp", Vector3(-19.0, 3.2, -7.8), Color(1.0, 0.76, 0.42), 1.8, 16.0, false)
	z.call("lamp", Vector3( 14.0, 3.2,  0.0), Color(0.96, 0.78, 0.48), 1.8, 16.0, false)

	# ---- 12. Interactive Prompts ([E] & [Alt])
	z.call("u", "trilithon_gate", Vector3(-41.5, 2.2, -2.5), "Examine the Tiwanaku Toll Trilithon", func() -> void:
		host.call("note", "trilithon_gate")
	)
	z.call("u", "weigh_beam", Vector3(wx, 1.4, wz + 0.9), "Weigh Salphar sulfur & Thalaba barley", func() -> void:
		host.call("sound", "stone", Vector3(wx, 1.2, wz), 0.75)
		host.call("note", "weigh_beam")
	)
	z.call("u", "lizard_rail", Vector3(-37.5, 1.1, 6.2), "Inspect the Dalab pack-lizards", func() -> void:
		host.call("note", "lizard_rail")
	)
	z.call("u", "sun_benches", Vector3(-18.5, 0.9, -9.4), "Observe the south-facing sun-basking benches", func() -> void:
		host.call("note", "sun_benches")
	)
	z.call("u", "token_post", Vector3(tx, 1.3, tz - 1.6), "Trade at Dagod's Token Exchange Post", func() -> void:
		host.call("open_token_trade")
	)
