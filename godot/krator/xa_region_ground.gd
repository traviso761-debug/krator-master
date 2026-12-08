## THE XANADU SPHERE'S GROUND, STREAMED ROUND THE EYE, WITH A FLOATING ORIGIN (milestone X1; D10: the Eastern Highlands' ring
## lineage, openworld/xanadu-sphere/handoffs/01-TERRAIN-WORLD.md).
##
## krator/eh_region_ground.gd's rings, chunks, collision, lagunas and streams, fed by the Xanadu sphere's bake
## (openworld/xanadu-sphere/tools/bake_xanadu_ground.py: godot/data/xanadu-ground/, git-ignored), with Erehwon's station bake
## (godot/data/erehwon-vale/erehwon/) blended in round the city as the town's own ground. The scene's frame is Erehwon's seat
## (data_dir names the station, as ehighlands_open.gd names Guari's), so erewhon.gd's coordinates hold here.
##
## THE FLOATING ORIGIN (godot/krator/world_stream.gd's rule: rebase when the eye passes 4 km from it). The sphere is 1,160 x 886
## km, and float32 positions 300 km out step by 3 cm. So two frames:
##   - the SCENE frame (metres east and south of Erehwon's seat): the ground's chunks, its collision, its water and the towns
##     live in it, all under one anchor node placed at -origin;
##   - the LOCAL frame (the scene frame less `origin`): the walker, the camera and whatever the scene builds round them. Their
##     positions stay within REBASE of zero, so their float32 steps stay under a millimetre wherever they are on the sphere.
## `origin` is a whole number of metres (snapped to SNAP), so an anchor at -origin plus a chunk's corner (a multiple of its 256 m
## and larger) is exact in float32: the ground never shifts under the walker at a rebase.
## Calls in the local frame: local_h(), local_to_scene(), scene_to_local(). height_at() and the rest of es_ground's sampler
## stay in the scene frame (the towns' builders, the bake's records and the table use it).
extends "res://krator/eh_region_ground.gd"

const XA_IDX_DIR := "res://data/xanadu-ground/"
## THE DRAWN WORLD (X1-C: world_map's adopted 1:30 world with Abora's lens, no place held; openworld/xanadu-sphere/tools/
## bake_drawn_ground.py, git-ignored). The same format in drawn metres, Erehwon drawn where it is, so `off` and the scene's
## frame are the same; it carries no town's own bake (no town is held 1:1: each is rebuilt on the drawn ground) and gives each
## place's drawn point (idx "towns": id -> [x, z, ground]). use_drawn() before load_data()
const DRAWN_DIR := "res://data/xanadu-drawn/"
const STATION_DIR := "res://data/erehwon-vale/erehwon/"
const REBASE := 4000.0                # world_stream.gd's
const SNAP := 64.0

signal rebased(delta: Vector3)

var origin := Vector2.ZERO            # the local frame's zero in the scene frame (metres; a multiple of SNAP)
var anchor: Node3D = null             # the node holding the scene-frame content (the scene's), placed at -origin
var rebases := 0
var drawn := false                    # the drawn world's bake (use_drawn)


func _init() -> void:
	idx_dir = XA_IDX_DIR
	data_dir = STATION_DIR


func use_drawn() -> void:
	idx_dir = DRAWN_DIR
	drawn = true


## a place's drawn point in the sphere's frame (the drawn bake's table), or (INF, INF) when the bake has none
func drawn_point(id: String) -> Vector2:
	var tw: Variant = idx.get("towns")
	if not (tw is Dictionary) or not (tw as Dictionary).has(id):
		return Vector2(INF, INF)
	var v: Array = (tw as Dictionary)[id]
	return Vector2(float(v[0]), float(v[1]))


## the sphere's frame (the bake's, towns.json's) to the scene's: metres from px 960,1540 to metres from Erehwon's seat
func sphere_to_scene(x: float, z: float) -> Vector2:
	return Vector2(x - off.x, z - off.y)


func scene_to_sphere(x: float, z: float) -> Vector2:
	return Vector2(x + off.x, z + off.y)


func local_to_scene(p: Vector3) -> Vector3:
	return Vector3(p.x + origin.x, p.y, p.z + origin.y)


func scene_to_local(p: Vector3) -> Vector3:
	return Vector3(p.x - origin.x, p.y, p.z - origin.y)


## the ground under a local-frame point
func local_h(x: float, z: float) -> float:
	return height_at(x + origin.x, z + origin.y)


## move the local frame's zero to (a snapped) scene point; the anchor follows. Returns the delta every local-frame node must
## be moved by (the walker, the camera, the scene's local roots): new local = old local + delta
func rebase_to(scene_x: float, scene_z: float) -> Vector3:
	var was := origin
	origin = Vector2(roundf(scene_x / SNAP) * SNAP, roundf(scene_z / SNAP) * SNAP)
	if anchor != null:
		anchor.position = Vector3(-origin.x, 0.0, -origin.y)
	var delta := Vector3(was.x - origin.x, 0.0, was.y - origin.y)
	if delta != Vector3.ZERO:
		rebases += 1
		stats["rebases"] = rebases
		rebased.emit(delta)
	return delta


## the rebase rule: the eye (local frame) more than REBASE from zero on either axis brings the origin to it. Returns the delta
## (zero when nothing moved)
func maybe_rebase(local_eye: Vector3) -> Vector3:
	if absf(local_eye.x) > REBASE or absf(local_eye.z) > REBASE:
		return rebase_to(local_eye.x + origin.x, local_eye.z + origin.y)
	return Vector3.ZERO


## ABORA'S GULLIES (the owner, 2026-12-08: "the terrain when the camera is on Mt Abora to have gullies similar to the far
## shots ... when you are actually standing on it"). The drawn bake holds Abora as a smooth cone; the valley walls' gullies are
## in their bake. These cut them into the ground itself, so the walker, the grass and the plants follow them: three sets of
## gullies running down from the rim (about 48, 120 and 300 round the mountain: 190, 75 and 30 m apart at mid-flank, 15, 5 and
## 1.5 m deep), each a V on its line and meandering. They are read on a circle about the centre (its radius in noise cells the
## count round the mountain) drifting slowly outward (the gully's length), so nothing seams where the angle wraps. None in the
## crater; they deepen down the flank and fade out on the plain. A level too coarse to hold a set leaves it out (no aliasing)
var carve_c := Vector2(INF, INF)      # Abora's centre, scene frame (xanadu_open.gd sets it with the forest's thinning)
var carve_r := 0.0                    # its flank's reach, metres (0: no cut)
const GULLY_N: Array[float] = [24.0, 60.0, 150.0]       # noise cells round the mountain (two gully lines a cell)
const GULLY_LEN: Array[float] = [650.0, 240.0, 90.0]    # metres outward a cell
const GULLY_STEEP := 0.055                                # the deepest a gully cuts, as a share of the spacing (gentle walls: the sward stays on them)
const GULLY_D: Array[float] = [15.0, 5.0, 1.5]          # depth, metres (es_ground.gdshader gully() keeps these in step)


func set_carve(c: Vector2, r: float) -> void:
	carve_c = c
	carve_r = r
	if r > 0.0:
		_invalidate_box(c.x - r * 1.4, c.y - r * 1.4, c.x + r * 1.4, c.y + r * 1.4)


func _carve_box(x0: float, z0: float, x1: float, z1: float) -> bool:
	if trail_n > 0 and x1 > trail_box.position.x and x0 < trail_box.end.x and z1 > trail_box.position.y and z0 < trail_box.end.y:
		return true
	if carve_r <= 0.0:
		return false
	var rr := carve_r * 1.35
	return x1 > carve_c.x - rr and x0 < carve_c.x + rr and z1 > carve_c.y - rr and z0 < carve_c.y + rr


func _carve_h(x: float, z: float, h: float, lv: int) -> float:
	var cut := gully_cut(x - carve_c.x, z - carve_c.y, carve_r, LEVEL_CELLS[lv]) if carve_r > 0.0 else 0.0
	if trail_n > 0 and lv <= TRAIL_LV:
		var tn := trail_near(x, z)
		if tn.x < BENCH_OUT:
			# the trail's bench: level across its tread (cut into the slope above, built up below), the gullies eased out
			# where it crosses them, the slope's own ground again a few metres off
			return lerpf(tn.y, h - cut * smoothstep(4.0, 14.0, tn.x), smoothstep(BENCH_HALF, BENCH_OUT, tn.x))
	return h - cut


## ABORA'S TRAIL (the owner, 2026-12-08: "a single winding, scenic trail to the top"). One footpath from the shore on
## Erehwon's side to the rim's highest point, laid on the uncut ground at a walker's grade: across the slope where it is
## steeper than that, switching back at the ends of a leg (a sector of the mountain that turns from the start's side to the
## summit's as the path climbs, so it winds round as it rises), straight at the goal where the ground is gentle. Its line is in
## the scene frame; the ground keeps a bench along it (_carve_h) and xanadu_open hands it to the trails' tread and keep-outs
const TRAIL_GRADE := 0.13             # the path's climb, rise over run (the drawn slopes are about 3x real: a hill path's)
const TRAIL_STEP := 5.0
const TRAIL_LV := 2                   # the bench on the 4, 8 and 16 m levels; the far ones are too coarse to hold it
const BENCH_HALF := 2.2               # metres either side held level (the tread is 1.4)
const BENCH_OUT := 6.5                # the slope's own ground from here out
const TRAIL_BIN_M := 16.0
var trail_pts := PackedVector2Array() # the centreline, scene frame, every ~4 m
var trail_hc := PackedFloat32Array()  # the uncut ground under each point: the bench's level
var trail_n := 0
var trail_bins := {}                  # Vector2i (16 m) -> PackedInt32Array of segment indices within BENCH_OUT
var trail_box := Rect2()


## the route (scene frame, uncut ground: call before set_carve and set_trail): from the shore toward `toward` (the lake at
## water_y) to the rim's highest point. Returns [points, summit] or [] when there is no dry foot
func abora_trail(c: Vector2, toward: Vector2, water_y: float) -> Array:
	var hb := func(x: float, z: float) -> float: return level_h(x, z, 0)
	# the rim round the crater (its crest's distance and height every 2 degrees) and the summit, its highest point
	var rim_r := PackedFloat32Array()
	var rim_h := PackedFloat32Array()
	var ks := 0
	for k in range(180):
		var a := TAU * k / 180.0
		var br := 0.0
		var bh := -INF
		for rq in range(15, 90):
			var h: float = hb.call(c.x + cos(a) * rq * 10.0, c.y + sin(a) * rq * 10.0)
			if h > bh:
				bh = h
				br = rq * 10.0
		rim_r.append(br)
		rim_h.append(bh)
		if bh > rim_h[ks]:
			ks = k
	var phi_s := TAU * ks / 180.0
	var s := c + Vector2(cos(phi_s), sin(phi_s)) * rim_r[ks]
	var sh := rim_h[ks]
	var rim_at := func(phi: float) -> Vector2:
		var k := posmod(roundi(phi / TAU * 180.0), 180)
		return Vector2(rim_r[k], rim_h[k])
	# the foot: out from the centre toward `toward`, the last dry point before the lake
	var fa := (toward - c).angle()
	var foot := Vector2.INF
	for rq in range(60, 400):
		var p := c + Vector2(cos(fa), sin(fa)) * rq * 10.0
		if not lake_at(p.x, p.y).is_empty() or float(hb.call(p.x, p.y)) < water_y + 1.0:
			break
		foot = p
	if foot == Vector2.INF:
		return []
	foot = c + (foot - c) * ((foot - c).length() - 12.0) / (foot - c).length()
	var h0: float = hb.call(foot.x, foot.y)
	var P := PackedVector2Array([foot])
	var p := foot
	var d := (c - foot).normalized()
	var side := 1.0 if vnoise(1.0, 1.0, SEED + 72) > 0.5 else -1.0
	var leg := 0.0
	var walked := 0.0
	var on_crest := false
	for _k in range(6000):
		if p.distance_to(s) < 8.0:
			break
		var phi := (p - c).angle()
		var ra: Vector2 = rim_at.call(phi)
		var h_here: float = hb.call(p.x, p.y)
		if not on_crest and h_here >= ra.y - 10.0:
			on_crest = true
		var want: Vector2
		if on_crest:
			# along the crest toward the summit: the next rim point a step round
			var da := angle_difference(phi, phi_s)
			var nphi := phi + clampf(da, -TRAIL_STEP / maxf(ra.x, 50.0), TRAIL_STEP / maxf(ra.x, 50.0))
			var rn: Vector2 = rim_at.call(nphi)
			var tgt := c + Vector2(cos(nphi), sin(nphi)) * rn.x
			if absf(da) < 0.02:
				tgt = s
			want = (tgt - p).normalized()
			d = want
		else:
			var gx: float = (float(hb.call(p.x + 3.0, p.y)) - float(hb.call(p.x - 3.0, p.y))) / 6.0
			var gz: float = (float(hb.call(p.x, p.y + 3.0)) - float(hb.call(p.x, p.y - 3.0))) / 6.0
			var g := Vector2(gx, gz)
			var sl := g.length()
			var up := g / maxf(sl, 1e-6)
			want = (c + Vector2(cos(phi_s), sin(phi_s)) * ra.x - p).normalized()
			if sl > TRAIL_GRADE:
				var a := asin(TRAIL_GRADE / sl)
				# the leg's sector: its middle turns from the foot's bearing to the summit's as the path climbs
				var frac := clampf((h_here - h0) / maxf(sh - h0, 1.0), 0.0, 1.0)
				var mid := lerp_angle(fa, phi_s, smoothstep(0.05, 0.8, frac))
				var w := 0.2 + 0.25 * vnoise(walked / 500.0, 3.0, SEED + 70)
				var off_mid := angle_difference(mid, phi)
				var cont := Vector2(-up.y, up.x) * side
				var moving := signf(Vector2(-(p - c).y, (p - c).x).dot(cont))     # + when this leg turns the bearing up
				if leg > 120.0 and off_mid * moving > w:
					side = -side
					leg = 0.0
				a = a + vnoise(walked / 90.0, 11.0, SEED + 71) * 0.15 - 0.15      # a slow meander, never steeper
				want = Vector2(-up.y, up.x) * side * cos(maxf(a, 0.0)) + up * sin(maxf(a, 0.0))
			# a hairpin turns through the uphill, 0.8 rad a step (its profile is graded after); the grade holds once it has turned
			var ang := d.angle_to(want)
			var turning := leg < 40.0 and sl > TRAIL_GRADE and absf(ang) > 0.3
			if turning:
				ang = absf(ang) * side
			d = d.rotated(clampf(ang, -0.8, 0.8))
			if not turning:
				# never steeper than the grade on the ground itself: turned toward the leg's contour until it is
				for _t in range(14):
					var nx := p + d * TRAIL_STEP
					if float(hb.call(nx.x, nx.y)) - h_here <= TRAIL_GRADE * TRAIL_STEP * 1.1:
						break
					d = d.rotated(side * 0.12)
		p += d * TRAIL_STEP
		leg += TRAIL_STEP
		walked += TRAIL_STEP
		P.append(p)
	P.append(s)
	# two rounds of corner cutting, then every ~4 m
	for _r in range(2):
		var Q := PackedVector2Array([P[0]])
		for k in range(P.size() - 1):
			Q.append(P[k].lerp(P[k + 1], 0.25))
			Q.append(P[k].lerp(P[k + 1], 0.75))
		Q.append(P[P.size() - 1])
		P = Q
	var R := PackedVector2Array([P[0]])
	var carry := 0.0
	for k in range(P.size() - 1):
		var seg := P[k].distance_to(P[k + 1])
		var t := 4.0 - carry
		while t <= seg:
			R.append(P[k].lerp(P[k + 1], t / seg))
			t += 4.0
		carry = seg - (t - 4.0)
	if R[R.size() - 1].distance_to(P[P.size() - 1]) > 0.5:
		R.append(P[P.size() - 1])
	return [R, s]


## hold the bench along a centreline (scene frame); the drawn chunks it reaches are rebuilt
func set_trail(pts: PackedVector2Array) -> void:
	trail_pts = pts
	trail_hc = PackedFloat32Array()
	trail_n = 0
	for p in pts:
		trail_hc.append(level_h(p.x, p.y, 0))
	# the profile graded: a running mean along the path (the hairpins' steep turns spread over their legs, the ground's bumps
	# cut and filled), its ends held where they are
	for _pass in range(10):
		var sm := trail_hc.duplicate()
		for k in range(1, pts.size() - 1):
			var hw := mini(8, mini(k, pts.size() - 1 - k))       # the window narrows to the ends, which stay on the ground
			var lo := k - hw
			var hi := k + hw
			var acc := 0.0
			for q in range(lo, hi + 1):
				acc += trail_hc[q]
			sm[k] = acc / (hi - lo + 1)
		trail_hc = sm
	trail_bins = {}
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for k in range(pts.size() - 1):
		var a := pts[k]
		var b := pts[k + 1]
		var b0 := Vector2i(floori((minf(a.x, b.x) - BENCH_OUT) / TRAIL_BIN_M), floori((minf(a.y, b.y) - BENCH_OUT) / TRAIL_BIN_M))
		var b1 := Vector2i(floori((maxf(a.x, b.x) + BENCH_OUT) / TRAIL_BIN_M), floori((maxf(a.y, b.y) + BENCH_OUT) / TRAIL_BIN_M))
		for j in range(b0.y, b1.y + 1):
			for i in range(b0.x, b1.x + 1):
				var key := Vector2i(i, j)
				var L: PackedInt32Array = trail_bins.get(key, PackedInt32Array())
				L.append(k)
				trail_bins[key] = L
		lo = Vector2(minf(lo.x, minf(a.x, b.x)), minf(lo.y, minf(a.y, b.y)))
		hi = Vector2(maxf(hi.x, maxf(a.x, b.x)), maxf(hi.y, maxf(a.y, b.y)))
	trail_box = Rect2(lo - Vector2.ONE * (BENCH_OUT + 16.0), hi - lo + Vector2.ONE * 2.0 * (BENCH_OUT + 16.0))
	trail_n = maxi(pts.size() - 1, 0)
	if trail_n > 0:
		_invalidate_box(trail_box.position.x, trail_box.position.y, trail_box.end.x, trail_box.end.y)


## (distance to the trail's line, the bench's level there), or (INF, 0) when it is not within BENCH_OUT
func trail_near(x: float, z: float) -> Vector2:
	var L: Variant = trail_bins.get(Vector2i(floori(x / TRAIL_BIN_M), floori(z / TRAIL_BIN_M)))
	if L == null:
		return Vector2(INF, 0.0)
	var best := INF
	var hc := 0.0
	var q := Vector2(x, z)
	for k: int in (L as PackedInt32Array):
		var a := trail_pts[k]
		var ab := trail_pts[k + 1] - a
		var t := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
		var dd := q.distance_to(a + ab * t)
		if dd < best:
			best = dd
			hc = lerpf(trail_hc[k], trail_hc[k + 1], t)
	return Vector2(best, hc)


## the depth cut at (dx, dz) from Abora's centre, for a level of `cell` metres (pure: the chunk workers call it)
static func gully_cut(dx: float, dz: float, r: float, cell: float) -> float:
	var rd := sqrt(dx * dx + dz * dz)
	if rd >= r * 1.35 or rd < 80.0:
		return 0.0
	var w := (1.0 - smoothstep(r, r * 1.35, rd)) * smoothstep(80.0, 420.0, rd)
	var ux := dx / rd
	var uz := dz / rd
	var cut := 0.0
	for oc in range(3):
		var nn: float = GULLY_N[oc]
		var sp := TAU * rd / (2.0 * nn)                 # metres between gullies here
		var ow := 1.0 - smoothstep(sp * 0.16, sp * 0.33, cell)
		if ow <= 0.0:
			continue
		var k := nn / TAU + rd / GULLY_LEN[oc]
		# the meander: the circle's point turned a little by a slow field of the distance out
		var tw := (vnoise(rd / 300.0, float(oc) * 7.0, SEED + 50 + oc) - 0.5) * 0.9 / k
		var cx := ux * cos(tw) - uz * sin(tw)
		var cz := ux * sin(tw) + uz * cos(tw)
		var n := vnoise(cx * k + 13.0 * (oc + 1), cz * k + 7.0 * (oc + 1), SEED + 40 + oc)
		var v := absf(n * 2.0 - 1.0)                     # 0 on the gully's line
		var prof := 1.0 - smoothstep(0.0, 0.62, v)
		cut += minf(GULLY_D[oc], sp * GULLY_STEEP) * prof * prof * ow   # never deeper than its spacing allows: a gully, not a trench
	return cut * w


## the scene's update, in the local frame: the rings, the collision and the water round the eye
func update_local(local_eye: Vector3, local_walker: Vector3 = Vector3(INF, 0.0, 0.0)) -> void:
	var w := local_walker if local_walker.x == INF else local_to_scene(local_walker)
	update(local_to_scene(local_eye), w)
