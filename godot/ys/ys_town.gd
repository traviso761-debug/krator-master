extends RefCounted
## Ys Krabi-Lagoon City Builder: Ruined Barnacled Skyscraper Forest, Sunk Ruins, Hykkousoi Wards, Spans & Foreign Quarter
## (`godot/ys/ys_town.gd`).
##
## Reads `res://data/ys/ys-laid.json` (`settlements/ys/tools/bake_ys_city.py`) and builds:
##   1. Cached Smooth-Boolean SDF Prototype Library (`KHykSdf` Elastic Surface Nets) + GLB-safe `hyk_shell.gdshader`
##      material upgrades (`anc_ruin_wall` sea-weathered barnacle-climbing concrete — ZERO pristine white skyscrapers!).
##   2. 44 Ruined & Cut Ancient Skyscraper Hosts (`res://data/kits/ys-ruins.glb`: 38 drowned + 6 landward reclaimed,
##      including 4 full-height ruined towers + The Pharos on ruined `skyH` with `hyk_pharos_crown`), encrusted with
##      `host_reef_skirt` Acropora/barnacle collars, ~750 3D `barnacle_colony_clump` clusters climbing up the shafts,
##      multi-plate SDF coral pods, and `+1.0 m` grown lily-pad wet landings.
##   3. 12 Half-Sunk Un-Podded Ancient Civic & Industrial Ruins (`sunk_ruins`) standing directly on the lagoon seabed.
##   4. 150 Hykkousoi Landward, Harbour & Drowned-Mole Lots (combining authentic `hykkousoi.glb` & `ys-hyk-extra.glb`
##      buildings with organic `KHykSdf` grown shell clusters) + 14 Foreign Quarter Multi-Kit Lots.
##   5. 32 Multi-Datum Trabecular Bone-Rib Spans (`drawbridge_amphitriton`, `L1 +12.5 m`, `L2 +28.0 m`) with walkable colliders.

const KRand := preload("res://tests/rand/krand.gd")
const KHykSdf := preload("res://krator/khyk_sdf.gd")
const KHyk := preload("res://krator/khykkousoi.gd")

var repo_root := ""
var data_dir := "res://data/ys/"
var laid_file := "ys-laid.json"
var laid: Dictionary = {}
var ground: RefCounted = null
var mats := {}
var sdf_protos := {}       # proto_key -> ArrayMesh
var multikit: KratorMultikitCity = null
var lamp_nodes: Array = []

var stats := {
	"hosts_placed": 0,
	"drowned_hosts": 0,
	"sunk_ruins": 0,
	"full_height_hosts": 0,
	"pristine_white_hosts": 0,
	"accreted_pods": 0,
	"barnacle_colonies": 0,
	"hyk_lots": 0,
	"foreign_lots": 0,
	"spans": 0,
	"aquaculture_pens": 0,
	"pearl_lamps": 0,
	"colliders": 0,
	"tris": 0,
}


func load_data() -> bool:
	var p := data_dir + laid_file
	if not FileAccess.file_exists(p):
		push_error("ys_town: missing " + p)
		return false
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	if not (doc is Dictionary):
		return false
	laid = doc as Dictionary
	_add_venue_lots()
	return true


## the systemic venues (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3 rows for Ys; MONASTERY-NETWORK-SCOPE.md HM-17), laid
## here rather than in the bake so a re-bake keeps them: the Dioryx customs and the bonded warehouse on the west quay by the
## Civilian Harbour, the BT-10b smuggler hold on the low bench at the river mouth, the Heliaia Prize Court between the Main
## Market and the Arena, the 4-polity Diplomatic Row along the NE coast avenue (the foreign polities' own pieces: Voth, Iziz,
## the Iron Republic, Kautoa), and the HM-17 Order chapterhouse behind it. Each on free dry bench ground (2026-12-15 probe:
## no other lot, landmark, host, stack, way or span within 3 m), y the highest ground under it + 0.05 (its plinth seats it).
## The pieces stand in: no Hykkousoi customs, court, legation or chapter piece exists (Iziz port customs house, Yonni
## peripteral court rotunda, Iziz-capital Order chapterhouse; the Iziz legation is the Dalab-built Izizian embassy).
const VENUE_LOTS := [
	{"id": "lot_venue_customs", "kit": "iziz-vernacular", "key": "vern_customs_house", "kind": "civic", "venue": "customs_lock_house", "name": "Dioryx of Ys-Visas Customs Lock-House", "x": -203.0, "y": 3.65, "z": -163.0, "ry": 0.0, "w": 20.0, "d": 16.0, "culture": "hykkousoi", "wealth": "rich"},
	{"id": "lot_venue_bonded", "kit": "hykkousoi", "key": "hyk_warehouse_large", "kind": "storage", "venue": "bonded_warehouse", "name": "Bonded Free-Port Warehouse", "x": -265.0, "y": 3.64, "z": -205.0, "ry": 0.0, "w": 40.0, "d": 21.0, "culture": "hykkousoi", "wealth": "middle"},
	{"id": "lot_venue_smuggler", "kit": "ringsea-pirates", "key": "pir-smuggler-vault", "kind": "storage", "venue": "smuggler_cellar", "name": "BT-10b Black-Tally Contraband Hold", "x": -338.0, "y": 2.51, "z": -172.0, "ry": 0.0, "w": 16.8, "d": 14.8, "culture": "hykkousoi", "wealth": "poor"},
	{"id": "lot_venue_court", "kit": "yonni", "key": "yn-court-rotunda", "kind": "civic", "venue": "magistrate_court", "name": "Heliaia Prize Court", "x": 70.0, "y": 3.80, "z": -215.0, "ry": 0.06, "w": 22.4, "d": 22.4, "culture": "hykkousoi", "wealth": "rich"},
	{"id": "lot_venue_legation_voth", "kit": "iziz-capital", "key": "port_voth_embassy", "kind": "civic", "venue": "foreign_legation", "polity": "Voth", "name": "Vothic Legation", "x": 294.2, "y": 4.36, "z": -241.3, "ry": 0.133, "w": 36.0, "d": 34.0, "culture": "voth", "wealth": "rich"},
	{"id": "lot_venue_legation_iziz", "kit": "dalab", "key": "dalab_embassy_iziz", "kind": "civic", "venue": "foreign_legation", "polity": "Iziz", "name": "Izizian Legation", "x": 336.9, "y": 4.50, "z": -246.0, "ry": 0.133, "w": 34.0, "d": 32.0, "culture": "iziz", "wealth": "rich"},
	{"id": "lot_venue_legation_republic", "kit": "highlands-rustic", "key": "hl_rus_envoy_lodge", "kind": "civic", "venue": "foreign_legation", "polity": "Iron Republic", "name": "Iron Republic Envoy Lodge", "x": 373.5, "y": 4.46, "z": -244.3, "ry": 0.133, "w": 22.0, "d": 19.0, "culture": "republic", "wealth": "rich"},
	{"id": "lot_venue_legation_kautoa", "kit": "islanders", "key": "ie-envoy", "kind": "civic", "venue": "foreign_legation", "polity": "Kautoa", "name": "Kautoan Envoys' Compound", "x": 407.6, "y": 4.76, "z": -253.4, "ry": 0.133, "w": 32.0, "d": 28.0, "culture": "kautoa", "wealth": "rich"},
	{"id": "lot_venue_chapter", "kit": "iziz-capital", "key": "port_order_chapterhouse", "kind": "religious", "venue": "order_chapterhouse", "name": "HM-17 Order Reef-Scriptorium & Signal Watch", "x": 260.0, "y": 4.89, "z": -275.0, "ry": 0.2, "w": 38.0, "d": 34.0, "culture": "historians", "wealth": "rich"},
]


func _add_venue_lots() -> void:
	var lots: Array = laid.get("lots", [])
	var have := {}
	for l_v: Variant in lots:
		have[str((l_v as Dictionary).get("id", ""))] = true
	for v_v: Variant in VENUE_LOTS:
		var V: Dictionary = (v_v as Dictionary).duplicate()
		if have.has(str(V["id"])):
			continue
		V["drowned_mole"] = false
		V["lit"] = true
		lots.append(V)
	laid["lots"] = lots


func _clone_glb_hyk_mat(src_key: String, splash_m := 4.5) -> ShaderMaterial:
	var sm := (mats[src_key] as ShaderMaterial).duplicate() as ShaderMaterial
	sm.set_shader_parameter("use_cavity_uv", 0.0)
	sm.set_shader_parameter("use_host_blend", 0.0)
	sm.set_shader_parameter("splash_encrust_m", splash_m)
	return sm


func ensure_materials_and_protos() -> void:
	if mats.is_empty():
		KHyk.build_materials(repo_root, mats)
		if mats.get("hyk_fused") is ShaderMaterial:
			var sm_f := mats["hyk_fused"] as ShaderMaterial
			sm_f.set_shader_parameter("source_mean", 0.84)
			sm_f.set_shader_parameter("base_tint", Vector3(0.56, 0.43, 0.32))
			sm_f.set_shader_parameter("warm_accent", Vector3(0.52, 0.27, 0.18))
			sm_f.set_shader_parameter("host_tint", Vector3(0.32, 0.29, 0.24))
			sm_f.set_shader_parameter("crust_tint", Vector3(0.20, 0.17, 0.13))
			sm_f.set_shader_parameter("tint_keep", 0.22)
			sm_f.set_shader_parameter("splash_encrust_m", 10.5)
		if mats.get("hyk_shell") is ShaderMaterial:
			var sm_s := mats["hyk_shell"] as ShaderMaterial
			sm_s.set_shader_parameter("base_tint", Vector3(0.86, 0.75, 0.64))
			sm_s.set_shader_parameter("warm_accent", Vector3(0.76, 0.44, 0.33))
			sm_s.set_shader_parameter("tint_keep", 0.20)
		if mats.get("hyk_barnacle") is ShaderMaterial:
			var sm_b := mats["hyk_barnacle"] as ShaderMaterial
			sm_b.set_shader_parameter("source_mean", 0.80)
			sm_b.set_shader_parameter("base_tint", Vector3(0.42, 0.35, 0.29))
			sm_b.set_shader_parameter("warm_accent", Vector3(0.40, 0.24, 0.21))
			sm_b.set_shader_parameter("crust_tint", Vector3(0.18, 0.16, 0.12))
			sm_b.set_shader_parameter("tint_keep", 0.22)
			sm_b.set_shader_parameter("splash_encrust_m", 18.0)

		# Warm calcified nacre for host-accreted conch balconies (keeping landmark hyk_nacre luminous pearl!)
		var sm_pn := (mats["hyk_nacre"] as ShaderMaterial).duplicate() as ShaderMaterial
		sm_pn.set_shader_parameter("source_mean", 0.84)
		sm_pn.set_shader_parameter("base_tint", Vector3(0.62, 0.51, 0.42))
		sm_pn.set_shader_parameter("warm_accent", Vector3(0.58, 0.34, 0.28))
		sm_pn.set_shader_parameter("nacre_amount", 0.68)
		sm_pn.set_shader_parameter("splash_encrust_m", 8.0)
		mats["hyk_pod_nacre"] = sm_pn

		# GLB-safe (`use_cavity_uv = 0.0`) organic calcareous & weathered ruined-concrete shader variants!
		mats["hyk_shell_glb"] = _clone_glb_hyk_mat("hyk_shell", 5.5)
		mats["hyk_barnacle_glb"] = _clone_glb_hyk_mat("hyk_barnacle", 18.0)
		mats["hyk_nacre_glb"] = _clone_glb_hyk_mat("hyk_nacre", 4.0)
		mats["hyk_bone_glb"] = _clone_glb_hyk_mat("hyk_bone", 4.5)
		mats["hyk_floor_glb"] = _clone_glb_hyk_mat("hyk_floor", 3.0)

		# Weathered, sea-stained, barnacle-climbing Ancient ruined concrete (ZERO bright white/cream towers!)
		var tex_dir := repo_root.path_join("settlements/ys/tex")
		var conc_alb := KratorCook.texture_file(tex_dir.path_join("concreteR.albedo.webp"), "albedo")
		var conc_nrm := KratorCook.texture_file(tex_dir.path_join("concreteR.normal.webp"), "normal")
		var conc_rgh := KratorCook.texture_file(tex_dir.path_join("concreteR.rough.webp"), "rough")

		var sm_ruin := _clone_glb_hyk_mat("hyk_barnacle", 38.0)
		if conc_alb != null:
			sm_ruin.set_shader_parameter("albedo_tex", conc_alb)
		if conc_nrm != null:
			sm_ruin.set_shader_parameter("normal_tex", conc_nrm)
		if conc_rgh != null:
			sm_ruin.set_shader_parameter("rough_tex", conc_rgh)
		sm_ruin.set_shader_parameter("tile_m", Vector2(6.2, 6.2))
		sm_ruin.set_shader_parameter("source_mean", 0.74)
		sm_ruin.set_shader_parameter("vcol_max_luma", 0.38)                      # Compresses pale/white vertex colors onto dark weathered limestone!
		sm_ruin.set_shader_parameter("tint_keep", 0.26)
		sm_ruin.set_shader_parameter("base_tint", Vector3(0.46, 0.40, 0.32))     # Sea-weathered grey-ochre ruin masonry!
		sm_ruin.set_shader_parameter("warm_accent", Vector3(0.42, 0.29, 0.19))   # Rust/silt drip streaks!
		sm_ruin.set_shader_parameter("crust_tint", Vector3(0.16, 0.14, 0.11))    # Heavy volcano-barnacle colony crust climbing 38 m!
		sm_ruin.set_shader_parameter("weed_tint", Vector3(0.08, 0.19, 0.09))     # Damp sea-moss & kelp tideline!
		sm_ruin.set_shader_parameter("growth_ring_amp", 0.12)
		sm_ruin.set_shader_parameter("barnacle_relief", 0.42)
		sm_ruin.set_shader_parameter("barnacle_freq", 2.8)
		sm_ruin.set_shader_parameter("sss_amount", 0.0)
		sm_ruin.set_shader_parameter("nacre_amount", 0.0)
		sm_ruin.set_shader_parameter("rough_base", 0.88)
		mats["anc_ruin_wall"] = sm_ruin

		var sm_rub := sm_ruin.duplicate() as ShaderMaterial
		sm_rub.set_shader_parameter("base_tint", Vector3(0.30, 0.28, 0.21))
		sm_rub.set_shader_parameter("barnacle_relief", 0.50)
		mats["anc_ruin_rubble"] = sm_rub

		var m_dark := StandardMaterial3D.new()
		m_dark.albedo_color = Color(0.11, 0.12, 0.13)
		if conc_alb != null:
			m_dark.albedo_texture = conc_alb
		if conc_nrm != null:
			m_dark.normal_enabled = true
			m_dark.normal_texture = conc_nrm
			m_dark.normal_scale = 0.7
		m_dark.roughness = 0.90
		m_dark.uv1_triplanar = true
		m_dark.uv1_world_triplanar = true
		m_dark.uv1_scale = Vector3(0.2, 0.2, 0.2)
		mats["anc_ruin_dark"] = m_dark

		var m_pearl_cool := StandardMaterial3D.new()
		m_pearl_cool.albedo_color = Color(0.62, 0.96, 0.90)
		if conc_alb != null:
			m_pearl_cool.albedo_texture = conc_alb
		m_pearl_cool.emission_enabled = true
		m_pearl_cool.emission = Color(0.24, 0.88, 0.82)
		m_pearl_cool.emission_energy_multiplier = 2.0
		m_pearl_cool.roughness = 0.20
		mats["hyk_pearl_cool"] = m_pearl_cool

	if not sdf_protos.is_empty():
		return

	# 0. Drowned Host `host_reef_skirt` (massive organic ring of fused barnacle buttresses & Acropora table-coral shelves!)
	var s_sk := KHykSdf.new()
	s_sk.noise_amp = 0.28; s_sk.noise_freq = 0.26; s_sk.noise_seed = 7.0
	for k_i in range(10):
		var a_k := float(k_i) / 10.0 * TAU
		var rr := 10.4 + 1.5 * sin(float(k_i) * 2.3)
		var hh := 4.8 + 1.8 * cos(float(k_i) * 1.7)
		s_sk.add_coral_ellipsoid(Vector3(cos(a_k) * rr, hh * 0.35, sin(a_k) * rr), Vector3(5.0, hh, 5.0), 1.9)
		var sh_y := 1.2 + float(k_i % 3) * 1.25
		s_sk.add_coral_ellipsoid(Vector3(cos(a_k + 0.32) * (rr + 3.2), sh_y, sin(a_k + 0.32) * (rr + 3.2)), Vector3(4.6, 0.76, 4.6), 0.95)
	s_sk.subtract_ellipsoid(Vector3(0.0, 2.0, 0.0), Vector3(7.4, 8.0, 7.4), 0.8)
	var r_sk: Dictionary = s_sk.build_mesh(AABB(Vector3(-19.0, -4.5, -19.0), Vector3(38.0, 13.0, 38.0)), 0.85, mats["hyk_barnacle"])
	sdf_protos["host_reef_skirt"] = r_sk["mesh"]

	# 0B. Climbing 3D `barnacle_colony_clump` (cluster of fused volcano-barnacles & bracket coral shelves clinging to skyscraper walls!)
	var s_bc := KHykSdf.new()
	s_bc.noise_amp = 0.14; s_bc.noise_freq = 0.72; s_bc.noise_seed = 19.0
	var b_offs := [
		Vector3(0.0, 0.0, 0.4),
		Vector3(1.55, -0.95, 0.25),
		Vector3(-1.45, 0.85, 0.20),
		Vector3(0.85, 1.45, 0.15),
		Vector3(-0.95, -1.35, 0.15),
	]
	var b_rads := [1.65, 1.20, 1.15, 0.95, 1.05]
	for bi in range(b_offs.size()):
		var bo: Vector3 = b_offs[bi]
		var br: float = b_rads[bi]
		s_bc.add_coral_ellipsoid(bo, Vector3(br, br * 1.12, br * 0.95), 0.75)
		s_bc.subtract_capsule(bo + Vector3(0.0, 0.0, br * 0.35), bo + Vector3(0.0, 0.0, br * 1.8), br * 0.34, 0.16)
	# Bracket table-coral shelf jutting outward beneath the barnacle cluster!
	s_bc.add_coral_ellipsoid(Vector3(0.2, -0.55, 1.45), Vector3(2.35, 0.42, 1.65), 0.65)
	var r_bc: Dictionary = s_bc.build_mesh(AABB(Vector3(-3.4, -3.2, -1.6), Vector3(6.8, 6.4, 5.2)), 0.38, mats["hyk_barnacle"])
	sdf_protos["barnacle_colony_clump"] = r_bc["mesh"]

	# 1. Host `way_in_pod` (organic flared coral root collar & tapered stalk reaching -6.2 m into the host core — zero square backplate!)
	var s_way := KHykSdf.new()
	s_way.noise_amp = 0.09; s_way.noise_freq = 0.55; s_way.noise_seed = 11.0
	s_way.add_coral_capsule(Vector3(0.0, 2.0, -6.2), Vector3(0.0, 2.1, -0.4), 2.35, 1.25)
	s_way.add_coral_ellipsoid(Vector3(0.0, 2.0, -2.1), Vector3(4.1, 3.3, 3.2), 1.35)
	s_way.add_coral_ellipsoid(Vector3(0.0, 2.2, 0.4), Vector3(4.6, 3.5, 4.4), 1.35)
	s_way.add_coral_capsule(Vector3(-1.4, -0.3, -0.4), Vector3(-0.6, -3.0, -2.6), 0.62, 0.95)
	s_way.add_coral_capsule(Vector3(1.5, -0.2, -0.3), Vector3(0.7, -2.8, -2.5), 0.58, 0.95)
	s_way.subtract_ellipsoid(Vector3(0.0, 2.1, 0.2), Vector3(3.4, 2.6, 3.3), 0.30)
	s_way.subtract_capsule(Vector3(0.0, 1.3, 1.5), Vector3(0.0, 1.3, 6.2), 1.35, 0.25)
	s_way.subtract_capsule(Vector3(0.0, 1.3, -6.8), Vector3(0.0, 1.3, -0.5), 1.35, 0.25)
	s_way.add_coral_lip(Vector3(0.0, 1.35, 4.35), Vector3.BACK, 1.48, 0.34, 1.0, 0.45)
	for wi: float in [-1.0, 1.0]:
		var wp := Vector3(wi * 3.4, 2.7, 2.2)
		var wd := Vector3(wi * 0.8, 0.15, 0.6).normalized()
		s_way.subtract_capsule(wp - wd * 1.4, wp + wd * 1.4, 0.65, 0.18)
		s_way.add_coral_lip(wp + wd * 0.2, wd, 0.78, 0.22, 1.0, 0.35)
	var r_way: Dictionary = s_way.build_mesh(AABB(Vector3(-6.0, -3.8, -7.2), Vector3(12.0, 9.8, 13.2)), 0.44, mats["hyk_fused"])
	sdf_protos["way_in_pod"] = r_way["mesh"]

	# 2. Host `barnacle_pod` (organic tapered coral root stalk & hanging calcified tendrils — zero square backplate!)
	var s_bp := KHykSdf.new()
	s_bp.noise_amp = 0.10; s_bp.noise_freq = 0.60; s_bp.noise_seed = 23.0
	s_bp.add_coral_capsule(Vector3(0.0, 1.7, -5.8), Vector3(0.0, 1.9, -0.2), 2.05, 1.15)
	s_bp.add_coral_ellipsoid(Vector3(0.0, 1.8, -1.8), Vector3(3.4, 2.8, 2.8), 1.25)
	s_bp.add_coral_ellipsoid(Vector3(0.0, 2.0, 0.4), Vector3(3.8, 3.1, 3.6), 1.25)
	s_bp.add_coral_ellipsoid(Vector3(2.3, 1.4, 0.0), Vector3(2.1, 2.2, 2.2), 0.95)
	s_bp.add_coral_capsule(Vector3(-0.6, -0.2, 0.1), Vector3(-0.3, -3.1, -2.2), 0.65, 0.95)
	s_bp.subtract_ellipsoid(Vector3(0.0, 2.0, 0.4), Vector3(2.7, 2.2, 2.6), 0.25)
	s_bp.subtract_capsule(Vector3(0.0, 2.2, 1.6), Vector3(0.0, 2.4, 5.0), 0.82, 0.20)
	s_bp.add_coral_lip(Vector3(0.0, 2.25, 3.7), Vector3.BACK, 0.95, 0.26, 1.0, 0.38)
	var r_bp: Dictionary = s_bp.build_mesh(AABB(Vector3(-5.2, -3.8, -6.8), Vector3(10.8, 9.4, 11.8)), 0.44, mats["hyk_fused"])
	sdf_protos["barnacle_pod"] = r_bp["mesh"]

	# 3. Host `conch_balcony` (organic flared conch root collar & ventral support ribs — zero square backplate!)
	var s_cb := KHykSdf.new()
	s_cb.noise_amp = 0.08; s_cb.noise_freq = 0.50; s_cb.noise_seed = 37.0
	s_cb.add_coral_capsule(Vector3(0.0, 1.9, -6.0), Vector3(0.0, 2.2, -0.2), 2.20, 1.20)
	s_cb.add_coral_ellipsoid(Vector3(0.0, 2.1, -1.9), Vector3(3.7, 3.0, 3.0), 1.25)
	s_cb.add_coral_ellipsoid(Vector3(0.0, 2.4, 0.8), Vector3(4.4, 3.2, 4.5), 1.30)
	s_cb.add_coral_capsule(Vector3(0.0, 4.8, 0.4), Vector3(0.0, 7.6, -0.2), 1.15, 1.10)
	s_cb.add_coral_capsule(Vector3(0.0, -0.1, 0.6), Vector3(0.0, -2.9, -2.4), 0.72, 1.05)
	s_cb.subtract_ellipsoid(Vector3(0.0, 2.4, 0.8), Vector3(3.3, 2.3, 3.4), 0.28)
	s_cb.subtract_capsule(Vector3(0.0, 1.8, 1.8), Vector3(0.0, 2.0, 6.2), 1.45, 0.25)
	s_cb.add_coral_lip(Vector3(0.0, 1.9, 4.9), Vector3.BACK, 1.62, 0.36, 1.0, 0.48)
	var r_cb: Dictionary = s_cb.build_mesh(AABB(Vector3(-5.8, -3.6, -7.0), Vector3(11.6, 12.2, 13.4)), 0.46, mats["hyk_pod_nacre"])
	sdf_protos["conch_balcony"] = r_cb["mesh"]

	# 4. Vernacular `poor_barnacle_cluster`
	var s_poor := KHykSdf.new()
	s_poor.noise_amp = 0.11; s_poor.noise_freq = 0.68; s_poor.noise_seed = 51.0
	s_poor.add_coral_ellipsoid(Vector3(0.0, 2.6, 0.0), Vector3(5.4, 3.8, 5.2), 0.95)
	s_poor.add_coral_ellipsoid(Vector3(3.4, 1.9, 1.6), Vector3(3.2, 2.7, 3.0), 0.95)
	s_poor.add_coral_ellipsoid(Vector3(-3.1, 2.1, -1.2), Vector3(2.9, 3.0, 2.8), 0.95)
	s_poor.subtract_ellipsoid(Vector3(0.0, 2.4, 0.0), Vector3(4.1, 2.8, 3.9), 0.25)
	s_poor.subtract_capsule(Vector3(0.0, 1.35, 2.0), Vector3(0.0, 1.35, 6.8), 1.25, 0.22)
	s_poor.add_coral_lip(Vector3(0.0, 1.4, 5.0), Vector3.BACK, 1.38, 0.32, 1.0, 0.42)
	s_poor.add_coral_lip(Vector3(0.0, 5.8, 0.0), Vector3.UP, 1.25, 0.35, 1.0, 0.45)
	var r_poor: Dictionary = s_poor.build_mesh(AABB(Vector3(-7.2, -0.6, -6.2), Vector3(14.8, 7.6, 13.0)), 0.46, mats["hyk_barnacle"])
	sdf_protos["poor_barnacle_cluster"] = r_poor["mesh"]

	# 5. Vernacular `mid_pod_lens_dome`
	var s_mid := KHykSdf.new()
	s_mid.noise_amp = 0.07; s_mid.noise_freq = 0.52; s_mid.noise_seed = 67.0
	s_mid.add_coral_ellipsoid(Vector3(0.0, 3.2, 0.0), Vector3(6.2, 4.5, 5.8), 1.15)
	s_mid.add_coral_ellipsoid(Vector3(-3.8, 2.2, 1.4), Vector3(3.0, 2.8, 3.2), 1.05)
	s_mid.subtract_ellipsoid(Vector3(0.0, 3.0, 0.0), Vector3(4.9, 3.4, 4.5), 0.28)
	s_mid.subtract_capsule(Vector3(0.0, 1.45, 2.2), Vector3(0.0, 1.45, 7.4), 1.38, 0.24)
	s_mid.add_coral_lip(Vector3(0.0, 1.5, 5.6), Vector3.BACK, 1.55, 0.36, 1.0, 0.48)
	for a_deg: float in [-52.0, 52.0, 135.0, -135.0]:
		var ar := deg_to_rad(a_deg)
		var wd := Vector3(sin(ar), 0.22, cos(ar)).normalized()
		var wp := Vector3(sin(ar) * 5.6, 3.4, cos(ar) * 5.2)
		s_mid.subtract_capsule(wp - wd * 1.6, wp + wd * 1.6, 0.72, 0.18)
		s_mid.add_coral_lip(wp + wd * 0.2, wd, 0.86, 0.24, 1.0, 0.35)
	var r_mid: Dictionary = s_mid.build_mesh(AABB(Vector3(-7.8, -0.6, -6.8), Vector3(15.2, 8.8, 14.0)), 0.48, mats["hyk_shell"])
	sdf_protos["mid_pod_lens_dome"] = r_mid["mesh"]

	# 6. Vernacular `rich_conch_spire`
	var s_rich := KHykSdf.new()
	s_rich.noise_amp = 0.06; s_rich.noise_freq = 0.48; s_rich.noise_seed = 83.0
	s_rich.add_coral_ellipsoid(Vector3(0.0, 3.6, 0.0), Vector3(6.6, 5.0, 6.4), 1.25)
	s_rich.add_coral_ellipsoid(Vector3(0.4, 7.4, -0.4), Vector3(4.2, 3.8, 4.2), 1.35)
	s_rich.add_coral_capsule(Vector3(0.5, 9.5, -0.5), Vector3(0.7, 14.2, -0.7), 1.35, 1.25)
	s_rich.subtract_ellipsoid(Vector3(0.0, 3.4, 0.0), Vector3(5.2, 3.8, 5.0), 0.30)
	s_rich.subtract_capsule(Vector3(0.0, 1.6, 2.4), Vector3(0.0, 1.6, 8.0), 1.55, 0.28)
	s_rich.add_coral_lip(Vector3(0.0, 1.7, 6.2), Vector3.BACK, 1.82, 0.44, 1.0, 0.58)
	for a_deg: float in [-48.0, 48.0, 110.0, -110.0]:
		var ar := deg_to_rad(a_deg)
		var wd := Vector3(sin(ar), 0.18, cos(ar)).normalized()
		var wp := Vector3(sin(ar) * 5.9, 3.8, cos(ar) * 5.7)
		s_rich.subtract_capsule(wp - wd * 1.8, wp + wd * 1.8, 0.85, 0.20)
		s_rich.add_coral_lip(wp + wd * 0.2, wd, 1.02, 0.28, 1.0, 0.40)
	var r_rich: Dictionary = s_rich.build_mesh(AABB(Vector3(-7.8, -0.6, -7.6), Vector3(15.6, 15.8, 15.6)), 0.50, mats["hyk_shell"])
	sdf_protos["rich_conch_spire"] = r_rich["mesh"]


## Upgrade `.glb` surface families onto our organic `hyk_shell.gdshader` calcareous/barnacle/nacre/ruined-concrete shaders!
func resolve_ys_surface_mat(fam_raw: String, fallback: Material, is_ruin_kit := false) -> Material:
	var fam := fam_raw.trim_suffix("I")
	if fam in ["hkShell", "hkBand", "hkIn"]:
		return mats["hyk_shell_glb"]
	if fam in ["hkBarn", "hkCrust", "hkWet", "hkWeed"]:
		return mats["hyk_barnacle_glb"]
	if fam in ["hkNacre", "hkNacreB", "hkNacreC", "hkConchW", "hkAbaloneW", "hkAbaloneC"]:
		return mats["hyk_nacre_glb"]
	if fam == "hkBone":
		return mats["hyk_bone_glb"]
	if fam == "trav":
		return mats["anc_ruin_wall"] if is_ruin_kit else mats["hyk_bone_glb"]
	if fam in ["hkFloor", "hkMosaic"]:
		return mats["hyk_floor_glb"]
	if fam == "hkGlow":
		return mats["hyk_pearl_lamp"]
	if fam == "hkGlowCool":
		return mats["hyk_pearl_cool"]
	if fam in ["hkLens", "izGlass", "glass"]:
		return mats["hyk_glass_warm"]
	if fam in ["whiteWorn", "white", "concreteR", "concrete", "slab", "skPlate", "skSoffit", "strip", "dot", "sandR", "plaster", "stone", "brick"]:
		return mats["anc_ruin_wall"]
	if fam in ["rubbleK", "rubbleW", "mud", "moss", "turfR", "vine", "rust", "pipeRust", "timber", "verdigris"]:
		return mats["anc_ruin_rubble"]
	if fam in ["dark", "darkGlass", "darkSurf", "winDead", "guts", "stain", "ancDoor"]:
		return mats["anc_ruin_dark"]
	if is_ruin_kit:
		return mats["anc_ruin_wall"]
	return fallback if fallback != null else mats["hyk_shell_glb"]


func build_all(town_root: Node3D, flora: Node) -> void:
	ensure_materials_and_protos()
	var body := StaticBody3D.new()
	body.name = "YsTownColliders"
	town_root.add_child(body)

	# Prepare KratorMultikitCity lazily for ONLY the exact prototypes placed across hosts, sunk_ruins, landmarks & lots!
	multikit = KratorMultikitCity.new("res://data/kits", "ys-ruins")
	multikit.repo_root = repo_root

	var needed_kits := {}
	for h_v: Variant in (laid.get("hosts", []) as Array):
		var h: Dictionary = h_v
		var k := str(h.get("kit", "ys-ruins"))
		needed_kits[k] = true
		multikit.only_protos["%s:%s#0" % [k, str(h["proto"])]] = true

	for sr_v: Variant in (laid.get("sunk_ruins", []) as Array):
		var sr: Dictionary = sr_v
		var k := str(sr.get("kit", "ys-ruins"))
		needed_kits[k] = true
		multikit.only_protos["%s:%s#0" % [k, str(sr["proto"])]] = true

	for lm_v: Variant in (laid.get("landmarks", []) as Array):
		var lm: Dictionary = lm_v
		var k := str(lm.get("kit", ""))
		if k != "" and k != "hykkousoi_sdf" and k != "ys-ruins":
			needed_kits[k] = true
			multikit.only_protos["%s:%s#0" % [k, str(lm["key"])]] = true
		if lm.get("sub_piece") is Dictionary:
			var sp: Dictionary = lm["sub_piece"]
			var sk := str(sp.get("kit", ""))
			if sk != "":
				needed_kits[sk] = true
				multikit.only_protos["%s:%s#0" % [sk, str(sp["key"])]] = true

	needed_kits["hykkousoi"] = true
	multikit.only_protos["hykkousoi:hyk_market_nbhd_1#0"] = true

	for l_v: Variant in (laid.get("lots", []) as Array):
		var l: Dictionary = l_v
		var k := str(l.get("kit", ""))
		if k != "" and k != "hykkousoi_sdf":
			needed_kits[k] = true
			multikit.only_protos["%s:%s#0" % [k, str(l["key"])]] = true

	for kid: String in needed_kits.keys():
		multikit.ensure_kit(kid)

	_build_hosts_and_sunk_ruins(town_root, body, flora)
	_build_lots(town_root, body, flora)
	_build_spans(town_root, body, flora)
	_build_streets_and_aquaculture(town_root, body, flora)


func _add_box_col(body: StaticBody3D, pos: Vector3, size: Vector3, ry := 0.0) -> void:
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	cs.transform = Transform3D(Basis(Vector3.UP, ry), pos)
	body.add_child(cs)
	stats["colliders"] = int(stats["colliders"]) + 1


func _add_cyl_col(body: StaticBody3D, pos: Vector3, rad: float, h: float) -> void:
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = rad
	sh.height = h
	cs.shape = sh
	cs.position = pos
	body.add_child(cs)
	stats["colliders"] = int(stats["colliders"]) + 1


func _add_pearl_sconce(parent: Node3D, pos: Vector3, warm := true, energy := 1.65) -> void:
	var orb := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.24
	sm.height = 0.48
	sm.radial_segments = 10
	sm.rings = 6
	orb.mesh = sm
	orb.position = pos
	orb.material_override = mats["hyk_pearl_lamp"]
	parent.add_child(orb)

	if int(stats["pearl_lamps"]) < 56:
		var lt := OmniLight3D.new()
		lt.position = pos
		lt.light_color = Color(1.0, 0.74, 0.42) if warm else Color(0.32, 0.88, 0.82)
		lt.light_energy = energy
		lt.omni_range = 16.0
		lt.omni_attenuation = 1.3
		lt.shadow_enabled = false
		parent.add_child(lt)
		lamp_nodes.append(lt)
	stats["pearl_lamps"] = int(stats["pearl_lamps"]) + 1


## 1. Build all 44 Ruined Skyscraper Hosts + ~750 Climbing Barnacle Colonies + SDF Pods + 12 Half-Sunk Civic Ruins
func _build_hosts_and_sunk_ruins(town_root: Node3D, body: StaticBody3D, flora: Node) -> void:
	var hosts_node := Node3D.new()
	hosts_node.name = "AncientHostsAndAccretion"
	town_root.add_child(hosts_node)

	var pod_batches := {"way_in_pod": [], "barnacle_pod": [], "conch_balcony": []}
	var barnacle_clump_xfs: Array = []
	var host_proto_batches := {}   # pkey -> Array[Transform3D]

	for h_i in range((laid.get("hosts", []) as Array).size()):
		var H: Dictionary = (laid["hosts"] as Array)[h_i]
		var hx := float(H["x"])
		var hy := float(H["y"])
		var seabed_y := float(H.get("seabed_y", hy))
		var hz := float(H["z"])
		var hry := float(H["ry"])
		var hsc := float(H["scale"])
		var cut_y := float(H["cut_y"])
		var cap_hw := float(H["cap_hw"])
		var kit_id := str(H.get("kit", "ys-ruins"))
		var proto := str(H["proto"])
		var is_full := bool(H.get("full_height", false))
		var is_drowned := bool(H.get("drowned", true))

		if flora != null and flora.has_method("mark_occupied_rect"):
			flora.call("mark_occupied_rect", hx, hz, hry, cap_hw + 9.0, cap_hw + 9.0, 3.0)

		var h_grp := Node3D.new()
		h_grp.name = str(H["id"])
		hosts_node.add_child(h_grp)

		var pkey := "%s:%s#0" % [kit_id, proto]
		var xf := Transform3D(Basis(Vector3.UP, hry).scaled(Vector3.ONE * hsc), Vector3(hx, hy, hz))
		if multikit != null and multikit.protos.has(pkey):
			if not host_proto_batches.has(pkey):
				host_proto_batches[pkey] = []
			(host_proto_batches[pkey] as Array).append(xf)
		else:
			var bm := BoxMesh.new()
			bm.size = Vector3(cap_hw * 1.5, maxf(18.0, cut_y - seabed_y), cap_hw * 1.5)
			var mi_fb := MeshInstance3D.new()
			mi_fb.mesh = bm
			mi_fb.material_override = mats["anc_ruin_wall"]
			mi_fb.position = Vector3(hx, (seabed_y + cut_y) * 0.5, hz)
			mi_fb.rotation.y = hry
			h_grp.add_child(mi_fb)

		# Massive organic SDF reef buttress & Acropora table-coral collar (`y = -4 .. +8 m`) engulfing every drowned skyscraper!
		if is_drowned and sdf_protos.has("host_reef_skirt"):
			var sk_sc := clampf(cap_hw / 12.5, 1.35, 3.25)
			var sk_mi := MeshInstance3D.new()
			sk_mi.name = "OrganicReefSkirt"
			sk_mi.mesh = sdf_protos["host_reef_skirt"]
			sk_mi.transform = Transform3D(Basis(Vector3.UP, hry * 1.7).scaled(Vector3(sk_sc, 1.22, sk_sc)), Vector3(hx, 0.25, hz))
			sk_mi.material_override = mats["hyk_barnacle"]
			h_grp.add_child(sk_mi)

		# 14..26 3D Volcano-Barnacle & Bracket-Coral Colonies climbing `y = -1.5 .. +34 m` up every drowned skyscraper wall!
		var shaft_hw := float(H.get("shaft_hw", cap_hw * 0.72))
		var n_clumps := int(H.get("barnacle_clusters", 18 if is_drowned else 0))
		if is_drowned and n_clumps > 0:
			var rng_b := KRand.Stream.new(KRand.cell(39107, h_i, int(round(hx))))
			var max_by := minf(34.0, maxf(10.0, cut_y - 4.0))
			for bi in range(n_clumps):
				var bang := (float(bi) / float(n_clumps)) * TAU + rng_b.range_f(-0.22, 0.22)
				var by := rng_b.range_f(-1.2, max_by)
				# Concentrate thicker, larger colonies near the waterline (`y = -1..+14 m`) and smaller colonies higher up
				if bi < (n_clumps / 2):
					by = rng_b.range_f(-1.2, 11.5)
				var bsc := rng_b.range_f(0.85, 1.55) * lerpf(1.25, 0.72, clampf(by / 34.0, 0.0, 1.0))
				var ref_r := lerpf(cap_hw * 0.82, shaft_hw * 0.86, clampf((by - 3.5) / 8.0, 0.0, 1.0))
				var face_r := ref_r * rng_b.range_f(0.84, 0.96)
				var bx := hx + cos(bang) * face_r
				var bz := hz + sin(bang) * face_r
				var bry := atan2(cos(bang), sin(bang))
				barnacle_clump_xfs.append(Transform3D(Basis(Vector3.UP, bry).scaled(Vector3.ONE * bsc), Vector3(bx, by, bz)))
				stats["barnacle_colonies"] = int(stats["barnacle_colonies"]) + 1

		# Walkable inhabited floor plate at `way_in_y` + core collider column
		var way_y := float(H.get("way_in_y", 12.5))
		_add_box_col(body, Vector3(hx, way_y - 0.25, hz), Vector3(cap_hw * 1.75, 0.5, cap_hw * 1.75), hry)
		_add_box_col(body, Vector3(hx, (seabed_y + cut_y) * 0.5, hz), Vector3(cap_hw * 0.85, maxf(12.0, cut_y - seabed_y), cap_hw * 0.85), hry)

		# Grown Lily-Pad Wet Landing (`y = +1.0 m`) + coral stalk into seabed
		if H.get("wet_landing") is Dictionary:
			var wl: Dictionary = H["wet_landing"]
			var wx := float(wl["x"])
			var wz := float(wl["z"])
			var pad_m := CylinderMesh.new()
			pad_m.top_radius = 5.2
			pad_m.bottom_radius = 2.1
			pad_m.height = maxf(2.8, 1.15 - seabed_y)
			pad_m.radial_segments = 18
			var p_mi := MeshInstance3D.new()
			p_mi.name = "WetLilyLanding"
			p_mi.mesh = pad_m
			p_mi.position = Vector3(wx, 1.0 - pad_m.height * 0.5, wz)
			p_mi.material_override = mats["hyk_shell"]
			h_grp.add_child(p_mi)
			_add_cyl_col(body, Vector3(wx, 0.85, wz), 5.2, 0.4)
			if bool(H.get("lit", false)):
				_add_pearl_sconce(h_grp, Vector3(wx, 2.3, wz), false, 1.35)

		# Multi-plate SDF accreted pods (`way_in_pod`, `barnacle_pod`, `conch_balcony`)
		for pod_v: Variant in (H.get("accreted_pods", []) as Array):
			var P_pod: Dictionary = pod_v
			var pk := str(P_pod["kind"])
			var py := float(P_pod["plate_y"])
			var ang := float(P_pod["bearing"])
			var off_r := float(P_pod["offset_r"])
			var pr := float(P_pod["radius"]) / 4.1
			var px := hx + cos(ang) * off_r
			var pz := hz + sin(ang) * off_r
			var pry := atan2(cos(ang), sin(ang))
			var p_xf := Transform3D(Basis(Vector3.UP, pry).scaled(Vector3.ONE * pr), Vector3(px, py - 1.0, pz))
			if pod_batches.has(pk):
				(pod_batches[pk] as Array).append(p_xf)
			_add_cyl_col(body, Vector3(px + cos(ang) * 0.6, py - 0.15, pz + sin(ang) * 0.6), 3.6 * pr, 0.35)
			if bool(H.get("lit", false)) and int(P_pod["slot"]) == 0:
				_add_pearl_sconce(h_grp, Vector3(px + cos(ang) * (4.1 * pr), py + 2.4, pz + sin(ang) * (4.1 * pr)), true, 1.65)
			stats["accreted_pods"] = int(stats["accreted_pods"]) + 1

		stats["hosts_placed"] = int(stats["hosts_placed"]) + 1
		if is_drowned:
			stats["drowned_hosts"] = int(stats["drowned_hosts"]) + 1
		if is_full:
			stats["full_height_hosts"] = int(stats["full_height_hosts"]) + 1
		if int(H.get("decay", 1)) == 0 or kit_id == "ancients":
			stats["pristine_white_hosts"] = int(stats["pristine_white_hosts"]) + 1

	# 1B. Half-Sunk Un-Podded Ancient Civic & Industrial Ruins (`sunk_ruins`) standing directly on the lagoon seabed!
	for sr_v: Variant in (laid.get("sunk_ruins", []) as Array):
		var SR: Dictionary = sr_v
		var sx := float(SR["x"])
		var sy := float(SR["y"])
		var sz := float(SR["z"])
		var sry := float(SR["ry"])
		var ssc := float(SR.get("scale", 0.65))
		var scap := float(SR.get("cap_r", 42.0))
		var sh := float(SR.get("h", 45.0))
		var spkey := "%s:%s#0" % [str(SR.get("kit", "ys-ruins")), str(SR["proto"])]

		if flora != null and flora.has_method("mark_occupied_rect"):
			flora.call("mark_occupied_rect", sx, sz, sry, scap + 5.0, scap + 5.0, 2.0)

		if multikit != null and multikit.protos.has(spkey):
			if not host_proto_batches.has(spkey):
				host_proto_batches[spkey] = []
			(host_proto_batches[spkey] as Array).append(
				Transform3D(Basis(Vector3.UP, sry).scaled(Vector3.ONE * ssc), Vector3(sx, sy, sz))
			)

		# Scatter 6 intertidal barnacle-colony clumps clinging tightly to each half-sunk ruin's core masonry (`y = -1.2..+5.5 m`)
		var rng_sr := KRand.Stream.new(KRand.cell(44201, int(stats["sunk_ruins"]), int(round(sz))))
		for sbi in range(6):
			var ba := (float(sbi) / 6.0) * TAU + rng_sr.range_f(-0.25, 0.25)
			var br := scap * ssc * rng_sr.range_f(0.18, 0.31)
			var by2 := rng_sr.range_f(-1.2, 5.4)
			barnacle_clump_xfs.append(
				Transform3D(Basis(Vector3.UP, atan2(cos(ba), sin(ba))).scaled(Vector3.ONE * rng_sr.range_f(0.85, 1.30)),
				Vector3(sx + cos(ba) * br, by2, sz + sin(ba) * br))
			)
			stats["barnacle_colonies"] = int(stats["barnacle_colonies"]) + 1

		_add_cyl_col(body, Vector3(sx, sy + sh * 0.45, sz), scap * 0.62, sh * 0.9)
		stats["sunk_ruins"] = int(stats["sunk_ruins"]) + 1

	# Emit MultiMesh batches for all ruined skyscraper & half-sunk civic ruin surfaces (upgraded through `resolve_ys_surface_mat`!)
	for pkey: String in host_proto_batches.keys():
		if multikit == null or not multikit.protos.has(pkey):
			continue
		var P: Dictionary = multikit.protos[pkey]
		var xfs_h: Array = host_proto_batches[pkey]
		var s_idx := 0
		for s_v: Variant in (P.get("surfaces", []) as Array):
			var S: Dictionary = s_v
			var fam := str(S.get("fam", ""))
			var mat_use := resolve_ys_surface_mat(fam, S.get("material") as Material, true)
			var mm_h := MultiMesh.new()
			mm_h.transform_format = MultiMesh.TRANSFORM_3D
			mm_h.mesh = KratorMultikitCity._surface_mesh(S)
			mm_h.instance_count = xfs_h.size()
			for ii in range(xfs_h.size()):
				mm_h.set_instance_transform(ii, xfs_h[ii])
			var mmi_h := MultiMeshInstance3D.new()
			mmi_h.name = ("RuinHost_%s_s%d" % [pkey, s_idx]).validate_node_name()
			mmi_h.multimesh = mm_h
			mmi_h.material_override = mat_use
			hosts_node.add_child(mmi_h)
			stats["tris"] = int(stats["tris"]) + int(S.get("tris", 0)) * xfs_h.size()
			s_idx += 1

	# Emit batched MultiMeshInstance3D for all ~850 3D climbing volcano-barnacle & bracket-coral colonies!
	if not barnacle_clump_xfs.is_empty() and sdf_protos.has("barnacle_colony_clump"):
		var mm_bc := MultiMesh.new()
		mm_bc.transform_format = MultiMesh.TRANSFORM_3D
		mm_bc.mesh = sdf_protos["barnacle_colony_clump"]
		mm_bc.instance_count = barnacle_clump_xfs.size()
		for i in range(barnacle_clump_xfs.size()):
			mm_bc.set_instance_transform(i, barnacle_clump_xfs[i])
		var mmi_bc := MultiMeshInstance3D.new()
		mmi_bc.name = "ClimbingBarnacleColonies"
		mmi_bc.multimesh = mm_bc
		mmi_bc.material_override = mats["hyk_barnacle"]
		hosts_node.add_child(mmi_bc)

	# Emit batched MultiMeshInstance3D nodes for all host-accreted SDF coral pods!
	for pk: String in pod_batches.keys():
		var xfs: Array = pod_batches[pk]
		if xfs.is_empty() or not sdf_protos.has(pk):
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = sdf_protos[pk]
		mm.instance_count = xfs.size()
		for i in range(xfs.size()):
			mm.set_instance_transform(i, xfs[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "AccretedPods_" + pk
		mmi.multimesh = mm
		mmi.material_override = mats["hyk_pod_nacre"] if pk == "conch_balcony" else mats["hyk_fused"]
		hosts_node.add_child(mmi)


## 2. Build all 164 Hykkousoi Vernacular/Harbour/Mole Lots (`hykkousoi`, `ys-hyk-extra`, `hykkousoi_sdf`) & Foreign Quarter Lots
func _build_lots(town_root: Node3D, body: StaticBody3D, flora: Node) -> void:
	var lots_node := Node3D.new()
	lots_node.name = "WardsAndForeignQuarter"
	town_root.add_child(lots_node)

	var hyk_sdf_batches := {
		"poor_barnacle_cluster": [],
		"mid_pod_lens_dome": [],
		"rich_conch_spire": [],
	}
	var lens_xfs: Array = []
	var kit_lot_batches := {}   # "kit:key#0" -> {"xfs": Array, "is_hyk": bool}

	for l_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = l_v
		var lx := float(L["x"])
		var ly := float(L["y"])
		var lz := float(L["z"])
		var lry := float(L["ry"])
		var lw := float(L.get("w", 15.0))
		var ld := float(L.get("d", 15.0))
		var kit := str(L.get("kit", "hykkousoi_sdf"))
		var key := str(L["key"])
		var cul := str(L.get("culture", "hykkousoi"))

		if flora != null and flora.has_method("mark_occupied_rect"):
			flora.call("mark_occupied_rect", lx, lz, lry, lw * 0.5 + 2.5, ld * 0.5 + 2.5, 2.0)

		# Drowned home-grown coral mole substrate + shell quay wall
		if bool(L.get("drowned_mole", false)):
			var mr := float(L.get("mole_r", 15.0))
			var mole_m := CylinderMesh.new()
			mole_m.top_radius = mr
			mole_m.bottom_radius = mr * 1.24
			mole_m.height = 8.0
			mole_m.radial_segments = 22
			var m_mi := MeshInstance3D.new()
			m_mi.mesh = mole_m
			m_mi.position = Vector3(lx, ly - 4.0, lz)
			m_mi.material_override = mats["hyk_barnacle"]
			lots_node.add_child(m_mi)
			_add_cyl_col(body, Vector3(lx, ly - 0.3, lz), mr, 0.6)

		if kit != "hykkousoi_sdf":
			var fk := "%s:%s#0" % [kit, key]
			var is_hyk_kit := (kit in ["hykkousoi", "ys-hyk-extra"])
			if not kit_lot_batches.has(fk):
				kit_lot_batches[fk] = {"xfs": [], "is_hyk": is_hyk_kit}
			(kit_lot_batches[fk]["xfs"] as Array).append(Transform3D(Basis(Vector3.UP, lry), Vector3(lx, ly, lz)))

			# Seated plinth under dry-land buildings so zero walls float on sloped coastal benches!
			if not bool(L.get("drowned_mole", false)) and ly > 1.0:
				var pl := BoxMesh.new()
				pl.size = Vector3(lw * 0.92, 2.4, ld * 0.92)
				var pl_mi := MeshInstance3D.new()
				pl_mi.mesh = pl
				pl_mi.position = Vector3(lx, ly - 1.22, lz)
				pl_mi.rotation.y = lry
				pl_mi.material_override = mats["hyk_barnacle"] if is_hyk_kit else mats["anc_ruin_wall"]
				lots_node.add_child(pl_mi)

			_add_box_col(body, Vector3(lx, ly + 3.8, lz), Vector3(lw * 0.88, 7.6, ld * 0.88), lry)
			if cul == "hykkousoi":
				if bool(L.get("lit", false)) and (int(stats["hyk_lots"]) % 3 == 0):
					var fwd_k := Vector3(sin(lry), 0.0, cos(lry))
					_add_pearl_sconce(lots_node, Vector3(lx, ly + 2.8, lz) + fwd_k * (ld * 0.48), true, 1.35)
				stats["hyk_lots"] = int(stats["hyk_lots"]) + 1
			else:
				stats["foreign_lots"] = int(stats["foreign_lots"]) + 1
			continue

		# Organic SDF grown Hykkousoi shell cluster
		var proto_k := "mid_pod_lens_dome"
		if key.find("poor") >= 0:
			proto_k = "poor_barnacle_cluster"
		elif key.find("rich") >= 0:
			proto_k = "rich_conch_spire"

		var sc_x := clampf(lw / 14.5, 0.84, 1.24)
		var sc_z := clampf(ld / 14.5, 0.84, 1.24)
		var sc_y := (sc_x + sc_z) * 0.5 * (0.92 + 0.06 * float(int(L.get("variant", 0)) % 3))
		(hyk_sdf_batches[proto_k] as Array).append(
			Transform3D(Basis(Vector3.UP, lry).scaled(Vector3(sc_x, sc_y, sc_z)), Vector3(lx, ly - 0.15, lz))
		)
		if proto_k == "mid_pod_lens_dome":
			lens_xfs.append(Transform3D(Basis(Vector3.UP, lry).scaled(Vector3.ONE * sc_x), Vector3(lx, ly + 7.1 * sc_y, lz)))

		var fwd_v := Vector3(sin(lry), 0.0, cos(lry))
		var side_v := Vector3(cos(lry), 0.0, -sin(lry))
		_add_box_col(body, Vector3(lx, ly - 0.2, lz), Vector3(lw, 0.45, ld), lry)
		_add_box_col(body, Vector3(lx, ly + 2.8, lz) - fwd_v * (ld * 0.36), Vector3(lw * 0.78, 5.6, 0.9), lry)
		_add_box_col(body, Vector3(lx, ly + 2.8, lz) + side_v * (lw * 0.38), Vector3(0.9, 5.6, ld * 0.72), lry)
		_add_box_col(body, Vector3(lx, ly + 2.8, lz) - side_v * (lw * 0.38), Vector3(0.9, 5.6, ld * 0.72), lry)
		stats["hyk_lots"] = int(stats["hyk_lots"]) + 1

	# Emit MultiMeshes for organic SDF Hykkousoi shells
	var proto_mats := {
		"poor_barnacle_cluster": mats["hyk_barnacle"],
		"mid_pod_lens_dome": mats["hyk_shell"],
		"rich_conch_spire": mats["hyk_nacre"],
	}
	for pk: String in hyk_sdf_batches.keys():
		var xfs: Array = hyk_sdf_batches[pk]
		if xfs.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = sdf_protos[pk]
		mm.instance_count = xfs.size()
		for i in range(xfs.size()):
			mm.set_instance_transform(i, xfs[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "HykVernacular_" + pk
		mmi.multimesh = mm
		mmi.material_override = proto_mats[pk]
		lots_node.add_child(mmi)

	if not lens_xfs.is_empty():
		var lm := SphereMesh.new()
		lm.radius = 1.65; lm.height = 1.25; lm.is_hemisphere = true; lm.radial_segments = 16; lm.rings = 6
		var mm_l := MultiMesh.new()
		mm_l.transform_format = MultiMesh.TRANSFORM_3D
		mm_l.mesh = lm
		mm_l.instance_count = lens_xfs.size()
		for i in range(lens_xfs.size()):
			mm_l.set_instance_transform(i, lens_xfs[i])
		var mmi_l := MultiMeshInstance3D.new()
		mmi_l.name = "HammamGlassLensDomes"
		mmi_l.multimesh = mm_l
		mmi_l.material_override = mats["hyk_glass_warm"]
		lots_node.add_child(mmi_l)

	# Emit MultiMesh batches for packed `.glb` Hykkousoi & Foreign Quarter buildings!
	for fk: String in kit_lot_batches.keys():
		if multikit == null or not multikit.protos.has(fk):
			continue
		var P_lot: Dictionary = multikit.protos[fk]
		var binfo: Dictionary = kit_lot_batches[fk]
		var xfs_f: Array = binfo["xfs"]
		var is_hyk: bool = bool(binfo["is_hyk"])
		var s_i := 0
		for s_v: Variant in (P_lot.get("surfaces", []) as Array):
			var S: Dictionary = s_v
			var mat_l: Material = S["material"]
			if is_hyk:
				mat_l = resolve_ys_surface_mat(str(S.get("fam", "")), mat_l, false)
			var mm_f := MultiMesh.new()
			mm_f.transform_format = MultiMesh.TRANSFORM_3D
			mm_f.mesh = KratorMultikitCity._surface_mesh(S)
			mm_f.instance_count = xfs_f.size()
			for i in range(xfs_f.size()):
				mm_f.set_instance_transform(i, xfs_f[i])
			var mmi_f := MultiMeshInstance3D.new()
			mmi_f.name = ("KitLot_%s_s%d" % [fk, s_i]).validate_node_name()
			mmi_f.multimesh = mm_f
			mmi_f.material_override = mat_l
			lots_node.add_child(mmi_f)
			stats["tris"] = int(stats["tris"]) + int(S.get("tris", 0)) * xfs_f.size()
			s_i += 1


## 3. Build all 32 Trabecular & Catenary Bone-Rib Spans + Single Articulated Amphitriton Drawbridge
func _build_spans(town_root: Node3D, body: StaticBody3D, flora: Node) -> void:
	var spans_node := Node3D.new()
	spans_node.name = "BoneRibSpans"
	town_root.add_child(spans_node)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_geom := false

	for sp_v: Variant in (laid.get("spans", []) as Array):
		var sp: Dictionary = sp_v
		var a_arr: Array = sp["a"]
		var b_arr: Array = sp["b"]
		var p_a := Vector3(float(a_arr[0]), float(a_arr[1]), float(a_arr[2]))
		var p_b := Vector3(float(b_arr[0]), float(b_arr[1]), float(b_arr[2]))
		var rise := float(sp.get("arch_rise", 4.2))
		var bw := float(sp.get("width", 4.6))
		var is_draw := (str(sp.get("kind", "")) == "drawbridge")

		if flora != null and flora.has_method("mark_occupied_line"):
			flora.call("mark_occupied_line", [[p_a.x, p_a.z], [p_b.x, p_b.z]], bw * 0.6 + 2.0)

		var horiz := Vector3(p_b.x - p_a.x, 0.0, p_b.z - p_a.z)
		var span_len := maxf(horiz.length(), 1.0)
		var fwd := horiz / span_len
		var side := Vector3(-fwd.z, 0.0, fwd.x)
		var yaw := atan2(fwd.x, fwd.z)

		var segs := maxi(10, int(ceilf(span_len / 7.5)))
		for i in range(segs):
			var t0 := float(i) / float(segs)
			var t1 := float(i + 1) / float(segs)
			var y0 := lerpf(p_a.y, p_b.y, t0) + rise * sin(t0 * PI)
			var y1 := lerpf(p_a.y, p_b.y, t1) + rise * sin(t1 * PI)
			var c0 := Vector3(lerpf(p_a.x, p_b.x, t0), y0, lerpf(p_a.z, p_b.z, t0))
			var c1 := Vector3(lerpf(p_a.x, p_b.x, t1), y1, lerpf(p_a.z, p_b.z, t1))

			_emit_bridge_segment(st, c0, c1, side, bw, is_draw, (i % (3 if is_draw else 4)) == 1)
			has_geom = true

			var mid := (c0 + c1) * 0.5
			var d_seg := c1 - c0
			var seg_l := d_seg.length()
			var pitch := -asin(clampf(d_seg.y / maxf(seg_l, 0.01), -0.95, 0.95))
			var cs := CollisionShape3D.new()
			var bsh := BoxShape3D.new()
			bsh.size = Vector3(bw, 0.55, seg_l + 0.35)
			cs.shape = bsh
			cs.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch), mid - Vector3(0.0, 0.22, 0.0))
			body.add_child(cs)
			stats["colliders"] = int(stats["colliders"]) + 1

		if is_draw:
			var quay_m := BoxMesh.new()
			quay_m.size = Vector3(210.0, 5.2, 28.0)
			var q_mi := MeshInstance3D.new()
			q_mi.name = "MainMarketDrawbridgeQuay"
			q_mi.mesh = quay_m
			q_mi.position = Vector3(p_a.x + 12.0, p_a.y - 2.65, p_a.z - 10.5)
			q_mi.rotation.y = 0.0
			q_mi.material_override = mats["hyk_travertine"]
			spans_node.add_child(q_mi)
			_add_box_col(body, q_mi.position, quay_m.size, 0.0)
			for sgn_g: float in [-1.0, 1.0]:
				var gp := p_a + side * (sgn_g * (bw * 0.5 + 4.8)) - fwd * 2.5
				KHyk.build({"kind": "table_coral_canopy", "seed": 30811 + int(sgn_g + 2.0)}, mats, spans_node).position = Vector3(gp.x, p_a.y - 0.15, gp.z)
				_add_pearl_sconce(spans_node, gp + Vector3(0.0, 3.8, 0.0), true, 2.2)
			for k_l: float in [0.25, 0.50, 0.75]:
				var lp := p_a.lerp(p_b, k_l) + Vector3(0.0, rise * sin(k_l * PI) + 3.6, 0.0)
				_add_pearl_sconce(spans_node, lp, true, 2.1)

		stats["spans"] = int(stats["spans"]) + 1

	if has_geom:
		st.generate_normals()
		var am := st.commit()
		var mi := MeshInstance3D.new()
		mi.name = "TrabecularBoneRibBridges"
		mi.mesh = am
		mi.material_override = mats["hyk_bone"]
		spans_node.add_child(mi)


static func _emit_bridge_segment(st: SurfaceTool, c0: Vector3, c1: Vector3, side: Vector3, bw: float, is_draw: bool, with_rib_arch := false) -> void:
	var hw := bw * 0.5
	var th := 0.60 if not is_draw else 0.85
	var tl0 := c0 - side * hw; var tr0 := c0 + side * hw
	var tl1 := c1 - side * hw; var tr1 := c1 + side * hw
	var bl0 := tl0 - Vector3(0.0, th, 0.0); var br0 := tr0 - Vector3(0.0, th, 0.0)
	var bl1 := tl1 - Vector3(0.0, th, 0.0); var br1 := tr1 - Vector3(0.0, th, 0.0)

	_add_quad_cw(st, tl0, tr0, tr1, tl1, Vector3.UP)
	_add_quad_cw(st, bl1, br1, br0, bl0, Vector3.DOWN)
	_add_quad_cw(st, bl0, tl0, tl1, bl1, -side)
	_add_quad_cw(st, tr0, br0, br1, tr1, side)

	var rib_drop := 2.4 if is_draw else 1.55
	for sgn: float in [-1.0, 1.0]:
		var rail_off := side * (sgn * (hw + 0.16))
		var rl0 := c0 + side * (sgn * (hw - 0.12)); var rl1 := c1 + side * (sgn * (hw - 0.12))
		var rt0 := c0 + rail_off + Vector3(0.0, 1.28, 0.0); var rt1 := c1 + rail_off + Vector3(0.0, 1.28, 0.0)
		_add_quad_cw(st, rl0, rt0, rt1, rl1, -side * sgn)
		_add_quad_cw(st, rt0, rl0, rl1, rt1, side * sgn)

		var kb0 := c0 + side * (sgn * hw * 0.68) - Vector3(0.0, th + rib_drop, 0.0)
		var kb1 := c1 + side * (sgn * hw * 0.68) - Vector3(0.0, th + rib_drop, 0.0)
		var kt0 := c0 + side * (sgn * hw * 0.88) - Vector3(0.0, th, 0.0)
		var kt1 := c1 + side * (sgn * hw * 0.88) - Vector3(0.0, th, 0.0)
		_add_quad_cw(st, kb0, kt0, kt1, kb1, -side * sgn)
		_add_quad_cw(st, kt0, kb0, kb1, kt1, side * sgn)

	if with_rib_arch:
		var arch_h := 4.4 if is_draw else 3.4
		var n_a := 6
		var fwd_seg := (c1 - c0) * 0.36
		var cm := (c0 + c1) * 0.5
		for ai in range(n_a):
			var u0 := float(ai) / float(n_a) * PI
			var u1 := float(ai + 1) / float(n_a) * PI
			var p0 := cm - side * (cos(u0) * (hw + 0.35)) + Vector3(0.0, sin(u0) * arch_h, 0.0)
			var p1 := cm - side * (cos(u1) * (hw + 0.35)) + Vector3(0.0, sin(u1) * arch_h, 0.0)
			var n_up := Vector3(0.0, sin((u0 + u1) * 0.5), 0.0) - side * cos((u0 + u1) * 0.5)
			_add_quad_cw(st, p0 - fwd_seg * 0.5, p0 + fwd_seg * 0.5, p1 + fwd_seg * 0.5, p1 - fwd_seg * 0.5, n_up)
			_add_quad_cw(st, p0 + fwd_seg * 0.5, p0 - fwd_seg * 0.5, p1 - fwd_seg * 0.5, p1 + fwd_seg * 0.5, -n_up)


static func _add_quad_cw(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n_out: Vector3) -> void:
	var cr := (b - a).cross(c - a)
	st.set_color(Color.WHITE)
	if cr.dot(n_out) > 0.0:
		st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(a)
		st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(c)
		st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(b)
		st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(a)
		st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(d)
		st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(c)
	else:
		st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(a)
		st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(b)
		st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(c)
		st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(a)
		st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(c)
		st.set_uv(Vector2(1.0, 0.88)); st.add_vertex(d)


## 4. Ground-hugging shell-paved avenues & NE Lagoon Aquaculture Ring-Pens
func _build_streets_and_aquaculture(town_root: Node3D, body: StaticBody3D, flora: Node) -> void:
	var works_node := Node3D.new()
	works_node.name = "StreetsAndAquaculture"
	town_root.add_child(works_node)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_st := false
	for w_v: Variant in (laid.get("ways", []) as Array):
		var W: Dictionary = w_v
		var pts: Array = W["pts"]
		var hw := float(W.get("w", 8.0)) * 0.5
		if flora != null and flora.has_method("mark_occupied_line"):
			flora.call("mark_occupied_line", pts, hw + 2.0)
		for i in range(pts.size() - 1):
			var p0: Array = pts[i]
			var p1: Array = pts[i + 1]
			var a2 := Vector2(float(p0[0]), float(p0[1]))
			var b2 := Vector2(float(p1[0]), float(p1[1]))
			var steps := maxi(2, int(ceilf(a2.distance_to(b2) / 6.0)))
			var dir2 := (b2 - a2).normalized()
			var n2 := Vector2(-dir2.y, dir2.x)
			for k in range(steps):
				var q0 := a2.lerp(b2, float(k) / float(steps))
				var q1 := a2.lerp(b2, float(k + 1) / float(steps))
				var l0 := q0 - n2 * hw; var r0 := q0 + n2 * hw
				var l1 := q1 - n2 * hw; var r1 := q1 + n2 * hw
				var yl0 := float(ground.call("height_at", l0.x, l0.y)) + 0.09
				var yr0 := float(ground.call("height_at", r0.x, r0.y)) + 0.09
				var yl1 := float(ground.call("height_at", l1.x, l1.y)) + 0.09
				var yr1 := float(ground.call("height_at", r1.x, r1.y)) + 0.09
				_add_quad_cw(st, Vector3(l0.x, yl0, l0.y), Vector3(r0.x, yr0, r0.y), Vector3(r1.x, yr1, r1.y), Vector3(l1.x, yl1, l1.y), Vector3.UP)
				has_st = true
	if has_st:
		st.generate_normals()
		var mi_st := MeshInstance3D.new()
		mi_st.name = "ShellPavedStreets"
		mi_st.mesh = st.commit()
		mi_st.material_override = mats["hyk_floor"]
		works_node.add_child(mi_st)

	var pens: Array = laid.get("aquaculture", [])
	if not pens.is_empty():
		var ring_m := TorusMesh.new()
		ring_m.inner_radius = 16.5
		ring_m.outer_radius = 19.0
		ring_m.rings = 24
		ring_m.ring_segments = 10
		var mm_p := MultiMesh.new()
		mm_p.transform_format = MultiMesh.TRANSFORM_3D
		mm_p.mesh = ring_m
		mm_p.instance_count = pens.size()
		for i in range(pens.size()):
			var P: Dictionary = pens[i]
			var px := float(P["x"])
			var pz := float(P["z"])
			mm_p.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(px, 0.25, pz)))
			_add_cyl_col(body, Vector3(px, 0.2, pz), 1.5, 1.2)
			stats["aquaculture_pens"] = int(stats["aquaculture_pens"]) + 1
		var mmi_p := MultiMeshInstance3D.new()
		mmi_p.name = "AquacultureShellWeirs"
		mmi_p.multimesh = mm_p
		mmi_p.material_override = mats["hyk_barnacle"]
		works_node.add_child(mmi_p)
