extends RefCounted
## HOUSE OF THE RARE DEVISERS HQ — ALL 8 ARCHITECTURAL ZONE BUILDERS (2026-12-30).
## Includes the 6.5 m-Radius (`13.0 m` diameter) Pre-Cataclysm Lined Bore-to-Stair Tunnel,
## Corrugated Iron Royal Licence Gate & Nine-Lamp Stretch (`x = +36..+88 m` into Theodiga's east cliff!).

static func build_forecourt(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# 1. Cobblestone Canyon-Floor Salvage Forecourt (`x:[-36..-6], z:[-14..+32], y = 0.0 m`)
	k.call("bx", "rd.basalt", Vector3(-21.0, -0.30, 9.0), Vector3(30.4, 0.60, 46.4), true)
	if host == null or host.get("is_open_world") != true:
		k.call("bx", "rd.turf", Vector3(0.0, -0.68, 0.0), Vector3(240.0, 0.70, 220.0), false)
		# Standalone towering East Canyon Cliff Escarpment (`x >= +36 m`) swallowing the Bore!
		k.call("bx", "rd.cliff", Vector3(64.0, 14.0, -34.0), Vector3(58.0, 29.0, 52.0), false)
		k.call("bx", "rd.cliff", Vector3(64.0, 14.0,  34.0), Vector3(58.0, 29.0, 52.0), false)
		k.call("bx", "rd.cliff", Vector3(64.0, 21.0,   0.0), Vector3(58.0, 15.0, 20.0), false)

	# 2. Inlaid Brass Portal Jurisdictional Boundary Line (`x = -13.0`) — Salvagers stop west of here!
	k.call("bx", "rd.brass", Vector3(-13.0, 0.02, 4.0), Vector3(0.28, 0.05, 34.0), false)
	# Timber-and-Iron Scrap Weigh-Gantry (`x = -18.0, z = +8.0`) & Salvager Handcart [E]
	for gz: float in [4.5, 11.5]:
		k.call("bx", "rd.wood", Vector3(-18.0, 2.2, gz), Vector3(0.42, 4.4, 0.42), true)
	k.call("bx", "rd.iron.corr", Vector3(-18.0, 4.5, 8.0), Vector3(0.50, 0.45, 7.6), false)
	k.call("bx", "rd.wood",      Vector3(-21.5, 0.65, 8.0), Vector3(2.80, 0.85, 1.85), true)
	k.call("bx", "rd.iron.corr", Vector3(-21.5, 1.25, 8.0), Vector3(2.10, 0.45, 1.40), false)

	# 3. Canonical Xanadui Royal Fifth Charter Stele (`x = -11.0, z = -6.5`) & Brazier
	k.call("script_stele", "rd.ashlar", "rd.bronze", Vector3(-11.0, 0.0, -6.5), false)
	k.call("cyl", "rd.iron.corr", Vector3(-16.0, 0.55, 22.0), 0.48, 1.10, 12, true)
	k.call("cyl", "rd.glow.warm", Vector3(-16.0, 1.14, 22.0), 0.36, 0.12, 10, false)

	z.call("lamp", Vector3(-15.0, 4.2,  4.0), Color(1.00, 0.74, 0.36), 2.2, 20.0, false)
	z.call("u", "portal_line", Vector3(-18.0, 1.3, 8.0), "Inspect Salvager Weigh-Gantry & Brass Jurisdictional Line", func() -> void:
		host.call("note", "portal_line")
	)
	z.call("u", "charter_stele", Vector3(-12.2, 1.3, -6.5), "Read Royal Fifth (20%) & Bore-Licence Charter Stele", func() -> void:
		host.call("note", "charter_stele")
	)


static func build_haulage_vault(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# `0.0 m` Bore-Mouth Haulage & Sorting Vault (`x:[-6..+36], z:[-14..+14], h = 8.8 m`)
	k.call("bx", "rd.basalt", Vector3(15.0, -0.30, 0.0), Vector3(42.4, 0.60, 28.4), true)
	k.call("wall", "rd.lime", Vector3(-6.0, 0.0, -14.0), Vector3(-6.0, 0.0, 14.0), 8.8, 0.75, [
		{"s": 14.0, "w": 5.2, "h": 4.6, "y": 0.0},
	])
	k.call("wall", "rd.ashlar", Vector3(-6.0, 0.0,  14.0), Vector3(36.0, 0.0,  14.0), 8.8, 0.70, [
		{"s": 12.0, "w": 3.4, "h": 3.5, "y": 0.0},
	])
	k.call("wall", "rd.ashlar", Vector3(-6.0, 0.0, -14.0), Vector3(36.0, 0.0, -14.0), 8.8, 0.70, [
		{"s": 12.0, "w": 3.4, "h": 3.5, "y": 0.0},
	])
	k.call("bx", "rd.iron.corr", Vector3(15.0, 9.05, 0.0), Vector3(42.6, 0.50, 28.8), true)

	# Narrow-Gauge Iron Bore Rails & Greased Bronze Cart Turntable (`x = +14.0, z = 0.0`) [E]
	for rz: float in [-0.75, 0.75]:
		k.call("bx", "rd.iron.corr", Vector3(16.0, 0.05, rz), Vector3(42.0, 0.10, 0.14), false)
	k.call("cyl", "rd.bronze", Vector3(14.0, 0.06, 0.0), 2.40, 0.12, 18, false)
	# Godshearth Sulfur & Hearth-Wax Crate Stacks + Salvage Chest [E]
	k.call("bx", "rd.sulfur", Vector3(22.0, 0.65,  9.5), Vector3(2.40, 1.30, 1.80), true)
	k.call("bx", "rd.wax",    Vector3(26.0, 0.60,  9.5), Vector3(2.20, 1.20, 1.80), true)
	k.call("bx", "rd.wood",   Vector3(22.0, 0.45, -9.5), Vector3(1.60, 0.90, 1.10), true)

	z.call("lamp", Vector3( 6.0, 6.2, 0.0), Color(1.00, 0.76, 0.40), 2.4, 20.0, false)
	z.call("lamp", Vector3(26.0, 6.2, 0.0), Color(0.55, 0.92, 0.96), 2.4, 20.0, false)
	z.call("u", "rail_turntable", Vector3(14.0, 1.1, 2.2), "Inspect Narrow-Gauge Bore Rail Turntable", func() -> void:
		host.call("note", "rail_turntable")
	)
	z.call("u", "bore_salvage_chest", Vector3(22.0, 1.0, -8.5), "Open Bore-Mouth Assayed Salvage Crate", func() -> void:
		host.call("open_chest", "bore_salvage_chest")
	, "store")


static func build_bore_portal(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# 1. Sculpted Canyon Cliff Headwall Collar around `x = +36 m` (`y = 0..18 m`) + Open-World Cliff Overburden Cap (`+36..+90 m`)
	#    so the heightmap bore cut slot is completely sealed in natural cliff rock from above!
	k.call("bx", "rd.cliff", Vector3(36.8, 9.0, -11.5), Vector3(4.2, 18.0, 9.0), true)
	k.call("bx", "rd.cliff", Vector3(36.8, 9.0,  11.5), Vector3(4.2, 18.0, 9.0), true)
	k.call("bx", "rd.cliff", Vector3(36.8, 13.5,  0.0), Vector3(4.2,  9.0, 14.0), true)
	if host != null and host.get("is_open_world") == true:
		k.call("bx", "rd.cliff", Vector3(63.5, 24.0,  0.0), Vector3(53.0, 34.6, 22.0), false)
		k.call("bx", "rd.cliff", Vector3(63.5, 11.0, -11.5), Vector3(53.0, 22.0,  9.0), false)
		k.call("bx", "rd.cliff", Vector3(63.5, 11.0,  11.5), Vector3(53.0, 22.0,  9.0), false)

	# 2. THE 6.5 m-RADIUS (`13.0 m` DIAMETER) PRE-CATACLYSM WHITE-ALLOY LINED BORE TO STAIR (`x = +36..+88 m`)!
	k.call("bx", "rd.basalt", Vector3(62.0, -0.35, 0.0), Vector3(53.0, 0.70, 14.2), true)
	k.call("barrel_tunnel", "rd.anc.white", "rd.anc.rib", Vector3(36.0, 0.0, 0.0), 52.0, 6.5, true, 5.2)
	# Sealed inner Stair-bound bulkhead at `x = +87.8 m`
	k.call("bx", "rd.anc.rib", Vector3(87.8, 3.5, 0.0), Vector3(0.80, 7.2, 13.4), true)
	for rz: float in [-0.75, 0.75]:
		k.call("bx", "rd.iron.corr", Vector3(62.0, 0.05, rz), Vector3(51.0, 0.10, 0.14), false)

	# 3. Corrugated Iron Royal Licence Gate (`x = +38.2 m`, open central wicket `w = 4.6 m, h = 4.5 m`!) & Winch Lever [E]
	k.call("bx", "rd.iron.corr", Vector3(38.2, 2.4, -4.4), Vector3(0.45, 4.8, 4.2), true)
	k.call("bx", "rd.iron.corr", Vector3(38.2, 2.4,  4.4), Vector3(0.45, 4.8, 4.2), true)
	k.call("bx", "rd.iron.corr", Vector3(38.2, 5.6,  0.0), Vector3(0.45, 2.2, 13.0), true)
	k.call("cyl","rd.bronze",    Vector3(37.2, 1.2, -3.2), 0.24, 1.15, 12, true)

	# 4. THE NINE-LAMP STRETCH — Exactly 9 Cold Teal-White Moonglass Bulkhead Lamps spaced every `5.2 m` (`x = 41.2 .. 82.8`)!
	for li in 9:
		var lx := 41.2 + float(li) * 5.2
		k.call("bx",  "rd.bronze",    Vector3(lx, 6.05, 0.0), Vector3(0.36, 0.45, 0.36), false)
		k.call("cyl", "rd.glow.moon", Vector3(lx, 5.65, 0.0), 0.24, 0.42, 12, false)
	# Brass Bore-Draught Anemometer (`x = +44.0, z = +3.2`)
	k.call("cyl", "rd.brass", Vector3(44.0, 1.35, 3.2), 0.18, 1.50, 10, true)

	z.call("lamp", Vector3(46.0, 4.8, 0.0), Color(0.45, 0.94, 0.98), 2.4, 20.0, false)
	z.call("lamp", Vector3(64.0, 4.8, 0.0), Color(0.45, 0.94, 0.98), 2.4, 20.0, false)
	z.call("lamp", Vector3(80.0, 4.8, 0.0), Color(0.45, 0.94, 0.98), 2.2, 18.0, false)
	z.call("u", "licence_gate_winch", Vector3(37.2, 1.3, -2.5), "Present Royal Licence & Cycle Corrugated Bore Gate Winch", func() -> void:
		host.call("action_licence_gate")
	)
	z.call("u", "nine_lamp_circuit", Vector3(41.2, 1.5, -3.6), "Inspect Nine-Lamp Stretch Moonglass Bulkhead Circuit", func() -> void:
		host.call("note", "nine_lamp_stretch")
	)
	z.call("u", "anemometer", Vector3(44.0, 1.5, 2.5), "Read Brass Bore-Draught Anemometer (Wind from Stair)", func() -> void:
		host.call("note", "anemometer")
	)


static func build_assay_rotunda(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# `+0.4 m` Relic Assay & Royal Fifth (`20%`) Assessment Rotunda (`x:[-6..+32], z:[+14..+42], h = 14.0 m`)
	k.call("stair_flight", "rd.ashlar", Vector3(6.0, 0.0, 13.0), Vector3(6.0, 0.4, 14.6), 3.6, 3)
	k.call("bx", "rd.ashlar", Vector3(13.0, 0.10, 28.0), Vector3(38.4, 0.60, 28.4), true)
	k.call("wall", "rd.lime", Vector3(-6.0, 0.4, 14.0), Vector3(-6.0, 0.4, 42.0), 10.4, 0.75, [])
	k.call("wall", "rd.lime", Vector3(32.0, 0.4, 14.0), Vector3(32.0, 0.4, 42.0), 10.4, 0.75, [])
	k.call("wall", "rd.lime", Vector3(-6.0, 0.4, 42.0), Vector3(32.0, 0.4, 42.0), 10.4, 0.75, [])
	k.call("dome", "rd.copper", Vector3(6.0, 10.4, 28.0), 14.5, 1.8, 4.2, 20)
	k.call("bx",   "rd.ashlar", Vector3(25.0, 10.9, 28.0), Vector3(14.6, 0.50, 28.6), true)

	# 32-Riser Stair up to `+5.6 m` HM-04 Saffron History Monk Co-Cataloguing Gallery (`x = +28.5, z: 16.0 -> 26.5`)
	k.call("stair_flight", "rd.ashlar", Vector3(28.5, 0.4, 16.0), Vector3(28.5, 5.6, 26.5), 2.3, 32)

	# Sultan's 20% Royal Fifth Precision Balance (`x = +6.0, z = +28.0`) & Moonglass Spectroscope [E]
	k.call("cyl", "rd.ashlar",    Vector3(6.0, 0.94, 28.0), 2.10, 1.08, 18, true)
	k.call("cyl", "rd.gilt",      Vector3(6.0, 2.05, 28.0), 0.14, 1.25, 12, false)
	k.call("bx",  "rd.brass",     Vector3(6.0, 2.62, 28.0), Vector3(1.95, 0.10, 0.12), false)
	k.call("cyl", "rd.glow.moon", Vector3(12.5, 1.45, 33.0), 0.36, 0.44, 12, false)
	k.call("bx",  "rd.wood",      Vector3(12.5, 0.88, 33.0), Vector3(2.40, 0.96, 1.20), true)

	z.call("lamp", Vector3(6.0, 11.8, 28.0), Color(0.65, 0.94, 0.96), 2.6, 22.0, false)
	z.call("lamp", Vector3(6.0,  3.4, 24.0), Color(1.00, 0.78, 0.40), 2.2, 16.0, false)
	z.call("u", "fifth_scales", Vector3(6.0, 1.5, 25.8), "Assay Bore Rarity & Remit 20% Royal Fifth to Xanadu Sultanate", func() -> void:
		host.call("action_remit_royal_fifth")
	)


static func build_devising_floor(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# `+0.4 m` Clockwork, Lens-Grinding & Salvage Devising Floor (`x:[-6..+32], z:[-42..-14], h = 4.8 m`)
	k.call("stair_flight", "rd.ashlar", Vector3(6.0, 0.0, -13.0), Vector3(6.0, 0.4, -14.6), 3.6, 3)
	k.call("bx", "rd.ashlar", Vector3(13.0, 0.10, -28.0), Vector3(38.4, 0.60, 28.4), true)
	k.call("wall", "rd.lime", Vector3(32.0, 0.4, -42.0), Vector3(32.0, 0.4, -14.0), 5.0, 0.75, [])
	k.call("wall", "rd.lime", Vector3(-6.0, 0.4, -42.0), Vector3(32.0, 0.4, -42.0), 5.0, 0.75, [])
	k.call("wall", "rd.lime", Vector3(-6.0, 0.4, -42.0), Vector3(-6.0, 0.4, -14.0), 5.0, 0.65, [
		{"s": 14.0, "w": 2.8, "h": 3.0, "y": 0.0},
	])
	# Overhead Bronze Line-Shaft & 4 Moonglass Lens-Grinding Artificer Benches [E]
	k.call("cyl", "rd.bronze", Vector3(13.0, 4.35, -28.0), 0.12, 34.0, 10, false)
	for bx_i: float in [2.0, 10.0, 18.0, 25.0]:
		k.call("bx",  "rd.wood",      Vector3(bx_i, 0.88, -28.0), Vector3(3.20, 0.96, 1.30), true)
		k.call("cyl", "rd.bronze",    Vector3(bx_i, 1.56, -28.0), 0.32, 0.42, 12, false)
		k.call("cyl", "rd.glow.moon", Vector3(bx_i + 0.8, 1.48, -28.0), 0.18, 0.32, 10, false)

	z.call("lamp", Vector3(12.0, 3.8, -28.0), Color(1.00, 0.76, 0.38), 2.3, 20.0, false)
	z.call("u", "artificer_bench", Vector3(10.0, 1.4, -26.6), "Inspect Clockwork & Cold-Moonglass Artificer Bench", func() -> void:
		host.call("note", "artificer_bench")
	)


static func build_outfitting_store(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# `+0.4 m` Godshearth Summer-Expedition Outfitting Hall & Guild Store (`x:[-34..-6], z:[-42..-14], h = 5.4 m`)
	k.call("stair_flight", "rd.ashlar", Vector3(-20.0, 0.0, -13.0), Vector3(-20.0, 0.4, -14.6), 3.4, 3)
	k.call("bx", "rd.ashlar", Vector3(-20.0, 0.10, -28.0), Vector3(28.4, 0.60, 28.4), true)
	k.call("wall", "rd.lime", Vector3(-34.0, 0.4, -42.0), Vector3(-34.0, 0.4, -14.0), 5.4, 0.70, [])
	k.call("wall", "rd.lime", Vector3(-34.0, 0.4, -42.0), Vector3( -6.0, 0.4, -42.0), 5.4, 0.70, [])
	k.call("wall", "rd.lime", Vector3(-34.0, 0.4, -14.0), Vector3( -6.0, 0.4, -14.0), 5.4, 0.70, [
		{"s": 14.0, "w": 3.4, "h": 3.4, "y": 0.0},
	])
	k.call("bx", "rd.copper", Vector3(-20.0, 6.05, -28.0), Vector3(29.2, 0.50, 29.2), true)

	# Outfitting Counter [E] TradeWindow (`rare_devisers`) + Cold Moonglass Lamp Display
	k.call("bx",  "rd.wood",      Vector3(-20.0, 0.94, -31.0), Vector3(9.40, 1.08, 1.60), true)
	k.call("cyl", "rd.brass",     Vector3(-22.0, 1.68, -31.0), 0.28, 0.46, 12, false)
	k.call("cyl", "rd.glow.moon", Vector3(-18.0, 1.72, -31.0), 0.24, 0.48, 12, false)
	k.call("bx",  "rd.sulfur",    Vector3(-29.5, 0.90, -24.0), Vector3(2.20, 1.00, 3.60), true)

	z.call("lamp", Vector3(-20.0, 4.0, -26.0), Color(1.00, 0.78, 0.42), 2.4, 18.0, false)
	z.call("u", "devisers_store", Vector3(-20.0, 1.4, -29.6), "Trade with House of the Rare Devisers Outfitting Store", func() -> void:
		host.call("open_devisers_trade")
	)


static func build_hm04_gallery(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# `+5.6 m` HM-04 Saffron History Monk Co-Cataloguing Mezzanine (`x:[+18..+32], z:[+14..+42]`, cut around stair `x:[27..30], z:[16..26.5]`)
	k.call("bx", "rd.wood", Vector3(22.5, 5.36, 28.0), Vector3(9.0, 0.48, 28.0), true)
	k.call("bx", "rd.wood", Vector3(29.5, 5.36, 34.25), Vector3(5.0, 0.48, 15.5), true)
	k.call("wall", "rd.wood", Vector3(18.0, 5.6, 14.0), Vector3(18.0, 5.6, 42.0), 1.10, 0.26, [])
	# Saffron Banner, Provenance Wax-Seal Press & Serial-Plate Lectern (`x = +22.0, z = +32.0`) [E]
	k.call("bx",  "rd.saffron", Vector3(31.2, 7.8, 32.0), Vector3(0.08, 3.40, 2.20), false)
	k.call("bx",  "rd.wood",    Vector3(22.5, 6.08, 32.0), Vector3(2.80, 0.96, 1.30), true)
	k.call("cyl", "rd.brass",   Vector3(22.5, 6.78, 32.0), 0.24, 0.52, 12, false)

	z.call("lamp", Vector3(23.0, 8.2, 30.0), Color(1.00, 0.76, 0.32), 2.0, 16.0, false)
	z.call("u", "hm04_press", Vector3(22.5, 6.6, 30.6), "Stamp Pre-Cataclysm Docket at HM-04 Saffron Provenance Press", func() -> void:
		host.call("action_stamp_hm04")
	)


static func build_conclave_loggia(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# `+5.6 m` East Bore-Watch Bridge (`x:[+24..+32], z:[-14..+14]`) & Arch-Deviser's Conclave Hall (`x:[-6..+32], z:[-42..-14]`)
	k.call("bx", "rd.wood",   Vector3(28.0, 5.36,   0.0), Vector3( 8.0, 0.48, 28.0), true)
	k.call("bx", "rd.ashlar", Vector3(13.0, 5.36, -28.0), Vector3(38.4, 0.48, 28.4), true)
	k.call("wall", "rd.wood", Vector3(24.0, 5.6, -14.0), Vector3(24.0, 5.6, 14.0), 1.10, 0.26, [])
	k.call("wall", "rd.lime", Vector3(-6.0, 5.6, -42.0), Vector3(32.0, 5.6, -42.0), 4.2, 0.70, [])
	k.call("wall", "rd.lime", Vector3(32.0, 5.6, -42.0), Vector3(32.0, 5.6, -14.0), 4.2, 0.70, [])
	k.call("wall", "rd.lime", Vector3(-6.0, 5.6, -42.0), Vector3(-6.0, 5.6, -14.0), 4.2, 0.65, [
		{"s": 14.0, "w": 8.0, "h": 3.2, "y": 0.0},
	])

	# Circular Bronze Artificer Licence Conclave Table (`x = +14.0, z = -28.0`) [E]
	k.call("cyl", "rd.bronze", Vector3(14.0, 6.08, -28.0), 2.80, 0.96, 20, true)
	for ci in 7:
		var ang := float(ci) * TAU / 7.0
		k.call("bx", "rd.wood", Vector3(14.0 + cos(ang) * 3.6, 5.95, -28.0 + sin(ang) * 3.6), Vector3(0.70, 0.70, 0.70), true)

	# 27-Riser Stair up to `+10.0 m` Great-Dam Panorama Loggia (`x = +20.0 -> +11.0, z = -17.0`)
	k.call("stair_flight", "rd.ashlar", Vector3(21.0, 5.6, -17.0), Vector3(12.0, 10.0, -17.0), 2.2, 27)
	k.call("bx", "rd.ashlar", Vector3(4.0, 9.76, -29.5), Vector3(20.0, 0.48, 25.0), true)
	k.call("bx", "rd.copper", Vector3(23.0, 9.95, -28.0), Vector3(18.6, 0.45, 28.4), true)

	z.call("lamp", Vector3(14.0, 8.4, -28.0), Color(1.00, 0.80, 0.44), 2.2, 18.0, false)
	z.call("u", "conclave_map", Vector3(14.0, 6.7, -25.0), "Examine Conclave Stair-Bore & Godshearth Relief Table", func() -> void:
		host.call("note", "conclave_map")
	)
