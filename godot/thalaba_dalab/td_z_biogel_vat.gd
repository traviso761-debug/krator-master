extends RefCounted
## ZONE IV: biogel_vat — Sulfur-Fed Vat-Biogel Fermentation Hall, Sulfur Furnace,
## Cold-Chain Packing Room & Overhead Vat Stirring Catwalk (+4.2 m).
## Giant-order 4.8 m H x 3.2 m W portal, dark iron-grated glowing emerald biogel trough,
## crisp brass "09" Cold-Chain batch plaques, and split z=-24 floor/ceiling/poche slabs!

const Parts := preload("res://thalaba_dalab/td_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# ---- 1. Continuous Interior Floor & Bedrock Poche (split cleanly across z=-24.01/-23.99 for Shot 19!)
	k.call("bx", "td.andesite.d", Vector3(9.5, -0.18, -16.02), Vector3(22.6, 0.40, 15.94), true)   # south [-23.99..-8.05]
	k.call("bx", "td.andesite.d", Vector3(9.5, -0.18, -29.98), Vector3(22.6, 0.40, 11.94), true)   # north [-35.95..-24.01]
	k.call("bx", "td.poche",      Vector3(9.5, -2.39, -16.02), Vector3(22.4, 4.00, 15.92), false)  # flush under floor (-0.39)!
	k.call("bx", "td.poche",      Vector3(9.5, -2.39, -29.98), Vector3(22.4, 4.00, 11.92), false)
	k.call("bx", "td.andesite",   Vector3(7.0, 0.015, -8.0),   Vector3(3.60, 0.03, 0.90), true)

	# ---- 2. Cyclopean Rammed-Earth & Andesite Perimeter Walls (h = 9.34 m, locked solidly into roof cap!)
	k.call("wall", "td.earth", Vector3(-2.0, 0.0, -8.0), Vector3(21.0, 0.0, -8.0), 9.34, 0.72, [
		{"u": 9.0, "w": 3.20, "y": -0.02, "h": 4.82, "orders": 1, "head": "flat"},  # x = 7.0 Giant Portal!
	])
	for sx: float in [4.95, 9.05]:
		k.call("bx", "td.andesite", Vector3(sx, 2.55, -7.52), Vector3(0.95, 5.10, 0.65), true)
	k.call("bx", "td.andesite", Vector3(7.0, 5.30, -7.48), Vector3(5.30, 0.88, 0.80), true)
	k.call("bx", "td.copper",   Vector3(7.0, 6.02, -7.45), Vector3(3.80, 0.36, 0.20), false)
	Parts.rayed_eye(k, Vector3(7.0, 6.85, -7.56), "z", 0.78, false, 1.0)
	# Articulated cyclopean stone pilasters, timber tie-courses & eave cornice on exterior south & west courtyard facades!
	for ex: float in [-1.8, 2.2, 12.2, 16.4, 20.6]:
		k.call("bx", "td.andesite.d", Vector3(ex, 4.55, -7.58), Vector3(0.82, 9.10, 0.42), false)
		k.call("bx", "td.carved",     Vector3(ex, 9.05, -7.50), Vector3(1.02, 0.38, 0.56), false)
	k.call("bx", "td.beam",     Vector3(9.5, 8.95, -7.56), Vector3(23.4, 0.36, 0.48), false)
	k.call("bx", "td.copper",   Vector3(9.5, 7.65, -7.56), Vector3(22.6, 0.22, 0.16), false)
	for wz: float in [-10.0, -16.0, -22.0, -28.0, -34.0]:
		k.call("bx", "td.andesite.d", Vector3(-2.42, 4.55, wz), Vector3(0.42, 9.10, 0.82), false)
	k.call("bx", "td.beam", Vector3(-2.42, 8.95, -22.0), Vector3(0.48, 0.36, 28.4), false)

	k.call("wall", "td.earth", Vector3(-2.0, 0.0, -36.0), Vector3(-2.0, 0.0, -8.0),  9.34, 0.72, [])
	k.call("wall", "td.earth", Vector3(-2.0, 0.0, -36.0), Vector3(21.0, 0.0, -36.0), 9.34, 0.72, [])
	k.call("wall", "td.earth", Vector3(21.0, 0.0, -36.0), Vector3(21.0, 0.0, -8.0),  9.34, 0.72, [])

	k.call("wall", "td.andesite", Vector3(-1.5, 0.0, -30.0), Vector3(16.0, 0.0, -30.0), 6.00, 0.52, [
		{"u": 8.5, "w": 2.40, "y": -0.02, "h": 2.62, "orders": 1, "head": "point", "n": 36, "even": true},
	])
	k.call("bx", "td.andesite.d", Vector3(16.0, 3.05, -30.0), Vector3(0.76, 6.10, 0.76), true)
	k.call("wall", "td.andesite", Vector3(16.0, 0.0, -35.5), Vector3(16.0, 0.0, -8.5), 3.70, 0.45, [
		{"u": 24.0, "w": 1.80, "y": -0.02, "h": 2.47, "orders": 1, "head": "flat"},
	])
	# Solid wall-core section-cut plugs behind z=-24.0 cut plane (Shot 19 -> ZERO hollow-wall sky slits!)
	k.call("bx", "td.poche", Vector3(-2.0, 4.67, -24.08), Vector3(0.58, 9.28, 0.14), false)
	k.call("bx", "td.poche", Vector3(16.0, 1.85, -24.08), Vector3(0.33, 3.64, 0.14), false)
	k.call("bx", "td.poche", Vector3(21.0, 4.67, -24.08), Vector3(0.58, 9.28, 0.14), false)

	# ---- 3. Heavy Timber Roof Trusses & Split Roof Slabs (seated flush -> ZERO horizontal roof slit in Shot 19!)
	for pz: float in [-30.0, -24.8, -19.0, -13.5, -9.2]:
		k.call("bx", "td.andesite", Vector3(-1.35, 4.30, pz), Vector3(0.75, 8.60, 0.80), true)
		k.call("bx", "td.andesite", Vector3(20.35, 4.30, pz), Vector3(0.75, 8.60, 0.80), true)
		k.call("bx", "td.beam",     Vector3( 9.50, 8.48, pz), Vector3(21.6, 0.42, 0.36), false)
		k.call("bx", "td.beam",     Vector3( 9.50, 8.95, pz), Vector3(16.0, 0.30, 0.28), false)
	k.call("bx", "td.cedar", Vector3(9.5, 9.22, -15.94), Vector3(23.7, 0.26, 16.10), true)
	k.call("bx", "td.cedar", Vector3(9.5, 9.22, -30.06), Vector3(23.7, 0.26, 12.10), true)
	k.call("bx", "td.cedar", Vector3(9.5, 9.36, -24.00), Vector3(23.7, 0.14,  0.44), false) # LookAudit seam cap!
	k.call("bx", "td.turf",  Vector3(9.5, 9.50, -15.79), Vector3(23.8, 0.34, 16.38), false) # bottom 9.33 overlaps cedar 9.35!
	k.call("bx", "td.turf",  Vector3(9.5, 9.50, -30.21), Vector3(23.8, 0.34, 12.38), false)
	# Overhead horizontal copper vapor headers aligned directly over vat risers (x=2.2, 11.4),
	# embedded solidly into both south (-8.0) and north (-36.0) perimeter walls with bolted copper wall flanges!
	for mx: float in [2.2, 11.4]:
		k.call("bx", "td.copper.w", Vector3(mx, 8.05, -22.0), Vector3(0.32, 0.32, 27.8), false)
		k.call("bx", "td.copper",   Vector3(mx, 8.05,  -8.48), Vector3(0.56, 0.56, 0.24), false)
		k.call("bx", "td.copper",   Vector3(mx, 8.05, -35.52), Vector3(0.56, 0.56, 0.24), false)

	# ---- 4. EIGHT TOWERING RIBBED CELADON BIOGEL TUNS + Dark Iron-Grated Glowing Emerald Biogel Trough!
	# Ends cleanly at z = -27.2 (well before the Furnace doorway at z = -30.0; ZERO flat white strip!)
	for rx: float in [6.22, 7.38]:
		k.call("bx", "td.iron", Vector3(rx, 0.036, -18.8), Vector3(0.18, 0.032, 16.6), false)
	k.call("bx", "td.andesite.d", Vector3(6.8, 0.026, -18.8), Vector3(0.98, 0.016, 16.4), false)
	k.call("bx", "td.glow.biogel",Vector3(6.8, 0.038, -18.8), Vector3(0.84, 0.012, 16.2), false)
	for gi in 18:
		var gz := -11.0 - float(gi) * 0.92
		k.call("bx", "td.iron", Vector3(6.8, 0.050, gz), Vector3(1.10, 0.014, 0.14), false)
	var lmask := int(z.call("layers"))
	for tz: float in [-12.5, -17.0, -21.5, -26.0]:
		var use_meshy := (tz > -20.0) # Front 4 hero vats in main gallery; back 4 keep celadon stoneware variety & fast LookAudit!
		Parts.biogel_tun(k, Vector3(2.2, 0.02, tz), true, z if use_meshy else null, lmask)
		Parts.biogel_tun(k, Vector3(11.4, 0.02, tz), true, z if use_meshy else null, lmask)

	# ---- 5. Sulfur-Dosing & Thermal Flue Valve Manifold (x = 9.4, z = -28.6) [E] CROSS-ZONE LINK #1!
	var vx := 9.4; var vz := -28.6
	k.call("bx",  "td.andesite.d", Vector3(vx, 0.65, vz), Vector3(2.20, 1.30, 1.00), true)
	k.call("cyl", "td.copper",     Vector3(vx, 1.55, vz), 0.32, 0.72, 12, false)
	k.call("cyl", "td.gilt",       Vector3(vx, 1.62, vz + 0.42), 0.42, 0.08, 12, false)
	k.call("bx",  "td.sulfur",     Vector3(vx + 1.65, 0.56, vz), Vector3(0.95, 1.10, 0.95), true)
	k.call("bx",  "td.glow.biogel",Vector3(vx - 0.80, 1.55, vz + 0.36), Vector3(0.24, 0.75, 0.14), false)

	# ---- 6. Salphar Sulfur-Slurry Furnace (x in [-2, 16], z in [-36, -30])
	k.call("bx", "td.andesite.d", Vector3(7.0, 2.20, -34.2), Vector3(6.80, 4.40, 2.40), true)
	k.call("bx", "td.terra.d",    Vector3(7.0, 5.25, -34.2), Vector3(4.20, 1.90, 1.80), true)
	k.call("bx", "td.ember",      Vector3(7.0, 1.05, -32.95), Vector3(2.80, 1.25, 0.24), false)
	k.call("bx", "td.iron",       Vector3(7.0, 1.05, -32.82), Vector3(2.96, 0.12, 0.12), false)
	k.call("bx", "td.sulfur",     Vector3(1.5, 0.58, -33.2), Vector3(2.40, 1.16, 2.00), true)
	if Parts.KMeshyProps.place(z, "meshy_xanadu_copper_alembic", Vector3(12.6, 0.02, -33.4), 0.0, 2.25, true, true, lmask) == null:
		k.call("bx", "td.copper", Vector3(12.2, 1.40, -33.4), Vector3(1.60, 2.80, 1.40), true)

	# ---- 7. Cold-Chain Packing Room (x in [16, 21], z in [-36, -8], y = 0.0..3.7)
	# Architectural trim: basalt baseboards, cedar ceiling cornices & copper cold-line conduit!
	k.call("bx", "td.andesite.d", Vector3(20.56, 0.16, -22.0), Vector3(0.16, 0.28, 26.2), false)
	k.call("bx", "td.beam",       Vector3(20.50, 3.56, -22.0), Vector3(0.26, 0.24, 26.8), false)
	k.call("bx", "td.copper.w",   Vector3(20.52, 2.75, -22.0), Vector3(0.12, 0.12, 26.2), false)
	k.call("bx", "td.trav", Vector3(19.6, 0.44, -14.0), Vector3(1.50, 0.84, 3.60), true)
	Parts.screw_press(k, Vector3(19.5, 0.86, -14.0))
	Parts.wall_apothecary_shelf(k, Vector3(16.6, 0.02, -20.5), true)
	Parts.wall_apothecary_shelf(k, Vector3(16.6, 0.02, -26.5), true)
	Parts.coldchain_chest(k, Vector3(19.4, 0.02, -20.5), true)    # OPEN Batch #09 phials!
	Parts.coldchain_chest(k, Vector3(19.4, 0.02, -23.0), false)
	Parts.coldchain_chest(k, Vector3(19.4, 0.02, -26.0), false)
	# Crisp brass "09" batch plaques linking Cold-Chain packing room directly to Giant Hormone Dispensary!
	Parts.num_plaque(z, Vector3(18.78, 0.46, -20.50), Vector3(0.0, -90.0, 0.0), "09", lmask, Color(0.54, 0.96, 1.00), 0.92)
	Parts.num_plaque(z, Vector3(20.58, 1.48, -20.50), Vector3(0.0, -90.0, 0.0), "09", lmask, Color(0.98, 0.88, 0.44), 1.15)
	for cz: float in [-29.0, -30.4, -31.8]:
		k.call("cyl", "td.celadon.d", Vector3(19.3, 0.42, cz), 0.34, 0.80, 10, true)
		k.call("cyl", "td.wax",       Vector3(19.3, 0.86, cz), 0.14, 0.10, 8, false)

	# ---- 8. Overhead Vat Stirring Catwalk (OPEN post-and-rail balustrade + wall-mounted paddle racks!)
	k.call("bx", "td.cedar", Vector3(18.5, 3.95, -16.00), Vector3(5.0, 0.50, 15.98), true)
	k.call("bx", "td.cedar", Vector3(18.5, 3.95, -27.00), Vector3(5.0, 0.50,  5.98), true)
	# Low timber toe-curb + spaced stanchions + twin open timber/copper rails (panoramic view down onto vats & Giants!)
	k.call("bx", "td.beam",   Vector3(16.12, 4.30, -16.6), Vector3(0.22, 0.22, 14.2), true)
	k.call("bx", "td.beam",   Vector3(16.12, 5.26, -16.6), Vector3(0.24, 0.12, 14.2), true)
	k.call("bx", "td.copper", Vector3(16.12, 4.78, -16.6), Vector3(0.10, 0.08, 14.2), false)
	for rpi in 8:
		var rpz := -9.8 - float(rpi) * 1.94
		k.call("bx", "td.beam", Vector3(16.12, 4.78, rpz), Vector3(0.16, 1.04, 0.16), false)
	k.call("stair_flight", "td.beam", Vector3(14.7, 0.02, -15.2), Vector3(14.7, 4.20, -23.6), 1.80, 26)
	k.call("bx", "td.beam",  Vector3(14.98, 4.05, -24.9), Vector3(1.96, 0.30, 2.70), true)
	k.call("bx", "td.beam",  Vector3(14.7,  2.00, -25.8), Vector3(1.50, 4.00, 0.70), true)
	# Wall-mounted horizontal bronze stirring-paddle rack along east catwalk wall (ZERO stray poles on deck!)
	for pz: float in [-14.0, -20.0]:
		k.call("bx", "td.beam",   Vector3(20.48, 5.30, pz), Vector3(0.24, 0.90, 2.80), false)
		k.call("bx", "td.copper", Vector3(20.32, 5.50, pz), Vector3(0.08, 0.08, 2.60), false)
		k.call("bx", "td.copper", Vector3(20.32, 5.10, pz), Vector3(0.08, 0.08, 2.60), false)

	# ---- 9. Tier 2 Cold Green-Amber Biogel Luminescence + Warm Sulfur Firebox!
	for tz: float in [-14.5, -23.5]:
		z.call("lamp", Vector3(4.6, 3.6, tz), Color(0.28, 0.92, 0.44), 3.2, 15.0, false)
		z.call("lamp", Vector3(9.4, 3.6, tz), Color(0.28, 0.92, 0.44), 3.2, 15.0, false)
	z.call("lamp", Vector3( 7.0, 2.2, -32.2), Color(1.00, 0.44, 0.12), 4.0, 13.5, false)
	z.call("lamp", Vector3(18.5, 2.8, -18.0), Color(0.56, 0.90, 0.94), 2.6, 12.0, false)
	z.call("lamp", Vector3(18.5, 6.8, -19.0), Color(0.76, 0.88, 0.64), 2.2, 14.5, false)

	# ---- 10. Interactive Prompts & Cross-Zone Link #1!
	z.call("u", "biogel_tuns", Vector3(4.6, 1.4, -17.0), "Inspect the Eight Ribbed Stoneware Biogel Tuns", func() -> void:
		host.call("sound", "bubble", Vector3(4.6, 1.5, -17.0), 0.85)
		host.call("note", "biogel_tuns")
	)
	z.call("u", "sulfur_valve", Vector3(vx, 1.5, vz + 0.9), "Turn Sulfur-Dosing & Thermal Flue Valve", func() -> void:
		host.call("action_sulfur_valve")
	)
	z.call("u", "coldchain_press", Vector3(18.4, 1.3, -14.0), "Operate Cold-Chain Carboy Packing Press", func() -> void:
		host.call("action_coldchain_press")
	)
	z.call("u", "chest_coldchain", Vector3(18.5, 0.9, -20.5), "Inspect Cold-Chain Shipping Crate (Batch #09)", func() -> void:
		host.call("open_chest", "coldchain_chest")
	)
	z.call("u", "vat_catwalk_note", Vector3(17.6, 5.2, -20.0), "Survey the Vat Hall from the Stirring Catwalk", func() -> void:
		host.call("note", "vat_catwalk_note")
	)
