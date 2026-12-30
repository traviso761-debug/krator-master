extends RefCounted
## ZONE VI: giant_hall — Dalab Giant Guardhouse (11.5 m cyclopean longhouse, 4.8 m Giant portal!),
## Sveshtari 4-Arm Telamon Piers, Giant Armory & Iron-Barred Priests' Hormone-Ration Dispensary.
## One seamless cyclopean basalt floor (0 white seams!), warm oiled-hide clerestory transoms
## (0 harsh cyan sky slivers!), crisp brass "09" signage on both sides of the iron-barred hatch,
## and visible east-wall #09 phial rack right beside the serving window!

const Parts := preload("res://thalaba_dalab/td_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# ---- 1. ONE Seamless Cyclopean Basalt Floor across Giant Longhouse + Armory (ZERO floor seam!)
	k.call("bx", "td.andesite", Vector3(39.0, 0.30,  1.0), Vector3(25.8, 0.60, 25.8), true)
	# Scrubbed clinical floor inlay strictly inside Priests' Hormone-Ration Dispensary ([26.35..33.68, -11.65..-4.28])
	k.call("bx", "td.scrub",    Vector3(30.01, 0.614, -7.96), Vector3(7.32, 0.024, 7.36), false)
	# Smooth 4-step exterior flight up into human-only Hormone Dispensary wicket (z = -6.0)
	k.call("stair_flight", "td.andesite.d", Vector3(24.3, 0.0, -6.0), Vector3(26.05, 0.60, -6.0), 1.65, 4)

	# ---- 2. Cyclopean 11.5 m Longhouse Walls + Warm Oiled-Hide Clerestory Transoms (ZERO cyan slivers!)
	k.call("wall", "td.andesite", Vector3(26.0, 0.6, -12.0), Vector3(26.0, 0.6, 14.0), 11.5, 0.78, [
		{"u":  6.0, "w": 1.40, "y": -0.02, "h": 2.42, "orders": 1, "head": "flat"},  # z = -6.0 Dispensary wicket
		{"u": 14.0, "w": 3.20, "y": -0.02, "h": 4.82, "orders": 1, "head": "flat"},  # z = +2.0 GIANT PORTAL!
		{"u": 21.0, "w": 2.20, "y":  6.40, "h": 2.40, "orders": 1, "head": "flat"},  # z = +9.0 west clerestory
		{"u": 14.0, "w": 2.80, "y":  6.80, "h": 2.40, "orders": 1, "head": "flat"},  # z = +2.0 west clerestory
	])
	# Warm oiled-hide translucent screens & heavy cedar mullions in west clerestories
	for wc: Array in [[9.0, 8.20, 2.12, 2.32], [2.0, 8.60, 2.72, 2.32]]:
		var wz: float = float(wc[0]); var wy: float = float(wc[1]); var ww: float = float(wc[2]); var wh: float = float(wc[3])
		k.call("bx", "td.hide.roof", Vector3(26.0, wy, wz), Vector3(0.06, wh, ww), false)
		for mi in 3:
			k.call("bx", "td.beam", Vector3(26.0, wy, wz - ww * 0.34 + float(mi) * ww * 0.34), Vector3(0.18, wh + 0.06, 0.10), false)
		k.call("bx", "td.beam", Vector3(26.0, wy, wz), Vector3(0.18, 0.10, ww + 0.06), false)
	k.call("bx", "td.carved", Vector3(25.42, 5.82, 2.0), Vector3(0.75, 0.92, 5.20), true)
	k.call("bx", "td.copper", Vector3(25.32, 6.62, 2.0), Vector3(0.24, 0.42, 3.80), false)
	Parts.rayed_eye(k, Vector3(25.25, 10.2, 2.0), "x", 0.95, false, -1.0)
	# Articulated cyclopean west courtyard facade: battered stone pilasters, carved capitals & copper-trimmed cornice!
	for gz: float in [-11.5, -2.2, 6.2, 13.5]:
		k.call("bx", "td.shumar.d", Vector3(25.48, 6.15, gz), Vector3(0.56, 11.4, 0.92), false)
		k.call("bx", "td.carved",   Vector3(25.42, 11.9, gz), Vector3(0.74, 0.44, 1.12), false)
	k.call("bx", "td.carved", Vector3(25.48, 11.65, 1.0), Vector3(0.52, 0.42, 26.2), false)
	k.call("bx", "td.copper", Vector3(25.44, 11.20, 1.0), Vector3(0.22, 0.20, 25.6), false)

	k.call("wall", "td.andesite", Vector3(26.0, 0.6, -12.0), Vector3(52.0, 0.6, -12.0), 11.5, 0.78, [
		{"u": 12.0, "w": 2.40, "y": 6.80, "h": 2.20, "orders": 1, "head": "flat"},  # x = 38.0
		{"u": 20.0, "w": 2.40, "y": 6.80, "h": 2.20, "orders": 1, "head": "flat"},  # x = 46.0
	])
	for nx: float in [38.0, 46.0]:
		k.call("bx", "td.hide.roof", Vector3(nx, 8.50, -12.0), Vector3(2.32, 2.12, 0.06), false)
		for mi in 3:
			k.call("bx", "td.beam", Vector3(nx - 0.76 + float(mi) * 0.76, 8.50, -12.0), Vector3(0.10, 2.18, 0.18), false)
		k.call("bx", "td.beam", Vector3(nx, 8.50, -12.0), Vector3(2.38, 0.10, 0.18), false)

	k.call("wall", "td.andesite", Vector3(52.0, 0.6, -12.0), Vector3(52.0, 0.6, 14.0), 11.5, 0.78, [])
	k.call("wall", "td.andesite", Vector3(26.0, 0.6,  14.0), Vector3(52.0, 0.6, 14.0), 11.5, 0.78, [
		{"u":  8.0, "w": 2.60, "y": 6.80, "h": 2.20, "orders": 1, "head": "flat"},  # x = 34.0
		{"u": 18.0, "w": 2.60, "y": 6.80, "h": 2.20, "orders": 1, "head": "flat"},  # x = 44.0
	])
	for sx: float in [34.0, 44.0]:
		k.call("bx", "td.hide.roof", Vector3(sx, 8.50, 14.0), Vector3(2.52, 2.12, 0.06), false)
		for mi in 3:
			k.call("bx", "td.beam", Vector3(sx - 0.84 + float(mi) * 0.84, 8.50, 14.0), Vector3(0.10, 2.18, 0.18), false)
		k.call("bx", "td.beam", Vector3(sx, 8.50, 14.0), Vector3(2.58, 0.10, 0.18), false)

	# ---- 3. Priests' Hormone-Ration Dispensary Enclosure (x in [26, 34], z in [-12, -4], y = +0.6..+4.6)
	k.call("wall", "td.andesite", Vector3(26.5, 0.6, -4.0), Vector3(34.0, 0.6, -4.0), 4.0, 0.55, [
		{"u": 4.2, "w": 2.20, "y": 1.10, "h": 1.40, "orders": 1, "head": "flat"},  # x = 30.7 Iron-barred serving hatch!
	])
	k.call("wall", "td.andesite", Vector3(34.0, 0.6, -11.6), Vector3(34.0, 0.6, -4.0), 4.0, 0.55, [])
	k.call("bx", "td.andesite.d", Vector3(34.0, 2.60, -4.0), Vector3(0.76, 4.02, 0.76), true)
	k.call("bx", "td.andesite.d", Vector3(30.0, 4.78, -8.0), Vector3(8.2, 0.36, 8.2), true)
	# Riveted dark-iron hatch casing, vertical bars, sliding steel tray & brass ration bell!
	for hx: float in [29.50, 31.90]:
		k.call("bx", "td.iron", Vector3(hx, 2.40, -4.0), Vector3(0.16, 1.56, 0.68), false)
	k.call("bx", "td.iron", Vector3(30.7, 3.20, -4.0), Vector3(2.56, 0.16, 0.68), false)
	for bi in 6:
		var bx := 29.75 + float(bi) * 0.38
		k.call("cyl", "td.iron", Vector3(bx, 2.40, -4.0), 0.036, 1.40, 8, false)
	k.call("bx",  "td.iron",  Vector3(30.7,  1.72, -3.96), Vector3(2.44, 0.14, 0.88), true)    # riveted serving sill!
	k.call("bx",  "td.cedar", Vector3(30.7,  1.81, -3.80), Vector3(1.10, 0.05, 0.52), false)   # sliding wooden ration drawer
	k.call("cyl", "td.glow.god", Vector3(30.55, 1.96, -3.80), 0.05, 0.24, 8, false)            # #09 phial staged on tray!
	k.call("cyl", "td.copper",   Vector3(30.55, 2.10, -3.80), 0.04, 0.05, 8, false)
	k.call("cyl", "td.gilt",  Vector3(32.15, 2.02, -3.65), 0.14, 0.22, 10, false)              # Brass ration bell!
	# Crisp brass "09" numeric plaques on BOTH south (Longhouse) & north (Dispensary) sides of the hatch!
	var lmask := int(z.call("layers"))
	Parts.num_plaque(z, Vector3(29.02, 2.42, -3.68), Vector3(0.0,   0.0, 0.0), "09", lmask, Color(0.56, 0.96, 1.00), 1.10)
	Parts.num_plaque(z, Vector3(29.02, 2.42, -4.32), Vector3(0.0, 180.0, 0.0), "09", lmask, Color(0.56, 0.96, 1.00), 1.05)
	# Inside Dispensary: BOTH north-wall AND east-wall glowing #09 cubby racks + basalt trim & cold-piping!
	k.call("bx", "td.andesite.d", Vector3(30.4, 0.72, -11.42), Vector3(7.2, 0.24, 0.18), false)
	k.call("bx", "td.beam",       Vector3(30.4, 4.44, -11.35), Vector3(7.2, 0.26, 0.28), false)
	k.call("bx", "td.beam",       Vector3(33.52, 4.44, -7.2),  Vector3(0.28, 0.26, 8.2), false)
	k.call("bx", "td.copper.w",   Vector3(33.54, 3.62, -7.2),  Vector3(0.12, 0.12, 7.6), false)
	Parts.hormone_cubby_rack(k, Vector3(30.7, 0.60, -10.8), false)
	Parts.hormone_cubby_rack(k, Vector3(33.22, 0.60, -6.5), true)
	Parts.coldchain_chest(k, Vector3(32.4, 0.60, -9.2), true)
	k.call("bx", "td.trav",       Vector3(27.8, 1.06, -9.6), Vector3(1.50, 0.92, 0.90), true)
	k.call("bx", "td.banner.eye", Vector3(27.8, 1.56, -9.6), Vector3(0.48, 0.05, 0.36), false)

	# ---- 4. FOUR TOWERING SVESHTARI 4-ARM TELAMON PIERS & HEAVY TIMBER ROOF TRUSSES!
	Parts.telamon_pier(k, Vector3(36.0, 0.60, -2.2),  1.0, 10.6)
	Parts.telamon_pier(k, Vector3(45.5, 0.60, -2.2),  1.0, 10.6)
	Parts.telamon_pier(k, Vector3(36.0, 0.60,  9.8), -1.0, 10.6)
	Parts.telamon_pier(k, Vector3(45.5, 0.60,  9.8), -1.0, 10.6)
	for tx: float in [30.5, 36.0, 41.0, 45.5, 50.0]:
		k.call("bx", "td.beam", Vector3(tx, 11.35, 1.0), Vector3(0.46, 0.56, 25.2), false)
	k.call("bx", "td.cedar", Vector3(39.0, 11.98, 1.0), Vector3(26.4, 0.28, 26.4), true)
	k.call("bx", "td.turf",  Vector3(39.0, 12.42, 1.0), Vector3(27.0, 0.42, 27.0), false)

	# ---- 5. Giant-Scale Furnishings, Sculpted Hearth Ring, Wall Banners & 4-Arm Weapon Racks!
	Parts.giant_hearth(k, Vector3(40.8, 0.60, 4.2))
	for bz: float in [0.5, 8.2]:
		k.call("bx", "td.banner.eye", Vector3(51.45, 6.20, bz), Vector3(0.08, 4.80, 1.90), false)
		k.call("bx", "td.gilt",       Vector3(51.40, 8.65, bz), Vector3(0.14, 0.16, 2.15), false)
	for gx: float in [36.0, 41.5]:
		k.call("bx", "td.beam", Vector3(gx, 1.05, 11.8), Vector3(4.20, 0.90, 1.25), true)
	for wx: float in [38.5, 44.5, 49.0]:
		k.call("bx", "td.beam", Vector3(wx, 2.40, -10.8), Vector3(3.20, 3.60, 0.65), true)
		for si in 4:
			k.call("cyl", "td.copper", Vector3(wx - 1.05 + float(si) * 0.70, 2.85, -10.45), 0.045, 3.80, 8, false)
		k.call("cyl", "td.copper", Vector3(wx, 2.20, -10.35), 0.68, 0.10, 12, false)
		k.call("cyl", "td.kashi",  Vector3(wx, 2.20, -10.28), 0.36, 0.06, 12, false)
	k.call("bx", "td.beam",   Vector3(48.8, 0.92, 4.5), Vector3(2.60, 0.56, 5.20), true)
	k.call("bx", "td.copper", Vector3(48.8, 1.32, 4.5), Vector3(2.20, 0.24, 4.40), false)

	# OBJECT MET THREE TIMES #3: Loose paving slab behind NW Telamon Pier (36.0, 0.6, -3.55)!
	k.call("bx",  "td.andesite.d",  Vector3(36.0,  0.66, -3.55), Vector3(0.84, 0.12, 0.72), false)
	k.call("bx",  "td.cloth.tartan",Vector3(36.12, 0.74, -3.52), Vector3(0.42, 0.04, 0.34), false)
	k.call("cyl", "td.glow.god",    Vector3(35.88, 0.76, -3.52), 0.045, 0.22, 8, false)

	# ---- 6. Warm Hearth Firelight in Giant Longhouse vs STARK COLD TEAL inside Locked Dispensary!
	z.call("lamp", Vector3(40.8, 3.2,  4.2), Color(1.00, 0.52, 0.16), 5.2, 24.0, false)
	z.call("lamp", Vector3(34.0, 8.2,  2.0), Color(0.98, 0.80, 0.52), 3.2, 20.0, false)
	z.call("lamp", Vector3(44.0, 8.2, -7.5), Color(0.96, 0.78, 0.50), 2.8, 18.0, false)
	Parts.hanging_lamp(k, Vector3(30.4, 3.6, -7.2), 4.55, "td.glow.god")
	z.call("lamp", Vector3(30.4, 3.0, -7.2), Color(0.32, 0.94, 0.98), 4.0, 12.0, false)
	z.call("lamp", Vector3(30.7, 2.3, -3.3), Color(0.32, 0.92, 0.98), 1.8,  7.5, false) # cold spill out barred hatch!

	# ---- 7. Interactive Prompts & Cross-Zone Link #2!
	z.call("u", "telamon_piers", Vector3(36.0, 2.2, 0.0), "Examine the Sveshtari Four-Arm Telamon Piers", func() -> void:
		host.call("note", "telamon_piers")
	)
	z.call("u", "hormone_hatch", Vector3(30.7, 1.9, -2.6), "Ring the Hormone-Ration Bell at the Barred Hatch", func() -> void:
		host.call("action_hormone_bell")
	)
	z.call("u", "loose_telamon_stone", Vector3(36.0, 1.1, -3.55), "Lift loose paving slab behind North Telamon Pier", func() -> void:
		host.call("action_find_phial_09")
	)
	z.call("u", "giant_armory_note", Vector3(44.5, 1.8, -8.8), "Inspect the Four-Arm Giant Armory & Sled Bay", func() -> void:
		host.call("note", "giant_armory_note")
	)
