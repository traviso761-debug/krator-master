extends RefCounted
## SAVANNAH RIM 1K-PBR MATERIALS, LATERITE/CAPROCK/TERMITE LANDFORMS & 5-STAGE MONSOON-SAVANNA FLORA
## (`godot/savannah_rim/sr_flora_and_landforms.gd`).
##
## Powers all 4 Savannah Rim stations (`serim`, `erim`, `north`, `rim-slope`):
##   - Pisolitic ferricrete ironstone pavements (`ground.ironstone`) & laterite breakaways
##     (`rock.laterite`), stratified redbed caprock scarps (`rock.sandstone.bedded.red`),
##     exfoliated granite kopjes, and `6 - 14 m` fluted dense-air red-clay termite cathedrals.
##   - 12 signature regional tree/relic guilds x 5 growth stages (`seedling`..`veteran` = 60
##     multi-surface 1K-PBR prototypes), incorporating:
##       * `az 66 deg` (ENE) Gas-Giant phototropic/gravitropic lean (`GIANT_DIR_XZ`) on `erim` & `serim`,
##       * Synchronized copper-red rain-flush (`#b0502a`, `card.leaf.miombo`) on `rustmiombo`,
##       * Hanging `3 - 5 m` `organic.comb.bee` giant-bee combs under `combtree` limbs,
##       * Alien translucent silica `glasswand` rosettes (Fridon's wormwick host) & fire-orange
##         `bolster` resurrection cushions on `erim` ironstone pavements,
##       * `5 - 8 m` `blindgrass` (`card.grass.elephant`) walls + bleached `bonegiant` skeletons
##         draped in grey `widowhair` & bleeding `bloodwood` on `north`,
##       * Tiered `umbrella_shelf` (`card.umbrella.plate`), `stub_lycopsid` (*Pleuromeia*), and
##         alien pyrophytic purple `vain` fronds on `rim-slope`.
##   - Matte botanical roughness (`0.78 - 0.88`, `specular <= 0.12`, `0` plastic sheen).

const CdBuilder := preload("res://crater_drylands/cd_flora_and_landforms.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]
const STAGE_MULTS := [0.16, 0.33, 0.57, 0.86, 1.15]

# Azimuth 66 deg ENE stationary Gas Giant bearing (+X East = sin(66), -Z North = -cos(66))
const GIANT_AZ_RAD := deg_to_rad(66.0)
const GIANT_LEAN_VEC := Vector3(0.9135, 0.0, -0.4067)

const TREE_SPECIES := [
	"rustmiombo",
	"incense_boswellia",
	"raindragon_candelabra",
	"kopje_rainrose",
	"cloudavocado_leanfern",
	"borassus_fanpalm",
	"umbrella_thorn",
	"firescale_sigillaria",
	"emberspike_giantlean",
	"combtree_beehives",
	"bonegiant_widowhair",
	"bloodwood_gallery",
	"umbrella_shelf_absav",
	"stub_lycopsid_colony",
]


static func build_materials(repo_root: String, tex_cache: Dictionary) -> Dictionary:
	var mats: Dictionary = {}
	var lib := repo_root + "/core/materials/library/"
	var tf := func(p: String, role: String) -> Texture2D:
		return RfGeo._tex(p, role, tex_cache)

	# Geology & Cultural Masonry (1K PBR world triplanar)
	mats["ironstone_pavement"] = OhFauna.make_pbr(lib + "ground.ironstone", tf, Color(0.52, 0.24, 0.16), 0.86, 0.04, Vector3(0.28, 0.28, 0.28), true)
	mats["laterite_breakaway"] = OhFauna.make_pbr(lib + "rock.laterite", tf, Color(0.64, 0.28, 0.17), 0.88, 0.0, Vector3(0.22, 0.22, 0.22), true)
	mats["kaolin_underclay"] = OhFauna.make_pbr(lib + "rock.limestone.ironstained", tf, Color(0.90, 0.86, 0.79), 0.86, 0.0, Vector3(0.22, 0.22, 0.22), true)
	mats["redbed_caprock"] = OhFauna.make_pbr(lib + "rock.sandstone.bedded.red", tf, Color(0.72, 0.38, 0.26), 0.86, 0.0, Vector3(0.16, 0.24, 0.16), true)
	mats["granite_kopje"] = OhFauna.make_pbr(lib + "rock.granite.tor", tf, Color(0.74, 0.68, 0.62), 0.84, 0.0, Vector3(0.15, 0.15, 0.15), true)
	mats["termite_cathedral"] = OhFauna.make_pbr(lib + "earth.termite", tf, Color(0.72, 0.35, 0.21), 0.88, 0.0, Vector3(0.30, 0.30, 0.30), true)
	mats["talia_marble"] = OhFauna.make_pbr(lib + "stone.travertine", tf, Color(0.94, 0.92, 0.88), 0.78, 0.0, Vector3(0.32, 0.32, 0.32), true)
	mats["iziz_terracotta"] = OhFauna.make_pbr(lib + "ground.redsoil", tf, Color(0.84, 0.42, 0.16), 0.82, 0.0, Vector3(0.45, 0.45, 0.45), true)
	mats["screamer_skull_bone"] = OhFauna.make_pbr(lib + "stone.geyserite", tf, Color(0.90, 0.87, 0.80), 0.82, 0.0, Vector3(0.5, 0.5, 0.5), true)

	# Matte 1K Barks & Stems (`roughness 0.82 - 0.90`)
	mats["bark_paperbark"] = OhFauna.make_pbr(lib + "bark.paperbark", tf, Color(0.84, 0.76, 0.64), 0.84, 0.0, Vector3(1.0, 2.0, 1.0), false)
	mats["bark_miombo"] = OhFauna.make_pbr(lib + "bark.ragbark", tf, Color(0.48, 0.42, 0.37), 0.86, 0.0, Vector3(1.0, 2.2, 1.0), false)
	mats["bark_dragon"] = OhFauna.make_pbr(lib + "bark.dragon", tf, Color(0.62, 0.55, 0.48), 0.84, 0.0, Vector3(1.0, 2.0, 1.0), false)
	mats["bark_baobab"] = OhFauna.make_pbr(lib + "bark.baobab", tf, Color(0.66, 0.58, 0.52), 0.85, 0.0, Vector3(1.0, 1.8, 1.0), false)
	mats["bark_palm"] = OhFauna.make_pbr(lib + "bark.palm", tf, Color(0.52, 0.46, 0.40), 0.86, 0.0, Vector3(1.0, 2.6, 1.0), false)
	mats["bark_lepido"] = OhFauna.make_pbr(lib + "bark.lepido", tf, Color(0.36, 0.32, 0.28), 0.88, 0.0, Vector3(1.0, 2.4, 1.0), false)
	mats["bark_tualang"] = OhFauna.make_pbr(lib + "bark.tualang", tf, Color(0.76, 0.74, 0.68), 0.82, 0.0, Vector3(1.0, 2.2, 1.0), false)
	mats["bark_bleached_bone"] = OhFauna.make_pbr(lib + "bark.bark_bluegum", tf, Color(0.91, 0.89, 0.85), 0.86, 0.0, Vector3(1.0, 2.0, 1.0), false)
	mats["bark_bloodwood"] = OhFauna.make_pbr(lib + "bark.bloodwood", tf, Color(0.42, 0.18, 0.15), 0.86, 0.0, Vector3(1.0, 2.2, 1.0), false)
	mats["bark_cork_char"] = OhFauna.make_pbr(lib + "bark.cork", tf, Color(0.34, 0.28, 0.24), 0.88, 0.0, Vector3(1.0, 2.0, 1.0), false)
	mats["bee_comb"] = OhFauna.make_pbr(lib + "organic.comb.bee", tf, Color(0.78, 0.56, 0.22), 0.76, 0.0, Vector3(1.4, 1.4, 1.4), false)

	# Alien Silica `glasswand` Stem (Fridon's Wormwick host)
	var gw := StandardMaterial3D.new()
	gw.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gw.albedo_color = Color(0.76, 0.90, 0.88, 0.78)
	gw.roughness = 0.28
	gw.metallic = 0.04
	mats["silica_glasswand"] = gw

	# Matte Alpha-Scissored Botanical Cards (`roughness 0.82`, `specular 0.10`)
	mats["card_miombo_copper"] = CdBuilder._make_card_mat(lib + "card.leaf.miombo", tf, Color(0.76, 0.36, 0.20))
	mats["card_incense_green"] = CdBuilder._make_card_mat(lib + "card.leaf.miombo", tf, Color(0.48, 0.60, 0.32))
	mats["card_dragon_blade"] = CdBuilder._make_card_mat(lib + "card.blade.pyre", tf, Color(0.32, 0.52, 0.34))
	mats["card_rainrose_pink"] = CdBuilder._make_card_mat(lib + "card.cupflower", tf, Color(0.95, 0.44, 0.62))
	mats["card_cloud_broadleaf"] = CdBuilder._make_card_mat(lib + "card.broadleaf.cloud", tf, Color(0.30, 0.52, 0.30))
	mats["card_epiphyte_garden"] = CdBuilder._make_card_mat(lib + "card.epiphyte.garden", tf, Color(0.46, 0.64, 0.36))
	mats["card_treefern"] = CdBuilder._make_card_mat(lib + "card.treefern", tf, Color(0.34, 0.58, 0.28))
	mats["card_palm_fan"] = CdBuilder._make_card_mat(lib + "card.palm.fan", tf, Color(0.38, 0.56, 0.28))
	mats["card_acacia"] = CdBuilder._make_card_mat(lib + "card.acacia", tf, Color(0.46, 0.58, 0.28))
	mats["card_ichu_tuft"] = CdBuilder._make_card_mat(lib + "card.ichu", tf, Color(0.46, 0.58, 0.30))
	mats["card_torch_spike"] = CdBuilder._make_card_mat(lib + "card.flowerspike", tf, Color(0.94, 0.76, 0.34))
	mats["card_widowhair"] = CdBuilder._make_card_mat(lib + "card.lichen", tf, Color(0.68, 0.70, 0.66))
	mats["card_bloodwood_leaf"] = CdBuilder._make_card_mat(lib + "card.heartleaf", tf, Color(0.36, 0.54, 0.28))
	mats["card_umbrella_plate"] = CdBuilder._make_card_mat(lib + "card.umbrella.plate", tf, Color(0.44, 0.56, 0.28))
	mats["card_vain_purple"] = CdBuilder._make_card_mat(lib + "card.palm", tf, Color(0.54, 0.24, 0.58))
	mats["card_redoat"] = CdBuilder._make_card_mat(lib + "card.grass.themeda", tf, Color(0.76, 0.54, 0.30))
	mats["card_blindgrass"] = CdBuilder._make_card_mat(lib + "card.grass.elephant", tf, Color(0.56, 0.62, 0.32))
	mats["card_bolster_orange"] = CdBuilder._make_card_mat(lib + "card.jade", tf, Color(0.85, 0.42, 0.14))
	mats["card_cycad_flush"] = CdBuilder._make_card_mat(lib + "card.fern", tf, Color(0.32, 0.64, 0.28))

	# Clear-amber gallery river / dambo pool water (0 emission!)
	var rw := StandardMaterial3D.new()
	rw.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rw.albedo_color = Color(0.34, 0.31, 0.19, 0.86)
	rw.roughness = 0.08
	rw.metallic = 0.04
	mats["amber_gallery_water"] = rw

	return mats


static func build_all_prototypes(protos: Dictionary, mats: Dictionary, allow_lplant: bool = true) -> void:
	protos.clear()
	for sp: String in TREE_SPECIES:
		var smap: Dictionary = {}
		for si: int in STAGES.size():
			smap[STAGES[si]] = _build_tree_mesh(sp, si, mats)
		protos[sp] = smap
	if allow_lplant:
		var lp_keys := KLPlantSwap.wanted("sr")
		if not lp_keys.is_empty():
			KLPlantSwap.swap_nested_stage_meshes(protos, KLPlantSwap.keys_for(lp_keys, "sr."), "sr", 7, {
				"combtree_beehives": {"surface": 2, "min_stage": 2},
			})

	# Savanna floor & special understory prototypes
	protos["floor_redoat"] = CdBuilder._build_crossed_cluster_mesh(1.35, 1.95, 5, Rect2(0, 0, 1, 1), mats["card_redoat"])
	protos["floor_blindgrass_tall"] = CdBuilder._build_crossed_cluster_mesh(1.85, 6.20, 6, Rect2(0, 0, 1, 1), mats["card_blindgrass"])
	protos["floor_bolster_cushion"] = CdBuilder._build_crossed_cluster_mesh(1.05, 0.46, 6, Rect2(0, 0, 1, 1), mats["card_bolster_orange"])
	protos["floor_monsoon_cycad"] = CdBuilder._build_crossed_cluster_mesh(1.65, 1.55, 7, Rect2(0, 0, 1, 1), mats["card_cycad_flush"])
	protos["floor_vain_purple"] = CdBuilder._build_crossed_cluster_mesh(1.75, 1.85, 6, Rect2(0, 0, 1, 1), mats["card_vain_purple"])
	protos["floor_glasswand_xeno"] = _build_glasswand_rosette_mesh(mats)


static func _build_glasswand_rosette_mesh(mats: Dictionary) -> ArrayMesh:
	# Alien translucent silica-stemmed rosette on `erim` ironstone pavements (leaned toward `az 66 deg` Giant; Wormwick host!)
	var am := ArrayMesh.new()
	var st_s := SurfaceTool.new()
	st_s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in 7:
		var a := float(i) / 7.0 * TAU
		var base_p := Vector3(cos(a) * 0.14, -0.04, sin(a) * 0.14)
		var tip_p := Vector3(cos(a) * 0.55, 1.45, sin(a) * 0.55) + GIANT_LEAN_VEC * 0.34
		CdBuilder._append_tapered_limb(st_s, base_p, tip_p, 0.055, 0.018, 6)
	var ms := st_s.commit()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ms.surface_get_arrays(0))
	am.surface_set_material(0, mats["silica_glasswand"])
	return am


static func _build_tree_mesh(sp: String, stage_idx: int, mats: Dictionary) -> ArrayMesh:
	var sm := float(STAGE_MULTS[stage_idx])
	var am := ArrayMesh.new()
	var st_w := SurfaceTool.new()
	st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_f := SurfaceTool.new()
	st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_e := SurfaceTool.new()
	var has_extra := false

	var bmat: Material = mats["bark_miombo"]
	var lmat: Material = mats["card_miombo_copper"]
	var emat: Material = null

	if sp == "rustmiombo":
		# Synchronised copper-red foliage flush (`#b0502a`, `card.leaf.miombo`) spreading flat miombo canopy (`18-26 m`)
		bmat = mats["bark_miombo"]
		lmat = mats["card_miombo_copper"]
		var h := 19.0 * sm
		var r := 0.46 * sqrt(sm)
		CdBuilder._append_tapered_limb(st_w, Vector3(0, -0.2, 0), Vector3(0, h * 0.52, 0), r, r * 0.68, 9)
		for i: int in 5:
			var a := float(i) / 5.0 * TAU + 0.3
			var tip := Vector3(cos(a) * 4.2 * sm, h * (0.90 + 0.05 * float(i % 2)), sin(a) * 4.2 * sm)
			CdBuilder._append_tapered_limb(st_w, Vector3(0, h * 0.50, 0), tip, r * 0.44, r * 0.14, 7)
			CdBuilder._append_bough_rosette(st_f, tip, 3.1 * sm, 1.2 * sm, 7, Rect2(0, 0, 1, 1), false)
		CdBuilder._append_bough_rosette(st_f, Vector3(0, h * 0.96, 0), 3.4 * sm, 1.3 * sm, 7, Rect2(0, 0, 1, 1), false)

	elif sp == "incense_boswellia":
		# Crooked peeling-paperbark *Boswellia* frankincense tree (`7-14 m`)
		bmat = mats["bark_paperbark"]
		lmat = mats["card_incense_green"]
		var h_i := 10.5 * sm
		var r_i := 0.38 * sqrt(sm)
		var bend := Vector3(0.65 * sm, h_i * 0.45, -0.35 * sm)
		CdBuilder._append_tapered_limb(st_w, Vector3(0, -0.15, 0), bend, r_i * 1.2, r_i * 0.8, 8)
		for bi: int in 4:
			var ab := float(bi) / 4.0 * TAU + 0.4
			var btip := bend + Vector3(cos(ab) * 2.4 * sm, h_i * 0.48, sin(ab) * 2.4 * sm)
			CdBuilder._append_tapered_limb(st_w, bend, btip, r_i * 0.48, r_i * 0.14, 6)
			CdBuilder._append_bough_rosette(st_f, btip, 2.0 * sm, 0.95 * sm, 7, Rect2(0, 0, 1, 1), false)

	elif sp == "raindragon_candelabra":
		# Socotran *Dracaena* candelabra dragon-blood tree (`18-30 m`)
		bmat = mats["bark_dragon"]
		lmat = mats["card_dragon_blade"]
		var h_d := 20.0 * sm
		var r_d := 0.56 * sqrt(sm)
		CdBuilder._append_tapered_limb(st_w, Vector3(0, -0.2, 0), Vector3(0, h_d * 0.58, 0), r_d, r_d * 0.72, 10)
		for di: int in 6:
			var ad := float(di) / 6.0 * TAU
			var dtip := Vector3(cos(ad) * 3.1 * sm, h_d * 0.92, sin(ad) * 3.1 * sm)
			CdBuilder._append_tapered_limb(st_w, Vector3(0, h_d * 0.56, 0), dtip, r_d * 0.34, r_d * 0.16, 6)
			CdBuilder._append_bough_rosette(st_f, dtip, 1.85 * sm, 1.05 * sm, 8, Rect2(0, 0, 1, 1), false)

	elif sp == "kopje_rainrose":
		# Swollen-caudex *Adenium* kopje rain-rose (`6-11 m`) covered in pink blooms!
		bmat = mats["bark_baobab"]
		lmat = mats["card_rainrose_pink"]
		var h_r := 7.8 * sm
		var r_r := 0.72 * sqrt(sm)
		CdBuilder._append_tapered_limb(st_w, Vector3(0, -0.15, 0), Vector3(0, h_r * 0.44, 0), r_r * 0.9, r_r * 1.15, 10)
		for ri: int in 4:
			var ar := float(ri) / 4.0 * TAU + 0.2
			var rtip := Vector3(cos(ar) * 1.8 * sm, h_r * 0.88, sin(ar) * 1.8 * sm)
			CdBuilder._append_tapered_limb(st_w, Vector3(0, h_r * 0.42, 0), rtip, r_r * 0.42, r_r * 0.14, 6)
			CdBuilder._append_bough_rosette(st_f, rtip, 1.45 * sm, 0.95 * sm, 7, Rect2(0, 0, 0.5, 0.5), false)

	elif sp == "cloudavocado_leanfern":
		# Wet-face `cloudavocado` (`28-42 m`) with epiphyte gardens thickest on `az 66 deg` ENE Gas-Giant side!
		bmat = mats["bark_tualang"]
		lmat = mats["card_cloud_broadleaf"]
		var h_c := 26.0 * sm
		var r_c := 0.62 * sqrt(sm)
		var top_c := Vector3(0, h_c * 0.62, 0) + GIANT_LEAN_VEC * (1.2 * sm)
		CdBuilder._append_tapered_limb(st_w, Vector3(0, -0.2, 0), top_c, r_c, r_c * 0.68, 10)
		has_extra = true
		emat = mats["card_epiphyte_garden"]
		st_e.begin(Mesh.PRIMITIVE_TRIANGLES)
		for ci: int in 5:
			var ac := float(ci) / 5.0 * TAU
			var ctip := top_c + Vector3(cos(ac) * 4.0 * sm, h_c * 0.34, sin(ac) * 4.0 * sm) + GIANT_LEAN_VEC * (0.9 * sm)
			CdBuilder._append_tapered_limb(st_w, top_c, ctip, r_c * 0.40, r_c * 0.14, 7)
			CdBuilder._append_bough_rosette(st_f, ctip, 3.0 * sm, 1.5 * sm, 7, Rect2(0, 0, 1, 1), false)
			# Epiphyte garden perched on the ENE Giant-facing side of the limb!
			var epi_p := top_c.lerp(ctip, 0.55) + GIANT_LEAN_VEC * (0.45 * sm) + Vector3(0, 0.25 * sm, 0)
			CdBuilder._append_bough_rosette(st_e, epi_p, 1.25 * sm, 0.85 * sm, 6, Rect2(0, 0, 1, 1), false)

	elif sp == "borassus_fanpalm":
		# Mid-swollen *Borassus* savanna fan palm (`24-34 m`)
		bmat = mats["bark_palm"]
		lmat = mats["card_palm_fan"]
		var h_b := 25.0 * sm
		var r_b := 0.36 * sqrt(sm)
		CdBuilder._append_tapered_limb(st_w, Vector3(0, -0.2, 0), Vector3(0, h_b * 0.52, 0), r_b * 1.1, r_b * 1.38, 9)
		CdBuilder._append_tapered_limb(st_w, Vector3(0, h_b * 0.52, 0), Vector3(0, h_b, 0), r_b * 1.38, r_b * 0.76, 9)
		CdBuilder._append_bough_rosette(st_f, Vector3(0, h_b, 0), 3.2 * sm, 1.8 * sm, 10, Rect2(0, 0, 1, 1), false)

	elif sp == "umbrella_thorn":
		# Flat-topped *Vachellia tortilis* umbrella thorn (`12-20 m`)
		bmat = mats["bark_miombo"]
		lmat = mats["card_acacia"]
		var h_t := 15.0 * sm
		var r_t := 0.38 * sqrt(sm)
		CdBuilder._append_tapered_limb(st_w, Vector3(0, -0.2, 0), Vector3(0, h_t * 0.55, 0), r_t, r_t * 0.68, 8)
		for ti: int in 5:
			var at := float(ti) / 5.0 * TAU
			var ttip := Vector3(cos(at) * 4.4 * sm, h_t * 0.94, sin(at) * 4.4 * sm)
			CdBuilder._append_tapered_limb(st_w, Vector3(0, h_t * 0.53, 0), ttip, r_t * 0.38, r_t * 0.11, 6)
			CdBuilder._append_bough_rosette(st_f, ttip, 2.9 * sm, 0.82 * sm, 7, Rect2(0, 0, 1, 1), false)

	elif sp == "firescale_sigillaria":
		# Palaeozoic `firescale` (*Sigillaria*, `24-38 m`): unbranched corky pole + single grass-leaf crown tuft!
		bmat = mats["bark_lepido"]
		lmat = mats["card_ichu_tuft"]
		var h_fs := 27.0 * sm
		var r_fs := 0.44 * sqrt(sm)
		var top_fs := Vector3(0, h_fs, 0) + GIANT_LEAN_VEC * (1.1 * sm)
		CdBuilder._append_tapered_limb(st_w, Vector3(0, -0.2, 0), top_fs, r_fs * 1.18, r_fs * 0.56, 10)
		CdBuilder._append_bough_rosette(st_f, top_fs, 2.5 * sm, 1.9 * sm, 10, Rect2(0, 0, 1, 1), false)

	elif sp == "emberspike_giantlean":
		# *Xanthorrhoea* grass-tree `emberspike` (`7-12 m`) leaning strongly toward `az 66 deg` Gas Giant with torch flower spike!
		bmat = mats["bark_cork_char"]
		lmat = mats["card_ichu_tuft"]
		var h_es := 9.2 * sm
		var head_p := Vector3(0, h_es * 0.62, 0) + GIANT_LEAN_VEC * (1.85 * sm)
		CdBuilder._append_tapered_limb(st_w, Vector3(0, -0.15, 0), head_p, 0.34 * sqrt(sm), 0.24 * sqrt(sm), 8)
		CdBuilder._append_bough_rosette(st_f, head_p, 1.95 * sm, 1.35 * sm, 10, Rect2(0, 0, 1, 1), false)
		if stage_idx >= 2:
			has_extra = true
			emat = mats["card_torch_spike"]
			st_e.begin(Mesh.PRIMITIVE_TRIANGLES)
			var spike_tip := head_p + Vector3(0, h_es * 0.42, 0) + GIANT_LEAN_VEC * (0.65 * sm)
			CdBuilder._append_tapered_limb(st_w, head_p, spike_tip, 0.08 * sqrt(sm), 0.03 * sqrt(sm), 6)
			CdBuilder._append_bough_rosette(st_e, head_p.lerp(spike_tip, 0.72), 0.72 * sm, 1.35 * sm, 6, Rect2(0, 0, 1, 1), false)

	elif sp == "combtree_beehives":
		# Giant gallery `combtree` (`28-40 m`, *Koompassia* tualang) with D-shaped golden `organic.comb.bee` giant-bee combs welded flush along near-horizontal limbs!
		bmat = mats["bark_tualang"]
		lmat = mats["card_cloud_broadleaf"]
		var h_cb := 30.0 * sm
		var r_cb := 0.68 * sqrt(sm)
		CdBuilder._append_tapered_limb(st_w, Vector3(0, -0.25, 0), Vector3(0, h_cb * 0.78, 0), r_cb * 1.25, r_cb * 0.68, 10)
		CdBuilder._append_bough_rosette(st_f, Vector3(0, h_cb * 0.94, 0), 3.8 * sm, 1.6 * sm, 8, Rect2(0, 0, 1, 1), false)
		if stage_idx >= 2:
			has_extra = true
			emat = mats["bee_comb"]
			st_e.begin(Mesh.PRIMITIVE_TRIANGLES)
		for bi2: int in 4:
			var ab2 := float(bi2) / 4.0 * TAU + 0.25
			var b_start := Vector3(0, h_cb * 0.76, 0)
			var b_end := Vector3(cos(ab2) * 5.8 * sm, h_cb * 0.85, sin(ab2) * 5.8 * sm)
			CdBuilder._append_tapered_limb(st_w, b_start, b_end, r_cb * 0.40, r_cb * 0.16, 7)
			CdBuilder._append_bough_rosette(st_f, b_end, 3.5 * sm, 1.5 * sm, 7, Rect2(0, 0, 1, 1), false)
			if has_extra:
				# D-shaped flat wax comb curtain welded directly into the limb centerline (`+0.08 * sm` embed, zero floating cone!)
				var ax_b := (b_end - b_start).normalized()
				var lat_b := Vector3(-sin(ab2), 0.0, cos(ab2)) * (0.11 * sm)
				var mid_b := b_start.lerp(b_end, 0.50) + Vector3(0, 0.06 * sm, 0)
				var half_l := 0.82 * sm
				var drop_h := 1.08 * sm
				var n_seg_c := 8
				for ci_s: int in n_seg_c:
					var u0 := float(ci_s) / float(n_seg_c)
					var u1 := float(ci_s + 1) / float(n_seg_c)
					var s0 := lerpf(-half_l, half_l, u0)
					var s1 := lerpf(-half_l, half_l, u1)
					var d0 := sin(u0 * PI) * drop_h
					var d1 := sin(u1 * PI) * drop_h
					var t0 := b_start.lerp(b_end, 0.50 + (u0 - 0.5) * 0.28) + Vector3(0, 0.06 * sm, 0)
					var t1 := b_start.lerp(b_end, 0.50 + (u1 - 0.5) * 0.28) + Vector3(0, 0.06 * sm, 0)
					var b0 := mid_b + ax_b * s0 - Vector3(0, d0, 0)
					var b1 := mid_b + ax_b * s1 - Vector3(0, d1, 0)
					for side_s: float in [-1.0, 1.0]:
						var off_s := lat_b * side_s
						var nrm_s := lat_b.normalized() * side_s
						var q00 := t0 + off_s; var q10 := t1 + off_s
						var q11 := b1 + off_s * 0.45; var q01 := b0 + off_s * 0.45
						var tri_list := [[q00, q10, q11], [q00, q11, q01]] if side_s > 0.0 else [[q00, q11, q10], [q00, q01, q11]]
						for tri_c: Array in tri_list:
							for vp_c: Variant in tri_c:
								st_e.set_normal(nrm_s); st_e.set_uv(Vector2(0.5, 0.5)); st_e.add_vertex(vp_c as Vector3)

	elif sp == "bonegiant_widowhair":
		# Towering bleached white standing-dead `bonegiant` (`55-85 m` in local scale) draped in hanging grey `widowhair` (`north`)!
		bmat = mats["bark_bleached_bone"]
		lmat = mats["card_widowhair"]
		var h_bg := 46.0 * sm
		var r_bg := 1.25 * sqrt(sm)
		CdBuilder._append_tapered_limb(st_w, Vector3(0, -0.4, 0), Vector3(0, h_bg * 0.68, 0), r_bg * 1.4, r_bg * 0.74, 12)
		for gi: int in 5:
			var ag := float(gi) / 5.0 * TAU + 0.15
			var g_end := Vector3(cos(ag) * 7.5 * sm, h_bg * (0.86 + 0.06 * float(gi % 2)), sin(ag) * 7.5 * sm)
			CdBuilder._append_tapered_limb(st_w, Vector3(0, h_bg * 0.65, 0), g_end, r_bg * 0.44, r_bg * 0.15, 7)
			# Hanging `widowhair` beard anchored directly to exact branch tip!
			CdBuilder._append_bough_rosette(st_f, g_end - Vector3(0, 1.8 * sm, 0), 2.4 * sm, 4.2 * sm, 6, Rect2(0, 0, 1, 1), true)

	elif sp == "bloodwood_gallery":
		# Bleeding dark-red *Pterocarpus* `bloodwood` (`24-36 m`) along `north` forest edges
		bmat = mats["bark_bloodwood"]
		lmat = mats["card_bloodwood_leaf"]
		var h_bw := 24.0 * sm
		var r_bw := 0.52 * sqrt(sm)
		CdBuilder._append_tapered_limb(st_w, Vector3(0, -0.2, 0), Vector3(0, h_bw * 0.54, 0), r_bw, r_bw * 0.68, 9)
		for wi: int in 4:
			var aw := float(wi) / 4.0 * TAU + 0.5
			var wtip := Vector3(cos(aw) * 3.8 * sm, h_bw * 0.90, sin(aw) * 3.8 * sm)
			CdBuilder._append_tapered_limb(st_w, Vector3(0, h_bw * 0.52, 0), wtip, r_bw * 0.42, r_bw * 0.14, 7)
			CdBuilder._append_bough_rosette(st_f, wtip, 3.0 * sm, 1.4 * sm, 7, Rect2(0, 0, 1, 1), false)

	elif sp == "umbrella_shelf_absav":
		# `rim-slope` 3-tiered flat-plate `umbrella` shelf-tree (`12-22 m`, `card.umbrella.plate` on charred corky bole)
		bmat = mats["bark_cork_char"]
		lmat = mats["card_umbrella_plate"]
		var h_u := 17.5 * sm
		var r_u := 0.40 * sqrt(sm)
		CdBuilder._append_tapered_limb(st_w, Vector3(0, -0.2, 0), Vector3(0, h_u, 0), r_u, r_u * 0.35, 9)
		for tier_i: int in 3:
			var ty := h_u * (0.58 + float(tier_i) * 0.20)
			var tw := (3.6 - float(tier_i) * 0.65) * sm
			CdBuilder._append_bough_rosette(st_f, Vector3(0, ty, 0), tw, 0.55 * sm, 8, Rect2(0, 0, 1, 1), false)

	else: # `stub_lycopsid_colony` (*Pleuromeia* unbranched scaly bottle-brush poles `1.6 - 3.6 m` on `rim-slope`)
		bmat = mats["bark_lepido"]
		lmat = mats["card_ichu_tuft"]
		var n_poles := 1 if stage_idx <= 1 else 3
		for pi: int in n_poles:
			var ox := (float(pi) - 1.0) * 0.65 * sm
			var oz := sin(float(pi) * 2.0) * 0.45 * sm
			var hp := (3.2 - float(pi % 2) * 0.55) * sm
			CdBuilder._append_tapered_limb(st_w, Vector3(ox, -0.10, oz), Vector3(ox, hp, oz), 0.16 * sqrt(sm), 0.10 * sqrt(sm), 7)
			CdBuilder._append_bough_rosette(st_f, Vector3(ox, hp, oz), 0.72 * sm, 0.68 * sm, 7, Rect2(0, 0, 1, 1), false)

	var mw := st_w.commit()
	if mw.get_surface_count() > 0:
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mw.surface_get_arrays(0))
		am.surface_set_material(am.get_surface_count() - 1, bmat)
	var mf := st_f.commit()
	if mf.get_surface_count() > 0:
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mf.surface_get_arrays(0))
		am.surface_set_material(am.get_surface_count() - 1, lmat)
	if has_extra:
		var me := st_e.commit()
		if me.get_surface_count() > 0:
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, me.surface_get_arrays(0))
			am.surface_set_material(am.get_surface_count() - 1, emat)
	return am
