extends RefCounted
## ZONE 2: `iz_mech_bay` — Mech-Parts Crane Yard & `iz_catulus` Survey Drone Workshop.
##   - Twins Pass 3.50 x 3.20 m Choke-Gauge painted vivid Iziz Orange right onto the shipping arch!
##   - Articulated hound-sized `iz_catulus` Survey Drone on hydraulic `iziz_mech_cradle` (STRICTLY NO 13 m siege mechs!)
##   - Slotted steel actuator racks, iron bars, gunpowder barrels & Forgemaster's Caliper Bench (clockwork curio)
##   - Heavy timber-and-iron clerestory roof trusses & overhead steel traveling hoist beam!

const IzParts := preload("res://erewhon_iziz/iz_parts.gd")


static func build(z: Node3D) -> void:
	var kit: RefCounted = z.get("kit")
	var h: Node = z.get("host")

	# 1. Heavy Industrial Flagstone & Concrete Workshop Floor (y = 0.0, split across CUT_X = +32.0!)
	kit.call("slab_cut", "iz.slate", 6.0, 44.2, -0.45, 0.0, 4.0, 38.2, true, true, false)

	# 2. Outer Perimeter Walls (South Z = +38, East X = +44) & North Wall to Watch Barracks (Z = +4)
	kit.call("wall", "iz.ashlar", Vector3(6.0, 0.0, 38.0), Vector3(44.0, 0.0, 38.0), 6.2, 0.54, [
		{"u": 10.0, "y": 3.4, "w": 3.2, "h": 1.6, "head": "flat"},
		{"u": 22.0, "y": 3.4, "w": 3.2, "h": 1.6, "head": "flat"},
		{"u": 32.0, "y": 3.4, "w": 3.2, "h": 1.6, "head": "flat"},
	], false, "iz.orange.d")
	for cx: float in [16.0, 28.0, 38.0]:
		IzParts.add_window_tracery(kit, Vector3(cx, 4.2, 38.0), 3.1, 1.5, true, "iz.iron", "iz.glass.clear", 3, 2)
	kit.call("wall", "iz.ashlar", Vector3(44.0, 0.0, 4.0), Vector3(44.0, 0.0, 38.0), 6.2, 0.54, [
		{"u": 14.0, "y": 3.4, "w": 3.4, "h": 1.6, "head": "flat"},
		{"u": 25.0, "y": 3.4, "w": 3.4, "h": 1.6, "head": "flat"},
	], false, "iz.orange.d")
	for cz: float in [18.0, 29.0]:
		IzParts.add_window_tracery(kit, Vector3(44.0, 4.2, cz), 3.3, 1.5, false, "iz.iron", "iz.glass.clear", 3, 2)
	kit.call("wall", "iz.sand", Vector3(6.0, 0.0, 4.0), Vector3(44.0, 0.0, 4.0), 5.8, 0.44, [
		{"u": 26.0, "y": 0.0, "w": 2.4, "h": 3.0, "head": "point"},  # munitions_oil_store <-> watch_barracks (x=32)
	], false, "iz.orange.d")

	# 3. West Partition separating Mech Bay from Forecourt (X = +6, Z in [+4, +38]) with TWO Twins 3.5x3.2 m Shipping Arches!
	kit.call("wall", "iz.sand", Vector3(6.0, 0.0, 4.0), Vector3(6.0, 0.0, 38.0), 6.0, 0.48, [
		{"u": 10.0, "y": 0.0, "w": 3.96, "h": 3.48, "head": "flat"},  # outer masonry opening framing 3.50 x 3.20 m steel gauge (z=14)
		{"u": 24.0, "y": 0.0, "w": 3.96, "h": 3.48, "head": "flat"},  # outer masonry opening framing 3.50 x 3.20 m steel gauge (z=28)
	], false, "iz.orange")
	# Projecting signature Iziz-orange cornice coping capping West courtyard Mech Bay facade (Shots 03 & 04!)
	kit.call("bx", "iz.orange", Vector3(5.96, 6.14, 21.0), Vector3(0.76, 0.28, 34.4), false)
	# HERO CANON FEATURE: Vivid Iziz-Orange Twins 3.50 x 3.20 m Choke-Gauge Frame bolted directly onto z = 28.0 & z = 14.0 arches!
	IzParts.add_twins_choke_gauge(kit, Vector3(6.0, 0.0, 28.0), true)
	IzParts.add_twins_choke_gauge(kit, Vector3(6.0, 0.0, 14.0), true)
	IzParts.add_izani_frieze(kit, Vector3(5.72, 4.45, 28.0), 5.2, false, -1.0)
	IzParts.add_izani_frieze(kit, Vector3(6.28, 4.45, 28.0), 5.2, false, 1.0)
	# Mason's Kit masonry dado & pilasters framing Twins Yard walls (split cleanly around z=24 doorway!)
	IzParts.add_room_trim(kit, Vector3(6.26, 0, 24.4), Vector3(19.7, 0, 24.4), 0.0, 5.6, "iz.ashlar.d", "iz.orange.d", 1.0, [[11.0, 15.0]])
	IzParts.add_room_trim(kit, Vector3(6.26, 0, 37.6), Vector3(19.7, 0, 37.6), 0.0, 5.6, "iz.ashlar.d", "iz.orange.d", -1.0)
	for px: float in [9.5, 16.5]:
		kit.call("bx", "iz.ashlar.d", Vector3(px, 2.8, 24.35), Vector3(0.54, 5.6, 0.34), false)
		kit.call("bx", "iz.ashlar.d", Vector3(px, 2.8, 37.65), Vector3(0.54, 5.6, 0.34), false)

	# 4. Internal Workshop Partitions matching IzPlan.LINKS exactly
	kit.call("wall", "iz.ashlar", Vector3(20.0, 0.0, 4.0), Vector3(20.0, 0.0, 38.0), 5.8, 0.42, [
		{"u": 5.0,  "y": 0.0, "w": 2.4, "h": 3.0, "head": "flat"},   # actuator_rack_hall <-> munitions_oil_store (z=9)
		{"u": 15.0, "y": 0.0, "w": 3.5, "h": 3.2, "head": "flat"},   # actuator_rack_hall <-> catulus_service_bay (z=19)
		{"u": 25.0, "y": 0.0, "w": 4.2, "h": 4.2, "head": "point"},  # twins_gauge_arch <-> catulus_service_bay (z=29)
	], false, "iz.orange.d")
	kit.call("wall", "iz.ashlar", Vector3(6.0, 0.0, 24.0), Vector3(20.0, 0.0, 24.0), 5.8, 0.40, [
		{"u": 7.0, "y": 0.0, "w": 3.5, "h": 3.2, "head": "flat"},    # twins_gauge_arch <-> actuator_rack_hall (x=13)
	], false, "iz.orange.d")
	kit.call("wall", "iz.ashlar", Vector3(20.0, 0.0, 14.0), Vector3(44.0, 0.0, 14.0), 4.2, 0.42, [
		{"u": 12.0, "y": 0.0, "w": 2.6, "h": 3.0, "head": "flat"},   # catulus_service_bay <-> munitions_oil_store (x=32)
	], false, "iz.iron")

	# 5. Workshop Roofs, Structural Trusses Aligned on Solid Piers & WIDE-CLEARANCE Overhead Crane Gantry!
	kit.call("slab_cut", "iz.hardwood", 19.8, 44.3, 5.85, 6.28, 13.8, 38.3, true, true, false, 0.04)
	kit.call("slab_cut", "iz.copper.verd", 19.8, 44.3, 6.46, 6.60, 13.8, 38.3, false, true, false)
	kit.call("slab_cut", "iz.hardwood", 6.26, 19.76, 5.65, 6.02, 4.24, 23.76, true, false, false)
	kit.call("slab_cut", "iz.copper.verd", 5.8, 20.2, 6.06, 6.20, 3.76, 24.24, false, false, false)
	kit.call("slab_cut", "iz.ashlar", 19.8, 44.3, 4.20, 4.65, 4.24, 13.76, true, true, false, 0.04)
	# Heavy structural trusses STRICTLY on solid East piers (z=15.4, 23.5, 33.4 -> 100% clear of clerestories & pendants!)
	for tz: float in [15.4, 23.5, 33.4]:
		IzParts.add_corbelled_beam(kit, Vector3(32.0, 5.58, tz), 23.2, true, "iz.hardwood", "iz.iron", "iz.ashlar.d")
		kit.call("bx", "iz.iron", Vector3(32.0, 5.20, tz), Vector3(23.2, 0.14, 0.16), false)
		# Supporting battered masonry wall pilasters receiving each roof truss on East wall!
		kit.call("bx", "iz.ashlar.d", Vector3(43.55, 2.90, tz), Vector3(0.54, 5.80, 0.56), true)
		kit.call("bx", "iz.orange.d", Vector3(43.26, 1.12, tz), Vector3(0.06, 0.12, 0.62), false)
	# Structural masonry pilasters on South Catulus Bay wall strictly BETWEEN clerestory windows (`x = 23.2, 33.0, 42.2`)!
	for px_s: float in [23.2, 33.0, 42.2]:
		kit.call("bx", "iz.ashlar.d", Vector3(px_s, 2.90, 37.55), Vector3(0.58, 5.80, 0.52), true)
		kit.call("bx", "iz.orange.d", Vector3(px_s, 1.12, 37.28), Vector3(0.64, 0.12, 0.06), false)
	# Imperial Workshop heraldic banners & framed mechanical schematics on flat ashlar bays (100% clear of pilasters & windows!)
	IzParts.add_arch_banner(kit, Vector3(31.15, 2.85, 37.70), Vector3(0, 0, -1), "iz.banner.o", "sun")
	IzParts.add_arch_banner(kit, Vector3(43.70, 2.85, 21.45), Vector3(-1, 0, 0), "iz.crimson", "getmastarz")
	kit.call("bx", "iz.hardwood.l", Vector3(38.0, 2.30, 37.62), Vector3(3.40, 1.45, 0.08), false)
	kit.call("bx", "iz.teal.d",     Vector3(38.0, 2.30, 37.56), Vector3(3.05, 1.15, 0.04), false)
	kit.call("bx", "iz.parch",      Vector3(37.2, 2.32, 37.52), Vector3(1.10, 0.80, 0.02), false)
	kit.call("bx", "iz.parch",      Vector3(38.8, 2.32, 37.52), Vector3(1.10, 0.80, 0.02), false)
	# Catulus Bay masonry wall dado trim (split cleanly around z=14 doorway x=32!)
	IzParts.add_room_trim(kit, Vector3(20.4, 0, 14.4), Vector3(43.5, 0, 14.4), 0.0, 5.8, "iz.ashlar.d", "iz.orange.d", 1.0, [[30.4, 33.6]])
	IzParts.add_room_trim(kit, Vector3(20.4, 0, 37.6), Vector3(43.5, 0, 37.6), 0.0, 5.8, "iz.ashlar.d", "iz.orange.d", -1.0)
	IzParts.add_room_trim(kit, Vector3(43.5, 0, 14.4), Vector3(43.5, 0, 37.6), 0.0, 5.8, "iz.ashlar.d", "iz.orange.d", -1.0)
	# Open-sky overhead steel crane gantry bridging twins_gauge_arch — columns STRICTLY OUTSIDE the 3.5 m orange lane (z=24.5 & z=35.8)!
	for gx: float in [8.5, 17.5]:
		kit.call("bx", "iz.iron", Vector3(gx, 2.85, 24.55), Vector3(0.30, 5.7, 0.30), true)
		kit.call("bx", "iz.iron", Vector3(gx, 2.85, 35.85), Vector3(0.30, 5.7, 0.30), true)
		kit.call("bx", "iz.orange.paint", Vector3(gx, 5.72, 30.2), Vector3(0.34, 0.38, 11.9), false)
		kit.call("beam", "iz.iron", Vector3(gx, 4.4, 24.55), Vector3(gx, 5.55, 25.9), 0.14, 0.14, false)
		kit.call("beam", "iz.iron", Vector3(gx, 4.4, 35.85), Vector3(gx, 5.55, 34.5), 0.14, 0.14, false)
	kit.call("bx", "iz.orange.paint", Vector3(13.0, 5.92, 28.0), Vector3(9.6, 0.42, 0.40), false)
	kit.call("bx", "iz.iron", Vector3(13.0, 5.26, 28.0), Vector3(0.86, 0.78, 0.76), false)
	kit.call("hcyl", "iz.brass", Vector3(13.48, 5.26, 28.0), 0.26, 0.10, "x", 12, false)
	# Twin steel hoist cables & prominent heavy iron-and-gilt crane pulley block framed cleanly through Twins 3.5x3.2 m arch (y=2.35 m -> 100% WalkAudit clear!)
	for cz_c: float in [27.84, 28.16]:
		kit.call("beam", "iz.steel", Vector3(13.0, 4.88, cz_c), Vector3(13.0, 2.75, cz_c), 0.045, 0.045, false)
	kit.call("bx", "iz.orange.paint", Vector3(13.0, 2.68, 28.0), Vector3(0.32, 0.36, 0.52), false) # bright crane pulley block
	kit.call("hcyl", "iz.brass", Vector3(13.0, 2.68, 28.0), 0.14, 0.36, "x", 12, false)
	kit.call("bx", "iz.gilt", Vector3(13.0, 2.38, 28.0), Vector3(0.24, 0.26, 0.14), false)         # heavy crane lifting hook!
	# Exterior steel-and-orange Wall Jib Hoist Beam cleanly ABOVE the y=4.45 Izani frieze (ZERO frieze overlap; bold Shot 04 crane!)
	kit.call("bx", "iz.orange.paint", Vector3(4.98, 5.22, 28.0), Vector3(1.80, 0.22, 0.22), false)
	kit.call("beam", "iz.iron", Vector3(5.68, 5.96, 28.0), Vector3(4.28, 5.28, 28.0), 0.09, 0.09, false)
	kit.call("bx", "iz.iron", Vector3(4.32, 5.04, 28.0), Vector3(0.28, 0.26, 0.26), false)
	kit.call("beam", "iz.steel", Vector3(4.32, 4.94, 28.0), Vector3(4.32, 4.78, 28.0), 0.035, 0.035, false)
	kit.call("bx", "iz.gilt", Vector3(4.32, 4.72, 28.0), Vector3(0.18, 0.16, 0.12), false)
	# Lived-in Twins Yard industrial clutter flanking the wide clear carriageway (z > 31.2)
	kit.call("bx", "iz.crate", Vector3(10.5, 0.26, 33.4), Vector3(2.4, 0.52, 1.1), true) # stacked shipping dunnage
	kit.call("bx", "iz.hardwood", Vector3(15.2, 0.44, 33.8), Vector3(1.6, 0.88, 0.85), true) # weigh-in manifest cart
	kit.call("bx", "iz.parch", Vector3(15.2, 0.90, 33.8), Vector3(0.65, 0.05, 0.45), false)

	# 6. HERO PROP #3: Articulated `iz_catulus` Survey Drone on Compact Hydraulic `iziz_mech_cradle`!
	var cat_rig := IzParts.add_catulus_drone_cradle(kit, z, Vector3(32.0, 0.0, 26.5), -PI * 0.5)
	z.set_meta("catulus_rig", cat_rig)
	# Dark riveted iron hydraulic oil drip pan directly beneath Catulus cradle + foreground wheeled brass tool caddy & spare-limb crate (Shot 05!)
	kit.call("bx", "iz.iron",     Vector3(32.0, 0.022, 26.5), Vector3(2.10, 0.04, 1.38), false)
	kit.call("bx", "iz.gunmetal", Vector3(32.0, 0.044, 26.5), Vector3(1.94, 0.014, 1.22), false)
	IzParts.add_legged_workbench(kit, Vector3(29.8, 0.0, 28.6), 1.10, 0.58, 0.72, -0.35, "iz.orange.paint")
	kit.call("bx",  "iz.brass",   Vector3(29.8, 0.76, 28.6), Vector3(0.56, 0.06, 0.22), false) # brass wrenches & calipers
	kit.call("cyl", "iz.copper.warm", Vector3(29.55, 0.82, 28.55), 0.06, 0.16, 10, false)
	kit.call("bx", "iz.crate",    Vector3(34.3, 0.26, 24.4), Vector3(0.95, 0.52, 0.68), true)  # spare servo parts crate
	kit.call("bx", "iz.orange.paint", Vector3(34.3, 0.54, 24.4), Vector3(0.98, 0.04, 0.72), false)
	# Vivid Iziz-orange workshop floor safety stripes + recessed iron floor oil-drain grates framing the Catulus service bay!
	for sz: float in [26.2, 29.8]:
		kit.call("bx", "iz.orange.paint", Vector3(13.0, 0.012, sz), Vector3(12.2, 0.016, 0.14), false)
	for sz: float in [23.6, 29.4]:
		kit.call("bx", "iz.orange.paint", Vector3(32.0, 0.012, sz), Vector3(5.4, 0.016, 0.14), false)
	for sx: float in [29.3, 34.7]:
		kit.call("bx", "iz.orange.paint", Vector3(sx, 0.012, 26.5), Vector3(0.14, 0.016, 5.8), false)
	for gz_d: float in [24.2, 28.8]:
		kit.call("bx", "iz.iron", Vector3(32.0, 0.012, gz_d), Vector3(4.2, 0.018, 0.42), false)
		for gi in 7:
			kit.call("bx", "iz.steel", Vector3(30.2 + float(gi) * 0.60, 0.022, gz_d), Vector3(0.08, 0.012, 0.36), false)
	# Industrial workshop enamel pendants CENTERED IN OPEN CEILING BAYS (`z = 19.6, 28.4` -> 100% CLEAR of trusses at 15.4/23.5/33.4!)
	IzParts.add_ceiling_lantern(kit, 5.85, Vector2(26.5, 19.6), "workshop", 1.10)
	IzParts.add_ceiling_lantern(kit, 5.85, Vector2(31.8, 28.4), "workshop", 1.05) # centered cleanly over Catulus & l2!
	IzParts.add_ceiling_lantern(kit, 5.85, Vector2(38.2, 28.4), "workshop", 1.10)
	IzParts.add_ceiling_lantern(kit, 5.65, Vector2(13.2, 13.5), "workshop", 1.00) # centered cleanly in Actuator Hall bay!
	# DENSE LIVED-IN CATULUS WORKSHOP CLUTTER AROUND THE CRADLE (visible directly in Shot 05!):
	# 1) Rolling red-orange mechanics tool trolley with brass drawers, wrenches & oil can (`x=29.2, z=21.8`)
	IzParts.add_legged_workbench(kit, Vector3(28.8, 0.0, 21.8), 1.45, 0.72, 0.86, 0.22, "iz.steel")
	kit.call("bx", "iz.orange.paint", Vector3(28.8, 0.96, 21.8), Vector3(0.56, 0.16, 0.34), false) # tool caddy
	kit.call("cyl", "iz.copper.warm", Vector3(28.3, 0.98, 21.7), 0.08, 0.20, 10, false)          # oil can
	# 2) Twin banded industrial steel hydraulic oil drums + brass hand pump + spare coil pallet (`x=36.0, z=22.4`, Shot 05!)
	kit.call("cyl", "iz.gunmetal",    Vector3(35.8, 0.54, 22.4), 0.38, 1.08, 12, true)
	kit.call("cyl", "iz.iron",        Vector3(35.8, 0.32, 22.4), 0.395, 0.06, 12, false)
	kit.call("cyl", "iz.iron",        Vector3(35.8, 0.76, 22.4), 0.395, 0.06, 12, false)
	kit.call("cyl", "iz.orange.paint",Vector3(36.7, 0.54, 22.8), 0.38, 1.08, 12, true)
	kit.call("cyl", "iz.brass",       Vector3(35.8, 1.24, 22.4), 0.05, 0.36, 8, false)  # hand-pump stem
	kit.call("beam","iz.brass",       Vector3(35.8, 1.38, 22.4), Vector3(36.12, 1.28, 22.4), 0.03, 0.03, false)
	kit.call("bx",  "iz.iron",        Vector3(34.6, 0.24, 19.6), Vector3(1.10, 0.48, 0.68), true) # spare servo tool chest on left perimeter
	kit.call("bx",  "iz.orange.paint",Vector3(34.6, 0.50, 19.6), Vector3(1.14, 0.05, 0.72), false)
	# 3) Spare `catulus` articulated legs, hydraulic struts & armor cowlings on steel rack (`x=36.8, z=29.4`, visible right-back of Shot 05!)
	IzParts.add_actuator_rack(kit, Vector3(37.4, 0.0, 29.8), 3.4, 0.35)
	# 4) Articulated legged Diagnostic Calibration Bench with brass voltmeter gauges & amber test lamp (`x=32.4, z=33.8`)
	IzParts.add_legged_workbench(kit, Vector3(32.4, 0.0, 33.8), 3.40, 0.96, 0.92, 0.0, "iz.steel")
	kit.call("bx",  "iz.gunmetal",   Vector3(31.6, 1.18, 33.8), Vector3(0.86, 0.44, 0.42), false) # brass diagnostic rig
	kit.call("hcyl","iz.glow.amber", Vector3(31.4, 1.22, 33.58), 0.11, 0.04, "z", 12, false)
	kit.call("hcyl","iz.brass",      Vector3(31.8, 1.22, 33.58), 0.11, 0.04, "z", 12, false)
	kit.call("bx",  "iz.parch",      Vector3(33.1, 0.97, 33.8), Vector3(0.82, 0.03, 0.54), false) # Catulus wiring blueprint
	kit.call("cyl", "iz.brass",      Vector3(33.7, 1.12, 33.8), 0.10, 0.32, 10, false)            # spare optic housing
	# 5) Optical calibration target stand directly ahead of Catulus cyclops lens (`x = 36.2, z = 26.5`)
	kit.call("cyl", "iz.iron", Vector3(36.2, 0.72, 26.5), 0.05, 1.44, 10, true)
	kit.call("bx", "iz.hardwood", Vector3(36.2, 1.46, 26.5), Vector3(0.08, 0.92, 0.92), false)
	kit.call("bx", "iz.teal", Vector3(36.14, 1.46, 26.5), Vector3(0.04, 0.72, 0.72), false)
	kit.call("bx", "iz.gilt", Vector3(36.10, 1.46, 26.5), Vector3(0.04, 0.28, 0.28), false)
	# 6) East wall articulated spare-actuator workbench + north rack + coiled copper cable spools + stacked parts crates!
	IzParts.add_actuator_rack(kit, Vector3(26.5, 0.0, 15.2), 4.0, 0.0)
	IzParts.add_legged_workbench(kit, Vector3(42.2, 0.0, 26.5), 4.40, 1.05, 0.92, PI * 0.5, "iz.steel")
	kit.call("hcyl", "iz.bronze", Vector3(42.1, 1.10, 25.4), 0.14, 0.76, "z", 12, false)
	kit.call("bx", "iz.orange.paint", Vector3(42.1, 1.10, 27.6), Vector3(0.55, 0.30, 0.42), false)
	for spz: float in [17.4, 34.8]:
		kit.call("cyl", "iz.hardwood.l", Vector3(24.2, 0.48, spz), 0.56, 0.92, 12, true)
		kit.call("cyl", "iz.copper.warm", Vector3(24.2, 0.48, spz), 0.48, 0.74, 12, false)
	for tyz: float in [33.4, 34.6]:
		kit.call("hcyl", "iz.rubber", Vector3(8.0, 0.52, tyz), 0.52, 0.36, "z", 14, true)
	IzParts.add_crate_stack(kit, Vector3(39.8, 0.0, 20.2), "mech", 0.30)
	IzParts.add_crate_stack(kit, Vector3(39.8, 0.0, 33.6), "mech", -0.22)
	IzParts.add_crate_stack(kit, Vector3(26.2, 0.0, 33.2), "mech", 0.18)
	IzParts.add_crate_stack(kit, Vector3(13.0, 0.0, 35.8), "mech", 0.05)

	# 7. Actuator Racks & Forgemaster's Caliper Bench (`actuator_rack_hall`: X in [6, 20], Z in [4, 24])
	# Corbelled ceiling joists & stone dado trim across Actuator Hall!
	for az: float in [7.5, 11.5, 15.5, 19.5]:
		IzParts.add_corbelled_beam(kit, Vector3(13.0, 5.46, az), 13.2, true, "iz.hardwood.l", "iz.hardwood")
	IzParts.add_room_trim(kit, Vector3(6.35, 0, 4.35), Vector3(19.65, 0, 4.35), 0.0, 5.6, "iz.ashlar.d", "iz.orange.d", 1.0)
	IzParts.add_actuator_rack(kit, Vector3(7.4, 0.0, 9.0), 4.4, PI * 0.5)
	IzParts.add_actuator_rack(kit, Vector3(7.4, 0.0, 19.2), 4.4, PI * 0.5)
	# East actuator rack shifted flush against the solid masonry wall pier between z=10.2 & z=17.2 -> 100% clear doorway!
	IzParts.add_actuator_rack(kit, Vector3(19.1, 0.0, 13.7), 3.4, PI * 0.5)
	# ARTICULATED 4-LEGGED Forgemaster's Caliper Bench with drawers, lower shelf, vise, oil can, blueprints & clockwork curio!
	IzParts.add_legged_workbench(kit, Vector3(13.2, 0.0, 7.2), 3.60, 1.16, 0.92, 0.0, "iz.iron")
	kit.call("hcyl", "iz.bronze", Vector3(12.1, 1.10, 7.2), 0.14, 0.72, "x", 12, false)
	kit.call("bx", "iz.gunmetal", Vector3(11.6, 1.08, 7.65), Vector3(0.28, 0.24, 0.24), false) # bench vise
	kit.call("cyl", "iz.copper.warm", Vector3(12.9, 1.08, 6.85), 0.08, 0.22, 10, false)       # copper oil can
	kit.call("bx", "iz.brass", Vector3(13.5, 1.02, 7.3), Vector3(0.54, 0.05, 0.16), false)    # Forgemaster calipers
	kit.call("hcyl", "iz.parch", Vector3(13.4, 1.02, 6.82), 0.045, 0.56, "x", 10, false)      # rolled mechanical schematic
	kit.call("cyl", "iz.gilt", Vector3(14.5, 1.14, 7.1), 0.14, 0.28, 12, false)               # Clockwork curio!
	kit.call("bx", "iz.iron", Vector3(12.4, 0.36, 7.2), Vector3(0.92, 0.16, 0.52), false)     # lower shelf iron bar stock
	# ARTICULATED 4-LEGGED foreground salvage inspection workbench + mid-aisle floor grate & loaded bronze-actuator pallet cart!
	IzParts.add_legged_workbench(kit, Vector3(10.6, 0.0, 13.8), 2.40, 1.18, 0.88, PI * 0.5, "iz.steel")
	kit.call("bx", "iz.parch", Vector3(10.6, 0.93, 13.3), Vector3(0.74, 0.03, 0.96), false)
	kit.call("hcyl", "iz.brass", Vector3(10.6, 1.06, 14.3), 0.16, 0.42, "z", 12, false)
	kit.call("bx", "iz.gunmetal", Vector3(10.95, 1.04, 12.9), Vector3(0.24, 0.20, 0.22), false) # front bench vise
	# Center-aisle iron floor drainage runner with riveted steel grating slats + wheeled heavy parts trolley carrying strapped bronze actuator core!
	kit.call("bx", "iz.iron", Vector3(13.6, 0.012, 11.8), Vector3(1.10, 0.018, 5.2), false)
	for gi_a in 11:
		kit.call("bx", "iz.steel", Vector3(13.6, 0.024, 9.45 + float(gi_a) * 0.47), Vector3(0.96, 0.012, 0.09), false)
	kit.call("bx", "iz.hardwood", Vector3(14.9, 0.36, 12.4), Vector3(1.18, 0.12, 1.68), true)   # pallet trolley deck
	for tx_w: float in [-0.50, 0.50]:
		for tz_w: float in [-0.62, 0.62]:
			kit.call("hcyl", "iz.iron", Vector3(14.9 + tx_w, 0.16, 12.4 + tz_w), 0.16, 0.08, "x", 10, false)
	kit.call("hcyl", "iz.bronze", Vector3(14.9, 0.62, 12.4), 0.24, 1.16, "z", 14, false)       # heavy bronze actuator cylinder
	kit.call("bx",   "iz.orange.paint", Vector3(14.9, 0.62, 12.1), Vector3(0.56, 0.52, 0.08), false)
	kit.call("bx",   "iz.orange.paint", Vector3(14.9, 0.62, 12.7), Vector3(0.56, 0.52, 0.08), false)
	kit.call("cyl", "iz.iron", Vector3(15.6, 0.36, 9.8), 0.38, 0.72, 12, true) # steel scrap parts drum
	kit.call("bx", "iz.orange.paint", Vector3(15.6, 0.72, 9.8), Vector3(0.42, 0.14, 0.38), false)
	# Framed Forgemaster Mechanical Drafting & Caliper Tool Board with mitered borders, schematic grids & hanging brass tools!
	kit.call("bx", "iz.hardwood",   Vector3(13.2, 2.38, 4.34), Vector3(5.40, 1.96, 0.12), false)
	kit.call("bx", "iz.hardwood.l", Vector3(13.2, 2.38, 4.39), Vector3(5.06, 1.66, 0.06), false)
	kit.call("bx", "iz.teal.d",     Vector3(11.9, 2.40, 4.44), Vector3(2.05, 1.40, 0.03), false)
	kit.call("bx", "iz.parch",      Vector3(14.5, 2.40, 4.44), Vector3(2.05, 1.40, 0.03), false)
	kit.call("bx", "iz.iron",       Vector3(11.9, 2.86, 4.47), Vector3(1.85, 0.05, 0.03), false) # steel tool rail
	for ti in 6:
		kit.call("bx", "iz.brass",  Vector3(11.1 + float(ti) * 0.31, 2.44, 4.48), Vector3(0.06, 0.72 - float(ti % 3) * 0.12, 0.03), false)
		kit.call("bx", "iz.steel",  Vector3(11.1 + float(ti) * 0.31, 2.02 + float(ti % 2) * 0.12, 4.48), Vector3(0.14, 0.08, 0.03), false)
	# Crisp mechanical blueprint drafting lines & brass T-square pinned to the right parchment plate
	for rj in 4:
		kit.call("bx", "iz.iron", Vector3(14.5, 2.74 - float(rj) * 0.24, 4.47), Vector3(1.65, 0.025, 0.02), false)
	kit.call("hcyl", "iz.orange.d", Vector3(14.1, 2.36, 4.47), 0.28, 0.02, "z", 14, false)
	kit.call("bx",   "iz.brass",    Vector3(15.05, 2.38, 4.48), Vector3(0.06, 1.12, 0.03), false) # hanging brass T-square
	kit.call("bx",   "iz.brass",    Vector3(15.05, 2.90, 4.48), Vector3(0.46, 0.07, 0.03), false)
	# Lootable Mech Spares Crate (`chest_mech_spares`, [Ctrl] highlighted!)
	kit.call("bx", "iz.crate", Vector3(16.6, 0.38, 6.4), Vector3(1.10, 0.76, 0.78), true)
	kit.call("bx", "iz.orange.paint", Vector3(16.6, 0.78, 6.4), Vector3(1.14, 0.06, 0.82), false)

	# 8. Gunpowder Barrels, Refined-Oil Drums & Stacked Iron Ingots (`munitions_oil_store`: X in [20, 44], Z in [4, 14])
	for bi in 6:
		var bx_x := 22.8 + float(bi % 3) * 1.15
		var bz_z := 6.2 + float(bi / 3) * 1.20
		kit.call("cyl", "iz.hardwood", Vector3(bx_x, 0.54, bz_z), 0.36, 1.08, 12, true)
		kit.call("cyl", "iz.iron", Vector3(bx_x, 0.30, bz_z), 0.37, 0.06, 12, false)
		kit.call("cyl", "iz.iron", Vector3(bx_x, 0.78, bz_z), 0.37, 0.06, 12, false)
	for oi in 4:
		var ox := 37.5 + float(oi % 2) * 1.25
		var oz := 6.6 + float(oi / 2) * 1.25
		kit.call("cyl", "iz.teal.d", Vector3(ox, 0.56, oz), 0.38, 1.12, 12, true)
		kit.call("cyl", "iz.orange.paint", Vector3(ox, 0.56, oz), 0.39, 0.16, 12, false)
	IzParts.add_crate_stack(kit, Vector3(40.5, 0.0, 11.2), "iron", 0.0)

	# Warm electric workshop sconces along masonry walls
	IzParts.add_electric_sconce(kit, Vector3(20.4, 3.0, 26.5), Vector3(1, 0, 0), 1.15)
	IzParts.add_electric_sconce(kit, Vector3(43.5, 3.0, 26.5), Vector3(-1, 0, 0), 1.15)
	IzParts.add_electric_sconce(kit, Vector3(9.6, 3.0, 4.35), Vector3(0, 0, 1), 1.15)
	IzParts.add_electric_sconce(kit, Vector3(16.8, 3.0, 4.35), Vector3(0, 0, 1), 1.15)

	# 9. Interactive Prompts (2 hero gadgets + 1 lootable chest)
	z.call("u", "catulus_survey_drone", Vector3(31.2, 1.4, 26.5),
		"Calibrate Catulus Survey Drone Optics & Servos", func() -> void: h.call("action_catulus_drone"), "use")
	z.call("u", "actuator_caliper_bench", Vector3(13.2, 1.2, 7.2),
		"Inspect Actuator Racks & Take Clockwork Curio", func() -> void: h.call("action_actuator_bench"), "use")
	z.call("u", "chest_mech_spares", Vector3(16.6, 0.9, 6.4),
		"Open Mech-Parts Spares Crate", func() -> void: h.call("open_chest", "chest_mech_spares"), "loot")

	# 10. Workshop Electric & Servo Lights (3 lights in Z2 — warm industrial contrast!)
	var l1: OmniLight3D = z.call("lamp", Vector3(13.0, 4.6, 28.5), Color(1.00, 0.80, 0.48), 5.8, 19.0, false)
	var l2: OmniLight3D = z.call("lamp", Vector3(31.5, 4.5, 25.5), Color(1.00, 0.78, 0.44), 8.2, 22.0, false)
	var l3: OmniLight3D = z.call("lamp", Vector3(13.2, 4.4, 13.5), Color(1.00, 0.78, 0.46), 7.4, 21.0, false)
	z.call("lights_too", l1, ["iz_forecourt"])
	z.call("lights_too", l2, ["iz_solar_chapel"])
	z.call("lights_too", l3, ["iz_forecourt", "iz_audience"])
	z.set_meta("elec_lights", [l1, l2, l3])
