extends RefCounted
## ZONE V: retreat_lobby — Unified Warm Gilded-Saffron & Carved Rosewood Aristocratic Reception:
## Screening Lattice Gatehouse (2.60x3.40 m smooth pointed arch receiving Palanquin Ramp!),
## Bath-Master's Jade-Tally & Guest Register Desk, Carved Arched Brocade Wall Niche, Glowing
## Pierced-Brass Incense Braziers, Noble Silk Wardrobe, and Guard Ante-Room.
## Cleanly split across Z = -5.02 for Shot 20 transverse section cut!

const Parts := preload("res://maiti_bathhouse/mb_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# ---- 1. FLOOR SLABS AT y = +3.20 m (strictly clear of Z = -5.02 for Shot 20!)
	k.call("bx", "mb.marble", Vector3(-23.0, 2.95, -6.515), Vector3(22.0, 0.50,  2.97), true)
	k.call("bx", "mb.marble", Vector3(-23.0, 2.95,  1.495), Vector3(22.0, 0.50, 13.01), true)
	k.call("bx", "mb.marble", Vector3(-28.0, 2.95, 11.000), Vector3(12.0, 0.50,  6.00), true)
	k.call("bx", "mb.poche",  Vector3(-23.0, -2.21, -6.515), Vector3(22.0, 9.80,  2.97), false)
	k.call("bx", "mb.poche",  Vector3(-23.0, -2.21,  1.495), Vector3(22.0, 9.80, 13.01), false)
	k.call("bx", "mb.poche",  Vector3(-28.0, -2.21, 11.000), Vector3(12.0, 9.80,  5.96), false)
	k.call("bx", "mb.rug", Vector3(-27.5, 3.215, -1.6), Vector3(7.6, 0.022, 4.4), false)
	k.call("bx", "mb.rug", Vector3(-17.0, 3.215,  0.8), Vector3(6.6, 0.022, 8.2), false)

	# ---- 2. GUARD ANTE-ROOM & 13-STEP MARBLE ENTRY STAIR (x:[-22,-12], z:[8,18], y:+1.2 -> +3.2 m!)
	k.call("bx", "mb.sinter", Vector3(-17.0, 0.95, 13.0), Vector3(10.0, 0.50, 10.2), true)
	k.call("bx", "mb.poche",  Vector3(-17.0, -2.51, 13.0), Vector3(10.0, 6.40, 10.0), false)
	k.call("stair_flight", "mb.marble", Vector3(-17.6, 1.20, 12.6), Vector3(-17.6, 3.20, 8.05), 3.20, 13)
	k.call("wall", "mb.sandstone", Vector3(-12.0, 1.2,  8.0), Vector3(-12.0, 1.2, 18.0), 5.7, 0.55, [
		{"u": 5.0, "w": 2.40, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.sandstone", Vector3(-22.0, 1.2, 18.0), Vector3(-12.0, 1.2, 18.0), 5.7, 0.55, [])
	k.call("wall", "mb.sandstone", Vector3(-22.0, 1.2, 14.0), Vector3(-22.0, 1.2, 18.0), 5.7, 0.55, [])
	k.call("bx",   "mb.sandstone", Vector3(-22.0, 4.05, 14.0), Vector3(0.64, 5.72, 0.64), true)
	# Warm exterior sandstone plinth masonry + articulated Timurid blind pointed-arch bays facing the quay (Shot 01/02!)
	# Plinth sits cleanly proud at z=18.24 / 14.24; stringcourse stays strictly within wall bounds (ZERO protruding bar!)
	k.call("bx", "mb.sandstone", Vector3(-17.0, 0.60, 18.24), Vector3(9.80, 1.22, 0.22), false)
	k.call("bx", "mb.sandstone", Vector3(-28.0, 1.60, 14.24), Vector3(11.60, 3.22, 0.22), false)
	k.call("bx", "mb.trav",      Vector3(-28.0, 3.24, 14.30), Vector3(11.20, 0.12, 0.12), false)
	k.call("bx", "mb.trav",      Vector3(-17.2, 1.24, 18.30), Vector3( 8.90, 0.12, 0.12), false)
	for ax_q: float in [-31.0, -25.0]:
		k.call("bx", "mb.turq", Vector3(ax_q, 4.70, 14.30), Vector3(3.10, 2.50, 0.08), false)
		k.call("vault_arch", "mb.sandstone", Vector3(ax_q - 1.56, 0.0, 14.38), Vector3(ax_q + 1.56, 0.0, 14.38), 5.00, 5.90, 0.14, 8)
		k.call("bx", "mb.sandstone", Vector3(ax_q - 1.72, 4.70, 14.36), Vector3(0.32, 3.10, 0.18), false)
		k.call("bx", "mb.sandstone", Vector3(ax_q + 1.72, 4.70, 14.36), Vector3(0.32, 3.10, 0.18), false)
	for ax_g: float in [-19.4, -14.6]:
		k.call("bx", "mb.turq", Vector3(ax_g, 3.65, 18.30), Vector3(3.20, 3.60, 0.08), false)
		k.call("vault_arch", "mb.sandstone", Vector3(ax_g - 1.62, 0.0, 18.38), Vector3(ax_g + 1.62, 0.0, 18.38), 4.45, 5.42, 0.14, 8)
		k.call("bx", "mb.sandstone", Vector3(ax_g - 1.78, 3.85, 18.36), Vector3(0.32, 4.80, 0.18), false)
		k.call("bx", "mb.sandstone", Vector3(ax_g + 1.78, 3.85, 18.36), Vector3(0.32, 4.80, 0.18), false)
	k.call("bx", "mb.cedar",       Vector3(-17.0, 6.95, 16.0), Vector3(10.4, 0.44, 4.4), true)
	k.call("bx", "mb.verdigris",   Vector3(-17.0, 7.28, 16.0), Vector3(10.6, 0.24, 4.6), false)

	# ---- 3. PERIMETER & INTERIOR WALLS OF RETREAT LOBBY (with smooth curved Timurid pointed arches!)
	k.call("wall", "mb.sandstone", Vector3(-34.0, 3.2, -8.0), Vector3(-34.0, 3.2, 14.0), 3.7, 0.60, [
		{"u": 6.0, "w": 2.60, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
	])
	for sz: float in [-3.42, -0.58]:
		k.call("bx", "mb.rosewood", Vector3(-33.65, 4.90, sz), Vector3(0.24, 3.38, 0.26), false)
		k.call("bx", "mb.gilt",     Vector3(-33.52, 4.90, sz), Vector3(0.06, 3.10, 0.12), false)
	k.call("wall", "mb.brick", Vector3(-34.0, 3.2, -8.0), Vector3(-12.0, 3.2, -8.0), 3.7, 0.55, [
		{"u": 20.0, "w": 2.20, "y": -0.02, "h": 2.77, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.sandstone", Vector3(-34.0, 3.2, 14.0), Vector3(-22.0, 3.2, 14.0), 3.7, 0.55, [])
	k.call("wall", "mb.brick",     Vector3(-22.0, 3.2,  8.0), Vector3(-12.0, 3.2,  8.0), 3.7, 0.50, [
		{"u": 4.4, "w": 2.60, "y": -0.02, "h": 2.72, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.rosewood", Vector3(-22.0, 3.2, -8.0), Vector3(-22.0, 3.2, 14.0), 3.7, 0.45, [
		{"u":  6.0, "w": 2.40, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},
		{"u": 14.0, "w": 1.80, "y": -0.02, "h": 2.57, "orders": 1, "head": "flat"},
	])
	# Structural masonry support closing underside of x=-22 rosewood wall above Guard Anteroom (y=1.2..3.22 -> backs=0!)
	k.call("bx", "mb.sandstone", Vector3(-22.0, 2.21, 10.85), Vector3(0.50, 2.04, 5.70), true)
	k.call("wall", "mb.rosewood", Vector3(-34.0, 3.2,  4.0), Vector3(-22.0, 3.2,  4.0), 3.7, 0.45, [
		{"u":  6.0, "w": 2.00, "y": -0.02, "h": 2.62, "orders": 1, "head": "point"},
	])
	# Full-thickness wall-core section-cut poché plugs strictly behind Z = -5.02!
	k.call("bx", "mb.poche", Vector3(-34.0, 5.05, -5.08), Vector3(0.56, 3.68, 0.14), false)
	k.call("bx", "mb.poche", Vector3(-22.0, 5.05, -5.08), Vector3(0.42, 3.68, 0.14), false)
	k.call("bx", "mb.cedar", Vector3(-23.0, 7.04, -6.515), Vector3(22.2, 0.28,  2.97), true)
	k.call("bx", "mb.cedar", Vector3(-23.0, 7.04,  4.495), Vector3(22.2, 0.28, 19.01), true)
	k.call("bx", "mb.poche", Vector3(-23.0, 7.20, -6.520), Vector3(22.0, 0.03,  2.92), false)
	k.call("bx", "mb.poche", Vector3(-23.0, 7.20,  4.500), Vector3(22.0, 0.03, 18.95), false)

	# ---- 3B. UNIFIED WARM PLASTER, ROSEWOOD WAINSCOT, PILASTERS & BESPOKE ARCHED BROCADE NICHE!
	k.call("bx", "mb.plaster",  Vector3(-12.42, 5.05, -6.48), Vector3(0.08, 3.68,  2.88), false)
	k.call("bx", "mb.plaster",  Vector3(-12.42, 5.05,  1.40), Vector3(0.08, 3.68, 12.76), false)
	k.call("bx", "mb.rosewood", Vector3(-12.48, 3.78, -6.48), Vector3(0.08, 1.14,  2.86), false)
	k.call("bx", "mb.rosewood", Vector3(-12.48, 3.78,  1.40), Vector3(0.08, 1.14, 12.74), false)
	k.call("bx", "mb.gilt",     Vector3(-12.50, 4.38,  1.40), Vector3(0.10, 0.07, 12.74), false)
	k.call("bx", "mb.gilt",     Vector3(-12.50, 6.72,  1.40), Vector3(0.12, 0.14, 12.74), false)
	for pz_r: float in [-7.2, -3.6, -1.6, 1.6, 4.6, 7.2]:
		k.call("bx", "mb.rosewood", Vector3(-12.52, 5.05, pz_r), Vector3(0.18, 3.66, 0.34), false)
		k.call("bx", "mb.gilt",     Vector3(-12.56, 6.70, pz_r), Vector3(0.22, 0.16, 0.42), false)
	# Unique Bespoke Carved Rosewood Arched Brocade Alcove with embossed Xanadui turquoise-and-gilt rosette!
	k.call("bx", "mb.rosewood", Vector3(-12.52, 5.45,  0.0), Vector3(0.12, 2.15, 2.65), false)
	k.call("bx", "mb.silk.red", Vector3(-12.58, 5.42,  0.0), Vector3(0.05, 1.88, 2.34), false)
	k.call("vault_arch", "mb.gilt", Vector3(-12.60, 0.0, -1.16), Vector3(-12.60, 0.0, 1.16), 5.65, 6.32, 0.08, 8)
	k.call("bx", "mb.gilt",     Vector3(-12.61, 5.38,  0.0), Vector3(0.04, 1.06, 1.38), false)
	k.call("bx", "mb.turq",     Vector3(-12.64, 5.38,  0.0), Vector3(0.04, 0.84, 1.14), false)
	k.call("bx", "mb.gilt",     Vector3(-12.67, 5.38,  0.0), Vector3(0.04, 0.44, 0.56), false)
	k.call("bx", "mb.jade",     Vector3(-12.70, 5.38,  0.0), Vector3(0.04, 0.22, 0.28), false)
	for bz_r: float in [-6.4, -2.4, 1.4, 5.2]:
		k.call("bx", "mb.cedar", Vector3(-17.1, 6.76, bz_r), Vector3(9.2, 0.24, 0.30), false)
		k.call("bx", "mb.gilt",  Vector3(-17.1, 6.62, bz_r), Vector3(9.0, 0.04, 0.10), false)
	for bz_g: float in [-6.2, -2.0, 2.0]:
		k.call("bx", "mb.cedar", Vector3(-28.0, 6.76, bz_g), Vector3(11.4, 0.24, 0.30), false)
	for jx: float in [-15.22, -12.78]:
		k.call("bx", "mb.rosewood", Vector3(jx, 4.62, -7.68), Vector3(0.22, 2.84, 0.22), false)
	for jz: float in [-3.32, -0.68]:
		k.call("bx", "mb.rosewood", Vector3(-21.74, 4.64, jz), Vector3(0.20, 2.88, 0.22), false)
	Parts.wall_sconce(k, Vector3(-12.60, 5.15, -3.6), Vector3(-1, 0, 0), "mb.glow.amber")
	Parts.wall_sconce(k, Vector3(-12.60, 5.15,  4.6), Vector3(-1, 0, 0), "mb.glow.amber")
	Parts.wall_sconce(k, Vector3(-21.72, 5.15,  1.8), Vector3( 1, 0, 0), "mb.glow.amber")
	Parts.wall_sconce(k, Vector3(-21.72, 5.15, -5.8), Vector3( 1, 0, 0), "mb.glow.amber")

	# ---- 4. BESPOKE RETREAT FURNISHINGS: JADE-TALLY DESK, WAITING DIVAN, GLOWING BRAZIERS & WARDROBE!
	k.call("bx",  "mb.rosewood", Vector3(-16.8, 3.72, -3.8), Vector3(3.60, 1.04, 1.05), true)
	k.call("bx",  "mb.gilt",     Vector3(-16.8, 3.72, -3.26), Vector3(3.20, 0.72, 0.04), false)
	k.call("bx",  "mb.rosewood", Vector3(-16.8, 3.72, -3.23), Vector3(2.90, 0.52, 0.03), false)
	k.call("bx",  "mb.trav",     Vector3(-16.8, 4.28, -3.8), Vector3(3.72, 0.08, 1.15), false)
	k.call("bx",  "mb.linen",    Vector3(-17.4, 4.35, -3.8), Vector3(0.75, 0.05, 0.54), false)
	k.call("cyl", "mb.brass",    Vector3(-15.8, 4.44, -3.7), 0.10, 0.24, 10, false)
	k.call("cyl", "mb.glow.amber", Vector3(-15.8, 4.58, -3.7), 0.07, 0.16, 8, false)
	k.call("bx",  "mb.cedar",    Vector3(-16.8, 4.95, -4.45), Vector3(2.40, 1.15, 0.14), false)
	k.call("bx",  "mb.gilt",     Vector3(-16.8, 5.54, -4.44), Vector3(2.46, 0.08, 0.18), false)
	for ji in 6:
		k.call("cyl", "mb.jade", Vector3(-17.7 + float(ji) * 0.36, 4.95, -4.34), 0.09, 0.24, 10, false)
	# Aristocratic waiting divan flanked with clean spacing by sculpted pierced-brass incense braziers!
	Parts.cushioned_bench(k, Vector3(-13.45, 3.20, 3.2), 2.8, "z", "mb.silk.gold", 1.0)
	Parts.incense_brazier(k, Vector3(-13.45, 3.20, 0.95), "mb.glow.amber", 1.0, z)
	Parts.incense_brazier(k, Vector3(-13.45, 3.20, 5.45), "mb.glow.amber", 1.0, z)
	Parts.harem_lattice_screen(k, Vector3(-28.0, 3.20, -7.45), 6.2, 3.5, "x")
	k.call("bx", "mb.cedar",     Vector3(-32.8, 4.75, 9.0), Vector3(1.15, 3.10, 5.60), true)
	for ri in 4:
		var rz := 6.9 + float(ri) * 1.40
		k.call("bx", "mb.silk.gold" if ri % 2 == 0 else "mb.silk.red", Vector3(-32.16, 4.85, rz), Vector3(0.14, 1.95, 0.72), false)
	k.call("bx", "mb.cedar",     Vector3(-27.8, 3.68, 12.6), Vector3(3.20, 0.96, 0.95), true)
	k.call("bx", "mb.marble",    Vector3(-27.8, 4.20, 12.6), Vector3(3.32, 0.08, 1.04), false)
	for pi in 5:
		k.call("cyl", "mb.gilt", Vector3(-29.0 + float(pi) * 0.60, 4.44, 12.6), 0.11, 0.36, 10, false)
	k.call("bx", "mb.mahogany", Vector3(-24.2, 3.54, 12.4), Vector3(1.26, 0.68, 0.74), true)
	k.call("bx", "mb.gilt",     Vector3(-24.2, 3.92, 12.4), Vector3(1.30, 0.06, 0.78), false)
	Parts.hanging_lantern(k, Vector3(-28.0, 5.85, -2.0), 6.88, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3(-17.0, 5.85,  0.5), 6.88, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3(-28.0, 5.85,  9.0), 6.88, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3(-17.0, 5.30, 13.5), 6.72, "mb.glow.amber")

	# ---- 5. Rich Gilded Saffron-Amber Lighting (6 lamps <= budget!)
	z.call("lamp", Vector3(-28.0, 5.6, -2.0), Color(1.00, 0.70, 0.30), 2.6, 14.0, false)
	z.call("lamp", Vector3(-17.0, 5.6,  0.5), Color(1.00, 0.72, 0.34), 2.8, 15.0, false)
	z.call("lamp", Vector3(-28.0, 5.6,  9.0), Color(1.00, 0.68, 0.32), 2.4, 13.0, false)
	z.call("lamp", Vector3(-17.0, 5.2, 13.5), Color(1.00, 0.74, 0.38), 2.4, 13.0, false)
	z.call("lamp", Vector3(-16.8, 4.9, -3.4), Color(1.00, 0.78, 0.42), 1.4,  7.5, false)
	z.call("lamp", Vector3(-30.5, 5.0,  9.0), Color(1.00, 0.74, 0.36), 1.5,  8.5, false)

	# ---- 6. Interactive Prompts (Gadgets #11 & #12 + Chest #3)
	z.call("u", "jade_tally_desk", Vector3(-16.8, 4.4, -2.8), "Consult Bath-Master's Jade-Tally & Guest Register", func() -> void:
		host.call("action_jade_tally_desk")
	)
	z.call("u", "silk_wardrobe", Vector3(-31.2, 4.4, 9.0), "Borrow Gold-Trimmed Silk Hammam Robe", func() -> void:
		host.call("action_silk_wardrobe")
	)
	z.call("u", "chest_wardrobe", Vector3(-24.2, 4.0, 11.6), "Open Retreat Linen & Attar Coffer", func() -> void:
		host.call("open_chest", "chest_wardrobe")
	, "store")
