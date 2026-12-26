extends SceneTree
## GODOT-NATIVE TREE FRUIT AND HANGING PODS TEST (godot/tests/fruit/fruit_test.gd, 2026-12-19).
## Run under the GPU lock:
##   python tools/harness.py lock --lane auto -- <godot> --headless --path godot --script res://tests/fruit/fruit_test.gd
## Every positive check has a paired negative that must fail when broken.

const KFruit := preload("res://krator/fruit/kfruit.gd")
const KLPlant := preload("res://krator/lplant/lplant.gd")
const KLPlantLib := preload("res://krator/lplant/lplant_lib.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")
const KLX := preload("res://krator/lplant/lplant_xanadu.gd")

const KLPLANT_FRUIT_SPECIES := ["whorlolive", "wingnut", "cacao", "lanterntree", "arbutus", "pitaya", "opuntia", "violetplantain"]
const HANDS := ["violetplantain"]        # (these bear a few whole hands of fruit, not many single ones)

var passes := 0
var fails := 0
var ran := false


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


static func mesh_hash(m: ArrayMesh) -> String:
	if m == null or m.get_surface_count() == 0:
		return "empty"
	var a := m.surface_get_arrays(0)
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update((a[Mesh.ARRAY_VERTEX] as PackedVector3Array).to_byte_array())
	ctx.update((a[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).to_byte_array())
	ctx.update((a[Mesh.ARRAY_INDEX] as PackedInt32Array).to_byte_array())
	return ctx.finish().hex_encode().substr(0, 16)


static func winding_share(m: ArrayMesh, flip: bool) -> float:
	if m == null or m.get_surface_count() == 0:
		return 0.0
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var good := 0
	var tot := 0
	for t in range(ix.size() / 3):
		var i0 := ix[t * 3]
		var i1 := ix[t * 3 + (2 if flip else 1)]
		var i2 := ix[t * 3 + (1 if flip else 2)]
		var cr := (v[i1] - v[i0]).cross(v[i2] - v[i0])
		if cr.length_squared() < 1e-18:
			continue
		tot += 1
		if cr.dot(n[i0] + n[i1] + n[i2]) < 0.0:
			good += 1
	return float(good) / maxf(1.0, float(tot))


## Builds a mutated copy of `mesh` shifting vertices or pivots to exercise `KFruit.audit_mesh` negatives.
static func _mutate_fruit_mesh(mesh: ArrayMesh, vert_offset: Vector3, pivot_offset: Vector3) -> ArrayMesh:
	var arr := mesh.surface_get_arrays(0)
	var vx := (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
	for i in vx.size():
		vx[i] += vert_offset
	arr[Mesh.ARRAY_VERTEX] = vx
	var cu := (arr[Mesh.ARRAY_CUSTOM0] as PackedFloat32Array).duplicate()
	for i in range(cu.size() / 4):
		cu[i * 4] += pivot_offset.x
		cu[i * 4 + 1] += pivot_offset.y
		cu[i * 4 + 2] += pivot_offset.z
	arr[Mesh.ARRAY_CUSTOM0] = cu
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return out


## Parses every `generic_fruit_*` catalog key listed in biomes/FRUIT.md.
static func _parse_fruit_md_keys(md_text: String) -> PackedStringArray:
	var seen := {}
	var rx := RegEx.new()
	rx.compile("`(generic_fruit_[a-z0-9_]+)`")
	for m: RegExMatch in rx.search_all(md_text):
		seen[m.get_string(1)] = true
	var keys := PackedStringArray()
	for k: String in seen.keys():
		keys.append(k)
	keys.sort()
	return keys


## Probe analogue of the biome kits' HCHK.fruit: checks every fruiting Xanadu species has drawn fruit geometry.
static func _probe_xanadu_drawn_fruit(protos_by_sp: Dictionary, required_species: Array) -> Dictionary:
	var missing: Array = []
	for sp_v: Variant in required_species:
		var sp := str(sp_v)
		if int(protos_by_sp.get(sp, 0)) <= 0:
			missing.append(sp)
	return {"ok": missing.is_empty(), "missing": missing}


func _process(_dt: float) -> bool:
	if ran:
		print("FAIL  fruit_test aborted on a runtime script error")
		quit(1)
		return true
	ran = true

	# 1. PER-FORM TESTS: triangle budgets per LOD, stalk within 2 cm of attach point, CW winding, determinism, normal maps
	print("--- 1. Parametric fruit forms (Hero / Mid / Far LODs) ---")
	for form: String in KFruit.FORMS:
		var b_hero := KFruit.build_form_buf(form, {}, 0, 101)
		var b_mid := KFruit.build_form_buf(form, {}, 1, 101)
		var b_far := KFruit.build_form_buf(form, {}, 2, 101)
		var m_hero := b_hero.to_mesh()
		var m_mid := b_mid.to_mesh()
		var th := b_hero.tris()
		var tm := b_mid.tris()
		var tf := b_far.tris()
		ok("form '%s' LOD triangle budgets (hero %d in [%d..%d], mid %d in [%d..%d], far %d == 0)" % [
			form, th, KFruit.HERO_TRI_MIN, KFruit.HERO_TRI_MAX, tm, KFruit.MID_TRI_MIN, KFruit.MID_TRI_MAX, tf],
			th >= KFruit.HERO_TRI_MIN and th <= KFruit.HERO_TRI_MAX and tm >= KFruit.MID_TRI_MIN and tm <= KFruit.MID_TRI_MAX and tm < th and tf == 0)

		var w_cw := winding_share(m_hero, false)
		var w_rev := winding_share(m_hero, true)
		ok("form '%s' Vulkan CW front-face winding (%.4f; negative reversed %.4f)" % [form, w_cw, w_rev],
			w_cw > 0.995 and w_rev < 0.01)

		# Lift standalone unit form to y = 2.0 m so its hanging body is above ground, and audit stalk top <= 2 cm of attach pivot
		var lifted := _mutate_fruit_mesh(m_hero, Vector3(0, 2.0, 0), Vector3(0, 2.0, 0))
		var aud := KFruit.audit_mesh(lifted)
		ok("form '%s' stalk top within 2 cm of attach point (gap %.4f m)" % [form, float(aud["worst_stalk_gap_m"])],
			bool(aud["ok"]) and float(aud["worst_stalk_gap_m"]) <= 0.02)

		# Determinism, normal map & papery lantern library texture
		var m_hero2 := KFruit.build_form(form, {}, 0, 101)
		var nt := KFruit.normal_tex(form)
		var mat := KFruit.material({"form": form})
		var papery_ok := true
		if form == "lantern":
			papery_ok = bool(mat.get_shader_parameter("has_albedo")) and mat.get_shader_parameter("albedo_tex") != null and bool(mat.get_shader_parameter("has_normal"))
		ok("form '%s' deterministic build, 128x128 normal map & kfruit.gdshader material" % form,
			mesh_hash(m_hero) == mesh_hash(m_hero2) and nt != null and nt.get_width() == 128 and mat.shader != null and papery_ok)

	# Negative: a fruit moved 5 cm off its twig attach point MUST fail audit_mesh
	var good_pod := _mutate_fruit_mesh(KFruit.build_form("pod", {}, 0, 7), Vector3(0, 2.0, 0), Vector3(0, 2.0, 0))
	var detached_pod := _mutate_fruit_mesh(good_pod, Vector3(0.05, -0.04, 0.0), Vector3.ZERO)
	var aud_detached := KFruit.audit_mesh(detached_pod)
	ok("  negative: a fruit moved off its twig attach point fails (gap %.3f m > 0.02 m)" % float(aud_detached["worst_stalk_gap_m"]),
		not bool(aud_detached["ok"]) and float(aud_detached["worst_stalk_gap_m"]) > 0.02)

	# 2. KLPLANT TREE ATTACHMENT (INCLUDING BRANCH-HUNG CACAO), TRUNK/GROUND CLEARANCE, AND CAULIFLORY WELD (0.06..0.10 m)
	print("--- 2. KLPLANT fruiting Xanadu species & cauliflory weld ---")
	for sp: String in KLPLANT_FRUIT_SPECIES:
		var pr := KLX.preset(sp)
		var g := KLPlant.new(pr)
		var built := g.build(KLPlantLib.variant_seed(7, "xa." + sp, 0))
		var fms: Array = built["fruit_meshes"]
		var fts: Array = built["fruit_tris"]
		var fcnt := int(built["fruit_count"])
		var bp: Array = built["bole_profile"]
		var aud_t := KFruit.audit_mesh(fms[0], bp, false) if fms.size() >= 2 else {"ok": false}
		var detail := "fruits=%d, tris=%s, stalk_gap=%.4f m, min_y=%.2f m, where=%s" % [
			fcnt, str(fts), float(aud_t.get("worst_stalk_gap_m", 9.0)), float(aud_t.get("min_y", -9.0)),
			str((pr.get("fruit", {}) as Dictionary).get("where", ""))]
		ok("KLPLANT '%s' bears %d attached fruit clear of trunk & ground (%s)" % [sp, fcnt, detail],
			fcnt >= (2 if HANDS.has(sp) else 5) and fms.size() == 2 and int(fts[0]) > int(fts[1]) and int(fts[1]) > 0 and bool(aud_t["ok"])
			and (sp != "cacao" or str((pr["fruit"] as Dictionary).get("where", "")) == "branches"))

		if sp == "arbutus":
			# Negative 2: fruit buried inside the trunk cylinder fails trunk-clearance check!
			var b_mid_row: Array = bp[bp.size() / 2]
			var trunk_pt := Vector3(float(b_mid_row[2]), float(b_mid_row[0]), float(b_mid_row[3]))
			var in_trunk := _mutate_fruit_mesh(KFruit.build_form("bunch", {}, 0, 3), trunk_pt, trunk_pt)
			var aud_trunk := KFruit.audit_mesh(in_trunk, bp, false)
			ok("  negative: fruit inside trunk cylinder fails (inside_trunk=%d)" % int(aud_trunk["inside_trunk"]),
				not bool(aud_trunk["ok"]) and int(aud_trunk["inside_trunk"]) > 0)
			# Negative 3: fruit below ground fails ground-clearance check!
			var below_g := _mutate_fruit_mesh(fms[0], Vector3(0, -10.0, 0), Vector3(0, -10.0, 0))
			var aud_ground := KFruit.audit_mesh(below_g, bp, false)
			ok("  negative: fruit below ground fails (below_ground=%d)" % int(aud_ground["below_ground"]),
				not bool(aud_ground["ok"]) and int(aud_ground["below_ground"]) > 0)

	# Cauliflory bole-weld invariant (0.06..0.10 m inside bole, e.g. Eastern Abyss scalefruit) + floating negative
	var cauli_pr := KLX.preset("whorlolive")
	var sf_spec := (KFruit.CATALOG_FRUITS["generic_fruit_scalefruit"] as Dictionary).duplicate(true)
	sf_spec["where"] = "bole"
	sf_spec["cauliflory"] = true
	sf_spec["count"] = [6, 9]
	sf_spec["min_sep"] = 0.22
	cauli_pr["fruit"] = sf_spec
	var cauli_built := KLPlant.new(cauli_pr).build(KLPlantLib.variant_seed(7, "ea.scalefruit", 0))
	var cauli_fms: Array = cauli_built["fruit_meshes"]
	var cauli_bp: Array = cauli_built["bole_profile"]
	var aud_cauli := KFruit.audit_mesh(cauli_fms[0], cauli_bp, true) if cauli_fms.size() >= 2 else {"ok": false}
	var wmin := float(aud_cauli.get("weld_min_m", 0.0))
	var wmax := float(aud_cauli.get("weld_max_m", 0.0))
	ok("cauliflory pods (scalefruit) welded 0.06..0.10 m inside bole (fruits=%d, %.3f..%.3f m)" % [int(cauli_built["fruit_count"]), wmin, wmax],
		int(cauli_built["fruit_count"]) >= 4 and bool(aud_cauli["ok"]) and wmin >= 0.06 - 1e-3 and wmax <= 0.10 + 1e-3 and int(aud_cauli.get("bad_welds", 1)) == 0)
	if cauli_fms.size() >= 2 and (cauli_fms[0] as ArrayMesh).get_surface_count() > 0:
		var float_cauli := _mutate_fruit_mesh(cauli_fms[0], Vector3(0.16, 0.0, 0.0), Vector3(0.16, 0.0, 0.0))
		var aud_float := KFruit.audit_mesh(float_cauli, cauli_bp, true)
		ok("  negative: cauliflorous pod floating outside bole fails weld check (bad_welds=%d)" % int(aud_float.get("bad_welds", 0)),
			not bool(aud_float["ok"]) and int(aud_float.get("bad_welds", 0)) > 0)

	# 3. DISK CACHE, SWAP SWITCH, AND FAR-TIER IMPOSTOR FOLD
	print("--- 3. Disk cache, KRATOR_LPLANT_FRUIT switch & far-tier impostors ---")
	KLPlantLib.clear_cache()
	var h0 := int(KLPlantLib.disk_stats["hits"])
	var v_cold: Array = KLPlantLib.variants("xa.lanterntree", 5151, 1, 3, false)
	KLPlantLib.clear_cache()
	var v_warm: Array = KLPlantLib.variants("xa.lanterntree", 5151, 1, 3, false)
	var vc: Dictionary = v_cold[0]
	var vw: Dictionary = v_warm[0]
	ok("disk cache persists and reloads baked fruit meshes (%d hits, count %d == %d, tris %s == %s)" % [
		int(KLPlantLib.disk_stats["hits"]) - h0, int(vc["fruit_count"]), int(vw["fruit_count"]), str(vc["fruit_tris"]), str(vw["fruit_tris"])],
		bool(vw.get("cached", false)) and int(vw["fruit_count"]) > 10 and str(vc["fruit_tris"]) == str(vw["fruit_tris"])
		and (vw["fruit_meshes"] as Array).size() == 2)

	var ip_no := KLPlantSwap._impostor_parts((vc["meshes"] as Array)[2], KLPlantLib.preset("xa.lanterntree"))
	var ip_yes := KLPlantSwap._impostor_parts((vc["meshes"] as Array)[2], KLPlantLib.preset("xa.lanterntree"), (vc["fruit_meshes"] as Array)[1])
	ok("far-tier impostor bake folds mid fruit mesh in as part 3 (2 parts off -> %d parts on)" % ip_yes.size(),
		ip_no.size() == 2 and ip_yes.size() == 3)

	# 4. EVERY FRUITING SPECIES IN biomes/FRUIT.md CATALOGUED, MAPPED & DRAWN (plus negatives)
	print("--- 4. biomes/FRUIT.md catalog & Xanadu drawn-fruit probe ---")
	var repo_root := ProjectSettings.globalize_path("res://").path_join("..")
	var fruit_md := FileAccess.get_file_as_string(repo_root.path_join("biomes/FRUIT.md"))
	var catalog_js := FileAccess.get_file_as_string(repo_root.path_join("kits/catalog/krator-master-furniture-generic-fruit.js"))
	var md_keys := _parse_fruit_md_keys(fruit_md)
	var uncat: Array = []
	var unmapped: Array = []
	var bad_cat_mesh: Array = []
	for ck in md_keys:
		if not catalog_js.contains("key: '" + ck + "'"):
			uncat.append(ck)
		if not KFruit.CATALOG_FRUITS.has(ck):
			unmapped.append(ck)
		else:
			var spec: Dictionary = KFruit.CATALOG_FRUITS[ck]
			var bh := KFruit.build_form_buf(str(spec["form"]), spec, 0, ck.hash())
			var bm := KFruit.build_form_buf(str(spec["form"]), spec, 1, ck.hash())
			if bh.tris() < KFruit.HERO_TRI_MIN or bh.tris() > KFruit.HERO_TRI_MAX or bm.tris() <= 0:
				bad_cat_mesh.append("%s:%d/%d" % [ck, bh.tris(), bm.tris()])
	ok("every catalog fruit in biomes/FRUIT.md (%d keys) exists in generic-fruit.js, maps to KFruit, and builds in budget" % md_keys.size(),
		md_keys.size() >= 45 and uncat.is_empty() and unmapped.is_empty() and bad_cat_mesh.is_empty(),
		"uncat=%s unmapped=%s bad=%s" % [str(uncat), str(unmapped), str(bad_cat_mesh)])

	# Test KLPlantSwap with KRATOR_LPLANT_FRUIT=0 (negative: the 8 swapped Xanadu fruiting species lose fruit) vs "*" (all drawn!)
	var prev_env := OS.get_environment("KRATOR_LPLANT_FRUIT")
	var dummy := BoxMesh.new()
	var make_mock_protos := func() -> Array:
		var P := {}
		var B := {}
		for sp: String in KLPLANT_FRUIT_SPECIES:
			var h_pk := "0|%s|0|2" % sp
			var m_pk := "0|%s|0|1" % sp
			P[h_pk] = {"H": 7.5, "crown_r": 3.5, "parts": [{"mesh": dummy, "material": null}]}
			P[m_pk] = {"H": 6.0, "crown_r": 3.0, "parts": [{"mesh": dummy, "material": null}]}
			B[sp] = {"hero": [h_pk], "mid": [m_pk]}
		# Non-KLPLANT Xanadu fruiting species stay the kit's (the lotus; pitaya, opuntia and violetplantain are grown since 2026-12-26)
		for kit_sp: String in ["lotus"]:
			var k_pk := "0|%s|0|2" % kit_sp
			P[k_pk] = {"H": 3.0, "crown_r": 1.5, "parts": [{"mesh": dummy, "material": null, "kit_fruit": true}]}
			B[kit_sp] = {"hero": [k_pk], "mid": []}
		return [P, B]

	var count_drawn_fruit := func(P: Dictionary, B: Dictionary) -> Dictionary:
		var counts := {}
		for sp: String in B.keys():
			var n_f := 0
			for pk_v: Variant in ((B[sp] as Dictionary).get("hero", []) as Array):
				for pt_v: Variant in ((P[str(pk_v)] as Dictionary).get("parts", []) as Array):
					var pt: Dictionary = pt_v
					if bool(pt.get("lplant_fruit", false)) or bool(pt.get("kit_fruit", false)):
						n_f += KLPlantSwap._tri_count(pt["mesh"] as Mesh)
			counts[sp] = n_f
		return counts

	var all_xa_fruiting := ["whorlolive", "wingnut", "cacao", "lanterntree", "arbutus", "pitaya", "opuntia", "violetplantain", "lotus"]

	OS.set_environment("KRATOR_LPLANT_FRUIT", "0")
	var m_off: Array = make_mock_protos.call()
	KLPlantSwap.swap_protos(m_off[0], m_off[1], KLPlantSwap.keys_for(PackedStringArray(["*"])), 7)
	var probe_off := _probe_xanadu_drawn_fruit(count_drawn_fruit.call(m_off[0], m_off[1]), all_xa_fruiting)
	ok("  negative: with KRATOR_LPLANT_FRUIT=0, the 8 swapped species draw no fruit and fail the probe (missing=%s)" % str(probe_off["missing"]),
		not bool(probe_off["ok"]) and (probe_off["missing"] as Array).size() == 8)

	OS.set_environment("KRATOR_LPLANT_FRUIT", "")
	var m_on: Array = make_mock_protos.call()
	var sw_on := KLPlantSwap.swap_protos(m_on[0], m_on[1], KLPlantSwap.keys_for(PackedStringArray(["*"])), 7)
	var probe_on := _probe_xanadu_drawn_fruit(count_drawn_fruit.call(m_on[0], m_on[1]), all_xa_fruiting)
	# Also verify Mid prototype (far tier > 90 m) carries 0 fruit mesh parts!
	var mid_fruit_parts := 0
	for sp: String in KLPLANT_FRUIT_SPECIES:
		for pt_v: Variant in ((m_on[0]["0|%s|0|1" % sp] as Dictionary)["parts"] as Array):
			if bool((pt_v as Dictionary).get("lplant_fruit", false)):
				mid_fruit_parts += 1
	ok("by default (KRATOR_LPLANT_FRUIT unset), all 9 fruiting Xanadu species draw fruit, and far-tier mid protos carry 0 fruit meshes (hero_tris=%d, mid_tris=%d)" % [
		int(sw_on["fruit_tris_hero"]), int(sw_on["fruit_tris_mid"])],
		bool(probe_on["ok"]) and int(sw_on["fruit_protos"]) == 8 and mid_fruit_parts == 0)

	OS.set_environment("KRATOR_LPLANT_FRUIT", prev_env)

	# 5. STAGE 2: BIOME KIT ITEM UPGRADE ON IMPORT (biome_import.gd & world_import.gd) + NEGATIVES
	print("--- 5. Biome kit fruit upgrade on import (KratorBiome & KratorWorld) ---")
	var prev_kit_env := OS.get_environment("KRATOR_KIT_FRUIT")
	OS.set_environment("KRATOR_KIT_FRUIT", "")
	if FileAccess.file_exists("res://data/rift/biome.json"):
		var b_rift := KratorBiome.build("res://data/rift/biome.json")
		var r_rep: Dictionary = b_rift.get_meta("report", {})
		var r_up := 0
		var r_tris_ok := true
		for ch: Node in b_rift.get_node("Items").get_children():
			if ch.has_meta("krator_fruit"):
				r_up += 1
				var mm_r := (ch as MultiMeshInstance3D).multimesh
				var fmeta: Dictionary = mm_r.mesh.get_meta("kfruit", {})
				if int(fmeta.get("hero_tris", 0)) < KFruit.HERO_TRI_MIN or int(fmeta.get("mid_tris", 0)) < KFruit.MID_TRI_MIN:
					r_tris_ok = false
		ok("KratorBiome upgrades rift/biome.json pod & ball items (%d cell nodes, %d item recs)" % [
			r_up, int((r_rep.get("counts", {}) as Dictionary).get("fruit_items", 0))],
			r_up > 0 and int((r_rep.get("counts", {}) as Dictionary).get("fruit_items", 0)) > 0 and r_tris_ok)
		b_rift.free()

	for wcase: Array in [
		["res://data/world-nhighlands/world.json", ["generic_fruit_lantern_pod", "generic_fruit_rowan"]],
		["res://data/world-crater-drylands/world.json", ["generic_fruit_fireseed", "generic_fruit_parasol_pine", "generic_fruit_yucca"]],
		["res://data/world-sedesert/world.json", ["generic_fruit_tuna"]],
		["res://data/biome-testbed/xanadu/steppe/world.json", ["generic_fruit_cacao", "generic_fruit_arbutus", "generic_fruit_whorl_olive", "generic_fruit_pitaya"]],
	]:
		var wp := str(wcase[0])
		if not FileAccess.file_exists(wp):
			continue
		var w := KratorWorld.build(wp)
		var cats := {}
		var sedesert_pods_kept_foliage := true
		var nhl_night_glow_kept := false
		for ch: Node in w.get_node("Items").get_children():
			var mmi := ch as MultiMeshInstance3D
			var kmeta: Dictionary = mmi.get_meta("krator", {})
			var sm := mmi.material_override as ShaderMaterial
			if mmi.has_meta("krator_fruit"):
				cats[str(mmi.get_meta("krator_fruit"))] = true
				if wp.contains("nhighlands") and str(kmeta.get("name", "")) in ["lantern", "bulb"]:
					var nk_v = sm.get_shader_parameter("night_k")
					if nk_v is Vector2 and (nk_v as Vector2).y > 0.5:
						nhl_night_glow_kept = true
			elif str(kmeta.get("kit", "")) == "sedesert" and str(kmeta.get("name", "")) == "pods":
				if sm == null or sm.shader != KratorBiome.FOLIAGE:
					sedesert_pods_kept_foliage = false
		var missing_c: Array = []
		for want_c: String in (wcase[1] as Array):
			if not cats.has(want_c):
				missing_c.append(want_c)
		var extra_ok := sedesert_pods_kept_foliage and (not wp.contains("nhighlands") or nhl_night_glow_kept)
		ok("KratorWorld upgrades %s -> %s" % [wp.trim_prefix("res://data/"), str(cats.keys())],
			missing_c.is_empty() and extra_ok, "missing=%s" % str(missing_c))
		w.free()

	# Paired negative: KRATOR_KIT_FRUIT=0 leaves raw exported meshes untouched (0 krator_fruit nodes)
	OS.set_environment("KRATOR_KIT_FRUIT", "0")
	if FileAccess.file_exists("res://data/world-nhighlands/world.json"):
		var w_off := KratorWorld.build("res://data/world-nhighlands/world.json")
		var n_up_off := 0
		for ch: Node in w_off.get_node("Items").get_children():
			if ch.has_meta("krator_fruit"):
				n_up_off += 1
		ok("  negative: KRATOR_KIT_FRUIT=0 leaves kit items un-upgraded (krator_fruit=%d)" % n_up_off, n_up_off == 0)
		w_off.free()
	OS.set_environment("KRATOR_KIT_FRUIT", prev_kit_env)

	# 6. SHADER INCLUDE & FROST CHECK
	var sh_text := FileAccess.get_file_as_string("res://krator/fruit/kfruit.gdshader")
	ok("kfruit.gdshader includes atmos, lod, fire & frost, pendulum Rodrigues swing, papery albedo/veins, bloom, gloss, and backlight",
		sh_text.contains("atmos.gdshaderinc") and sh_text.contains("lod.gdshaderinc")
		and sh_text.contains("fire.gdshaderinc") and sh_text.contains("frost.gdshaderinc")
		and sh_text.contains("kfruit_rodrigues") and sh_text.contains("albedo_tex")
		and sh_text.contains("bloom_strength") and sh_text.contains("backlight_exposure") and sh_text.contains("skin_gloss"))

	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
