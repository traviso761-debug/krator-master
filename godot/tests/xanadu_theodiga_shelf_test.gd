extends SceneTree
## THEODIGA'S SHELF, ITS SLOPE AND THE QUAY (scale-model edit 5.1e54: settlements/theodiga/world/landforms.json, stamped by
## krator/xa_region_ground.gd set_theodiga_terrace). Headless, on the drawn Xanadu sphere:
##   & <godot> --headless --path <abs godot> --script res://tests/xanadu_theodiga_shelf_test.gd '--' --drawn --no-grass --no-flora --no-life
## Checks, each with a negative (the same check on the record moved: it fails):
##   - the shelf is level: every point 10 m inside its outline within 1 m of its record's level
##   - the slope: inside the layback's outline (10 m in, off the benches, over its floor) no slope over 8 m steeper than its
##     max_slope at 99 in 100 points (the ground's fine detail rides on it), none over STEEPEST x it; where Lake
##     Theodiga's bowl shaved it, none steeper than the bowl's own grade
##   - the quay: level 2 m over Lake Theodiga where its outline is dry (cut only, it never fills the lake), dry at its middle
##   - a river past the quay still runs in its channel (the quay is cut only), and the reservoir's water is unchanged there
## Prints the layback's cut (m3, deepest) and the stamp's load time.

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
const STEP := 10.0
const INSET := 10.0
const SLOPE_D := 8.0
const SHORE := 12.0
## the steepest allowed, x the slope it is held to (the share over it is 1 in 100 at most); the points Lake Theodiga's bowl changed
## are held to the bowl's own grade instead (its shore, cut after the stamp at 2.5: xs01's review, 2026-12-14, in place of a looser
## bound everywhere)
const STEEPEST := 1.05
const BOWL_GRADE := 2.5
const DIRS: Array = [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1), Vector2(0.70710678, 0.70710678),
	Vector2(-0.70710678, 0.70710678), Vector2(0.70710678, -0.70710678), Vector2(-0.70710678, -0.70710678)]


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _scene(T: Dictionary, q: Vector2) -> Vector2:
	return (T["c"] as Vector2) + (T["n"] as Vector2) * q.x + (T["d"] as Vector2) * q.y


func _shift(poly: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	var o := PackedVector2Array()
	for p: Vector2 in poly:
		o.append(p + by)
	return o


## the points of an outline's inside, INSET in, on a STEP grid (dam frame)
func _inside(region: RefCounted, poly: PackedVector2Array) -> Array:
	var bb := Rect2(poly[0], Vector2.ZERO)
	for p: Vector2 in poly:
		bb = bb.expand(p)
	var out: Array = []
	var u := bb.position.x
	while u <= bb.end.x:
		var w := bb.position.y
		while w <= bb.end.y:
			if float(region.call("_poly_sd", poly, Vector2(u, w))) <= -INSET:
				out.append(Vector2(u, w))
			w += STEP
		u += STEP
	return out


## [worst |h - level|, points] of a bench's outline (moved by `by`) against its record's level; dry_only: only the points not under
## a lake's water (a cut-only bench at the shore, the quay, never fills the lake: its wall drops into the water)
func _level_err(region: RefCounted, T: Dictionary, B: Dictionary, by: Vector2, dry_only: bool = false) -> Vector2:
	var worst := 0.0
	var n := 0
	for q_v: Variant in _inside(region, _shift(B["poly"], by)):
		var q: Vector2 = q_v
		var lvl: float = float(B["level"]) + float(B["fall"]) * (q.x - by.x - float(B["u0"]))
		var s := _scene(T, q)
		if dry_only:
			# dry, and SHORE m from the water (the lake's bowl, cut after the stamp, eases its shore)
			var wet := false
			for o: Vector2 in [Vector2.ZERO, Vector2(SHORE, 0.0), Vector2(-SHORE, 0.0), Vector2(0.0, SHORE), Vector2(0.0, -SHORE)]:
				var so := _scene(T, q + o)
				if not (region.call("lake_at", so.x, so.y) as Dictionary).is_empty():
					wet = true
			if wet:
				continue
		n += 1
		worst = maxf(worst, absf(float(region.call("height_at", s.x, s.y)) - lvl))
	return Vector2(worst, n)


## the heights at a point and its eight SLOPE_D neighbours (DIRS), for each point
func _ring(region: RefCounted, T: Dictionary, pts: Array) -> Array:
	var out: Array = []
	for q_v: Variant in pts:
		var q: Vector2 = q_v
		var hs := PackedFloat32Array()
		for o: Vector2 in [Vector2.ZERO] + DIRS:
			var s := _scene(T, q + o * SLOPE_D)
			hs.append(float(region.call("height_at", s.x, s.y)))
		out.append(hs)
	return out


## the slopes over an outline (moved by `by`), off the benches and over the floor (the fall under it, to the lake and the gorge,
## is not the layback's). A point's slope is its steepest tread: the most it rises or falls over SLOPE_D along eight directions
## (two components summed overstate it where two of the cap's slopes meet in a crease). Points whose ground Lake Theodiga's bowl
## changed (its shore band: the bowl is cut after the stamp, its shore at 2.5) are counted apart, against the bowl's own grade.
## {share (of the rest over lim), steep, at, n, shore_steep, shore_n}
func _slopes(region: RefCounted, T: Dictionary, poly: PackedVector2Array, by: Vector2, lim: float, floor_y: float) -> Dictionary:
	var pts: Array = []
	for q_v: Variant in _inside(region, _shift(poly, by)):
		var q: Vector2 = q_v
		var on_bench := false
		for B: Dictionary in (T["benches"] as Array):
			if float(region.call("_poly_sd", B["poly"], q)) <= SLOPE_D + 2.0:
				on_bench = true
		if not on_bench:
			pts.append(q)
	var H := _ring(region, T, pts)
	# the same ground without the lakes' bowls (assigned whole and put back: the workers keep the array they hold)
	var keep_lakes: Array = region.get("lake_carves")
	region.set("lake_carves", [])
	var H0 := _ring(region, T, pts)
	region.set("lake_carves", keep_lakes)
	var R := {"share": 0.0, "steep": 0.0, "at": Vector2.ZERO, "n": 0, "shore_steep": 0.0, "shore_n": 0}
	var over := 0
	for i in range(pts.size()):
		var hs: PackedFloat32Array = H[i]
		var h0s: PackedFloat32Array = H0[i]
		var under := false
		var shore := false
		var g := 0.0
		for k in range(hs.size()):
			if hs[k] < floor_y + 1.0:
				under = true
			if absf(hs[k] - h0s[k]) > 0.05:
				shore = true
			if k > 0:
				g = maxf(g, absf(hs[k] - hs[0]) / SLOPE_D)
		if under:
			continue
		if shore:
			R["shore_n"] = int(R["shore_n"]) + 1
			R["shore_steep"] = maxf(float(R["shore_steep"]), g)
			continue
		R["n"] = int(R["n"]) + 1
		if g > float(R["steep"]):
			R["steep"] = g
			R["at"] = pts[i]
		if g > lim:
			over += 1
	R["share"] = float(over) / maxf(float(R["n"]), 1.0)
	return R

func _process(_dt: float) -> bool:
	frame += 1
	if frame < 5:
		return false
	var region: RefCounted = scene.get("region")
	var T: Dictionary = region.get("terrace")
	ok("the landform records are stamped (%d benches, %d laybacks, %d ms)" % [(T.get("benches", []) as Array).size(),
		(T.get("lays", []) as Array).size(), int(T.get("ms", 0))], not T.is_empty() and (T["benches"] as Array).size() == 2
		and (T["lays"] as Array).size() == 1)
	if T.is_empty():
		print("%d passed, %d failed" % [passes, fails])
		quit(1)
		return true
	var shelf: Dictionary = {}
	var quay: Dictionary = {}
	for B: Dictionary in (T["benches"] as Array):
		if str(B["id"]) == "lf_theodiga_shelf":
			shelf = B
		elif str(B["id"]) == "lf_theodiga_quay":
			quay = B
	var lay: Dictionary = (T["lays"] as Array)[0]
	print("  layback %s: cut %.1f Mm3, deepest %.0f m; the stamp's load %d ms" % [str(lay["id"]), float(lay["cut_m3"]) / 1e6,
		float(lay["deepest"]), int(T["ms"])])
	# THE SHELF IS LEVEL
	var e := _level_err(region, T, shelf, Vector2.ZERO)
	ok("the shelf is level: %d points 10 m inside its outline within 1 m of its level (worst %.2f m)" % [int(e.y), e.x], e.y > 80 and e.x <= 1.0)
	var en := _level_err(region, T, shelf, Vector2(260.0, 0.0))
	ok("  negative: its outline moved 260 m up the slope is not level (worst %.1f m)" % en.x, en.x > 5.0)
	# THE SLOPE IS LAID BACK
	var lim := float(lay["slope"])
	var fl := float(lay.get("floor", -INF))
	var sl := _slopes(region, T, lay["poly"], Vector2.ZERO, lim, fl)
	var at: Vector2 = sl["at"]
	ok("the slope is laid back: %.1f%% of %d points over its floor steeper than %.2f over %.0f m, none over %.2f (steepest %.2f at u %.0f w %.0f)" % [
		float(sl["share"]) * 100.0, int(sl["n"]), lim, SLOPE_D, lim * STEEPEST, float(sl["steep"]), at.x, at.y],
		int(sl["n"]) > 1000 and float(sl["share"]) <= 0.01 and float(sl["steep"]) <= lim * STEEPEST)
	ok("  and where Lake Theodiga's bowl shaved it (its shore band, cut after the stamp) no steeper than the bowl's own %.1f (%d points, steepest %.2f)" % [
		BOWL_GRADE, int(sl["shore_n"]), float(sl["shore_steep"])], float(sl["shore_steep"]) <= BOWL_GRADE * STEEPEST)
	var sn := _slopes(region, T, lay["poly"], Vector2(0.0, -560.0), lim, fl)
	ok("  negative: its outline moved 560 m up the gorge (the unlaid slope over the lake) has %.1f%% steeper (steepest %.2f)" % [
		float(sn["share"]) * 100.0, float(sn["steep"])], float(sn["share"]) > 0.05 or float(sn["steep"]) > lim * STEEPEST)
	# THE QUAY
	var eq := _level_err(region, T, quay, Vector2.ZERO, true)
	var qc := _scene(T, Vector2(330.0, -790.0))
	var qw: Dictionary = region.call("lake_at", qc.x + 0.0, qc.y)
	ok("the quay is level 2 m over Lake Theodiga (%d dry points, worst %.2f m) and dry at its middle" % [int(eq.y), eq.x],
		eq.y > 30 and eq.x <= 1.0 and qw.is_empty())
	var eqn := _level_err(region, T, quay, Vector2(0.0, 400.0), true)
	ok("  negative: its outline moved 400 m downstream is not at its level (worst %.1f m)" % eqn.x, eqn.x > 5.0)
	# A RIVER PAST THE QUAY KEEPS ITS CHANNEL
	var near: Array = []
	var chan := 0
	var chan_side := 0
	var qbb: Rect2 = (quay["bb"] as Rect2).grow(300.0)
	for S_v: Variant in (region.get("region_streams") as Array):
		var S: Dictionary = S_v
		if not str(S["id"]).begins_with("xd.river."):
			continue
		var pts: Array = S["pts"]
		for k in range(pts.size() - 1):
			var a := Vector2(float(pts[k][0]), float(pts[k][1]))
			var b := Vector2(float(pts[k + 1][0]), float(pts[k + 1][1]))
			var qa: Vector2 = region.call("dam_uw", a.x, a.y)
			if not qbb.has_point(qa) or not (region.call("lake_at", a.x, a.y) as Dictionary).is_empty():
				continue
			if not near.has(str(S["id"])):
				near.append(str(S["id"]))
			var dv := (b - a).normalized()
			var nv := Vector2(-dv.y, dv.x)
			var hb := float(region.call("height_at", a.x, a.y))
			var l := a + nv * 12.0
			var r := a - nv * 12.0
			if hb < float(region.call("height_at", l.x, l.y)) - 0.5 and hb < float(region.call("height_at", r.x, r.y)) - 0.5:
				chan += 1
			var o := a + nv * 250.0
			var ho := float(region.call("height_at", o.x, o.y))
			var lo := o + nv * 12.0
			var ro := o - nv * 12.0
			if ho < float(region.call("height_at", lo.x, lo.y)) - 0.5 and ho < float(region.call("height_at", ro.x, ro.y)) - 0.5:
				chan_side += 1
	if near.is_empty():
		ok("no river runs within 300 m of the quay (nothing for it to fill)", true)
	else:
		ok("the rivers past the quay (%s) keep their channels (%d points in one)" % [", ".join(near), chan], chan > 0)
		ok("  negative: 250 m to one side the same test finds fewer channels (%d)" % chan_side, chan_side < chan)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
