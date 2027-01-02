extends SceneTree
## THE RIVERS RUN DOWNHILL AND CUT THEIR BEDS (the owner, 2026-12-08: "run audit on rivers to make sure they only run downhill
## and erode properly"). Headless, on the drawn Xanadu sphere, every river of the drawn bake (krator/xa_region_ground.gd's
## region_streams, in the scene frame), walked every 8 m on the ground the chunks draw (height_at, which the ribbon's water
## follows):
##   & <godot> --headless --path <abs godot> --script res://tests/xanadu_rivers_test.gd '--' --drawn --no-grass --no-flora --no-life
## Checks, each with a negative:
##   - downhill: from its source to its mouth no river's water climbs more than 0.5 m over the lowest it has already reached
##     (negative: the same rivers walked mouth to source climb tens of metres)
##   - eroded: at 95 in 100 of its points a river's bed lies at least 0.5 m under the ground 12 m either side (a channel with two
##     banks; a river wider than the bake's 6 m, XaRegion.RIVER_PROFILE, is probed 8 m past its own bed's flat: the Ālph's 30 m
##     water at 24 m) (negative: the same test 250 m to one side finds no such channel). The banks at 30 m and the valley at 60 m are
##     printed, with the deepest cut each river's bed makes (krator/xa_region_ground.gd carve_rivers)
## The scene carves the beds at load (xanadu_open.gd); --no-river-carve shows the bake's own (the audit's first run: water
## climbing ~1 m over the rubble on most rivers and 48 m out of the gorge below Theodiga's dam, channels at 14-95%)
##   - no stairs: a bed that has run level for 40 m does not drop over 0.6 m in the next 8 m, a straight edge across the channel
##     (xa_region_ground.gd THE LIPS LET DOWN) (negatives: a level run with a 1.5 m drop is caught, and graded it passes). Where
##     the 40 m below fall on at over half that rate it is the head of a cascade, not a stair: counted apart and printed
##     (negative: a level run into a long steep reach is a head, not a stair)
## Where a settlement's own bake or a subclass's water takes the river (the stream draw's cut), it is not walked.
## Every river's figures are printed: the audit's table.

const XaRegion := preload("res://krator/xa_region_ground.gd")

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
const STEP := 8.0
const CLIMB_MAX := 0.5
const BACKWATER_MAX := 800.0      # (the bake's flats under Lake Erehwon's level are its water now: xa_region_ground.gd THE FLATS)
const CHAN := 12.0
const BANK := 30.0
const VALLEY := 60.0
const INCISE := 0.5
const LIPS_MAX := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


## the river's line resampled every STEP m: [[x, z, dir x, dir z]...], the cut parts left out (a run breaks there)
func walk(region: RefCounted, pts: Array) -> Array:
	var out: Array = []
	for q in range(pts.size() - 1):
		var a := Vector2(float(pts[q][0]), float(pts[q][1]))
		var b := Vector2(float(pts[q + 1][0]), float(pts[q + 1][1]))
		var L := a.distance_to(b)
		if L < 0.01:
			continue
		var d := (b - a) / L
		var n := maxi(int(ceil(L / STEP)), 1)
		for k in range(n):
			var p := a + d * (L * float(k) / float(n))
			var cut := not (region.call("_site_at", p.x, p.y) as Array).is_empty() or bool(region.call("_stream_cut", p.x, p.y))
			out.append([p.x, p.y, d.x, d.y, cut])
	return out


## [bed points whose ground a town cut moves over 5 cm from the world's own, bed points inside a cut's box]
func town_beds(region: RefCounted, rivers: Array) -> Vector2i:
	var tc: Array = region.get("town_cuts")
	var moved := 0
	var nb := 0
	for S_v: Variant in rivers:
		for w_v: Variant in walk(region, (S_v as Dictionary)["pts"]):
			var w: Array = w_v
			if bool(w[4]):
				continue
			var p := Vector2(float(w[0]), float(w[1]))
			var under := false
			for r_v: Variant in tc:
				if ((r_v as Dictionary)["box"] as Rect2).has_point(p):
					under = true
					break
			if not under or not bool(region.call("river_in_bed", p.x, p.y)):
				continue
			var t: float = region.call("height_at", p.x, p.y)
			region.set("town_cuts", [])
			var v: float = region.call("height_at", p.x, p.y)
			region.set("town_cuts", tc)
			nb += 1
			if absf(t - v) > 0.05:
				moved += 1
	return Vector2i(moved, nb)


## [the most any drawn run's mouth extension climbs to the lake it meets (eh_region_ground's stream draw: up to 432 m on along
## its last row's way, every 24 m), the runs that climb over MOUTH_RISE_MAX]
const MOUTH_RISE_MAX := 6.0             # (xd.river.17 meets two lakes 3.6 and 4.1 m over its rows by the Oidong scarp)
func mouth_rise(region: RefCounted, rivers: Array) -> Array:
	var worst := 0.0
	var bad: Array = []
	for S_v: Variant in rivers:
		for run_v: Variant in (region.call("stream_runs", S_v) as Array):
			var run: Array = run_v
			if run.size() < 2:
				continue
			var pt: Array = run[run.size() - 1]
			var pp: Array = run[run.size() - 2]
			var td := Vector2(float(pt[0]) - float(pp[0]), float(pt[1]) - float(pp[1]))
			if td.length() <= 1.0:
				continue
			td = td.normalized()
			for sd in range(24, 432, 24):
				var lk: Dictionary = region.call("lake_at", float(pt[0]) + td.x * sd, float(pt[1]) + td.y * sd)
				if lk.is_empty():
					continue
				var rise := float(lk["level"]) - 0.08 - float(pt[2])
				worst = maxf(worst, rise)
				if rise > MOUTH_RISE_MAX:
					bad.append("%s at (%.0f, %.0f) to %s +%.1f m" % [str((S_v as Dictionary)["id"]), float(pt[0]), float(pt[1]), str(lk["id"]), rise])
				break
	return [worst, bad]


## the knots where a bed level for 40 m drops all at once (`C` true where the point is not the river's own bed)
const LIP_RUN := 5
const LIP_LEVEL := 0.15
const LIP_DROP := 0.6
func lips(H: PackedFloat32Array, C: Array, heads := false) -> PackedInt32Array:
	var out := PackedInt32Array()
	for q in range(LIP_RUN, H.size() - 1):
		var own := true
		for k in range(q - LIP_RUN, q + 2):
			own = own and not bool(C[k])
		if own and H[q - LIP_RUN] - H[q] < LIP_LEVEL and H[q] - H[q + 1] > LIP_DROP and falls_on(H, C, q) == heads:
			out.append(q)
	return out


## the bed below the drop at q goes on falling: over the next LIP_RUN steps at more than half the drop's own rate
func falls_on(H: PackedFloat32Array, C: Array, q: int) -> bool:
	var e := q + 1
	while e < mini(q + 1 + LIP_RUN, H.size() - 1) and not bool(C[e + 1]):
		e += 1
	return e > q + 1 and (H[q + 1] - H[e]) / float(e - q - 1) > 0.5 * (H[q] - H[q + 1])


## the most the water climbs over the lowest it already reached (a run restarts after a cut)
func climb(H: PackedFloat32Array, C: Array, rev: bool) -> Vector2:
	var lo := INF
	var worst := 0.0
	var at := -1.0
	var n := H.size()
	for q in range(n):
		var k := n - 1 - q if rev else q
		if bool(C[k]):
			lo = INF
			continue
		if H[k] - lo > worst:
			worst = H[k] - lo
			at = float(k)
		lo = minf(lo, H[k])
	return Vector2(worst, at)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 5:
		return false
	var region: RefCounted = scene.get("region")
	var rivers: Array = []
	for S_v: Variant in (region.get("region_streams") as Array):
		if str((S_v as Dictionary)["id"]).begins_with("xd.river."):
			rivers.append(S_v)
	ok("the drawn bake's rivers are the region's streams (%d)" % rivers.size(), rivers.size() >= 20)
	var bad_climb: Array = []
	var bad_cut: Array = []
	var bad_bw: Array = []
	var worst_bw := 0
	var raw_worst := 0.0
	var worst_rev := INF
	var inc_side_all := 0.0
	var n_side := 0
	var lip_at: Array = []
	var head_at: Array = []
	print("river          km   fall m   climb m (at m)  channel(12m) banks(30m) valley(60m)  deepest cut m")
	for S_v: Variant in rivers:
		var S: Dictionary = S_v
		var W := walk(region, S["pts"])
		var H := PackedFloat32Array()
		H.resize(W.size())
		var C: Array = []
		var LK := PackedFloat32Array()       # the lake's level at a point in one, NAN elsewhere
		LK.resize(W.size())
		LK.fill(NAN)
		var inc := 0
		var chan_d := maxf(CHAN, XaRegion.riv_half(S) + 8.0)     # 12 m for a bed of RIV_HALF (4 m); past a wide river's own bed
		var chan := 0
		var val := 0
		var side := 0
		var n := 0
		for q in range(W.size()):
			var w: Array = W[q]
			var x: float = w[0]
			var z: float = w[1]
			var nx: float = -float(w[3])
			var nz: float = float(w[2])
			var h: float = region.call("height_at", x, z)
			var lk: Dictionary = region.call("lake_at", x, z)
			if not lk.is_empty():
				H[q] = maxf(h, float(lk["level"]))     # in a lake or a pool its water is the level
				LK[q] = float(lk["level"])
				C.append(false)
				continue
			H[q] = h
			C.append(w[4])
			if bool(w[4]):
				continue
			n += 1
			var cl: float = region.call("height_at", x + nx * chan_d, z + nz * chan_d)
			var cr: float = region.call("height_at", x - nx * chan_d, z - nz * chan_d)
			if minf(cl, cr) - h >= INCISE:
				chan += 1
			var bl: float = region.call("height_at", x + nx * BANK, z + nz * BANK)
			var br: float = region.call("height_at", x - nx * BANK, z - nz * BANK)
			if minf(bl, br) - h >= INCISE:
				inc += 1
			var vl: float = region.call("height_at", x + nx * VALLEY, z + nz * VALLEY)
			var vr: float = region.call("height_at", x - nx * VALLEY, z - nz * VALLEY)
			if minf(vl, vr) - h >= INCISE:
				val += 1
			# the negative: the same cross-section 250 m to one side
			if q % 4 == 0:
				var sx := x + nx * 250.0
				var sz := z + nz * 250.0
				var sh: float = region.call("height_at", sx, sz)
				var sl: float = region.call("height_at", sx + nx * chan_d, sz + nz * chan_d)
				var sr: float = region.call("height_at", sx - nx * chan_d, sz - nz * chan_d)
				if minf(sl, sr) - sh >= INCISE:
					side += 1
				n_side += 1
		inc_side_all += float(side)
		var off_bed: Array = []
		for q in range(W.size()):
			off_bed.append(bool(C[q]) or not is_nan(LK[q]))
		for q in lips(H, off_bed):
			lip_at.append("%s %.2f m at (%.0f, %.0f)" % [S["id"], H[q] - H[q + 1], float(W[q][0]), float(W[q][1])])
		for q in lips(H, off_bed, true):
			head_at.append("%s %.2f m at (%.0f, %.0f)" % [S["id"], H[q] - H[q + 1], float(W[q][0]), float(W[q][1])])
		# THE BACKWATER: a channel whose bed lies under the level of the lake it runs into is flooded to that level (its water is
		# the lake's, not the bed): walked up from each lake, the points under its level, until the bed rises over it. The
		# reach is bounded (BACKWATER_MAX), so a river sunk under a lake's level all along still fails
		var raw := climb(H, C, false)
		var bw := NAN
		var bw_run := 0
		for q in range(W.size() - 1, -1, -1):
			if not is_nan(LK[q]):
				bw = LK[q]
				bw_run = 0
				continue
			if is_nan(bw) or bool(C[q]) or H[q] >= bw:
				bw = NAN
				continue
			H[q] = bw
			bw_run += 1
			worst_bw = maxi(worst_bw, bw_run)
			if bw_run * STEP > BACKWATER_MAX:
				bad_bw.append("%s %.0f m under a lake's level" % [S["id"], bw_run * STEP])
				bw = NAN
		raw_worst = maxf(raw_worst, raw.x)
		var cf := climb(H, C, false)
		var cr := climb(H, C, true)
		var fall := H[0] - H[H.size() - 1] if H.size() > 1 else 0.0
		if fall > 20.0:
			worst_rev = minf(worst_rev, cr.x)
		var fc := float(chan) / maxf(float(n), 1.0)
		var fi := float(inc) / maxf(float(n), 1.0)
		var fv := float(val) / maxf(float(n), 1.0)
		var cut: Variant = ((region.get("riv_stats") as Dictionary).get(S["id"], {}) as Dictionary).get("cut", 0.0)
		print("%-12s %5.1f %8.1f %8.2f (%6d) %8.0f%% %8.0f%% %7.0f%%   %s" % [str(S["id"]), float(W.size()) * STEP / 1000.0,
			fall, cf.x, int(cf.y * STEP), fc * 100.0, fi * 100.0, fv * 100.0, str(cut)])
		if cf.x > CLIMB_MAX:
			var k := int(cf.y)
			bad_climb.append("%s +%.2f m at (%.0f, %.0f)" % [S["id"], cf.x, float(W[k][0]), float(W[k][1])])
		if fc < 0.95:
			bad_cut.append("%s %.0f%% (from %s, ends %s)" % [S["id"], fc * 100.0, str(S["pts"][0]), str((region.get("riv_ends") as Dictionary).get(str(S["id"]), {}))])
	ok("downhill: no river's water climbs over %.1f m from source to mouth" % CLIMB_MAX, bad_climb.is_empty(), ", ".join(bad_climb))
	ok("  negative: walked mouth to source, every river falling over 20 m climbs at least %.1f m" % worst_rev, worst_rev > 5.0)
	var graded: Array = (region.get("stats") as Dictionary).get("river_graded", [])
	print("the beds graded: %s in %s ms" % [str(graded), str((region.get("stats") as Dictionary).get("river_grade_ms", 0))])
	print("lips left (%d): %s" % [lip_at.size(), ", ".join(lip_at.slice(0, 40))])
	print("heads of cascades (%d): %s" % [head_at.size(), ", ".join(head_at.slice(0, 40))])
	ok("no stairs: no bed level for 40 m drops over %.1f m at once" % LIP_DROP, lip_at.size() <= LIPS_MAX, "%d lips" % lip_at.size())
	var ps := PackedFloat32Array()
	var ph := PackedFloat32Array()
	var pc: Array = []
	for k in 40:
		ps.append(k * STEP)
		ph.append(10.0 if k < 20 else 8.5)
		pc.append(false)
	var pg: PackedFloat32Array = XaRegion.river_graded(ps, ph, XaRegion.river_ramps(ps, ph))
	ok("  negative: a level run with a 1.5 m drop is caught, and graded it is not", lips(ph, pc).size() == 1 and lips(pg, pc).is_empty()
		and pg[39] == ph[39] and pg[0] == ph[0], "%d, %d" % [lips(ph, pc).size(), lips(pg, pc).size()])
	var pk := ph.duplicate()
	for k in range(20, 40):
		pk[k] = 10.0 - 1.5 * float(k - 19)
	ok("  negative: a level run into a long steep reach is a cascade's head, not a stair", lips(pk, pc).is_empty() and lips(pk, pc, true).size() == 1,
		"%d, %d" % [lips(pk, pc).size(), lips(pk, pc, true).size()])
	# THE TOWNS' CUTS KEEP THE BEDS (krator/xa_region_ground.gd _carve_h): a lake town's or a site's page ground, cut into the
	# world's last, lay over the rivers' beds (xd.river.0 climbing 1.97 m by Lake Erehwon, xd.river.9 out of a 2 m pit): on every
	# river's bed under a cut the ground is the world's own (within 5 cm); negative: with the beds not kept, the cuts move them
	var tb := town_beds(region, rivers)
	ok("the towns' cuts keep the rivers' beds (%d bed points under a cut)" % tb.y, tb.y > 0 and tb.x == 0, "%d moved" % tb.x)
	region.set("town_keep_beds", false)
	var tbn := town_beds(region, rivers)
	region.set("town_keep_beds", true)
	ok("  negative: with the beds not kept the cuts move them", tbn.x >= 10, "%d of %d moved" % [tbn.x, tbn.y])
	# THE ENDS (the owner, 2026-12-08: "make sure all rivers reach their destination / origin completely ... esp alph at lake
	# erehwon"): every mouth in water, on another river or in its own pond; the Ālph's source out in Lake Erehwon's water
	var ends: Dictionary = region.get("riv_ends")
	var dry_mouths: Array = []
	for id_v: Variant in ends.keys():
		var e: Dictionary = ends[id_v]
		if not ["water", "river", "a pond"].has(str(e["mouth_to"])):
			dry_mouths.append("%s (%s)" % [str(id_v), str(e["mouth_to"])])
	ok("every river's mouth reaches water, another river or its own pond (%d rivers)" % ends.size(), ends.size() >= 20 and dry_mouths.is_empty(), ", ".join(dry_mouths))
	var alph: Dictionary = {}
	for S_v: Variant in rivers:
		if str((S_v as Dictionary)["id"]) == "xd.river.0":
			alph = S_v
	var s0 := Vector2(float(alph["pts"][0][0]), float(alph["pts"][0][1]))
	var wet_ring := 0
	for k in 12:
		var q := s0 + Vector2(cos(TAU * k / 12.0), sin(TAU * k / 12.0)) * 25.0
		var lq: Dictionary = region.call("lake_at", q.x, q.y)
		if not lq.is_empty() and _is_erehwon(lq) and float(region.call("height_at", q.x, q.y)) < float(lq["level"]):
			wet_ring += 1
	var l0: Dictionary = region.call("lake_at", s0.x, s0.y)
	ok("the Ālph's source lies in Lake Erehwon's water (and 25 m round it: %d of 12)" % wet_ring, not l0.is_empty() and _is_erehwon(l0)
		and float(region.call("height_at", s0.x, s0.y)) < float(l0["level"]) and wet_ring >= 10, "at (%.0f, %.0f)" % [s0.x, s0.y])
	var ff_pt: Vector2 = (region.get("fill_from") as Vector2) if region.get("fill_from") is Vector2 else Vector2(5757.0, -1561.0)
	var land := ff_pt + Vector2(300.0, 0.0)     # the bake's start in the drawn world (1:20: 5757, -1561; 1:30: 4746, -1726)
	var ll: Dictionary = region.call("lake_at", land.x, land.y)
	ok("  negative: 300 m east of the bake's start is dry ground (the check tells water from land)", ll.is_empty() or float(region.call("height_at", land.x, land.y)) >= float(ll["level"]))
	ok("the backwater (a channel under the level of the lake it enters) reaches at most %.0f m up a river (longest %.0f m)" % [BACKWATER_MAX,
		worst_bw * STEP], bad_bw.is_empty(), ", ".join(bad_bw))
	ok("  negative: without the backwater the beds read as climbing (worst %.2f m)" % raw_worst, raw_worst > CLIMB_MAX)
	ok("eroded: every river runs in a channel, its bed %.1f m under the ground %d m either side, at 95 in 100 of its points" % [INCISE, int(CHAN)],
		bad_cut.is_empty(), ", ".join(bad_cut))
	var fs := inc_side_all / maxf(float(n_side), 1.0)
	ok("  negative: 250 m to one side the same test finds a channel at %.0f%% of points" % (fs * 100.0), fs < 0.5)
	# NO RIBBON ON A LAKE'S SURFACE (the owner, 2026-12-14: the Ālph ran over Lake Theodiga): no point of any river's drawn runs
	# (eh_region_ground.stream_runs) lies under a lake's or laguna's water
	var wet_drawn: Array = []
	var n_runs := 0
	for S_v: Variant in rivers:
		for run_v: Variant in (region.call("stream_runs", S_v) as Array):
			n_runs += 1
			for p_v: Variant in (run_v as Array):
				if not (region.call("lake_at", float(p_v[0]), float(p_v[1])) as Dictionary).is_empty():
					wet_drawn.append("%s (%.0f, %.0f)" % [str((S_v as Dictionary)["id"]), float(p_v[0]), float(p_v[1])])
					break
	ok("no river's drawn run lies under a lake's water (%d runs)" % n_runs, wet_drawn.is_empty() and n_runs >= rivers.size(), ", ".join(wet_drawn.slice(0, 6)))
	# negatives: a stream laid across Lake Theodiga's reservoir (its axis, upstream of the dam) breaks there; the same stream moved
	# onto the dry ground beside it keeps every point
	var dam: Dictionary = region.get("dam")
	if not dam.is_empty():
		var dc: Vector2 = dam["c"]
		var dd: Vector2 = dam["d"]
		var dn: Vector2 = dam["n"]
		var wet_pts: Array = []
		for k in 9:
			var q := dc - dd * (300.0 + 40.0 * k)
			wet_pts.append([q.x, q.y])
		var wet_runs: Array = region.call("stream_runs", {"id": "t.wet", "pts": wet_pts})
		var wet_n := 0
		for r_v: Variant in wet_runs:
			wet_n += (r_v as Array).size()
		ok("  negative: a stream across the reservoir is not drawn there (%d of 9 points drawn)" % wet_n, wet_n == 0)
		var dry_pts: Array = []
		for k in 9:
			var q := dc + dn * 1400.0 + dd * (40.0 * k)     # the east bench, ~620 m over the foot
			dry_pts.append([q.x, q.y])
		var dry_runs: Array = region.call("stream_runs", {"id": "t.dry", "pts": dry_pts})
		ok("  negative: the same stream on dry ground beside it keeps its 9 points in one run", dry_runs.size() == 1 and (dry_runs[0] as Array).size() == 9)
	# NO HUMP AT A LAKE WITH NO BASIN (the owner, 2026-12-20: "river has a wierd hump", "a 2nd hump a little further down"): a
	# drawn run's mouth extension (eh_region_ground's stream draw) never climbs more than MOUTH_RISE_MAX to the lake it meets.
	# The bake's lakes the dam's gorge cut under (xd.lake.662.525, 669.526) are not drawn, and lake_at passes them by
	# (xa_region_ground judge_dry_lakes): while it found them the Ālph stopped under them and climbed 29 m to their level
	var dry_ids: Dictionary = region.get("_dry_ids")
	var mr := mouth_rise(region, rivers)
	ok("no river's mouth extension climbs more than %.0f m to the lake it meets (worst %.1f m; %d lakes judged dry)" % [MOUTH_RISE_MAX,
		float(mr[0]), dry_ids.size()], float(mr[0]) <= MOUTH_RISE_MAX, ", ".join(mr[1] as Array))
	var dry_found := 0
	for L_v: Variant in (region.get("region_lakes") as Array):
		var L: Dictionary = L_v
		if not dry_ids.has(str(L["id"])):
			continue
		var b: Array = L["box"]
		var cx := (float(b[0]) + float(b[2])) * 0.5
		var cz := (float(b[1]) + float(b[3])) * 0.5
		if not (region.call("lake_at", cx, cz) as Dictionary).is_empty():
			dry_found += 1
	ok("  lake_at finds no lake judged dry at its box's centre (%d judged)" % dry_ids.size(), dry_found == 0 and dry_ids.size() >= 2)
	region.set("_dry_ids", {})
	var mr_neg := mouth_rise(region, rivers)
	region.set("_dry_ids", dry_ids)
	ok("  negative: with the dry lakes found by lake_at again the Ālph climbs to them (worst %.1f m)" % float(mr_neg[0]), float(mr_neg[0]) > 20.0)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## a row of Lake Erehwon (its id changes with the bake's scale: xd.lake.333 at 1:30, 478 at 1:20): a model lake at its level
func _is_erehwon(l: Dictionary) -> bool:
	return not l.is_empty() and str(l["id"]).begins_with("xd.lake.") and absf(float(l["level"]) + 520.0) < 0.1
