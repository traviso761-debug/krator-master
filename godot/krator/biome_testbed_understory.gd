# Biome Testbed 5-Stage Tree Growth Cohorts, Far-Canopy Continuation & Multi-Tier Understory (`godot/krator/biome_testbed_understory.gd`).
# Implements:
#   1. Explicit 5-stage tree age/size structure (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`) across 5 botanical
#      guilds (`broadleaf`, `conifer`, `acacia`, `palm`, `subalpine_gnarled`), weighted ecologically by `stand_mode`:
#        - `climax`: closed-canopy stands dominated by tall mature & veteran crowns, with fewer young seedlings/saplings
#          restricted to light gaps, riverbanks, and slope openings (`young_ratio ~ 0.08..0.22`).
#        - `open`: savannas, open woodlands, treelines & riparian corridors with active multi-age recruitment across all
#          5 stages (`young_ratio ~ 0.44..0.62`, seedlings & saplings clustering around seed-parent elders).
#        - `sparse_margin`: stunted pioneer/krummholz cohorts in sheltered microsites.
#        - `treeless`: 0 trees on glacial ice, active volcanic cones, boiling sinter, and salt pans.
#   2. Mid-LOD `FarTrees` continuation (240..1350 m) across `far_terrain` so forested stations never end in a square tile edge.
#   3. Dense MultiMesh 3D understory (`fern`, `shrub`, `bamboo`, `cushion`, `log`, `forb`) within 185 m of the camera.
extends Node3D

const KRand := preload("res://tests/rand/krand.gd")
const BARK_SHADER := preload("res://shaders/bark.gdshader")
const FOLIAGE_SHADER := preload("res://shaders/foliage.gdshader")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")
const LandformsScript := preload("res://krator/biome_testbed_landforms.gd")

const TEX_DIR := "res://data/catch-bowl/tex/"
const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]
const GUILDS := ["broadleaf", "rainforest", "conifer", "acacia", "palm", "subalpine_gnarled"]
const UNDER_TYPES := ["fern", "shrub", "bamboo", "cushion", "log", "forb", "banana", "bromeliad"]

const GUILD_CFG := {
	"broadleaf": {
		"bark": "bark_monsoon.webp", "leaf": "leaf_canopy.webp",
		"bcol": Color(0.46, 0.40, 0.33), "lcol": Color(0.32, 0.50, 0.25),
		"heights": {"seedling": [0.45, 0.92], "sapling": [1.4, 2.9], "juvenile": [3.8, 7.6], "mature": [9.5, 16.8], "veteran": [16.5, 25.5]},
		"crowns":  {"seedling": [0.35, 0.70], "sapling": [0.9, 1.8], "juvenile": [2.0, 3.8], "mature": [7.0, 12.5], "veteran": [12.0, 19.5]},
	},
	"rainforest": {
		"bark": "bark_monsoon.webp", "leaf": "leaf_fig.webp",
		"bcol": Color(0.44, 0.38, 0.31), "lcol": Color(0.26, 0.52, 0.22),
		"heights": {"seedling": [0.55, 1.15], "sapling": [1.8, 3.6], "juvenile": [4.8, 9.8], "mature": [12.5, 22.0], "veteran": [21.0, 34.0]},
		"crowns":  {"seedling": [0.45, 0.85], "sapling": [1.2, 2.4], "juvenile": [2.8, 5.2], "mature": [9.5, 16.5], "veteran": [15.5, 25.0]},
	},
	"conifer": {
		"bark": "bark_incense.webp", "leaf": "leaf_needle.webp",
		"bcol": Color(0.48, 0.37, 0.30), "lcol": Color(0.24, 0.42, 0.23),
		"heights": {"seedling": [0.40, 0.88], "sapling": [1.3, 2.8], "juvenile": [3.6, 7.4], "mature": [9.0, 17.5], "veteran": [16.0, 26.0]},
		"crowns":  {"seedling": [0.30, 0.62], "sapling": [0.75, 1.5], "juvenile": [1.6, 3.0], "mature": [4.2, 7.4], "veteran": [6.5, 10.8]},
	},
	"acacia": {
		"bark": "bark_acacia.webp", "leaf": "leaf_acacia.webp",
		"bcol": Color(0.50, 0.42, 0.33), "lcol": Color(0.40, 0.54, 0.27),
		"heights": {"seedling": [0.42, 0.86], "sapling": [1.2, 2.6], "juvenile": [3.2, 6.4], "mature": [7.8, 14.2], "veteran": [13.0, 19.5]},
		"crowns":  {"seedling": [0.38, 0.75], "sapling": [1.1, 2.2], "juvenile": [2.8, 5.2], "mature": [8.5, 15.5], "veteran": [13.5, 21.0]},
	},
	"palm": {
		"bark": "bark_palm.webp", "leaf": "leaf_palm.webp",
		"bcol": Color(0.58, 0.52, 0.44), "lcol": Color(0.36, 0.56, 0.27),
		"heights": {"seedling": [0.50, 1.05], "sapling": [1.5, 3.1], "juvenile": [3.8, 7.5], "mature": [8.5, 15.5], "veteran": [14.5, 22.0]},
		"crowns":  {"seedling": [0.55, 1.10], "sapling": [1.4, 2.6], "juvenile": [2.8, 4.6], "mature": [5.2, 8.4], "veteran": [7.2, 10.8]},
	},
	"subalpine_gnarled": {
		"bark": "bark_desert.webp", "leaf": "leaf_needle.webp",
		"bcol": Color(0.50, 0.42, 0.36), "lcol": Color(0.30, 0.46, 0.26),
		"heights": {"seedling": [0.35, 0.75], "sapling": [1.0, 2.2], "juvenile": [2.5, 5.2], "mature": [5.8, 11.2], "veteran": [9.5, 15.5]},
		"crowns":  {"seedling": [0.35, 0.72], "sapling": [0.95, 1.9], "juvenile": [2.0, 3.8], "mature": [4.8, 8.8], "veteran": [7.8, 13.0]},
	},
}

var sampler: RefCounted
var cam: Camera3D
var trees_enabled := true
var understory_enabled := true

var _tex_cache := {}
var _proto_ready := false
var _cohort_root: Node3D
var _under_root: Node3D
var _cohort_mmis := {}   # key: "<guild>_<stage>_bark" / "_leaf" and "<guild>_far_bark" / "_leaf"
var _under_mmis := {}    # key: "<type>_bark" / "_leaf"

var _last_under_cam := Vector3(1e12, 1e12, 1e12)
var _under_task_id := -1
var _under_pending := {}
var _under_mutex := Mutex.new()
var cohort_counts := {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0, "total": 0, "young_ratio": 0.0, "far": 0}
var understory_counts := {"fern": 0, "shrub": 0, "bamboo": 0, "cushion": 0, "log": 0, "forb": 0, "banana": 0, "bromeliad": 0, "total": 0}


func _ready() -> void:
	_cohort_root = Node3D.new()
	_cohort_root.name = "TreeCohorts"
	add_child(_cohort_root)
	_under_root = Node3D.new()
	_under_root.name = "Understory"
	add_child(_under_root)
	_ensure_prototypes()


func _exit_tree() -> void:
	if _under_task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_under_task_id)
		_under_task_id = -1


func set_trees_visible(v: bool) -> void:
	trees_enabled = v
	if _cohort_root != null:
		_cohort_root.visible = v


func set_understory_visible(v: bool) -> void:
	understory_enabled = v
	if _under_root != null:
		_under_root.visible = v


func bind(smp: RefCounted, c: Camera3D) -> void:
	if _under_task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_under_task_id)
		_under_task_id = -1
	_under_pending.clear()
	_ensure_prototypes()
	sampler = smp
	cam = c
	_apply_biome_theme(str(smp.get("biome_id")) if smp != null else "")
	_last_under_cam = Vector3(1e12, 1e12, 1e12)
	var focus := c.global_position if c != null else Vector3.ZERO
	_rebuild_tree_cohorts(focus)
	rebuild_understory_now(focus)


func _ext_tex(abs_or_res: String, role: String) -> Texture2D:
	var key := "ext|" + abs_or_res + "|" + role
	if _tex_cache.has(key):
		return _tex_cache[key]
	var t := KratorCook.texture_file(abs_or_res, role)
	_tex_cache[key] = t
	return t


func _apply_biome_theme(bid: String) -> void:
	var is_xa := (bid == "xanadu")
	var repo := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	var dk := 0.90 if is_xa else 0.0
	var cb := Vector4(0.18, 0.96, 0.50, 0.24) if is_xa else Vector4(0.0, 1.0, 1.0, 0.0)
	var seen := {}
	for dict_v: Dictionary in [_cohort_mmis, _under_mmis]:
		for k: String in dict_v.keys():
			var mmi: MultiMeshInstance3D = dict_v[k]
			if mmi == null or not (mmi.material_override is ShaderMaterial):
				continue
			var sm := mmi.material_override as ShaderMaterial
			var mid := sm.get_instance_id()
			if seen.has(mid):
				continue
			seen[mid] = true
			sm.set_shader_parameter("dream_k", dk)
			if sm.shader == FOLIAGE_SHADER:
				sm.set_shader_parameter("crown_b", cb)
	# Xanadu's subalpine conifer belt (`ranges`) grows banded petrified-agate pines (`agatepine`, NOTES.md) and whorled broadleaf bark
	for pair_cfg: Array in [
		["conifer", "bark1.albedo.webp", "wood.petrified/normal.jpg", "wood.petrified/roughness.png", Color(0.78, 0.72, 0.68)],
		["broadleaf", "bark2.albedo.webp", "bark.whorled/normal.jpg", "bark.whorled/roughness.png", Color(0.56, 0.50, 0.44)],
	]:
		var gname := str(pair_cfg[0])
		var mmi_b: MultiMeshInstance3D = _cohort_mmis.get(gname + "_mature_bark")
		if mmi_b == null or not (mmi_b.material_override is ShaderMaterial):
			continue
		var smb := mmi_b.material_override as ShaderMaterial
		if is_xa:
			var at := _ext_tex(repo + "/biomes/xanadu/tex/" + str(pair_cfg[1]), "albedo")
			var nt := _ext_tex(repo + "/core/materials/library/" + str(pair_cfg[2]), "normal")
			var rt := _ext_tex(repo + "/core/materials/library/" + str(pair_cfg[3]), "data")
			if at != null:
				smb.set_shader_parameter("albedo_tex", at)
				smb.set_shader_parameter("has_tex", true)
				smb.set_shader_parameter("colour", _srgb_to_lin_vec3(pair_cfg[4] as Color) * 1.18)
			if nt != null:
				smb.set_shader_parameter("normal_tex", nt)
				smb.set_shader_parameter("has_normal", true)
			if rt != null:
				smb.set_shader_parameter("rough_tex", rt)
				smb.set_shader_parameter("has_rough", true)
		else:
			var gcfg: Dictionary = GUILD_CFG[gname]
			var def_tx := _tex(str(gcfg["bark"]))
			smb.set_shader_parameter("albedo_tex", def_tx)
			smb.set_shader_parameter("has_tex", def_tx != null)
			smb.set_shader_parameter("colour", _srgb_to_lin_vec3(gcfg["bcol"] as Color) * 1.14)
			smb.set_shader_parameter("has_normal", false)
			smb.set_shader_parameter("has_rough", false)


func _process(_dt: float) -> void:
	if sampler == null or cam == null or not understory_enabled:
		return
	if _under_task_id >= 0 and WorkerThreadPool.is_task_completed(_under_task_id):
		WorkerThreadPool.wait_for_task_completion(_under_task_id)
		_under_task_id = -1
		_under_mutex.lock()
		var done_u := _under_pending
		_under_pending = {}
		_under_mutex.unlock()
		if not done_u.is_empty():
			_apply_understory_result(done_u)
	if _under_task_id >= 0:
		return
	var p := cam.global_position
	# Wide 340 m station understory only needs an async background refresh if camera flies > 140 m (zero main-thread hitches!)
	if Vector2(p.x - _last_under_cam.x, p.z - _last_under_cam.z).length_squared() >= 19600.0:
		_last_under_cam = p
		var smp_ref := sampler
		var cam_copy := p
		_under_task_id = WorkerThreadPool.add_task(func() -> void:
			var res := _compute_understory_buffers(smp_ref, cam_copy)
			_under_mutex.lock()
			_under_pending = res
			_under_mutex.unlock()
		)


func _clear_mmi_dict(d: Dictionary) -> void:
	for k: String in d:
		var mmi: MultiMeshInstance3D = d[k]
		if mmi != null and mmi.multimesh != null:
			mmi.multimesh.instance_count = 0
			mmi.visible = false


# ==============================================================================
# 1. MULTI-STAGE TREE COHORTS + FAR-TERRAIN CANOPY CONTINUATION
# ==============================================================================

func _rebuild_tree_cohorts(center_pos: Vector3) -> void:
	_clear_mmi_dict(_cohort_mmis)
	cohort_counts = {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0, "total": 0, "young_ratio": 0.0, "far": 0}
	if sampler == null:
		return
	var stand: String = str(sampler.get("stand_mode"))
	var guild: String = str(sampler.get("tree_guild"))
	var bid_c: String = str(sampler.get("biome_id"))
	if guild == "broadleaf" and bid_c in ["hyperjungle", "eastabyss", "ringisles", "throne"]:
		guild = "rainforest"
	if stand == "treeless" or guild == "none" or not GUILD_CFG.has(guild):
		return

	var gcfg: Dictionary = GUILD_CFG[guild]
	var h_map: Dictionary = gcfg["heights"]
	var cr_map: Dictionary = gcfg["crowns"]
	var stature_k := 0.66 if stand == "sparse_margin" else 1.0

	var bufs := {}
	for stg: String in STAGES:
		bufs[stg] = PackedFloat32Array()
	var far_buf := PackedFloat32Array()

	# Pass A: Place Mature & Veteran canopy trees across station region (-270..+270 around center) and record seed-parent crowns
	var seed_parents := PackedVector3Array() # (wx, wz, crown_r)
	var existing: PackedVector3Array = sampler.get("existing_crowns")
	for ec: Vector3 in existing:
		seed_parents.append(ec)

	# Native-flora preservation: when a station already has rich exported HTML canopy (Carboniferous lycopods in eastabyss,
	# alien acacias/carrot/bell trees in rift, lotus-trumpets in xanadu, canyon maples in ebadlands), NEVER crowd out the
	# native exported flora inside the 480 m core box! Instead, place multi-stage cohorts in the outer transition belt
	# around the core box (so FarTerrain seamlessly continues the stand and ecological cohort structure stays intact!).
	# bid_c: the biome id read at the top (two merged changes each declared it here: a parse error, 2026-12-08)
	var sid_c: String = str(sampler.get("station_id")) if sampler.get("station_id") != null else ""
	var mvg_active := (bid_c in ["godthrone", "copperglacier", "firebliss"] and OS.get_environment("KRATOR_MVG_PASS") != "0")
	if mvg_active and (bid_c in ["godthrone", "copperglacier"] or (bid_c == "firebliss" and sid_c == "mons")):
		# Airless Godthrone (`0.09..0.82 atm`, PLAN.md §1/§5: zero trees!), Copper Glacier, and 5,485 m Firebliss Mons crater are strictly treeless!
		return
	var gv_active := (bid_c == "galvanic" and OS.get_environment("KRATOR_GV_PASS") != "0")
	if gv_active:
		# Galvanic pH 2-4 battery flats use bespoke electro-trophic towers & high-margin savanna kin (`gv_electro_flora.gd`)!
		return
	if bid_c in ["loom-chasms", "siphon-pits", "slabfields"] and OS.get_environment("KRATOR_TB_PASS") != "0":
		# Tectonic Basin biomes are 100% treeless native xeno-ecology (+ introduced Yuni orchard/windbreak trees placed by `tb_region_look.gd`)!
		return
	if bid_c in ["bowl-sedesert", "ebadlands", "eastabyss"] and OS.get_environment("KRATOR_AE_PASS") != "0":
		# Arid East biomes (`bowl-sedesert`, `ebadlands`, `eastabyss`) use bespoke 5-stage desert, Great Basin/alpine, and Palaeozoic dense-air flora (`ae_flora.gd` + `ctb_flora.gd`), never generic temperate trees!
		return
	if bid_c in ["geyser", "k-guilin", "northern-hyperjungle", "nwbay", "ringisles", "savage-hyperjungle", "swbay", "throne"] and OS.get_environment("KRATOR_RS_PASS") != "0":
		# Ring Sea, Hyperjungle, Throne & Geyser use 30 bespoke 5-stage 1K-PBR species + 3D Far-Forest Hypertree Giants (`rs_flora.gd` + `rs_materials_and_landforms.gd`)!
		return
	if bid_c in ["nhighlands", "nwlowlands", "shighlands", "swhighlands", "swlowlands"] and OS.get_environment("KRATOR_HL_PASS") != "0":
		# Highlands & Lowlands 5 biomes use 25 bespoke 5-stage 1K-PBR species + FarTerrain cohorts (`hl_flora.gd` + `hl_region_look.gd`)!
		return
	if bid_c == "clivobredos" and OS.get_environment("KRATOR_CB_PASS") != "0":
		# Clivobredos uses bespoke 3 km colonial cliff lungs + 19 5-stage breath-coupled alien & right-handed spiral trees (`cb_lung_flora.gd`)!
		return
	var rr_active := (bid_c == "riftrim" and OS.get_environment("KRATOR_RR_PASS") != "0")
	if rr_active and sid_c in ["barrens", "pass", "hearths"]:
		# South-Rim Black Barrens / 7.5 km Outer Wall Crossing & Winter Hearth Field use bespoke alien beacons (`rr_rim_flora.gd`), never generic Earth pines!
		return
	var lb_active := (bid_c == "labyrinth" and OS.get_environment("KRATOR_LB_PASS") != "0")
	var ct_active := (bid_c == "catch" and OS.get_environment("KRATOR_CT_PASS") != "0")
	var tw_active := (bid_c == "twins" and OS.get_environment("KRATOR_TW_PASS") != "0")
	var bc_active := (bid_c in ["bowl-sedesert", "seouterwall", "stalker-gate"] and OS.get_environment("KRATOR_BC_PASS") != "0")
	if tw_active or (ct_active and sid_c in ["salt-al-ban", "sand-sea", "white-dragon", "gills-candles"]) or (bc_active and bid_c == "bowl-sedesert" and sid_c in ["bowl", "jabal-solta"]):
		return
	var has_native_canopy: bool = bool(sampler.get("has_exported_canopy")) or bid_c == "opalvalley" or rr_active or lb_active or ct_active or bc_active
	var is_xa_ranges := (bid_c == "xanadu" and sid_c == "ranges")
	var core_bx: Vector4 = sampler.get("core_box")
	var station_ctr := Vector2(0.5 * (core_bx.x + core_bx.z), 0.5 * (core_bx.y + core_bx.w))
	var cohort_origin := Vector3(station_ctr.x, center_pos.y, station_ctr.y) if has_native_canopy else center_pos
	var adult_step := 17.5 if stand == "climax" else (22.0 if stand == "open" else 31.0)
	var adult_r := 465.0 if has_native_canopy else 265.0
	var ai0 := int(floor((cohort_origin.x - adult_r) / adult_step))
	var ai1 := int(ceil((cohort_origin.x + adult_r) / adult_step))
	var aj0 := int(floor((cohort_origin.z - adult_r) / adult_step))
	var aj1 := int(ceil((cohort_origin.z + adult_r) / adult_step))

	for j: int in range(aj0, aj1 + 1):
		for i: int in range(ai0, ai1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 101) - 0.5) * 0.82) * adult_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 139) - 0.5) * 0.82) * adult_step
			var d_cam := Vector2(wx - cohort_origin.x, wz - cohort_origin.z).length()
			if d_cam < 12.5 or d_cam > adult_r:
				continue
			if LandformsScript._near_ctb_landmark(bid_c, sid_c, wx, wz):
				continue
			if mvg_active and bid_c == "firebliss" and sid_c == "glen" and Vector2(wx + 1200.0, wz - 925.0).length() < 68.0:
				continue
			if has_native_canopy and bool(sampler.call("in_core_box", wx, wz, -6.0)):
				continue
			var gh: float = float(sampler.call("terrain_h", wx, wz))
			if is_xa_ranges and gh > 5745.0:
				continue
			var wh: float = float(sampler.call("water_h", wx, wz))
			if wh > gh - 0.18:
				continue
			var sl: float = float(sampler.call("slope", wx, wz))
			if sl > 0.29:
				continue
			var moist: float = float(sampler.call("shore_moisture", wx, wz))
			var patch := 0.60 * SamplerScript.vnoise2(wx * 0.018, wz * 0.018, 211) + 0.40 * SamplerScript.vnoise2(wx * 0.048, wz * 0.048, 277)

			# Avoid overlapping exported KratorWorld trees too tightly
			var too_close := false
			for k: int in existing.size():
				var ex_c := existing[k]
				var d2 := (wx - ex_c.x) * (wx - ex_c.x) + (wz - ex_c.y) * (wz - ex_c.y)
				if d2 < maxf(20.0, ex_c.z * ex_c.z * 0.55):
					too_close = true
					break
			if too_close:
				continue

			var p_adult := 0.0
			if stand == "climax":
				p_adult = clampf((0.56 + 0.36 * patch + 0.14 * moist) * (1.0 - smoothstep(0.16, 0.29, sl)), 0.0, 0.88)
			elif stand == "open":
				p_adult = clampf((0.22 + 0.34 * patch + 0.22 * moist) * (1.0 - smoothstep(0.15, 0.29, sl)), 0.0, 0.56)
			else:
				var micro := smoothstep(0.56 - moist * 0.30, 0.78 - moist * 0.20, patch)
				p_adult = clampf((0.20 + 0.32 * moist) * micro * (1.0 - smoothstep(0.14, 0.28, sl)), 0.0, 0.34)

			if SamplerScript.hash01(i, j, 313) > p_adult:
				continue

			var vet_share := 0.38 if stand == "climax" else (0.28 if stand == "open" else 0.22)
			var stg := "veteran" if SamplerScript.hash01(i, j, 349) < vet_share else "mature"
			var hr: Array = h_map[stg]
			var crr: Array = cr_map[stg]
			var u_sz := SamplerScript.hash01(i, j, 389)
			var h_m := lerpf(float(hr[0]), float(hr[1]), u_sz) * stature_k
			var cr_m := lerpf(float(crr[0]), float(crr[1]), u_sz) * stature_k
			var yaw := SamplerScript.hash01(i, j, 421) * TAU
			var tint_v := 0.86 + 0.26 * SamplerScript.hash01(i, j, 457)
			if stg == "veteran":
				tint_v *= 0.93 # deeper old-growth foliage & weathered bark
			var nrm: Vector3 = sampler.call("terrain_normal", wx, wz, 2.2)
			nrm = Vector3(nrm.x * 0.22, 1.0, nrm.z * 0.22).normalized()
			_append_tree_inst(bufs[stg], nrm, yaw, cr_m, h_m, Vector3(wx, gh - 0.12, wz), Color(tint_v, tint_v * (0.97 + 0.06 * u_sz), tint_v, 1.0))
			cohort_counts[stg] = int(cohort_counts[stg]) + 1
			seed_parents.append(Vector3(wx, wz, cr_m * 0.55))

	# Pass B: Place Seedling, Sapling, and Juvenile (pole) cohorts according to stand canopy light & seed-parent proximity!
	var rec_step := 9.2 if stand == "open" else (11.5 if stand == "climax" else 13.5)
	var rec_r := 440.0 if has_native_canopy else 235.0
	var ri0 := int(floor((cohort_origin.x - rec_r) / rec_step))
	var ri1 := int(ceil((cohort_origin.x + rec_r) / rec_step))
	var rj0 := int(floor((cohort_origin.z - rec_r) / rec_step))
	var rj1 := int(ceil((cohort_origin.z + rec_r) / rec_step))

	for j: int in range(rj0, rj1 + 1):
		for i: int in range(ri0, ri1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 503) - 0.5) * 0.86) * rec_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 547) - 0.5) * 0.86) * rec_step
			var d_cam2 := Vector2(wx - cohort_origin.x, wz - cohort_origin.z).length()
			if d_cam2 < 7.5 or d_cam2 > rec_r:
				continue
			if LandformsScript._near_ctb_landmark(bid_c, sid_c, wx, wz):
				continue
			var in_core := has_native_canopy and bool(sampler.call("in_core_box", wx, wz, -6.0))
			if in_core and bid_c != "xanadu":
				continue
			var gh: float = float(sampler.call("terrain_h", wx, wz))
			if is_xa_ranges and gh > 5830.0:
				continue
			var wh: float = float(sampler.call("water_h", wx, wz))
			if wh > gh - 0.10:
				continue
			var sl: float = float(sampler.call("slope", wx, wz))
			if sl > 0.30:
				continue

			# Compute shade from adult crowns + seed dispersal proximity
			var crown_shade: float = float(sampler.call("canopy_cover", wx, wz))
			var nearest_parent_d := 999.0
			var inside_trunk := false
			for k: int in seed_parents.size():
				var sp := seed_parents[k]
				var d := Vector2(wx - sp.x, wz - sp.y).length()
				if d < maxf(1.8, sp.z * 0.32):
					inside_trunk = true
					break
				if d < sp.z * 1.15:
					crown_shade = maxf(crown_shade, 1.0 - d / (sp.z * 1.25))
				if d < nearest_parent_d:
					nearest_parent_d = d
			if inside_trunk:
				continue

			var moist: float = float(sampler.call("shore_moisture", wx, wz))
			var patch := SamplerScript.vnoise2(wx * 0.035, wz * 0.035, 613)
			var slope_k := 1.0 - smoothstep(0.16, 0.30, sl)

			var p_rec := 0.0
			var stg := ""
			var r_stage := SamplerScript.hash01(i, j, 659)

			if stand == "climax":
				# Climax forest ecology: closed canopy strongly suppresses young seedlings & saplings!
				# Saplings/seedlings appear primarily in light gaps (crown_shade < 0.45), riverbanks, and forest margins,
				# while shade-tolerant sub-canopy poles (`juvenile`) outnumber new seedlings under partial shade.
				var light_gap := 1.0 - smoothstep(0.28, 0.62, crown_shade)
				var bank_gap := maxf(light_gap, moist * 0.85)
				p_rec = (0.025 + 0.24 * bank_gap) * (0.65 + 0.55 * patch) * slope_k
				if r_stage < 0.54:
					stg = "juvenile"
				elif r_stage < 0.80:
					stg = "sapling"
					p_rec *= (0.35 + 0.65 * bank_gap)
				else:
					stg = "seedling"
					p_rec *= (0.30 + 0.70 * bank_gap)
			elif stand == "open":
				# Open woodland / savanna / treeline: sunlit floor + seed-parent dispersal halo -> rich recruitment!
				var seed_halo := 1.0 if nearest_parent_d < 42.0 else 0.55
				p_rec = (0.24 + 0.22 * patch + 0.18 * moist) * seed_halo * (1.0 - crown_shade * 0.35) * slope_k
				if r_stage < 0.38:
					stg = "seedling"
				elif r_stage < 0.72:
					stg = "sapling"
				else:
					stg = "juvenile"
			else:
				# Sparse margin (treeline / pumice flank / vent margin / arid rim): stunted recruitment in sheltered pockets
				var shelter := smoothstep(0.50 - moist * 0.30, 0.75 - moist * 0.20, patch)
				p_rec = (0.18 + 0.28 * moist) * shelter * slope_k
				if r_stage < 0.42:
					stg = "seedling"
				elif r_stage < 0.76:
					stg = "sapling"
				else:
					stg = "juvenile"

			if in_core:
				p_rec *= 0.40
			if SamplerScript.hash01(i, j, 701) > p_rec:
				continue

			var hr2: Array = h_map[stg]
			var crr2: Array = cr_map[stg]
			var u2 := SamplerScript.hash01(i, j, 743)
			var h_m2 := lerpf(float(hr2[0]), float(hr2[1]), u2) * stature_k
			var cr_m2 := lerpf(float(crr2[0]), float(crr2[1]), u2) * stature_k
			var yaw2 := SamplerScript.hash01(i, j, 787) * TAU
			# Young seedlings & saplings have slightly brighter, fresher spring-green leaf flush!
			var fresh := 1.10 if stg == "seedling" else (1.05 if stg == "sapling" else 0.98)
			var nrm2: Vector3 = sampler.call("terrain_normal", wx, wz, 1.5)
			nrm2 = Vector3(nrm2.x * 0.30, 1.0, nrm2.z * 0.30).normalized()
			_append_tree_inst(bufs[stg], nrm2, yaw2, cr_m2, h_m2, Vector3(wx, gh - 0.05, wz), Color(fresh * 0.96, fresh * 1.04, fresh * 0.90, 1.0))
			cohort_counts[stg] = int(cohort_counts[stg]) + 1

	# Pass C: Far-Terrain Mid-LOD Canopy Continuation (265..1350 m) so wooded biomes continue across far_terrain!
	var far_step := 30.0 if stand == "climax" else (42.0 if stand == "open" else 64.0)
	var far_r := 1320.0
	var fi0 := int(floor((cohort_origin.x - far_r) / far_step))
	var fi1 := int(ceil((cohort_origin.x + far_r) / far_step))
	var fj0 := int(floor((cohort_origin.z - far_r) / far_step))
	var fj1 := int(ceil((cohort_origin.z + far_r) / far_step))
	var far_n := 0
	var hr_m: Array = h_map["mature"]
	var crr_m: Array = cr_map["mature"]
	var far_min_r := 445.0 if has_native_canopy else 258.0
	for j: int in range(fj0, fj1 + 1):
		for i: int in range(fi0, fi1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 829) - 0.5) * 0.85) * far_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 863) - 0.5) * 0.85) * far_step
			var dist := Vector2(wx - cohort_origin.x, wz - cohort_origin.z).length()
			if dist < far_min_r or dist > far_r:
				continue
			if has_native_canopy and bool(sampler.call("in_core_box", wx, wz, 14.0)):
				continue
			var gh: float = float(sampler.call("terrain_h", wx, wz))
			if is_xa_ranges and gh > 5750.0:
				continue
			var wh: float = float(sampler.call("water_h", wx, wz))
			if wh > gh - 0.25:
				continue
			var sl: float = float(sampler.call("slope", wx, wz))
			if sl > 0.28:
				continue
			var patch := SamplerScript.vnoise2(wx * 0.014, wz * 0.014, 907)
			var p_far := 0.72 if stand == "climax" else (0.36 if stand == "open" else 0.14)
			p_far *= (0.55 + 0.65 * patch) * (1.0 - smoothstep(0.15, 0.28, sl))
			if SamplerScript.hash01(i, j, 941) > p_far:
				continue
			var uf := SamplerScript.hash01(i, j, 971)
			var hf := lerpf(float(hr_m[0]), float(hr_m[1]) * 1.22, uf) * stature_k
			var crf := lerpf(float(crr_m[0]), float(crr_m[1]) * 1.18, uf) * stature_k
			var yawf := SamplerScript.hash01(i, j, 997) * TAU
			var tv := 0.85 + 0.25 * uf
			_append_tree_inst(far_buf, Vector3.UP, yawf, crf, hf, Vector3(wx, gh - 0.20, wz), Color(tv, tv, tv, 1.0))
			far_n += 1

	# Upload cohort MultiMeshes
	var tot := 0
	for stg: String in STAGES:
		var b: PackedFloat32Array = bufs[stg]
		var cnt := int(b.size() / 16)
		tot += cnt
		_upload_pair(guild + "_" + stg, b, cnt)
	_upload_pair(guild + "_far", far_buf, far_n)

	var young := int(cohort_counts["seedling"]) + int(cohort_counts["sapling"])
	cohort_counts["total"] = tot
	cohort_counts["far"] = far_n
	cohort_counts["young_ratio"] = float(young) / float(maxi(tot, 1))
	_cohort_root.visible = trees_enabled


# ==============================================================================
# 2. MULTI-TIER UNDERSTORY SCATTER (0..310 m around camera, smooth distance fade)
# ==============================================================================

func rebuild_understory_now(cam_pos: Vector3) -> void:
	if _under_task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_under_task_id)
		_under_task_id = -1
	_under_pending.clear()
	_last_under_cam = cam_pos
	_clear_mmi_dict(_under_mmis)
	understory_counts = {"fern": 0, "shrub": 0, "bamboo": 0, "cushion": 0, "log": 0, "forb": 0, "banana": 0, "bromeliad": 0, "total": 0}
	if sampler == null or not understory_enabled:
		return
	var res := _compute_understory_buffers(sampler, cam_pos)
	if not res.is_empty():
		_apply_understory_result(res)


func _apply_understory_result(res: Dictionary) -> void:
	var org: Vector3 = res["origin"]
	_under_root.global_position = org
	var bufs: Dictionary = res["bufs"]
	understory_counts = (res["counts"] as Dictionary).duplicate()
	for ut: String in UNDER_TYPES:
		var b: PackedFloat32Array = bufs[ut]
		var cnt := int(b.size() / 16)
		_upload_under_pair(ut, b, cnt)
	_under_root.visible = understory_enabled


static func _compute_understory_buffers(smp: RefCounted, cam_pos: Vector3) -> Dictionary:
	var counts := {"fern": 0, "shrub": 0, "bamboo": 0, "cushion": 0, "log": 0, "forb": 0, "banana": 0, "bromeliad": 0, "total": 0}
	var dens: float = float(smp.get("understory_density"))
	var bufs := {}
	for ut0: String in UNDER_TYPES:
		bufs[ut0] = PackedFloat32Array()
	if dens <= 0.02:
		return {"origin": Vector3.ZERO, "bufs": bufs, "counts": counts}

	var bid: String = str(smp.get("biome_id"))
	var sid_u: String = str(smp.get("station_id")) if smp.get("station_id") != null else ""
	var stand: String = str(smp.get("stand_mode"))
	var mvg_u := (OS.get_environment("KRATOR_MVG_PASS") != "0")
	if (mvg_u and (bid in ["godthrone", "copperglacier"] or (bid == "firebliss" and sid_u == "mons"))) or (bid == "galvanic" and OS.get_environment("KRATOR_GV_PASS") != "0") or (bid in ["loom-chasms", "siphon-pits", "slabfields"] and OS.get_environment("KRATOR_TB_PASS") != "0") or (bid == "clivobredos" and OS.get_environment("KRATOR_CB_PASS") != "0"):
		dens = 0.0
	var rr_active_u := (bid == "riftrim" and OS.get_environment("KRATOR_RR_PASS") != "0")
	var lb_active_u := (bid == "labyrinth" and OS.get_environment("KRATOR_LB_PASS") != "0")
	var ct_active_u := (bid == "catch" and OS.get_environment("KRATOR_CT_PASS") != "0")
	var tw_active_u := (bid == "twins" and OS.get_environment("KRATOR_TW_PASS") != "0")
	var bc_active_u := (bid in ["bowl-sedesert", "seouterwall", "stalker-gate"] and OS.get_environment("KRATOR_BC_PASS") != "0")
	var oh_active_u := (bid in ["oidong", "highrift"] and OS.get_environment("KRATOR_OH_PASS") != "0")
	var ae_active_u := (bid in ["bowl-sedesert", "ebadlands", "eastabyss"] and OS.get_environment("KRATOR_AE_PASS") != "0")
	var rs_active_u := (bid in ["geyser", "k-guilin", "northern-hyperjungle", "nwbay", "ringisles", "savage-hyperjungle", "swbay", "throne"] and OS.get_environment("KRATOR_RS_PASS") != "0")
	var hl_active_u := (bid in ["nhighlands", "nwlowlands", "shighlands", "swhighlands", "swlowlands"] and OS.get_environment("KRATOR_HL_PASS") != "0")
	if tw_active_u or (ct_active_u and sid_u in ["salt-al-ban", "sand-sea", "white-dragon", "gills-candles"]) or (bc_active_u and bid == "bowl-sedesert" and sid_u in ["bowl", "jabal-solta", "erg-kaluts"]) or (ae_active_u and sid_u in ["erg-kaluts", "bowl", "jabal-solta", "waste", "lakes"]) or (rs_active_u and ((bid == "throne" and sid_u in ["caldera-rim", "ash-plume", "lava-delta", "rift-vents"]) or (bid == "geyser" and sid_u in ["ice", "puna"]))) or (hl_active_u and bid == "shighlands" and sid_u in ["fellfield", "ordeal"]):
		dens = 0.0
	elif ae_active_u or rs_active_u or hl_active_u:
		dens *= 0.18
	# When station already has dense exported floor flora (eastabyss, rift, ebadlands, xanadu, opalvalley, riftrim, labyrinth), keep procedural understory subtle so native flora shines!
	if bool(smp.get("has_exported_canopy")) and bid in ["eastabyss", "rift", "ebadlands", "xanadu"]:
		dens *= 0.34
	elif bid in ["opalvalley", "firebliss"] or rr_active_u or lb_active_u or ct_active_u or bc_active_u or oh_active_u:
		dens *= 0.24
	var ox := floorf(cam_pos.x / 16.0) * 16.0
	var oy := floorf(cam_pos.y / 16.0) * 16.0
	var oz := floorf(cam_pos.z / 16.0) * 16.0

	var u_step := 3.8 if dens >= 0.70 else (4.8 if dens >= 0.35 else 6.4)
	var u_rad := 305.0
	var ui0 := int(floor((cam_pos.x - u_rad) / u_step))
	var ui1 := int(ceil((cam_pos.x + u_rad) / u_step))
	var uj0 := int(floor((cam_pos.z - u_rad) / u_step))
	var uj1 := int(ceil((cam_pos.z + u_rad) / u_step))
	var ur2 := u_rad * u_rad

	for j: int in range(uj0, uj1 + 1):
		for i: int in range(ui0, ui1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 1103) - 0.5) * 0.88) * u_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 1151) - 0.5) * 0.88) * u_step
			if (wx - cam_pos.x) * (wx - cam_pos.x) + (wz - cam_pos.z) * (wz - cam_pos.z) > ur2:
				continue
			if LandformsScript._near_ctb_landmark(bid, str(smp.get("station_id")), wx, wz):
				continue
			if (bid == "opalvalley" or rr_active_u or lb_active_u or ct_active_u or bc_active_u or oh_active_u or rs_active_u or hl_active_u) and bool(smp.call("in_core_box", wx, wz, -10.0)):
				continue
			var gh: float = float(smp.call("terrain_h", wx, wz))
			var wh: float = float(smp.call("water_h", wx, wz))
			if wh > gh - 0.06:
				continue
			var sl: float = float(smp.call("slope", wx, wz))
			if sl > 0.35:
				continue
			var moist: float = float(smp.call("shore_moisture", wx, wz))
			var patch := SamplerScript.vnoise2(wx * 0.05, wz * 0.05, 1201)
			var prob := dens * (0.52 + 0.65 * patch + 0.30 * moist) * (1.0 - smoothstep(0.18, 0.35, sl))
			if stand == "treeless":
				prob *= smoothstep(0.55, 0.82, patch + moist * 0.35)
			if SamplerScript.hash01(i, j, 1249) > prob * 0.62:
				continue

			var roll := SamplerScript.hash01(i, j, 1291)
			var ut := ""
			var col := Color(1.0, 1.0, 1.0, 1.0)
			var sc_xz := 1.0
			var sc_y := 1.0
			var u_sz := SamplerScript.hash01(i, j, 1327)

			if stand == "treeless":
				if bid == "copperglacier":
					if sl > 0.06 and patch > 0.62:
						ut = "cushion"
						col = Color(0.52, 0.72, 0.58, 1.0)
						sc_xz = lerpf(0.55, 1.15, u_sz); sc_y = lerpf(0.32, 0.65, u_sz)
				elif bid == "godshearth":
					if moist > 0.15 or roll < 0.58:
						ut = "cushion"
						col = Color(0.95, 0.68, 0.28, 1.0) if roll < 0.4 else Color(0.55, 0.82, 0.44, 1.0)
						sc_xz = lerpf(0.75, 1.55, u_sz); sc_y = lerpf(0.30, 0.62, u_sz)
					else:
						ut = "fern"
						col = Color(0.58, 0.80, 0.42, 1.0)
						sc_xz = lerpf(0.65, 1.20, u_sz); sc_y = lerpf(0.55, 1.05, u_sz)
				elif bid == "godthrone":
					ut = "cushion" if roll < 0.70 else "forb"
					col = Color(0.58, 0.62, 0.44, 1.0)
					sc_xz = lerpf(0.55, 1.15, u_sz); sc_y = lerpf(0.35, 0.72, u_sz)
				else:
					if (bid == "ebadlands" and str(smp.get("station_id")) == "tundra") or bid in ["oidong", "highrift", "seouterwall"]:
						ut = "cushion" if roll < 0.74 else "forb"
						col = Color(0.62, 0.74, 0.48, 1.0)
						sc_xz = lerpf(0.55, 1.15, u_sz); sc_y = lerpf(0.32, 0.66, u_sz)
					else:
						ut = "shrub" if roll < 0.58 else "forb"
						col = Color(0.72, 0.76, 0.60, 1.0)
						sc_xz = lerpf(0.65, 1.35, u_sz); sc_y = lerpf(0.50, 1.05, u_sz)
			elif stand == "climax":
				var is_trop := bid in ["savage-hyperjungle", "northern-hyperjungle", "nwbay", "k-guilin", "swbay", "ringisles", "throne", "geyser", "eastabyss", "catch"]
				if is_trop and roll < 0.14:
					ut = "banana"
					col = Color(0.46, 0.78, 0.34, 1.0)
					sc_xz = lerpf(1.4, 2.8, u_sz); sc_y = lerpf(1.6, 3.4, u_sz)
				elif is_trop and roll < 0.24:
					ut = "bromeliad"
					col = Color(0.92, 0.32, 0.28, 1.0) if u_sz < 0.55 else Color(0.88, 0.56, 0.20, 1.0)
					sc_xz = lerpf(0.85, 1.65, u_sz); sc_y = lerpf(0.75, 1.45, u_sz)
				elif roll < 0.44:
					ut = "fern"
					col = Color(0.48, 0.76, 0.36, 1.0)
					sc_xz = lerpf(1.1, 2.3, u_sz); sc_y = lerpf(0.95, 1.95, u_sz)
				elif roll < 0.64:
					ut = "shrub"
					col = Color(0.46, 0.70, 0.36, 1.0)
					sc_xz = lerpf(1.3, 2.8, u_sz); sc_y = lerpf(1.2, 2.6, u_sz)
				elif roll < 0.80:
					ut = "bamboo"
					col = Color(0.48, 0.74, 0.36, 1.0)
					sc_xz = lerpf(1.2, 2.4, u_sz); sc_y = lerpf(1.8, 3.8, u_sz)
				elif roll < 0.91:
					ut = "log"
					col = Color(0.46, 0.42, 0.34, 1.0)
					sc_xz = lerpf(2.8, 5.4, u_sz); sc_y = lerpf(0.75, 1.35, u_sz)
				else:
					ut = "forb"
					col = Color(0.80, 0.86, 0.70, 1.0)
					sc_xz = lerpf(0.7, 1.4, u_sz); sc_y = lerpf(0.65, 1.25, u_sz)
			else:
				var is_alpine := bid in ["highrift", "riftrim", "seouterwall", "stalker-gate", "godstep"]
				if moist > 0.30 and roll < 0.42:
					ut = "fern" if not (bid in ["bowl-sedesert", "catch"]) else "bamboo"
					col = Color(0.52, 0.76, 0.38, 1.0)
					sc_xz = lerpf(1.0, 2.1, u_sz); sc_y = lerpf(0.9, 2.0, u_sz)
				elif roll < 0.38:
					ut = "shrub"
					col = Color(0.52, 0.68, 0.38, 1.0) if not is_alpine else Color(0.46, 0.60, 0.35, 1.0)
					sc_xz = lerpf(1.1, 2.4, u_sz); sc_y = lerpf(0.95, 2.1, u_sz)
				elif roll < 0.58:
					ut = "cushion" if is_alpine else "forb"
					col = Color(0.56, 0.68, 0.40, 1.0) if is_alpine else Color(0.76, 0.78, 0.56, 1.0)
					sc_xz = lerpf(0.75, 1.65, u_sz); sc_y = lerpf(0.45, 1.15, u_sz)
				elif roll < 0.76:
					ut = "forb" if is_alpine else "fern"
					col = Color(0.78, 0.82, 0.66, 1.0) if is_alpine else Color(0.50, 0.74, 0.38, 1.0)
					sc_xz = lerpf(0.75, 1.55, u_sz); sc_y = lerpf(0.65, 1.45, u_sz)
				elif roll < 0.88 and bid in ["xanadu", "oidong", "catch", "rift"]:
					ut = "bamboo"
					col = Color(0.50, 0.74, 0.36, 1.0)
					sc_xz = lerpf(1.1, 2.2, u_sz); sc_y = lerpf(1.5, 3.2, u_sz)
				elif roll > 0.92:
					ut = "log"
					col = Color(0.50, 0.45, 0.38, 1.0)
					sc_xz = lerpf(2.2, 4.4, u_sz); sc_y = lerpf(0.65, 1.15, u_sz)

			if ut != "":
				var yaw := SamplerScript.hash01(i, j, 1361) * TAU
				var nrm: Vector3 = smp.call("terrain_normal", wx, wz, 1.5)
				var align_k := 0.75 if ut in ["log", "cushion"] else 0.32
				nrm = Vector3(nrm.x * align_k, 1.0, nrm.z * align_k).normalized()
				_append_tree_inst(bufs[ut], nrm, yaw, sc_xz, sc_y, Vector3(wx - ox, gh - oy - 0.04, wz - oz), col)
				counts[ut] = int(counts[ut]) + 1

	var utot := 0
	for ut2: String in UNDER_TYPES:
		utot += int(counts[ut2])
	counts["total"] = utot
	return {"origin": Vector3(ox, oy, oz), "bufs": bufs, "counts": counts}


# ==============================================================================
# 3. PROTOTYPE MESH & MATERIAL BUILDERS (3D Bark Skeletons + Cupped Leaf Sprays)
# ==============================================================================

func _tex(fname: String) -> Texture2D:
	if fname == "":
		return null
	if _tex_cache.has(fname):
		return _tex_cache[fname]
	var path := TEX_DIR + fname
	var img := KratorCook.image_file(path, "albedo", true)
	var tx: Texture2D = ImageTexture.create_from_image(img) if img != null else null
	_tex_cache[fname] = tx
	return tx


static func _srgb_to_lin_vec3(c: Color) -> Vector3:
	var lin := c.srgb_to_linear()
	return Vector3(lin.r, lin.g, lin.b)


func _make_bark_mat(fname: String, tint_srgb: Color, wind_amp: float = 0.022, fade_range: Vector2 = Vector2.ZERO) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = BARK_SHADER
	var tx := _tex(fname)
	mat.set_shader_parameter("has_tex", tx != null)
	if tx != null:
		mat.set_shader_parameter("albedo_tex", tx)
	mat.set_shader_parameter("colour", _srgb_to_lin_vec3(tint_srgb) * 1.14)
	mat.set_shader_parameter("flip_v", true)
	mat.set_shader_parameter("srgb_vcol", true)
	mat.set_shader_parameter("wind_uv2", wind_amp > 0.001)
	mat.set_shader_parameter("wind_a", wind_amp)
	mat.set_shader_parameter("dist_fade", fade_range)
	return mat


func _make_leaf_mat(fname: String, tint_srgb: Color, sway_amp: float = 0.022, fade_range: Vector2 = Vector2.ZERO) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = FOLIAGE_SHADER
	var tx := _tex(fname)
	mat.set_shader_parameter("has_tex", tx != null)
	if tx != null:
		mat.set_shader_parameter("albedo_tex", tx)
	mat.set_shader_parameter("colour", _srgb_to_lin_vec3(tint_srgb) * 1.24)
	# leaf_needle, leaf_fern, and leaf_puya store stem attachment at row 0 (top), so flip_v MUST be false!
	var stem_at_top := fname in ["leaf_needle.webp", "leaf_fern.webp", "leaf_puya.webp"]
	mat.set_shader_parameter("flip_v", not stem_at_top)
	mat.set_shader_parameter("alpha_test", 0.36)
	mat.set_shader_parameter("srgb_vcol", true)
	mat.set_shader_parameter("coupled_tree", sway_amp > 0.001)
	mat.set_shader_parameter("sway_a", sway_amp)
	mat.set_shader_parameter("sway_c", 0.0)
	mat.set_shader_parameter("sway_w", Vector3(0.0, 1.0, 0.0))
	mat.set_shader_parameter("dist_fade", fade_range)
	mat.set_shader_parameter("back_light", 0.28)
	return mat


func _register_mmi(parent: Node3D, dict: Dictionary, key: String, mesh: ArrayMesh, mat: Material, r_end: float, cast_sh: bool) -> void:
	if mesh == null or mesh.get_surface_count() == 0:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = false
	mm.mesh = mesh
	mm.instance_count = 0
	var mmi := MultiMeshInstance3D.new()
	mmi.name = key
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.visibility_range_end = r_end
	mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visible = false
	parent.add_child(mmi)
	dict[key] = mmi


func _upload_pair(prefix: String, buf: PackedFloat32Array, count: int) -> void:
	for suf: String in ["_bark", "_leaf"]:
		var k := prefix + suf
		if _cohort_mmis.has(k):
			var mmi: MultiMeshInstance3D = _cohort_mmis[k]
			mmi.multimesh.instance_count = count
			if count > 0:
				mmi.multimesh.buffer = buf
			mmi.visible = count > 0


func _upload_under_pair(prefix: String, buf: PackedFloat32Array, count: int) -> void:
	for suf: String in ["_bark", "_leaf"]:
		var k := prefix + suf
		if _under_mmis.has(k):
			var mmi: MultiMeshInstance3D = _under_mmis[k]
			mmi.multimesh.instance_count = count
			if count > 0:
				mmi.multimesh.buffer = buf
			mmi.visible = count > 0


static func _append_tree_inst(buf: PackedFloat32Array, up_n: Vector3, yaw: float, sxz: float, sy: float, pos: Vector3, col: Color) -> void:
	var up := up_n.normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	if right.length_squared() < 1e-5:
		right = Vector3.RIGHT
	else:
		right = right.normalized()
	fwd = right.cross(up).normalized()
	var bx := right * sxz
	var by := up * sy
	var bz := fwd * sxz
	buf.append_array(PackedFloat32Array([
		bx.x, by.x, bz.x, pos.x,
		bx.y, by.y, bz.y, pos.y,
		bx.z, by.z, bz.z, pos.z,
		col.r, col.g, col.b, col.a,
	]))


func _ensure_prototypes() -> void:
	if _proto_ready:
		return
	_proto_ready = true

	# 1. Build 5 guilds x (5 growth stages + 1 far mid-LOD) with 1:1 matched wind_a == sway_a == 0.022!
	for guild: String in GUILDS:
		var gcfg: Dictionary = GUILD_CFG[guild]
		var b_mat := _make_bark_mat(str(gcfg["bark"]), gcfg["bcol"], 0.022)
		var l_mat := _make_leaf_mat(str(gcfg["leaf"]), gcfg["lcol"], 0.022)
		for stg: String in STAGES:
			var pair := _build_tree_stage_mesh(guild, stg, true)
			var cast_sh := stg in ["juvenile", "mature", "veteran"]
			var r_end := 190.0 if stg == "seedling" else (310.0 if stg == "sapling" else 560.0)
			_register_mmi(_cohort_root, _cohort_mmis, guild + "_" + stg + "_bark", pair[0], b_mat, r_end, cast_sh)
			_register_mmi(_cohort_root, _cohort_mmis, guild + "_" + stg + "_leaf", pair[1], l_mat, r_end, cast_sh)
		var far_pair := _build_tree_stage_mesh(guild, "mature", false)
		_register_mmi(_cohort_root, _cohort_mmis, guild + "_far_bark", far_pair[0], b_mat, 1750.0, false)
		_register_mmi(_cohort_root, _cohort_mmis, guild + "_far_leaf", far_pair[1], l_mat, 1750.0, false)

	# 2. Build 6 understory types with smooth noise-staggered distance fade (110..275 m, zero abrupt 175 m circle!)
	var u_fade := Vector2(110.0, 275.0)
	var u_specs := {
		"fern":      {"bark": "",                  "leaf": "leaf_fern.webp",   "bcol": Color.WHITE,               "lcol": Color(0.42, 0.66, 0.32)},
		"shrub":     {"bark": "bark_monsoon.webp", "leaf": "leaf_fig.webp",    "bcol": Color(0.46, 0.40, 0.32),   "lcol": Color(0.40, 0.60, 0.30)},
		"bamboo":    {"bark": "bark_palm.webp",    "leaf": "leaf_strap.webp",  "bcol": Color(0.42, 0.56, 0.30),   "lcol": Color(0.42, 0.66, 0.32)},
		"cushion":   {"bark": "bark_ribbed.webp",  "leaf": "",                 "bcol": Color(0.50, 0.60, 0.38),   "lcol": Color.WHITE},
		"log":       {"bark": "bark_monsoon.webp", "leaf": "leaf_fern.webp",   "bcol": Color(0.42, 0.36, 0.28),   "lcol": Color(0.42, 0.64, 0.32)},
		"forb":      {"bark": "",                  "leaf": "leaf_puya.webp",   "bcol": Color.WHITE,               "lcol": Color(0.62, 0.70, 0.46)},
		"banana":    {"bark": "bark_palm.webp",    "leaf": "leaf_palm.webp",   "bcol": Color(0.42, 0.54, 0.30),   "lcol": Color(0.38, 0.66, 0.28)},
		"bromeliad": {"bark": "",                  "leaf": "leaf_puya.webp",   "bcol": Color.WHITE,               "lcol": Color(0.82, 0.44, 0.32)},
	}
	for ut: String in UNDER_TYPES:
		var sp: Dictionary = u_specs[ut]
		var ub_amp := 0.0 if ut in ["log", "cushion"] else 0.016
		var ub_mat := _make_bark_mat(str(sp["bark"]), sp["bcol"], ub_amp, u_fade) if (str(sp["bark"]) != "" or ut == "cushion") else null
		var ul_mat := _make_leaf_mat(str(sp["leaf"]), sp["lcol"], ub_amp, u_fade) if str(sp["leaf"]) != "" else null
		var upair := _build_understory_mesh(ut)
		if ub_mat != null and upair[0] != null:
			_register_mmi(_under_root, _under_mmis, ut + "_bark", upair[0], ub_mat, 325.0, false)
		if ul_mat != null and upair[1] != null:
			_register_mmi(_under_root, _under_mmis, ut + "_leaf", upair[1], ul_mat, 325.0, false)


static func _build_tree_stage_mesh(guild: String, stage: String, hero: bool) -> Array:
	# Unit space: ground at y=0, total height = 1.0, crown diameter = 1.0 (radius ~0.5)
	var sb := SurfaceTool.new()
	sb.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sl := SurfaceTool.new()
	sl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := KRand.Stream.new((guild + ":" + stage + (":h" if hero else ":m")).hash() & 0x7FFFFFFF)

	if stage == "seedling":
		_add_limb(sb, Vector3(0, -0.04, 0), Vector3(0.02, 0.78, 0.01), 0.026, 0.010, 5, 2, Vector3(0.02, 0, 0), 1.0, 0.3, 0.2)
		for k: int in 4:
			var a := TAU * float(k) / 4.0 + 0.4
			var y := 0.45 + 0.14 * float(k)
			var d := Vector3(cos(a) * 0.75, 0.55, sin(a) * 0.75).normalized()
			_add_leaf_spray(sl, Vector3(0.01, y, 0.01), d, 0.44, 0.42, 2, 0.42, 0.12, k + 3)
	elif stage == "sapling":
		_add_limb(sb, Vector3(0, -0.03, 0), Vector3(0.01, 0.85, -0.01), 0.034, 0.012, 6, 3, Vector3(0.02, 0, -0.01), 1.0, 0.35, 0.1)
		for b: int in 5:
			var a := float(b) * 2.39996 + 0.3
			var y0 := 0.32 + 0.11 * float(b)
			var p0 := Vector3(0, y0, 0)
			var r_out := 0.28 * (1.0 - 0.12 * float(b))
			var p1 := Vector3(cos(a) * r_out, y0 + 0.18, sin(a) * r_out)
			_add_limb(sb, p0, p1, 0.015, 0.006, 4, 2, Vector3(0, 0.02, 0), 0.65, 0.15, float(b) * 0.19)
			_add_leaf_spray(sl, p1 * 0.85 + Vector3(0, 0.04, 0), (p1 - p0 + Vector3(0, 0.25, 0)).normalized(), 0.34, 0.34, 3, 0.50, 0.15, b * 7)
		_add_leaf_spray(sl, Vector3(0, 0.84, 0), Vector3(0.1, 1.0, 0.1).normalized(), 0.34, 0.36, 3, 0.48, 0.10, 99)
	elif stage == "juvenile":
		# Tall competing sub-canopy pole: clean self-pruned lower stem, narrow high crown
		_add_limb(sb, Vector3(0, -0.03, 0), Vector3(0.015, 0.88, 0.01), 0.038, 0.012, 6, 4, Vector3(0.025, 0, 0.01), 1.0, 0.45, 0.15, 0.12)
		var n_b := 6 if hero else 4
		for b: int in n_b:
			var a := float(b) * 2.39996 + 0.5
			var y0 := 0.50 + 0.065 * float(b)
			var p0 := Vector3(0.01 * (y0 / 0.88), y0, 0)
			var r_out := 0.34 * (1.0 - 0.10 * float(b))
			var p1 := Vector3(cos(a) * r_out, y0 + 0.15, sin(a) * r_out)
			_add_limb(sb, p0, p1, 0.018, 0.007, 5, 2, Vector3(0, 0.02, 0), 0.7, 0.2, float(b) * 0.17)
			_add_leaf_spray(sl, p1 * 0.90, (p1 - p0 + Vector3(0, 0.22, 0)).normalized(), 0.30, 0.30, 3, 0.52, 0.18, b * 11)
			_add_leaf_spray(sl, p0.lerp(p1, 0.62), Vector3(cos(a + 0.5), 0.55, sin(a + 0.5)).normalized(), 0.26, 0.26, 2, 0.44, 0.15, b * 13 + 2)
		_add_leaf_spray(sl, Vector3(0.015, 0.88, 0.01), Vector3(0, 1, 0), 0.32, 0.32, 3, 0.50, 0.08, 121)
	else:
		# Mature & Veteran guild-specific crown architectures!
		var is_vet := stage == "veteran"
		var r_base := (0.068 if is_vet else 0.048) if guild != "palm" else (0.042 if is_vet else 0.034)
		var butt := 0.45 if (is_vet and guild in ["broadleaf", "acacia"]) else (0.20 if is_vet else 0.12)
		var lean := Vector3((rng.next() - 0.5) * 0.08, 0.0, (rng.next() - 0.5) * 0.08)

		if guild == "conifer":
			_add_limb(sb, Vector3(0, -0.03, 0), Vector3(lean.x, 0.94, lean.z), r_base, 0.010, 7 if hero else 5, 4, lean * 0.5, 1.0, 0.5, -1.0, butt)
			var whorls := (10 if is_vet else 8) if hero else 5
			for w: int in whorls:
				var tw := float(w) / float(whorls - 1)
				var y := lerpf(0.20 if not is_vet else 0.26, 0.90, tw)
				var span := lerpf(0.44, 0.10, pow(tw, 0.86))
				var n_arm := (5 if w < whorls - 2 else 4) if hero else 3
				for m: int in n_arm:
					var a := float(w) * 1.05 + TAU * float(m) / float(n_arm)
					var p0 := Vector3(lean.x * y, y, lean.z * y)
					var p1 := p0 + Vector3(cos(a) * span, -0.03 + 0.07 * tw, sin(a) * span)
					var b_dir := (p1 - p0).normalized()
					if hero:
						_add_limb(sb, p0, p1, r_base * 0.30 * (1.0 - 0.5 * tw), 0.005, 4, 2, Vector3(0, -0.025, 0), 0.75, 0.2, -1.0)
					# Attach needle sprays cleanly along each branch from inner collar (t=0.22) to tip (t=0.88), pointing outward along bough!
					var n_sp := 3 if (hero and span > 0.20) else 2
					for sp_i: int in n_sp:
						var ts := lerpf(0.22, 0.82, float(sp_i) / float(maxi(n_sp - 1, 1)))
						var sp_pos := p0.lerp(p1, ts) + Vector3(0.0, -0.015 * (1.0 - absf(ts - 0.5) * 2.0), 0.0)
						var sp_w := lerpf(0.30, 0.20, tw) * (1.0 - 0.15 * float(sp_i))
						var sp_h := lerpf(0.32, 0.18, tw) * (0.95 - 0.12 * float(sp_i))
						var lat_yaw := (float(sp_i % 2) - 0.5) * 0.28
						var s_dir := (b_dir.rotated(Vector3.UP, lat_yaw) + Vector3(0.0, 0.08 + 0.12 * tw, 0.0)).normalized()
						_add_leaf_spray(sl, sp_pos, s_dir, sp_w, sp_h, 2, 0.24, 0.14, w * 19 + m * 3 + sp_i)
			# Symmetric 4-way apical leader whorl (never a lopsided sideways broom!)
			for ap: int in (4 if hero else 3):
				var aa := TAU * float(ap) / float(4 if hero else 3) + 0.35
				var ad := Vector3(cos(aa) * 0.42, 0.91, sin(aa) * 0.42).normalized()
				_add_leaf_spray(sl, Vector3(lean.x, 0.91, lean.z), ad, 0.18, 0.20, 2, 0.18, 0.04, 301 + ap)

		elif guild == "palm":
			var top_p := Vector3(lean.x * 2.2, 0.82, lean.z * 2.2)
			_add_limb(sb, Vector3(0, -0.03, 0), top_p, r_base, r_base * 0.68, 7 if hero else 5, 5, Vector3(lean.x * 1.4, 0, lean.z * 1.4), 1.0, 0.45, 0.15)
			var n_fronds := (14 if is_vet else 11) if hero else 7
			for f: int in n_fronds:
				var a := TAU * float(f) / float(n_fronds) + (0.22 if (f & 1) == 1 else 0.0)
				var pitch := lerpf(-0.12, 0.58, float(f % 3) / 2.0)
				var out_d := Vector3(cos(a), pitch, sin(a)).normalized()
				_add_leaf_spray(sl, top_p + Vector3(0, 0.02, 0), out_d, 0.34, 0.50, 2 if hero else 1, 0.28, 0.38, f * 19)

		elif guild == "acacia":
			var fork_y := 0.42 if is_vet else 0.46
			var p_fork := Vector3(lean.x, fork_y, lean.z)
			_add_limb(sb, Vector3(0, -0.03, 0), p_fork, r_base, r_base * 0.62, 7 if hero else 5, 3, lean * 0.5, 1.0, 0.86, -1.0, butt)
			var n_b := (7 if is_vet else 5) if hero else 4
			for b: int in n_b:
				var a: float = TAU * float(b) / float(n_b) + rng.range_f(-0.22, 0.22)
				var r_out: float = rng.range_f(0.26, 0.36)
				var y_top: float = rng.range_f(0.74, 0.84)
				var p_end := Vector3(cos(a) * r_out, y_top, sin(a) * r_out)
				_add_limb(sb, p_fork, p_end, r_base * 0.44, 0.005, 5 if hero else 4, 3, Vector3(cos(a) * 0.05, 0.05, sin(a) * 0.05), 0.86, 0.42, -1.0)
				# Wide flat-top umbrella sprays enveloping and extending well past branch tips
				var sub_n := 3 if hero else 2
				for s: int in sub_n:
					var sa := a + float(s - 1) * 0.44
					var sp := p_fork.lerp(p_end, 0.82 + 0.14 * float(s)) + Vector3(cos(sa) * 0.08, 0.02 * float(s), sin(sa) * 0.08)
					_add_leaf_spray(sl, sp, Vector3(cos(sa) * 0.85, 0.44, sin(sa) * 0.85).normalized(), 0.42, 0.32, 3 if hero else 2, 0.62, 0.12, b * 23 + s)
			_add_leaf_spray(sl, Vector3(lean.x, 0.86, lean.z), Vector3(0.0, 1.0, 0.0), 0.44, 0.30, 3 if hero else 2, 0.58, 0.06, 409)

		elif guild == "rainforest":
			# Multi-tier Rainforest Emergent / Strangler Banyan: buttressed bole, two tiers of spreading horizontal boughs,
			# descending aerial prop-roots anchoring into soil on veteran banyans, and layered umbrella foliage pads!
			var fork_rf := 0.52 if is_vet else 0.56
			var p_fork_rf := Vector3(lean.x, fork_rf, lean.z)
			_add_limb(sb, Vector3(0, -0.04, 0), p_fork_rf, r_base * 1.15, r_base * 0.68, 8 if hero else 5, 4, lean * 0.5, 1.0, 0.88, -1.0, 0.62 if is_vet else 0.36)
			var n_rf := (7 if is_vet else 6) if hero else 4
			for b: int in n_rf:
				var tier_y := fork_rf * 0.78 if b < 2 else fork_rf
				var a_rf := float(b) * 2.39996 + 0.18
				var span_rf: float = rng.range_f(0.28, 0.44) * (1.10 if b < 2 else 0.94)
				var elev_rf: float = tier_y + rng.range_f(0.18, 0.34)
				var p0_rf := Vector3(lean.x * (tier_y / fork_rf), tier_y, lean.z * (tier_y / fork_rf))
				var p1_rf := Vector3(cos(a_rf) * span_rf + lean.x, elev_rf, sin(a_rf) * span_rf + lean.z)
				_add_limb(sb, p0_rf, p1_rf, r_base * 0.48, 0.006, 5 if hero else 4, 3, Vector3(cos(a_rf) * 0.04, 0.05, sin(a_rf) * 0.04), 0.88, 0.40, -1.0)
				if is_vet and hero and b < 3:
					# Strangler Banyan descending aerial prop-roots from lower primary boughs down to soil!
					var pr_p := p0_rf.lerp(p1_rf, 0.56)
					_add_limb(sb, pr_p, Vector3(pr_p.x * 0.92, -0.03, pr_p.z * 0.92), 0.014, 0.020, 4, 2, Vector3.ZERO, 1.0, 1.0, -1.0)
				var sp_cnt := 3 if hero else 2
				for s: int in sp_cnt:
					var sa_rf := a_rf + float(s - 1) * 0.40
					var sp_rf := p0_rf.lerp(p1_rf, 0.68 + 0.16 * float(s)) + Vector3(cos(sa_rf) * 0.06, 0.02 * float(s), sin(sa_rf) * 0.06)
					_add_leaf_spray(sl, sp_rf, Vector3(cos(sa_rf) * 0.82, 0.48, sin(sa_rf) * 0.82).normalized(), 0.44, 0.34, 3 if hero else 2, 0.62, 0.14, b * 31 + s)
			_add_leaf_spray(sl, Vector3(lean.x, 0.90, lean.z), Vector3(0.0, 1.0, 0.0), 0.46, 0.32, 3 if hero else 2, 0.58, 0.08, 607)

		else:
			# Broadleaf & Subalpine Gnarled: forked primary boughs tucked inside rounded / multi-tier leafy canopy
			var is_gnarled := guild == "subalpine_gnarled"
			var fork_y2 := (0.34 if is_gnarled else 0.40) * (0.92 if is_vet else 1.0)
			var bow_t := Vector3(0.06 if is_gnarled else 0.02, 0.0, -0.04 if is_gnarled else 0.01)
			var p_fork2 := Vector3(bow_t.x, fork_y2, bow_t.z)
			_add_limb(sb, Vector3(0, -0.03, 0), p_fork2, r_base, r_base * 0.66, 7 if hero else 5, 3, bow_t * 0.6, 1.0, 0.88, -1.0, butt)
			var n_limbs := (8 if is_vet else 6) if hero else 4
			for b: int in n_limbs:
				var a := float(b) * 2.39996 + 0.25
				var elev: float = rng.range_f(0.58, 0.78)
				var span: float = rng.range_f(0.20, 0.32) * (1.10 if is_gnarled else 1.0)
				var p_end := Vector3(cos(a) * span + bow_t.x, elev, sin(a) * span + bow_t.z)
				_add_limb(sb, p_fork2, p_end, r_base * 0.44, 0.005, 5 if hero else 4, 3, Vector3(cos(a) * 0.03, 0.04, sin(a) * 0.03), 0.88, 0.44, -1.0)
				var sprays := 3 if hero else 2
				for s: int in sprays:
					var t_s := 0.58 + 0.24 * float(s)
					var sp_p := p_fork2.lerp(p_end, t_s) + Vector3(cos(a + float(s) * 0.7) * 0.04, 0.03, sin(a + float(s) * 0.7) * 0.04)
					var out_d := (sp_p - Vector3(bow_t.x, fork_y2 * 0.85, bow_t.z) + Vector3(0, 0.28, 0)).normalized()
					_add_leaf_spray(sl, sp_p, out_d, 0.42, 0.38, 3 if hero else 2, 0.58, 0.16, b * 29 + s)
			_add_leaf_spray(sl, Vector3(bow_t.x, 0.82, bow_t.z), Vector3(0.0, 1.0, 0.0), 0.44, 0.38, 3 if hero else 2, 0.54, 0.08, 503)

	sb.generate_normals()
	# Keep _add_leaf_spray's upward-biased 3D dome normals (calling generate_normals() wiped them into flat dark card planes!)
	return [sb.commit(), sl.commit()]


static func _build_understory_mesh(ut: String) -> Array:
	var sb := SurfaceTool.new()
	sb.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sl := SurfaceTool.new()
	sl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_b := false
	var has_l := false

	if ut == "fern":
		has_l = true
		for f: int in 9:
			var a := TAU * float(f) / 9.0 + (0.18 if (f & 1) == 1 else 0.0)
			var pitch := 0.34 + 0.22 * float(f % 3)
			_add_leaf_spray(sl, Vector3(0, 0.04, 0), Vector3(cos(a), pitch, sin(a)).normalized(), 0.28, 0.52, 2, 0.26, 0.34, f * 13)
	elif ut == "shrub":
		has_b = true; has_l = true
		for b: int in 5:
			var a := TAU * float(b) / 5.0 + 0.3
			var p1 := Vector3(cos(a) * 0.34, 0.62 + 0.10 * float(b % 2), sin(a) * 0.34)
			_add_limb(sb, Vector3(0, -0.03, 0), p1, 0.032, 0.010, 4, 2, Vector3(cos(a) * 0.04, 0.04, sin(a) * 0.04), 0.9, 0.25, float(b) * 0.2)
			_add_leaf_spray(sl, p1 * 0.88, (p1 + Vector3(0, 0.3, 0)).normalized(), 0.36, 0.34, 3, 0.55, 0.16, b * 17)
	elif ut == "bamboo":
		has_b = true; has_l = true
		for c: int in 5:
			var a := TAU * float(c) / 5.0 + 0.2
			var r0 := 0.10 + 0.04 * float(c % 2)
			var p0 := Vector3(cos(a) * r0, -0.02, sin(a) * r0)
			var p1 := Vector3(cos(a) * (r0 + 0.18), 0.92 + 0.06 * float(c % 2), sin(a) * (r0 + 0.18))
			_add_limb(sb, p0, p1, 0.018, 0.008, 5, 3, Vector3(cos(a) * 0.05, 0.02, sin(a) * 0.05), 0.95, 0.18, float(c) * 0.21)
			_add_leaf_spray(sl, p0.lerp(p1, 0.72), Vector3(cos(a + 0.4), 0.35, sin(a + 0.4)).normalized(), 0.26, 0.34, 2, 0.45, 0.26, c * 19)
			_add_leaf_spray(sl, p1, Vector3(cos(a), 0.45, sin(a)).normalized(), 0.28, 0.36, 3, 0.48, 0.28, c * 23 + 1)
	elif ut == "cushion":
		has_b = true
		var rings := 4
		var segs := 10
		for r: int in rings:
			var t0 := float(r) / float(rings)
			var t1 := float(r + 1) / float(rings)
			var y0 := cos(t0 * PI * 0.5) * 0.55 - 0.04
			var y1 := cos(t1 * PI * 0.5) * 0.55 - 0.04
			var rad0 := sin(t0 * PI * 0.5) * 0.50
			var rad1 := sin(t1 * PI * 0.5) * 0.50
			for s: int in segs:
				var a0 := TAU * float(s) / float(segs)
				var a1 := TAU * float(s + 1) / float(segs)
				var w0 := 1.0 + 0.10 * sin(a0 * 3.0 + t0 * 4.0)
				var w1 := 1.0 + 0.10 * sin(a1 * 3.0 + t1 * 4.0)
				var p00 := Vector3(cos(a0) * rad0 * w0, y0, sin(a0) * rad0 * w0)
				var p10 := Vector3(cos(a1) * rad0 * w1, y0, sin(a1) * rad0 * w1)
				var p01 := Vector3(cos(a0) * rad1 * w0, y1, sin(a0) * rad1 * w0)
				var p11 := Vector3(cos(a1) * rad1 * w1, y1, sin(a1) * rad1 * w1)
				var col0 := Color(0.85 + 0.15 * (1.0 - t0), 0.90 + 0.10 * (1.0 - t0), 0.82)
				sb.set_color(col0)
				if r > 0:
					sb.set_uv(Vector2(float(s) / float(segs), t0)); sb.add_vertex(p00)
					sb.set_uv(Vector2(float(s + 1) / float(segs), t0)); sb.add_vertex(p10)
					sb.set_uv(Vector2(float(s + 1) / float(segs), t1)); sb.add_vertex(p11)
				sb.set_uv(Vector2(float(s) / float(segs), t0)); sb.add_vertex(p00)
				sb.set_uv(Vector2(float(s + 1) / float(segs), t1)); sb.add_vertex(p11)
				sb.set_uv(Vector2(float(s) / float(segs), t1)); sb.add_vertex(p01)
	elif ut == "log":
		has_b = true; has_l = true
		_add_limb(sb, Vector3(-0.48, 0.08, -0.04), Vector3(0.48, 0.06, 0.05), 0.11, 0.075, 7, 3, Vector3(0, 0.02, 0.02), 1.0, 1.0, 0.0)
		for f: int in 3:
			var x := -0.22 + 0.22 * float(f)
			_add_leaf_spray(sl, Vector3(x, 0.15, 0.0), Vector3(0.15 * float(f - 1), 0.85, 0.35).normalized(), 0.20, 0.26, 2, 0.42, 0.22, f * 11)
	elif ut == "banana":
		# Traveler's Fan-Banana (Ravenala): short pseudostem + planar fan of arching paddle fronds!
		has_b = true; has_l = true
		_add_limb(sb, Vector3(0, -0.03, 0), Vector3(0, 0.36, 0), 0.048, 0.034, 6, 2, Vector3.ZERO, 1.0, 0.85, 0.0)
		for f: int in 7:
			var u_f := float(f) / 6.0 - 0.5
			var side_x := u_f * 1.65
			var up_y := 0.32 + (1.0 - absf(u_f) * 1.2) * 0.68
			_add_leaf_spray(sl, Vector3(0, 0.35, 0), Vector3(side_x, maxf(0.18, up_y), 0.08 * float(f % 2 - 1)).normalized(), 0.32, 0.64, 1, 0.12, 0.24, f * 17)
	elif ut == "bromeliad":
		# Tropical Tank-Bromeliad Rosette: stiff radiating outer strap leaves + upright scarlet floral heart!
		has_l = true
		for f: int in 10:
			var a := TAU * float(f) / 10.0 + (0.14 if (f & 1) == 1 else 0.0)
			var pitch := 0.30 if f < 6 else 0.78
			var cw := 0.24 if f < 6 else 0.18
			var ch := 0.52 if f < 6 else 0.40
			_add_leaf_spray(sl, Vector3(0, 0.03, 0), Vector3(cos(a), pitch, sin(a)).normalized(), cw, ch, 1, 0.16, 0.18 if f < 6 else 0.04, f * 11)
	else: # forb / rosette / puya
		has_l = true
		for f: int in 8:
			var a := TAU * float(f) / 8.0
			var pitch := 0.48 + 0.32 * float(f % 2)
			_add_leaf_spray(sl, Vector3(0, 0.02, 0), Vector3(cos(a), pitch, sin(a)).normalized(), 0.22, 0.56, 2, 0.22, 0.18, f * 7)

	var mb: ArrayMesh = null
	var ml: ArrayMesh = null
	if has_b:
		sb.generate_normals()
		mb = sb.commit()
	if has_l:
		ml = sl.commit()
	return [mb, ml]


static func _add_limb(
		st: SurfaceTool, p0: Vector3, p1: Vector3, r0: float, r1: float,
		sides: int, segs: int, bow: Vector3, stiff0: float, stiff1: float, phase: float,
		buttress: float = 0.0, shade_base: float = 0.72) -> void:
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
	for i: int in (segs + 1):
		var t := float(i) / float(segs)
		var ctr := p0.lerp(p1, t) + bow * (4.0 * t * (1.0 - t))
		var rad := lerpf(r0, r1, pow(t, 0.82))
		var ring: Array[Vector3] = []
		for s: int in sides:
			var ang := TAU * float(s) / float(sides)
			var fl := 1.0
			if buttress > 0.01 and t < 0.38:
				var bt := 1.0 - t / 0.38
				fl += buttress * bt * bt * maxf(0.0, cos(ang * 5.0))
			ring.append(ctr + (u * cos(ang) + v * sin(ang)) * (rad * fl))
		rings.append(ring)
		uvs_y.append(t * len_m * 2.2)
		# Couple limb wind weight directly to local height `ctr.y` (anchored stiff at trunk base, matching foliage's `wg = VERTEX.y` up in crown)
		var coupled_give := smoothstep(0.18, 0.65, ctr.y) * clampf(ctr.y, 0.0, 0.95) * (1.0 - lerpf(stiff0, stiff1, t) * 0.55)
		stiffs.append(clampf(1.0 - coupled_give, 0.0, 1.0))
		shades.append(lerpf(shade_base, 1.0, smoothstep(0.0, 0.45, t)))
	var coupled_phase := -1.0

	for i: int in segs:
		var ra: Array = rings[i]
		var rb: Array = rings[i + 1]
		var c0 := Color(shades[i], shades[i], shades[i])
		var c1 := Color(shades[i + 1], shades[i + 1], shades[i + 1])
		for s: int in sides:
			var ns := (s + 1) % sides
			var u0 := float(s) / float(sides) * 2.0
			var u1 := float(s + 1) / float(sides) * 2.0
			var p00: Vector3 = ra[s]; var p10: Vector3 = ra[ns]
			var p01: Vector3 = rb[s]; var p11: Vector3 = rb[ns]
			var ctr_m := 0.25 * (p00 + p10 + p01 + p11) - ((u * cos((float(s) + 0.5) / float(sides) * TAU) + v * sin((float(s) + 0.5) / float(sides) * TAU)) * maxf(r0, r1))
			var fn := (p00 - p11).cross(p00 - p10)
			if fn.dot(0.333 * (p00 + p10 + p11) - ctr_m) < 0.0:
				st.set_color(c0); st.set_uv(Vector2(u0, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], coupled_phase)); st.add_vertex(p00)
				st.set_color(c1); st.set_uv(Vector2(u1, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], coupled_phase)); st.add_vertex(p11)
				st.set_color(c0); st.set_uv(Vector2(u1, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], coupled_phase)); st.add_vertex(p10)
				st.set_color(c0); st.set_uv(Vector2(u0, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], coupled_phase)); st.add_vertex(p00)
				st.set_color(c1); st.set_uv(Vector2(u0, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], coupled_phase)); st.add_vertex(p01)
				st.set_color(c1); st.set_uv(Vector2(u1, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], coupled_phase)); st.add_vertex(p11)
			else:
				st.set_color(c0); st.set_uv(Vector2(u0, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], coupled_phase)); st.add_vertex(p00)
				st.set_color(c0); st.set_uv(Vector2(u1, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], coupled_phase)); st.add_vertex(p10)
				st.set_color(c1); st.set_uv(Vector2(u1, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], coupled_phase)); st.add_vertex(p11)
				st.set_color(c0); st.set_uv(Vector2(u0, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], coupled_phase)); st.add_vertex(p00)
				st.set_color(c1); st.set_uv(Vector2(u1, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], coupled_phase)); st.add_vertex(p11)
				st.set_color(c1); st.set_uv(Vector2(u0, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], coupled_phase)); st.add_vertex(p01)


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

	for k: int in n_cards:
		var f := 0.0 if n_cards == 1 else (float(k) / float(n_cards - 1) - 0.5) * 2.0
		var fan_a := -f * spread_rad
		var cup_a := 0.24 * (-1.0 if (k % 2 == 1) else 1.0) * (0.0 if n_cards == 1 else 1.0)
		var roll_a := (fmod(float(seed_i * 17 + k * 31) * 0.137, 1.0) - 0.5) * 0.34
		var c_bas := basis * Basis(Vector3.FORWARD, fan_a) * Basis(Vector3.RIGHT, cup_a) * Basis(Vector3.UP, roll_a)
		var hw := card_w * 0.5
		var bend := card_h * 0.20
		var p_b0 := pivot + c_bas * Vector3(-hw, -0.02 * card_h, 0.0)
		var p_b1 := pivot + c_bas * Vector3( hw, -0.02 * card_h, 0.0)
		var p_m0 := pivot + c_bas * Vector3(-hw * 1.04, 0.52 * card_h, bend * 0.32)
		var p_m1 := pivot + c_bas * Vector3( hw * 1.04, 0.52 * card_h, bend * 0.32)
		var p_t0 := pivot + c_bas * Vector3(-hw * 0.82, card_h, bend)
		var p_t1 := pivot + c_bas * Vector3( hw * 0.82, card_h, bend)
		var nrm := (c_bas.z + Vector3(0.0, 0.45, 0.0)).normalized()
		var c_root := Color(0.86, 0.88, 0.84)
		var c_mid := Color(0.98, 1.00, 0.96)
		var c_tip := Color(1.10, 1.10, 1.04)

		st.set_normal(nrm)
		st.set_color(c_root); st.set_uv(Vector2(0.0, 0.02)); st.add_vertex(p_b0)
		st.set_color(c_root); st.set_uv(Vector2(1.0, 0.02)); st.add_vertex(p_b1)
		st.set_color(c_mid);  st.set_uv(Vector2(1.0, 0.52)); st.add_vertex(p_m1)

		st.set_color(c_root); st.set_uv(Vector2(0.0, 0.02)); st.add_vertex(p_b0)
		st.set_color(c_mid);  st.set_uv(Vector2(1.0, 0.52)); st.add_vertex(p_m1)
		st.set_color(c_mid);  st.set_uv(Vector2(0.0, 0.52)); st.add_vertex(p_m0)

		st.set_color(c_mid);  st.set_uv(Vector2(0.0, 0.52)); st.add_vertex(p_m0)
		st.set_color(c_mid);  st.set_uv(Vector2(1.0, 0.52)); st.add_vertex(p_m1)
		st.set_color(c_tip);  st.set_uv(Vector2(0.92, 0.98)); st.add_vertex(p_t1)

		st.set_color(c_mid);  st.set_uv(Vector2(0.0, 0.52)); st.add_vertex(p_m0)
		st.set_color(c_tip);  st.set_uv(Vector2(0.92, 0.98)); st.add_vertex(p_t1)
		st.set_color(c_tip);  st.set_uv(Vector2(0.08, 0.98)); st.add_vertex(p_t0)
