extends RefCounted
## ZONE VI: aristocratic_suites — Carved Marble Retreat Stair Hall (+3.2 -> +4.2 -> +7.4 m),
## Sultan/Vizier Emerald Salsabil Suite (PROPER RAISED MARBLE/JADE COPING CURB enclosing recessed
## translucent emerald plunge pool + recessed pointed-arch angled chevron Salsabil waterfall!),
## Private Suites Gallery, Guildmaster Hammered Copper-Tub Suite (full-thickness sealed north wall
## poché -> ZERO Shot 19 vertical sky slit!), and Veiled Envoy's Moonlit Rosewood *Harem* Lattice Suite!

const Parts := preload("res://maiti_bathhouse/mb_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. MARBLE RETREAT STAIR HALL (x:[-16,-12], z:[-25,-8], y:+3.2 -> +4.2 -> +7.4 m; lower roof 11.55 opens 14!)
	k.call("bx", "mb.marble", Vector3(-14.0, 2.95,  -9.0), Vector3(4.2, 0.50,  2.2), true)
	k.call("stair_flight", "mb.marble", Vector3(-14.0, 3.20, -10.0), Vector3(-14.0, 4.20, -12.4), 3.60, 7)
	k.call("bx", "mb.marble", Vector3(-14.0, 3.95, -18.7), Vector3(4.2, 0.50, 12.8), true)
	k.call("bx", "mb.poche",  Vector3(-14.0, -0.51, -16.5), Vector3(3.96, 6.80, 16.9), false)
	k.call("stair_flight", "mb.marble", Vector3(-13.3, 4.20, -16.4), Vector3(-13.3, 7.40, -9.0), 1.90, 21)
	k.call("bx", "mb.marble", Vector3(-13.8, 7.20, -8.45), Vector3(3.2, 0.40, 1.3), true)
	k.call("bx", "mb.basalt", Vector3(-12.5, 4.95, -10.6), Vector3(0.45, 2.10, 1.8), true)
	k.call("wall", "mb.sandstone", Vector3(-16.0, 3.2, -25.0), Vector3(-16.0, 3.2,  -8.0), 8.2, 0.50, [
		{"u": 10.0, "w": 1.80, "y": 0.98, "h": 2.57, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.sandstone", Vector3(-12.0, 3.2, -25.0), Vector3(-12.0, 3.2, -22.0), 8.2, 0.50, [
		{"u": 1.5, "w": 1.80, "y": 0.98, "h": 2.57, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.sandstone", Vector3(-12.0, 6.8, -22.0), Vector3(-12.0, 6.8, -18.0), 4.6, 0.50, [])
	k.call("wall", "mb.sandstone", Vector3(-16.0, 3.2, -25.0), Vector3(-12.0, 3.2, -25.0), 8.2, 0.50, [])
	k.call("bx", "mb.cedar",       Vector3(-14.0, 11.42, -16.5), Vector3(4.6, 0.36, 17.4), true)
	k.call("bx", "mb.verdigris",   Vector3(-14.0, 11.72, -16.5), Vector3(4.8, 0.24, 17.8), false)

	# ---- 2. SULTAN & VIZIER EMERALD SALSABIL SUITE (x:[-34,-16], z:[-22,-8], y=+4.2, h=4.8!)
	k.call("bx", "mb.marble", Vector3(-25.0, 3.95, -15.0), Vector3(18.0, 0.50, 14.0), true)
	k.call("bx", "mb.poche",  Vector3(-25.0, -0.51, -15.0), Vector3(17.8, 8.40, 13.8), false)
	k.call("wall", "mb.sandstone", Vector3(-34.0, 4.2, -22.0), Vector3(-34.0, 4.2,  -8.0), 4.8, 0.60, [])
	k.call("wall", "mb.sandstone", Vector3(-34.0, 4.2, -22.0), Vector3(-16.0, 4.2, -22.0), 4.8, 0.60, [])
	k.call("bx", "mb.brick", Vector3(-25.0, 8.00, -8.0), Vector3(18.0, 2.30, 0.58), true)
	k.call("bx", "mb.cedar", Vector3(-25.0, 9.10, -15.0), Vector3(18.4, 0.50, 14.4), true)
	# Warm palace plaster paneling, rosewood wainscot & pilasters on ALL 4 walls
	k.call("bx", "mb.plaster",  Vector3(-33.62, 6.60, -15.0), Vector3(0.08, 4.70, 13.2), false)
	k.call("bx", "mb.plaster",  Vector3(-25.00, 6.60, -21.62), Vector3(17.2, 4.70, 0.08), false)
	k.call("bx", "mb.plaster",  Vector3(-16.34, 6.60, -18.85), Vector3(0.08, 4.70,  5.50), false)
	k.call("bx", "mb.plaster",  Vector3(-16.34, 6.60, -11.15), Vector3(0.08, 4.70,  5.50), false)
	k.call("bx", "mb.rosewood", Vector3(-16.40, 4.78, -18.85), Vector3(0.06, 1.14,  5.44), false)
	k.call("bx", "mb.rosewood", Vector3(-16.40, 4.78, -11.15), Vector3(0.06, 1.14,  5.44), false)
	k.call("bx", "mb.rosewood", Vector3(-33.54, 4.78, -15.0),  Vector3(0.08, 1.14, 13.1), false)
	k.call("bx", "mb.rosewood", Vector3(-25.00, 4.78, -21.56), Vector3(17.1, 1.14, 0.05), false)
	k.call("bx", "mb.gilt",     Vector3(-33.50, 5.38, -15.0),  Vector3(0.10, 0.06, 13.1), false)
	k.call("bx", "mb.gilt",     Vector3(-25.00, 5.38, -21.52), Vector3(17.1, 0.06, 0.08), false)
	for pz_em: float in [-20.8, -17.5, -12.5, -9.2]:
		k.call("bx", "mb.rosewood", Vector3(-33.50, 6.60, pz_em), Vector3(0.18, 4.68, 0.34), false)
		k.call("bx", "mb.gilt",     Vector3(-33.46, 8.74, pz_em), Vector3(0.24, 0.16, 0.42), false)
	for px_em: float in [-31.6, -16.55]:
		k.call("bx", "mb.rosewood", Vector3(px_em, 6.60, -21.48), Vector3(0.34, 4.68, 0.18), false)

	# ---- 2B. P0-2 FIX: PROPER RAISED CARVED MARBLE & JADE COPING CURB WALLS (y=4.20..4.98 m)
	#          ENCLOSING RECESSED TRANSLUCENT EMERALD PLUNGE POOL (y=4.80 m) + SUBMERGED STEPS!
	# 4 separate perimeter coping walls leaving the basin interior genuinely HOLLOW and RECESSED!
	k.call("bx", "mb.jade",   Vector3(-25.00, 4.58, -20.85), Vector3(6.60, 0.76, 0.36), true)    # North curb
	k.call("bx", "mb.jade",   Vector3(-25.00, 4.58, -17.35), Vector3(6.60, 0.76, 0.36), true)    # South curb
	k.call("bx", "mb.jade",   Vector3(-28.12, 4.58, -19.10), Vector3(0.36, 0.76, 3.14), true)    # West curb
	k.call("bx", "mb.jade",   Vector3(-21.88, 4.58, -19.10), Vector3(0.36, 0.76, 3.14), true)    # East curb
	# Carved white Calacatta marble coping cap crowning all 4 curb walls (top at y = 5.02 m -> 22 cm ABOVE water!)
	k.call("bx", "mb.trav",   Vector3(-25.00, 4.99, -20.85), Vector3(6.72, 0.06, 0.44), false)
	k.call("bx", "mb.trav",   Vector3(-25.00, 4.99, -17.35), Vector3(6.72, 0.06, 0.44), false)
	k.call("bx", "mb.trav",   Vector3(-28.12, 4.99, -19.10), Vector3(0.44, 0.06, 3.14), false)
	k.call("bx", "mb.trav",   Vector3(-21.88, 4.99, -19.10), Vector3(0.44, 0.06, 3.14), false)
	# Deep turquoise kashi tiled basin floor (y=4.26) + 2 crisp submerged white-marble entry steps + RECESSED translucent emerald water (y=4.78)!
	k.call("bx", "mb.kashi",      Vector3(-25.00, 4.26, -19.10), Vector3(5.88, 0.06, 3.12), false)
	k.call("bx", "mb.marble",     Vector3(-25.00, 4.62, -17.74), Vector3(2.40, 0.14, 0.42), false)  # upper submerged entry step!
	k.call("bx", "mb.marble",     Vector3(-25.00, 4.42, -18.14), Vector3(2.40, 0.14, 0.40), false)  # lower submerged step!
	k.call("bx", "mb.water.rose", Vector3(-25.00, 4.78, -19.10), Vector3(5.88, 0.06, 3.12), false)  # recessed 24 cm BELOW curb!
	# ORNATE RECESSED POINTED-ARCH ANGLED MARBLE CHEVRON SALSABIL WATERFALL CHUTE!
	Parts.salsabil_chute(k, Vector3(-25.0, 4.20, -21.48), "z", 1.0)

	# Glowing sculpted pierced-brass incense braziers flanking the recessed emerald pool (ZERO gold drum stumps!)
	Parts.incense_brazier(k, Vector3(-28.65, 4.20, -19.10), "mb.glow.amber", 1.05)
	Parts.incense_brazier(k, Vector3(-21.35, 4.20, -19.10), "mb.glow.amber", 1.05)
	for ez_b: float in [-18.5, -14.8, -11.2]:
		k.call("bx", "mb.cedar", Vector3(-25.0, 8.72, ez_b), Vector3(17.4, 0.24, 0.32), false)
		k.call("bx", "mb.gilt",  Vector3(-25.0, 8.58, ez_b), Vector3(17.2, 0.04, 0.10), false)
	# Richly furnished Royal Salon: velvet divan, brass tray table, rosewood towel credenza & arched tapestry alcoves!
	k.call("bx", "mb.rug", Vector3(-25.0, 4.215, -13.6), Vector3(10.8, 0.022, 5.6), false)
	Parts.cushioned_bench(k, Vector3(-28.6, 4.20, -15.5), 4.4, "z", "mb.silk.teal", -1.0)
	k.call("bx",  "mb.rosewood", Vector3(-26.4, 4.52, -14.2), Vector3(0.92, 0.64, 1.40), true)
	k.call("cyl", "mb.brass",    Vector3(-26.4, 4.86, -14.2), 0.38, 0.04, 14, false)
	k.call("cyl", "mb.gilt",     Vector3(-26.4, 5.06, -14.0), 0.12, 0.36, 10, false)
	k.call("cyl", "mb.celadon",  Vector3(-26.4, 4.94, -14.42), 0.11, 0.14, 10, false)
	# Carved rosewood robe & linen credenza with brass water ewer on the right side of the suite (breaks empty floor/wall!)
	k.call("bx",  "mb.cedar",    Vector3(-18.0, 4.72, -20.8), Vector3(2.40, 1.04, 0.84), true)
	k.call("bx",  "mb.marble",   Vector3(-18.0, 5.28, -20.8), Vector3(2.50, 0.08, 0.92), false)
	k.call("bx",  "mb.linen",    Vector3(-18.6, 5.44, -20.8), Vector3(0.62, 0.24, 0.48), false)
	k.call("cyl", "mb.gilt",     Vector3(-17.4, 5.56, -20.8), 0.12, 0.44, 10, false)
	# Tall Arched Silk Brocade Wall Hangings on West & North flanking walls (unique — ZERO copy-paste square emblem!)
	k.call("bx", "mb.rosewood",  Vector3(-33.50, 6.85, -15.0), Vector3(0.10, 2.75, 4.10), false)
	k.call("bx", "mb.silk.teal", Vector3(-33.43, 6.85, -15.0), Vector3(0.05, 2.42, 3.74), false)
	k.call("vault_arch", "mb.gilt", Vector3(-33.38, 0.0, -16.8), Vector3(-33.38, 0.0, -13.2), 7.25, 8.05, 0.08, 8)
	k.call("bx", "mb.rosewood",  Vector3(-18.00, 6.85, -21.48), Vector3(2.50, 2.45, 0.10), false)
	k.call("bx", "mb.silk.red",  Vector3(-18.00, 6.85, -21.42), Vector3(2.18, 2.12, 0.05), false)
	k.call("vault_arch", "mb.gilt", Vector3(-19.1, 0.0, -21.38), Vector3(-16.9, 0.0, -21.38), 7.25, 7.90, 0.08, 6)
	Parts.wall_sconce(k, Vector3(-33.46, 6.30, -17.5), Vector3(1, 0, 0), "mb.glow.amber")
	Parts.wall_sconce(k, Vector3(-33.46, 6.30, -12.5), Vector3(1, 0, 0), "mb.glow.amber")
	Parts.wall_sconce(k, Vector3(-20.40, 6.30, -21.42), Vector3(0, 0, 1), "mb.glow.amber")
	Parts.wall_sconce(k, Vector3(-29.60, 6.30, -21.42), Vector3(0, 0, 1), "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3(-25.0, 7.6, -15.0), 8.85, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3(-25.0, 7.6, -19.2), 8.85, "mb.glow.amber")

	# ---- 3. PRIVATE SUITES CORRIDOR & DUMBWAITER (x:[-12,+22], z:[-25,-22], y=+4.2, h=4.4; split X=0.0!)
	k.call("bx", "mb.marble", Vector3(-6.0025, 3.95, -23.5), Vector3(11.995, 0.50, 3.2), true)
	k.call("bx", "mb.marble", Vector3(11.0025, 3.95, -23.5), Vector3(21.995, 0.50, 3.2), true)
	k.call("bx", "mb.poche",  Vector3(-6.0025, 2.35, -23.5), Vector3(11.995, 2.68, 3.2), false)
	k.call("bx", "mb.poche",  Vector3(11.0025, 2.35, -23.5), Vector3(21.995, 2.68, 3.2), false)
	k.call("wall", "mb.brick", Vector3(-12.0, 4.2, -22.0), Vector3(22.0, 4.2, -22.0), 4.4, 0.50, [])
	k.call("wall", "mb.brick", Vector3( 22.0, 4.2, -25.0), Vector3(22.0, 4.2, -22.0), 4.4, 0.50, [])
	k.call("bx", "mb.cedar",   Vector3(-6.0025, 8.70, -23.5), Vector3(11.995, 0.44, 3.4), true)
	k.call("bx", "mb.cedar",   Vector3(11.0025, 8.70, -23.5), Vector3(21.995, 0.44, 3.4), true)
	k.call("bx", "mb.poche",   Vector3(-0.08,   6.40, -22.0), Vector3( 0.14,  4.40, 0.56), false)
	k.call("bx", "mb.cedar",   Vector3(20.8, 5.60, -23.5), Vector3(1.10, 2.80, 1.15), true)
	k.call("bx", "mb.brass",   Vector3(20.22, 5.45, -23.5), Vector3(0.08, 1.25, 0.78), false)

	# ---- 4. GUILDMASTER COPPER-TUB SUITE (x:[-16,+8], z:[-36,-25], y=+4.2, h=5.0; split X=-0.005/+0.005!)
	k.call("bx", "mb.marble", Vector3(-8.0025, 3.95, -30.5), Vector3(15.995, 0.50, 11.0), true)
	k.call("bx", "mb.marble", Vector3( 4.0025, 3.95, -30.5), Vector3( 7.995, 0.50, 11.0), true)
	k.call("bx", "mb.poche",  Vector3(-8.0025, 2.35, -30.5), Vector3(15.995, 2.68, 11.0), false)
	k.call("bx", "mb.poche",  Vector3( 4.0025, 2.35, -30.5), Vector3( 7.995, 2.68, 11.0), false)
	k.call("wall", "mb.brick", Vector3(-16.0, 4.2, -25.0), Vector3( 8.0, 4.2, -25.0), 5.0, 0.55, [
		{"u": 12.0, "w": 1.60, "y": -0.02, "h": 2.52, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.sandstone", Vector3(-16.0, 4.2, -36.0), Vector3( 8.0, 4.2, -36.0), 5.0, 0.65, [])
	k.call("wall", "mb.sandstone", Vector3(-16.0, 4.2, -36.0), Vector3(-16.0, 4.2, -25.0), 5.0, 0.60, [])
	k.call("wall", "mb.brick",     Vector3(  8.0, 4.2, -36.0), Vector3(  8.0, 4.2, -25.0), 5.0, 0.55, [])
	# P0-5 FIX: FULL-THICKNESS wall-core poché spanning outer wall (-36.32) through plaster cladding (-35.55) -> ZERO Shot 19 sky slit!
	k.call("bx", "mb.poche", Vector3(-0.08, 6.72, -25.00), Vector3(0.14, 5.04, 0.60), false)
	k.call("bx", "mb.poche", Vector3(-0.08, 6.72, -35.94), Vector3(0.14, 5.04, 0.78), false)
	k.call("bx", "mb.cedar",     Vector3(-8.0025, 9.24, -30.5), Vector3(15.995, 0.48, 11.4), true)
	k.call("bx", "mb.cedar",     Vector3( 4.0025, 9.24, -30.5), Vector3( 7.995, 0.48, 11.4), true)
	k.call("bx", "mb.poche",     Vector3(-8.0025, 9.52, -30.5), Vector3(15.995, 0.08, 11.4), false)
	k.call("bx", "mb.poche",     Vector3( 4.0025, 9.52, -30.5), Vector3( 7.995, 0.08, 11.4), false)
	k.call("bx", "mb.verdigris", Vector3(-8.0025, 9.76, -30.5), Vector3(15.995, 0.40, 11.8), false)
	k.call("bx", "mb.verdigris", Vector3( 4.0025, 9.76, -30.5), Vector3( 7.995, 0.40, 11.8), false)
	# Warm palace interior plaster paneling + rosewood wainscot & pilasters on ALL 4 walls (incl. right brick wall!)
	k.call("bx", "mb.plaster",  Vector3(-7.82, 6.70, -35.60), Vector3(15.60, 4.90, 0.08), false)
	k.call("bx", "mb.plaster",  Vector3( 3.82, 6.70, -35.60), Vector3( 7.60, 4.90, 0.08), false)
	k.call("bx", "mb.plaster",  Vector3(-15.62, 6.70, -30.5), Vector3( 0.08, 4.90, 10.2), false)
	k.call("bx", "mb.plaster",  Vector3(  7.64, 6.70, -30.5), Vector3( 0.08, 4.90, 10.2), false)
	k.call("bx", "mb.rosewood", Vector3(  7.56, 4.78, -30.5), Vector3( 0.08, 1.14, 10.0), false)
	k.call("bx", "mb.gilt",     Vector3(  7.52, 5.38, -30.5), Vector3( 0.10, 0.06, 10.0), false)
	for ez_c: float in [-33.4, -27.6]:
		k.call("bx", "mb.rosewood", Vector3(7.52, 6.70, ez_c), Vector3(0.16, 4.86, 0.34), false)
	# Unique Tall Arched Brocade Tapestry & Carved Robe Credenza on far-east wall (ZERO square plaque!)
	k.call("bx", "mb.rosewood", Vector3(7.54, 7.05, -30.5), Vector3(0.10, 2.70, 3.80), false)
	k.call("bx", "mb.silk.teal",Vector3(7.48, 7.05, -30.5), Vector3(0.05, 2.38, 3.44), false)
	k.call("vault_arch", "mb.gilt", Vector3(7.44, 0.0, -32.2), Vector3(7.44, 0.0, -28.8), 7.45, 8.20, 0.08, 8)
	k.call("bx", "mb.cedar",    Vector3(6.85, 4.68, -30.5), Vector3(0.92, 0.96, 2.80), true)
	k.call("bx", "mb.marble",   Vector3(6.85, 5.20, -30.5), Vector3(1.00, 0.08, 2.90), false)
	k.call("bx", "mb.linen",    Vector3(6.85, 5.36, -31.1), Vector3(0.56, 0.24, 0.62), false)
	k.call("cyl","mb.copper",   Vector3(6.85, 5.44, -29.8), 0.15, 0.38, 10, false)
	Parts.incense_brazier(k, Vector3(6.40, 4.20, -34.2), "mb.glow.amber", 1.0)
	# Low carved rosewood bath-oil & folded-towel side table grounding the foreground beside Copper Tub (Shot 11!)
	k.call("bx",  "mb.rosewood", Vector3(-6.40, 4.50, -31.40), Vector3(0.84, 0.60, 0.72), true)
	k.call("bx",  "mb.marble",   Vector3(-6.40, 4.84, -31.40), Vector3(0.92, 0.06, 0.80), false)
	k.call("bx",  "mb.linen",    Vector3(-6.54, 4.96, -31.40), Vector3(0.36, 0.16, 0.44), false)
	k.call("cyl", "mb.gilt",     Vector3(-6.18, 5.04, -31.34), 0.09, 0.32, 10, false)
	Parts.incense_brazier(k, Vector3(6.40, 4.20, -26.8), "mb.glow.amber", 1.0)
	k.call("bx", "mb.rosewood", Vector3(-7.82, 4.78, -35.52), Vector3(15.56, 1.14, 0.08), false)
	k.call("bx", "mb.rosewood", Vector3( 3.82, 4.78, -35.52), Vector3( 7.56, 1.14, 0.08), false)
	k.call("bx", "mb.gilt",     Vector3(-7.82, 5.38, -35.48), Vector3(15.56, 0.06, 0.10), false)
	k.call("bx", "mb.gilt",     Vector3( 3.82, 5.38, -35.48), Vector3( 7.56, 0.06, 0.10), false)
	# Matching vertical rosewood pilasters on BOTH north wall AND right patterned south wall under every ceiling beam!
	for cx_b: float in [-11.5, -4.0, 3.5]:
		k.call("bx", "mb.cedar",    Vector3(cx_b, 8.86, -30.5), Vector3(0.32, 0.24, 10.4), false)
		k.call("bx", "mb.rosewood", Vector3(cx_b, 6.70, -35.48), Vector3(0.36, 4.86, 0.18), false)
		if absf(cx_b + 4.0) > 1.2:
			k.call("bx", "mb.rosewood", Vector3(cx_b, 6.70, -25.36), Vector3(0.36, 4.86, 0.18), false)
	# Carved Rosewood & Turquoise 3-Bay Pointed-Arch Headboard Arcade behind Copper Tub!
	k.call("bx", "mb.rosewood", Vector3(-4.0, 6.95, -35.48), Vector3(5.60, 3.10, 0.16), false)
	for bay_x: float in [-5.85, -4.00, -2.15]:
		k.call("bx", "mb.turq", Vector3(bay_x, 6.95, -35.38), Vector3(1.42, 2.55, 0.06), false)
		k.call("vault_arch", "mb.gilt", Vector3(bay_x - 0.70, 0.0, -35.34), Vector3(bay_x + 0.70, 0.0, -35.34), 7.65, 8.18, 0.06, 6)
	k.call("bx", "mb.rosewood", Vector3(-11.8, 5.20, -28.2), Vector3(0.10, 2.00, 1.85), true)
	k.call("bx", "mb.gilt",     Vector3(-11.74, 5.20, -28.2), Vector3(0.06, 1.56, 1.48), false)
	k.call("bx", "mb.silk.teal",Vector3(-11.70, 5.20, -28.2), Vector3(0.04, 1.38, 1.30), false)
	for fx_c: float in [-12.2, 4.2]:
		k.call("cyl", "mb.brass", Vector3(fx_c, 4.65, -34.2), 0.34, 0.90, 12, true)
		k.call("cyl", "mb.leaf",  Vector3(fx_c, 5.38, -34.2), 0.56, 0.65, 8, false)
	k.call("bx",  "mb.cedar",  Vector3(-1.1, 4.62, -30.60), Vector3(0.76, 0.84, 0.76), true)
	k.call("bx",  "mb.linen",  Vector3(-1.1, 5.12, -30.60), Vector3(0.56, 0.14, 0.48), false)
	k.call("cyl", "mb.gilt",   Vector3(-1.1, 5.38, -30.60), 0.11, 0.36, 10, false)
	Parts.copper_bath_tub(k, Vector3(-4.0, 4.20, -30.6), z, lmask)
	k.call("bx", "mb.rug", Vector3(-4.0, 4.215, -27.4), Vector3(7.4, 0.022, 2.8), false)
	Parts.cushioned_bench(k, Vector3(-8.5, 4.20, -32.0), 2.8, "x", "mb.silk.red",  -1.0)
	Parts.cushioned_bench(k, Vector3( 0.5, 4.20, -32.0), 2.8, "x", "mb.silk.gold", -1.0)
	Parts.wall_sconce(k, Vector3(-11.5, 6.45, -35.36), Vector3(0, 0, 1), "mb.glow.amber")
	Parts.wall_sconce(k, Vector3(  3.5, 6.45, -35.36), Vector3(0, 0, 1), "mb.glow.amber")
	Parts.wall_sconce(k, Vector3(  7.46, 6.45, -33.4), Vector3(-1, 0, 0), "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3(-4.0, 7.65, -30.6), 9.00, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3(-11.0, 7.65, -30.6), 9.00, "mb.glow.amber")

	# ---- 5. VEILED ENVOY'S MOONLIT *HAREM* LATTICE SUITE (x:[+8,+32], z:[-36,-25], y=+4.2, h=5.0!)
	k.call("bx", "mb.marble", Vector3(20.0, 3.95, -30.5), Vector3(24.0, 0.50, 11.0), true)
	k.call("bx", "mb.poche",  Vector3(10.15,  2.35, -30.5), Vector3( 4.30, 2.68, 11.0), false)
	k.call("bx", "mb.poche",  Vector3(22.15, -1.71, -30.5), Vector3(19.70, 10.80, 11.0), false)
	k.call("wall", "mb.brick",     Vector3( 8.0, 4.2, -25.0), Vector3(32.0, 4.2, -25.0), 5.0, 0.55, [
		{"u": 7.0, "w": 1.60, "y": -0.02, "h": 2.52, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.sandstone", Vector3( 8.0, 4.2, -36.0), Vector3(32.0, 4.2, -36.0), 5.0, 0.65, [])
	k.call("wall", "mb.sandstone", Vector3(32.0, 4.2, -36.0), Vector3(32.0, 4.2, -25.0), 5.0, 0.65, [])
	k.call("bx", "mb.cedar",       Vector3(20.0, 9.24, -30.5), Vector3(24.4, 0.48, 11.4), true)
	k.call("bx", "mb.verdigris",   Vector3(20.0, 9.72, -30.5), Vector3(24.8, 0.42, 11.8), false)
	k.call("bx", "mb.plaster",  Vector3(20.0, 6.70, -35.60), Vector3(23.2, 4.90, 0.08), false)
	k.call("bx", "mb.plaster",  Vector3(31.60, 6.70, -30.5), Vector3(0.08, 4.90, 10.2), false)
	k.call("bx", "mb.rosewood", Vector3(20.0, 4.78, -35.52), Vector3(23.1, 1.14, 0.08), false)
	k.call("bx", "mb.rosewood", Vector3(31.52, 4.78, -30.5), Vector3(0.08, 1.14, 10.1), false)
	k.call("bx", "mb.gilt",     Vector3(20.0, 5.38, -35.48), Vector3(23.1, 0.06, 0.10), false)
	k.call("bx", "mb.gilt",     Vector3(31.48, 5.38, -30.5), Vector3(0.10, 0.06, 10.1), false)
	# Subtle framed brocade tapestry & sconce dressing the outer left anteroom wall (Shot 12 P2 polish!)
	k.call("bx", "mb.rosewood", Vector3(15.6, 6.85, -35.48), Vector3(2.80, 2.35, 0.08), false)
	k.call("bx", "mb.silk.red", Vector3(15.6, 6.85, -35.42), Vector3(2.46, 2.02, 0.05), false)
	k.call("vault_arch", "mb.gilt", Vector3(14.3, 0.0, -35.38), Vector3(16.9, 0.0, -35.38), 7.20, 7.82, 0.06, 6)
	k.call("bx", "mb.rug", Vector3(14.5, 4.215, -30.5), Vector3(6.8, 0.022, 4.6), false)
	for lx_b: float in [13.5, 22.0, 28.0]:
		k.call("bx", "mb.cedar",    Vector3(lx_b, 8.86, -30.5), Vector3(0.32, 0.24, 10.4), false)
		k.call("bx", "mb.rosewood", Vector3(lx_b, 6.70, -35.48), Vector3(0.34, 4.86, 0.18), false)
	# Glowing Pierced-Brass Incense Braziers flanking the *jali* screen (replaces dark plain cylinder stands in 12!)
	Parts.incense_brazier(k, Vector3(18.5, 4.20, -34.2), "mb.glow.amber", 1.0)
	Parts.incense_brazier(k, Vector3(18.5, 4.20, -28.8), "mb.glow.amber", 1.0)

	# FULL WALL-TO-WALL DELICATE *JALI* / *MASHRABIYA* SCREEN (x=+19.4, z:[-35.65,-25.35]!)
	Parts.harem_lattice_screen(k, Vector3(19.4, 4.20, -31.90), 7.50, 4.80, "z")
	Parts.harem_lattice_screen(k, Vector3(19.4, 4.20, -25.80), 0.90, 4.80, "z")
	for dz_j: float in [-28.15, -26.25]:
		k.call("bx", "mb.rosewood", Vector3(19.4, 6.60, dz_j), Vector3(0.26, 4.80, 0.18), true)
		k.call("bx", "mb.gilt",     Vector3(19.4, 6.95, dz_j), Vector3(0.30, 0.16, 0.22), false)
	k.call("bx", "mb.rosewood", Vector3(19.4, 7.02, -27.20), Vector3(0.26, 0.22, 1.94), false)
	k.call("bx", "mb.gilt",     Vector3(19.4, 7.16, -27.20), Vector3(0.28, 0.08, 1.90), false)
	k.call("bx", "mb.rosewood", Vector3(19.4, 8.88, -27.20), Vector3(0.26, 0.28, 1.94), false)
	for tz_i in 5:
		var tzz := -27.92 + float(tz_i) * 0.36
		k.call("bx", "mb.rosewood", Vector3(19.4, 7.98, tzz), Vector3(0.06, 1.72, 0.032), false)
	for ty_i in 3:
		var tyy := 7.48 + float(ty_i) * 0.46
		k.call("bx", "mb.rosewood", Vector3(19.4, tyy, -27.20), Vector3(0.06, 0.032, 1.82), false)
		k.call("bx", "mb.gilt",     Vector3(19.4, tyy, -27.20), Vector3(0.08, 0.08, 0.08), false)

	for mx_w: float in [22.4, 25.4, 28.4]:
		k.call("bx", "mb.rosewood",  Vector3(mx_w, 7.45, -35.46), Vector3(1.56, 1.85, 0.14), false)
		k.call("bx", "mb.glow.moon", Vector3(mx_w, 7.45, -35.38), Vector3(1.24, 1.52, 0.06), false)
		k.call("bx", "mb.gilt",      Vector3(mx_w, 7.45, -35.34), Vector3(0.05, 1.52, 0.04), false)
		k.call("bx", "mb.gilt",      Vector3(mx_w, 7.45, -35.34), Vector3(1.24, 0.05, 0.04), false)

	k.call("bx", "mb.rug", Vector3(25.2, 4.215, -30.5), Vector3(8.4, 0.022, 6.2), false)
	Parts.cushioned_bench(k, Vector3(24.5, 4.20, -32.7), 3.4, "x", "mb.silk.teal", -1.0)
	Parts.cushioned_bench(k, Vector3(28.0, 4.20, -30.5), 3.2, "z", "mb.silk.gold",  1.0)
	k.call("bx",  "mb.rosewood",   Vector3(24.8, 4.56, -30.2), Vector3(1.80, 0.72, 1.15), true)
	k.call("bx",  "mb.linen",      Vector3(24.8, 4.96, -30.2), Vector3(0.62, 0.05, 0.44), false)
	k.call("cyl", "mb.brass",      Vector3(25.35, 4.96, -30.05), 0.16, 0.04, 10, false)
	k.call("cyl", "mb.gilt",       Vector3(25.35, 5.12, -30.05), 0.08, 0.24, 10, false)
	k.call("cyl", "mb.celadon",    Vector3(29.8, 4.74, -27.4), 0.92, 0.96, 16, true)
	k.call("cyl", "mb.water.rose", Vector3(29.8, 5.22, -27.4), 0.80, 0.08, 14, false)
	Parts.wall_sconce(k, Vector3(13.5, 6.30, -35.36), Vector3(0, 0, 1), "mb.glow.amber")
	Parts.wall_sconce(k, Vector3(31.42, 6.30, -30.5), Vector3(-1, 0, 0), "mb.glow.moon")
	Parts.hanging_lantern(k, Vector3(14.0, 7.6, -30.5), 9.00, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3(25.0, 7.6, -30.5), 9.00, "mb.glow.moon")
	Parts.hanging_lantern(k, Vector3(28.5, 7.6, -28.0), 9.00, "mb.glow.amber")

	# ---- 6. Lush Filtered Suite Lighting + Volumetric Moonlight Shafts (8 lamps <= budget!)
	z.call("lamp", Vector3(-14.0, 7.2, -16.0), Color(1.00, 0.74, 0.36), 2.4, 15.0, false)
	z.call("lamp", Vector3(-25.0, 7.4, -15.0), Color(1.00, 0.70, 0.32), 2.6, 16.0, false)
	z.call("lamp", Vector3(-25.0, 5.6, -19.2), Color(0.22, 0.88, 0.70), 2.4, 11.0, false)
	z.call("lamp", Vector3(  2.0, 7.2, -23.5), Color(1.00, 0.68, 0.30), 2.2, 16.0, false)
	z.call("lamp", Vector3( -4.0, 7.4, -30.5), Color(1.00, 0.68, 0.30), 2.7, 16.0, false)
	z.call("lamp", Vector3( 14.0, 7.2, -30.5), Color(1.00, 0.68, 0.30), 2.2, 13.0, false)
	var moon_l: Light3D = z.call("lamp", Vector3(25.2, 7.2, -31.8), Color(0.52, 0.72, 1.00), 2.8, 15.5, false)
	for ms_x: float in [23.8, 26.8]:
		var mxf := Transform3D(Basis.from_euler(Vector3(0.46, 0.0, 0.0)), Vector3(ms_x, 4.6, -32.2))
		z.call("fall", "LatticeMoonRay_%.0f" % ms_x, Vector3.ZERO, Vector2(0.0, 0.88), Vector2(4.2, 0.50), moon_l, {"xf": mxf, "k": 0.014, "e": 0.52, "dust": 0.38})
	z.call("lamp", Vector3( 25.4, 5.5, -30.0), Color(1.00, 0.64, 0.26), 1.9,  8.5, false)

	# ---- 7. Interactive Prompts (Gadgets #13 & #14)
	z.call("u", "salsabil_valve", Vector3(-23.2, 5.4, -20.5), "Open Emerald Suite Rosewater Salsabil Valve", func() -> void:
		host.call("action_salsabil_valve")
	)
	z.call("u", "harem_lattice", Vector3(18.6, 5.4, -30.8), "Listen at the Carved Rosewood Harem Lattice Screen", func() -> void:
		host.call("action_harem_lattice")
	)
