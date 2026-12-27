extends SceneTree
## OIDONG VALLEY'S AND THE HIGH RIFT'S FLORA IN THE OPEN WORLD (xanadu/xa_oh.gd; the owner, 2026-12-10: "plant that next").
## Headless, on the drawn Xanadu sphere at 1:20:
##   & <godot> --headless --path godot --script res://tests/xanadu_oh_flora_test.gd '--' --drawn --no-grass --no-strongbow --no-oh
## Checks, each with a negative:
##   - the library is built on a worker and merged in under 20 ms (negative: the build itself takes seconds)
##   - the library is the stations' own (oh_flora.gd: ten species in five stages, every part with its surface's dress)
##   - the masks read inside at every station (negative: 8 km out reads outside both)
##   - the stations' species are picked round each station (negative: 8 km out none is)
##   - the treeless stations (the passes, the Wedge) grow no own tree, but their floor (negative: the Mirror grows trees)
##   - over the treeline the woody species give way but for the cold-hearth spindle (negative: under it the larch stands)
##   - no own tree or floor plant on ground steeper than MAX_SLOPE (negative: on gentle ground they grow)
##   - the drawn lattice at the Mirror and Oidong's valley holds their trees and floor (negative: one 8 km out holds none)
##   - a tree of theirs is a middle shape from 90 m on and a card past 320 m, and casts a shadow by the eye (negative: all in the near mesh, as they were
##     until 2026-12-27, are many times the triangles; with --old-tree-tiers the same checks ask for that)

const KRand := preload("res://tests/rand/krand.gd")
const XaOH := preload("res://xanadu/xa_oh.gd")
var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	var fl: Node = scene.get("flora")
	# (by the clock, as its sisters do: a library built afresh takes longer than 20,000 empty frames)
	if (fl == null or not bool(fl.get("lib_ok")) or bool(fl.call("stale"))) and Time.get_ticks_msec() < 1500000:
		return false
	_audit(fl)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


var _tri_of := {}
func _tris(protos: Dictionary, pk: String) -> int:
	if not _tri_of.has(pk):
		var t := 0
		for pt: Dictionary in ((protos.get(pk, {}) as Dictionary).get("parts", []) as Array):
			var m := pt["mesh"] as Mesh
			for s in m.get_surface_count():
				var a := m.surface_get_arrays(s)
				t += ((a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if a[Mesh.ARRAY_INDEX] != null else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
		_tri_of[pk] = t
	return int(_tri_of[pk])


## picks at n points round a sphere-frame point (radius r): [all, own trees, own floor], tallying the own species
func _picks(fl: Node, region: RefCounted, c: Vector2, r: float, n: int, seed: int, counts: Dictionary, max_sl := 9.0) -> Array:
	var tot := 0
	var own_t := 0
	var own_f := 0
	var sp_list := XaOH.species()
	for k in n:
		var h := KRand.cell(seed, k, 17)
		var a := TAU * KRand.unit(h)
		var rr := r * sqrt(KRand.unit(KRand.mix32(h + 1)))
		var p: Vector2 = region.call("sphere_to_scene", c.x + cos(a) * rr, c.y + sin(a) * rr)
		var y := float(region.call("height_at", p.x, p.y))
		var sl := float((fl.call("zones", p.x, p.y, y) as Dictionary)["sl"])
		if sl > max_sl:
			continue
		var t: String = fl.call("_tree_species", p.x, p.y, y, KRand.unit(KRand.mix32(h + 2)) * 0.25, KRand.unit(KRand.mix32(h + 3)))
		var f: String = fl.call("_cluster_species", p.x, p.y, y, KRand.unit(KRand.mix32(h + 4)) * 0.4, KRand.unit(KRand.mix32(h + 5)))
		for sp: String in [t, f]:
			if sp == "":
				continue
			tot += 1
			if sp_list.has(sp):
				counts[sp] = int(counts.get(sp, 0)) + 1
		if sp_list.has(t):
			own_t += 1
		if sp_list.has(f):
			own_f += 1
	return [tot, own_t, own_f]


func _st(key: String) -> Vector2:
	for s_v: Variant in XaOH.stations():
		if str((s_v as Dictionary)["key"]) == key:
			return (s_v as Dictionary)["p"]
	return Vector2(INF, INF)


func _audit(fl: Node) -> void:
	var region: RefCounted = scene.get("region")
	var st: Dictionary = fl.get("oh_stats")
	ok("the library is the stations' own (oh_flora.gd, ten species in five stages)", int(st.get("protos", 0)) == 50 and XaOH.loaded(), str(st))
	if st.is_empty():
		return
	# built on a worker; the main thread pays only the merge (negative: the build's own time, which it paid before)
	var merge_ms := float(st.get("merge_us", 1e9)) / 1000.0
	ok("built on a worker, merged on the main thread in under 20 ms", bool(st.get("worker", false)) and merge_ms < 20.0, "merge %.2f ms" % merge_ms)
	ok("  negative: the build itself would have frozen the main thread", float(st.get("ms", 0)) > 20.0 * 10.0, "build %d ms" % int(st.get("ms", 0)))
	var protos: Dictionary = fl.get("protos")
	var undressed := 0
	var parts := 0
	var unflagged := 0
	for pk: String in protos.keys():
		if not pk.begins_with("0|oh:"):
			continue
		for pt_v: Variant in (protos[pk]["parts"] as Array):
			parts += 1
			if (pt_v as Dictionary).get("material") == null:
				undressed += 1
			if not bool((pt_v as Dictionary).get("oh_dressed", false)):
				unflagged += 1
	ok("  every part carries its surface's dress", parts >= 50 and undressed == 0, "%d parts, %d undressed" % [parts, undressed])
	ok("  and is flagged so the placer's own dresser passes it by", parts > 0 and unflagged == 0, "%d unflagged" % unflagged)

	# 1. the masks
	var miss := []
	for s_v: Variant in XaOH.stations():
		var s: Dictionary = s_v
		var p: Vector2 = s["p"]
		if XaOH.weight(p.x, p.y) < 0.99:
			miss.append(s["key"])
	ok("the masks read inside at every station (%d)" % XaOH.stations().size(), miss.is_empty() and XaOH.stations().size() == 9, ", ".join(miss))
	# a point 8 km out of both, on land
	var outp := Vector2(INF, INF)
	for off: Vector2 in [Vector2(0, 9000), Vector2(0, -9000), Vector2(9000, 0), Vector2(-9000, 0), Vector2(6400, 6400), Vector2(-6400, -6400)]:
		for key: String in ["oidong/valley", "highrift/gjar", "highrift/valley"]:
			var q := _st(key) + off
			if minf(XaOH.d_at("oidong", q.x, q.y), XaOH.d_at("highrift", q.x, q.y)) > 3000.0:
				outp = q
				break
		if outp.x != INF:
			break
	ok("  negative: 8 km out reads outside both", outp.x != INF and XaOH.weight(outp.x, outp.y) == 0.0, str(outp))

	# 2. the species picked round each station
	var all_c := {}
	var no_own := []
	for s_v: Variant in XaOH.stations():
		var key: String = (s_v as Dictionary)["key"]
		var r: Array = _picks(fl, region, (s_v as Dictionary)["p"], 600.0, 500, 9700 + key.hash() % 97, all_c)
		print("  %-20s %d picks, %d own trees, %d own floor" % [key, r[0], r[1], r[2]])
		if int(r[1]) + int(r[2]) == 0:
			no_own.append(key)
	var never := []
	for sp: String in XaOH.species():
		if sp != XaOH.LOTUS and not all_c.has(sp):
			never.append(sp)
	ok("the stations' species are picked round each station", no_own.is_empty() and never.is_empty(), "none at: %s; never: %s" % [", ".join(no_own), ", ".join(never)])
	var out_c := {}
	var r_out: Array = _picks(fl, region, outp, 900.0, 800, 9801, out_c)
	ok("  negative: 8 km out none is", int(r_out[1]) + int(r_out[2]) == 0 and int(r_out[0]) > 0, "%d own of %d picks" % [int(r_out[1]) + int(r_out[2]), int(r_out[0])])

	# 3. the treeless stations
	var tl := []
	for key: String in ["oidong/passes", "highrift/wedge"]:
		var r2: Array = _picks(fl, region, _st(key), 250.0, 400, 9901, {})
		if int(r2[1]) > 0 or int(r2[2]) == 0:
			tl.append("%s %d trees %d floor" % [key, r2[1], r2[2]])
	ok("the treeless stations grow no own tree, but their floor", tl.is_empty(), ", ".join(tl))
	var r3: Array = _picks(fl, region, _st("highrift/mirror"), 250.0, 400, 9901, {})
	ok("  negative: the Mirror grows trees", int(r3[1]) > 0, "%d own trees" % int(r3[1]))

	# 4. the treeline (pure: the Mirror's pool)
	var m := _st("highrift/mirror")
	var hi := 0
	var lo := 0
	var sp_hi := {}
	for k in 200:
		var u := float(k) / 200.0
		var a: String = XaOH.tree_at(m.x, m.y, u, 0.1, 0.8)
		var b: String = XaOH.tree_at(m.x, m.y, u, 0.1, 0.0)
		if a != "":
			hi += 1
			sp_hi[a] = true
		if b == "rift_larch":
			lo += 1
	ok("over the treeline the woody species give way but for the spindle", sp_hi.keys().all(func(x: String) -> bool: return x == "cold_hearth_spindle"), "%d stand: %s" % [hi, str(sp_hi.keys())])
	ok("  negative: under it the larch stands", lo > 0, "%d of 200" % lo)

	# 5. no own plant on steep ground
	var steep := 0
	var flat := 0
	var tried := 0
	for key: String in ["highrift/gjar", "highrift/coulee", "oidong/valley", "highrift/mirror"]:
		var c := _st(key)
		for k in 1500:
			var h := KRand.cell(9951, k, key.hash() % 1000)
			var p: Vector2 = region.call("sphere_to_scene", c.x + (KRand.unit(h) - 0.5) * 2400.0, c.y + (KRand.unit(KRand.mix32(h + 1)) - 0.5) * 2400.0)
			var y := float(region.call("height_at", p.x, p.y))
			var Z: Dictionary = fl.call("zones", p.x, p.y, y)
			var t: String = fl.call("_oh_tree", p.x, p.y, y, 0.0, 0.0, Z)
			var f: String = fl.call("_oh_cluster", p.x, p.y, y, 0.0, 0.0, Z)
			var own := (t != "" and t != "?") or (f != "" and f != "?")
			if float(Z["sl"]) > XaOH.MAX_SLOPE:
				tried += 1
				if own:
					steep += 1
			elif own:
				flat += 1
	ok("no own tree or floor plant on ground steeper than %.2f" % XaOH.MAX_SLOPE, steep == 0 and tried > 0, "%d of %d steep points" % [steep, tried])
	ok("  negative: on gentle ground they grow", flat > 0, "%d" % flat)

	# 6. the lattice actually drawn
	var drawn_miss := []
	for key: String in ["highrift/mirror", "oidong/valley"]:
		var c := _st(key)
		var p: Vector2 = region.call("sphere_to_scene", c.x, c.y)
		var R: Dictionary = fl.call("_compute_staged_lattice", p)
		var tally: Dictionary = R.get("oh", {})
		var n_tr := 0
		var n_fl := 0
		for sp: String in tally.keys():
			if XaOH.OhFlora.WOODY_SPECIES.has(sp):
				n_tr += int(tally[sp])
			else:
				n_fl += int(tally[sp])
		print("  drawn at %-16s %d own trees, %d floor plants: %s" % [key, n_tr, n_fl, str(tally)])
		if n_tr == 0 or n_fl == 0:
			drawn_miss.append(key)
	ok("the drawn lattice at the Mirror and Oidong's valley holds their trees and floor", drawn_miss.is_empty(), ", ".join(drawn_miss))
	# 7. near, middle and far: what each tile of the lattice at Oidong's valley draws
	var old_t := OS.get_cmdline_user_args().has("--old-tree-tiers")
	var cv := _st("oidong/valley")
	var pv: Vector2 = region.call("sphere_to_scene", cv.x, cv.y)
	var tiles: Dictionary = (fl.call("_compute", pv) as Dictionary)["tiles"]
	var by_far := {"near": [0, 0], "middle": [0, 0], "far": [0, 0]}      # [trees, triangles] to 90 m, to 320 m, past it
	var in_near := 0
	var casts := 0
	var shapes := {}
	for tkey: String in tiles:
		if not XaOH.OhFlora.WOODY_SPECIES.has(tkey.get_slice("|", 1).trim_prefix("oh:")):
			continue
		var draw := str((tiles[tkey] as Array)[0])
		var buf: PackedFloat32Array = (tiles[tkey] as Array)[1]
		var t := _tris(protos, draw)
		var hk := draw.left(draw.rfind("|")) + ("|h" if old_t else "|2")
		casts += buf.size() / 12 if tkey.contains("@s") else 0
		if draw.contains("|s3|") and not (protos[hk]["parts"] as Array).is_empty():
			shapes[draw.get_slice("|", 1)] = (shapes.get(draw.get_slice("|", 1), {}) as Dictionary).merged({((protos[hk]["parts"] as Array)[0]["mesh"] as Mesh).get_aabb(): true})
		for k in int(buf.size() / 12):
			var d := Vector2(buf[k * 12 + 3], buf[k * 12 + 11]).distance_to(pv)
			var e: Array = by_far["near" if d <= 90.0 else ("middle" if d <= 320.0 else "far")]
			e[0] += 1
			e[1] += t
			in_near += _tris(protos, hk)
	var all_t := int(by_far["near"][1]) + int(by_far["middle"][1]) + int(by_far["far"][1])
	print("  their trees at Oidong's valley, [how many, triangles]: %s; all of them in the near mesh: %d" % [str(by_far), in_near])
	ok("past 320 m their trees are cards", (int(by_far["far"][1]) <= 2 * int(by_far["far"][0])) != old_t and int(by_far["far"][0]) > 100, str(by_far["far"]))
	ok("  from 90 m on a middle shape", int(by_far["middle"][0]) > 10 and (int(by_far["middle"][1]) / maxi(1, int(by_far["middle"][0])) < 6000) != old_t, str(by_far["middle"]))
	ok("  negative: all in the near mesh, as they stood, they are over ten times the triangles", (in_near > 10 * all_t) != old_t, "%.1f M for %.2f M" % [in_near / 1e6, all_t / 1e6])
	ok("  and by the eye they cast shadows", (casts > 0) != old_t, "%d trees" % casts)
	var few := shapes.keys().filter(func(sp: String) -> bool: return (shapes[sp] as Dictionary).size() < XaOH.TREES_A_STAGE)
	ok("  each kind of them is %d different trees" % XaOH.TREES_A_STAGE, not shapes.is_empty() and (few.is_empty() != old_t), str(shapes.keys().map(func(sp: String) -> String: return "%s %d" % [sp, (shapes[sp] as Dictionary).size()])))
	var po: Vector2 = region.call("sphere_to_scene", outp.x, outp.y)
	var Ro: Dictionary = fl.call("_compute_staged_lattice", po)
	ok("  negative: a lattice 8 km out holds none", (Ro.get("oh", {}) as Dictionary).is_empty(), str(Ro.get("oh", {})).left(120))
