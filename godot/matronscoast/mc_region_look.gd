extends Node3D
## GODOT-NATIVE 1K-PBR REGIONAL LOOK PASS FOR MATRON'S COAST / SNAIL COAST (`4` STATIONS: `skerry`, `browsewood`, `kelpfront`, `cloudslope`)
## (`godot/matronscoast/mc_region_look.gd`).
##
## Orchestrates (`biomes/matronscoast/PLAN.md`):
##   1. `matronscoast_ground.gdshader` 1K-PBR rainforest leaf-mould, biogenic Coquina Conch-Middens, sunken opalescent
##      Mucus Silver-Highways (`0.16-0.34 m` U-grooves), and `cloudslope` 18-pool staggered shell-cemented rimstone travertine cataract.
##   2. 25-species x 5-stage 100%-terrestrial flora built with 1K alpha-scissored botanical leaf-card atlases enforcing the
##      razor-sharp `2.20 m` radula browse-line cathedral, cauliflorous `nacretree` pearl-plum bribe cords (`1.38..1.84 m`),
##      `radulathorn` opaline spine collars, calciphile `conchorchid` / `shellginger` strictly on alkaline middens (`pH >= 7.2`),
##      `velvetkelp_stub` strictly on `kelpfront` grazing bench (`<= 1.05 m`), elevated `shroud_sister_cups` sky-pond lenses
##      (`0` ground water pollution), and **strictly `0` `shroud_drum_gall`s** (`KSnailPhys.ant_exclusion_at`).
##   3. 7 endemic terrestrial fauna (`0` hexapods!): `98%` dextral + `>= 1` sinistral *Queen-Shell* `matron_towersnail`s
##      gliding on highway loops, `skerry_megachiton`, `velvet_keelslug`, `harpoon_conesnail`, `lantern_treesnail`,
##      `cloudslope`-only `shagshell_snail`, and `anvil_stork` + anvil boulders & shattered shell shards.
##   4. Hydrated `yonni.glb` Spear-Queen architecture on the 4 flattened plinth reserves, non-ASCII `KScript` plaques,
##      8 Yonni trade goods, 4 `KHazard` kinds (`poison`, `drown`, `slip` [`dose=0.0`], `thorn`), and interactive
##      `set_mist_mode("day" | "mist")` (`0` biological glow & `volumetric_fog_emission_energy == 0.0` at all hours!).

const KRand := preload("res://tests/rand/krand.gd")
const KSnailPhys := preload("res://krator/biome/snail_phys.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const WrLandformsAndCulture := preload("res://western_region/wr_landforms_and_culture.gd")
const McFloraAndLandforms := preload("res://matronscoast/mc_flora_and_landforms.gd")
const McFauna := preload("res://matronscoast/mc_fauna.gd")
const MC_GROUND_SHADER := preload("res://shaders/matronscoast_ground.gdshader")

const STATION_MODES: Dictionary = {
	"skerry": 0,
	"browsewood": 1,
	"kelpfront": 2,
	"cloudslope": 3,
}

const TRADE_GOOD_PROPS: Array[Array] = [
	["sealime", "farside_kelp_potash_coral_lime_barrel.glb"],
	["queen_shell", "kautoa_shell_money_pearl_chest.glb"],
	["pearl_plum_nacre", "pearl_nacre_ambergris_strongbox.glb"],
	["murex_purple", "bay_murex_royal_dye_amphora.glb"],
	["mucin_salve", "apothecary_antiscurvy_chest.glb"],
	["kauri_amber", "north_rim_amber_strongbox.glb"],
	["bitter_fern_alkaloid", "korona_reagent_herb_bale.glb"],
	["ochre_scrape_dye", "saffron_lichen_dye_bale.glb"],
]

var _mc_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _yonni_protos: Dictionary = {}
var _flora_protos: Dictionary = {}
var _trade_cache: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mats: Array[ShaderMaterial] = []
var _hazard_ids: Array[String] = []
var _active_hazard_world: Variant = null
var _active_station: String = ""
var _active_sampler: RefCounted = null
var _mist_mode: String = "day"
var _clock: float = 0.0

var placed_flora: Array[Dictionary] = []
var placed_trade_goods: Array[String] = []
var last_stats: Dictionary = {}


func _ready() -> void:
	name = "MatronsCoastRegionLookPass"
	set_process(true)


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "matronscoast"


static func owns_dedicated_landforms() -> bool:
	return true


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var specs: Dictionary = {
		"skerry": [Vector2(-18.0, -64.0), 8.5, Vector2(-72.0, -18.0), 3.6],
		"browsewood": [Vector2(-44.0, -28.0), 3.1, Vector2(14.0, 12.0), 2.5],
		"kelpfront": [Vector2(42.0, 28.0), 6.2, Vector2(-12.0, -14.0), 1.8],
		"cloudslope": [Vector2(80.0, 5.5), 10.6, Vector2(-18.0, 1.0), 12.8],
	}
	if not specs.has(station_id):
		return {}
	var r: Array = specs[station_id]
	var ep: Vector2 = r[0]
	var tp: Vector2 = r[2]
	var ey := maxf(float(sampler.call("terrain_h", ep.x, ep.y)), maxf(0.0, float(sampler.call("water_h", ep.x, ep.y)))) + float(r[1])
	var ty := maxf(float(sampler.call("terrain_h", tp.x, tp.y)), maxf(0.0, float(sampler.call("water_h", tp.x, tp.y)))) + float(r[3])
	return {"eye": Vector3(ep.x, ey, ep.y), "target": Vector3(tp.x, ty, tp.y)}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array[Dictionary]:
	if sampler == null:
		return []
	var rows_by_st: Dictionary = {
		"skerry": [
			["Yonni Spear-Queen Sealime Kiln Plinth", Vector2(-82.0, 46.0), 7.5, Vector2(-118.0, 78.0), 4.0],
			["West Coquina Conch-Midden & Harpoon Hollow", Vector2(-34.0, -36.0), 5.5, Vector2(-72.0, -22.0), 2.6],
		],
		"browsewood": [
			["Under the 2.20 m Browse-Line Snail Cathedral", Vector2(-26.0, -14.0), 1.85, Vector2(22.0, 16.0), 1.85],
			["Yonni Twin-Queen Trail Plinth & Anvil Stork", Vector2(74.0, -44.0), 6.5, Vector2(116.0, -78.0), 4.0],
		],
		"kelpfront": [
			["Radula-Rasped Land-Kelp Stubs Along Wrack Bench", Vector2(18.0, 26.0), 3.6, Vector2(-18.0, -6.0), 1.0],
			["Southern Frontier Wrack-Watch Plinth", Vector2(86.0, -58.0), 7.5, Vector2(126.0, -92.0), 4.2],
		],
		"cloudslope": [
			["18-Pool Shell-Tufa Rimstone Cataract & Shag-Shell Snails", Vector2(68.0, 18.0), 7.0, Vector2(-2.0, 1.0), 11.5],
			["White-Pass Queen-Shell Way-Shrine", Vector2(76.0, -44.0), 6.5, Vector2(112.0, -68.0), 3.8],
		],
	}
	var out: Array[Dictionary] = []
	for row: Array in rows_by_st.get(station_id, []):
		var ep: Vector2 = row[1]
		var tp: Vector2 = row[3]
		var ey := maxf(float(sampler.call("terrain_h", ep.x, ep.y)), 0.0) + float(row[2])
		var ty := maxf(float(sampler.call("terrain_h", tp.x, tp.y)), 0.0) + float(row[4])
		out.append({"label": "[POI] " + str(row[0]), "name": str(row[0]), "eye": Vector3(ep.x, ey, ep.y), "pos": Vector3(ep.x, ey, ep.y), "target": Vector3(tp.x, ty, tp.y), "walk": false})
	return out


func clear_pass() -> void:
	if _active_hazard_world != null and not _hazard_ids.is_empty():
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("remove"):
			for hid: String in _hazard_ids:
				hz_set.call("remove", hid)
	_hazard_ids.clear()
	_ground_mats.clear()
	_water_mats.clear()
	placed_flora.clear()
	placed_trade_goods.clear()
	_mist_mode = "day"
	_active_station = ""
	_active_sampler = null
	if _fauna != null:
		_fauna.clear_state()
	if _mc_root != null and is_instance_valid(_mc_root):
		if _mc_root.get_parent() != null:
			_mc_root.get_parent().remove_child(_mc_root)
		_mc_root.free()
	_mc_root = Node3D.new()
	_mc_root.name = "MatronsCoastActiveRoot"
	add_child(_mc_root)


func _make_flora_leaf_mat(alb_abs: String, scissor: float = 0.28) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = scissor
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = Color.WHITE
	m.albedo_texture = KitPbrHydrator.load_tex_cached(alb_abs, _tex_cache)
	m.roughness = 0.86
	m.metallic = 0.0
	m.metallic_specular = 0.12
	m.backlight_enabled = true
	m.backlight = Color(0.20, 0.24, 0.16)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.clearcoat_enabled = false
	m.emission_enabled = false
	return m


func _make_webp_triplanar_pbr(base_prefix: String, tint: Color, rough_val: float, uv_sc: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	var ta := KitPbrHydrator.load_tex_cached(base_prefix + ".albedo.webp", _tex_cache)
	if ta != null:
		m.albedo_texture = ta
	var tn := KitPbrHydrator.load_tex_cached(base_prefix + ".normal.webp", _tex_cache)
	if tn != null:
		m.normal_enabled = true
		m.normal_texture = tn
		m.normal_scale = 0.95
	var tr := KitPbrHydrator.load_tex_cached(base_prefix + ".rough.webp", _tex_cache)
	if tr != null:
		m.roughness_texture = tr
	m.roughness = maxf(rough_val, 0.82)
	m.metallic = 0.0
	m.metallic_specular = 0.12
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * uv_sc
	m.clearcoat_enabled = false
	m.emission_enabled = false
	return m


func _ensure_assets() -> void:
	if _assets_ready:
		return
	var repo := KitPbrHydrator.repo_root()
	var btex := repo + "/biomes/"
	var cbtex := repo + "/godot/data/catch-bowl/tex/"
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)

	for spec: Array in [
		["granite", "rock.granite.tor", Color(0.56, 0.57, 0.55), 0.86, 0.0, 0.44, false],
		["coquina", "ground.lakebed.shells", Color(0.84, 0.81, 0.74), 0.85, 0.0, 0.58, true],
		["tufa", "stone.travertine.tufa", Color(0.86, 0.84, 0.78), 0.84, 0.0, 0.48, false],
		["crevice_dark", "rock.wet.dark", Color(0.12, 0.13, 0.14), 0.88, 0.0, 0.65, false],
		["bark", "bark.mahogany", Color(0.84, 0.80, 0.76), 0.88, 0.0, 0.82, true],
		["foliage", "bark.mossy", Color(0.88, 0.92, 0.86), 0.86, 0.0, 0.94, true],
		["kelp", "bark.kelp.stipe", Color(0.82, 0.84, 0.66), 0.84, 0.0, 0.88, true],
		["opaline", "ground.sinter.opaline", Color(0.88, 0.92, 0.94), 0.78, 0.0, 0.95, true],
		["nacre_plum", "shell.nacre", Color(0.92, 0.88, 0.90), 0.78, 0.0, 0.95, true],
		["conch_shell", "shell.conch", Color(0.88, 0.84, 0.78), 0.82, 0.0, 0.86, true],
		["nacre_shell", "shell.nacre", Color(0.92, 0.89, 0.90), 0.80, 0.0, 0.88, true],
		["shag_shell", "fur.caribou", Color(0.76, 0.68, 0.56), 0.90, 0.0, 0.92, true],
		["snail_flesh", "skin.amphibian.warty_toad", Color(0.84, 0.80, 0.76), 0.80, 0.0, 0.92, true],
		["stork_plumage", "feather.plumage", Color(0.90, 0.90, 0.88), 0.86, 0.0, 0.90, true],
	]:
		var m := OhSereneFauna.make_pbr(
			repo + "/core/materials/library/" + str(spec[1]), tex_fn,
			spec[2] as Color, float(spec[3]), float(spec[4]), Vector3.ONE * float(spec[5]), true
		)
		m.vertex_color_use_as_albedo = bool(spec[6])
		m.vertex_color_is_srgb = true
		m.emission_enabled = false
		m.clearcoat_enabled = false
		if str(spec[0]) in ["foliage", "kelp", "conch_shell", "nacre_shell"]:
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mats[str(spec[0])] = m

	# Bespoke 1K Shell-Cemented Rimstone Travertine Collar Material & 1K Alpha-Cutout Botanical Leaf Atlases!
	_mats["tufa_rim"] = _make_webp_triplanar_pbr(btex + "crook/tex/rimstone.lip", Color(0.88, 0.81, 0.70), 0.84, 0.38)
	_mats["leaf_broad"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/cloudoak.albedo.webp", 0.28)
	_mats["leaf_maple"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/maple.albedo.webp", 0.28)
	_mats["leaf_podocarp"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/cedar.albedo.webp", 0.26)
	_mats["leaf_palm"] = _make_flora_leaf_mat(cbtex + "leaf_palm.webp", 0.28)
	_mats["leaf_fern"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/swordfern.albedo.webp", 0.28)
	_mats["leaf_strap"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/tankstrap.albedo.webp", 0.28)
	_mats["leaf_rosette"] = _make_flora_leaf_mat(btex + "crook/tex/rosette.albedo.webp", 0.26)
	_mats["leaf_wineweed"] = _make_flora_leaf_mat(btex + "farside/tex/wine0.albedo.webp", 0.24)
	_mats["leaf_coral"] = _make_flora_leaf_mat(btex + "farside/tex/coral0.albedo.webp", 0.26)
	_mats["leaf_horsetail"] = _make_flora_leaf_mat(btex + "crook/tex/horsetail.albedo.webp", 0.24)
	_mats["leaf_drape"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/drape.albedo.webp", 0.22)

	# Non-emissive weeping golden kauri amber resin (`roughness = 0.20`, `emission_enabled = false`!)
	var amb_mat := StandardMaterial3D.new()
	amb_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	amb_mat.albedo_color = Color(0.84, 0.52, 0.12, 0.86)
	amb_mat.roughness = 0.20
	amb_mat.metallic = 0.02
	amb_mat.vertex_color_use_as_albedo = true
	amb_mat.emission_enabled = false
	_mats["amber_resin"] = amb_mat

	# 3D glossy corneal eye sphere (`roughness = 0.03`, strictly exempt from matte hide rule)
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.03, 0.03, 0.04)
	eye_mat.roughness = 0.03
	eye_mat.metallic = 0.04
	eye_mat.emission_enabled = false
	_mats["cornea_eye"] = eye_mat

	# Elevated Sister-Cup rainwater lens material (`emission_enabled = false`, zero ground water pollution!)
	var lens_mat := StandardMaterial3D.new()
	lens_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lens_mat.albedo_color = Color(0.14, 0.26, 0.22, 0.82)
	lens_mat.roughness = 0.12
	lens_mat.metallic = 0.02
	lens_mat.emission_enabled = false
	_mats["sky_pond_lens"] = lens_mat

	_flora_protos = McFloraAndLandforms.build_all_prototypes(_mats)
	_yonni_protos = KitPbrHydrator.load_hydrated_kit("yonni", repo, tex_fn, _kit_mat_cache)
	_fauna = McFauna.new()
	_assets_ready = true


func _bind_ground_and_water(world_root: Node3D, station_id: String) -> void:
	var repo := KitPbrHydrator.repo_root()
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)
	var slots: Array[Array] = [
		["s0", "ground.cloudforest.litter"],
		["s1", "ground.lakebed.shells"],
		["s2", "rock.granite.tor"],
		["s3", "ground.sinter.opaline"],
		["s4", "ground.moss002"],
	]
	var st_mode := int(STATION_MODES.get(station_id, 0))
	var gnode: Node3D = world_root.get_meta("ground") as Node3D if world_root.has_meta("ground") else world_root.get_node_or_null("Ground") as Node3D
	var core_mi: MeshInstance3D = gnode as MeshInstance3D if gnode is MeshInstance3D else (gnode.get_node_or_null("Terrain") as MeshInstance3D if gnode != null else null)
	var host := get_parent()
	var far_root: Node3D = host.get("far_terrain_root") as Node3D if host != null else null

	var targets: Array = []
	if core_mi != null:
		targets.append([core_mi, true])
	if far_root != null:
		for ch: Node in far_root.get_children():
			if ch is MeshInstance3D and not ch.name.to_lower().contains("water"):
				targets.append([ch, false])

	for pair: Array in targets:
		var mi: MeshInstance3D = pair[0]
		var is_core: bool = pair[1]
		var prev := mi.material_override as ShaderMaterial
		var sm := ShaderMaterial.new()
		sm.shader = MC_GROUND_SHADER
		sm.set_shader_parameter("station_mode", st_mode)
		sm.set_shader_parameter("mist_k", 0.35)
		sm.set_shader_parameter("use_vc", true)
		if prev != null:
			for pnm: String in ["has_nc_tex", "normal_cav_tex", "nc_box", "nc_dims", "has_far_col_tex", "far_col_tex", "far_col_box"]:
				var pv: Variant = prev.get_shader_parameter(pnm)
				if pv != null:
					sm.set_shader_parameter(pnm, pv)
		if not is_core and prev != null and prev.get_shader_parameter("has_far_col_tex") == true:
			sm.set_shader_parameter("use_vc", false)
		for sl: Array in slots:
			var spref := str(sl[0])
			var ldir := repo + "/core/materials/library/" + str(sl[1])
			var ta: Texture2D = tex_fn.call(ldir + "/albedo.jpg") as Texture2D
			var tn: Texture2D = tex_fn.call(ldir + "/normal.jpg") as Texture2D
			var tr: Texture2D = tex_fn.call(ldir + "/roughness.png") as Texture2D
			if ta != null:
				sm.set_shader_parameter(spref + "_alb", ta)
			if tn != null:
				sm.set_shader_parameter(spref + "_nrm", tn)
			if tr != null:
				sm.set_shader_parameter(spref + "_rgh", tr)
		mi.material_override = sm
		_ground_mats.append(sm)

	# Bind world-space depth-feathered jade-emerald sea / coquina pool / tufa cataract water shader (`0` night glow!)
	var w_mat := OrganicLoft.make_depth_feathered_water_material(
		Color(0.07, 0.24, 0.22) if station_id != "cloudslope" else Color(0.11, 0.34, 0.32),
		Color(0.02, 0.09, 0.11),
		0.08,
		Vector2(0.05, 0.04)
	)
	_water_mats.append(w_mat)
	for root_scan: Variant in [world_root, far_root]:
		if root_scan == null:
			continue
		var stack: Array[Node] = [root_scan as Node]
		while not stack.is_empty():
			var cur: Node = stack.pop_back()
			if cur is MeshInstance3D and cur.name.to_lower().contains("water"):
				(cur as MeshInstance3D).material_override = w_mat
			for ch2: Node in cur.get_children():
				stack.append(ch2)


func _spawn_shell_rimmed_pool(
	parent: Node3D,
	pool_name: String,
	px: float,
	pz: float,
	water_y: float,
	rx: float,
	rz: float,
	rim_mat: Material,
	wat_mat: Material
) -> void:
	var collar_m := WrLandformsAndCulture._build_rim_collar_mesh(0.92, 1.18, 0.58, 3.2, 32, rim_mat, 0.09)
	var disc_m := WrLandformsAndCulture._build_disc_mesh(1.02, 32, wat_mat)
	var rim_mi := MeshInstance3D.new()
	rim_mi.name = pool_name + "_Rim"
	rim_mi.mesh = collar_m
	rim_mi.scale = Vector3(rx, 1.0, rz)
	rim_mi.position = Vector3(px, water_y - 0.36, pz)
	parent.add_child(rim_mi)

	var wat_mi := MeshInstance3D.new()
	wat_mi.name = pool_name + "_Water"
	wat_mi.mesh = disc_m
	wat_mi.scale = Vector3(rx, 1.0, rz)
	wat_mi.position = Vector3(px, water_y, pz)
	parent.add_child(wat_mi)


func _build_landforms_and_cataract(station_id: String, site: Dictionary, sampler: RefCounted) -> void:
	var lf_root := Node3D.new()
	lf_root.name = "CoquinaMiddensAndGraniteSkerries"
	_mc_root.add_child(lf_root)

	for m_v: Variant in site.get("middens", []):
		lf_root.add_child(McFloraAndLandforms.build_coquina_midden_node(
			m_v as Dictionary, sampler, _mats["coquina"], _mats["conch_shell"], _mats["crevice_dark"]
		))

	var sk_idx := 0
	for sk_v: Variant in site.get("skerries", []):
		var sk := sk_v as Dictionary
		var sx := float(sk["x"])
		var sz := float(sk["z"])
		var sy_min := McFloraAndLandforms._min_footprint_terrain_y(sampler, sx, sz, maxf(float(sk["rx"]), float(sk["rz"])) * 0.68)
		var smi := MeshInstance3D.new()
		smi.name = "GraniteSkerryStack_" + str(sk.get("id", sk_idx))
		smi.mesh = OrganicLoft.build_bevelled_rock_mesh(
			Vector3(float(sk["rx"]) * 0.68, float(sk["h"]) + 1.4, float(sk["rz"]) * 0.68),
			0.18, _mats["granite"], 501 + sk_idx * 23, 20, 12
		)
		smi.position = Vector3(sx, sy_min - 1.4, sz)
		smi.rotation.y = float(sk.get("yaw", 0.0))
		lf_root.add_child(smi)
		sk_idx += 1

	var pool_w_mat := OrganicLoft.make_depth_feathered_water_material(
		Color(0.08, 0.34, 0.32), Color(0.02, 0.14, 0.16), 0.07, Vector2(0.03, 0.03)
	)
	_water_mats.append(pool_w_mat)

	# Smooth shell-rimmed perched pools (replacing jagged 2 m terrain-grid water quads!)
	if station_id == "skerry":
		_spawn_shell_rimmed_pool(lf_root, "PerchedCoquinaEmeraldPool", -68.0, 26.0, 6.32, 8.6, 8.2, _mats["coquina"], pool_w_mat)
	elif station_id == "browsewood":
		_spawn_shell_rimmed_pool(lf_root, "MucusSealedVernalLimePool", -8.0, 22.0, 5.52, 10.2, 9.0, _mats["coquina"], pool_w_mat)
	elif station_id == "kelpfront":
		_spawn_shell_rimmed_pool(lf_root, "CoquinaWrackTideBasin", 18.0, -62.0, 4.68, 7.2, 6.8, _mats["coquina"], pool_w_mat)

	# `cloudslope` 18-Pool Staggered Shell-Cemented Rimstone Travertine Cataract, Headwall Waterfall & Plunge Tarn!
	if station_id == "cloudslope":
		var cat_root := Node3D.new()
		cat_root.name = "ShellTufaRimstoneTerraceCataract"
		lf_root.add_child(cat_root)

		var collar_m := WrLandformsAndCulture._build_rim_collar_mesh(3.8, 5.15, 0.74, 5.8, 32, _mats["tufa_rim"], 0.12)
		var disc_m := WrLandformsAndCulture._build_disc_mesh(4.35, 32, pool_w_mat)
		var st_shells := SurfaceTool.new()
		st_shells.begin(Mesh.PRIMITIVE_TRIANGLES)

		# 1. Upper Granite Spring Headwall Crags & Roaring Feeder Waterfall at `x = -61.0`
		var z_head := 6.5 * sin((-61.0 + 40.0) * 0.024)
		for side_h: float in [-1.0, 1.0]:
			var cx_h := -62.5
			var cz_h := z_head + side_h * 6.8
			var cy_h := float(sampler.call("terrain_h", cx_h, cz_h))
			var crag := WrLandformsAndCulture._build_tapered_crag_spire(
				"HeadwallSpringGraniteCrag_%s" % ("N" if side_h < 0.0 else "S"),
				sampler, cx_h, cz_h, 4.2, 8.6, 4.5, Vector2(0.8, -side_h * 0.6), _mats["granite"], 7
			)
			crag.position = Vector3(cx_h, cy_h, cz_h)
			cat_root.add_child(crag)

		# 2. 18 Staggered Crescentic Rimstone Travertine Terrace Pools (`x = -52..+55`, monotonically descending!)
		var n_pools := 18
		var prev_y := 999.0
		var pool_centers: Array[Vector3] = []
		var pool_scales: Array[Vector2] = []
		var z_offsets: Array[float] = [
			-1.4, 2.2, -2.8, 1.6, -0.8, 3.0, -2.4, 1.8, -3.1,
			2.4, -1.5, 2.9, -2.2, 1.4, -2.6, 2.0, -1.2, 0.8,
		]
		for pi: int in range(n_pools):
			var u_p := float(pi) / float(n_pools - 1)
			var px_p := lerpf(-52.0, 55.0, u_p)
			var axis_z := 6.5 * sin((px_p + 40.0) * 0.024)
			var pz_p := axis_z + z_offsets[pi]
			var gy_p := float(sampler.call("terrain_h", px_p, pz_p))
			var py_p := gy_p + 0.72
			if py_p >= prev_y - 0.68:
				py_p = prev_y - 0.82
			prev_y = py_p

			var sc_x := 0.92 + 0.34 * absf(sin(float(pi) * 1.37 + 0.5))
			var sc_z := 1.16 + 0.42 * absf(cos(float(pi) * 1.13 + 0.2))
			pool_centers.append(Vector3(px_p, py_p, pz_p))
			pool_scales.append(Vector2(sc_x, sc_z))

			var rim_mi := MeshInstance3D.new()
			rim_mi.name = "ShellTufaRimstoneDam_%d" % pi
			rim_mi.mesh = collar_m
			rim_mi.scale = Vector3(sc_x, 1.0, sc_z)
			rim_mi.position = Vector3(px_p, py_p - 0.44, pz_p)
			rim_mi.rotation.y = float(pi) * 0.48
			cat_root.add_child(rim_mi)

			var wat_mi := MeshInstance3D.new()
			wat_mi.name = "ShellTufaPoolWater_%d" % pi
			wat_mi.mesh = disc_m
			wat_mi.scale = Vector3(sc_x, 1.0, sc_z)
			wat_mi.position = Vector3(px_p, py_p, pz_p)
			cat_root.add_child(wat_mi)

			# Embed 3 fossilized giant conch shells directly into each travertine lip!
			for shi: int in range(3):
				var sha := -0.65 + float(shi) * 0.65 + sin(float(pi)) * 0.2
				var sh_pos := Vector3(px_p + cos(sha) * 4.45 * sc_x, py_p + 0.08, pz_p + sin(sha) * 4.45 * sc_z)
				var b_sh := Basis(Vector3.UP, sha + float(shi) * 1.1) * Basis(Vector3.RIGHT, 0.55)
				McFloraAndLandforms.append_raup_shell_to_st(
					st_shells, sh_pos, b_sh, 0.64 + 0.14 * float(shi % 2),
					1 if ((pi + shi) % 7 != 0) else -1, true,
					Color(0.80, 0.76, 0.68), Color(0.92, 0.88, 0.80), 3.0, 8, 8
				)

		st_shells.generate_tangents()
		var sh_mi := MeshInstance3D.new()
		sh_mi.name = "CataractEmbeddedFossilConchShells"
		var sh_m := st_shells.commit()
		if sh_m.get_surface_count() > 0:
			sh_m.surface_set_material(0, _mats["conch_shell"])
		sh_mi.mesh = sh_m
		cat_root.add_child(sh_mi)

		# Headwall feeder waterfall plunging into Pool 0
		var y_head_lip := maxf(pool_centers[0].y + 5.8, float(sampler.call("terrain_h", -60.5, z_head)) - 0.25)
		WrLandformsAndCulture._add_waterfall_curtain(
			cat_root, "CloudslopeHeadwallSpringFall",
			Vector3(-60.0, y_head_lip, z_head),
			Vector2(pool_centers[0].x + 60.0, pool_centers[0].z - z_head),
			5.4, y_head_lip - pool_centers[0].y + 0.35, 4.2, Vector3(0.42, 0.68, 0.64)
		)

		# 3. Lower Travertine-Collared Plunge Tarn at `(71.0, 0.0)` (`rx = 14.8 m, rz = 11.4 m, y = 3.12 m`)
		var tarn_y := 3.12
		_spawn_shell_rimmed_pool(cat_root, "CloudslopeLowerPlungeTarn", 71.0, 0.0, tarn_y, 14.8, 11.4, _mats["tufa_rim"], pool_w_mat)

		# 4. Cascading Whitewater Spill Curtains (`water_fall.gdshader`) over the Rimstone Lips + Soft Mist Plumes!
		for wi: int in range(0, n_pools, 2):
			var c_cur := pool_centers[wi]
			var sc_cur := pool_scales[wi]
			var c_nxt := pool_centers[wi + 1] if (wi + 1 < n_pools) else Vector3(63.0, tarn_y, 0.0)
			var dir2 := Vector2(c_nxt.x - c_cur.x, c_nxt.z - c_cur.z).normalized()
			var lip_p := Vector3(c_cur.x + dir2.x * 4.1 * sc_cur.x, c_cur.y + 0.04, c_cur.z + dir2.y * 4.1 * sc_cur.y)
			var drop_w := maxf(1.35, c_cur.y - c_nxt.y + 0.35)
			WrLandformsAndCulture._add_waterfall_curtain(
				cat_root, "RimstoneSpillWaterfall_%d" % wi,
				lip_p, dir2, 3.6 * sc_cur.y, drop_w, 1.65, Vector3(0.44, 0.70, 0.66)
			)
		# Final broad outfall curtain from Pool 17 into the Lower Plunge Tarn!
		var c_last := pool_centers[n_pools - 1]
		WrLandformsAndCulture._add_waterfall_curtain(
			cat_root, "PlungeTarnOutfallWaterfall",
			Vector3(c_last.x + 3.9, c_last.y + 0.05, c_last.z * 0.5),
			Vector2(1.0, -c_last.z * 0.08),
			5.8, maxf(1.85, c_last.y - tarn_y + 0.40), 2.4, Vector3(0.44, 0.70, 0.66)
		)

		for mi_idx: int in [0, 5, 11, 17]:
			var mp := pool_centers[mi_idx]
			WrLandformsAndCulture._add_mist_or_smoke_emitter(
				cat_root, "CataractSprayMist_%d" % mi_idx,
				mp + Vector3(2.2, 0.55, 0.0), Color(0.88, 0.94, 0.94, 0.46),
				18, 2.6, 1.5, 2.8, 4.2
			)

		# 5. 14 Grounded Mossy Granite Gorge Boulders Framing Both Cataract Banks (`0` floating edges!)
		for bi: int in range(14):
			var bx := -54.0 + float(bi) * 9.2
			var side_b := -1.0 if (bi % 2 == 0) else 1.0
			var bz := 6.5 * sin((bx + 40.0) * 0.024) + side_b * (8.4 + float(bi % 3) * 2.4)
			var b_sz := Vector3(2.8 + float(bi % 3) * 0.9, 2.1 + float(bi % 2) * 0.8, 2.4 + float(bi % 3) * 0.7)
			var by_min := McFloraAndLandforms._min_footprint_terrain_y(sampler, bx, bz, maxf(b_sz.x, b_sz.z) * 0.55)
			var bmi := MeshInstance3D.new()
			bmi.name = "GorgeBankGraniteBoulder_%d" % bi
			bmi.mesh = OrganicLoft.build_bevelled_rock_mesh(b_sz, 0.14, _mats["granite"], 901 + bi * 19, 14, 10)
			bmi.position = Vector3(bx, by_min - 0.55, bz)
			bmi.rotation.y = float(bi) * 0.85
			cat_root.add_child(bmi)


func _populate_flora(station_id: String, site: Dictionary, sampler: RefCounted) -> Array[Dictionary]:
	var flora_root := Node3D.new()
	flora_root.name = "MatronsCoastFiveStageFlora"
	_mc_root.add_child(flora_root)

	var base_seed := int(site.get("seed", 9201))
	var base_elev := float(site.get("baseElevM", 60.0))
	var xforms_by_key: Dictionary = {}
	var lens_xforms: Array[Transform3D] = []
	var tree_anchors: Array[Dictionary] = []

	var push_inst := func(sp: String, st_i: int, xf: Transform3D, meta: Dictionary) -> void:
		var k := "%s:%d" % [sp, st_i]
		if not xforms_by_key.has(k):
			xforms_by_key[k] = []
		(xforms_by_key[k] as Array).append(xf)
		placed_flora.append({
			"species": sp,
			"stage": st_i,
			"pos": xf.origin,
			"elev_asl": float(meta.get("elev_asl", base_elev + xf.origin.y)),
			"skirt_m": float(meta.get("skirt_m", 0.0)),
			"soil_ph": float(meta.get("soil_ph", 6.0)),
			"highway_dist_m": float(meta.get("highway_dist_m", 99.0)),
		})

	var res_arr: Array = site.get("reserves", [])

	# A. Main 2.20 m Browse-Line Cathedral Canopy & Anti-Radula Palms
	var st_rng := KRand.Stream.new(KRand.hash_ints(base_seed, [101]))
	var canopy_pool: Array[String] = ["nacretree", "shroud_kohekohe", "shroud_amber_kauri", "chalkfig", "saltmyrtle", "radulathorn", "misttreefern"]
	if station_id == "cloudslope":
		canopy_pool = ["cloudpodocarp", "cloudpodocarp", "misttreefern", "shroud_amber_kauri", "nacretree", "saltmyrtle"]

	var n_canopy_draws := 580 if station_id == "browsewood" else (440 if station_id == "skerry" else 380)
	for i: int in range(n_canopy_draws):
		var px := st_rng.range_f(-288.0, 288.0)
		var pz := st_rng.range_f(-288.0, 288.0)
		if station_id == "skerry" and i < 350:
			var isl_c := Vector2(-88.0, 22.0) if (i % 2 == 0) else Vector2(106.0, -4.0)
			var ia := st_rng.next() * TAU
			var ir := sqrt(st_rng.next()) * 64.0
			px = isl_c.x + cos(ia) * ir
			pz = isl_c.y + sin(ia) * ir
		elif station_id == "browsewood" and i < 110:
			# Concentrate mature cathedral gallery trees flanking the central browsewood highway vista!
			px = st_rng.range_f(-48.0, 68.0)
			pz = st_rng.range_f(-44.0, 56.0)
		elif station_id == "cloudslope" and i < 72:
			# Frame both mossy gorge walls flanking the 18-pool travertine cataract (`|z - cat_z| in [13.5, 36.0]`)!
			px = st_rng.range_f(-74.0, 86.0)
			var s_wall := -1.0 if (i % 2 == 0) else 1.0
			pz = 6.5 * sin((px + 40.0) * 0.024) + s_wall * st_rng.range_f(13.5, 36.0)

		var py := float(sampler.call("terrain_h", px, pz))
		var pw := float(sampler.call("water_h", px, pz))
		if py < maxf(1.4, pw + 0.65):
			continue
		if station_id == "kelpfront" and px < 38.0:
			continue # Keep western littoral bench open for radula-rasped landkelp stubs!
		if station_id == "cloudslope":
			var cz_g := 6.5 * sin((px + 40.0) * 0.024)
			if px >= -68.0 and px <= 92.0 and absf(pz - cz_g) < 13.0:
				continue # Keep travertine cataract channel & plunge tarn sightline clear!
		elif station_id == "browsewood" and Vector2(px + 8.0, pz - 22.0).length() < 12.2:
			continue
		elif station_id == "skerry" and Vector2(px + 68.0, pz - 26.0).length() < 10.5:
			continue

		var in_res := false
		for r_v: Variant in res_arr:
			var rr := r_v as Dictionary
			if Vector2(px - float(rr["x"]), pz - float(rr["z"])).length() < float(rr["r"]) * 1.05:
				in_res = true
				break
		if in_res:
			continue
		var mh := KSnailPhys.mucus_highway_at(px, pz, site, 0.12)
		if float(mh["distM"]) < 3.5:
			continue # Keep Mucus Silver-Highways open as vaulted aisles!
		var mid := KSnailPhys.coquina_midden_at(px, pz, site)
		if float(mid["midden01"]) > 0.55:
			continue

		var elev_asl := base_elev + maxf(0.0, py)
		var _ant_ex := KSnailPhys.ant_exclusion_at(elev_asl, float(mh["mucusCoat01"]), float(site.get("rainMm", 3900.0)))

		var sp: String = canopy_pool[int(floor(st_rng.next() * float(canopy_pool.size())))]
		var st_i := clampi(2 + int(floor(st_rng.next() * 3.0)) if st_rng.next() < 0.84 else int(floor(st_rng.next() * 2.0)), 0, 4)
		var bl := KSnailPhys.browse_line_at(px, pz, site, {"elevM": elev_asl, "silicaCollar01": 1.0 if sp == "radulathorn" else 0.0})
		var yaw := st_rng.next() * TAU
		var sc_j := lerpf(0.92, 1.12, st_rng.next())
		var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc_j), Vector3(px, py - 0.10, pz))
		push_inst.call(sp, st_i, xf, {
			"elev_asl": elev_asl,
			"skirt_m": float(bl["treeSkirtM"]),
			"soil_ph": float(mid["soilPh"]),
			"highway_dist_m": float(mh["distM"]),
		})

		if sp in McFloraAndLandforms.BROWSE_CANOPY_TREES and st_i >= 3:
			var sc_st := McFloraAndLandforms.STAGE_SCALES[st_i] * sc_j
			tree_anchors.append({"trunk_pos": Vector3(px, py, pz), "trunk_r": 0.34 * sc_st, "fork_y": py + 5.2 * sc_st})
			# Mount Paired `shroud_sister_cups` sky-pond + elevated rainwater lens welded snug into trunk fork (`0` floating epiphytes!)
			if tree_anchors.size() % 2 == 0:
				var cup_st := clampi(st_i - 1, 1, 4)
				var cup_sc := McFloraAndLandforms.STAGE_SCALES[cup_st]
				var ca := st_rng.next() * TAU
				var cup_pos := Vector3(px + cos(ca) * 0.38 * sc_st, py + 5.35 * sc_st, pz + sin(ca) * 0.38 * sc_st)
				var cup_yaw := st_rng.next() * TAU
				var cxf := Transform3D(Basis(Vector3.UP, cup_yaw), cup_pos)
				push_inst.call("shroud_sister_cups", cup_st, cxf, {"elev_asl": elev_asl + 5.35 * sc_st, "soil_ph": 6.2})
				var cup_r := 0.42 * cup_sc
				var sep := cup_r * 1.08
				var cy_b := Basis(Vector3.UP, cup_yaw)
				for s_dir: float in [-1.0, 1.0]:
					var l_pos := cup_pos + cy_b * Vector3(s_dir * sep, 0.25 * cup_sc, 0.0)
					lens_xforms.append(Transform3D(Basis().scaled(Vector3(cup_r * 0.84, 1.0, cup_r * 0.84)), l_pos))
			if tree_anchors.size() % 3 == 0:
				var ba := st_rng.next() * TAU
				var b_pos := Vector3(px + cos(ba) * 0.32 * sc_st, py + 2.45, pz + sin(ba) * 0.32 * sc_st)
				push_inst.call("nacrebracket", clampi(st_i - 1, 1, 4), Transform3D(Basis(Vector3.UP, ba), b_pos), {"elev_asl": elev_asl})

	# B. Coquina Midden Calciphiles (`conchorchid` & `shellginger` STRICTLY on `soilPh >= 7.2` middens!)
	for m_v: Variant in site.get("middens", []):
		var m_rec := m_v as Dictionary
		for mi_i: int in range(22):
			var ang := st_rng.next() * TAU
			var rr_u := lerpf(0.18, 0.78, st_rng.next())
			var cx := float(m_rec["x"]) + cos(ang) * float(m_rec["rx"]) * rr_u
			var cz := float(m_rec["z"]) + sin(ang) * float(m_rec["rz"]) * rr_u
			var mid2 := KSnailPhys.coquina_midden_at(cx, cz, site)
			if float(mid2["soilPh"]) < 7.2:
				continue
			var cy := float(sampler.call("terrain_h", cx, cz)) + float(mid2["thicknessM"]) * 0.52
			var sp_m := "conchorchid" if (mi_i % 2 == 0) else "shellginger"
			var st_m := int(floor(st_rng.next() * 5.0))
			push_inst.call(sp_m, st_m, Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(cx, cy, cz)), {
				"soil_ph": float(mid2["soilPh"]),
			})

	# C. Mucus Silver-Highway Shoulder Specialists (`slimecup` pitchers & dark-emerald `mucusmoss` cushions at `distM in [1.9, 6.2 m]`)
	for hi: int in range(160):
		var hx := st_rng.range_f(-240.0, 240.0)
		var hz := st_rng.range_f(-220.0, 220.0)
		var mh2 := KSnailPhys.mucus_highway_at(hx, hz, site, 0.12)
		var dm := float(mh2["distM"])
		if dm < 1.9 or dm > 6.2:
			continue
		var hy := float(sampler.call("terrain_h", hx, hz))
		var hw2 := float(sampler.call("water_h", hx, hz))
		if hy < maxf(0.6, hw2 + 0.25):
			continue
		if station_id == "browsewood" and Vector2(hx + 8.0, hz - 22.0).length() < 11.5:
			continue
		var sp_h := "slimecup" if (hi % 2 == 0) else "mucusmoss"
		push_inst.call(sp_h, int(floor(st_rng.next() * 5.0)), Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(hx, hy - 0.03, hz)), {
			"highway_dist_m": dm,
		})

	# D. Anti-Radula Understorey (`opalthorn_briar`, `bitterfern`), Pool/Cataract Margins (`shellreed`, `tufalily`) & Intertidal Crusts
	var n_under_draws := 320 if station_id == "skerry" else 220
	for ui: int in range(n_under_draws):
		var ux := st_rng.range_f(-250.0, 250.0)
		var uz := st_rng.range_f(-250.0, 250.0)
		if station_id == "skerry" and ui < 260:
			var uisl := Vector2(-88.0, 22.0) if (ui % 2 == 0) else Vector2(106.0, -4.0)
			var uia := st_rng.next() * TAU
			var uir := sqrt(st_rng.next()) * 72.0
			ux = uisl.x + cos(uia) * uir
			uz = uisl.y + sin(uia) * uir
		var uy := float(sampler.call("terrain_h", ux, uz))
		var uw := float(sampler.call("water_h", ux, uz))
		if uy < maxf(0.15, uw - 0.05):
			continue
		if station_id == "cloudslope":
			var cz_u := 6.5 * sin((ux + 40.0) * 0.024)
			if ux >= -64.0 and ux <= 88.0 and absf(uz - cz_u) < 9.5:
				continue
		elif station_id == "browsewood" and Vector2(ux + 8.0, uz - 22.0).length() < 11.2:
			continue
		elif station_id == "skerry" and Vector2(ux + 68.0, uz - 26.0).length() < 9.8:
			continue
		var mh3 := KSnailPhys.mucus_highway_at(ux, uz, site, 0.12)
		if float(mh3["distM"]) < 2.2:
			continue
		var sp_u := "bitterfern"
		if station_id == "cloudslope" and absf(uz) < 28.0 and ux >= -54.0 and ux <= 96.0:
			sp_u = "tufalily" if (ui % 2 == 0) else "shellreed"
		elif uw > -1e8 and uy - uw < 1.2:
			sp_u = "shellreed"
		elif bool(site.get("hasSea", false)) and uy < 2.4:
			sp_u = ["murexwort", "wracksamphire", "scrapelichen"][ui % 3]
		else:
			sp_u = ["bitterfern", "opalthorn_briar", "scrapelichen"][ui % 3]
		push_inst.call(sp_u, int(floor(st_rng.next() * 5.0)), Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(ux, uy - 0.03, uz)), {})

	# E. Southern `kelpfront` Grazing Bench (`velvetkelp_stub`, `stormwrack`, `wineweed`, `spraycoral` STRICTLY on `kelpfront`!)
	if station_id == "kelpfront":
		for ki: int in range(165):
			var kx := st_rng.range_f(-54.0, 48.0)
			var kz := st_rng.range_f(-250.0, 250.0)
			if Vector2(kx - 18.0, kz + 62.0).length() < 8.5:
				continue
			var ky := float(sampler.call("terrain_h", kx, kz))
			var kw := float(sampler.call("water_h", kx, kz))
			if ky < 0.22 or ky > 11.5 or kw > ky - 0.05:
				continue
			var kf := KSnailPhys.kelp_front_balance_at(kx, kz, site)
			if not bool(kf["kelpSuppressed"]):
				continue
			var sp_k: String = ["velvetkelp_stub", "velvetkelp_stub", "stormwrack", "wineweed", "spraycoral"][ki % 5]
			push_inst.call(sp_k, int(floor(st_rng.next() * 5.0)), Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(kx, ky - 0.04, kz)), {})

	for k_key: String in xforms_by_key.keys():
		var parts := k_key.split(":")
		var sp_nm := parts[0]
		var st_nm := int(parts[1])
		var xfs: Array = xforms_by_key[k_key]
		if xfs.is_empty() or not _flora_protos.has(sp_nm):
			continue
		var mesh_st: ArrayMesh = (_flora_protos[sp_nm] as Array)[st_nm]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh_st
		mm.instance_count = xfs.size()
		for idx: int in range(xfs.size()):
			mm.set_instance_transform(idx, xfs[idx] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "MM_%s_S%d" % [sp_nm, st_nm]
		mmi.multimesh = mm
		flora_root.add_child(mmi)

	if not lens_xforms.is_empty():
		var cyl := CylinderMesh.new()
		cyl.top_radius = 1.0
		cyl.bottom_radius = 0.92
		cyl.height = 0.035
		cyl.radial_segments = 14
		cyl.material = _mats["sky_pond_lens"]
		var lmm := MultiMesh.new()
		lmm.transform_format = MultiMesh.TRANSFORM_3D
		lmm.mesh = cyl
		lmm.instance_count = lens_xforms.size()
		for li2: int in range(lens_xforms.size()):
			lmm.set_instance_transform(li2, lens_xforms[li2])
		var lmmi := MultiMeshInstance3D.new()
		lmmi.name = "SisterCupElevatedSkyPondLenses"
		lmmi.multimesh = lmm
		flora_root.add_child(lmmi)

	return tree_anchors


func _build_yonni_plinth_and_trade_goods(station_id: String, site: Dictionary, sampler: RefCounted) -> void:
	var civ_root := Node3D.new()
	civ_root.name = "YonniSpearQueenPlinthsAndTradeGoods"
	_mc_root.add_child(civ_root)

	var res_arr: Array = site.get("reserves", [])
	if res_arr.is_empty():
		return
	var r0 := res_arr[0] as Dictionary
	var rx := float(r0["x"])
	var rz := float(r0["z"])
	var ry := float(sampler.call("terrain_h", rx, rz))

	# Circular dressed-stone Yonni Spear-Queen plinth ring (`0` rectangular box podiums!)
	var ring_mi := MeshInstance3D.new()
	ring_mi.name = "YonniRoundPlinthFoundation"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 13.5
	cyl.bottom_radius = 14.8
	cyl.height = 1.35
	cyl.radial_segments = 28
	cyl.material = _mats["granite"]
	ring_mi.mesh = cyl
	ring_mi.position = Vector3(rx, ry - 0.52, rz)
	civ_root.add_child(ring_mi)

	# Use `yn-house-twindrum` instead of `yn-canoeshed-guard` on hilltop plinths (`0` overhanging hoisted sailboat!)
	var kit_key := "yn-smelter-scallop"
	var sec_key := "yn-house-twindrum"
	if station_id == "browsewood":
		kit_key = "yn-shrine-pylondome"
		sec_key = "yn-house-twindrum"
	elif station_id == "kelpfront":
		kit_key = "yn-watchtower"
		sec_key = "yn-beacon"
	elif station_id == "cloudslope":
		kit_key = "yn-shrine-pylondome"
		sec_key = "yn-beacon"

	KitPbrHydrator.spawn_seated_kit_proto(civ_root, _yonni_protos, kit_key, "YonniHero_" + kit_key, rx - 2.5, rz - 1.5, 0.45, 1.0, sampler, null, 0.12)
	KitPbrHydrator.spawn_seated_kit_proto(civ_root, _yonni_protos, sec_key, "YonniAux_" + sec_key, rx + 6.4, rz + 4.2, -0.85, 0.92, sampler, null, 0.12)

	# Non-ASCII Krator `KScript` Queen-Shell stele (`0` English `Label3D`s!)
	var stele_mi := MeshInstance3D.new()
	stele_mi.name = "YonniQueenShellStele"
	stele_mi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.55, 2.25, 0.28), 0.08, _mats["granite"], 617, 14, 10)
	var st_y := float(sampler.call("terrain_h", rx + 4.2, rz - 5.4))
	stele_mi.position = Vector3(rx + 4.2, st_y - 0.12, rz - 5.4)
	civ_root.add_child(stele_mi)
	var plaque_mi := MeshInstance3D.new()
	plaque_mi.name = "YonniKScriptPlaque"
	var p_box := BoxMesh.new()
	p_box.size = Vector3(0.72, 0.32, 0.04)
	plaque_mi.mesh = p_box
	plaque_mi.material_override = KScript.qori_plaque_mat("Kande Sakhil")
	plaque_mi.position = Vector3(0.0, 1.35, 0.30)
	stele_mi.add_child(plaque_mi)

	for ti: int in range(TRADE_GOOD_PROPS.size()):
		var tg: Array = TRADE_GOOD_PROPS[ti]
		var gid := str(tg[0])
		var gfile := "res://data/props/trade/" + str(tg[1])
		var inst := KitPbrHydrator.load_runtime_glb_cached(gfile, _trade_cache)
		if inst == null:
			continue
		inst.name = "TradeGood_" + gid
		var ang := float(ti) / float(TRADE_GOOD_PROPS.size()) * TAU + 0.3
		var gx := rx + cos(ang) * 9.2
		var gz := rz + sin(ang) * 9.2
		var gy := float(sampler.call("terrain_h", gx, gz))
		inst.position = Vector3(gx, gy - 0.02, gz)
		inst.rotation.y = -ang
		civ_root.add_child(inst)
		placed_trade_goods.append(gid)


func _register_hazards(station_id: String, site: Dictionary, sampler: RefCounted, host: Node) -> void:
	_active_hazard_world = host.get("hazard_world") if host != null else null
	if _active_hazard_world == null:
		return
	var hz_set: Variant = _active_hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return

	var add_hz := func(hid: String, spec_key: String, pos: Vector3, rad: float, h_box: float) -> void:
		var sp := KSnailPhys.hazard_spec(spec_key)
		var h_dict := {
			"kind": sp["kind"],
			"effect": sp["effect"],
			"danger": sp["danger"],
			"dose": sp["dose"],
			"falloff": sp["falloff"],
			"tell": sp["tell"],
			"shape": {"type": "cyl", "r": rad, "y0": -1.5, "y1": h_box},
		}
		if sp.has("move"):
			h_dict["move"] = sp["move"]
		hz_set.call("add", KHazard.record(hid, [pos.x, pos.y, pos.z], h_dict))
		_hazard_ids.append(hid)

	var poison_added := false
	for m_v: Variant in site.get("middens", []):
		var m_rec := m_v as Dictionary
		if bool(m_rec.get("harpoonHollow", false)) or not poison_added:
			var mx := float(m_rec["x"]) + float(m_rec["rx"]) * 0.55
			var mz := float(m_rec["z"])
			add_hz.call("mc:%s:harpoon:%s" % [station_id, str(m_rec["id"])], "harpoon", Vector3(mx, float(sampler.call("terrain_h", mx, mz)), mz), 7.5, 5.0)
			poison_added = true

	var d_pt := Vector2(-48.0, -96.0)
	if station_id == "browsewood":
		d_pt = Vector2(-8.0, 22.0)
	elif station_id == "kelpfront":
		d_pt = Vector2(-72.0, 24.0)
	elif station_id == "cloudslope":
		d_pt = Vector2(71.0, 0.0)
	var dy := maxf(float(sampler.call("terrain_h", d_pt.x, d_pt.y)), float(sampler.call("water_h", d_pt.x, d_pt.y)))
	add_hz.call("mc:%s:surf_drown" % station_id, "surf", Vector3(d_pt.x, dy, d_pt.y), 14.0, 8.0)

	var ways: Array = site.get("highways", [])
	if not ways.is_empty():
		var pts0: Array = (ways[0] as Dictionary)["pts"]
		var mid_p: Vector2 = pts0[pts0.size() >> 1]
		add_hz.call("mc:%s:mucus_slip" % station_id, "slip", Vector3(mid_p.x, float(sampler.call("terrain_h", mid_p.x, mid_p.y)), mid_p.y), 9.0, 5.0)

	var th_added := false
	for fl: Dictionary in placed_flora:
		if str(fl["species"]) == "radulathorn":
			add_hz.call("mc:%s:radulathorn" % station_id, "radulathorn", fl["pos"] as Vector3, 4.5, 5.0)
			th_added = true
			break
	if not th_added:
		add_hz.call("mc:%s:radulathorn" % station_id, "radulathorn", Vector3(24.0, float(sampler.call("terrain_h", 24.0, -18.0)), -18.0), 4.5, 5.0)


func _host_env() -> Environment:
	var host := get_parent()
	if host == null:
		return null
	var sky_n: Variant = host.get("sky")
	if sky_n != null and sky_n.get("env") is Environment:
		return sky_n.get("env") as Environment
	var we := host.get("world_env") as WorldEnvironment
	return we.environment if we != null else null


func _host_hour() -> float:
	var host := get_parent()
	if host == null:
		return 15.0
	var sky_n: Variant = host.get("sky")
	if sky_n != null and sky_n.get("hour") != null:
		return float(sky_n.get("hour"))
	var h_v: Variant = host.get("time_of_day_hours")
	return float(h_v) if h_v != null else 15.0


func _apply_mist_env_override(env: Environment, nk: float) -> void:
	if env == null:
		return
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
	if _mist_mode == "mist":
		env.fog_enabled = true
		env.fog_density = lerpf(0.0135, 0.0040, nk)
		env.fog_light_color = Color(0.74, 0.82, 0.84).lerp(Color(0.04, 0.06, 0.09), nk)
		env.volumetric_fog_enabled = true
		env.volumetric_fog_density = lerpf(0.022, 0.006, nk)
		env.volumetric_fog_albedo = Color(0.78, 0.86, 0.88).lerp(Color(0.05, 0.08, 0.11), nk)
	else:
		env.volumetric_fog_enabled = false
		env.volumetric_fog_density = 0.0024
		env.fog_density = 0.00024


func set_mist_mode(mode_name: String) -> void:
	_mist_mode = "mist" if mode_name.to_lower() == "mist" else "day"
	var mist_v := 1.0 if _mist_mode == "mist" else 0.35
	for gm: ShaderMaterial in _ground_mats:
		if gm != null:
			gm.set_shader_parameter("mist_k", mist_v)
	var hr := _host_hour()
	var sun_alt := sin((hr - 6.0) / 12.0 * PI)
	var nk := clampf((-sun_alt + 0.08) / 0.28, 0.0, 1.0)
	_apply_mist_env_override(_host_env(), nk)


func get_mist_mode() -> String:
	return _mist_mode


func get_ground_mist_k() -> float:
	if _ground_mats.is_empty() or _ground_mats[0] == null:
		return 1.0 if _mist_mode == "mist" else 0.35
	return float(_ground_mats[0].get_shader_parameter("mist_k"))


func get_placed_fauna() -> Array[Dictionary]:
	return _fauna.placed_fauna if _fauna != null else []


func apply_station(world_root: Node3D, station_id: String, sampler: RefCounted, host: Node) -> Dictionary:
	clear_pass()
	_ensure_assets()
	_active_station = station_id
	_active_sampler = sampler
	var site := KSnailPhys.site_for(station_id)

	_bind_ground_and_water(world_root, station_id)
	_build_landforms_and_cataract(station_id, site, sampler)
	var tree_anchors := _populate_flora(station_id, site, sampler)
	var fauna_stats: Dictionary = _fauna.populate_station_fauna(_mc_root, station_id, site, sampler, tree_anchors, _mats)
	_build_yonni_plinth_and_trade_goods(station_id, site, sampler)
	_register_hazards(station_id, site, sampler, host)
	set_mist_mode("day")

	var stg_arr := [0, 0, 0, 0, 0]
	for fl_rec: Dictionary in placed_flora:
		var si := clampi(int(fl_rec.get("stage", 0)), 0, 4)
		stg_arr[si] = int(stg_arr[si]) + 1

	last_stats = {
		"biome": "matronscoast",
		"station": station_id,
		"total_flora": placed_flora.size(),
		"flora_instances": placed_flora.size(),
		"stages": stg_arr,
		"fauna_instances": int(fauna_stats.get("total_fauna", 0)),
		"dextral_snails": int(fauna_stats.get("dextral", 0)),
		"sinistral_queens": int(fauna_stats.get("sinistral", 0)),
		"trade_goods": placed_trade_goods.size(),
		"hazards": _hazard_ids.size(),
	}
	return last_stats


func _process(delta: float) -> void:
	if _active_station.is_empty():
		return
	_clock += delta
	if _fauna != null:
		_fauna.tick_fauna(delta, _clock)
	var hr := _host_hour()
	var sun_alt := sin((hr - 6.0) / 12.0 * PI)
	var nk := clampf((-sun_alt + 0.08) / 0.28, 0.0, 1.0)
	for wm: ShaderMaterial in _water_mats:
		if wm != null:
			wm.set_shader_parameter("night_k", nk)
	var env := _host_env()
	if env != null:
		env.volumetric_fog_emission_energy = 0.0
		if _mist_mode == "mist":
			_apply_mist_env_override(env, nk)
