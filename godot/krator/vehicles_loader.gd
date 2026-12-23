# Prototype & Library-Surface Loader for all Krator Vessels, Mechs, Walkers & Vehicles (`res://data/vehicles`).
# Reads `vehicles-manifest.json` + `<collection>.glb` + `<collection>.glb.json` exported by `tools/vehicles_pack.py`,
# upgrades materials onto `KratorKmat` (`library.gdshader` / `library_twosided.gdshader` / `library_cutout.gdshader`)
# using each kit's own `tex/pack.json` (Ring Sea, Port, Eternian, Xanadu, Mechs, Motor-Vehicles, Catalog) plus
# generated 2D painted sail/banner/flight-deck PNGs (`res://data/vehicles/gen_tex/*.png`), and bakes zero-triangle
# `UV2` procedural edge bevels onto structural hulls, chassis, and armor plates.
class_name KratorVehiclesLoader
extends RefCounted

var data_dir := "res://data/vehicles"
var repo_root := ""
var load_textures := true

var manifest: Dictionary = {}
var collection_ids: Array = []
var loaded_collections := {}
var missing_collections := {}
var pack_cache := {}     # abs_tex_dir -> pack["families"] Dictionary
var tex_cache := {}      # abs_file_path -> Texture2D
var protos := {}         # "<colId>:<pieceKey>#<v>" -> { "surfaces": Array, "meta": Dictionary }
## optional: "<colId>:<pieceKey>#<v>" -> true. When set, ensure_collection prepares only these prototypes (the bevel bake
## is the costly part of a 450-piece pack); empty, every prototype as before (Esper's interiors take 20 of catalog-props)
var only_protos := {}
## the library surfaces' crease bevel (KratorKmat.bake_crease_uv2: a CPU pass on every surface); a caller whose pieces are
## organic (godot/guari/gu_fauna.gd: animals) turns it off, as the bevel draws no edge on a body and the bake is the load's cost
var bevel := true


func _init(p_data_dir := "res://data/vehicles") -> void:
	data_dir = p_data_dir.trim_suffix("/")
	repo_root = ProjectSettings.globalize_path("res://..").trim_suffix("/")
	var mpath := data_dir + "/vehicles-manifest.json"
	if FileAccess.file_exists(mpath):
		var m = KData.read_json(mpath)
		if m is Dictionary:
			manifest = m
			if manifest.get("order") is Array:
				for cid_v in (manifest["order"] as Array):
					collection_ids.append(str(cid_v))
			elif manifest.get("collections") is Dictionary:
				collection_ids = (manifest["collections"] as Dictionary).keys()
				collection_ids.sort()


func get_collection_info(col_id: String) -> Dictionary:
	var cols: Dictionary = manifest.get("collections", {})
	return cols.get(col_id, {}) if cols.has(col_id) else {}


func get_proto(col_id: String, key: String, variant := 0) -> Dictionary:
	if not ensure_collection(col_id):
		return {}
	var exact := "%s:%s#%d" % [col_id, key, variant]
	if protos.has(exact):
		return protos[exact]
	var fallback := "%s:%s#0" % [col_id, key]
	return protos.get(fallback, {})


func ensure_all() -> int:
	var ok_cnt := 0
	for cid_v in collection_ids:
		if ensure_collection(str(cid_v)):
			ok_cnt += 1
	return ok_cnt


func ensure_collection(col_id: String) -> bool:
	if loaded_collections.has(col_id):
		return true
	if missing_collections.has(col_id):
		return false

	var glb_path := "%s/%s.glb" % [data_dir, col_id]
	var meta_path := "%s/%s.glb.json" % [data_dir, col_id]
	if not FileAccess.file_exists(glb_path) or KratorGalleryNav.is_lfs_pointer(glb_path):
		missing_collections[col_id] = true
		return false

	var meta_doc: Dictionary = {}
	if FileAccess.file_exists(meta_path):
		var md = KData.read_json(meta_path)
		if md is Dictionary:
			meta_doc = md

	var proto_table: Dictionary = meta_doc.get("prototypes", {})
	var shard_order: Array = []
	var shard_keys := {}
	var default_glb := "%s.glb" % col_id

	for pkey_v in proto_table:
		var pkey := str(pkey_v)
		if not only_protos.is_empty() and not only_protos.has("%s:%s" % [col_id, pkey]):
			continue
		var pmeta_s: Dictionary = proto_table[pkey]
		var s_file := str(pmeta_s.get("glb", default_glb))
		if s_file == "":
			s_file = default_glb
		if not shard_keys.has(s_file):
			shard_keys[s_file] = []
			shard_order.append(s_file)
		(shard_keys[s_file] as Array).append(pkey)

	if shard_order.is_empty() and only_protos.is_empty():
		shard_order.append(default_glb)
		shard_keys[default_glb] = []

	for sf_v in shard_order:
		var sf_path := "%s/%s" % [data_dir, str(sf_v)]
		if not FileAccess.file_exists(sf_path) or KratorGalleryNav.is_lfs_pointer(sf_path):
			missing_collections[col_id] = true
			return false

	# catalog-props already builds 6 mm geometric chamfers (KF.setForm({chamfer:0.006})) and plants are organic:
	# skipping the 26 mm ship-hull UV2 crease bevel preserves thin furniture profiles and loads ~15x faster.
	var col_bevel := bevel and not (col_id in ["catalog-props", "plants"])
	var indexed := 0
	var total_mats := 0

	for sf_v in shard_order:
		var s_file := str(sf_v)
		var sf_path := "%s/%s" % [data_dir, s_file]
		var keys_in_shard: Array = shard_keys[s_file]

		var doc := GLTFDocument.new()
		var state := GLTFState.new()
		preload("res://krator/glb_mips.gd").want(state)
		var err := doc.append_from_file(sf_path, state)
		if err != OK:
			missing_collections[col_id] = true
			return false

		# Read GLTFState nodes + ImporterMesh arrays directly (skipping doc.generate_scene(), which runs
		# expensive meshoptimizer LOD + mikktspace tangent + shadow-mesh passes on every surface!).
		var gnodes: Array = state.get_nodes()
		var gmeshes: Array = state.get_meshes()
		if gnodes.is_empty():
			missing_collections[col_id] = true
			return false

		var node_idx_by_name := {}
		for ni in gnodes.size():
			var gn: GLTFNode = gnodes[ni]
			if gn.original_name != "" and not node_idx_by_name.has(gn.original_name):
				node_idx_by_name[gn.original_name] = ni
			if gn.resource_name != "" and not node_idx_by_name.has(gn.resource_name):
				node_idx_by_name[gn.resource_name] = ni

		# with only_protos set, only the materials those prototypes use are prepared (their textures are the load's cost)
		var needed := {}
		if not only_protos.is_empty():
			for pkey_n in keys_in_shard:
				var nn := str((proto_table[pkey_n] as Dictionary).get("node", ""))
				var pni: int = int(node_idx_by_name.get(nn, node_idx_by_name.get(nn.validate_node_name(), -1)))
				if pni < 0:
					continue
				var pgn: GLTFNode = gnodes[pni]
				for cni in pgn.children:
					var cgn: GLTFNode = gnodes[int(cni)]
					if cgn.mesh >= 0 and cgn.mesh < gmeshes.size():
						var im_n: ImporterMesh = (gmeshes[cgn.mesh] as GLTFMesh).mesh
						if im_n != null:
							for si_n in im_n.get_surface_count():
								var m_n := im_n.get_surface_material(si_n)
								if m_n != null:
									needed[m_n] = true

		var mat_swap := _build_material_map(state, needed)
		total_mats += mat_swap.size()

		for pkey_v in keys_in_shard:
			var pkey := str(pkey_v)
			var pmeta: Dictionary = proto_table[pkey]
			var node_name := str(pmeta.get("node", ""))
			var pni2: int = int(node_idx_by_name.get(node_name, node_idx_by_name.get(node_name.validate_node_name(), -1)))
			if pni2 < 0:
				continue
			var pgn2: GLTFNode = gnodes[pni2]

			var surfaces: Array = []
			var surf_summaries: Array = pmeta.get("surfaces", [])
			var s_idx := 0
			for cni2 in pgn2.children:
				var cgn2: GLTFNode = gnodes[int(cni2)]
				if cgn2.mesh < 0 or cgn2.mesh >= gmeshes.size():
					continue
				var im: ImporterMesh = (gmeshes[cgn2.mesh] as GLTFMesh).mesh
				if im == null:
					continue
				for si in im.get_surface_count():
					var s_meta: Dictionary = surf_summaries[s_idx] if s_idx < surf_summaries.size() else {}
					var orig_mat := im.get_surface_material(si)
					var mat: Material = mat_swap.get(orig_mat, orig_mat)

					var arrays := im.get_surface_arrays(si)
					var is_glass := bool(s_meta.get("glass", false))
					var is_emissive := bool(s_meta.get("emissive", false))
					var is_foam := bool(s_meta.get("foam", false))
					var non_struct := bool(s_meta.get("nonStructural", false))
					var skip_bevel := is_glass or is_emissive or is_foam or non_struct

					if col_bevel and not skip_bevel and mat is ShaderMaterial:
						var sm := mat as ShaderMaterial
						if KratorKmat.is_lib(sm.shader) and sm.shader != KratorKmat.LIB_CUTOUT:
							if KratorKmat.bake_crease_uv2(arrays):
								mat = KratorKmat.beveled(sm, 0.026)

					var am := ArrayMesh.new()
					am.add_surface_from_arrays(im.get_surface_primitive_type(si), arrays)
					if mat != null:
						am.surface_set_material(0, mat)
					KratorCook.upload_throttle(KratorCook.mesh_bytes(arrays))   # a worker's uploads a slice a frame

					var idx_arr: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
					var tri_cnt := int(idx_arr.size() / 3) if idx_arr.size() > 0 else int((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3)
					surfaces.append({
						"arrays": arrays,
						"array_mesh": am,
						"material": mat,
						"tris": tri_cnt,
						"fam": s_meta.get("fam", null),
						"lib": s_meta.get("lib", null),
						"tex_dir": s_meta.get("texDir", null),
						"gen_tex": s_meta.get("genTex", null),
						"glass": is_glass,
						"emissive": is_emissive,
						"foam": is_foam,
						"non_structural": non_struct,
					})
					s_idx += 1

			if not surfaces.is_empty():
				protos["%s:%s" % [col_id, pkey]] = {
					"surfaces": surfaces,
					"meta": pmeta,
				}
				indexed += 1

	loaded_collections[col_id] = {
		"collectionId": col_id,
		"prototypes": indexed,
		"materials": total_mats,
	}
	return true


func _get_pack_families(tex_rel: String) -> Dictionary:
	if tex_rel == "":
		return {}
	var abs_dir := repo_root + "/" + tex_rel.trim_prefix("/")
	if pack_cache.has(abs_dir):
		return pack_cache[abs_dir]
	var pjson := abs_dir + "/pack.json"
	if not FileAccess.file_exists(pjson):
		pack_cache[abs_dir] = {}
		return {}
	var doc = KData.read_json(pjson)
	var fams: Dictionary = {}
	if doc is Dictionary and (doc as Dictionary).get("families") is Dictionary:
		fams = (doc as Dictionary)["families"]
	pack_cache[abs_dir] = fams
	return fams


func _load_tex(abs_path: String, role := "albedo") -> Texture2D:
	if tex_cache.has(abs_path):
		return tex_cache[abs_path]
	if not FileAccess.file_exists(abs_path):
		return null
	var t := KratorCook.texture_file(abs_path, role)
	tex_cache[abs_path] = t
	return t


func _build_material_map(state: GLTFState, needed: Dictionary = {}) -> Dictionary:
	var swap := {}
	var gmats: Array = state.json.get("materials", [])
	var imported: Array = state.get_materials()
	var abs_gen_dir := ProjectSettings.globalize_path(data_dir + "/gen_tex").trim_suffix("/")

	for i in mini(gmats.size(), imported.size()):
		var gmat: Dictionary = gmats[i]
		var imp: Material = imported[i]
		if imp == null:
			continue
		if not needed.is_empty() and not needed.has(imp):
			continue
		var ex: Dictionary = gmat.get("extras", {})
		var bm := imp as BaseMaterial3D
		var base_col := bm.albedo_color if bm != null else Color.WHITE

		var is_foam := bool(ex.get("foam", false))
		var is_glass := bool(ex.get("glass", false))
		var is_emissive := bool(ex.get("emissive", false))
		var double_sided := bool(ex.get("doubleSided", gmat.get("doubleSided", true)))
		var alpha_cut := float(ex.get("alphaCutout", 0.0))
		var tint_on := bool(ex.get("tint", true))
		var gain := float(ex.get("gain", 1.0))

		var uvs_arr: Array = ex.get("uvScale", [1.0, 1.0]) if ex.get("uvScale") is Array else [1.0, 1.0]
		var uvo_arr: Array = ex.get("uvOffset", [0.0, 0.0]) if ex.get("uvOffset") is Array else [0.0, 0.0]
		var uv_sc := Vector3(
			float(uvs_arr[0]) if uvs_arr.size() >= 1 else 1.0,
			float(uvs_arr[1]) if uvs_arr.size() >= 2 else 1.0,
			1.0
		)
		var uv_of := Vector3(
			float(uvo_arr[0]) if uvo_arr.size() >= 1 else 0.0,
			float(uvo_arr[1]) if uvo_arr.size() >= 2 else 0.0,
			0.0
		)

		var rough_v := float(ex.get("roughness", bm.roughness if bm != null else 0.72))
		var metal_v := float(ex.get("metalness", bm.metallic if bm != null else 0.0))

		# 1. Ring Sea bow/wake foam
		if is_foam:
			var fmat := StandardMaterial3D.new()
			fmat.resource_name = "foam"
			fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			fmat.cull_mode = BaseMaterial3D.CULL_DISABLED
			fmat.albedo_color = Color(0.90, 0.96, 0.96, 0.34)
			fmat.roughness = 0.88
			fmat.metallic = 0.0
			fmat.vertex_color_use_as_albedo = false
			swap[imp] = fmat
			continue

		var tex_rel := str(ex.get("texDir", "")) if ex.get("texDir") != null else ""
		var fam_key := str(ex.get("fam", "")) if ex.get("fam") != null else ""
		var gen_tex_file := str(ex.get("genTex", "")) if ex.get("genTex") != null else ""

		# 2. Transparent cockpit/cabin/bridge/cabinet glass (binds packed glass texture when available!)
		if is_glass:
			var g_mat := StandardMaterial3D.new()
			g_mat.resource_name = "glass"
			g_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			g_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			var gl_op := clampf(float(ex.get("opacity", base_col.a if base_col.a < 0.99 else 0.38)), 0.18, 0.78)
			g_mat.albedo_color = Color(base_col.r, base_col.g, base_col.b, gl_op)
			g_mat.roughness = clampf(rough_v, 0.04, 0.28)
			g_mat.metallic = clampf(metal_v if ex.has("metalness") else 0.24, 0.0, 0.65)
			g_mat.metallic_specular = 0.88
			g_mat.vertex_color_use_as_albedo = true
			g_mat.vertex_color_is_srgb = false
			if load_textures and tex_rel != "" and fam_key != "":
				var gfams := _get_pack_families(tex_rel)
				if gfams.has(fam_key):
					var gF: Dictionary = gfams[fam_key]
					var gfiles: Dictionary = gF.get("files", {})
					if gfiles.has("map"):
						var gat := _load_tex(repo_root + "/" + tex_rel.trim_prefix("/") + "/" + str(gfiles["map"]), "albedo")
						if gat != null:
							g_mat.albedo_texture = gat
			swap[imp] = g_mat
			continue

		# 3. Emissive lamps, optics, navigation lanterns, illuminated dials & plasma cells (linear HDR unlit on library shader!)
		if is_emissive:
			var em_sm := ShaderMaterial.new()
			em_sm.shader = KratorKmat.LIB_CUTOUT if alpha_cut > 0.0 else KratorKmat.LIB_TWOSIDED
			var has_lens_tex := false
			if load_textures and gen_tex_file != "":
				var g_em_tex := _load_tex(abs_gen_dir + "/" + gen_tex_file, "albedo")
				if g_em_tex != null:
					em_sm.set_shader_parameter("albedo_tex", g_em_tex)
					if alpha_cut > 0.0:
						em_sm.set_shader_parameter("alpha_test", alpha_cut)
					has_lens_tex = true
			if not has_lens_tex and load_textures and tex_rel != "" and fam_key != "":
				var lfams := _get_pack_families(tex_rel)
				if lfams.has(fam_key):
					var lF: Dictionary = lfams[fam_key]
					var lfiles: Dictionary = lF.get("files", {})
					if lfiles.has("map"):
						var ltex := _load_tex(repo_root + "/" + tex_rel + "/" + str(lfiles["map"]), "albedo")
						if ltex != null:
							em_sm.set_shader_parameter("albedo_tex", ltex)
							has_lens_tex = true
			em_sm.set_shader_parameter("has_albedo", has_lens_tex)
			em_sm.set_shader_parameter("has_normal", false)
			em_sm.set_shader_parameter("has_rough", false)
			em_sm.set_shader_parameter("use_nrc", false)
			em_sm.set_shader_parameter("unlit", true)
			em_sm.set_shader_parameter("tint", tint_on)
			em_sm.set_shader_parameter("uv_scale", uv_sc)
			em_sm.set_shader_parameter("uv_offset", uv_of)
			var em_col := Color.WHITE
			if bm != null and bm.emission_enabled and bm.emission.get_luminance() > 0.02:
				em_col = bm.emission.srgb_to_linear()
			elif base_col.get_luminance() > 0.02:
				em_col = base_col.srgb_to_linear()
			var boost := 1.85 * maxf(0.5, gain)
			em_sm.set_shader_parameter("colour", Vector3(em_col.r * boost, em_col.g * boost, em_col.b * boost))
			em_sm.set_meta("krator", {"fam": fam_key, "emissive": true})
			swap[imp] = em_sm
			continue

		# 4. Generated 2D canvas PNGs (painted Ring Sea sails with alpha cutout, Iziz legion banners, carrier deck)
		if load_textures and gen_tex_file != "":
			var gtex := _load_tex(abs_gen_dir + "/" + gen_tex_file, "albedo")
			if gtex != null:
				var gsm := ShaderMaterial.new()
				gsm.shader = KratorKmat.LIB_CUTOUT if alpha_cut > 0.0 else (KratorKmat.LIB_TWOSIDED if double_sided else KratorKmat.LIB)
				gsm.set_shader_parameter("albedo_tex", gtex)
				gsm.set_shader_parameter("has_albedo", true)
				gsm.set_shader_parameter("has_normal", false)
				gsm.set_shader_parameter("has_rough", false)
				gsm.set_shader_parameter("use_nrc", false)
				gsm.set_shader_parameter("roughness_k", rough_v)
				gsm.set_shader_parameter("metal", metal_v)
				gsm.set_shader_parameter("tint", tint_on)
				gsm.set_shader_parameter("uv_scale", uv_sc)
				gsm.set_shader_parameter("uv_offset", uv_of)
				gsm.set_shader_parameter("colour", Vector3(gain, gain, gain))
				if alpha_cut > 0.0:
					gsm.set_shader_parameter("alpha_test", alpha_cut)
				gsm.set_meta("krator", {"fam": fam_key, "gen_tex": gen_tex_file, "cutout": alpha_cut > 0.0})
				swap[imp] = gsm
				continue

		# 5. Pack-backed library PBR / NRC / Detail map (`tex/pack.json`)
		if load_textures and tex_rel != "" and fam_key != "":
			var pfams := _get_pack_families(tex_rel)
			if pfams.has(fam_key):
				var F: Dictionary = pfams[fam_key]
				var abs_td := repo_root + "/" + tex_rel.trim_prefix("/")
				var psm := KratorKmat._material(F, imp, abs_td, tex_cache, double_sided)
				psm.set_shader_parameter("tint", tint_on)
				psm.set_shader_parameter("uv_scale", uv_sc)
				psm.set_shader_parameter("uv_offset", uv_of)
				var lin_base := base_col.srgb_to_linear()
				psm.set_shader_parameter("colour", Vector3(lin_base.r * gain, lin_base.g * gain, lin_base.b * gain))
				if bool(ex.get("triplanar", false)):
					var sc_arr: Array = F.get("scale", [0.4, 0.4]) if F.get("scale") is Array else [0.4, 0.4]
					var sc_m := maxf(0.05, float(sc_arr[0]) if sc_arr.size() >= 1 else 0.4)
					psm.set_shader_parameter("triplanar", true)
					psm.set_shader_parameter("tri_per_m", 1.0 / sc_m)
					psm.set_shader_parameter("tri_gain", 1.0)
				# For mapOnly detail packs (mechs, catalog, motor-vehicles without roughnessMap/nrcMap), bind library normal/roughness maps when present on disk, else material scalars!
				var files: Dictionary = F.get("files", {})
				var has_r := (int(F.get("packVersion", 1)) == 2 and files.has("nrcMap")) or files.has("roughnessMap")
				var has_n := (int(F.get("packVersion", 1)) == 2 and files.has("nrcMap")) or files.has("normalMap")
				var lib_id := str(F.get("lib", ""))
				if (not has_n or not has_r) and lib_id != "":
					var lib_dir := repo_root + "/core/materials/" + (lib_id if lib_id.begins_with("patterns/") else ("library/" + lib_id))
					if not has_n:
						var n_cand := lib_dir + "/normal.jpg"
						if not FileAccess.file_exists(n_cand):
							n_cand = lib_dir + "/normal.png"
						if FileAccess.file_exists(n_cand):
							var ntex := _load_tex(n_cand, "normal")
							if ntex != null:
								psm.set_shader_parameter("normal_tex", ntex)
								psm.set_shader_parameter("has_normal", true)
								has_n = true
					if not has_r and FileAccess.file_exists(lib_dir + "/roughness.png"):
						var rtex := _load_tex(lib_dir + "/roughness.png", "data")
						if rtex != null:
							psm.set_shader_parameter("rough_tex", rtex)
							psm.set_shader_parameter("has_rough", true)
							has_r = true
				if not has_r:
					psm.set_shader_parameter("roughness_k", rough_v)
				elif ex.has("specular") and rough_v < 0.48:
					# Scale matte library roughness down for glazed ceramic, lacquer, jade, obsidian, nacre, water & gilt metals
					psm.set_shader_parameter("roughness_k", clampf(rough_v / 0.52, 0.16, 1.0))
				if ex.has("specular"):
					psm.set_shader_parameter("specular_k", clampf(float(ex["specular"]), 0.0, 1.0))
				if not F.has("metal") or ex.has("metalness"):
					psm.set_shader_parameter("metal", metal_v)
				swap[imp] = psm
				continue

		# 6. Plain linear vertex-colored surface on KratorKmat library shader (consistent AgX / weathering / bevel pipeline!)
		var vsm := ShaderMaterial.new()
		vsm.shader = KratorKmat.LIB_TWOSIDED if double_sided else KratorKmat.LIB
		vsm.set_shader_parameter("has_albedo", false)
		vsm.set_shader_parameter("has_normal", false)
		vsm.set_shader_parameter("has_rough", false)
		vsm.set_shader_parameter("use_nrc", false)
		vsm.set_shader_parameter("tint", tint_on)
		vsm.set_shader_parameter("roughness_k", rough_v)
		vsm.set_shader_parameter("metal", metal_v)
		var lb := base_col.srgb_to_linear()
		vsm.set_shader_parameter("colour", Vector3(lb.r * gain, lb.g * gain, lb.b * gain))
		vsm.set_meta("krator", {"fam": fam_key, "vertex_only": true})
		swap[imp] = vsm

	return swap
