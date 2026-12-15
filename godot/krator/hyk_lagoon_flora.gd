extends Node3D
## Reusable Hykkousoi Province Tri-Biome 3D Flora & Subsea Reef Streamer (`godot/krator/hyk_lagoon_flora.gd`).
##
## Unifies three canonical Krator biomes where Hykkousoi architecture sits (Ys, Tethis, Trigon, Ring Sea shoals):
##   1. `nwbay`     — Prism Gum (iridescent mode-1 bark), Ironbark, Fan-Crown, Scarlet Flame-Crown, Buttressed Cliff Fig,
##                    Crown Tree-Fern, Headland Cinder Pine, Blue-Green Lantern Mangrove, Red/Violet Cliff Epiphytes, Lotus Trumpet.
##   2. `ringisles` — Subsea Acropora Table Coral, Porites Brain Coral, Iridescent Giant Clam, Seagrass Meadows,
##                    Leaning Coconut/Archpalm, Stilt-Rooted Strand Pandanus, Sea Grape, Naupaka, Purple Beach Creeper,
##                    Breadfruit, Mango & Banana courtyard/valley gardens.
##   3. `k-guilin`  — Crooked Summit Masson Pine, Ring-Cupped Cliff Oak, Dendrobium Stone Orchid, Cliff Scrub,
##                    Karst Holly Fern, Arching Phoenix-Tail Bamboo, Prop-Rooted Waterside Banyan, Camphor,
##                    Golden Sweet Osmanthus, Pomelo, Sacred Lotus, and Flooded Rice-Paddy / Taro Terraces.
##
## Standards:
##   - Genuine 3D multi-order woody skeletons (`bark.gdshader` + `UV2` wind sway) and stem-pivoted 3-card cupped sprays /
##     3D V-ribbed arched fronds (`foliage.gdshader`) + 3D calcareous reef corals (`hyk_shell.gdshader`). Zero stick-plants.
##   - All 6 plant growth stages represented (`seedling`, `sapling`, `juvenile`, `mature`, `ancient`, `snag`).
##   - Strictly masked off 4 m urban OBB footprints, street ways, quay aprons, bridge landings, and boat navigation lanes.

const KRand := preload("res://tests/rand/krand.gd")
const BARK_SHADER := preload("res://shaders/bark.gdshader")
const FOLIAGE_SHADER := preload("res://shaders/foliage.gdshader")
const SHELL_SHADER := preload("res://krator/hyk_shell.gdshader")

const SEED := 31807
const HERO_END := 340.0
const MID_END := 2400.0
const UNDER_END := 280.0

const STAGES := ["seedling", "sapling", "juvenile", "mature", "ancient", "snag"]

## Master Tri-Biome Species Table
const SPECIES := {
	# --- BIOME 1: NW-BAY (`nwbay`) ---
	"nwb_prism_gum": {
		"biome": "nwbay", "tier": "tree", "arch": "emergent", "h": [34.0, 52.0], "cr": [15.0, 23.0],
		"bark_dir": "nwbay", "bark": "bark0.albedo.webp", "irid_bark": true,
		"leaf_dir": "nwbay", "leaf": "prism.albedo.webp",
		"bcol": Color(0.76, 0.74, 0.70), "lcol": Color(0.24, 0.62, 0.44),
	},
	"nwb_ironbark": {
		"biome": "nwbay", "tier": "tree", "arch": "canopy", "h": [28.0, 46.0], "cr": [14.0, 22.0],
		"bark_dir": "nwbay", "bark": "bark6.albedo.webp", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "glossy.albedo.webp",
		"bcol": Color(0.46, 0.28, 0.20), "lcol": Color(0.26, 0.56, 0.28),
	},
	"nwb_fancrown": {
		"biome": "nwbay", "tier": "tree", "arch": "palm_fan", "h": [20.0, 34.0], "cr": [10.0, 16.0],
		"bark_dir": "nwbay", "bark": "bark2.albedo.webp", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "paddle.albedo.webp",
		"bcol": Color(0.62, 0.58, 0.50), "lcol": Color(0.32, 0.68, 0.34),
	},
	"nwb_flame_crown": {
		"biome": "nwbay", "tier": "tree", "arch": "umbrella", "h": [11.0, 19.0], "cr": [10.0, 17.0],
		"bark_dir": "nwbay", "bark": "bark2.albedo.webp", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "bloom.albedo.webp",
		"bcol": Color(0.56, 0.50, 0.44), "lcol": Color(0.92, 0.34, 0.18),
	},
	"nwb_cliff_fig": {
		"biome": "nwbay", "tier": "tree", "arch": "banyan_fig", "h": [14.0, 25.0], "cr": [13.0, 22.0],
		"bark_dir": "nwbay", "bark": "bark5.albedo.webp", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "glossy.albedo.webp",
		"bcol": Color(0.54, 0.48, 0.42), "lcol": Color(0.24, 0.58, 0.30),
	},
	"nwb_cinder_pine": {
		"biome": "nwbay", "tier": "tree", "arch": "wind_pine", "h": [9.0, 17.0], "cr": [6.0, 11.0],
		"bark_dir": "nwbay", "bark": "bark7.albedo.webp", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "cneedle.albedo.webp",
		"bcol": Color(0.24, 0.22, 0.20), "lcol": Color(0.20, 0.42, 0.26),
	},
	"nwb_lantern_mangrove": {
		"biome": "nwbay", "tier": "tree", "arch": "mangrove", "h": [6.5, 12.5], "cr": [6.0, 11.0],
		"bark_dir": "nwbay", "bark": "bark5.albedo.webp", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "glossy.albedo.webp",
		"bcol": Color(0.42, 0.38, 0.34), "lcol": Color(0.22, 0.54, 0.42),
	},
	"nwb_crown_fern": {
		"biome": "nwbay", "tier": "under", "arch": "tree_fern", "h": [3.5, 7.5], "cr": [3.2, 6.0],
		"bark_dir": "nwbay", "bark": "bark1.albedo.webp", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "bigfrond.albedo.webp",
		"bcol": Color(0.32, 0.26, 0.20), "lcol": Color(0.28, 0.64, 0.30),
	},
	"nwb_epiphyte": {
		"biome": "nwbay", "tier": "under", "arch": "rosette", "h": [0.75, 1.55], "cr": [0.95, 1.85],
		"bark_dir": "", "bark": "", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "bloom.albedo.webp",
		"bcol": Color.WHITE, "lcol": Color(0.84, 0.22, 0.46),
	},

	# --- BIOME 2: RING SEA ISLES (`ringisles`) ---
	"ri_coconut": {
		"biome": "ringisles", "tier": "tree", "arch": "palm_arch", "h": [12.0, 22.0], "cr": [6.5, 10.5],
		"bark_dir": "nwbay", "bark": "bark4.albedo.webp", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "frond.albedo.webp",
		"bcol": Color(0.62, 0.56, 0.46), "lcol": Color(0.36, 0.68, 0.28),
	},
	"ri_strand_pandan": {
		"biome": "ringisles", "tier": "tree", "arch": "pandan", "h": [4.8, 9.0], "cr": [3.8, 6.8],
		"bark_dir": "nwbay", "bark": "bark4.albedo.webp", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "reed.albedo.webp",
		"bcol": Color(0.56, 0.50, 0.40), "lcol": Color(0.42, 0.66, 0.28),
	},
	"ri_seagrape": {
		"biome": "ringisles", "tier": "under", "arch": "shrub", "h": [2.0, 4.4], "cr": [2.6, 5.2],
		"bark_dir": "kguilin", "bark": "bark.wood.albedo.webp", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "paddle.albedo.webp",
		"bcol": Color(0.48, 0.42, 0.36), "lcol": Color(0.38, 0.62, 0.28),
	},
	"ri_breadfruit": {
		"biome": "ringisles", "tier": "tree", "arch": "canopy", "h": [10.0, 17.0], "cr": [7.5, 12.5],
		"bark_dir": "kguilin", "bark": "bark.camphor.albedo.webp", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "palmate.albedo.webp",
		"bcol": Color(0.50, 0.48, 0.42), "lcol": Color(0.28, 0.58, 0.24),
	},
	"ri_banana": {
		"biome": "ringisles", "tier": "under", "arch": "tree_fern", "h": [3.2, 5.6], "cr": [2.8, 4.6],
		"bark_dir": "nwbay", "bark": "bark2.albedo.webp", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "paddle.albedo.webp",
		"bcol": Color(0.46, 0.58, 0.30), "lcol": Color(0.44, 0.74, 0.28),
	},
	"ri_beach_creeper": {
		"biome": "ringisles", "tier": "under", "arch": "rosette", "h": [0.45, 0.95], "cr": [1.2, 2.4],
		"bark_dir": "", "bark": "", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "bloom.albedo.webp",
		"bcol": Color.WHITE, "lcol": Color(0.76, 0.40, 0.84),
	},
	"ri_seagrass": {
		"biome": "ringisles", "tier": "under", "arch": "tuft", "h": [0.55, 1.35], "cr": [0.95, 1.95],
		"bark_dir": "", "bark": "", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "reed.albedo.webp",
		"bcol": Color.WHITE, "lcol": Color(0.24, 0.56, 0.36),
	},
	"ri_coral_table": {
		"biome": "ringisles", "tier": "reef", "arch": "coral_table", "h": [0.55, 1.35], "cr": [1.1, 2.6],
		"bcol": Color(0.92, 0.56, 0.52), "lcol": Color(0.38, 0.74, 0.70),
	},
	"ri_coral_brain": {
		"biome": "ringisles", "tier": "reef", "arch": "coral_brain", "h": [0.60, 1.45], "cr": [0.85, 1.95],
		"bcol": Color(0.86, 0.76, 0.52), "lcol": Color(0.62, 0.48, 0.76),
	},

	# --- BIOME 3: HYKKOUSOI HINTERLAND KARST (`k-guilin`) ---
	"kg_masson_pine": {
		"biome": "kguilin", "tier": "tree", "arch": "wind_pine", "h": [8.5, 16.5], "cr": [5.8, 10.5],
		"bark_dir": "kguilin", "bark": "bark.pine.albedo.webp", "irid_bark": false,
		"leaf_dir": "kguilin", "leaf": "pineleaf.albedo.webp",
		"bcol": Color(0.48, 0.34, 0.28), "lcol": Color(0.20, 0.44, 0.28),
	},
	"kg_cliff_oak": {
		"biome": "kguilin", "tier": "tree", "arch": "canopy", "h": [5.5, 11.0], "cr": [4.8, 8.8],
		"bark_dir": "kguilin", "bark": "bark.wood.albedo.webp", "irid_bark": false,
		"leaf_dir": "kguilin", "leaf": "oakleaf.albedo.webp",
		"bcol": Color(0.46, 0.44, 0.40), "lcol": Color(0.26, 0.46, 0.24),
	},
	"kg_bamboo": {
		"biome": "kguilin", "tier": "tree", "arch": "bamboo", "h": [8.5, 15.0], "cr": [4.5, 7.8],
		"bark_dir": "nwbay", "bark": "bark4.albedo.webp", "irid_bark": false,
		"leaf_dir": "nwbay", "leaf": "leaflet.albedo.webp",
		"bcol": Color(0.48, 0.62, 0.30), "lcol": Color(0.44, 0.72, 0.28),
	},
	"kg_banyan": {
		"biome": "kguilin", "tier": "tree", "arch": "banyan_fig", "h": [13.0, 22.0], "cr": [14.0, 23.0],
		"bark_dir": "kguilin", "bark": "bark.fig.albedo.webp", "irid_bark": false,
		"leaf_dir": "kguilin", "leaf": "figleaf.albedo.webp",
		"bcol": Color(0.56, 0.52, 0.46), "lcol": Color(0.24, 0.50, 0.24),
	},
	"kg_camphor": {
		"biome": "kguilin", "tier": "tree", "arch": "canopy", "h": [14.0, 25.0], "cr": [10.5, 17.5],
		"bark_dir": "kguilin", "bark": "bark.camphor.albedo.webp", "irid_bark": false,
		"leaf_dir": "kguilin", "leaf": "camphorleaf.albedo.webp",
		"bcol": Color(0.42, 0.36, 0.32), "lcol": Color(0.32, 0.58, 0.26),
	},
	"kg_osmanthus": {
		"biome": "kguilin", "tier": "tree", "arch": "umbrella", "h": [4.8, 8.8], "cr": [4.2, 7.4],
		"bark_dir": "kguilin", "bark": "bark.wood.albedo.webp", "irid_bark": false,
		"leaf_dir": "kguilin", "leaf": "osmleaf.albedo.webp",
		"bcol": Color(0.54, 0.50, 0.44), "lcol": Color(0.38, 0.54, 0.24),
	},
	"kg_pomelo": {
		"biome": "kguilin", "tier": "tree", "arch": "canopy", "h": [4.5, 7.4], "cr": [4.0, 6.8],
		"bark_dir": "kguilin", "bark": "bark.wood.albedo.webp", "irid_bark": false,
		"leaf_dir": "kguilin", "leaf": "pomeloleaf.albedo.webp",
		"bcol": Color(0.46, 0.44, 0.38), "lcol": Color(0.26, 0.52, 0.24),
	},
	"kg_stone_orchid": {
		"biome": "kguilin", "tier": "under", "arch": "rosette", "h": [0.55, 1.15], "cr": [0.75, 1.45],
		"bark_dir": "", "bark": "", "irid_bark": false,
		"leaf_dir": "kguilin", "leaf": "orchid.albedo.webp",
		"bcol": Color.WHITE, "lcol": Color(0.95, 0.86, 0.92),
	},
	"kg_cliff_scrub": {
		"biome": "kguilin", "tier": "under", "arch": "shrub", "h": [1.2, 2.6], "cr": [1.6, 3.2],
		"bark_dir": "kguilin", "bark": "bark.wood.albedo.webp", "irid_bark": false,
		"leaf_dir": "kguilin", "leaf": "scrub.albedo.webp",
		"bcol": Color(0.44, 0.40, 0.34), "lcol": Color(0.28, 0.52, 0.26),
	},
	"kg_karst_fern": {
		"biome": "kguilin", "tier": "under", "arch": "rosette", "h": [0.75, 1.65], "cr": [1.1, 2.2],
		"bark_dir": "", "bark": "", "irid_bark": false,
		"leaf_dir": "kguilin", "leaf": "fern.albedo.webp",
		"bcol": Color.WHITE, "lcol": Color(0.30, 0.58, 0.26),
	},
	"kg_sacred_lotus": {
		"biome": "kguilin", "tier": "under", "arch": "lotus", "h": [0.45, 0.95], "cr": [1.2, 2.3],
		"bark_dir": "", "bark": "", "irid_bark": false,
		"leaf_dir": "kguilin", "leaf": "lotusbloom.albedo.webp",
		"bcol": Color.WHITE, "lcol": Color(0.94, 0.68, 0.78),
	},
	"kg_rice_paddy": {
		"biome": "kguilin", "tier": "under", "arch": "tuft", "h": [0.65, 1.15], "cr": [1.4, 2.5],
		"bark_dir": "", "bark": "", "irid_bark": false,
		"leaf_dir": "kguilin", "leaf": "rice.albedo.webp",
		"bcol": Color.WHITE, "lcol": Color(0.46, 0.72, 0.28),
	},
}

var repo_root := ""
var _tex_cache := {}
var _protos := {}          # sp_key -> {bark_mesh, leaf_mesh, snag_mesh, bark_mat, leaf_mat}
var _occ := {}             # Vector2i (4 m cells) -> true
var stats := {
	"total_instances": 0,
	"by_biome": {"nwbay": 0, "ringisles": 0, "kguilin": 0},
	"by_stage": {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "ancient": 0, "snag": 0},
	"by_ecotone": {"reef": 0, "strand_mangal": 0, "karst": 0, "valley_plain": 0},
	"species_placed": 0,
	"multimesh_nodes": 0,
}


func mark_occupied_rect(cx: float, cz: float, ry: float, hw: float, hd: float, pad := 2.0) -> void:
	var rad := sqrt((hw + pad) * (hw + pad) + (hd + pad) * (hd + pad))
	var c := cos(ry)
	var s := sin(ry)
	for ix in range(int(floorf((cx - rad) / 4.0)), int(floorf((cx + rad) / 4.0)) + 1):
		for iz in range(int(floorf((cz - rad) / 4.0)), int(floorf((cz + rad) / 4.0)) + 1):
			var dx := (float(ix) + 0.5) * 4.0 - cx
			var dz := (float(iz) + 0.5) * 4.0 - cz
			var u := dx * c - dz * s
			var v := dx * s + dz * c
			if absf(u) <= hw + pad and absf(v) <= hd + pad:
				_occ[Vector2i(ix, iz)] = true


func mark_occupied_line(pts: Array, half_w: float) -> void:
	for i in range(pts.size() - 1):
		var p0: Array = pts[i]
		var p1: Array = pts[i + 1]
		var a := Vector2(float(p0[0]), float(p0[1]))
		var b := Vector2(float(p1[0]), float(p1[1]))
		var steps := maxi(1, int(ceilf(a.distance_to(b) / 2.5)))
		var cr := int(ceilf((half_w + 2.0) / 4.0))
		for k in range(steps + 1):
			var p := a.lerp(b, float(k) / float(steps))
			var ci := int(floorf(p.x / 4.0))
			var cj := int(floorf(p.y / 4.0))
			for di in range(-cr, cr + 1):
				for dj in range(-cr, cr + 1):
					var q := Vector2((float(ci + di) + 0.5) * 4.0, (float(cj + dj) + 0.5) * 4.0)
					if q.distance_to(p) <= half_w + 1.8:
						_occ[Vector2i(ci + di, cj + dj)] = true


func is_occupied(x: float, z: float) -> bool:
	return _occ.has(Vector2i(int(floorf(x / 4.0)), int(floorf(z / 4.0))))


func _load_tex(dir_tag: String, file_nm: String, role := "albedo") -> Texture2D:
	if file_nm == "":
		return null
	var folder := "biomes/nwbay/tex" if dir_tag == "nwbay" else ("biomes/k-guilin/tex" if dir_tag == "kguilin" else "settlements/ys/tex")
	var full := repo_root.path_join(folder).path_join(file_nm)
	if _tex_cache.has(full):
		return _tex_cache[full]
	if not FileAccess.file_exists(full):
		return null
	var t: Texture2D = KratorCook.texture_file(full, role)
	_tex_cache[full] = t
	return t


func _make_bark_mat(dir_tag: String, file_nm: String, col: Color, irid_bark: bool) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = BARK_SHADER
	sm.resource_name = "hyk_bark_" + file_nm
	var tex := _load_tex(dir_tag, file_nm, "albedo")
	sm.set_shader_parameter("has_tex", tex != null)
	if tex != null:
		sm.set_shader_parameter("albedo_tex", tex)
	sm.set_shader_parameter("colour", Vector3(col.r, col.g, col.b))
	sm.set_shader_parameter("mode", 1 if irid_bark else 0)
	sm.set_shader_parameter("srgb_vcol", true)
	sm.set_shader_parameter("wind_uv2", true)
	sm.set_shader_parameter("wind_a", 0.032)
	sm.set_shader_parameter("desat_gain", 0.35 if not irid_bark else 0.0)
	return sm


func _make_leaf_mat(dir_tag: String, file_nm: String, col: Color, sway_amp: float) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = FOLIAGE_SHADER
	sm.resource_name = "hyk_leaf_" + file_nm
	var tex := _load_tex(dir_tag, file_nm, "albedo")
	sm.set_shader_parameter("has_tex", tex != null)
	if tex != null:
		sm.set_shader_parameter("albedo_tex", tex)
	sm.set_shader_parameter("colour", Vector3(col.r, col.g, col.b))
	sm.set_shader_parameter("alpha_test", 0.34)
	sm.set_shader_parameter("srgb_vcol", true)
	sm.set_shader_parameter("sway_a", sway_amp)
	sm.set_shader_parameter("sway_c", 0.0)
	sm.set_shader_parameter("sway_w", Vector3(0.0, 1.0, 0.0))
	sm.set_shader_parameter("back_light", 0.38)
	sm.set_shader_parameter("desat_gain", 0.55)
	return sm


func _make_reef_coral_mat() -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = SHELL_SHADER
	sm.resource_name = "hyk_subsea_reef_coral"
	sm.set_shader_parameter("albedo_tex", _load_tex("ys", "hkBarn.albedo.webp", "albedo"))
	sm.set_shader_parameter("normal_tex", _load_tex("ys", "hkBarn.normal.webp", "normal"))
	sm.set_shader_parameter("rough_tex", _load_tex("ys", "hkBarn.rough.webp", "data"))
	sm.set_shader_parameter("crust_albedo", _load_tex("ys", "hkCrust.albedo.webp", "albedo"))
	sm.set_shader_parameter("crust_normal", _load_tex("ys", "hkCrust.normal.webp", "normal"))
	sm.set_shader_parameter("crust_rough", _load_tex("ys", "hkCrust.rough.webp", "data"))
	sm.set_shader_parameter("host_albedo", _load_tex("ys", "concreteR.albedo.webp", "albedo"))
	sm.set_shader_parameter("host_normal", _load_tex("ys", "concreteR.normal.webp", "normal"))
	sm.set_shader_parameter("host_rough", _load_tex("ys", "concreteR.rough.webp", "data"))
	sm.set_shader_parameter("tile_m", Vector2(1.4, 1.4))
	sm.set_shader_parameter("base_tint", Vector3(0.88, 0.56, 0.52))
	sm.set_shader_parameter("warm_accent", Vector3(0.36, 0.76, 0.72))
	sm.set_shader_parameter("source_mean", 0.68)
	sm.set_shader_parameter("tint_keep", 0.14)
	sm.set_shader_parameter("barnacle_relief", 0.40)
	sm.set_shader_parameter("sss_amount", 0.50)
	sm.set_shader_parameter("tide_enable", 0.0)
	sm.set_shader_parameter("sea_level_y", 0.0)
	return sm


func ensure_prototypes(p_repo_root: String) -> void:
	repo_root = p_repo_root
	if not _protos.is_empty():
		return
	var reef_mat := _make_reef_coral_mat()
	for sp_key: String in SPECIES.keys():
		var sp: Dictionary = SPECIES[sp_key]
		var tier := str(sp["tier"])
		var arch := str(sp["arch"])
		var sd := sp_key.hash()
		if tier == "reef":
			_protos[sp_key] = {
				"bark_mesh": _build_reef_mesh(arch, sd),
				"leaf_mesh": null,
				"snag_mesh": null,
				"bark_mat": reef_mat,
				"leaf_mat": null,
			}
			continue

		var b_dir := str(sp.get("bark_dir", ""))
		var b_fn := str(sp.get("bark", ""))
		var l_dir := str(sp.get("leaf_dir", ""))
		var l_fn := str(sp.get("leaf", ""))
		var b_mat := _make_bark_mat(b_dir, b_fn, sp["bcol"], bool(sp.get("irid_bark", false))) if b_fn != "" else null
		var l_mat := _make_leaf_mat(l_dir, l_fn, sp["lcol"], 0.055 if tier == "tree" else 0.035) if l_fn != "" else null
		var pair := _build_botanical_pair(arch, sd)
		var snag_m: ArrayMesh = _build_snag_mesh(sd + 77) if tier == "tree" else null
		_protos[sp_key] = {
			"bark_mesh": pair[0],
			"leaf_mesh": pair[1],
			"snag_mesh": snag_m,
			"bark_mat": b_mat,
			"leaf_mat": l_mat,
		}


## Build & populate the entire Krabi Lagoon, Karst Stacks, Tombolos, and NW Valley flora & reef
func populate(ground: RefCounted, karst: RefCounted, p_repo_root: String) -> void:
	ensure_prototypes(p_repo_root)
	var buckets := {}   # key -> {mesh, mat, xfs: Array[Transform3D], cols: Array[Color], r_end: float, shadow: bool}
	var species_seen := {}

	var push_inst := func(sp_key: String, stage: String, ecotone: String, xf: Transform3D, col: Color, is_far := false) -> void:
		if not _protos.has(sp_key):
			return
		var P: Dictionary = _protos[sp_key]
		var sp: Dictionary = SPECIES[sp_key]
		var biome := str(sp["biome"])
		var tier := str(sp["tier"])
		var r_end := MID_END if tier == "tree" else (340.0 if tier == "reef" else (UNDER_END if not is_far else 480.0))
		var cast_sh := (tier == "tree" and not is_far)

		if stage == "snag" and P["snag_mesh"] != null and P["bark_mat"] != null:
			var bk := sp_key + "_snag"
			if not buckets.has(bk):
				buckets[bk] = {"mesh": P["snag_mesh"], "mat": P["bark_mat"], "xfs": [], "cols": [], "r_end": HERO_END * 1.4, "shadow": true}
			(buckets[bk]["xfs"] as Array).append(xf)
			(buckets[bk]["cols"] as Array).append(Color(0.68, 0.64, 0.58, 1.0))
		else:
			if P["bark_mesh"] != null and P["bark_mat"] != null:
				var bk := sp_key + "_bark"
				if not buckets.has(bk):
					buckets[bk] = {"mesh": P["bark_mesh"], "mat": P["bark_mat"], "xfs": [], "cols": [], "r_end": r_end, "shadow": cast_sh}
				(buckets[bk]["xfs"] as Array).append(xf)
				(buckets[bk]["cols"] as Array).append(col)
			if P["leaf_mesh"] != null and P["leaf_mat"] != null:
				var lk := sp_key + "_leaf"
				if not buckets.has(lk):
					buckets[lk] = {"mesh": P["leaf_mesh"], "mat": P["leaf_mat"], "xfs": [], "cols": [], "r_end": r_end, "shadow": cast_sh}
				(buckets[lk]["xfs"] as Array).append(xf)
				(buckets[lk]["cols"] as Array).append(col)

		stats["total_instances"] = int(stats["total_instances"]) + 1
		var bb: Dictionary = stats["by_biome"]
		bb[biome] = int(bb.get(biome, 0)) + 1
		var bs: Dictionary = stats["by_stage"]
		bs[stage] = int(bs.get(stage, 0)) + 1
		var be: Dictionary = stats["by_ecotone"]
		be[ecotone] = int(be.get(ecotone, 0)) + 1
		species_seen[sp_key] = true

	var meta: Dictionary = ground.get("meta") if ground != null else {}
	var kr: Dictionary = meta.get("krabi", {}) if meta.get("krabi") is Dictionary else {}
	var river_pts: Array = kr.get("river_pts", [])
	var pools: Array = kr.get("travertine_pools", [])

	# --- PASS 1: CONTINUOUS LAGOON, TOMBOLO STRAND, MANGAL & INLAND FENGLIN VALLEY (`-2150..+2150 m`) ---
	var step := 22.0
	var n_grid := int(floorf(4200.0 / step))
	for gz in range(-n_grid / 2, n_grid / 2):
		for gx in range(-n_grid / 2, n_grid / 2):
			var h_cell := KRand.cell(SEED, gx, gz)
			var rng := KRand.Stream.new(h_cell)
			var wx := (float(gx) + rng.range_f(0.12, 0.88)) * step
			var wz := (float(gz) + rng.range_f(0.12, 0.88)) * step
			if absf(wx) > 2180.0 or absf(wz) > 2180.0:
				continue
			if is_occupied(wx, wz):
				continue

			var gy: float = float(ground.call("height_at", wx, wz))
			var sl_x: float = float(ground.call("height_at", wx + 4.0, wz)) - float(ground.call("height_at", wx - 4.0, wz))
			var sl_z: float = float(ground.call("height_at", wx, wz + 4.0)) - float(ground.call("height_at", wx, wz - 4.0))
			var slope := sqrt(sl_x * sl_x + sl_z * sl_z) / 8.0
			var dist_city := Vector2(wx, wz - 150.0).length()

			# Distance to travertine river
			var d_riv := 9999.0
			for ri_i in range(river_pts.size() - 1):
				var ra: Array = river_pts[ri_i]
				var rb: Array = river_pts[ri_i + 1]
				var q := Geometry2D.get_closest_point_to_segment(Vector2(wx, wz), Vector2(float(ra[0]), float(ra[1])), Vector2(float(rb[0]), float(rb[1])))
				d_riv = minf(d_riv, Vector2(wx, wz).distance_to(q))

			# 1A. Subsea Reef & Seagrass Shoals (`-12.5 .. -0.35 m`) — bold visible coral bommies dappling the turquoise shallows!
			if gy < -0.35 and gy > -13.5:
				if rng.chance(0.58):
					var r_sp := "ri_seagrass" if (gy > -3.2 and rng.chance(0.42)) else ("ri_coral_table" if rng.chance(0.58) else "ri_coral_brain")
					_spawn_plant(r_sp, Vector3(wx, gy + 0.15, wz), Vector3.UP, rng, 2.25 if r_sp != "ri_seagrass" else 1.35, "reef", push_inst)
				continue

			if gy <= -0.35 or slope > 0.72:
				continue

			# 1B. Lush Strand, Tombolos & Mangrove Estuary (`-0.35 .. +4.2 m`) — clustered coconut palms, pandans & wading mangroves!
			if gy < 4.25:
				var n_clump := 2 if (gy < 3.4 and absf(wx) < 680.0 and absf(wz) < 680.0) else 1
				for ci_s in range(n_clump):
					var sx2 := wx + (0.0 if ci_s == 0 else rng.range_f(-7.5, 7.5))
					var sz2 := wz + (0.0 if ci_s == 0 else rng.range_f(-7.5, 7.5))
					if is_occupied(sx2, sz2):
						continue
					var sgy: float = gy if ci_s == 0 else float(ground.call("height_at", sx2, sz2))
					if sgy < -0.35:
						continue
					var is_estuary := (d_riv < 165.0 or (sx2 < -180.0 and sz2 < 260.0 and sz2 > -165.0) or sgy < 0.75)
					var s_sp := ""
					if is_estuary and sgy < 2.2:
						s_sp = "nwb_lantern_mangrove" if rng.chance(0.68) else "ri_strand_pandan"
					else:
						var u := rng.next()
						if u < 0.38:
							s_sp = "ri_coconut"
						elif u < 0.62:
							s_sp = "ri_strand_pandan"
						elif u < 0.80:
							s_sp = "nwb_flame_crown"
						elif u < 0.92:
							s_sp = "ri_seagrape"
						else:
							s_sp = "ri_beach_creeper"
					_spawn_plant(s_sp, Vector3(sx2, sgy, sz2), Vector3.UP, rng, 1.15, "strand_mangal", push_inst)
				continue

			# 1C. Travertine Gorge, Urban Parks & k-guilin Alluvial Hinterland (`gy >= 4.25 m`)
			var v_sp := ""
			# Emergent height cap: 34-52 m near city (< 1,350 m), rising to 1.75x (85-95 m) deep inland!
			var h_mult := lerpf(1.0, 1.75, clampf((dist_city - 1350.0) / 750.0, 0.0, 1.0))
			if d_riv < 90.0:
				var ur := rng.next()
				if ur < 0.38:
					v_sp = "kg_bamboo"
				elif ur < 0.64:
					v_sp = "kg_banyan"
				elif ur < 0.84:
					v_sp = "nwb_crown_fern"
				else:
					v_sp = "ri_banana"
			elif d_riv < 235.0 and wz < -310.0 and slope < 0.24:
				# NW Valley Orchard & Rice-Paddy Belt (`k-guilin` + `ringisles` crops)
				var uc := rng.next()
				if uc < 0.42:
					v_sp = "kg_rice_paddy"
				elif uc < 0.58:
					v_sp = "kg_pomelo"
				elif uc < 0.74:
					v_sp = "ri_breadfruit"
				elif uc < 0.88:
					v_sp = "kg_osmanthus"
				else:
					v_sp = "nwb_flame_crown"
			elif dist_city < 780.0:
				# Peri-urban parks, gardens & street-edge trees
				if not rng.chance(0.62):
					continue
				var up := rng.next()
				if up < 0.34:
					v_sp = "nwb_flame_crown"
				elif up < 0.56:
					v_sp = "kg_banyan"
				elif up < 0.78:
					v_sp = "kg_osmanthus"
				else:
					v_sp = "ri_breadfruit"
			else:
				# Wild nwbay + k-guilin karst rainforest between fenglin towers
				var uw := rng.next()
				if uw < 0.24:
					v_sp = "nwb_prism_gum"
				elif uw < 0.44:
					v_sp = "nwb_ironbark"
				elif uw < 0.60:
					v_sp = "nwb_fancrown"
				elif uw < 0.76:
					v_sp = "kg_camphor"
				elif uw < 0.88:
					v_sp = "nwb_crown_fern"
				else:
					v_sp = "nwb_flame_crown"
			_spawn_plant(v_sp, Vector3(wx, gy, wz), Vector3.UP, rng, h_mult if v_sp in ["nwb_prism_gum", "nwb_ironbark"] else 1.0, "valley_plain", push_inst)

	# --- PASS 2: SACRED LOTUS IN STEPPED TRAVERTINE SINTER POOLS ---
	for pi in range(pools.size()):
		var P: Dictionary = pools[pi]
		var rng_p := KRand.Stream.new(KRand.hash_ints(SEED + 503, [pi]))
		var px := float(P["x"])
		var pz := float(P["z"])
		var pr := float(P["r"]) * 0.72
		var ly := float(P["level_y"])
		for _li in range(10):
			var a := rng_p.range_f(0.0, TAU)
			var rr := sqrt(rng_p.next()) * pr
			_spawn_plant("kg_sacred_lotus", Vector3(px + cos(a) * rr, ly + 0.02, pz + sin(a) * rr), Vector3.UP, rng_p, 1.0, "valley_plain", push_inst)

	# --- PASS 3: 3D KARST STACKS — LUSH EMERALD KRABI CLIFF-CROWN TOUPEES, LEDGE FIGS/OAKS & TIDAL REEF SKIRTS ---
	if karst != null:
		var surfaces: Array = karst.get("stack_surfaces")
		for si in range(surfaces.size()):
			var S: Dictionary = surfaces[si]
			var rng_s := KRand.Stream.new(KRand.hash_ints(SEED + 907, [si]))
			var sx := float(S["x"])
			var sz := float(S["z"])
			var sr := float(S["r"])
			var se := float(S.get("e", 1.0))
			var top_y := float(S["top_y"])
			var is_flat := bool(S.get("flat", false))
			var zone := str(S.get("zone", "lagoon_sea"))

			# 3A. Buttressed Cliff Figs, Banyans & Subsea Reef Bommies around stack bases
			for fi in range(14):
				var fang := float(fi) / 14.0 * TAU + rng_s.range_f(-0.18, 0.18)
				var fx := sx + cos(fang) * (sr * se * 1.02 + 3.8)
				var fz := sz + sin(fang) * (sr * 1.02 + 3.8)
				if is_occupied(fx, fz):
					continue
				var fgy: float = float(ground.call("height_at", fx, fz))
				if fgy > 1.0:
					var f_sp := "nwb_cliff_fig" if (fi % 2 == 0) else ("kg_banyan" if (fi % 3 == 0) else "nwb_crown_fern")
					_spawn_plant(f_sp, Vector3(fx, fgy, fz), Vector3.UP, rng_s, 1.15, "karst", push_inst)
				elif fgy > -6.5 and fgy < -0.35:
					_spawn_plant("ri_coral_table" if (fi % 2 == 0) else "ri_coral_brain", Vector3(fx, fgy + 0.15, fz), Vector3.UP, rng_s, 2.3, "reef", push_inst)

			# 3B. Sample the 3D karst mesh directly via MeshDataTool for thick emerald cliff-crown toupees & bedding-ledge drapes!
			var am: ArrayMesh = S.get("mesh")
			if am == null or am.get_surface_count() == 0:
				continue
			var xf_s: Transform3D = S["xform"]
			var mdt := MeshDataTool.new()
			if mdt.create_from_surface(am, 0) != OK:
				continue
			var fcnt := mdt.get_face_count()
			var f_step := maxi(1, fcnt / 320)
			for f_idx in range(0, fcnt, f_step):
				var i0 := mdt.get_face_vertex(f_idx, 0)
				var i1 := mdt.get_face_vertex(f_idx, 1)
				var i2 := mdt.get_face_vertex(f_idx, 2)
				var wp := xf_s * ((mdt.get_vertex(i0) + mdt.get_vertex(i1) + mdt.get_vertex(i2)) / 3.0)
				var wn := (xf_s.basis * mdt.get_face_normal(f_idx)).normalized()
				if wp.y < 3.5:
					continue
				if is_flat and wp.y > top_y * 0.86 and is_occupied(wp.x, wp.z):
					continue
				# Summit pinnacles & upper shoulders (> 58% height): lush Krabi/Guilin green crown of figs, oaks, Masson/cinder pines & tree-ferns!
				if wp.y > top_y * 0.58 and wn.y > 0.34 and not is_flat:
					if rng_s.chance(0.76):
						var u_cr := rng_s.next()
						var p_sp := "nwb_cliff_fig" if u_cr < 0.34 else ("kg_cliff_oak" if u_cr < 0.62 else ("kg_masson_pine" if u_cr < 0.84 else "nwb_cinder_pine"))
						_spawn_plant(p_sp, wp - Vector3(0.0, 0.25, 0.0), Vector3.UP, rng_s, 1.25, "karst", push_inst)
				# Horizontal strata ledges & cliff pockets: cliff figs, stone orchids, crimson/violet epiphytes, cliff scrub
				elif wn.y > 0.22 and wp.y > 4.5:
					if rng_s.chance(0.58):
						var u_cl := rng_s.next()
						var cl_sp := "kg_cliff_oak" if (wn.y > 0.48 and u_cl < 0.30) else ("kg_stone_orchid" if u_cl < 0.55 else ("nwb_epiphyte" if u_cl < 0.78 else "kg_cliff_scrub"))
						_spawn_plant(cl_sp, wp - wn * 0.08, wn.lerp(Vector3.UP, 0.72).normalized(), rng_s, 1.2, "karst", push_inst)

	stats["species_placed"] = species_seen.size()

	# Emit MultiMeshInstance3D batches
	for bkey: String in buckets.keys():
		var B: Dictionary = buckets[bkey]
		var xfs: Array = B["xfs"]
		if xfs.is_empty():
			continue
		var cols: Array = B["cols"]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = B["mesh"]
		mm.instance_count = xfs.size()
		for i in range(xfs.size()):
			mm.set_instance_transform(i, xfs[i])
			mm.set_instance_color(i, cols[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = bkey
		mmi.multimesh = mm
		mmi.material_override = B["mat"]
		mmi.visibility_range_end = float(B["r_end"])
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bool(B["shadow"]) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)
		stats["multimesh_nodes"] = int(stats["multimesh_nodes"]) + 1


func _spawn_plant(sp_key: String, pos: Vector3, up_dir: Vector3, rng: KRand.Stream, h_mult: float, ecotone: String, push_fn: Callable) -> void:
	if not SPECIES.has(sp_key):
		return
	var sp: Dictionary = SPECIES[sp_key]
	var tier := str(sp["tier"])
	var h_rng: Array = sp["h"]
	var cr_rng: Array = sp["cr"]

	# Roll all 6 growth stages across trees (and juvenile/mature/ancient on undergrowth)
	var stage := "mature"
	var stage_scale := 1.0
	var u_st := rng.next()
	if tier == "tree":
		if u_st < 0.08:
			stage = "seedling"; stage_scale = 0.22
		elif u_st < 0.20:
			stage = "sapling"; stage_scale = 0.42
		elif u_st < 0.40:
			stage = "juvenile"; stage_scale = 0.68
		elif u_st < 0.78:
			stage = "mature"; stage_scale = 1.0
		elif u_st < 0.94:
			stage = "ancient"; stage_scale = 1.26
		else:
			stage = "snag"; stage_scale = 0.92
	else:
		if u_st < 0.16:
			stage = "seedling"; stage_scale = 0.55
		elif u_st < 0.42:
			stage = "juvenile"; stage_scale = 0.80
		elif u_st < 0.86:
			stage = "mature"; stage_scale = 1.0
		else:
			stage = "ancient"; stage_scale = 1.22

	var hh := rng.range_f(float(h_rng[0]), float(h_rng[1])) * stage_scale * h_mult
	var cr := rng.range_f(float(cr_rng[0]), float(cr_rng[1])) * stage_scale * sqrt(h_mult)
	var yaw := rng.range_f(0.0, TAU)

	var y_ax := up_dir.normalized()
	var ref := Vector3.RIGHT if absf(y_ax.dot(Vector3.UP)) > 0.94 else Vector3.UP
	var x_ax := ref.cross(y_ax).normalized()
	var z_ax := y_ax.cross(x_ax).normalized()
	var bas := (Basis(x_ax, y_ax, z_ax) * Basis(Vector3.UP, yaw)).scaled(Vector3(cr, hh, cr))

	var sh := rng.range_f(0.84, 1.14)
	var warm := rng.range_f(0.92, 1.08)
	var col := Color(sh * warm, sh, sh * (2.0 - warm), 1.0)
	push_fn.call(sp_key, stage, ecotone, Transform3D(bas, pos - y_ax * 0.08), col, false)


# ==============================================================================
# 3D BOTANICAL & REEF PROTOTYPE MESH BUILDERS (Unit height 0..1, crown radius ~0.5)
# ==============================================================================

static func _build_botanical_pair(arch: String, sd: int) -> Array:
	var rng := KRand.Stream.new(KRand.mix32(sd))
	var st_b := SurfaceTool.new()
	st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_b := false

	var st_l := SurfaceTool.new()
	st_l.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_l := false

	if arch in ["emergent", "canopy", "umbrella", "banyan_fig", "wind_pine", "mangrove"]:
		has_b = true
		has_l = true
		var r_base := 0.065 if arch in ["emergent", "banyan_fig"] else 0.048
		var buttress := 0.55 if arch in ["emergent", "banyan_fig"] else 0.18
		var fork_y := 0.54 if arch == "emergent" else (0.36 if arch == "banyan_fig" else 0.44)
		var lean := Vector3(rng.range_f(0.08, 0.16), 0.0, 0.0) if arch == "wind_pine" else Vector3(rng.range_f(-0.03, 0.03), 0.0, rng.range_f(-0.03, 0.03))
		_add_limb(st_b, Vector3.ZERO, Vector3(lean.x, fork_y, lean.z), r_base, r_base * 0.68, 7, 4, lean * 0.35, 1.0, 0.72, 0.0, buttress)

		# Prop roots / stilt roots for banyan_fig & mangrove
		if arch in ["banyan_fig", "mangrove"]:
			var n_roots := 6 if arch == "banyan_fig" else 7
			for ri in range(n_roots):
				var ra := float(ri) / float(n_roots) * TAU + rng.range_f(-0.2, 0.2)
				var r_out := 0.28 if arch == "banyan_fig" else 0.22
				var r_top_y := fork_y * (0.88 if arch == "banyan_fig" else 0.58)
				_add_limb(st_b, Vector3(cos(ra) * r_out, -0.02, sin(ra) * r_out), Vector3(cos(ra) * r_base * 0.9, r_top_y, sin(ra) * r_base * 0.9), 0.018, 0.022, 5, 3, Vector3(cos(ra) * 0.04, 0.04, sin(ra) * 0.04), 1.0, 0.85, float(ri))

		# Primary & secondary 3D boughs + cupped 3-card leaf sprays
		var n_boughs := 6 if arch != "wind_pine" else 5
		for bi in range(n_boughs):
			var ba := float(bi) / float(n_boughs) * TAU + rng.range_f(-0.25, 0.25)
			var spread := 0.46 if arch in ["umbrella", "banyan_fig"] else (0.36 if arch == "wind_pine" else 0.40)
			if arch == "wind_pine":
				ba = lerpf(-0.9, 0.9, float(bi) / float(maxi(1, n_boughs - 1)))
			var top_y := rng.range_f(0.76, 0.96) if arch != "umbrella" else rng.range_f(0.84, 0.96)
			var p_fork := Vector3(lean.x, fork_y * rng.range_f(0.86, 1.04), lean.z)
			var p_tip := Vector3(lean.x + cos(ba) * spread, top_y, lean.z + sin(ba) * spread)
			_add_limb(st_b, p_fork, p_tip, r_base * 0.55, r_base * 0.18, 6, 3, Vector3(0.0, 0.06, 0.0), 0.72, 0.22, float(bi) * 1.3)
			_add_leaf_spray(st_l, p_tip, (p_tip - p_fork).normalized(), 0.26, 0.24, 3, 0.52, 0.10, sd + bi * 11)

			# Sub-twigs
			for ti in range(2):
				var sub_a := ba + (-0.48 if ti == 0 else 0.48)
				var p_mid := p_fork.lerp(p_tip, 0.55)
				var p_sub := p_mid + Vector3(cos(sub_a) * 0.19, rng.range_f(0.06, 0.16), sin(sub_a) * 0.19)
				_add_limb(st_b, p_mid, p_sub, r_base * 0.26, r_base * 0.09, 5, 2, Vector3.ZERO, 0.45, 0.05, float(bi + ti) * 2.1)
				_add_leaf_spray(st_l, p_sub, (p_sub - p_mid).normalized(), 0.24, 0.22, 3, 0.56, 0.14, sd + bi * 19 + ti)

		# Crown dome cap spray
		_add_leaf_spray(st_l, Vector3(lean.x, 0.96, lean.z), Vector3(0.08, 1.0, 0.04).normalized(), 0.30, 0.26, 3, 0.60, 0.04, sd + 99)

	elif arch in ["palm_arch", "palm_fan", "tree_fern", "pandan"]:
		has_b = true
		has_l = true
		var lean_x := 0.14 if arch == "palm_arch" else 0.03
		var stem_top := Vector3(lean_x, 0.78 if arch != "pandan" else 0.62, 0.0)
		var r0 := 0.042 if arch != "tree_fern" else 0.055
		_add_limb(st_b, Vector3.ZERO, stem_top, r0, r0 * 0.65, 6, 5, Vector3(lean_x * 0.4, 0.0, 0.0), 1.0, 0.35, 0.0, 0.12)
		if arch == "pandan":
			for ri in range(5):
				var ra := float(ri) / 5.0 * TAU
				_add_limb(st_b, Vector3(cos(ra) * 0.18, 0.0, sin(ra) * 0.18), Vector3(0.0, 0.26, 0.0), 0.016, 0.020, 4, 2, Vector3.ZERO, 1.0, 0.8, float(ri))
		var n_fronds := 11 if arch in ["palm_arch", "palm_fan"] else 9
		for fi in range(n_fronds):
			var fa := float(fi) / float(n_fronds) * TAU + (fi % 2) * 0.18
			var pitch := 0.32 if (fi % 2 == 0) else 0.62
			_add_arched_frond(st_l, stem_top, fa, pitch, 0.48, 0.16 if arch != "palm_fan" else 0.26, fi)

	elif arch == "bamboo":
		has_b = true
		has_l = true
		var n_culms := 6
		for ci in range(n_culms):
			var ca := float(ci) / float(n_culms) * TAU + rng.range_f(-0.2, 0.2)
			var base_p := Vector3(cos(ca) * 0.08, 0.0, sin(ca) * 0.08)
			var tip_p := Vector3(cos(ca) * 0.38, rng.range_f(0.82, 1.0), sin(ca) * 0.38)
			_add_limb(st_b, base_p, tip_p, 0.016, 0.006, 5, 5, Vector3(cos(ca) * -0.06, 0.12, sin(ca) * -0.06), 1.0, 0.08, float(ci) * 1.4)
			for ni: float in [0.55, 0.78, 0.96]:
				var np := base_p.lerp(tip_p, ni)
				_add_leaf_spray(st_l, np, Vector3(cos(ca), 0.25, sin(ca)).normalized(), 0.20, 0.20, 2, 0.48, 0.28, sd + ci * 7 + int(ni * 10.0))

	elif arch == "shrub":
		has_b = true
		has_l = true
		for si in range(4):
			var sa := float(si) / 4.0 * TAU + 0.3
			var tip := Vector3(cos(sa) * 0.30, rng.range_f(0.58, 0.84), sin(sa) * 0.30)
			_add_limb(st_b, Vector3.ZERO, tip, 0.032, 0.012, 5, 2, Vector3.ZERO, 1.0, 0.2, float(si))
			_add_leaf_spray(st_l, tip, Vector3(cos(sa), 0.65, sin(sa)).normalized(), 0.32, 0.30, 3, 0.58, 0.10, sd + si * 13)

	elif arch in ["rosette", "tuft", "lotus"]:
		has_l = true
		var n_fr := 8 if arch == "rosette" else (5 if arch == "lotus" else 7)
		for fi in range(n_fr):
			var fa := float(fi) / float(n_fr) * TAU + (fi % 2) * 0.22
			var pitch := 0.14 if arch == "lotus" else (0.48 if arch == "rosette" else 0.78)
			_add_arched_frond(st_l, Vector3(0.0, 0.04, 0.0), fa, pitch, 0.46, 0.22 if arch != "tuft" else 0.16, fi)

	var bm: ArrayMesh = null
	if has_b:
		st_b.generate_normals()
		bm = st_b.commit()
	var lm: ArrayMesh = null
	if has_l:
		st_l.generate_normals()
		lm = st_l.commit()
	return [bm, lm]


static func _build_snag_mesh(sd: int) -> ArrayMesh:
	var rng := KRand.Stream.new(KRand.mix32(sd))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_limb(st, Vector3.ZERO, Vector3(0.04, 0.72, -0.02), 0.062, 0.028, 6, 4, Vector3(0.03, 0.0, 0.0), 1.0, 0.7, 0.0, 0.35)
	for bi in range(3):
		var ba := float(bi) / 3.0 * TAU + rng.range_f(-0.3, 0.3)
		var y0 := 0.38 + float(bi) * 0.14
		_add_limb(st, Vector3(0.02, y0, 0.0), Vector3(cos(ba) * 0.24, y0 + 0.14, sin(ba) * 0.24), 0.028, 0.010, 5, 2, Vector3.ZERO, 0.7, 0.4, float(bi))
	# Fallen nurse-log segment at snag base
	_add_limb(st, Vector3(-0.26, 0.03, 0.12), Vector3(0.28, 0.04, -0.10), 0.038, 0.026, 5, 2, Vector3.ZERO, 1.0, 1.0, 0.0)
	st.generate_normals()
	return st.commit()


static func _build_reef_mesh(arch: String, sd: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if arch == "coral_table":
		# Stalk + 2 tiered fluted Acropora table plates
		_add_limb(st, Vector3.ZERO, Vector3(0.0, 0.65, 0.0), 0.10, 0.07, 7, 2, Vector3.ZERO, 1.0, 1.0, 0.0, 0.25)
		for tier_i in range(2):
			var ty := 0.55 + float(tier_i) * 0.32
			var tr := 0.48 - float(tier_i) * 0.12
			var n_seg := 16
			for s in range(n_seg):
				var a0 := float(s) / float(n_seg) * TAU
				var a1 := float(s + 1) / float(n_seg) * TAU
				var r0 := tr * (1.0 + 0.12 * sin(a0 * 7.0 + float(sd)))
				var r1 := tr * (1.0 + 0.12 * sin(a1 * 7.0 + float(sd)))
				var c_top := Vector3(0.0, ty + 0.07, 0.0)
				var p0 := Vector3(cos(a0) * r0, ty, sin(a0) * r0)
				var p1 := Vector3(cos(a1) * r1, ty, sin(a1) * r1)
				st.set_color(Color.WHITE); st.set_uv(Vector2(1.0, 0.92)); st.add_vertex(c_top)
				st.set_color(Color.WHITE); st.set_uv(Vector2(1.0, 0.85)); st.add_vertex(p1)
				st.set_color(Color.WHITE); st.set_uv(Vector2(1.0, 0.85)); st.add_vertex(p0)
	else:
		# Brain-coral fluted dome (`nu=16, nv=8`)
		var nu := 16
		var nv := 8
		for j in range(nv):
			var v0 := float(j) / float(nv) * PI * 0.5
			var v1 := float(j + 1) / float(nv) * PI * 0.5
			for i in range(nu):
				var u0 := float(i) / float(nu) * TAU
				var u1 := float(i + 1) / float(nu) * TAU
				var pt := func(u: float, v: float) -> Vector3:
					var rip := 1.0 + 0.08 * sin(u * 6.0 + v * 5.0)
					var rr := cos(v) * 0.48 * rip
					return Vector3(cos(u) * rr, sin(v) * 0.88 * rip, sin(u) * rr)
				var p00: Vector3 = pt.call(u0, v0)
				var p10: Vector3 = pt.call(u1, v0)
				var p11: Vector3 = pt.call(u1, v1)
				var p01: Vector3 = pt.call(u0, v1)
				st.set_color(Color.WHITE); st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(p00)
				st.set_color(Color.WHITE); st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(p11)
				st.set_color(Color.WHITE); st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(p10)
				st.set_color(Color.WHITE); st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(p00)
				st.set_color(Color.WHITE); st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(p01)
				st.set_color(Color.WHITE); st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(p11)
	st.generate_normals()
	return st.commit()


static func _add_limb(
		st: SurfaceTool, p0: Vector3, p1: Vector3, r0: float, r1: float,
		sides: int, segs: int, bow: Vector3, stiff0: float, stiff1: float, phase: float,
		buttress := 0.0) -> void:
	var dir_main := p1 - p0
	var len_m := maxf(dir_main.length(), 1e-4)
	var axis := dir_main / len_m
	var ref := Vector3.RIGHT if absf(axis.y) > 0.92 else Vector3.UP
	var u := axis.cross(ref).normalized()
	var v := axis.cross(u).normalized()

	var rings: Array = []
	var uvs_y: Array[float] = []
	var stiffs: Array[float] = []
	var shades: Array[float] = []
	for i in range(segs + 1):
		var t := float(i) / float(segs)
		var ctr := p0.lerp(p1, t) + bow * (4.0 * t * (1.0 - t))
		var rad := lerpf(r0, r1, pow(t, 0.82))
		var ring: Array[Vector3] = []
		for s in range(sides):
			var ang := TAU * float(s) / float(sides)
			var fl := 1.0
			if buttress > 0.01 and t < 0.38:
				var bt := 1.0 - t / 0.38
				fl += buttress * bt * bt * maxf(0.0, cos(ang * 5.0))
			ring.append(ctr + (u * cos(ang) + v * sin(ang)) * (rad * fl))
		rings.append(ring)
		uvs_y.append(t * len_m * 2.2)
		stiffs.append(lerpf(stiff0, stiff1, t))
		shades.append(lerpf(0.72, 1.0, smoothstep(0.0, 0.45, t)))

	for i in range(segs):
		var ra: Array = rings[i]
		var rb: Array = rings[i + 1]
		var c0 := Color(shades[i], shades[i], shades[i], 1.0)
		var c1 := Color(shades[i + 1], shades[i + 1], shades[i + 1], 1.0)
		for s in range(sides):
			var ns := (s + 1) % sides
			var u0 := float(s) / float(sides) * 2.0
			var u1 := float(s + 1) / float(sides) * 2.0
			var p00: Vector3 = ra[s]
			var p10: Vector3 = ra[ns]
			var p01: Vector3 = rb[s]
			var p11: Vector3 = rb[ns]
			st.set_color(c0); st.set_uv(Vector2(u0, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], phase)); st.add_vertex(p00)
			st.set_color(c1); st.set_uv(Vector2(u1, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], phase)); st.add_vertex(p11)
			st.set_color(c0); st.set_uv(Vector2(u1, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], phase)); st.add_vertex(p10)
			st.set_color(c0); st.set_uv(Vector2(u0, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], phase)); st.add_vertex(p00)
			st.set_color(c1); st.set_uv(Vector2(u0, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], phase)); st.add_vertex(p01)
			st.set_color(c1); st.set_uv(Vector2(u1, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], phase)); st.add_vertex(p11)


static func _add_leaf_spray(
		st: SurfaceTool, pivot: Vector3, out_dir: Vector3, card_w: float, card_h: float,
		n_cards: int, spread_rad: float, droop: float, seed_i: int) -> void:
	var dir := (out_dir.normalized() + Vector3(0.0, -droop, 0.0)).normalized()
	var sky_bias := Vector3.UP
	var face_n := sky_bias - dir * sky_bias.dot(dir)
	if face_n.length_squared() < 1e-5:
		face_n = Vector3.RIGHT - dir * dir.x
	face_n = face_n.normalized()
	var side_x := dir.cross(face_n).normalized()
	var basis := Basis(side_x, dir, face_n)

	for k in range(n_cards):
		var f := 0.0 if n_cards == 1 else (float(k) / float(n_cards - 1) - 0.5) * 2.0
		var fan_a := -f * spread_rad
		var cup_a := 0.24 * (-1.0 if (k % 2 == 1) else 1.0)
		var roll_a := (fmod(float(abs(seed_i) * 17 + k * 31) * 0.137, 1.0) - 0.5) * 0.35
		var c_bas := basis * Basis(Vector3.FORWARD, fan_a) * Basis(Vector3.RIGHT, cup_a) * Basis(Vector3.UP, roll_a)
		var hw := card_w * 0.5
		var bend := card_h * 0.22
		var pb0 := pivot + c_bas * Vector3(-hw, 0.0, 0.0)
		var pb1 := pivot + c_bas * Vector3(hw, 0.0, 0.0)
		var pm0 := pivot + c_bas * Vector3(-hw * 1.05, 0.52 * card_h, bend * 0.35)
		var pm1 := pivot + c_bas * Vector3(hw * 1.05, 0.52 * card_h, bend * 0.35)
		var pt0 := pivot + c_bas * Vector3(-hw * 0.80, card_h, bend)
		var pt1 := pivot + c_bas * Vector3(hw * 0.80, card_h, bend)
		var c_in := Color(0.84, 0.84, 0.84, 1.0)
		var c_out := Color(1.04, 1.04, 1.0, 1.0)
		st.set_color(c_in); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(pb0)
		st.set_color(c_out); st.set_uv(Vector2(1.0, 0.5)); st.add_vertex(pm1)
		st.set_color(c_in); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(pb1)
		st.set_color(c_in); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(pb0)
		st.set_color(c_out); st.set_uv(Vector2(0.0, 0.5)); st.add_vertex(pm0)
		st.set_color(c_out); st.set_uv(Vector2(1.0, 0.5)); st.add_vertex(pm1)

		st.set_color(c_out); st.set_uv(Vector2(0.0, 0.5)); st.add_vertex(pm0)
		st.set_color(c_out); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(pt1)
		st.set_color(c_out); st.set_uv(Vector2(1.0, 0.5)); st.add_vertex(pm1)
		st.set_color(c_out); st.set_uv(Vector2(0.0, 0.5)); st.add_vertex(pm0)
		st.set_color(c_out); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(pt0)
		st.set_color(c_out); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(pt1)


## 3D V-ribbed arched palm/fern/rosette frond (twin dihedral panels along arched spine — zero flat billboard cards!)
static func _add_arched_frond(st: SurfaceTool, origin: Vector3, az: float, pitch: float, length_m: float, width_m: float, idx: int) -> void:
	var fwd := Vector3(cos(az), 0.0, sin(az))
	var side := Vector3(-sin(az), 0.0, cos(az))
	var segs := 4
	for s in range(segs):
		var t0 := float(s) / float(segs)
		var t1 := float(s + 1) / float(segs)
		var p_sp := func(t: float) -> Vector3:
			var reach := t * length_m * cos(pitch * 0.55)
			var rise := sin(pitch) * length_m * t - 0.34 * length_m * t * t
			return origin + fwd * reach + Vector3(0.0, rise, 0.0)
		var w_fn := func(t: float) -> float:
			return width_m * 0.5 * sin(clampf(t * 0.88 + 0.10, 0.05, 0.98) * PI)
		var c0: Vector3 = p_sp.call(t0)
		var c1: Vector3 = p_sp.call(t1)
		var w0: float = w_fn.call(t0)
		var w1: float = w_fn.call(t1)
		var v_lift0 := w0 * 0.24
		var v_lift1 := w1 * 0.24
		var col0 := Color(lerpf(0.82, 1.05, t0), lerpf(0.84, 1.05, t0), 0.96, 1.0)
		var col1 := Color(lerpf(0.82, 1.05, t1), lerpf(0.84, 1.05, t1), 0.96, 1.0)
		for wing: float in [-1.0, 1.0]:
			var e0 := c0 + side * (wing * w0) + Vector3(0.0, v_lift0 + 0.01 * float(idx % 3), 0.0)
			var e1 := c1 + side * (wing * w1) + Vector3(0.0, v_lift1, 0.0)
			var u_mid := 0.5
			var u_edg := 0.0 if wing < 0.0 else 1.0
			st.set_color(col0); st.set_uv(Vector2(u_mid, t0)); st.add_vertex(c0)
			st.set_color(col1); st.set_uv(Vector2(u_edg, t1)); st.add_vertex(e1)
			st.set_color(col0); st.set_uv(Vector2(u_edg, t0)); st.add_vertex(e0)
			st.set_color(col0); st.set_uv(Vector2(u_mid, t0)); st.add_vertex(c0)
			st.set_color(col1); st.set_uv(Vector2(u_mid, t1)); st.add_vertex(c1)
			st.set_color(col1); st.set_uv(Vector2(u_edg, t1)); st.add_vertex(e1)
