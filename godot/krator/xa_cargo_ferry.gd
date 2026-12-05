extends RefCounted
## THE XANADU CARGO FERRY (2026-12-05; the owner: "next make a cargo ferry that is a bit larger and wired up to store +
## load/unload trade goods"). A Lake Erehwon trading boat, built procedurally here (no .glb, no paid calls) and bound in
## RideCars.WATERCRAFT_SPECS as `xanadu_cargo_ferry`. Its hold is an XaCargoHold (xa_cargo_hold.gd): goods by the pack,
## bounded by weight and by room, and what the hold holds is what is drawn in it (sync_cargo). XaCargoRun (xa_cargo_run.gd)
## loads and unloads it at a KratorWatercraftSpline's quay stops from a host's stock.
##
## THE CRAFT: larger than the long-tail ferry and built to carry: 17 m by 4.2 m, a flat bottom turning up at a round bilge,
## drawing 0.75 m, in the lake's palette (a tarred bottom, teal topsides, an ochre band and a red sheer strake, an ochre
## eight-spoked wheel on each bow: the only mark, no text). An open hold amidships (7.6 m by 2.6 m, 1.75 m deep from its
## ceiling to its coamings), walled in plank with a ladder at its after end, side decks along it; a poop aft with a big
## stern-hung rudder and its tiller under a reed awning on bamboo hoops; a foredeck rising to a raked stem post wrapped in
## the ferry's cloths with a marigold garland. One mast on the foredeck carries a lateen yard and an ochre sail with a maroon
## wheel on it, and a cargo derrick: a boom from the mast's foot out over the hold, its topping lift to the masthead, a
## hook and sling hanging from its head. A gangway plank rides on the starboard rail and swings out to the quay at a stop.
## Rope fenders hang on the starboard side; prayer flags run from the masthead to the stem post.
##
## THE FRAME: the ferry's (metres, +z the bow, +x starboard, y 0 the waterline, faces wound clockwise).
##   C.build() -> {"proto": Node3D, "shapes": [{shape, transform}]}  (RideCars._ensure_hull_entry's entry)
##   C.SPEC                          the numbers RideCars.WATERCRAFT_SPECS takes (SPEC["hold"]: the hold's burden and box;
##                                   SPEC["walk_deck"]: the deck box a KratorWatercraftSpline should be given for her)
##   C.hold_of(hull)                 the hull's XaCargoHold (made from SPEC["hold"] the first time)
##   C.sync_cargo(hull)              the packs drawn as the hold stows them (one MultiMesh a good, under "Cargo")
##   C.inverted()                    faces wound against their normals (0)
## Pivots (RideCars._step_watercraft_hull): Pivot_LateenYard, Pivot_Rudder, Pivot_WinchBoom (the derrick), Pivot_Gangway,
## Pivot_Garland_0.
const F := preload("res://krator/xa_longtail_ferry.gd")
const B := preload("res://krator/xa_fishing_boat.gd")
const Hold := preload("res://krator/xa_cargo_hold.gd")

const ZS := -8.0             # the transom
const ZB := 9.0              # the stem head
const Z_MID := 0.0           # the widest station
const BEAM := 4.2
const DRAFT := 0.75
const TH := 0.05             # the planking
const TF := 0.3              # the flat bottom's share of the girth
const TS := [0.0, 0.1, 0.2, 0.3, 0.38, 0.46, 0.54, 0.62, 0.70, 0.76, 0.82, 0.88, 0.94, 1.0]
const NZ := 56
const DECK_Y := 1.15         # the poop's and the side decks' top
const HOLD_Y := 0.15         # the hold's ceiling (its floor), over the floors and the ballast and over the swell: the lake
                             # surface would show through a ceiling under it (core/water draws no hull mask)
const HOLD_HW := 1.3         # the hold's half-breadth inside its walls
const HOLD_Z0 := -3.6
const HOLD_Z1 := 4.0
const CT := 0.08             # the coamings' thickness
const COAM_TOP := DECK_Y + 0.45
const STOW_Z0 := HOLD_Z0 + 0.4   # the ladder's strip at the hold's after end is kept clear
const STOW_TOP := COAM_TOP - 0.02
const CAP_KG := 14000.0      # her burden: about 14 t on 0.75 m (a 17 m flat-bottomed lake boat)
const MAST_Z := 4.7
const MAST_R := 0.14
const MAST_TOP := 9.3
const YARD_Y := 6.5
const TACK := Vector3(-0.3, 4.0, 8.6)      # high enough that the foot clears the foredeck by 2.1 m
const PEAK := Vector3(-0.3, 12.8, -5.2)
const CLEW := Vector3(-0.45, 4.2, -4.4)
const BELLY := 0.55
const BOOM_HEEL := Vector3(0.0, 2.25, MAST_Z - 0.2)
const BOOM_TIP := Vector3(0.0, 3.3, 0.6)
const HOOK_Y := 2.05
const RUDDER_AT := Vector3(0.0, 0.3, ZS - 0.12)
const TILLER_Y := 1.6        # over the pintle: the tiller's height, 1.9 m over the water (0.75 m over the poop)
const TILLER_L := 2.1
const GANG_Z := -2.6         # the gangway's hinge on the starboard rail (its width aft of it)
const GANG_L := 2.8
const GANG_W := 0.55
const AWN_Z0 := -7.3
const AWN_Z1 := -4.6
const AWN_CROWN := 2.15      # over the poop
const HELM := Vector3(0.0, DECK_Y, -6.1)
const RAIL_H := 0.9
const PACK_GAP := Hold.PACK_GAP   # between neighbouring packs (no shared faces)

## name -> [library set, metres a repeat, sRGB tint or -1, how much of it, metal, two-sided, grain along z] (F.MATS's shape)
const MATS := {
	"cf_burlap": ["cloth.weave.burlap", 0.5, 0xb89a6a, 0.85, 0.0, false, 0.0],
	"cf_burlap_salt": ["cloth.weave.burlap", 0.5, 0xd8d0be, 0.85, 0.0, false, 0.0],
	"cf_burlap_dark": ["cloth.weave.burlap", 0.5, 0x7a5a3c, 0.85, 0.0, false, 0.0],
	"cf_cotton": ["cloth.cotton.coarse", 0.6, 0xe6dcc6, 0.8, 0.0, false, 0.0],
	"cf_wrap_maroon": ["cloth.cotton.coarse", 0.6, 0x6a1c24, 0.9, 0.0, false, 0.0],
	"cf_chest": ["wood.plank.smoked", 0.8, -1, 0.0, 0.0, false, 0.0],
	"cf_lacquer": ["wood.lacquer.crimson", 0.4, -1, 0.0, 0.0, false, 0.0],
	"cf_straw": ["straw.bedding", 0.5, -1, 0.0, 0.0, false, 0.0],
	"cf_slat": ["wood.timber", 0.8, 0xb49470, 0.5, 0.0, false, 0.0],
	"cf_glaze": ["ceramic.glaze", 0.4, 0x6a4418, 0.75, 0.0, false, 0.0],
	"cf_fruit": ["ceramic.glaze", 0.3, 0xe08a2a, 0.85, 0.0, false, 0.0],
	"cf_deck": ["wood.weathered_brown_planks", 1.4, -1, 0.0, 0.0, false, 0.0],
	"cf_lining": ["wood.weathered_brown_planks", 1.4, 0x8a7458, 0.35, 0.0, false, 1.0],
}

## the numbers RideCars.WATERCRAFT_SPECS takes (bounds_whd measured from the mesh by tests/xa_cargo_ferry_test.gd)
const SPEC := {
	"native": "xa_cargo_ferry", "variant": "", "culture": "xanadu",
	"factions": ["xanadu", "erewhon"],
	"bounds_whd": [4.755, 13.858, 18.495], "draft_m": DRAFT, "deck_y": DECK_Y,
	"hull_len_m": 17.0, "beam_m": BEAM,
	"helm_offset": HELM,
	"passenger_offsets": [Vector3(-1.7, DECK_Y, 0.4), Vector3(1.7, DECK_Y, -1.2), Vector3(-0.8, DECK_Y, -5.2), Vector3(0.8, DECK_Y, -5.0)],
	"deck": {"x": 1.7, "z": 0.4, "y": DECK_Y},
	"speed_mps": 2.2, "turn_rate_rad_s": 0.3,
	"slots": [], "default_slots": [],
	"pivots": ["Pivot_LateenYard", "Pivot_Rudder", "Pivot_WinchBoom", "Pivot_Gangway", "Pivot_Garland_0"],
	"crew": {"people": "xanadu", "tiers": [["lake_boatman", 0.8], ["town", 0.2]]},
	## the hold (XaCargoHold.new(cap_kg, lo, hi)): its burden and the box packs stow in, in the hull's frame
	"hold": {"cap_kg": CAP_KG, "lo": [-HOLD_HW, HOLD_Y, STOW_Z0], "hi": [HOLD_HW, STOW_TOP, HOLD_Z1], "porters": 4, "trip_s": 24.0},
	## the deck box for KratorWatercraftSpline (its vessel's deck_size, deck_y): the hold's floor, under the packs
	"walk_deck": {"deck_size": Vector3(2.0 * HOLD_HW, 0.2, HOLD_Z1 - HOLD_Z0), "deck_y": HOLD_Y - 0.1},
}


# ---------------------------------------------------------------------------------------------------------- the hull's lines
static func half_beam(z: float) -> float:
	if z >= Z_MID:
		var f := clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0)
		return BEAM * 0.5 * pow(maxf(1.0 - pow(f, 1.8), 0.0), 0.8)
	var a := clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0)
	return BEAM * 0.5 * (1.0 - 0.45 * pow(a, 2.2))


static func sheer(z: float) -> float:
	if z >= Z_MID:
		return 1.35 + 0.95 * pow(clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0), 2.2)
	return 1.35 + 0.45 * pow(clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0), 2.0)


static func keel(z: float) -> float:
	if z >= Z_MID:
		return -DRAFT + 0.7 * pow(clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0), 2.5)
	return -DRAFT + 0.35 * pow(clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0), 3.0)


## the outer skin at station z, girth t (0 the keel, TF the chine, 1 the sheer), side s (+1 starboard): a flat bottom, then
## a round bilge up to the sheer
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


## the foredeck's top at z (the side decks' level at the hold, rising under the sheer to the bow)
static func fore_y(z: float) -> float:
	return maxf(DECK_Y, sheer(z) - 0.45)


static func _z_at(i: int) -> float:
	return ZS + (ZB - ZS) * float(i) / float(NZ)


# ---------------------------------------------------------------------------------------------------------- the hull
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
			for j in TS.size() - 1:
				var tm: float = (float(TS[j]) + float(TS[j + 1])) * 0.5
				var m := "bottom" if tm < 0.74 else ("fb_teal" if tm < 0.85 else ("fb_ochre" if tm < 0.91 else "fb_red"))
				F._quad(g, m, [P[i][j], P[i + 1][j], P[i + 1][j + 1], P[i][j + 1]], [N[i][j], N[i + 1][j], N[i + 1][j + 1], N[i][j + 1]])
				if j >= 5:   # the inside, above the hold's ceiling: the skin less the planking
					var q: Array = []
					var qn: Array = []
					var folded := false
					for ij: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
						var pin: Vector3 = (P[ij[0]][ij[1]] as Vector3) - (N[ij[0]][ij[1]] as Vector3) * TH
						if pin.x * s < 0.004:
							folded = true
						q.append(pin)
						qn.append(-(N[ij[0]][ij[1]] as Vector3))
					if not folded:
						F._quad(g, "fb_inner", q, qn)
		# the gunwale's cap, a wale along it, a red rubbing strake lower down
		var top := TS.size() - 1
		var wale: Array = []
		for i in NZ:
			var a: Vector3 = P[i][top]
			var b: Vector3 = P[i + 1][top]
			var ai: Vector3 = a - (N[i][top] as Vector3) * TH
			var bi: Vector3 = b - (N[i + 1][top] as Vector3) * TH
			if signf(ai.x) != s:
				ai.x = 0.0
			if signf(bi.x) != s:
				bi.x = 0.0
			F._quad(g, "fb_wood", [a, b, bi, ai], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
		for i in NZ + 1:
			wale.append((P[i][top] as Vector3) + (N[i][top] as Vector3) * 0.015 + Vector3(0.0, -0.035, 0.0))
		F._tube(g, "fb_wood", wale, 0.04, 6, true)
		var strake: Array = []
		for i in range(2, NZ - 1):
			strake.append(section(_z_at(i), 0.80, s) + (N[i][9] as Vector3) * 0.012)
		F._tube(g, "fb_red", strake, 0.022, 5, true)
		# the painted wheel on the bow
		var wz := 6.6
		var wy := 1.55
		F._wheel(g, "fb_ochre", Vector3(s * (outer_half_width(wz, wy) + 0.014), wy, wz), Vector3(s, 0, 0), 0.22)
	# the transom
	var tr: Array = []
	for t: float in TS:
		tr.append(section(ZS, t, -1.0))
	var rev := TS.duplicate()
	rev.reverse()
	for t: float in rev:
		if t > 0.0:
			tr.append(section(ZS, t, 1.0))
	tr.reverse()
	F._face(g, "fb_red", tr, Vector3(0.0, 0.4, ZS + 1.0))
	F._wheel(g, "fb_ochre", Vector3(0.75, 1.25, ZS - 0.014), Vector3(0, 0, -1), 0.2)
	F._wheel(g, "fb_ochre", Vector3(-0.75, 1.25, ZS - 0.014), Vector3(0, 0, -1), 0.2)


## a flat deck strip from z0 to z1 at y between half-breadths given by fn(z) -> [x0, x1] (x0 < x1)
static func _strip(g: Dictionary, m: String, z0: float, z1: float, y: float, fn: Callable, n: int) -> void:
	for k in n:
		var za := z0 + (z1 - z0) * float(k) / float(n)
		var zb := z0 + (z1 - z0) * float(k + 1) / float(n)
		var a: Array = fn.call(za)
		var b: Array = fn.call(zb)
		F._quad(g, m, [Vector3(a[0], y, za), Vector3(a[1], y, za), Vector3(b[1], y, zb), Vector3(b[0], y, zb)],
			[Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])


static func _decks(g: Dictionary) -> void:
	# the poop, from the transom to the hold
	_strip(g, "cf_deck", ZS + TH, HOLD_Z0 - CT, DECK_Y, func(z: float) -> Array:
		var w := deck_half_width(z, DECK_Y)
		return [-w, w], 12)
	# the side decks along the hold
	for s: float in [-1.0, 1.0]:
		_strip(g, "cf_deck", HOLD_Z0 - CT, HOLD_Z1 + CT, DECK_Y, func(z: float) -> Array:
			var w := deck_half_width(z, DECK_Y)
			return [HOLD_HW + CT, w] if s > 0.0 else [-w, -HOLD_HW - CT], 16)
	# the foredeck, from the hold to the stem, rising under the sheer
	var nf := 16
	var z_end := ZB - 0.35
	for k in nf:
		var za := HOLD_Z1 + CT + (z_end - HOLD_Z1 - CT) * float(k) / float(nf)
		var zb := HOLD_Z1 + CT + (z_end - HOLD_Z1 - CT) * float(k + 1) / float(nf)
		var ya := fore_y(za)
		var yb := fore_y(zb)
		var wa := deck_half_width(za, ya)
		var wb := deck_half_width(zb, yb)
		var nn := Vector3(0, yb - ya, zb - za).cross(Vector3(1, 0, 0)).normalized()
		if nn.y < 0.0:
			nn = -nn
		F._quad(g, "cf_deck", [Vector3(-wa, ya, za), Vector3(wa, ya, za), Vector3(wb, yb, zb), Vector3(-wb, yb, zb)], [nn, nn, nn, nn])
	# the hold: its ceiling, its walls inside (plank lining from the ceiling to the coamings' top), the coamings outside
	# above the decks, their caps
	_strip(g, "cf_deck", HOLD_Z0, HOLD_Z1, HOLD_Y, func(_z: float) -> Array: return [-HOLD_HW, HOLD_HW], 8)
	for s: float in [-1.0, 1.0]:
		var x := s * HOLD_HW
		var pts := [Vector3(x, HOLD_Y, HOLD_Z0), Vector3(x, HOLD_Y, HOLD_Z1), Vector3(x, COAM_TOP, HOLD_Z1), Vector3(x, COAM_TOP, HOLD_Z0)]
		if s < 0.0:
			pts.reverse()
		F._face(g, "cf_lining", pts, Vector3(s * 3.0, 0.4, (HOLD_Z0 + HOLD_Z1) * 0.5))   # facing into the hold
		var xo := s * (HOLD_HW + CT)
		var po := [Vector3(xo, DECK_Y, HOLD_Z0 - CT), Vector3(xo, DECK_Y, HOLD_Z1 + CT), Vector3(xo, COAM_TOP, HOLD_Z1 + CT), Vector3(xo, COAM_TOP, HOLD_Z0 - CT)]
		F._face(g, "fb_teal", po, Vector3(0, 0.4, (HOLD_Z0 + HOLD_Z1) * 0.5))
		F._quad(g, "fb_wood", [Vector3(x, COAM_TOP, HOLD_Z0), Vector3(x, COAM_TOP, HOLD_Z1), Vector3(xo, COAM_TOP, HOLD_Z1 + CT), Vector3(xo, COAM_TOP, HOLD_Z0 - CT)],
			[Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	for e: float in [-1.0, 1.0]:
		var z := HOLD_Z1 if e > 0.0 else HOLD_Z0
		var zo := z + e * CT
		F._face(g, "cf_lining", [Vector3(-HOLD_HW, HOLD_Y, z), Vector3(HOLD_HW, HOLD_Y, z), Vector3(HOLD_HW, COAM_TOP, z), Vector3(-HOLD_HW, COAM_TOP, z)],
			Vector3(0, 0.4, z + e))
		var yo := fore_y(zo) if e > 0.0 else DECK_Y
		F._face(g, "fb_teal", [Vector3(-HOLD_HW - CT, yo, zo), Vector3(HOLD_HW + CT, yo, zo), Vector3(HOLD_HW + CT, COAM_TOP, zo), Vector3(-HOLD_HW - CT, COAM_TOP, zo)],
			Vector3(0, 0.4, 0.0))
		F._quad(g, "fb_wood", [Vector3(-HOLD_HW - CT, COAM_TOP, zo), Vector3(HOLD_HW + CT, COAM_TOP, zo), Vector3(HOLD_HW, COAM_TOP, z), Vector3(-HOLD_HW, COAM_TOP, z)],
			[Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	# the hold's ladder against its after wall, its rungs, up to the coaming
	for sx: float in [-1.0, 1.0]:
		F._tube(g, "fb_wood", [Vector3(sx * 0.24, HOLD_Y, HOLD_Z0 + 0.32), Vector3(sx * 0.24, COAM_TOP + 0.25, HOLD_Z0 + 0.06)], 0.03, 6, true)
	var nr := 6
	for k in nr:
		var f := (float(k) + 0.7) / float(nr + 0.5)
		var p := Vector3(0.0, HOLD_Y, HOLD_Z0 + 0.32).lerp(Vector3(0.0, COAM_TOP + 0.25, HOLD_Z0 + 0.06), f)
		F._tube(g, "fb_wood", [p + Vector3(-0.24, 0, 0), p + Vector3(0.24, 0, 0)], 0.02, 6, true)
	# the step at the mast's foot, a pair of bitts on the foredeck, the rudder's head block on the transom
	F._box(g, "fb_wood", Vector3(0.0, fore_y(MAST_Z) + 0.06, MAST_Z), Vector3(0.42, 0.12, 0.5))
	for sx: float in [-1.0, 1.0]:
		var bz := 7.2
		F._tube(g, "fb_wood", [Vector3(sx * 0.35, fore_y(bz) - 0.02, bz), Vector3(sx * 0.35, fore_y(bz) + 0.42, bz)], 0.07, 8, true)
	F._box(g, "fb_wood", Vector3(0.0, sheer(ZS) - 0.06, ZS - 0.06), Vector3(0.4, 0.14, 0.18))
	# rope fenders on the starboard side, hung from the gunwale
	for fz: float in [0.8, 2.6, -5.0]:
		var y := sheer(fz)
		var x := outer_half_width(fz, y - 0.45) + 0.1
		F._tube(g, "fb_rope", [Vector3(outer_half_width(fz, y) - 0.02, y + 0.02, fz), Vector3(x, y - 0.22, fz)], 0.012, 5, true)
		F._tube(g, "fb_rope", [Vector3(x, y - 0.24, fz), Vector3(x + 0.01, y - 0.4, fz), Vector3(x, y - 0.56, fz)], [0.09, 0.11, 0.08], 10, true)


# ---------------------------------------------------------------------------------------------------------- the rig
static func _rig(g: Dictionary) -> void:
	var foot := Vector3(0.0, fore_y(MAST_Z) + 0.1, MAST_Z)
	F._tube(g, "fb_mast", [foot, Vector3(0.0, MAST_TOP, MAST_Z)], [MAST_R, MAST_R * 0.65], 12, true)
	F._box(g, "fb_wood", Vector3(0.0, MAST_TOP - 0.18, MAST_Z), Vector3(0.22, 0.36, 0.26))
	F._tube(g, "bronze", [foot + Vector3(0, 0.0, 0), foot + Vector3(0, 0.12, 0)], MAST_R + 0.03, 12, true)
	# shrouds to both gunwales abaft the mast
	for sx: float in [-1.0, 1.0]:
		var zs := MAST_Z - 1.3
		var ys := sheer(zs)
		F._tube(g, "fb_rope", [Vector3(0.0, MAST_TOP - 0.4, MAST_Z), Vector3(sx * (outer_half_width(zs, ys) - 0.03), ys + 0.03, zs)], 0.014, 5, true)
	# the stem post: wrapped in the ferry's cloths, an ochre knob on its head
	var sp_foot := Vector3(0.0, sheer(ZB) - 0.15, ZB - 0.1)
	var post_top := Vector3(0.0, sheer(ZB) + 0.9, ZB + 0.18)
	F._tube(g, "fb_wood", [sp_foot, post_top], [0.11, 0.085], 10, true)
	for k in 4:
		var f0 := 0.25 + 0.15 * float(k)
		F._tube(g, F.WRAPS[k], [sp_foot.lerp(post_top, f0), sp_foot.lerp(post_top, f0 + 0.1)], 0.118 - 0.004 * float(k), 10, true)
	F._ball(g, "fb_ochre", post_top + Vector3(0.0, 0.06, 0.01), 0.1, 8, 5)
	# the prayer flags, from the masthead to the post
	var A := Vector3(0.0, MAST_TOP - 0.08, MAST_Z)
	var Bp := post_top + Vector3(0.0, 0.02, -0.04)
	var sag := 0.45
	var line: Array = []
	for k in 25:
		var t := float(k) / 24.0
		line.append(A.lerp(Bp, t) + Vector3(0.0, -sag * 4.0 * t * (1.0 - t), 0.0))
	F._tube(g, "fb_rope", line, 0.007, 4, true)
	var nfl := 15
	for k in nfl:
		var t := (float(k) + 1.0) / (float(nfl) + 1.0)
		var p := A.lerp(Bp, t) + Vector3(0.0, -sag * 4.0 * t * (1.0 - t), 0.0)
		var d := (Bp - A).normalized()
		var hw := 0.09
		var h := 0.24
		F._quad(g, B.FLAGS[k % B.FLAGS.size()], [p - d * hw, p + d * hw, p + d * hw + Vector3(0, -h, 0.01), p - d * hw + Vector3(0, -h, 0.01)],
			[Vector3.RIGHT, Vector3.RIGHT, Vector3.RIGHT, Vector3.RIGHT])
	# the derrick's topping lift: from the masthead to the boom's head (the boom swings a little: it hangs slack)
	F._tube(g, "fb_rope", [Vector3(0.0, MAST_TOP - 0.3, MAST_Z - 0.1), BOOM_TIP + Vector3(0.0, 0.08, 0.05)], 0.012, 5, true)


## the yard and sail, in the yard pivot's frame (its origin on the mast's axis at YARD_Y): the fishing boat's, larger
static func _yard(g: Dictionary) -> void:
	var o := Vector3(0.0, YARD_Y, MAST_Z)
	var T := TACK - o
	var P := PEAK - o
	var C := CLEW - o
	var d := (P - T).normalized()
	var a := T - d * 0.5
	var b := P + d * 0.25
	var yard: Array = []
	var rr: Array = []
	for k in 13:
		var f := float(k) / 12.0
		yard.append(a.lerp(b, f))
		rr.append(0.045 + 0.06 * clampf(1.0 - absf(f - 0.38) / 0.62, 0.0, 1.0))
	F._tube(g, "fb_mast", yard, rr, 8, true)
	var sl := T.lerp(P, (TACK.z - MAST_Z) / (TACK.z - PEAK.z))
	F._tube(g, "fb_rope", [sl + Vector3(0.0, 0.1, 0.0), Vector3(-0.08, MAST_TOP - 0.12 - YARD_Y, 0.0)], 0.018, 5, true)
	for k in 3:
		var p := sl + d * (0.09 * float(k) - 0.09)
		F._tube(g, "fb_rope", [p - d * 0.03, p + d * 0.03], 0.12, 8, true)
	var n0 := (P - T).cross(C - T).normalized()
	if n0.x > 0.0:
		n0 = -n0
	var S = F._s(g, "fb_sail")
	var n := 16
	var idx := {}
	for i in n + 1:
		for j in n + 1 - i:
			var l2 := float(i) / float(n)
			var l3 := float(j) / float(n)
			var l1 := 1.0 - l2 - l3
			idx[Vector2i(i, j)] = S.v.size()
			S.v.append(T * l1 + P * l2 + C * l3 + Vector3(-BELLY * 27.0 * l1 * l2 * l3, 0.0, 0.0))
			S.n.append(n0)
	for i in n:
		for j in n - i:
			F._tri(S, idx[Vector2i(i, j)], idx[Vector2i(i + 1, j)], idx[Vector2i(i, j + 1)], n0)
			if j < n - i - 1:
				F._tri(S, idx[Vector2i(i + 1, j)], idx[Vector2i(i + 1, j + 1)], idx[Vector2i(i, j + 1)], n0)
	F._tube(g, "fb_rope", [T, C], 0.02, 5, true)
	F._tube(g, "fb_rope", [C, P], 0.02, 5, true)
	F._tube(g, "fb_rope", [C, C + Vector3(0.06, -0.35, 0.1), C + Vector3(0.14, -0.6, 0.2)], 0.016, 5, true)
	var mid := (T + P + C) / 3.0
	for side: float in [1.0, -1.0]:
		var t := {}
		F._wheel(t, "cl_maroon", mid + n0 * side * 0.02, n0 * side, 0.8)
		var S2 = t["cl_maroon"]
		for k in S2.v.size():
			var v: Vector3 = S2.v[k]
			var off := (v - T).dot(n0)
			var flat := v - n0 * off
			S2.v[k] = _sail_point(T, P, C, flat) + n0 * off
		B._merge(g, t)


static func _sail_point(T: Vector3, P: Vector3, C: Vector3, p: Vector3) -> Vector3:
	var v0 := P - T
	var v1 := C - T
	var v2 := p - T
	var d00 := v0.dot(v0)
	var d01 := v0.dot(v1)
	var d11 := v1.dot(v1)
	var d20 := v2.dot(v0)
	var d21 := v2.dot(v1)
	var den := d00 * d11 - d01 * d01
	var l2 := clampf((d11 * d20 - d01 * d21) / den, 0.0, 1.0)
	var l3 := clampf((d00 * d21 - d01 * d20) / den, 0.0, 1.0)
	var l1 := maxf(1.0 - l2 - l3, 0.0)
	return p + Vector3(-BELLY * 27.0 * l1 * l2 * l3, 0.0, 0.0)


## the derrick in its pivot's frame (the heel at the origin): the boom out over the hold, the fall and its hook, a sling
static func _boom(g: Dictionary) -> void:
	var tip := BOOM_TIP - BOOM_HEEL
	F._tube(g, "fb_mast", [Vector3.ZERO, tip], [0.075, 0.055], 8, true)
	F._tube(g, "bronze", [Vector3(0, 0, 0.05), Vector3(0, 0, -0.08)], 0.09, 8, true)
	F._box(g, "fb_wood", tip + Vector3(0.0, -0.06, 0.0), Vector3(0.12, 0.16, 0.2))
	var hook := Vector3(tip.x, HOOK_Y - BOOM_HEEL.y, tip.z)
	F._tube(g, "fb_rope", [tip + Vector3(0, -0.12, 0), hook + Vector3(0, 0.1, 0)], 0.014, 5, true)
	# the fall's hauling part back along the boom to a cleat at the mast
	F._tube(g, "fb_rope", [tip + Vector3(0.05, -0.08, 0), Vector3(0.12, 0.1, -0.15), Vector3(0.12, -0.55, 0.05)], 0.012, 5, true)
	F._box(g, "bronze", hook + Vector3(0, 0.06, 0), Vector3(0.05, 0.1, 0.03))
	var hk: Array = []
	for k in 9:
		var a := PI * 1.3 * float(k) / 8.0
		hk.append(hook + Vector3(0.0, -0.06 - sin(a) * 0.06, -cos(a) * 0.06))
	F._tube(g, "bronze", hk, 0.012, 5, true)
	# the sling: two rope loops hanging from the hook
	for e: float in [-1.0, 1.0]:
		var lp: Array = []
		for k in 11:
			var a := PI * float(k) / 10.0
			lp.append(hook + Vector3(e * 0.12 * sin(a), -0.1 - 0.42 * sin(a * 0.5 + PI * 0.25) * sin(a), e * 0.02))
		F._tube(g, "fb_rope", lp, 0.011, 5, false)


## the rudder in its pivot's frame (the pintles' axis through the origin): the blade aft and down, the stock, the tiller
## forward over the poop
static func _rudder(g: Dictionary) -> void:
	var y_bot := -DRAFT - 0.1 - RUDDER_AT.y
	F._tube(g, "fb_wood", [Vector3(0, y_bot, -0.04), Vector3(0, TILLER_Y, -0.04)], 0.07, 8, true)
	var bl := [Vector3(0, y_bot, -0.06), Vector3(0, y_bot, -1.0), Vector3(0, 0.05 - RUDDER_AT.y + 0.35, -0.75), Vector3(0, 0.6 - RUDDER_AT.y + 0.3, -0.08)]
	for e: float in [-1.0, 1.0]:
		var face: Array = []
		for p: Vector3 in bl:
			face.append(p + Vector3(e * 0.035, 0, 0))
		if e < 0.0:
			face.reverse()
		F._face(g, "bottom", face, Vector3(0, -0.3, -0.5))
	# the blade's painted upper part, its edges
	F._tube(g, "fb_red", [bl[0], bl[1], bl[2], bl[3]], 0.036, 4, false)
	# the pintle straps on the transom
	for py: float in [-0.2, 0.5]:
		F._box(g, "iron", Vector3(0.0, py, 0.02), Vector3(0.2, 0.06, 0.16))
	# the tiller, forward from the stock's head
	F._tube(g, "fb_wood", [Vector3(0, TILLER_Y, -0.04), Vector3(0, TILLER_Y + 0.08, 0.6), Vector3(0, TILLER_Y + 0.04, TILLER_L)], [0.07, 0.055, 0.04], 8, true)
	F._ball(g, "fb_ochre", Vector3(0, TILLER_Y + 0.1, -0.04), 0.085, 8, 5)


## the gangway in its pivot's frame (the hinge at the origin; out along +x when deployed, its width aft): a plank with
## cleats, a rope rail on one side on two stanchions
static func _gangway(g: Dictionary) -> void:
	var c := Vector3(GANG_L * 0.5, -0.035, -GANG_W * 0.5)
	F._box(g, "fb_wood", c, Vector3(GANG_L, 0.06, GANG_W))
	var k := 0.3
	while k < GANG_L - 0.1:
		F._box(g, "fb_wood", Vector3(k, 0.012, -GANG_W * 0.5), Vector3(0.04, 0.025, GANG_W - 0.04))
		k += 0.35
	F._box(g, "iron", Vector3(0.05, -0.03, -GANG_W * 0.5), Vector3(0.1, 0.07, GANG_W + 0.02))


# ---------------------------------------------------------------------------------------------------------- the stern's awning
static func awning_y(x: float, z: float) -> float:
	var w := deck_half_width(z, sheer(z)) - 0.03
	var y0 := sheer(z) - 0.02
	var f := clampf(absf(x) / w, 0.0, 1.0)
	return y0 + (DECK_Y + AWN_CROWN - y0) * sqrt(maxf(1.0 - f * f, 0.0))


static func _awning(g: Dictionary) -> void:
	var nx := 20
	var nzs := 8
	var grid: Array = []
	for i in nzs + 1:
		var z := AWN_Z0 + (AWN_Z1 - AWN_Z0) * float(i) / float(nzs)
		var w := deck_half_width(z, sheer(z)) - 0.03
		var row: Array = []
		for j in nx + 1:
			var x := -w + 2.0 * w * float(j) / float(nx)
			row.append(Vector3(x, awning_y(x, z), z))
		grid.append(row)
	for i in nzs:
		for j in nx:
			var a: Vector3 = grid[i][j]
			var b: Vector3 = grid[i][j + 1]
			var c: Vector3 = grid[i + 1][j + 1]
			var e: Vector3 = grid[i + 1][j]
			var mx := (a.x + b.x) * 0.5
			var w := deck_half_width(a.z, sheer(a.z))
			var nn := Vector3(mx / w, sqrt(maxf(1.0 - (mx / w) * (mx / w), 0.05)), 0.0).normalized()
			F._quad(g, "fb_reed", [a, b, c, e], [nn, nn, nn, nn])
	for i: int in [0, 2, 4, 6, 8]:
		var hoop: Array = []
		for p: Vector3 in (grid[i] as Array):
			hoop.append(p + Vector3(0.0, -0.03, 0.0))
		F._tube(g, "fb_bamboo", hoop, 0.03, 6, true)
	F._tube(g, "fb_bamboo", [Vector3(0.0, DECK_Y + AWN_CROWN - 0.04, AWN_Z0 - 0.05), Vector3(0.0, DECK_Y + AWN_CROWN - 0.04, AWN_Z1 + 0.05)], 0.028, 6, true)
	# the crew's gear under it: a water jar, a coil of line, a rolled sleeping mat
	var jc := Vector3(-0.95, DECK_Y, -7.0)
	F._tube(g, "fb_clay", [jc, jc + Vector3(0, 0.08, 0), jc + Vector3(0, 0.2, 0), jc + Vector3(0, 0.3, 0), jc + Vector3(0, 0.34, 0), jc + Vector3(0, 0.38, 0)],
		[0.07, 0.12, 0.14, 0.09, 0.05, 0.06], 14, true)
	F._tube(g, "fb_reed", [Vector3(0.55, DECK_Y + 0.11, -7.2), Vector3(1.05, DECK_Y + 0.11, -7.2)], 0.11, 10, true)
	var cc := Vector3(-0.6, DECK_Y, -4.9)
	var coil: Array = []
	for k in 60:
		var a := TAU * float(k) / 15.0
		var r := 0.15 + 0.015 * float(k) / 15.0
		coil.append(cc + Vector3(cos(a) * r, 0.015 + 0.02 * float(k) / 15.0, sin(a) * r))
	F._tube(g, "fb_rope", coil, 0.014, 5, true)


# ---------------------------------------------------------------------------------------------------------- the packs
## one pack of good g, its footprint w by l (less PACK_GAP) and h high, centred on the origin with its bottom at y 0
static func pack_geo(good: String) -> Dictionary:
	F.add_mats(B.MATS)
	F.add_mats(MATS)
	var kind := Hold.pack_of(good)
	var P: Dictionary = Hold.PACK[kind]
	var W := float(P["w"]) * Hold.CELL - PACK_GAP
	var L := float(P["l"]) * Hold.CELL - PACK_GAP
	var H := float(P["h"])
	var g := {}
	match kind:
		"sack":
			var m := {"salt": "cf_burlap_salt", "cacao": "cf_burlap_dark"}.get(good, "cf_burlap") as String
			_sack(g, m, W, H, L)
			# the tied neck at its starboard end
			F._tube(g, m, [Vector3(W * 0.5 - 0.07, H * 0.5, 0), Vector3(W * 0.5 - 0.02, H * 0.52, 0)], [0.05, 0.035], 8, true)
			F._tube(g, "fb_rope", [Vector3(W * 0.5 - 0.06, H * 0.5, 0), Vector3(W * 0.5 - 0.045, H * 0.505, 0)], 0.055, 8, true)
		"basket":
			var r := minf(W, L) * 0.5 - 0.02
			B._basket(g, Vector3.ZERO, r, H - 0.06, 0, 0)
			if good == "fish":   # salted fish laid in the basket (shorter than the fishing boat's catch: they lie inside it)
				for k in 6:
					var a := float(k) * 2.4
					var p := Vector3(cos(a) * r * 0.35, (H - 0.06) * (0.72 + 0.05 * float(k % 3)), sin(a) * r * 0.35)
					B._ellipsoid(g, "fb_fish", p, Vector3(0.022, 0.035, 0.1), Basis(Vector3.UP, a + 0.8) * Basis(Vector3.FORWARD, 0.35 * sin(a)))
			if good == "fruit":
				for k in 7:
					var a := float(k) * 2.4
					var rr := 0.0 if k == 0 else r * 0.5
					F._ball(g, "cf_fruit", Vector3(cos(a) * rr, H - 0.1 + 0.02 * float(k % 2), sin(a) * rr), 0.05, 8, 5)
		"chest":
			F._box(g, "cf_chest", Vector3(0, (H - 0.04) * 0.5, 0), Vector3(W, H - 0.04, L))
			F._box(g, "cf_chest", Vector3(0, H - 0.02, 0), Vector3(W - 0.02, 0.04, L - 0.02))
			for e: float in [-1.0, 1.0]:
				F._box(g, "bronze", Vector3(e * (W * 0.5 - 0.06), (H - 0.04) * 0.5, 0), Vector3(0.04, H - 0.04, L + 0.006))
			F._wheel(g, "fb_ochre", Vector3(0, H * 0.45, L * 0.5 + 0.002), Vector3(0, 0, 1), 0.1)
			F._wheel(g, "fb_ochre", Vector3(0, H * 0.45, -L * 0.5 - 0.002), Vector3(0, 0, -1), 0.1)
		"casket":
			F._box(g, "cf_lacquer", Vector3(0, H * 0.5, 0), Vector3(W, H, L))
			for e: float in [-1.0, 1.0]:
				F._box(g, "bronze", Vector3(e * (W * 0.5 - 0.03), H * 0.5 + 0.0015, 0), Vector3(0.025, H + 0.003, L + 0.006))
		"bale":
			var m2 := "cf_wrap_maroon" if good == "brocade" else "cf_cotton"
			F._box(g, m2, Vector3(0, H * 0.5, 0), Vector3(W, H - 0.012, L))
			var cord := "cl_gold" if good == "brocade" else "fb_rope"
			for f: float in [-0.33, 0.0, 0.33]:
				F._box(g, cord, Vector3(0, H * 0.5, f * L), Vector3(W + 0.012, H, 0.03))
		"crate":
			F._box(g, "cf_straw", Vector3(0, (H - 0.05) * 0.5, 0), Vector3(W - 0.06, H - 0.05, L - 0.06))
			for ex: float in [-1.0, 1.0]:
				for ez: float in [-1.0, 1.0]:
					F._box(g, "cf_slat", Vector3(ex * (W * 0.5 - 0.025), H * 0.5, ez * (L * 0.5 - 0.025)), Vector3(0.05, H, 0.05))
			for k in 3:
				var y := 0.06 + (H - 0.12) * float(k) / 2.0
				F._box(g, "cf_slat", Vector3(0, y, L * 0.5 - 0.012), Vector3(W - 0.1, 0.08, 0.024))
				F._box(g, "cf_slat", Vector3(0, y, -L * 0.5 + 0.012), Vector3(W - 0.1, 0.08, 0.024))
				F._box(g, "cf_slat", Vector3(W * 0.5 - 0.012, y, 0), Vector3(0.024, 0.08, L - 0.1))
				F._box(g, "cf_slat", Vector3(-W * 0.5 + 0.012, y, 0), Vector3(0.024, 0.08, L - 0.1))
			# the pots' mouths in the straw
			for p: Vector2 in [Vector2(-0.13, -0.13), Vector2(0.13, -0.13), Vector2(-0.13, 0.13), Vector2(0.13, 0.13)]:
				var c := Vector3(p.x, H - 0.1, p.y)
				F._tube(g, "fb_clay", [c, c + Vector3(0, 0.05, 0), c + Vector3(0, 0.08, 0)], [0.09, 0.07, 0.05], 10, true)
		"box":
			F._box(g, "cf_chest", Vector3(0, H * 0.5, 0), Vector3(W, H - 0.012, L))
			for f: float in [-0.3, 0.3]:
				F._box(g, "iron", Vector3(f * W, H * 0.5, 0), Vector3(0.035, H, L + 0.012))
		"roll":
			var r2 := minf(H, L) * 0.5 - 0.012
			var cy := r2 + 0.012   # (the ties' cord clears the floor)
			F._tube(g, "fb_reed", [Vector3(-W * 0.5, cy, 0), Vector3(W * 0.5, cy, 0)], r2, 12, true)
			for f: float in [-0.3, 0.3]:
				var ring: Array = []
				for k in 13:
					var a := TAU * float(k) / 12.0
					ring.append(Vector3(f * W, cy + sin(a) * (r2 + 0.004), cos(a) * (r2 + 0.004)))
				F._tube(g, "fb_rope", ring, 0.008, 4, false)
		"jar":
			var m3 := "cf_glaze" if good == "honey" else "fb_clay"
			var R := minf(W, L) * 0.5 - 0.005
			var ys := [0.0, 0.08, 0.22, 0.38, 0.45, 0.48]
			var rs := [0.6, 0.94, 1.0, 0.7, 0.36, 0.42]
			var pts: Array = []
			var rad: Array = []
			for k in ys.size():
				pts.append(Vector3(0, float(ys[k]) * H / 0.5, 0))
				rad.append(float(rs[k]) * R)
			F._tube(g, m3, pts, rad, 14, true)
			if good == "honey":   # a cloth tied over the mouth
				F._tube(g, "cf_cotton", [Vector3(0, 0.44 * H / 0.5, 0), Vector3(0, 0.49 * H / 0.5, 0), Vector3(0, H - 0.004, 0)], [R * 0.46, R * 0.46, R * 0.2], 12, true)
	return g


## a sack lying athwartships: a superellipsoid filling the footprint, flattened where it rests
static func _sack(g: Dictionary, m: String, W: float, H: float, L: float) -> void:
	var t := {}
	F._ball(t, m, Vector3.ZERO, 1.0, 12, 8)
	var S = t[m]
	var D = F._s(g, m)
	var base: int = D.v.size()
	var rad := Vector3(W * 0.5 - 0.06, H * 0.5, L * 0.5)
	var p := 0.55
	for k in S.v.size():
		var v: Vector3 = S.v[k]
		var q := Vector3(signf(v.x) * pow(absf(v.x), p), signf(v.y) * pow(absf(v.y), p), signf(v.z) * pow(absf(v.z), p))
		var nn := Vector3(signf(v.x) * pow(absf(v.x), 2.0 - p) / rad.x, signf(v.y) * pow(absf(v.y), 2.0 - p) / rad.y, signf(v.z) * pow(absf(v.z), 2.0 - p) / rad.z)
		D.v.append(Vector3(q.x * rad.x, H * 0.5 + q.y * rad.y, q.z * rad.z))
		D.n.append(nn.normalized() if nn.length() > 1e-6 else v)
	for k in S.i.size():
		D.i.append(base + S.i[k])


static var _pack_meshes := {}


static func pack_mesh(good: String) -> ArrayMesh:
	if not _pack_meshes.has(good):
		_pack_meshes[good] = F.mesh_of(pack_geo(good))
	return _pack_meshes[good]


## the hull's hold (an XaCargoHold made from SPEC["hold"] the first time it is asked for)
static func hold_of(hull: Node3D) -> RefCounted:
	if hull.has_meta("xa_hold"):
		return hull.get_meta("xa_hold")
	var hs: Dictionary = SPEC["hold"]
	var a: Array = hs["lo"]
	var b: Array = hs["hi"]
	var h = Hold.new(float(hs["cap_kg"]), Vector3(a[0], a[1], a[2]), Vector3(b[0], b[1], b[2]))
	h.porters = int(hs["porters"])
	h.trip_s = float(hs["trip_s"])
	hull.set_meta("xa_hold", h)
	return h


## each pack's transform in the hull's frame, by good (its mesh's origin: the footprint's centre on the floor it rests on),
## a small turn on each (seeded by its place) so a tier is not a grid of clones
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


## the packs drawn where the hold has stowed them: one MultiMeshInstance3D a good under the hull's "Cargo" node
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


# ---------------------------------------------------------------------------------------------------------- meshes and the craft
static func gather(part: String) -> Dictionary:
	F.add_mats(B.MATS)
	F.add_mats(MATS)
	var g := {}
	match part:
		"hull":
			_hull(g)
			_decks(g)
		"rig":
			_rig(g)
		"yard":
			_yard(g)
		"boom":
			_boom(g)
		"rudder":
			_rudder(g)
		"gangway":
			_gangway(g)
		"awning":
			_awning(g)
		"garland":
			return F.gather("garland_2")
	return g


const PARTS := ["hull", "rig", "yard", "boom", "rudder", "gangway", "awning", "garland"]


static func inverted() -> int:
	var bad := 0
	for p: String in PARTS:
		bad += F.inverted_in(gather(p))
	for good: String in Hold.GOODS.keys():
		bad += F.inverted_in(pack_geo(good))
	return bad


## the gangway's hinge on the starboard rail
static func gang_hinge() -> Vector3:
	var y := sheer(GANG_Z)
	return Vector3(outer_half_width(GANG_Z, y) + 0.02, y + 0.04, GANG_Z)


## the stem post's head (the garland hangs under it)
static func post_top() -> Vector3:
	return Vector3(0.0, sheer(ZB) + 0.9, ZB + 0.18)


## the deck's colliders in the hull's frame: the poop, the side decks, the foredeck in steps, the hold's ceiling, its
## coamings (a walker on a side deck is kept out of the hold), the side rails (a gap at the gangway), the end walls, the
## mast. Boxes only (volumetric: godot/CLAUDE.md rule 3)
static func deck_shapes() -> Array:
	var out: Array = []
	var add := func(c: Vector3, sz: Vector3) -> void:
		var b := BoxShape3D.new()
		b.size = sz
		out.append({"shape": b, "transform": Transform3D(Basis.IDENTITY, c)})
	var step := 0.5
	var z := ZS + TH
	var z_end := ZB - 0.6
	while z < z_end - 1e-4:
		var z1 := minf(z + step, z_end)
		var zc := (z + z1) * 0.5
		var in_hold := zc > HOLD_Z0 and zc < HOLD_Z1
		var fy := fore_y(zc) if zc >= HOLD_Z1 else DECK_Y
		var yr := fy + 0.3
		var w := minf(deck_half_width(z, yr), deck_half_width(z1, yr))
		if in_hold:
			for s: float in [-1.0, 1.0]:
				var x0 := HOLD_HW + CT
				add.call(Vector3(s * (x0 + w) * 0.5, DECK_Y - 0.1, zc), Vector3(w - x0, 0.2, z1 - z))
		else:
			add.call(Vector3(0.0, fy - 0.1, zc), Vector3(2.0 * w, 0.2, z1 - z))
		for s: float in [-1.0, 1.0]:
			var g0 := GANG_Z - GANG_W - 0.1
			var g1 := GANG_Z + 0.1
			var gap := s > 0.0 and z1 > g0 and z < g1
			if gap:
				# the gangway's port (its width and a hand either side): the rail stops either side of it
				if z < g0:
					add.call(Vector3(s * (w + 0.05), fy + RAIL_H * 0.5, (z + g0) * 0.5), Vector3(0.1, RAIL_H, g0 - z))
				if z1 > g1:
					add.call(Vector3(s * (w + 0.05), fy + RAIL_H * 0.5, (g1 + z1) * 0.5), Vector3(0.1, RAIL_H, z1 - g1))
			else:
				add.call(Vector3(s * (w + 0.05), fy + RAIL_H * 0.5, zc), Vector3(0.1, RAIL_H, z1 - z))
		z = z1
	# the hold: its ceiling, its coamings (from the ceiling to the coamings' top)
	add.call(Vector3(0.0, HOLD_Y - 0.1, (HOLD_Z0 + HOLD_Z1) * 0.5), Vector3(2.0 * HOLD_HW, 0.2, HOLD_Z1 - HOLD_Z0))
	var hh := COAM_TOP - HOLD_Y
	for s: float in [-1.0, 1.0]:
		add.call(Vector3(s * (HOLD_HW + CT * 0.5), HOLD_Y + hh * 0.5, (HOLD_Z0 + HOLD_Z1) * 0.5), Vector3(CT, hh, HOLD_Z1 - HOLD_Z0 + 2.0 * CT))
	for e: float in [-1.0, 1.0]:
		var ze := (HOLD_Z1 + CT * 0.5) if e > 0.0 else (HOLD_Z0 - CT * 0.5)
		add.call(Vector3(0.0, HOLD_Y + hh * 0.5, ze), Vector3(2.0 * HOLD_HW + 2.0 * CT, hh, CT))
	# the transom's wall, the mast
	var wt := deck_half_width(ZS + 0.3, DECK_Y + 0.3)
	add.call(Vector3(0.0, DECK_Y + RAIL_H * 0.5, ZS - 0.02), Vector3(2.0 * wt + 0.2, RAIL_H, 0.1))
	var mf := fore_y(MAST_Z)
	add.call(Vector3(0.0, (mf + MAST_TOP) * 0.5, MAST_Z), Vector3(MAST_R * 2.0, MAST_TOP - mf, MAST_R * 2.0))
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
	root.name = "XaCargoFerry"
	_mi(root, "Hull", "hull")
	_mi(root, "Rig", "rig")
	_mi(root, "Awning", "awning")
	_pivot(root, "Pivot_LateenYard", Vector3(0.0, YARD_Y, MAST_Z), "yard")
	_pivot(root, "Pivot_Rudder", RUDDER_AT, "rudder")
	_pivot(root, "Pivot_WinchBoom", BOOM_HEEL, "boom")
	_pivot(root, "Pivot_Gangway", gang_hinge(), "gangway", Vector3(0.0, -PI * 0.5, 0.0))   # stowed along the rail
	_pivot(root, "Pivot_Garland_0", post_top() + Vector3(0.0, -0.16, 0.1), "garland")
	return {"proto": root, "shapes": deck_shapes()}


## the craft's measured extent: {lo, hi} over every mesh, and over the hull alone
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
