# Automated Godot 4.7.2 Visual & Structural Verification Suite for Legacy & Master Catalog Furniture
# (`godot/tests/legacy_furniture_godot_test.gd`).
# Run headless:
#   godot --headless --path godot --script res://tests/legacy_furniture_godot_test.gd
extends SceneTree

const LoaderScript := preload("res://krator/vehicles_loader.gd")
const EsperInteriors := preload("res://esper/es_interiors.gd")
const MavsRefugeInteriors := preload("res://mavs_refuge/mr_interiors.gd")

var fails := 0
var _frame := 0


func ok(name: String, pass_: bool, detail: String = "") -> void:
	if not pass_:
		fails += 1
	print(("PASS  " if pass_ else "FAIL  ") + name + ("  (" + detail + ")" if detail != "" else ""))


func _initialize() -> void:
	_check_full_furniture_import_and_quality()
	_check_settlement_interior_compatibility()


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame == 1:
		_check_architectural_anchor_staging()
		return false
	print("%s: %d failed" % ["FAIL" if fails > 0 else "PASS", fails])
	quit(1 if fails > 0 else 0)
	return true


func _check_full_furniture_import_and_quality() -> void:
	var loader := LoaderScript.new("res://data/vehicles")
	var loaded := loader.ensure_collection("catalog-props")
	var meta_doc: Dictionary = KData.read_json("res://data/vehicles/catalog-props.glb.json") as Dictionary
	var shards: Array = meta_doc.get("shards", [])
	var repaired_pieces := int(meta_doc.get("repairedPieces", 0))
	var repaired_struts := int(meta_doc.get("repairedStrutsTotal", 0))

	var cinfo := loader.get_collection_info("catalog-props")
	var pmap: Dictionary = cinfo.get("pieces", {})
	var piece_cnt := pmap.size()

	ok("catalog-props imports >= 3,840 placeable furniture classes across multi-shard GLBs",
		loaded and piece_cnt >= 3840 and shards.size() >= 4,
		"classes=%d, shards=%s" % [piece_cnt, str(shards)])

	ok("structural pass clamped underground skirts and synthesized load-path struts across legacy catalog",
		repaired_pieces >= 750 and repaired_struts >= 2000,
		"repaired_pieces=%d, repaired_struts=%d" % [repaired_pieces, repaired_struts])

	var missing_protos := PackedStringArray()
	var vertex_only_untex := PackedStringArray()
	var null_albedo_tex := PackedStringArray()
	var skirt_violations := PackedStringArray()
	var glass_pieces := 0
	var emissive_pieces := 0
	var glossy_surfaces := 0
	var triplanar_surfaces := 0
	var non_amber_emissive_verts := 0

	for pkey_v in pmap:
		var pkey := str(pkey_v)
		var P := loader.get_proto("catalog-props", pkey, 0)
		if P.is_empty() or (P.get("surfaces", []) as Array).is_empty():
			missing_protos.append(pkey)
			continue
		var pmeta: Dictionary = P.get("meta", {})
		var bnds: Array = pmeta.get("bounds", [])
		if bnds.size() >= 6 and float(bnds[1]) < -0.025:
			skirt_violations.append("%s(minY=%.3f)" % [pkey, float(bnds[1])])

		var has_g := false
		var has_e := false
		for s_v in (P["surfaces"] as Array):
			var sd: Dictionary = s_v
			var m: Material = sd.get("material", null)
			var is_g := bool(sd.get("glass", false))
			var is_e := bool(sd.get("emissive", false))
			if is_g:
				has_g = true
				if not (m is StandardMaterial3D) or (m as StandardMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_ALPHA:
					vertex_only_untex.append(pkey + "(bad-glass)")
				continue
			if is_e:
				has_e = true
				var arrs: Array = sd.get("arrays", [])
				if arrs.size() > Mesh.ARRAY_COLOR and arrs[Mesh.ARRAY_COLOR] is PackedColorArray:
					var cols: PackedColorArray = arrs[Mesh.ARRAY_COLOR]
					if not cols.is_empty():
						var c0 := cols[0]
						if c0.b > c0.r * 1.15 or c0.g > c0.r * 1.15:
							non_amber_emissive_verts += 1
				continue
			if m is ShaderMaterial:
				var sm := m as ShaderMaterial
				var kmeta: Dictionary = sm.get_meta("krator", {}) if sm.has_meta("krator") else {}
				if bool(kmeta.get("vertex_only", false)):
					vertex_only_untex.append("%s(%s)" % [pkey, str(sd.get("fam", ""))])
				if sm.get_shader_parameter("has_albedo") == true and sm.get_shader_parameter("albedo_tex") == null:
					null_albedo_tex.append(pkey)
				if sm.get_shader_parameter("triplanar") == true:
					triplanar_surfaces += 1
				var spk := float(sm.get_shader_parameter("specular_k") if sm.get_shader_parameter("specular_k") != null else 0.5)
				if spk >= 0.65:
					glossy_surfaces += 1

		if has_g:
			glass_pieces += 1
		if has_e:
			emissive_pieces += 1

	ok("zero missing prototypes and zero below-grade terrain-skirt stilts across all 3,842 furniture classes",
		missing_protos.is_empty() and skirt_violations.is_empty(),
		"missing=%d, skirt_violations=%s" % [missing_protos.size(), str(skirt_violations.slice(0, 8))])

	ok("zero untextured non-glass/non-emissive surfaces and zero null library textures",
		vertex_only_untex.is_empty() and null_albedo_tex.is_empty(),
		"untextured=%s, null_tex=%s" % [str(vertex_only_untex.slice(0, 8)), str(null_albedo_tex.slice(0, 8))])

	ok("visual pass restores transparent glass (>=345), true-hue cyan/green/violet emissives (>=700), glossy specular & curved triplanar",
		glass_pieces >= 345 and emissive_pieces >= 700 and non_amber_emissive_verts >= 80 and glossy_surfaces >= 500 and triplanar_surfaces >= 40,
		"glass=%d, emissive=%d, cool_hue_glows=%d, glossy_surfs=%d, triplanar_surfs=%d" % [
			glass_pieces, emissive_pieces, non_amber_emissive_verts, glossy_surfaces, triplanar_surfaces
		])

	# Verify all standalone pre-catalog & kit-local legacy sets are present
	var required_legacy := [
		"scr_legacy_hammock", "scr_legacy_hearth", "scr_legacy_loom", "scr_legacy_rack", "scr_legacy_bunk",
		"jj_furn_fountain", "jj_furn_pool", "jj_furn_market_stall", "jj_furn_planter", "jj_furn_brazier",
		"of_prism_stand", "of_moonglass_screen", "of_lens_grinding_wheel", "of_bow_banner", "of_colour_chart_rack",
		"tr_lamp", "tr_shelter", "tr_kiosk", "tr_bench", "tr_gantry", "tr_sentry",
		"dv_throne_mepe", "yonni_court_twin_throne", "hueru-kuran_whale_oil_hearth", "voth_wayside_shrine",
		"br_h_smithy_forge", "hl_rep_sweep_well", "abyss_lantern_string",
	]
	var missing_legacy := PackedStringArray()
	for rk in required_legacy:
		if loader.get_proto("catalog-props", rk, 0).is_empty():
			missing_legacy.append(rk)
	ok("all standalone pre-catalog legacy sets (Screamers, Jimjam, Opal Ford, Ancient Transit) & kit-local sets present",
		missing_legacy.is_empty(),
		"checked=%d, missing=%s" % [required_legacy.size(), str(missing_legacy)])


func _check_settlement_interior_compatibility() -> void:
	# 1. Esper's selective only_protos loader path
	var es_loader := LoaderScript.new("res://data/vehicles")
	var es_keys: Array = EsperInteriors.catalog_keys()
	for k_v in es_keys:
		es_loader.only_protos["catalog-props:%s#0" % str(k_v)] = true
	var ok_es := es_loader.ensure_collection("catalog-props")
	var miss_es := PackedStringArray()
	for k_v2 in es_keys:
		if es_loader.get_proto("catalog-props", str(k_v2), 0).is_empty():
			miss_es.append(str(k_v2))
	ok("Esper selective only_protos furniture loader resolves 100% of Esper room pieces",
		ok_es and miss_es.is_empty(),
		"esper_keys=%d, missing=%s" % [es_keys.size(), str(miss_es)])

	# 2. Mav's Refuge direct Shard 0 (catalog-props.glb) loader path
	var mr := MavsRefugeInteriors.new()
	var repo_root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	mr.load_catalog(repo_root)
	var mr_loaded := int(mr.stats.get("catalog_protos_loaded", 0))
	ok("MavsRefugeInteriors loads all NEEDED_PROPS directly from Shard 0 catalog-props.glb",
		mr_loaded == MavsRefugeInteriors.NEEDED_PROPS.size(),
		"loaded=%d/%d" % [mr_loaded, MavsRefugeInteriors.NEEDED_PROPS.size()])


func _check_architectural_anchor_staging() -> void:
	var v_packed := load("res://vehicles_inspector.tscn") as PackedScene
	var v_inst := v_packed.instantiate()
	v_inst.set("current_collection", "catalog-props")
	v_inst.set("_cli_keys", PackedStringArray([
		"jj_furn_fountain",
		"of_prism_stand",
		"dv_throne_mepe",
		"htalei_wall_sanflauara_lintel",
		"br_court_hanging",
		"br_court_candelabra",
	]))
	root.add_child(v_inst)

	var placed: Array = v_inst.get("placed_units")
	var walls_mm := v_inst.find_child("ArchitecturalBackingWalls", true, false) as MultiMeshInstance3D
	var timber_mm := v_inst.find_child("ArchitecturalTimberFrames", true, false) as MultiMeshInstance3D
	var plinths_mm := v_inst.find_child("ExhibitionPlinths", true, false) as MultiMeshInstance3D

	var by_key := {}
	for u_v in placed:
		var u: Dictionary = u_v
		by_key[str(u["key"])] = u

	var surface_ok := by_key.has("br_court_candelabra") and is_equal_approx(float((by_key["br_court_candelabra"]["pos"] as Vector3).y), 0.79)
	var wall_floor_ok := by_key.has("dv_throne_mepe") and float((by_key["dv_throne_mepe"]["pos"] as Vector3).y) <= 0.08
	var wall_hung_ok := by_key.has("htalei_wall_sanflauara_lintel") and float((by_key["htalei_wall_sanflauara_lintel"]["pos"] as Vector3).y) >= 1.10
	var ceil_ok := by_key.has("br_court_hanging") and float((by_key["br_court_hanging"]["pos"] as Vector3).y) >= 1.45
	var floor_ok := by_key.has("jj_furn_fountain") and is_equal_approx(float((by_key["jj_furn_fountain"]["pos"] as Vector3).y), 0.03)

	ok("vehicles_inspector stages floor (y=0.03), surface plinths (y=0.79), floor/hung wall mounts, and ceiling pergola gantries",
		placed.size() == 6 and walls_mm != null and timber_mm != null and plinths_mm != null and surface_ok and wall_floor_ok and wall_hung_ok and ceil_ok and floor_ok,
		"placed=%d, walls=%s, gantries=%s, plinths=%s, floor_ok=%s, surf_ok=%s, wall_fl=%s, wall_hg=%s, ceil_ok=%s" % [
			placed.size(), str(walls_mm != null), str(timber_mm != null), str(plinths_mm != null),
			str(floor_ok), str(surface_ok), str(wall_floor_ok), str(wall_hung_ok), str(ceil_ok)
		])

	v_inst.free()
