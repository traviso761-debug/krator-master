extends Node3D
## THE OIDONG ESCARPMENT'S STATION FEATURES IN THE OPEN WORLD (2026-12-09; the owner: "we may have lost the steep
## waterfall+cascade"). The Great Cataract, where Keb Riwā (xd.river.17) leaves Oidong's table for the plain below. The scale
## model's fall is 1,166 m (lip 1,318 m, cauldron 152 m); the drawn world's heights (version c, about Lake Erehwon) make it
## about 260 m (the owner, 2026-12-09: "let's see how 260 m looks"). The drawn bake left a 1.1 km slope there (the table at
## about -95 m, its foot near -780 m), too smooth to hold a fall, so the fall is cut into it:
##   THE SCARP     xa_region_ground add_scarp: the table's edge round the fall a cliff FALL_M high along its own contour (the
##                 lip's height), the slope below eased down to the plain, the cliff lowering into the slope 1.0-1.7 km out
##   THE CAULDRON  xa_region_ground add_step: from the lip line the ground held FALL_M under the lip (the face sheer), its plunge
##                 hollow deeper against the face, the walls near sheer (flank_k), the floor flat until the slope falls under it
##   THE FACE      the scarp's cliff laid as rock in front of the heightfield's (_scarp_face: flow-banded basalt in beds)
##   THE WATER     oidong/ov_cataract.gd, the station's own builder (curtain, plunge and mist), on the cut ground, and its pool
##                 a laguna at the cauldron's floor
## The drawn lip is the river's own: walked from its source, the first point where its ground (the lowest across its line) falls more
## than LIP_FALL in LIP_RUN.
## THE WALL (the owner, 2026-12-23: "bring that waterfall and valley edge/cliff west a bit so it runs side by side with
## strongbow"; "line it up"): the drawn lip stood 520 m back up a notch in the table, behind Strongbow's shoulder. The table is
## laid out to Strongbow's line first (THE LAND, xa_region_ground add_land), Keb Riwā led over it to a lip ADVANCE metres on, square
## to the wall, and the scarp cut in the new edge: one cliff from Strongbow past the fall to the south side's opening. The two
## ravines the land fills held Keb Riwā and Jeḍ Ḍrāi: below the fall Keb Riwā runs down the new slope to the mouth it had, and
## Jeḍ Ḍrāi rises at the cliff's foot and joins it half way to the lake.
## Placed before the rivers' beds are carved (xanadu_open.gd), so Keb Riwā's bed goes over the lip and down the face.

const OvCataract := preload("res://oidong/ov_cataract.gd")
const XaRG := preload("res://krator/eh_region_ground.gd")
const XaGround := preload("res://krator/xa_region_ground.gd")

const RIVER_ID := "xd.river.17"       # Keb Riwā
const RIVER_NAME := "Keb Riwā"
const FALL_M := 500.0                # the fall, lip to pool (the owner, 2026-12-09: "one fall to 500m"; the scale model 1,166 m)
const HALF := 110.0                  # half the cauldron's width at its floor
const FLANK_K := 0.05                # its walls' lean (metres out a metre down): none, the fall stands on the wall's own line
const ROUGH := 0.0                   # (the wall's bays are the land's own edge, _edge)
const POOL := 0.0                    # the step's own hollow: none (the pool is a bowl dug in the floor, POOL_*)
const POOL_RUN := 120.0
const POOL_C := 92.0                 # THE PLUNGE POOL: a bowl dug in the cauldron's floor (add_basin), its centre this far out (its rim and blend clear of the lip)
const POOL_R := 62.0                 # from the face, its radius, its depth; its water just under the floor round it (a laguna
const POOL_LEAD := 48.0              # the river leaving it starts this far back on its water, and fades in there (eh_region_ground _led_out)
const POOL_DEPTH := 6.0              # over the step's whole floor stood as a pale sheet 0.7 m over it, edged by its box)
const RUN := 700.0                   # the cut's length below the lip (the slope falls under the floor about 455 m out)
const REACH_LEN := 700.0             # THE BROAD REACH above the lip (the owner, 2026-12-09: "size of the river seems small in
const REACH_W := 44.0                # proportion to waterfall"): the drawn rivers are RIV_HALF 4 m a side, the curtain 70 m.
const REACH_DEPTH := 3.0             # Its last REACH_LEN metres widen from the river's own to REACH_W, dug REACH_DEPTH under
const REACH_STEP := 12.0             # the lip in a chain of basins, a still sheet at the lip's height clipped 2 m short of it
const REACH_TAPER := 280.0           # its head's narrowing. (REACH_LEN is to the drawn lip; the way on to the wall's line is added:
                                     # the table is flat to 0.3 m in 1,500 there, and a reach begun later backed up 808 m of river)
const TRIM := [6.0, -0.08, 1300.0, -1.0, 300.0, 0.58, 180.0]   # the south side cut back (krator/xa_region_ground.gd scarp_trim;
                                     # the owner, 2026-12-09: the fall seen from the south): on the wall's line past the fall, then
                                     # drawing back 0.08 m a metre to 1,300 m across: the south cliff opens toward Kirstabal's shore
const RIVER_2 := "xd.river.19"       # Jeḍ Ḍrāi, the ravine south of the drawn lip
const WALL_OUT := Vector2(-0.980276, 0.197632)   # out from Strongbow's face (xa_strongbow_mount.gd site() finds it; the test holds the two together)
const ADVANCE := 497.0               # the drawn lip to the wall's line, along WALL_OUT
# THE LAND, in the fall's frame (u south along the wall, w out from it, metres from the lip)
const LAND_U := Vector2(-700.0, 620.0)     # its grid
const LAND_W := Vector2(-700.0, 860.0)
const LAND_CELL := 10.0
const LAND_ENDS := Vector2(-610.0, 550.0)  # the new land's ends: Strongbow's south shoulder, the hill south of Jeḍ Ḍrāi's head
const LAND_BACK := -536.0            # it meets the drawn table behind this
const LAND_SHELF := 220.0            # the cauldron's floor runs level this far out, then falls to the ravine
const CHANNEL := 60.0                # level with the lip this far either side of the river
const SCARP_CELL := 10.0             # the scarp's flood grid
const SCARP_R0 := 1000.0             # the cliff's full height within SCARP_R0 of the lip, fading out by SCARP_R1
const SCARP_R1 := 1700.0
const SCARP_SEED := 900.0            # the plain: the flood's seeds, this far out from the lip down the fall's way
const SCARP_FOOT := 1100.0           # the plain's level under the scarp (no lake found): the ground this far out
const SCARP_A1 := 2200.0             # the plain eased toward the shore out to here from the lip (the Lower Xanadu Lake ~1.7 km)
const SCARP_SHORE := 2.5             # the eased plain's foot this far over the lake: an apron, not a 56 m bank (the first 500 m probe)
const FACE_SET := "rock.basalt.flowbanded"   # the table's lava beds (the station's strata: "the rift's flows")
const FACE_TILE := 6.0               # metres a repeat of the set, world-triplanar
const FACE_TINT := Color(0.70, 0.64, 0.60)
const FACE_SPUR := 34.0              # the spurs' reach out at the foot of their widening (metres), FACE_SPUR_L their spacing scale
const FACE_SPUR_L := 150.0
const FACE_LIP_OUT := 5.0            # all of it stands this far out over the drawn ground's own cliff (its far, coarse draws show through
                                     # a nearer one), 3 m behind the curtain
const FACE_BATTER := 40.0            # the face's foot this far out from its rim (at full height), in steps of a flow
const FACE_LEAN := 26.0              # and at least so far out at its foot, most of it soon under the rim (behind the water as the root of the depth, as the water goes): behind the curtain, in its slot
                                     # and under the rim it stood 3 to 10 m off the ground's cliff, and the ground's far draws came through it, pale
const FACE_TALL := Vector2(60.0, 240.0)  # past SCARP_R0 the face keeps its depth by the drop itself (none under the first, all from the second): it
const FACE_TALL_OUT := 45.0          # thinned with the plain's easing to FACE_LIP_OUT on a wall still 500 m tall, and the far ground's coarse cells stood out of it, a pale strip
const FACE_CAP := [44.0, 28.0, 14.0, 6.0]     # the cap's rows, so far back from the rim, just under the ground: seen where a far, coarse cell falls away before the rim
const FACE_FLOW := 22.0              # a lava flow's height: near sheer, then a ledge (the trap profile)
const FACE_RELIEF := 10.0            # its bays and buttresses
const FACE_COL := 3.2                # the flows' columns: their width, and how far one stands proud of the next
const FACE_COL_A := 1.6
const FACE_SPLIT := 3                # columns of vertices across a strip of the scarp's line (the flood's 10 m grid)
const FACE_ROW := 3.0                # metres a row down the face
const FACE_GAP := Vector2(22.0, 34.0)    # behind the curtain it is a flat slab, begun FACE_UNDER below the lip, so the water leaves over it;
const FACE_SIDE := Vector2(0.25, 120.0)  # past its sides it comes out to a quarter of its depth, and to all of it this far across
const FACE_UNDER := 3.5
const FACE_CHEEK := 8.0              # the water leaves through a slot: the rock at its sides stands this much farther out (its batter is
                                     # shallow there, and the ground's far draws showed through it)
const FACE_BED := 11.0               # a bed of the face's strata (the Oidong station's strata_m)
const LIP_RUN := 600.0               # the scarp: the river's ground falls LIP_FALL within LIP_RUN (a rapid on the table falls
const LIP_FALL := 250.0              # 60 m in 200 m where the line runs along a bank, 590 m short of the scarp)
const ACROSS := 40.0                 # the river's ground: the lowest within ACROSS metres either side of its line

var region: RefCounted = null
var records: Array = []              # [G data]: {id, kind, at: [x, y, z] (scene frame), ...}
var placed := {}
var notes: Array = []
var lip_dir: Variant = null           # the drawn river's way down the scarp (scene frame, unit; Strongbow's mount reads it)
var fall := {}                        # the Great Cataract as it stands: {lip: Vector2, lip_h, dir}, and the drawn lip, "from"
var land: Dictionary = {}             # the table brought out to Strongbow's line (region lands), {} where it was not
## called after the scarp's ground and the cauldron are in, before the face is laid: a place cut into the scarp (Strongbow's bay,
## xanadu/xa_strongbow_mount.gd) is set there and registers its footprint in face_keep_out, where no face is laid
var before_face := Callable()
var face_keep_out: Array = []          # region shape records (xa_region_ground add_shape): {c, ax, az, x0, x1, z0, z1}
var _repo := ""


func report() -> Dictionary:
	return {"records": records, "placed": placed, "notes": notes}


func _h(p: Vector2) -> float:
	return float(region.call("height_at", p.x, p.y))


## the river's ground at a point: the lowest across its line (its drawn line may run along a bank)
func _hr(p: Vector2, side: Vector2) -> float:
	var lo := INF
	for k in range(-4, 5):
		lo = minf(lo, _h(p + side * (float(k) * ACROSS / 4.0)))
	return lo


func _river() -> Array:
	return _stream(RIVER_ID).get("pts", [])


func _stream(id: String) -> Dictionary:
	for S: Dictionary in region.get("region_streams"):
		if str(S["id"]) == id:
			return S
	return {}


## the wall's edge at u: how far out it stands (none at the fall; back to the drawn cliff's line at Strongbow's shoulder)
static func _edge(u: float) -> float:
	var n := 16.0 * (XaRG.vnoise(u / 110.0, 4.7, 941) - 0.5) + 8.0 * (XaRG.vnoise(u / 31.0, 9.2, 942) - 0.5)
	return n * smoothstep(60.0, 200.0, absf(u)) - 34.0 * (1.0 - smoothstep(-610.0, -450.0, u))


## the ground wanted at (u, w) on the table brought out, h the drawn height, lip_h the lip's: the table's top rising a little from
## the river, its edge dropped just under the lip's height (the scarp's cliff is cut there), a shelf that the scarp makes the
## cauldron's floor, then down to the drawn slope. Never under the drawn ground, but for the river's way through it
static func land_h(u: float, w: float, h: float, lip_h: float) -> float:
	var c := absf(u)
	var over := w - _edge(u)
	var f := lip_h
	if over <= 0.0:
		f += clampf(0.045 * (c - CHANNEL), 0.0, 22.0) + clampf(0.2 * (u - 190.0), 0.0, 70.0) - maxf(LAND_BACK - w, 0.0) * 0.03
		f += smoothstep(CHANNEL, 200.0, c) * (5.0 * XaRG.vnoise(u / 140.0, w / 140.0, 943) + 2.0 * XaRG.vnoise(u / 37.0, w / 37.0, 944))
	else:
		var shelf := LAND_SHELF * (1.0 - smoothstep(180.0, 380.0, c))
		f -= 0.85 * minf(over, 8.0) + 0.02 * clampf(over - 8.0, 0.0, shelf) + 0.85 * maxf(over - 8.0 - shelf, 0.0)
	f -= maxf(LAND_ENDS.x + 0.5 * maxf(w, 0.0) - u, 0.0) * 1.6 + maxf(u - LAND_ENDS.y, 0.0) * 1.6
	var t := maxf(h, f)
	if over <= 0.0:
		var cap := lip_h + 0.12 * maxf(c - CHANNEL, 0.0)
		if t > cap:
			t = lerpf(t, cap, smoothstep(LAND_BACK - 80.0, LAND_BACK + 40.0, w) * (1.0 - smoothstep(150.0, 260.0, c)))
	return t


## a point of the fall's frame in the scene's
static func _at_wall(lip: Vector2, u: float, w: float) -> Vector2:
	return lip + Vector2(WALL_OUT.y, -WALL_OUT.x) * u + WALL_OUT * w


## THE LAND laid (region add_land): the table brought out to the wall's line about the new lip
func _bring_out(lip: Vector2, lip_h: float) -> void:
	var L: Dictionary = _cached.get("land", {})
	if L.is_empty():
		var nx := int(round((LAND_U.y - LAND_U.x) / LAND_CELL)) + 1
		var nz := int(round((LAND_W.y - LAND_W.x) / LAND_CELL)) + 1
		var H := PackedFloat32Array()
		var on := PackedFloat32Array()
		H.resize(nx * nz)
		on.resize(nx * nz)
		var most := 0.0
		for j in nz:
			for i in nx:
				var u := LAND_U.x + float(i) * LAND_CELL
				var w := LAND_W.x + float(j) * LAND_CELL
				var h := _h(_at_wall(lip, u, w))
				var t := land_h(u, w, h, lip_h)
				H[j * nx + i] = t
				most = maxf(most, t - h)
				if absf(t - h) > 0.01 and i > 0 and j > 0 and i < nx - 1 and j < nz - 1:
					on[j * nx + i] = 1.0
		# a node beside a changed one carries its own drawn height at full weight, so the change eases to it and no farther
		var W := on.duplicate()
		for j in range(1, nz - 1):
			for i in range(1, nx - 1):
				if on[j * nx + i] > 0.0:
					for q: int in [-nx - 1, -nx, -nx + 1, -1, 1, nx - 1, nx, nx + 1]:
						W[j * nx + i + q] = 1.0
		L = {"c": lip, "ax": Vector2(WALL_OUT.y, -WALL_OUT.x), "az": WALL_OUT, "gx0": LAND_U.x, "gz0": LAND_W.x, "cell": LAND_CELL,
			"nx": nx, "nz": nz, "H": H, "W": W, "id": "oidong.wall", "most": most}
	land = region.call("add_land", L)


## the two rivers led over the new ground: Keb Riwā from a bend above the drawn lip straight on over the new one, then down the land's
## even slope to its own mouth; Jeḍ Ḍrāi from the cliff's foot south of the pool to meet it 650 m out from the wall.
## (A bed is dug under its banks, so on a steep hillside, or where the two meet on a slope, they undercut themselves and each
## other: down Jeḍ Ḍrāi's drawn ravine Keb Riwā cut 17 m, and 25 m where they met. The routes were chosen for
## the shallowest cuts, 9 m at most. And Jeḍ Ḍrāi keeps off the walled city's ground: a town's cut is laid after the beds, up to
## 3 m under the world's there, and a bed led on beside Keb Riwā to the shore stood proud of it for 450 m.) False (nothing changed) where either line is not as drawn
func _lead_rivers(lip0: Vector2, lip: Vector2) -> bool:
	var A := _stream(RIVER_ID)
	var B := _stream(RIVER_2)
	if A.is_empty() or B.is_empty():
		return false
	var pa: Array = A["pts"]
	var pb: Array = B["pts"]
	var at := func(P: Array, i: int) -> Vector2: return Vector2(float(P[i][0]), float(P[i][1]))
	var i0 := 0
	var best := INF
	for i in pa.size():
		var dl: float = (at.call(pa, i) as Vector2).distance_to(lip0)
		if dl < best:
			best = dl
			i0 = i
	while i0 > 0 and (at.call(pa, i0) as Vector2).distance_to(lip0) < 360.0:
		i0 -= 1
	var idx_d: Variant = region.get("idx") if region != null else null
	var wk := 20.0
	if idx_d is Dictionary and (idx_d as Dictionary).get("world") is Dictionary:
		wk = float(((idx_d as Dictionary)["world"] as Dictionary).get("k", 20.0))
	var mouth_tol := 60.0 * maxf(1.0, 20.0 / maxf(wk, 1.0))
	for Q: Array in [pa, pb]:
		if (at.call(Q, Q.size() - 1) as Vector2).distance_to(_at_wall(lip, -542.0, 1152.0)) > mouth_tol:
			return false
	if i0 < 1:
		return false
	var mid: Array = [at.call(pa, i0)]
	for q: Vector2 in [Vector2(68, -716), Vector2(30, -496), Vector2(2, -236), Vector2(0, -96), Vector2(0, 0), Vector2(0, 194), Vector2(-30, 330),
			Vector2(-90, 520), Vector2(-130, 680), Vector2(-190, 810), Vector2(-290, 920), Vector2(-400, 985), Vector2(-505, 1040)]:
		mid.append(_at_wall(lip, q.x, q.y))
	mid.append(at.call(pa, pa.size() - 1))
	A["pts"] = pa.slice(0, i0) + _curve(mid)
	var head: Array = []
	for q: Vector2 in [Vector2(490, 134), Vector2(440, 280), Vector2(383, 362), Vector2(290, 438), Vector2(182, 503), Vector2(60, 560)]:
		head.append(_at_wall(lip, q.x, q.y))
	for i in range((A["pts"] as Array).size() - 1, 0, -1):
		if ((at.call(A["pts"], i) as Vector2) - lip).dot(WALL_OUT) < 650.0:
			head.append(at.call(A["pts"], i))
			break
	B["pts"] = _curve(head)
	for S: Dictionary in [A, B]:
		var bx := Rect2(at.call(S["pts"], 0), Vector2.ZERO)
		for i in (S["pts"] as Array).size():
			bx = bx.expand(at.call(S["pts"], i))
		S["box"] = [bx.position.x, bx.position.y, bx.end.x, bx.end.y]
	return true


## a line through the points, a knot every 12 m (Catmull-Rom), as the streams' [x, z] pairs
static func _curve(P: Array) -> Array:
	var out: Array = [[P[0].x, P[0].y]]
	for i in range(P.size() - 1):
		var a: Vector2 = P[maxi(i - 1, 0)]
		var b: Vector2 = P[i]
		var c: Vector2 = P[i + 1]
		var e: Vector2 = P[mini(i + 2, P.size() - 1)]
		var n := maxi(int(b.distance_to(c) / 12.0), 1)
		for k in range(1, n + 1):
			var q := b.cubic_interpolate(c, a, e, float(k) / float(n))
			out.append([q.x, q.y])
	return out


## THE BUILD CACHE (krator/kbuild_cache.gd; 2026-12-17): the scarp's flood (its field S) and its face's mesh are functions of
## the ground as place() finds it (its state hashed: every carve laid so far), the towns' table and the scripts, so both are kept
## on disk under that key and read back (6-7 s of Xanadu's load). KRATOR_XA_CACHE=0 off (headless: off unless =1)
const KBuildCache := preload("res://krator/kbuild_cache.gd")
const CATARACT_BUILD_R := 5500.0
var _ck := ""
var _cached := {}
var cache_hit := false
var defer := false
var _deferred_cataract: Dictionary = {}
var _save_meta: Dictionary = {}


func place(p_region: RefCounted) -> void:
	region = p_region
	_repo = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var t0 := Time.get_ticks_msec()
	if KBuildCache.enabled():
		var scripts := {"res://xanadu/xa_oidong_sites.gd": true}
		_ck = KBuildCache.key(["xa_oidong_sites", KBuildCache.state_hash(region, region.call("_cache_skip"), region.call("_cache_skip_prefix"), 3, null, scripts),
			KBuildCache.dir_stat("res://data/xanadu-sphere"), KBuildCache.args()], scripts.keys())
		var r := KBuildCache.load_entry("xa_oidong_sites", _ck)
		if r != null and r.has_meta("d"):
			_cached = r.get_meta("d")
			cache_hit = true
	var P := _river()
	if P.size() < 10:
		notes.append("no %s in the drawn rivers" % RIVER_ID)
		return
	# the lip: walking down the river, the first point whose ground falls LIP_FALL within LIP_RUN
	var lip := Vector2.INF
	var nxt := Vector2.INF
	var lip_h := 0.0
	if _cached.get("from") is Vector2 and _cached.get("nxt") is Vector2 and _cached.has("lip_h"):
		lip = _cached["from"] as Vector2
		nxt = _cached["nxt"] as Vector2
		lip_h = float(_cached["lip_h"])
	else:
		for i in range(P.size() - 1):
			var a := Vector2(float(P[i][0]), float(P[i][1]))
			var t := (Vector2(float(P[i + 1][0]), float(P[i + 1][1])) - a).normalized()
			var ha := _hr(a, Vector2(-t.y, t.x))
			var run := 0.0
			for j in range(i + 1, P.size()):
				var b := Vector2(float(P[j][0]), float(P[j][1]))
				run += b.distance_to(Vector2(float(P[j - 1][0]), float(P[j - 1][1])))
				if run > LIP_RUN:
					break
				if ha - _hr(b, Vector2(-t.y, t.x)) > LIP_FALL:
					lip = a
					# the fall's way: the river's own over its next 60 m (the far point's line bends)
					var k := i + 1
					while k < P.size() - 1 and Vector2(float(P[k][0]), float(P[k][1])).distance_to(a) < 60.0:
						k += 1
					nxt = Vector2(float(P[k][0]), float(P[k][1]))
					break
			if lip != Vector2.INF:
				break
		if lip == Vector2.INF:
			notes.append("%s: no lip found (its ground falls nowhere %d m in %d m)" % [RIVER_ID, LIP_FALL, LIP_RUN])
			return
		lip_h = _hr(lip, Vector2(-(nxt - lip).normalized().y, (nxt - lip).normalized().x))
	var start_nxt := nxt
	var dir := (nxt - lip).normalized()
	lip_dir = dir
	# the table and the river brought out to Strongbow's line
	var from := lip
	if _lead_rivers(from, from + WALL_OUT * ADVANCE):
		lip = from + WALL_OUT * ADVANCE
		_bring_out(lip, lip_h)
		dir = WALL_OUT
		P = _river()
	else:
		notes.append("%s or %s is not as drawn: the fall stays at its drawn lip" % [RIVER_ID, RIVER_2])
	fall = {"lip": lip, "lip_h": lip_h, "dir": dir, "from": from}
	# the scarp first (the table's edge a cliff), then the cauldron cut into it
	var SC := _scarp(from, lip_h, lip_dir, lip, dir)
	region.call("add_scarp", SC)
	region.call("add_step", lip, lip_h, dir, HALF, FALL_M, POOL, POOL_RUN, RUN, FLANK_K, ROUGH)
	var pc := lip + dir * POOL_C
	var floor_h := INF
	if _cached.has("floor_h"):
		floor_h = float(_cached["floor_h"])
	else:
		for k in 12:
			var ang := TAU * float(k) / 12.0
			floor_h = minf(floor_h, _h(pc + Vector2(cos(ang), sin(ang)) * (POOL_R + 6.0)))
	_save_meta = {"from": from, "nxt": start_nxt, "lip_h": lip_h, "floor_h": floor_h}
	region.call("add_basin", pc, POOL_R, floor_h - 0.8, POOL_DEPTH, 24.0)
	_reach(P, lip, lip_h, dir)
	var lvl := floor_h - 1.1
	var rr := POOL_R + 8.0
	var bx := [pc.x - rr, pc.y - rr, pc.x + rr, pc.y + rr]
	# in the lakes' own colour, cut straight across its outlet (its box's corner lay down the river), the river begun on its water
	region.call("add_laguna", "xa.oidong.cataract.pool", lvl, bx, [pc, dir, POOL_R + 3.0])
	var lakes: Array = region.get("region_lakes")
	(lakes[lakes.size() - 1] as Dictionary)["lead_out"] = POOL_LEAD
	var out := FALL_M * 0.16
	var foot := lip + dir * out
	var R := {"id": "oidong.great_cataract", "kind": "cataract", "at": [lip.x, lip_h, lip.y], "lip": [lip.x, lip_h + 0.4, lip.y],
		"foot": [foot.x, lvl, foot.y], "dir": [dir.x, dir.y], "drop": lip_h + 0.4 - lvl,
		"tags": {"biome": "oidong", "feature": "the Great Cataract", "river": RIVER_NAME}}
	records.append(R)
	records.append({"id": "oidong.cauldron", "kind": "plunge_pool", "at": [foot.x, lvl, foot.y], "laguna": [lvl, bx],
		"tags": {"biome": "oidong", "feature": "the Great Cataract's cauldron"}})
	if defer:
		_deferred_cataract = {"R": R, "at": Vector2(lip.x, lip.y)}
	else:
		_build_cataract(R)
	if before_face.is_valid():
		before_face.call()
	if _scarp_face(SC) > 0:
		placed["scarp_face"] = 1
	print("xa_oidong_sites: the Great Cataract at %.0f, %.0f: lip %.1f, pool %.1f (%d m) in %d ms" % [lip.x, lip.y, lip_h, lvl,
		int(FALL_M), Time.get_ticks_msec() - t0])


func _build_cataract(R: Dictionary) -> void:
	var c := OvCataract.new()
	c.name = "GreatCataract"
	add_child(c)
	c.build({"lip": R["lip"], "foot": R["foot"], "dir": R["dir"], "lip_w": REACH_W, "foot_w": REACH_W * 1.6, "pool_r": POOL_R, "mist_k": 0.6})
	placed["cataract"] = 1
	if _dress(c, R) != null:
		placed["fall_dress"] = 1


func update_deferred(p_scene: Vector3) -> int:
	if _deferred_cataract.is_empty():
		return 0
	var at_xz: Vector2 = _deferred_cataract["at"]
	if Vector2(p_scene.x, p_scene.z).distance_to(at_xz) > CATARACT_BUILD_R:
		return 0
	var R: Dictionary = _deferred_cataract["R"]
	_deferred_cataract = {}
	var t0 := Time.get_ticks_msec()
	_build_cataract(R)
	print("[stations] oidong/great_cataract built in %d ms" % (Time.get_ticks_msec() - t0))
	return 1


## THE FALL'S DRESSING (the owner, 2026-12-23: "that waterfall pool needs to take the new water"): the boil, the foam apron, the
## mist, the spray and the rainbow at the foot, krator/water_fx/kfall_dress.gd (KFallDress), as Theodiga's cascade has them. It is
## fitted to a KWater's fall, which the station's own builder does not make, so the curtain is given as one here. Loaded by its
## path: without it, headless, or without its licensed pack the fall keeps the station's own mist. (The pool's sheet is a laguna,
## and takes the lakes' water with them: KWaterBake.clear_material)
const DRESS := "res://krator/water_fx/kfall_dress.gd"
const DRESS_FAR := 2600.0            # drawn this far off (the pack's own 1.5 drops, 760 m, is short of the shore's view)
const DRESS_BOW := 18.0              # the curtain bows out up to 28 m in its middle at the foot (ov_cataract _curtain): the mean


## the curtain as a KWater fall: its lip's two ends, the way it goes, its drop, and the speed that lands it where it is drawn
static func fall_water(R: Dictionary) -> KWater:
	var l: Array = R["lip"]
	var f: Array = R["foot"]
	var d := Vector2(float((R["dir"] as Array)[0]), float((R["dir"] as Array)[1]))
	var a := Vector2(-d.y, d.x) * REACH_W * 0.5
	var drop := float(l[1]) - float(f[1])
	var out := Vector2(float(f[0]) - float(l[0]), float(f[2]) - float(l[2])).length() + DRESS_BOW
	return KWater.from_record({"id": "oidong.great_cataract", "kind": "fall", "lip": [[float(l[0]) - a.x, float(l[2]) - a.y, float(l[1])], [float(l[0]) + a.x, float(l[2]) + a.y, float(l[1])]],
		"dir": [d.x, d.y], "drop": drop, "speed": out / sqrt(2.0 * drop / KWater.G), "spread": REACH_W * 0.3}, {"presets": {"fall": {"plunge": {"share": 0.0}}}})


func _dress(c: Node3D, R: Dictionary) -> Node3D:
	if not ResourceLoader.exists(DRESS):
		return null
	var d: Node3D = (load(DRESS) as GDScript).call("on", c, fall_water(R), {"cull": DRESS_FAR})
	if d != null:
		# (the station's cloud stood over the boil and drifted across Strongbow's town; its spray, sized for 1,200 m, hung about in puffs)
		for nm: String in ["CauldronMist", "CurtainSpray"]:
			if c.has_node(nm):
				c.get_node(nm).free()
	return d


## THE SCARP: the table's edge round the fall made a cliff (xa_region_ground add_scarp). The ground under the lip's height that
## the plain reaches, flooded over a SCARP_CELL grid from the plain (SCARP_SEED metres out from the lip, down the fall's way),
## so a hollow on the table is left whole; the grid's flooded cells grown one cell, the cliff's own line being the contour
## (scarp_h drops only ground under c0). The plain's level: the ground SCARP_FOOT metres out from the lip
func _reach(P: Array, lip: Vector2, lip_h: float, dir: Vector2) -> void:
	var k0 := 0
	var best := INF
	for i in P.size():
		var dd := Vector2(float(P[i][0]), float(P[i][1])).distance_to(lip)
		if dd < best:
			best = dd
			k0 = i
	var bx := [lip.x, lip.y, lip.x, lip.y]
	var run := 0.0
	var prev := lip
	var n := 0
	var k := k0
	var full := REACH_LEN + (lip.distance_to(fall["from"]) if fall.has("from") else 0.0)
	while k > 0 and run < full:
		var q := Vector2(float(P[k][0]), float(P[k][1]))
		var seg := q.distance_to(prev)
		var steps := maxi(1, int(ceil(seg / REACH_STEP)))
		for s_i in steps:
			var p := prev.lerp(q, float(s_i + 1) / float(steps))
			var at := run + seg * float(s_i + 1) / float(steps)
			if at > full:
				break
			# full width over most of the reach, narrowing to the river's own at its head
			var r := lerpf(6.0, REACH_W * 0.5, 1.0 - smoothstep(full - REACH_TAPER, full, at))
			if (p - lip).dot(dir) > -r:
				continue
			region.call("add_basin", p, r, lip_h - 0.2, REACH_DEPTH, 8.0)
			bx = [minf(bx[0], p.x - r), minf(bx[1], p.y - r), maxf(bx[2], p.x + r), maxf(bx[3], p.y + r)]
			n += 1
		run += seg
		prev = q
		k -= 1
	# the bowls stop a radius short of the lip; one along the lip's own line keeps the sheet's edge full width
	for u: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
		var e: Vector2 = lip - dir * (REACH_W * 0.5 + 1.0) + Vector2(-dir.y, dir.x) * u * REACH_W * 0.45
		region.call("add_basin", e, REACH_W * 0.26, lip_h - 0.2, REACH_DEPTH * 0.6, 6.0)
	region.call("add_laguna", "xa.oidong.cataract.reach", lip_h - 0.45, bx, [lip, dir, -2.0])
	records.append({"id": "oidong.cataract.reach", "kind": "river_reach", "at": [lip.x, lip_h - 0.45, lip.y], "len": full,
		"w": REACH_W, "tags": {"biome": "oidong", "feature": "Keb Riwā's broad reach above the Great Cataract"}})
	print("xa_oidong_sites: the broad reach: %d bowls over %.0f m, %.0f m wide" % [n, minf(run, full), REACH_W])


## the table behind the lip lies at c0 (the river's channel under it): the flood from the plain ran back up it and dropped the
## lip 100 m behind the fall (the first 500 m probe). The cliff's edge there is the cauldron's own (the step's face at the lip)
## (on the land brought out the river's way through it is level with the lip, over c0, and only its own width is kept: past it the
## wall's edge bends up to 12 m back of the lip's line, and kept from there the cliff had gaps 10 m wide)
func _behind_lip(p: Vector2, lip: Vector2, dir: Vector2) -> bool:
	var v := p - lip
	return v.dot(dir) < 2.0 and absf(v.dot(Vector2(-dir.y, dir.x))) < (HALF + FALL_M * FLANK_K + 40.0 if land.is_empty() else 45.0)


## (lip, dir: the drawn lip and its way, about which the scarp's reach, its plain and its fading ends lie; at, way: the fall's)
func _scarp(lip: Vector2, lip_h: float, dir: Vector2, at: Vector2, way: Vector2) -> Dictionary:
	if _cached.get("S") is Dictionary:
		return _cached["S"]
	var t0 := Time.get_ticks_msec()
	var cell := SCARP_CELL
	var half := maxf(SCARP_R1, SCARP_A1 + 350.0)
	var n := int(ceil(2.0 * half / cell))
	var o := lip - Vector2(half, half)
	var c0 := lip_h - 1.0
	var H := PackedFloat32Array()
	H.resize(n * n)
	for j in n:
		for i in n:
			H[j * n + i] = _h(o + Vector2((float(i) + 0.5) * cell, (float(j) + 0.5) * cell))
	var Tr := {"fall": at, "fall_dir": way, "trim": TRIM}
	for j0 in n:
		for i0 in n:
			var pt := o + Vector2((float(i0) + 0.5) * cell, (float(j0) + 0.5) * cell)
			if H[j0 * n + i0] >= c0 and not _behind_lip(pt, at, way) and XaGround.scarp_trim(Tr, pt):
				H[j0 * n + i0] = c0 - 0.5
	var wet := PackedByteArray()
	wet.resize(n * n)
	var stack := PackedInt32Array()
	for j in n:
		for i in n:
			var p := o + Vector2((float(i) + 0.5) * cell, (float(j) + 0.5) * cell)
			if (p - lip).dot(dir) > SCARP_SEED and H[j * n + i] < c0:
				wet[j * n + i] = 1
				stack.append(j * n + i)
	while stack.size() > 0:
		var k := stack[stack.size() - 1]
		stack.resize(stack.size() - 1)
		var ci := k % n
		var cj := k / n
		for dd: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var ni := ci + dd.x
			var nj := cj + dd.y
			if ni < 0 or nj < 0 or ni >= n or nj >= n:
				continue
			var kk := nj * n + ni
			if wet[kk] == 0 and H[kk] < c0 and not _behind_lip(o + Vector2((float(ni) + 0.5) * cell, (float(nj) + 0.5) * cell), at, way):
				wet[kk] = 1
				stack.append(kk)
	var mask := wet.duplicate()
	var cnt := 0
	for j2 in n:
		for i2 in n:
			if wet[j2 * n + i2] == 0:
				continue
			cnt += 1
			for dj in range(-1, 2):
				for di in range(-1, 2):
					var a := i2 + di
					var b := j2 + dj
					if a >= 0 and b >= 0 and a < n and b < n and not _behind_lip(o + Vector2((float(a) + 0.5) * cell, (float(b) + 0.5) * cell), at, way):
						mask[b * n + a] = 1
	var c1 := minf(_h(lip + dir * SCARP_FOOT), c0 - FALL_M - 120.0)
	var shore := lip + dir * (SCARP_A1 - 200.0)
	for L_v: Variant in (region.get("region_lakes") as Array):
		var L: Dictionary = L_v
		var bb: Array = L["box"]
		if shore.x >= float(bb[0]) and shore.x <= float(bb[2]) and shore.y >= float(bb[1]) and shore.y <= float(bb[3]) and float(L["level"]) < c0 - FALL_M:
			c1 = float(L["level"]) + SCARP_SHORE
			print("xa_oidong_sites: the scarp eases to %s at %.1f" % [str(L["id"]), c1])
			break
	var S := {"box": Rect2(o, Vector2(n * cell, n * cell)), "cell": cell, "nx": n, "nz": n, "mask": mask, "H": H, "c0": c0, "c1": c1,
		"drop": FALL_M, "ctr": lip, "dir": dir, "r0": SCARP_R0, "r1": SCARP_R1, "a1": SCARP_A1, "trim": TRIM, "fall": at, "fall_dir": way}
	print("xa_oidong_sites: the scarp: %d cells of %d m under %.0f flooded from the plain, the slope eased to %.0f, in %d ms" % [cnt,
		int(cell), c0, c1, Time.get_ticks_msec() - t0])
	return S


## THE SCARP'S FACE: a heightfield draws a 260 m cliff across one cell, as long thin triangles that shade in streaks (the first
## RTX shots, 2026-12-09: the scarp read as a poured wall). The face is laid as rock in front of it: along the scarp's line (the
## contour at c0 over the flood's grid, marching squares, the plain's side only), from the rim down into the slope below,
## battered FACE_BATTER metres out at its foot (a real face leans; the heightfield's own drop stays behind it), its rows wandering
## out up to FACE_RELIEF metres on the ground's value noise (bays and buttresses, none at the rim), its beds shaded per
## FACE_BED metres (the station's strata_m) in the vertex colour, the library's flow-banded basalt over it world-triplanar.
## The walker stands on the ground's collider; the face has none of its own
func _scarp_face(S: Dictionary) -> int:
	var t0 := Time.get_ticks_msec()
	var n: int = S["nx"]
	var cell: float = S["cell"]
	var o: Vector2 = (S["box"] as Rect2).position
	var H: PackedFloat32Array = S["H"]
	var wet: PackedByteArray = S["mask"]
	var c0: float = S["c0"]
	if _cached.get("face") is ArrayMesh:
		_add_face(_cached["face"])
		print("xa_oidong_sites: the scarp's face read from the build cache in %d ms" % (Time.get_ticks_msec() - t0))
		return int(_cached.get("segs", 1))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 0
	var corner := func(i: int, j: int) -> Vector2:
		return o + Vector2((float(i) + 0.5) * cell, (float(j) + 0.5) * cell)
	for j in range(n - 1):
		for i in range(n - 1):
			var k00 := j * n + i
			if wet[k00] == 0 and wet[k00 + 1] == 0 and wet[k00 + n] == 0 and wet[k00 + n + 1] == 0:
				continue
			# the cell's crossings, each edge's from its lower-index corner (so a shared edge gives the same point)
			var pts: Array = []
			for e: Array in [[i, j, i + 1, j], [i + 1, j, i + 1, j + 1], [i, j + 1, i + 1, j + 1], [i, j, i, j + 1]]:
				var fa := H[int(e[1]) * n + int(e[0])] - c0
				var fb := H[int(e[3]) * n + int(e[2])] - c0
				if (fa < 0.0) == (fb < 0.0):
					continue
				var tt := fa / (fa - fb)
				pts.append((corner.call(int(e[0]), int(e[1])) as Vector2).lerp(corner.call(int(e[2]), int(e[3])), tt))
			for q in range(0, pts.size() - 1, 2):
				if _face_strip(st, S, pts[q], pts[q + 1]):
					segs += 1
	if segs == 0:
		notes.append("the scarp: no face laid")
		return 0
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_add_face(mesh)
	print("xa_oidong_sites: the scarp's face: %d strips, %d vertices, in %d ms" % [segs, mesh.surface_get_array_len(0), Time.get_ticks_msec() - t0])
	if _ck != "":
		var rs := Resource.new()
		var d_out := {"S": S, "face": mesh, "segs": segs, "land": land}
		d_out.merge(_save_meta)
		rs.set_meta("d", d_out)
		KBuildCache.save_entry("xa_oidong_sites", _ck, rs)
	return segs


func _add_face(mesh: ArrayMesh) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "ScarpFace"
	mi.mesh = mesh
	mi.material_override = _face_mat()
	add_child(mi)


## the ground's downhill way on the flood's grid at p (the face's outward way: a field, so two strips meeting at a point agree)
func _down(S: Dictionary, p: Vector2) -> Vector2:
	var n: int = S["nx"]
	var cell: float = S["cell"]
	var o: Vector2 = (S["box"] as Rect2).position
	var H: PackedFloat32Array = S["H"]
	var i := clampi(int(round((p.x - o.x) / cell - 0.5)), 1, n - 2)
	var j := clampi(int(round((p.y - o.y) / cell - 0.5)), 1, n - 2)
	var g := Vector2(H[j * n + i + 1] - H[j * n + i - 1], H[(j + 1) * n + i] - H[(j - 1) * n + i])
	return (-g).normalized() if g.length() > 1e-4 else Vector2.ZERO


## how much of its depth the face has at p: all of it within SCARP_R0, past that by the scarp's fading or the drop there, the more
func _full(S: Dictionary, p: Vector2) -> float:
	var w := XaGround.scarp_w(S, p)
	if w >= 1.0:
		return w
	var od := _down(S, p)
	return maxf(w, smoothstep(FACE_TALL.x, FACE_TALL.y, _h(p - od * 6.0) - _h(p + od * FACE_TALL_OUT)))


func _fade(S: Dictionary, p: Vector2) -> float:
	var v := p - (S["fall"] as Vector2)
	var dd: Vector2 = S["fall_dir"]
	var c := absf(v.dot(Vector2(-dd.y, dd.x)))
	return _full(S, p) * (FACE_SIDE.x * smoothstep(FACE_GAP.x, FACE_GAP.y, c) + (1.0 - FACE_SIDE.x) * smoothstep(FACE_GAP.y, FACE_SIDE.y, c))


## one strip of the face between two points of the scarp's line, rows down to the ground below
func _face_strip(st: SurfaceTool, S: Dictionary, a: Vector2, b: Vector2) -> bool:
	var wa := _fade(S, a)
	var wb := _fade(S, b)
	if XaGround.scarp_w(S, a) <= 0.0 and XaGround.scarp_w(S, b) <= 0.0:
		return false
	var lip: Vector2 = S["fall"]
	var dd: Vector2 = S["fall_dir"]
	for K: Dictionary in face_keep_out:
		var km := (a + b) * 0.5 - (K["c"] as Vector2)
		var kx := km.dot(K["ax"])
		var kz := km.dot(K["az"])
		var mg := float(K.get("margin", 30.0))
		if kx > float(K["x0"]) - mg and kx < float(K["x1"]) + mg and kz > float(K["z0"]) - mg and kz < float(K["z1"]) + mg:
			return false
	var oa := _down(S, a)
	var ob := _down(S, b)
	if oa == Vector2.ZERO and ob == Vector2.ZERO:
		# a flat spot of the grid (the trim's floor): the side of the segment whose ground is lower
		var pn := Vector2(-(b - a).y, (b - a).x).normalized()
		var mm := (a + b) * 0.5
		oa = pn if _h(mm + pn * 20.0) < _h(mm - pn * 20.0) else -pn
		ob = oa
	elif oa == Vector2.ZERO:
		oa = ob
	elif ob == Vector2.ZERO:
		ob = oa
	# the front face toward the plain: Godot's front winds clockwise, ((v1 - v0) x (v2 - v0)) . N < 0
	var t := b - a
	if Vector3(t.y, 0.0, -t.x).dot(Vector3(oa.x + ob.x, 0.0, oa.y + ob.y)) > 0.0:
		var sw := a
		a = b
		b = sw
		var sx := oa
		oa = ob
		ob = sx
		var sy := wa
		wa = wb
		wb = sy
	var c0: float = S["c0"]
	var top := c0 + 0.6
	# FACE_SPLIT columns across the strip (the basalt's jointing wants ~3 m), each its own foot on the ground
	var cols: Array = []
	for k in range(FACE_SPLIT + 1):
		var u := float(k) / float(FACE_SPLIT)
		# (its ends exactly the points it shares with its neighbours: a lerp's rounding left pinholes down the seam)
		var p := a if k == 0 else (b if k == FACE_SPLIT else a.lerp(b, u))
		var od := oa if k == 0 else (ob if k == FACE_SPLIT else oa.lerp(ob, u).normalized())
		var w := wa if k == 0 else (wb if k == FACE_SPLIT else lerpf(wa, wb, u))
		# across the fall's line: 0 in the curtain's width, 1 past its sides
		var across := absf((p - lip).dot(Vector2(-dd.y, dd.x)))
		var past := smoothstep(FACE_GAP.x + 1.0, FACE_GAP.x + 5.0, across)
		var stand := lerpf(3.0, FACE_LIP_OUT + FACE_CHEEK * (1.0 - smoothstep(FACE_GAP.y, FACE_SIDE.y, across)), past)
		# its foot, the lowest of three points out: a shallow face's own reach fell short of the drop, on the table still, and it
		# ended a few metres down (a bare strip 10 m wide, 70 m north of the fall)
		var bot := INF
		var lean := FACE_LEAN * _full(S, p)
		for more: float in [0.0, 8.0, 16.0]:
			bot = minf(bot, _h(p + od * (stand + maxf(FACE_BATTER * w, lean) + more)))
		bot -= 4.0
		# the top on the table's own ground just inside the line (a trim cuts through hills: a cliff that tall, not c0's)
		var ct := maxf(top, maxf(_h(p - od * 6.0), maxf(_h(p - od * 12.0), _h(p - od * 20.0))) + 0.6) - FACE_UNDER * (1.0 - past)
		cols.append([p, od, w, minf(bot, ct - 1.0), ct, stand, past, lean])
	# its rows at whole FACE_ROWs of height, clamped to each column's own top and foot, so that two strips have the same points on
	# the column they share (each with its own count of rows, the ground showed through the cracks as pale specks)
	var r0 := -(1 << 30)
	var r1 := 1 << 30
	for C: Array in cols:
		r0 = maxi(r0, int(ceil(float(C[4]) / FACE_ROW)))
		r1 = mini(r1, int(floor(float(C[3]) / FACE_ROW)))
	var nr := r0 - r1
	var grid: Array = []
	for C2: Array in cols:
		var p: Vector2 = C2[0]
		var od: Vector2 = C2[1]
		var w: float = C2[2]
		var bot: float = C2[3]
		var ctop: float = C2[4]
		var stand: float = C2[5]
		var col: Array = []
		# a cap from the rim back onto the table (none behind the curtain: the water's own edge)
		for back: float in FACE_CAP:
			var in_p := p - od * back * float(C2[6])
			col.append([Vector3(in_p.x, minf(_h(in_p) - 0.3, ctop + 0.8) if back <= 6.0 else _h(in_p) - 0.5, in_p.y) if float(C2[6]) > 0.0 else Vector3(p.x + od.x * stand, ctop, p.y + od.y * stand), Color(0.8, 0.8, 0.8)])
		var s_out := FACE_BATTER * w * FACE_FLOW / maxf(ctop - bot, FACE_FLOW)
		for r in range(nr + 1):
			var y := clampf(float(r0 - r) * FACE_ROW, bot, ctop)
			var f := (ctop - y) / (ctop - bot)
			# THE TRAP PROFILE: each flow (FACE_FLOW) stands near sheer, then steps out at its foot onto the next one's top, the
			# ledges of uneven width; the steps' sum is the face's batter
			var tf := (ctop - y) / FACE_FLOW
			var fi := floorf(tf)
			var fr := tf - fi
			var ledge := smoothstep(0.80, 1.0, fr) * (0.45 + 1.1 * XaRG.vnoise(fi * 1.7 + p.x / 70.0, p.y / 70.0, 926))
			var stair := (fi + ledge) * s_out
			# the bays and buttresses (none at the rim), and the columns of each flow (FACE_COL across, each flow its own)
			# never behind the scarp's line (the drawn ground's own cliff stands there: a face pushed in let it show, pale specks
			# under the rim); the spurs (FACE_SPUR, ~150 m apart) widen down the face, gullies between them, read from the lake
			var rel := FACE_RELIEF * w * smoothstep(0.0, 0.06, f) * (XaRG.vnoise((p.x + p.y) / 41.0, y / 27.0, 921) + 0.5 * XaRG.vnoise((p.x - p.y) / 13.0, y / 9.0, 922))
			var spn := XaRG.vnoise((p.x - p.y) / FACE_SPUR_L, y / 300.0, 928)
			rel += FACE_SPUR * w * smoothstep(0.0, 0.25, f) * spn * spn
			var colj := FACE_COL_A * w * smoothstep(0.0, 0.06, f) * (XaRG.vnoise(p.x / FACE_COL, p.y / FACE_COL + fi * 13.0, 927) - 0.5)
			var q := p + od * (stand + maxf(stair + rel + colj, float(C2[7]) * pow(f, lerpf(0.5, 0.25, float(C2[6]))) + colj * 0.5))
			var bed := floorf((y - c0) / FACE_BED + 0.35 * XaRG.vnoise(p.x / 90.0, p.y / 90.0, 923))
			var sh := 0.74 + 0.38 * XaRG.vnoise(bed * 1.7, 3.3, 924)
			sh *= 0.86 + 0.24 * XaRG.vnoise(floorf(bed / 4.0) * 2.3, 8.1, 925)
			# a ledge's top catches the scree: lighter
			sh *= 1.0 + 0.22 * smoothstep(0.86, 1.0, fr)
			# each flow its own weathering (the hills' strata round the table: dark basalt, rust, ochre), the gullies darker
			var hue := XaRG.vnoise(fi * 3.1, 1.7, 929)
			var tint := Color(1.0, 1.0, 1.0).lerp(Color(1.35, 0.95, 0.75), smoothstep(0.55, 0.9, hue)).lerp(Color(1.25, 1.12, 0.85), smoothstep(0.35, 0.05, hue))
			sh *= lerpf(0.82, 1.08, spn)
			col.append([Vector3(q.x, y + (0.8 * float(C2[6]) if y >= ctop else 0.0), q.y), Color(sh * tint.r, sh * tint.g, sh * tint.b)])
		grid.append(col)
	for k2 in range(FACE_SPLIT):
		for r2 in range(nr + FACE_CAP.size()):
			var A0: Array = grid[k2][r2]
			var B0: Array = grid[k2 + 1][r2]
			var A1: Array = grid[k2][r2 + 1]
			var B1: Array = grid[k2 + 1][r2 + 1]
			if (A0[0] as Vector3).is_equal_approx(A1[0]) and (B0[0] as Vector3).is_equal_approx(B1[0]):
				continue
			for v: Array in [A0, B0, A1, B0, B1, A1]:
				st.set_color(v[1])
				st.add_vertex(v[0])
	return true


func _face_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.albedo_color = FACE_TINT
	var dir := _repo + "/core/materials/library/" + FACE_SET + "/"
	for e: Array in [["albedo.jpg", "albedo"], ["normal.jpg", "normal"], ["roughness.png", "data"]]:
		var path: String = dir + str(e[0])
		if not FileAccess.file_exists(path):
			notes.append("the scarp's face: no %s" % path)
			continue
		var tx := KratorCook.texture_file(path, str(e[1]))
		match str(e[1]):
			"albedo":
				m.albedo_texture = tx
			"normal":
				m.normal_enabled = true
				m.normal_texture = tx
			"data":
				m.roughness_texture = tx
				m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / FACE_TILE
	return m
