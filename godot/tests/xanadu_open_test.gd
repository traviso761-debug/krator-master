extends SceneTree
## The Xanadu sphere open, headless (xanadu_open.gd on krator/xa_region_ground.gd; milestone X1, the ground):
##   & <godot> --headless --path godot --script res://tests/xanadu_open_test.gd
## Each check has a negative: a fault put in on purpose that the same check must catch.
##   - the bake is present; the rings round the start are built before the first frame; Erehwon's own ground holds at its seat;
##   - no seam steps at the 16 km tiles' edges (negative: a 3 m step put on one side);
##   - water falls all the way down every river: its bed never rises downstream and the ground along it never stands above its
##     bed (negatives: a river run upstream; the bed lowered 3 m under the ground);
##   - collision under every town in the table (negative: a ray 3 km off the collision patch hits nothing);
##   - the floating origin: passing 4 km rebases, and at 400 km the eye's positions keep millimetre steps and the ground under
##     it is exact (negative: the float32 step of the same point without the origin);
##   - at most MAX_CHUNKS chunks held after a tour of jumps (negative: the chunks the tour wanted, all kept, pass the cap);
##   - no text in the world and no trimesh colliders.
## Ground looks are not judged here: GPU shots on the RTX lane are (godot/CLAUDE.md).

## On the drawn world (X1-C, 1:30 with Abora's lens: bake_drawn_ground.py) with `-- --drawn`: the same checks, but no town's
## own bake is blended in, so Erehwon's check becomes every place's: its drawn point stands on the drawn ground the bake recorded
## (negative: each place's ground read at the next place's point).
const REQUIRED := ["res://data/xanadu-ground/index.json", "res://data/xanadu-ground/wide_h.u16", "res://data/xanadu-sphere/towns.json",
	"res://xanadu_open.tscn", "res://data/erehwon-vale/erehwon/ground.json"]
const REQUIRED_DRAWN := ["res://data/xanadu-drawn/index.json", "res://data/xanadu-drawn/wide_h.u16", "res://data/xanadu-sphere/towns.json",
	"res://xanadu_open.tscn", "res://data/erehwon-vale/erehwon/ground.json"]
const MAX_CHUNKS := 640               # the nine rings hold 448 when settled; the margin is for a ring mid-move
const EsperGround := preload("res://esper/es_ground.gd")

var scene: Node3D = null
var region: RefCounted = null
var frame := 0
var fails := 0
var passes := 0
var phase := 0
var wait := 0
var t_load := 0
var town_i := 0
var col_bad: Array = []
var col_ok := 0
var tour_i := 0
var tour_max := 0
var tour_keys := {}
var drawn := false
## `--part=k/n`: the town phase takes every n-th town from the k-th, and only part 1 runs the origin and the tour. The town phase
## settles the ground 39 times over, past half an hour on a loaded machine; run every part (k = 1..n) for the whole test
var part_i := 0
var part_n := 1


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	drawn = OS.get_cmdline_user_args().has("--drawn")
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--part="):
			var kn := a.trim_prefix("--part=").split("/")
			var bad_part := kn.size() != 2 or int(kn[1]) < 1 or int(kn[0]) < 1 or int(kn[0]) > int(kn[1])
			if bad_part:
				ok("--part=k/n with 1 <= k <= n", false, a)
				quit(1)
				return
			part_i = int(kn[0]) - 1
			part_n = int(kn[1])
	var missing: Array = []
	for f: String in (REQUIRED_DRAWN if drawn else REQUIRED):
		if not FileAccess.file_exists(f):
			missing.append(f)
	ok("the %s bake, the town table and the scene are present (python openworld/xanadu-sphere/tools/%s.py)" % ["drawn world's" if drawn else "sphere's", "bake_drawn_ground" if drawn else "bake_xanadu_ground"],
		missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	t_load = Time.get_ticks_msec() - t0
	print("scene ready in %d ms" % t_load)


func _count(n: Node, out: Dictionary) -> void:
	if n is Label3D:
		out["labels"] = int(out.get("labels", 0)) + 1
	if n is CollisionShape3D and (n as CollisionShape3D).shape is ConcavePolygonShape3D:
		out["concave"] = int(out.get("concave", 0)) + 1
		# where they are: the first few nodes' paths, so a fail names its builder
		if (out.get("concave_at", []) as Array).size() < 4:
			var at: Array = out.get("concave_at", [])
			at.append(str(n.get_path()).right(110))
			out["concave_at"] = at
	for c in n.get_children():
		_count(c, out)


## the largest second difference across a line x = xe (8 m apart along z, 2 m across), and the largest at lines inside the tile
func _seam_metric(h: Callable, xe: float, z0: float, z1: float) -> Vector2:
	var seam := 0.0
	var inner := 0.0
	var z := z0
	while z < z1:
		seam = maxf(seam, absf(float(h.call(xe - 2.0, z)) - 2.0 * float(h.call(xe, z)) + float(h.call(xe + 2.0, z))))
		# lines 6 and 12 m off the edge too: a step lives on the edge alone, while a valley floor's crease running along an
		# edge (Lake Erehwon's rim valleys, 2026-12-06) bends the ground there as much as at the edge (0.35 m against 0.20 m
		# at the far lines alone)
		for d: float in [-12.0, -6.0, 6.0, 12.0, 101.0, 333.0, 777.0, -555.0]:
			inner = maxf(inner, absf(float(h.call(xe + d - 2.0, z)) - 2.0 * float(h.call(xe + d, z)) + float(h.call(xe + d + 2.0, z))))
		z += 8.0
	return Vector2(seam, inner)


func _seam_ok(m: Vector2) -> bool:
	return m.x <= maxf(1.5 * m.y, 0.25)


func _baked(sx: float, sz: float) -> bool:
	var off: Vector2 = region.get("off")
	var tsz: float = region.get("t_size")
	var t: Dictionary = region.call("_tile", int(floor((sx + off.x) / tsz)), int(floor((sz + off.y) / tsz)))
	return not t.is_empty()


func _ray_down(lx: float, lz: float, top: float) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(Vector3(lx, top, lz), Vector3(lx, top - 3000.0, lz))
	q.exclude = [(scene.get("walker") as CollisionObject3D).get_rid()]
	return scene.get_world_3d().direct_space_state.intersect_ray(q)


func _process(_dt: float) -> bool:
	frame += 1
	if scene == null:
		return false
	if region == null:
		region = scene.get("region")
		if region == null:
			return false
	if frame > 40000:
		print("FAIL timed out in phase %d" % phase)
		quit(1)
		return true
	if phase == 0 and frame == 4:
		_phase_start()
		phase = 1
	elif phase == 1:
		_phase_seams_rivers()
		scene.set("walk_mode", false)
		phase = 2
		town_i = part_i
		wait = 0
	elif phase == 2:
		_phase_towns()
	elif phase == 3:
		_phase_origin()
	elif phase == 4:
		_phase_tour()
	elif phase == 5:
		print("xanadu_open_test: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _phase_start() -> void:
	var st: Dictionary = region.get("stats")
	ok("the rings round the start are built before the first frame (%d ms load)" % t_load, bool(region.call("is_settled")) and int(st.get("ground_chunks", 0)) >= 300,
		"%d chunks, %d tris, settled in %s ms" % [int(st.get("ground_chunks", 0)), int(st.get("ground_tris", 0)), str((scene.get("metrics") as Dictionary).get("ground_settle_ms", -1))])
	ok("the load is under 34 s", t_load < 34000, "%d ms" % t_load)
	if drawn:
		_drawn_places()
	else:
		_erehwon_own()
	var cnt := {}
	_count(scene, cnt)
	ok("no text in the world and no trimesh colliders", int(cnt.get("labels", 0)) == 0 and int(cnt.get("concave", 0)) == 0, str(cnt))
	var w: CharacterBody3D = scene.get("walker")
	var lh: float = scene.call("height_at", w.global_position.x, w.global_position.z)
	ok("the walker stands on the ground at the start", absf(w.global_position.y - lh) < 3.0, "walker y %.2f, ground %.2f" % [w.global_position.y, lh])


## the drawn world: every place's drawn point stands on the ground the bake recorded for it (the rubble's 1.2 m and the
## bicubic allowed); negative: each place's recorded ground read at the next place's point
func _drawn_places() -> void:
	var tw: Dictionary = (region.get("idx") as Dictionary).get("towns", {})
	var off: Vector2 = region.get("off")
	var ids: Array = tw.keys()
	var bad: Array = []
	var regraded: Array = []
	var cuts: Array = region.get("town_cuts")
	var neg := 0
	var n := 0
	for q in range(ids.size()):
		var v: Array = tw[ids[q]]
		var sx := float(v[0]) - off.x
		var sz := float(v[1]) - off.y
		if not _baked(sx, sz):
			continue
		n += 1
		var h: float = region.call("height_at", sx, sz)
		# the bake reads its tiles bilinear, the region bicubic: on a steep bank (a river's, 0.45) they part by a few metres,
		# so a recorded ground inside the range the ground takes 8 m round the point passes too
		var lo := h
		var hi := h
		for o: Vector2 in [Vector2(8, 0), Vector2(-8, 0), Vector2(0, 8), Vector2(0, -8)]:
			var ho: float = region.call("height_at", sx + o.x, sz + o.y)
			lo = minf(lo, ho)
			hi = maxf(hi, ho)
		if absf(h - float(v[2])) > 2.0 and not (float(v[2]) > lo - 0.5 and float(v[2]) < hi + 0.5):
			# a town whose own cut regrades the ground under its pin (Gihon's terrace, the Beacon's pad): the bake is what this
			# check is about, so the point is read again with the cuts off. It is named in the detail with how far it moved
			region.set("town_cuts", [])
			var h0: float = region.call("height_at", sx, sz)
			region.set("town_cuts", cuts)
			if absf(h0 - float(v[2])) <= 2.0 and absf(h0 - h) > 0.01:
				regraded.append("%s %+.1f" % [str(ids[q]), h - h0])
			else:
				bad.append("%s %.1f vs %.1f (%.1f with the cuts off)" % [str(ids[q]), h, float(v[2]), h0])
		var v2: Array = tw[ids[(q + 1) % ids.size()]]
		if absf(float(region.call("height_at", float(v2[0]) - off.x, float(v2[1]) - off.y)) - float(v[2])) > 2.0:
			neg += 1
	ok("every place's drawn point stands on its recorded drawn ground", n >= 20 and bad.is_empty(),
		"%d places on the tiles; %s" % [n, "; ".join(bad.slice(0, 5)) if not bad.is_empty() else "all within 2 m"] + (
			"; regraded by a town's cut: " + ", ".join(regraded) if not regraded.is_empty() else ""))
	ok("negative: each place's ground read at the next place's point is off (the check catches it)", neg > n / 2, "%d of %d" % [neg, n])
	ok("the scene's town table is at the drawn points", (scene.get("towns_table") as Array).size() == ids.size(), "%d places" % (scene.get("towns_table") as Array).size())
	_drawn_trails()
	_drawn_terraces()


## the terraces reach the ground's chunks: some chunk round the start carries CUSTOM2 with weights over 0.5 (the bake's
## t_I_J_t.z through eh_region_ground.gd); negative: no chunk without the flag in its surface format carries any
func _drawn_terraces() -> void:
	var with_c2 := 0
	var strong := 0
	var chunks := 0
	var stray := 0
	for mi_v: Node in scene.find_children("L*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		if mi.mesh == null or not (mi.mesh is ArrayMesh) or (mi.mesh as ArrayMesh).get_surface_count() == 0:
			continue
		chunks += 1
		var am := mi.mesh as ArrayMesh
		var fmt := am.surface_get_format(0)
		var has := (fmt & Mesh.ARRAY_FORMAT_CUSTOM2) != 0
		var a := am.surface_get_arrays(0)
		if a[Mesh.ARRAY_CUSTOM2] == null or (a[Mesh.ARRAY_CUSTOM2] as PackedFloat32Array).is_empty():
			continue
		if not has:
			stray += 1
			continue
		with_c2 += 1
		var tr: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM2]
		for q in range(0, tr.size(), 4):
			if tr[q] > 0.5:
				strong += 1
	ok("the terraces reach the ground's chunks (CUSTOM2 weights over 0.5)", with_c2 > 0 and strong > 0,
		"%d of %d chunks carry CUSTOM2, %d vertices over 0.5" % [with_c2, chunks, strong])
	ok("negative: no chunk carries weights its surface format leaves out", stray == 0, "%d" % stray)


## the drawn world's trails: drawn (a tread and the bridges' decks under the anchor), the tread on its bench (the ground
## under the points off the bridges within 1 m of the profile, p95), and every bridge on posts; negative: the profiles 3 m high
func _drawn_trails() -> void:
	var trails: Array = (region.get("idx") as Dictionary).get("trails", [])
	var mt: Dictionary = (scene.get("metrics") as Dictionary).get("trails", {})
	var off: Vector2 = region.get("off")
	var n := 0
	var offs: Array = []
	var neg := 0
	var worst_at: Array = []
	for tr_v: Variant in trails:
		for p_v: Variant in ((tr_v as Dictionary)["pts"] as Array):
			var p: Array = p_v
			var sx := float(p[0]) - off.x
			var sz := float(p[1]) - off.y
			if not _baked(sx, sz):
				continue
			var g: float = region.call("height_at", sx, sz)
			if g < float(p[2]) - 1.0:
				continue                                 # a bridge's span
			n += 1
			offs.append(absf(g - float(p[2])))
			if absf(g - float(p[2])) > 3.0 and worst_at.size() < 6:
				worst_at.append("%s (%.0f, %.0f) %+.1f" % [str((tr_v as Dictionary).get("id", "?")), sx, sz, g - float(p[2])])
			if absf(g - float(p[2]) - 3.0) > 1.0:
				neg += 1
	offs.sort()
	var p95: float = offs[int(offs.size() * 0.95)] if not offs.is_empty() else 99.0
	var tread := scene.find_child("TrailTread", true, false) as MeshInstance3D
	var decks := scene.find_child("TrailBridges", true, false) as MeshInstance3D
	# (the corridor's two, and Abora's trail, laid at run time: xanadu_open.gd)
	ok("the trails are drawn: a tread, and every bridge on posts", trails.size() >= 2 and tread != null and tread.mesh != null
		and int(mt.get("posts", 0)) >= 2 * int(mt.get("bridges", 0)) and (int(mt.get("bridges", 0)) == 0 or decks != null), str(mt))
	ok("the trails lie on their benches (the ground within 1 m of the profile, p95, off the bridges; a 16 m cell on a 0.14 grade)", n > 500 and p95 < 1.0, "%d points, p95 %.2f m; off over 3 m: %s" % [n, p95, ", ".join(worst_at)])
	ok("negative: the profiles 3 m high are off the ground (the check catches it)", neg > n / 2, "%d of %d" % [neg, n])


func _erehwon_own() -> void:
	var g: RefCounted = EsperGround.new()
	g.set("data_dir", "res://data/erehwon-vale/erehwon/")
	var er_own := -9999.0
	if bool(g.call("load_data")):
		er_own = g.call("height_at", 0.0, 0.0)
	var er_h: float = region.call("height_at", 0.0, 0.0)
	ok("Erehwon's seat stands on Erehwon's own bake", absf(er_h - er_own) < 0.05, "%.2f m, the station's %.2f m" % [er_h, er_own])
	var er_far: float = region.call("height_at", 0.0, 0.0) - float(region.call("far_at", 0.0, 0.0))
	print("  (the region's own ground under the seat differs from the station's by %.1f m: the blend carries it)" % er_far)


func _phase_seams_rivers() -> void:
	# THE SEAMS: the tile edges nearest the start (x = 16 km multiples in the sphere's frame), 6 km of each
	var off: Vector2 = region.get("off")
	var tsz: float = region.get("t_size")
	var hf := func(x: float, z: float) -> float: return float(region.call("height_at", x, z))
	var worst := Vector2.ZERO
	var bad := 0
	var lines := 0
	for k in range(-2, 3):
		var xe := (floorf(off.x / tsz) + k) * tsz - off.x
		if not (_baked(xe - 10.0, 0.0) and _baked(xe + 10.0, 0.0)):
			continue
		var m := _seam_metric(hf, xe, -3000.0, 3000.0)
		lines += 1
		if not _seam_ok(m):
			bad += 1
		if m.x > worst.x:
			worst = m
	# and an edge in z
	var ze := floorf(off.y / tsz) * tsz - off.y
	var hz := func(x: float, z: float) -> float: return float(region.call("height_at", z, x))
	if _baked(0.0, ze - 10.0) and _baked(0.0, ze + 10.0):
		var mz := _seam_metric(hz, ze, -3000.0, 3000.0)
		lines += 1
		if not _seam_ok(mz):
			bad += 1
		if mz.x > worst.x:
			worst = mz
	ok("no seam steps at the tiles' edges", lines >= 2 and bad == 0,
		"%d edges, 6 km each; worst second difference %.3f m at the edge, %.3f m inside" % [lines, worst.x, worst.y])
	var xe0 := floorf(off.x / tsz) * tsz - off.x
	var stepped := func(x: float, z: float) -> float: return float(region.call("height_at", x, z)) + (3.0 if x > xe0 else 0.0)
	var mn := _seam_metric(stepped, xe0, -3000.0, 3000.0)
	ok("negative: a 3 m step put on one side of a tile edge is caught", not _seam_ok(mn), "%.3f m at the edge, %.3f m inside" % [mn.x, mn.y])
	# THE RIVERS: water falls all the way down each (its bed never rises; the ground never stands above its bed, 1 m)
	var rivers: Array = (region.get("idx") as Dictionary).get("rivers", [])
	var checked := 0
	var faults: Array = []
	var samples := 0
	var neg_rise := 0
	var neg_above := 0
	for r_v: Variant in rivers:
		var r: Dictionary = r_v
		var pts: Array = r["pts"]
		var bed: Array = r["bed"]
		var rises := 0
		var above := 0
		var n := 0
		var above_low := 0
		for k in range(pts.size()):
			if k > 0 and float(bed[k]) > float(bed[k - 1]) + 1e-4:
				rises += 1
			if k > 0 and float(bed[pts.size() - 1 - k]) > float(bed[pts.size() - k]) + 1e-4:
				neg_rise += 1
			var sx := float((pts[k] as Array)[0]) - off.x
			var sz := float((pts[k] as Array)[1]) - off.y
			if not _baked(sx, sz):
				continue
			# the baked tiles' own ground (_region_h, sphere frame): the runtime's cuts (krator/xa_region_ground.gd carve_rivers,
			# _meander_rivers, the Theodiga fill, the dam) re-lay and re-carve the rivers, which tests/xanadu_rivers_test.gd checks
			var ro: Vector2 = region.get("off")
			var gh: float = region.call("_region_h", sx + ro.x, sz + ro.y, 0, null)
			n += 1
			if gh > float(bed[k]) + 1.0:
				above += 1
			if gh > float(bed[k]) - 3.0 + 1.0:
				above_low += 1
		if n == 0:
			continue
		checked += 1
		samples += n
		neg_above += above_low
		if rises > 0 or above > 0:
			faults.append("%s: %d rises, %d of %d above" % [str(r["name"]), rises, above, n])
	ok("water falls all the way down every river in the baked tiles", checked >= 3 and faults.is_empty(),
		"%d rivers, %d samples; %s" % [checked, samples, "; ".join(faults.slice(0, 4)) if not faults.is_empty() else "no faults"])
	ok("negative: the rivers run upstream rise, and a bed lowered 3 m lies under the ground (both caught)", neg_rise > 0 and neg_above > samples / 4,
		"%d rises, %d of %d samples above" % [neg_rise, neg_above, samples])


func _phase_towns() -> void:
	var towns: Array = scene.get("towns_table")
	if town_i >= towns.size():
		var due := ceili(float(towns.size() - part_i) / float(part_n))
		ok("collision under every town in the table", col_ok == due and towns.size() >= 30,
			"%d of %d (part %d of %d, %d towns); %s" % [col_ok, due, part_i + 1, part_n, towns.size(), "; ".join(col_bad.slice(0, 5)) if not col_bad.is_empty() else "all hit"])
		phase = 3 if part_i == 0 else 5
		wait = 0
		return
	var r: Dictionary = towns[town_i]
	if wait == 0:
		scene.call("jump_to", float(r["sx"]), float(r["sz"]), 150.0)
	wait += 1
	if wait < 3:
		return
	var o: Vector2 = region.get("origin")
	var lx := float(r["sx"]) - o.x
	var lz := float(r["sz"]) - o.y
	var gy: float = region.call("height_at", float(r["sx"]), float(r["sz"]))
	var hit := _ray_down(lx, lz, gy + 500.0)
	if hit.is_empty() or absf((hit["position"] as Vector3).y - gy) > 1.0:
		col_bad.append("%s: %s" % [str(r["id"]), "no hit" if hit.is_empty() else "hit %.1f, ground %.1f" % [(hit["position"] as Vector3).y, gy]])
	else:
		col_ok += 1
	if town_i == part_i:
		var miss := _ray_down(lx + 3000.0, lz, gy + 3000.0)
		ok("negative: a ray 3 km off the collision patch hits nothing (the check can fail)", miss.is_empty(), str(miss.get("position", "none")))
	town_i += part_n
	wait = 0


func _f32_step(v: float) -> float:
	var a := PackedFloat32Array([absf(v)])
	var b := PackedFloat32Array([absf(v) + 0.0001])
	var s := 0.0001
	while b[0] == a[0]:
		s *= 2.0
		b[0] = absf(v) + s
	return b[0] - a[0]


func _phase_origin() -> void:
	var cam: Camera3D = scene.get("cam")
	if wait == 0:
		# back to the start, then fly the eye 4.1 km east in the local frame: the next frame must rebase
		scene.call("jump_to", 0.0, 60.0, 150.0)
		var o0: Vector2 = region.get("origin")
		set_meta("rb0", int(region.get("rebases")))
		# (3 km up: clear of any ground there, or the camera's ground clamp moves it, as on Lake Erehwon's south rim at 1:20)
		cam.global_position = Vector3(4100.0, 3000.0, cam.global_position.z)
		set_meta("eye_scene", (region.call("local_to_scene", cam.global_position) as Vector3))
		set_meta("o0", o0)
	wait += 1
	if wait == 3:
		var es: Vector3 = get_meta("eye_scene")
		var now: Vector3 = region.call("local_to_scene", cam.global_position)
		ok("passing 4 km from the origin rebases, and the eye keeps its place in the world",
			int(region.get("rebases")) > int(get_meta("rb0")) and absf(cam.global_position.x) < 4000.0 and now.distance_to(es) < 0.001,
			"rebases %d -> %d, eye local x %.1f, moved in the world %.4f m" % [int(get_meta("rb0")), int(region.get("rebases")), cam.global_position.x, now.distance_to(es)])
		var anc: Node3D = scene.get("anchor")
		var o: Vector2 = region.get("origin")
		ok("the anchor sits exactly at -origin (whole multiples of 64 m)", anc.position == Vector3(-o.x, 0.0, -o.y) and fmod(o.x, 64.0) == 0.0 and fmod(o.y, 64.0) == 0.0, str(o))
		# 400 km east of Erehwon
		scene.call("jump_to", 400000.0, 0.0, 2.0)
	if wait == 8:
		var o2: Vector2 = region.get("origin")
		var lp: Vector3 = cam.global_position
		var sp: Vector3 = region.call("local_to_scene", lp)
		var step_local := maxf(_f32_step(lp.x), _f32_step(lp.z))
		var gy: float = region.call("height_at", sp.x, sp.z)
		var lh: float = scene.call("height_at", lp.x, lp.z)
		var hit := _ray_down(lp.x, lp.z, gy + 200.0)
		var hy := (hit["position"] as Vector3).y if not hit.is_empty() else -99999.0
		ok("at 400 km the eye is near the local zero, its float32 steps under a millimetre, the ground under it exact",
			absf(sp.x - 400000.0) < 1.0 and absf(lp.x) < 4000.0 and absf(lp.z) < 4000.0 and step_local <= 0.001 and absf(lh - gy) < 1e-6 and absf(hy - gy) < 0.25,
			"origin %s, eye local %.2f,%.2f (f32 step %.5f m); ground %.3f, local sampler %.3f, collision hit %.3f" % [str(o2), lp.x, lp.z, step_local, gy, lh, hy])
		var step_far := _f32_step(sp.x)
		ok("negative: the same point held in the scene frame steps by %.3f m in float32 (the check catches it)" % step_far, step_far > 0.001, "")
		phase = 4
		wait = 0
		tour_i = 0


## a tour of jumps round the lake box and out: the chunks held stay under the cap (the rings let the far ones go)
func _phase_tour() -> void:
	var stops := [[0.0, 60.0], [-60000.0, 20000.0], [-120000.0, -40000.0], [30000.0, -90000.0], [400000.0, 0.0], [0.0, 60.0]]
	if tour_i >= stops.size():
		ok("at most %d chunks held after the tour" % MAX_CHUNKS, tour_max <= MAX_CHUNKS, "most held %d" % tour_max)
		ok("negative: the tour's chunks all kept would pass the cap (the check catches it)", tour_keys.size() > MAX_CHUNKS, "%d distinct" % tour_keys.size())
		phase = 5
		return
	if wait == 0:
		var s: Array = stops[tour_i]
		scene.call("jump_to", float(s[0]), float(s[1]), 120.0)
	wait += 1
	if wait < 20:
		return
	var ch: Dictionary = region.get("chunks")
	var held := 0
	for k_v: Variant in ch.keys():
		var c: Dictionary = ch[k_v]
		if c.get("node") != null:
			held += 1
		tour_keys[k_v] = true
	tour_max = maxi(tour_max, maxi(held, ch.size()))
	print("  tour stop %d: %d chunks held (%d keys)" % [tour_i, held, ch.size()])
	tour_i += 1
	wait = 0
