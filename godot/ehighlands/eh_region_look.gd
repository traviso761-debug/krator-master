extends Node3D
## EAST HIGHLANDS (`ehighlands`) PUNA & SCARP FAUNA, ENDEMIC INVERTEBRATES & TRADE SETPIECES
## (`godot/ehighlands/eh_region_look.gd`).
##
## Populates all 7 walkable East Highlands testbed stations (`face`, `mixed`, `plateau`, `lesser`,
## `montane`, `tiguantin`, `treeline`) with 100%-terrestrial regional guilds + signature endemics:
##   - Dry High-Puna Guild (`plateau`, `tiguantin`, `lesser`): Guari puna herds (`cushion-llama`,
##     `alpaca`, wild cinnamon `vicuna`), rocky-outcrop `plateau-viscacha`, shallow-seep `flamingo`,
##     soaring `mountain-condor`, ridge-stalking `thin-air-puma` (`res://data/guari/fauna/fauna.glb`).
##   - Wet Scarp & Montane Transhumance Guild (`face`, `mixed`, `montane`, `treeline`): Hill Talei
##     upland flocks (`sheep`, `goat`, compact Ausari `horse` ponies), crag `ridge-ibex` &
##     `cliff-sheep`, and soaring `crag-eagle` (`res://data/hill_talei/fauna/fauna.glb`).
##   - Signature Endemics (`biomes/ehighlands/PLAN-PLATEAU.md` & `FAUNA-CENSUS.md`):
##       * `pallidine_root_moth` (*Hepialus pallidinus* — host of the prized *Wormwick* caterpillar fungus)
##       * `pallidine_cliff_bee` (*Bombus tiguantinus* — cliff stone-honey pollinator of *glasstower* stands)
##   - Grounded Pan-Cultural Trade Cargo Setpieces (`tiguantin_cushion_wool_bale.glb`,
##     `wormwick_fungus_lacquer_caddy.glb`, `stone_honey_jar_crate.glb`, `highland_wool_fleece_bale.glb`)
##     with canonical `KScript` drystone boundary steles (`0` English `Label3D`s, `0` bioluminescence,
##     matte organic roughness `>= 0.80`, proud glossy 3D gaze eyes `roughness <= 0.03`).

const RfGeo := preload("res://rift/rf_alien_flora.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RsFaunaSites := preload("res://ring_sea_hyperjungle/rs_fauna_and_sites.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const PUNA_STATIONS := ["plateau", "tiguantin", "lesser"]
const SCARP_STATIONS := ["face", "mixed", "montane", "treeline"]

const GUARI_KEYS := ["cushion-llama", "alpaca", "flamingo", "plateau-viscacha", "mountain-condor", "thin-air-puma"]
const TALEI_KEYS := ["horse", "sheep", "goat", "cliff-sheep", "ridge-ibex", "crag-eagle"]

static var _guari_loader: KratorVehiclesLoader = null
static var _talei_loader: KratorVehiclesLoader = null
static var _glb_cache: Dictionary = {}

var _root: Node3D = null
var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _active_station := ""
var _active_sampler: RefCounted = null
var _clock := 0.0
var _walkers: Array = []
var _flyers: Array = []
var _insects: Array = []
var last_stats: Dictionary = {}


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "ehighlands"


func _ready() -> void:
	_root = Node3D.new()
	_root.name = "EhRegionLookRoot"
	add_child(_root)
	set_process(true)


func clear_pass() -> void:
	_active_station = ""
	_active_sampler = null
	_walkers.clear()
	_flyers.clear()
	_insects.clear()
	if _root != null:
		for ch: Node in _root.get_children():
			_root.remove_child(ch)
			ch.free()
		_root.visible = false


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	if not FileAccess.file_exists(abs_path):
		return null
	return RfGeo._tex(abs_path, role, _tex_cache)


static func _ensure_pack_loaders() -> void:
	RsFaunaSites._ensure_vloader_only()
	if _guari_loader == null:
		var g_dir := "res://data/guari/fauna" if FileAccess.file_exists("res://data/guari/fauna/fauna.glb") else "res://data/vehicles"
		_guari_loader = KratorVehiclesLoader.new(g_dir)
		_guari_loader.bevel = false
		for k: String in GUARI_KEYS:
			_guari_loader.only_protos["fauna:" + k + "#0"] = true
		_guari_loader.ensure_collection("fauna")
	if _talei_loader == null:
		var t_dir := "res://data/hill_talei/fauna" if FileAccess.file_exists("res://data/hill_talei/fauna/fauna.glb") else "res://data/vehicles"
		_talei_loader = KratorVehiclesLoader.new(t_dir)
		_talei_loader.bevel = false
		for k2: String in TALEI_KEYS:
			_talei_loader.only_protos["fauna:" + k2 + "#0"] = true
		_talei_loader.ensure_collection("fauna")


func _ensure_materials() -> void:
	_ensure_pack_loaders()
	if not _mats.is_empty():
		return
	var lib_dir := _repo_root() + "/core/materials/library/"
	var tf := Callable(self, "_tex")
	RsFaunaSites.ensure_shared_fauna_pbr_mats(lib_dir, tf)

	_mats["fleece_cream"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.84, 0.80, 0.72), 0.86, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_mats["fleece_alpaca"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.36, 0.28, 0.23), 0.86, 0.0, Vector3(1.9, 1.9, 1.9), true)
	_mats["fleece_vicuna"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.76, 0.52, 0.31), 0.84, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_mats["hide_ibex"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.45, 0.39, 0.33), 0.83, 0.0, Vector3(1.7, 1.7, 1.7), true)
	_mats["hide_pony"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.42, 0.30, 0.22), 0.82, 0.0, Vector3(1.6, 1.6, 1.6), true)
	_mats["hide_puma"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.68, 0.56, 0.40), 0.80, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_mats["fur_viscacha"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tf, Color(0.54, 0.52, 0.46), 0.85, 0.0, Vector3(2.1, 2.1, 2.1), true)
	_mats["plumage_flamingo"] = OhFauna.make_pbr(lib_dir + "organic.scale.terracotta", tf, Color(0.88, 0.56, 0.54), 0.80, 0.0, Vector3(2.2, 2.2, 2.2), true)
	_mats["plumage_raptor"] = OhFauna.make_pbr(lib_dir + "organic.scale", tf, Color(0.24, 0.23, 0.22), 0.82, 0.0, Vector3(2.0, 2.0, 2.0), true)
	_mats["drystone_rock"] = OhFauna.make_pbr(lib_dir + "rock.cliff", tf, Color(0.58, 0.55, 0.50), 0.86, 0.0, Vector3(0.24, 0.24, 0.24), true)

	var moth_mat := StandardMaterial3D.new()
	moth_mat.vertex_color_use_as_albedo = true
	moth_mat.roughness = 0.86
	moth_mat.metallic = 0.0
	moth_mat.metallic_specular = 0.12
	moth_mat.clearcoat_enabled = false
	moth_mat.emission_enabled = false
	moth_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats["moth_vcol"] = moth_mat

	var bee_mat := StandardMaterial3D.new()
	bee_mat.vertex_color_use_as_albedo = true
	bee_mat.roughness = 0.84
	bee_mat.metallic = 0.0
	bee_mat.metallic_specular = 0.14
	bee_mat.clearcoat_enabled = false
	bee_mat.emission_enabled = false
	bee_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats["bee_vcol"] = bee_mat


func _mat_for_species(species_key: String) -> Material:
	match species_key:
		"cushion-llama", "sheep":
			return _mats["fleece_cream"]
		"alpaca":
			return _mats["fleece_alpaca"]
		"vicuna":
			return _mats["fleece_vicuna"]
		"goat", "cliff-sheep", "ridge-ibex":
			return _mats["hide_ibex"]
		"horse":
			return _mats["hide_pony"]
		"thin-air-puma":
			return _mats["hide_puma"]
		"plateau-viscacha":
			return _mats["fur_viscacha"]
		"flamingo":
			return _mats["plumage_flamingo"]
		"mountain-condor", "crag-eagle":
			return _mats["plumage_raptor"]
	return _mats["hide_ibex"]


func _instantiate_pack_animal(species_key: String, use_guari: bool) -> Node3D:
	var proto_key := "cushion-llama" if species_key == "vicuna" else species_key
	var ldr: KratorVehiclesLoader = _guari_loader if use_guari else _talei_loader
	var rec := ldr.get_proto("fauna", proto_key, 0) if ldr != null else {}
	if rec.is_empty():
		rec = RsFaunaSites._vloader.get_proto("fauna", proto_key, 0) if RsFaunaSites._vloader != null else {}
	if rec.is_empty():
		return null

	var root := Node3D.new()
	root.name = ("EhFauna_" + species_key).validate_node_name()
	var am := ArrayMesh.new()
	var has_eye := false
	var fallback_mat := _mat_for_species(species_key)
	for s_v: Variant in rec.get("surfaces", []):
		var sd: Dictionary = s_v
		var si := am.get_surface_count()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sd["arrays"])
		var fam := str(sd.get("fam", "")).to_lower()
		var mat: Material = fallback_mat
		if fam.contains("eye") or fam.contains("cornea") or fam.contains("pupil"):
			mat = RsFaunaSites._glossy_eye_mat
			has_eye = true
		am.surface_set_material(si, mat)

	var mi := MeshInstance3D.new()
	mi.name = "BodyMesh"
	mi.mesh = am
	root.add_child(mi)

	if not has_eye:
		RsFaunaSites.attach_head_glossy_eyes(root, am, RsFaunaSites._glossy_eye_mat)

	if species_key == "vicuna":
		root.scale = Vector3(0.84, 0.90, 0.88)
	elif species_key == "horse":
		root.scale = Vector3(0.82, 0.80, 0.82)
	root.set_meta("species", species_key)
	root.set_meta("krator", {"id": species_key, "class": "fauna", "biome": "ehighlands"})
	return root


func _build_pallidine_endemic(species_key: String, seed_i: int) -> Dictionary:
	var is_moth := (species_key == "pallidine_root_moth")
	var root := Node3D.new()
	root.name = ("EhEndemic_" + species_key + "_" + str(seed_i % 997)).validate_node_name()
	var mat: Material = _mats["moth_vcol"] if is_moth else _mats["bee_vcol"]

	# Continuous OrganicLoft velvet body + 6 jointed legs (`0` disconnected cylinders!)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body_len := 0.34 if is_moth else 0.22
	var c_head := OrganicLoft.srgb(0.32, 0.24, 0.18) if is_moth else OrganicLoft.srgb(0.10, 0.09, 0.09)
	var c_thor := OrganicLoft.srgb(0.58, 0.44, 0.28) if is_moth else OrganicLoft.srgb(0.76, 0.46, 0.14)
	var c_abd1 := OrganicLoft.srgb(0.46, 0.38, 0.30) if is_moth else OrganicLoft.srgb(0.11, 0.10, 0.10)
	var c_abd2 := OrganicLoft.srgb(0.64, 0.54, 0.38) if is_moth else OrganicLoft.srgb(0.82, 0.58, 0.18)

	OrganicLoft.append_tube_to_st(st, [
		Vector3(0.0, 0.02, body_len * 0.48),
		Vector3(0.0, 0.03, body_len * 0.24),
		Vector3(0.0, 0.035, 0.02),
		Vector3(0.0, 0.025, -body_len * 0.26),
		Vector3(0.0, 0.015, -body_len * 0.52),
	], [
		0.034 if is_moth else 0.028,
		0.062 if is_moth else 0.054,
		0.058 if is_moth else 0.056,
		0.052 if is_moth else 0.050,
		0.014,
	], [c_head, c_thor, c_abd1, c_abd2, c_abd1], 10, 2)

	# 6 jointed legs + 2 antennae welded into the thorax/head
	for sgn: float in [-1.0, 1.0]:
		OrganicLoft.append_tube_to_st(st, [
			Vector3(sgn * 0.018, 0.035, body_len * 0.42),
			Vector3(sgn * 0.055, 0.075, body_len * 0.58),
			Vector3(sgn * 0.095, 0.095, body_len * 0.70),
		], [0.008, 0.006, 0.003], [c_head, c_thor, c_abd2], 6, 1)
		for li: int in range(3):
			var lz := body_len * (0.24 - float(li) * 0.16)
			OrganicLoft.append_tube_to_st(st, [
				Vector3(sgn * 0.034, 0.02, lz),
				Vector3(sgn * 0.088, -0.015, lz + (0.03 - float(li) * 0.03)),
				Vector3(sgn * 0.115, -0.068, lz + (0.04 - float(li) * 0.04)),
			], [0.010, 0.007, 0.004], [c_thor, c_abd1, c_head], 6, 1)

	st.generate_tangents()
	var body_am := st.commit()
	body_am.surface_set_material(0, mat)
	var body_mi := MeshInstance3D.new()
	body_mi.name = "BodyAndLegs"
	body_mi.mesh = body_am
	root.add_child(body_mi)

	# Proud glossy 3D compound eyes (`roughness = 0.028`)
	var eye_sph := SphereMesh.new()
	var er := 0.016 if is_moth else 0.013
	eye_sph.radius = er
	eye_sph.height = er * 2.0
	eye_sph.radial_segments = 8
	eye_sph.rings = 5
	eye_sph.material = RsFaunaSites._compound_eye_mat
	for sgn_e: float in [-1.0, 1.0]:
		var emi := MeshInstance3D.new()
		emi.name = "CompoundEye_%s" % ("L" if sgn_e < 0.0 else "R")
		emi.mesh = eye_sph
		emi.position = Vector3(sgn_e * 0.028, 0.034, body_len * 0.43)
		root.add_child(emi)

	# Articulated fore/hind wings on left/right pivots
	var wings: Array[Node3D] = []
	var w_span := 0.30 if is_moth else 0.15
	var w_chord := 0.18 if is_moth else 0.075
	var c_w_in := OrganicLoft.srgb(0.68, 0.54, 0.34) if is_moth else OrganicLoft.srgb(0.76, 0.74, 0.68)
	var c_w_out := OrganicLoft.srgb(0.38, 0.32, 0.27) if is_moth else OrganicLoft.srgb(0.58, 0.56, 0.52)
	for sgn_w: float in [-1.0, 1.0]:
		var wp := Node3D.new()
		wp.name = "WingPivot_%s" % ("L" if sgn_w < 0.0 else "R")
		wp.position = Vector3(sgn_w * 0.038, 0.045, body_len * 0.16)
		var wst := SurfaceTool.new()
		wst.begin(Mesh.PRIMITIVE_TRIANGLES)
		OrganicLoft.append_tube_to_st(wst, [
			Vector3.ZERO,
			Vector3(sgn_w * w_span * 0.52, 0.012, 0.02),
			Vector3(sgn_w * w_span, 0.004, -0.03),
		], [w_chord * 0.42, w_chord * 0.55, w_chord * 0.16], [c_w_in, c_w_out, c_w_in], 6, 1)
		wst.generate_tangents()
		var wam := wst.commit()
		wam.surface_set_material(0, mat)
		var wmi := MeshInstance3D.new()
		wmi.mesh = wam
		wmi.scale = Vector3(1.0, 0.14, 1.0)
		wp.add_child(wmi)
		root.add_child(wp)
		wings.append(wp)

	root.set_meta("species", species_key)
	root.set_meta("krator", {"id": species_key, "class": "fauna", "biome": "ehighlands"})
	return {"root": root, "wings": wings}


func _load_glb_template(res_path: String) -> Node3D:
	if _glb_cache.has(res_path):
		return _glb_cache[res_path]
	var abs_p := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_p) or KratorGalleryNav.is_lfs_pointer(abs_p):
		_glb_cache[res_path] = null
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	st.base_path = abs_p.get_base_dir()
	if doc.append_from_file(abs_p, st) != OK:
		_glb_cache[res_path] = null
		return null
	var root := doc.generate_scene(st) as Node3D
	if root != null:
		RsFaunaSites._upgrade_glossy_eyes_recursive(root)
	_glb_cache[res_path] = root
	return root


func _find_ground_spot(
	sampler: RefCounted,
	cx: float,
	cz: float,
	search_r: float,
	want_shallow_water: bool,
	max_slope_drop: float,
	seed_i: int
) -> Vector3:
	var bx: Vector4 = sampler.get("core_box")
	for step_i: int in range(32):
		var wx := cx
		var wz := cz
		if step_i > 0:
			var a := float(step_i) * 2.39996 + float(seed_i % 29) * 0.27
			var rr := search_r * sqrt(float(step_i) / 32.0)
			wx = clampf(cx + cos(a) * rr, bx.x + 20.0, bx.z - 20.0)
			wz = clampf(cz + sin(a) * rr, bx.y + 20.0, bx.w - 20.0)
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		if not is_finite(gh):
			continue
		if want_shallow_water:
			if wh > -8500.0 and gh <= wh + 0.15 and gh >= wh - 0.55:
				return Vector3(wx, maxf(gh, wh - 0.14), wz)
			continue
		if wh > -8500.0 and gh < wh + 0.45:
			continue
		var h_e := float(sampler.call("terrain_h", clampf(wx + 3.0, bx.x + 4.0, bx.z - 4.0), wz))
		var h_n := float(sampler.call("terrain_h", wx, clampf(wz + 3.0, bx.y + 4.0, bx.w - 4.0)))
		if maxf(absf(h_e - gh), absf(h_n - gh)) > max_slope_drop:
			continue
		return Vector3(wx, gh, wz)
	var fbx := clampf(cx, bx.x + 22.0, bx.z - 22.0)
	var fbz := clampf(cz, bx.y + 22.0, bx.w - 22.0)
	return Vector3(fbx, float(sampler.call("terrain_h", fbx, fbz)), fbz)


func apply_station(
	biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	cam: Camera3D,
	_hazard_world: Variant = null
) -> Dictionary:
	clear_pass()
	if biome_id != "ehighlands" or world_root == null or sampler == null:
		return {}
	_ensure_materials()
	_root.visible = true
	_active_station = station_id
	_active_sampler = sampler

	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var eye := Vector3(cx, float(sampler.call("terrain_h", cx, cz)) + 4.0, cz + 36.0)
	var fwd := Vector2(0.0, -1.0)
	if cam != null:
		eye = cam.global_position
		var cf := -cam.global_transform.basis.z
		var f2 := Vector2(cf.x, cf.z)
		if f2.length_squared() > 0.01:
			fwd = f2.normalized()
	var right := Vector2(-fwd.y, fwd.x)
	var focus := Vector2(
		clampf(eye.x + fwd.x * 42.0, bx.x + 36.0, bx.z - 36.0),
		clampf(eye.z + fwd.y * 42.0, bx.y + 36.0, bx.w - 36.0)
	)
	var seed_b := absi(("ehighlands:" + station_id).hash()) % 10000 + 409

	var is_puna := station_id in PUNA_STATIONS
	var sp_counts: Dictionary = {}

	# 1. Grounded Pan-Cultural Trade Cargo & Drystone Boundary Cairn (`0` Label3Ds, deep skirt for slope grounding!)
	var cairn_spot := _find_ground_spot(sampler, focus.x + right.x * 16.0, focus.y + right.y * 16.0, 34.0, false, 0.85, seed_b + 7)
	var cairn_grp := Node3D.new()
	cairn_grp.name = "EhTradeAndBoundaryCairn"
	cairn_grp.position = cairn_spot - Vector3(0.0, 0.04, 0.0)
	_root.add_child(cairn_grp)

	var plinth := MeshInstance3D.new()
	plinth.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(3.2, 1.80, 2.5), 0.12, _mats["drystone_rock"], seed_b + 11)
	plinth.position = Vector3(0.0, -0.83, 0.0)
	cairn_grp.add_child(plinth)

	var stele := MeshInstance3D.new()
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.72, 1.48, 0.34), 0.08, _mats["drystone_rock"], seed_b + 13)
	stele.position = Vector3(0.95, 0.56, -0.35)
	cairn_grp.add_child(stele)
	var qm := QuadMesh.new()
	qm.size = Vector2(0.46, 0.24)
	qm.material = KScript.qori_plaque_mat("puna " + station_id)
	var plq := MeshInstance3D.new()
	plq.name = "KScriptBoundaryPlaque"
	plq.mesh = qm
	plq.position = Vector3(0.0, 0.32, 0.18)
	stele.add_child(plq)

	var cargo_paths: Array = [
		"res://data/props/trade/tiguantin_cushion_wool_bale.glb",
		"res://data/props/trade/wormwick_fungus_lacquer_caddy.glb",
		"res://data/props/trade/qiviut_fleece_bale.glb",
	] if is_puna else [
		"res://data/props/trade/stone_honey_jar_crate.glb",
		"res://data/props/trade/highland_wool_fleece_bale.glb",
		"res://data/props/trade/wormwick_fungus_lacquer_caddy.glb",
	]
	var trade_placed := 0
	for ti: int in cargo_paths.size():
		var tpl := _load_glb_template(str(cargo_paths[ti]))
		if tpl == null:
			continue
		var inst := tpl.duplicate() as Node3D
		inst.position = Vector3(-0.85 + float(ti) * 0.72, 0.06, 0.22 - float(ti % 2) * 0.42)
		inst.rotation.y = float(ti) * 0.58 + 0.25
		cairn_grp.add_child(inst)
		trade_placed += 1

	# 2. Regional Vertebrate Guild (Guari High-Puna vs Hill Talei Scarp/Montane)
	var roster: Array = [
		["cushion-llama", 5, false, false],
		["alpaca", 4, false, false],
		["vicuna", 4, false, false],
		["plateau-viscacha", 4, false, false],
		["flamingo", 3, false, true],
		["thin-air-puma", 1, false, false],
		["mountain-condor", 2, true, false],
	] if is_puna else [
		["sheep", 5, false, false],
		["goat", 4, false, false],
		["horse", 3, false, false],
		["ridge-ibex", 3, false, false],
		["cliff-sheep", 3, false, false],
		["crag-eagle", 2, true, false],
	]

	for ri: int in roster.size():
		var rec_r: Array = roster[ri]
		var sp_key := str(rec_r[0])
		var cnt := int(rec_r[1])
		var is_fly := bool(rec_r[2])
		var want_wet := bool(rec_r[3])
		var grp_c := focus + right * ((float(ri) - 2.6) * 15.0) + fwd * (float(ri % 3) * 16.0 - 8.0)
		for ci: int in range(cnt):
			var anim_n := _instantiate_pack_animal(sp_key, is_puna)
			if anim_n == null:
				continue
			var s_i := seed_b + ri * 53 + ci * 19
			var spot := _find_ground_spot(
				sampler,
				grp_c.x + cos(float(ci) * 2.1) * 7.5,
				grp_c.y + sin(float(ci) * 2.1) * 7.5,
				38.0,
				want_wet,
				3.4 if sp_key in ["ridge-ibex", "cliff-sheep", "plateau-viscacha", "thin-air-puma"] else 1.8,
				s_i
			)
			if want_wet and float(sampler.call("water_h", spot.x, spot.z)) <= -8500.0:
				spot = _find_ground_spot(sampler, grp_c.x, grp_c.y, 40.0, false, 1.5, s_i + 3)
			_root.add_child(anim_n)
			if is_fly:
				var fly_c := Vector3(spot.x, spot.y + 15.5 + float(ci) * 3.5, spot.z)
				anim_n.position = fly_c
				_flyers.append({
					"node": anim_n,
					"center": fly_c,
					"rad": 18.0 + float(ci) * 5.5,
					"ang": float(ci) * 2.4 + float(ri),
					"omega": 0.22 + 0.04 * float(ci % 2),
				})
			else:
				anim_n.position = spot - Vector3(0.0, 0.03, 0.0)
				anim_n.rotation.y = float(absi(s_i) % 628) * 0.01
				var sc_j := 0.94 + 0.12 * float(ci % 3) * 0.5
				anim_n.scale *= sc_j
				_walkers.append({
					"node": anim_n,
					"anchor": spot,
					"rad": 2.4 + float(ci % 3) * 1.4,
					"phase": float(ci) * 1.9 + float(ri) * 0.7,
					"speed": 0.28 if sp_key != "plateau-viscacha" else 0.52,
					"wet": want_wet,
				})
			sp_counts[sp_key] = int(sp_counts.get(sp_key, 0)) + 1

	# 3. Signature East Highlands Endemic Invertebrates (`pallidine_root_moth` & `pallidine_cliff_bee`)
	var n_moth := 4 if is_puna else 3
	var n_bee := 4 if is_puna else 5
	for mi_i: int in range(n_moth + n_bee):
		var sp_end := "pallidine_root_moth" if mi_i < n_moth else "pallidine_cliff_bee"
		var built := _build_pallidine_endemic(sp_end, seed_b + mi_i * 37)
		var end_n := built["root"] as Node3D
		var hover_spot := _find_ground_spot(
			sampler,
			focus.x + cos(float(mi_i) * 1.75) * 18.0,
			focus.y + sin(float(mi_i) * 1.75) * 18.0,
			28.0,
			false,
			2.4,
			seed_b + 300 + mi_i
		)
		var base_pos := hover_spot + Vector3(0.0, 0.85 + 0.35 * float(mi_i % 3), 0.0)
		end_n.position = base_pos
		_root.add_child(end_n)
		_insects.append({
			"node": end_n,
			"wings": built["wings"],
			"anchor": base_pos,
			"rad": 1.35 + 0.45 * float(mi_i % 3),
			"phase": float(mi_i) * 1.37,
			"flap_hz": 9.5 if sp_end == "pallidine_root_moth" else 18.0,
		})
		sp_counts[sp_end] = int(sp_counts.get(sp_end, 0)) + 1

	var total_fauna := 0
	for v_cnt: Variant in sp_counts.values():
		total_fauna += int(v_cnt)

	last_stats = {
		"biome": "ehighlands",
		"station": station_id,
		"guild": "guari_puna" if is_puna else "hill_talei_scarp",
		"fauna_total": total_fauna,
		"fauna_species": sp_counts.size(),
		"species_counts": sp_counts,
		"trade_cargo_placed": trade_placed,
		"terrestrial_fauna_ratio": 1.0,
	}
	return last_stats


func _process(delta: float) -> void:
	if _root == null or not _root.visible or _active_station == "":
		return
	_clock += delta
	for w_v: Variant in _walkers:
		var w: Dictionary = w_v
		var nd := w["node"] as Node3D
		if nd == null or not is_instance_valid(nd):
			continue
		var anc: Vector3 = w["anchor"]
		var r := float(w["rad"])
		var ph := _clock * float(w["speed"]) * 0.35 + float(w["phase"])
		var nx := anc.x + cos(ph) * r
		var nz := anc.z + sin(ph * 0.84) * r
		var ny := anc.y
		if _active_sampler != null:
			var gh := float(_active_sampler.call("terrain_h", nx, nz))
			var wh := float(_active_sampler.call("water_h", nx, nz))
			if bool(w["wet"]) and wh > -8500.0:
				ny = maxf(gh, wh - 0.14)
			elif wh <= -8500.0 or gh >= wh + 0.35:
				ny = gh - 0.03
		nd.position = Vector3(nx, ny, nz)
		var dx := -sin(ph) * r
		var dz := cos(ph * 0.84) * 0.84 * r
		if absf(dx) + absf(dz) > 0.001:
			nd.rotation.y = atan2(dx, dz)

	for f_v: Variant in _flyers:
		var f: Dictionary = f_v
		var fn := f["node"] as Node3D
		if fn == null or not is_instance_valid(fn):
			continue
		var ang := float(f["ang"]) + float(f["omega"]) * delta
		f["ang"] = ang
		var c: Vector3 = f["center"]
		var r2 := float(f["rad"])
		fn.position = Vector3(c.x + cos(ang) * r2, c.y + sin(ang * 2.0) * 1.4, c.z + sin(ang) * r2)
		fn.rotation.y = atan2(-sin(ang), cos(ang))
		fn.rotation.z = -0.16

	for ins_v: Variant in _insects:
		var ins: Dictionary = ins_v
		var in_n := ins["node"] as Node3D
		if in_n == null or not is_instance_valid(in_n):
			continue
		var anc_i: Vector3 = ins["anchor"]
		var ph_i := _clock * 0.85 + float(ins["phase"])
		var ri_i := float(ins["rad"])
		in_n.position = Vector3(
			anc_i.x + cos(ph_i) * ri_i,
			anc_i.y + sin(ph_i * 2.3) * 0.18,
			anc_i.z + sin(ph_i * 1.15) * ri_i
		)
		in_n.rotation.y = atan2(-sin(ph_i), cos(ph_i * 1.15))
		var flap := sin(_clock * float(ins["flap_hz"]) + float(ins["phase"])) * 0.52
		var w_arr: Array = ins["wings"]
		for wi: int in w_arr.size():
			var wp := w_arr[wi] as Node3D
			if wp != null:
				wp.rotation.z = flap if wi == 0 else -flap
