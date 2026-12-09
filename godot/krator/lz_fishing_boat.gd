extends RefCounted
## THE LIZARDMAN FISHING BOAT (2026-12-06; the owner: "give me a lizardman canoe, fishing boat, and cargo ferry for
## lake traffic in the rift"). A Rift soda-lake and terminal-sea fishing & lakecake-harvesting boat (8.6 m by 2.16 m,
## drawing 0.38 m), built procedurally here (no .glb, no paid calls) and bound in RideCars.WATERCRAFT_SPECS as
## `lizardman_fishing_boat`.
##
## THE CRAFT: works Basilisk's East Bay weirs, Komodo's cataract river mouths, The Tubes' sea-weir, and Gila's
## hypersaline lakecake grounds (LIZARDMEN-CENSUS.md sections 3-5). Built strictly to Lizardman laws:
##   - Zero mast, zero sail, zero flags/banners, zero ferrous iron or steel, zero woven plant cloth.
##   - 9 external hexapod-bone ribs (odd count 9) clasping a black-lacquered bottom, bundled marsh-reed topsides and
##     oxblood sheer strake; upturned curled horn stem and sternpost, bilateral Shang bronze taotie bow plate, mirrored
##     bronze leiwen friezes (with 'the Lie' fracture) and cast-bronze spiral eyes.
##   - 5-rib pointed-arch bone & cured-hide sun shelter (odd count 5, ribs crossing past the cusp as horns, inset cane
##     liner, bone stanchions to the gunwale — never a round mudhif arch) over the aft work thwart.
##   - 5 sweep blades (odd count 5: 4 side sweeps + 1 starboard-quarter steering sweep) on bone-and-bronze thole forks.
##   - Bow forked Shang-bronze harpoon pulpit with barbed bronze harpoon, coiled reed line, and a curved bone lure boom
##     suspending a swinging pierced-bronze spiral-eye night-fishing brazier (Pivot_Lantern).
##   - Gear aboard: sinew/reed gill-net heap with gourd & bone floats (+ drying drape over starboard gunwale), lacquered
##     live-well with cane lattice lid, 3 split-cane creels of armored Rift scale-fish, conical cane weir trap, pressed
##     olive-green Gila lakecake slabs, and a coiled whorl clay water jar.
const F := preload("res://krator/xa_longtail_ferry.gd")
const C := preload("res://krator/lz_canoe.gd")

const ZS := -4.2             # stern stem head
const ZB := 4.4              # bow stem head
const Z_MID := -0.1
const BEAM := 2.16
const DRAFT := 0.38
const TH := 0.042
const DECK_Y := 0.12         # split-cane floor sole
const FLOOR_Z0 := -3.65
const FLOOR_Z1 := 3.20       # forward bulkhead; foredeck covers bow beyond it
const SEAT_Y := F.SEAT_Y     # 0.47 m over DECK_Y
const THWARTS := [[-1.25, 1.0], [1.18, -1.0]]   # [z, seated face dir: +1 bow, -1 stern (clear of net heap)]
const THWART_D := 0.26
const RIB_ZS := [-3.2, -2.4, -1.6, -0.8, 0.0, 0.8, 1.6, 2.4, 3.2]  # 9 external bone ribs (odd)
const AWN_Z0 := -2.10        # 5-rib pointed bone & hide sun shelter over aft thwart
const AWN_Z1 := -0.65
const AWN_POST_H := 0.56     # bone stanchions from gunwale to shelter eave
const AWN_RIDGE := DECK_Y + 2.26
const NET_Z0 := 1.55         # gill-net heap forward of forward thwart
const NET_Z1 := 3.05
const STEER_Z := -3.35
const HELM := Vector3(0.0, DECK_Y, -2.95)
const LAMP_FOOT := Vector3(0.16, 0.0, 3.48)
const LAMP_TIP := Vector3(0.22, 2.08, 4.92)
const RAIL_H := 0.90
const FEET_AHEAD := 0.43
const FEET_OUT := 0.36
const HIP_X_MIN := 0.32
const NZ := 44
const TS := F.TS

const SPEC := {
	"native": "lz_fishing_boat", "variant": "", "culture": "lizardmen",
	"factions": ["lizardmen"],
	"bounds_whd": [4.364, 3.089, 9.810], "draft_m": DRAFT, "deck_y": DECK_Y,
	"hull_len_m": 8.6, "beam_m": BEAM,
	"helm_offset": HELM,
	"passenger_offsets": [Vector3(-0.36, DECK_Y, 0.05), Vector3(0.38, DECK_Y, 0.05)],
	"deck": {"x": 0.44, "z": 0.35, "y": DECK_Y},
	"walk_deck": {"deck_size": Vector3(1.55, 0.20, 6.4), "deck_y": DECK_Y - 0.10},
	"speed_mps": 2.9, "turn_rate_rad_s": 0.48,
	"slots": [], "default_slots": [],
	"pivots": ["Pivot_Oar_0", "Pivot_Oar_1", "Pivot_Oar_2", "Pivot_Oar_3", "Pivot_SteeringSweep", "Pivot_Lantern"],
	"crew": {"people": "lizardmen", "tiers": [["iguana_fisher", 0.65], ["skink_forager", 0.25], ["gila_venom_spitter", 0.10]]},
	"bench_seats": [
		{"seat": Vector3(-0.4200, 0.59, -1.25), "yaw": 0.0000, "clip": "ual_sit"},
		{"seat": Vector3(0.4200, 0.59, -1.25), "yaw": 0.0000, "clip": "ual_sit_talk"},
		{"seat": Vector3(-0.4200, 0.59, 1.18), "yaw": 3.1416, "clip": "ual_sit"},
		{"seat": Vector3(0.4200, 0.59, 1.18), "yaw": 3.1416, "clip": "ual_sit_talk"},
	],
}


# ========================================================================================================== hull lines
static func half_beam(z: float) -> float:
	if z >= Z_MID:
		var f := clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0)
		return BEAM * 0.5 * pow(maxf(1.0 - pow(f, 1.85), 0.0), 0.80)
	var a := clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0)
	return BEAM * 0.5 * pow(maxf(1.0 - pow(a, 1.95), 0.0), 0.76)


static func sheer(z: float) -> float:
	if z >= Z_MID:
		return 0.68 + 0.58 * pow(clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0), 2.2)
	return 0.68 + 0.42 * pow(clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0), 2.1)


static func keel(z: float) -> float:
	if z >= Z_MID:
		return -DRAFT + 0.48 * pow(clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0), 2.5)
	return -DRAFT + 0.42 * pow(clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0), 2.6)


static func section(z: float, t: float, s: float) -> Vector3:
	var k := keel(z)
	var h := sheer(z)
	var x := half_beam(z) * pow(sin(t * PI * 0.5), 0.84)
	var y := k + (h - k) * (1.0 - cos(t * PI * 0.5))
	return Vector3(s * x, y, z)


static func outer_half_width(z: float, y: float) -> float:
	var k := keel(z)
	var h := sheer(z)
	var c := clampf(1.0 - (y - k) / maxf(h - k, 1e-4), 0.0, 1.0)
	var t := acos(c) * 2.0 / PI
	return half_beam(z) * pow(sin(t * PI * 0.5), 0.84)


static func deck_half_width(z: float, y: float) -> float:
	return maxf(outer_half_width(z, y) - TH, 0.0)


static func _z_at(i: int) -> float:
	return ZS + (ZB - ZS) * float(i) / float(NZ)


# ========================================================================================================== hull & decks
static func _hull(g: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var P: Array = []
		var N: Array = []
		for i in NZ + 1:
			var row: Array = []
			for t: float in TS:
				row.append(section(_z_at(i), t, s))
			P.append(row)
		for i in NZ + 1:
			var nrow: Array = []
			for j in TS.size():
				var dz: Vector3 = (P[mini(i + 1, NZ)][j] as Vector3) - (P[maxi(i - 1, 0)][j] as Vector3)
				var dt: Vector3 = (P[i][mini(j + 1, TS.size() - 1)] as Vector3) - (P[i][maxi(j - 1, 0)] as Vector3)
				var n := dz.cross(dt)
				if n.length() < 1e-8:
					n = Vector3(s, 0.0, 0.0)
				n = n.normalized()
				var tj: float = TS[j]
				if n.dot(Vector3(s * sin(tj * PI * 0.5), -cos(tj * PI * 0.5), 0.0)) < 0.0:
					n = -n
				nrow.append(n)
			N.append(nrow)
		for i in NZ:
			var zm := (_z_at(i) + _z_at(i + 1)) * 0.5
			for j in TS.size() - 1:
				var tm: float = (float(TS[j]) + float(TS[j + 1])) * 0.5
				var m := "lz_lacq_black" if tm < 0.60 else ("lz_reed" if tm < 0.84 else "lz_lacq_oxblood")
				F._quad(g, m, [P[i][j], P[i + 1][j], P[i + 1][j + 1], P[i][j + 1]], [N[i][j], N[i + 1][j], N[i + 1][j + 1], N[i][j + 1]])
				if j >= 4 and zm > FLOOR_Z0 - 0.15 and zm < FLOOR_Z1 + 0.15:
					var q: Array = []
					var qn: Array = []
					var folded := false
					for ij: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
						var pin: Vector3 = (P[ij[0]][ij[1]] as Vector3) - (N[ij[0]][ij[1]] as Vector3) * TH
						if pin.x * s < 0.012:
							folded = true
						q.append(pin)
						qn.append(-(N[ij[0]][ij[1]] as Vector3))
					if not folded and ((q[1] as Vector3).z - (q[0] as Vector3).z) > 0.01 and ((q[2] as Vector3).z - (q[3] as Vector3).z) > 0.01:
						F._quad(g, "lz_cane_along", q, qn)
		# Gunwale cap & dark reed wale
		var top := TS.size() - 1
		var wale: Array = []
		for i in range(1, NZ - 1):
			var a: Vector3 = P[i][top]
			var b: Vector3 = P[i + 1][top]
			var ai: Vector3 = a - (N[i][top] as Vector3) * TH
			var bi: Vector3 = b - (N[i + 1][top] as Vector3) * TH
			if ai.x * s < 0.005 or bi.x * s < 0.005:
				continue
			F._quad(g, "lz_reed_dark", [a, b, bi, ai], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
		for i in NZ + 1:
			wale.append((P[i][top] as Vector3) + (N[i][top] as Vector3) * 0.014 + Vector3(0.0, -0.025, 0.0))
		F._tube(g, "lz_reed_dark", wale, 0.028, 6, true)

	# 9 external hexapod-bone ribs (odd count 9!) clasping outside the hull
	for rz: float in RIB_ZS:
		var rpts: Array = []
		var rrads: Array = []
		var yh := sheer(rz)
		var wo := outer_half_width(rz, yh) + 0.028
		rpts.append(Vector3(-wo - 0.04, yh + 0.09, rz))
		for k in 13:
			var u := -1.0 + 2.0 * float(k) / 12.0
			var s := -1.0 if u < 0.0 else 1.0
			var t := clampf(absf(u), 0.0, 1.0)
			var sp := section(rz, t, s)
			var out_n := Vector3(s * sin(t * PI * 0.5), -cos(t * PI * 0.5), 0.0).normalized()
			rpts.append(sp + out_n * 0.024)
		rpts.append(Vector3(wo + 0.04, yh + 0.09, rz))
		for k in rpts.size():
			var edge := absf(float(k) / float(rpts.size() - 1) - 0.5) * 2.0
			rrads.append(lerpf(0.034, 0.022, pow(edge, 2.0)))
		F._tube(g, "lz_bone", rpts, rrads, 7, true)
		for s: float in [-1.0, 1.0]:
			var gp := section(rz, 1.0, s)
			F._tube(g, "lz_rope", [gp + Vector3(0.0, -0.03, -0.035), gp + Vector3(0.0, -0.03, 0.035)], 0.036, 6, true)

	# Curled horn stem (+Z) with Shang bronze taotie plate, curled horn sternpost (-Z), mirrored leiwen & spiral eyes
	C.add_horn(g, "lz_horn", Vector3(0.0, sheer(ZB) - 0.10, ZB - 0.16), PI, 1.28, 0.088, 0.65, 0.18)
	C.add_horn(g, "lz_horn", Vector3(0.0, sheer(ZS) - 0.10, ZS + 0.16), 0.0, 1.05, 0.076, 0.58, 0.15)
	C.add_taotie_plate(g, Vector3(0.0, sheer(ZB) + 0.24, ZB - 0.04), Basis.IDENTITY, 0.34, 0.32)
	for s: float in [-1.0, 1.0]:
		var ez := 3.32
		var ey := 0.76
		var ex := s * (outer_half_width(ez, ey) + 0.014)
		var slope_yaw := -s * atan2(outer_half_width(ez - 0.25, ey) - outer_half_width(ez + 0.25, ey), 0.5)
		var bs := Basis(Vector3.UP, s * PI * 0.5 + slope_yaw)
		C.add_spiral_eye(g, Vector3(ex, ey, ez), bs * Vector3(0, 0, 1), 0.125, s < 0.0)
		var lz_z := 2.25
		var lz_y := 0.64
		var lz_x := s * (outer_half_width(lz_z, lz_y) + 0.012)
		C.add_leiwen_panel(g, Vector3(lz_x, lz_y, lz_z), Basis(Vector3.UP, s * PI * 0.5), 0.62, 0.18, 3, s < 0.0, "lz_lacq_black")


static func _decks(g: Dictionary) -> void:
	var nseg := 32
	for k in nseg:
		var z0 := FLOOR_Z0 + (FLOOR_Z1 - FLOOR_Z0) * float(k) / float(nseg)
		var z1 := FLOOR_Z0 + (FLOOR_Z1 - FLOOR_Z0) * float(k + 1) / float(nseg)
		var w0 := deck_half_width(z0, DECK_Y)
		var w1 := deck_half_width(z1, DECK_Y)
		F._quad(g, "lz_cane", [Vector3(-w0, DECK_Y, z0), Vector3(w0, DECK_Y, z0), Vector3(w1, DECK_Y, z1), Vector3(-w1, DECK_Y, z1)],
			[Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	# Foredeck & aft stem cap + bulkheads
	for end_s: float in [-1.0, 1.0]:
		var z_in := FLOOR_Z1 if end_s > 0.0 else FLOOR_Z0
		var z_tip := (ZB - 0.14) if end_s > 0.0 else (ZS + 0.14)
		var nf := 8
		for k in nf:
			var za := lerpf(z_in, z_tip, float(k) / float(nf))
			var zb := lerpf(z_in, z_tip, float(k + 1) / float(nf))
			if za > zb:
				var tmp := za; za = zb; zb = tmp
			var ya := sheer(za) - 0.05
			var yb := sheer(zb) - 0.05
			var wa := deck_half_width(za, ya)
			var wb := deck_half_width(zb, yb)
			var nn := Vector3(0.0, yb - ya, zb - za).cross(Vector3.RIGHT).normalized()
			if nn.y < 0.0:
				nn = -nn
			F._quad(g, "lz_lacq_oxblood", [Vector3(-wa, ya, za), Vector3(wa, ya, za), Vector3(wb, yb, zb), Vector3(-wb, yb, zb)], [nn, nn, nn, nn])
		var yf := sheer(z_in) - 0.05
		var wf := deck_half_width(z_in, yf)
		var wd := deck_half_width(z_in, DECK_Y)
		F._face(g, "lz_lacq_black", [Vector3(-wd, DECK_Y, z_in), Vector3(wd, DECK_Y, z_in), Vector3(wf, yf, z_in), Vector3(-wf, yf, z_in)],
			Vector3(0.0, 0.35, z_in + end_s * 1.0))
	C.add_spiral_eye(g, Vector3(0.0, (DECK_Y + sheer(FLOOR_Z1) - 0.05) * 0.5, FLOOR_Z1 - 0.018), Vector3(0, 0, -1), 0.13)

	# 2 bone-and-cane thwarts with centre bone pillars & side knees
	for th: Array in THWARTS:
		var z: float = th[0]
		var yt := DECK_Y + SEAT_Y
		var w := deck_half_width(z, yt)
		F._box(g, "lz_bone", Vector3(0.0, yt - 0.025, z), Vector3(2.0 * w, 0.05, THWART_D))
		F._box(g, "lz_bone_old", Vector3(0.0, DECK_Y + (SEAT_Y - 0.05) * 0.5, z), Vector3(0.09, SEAT_Y - 0.05, 0.09))
		for s: float in [-1.0, 1.0]:
			F._box(g, "lz_lacq_oxblood", Vector3(s * (deck_half_width(z, yt - 0.14) - 0.045), yt - 0.14, z), Vector3(0.06, 0.24, 0.18))

	# Thole blocks & bronze pins for the 5 sweeps (4 side + 1 steering)
	for p: Vector3 in [oar_pin(0), oar_pin(1), oar_pin(2), oar_pin(3), steer_pin()]:
		var s := signf(p.x)
		F._box(g, "lz_bone_old", p + Vector3(-s * 0.02, -0.07, 0.0), Vector3(0.09, 0.13, 0.14))
		for dz: float in [-0.04, 0.04]:
			F._tube(g, "lz_bronze_cast", [p + Vector3(0.0, -0.02, dz), p + Vector3(0.0, 0.11, dz)], 0.014, 6, true)


## Foredeck harpoon pulpit & curved bone night-lure boom (no mast, no sail, no flags!)
static func _pulpit_and_boom(g: Dictionary) -> void:
	# Verdigris Shang-bronze forked harpoon pulpit on the foredeck + racked barbed bronze harpoon
	var hy := sheer(3.62) - 0.05
	var hx := -0.18
	var hz := 3.62
	F._box(g, "lz_lacq_black", Vector3(hx, hy + 0.03, hz), Vector3(0.14, 0.06, 0.16))
	F._tube(g, "lz_bronze_verd", [Vector3(hx, hy + 0.04, hz), Vector3(hx, hy + 0.42, hz + 0.06)], [0.028, 0.022], 8, true)
	for sx: float in [-1.0, 1.0]:
		F._tube(g, "lz_bronze_verd", [Vector3(hx, hy + 0.40, hz + 0.06), Vector3(hx + sx * 0.085, hy + 0.54, hz + 0.08)], [0.018, 0.011], 6, true)
	F._tube(g, "lz_lacq_oxblood", [Vector3(hx, hy + 0.12, 2.35), Vector3(hx, hy + 0.48, 4.18)], 0.016, 7, true)
	F._tube(g, "lz_bronze_cast", [Vector3(hx, hy + 0.48, 4.18), Vector3(hx, hy + 0.52, 4.42)], [0.022, 0.008], 6, true)

	# Curved bone lure boom stepped on the foredeck and lashed to the bow stem
	var lf := Vector3(LAMP_FOOT.x, sheer(LAMP_FOOT.z) - 0.05, LAMP_FOOT.z)
	var mid := lf.lerp(LAMP_TIP, 0.52) + Vector3(0.0, 0.16, 0.0)
	var bpts := F._spline([lf, mid, LAMP_TIP], 5)
	var brads: Array = []
	for k in bpts.size():
		brads.append(lerpf(0.042, 0.022, float(k) / float(bpts.size() - 1)))
	F._tube(g, "lz_bone", bpts, brads, 8, true)
	F._box(g, "lz_bronze_cast", lf + Vector3(0.0, 0.04, 0.0), Vector3(0.12, 0.08, 0.12))
	for k in 3:
		var lp: Vector3 = bpts[2 + k * 2]
		F._tube(g, "lz_rope", [lp + Vector3(0, -0.02, -0.025), lp + Vector3(0, 0.02, 0.025)], 0.038, 6, true)


## Pierced verdigris-bronze spiral-eye night-lure brazier hung from LAMP_TIP (Pivot_Lantern)
static func _lantern(g: Dictionary) -> void:
	F._tube(g, "lz_rope", [Vector3(0, 0.02, 0), Vector3(0, -0.22, 0)], 0.009, 5, true)
	F._tube(g, "lz_bronze_cast", [Vector3(0, -0.22, 0), Vector3(0, -0.27, 0)], [0.025, 0.065], 8, true)
	for y_r: Array in [[-0.29, 0.085], [-0.54, 0.095]]:
		var ring: Array = []
		for k in 13:
			var a := TAU * float(k) / 12.0
			ring.append(Vector3(cos(a) * float(y_r[1]), float(y_r[0]), sin(a) * float(y_r[1])))
		F._tube(g, "lz_bronze_verd", ring, 0.008, 5, false)
	# 5 vertical bronze ribs (odd count 5!) around a glowing turquoise/amber spore-oil bowl
	for k in 5:
		var a := TAU * float(k) / 5.0
		F._tube(g, "lz_bronze_verd", [
			Vector3(cos(a) * 0.055, -0.26, sin(a) * 0.055),
			Vector3(cos(a) * 0.092, -0.40, sin(a) * 0.092),
			Vector3(cos(a) * 0.085, -0.55, sin(a) * 0.085),
		], 0.007, 5, true)
	F._tube(g, "lz_bronze_cast", [Vector3(0, -0.58, 0), Vector3(0, -0.53, 0)], [0.045, 0.096], 10, true)
	F._tube(g, "lz_clay", [Vector3(0, -0.53, 0), Vector3(0, -0.45, 0)], [0.058, 0.068], 10, true)
	F._ball(g, "lz_jade", Vector3(0, -0.43, 0), 0.042, 8, 5)


## Pointed-arch 5-rib bone & cured-hide shelter over the aft thwart
static func shelter_hw(z: float) -> float:
	return deck_half_width(z, sheer(z)) - 0.03


static func shelter_eave_y(z: float) -> float:
	return sheer(z) + AWN_POST_H


static func shelter_y(x: float, z: float) -> float:
	return C.pointed_shelter_y(x, shelter_hw(z), shelter_eave_y(z), AWN_RIDGE)


static func _shelter(g: Dictionary) -> void:
	C.add_pointed_shelter(g, AWN_Z0, AWN_Z1,
		func(z: float) -> float: return shelter_hw(z),
		func(z: float) -> float: return shelter_eave_y(z), AWN_RIDGE, 5, 0.034, 0.20)
	# 3 pairs of bone stanchions per side (odd count 3 per side) carrying the shelter eaves down to the gunwale
	for pz: float in [AWN_Z0 + 0.06, (AWN_Z0 + AWN_Z1) * 0.5, AWN_Z1 - 0.06]:
		var hw := shelter_hw(pz)
		var yg := sheer(pz) - 0.02
		var ye := shelter_eave_y(pz) + 0.01
		for s: float in [-1.0, 1.0]:
			var xg := s * (deck_half_width(pz, yg) - 0.03)
			var xe := s * hw
			F._tube(g, "lz_bone", [Vector3(xg, yg, pz), Vector3(xe, ye, pz)], [0.030, 0.025], 7, true)
			F._tube(g, "lz_bronze_cast", [Vector3(xg, yg, pz), Vector3(xg, yg + 0.06, pz)], 0.038, 7, true)


static func net_half_width(z: float) -> float:
	return maxf(0.08, deck_half_width(z, DECK_Y + 0.16) - 0.07)


static func net_y(x: float, z: float) -> float:
	var zc := (NET_Z0 + NET_Z1) * 0.5
	var u := clampf((z - zc) / ((NET_Z1 - NET_Z0) * 0.5), -1.0, 1.0)
	var w := maxf(net_half_width(z), 0.05)
	var v := clampf(x / w, -1.0, 1.0)
	var h := 0.28 * pow(maxf(1.0 - u * u, 0.0), 0.55) * pow(maxf(1.0 - v * v, 0.0), 0.55)
	return DECK_Y + 0.008 + h * (1.0 + 0.16 * sin(z * 10.5 + 1.1) * sin(x * 8.5 + 0.3))


static func _net(g: Dictionary) -> void:
	var nzs := 14
	var nxs := 12
	var grid: Array = []
	for i in nzs + 1:
		var z := lerpf(NET_Z0, NET_Z1, float(i) / float(nzs))
		var w := net_half_width(z)
		var row: Array = []
		for j in nxs + 1:
			var x := lerpf(-w, w, float(j) / float(nxs))
			row.append(Vector3(x, net_y(x, z), z))
		grid.append(row)
	for i in nzs:
		for j in nxs:
			var a: Vector3 = grid[i][j]
			var b: Vector3 = grid[i][j + 1]
			var c: Vector3 = grid[i + 1][j + 1]
			var e: Vector3 = grid[i + 1][j]
			var nn := (c - a).cross(b - e).normalized()
			if nn.y < 0.0:
				nn = -nn
			F._quad(g, "lz_net", [a, b, c, e], [nn, nn, nn, nn])
	# Float line with carved gourd & bone floats
	var line: Array = []
	for k in 15:
		var f := float(k) / 14.0
		var z := lerpf(NET_Z0 + 0.14, NET_Z1 - 0.14, f)
		var x := sin(f * TAU * 1.2 + 0.4) * net_half_width(z) * 0.52
		line.append(Vector3(x, net_y(x, z) + 0.022, z))
	F._tube(g, "lz_rope", line, 0.008, 4, true)
	for k in range(1, 14, 2):
		var p: Vector3 = line[k]
		var q: Vector3 = line[k + 1]
		var d := (q - p).normalized()
		var fm := "lz_gourd" if (k % 4 == 1) else "lz_bone"
		F._tube(g, fm, [p + Vector3(0, 0.02, 0) - d * 0.042, p + Vector3(0, 0.02, 0) + d * 0.042], 0.030, 7, true)


## Drying net fold draped over the starboard gunwale (outside hull, kept separate from inboard gear check)
static func _net_drape(g: Dictionary) -> void:
	var z0 := 1.75
	var z1 := 2.55
	var prof := func(z: float) -> Array:
		var y := sheer(z)
		var wi := deck_half_width(z, y)
		var wo := outer_half_width(z, y)
		var wl := outer_half_width(z, y - 0.30)
		return [
			Vector3(net_half_width(z) * 0.68, net_y(net_half_width(z) * 0.68, z) + 0.01, z),
			Vector3(wi - 0.04, y - 0.09, z),
			Vector3(wi, y + 0.03, z),
			Vector3(wo + 0.04, y + 0.02, z),
			Vector3(wo + 0.05, y - 0.14, z),
			Vector3(wl + 0.06, y - 0.32, z),
		]
	var at := func(u: float, v: float) -> Vector3:
		var z := lerpf(z0, z1, u)
		var pr: Array = prof.call(z)
		var f := clampf(v, 0.0, 1.0) * float(pr.size() - 1)
		var q := mini(int(f), pr.size() - 2)
		var p: Vector3 = (pr[q] as Vector3).lerp(pr[q + 1], f - float(q))
		var hang := clampf((f - 3.0) / 2.0, 0.0, 1.0)
		return p + Vector3(0.0, hang * (0.035 * sin(u * 7.0 + 0.6) - 0.05 * sin(u * PI)), 0.0)
	for fam: float in [-1.0, 1.0]:
		var a := -1.0
		while a < 2.0:
			var run: Array = []
			for j in 21:
				var v := float(j) / 20.0
				var u := a + fam * v * 0.8
				if u >= 0.0 and u <= 1.0:
					run.append(at.call(u, v))
				elif run.size() > 1:
					break
			if run.size() > 1:
				F._tube(g, "lz_rope", run, 0.005, 4, true)
			a += 0.12
	var hem: Array = []
	for k in 15:
		hem.append(at.call(float(k) / 14.0, 1.0))
	F._tube(g, "lz_rope", hem, 0.008, 4, true)
	for k in range(1, 14, 3):
		var p2: Vector3 = hem[k]
		F._tube(g, "lz_gourd", [p2 + Vector3(0, 0, -0.04), p2 + Vector3(0, 0, 0.04)], 0.028, 7, true)


static func add_fish_ellipsoid(g: Dictionary, c: Vector3, rad: Vector3, bs: Basis) -> void:
	var t := {}
	F._ball(t, "lz_scale", Vector3.ZERO, 1.0, 8, 5)
	var S = t["lz_scale"]
	var D = F._s(g, "lz_scale")
	var base: int = D.v.size()
	for k in S.v.size():
		var v: Vector3 = S.v[k]
		var nv: Vector3 = S.n[k]
		D.v.append(c + bs * Vector3(v.x * rad.x, v.y * rad.y, v.z * rad.z))
		D.n.append((bs * Vector3(nv.x / rad.x, nv.y / rad.y, nv.z / rad.z)).normalized())
	for k in S.i.size():
		D.i.append(base + S.i[k])


static func add_creel(g: Dictionary, c: Vector3, r: float, h: float, fish_n: int, seed: int) -> void:
	F._tube(g, "lz_mat_2s", [c, c + Vector3(0, h * 0.5, 0), c + Vector3(0, h, 0)], [r * 0.78, r * 0.98, r], 12, false)
	var bot: Array = []
	for k in 12:
		var a := TAU * float(k) / 12.0
		bot.append(c + Vector3(cos(a) * r * 0.78, 0.006, sin(a) * r * 0.78))
	F._face(g, "lz_mat", bot, c + Vector3(0, 0.5, 0))
	var rim: Array = []
	for k in 13:
		var a2 := TAU * float(k) / 12.0
		rim.append(c + Vector3(cos(a2) * r, h, sin(a2) * r))
	F._tube(g, "lz_bone_old", rim, 0.012, 5, false)
	for k in fish_n:
		var a3 := float(k) * 2.35 + float(seed)
		var p := c + Vector3(cos(a3) * r * 0.42, h * (0.72 + 0.05 * float(k % 3)), sin(a3) * r * 0.42)
		add_fish_ellipsoid(g, p, Vector3(0.030, 0.048, 0.135), Basis(Vector3.UP, a3 + 0.7) * Basis(Vector3.FORWARD, 0.32 * sin(a3)))


static func _inboard_gear(g: Dictionary) -> void:
	# 3 split-cane creel baskets of Rift armored scale-fish (odd count 3) under the shelter
	add_creel(g, Vector3(-0.44, DECK_Y, -1.70), 0.16, 0.30, 5, 2)
	add_creel(g, Vector3(0.44, DECK_Y, -1.68), 0.15, 0.28, 4, 5)
	add_creel(g, Vector3(0.32, DECK_Y, -2.22), 0.14, 0.26, 3, 9)
	# Sunken-rim lacquered live-well box with split-cane lattice lid along port mid-deck (clear of central walk)
	F._box(g, "lz_lacq_black", Vector3(-0.60, DECK_Y + 0.11, -0.35), Vector3(0.28, 0.22, 0.64))
	F._box(g, "lz_cane", Vector3(-0.60, DECK_Y + 0.23, -0.35), Vector3(0.30, 0.025, 0.66))
	# Pressed olive-green Gila lakecake slabs corded in a cane frame along starboard mid-deck
	for k in 3:
		F._box(g, "lz_lakecake", Vector3(0.60, DECK_Y + 0.035 + 0.065 * float(k), -0.38), Vector3(0.26, 0.055, 0.44))
	F._box(g, "lz_rope", Vector3(0.60, DECK_Y + 0.10, -0.38), Vector3(0.28, 0.20, 0.03))
	# Conical split-cane weir trap with 3 bone hoops (odd) stowed port aft
	var tc := Vector3(-0.28, DECK_Y + 0.16, -2.20)
	F._tube(g, "lz_cane", [tc + Vector3(0, 0, -0.36), tc + Vector3(0, 0, -0.08), tc + Vector3(0, -0.02, 0.22), tc + Vector3(0, -0.05, 0.38)],
		[0.135, 0.135, 0.082, 0.024], 10, true)
	for k in 3:
		var hz := -0.32 + 0.22 * float(k)
		var hr := 0.140 if k < 2 else 0.100
		var hoop: Array = []
		for j in 13:
			var a := TAU * float(j) / 12.0
			hoop.append(tc + Vector3(cos(a) * hr, sin(a) * hr, hz))
		F._tube(g, "lz_bone_old", hoop, 0.008, 4, false)
	# Coiled whorl clay water jar by the helm + coiled reed line on foredeck
	var jc := Vector3(-0.18, DECK_Y, -2.78)
	F._tube(g, "lz_clay", [jc, jc + Vector3(0, 0.08, 0), jc + Vector3(0, 0.20, 0), jc + Vector3(0, 0.30, 0), jc + Vector3(0, 0.35, 0)],
		[0.065, 0.11, 0.125, 0.080, 0.052], 12, true)
	var cc := Vector3(-0.14, sheer(3.40) - 0.045, 3.40)
	var coil: Array = []
	for k in 45:
		var a2 := TAU * float(k) / 15.0
		var r2 := 0.09 + 0.012 * float(k) / 15.0
		coil.append(cc + Vector3(cos(a2) * r2, 0.012 + 0.014 * float(k) / 15.0, sin(a2) * r2))
	F._tube(g, "lz_rope", coil, 0.010, 5, true)


static func _gear(g: Dictionary) -> void:
	_net(g)
	_shelter(g)
	_inboard_gear(g)


# ========================================================================================================== pins & seats
static func oar_pin(idx: int) -> Vector3:
	var zs := [0.42, 0.42, -2.42, -2.42]
	var sides := [-1.0, 1.0, -1.0, 1.0]
	var z: float = zs[idx]
	var s: float = sides[idx]
	var y := sheer(z)
	return Vector3(s * (outer_half_width(z, y) + 0.02), y + 0.035, z)


static func steer_pin() -> Vector3:
	var y := sheer(STEER_Z)
	return Vector3(outer_half_width(STEER_Z, y) + 0.03, y + 0.04, STEER_Z)


static func bench_seats() -> Array:
	var out: Array = []
	var i := 0
	for th: Array in THWARTS:
		var z: float = th[0]
		var f: float = th[1]
		for s: float in [-1.0, 1.0]:
			var yt := DECK_Y + SEAT_Y
			var x := maxf(minf(0.42, deck_half_width(z + f * FEET_AHEAD, DECK_Y + 0.05) - FEET_OUT), HIP_X_MIN)
			var a := 0.0
			while a < deg_to_rad(40.0) and x - FEET_AHEAD * sin(a) + FEET_OUT > deck_half_width(z + f * FEET_AHEAD * cos(a), DECK_Y + 0.05):
				a += deg_to_rad(2.5)
			var yaw := (0.0 if f > 0.0 else PI) - s * a * f
			out.append({"seat": Vector3(snappedf(s * x, 0.0001), yt, z), "yaw": snappedf(yaw, 0.0001), "clip": F.SIT_CLIPS[i % 2]})
			i += 1
	return out


static func crew_people(people: Dictionary) -> Dictionary:
	var p := people.duplicate(true)
	p["tiers"] = (SPEC["crew"] as Dictionary)["tiers"].duplicate(true)
	return p


# ========================================================================================================== meshes & build
static func gather(part: String) -> Dictionary:
	C.register_mats()
	var g := {}
	match part:
		"hull":
			_hull(g)
			_decks(g)
		"pulpit":
			_pulpit_and_boom(g)
		"gear":
			_gear(g)
		"net_drape":
			_net_drape(g)
		"oar_port":
			C.add_paddle(g, Vector3(0.42, 0.28, 0.22), Vector3(-1.08, -0.92, -0.35), 0.026, 0.18, 0.66)
		"oar_starboard":
			C.add_paddle(g, Vector3(-0.42, 0.28, 0.22), Vector3(1.08, -0.92, -0.35), 0.026, 0.18, 0.66)
		"steering_sweep":
			C.add_paddle(g, Vector3(-0.30, 0.36, 0.92), Vector3(0.22, -1.22, -1.42), 0.030, 0.22, 0.78)
		"lantern":
			_lantern(g)
	return g


const PARTS := ["hull", "pulpit", "gear", "net_drape", "oar_port", "oar_starboard", "steering_sweep", "lantern"]


static func inverted() -> int:
	var bad := 0
	for p: String in PARTS:
		bad += F.inverted_in(gather(p))
	return bad


static func _mi(parent: Node3D, nm: String, part: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = F.mesh_of(gather(part))
	parent.add_child(mi)
	return mi


static func _pivot(parent: Node3D, nm: String, pos: Vector3, part: String) -> Node3D:
	var pv := Node3D.new()
	pv.name = nm
	pv.position = pos
	parent.add_child(pv)
	_mi(pv, part.capitalize().replace(" ", ""), part)
	return pv


static func deck_shapes() -> Array:
	var out: Array = []
	var add := func(c: Vector3, sz: Vector3) -> void:
		var b := BoxShape3D.new()
		b.size = sz
		out.append({"shape": b, "transform": Transform3D(Basis.IDENTITY, c)})
	var step := 0.42
	var z := FLOOR_Z0
	while z < FLOOR_Z1 - 1e-4:
		var z1 := minf(z + step, FLOOR_Z1)
		var zc := (z + z1) * 0.5
		var yr := DECK_Y + 0.40
		var w := maxf(0.32, minf(deck_half_width(z, yr), deck_half_width(z1, yr)))
		add.call(Vector3(0.0, DECK_Y - 0.10, zc), Vector3(2.0 * w, 0.20, z1 - z))
		for s: float in [-1.0, 1.0]:
			add.call(Vector3(s * (w + 0.05), DECK_Y + RAIL_H * 0.5, zc), Vector3(0.10, RAIL_H, z1 - z))
		z = z1
	var ws := maxf(0.32, deck_half_width(FLOOR_Z0, DECK_Y + 0.40))
	add.call(Vector3(0.0, DECK_Y + RAIL_H * 0.5, FLOOR_Z0 - 0.05), Vector3(2.0 * ws + 0.20, RAIL_H, 0.10))
	var wf := maxf(0.32, deck_half_width(FLOOR_Z1, DECK_Y + 0.40))
	add.call(Vector3(0.0, DECK_Y + RAIL_H * 0.5, FLOOR_Z1 + 0.05), Vector3(2.0 * wf + 0.20, RAIL_H, 0.10))
	for th: Array in THWARTS:
		var tz: float = th[0]
		var wb := deck_half_width(tz, DECK_Y + SEAT_Y)
		add.call(Vector3(0.0, DECK_Y + SEAT_Y * 0.5, tz), Vector3(2.0 * wb, SEAT_Y, THWART_D))
	var nw := net_half_width((NET_Z0 + NET_Z1) * 0.5)
	add.call(Vector3(0.0, DECK_Y + 0.12, (NET_Z0 + NET_Z1) * 0.5), Vector3(2.0 * nw, 0.24, NET_Z1 - NET_Z0 - 0.2))
	return out


static func build(_variant: String = "") -> Dictionary:
	var root := Node3D.new()
	root.name = "LzFishingBoat"
	_mi(root, "Hull", "hull")
	_mi(root, "Pulpit", "pulpit")
	_mi(root, "Gear", "gear")
	_mi(root, "NetDrape", "net_drape")
	_pivot(root, "Pivot_Oar_0", oar_pin(0), "oar_port")
	_pivot(root, "Pivot_Oar_1", oar_pin(1), "oar_starboard")
	_pivot(root, "Pivot_Oar_2", oar_pin(2), "oar_port")
	_pivot(root, "Pivot_Oar_3", oar_pin(3), "oar_starboard")
	_pivot(root, "Pivot_SteeringSweep", steer_pin(), "steering_sweep")
	_pivot(root, "Pivot_Lantern", LAMP_TIP + Vector3(0.0, -0.02, 0.0), "lantern")
	return {"proto": root, "shapes": deck_shapes()}


static func extent() -> Dictionary:
	var e: Dictionary = build()
	var root: Node3D = e["proto"]
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	var hlo := lo
	var hhi := hi
	for mi_v: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		var xf := Transform3D.IDENTITY
		var cur: Node = mi
		while cur != null and cur != root:
			xf = (cur as Node3D).transform * xf
			cur = cur.get_parent()
		var ab := xf * mi.mesh.get_aabb()
		lo = lo.min(ab.position)
		hi = hi.max(ab.end)
		if mi.name == "Hull":
			hlo = ab.position
			hhi = ab.end
	root.free()
	return {"lo": lo, "hi": hi, "hull_lo": hlo, "hull_hi": hhi}
