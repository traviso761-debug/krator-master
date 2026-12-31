extends RefCounted
## ZONE II: kora_cloister — 360-Degree Covered Octagonal Kora Ambulatory (y = +2.4 m, h = 3.9 m),
## 64 Spinning Hammered-Copper Prayer-Wheel Banks (16 per wing!), Honey-Milk Sacramental Alms Niche,
## Gilded Great Kora Wheel Alcove, and Pointed-Arch Turquoise Cloister Arcades framing the Triplet!
## Split cleanly across BOTH x = 0.0 (South/North) AND z = +3.10 (West/East) for airtight section cuts!

const Parts := preload("res://gardans_brait/gb_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Continuous Walkable Cloister Floor Slabs at y = +2.40 m (edge-to-edge at x=0.0 & z=+3.10!)
	k.call("bx", "gb.trav", Vector3(-9.0, 2.15, 17.0), Vector3(18.0, 0.50, 6.0), true)
	k.call("bx", "gb.trav", Vector3( 9.0, 2.15, 17.0), Vector3(18.0, 0.50, 6.0), true)
	k.call("bx", "gb.trav", Vector3(-8.0, 2.15, 13.0), Vector3( 8.0, 0.50, 2.0), true)
	k.call("bx", "gb.trav", Vector3( 8.0, 2.15, 13.0), Vector3( 8.0, 0.50, 2.0), true)
	k.call("bx", "gb.trav", Vector3(-9.0, 2.15, -17.0), Vector3(18.0, 0.50, 6.0), true)
	k.call("bx", "gb.trav", Vector3( 9.0, 2.15, -17.0), Vector3(18.0, 0.50, 6.0), true)
	k.call("bx", "gb.trav", Vector3(-15.0, 2.15, -5.45), Vector3(6.0, 0.50, 17.10), true)
	k.call("bx", "gb.trav", Vector3(-15.0, 2.15,  8.55), Vector3(6.0, 0.50, 10.90), true)
	k.call("bx", "gb.trav", Vector3( 15.0, 2.15, -5.45), Vector3(6.0, 0.50, 17.10), true)
	k.call("bx", "gb.trav", Vector3( 15.0, 2.15,  8.55), Vector3(6.0, 0.50, 10.90), true)

	# Solid subterranean masonry/rock poché beneath Cloister Wings (seamless right behind x = -0.02 & z = +3.06 -> ZERO vertical seams in 19 & 20!)
	k.call("bx", "gb.poche", Vector3(-4.98, -2.30, 17.0), Vector3( 9.94, 9.36, 6.40), false)
	k.call("bx", "gb.poche", Vector3( 8.98, -2.30, 17.0), Vector3(17.92, 9.36, 6.40), false)
	k.call("bx", "gb.poche", Vector3(-16.07, -2.30,  0.00), Vector3(3.74, 9.36, 28.04), false)
	k.call("bx", "gb.poche", Vector3( 16.07, -2.30,  0.00), Vector3(3.74, 9.36, 28.04), false)
	k.call("bx", "gb.poche", Vector3(-16.07, -2.30, -17.0), Vector3(3.74, 9.36, 6.40), false)
	k.call("bx", "gb.poche", Vector3( 16.07, -2.30, -17.0), Vector3(3.74, 9.36, 6.40), false)
	# Continuous over-Crypt slab poché plugs sealing y = 1.40 .. 2.38 right behind x = -0.02 & z = +3.06!
	k.call("bx", "gb.poche", Vector3(-7.01, 1.88, -17.0), Vector3(13.98, 0.98, 6.40), false)
	k.call("bx", "gb.poche", Vector3( 7.01, 1.88, -17.0), Vector3(13.98, 0.98, 6.40), false)
	k.call("bx", "gb.poche", Vector3(-13.97, 1.68,  17.0), Vector3( 7.94, 1.38, 6.40), false)
	k.call("bx", "gb.poche", Vector3(-8.00,  1.88,  13.0), Vector3( 7.88, 0.98, 2.40), false)
	k.call("bx", "gb.poche", Vector3( 8.00,  1.88,  13.0), Vector3( 7.88, 0.98, 2.40), false)
	k.call("bx", "gb.poche", Vector3(-0.08, 1.88,  13.6), Vector3( 0.14, 0.98, 1.60), false)

	# ---- 2. Outer Perimeter Cloister Walls (h = 3.90 m, top = +6.30 m!)
	k.call("wall", "gb.trav", Vector3(-18.0, 2.4, 20.0), Vector3(18.0, 2.4, 20.0), 3.9, 0.65, [
		{"u": 18.0, "w": 4.4, "y": -0.02, "h": 2.72, "orders": 1, "head": "point"},
	])
	k.call("wall", "gb.trav", Vector3(-18.0, 2.4, -20.0), Vector3(18.0, 2.4, -20.0), 3.9, 0.65, [
		{"u":  2.0, "w": 2.0, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},
		{"u": 18.0, "w": 2.6, "y": -0.02, "h": 3.02, "orders": 1, "head": "point"},
		{"u": 33.0, "w": 2.0, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},
	])
	k.call("wall", "gb.trav", Vector3(-18.0, 2.4, -20.0), Vector3(-18.0, 2.4, 20.0), 3.9, 0.65, [
		{"u":  3.0, "w": 2.0, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},
		{"u": 15.0, "w": 3.8, "y": -0.02, "h": 3.32, "orders": 1, "head": "point"},
		{"u": 29.0, "w": 2.2, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	k.call("wall", "gb.trav", Vector3( 18.0, 2.4, -20.0), Vector3( 18.0, 2.4, 20.0), 3.9, 0.65, [
		{"u": 10.0, "w": 2.2, "y": -0.02, "h": 2.92, "orders": 1, "head": "point"},
		{"u": 20.0, "w": 2.2, "y": -0.02, "h": 3.02, "orders": 1, "head": "point"},
		{"u": 29.0, "w": 2.2, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	k.call("bx", "gb.poche", Vector3(-0.08, 5.65,  20.0), Vector3(0.14, 1.24, 0.44), false)
	k.call("bx", "gb.poche", Vector3(-0.08, 5.82, -20.0), Vector3(0.14, 0.94, 0.44), false)
	k.call("bx", "gb.poche", Vector3(-18.0, 4.35,  3.02), Vector3(0.44, 3.92, 0.14), false)
	k.call("bx", "gb.poche", Vector3( 18.0, 4.35,  3.02), Vector3(0.44, 3.92, 0.14), false)

	# ---- 3. Inner Sanctum Light-Filtering Pointed-Arch Cloister Colonnades (z = ±12.0 & x = ±12.0!)
	# Open pointed-arch bays framing the sunlit Triplet Sanctum & glowing Megaliths directly behind the Honey-Milk Altar & Great Wheel!
	k.call("wall", "gb.trav", Vector3(-12.0, 2.4, 12.0), Vector3( -4.0, 2.4, 12.0), 3.9, 0.60, [
		{"u": 4.0, "w": 3.4, "y": 1.35, "h": 2.05, "orders": 1, "head": "point"},
	])
	k.call("wall", "gb.trav", Vector3(  4.0, 2.4, 12.0), Vector3( 12.0, 2.4, 12.0), 3.9, 0.60, [
		{"u": 4.0, "w": 3.4, "y": 1.35, "h": 2.05, "orders": 1, "head": "point"},
	])
	k.call("bx", "gb.trav.d", Vector3(-8.0, 4.35, -13.0), Vector3(8.0, 3.90, 2.0), true)
	k.call("bx", "gb.trav.d", Vector3( 8.0, 4.35, -13.0), Vector3(8.0, 3.90, 2.0), true)
	k.call("bx", "gb.kashi",  Vector3(-8.0, 4.45, -11.96), Vector3(6.8, 2.80, 0.08), false)
	k.call("bx", "gb.kashi",  Vector3( 8.0, 4.45, -11.96), Vector3(6.8, 2.80, 0.08), false)
	k.call("wall", "gb.trav", Vector3(-12.0, 2.4, -12.0), Vector3(-12.0, 2.4, 12.0), 3.9, 0.60, [
		{"u":  5.5, "w": 3.2, "y": 0.40, "h": 2.95, "orders": 1, "head": "point"},
		{"u": 12.0, "w": 4.0, "y": -0.02,"h": 3.35, "orders": 1, "head": "point"},
		{"u": 18.5, "w": 3.2, "y": 0.40, "h": 2.95, "orders": 1, "head": "point"},
	])
	k.call("wall", "gb.trav", Vector3( 12.0, 2.4, -12.0), Vector3( 12.0, 2.4, 12.0), 3.9, 0.60, [
		{"u":  5.5, "w": 3.2, "y": 0.40, "h": 2.95, "orders": 1, "head": "point"},
		{"u": 12.0, "w": 4.0, "y": -0.02,"h": 3.35, "orders": 1, "head": "point"},
		{"u": 18.5, "w": 3.2, "y": 0.40, "h": 2.95, "orders": 1, "head": "point"},
	])
	k.call("bx", "gb.poche", Vector3(-12.0, 4.35, 3.02), Vector3(0.42, 3.92, 0.14), false)
	k.call("bx", "gb.poche", Vector3( 12.0, 4.35, 3.02), Vector3(0.42, 3.92, 0.14), false)
	for cx: float in [-12.0, 12.0]:
		for cz: float in [-12.0, 12.0]:
			k.call("bx", "gb.trav.d", Vector3(cx, 4.35, cz), Vector3(0.72, 3.88, 0.72), true)

	# Gentle 3-step travertine thresholds (+2.4 -> +2.8 m, 13.3 cm risers) cleanly outside the y=2.80 Sanctum slab!
	k.call("stair_flight", "gb.trav.d", Vector3(  0.0, 2.4,  15.20), Vector3(  0.0, 2.8,  13.95), 4.0, 3)
	k.call("stair_flight", "gb.trav.d", Vector3(  0.0, 2.4, -15.20), Vector3(  0.0, 2.8, -13.95), 4.0, 3)
	k.call("stair_flight", "gb.trav.d", Vector3(-13.35, 2.4,  0.0), Vector3(-11.95, 2.8,   0.0), 3.8, 3)
	k.call("stair_flight", "gb.trav.d", Vector3( 13.35, 2.4,  0.0), Vector3( 11.95, 2.8,   0.0), 3.8, 3)

	# ---- 4. Coffered Walnut Cloister Ceilings & Full-Span Supported Moorish Beams (ZERO floating beam ends!)
	k.call("bx", "gb.walnut", Vector3(-9.0, 6.40, 17.0), Vector3(18.0, 0.24, 6.40), true)
	k.call("bx", "gb.walnut", Vector3( 9.0, 6.40, 17.0), Vector3(18.0, 0.24, 6.40), true)
	k.call("bx", "gb.walnut", Vector3( 0.0, 6.54, 17.0), Vector3( 0.42, 0.06, 6.40), false)
	k.call("bx", "gb.walnut", Vector3(-8.0, 6.40, 13.0), Vector3( 8.0, 0.24, 2.20), true)
	k.call("bx", "gb.walnut", Vector3( 8.0, 6.40, 13.0), Vector3( 8.0, 0.24, 2.20), true)
	k.call("bx", "gb.walnut", Vector3(-9.0, 6.40, -17.0), Vector3(18.0, 0.24, 6.40), true)
	k.call("bx", "gb.walnut", Vector3( 9.0, 6.40, -17.0), Vector3(18.0, 0.24, 6.40), true)
	k.call("bx", "gb.kashi",  Vector3(-9.0, 6.57, -17.0), Vector3(18.0, 0.08, 6.20), false)
	k.call("bx", "gb.kashi",  Vector3( 9.0, 6.57, -17.0), Vector3(18.0, 0.08, 6.20), false)
	k.call("bx", "gb.walnut", Vector3( 0.0, 6.62, -17.0), Vector3( 0.42, 0.06, 6.40), false)
	for sx: float in [-15.0, 15.0]:
		k.call("bx", "gb.walnut", Vector3(sx, 6.40, -5.45), Vector3(6.40, 0.24, 17.10), true)
		k.call("bx", "gb.walnut", Vector3(sx, 6.40,  8.55), Vector3(6.40, 0.24, 10.90), true)
		k.call("bx", "gb.walnut", Vector3(sx, 6.54,  3.10), Vector3(6.40, 0.06,  0.42), false)
	# FULL-SPAN Moorish ceiling beams anchored onto carved walnut corbels & wall pilasters at BOTH ends (fixes P0-4 100%!)
	for bx: float in [-10.5, -5.5, 5.5, 10.5]:
		# South wing spans all the way across the recessed altar & wheel alcoves from z=12.25 to z=19.72!
		k.call("bx", "gb.beam",   Vector3(bx, 6.16, 15.98), Vector3(0.32, 0.26, 7.50), false)
		k.call("bx", "gb.walnut", Vector3(bx, 5.92, 19.46), Vector3(0.30, 0.24, 0.48), false)
		k.call("bx", "gb.walnut", Vector3(bx, 5.92, 12.50), Vector3(0.30, 0.24, 0.48), false)
		k.call("bx", "gb.trav.d", Vector3(bx, 4.30, 19.62), Vector3(0.46, 3.80, 0.14), false)
		k.call("bx", "gb.trav.d", Vector3(bx, 4.30, 12.36), Vector3(0.46, 3.80, 0.14), false)
		# North wing spans cleanly z=-19.72..-14.08
		k.call("bx", "gb.beam",   Vector3(bx, 6.16, -16.90), Vector3(0.32, 0.26, 5.64), false)
		k.call("bx", "gb.walnut", Vector3(bx, 5.92, -19.46), Vector3(0.30, 0.24, 0.48), false)
		k.call("bx", "gb.walnut", Vector3(bx, 5.92, -14.34), Vector3(0.30, 0.24, 0.48), false)
	for bz: float in [-11.5, -7.0, -2.5, 5.5, 10.5]:
		k.call("bx", "gb.beam",   Vector3(-15.0, 6.16, bz), Vector3(5.52, 0.26, 0.32), false)
		k.call("bx", "gb.walnut", Vector3(-17.48, 5.92, bz), Vector3(0.44, 0.24, 0.28), false)
		k.call("bx", "gb.walnut", Vector3(-12.52, 5.92, bz), Vector3(0.44, 0.24, 0.28), false)
		k.call("bx", "gb.beam",   Vector3( 15.0, 6.16, bz), Vector3(5.52, 0.26, 0.32), false)
		k.call("bx", "gb.walnut", Vector3( 17.48, 5.92, bz), Vector3(0.44, 0.24, 0.28), false)
		k.call("bx", "gb.walnut", Vector3( 12.52, 5.92, bz), Vector3(0.44, 0.24, 0.28), false)
	# Glazed turquoise upper cloister wall frieze & moulded stone baseboard along south outer wall
	k.call("bx", "gb.kashi",  Vector3(-10.0, 5.52, 19.64), Vector3(14.8, 0.34, 0.08), false)
	k.call("bx", "gb.kashi",  Vector3( 10.0, 5.52, 19.64), Vector3(14.8, 0.34, 0.08), false)
	k.call("bx", "gb.trav.d", Vector3(-10.0, 2.54, 19.64), Vector3(14.8, 0.28, 0.14), false)
	k.call("bx", "gb.trav.d", Vector3( 10.0, 2.54, 19.64), Vector3(14.8, 0.28, 0.14), false)

	# ---- 5. ALL 64 SPINNING COPPER KORA PRAYER-WHEEL BANKS (16 per wing = 64 live drums!)
	var all_wheels: Array[Node3D] = []
	all_wheels.append_array(Parts.prayer_wheel_bank(k, z, Vector3( -7.8, 2.4,  19.25), true,  8, lmask))
	all_wheels.append_array(Parts.prayer_wheel_bank(k, z, Vector3(  7.8, 2.4,  19.25), true,  8, lmask))
	all_wheels.append_array(Parts.prayer_wheel_bank(k, z, Vector3( -7.2, 2.4, -19.25), true,  8, lmask))
	all_wheels.append_array(Parts.prayer_wheel_bank(k, z, Vector3(  7.2, 2.4, -19.25), true,  8, lmask))
	all_wheels.append_array(Parts.prayer_wheel_bank(k, z, Vector3(-17.25, 2.4,   0.4), false, 8, lmask))
	all_wheels.append_array(Parts.prayer_wheel_bank(k, z, Vector3(-17.25, 2.4, -10.8), false, 8, lmask))
	all_wheels.append_array(Parts.prayer_wheel_bank(k, z, Vector3( 17.25, 2.4,   4.6), false, 8, lmask))
	all_wheels.append_array(Parts.prayer_wheel_bank(k, z, Vector3( 17.25, 2.4,  -5.2), false, 8, lmask))
	var great_wheel: Node3D = Parts.great_kora_wheel(k, z, Vector3(8.0, 2.4, 12.95), lmask)
	all_wheels.append(great_wheel)
	z.set_meta("prayer_wheels", all_wheels)

	Parts.honey_milk_altar(k, Vector3(-8.0, 2.4, 12.95))
	k.call("bx", "gb.rug", Vector3(-9.0, 2.416,  17.0), Vector3(11.6, 0.020, 2.2), false)
	k.call("bx", "gb.rug", Vector3( 9.0, 2.416,  17.0), Vector3(11.6, 0.020, 2.2), false)
	k.call("bx", "gb.rug", Vector3(-9.0, 2.416, -17.0), Vector3(11.6, 0.020, 2.2), false)
	k.call("bx", "gb.rug", Vector3( 9.0, 2.416, -17.0), Vector3(11.6, 0.020, 2.2), false)

	# ---- 6. Warm Golden Chiaroscuro Cloister Lanterns (6 lamps within budget, hero south lamps shadowed!)
	var lamps := [
		[Vector3( -7.8, 5.45,  17.0), true],  [Vector3(  7.8, 5.45,  17.0), false],
		[Vector3(-15.0, 5.45,   0.0), false], [Vector3( 15.0, 5.45,   0.0), false],
		[Vector3( -7.2, 5.45, -17.0), false], [Vector3(  7.2, 5.45, -17.0), false],
	]
	for ls: Array in lamps:
		var lp: Vector3 = ls[0]
		Parts.hanging_lamp(z, lp, 6.26, "gb.glow.fire")
		z.call("lamp", lp - Vector3(0, 0.14, 0), Color(1.00, 0.68, 0.28), 4.8, 16.5, bool(ls[1]))

	# ---- 7. Interactive Prompts ([E] & [Alt])
	z.call("u", "prayer_wheels_s", Vector3(-7.8, 3.6, 18.2), "Sweep hand along the 64 Copper Kora Prayer Wheels", func() -> void:
		host.call("action_spin_prayer_wheels")
	)
	z.call("u", "prayer_wheels_w", Vector3(-16.2, 3.6, 0.4), "Spin the West Kora Prayer-Wheel Bank", func() -> void:
		host.call("action_spin_prayer_wheels")
	)
	z.call("u", "honey_milk_pitcher", Vector3(-8.0, 3.6, 13.8), "Pour a cup from the Honey-Milk Sacramental Pitcher", func() -> void:
		host.call("action_take_honey_milk")
	, "loot")
	z.call("u", "great_wheel", Vector3(8.0, 3.8, 14.2), "Turn the Gilded Great Kora Wheel", func() -> void:
		host.call("action_spin_prayer_wheels")
		host.call("note", "great_wheel")
	, "use", {"shapes": [great_wheel]})
