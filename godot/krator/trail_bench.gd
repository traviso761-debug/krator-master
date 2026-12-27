extends RefCounted
## THE LONG TRAILS' BENCHES: the ledge each trail between the towns lies on, on the ground as it finally stands.
##
## The bake benched the land for the trails, and then the loading world lays the towns' floors, the dam, the rivers' beds and the landforms on that
## land: where one of them reached a trail its bench was gone, and the trail hung over its ground, or lay across whatever slope the cut had left
## (2026-12-26: up to 224 m, and 9.5 km of the two trails' 40 hung more than a metre). So the bake only says where they run
## (openworld/xanadu-sphere/trails.json), and once everything is cut each trail is graded here, as a trail is built:
##
##   its profile   the ground along it, no steeper than CAP: half way between the highest line under the ground and the lowest over it (the bake's
##                 own rule: bake_corridor.py bench). Where the land itself climbs steeper than that over LONG metres (the ramp up to a city's
##                 gate) the trail climbs with it, and at its two ends it lies on the ground: a road or a gate is there, and a town's lots
##                 keep their ground
##   a river       is crossed from bank to bank: the profile runs straight from the top of the one to the top of the other, CLEAR metres over the
##                 channel's floor at the least, and the scene lays a deck there (xanadu_open.gd _decks_of). No ledge is laid in the channel
##   the ledge     HALF metres to either hand at the profile, eased into the ground over OUT more. Only where the ground lies off the profile or
##                 leans under the tread: elsewhere the land keeps its shape, and the trough the trail is worn into (krator/land_shape.gd).
##                 And none deeper than MOST: there the line itself is wrong (a cut laid across it since), the trail hangs, and the test says so.
##                 openworld/xanadu-sphere/tools/lay_trail_lines.py lays such a stretch again
##
## The record is the road grade's (krator/kroad_grade.gd), given to the ground whole (krator/xa_region_ground.gd set_trail_bench), which lays it last:
## in height_at and in the drawn chunks alike, never on a river's bed. tests/xanadu_trail_test.gd

const CAP := 0.143              # a trail's steepest, rise over run (bake_corridor.py GRADE_CAP x 0.95)
const LONG := 100.0             # metres of trail over which the land's own climb is measured
const DOOR := 10.0              # metres at either end of a trail that lie on the ground as it is
const END := 0.1                # and how far off it the profile may lie for each metre from there
const HALF := 5.0               # metres held level to either hand. (The ground underfoot has a post every 4 m: on a ledge 3 m to either hand one
                                # edge of the tread hung on a post off it, and it leaned up to 1.5 m in 2.4)
const OUT := 8.0
const OFF := 0.15               # metres the ground may lie off the profile, in the middle and AT to either hand, before a ledge is laid
const AT := 2.0
const MOST := 12.0              # metres a ledge may cut or fill: more would dam a gorge
const EASE := 3                 # points of the trail (5 m apart) over which a ledge comes in and goes out
const JOIN := 6                 # and as many between two ledges are one
const CLEAR := 1.4              # a deck's middle over a river's bed,
const FLOOR := 0.5              # which is what lies within this of its deepest there: were its shallow edges cleared too, a deck would rise at both its ends
const GAP := 1.0                # metres the ground lies under the profile where a deck carries the trail (xanadu_open.gd BRIDGE_GAP)
const BANK := 45.0              # how far from the bed the top of a bank is looked for, along the trail


## the trails (PackedVector2Array each, points some 5 m apart in the ground's frame) on the ground `height` (Callable(x, z) -> float):
## the road grade's record, and in it "profiles", each trail's height at each of its points. opts: bed (Callable(x, z) -> bool: a river's bed),
## keep ([{c, ax, az}]: footprints left as they are, as the road grade's), wet (Callable(x, z) -> bool: a lake, where no ledge is laid)
static func build(trails: Array, height: Callable, opts: Dictionary = {}) -> Dictionary:
	var bed: Callable = opts.get("bed", Callable())
	var wet: Callable = opts.get("wet", Callable())
	var segs: Array = []
	var profiles: Array = []
	for P: PackedVector2Array in trails:
		var n := P.size()
		var s := PackedFloat32Array()
		var g := PackedFloat32Array()
		var in_bed := PackedByteArray()
		s.resize(n)
		g.resize(n)
		in_bed.resize(n)
		for k in n:
			s[k] = s[k - 1] + P[k].distance_to(P[k - 1]) if k > 0 else 0.0
			g[k] = height.call(P[k].x, P[k].y)
			in_bed[k] = 1 if bed.is_valid() and bool(bed.call(P[k].x, P[k].y)) else 0
		var over := spans(s, g, in_bed)
		var h := profile(s, g, in_bed, over)
		profiles.append(h)
		# where the ground is not the trail's own
		var want := PackedByteArray()
		var never := PackedByteArray()
		want.resize(n)
		never.resize(n)
		for k in n:
			var d := (P[mini(k + 1, n - 1)] - P[maxi(k - 1, 0)]).normalized().orthogonal() * AT
			never[k] = 1 if in_bed[k] == 1 or (over[k] == 1 and h[k] - g[k] > GAP) or absf(h[k] - g[k]) > MOST or (wet.is_valid() and bool(wet.call(P[k].x, P[k].y))) else 0
			want[k] = 1 if never[k] == 0 and maxf(absf(h[k] - g[k]), maxf(absf(h[k] - float(height.call(P[k].x + d.x, P[k].y + d.y))), absf(h[k] - float(height.call(P[k].x - d.x, P[k].y - d.y))))) > OFF else 0
		var k_ := laid(want, never)
		for k in range(1, n):
			if maxf(k_[k - 1], k_[k]) > 0.0 and P[k] != P[k - 1]:
				segs.append({"a": P[k - 1], "b": P[k], "ha": h[k - 1], "hb": h[k], "hw": HALF, "ka": k_[k - 1], "kb": k_[k]})
	var R := KRoadGrade.record(segs, OUT, opts.get("keep", []))
	R["profiles"] = profiles
	return R


## how much of the ledge each point has (0..1): whole where it is wanted and between two such stretches, coming in and going out over EASE points,
## none where it may never be
static func laid(want: PackedByteArray, never: PackedByteArray) -> PackedFloat32Array:
	var k_ := PackedFloat32Array()
	var n := want.size()
	k_.resize(n)
	var last := -JOIN - 1
	for k in n:
		if never[k] == 1:
			last = -JOIN - 1
		elif want[k] == 1:
			for j in range(maxi(last, 0) if k - last <= JOIN else k, k + 1):
				k_[j] = 1.0
			last = k
	for pass_ in 2:      # (a point EASE from a ledge's end has none of it)
		for k in range(1, n):
			var q := k if pass_ == 0 else n - 1 - k
			if never[q] == 0:
				k_[q] = maxf(k_[q], k_[q - 1 if pass_ == 0 else q + 1] - 1.0 / EASE)
	return k_


## which points lie between the tops of a river's banks (1): from the bed outward as long as the bank climbs faster than a trail may
static func spans(s: PackedFloat32Array, g: PackedFloat32Array, in_bed: PackedByteArray) -> PackedByteArray:
	var n := s.size()
	var over := PackedByteArray()
	over.resize(n)
	var k := 0
	while k < n:
		if in_bed[k] == 0:
			k += 1
			continue
		var a := k
		while k < n and in_bed[k] == 1:
			k += 1
		for j in range(_bank(s, g, maxi(a - 1, 0), -1) + 1, _bank(s, g, mini(k, n - 1), 1)):
			over[j] = 1
	return over


static func _bank(s: PackedFloat32Array, g: PackedFloat32Array, from: int, way: int) -> int:
	var k := from
	while k + way >= 0 and k + way < s.size() and absf(s[k + way] - s[from]) <= BANK:
		var j := clampi(k + 2 * way, 0, s.size() - 1)      # (one flat step in a bank is not its top)
		if maxf((g[k + way] - g[k]) / maxf(absf(s[k + way] - s[k]), 0.1), (g[j] - g[k]) / maxf(absf(s[j] - s[k]), 0.1)) <= CAP:
			break
		k += way
	return k


## the trail's height at each point: s the metres along it, g the ground under it, `over` the points between a river's banks
static func profile(s: PackedFloat32Array, g: PackedFloat32Array, in_bed: PackedByteArray, over: PackedByteArray) -> PackedFloat32Array:
	var n := s.size()
	var lo := g.duplicate()
	var clear := PackedFloat32Array()
	clear.resize(n)
	clear.fill(-INF)
	var k := 0
	while k < n:
		if over[k] == 1:
			var a := maxi(k - 1, 0)
			var deepest := INF
			while k < n and over[k] == 1:
				if in_bed[k] == 1:
					deepest = minf(deepest, g[k])
				k += 1
			var b := mini(k, n - 1)
			for j in range(a + 1, b):
				lo[j] = lerpf(g[a], g[b], (s[j] - s[a]) / maxf(s[b] - s[a], 0.1))
				if in_bed[j] == 1 and g[j] < deepest + FLOOR:
					clear[j] = deepest + CLEAR
		k += 1
	var land := lo.duplicate()      # (the ground, a river's channel bridged)
	var hi := lo.duplicate()
	var cap := PackedFloat32Array()
	cap.resize(n)
	var a_ := 0
	var b_ := 0
	for i in n:      # (over the LONG metres round each point, or the first or the last LONG)
		var from := clampf(s[i] - 0.5 * LONG, s[0], maxf(s[n - 1] - LONG, s[0]))
		while a_ < n - 1 and s[a_] < from:
			a_ += 1
		while b_ < n - 1 and s[b_] < from + LONG:
			b_ += 1
		cap[i] = maxf(CAP, absf(land[b_] - land[a_]) / maxf(s[b_] - s[a_], 1.0))
	for pass_ in 2:
		for q in range(1, n):
			var i := q if pass_ == 0 else n - 1 - q
			var j := i - 1 if pass_ == 0 else i + 1
			var d := maxf(cap[i], cap[j]) * absf(s[i] - s[j])
			lo[i] = minf(lo[i], lo[j] + d)
			hi[i] = maxf(hi[i], hi[j] - d)
			clear[i] = maxf(clear[i], clear[j] - d)
	var h := PackedFloat32Array()
	h.resize(n)
	var deep := func(i: int) -> float: return END * maxf(minf(s[i] - s[0], s[n - 1] - s[i]) - DOOR, 0.0)
	for i in n:
		h[i] = clampf(0.5 * (lo[i] + hi[i]), land[i] - deep.call(i), land[i] + deep.call(i))
	for _again in 2:      # (its brows and dips rounded over a step: each point goes half way to the straight line between its neighbours. By the metres
		var was := h.duplicate()      # to them: where Qiblai's spur is joined on two points lie 0.7 m apart, and as so many points it made a step there)
		for i in range(1, n - 1):
			h[i] = 0.5 * (was[i] + lerpf(was[i - 1], was[i + 1], (s[i] - s[i - 1]) / maxf(s[i + 1] - s[i - 1], 0.01)))
	for i in n:
		h[i] = maxf(clampf(h[i], land[i] - deep.call(i), land[i] + deep.call(i)), clear[i])
	return h
