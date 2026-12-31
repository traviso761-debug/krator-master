extends RefCounted
## ZONE II: open_kora_court — SUNLIT 16 m RAYED-EYE OPEN-KORA QUADRANGLE & WATCH CLOISTERS (y = +1.8 m)!
## Houses:
##   - Colossal 16 m inlaid Eight-Spoked Rayed-Eye Mandala & Central Ablution Fountain
##   - Unbroken 360-deg clockwise Eyes-Open Kora pilgrimage path (completing all 4 compass checkpoints
##     in-world grants event.sekrid_kora_completed in KQuestFlags!)
##   - Three shaded Crimson-and-Saffron Watch-Cloister Arcades lined with spinning copper prayer wheels
##   - Great Eight-Spoked Victory Prayer-Wheel Pavilion (Cross-Zone Link #2: opens Dukhang clerestory louvers!)
##   - Vigil Lamp & Incense Forecourt Porch flanking the Oxblood Compression Narthex!

const Parts := preload("res://sekrid_monastery/sk_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Continuous Courtyard & Cloister Floor Slabs at y = +1.80 m!
	# Over Bearing Vault (z=-10..+18): 1.20 m solid (+0.60..+1.80, cleanly over +0.44 ceiling!).
	# Over Chime Crypt (z=-16..-10): 0.78 m solid (+1.02..+1.80, cleanly over +0.84..+1.04 Crypt ceiling!).
	k.call("bx", "sk.trav", Vector3( -6.0, 1.20,  1.0), Vector3(12.0, 1.20, 22.0), true)
	k.call("bx", "sk.trav", Vector3(  6.0, 1.20,  1.0), Vector3(12.0, 1.20, 22.0), true)
	k.call("bx", "sk.trav", Vector3( -9.0, 1.20, 15.0), Vector3(18.0, 1.20,  6.0), true)
	k.call("bx", "sk.trav", Vector3(  9.0, 1.20, 15.0), Vector3(18.0, 1.20,  6.0), true)
	k.call("bx", "sk.trav", Vector3(-15.0, 1.20,  1.0), Vector3( 6.0, 1.20, 22.0), true)
	k.call("bx", "sk.trav", Vector3( 15.0, 1.20,  1.0), Vector3( 6.0, 1.20, 22.0), true)
	# North apron strip z = -16..-10 (split at x=0 for N-S section cut; bottom +1.02 -> ZERO Crypt protrusion!)
	k.call("bx", "sk.trav", Vector3( -9.0, 1.41, -13.0), Vector3(18.0, 0.78,  6.0), true)
	k.call("bx", "sk.trav", Vector3(  9.0, 1.41, -13.0), Vector3(18.0, 0.78,  6.0), true)

	# Continuous section-cut poché plugs across x = -0.06 & flanking subterranean earth behind Bearing Vault!
	k.call("bx", "sk.poche", Vector3(-0.06, 1.18,   4.0), Vector3(0.14, 1.12, 28.0), false)
	k.call("bx", "sk.poche", Vector3(-0.06, 1.41, -13.0), Vector3(0.14, 0.70,  5.8), false)
	k.call("bx", "sk.poche", Vector3(-0.06, -1.50, 14.0), Vector3(0.14, 6.40,  7.8), false)
	k.call("bx", "sk.poche", Vector3(-15.92, -2.10,  1.96), Vector3(3.84, 6.60, 31.92), false)
	k.call("bx", "sk.poche", Vector3( 15.92, -2.10, 12.96), Vector3(3.84, 6.60,  9.92), false)

	# ---- 2. Outer Perimeter Watch-Cloister Walls (h = 4.20 m -> top +6.00 m; owns z=+18 & x=+-18!)
	k.call("wall", "sk.crimson", Vector3(-18.0, 1.8, 18.0), Vector3(18.0, 1.8, 18.0), 4.2, 0.65, [
		{"u": 18.0, "w": 4.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.crimson", Vector3(-18.0, 1.8, -16.0), Vector3(-18.0, 1.8, 18.0), 4.2, 0.65, [
		{"u": 14.0, "w": 3.2, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.crimson", Vector3( 18.0, 1.8, -16.0), Vector3( 18.0, 1.8, 18.0), 4.2, 0.65, [
		{"u": 14.0, "w": 3.2, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	# Close short north ends of kora_west_walk (x=-18..-14) & kora_east_walk (x=+14..+18) cleanly at z=-16
	# (Zone IV & V own z=-16 beyond x=+-14, so Zone II draws NO wall on z=-16!)
	k.call("bx", "sk.poche", Vector3(-0.06, 5.48, 18.0), Vector3(0.14, 0.96, 0.44), false)

	# ---- 3. Sunlit Inner Courtyard Colonnade Arcades (South z=+12, West x=-12, East x=+12, North Pavilions!)
	# Open pointed-arch arcades framing the 16 m Rayed-Eye Mandala & casting deep monsoon shade!
	k.call("wall", "sk.lime", Vector3(-12.0, 1.8, 12.0), Vector3(12.0, 1.8, 12.0), 4.2, 0.60, [
		{"u":  4.0, "w": 3.8, "y": -0.02, "h": 3.32, "orders": 1, "head": "point"},
		{"u": 12.0, "w": 6.0, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
		{"u": 20.0, "w": 3.8, "y": -0.02, "h": 3.32, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.lime", Vector3(-12.0, 1.8, -12.0), Vector3(-12.0, 1.8, 12.0), 4.2, 0.60, [
		{"u":  4.5, "w": 3.6, "y": -0.02, "h": 3.32, "orders": 1, "head": "point"},
		{"u": 12.0, "w": 4.4, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
		{"u": 19.5, "w": 3.6, "y": -0.02, "h": 3.32, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.lime", Vector3( 12.0, 1.8, -12.0), Vector3( 12.0, 1.8, 12.0), 4.2, 0.60, [
		{"u":  4.5, "w": 3.6, "y": -0.02, "h": 3.32, "orders": 1, "head": "point"},
		{"u": 12.0, "w": 4.4, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
		{"u": 19.5, "w": 3.6, "y": -0.02, "h": 3.32, "orders": 1, "head": "point"},
	])
	# North Pavilions (Great Wheel Pavilion West & Vigil Lamp Porch East) opening cleanly into the court!
	k.call("wall", "sk.lime", Vector3(-12.0, 1.8, -12.0), Vector3( -4.0, 1.8, -12.0), 4.2, 0.60, [
		{"u": 4.0, "w": 4.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.lime", Vector3(  4.0, 1.8, -12.0), Vector3( 12.0, 1.8, -12.0), 4.2, 0.60, [
		{"u": 4.0, "w": 4.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	# Corner piers + glazed teal solar-roundel friezes crowning all 4 quadrangle facades!
	for cx: float in [-12.0, 12.0]:
		for cz: float in [-12.0, 12.0]:
			k.call("bx", "sk.oxblood", Vector3(cx, 3.90, cz), Vector3(0.76, 4.18, 0.76), true)
	k.call("bx", "sk.teal",    Vector3(  0.0, 5.56,  11.66), Vector3(23.0, 0.42, 0.08), false)
	k.call("bx", "sk.teal",    Vector3(-11.66, 5.56,   0.0), Vector3(0.08, 0.42, 23.0), false)
	k.call("bx", "sk.teal",    Vector3( 11.66, 5.56,   0.0), Vector3(0.08, 0.42, 23.0), false)
	k.call("bx", "sk.saffron", Vector3(  0.0, 5.84,  11.64), Vector3(23.4, 0.14, 0.12), false)
	k.call("bx", "sk.saffron", Vector3(-11.64, 5.84,   0.0), Vector3(0.12, 0.14, 23.4), false)
	k.call("bx", "sk.saffron", Vector3( 11.64, 5.84,   0.0), Vector3(0.12, 0.14, 23.4), false)

	# ---- 4. Shaded Cloister Ceilings & Sweeping Upturned Red-Tiled Monsoon Eaves (2.4 m overhang!)
	k.call("bx", "sk.teak",     Vector3( -9.0, 6.12,  15.0), Vector3(18.0, 0.24,  6.40), true)
	k.call("bx", "sk.teak",     Vector3(  9.0, 6.12,  15.0), Vector3(18.0, 0.24,  6.40), true)
	k.call("bx", "sk.eave.red", Vector3( -9.0, 6.38,  14.4), Vector3(18.4, 0.26,  8.40), false)
	k.call("bx", "sk.eave.red", Vector3(  9.0, 6.38,  14.4), Vector3(18.4, 0.26,  8.40), false)
	k.call("bx", "sk.teak",     Vector3(-15.0, 6.12,  -2.0), Vector3( 6.40, 0.24, 28.4), true)
	k.call("bx", "sk.eave.red", Vector3(-14.4, 6.38,  -2.0), Vector3( 8.40, 0.26, 28.8), false)
	k.call("bx", "sk.teak",     Vector3( 15.0, 6.12,  -2.0), Vector3( 6.40, 0.24, 28.4), true)
	k.call("bx", "sk.eave.red", Vector3( 14.4, 6.38,  -2.0), Vector3( 8.40, 0.26, 28.8), false)
	k.call("bx", "sk.teak",     Vector3( -8.0, 6.12, -14.0), Vector3( 8.20, 0.24,  4.20), true)
	k.call("bx", "sk.eave.red", Vector3( -8.0, 6.38, -13.6), Vector3( 8.40, 0.26,  5.20), false)
	k.call("bx", "sk.teak",     Vector3(  8.0, 6.12, -14.0), Vector3( 8.20, 0.24,  4.20), true)
	k.call("bx", "sk.eave.red", Vector3(  8.0, 6.38, -13.6), Vector3( 8.40, 0.26,  5.20), false)
	# Full-span monsoon-teak ceiling tie-beams anchored cleanly 4 cm below wall top (ZERO coplanar!)
	for bx: float in [-11.0, -6.0, 6.0, 11.0]:
		k.call("bx", "sk.cedar", Vector3(bx, 5.84, 15.0), Vector3(0.30, 0.24, 5.80), false)
	for bz: float in [-10.0, -5.0, 0.0, 5.0, 10.0]:
		k.call("bx", "sk.cedar", Vector3(-15.0, 5.84, bz), Vector3(5.80, 0.24, 0.30), false)
		k.call("bx", "sk.cedar", Vector3( 15.0, 5.84, bz), Vector3(5.80, 0.24, 0.30), false)

	# ---- 5. Gentle 4-step Sandstone Thresholds (+1.8 -> +2.4 m, 15.0 cm risers) to Dukhang, Reliquary & Abbot's Cloister!
	k.call("stair_flight", "sk.sand", Vector3(  0.00, 1.80, -10.80), Vector3(  0.00, 2.40, -12.00), 4.0, 4)
	k.call("stair_flight", "sk.sand", Vector3( -5.20, 1.80, -14.00), Vector3( -4.00, 2.40, -14.00), 2.1, 4)
	k.call("stair_flight", "sk.sand", Vector3(  5.20, 1.80, -14.00), Vector3(  4.00, 2.40, -14.00), 2.1, 4)
	k.call("stair_flight", "sk.sand", Vector3(-16.70, 1.80,  -2.00), Vector3(-17.95, 2.40,  -2.00), 3.0, 4)
	k.call("stair_flight", "sk.sand", Vector3( 16.70, 1.80,  -2.00), Vector3( 17.95, 2.40,  -2.00), 3.0, 4)

	# ---- 6. SUNLIT 16 m RAYED-EYE MANDALA, GREAT VICTORY PRAYER WHEEL & SPINNING KORA WHEELS!
	Parts.rayed_eye_mandala(k, z, Vector3(0.0, 1.80, 0.0), lmask)
	var all_wheels: Array[Node3D] = []
	all_wheels.append_array(Parts.prayer_wheel_bank(k, z, Vector3( -8.5, 1.8,  17.30), true,  8, lmask))
	all_wheels.append_array(Parts.prayer_wheel_bank(k, z, Vector3(  8.5, 1.8,  17.30), true,  8, lmask))
	all_wheels.append_array(Parts.prayer_wheel_bank(k, z, Vector3(-17.30, 1.8,   5.2), false, 8, lmask))
	all_wheels.append_array(Parts.prayer_wheel_bank(k, z, Vector3( 17.30, 1.8,   5.2), false, 8, lmask))
	var great_wheel: Node3D = Parts.great_victory_wheel(k, z, Vector3(-8.0, 1.8, -14.0), lmask)
	all_wheels.append(great_wheel)
	z.set_meta("prayer_wheels", all_wheels)

	# Sculpted Terracotta Monsoon Palm Planter Urns anchoring the 4 corners of the open Rayed-Eye Quadrangle!
	for px_p: float in [-10.3, 10.3]:
		for pz_p: float in [-10.3, 10.3]:
			Parts.palm_urn(k, z, Vector3(px_p, 1.80, pz_p), lmask)

	# East Forecourt Vigil Lamp Offering Trough & Carved Xanadu Syllabary Prayer Stele
	k.call("bx", "sk.oxblood", Vector3(8.0, 2.34, -14.5), Vector3(3.4, 1.08, 0.96), true)
	k.call("bx", "sk.gilt",    Vector3(8.0, 2.92, -14.5), Vector3(3.5, 0.08, 1.02), false)
	for li in 5:
		var lx := 6.6 + float(li) * 0.70
		k.call("cyl", "sk.gilt",        Vector3(lx, 3.04, -14.5), 0.12, 0.16, 10, false)
		k.call("cyl", "sk.glow.candle", Vector3(lx, 3.16, -14.5), 0.06, 0.12, 8,  false)
	# Stepped basalt-and-brass cardinal incense plinths carrying numeric azimuth plaques (ZERO floating plaques!)
	for cp: Array in [
		[Vector3(  0.0, 1.80, -8.55), Vector3(-50.0,   0.0, 0.0), "0"],
		[Vector3(  8.55, 1.80,  0.0), Vector3(-50.0, -90.0, 0.0), "90"],
		[Vector3(  0.0, 1.80,  8.55), Vector3(-50.0, 180.0, 0.0), "180"],
		[Vector3( -8.55, 1.80,  0.0), Vector3(-50.0,  90.0, 0.0), "270"],
	]:
		var bp: Vector3 = cp[0]
		k.call("bx",  "sk.sand",     bp + Vector3(0.0, 0.08, 0.0), Vector3(0.76, 0.18, 0.76), false)
		k.call("bx",  "sk.basalt.d", bp + Vector3(0.0, 0.24, 0.0), Vector3(0.56, 0.22, 0.56), false)
		k.call("bx",  "sk.brass",    bp + Vector3(0.0, 0.37, 0.0), Vector3(0.60, 0.05, 0.60), false)
		k.call("cyl", "sk.bronze.c", bp + Vector3(0.0, 0.48, 0.0), 0.14, 0.14, 10, false)
		Parts.num_plaque(z, bp + Vector3(0.0, 0.34, 0.0) + (bp.normalized() * Vector3(0.28, 0.0, 0.28)), cp[1] as Vector3, str(cp[2]), lmask)

	# ---- 7. Warm Crimson Temple Cloister Lanterns (3 lamps within budget; clear of Great Wheel crossbar!)
	for ls: Array in [
		[Vector3( -8.0, 5.25, -12.6), true],
		[Vector3(  8.0, 5.25, -12.8), false],
		[Vector3(  0.0, 5.10,  15.0), false],
	]:
		var lp: Vector3 = ls[0]
		Parts.hanging_lamp(z, lp, 5.98, "sk.glow.candle", "crimson")
		z.call("lamp", lp - Vector3(0, 0.16, 0), Color(1.00, 0.66, 0.28), 5.2, 18.0, bool(ls[1]))

	# ---- 8. Interactive Prompts ([E] & [Alt])
	z.call("u", "great_victory_wheel", Vector3(-8.0, 3.2, -12.6), "Turn the Great Eight-Spoked Victory Prayer Wheel", func() -> void:
		host.call("action_turn_great_wheel")
	, "use", {"shapes": [great_wheel]})
	z.call("u", "ablution_fountain", Vector3(0.0, 2.6, 2.5), "Rinse hands at the Unclosing-Eye Ablution Basin", func() -> void:
		host.call("action_use_ablution_fountain")
	)
	z.call("u", "kora_prayer_wheels", Vector3(-8.5, 3.1, 16.3), "Spin the South Watch-Cloister Prayer Wheels", func() -> void:
		host.call("action_spin_kora_wheels")
	)
	z.call("u", "rayed_eye_mandala", Vector3(0.0, 2.5, 7.6), "Walk the Eyes-Open Rayed-Eye Kora Circuit", func() -> void:
		host.call("action_advance_kora_circuit")
	, "look")
