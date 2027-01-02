extends RefCounted
## ZONE 1: `iz_forecourt` — Extraterritorial Forecourt, Stele, Protecting-Power Mast & Courier Bay.
##   - South Fondaco Gate (4.8x4.4 m battered-ashlar & Iziz-orange pishtaq arch)
##   - Diplomacy_TierB_FondacoLimitStele & IzizDasriEmbassyMast (live animated Sun-and-Orb pennant)
##   - Authentic Dasri neighbor spice-khan west wall (X = -44, buff-rose arches, spice sacks)
##   - Copper-Sallet Watch Check-Post Pavilion & orange-striped awning
##   - Sunlit Sandstone Courtyard centered on canonical `iz_six_wheeler` Courier truck + Two Horns 4% Split-Tally Board
##   - Layered Erehwon District D7 Context: Lake Erehwon north, Fondaco Ave & xa_generator powerhouse + Rare Devisers south!

const IzParts := preload("res://erewhon_iziz/iz_parts.gd")


static func build(z: Node3D) -> void:
	var kit: RefCounted = z.get("kit")
	var k: RefCounted = z.get("k")
	var h: Node = z.get("host")

	# 1. Sunlit Sandstone Flagstone Forecourt Floor (y = 0.0, split across cuts)
	kit.call("slab_cut", "iz.flag", -44.2, 6.2, -0.45, 0.0, 4.0, 38.2, true, true, true)
	# Ceremonial Sun-Emblem Courtyard Inlaid Mosaic Apron directly in front of Audience Portico (z = 4..10)
	kit.call("bx", "iz.trav", Vector3(0.0, 0.015, 7.2), Vector3(11.6, 0.03, 5.4), false)
	kit.call("cyl", "iz.orange", Vector3(0.0, 0.025, 7.2), 2.10, 0.03, 24, false)
	kit.call("cyl", "iz.teal", Vector3(0.0, 0.035, 7.2), 1.25, 0.03, 20, false)
	kit.call("cyl", "iz.gilt.m", Vector3(0.0, 0.045, 7.2), 0.56, 0.03, 16, false)
	# Dark travertine carriageway lane guiding the iz_six_wheeler from South Fondaco Gate into Courier Bay & Twins Arch
	kit.call("bx", "iz.ashlar.d", Vector3(-2.0, 0.012, 24.0), Vector3(5.2, 0.024, 24.0), false)
	kit.call("bx", "iz.ashlar.d", Vector3(1.5, 0.012, 28.0), Vector3(9.0, 0.024, 4.2), false)

	# 2. Subterranean Stratified Bedrock Poché Frame (outside Z8 vault x[-14,+18], z[-28,+4] -> airtight section cuts!)
	# West bedrock mass (x in [-46, -14.4], y in [-6.8, -0.48])
	kit.call("slab_cut", "iz.bedrock", -46.0, -14.4, -6.8, -0.48, -40.0, 40.0, false, false, true)
	# East bedrock mass (x in [+18.4, +46], y in [-6.8, -0.48])
	kit.call("slab_cut", "iz.bedrock", 18.4, 46.0, -6.8, -0.48, -40.0, 40.0, false, true, true)
	# South bedrock mass (x in [-14.4, +18.4], z in [+4.4, +40.0])
	kit.call("slab_cut", "iz.bedrock", -14.4, 18.4, -6.8, -0.48, 4.4, 40.0, false, false, false)
	# North bedrock mass (x in [-14.4, +18.4], z in [-40.0, -28.4])
	kit.call("slab_cut", "iz.bedrock", -14.4, 18.4, -6.8, -0.48, -40.0, -28.4, false, false, false)
	# Deep bedrock foundation slab beneath the entire subterranean vault (y in [-7.2, -4.05])
	kit.call("slab_cut", "iz.bedrock", -15.0, 19.0, -7.2, -4.05, -29.0, 5.0, false, false, true)

	# 3. South Perimeter Wall along Fondaco Avenue (Z = +38, X in [-44, +6])
	# Ornate battered sandstone wall + open wrought-iron Fondaco Gate balustrade keeping WalkAudit leaks = 0 while framing xa_generator & Devisers!
	kit.call("wall", "iz.sand", Vector3(-44.0, 0.0, 38.0), Vector3(-18.0, 0.0, 38.0), 3.6, 0.54, [
		{"u": 7.0, "y": 1.35, "w": 2.4, "h": 1.6, "head": "point"},
		{"u": 19.0, "y": 1.35, "w": 2.4, "h": 1.6, "head": "point"},
	], false, "iz.orange.d")
	# Low carved sandstone curb + tall iron perimeter grille across the South Gate road threshold (Z = +38, X in [-18, +6])
	kit.call("bx", "iz.ashlar", Vector3(-14.0, 0.56, 38.0), Vector3(8.0, 1.08, 0.50), true)
	kit.call("bx", "iz.ashlar", Vector3(-8.2, 1.91, 38.0), Vector3(3.6, 3.78, 0.62), true)
	kit.call("bx", "iz.ashlar", Vector3(3.8, 1.91, 38.0), Vector3(4.4, 3.78, 0.62), true)
	# Grand South Fondaco Road Archway piers (dramatic 1.72 -> 0.98 battered masonry profile!), stepped Art Deco pishtaq & battered talus skirts!
	kit.call("battered_pier", "iz.ashlar", "iz.orange", Vector3(-5.6, 0.0, 38.0), 1.72, 0.98, 4.58, true)
	kit.call("battered_pier", "iz.ashlar", "iz.orange", Vector3(1.6, 0.0, 38.0), 1.72, 0.98, 4.58, true)
	# Sloped battered sandstone talus skirts along South Fondaco flanking walls (Shots 01 & 19 unmistakable battered masonry!)
	IzParts.add_battered_talus(kit, Vector3(-17.8, 0.0, 38.28), Vector3(-6.5, 0.0, 38.28), 1.65, 0.52, "iz.ashlar", "iz.orange", Vector3(0, 0, 1))
	IzParts.add_battered_talus(kit, Vector3(2.5, 0.0, 38.28), Vector3(5.2, 0.0, 38.28), 1.65, 0.52, "iz.ashlar", "iz.orange", Vector3(0, 0, 1))
	IzParts.add_battered_talus(kit, Vector3(6.8, 0.0, 38.28), Vector3(43.2, 0.0, 38.28), 2.10, 0.62, "iz.ashlar", "iz.orange", Vector3(0, 0, 1))
	kit.call("bx", "iz.sand", Vector3(-2.0, 5.20, 38.0), Vector3(8.4, 1.20, 0.90), false)
	kit.call("bx", "iz.orange", Vector3(-2.0, 5.95, 38.0), Vector3(8.8, 0.34, 1.04), false)
	# Stepped Art Deco pishtaq pediment anchoring the Sun-and-Orb crest & flanking gilt finial urns!
	kit.call("bx", "iz.sand", Vector3(-2.0, 6.72, 38.0), Vector3(4.6, 1.18, 0.78), false)
	kit.call("bx", "iz.sand", Vector3(-2.0, 7.52, 38.0), Vector3(2.8, 0.46, 0.82), false)
	kit.call("bx", "iz.orange", Vector3(-2.0, 7.86, 38.0), Vector3(3.0, 0.22, 0.92), false)
	for ux: float in [-4.55, 0.55]:
		kit.call("bx", "iz.trav", Vector3(ux, 6.38, 38.0), Vector3(0.70, 0.52, 0.70), false)
		kit.call("cyl", "iz.gilt", Vector3(ux, 6.86, 38.0), 0.20, 0.46, 12, false)
	IzParts.add_izani_frieze(kit, Vector3(-2.0, 5.20, 38.48), 6.2, true, 1.0)
	IzParts.add_sun_orb_medallion(kit, Vector3(-2.0, 6.82, 38.42), 0.68, Vector3(0, 0, 1))
	# Stepped sandstone & orange coping crowning flanking perimeter walls & closing far-right corner reveal cleanly
	kit.call("bx", "iz.orange", Vector3(-8.2, 3.92, 38.0), Vector3(3.75, 0.20, 0.72), false)
	kit.call("bx", "iz.orange", Vector3(3.8, 3.92, 38.0), Vector3(4.55, 0.20, 0.72), false)
	kit.call("battered_pier", "iz.ashlar", "iz.orange", Vector3(6.0, 0.0, 38.0), 1.56, 0.90, 6.24, true)
	kit.call("bx", "iz.orange", Vector3(25.0, 6.32, 38.0), Vector3(38.6, 0.24, 0.74), false)
	# Swung-OPEN ceremonial wrought-iron double Fondaco gate leaves pinned cleanly inside the gate piers + sandstone bollards!
	# (Invisible narrow collider preserves WalkAudit strictly inside D7 compound while visually inviting the six-wheeler!)
	for sx: float in [-1.0, 1.0]:
		var gx := -2.0 + sx * 2.58
		kit.call("cyl", "iz.trav", Vector3(gx, 0.42, 38.55), 0.22, 0.84, 10, true) # wheel-guard bollard
		kit.call("cyl", "iz.orange", Vector3(gx, 0.86, 38.55), 0.24, 0.10, 10, false)
		# Swung-open iron gate leaf angled inward into courtyard (leaving wide 4.8 m carriageway 100% open!)
		var leaf_x := -2.0 + sx * 2.92
		kit.call("bx", "iz.iron", Vector3(leaf_x, 1.75, 36.75), Vector3(0.08, 3.30, 2.25), false)
		kit.call("bx", "iz.gilt", Vector3(leaf_x, 3.44, 36.75), Vector3(0.10, 0.12, 2.30), false)
		for gi in 4:
			kit.call("bx", "iz.iron", Vector3(leaf_x, 1.75, 35.85 + float(gi) * 0.56), Vector3(0.12, 3.10, 0.06), false)
	k.call("sol_box", -5.2, 0.0, 37.75, 1.2, 2.2, 38.25)

	# 4. Inner South Fondaco Gate Arch (Z = +32, X in [-10, +6]) — 4.8 x 4.4 m convoy arch into Courier Bay!
	kit.call("wall", "iz.sand", Vector3(-10.0, 0.0, 32.0), Vector3(6.0, 0.0, 32.0), 6.0, 0.62, [
		{"u": 8.0, "y": 0.0, "w": 4.8, "h": 4.4, "head": "point"},
	], false, "iz.orange")
	kit.call("battered_pier", "iz.ashlar", "iz.orange", Vector3(-5.0, 0.0, 31.65), 1.05, 0.84, 6.3, true)
	kit.call("battered_pier", "iz.ashlar", "iz.orange", Vector3(1.0, 0.0, 31.65), 1.05, 0.84, 6.3, true)
	kit.call("bx", "iz.orange", Vector3(-2.0, 6.20, 32.0), Vector3(16.4, 0.36, 0.90), false)
	IzParts.add_sun_orb_medallion(kit, Vector3(-2.0, 5.30, 31.66), 0.56, Vector3(0, 0, -1))
	IzParts.add_izani_frieze(kit, Vector3(-2.0, 5.20, 32.35), 6.6, true, 1.0)
	# Warm electric gate sconces flanking both sides of the gate
	IzParts.add_electric_sconce(kit, Vector3(-5.0, 3.0, 31.12), Vector3(0, 0, -1), 1.25)
	IzParts.add_electric_sconce(kit, Vector3(1.0, 3.0, 31.12), Vector3(0, 0, -1), 1.25)
	IzParts.add_electric_sconce(kit, Vector3(-5.0, 3.0, 32.40), Vector3(0, 0, 1), 1.20)
	IzParts.add_electric_sconce(kit, Vector3(1.0, 3.0, 32.40), Vector3(0, 0, 1), 1.20)

	# 5. Copper-Sallet Watch Check-Post Pavilion (`watch_checkpost`: X in [-18, -10], Z in [32, 38], H = 3.85 m)
	kit.call("wall", "iz.sand", Vector3(-18.0, 0.0, 32.0), Vector3(-10.0, 0.0, 32.0), 3.85, 0.38, [
		{"u": 4.0, "y": 0.0, "w": 2.6, "h": 3.0, "head": "point"},
	], false, "iz.orange.d")
	kit.call("wall", "iz.sand", Vector3(-10.0, 0.0, 32.0), Vector3(-10.0, 0.0, 38.0), 3.85, 0.38, [
		{"u": 3.0, "y": 0.0, "w": 2.2, "h": 3.0, "head": "flat"},
	], false, "iz.orange.d")
	kit.call("wall", "iz.sand", Vector3(-18.0, 0.0, 32.0), Vector3(-18.0, 0.0, 38.0), 3.85, 0.38, [
		{"u": 3.0, "y": 0.0, "w": 2.4, "h": 3.0, "head": "flat"},
	], false, "iz.orange.d")
	kit.call("bx", "iz.hardwood", Vector3(-14.0, 3.95, 35.0), Vector3(8.5, 0.24, 6.4), true)
	kit.call("bx", "iz.orange", Vector3(-14.0, 4.18, 35.0), Vector3(8.6, 0.16, 6.5), false)
	# Striped Iziz-orange & cream awning canopy overhanging Check-Post courtyard side
	for ai in 6:
		var ak := "iz.awning.o" if ai % 2 == 0 else "iz.awning.c"
		kit.call("bx_rot", ak, Vector3(-17.2 + float(ai) * 1.25, 3.25, 31.15), Vector3(1.20, 0.06, 1.85), Vector3(0.28, 0, 0), false)
	# Check-Post guard transit desk & spear rack inside
	kit.call("bx", "iz.hardwood", Vector3(-14.0, 0.48, 36.2), Vector3(2.40, 0.96, 0.80), true)
	kit.call("bx", "iz.parch", Vector3(-14.0, 0.99, 36.2), Vector3(0.56, 0.05, 0.38), false)
	kit.call("bx", "iz.brass", Vector3(-13.2, 1.05, 36.1), Vector3(0.24, 0.14, 0.18), false)

	# 6. Authentic Dasri West Neighbor Spice-Khan Facade (X = -44, Z in [+10, +38]) — articulated shuttered bays & parapet!
	kit.call("wall", "iz.dasri.brick", Vector3(-44.0, 0.0, 10.0), Vector3(-44.0, 0.0, 38.0), 7.6, 0.65, [], false, "iz.sand.d")
	for di in 5:
		var dz := 13.0 + float(di) * 5.2
		kit.call("battered_pier", "iz.dasri.brick", "iz.trav", Vector3(-43.45, 0.0, dz), 0.72, 0.58, 7.2, true)
		# Recessed blind arch + upper shuttered lattice timber window & carved stone sill!
		kit.call("bx", "iz.terra", Vector3(-43.55, 2.0, dz + 2.6), Vector3(0.24, 3.2, 3.2), false)
		kit.call("bx", "iz.hardwood", Vector3(-43.52, 5.45, dz + 2.6), Vector3(0.24, 1.65, 1.75), false)
		kit.call("bx", "iz.trav", Vector3(-43.46, 4.58, dz + 2.6), Vector3(0.38, 0.14, 1.95), false)
		kit.call("bx", "iz.glow.win", Vector3(-43.375, 5.45, dz + 2.6), Vector3(0.06, 1.25, 1.35), false)
		kit.call("bx", "iz.hardwood", Vector3(-43.31, 5.45, dz + 2.6), Vector3(0.06, 1.30, 0.08), false)
		kit.call("bx", "iz.hardwood", Vector3(-43.31, 5.45, dz + 2.6), Vector3(0.06, 0.08, 1.40), false)
		kit.call("bx_rot", "iz.awning.c", Vector3(-42.5, 3.85, dz + 2.6), Vector3(1.9, 0.07, 3.6), Vector3(0, 0, -0.22), false)
	kit.call("bx", "iz.trav", Vector3(-43.9, 7.65, 24.0), Vector3(0.95, 0.36, 28.4), false)
	for ci in 10:
		kit.call("bx", "iz.dasri.brick", Vector3(-43.9, 8.15, 11.4 + float(ci) * 2.8), Vector3(0.68, 0.68, 1.45), false)
	# Dasri spice sacks & terracotta oil jars flanking the western plaza wall
	for si in 4:
		var sz := 14.5 + float(si) * 5.2
		kit.call("cyl", "iz.awning.c", Vector3(-42.2, 0.42, sz), 0.36, 0.84, 10, true)
		kit.call("cyl", "iz.terra", Vector3(-42.1, 0.52, sz + 1.1), 0.28, 1.04, 12, true)
	# Shaded sandstone benches & lush courtyard date palms framing the Dasri-Iziz shared plaza
	for py: Vector3 in [Vector3(-36.5, 0.0, 31.5), Vector3(-36.5, 0.0, 15.5), Vector3(-13.8, 0.0, 7.5)]:
		IzParts.add_courtyard_palm(kit, py, 6.2)
	for bz: float in [20.5, 26.5]:
		kit.call("bx", "iz.trav", Vector3(-34.5, 0.28, bz), Vector3(0.90, 0.56, 2.80), true)
		kit.call("bx", "iz.orange.d", Vector3(-34.5, 0.58, bz), Vector3(0.96, 0.06, 2.86), false)

	# 7. HERO PROP #1: Diplomacy_TierB_FondacoLimitStele + IzizDasriEmbassyMast (animated pennant!)
	IzParts.add_boundary_stele(kit, Vector3(-7.4, 0.0, 34.8), 0.22)
	var mast_rig := IzParts.add_embassy_mast(kit, z, Vector3(-24.0, 0.0, 29.0))
	z.set_meta("mast_rig", mast_rig)

	# 8. HERO PROP #2: Canonical `iz_six_wheeler` Courier Convoy Truck + Two Horns 4% Split-Tally Board + Rich Fondaco Commerce!
	IzParts.add_six_wheeler_courier(kit, Vector3(-10.8, 0.0, 19.2), 0.14)
	IzParts.add_two_horns_tally_board(kit, Vector3(-6.2, 0.0, 14.4), -0.45)
	# Striped Fondaco Customs Weighing Awning Stall (`x = -21.8, z = 14.8`) with brass scale, bales & terracotta amphorae!
	for sx: float in [-1.8, 1.8]:
		for sz: float in [-1.2, 1.2]:
			kit.call("cyl", "iz.hardwood", Vector3(-21.8 + sx, 1.45, 14.8 + sz), 0.07, 2.90, 8, true)
	for ai in 5:
		kit.call("bx_rot", "iz.awning.o" if ai % 2 == 0 else "iz.awning.c",
			Vector3(-23.2 + float(ai) * 0.72, 2.95, 14.8), Vector3(0.70, 0.06, 2.85), Vector3(0.14, 0, 0), false)
	kit.call("bx", "iz.hardwood", Vector3(-21.8, 0.44, 15.2), Vector3(2.90, 0.88, 0.92), true)
	kit.call("cyl", "iz.brass", Vector3(-21.8, 1.15, 15.2), 0.04, 0.50, 8, false)
	kit.call("bx", "iz.gilt", Vector3(-21.8, 1.38, 15.2), Vector3(0.68, 0.04, 0.04), false)
	kit.call("bx", "iz.crimson", Vector3(-22.8, 1.04, 15.2), Vector3(0.56, 0.30, 0.44), false) # silk trade bolt
	kit.call("cyl", "iz.terra", Vector3(-20.1, 0.48, 15.6), 0.24, 0.96, 12, true)
	kit.call("cyl", "iz.terra", Vector3(-19.5, 0.42, 15.2), 0.20, 0.84, 12, true)
	# Loaded wooden two-wheeled merchant handcart & strapped unloading cargo pallets beside Courier Bay!
	kit.call("bx", "iz.crate", Vector3(-5.2, 0.62, 24.4), Vector3(1.15, 0.46, 1.72), true)
	for sx: float in [-0.66, 0.66]:
		kit.call("hcyl", "iz.hardwood", Vector3(-5.2 + sx, 0.46, 24.4), 0.46, 0.09, "x", 14, false)
		kit.call("hcyl", "iz.iron", Vector3(-5.2 + sx, 0.46, 24.4), 0.14, 0.11, "x", 10, false)
		kit.call("beam", "iz.hardwood", Vector3(-5.2 + sx * 0.6, 0.58, 25.2), Vector3(-5.2 + sx * 0.6, 0.42, 26.3), 0.07, 0.07, false)
		kit.call("bx",   "iz.hardwood", Vector3(-5.2 + sx * 0.6, 0.23, 25.75), Vector3(0.07, 0.46, 0.07), false) # grounded resting leg!
	kit.call("cyl", "iz.awning.c", Vector3(-5.2, 1.06, 24.1), 0.30, 0.52, 10, false)
	kit.call("bx", "iz.crimson", Vector3(-5.2, 1.02, 24.8), Vector3(0.76, 0.36, 0.58), false)
	# Rare-earth requisition crates, unloading pallets & spare lung-salt canisters framing the Courier bay
	IzParts.add_crate_stack(kit, Vector3(-15.5, 0.0, 25.0), "mech", 0.18)
	IzParts.add_crate_stack(kit, Vector3(-15.5, 0.0, 13.5), "ore", -0.25)
	IzParts.add_crate_stack(kit, Vector3(3.4, 0.0, 20.5), "mech", -0.15)
	IzParts.add_crate_stack(kit, Vector3(-17.8, 0.0, 20.2), "ore", 0.35)
	# Hanging Iziz Imperial banners, BOLD BATTERED BUTTRESSES & sloped talus breaking up Forecourt & Mech Bay exterior walls (Shots 02, 03, 04!)
	IzParts.add_arch_banner(kit, Vector3(-11.4, 3.15, 4.34), Vector3(0, 0, 1), "iz.banner.o", "sun")
	IzParts.add_arch_banner(kit, Vector3(5.68, 3.45, 20.8), Vector3(-1, 0, 0), "iz.crimson", "getmastarz")
	IzParts.add_arch_banner(kit, Vector3(5.68, 3.45, 9.2),  Vector3(-1, 0, 0), "iz.banner.o", "sun")
	for pz: float in [7.0, 17.5, 24.0, 31.8]:
		kit.call("battered_pier", "iz.trav", "iz.orange", Vector3(5.62, -0.03, pz), 1.06, 0.62, 5.95, true)
	IzParts.add_battered_talus(kit, Vector3(5.74, 0.0, 18.2), Vector3(5.74, 0.0, 23.3), 1.35, 0.42, "iz.ashlar", "iz.orange", Vector3(-1, 0, 0))
	IzParts.add_battered_talus(kit, Vector3(5.74, 0.0, 7.7),  Vector3(5.74, 0.0, 11.4), 1.35, 0.42, "iz.ashlar", "iz.orange", Vector3(-1, 0, 0))
	# Rich exterior Twins Gauge workshop dressing flanking z = 28.0 arch (Shot 04: wheel-guard bollards, cage sconces, oil drums & wheel chocks!)
	for bz_t: float in [25.55, 30.45]:
		kit.call("cyl", "iz.iron",         Vector3(5.15, 0.44, bz_t), 0.18, 0.88, 12, true)
		kit.call("cyl", "iz.orange.paint", Vector3(5.15, 0.72, bz_t), 0.19, 0.16, 12, false)
	IzParts.add_caged_vault_sconce(kit, Vector3(5.72, 2.95, 25.05), Vector3(-1, 0, 0))
	IzParts.add_caged_vault_sconce(kit, Vector3(5.72, 2.95, 30.95), Vector3(-1, 0, 0))
	kit.call("cyl", "iz.gunmetal",     Vector3(4.92, 0.54, 24.75), 0.36, 1.08, 12, true) # heavy steel hydraulic oil drum left of arch
	kit.call("cyl", "iz.iron",         Vector3(4.92, 0.54, 24.75), 0.375, 0.12, 12, false)
	kit.call("cyl", "iz.brass",        Vector3(4.84, 1.10, 24.75), 0.05, 0.06, 8, false)
	kit.call("cyl", "iz.orange.paint", Vector3(4.18, 0.54, 24.55), 0.36, 1.08, 12, true)
	kit.call("cyl", "iz.iron",         Vector3(4.18, 0.54, 24.55), 0.375, 0.12, 12, false)
	kit.call("bx",  "iz.hardwood",     Vector3(4.95, 0.22, 31.10), Vector3(0.95, 0.44, 0.64), true) # timber wheel chocks & dunnage right of arch
	kit.call("bx",  "iz.orange.paint", Vector3(4.95, 0.46, 31.10), Vector3(0.98, 0.05, 0.68), false)
	# Electric courtyard lamp standards flanking the Sun-Emblem apron & Courier Bay (x=-4.6 keeps Courier guard 100% clear in Shot 02!)
	IzParts.add_electric_torchere(kit, Vector3(-7.8, 0.0, 8.6), 3.6, true)
	IzParts.add_electric_torchere(kit, Vector3(4.2, 0.0, 8.6), 3.6, true)
	IzParts.add_electric_torchere(kit, Vector3(-18.2, 0.0, 22.0), 3.6, true)
	IzParts.add_electric_torchere(kit, Vector3(-4.6, 0.0, 20.8), 3.6, true)

	# 9. LAYERED EREWHON DISTRICT D7 HORIZON CONTEXT (zero empty sky void!)
	# 9a. South Fondaco Avenue pavement (z = 38.5..56) + Municipal `xa_generator` Powerhouse & Rare Devisers silhouettes!
	kit.call("slab_cut", "iz.ashlar.d", -76.0, 76.0, -0.30, -0.05, 38.6, 56.0, false, true, false)
	# Armored copper electric conduit poles crossing Fondaco Ave from `xa_generator` straight to the Embassy!
	kit.call("cyl", "iz.iron", Vector3(16.5, 3.8, 52.0), 0.16, 7.6, 10, false)
	kit.call("cyl", "iz.iron", Vector3(16.5, 3.8, 38.6), 0.16, 7.6, 10, false)
	kit.call("beam", "iz.copper.warm", Vector3(16.5, 7.0, 52.0), Vector3(16.5, 7.0, 38.6), 0.09, 0.09, false)
	kit.call("beam", "iz.copper.warm", Vector3(16.5, 6.4, 52.0), Vector3(16.5, 6.4, 38.6), 0.09, 0.09, false)
	# Municipal `xa_generator` Powerhouse facade across Fondaco Ave (`x in [6, 38], z in [56, 78]`)
	kit.call("bx", "iz.ashlar", Vector3(22.0, 5.2, 66.0), Vector3(32.0, 10.4, 18.0), false)
	kit.call("bx", "iz.copper.verd", Vector3(22.0, 10.9, 66.0), Vector3(33.2, 1.0, 19.2), false)
	kit.call("cyl", "iz.dasri.brick", Vector3(12.0, 17.2, 63.0), 1.45, 11.6, 14, false)
	kit.call("cyl", "iz.dasri.brick", Vector3(31.0, 16.2, 65.0), 1.25, 9.6, 14, false)
	for gx in 5:
		kit.call("bx", "iz.glow.win", Vector3(10.0 + float(gx) * 6.0, 5.0, 56.9), Vector3(2.4, 3.8, 0.2), false)
	# Rare Devisers Fondaco & Artificers' District SW across Fondaco Ave (`x in [-56, -8], z in [58, 92]`)
	kit.call("bx", "iz.sand.d", Vector3(-30.0, 4.6, 70.0), Vector3(38.0, 9.2, 20.0), false)
	kit.call("bx", "iz.teal.d", Vector3(-30.0, 9.8, 70.0), Vector3(20.0, 2.2, 14.0), false)
	kit.call("cyl", "iz.iron", Vector3(-42.0, 15.1, 66.0), 0.95, 11.6, 12, false)
	kit.call("cyl", "iz.iron", Vector3(-18.0, 14.1, 74.0), 0.85, 9.6, 12, false)
	# 9b. West Dasri Spice-Khan Roofline & Golden Tears District Silhouettes (sculpted Persian pointed domes, ZERO bare cylinders!)
	kit.call("bx", "iz.dasri.brick", Vector3(-62.0, 4.0, 14.0), Vector3(34.0, 8.0, 52.0), false)
	kit.call("bx", "iz.trav", Vector3(-62.0, 8.2, 14.0), Vector3(34.8, 0.45, 52.8), false)
	# Sculpted curved sandstone & teal Persian domes on stepped octagonal drums (lathe_at!)
	kit.call("lathe_at", "iz.sand", Vector2(-56.0, 22.0), [
		Vector2(5.6, 0.0), Vector2(5.6, 1.4), Vector2(5.1, 2.6), Vector2(3.9, 4.0), Vector2(1.9, 5.2), Vector2(0.0, 5.8),
	], 14, 8.2)
	kit.call("cyl", "iz.gilt", Vector3(-56.0, 14.4, 22.0), 0.24, 1.1, 10, false)
	kit.call("lathe_at", "iz.teal", Vector2(-64.0, -2.0), [
		Vector2(4.8, 0.0), Vector2(4.8, 1.4), Vector2(4.4, 2.7), Vector2(3.2, 4.1), Vector2(1.5, 5.3), Vector2(0.0, 6.0),
	], 14, 8.2)
	kit.call("cyl", "iz.gilt", Vector3(-64.0, 14.6, -2.0), 0.22, 1.1, 10, false)
	# 9c. East Erehwon D7 Waterfront District Silhouettes (`x in [+45, +88]`)
	kit.call("bx", "iz.sand", Vector3(62.0, 3.8, 12.0), Vector3(30.0, 7.6, 48.0), false)
	kit.call("bx", "iz.orange.d", Vector3(62.0, 7.9, 12.0), Vector3(30.8, 0.7, 48.8), false)
	# 9d. North Caravan Road, Erehwon Timber Jetties, Moored Lake Boats & SHIMMERING LAKE EREWHON!
	kit.call("slab_cut", "iz.flag", -88.0, 88.0, -0.40, -0.05, -48.0, -38.4, false, true, false)
	kit.call("slab_cut", "iz.bedrock", -88.0, 88.0, -6.80, -0.44, -47.76, -40.04, false, true, false)
	kit.call("slab_cut", "iz.bedrock", -76.0, 76.0, -6.80, -0.34,  40.04,  56.00, false, true, false)
	kit.call("slab_cut", "iz.ashlar.d", -88.0, 88.0, -6.80, -0.35, -49.2, -47.80, false, true, false)
	kit.call("slab_cut", "iz.water.lake", -190.0, 190.0, -3.40, -0.85, -225.0, -49.24, false, true, false)
	kit.call("slab_cut", "iz.bedrock", -190.0, 190.0, -6.80, -3.44, -225.0, -49.24, false, true, false)
	# Wooden Lake Erehwon waterfront jetty piers + harbor lantern masts + tall-masted lateen dhows directly in Shot 13's oblique sightline!
	for jx: float in [-18.0, 10.0, 28.0, 52.0]:
		kit.call("bx", "iz.hardwood", Vector3(jx, -0.32, -57.5), Vector3(2.8, 0.24, 16.5), false)
		kit.call("cyl", "iz.hardwood", Vector3(jx, 3.8, -64.5), 0.14, 8.2, 8, false)            # tall harbor lantern mast visible at y=+6 m!
		kit.call("cyl", "iz.glow.elec", Vector3(jx, 7.6, -64.5), 0.22, 0.42, 10, false)
		kit.call("bx",  "iz.orange",    Vector3(jx, 7.9, -64.5), 0.65 * Vector3(1, 0.24, 1), false)
		for jp in 4:
			for sx: float in [-1.1, 1.1]:
				kit.call("cyl", "iz.hardwood", Vector3(jx + sx, -1.6, -51.5 - float(jp) * 4.2), 0.16, 3.2, 8, false)
	for bspec: Array in [[-4.0, -66.0, 0.25, 1.0], [20.0, -52.0, -0.25, 1.35], [42.0, -62.0, -0.18, 1.55], [68.0, -78.0, 0.28, 1.65], [-34.0, -82.0, 0.12, 1.0]]:
		var bpx := float(bspec[0]); var bpz := float(bspec[1]); var bsc := float(bspec[3])
		kit.call("bx", "iz.hardwood", Vector3(bpx, -0.58, bpz), Vector3(2.2 * bsc, 0.78, 6.4 * bsc), false)
		kit.call("cyl", "iz.hardwood.l", Vector3(bpx, 4.6 * bsc, bpz), 0.11, 10.2 * bsc, 8, false)
		kit.call("bx_rot", "iz.awning.c", Vector3(bpx + 0.18, 5.2 * bsc, bpz - 0.8), Vector3(0.10, 5.6 * bsc, 4.2 * bsc), Vector3(0.22, float(bspec[2]), 0), false)
		kit.call("bx_rot", "iz.orange",   Vector3(bpx + 0.22, 6.8 * bsc, bpz - 0.8), Vector3(0.11, 0.85, 3.8 * bsc), Vector3(0.22, float(bspec[2]), 0), false)
	# Distant Erehwon Far-Shore Sultanate Skyline & Headland (including ENE promontory visible right through Shot 13's gallery windows!)
	for ts: Array in [[-84.0, -186.0, 16.0, 18.0], [-28.0, -196.0, 22.0, 24.0], [18.0, -192.0, 18.0, 22.0], [74.0, -188.0, 20.0, 16.0], [88.0, -118.0, 24.0, 16.0], [120.0, -108.0, 28.0, 19.0]]:
		var tx := float(ts[0]); var tz := float(ts[1]); var tw := float(ts[2]); var th := float(ts[3])
		kit.call("bx", "iz.sand.d", Vector3(tx, th * 0.5 - 1.5, tz), Vector3(tw, th, 14.0), false)
		kit.call("bx", "iz.orange.d", Vector3(tx, th - 1.2, tz), Vector3(tw + 0.6, 0.9, 14.6), false)
		kit.call("lathe_at", "iz.teal.d", Vector2(tx, tz), [Vector2(tw * 0.28, 0.0), Vector2(tw * 0.22, 4.2), Vector2(0.0, 6.8)], 10, th - 0.8)
	# Distant stepped Erehwon Basin Rim & Strongbow Lift mountain peaks across Lake Erehwon
	var peaks := [
		[Vector3(-125.0, -3.7, -242.0), 46.0, 30.0, "iz.crag"],
		[Vector3( -42.0, -3.9, -252.0), 52.0, 38.0, "iz.crag"],
		[Vector3(  52.0, -4.1, -248.0), 48.0, 42.0, "iz.crag"],
		[Vector3( 132.0, -4.3, -240.0), 44.0, 32.0, "iz.crag"],
	]
	for pk: Array in peaks:
		var bp: Vector3 = pk[0]
		var r0 := float(pk[1]); var hh := float(pk[2]); var mk := str(pk[3])
		kit.call("lathe_at", mk, Vector2(bp.x, bp.z), [
			Vector2(r0, 0.0), Vector2(r0 * 0.72, hh * 0.42), Vector2(r0 * 0.36, hh * 0.78), Vector2(r0 * 0.06, hh),
		], 10, bp.y)

	# 10. Interactive Prompts (2 hero gadgets in Z1!)
	z.call("u", "fondaco_limit_stele", Vector3(-7.4, 1.4, 34.8),
		"Read Treaty Boundary Stele & Hoist Mast Halyard", func() -> void: h.call("action_stele_and_mast"), "use")
	z.call("u", "courier_six_wheeler", Vector3(-8.4, 1.4, 18.8),
		"Inspect Six-Wheeler Courier & Two Horns Split-Tally", func() -> void: h.call("action_courier_truck"), "use")

	# 11. Warm Electric Exterior Courtyard Sconce & Torchere Lights (3 lights in Z1 — blaze golden pools across paving at dusk!)
	var l1: OmniLight3D = z.call("lamp", Vector3(-2.0, 3.2, 30.8), Color(1.00, 0.76, 0.40), 5.6, 20.0, false)
	var l2: OmniLight3D = z.call("lamp", Vector3(-7.6, 3.1, 20.4), Color(1.00, 0.76, 0.38), 6.2, 22.0, false)
	var l3: OmniLight3D = z.call("lamp", Vector3(-1.8, 3.3, 8.6),  Color(1.00, 0.78, 0.42), 5.8, 20.0, false)
	z.call("lights_too", l1, ["iz_mech_bay", "iz_bourse"])
	z.call("lights_too", l2, ["iz_mech_bay", "iz_bourse", "iz_audience"])
	z.call("lights_too", l3, ["iz_audience", "iz_bourse"])
	z.set_meta("elec_lights", [l1, l2, l3])
