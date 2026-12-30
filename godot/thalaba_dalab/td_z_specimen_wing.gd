extends RefCounted
## ZONE VIII: specimen_wing — Backstage Subterranean Flue Tunnel, Reagent Maintenance Stair,
## The Unmentioned Conditioning & Skinchanger Hall (directly below Grafting Rotunda, 0.70 m slab!),
## Vaulted dark-stone ribs with bolted iron-cage clinical lanterns (ZERO floating office bar!),
## Confiscated Travelers' Boot Rack (#11 brass tag!), Skinchanger's Disguise Mirror,
## and the chillingly warm dark-cedar Servants' Herb-Tea Closet!

const Parts := preload("res://thalaba_dalab/td_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# ---- 1. Subterranean Floors at y = -3.60 m & Flush Bedrock Poche (split across x=-19.01/-18.99!)
	# West [-34,-19.01] (cx=-26.505, sx=14.99); East [-18.99,-8] (cx=-13.495, sx=10.99); sz=18.60 carries under z=14 & z=32 walls!
	k.call("bx", "td.scrub",      Vector3(-26.505, -3.85, 23.0), Vector3(14.99, 0.50, 18.60), true)
	k.call("bx", "td.scrub",      Vector3(-13.495, -3.85, 23.0), Vector3(10.99, 0.50, 18.60), true)
	k.call("bx", "td.andesite.d", Vector3( -6.00,  -3.85, 17.0), Vector3( 4.00, 0.50, 10.0), true)
	k.call("bx", "td.andesite.d", Vector3( 11.00,  -3.85, 16.0), Vector3(30.00, 0.50,  4.0), true)
	k.call("bx", "td.andesite.d", Vector3( 27.75,  -3.85,  1.0), Vector3( 3.50, 0.50, 34.0), true)
	# Solid bedrock earth poche flush under floor bottom (top = -4.11 down to -7.11, split on x=-19.02/-18.98!)
	k.call("bx", "td.poche", Vector3(-26.51, -5.61, 23.0), Vector3(14.98, 3.00, 20.0), false)
	k.call("bx", "td.poche", Vector3(-13.49, -5.61, 23.0), Vector3(10.98, 3.00, 20.0), false)
	k.call("bx", "td.poche", Vector3(-26.51, -1.99, 32.60), Vector3(14.98, 4.18, 0.76), false)
	k.call("bx", "td.poche", Vector3(-13.49, -1.99, 32.60), Vector3(10.98, 4.18, 0.76), false)
	k.call("bx", "td.poche", Vector3(-26.51, -3.505, 36.86), Vector3(14.98, 7.21, 7.68), false)
	k.call("bx", "td.poche", Vector3(-13.49, -3.505, 36.86), Vector3(10.98, 7.21, 7.68), false)

	# ---- 2. Vault Service & Flue Passage (`north_flue_link`: x:[26,29.5], z:[-16,18], y:-3.6..-0.7)
	k.call("wall", "td.andesite", Vector3(26.0, -3.6, -16.0), Vector3(26.0, -3.6, 14.0), 2.9, 0.40, [])
	k.call("bx",   "td.andesite", Vector3(26.0, -2.15, 14.0), Vector3(0.56, 2.95, 0.56), true)  # seals L-corner cleanly!
	k.call("wall", "td.andesite", Vector3(29.5, -3.6, -16.0), Vector3(29.5, -3.6, 18.0), 2.9, 0.40, [])
	k.call("wall", "td.andesite", Vector3(26.0, -3.6,  18.0), Vector3(29.5, -3.6, 18.0), 2.9, 0.40, [])
	k.call("bx", "td.andesite.d", Vector3(27.75, -0.52, 1.0), Vector3(3.96, 0.34, 34.4), true)

	# ---- 3. Under-Bed Charcoal Flue Tunnel (`east_flue_tunnel`: x:[-4,26], z:[14,18], y:-3.6..-0.7)
	k.call("wall", "td.andesite", Vector3(-4.0, -3.6, 14.0), Vector3(26.0, -3.6, 14.0), 2.9, 0.40, [])
	k.call("wall", "td.andesite", Vector3(-4.0, -3.6, 18.0), Vector3(26.0, -3.6, 18.0), 2.9, 0.40, [])
	k.call("bx", "td.andesite.d", Vector3(11.0, -0.52, 16.0), Vector3(30.4, 0.34, 4.46), true)
	k.call("bx", "td.iron",       Vector3(11.0, -1.05, 14.7), Vector3(29.0, 0.34, 0.34), false)
	k.call("bx", "td.copper",     Vector3(11.0, -1.05, 17.3), Vector3(29.0, 0.26, 0.26), false)
	for fx: float in [0.0, 6.0, 12.0, 18.0, 24.0]:
		k.call("bx", "td.shumar.d", Vector3(fx, -2.18, 14.24), Vector3(0.42, 2.82, 0.26), false)
		k.call("bx", "td.shumar.d", Vector3(fx, -2.18, 17.76), Vector3(0.42, 2.82, 0.26), false)
		k.call("bx", "td.ember",    Vector3(fx, -1.15, 14.38), Vector3(0.24, 0.20, 0.10), false)

	# ---- 4. Backstage Reagent Maintenance Stair (`reagent_stair`: x:[-8,-4], z:[12,22], y:-3.6..+4.0)
	k.call("wall", "td.andesite", Vector3(-4.0, -3.6, 12.0), Vector3(-4.0, -3.6, 22.0), 7.6, 0.42, [
		{"u": 4.0, "w": 1.40, "y": -0.02, "h": 2.32, "orders": 1, "head": "flat"},
	])
	k.call("wall", "td.andesite", Vector3(-8.0, -3.6, 12.0), Vector3(-8.0, -3.6, 22.0), 4.0, 0.42, [
		{"u": 7.0, "w": 1.50, "y": -0.02, "h": 2.37, "orders": 1, "head": "flat"},
	])
	k.call("wall", "td.andesite", Vector3(-8.0, -3.6, 12.0), Vector3(-4.0, -3.6, 12.0), 7.6, 0.42, [])
	k.call("wall", "td.andesite", Vector3(-8.0, -3.6, 22.0), Vector3(-4.0, -3.6, 22.0), 7.6, 0.42, [])
	k.call("bx", "td.andesite.d", Vector3(-6.0, 4.18, 17.0), Vector3(4.4, 0.36, 10.4), true)
	k.call("stair_flight", "td.andesite", Vector3(-5.02, -3.60, 21.4), Vector3(-5.02, 0.40, 14.8), 1.62, 25)
	k.call("bx", "td.andesite",   Vector3(-6.0,  0.25, 13.7), Vector3(3.60, 0.30, 2.80), true)
	k.call("bx", "td.andesite.d", Vector3(-6.0, -1.75, 12.9), Vector3(3.50, 3.70, 0.75), true)

	# ---- 5. UNMENTIONED SPECIMEN & SKINCHANGER HALL (`specimen_hall`: x:[-26,-8], z:[14,32], y:-3.6..-0.3)
	k.call("wall", "td.scrub", Vector3(-26.0, -3.6, 14.0), Vector3(-8.0, -3.6, 14.0), 3.3, 0.45, [])
	k.call("wall", "td.scrub", Vector3(-26.0, -3.6, 32.0), Vector3(-8.0, -3.6, 32.0), 3.3, 0.45, [])
	# Solid wall-core section-cut plugs behind x=-19.0 cut plane (visible side x<-19.0; 0 coplanar pairs!)
	k.call("bx", "td.poche", Vector3(-19.08, -1.95, 14.0), Vector3(0.14, 3.24, 0.33), false)
	k.call("bx", "td.poche", Vector3(-19.08, -1.95, 32.0), Vector3(0.14, 3.24, 0.33), false)
	k.call("wall", "td.scrub", Vector3(-8.0,  -3.6, 22.0), Vector3(-8.0, -3.6, 32.0), 3.3, 0.45, [])
	k.call("wall", "td.scrub", Vector3(-26.0, -3.6, 14.0), Vector3(-26.0, -3.6, 32.0), 3.3, 0.42, [
		{"u": 6.0, "w": 1.40, "y": -0.02, "h": 2.32, "orders": 1, "head": "flat"},  # z = 20.0 -> servants_tea_closet
	])
	# Split concrete/stone slab ceiling at y = -0.30 m (+ narrow upper seam cap for holes=0!)
	k.call("bx", "td.scrub", Vector3(-22.505, -0.22, 23.0), Vector3( 6.99, 0.24, 18.0), true)
	k.call("bx", "td.scrub", Vector3(-13.495, -0.22, 23.0), Vector3(10.99, 0.24, 18.0), true)
	k.call("bx", "td.scrub", Vector3(-19.000, -0.04, 23.0), Vector3( 0.40, 0.12, 18.0), false)
	# 3 Grounded Dark-Stone Vault Ribs + Bolted Industrial Iron-Cage Ceiling Lanterns (ZERO floating office bar!)
	for rz: float in [18.0, 23.0, 27.2]:
		k.call("bx", "td.andesite.d", Vector3(-22.42, -0.44, rz), Vector3( 6.72, 0.22, 0.36), false)
		k.call("bx", "td.andesite.d", Vector3(-13.58, -0.44, rz), Vector3(10.72, 0.22, 0.36), false)
		for cx: float in [-25.60, -8.40]:
			k.call("bx", "td.andesite.d", Vector3(cx, -1.96, rz), Vector3(0.30, 3.24, 0.38), false)
		# Bolted iron-cage ceiling lantern anchored directly into the ceiling rib at x=-17.0!
		k.call("cyl", "td.iron",      Vector3(-17.0, -0.46, rz), 0.28, 0.14, 10, false)
		k.call("cyl", "td.glow.clin", Vector3(-17.0, -0.68, rz), 0.17, 0.32, 10, false)
		k.call("cyl", "td.iron",      Vector3(-17.0, -0.86, rz), 0.22, 0.08, 10, false)
		for ci in 4:
			var ca := float(ci) * PI * 0.5 + PI * 0.25
			k.call("cyl", "td.iron", Vector3(-17.0 + cos(ca) * 0.21, -0.68, rz + sin(ca) * 0.21), 0.022, 0.36, 6, false)

	# Three Barred Conditioning Alcoves along south wall with crossbars, locks, straw pallets & white plinths!
	for ax: float in [-22.5, -17.0, -11.5]:
		k.call("bx", "td.scrub",       Vector3(ax - 2.4, -1.95, 29.8), Vector3(0.32, 3.25, 3.80), true)
		k.call("bx", "td.anc.white",   Vector3(ax,       -3.12, 30.2), Vector3(1.80, 0.90, 0.96), true)
		k.call("bx", "td.cloth.ochre", Vector3(ax + 1.45, -3.52, 29.8), Vector3(0.84, 0.14, 1.56), false) # straw pallet
		k.call("cyl","td.iron",        Vector3(ax - 1.35, -3.44, 29.2), 0.20, 0.28, 10, false)            # wash basin
		for bi in 6:
			k.call("cyl", "td.iron", Vector3(ax - 1.90 + float(bi) * 0.76, -1.95, 28.0), 0.034, 3.20, 6, false)
		# Horizontal iron locking crossbars & padlock plate across cell front (solid collider keeps player out of locked cells!)
		for hy: float in [-1.15, -2.05, -2.95]:
			k.call("bx", "td.iron", Vector3(ax, hy, 28.0), Vector3(4.30, 0.07, 0.08), true)
		k.call("bx", "td.bronze.d", Vector3(ax + 1.20, -2.05, 27.94), Vector3(0.24, 0.32, 0.08), false)
	k.call("bx", "td.iron", Vector3(-17.0, -3.586, 26.8), Vector3(14.0, 0.024, 0.42), false)

	# SILENT HORROR PAYOFF #1: Confiscated Travelers' Boot Rack (vivid cultural boots + brass "11" plaque!)
	var lmask := int(z.call("layers"))
	Parts.confiscated_boot_rack(k, Vector3(-23.0, -3.60, 25.0), z, lmask)

	# SILENT HORROR PAYOFF #2: Skinchanger's Disguise Mirror, Wax Casts & Vanity Lamp (visible along north wall!)
	Parts.skinchanger_bench(k, Vector3(-22.2, -3.60, 15.1))

	# ---- 6. SERVANTS' HERB-TEA CLOSET (`servants_tea_closet`: x:[-34,-26], z:[14,26], y:-3.6..-0.5)
	# Warm dark-cedar wood floor, cozy samovar, steaming stoneware teapot, herb bunches & golden oil lamp!
	k.call("wall", "td.adobe", Vector3(-34.0, -3.6, 14.0), Vector3(-26.0, -3.6, 14.0), 3.1, 0.45, [])
	k.call("wall", "td.adobe", Vector3(-34.0, -3.6, 26.0), Vector3(-26.0, -3.6, 26.0), 3.1, 0.45, [])
	k.call("wall", "td.adobe", Vector3(-34.0, -3.6, 14.0), Vector3(-34.0, -3.6, 26.0), 3.1, 0.45, [])
	# Dark cedar wood-plank floor overlay strictly inside Servants' Tea Closet (breaks dungeon concrete!)
	k.call("bx", "td.cedar", Vector3(-30.0, -3.588, 20.0), Vector3(7.50, 0.024, 11.40), false)
	k.call("bx", "td.cedar", Vector3(-30.0, -0.44,  20.0), Vector3(8.20, 0.24,  12.20), true)
	k.call("bx", "td.rug",   Vector3(-30.4, -3.562, 20.0), Vector3(4.60, 0.024,  5.60), false)
	Parts.wall_apothecary_shelf(k, Vector3(-30.5, -3.57, 14.6), false)
	# Disguise cloak-peg rail, folded travelers' cloaks & strapped courier chest dressing the east brick wall!
	k.call("bx", "td.beam",       Vector3(-26.36, -1.68, 23.1), Vector3(0.14, 0.20, 2.80), false)
	k.call("bx", "td.cloth.ochre",Vector3(-26.44, -2.30, 22.3), Vector3(0.16, 1.15, 0.52), false)
	k.call("bx", "td.banner.eye", Vector3(-26.44, -2.32, 23.2), Vector3(0.16, 1.22, 0.58), false)
	k.call("bx", "td.cloth.tartan",Vector3(-26.44, -2.26, 24.0), Vector3(0.16, 1.08, 0.48), false)
	for cz_h: float in [22.3, 23.2, 24.0]:
		k.call("cyl", "td.copper", Vector3(-26.46, -1.68, cz_h), 0.04, 0.14, 8, false)
	k.call("bx", "td.cedar", Vector3(-26.78, -3.22, 23.2), Vector3(0.76, 0.68, 1.48), true)
	k.call("bx", "td.iron",  Vector3(-26.78, -3.22, 23.2), Vector3(0.80, 0.08, 1.52), false)
	# Cozy cedar tea table, stools, sculpted copper samovar, spouted stoneware teapot, 3 mugs & Dagod's Token!
	k.call("bx", "td.cedar", Vector3(-30.4, -2.76, 20.0), Vector3(1.90, 0.10, 1.24), true)
	for lx: float in [-31.15, -29.65]:
		for lz: float in [19.48, 20.52]:
			k.call("bx", "td.beam", Vector3(lx, -3.18, lz), Vector3(0.10, 0.78, 0.10), false)
	for sx: float in [-31.1, -29.7]:
		k.call("bx", "td.cedar", Vector3(sx, -3.12, 18.6), Vector3(0.52, 0.08, 0.52), true)
		k.call("bx", "td.beam",  Vector3(sx, -3.36, 18.6), Vector3(0.36, 0.42, 0.36), false)
	# Sculpted copper samovar (lathe_at!) with warm ember firebox base + spouted stoneware teapot!
	var sam_prof: Array[Vector2] = [
		Vector2(0.14, 0.00), Vector2(0.10, 0.08), Vector2(0.18, 0.24),
		Vector2(0.20, 0.42), Vector2(0.12, 0.52), Vector2(0.15, 0.60),
	]
	k.call("lathe_at", "td.copper", Vector2(-30.95, 19.85), sam_prof, 14, -2.71)
	k.call("cyl", "td.ember",   Vector3(-30.95, -2.65, 19.85), 0.11, 0.08, 10, false)
	k.call("cyl", "td.terra",   Vector3(-30.35, -2.59, 20.15), 0.13, 0.18, 12, false)  # stoneware teapot
	k.call("bx",  "td.terra",   Vector3(-30.20, -2.56, 20.15), Vector3(0.14, 0.04, 0.04), false) # spout
	for mp: Vector3 in [Vector3(-30.0, -2.63, 19.72), Vector3(-29.72, -2.63, 20.12), Vector3(-30.55, -2.63, 20.42)]:
		k.call("cyl", "td.celadon", mp, 0.065, 0.13, 8, false)
	k.call("cyl", "td.kashi",   Vector3(-29.85, -2.68, 19.95), 0.10, 0.05, 10, false)  # careless Dagod's Eye-Token!
	k.call("cyl", "td.copper",  Vector3(-31.12, -2.58, 20.38), 0.09, 0.22, 10, false)  # herb tea tin
	k.call("bx",  "td.cloth.tartan", Vector3(-31.8, -3.10, 22.8), Vector3(1.10, 0.92, 0.55), true)
	# Solid dark cedar ceiling cross-rafter with copper-twine-suspended tapered herb bunches (ZERO floating jars!)
	k.call("bx", "td.beam", Vector3(-30.0, -0.62, 18.2), Vector3(7.60, 0.14, 0.18), false)
	var tbunch: Array[Vector2] = [
		Vector2(0.02, 0.00), Vector2(0.11, 0.08), Vector2(0.09, 0.24), Vector2(0.03, 0.38), Vector2(0.015, 0.44),
	]
	for hx: float in [-31.4, -30.2, -29.0]:
		k.call("cyl", "td.copper", Vector3(hx, -0.78, 18.2), 0.016, 0.32, 6, false)
		k.call("lathe_at", "td.leaf" if int(absf(hx) * 10) % 2 == 0 else "td.leaf.ember", Vector2(hx, 18.2), tbunch, 10, -1.26)

	# ---- 7. Stark Clinical Lighting in Specimen Hall vs Rich Warm Amber Oil Lamp in Tea Closet!
	z.call("lamp", Vector3(27.75, -1.2,  0.0), Color(0.92, 0.58, 0.26), 1.6, 16.0, false)
	z.call("lamp", Vector3(10.0,  -1.2, 16.0), Color(0.96, 0.54, 0.22), 2.0, 18.0, false)
	z.call("lamp", Vector3(-6.0,  -1.2, 17.0), Color(0.84, 0.72, 0.50), 1.5, 11.0, false)
	z.call("lamp", Vector3(-17.0, -1.0, 22.8), Color(0.86, 0.95, 0.98), 3.4, 16.5, false)
	z.call("lamp", Vector3(-22.0, -1.6, 25.0), Color(0.88, 0.96, 0.98), 2.2, 10.5, false) # illuminates Boot Rack #11!
	z.call("lamp", Vector3(-22.2, -1.8, 16.4), Color(1.00, 0.76, 0.44), 1.6,  7.5, false) # vanity lamp glow on masks!
	Parts.hanging_lamp(k, Vector3(-30.4, -1.35, 20.0), -0.56, "td.glow.fire")
	z.call("lamp", Vector3(-30.4, -1.75, 20.0), Color(1.00, 0.54, 0.16), 3.8, 11.5, false) # rich warm tea closet glow!

	# ---- 8. Interactive Prompts & Investigative Payoff!
	z.call("u", "flue_tunnel_note", Vector3(10.0, -2.2, 16.0), "Examine the Under-Bed Charcoal Flue Tunnel", func() -> void:
		host.call("note", "flue_tunnel_note")
	)
	z.call("u", "boot_rack", Vector3(-22.1, -2.3, 25.0), "Match Missing Muleteer's Brass Buckle to Boot #11", func() -> void:
		host.call("action_match_boot_buckle")
	)
	z.call("u", "skinchanger_mirror", Vector3(-22.2, -2.2, 16.2), "Tilt lamp over Skinchanger's Disguise Mirror & Wax Casts", func() -> void:
		host.call("note", "skinchanger_mirror")
	)
	z.call("u", "tea_closet_note", Vector3(-30.4, -2.4, 20.8), "Open Servants' Herb-Tea Tin (Dagod's Token)", func() -> void:
		host.call("open_chest", "tea_closet_shelf")
	)
