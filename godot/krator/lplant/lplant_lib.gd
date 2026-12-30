extends RefCounted
## KLPLANT's library: a preset baked once into K variants (each with its LOD meshes) and the Realistic Tree material
## that draws them (shaders/realistic_tree.gdshader). Variants are cached per (preset, world seed, K): every field, test
## and graft that asks for the same plant shares the same meshes.
##   var lib := KLPlantLib.variants("bush", 7, 4)       # [{meshes: [lod0, lod1, lod2], tris, material, centre, radius, ...}]
##   var m := KLPlantLib.material(preset, centre, radius, {"large_wind_power": 0.0})

const KLPlant := preload("res://krator/lplant/lplant.gd")
const KLPresets := preload("res://krator/lplant/lplant_presets.gd")
const KRand := preload("res://tests/rand/krand.gd")
const KProcMesh := preload("res://krator/kproc_mesh.gd")
const KFruit := preload("res://krator/fruit/kfruit.gd")
const KratorCook := preload("res://krator/cook.gd")
const SHADER := preload("res://shaders/realistic_tree.gdshader")

## THE CROWN'S LIGHT (the owner, 2026-12-25: "the medium distance plants here seem too pastel-colored and contrast with the darker foreground
## green"): shaders/lib/crown_light.gdshaderinc, for the trees and their far cards alike. --old-crown-light draws both as they were
const CROWN_THICK := 1.6            # what a light loses from a crown's rim to its heart, in e-folds
static var _old_light := -1

static var _cache := {}
static var _shared := {}


static func old_light() -> bool:
	if _old_light < 0:
		_old_light = 1 if OS.get_cmdline_user_args().has("--old-crown-light") else 0
	return _old_light == 1


## a crown's half width and its height over its centre (m), from a mesh of the tree: the wood stands inside its leaves
static func crown_half(mesh: Mesh, centre: Vector3) -> Vector2:
	var b := mesh.get_aabb()
	return Vector2(maxf(0.05, (b.size.x + b.size.z) * 0.25), maxf(0.05, b.end.y - centre.y))


## the seed of variant v of a preset in a world: core/rand's hash of (the world, the preset's name, v)
static func variant_seed(world_seed: int, preset_name: String, v: int) -> int:
	return KRand.hash_ints(KRand.child(world_seed, preset_name), [v])


## K variants of a preset, baked once (the build is bounded by the preset's max_gen and max_modules)
## with_mat false: the meshes only (safe on a worker: no texture is made); the caller makes each material on the main
## thread with material(by_name(preset), centre, radius)
static func variants(preset_name: String, world_seed: int, k: int, lods: int = 3, with_mat: bool = true) -> Array:
	var key := "%s|%d|%d|%d%s" % [preset_name, world_seed, k, lods, "" if with_mat else "|bare"]
	if _cache.has(key):
		return _cache[key]
	var pr := KLPresets.by_name(preset_name)
	var g: KLPlant = null
	# the disk cache (the owner, 2026-12-17, on the load time: a Xanadu bake was 18 to 24 s cold): keyed by the preset itself
	# and the method's source, so a change to either bakes again
	var dk := _disk_key(preset_name, pr, world_seed, lods)
	var out: Array = []
	for v in range(k):
		var vs := variant_seed(world_seed, preset_name, v)
		var b := _disk_load(dk, v, lods)
		if b.is_empty():
			if g == null:
				g = KLPlant.new(pr)
			b = g.build(vs, lods)
			_disk_save(dk, v, b)
		b["seed"] = vs
		if with_mat:
			b["material"] = material(pr, b["centre"], b["radius"], {}, crown_half((b["meshes"] as Array)[0], b["centre"]))
			if pr.has("fruit"):
				var wp := float(pr.get("wind_power", 0.08))
				b["fruit_material"] = KFruit.material(pr["fruit"], {"tree_wind_power": wp})
				b["fruit_mid_material"] = KFruit.material(pr["fruit"], {"tree_wind_power": wp, "mid_lod": true})
		out.append(b)
	_cache[key] = out
	return out


const DISK_DIR := "user://lplant_cache/"
const NS_FILES := {
	"oi.": ["lplant_oidong.gd"],
	"op.": ["lplant_opal.gd"],
	"lb.": ["lplant_oidong.gd", "lplant_labyrinth.gd"],
	"ctb.": ["lplant_oidong.gd", "lplant_ctb.gd"],
	"ae.": ["lplant_oidong.gd", "lplant_arideast.gd"],
	"rf.": ["lplant_oidong.gd", "lplant_rift.gd"],
	"rr.": ["lplant_oidong.gd", "lplant_riftrim.gd"],
	"tb.": ["lplant_oidong.gd", "lplant_tectonic.gd"],
	"fb.": ["lplant_oidong.gd", "lplant_firebliss.gd"],
	"rs.": ["lplant_oidong.gd", "lplant_ringsea.gd"],
	"cd.": ["lplant_oidong.gd", "lplant_crater.gd"],
	"eh.": ["lplant_oidong.gd", "lplant_ehighlands.gd"],
	"gp.": ["lplant_oidong.gd", "lplant_godstep.gd"],
	"sr.": ["lplant_oidong.gd", "lplant_savannah.gd"],
	"nc.": ["lplant_oidong.gd", "lplant_necanyons.gd"],
	"hl.": ["lplant_oidong.gd", "lplant_hl.gd"],
	"wr.": ["lplant_oidong.gd", "lplant_wr.gd"],
	"na.": ["lplant_oidong.gd", "lplant_na.gd"],
	"sp.": ["lplant_oidong.gd", "lplant_sp.gd"],
	"dd.": ["lplant_oidong.gd", "lplant_dd.gd"],
	"bi.": ["lplant_oidong.gd", "lplant_bi.gd"],
	"mc.": ["lplant_oidong.gd", "lplant_mc.gd"],
	"sh.": ["lplant_oidong.gd", "lplant_sh.gd"],
	"av.": ["lplant_oidong.gd", "lplant_av.gd"],
	"tr.": ["lplant_oidong.gd", "lplant_tr.gd"],
	"gs.": ["lplant_oidong.gd", "lplant_gs.gd"],
	"ns.": ["lplant_oidong.gd", "lplant_ns.gd"],
	"ar.": ["lplant_oidong.gd", "lplant_ar.gd"],
	"ct.": ["lplant_oidong.gd", "lplant_ct.gd"],
	"rp.": ["lplant_oidong.gd", "lplant_rp.gd"],
	"nw.": ["lplant_oidong.gd", "lplant_nw.gd"],
	"ph.": ["lplant_oidong.gd", "lplant_ph.gd"],
	"db.": ["lplant_oidong.gd", "lplant_db.gd"],
	"no.": ["lplant_oidong.gd", "lplant_no.gd"],
	"sc.": ["lplant_oidong.gd", "lplant_sc.gd"],
	"kr.": ["lplant_oidong.gd", "lplant_kr.gd"],
	"ol.": ["lplant_oidong.gd", "lplant_ol.gd"],
	"cb.": ["lplant_oidong.gd", "lplant_cb.gd"],
	"lx.": ["lplant_oidong.gd", "lplant_lx.gd"],
}
static var _src_hash := ""
static var _ns_hash := {}
static var disk_stats := {"hits": 0, "misses": 0}


## the disk cache's key for a preset's variants: off with KRATOR_LPLANT_CACHE=0
static func _disk_key(preset_name: String, pr: Dictionary, world_seed: int, lods: int) -> String:
	if OS.get_environment("KRATOR_LPLANT_CACHE") == "0" or pr.is_empty():
		return ""
	if _src_hash == "":
		var s := ""
		for f: String in ["lplant.gd", "lplant_presets.gd", "lplant_xanadu.gd", "lplant_lib.gd"]:
			s += FileAccess.get_file_as_string("res://krator/lplant/" + f)
		s += FileAccess.get_file_as_string("res://krator/fruit/kfruit.gd")
		s += FileAccess.get_file_as_string("res://krator/fruit/kfruit.gdshader")
		_src_hash = s.md5_text()
	var sh := _src_hash
	for ns_pfx: String in NS_FILES.keys():
		if preset_name.begins_with(ns_pfx):
			if not _ns_hash.has(ns_pfx):
				var ns_src := ""
				for fn: String in (NS_FILES[ns_pfx] as Array):
					ns_src += FileAccess.get_file_as_string("res://krator/lplant/" + fn)
				_ns_hash[ns_pfx] = ns_src.md5_text()
			sh += str(_ns_hash[ns_pfx])
			break
	return ("%s|%s|%d|%d|%s%s" % [preset_name, var_to_str(pr), world_seed, lods, sh, "|old trunks" if KLPlant.old_trunks else ""]).md5_text()


static func _disk_path(dk: String, v: int, li: int) -> String:
	return "%s%s_v%d_l%d.res" % [DISK_DIR, dk, v, li]


static func _disk_fruit_path(dk: String, v: int, fi: int) -> String:
	return "%s%s_v%d_fl%d.res" % [DISK_DIR, dk, v, fi]


static func _disk_load(dk: String, v: int, lods: int) -> Dictionary:
	if dk == "":
		return {}
	var meshes: Array = []
	var tris: Array = []
	for li in range(lods):
		var p := _disk_path(dk, v, li)
		if not FileAccess.file_exists(p):
			disk_stats["misses"] += 1
			return {}
		var m := ResourceLoader.load(p, "ArrayMesh", ResourceLoader.CACHE_MODE_IGNORE) as ArrayMesh
		if m == null or not m.has_meta("tris"):
			disk_stats["misses"] += 1
			return {}
		meshes.append(m)
		tris.append(int(m.get_meta("tris")))
	var m0: ArrayMesh = meshes[0]
	var f_meshes: Array = []
	var f_tris: Array = []
	var f_cnt := int(m0.get_meta("fruit_count")) if m0.has_meta("fruit_count") else 0
	if f_cnt > 0:
		for fi in 2:
			var fp := _disk_fruit_path(dk, v, fi)
			if not FileAccess.file_exists(fp):
				disk_stats["misses"] += 1
				return {}
			var fm := ResourceLoader.load(fp, "ArrayMesh", ResourceLoader.CACHE_MODE_IGNORE) as ArrayMesh
			if fm == null or not fm.has_meta("tris"):
				disk_stats["misses"] += 1
				return {}
			f_meshes.append(fm)
			f_tris.append(int(fm.get_meta("tris")))
	disk_stats["hits"] += 1
	return {"meshes": meshes, "tris": tris, "fruit_meshes": f_meshes, "fruit_tris": f_tris, "fruit_count": f_cnt,
		"centre": m0.get_meta("centre"), "radius": float(m0.get_meta("radius")),
		"height": float(m0.get_meta("height")), "cached": true}


static func _disk_save(dk: String, v: int, b: Dictionary) -> void:
	if dk == "":
		return
	DirAccess.make_dir_recursive_absolute(DISK_DIR)
	var meshes: Array = b["meshes"]
	var f_cnt := int(b.get("fruit_count", 0))
	for li in meshes.size():
		var m := meshes[li] as ArrayMesh
		if m == null:
			return
		m.set_meta("tris", int((b["tris"] as Array)[li]))
		m.set_meta("centre", b["centre"])
		m.set_meta("radius", float(b["radius"]))
		m.set_meta("height", float(b["height"]))
		m.set_meta("fruit_count", f_cnt)
		ResourceSaver.save(m, _disk_path(dk, v, li), ResourceSaver.FLAG_COMPRESS)
	if f_cnt > 0:
		var fm_arr: Array = b.get("fruit_meshes", [])
		var ft_arr: Array = b.get("fruit_tris", [])
		for fi in mini(2, fm_arr.size()):
			var fm := fm_arr[fi] as ArrayMesh
			if fm == null:
				continue
			fm.set_meta("tris", int(ft_arr[fi]))
			ResourceSaver.save(fm, _disk_fruit_path(dk, v, fi), ResourceSaver.FLAG_COMPRESS)


## the textures every material of the method shares: the light gradient (dark inside the crown, warm at its rim: read by how much of
## the light comes through to the leaf), the per-plant tint gradient, the wind noise
static func _shared_tex() -> Dictionary:
	if not _shared.is_empty():
		return _shared
	var lg := Gradient.new()
	lg.set_color(0, Color(0.30, 0.33, 0.30))
	lg.set_color(1, Color(1.0, 0.98, 0.92))
	lg.add_point(0.55, Color(0.72, 0.74, 0.68))
	var lt := GradientTexture1D.new()
	lt.gradient = lg
	var rg := Gradient.new()
	rg.set_color(0, Color(0.86, 0.92, 0.80))
	rg.set_color(1, Color(1.08, 1.02, 0.86))
	rg.add_point(0.5, Color(0.96, 1.0, 0.94))
	var rt := GradientTexture1D.new()
	rt.gradient = rg
	var nz := FastNoiseLite.new()
	nz.seed = 1213
	nz.frequency = 0.02
	var wt := NoiseTexture2D.new()
	wt.width = 256
	wt.height = 256
	wt.seamless = true
	wt.noise = nz
	var rn := Gradient.new()
	rn.set_color(0, Color(0.88, 0.88, 0.88))
	rn.set_color(1, Color(1.06, 1.04, 1.02))
	var rnt := GradientTexture1D.new()
	rnt.gradient = rn
	_shared = {"light": lt, "rand": rt, "rand_n": rnt, "wind": wt}
	return _shared


## a preset by its name (the presets' table, for a caller that baked bare variants)
static func preset(preset_name: String) -> Dictionary:
	return KLPresets.by_name(preset_name)


## ... as its middle and far shapes are dressed: the same, but for the few whose leaf picture is for near by only (lplant_xanadu.gd BOUGH_NEAR)
static func far_preset(preset_name: String) -> Dictionary:
	if not far_differs(preset_name):
		return preset(preset_name)
	var sub := preset_name.substr(3)
	if preset_name.begins_with("xa."):
		return (load("res://krator/lplant/lplant_xanadu.gd") as Script).call("preset", sub, true)
	return (load("res://krator/lplant/lplant_oidong.gd") as Script).call("preset", sub.get_slice("@", 0), sub.get_slice("@", 1) if sub.contains("@") else "mature", true)


static func far_differs(preset_name: String) -> bool:
	return bool((load("res://krator/lplant/lplant_xanadu.gd") as Script).call("far_differs", preset_name))


## the Realistic Tree material for one variant: its crown's centre and reach set (the page left
## distance_from_center_factor without a default), the preset's library card and bark. half: crown_half's, so a column's and a parasol's
## crown are measured by their own shape (a ball of the crown's reach where it is not given)
static func material(pr: Dictionary, centre: Vector3, radius: float, over: Dictionary = {}, half: Vector2 = Vector2.ZERO) -> ShaderMaterial:
	var sh := _shared_tex()
	var m := ShaderMaterial.new()
	m.shader = SHADER
	var leaf_id := str(pr.get("leaf", "card.orchard.small"))
	var has_maps := not leaf_id.contains("/")
	var leaf := _leaf_tex(leaf_id)
	if leaf != null:
		m.set_shader_parameter("leaf_texture", leaf)
		# a set with its own back-lit pass (translucency.png) and leaf normal draws them; the rest glow with their colour
		var back := KProcMesh.tex(leaf_id, "translucency") if has_maps else null
		m.set_shader_parameter("leaf_scattering_texture", back if back != null else leaf)
		var leaf_n := KProcMesh.tex(leaf_id, "normal") if has_maps else null
		if leaf_n != null:
			m.set_shader_parameter("leaf_normal", leaf_n)
			m.set_shader_parameter("leaf_normal_map_depth", float(pr.get("leaf_normal_depth", 1.0)))
	# the bark: a library set, or a kit's own map by its path (its relief then from the library set bark_n names),
	# its pattern's contrast raised about its mean by bark_con
	var bark := str(pr.get("bark", "bark.smooth"))
	var ba := _leaf_tex(bark, float(pr.get("bark_con", 1.0)), float(pr.get("bark_sat", 1.0)))
	var b_id := str(pr.get("bark_n", bark)) if bark.contains("/") else bark
	var bn := KProcMesh.tex(b_id, "normal")
	var br := KProcMesh.tex(b_id, "roughness")
	if ba != null:
		m.set_shader_parameter("trunk_albedo", ba)
	if bn != null:
		m.set_shader_parameter("trunk_normal", bn)
	if br != null:
		m.set_shader_parameter("trunk_rough_tex", br)
		m.set_shader_parameter("has_trunk_rough", true)
	var bt: Color = pr.get("bark_tint", Color.WHITE)
	m.set_shader_parameter("trunk_tint", Vector3(bt.r, bt.g, bt.b))
	m.set_shader_parameter("light_gradient", sh["light"])
	# the per-plant gradient is greenish (a leaf's): a preset of another colour asks for a neutral one
	m.set_shader_parameter("random_gradient", sh["rand_n"] if bool(pr.get("neutral_rand", false)) else sh["rand"])
	m.set_shader_parameter("wind_texture", sh["wind"])
	m.set_shader_parameter("leaf_atlas_cells", 3.0 if int(pr.get("leaf_cells", 9)) == 9 else 1.0)
	var tint: Color = pr.get("tint", Color.WHITE)
	m.set_shader_parameter("leaf_tint", Vector3(tint.r, tint.g, tint.b))
	# `scatter`: the back light's tint of a set photographed back-lit (its map already is the glow's colour)
	var sct: Color = pr.get("scatter", Color(tint.r * 1.5, tint.g * 1.4, tint.b * 0.8))
	m.set_shader_parameter("scatter_tint", Vector3(sct.r, sct.g, sct.b))
	m.set_shader_parameter("leaf_center_position", centre)
	m.set_shader_parameter("distance_from_center_factor_offset", -centre)
	m.set_shader_parameter("distance_from_center_factor", maxf(0.1, radius))
	if old_light():
		m.set_shader_parameter("old_crown_light", true)
	elif half.x > 0.0 and half.y > 0.0:
		var r := maxf(0.1, radius)
		var k := Vector3(r / half.x, r / half.y, r / half.x)
		m.set_shader_parameter("distance_from_center_factor_scale", k)
		m.set_shader_parameter("distance_from_center_factor_offset", -centre * k)
		m.set_shader_parameter("crown_thick", CROWN_THICK * r / pow(half.x * half.x * half.y, 1.0 / 3.0))
	# a leaf's own wind is small: a bush is 1.5 m, the page's tree twenty (0.08 lifts an outer card's tip ~5 cm at most)
	m.set_shader_parameter("wind_power", float(pr.get("wind_power", 0.08)))
	m.set_shader_parameter("random_scale_power", 0.16)
	# a preset's own shader values (a pale blossom wants more front light than a green leaf)
	var psh: Dictionary = pr.get("shader", {})
	for k: String in psh.keys():
		m.set_shader_parameter(k, psh[k])
	for k: String in over.keys():
		m.set_shader_parameter(k, over[k])
	if not old_light():
		m.set_shader_parameter("leaf_cut_far", preset_cut_far(pr, over))
	return m


## how high a leaf picture's alpha is cut in its smaller sizes, so that a crown keeps its leaf from afar: leaf_cuts.json, measured by
## tools/lplant_leaf_cuts.py on each picture (Vector4(-1 ..): not measured, cut as beside the eye)
static var _leaf_cuts: Dictionary = _read_leaf_cuts()


static func _read_leaf_cuts() -> Dictionary:
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://krator/lplant/leaf_cuts.json"))
	return (j as Dictionary).get("pictures", {}) if j is Dictionary else {}


static func leaf_cut_far(pic: String, cut: float, cells: int) -> Vector4:
	var by_cells: Dictionary = (_leaf_cuts.get(pic, {}) as Dictionary).get("cells", {})
	var row: Variant = (by_cells.get(str(cells), {}) as Dictionary).get("%.2f" % cut)
	if row is Array and (row as Array).size() == 4:
		return Vector4(float(row[0]), float(row[1]), float(row[2]), float(row[3]))
	return Vector4(-1.0, -1.0, -1.0, -1.0)


## ... of a preset's own picture, its cut and the cells of its sheet as its shader values have them
static func preset_cut_far(pr: Dictionary, over: Dictionary = {}) -> Vector4:
	var psh: Dictionary = (pr.get("shader", {}) as Dictionary).merged(over, true)
	var mode := int(psh.get("leaf_uv_mode", 0))
	var cells := 1 if mode == 1 else (2 if mode == 2 else int(psh.get("leaf_atlas_cells", 3.0 if int(pr.get("leaf_cells", 9)) == 9 else 1.0)))
	return leaf_cut_far(str(pr.get("leaf", "card.orchard.small")), float(psh.get("leaf_alpha_scissors_threshold", 0.4)), cells)


static var _sheet_cache := {}


## a leaf sheet: a library set's albedo by its id, or a kit's own sheet by its path from the repo's root (a 3 x 3 atlas,
## e.g. biomes/xanadu/tex/willow.albedo.webp: the frost willow's hanging fronds, which no library card draws; or a kit's
## bark, biomes/xanadu/tex/bark0.albedo.webp, the whorl stripes). con > 1 spreads each channel about its mean (a pattern's
## contrast, its mean kept, so the species' tint still lands)
static func _leaf_tex(id: String, con: float = 1.0, sat: float = 1.0) -> Texture2D:
	if not id.contains("/"):
		return KProcMesh.tex(id, "albedo")
	var ck := "%s|%.2f|%.2f" % [id, con, sat]
	if _sheet_cache.has(ck):
		return _sheet_cache[ck]
	var p := ProjectSettings.globalize_path("res://").path_join("../" + id)
	var rp := KratorCook.resolve_lfs_path(p)
	var t: Texture2D = null
	var mode := KratorKmat.vram_mode()
	var pack_on := mode != "none" and OS.get_environment("KRATOR_GLB_VRAM_PACK") != "0"
	var adjusted := absf(con - 1.0) > 0.01 or absf(sat - 1.0) > 0.01
	if FileAccess.file_exists(rp):
		if pack_on and not adjusted:
			t = KratorCook.texture_file(p, "albedo")
		if t == null:
			var cp := ""
			if pack_on and adjusted and KratorCook.enabled():
				var h_md5 := KratorCook.file_md5(rp)
				if h_md5 != "":
					cp = "%s/tex/%s.kimg" % [KratorCook.root(), KratorCook.key(["lplant_sheet", h_md5, "%.2f" % con, "%.2f" % sat, mode])]
					var cimg := KratorCook._read_image(cp)
					if cimg != null:
						t = ImageTexture.create_from_image(cimg)
		if t == null:
			var bytes := FileAccess.get_file_as_bytes(rp)
			if bytes.size() > 1024:
				var img := Image.new()
				var err := ERR_FILE_CORRUPT
				var is_webp := (bytes.size() >= 12 and bytes[0] == 0x52 and bytes[1] == 0x49 and bytes[2] == 0x46 and bytes[3] == 0x46 and bytes[8] == 0x57 and bytes[9] == 0x45 and bytes[10] == 0x42 and bytes[11] == 0x50)
				var is_png := (bytes.size() >= 4 and bytes[0] == 0x89 and bytes[1] == 0x50 and bytes[2] == 0x4E and bytes[3] == 0x47)
				var is_jpg := (bytes.size() >= 3 and bytes[0] == 0xFF and bytes[1] == 0xD8 and bytes[2] == 0xFF)
				if is_webp or id.to_lower().ends_with(".webp"):
					err = img.load_webp_from_buffer(bytes)
				elif is_png or id.to_lower().ends_with(".png"):
					err = img.load_png_from_buffer(bytes)
				elif is_jpg or id.to_lower().ends_with(".jpg") or id.to_lower().ends_with(".jpeg"):
					err = img.load_jpg_from_buffer(bytes)
				else:
					img = Image.load_from_file(rp)
					err = OK if (img != null and not img.is_empty()) else ERR_FILE_CORRUPT
				if err == OK and not img.is_empty():
					if adjusted:
						_spread_contrast(img, con, sat)
					img.generate_mipmaps()
					if pack_on:
						KratorKmat.vram(img, "albedo")
						if adjusted and KratorCook.enabled():
							var h_md5 := KratorCook.file_md5(rp)
							if h_md5 != "":
								var cp2 := "%s/tex/%s.kimg" % [KratorCook.root(), KratorCook.key(["lplant_sheet", h_md5, "%.2f" % con, "%.2f" % sat, mode])]
								KratorCook._write_image(cp2, img)
					t = ImageTexture.create_from_image(img)
	if t == null:
		push_warning("KLPLANT: sheet %s missing (an LFS pointer? git lfs pull --include=%s)" % [id, id])
	_sheet_cache[ck] = t
	return t


## con spreads each channel about its mean; sat then spreads each pixel's channels about its own grey (its colour)
static func _spread_contrast(img: Image, con: float, sat: float = 1.0) -> void:
	img.convert(Image.FORMAT_RGBA8)
	var d := img.get_data()
	var mean := [0.0, 0.0, 0.0]
	var npx := d.size() / 4
	for i in range(npx):
		for c in 3:
			mean[c] += d[i * 4 + c]
	for c in 3:
		mean[c] /= float(maxi(1, npx))
	for i in range(npx):
		var v := [0.0, 0.0, 0.0]
		for c in 3:
			var m: float = mean[c]
			v[c] = m + (float(d[i * 4 + c]) - m) * con
		var g: float = (v[0] + v[1] + v[2]) / 3.0
		for c in 3:
			d[i * 4 + c] = clampi(int(g + (float(v[c]) - g) * sat), 0, 255)
	img.set_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d)


static func clear_cache() -> void:
	_cache.clear()
