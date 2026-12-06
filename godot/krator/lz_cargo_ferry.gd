extends RefCounted
## THE LIZARDMAN CARGO FERRY (2026-12-06; the owner: "give me a lizardman canoe, fishing boat, and cargo ferry for
## lake traffic in the rift"). A heavy Rift lake and terminal-sea Allotment & Ley-Relic cargo ferry (18.4 m by 4.6 m,
## drawing 0.72 m, 15 t burden), built procedurally here (no .glb, no paid calls) and bound in RideCars.WATERCRAFT_SPECS
## as `lizardman_cargo_ferry`.
##
## Carries an LzCargoHold (lz_cargo_hold.gd) stowed by weight and 3D room with whole packs of LZ_TUNE's goods (sync_cargo
## draws one MultiMeshInstance3D per good in the open hold), and LzCargoRun (lz_cargo_run.gd) loads and unloads her at
## KratorWatercraftSpline slips (the 66 km Western Sea Narrows Ferry between Gila and The Tubes, the 60.6 km Straight Ley
## Relic Run out of Basilisk, and the Eastern Sea Coastal Relay).
##
## STRICT LIZARDMAN ARCHITECTURE & MATERIAL LAWS (kits/lizardmen/DESIGN.md, CARGO.md):
##   - Zero sails, zero masts, zero flags/banners, zero ferrous iron or steel, zero woven plant cloth.
##   - Flat-bilge black-lacquered & bundled-reed barge hull with twin tapered reed side sponsons, clasped inside 11
##     external hexapod-bone exoskeletal ribs (odd count 11) with verdigris Shang-bronze collars.
##   - Twin upturned curled horn stem and sternpost, bilateral Shang bronze taotie bow escutcheon, mirrored chirality
##     bronze leiwen friezes (each carrying 'the Lie' single break) along the hold coamings, and cast-bronze spiral eyes.
##   - Foredeck 5-spar pointed bone sheerlegs crane (odd count 5) carrying a swinging horned bronze-bound cargo derrick
##     (Pivot_WinchBoom) over the open hold, beside a silent rack of 3 clapperless bronze bianzhong bells.
##   - Aft poop shaded by a 5-rib pointed bone & cured-hide shelter (ribs crossing past the cusp as horns, >2.3 m
##     headroom) over the stern steering sweep (Pivot_SteeringSweep) and basalt Allotment tally slab.
##   - 7 sweep blades (odd count 7: 6 side sweeps Pivot_Oar_0..5 + 1 stern steering sweep) and a starboard cane-and-bone
##     boarding brow (Pivot_Gangway) with a matching port in the starboard rail collider.
const F := preload("res://krator/xa_longtail_ferry.gd")
const C := preload("res://krator/lz_canoe.gd")
const B := preload("res://krator/lz_fishing_boat.gd")
const Hold := preload("res://krator/lz_cargo_hold.gd")

const ZS := -9.0             # stern stem head
const ZB := 9.4              # bow stem head
const Z_MID := 0.0
const BEAM := 4.60
const DRAFT := 0.72
const TH := 0.052
const TF := 0.32             # flat bottom's share of girth
const TS := [0.0, 0.1, 0.2, 0.32, 0.40, 0.48, 0.56, 0.64, 0.72, 0.78, 0.84, 0.90, 0.95, 1.0]
const NZ := 56
const DECK_Y := 1.18         # poop & side decks' top
const HOLD_Y := 0.16         # hold ceiling (above lake swell crests)
const HOLD_HW := 1.25        # hold half-breadth inside lining (2.50 m wide)
const HOLD_Z0 := -3.8
const HOLD_Z1 := 4.2
const CT := 0.08             # coaming thickness
const COAM_TOP := DECK_Y + 0.44
const STOW_Z0 := HOLD_Z0 + 0.40   # aft ladder strip kept clear
const STOW_TOP := COAM_TOP - 0.02
const CAP_KG := 15000.0      # 15 t Allotment burden

const RIB_ZS := [-6.5, -5.2, -3.9, -2.6, -1.3, 0.0, 1.3, 2.6, 3.9, 5.2, 6.5]  # 11 external bone ribs (odd)
const OAR_CONFIG := [        # 6 side sweeps (+ 1 stern steering sweep = 7 blades, odd count)
	[-1.85, -1.0], [0.15, 1.0], [0.35, -1.0], [1.65, 1.0], [2.55, -1.0], [3.15, 1.0],
]

const CRANE_Z := 5.10        # 5-spar pointed bone sheerlegs crane on foredeck
const CRANE_APEX := Vector3(0.0, 5.65, 4.55)
const BOOM_HEEL := Vector3(0.0, 2.05, 4.88)
const BOOM_TIP := Vector3(0.0, 3.58, 0.85)
const HOOK_Y := 2.32

const STEER_AT := Vector3(0.0, 1.72, ZS + 0.22)
const GANG_Z := -3.05        # starboard boarding brow hinge (stowed [-3.05, -0.50], clear of starboard sweeps at z >= 0.15)
const GANG_L := 2.55
const GANG_W := 0.62

const AWN_Z0 := -8.15        # 5-rib pointed poop shelter
const AWN_Z1 := -5.05
const AWN_POST_H := 0.74
const AWN_RIDGE := DECK_Y + 2.48
const HELM := Vector3(0.0, DECK_Y, -6.55)
const RAIL_H := 0.92
const PACK_GAP := Hold.PACK_GAP

const SPEC := {
	"native": "lz_cargo_ferry", "variant": "", "culture": "lizardmen",
	"factions": ["lizardmen"],
	"bounds_whd": [7.556, 7.003, 20.421], "draft_m": DRAFT, "deck_y": DECK_Y,
	"hull_len_m": 18.4, "beam_m": BEAM,
	"helm_offset": HELM,
	"passenger_offsets": [
		Vector3(-1.68, DECK_Y, 0.4), Vector3(1.68, DECK_Y, 0.2),
		Vector3(-0.82, DECK_Y, -5.6), Vector3(0.82, DECK_Y, -5.6),
	],
	"deck": {"x": 1.68, "z": 0.4, "y": DECK_Y},
	"speed_mps": 2.3, "turn_rate_rad_s": 0.28,
	"slots": [], "default_slots": [],
	"pivots": [
		"Pivot_WinchBoom", "Pivot_SteeringSweep", "Pivot_Gangway",
		"Pivot_Oar_0", "Pivot_Oar_1", "Pivot_Oar_2", "Pivot_Oar_3", "Pivot_Oar_4", "Pivot_Oar_5",
	],
	"crew": {"people": "lizardmen", "tiers": [["gila_venom_spitter", 0.45], ["skink_forager", 0.30], ["komodo_juggernaut", 0.15], ["tuatara_crest_priest", 0.10]]},
	"hold": {"cap_kg": CAP_KG, "lo": [-HOLD_HW, HOLD_Y, STOW_Z0], "hi": [HOLD_HW, STOW_TOP, HOLD_Z1], "porters": 5, "trip_s": 22.0},
	"walk_deck": {"deck_size": Vector3(2.0 * HOLD_HW, 0.20, HOLD_Z1 - HOLD_Z0), "deck_y": HOLD_Y - 0.10},
}


# ========================================================================================================== hull lines
static func half_beam(z: float) -> float:
	if z >= Z_MID:
		var f := clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0)
		return BEAM * 0.5 * pow(maxf(1.0 - pow(f, 1.85), 0.0), 0.78)
	var a := clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0)
	return BEAM * 0.5 * pow(maxf(1.0 - pow(a, 1.95), 0.0), 0.74)


static func sheer(z: float) -> float:
	if z >= Z_MID:
		return 1.38 + 0.92 * pow(clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0), 2.2)
	return 1.38 + 0.62 * pow(clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0), 2.1)


static func keel(z: float) -> float:
	if z >= Z_MID:
		return -DRAFT + 0.68 * pow(clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0), 2.5)
	return -DRAFT + 0.56 * pow(clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0), 2.7)


static func section(z: float, t: float, s: float) -> Vector3:
	var k := keel(z)
	var hb := half_beam(z)
	if t <= TF:
		return Vector3(s * hb * 0.75 * t / TF, k, z)
	var u := (t - TF) / (1.0 - TF)
	return Vector3(s * hb * (0.75 + 0.25 * sin(u * PI * 0.5)), k + (sheer(z) - k) * (1.0 - cos(u * PI * 0.5)), z)


static func outer_half_width(z: float, y: float) -> float:
	var k := keel(z)
	var c := clampf(1.0 - (y - k) / maxf(sheer(z) - k, 1e-4), 0.0, 1.0)
	var u := acos(c) * 2.0 / PI
	return half_beam(z) * (0.75 + 0.25 * sin(u * PI * 0.5))


static func deck_half_width(z: float, y: float) -> float:
	return maxf(outer_half_width(z, y) - TH, 0.0)


static func fore_y(z: float) -> float:
	return maxf(DECK_Y, sheer(z) - 0.42)


static func aft_y(z: float) -> float:
	return maxf(DECK_Y, sheer(z) - 0.42)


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
				var u := maxf((float(TS[j]) - TF) / (1.0 - TF), 0.0)
				if n.dot(Vector3(s * sin(u * PI * 0.5), -cos(u * PI * 0.5), 0.0)) < 0.0:
					n = -n
				nrow.append(n)
			N.append(nrow)
		for i in NZ:
			var zm := (_z_at(i) + _z_at(i + 1)) * 0.5
			for j in TS.size() - 1:
				var tm: float = (float(TS[j]) + float(TS[j + 1])) * 0.5
				var m := "lz_lacq_black" if tm < 0.68 else ("lz_reed" if tm < 0.88 else "lz_lacq_oxblood")
				F._quad(g, m, [P[i][j], P[i + 1][j], P[i + 1][j + 1], P[i][j + 1]], [N[i][j], N[i + 1][j], N[i + 1][j + 1], N[i][j + 1]])
				if j >= 6 and zm > -8.1 and zm < 8.4:
					var q: Array = []
					var qn: Array = []
					var folded := false
					for ij: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
						var pin: Vector3 = (P[ij[0]][ij[1]] as Vector3) - (N[ij[0]][ij[1]] as Vector3) * TH
						if pin.x * s < 0.02:
							folded = true
						q.append(pin)
						qn.append(-(N[ij[0]][ij[1]] as Vector3))
					if not folded and ((q[1] as Vector3).z - (q[0] as Vector3).z) > 0.01 and ((q[2] as Vector3).z - (q[3] as Vector3).z) > 0.01:
						F._quad(g, "lz_cane_along", q, qn)
		# Gunwale cap & heavy bundled-reed side sponson wale
		var top := TS.size() - 1
		for i in range(1, NZ - 1):
			var a: Vector3 = P[i][top]
			var b: Vector3 = P[i + 1][top]
			var ai: Vector3 = a - (N[i][top] as Vector3) * TH
			var bi: Vector3 = b - (N[i + 1][top] as Vector3) * TH
			if ai.x * s < 0.01 or bi.x * s < 0.01:
				continue
			F._quad(g, "lz_reed_dark", [a, b, bi, ai], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
		var wale: Array = []
		for i in NZ + 1:
			wale.append((P[i][top] as Vector3) + (N[i][top] as Vector3) * 0.018 + Vector3(0.0, -0.035, 0.0))
		F._tube(g, "lz_reed_dark", wale, 0.042, 6, true)

		# Tapered bundled-reed lateral sponson strapped along the waterline/topsides (lz-barge signature)
		var sp_pts: Array = []
		var sp_rads: Array = []
		for k in 19:
			var z := lerpf(-6.8, 7.0, float(k) / 18.0)
			var u := absf(z) / 7.2
			var sy := 0.58 + 0.34 * pow(u, 2.0)
			var sx := s * (outer_half_width(z, sy) + 0.07 * (1.0 - 0.55 * pow(u, 2.0)))
			sp_pts.append(Vector3(sx, sy, z))
			sp_rads.append(maxf(0.04, 0.14 * (1.0 - 0.65 * pow(u, 2.0))))
		F._tube(g, "lz_reed", sp_pts, sp_rads, 8, true)

	# 11 external hexapod-bone exoskeletal ribs (odd count 11!) clasping outside the hull & sponsons
	for rz: float in RIB_ZS:
		var yh := sheer(rz)
		var wo := outer_half_width(rz, yh) + 0.04
		var rpts: Array = [Vector3(-wo - 0.06, yh + 0.14, rz)]
		for k in 15:
			var u := -1.0 + 2.0 * float(k) / 14.0
			var s := -1.0 if u < 0.0 else 1.0
			var t := clampf(absf(u), 0.0, 1.0)
			var sp := section(rz, t, s)
			var u_ang := maxf((t - TF) / (1.0 - TF), 0.0)
			var out_n := Vector3(s * sin(u_ang * PI * 0.5), -cos(u_ang * PI * 0.5), 0.0).normalized()
			var sp_bump := 0.11 if (t > 0.52 and t < 0.82) else 0.032
			rpts.append(sp + out_n * sp_bump)
		rpts.append(Vector3(wo + 0.06, yh + 0.14, rz))
		var rrads: Array = []
		for k in rpts.size():
			var edge := absf(float(k) / float(rpts.size() - 1) - 0.5) * 2.0
			rrads.append(lerpf(0.052, 0.032, pow(edge, 2.0)))
		F._tube(g, "lz_bone", rpts, rrads, 7, true)
		for s: float in [-1.0, 1.0]:
			var gp := section(rz, 1.0, s)
			F._box(g, "lz_bronze_verd", gp + Vector3(s * 0.02, -0.02, 0.0), Vector3(0.09, 0.09, 0.09))

	# Twin upturned curled horn stem (+Z) and sternpost (-Z), Shang bronze taotie escutcheons & spiral eyes
	C.add_horn(g, "lz_horn", Vector3(0.0, sheer(ZB) - 0.14, ZB - 0.22), PI, 2.15, 0.155, 0.65, 0.18, 9)
	C.add_horn(g, "lz_horn", Vector3(0.0, sheer(ZS) - 0.14, ZS + 0.22), 0.0, 1.80, 0.138, 0.58, 0.15, 9)
	C.add_taotie_plate(g, Vector3(0.0, sheer(ZB) + 0.36, ZB - 0.05), Basis.IDENTITY, 0.58, 0.52)
	C.add_taotie_plate(g, Vector3(0.0, sheer(ZS) + 0.28, ZS + 0.05), Basis(Vector3.UP, PI), 0.48, 0.44)
	for s: float in [-1.0, 1.0]:
		for pair: Array in [[7.15, 1.62, 0.20], [5.85, 1.42, 0.15], [-6.95, 1.44, 0.16]]:
			var ez: float = pair[0]
			var ey: float = pair[1]
			var er: float = pair[2]
			var ex := s * (outer_half_width(ez, ey) + 0.018)
			var slope_yaw := -s * atan2(outer_half_width(ez - 0.3, ey) - outer_half_width(ez + 0.3, ey), 0.6)
			var bs := Basis(Vector3.UP, s * PI * 0.5 + slope_yaw)
			C.add_spiral_eye(g, Vector3(ex, ey, ez), bs * Vector3(0, 0, 1), er, s < 0.0)


static func _strip(g: Dictionary, m: String, z0: float, z1: float, y: float, fn: Callable, n: int) -> void:
	for k in n:
		var za := lerpf(z0, z1, float(k) / float(n))
		var zb := lerpf(z0, z1, float(k + 1) / float(n))
		var a: Array = fn.call(za)
		var b: Array = fn.call(zb)
		F._quad(g, m, [Vector3(a[0], y, za), Vector3(a[1], y, za), Vector3(b[1], y, zb), Vector3(b[0], y, zb)],
			[Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])


static func _decks(g: Dictionary) -> void:
	# Poop deck (flat from -7.45 to hold, gently rising to stern stem beyond -7.45)
	var z_aft_flat := -7.45
	_strip(g, "lz_cane", z_aft_flat, HOLD_Z0 - CT, DECK_Y, func(z: float) -> Array:
		var w := deck_half_width(z, DECK_Y)
		return [-w, w], 12)
	var na := 8
	for k in na:
		var za := lerpf(ZS + 0.32, z_aft_flat, float(k) / float(na))
		var zb := lerpf(ZS + 0.32, z_aft_flat, float(k + 1) / float(na))
		var ya := aft_y(za)
		var yb := aft_y(zb)
		var wa := deck_half_width(za, ya)
		var wb := deck_half_width(zb, yb)
		var nn := Vector3(0.0, yb - ya, zb - za).cross(Vector3.RIGHT).normalized()
		if nn.y < 0.0:
			nn = -nn
		F._quad(g, "lz_cane", [Vector3(-wa, ya, za), Vector3(wa, ya, za), Vector3(wb, yb, zb), Vector3(-wb, yb, zb)], [nn, nn, nn, nn])

	# Side decks flanking the open Allotment hold
	for s: float in [-1.0, 1.0]:
		_strip(g, "lz_cane", HOLD_Z0 - CT, HOLD_Z1 + CT, DECK_Y, func(z: float) -> Array:
			var w := deck_half_width(z, DECK_Y)
			return [HOLD_HW + CT, w] if s > 0.0 else [-w, -HOLD_HW - CT], 16)

	# Foredeck rising from the hold to the bow stem
	var nf := 16
	var z_end := ZB - 0.36
	for k in nf:
		var za := lerpf(HOLD_Z1 + CT, z_end, float(k) / float(nf))
		var zb := lerpf(HOLD_Z1 + CT, z_end, float(k + 1) / float(nf))
		var ya := fore_y(za)
		var yb := fore_y(zb)
		var wa := deck_half_width(za, ya)
		var wb := deck_half_width(zb, yb)
		var nn := Vector3(0.0, yb - ya, zb - za).cross(Vector3.RIGHT).normalized()
		if nn.y < 0.0:
			nn = -nn
		F._quad(g, "lz_cane", [Vector3(-wa, ya, za), Vector3(wa, ya, za), Vector3(wb, yb, zb), Vector3(-wb, yb, zb)], [nn, nn, nn, nn])

	# Open Allotment Hold: split-cane ceiling, oxblood & dark-reed lining, coamings & mirrored bronze leiwen friezes
	_strip(g, "lz_cane", HOLD_Z0, HOLD_Z1, HOLD_Y, func(_z: float) -> Array: return [-HOLD_HW, HOLD_HW], 10)
	for s: float in [-1.0, 1.0]:
		var x := s * HOLD_HW
		var pts := [Vector3(x, HOLD_Y, HOLD_Z0), Vector3(x, HOLD_Y, HOLD_Z1), Vector3(x, COAM_TOP, HOLD_Z1), Vector3(x, COAM_TOP, HOLD_Z0)]
		if s < 0.0:
			pts.reverse()
		F._face(g, "lz_reed_dark", pts, Vector3(s * 3.0, 0.4, (HOLD_Z0 + HOLD_Z1) * 0.5))
		var xo := s * (HOLD_HW + CT)
		var po := [Vector3(xo, DECK_Y, HOLD_Z0 - CT), Vector3(xo, DECK_Y, HOLD_Z1 + CT), Vector3(xo, COAM_TOP, HOLD_Z1 + CT), Vector3(xo, COAM_TOP, HOLD_Z0 - CT)]
		F._face(g, "lz_lacq_oxblood", po, Vector3(0.0, 0.4, (HOLD_Z0 + HOLD_Z1) * 0.5))
		F._quad(g, "lz_bone_old", [Vector3(x, COAM_TOP, HOLD_Z0), Vector3(x, COAM_TOP, HOLD_Z1), Vector3(xo, COAM_TOP, HOLD_Z1 + CT), Vector3(xo, COAM_TOP, HOLD_Z0 - CT)],
			[Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
		# Mirrored chirality bronze leiwen friezes (with 'the Lie' fracture) along both outer hold coamings
		var bs_c := Basis(Vector3.UP, s * PI * 0.5)
		C.add_leiwen_panel(g, Vector3(xo + s * 0.012, (DECK_Y + COAM_TOP) * 0.5, 0.20), bs_c, 5.4, 0.28, 7, s < 0.0, "lz_lacq_black")
	for e: float in [-1.0, 1.0]:
		var z := HOLD_Z1 if e > 0.0 else HOLD_Z0
		var zo := z + e * CT
		F._face(g, "lz_reed_dark", [Vector3(-HOLD_HW, HOLD_Y, z), Vector3(HOLD_HW, HOLD_Y, z), Vector3(HOLD_HW, COAM_TOP, z), Vector3(-HOLD_HW, COAM_TOP, z)],
			Vector3(0.0, 0.4, z + e))
		var yo := fore_y(zo) if e > 0.0 else DECK_Y
		F._face(g, "lz_lacq_oxblood", [Vector3(-HOLD_HW - CT, yo, zo), Vector3(HOLD_HW + CT, yo, zo), Vector3(HOLD_HW + CT, COAM_TOP, zo), Vector3(-HOLD_HW - CT, COAM_TOP, zo)],
			Vector3(0.0, 0.4, 0.0))
		F._quad(g, "lz_bone_old", [Vector3(-HOLD_HW - CT, COAM_TOP, zo), Vector3(HOLD_HW + CT, COAM_TOP, zo), Vector3(HOLD_HW, COAM_TOP, z), Vector3(-HOLD_HW, COAM_TOP, z)],
			[Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])

	# Bone-and-bronze hold ladder at the hold's after end (inside STOW_Z0 clearance strip)
	for sx: float in [-1.0, 1.0]:
		F._tube(g, "lz_bone", [Vector3(sx * 0.25, HOLD_Y, HOLD_Z0 + 0.32), Vector3(sx * 0.25, COAM_TOP + 0.24, HOLD_Z0 + 0.06)], 0.032, 7, true)
	for k in 7:   # 7 rungs (odd count 7!)
		var f := (float(k) + 0.6) / 7.4
		var p := Vector3(0.0, HOLD_Y, HOLD_Z0 + 0.32).lerp(Vector3(0.0, COAM_TOP + 0.24, HOLD_Z0 + 0.06), f)
		F._tube(g, "lz_bronze_cast", [p + Vector3(-0.25, 0, 0), p + Vector3(0.25, 0, 0)], 0.018, 6, true)

	# Thole blocks & bronze pins for the 6 side sweeps + stern steering mount + 3 starboard reed fenders (odd count 3)
	for idx in OAR_CONFIG.size():
		var op := oar_pin(idx)
		var s := signf(op.x)
		F._box(g, "lz_bone_old", op + Vector3(-s * 0.03, -0.08, 0.0), Vector3(0.12, 0.16, 0.20))
		for dz: float in [-0.05, 0.05]:
			F._tube(g, "lz_bronze_cast", [op + Vector3(0.0, -0.02, dz), op + Vector3(0.0, 0.14, dz)], 0.016, 6, true)
	F._box(g, "lz_bone", STEER_AT + Vector3(0.0, -0.14, 0.08), Vector3(0.36, 0.24, 0.38))
	for sx2: float in [-0.11, 0.11]:
		F._tube(g, "lz_bronze_cast", [STEER_AT + Vector3(sx2, -0.04, 0.0), STEER_AT + Vector3(sx2, 0.24, 0.0)], 0.024, 7, true)
	for fz: float in [-4.4, 0.4, 2.4]:   # 3 bundled-reed fenders on starboard side
		var fy := sheer(fz)
		var fx := outer_half_width(fz, fy - 0.42) + 0.12
		F._tube(g, "lz_rope", [Vector3(outer_half_width(fz, fy) - 0.02, fy + 0.02, fz), Vector3(fx, fy - 0.20, fz)], 0.013, 5, true)
		F._tube(g, "lz_reed_dark", [Vector3(fx, fy - 0.22, fz), Vector3(fx + 0.01, fy - 0.42, fz), Vector3(fx, fy - 0.62, fz)], [0.09, 0.12, 0.08], 9, true)


# ========================================================================================================== crane & silent bells
static func _crane_and_bells(g: Dictionary) -> void:
	# 5-spar pointed bone sheerlegs crane (odd count 5: 2 main A-frame legs, 2 fore-stays, 1 spine spar) — zero sail!
	var feet := [
		Vector3(-1.05, fore_y(5.05), 5.05),
		Vector3(1.05, fore_y(5.05), 5.05),
		Vector3(-0.56, fore_y(6.48), 6.48),
		Vector3(0.56, fore_y(6.48), 6.48),
		Vector3(0.0, fore_y(5.55), 5.55),
	]
	for fp: Vector3 in feet:
		F._box(g, "lz_bronze_cast", fp + Vector3(0, 0.05, 0), Vector3(0.22, 0.10, 0.22))
		var mid := fp.lerp(CRANE_APEX, 0.5) + Vector3(signf(fp.x) * 0.06, 0.08, 0.0)
		var pts := F._spline([fp + Vector3(0, 0.06, 0), mid, CRANE_APEX], 4)
		F._tube(g, "lz_bone", pts, [0.085, 0.082, 0.078, 0.072, 0.068, 0.062, 0.058, 0.054, 0.050], 8, true)
	# Crossed horn tips continuing past CRANE_APEX + bronze head collar + topping lift to derrick boom
	C.add_horn(g, "lz_horn", CRANE_APEX, PI * 0.5, 0.68, 0.052, 0.45, 0.25, 7)
	C.add_horn(g, "lz_horn", CRANE_APEX, -PI * 0.5, 0.68, 0.052, 0.45, 0.25, 7)
	F._box(g, "lz_bronze_verd", CRANE_APEX, Vector3(0.28, 0.24, 0.28))
	F._tube(g, "lz_rope", [CRANE_APEX + Vector3(0, -0.10, -0.06), BOOM_TIP + Vector3(0, 0.08, 0.04)], 0.015, 5, true)
	# Derrick heel socket on foredeck
	F._box(g, "lz_bronze_cast", Vector3(0.0, fore_y(4.88) + 0.18, 4.88), Vector3(0.32, 0.36, 0.34))

	# Silent rack of 3 clapperless Shang bronze bianzhong bells forward of the crane ("Silence made visible", DESIGN.md 2.2)
	var bz := 7.25
	var by0 := fore_y(bz)
	for s: float in [-1.0, 1.0]:
		F._tube(g, "lz_bone", [Vector3(s * 0.56, by0, bz), Vector3(s * 0.44, by0 + 1.08, bz)], [0.048, 0.038], 7, true)
		F._ball(g, "lz_bronze_cast", Vector3(s * 0.44, by0 + 1.10, bz), 0.052, 8, 5)
	F._tube(g, "lz_bone_old", [Vector3(-0.58, by0 + 1.08, bz), Vector3(0.58, by0 + 1.08, bz)], 0.036, 7, true)
	for k in 3:   # 3 clapperless bells (odd count 3)
		var bx := (-0.28 + 0.28 * float(k))
		var bh := 0.26 + (0.04 if k == 1 else 0.0)
		C.add_clapperless_bell(g, Vector3(bx, by0 + 1.06, bz), bh, 0.085 + (0.012 if k == 1 else 0.0))


## Swinging horned bone-and-bronze cargo derrick in Pivot_WinchBoom's frame (origin at BOOM_HEEL)
static func _boom(g: Dictionary) -> void:
	var tip := BOOM_TIP - BOOM_HEEL
	F._tube(g, "lz_bone", [Vector3.ZERO, tip * 0.5 + Vector3(0, 0.06, 0), tip], [0.082, 0.072, 0.056], 8, true)
	F._tube(g, "lz_bronze_cast", [Vector3(0, 0, 0.06), Vector3(0, 0, -0.09)], 0.098, 8, true)
	C.add_horn(g, "lz_horn", tip, 0.0, 0.48, 0.042, 0.55, 0.22, 7)
	F._box(g, "lz_bronze_verd", tip + Vector3(0, -0.06, 0), Vector3(0.14, 0.18, 0.22))
	var hook := Vector3(tip.x, HOOK_Y - BOOM_HEEL.y, tip.z)
	F._tube(g, "lz_rope", [tip + Vector3(0, -0.14, 0), hook + Vector3(0, 0.10, 0)], 0.015, 5, true)
	F._tube(g, "lz_rope", [tip + Vector3(0.05, -0.08, 0), Vector3(0.12, 0.08, -0.18), Vector3(0.12, -0.42, 0.04)], 0.012, 5, true)
	F._box(g, "lz_bronze_cast", hook + Vector3(0, 0.06, 0), Vector3(0.06, 0.11, 0.04))
	var hk: Array = []
	for k in 9:
		var a := PI * 1.3 * float(k) / 8.0
		hk.append(hook + Vector3(0.0, -0.06 - sin(a) * 0.065, -cos(a) * 0.065))
	F._tube(g, "lz_bronze_cast", hk, 0.014, 5, true)
	for e: float in [-1.0, 1.0]:
		var lp: Array = []
		for k in 11:
			var a2 := PI * float(k) / 10.0
			lp.append(hook + Vector3(e * 0.13 * sin(a2), -0.10 - 0.42 * sin(a2 * 0.5 + PI * 0.25) * sin(a2), e * 0.025))
		F._tube(g, "lz_rope", lp, 0.012, 5, false)


## Heavy bronze-shod stern steering sweep in Pivot_SteeringSweep's frame (origin at STEER_AT)
static func _steering_sweep(g: Dictionary) -> void:
	var tiller_end := Vector3(0.0, 0.36, 1.68)
	var blade_tip := Vector3(0.0, -2.05, -2.18)
	C.add_paddle(g, tiller_end, blade_tip, 0.045, 0.34, 1.15)


## Starboard cane-and-bone boarding brow in Pivot_Gangway's frame (zero iron: bronze hinge collar)
static func _gangway(g: Dictionary) -> void:
	var c := Vector3(GANG_L * 0.5, -0.035, -GANG_W * 0.5)
	F._box(g, "lz_cane_along", c, Vector3(GANG_L, 0.06, GANG_W))
	for s_z: float in [-1.0, 1.0]:
		F._box(g, "lz_lacq_oxblood", Vector3(GANG_L * 0.5, -0.02, -GANG_W * 0.5 + s_z * (GANG_W * 0.5 - 0.02)), Vector3(GANG_L, 0.09, 0.04))
	for k in 7:   # 7 bone cleats (odd count 7!)
		var x := 0.24 + float(k) * (GANG_L - 0.44) / 6.0
		F._box(g, "lz_bone_old", Vector3(x, 0.014, -GANG_W * 0.5), Vector3(0.04, 0.026, GANG_W - 0.06))
	F._box(g, "lz_bronze_cast", Vector3(0.06, -0.03, -GANG_W * 0.5), Vector3(0.12, 0.08, GANG_W + 0.03))


# ========================================================================================================== poop shelter
static func shelter_hw(z: float) -> float:
	return deck_half_width(z, sheer(z)) - 0.04


static func shelter_eave_y(z: float) -> float:
	return sheer(z) + AWN_POST_H


static func shelter_y(x: float, z: float) -> float:
	return C.pointed_shelter_y(x, shelter_hw(z), shelter_eave_y(z), AWN_RIDGE)


static func _poop_shelter(g: Dictionary) -> void:
	C.add_pointed_shelter(g, AWN_Z0, AWN_Z1,
		func(z: float) -> float: return shelter_hw(z),
		func(z: float) -> float: return shelter_eave_y(z),
		AWN_RIDGE, 5, 0.046, 0.24)
	# 3 pairs of bone stanchions per side (odd count 3 per side)
	for pz: float in [AWN_Z0 + 0.12, (AWN_Z0 + AWN_Z1) * 0.5, AWN_Z1 - 0.12]:
		var hw := shelter_hw(pz)
		var yg := sheer(pz) - 0.02
		var ye := shelter_eave_y(pz) + 0.01
		for s: float in [-1.0, 1.0]:
			var xg := s * (deck_half_width(pz, yg) - 0.04)
			var xe := s * hw
			F._tube(g, "lz_bone", [Vector3(xg, yg, pz), Vector3(xe, ye, pz)], [0.042, 0.034], 7, true)
			F._tube(g, "lz_bronze_cast", [Vector3(xg, yg, pz), Vector3(xg, yg + 0.08, pz)], 0.052, 7, true)
	# Crew & Interpreter Allotment tally gear under poop shelter: basalt tally slab, coiled jar, rolled mats
	F._box(g, "lz_basalt", Vector3(-0.88, DECK_Y + 0.24, -6.15), Vector3(0.42, 0.08, 0.58))
	for dz: float in [-0.20, 0.20]:
		F._box(g, "lz_bone_old", Vector3(-0.88, DECK_Y + 0.10, -6.15 + dz), Vector3(0.36, 0.20, 0.08))
	var jc := Vector3(0.92, DECK_Y, -6.95)
	F._tube(g, "lz_clay", [jc, jc + Vector3(0, 0.08, 0), jc + Vector3(0, 0.22, 0), jc + Vector3(0, 0.34, 0), jc + Vector3(0, 0.40, 0)],
		[0.08, 0.14, 0.15, 0.095, 0.065], 12, true)
	F._tube(g, "lz_mat", [Vector3(0.55, DECK_Y + 0.11, -5.45), Vector3(1.12, DECK_Y + 0.11, -5.45)], 0.11, 10, true)


# ========================================================================================================== Allotment packs
static func _sack(g: Dictionary, m: String, W: float, H: float, L: float) -> void:
	var t := {}
	F._ball(t, m, Vector3.ZERO, 1.0, 12, 8)
	var S = t[m]
	var D = F._s(g, m)
	var base: int = D.v.size()
	var rad := Vector3(W * 0.5 - 0.05, H * 0.5, L * 0.5)
	var p := 0.55
	for k in S.v.size():
		var v: Vector3 = S.v[k]
		var q := Vector3(signf(v.x) * pow(absf(v.x), p), signf(v.y) * pow(absf(v.y), p), signf(v.z) * pow(absf(v.z), p))
		var nn := Vector3(signf(v.x) * pow(absf(v.x), 2.0 - p) / rad.x, signf(v.y) * pow(absf(v.y), 2.0 - p) / rad.y, signf(v.z) * pow(absf(v.z), 2.0 - p) / rad.z)
		D.v.append(Vector3(q.x * rad.x, H * 0.5 + q.y * rad.y, q.z * rad.z))
		D.n.append(nn.normalized() if nn.length() > 1e-6 else v)
	for k in S.i.size():
		D.i.append(base + S.i[k])


## Procedural Lizardman Allotment pack mesh for `good`, resting on y = 0 inside Hold.PACK's footprint less PACK_GAP.
static func pack_geo(good: String) -> Dictionary:
	C.register_mats()
	var kind := Hold.pack_of(good)
	var P: Dictionary = Hold.PACK[kind]
	var W := float(P["w"]) * Hold.CELL - PACK_GAP
	var L := float(P["l"]) * Hold.CELL - PACK_GAP
	var H := float(P["h"])
	var g := {}
	match kind:
		"reed_sack":
			var sm := "lz_halite" if (good in ["salt", "evaporites"]) else ("lz_reed_dark" if good == "produce" else "lz_mat")
			_sack(g, "lz_mat", W, H, L)
			# Plaited reed neck & mineral/grain band
			F._tube(g, sm, [Vector3(W * 0.5 - 0.065, H * 0.5, 0), Vector3(W * 0.5 - 0.015, H * 0.52, 0)], [0.048, 0.032], 8, true)
			F._tube(g, "lz_rope", [Vector3(W * 0.5 - 0.058, H * 0.5, 0), Vector3(W * 0.5 - 0.042, H * 0.505, 0)], 0.052, 8, true)
		"creel":
			var r := minf(W, L) * 0.5 - 0.02
			B.add_creel(g, Vector3.ZERO, r, H - 0.05, 5, 3)
		"slab_bale":
			var bm := "lz_lakecake" if good == "lakecake" else "lz_hide"
			F._box(g, bm, Vector3(0, H * 0.5, 0), Vector3(W - 0.01, H - 0.012, L - 0.01))
			for f: float in [-0.32, 0.0, 0.32]:
				F._box(g, "lz_rope", Vector3(0, H * 0.5, f * L), Vector3(W, H, 0.028))
		"ingot_cradle":
			# Bone-and-cane carrying cradle holding 3 stacked ingots (odd count 3: copper/jade, tin or cast bronze)
			F._box(g, "lz_cane", Vector3(0, 0.025, 0), Vector3(W, 0.05, L))
			for ez: float in [-1.0, 1.0]:
				F._box(g, "lz_bone_old", Vector3(0, H * 0.42, ez * (L * 0.5 - 0.022)), Vector3(W, H * 0.84, 0.038))
			var im := "lz_jade" if good == "copper" else ("lz_bronze_verd" if good == "tin" else "lz_bronze_cast")
			for k in 3:
				var ix := (-0.09 + 0.09 * float(k))
				F._box(g, im, Vector3(ix, 0.05 + (H - 0.07) * 0.5, 0), Vector3(0.072, H - 0.07, L - 0.09))
		"lacquer_chest":
			F._box(g, "lz_lacq_black", Vector3(0, (H - 0.04) * 0.5, 0), Vector3(W - 0.01, H - 0.04, L - 0.01))
			F._box(g, "lz_lacq_oxblood", Vector3(0, H - 0.02, 0), Vector3(W, 0.04, L))
			for e: float in [-1.0, 1.0]:
				F._box(g, "lz_bronze_verd", Vector3(e * (W * 0.5 - 0.05), H * 0.5, 0), Vector3(0.036, H, L))
		"bone_bundle":
			# 5 lashed hexapod ribs/tusks (odd count 5!) bound in reed rope
			var offsets := [Vector2(-0.08, 0.06), Vector2(0.08, 0.06), Vector2(-0.09, 0.16), Vector2(0.09, 0.16), Vector2(0.0, 0.23)]
			for idx_b in offsets.size():
				var oy: Vector2 = offsets[idx_b]
				var mat_b := "lz_ivory" if idx_b == 4 else "lz_bone"
				F._tube(g, mat_b, [Vector3(-W * 0.48, oy.y, oy.x), Vector3(0.0, oy.y + 0.015, oy.x), Vector3(W * 0.48, oy.y, oy.x)], 0.042, 7, true)
			for fx: float in [-0.28, 0.28]:
				F._box(g, "lz_rope", Vector3(fx * W, H * 0.48, 0.0), Vector3(0.036, H * 0.88, L * 0.78))
		"reed_roll":
			var r2 := minf(H, L) * 0.5 - 0.014
			var cy := r2 + 0.014
			F._tube(g, "lz_mat", [Vector3(-W * 0.49, cy, 0), Vector3(W * 0.49, cy, 0)], r2, 12, true)
			for fx2: float in [-0.30, 0.0, 0.30]:
				var ring: Array = []
				for k in 13:
					var a := TAU * float(k) / 12.0
					ring.append(Vector3(fx2 * W, cy + sin(a) * (r2 + 0.004), cos(a) * (r2 + 0.004)))
				F._tube(g, "lz_rope", ring, 0.008, 4, false)
		"relic_coffer":
			# Oxblood-lacquered & verdigris-bronze Coil reliquary coffer crowned with a cast-bronze spiral eye
			F._box(g, "lz_lacq_oxblood", Vector3(0, (H - 0.076) * 0.5, 0), Vector3(W - 0.02, H - 0.076, L - 0.02))
			F._box(g, "lz_bronze_verd", Vector3(0, H - 0.058, 0), Vector3(W, 0.040, L))
			C.add_spiral_eye(g, Vector3(0, H - 0.036, 0), Vector3.UP, minf(W, L) * 0.25)
		"clay_jar":
			var R := minf(W, L) * 0.5 - 0.008
			var ys := [0.0, 0.08, 0.22, 0.36, 0.44, 0.47]
			var rs := [0.58, 0.92, 1.0, 0.72, 0.38, 0.44]
			var pts: Array = []
			var rad: Array = []
			for k in ys.size():
				pts.append(Vector3(0, float(ys[k]) * H / 0.50, 0))
				rad.append(float(rs[k]) * R)
			F._tube(g, "lz_clay", pts, rad, 12, true)
			F._tube(g, "lz_hide_pale", [Vector3(0, 0.44 * H / 0.50, 0), Vector3(0, H - 0.006, 0)], [R * 0.46, R * 0.22], 10, true)
	return g


static var _pack_meshes := {}


static func pack_mesh(good: String) -> ArrayMesh:
	if not _pack_meshes.has(good):
		_pack_meshes[good] = F.mesh_of(pack_geo(good))
	return _pack_meshes[good]


static func new_hold() -> RefCounted:
	var hs: Dictionary = SPEC["hold"]
	var a: Array = hs["lo"]
	var b: Array = hs["hi"]
	var h := Hold.new(float(hs["cap_kg"]), Vector3(a[0], a[1], a[2]), Vector3(b[0], b[1], b[2]))
	h.porters = int(hs["porters"])
	h.trip_s = float(hs["trip_s"])
	return h


static func hold_of(hull: Node3D) -> RefCounted:
	if hull.has_meta("lz_hold"):
		return hull.get_meta("lz_hold")
	var h := new_hold()
	hull.set_meta("lz_hold", h)
	return h


static func cargo_xforms(h: RefCounted) -> Dictionary:
	var by_good := {}
	for p: Dictionary in h.packs:
		var g := str(p["good"])
		if not by_good.has(g):
			by_good[g] = []
		var bx: Dictionary = h.pack_box(p)
		var c: Vector3 = bx["c"]
		var s: Vector3 = bx["s"]
		var seed := int(p["cx"]) * 73856093 ^ int(p["cz"]) * 19349663 ^ int(round(float(p["y"]) * 100.0)) * 83492791
		var yaw := (float(posmod(seed, 1000)) / 1000.0 - 0.5) * 0.04
		(by_good[g] as Array).append(Transform3D(Basis(Vector3.UP, yaw), Vector3(c.x, c.y - s.y * 0.5, c.z)))
	return by_good


static func sync_cargo(hull: Node3D) -> void:
	var h = hold_of(hull)
	var cargo := hull.get_node_or_null("Cargo") as Node3D
	if cargo == null:
		cargo = Node3D.new()
		cargo.name = "Cargo"
		hull.add_child(cargo)
	var by_good := cargo_xforms(h)
	for ch: Node in cargo.get_children():
		if not by_good.has(str(ch.get_meta("good", ""))):
			cargo.remove_child(ch)
			ch.queue_free()
	for g: String in by_good.keys():
		var xs: Array = by_good[g]
		var mmi := cargo.get_node_or_null("Cargo_" + g) as MultiMeshInstance3D
		if mmi == null:
			mmi = MultiMeshInstance3D.new()
			mmi.name = "Cargo_" + g
			mmi.set_meta("good", g)
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = pack_mesh(g)
			mmi.multimesh = mm
			cargo.add_child(mmi)
		var mm2 := mmi.multimesh
		mm2.instance_count = xs.size()
		for i in xs.size():
			mm2.set_instance_transform(i, xs[i])


# ========================================================================================================== pins, shapes & build
static func oar_pin(idx: int) -> Vector3:
	var cfg: Array = OAR_CONFIG[idx]
	var z: float = cfg[0]
	var s: float = cfg[1]
	var y := sheer(z)
	return Vector3(s * (outer_half_width(z, y) + 0.03), y + 0.04, z)


static func gang_hinge() -> Vector3:
	var y := sheer(GANG_Z)
	return Vector3(outer_half_width(GANG_Z, y) + 0.02, y + 0.04, GANG_Z)


static func gather(part: String) -> Dictionary:
	C.register_mats()
	var g := {}
	match part:
		"hull":
			_hull(g)
			_decks(g)
		"crane":
			_crane_and_bells(g)
		"boom":
			_boom(g)
		"steering_sweep":
			_steering_sweep(g)
		"gangway":
			_gangway(g)
		"poop_shelter":
			_poop_shelter(g)
		"oar_port":
			C.add_paddle(g, Vector3(0.55, 0.34, 0.25), Vector3(-1.42, -1.62, -0.45), 0.032, 0.24, 0.86)
		"oar_starboard":
			C.add_paddle(g, Vector3(-0.55, 0.34, 0.25), Vector3(1.42, -1.62, -0.45), 0.032, 0.24, 0.86)
	return g


const PARTS := ["hull", "crane", "boom", "steering_sweep", "gangway", "poop_shelter", "oar_port", "oar_starboard"]


static func inverted() -> int:
	var bad := 0
	for p: String in PARTS:
		bad += F.inverted_in(gather(p))
	for good: String in Hold.GOODS.keys():
		bad += F.inverted_in(pack_geo(good))
	return bad


static func deck_shapes() -> Array:
	var out: Array = []
	var add := func(c: Vector3, sz: Vector3) -> void:
		var b := BoxShape3D.new()
		b.size = sz
		out.append({"shape": b, "transform": Transform3D(Basis.IDENTITY, c)})
	var step := 0.50
	var z := -7.85
	var z_end := ZB - 0.65
	while z < z_end - 1e-4:
		var z1 := minf(z + step, z_end)
		var zc := (z + z1) * 0.5
		var in_hold := zc > HOLD_Z0 and zc < HOLD_Z1
		var fy := fore_y(zc) if zc >= HOLD_Z1 else (aft_y(zc) if zc < -7.45 else DECK_Y)
		var yr := fy + 0.30
		var w := maxf(0.45, minf(deck_half_width(z, yr), deck_half_width(z1, yr)))
		if in_hold:
			for s: float in [-1.0, 1.0]:
				var x0 := HOLD_HW + CT
				add.call(Vector3(s * (x0 + w) * 0.5, DECK_Y - 0.10, zc), Vector3(maxf(0.18, w - x0), 0.20, z1 - z))
		else:
			add.call(Vector3(0.0, fy - 0.10, zc), Vector3(2.0 * w, 0.20, z1 - z))
		for s: float in [-1.0, 1.0]:
			var g0 := GANG_Z - GANG_W - 0.10
			var g1 := GANG_Z + 0.10
			var gap := s > 0.0 and z1 > g0 and z < g1
			if gap:
				if z < g0:
					add.call(Vector3(s * (w + 0.05), fy + RAIL_H * 0.5, (z + g0) * 0.5), Vector3(0.10, RAIL_H, g0 - z))
				if z1 > g1:
					add.call(Vector3(s * (w + 0.05), fy + RAIL_H * 0.5, (g1 + z1) * 0.5), Vector3(0.10, RAIL_H, z1 - g1))
			else:
				add.call(Vector3(s * (w + 0.05), fy + RAIL_H * 0.5, zc), Vector3(0.10, RAIL_H, z1 - z))
		z = z1
	# Hold ceiling & coamings
	add.call(Vector3(0.0, HOLD_Y - 0.10, (HOLD_Z0 + HOLD_Z1) * 0.5), Vector3(2.0 * HOLD_HW, 0.20, HOLD_Z1 - HOLD_Z0))
	var hh := COAM_TOP - HOLD_Y
	for s: float in [-1.0, 1.0]:
		add.call(Vector3(s * (HOLD_HW + CT * 0.5), HOLD_Y + hh * 0.5, (HOLD_Z0 + HOLD_Z1) * 0.5), Vector3(CT, hh, HOLD_Z1 - HOLD_Z0 + 2.0 * CT))
	for e: float in [-1.0, 1.0]:
		var ze := (HOLD_Z1 + CT * 0.5) if e > 0.0 else (HOLD_Z0 - CT * 0.5)
		add.call(Vector3(0.0, HOLD_Y + hh * 0.5, ze), Vector3(2.0 * HOLD_HW + 2.0 * CT, hh, CT))
	# Aft & fore end walls
	var wt := maxf(0.45, deck_half_width(-7.85, DECK_Y + 0.30))
	add.call(Vector3(0.0, DECK_Y + RAIL_H * 0.5, -7.90), Vector3(2.0 * wt + 0.20, RAIL_H, 0.10))
	var wf := maxf(0.45, deck_half_width(z_end, fore_y(z_end) + 0.30))
	add.call(Vector3(0.0, fore_y(z_end) + RAIL_H * 0.5, z_end + 0.05), Vector3(2.0 * wf + 0.20, RAIL_H, 0.10))
	return out


static func _mi(parent: Node3D, nm: String, part: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = F.mesh_of(gather(part))
	parent.add_child(mi)
	return mi


static func _pivot(parent: Node3D, nm: String, pos: Vector3, part: String, rot := Vector3.ZERO) -> Node3D:
	var pv := Node3D.new()
	pv.name = nm
	pv.position = pos
	pv.rotation = rot
	parent.add_child(pv)
	_mi(pv, part.capitalize().replace(" ", ""), part)
	return pv


static func build(_variant: String = "") -> Dictionary:
	var root := Node3D.new()
	root.name = "LzCargoFerry"
	_mi(root, "Hull", "hull")
	_mi(root, "Crane", "crane")
	_mi(root, "PoopShelter", "poop_shelter")
	_pivot(root, "Pivot_WinchBoom", BOOM_HEEL, "boom")
	_pivot(root, "Pivot_SteeringSweep", STEER_AT, "steering_sweep")
	_pivot(root, "Pivot_Gangway", gang_hinge(), "gangway", Vector3(0.0, -PI * 0.5, 0.0))
	for idx in OAR_CONFIG.size():
		var s: float = OAR_CONFIG[idx][1]
		_pivot(root, "Pivot_Oar_%d" % idx, oar_pin(idx), "oar_starboard" if s > 0.0 else "oar_port")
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
