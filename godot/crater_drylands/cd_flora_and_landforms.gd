extends RefCounted
## CRATER DRYLANDS 1K-PBR MATERIALS, 3-TIER KOPJE/TIBASALT/TERMITE LANDFORMS & 5-STAGE PYROPHYTIC FLORA
## (`godot/crater_drylands/cd_flora_and_landforms.gd`).
##
## Powers all 4 Crater Drylands stations (`burn-mosaic`, `edge`, `salt`, `south`):
##   - Differentiated impact-melt granophyre stepped kopje tors (`rock.granite.tor`), `south` lobed
##     `tibasalt` lava tongues (`rock.basalt.titanium`), `edge` fluted red-clay termite cathedrals
##     (`earth.termite`) & western `carbonate-shelf` limestone benches, and `salt` polygonal halite
##     pans & crimson-to-turquoise halophile brine pools.
##   - 10 architectural tree/succulent guilds x 5 growth stages (`seedling`..`veteran` = 50 1K-PBR
##     prototypes) + 4-stage `KFIRE` burn-mosaic floor flora (`char` fire-lilies & charred skeletons,
##     `bloom` superbloom drifts & monocarpic purple-spired `swordspire`, `regrow` broom & protea,
##     `mature` dry tussocks & kopje `irisfern`), plus burst `frill`-tree snags ringed by seedlings.
##   - Matte botanical roughness (`0.74 - 0.88`, `specular <= 0.14`) across all leaves and barks.

const KRand := preload("res://tests/rand/krand.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]
const STAGE_MULTS := [0.16, 0.33, 0.56, 0.86, 1.15]

const TREE_SPECIES := [
	"prismmallee",
	"blackmallee",
	"pyre_pillar",
	"frill_tree",
	"parasolpine",
	"ghostgum",
	"kopje_aloe_jade",
	"pincushion_xeno",
	"swordspire_bloom",
	"edge_thorn_baobab",
]


static func build_materials(repo_root: String, tex_cache: Dictionary) -> Dictionary:
	var mats: Dictionary = {}
	var lib := repo_root + "/core/materials/library/"
	var tf := func(p: String, role: String) -> Texture2D:
		return RfGeo._tex(p, role, tex_cache)

	# Rock, Earth & Pan Crusts (1K PBR world triplanar)
	mats["granophyre_tor"] = OhFauna.make_pbr(lib + "rock.granite.tor", tf, Color(0.76, 0.68, 0.60), 0.84, 0.0, Vector3(0.14, 0.14, 0.14), true)
	mats["granophyre_tor_b"] = OhFauna.make_pbr(lib + "rock.granite.tor.b", tf, Color(0.70, 0.60, 0.52), 0.86, 0.0, Vector3(0.16, 0.16, 0.16), true)
	mats["tibasalt_flow"] = OhFauna.make_pbr(lib + "rock.basalt.titanium", tf, Color(0.22, 0.21, 0.23), 0.78, 0.06, Vector3(0.22, 0.22, 0.22), true)
	mats["carbonate_ledge"] = OhFauna.make_pbr(lib + "rock.limestone.ironstained", tf, Color(0.88, 0.83, 0.73), 0.84, 0.0, Vector3(0.18, 0.18, 0.18), true)
	mats["termite_clay"] = OhFauna.make_pbr(lib + "earth.termite", tf, Color(0.70, 0.36, 0.22), 0.88, 0.0, Vector3(0.32, 0.32, 0.32), true)
	mats["char_ground"] = OhFauna.make_pbr(lib + "ground.burn", tf, Color(0.12, 0.11, 0.11), 0.92, 0.0, Vector3(0.42, 0.42, 0.42), true)
	mats["salt_polygon"] = OhFauna.make_pbr(lib + "ground.salt.ochre", tf, Color(0.93, 0.90, 0.84), 0.74, 0.0, Vector3(0.24, 0.24, 0.24), true)
	mats["tamga_brand_ochre"] = OhFauna.make_pbr(lib + "ground.redsoil", tf, Color(0.72, 0.24, 0.12), 0.86, 0.0, Vector3(0.8, 0.8, 0.8), true)

	# Matte 1K Barks & Alien Stems (`roughness 0.82 - 0.90`)
	mats["bark_mallee"] = OhFauna.make_pbr(lib + "bark.prismgum", tf, Color(0.72, 0.58, 0.48), 0.84, 0.0, Vector3(1.0, 2.2, 1.0), false)
	mats["bark_blackmallee"] = OhFauna.make_pbr(lib + "bark.lava.charred", tf, Color(0.24, 0.20, 0.22), 0.86, 0.0, Vector3(1.0, 2.2, 1.0), false)
	mats["bark_pillar"] = OhFauna.make_pbr(lib + "bark.pillar", tf, Color(0.36, 0.56, 0.52), 0.80, 0.0, Vector3(1.0, 1.8, 1.0), false)
	mats["bark_frill"] = OhFauna.make_pbr(lib + "bark.frill.ribbed", tf, Color(0.54, 0.46, 0.32), 0.82, 0.0, Vector3(1.0, 2.0, 1.0), false)
	mats["bark_pine"] = OhFauna.make_pbr(lib + "bark.pine.scale", tf, Color(0.52, 0.38, 0.29), 0.86, 0.0, Vector3(1.0, 2.4, 1.0), false)
	mats["bark_ghostgum"] = OhFauna.make_pbr(lib + "bark.bark_bluegum", tf, Color(0.90, 0.89, 0.86), 0.82, 0.0, Vector3(1.0, 2.2, 1.0), false)
	mats["bark_char"] = OhFauna.make_pbr(lib + "bark.char", tf, Color(0.14, 0.13, 0.13), 0.90, 0.0, Vector3(1.0, 2.0, 1.0), false)
	mats["bark_baobab"] = OhFauna.make_pbr(lib + "bark.baobab", tf, Color(0.62, 0.54, 0.48), 0.86, 0.0, Vector3(1.0, 1.8, 1.0), false)
	mats["stem_pincushion"] = OhFauna.make_pbr(lib + "organic.pleat.skin", tf, Color(0.26, 0.52, 0.46), 0.76, 0.0, Vector3(1.2, 1.6, 1.2), false)

	# Matte Alpha-Scissored Botanical Leaf & Bloom Cards (`roughness 0.78 - 0.86`, `specular 0.10`)
	mats["card_mallee"] = _make_card_mat(lib + "card.prismgum", tf, Color(0.56, 0.66, 0.36))
	mats["card_blackmallee"] = _make_card_mat(lib + "card.prismgum", tf, Color(0.38, 0.28, 0.34))
	mats["card_pillar"] = _make_card_mat(lib + "card.pillar", tf, Color(0.36, 0.62, 0.52))
	mats["card_frill"] = _make_card_mat(lib + "card.frond.frill", tf, Color(0.74, 0.54, 0.24))
	mats["card_frill_pod"] = _make_card_mat(lib + "card.ember", tf, Color(0.92, 0.40, 0.16))
	mats["card_pine"] = _make_card_mat(lib + "card.pine", tf, Color(0.34, 0.50, 0.28))
	mats["card_ghostgum"] = _make_card_mat(lib + "card.prismgum", tf, Color(0.52, 0.64, 0.46))
	mats["card_aloe_blade"] = _make_card_mat(lib + "card.blade.pyre", tf, Color(0.46, 0.62, 0.42))
	mats["card_jade"] = _make_card_mat(lib + "card.jade", tf, Color(0.76, 0.42, 0.24))
	mats["card_pincushion_pom"] = _make_card_mat(lib + "card.cupflower", tf, Color(0.96, 0.66, 0.18))
	mats["card_silver_blade"] = _make_card_mat(lib + "card.blade.pyre", tf, Color(0.78, 0.82, 0.84))
	mats["card_purple_spire"] = _make_card_mat(lib + "card.flowerspike", tf, Color(0.74, 0.24, 0.68))
	mats["card_acacia"] = _make_card_mat(lib + "card.acacia", tf, Color(0.44, 0.58, 0.28))
	mats["card_miombo_copper"] = _make_card_mat(lib + "card.leaf.miombo", tf, Color(0.78, 0.38, 0.20))
	mats["card_rainrose_pink"] = _make_card_mat(lib + "card.cupflower", tf, Color(0.94, 0.44, 0.62))
	mats["card_firelily"] = _make_card_mat(lib + "card.firelily", tf, Color(0.96, 0.28, 0.14))
	mats["card_superbloom_poppy"] = _make_card_mat(lib + "card.cupflower", tf, Color(0.96, 0.54, 0.14))
	mats["card_superbloom_lupine"] = _make_card_mat(lib + "card.fireweed", tf, Color(0.68, 0.34, 0.86))
	mats["card_broom"] = _make_card_mat(lib + "card.broom", tf, Color(0.84, 0.72, 0.22))
	mats["card_charred"] = _make_card_mat(lib + "card.charred", tf, Color(0.16, 0.15, 0.15))
	mats["card_irisfern"] = _make_card_mat(lib + "card.irisfern", tf, Color(0.38, 0.48, 0.66))

	# Grounded Seep & Halophile Red-Turquoise Brine Water Materials (0 emission!)
	var seep_m := StandardMaterial3D.new()
	seep_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	seep_m.albedo_color = Color(0.18, 0.38, 0.31, 0.88)
	seep_m.roughness = 0.09
	seep_m.metallic = 0.04
	mats["seep_water"] = seep_m

	var brine_m := StandardMaterial3D.new()
	brine_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	brine_m.albedo_color = Color(0.46, 0.16, 0.13, 0.90)
	brine_m.roughness = 0.08
	brine_m.metallic = 0.05
	mats["red_brine_water"] = brine_m

	return mats


static func _make_card_mat(folder: String, tf: Callable, tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.38
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = tint
	m.roughness = 0.82
	m.metallic = 0.0
	m.metallic_specular = 0.10
	m.backlight_enabled = true
	m.backlight = Color(tint.r * 0.28, tint.g * 0.28, tint.b * 0.20)
	var at: Texture2D = tf.call(folder + "/albedo.png", "albedo")
	if at == null:
		at = tf.call(folder + "/albedo.jpg", "albedo")
	if at != null:
		m.albedo_texture = at
	var nt: Texture2D = tf.call(folder + "/normal.jpg", "normal")
	if nt == null:
		nt = tf.call(folder + "/normal.png", "normal")
	if nt != null:
		m.normal_enabled = true
		m.normal_texture = nt
		m.normal_scale = 0.65
	return m


# ==============================================================================
# 2. 5-STAGE PYROPHYTIC & XENO TREE/SUCCULENT PROTOTYPES
# ==============================================================================

static func build_all_prototypes(protos: Dictionary, mats: Dictionary, allow_lplant: bool = true) -> void:
	protos.clear()
	for sp: String in TREE_SPECIES:
		var stage_map: Dictionary = {}
		for si: int in STAGES.size():
			stage_map[STAGES[si]] = _build_species_mesh(sp, si, mats)
		protos[sp] = stage_map
	if allow_lplant:
		var lp_keys := KLPlantSwap.wanted("cd")
		if not lp_keys.is_empty():
			KLPlantSwap.swap_nested_stage_meshes(protos, KLPlantSwap.keys_for(lp_keys, "cd."), "cd", 7)

	# Floor / burn-mosaic cluster prototypes
	protos["floor_firelily"] = _build_crossed_cluster_mesh(0.55, 0.62, 5, Rect2(0.0, 0.0, 1.0, 1.0), mats["card_firelily"])
	protos["floor_superbloom_poppy"] = _build_crossed_cluster_mesh(0.75, 0.58, 6, Rect2(0.0, 0.0, 0.5, 0.5), mats["card_superbloom_poppy"])
	protos["floor_superbloom_lupine"] = _build_crossed_cluster_mesh(0.70, 0.92, 5, Rect2(0.0, 0.0, 1.0, 1.0), mats["card_superbloom_lupine"])
	protos["floor_broom"] = _build_crossed_cluster_mesh(1.25, 1.15, 6, Rect2(0.0, 0.0, 1.0, 1.0), mats["card_broom"])
	protos["floor_charred_shrub"] = _build_crossed_cluster_mesh(1.10, 0.95, 4, Rect2(0.0, 0.0, 0.5, 0.5), mats["card_charred"])
	protos["floor_irisfern"] = _build_crossed_cluster_mesh(0.85, 0.48, 6, Rect2(0.0, 0.0, 1.0, 1.0), mats["card_irisfern"])
	protos["frill_burst_snag"] = _build_burst_frill_snag_mesh(mats)


static func _build_species_mesh(sp: String, stage_idx: int, mats: Dictionary) -> ArrayMesh:
	var sm := float(STAGE_MULTS[stage_idx])
	var am := ArrayMesh.new()
	var st_w := SurfaceTool.new()
	st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_f := SurfaceTool.new()
	st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_extra := SurfaceTool.new()
	var has_extra := false

	var bark_mat: Material = mats["bark_mallee"]
	var leaf_mat: Material = mats["card_mallee"]
	var extra_mat: Material = null

	if sp in ["prismmallee", "blackmallee"]:
		# Multi-stemmed lignotuber mallee (`6-13 m`)
		var is_blk := (sp == "blackmallee")
		bark_mat = mats["bark_blackmallee" if is_blk else "bark_mallee"]
		leaf_mat = mats["card_blackmallee" if is_blk else "card_mallee"]
		var h := 9.6 * sm
		var n_stems := 2 if stage_idx <= 1 else 4
		_append_tapered_limb(st_w, Vector3(0, -0.15, 0), Vector3(0, 0.35 * sm, 0), 0.38 * sqrt(sm), 0.32 * sqrt(sm), 8)
		for i: int in n_stems:
			var a := float(i) / float(n_stems) * TAU + 0.3
			var lean := (0.9 + 0.5 * float(i % 2)) * sm
			var tip := Vector3(cos(a) * lean * 1.8, h * (0.86 + 0.14 * float(i % 2)), sin(a) * lean * 1.8)
			var mid := Vector3(cos(a) * lean * 0.8, h * 0.45, sin(a) * lean * 0.8)
			_append_tapered_limb(st_w, Vector3(0, 0.22 * sm, 0), mid, 0.14 * sqrt(sm), 0.10 * sqrt(sm), 7)
			_append_tapered_limb(st_w, mid, tip, 0.10 * sqrt(sm), 0.04 * sqrt(sm), 6)
			_append_bough_rosette(st_f, tip, 1.85 * sm, 1.15 * sm, 7, Rect2(0.0, 0.0, 1.0, 1.0), true)

	elif sp == "pyre_pillar":
		# Alien fireproof banded teal-and-gold column (`11-26 m`) plumed above 12 m flame line!
		bark_mat = mats["bark_pillar"]
		leaf_mat = mats["card_pillar"]
		var h_p := 18.5 * sm
		var r_p := 0.46 * sqrt(sm)
		_append_tapered_limb(st_w, Vector3(0, -0.2, 0), Vector3(0, h_p * 0.55, 0), r_p * 1.15, r_p * 0.92, 10)
		_append_tapered_limb(st_w, Vector3(0, h_p * 0.55, 0), Vector3(0, h_p, 0), r_p * 0.92, r_p * 0.58, 10)
		for tier: int in 3:
			var ty := h_p * (0.76 + float(tier) * 0.11)
			_append_bough_rosette(st_f, Vector3(0, ty, 0), (2.4 - float(tier) * 0.45) * sm, 1.65 * sm, 8, Rect2(0.0, 0.0, 1.0, 1.0), false)

	elif sp == "frill_tree":
		# Alien Rift-lineage kiln cousin (`5-11 m`): ribbed bottle bole, rows of waxy fins, flared orange-red ruffled crown pod!
		bark_mat = mats["bark_frill"]
		leaf_mat = mats["card_frill"]
		var h_f := 8.2 * sm
		var r_f := 0.54 * sqrt(sm)
		_append_tapered_limb(st_w, Vector3(0, -0.15, 0), Vector3(0, h_f * 0.42, 0), r_f * 0.85, r_f * 1.18, 10)
		_append_tapered_limb(st_w, Vector3(0, h_f * 0.42, 0), Vector3(0, h_f * 0.92, 0), r_f * 1.18, r_f * 0.46, 10)
		for row_i: int in 4:
			var ry := h_f * (0.28 + float(row_i) * 0.16)
			_append_bough_rosette(st_f, Vector3(0, ry, 0), 1.35 * sm, 0.65 * sm, 6, Rect2(0.0, 0.0, 1.0, 1.0), false)
		if stage_idx >= 2:
			has_extra = true
			extra_mat = mats["card_frill_pod"]
			st_extra.begin(Mesh.PRIMITIVE_TRIANGLES)
			_append_bough_rosette(st_extra, Vector3(0, h_f * 0.94, 0), 1.45 * sm, 1.10 * sm, 7, Rect2(0.0, 0.0, 1.0, 1.0), false)

	elif sp == "parasolpine":
		# Tall bare plate-barked trunk holding flat umbrella crown above 12 m flames (`16-28 m`)
		bark_mat = mats["bark_pine"]
		leaf_mat = mats["card_pine"]
		var h_pp := 21.0 * sm
		var r_pp := 0.48 * sqrt(sm)
		_append_tapered_limb(st_w, Vector3(0, -0.2, 0), Vector3(0, h_pp * 0.72, 0), r_pp, r_pp * 0.66, 10)
		for bi: int in 5:
			var ab := float(bi) / 5.0 * TAU + 0.2
			var btip := Vector3(cos(ab) * 3.8 * sm, h_pp * (0.94 + 0.04 * float(bi % 2)), sin(ab) * 3.8 * sm)
			_append_tapered_limb(st_w, Vector3(0, h_pp * 0.70, 0), btip, r_pp * 0.42, r_pp * 0.14, 6)
			_append_bough_rosette(st_f, btip, 2.85 * sm, 1.15 * sm, 7, Rect2(0.0, 0.0, 1.0, 1.0), true)
		_append_bough_rosette(st_f, Vector3(0, h_pp, 0), 3.4 * sm, 1.35 * sm, 8, Rect2(0.0, 0.0, 1.0, 1.0), true)

	elif sp == "ghostgum":
		# Powdery white riparian wash eucalypt (`18-32 m`)
		bark_mat = mats["bark_ghostgum"]
		leaf_mat = mats["card_ghostgum"]
		var h_g := 22.5 * sm
		var r_g := 0.52 * sqrt(sm)
		_append_tapered_limb(st_w, Vector3(0, -0.2, 0), Vector3(0, h_g * 0.52, 0), r_g, r_g * 0.68, 10)
		for gi: int in 4:
			var ag := float(gi) / 4.0 * TAU + 0.5
			var gtip := Vector3(cos(ag) * 3.4 * sm, h_g * (0.85 + 0.05 * float(gi % 2)), sin(ag) * 3.4 * sm)
			_append_tapered_limb(st_w, Vector3(0, h_g * 0.50, 0), gtip, r_g * 0.45, r_g * 0.15, 7)
			_append_bough_rosette(st_f, gtip, 2.6 * sm, 1.5 * sm, 7, Rect2(0.0, 0.0, 1.0, 1.0), true)

	elif sp == "kopje_aloe_jade":
		# Forking kopje tree-aloe rosettes + ember jade + pink rainrose on `south`
		bark_mat = mats["bark_baobab"]
		leaf_mat = mats["card_aloe_blade"]
		var h_a := 5.4 * sm
		_append_tapered_limb(st_w, Vector3(0, -0.12, 0), Vector3(0, h_a * 0.48, 0), 0.34 * sqrt(sm), 0.24 * sqrt(sm), 8)
		for ai: int in 3:
			var aa := float(ai) / 3.0 * TAU
			var atip := Vector3(cos(aa) * 1.15 * sm, h_a * 0.88, sin(aa) * 1.15 * sm)
			_append_tapered_limb(st_w, Vector3(0, h_a * 0.45, 0), atip, 0.18 * sqrt(sm), 0.10 * sqrt(sm), 6)
			_append_bough_rosette(st_f, atip, 1.15 * sm, 0.85 * sm, 7, Rect2(0.0, 0.0, 1.0, 1.0), false)
		if stage_idx >= 2:
			has_extra = true
			extra_mat = mats["card_jade"]
			st_extra.begin(Mesh.PRIMITIVE_TRIANGLES)
			_append_bough_rosette(st_extra, Vector3(0.8 * sm, 0.75 * sm, 0.0), 0.95 * sm, 0.75 * sm, 6, Rect2(0.0, 0.0, 1.0, 1.0), false)

	elif sp == "pincushion_xeno":
		# Alien faceted teal-green gem-pod trunk (`4-8 m`) with golden-orange pompom heads!
		bark_mat = mats["stem_pincushion"]
		leaf_mat = mats["card_pincushion_pom"]
		var h_pc := 6.2 * sm
		_append_tapered_limb(st_w, Vector3(0, -0.12, 0), Vector3(0, h_pc * 0.55, 0), 0.42 * sqrt(sm), 0.56 * sqrt(sm), 6) # hexagonal gem facets!
		for pi: int in 4:
			var ap := float(pi) / 4.0 * TAU + 0.4
			var ptip := Vector3(cos(ap) * 1.25 * sm, h_pc * 0.90, sin(ap) * 1.25 * sm)
			_append_tapered_limb(st_w, Vector3(0, h_pc * 0.50, 0), ptip, 0.24 * sqrt(sm), 0.14 * sqrt(sm), 6)
			_append_bough_rosette(st_f, ptip, 0.95 * sm, 0.85 * sm, 7, Rect2(0.0, 0.0, 0.5, 0.5), false)

	elif sp == "swordspire_bloom":
		# Alien monocarpic silver blade rosette bolting a tall purple-magenta flower spire in post-fire `bloom`!
		bark_mat = mats["stem_pincushion"]
		leaf_mat = mats["card_silver_blade"]
		var h_sw := 3.1 * sm
		_append_tapered_limb(st_w, Vector3(0, -0.08, 0), Vector3(0, h_sw, 0), 0.14 * sqrt(sm), 0.05 * sqrt(sm), 7)
		_append_bough_rosette(st_f, Vector3(0, 0.25 * sm, 0), 1.35 * sm, 0.75 * sm, 9, Rect2(0.0, 0.0, 1.0, 1.0), false)
		if stage_idx >= 2:
			has_extra = true
			extra_mat = mats["card_purple_spire"]
			st_extra.begin(Mesh.PRIMITIVE_TRIANGLES)
			for spi: int in 3:
				_append_bough_rosette(st_extra, Vector3(0, h_sw * (0.48 + float(spi) * 0.22), 0), (0.68 - float(spi) * 0.14) * sm, 0.75 * sm, 6, Rect2(0.0, 0.0, 1.0, 1.0), false)

	else: # `edge_thorn_baobab`
		bark_mat = mats["bark_baobab"]
		leaf_mat = mats["card_acacia"]
		var h_eb := 14.5 * sm
		var r_eb := 0.82 * sqrt(sm)
		_append_tapered_limb(st_w, Vector3(0, -0.2, 0), Vector3(0, h_eb * 0.56, 0), r_eb, r_eb * 0.74, 10)
		for ei: int in 5:
			var ae := float(ei) / 5.0 * TAU
			var etip := Vector3(cos(ae) * 3.6 * sm, h_eb * 0.92, sin(ae) * 3.6 * sm)
			_append_tapered_limb(st_w, Vector3(0, h_eb * 0.54, 0), etip, r_eb * 0.36, r_eb * 0.12, 7)
			_append_bough_rosette(st_f, etip, 2.75 * sm, 0.95 * sm, 7, Rect2(0.0, 0.0, 1.0, 1.0), false)

	var mw := st_w.commit()
	if mw.get_surface_count() > 0:
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mw.surface_get_arrays(0))
		am.surface_set_material(am.get_surface_count() - 1, bark_mat)
	var mf := st_f.commit()
	if mf.get_surface_count() > 0:
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mf.surface_get_arrays(0))
		am.surface_set_material(am.get_surface_count() - 1, leaf_mat)
	if has_extra:
		var me := st_extra.commit()
		if me.get_surface_count() > 0:
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, me.surface_get_arrays(0))
			am.surface_set_material(am.get_surface_count() - 1, extra_mat)
	return am


static func _build_burst_frill_snag_mesh(mats: Dictionary) -> ArrayMesh:
	# Exploded post-fire `frill`-tree charred snag with split crown husk!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_tapered_limb(st, Vector3(0, -0.15, 0), Vector3(0, 3.8, 0), 0.48, 0.56, 9)
	for i: int in 5:
		var a := float(i) / 5.0 * TAU
		var splay := Vector3(cos(a) * 1.05, 5.1, sin(a) * 1.05)
		_append_tapered_limb(st, Vector3(cos(a) * 0.35, 3.6, sin(a) * 0.35), splay, 0.18, 0.04, 5)
	var am := st.commit()
	am.surface_set_material(0, mats["bark_char"])
	return am


static func _append_tapered_limb(st: SurfaceTool, p0: Vector3, p1: Vector3, r0: float, r1: float, segs: int) -> void:
	var axis := (p1 - p0)
	var len_l := axis.length()
	if len_l < 0.001:
		return
	var d := axis / len_l
	var ref := Vector3.RIGHT if absf(d.x) < 0.8 else Vector3.FORWARD
	var e1 := (ref - d * d.dot(ref)).normalized()
	var e2 := d.cross(e1).normalized()
	for i: int in segs:
		var a0 := float(i) / float(segs) * TAU
		var a1 := float(i + 1) / float(segs) * TAU
		var n0 := e1 * cos(a0) + e2 * sin(a0)
		var n1 := e1 * cos(a1) + e2 * sin(a1)
		var v00 := p0 + n0 * r0
		var v10 := p0 + n1 * r0
		var v01 := p1 + n0 * r1
		var v11 := p1 + n1 * r1
		var u0 := float(i) / float(segs)
		var u1 := float(i + 1) / float(segs)
		st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(v00)
		st.set_normal(n1); st.set_uv(Vector2(u1, 0.0)); st.add_vertex(v10)
		st.set_normal(n1); st.set_uv(Vector2(u1, len_l * 0.45)); st.add_vertex(v11)
		st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(v00)
		st.set_normal(n1); st.set_uv(Vector2(u1, len_l * 0.45)); st.add_vertex(v11)
		st.set_normal(n0); st.set_uv(Vector2(u0, len_l * 0.45)); st.add_vertex(v01)


static func _append_bough_rosette(
	st: SurfaceTool,
	anchor: Vector3,
	rad_w: float,
	rad_h: float,
	n_sprays: int,
	uv_rect: Rect2,
	stem_at_top: bool
) -> void:
	# Multi-pitched 3D cambered botanical spray rosette (`0` linear planks, `0` solid spheres!)
	for i: int in n_sprays:
		var az := float(i) / float(n_sprays) * TAU + float(i % 2) * 0.22
		var pitch := 0.28 + 0.34 * float(i % 3)
		var roll := 0.24 * sin(float(i) * 2.1)
		var radial := Vector3(cos(az), 0.0, sin(az))
		var lat := Vector3(-sin(az), 0.0, cos(az)).rotated(radial, roll)
		var out_dir := (radial * cos(pitch) + Vector3.UP * sin(pitch)).normalized()
		var mid := anchor + out_dir * (rad_w * 0.52) + Vector3.UP * (rad_h * 0.14)
		var tip := anchor + out_dir * rad_w - Vector3.UP * (rad_h * 0.10)
		var hw := rad_w * 0.38
		var v_anchor := uv_rect.position.y if stem_at_top else (uv_rect.position.y + uv_rect.size.y)
		var v_tip := (uv_rect.position.y + uv_rect.size.y) if stem_at_top else uv_rect.position.y
		var v_mid := 0.5 * (v_anchor + v_tip)
		var u0 := uv_rect.position.x
		var u1 := uv_rect.position.x + uv_rect.size.x

		var p0 := anchor - lat * (hw * 0.35)
		var p1 := anchor + lat * (hw * 0.35)
		var p2 := mid + lat * hw
		var p3 := mid - lat * hw
		var p4 := tip + lat * (hw * 0.65)
		var p5 := tip - lat * (hw * 0.65)
		var nrm := lat.cross(out_dir).normalized()
		if nrm.y < 0.0:
			nrm = -nrm
		st.set_normal(nrm); st.set_uv(Vector2(u0, v_anchor)); st.add_vertex(p0)
		st.set_normal(nrm); st.set_uv(Vector2(u1, v_anchor)); st.add_vertex(p1)
		st.set_normal(nrm); st.set_uv(Vector2(u1, v_mid)); st.add_vertex(p2)
		st.set_normal(nrm); st.set_uv(Vector2(u0, v_anchor)); st.add_vertex(p0)
		st.set_normal(nrm); st.set_uv(Vector2(u1, v_mid)); st.add_vertex(p2)
		st.set_normal(nrm); st.set_uv(Vector2(u0, v_mid)); st.add_vertex(p3)

		st.set_normal(nrm); st.set_uv(Vector2(u0, v_mid)); st.add_vertex(p3)
		st.set_normal(nrm); st.set_uv(Vector2(u1, v_mid)); st.add_vertex(p2)
		st.set_normal(nrm); st.set_uv(Vector2(u1, v_tip)); st.add_vertex(p4)
		st.set_normal(nrm); st.set_uv(Vector2(u0, v_mid)); st.add_vertex(p3)
		st.set_normal(nrm); st.set_uv(Vector2(u1, v_tip)); st.add_vertex(p4)
		st.set_normal(nrm); st.set_uv(Vector2(u0, v_tip)); st.add_vertex(p5)


static func _build_crossed_cluster_mesh(rad_w: float, h: float, n_cards: int, uv_rect: Rect2, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in n_cards:
		var a := float(i) / float(n_cards) * TAU
		var lat := Vector3(-sin(a), 0.0, cos(a)) * (rad_w * 0.5)
		var out := Vector3(cos(a), 0.0, sin(a)) * (rad_w * 0.26)
		var p0 := -lat - Vector3(0, 0.04, 0)
		var p1 := lat - Vector3(0, 0.04, 0)
		var p2 := lat * 1.15 + out + Vector3(0, h, 0)
		var p3 := -lat * 1.15 + out + Vector3(0, h, 0)
		var u0 := uv_rect.position.x
		var u1 := uv_rect.position.x + uv_rect.size.x
		var v0 := uv_rect.position.y + uv_rect.size.y
		var v1 := uv_rect.position.y
		st.set_normal(Vector3.UP); st.set_uv(Vector2(u0, v0)); st.add_vertex(p0)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(u1, v0)); st.add_vertex(p1)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(u1, v1)); st.add_vertex(p2)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(u0, v0)); st.add_vertex(p0)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(u1, v1)); st.add_vertex(p2)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(u0, v1)); st.add_vertex(p3)
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


# ==============================================================================
# 3. SIGNATURE LANDFORM BUILDERS (GRANOPHYRE KOPJES, TIBASALT FLOWS, TERMITE CATHEDRALS)
# ==============================================================================

static func build_stepped_kopje_mesh(rad: float, h: float, seed_f: float, mat: Material) -> ArrayMesh:
	# Differentiated impact-melt granophyre stepped tor (`6-9 m` exfoliated slab tiers + basal skirt)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tiers := 4
	var segs := 18
	for ti: int in tiers:
		var y0 := (-2.2 if ti == 0 else (h * float(ti) / float(tiers) - 0.35))
		var y1 := h * float(ti + 1) / float(tiers)
		var r0 := rad * (1.0 - float(ti) * 0.21)
		var r1 := r0 * 0.84
		var off_x := sin(seed_f + float(ti) * 1.7) * rad * 0.08
		var off_z := cos(seed_f + float(ti) * 2.1) * rad * 0.08
		var top_c := Vector3(off_x, y1, off_z)
		for si: int in segs:
			var a0 := float(si) / float(segs) * TAU
			var a1 := float(si + 1) / float(segs) * TAU
			var w0 := 0.88 + 0.16 * sin(a0 * 3.0 + seed_f + float(ti))
			var w1 := 0.88 + 0.16 * sin(a1 * 3.0 + seed_f + float(ti))
			var d0 := Vector3(cos(a0), 0.0, sin(a0))
			var d1 := Vector3(cos(a1), 0.0, sin(a1))
			var b0 := Vector3(off_x, y0, off_z) + d0 * (r0 * w0)
			var b1 := Vector3(off_x, y0, off_z) + d1 * (r0 * w1)
			var t0 := Vector3(off_x, y1, off_z) + d0 * (r1 * w0)
			var t1 := Vector3(off_x, y1, off_z) + d1 * (r1 * w1)
			st.set_normal(d0); st.set_uv(Vector2(0, 0)); st.add_vertex(b0)
			st.set_normal(d1); st.set_uv(Vector2(1, 0)); st.add_vertex(b1)
			st.set_normal(d1); st.set_uv(Vector2(1, 1)); st.add_vertex(t1)
			st.set_normal(d0); st.set_uv(Vector2(0, 0)); st.add_vertex(b0)
			st.set_normal(d1); st.set_uv(Vector2(1, 1)); st.add_vertex(t1)
			st.set_normal(d0); st.set_uv(Vector2(0, 1)); st.add_vertex(t0)
			st.set_normal(Vector3.UP); st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(top_c)
			st.set_normal(Vector3.UP); st.set_uv(Vector2(1, 0)); st.add_vertex(t1)
			st.set_normal(Vector3.UP); st.set_uv(Vector2(0, 0)); st.add_vertex(t0)
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


static func build_fluted_termite_cathedral_mesh(rad: float, h: float, mat: Material) -> ArrayMesh:
	# Fluted dense-air (`1.76 atm`) red-clay termite cathedral spire (`3.5 - 8.5 m`)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 7
	var segs := 16
	for ri: int in (rings - 1):
		var t0 := float(ri) / float(rings - 1)
		var t1 := float(ri + 1) / float(rings - 1)
		var y0 := -0.6 + t0 * h
		var y1 := -0.6 + t1 * h
		var r0 := rad * pow(1.0 - t0 * 0.88, 0.72)
		var r1 := rad * pow(1.0 - t1 * 0.88, 0.72)
		for si: int in segs:
			var a0 := float(si) / float(segs) * TAU
			var a1 := float(si + 1) / float(segs) * TAU
			var fl0 := 1.0 + 0.24 * cos(a0 * 7.0)
			var fl1 := 1.0 + 0.24 * cos(a1 * 7.0)
			var d0 := Vector3(cos(a0), 0.25, sin(a0)).normalized()
			var d1 := Vector3(cos(a1), 0.25, sin(a1)).normalized()
			var v00 := Vector3(cos(a0) * r0 * fl0, y0, sin(a0) * r0 * fl0)
			var v10 := Vector3(cos(a1) * r0 * fl1, y0, sin(a1) * r0 * fl1)
			var v01 := Vector3(cos(a0) * r1 * fl0, y1, sin(a0) * r1 * fl0)
			var v11 := Vector3(cos(a1) * r1 * fl1, y1, sin(a1) * r1 * fl1)
			st.set_normal(d0); st.set_uv(Vector2(0, t0)); st.add_vertex(v00)
			st.set_normal(d1); st.set_uv(Vector2(1, t0)); st.add_vertex(v10)
			st.set_normal(d1); st.set_uv(Vector2(1, t1)); st.add_vertex(v11)
			st.set_normal(d0); st.set_uv(Vector2(0, t0)); st.add_vertex(v00)
			st.set_normal(d1); st.set_uv(Vector2(1, t1)); st.add_vertex(v11)
			st.set_normal(d0); st.set_uv(Vector2(0, t1)); st.add_vertex(v01)
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am
