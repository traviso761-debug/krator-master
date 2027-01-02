extends RefCounted
## ZONE 5: `iz_solar_chapel` — Whitewashed Imperial Solar Chapel, Watch Barracks & Transformer Closet.
##   - Tranquil warm-cream (#f1ece0 — NEVER pure #fff!) Solar Flamen Chapel topped by 6.8 m sunlit cupola!
##   - Stepped marble Solar Altar, giant chased gilt 8-Ray Sun-and-Orb relief & glowing beeswax votive tapers
##   - Copper-Sallet Izani Watch (MC-02) Barracks & Armoury (double timber bunks, musket & copper-sallet racks)
##   - Municipal `xa_generator` Electric Transformer Closet (armored copper conduit & live Cross-Zone Link #1 breaker!)

const IzParts := preload("res://erewhon_iziz/iz_parts.gd")


static func build(z: Node3D) -> void:
	var kit: RefCounted = z.get("kit")
	var h: Node = z.get("host")

	# 1. Ground-Floor Travertine & Stone Slabs (`y = 0.0`, split across CUT_Z = -10.0 & CUT_X = +32.0!)
	kit.call("slab_cut", "iz.trav", 18.0, 44.2, -0.45, 0.0, -22.0, 4.1, true, true, true, -0.04)
	kit.call("slab_cut", "iz.flag", 18.0, 22.1, -0.45, 0.0, -28.0, -22.0, true, false, false)
	kit.call("slab_cut", "iz.slate", 10.0, 22.1, -0.45, 0.0, -36.2, -28.0, true, false, false)
	# Solar Chapel central golden-ochre inlaid runner & sanctuary dais (stepped cleanly via 3-riser marble stairs!)
	kit.call("bx", "iz.marble", Vector3(32.0, 0.025, -13.0), Vector3(11.4, 0.03, 5.2), false)
	kit.call("bx", "iz.marble.w", Vector3(40.5, 0.23, -13.0), Vector3(4.6, 0.42, 7.6), true)
	kit.call("stair_flight", "iz.marble.w", Vector3(37.1, 0.0, -13.0), Vector3(38.2, 0.44, -13.0), 3.4, 3, "iz.gilt")
	kit.call("bx", "iz.gilt", Vector3(38.2, 0.46, -13.0), Vector3(0.08, 0.04, 7.6), false)

	# 2. Outer East Perimeter Wall (`X = +44, Z in [-22, +4]`) & North Walls (`Z = -22` Chapel, `Z = -36` Transformer)
	kit.call("wall", "iz.cream", Vector3(44.0, 0.0, -22.0), Vector3(44.0, 0.0, -4.0), 6.2, 0.54, [], false, "iz.orange.d")
	kit.call("wall", "iz.sand", Vector3(44.0, 0.0, -4.0), Vector3(44.0, 0.0, 4.0), 4.0, 0.52, [
		{"u": 4.0, "y": 1.4, "w": 2.2, "h": 1.6, "head": "flat"},
	], false, "iz.orange.d")
	kit.call("bx", "iz.glow.win", Vector3(44.02, 2.2, 0.0), Vector3(0.08, 1.5, 2.1), false)
	# Solar Chapel North Wall (`Z = -22, X in [+22, +44]`)
	kit.call("wall", "iz.cream", Vector3(22.0, 0.0, -22.0), Vector3(44.0, 0.0, -22.0), 6.2, 0.48, [], false, "iz.orange.d")
	# Transformer Closet North Wall (`Z = -36, X in [+10, +22]`) — SOLID dressed masonry behind high-voltage substation (ZERO window occlusion; daylight streams from the arched Waterfront Arcade through the West portal!)
	kit.call("wall", "iz.sand", Vector3(10.0, 0.0, -36.0), Vector3(22.0, 0.0, -36.0), 3.9, 0.48, [], false, "iz.iron")

	# 3. Internal & Boundary Partitions (`X = +18` Vault Entry, `X = +22` Cloister, `Z = -4` Chapel/Barracks, `Z = -28` Transformer)
	kit.call("wall", "iz.ashlar", Vector3(18.0, 0.0, -28.0), Vector3(18.0, 0.0, -18.0), 3.9, 0.44, [
		{"u": 7.0, "y": 0.0, "w": 2.2, "h": 3.0, "head": "point"},   # z = -21.0 -> strongroom_stairwell!
	], false, "iz.iron")
	kit.call("wall", "iz.cream", Vector3(22.0, 0.0, -22.0), Vector3(22.0, 0.0, -4.0), 5.80, 0.42, [
		{"u": 9.0, "y": 0.0, "w": 3.4, "h": 3.4, "head": "point"},   # z = -13.0 -> solar_chapel_nave
	], false, "iz.orange")
	kit.call("wall", "iz.cream", Vector3(22.0, 0.0, -4.0), Vector3(22.0, 0.0, 4.0), 3.85, 0.42, [
		{"u": 4.0, "y": 0.0, "w": 2.4, "h": 3.0, "head": "flat"},    # z = 0.0 -> watch_barracks
	], false, "iz.orange")
	kit.call("wall", "iz.cream", Vector3(22.0, 0.0, -4.0), Vector3(44.0, 0.0, -4.0), 5.80, 0.40, [
		{"u": 11.0, "y": 0.0, "w": 2.4, "h": 3.0, "head": "point"},  # x = 33.0
	], false, "iz.orange.d")
	kit.call("wall", "iz.ashlar", Vector3(10.0, 0.0, -28.0), Vector3(22.0, 0.0, -28.0), 3.85, 0.40, [
		{"u": 10.0, "y": 0.0, "w": 2.2, "h": 3.0, "head": "flat"},   # x = 20.0
	], false, "iz.iron")
	kit.call("wall", "iz.sand", Vector3(10.0, 0.0, -36.0), Vector3(10.0, 0.0, -28.0), 3.85, 0.40, [
		{"u": 4.0, "y": 0.0, "w": 2.4, "h": 3.0, "head": "point"},   # z = -32.0
	], false, "iz.orange.d")

	# 4. Ceilings, Watch Barracks Roof & Whitewashed Solar Chapel Sunlit Cupola (`6.8 m` apex, split across CUT_X = +32.0!)
	kit.call("slab_cut", "iz.hardwood", 18.24, 21.76, 3.85, 4.40, -27.76, 3.76, true, false, true, 0.04)
	kit.call("slab_cut", "iz.flag", 17.8, 22.2, 4.58, 4.72, -28.2, 4.2, false, false, true)
	kit.call("slab_cut", "iz.hardwood", 22.24, 43.72, 3.85, 4.35, -3.76, 3.76, true, true, false, 0.04)
	kit.call("slab_cut", "iz.copper.verd", 22.24, 44.3, 4.52, 4.66, -3.76, 4.24, false, true, false)
	kit.call("slab_cut", "iz.hardwood", 10.22, 21.76, 3.85, 4.38, -35.74, -28.22, true, false, false)

	# Whitewashed Solar Chapel Vaulted Roof + Sunlit Ribbed Cupola (`x[22,44], z[-22,-4]`, center (33.0, -13.0)!)
	# All 4 surround ceiling slabs use seam_cap_dy=+0.04 AND continuous verdigris-copper roof sheathing -> ZERO sky cracks!
	kit.call("slab_cut", "iz.cream", 22.0, 29.60, 5.65, 6.18, -22.2, -3.8, true, false, true, 0.04)
	kit.call("slab_cut", "iz.cream", 36.40, 44.3, 5.65, 6.18, -22.2, -3.8, true, false, true, 0.04)
	kit.call("slab_cut", "iz.cream", 29.52, 36.48, 5.65, 6.18, -22.2, -16.40, true, true, false, 0.04)
	kit.call("slab_cut", "iz.cream", 29.52, 36.48, 5.65, 6.18, -9.60, -3.8, true, true, false, 0.04)
	# Carved 45-deg stepped travertine & gilt diagonal squinches strictly INSIDE the +-3.8 m pier frame (max corner 3.70 m < 3.80 m -> ZERO protruding wedges in Shot 11!)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var yaw_sq := atan2(sx, sz)
			kit.call("bx_rot", "iz.trav",   Vector3(33.0 + sx * 2.72, 5.76, -13.0 + sz * 2.72), Vector3(2.36, 0.50, 0.44), Vector3(0.0, yaw_sq, 0.0), false)
			kit.call("bx_rot", "iz.gilt.m", Vector3(33.0 + sx * 2.68, 5.46, -13.0 + sz * 2.68), Vector3(2.26, 0.10, 0.38), Vector3(0.0, yaw_sq, 0.0), false)
	# Continuous verdigris-copper sheathing cleanly above the +0.04 seam caps on ALL 4 decks (also cleans Shot 20 roof!)
	kit.call("slab_cut", "iz.copper.verd", 22.0, 29.60, 6.38, 6.52, -22.2, -3.8, false, false, true)
	kit.call("slab_cut", "iz.copper.verd", 36.40, 44.3, 6.38, 6.52, -22.2, -3.8, false, false, true)
	kit.call("slab_cut", "iz.copper.verd", 29.64, 36.36, 6.38, 6.52, -22.2, -16.40, false, true, false)
	kit.call("slab_cut", "iz.copper.verd", 29.64, 36.36, 6.38, 6.52, -9.60, -3.8, false, true, false)
	# Four battered cream piers + CONTINUOUS 9-BAY WALL-TO-WALL LOAD-BEARING ARCHITRAVE BEAMS (ZERO truncated mid-air stubs!)
	for sx: float in [-3.8, 3.8]:
		for sz: float in [-3.8, 3.8]:
			kit.call("battered_pier", "iz.cream", "iz.gilt.m", Vector3(33.0 + sx, 0.0, -13.0 + sz), 0.88, 0.72, 5.62, true)
	# Two continuous N-S pier-line architrave beams running wall-to-wall (`Z = -21.85..-4.15` = 17.7 m) onto engaged travertine wall pilasters!
	for sx: float in [-3.8, 3.8]:
		kit.call("bx", "iz.trav",   Vector3(33.0 + sx, 5.48, -13.0), Vector3(0.76, 0.48, 17.70), false)
		kit.call("bx", "iz.gilt.m", Vector3(33.0 + sx, 5.24, -13.0), Vector3(0.80, 0.07, 17.74), false)
		kit.call("bx", "iz.trav",   Vector3(33.0 + sx, 2.75, -21.72), Vector3(0.76, 5.50, 0.34), false) # North wall receiving pilaster
		kit.call("bx", "iz.trav",   Vector3(33.0 + sx, 2.75,  -4.28), Vector3(0.76, 5.50, 0.34), false) # South wall receiving pilaster
	# Two continuous E-W pier-line architrave beams running wall-to-wall (`X = 22.15..43.85` = 21.7 m) onto engaged travertine wall pilasters!
	for sz: float in [-3.8, 3.8]:
		kit.call("bx", "iz.trav",   Vector3(33.0, 5.48, -13.0 + sz), Vector3(21.70, 0.48, 0.76), false)
		kit.call("bx", "iz.gilt.m", Vector3(33.0, 5.24, -13.0 + sz), Vector3(21.74, 0.07, 0.80), false)
		kit.call("bx", "iz.trav",   Vector3(22.24, 2.75, -13.0 + sz), Vector3(0.34, 5.50, 0.76), false) # West wall receiving pilaster
		kit.call("bx", "iz.trav",   Vector3(43.70, 2.75, -13.0 + sz), Vector3(0.34, 5.50, 0.76), false) # East wall receiving pilaster
	# Raised Whitewashed Cupola Drum (`y = 6.1..7.95 m`) with MULLIONED SUNLIT CLERESTORY WINDOWS + 16-Gore Ribbed Dome!
	var r_c := 3.85
	for ci in 8:
		var a0 := (float(ci) + 0.5) * TAU / 8.0
		var a1 := (float(ci + 1) + 0.5) * TAU / 8.0
		var p0 := Vector3(33.0 + cos(a0) * r_c, 6.1, -13.0 + sin(a0) * r_c)
		var p1 := Vector3(33.0 + cos(a1) * r_c, 6.1, -13.0 + sin(a1) * r_c)
		var pm := (p0 + p1) * 0.5
		var seg := (p1 - p0).length()
		var yaw := atan2(p1.x - p0.x, p1.z - p0.z) - PI * 0.5
		kit.call("bx_rot", "iz.cream", Vector3(pm.x, 6.48, pm.z), Vector3(seg + 0.34, 0.78, 0.48), Vector3(0, yaw, 0), false)
		kit.call("bx_rot", "iz.glow.win", Vector3(pm.x, 7.22, pm.z), Vector3(seg * 0.68, 0.74, 0.14), Vector3(0, yaw, 0), false)
		var mdir := (p1 - p0).normalized()
		# Carved stone cross-mullion tracery breaking up every cupola window into sunlit leaded lights!
		kit.call("bx_rot", "iz.trav", Vector3(pm.x, 7.22, pm.z), Vector3(0.10, 0.76, 0.34), Vector3(0, yaw, 0), false)
		kit.call("bx_rot", "iz.trav", Vector3(pm.x, 7.22, pm.z), Vector3(seg * 0.66, 0.08, 0.32), Vector3(0, yaw, 0), false)
		for mx: float in [-seg * 0.40, seg * 0.40]:
			kit.call("bx_rot", "iz.cream", Vector3(pm.x, 7.22, pm.z) + mdir * mx, Vector3(0.46, 0.78, 0.46), Vector3(0, yaw, 0), false)
		kit.call("bx_rot", "iz.cream", Vector3(pm.x, 7.80, pm.z), Vector3(seg + 0.38, 0.42, 0.52), Vector3(0, yaw, 0), false)
	# Airtight 3-tier x 16-gore curved verdigris-copper cupola shell + standing-seam ribs + crown cap
	var k_ref: RefCounted = kit.get("k")
	for ti in 3:
		var t0 := float(ti) / 3.0; var t1 := float(ti + 1) / 3.0
		var rr0 := lerpf(r_c, 0.45, sin(t0 * PI * 0.5))
		var rr1 := lerpf(r_c, 0.45, sin(t1 * PI * 0.5))
		var yy0 := 7.98 + 1.62 * sin(t0 * PI * 0.5)
		var yy1 := 7.98 + 1.62 * sin(t1 * PI * 0.5)
		var rrm := (rr0 + rr1) * 0.5; var yym := (yy0 + yy1) * 0.5
		var slen := Vector2(rr0 - rr1, yy1 - yy0).length() + 0.18
		var tilt := atan2(rr0 - rr1, yy1 - yy0)
		for si in 16:
			var sa0 := float(si) * TAU / 16.0; var sa1 := float(si + 1) * TAU / 16.0
			var sam := (sa0 + sa1) * 0.5
			var chord := 2.0 * rrm * sin(PI / 16.0) + 0.24
			var sc := Vector3(33.0 + cos(sam) * rrm, yym, -13.0 + sin(sam) * rrm)
			var out_v := Vector3(cos(sam), 0.0, sin(sam))
			var side_v := Vector3(-sin(sam), 0.0, cos(sam))
			var up_v := (Vector3.UP * cos(tilt) - out_v * sin(tilt)).normalized()
			var norm_v := side_v.cross(up_v).normalized()
			k_ref.call("push", Transform3D(Basis(side_v, up_v, norm_v), sc))
			k_ref.call("bx", "iz.copper.verd", -chord * 0.5, -slen * 0.5, -0.10, chord * 0.5, slen * 0.5, 0.10)
			k_ref.call("pop")
			if si % 2 == 0:
				var rp0 := Vector3(33.0 + cos(sa0) * (rr0 + 0.08), yy0, -13.0 + sin(sa0) * (rr0 + 0.08))
				var rp1 := Vector3(33.0 + cos(sa0) * (rr1 + 0.08), yy1, -13.0 + sin(sa0) * (rr1 + 0.08))
				kit.call("beam", "iz.copper.rib", rp0, rp1, 0.14, 0.18, false)
	kit.call("cyl", "iz.copper.rib", Vector3(33.0, 9.64, -13.0), 0.72, 0.24, 14, false)
	kit.call("cyl", "iz.gilt", Vector3(33.0, 10.12, -13.0), 0.24, 0.72, 12, false)

	# 5. SOLAR CHAPEL HERO PROPS, MASON'S KIT WALL ARTICULATION & RADIANT SUNLIT MEDALLION!
	# Inlaid sunlit gold-and-travertine sanctuary floor disc directly below the cupola + wall pilasters & Imperial Solar banners!
	kit.call("cyl", "iz.gilt.m", Vector3(33.0, 0.042, -13.0), 1.85, 0.018, 20, false)
	kit.call("cyl", "iz.orange", Vector3(33.0, 0.048, -13.0), 0.76, 0.018, 16, false)
	IzParts.add_room_trim(kit, Vector3(22.4, 0, -21.70), Vector3(43.6, 0, -21.70), 0.0, 5.65, "iz.trav", "iz.gilt.m", 1.0)
	IzParts.add_room_trim(kit, Vector3(22.4, 0,  -4.30), Vector3(43.6, 0,  -4.30), 0.0, 5.65, "iz.trav", "iz.gilt.m", -1.0, [[31.55, 34.45]])
	# Recessed arched teal-and-gilt votive wall niches flanking the sanctuary altar (Shot 11 depth!)
	for vz_n: float in [-18.2, -7.8]:
		kit.call("bx", "iz.trav",    Vector3(43.65, 2.45, vz_n), Vector3(0.18, 2.40, 1.56), false)
		kit.call("bx", "iz.teal.d",  Vector3(43.58, 2.45, vz_n), Vector3(0.08, 2.02, 1.18), false)
		kit.call("cyl", "iz.gilt",   Vector3(43.46, 1.72, vz_n), 0.14, 0.32, 10, false)
		kit.call("cyl", "iz.glow.flame", Vector3(43.46, 1.96, vz_n), 0.08, 0.14, 8, false)
	IzParts.add_arch_banner(kit, Vector3(33.0, 3.15, -21.68), Vector3(0, 0, 1), "iz.banner.o", "sun")
	IzParts.add_arch_banner(kit, Vector3(40.2, 3.15, -21.68), Vector3(0, 0, 1), "iz.crimson", "sun")
	IzParts.add_arch_banner(kit, Vector3(26.2, 3.15, -21.68), Vector3(0, 0, 1), "iz.crimson", "sun")
	IzParts.add_arch_banner(kit, Vector3(26.2, 3.15,  -4.32), Vector3(0, 0, -1), "iz.banner.o", "sun")
	IzParts.add_arch_banner(kit, Vector3(40.2, 3.15,  -4.32), Vector3(0, 0, -1), "iz.crimson", "sun")
	# Warm side-aisle travertine prayer benches & crimson cushions + bronze votive lamp tripods enriching left/right aisles (Shot 11!)
	for px_a: float in [33.0, 40.0]:
		kit.call("bx", "iz.trav",    Vector3(px_a, 0.28, -20.5), Vector3(3.20, 0.52, 0.72), true)
		kit.call("bx", "iz.crimson", Vector3(px_a, 0.56, -20.5), Vector3(3.04, 0.07, 0.64), false)
	kit.call("bx", "iz.trav",    Vector3(40.0, 0.28, -5.5), Vector3(3.20, 0.52, 0.72), true)
	kit.call("bx", "iz.crimson", Vector3(40.0, 0.56, -5.5), Vector3(3.04, 0.07, 0.64), false)
	for vx: float in [27.0, 33.0, 36.2]:
		for vz: float in [-19.4, -6.6]:
			if absf(vx - 33.0) < 0.5 and vz > -8.0:
				continue
			kit.call("cyl", "iz.bronze", Vector3(vx, 0.56, vz), 0.12, 1.12, 10, true)
			kit.call("cyl", "iz.gilt",   Vector3(vx, 1.18, vz), 0.24, 0.14, 12, false)
			kit.call("cyl", "iz.glow.flame", Vector3(vx, 1.30, vz), 0.12, 0.10, 10, false)
	# Stepped Marble Solar Altar, Giant Gilt 8-Ray Sun Relief & Votive Taper Stand!
	kit.call("bx", "iz.marble", Vector3(40.5, 0.98, -13.0), Vector3(1.50, 1.08, 3.20), true)
	kit.call("bx", "iz.gilt", Vector3(40.5, 1.54, -13.0), Vector3(1.62, 0.08, 3.34), false)
	kit.call("bx", "iz.orange", Vector3(39.72, 0.98, -13.0), Vector3(0.05, 0.78, 2.50), false)
	kit.call("bx", "iz.trav", Vector3(43.66, 3.35, -13.0), Vector3(0.16, 0.24, 7.40), false)
	IzParts.add_sun_orb_medallion(kit, Vector3(43.55, 3.35, -13.0), 1.48, Vector3(-1, 0, 0))
	IzParts.add_izani_frieze(kit, Vector3(43.62, 1.65, -13.0), 6.2, false, -1.0)
	for sz: float in [-10.2, -15.8]:
		kit.call("bx", "iz.bronze", Vector3(38.9, 0.80, sz), Vector3(0.55, 0.76, 1.35), true)
		for ti in 4:
			var tz := sz - 0.42 + float(ti) * 0.28
			kit.call("cyl", "iz.cream", Vector3(38.9, 1.36, tz), 0.036, 0.34, 8, false)
			kit.call("cyl", "iz.glow.flame", Vector3(38.9, 1.58, tz), 0.034, 0.14, 8, false)
	for bx_x: float in [26.8, 30.2]:
		for bz_z: float in [-9.6, -16.4]:
			kit.call("bx", "iz.trav", Vector3(bx_x, 0.28, bz_z), Vector3(0.68, 0.56, 3.40), true)

	# 6. WATCH BARRACKS & ARMOURY (`watch_barracks`: X in [+22, +44], Z in [-4, +4])
	for bx_x: float in [26.0, 39.2]:
		IzParts.add_watch_bunk(kit, Vector3(bx_x, 0.0, 2.6), 0.0)
		IzParts.add_watch_bunk(kit, Vector3(bx_x, 0.0, -2.6), PI)
	kit.call("bx", "iz.hardwood", Vector3(33.0, 0.44, 0.0), Vector3(3.20, 0.88, 1.15), true)
	kit.call("bx", "iz.parch", Vector3(32.5, 0.90, 0.0), Vector3(0.64, 0.04, 0.44), false)
	for si in 5:
		var sx := 31.8 + float(si) * 0.58
		kit.call("cyl", "iz.copper.warm", Vector3(sx, 1.00, 0.25), 0.13, 0.22, 12, false)
	kit.call("bx", "iz.hardwood", Vector3(43.2, 1.05, 0.0), Vector3(0.45, 2.10, 3.20), true)
	for mi in 6:
		kit.call("cyl", "iz.steel", Vector3(43.0, 1.15, -1.25 + float(mi) * 0.50), 0.025, 1.65, 8, false)
	IzParts.add_ceiling_lantern(kit, 3.85, Vector2(33.0, 0.0), "workshop", 0.65)

	# 7. MUNICIPAL `xa_generator` ELECTRIC TRANSFORMER CLOSET (`transformer_closet`: X in [+10, +22], Z in [-36, -28])
	# Corbelled industrial joists STRICTLY on solid masonry piers (`x = 13.05, 17.85` -> ZERO window or conduit collision!)
	for tx_j: float in [13.05, 17.85]:
		IzParts.add_corbelled_beam(kit, Vector3(tx_j, 3.70, -32.0), 7.5, false, "iz.hardwood", "iz.iron", "iz.ashlar.d")
	IzParts.add_room_trim(kit, Vector3(10.35, 0, -35.68), Vector3(21.65, 0, -35.68), 0.0, 3.85, "iz.ashlar.d", "iz.iron", 1.0, [[19.05, 20.55]])
	IzParts.add_ceiling_lantern(kit, 3.85, Vector2(15.45, -32.0), "vault", 0.58) # centered cleanly between joists over l3!
	# Sculpted ribbed copper-and-iron substation housing centered on SOLID MASONRY (`x = 15.4`, 100% CLEAR of left window x=11.75!)
	kit.call("bx", "iz.iron", Vector3(15.4, 0.92, -34.2), Vector3(4.30, 1.84, 1.38), true)
	kit.call("bx", "iz.orange.paint", Vector3(15.4, 1.86, -34.2), Vector3(4.42, 0.08, 1.48), false)
	kit.call("bx", "iz.brass", Vector3(15.4, 0.12, -34.2), Vector3(4.48, 0.22, 1.54), false)
	for fi in 10:
		var fx := 13.52 + float(fi) * 0.42
		kit.call("bx", "iz.copper.warm", Vector3(fx, 1.00, -33.46), Vector3(0.08, 1.42, 0.14), false)
	for di in 3:
		var dx := 14.0 + float(di) * 1.40
		kit.call("hcyl", "iz.brass", Vector3(dx, 1.44, -33.36), 0.17, 0.06, "z", 12, false)
		kit.call("hcyl", "iz.glow.amber", Vector3(dx, 1.44, -33.32), 0.11, 0.04, "z", 12, false)
	# Ribbed dark high-voltage rubber insulating mat with brass hazard trim strips
	kit.call("bx", "iz.rubber", Vector3(15.8, 0.02, -32.1), Vector3(5.6, 0.04, 1.65), false)
	kit.call("bx", "iz.brass",  Vector3(15.8, 0.025, -31.26), Vector3(5.66, 0.04, 0.08), false)
	kit.call("bx", "iz.brass",  Vector3(15.8, 0.025, -32.94), Vector3(5.66, 0.04, 0.08), false)
	kit.call("cyl", "iz.hardwood", Vector3(11.6, 0.36, -34.5), 0.40, 0.72, 12, true)
	kit.call("cyl", "iz.copper.warm", Vector3(11.6, 0.36, -34.5), 0.33, 0.56, 12, false)
	# Substation Duty-Watch Bunk & Copper-Sallet / Musket Rack on SW Substation Wall (gives Shot 12 authentic Watch Barracks & Transformer pairing!)
	IzParts.add_watch_bunk(kit, Vector3(13.0, 0.0, -29.05), PI)
	kit.call("bx", "iz.hardwood", Vector3(10.65, 1.00, -29.15), Vector3(0.42, 2.00, 1.75), true)
	for mi in 4:
		kit.call("cyl", "iz.steel", Vector3(10.88, 1.08, -29.75 + float(mi) * 0.40), 0.025, 1.56, 8, false)
	for si_c in 2:
		kit.call("cyl", "iz.copper.warm", Vector3(10.65, 2.12, -29.55 + float(si_c) * 0.72), 0.14, 0.22, 12, false) # copper sallets on rack top!
	for ti in 3:
		var tx := 14.0 + float(ti) * 1.40
		kit.call("cyl", "iz.copper.warm", Vector3(tx, 1.05, -34.2), 0.44, 1.65, 14, false)
		kit.call("cyl", "iz.cream", Vector3(tx, 2.08, -34.2), 0.18, 0.42, 12, false)
		kit.call("cyl", "iz.orange.paint", Vector3(tx, 2.18, -34.2), 0.22, 0.08, 12, false)
		kit.call("beam", "iz.copper.warm", Vector3(tx, 2.30, -34.2), Vector3(tx, 3.12, -34.2), 0.08, 0.08, false)
	# Overhead heavy copper main busbar cleanly BELOW ceiling corbels (`y = 3.12`, 18 cm clear!) anchored SOLIDLY wall-to-wall with bolted wall flanges & joist drop-hangers!
	kit.call("bx", "iz.copper.warm", Vector3(16.0, 3.12, -34.2), Vector3(11.68, 0.12, 0.14), false)
	kit.call("bx", "iz.iron", Vector3(10.22, 3.12, -34.2), Vector3(0.16, 0.42, 0.42), false)   # solid West wall flange plate
	kit.call("bx", "iz.iron", Vector3(21.78, 3.12, -34.2), Vector3(0.16, 0.42, 0.42), false)   # solid East wall flange plate
	for hx: float in [13.05, 17.85]:
		kit.call("cyl", "iz.iron",  Vector3(hx, 3.38, -34.2), 0.032, 0.52, 8, false)           # joist drop-hanger rod
		kit.call("cyl", "iz.cream", Vector3(hx, 3.22, -34.2), 0.09,  0.14, 10, false)          # porcelain standoff insulator
	# Riveted cast-iron Fondaco municipal feeder junction box & armored copper feed conduit cleanly on left solid masonry (`x = 11.55`)!
	kit.call("bx", "iz.iron", Vector3(11.55, 2.05, -35.64), Vector3(1.08, 1.18, 0.22), false)
	kit.call("bx", "iz.brass", Vector3(11.55, 2.05, -35.51), Vector3(0.84, 0.94, 0.04), false)
	for jz_d: float in [11.30, 11.80]:
		kit.call("hcyl", "iz.iron",  Vector3(jz_d, 2.24, -35.46), 0.14, 0.05, "z", 12, false)
		kit.call("hcyl", "iz.parch", Vector3(jz_d, 2.24, -35.42), 0.10, 0.03, "z", 12, false)
	kit.call("beam", "iz.copper.warm", Vector3(11.55, 2.64, -35.56), Vector3(11.55, 3.12, -34.24), 0.075, 0.075, false)
	# Master Knife-Switch Breaker Panel mounted FLUSH on solid north masonry at x=19.8, z=-35.62 (100% CLEAR of x=17.85 joist!)
	kit.call("bx", "iz.marble.d", Vector3(19.8, 1.55, -35.62), Vector3(1.24, 1.44, 0.24), true)
	kit.call("bx", "iz.brass", Vector3(19.8, 1.55, -35.48), Vector3(0.96, 1.12, 0.06), false)
	# Twin brass voltmeter dials & copper knife-switch contact jaws flanking the orange breaker blade
	for bx_v: float in [19.50, 20.10]:
		kit.call("hcyl", "iz.iron",  Vector3(bx_v, 1.94, -35.42), 0.13, 0.05, "z", 12, false)
		kit.call("hcyl", "iz.parch", Vector3(bx_v, 1.94, -35.38), 0.095, 0.03, "z", 12, false)
		kit.call("bx",   "iz.copper.warm", Vector3(bx_v, 1.38, -35.41), Vector3(0.08, 0.42, 0.10), false)
	kit.call("beam", "iz.copper.warm", Vector3(19.8, 2.24, -35.56), Vector3(19.8, 3.12, -34.24), 0.08, 0.08, false)
	var sw_piv := Node3D.new()
	sw_piv.name = "MasterBreakerHandle"
	sw_piv.position = Vector3(19.8, 1.55, -35.40)
	z.add_child(sw_piv)
	var m_sw := StandardMaterial3D.new(); m_sw.albedo_color = Color.html("#e07a2a"); m_sw.metallic = 0.4; m_sw.roughness = 0.35
	var mi_sw := MeshInstance3D.new(); var bm_sw := BoxMesh.new(); bm_sw.size = Vector3(0.12, 0.56, 0.14)
	mi_sw.mesh = bm_sw; mi_sw.material_override = m_sw; mi_sw.position = Vector3(0, 0.24, 0.08); mi_sw.layers = int(z.call("layers"))
	sw_piv.add_child(mi_sw)
	z.set_meta("breaker_rig", {"handle": sw_piv})
	kit.call("cyl", "iz.glow.elec", Vector3(19.8, 2.08, -35.44), 0.08, 0.12, 10, false)
	IzParts.add_caged_vault_sconce(kit, Vector3(10.32, 2.4, -30.0), Vector3(1, 0, 0))

	# Warm electric sconces along cloister & barracks
	IzParts.add_electric_sconce(kit, Vector3(21.6, 2.6, -18.0), Vector3(-1, 0, 0), 1.0)
	IzParts.add_electric_sconce(kit, Vector3(21.6, 2.6, -3.5),  Vector3(-1, 0, 0), 1.0)

	# 8. Interactive Prompts (2 hero gadgets in Z5!)
	z.call("u", "solar_chapel_altar", Vector3(38.6, 1.4, -13.0),
		"Kindle Solar Altar Taper & Receive Flamen Blessing", func() -> void: h.call("action_solar_altar"), "use")
	z.call("u", "municipal_transformer", Vector3(19.4, 1.5, -34.5),
		"Throw Municipal Powerhouse Electric Master Breaker", func() -> void: h.call("action_electric_breaker", "transformer"), "use")

	# 9. Lights (3 lights in Z5 — balanced golden sunlit cupola centered on drum axis + warm candle altar + crisp Transformer!)
	var l1: OmniLight3D = z.call("lamp", Vector3(33.0, 5.1, -13.0), Color(1.00, 0.80, 0.42), 9.6, 24.0, false)
	var l2: OmniLight3D = z.call("lamp", Vector3(33.0, 3.0, 0.0),   Color(1.00, 0.80, 0.48), 5.6, 18.0, false)
	var l3: OmniLight3D = z.call("lamp", Vector3(15.6, 3.0, -32.0), Color(1.00, 0.78, 0.44), 6.8, 19.0, false)
	z.call("lights_too", l2, ["iz_mech_bay", "iz_audience"])
	z.call("lights_too", l3, ["iz_chancery", "iz_badgir_tower", "iz_pouch_vault"])
	z.set_meta("elec_lights", [l1, l2, l3])
