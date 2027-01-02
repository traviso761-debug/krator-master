extends RefCounted
## ZONE 3: `iz_audience` — Octagonal Verdigris-Copper Audience Dome, Banquet Klinae & Clockwork Vitrine.
##   - Elevated +0.6 m veined-marble ceremonial podium directly above subterranean Z8 Pouch Vault!
##   - Grand Battered-Ashlar Sun-and-Orb Portico with 4 broad marble steps (0.0 -> +0.6 m)
##   - 11.2 m Soaring Octagonal Ribbed Verdigris-Copper Dome (#4e8d7e), 8 battered piers w/ teal niche bands,
##     16 solid curved copper ribs rising to sunlit lantern oculus, crowned outside by gilt Sun-and-Orb finial!
##   - Emperor Vinzenda IX Bust Lararium w/ fresh Hook-Recapture Victory Laurel
##   - Imperial Legate's Dais Throne, Art Deco Sun-Ray Lectern, Electric Great Chandelier & Switch-Panel!
##   - West Diplomatic Banquet Klinae Aisle & East 4-Pane Glass Clockwork Diplomatic Gift Vitrine Gallery!

const IzParts := preload("res://erewhon_iziz/iz_parts.gd")


static func build(z: Node3D) -> void:
	var kit: RefCounted = z.get("kit")
	var h: Node = z.get("host")

	# 1. Elevated +0.6 m Podium Floor Slab (`y = -0.46..+0.60` = 1.06 m solid vault roof over Z8!)
	# Split cleanly across CUT_Z = -10.0 for Shot 19 E-W Longitudinal Section Cut!
	kit.call("slab_cut", "iz.marble", -18.1, 18.1, -0.46, 0.60, -18.1, 4.1, true, false, true, -0.04)
	# Ceremonial crimson & teal inlaid Audience Rotunda floor runner & octagonal medallion
	kit.call("bx", "iz.rug", Vector3(0.0, 0.614, -7.2), Vector3(3.6, 0.02, 11.2), false)
	kit.call("cyl", "iz.teal", Vector3(0.0, 0.616, -10.0), 3.6, 0.02, 16, false)
	kit.call("cyl", "iz.marble", Vector3(0.0, 0.622, -10.0), 2.8, 0.02, 16, false)
	kit.call("cyl", "iz.gilt.m", Vector3(0.0, 0.628, -10.0), 1.15, 0.02, 16, false)

	# 2. Four Ceremonial 4-Riser Marble Transition Stairs (0.0 <-> +0.6 m) at South, West, East & North links!
	kit.call("stair_flight", "iz.marble.w", Vector3(0.0, 0.0, 5.6),   Vector3(0.0, 0.6, 4.0),   4.6, 4, "iz.gilt")
	kit.call("stair_flight", "iz.marble.w", Vector3(-19.5, 0.0, -7.0), Vector3(-18.0, 0.6, -7.0), 2.6, 4, "iz.gilt")
	kit.call("stair_flight", "iz.marble.w", Vector3(19.5, 0.0, -7.0),  Vector3(18.0, 0.6, -7.0),  2.6, 4, "iz.gilt")
	kit.call("stair_flight", "iz.marble.w", Vector3(0.0, 0.0, -19.6),  Vector3(0.0, 0.6, -18.0),  2.6, 4, "iz.gilt")

	# 3. Outer Enclosure Walls of Zone 3 (South Portico Z=+4, West X=-18, East X=+18, North Z=-18)
	# South Sun-and-Orb Ceremonial Portico Facade (`Z = +4, X in [-18, +18]`, window only on open Forecourt west of X=+6!)
	kit.call("wall", "iz.sand", Vector3(-18.0, 0.6, 4.0), Vector3(18.0, 0.6, 4.0), 5.2, 0.56, [
		{"u": 18.0, "y": 0.0, "w": 4.8, "h": 4.2, "head": "point"},  # Grand Portico Portal (x=0)
		{"u": 4.0,  "y": 1.1, "w": 2.2, "h": 1.9, "head": "point"},  # West Banquet Window facing open Forecourt
	], false, "iz.orange")
	# Battered Art Deco fluted piers, Iziz-orange cornice & Gilt Sun-and-Orb Portico Crest strictly on Forecourt side (x <= +5.6!)
	for px: float in [-9.6, -3.4, 3.4, 5.4]:
		kit.call("battered_pier", "iz.trav", "iz.orange", Vector3(px, 0.6, 4.54), 1.38, 0.82, 5.35, true)
	kit.call("bx", "iz.orange", Vector3(-2.1, 6.08, 4.30), Vector3(16.2, 0.42, 1.15), false)
	kit.call("bx", "iz.gilt.m", Vector3(-2.1, 6.36, 4.30), Vector3(16.6, 0.14, 1.24), false)
	IzParts.add_sun_orb_medallion(kit, Vector3(0.0, 7.15, 4.48), 0.92, Vector3(0, 0, 1))
	IzParts.add_izani_frieze(kit, Vector3(0.0, 5.38, 4.34), 8.4, true, 1.0)
	# Flanking gilt sovereign orb pedestals on South Portico cheek blocks
	for sx: float in [-3.4, 3.4]:
		kit.call("bx", "iz.ashlar", Vector3(sx, 0.65, 5.65), Vector3(1.10, 1.30, 1.10), true)
		kit.call("cyl", "iz.gilt", Vector3(sx, 1.62, 5.65), 0.28, 0.56, 14, false)

	# West Wall (`X = -18, Z in [-18, +4]`) separating Banquet Aisle from Bourse Loggia
	kit.call("wall", "iz.sand", Vector3(-18.0, 0.6, -18.0), Vector3(-18.0, 0.6, 4.0), 3.30, 0.44, [
		{"u": 11.0, "y": 0.0, "w": 2.8, "h": 2.9, "head": "point"},  # z = -7.0
	], false, "iz.orange.d")
	# East Wall (`X = +18, Z in [-18, +4]`) separating Clockwork Vitrine from Chapel Cloister
	kit.call("wall", "iz.sand", Vector3(18.0, 0.6, -18.0), Vector3(18.0, 0.6, 4.0), 3.30, 0.44, [
		{"u": 11.0, "y": 0.0, "w": 2.8, "h": 2.9, "head": "point"},  # z = -7.0
	], false, "iz.orange.d")
	# North Wall (`Z = -18`, split at x=+-10 so West Banquet & East Vitrine stop at y=3.85 m under +4.4 m Quiet-Copy Attic!)
	kit.call("wall", "iz.sand", Vector3(-18.0, 0.6, -18.0), Vector3(-10.0, 0.6, -18.0), 3.25, 0.46, [], false, "iz.orange.d")
	kit.call("wall", "iz.sand", Vector3(-10.0, 0.6, -18.0), Vector3(10.0, 0.6, -18.0), 5.30, 0.46, [
		{"u": 10.0, "y": 0.0, "w": 2.8, "h": 3.0, "head": "point"},  # x = 0.0
	], false, "iz.orange.d")
	kit.call("wall", "iz.sand", Vector3(10.0, 0.6, -18.0), Vector3(18.0, 0.6, -18.0), 3.25, 0.46, [], false, "iz.orange.d")
	# Portico-to-Rotunda interior wall (`Z = -2, X in [-10, +10]`)
	kit.call("wall", "iz.cream", Vector3(-10.0, 0.6, -2.0), Vector3(10.0, 0.6, -2.0), 5.30, 0.44, [
		{"u": 10.0, "y": 0.0, "w": 4.4, "h": 4.6, "head": "point"},  # Grand Rotunda Portal
	], false, "iz.orange")
	# Side arcade walls separating Rotunda (`x[-10,+10]`) from West Banquet (`x[-18,-10]`) & East Vitrine (`x[+10,+18]`)
	kit.call("wall", "iz.cream", Vector3(-10.0, 0.6, -18.0), Vector3(-10.0, 0.6, 4.0), 5.30, 0.44, [
		{"u": 8.0,  "y": 0.0, "w": 4.2, "h": 3.0, "head": "point"},  # z = -10.0
		{"u": 19.0, "y": 0.0, "w": 2.6, "h": 2.9, "head": "point"},  # z = +1.0
	], false, "iz.teal")
	kit.call("wall", "iz.cream", Vector3(10.0, 0.6, -18.0), Vector3(10.0, 0.6, 4.0), 5.30, 0.44, [
		{"u": 8.0,  "y": 0.0, "w": 4.2, "h": 3.0, "head": "point"},  # z = -10.0
		{"u": 19.0, "y": 0.0, "w": 2.6, "h": 2.9, "head": "point"},  # z = +1.0
	], false, "iz.teal")

	# 4. Coffered Ceilings & Solid Roof Caps over Portico, West Banquet & East Vitrine (ZERO setback holes!)
	# West Banquet ceiling (`y = 3.85..4.40`, topped by terrace parapet cleanly above seam cap!)
	kit.call("slab_cut", "iz.hardwood", -18.2, -9.8, 3.85, 4.40, -18.2, 4.2, true, false, true, 0.04)
	kit.call("slab_cut", "iz.flag", -18.2, -9.8, 4.58, 4.72, -18.2, 4.2, false, false, true)
	# Parapet wall enclosing west banquet terrace roof
	kit.call("bx", "iz.sand", Vector3(-18.0, 5.10, -7.0), Vector3(0.46, 0.78, 22.4), false)
	kit.call("bx", "iz.orange", Vector3(-18.0, 5.56, -7.0), Vector3(0.54, 0.16, 22.6), false)
	# East Vitrine ceiling (`y = 3.85..4.08`, cleanly 4 cm below Z6 quiet_copy_attic floor slab y=4.12..4.40 -> ZERO ceiling bleed!)
	kit.call("slab_cut", "iz.hardwood", 9.8, 18.2, 3.85, 4.08, -18.2, 4.2, true, false, true, 0.04)
	# Exposed corbelled cedar ceiling beams strictly on SOLID WALL PIERS (100% clear of z=-10, z=-7 & z=+1 doorways in Shots 08 & 09!)
	for cz: float in [-16.2, -13.1, -4.5, -1.4, 3.0]:
		IzParts.add_corbelled_beam(kit, Vector3(-14.0, 3.72, cz), 7.6, true, "iz.hardwood.l", "iz.hardwood")
		IzParts.add_corbelled_beam(kit, Vector3( 14.0, 3.72, cz), 7.6, true, "iz.hardwood.l", "iz.hardwood")
	# Sun-and-Orb Portico roof (`x[-10,+10], z[-2,+4], y = 5.86..6.24` — cleanly clears pier gilt caps at y=5.75!)
	kit.call("slab_cut", "iz.hardwood", -10.2, 10.2, 5.86, 6.24, -2.2, 4.2, true, false, false)
	kit.call("slab_cut", "iz.copper.verd", -10.4, 10.4, 6.26, 6.40, -2.4, 4.4, false, false, false)

	# 5. CROWN JEWEL: OCTAGONAL RIBBED VERDIGRIS-COPPER AUDIENCE DOME (center (0, -10), R = 8.4 m -> Apex +12.0 m!)
	var dcx := 0.0; var dcz := -10.0; var dr := 8.10
	for oi in 8:
		var ang := (float(oi) + 0.5) * TAU / 8.0
		var px := dcx + cos(ang) * dr
		var pz := dcz + sin(ang) * dr
		kit.call("battered_pier", "iz.trav", "iz.teal", Vector3(px, 0.6, pz), 1.04, 0.84, 5.2, true)
		var c_in := Vector3(-signf(cos(ang)), 0.0, 0.0) if absf(cos(ang)) >= absf(sin(ang)) else Vector3(0.0, 0.0, -signf(sin(ang)))
		kit.call("bx", "iz.gilt", Vector3(px, 5.82, pz), Vector3(1.10, 0.14, 1.10), false)
		# Symmetrical warm electric sconces seated flush on each pier's inward cardinal carved-teal flute (ZERO overhang!)
		IzParts.add_electric_sconce(kit, Vector3(px, 3.3, pz) + c_in * 0.53, c_in, 1.15)
	# Four 100% LEFT-RIGHT SYMMETRIC Imperial Sun-and-Orb banners mounted FLUSH on solid Rotunda masonry walls (ZERO overhang!)
	for bx_r: float in [-8.35, 8.35]:
		IzParts.add_arch_banner(kit, Vector3(bx_r, 3.35, -17.68), Vector3(0, 0, 1), "iz.banner.o", "sun")
	IzParts.add_arch_banner(kit, Vector3(-9.72, 3.35, -5.0), Vector3( 1, 0, 0), "iz.crimson", "sun")
	IzParts.add_arch_banner(kit, Vector3( 9.72, 3.35, -5.0), Vector3(-1, 0, 0), "iz.crimson", "sun")

	# Airtight Perimeter Pendentive Roof Deck bridging ALL 4 walls (`x[-10.0,+10.0], z[-18.18,-1.82]`) to the octagonal drum!
	kit.call("slab_cut", "iz.sand", -10.00, -6.95, 5.80, 6.20, -18.18, -1.82, false, false, true)
	kit.call("slab_cut", "iz.sand",   6.95, 10.00, 5.80, 6.20, -18.18, -1.82, false, false, true)
	kit.call("slab_cut", "iz.copper.verd", -10.00, -6.95, 6.22, 6.36, -18.18, -1.82, false, false, true)
	kit.call("slab_cut", "iz.copper.verd",   6.95, 10.00, 6.22, 6.36, -18.18, -1.82, false, false, true)
	kit.call("bx", "iz.sand", Vector3(0.0, 6.00, -17.49), Vector3(14.6, 0.40, 1.38), false)
	kit.call("bx", "iz.sand", Vector3(0.0, 6.00,  -2.51), Vector3(14.6, 0.40, 1.38), false)
	kit.call("bx", "iz.copper.verd", Vector3(0.0, 6.29, -17.49), Vector3(14.6, 0.14, 1.38), false)
	kit.call("bx", "iz.copper.verd", Vector3(0.0, 6.29,  -2.51), Vector3(14.6, 0.14, 1.38), false)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			kit.call("bx", "iz.sand", Vector3(dcx + sx * 6.45, 6.02, dcz + sz * 7.025), Vector3(6.90, 0.36, 2.05), false)
			kit.call("bx", "iz.sand", Vector3(dcx + sx * 7.175, 6.04, dcz + sz * 6.25), Vector3(5.45, 0.42, 3.60), false)
			kit.call("bx", "iz.sand", Vector3(dcx + sx * 7.95, 6.06, dcz + sz * 5.525), Vector3(3.90, 0.38, 5.05), false)
			kit.call("bx", "iz.copper.verd", Vector3(dcx + sx * 7.175, 6.33, dcz + sz * 6.25), Vector3(5.40, 0.12, 3.55), false)

	# Octagonal Drum (`y = 5.8..8.3 m`) with 8 Mullioned Warm-Gold Clerestory Windows + Teal Frieze Ring!
	for oi in 8:
		var a0 := (float(oi) + 0.5) * TAU / 8.0
		var a1 := (float(oi + 1) + 0.5) * TAU / 8.0
		var p0 := Vector3(dcx + cos(a0) * dr, 5.8, dcz + sin(a0) * dr)
		var p1 := Vector3(dcx + cos(a1) * dr, 5.8, dcz + sin(a1) * dr)
		var pm := (p0 + p1) * 0.5
		var seg := (p1 - p0).length()
		var yaw := atan2(p1.x - p0.x, p1.z - p0.z) - PI * 0.5
		kit.call("bx_rot", "iz.sand", Vector3(pm.x, 6.25, pm.z), Vector3(seg + 0.42, 0.90, 0.62), Vector3(0, yaw, 0), false)
		kit.call("bx_rot", "iz.teal", Vector3(pm.x, 6.32, pm.z), Vector3(seg - 0.10, 0.24, 0.68), Vector3(0, yaw, 0), false)
		kit.call("bx_rot", "iz.sand", Vector3(pm.x, 8.00, pm.z), Vector3(seg + 0.44, 0.72, 0.64), Vector3(0, yaw, 0), false)
		kit.call("bx_rot", "iz.orange", Vector3(pm.x, 8.42, pm.z), Vector3(seg + 0.54, 0.20, 0.74), Vector3(0, yaw, 0), false)
		kit.call("bx_rot", "iz.glow.win", Vector3(pm.x, 7.18, pm.z), Vector3(seg * 0.62, 1.06, 0.14), Vector3(0, yaw, 0), false)
		var mdir := (p1 - p0).normalized()
		for mx: float in [-seg * 0.16, 0.0, seg * 0.16]:
			kit.call("bx_rot", "iz.trav", Vector3(pm.x, 7.18, pm.z) + mdir * mx, Vector3(0.11, 1.10, 0.44), Vector3(0, yaw, 0), false)
		kit.call("bx_rot", "iz.trav", Vector3(pm.x, 7.18, pm.z), Vector3(seg * 0.60, 0.09, 0.40), Vector3(0, yaw, 0), false)
		for sx_m: float in [-1.0, 1.0]:
			kit.call("bx_rot", "iz.trav", Vector3(pm.x, 7.18, pm.z) + mdir * (sx_m * seg * 0.40), Vector3(seg * 0.28, 1.14, 0.56), Vector3(0, yaw, 0), false)

	# 16 SOLID CURVED VERDIGRIS-COPPER DOME SHELL SEGMENTS & STANDING-SEAM RIBS (`y = 8.45 -> +11.95 m`)!
	var tiers := 5
	for ti in tiers:
		var t0 := float(ti) / float(tiers)
		var t1 := float(ti + 1) / float(tiers)
		var r0 := lerpf(dr, 1.65, sin(t0 * PI * 0.5))
		var r1 := lerpf(dr, 1.65, sin(t1 * PI * 0.5))
		var y0 := 8.45 + 3.55 * sin(t0 * PI * 0.5)
		var y1 := 8.45 + 3.55 * sin(t1 * PI * 0.5)
		var rm := (r0 + r1) * 0.5
		var ym := (y0 + y1) * 0.5
		var slope_len := Vector2(r0 - r1, y1 - y0).length() + 0.18
		var tilt := atan2(r0 - r1, y1 - y0)
		for si in 16:
			var a0 := float(si) * TAU / 16.0
			var a1 := float(si + 1) * TAU / 16.0
			var am := (a0 + a1) * 0.5
			var chord := 2.0 * rm * sin(PI / 16.0) + 0.24
			var sc := Vector3(dcx + cos(am) * rm, ym, dcz + sin(am) * rm)
			var out_v := Vector3(cos(am), 0.0, sin(am))
			var side_v := Vector3(-sin(am), 0.0, cos(am))
			var up_v := (Vector3.UP * cos(tilt) - out_v * sin(tilt)).normalized()
			var norm_v := side_v.cross(up_v).normalized()
			var k_ref: RefCounted = kit.get("k")
			k_ref.call("push", Transform3D(Basis(side_v, up_v, norm_v), sc))
			k_ref.call("bx", "iz.copper.verd", -chord * 0.5, -slope_len * 0.5, -0.14, chord * 0.5, slope_len * 0.5, 0.14)
			k_ref.call("pop")
			var rp0 := Vector3(dcx + cos(a0) * (r0 + 0.14), y0, dcz + sin(a0) * (r0 + 0.14))
			var rp1 := Vector3(dcx + cos(a0) * (r1 + 0.14), y1, dcz + sin(a0) * (r1 + 0.14))
			kit.call("beam", "iz.copper.rib", rp0, rp1, 0.18, 0.24, false)

	# Sunlit Dome Lantern Oculus Cupola (`y = 11.95 -> +14.2 m`) + Gilt Imperial Sun-and-Orb Finial!
	kit.call("cyl", "iz.copper.rib", Vector3(dcx, 12.15, dcz), 1.95, 0.36, 16, false)
	for li in 8:
		var la := float(li) * TAU / 8.0
		kit.call("bx", "iz.trav", Vector3(dcx + cos(la) * 1.60, 12.85, dcz + sin(la) * 1.60), Vector3(0.24, 1.20, 0.24), false)
	kit.call("cyl", "iz.glow.elec", Vector3(dcx, 12.85, dcz), 1.38, 0.96, 16, false)
	kit.call("cyl", "iz.copper.verd", Vector3(dcx, 13.65, dcz), 1.85, 0.65, 16, false)
	kit.call("cyl", "iz.gilt", Vector3(dcx, 14.35, dcz), 0.18, 0.90, 12, false)
	kit.call("cyl", "iz.gilt", Vector3(dcx, 15.05, dcz), 0.44, 0.72, 16, false)
	kit.call("cyl", "iz.gilt", Vector3(dcx, 15.85, dcz), 0.08, 1.00, 10, false)

	# 6. HERO INTERIOR FURNISHINGS INSIDE AUDIENCE DOME!
	IzParts.add_electric_chandelier(kit, 12.15, 6.25, Vector2(0.0, -10.0))
	IzParts.add_legate_throne_dais(kit, Vector3(0.0, 0.6, -14.2), 0.0)
	# Continuous carved Imperial entablature frieze across north throne wall + twin glowing bronze tripod braziers!
	IzParts.add_izani_frieze(kit, Vector3(0.0, 4.95, -17.68), 16.4, true, 1.0)
	IzParts.add_room_trim(kit, Vector3(-9.7, 0, -17.70), Vector3(9.7, 0, -17.70), 0.6, 5.8, "iz.trav", "iz.teal", 1.0, [[-1.65, 1.65]])
	for sx: float in [-2.6, 2.6]:
		kit.call("cyl", "iz.bronze", Vector3(sx, 1.08, -12.6), 0.16, 0.96, 12, true)
		kit.call("cyl", "iz.gilt",   Vector3(sx, 1.62, -12.6), 0.34, 0.22, 14, false)
		kit.call("cyl", "iz.glow.flame", Vector3(sx, 1.76, -12.6), 0.22, 0.10, 12, false)
	# Carved travertine & crimson velvet petitioner benches + flush wall dado split around side arches!
	for sx: float in [-9.2, 9.2]:
		var wx := -9.74 if sx < 0.0 else 9.74
		IzParts.add_room_trim(kit, Vector3(wx, 0, -17.6), Vector3(wx, 0, -2.4), 0.6, 5.8, "iz.trav", "iz.teal", 1.0 if sx < 0 else -1.0, [[-12.35, -7.65]])
		kit.call("bx", "iz.trav", Vector3(sx, 0.88, -5.8), Vector3(0.76, 0.56, 3.20), true)
		kit.call("bx", "iz.crimson", Vector3(sx, 1.20, -5.8), Vector3(0.68, 0.08, 3.04), false)
	IzParts.add_vinzenda_lararium(kit, Vector3(-5.8, 0.6, -15.4), 0.36)
	kit.call("bx", "iz.marble", Vector3(5.8, 1.15, -15.4), Vector3(1.15, 1.10, 1.15), true)
	kit.call("bx", "iz.teal", Vector3(5.8, 1.15, -14.80), Vector3(0.76, 0.66, 0.04), false)
	kit.call("cyl", "iz.gilt", Vector3(5.8, 2.08, -15.4), 0.36, 0.64, 16, false)
	IzParts.add_sun_ray_lectern(kit, Vector3(3.4, 0.6, -9.8), -0.45)
	kit.call("bx", "iz.hardwood", Vector3(6.8, 1.95, -4.4), Vector3(0.72, 0.92, 0.18), false)
	kit.call("bx", "iz.brass", Vector3(6.8, 1.95, -4.29), Vector3(0.56, 0.72, 0.05), false)
	kit.call("bx", "iz.orange", Vector3(6.8, 2.02, -4.22), Vector3(0.10, 0.30, 0.12), false)
	kit.call("cyl", "iz.glow.elec", Vector3(6.8, 2.28, -4.24), 0.06, 0.08, 10, false)

	# 7. West Diplomatic Banquet Klinae Aisle (`banquet_klinae_west`: X in [-18, -10], Z in [-18, +4])
	var kl_zs := [-12.0, -8.5, -5.0, -1.5]
	for ki in kl_zs.size():
		IzParts.add_banquet_klinae(kit, Vector3(-15.5, 0.6, float(kl_zs[ki])), PI * 0.5, ki)
	kit.call("bx", "iz.rug", Vector3(-13.8, 0.614, -7.0), Vector3(4.6, 0.02, 16.5), false)
	IzParts.add_room_trim(kit, Vector3(-17.72, 0, -17.6), Vector3(-17.72, 0, 3.6), 0.6, 3.85, "iz.trav", "iz.mahogany", 1.0, [[-8.65, -5.35]])
	IzParts.add_room_trim(kit, Vector3(-10.28, 0, -17.6), Vector3(-10.28, 0, 3.6), 0.6, 3.85, "iz.trav", "iz.mahogany", -1.0, [[-12.35, -7.65], [-0.55, 2.55]])
	IzParts.add_arch_banner(kit, Vector3(-17.70, 2.18, -10.95), Vector3(1, 0, 0), "iz.crimson", "sun")
	IzParts.add_arch_banner(kit, Vector3(-17.70, 2.18,  -2.8), Vector3(1, 0, 0), "iz.silk.teal", "sun")
	IzParts.add_arch_banner(kit, Vector3(-10.30, 2.18,  -2.8), Vector3(-1, 0, 0), "iz.banner.o", "sun")
	IzParts.add_electric_sconce(kit, Vector3(-10.30, 2.55, -6.2), Vector3(-1, 0, 0), 1.0)
	# North-wall mahogany diplomatic banquet credenza generously dressed with gilt amphorae, stacked platters & glowing candelabra + framed tapestry!
	kit.call("bx", "iz.mahogany", Vector3(-14.0, 1.06, -17.1), Vector3(4.2, 0.92, 0.88), true)
	kit.call("bx", "iz.marble", Vector3(-14.0, 1.54, -17.1), Vector3(4.3, 0.06, 0.96), false)
	for ax_c: float in [-15.5, -14.7, -13.3, -12.5]:
		kit.call("cyl", "iz.gilt" if int(absf(ax_c * 10.0)) % 2 == 1 else "iz.celadon", Vector3(ax_c, 1.82, -17.1), 0.14, 0.46, 12, false)
	kit.call("cyl", "iz.steel", Vector3(-14.0, 1.62, -17.0), 0.28, 0.05, 14, false)
	kit.call("cyl", "iz.orange", Vector3(-14.0, 1.72, -17.0), 0.16, 0.14, 12, false)
	for cx_c: float in [-15.85, -12.15]:
		kit.call("cyl", "iz.bronze", Vector3(cx_c, 1.78, -17.05), 0.05, 0.36, 10, false)
		kit.call("cyl", "iz.glow.flame", Vector3(cx_c, 2.04, -17.05), 0.035, 0.10, 8, false)
	IzParts.add_sun_orb_medallion(kit, Vector3(-14.0, 2.80, -17.68), 0.56, Vector3(0, 0, 1))
	IzParts.add_izani_frieze(kit, Vector3(-14.0, 2.15, -17.68), 3.6, true, 1.0)
	# East-wall mahogany wine-service sideboard & glowing candelabrum dressing the right corridor wall cleanly between arches (`z = -4.2`)!
	kit.call("bx", "iz.mahogany", Vector3(-10.72, 1.04, -4.2), Vector3(0.76, 0.88, 2.60), true)
	kit.call("bx", "iz.marble",   Vector3(-10.72, 1.50, -4.2), Vector3(0.82, 0.05, 2.68), false)
	kit.call("cyl", "iz.gilt",    Vector3(-10.72, 1.74, -4.8), 0.11, 0.40, 12, false)
	kit.call("cyl", "iz.celadon", Vector3(-10.72, 1.72, -3.6), 0.12, 0.36, 12, false)
	kit.call("cyl", "iz.steel",   Vector3(-10.72, 1.56, -4.2), 0.22, 0.04, 14, false)
	kit.call("cyl", "iz.bronze",  Vector3(-10.72, 1.72, -5.25), 0.04, 0.32, 8, false)
	kit.call("cyl", "iz.glow.flame", Vector3(-10.72, 1.94, -5.25), 0.03, 0.09, 8, false)
	IzParts.add_ceiling_lantern(kit, 3.85, Vector2(-14.0, -7.0), "diplomat", 0.72)
	IzParts.add_electric_sconce(kit, Vector3(-17.6, 2.45, -9.35), Vector3(1, 0, 0), 1.0)
	IzParts.add_electric_sconce(kit, Vector3(-17.6, 2.6,  0.5),  Vector3(1, 0, 0), 1.0)

	# 8. East Clockwork Diplomatic Gift Vitrine Gallery (`clockwork_vitrine_east`: X in [+10, +18], Z in [-18, +4])
	kit.call("bx", "iz.rug.teal", Vector3(14.0, 0.614, -7.0), Vector3(4.6, 0.02, 16.5), false)
	IzParts.add_room_trim(kit, Vector3(10.28, 0, -17.6), Vector3(10.28, 0, 3.6), 0.6, 3.85, "iz.trav", "iz.teal", 1.0, [[-12.35, -7.65], [-0.55, 2.55]])
	IzParts.add_room_trim(kit, Vector3(17.72, 0, -17.6), Vector3(17.72, 0, 3.6), 0.6, 3.85, "iz.trav", "iz.teal", -1.0, [[-8.65, -5.35]])
	IzParts.add_arch_banner(kit, Vector3(10.30, 2.15, -14.8), Vector3(1, 0, 0), "iz.silk.teal", "goldanda")
	IzParts.add_arch_banner(kit, Vector3(10.30, 2.15,  -2.95), Vector3(1, 0, 0), "iz.banner.o", "sun")
	IzParts.add_ceiling_lantern(kit, 3.85, Vector2(14.0, -7.0), "diplomat", 0.72)
	IzParts.add_sun_orb_medallion(kit, Vector3(14.0, 2.45, -17.68), 0.72, Vector3(0, 0, 1))
	IzParts.add_izani_frieze(kit, Vector3(14.0, 1.35, -17.70), 4.6, true, 1.0)
	for vi in 3:
		var vz := -13.0 + float(vi) * 6.0
		kit.call("glass_vitrine", "iz.mahogany", "iz.brass", "iz.glass.clear", Vector3(15.6, 0.6, vz), 1.32, 1.32, 0.92, 1.24, true)
		kit.call("bx", "iz.crimson", Vector3(15.6, 1.60, vz), Vector3(0.84, 0.08, 0.84), false)
		kit.call("bx", "iz.gilt", Vector3(14.92, 1.38, vz), Vector3(0.03, 0.16, 0.42), false)
		if vi == 0:
			# Exhibit 1: Intricate Interlocked Brass Clockwork Gear Train & Escapement Pendulum!
			kit.call("bx", "iz.bronze", Vector3(15.6, 1.72, vz), Vector3(0.56, 0.08, 0.56), false)
			for gx: float in [-0.22, 0.22]:
				kit.call("bx", "iz.brass", Vector3(15.6, 2.12, vz + gx), Vector3(0.08, 0.74, 0.06), false)
			kit.call("hcyl", "iz.gilt", Vector3(15.6, 2.22, vz - 0.04), 0.28, 0.05, "x", 16, false)
			kit.call("hcyl", "iz.copper.warm", Vector3(15.6, 1.96, vz + 0.18), 0.16, 0.06, "x", 12, false)
			kit.call("hcyl", "iz.steel", Vector3(15.6, 2.40, vz + 0.14), 0.12, 0.06, "x", 10, false)
			kit.call("bx", "iz.iron", Vector3(15.6, 2.22, vz - 0.04), Vector3(0.08, 0.52, 0.04), false)
			kit.call("bx", "iz.iron", Vector3(15.6, 2.22, vz - 0.04), Vector3(0.08, 0.04, 0.52), false)
			kit.call("cyl", "iz.brass", Vector3(15.6, 1.88, vz - 0.12), 0.015, 0.36, 6, false)
			kit.call("cyl", "iz.gilt",  Vector3(15.6, 1.74, vz - 0.12), 0.09, 0.06, 12, false)
		elif vi == 1:
			# Exhibit 2: Multi-Ring Tilted Brass Planetary Orrery / Astrolabe!
			kit.call("cyl", "iz.bronze", Vector3(15.6, 1.78, vz), 0.14, 0.24, 12, false)
			var oc := Vector3(15.6, 2.18, vz)
			kit.call("cyl", "iz.gilt", oc, 0.10, 0.16, 12, false)
			for ring_i in 3:
				var rr := 0.34 - float(ring_i) * 0.05
				var bb := Basis.from_euler(Vector3(0.45 * float(ring_i), 0.65 * float(ring_i), 0.55))
				for si in 10:
					var a0 := float(si) * TAU / 10.0; var a1 := float(si + 1) * TAU / 10.0
					kit.call("beam", "iz.gilt" if ring_i == 0 else "iz.brass",
						oc + bb * Vector3(cos(a0) * rr, sin(a0) * rr, 0),
						oc + bb * Vector3(cos(a1) * rr, sin(a1) * rr, 0), 0.024, 0.024, false)
			kit.call("cyl", "iz.teal", oc + Vector3(0.24, 0.16, 0.08), 0.06, 0.10, 10, false)
		else:
			# Exhibit 3: Fluted Crater Alabaster Imperial Amphora w/ Curved Gilt Handles & Wax-Sealed Decree!
			kit.call("cyl", "iz.bronze", Vector3(15.6, 1.70, vz), 0.16, 0.12, 14, false)
			kit.call("cyl", "iz.alabaster", Vector3(15.6, 2.02, vz), 0.24, 0.48, 16, false)
			kit.call("cyl", "iz.alabaster", Vector3(15.6, 2.34, vz), 0.11, 0.22, 14, false)
			kit.call("cyl", "iz.gilt", Vector3(15.6, 2.46, vz), 0.16, 0.06, 14, false)
			kit.call("cyl", "iz.orange", Vector3(15.6, 2.02, vz), 0.25, 0.08, 16, false)
			for sz_h: float in [-0.26, 0.26]:
				kit.call("beam", "iz.gilt", Vector3(15.6, 2.12, vz + sz_h * 0.8), Vector3(15.6, 2.36, vz + sz_h), 0.035, 0.035, false)
				kit.call("beam", "iz.gilt", Vector3(15.6, 2.36, vz + sz_h), Vector3(15.6, 2.42, vz + sz_h * 0.5), 0.035, 0.035, false)
			kit.call("hcyl", "iz.parch", Vector3(15.32, 1.70, vz + 0.22), 0.04, 0.36, "z", 10, false)
	# Wall sconces strictly positioned on SOLID WALL BAYS BETWEEN vitrines (z = -16, -10, -4, +2 -> ZERO vitrine clipping!)
	for sz_s: float in [-16.0, -10.0, -4.0, 2.0]:
		IzParts.add_electric_sconce(kit, Vector3(17.64, 2.6, sz_s), Vector3(-1, 0, 0), 1.0)
	IzParts.add_electric_sconce(kit, Vector3(10.35, 2.6, -12.0), Vector3(1, 0, 0), 1.0)
	IzParts.add_electric_sconce(kit, Vector3(10.35, 2.6, -1.5),  Vector3(1, 0, 0), 1.0)

	# 9. Interactive Prompts (3 hero gadgets in Z3!)
	z.call("u", "vinzenda_bust_lararium", Vector3(-5.5, 2.1, -14.8),
		"Inspect Emperor Vinzenda IX Lararium & Victory Laurel", func() -> void: h.call("action_vinzenda_lararium"), "use")
	z.call("u", "sun_ray_lectern", Vector3(3.4, 1.8, -9.8),
		"Read Art Deco Sun-Ray Treaty Lectern", func() -> void: h.call("action_sun_ray_lectern"), "use")
	z.call("u", "dome_chandelier_switch", Vector3(6.8, 1.9, -4.3),
		"Throw Audience Dome Electric Chandelier Breaker", func() -> void: h.call("action_electric_breaker", "audience"), "use")

	# 10. Golden Electric Chandelier & Aisle Lights (4 lights in Z3 — warm golden hierarchy!)
	var l1: OmniLight3D = z.call("lamp", Vector3(0.0, 9.2, -10.0), Color(1.00, 0.80, 0.48), 7.8, 24.0, false)
	var l2: OmniLight3D = z.call("lamp", Vector3(0.0, 5.2, -9.5),  Color(1.00, 0.78, 0.46), 7.4, 22.0, false)
	var l3: OmniLight3D = z.call("lamp", Vector3(-14.0, 2.9, -7.0), Color(1.00, 0.78, 0.46), 6.6, 18.0, false)
	var l4: OmniLight3D = z.call("lamp", Vector3(14.0, 2.9, -7.0),  Color(1.00, 0.80, 0.50), 6.8, 18.0, false)
	z.call("lights_too", l2, ["iz_forecourt", "iz_bourse", "iz_solar_chapel"])
	z.call("lights_too", l3, ["iz_bourse"])
	z.call("lights_too", l4, ["iz_solar_chapel"])
	z.set_meta("elec_lights", [l1, l2, l3, l4])
