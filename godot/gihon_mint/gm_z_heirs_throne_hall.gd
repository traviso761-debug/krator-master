extends RefCounted
## ZONE V: heirs_throne_hall — Ceremonial Carved-Cedar Inner Screen Loggia (`heir_inner_screen`)
## & Sultan's Heir's Sovereign Throne Audience Hall (+2.4 m elevated marble terrace, 11.2 m domed nave,
## crimson/saffron/turquoise silk hangings, prismatic moonglass lancets, turquoise bannai dome!).
## Split cleanly across z = 0.0 with solid wall-core poche plugs & foundation poche below!

const Parts := preload("res://gihon_mint/gm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Elevated +2.40 m Calacatta Marble Terrace Slab & Solid Foundation Poche (split across z=0.0!)
	k.call("slab_cut", "gm.marble",   18.0, 44.0,  1.90, 2.40, -14.0, 14.0, true,  false, true, -0.04)
	k.call("slab_cut", "gm.marble.w", 18.0, 44.0,  0.00, 1.88, -14.0, 14.0, true,  false, true,  0.0)
	k.call("slab_cut", "gm.poche",    18.0, 44.0, -7.40,-0.02, -14.0, 14.0, false, false, true,  0.0)

	# ---- 2. Imperial Crimson, Marble & Turquoise Perimeter Walls (single-owner boundaries!)
	# West Imperial Pishtaq Facade facing Parade Court (x = +18.0, z: -14 -> +14, y: 2.4..7.1, h = 4.7!)
	k.call("wall", "gm.marble.w", Vector3(18.0, 2.4, -14.0), Vector3(18.0, 2.4, 14.0), 4.70, 0.76, [
		{"u": 14.0, "w": 4.20, "y": -0.02, "h": 4.22, "orders": 1, "head": "point"}, # z=0 grand portal!
	])
	# Dressed marble retaining terrace base below +2.36 m flanking grand stairs (non-coplanar with +2.40 floor!)
	k.call("bx", "gm.marble.w", Vector3(17.95, 1.18, -11.0), Vector3(0.84, 2.36, 6.20), true)
	k.call("bx", "gm.marble.w", Vector3(17.95, 1.18,  11.0), Vector3(0.84, 2.36, 6.20), true)
	# Ornate exterior palace facade: crimson pishtaq frame, turquoise kashi panels & Solar-Fifth seal!
	k.call("bx", "gm.crimson.w", Vector3(17.54, 6.80,  0.0), Vector3(0.24, 1.65, 6.40), false)
	k.call("bx", "gm.muqarnas",  Vector3(17.46, 7.65,  0.0), Vector3(0.32, 0.42, 6.80), false)
	Parts.solar_fifth_seal(k, Vector3(17.38, 6.85, 0.0), "x", 0.65, -1.0)
	for ez: float in [-11.5, -5.5, 5.5, 11.5]:
		k.call("bx", "gm.kashi",   Vector3(17.56, 4.75, ez), Vector3(0.18, 4.30, 1.85), false)
		k.call("bx", "gm.marble",  Vector3(17.54, 4.75, ez + 1.45), Vector3(0.30, 4.70, 0.50), false)
	# Inner Screen Wall dividing Loggia & Sovereign Throne Hall (x = +24.0, z: -14 -> +14, h = 11.2!)
	# Includes TWO open flanking arched bays behind the pierced cedar mashrabiya lattice so golden Throne Hall light streams straight through!
	k.call("wall", "gm.marble", Vector3(24.0, 2.4, -14.0), Vector3(24.0, 2.4, 14.0), 11.20, 0.72, [
		{"u": 10.35, "w": 3.05, "y":  0.88, "h": 3.42, "orders": 1, "head": "point"}, # north pierced mashrabiya opening!
		{"u": 14.00, "w": 3.40, "y": -0.02, "h": 4.22, "orders": 1, "head": "point"}, # z=0 carved lattice screen portal!
		{"u": 17.65, "w": 3.05, "y":  0.88, "h": 3.42, "orders": 1, "head": "point"}, # south pierced mashrabiya opening!
	])
	# Animated Carved Cedar Lattice Inner Screen (`heir_inner_screen`)!
	var screen_rig := Parts.carved_lattice_screen(k, z, 23.45, 2.40, 0.0, lmask)
	z.set_meta("screen_rig", screen_rig)
	# Chamberlain's carved white-marble & gilt lectern + paired crimson velvet stanchions inside Loggia!
	k.call("bx",  "gm.marble.w",  Vector3(20.5, 2.94, -3.4), Vector3(0.76, 1.08, 0.68), true)
	k.call("bx",  "gm.gold.m",    Vector3(20.5, 3.50, -3.4), Vector3(0.84, 0.08, 0.76), false)
	k.call("bx",  "gm.cedar",     Vector3(20.5, 3.60, -3.4), Vector3(0.74, 0.14, 0.66), false)
	k.call("bx",  "gm.parch",     Vector3(20.5, 3.69, -3.4), Vector3(0.56, 0.04, 0.46), false)
	for st_s: float in [-1.0, 1.0]:
		k.call("cyl", "gm.gold.m",    Vector3(22.4, 2.92, st_s * 2.1), 0.10, 1.04, 8, false)
		k.call("cyl", "gm.gold.m",    Vector3(22.4, 2.92, st_s * 5.2), 0.10, 1.04, 8, false)
		k.call("bx",  "gm.silk.crim", Vector3(22.4, 3.22, st_s * 3.65), Vector3(0.06, 0.08, 3.05), false) # velvet barrier rope!

	# East Throne Backdrop Wall (x = +44.0, z: -14 -> +14, h = 11.2)
	k.call("wall", "gm.marble.w", Vector3(44.0, 2.4, -14.0), Vector3(44.0, 2.4, 14.0), 11.20, 0.76, [])
	# North Wall dividing Zone V from Privy Council & Palace Grand Stair (z = -14.0, x: +18 -> +44)
	k.call("wall", "gm.marble.w", Vector3(18.0, 2.4, -14.0), Vector3(24.0, 2.4, -14.0), 4.70, 0.68, [
		{"u":  3.0, "w": 2.40, "y": -0.02, "h": 3.62, "orders": 1, "head": "point"}, # x=+21 -> palace_grand_stair
	])
	k.call("wall", "gm.marble.w", Vector3(24.0, 2.4, -14.0), Vector3(44.0, 2.4, -14.0), 11.20, 0.68, [
		{"u": 10.0, "w": 2.40, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"}, # x=+34 -> privy_council_study
	])
	# South Wall opening into Sunlit Chahar-Bagh Water-Court (z = +14.0, x: +18 -> +44) + Articulated South Exterior Facade!
	k.call("wall", "gm.marble.w", Vector3(18.0, 2.4,  14.0), Vector3(24.0, 2.4,  14.0), 4.70, 0.68, [
		{"u":  3.0, "w": 3.00, "y": -0.02, "h": 4.22, "orders": 1, "head": "point"}, # x=+21 -> chahar_bagh_garden
	])
	k.call("wall", "gm.marble.w", Vector3(24.0, 2.4,  14.0), Vector3(44.0, 2.4,  14.0), 11.20, 0.68, [
		{"u":  5.0, "w": 3.20, "y": -0.02, "h": 4.22, "orders": 1, "head": "point"}, # x=+29 -> chahar_bagh_garden
	])
	# Dress the South Exterior Wall of Throne Hall (z=+14.42) facing Chahar-Bagh Garden (15) & South Ramparts (17)!
	k.call("bx", "gm.kashi",    Vector3(34.0, 13.45, 14.44), Vector3(20.4, 0.44, 0.24), false) # high turquoise cornice!
	k.call("bx", "gm.kashi",    Vector3(34.0,  7.60, 14.42), Vector3(20.2, 0.36, 0.20), false) # mid turquoise stringcourse!
	for sx_f: float in [24.6, 32.8, 38.4, 43.4]:
		k.call("bx", "gm.marble", Vector3(sx_f, 8.00, 14.46), Vector3(0.56, 11.0, 0.26), false) # exterior pilasters!
	for nx_f: float in [35.6, 40.9]:
		k.call("bx", "gm.kashi",    Vector3(nx_f, 5.10, 14.40), Vector3(2.80, 3.60, 0.14), false) # blind turquoise garden niches!
		k.call("bx", "gm.muqarnas", Vector3(nx_f, 7.12, 14.44), Vector3(3.15, 0.44, 0.24), false)
		Parts.prismatic_window(k, Vector3(nx_f, 10.20, 14.44), "z", 2.8, 3.2, "gm.glass.prism") # upper palace clerestory windows!
	# Solid wall-core section-cut poche plugs right behind z = 0.0 E-W cut plane!
	# (Note: x=18 and x=24 have arched portals at z=0 -> cap strictly ABOVE doorway lintel y=6.62!)
	k.call("bx", "gm.poche", Vector3(18.0, 6.86, -0.10), Vector3(0.56, 0.44, 0.14), false)
	k.call("bx", "gm.poche", Vector3(24.0, 10.10, -0.10), Vector3(0.54, 6.92, 0.14), false)
	k.call("bx", "gm.poche", Vector3(44.0, 8.00, -0.10), Vector3(0.56, 11.12, 0.14), false)

	# ---- 3. SOARING TURQUOISE BANNAI DOME, OCTAGONAL SQUINCH DRUM & COFFERED CEILINGS (split at z=0.0!)
	# Loggia ceiling slab in luminous cream stucco with dark cedar coffer beams (breaks red-wood monotony!)
	k.call("slab_cut", "gm.stucco",  17.7, 24.3, 7.10, 7.60, -14.3, 14.3, true, false, true, 0.04)
	for cz_l: float in [-10.0, -5.0, 5.0, 10.0]:
		k.call("bx", "gm.beam", Vector3(21.0, 6.96, cz_l), Vector3(5.6, 0.24, 0.30), false)
	for cx_l: float in [19.4, 22.6]:
		k.call("slab_cut", "gm.beam", cx_l - 0.14, cx_l + 0.14, 6.84, 7.08, -13.6, 13.6, false, false, true, 0.0)
	# Southern upper terrace parapet above loggia south of sky_vestibule (z in [-4, +14])
	k.call("bx", "gm.marble", Vector3(18.2, 8.05, 5.0), Vector3(0.55, 0.90, 18.0), false)
	# Throne Hall grand vaulted ceiling at y = 13.6..14.15 (split cleanly across z=0.0!)
	k.call("slab_cut", "gm.stucco",  23.7, 44.3, 13.60, 14.15, -14.3, 14.3, true, false, true, 0.04)
	# Four massive inlaid Calacatta-marble & kashi squinch piers with carved tiered muqarnas capitals + recessed diagonal squinches!
	var sq_beam := BoxMesh.new(); sq_beam.size = Vector3(3.9, 0.56, 0.58)
	var sq_trim := BoxMesh.new(); sq_trim.size = Vector3(4.0, 0.12, 0.64)
	var sq_hood := BoxMesh.new(); sq_hood.size = Vector3(3.4, 0.68, 0.44)
	for px: float in [28.0, 40.0]:
		for pz: float in [-8.2, 8.2]:
			k.call("bx", "gm.marble.d", Vector3(px, 2.85, pz), Vector3(1.68, 0.90, 1.68), true)
			k.call("bx", "gm.marble",   Vector3(px, 7.65, pz), Vector3(1.30, 8.70, 1.30), true)
			k.call("bx", "gm.kashi",    Vector3(px, 7.65, pz), Vector3(1.38, 6.20, 0.56), false)
			# Sculpted 3-tier flared marble, gold & muqarnas corbel capital!
			k.call("bx", "gm.gold.m",   Vector3(px, 11.98, pz), Vector3(1.56, 0.18, 1.56), false)
			k.call("bx", "gm.muqarnas", Vector3(px, 12.34, pz), Vector3(1.86, 0.54, 1.86), false)
			k.call("bx", "gm.marble",   Vector3(px, 12.76, pz), Vector3(2.12, 0.30, 2.12), false)
			# True 45-degree diagonal corner squinch arch tucked cleanly inside pier corners (ZERO protruding tails!)
			var dx_in := 1.0 if px < 34.0 else -1.0
			var dz_in := 1.0 if pz < 0.0  else -1.0
			var sq_c := Vector3(px + dx_in * 1.48, 13.06, pz + dz_in * 1.48)
			var yaw_sq := PI * 0.25 if (dx_in * dz_in < 0.0) else -PI * 0.25
			Parts._dyn(z, sq_beam, Color(0.88, 0.85, 0.79), 0.42, 0.08, sq_c, Vector3(0, yaw_sq, 0), lmask)
			Parts._dyn(z, sq_trim, Color(0.86, 0.68, 0.26), 0.26, 0.88, sq_c + Vector3(0, -0.30, 0), Vector3(0, yaw_sq, 0), lmask)
			Parts._dyn(z, sq_hood, Color(0.14, 0.48, 0.54), 0.36, 0.22, sq_c + Vector3(-dx_in * 0.36, 0.16, -dz_in * 0.36), Vector3(0, yaw_sq, 0), lmask)
	# Structural arches spanning CLEANLY between piers (ZERO boxy tails jutting past piers!)
	for az: float in [-8.2, 8.2]:
		k.call("bx", "gm.marble",   Vector3(34.0, 13.18, az), Vector3(13.2, 0.72, 0.82), false)
		k.call("bx", "gm.gold.m",   Vector3(34.0, 12.78, az), Vector3(13.3, 0.12, 0.90), false)
	for ax: float in [28.0, 40.0]:
		k.call("slab_cut", "gm.marble", ax - 0.41, ax + 0.41, 12.82, 13.54, -8.9, 8.9, false, false, true, 0.0)
		k.call("slab_cut", "gm.gold.m", ax - 0.45, ax + 0.45, 12.70, 12.80, -8.9, 8.9, false, false, true, 0.0)
	# True OPEN Hollow Octagonal Transitional Drum Ring framing (NOT plugging!) the soaring Turquoise Bannai Dome!
	var dr_seg := BoxMesh.new(); dr_seg.size = Vector3(4.90, 0.44, 0.46)
	var dr_gld := BoxMesh.new(); dr_gld.size = Vector3(4.96, 0.10, 0.54)
	for di in 8:
		var da := TAU * float(di) / 8.0 + PI / 8.0
		var dp := Vector3(34.0 + sin(da) * 5.65, 13.12, cos(da) * 5.65)
		Parts._dyn(z, dr_seg, Color(0.14, 0.48, 0.54), 0.36, 0.24, dp, Vector3(0, da, 0), lmask)
		Parts._dyn(z, dr_gld, Color(0.88, 0.68, 0.26), 0.26, 0.90, dp + Vector3(0, -0.24, 0), Vector3(0, da, 0), lmask)
	# Stepped circular turquoise-and-gold dome oculus soffit (100% open & visible from floor!)
	k.call("cyl", "gm.kashi",    Vector3(34.0, 13.38, 0.0), 5.65, 0.22, 24, false)
	k.call("cyl", "gm.bannai",   Vector3(34.0, 13.48, 0.0), 5.05, 0.18, 24, false)
	k.call("cyl", "gm.gold.m",   Vector3(34.0, 13.53, 0.0), 2.35, 0.12, 16, false)
	k.call("cyl", "gm.glow.arc", Vector3(34.0, 13.56, 0.0), 1.85, 0.10, 16, false)
	# Exterior Turquoise Bannai Imperial Dome towering over Gihon's skyline!
	k.call("cyl", "gm.kashi", Vector3(34.0, 15.10, 0.0), 6.40, 2.00, 20, false)
	var dome_prof: Array[Vector2] = [
		Vector2(6.35, 0.0), Vector2(6.65, 1.4), Vector2(5.90, 3.3),
		Vector2(4.20, 5.1), Vector2(1.85, 6.4), Vector2(0.45, 7.1),
	]
	k.call("lathe_at", "gm.bannai", Vector2(34.0, 0.0), dome_prof, 24, 16.05)
	k.call("cyl", "gm.gold.m", Vector3(34.0, 24.15, 0.0), 0.18, 2.20, 10, false)

	# ---- 4. IMPERIAL SILK HANGINGS, PRISMATIC MOONGLASS LANCETS, THRONE DIWAN & DIVANS!
	# Crimson & Saffron Persian Carpet Processional Runner from Loggia through Portal to Throne Dais!
	k.call("bx", "gm.rug",      Vector3(21.0, 2.416, 0.0), Vector3(5.4, 0.024, 3.60), false)
	k.call("bx", "gm.silk.saff",Vector3(21.0, 2.432, 0.0), Vector3(5.0, 0.012, 0.44), false)
	k.call("bx", "gm.rug",      Vector3(31.2, 2.416, 0.0), Vector3(13.2, 0.024, 4.40), false)
	k.call("bx", "gm.silk.saff",Vector3(31.2, 2.432, 0.0), Vector3(12.6, 0.014, 0.55), false)
	# HERO: Sultan's Heir's Turquoise-and-Gilt Sovereign Throne Diwan at (39.0, 2.4, 0.0) (includes flanking Persian braziers!)
	Parts.heir_throne_diwan(k, Vector3(39.0, 2.40, 0.0), z, lmask)
	# Pair of ornate Persian tripod gilt incense braziers framing the nave entrance carpet!
	Parts.persian_brazier(k, Vector3(29.8, 2.40, -4.8), 1.05, z, lmask)
	Parts.persian_brazier(k, Vector3(29.8, 2.40,  4.8), 1.05, z, lmask)
	# Continuous carved cedar & gilded wainscot dado across ENTIRE East wall + regal crimson/gold throne tapestry backdrop!
	k.call("bx", "gm.cedar",     Vector3(43.52, 3.12, 0.0), Vector3(0.16, 1.44, 27.0), false)
	k.call("bx", "gm.gold.m",    Vector3(43.46, 3.88, 0.0), Vector3(0.20, 0.12, 27.0), false)
	k.call("bx", "gm.silk.crim", Vector3(43.46, 5.75, 0.0), Vector3(0.10, 3.65,  4.80), false) # sovereign tapestry backdrop!
	k.call("bx", "gm.gold.m",    Vector3(43.42, 7.62, 0.0), Vector3(0.14, 0.16,  5.05), false)
	k.call("bx", "gm.kashi",     Vector3(43.50, 7.82, 0.0), Vector3(0.14, 0.36, 27.0), false)
	# Crimson, Saffron & Turquoise Silk Tapestry Banners flanking East, North & South walls!
	for sz: float in [-9.8, -5.8, 5.8, 9.8]:
		k.call("bx", "gm.pietra",     Vector3(43.52, 5.40, sz), Vector3(0.14, 4.40, 2.60), false)
		k.call("bx", "gm.silk.crim" if absf(sz) > 7.5 else "gm.silk.teal", Vector3(43.44, 5.55, sz), Vector3(0.08, 3.60, 1.85), false)
		k.call("bx", "gm.gold.m",     Vector3(43.40, 7.45, sz), Vector3(0.14, 0.18, 2.25), false)
	# High Prismatic Moonglass & Opal Clerestory Windows (4x3 tracery!) casting colored shafts!
	for wz: float in [-7.5, 0.0, 7.5]:
		Parts.prismatic_window(k, Vector3(43.50, 10.20, wz), "x", 3.6, 3.8, "gm.glass.prism")
	for wx: float in [29.0, 39.0]:
		Parts.prismatic_window(k, Vector3(wx, 10.20, -13.52), "z", 3.6, 3.6, "gm.glass.prism")
		Parts.prismatic_window(k, Vector3(wx, 10.20,  13.52), "z", 3.6, 3.6, "gm.glass.prism")
	# Four Carved Cedar & Crimson/Saffron Silk Courtier Divan Benches (matching divan_n1/n2 & divan_s1/s2!)
	Parts.palace_bench(k, Vector3(33.2, 2.40, -11.0), 2.8, true,  1.0, "gm.silk.crim")
	Parts.palace_bench(k, Vector3(36.4, 2.40, -11.0), 2.8, true,  1.0, "gm.silk.saff")
	Parts.palace_bench(k, Vector3(33.2, 2.40,  11.0), 2.8, true, -1.0, "gm.silk.teal")
	Parts.palace_bench(k, Vector3(36.4, 2.40,  11.0), 2.8, true, -1.0, "gm.silk.crim")
	# Hanging gilded palace chandeliers
	for lx: float in [28.0, 34.0, 39.0]:
		Parts.hanging_lantern(k, Vector3(lx, 7.80, -4.5), 13.60, "gm.glow.lamp")
		Parts.hanging_lantern(k, Vector3(lx, 7.80,  4.5), 13.60, "gm.glow.lamp")
	Parts.hanging_lantern(k, Vector3(21.0, 5.45, -4.5), 7.10, "gm.glow.lamp")
	Parts.hanging_lantern(k, Vector3(21.0, 5.45,  4.5), 7.10, "gm.glow.lamp")

	# ---- 5. Regal Palace Lighting: Prismatic Opal Clerestory + Warm Golden Throne Chandeliers (9 total!)
	z.call("lamp", Vector3(34.0, 11.40,  0.0), Color(0.76, 0.94, 0.98), 4.8, 22.0, true)  # Turquoise Dome Oculus Glow!
	z.call("lamp", Vector3(38.5,  6.80,  0.0), Color(1.00, 0.78, 0.36), 4.6, 18.0, true)  # Heir's Sovereign Throne Key!
	z.call("lamp", Vector3(31.0,  6.80, -4.5), Color(1.00, 0.74, 0.36), 3.0, 16.0, false)
	z.call("lamp", Vector3(31.0,  6.80,  4.5), Color(1.00, 0.74, 0.36), 3.0, 16.0, false)
	z.call("lamp", Vector3(39.0,  9.20, -6.5), Color(0.56, 0.88, 0.96), 2.4, 15.0, false) # Prismatic Transom North
	z.call("lamp", Vector3(39.0,  9.20,  6.5), Color(0.96, 0.72, 0.42), 2.4, 15.0, false) # Prismatic Transom South
	z.call("lamp", Vector3(21.0,  4.90,  0.0), Color(1.00, 0.86, 0.58), 3.2, 14.0, true)  # Inner Screen Loggia!
	z.call("lamp", Vector3(21.0,  4.90, -8.5), Color(1.00, 0.76, 0.42), 2.2, 12.0, false)
	z.call("lamp", Vector3(21.0,  4.90,  8.5), Color(1.00, 0.76, 0.42), 2.2, 12.0, false)

	# ---- 6. Interactive Prompts (Role-Flag Aware Inner Screen & Heir's Sovereign Diwan!)
	z.call("u", "heir_inner_screen", Vector3(22.4, 3.8, 0.0), "Present Credentials at Heir's Carved Inner Screen", func() -> void:
		host.call("action_heir_inner_screen")
	)
	z.call("u", "heir_throne_diwan", Vector3(37.6, 3.9, 0.0), "Inspect Sultan's Heir's Sovereign Audience Diwan", func() -> void:
		host.call("action_heir_audience")
	)
