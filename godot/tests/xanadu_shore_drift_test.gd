extends SceneTree
## THE SHORE STAYS PUT (the owner, 2026-12-13, flying along Lake Erehwon's shore by Sanles-Sī: "shoreline/water level also moves
## up and down as you move the camera along the shore"). Headless, on the drawn Xanadu sphere:
##   & <godot> --headless --path <abs godot> --script res://tests/xanadu_shore_drift_test.gd '--' --drawn --no-grass --no-flora --no-life
## The drawn ground is rebuilt here as the GPU draws it: for each eye, the ring that holds a point (krator/eh_region_ground.gd
## _plan's squares), that ring's chunk (_chunk_arrays), its triangle (the flatter diagonal), each corner moved by the geomorph
## as es_ground.gdshader moves it (CUSTOM3.x by the smoothstep of the eye's Chebyshev distance) and the chunk's drop
## (level_drop). The shore is traced on the true ground (height_at, the 4 m level) round Sanles-Sī, and the eye flown along it.
## For each shore point: where along its slope the drawn ground meets the lake's level, for every eye; the spread is the drift.
## Checks, each with a negative:
##   - while the eye flies 4.8 km along the shore, the shoreline's drift (p90 and mean over the shore points), the drawn
##     ground's vertical travel at the waterline (worst point) and a point's travel on screen (mean px) are each a set
##     fraction of the before's (P90_FRAC, MEAN_FRAC, VERT_FRAC, PX_FRAC), and the mean drift is under MEAN_MAX m
##     (negative: the before, the morph onto each ring's own surface and no shore band, morph_parent and shore_band off,
##     drifts by more than BEFORE_P90 m at p90: the owner's complaint, measured)
##   The residual is the shoreline's shape below a coarse ring's cell (the 4 m level's rubble, cuts finer than the cell, a
##   shelf just under the level where the nearest crossing flips): a coarse ring cannot draw it, and it is under 2 px.
##   - the water itself does not move: every lake node holds its height when the water is re-scanned along the shore
## --shore-csv=<path> writes each shore point's drawn waterline per eye (the plot's data); --shore-parts measures the two
## halves of the fix alone too (the morph's target, the band).

const TOWN := "xl.boatyard"
const SHORE_HALF := 2400.0           # metres of shore traced each way from the town
const SHORE_STEP := 40.0             # the shore polyline's step
const P_EVERY := 3                   # every 3rd shore vertex is a measured point (120 m apart)
const EYE_EVERY := 1                 # every shore vertex (40 m apart) is an eye
const EYE_OUT := 120.0               # the eye flies this far out over the water
const SEARCH := 400.0                # metres along the slope searched for the drawn waterline
const P90_FRAC := 0.7                # the shoreline's p90 drift, a fraction of the before's
const MEAN_FRAC := 0.75              # its mean drift
const VERT_FRAC := 0.6               # the drawn ground's worst vertical travel at the waterline
const PX_FRAC := 0.8                 # a point's mean travel on screen
const MEAN_MAX := 2.5                # metres, the mean drift
const BEFORE_P90 := 3.5              # metres: the before drifts by more (the negative; 4.4 on the baked land, 4.0 on the natural one)
const PX_RAD := 1.0471976 / 1080.0   # a pixel of a 60 degree view 1080 px high, radians

var scene: Node3D = null
var region: RefCounted = null
var frame := 0
var fails := 0
var passes := 0
var _chunks := {}
var _variant := "now"
var _build_us := 0
var _builds := 0
var level := 0.0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func smooth(e0: float, e1: float, x: float) -> float:
	var t := clampf((x - e0) / (e1 - e0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


## the level whose ring draws (x, z) for an eye (eh_region_ground.gd _plan: the finest ring whose square holds it)
func ring_level(p: Vector2, eye: Vector2) -> int:
	var LC: Array = region.LEVEL_CELLS
	for lv in range(LC.size()):
		var pm: float = float(region.call("chunk_m", lv)) * 2.0
		var ctr := Vector2(round(eye.x / pm) * pm, round(eye.y / pm) * pm)
		var E := 2.0 * pm
		if p.x >= ctr.x - E and p.x < ctr.x + E and p.y >= ctr.y - E and p.y < ctr.y + E:
			return lv
	return LC.size() - 1


func chunk(lv: int, ci: int, cj: int) -> Array:
	var k := "%d_%d_%d_%s" % [lv, ci, cj, _variant]
	if not _chunks.has(k):
		var t0 := Time.get_ticks_usec()
		_chunks[k] = region.call("_chunk_arrays", lv, ci, cj)
		_build_us += Time.get_ticks_usec() - t0
		_builds += 1
	return _chunks[k]


func drop(lv: int) -> float:
	if region.has_method("level_drop"):
		return float(region.call("level_drop", lv))
	return -0.015 * float(region.LEVEL_CELLS[lv]) if lv > 0 else 0.0


## the ground the GPU draws at (x, z) for an eye at (ex, ez) (scene frame)
func drawn_h(p: Vector2, eye: Vector2) -> float:
	var lv := ring_level(p, eye)
	var cell: float = region.LEVEL_CELLS[lv]
	var cm := cell * 64.0
	var ci := floori(p.x / cm)
	var cj := floori(p.y / cm)
	var arr := chunk(lv, ci, cj)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var MOv: Variant = arr[Mesh.ARRAY_CUSTOM3]
	var fx := (p.x - ci * cm) / cell
	var fz := (p.y - cj * cm) / cell
	var i := clampi(floori(fx), 0, 63)
	var j := clampi(floori(fz), 0, 63)
	var tx := fx - i
	var tz := fz - j
	var ks := [j * 65 + i, j * 65 + i + 1, (j + 1) * 65 + i, (j + 1) * 65 + i + 1]
	var y := []
	for k: int in ks:
		var h := V[k].y
		if MOv != null:
			var mo: PackedFloat32Array = MOv
			var ring_e := 256.0 * mo[k * 4 + 1]
			var dc := maxf(absf(ci * cm + V[k].x - eye.x), absf(cj * cm + V[k].z - eye.y))
			h += mo[k * 4] * smooth(0.655 * ring_e, 0.725 * ring_e, dc)
		y.append(h)
	var a: float = y[0]
	var b: float = y[1]
	var c: float = y[2]
	var d: float = y[3]
	var hh: float
	if absf(V[ks[1]].y - V[ks[2]].y) > absf(V[ks[0]].y - V[ks[3]].y):
		hh = (a + (b - a) * tx + (d - b) * tz) if tx >= tz else (a + (d - c) * tx + (c - a) * tz)
	else:
		hh = (a + (b - a) * tx + (c - a) * tz) if tx + tz <= 1.0 else (d + (c - d) * (1.0 - tx) + (b - d) * (1.0 - tz))
	return hh + drop(lv)


func true_h(p: Vector2) -> float:
	return float(region.call("height_at", p.x, p.y))


func grad(p: Vector2) -> Vector2:
	var e := 8.0
	return Vector2(true_h(p + Vector2(e, 0)) - true_h(p - Vector2(e, 0)), true_h(p + Vector2(0, e)) - true_h(p - Vector2(0, e))) / (2.0 * e)


## the waterline on the true ground near p: along the slope, by bisection
func to_shore(p: Vector2) -> Vector2:
	var g := grad(p)
	if g.length() < 1e-4:
		return Vector2(INF, INF)
	var n := g.normalized()
	var lo := -200.0
	var hi := 200.0
	if true_h(p + n * lo) > level or true_h(p + n * hi) < level:
		return Vector2(INF, INF)
	for _q in range(30):
		var m := (lo + hi) * 0.5
		if true_h(p + n * m) < level:
			lo = m
		else:
			hi = m
	return p + n * (lo + hi) * 0.5


## the shore traced from the town both ways
func trace_shore(start: Vector2) -> Array:
	var s0 := to_shore(start)
	if s0.x == INF:
		return []
	var pts: Array = [s0]
	for dir: float in [1.0, -1.0]:
		var p := s0
		var steps := int(SHORE_HALF / SHORE_STEP)
		for _q in range(steps):
			var n := grad(p).normalized()
			var t := Vector2(-n.y, n.x) * dir
			var q := to_shore(p + t * SHORE_STEP)
			if q.x == INF:
				break
			p = q
			if dir > 0.0:
				pts.append(p)
			else:
				pts.push_front(p)
	return pts


## where along p's slope the drawn ground meets the level for an eye: metres uphill (+) or down (-) of the true waterline
func drawn_shore(p: Vector2, n: Vector2, eye: Vector2) -> float:
	# the crossing nearest p: walk out both ways in 2 m steps until the drawn ground changes side
	var s0 := drawn_h(p, eye) - level
	var step := 2.0
	var t := step
	while t <= SEARCH:
		for sg: float in [1.0, -1.0]:
			var s1 := drawn_h(p + n * (t * sg), eye) - level
			if (s1 > 0.0) != (s0 > 0.0):
				# refine between t - step and t
				var a := (t - step) * sg
				var b := t * sg
				for _q in range(12):
					var m := (a + b) * 0.5
					var sm := drawn_h(p + n * m, eye) - level
					if (sm > 0.0) == (s0 > 0.0):
						a = m
					else:
						b = m
				return (a + b) * 0.5
		t += step
	return NAN


func measure(shore: Array, label: String, csv: FileAccess) -> Array:
	_chunks.clear()
	_build_us = 0
	_builds = 0
	var eyes: Array = []
	for k in range(0, shore.size(), EYE_EVERY):
		var p: Vector2 = shore[k]
		eyes.append(p - grad(p).normalized() * EYE_OUT)
		if label == "now" and k % 12 == 0 and OS.get_cmdline_user_args().has("--shore-eyes"):
			print("    eye %d: (%.1f, %.1f) over the shore vertex (%.1f, %.1f)" % [k, eyes[-1].x, eyes[-1].y, p.x, p.y])
	var worst := 0.0
	var worst_h := 0.0
	var worst_at := Vector2.ZERO
	var sum := 0.0
	var npts := 0
	var spreads: Array[float] = []
	var px_tots: Array[float] = []
	var px_max := 0.0
	for k in range(0, shore.size(), P_EVERY):
		var p: Vector2 = shore[k]
		var n := grad(p).normalized()
		var lo := INF
		var hi := -INF
		var hlo := INF
		var hhi := -INF
		var row := PackedStringArray()
		var s_prev := NAN
		var px_tot := 0.0
		for e: Vector2 in eyes:
			var s := drawn_shore(p, n, e)
			# the waterline's motion on the screen: its step since the last eye over its distance, in pixels (PX_RAD a pixel)
			if not is_nan(s) and not is_nan(s_prev):
				var step_px := absf(s - s_prev) / maxf(e.distance_to(p), 50.0) / PX_RAD
				px_tot += step_px
				px_max = maxf(px_max, step_px)
			s_prev = s
			var hv := drawn_h(p, e) - true_h(p)
			hlo = minf(hlo, hv)
			hhi = maxf(hhi, hv)
			row.append("%.2f" % s)
			if is_nan(s):
				continue
			lo = minf(lo, s)
			hi = maxf(hi, s)
		var spread := hi - lo if hi >= lo else 0.0
		spreads.append(spread)
		px_tots.append(px_tot)
		if csv != null:
			csv.store_line("%s,%d,%.1f,%.1f,%s" % [label, k, p.x, p.y, ",".join(row)])
		sum += spread
		npts += 1
		if spread > worst:
			worst = spread
			worst_at = p
		worst_h = maxf(worst_h, hhi - hlo)
	spreads.sort()
	var p90: float = spreads[int(spreads.size() * 0.9)] if spreads.size() > 0 else 0.0
	var px_sum := 0.0
	for v: float in px_tots:
		px_sum += v
	px_tots.sort()
	var px_worst: float = px_tots[px_tots.size() - 1] if px_tots.size() > 0 else 0.0
	print("  %s: %d shore points x %d eyes; shoreline drift worst %.1f m (at %.0f, %.0f), 90th percentile %.1f m, mean %.1f m; drawn height at the waterline moves up to %.2f m; on the screen (1080 px a 60 degree view) the waterline travels %.1f px a point over the flight (worst %.1f px), its biggest step %.2f px; %d shore chunks built, %.0f ms each" % [label, npts, eyes.size(), worst, worst_at.x, worst_at.y, p90, sum / maxf(1.0, float(npts)), worst_h, px_sum / maxf(1.0, float(npts)), px_worst, px_max, _builds, _build_us / 1000.0 / maxf(1.0, float(_builds))])
	if OS.get_cmdline_user_args().has("--shore-debug"):
		# the worst points by height: per eye, its distance, the ring and the drawn height less the true
		var cand: Array = []
		for k in range(0, shore.size(), P_EVERY):
			var p: Vector2 = shore[k]
			var lo := INF
			var hi := -INF
			for e: Vector2 in eyes:
				var hv := drawn_h(p, e) - true_h(p)
				lo = minf(lo, hv)
				hi = maxf(hi, hv)
			cand.append([hi - lo, k])
		cand.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
		for c_v: Variant in cand.slice(0, 3):
			var k: int = (c_v as Array)[1]
			var p: Vector2 = shore[k]
			var line := PackedStringArray()
			var last_lv := -1
			for ei in range(eyes.size()):
				var e: Vector2 = eyes[ei]
				var lv := ring_level(p, e)
				if lv != last_lv or ei % 8 == 0:
					line.append("e%d d%.0f L%d %+.2f" % [ei, maxf(absf(p.x - e.x), absf(p.y - e.y)), lv, drawn_h(p, e) - true_h(p)])
					last_lv = lv
			print("    point %d (%.0f, %.0f) true %.2f slope %.3f: %s" % [k, p.x, p.y, true_h(p), grad(p).length(), " | ".join(line)])
			var fl := PackedStringArray()
			for lv in range(6):
				fl.append("L%d %+.2f" % [lv, float(region.call("level_h", p.x, p.y, lv)) - true_h(p)])
			var nn := grad(p).normalized()
			var prof := PackedStringArray()
			for t in range(-24, 25, 4):
				prof.append("%+.1f" % (true_h(p + nn * t) - level))
			print("      the levels' own function at it: %s; the true ground across it (-24..24 m, 4 m): %s" % [" ".join(fl), " ".join(prof)])
	if OS.get_cmdline_user_args().has("--shore-debug") and label == "now":
		var t0 := Time.get_ticks_usec()
		var acc := 0.0
		for q in range(4000):
			acc += true_h(shore[q % shore.size()] + Vector2(q % 7, q % 11))
		print("    height_at near the shore: %.1f us a call" % ((Time.get_ticks_usec() - t0) / 4000.0))
	return [worst, worst_h, sum / maxf(1.0, float(npts)), px_sum / maxf(1.0, float(npts)), px_worst, px_max, p90]


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 5:
		return false
	region = scene.get("region")
	if region == null:
		ok("the Xanadu region loaded", false)
		return _end()
	var r: Dictionary = scene.call("town_record", TOWN)
	if r.is_empty():
		ok("the town %s is on the map" % TOWN, false)
		return _end()
	var town := Vector2(float(r["sx"]), float(r["sz"]))
	# the lake's level: its water just off the town
	level = -520.01
	for rr: float in [200.0, 400.0, 800.0]:
		for a: int in range(0, 360, 30):
			var q: Vector2 = town + Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a))) * rr
			var L: Dictionary = region.call("lake_at", q.x, q.y)
			if not L.is_empty():
				level = float(L["level"])
	var shore := trace_shore(town)
	ok("the shore round %s traced (%d points, the lake at %.2f m)" % [TOWN, shore.size(), level], shore.size() > 40)
	if shore.size() <= 40:
		return _end()
	var csv: FileAccess = null
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shore-csv="):
			csv = FileAccess.open(a.get_slice("=", 1), FileAccess.WRITE)
	var has_band := region.get("shore_band") != null and region.get("morph_parent") != null
	var after: Array = measure(shore, "now", csv)
	var km := shore.size() * SHORE_STEP / 1000.0
	ok("the shoreline drifts %.1f m on average as the eye flies %.1f km along it (under %.1f m)" % [after[2], km, MEAN_MAX], after[2] < MEAN_MAX)
	if has_band:
		var full := OS.get_cmdline_user_args().has("--shore-parts")
		for v: Array in ([[false, false, "before"]] + ([[true, false, "morph-only"], [false, true, "band-only"]] if full else [])):
			region.set("morph_parent", v[0])
			region.set("shore_band", v[1])
			_variant = v[2]
			var m: Array = measure(shore, v[2], csv)
			if v[2] == "before":
				ok("  negative: the before (the morph onto its own ring, no shore band) drifts by %.1f m at p90 (over %.1f m)" % [m[6], BEFORE_P90], m[6] > BEFORE_P90)
				ok("the shoreline p90 drift is %.1f m, the before %.1f m (under %.0f%%)" % [after[6], m[6], P90_FRAC * 100.0], after[6] < P90_FRAC * m[6])
				ok("the shoreline mean drift is %.1f m, the before %.1f m (under %.0f%%)" % [after[2], m[2], MEAN_FRAC * 100.0], after[2] < MEAN_FRAC * m[2])
				ok("the drawn ground at the waterline moves %.2f m at worst, the before %.2f m (under %.0f%%)" % [after[1], m[1], VERT_FRAC * 100.0], after[1] < VERT_FRAC * m[1])
				ok("a shore point travels %.2f px on screen on average, the before %.2f px (under %.0f%%)" % [after[3], m[3], PX_FRAC * 100.0], after[3] < PX_FRAC * m[3])
		region.set("morph_parent", true)
		region.set("shore_band", true)
		_variant = "now"
	else:
		ok("  negative: this region has no shore band (the before)", false)
	if csv != null:
		csv.close()
	# the water: every lake node's height, before and after a re-scan 2 km along the shore
	var wn: Node3D = region.get("water_node")
	var ys := {}
	for c: Node in wn.get_children():
		if c is Node3D:
			ys[c.name] = (c as Node3D).global_position.y
	var far_eye: Vector2 = shore[shore.size() - 1]
	region.set("_last_water", Vector2(INF, INF))
	region.call("_update_water", Vector3(far_eye.x, level + 150.0, far_eye.y))
	var moved := 0
	var kept := 0
	for c2: Node in wn.get_children():
		if c2 is Node3D and ys.has(c2.name) and not c2.is_queued_for_deletion():
			kept += 1
			if absf((c2 as Node3D).global_position.y - float(ys[c2.name])) > 0.001:
				moved += 1
	ok("the lake's water holds its height when the water is re-scanned along the shore (%d nodes kept, %d moved)" % [kept, moved], kept > 0 and moved == 0)
	return _end()


func _end() -> bool:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
