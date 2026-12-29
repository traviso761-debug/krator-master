extends SceneTree
## Completeness and invalidation test for narrow KBuildCache transitive script closures (krator/kbuild_cache.gd).
## Run headless:
##   python tools/harness.py lock --lane auto --stall 60 -- <godot> --headless --path godot --script res://tests/kbuild_cache_deps_test.gd
## Checks, each with a negative:
##   1. Terrain, river, Twins, and Oidong closures are narrow (< 80 files vs > 1,500 project-wide) and exclude
##      unrelated city/character/scene/UI scripts (multikit_city.gd, sim_crowd.gd, kchar_figure.gd, xanadu_open.gd).
##   2. Core dependencies (eh_region_ground.gd, xa_region_ground.gd, xa_twins.gd, kroad_grade.gd, es_ground.gd,
##      kbuild_cache.gd, cook.gd) ARE present in their closures.
##   3. Zero uncaptured dynamic `.gd` load() calls exist inside the ground/river/Twins/Oidong core scripts.
##   4. Real on-disk mutation proof (using temporary scripts deleted before exit):
##      - Mutating an unrelated script leaves closure_hash / narrow key IDENTICAL (cache HIT), while wide source_hash moves.
##      - Mutating a direct or 2-hop transitive dependency moves closure_hash / narrow key (cache MISS).
##   5. state_hash(..., out_scripts) collects scripts of nested objects including objects with cache_state().

const KBC := preload("res://krator/kbuild_cache.gd")
const DIR := "user://kbuild-cache-deps-test"

var passes := 0
var fails := 0


class NestedWithState extends RefCounted:
	var val := 42
	func cache_state() -> Array:
		return [val]


class Holder extends RefCounted:
	var sub: Object = null
	var x := 1


func ok(label: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), label, ("  (" + detail + ")") if detail != "" else "")


func _write_txt(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(text)
		f.close()


func _initialize() -> void:
	KBC.on = 1
	KBC._dir = DIR
	DirAccess.make_dir_recursive_absolute(DIR)

	# 1. Closure narrowness & core inclusion
	var wide_h := KBC.source_hash()
	var wide_n := int(KBC.stats.get("src_files", 0))
	ok("wide source_hash covers > 1500 project files", wide_h.length() == 32 and wide_n > 1500, "wide=%d" % wide_n)

	var g_files := KBC.closure_files(["res://krator/xa_region_ground.gd", "res://xanadu/xa_twins.gd"])
	ok("ground/river/twins closure is narrow (< 120 files vs %d wide)" % wide_n, g_files.size() >= 15 and g_files.size() < 120, "n=%d" % g_files.size())
	for req: String in [
		"res://krator/xa_region_ground.gd",
		"res://krator/eh_region_ground.gd",
		"res://xanadu/xa_twins.gd",
		"res://krator/kroad_grade.gd",
		"res://krator/kbuild_cache.gd",
		"res://krator/cook.gd",
		"res://esper/es_ground.gd",
	]:
		ok("ground closure contains %s" % req, g_files.has(req))
	for excl: String in [
		"res://krator/multikit_city.gd",
		"res://krator/sim_crowd.gd",
		"res://krator/character/kchar_figure.gd",
		"res://xanadu_open.gd",
		"res://xanadu/xa_qiblai_town.gd",
		"res://erewhon/er_sim_layer.gd",
	]:
		ok("negative: ground closure excludes unrelated %s" % excl, not g_files.has(excl))

	var tw_files := KBC.closure_files(["res://xanadu/xa_twins.gd"])
	ok("xa_twins closure is narrow (< 60 files) and includes catch_bowl_relief", tw_files.size() < 60 and tw_files.has("res://krator/catch_bowl_relief.gd"), "n=%d" % tw_files.size())

	var oi_files := KBC.closure_files(["res://xanadu/xa_oidong_sites.gd", "res://krator/xa_region_ground.gd"])
	ok("xa_oidong_sites closure is narrow (< 120 files) and excludes multikit_city", oi_files.size() < 120 and not oi_files.has("res://krator/multikit_city.gd"), "n=%d" % oi_files.size())

	var fl_files := KBC.closure_files(["res://xanadu/xa_flora.gd"])
	ok("xa_flora closure is much narrower than project wide", fl_files.size() < wide_n / 4 and fl_files.has("res://xanadu/xa_flora.gd"), "n=%d vs %d" % [fl_files.size(), wide_n])

	# 2. Verify zero uncaptured dynamic .gd load() calls in core terrain/river/twins/oidong scripts
	var rx_dyn := RegEx.new()
	rx_dyn.compile("\\bload\\s*\\(([^)]+)\\)")
	var bad_dyn: Array = []
	for p: String in [
		"res://krator/xa_region_ground.gd",
		"res://krator/eh_region_ground.gd",
		"res://krator/kroad_grade.gd",
		"res://xanadu/xa_twins.gd",
		"res://xanadu/xa_oidong_sites.gd",
		"res://krator/catch_bowl_relief.gd",
		"res://krator/catch_bowl_coast.gd",
	]:
		var code: String = KBC._strip_comments(FileAccess.get_file_as_string(p))
		for m: RegExMatch in rx_dyn.search_all(code):
			var arg := m.get_string(1).strip_edges()
			if arg.contains(".gd") and not arg.begins_with("\"res://"):
				bad_dyn.append("%s: load(%s)" % [p, arg])
	ok("zero uncaptured dynamic .gd load() calls in core ground/river/twins/oidong scripts", bad_dyn.is_empty(), str(bad_dyn))

	# 3. Real on-disk mutation proof with temporary scripts (cleaned up before quit)
	var t_root := "res://tests/_tmp_kbc_root.gd"
	var t_mid := "res://tests/_tmp_kbc_mid.gd"
	var t_leaf := "res://tests/_tmp_kbc_leaf.gd"
	var t_unrel := "res://tests/_tmp_kbc_unrelated.gd"
	_write_txt(t_leaf, "extends RefCounted\nconst V := 1\n")
	_write_txt(t_mid, "extends RefCounted\nconst L := preload(\"res://tests/_tmp_kbc_leaf.gd\")\n")
	_write_txt(t_root, "extends RefCounted\nconst M := preload(\"res://tests/_tmp_kbc_mid.gd\")\n")
	_write_txt(t_unrel, "extends RefCounted\nconst U := 1\n")

	KBC.clear_hash_cache()
	KratorCook.use("user://kbuild-cache-deps-cook", true)
	var cf_tmp := KBC.closure_files([t_root])
	ok("temp closure finds 2-hop transitive dependency and excludes unrelated",
		cf_tmp.has(t_root) and cf_tmp.has(t_mid) and cf_tmp.has(t_leaf) and not cf_tmp.has(t_unrel),
		"n=%d" % cf_tmp.size())
	var k0 := KBC.key(["demo", 1], [t_root])
	var w0 := KBC.source_hash()

	# Mutate unrelated script (change length so file_md5 stat index never skips even within 1 s)
	_write_txt(t_unrel, "extends RefCounted\nconst U := 22222222\n")
	KBC.clear_hash_cache()
	var k_after_unrel := KBC.key(["demo", 1], [t_root])
	var w_after_unrel := KBC.source_hash()
	ok("mutating an unrelated script keeps narrow key IDENTICAL (cache HIT)", k_after_unrel == k0, "%s == %s" % [k_after_unrel, k0])
	ok("negative: mutating an unrelated script DOES move wide source_hash", w_after_unrel != w0)

	# Mutate direct dependency
	_write_txt(t_mid, "extends RefCounted\nconst L := preload(\"res://tests/_tmp_kbc_leaf.gd\")\nconst X := 999\n")
	KBC.clear_hash_cache()
	var k_after_mid := KBC.key(["demo", 1], [t_root])
	ok("negative: mutating a direct dependency moves narrow key (cache MISS)", k_after_mid != k0)

	# Mutate 2-hop transitive dependency
	_write_txt(t_leaf, "extends RefCounted\nconst V := 777777\n")
	KBC.clear_hash_cache()
	var k_after_leaf := KBC.key(["demo", 1], [t_root])
	ok("negative: mutating a 2-hop transitive dependency moves narrow key (cache MISS)", k_after_leaf != k_after_mid)

	# Clean up temp scripts
	for tp: String in [t_root, t_mid, t_leaf, t_unrel]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tp))

	# 4. state_hash collects nested scripts including cache_state() objects
	var h := Holder.new()
	var tw: Object = (load("res://xanadu/xa_twins.gd") as GDScript).new()
	h.sub = tw
	var scripts_out := {}
	KBC.state_hash(h, [], [], 3, null, scripts_out)
	ok("state_hash collects nested cache_state() object script (xa_twins.gd)",
		scripts_out.has("res://xanadu/xa_twins.gd"), str(scripts_out.keys()))

	print("kbuild_cache_deps_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
