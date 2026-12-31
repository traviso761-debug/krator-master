extends RefCounted
## QIBLAI CONCESSION — GEOMANCER & PRISMARCHY THRESHOLD BUILDERS (ZONES I..V) (2026-12-30).
## Strict Cultural Law:
##   - Zone I (`threshold`, +4.0 m): Qiblai Saffron & Gilt Tithe Gate-Temple + Ancient-Core Council Generator.
##   - Zones II..V (`pipeline_lane`, `refinery` 14.5 m, `chapterhouse` 16.0 m, `deep_rig` -3.8 m):
##     Geomancer Basalt, Refractory Fireclay, Rust-Patinated Iron, Brass Dials, and Living-Grout Cores.
##   - ZERO English Label3D nodes!

static func build_threshold(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# 1. Elevated +4.0 m West-Gate Apron (`x:[48..86], z:[-26..+30]`) & 25-riser Main Ramp (`x:36->48, y:0->4`)
	k.call("bx", "qc.sandstone", Vector3(67.0, 1.80, 2.0), Vector3(38.0, 4.40, 56.0), true)
	k.call("stair_flight", "qc.sandstone", Vector3(36.0, 0.0, 0.0), Vector3(48.0, 4.0, 0.0), 8.6, 25)
	for sz: float in [-4.6, 4.6]:
		k.call("bx", "qc.saffron", Vector3(42.0, 2.2, sz), Vector3(12.2, 4.8, 0.65), true)

	# 2. Prismarchy Saffron Tithe Gate-Temple (`x:[54..84], z:[-24..-2], y = +4.0 m`, ceiling 6.8 m)
	k.call("bx", "qc.trav", Vector3(69.0, 4.02, -13.0), Vector3(29.6, 0.08, 21.6), false)
	k.call("wall", "qc.saffron", Vector3(54.0, 4.0, -24.0), Vector3(54.0, 4.0, -2.0), 6.8, 0.65, [
		{"s": 11.0, "w": 3.2, "h": 3.4, "y": 0.0},
	])
	k.call("wall", "qc.saffron", Vector3(84.0, 4.0, -24.0), Vector3(84.0, 4.0, -2.0), 6.8, 0.65, [
		{"s": 11.0, "w": 3.2, "h": 3.4, "y": 0.0},
	])
	k.call("wall", "qc.saffron", Vector3(54.0, 4.0, -24.0), Vector3(84.0, 4.0, -24.0), 6.8, 0.65, [])
	k.call("wall", "qc.saffron", Vector3(54.0, 4.0, -2.0),  Vector3(84.0, 4.0, -2.0),  6.8, 0.65, [
		{"s": 15.0, "w": 3.0, "h": 3.2, "y": 0.0},
	])
	k.call("bx", "qc.sandstone", Vector3(69.0, 11.05, -13.0), Vector3(31.2, 0.50, 23.2), true)
	k.call("bx", "qc.gilt",      Vector3(69.0, 11.45, -13.0), Vector3(12.0, 0.35, 10.0), false)
	# Gilt Kora Prayer-Wheel Row & Tocharian Sound-Grid Charter Stele (Zero English!)
	k.call("kora_wheel_row", "qc.wood", "qc.gilt", Vector3(51.8, 4.0, -13.0), 6, 1.35, false)
	k.call("script_stele", "qc.sandstone", "qc.gilt", Vector3(51.2, 4.0, -4.2), false)
	# Surge-Drum Dip-Stick Flowmeter & Assay Desk [E]
	k.call("cyl", "qc.brass",      Vector3(68.0, 5.15, -16.5), 0.95, 2.30, 16, true)
	k.call("cyl", "qc.glow.kero",  Vector3(68.0, 5.20, -15.52), 0.24, 1.45, 10, false)
	k.call("bx",  "qc.wood",       Vector3(73.5, 4.55, -16.5), Vector3(2.80, 1.10, 1.20), true)

	# 3. Council Generator Switchgear Hall (`x:[54..84], z:[6..28], y = +4.0 m`, ceiling 11.0 m)
	k.call("bx", "qc.concrete", Vector3(69.0, 4.02, 17.0), Vector3(29.6, 0.08, 21.6), false)
	k.call("wall", "qc.sandstone", Vector3(54.0, 4.0, 6.0), Vector3(54.0, 4.0, 28.0), 10.8, 0.70, [
		{"s": 10.0, "w": 3.4, "h": 3.8, "y": 0.0},
	])
	k.call("wall", "qc.sandstone", Vector3(84.0, 4.0, 6.0),  Vector3(84.0, 4.0, 28.0), 10.8, 0.70, [])
	k.call("wall", "qc.sandstone", Vector3(54.0, 4.0, 6.0),  Vector3(84.0, 4.0, 6.0),  10.8, 0.70, [])
	k.call("wall", "qc.sandstone", Vector3(54.0, 4.0, 28.0), Vector3(84.0, 4.0, 28.0), 10.8, 0.70, [])
	k.call("bx", "qc.iron", Vector3(69.0, 15.05, 17.0), Vector3(31.4, 0.50, 23.4), true)
	# Salvaged Ancient White-Alloy Dynamo Core + Copper Bus-Switch [E]
	k.call("cyl", "qc.anc.white", Vector3(71.0, 5.8, 17.0), 2.20, 3.60, 18, true)
	k.call("cyl", "qc.copper",    Vector3(66.5, 5.6, 17.0), 1.65, 3.20, 16, true)
	k.call("bx",  "qc.iron",      Vector3(61.5, 5.1, 22.0), Vector3(1.80, 2.20, 0.90), true)
	k.call("bx",  "qc.glow.arc",  Vector3(61.5, 5.8, 21.5), Vector3(0.75, 0.45, 0.14), false)
	# Timber Catenary Power Poles marching east into Qiblai!
	for px: float in [50.0, 68.0, 85.0]:
		k.call("cyl", "qc.toron", Vector3(px, 8.5, 2.0), 0.22, 9.0, 8, true)
		k.call("bx",  "qc.toron", Vector3(px, 12.6, 2.0), Vector3(0.30, 0.26, 2.80), false)
		k.call("cyl", "qc.glow.arc", Vector3(px, 12.2, 0.8), 0.18, 0.34, 8, false)
	# Naphtha Tank-Wagon parked on Apron
	k.call("cyl", "qc.ochre.rig", Vector3(49.5, 5.45, 12.0), 1.15, 4.20, 14, true)
	k.call("bx",  "qc.wood",      Vector3(49.5, 4.55, 12.0), Vector3(2.50, 0.55, 4.60), true)

	z.call("lamp", Vector3(68.0, 8.2, -13.0), Color(1.0, 0.74, 0.34), 2.4, 18.0, false)
	z.call("lamp", Vector3(69.0, 9.4,  17.0), Color(0.74, 0.90, 1.00), 2.8, 20.0, false)
	z.call("u", "dipstick_meter", Vector3(68.0, 5.2, -14.8), "Sound LC-06 Oil Surge-Drum with Saffron Dip-Gauge", func() -> void:
		host.call("action_sound_tithe")
	)
	z.call("u", "generator_switch", Vector3(61.5, 5.3, 21.0), "Throw Council Generator Main Avenue Bus-Switch", func() -> void:
		host.call("action_generator_bus")
	)
	z.call("u", "tithe_chest", Vector3(73.5, 5.1, -15.4), "Inspect Prismarchy Tithe Voucher Box", func() -> void:
		host.call("open_chest", "tithe_chest")
	, "store")


static func build_pipeline_lane(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# 1. Red-Clay Boundary Road (`x:[-86..+36], z:[-14..+14], y = 0.0 m`)
	k.call("bx", "qc.redclay", Vector3(-25.0, -0.30, 0.0), Vector3(122.0, 0.60, 28.0), true)
	# Standalone horizon ground skirts when not mounted in open world
	if host == null or host.get("is_open_world") != true:
		k.call("bx", "qc.turf", Vector3(0.0, -4.40, 0.0), Vector3(260.0, 0.80, 260.0), false)

	# 2. Overhead Crude Pipeline & Expansion Loop (`z = +11.6`)
	k.call("bx", "qc.iron", Vector3(-22.0, 3.65, 11.6), Vector3(112.0, 0.44, 0.44), false)
	for px: float in [-74.0, -52.0, -30.0, -8.0, 14.0, 32.0]:
		k.call("bx", "qc.iron", Vector3(px, 1.80, 11.6), Vector3(0.38, 3.60, 0.38), true)
	# Expansion U-loop at `x = -18.0`
	k.call("bx", "qc.copper", Vector3(-18.0, 5.10, 11.6), Vector3(3.40, 0.40, 0.40), false)
	k.call("bx", "qc.copper", Vector3(-19.6, 4.35, 11.6), Vector3(0.40, 1.60, 0.40), false)
	k.call("bx", "qc.copper", Vector3(-16.4, 4.35, 11.6), Vector3(0.40, 1.60, 0.40), false)

	# 3. LC-06 Lease Boundary Obelisk & "A Pair That Differs" Rival Arc-Lamps (`x = -26.0`)
	k.call("bx",  "qc.basalt",  Vector3(-26.0, 1.35, 9.2), Vector3(1.15, 2.70, 1.15), true)
	k.call("cyl", "qc.carbide", Vector3(-26.0, 2.92, 9.2), 0.38, 0.46, 10, false)
	# South Geomancer Kerosene-Pulsed Sooty Lamp vs North Yuni Clean Copper-Bus Arc Lamp
	k.call("cyl", "qc.rust",      Vector3(-24.0, 2.30,  9.2), 0.12, 4.60, 8, true)
	k.call("cyl", "qc.glow.kero", Vector3(-24.0, 4.72,  9.2), 0.28, 0.44, 10, false)
	k.call("cyl", "qc.copper",    Vector3(-24.0, 2.30, -9.2), 0.12, 4.60, 8, true)
	k.call("cyl", "qc.glow.arc",  Vector3(-24.0, 4.72, -9.2), 0.28, 0.44, 10, false)

	# 4. Iridescent Asphalt Seep & Nodding Walking-Beam Pumpjack Rig (`x = -68.0, z = +6.5`)
	k.call("cyl", "qc.pitch",     Vector3(-68.0, 0.03, 6.5), 4.60, 0.06, 18, false)
	k.call("bx",  "qc.concrete",  Vector3(-68.0, 0.25, 6.5), Vector3(5.60, 0.50, 2.80), true)
	k.call("bx",  "qc.ochre.rig", Vector3(-68.0, 2.10, 6.5), Vector3(0.65, 3.60, 1.40), true)
	var beam_pivot := Node3D.new()
	beam_pivot.name = "WalkingBeamPivot"
	beam_pivot.position = Vector3(-68.0, 3.85, 6.5)
	z.add_child(beam_pivot)
	var mats_ref: Object = z.get("mats")
	mats_ref.set("who", "pipeline_lane")
	var m_rig: Material = mats_ref.call("mat", "qc.ochre.rig")
	var m_irn: Material = mats_ref.call("mat", "qc.iron")
	var bm_mi := MeshInstance3D.new()
	var bm_box := BoxMesh.new(); bm_box.size = Vector3(5.40, 0.42, 0.46)
	bm_mi.mesh = bm_box; bm_mi.material_override = m_rig; bm_mi.layers = z.call("layers")
	beam_pivot.add_child(bm_mi)
	var head_mi := MeshInstance3D.new()
	var head_box := BoxMesh.new(); head_box.size = Vector3(0.75, 1.45, 0.62)
	head_mi.mesh = head_box; head_mi.material_override = m_irn; head_mi.position = Vector3(-2.65, -0.35, 0.0); head_mi.layers = z.call("layers")
	beam_pivot.add_child(head_mi)
	z.set_meta("pumpjack_pivot", beam_pivot)

	# 5. Boundary Road Geomancer Fuel Kiosk (`x = +22.0, z = +8.5`) [E] TradeWindow (20% charter discount!)
	k.call("bx",  "qc.basalt",    Vector3(22.0, 0.20, 8.8), Vector3(7.40, 0.40, 4.80), true)
	k.call("bx",  "qc.iron",      Vector3(22.0, 3.15, 8.8), Vector3(7.80, 0.28, 5.20), false)
	for cx: float in [-3.3, 3.3]:
		for cz: float in [-2.0, 2.0]:
			k.call("bx", "qc.rust", Vector3(22.0 + cx, 1.65, 8.8 + cz), Vector3(0.28, 2.90, 0.28), true)
	k.call("bx",  "qc.fireclay",  Vector3(22.0, 0.90, 9.4), Vector3(4.20, 1.00, 1.10), true)
	k.call("cyl", "qc.brass",     Vector3(20.4, 1.85, 9.4), 0.28, 0.95, 12, false)
	k.call("cyl", "qc.ochre.rig", Vector3(24.6, 0.88, 9.6), 0.44, 1.15, 12, true)

	z.call("lamp", Vector3(-24.0, 4.6, -8.8), Color(0.75, 0.92, 1.00), 2.2, 18.0, false)
	z.call("lamp", Vector3( 22.0, 2.8,  8.5), Color(1.00, 0.68, 0.26), 2.2, 15.0, false)
	z.call("u", "lease_obelisk", Vector3(-26.0, 1.4, 7.8), "Inspect LC-06 Lease Obelisk & Rival Streetlamps", func() -> void:
		host.call("note", "lease_obelisk")
	)
	z.call("u", "expansion_valve", Vector3(-18.0, 1.6, 10.6), "Bleed Pipeline Expansion-Loop Manometer", func() -> void:
		host.call("sound", "steam", Vector3(-18.0, 3.5, 11.6), 0.85)
		host.call("note", "expansion_valve")
	)
	z.call("u", "pumpjack_clutch", Vector3(-64.8, 1.3, 6.5), "Toggle Nodding Pumpjack Walking-Beam Clutch (9 SPM)", func() -> void:
		host.call("action_toggle_pumpjack")
	)
	z.call("u", "fuel_kiosk", Vector3(22.0, 1.3, 7.6), "Trade at Geomancer Charter Fuel Kiosk (20% Discount)", func() -> void:
		host.call("open_geomancer_trade")
	)


static func build_refinery(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# 1. 14.5 m Fireclay Cracking Still-House (`x:[-18..+22], z:[+14..+68], y = 0.0 m`) + Canteen (`x:[+22..+34], z:[+14..+44]`)
	k.call("bx", "qc.concrete", Vector3(8.0, -0.30, 41.0), Vector3(53.0, 0.60, 55.0), true)
	k.call("wall", "qc.fireclay", Vector3(-18.0, 0.0, 14.0), Vector3(22.0, 0.0, 14.0), 14.5, 0.70, [
		{"s": 20.0, "w": 3.8, "h": 4.0, "y": 0.0},
	])
	k.call("wall", "qc.fireclay", Vector3(-18.0, 0.0, 68.0), Vector3(34.0, 0.0, 68.0), 14.5, 0.70, [])
	k.call("wall", "qc.fireclay", Vector3(-18.0, 0.0, 14.0), Vector3(-18.0, 0.0, 68.0), 14.5, 0.70, [])
	k.call("wall", "qc.fireclay", Vector3(22.0, 0.0, 14.0), Vector3(22.0, 0.0, 44.0), 14.5, 0.60, [
		{"s": 14.0, "w": 2.4, "h": 2.6, "y": 0.0},
	])
	k.call("wall", "qc.brick.soot", Vector3(34.0, 0.0, 14.0), Vector3(34.0, 0.0, 68.0), 9.6, 0.65, [])
	k.call("wall", "qc.brick.soot", Vector3(22.0, 0.0, 14.0), Vector3(34.0, 0.0, 14.0), 4.6, 0.60, [])
	k.call("bx", "qc.iron", Vector3(2.0, 14.75, 41.0), Vector3(41.6, 0.50, 55.4), true)
	k.call("bx", "qc.iron", Vector3(28.0, 9.85, 41.0), Vector3(13.0, 0.45, 55.0), true)

	# 2. Towering 4-Cut Copper Fractional Cracking Retort Rig (`x = 0.0, z = +42.0`)
	k.call("bx",  "qc.fireclay",  Vector3(0.0, 1.35, 42.0), Vector3(9.40, 2.70, 9.40), true)
	k.call("bx",  "qc.glow.fire", Vector3(0.0, 1.10, 37.22), Vector3(3.20, 1.20, 0.14), false)
	k.call("cyl", "qc.copper",    Vector3(0.0, 7.60, 42.0), 2.35, 10.20, 18, true)
	for tray_y: float in [4.2, 6.4, 8.6, 10.8]:
		k.call("cyl", "qc.brass", Vector3(0.0, tray_y, 42.0), 2.58, 0.28, 18, false)
	# 4 Fractional Condenser Pipes + Manifold Wheel (`x = +6.5, z = +35.0`) [E]
	for ci in 4:
		k.call("cyl", "qc.copper", Vector3(5.2 + float(ci) * 1.1, 2.4, 36.0), 0.28, 4.8, 10, true)
	k.call("bx",  "qc.brass", Vector3(6.8, 1.35, 34.4), Vector3(2.20, 1.10, 0.90), true)

	# 3. Overhead Condenser Catwalk (`y = +4.4 m`, `x:[22..33.4], z:[44..67]`) & 28-riser Stair
	k.call("bx", "qc.iron", Vector3(28.0, 4.18, 55.5), Vector3(11.4, 0.44, 23.0), true)
	k.call("stair_flight", "qc.iron", Vector3(18.5, 0.0, 45.5), Vector3(18.5, 4.4, 56.5), 2.0, 28)
	k.call("bx", "qc.iron", Vector3(20.6, 4.18, 58.0), Vector3(3.6, 0.44, 4.0), true)

	# 4. Drillers' Tin-Cup Billy-Tea Canteen (`x:[22..34], z:[14..44], y = 0.0 m`)
	k.call("bx",  "qc.wood",      Vector3(28.0, 0.48, 26.0), Vector3(2.40, 0.96, 6.20), true)
	k.call("cyl", "qc.iron",      Vector3(31.2, 0.65, 22.0), 0.55, 1.30, 12, true)
	k.call("cyl", "qc.glow.fire", Vector3(31.2, 1.32, 22.0), 0.40, 0.08, 10, false)
	k.call("cyl", "qc.copper",    Vector3(31.2, 1.56, 22.0), 0.24, 0.42, 10, false)
	# Six pairs of muddy rig-boots lined up neatly by shift
	for bi in 6:
		k.call("bx", "qc.leather", Vector3(32.8, 0.18, 25.0 + float(bi) * 0.95), Vector3(0.36, 0.36, 0.42), false)

	z.call("lamp", Vector3(0.0,  3.4, 34.0), Color(1.00, 0.50, 0.14), 3.2, 20.0, false)
	z.call("lamp", Vector3(0.0, 10.5, 48.0), Color(1.00, 0.68, 0.28), 2.2, 22.0, false)
	z.call("lamp", Vector3(28.0, 3.0, 26.0), Color(1.00, 0.72, 0.34), 1.8, 14.0, false)
	z.call("u", "retort_manifold", Vector3(6.8, 1.4, 33.4), "Shift 4-Cut Fractional Cracking Condenser Manifold", func() -> void:
		host.call("action_shift_manifold")
	)
	z.call("u", "billy_kettle", Vector3(30.4, 1.2, 22.0), "Pour Sweet Catch Tea at Drillers' Tin-Cup Canteen", func() -> void:
		host.call("sound", "steam", Vector3(31.2, 1.5, 22.0), 0.75)
		host.call("note", "billy_kettle")
	)


static func build_chapterhouse(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# 1. Floor Slab (`y = +0.4 m`, `x:[-76..-24], z:[+14..+68]`), leaving east stair well `x:[-31.4..-26.6], z:[53.5..68]` open!
	k.call("stair_flight", "qc.basalt", Vector3(-50.0, 0.0, 12.6), Vector3(-50.0, 0.4, 14.2), 3.2, 3)
	k.call("bx", "qc.basalt.p", Vector3(-50.0, 0.10, 18.0), Vector3(13.0, 0.60, 8.0), true)
	k.call("bx", "qc.basalt.p", Vector3(-53.8, 0.10, 45.0), Vector3(44.4, 0.60, 46.0), true) # x:[-76..-31.6]
	k.call("bx", "qc.basalt.p", Vector3(-27.8, 0.10, 37.75), Vector3(7.6, 0.60, 31.5), true) # x:[-31.6..-24], z:[22..53.5]
	k.call("bx", "qc.basalt.p", Vector3(-25.2, 0.10, 60.75), Vector3(2.4, 0.60, 14.5), true) # east rim beside stair well

	# 2. Compressed 2.8 m Basalt Airlock (`x:[-56..-44], z:[14..22]`) -> 16.0 m Monumental Oculus Drum (`5.71x` release!)
	k.call("wall", "qc.basalt", Vector3(-56.0, 0.4, 14.0), Vector3(-44.0, 0.4, 14.0), 3.0, 0.65, [
		{"s": 6.0, "w": 2.6, "h": 2.5, "y": 0.0},
	])
	k.call("wall", "qc.basalt", Vector3(-56.0, 0.4, 14.0), Vector3(-56.0, 0.4, 22.0), 3.0, 0.65, [])
	k.call("wall", "qc.basalt", Vector3(-44.0, 0.4, 14.0), Vector3(-44.0, 0.4, 22.0), 3.0, 0.65, [])
	k.call("bx",   "qc.basalt", Vector3(-50.0, 3.45, 18.0), Vector3(13.2, 0.45, 8.4), true)

	k.call("wall", "qc.basalt", Vector3(-76.0, 0.4, 22.0), Vector3(-24.0, 0.4, 22.0), 11.2, 0.80, [
		{"s": 26.0, "w": 2.8, "h": 2.7, "y": 0.0},
	])
	k.call("wall", "qc.basalt", Vector3(-76.0, 0.4, 22.0), Vector3(-76.0, 0.4, 68.0), 11.2, 0.80, [])
	k.call("wall", "qc.basalt", Vector3(-24.0, 0.4, 22.0), Vector3(-24.0, 0.4, 68.0), 11.2, 0.80, [])
	k.call("wall", "qc.basalt", Vector3(-76.0, 0.4, 68.0), Vector3(-24.0, 0.4, 68.0), 11.2, 0.80, [
		{"s": 47.0, "w": 2.6, "h": 2.8, "y": 0.0},
	])
	# Corner pendentive spandrel slabs sealing the 52 x 46 m drum corners beneath the 25 m Oculus Dome (+16.4 m)
	for sp_x: float in [-69.5, -30.5]:
		k.call("bx", "qc.basalt", Vector3(sp_x, 11.45, 45.0), Vector3(13.6, 0.50, 46.6), true)
	for sp_z: float in [26.5, 63.5]:
		k.call("bx", "qc.basalt", Vector3(-50.0, 11.45, sp_z), Vector3(26.0, 0.50, 9.6), true)
	# Basalt Oculus Dome crowning at +16.4 m
	k.call("dome", "qc.basalt", Vector3(-50.0, 11.4, 45.0), 25.0, 2.6, 5.2, 22)

	# 3. 27-Riser Stair descending into `-3.8 m` Sub-Surface Blowout Cellar (`x = -29.0, z: 53.6 -> 67.2`)
	k.call("stair_flight", "qc.basalt", Vector3(-29.0, 0.4, 53.6), Vector3(-29.0, -3.8, 67.2), 2.3, 27)

	# 4. Illuminated Sub-Salt Strata Relief-Map Table (`x = -50.0, z = +45.0`) [E]
	k.call("cyl", "qc.basalt",     Vector3(-50.0, 0.92, 45.0), 3.10, 1.04, 20, true)
	k.call("cyl", "qc.glow.grout", Vector3(-50.0, 1.47, 45.0), 2.75, 0.08, 20, false)
	k.call("cyl", "qc.pitch",      Vector3(-50.0, 1.54, 45.0), 1.40, 0.14, 16, false)

	# 5. Brass Ley-Line Gnomon (`x = -62.0, z = +36.0`), Starfish Carbide Bit Vault (`x = -66.0, z = +54.0`),
	#    Seismograph Desk (`x = -38.0, z = +36.0`), and Chief Diviner's Burst 315 g Specimen Box (`x = -42.0, z = +56.0`)!
	k.call("cyl", "qc.basalt",  Vector3(-62.0, 0.95, 36.0), 0.85, 1.10, 14, true)
	k.call("cyl", "qc.brass",   Vector3(-62.0, 1.95, 36.0), 0.06, 0.95, 10, false)
	k.call("bx",  "qc.iron",    Vector3(-66.0, 1.65, 54.0), Vector3(2.20, 2.50, 1.80), true)
	k.call("cyl", "qc.carbide", Vector3(-66.0, 1.65, 53.05), 0.42, 0.48, 12, false)
	k.call("bx",  "qc.wood",    Vector3(-38.0, 0.88, 36.0), Vector3(2.40, 0.96, 1.10), true)
	k.call("cyl", "qc.brass",   Vector3(-38.0, 1.52, 36.0), 0.24, 0.42, 12, false)
	# Burst Brass Specimen Box (315 g)
	k.call("bx",  "qc.wood",    Vector3(-42.0, 0.88, 56.0), Vector3(2.20, 0.96, 1.20), true)
	k.call("bx",  "qc.brass",   Vector3(-42.3, 1.44, 56.0), Vector3(0.42, 0.22, 0.34), false)
	k.call("cyl", "qc.brass",   Vector3(-41.5, 1.42, 56.0), 0.20, 0.16, 10, false)

	z.call("lamp", Vector3(-50.0, 13.8, 45.0), Color(0.76, 0.88, 0.96), 2.6, 22.0, false)
	z.call("lamp", Vector3(-63.0,  3.2, 46.0), Color(1.00, 0.68, 0.26), 1.6, 16.0, false)
	z.call("lamp", Vector3(-39.0,  3.2, 46.0), Color(1.00, 0.68, 0.26), 1.6, 16.0, false)
	z.call("u", "strata_table", Vector3(-50.0, 1.4, 41.8), "Examine Sub-Salt Strata Relief-Map Table (Bore #47)", func() -> void:
		host.call("note", "strata_table")
	)
	z.call("u", "ley_gnomon", Vector3(-62.0, 1.4, 36.0), "Read the Brass Ley-Line Gnomon", func() -> void:
		host.call("note", "ley_gnomon")
	)
	z.call("u", "starfish_vault", Vector3(-64.8, 1.5, 54.0), "Inspect Starfish 5-Cone Carbide Drill-Bit Vault (Ruling #70)", func() -> void:
		host.call("note", "starfish_vault")
	)
	z.call("u", "seismograph_desk", Vector3(-38.0, 1.3, 36.0), "Advance Smoked-Paper Seismograph Drum", func() -> void:
		host.call("note", "seismograph_desk")
	)
	z.call("u", "burst_box_315", Vector3(-42.0, 1.4, 54.9), "Inspect Burst Brass Specimen Box (315 g, Empty!)", func() -> void:
		host.call("action_inspect_burst_box")
	)


static func build_deep_rig(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# `-3.8 m` Sub-Surface Blowout Cellar & Core-Shed (`x:[-76..-24], z:[+68..+100], h = 3.6 m`)
	k.call("bx", "qc.concrete", Vector3(-50.0, -4.10, 84.0), Vector3(53.0, 0.60, 34.0), true)
	k.call("bx", "qc.concrete", Vector3(-50.0,  0.10, 84.0), Vector3(53.0, 0.60, 33.0), true)
	k.call("wall", "qc.basalt", Vector3(-76.0, -3.8, 68.0), Vector3(-76.0, -3.8, 100.0), 3.6, 0.70, [])
	k.call("wall", "qc.basalt", Vector3(-24.0, -3.8, 68.0), Vector3(-24.0, -3.8, 100.0), 3.6, 0.70, [])
	k.call("wall", "qc.basalt", Vector3(-76.0, -3.8, 100.0), Vector3(-24.0, -3.8, 100.0), 3.6, 0.70, [])
	k.call("wall", "qc.basalt", Vector3(-76.0, -3.8, 68.0), Vector3(-32.5, -3.8, 68.0), 3.6, 0.70, [])

	# Sub-Surface Starfish Rotary Kelly Pipe & Crimson Blowout Preventer Handwheel (`x = -50.0, z = +84.0`) [E]
	k.call("cyl", "qc.iron",    Vector3(-50.0, -2.0, 84.0), 1.35, 3.60, 16, true)
	k.call("cyl", "qc.carbide", Vector3(-50.0, -0.5, 84.0), 0.42, 0.90, 12, false)
	k.call("cyl", "qc.fireclay",Vector3(-48.3, -2.4, 84.0), 0.68, 0.16, 16, false)

	# Numbered Drill Core Racks #1..#47 (`x = -64.0, z = +84.0`) showing living emerald-white grout!
	for ri in 3:
		var rx := -66.0 + float(ri) * 3.8
		k.call("bx", "qc.iron", Vector3(rx, -2.85, 86.0), Vector3(1.20, 1.90, 8.40), true)
		k.call("cyl", "qc.basalt", Vector3(rx, -2.10, 84.5), 0.20, 2.20, 10, false)
	k.call("cyl", "qc.glow.grout", Vector3(-58.4, -2.02, 88.2), 0.26, 0.72, 12, false)

	z.call("lamp", Vector3(-48.0, -1.0, 82.0), Color(1.00, 0.62, 0.20), 1.9, 16.0, false)
	z.call("lamp", Vector3(-60.0, -1.2, 88.0), Color(0.35, 0.90, 0.68), 1.5, 13.0, false)
	z.call("u", "bop_wheel", Vector3(-47.6, -2.4, 84.0), "Clamp Sub-Surface Blowout Preventer Handwheel", func() -> void:
		host.call("action_clamp_bop")
	)
	z.call("u", "core_rack_47", Vector3(-57.4, -2.4, 88.2), "Inspect Drill Core Slot #47 (311 -> 312 g Living Grout)", func() -> void:
		host.call("note", "core_rack_47")
	)
