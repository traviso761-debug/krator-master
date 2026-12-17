extends SceneTree
## THE BUILD CACHE (krator/kbuild_cache.gd), headless, in a folder of its own (user://kbuild-cache-test, emptied first):
##   & <godot> --headless --path godot --script res://tests/kbuild_cache_test.gd
## Checks, each with a negative:
##   - state_hash is the same for the same state (two objects built alike) and moves when one carve's value moves; a nested
##     object's stats (timings) do not move it, its state does
##   - memo_state runs the step on a miss, and on a hit sets the variables the step wrote (typed arrays too) without running
##     it; a changed state misses
##   - an entry saved and read back gives the same resource data; a missing key reads null
##   - the scripts the cache touches compile (the region ground, the flora, the Twins, the scene)

const KBC := preload("res://krator/kbuild_cache.gd")
const DIR := "user://kbuild-cache-test"

var fails := 0
var passes := 0


class Nested extends RefCounted:
	var grid := PackedFloat32Array([1.0, 2.0])
	var stats := {"ms": 0}


class Toy extends RefCounted:
	var basins: Array = []
	var seg := PackedFloat32Array()
	var keeps: Array[Vector3] = []
	var nested: Nested = Nested.new()
	var chunks := {}                      # bookkeeping: skipped
	var runs := 0

	func step() -> void:
		runs += 1
		seg = PackedFloat32Array([3.0, 4.0, 5.0])
		keeps.append(Vector3(1, 2, 3))
		basins.append({"c": Vector2(5, 6), "r": 40.0})


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	KBC.on = 1
	KBC._dir = DIR
	var da := DirAccess.open("user://")
	if da != null and da.dir_exists("kbuild-cache-test"):
		for f: String in DirAccess.get_files_at(DIR):
			DirAccess.remove_absolute(DIR.path_join(f))
	DirAccess.make_dir_recursive_absolute(DIR)
	var skip := ["chunks", "runs"]
	# state_hash
	var a := Toy.new()
	var b := Toy.new()
	a.basins.append({"c": Vector2(1, 2), "r": 10.0})
	b.basins.append({"c": Vector2(1, 2), "r": 10.0})
	b.chunks[3] = true
	b.nested.stats["ms"] = 999
	var ha := KBC.state_hash(a, skip)
	ok("the same state hashes alike (bookkeeping and a nested object's timings left out)", ha == KBC.state_hash(b, skip) and ha == KBC.state_hash(a, skip))
	b.basins[0]["r"] = 10.5
	ok("negative: a carve's value moved moves the hash", ha != KBC.state_hash(b, skip))
	var c := Toy.new()
	c.basins.append({"c": Vector2(1, 2), "r": 10.0})
	c.nested.grid[1] = 2.5
	ok("negative: a nested object's state moved moves the hash", ha != KBC.state_hash(c, skip))
	# a timing inside a state dictionary (xa_region_ground's terrace keeps its "ms") does not move it; its other keys do
	var t1 := Toy.new()
	var t2 := Toy.new()
	t1.basins.append({"y": 4.0, "ms": 12, "lay_us": 5})
	t2.basins.append({"y": 4.0, "ms": 3400, "lay_us": 77})
	var ht := KBC.state_hash(t1, skip)
	ok("a dictionary's timings (ms, *_us) leave the hash alone", ht == KBC.state_hash(t2, skip))
	t2.basins[0]["y"] = 4.5
	ok("negative: the same dictionary's value moved moves it", ht != KBC.state_hash(t2, skip))
	# memo_state
	var m1 := Toy.new()
	var hit1 := KBC.memo_state(m1, "toy", ["t"], m1.step, skip)
	ok("a first run misses and runs the step", not hit1 and m1.runs == 1)
	var m2 := Toy.new()
	var hit2 := KBC.memo_state(m2, "toy", ["t"], m2.step, skip)
	ok("a second run hits, sets what the step wrote and does not run it", hit2 and m2.runs == 0 and m2.seg == m1.seg
		and m2.keeps == m1.keeps and m2.keeps.is_typed() and str(m2.basins) == str(m1.basins),
		"%s %s %s" % [m2.seg, m2.keeps, m2.basins])
	var m3 := Toy.new()
	m3.basins.append({"c": Vector2(0, 0), "r": 1.0})
	var hit3 := KBC.memo_state(m3, "toy", ["t"], m3.step, skip)
	ok("negative: another state misses and runs the step", not hit3 and m3.runs == 1)
	# entries
	var r := Resource.new()
	var am := ArrayMesh.new()
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP])
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	r.set_meta("d", {"mesh": am, "n": 7})
	var k := KBC.key(["entry", 1])
	var sz := KBC.save_entry("entry", k, r)
	var back := KBC.load_entry("entry", k)
	var d: Dictionary = back.get_meta("d") if back != null else {}
	ok("an entry reads back as written", sz > 0 and int(d.get("n", 0)) == 7 and d.get("mesh") is ArrayMesh
		and (d["mesh"] as ArrayMesh).surface_get_array_len(0) == 3, "%d bytes" % sz)
	ok("negative: another key reads nothing", KBC.load_entry("entry", KBC.key(["entry", 2])) == null)
	ok("the key holds the scripts' text", KBC.source_hash().length() == 32 and int(KBC.stats.get("src_files", 0)) > 500,
		"%d files in %d ms" % [int(KBC.stats.get("src_files", 0)), int(KBC.stats.get("src_ms", 0))])
	# the scripts compile
	for p: String in ["res://krator/eh_region_ground.gd", "res://krator/xa_region_ground.gd", "res://xanadu/xa_flora.gd",
			"res://xanadu/xa_twins.gd", "res://xanadu/xa_oidong_sites.gd", "res://xanadu_open.gd", "res://krator/cook.gd"]:
		var s: Script = load(p)
		ok("%s compiles" % p, s != null and s.can_instantiate())
	print("kbuild_cache_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
