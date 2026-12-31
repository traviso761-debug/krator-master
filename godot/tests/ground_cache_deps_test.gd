extends SceneTree
## Completeness proof and cache-invalidation test for narrower ground build-cache keys
## (krator/kbuild_cache.gd, krator/eh_region_ground.gd, krator/xa_region_ground.gd):
##   godot --headless --path godot -s res://tests/ground_cache_deps_test.gd

const KBC := preload("res://krator/kbuild_cache.gd")

var fails := 0
var checks := 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if ok:
		print("PASS  %s" % msg)
	else:
		fails += 1
		print("FAIL  %s" % msg)


static func _strip_gd_comments(txt: String) -> String:
	return KBC._strip_comments(txt)


static func _all_gd_files() -> PackedStringArray:
	var all_src := PackedStringArray()
	KBC._walk("res://", all_src)
	var gd := PackedStringArray()
	for p: String in all_src:
		if p.ends_with(".gd"):
			gd.append(p)
	gd.sort()
	return gd


static func _class_name_map(gd_files: PackedStringArray) -> Dictionary:
	var cmap := {}
	var rx := RegEx.new()
	rx.compile("(?m)^\\s*class_name\\s+([A-Za-z_][A-Za-z0-9_]*)")
	for p: String in gd_files:
		var txt := FileAccess.get_file_as_string(p)
		var m := rx.search(txt)
		if m != null:
			cmap[m.get_string(1)] = p
	return cmap


static func _transitive_gd_closure(seeds: Array, cmap: Dictionary) -> Dictionary:
	var visited := {}
	var queue: Array = seeds.duplicate()
	var res_rx := RegEx.new()
	res_rx.compile("[\"'](res://[^\"']+\\.gd)[\"']")
	var rel_rx := RegEx.new()
	rel_rx.compile("[\"']([^\"'/][^\"']*\\.gd)[\"']")
	var tok_rx := RegEx.new()
	tok_rx.compile("\\b([A-Za-z_][A-Za-z0-9_]*)\\b")
	while not queue.is_empty():
		var cur := str(queue.pop_front())
		if visited.has(cur) or not FileAccess.file_exists(cur):
			continue
		visited[cur] = true
		var code := _strip_gd_comments(FileAccess.get_file_as_string(cur))
		var bdir := cur.get_base_dir()
		for rm: RegExMatch in res_rx.search_all(code):
			var dep := rm.get_string(1)
			if not visited.has(dep) and FileAccess.file_exists(dep):
				queue.append(dep)
		for rlm: RegExMatch in rel_rx.search_all(code):
			var rdep := bdir.path_join(rlm.get_string(1)).simplify_path()
			if not visited.has(rdep) and FileAccess.file_exists(rdep):
				queue.append(rdep)
		for tm: RegExMatch in tok_rx.search_all(code):
			var tk := tm.get_string(1)
			if cmap.has(tk):
				var cdep := str(cmap[tk])
				if not visited.has(cdep):
					queue.append(cdep)
	return visited


static func _missing_from(required: Dictionary, declared: Array) -> PackedStringArray:
	var have := {}
	for p_v: Variant in declared:
		have[str(p_v)] = true
	var miss := PackedStringArray()
	for req_k: Variant in required.keys():
		var rp := str(req_k)
		if not have.has(rp):
			miss.append(rp)
	miss.sort()
	return miss


class DummyGroundObj extends RefCounted:
	var h := 10.0
	var out_v := 0.0
	var helper: Variant = null
	var stats := {}
	func step() -> void:
		out_v = h * 2.5
		stats["ran"] = true


func _initialize() -> void:
	var gd_files := _all_gd_files()
	_check(gd_files.size() > 500, "enumerated project .gd scripts (%d files)" % gd_files.size())

	# 1. Record which scripts were already cached before loading XaRegion & helpers
	var pre_cached := {}
	for p: String in gd_files:
		if ResourceLoader.has_cached(p):
			pre_cached[p] = true

	var XaRegionScript: GDScript = load("res://krator/xa_region_ground.gd")
	var LandWaysScript: GDScript = load("res://krator/land_ways.gd")
	var LandShapeScript: GDScript = load("res://krator/land_shape.gd")
	var XaTwinsScript: GDScript = load("res://xanadu/xa_twins.gd")
	var region: RefCounted = XaRegionScript.new()
	region.call("use_drawn")
	var idx_ok := bool(region.call("load_data"))
	_check(idx_ok, "XaRegion drawn data loaded")
	region.set("land_ways", LandWaysScript.make(region))
	region.call("set_land_shape", LandShapeScript.make(region, "res://data/xanadu-sphere/stands.json"))
	var twins_obj: RefCounted = XaTwinsScript.new()
	region.set("twins", twins_obj)

	# Exercise chunk height evaluation + chunk array build across near & far rings
	var h0 := float(region.call("height_at", 0.0, 0.0))
	_check(is_finite(h0), "XaRegion.height_at(0, 0) evaluated (%.2f m)" % h0)
	var ch_near: Array = region.call("_chunk_arrays", 0, 0, 0)
	var ch_far: Array = region.call("_chunk_arrays", 4, 0, 0)
	_check(not ch_near.is_empty() and not ch_far.is_empty(), "XaRegion._chunk_arrays built near (lv 0) and far (lv 4) chunks")

	# Every script newly loaded into ResourceLoader during ground setup & chunk build MUST be in _cache_scripts()
	var declared: Array = region.call("_cache_scripts")
	var runtime_loaded := {}
	for p2: String in gd_files:
		if not pre_cached.has(p2) and ResourceLoader.has_cached(p2):
			runtime_loaded[p2] = true
	var runtime_miss := _missing_from(runtime_loaded, declared)
	_check(runtime_miss.is_empty(), "every script loaded at runtime during ground setup & chunk build is in _cache_scripts() (%d loaded, missing: %s)" % [
		runtime_loaded.size(), ", ".join(runtime_miss)])

	# 2. Static transitive closure proof from XaRegion + attached helpers + runtime-loaded scripts
	var cmap := _class_name_map(gd_files)
	var seeds: Array = [
		"res://krator/xa_region_ground.gd",
		"res://krator/eh_region_ground.gd",
		"res://krator/land_ways.gd",
		"res://krator/land_shape.gd",
		"res://xanadu/xa_twins.gd",
	]
	for rl_k: Variant in runtime_loaded.keys():
		if not seeds.has(str(rl_k)):
			seeds.append(str(rl_k))
	var closure := _transitive_gd_closure(seeds, cmap)
	var closure_miss := _missing_from(closure, declared)
	_check(closure_miss.is_empty(), "static + runtime .gd transitive closure is 100%% covered by _cache_scripts() (%d reachable, %d declared, missing: %s)" % [
		closure.size(), declared.size(), ", ".join(closure_miss)])
	_check(declared.size() < gd_files.size() / 10, "scoped ground script list is narrow (%d of %d .gd scripts = %.1f%%)" % [
		declared.size(), gd_files.size(), 100.0 * float(declared.size()) / float(gd_files.size())])

	# 3. Negative proof: removing one reachable script MUST fail the completeness check
	var tampered := declared.duplicate()
	tampered.erase("res://krator/land_ways.gd")
	var neg_miss := _missing_from(closure, tampered)
	_check(neg_miss.size() == 1 and neg_miss[0] == "res://krator/land_ways.gd",
		"negative: removing land_ways.gd from _cache_scripts() is caught immediately (%s)" % ", ".join(neg_miss))

	# 4. Runtime object_scripts introspection: attaching an arbitrary custom helper object automatically adds its script!
	var dummy := DummyGroundObj.new()
	dummy.helper = (load("res://krator/kroad_grade.gd") as GDScript).new()
	var dyn_set := {}
	KBC.object_scripts(dummy, dyn_set)
	_check(dyn_set.has("res://krator/kroad_grade.gd"),
		"KBuildCache.object_scripts() discovers scripts attached to nested runtime helper objects (%s)" % ", ".join(PackedStringArray(dyn_set.keys())))

	# 5. Scoped key stability vs invalidation + MEMO_KEEP=3 retention
	var tmp_cache := OS.get_temp_dir().path_join("krator_ground_cache_test_%d" % Time.get_ticks_usec())
	var prev_on: int = KBC.on
	var prev_dir: String = KBC._dir
	KBC.on = 1
	KBC._dir = tmp_cache

	var k_base := KBC.scoped_key(["partA"], ["res://krator/xa_region_ground.gd", "res://krator/eh_region_ground.gd"])
	var k_same := KBC.scoped_key(["partA"], ["res://krator/eh_region_ground.gd", "res://krator/xa_region_ground.gd"])
	var k_diff := KBC.scoped_key(["partA"], ["res://krator/xa_region_ground.gd", "res://krator/eh_region_ground.gd", "res://krator/multikit_city.gd"])
	_check(k_base == k_same and k_base != k_diff,
		"scoped_key is order-invariant and changes when an outside script root is added")

	# args / filter_args drops non-world perf/view flags while keeping world-shaping flags
	var a1 := KBC.filter_args(PackedStringArray(["--drawn", "--only=qiblai", "--hours=12", "--ablate", "--groups", "--no-erehwon-sim", "--no-city-hlod"]))
	var a2 := KBC.filter_args(PackedStringArray(["--drawn", "--only=city_block", "--hours=16.5"]))
	var a3 := KBC.filter_args(PackedStringArray(["--drawn", "--soils"]))
	_check(a1 == a2 and a1 != a3, "filter_args drops perf/stop/ablation switches (%s == %s) and keeps --soils (%s)" % [a1, a2, a3])

	# memo_state keeps MEMO_KEEP (3) entries so toggling between states hits warm!
	var d1 := DummyGroundObj.new(); d1.h = 10.0
	var hit1_cold := KBC.memo_state(d1, "dummy_riv", ["v1"], d1.step, ["stats"], [], ["stats"], ["res://krator/kbuild_cache.gd"])
	var d2 := DummyGroundObj.new(); d2.h = 20.0
	var hit2_cold := KBC.memo_state(d2, "dummy_riv", ["v1"], d2.step, ["stats"], [], ["stats"], ["res://krator/kbuild_cache.gd"])
	var d1_warm := DummyGroundObj.new(); d1_warm.h = 10.0
	var hit1_warm := KBC.memo_state(d1_warm, "dummy_riv", ["v1"], d1_warm.step, ["stats"], [], ["stats"], ["res://krator/kbuild_cache.gd"])
	_check(not hit1_cold and not hit2_cold and hit1_warm and is_equal_approx(d1_warm.out_v, 25.0),
		"memo_state retains recent entries (MEMO_KEEP >= 2) and restores state on toggle-back (out_v=%.1f)" % d1_warm.out_v)

	# Cleanup temp dir
	var da := DirAccess.open(tmp_cache)
	if da != null:
		for fn: String in da.get_files():
			da.remove(fn)
	DirAccess.remove_absolute(tmp_cache)
	KBC.on = prev_on
	KBC._dir = prev_dir

	print("GROUND_CACHE_DEPS %d passed, %d failed" % [checks - fails, fails])
	quit(1 if fails > 0 else 0)
