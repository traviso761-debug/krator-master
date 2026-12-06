extends RefCounted
## THE XANADU FISHING BOAT (2026-12-05; the owner: "make a xanadu style fishing boat"). A Lake Erehwon fisherman's boat,
## built procedurally here (no .glb, no paid calls) and bound in RideCars.WATERCRAFT_SPECS as `xanadu_fishing_boat`.
## It shares the long-tail ferry's primitives, its material loader (XaLongtailFerry.add_mats) and its seating (sit_on).
##
## THE CRAFT: the ferry's people at their work, not at their show. A plank boat of 7.6 m by 1.8 m drawing 0.38 m, its sheer
## rising to a short raked stem post and a lower stern; the ferry's palette worn down to a fisherman's (a tarred bottom,
## faded teal, ochre and red bands, an ochre eight-spoked wheel painted on each bow: the only mark, no text). One mast
## stepped through the forward thwart carries a lateen yard and an ochre sail with a maroon wheel painted on it; a steering
## oar is lashed to a pin on the starboard quarter. A reed-mat awning on bamboo hoops shades the aft thwart. Gear: the net
## heaped on the floor forward of the mast with its cork floats, a fold of it over the starboard gunwale to dry; wicker
## baskets of fish; a conical wicker trap; a clay water jar; a coil of line on the foredeck; a terracotta oil lamp in a
## bronze cage hung from a bamboo boom over the bow (night fishing, the fish drawn to the light). The stem post is wrapped in
## the ferry's cloths with a marigold garland, and a line of prayer flags (blue, white, red, green, yellow: plain cloth)
## runs from the masthead to it.
##
## THE FRAME: the ferry's (metres, +z the bow, +x starboard, y 0 the waterline, the keel at -DRAFT, faces wound clockwise).
##   B.build() -> {"proto": Node3D, "shapes": [{shape, transform}]}  (RideCars._ensure_hull_entry's entry)
##   B.SPEC                         the numbers RideCars.WATERCRAFT_SPECS takes
##   B.inverted()                   faces wound against their normals (0)
##   B.deck_half_width(z, y)        the inner half-breadth of the hull at (z, y)
##   B.bench_seats()                the thwarts' seats (B.SPEC["bench_seats"]): XaLongtailFerry.sit_on(fig, seat)
## Pivots (RideCars._step_watercraft_hull): Pivot_LateenYard (the yard and sail, swung about the mast), Pivot_SteeringSweep
## (the steering oar), Pivot_Garland_0 (on the stem post), Pivot_Lantern (the lamp, swinging from its boom).
const F := preload("res://krator/xa_longtail_ferry.gd")

const ZS := -3.6             # the transom
const ZB := 4.0              # the stem head
const Z_MID := -0.2          # the widest station
const BEAM := 1.8
const DRAFT := 0.38
const TH := 0.04             # the planking
const DECK_Y := 0.12         # the floorboards' top (over the swell's crests: the lake shows through a lower floor)
const FLOOR_Z0 := -3.3
const FLOOR_Z1 := 3.0        # the forward bulkhead; the foredeck covers the bow beyond it
const SEAT_Y := 0.47         # the thwarts' top over the floor: the ferry's benches' (F.SEAT_Y; sit_on's floor clamp takes it)
const THWARTS := [[-1.0, 1.0], [1.15, -1.0]]   # [z, the seated face: +1 the bow, -1 the stern (the mast thwart's sitters face aft)]
const THWART_D := 0.26
const MAST_Z := 1.25
const MAST_TOP := 4.25
const MAST_R := 0.085
const YARD_Y := 3.34         # where the yard crosses the mast: the pivot, on the mast's axis
const TACK := Vector3(-0.22, 1.75, 3.65)        # the sail's corners (the yard and sail hang to port of the mast)
const PEAK := Vector3(-0.22, 5.9, -2.6)
const CLEW := Vector3(-0.30, 2.3, -1.7)
const BELLY := 0.32          # the sail's fullness at its middle, to port
const STEER_Z := -3.05       # the steering oar's pin, on the starboard quarter
const HELM := Vector3(0.0, DECK_Y, -2.7)
const AWN_Z0 := -1.75        # the awning over the aft thwart
const AWN_Z1 := -0.45
const AWN_CROWN := 1.65      # its crown over the floor
const NET_Z0 := 1.5          # the heaped net, forward of the mast thwart
const NET_Z1 := 2.9
const LAMP_FOOT := Vector3(0.15, 0.0, 3.3)       # the lamp boom's foot (y: on the foredeck)
const LAMP_TIP := Vector3(0.25, 1.95, 4.6)
const POST_TOP := Vector3(0.0, 1.75, 4.12)       # the stem post's head
const RAIL_H := 0.9          # the side colliders over the floor (the gunwale is 0.56 m: a walker is kept aboard)
const FEET_AHEAD := 0.43     # a seated figure's feet ahead of its hips (the ferry's bench_seats rule)
const FEET_OUT := 0.36
const HIP_X_MIN := 0.30      # a seat's hips off the centreline (clear of the mast and the thwart's pillar)

const NZ := 40
const TS := F.TS

## name -> [library set, metres a repeat, sRGB tint or -1, how much of it, metal, two-sided, grain along z] (F.MATS's shape)
const MATS := {
	"fb_teal": ["wood.painted", 1.3, 0x3a8a84, 0.85, 0.0, false, 1.0],
	"fb_ochre": ["wood.painted", 1.3, 0xc48a34, 0.85, 0.0, false, 1.0],
	"fb_red": ["wood.painted", 1.3, 0x7a2a22, 0.9, 0.0, false, 1.0],
	"fb_inner": ["wood.weathered_brown_planks", 1.4, -1, 0.0, 0.0, false, 1.0],
	"fb_floor": ["wood.weathered_brown_planks", 1.4, -1, 0.0, 0.0, false, 0.0],
	"fb_wood": ["wood.timber", 1.2, -1, 0.0, 0.0, false, 1.0],
	"fb_mast": ["wood.timber", 1.6, 0x9a7a54, 0.4, 0.0, false, 0.0],
	"fb_bamboo": ["wood.bamboo001c", 0.6, -1, 0.0, 0.0, false, 0.0],
	"fb_sail": ["cloth.canvas.sail", 1.5, 0xd29a46, 0.75, 0.0, true, 0.0],
	"fb_rope": ["fibre.rope", 0.35, -1, 0.0, 0.0, false, 0.0],
	"fb_net": ["fibre.rope.twist", 0.12, 0x5a4a34, 0.75, 0.0, true, 0.0],
	"fb_netcord": ["fibre.rope", 0.2, 0x5a4a34, 0.6, 0.0, false, 0.0],
	"fb_cork": ["bark.cork", 0.3, -1, 0.0, 0.0, false, 0.0],
	"fb_wicker": ["reed.mat.woven", 0.3, 0xa27c48, 0.6, 0.0, true, 0.0],     # (fibre.wicker is dyed: the reed weave, tinted cane)
	"fb_reed": ["reed.mat.woven", 0.8, 0xb5975a, 0.7, 0.0, true, 0.0],
	"fb_clay": ["ceramic.terracotta", 0.4, -1, 0.0, 0.0, false, 0.0],
	"fb_fish": ["metal.steel.brushed", 0.3, 0xb8c4c8, 0.6, 0.5, false, 0.0],
	"fb_flag_red": ["cloth.canvas", 1.0, 0xb02424, 1.0, 0.0, true, 0.0],
	"fb_flag_green": ["cloth.canvas", 1.0, 0x2a8a3a, 1.0, 0.0, true, 0.0],
	"fb_flag_yellow": ["cloth.canvas", 1.0, 0xe8c020, 1.0, 0.0, true, 0.0],
}
const FLAGS := ["cl_lapis", "cl_white", "fb_flag_red", "fb_flag_green", "fb_flag_yellow"]   # the lungta's order

## the numbers RideCars.WATERCRAFT_SPECS takes (bounds_whd measured from the mesh by tests/xa_fishing_boat_test.gd)
const SPEC := {
	"native": "xa_fishing_boat", "variant": "", "culture": "xanadu",
	"factions": ["xanadu", "erewhon"],
	"bounds_whd": [1.876, 6.535, 9.288], "draft_m": DRAFT, "deck_y": DECK_Y,
	"hull_len_m": 7.6, "beam_m": BEAM,
	"helm_offset": HELM,
	"passenger_offsets": [Vector3(-0.35, DECK_Y, 0.15), Vector3(0.35, DECK_Y, 0.15)],
	"deck": {"x": 0.4, "z": 0.3, "y": DECK_Y},
	"speed_mps": 2.5, "turn_rate_rad_s": 0.5,
	"slots": [], "default_slots": [],
	"pivots": ["Pivot_LateenYard", "Pivot_SteeringSweep", "Pivot_Garland_0", "Pivot_Lantern"],
	## who crews her: strangers of this people dressed in these tiers' outfits (crew_people(): a copy of the people with
	## only these tiers, for KChar.stranger), the lake's boatmen most
	"crew": {"people": "xanadu", "tiers": [["lake_boatman", 0.75], ["town", 0.25]]},
	## seats on the thwarts (bench_seats(), checked by tests/xa_fishing_boat_test.gd): XaLongtailFerry.sit_on(fig, seat)
	"bench_seats": [
		{"seat": Vector3(-0.4008, 0.59, -1.00), "yaw": 0.0000, "clip": "ual_sit"},
		{"seat": Vector3(0.4008, 0.59, -1.00), "yaw": 0.0000, "clip": "ual_sit_talk"},
		{"seat": Vector3(-0.3571, 0.59, 1.15), "yaw": 3.1416, "clip": "ual_sit"},
		{"seat": Vector3(0.3571, 0.59, 1.15), "yaw": 3.1416, "clip": "ual_sit_talk"},
	],
}


# ---------------------------------------------------------------------------------------------------------- the hull's lines
static func half_beam(z: float) -> float:
	if z >= Z_MID:
		var f := clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0)
		return BEAM * 0.5 * pow(maxf(1.0 - pow(f, 1.8), 0.0), 0.8)
	var a := clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0)
	return BEAM * 0.5 * (1.0 - 0.55 * pow(a, 2.2))


static func sheer(z: float) -> float:
	if z >= Z_MID:
		return 0.68 + 0.50 * pow(clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0), 2.2)
	return 0.68 + 0.22 * pow(clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0), 2.0)


static func keel(z: float) -> float:
	if z >= Z_MID:
		return -DRAFT + 0.45 * pow(clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0), 2.5)
	return -DRAFT + 0.20 * pow(clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0), 3.0)


## the outer skin at station z, girth t (0 the keel, 1 the sheer), side s (+1 starboard)
static func section(z: float, t: float, s: float) -> Vector3:
	var k := keel(z)
	var h := sheer(z)
	var x := half_beam(z) * pow(sin(t * PI * 0.5), 0.85)
	var y := k + (h - k) * (1.0 - cos(t * PI * 0.5))
	return Vector3(s * x, y, z)


static func outer_half_width(z: float, y: float) -> float:
	var k := keel(z)
	var h := sheer(z)
	var c := clampf(1.0 - (y - k) / maxf(h - k, 1e-4), 0.0, 1.0)
	var t := acos(c) * 2.0 / PI
	return half_beam(z) * pow(sin(t * PI * 0.5), 0.85)


static func deck_half_width(z: float, y: float) -> float:
	return maxf(outer_half_width(z, y) - TH, 0.0)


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
				var tj: float = TS[j]
				if n.dot(Vector3(s * sin(tj * PI * 0.5), -cos(tj * PI * 0.5), 0.0)) < 0.0:
					n = -n
				nrow.append(n)
			N.append(nrow)
		for i in NZ:
			for j in TS.size() - 1:
				var tm: float = (float(TS[j]) + float(TS[j + 1])) * 0.5
				var m := "bottom" if tm < 0.62 else ("fb_teal" if tm < 0.72 else ("fb_ochre" if tm < 0.80 else "fb_red"))
				F._quad(g, m, [P[i][j], P[i + 1][j], P[i + 1][j + 1], P[i][j + 1]], [N[i][j], N[i + 1][j], N[i + 1][j + 1], N[i][j + 1]])
				if j >= 3:   # the inside: the skin less the planking (its lower girth under the floor)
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
			wale.append((P[i][top] as Vector3) + (N[i][top] as Vector3) * 0.012 + Vector3(0.0, -0.025, 0.0))
		F._tube(g, "fb_wood", wale, 0.026, 6, true)
		var strake: Array = []
		for i in range(2, NZ - 1):
			strake.append(section(_z_at(i), 0.70, s) + (N[i][5] as Vector3) * 0.01)
		F._tube(g, "fb_red", strake, 0.014, 5, true)
		# the painted wheel on the bow
		var wz := 3.0
		var wy := 0.72
		F._wheel(g, "fb_ochre", Vector3(s * (outer_half_width(wz, wy) + 0.012), wy, wz), Vector3(s, 0, 0), 0.11)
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
	F._face(g, "fb_red", tr, Vector3(0.0, 0.3, ZS + 1.0))


static func _decks(g: Dictionary) -> void:
	var nseg := 30
	for k in nseg:
		var z0 := FLOOR_Z0 + (FLOOR_Z1 - FLOOR_Z0) * float(k) / float(nseg)
		var z1 := FLOOR_Z0 + (FLOOR_Z1 - FLOOR_Z0) * float(k + 1) / float(nseg)
		var w0 := deck_half_width(z0, DECK_Y)
		var w1 := deck_half_width(z1, DECK_Y)
		F._quad(g, "fb_floor", [Vector3(-w0, DECK_Y, z0), Vector3(w0, DECK_Y, z0), Vector3(w1, DECK_Y, z1), Vector3(-w1, DECK_Y, z1)],
			[Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	var ws := deck_half_width(FLOOR_Z0, DECK_Y)
	var wt := deck_half_width(ZS + TH, DECK_Y)
	F._quad(g, "fb_floor", [Vector3(-wt, DECK_Y, ZS + TH), Vector3(wt, DECK_Y, ZS + TH), Vector3(ws, DECK_Y, FLOOR_Z0), Vector3(-ws, DECK_Y, FLOOR_Z0)],
		[Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	# the foredeck, under the sheer from the bulkhead to the stem
	var nf := 10
	for k in nf:
		var za := FLOOR_Z1 + (ZB - 0.08 - FLOOR_Z1) * float(k) / float(nf)
		var zb := FLOOR_Z1 + (ZB - 0.08 - FLOOR_Z1) * float(k + 1) / float(nf)
		var ya := sheer(za) - 0.05
		var yb := sheer(zb) - 0.05
		var wa := deck_half_width(za, ya)
		var wb := deck_half_width(zb, yb)
		var nn := Vector3(0, yb - ya, zb - za).cross(Vector3(1, 0, 0)).normalized()
		if nn.y < 0.0:
			nn = -nn
		F._quad(g, "fb_wood", [Vector3(-wa, ya, za), Vector3(wa, ya, za), Vector3(wb, yb, zb), Vector3(-wb, yb, zb)], [nn, nn, nn, nn])
	var yf := sheer(FLOOR_Z1) - 0.05
	var wf := deck_half_width(FLOOR_Z1, yf)
	var wd := deck_half_width(FLOOR_Z1, DECK_Y)
	F._face(g, "fb_red", [Vector3(-wd, DECK_Y, FLOOR_Z1), Vector3(wd, DECK_Y, FLOOR_Z1), Vector3(wf, yf, FLOOR_Z1), Vector3(-wf, yf, FLOOR_Z1)],
		Vector3(0, 0.3, FLOOR_Z1 + 1.0))
	F._wheel(g, "fb_ochre", Vector3(0.0, (DECK_Y + yf) * 0.5, FLOOR_Z1 - 0.015), Vector3(0, 0, -1), 0.12)
	# the thwarts on their knees (the aft one on a pillar; the mast holds the forward one up)
	for th: Array in THWARTS:
		var z: float = th[0]
		var yt := DECK_Y + SEAT_Y
		var w := deck_half_width(z, yt)
		F._box(g, "fb_wood", Vector3(0.0, yt - 0.025, z), Vector3(2.0 * w, 0.05, THWART_D))
		for s: float in [-1.0, 1.0]:
			F._box(g, "fb_wood", Vector3(s * (deck_half_width(z, yt - 0.15) - 0.04), yt - 0.15, z), Vector3(0.06, 0.25, 0.18))
		if absf(z - MAST_Z) > 0.5:
			F._box(g, "fb_wood", Vector3(0.0, DECK_Y + (SEAT_Y - 0.05) * 0.5, z), Vector3(0.08, SEAT_Y - 0.05, 0.08))
	# the mast's step on the floor, the steering oar's pin and its post on the quarter
	F._box(g, "fb_wood", Vector3(0.0, DECK_Y + 0.05, MAST_Z), Vector3(0.24, 0.10, 0.30))
	var sp := steer_pin()
	F._box(g, "fb_wood", sp + Vector3(-0.02, -0.12, 0.0), Vector3(0.10, 0.22, 0.12))
	F._tube(g, "bronze", [sp + Vector3(0.0, -0.02, 0.0), sp + Vector3(0.0, 0.16, 0.0)], 0.022, 8, true)
	# the stern post, a little rise over the transom
	F._tube(g, "fb_wood", [Vector3(0.0, sheer(ZS) - 0.1, ZS + 0.06), Vector3(0.0, sheer(ZS) + 0.32, ZS - 0.02)], [0.06, 0.045], 8, true)
	F._ball(g, "fb_ochre", Vector3(0.0, sheer(ZS) + 0.36, ZS - 0.03), 0.06, 8, 5)


## the steering oar's pin on the starboard quarter (the pivot's origin)
static func steer_pin() -> Vector3:
	var y := sheer(STEER_Z)
	return Vector3(outer_half_width(STEER_Z, y) + 0.03, y + 0.04, STEER_Z)


# ---------------------------------------------------------------------------------------------------------- the rig
static func _rig(g: Dictionary) -> void:
	# the mast, its head block, a bronze collar where it passes the thwart, a stay to the starboard gunwale
	F._tube(g, "fb_mast", [Vector3(0.0, DECK_Y + 0.08, MAST_Z), Vector3(0.0, MAST_TOP, MAST_Z)], [MAST_R, MAST_R * 0.7], 10, true)
	F._box(g, "fb_wood", Vector3(0.0, MAST_TOP - 0.12, MAST_Z), Vector3(0.14, 0.24, 0.16))
	F._tube(g, "bronze", [Vector3(0.0, DECK_Y + SEAT_Y - 0.01, MAST_Z), Vector3(0.0, DECK_Y + SEAT_Y + 0.05, MAST_Z)], MAST_R + 0.015, 10, true)
	var zs := 0.75
	var ys := sheer(zs)
	F._tube(g, "fb_rope", [Vector3(0.0, MAST_TOP - 0.25, MAST_Z), Vector3(outer_half_width(zs, ys) - 0.02, ys + 0.02, zs)], 0.011, 5, true)
	# the stem post: wrapped in the ferry's cloths, an ochre knob on its head
	var foot := Vector3(0.0, sheer(ZB) - 0.12, ZB - 0.08)
	F._tube(g, "fb_wood", [foot, POST_TOP], [0.075, 0.06], 10, true)
	for k in 4:
		var f0 := 0.25 + 0.15 * float(k)
		F._tube(g, F.WRAPS[k], [foot.lerp(POST_TOP, f0), foot.lerp(POST_TOP, f0 + 0.1)], 0.083 - 0.003 * float(k), 10, true)
	F._ball(g, "fb_ochre", POST_TOP + Vector3(0.0, 0.05, 0.01), 0.075, 8, 5)
	# the prayer flags, from the masthead to the post, sagging; each flag hangs under the line
	var A := Vector3(0.0, MAST_TOP - 0.05, MAST_Z)
	var Bp := POST_TOP + Vector3(0.0, 0.02, -0.03)
	var line: Array = []
	for k in 25:
		var t := float(k) / 24.0
		line.append(A.lerp(Bp, t) + Vector3(0.0, -0.35 * 4.0 * t * (1.0 - t), 0.0))
	F._tube(g, "fb_rope", line, 0.006, 4, true)
	var nfl := 13
	for k in nfl:
		var t := (float(k) + 1.0) / (float(nfl) + 1.0)
		var p := A.lerp(Bp, t) + Vector3(0.0, -0.35 * 4.0 * t * (1.0 - t), 0.0)
		var d := (Bp - A).normalized()
		var hw := 0.075
		var h := 0.19
		var top_a := p - d * hw
		var top_b := p + d * hw
		F._quad(g, FLAGS[k % FLAGS.size()], [top_a, top_b, top_b + Vector3(0, -h, 0.01), top_a + Vector3(0, -h, 0.01)],
			[Vector3.RIGHT, Vector3.RIGHT, Vector3.RIGHT, Vector3.RIGHT])
	# the lamp boom: a bamboo pole from a socket on the foredeck out over the bow, lashed to the post
	var lf := LAMP_FOOT + Vector3(0.0, sheer(LAMP_FOOT.z) - 0.05, 0.0)
	F._tube(g, "fb_bamboo", [lf, LAMP_TIP], [0.035, 0.026], 8, true)
	F._box(g, "fb_wood", lf + Vector3(0.0, 0.04, 0.0), Vector3(0.12, 0.08, 0.12))
	for k in 3:
		var p := lf.lerp(LAMP_TIP, 0.25 + 0.3 * float(k))
		F._tube(g, "fb_rope", [p + Vector3(-0.04, 0.0, 0.0), p + Vector3(0.04, 0.0, 0.0)], 0.04, 6, true)


## the yard and sail, in the yard pivot's frame (its origin on the mast's axis at YARD_Y)
static func _yard(g: Dictionary) -> void:
	var o := Vector3(0.0, YARD_Y, MAST_Z)
	var T := TACK - o
	var P := PEAK - o
	var C := CLEW - o
	var d := (P - T).normalized()
	var a := T - d * 0.35
	var b := P + d * 0.15
	var yard: Array = []
	var rr: Array = []
	for k in 11:
		var f := float(k) / 10.0
		yard.append(a.lerp(b, f))
		rr.append(0.028 + 0.034 * clampf(1.0 - absf(f - 0.38) / 0.62, 0.0, 1.0))
	F._tube(g, "fb_mast", yard, rr, 8, true)
	# the sling: the halyard up to the masthead, the yard lashed where it hangs
	var sl := T.lerp(P, (TACK.z - MAST_Z) / (TACK.z - PEAK.z))   # where the yard passes the mast
	F._tube(g, "fb_rope", [sl + Vector3(0.0, 0.06, 0.0), Vector3(-0.05, MAST_TOP - 0.08 - YARD_Y, 0.0)], 0.012, 5, true)
	for k in 3:
		var p := sl + d * (0.06 * float(k) - 0.06)
		F._tube(g, "fb_rope", [p - d * 0.02, p + d * 0.02], 0.075, 8, true)
	# the sail: a grid on the triangle, full to port at its middle
	var n0 := (P - T).cross(C - T).normalized()
	if n0.x > 0.0:
		n0 = -n0
	var S = F._s(g, "fb_sail")
	var n := 12
	var idx := {}
	for i in n + 1:
		for j in n + 1 - i:
			var l2 := float(i) / float(n)
			var l3 := float(j) / float(n)
			var l1 := 1.0 - l2 - l3
			var p := T * l1 + P * l2 + C * l3 + Vector3(-BELLY * 27.0 * l1 * l2 * l3, 0.0, 0.0)
			idx[Vector2i(i, j)] = S.v.size()
			S.v.append(p)
			S.n.append(n0)
	for i in n:
		for j in n - i:
			F._tri(S, idx[Vector2i(i, j)], idx[Vector2i(i + 1, j)], idx[Vector2i(i, j + 1)], n0)
			if j < n - i - 1:
				F._tri(S, idx[Vector2i(i + 1, j)], idx[Vector2i(i + 1, j + 1)], idx[Vector2i(i, j + 1)], n0)
	# the bolt ropes along the foot and the leech, a sheet's tail from the clew, the painted wheel on both faces
	F._tube(g, "fb_rope", [T, C], 0.014, 5, true)
	F._tube(g, "fb_rope", [C, P], 0.014, 5, true)
	F._tube(g, "fb_rope", [C, C + Vector3(0.05, -0.4, 0.1), C + Vector3(0.12, -0.72, 0.2)], 0.011, 5, true)
	# (drawn flat on the triangle's plane, then each vertex carried out by the belly at its place, so it lies on the cloth)
	var mid := (T + P + C) / 3.0
	for side: float in [1.0, -1.0]:
		var t := {}
		F._wheel(t, "cl_maroon", mid + n0 * side * 0.014, n0 * side, 0.42)
		var S2 = t["cl_maroon"]
		for k in S2.v.size():
			var v: Vector3 = S2.v[k]
			var off := (v - T).dot(n0)
			var flat := v - n0 * off
			S2.v[k] = _sail_point(T, P, C, flat) + n0 * off
		_merge(g, t)


## a point on the sail's triangle plane carried out by the belly (BELLY at the middle, none on the edges)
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


## t's surfaces appended to g's
static func _merge(g: Dictionary, t: Dictionary) -> void:
	for m: String in t.keys():
		var S = t[m]
		var D = F._s(g, m)
		var base: int = D.v.size()
		D.v.append_array(S.v)
		D.n.append_array(S.n)
		for k in S.i.size():
			D.i.append(base + S.i[k])


## the steering oar in its pivot's frame (the pin at the origin): the tiller inboard and forward, the blade aft and down
const OAR_IN := Vector3(-0.30, 0.34, 0.95)
const OAR_OUT := Vector3(0.18, -1.30, -1.45)


static func _steering_oar(g: Dictionary) -> void:
	var off := Vector3(0.05, 0.0, 0.0)
	F._tube(g, "fb_wood", [OAR_IN + off, off, OAR_OUT + off], 0.035, 8, true)
	var d := (OAR_OUT - Vector3.ZERO).normalized()
	F._box(g, "fb_wood", OAR_OUT + off - d * 0.38, Vector3(0.04, 0.26, 0.78), Basis.looking_at(d, Vector3.UP))
	F._tube(g, "fb_wood", [OAR_IN + off + Vector3(-0.1, 0.0, 0.0), OAR_IN + off + Vector3(0.1, 0.0, 0.0)], 0.025, 6, true)
	F._tube(g, "fb_rope", [off + Vector3(0.0, -0.04, 0.0), off + Vector3(0.0, 0.06, 0.0)], 0.05, 8, true)


## the lamp in its pivot's frame (hung from the boom's tip): a cord, a bronze cage, a terracotta oil lamp
static func _lantern(g: Dictionary) -> void:
	F._tube(g, "fb_rope", [Vector3(0, 0.02, 0), Vector3(0, -0.22, 0)], 0.008, 4, true)
	F._tube(g, "bronze", [Vector3(0, -0.22, 0), Vector3(0, -0.25, 0)], 0.03, 8, true)
	var ring := func(y: float, r: float) -> void:
		var pts: Array = []
		for k in 13:
			var a := TAU * float(k) / 12.0
			pts.append(Vector3(cos(a) * r, y, sin(a) * r))
		F._tube(g, "bronze", pts, 0.007, 4, false)
	ring.call(-0.27, 0.075)
	ring.call(-0.52, 0.085)
	for k in 6:
		var a := TAU * float(k) / 6.0
		F._tube(g, "bronze", [Vector3(cos(a) * 0.04, -0.25, sin(a) * 0.04), Vector3(cos(a) * 0.075, -0.28, sin(a) * 0.075),
			Vector3(cos(a) * 0.085, -0.51, sin(a) * 0.085)], 0.005, 4, true)
	F._face(g, "bronze", _circle(-0.53, 0.088, 12), Vector3(0, 0, 0))
	F._tube(g, "fb_clay", [Vector3(0, -0.525, 0), Vector3(0, -0.49, 0), Vector3(0, -0.46, 0)], [0.05, 0.055, 0.03], 10, true)
	F._tube(g, "fb_clay", [Vector3(0.03, -0.47, 0), Vector3(0.075, -0.455, 0)], [0.016, 0.01], 6, true)


static func _circle(y: float, r: float, n: int) -> Array:
	var pts: Array = []
	for k in n:
		var a := TAU * float(k) / float(n)
		pts.append(Vector3(cos(a) * r, y, sin(a) * r))
	return pts


# ---------------------------------------------------------------------------------------------------------- the gear
## the awning: reed mats over four bamboo hoops spanning the gunwales over the aft thwart
static func awning_y(x: float, z: float) -> float:
	var w := deck_half_width(z, sheer(z)) - 0.02
	var y0 := sheer(z) - 0.02
	var f := clampf(absf(x) / w, 0.0, 1.0)
	return y0 + (DECK_Y + AWN_CROWN - y0) * sqrt(maxf(1.0 - f * f, 0.0))


static func _awning(g: Dictionary) -> void:
	var nx := 16
	var nzs := 6
	var grid: Array = []
	for i in nzs + 1:
		var z := AWN_Z0 + (AWN_Z1 - AWN_Z0) * float(i) / float(nzs)
		var w := deck_half_width(z, sheer(z)) - 0.02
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
	for i: int in [0, 2, 4, 6]:
		var row: Array = grid[i]
		var hoop: Array = []
		for p: Vector3 in row:
			hoop.append(p + Vector3(0.0, -0.025, 0.0))
		F._tube(g, "fb_bamboo", hoop, 0.022, 6, true)
	# a ridge pole under the crown
	F._tube(g, "fb_bamboo", [Vector3(0.0, DECK_Y + AWN_CROWN - 0.03, AWN_Z0 - 0.05), Vector3(0.0, DECK_Y + AWN_CROWN - 0.03, AWN_Z1 + 0.05)], 0.02, 6, true)


static func net_half_width(z: float) -> float:
	return deck_half_width(z, DECK_Y + 0.15) - 0.06


static func net_y(x: float, z: float) -> float:
	var zc := (NET_Z0 + NET_Z1) * 0.5
	var u := clampf((z - zc) / ((NET_Z1 - NET_Z0) * 0.5), -1.0, 1.0)
	var w := maxf(net_half_width(z), 0.05)
	var v := clampf(x / w, -1.0, 1.0)
	var h := 0.30 * pow(maxf(1.0 - u * u, 0.0), 0.55) * pow(maxf(1.0 - v * v, 0.0), 0.55)
	return DECK_Y + 0.005 + h * (1.0 + 0.18 * sin(z * 11.0 + 1.3) * sin(x * 9.0 + 0.4) + 0.08 * sin(z * 23.0) * cos(x * 19.0))


static func _net(g: Dictionary) -> void:
	var nzs := 16
	var nxs := 14
	var grid: Array = []
	for i in nzs + 1:
		var z := NET_Z0 + (NET_Z1 - NET_Z0) * float(i) / float(nzs)
		var w := net_half_width(z)
		var row: Array = []
		for j in nxs + 1:
			var x := -w + 2.0 * w * float(j) / float(nxs)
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
			F._quad(g, "fb_net", [a, b, c, e], [nn, nn, nn, nn])
	# the float line over the heap, its corks
	var line: Array = []
	for k in 15:
		var f := float(k) / 14.0
		var z := lerpf(NET_Z0 + 0.15, NET_Z1 - 0.15, f)
		var x := sin(f * TAU * 1.3 + 0.4) * net_half_width(z) * 0.55
		line.append(Vector3(x, net_y(x, z) + 0.02, z))
	F._tube(g, "fb_rope", line, 0.007, 4, true)
	for k in range(1, 14, 2):
		var p: Vector3 = line[k]
		var q: Vector3 = line[k + 1]
		var d := (q - p).normalized()
		F._tube(g, "fb_cork", [p + Vector3(0, 0.02, 0) - d * 0.045, p + Vector3(0, 0.02, 0) + d * 0.045], 0.032, 8, true)


## a fold of the net drying over the starboard gunwale (outside the hull: kept out of the gear's inside check)
static func _net_drape(g: Dictionary) -> void:
	var z0 := 1.75
	var z1 := 2.55
	var prof := func(z: float) -> Array:
		var y := sheer(z)
		var wi := deck_half_width(z, y)
		var wo := outer_half_width(z, y)
		var wl := outer_half_width(z, y - 0.32)
		return [Vector3(net_half_width(z) * 0.7, net_y(net_half_width(z) * 0.7, z) + 0.01, z), Vector3(wi - 0.04, y - 0.1, z),
			Vector3(wi, y + 0.03, z), Vector3(wo + 0.04, y + 0.02, z), Vector3(wo + 0.05, y - 0.15, z), Vector3(wl + 0.06, y - 0.34, z)]
	# the fold's surface D(u, v): u along the boat (z0 to z1), v from the heap over the gunwale down the side, the hanging part
	# sagging between where it catches; a mesh of cord over it on both diagonals (8 cm meshes), the hem's line with its corks
	var at := func(u: float, v: float) -> Vector3:
		var z := lerpf(z0, z1, u)
		var pr: Array = prof.call(z)
		var f := clampf(v, 0.0, 1.0) * float(pr.size() - 1)
		var q := mini(int(f), pr.size() - 2)
		var p: Vector3 = (pr[q] as Vector3).lerp(pr[q + 1], f - float(q))
		var hang := clampf((f - 3.0) / 2.0, 0.0, 1.0)
		return p + Vector3(0.0, hang * (0.04 * sin(u * 7.0 + 0.6) - 0.05 * sin(u * PI) - 0.03 * sin(u * 17.0)), 0.0)
	var k_uv := 0.8   # u per v along a 45-degree strand (the fold's 0.8 m along the boat, about 1 m across it)
	for fam: float in [-1.0, 1.0]:
		var a := -1.0
		while a < 2.0:
			var run: Array = []
			for j in 25:
				var v := float(j) / 24.0
				var u := a + fam * v * k_uv
				if u >= 0.0 and u <= 1.0:
					run.append(at.call(u, v))
				elif run.size() > 1:
					break
			if run.size() > 1:
				F._tube(g, "fb_netcord", run, 0.0045, 3, false)
			a += 0.1
	var hem: Array = []
	for k in 17:
		hem.append(at.call(float(k) / 16.0, 1.0))
	F._tube(g, "fb_netcord", hem, 0.008, 4, true)
	for k in range(1, 16, 3):
		var p: Vector3 = hem[k]
		F._tube(g, "fb_cork", [p + Vector3(0.0, 0.0, -0.045), p + Vector3(0.0, 0.0, 0.045)], 0.03, 8, true)


## an ellipsoid (a fish), radii rad along the basis's axes
static func _ellipsoid(g: Dictionary, m: String, c: Vector3, rad: Vector3, bs: Basis) -> void:
	var t := {}
	F._ball(t, m, Vector3.ZERO, 1.0, 8, 5)
	var S = t[m]
	var D = F._s(g, m)
	var base: int = D.v.size()
	for k in S.v.size():
		var v: Vector3 = S.v[k]
		var nv: Vector3 = S.n[k]
		D.v.append(c + bs * Vector3(v.x * rad.x, v.y * rad.y, v.z * rad.z))
		D.n.append((bs * Vector3(nv.x / rad.x, nv.y / rad.y, nv.z / rad.z)).normalized())
	for k in S.i.size():
		D.i.append(base + S.i[k])


static func _basket(g: Dictionary, c: Vector3, r: float, h: float, fish: int, seed: int) -> void:
	F._tube(g, "fb_wicker", [c, c + Vector3(0, h * 0.5, 0), c + Vector3(0, h, 0)], [r * 0.78, r * 0.98, r], 14, false)
	F._face(g, "fb_wicker", _circle(c.y + 0.005, r * 0.78, 14).map(func(p: Vector3) -> Vector3: return p + Vector3(c.x, 0, c.z)), c + Vector3(0, 1, 0))
	var rim: Array = _circle(c.y + h, r, 14).map(func(p: Vector3) -> Vector3: return p + Vector3(c.x, 0, c.z))
	rim.append(rim[0])
	F._tube(g, "fb_wicker", rim, 0.012, 5, false)
	for k in fish:
		var a := float(k) * 2.4 + float(seed)
		var p := c + Vector3(cos(a) * r * 0.45, h * (0.72 + 0.05 * float(k % 3)), sin(a) * r * 0.45)
		_ellipsoid(g, "fb_fish", p, Vector3(0.028, 0.045, 0.13), Basis(Vector3.UP, a + 0.8) * Basis(Vector3.FORWARD, 0.35 * sin(a)))


static func _gear(g: Dictionary) -> void:
	_net(g)
	_awning(g)
	# baskets of fish under the awning, aft of the thwart
	_basket(g, Vector3(-0.44, DECK_Y, -1.45), 0.16, 0.3, 5, 1)
	_basket(g, Vector3(0.44, DECK_Y, -1.42), 0.15, 0.28, 3, 4)
	_basket(g, Vector3(0.38, DECK_Y, -2.05), 0.14, 0.26, 0, 7)
	# the trap: a wicker cone lying along the port side by the helm, its mouth aft
	var tc := Vector3(-0.33, DECK_Y + 0.18, -2.35)
	F._tube(g, "fb_wicker", [tc + Vector3(0, 0, -0.4), tc + Vector3(0, 0, -0.1), tc + Vector3(0, -0.02, 0.25), tc + Vector3(0, -0.06, 0.42)],
		[0.15, 0.15, 0.09, 0.025], 12, false)
	for k in 3:
		var z := -0.36 + 0.24 * float(k)
		var r := 0.152 if k < 2 else 0.115
		var hoop: Array = []
		for j in 13:
			var a := TAU * float(j) / 12.0
			hoop.append(tc + Vector3(cos(a) * r, sin(a) * r - 0.01 * float(k), z))
		F._tube(g, "fb_bamboo", hoop, 0.008, 4, false)
	# the water jar by the helm
	var jc := Vector3(-0.32, DECK_Y, -3.0)
	F._tube(g, "fb_clay", [jc, jc + Vector3(0, 0.08, 0), jc + Vector3(0, 0.2, 0), jc + Vector3(0, 0.3, 0), jc + Vector3(0, 0.34, 0), jc + Vector3(0, 0.38, 0)],
		[0.07, 0.12, 0.14, 0.09, 0.05, 0.06], 14, true)
	# a coil of line on the foredeck
	var cc := Vector3(-0.12, sheer(3.35) - 0.05, 3.35)
	var coil: Array = []
	for k in 60:
		var a := TAU * float(k) / 15.0
		var r := 0.1 + 0.012 * float(k) / 15.0
		coil.append(cc + Vector3(cos(a) * r, 0.012 + 0.016 * float(k) / 15.0, sin(a) * r))
	F._tube(g, "fb_rope", coil, 0.011, 5, true)


# ---------------------------------------------------------------------------------------------------------- seats
## one seat each side of every thwart: in the thwart's half, inboard where the hull is narrow at the floor, and turned toward the
## middle where it is narrower still (the ferry's bench_seats rule); the mast thwart's sitters face aft, their feet clear of the net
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


## the crew's people for KChar.stranger: `people` (peoples.json's entry for SPEC["crew"]["people"]) with only the crew's tiers
static func crew_people(people: Dictionary) -> Dictionary:
	var p := people.duplicate(true)
	p["tiers"] = (SPEC["crew"] as Dictionary)["tiers"].duplicate(true)
	return p


# ---------------------------------------------------------------------------------------------------------- meshes and the craft
static func gather(part: String) -> Dictionary:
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
		"steering_oar":
			_steering_oar(g)
		"lantern":
			_lantern(g)
		"gear":
			_gear(g)
		"net_drape":
			_net_drape(g)
		"garland":
			return F.gather("garland_2")
	return g


const PARTS := ["hull", "rig", "yard", "steering_oar", "lantern", "gear", "net_drape", "garland"]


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


## the deck's colliders in the hull's frame: the floor, the side rails, the end walls, the thwarts, the mast and the net's
## heap. Boxes only (volumetric: godot/CLAUDE.md rule 3)
static func deck_shapes() -> Array:
	var out: Array = []
	var add := func(c: Vector3, sz: Vector3) -> void:
		var b := BoxShape3D.new()
		b.size = sz
		out.append({"shape": b, "transform": Transform3D(Basis.IDENTITY, c)})
	var step := 0.4
	var z := FLOOR_Z0
	while z < FLOOR_Z1 - 1e-4:
		var z1 := minf(z + step, FLOOR_Z1)
		var zc := (z + z1) * 0.5
		var yr := DECK_Y + 0.4
		var w := minf(deck_half_width(z, yr), deck_half_width(z1, yr))
		add.call(Vector3(0.0, DECK_Y - 0.1, zc), Vector3(2.0 * w, 0.2, z1 - z))
		for s: float in [-1.0, 1.0]:
			add.call(Vector3(s * (w + 0.05), DECK_Y + RAIL_H * 0.5, zc), Vector3(0.1, RAIL_H, z1 - z))
		z = z1
	var ws := deck_half_width(FLOOR_Z0, DECK_Y + 0.4)
	add.call(Vector3(0.0, DECK_Y + RAIL_H * 0.5, FLOOR_Z0 - 0.05), Vector3(2.0 * ws + 0.2, RAIL_H, 0.1))
	var wf := deck_half_width(FLOOR_Z1, DECK_Y + 0.4)
	add.call(Vector3(0.0, DECK_Y + RAIL_H * 0.5, FLOOR_Z1 + 0.05), Vector3(2.0 * wf + 0.2, RAIL_H, 0.1))
	for th: Array in THWARTS:
		var tz: float = th[0]
		var wb := deck_half_width(tz, DECK_Y + SEAT_Y)
		add.call(Vector3(0.0, DECK_Y + SEAT_Y * 0.5, tz), Vector3(2.0 * wb, SEAT_Y, THWART_D))
	add.call(Vector3(0.0, (DECK_Y + MAST_TOP) * 0.5, MAST_Z), Vector3(MAST_R * 2.0, MAST_TOP - DECK_Y, MAST_R * 2.0))
	var nw := net_half_width((NET_Z0 + NET_Z1) * 0.5)
	add.call(Vector3(0.0, DECK_Y + 0.12, (NET_Z0 + NET_Z1) * 0.5), Vector3(2.0 * nw, 0.24, NET_Z1 - NET_Z0 - 0.2))
	return out


static func build(_variant: String = "") -> Dictionary:
	var root := Node3D.new()
	root.name = "XaFishingBoat"
	_mi(root, "Hull", "hull")
	_mi(root, "Rig", "rig")
	_mi(root, "Gear", "gear")
	_mi(root, "NetDrape", "net_drape")
	_pivot(root, "Pivot_LateenYard", Vector3(0.0, YARD_Y, MAST_Z), "yard")
	_pivot(root, "Pivot_SteeringSweep", steer_pin(), "steering_oar")
	_pivot(root, "Pivot_Garland_0", POST_TOP + Vector3(0.0, -0.12, 0.08), "garland")
	_pivot(root, "Pivot_Lantern", LAMP_TIP + Vector3(0.0, -0.02, 0.0), "lantern")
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
