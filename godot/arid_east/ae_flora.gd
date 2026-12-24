extends RefCounted
## ARID EAST (SE DESERT / BOWL, E BADLANDS & EAST ABYSS) 5-STAGE (`seedling`..`veteran`)
## 1K-PBR FLORA SYNTHESISER (`godot/arid_east/ae_flora.gd`).
##
## Builds all 5 canonical growth stages (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`)
## across 28 species spanning:
##   1. SE Desert (`bowl-sedesert`): Cardon candelabra, Boojum & scarlet-tipped Ocotillo,
##      1,500-yr strap-leaf Welwitschia, Fremont cottonwood / thorn acacia, 28 m aerial-root
##      Mantis banyan fig, 3D sand-cone Nebkha tamarisk, and non-emissive salt-ribbed Brinelamp.
##   2. E Badlands (`ebadlands`): Strip-bark twisted Utah juniper, Colorado pinyon, staghorn
##      cholla & flower-mast yucca, sagebrush/rabbitbrush, autumn canyon maple/cottonwood,
##      cliff-seep Maidenhair fern hanging gardens, montane orange-bark Ponderosa & white-bark
##      Quaking Aspen, magenta burn-scar Fireweed, 5,000-yr Great Basin Bristlecone & krummholz,
##      and alpine periglacial cushion campion.
##   3. East Abyss (`eastabyss`, 2.0 atm dense air): Towering iridescent-bark Skyscale
##      Lepidodendron (with trunk scalefruit), fluted Sigillaria seal-tree (with dry leaf skirt),
##      prop-rooted Strap Cordaite, jointed Calamites giant horsetail, digitate Calamophyton
##      sabkha water-palm, BSh scarp-bench Pleuromeia Stub-lycopsid, canonically purple (0x7648b0)
##      post-fire Vain fronds & scarlet Emberlilies, tricolor dichotomous Clubmoss cushions,
##      razor-flat 1-3 tier fire-charred Cork-bark Umbrella trees, tiered Rope Araucaria, and
##      armored Salt-Cycad + crimson Samphire clusters.
##
## Zero spherical green bubble domes, zero single-plank linear billboards, zero unshaded night glow.

const KRand := preload("res://tests/rand/krand.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const TbFlora := preload("res://tectonic_basin/tb_flora.gd")
const CtbFlora := preload("res://catch_twins_bowl/ctb_flora.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]

const SEDESERT_SPECIES := [
	"sedesert_cardon_candelabra",
	"sedesert_boojum_ocotillo",
	"sedesert_welwitschia",
	"sedesert_cottonwood_acacia",
	"mantis_aerial_fig",
	"bowl_nebkha_tamarisk",
	"bowl_brinelamp",
]

const EBADLANDS_SPECIES := [
	"ebad_twisted_juniper",
	"ebad_pinyon_pine",
	"ebad_cholla_yucca",
	"ebad_sage_rabbitbrush",
	"ebad_canyon_maple_cottonwood",
	"ebad_maidenhair_hanging_garden",
	"ebad_ponderosa_aspen",
	"ebad_fireweed_lupine",
	"ebad_bristlecone_krummholz",
	"ebad_alpine_cushion",
]

const EASTABYSS_XENO_SPECIES := [
	"abyss_skyscale_lepidodendron",
	"abyss_sigillaria_sealtree",
	"abyss_strap_cordaite",
	"abyss_calamites_horsetail",
	"abyss_calamophyton_palm",
	"abyss_stub_pleuromeia",
	"abyss_purple_vain",
	"abyss_tricolor_clubmoss",
]

const EASTABYSS_SAVANNA_SPECIES := [
	"abyss_shelf_umbrella",
	"abyss_rope_araucaria",
	"abyss_salt_cycad_samphire",
]

const FULL_CARD := Rect2(0.04, 0.04, 0.92, 0.92)
const RECT_9CELL_MID := Rect2(0.338, 0.338, 0.324, 0.324)
const RECT_3X1_MID := Rect2(0.340, 0.030, 0.320, 0.940)
const RECT_2X3_LEFT_MID := Rect2(0.015, 0.338, 0.470, 0.324)
const RECT_WHOLE_PLATE := Rect2(0.0, 0.0, 1.0, 1.0)


static func _make_card_mat(
	folder: String,
	tex_fn: Callable,
	tint: Color,
	rough: float = 0.72,
	uv_rect: Rect2 = RECT_9CELL_MID
) -> StandardMaterial3D:
	var m := OhFauna.make_pbr(folder, tex_fn, tint, maxf(rough, 0.78), 0.0, Vector3.ONE, false)
	m.roughness_texture = null
	m.roughness = maxf(rough, 0.78)
	m.metallic_specular = 0.13
	m.uv1_scale = Vector3(uv_rect.size.x, uv_rect.size.y, 1.0)
	m.uv1_offset = Vector3(uv_rect.position.x, uv_rect.position.y, 0.0)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.30
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.backlight_enabled = true
	m.backlight = Color(0.24, 0.24, 0.18)
	m.emission_enabled = false
	return m


static func _add_crossed_foliage_sprig(
	B: Dictionary,
	pos: Vector3,
	dir: Vector3,
	w: float,
	h: float,
	cell: Rect2,
	col_base: Color,
	col_tip: Color,
	rng: RefCounted
) -> void:
	var up_d := dir.normalized() if dir.length_squared() > 1e-5 else Vector3.UP
	var ref := Vector3.FORWARD if absf(up_d.y) > 0.92 else Vector3.UP
	var side1 := up_d.cross(ref).normalized()
	var side2 := up_d.cross(side1).normalized()
	var rot_a := float(rng.call("range_f", 0.0, TAU))
	var ca := cos(rot_a)
	var sa := sin(rot_a)
	var ax1 := side1 * ca + side2 * sa
	var ax2 := -side1 * sa + side2 * ca
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	for ax: Vector3 in [ax1, ax2]:
		var base := V.size()
		var p0 := pos - ax * (w * 0.5)
		var p1 := pos + ax * (w * 0.5)
		var p2 := pos + up_d * h + ax * (w * 0.46)
		var p3 := pos + up_d * h - ax * (w * 0.46)
		var nrm := (up_d * 0.65 + ax.cross(up_d) * 0.35).normalized()
		V.append(p0); N.append(nrm); UV0.append(Vector2(cell.position.x, cell.position.y + cell.size.y)); C.append(col_base)
		V.append(p1); N.append(nrm); UV0.append(Vector2(cell.position.x + cell.size.x, cell.position.y + cell.size.y)); C.append(col_base)
		V.append(p2); N.append(nrm); UV0.append(Vector2(cell.position.x + cell.size.x, cell.position.y)); C.append(col_tip)
		V.append(p3); N.append(nrm); UV0.append(Vector2(cell.position.x, cell.position.y)); C.append(col_tip)
		IDX.append_array([base, base + 1, base + 2, base, base + 2, base + 3])


static func _add_arch_frond(
	B: Dictionary,
	origin: Vector3,
	yaw: float,
	length: float,
	width: float,
	droop: float,
	rise: float,
	cell: Rect2,
	col_base: Color,
	col_tip: Color
) -> void:
	var fwd := Vector3(cos(yaw), 0.0, sin(yaw))
	var right := Vector3(-sin(yaw), 0.0, cos(yaw))
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var segs := 4
	var base := V.size()
	for i: int in range(segs + 1):
		var t := float(i) / float(segs)
		var r := length * t
		var y := length * (rise * sin(t * PI * 0.62) - droop * t * t)
		var w_here := width * sin(clampf(t * 0.82 + 0.14, 0.0, 1.0) * PI)
		var ctr := origin + fwd * r + Vector3(0.0, y, 0.0)
		var col := col_base.lerp(col_tip, t)
		var v_uv := cell.position.y + cell.size.y * (1.0 - t)
		V.append(ctr - right * (w_here * 0.5)); N.append(Vector3.UP); UV0.append(Vector2(cell.position.x, v_uv)); C.append(col)
		V.append(ctr + right * (w_here * 0.5)); N.append(Vector3.UP); UV0.append(Vector2(cell.position.x + cell.size.x, v_uv)); C.append(col)
	for i2: int in segs:
		var a := base + i2 * 2
		IDX.append_array([a, a + 1, a + 3, a, a + 3, a + 2])


static func _add_leaf_umbrella_tier(
	B: Dictionary,
	ctr: Vector3,
	rad_x: float,
	rad_z: float,
	thickness: float,
	sprigs: int,
	col_bot: Color,
	col_top: Color,
	seed_i: int,
	droop: float = 0.14
) -> void:
	## Builds a multi-card layered botanical canopy tier out of arched fronds + angled crossed sprigs
	## (eliminates both spherical green bubble domes AND flat 1-plane linear foliage strips).
	var rng := KRand.Stream.new(seed_i)
	var n_fronds := maxi(6, sprigs)
	for fi: int in n_fronds:
		var yaw := (float(fi) / float(n_fronds)) * TAU + rng.range_f(-0.18, 0.18)
		var r_here := lerpf(rad_x, rad_z, absf(sin(yaw))) * rng.range_f(0.78, 1.08)
		var y_off := rng.range_f(-0.28, 0.32) * thickness
		_add_arch_frond(
			B,
			ctr + Vector3(cos(yaw) * r_here * 0.12, y_off, sin(yaw) * r_here * 0.12),
			yaw,
			r_here * 0.94,
			maxf(0.45, r_here * 0.52),
			droop,
			0.16,
			FULL_CARD,
			col_bot,
			col_top
		)
	var n_sprigs := maxi(4, int(round(float(sprigs) * 0.75)))
	for si: int in n_sprigs:
		var ang := (float(si) / float(n_sprigs)) * TAU + rng.range_f(-0.25, 0.25)
		var dist := rng.range_f(0.15, 0.74) * ((rad_x + rad_z) * 0.5)
		var pos := ctr + Vector3(cos(ang) * dist, rng.range_f(-0.22, 0.25) * thickness, sin(ang) * dist)
		var tilt_dir := Vector3(cos(ang) * 0.42, 0.90, sin(ang) * 0.42).normalized()
		var sw := maxf(0.42, ((rad_x + rad_z) * 0.5) * rng.range_f(0.36, 0.56))
		var sh := maxf(0.36, thickness * rng.range_f(0.75, 1.28))
		_add_crossed_foliage_sprig(B, pos, tilt_dir, sw, sh, FULL_CARD, col_bot, col_top, rng)


static func build_all_prototypes(protos: Dictionary, repo_root: String, tex_cache: Dictionary, allow_lplant: bool = true) -> Dictionary:
	var lib := repo_root + "/core/materials/library/"
	var tf := func(p: String, role: String) -> Texture2D:
		return RfGeo._tex(p, role, tex_cache)

	var mats := {
		# Barks & structural stems (100% 1K PBR, zero emission)
		"bark_cacti": OhFauna.make_pbr(lib + "bark.frill.ribbed", tf, Color(0.36, 0.52, 0.30), 0.62, 0.0, Vector3(1.4, 2.2, 1.4), false),
		"bark_boojum": OhFauna.make_pbr(lib + "bark.boojum", tf, Color(0.76, 0.72, 0.60), 0.78, 0.0, Vector3(1.2, 2.0, 1.2), false),
		"bark_poplar": OhFauna.make_pbr(lib + "bark.poplar.euphrates", tf, Color(0.72, 0.66, 0.56), 0.84, 0.0, Vector3(1.0, 2.2, 1.0), false),
		"bark_mesquite": OhFauna.make_pbr(lib + "bark.mesquite", tf, Color(0.54, 0.44, 0.34), 0.88, 0.0, Vector3(1.0, 2.2, 1.0), false),
		"bark_strangler": OhFauna.make_pbr(lib + "bark.strangler", tf, Color(0.62, 0.56, 0.48), 0.82, 0.0, Vector3(1.2, 2.4, 1.2), false),
		"bark_saxaul": OhFauna.make_pbr(lib + "bark.saxaul", tf, Color(0.66, 0.58, 0.48), 0.86, 0.0, Vector3(1.0, 2.0, 1.0), false),
		"bark_juniper": OhFauna.make_pbr(lib + "bark.juniper", tf, Color(0.62, 0.48, 0.38), 0.86, 0.0, Vector3(1.0, 2.4, 1.0), false),
		"bark_ghostwood": OhFauna.make_pbr(lib + "bark.ghostwood", tf, Color(0.84, 0.82, 0.78), 0.76, 0.0, Vector3(1.0, 2.4, 1.0), false),
		"bark_pinyon": OhFauna.make_pbr(lib + "bark.pine.scale", tf, Color(0.56, 0.46, 0.38), 0.86, 0.0, Vector3(1.0, 2.2, 1.0), false),
		"bark_ponderosa": OhFauna.make_pbr(lib + "bark.ponderosa", tf, Color(0.82, 0.56, 0.34), 0.82, 0.0, Vector3(1.0, 2.4, 1.0), false),
		"bark_aspen": OhFauna.make_pbr(lib + "bark.birch", tf, Color(0.92, 0.90, 0.85), 0.74, 0.0, Vector3(1.0, 2.4, 1.0), false),
		"bark_bristlecone": OhFauna.make_pbr(lib + "bark.amber", tf, Color(0.78, 0.52, 0.28), 0.78, 0.0, Vector3(1.0, 2.4, 1.0), false),
		"bark_lepido": OhFauna.make_pbr(lib + "bark.lepido", tf, Color(0.42, 0.54, 0.48), 0.58, 0.08, Vector3(1.4, 3.0, 1.4), false),
		"bark_pillar": OhFauna.make_pbr(lib + "bark.pillar", tf, Color(0.46, 0.50, 0.42), 0.72, 0.02, Vector3(1.2, 2.8, 1.2), false),
		"bark_skirt": OhFauna.make_pbr(lib + "bark.skirt", tf, Color(0.68, 0.56, 0.38), 0.88, 0.0, Vector3(1.4, 1.8, 1.4), false),
		"bark_mangrove": OhFauna.make_pbr(lib + "bark.mangrove", tf, Color(0.48, 0.42, 0.36), 0.82, 0.0, Vector3(1.0, 2.4, 1.0), false),
		"bark_calamites": OhFauna.make_pbr(lib + "bark.bamboo.jade", tf, Color(0.46, 0.62, 0.42), 0.52, 0.04, Vector3(1.0, 2.8, 1.0), false),
		"bark_palm_spined": OhFauna.make_pbr(lib + "bark.palm.spined", tf, Color(0.58, 0.50, 0.40), 0.84, 0.0, Vector3(1.0, 2.4, 1.0), false),
		"bark_stub_scale": OhFauna.make_pbr(lib + "bark.scales.hooked", tf, Color(0.62, 0.54, 0.42), 0.78, 0.0, Vector3(1.2, 2.2, 1.2), false),
		"bark_char_cork": OhFauna.make_pbr(lib + "bark.char", tf, Color(0.30, 0.26, 0.24), 0.90, 0.0, Vector3(1.0, 2.4, 1.0), false),
		"bark_araucaria": OhFauna.make_pbr(lib + "bark.araucaria", tf, Color(0.48, 0.42, 0.38), 0.82, 0.0, Vector3(1.2, 2.6, 1.2), false),
		"bark_cycad": OhFauna.make_pbr(lib + "bark.armored", tf, Color(0.44, 0.38, 0.32), 0.84, 0.0, Vector3(1.4, 1.8, 1.4), false),
		# Volumetric pods, cones, sand nebkha & moss bolsters
		"nebkha_sand": OhFauna.make_pbr(lib + "ground.sand.dune", tf, Color(0.88, 0.76, 0.58), 0.90, 0.0, Vector3(1.8, 1.8, 1.8), false),
		"brine_pod": OhFauna.make_pbr(lib + "organic.pleat.skin", tf, Color(0.86, 0.48, 0.40), 0.38, 0.04, Vector3(1.5, 1.5, 1.5), false),
		"cone_orange": OhFauna.make_pbr(lib + "organic.cap.orange", tf, Color(0.92, 0.48, 0.16), 0.58, 0.0, Vector3(1.6, 1.6, 1.6), false),
		"scalefruit": OhFauna.make_pbr(lib + "organic.scale.terracotta", tf, Color(0.84, 0.56, 0.30), 0.54, 0.04, Vector3(1.8, 1.8, 1.8), false),
		"seep_moss": OhFauna.make_pbr(lib + "organic.moss.gnamma", tf, Color(0.30, 0.52, 0.28), 0.86, 0.0, Vector3(1.8, 1.8, 1.8), false),
		"alpine_cushion_dome": OhFauna.make_pbr(lib + "surface.cushion", tf, Color(0.46, 0.58, 0.34), 0.86, 0.0, Vector3(2.2, 2.2, 2.2), false),
		# Botanical alpha-scissored leaf-spray cards
		"card_acacia": _make_card_mat(lib + "card.acacia", tf, Color(0.56, 0.68, 0.36), 0.74),
		"card_poplar": _make_card_mat(lib + "card.poplar.euphrates", tf, Color(0.78, 0.74, 0.34), 0.72),
		"card_fig": _make_card_mat(lib + "card.fig", tf, Color(0.36, 0.58, 0.30), 0.68),
		"card_tamarisk": _make_card_mat(lib + "card.tamarisk", tf, Color(0.68, 0.66, 0.56), 0.76),
		"card_flametip": _make_card_mat(lib + "card.flametip", tf, Color(0.94, 0.32, 0.18), 0.64),
		"card_pandan": _make_card_mat(lib + "card.strap.pandan", tf, Color(0.56, 0.58, 0.36), 0.76),
		"card_brinelamp": _make_card_mat(lib + "card.brinelamp", tf, Color(0.88, 0.42, 0.38), 0.66),
		"card_juniper": _make_card_mat(lib + "card.juniper", tf, Color(0.42, 0.54, 0.38), 0.76),
		"card_pine": _make_card_mat(lib + "card.pine", tf, Color(0.40, 0.54, 0.34), 0.74),
		"card_ponderosa": _make_card_mat(lib + "card.pine.b", tf, Color(0.44, 0.58, 0.32), 0.74),
		"card_aspen": _make_card_mat(lib + "card.aspen", tf, Color(0.92, 0.78, 0.24), 0.68),
		"card_maple": _make_card_mat(lib + "card.samara.maple", tf, Color(0.88, 0.42, 0.22), 0.70),
		"card_yucca_spike": _make_card_mat(lib + "card.flowerspike", tf, Color(0.96, 0.92, 0.78), 0.66),
		"card_succulent": _make_card_mat(lib + "card.scarp.succulents", tf, Color(0.54, 0.64, 0.42), 0.72),
		"card_sage": _make_card_mat(lib + "card.sage", tf, Color(0.66, 0.72, 0.64), 0.80),
		"card_rabbitbrush": _make_card_mat(lib + "card.broom", tf, Color(0.88, 0.78, 0.26), 0.76),
		"card_maidenhair": _make_card_mat(lib + "card.fern.green", tf, Color(0.36, 0.68, 0.36), 0.68),
		"card_fireweed": _make_card_mat(lib + "card.fireweed", tf, Color(0.88, 0.30, 0.64), 0.68),
		"card_krummholz": _make_card_mat(lib + "card.krummholz", tf, Color(0.36, 0.48, 0.34), 0.76, RECT_2X3_LEFT_MID),
		"card_campion": _make_card_mat(lib + "card.cushion.anemone", tf, Color(0.92, 0.62, 0.74), 0.72),
		"card_clubmoss": _make_card_mat(lib + "card.clubmoss", tf, Color(0.36, 0.62, 0.44), 0.70),
		"card_clubmoss_tri": _make_card_mat(lib + "card.clubmoss.sprig", tf, Color(0.76, 0.78, 0.76), 0.70),
		"card_needle_whorl": _make_card_mat(lib + "card.frond.needle", tf, Color(0.44, 0.66, 0.42), 0.68, RECT_3X1_MID),
		"card_sabkha_palm": _make_card_mat(lib + "card.palm.costa", tf, Color(0.52, 0.64, 0.38), 0.72),
		"card_purple_vain": _make_card_mat(lib + "card.fern.porcelain", tf, Color(0.58, 0.34, 0.84), 0.66),
		"card_emberlily": _make_card_mat(lib + "card.firelily", tf, Color(0.96, 0.32, 0.16), 0.62),
		"card_umbrella": _make_card_mat(lib + "card.umbrella.plate", tf, Color(0.54, 0.64, 0.32), 0.74, RECT_WHOLE_PLATE),
		"card_araucaria": _make_card_mat(lib + "card.frond.fractal", tf, Color(0.34, 0.50, 0.32), 0.72, RECT_3X1_MID),
		"card_samphire": _make_card_mat(lib + "card.samphire", tf, Color(0.84, 0.32, 0.30), 0.70),
	}

	for st_i: int in STAGES.size():
		var st_nm: String = STAGES[st_i]
		# 1. SE Desert (`bowl-sedesert`)
		protos["sedesert_cardon_candelabra:" + st_nm] = _build_cardon_candelabra(st_i, mats)
		protos["sedesert_boojum_ocotillo:" + st_nm] = _build_boojum_ocotillo(st_i, mats)
		protos["sedesert_welwitschia:" + st_nm] = _build_welwitschia(st_i, mats)
		protos["sedesert_cottonwood_acacia:" + st_nm] = _build_cottonwood_acacia(st_i, mats)
		protos["mantis_aerial_fig:" + st_nm] = _build_mantis_aerial_fig(st_i, mats)
		protos["bowl_nebkha_tamarisk:" + st_nm] = _build_nebkha_tamarisk(st_i, mats)
		protos["bowl_brinelamp:" + st_nm] = _build_bowl_brinelamp(st_i, mats)

		# 2. E Badlands (`ebadlands`)
		protos["ebad_twisted_juniper:" + st_nm] = _build_twisted_juniper(st_i, mats)
		protos["ebad_pinyon_pine:" + st_nm] = _build_pinyon_pine(st_i, mats)
		protos["ebad_cholla_yucca:" + st_nm] = _build_cholla_yucca(st_i, mats)
		protos["ebad_sage_rabbitbrush:" + st_nm] = _build_sage_rabbitbrush(st_i, mats)
		protos["ebad_canyon_maple_cottonwood:" + st_nm] = _build_canyon_maple_cottonwood(st_i, mats)
		protos["ebad_maidenhair_hanging_garden:" + st_nm] = _build_maidenhair_hanging_garden(st_i, mats)
		protos["ebad_ponderosa_aspen:" + st_nm] = _build_ponderosa_aspen(st_i, mats)
		protos["ebad_fireweed_lupine:" + st_nm] = _build_fireweed_lupine(st_i, mats)
		protos["ebad_bristlecone_krummholz:" + st_nm] = _build_bristlecone_krummholz(st_i, mats)
		protos["ebad_alpine_cushion:" + st_nm] = _build_alpine_cushion(st_i, mats)

		# 3. East Abyss (`eastabyss`)
		protos["abyss_skyscale_lepidodendron:" + st_nm] = _build_skyscale_lepidodendron(st_i, mats)
		protos["abyss_sigillaria_sealtree:" + st_nm] = _build_sigillaria_sealtree(st_i, mats)
		protos["abyss_strap_cordaite:" + st_nm] = _build_strap_cordaite(st_i, mats)
		protos["abyss_calamites_horsetail:" + st_nm] = _build_calamites_horsetail(st_i, mats)
		protos["abyss_calamophyton_palm:" + st_nm] = _build_calamophyton_palm(st_i, mats)
		protos["abyss_stub_pleuromeia:" + st_nm] = _build_stub_pleuromeia(st_i, mats)
		protos["abyss_purple_vain:" + st_nm] = _build_purple_vain(st_i, mats)
		protos["abyss_tricolor_clubmoss:" + st_nm] = _build_tricolor_clubmoss(st_i, mats)
		protos["abyss_shelf_umbrella:" + st_nm] = _build_shelf_umbrella(st_i, mats)
		protos["abyss_rope_araucaria:" + st_nm] = _build_rope_araucaria(st_i, mats)
		protos["abyss_salt_cycad_samphire:" + st_nm] = _build_salt_cycad_samphire(st_i, mats)

	if allow_lplant:
		var lp_ae := KLPlantSwap.wanted("ae")
		if not lp_ae.is_empty():
			KLPlantSwap.swap_stage_meshes(protos, lp_ae, "ae", 7, {"bowl_nebkha_tamarisk": {"surface": 0, "y_lift": 0.48}})
	return mats


# ==============================================================================
# 1. SE DESERT (`bowl-sedesert`) 5-STAGE BUILDERS
# ==============================================================================

static func _build_cardon_candelabra(st_i: int, mats: Dictionary) -> ArrayMesh:
	var am := ArrayMesh.new()
	var B_stem := TbFlora._new_buf()
	var B_bloom := TbFlora._new_buf()
	var heights := [0.62, 1.95, 4.3, 7.4, 9.8]
	var rads0 := [0.16, 0.24, 0.34, 0.44, 0.54]
	var arm_counts := [0, 1, 3, 5, 7]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]

	var pts: Array[Vector3] = []
	var rads: Array[float] = []
	for k: int in 8:
		var t := float(k) / 7.0
		var r_k := rb * (0.85 + 0.25 * sin(t * PI * 0.85)) * (0.45 if k == 7 else 1.0)
		pts.append(Vector3(0.0, t * H - 0.20, 0.0))
		rads.append(r_k)
	TbFlora._add_tube(B_stem, pts, rads, 11, Color(0.68, 0.74, 0.56), Color(0.86, 0.96, 0.74), 11, 0.14)
	if st_i >= 3:
		TbFlora._add_cup_blossom(B_bloom, Vector3(0.0, H - 0.18, 0.0), 6, rb * 0.85, 0.24, Color(0.96, 0.84, 0.32), Color(0.98, 0.96, 0.86))

	var n_arms: int = arm_counts[st_i]
	for ai: int in n_arms:
		var ang := (float(ai) / float(maxi(1, n_arms))) * TAU + 0.42 * float(ai)
		var y_base := H * lerpf(0.26, 0.56, float(ai % 3) / 2.0)
		var out_d := rb * 1.1 + 0.65 + 0.28 * float(ai % 2)
		var arm_top := minf(H * (0.82 + 0.14 * float(ai % 2)), H + 0.35)
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var ap: Array[Vector3] = [
			Vector3(0.0, y_base, 0.0),
			dir * (out_d * 0.55) + Vector3(0.0, y_base + 0.12, 0.0),
			dir * out_d + Vector3(0.0, y_base + 0.52, 0.0),
			dir * (out_d * 1.03) + Vector3(0.0, lerpf(y_base + 0.6, arm_top, 0.55), 0.0),
			dir * out_d + Vector3(0.0, arm_top, 0.0),
		]
		var ar := rb * 0.72
		var arads: Array[float] = [ar * 0.75, ar * 0.88, ar, ar * 0.95, ar * 0.42]
		TbFlora._add_tube(B_stem, ap, arads, 9, Color(0.72, 0.78, 0.60), Color(0.88, 0.98, 0.76), 9, 0.13)
		if st_i >= 3:
			TbFlora._add_cup_blossom(B_bloom, dir * out_d + Vector3(0.0, arm_top, 0.0), 5, ar * 0.8, 0.20, Color(0.96, 0.84, 0.32), Color(0.98, 0.96, 0.86), ang)

	TbFlora._buf_to_surface(am, B_stem, mats["bark_cacti"])
	TbFlora._buf_to_surface(am, B_bloom, mats["card_yucca_spike"])
	return am


static func _build_boojum_ocotillo(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Inverted-carrot pachycaul Boojum spire + radiating scarlet-tipped Ocotillo whip-canes!
	var am := ArrayMesh.new()
	var B_trunk := TbFlora._new_buf()
	var B_leaf := TbFlora._new_buf()
	var B_flame := TbFlora._new_buf()
	var heights := [0.68, 2.2, 4.8, 8.2, 11.2]
	var base_rads := [0.16, 0.28, 0.40, 0.52, 0.64]
	var H: float = heights[st_i]
	var rb: float = base_rads[st_i]

	var pts: Array[Vector3] = []
	var rads: Array[float] = []
	for k: int in 9:
		var t := float(k) / 8.0
		# Veteran boojums arch gracefully in the dense Bowl afternoon breeze
		var arch_x := (t * t * 2.15) if st_i == 4 else (t * t * 0.55 * float(st_i) * 0.25)
		var arch_y := t * H * (1.0 - (0.14 * t * t if st_i == 4 else 0.0)) - 0.20
		var r_k := maxf(0.045, rb * pow(1.0 - t * 0.88, 1.25))
		pts.append(Vector3(arch_x, arch_y, sin(t * 2.4) * 0.22 * float(st_i) * 0.25))
		rads.append(r_k)
	TbFlora._add_tube(B_trunk, pts, rads, 10, Color(0.84, 0.80, 0.70), Color(0.96, 0.92, 0.82), 6, 0.06)

	# Short horizontal fuzzy twiglet halo along the Boojum column + basal Ocotillo whip-canes
	var n_whorls := 3 + st_i * 2
	var rng := KRand.Stream.new(4101 + st_i * 73)
	for wi: int in n_whorls:
		var tw := lerpf(0.22, 0.94, float(wi) / float(maxi(1, n_whorls - 1)))
		var idx := mini(7, int(floor(tw * 8.0)))
		var p_w: Vector3 = pts[idx].lerp(pts[idx + 1], tw * 8.0 - float(idx))
		_add_crossed_foliage_sprig(B_leaf, p_w, Vector3.UP, 0.45 + 0.14 * float(st_i), 0.35 + 0.10 * float(st_i), FULL_CARD, Color(0.62, 0.72, 0.46), Color(0.78, 0.88, 0.60), rng)

	var n_canes := 2 + st_i * 2
	for ci: int in n_canes:
		var ang := (float(ci) / float(n_canes)) * TAU + 0.31
		var c_len := (0.75 + 0.52 * float(st_i)) * rng.range_f(0.82, 1.15)
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var cp: Array[Vector3] = [
			dir * (rb * 0.85) + Vector3(0.0, -0.15, 0.0),
			dir * (rb + c_len * 0.28) + Vector3(0.0, c_len * 0.46, 0.0),
			dir * (rb + c_len * 0.62) + Vector3(0.0, c_len * 0.88, 0.0),
		]
		var cr: Array[float] = [0.038, 0.026, 0.014]
		TbFlora._add_tube(B_trunk, cp, cr, 5, Color(0.62, 0.56, 0.48), Color(0.74, 0.68, 0.56))
		if st_i >= 1:
			TbFlora._add_crossed_card(B_flame, cp[2] - Vector3(0.0, 0.12, 0.0), 0.28 + 0.05 * float(st_i), 0.42 + 0.08 * float(st_i), ang, Color(0.86, 0.22, 0.12), Color(1.0, 0.48, 0.20), 0.18)

	TbFlora._buf_to_surface(am, B_trunk, mats["bark_boojum"])
	TbFlora._buf_to_surface(am, B_leaf, mats["card_succulent"])
	TbFlora._buf_to_surface(am, B_flame, mats["card_flametip"])
	return am


static func _build_welwitschia(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Ancient two-leaf strap dwarf gymnosperm (`Welwitschia`) with cork crater-cup & crimson cones.
	var am := ArrayMesh.new()
	var B_crown := TbFlora._new_buf()
	var B_strap := TbFlora._new_buf()
	var B_cone := TbFlora._new_buf()
	var crown_r := [0.10, 0.18, 0.28, 0.42, 0.62]
	var strap_l := [0.38, 0.78, 1.35, 1.95, 2.55]
	var cr: float = crown_r[st_i]
	var sl: float = strap_l[st_i]

	TbFlora._add_dome(B_crown, Vector3(0.0, -0.04, 0.0), cr, cr * 0.52, 5, 10, Color(0.46, 0.36, 0.28), Color(0.62, 0.50, 0.38), 7, 0.12)
	var splits := 1 + mini(3, st_i)
	for side: int in 2:
		var base_yaw := float(side) * PI
		for sp: int in splits:
			var sp_off := (float(sp) - float(splits - 1) * 0.5) * 0.34
			var yaw := base_yaw + sp_off
			_add_arch_frond(
				B_strap,
				Vector3(cos(yaw) * cr * 0.72, cr * 0.24, sin(yaw) * cr * 0.72),
				yaw,
				sl * (0.86 + 0.12 * float(sp % 2)),
				maxf(0.22, cr * (1.25 / float(splits)) * 1.45),
				0.22,
				0.18,
				FULL_CARD,
				Color(0.56, 0.66, 0.38),
				Color(0.76, 0.62, 0.38)
			)
	if st_i >= 2:
		var n_cones := st_i * 2
		for ci: int in n_cones:
			var a := (float(ci) / float(n_cones)) * TAU
			TbFlora._add_dome(B_cone, Vector3(cos(a) * cr * 0.65, cr * 0.32, sin(a) * cr * 0.65), 0.055 + 0.015 * float(st_i), 0.12 + 0.03 * float(st_i), 4, 6, Color(0.78, 0.26, 0.18), Color(0.96, 0.48, 0.24), 4, 0.08)

	TbFlora._buf_to_surface(am, B_crown, mats["bark_char_cork"])
	TbFlora._buf_to_surface(am, B_strap, mats["card_pandan"])
	TbFlora._buf_to_surface(am, B_cone, mats["cone_orange"])
	return am


static func _build_cottonwood_acacia(st_i: int, mats: Dictionary) -> ArrayMesh:
	var am := ArrayMesh.new()
	var B_wood := TbFlora._new_buf()
	var B_leaf := TbFlora._new_buf()
	var heights := [0.85, 2.6, 5.8, 10.6, 15.2]
	var rads0 := [0.06, 0.14, 0.26, 0.44, 0.68]
	var crown_r := [0.42, 1.15, 2.45, 4.4, 6.2]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]
	var cr: float = crown_r[st_i]

	var pts: Array[Vector3] = [
		Vector3(0.0, -0.25, 0.0),
		Vector3(0.06 * float(st_i), H * 0.28, -0.04 * float(st_i)),
		Vector3(-0.08 * float(st_i), H * 0.56, 0.06 * float(st_i)),
	]
	var rads: Array[float] = [rb * 1.25, rb * 0.92, rb * 0.64]
	TbFlora._add_tube(B_wood, pts, rads, 9, Color(0.76, 0.70, 0.60), Color(0.88, 0.84, 0.74), 5, 0.08)

	var n_limbs := 2 + st_i
	for li: int in n_limbs:
		var ang := (float(li) / float(n_limbs)) * TAU + 0.35
		var reach := cr * (0.58 + 0.14 * float(li % 2))
		var top_y := H * (0.76 + 0.20 * float((li + 1) % 2))
		var lp: Array[Vector3] = [
			pts[2],
			pts[2] + Vector3(cos(ang) * reach * 0.48, (top_y - H * 0.56) * 0.55, sin(ang) * reach * 0.48),
			Vector3(cos(ang) * reach, top_y, sin(ang) * reach),
		]
		var lr: Array[float] = [rb * 0.52, rb * 0.32, rb * 0.14]
		TbFlora._add_tube(B_wood, lp, lr, 7, Color(0.78, 0.72, 0.62), Color(0.90, 0.86, 0.76))
		_add_leaf_umbrella_tier(B_leaf, lp[2], cr * 0.52, cr * 0.48, maxf(0.45, H * 0.14), 5 + st_i, Color(0.68, 0.70, 0.30), Color(0.94, 0.88, 0.40), 5100 + st_i * 31 + li)

	_add_leaf_umbrella_tier(B_leaf, Vector3(0.0, H * 0.94, 0.0), cr * 0.68, cr * 0.64, maxf(0.55, H * 0.18), 6 + st_i * 2, Color(0.70, 0.72, 0.32), Color(0.96, 0.90, 0.44), 5199 + st_i)
	TbFlora._buf_to_surface(am, B_wood, mats["bark_poplar"])
	TbFlora._buf_to_surface(am, B_leaf, mats["card_poplar"])
	return am


static func _build_mantis_aerial_fig(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 1.83 atm Mantis Monsoon Pocket Strangler / Gallery Banyan Fig with curtain aerial pillar roots!
	var am := ArrayMesh.new()
	var B_wood := TbFlora._new_buf()
	var B_leaf := TbFlora._new_buf()
	var heights := [1.25, 4.2, 10.5, 19.5, 27.5]
	var rads0 := [0.12, 0.32, 0.68, 1.25, 1.95]
	var crown_r := [0.75, 2.2, 5.4, 9.8, 14.2]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]
	var cr: float = crown_r[st_i]

	var pts: Array[Vector3] = [
		Vector3(0.0, -0.35, 0.0),
		Vector3(0.10, H * 0.22, -0.06),
		Vector3(-0.12, H * 0.46, 0.10),
	]
	var rads: Array[float] = [rb * 1.48, rb * 1.05, rb * 0.78]
	TbFlora._add_tube(B_wood, pts, rads, 11, Color(0.68, 0.62, 0.54), Color(0.84, 0.78, 0.68), 7, 0.16)

	var n_boughs := 3 + st_i
	for bi: int in n_boughs:
		var ang := (float(bi) / float(n_boughs)) * TAU + 0.22
		var reach := cr * (0.64 + 0.16 * float(bi % 2))
		var b_y := H * (0.68 + 0.18 * float((bi + 1) % 2))
		var mid_p := Vector3(cos(ang) * reach * 0.56, H * 0.58, sin(ang) * reach * 0.56)
		var end_p := Vector3(cos(ang) * reach, b_y, sin(ang) * reach)
		TbFlora._add_tube(B_wood, [pts[2], mid_p, end_p], [rb * 0.62, rb * 0.42, rb * 0.20], 8, Color(0.70, 0.64, 0.56), Color(0.86, 0.80, 0.70), 5, 0.10)
		_add_leaf_umbrella_tier(B_leaf, end_p + Vector3(0.0, 0.4, 0.0), cr * 0.46, cr * 0.44, maxf(0.65, H * 0.13), 6 + st_i, Color(0.30, 0.50, 0.26), Color(0.56, 0.78, 0.42), 5300 + st_i * 41 + bi, 0.18)

		# Grounded vertical aerial pillar roots dropping from boughs down to y = -0.35 m!
		if st_i >= 2:
			var r_drop := mid_p if (bi % 2 == 0) else mid_p.lerp(end_p, 0.65)
			var rp: Array[Vector3] = [
				r_drop,
				Vector3(r_drop.x * 1.03, r_drop.y * 0.5, r_drop.z * 1.03),
				Vector3(r_drop.x * 1.05, -0.35, r_drop.z * 1.05),
			]
			var pr := maxf(0.06, rb * (0.14 if st_i == 2 else (0.18 if st_i == 3 else 0.24)))
			TbFlora._add_tube(B_wood, rp, [pr * 0.85, pr * 0.78, pr * 1.25], 6, Color(0.66, 0.58, 0.48), Color(0.76, 0.68, 0.58))

	_add_leaf_umbrella_tier(B_leaf, Vector3(0.0, H * 0.90, 0.0), cr * 0.66, cr * 0.64, maxf(0.8, H * 0.16), 8 + st_i * 2, Color(0.32, 0.54, 0.28), Color(0.60, 0.82, 0.44), 5399 + st_i, 0.16)
	TbFlora._buf_to_surface(am, B_wood, mats["bark_strangler"])
	TbFlora._buf_to_surface(am, B_leaf, mats["card_fig"])
	return am


static func _build_nebkha_tamarisk(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 3D wind-trapped conical Nebkha sand mound crowned by feathery pink-plumed Tamarisk sprays!
	var am := ArrayMesh.new()
	var B_sand := TbFlora._new_buf()
	var B_wood := TbFlora._new_buf()
	var B_plume := TbFlora._new_buf()
	var mound_r := [0.45, 0.85, 1.35, 1.95, 2.55]
	var mound_h := [0.22, 0.48, 0.88, 1.45, 2.05]
	var shrub_h := [0.55, 1.25, 2.25, 3.45, 4.65]
	var mr: float = mound_r[st_i]
	var mh: float = mound_h[st_i]
	var sh: float = shrub_h[st_i]

	TbFlora._add_dome(B_sand, Vector3(0.0, -0.18, 0.0), mr, mh + 0.18, 6, 12, Color(0.86, 0.74, 0.56), Color(0.96, 0.86, 0.68), 5, 0.08)
	var n_stems := 3 + st_i * 2
	var rng := KRand.Stream.new(5500 + st_i * 29)
	for si: int in n_stems:
		var ang := (float(si) / float(n_stems)) * TAU + rng.range_f(-0.2, 0.2)
		var out_r := mr * rng.range_f(0.32, 0.72)
		var top_y := mh + sh * rng.range_f(0.68, 1.02)
		var sp: Array[Vector3] = [
			Vector3(cos(ang) * mr * 0.18, mh * 0.55, sin(ang) * mr * 0.18),
			Vector3(cos(ang) * out_r * 0.65, mh + sh * 0.45, sin(ang) * out_r * 0.65),
			Vector3(cos(ang) * out_r, top_y, sin(ang) * out_r),
		]
		TbFlora._add_tube(B_wood, sp, [0.045 + 0.02 * float(st_i), 0.028 + 0.012 * float(st_i), 0.012], 5, Color(0.64, 0.54, 0.44), Color(0.78, 0.68, 0.58))
		_add_crossed_foliage_sprig(B_plume, sp[1], (sp[2] - sp[0]).normalized(), 0.55 + 0.24 * float(st_i), 0.62 + 0.28 * float(st_i), FULL_CARD, Color(0.56, 0.66, 0.52), Color(0.92, 0.74, 0.78), rng)
		_add_arch_frond(B_plume, sp[2] - Vector3(0.0, 0.15, 0.0), ang, 0.55 + 0.25 * float(st_i), 0.42 + 0.18 * float(st_i), 0.28, 0.14, FULL_CARD, Color(0.62, 0.70, 0.56), Color(0.96, 0.76, 0.80))

	TbFlora._buf_to_surface(am, B_sand, mats["nebkha_sand"])
	TbFlora._buf_to_surface(am, B_wood, mats["bark_saxaul"])
	TbFlora._buf_to_surface(am, B_plume, mats["card_tamarisk"])
	return am


static func _build_bowl_brinelamp(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Non-emissive crimson/amber translucent halophyte salt-bladder cluster (`bowl_brinelamp`).
	var am := ArrayMesh.new()
	var B_pod := TbFlora._new_buf()
	var B_frill := TbFlora._new_buf()
	var scale_s := [0.35, 0.62, 0.95, 1.32, 1.68]
	var s: float = scale_s[st_i]
	var n_pods := 1 + st_i * 2
	for pi: int in n_pods:
		var ang := (float(pi) / float(n_pods)) * TAU + 0.4
		var d := (0.0 if pi == 0 else (0.18 + 0.10 * float(pi % 2)) * s)
		var ph := (0.28 if pi == 0 else 0.20) * s
		var pr := (0.14 if pi == 0 else 0.10) * s
		var ctr := Vector3(cos(ang) * d, ph * 0.45 - 0.04, sin(ang) * d)
		TbFlora._add_dome(B_pod, ctr, pr, ph, 6, 10, Color(0.76, 0.30, 0.26), Color(0.98, 0.66, 0.42), 8, 0.16, true)
	TbFlora._add_crossed_card(B_frill, Vector3(0.0, -0.04, 0.0), 0.52 * s, 0.38 * s, 0.35, Color(0.78, 0.34, 0.30), Color(0.96, 0.64, 0.48), 0.12)
	TbFlora._buf_to_surface(am, B_pod, mats["brine_pod"])
	TbFlora._buf_to_surface(am, B_frill, mats["card_brinelamp"])
	return am


# ==============================================================================
# 2. E BADLANDS (`ebadlands`) 5-STAGE BUILDERS
# ==============================================================================

static func _build_twisted_juniper(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Gnarled Utah Juniper with red fibrous bark + sun-bleached silver deadwood strip!
	var am := ArrayMesh.new()
	var B_live := TbFlora._new_buf()
	var B_dead := TbFlora._new_buf()
	var B_pad := TbFlora._new_buf()
	var heights := [0.62, 1.85, 3.6, 5.8, 7.8]
	var rads0 := [0.06, 0.14, 0.26, 0.42, 0.62]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]

	var pts: Array[Vector3] = []
	var rads: Array[float] = []
	for k: int in 7:
		var t := float(k) / 6.0
		var twist_x := sin(t * 3.4) * (0.14 + 0.18 * float(st_i))
		var twist_z := cos(t * 2.8) * (0.10 + 0.14 * float(st_i))
		pts.append(Vector3(twist_x, t * H * 0.86 - 0.22, twist_z))
		rads.append(rb * lerpf(1.28, 0.32, t))
	TbFlora._add_tube(B_live, pts, rads, 8, Color(0.72, 0.56, 0.44), Color(0.84, 0.68, 0.56), 5, 0.15)

	if st_i >= 2:
		var dp: Array[Vector3] = [
			pts[1] + Vector3(rb * 0.45, 0.0, 0.0),
			pts[3] + Vector3(rb * 0.55, 0.25, 0.15),
			pts[6] + Vector3(0.45, H * 0.16, -0.22),
		]
		TbFlora._add_tube(B_dead, dp, [rb * 0.42, rb * 0.26, 0.04], 6, Color(0.84, 0.82, 0.78), Color(0.96, 0.94, 0.90), 4, 0.12)

	var n_pads := 2 + st_i * 2
	for pi: int in n_pads:
		var ang := (float(pi) / float(n_pads)) * TAU + 0.5
		var reach := (0.35 + 0.55 * float(st_i)) * (0.65 + 0.35 * float(pi % 2))
		var py := H * lerpf(0.46, 0.96, float(pi) / float(n_pads))
		var pad_p := Vector3(cos(ang) * reach, py, sin(ang) * reach)
		TbFlora._add_tube(B_live, [pts[mini(6, 2 + pi % 4)], pad_p], [rb * 0.34, rb * 0.10], 6, Color(0.72, 0.56, 0.44), Color(0.82, 0.66, 0.54))
		_add_leaf_umbrella_tier(B_pad, pad_p, 0.45 + 0.38 * float(st_i), 0.42 + 0.34 * float(st_i), 0.36 + 0.16 * float(st_i), 5 + st_i, Color(0.36, 0.48, 0.32), Color(0.58, 0.72, 0.48), 6100 + st_i * 19 + pi, 0.12)

	TbFlora._buf_to_surface(am, B_live, mats["bark_juniper"])
	TbFlora._buf_to_surface(am, B_dead, mats["bark_ghostwood"])
	TbFlora._buf_to_surface(am, B_pad, mats["card_juniper"])
	return am


static func _build_pinyon_pine(st_i: int, mats: Dictionary) -> ArrayMesh:
	var am := ArrayMesh.new()
	var B_wood := TbFlora._new_buf()
	var B_needle := TbFlora._new_buf()
	var heights := [0.58, 1.9, 4.1, 6.6, 8.8]
	var rads0 := [0.05, 0.12, 0.22, 0.35, 0.48]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]

	TbFlora._add_tube(B_wood, [Vector3(0.0, -0.22, 0.0), Vector3(0.05, H * 0.45, -0.03), Vector3(-0.04, H * 0.88, 0.04)], [rb * 1.2, rb * 0.8, rb * 0.25], 8, Color(0.68, 0.58, 0.48), Color(0.82, 0.70, 0.58), 5, 0.08)
	var tiers := 2 + st_i
	for ti: int in tiers:
		var tf_h := lerpf(0.34, 0.96, float(ti) / float(maxi(1, tiers - 1)))
		var cr := (0.38 + 0.58 * float(st_i)) * sin(clampf(tf_h * 0.85 + 0.12, 0.15, 0.95) * PI)
		_add_leaf_umbrella_tier(B_needle, Vector3(0.0, H * tf_h, 0.0), cr, cr * 0.94, 0.42 + 0.18 * float(st_i), 5 + st_i, Color(0.34, 0.48, 0.28), Color(0.56, 0.72, 0.44), 6200 + st_i * 23 + ti, 0.14)

	TbFlora._buf_to_surface(am, B_wood, mats["bark_pinyon"])
	TbFlora._buf_to_surface(am, B_needle, mats["card_pine"])
	return am


static func _build_cholla_yucca(st_i: int, mats: Dictionary) -> ArrayMesh:
	var am := ArrayMesh.new()
	var B_stem := TbFlora._new_buf()
	var B_rosette := TbFlora._new_buf()
	var B_spike := TbFlora._new_buf()
	var scale_s := [0.38, 0.72, 1.15, 1.62, 2.15]
	var s: float = scale_s[st_i]

	# Basal narrowleaf Yucca sword-rosette + tall cream bell-flower mast!
	var n_blades := 6 + st_i * 2
	for bi: int in n_blades:
		var yaw := (float(bi) / float(n_blades)) * TAU
		_add_arch_frond(B_rosette, Vector3(0.0, 0.06 * s, 0.0), yaw, 0.52 * s, 0.18 * s, 0.18, 0.34, FULL_CARD, Color(0.46, 0.60, 0.36), Color(0.68, 0.80, 0.50))
	if st_i >= 2:
		var mast_h := (1.15 + 0.42 * float(st_i)) * s * 0.72
		TbFlora._add_tube(B_stem, [Vector3(0.0, 0.05, 0.0), Vector3(0.02, mast_h, 0.0)], [0.045, 0.018], 5, Color(0.66, 0.68, 0.48), Color(0.84, 0.86, 0.66))
		TbFlora._add_crossed_card(B_spike, Vector3(0.02, mast_h * 0.48, 0.0), 0.38 * s * 0.65, mast_h * 0.62, 0.4, Color(0.90, 0.86, 0.70), Color(1.0, 0.98, 0.90), 0.05)

	# Companion jointed Staghorn Cholla cylinder-arms
	var ch_x := 0.38 * s
	TbFlora._add_tube(B_stem, [Vector3(ch_x, -0.10, 0.12), Vector3(ch_x + 0.06, 0.68 * s, 0.10)], [0.07 * s, 0.05 * s], 7, Color(0.56, 0.68, 0.42), Color(0.74, 0.86, 0.54), 7, 0.16)
	for ai: int in mini(4, st_i + 1):
		var a := float(ai) * 1.65 + 0.5
		var p0 := Vector3(ch_x + 0.03, (0.28 + 0.11 * float(ai)) * s, 0.11)
		var p1 := p0 + Vector3(cos(a) * 0.32 * s, 0.30 * s, sin(a) * 0.32 * s)
		TbFlora._add_tube(B_stem, [p0, p1], [0.048 * s, 0.038 * s], 6, Color(0.60, 0.72, 0.44), Color(0.78, 0.88, 0.56), 6, 0.15)

	TbFlora._buf_to_surface(am, B_stem, mats["bark_cacti"])
	TbFlora._buf_to_surface(am, B_rosette, mats["card_succulent"])
	TbFlora._buf_to_surface(am, B_spike, mats["card_yucca_spike"])
	return am


static func _build_sage_rabbitbrush(st_i: int, mats: Dictionary) -> ArrayMesh:
	var am := ArrayMesh.new()
	var B_sage := TbFlora._new_buf()
	var B_gold := TbFlora._new_buf()
	var rads := [0.24, 0.46, 0.74, 1.08, 1.42]
	var hs := [0.22, 0.44, 0.72, 1.05, 1.38]
	var r: float = rads[st_i]
	var h: float = hs[st_i]
	_add_leaf_umbrella_tier(B_sage, Vector3(0.0, h * 0.48, 0.0), r, r * 0.92, h * 0.85, 5 + st_i, Color(0.56, 0.64, 0.56), Color(0.78, 0.86, 0.76), 6400 + st_i, 0.16)
	if st_i >= 2:
		_add_leaf_umbrella_tier(B_gold, Vector3(r * 0.32, h * 0.62, -r * 0.18), r * 0.55, r * 0.52, h * 0.62, 4 + st_i, Color(0.68, 0.64, 0.24), Color(0.98, 0.88, 0.28), 6450 + st_i, 0.12)
	TbFlora._buf_to_surface(am, B_sage, mats["card_sage"])
	TbFlora._buf_to_surface(am, B_gold, mats["card_rabbitbrush"])
	return am


static func _build_canyon_maple_cottonwood(st_i: int, mats: Dictionary) -> ArrayMesh:
	var am := ArrayMesh.new()
	var B_wood := TbFlora._new_buf()
	var B_leaf := TbFlora._new_buf()
	var heights := [0.95, 2.8, 6.2, 11.2, 15.8]
	var rads0 := [0.05, 0.13, 0.24, 0.38, 0.56]
	var crown_r := [0.45, 1.2, 2.5, 4.3, 5.9]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]
	var cr: float = crown_r[st_i]

	var n_stems := 1 if st_i == 0 else (2 if st_i <= 2 else 3)
	for si: int in n_stems:
		var ang := (float(si) / float(n_stems)) * TAU + 0.4
		var lean := (0.12 + 0.22 * float(si)) * (float(st_i) * 0.35)
		var top_p := Vector3(cos(ang) * lean * 1.8, H * (0.86 + 0.08 * float(si % 2)), sin(ang) * lean * 1.8)
		TbFlora._add_tube(B_wood, [Vector3(0.0, -0.24, 0.0), top_p * 0.48 + Vector3(0.0, H * 0.12, 0.0), top_p], [rb, rb * 0.66, rb * 0.22], 8, Color(0.66, 0.58, 0.50), Color(0.80, 0.72, 0.64), 4, 0.06)
		_add_leaf_umbrella_tier(B_leaf, top_p, cr * 0.68, cr * 0.64, maxf(0.55, H * 0.20), 6 + st_i * 2, Color(0.78, 0.32, 0.18), Color(0.98, 0.68, 0.26), 6500 + st_i * 17 + si, 0.18)

	TbFlora._buf_to_surface(am, B_wood, mats["bark_poplar"])
	TbFlora._buf_to_surface(am, B_leaf, mats["card_maple"])
	return am


static func _build_maidenhair_hanging_garden(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Seep-line cliff bolster cascading emerald Maidenhair fern fronds downward (`canyons` & `slot-escarpment`).
	var am := ArrayMesh.new()
	var B_moss := TbFlora._new_buf()
	var B_fern := TbFlora._new_buf()
	var widths := [0.48, 0.95, 1.65, 2.55, 3.60]
	var drops := [0.42, 0.88, 1.60, 2.50, 3.45]
	var w: float = widths[st_i]
	var dr: float = drops[st_i]

	TbFlora._add_dome(B_moss, Vector3(0.0, 0.05, 0.0), w * 0.48, 0.22 + 0.06 * float(st_i), 5, 10, Color(0.26, 0.44, 0.24), Color(0.42, 0.64, 0.36), 6, 0.12)
	var n_fronds := 5 + st_i * 4
	for fi: int in n_fronds:
		var fx := lerpf(-w * 0.46, w * 0.46, float(fi) / float(maxi(1, n_fronds - 1)))
		var yaw := PI * 0.5 + sin(float(fi) * 1.7) * 0.55
		_add_arch_frond(
			B_fern,
			Vector3(fx, 0.10 + 0.08 * sin(float(fi) * 2.3), 0.06),
			yaw,
			dr * (0.68 + 0.32 * absf(cos(float(fi) * 1.3))),
			0.36 + 0.12 * float(st_i),
			0.68,
			0.08,
			FULL_CARD,
			Color(0.28, 0.56, 0.28),
			Color(0.54, 0.84, 0.46)
		)
	TbFlora._buf_to_surface(am, B_moss, mats["seep_moss"])
	TbFlora._buf_to_surface(am, B_fern, mats["card_maidenhair"])
	return am


static func _build_ponderosa_aspen(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Orange-plated Montane Ponderosa Pine (even variants / mature spire) + golden Quaking Aspen companion!
	var am := ArrayMesh.new()
	var B_pine_bark := TbFlora._new_buf()
	var B_pine_needle := TbFlora._new_buf()
	var B_aspen_bark := TbFlora._new_buf()
	var B_aspen_leaf := TbFlora._new_buf()
	var heights := [1.15, 3.8, 8.8, 16.5, 23.8]
	var rads0 := [0.06, 0.16, 0.32, 0.54, 0.78]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]

	# Straight puzzle-bark Ponderosa column
	TbFlora._add_tube(B_pine_bark, [Vector3(0.0, -0.28, 0.0), Vector3(0.04, H * 0.5, 0.0), Vector3(0.0, H * 0.96, 0.0)], [rb * 1.25, rb * 0.82, rb * 0.18], 10, Color(0.82, 0.56, 0.34), Color(0.94, 0.68, 0.44), 6, 0.08)
	var n_tiers := 3 + st_i * 2
	for ti: int in n_tiers:
		var th := lerpf(0.32, 0.97, float(ti) / float(maxi(1, n_tiers - 1)))
		var cr := (0.45 + 0.72 * float(st_i)) * (1.12 - 0.68 * th)
		_add_leaf_umbrella_tier(B_pine_needle, Vector3(0.0, H * th, 0.0), cr, cr * 0.95, 0.48 + 0.22 * float(st_i), 5 + st_i, Color(0.32, 0.48, 0.26), Color(0.54, 0.72, 0.40), 6700 + st_i * 29 + ti, 0.15)

	# Slender white-bark Quaking Aspen offset sprout in root-clone sympathy on juvenile..veteran
	if st_i >= 1:
		var ah := H * 0.64
		var ax := rb * 2.2 + 0.65
		TbFlora._add_tube(B_aspen_bark, [Vector3(ax, -0.22, 0.35), Vector3(ax + 0.18, ah * 0.55, 0.42), Vector3(ax + 0.28, ah * 0.92, 0.46)], [rb * 0.42, rb * 0.28, rb * 0.10], 7, Color(0.88, 0.86, 0.82), Color(0.98, 0.96, 0.92))
		_add_leaf_umbrella_tier(B_aspen_leaf, Vector3(ax + 0.26, ah * 0.82, 0.45), 0.42 + 0.48 * float(st_i), 0.40 + 0.45 * float(st_i), maxf(0.5, ah * 0.28), 5 + st_i, Color(0.86, 0.68, 0.18), Color(1.0, 0.90, 0.34), 6790 + st_i, 0.16)

	TbFlora._buf_to_surface(am, B_pine_bark, mats["bark_ponderosa"])
	TbFlora._buf_to_surface(am, B_pine_needle, mats["card_ponderosa"])
	TbFlora._buf_to_surface(am, B_aspen_bark, mats["bark_aspen"])
	TbFlora._buf_to_surface(am, B_aspen_leaf, mats["card_aspen"])
	return am


static func _build_fireweed_lupine(st_i: int, mats: Dictionary) -> ArrayMesh:
	var am := ArrayMesh.new()
	var B := TbFlora._new_buf()
	var hs := [0.30, 0.58, 0.92, 1.32, 1.68]
	var h: float = hs[st_i]
	var n_spikes := 2 + st_i * 2
	for si: int in n_spikes:
		var a := (float(si) / float(n_spikes)) * TAU + 0.3
		var d := (0.0 if si == 0 else (0.12 + 0.08 * float(st_i)) * (0.6 + 0.4 * float(si % 2)))
		TbFlora._add_crossed_card(B, Vector3(cos(a) * d, -0.04, sin(a) * d), 0.32 + 0.08 * float(st_i), h * (0.78 + 0.22 * float((si + 1) % 2)), a, Color(0.46, 0.56, 0.34), Color(0.96, 0.38, 0.72), 0.08)
	TbFlora._buf_to_surface(am, B, mats["card_fireweed"])
	return am


static func _build_bristlecone_krummholz(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5,000-yr Great Basin Bristlecone Pine: twisted amber strip-bark + sculpted silver deadwood spires
	## + dense foxtail bottle-brush needle tufts!
	var am := ArrayMesh.new()
	var B_amber := TbFlora._new_buf()
	var B_silver := TbFlora._new_buf()
	var B_tuft := TbFlora._new_buf()
	var heights := [0.48, 1.45, 3.1, 5.2, 7.2]
	var rads0 := [0.06, 0.16, 0.32, 0.54, 0.82]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]

	# Living twisted amber strip-bark lifeline winding around wind-sculpted deadwood
	var pts_live: Array[Vector3] = []
	var rads_live: Array[float] = []
	var pts_dead: Array[Vector3] = []
	var rads_dead: Array[float] = []
	for k: int in 8:
		var t := float(k) / 7.0
		var wind_lean := t * t * (0.35 + 0.48 * float(st_i))
		var hel_x := wind_lean + sin(t * 4.2) * (0.12 + 0.16 * float(st_i))
		var hel_z := cos(t * 3.8) * (0.10 + 0.14 * float(st_i))
		pts_live.append(Vector3(hel_x, t * H * 0.84 - 0.22, hel_z))
		rads_live.append(rb * lerpf(0.95, 0.22, t))
		pts_dead.append(Vector3(hel_x + rb * 0.42 * cos(t * 3.0), t * H * 1.02 - 0.22, hel_z - rb * 0.38 * sin(t * 3.0)))
		rads_dead.append(rb * lerpf(1.15, 0.06, t))
	TbFlora._add_tube(B_amber, pts_live, rads_live, 8, Color(0.80, 0.52, 0.26), Color(0.94, 0.66, 0.36), 5, 0.18)
	if st_i >= 1:
		TbFlora._add_tube(B_silver, pts_dead, rads_dead, 8, Color(0.84, 0.78, 0.68), Color(0.96, 0.92, 0.84), 6, 0.20)

	# Wind-flagged bottle-brush needle boughs on the leeward (+X) side
	var n_tufts := 2 + st_i * 2
	for ti: int in n_tufts:
		var tf := lerpf(0.36, 0.94, float(ti) / float(maxi(1, n_tufts - 1)))
		var idx := mini(6, int(floor(tf * 7.0)))
		var base_p: Vector3 = pts_live[idx]
		var flag_dir := Vector3(0.75, 0.35, sin(float(ti) * 2.1) * 0.45).normalized()
		var end_p := base_p + flag_dir * (0.35 + 0.38 * float(st_i))
		TbFlora._add_tube(B_amber, [base_p, end_p], [rb * 0.28, rb * 0.10], 6, Color(0.82, 0.54, 0.28), Color(0.92, 0.64, 0.36))
		_add_leaf_umbrella_tier(B_tuft, end_p, 0.36 + 0.28 * float(st_i), 0.32 + 0.24 * float(st_i), 0.34 + 0.16 * float(st_i), 5 + st_i, Color(0.28, 0.42, 0.26), Color(0.48, 0.64, 0.40), 6900 + st_i * 19 + ti, 0.10)

	TbFlora._buf_to_surface(am, B_amber, mats["bark_bristlecone"])
	TbFlora._buf_to_surface(am, B_silver, mats["bark_ghostwood"])
	TbFlora._buf_to_surface(am, B_tuft, mats["card_krummholz"])
	return am


static func _build_alpine_cushion(st_i: int, mats: Dictionary) -> ArrayMesh:
	var am := ArrayMesh.new()
	var B_dome := TbFlora._new_buf()
	var B_bloom := TbFlora._new_buf()
	var rads := [0.18, 0.32, 0.52, 0.76, 1.05]
	var r: float = rads[st_i]
	TbFlora._add_dome(B_dome, Vector3(0.0, -0.04, 0.0), r, r * 0.42, 5, 10, Color(0.38, 0.50, 0.28), Color(0.56, 0.70, 0.40), 7, 0.10)
	if st_i >= 1:
		TbFlora._add_crossed_card(B_bloom, Vector3(0.0, r * 0.22, 0.0), r * 1.35, r * 0.42, 0.5, Color(0.76, 0.52, 0.64), Color(1.0, 0.78, 0.88), 0.06)
	TbFlora._buf_to_surface(am, B_dome, mats["alpine_cushion_dome"])
	TbFlora._buf_to_surface(am, B_bloom, mats["card_campion"])
	return am


# ==============================================================================
# 3. EAST ABYSS (`eastabyss` — 2.0 atm DENSE AIR) 5-STAGE XENO & SAVANNA BUILDERS
# ==============================================================================

static func _add_dichotomous_fork(
	B_bark: Dictionary,
	B_leaf: Dictionary,
	B_cone: Dictionary,
	p0: Vector3,
	dir: Vector3,
	len_m: float,
	r0: float,
	depth: int,
	yaw_base: float,
	seed_i: int
) -> void:
	var p1 := p0 + dir * len_m
	var r1 := r0 * 0.66
	TbFlora._add_tube(B_bark, [p0, p0.lerp(p1, 0.5), p1], [r0, (r0 + r1) * 0.5, r1], 8, Color(0.66, 0.78, 0.70), Color(0.80, 0.92, 0.82), 6, 0.06)
	# Spiraled lycopsid microphyll needle sleeve clothing young dichotomous branchlets
	if depth <= 1:
		var rng_sl := KRand.Stream.new(seed_i * 17 + 11)
		for si: int in 2:
			var sp_p := p0.lerp(p1, 0.38 + 0.42 * float(si))
			_add_crossed_foliage_sprig(B_leaf, sp_p, dir, maxf(0.55, r0 * 3.2), maxf(0.55, len_m * 0.38), FULL_CARD, Color(0.26, 0.50, 0.34), Color(0.48, 0.78, 0.52), rng_sl)
	if depth <= 0:
		_add_leaf_umbrella_tier(B_leaf, p1, maxf(1.1, len_m * 0.76), maxf(1.1, len_m * 0.72), maxf(0.85, len_m * 0.44), 8, Color(0.28, 0.52, 0.36), Color(0.52, 0.82, 0.58), seed_i, 0.24)
		# Slender pendulous terminal Lepidostrobus cone hanging naturally beneath the leafy crown tuft
		var cone_r := maxf(0.06, r1 * 0.55)
		var cone_len := maxf(0.32, r1 * 2.6)
		TbFlora._add_tube(B_cone, [p1, p1 - Vector3(0.0, cone_len * 0.5, 0.0), p1 - Vector3(0.0, cone_len, 0.0)], [cone_r * 0.55, cone_r, cone_r * 0.25], 7, Color(0.68, 0.42, 0.20), Color(0.88, 0.60, 0.28), 6, 0.10, true)
		return
	for side: int in 2:
		var sgn := -1.0 if side == 0 else 1.0
		var yaw := yaw_base + sgn * 0.64
		var sub_dir := (dir * 0.74 + Vector3(cos(yaw) * 0.52, 0.30, sin(yaw) * 0.52)).normalized()
		_add_dichotomous_fork(B_bark, B_leaf, B_cone, p1, sub_dir, len_m * 0.72, r1, depth - 1, yaw + 0.85, seed_i * 7 + side + 3)


static func _build_skyscale_lepidodendron(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Iconic East Abyss 1.96 atm Skyscale Lepidodendron (*Lepidodendron*):
	## Stages 0-1: unbranched diamond-scarred clubmoss pole wrapped in needle leaves;
	## Stages 2-4: towering diamond-scale column (up to 64 m, scaled up to 95-100 m in chasm)
	## crowning in 3 levels of lush dichotomous Y-forking lycopsid branchlets & pendulous strobili!
	var am := ArrayMesh.new()
	var B_bark := TbFlora._new_buf()
	var B_leaf := TbFlora._new_buf()
	var B_cone := TbFlora._new_buf()
	var heights := [1.65, 6.4, 17.5, 36.0, 56.0]
	var rads0 := [0.16, 0.38, 0.78, 1.45, 2.25]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]

	var bole_h := H * (0.94 if st_i <= 1 else 0.68)
	var pts: Array[Vector3] = []
	var rads: Array[float] = []
	for k: int in 8:
		var t := float(k) / 7.0
		var flare := 1.0 + 0.58 * pow(1.0 - minf(1.0, t * 4.5), 2.0)
		pts.append(Vector3(sin(t * 2.0) * 0.18 * float(st_i), t * bole_h - 0.35, cos(t * 1.7) * 0.14 * float(st_i)))
		rads.append(rb * flare * lerpf(1.0, 0.56, t))
	TbFlora._add_tube(B_bark, pts, rads, 12, Color(0.62, 0.74, 0.66), Color(0.84, 0.96, 0.88), 8, 0.08)

	if st_i <= 1:
		# Juvenile clubmoss pole cloaked in whorled needle-leaves along its upper 70%
		var n_wh := 4 + st_i * 4
		for wi: int in n_wh:
			var wy := bole_h * lerpf(0.25, 0.98, float(wi) / float(n_wh - 1))
			_add_leaf_umbrella_tier(B_leaf, Vector3(0.0, wy, 0.0), rb * 2.8 * (1.15 - wy / bole_h * 0.55), rb * 2.8 * (1.15 - wy / bole_h * 0.55), 0.45 + 0.25 * float(st_i), 5, Color(0.30, 0.56, 0.38), Color(0.54, 0.84, 0.58), 7100 + wi, 0.16)
	else:
		var top_p: Vector3 = pts[7]
		var depth := mini(3, st_i)
		for side: int in 2:
			var yaw0 := float(side) * PI + 0.35
			var d0 := Vector3(cos(yaw0) * 0.44, 0.89, sin(yaw0) * 0.44).normalized()
			_add_dichotomous_fork(B_bark, B_leaf, B_cone, top_p, d0, H * 0.18, rb * 0.54, depth - 1, yaw0 + 0.78, 7200 + st_i * 13 + side)

	TbFlora._buf_to_surface(am, B_bark, mats["bark_lepido"])
	TbFlora._buf_to_surface(am, B_leaf, mats["card_clubmoss"])
	TbFlora._buf_to_surface(am, B_cone, mats["scalefruit"])
	return am


static func _build_sigillaria_sealtree(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Fluted Carboniferous Seal-Tree (`Sigillaria`): straight ribbed pillar, shaggy dry-leaf skirt,
	## and unbranched or twin-forked 1 m grass-like apical leaf brushes!
	var am := ArrayMesh.new()
	var B_trunk := TbFlora._new_buf()
	var B_skirt := TbFlora._new_buf()
	var B_tuft := TbFlora._new_buf()
	var heights := [1.4, 5.2, 12.8, 23.5, 33.0]
	var rads0 := [0.14, 0.30, 0.56, 0.92, 1.28]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]

	var top_fork := H * (0.96 if st_i <= 2 else 0.80)
	TbFlora._add_tube(B_trunk, [Vector3(0.0, -0.30, 0.0), Vector3(0.0, top_fork * 0.5, 0.0), Vector3(0.0, top_fork, 0.0)], [rb * 1.32, rb * 0.88, rb * 0.62], 12, Color(0.64, 0.70, 0.60), Color(0.82, 0.88, 0.76), 12, 0.11)

	# Shaggy dead-leaf retention skirt below the live crown
	if st_i >= 1:
		TbFlora._add_tube(B_skirt, [Vector3(0.0, top_fork * 0.62, 0.0), Vector3(0.0, top_fork * 0.88, 0.0)], [rb * 1.55, rb * 0.82], 10, Color(0.66, 0.54, 0.36), Color(0.82, 0.70, 0.48), 9, 0.18)

	var tips: Array[Vector3] = []
	if st_i <= 2:
		tips.append(Vector3(0.0, top_fork, 0.0))
	else:
		for s: int in 2:
			var a := float(s) * PI + 0.5
			var tp := Vector3(cos(a) * (1.2 + 0.8 * float(st_i - 3)), H, sin(a) * (1.2 + 0.8 * float(st_i - 3)))
			TbFlora._add_tube(B_trunk, [Vector3(0.0, top_fork, 0.0), tp], [rb * 0.54, rb * 0.34], 9, Color(0.70, 0.76, 0.66), Color(0.84, 0.90, 0.80), 9, 0.09)
			tips.append(tp)

	for tp2: Vector3 in tips:
		_add_leaf_umbrella_tier(B_tuft, tp2, 0.85 + 0.75 * float(st_i), 0.85 + 0.75 * float(st_i), 1.1 + 0.55 * float(st_i), 8 + st_i * 2, Color(0.32, 0.56, 0.34), Color(0.58, 0.86, 0.48), 7300 + st_i, 0.28)

	TbFlora._buf_to_surface(am, B_trunk, mats["bark_pillar"])
	TbFlora._buf_to_surface(am, B_skirt, mats["bark_skirt"])
	TbFlora._buf_to_surface(am, B_tuft, mats["card_pandan"])
	return am


static func _build_strap_cordaite(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Mangrove-stilted Coal-Swamp Strap Cordaite (`Cordaites`): arching stilt roots + strap-leaf rosettes.
	var am := ArrayMesh.new()
	var B_wood := TbFlora._new_buf()
	var B_leaf := TbFlora._new_buf()
	var heights := [1.2, 4.0, 9.6, 17.8, 25.0]
	var rads0 := [0.10, 0.22, 0.42, 0.68, 0.96]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]

	var stilt_y := H * 0.22
	TbFlora._add_tube(B_wood, [Vector3(0.0, -0.35, 0.0), Vector3(0.0, stilt_y, 0.0), Vector3(0.08, H * 0.76, -0.06)], [rb * 0.75, rb, rb * 0.42], 9, Color(0.62, 0.54, 0.46), Color(0.78, 0.70, 0.60), 6, 0.08)

	# Arching mangrove stilt prop-roots gripping saturated peat
	var n_props := 3 + st_i * 2
	for pi: int in n_props:
		var ang := (float(pi) / float(n_props)) * TAU + 0.25
		var span := rb * 1.4 + 0.45 + 0.55 * float(st_i)
		var pp: Array[Vector3] = [
			Vector3(cos(ang) * rb * 0.7, stilt_y * (0.65 + 0.30 * float(pi % 2)), sin(ang) * rb * 0.7),
			Vector3(cos(ang) * span * 0.72, stilt_y * 0.48, sin(ang) * span * 0.72),
			Vector3(cos(ang) * span, -0.35, sin(ang) * span),
		]
		TbFlora._add_tube(B_wood, pp, [rb * 0.34, rb * 0.26, rb * 0.30], 6, Color(0.58, 0.50, 0.42), Color(0.72, 0.64, 0.54))

	var n_limbs := 2 + st_i
	for li: int in n_limbs:
		var a := (float(li) / float(n_limbs)) * TAU + 0.6
		var reach := 0.55 + 1.05 * float(st_i)
		var end_p := Vector3(cos(a) * reach, H * (0.78 + 0.18 * float(li % 2)), sin(a) * reach)
		TbFlora._add_tube(B_wood, [Vector3(0.06, H * 0.64, -0.04), end_p], [rb * 0.36, rb * 0.14], 7, Color(0.68, 0.60, 0.52), Color(0.82, 0.74, 0.64))
		_add_leaf_umbrella_tier(B_leaf, end_p, 0.8 + 0.85 * float(st_i), 0.8 + 0.85 * float(st_i), 0.65 + 0.35 * float(st_i), 7 + st_i, Color(0.32, 0.54, 0.32), Color(0.58, 0.80, 0.44), 7400 + st_i * 17 + li, 0.24)

	TbFlora._buf_to_surface(am, B_wood, mats["bark_mangrove"])
	TbFlora._buf_to_surface(am, B_leaf, mats["card_pandan"])
	return am


static func _build_calamites_horsetail(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Jointed Silica-Ribbed Giant Horsetail (`Calamites`) with nodal needle-whorl collars!
	var am := ArrayMesh.new()
	var B_culm := TbFlora._new_buf()
	var B_whorl := TbFlora._new_buf()
	var heights := [0.95, 3.1, 6.6, 10.8, 14.5]
	var rads0 := [0.06, 0.14, 0.24, 0.36, 0.48]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]

	var n_culms := 1 + mini(2, st_i / 2)
	for ci: int in n_culms:
		var ox := (0.0 if ci == 0 else cos(float(ci) * 2.2) * (rb * 2.4 + 0.35))
		var oz := (0.0 if ci == 0 else sin(float(ci) * 2.2) * (rb * 2.4 + 0.35))
		var ch := H * (1.0 if ci == 0 else 0.74)
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		var nodes := 5 + st_i
		for ni: int in range(nodes + 1):
			var t := float(ni) / float(nodes)
			pts.append(Vector3(ox, t * ch - 0.22, oz))
			rads.append(rb * lerpf(1.12, 0.16, pow(t, 1.35)))
		TbFlora._add_tube(B_culm, pts, rads, 10, Color(0.56, 0.72, 0.50), Color(0.78, 0.94, 0.68), 10, 0.10)
		for wi: int in range(1, nodes):
			var wt := float(wi) / float(nodes)
			var wr := (0.35 + 0.48 * float(st_i)) * sin(clampf(wt * 0.92 + 0.08, 0.12, 0.96) * PI)
			_add_leaf_umbrella_tier(B_whorl, Vector3(ox, wt * ch, oz), wr, wr, 0.24 + 0.10 * float(st_i), 6, Color(0.36, 0.60, 0.36), Color(0.62, 0.88, 0.54), 7500 + ci * 31 + wi, 0.10)

	TbFlora._buf_to_surface(am, B_culm, mats["bark_calamites"])
	TbFlora._buf_to_surface(am, B_whorl, mats["card_needle_whorl"])
	return am


static func _build_calamophyton_palm(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Digitate multi-forking Devonian Cladoxylopsid Sabkha Water-Palm (`Calamophyton`).
	var am := ArrayMesh.new()
	var B_stem := TbFlora._new_buf()
	var B_frond := TbFlora._new_buf()
	var heights := [0.85, 2.5, 5.2, 8.6, 11.6]
	var rads0 := [0.10, 0.20, 0.34, 0.48, 0.64]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]

	var bole_h := H * 0.56
	TbFlora._add_tube(B_stem, [Vector3(0.0, -0.25, 0.0), Vector3(0.04, bole_h * 0.5, 0.0), Vector3(0.0, bole_h, 0.0)], [rb * 1.45, rb * 0.92, rb * 0.72], 10, Color(0.66, 0.58, 0.48), Color(0.82, 0.74, 0.62), 7, 0.09)
	var digits := 3 + st_i * 2
	for di: int in digits:
		var ang := (float(di) / float(digits)) * TAU + 0.2
		var spread := (0.45 + 0.52 * float(st_i)) * (0.72 + 0.28 * float(di % 2))
		var tip := Vector3(cos(ang) * spread, H * (0.86 + 0.14 * float((di + 1) % 2)), sin(ang) * spread)
		TbFlora._add_tube(B_stem, [Vector3(0.0, bole_h, 0.0), Vector3(cos(ang) * spread * 0.55, (bole_h + tip.y) * 0.5, sin(ang) * spread * 0.55), tip], [rb * 0.36, rb * 0.22, rb * 0.10], 6, Color(0.70, 0.62, 0.50), Color(0.84, 0.76, 0.64))
		_add_leaf_umbrella_tier(B_frond, tip, 0.48 + 0.38 * float(st_i), 0.48 + 0.38 * float(st_i), 0.55 + 0.22 * float(st_i), 5, Color(0.42, 0.58, 0.32), Color(0.68, 0.84, 0.48), 7600 + st_i * 19 + di, 0.30)

	TbFlora._buf_to_surface(am, B_stem, mats["bark_palm_spined"])
	TbFlora._buf_to_surface(am, B_frond, mats["card_sabkha_palm"])
	return am


static func _build_stub_pleuromeia(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Hanging Scarp-Bench `BSh` Unbranched Scaly Pole-Lycopsid (`Pleuromeia` `stub`) w/ burnt-orange cone!
	var am := ArrayMesh.new()
	var B_pole := TbFlora._new_buf()
	var B_cone := TbFlora._new_buf()
	var B_grass := TbFlora._new_buf()
	var heights := [0.46, 1.05, 1.85, 2.85, 3.85]
	var rads0 := [0.08, 0.13, 0.19, 0.25, 0.32]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]

	# 4-lobed corm base tapering into unbranched scaly pole
	TbFlora._add_dome(B_pole, Vector3(0.0, -0.05, 0.0), rb * 1.65, rb * 0.85, 5, 8, Color(0.56, 0.48, 0.38), Color(0.70, 0.62, 0.50), 4, 0.22)
	TbFlora._add_tube(B_pole, [Vector3(0.0, -0.15, 0.0), Vector3(0.02 * float(st_i), H * 0.5, 0.0), Vector3(0.0, H * 0.86, 0.0)], [rb * 1.15, rb * 0.88, rb * 0.68], 9, Color(0.66, 0.58, 0.46), Color(0.84, 0.76, 0.62), 6, 0.08)
	# Vivid burnt-orange apical sporophyll strobilus cone + grass-blade collar below cone
	TbFlora._add_dome(B_cone, Vector3(0.0, H * 0.86, 0.0), rb * 0.92, H * 0.16 + 0.12, 6, 9, Color(0.84, 0.38, 0.12), Color(1.0, 0.64, 0.22), 8, 0.12, true)
	_add_leaf_umbrella_tier(B_grass, Vector3(0.0, H * 0.78, 0.0), 0.34 + 0.24 * float(st_i), 0.34 + 0.24 * float(st_i), 0.30 + 0.12 * float(st_i), 6, Color(0.42, 0.58, 0.32), Color(0.68, 0.82, 0.46), 7700 + st_i, 0.26)

	TbFlora._buf_to_surface(am, B_pole, mats["bark_stub_scale"])
	TbFlora._buf_to_surface(am, B_cone, mats["cone_orange"])
	TbFlora._buf_to_surface(am, B_grass, mats["card_pandan"])
	return am


static func _build_purple_vain(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Canonically Royal-Purple (`0x7648b0`) Post-Fire Xeno-Fern (`vain`) + Scarlet `emberlily` accents!
	var am := ArrayMesh.new()
	var B_vain := TbFlora._new_buf()
	var B_ember := TbFlora._new_buf()
	var scale_s := [0.35, 0.68, 1.12, 1.62, 2.15]
	var s: float = scale_s[st_i]
	var n_fans := 5 + st_i * 2
	for fi: int in n_fans:
		var yaw := (float(fi) / float(n_fans)) * TAU + 0.25
		_add_arch_frond(
			B_vain,
			Vector3(0.0, 0.04, 0.0),
			yaw,
			0.62 * s * (0.82 + 0.18 * float(fi % 2)),
			0.42 * s,
			0.18,
			0.38,
			FULL_CARD,
			Color(0.38, 0.20, 0.62),
			Color(0.76, 0.46, 0.98)
		)
	if st_i >= 2:
		for ei: int in (st_i - 1):
			var ea := float(ei) * 2.1 + 0.6
			TbFlora._add_crossed_card(B_ember, Vector3(cos(ea) * 0.32 * s, -0.02, sin(ea) * 0.32 * s), 0.28 * s * 0.65, 0.48 * s * 0.65, ea, Color(0.84, 0.22, 0.12), Color(1.0, 0.56, 0.22), 0.10)

	TbFlora._buf_to_surface(am, B_vain, mats["card_purple_vain"])
	TbFlora._buf_to_surface(am, B_ember, mats["card_emberlily"])
	return am


static func _build_tricolor_clubmoss(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 3D Dichotomous Creeping Lycopsid Cushion (`clubmoss`) in Marsh-Emerald, Lake-Cyan & Archaeal-Crimson!
	var am := ArrayMesh.new()
	var B_cush := TbFlora._new_buf()
	var B_sprig := TbFlora._new_buf()
	var rads := [0.24, 0.48, 0.82, 1.24, 1.72]
	var r: float = rads[st_i]
	var cols := [
		Color(0.26, 0.64, 0.36), # marsh emerald
		Color(0.24, 0.66, 0.68), # lake cyan
		Color(0.82, 0.26, 0.30), # archaeal crimson
	]
	var arms := 3 + st_i * 2
	var rng := KRand.Stream.new(7800 + st_i * 37)
	for ai: int in arms:
		var col: Color = cols[ai % 3]
		var ang := (float(ai) / float(arms)) * TAU + rng.range_f(-0.18, 0.18)
		var p1 := Vector3(cos(ang) * r * 0.68, r * 0.10, sin(ang) * r * 0.68)
		TbFlora._add_tube(B_cush, [Vector3(0.0, 0.04, 0.0), p1], [0.06 + 0.02 * float(st_i), 0.04 + 0.015 * float(st_i)], 6, col.darkened(0.22), col)
		_add_crossed_foliage_sprig(B_sprig, p1 * 0.65, Vector3.UP, 0.28 + 0.14 * float(st_i), 0.24 + 0.12 * float(st_i), FULL_CARD, col.darkened(0.18), col.lightened(0.16), rng)

	TbFlora._buf_to_surface(am, B_cush, mats["alpine_cushion_dome"])
	TbFlora._buf_to_surface(am, B_sprig, mats["card_clubmoss_tri"])
	return am


static func _build_shelf_umbrella(st_i: int, mats: Dictionary) -> ArrayMesh:
	## East Abyss 2.03 atm Fire-Charred Cork-Bark Umbrella Tree (`1-3` broad dense-air acacia canopy tables, zero protruding stick spokes!).
	var am := ArrayMesh.new()
	var B_wood := TbFlora._new_buf()
	var B_table := TbFlora._new_buf()
	var heights := [1.15, 3.6, 8.2, 14.5, 20.5]
	var rads0 := [0.08, 0.18, 0.34, 0.56, 0.84]
	var table_r := [0.65, 1.85, 4.2, 7.6, 11.2]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]
	var tr: float = table_r[st_i]

	var bole_top := Vector3(-0.06, H * 0.62, 0.06)
	TbFlora._add_tube(B_wood, [Vector3(0.0, -0.30, 0.0), Vector3(0.08, H * 0.34, -0.05), bole_top], [rb * 1.4, rb * 0.95, rb * 0.64], 10, Color(0.36, 0.30, 0.26), Color(0.62, 0.52, 0.42), 6, 0.10)

	var n_tables := 1 if st_i <= 1 else (2 if st_i <= 3 else 3)
	for ti: int in n_tables:
		var ty := H * lerpf(0.76, 0.96, float(ti) / float(maxi(1, n_tables - 1))) if n_tables > 1 else H * 0.92
		var r_here := tr * (1.0 if ti == n_tables - 1 else (0.64 + 0.14 * float(ti)))
		var off_x := (0.0 if ti == n_tables - 1 else cos(float(ti) * 2.4) * r_here * 0.32)
		var off_z := (0.0 if ti == n_tables - 1 else sin(float(ti) * 2.4) * r_here * 0.32)
		var hub := Vector3(off_x, ty, off_z)
		var n_spokes := 4 + st_i
		for si: int in n_spokes:
			var ang := (float(si) / float(n_spokes)) * TAU + 0.35 * float(ti)
			var bough_start := Vector3(0.0, maxf(H * 0.44, ty - H * 0.26), 0.0).lerp(bole_top, 0.35)
			var bough_mid := bough_start.lerp(hub, 0.55) + Vector3(cos(ang) * r_here * 0.26, -H * 0.03, sin(ang) * r_here * 0.26)
			var bough_end := hub + Vector3(cos(ang) * r_here * 0.56, -0.06, sin(ang) * r_here * 0.56)
			TbFlora._add_tube(B_wood, [bough_start, bough_mid, bough_end], [rb * 0.42, rb * 0.24, rb * 0.10], 7, Color(0.44, 0.36, 0.30), Color(0.66, 0.56, 0.46))
			# Sub-crown cluster over each bough end so every branch terminates naturally inside rich foliage
			_add_leaf_umbrella_tier(B_table, bough_end + Vector3(0.0, 0.16, 0.0), r_here * 0.46, r_here * 0.44, maxf(0.45, H * 0.09), 6 + st_i, Color(0.42, 0.54, 0.25), Color(0.72, 0.82, 0.40), 7950 + st_i * 31 + ti * 7 + si, 0.10)
		# Broad dense-air horizontal acacia table crown enveloping all bough tips
		_add_leaf_umbrella_tier(B_table, hub + Vector3(0.0, 0.22, 0.0), r_here * 0.96, r_here * 0.92, maxf(0.55, H * 0.11), 10 + st_i * 2, Color(0.46, 0.58, 0.28), Color(0.78, 0.86, 0.44), 7900 + st_i * 23 + ti, 0.09)

	TbFlora._buf_to_surface(am, B_wood, mats["bark_mesquite"])
	TbFlora._buf_to_surface(am, B_table, mats["card_acacia"])
	return am


static func _build_rope_araucaria(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Tiered Candelabra Monkey-Puzzle (`Araucaria` `rope`) for East Abyss `savanna-belt` & `bench`.
	var am := ArrayMesh.new()
	var B_wood := TbFlora._new_buf()
	var B_frond := TbFlora._new_buf()
	var heights := [0.95, 3.2, 7.6, 13.8, 19.2]
	var rads0 := [0.07, 0.16, 0.30, 0.48, 0.68]
	var H: float = heights[st_i]
	var rb: float = rads0[st_i]

	TbFlora._add_tube(B_wood, [Vector3(0.0, -0.26, 0.0), Vector3(0.0, H * 0.6, 0.0), Vector3(0.0, H * 0.96, 0.0)], [rb * 1.25, rb * 0.82, rb * 0.24], 9, Color(0.56, 0.48, 0.42), Color(0.72, 0.64, 0.56), 7, 0.08)
	var whorls := 2 + st_i
	for wi: int in whorls:
		var wy := H * lerpf(0.54 if st_i >= 3 else 0.32, 0.96, float(wi) / float(maxi(1, whorls - 1)))
		var span := (0.45 + 0.88 * float(st_i)) * (0.72 + 0.28 * sin((float(wi) / float(whorls)) * PI + 0.35))
		var arms := 4 + (wi % 2)
		for ai: int in arms:
			var a := (float(ai) / float(arms)) * TAU + float(wi) * 0.55
			var tip := Vector3(cos(a) * span, wy + span * 0.18, sin(a) * span)
			TbFlora._add_tube(B_wood, [Vector3(0.0, wy, 0.0), Vector3(cos(a) * span * 0.55, wy - span * 0.06, sin(a) * span * 0.55), tip], [rb * 0.28, rb * 0.18, rb * 0.10], 5, Color(0.56, 0.48, 0.42), Color(0.68, 0.60, 0.52))
			_add_leaf_umbrella_tier(B_frond, tip, 0.38 + 0.28 * float(st_i), 0.38 + 0.28 * float(st_i), 0.30 + 0.14 * float(st_i), 4, Color(0.26, 0.42, 0.24), Color(0.46, 0.66, 0.38), 8000 + wi * 11 + ai, 0.08)

	TbFlora._buf_to_surface(am, B_wood, mats["bark_araucaria"])
	TbFlora._buf_to_surface(am, B_frond, mats["card_araucaria"])
	return am


static func _build_salt_cycad_samphire(st_i: int, mats: Dictionary) -> ArrayMesh:
	## Armored Squat Salt-Cycad w/ Orange Cone + Crimson `samphire` Halophyte Cushion Collar!
	var am := ArrayMesh.new()
	var B_caudex := TbFlora._new_buf()
	var B_cone := TbFlora._new_buf()
	var B_frond := TbFlora._new_buf()
	var B_samphire := TbFlora._new_buf()
	var caud_h := [0.22, 0.48, 0.85, 1.35, 1.90]
	var caud_r := [0.10, 0.18, 0.28, 0.38, 0.48]
	var ch: float = caud_h[st_i]
	var cr: float = caud_r[st_i]

	TbFlora._add_tube(B_caudex, [Vector3(0.0, -0.14, 0.0), Vector3(0.0, ch * 0.5, 0.0), Vector3(0.0, ch, 0.0)], [cr * 1.15, cr * 1.25, cr * 0.88], 9, Color(0.46, 0.38, 0.32), Color(0.62, 0.52, 0.44), 8, 0.14)
	if st_i >= 2:
		TbFlora._add_dome(B_cone, Vector3(0.0, ch, 0.0), cr * 0.48, 0.22 + 0.08 * float(st_i), 5, 8, Color(0.86, 0.42, 0.14), Color(1.0, 0.66, 0.22), 7, 0.12, true)
	var fronds := 6 + st_i * 2
	for fi: int in fronds:
		var yaw := (float(fi) / float(fronds)) * TAU
		_add_arch_frond(B_frond, Vector3(cos(yaw) * cr * 0.65, ch * 0.94, sin(yaw) * cr * 0.65), yaw, 0.55 + 0.38 * float(st_i), 0.30 + 0.12 * float(st_i), 0.26, 0.26, FULL_CARD, Color(0.32, 0.52, 0.30), Color(0.56, 0.76, 0.42))

	# Basal crimson Samphire glasswort ring
	var n_samp := 3 + st_i
	for si: int in n_samp:
		var sa := (float(si) / float(n_samp)) * TAU + 0.4
		TbFlora._add_crossed_card(B_samphire, Vector3(cos(sa) * (cr * 1.45 + 0.22), -0.04, sin(sa) * (cr * 1.45 + 0.22)), 0.34 + 0.10 * float(st_i), 0.26 + 0.08 * float(st_i), sa, Color(0.68, 0.22, 0.22), Color(0.96, 0.42, 0.36), 0.14)

	TbFlora._buf_to_surface(am, B_caudex, mats["bark_cycad"])
	TbFlora._buf_to_surface(am, B_cone, mats["cone_orange"])
	TbFlora._buf_to_surface(am, B_frond, mats["card_sabkha_palm"])
	TbFlora._buf_to_surface(am, B_samphire, mats["card_samphire"])
	return am
