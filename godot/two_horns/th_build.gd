extends RefCounted
## BROTHERHOOD OF THE TWO HORNS HQ — ALL 8 ARCHITECTURAL ZONE BUILDERS (2026-12-30).
## Stepped 5-level Erehwon D7 hillside compound (`-4.0 / 0.0 / +3.6 / +5.6 / +10.2 / +14.8 m`),
## ZERO English Label3D nodes, 100% volumetric colliders, and 100% non-LFS PBR library textures.

static func build_gate_court(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# 1. `+3.6 m` Muster Cloister Terrace (`x:[-28..+28], z:[+20..+41]`) off Fondaco Avenue
	k.call("bx", "th.cream", Vector3(0.0, 1.60, 30.5), Vector3(56.0, 4.00, 21.0), true)
	# Compressed 3.8 m Basalt & Turquoise Kashi South Gatehouse (`z = +41.0`, `x = -4.0` framing TwoHornsCompoundGate!)
	k.call("wall", "th.basalt", Vector3(-28.0, 3.6, 41.0), Vector3(28.0, 3.6, 41.0), 4.6, 0.80, [
		{"s": 24.0, "w": 6.4, "h": 3.8, "y": 0.0},
	])
	k.call("wall", "th.madder", Vector3(-28.0, 3.6, 20.0), Vector3(-28.0, 3.6, 41.0), 4.4, 0.70, [])
	k.call("wall", "th.madder", Vector3( 28.0, 3.6, 20.0), Vector3( 28.0, 3.6, 41.0), 4.4, 0.70, [])
	# Swept Ibex-Horn Bronze Crest above South Gate
	k.call("bx",  "th.kashi",  Vector3(-4.0, 7.9, 41.0), Vector3(8.4, 0.9, 1.2), false)
	k.call("cyl", "th.bronze", Vector3(-6.2, 8.9, 41.2), 0.18, 2.2, 10, false)
	k.call("cyl", "th.bronze", Vector3(-1.8, 8.9, 41.2), 0.18, 2.2, 10, false)

	# 2. Dual-Lane Grand Ribbed Glyptodont Ramp (`x = -22.5, z: +20.0 -> -2.0, y: +3.6 -> 0.0 m`, 22 risers)
	# West lane grooved dark basalt (glyptodont claws), East lane swept frost-cream travertine (Pass-Master's way)!
	k.call("stair_flight", "th.basalt", Vector3(-24.3, 3.6, 20.0), Vector3(-24.3, 0.0, -2.0), 3.4, 22)
	k.call("stair_flight", "th.cream",  Vector3(-20.9, 3.6, 20.0), Vector3(-20.9, 0.0, -2.0), 3.4, 22)

	# 3. Four-Tongue Canonical Notice Stele, Sulfur-Cresset Brazier & Arrival Gong [E]
	k.call("script_stele", "th.basalt", "th.saffron", Vector3(8.0, 3.6, 33.0), true)
	k.call("cyl", "th.iron",        Vector3(16.0, 4.15, 29.0), 0.52, 1.10, 12, true)
	k.call("cyl", "th.glow.sulfur", Vector3(16.0, 4.74, 29.0), 0.40, 0.12, 10, false)
	k.call("bx",  "th.juniper",     Vector3(-12.5, 5.10, 35.5), Vector3(1.80, 3.00, 0.45), true)
	k.call("cyl", "th.brass",       Vector3(-12.5, 5.25, 35.5), 0.58, 0.12, 16, false)
	# Tarred slate-felt shade awning
	k.call("bx", "th.felt.tar", Vector3(14.0, 6.8, 30.0), Vector3(18.0, 0.18, 8.5), false)

	z.call("lamp", Vector3(-4.0, 6.2, 34.0), Color(1.00, 0.72, 0.32), 2.2, 18.0, false)
	z.call("lamp", Vector3(16.0, 5.8, 29.0), Color(1.00, 0.66, 0.24), 2.0, 16.0, false)
	z.call("u", "arrival_gong", Vector3(-12.5, 4.8, 34.4), "Ring the Bronze Caravan Arrival Gong", func() -> void:
		host.call("action_ring_gong")
	)
	z.call("u", "notice_board", Vector3(8.0, 4.8, 31.8), "Read Four-Tongue Mercenary & Great Caravan Dispatch Stele", func() -> void:
		host.call("note", "notice_board")
	)


static func build_corral(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# 1. `0.0 m` Corral Floor (`x:[-29..-10], z:[-22..+20]`, leaving `x:[-27..-18.6], z:[-2..+20]` open for Grand Ramp & `-26..-22, -22..-17.5` for Undercroft stair!)
	k.call("bx", "th.basalt", Vector3(-16.0, -0.30, -12.0), Vector3(12.0, 0.60, 20.0), true)
	k.call("bx", "th.basalt", Vector3(-25.5, -0.30,  -9.5), Vector3( 7.0, 0.60, 15.0), true)
	k.call("bx", "th.basalt", Vector3(-14.3, -0.30,   9.0), Vector3( 8.6, 0.60, 22.0), true)
	if host == null or host.get("is_open_world") != true:
		k.call("bx", "th.turf", Vector3(0.0, -4.55, 0.0), Vector3(190.0, 0.70, 190.0), false)

	# West Gate opening onto Caravan Cross -735 (`x = -29.0, z = -8.0`)
	k.call("wall", "th.basalt", Vector3(-29.0, 0.0, -22.0), Vector3(-29.0, 0.0, 20.0), 4.8, 0.70, [
		{"s": 14.0, "w": 4.6, "h": 4.0, "y": 0.0},
	])

	# 2. Exact `3.50 m W x 3.20 m H` Route A Iron Choke-Gauge Arch (`x = -15.0, z = -10.0`) & Test Cart [E]!
	k.call("bx", "th.iron",    Vector3(-16.95, 1.75, -10.0), Vector3(0.40, 3.50, 0.55), true)
	k.call("bx", "th.iron",    Vector3(-13.05, 1.75, -10.0), Vector3(0.40, 3.50, 0.55), true)
	k.call("bx", "th.iron",    Vector3(-15.00, 3.38, -10.0), Vector3(4.30, 0.36, 0.55), true)
	k.call("bx", "th.saffron", Vector3(-15.00, 3.16, -10.0), Vector3(3.50, 0.08, 0.20), false) # Exact 3.50 x 3.20 m telltale bar!
	k.call("bx", "th.cedar",   Vector3(-15.00, 0.85,  -7.6), Vector3(2.40, 1.70, 2.80), true)

	# 3. Two Armored Pack-Glyptodonts (`Slot_Tack_TwoHorns`) & Alkali Hoof-Boot Bench
	k.call("pack_glyptodont", "th.scute", "th.leather", "th.brocade", Vector3(-15.0, 0.0,  4.0), false)
	k.call("pack_glyptodont", "th.scute", "th.leather", "th.brocade", Vector3(-15.0, 0.0, 12.0), false)
	k.call("bx", "th.juniper", Vector3(-12.0, 0.48, 16.5), Vector3(2.60, 0.96, 1.00), true)

	# 4. 25-Riser Basalt Stair down to `-4.0 m` Dark-Tube Undercroft (`x = -24.0, z: -17.2 -> -27.2`)
	k.call("stair_flight", "th.basalt", Vector3(-24.0, 0.0, -17.2), Vector3(-24.0, -4.0, -27.2), 2.4, 25)

	z.call("lamp", Vector3(-16.0, 3.8, -4.0), Color(1.00, 0.72, 0.34), 2.0, 18.0, false)
	z.call("u", "choke_gauge", Vector3(-15.0, 1.3, -6.0), "Roll Loaded Pack-Frame through 3.50 x 3.20 m Choke-Gauge Arch", func() -> void:
		host.call("action_choke_gauge")
	)
	z.call("u", "hoof_bench", Vector3(-12.0, 1.1, 15.6), "Inspect Glyptodont Tack & Alkali Hoof-Boot Bench", func() -> void:
		host.call("note", "hoof_bench")
	)


static func build_tally_hall(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# 1. Soaring `14.8 m` Great Split-Tally Hall (`x:[-10..+28], z:[-22..+20], y = 0.0 m`, `3.89x` cathedral release!)
	k.call("bx", "th.basalt.p", Vector3(9.0, -0.30, -1.0), Vector3(38.4, 0.60, 42.4), true)
	k.call("wall", "th.madder", Vector3(-10.0, 0.0, -22.0), Vector3(-10.0, 0.0, 20.0), 14.8, 0.75, [
		{"s": 18.0, "w": 4.4, "h": 4.4, "y": 0.0},
	])
	k.call("wall", "th.madder", Vector3(28.0, 0.0, -22.0), Vector3(28.0, 0.0, 20.0), 14.8, 0.75, [])
	k.call("wall", "th.basalt", Vector3(-10.0, 0.0, -22.0), Vector3(28.0, 0.0, -22.0), 14.8, 0.80, [])
	k.call("wall", "th.madder", Vector3(-10.0, 0.0,  20.0), Vector3(28.0, 0.0,  20.0), 14.8, 0.80, [])
	k.call("bx",   "th.basalt", Vector3(9.0, 15.05, -1.0), Vector3(39.4, 0.50, 43.4), true)

	# Monumental Basalt Piers & Crimson Two-Horns Brocade Banners
	for px: float in [-2.0, 12.0]:
		for pz: float in [-12.0, 4.0]:
			k.call("bx", "th.basalt",  Vector3(px, 7.4, pz), Vector3(1.15, 14.8, 1.15), true)
			k.call("bx", "th.kashi",   Vector3(px, 4.8, pz), Vector3(1.26, 0.55, 1.26), false)
			k.call("bx", "th.brocade", Vector3(px, 8.6, pz + 0.64), Vector3(0.95, 5.20, 0.06), false)

	# 2. Central Brass Weighbridge (`x = +3.0, z = -3.0`) & Split-Tally Cleaver Block (`x = +3.0, z = +5.5`) [E]
	k.call("bx",  "th.brass",   Vector3(3.0, 0.14, -3.0), Vector3(4.20, 0.28, 3.20), true)
	k.call("cyl", "th.brass",   Vector3(3.0, 1.45, -4.8), 0.34, 2.40, 14, true)
	k.call("cyl", "th.juniper", Vector3(3.0, 0.56,  5.5), 0.62, 1.12, 14, true)
	k.call("bx",  "th.brass",   Vector3(3.0, 1.22,  5.5), Vector3(0.55, 0.24, 0.14), false)

	# 3. Bimetallic `qud` <-> `Talent` Clearinghouse Counter (`x = +19.5, z = -4.0`) [E] TradeWindow + Tally-Chute Basket!
	k.call("bx",  "th.cream",   Vector3(19.5, 0.58, -4.0), Vector3(2.10, 1.16, 11.4), true)
	k.call("bx",  "th.kashi",   Vector3(18.42,0.58, -4.0), Vector3(0.08, 0.92, 11.2), false)
	k.call("cyl", "th.brass",   Vector3(19.5, 1.42, -1.5), 0.30, 0.55, 12, false)
	# Diagonal Brass Tally-Chute arriving from `+5.6 m` Cartography Balcony above!
	k.call("cyl", "th.brass",   Vector3(18.8, 3.40, -7.5), 0.14, 4.60, 10, false)
	k.call("cyl", "th.bronze",  Vector3(18.8, 1.26, -7.5), 0.42, 0.24, 12, false)

	# 4. THE WALL OF 1,200 UNCLAIMED WINTER TALLIES (`z = -21.2, x:[-6..+10]`) + `#114` Black Ninth Silk Knot!
	for row_y: float in [1.4, 2.3, 3.2, 4.1]:
		k.call("bx", "th.iron", Vector3(2.0, row_y, -21.2), Vector3(14.5, 0.08, 0.12), false)
		for ti in 18:
			k.call("bx", "th.juniper", Vector3(-5.0 + float(ti) * 0.82, row_y - 0.24, -21.15), Vector3(0.14, 0.46, 0.08), false)
	# Out-of-order Tally #114 wrapped in Black Ninth violet-black silk (`x = +2.38, y = 1.65, z = -21.05`)!
	k.call("bx", "th.silk.ninth", Vector3(2.38, 1.65, -21.04), Vector3(0.32, 0.36, 0.16), false)
	k.call("bx", "th.saffron",    Vector3(2.38, 1.65, -20.94), Vector3(0.10, 0.10, 0.06), false)

	z.call("lamp", Vector3( 3.0, 11.5, -3.0), Color(0.78, 0.88, 0.98), 2.8, 24.0, false)
	z.call("lamp", Vector3(19.0,  3.2, -4.0), Color(1.00, 0.74, 0.34), 2.4, 18.0, false)
	z.call("lamp", Vector3( 2.0,  3.2,-18.0), Color(1.00, 0.68, 0.28), 1.9, 16.0, false)
	z.call("u", "weighbridge", Vector3(3.0, 1.2, -3.0), "Weigh Salt al-Ban Bars on Great Brass Weighbridge", func() -> void:
		host.call("sound", "coin", Vector3(3.0, 1.2, -3.0), 0.9)
		host.call("note", "weighbridge")
	)
	z.call("u", "tally_cleaver", Vector3(3.0, 1.2, 5.5), "Split Fresh Juniper Tally into Stock & Counterfoil", func() -> void:
		host.call("action_split_tally")
	)
	z.call("u", "clearing_desk", Vector3(18.0, 1.3, -4.0), "Trade & Clear Drafts at Two-Horns Bimetallic Clearinghouse", func() -> void:
		host.call("open_two_horns_trade")
	)
	z.call("u", "unclaimed_wall", Vector3(2.38, 1.6, -19.8), "Match Strongbow Half-Tally #114-A on Unclaimed Tally Wall", func() -> void:
		host.call("action_match_tally_114")
	)


static func build_undercroft(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# `-4.0 m` Subterranean Basalt Dark-Tube Training Mockup (`x:[-28..+4], z:[-42..-22], h = 3.2 m` Route A gauge!)
	k.call("bx", "th.basalt", Vector3(-12.0, -4.30, -32.0), Vector3(33.0, 0.60, 21.0), true)
	k.call("bx", "th.basalt", Vector3(-12.0, -0.35, -32.0), Vector3(33.0, 0.70, 20.0), true)
	k.call("barrel_tunnel", "th.basalt", "th.basalt.p", Vector3(-26.0, -4.0, -32.0), 30.0, 2.6, true, 4.5)
	k.call("wall", "th.basalt", Vector3(-28.0, -4.0, -42.0), Vector3(4.0, -4.0, -42.0), 3.4, 0.70, [])
	k.call("wall", "th.basalt", Vector3(-28.0, -4.0, -22.0), Vector3(-26.5, -4.0, -22.0), 3.4, 0.70, [])
	k.call("wall", "th.basalt", Vector3(-21.5, -4.0, -22.0), Vector3(4.0, -4.0, -22.0), 3.4, 0.70, [])
	k.call("wall", "th.basalt", Vector3(4.0, -4.0, -42.0), Vector3(4.0, -4.0, -22.0), 3.4, 0.60, [
		{"s": 10.0, "w": 2.4, "h": 2.6, "y": 0.0},
	])
	# Golden `Chrysothrix` Sulfide-Lichen Streaks & False-Tally Blister-Crust Trapdoor (`x = -12.0, z = -32.0`) [E]
	for lx: float in [-20.0, -14.0, -8.0, -2.0]:
		k.call("bx", "th.glow.lichen", Vector3(lx, -2.15, -34.2), Vector3(1.60, 0.22, 0.08), false)
	k.call("bx",  "th.basalt.p", Vector3(-12.0, -3.92, -32.0), Vector3(2.80, 0.16, 2.40), false)
	k.call("cyl", "th.iron",     Vector3(-12.0, -3.35, -29.8), 0.08, 1.10, 8, true)

	z.call("lamp", Vector3(-12.0, -1.6, -32.0), Color(0.96, 0.76, 0.22), 1.4, 15.0, false)
	z.call("u", "false_tally_trap", Vector3(-12.0, -3.1, -29.8), "Trip False-Tally Blister-Crust Counterweight Lever", func() -> void:
		host.call("action_trip_trap")
	)
	z.call("u", "lichen_test", Vector3(-8.0, -2.4, -33.6), "Hold Sulfide-Lichen Vial to Lava-Tube Gas Vent", func() -> void:
		host.call("note", "lichen_test")
	)


static func build_apothecary(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# `-4.0 m` Cinder-Viper Apothecary, Sinter-Boiler & Lakeside Night-Postern (`x:[+4..+28], z:[-42..-22]`)
	k.call("bx", "th.basalt", Vector3(16.0, -4.30, -32.0), Vector3(25.0, 0.60, 21.0), true)
	k.call("bx", "th.basalt", Vector3(16.0, -0.35, -32.0), Vector3(25.0, 0.70, 20.0), true)
	k.call("wall", "th.basalt", Vector3(28.0, -4.0, -42.0), Vector3(28.0, -4.0, -22.0), 3.6, 0.70, [])
	k.call("wall", "th.basalt", Vector3( 4.0, -4.0, -22.0), Vector3(28.0, -4.0, -22.0), 3.6, 0.70, [])
	k.call("wall", "th.basalt", Vector3( 4.0, -4.0, -42.0), Vector3(28.0, -4.0, -42.0), 3.6, 0.80, [
		{"s": 12.0, "w": 1.6, "h": 2.3, "y": 0.0},
	])
	# Sinter-Boiler Firebox (`x = +21.0, z = -28.0`) -> heats Mezzanine Sinter-Kangs two floors up!
	k.call("bx",  "th.basalt",      Vector3(21.0, -2.6, -28.0), Vector3(3.40, 2.80, 2.60), true)
	k.call("bx",  "th.glow.sulfur", Vector3(21.0, -3.1, -29.35), Vector3(1.40, 0.85, 0.12), false)
	k.call("cyl", "th.iron",        Vector3(21.0, -1.2, -28.0), 0.36, 1.80, 10, false)
	# Cinder-Viper Alembic Table (`x = +11.0, z = -28.0`) & Lakeside Night-Postern (`x = +16.0, z = -41.4`)
	k.call("bx",  "th.juniper",   Vector3(11.0, -3.52, -28.0), Vector3(2.80, 0.96, 1.15), true)
	k.call("cyl", "th.glow.lake", Vector3(11.0, -2.82, -28.0), 0.22, 0.48, 12, false)
	k.call("bx",  "th.iron",      Vector3(16.0, -2.85, -41.6), Vector3(1.65, 2.30, 0.22), true)
	k.call("bx",  "th.glow.lake", Vector3(16.0, -2.60, -41.8), Vector3(1.30, 0.80, 0.08), false)

	z.call("lamp", Vector3(20.0, -2.0, -31.0), Color(1.00, 0.56, 0.16), 2.1, 15.0, false)
	z.call("lamp", Vector3(15.0, -2.0, -39.0), Color(0.35, 0.84, 0.90), 1.6, 12.0, false)
	z.call("u", "flue_damper", Vector3(19.2, -2.8, -28.0), "Open Sinter-Boiler Flue Damper (Heats Mezzanine Kangs!)", func() -> void:
		host.call("action_flue_damper")
	)
	z.call("u", "viper_alembic", Vector3(11.0, -2.9, -29.0), "Draw Cinder-Viper Anti-Coagulant Phial", func() -> void:
		host.call("action_brew_viper")
	)
	z.call("u", "night_postern", Vector3(16.0, -2.8, -40.4), "Inspect Locked Lakeside Cliff Night-Postern", func() -> void:
		host.call("note", "night_postern")
	)


static func build_guides_loft(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# `+5.6 m` Guides' Sinter-Kang Dormitory & Tea Loft (`x:[-28..-10], z:[-22..+18]`) + 13-riser Stair from `gate_court` (`+3.6 -> +5.6`)
	k.call("stair_flight", "th.juniper", Vector3(-14.0, 3.6, 21.6), Vector3(-14.0, 5.6, 17.6), 2.4, 13)
	k.call("bx", "th.juniper", Vector3(-19.0, 5.36, -2.0), Vector3(18.0, 0.48, 40.0), true)
	k.call("wall", "th.madder", Vector3(-28.0, 5.6, -22.0), Vector3(-28.0, 5.6, 18.0), 3.8, 0.65, [])
	k.call("wall", "th.madder", Vector3(-28.0, 5.6, -22.0), Vector3(-10.0, 5.6, -22.0), 3.8, 0.65, [
		{"s": 9.0, "w": 4.2, "h": 1.8, "y": 1.1},
	])
	k.call("wall", "th.madder", Vector3(-28.0, 5.6,  18.0), Vector3(-10.0, 5.6,  18.0), 3.8, 0.65, [
		{"s": 14.0, "w": 2.8, "h": 2.9, "y": 0.0},
	])
	k.call("wall", "th.juniper",Vector3(-10.0, 5.6, -22.0), Vector3(-10.0, 5.6, 13.0), 1.15, 0.28, [])
	k.call("bx",   "th.juniper",Vector3(-19.0, 9.55, -2.0), Vector3(18.6, 0.45, 40.4), true)

	# 6 Flue-Heated Travertine *Sinter-Kang* Beds & Racked Iron-Shod Pass-Staves by Height
	for bi in 6:
		var bz := -18.0 + float(bi) * 5.2
		k.call("bx", "th.cream",    Vector3(-24.8, 5.92, bz), Vector3(2.40, 0.64, 1.85), true)
		k.call("bx", "th.felt.tar", Vector3(-24.8, 6.28, bz), Vector3(2.20, 0.10, 1.65), false)
	for si in 5:
		var sh := 1.45 + float(si) * 0.16
		k.call("cyl", "th.juniper", Vector3(-18.0 + float(si) * 0.35, 5.6 + sh * 0.5, -21.2), 0.03, sh, 8, false)
	# Whistling Copper Snow-Kettle & Tea Hearth (`x = -16.0, z = +10.0`) [E]
	k.call("bx",  "th.cream",       Vector3(-16.0, 6.02, 10.0), Vector3(1.80, 0.84, 1.80), true)
	k.call("cyl", "th.glow.sulfur", Vector3(-16.0, 6.48, 10.0), 0.44, 0.10, 10, false)
	k.call("cyl", "th.brass",       Vector3(-16.0, 6.74, 10.0), 0.26, 0.44, 12, false)

	z.call("lamp", Vector3(-18.0, 8.2, -4.0), Color(1.00, 0.66, 0.26), 2.1, 18.0, false)
	z.call("u", "snow_kettle", Vector3(-16.0, 6.6, 8.8), "Pour Steaming Juniper Pass-Tea from Copper Snow-Kettle", func() -> void:
		host.call("sound", "steam", Vector3(-16.0, 6.7, 10.0), 0.8)
		host.call("note", "snow_kettle")
	)


static func build_cartography(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# `+5.6 m` South Mezzanine Bridge (`x:[-10..+14], z:[+13..+19.5]`) & Cartography Balcony (`x:[+14..+28], z:[-22..+19.5]`)
	k.call("bx", "th.juniper", Vector3( 2.0, 5.36, 16.25), Vector3(24.0, 0.48,  6.5), true)
	k.call("bx", "th.juniper", Vector3(21.0, 5.36, -1.25), Vector3(14.0, 0.48, 41.5), true)
	k.call("wall", "th.juniper", Vector3(-10.0, 5.6, 13.0), Vector3(14.0, 5.6, 13.0), 1.10, 0.26, [])
	k.call("wall", "th.juniper", Vector3( 14.0, 5.6,-22.0), Vector3(14.0, 5.6, 13.0), 1.10, 0.26, [])

	# Hanging Slate Relief Maps of Route A & Five Steaming Stones + Brass Tally-Chute (`x = +15.2, z = -7.5`) [E]
	for mz: float in [-14.0, -4.0, 5.0]:
		k.call("bx", "th.basalt.p", Vector3(27.2, 7.3, mz), Vector3(0.18, 2.20, 6.40), true)
		k.call("bx", "th.saffron",  Vector3(27.06,7.3, mz), Vector3(0.05, 0.14, 4.80), false)
	k.call("cyl", "th.brass", Vector3(15.2, 6.35, -7.5), 0.24, 1.50, 12, true)

	z.call("lamp", Vector3(21.0, 8.4, -4.0), Color(1.00, 0.78, 0.42), 2.0, 18.0, false)
	z.call("u", "route_board", Vector3(25.8, 7.0, -4.0), "Examine Shifting-Pass Route A & Route B Slate Maps", func() -> void:
		host.call("note", "route_board")
	)
	z.call("u", "tally_chute", Vector3(15.6, 6.5, -7.5), "Drop Updated Pass-Clearance Capsule down Brass Tally-Chute", func() -> void:
		host.call("action_drop_chute")
	)


static func build_sanctuary(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# 1. `+10.2 m` Grand Pass-Master's Twins Sanctuary (`x:[+8..+28], z:[-22..+8]`) + 29-riser Stair (`+5.6 -> +10.2`)
	k.call("stair_flight", "th.cream", Vector3(25.0, 5.6, 15.0), Vector3(25.0, 10.2, 6.5), 2.3, 29)
	# Floor slab cut open around stair head `x:[23.5..26.5], z:[6.5..8.0]`
	k.call("bx", "th.cream", Vector3(15.75, 9.96, -7.0), Vector3(15.5, 0.48, 30.0), true)
	k.call("bx", "th.cream", Vector3(25.75, 9.96, -7.8), Vector3( 4.5, 0.48, 28.4), true)
	k.call("wall", "th.madder", Vector3(8.0, 10.2, -22.0), Vector3(28.0, 10.2, -22.0), 4.4, 0.70, [
		{"s": 10.0, "w": 6.4, "h": 2.8, "y": 0.9},
	])
	k.call("wall", "th.madder", Vector3(8.0, 10.2, -22.0), Vector3(8.0, 10.2, 8.0), 4.4, 0.65, [])
	k.call("wall", "th.madder", Vector3(28.0, 10.2, -22.0), Vector3(28.0, 10.2, 8.0), 4.4, 0.65, [])
	k.call("wall", "th.madder", Vector3(8.0, 10.2, 8.0), Vector3(23.5, 10.2, 8.0), 4.4, 0.65, [])

	# 5 m Basalt & Quartz Relief Model of *Al-Qaranan* (`x = +18.0, z = -10.0`) [E]
	k.call("bx", "th.basalt",   Vector3(18.0, 10.65, -10.0), Vector3(5.20, 0.90, 3.60), true)
	k.call("cone_frustum", "th.obsidian", Vector3(16.6, 11.75, -10.0), 1.35, 0.22, 1.30, 14, false)
	k.call("cone_frustum", "th.quartz",   Vector3(19.4, 11.65, -10.0), 1.25, 0.18, 1.15, 14, false)
	k.call("bx", "th.cedar",    Vector3(21.5, 10.55,  -3.5), Vector3(1.50, 0.70, 1.00), true)

	# 2. `+14.8 m` Twin *Badgir* Windcatcher & Signal-Horns Roof + 29-riser Roof Stair (`+10.2 -> +14.8`)
	k.call("stair_flight", "th.cream", Vector3(10.4, 10.2, 4.5), Vector3(10.4, 14.8, -5.0), 2.2, 29)
	k.call("bx", "th.cream", Vector3(20.0, 14.58, -7.0), Vector3(16.0, 0.44, 30.0), true)
	# Twin Badgir Towers echoing Elder Ember Horn & Younger Rime Horn + Brass Signal Horns [E]
	for bx_t: float in [15.0, 23.0]:
		k.call("bx", "th.madder", Vector3(bx_t, 17.4, -15.0), Vector3(3.40, 5.20, 3.40), true)
		k.call("bx", "th.kashi",  Vector3(bx_t, 20.2, -15.0), Vector3(3.80, 0.45, 3.80), false)
		k.call("cone_frustum", "th.brass", Vector3(bx_t, 16.4, -12.8), 0.14, 0.46, 1.60, 12, false)

	z.call("lamp", Vector3(18.0, 13.2, -10.0), Color(0.85, 0.92, 1.00), 2.2, 18.0, false)
	z.call("u", "twins_model", Vector3(18.0, 11.3, -7.8), "Toggle Route A / Route B Lanterns on 5 m Al-Qaranan Model", func() -> void:
		host.call("action_toggle_twins_model")
	)
	z.call("u", "charter_chest", Vector3(21.5, 10.9, -3.5), "Open Great Caravan Charter Chest", func() -> void:
		host.call("open_chest", "charter_chest")
	, "store")
	z.call("u", "badgir_horns", Vector3(19.0, 16.0, -12.8), "Sound Twin Badgir Brass Signal Horns over Lake Erehwon", func() -> void:
		host.call("action_sound_horns")
	)
