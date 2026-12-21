extends SceneTree
## Mycelia's headless checks (godot/mycelia/PLAN.md, M1). Every species builds in every form; a cap tree's five
## stages grow; every glowing species has a glow surface and the rest none; every material is matte and textured
## (no LFS pointer read as an image); triangles wind clockwise seen from outside; the ground is drawn and sampled
## on its own triangles; placement is seeded per cell (the same twice, a species alone the same as in the whole);
## every plant stands on the drawn ground; and the glTF gate: five species written to GLB and read back with their
## standard materials and their glow. Negative cases prove the checks can fail.
##
##   godot --headless --path godot -s res://tests/mycelia_test.gd

const MyMesh := preload("res://mycelia/my_mesh.gd")
const MySpecies := preload("res://mycelia/my_species.gd")
const MyGround := preload("res://mycelia/my_ground.gd")
const MyPlace := preload("res://mycelia/my_place.gd")
const MyGrass := preload("res://mycelia/my_grass.gd")

var fails := 0
var checks := 0


func ok(cond: bool, what: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("FAIL ", what)


## The share of triangles whose winding disagrees with their stored normals (Godot: clockwise from outside, so the
## geometric normal (v2 - v0) x (v1 - v0) points along the stored one).
static func wrong_winding(mesh: ArrayMesh) -> float:
	var bad := 0
	var all := 0
	for s in mesh.get_surface_count():
		var arr := mesh.surface_get_arrays(s)
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		for t in range(0, I.size(), 3):
			var g := (V[I[t + 2]] - V[I[t]]).cross(V[I[t + 1]] - V[I[t]])
			if g.length_squared() < 1e-12:
				continue
			var n := N[I[t]] + N[I[t + 1]] + N[I[t + 2]]
			all += 1
			if g.dot(n) < 0.0:
				bad += 1
	return float(bad) / float(maxi(1, all))


## How far a plant's base stands above (+) or below (-) the lowest of its 8-point seating ring on the drawn ground.
static func stand_err(g: RefCounted, r: Dictionary) -> float:
	var p: Vector3 = r["pos"]
	var rr := MySpecies.foot(r["id"], r["form"], r["s"])
	var low: float = g.call("height_at", p.x, p.z)
	for k in 8:
		var a := TAU * float(k) / 8.0
		low = minf(low, g.call("height_at", p.x + cos(a) * rr, p.z + sin(a) * rr))
	return p.y - low


## How far short of reaching into its cap a parasol's stem falls (m; 0 or less is joined). `entry` is one record of
## MyMesh.parasol_log; surface 0 of the mesh is the stalk. The stem must climb past the gill surface at the middle of
## the cap by a tenth of the dome, within 0.3 of the cap's radius of its axis.
static func stem_gap(mesh: ArrayMesh, entry: Dictionary) -> float:
	var V: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var ctr: Vector3 = entry["ctr"]
	var up: Vector3 = entry["up"]
	var dome: float = entry["dome_h"]
	var need := MyMesh.gill_rise(dome) + 0.1 * dome
	var best := -INF
	for v in V:
		var d := v - ctr
		var ax := d.dot(up)
		if (d - up * ax).length() <= 0.3 * float(entry["rad"]):
			best = maxf(best, ax)
	return need - best


func _initialize() -> void:
	_species()
	_stems()
	_ground_and_place()
	_gate()
	print("mycelia_test: %d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _species() -> void:
	ok(MySpecies.ids().size() == 37, "37 species: 16 own, 18 kin, 3 undergrowth (%d)" % MySpecies.ids().size())
	var tris_total := 0
	for id: String in MySpecies.ids():
		var spec: Dictionary = MySpecies.SPECIES[id]
		var n_forms: int = spec["forms"]
		var last_h := -1.0
		for f in n_forms:
			var made := MySpecies.make(id, f, f)
			var mesh: ArrayMesh = made["mesh"]
			ok(mesh != null and mesh.get_surface_count() > 0, "%s %d builds" % [id, f])
			if mesh == null:
				continue
			var glow_n := 0
			for s in mesh.get_surface_count():
				var m := mesh.surface_get_material(s) as StandardMaterial3D
				ok(m != null, "%s %d surface %d is a StandardMaterial3D" % [id, f, s])
				if m == null:
					continue
				ok(m.roughness >= 0.78, "%s %d %s matte (%.2f)" % [id, f, m.resource_name, m.roughness])
				ok(m.albedo_texture != null, "%s %d %s textured (no LFS pointer)" % [id, f, m.resource_name])
				ok(m.normal_texture != null, "%s %d %s normal map" % [id, f, m.resource_name])
				if MyMesh.is_glow(m):
					glow_n += 1
				tris_total += mesh.surface_get_array_index_len(s) / 3
			if bool(spec["glows"]):
				ok(glow_n >= 1, "%s %d has a glow surface" % [id, f])
			else:
				ok(glow_n == 0, "%s %d has no glow surface" % [id, f])
			var ww := wrong_winding(mesh)
			ok(ww < 0.02, "%s %d winds clockwise (%.1f%% wrong)" % [id, f, ww * 100.0])
			var aabb := mesh.get_aabb()
			if spec["habitat"] != "rim" and spec["habitat"] != "wall":
				ok(aabb.position.y > -0.5, "%s %d no deeper than 0.5 m below its base (%.2f)" % [id, f, aabb.position.y])
			if n_forms == 5:
				ok(float(made["height"]) > last_h, "%s stage %d taller than the one before" % [id, f])
				last_h = float(made["height"])
		# determinism: the same form twice is the same mesh
		var a: ArrayMesh = MySpecies.make(id, 0, 0)["mesh"]
		var b: ArrayMesh = MySpecies.make(id, 0, 0)["mesh"]
		ok(a.get_aabb().is_equal_approx(b.get_aabb()) and
				a.surface_get_array_len(0) == b.surface_get_array_len(0), "%s builds the same twice" % id)
	print("mycelia_test: species %d triangles over all forms" % tris_total)
	# negative: a mesh with one face turned is caught
	var B := MyMesh.buf()
	MyMesh.ellipsoid(B, Vector3.ZERO, Vector3.ONE, Color.WHITE, Color.WHITE, 8, 6)
	var idx: PackedInt32Array = B["idx"]
	for t in range(0, idx.size(), 3):
		var k := idx[t + 1]
		idx[t + 1] = idx[t + 2]
		idx[t + 2] = k
	B["idx"] = idx
	ok(wrong_winding(MyMesh.build([[B, MyMesh.body("organic.fungus.cap")]])) > 0.9, "negative: turned faces caught")
	# negative: a missing library set gives no image (the textured check would fail)
	ok(MyMesh.tex("no.such.set", "albedo") == null, "negative: a missing set gives no texture")


## Every parasol's stalk reaches into its cap (the gap between stem and cap that showed in mycelia_grove_h01.png).
func _stems() -> void:
	MyMesh.log_parasols = true
	var seen := 0
	for id: String in MySpecies.ids():
		for f in int(MySpecies.SPECIES[id]["forms"]):
			MyMesh.parasol_log.clear()
			var mesh: ArrayMesh = MySpecies.make(id, f, f)["mesh"]
			for e: Dictionary in MyMesh.parasol_log:
				seen += 1
				var gap := stem_gap(mesh, e)
				ok(gap <= 0.0, "%s %d: stem reaches into its cap (short by %.2f m, cap radius %.2f)" % [id, f, gap, e["rad"]])
	ok(seen > 40, "stem check saw the parasols (%d)" % seen)
	# negative: a stalk that stops at the cap's centre point is caught
	MyMesh.parasol_log.clear()
	var stalk := MyMesh.buf()
	var cap := MyMesh.buf()
	var gill := MyMesh.buf()
	MyMesh.tube(stalk, [Vector3.ZERO, Vector3(0, 2, 0), Vector3(0, 4, 0)], [0.2, 0.2, 0.2], [Color.WHITE, Color.WHITE, Color.WHITE],
			8, 1.0, 1.0, 0, 0.0, false)
	MyMesh.parasol(cap, gill, Vector3(0, 4, 0), Vector3.UP, 4.0, 1.0, 0.3, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE)
	var bare := MyMesh.build([[stalk, MyMesh.body("organic.fungus.stalk")], [cap, MyMesh.body("organic.fungus.cap")],
			[gill, MyMesh.body("organic.fungus.gill")]])
	var gap0 := stem_gap(bare, MyMesh.parasol_log[0])
	ok(gap0 > 0.3, "negative: a stalk that stops at the hole is caught (%.2f)" % gap0)
	MyMesh.stem_into_cap(stalk, Vector3(0, 4, 0), Vector3.UP, 0.2, 1.0, Color.WHITE)
	var joined := MyMesh.build([[stalk, MyMesh.body("organic.fungus.stalk")], [cap, MyMesh.body("organic.fungus.cap")],
			[gill, MyMesh.body("organic.fungus.gill")]])
	ok(stem_gap(joined, MyMesh.parasol_log[0]) <= 0.0, "the same stalk with stem_into_cap is joined")
	MyMesh.log_parasols = false
	MyMesh.parasol_log.clear()


func _ground_and_place() -> void:
	var g := MyGround.new()
	ok(g.load_grid(), "ground loads")
	var sz := g.size()
	ok(absf(sz.x - 440.0) < 0.1 and absf(sz.y - 440.0) < 0.1, "ground is the Rift station's 440 m (%s)" % sz)
	ok(g.hi - g.lo > 30.0, "ground has its canyons (relief %.1f m)" % (g.hi - g.lo))
	# the drawn surface: height_at agrees with the mesh's own triangles at random points
	var mesh := g.build_mesh()
	var arr := mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var gw := wrong_winding(mesh)
	ok(gw < 0.005, "ground winds clockwise (%.2f%% disagree with the smoothed normals)" % (gw * 100.0))
	var worst := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for k in 200:
		var t := rng.randi_range(0, I.size() / 3 - 1) * 3
		var w0 := rng.randf()
		var w1 := rng.randf() * (1.0 - w0)
		var p := V[I[t]] * w0 + V[I[t + 1]] * w1 + V[I[t + 2]] * (1.0 - w0 - w1)
		worst = maxf(worst, absf(g.height_at(p.x, p.z) - p.y))
	ok(worst < 0.01, "height_at is the drawn surface (worst %.4f m)" % worst)
	var kinds := {}
	for k in 400:
		var x := g.x0 + rng.randf() * sz.x
		var z := g.z0 + rng.randf() * sz.y
		kinds[g.kind_at(x, z)] = true
	ok(kinds.has("wall") and kinds.has("top") and kinds.has("floor"), "ground has walls, tops and floors %s" % [kinds.keys()])
	# placement
	var recs := MyPlace.place(g, MySpecies.SPECIES)
	var counts := MyPlace.counts(recs)
	print("mycelia_test: %d plants: %s" % [recs.size(), counts])
	for id: String in MySpecies.ids():
		ok(int(counts.get(id, 0)) > 0, "%s is placed (%d)" % [id, int(counts.get(id, 0))])
	ok(recs.size() > 2000 and recs.size() < 60000, "a forest's count (%d)" % recs.size())
	# the grove communities: each species with a home grows mostly in it (strays at most a third)
	for id: String in MyPlace.RULES:
		var rule: Dictionary = MyPlace.RULES[id]
		if not rule.has("home"):
			continue
		var at_home := 0.0
		var n_id := 0
		for r: Dictionary in recs:
			if r["id"] == id:
				var p: Vector3 = r["pos"]
				at_home += float(MyPlace.community(p.x, p.z)[rule["home"]])
				n_id += 1
		if n_id >= 10:
			ok(at_home / float(n_id) > 0.6, "%s grows in its %s groves (%.2f)" % [id, rule["home"], at_home / float(n_id)])
	var again := MyPlace.place(g, MySpecies.SPECIES)
	var same := again.size() == recs.size()
	if same:
		for i in recs.size():
			if (recs[i]["pos"] as Vector3) != (again[i]["pos"] as Vector3):
				same = false
				break
	ok(same, "placement is the same twice")
	# a species alone lands where it lands in the whole (cell seeding, no shared draw counter); the trees' spacing
	# makes them depend on the trees placed before them, so test a species after them that has no spacing
	var alone := MyPlace.place(g, MySpecies.SPECIES, ["mushroom_troop"])
	var in_all: Array = recs.filter(func(r: Dictionary) -> bool: return r["id"] == "mushroom_troop")
	ok(alone.size() == in_all.size() and (alone.is_empty() or (alone[0]["pos"] as Vector3) == (in_all[0]["pos"] as Vector3)),
			"a species alone lands as in the whole (%d, %d)" % [alone.size(), in_all.size()])
	# every ground plant stands on the drawn ground: its base no higher than the lowest of 8 points round it, and
	# no more than its sink below
	var floating := 0
	var sunk := 0
	var walls_off := 0
	for r: Dictionary in recs:
		var spec: Dictionary = MySpecies.SPECIES[r["id"]]
		var p: Vector3 = r["pos"]
		if spec["habitat"] == "wall":
			var gy := g.height_at(p.x, p.z)
			if absf(p.y - gy) > 1.0:
				walls_off += 1
			continue
		if spec["habitat"] == "rim":
			continue
		var e := stand_err(g, r)
		if e > 0.001:
			floating += 1
		if e < -0.26:
			sunk += 1
	ok(floating == 0, "no plant floats (%d)" % floating)
	ok(sunk == 0, "no plant sunk past its sink (%d)" % sunk)
	ok(walls_off == 0, "wall plants on the face (%d off)" % walls_off)
	# none in the pools
	var wet := 0
	for r: Dictionary in recs:
		if MySpecies.SPECIES[r["id"]]["habitat"] in ["flat", "floor"] and (r["pos"] as Vector3).y < g.pool_y:
			wet += 1
	ok(wet == 0, "no plant in the pools (%d)" % wet)
	# negative: a plant lifted 0.5 m is caught by the same test
	var lifted: Dictionary = recs[0].duplicate()
	lifted["pos"] = (lifted["pos"] as Vector3) + Vector3(0, 0.5, 0)
	ok(stand_err(g, lifted) > 0.001, "negative: a lifted plant is caught (%.2f)" % stand_err(g, lifted))
	var buried: Dictionary = recs[0].duplicate()
	buried["pos"] = (buried["pos"] as Vector3) - Vector3(0, 0.6, 0)
	ok(stand_err(g, buried) < -0.26, "negative: a buried plant is caught")
	# the rim threads hang clear: the ground under the nearest thread is below the threads' scaled ends
	var veils := 0
	var touching := 0
	for r: Dictionary in recs:
		if r["id"] != "thread_veil":
			continue
		veils += 1
		var p2: Vector3 = r["pos"]
		var d := Vector3(sin(float(r["ry"])), 0, cos(float(r["ry"])))
		var o := MySpecies.LIP_IN * float(r["s"])
		var below := p2.y - g.height_at(p2.x + d.x * o, p2.z + d.z * o)
		var longest: float = float([7.2, 9.6, 12.0][r["form"]]) * float(r["s"]) * float(r["sy"])
		if longest > below - 0.1 and float(r["sy"]) > 0.25:
			touching += 1
	ok(veils >= 20, "rim threads placed (%d)" % veils)
	ok(touching == 0, "rim threads end above the ground below them (%d touch)" % touching)
	_sward(g, recs)


## The mycelial grass: its tufts build matte and wound right, and the sward stands on the drawn flats, off the walls,
## out of the pools, clear of every trunk and mound, the same twice.
func _sward(g: RefCounted, recs: Array) -> void:
	for v in MyGrass.VARIANTS:
		var mesh: ArrayMesh = MyGrass.tuft(v)["mesh"]
		var glow_n := 0
		for s in mesh.get_surface_count():
			var m := mesh.surface_get_material(s) as StandardMaterial3D
			ok(m != null and m.roughness >= 0.78 and m.albedo_texture != null, "tuft %d surface %d matte, textured" % [v, s])
			if m != null and MyMesh.is_glow(m):
				glow_n += 1
		ok((glow_n > 0) == (v == MyGrass.LIT), "tuft %d glows only if it is the lit variant" % v)
		var ww := wrong_winding(mesh)
		ok(ww < 0.02, "tuft %d winds clockwise (%.1f%% wrong)" % [v, ww * 100.0])
		var bb := mesh.get_aabb()
		ok(bb.end.y > 0.15 and bb.end.y < 0.6 and bb.position.y > -0.1, "tuft %d a sward's height (%s)" % [v, bb])
	var t0 := Time.get_ticks_msec()
	var sw: Dictionary = MyGrass.place(g, recs)
	var n := int(sw["count"])
	print("mycelia_test: sward %d tufts (%d lit) in %d ms" % [n, int(sw["lit"]), Time.get_ticks_msec() - t0])
	ok(n > 40000, "a sward's count (%d)" % n)
	ok(float(sw["lit"]) / float(maxi(1, n)) > 0.06 and float(sw["lit"]) / float(maxi(1, n)) < 0.2, "lit tufts about one in eight")
	var on_wall := 0
	var wet := 0
	var floating := 0
	var sunk := 0
	var in_trunk := 0
	var all: Array = []
	var tiles: Dictionary = sw["tiles"]
	for key: String in tiles:
		for xf: Transform3D in tiles[key]:
			all.append(xf.origin)
	for k in range(0, all.size(), 7):
		var p: Vector3 = all[k]
		if g.normal_at(p.x, p.z).y < 0.8:
			on_wall += 1
		if p.y < g.pool_y + 0.2:
			wet += 1
		var h: float = g.height_at(p.x, p.z)
		if p.y > h + 0.001:
			floating += 1
		if h - p.y > 0.25:
			sunk += 1
	var buckets := {}
	for q: Vector3 in all:
		var bk := Vector2i(int(floor(q.x / 8.0)), int(floor(q.z / 8.0)))
		if not buckets.has(bk):
			buckets[bk] = []
		(buckets[bk] as Array).append(q)
	for r: Dictionary in recs:
		var spec: Dictionary = MySpecies.SPECIES[r["id"]]
		if int(spec["forms"]) != 5:
			continue
		var c: Vector3 = r["pos"]
		var f := MySpecies.foot(r["id"], r["form"], r["s"])
		var cb := Vector2i(int(floor(c.x / 8.0)), int(floor(c.z / 8.0)))
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				for q: Vector3 in buckets.get(cb + Vector2i(dx, dz), []):
					if Vector2(q.x - c.x, q.z - c.z).length() < f:
						in_trunk += 1
	ok(on_wall == 0, "no tuft on a wall (%d)" % on_wall)
	ok(wet == 0, "no tuft in a pool (%d)" % wet)
	ok(floating == 0, "no tuft above the ground at its root (%d)" % floating)
	ok(sunk == 0, "no tuft sunk past 0.25 m (%d)" % sunk)
	ok(in_trunk == 0, "no tuft inside a trunk (%d)" % in_trunk)
	var again: Dictionary = MyGrass.place(g, recs)
	ok(int(again["count"]) == n and again["tiles"].keys() == tiles.keys(), "the sward is the same twice")
	# negative: the same audit catches a tuft lifted 0.3 m
	var p0: Vector3 = all[0] + Vector3(0, 0.3, 0)
	ok(p0.y > g.height_at(p0.x, p0.z) + 0.001, "negative: a lifted tuft is caught")


## The glTF gate: what a pack ships must read back in any engine as it looks here.
func _gate() -> void:
	var out := OS.get_user_data_dir().path_join("mycelia_gate")
	DirAccess.make_dir_recursive_absolute(out)
	for id: String in ["parasol_cap_tree", "pagoda_cap_tree", "lantern_stalk", "shelf_bracket", "puffball_cluster"]:
		var spec: Dictionary = MySpecies.SPECIES[id]
		var made := MySpecies.make(id, (3 if int(spec["forms"]) == 5 else 1), 1)
		var root := Node3D.new()
		root.name = id
		var mi := MeshInstance3D.new()
		mi.name = id + "_mesh"
		mi.mesh = made["mesh"]
		root.add_child(mi)
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		ok(doc.append_from_scene(root, st) == OK, "%s exports to glTF" % id)
		var path := out.path_join(id + ".glb")
		ok(doc.write_to_filesystem(st, path) == OK, "%s writes a GLB" % id)
		root.free()
		var doc2 := GLTFDocument.new()
		var st2 := GLTFState.new()
		ok(doc2.append_from_file(path, st2) == OK, "%s GLB reads back" % id)
		var scene := doc2.generate_scene(st2)
		var surfaces := 0
		var glow_back := 0
		var textured := 0
		for n: Node in scene.find_children("*", "MeshInstance3D", true, false):
			var m3 := (n as MeshInstance3D).mesh
			for s in m3.get_surface_count():
				surfaces += 1
				var mat := m3.surface_get_material(s) as StandardMaterial3D
				if mat == null:
					continue
				if mat.albedo_texture != null and mat.normal_texture != null:
					textured += 1
				if mat.emission_enabled and mat.emission != Color.BLACK:
					glow_back += 1
		scene.free()
		var src: ArrayMesh = made["mesh"]
		ok(surfaces == src.get_surface_count(), "%s keeps its %d surfaces (%d)" % [id, src.get_surface_count(), surfaces])
		ok(textured == surfaces, "%s every surface textured after the round trip (%d of %d)" % [id, textured, surfaces])
		ok((glow_back > 0) == bool(spec["glows"]), "%s glow survives the round trip (%d)" % [id, glow_back])
