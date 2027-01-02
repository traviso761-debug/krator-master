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

	# ---- 4. Shaded Cloister Ceilings, Sweeping Upturned Red-Tiled Monsoon Eaves & Sunlit Dukhang Gilt Roof Crown!
	k.call("bx", "sk.teak",     Vector3( -9.0, 6.12,  15.0), Vector3(18.0, 0.24,  6.40), true)
	k.call("bx", "sk.teak",     Vector3(  9.0, 6.12,  15.0), Vector3(18.0, 0.24,  6.40), true)
	k.call("bx", "sk.eave.red", Vector3( -9.0, 6.38,  14.4), Vector3(18.4, 0.26,  8.40), false)
	k.call("bx", "sk.eave.red", Vector3(  9.0, 6.38,  14.4), Vector3(18.4, 0.26,  8.40), false)
	k.call("bx", "sk.teak",     Vector3(-15.0, 6.12,  -2.0), Vector3( 6.40, 0.24, 28.4), true)
	k.call("bx", "sk.eave.red", Vector3(-14.4, 6.38,  -2.0), Vector3( 8.40, 0.26, 28.8), false)
	k.call("bx", "sk.teak",     Vector3( 15.0, 6.12,  -2.0), Vector3( 6.40, 0.24, 28.4), true)
	k.call("bx", "sk.eave.red", Vector3( 14.4, 6.38,  -2.0), Vector3( 8.40, 0.26, 28.8), false)
	k.call("bx", "sk.teak",     Vector3( -8.0, 6.12, -14.0), Vector3( 8.20, 0.24,  4.20), true)
	k.call("bx", "sk.eave.red", Vector3( -8.0, 6.38, -13.6), Vector3( 8.20, 0.26,  5.20), false)
	k.call("bx", "sk.teak",     Vector3(  8.0, 6.12, -14.0), Vector3( 8.20, 0.24,  4.20), true)
	k.call("bx", "sk.eave.red", Vector3(  8.0, 6.38, -13.6), Vector3( 8.20, 0.26,  5.20), false)
	# Unbroken North Facade Attic Frieze & Eave Canopy spanning cleanly across Narthex (x=-4..+4, fixes P0-8 eave step!)
	# (Sits strictly above Narthex ceiling +5.76 m, preserving its 3.1 m interior compress-and-release!)
	k.call("bx", "sk.oxblood",  Vector3(-2.00, 6.02, -12.00), Vector3(4.00, 0.56, 0.68), false)
	k.call("bx", "sk.oxblood",  Vector3( 2.00, 6.02, -12.00), Vector3(4.00, 0.56, 0.68), false)
	k.call("bx", "sk.saffron",  Vector3(-2.00, 5.76, -11.62), Vector3(4.00, 0.14, 0.12), false)
	k.call("bx", "sk.saffron",  Vector3( 2.00, 5.76, -11.62), Vector3(4.00, 0.14, 0.12), false)
	k.call("bx", "sk.teal",     Vector3( 0.00, 6.06, -11.63), Vector3(7.20, 0.34, 0.08), false)
	k.call("bx", "sk.eave.red", Vector3(-1.94, 6.38, -13.60), Vector3(3.88, 0.26, 5.20), false)
	k.call("bx", "sk.eave.red", Vector3( 1.94, 6.38, -13.60), Vector3(3.88, 0.26, 5.20), false)
	k.call("bx", "sk.gilt",     Vector3(-1.94, 6.56, -11.12), Vector3(3.88, 0.10, 0.22), false)
	k.call("bx", "sk.gilt",     Vector3( 1.94, 6.56, -11.12), Vector3(3.88, 0.10, 0.22), false)
	# Carved teak eave bracket corbels along inner quadrangle eaves & full-span corbelled cloister tie-beams!
	for bx: float in [-11.0, -6.0, 6.0, 11.0]:
		Parts.corbelled_beam(k, Vector3(bx, 5.84, 15.0), 5.60, false, "sk.cedar", "sk.teak")
	for bz: float in [-10.0, -5.0, 0.0, 5.0, 10.0]:
		Parts.corbelled_beam(k, Vector3(-15.0, 5.84, bz), 5.60, true, "sk.cedar", "sk.teak")
		Parts.corbelled_beam(k, Vector3( 15.0, 5.84, bz), 5.60, true, "sk.cedar", "sk.teak")
	# Exposed painted monsoon-teak & cedar rafter tails lining the underside of West & East inner cloister eaves (Shot 03!)
	for rz_ev: float in [-10.5, -8.4, -6.3, -4.2, -2.1, 0.0, 2.1, 4.2, 6.3, 8.4, 10.5]:
		k.call("bx", "sk.teak",  Vector3(-11.10, 6.20, rz_ev), Vector3(1.65, 0.14, 0.15), false)
		k.call("bx", "sk.cedar", Vector3(-10.65, 6.12, rz_ev), Vector3(0.65, 0.10, 0.18), false)
		k.call("bx", "sk.teak",  Vector3( 11.10, 6.20, rz_ev), Vector3(1.65, 0.14, 0.15), false)
		k.call("bx", "sk.cedar", Vector3( 10.65, 6.12, rz_ev), Vector3(0.65, 0.10, 0.18), false)
	for px_nb: float in [-10.0, -6.0, 6.0, 10.0]:
		Parts.corbelled_beam(k, Vector3(px_nb, 5.84, -14.0), 3.60, false, "sk.cedar", "sk.teak")

	# ---- 4B. SUNLIT MONUMENTAL DUKHANG SOUTH CLERESTORY FACADE & SOLE GILDED SERTOG ROOF CROWN (FIXES P0-9!)
	# Placed on open_kora_court's sunlit layer so the golden tropical sun blazes off the Monastery's sole gilt crest!
	# (Strictly <= +14.76 m < +14.80 m Belfry deck; split cleanly at x = 0.0 for airtight N-S Section Cut!)
	# Exterior sunlit upper crimson frieze, pilasters & carved monsoon-teak eave brackets on Dukhang south wall (z=-15.56)
	for px_df: float in [-13.4, -10.0, -4.0, 4.0, 10.0, 13.4]:
		k.call("bx", "sk.oxblood", Vector3(px_df, 10.10, -15.58), Vector3(0.76, 6.80, 0.16), false)
	k.call("bx", "sk.crimson",  Vector3( -7.10, 13.10, -15.56), Vector3(14.20, 1.48, 0.14), false)
	k.call("bx", "sk.crimson",  Vector3(  7.10, 13.10, -15.56), Vector3(14.20, 1.48, 0.14), false)
	k.call("bx", "sk.teal",     Vector3( -7.00, 13.18, -15.46), Vector3(13.60, 0.48, 0.08), false)
	k.call("bx", "sk.teal",     Vector3(  7.00, 13.18, -15.46), Vector3(13.60, 0.48, 0.08), false)
	k.call("bx", "sk.gilt",     Vector3( -7.10, 12.84, -15.44), Vector3(14.20, 0.10, 0.12), false)
	k.call("bx", "sk.gilt",     Vector3(  7.10, 12.84, -15.44), Vector3(14.20, 0.10, 0.12), false)
	k.call("bx", "sk.saffron",  Vector3( -7.20, 13.78, -15.42), Vector3(14.40, 0.22, 0.36), false)
	k.call("bx", "sk.saffron",  Vector3(  7.20, 13.78, -15.42), Vector3(14.40, 0.22, 0.36), false)
	for br_dx: float in [-13.0, -10.4, -7.8, -5.2, -2.6, 2.6, 5.2, 7.8, 10.4, 13.0]:
		k.call("bx", "sk.teak", Vector3(br_dx, 13.72, -15.04), Vector3(0.22, 0.36, 0.92), false)
	# Sweeping sunlit crimson monsoon eave overhang along Dukhang south facade + raised stepped Gilded Roof Crown!
	k.call("bx", "sk.eave.red", Vector3( -7.40, 14.08, -15.10), Vector3(14.80, 0.24, 1.50), false)
	k.call("bx", "sk.eave.red", Vector3(  7.40, 14.08, -15.10), Vector3(14.80, 0.24, 1.50), false)
	# Monumental Gilded Qiblai Crown Pediment & Rayed-Eye Sertog Finial perched proudly at the leading roof edge (Shot 03!)
	k.call("bx", "sk.gilt",     Vector3( -6.80, 14.30, -15.26), Vector3(13.60, 0.22, 0.96), false)
	k.call("bx", "sk.gilt",     Vector3(  6.80, 14.30, -15.26), Vector3(13.60, 0.22, 0.96), false)
	k.call("bx", "sk.gilt",     Vector3( -3.40, 14.50, -15.22), Vector3( 6.80, 0.24, 0.86), false)
	k.call("bx", "sk.gilt",     Vector3(  3.40, 14.50, -15.22), Vector3( 6.80, 0.24, 0.86), false)
	k.call("bx", "sk.gilt",     Vector3( -1.60, 14.68, -15.20), Vector3( 3.20, 0.18, 0.72), false)
	k.call("bx", "sk.gilt",     Vector3(  1.60, 14.68, -15.20), Vector3( 3.20, 0.18, 0.72), false)
	for cx_fg: float in [-13.4, -7.2, 7.2, 13.4]:
		var fg_p: Array[Vector2] = [Vector2(0.28, 0.00), Vector2(0.36, 0.14), Vector2(0.20, 0.36), Vector2(0.05, 0.56)]
		k.call("lathe_at", "sk.gilt", Vector2(cx_fg, -15.18), fg_p, 10, 14.22)
	# Central Gilded Rayed-Eye Sertog Crest directly on leading axis (x=0, y<=14.78 m < 14.80 m Belfry deck!)
	var sert_p: Array[Vector2] = [Vector2(0.50, 0.00), Vector2(0.58, 0.12), Vector2(0.34, 0.30), Vector2(0.06, 0.54)]
	k.call("lathe_at", "sk.gilt", Vector2(0.0, -15.16), sert_p, 12, 14.24)
	# Sunlit exterior crimson/teal veneer on Upper East Dormitory west facade (x=17.64, strictly clear of all 4 windows!)
	k.call("bx", "sk.crimson",  Vector3(17.64,  7.74, -12.00), Vector3(0.08, 1.00, 31.20), false)
	k.call("bx", "sk.crimson",  Vector3(17.64, 10.98, -12.00), Vector3(0.08, 0.90, 31.20), false)
	k.call("bx", "sk.teal",     Vector3(17.58, 10.96, -12.00), Vector3(0.06, 0.38, 30.60), false)
	k.call("bx", "sk.saffron",  Vector3(17.56, 11.34, -12.00), Vector3(0.10, 0.16, 31.40), false)
	for dp_spec: Array in [[-26.0, 3.2], [-19.0, 5.0], [-11.0, 5.0], [-3.8, 3.4], [2.3, 2.6]]:
		k.call("bx", "sk.crimson", Vector3(17.64, 9.40, float(dp_spec[0])), Vector3(0.08, 2.34, float(dp_spec[1])), false)
	# Sunlit central gilded roof ridge crown directly over the Oath-Stone (split cleanly at x=0 & z=-22 -> Shots 19 & 20!)
	k.call("bx", "sk.gilt", Vector3(-3.00, 14.36, -19.50), Vector3(6.00, 0.24, 5.00), false)
	k.call("bx", "sk.gilt", Vector3( 3.00, 14.36, -19.50), Vector3(6.00, 0.24, 5.00), false)
	k.call("bx", "sk.gilt", Vector3(-3.00, 14.36, -24.50), Vector3(6.00, 0.24, 5.00), false)
	k.call("bx", "sk.gilt", Vector3( 3.00, 14.36, -24.50), Vector3(6.00, 0.24, 5.00), false)
	k.call("bx", "sk.gilt", Vector3(-1.50, 14.58, -20.80), Vector3(3.00, 0.22, 2.40), false)
	k.call("bx", "sk.gilt", Vector3( 1.50, 14.58, -20.80), Vector3(3.00, 0.22, 2.40), false)
	k.call("bx", "sk.gilt", Vector3(-1.50, 14.58, -23.20), Vector3(3.00, 0.22, 2.40), false)
	k.call("bx", "sk.gilt", Vector3( 1.50, 14.58, -23.20), Vector3(3.00, 0.22, 2.40), false)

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

	# Great Wheel Pavilion rich lived-in dressing (lantern-lit crimson back panel, wrapped dado, flanking altars & runner!)
	k.call("bx", "sk.rug",     Vector3( -8.0, 1.814, -13.6), Vector3(3.6, 0.022, 3.8), false)
	k.call("bx", "sk.crimson", Vector3( -8.0, 3.88, -15.56), Vector3(7.4, 1.54, 0.06), false)
	k.call("bx", "sk.oxblood", Vector3( -8.0, 2.42, -15.56), Vector3(7.4, 1.24, 0.14), false)
	k.call("bx", "sk.saffron", Vector3( -8.0, 3.08, -15.53), Vector3(7.5, 0.09, 0.18), false)
	k.call("bx", "sk.teal",    Vector3( -8.0, 4.90, -15.55), Vector3(6.8, 0.48, 0.10), false)
	k.call("bx", "sk.gilt",    Vector3( -8.0, 4.64, -15.53), Vector3(6.9, 0.07, 0.12), false)
	Parts.offerings_stand(k, z, Vector3(-10.8, 1.80, -15.0), lmask)
	Parts.offerings_stand(k, z, Vector3( -5.2, 1.80, -15.0), lmask)

	# Sculpted Terracotta Monsoon Palm Planter Urns, Courtyard Braziers & Stone Watch-Benches tucked cleanly against solid arcade piers!
	for px_p: float in [-10.3, 10.3]:
		for pz_p: float in [-10.3, 10.3]:
			Parts.palm_urn(k, z, Vector3(px_p, 1.80, pz_p), lmask)
	for bx_q: float in [-10.85, 10.85]:
		Parts.legged_bench(k, Vector3(bx_q, 1.80,  3.95), 2.2, true)
		Parts.legged_bench(k, Vector3(bx_q, 1.80, -3.95), 2.2, true)
	# Pilgrim ablution tripod braziers & terracotta water crocks framing the foreground court corners (Shot 03!)
	Parts.bronze_tripod_brazier(k, z, Vector3(-7.4, 1.80, 7.6), lmask, true)
	Parts.bronze_tripod_brazier(k, z, Vector3( 7.4, 1.80, 7.6), lmask, true)
	k.call("cyl", "sk.terra", Vector3(-6.4, 2.12, 8.6), 0.22, 0.64, 12, true)
	k.call("cyl", "sk.brass", Vector3(-6.4, 2.46, 8.6), 0.14, 0.05, 10, false)
	k.call("cyl", "sk.terra", Vector3( 6.4, 2.12, 8.6), 0.22, 0.64, 12, true)
	k.call("cyl", "sk.brass", Vector3( 6.4, 2.46, 8.6), 0.14, 0.05, 10, false)

	# East Forecourt Vigil Lamp Offering Trough & Carved Xanadu Syllabary Prayer Stele
	var mats_ref: RefCounted = z.get("mats")
	var m_wax: Material = mats_ref.call("mat", "sk.wax") as Material
	var m_flm: Material = mats_ref.call("mat", "sk.glow.candle") as Material
	k.call("bx", "sk.oxblood", Vector3(8.0, 2.34, -14.5), Vector3(3.4, 1.08, 0.96), true)
	k.call("bx", "sk.gilt",    Vector3(8.0, 2.92, -14.5), Vector3(3.5, 0.08, 1.02), false)
	for li in 5:
		var lx := 6.6 + float(li) * 0.70
		k.call("cyl", "sk.gilt", Vector3(lx, 3.04, -14.5), 0.12, 0.16, 10, false)
		Parts.tapered_flame(z, Vector3(lx, 3.10, -14.5), 1.05, m_wax, m_flm, lmask, true)
	# Stepped basalt-and-brass cardinal incense plinths with glowing censers & numeric azimuth plaques!
	for cp: Array in [
		[Vector3(  0.0, 1.80, -8.55), Vector3(-50.0,   0.0, 0.0), "0"],
		[Vector3(  8.55, 1.80,  0.0), Vector3(-50.0, -90.0, 0.0), "90"],
		[Vector3(  0.0, 1.80,  8.55), Vector3(-50.0, 180.0, 0.0), "180"],
		[Vector3( -8.55, 1.80,  0.0), Vector3(-50.0,  90.0, 0.0), "270"],
	]:
		var bp: Vector3 = cp[0]
		k.call("bx",  "sk.sand",     bp + Vector3(0.0, 0.08, 0.0), Vector3(0.78, 0.18, 0.78), true)
		k.call("bx",  "sk.basalt.d", bp + Vector3(0.0, 0.24, 0.0), Vector3(0.56, 0.22, 0.56), false)
		k.call("bx",  "sk.brass",    bp + Vector3(0.0, 0.37, 0.0), Vector3(0.60, 0.05, 0.60), false)
		k.call("cyl", "sk.bronze.c", bp + Vector3(0.0, 0.48, 0.0), 0.16, 0.18, 12, false)
		k.call("cyl", "sk.ember",    bp + Vector3(0.0, 0.57, 0.0), 0.11, 0.05, 10, false)
		Parts.num_plaque(z, bp + Vector3(0.0, 0.34, 0.0) + (bp.normalized() * Vector3(0.28, 0.0, 0.28)), cp[1] as Vector3, str(cp[2]), lmask)

	# ---- 7. Warm Crimson Temple Cloister Lanterns (2 active lamps within 25-lamp budget; South Cloister sunlit!)
	Parts.hanging_lamp(z, Vector3(0.0, 5.10, 15.0), 5.98, "sk.glow.candle", "crimson")
	for ls: Array in [
		[Vector3( -8.0, 5.25, -12.6), true],
		[Vector3(  8.0, 5.25, -12.8), false],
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
