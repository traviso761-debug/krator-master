extends SceneTree
## The lake towns' pack parse, phase by phase (headless): where KratorMultikitCity.ensure_kit's time goes for every kit the
## lake towns use (krator/multikit_city.gd kit_ms), and the whole parse as xs_lake_towns_mount.gd's warm task runs it:
##   godot --headless --path godot --script res://tests/perf/lake_pack_parse_probe.gd ['--' --shared] [--no-mesh-lods]
## --shared registers the shared city first, as xanadu_open.gd does (keep_arrays off, meshoptimizer LODs, lazy rigs); without
## it the mount builds its own city (the mount test's path). Prints one JSON line "PROBE {...}" at the end.
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var J: Dictionary = KData.read_json(XsLakeMount.LAKE_TOWNS)
	var lots: Array = []
	for t_v: Variant in (J.get("towns", []) as Array):
		lots.append_array((t_v as Dictionary).get("lots", []) as Array)
	if args.has("--shared"):
		XsLakeTownBuild.set_shared_city(XsLakeTownBuild.kit_dir(), lots)
	else:
		XsLakeTownBuild.clear_shared_city()
	var t0 := Time.get_ticks_msec()
	var city: KratorMultikitCity = XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), lots)
	var total := Time.get_ticks_msec() - t0
	var out := {"total_ms": total, "shared": args.has("--shared"), "lods": city.mesh_lods, "keep_arrays": city.keep_arrays,
		"only_protos": city.only_protos.size(), "protos": city.protos.size(), "kits": city.kit_ms, "prune": city.prune_stats,
		"mem_mb": snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1),
		"maps_shared": KratorKmat._tex_shared.size(), "cook": KratorCook.stats}
	for k_v: Variant in city.kit_ms:
		print("%-18s %s" % [str(k_v), JSON.stringify(city.kit_ms[k_v])])
	print("PROBE ", JSON.stringify(out))
	quit(0)
