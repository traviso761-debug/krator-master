extends SceneTree
## Kit surfaces draw their own library sets (2026-12-23): the hydrator's kits (krator/kit_pbr_hydrator.gd) take the kit's
## pack and not the old stand-in table, and the generic families no pack names take the catalog's detail maps
## (KratorMultikitCity.DETAIL_FAMS).
##   godot --headless --path godot --script res://tests/kit_textures_test.gd [-- --kits=yeti,spider-lake]
## Needs the git-ignored packs in godot/data/kits (a missing one is reported, and at least one must be there).

const Hyd := preload("res://krator/kit_pbr_hydrator.gd")
const LPLib := preload("res://krator/lplant/lplant_lib.gd")

var passed := 0
var failed := 0


func _check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
	print(("PASS  " if ok else "FAIL  ") + what)


func _initialize() -> void:
	var kits := ["yeti", "spider-lake", "vrivolci", "painted-men", "coyote", "ria", "yonni", "dilihan-landmarks"]
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--kits="):
			kits = Array(a.substr(7).split(",", false))
	var repo := Hyd.repo_root()
	var cat: Dictionary = KData.read_json(repo + "/kits/catalog/tex/pack.json")["families"]
	var bad: Array = []
	for f: String in KratorMultikitCity.DETAIL_FAMS:
		var k := str(KratorMultikitCity.DETAIL_FAMS[f])
		if not cat.has(k) or not FileAccess.file_exists(repo + "/kits/catalog/tex/" + str(cat[k]["files"]["map"])):
			bad.append(f)
	_check(bad.is_empty(), "every detail family is in the catalog's pack %s" % [bad])
	for sc: String in ["krator/lplant/lplant_lib", "krator/lplant/lplant_xanadu", "krator/lplant/lplant_graft", "xanadu/xa_interior_builder", "xanadu/xa_pbr_materials",
			"xanadu/xa_viridian_estate", "erewhon/er_interiors", "gihon/gh_city", "qiblai/qb_city", "strongbow/sb_arcology",
			"vehicles_inspector", "oidong/ov_monastery_ops", "oidong/ov_monastery_affairs", "oidong/ov_monastery_vault", "xanadu/xa_south_sites_town",
			"deeps/dp_setpieces_and_wrecks", "arachnoids/ar_region_look", "krator/lplant/lplant_tr", "xanadu_lake_town", "greatchasm/gc_region_look", "krator/line_train_spline"]:
		var s := load("res://%s.gd" % sc) as GDScript
		_check(s != null and s.can_instantiate(), "%s parses" % sc)
	var pal: Dictionary = (load("res://xanadu/xa_pbr_materials.gd") as Script).call("get_palette")
	for m: String in ["temple_coffer", "mandala_ceiling", "star_ceiling", "wave_mosaic", "temple_tile_turquoise", "temple_tile_crimson"]:
		var sm := pal.get(m) as ShaderMaterial
		_check(sm != null and sm.get_shader_parameter("albedo_tex") != null and sm.get_shader_parameter("normal_tex") != null and sm.get_shader_parameter("rough_tex") != null, "%s has its three maps" % m)
	for kv: Array in [["dalab", "dHide"], ["tin-skulls", "plate"], ["dust-devils", "grass"], ["highland-reivers", "rvBasalt"], ["highlands-frontier", "hfDiatomite"],
			["lake-pirates", "hfTurfWall"], ["lake-pirates", "hfBasalt"], ["lizardmen", "lacq"], ["iziz-vernacular", "dzCane"]]:
		var first := str(KratorMultikitCity.tex_dirs_of(repo, kv[0], "")[0])
		var F: Dictionary = (KData.read_json(first + "/pack.json")["families"] as Dictionary).get(kv[1], {})
		_check(first.contains("/kit_tex/") and KratorKmat._tex(first + "/" + str((F.get("files", {}) as Dictionary).get("map", "")), {}) != null, "%s %s draws %s" % [kv[0], kv[1], F.get("lib", "?")])
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.36, 0.27, 0.19)
	wood = (load("res://krator/ktex_wire.gd") as Script).call("dress", wood, "wood.beam", 1.4)
	_check(wood.albedo_texture != null and wood.normal_texture != null and wood.roughness_texture != null and wood.uv1_triplanar, "dress() lays a library set on a flat colour")
	var bush := LPLib.material(LPLib.preset("bush"), Vector3.UP, 1.0)
	_check(bush.get_shader_parameter("leaf_normal") != null and bush.get_shader_parameter("leaf_scattering_texture") != bush.get_shader_parameter("leaf_texture"), "the bush has its own leaf normal and back-lit map")
	var n := 0
	for k: String in kits:
		if not FileAccess.file_exists("res://data/kits/%s.glb" % k):
			print("SKIP  %s: no pack in godot/data/kits" % k)
			continue
		n += 1
		_kit(k, repo)
	_check(n > 0, "at least one kit pack is here (%d)" % n)
	print("%d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _kit(k: String, repo: String) -> void:
	var cache := {}
	var t0 := Time.get_ticks_msec()
	var protos := Hyd.load_hydrated_kit(k, repo, func(p: String, _r: String) -> Texture2D: return Hyd.load_tex_cached(p, cache), {})
	var ms := Time.get_ticks_msec() - t0
	var rep: Dictionary = Hyd.last_report
	var own := 0      # triangles on a library set of the kit's pack chain
	var detail := 0   # on a catalog detail map
	var bare := 0     # the kit's own colour, no map
	var old := 0      # glass, glow, leaves, water: the old table
	var unbound := {}
	var seen := {}
	for p: String in protos:
		var stack: Array[Node] = [protos[p]]
		while not stack.is_empty():
			var c: Node = stack.pop_back()
			stack.append_array(c.get_children())
			if not (c is MeshInstance3D) or (c as MeshInstance3D).mesh == null or seen.has((c as MeshInstance3D).mesh):
				continue
			var mesh := (c as MeshInstance3D).mesh
			seen[mesh] = true
			for s in mesh.get_surface_count():
				var m := (c as MeshInstance3D).get_active_material(s)
				var ln := (mesh as ArrayMesh).surface_get_array_index_len(s) / 3
				if m is ShaderMaterial and m.has_meta("krator"):
					own += ln
					if (m as ShaderMaterial).get_shader_parameter("albedo_tex") == null:
						unbound[str((m.get_meta("krator") as Dictionary)["lib"])] = true
				elif m is ShaderMaterial and (m as ShaderMaterial).get_shader_parameter("albedo_tex") != null:
					detail += ln
				elif m is ShaderMaterial:
					bare += ln
				else:
					old += ln
	var all := maxi(own + detail + bare + old, 1)
	print("      %-18s own %d%%  detail %d%%  bare %d%%  table %d%%  %d ms  detailed %s  unmatched %s" % [k, 100 * own / all,
		100 * detail / all, 100 * bare / all, 100 * old / all, ms, (rep.get("detailed", {}) as Dictionary).keys(), (rep.get("unmatched", {}) as Dictionary).keys()])
	_check(own * 2 > all, "%s: most of its triangles are on its own pack's sets" % k)
	_check(unbound.is_empty(), "%s: every family's map loads %s" % [k, unbound.keys()])
	Hyd.free_kit_dict(protos)
