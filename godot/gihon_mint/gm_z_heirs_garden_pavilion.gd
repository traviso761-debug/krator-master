extends RefCounted
## ZONE VII: heirs_garden_pavilion — Tranquil Elevated (+2.4 m) Chahar-Bagh Water-Court,
## Four-Quadrant Sapphire Marble Rills, Octagonal Lotus Cooling Fountain & Badgir Sluice,
## Sculpted Tropical Date Palms, Shaded Alabaster Arcade & White Lily / Violet Storm Envoys' Pavilion!

const Parts := preload("res://gihon_mint/gm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Elevated +2.40 m Marble Garden Terrace & Solid Slate Foundation (x in [+18, +44], z in [+14, +36])
	k.call("bx", "gm.marble",   Vector3(31.0,  2.15, 25.0), Vector3(26.0, 0.50, 22.0), true)
	k.call("bx", "gm.marble.w", Vector3(31.0,  0.94, 25.0), Vector3(26.0, 1.88, 22.0), true)
	k.call("bx", "gm.poche",    Vector3(31.0, -3.72, 25.0), Vector3(26.0, 7.38, 22.0), false)

	# ---- 2. Garden Perimeter Walls (single-owner boundaries; North wall z=+14 owned by Zone V!)
	# West wall dividing Garden from Commandant's Bastion (x = +18.0, z: +14 -> +36, y: 2.4..8.6)
	k.call("wall", "gm.marble.w", Vector3(18.0, 2.4, 14.0), Vector3(18.0, 2.4, 36.0), 6.20, 0.72, [
		{"u": 12.0, "w": 2.20, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"}, # z=+26 <-> commandant_warroom!
	])
	# Dressed marble retaining base below +2.36 m along x=+18.0 (non-coplanar with +2.40 floor!)
	k.call("bx", "gm.marble.w", Vector3(18.0, 1.18, 19.3), Vector3(0.76, 2.36, 10.6), true)
	k.call("bx", "gm.marble.w", Vector3(18.0, 1.18, 31.6), Vector3(0.76, 2.36,  8.8), true)
	# South & East enclosing marble-and-slate garden walls (h=7.20 -> embeds solidly into Pavilion roof y=9.3..9.74, ZERO sky slit!)
	k.call("wall", "gm.marble.w", Vector3(18.0, 2.4, 36.0), Vector3(44.0, 2.4, 36.0), 7.20, 0.76, [])
	k.call("wall", "gm.marble.w", Vector3(44.0, 2.4, 14.0), Vector3(44.0, 2.4, 36.0), 7.20, 0.76, [])
	# Dressed dark marble plinth baseboards, vertical projecting pilasters, muqarnas hood moldings & turquoise roof cornices!
	k.call("bx", "gm.marble.d", Vector3(43.54, 2.74, 25.0), Vector3(0.18, 0.68, 21.4), false)
	k.call("bx", "gm.marble.d", Vector3(31.0,  2.74, 35.54), Vector3(25.2, 0.68, 0.18), false)
	k.call("bx", "gm.kashi",    Vector3(43.52, 8.95, 25.0), Vector3(0.24, 0.42, 21.6), false)
	k.call("bx", "gm.kashi",    Vector3(31.0,  8.95, 35.52), Vector3(25.4, 0.42, 0.24), false)
	k.call("bx", "gm.kashi",    Vector3(18.48, 8.20, 25.0), Vector3(0.22, 0.40, 21.4), false)
	for pil_gz: float in [15.8, 21.8, 28.2, 34.2]:
		k.call("bx", "gm.marble",   Vector3(43.46, 5.75, pil_gz), Vector3(0.26, 6.40, 0.48), false)
		k.call("bx", "gm.marble",   Vector3(18.52, 5.30, pil_gz), Vector3(0.26, 5.60, 0.48), false)
	for pil_gx: float in [19.4, 25.5, 32.5, 39.5]:
		k.call("bx", "gm.marble",   Vector3(pil_gx, 5.75, 35.46), Vector3(0.48, 6.40, 0.26), false)
	# Turquoise kashi garden wall niches & stepped muqarnas hood moldings!
	for gz: float in [18.5, 25.0, 31.5]:
		k.call("bx", "gm.kashi",     Vector3(43.52, 5.20, gz), Vector3(0.16, 3.60, 2.40), false)
		k.call("bx", "gm.muqarnas",  Vector3(43.46, 7.22, gz), Vector3(0.28, 0.48, 2.86), false)
	for gx: float in [22.4, 29.0, 36.0]:
		k.call("bx", "gm.kashi",     Vector3(gx, 5.20, 35.52), Vector3(2.40, 3.60, 0.16), false)
		k.call("bx", "gm.muqarnas",  Vector3(gx, 7.22, 35.46), Vector3(2.86, 0.48, 0.28), false)

	# ---- 3. FOUR-QUADRANT CHAHAR-BAGH WATER-COURT, LOTUS FOUNTAIN & TROPICAL DATE PALMS!
	# Central Octagonal Marble Lotus Cooling Fountain at (26.0, 2.4, 25.0)!
	Parts.chahar_bagh_fountain(k, z, Vector3(26.0, 2.40, 25.0), lmask)
	# Four continuous radiating turquoise-and-sapphire marble water channels connecting FLUSH into octagonal fountain rim!
	var rill_ns := BoxMesh.new(); rill_ns.size = Vector3(1.16, 0.04, 6.95)
	var rill_ew := BoxMesh.new(); rill_ew.size = Vector3(5.30, 0.04, 1.16)
	for rz_r: float in [19.05, 30.95]:
		k.call("bx", "gm.kashi", Vector3(26.0, 2.435, rz_r), Vector3(1.52, 0.04, 7.15), false)
		Parts._glass(z, rill_ns, Color(0.14, 0.68, 0.80, 0.56), Vector3(26.0, 2.475, rz_r), lmask, 0.04)
	for rx_r: float in [20.95, 31.15]:
		k.call("bx", "gm.kashi", Vector3(rx_r, 2.435, 25.0), Vector3(5.45, 0.04, 1.52), false)
		Parts._glass(z, rill_ew, Color(0.14, 0.68, 0.80, 0.56), Vector3(rx_r, 2.475, 25.0), lmask, 0.04)
	# Four lush sunken turf parterres + 4 sculpted Tropical Date Palms (curved arching procedural fronds!)
	for qx: float in [21.6, 30.4]:
		for qz: float in [19.4, 30.6]:
			k.call("bx", "gm.marble", Vector3(qx, 2.48, qz), Vector3(4.20, 0.16, 4.60), true)
			k.call("bx", "gm.turf",   Vector3(qx, 2.58, qz), Vector3(3.75, 0.08, 4.15), false)
			Parts.date_palm(k, z, Vector3(qx, 2.60, qz), 6.2, lmask)
	# Sculpted Spoked Brass Badgir Cooling Sluice Valve Wheel on Carved Marble Plinth (24.0, 2.4, 22.8) [E]
	k.call("bx",  "gm.marble",   Vector3(24.0, 2.86, 22.8), Vector3(0.76, 0.92, 0.76), true)
	k.call("bx",  "gm.gold.m",   Vector3(24.0, 3.34, 22.8), Vector3(0.84, 0.06, 0.84), false)
	k.call("cyl", "gm.bronze.d", Vector3(24.0, 3.52, 22.8), 0.07, 0.36, 10, false) # vertical threaded valve spindle!
	var sw_rim := TorusMesh.new(); sw_rim.inner_radius = 0.22; sw_rim.outer_radius = 0.28; sw_rim.rings = 16; sw_rim.ring_segments = 8
	var sw_sp  := BoxMesh.new();   sw_sp.size = Vector3(0.50, 0.04, 0.05)
	Parts._dyn(z, sw_rim, Color(0.88, 0.68, 0.26), 0.26, 0.90, Vector3(24.0, 3.68, 22.8), Vector3.ZERO, lmask)
	Parts._dyn(z, sw_sp,  Color(0.84, 0.64, 0.24), 0.28, 0.88, Vector3(24.0, 3.68, 22.8), Vector3.ZERO, lmask)
	Parts._dyn(z, sw_sp,  Color(0.84, 0.64, 0.24), 0.28, 0.88, Vector3(24.0, 3.68, 22.8), Vector3(0, PI * 0.5, 0), lmask)

	# ---- 4. WHITE LILY & VIOLET STORM MONASTIC ENVOYS' TEA PAVILION (x in [+34, +44], z in [+14, +36])
	# Open-sided shaded alabaster colonnade arcade facing West onto the Chahar-Bagh fountain!
	for pz: float in [15.5, 20.5, 29.5, 34.5]:
		k.call("cyl", "gm.alabaster", Vector3(34.4, 5.45, pz), 0.28, 6.10, 12, true)
		k.call("bx",  "gm.muqarnas",  Vector3(34.4, 8.65, pz), Vector3(0.72, 0.44, 0.72), false)
	# Silk crimson & saffron pelmet valances hanging softly along the Tea Pavilion colonnade architrave!
	for vz: float in [18.0, 25.0, 32.0]:
		var vw := 7.6 if vz == 25.0 else 4.2
		k.call("bx", "gm.silk.crim", Vector3(34.36, 8.48, vz), Vector3(0.10, 0.56, vw), false)
		k.call("bx", "gm.gold.m",    Vector3(34.34, 8.18, vz), Vector3(0.12, 0.08, vw), false)
	# Solid architrave beam & shaded turquoise cupola pavilion roof (cleanly overlaps walls -> zero sky slits!)
	k.call("bx", "gm.alabaster", Vector3(34.4, 9.05, 25.0), Vector3(0.75, 0.65, 22.0), true)
	k.call("bx", "gm.cedar",     Vector3(39.2, 9.52, 25.0), Vector3(10.2, 0.44, 22.4), true)
	k.call("bx", "gm.kashi",     Vector3(39.2, 9.86, 25.0), Vector3(10.5, 0.28, 22.6), false)
	var cup_p: Array[Vector2] = [Vector2(2.8, 0.0), Vector2(2.9, 0.65), Vector2(2.1, 1.65), Vector2(0.8, 2.35), Vector2(0.15, 2.75)]
	k.call("lathe_at", "gm.bannai", Vector2(39.0, 25.0), cup_p, 16, 10.0)
	k.call("cyl", "gm.gold.m", Vector3(39.0, 13.15, 25.0), 0.10, 0.90, 8, false)
	# Woven Silk Tea Carpet + Open-Legged Monastic Tea Table at (39.0, 2.4, 25.0) + Burnished Brass Samovar + Cushions!
	k.call("bx", "gm.rug", Vector3(39.0, 2.416, 25.0), Vector3(5.40, 0.024, 6.20), false)
	Parts.open_desk(k, Vector3(39.0, 2.40, 25.0), 1.55, 3.00, "gm.cedar", "gm.alabaster")
	k.call("cyl", "gm.gold.m",   Vector3(39.15, 3.56, 24.45), 0.18, 0.52, 12, false) # burnished brass tea samovar!
	k.call("cyl", "gm.gold.m",   Vector3(39.15, 3.88, 24.45), 0.09, 0.14, 10, false) # samovar crown finial
	k.call("cyl", "gm.celadon",  Vector3(38.9,  3.44, 25.25), 0.16, 0.26, 12, false) # White Lily celadon teapot!
	k.call("cyl", "gm.celadon",  Vector3(38.7,  3.38, 24.10), 0.08, 0.12, 8, false)
	k.call("cyl", "gm.celadon",  Vector3(39.3,  3.38, 25.80), 0.08, 0.12, 8, false)
	k.call("bx",  "gm.parch",    Vector3(39.0,  3.34, 26.05), Vector3(0.54, 0.04, 0.36), false) # monastic letters!
	for sx: float in [37.65, 40.35]:
		for sz: float in [24.1, 25.9]:
			k.call("cyl", "gm.cedar",     Vector3(sx, 2.64, sz), 0.26, 0.48, 10, true)
			k.call("cyl", "gm.silk.teal", Vector3(sx, 2.90, sz), 0.24, 0.06, 10, false)
	# Low brocade floor cushions & incense brazier flanking Tea Pavilion!
	k.call("bx", "gm.silk.saff", Vector3(36.2, 2.52, 22.4), Vector3(1.10, 0.20, 0.85), false)
	k.call("bx", "gm.silk.crim", Vector3(36.2, 2.52, 27.6), Vector3(1.10, 0.20, 0.85), false)
	Parts.persian_brazier(k, Vector3(35.8, 2.40, 20.6), 0.90, z, lmask)
	Parts.persian_brazier(k, Vector3(35.8, 2.40, 29.4), 0.90, z, lmask)
	# Twin White Lily (ivory) & Violet Storm (deep violet) Monastery Envoy Banners!
	k.call("bx", "gm.linen",       Vector3(42.8, 5.60, 21.5), Vector3(0.08, 3.20, 1.15), false)
	k.call("bx", "gm.gold.m",      Vector3(42.74, 5.60, 21.5), Vector3(0.04, 0.56, 0.56), false)
	k.call("bx", "gm.crimson.d",   Vector3(42.8, 5.60, 28.5), Vector3(0.08, 3.20, 1.15), false)
	k.call("bx", "gm.kashi",       Vector3(42.74, 5.60, 28.5), Vector3(0.04, 0.56, 0.56), false)
	Parts.hanging_lantern(k, Vector3(39.0, 7.60, 25.0), 9.30, "gm.glow.lamp")
	Parts.hanging_lantern(k, Vector3(39.0, 7.60, 18.5), 9.30, "gm.glow.lamp")
	Parts.hanging_lantern(k, Vector3(39.0, 7.60, 31.5), 9.30, "gm.glow.lamp")

	# ---- 5. Cool Turquoise Water Reflections & Warm Tea-Pavilion Lanterns (7 total!)
	z.call("lamp", Vector3(26.0, 4.80, 25.0), Color(0.54, 0.92, 0.98), 3.4, 17.0, false) # Sapphire Fountain Bounce!
	z.call("lamp", Vector3(39.0, 6.80, 25.0), Color(1.00, 0.80, 0.44), 3.8, 16.0, true)  # Envoys' Tea Table Key!
	z.call("lamp", Vector3(39.0, 6.80, 18.5), Color(1.00, 0.78, 0.44), 2.4, 13.0, false)
	z.call("lamp", Vector3(39.0, 6.80, 31.5), Color(1.00, 0.78, 0.44), 2.4, 13.0, false)
	z.call("lamp", Vector3(22.0, 5.20, 19.0), Color(0.86, 0.96, 0.88), 2.0, 13.0, false)
	z.call("lamp", Vector3(22.0, 5.20, 31.0), Color(0.86, 0.96, 0.88), 2.0, 13.0, false)
	z.call("lamp", Vector3(30.0, 5.20, 25.0), Color(0.76, 0.94, 0.96), 2.0, 13.0, false)

	# ---- 6. Interactive Prompts
	z.call("u", "chahar_bagh_fountain", Vector3(24.0, 3.6, 22.8), "Turn Chahar-Bagh Lotus Fountain & Badgir Sluice", func() -> void:
		host.call("action_chahar_sluice")
	)
	z.call("u", "envoys_tea_pavilion", Vector3(37.6, 3.6, 25.0), "Read White Lily & Violet Storm Envoys' Tea Letters", func() -> void:
		host.call("note", "envoys_tea_pavilion")
	)
