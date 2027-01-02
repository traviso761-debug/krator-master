extends RefCounted
## ZONE VII: dulcimer_pavilion — Elevated Panoramic Sorbet & Dulcimer Loggia (+7.4 m) overlooking
## Lake Erehwon & the articulated turquoise Grand Hammam dome, richly furnished foreground divan
## & tray lounge, Hammered Dulcimer Dais on ornate carved stand, Nard & Sorbet Table, Parley
## Alcoves, Wind-Catcher Roof Stair, and Open-Horizon Blue-Hour Stargazing Observatory (open-ring
## armillary astrolabe, prominent brass equatorial telescope & blazing pierced-brass brazier!).

const Parts := preload("res://maiti_bathhouse/mb_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# ---- 1. PANORAMIC DULCIMER LOGGIA DECK AT y = +7.40 m (tight 4 mm split across Z=-5.02 -> seamless in 13!)
	k.call("bx", "mb.marble", Vector3(-23.0, 7.31, -6.511), Vector3(22.0, 0.18,  2.978), true)   # North [-8.000,-5.022]
	k.call("bx", "mb.marble", Vector3(-23.0, 7.31,  4.491), Vector3(22.0, 0.18, 19.018), true)   # South [-5.018,+14.000]
	k.call("bx", "mb.marble", Vector3(-23.0, 7.295, -5.020), Vector3(21.9, 0.16,  0.14), false)
	k.call("bx", "mb.rug",    Vector3(-19.0, 7.415,  5.2),   Vector3( 7.6, 0.022,  7.4), false)
	# Foreground woven carpet & plush corner lounge divan + low brass tea table (enriches empty left floor in Shot 13!)
	k.call("bx", "mb.rug",    Vector3(-23.4, 7.415, -3.4),   Vector3( 7.2, 0.022,  4.4), false)
	Parts.cushioned_bench(k, Vector3(-22.8, 7.40, -6.3), 3.8, "x", "mb.silk.teal", -1.0)
	k.call("bx",  "mb.rosewood", Vector3(-22.8, 7.66, -4.4), Vector3(1.50, 0.52, 0.92), true)
	k.call("cyl", "mb.brass",    Vector3(-22.8, 7.94, -4.4), 0.36, 0.04, 14, false)
	k.call("cyl", "mb.gilt",     Vector3(-22.6, 8.12, -4.4), 0.10, 0.32, 10, false)
	k.call("cyl", "mb.celadon",  Vector3(-23.0, 8.02, -4.4), 0.10, 0.12, 10, false)
	Parts.incense_brazier(k, Vector3(-19.8, 7.40, -6.3), "mb.glow.amber", 1.0)

	# West wall (x = -34.0) & North wall (z = -8.0) with smooth curved pointed arches!
	k.call("wall", "mb.brick", Vector3(-34.0, 7.4, -8.0), Vector3(-34.0, 7.4, 14.0), 4.8, 0.55, [
		{"u": 8.0, "w": 2.00, "y": -0.02, "h": 2.72, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.brick", Vector3(-34.0, 7.4, -8.0), Vector3(-12.0, 7.4, -8.0), 4.8, 0.55, [
		{"u": 20.0, "w": 2.20, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},
	])
	k.call("bx", "mb.poche", Vector3(-34.0, 9.80, -5.08), Vector3(0.52, 4.72, 0.14), false)
	# Seamless East & South Marble Balustrades (tight 4 mm Z-split -> ZERO dark vertical parapet crack in 13!)
	k.call("bx", "mb.marble", Vector3(-12.2, 7.90, -6.411), Vector3(0.42, 1.00,  2.778), true)
	k.call("bx", "mb.marble", Vector3(-12.2, 7.90,  4.391), Vector3(0.42, 1.00, 18.818), true)
	k.call("bx", "mb.gilt",   Vector3(-12.2, 8.44, -6.411), Vector3(0.50, 0.08,  2.778), false)
	k.call("bx", "mb.gilt",   Vector3(-12.2, 8.44,  4.391), Vector3(0.50, 0.08, 18.818), false)
	k.call("bx", "mb.marble", Vector3(-17.0, 7.90, 13.8), Vector3(10.0, 1.00, 0.42), true)
	k.call("bx", "mb.gilt",   Vector3(-17.0, 8.44, 13.8), Vector3(10.0, 0.08, 0.50), false)
	for cz: float in [-7.2, -1.8, 3.6, 9.0, 13.6]:
		k.call("cyl", "mb.trav", Vector3(-12.2, 9.95, cz), 0.26, 4.10, 12, true)
		k.call("cyl", "mb.gilt", Vector3(-12.2, 12.02, cz), 0.34, 0.18, 12, false)
	for cx: float in [-17.2, -22.2]:
		k.call("cyl", "mb.trav", Vector3(cx, 9.95, 13.6), 0.26, 4.10, 12, true)
		k.call("cyl", "mb.gilt", Vector3(cx, 12.02, 13.6), 0.34, 0.18, 12, false)
	# Sleek Low-Profile Shaded Cedar & Glazed Turquoise Canopy (NO tall ridge cap blocking Stargazing Roof 14 horizon!)
	k.call("bx", "mb.cedar",     Vector3(-23.0, 12.20, -6.5125), Vector3(22.6, 0.32,  2.975), true)
	k.call("bx", "mb.cedar",     Vector3(-23.0, 12.20,  4.4925), Vector3(22.6, 0.32, 19.015), true)
	k.call("bx", "mb.poche",     Vector3(-23.0, 12.38, -6.5150), Vector3(22.4, 0.03,  2.920), false)
	k.call("bx", "mb.turq",      Vector3(-23.0, 12.50, -6.5125), Vector3(23.0, 0.20,  2.975), false)
	k.call("bx", "mb.turq",      Vector3(-23.0, 12.50,  4.4925), Vector3(23.0, 0.20, 19.015), false)
	for vz: float in [-4.5, 0.9, 6.3, 11.3]:
		k.call("bx", "mb.silk.red",  Vector3(-12.2, 11.60, vz), Vector3(0.08, 0.88, 4.80), false)
		k.call("bx", "mb.silk.gold", Vector3(-12.2, 11.12, vz), Vector3(0.10, 0.14, 4.82), false)
	for bz_d: float in [-1.8, 3.6, 9.0]:
		k.call("bx", "mb.cedar", Vector3(-23.0, 11.94, bz_d), Vector3(21.4, 0.22, 0.34), false)
		k.call("bx", "mb.gilt",  Vector3(-23.0, 11.80, bz_d), Vector3(21.2, 0.05, 0.12), false)
	for px_d: float in [-30.0, -24.0, -18.0]:
		k.call("bx", "mb.sandstone", Vector3(px_d, 9.75, -7.66), Vector3(0.54, 4.65, 0.24), false)
		k.call("bx", "mb.gilt",      Vector3(px_d, 11.86, -7.64), Vector3(0.66, 0.16, 0.30), false)
	k.call("bx", "mb.turq",      Vector3(-23.0, 7.98, -7.68), Vector3(21.2, 1.12, 0.08), false)
	k.call("bx", "mb.turq",      Vector3(-33.68, 7.98, 6.8),  Vector3( 0.08, 1.12, 13.6), false)
	# Unique Pointed-Arch Embroidered Suzani Tapestry Alcove (replaces repeated square plaque!)
	k.call("bx", "mb.rosewood",  Vector3(-27.0, 9.95, -7.64), Vector3(3.80, 2.54, 0.10), false)
	k.call("bx", "mb.silk.red",  Vector3(-27.0, 9.95, -7.58), Vector3(3.45, 2.22, 0.06), false)
	k.call("vault_arch", "mb.gilt", Vector3(-28.7, 0.0, -7.54), Vector3(-25.3, 0.0, -7.54), 10.25, 11.00, 0.06, 8)
	Parts.hanging_lantern(k, Vector3(-19.0, 10.65, 5.2), 12.02, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3(-29.2, 10.65, 2.2), 12.02, "mb.glow.amber")

	# ---- 2. MUSICIANS' DAIS (ORNATE CARVED DULCIMER STAND!), NARD TABLE, PLANTERS & LAMP-TREES!
	k.call("bx", "mb.cedar",    Vector3(-30.5, 7.58, 2.2), Vector3(4.60, 0.36, 6.40), true)
	k.call("bx", "mb.silk.red", Vector3(-30.5, 7.78, 2.2), Vector3(4.20, 0.04, 6.00), false)
	for mz: float in [1.1, 3.3]:
		k.call("cyl", "mb.cedar",     Vector3(-30.65, 8.00, mz), 0.34, 0.40, 12, true)
		k.call("cyl", "mb.silk.gold", Vector3(-30.65, 8.23, mz), 0.36, 0.08, 12, false)
	k.call("cyl", "mb.silk.teal", Vector3(-29.2, 7.88, -0.2), 0.34, 0.14, 10, false)
	k.call("cyl", "mb.silk.gold", Vector3(-29.2, 7.88,  4.6), 0.34, 0.14, 10, false)
	Parts.hammered_dulcimer(k, Vector3(-29.2, 7.78, 2.2), z)
	Parts.nard_sorbet_table(k, Vector3(-19.0, 7.40, 5.2))
	Parts.cypress_planter(k, Vector3(-13.5, 7.40,  0.8), 0.76)
	Parts.cypress_planter(k, Vector3(-13.5, 7.40,  9.2), 0.76)
	Parts.lamp_tree(k, Vector3(-14.2, 7.40, -5.8))
	Parts.lamp_tree(k, Vector3(-14.2, 7.40, 11.8))
	Parts.lamp_tree(k, Vector3(-25.8, 7.40, -5.8))
	Parts.lamp_tree(k, Vector3(-24.2, 7.40, 12.2))

	# ---- 3. PRIVATE SALSABIL PLUNGE & WHISPERED-PARLEY ALCOVES (x:[-34,-22], z:[+14,+24], y=+7.4 m!)
	k.call("bx", "mb.marble", Vector3(-28.0, 7.22, 19.0), Vector3(12.2, 0.36, 10.2), true)
	k.call("bx", "mb.marble", Vector3(-33.8, 7.90, 19.0), Vector3( 0.42, 1.00, 10.0), true)
	k.call("bx", "mb.marble", Vector3(-22.2, 7.90, 19.0), Vector3( 0.42, 1.00, 10.0), true)
	k.call("bx", "mb.marble", Vector3(-28.0, 7.90, 23.8), Vector3(12.0, 1.00,  0.42), true)
	k.call("bx", "mb.gilt",   Vector3(-28.0, 8.44, 23.8), Vector3(12.0, 0.08,  0.50), false)
	# Proper raised celadon coping curbs enclosing recessed infinity plunge water!
	k.call("bx", "mb.celadon",    Vector3(-28.0, 7.68, 20.92), Vector3(7.40, 0.56, 0.28), true)
	k.call("bx", "mb.celadon",    Vector3(-28.0, 7.68, 23.08), Vector3(7.40, 0.56, 0.28), true)
	k.call("bx", "mb.celadon",    Vector3(-31.56, 7.68, 22.00), Vector3(0.28, 0.56, 1.88), true)
	k.call("bx", "mb.celadon",    Vector3(-24.44, 7.68, 22.00), Vector3(0.28, 0.56, 1.88), true)
	k.call("bx", "mb.kashi",      Vector3(-28.0, 7.46, 22.00), Vector3(6.84, 0.06, 1.88), false)
	k.call("bx", "mb.water.rose", Vector3(-28.0, 7.80, 22.00), Vector3(6.84, 0.06, 1.88), false)
	Parts.cushioned_bench(k, Vector3(-28.0, 7.40, 16.9), 3.4, "x", "mb.silk.teal", -1.0)
	Parts.cushioned_bench(k, Vector3(-28.0, 7.40, 20.1), 3.4, "x", "mb.silk.gold",  1.0)
	for sx: float in [-33.4, -22.6]:
		for sz: float in [15.0, 23.2]:
			k.call("cyl", "mb.trav", Vector3(sx, 9.75, sz), 0.22, 4.30, 10, true)
	k.call("bx", "mb.cedar",     Vector3(-28.0, 12.06, 13.95), Vector3(11.8, 0.30, 0.34), false)
	k.call("bx", "mb.silk.red",  Vector3(-28.0, 12.14, 18.85), Vector3(11.8, 0.18, 9.90), false)
	k.call("bx", "mb.silk.gold", Vector3(-28.0, 11.78, 13.95), Vector3(11.6, 0.24, 0.10), false)
	Parts.lamp_tree(k, Vector3(-32.4, 7.40, 22.4))
	Parts.lamp_tree(k, Vector3(-23.6, 7.40, 22.4))

	# ---- 4. UPPER WIND-CATCHER ROOF STAIR (x:[-40,-34], z:[-16,+4], y:+7.4 -> +10.8 m; split Z=-5.025/-5.015!)
	k.call("bx", "mb.marble", Vector3(-37.0, 7.22,  1.0), Vector3(5.6, 0.36, 5.6), true)
	k.call("stair_flight", "mb.marble", Vector3(-37.0, 7.40, -1.5), Vector3(-37.0, 10.80, -10.5), 4.60, 22)
	k.call("bx", "mb.marble", Vector3(-37.0, 10.58, -13.05), Vector3(5.96, 0.44, 5.30), true)
	k.call("bx", "mb.sandstone", Vector3(-37.0, 5.20, -11.0), Vector3(5.80, 10.40, 9.60), false)
	k.call("wall", "mb.sandstone", Vector3(-40.0, 7.4, -16.0), Vector3(-40.0, 7.4,  4.0), 6.6, 0.55, [
		{"u":  5.0, "w": 2.0, "y": 4.2, "h": 1.8, "orders": 1, "head": "point"},
		{"u": 14.0, "w": 2.0, "y": 1.4, "h": 1.8, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.sandstone", Vector3(-40.0, 7.4, -16.0), Vector3(-34.0, 7.4, -16.0), 6.6, 0.55, [])
	k.call("wall", "mb.sandstone", Vector3(-40.0, 7.4,   4.0), Vector3(-34.0, 7.4,   4.0), 6.6, 0.55, [])
	k.call("bx", "mb.poche",       Vector3(-40.0, 10.70, -5.12), Vector3(0.50, 6.50, 0.14), false)
	k.call("bx", "mb.cedar",       Vector3(-37.0, 14.10, -10.5125), Vector3(6.4, 0.36, 10.975), true)
	k.call("bx", "mb.cedar",       Vector3(-37.0, 14.10,  -0.5075), Vector3(6.4, 0.36,  9.015), true)
	k.call("bx", "mb.poche",       Vector3(-37.0, 14.32, -10.5125), Vector3(6.3, 0.06, 10.920), false)
	k.call("bx", "mb.verdigris",   Vector3(-37.0, 14.52, -10.5125), Vector3(6.8, 0.32, 10.975), false)
	k.call("bx", "mb.verdigris",   Vector3(-37.0, 14.52,  -0.5075), Vector3(6.8, 0.32,  9.015), false)

	# ---- 5. OPEN-HORIZON BLUE-HOUR STARGAZING OBSERVATORY AT y = +10.80 m (x:[-34,-16], z:[-22,-8] — Shot 14!)
	k.call("bx", "mb.sinter",    Vector3(-24.99, 10.45, -15.0), Vector3(17.98, 0.70, 14.2), true)
	k.call("bx", "mb.basalt",    Vector3(-25.00,  9.70, -15.0), Vector3(17.80, 0.80, 14.0), false)
	# Sleek Low Waist-High Marble-Coped Sandstone Parapet (h=0.92 -> opens twilight lake & mountain panorama!)
	k.call("bx", "mb.sandstone", Vector3(-25.0, 11.24, -21.8), Vector3(18.0, 0.88, 0.46), true)
	k.call("bx", "mb.marble",    Vector3(-25.0, 11.72, -21.8), Vector3(18.2, 0.10, 0.56), false)
	k.call("bx", "mb.sandstone", Vector3(-25.0, 11.24,  -8.2), Vector3(18.0, 0.88, 0.46), true)
	k.call("bx", "mb.marble",    Vector3(-25.0, 11.72,  -8.2), Vector3(18.2, 0.10, 0.56), false)
	k.call("bx", "mb.sandstone", Vector3(-16.2, 11.24, -15.0), Vector3( 0.46, 0.88, 14.0), true)
	k.call("bx", "mb.marble",    Vector3(-16.2, 11.72, -15.0), Vector3( 0.56, 0.10, 14.2), false)
	k.call("bx", "mb.sandstone", Vector3(-33.8, 11.24, -18.0), Vector3( 0.46, 0.88,  7.6), true)
	k.call("bx", "mb.marble",    Vector3(-33.8, 11.72, -18.0), Vector3( 0.56, 0.10,  7.7), false)
	k.call("bx", "mb.sandstone", Vector3(-33.8, 11.24,  -9.5), Vector3( 0.46, 0.88,  2.6), true)
	k.call("bx", "mb.marble",    Vector3(-33.8, 11.72,  -9.5), Vector3( 0.56, 0.10,  2.7), false)
	for tz_p: float in [-19.5, -15.0, -10.5]:
		k.call("bx", "mb.turq", Vector3(-16.48, 11.28, tz_p), Vector3(0.06, 0.42, 0.68), false)
	for tx_p: float in [-30.0, -25.0, -20.0]:
		k.call("bx", "mb.turq", Vector3(tx_p, 11.28, -8.48), Vector3(0.68, 0.42, 0.06), false)

	# Stepped Marble Pedestal + TRUE OPEN-RING ARMILLARY ASTROLABE + PROMINENT EQUATORIAL TELESCOPE + BLAZING BRAZIER!
	k.call("cyl", "mb.trav",   Vector3(-25.0, 10.98, -15.0), 1.65, 0.36, 12, true)
	k.call("cyl", "mb.turq",   Vector3(-25.0, 11.36, -15.0), 1.25, 0.44, 12, true)
	k.call("cyl", "mb.marble", Vector3(-25.0, 11.68, -15.0), 1.32, 0.16, 12, false)
	Parts.armillary_astrolabe(k, Vector3(-25.0, 11.76, -15.0), z)
	# Prominent Brass Equatorial Telescope clearly silhouetted against twilight sky (well separated from lamp-trees!)
	Parts.brass_telescope(k, Vector3(-20.4, 10.80, -14.2))
	# Carved Cedar Star-Chart Lectern with open celestial scroll & zodiac chart
	k.call("bx",  "mb.sandstone", Vector3(-22.8, 10.92, -17.6), Vector3(0.84, 0.24, 0.76), true)
	k.call("cyl", "mb.mahogany",  Vector3(-22.8, 11.42, -17.6), 0.16, 0.78, 10, true)
	k.call("bx",  "mb.rosewood",  Vector3(-22.8, 11.88, -17.6), Vector3(0.86, 0.12, 0.64), false)
	k.call("bx",  "mb.linen",     Vector3(-22.8, 11.98, -17.6), Vector3(0.70, 0.05, 0.48), false)
	k.call("cyl", "mb.gilt",      Vector3(-22.8, 12.02, -17.6), 0.16, 0.03, 12, false)
	# Embroidered Persian Stargazing Carpet, Velvet Cushions & Blazing Pierced-Brass Charcoal Brazier!
	k.call("bx",  "mb.rug",       Vector3(-25.0, 10.815, -18.8), Vector3(7.6, 0.022, 3.6), false)
	k.call("cyl", "mb.silk.red",  Vector3(-22.0, 10.92, -19.2), 0.44, 0.20, 12, false)
	k.call("cyl", "mb.silk.gold", Vector3(-28.0, 10.92, -19.2), 0.44, 0.20, 12, false)
	Parts.incense_brazier(k, Vector3(-20.4, 10.80, -17.6), "mb.glow.amber", 1.18, z)
	Parts.cushioned_bench(k, Vector3(-25.0, 10.80, -20.2), 3.6, "x", "mb.silk.teal", -1.0)
	Parts.cypress_planter(k, Vector3(-31.8, 10.80, -19.8), 0.95)
	Parts.cypress_planter(k, Vector3(-31.8, 10.80, -10.2), 0.95)
	Parts.lamp_tree(k, Vector3(-17.8, 10.80, -9.8))
	Parts.lamp_tree(k, Vector3(-17.8, 10.80, -20.2))

	# ---- 6. Golden Dusk Lamp-Tree & Observatory Brazier Illumination (5 lamps <= budget!)
	z.call("lamp", Vector3(-19.0, 10.6,   5.2), Color(1.00, 0.74, 0.34), 3.0, 18.0, false)
	z.call("lamp", Vector3(-29.2, 10.4,   2.2), Color(1.00, 0.70, 0.30), 2.6, 15.0, false)
	z.call("lamp", Vector3(-28.0, 10.4,  18.5), Color(1.00, 0.72, 0.36), 2.6, 16.0, false)
	z.call("lamp", Vector3(-37.0, 11.4,  -6.0), Color(1.00, 0.68, 0.30), 2.0, 14.0, false)
	z.call("lamp", Vector3(-22.8, 13.4, -15.6), Color(1.00, 0.80, 0.52), 3.0, 20.0, false)

	# ---- 7. Interactive Prompts (Gadgets #15 & #16)
	z.call("u", "dulcimer_dais", Vector3(-28.6, 8.8, 2.2), "Play / Change Mode on Hammered Dulcimer Dais", func() -> void:
		host.call("action_dulcimer_mode")
	)
	z.call("u", "nard_sorbet_table", Vector3(-19.0, 8.5, 5.2), "Wager 20 qud at Nard & Mountain-Snow Sorbet Table", func() -> void:
		host.call("action_nard_wager")
	)
