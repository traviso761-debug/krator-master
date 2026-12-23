extends RefCounted
## Builds All 7 Walkable Pelagic & Megalithic-Shore Zones (`D1–D4` + `S1–S3`) for Deep-Ward (`!Dīp-!Wād`):
## - Strict Urbanism Law: `habitable_shore_cottages == 0` (`100%` pelagic habitation aboard coupled hulls!).
## - Loads `89c–89h` from `res://data/vehicles/ringsea.glb` via `KratorVehiclesLoader`, and dynamically loads
##   `res://data/vehicles/fleetborn_deep_ward_vessels.glb` (`89m–89q`), `res://data/stations/fleet_born/*.glb`,
##   `res://data/props/fleetborn_drownlands_trailside_kit.glb`, and `res://data/props/trade/*.glb` when present
##   on disk (`tmpl.duplicate()` per pitfalls.md §19), with 100% PBR-textured articulated procedural rigs when absent.
## - Walkable sawn-nephrite ball-and-socket hinged gangways (`StaticBody3D` `BoxShape3D` colliders) linking:
##   `S1` Cyclopean Quay -> `D1` Ward `#0` -> Central Syzygy Lithophone Raft -> `D1` Ring -> `D2` Smelt-Reach -> `D3` Trench-Lip!
## - Interactive `[E]` Descendable Open-Bottom `Paktong` & Rock-Crystal Air-Pocket Diving Bell (`deck .. -52.0 m`)!
## - `260 Hz` Ghost-Tsunami Trench Haul-Out warping rig (`D1` fleet warps `172 m` east over `-85 m` trench in `< 240 s`!).

const DwTerrain := preload("res://deep_ward/dw_terrain.gd")

const WARD_DECK_Y: float = 1.866
const D1_BASE_CENTER: Vector2 = Vector2(12.0, -8.0)
const D1_HAUL_TARGET: Vector2 = Vector2(184.0, 14.0) # Over -85 m SE escape trench (`depth <= -82 m <= -50 m`)!
const BELL_SCOW_XZ: Vector2 = Vector2(158.0, 12.0)
const BELL_MIN_Y: float = -52.0

var mat_lib: RefCounted = null
var veh_loader: KratorVehiclesLoader = null
var _glb_templates_root: Node3D = null
var _glb_cache: Dictionary = {}

# Heaving & warping roots
var d1_fleet_root: Node3D = null
var d2_smelt_root: Node3D = null
var d3_trench_root: Node3D = null
var d4_nomad_root: Node3D = null
var shore_root: Node3D = null

# Hinged shore-to-ward gangway (pitches dynamically with tide & disconnects cleanly during tsunami haul-out!)
var shore_gangway_pivot: Node3D = null
var shore_gangway_len: float = 22.8
var shore_gangway_anchor: Vector3 = Vector3(-72.2, 3.20, 0.0)
var ward0_land_local: Vector3 = Vector3(-62.0, WARD_DECK_Y, 8.0) # Relative to `d1_fleet_root` `(12, 0, -8)` -> world `(-50, deck, 0)`!

# Diving Bell state (`D3` `arkBellScow #0` at `(158, 12)`)
var diving_bell_rig: Node3D = null
var diving_bell_cable: MeshInstance3D = null
var diving_bell_winch: Node3D = null
var bell_depth_offset: float = 0.0 # `0.0` = on scow deck (`tide_y + 1.85 m`), `-53.85` = at `y = -52.0 m` in brucite grotto!
var bell_target_y_world: float = 1.85
var bell_descending: bool = false

# Dynamic 5-Fleet Nomad berth groups (`fleet_id` -> `Node3D`)
var nomad_fleet_nodes: Dictionary = {}

# Animated Hero Station pivots (`{node, kind, phase}`)
var animated_pivots: Array[Dictionary] = []

# Citizen & Porpoise anchor registries for `dw_life.gd`
var citizen_posts: Array[Dictionary] = []
var moonpool_world_centers: Array[Vector3] = []
var hydrophone_gong_world_pos: Vector3 = Vector3(144.0, 2.0, 8.0)

var habitable_shore_cottages: int = 0
var current_tide_y: float = 0.0
var current_haul_u: float = 0.0 # `0.0` = normal lee roadstead (`x = 12`), `1.0` = warped over `-85 m` trench (`x = 184`)!

var stats: Dictionary = {
	"d1_wards": 0,
	"d1_cisterns": 0,
	"d2_smelters": 0,
	"d2_catamarans": 0,
	"d3_tenders": 0,
	"d3_bell_scows": 0,
	"d3_hydro_skiffs": 0,
	"d4_nomad_berths": 0,
	"hero_stations": 0,
	"shore_setpieces": 0,
	"walkable_gangways": 0,
	"habitable_shore_cottages": 0,
}


func build_all(zones_root: Node3D, p_mats: RefCounted) -> void:
	mat_lib = p_mats
	habitable_shore_cottages = 0

	_glb_templates_root = Node3D.new()
	_glb_templates_root.name = "_DynamicGlbTemplates"
	_glb_templates_root.visible = false
	zones_root.add_child(_glb_templates_root)

	_init_ringsea_loader()

	shore_root = Node3D.new()
	shore_root.name = "ShoreMegalithicZones_S1_S3"
	zones_root.add_child(shore_root)

	d1_fleet_root = Node3D.new()
	d1_fleet_root.name = "D1_GreatWardRing"
	d1_fleet_root.position = Vector3(D1_BASE_CENTER.x, 0.0, D1_BASE_CENTER.y)
	zones_root.add_child(d1_fleet_root)

	d2_smelt_root = Node3D.new()
	d2_smelt_root.name = "D2_SmeltReach"
	zones_root.add_child(d2_smelt_root)

	d3_trench_root = Node3D.new()
	d3_trench_root.name = "D3_TrenchLipDiveLine"
	zones_root.add_child(d3_trench_root)

	d4_nomad_root = Node3D.new()
	d4_nomad_root.name = "D4_NomadFleetRoadstead"
	zones_root.add_child(d4_nomad_root)

	_build_s1_nephrite_quay_and_spit()
	_build_s2_tealcoppice_retort_terraces()
	_build_s3_prou_torre_and_refuge_stair()

	_build_d1_great_ward_ring()
	_build_d2_smelt_reach()
	_build_d3_trench_lip_and_diving_bell()
	_build_d4_nomad_fleet_berths()

	stats["habitable_shore_cottages"] = habitable_shore_cottages
	update_tide_and_haul(0.0, 0.0, 0.0)


func _init_ringsea_loader() -> void:
	veh_loader = KratorVehiclesLoader.new("res://data/vehicles")
	veh_loader.only_protos = {
		"ringsea:arkChainedWard#0": true,
		"ringsea:arkCatamaran#0": true,
		"ringsea:arkSmelter#0": true,
		"ringsea:arkDiveTender#0": true,
		"ringsea:arkScoutTri#0": true,
		"ringsea:hkWhaleCat#0": true,
	}
	veh_loader.bevel = false
	veh_loader.ensure_collection("ringsea")


func _spawn_ringsea_hull(proto_key: String) -> Node3D:
	var root_n: Node3D = Node3D.new()
	root_n.name = proto_key
	var proto: Dictionary = veh_loader.get_proto("ringsea", proto_key, 0) if veh_loader != null else {}
	if not proto.is_empty():
		var surfs: Array = proto["surfaces"] as Array
		for si: int in range(surfs.size()):
			var s_rec: Dictionary = surfs[si] as Dictionary
			var am: ArrayMesh = s_rec.get("array_mesh") as ArrayMesh
			if am == null:
				continue
			var mi: MeshInstance3D = MeshInstance3D.new()
			mi.name = "Surf_%d" % si
			mi.mesh = am
			var mat: Material = s_rec.get("material") as Material
			mi.material_override = _ensure_textured_material(mat)
			mi.layers = 3
			root_n.add_child(mi)
	else:
		# Fallback textured catamaran hull if LFS/pack absent
		_add_box(root_n, Vector3(12.0, 2.2, 28.0), Vector3(0.0, 0.8, 0.0), "cypress_hull", false)
		_add_box(root_n, Vector3(11.4, 0.16, 26.0), Vector3(0.0, 1.85, 0.0), "cypress_deck", false)
	return root_n


func _ensure_textured_material(mat: Material) -> Material:
	if mat == null:
		return mat_lib.call("get_mat", "cypress_hull") as Material
	if mat is ShaderMaterial:
		var sm: ShaderMaterial = mat as ShaderMaterial
		var has_alb_v: Variant = sm.get_shader_parameter("has_albedo")
		if has_alb_v is bool and not bool(has_alb_v):
			var unlit_v: Variant = sm.get_shader_parameter("unlit")
			if unlit_v is bool and bool(unlit_v):
				return mat_lib.call("get_mat", "brazier_flame") as Material
			var metal_v: Variant = sm.get_shader_parameter("metal")
			if (metal_v is float or metal_v is int) and float(metal_v) > 0.45:
				return mat_lib.call("get_mat", "paktong") as Material
			return mat_lib.call("get_mat", "cypress_hull") as Material
		return sm
	if mat is StandardMaterial3D:
		var std: StandardMaterial3D = mat as StandardMaterial3D
		if std.albedo_texture == null:
			if std.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				return mat_lib.call("get_mat", "rock_crystal_glass") as Material
			if std.metallic > 0.45:
				return mat_lib.call("get_mat", "paktong") as Material
			return mat_lib.call("get_mat", "cypress_hull") as Material
	return mat


func _try_spawn_dynamic_glb(res_path: String, subnode_name: String = "") -> Node3D:
	if not FileAccess.file_exists(res_path) or KratorGalleryNav.is_lfs_pointer(res_path):
		return null
	var cache_key: String = res_path + "|" + subnode_name
	if not _glb_cache.has(cache_key):
		var scene_key: String = res_path + "|__ROOT__"
		var full_scene: Node3D = null
		if _glb_cache.has(scene_key):
			full_scene = _glb_cache[scene_key] as Node3D
		else:
			var doc: GLTFDocument = GLTFDocument.new()
			var state: GLTFState = GLTFState.new()
			preload("res://krator/glb_mips.gd").want(state)
			var err: Error = doc.append_from_file(ProjectSettings.globalize_path(res_path), state)
			if err != OK:
				_glb_cache[cache_key] = null
				return null
			var gen: Node = doc.generate_scene(state)
			if not (gen is Node3D):
				if gen != null:
					gen.free()
				_glb_cache[cache_key] = null
				return null
			full_scene = gen as Node3D
			_sanitize_tree_materials(full_scene)
			_glb_templates_root.add_child(full_scene)
			_glb_cache[scene_key] = full_scene

		if subnode_name == "":
			_glb_cache[cache_key] = full_scene
		else:
			var found: Node = full_scene.find_child(subnode_name, true, false)
			if found == null:
				found = full_scene.find_child(subnode_name.validate_node_name(), true, false)
			_glb_cache[cache_key] = found if (found is Node3D) else null

	var tmpl: Node3D = _glb_cache.get(cache_key) as Node3D
	if tmpl == null:
		return null
	var dup: Node3D = tmpl.duplicate() as Node3D
	dup.position = Vector3.ZERO
	dup.rotation = Vector3.ZERO
	dup.visible = true
	return dup


func _sanitize_tree_materials(root_n: Node) -> void:
	if root_n is MeshInstance3D:
		var mi: MeshInstance3D = root_n as MeshInstance3D
		mi.layers = 3
		if mi.material_override != null:
			mi.material_override = _ensure_textured_material(mi.material_override)
		elif mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				mi.set_surface_override_material(si, _ensure_textured_material(smat))
	for ch: Node in root_n.get_children():
		_sanitize_tree_materials(ch)


# ---------------------------------------------------------------------------
# Geometry & Volumetric Collider Primitives (100% Textured PBR, `0` Untextured!)
# ---------------------------------------------------------------------------

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat_key: String, collide: bool = true, rot_rad: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = mat_lib.call("get_mat", mat_key) as Material
	mi.position = pos
	mi.rotation = rot_rad
	mi.layers = 3
	parent.add_child(mi)
	if collide:
		var sb: StaticBody3D = StaticBody3D.new()
		var cs: CollisionShape3D = CollisionShape3D.new()
		var sh: BoxShape3D = BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		sb.add_child(cs)
		mi.add_child(sb)
	return mi


func _add_cyl(parent: Node3D, r_bot: float, r_top: float, h: float, pos: Vector3, mat_key: String, collide: bool = false, rot_rad: Vector3 = Vector3.ZERO, segs: int = 14) -> MeshInstance3D:
	var cm: CylinderMesh = CylinderMesh.new()
	cm.bottom_radius = r_bot
	cm.top_radius = r_top
	cm.height = h
	cm.radial_segments = segs
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat_lib.call("get_mat", mat_key) as Material
	mi.position = pos
	mi.rotation = rot_rad
	mi.layers = 3
	parent.add_child(mi)
	if collide:
		var sb: StaticBody3D = StaticBody3D.new()
		var cs: CollisionShape3D = CollisionShape3D.new()
		var sh: CylinderShape3D = CylinderShape3D.new()
		sh.radius = maxf(r_bot, r_top)
		sh.height = h
		cs.shape = sh
		sb.add_child(cs)
		mi.add_child(sb)
	return mi


func _add_torus(parent: Node3D, r_in: float, r_out: float, pos: Vector3, mat_key: String, rot_rad: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var tm: TorusMesh = TorusMesh.new()
	tm.inner_radius = r_in
	tm.outer_radius = r_out
	tm.rings = 18
	tm.ring_segments = 10
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = tm
	mi.material_override = mat_lib.call("get_mat", mat_key) as Material
	mi.position = pos
	mi.rotation = rot_rad
	mi.layers = 3
	parent.add_child(mi)
	return mi


func _add_collider_box(parent: Node3D, size: Vector3, pos: Vector3, rot_rad: Vector3 = Vector3.ZERO) -> StaticBody3D:
	var sb: StaticBody3D = StaticBody3D.new()
	sb.position = pos
	sb.rotation = rot_rad
	var cs: CollisionShape3D = CollisionShape3D.new()
	var sh: BoxShape3D = BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	sb.add_child(cs)
	parent.add_child(sb)
	return sb


## Builds a walkable sawn-nephrite ball-and-socket hinged gangway between `p_a` and `p_b` in `parent`'s space!
func _add_nephrite_gangway(parent: Node3D, p_a: Vector3, p_b: Vector3, width: float = 2.6, with_rails: bool = true) -> Node3D:
	var delta: Vector3 = p_b - p_a
	var span: float = delta.length()
	if span < 0.25:
		return Node3D.new()
	var mid: Vector3 = (p_a + p_b) * 0.5
	var horiz_len: float = Vector2(delta.x, delta.z).length()
	var yaw_ang: float = atan2(delta.x, delta.z)
	var pitch_ang: float = -atan2(delta.y, maxf(0.01, horiz_len))

	var gw: Node3D = Node3D.new()
	gw.name = "NephriteHingedGangway"
	gw.position = mid
	gw.rotation = Vector3(pitch_ang, yaw_ang, 0.0)
	parent.add_child(gw)

	# Continuous walkable deck collider + sawn-nephrite & cypress plank deck (`span + 0.8 m` overlap -> zero threshold seam!)
	_add_box(gw, Vector3(width, 0.16, span + 0.80), Vector3(0.0, -0.08, 0.0), "cypress_deck", true)
	for sx: float in [-1.0, 1.0]:
		_add_box(gw, Vector3(0.22, 0.28, span + 0.60), Vector3(sx * (width * 0.5 - 0.11), -0.10, 0.0), "paktong_dark", false)

	# Twin cyclopean sawn green-nephrite ball-and-socket articulator joints at both ends!
	for end_s: float in [-1.0, 1.0]:
		var z_end: float = end_s * (span * 0.5 - 0.20)
		_add_box(gw, Vector3(width + 0.36, 0.26, 0.62), Vector3(0.0, -0.09, z_end), "paktong", false)
		for sx2: float in [-1.0, 1.0]:
			var jx: float = sx2 * (width * 0.5 + 0.06)
			_add_torus(gw, 0.16, 0.30, Vector3(jx, 0.04, z_end), "nephrite", Vector3(0.0, 0.0, PI * 0.5))
			var sp: SphereMesh = SphereMesh.new()
			sp.radius = 0.20
			sp.height = 0.40
			var m_sp: MeshInstance3D = MeshInstance3D.new()
			m_sp.mesh = sp
			m_sp.material_override = mat_lib.call("get_mat", "nephrite") as Material
			m_sp.position = Vector3(jx, 0.04, z_end)
			gw.add_child(m_sp)

	if with_rails:
		var n_posts: int = maxi(3, int(span / 3.2) + 1)
		for sx3: float in [-1.0, 1.0]:
			var rx: float = sx3 * (width * 0.5 - 0.08)
			for pi: int in range(n_posts):
				var rz: float = lerpf(-span * 0.46, span * 0.46, float(pi) / float(n_posts - 1))
				_add_cyl(gw, 0.038, 0.035, 0.96, Vector3(rx, 0.48, rz), "paktong", false, Vector3.ZERO, 8)
			_add_cyl(gw, 0.030, 0.030, span * 0.94, Vector3(rx, 0.92, 0.0), "coir_rope", false, Vector3(PI * 0.5, 0.0, 0.0), 8)
			# Low safety curb (`0.22 m` high) keeps walker centered without blocking views
			_add_collider_box(gw, Vector3(0.14, 0.95, span * 0.92), Vector3(sx3 * (width * 0.5 + 0.06), 0.46, 0.0))

	stats["walkable_gangways"] = int(stats["walkable_gangways"]) + 1
	return gw


## Attaches walkable `StaticBody3D` deck colliders to `arkChainedWard` (`89g`, `deckY = 1.866 m`),
## keeping the central `4.4 × 3.2 m` Moon-Pool open to the water below!
func _attach_ward_89g_colliders_and_furnishings(ward_node: Node3D, ward_idx: int) -> void:
	# Central Ark foredeck (`z in [+2.35, +12.2]`) & aft deck (`z in [-12.2, -2.35]`) + side decks flanking Moon-Pool (`x in [±2.3, ±3.3]`)
	_add_collider_box(ward_node, Vector3(6.4, 0.36, 9.85), Vector3(0.0, WARD_DECK_Y - 0.18, 7.28))
	_add_collider_box(ward_node, Vector3(6.4, 0.36, 9.85), Vector3(0.0, WARD_DECK_Y - 0.18, -7.28))
	_add_collider_box(ward_node, Vector3(1.25, 0.36, 4.90), Vector3(-2.85, WARD_DECK_Y - 0.18, 0.0))
	_add_collider_box(ward_node, Vector3(1.25, 0.36, 4.90), Vector3(2.85, WARD_DECK_Y - 0.18, 0.0))

	# Port & Starboard coupled catamaran decks (`x = ±10.8 m`, `z in [-10.0, +10.0]`)
	_add_collider_box(ward_node, Vector3(5.2, 0.36, 20.2), Vector3(-10.8, WARD_DECK_Y - 0.18, 0.0))
	_add_collider_box(ward_node, Vector3(5.2, 0.36, 20.2), Vector3(10.8, WARD_DECK_Y - 0.18, 0.0))

	# Internal cross-bridges at `z = +6.6 m`, `z = +8.0 m` (clear boulevard!), and `z = -4.2 m` spanning `x in [-13.4, +13.4]`
	_add_collider_box(ward_node, Vector3(27.0, 0.36, 3.8), Vector3(0.0, WARD_DECK_Y - 0.18, 7.4))
	_add_collider_box(ward_node, Vector3(27.0, 0.36, 2.4), Vector3(0.0, WARD_DECK_Y - 0.18, -4.2))

	# Furnished Fleet-Born Deck Saloon & Tally Artifacts (`layers = 3`, Longsong-grade woven rug + gimbaled paktong table + tally plaque!)
	var rug_mi: MeshInstance3D = _add_box(ward_node, Vector3(2.8, 0.025, 2.2), Vector3(0.0, WARD_DECK_Y + 0.02, 5.2), "rug_ward", false)
	rug_mi.name = "WardDeckCarpet"
	_add_cyl(ward_node, 0.58, 0.64, 0.08, Vector3(0.0, WARD_DECK_Y + 0.72, 5.2), "paktong", true, Vector3.ZERO, 14)
	_add_cyl(ward_node, 0.12, 0.22, 0.70, Vector3(0.0, WARD_DECK_Y + 0.36, 5.2), "nephrite", false, Vector3.ZERO, 10)

	# Canonical drift-slate & knotted catechu-cord Clan Plaque (`0` English Label3Ds!)
	var pl_mi: MeshInstance3D = _add_box(ward_node, Vector3(1.35, 0.68, 0.06), Vector3(0.0, WARD_DECK_Y + 1.55, -5.65), "paktong", false)
	pl_mi.material_override = mat_lib.call("get_token_plaque_mat", "!Dip-!Wad-%d" % ward_idx, 6 + (ward_idx % 3)) as Material

	# Moon-pool nephrite dive-winch hero station on Wards 0, 2, 4
	if ward_idx % 2 == 0:
		var winch: Node3D = _build_hero_station("fb_moonpool_nephrite_dive_winch_rig")
		winch.position = Vector3(0.0, WARD_DECK_Y, -2.55)
		ward_node.add_child(winch)


# ---------------------------------------------------------------------------
# Specialist Anchorage Hulls (`89m–89q`) & `8` Animated Hero Stations
# ---------------------------------------------------------------------------

func _spawn_specialist_vessel(code: String) -> Node3D:
	var dyn: Node3D = _try_spawn_dynamic_glb("res://data/vehicles/fleetborn_deep_ward_vessels.glb", code)
	if dyn != null:
		return dyn

	var v: Node3D = Node3D.new()
	v.name = code
	match code:
		"arkCisternHulk": # `89o` Monsoon Rain-Catchment & Scurvygrass Mother-Barge (`24.0 x 10.6 m`)
			for sx: float in [-3.4, 3.4]:
				_add_box(v, Vector3(2.8, 2.5, 23.6), Vector3(sx, 0.55, 0.0), "cypress_hull", false)
				_add_box(v, Vector3(2.95, 0.24, 23.9), Vector3(sx, 1.55, 0.0), "paktong", false)
			_add_box(v, Vector3(10.4, 0.24, 21.8), Vector3(0.0, WARD_DECK_Y - 0.12, 0.0), "cypress_deck", true)
			# Sawn-nephrite & paktong freshwater cistern vats + scurvygrass planter troughs
			for cz: float in [-5.5, 0.0, 5.5]:
				_add_cyl(v, 1.65, 1.55, 1.65, Vector3(0.0, WARD_DECK_Y + 0.82, cz), "paktong_scale", true, Vector3.ZERO, 16)
				_add_torus(v, 1.48, 1.68, Vector3(0.0, WARD_DECK_Y + 1.62, cz), "nephrite")
			for sx2: float in [-3.8, 3.8]:
				_add_box(v, Vector3(1.3, 0.55, 14.0), Vector3(sx2, WARD_DECK_Y + 0.28, 0.0), "cypress_hull", true)
				_add_box(v, Vector3(1.05, 0.35, 13.4), Vector3(sx2, WARD_DECK_Y + 0.58, 0.0), "tealcoppice_foliage", false)
			# Butterfly monsoon rain-catchment catechu awning funneling into central gutter!
			for pz: float in [-7.5, 0.0, 7.5]:
				for sx3: float in [-4.4, 4.4]:
					_add_cyl(v, 0.10, 0.09, 4.4, Vector3(sx3, WARD_DECK_Y + 2.2, pz), "kauri_spar", false)
			_add_box(v, Vector3(5.2, 0.08, 17.6), Vector3(-2.4, WARD_DECK_Y + 3.95, 0.0), "catechu_sail", false, Vector3(0.0, 0.0, -0.26))
			_add_box(v, Vector3(5.2, 0.08, 17.6), Vector3(2.4, WARD_DECK_Y + 3.95, 0.0), "catechu_sail", false, Vector3(0.0, 0.0, 0.26))
			var still_st: Node3D = _build_hero_station("fb_monsoon_rain_still_cistern_rig")
			still_st.position = Vector3(0.0, WARD_DECK_Y, -8.8)
			v.add_child(still_st)

		"arkBellScow": # `89m` Caustic-Vent Diving-Bell Scow (`11.5 x 6.8 m`, central moon-well!)
			for sx: float in [-2.65, 2.65]:
				_add_box(v, Vector3(1.55, 2.2, 11.5), Vector3(sx, 0.65, 0.0), "cypress_hull", false)
				_add_box(v, Vector3(1.65, 0.20, 11.7), Vector3(sx, 1.55, 0.0), "paktong", false)
			# Deck framing around central `3.4 x 3.4 m` bell well (`x in [-1.7, 1.7], z in [-1.7, 1.7]`)
			_add_box(v, Vector3(6.8, 0.22, 3.8), Vector3(0.0, 1.74, 3.85), "cypress_deck", true)
			_add_box(v, Vector3(6.8, 0.22, 3.8), Vector3(0.0, 1.74, -3.85), "cypress_deck", true)
			_add_box(v, Vector3(1.65, 0.22, 3.9), Vector3(-2.58, 1.74, 0.0), "cypress_deck", true)
			_add_box(v, Vector3(1.65, 0.22, 3.9), Vector3(2.58, 1.74, 0.0), "cypress_deck", true)
			# Heavy A-frame paktong gantry straddling the central well
			for sx2: float in [-2.15, 2.15]:
				for sz2: float in [-1.95, 1.95]:
					_add_cyl(v, 0.11, 0.09, 5.4, Vector3(sx2, 4.3, sz2), "paktong_dark", false, Vector3(-sz2 * 0.14, 0.0, sx2 * 0.08))
			_add_box(v, Vector3(4.8, 0.34, 0.42), Vector3(0.0, 6.85, 0.0), "paktong", false)
			_add_torus(v, 0.22, 0.42, Vector3(0.0, 6.45, 0.0), "nephrite", Vector3(0.0, PI * 0.5, 0.0))

		"arkHydroSkiff": # `89n` Tsunami-Watch 260 Hz Hydrophone Proa (`9.4 x 4.6 m`, `draft = 0.55 m`)
			_add_box(v, Vector3(1.35, 1.25, 9.4), Vector3(0.0, 0.35, 0.0), "cypress_hull", true)
			_add_box(v, Vector3(0.55, 0.75, 6.8), Vector3(3.2, 0.18, 0.0), "kauri_spar", false)
			for sz: float in [-1.8, 1.8]:
				_add_cyl(v, 0.08, 0.08, 3.4, Vector3(1.6, 0.72, sz), "kauri_spar", false, Vector3(0.0, 0.0, PI * 0.5))
			# Twin signal-flag-patchwork storm-warning masts + bow ceramic/nephrite 260 Hz hydrophone winch
			for mz: float in [-2.2, 1.6]:
				_add_cyl(v, 0.08, 0.05, 5.8, Vector3(0.0, 3.6, mz), "kauri_spar", false)
				_add_box(v, Vector3(0.05, 2.8, 1.65), Vector3(0.0, 4.4, mz - 0.85), "signal_flag", false)
			_add_cyl(v, 0.28, 0.22, 0.72, Vector3(0.0, 1.32, 3.4), "terracotta_jar", false)
			_add_torus(v, 0.18, 0.30, Vector3(0.0, 1.68, 3.4), "nephrite")

		"arkBarterLighter": # `89p` Farport Boom & Copper-Tarn Dumb-Barter Lighter (`12.8 x 4.4 m`)
			_add_box(v, Vector3(4.2, 1.55, 12.8), Vector3(0.0, 0.45, 0.0), "paktong_scale", true)
			_add_box(v, Vector3(3.9, 0.18, 11.8), Vector3(0.0, 1.28, 0.0), "cypress_deck", true)
			# Long contactless cargo-swap sheerlegs crane
			for sx: float in [-1.4, 1.4]:
				_add_cyl(v, 0.10, 0.07, 6.4, Vector3(sx * 0.5, 3.6, 2.4), "kauri_spar", false, Vector3(0.38, 0.0, sx * 0.18))
			_add_box(v, Vector3(1.4, 0.85, 1.8), Vector3(0.0, 1.78, -2.4), "paktong", true)

		"skByssusProa": # `89q` Shore-Kin Half-Diver Work Proa (`7.6 x 3.2 m`, `draft = 0.45 m`)
			_add_box(v, Vector3(1.15, 0.98, 7.6), Vector3(0.0, 0.28, 0.0), "kauri_spar", true)
			_add_box(v, Vector3(0.42, 0.55, 5.2), Vector3(-2.3, 0.12, 0.0), "kauri_spar", false)
			for sz: float in [-1.4, 1.4]:
				_add_cyl(v, 0.07, 0.07, 2.4, Vector3(-1.15, 0.58, sz), "kauri_spar", false, Vector3(0.0, 0.0, PI * 0.5))
			_add_cyl(v, 0.07, 0.05, 4.6, Vector3(0.0, 2.7, 0.4), "kauri_spar", false)
			_add_box(v, Vector3(0.05, 2.4, 1.9), Vector3(0.0, 3.1, -0.5), "pandan_weave", false, Vector3(0.0, 0.15, 0.08))

	return v


func _build_hero_station(station_id: String) -> Node3D:
	var glb_p: String = "res://data/stations/fleet_born/%s.glb" % station_id
	var dyn: Node3D = _try_spawn_dynamic_glb(glb_p)
	if dyn != null:
		stats["hero_stations"] = int(stats["hero_stations"]) + 1
		return dyn

	var st: Node3D = Node3D.new()
	st.name = station_id
	stats["hero_stations"] = int(stats["hero_stations"]) + 1

	match station_id:
		"fb_seven_bar_nephrite_lithophone_rig":
			# 7-bar suspended sawn-nephrite & phonolite syzygy lithophone on whale-rib A-frames (`3.4 x 1.8 x 2.9 m`)
			for sx: float in [-1.55, 1.55]:
				_add_cyl(st, 0.14, 0.09, 2.75, Vector3(sx, 1.32, -0.45), "whalebone", false, Vector3(0.18, 0.0, 0.0))
				_add_cyl(st, 0.14, 0.09, 2.75, Vector3(sx, 1.32, 0.45), "whalebone", false, Vector3(-0.18, 0.0, 0.0))
			_add_cyl(st, 0.08, 0.08, 3.55, Vector3(0.0, 2.58, 0.0), "paktong", false, Vector3(0.0, 0.0, PI * 0.5))
			for bi: int in range(7):
				var bx: float = -1.26 + float(bi) * 0.42
				var bh: float = 1.48 - float(bi) * 0.11
				_add_cyl(st, 0.018, 0.018, 0.42, Vector3(bx, 2.36, 0.0), "coir_rope", false)
				_add_box(st, Vector3(0.24, bh, 0.09), Vector3(bx, 2.15 - bh * 0.5, 0.0), "nephrite" if bi % 2 == 0 else "nephrite_dark", false)
			var striker_piv: Node3D = Node3D.new()
			striker_piv.name = "Pivot_LithophoneMallet"
			striker_piv.position = Vector3(0.0, 1.55, 0.42)
			st.add_child(striker_piv)
			_add_cyl(striker_piv, 0.03, 0.025, 0.95, Vector3(0.0, 0.0, -0.25), "whalebone", false, Vector3(PI * 0.42, 0.0, 0.0))
			_add_cyl(striker_piv, 0.08, 0.08, 0.20, Vector3(0.0, 0.10, -0.68), "nephrite", false, Vector3(0.0, 0.0, PI * 0.5))
			animated_pivots.append({"node": striker_piv, "kind": "rock_x", "amp": 0.24, "speed": 2.6, "phase": 0.4})

		"fb_trench_hydrophone_tsunami_gong_rig":
			# Submerged 260 Hz ceramic/nephrite hydrophone cable-drum + acoustic horn + twin-striker paktong gong!
			_add_box(st, Vector3(3.4, 0.24, 2.8), Vector3(0.0, 0.12, 0.0), "nephrite_dark", true)
			for sx: float in [-1.25, 1.25]:
				_add_cyl(st, 0.13, 0.10, 3.6, Vector3(sx, 1.92, 0.0), "paktong_dark", false)
			_add_box(st, Vector3(2.85, 0.22, 0.28), Vector3(0.0, 3.68, 0.0), "paktong", false)
			# Great resonant Paktong & Marine-Bronze 260 Hz Ghost-Tsunami Gong
			_add_cyl(st, 0.92, 0.92, 0.12, Vector3(0.0, 2.25, 0.0), "bronze_gong", false, Vector3(PI * 0.5, 0.0, 0.0), 24)
			_add_torus(st, 0.84, 0.98, Vector3(0.0, 2.25, 0.0), "paktong", Vector3(PI * 0.5, 0.0, 0.0))
			# Acoustic listening horn & hydrophone cable drum
			_add_cyl(st, 0.14, 0.52, 1.15, Vector3(-0.95, 1.45, 0.85), "terracotta_jar", false, Vector3(0.55, 0.35, 0.0))
			var drum_piv: Node3D = Node3D.new()
			drum_piv.name = "Pivot_HydrophoneDrum"
			drum_piv.position = Vector3(0.95, 0.92, 0.78)
			st.add_child(drum_piv)
			_add_cyl(drum_piv, 0.38, 0.38, 0.65, Vector3.ZERO, "coir_rope", false, Vector3(0.0, 0.0, PI * 0.5), 14)
			animated_pivots.append({"node": drum_piv, "kind": "spin_x", "amp": 1.0, "speed": 0.45, "phase": 0.0})

		"fb_trench_chain_capstan_mooring_rig":
			# Cyclopean sawn-nephrite & paktong quick-haul anchor capstan (`4.4 x 4.4 x 3.2 m`)
			_add_cyl(st, 1.85, 1.65, 0.38, Vector3(0.0, 0.19, 0.0), "nephrite_dark", true, Vector3.ZERO, 18)
			var cap_piv: Node3D = Node3D.new()
			cap_piv.name = "Pivot_CapstanHead"
			cap_piv.position = Vector3(0.0, 1.15, 0.0)
			st.add_child(cap_piv)
			_add_cyl(cap_piv, 0.62, 0.48, 1.55, Vector3.ZERO, "paktong", true, Vector3.ZERO, 14)
			_add_torus(cap_piv, 0.52, 0.72, Vector3(0.0, -0.32, 0.0), "nephrite")
			for bi: int in range(6):
				var bang: float = float(bi) * TAU / 6.0
				_add_cyl(cap_piv, 0.055, 0.045, 1.95, Vector3(cos(bang) * 1.15, 0.48, sin(bang) * 1.15), "kauri_spar", false, Vector3(PI * 0.5, bang, 0.0), 8)
			animated_pivots.append({"node": cap_piv, "kind": "capstan_y", "amp": 1.0, "speed": 0.55, "phase": 0.2})

		"fb_paktong_bellows_smelt_hearth_rig":
			# Gimbaled 89d tuff-and-fireclay crucible furnace + twin rocker sharkskin bellows pouring silvery paktong!
			_add_cyl(st, 1.15, 0.92, 1.68, Vector3(0.0, 0.84, -0.35), "laterite_brick", true, Vector3.ZERO, 14)
			_add_cyl(st, 0.68, 0.74, 0.28, Vector3(0.0, 1.72, -0.35), "molten_paktong", false, Vector3.ZERO, 12)
			_add_torus(st, 0.94, 1.08, Vector3(0.0, 1.12, -0.35), "paktong")
			var l_f: OmniLight3D = OmniLight3D.new()
			l_f.light_color = Color(1.0, 0.66, 0.28)
			l_f.light_energy = 2.2
			l_f.omni_range = 14.0
			l_f.position = Vector3(0.0, 2.05, -0.35)
			st.add_child(l_f)
			var bel_piv: Node3D = Node3D.new()
			bel_piv.name = "Pivot_SharkskinBellows"
			bel_piv.position = Vector3(0.0, 0.95, 1.05)
			st.add_child(bel_piv)
			_add_box(bel_piv, Vector3(1.45, 0.42, 0.95), Vector3.ZERO, "sharkhide", false)
			_add_cyl(bel_piv, 0.05, 0.05, 1.35, Vector3(0.0, 0.35, 0.42), "paktong", false, Vector3(0.55, 0.0, 0.0))
			animated_pivots.append({"node": bel_piv, "kind": "rock_x", "amp": 0.20, "speed": 3.1, "phase": 1.1})

		"fb_moonpool_nephrite_dive_winch_rig":
			for sx: float in [-0.95, 0.95]:
				_add_cyl(st, 0.08, 0.07, 2.85, Vector3(sx, 1.35, 0.0), "paktong", false, Vector3(0.16, 0.0, -sx * 0.14))
			_add_cyl(st, 0.09, 0.09, 2.1, Vector3(0.0, 2.65, 0.25), "paktong_dark", false, Vector3(0.0, 0.0, PI * 0.5))
			var sled_piv: Node3D = Node3D.new()
			sled_piv.position = Vector3(0.0, 1.45, 0.32)
			st.add_child(sled_piv)
			_add_box(sled_piv, Vector3(0.78, 0.18, 0.62), Vector3.ZERO, "nephrite", false)
			_add_cyl(sled_piv, 0.22, 0.26, 0.38, Vector3(0.0, 0.28, 0.0), "frost_coral", false)
			animated_pivots.append({"node": sled_piv, "kind": "bob_y", "amp": 0.28, "speed": 1.4, "phase": 0.7})

		"fb_monsoon_rain_still_cistern_rig":
			_add_cyl(st, 0.88, 0.82, 1.55, Vector3(0.0, 0.78, 0.0), "paktong", true, Vector3.ZERO, 14)
			_add_cyl(st, 0.25, 1.25, 0.65, Vector3(0.0, 1.82, 0.0), "catechu_sail", false, Vector3.ZERO, 12)
			var beam_piv: Node3D = Node3D.new()
			beam_piv.position = Vector3(0.0, 2.25, 0.0)
			st.add_child(beam_piv)
			_add_cyl(beam_piv, 0.04, 0.04, 2.1, Vector3.ZERO, "paktong_dark", false, Vector3(0.0, 0.0, PI * 0.5))
			animated_pivots.append({"node": beam_piv, "kind": "rock_z", "amp": 0.14, "speed": 1.2, "phase": 0.3})

		"dw_sacrificial_nickel_ash_retort_rig":
			# Low sacrificial brick & paktong-hooded rotary tealcoppice nickel-ash calcining kiln (`+18 m` S2 terrace)
			_add_box(st, Vector3(3.6, 0.95, 2.6), Vector3(0.0, 0.48, 0.0), "laterite_brick", true)
			_add_box(st, Vector3(1.2, 0.45, 2.68), Vector3(0.0, 0.38, 0.0), "hearth_ember", false)
			var rot_drum: Node3D = Node3D.new()
			rot_drum.name = "Pivot_CalciningRetort"
			rot_drum.position = Vector3(0.0, 1.38, 0.0)
			st.add_child(rot_drum)
			_add_cyl(rot_drum, 0.58, 0.58, 2.85, Vector3.ZERO, "paktong_dark", false, Vector3(0.0, 0.0, PI * 0.5), 14)
			animated_pivots.append({"node": rot_drum, "kind": "spin_x", "amp": 1.0, "speed": 0.65, "phase": 0.5})
			_add_cyl(st, 0.32, 0.22, 1.65, Vector3(-1.15, 2.15, 0.0), "paktong", false)

		"sk_golden_byssus_carding_wheel_rig":
			_add_box(st, Vector3(2.6, 0.82, 1.35), Vector3(0.0, 0.41, 0.0), "kauri_spar", true)
			var wh_piv: Node3D = Node3D.new()
			wh_piv.position = Vector3(-0.55, 1.38, 0.0)
			st.add_child(wh_piv)
			_add_torus(wh_piv, 0.46, 0.54, Vector3.ZERO, "paktong", Vector3(PI * 0.5, 0.0, 0.0))
			_add_cyl(wh_piv, 0.14, 0.14, 0.55, Vector3(0.85, -0.15, 0.0), "sea_byssus", false, Vector3(0.0, 0.0, PI * 0.5))
			animated_pivots.append({"node": wh_piv, "kind": "spin_z", "amp": 1.0, "speed": 1.8, "phase": 0.9})

	return st


func _build_setpiece(setpiece_id: String) -> Node3D:
	var dyn: Node3D = _try_spawn_dynamic_glb("res://data/props/fleetborn_drownlands_trailside_kit.glb", setpiece_id)
	if dyn != null:
		stats["shore_setpieces"] = int(stats["shore_setpieces"]) + 1
		return dyn

	var sp: Node3D = Node3D.new()
	sp.name = setpiece_id
	stats["shore_setpieces"] = int(stats["shore_setpieces"]) + 1

	match setpiece_id:
		"DW_CyclopeanNephriteMooringRing":
			# Megalithic carved green-nephrite mooring plinth + 2.4 m monolith ring!
			_add_box(sp, Vector3(3.6, 1.15, 3.6), Vector3(0.0, 0.575, 0.0), "serpentinite", true)
			_add_torus(sp, 0.72, 1.22, Vector3(0.0, 1.85, 0.0), "nephrite", Vector3(0.0, PI * 0.5, 0.18))
			_add_torus(sp, 0.34, 0.54, Vector3(0.82, 1.45, 0.0), "paktong", Vector3(PI * 0.5, 0.0, 0.0))

		"DW_DoubleDarkTideGaugePillar":
			_add_cyl(sp, 0.48, 0.38, 4.6, Vector3(0.0, 1.8, 0.0), "nephrite_dark", true, Vector3.ZERO, 10)
			for notch: int in range(7):
				_add_torus(sp, 0.39, 0.47, Vector3(0.0, 0.25 + float(notch) * 0.55, 0.0), "paktong")

		"DW_UnshackledBrokenChainMarker":
			_add_box(sp, Vector3(1.6, 0.75, 1.6), Vector3(0.0, 0.375, 0.0), "basalt_columnar", true)
			_add_cyl(sp, 0.24, 0.18, 2.2, Vector3(0.0, 1.65, 0.0), "serpentinite", false)
			# Severed open paktong shackle-link ("Exile = Unshackling")
			_add_torus(sp, 0.32, 0.46, Vector3(0.0, 2.85, 0.0), "paktong", Vector3(0.0, 0.3, 0.4))

		"DW_DriftwoodHarvestBoom":
			for li: int in range(5):
				_add_cyl(sp, 0.28, 0.24, 7.8, Vector3(0.0, 0.08, float(li - 2) * 0.62), "kauri_spar", false, Vector3(0.0, 0.06 * float(li), PI * 0.5), 8)
			_add_torus(sp, 0.42, 0.58, Vector3(-3.6, 0.12, 0.0), "coir_rope", Vector3(0.0, PI * 0.5, 0.0))
			_add_torus(sp, 0.42, 0.58, Vector3(3.6, 0.12, 0.0), "coir_rope", Vector3(0.0, PI * 0.5, 0.0))

		"DW_TealcoppiceCoppiceBoundaryPost":
			_add_cyl(sp, 0.18, 0.14, 2.35, Vector3(0.0, 1.15, 0.0), "nephrite", true, Vector3.ZERO, 8)
			_add_box(sp, Vector3(0.58, 0.42, 0.08), Vector3(0.0, 1.95, 0.0), "plaque_qdip_cwad", false)

		"DW_ProuTorreWaveSplitterBeacon":
			_add_cyl(sp, 0.85, 1.12, 1.25, Vector3(0.0, 0.62, 0.0), "paktong_dark", true, Vector3.ZERO, 12)
			_add_cyl(sp, 0.72, 0.82, 0.42, Vector3(0.0, 1.32, 0.0), "brazier_flame", false, Vector3.ZERO, 12)

		"DW_SubmergedHydrophoneBuoy", "FB_FarportQuarantineBoomBuoy":
			_add_cyl(sp, 0.78, 0.92, 1.35, Vector3(0.0, 0.25, 0.0), "paktong_scale", false, Vector3.ZERO, 12)
			_add_cyl(sp, 0.09, 0.06, 2.8, Vector3(0.0, 2.1, 0.0), "paktong", false)
			_add_box(sp, Vector3(0.05, 1.05, 1.45), Vector3(0.0, 2.75, -0.72), "signal_flag", false)

	return sp


# ---------------------------------------------------------------------------
# Zone Builders (`S1–S3` Megalithic & Sacrificial Shore — `0` Houses!)
# ---------------------------------------------------------------------------

func _build_s1_nephrite_quay_and_spit() -> void:
	var s1: Node3D = Node3D.new()
	s1.name = "S1_CyclopeanNephriteMooringLedge"
	shore_root.add_child(s1)

	# Dressed cyclopean serpentinite & sawn-nephrite mooring apron (`x in [-94, -72], z in [-24, +16]`, top at `y = +3.20 m`)
	_add_box(s1, Vector3(22.0, 4.40, 40.0), Vector3(-83.0, 1.00, -4.0), "serpentinite", true)
	_add_box(s1, Vector3(3.2, 0.42, 40.2), Vector3(-73.4, 3.00, -4.0), "nephrite_dark", true)

	# 4 Cyclopean Green-Nephrite Mooring Rings + Taut Paktong Trench Chains plunging seaward!
	for rz: float in [-20.0, -8.5, 8.5, 18.0]:
		var ring_sp: Node3D = _build_setpiece("DW_CyclopeanNephriteMooringRing")
		ring_sp.position = Vector3(-75.2, 3.20, rz)
		s1.add_child(ring_sp)
		# Heavy alternating paktong & nephrite mooring chain catenary into the roadstead
		for ci: int in range(7):
			var u: float = float(ci) / 6.0
			var cx: float = lerpf(-73.6, -54.0, u)
			var cy: float = lerpf(4.4, -2.6, u) - sin(u * PI) * 0.85
			_add_torus(s1, 0.16, 0.28, Vector3(cx, cy, rz), "paktong" if ci % 2 == 0 else "nephrite", Vector3(0.0, PI * 0.5 if ci % 2 == 0 else 0.0, 0.35))

	# Double-Dark Tide Gauge Pillar + Unshackled Exile Marker + Clan Tally Stele
	var tg_sp: Node3D = _build_setpiece("DW_DoubleDarkTideGaugePillar")
	tg_sp.position = Vector3(-71.2, 0.0, -23.0)
	s1.add_child(tg_sp)

	var ex_sp: Node3D = _build_setpiece("DW_UnshackledBrokenChainMarker")
	ex_sp.position = Vector3(-90.5, 3.20, 13.5)
	s1.add_child(ex_sp)

	var boom_sp: Node3D = _build_setpiece("DW_DriftwoodHarvestBoom")
	boom_sp.position = Vector3(-62.0, 0.0, 32.0)
	boom_sp.rotation.y = 0.25
	s1.add_child(boom_sp)

	# S1 Shallow Hull-Scrape Spit (`z in [-105, -52]`, `0` cottages — shallow `<= 2.0 m` beaching timbers, proa & byssus wheel!)
	for bi: int in range(5):
		var bz: float = -62.0 - float(bi) * 6.5
		var bx: float = -82.0 + float(bi % 2) * 2.5
		var by_h: float = DwTerrain.height_at(bx, bz)
		_add_box(s1, Vector3(7.5, 0.32, 0.42), Vector3(bx, by_h + 0.12, bz), "kauri_spar", true)

	var beached_proa: Node3D = _spawn_specialist_vessel("skByssusProa")
	beached_proa.position = Vector3(-80.5, DwTerrain.height_at(-80.5, -75.0) + 0.24, -75.0)
	beached_proa.rotation = Vector3(0.0, 0.35, 0.12)
	s1.add_child(beached_proa)

	var byssus_st: Node3D = _build_hero_station("sk_golden_byssus_carding_wheel_rig")
	byssus_st.position = Vector3(-88.0, DwTerrain.height_at(-88.0, -56.0), -56.0)
	byssus_st.rotation.y = 1.2
	s1.add_child(byssus_st)

	citizen_posts.append({"pos": Vector3(-79.0, 3.20, -4.0), "yaw": 1.57, "people": "cflit_qbon", "clip": "idle_5", "floating": false, "role": "Trench Chain-Warder"})
	citizen_posts.append({"pos": Vector3(-84.5, DwTerrain.height_at(-84.5, -72.0), -72.0), "yaw": 0.6, "people": "shore_kin", "clip": "ual_talk", "floating": false, "role": "Shallow Hull-Scraper"})

	# Hinged Shore-to-Ward Sawn-Nephrite Gangway (`(-72.2, 3.20, 0.0)` -> `Ward #0` clear deck `(-50.0, tide_y + 1.866, 0.0)`)!
	shore_gangway_pivot = Node3D.new()
	shore_gangway_pivot.name = "ShoreToWardGangwayPivot"
	shore_gangway_pivot.position = shore_gangway_anchor
	s1.add_child(shore_gangway_pivot)
	_add_nephrite_gangway(shore_gangway_pivot, Vector3.ZERO, Vector3(shore_gangway_len, 0.0, 0.0), 3.0, true)


func _build_s2_tealcoppice_retort_terraces() -> void:
	var s2: Node3D = Node3D.new()
	s2.name = "S2_SacrificialTealcoppiceTerraces"
	shore_root.add_child(s2)

	# Walkable rock-cut ramp from S1 Quay `(-93, 3.20, -20)` up to S2 Terrace 1 `(-130, 17.2, -20)` & Terrace 2 `(-160, 30.2, -20)`
	_add_rock_stair_flight(s2, Vector3(-93.0, 3.20, -20.0), Vector3(-130.0, DwTerrain.height_at(-130.0, -20.0), -20.0), 3.2)
	_add_rock_stair_flight(s2, Vector3(-132.0, DwTerrain.height_at(-132.0, -20.0), -20.0), Vector3(-162.0, DwTerrain.height_at(-162.0, -20.0), -20.0), 3.0)

	# 3 Sacrificial Coal-Fired Brick Nickel-Ash Calcining Retorts (`0` cottages!) + Bio-Ash Cask Crates
	var retort_coords: Array[Vector2] = [
		Vector2(-133.0, -4.0),
		Vector2(-133.0, 16.0),
		Vector2(-163.0, 6.0),
	]
	for ri: int in range(retort_coords.size()):
		var rc: Vector2 = retort_coords[ri]
		var ry: float = DwTerrain.height_at(rc.x, rc.y)
		_add_box(s2, Vector3(6.2, 1.2, 5.2), Vector3(rc.x, ry - 0.45, rc.y), "serpentinite", true)
		var ret_rig: Node3D = _build_hero_station("dw_sacrificial_nickel_ash_retort_rig")
		ret_rig.position = Vector3(rc.x, ry + 0.15, rc.y)
		ret_rig.rotation.y = PI * 0.5
		s2.add_child(ret_rig)

		# Bio-ash fireclay casks beside each kiln
		for ck: int in range(3):
			_add_cyl(s2, 0.34, 0.32, 0.78, Vector3(rc.x + 1.8, ry + 0.54, rc.y - 1.4 + float(ck) * 0.95), "terracotta_jar", true, Vector3.ZERO, 10)

		var bp: Node3D = _build_setpiece("DW_TealcoppiceCoppiceBoundaryPost")
		bp.position = Vector3(rc.x + 2.8, ry + 0.15, rc.y + 2.2)
		s2.add_child(bp)

	citizen_posts.append({"pos": Vector3(-130.8, DwTerrain.height_at(-133.0, -4.0) + 0.15, -4.0), "yaw": -1.57, "people": "cflit_qbon", "clip": "ual_talk", "floating": false, "role": "Tealcoppice Ash-Burner"})
	citizen_posts.append({"pos": Vector3(-130.8, DwTerrain.height_at(-133.0, 16.0) + 0.15, 16.0), "yaw": -1.57, "people": "shore_kin", "clip": "idle_6", "floating": false, "role": "Pycnandra Kilner"})


func _build_s3_prou_torre_and_refuge_stair() -> void:
	var s3: Node3D = Node3D.new()
	s3.name = "S3_ProuTorreAndRefugeCrown"
	shore_root.add_child(s3)

	# 1. Walkable Rock-Cut Refuge Stair ascending Western Shield past `+48 m` trimline up to `+125.4 m` Araucaria Crown!
	var stair_wps: Array[Vector2] = [
		Vector2(-164.0, -20.0),
		Vector2(-196.0, -24.0), # Crosses +48 m megatsunami trimline!
		Vector2(-232.0, -29.0),
		Vector2(-276.0, -35.0), # +125.4 m Lookout Grove!
	]
	for si: int in range(stair_wps.size() - 1):
		var a2: Vector2 = stair_wps[si]
		var b2: Vector2 = stair_wps[si + 1]
		var pa: Vector3 = Vector3(a2.x, DwTerrain.height_at(a2.x, a2.y), a2.y)
		var pb: Vector3 = Vector3(b2.x, DwTerrain.height_at(b2.x, b2.y), b2.y)
		_add_rock_stair_flight(s3, pa, pb, 2.8)

	# Summit +125.4 m Nephrite & Basalt Tsunami-Lookout Platform (`0` cottages — megalithic ring-cairn & signal beacon!)
	var cr_y: float = DwTerrain.height_at(-280.0, -35.0)
	_add_cyl(s3, 6.2, 5.8, 1.2, Vector3(-280.0, cr_y - 0.35, -35.0), "serpentinite", true, Vector3.ZERO, 16)
	var cr_beacon: Node3D = _build_setpiece("DW_ProuTorreWaveSplitterBeacon")
	cr_beacon.position = Vector3(-280.0, cr_y + 0.25, -35.0)
	s3.add_child(cr_beacon)

	# 2. NE Shoal Knife-Prowed Dry-Stone Columnar-Basalt `Prou-Torre` Inundation Refuge Tower (`(58, -168)`, `+22 m` hatches!)
	var pt_base_y: float = DwTerrain.height_at(DwTerrain.PROU_TORRE_XZ.x, DwTerrain.PROU_TORRE_XZ.y)
	var pt: Node3D = Node3D.new()
	pt.name = "ProuTorreInundationKeep"
	pt.position = Vector3(DwTerrain.PROU_TORRE_XZ.x, pt_base_y - 0.4, DwTerrain.PROU_TORRE_XZ.y)
	# Aim the knife-edge wave-splitter prow toward WNW/NNW (`Steaming Seamounts` & `Farside` tsunami azimuth!)
	pt.rotation.y = deg_to_rad(-28.0)
	s3.add_child(pt)

	# Broad cyclopean basalt base apron
	_add_cyl(pt, 9.2, 7.8, 2.6, Vector3(0.0, 1.1, 0.0), "basalt_columnar", true, Vector3.ZERO, 16)

	# Battered cylindrical basalt refuge drum (`23.6 m` tall -> crest at `+25.8 m` ASL!)
	_add_cyl(pt, 6.8, 5.1, 22.8, Vector3(0.0, 12.6, 0.0), "basalt_columnar", true, Vector3.ZERO, 18)

	# Iconic Knife-Edge Seaward Wave-Splitter Prow (`+Z` local facing tsunami approach!)
	for tier_p: int in range(6):
		var py_t: float = 2.2 + float(tier_p) * 3.4
		var p_len: float = lerpf(5.8, 4.1, float(tier_p) / 5.0)
		_add_box(pt, Vector3(3.6, 3.45, p_len), Vector3(0.0, py_t + 1.5, 3.8 + p_len * 0.25), "basalt_columnar", true, Vector3(0.0, PI * 0.25, 0.0))
	# Centered Paktong cutwater spine armoring the knife-prow arris (`x = 0.0` exact batter match!)
	_add_box(pt, Vector3(0.46, 20.6, 0.68), Vector3(0.0, 12.2, 7.65), "paktong", false, Vector3(-0.095, 0.0, 0.0))

	# Dogged Corrosion-Proof Paktong Inundation Hatches at `+22.0 m` ASL (leeward & flank sides!)
	var hatch_local_y: float = 22.0 - (pt_base_y - 0.4)
	for hang_deg: float in [135.0, 180.0, -135.0]:
		var hr: float = deg_to_rad(hang_deg)
		var h_pos: Vector3 = Vector3(sin(hr) * 5.22, hatch_local_y, cos(hr) * 5.22)
		_add_cyl(pt, 0.68, 0.68, 0.34, h_pos, "paktong_scale", false, Vector3(PI * 0.5, hr, 0.0), 14)
		_add_torus(pt, 0.28, 0.42, h_pos + Vector3(sin(hr) * 0.16, 0.0, cos(hr) * 0.16), "nephrite", Vector3(PI * 0.5, hr, 0.0))

	# Crest Watch Parapet (`+24.2 m`) + Signal Brazier + Clan Plaque
	_add_cyl(pt, 5.45, 5.55, 0.55, Vector3(0.0, 24.1, 0.0), "nephrite_dark", true, Vector3.ZERO, 18)
	var top_beacon: Node3D = _build_setpiece("DW_ProuTorreWaveSplitterBeacon")
	top_beacon.position = Vector3(0.0, 24.38, 0.0)
	pt.add_child(top_beacon)

	var pt_plaque: MeshInstance3D = _add_box(pt, Vector3(1.5, 0.75, 0.08), Vector3(0.0, 5.2, -6.7), "plaque_prou_torre", false)
	pt_plaque.name = "ProuTorrePlaque"


func _add_rock_stair_flight(parent: Node3D, p_a: Vector3, p_b: Vector3, width: float) -> void:
	var delta: Vector3 = p_b - p_a
	var span: float = delta.length()
	var horiz: float = Vector2(delta.x, delta.z).length()
	var yaw_a: float = atan2(delta.x, delta.z)
	var pitch_a: float = -atan2(delta.y, maxf(0.1, horiz))

	var ramp: Node3D = Node3D.new()
	ramp.position = (p_a + p_b) * 0.5
	ramp.rotation = Vector3(pitch_a, yaw_a, 0.0)
	parent.add_child(ramp)

	# Grounded serpentinite stair-embankment curtain down into hillside + stepped treads (zero floating ramps!)
	_add_collider_box(ramp, Vector3(width, 0.65, span + 0.8), Vector3(0.0, -0.32, 0.0))
	_add_box(ramp, Vector3(width * 1.06, 4.80, span + 0.6), Vector3(0.0, -2.42, 0.0), "serpentinite", false)
	var n_treads: int = maxi(4, int(span / 1.4))
	for ti: int in range(n_treads):
		var uz: float = lerpf(-span * 0.48, span * 0.48, float(ti) / float(n_treads - 1))
		_add_box(ramp, Vector3(width * 0.94, 0.10, 0.65), Vector3(0.0, 0.02, uz), "nephrite_dark" if ti % 4 == 0 else "serpentinite", false)


# ---------------------------------------------------------------------------
# Zone Builders (`D1–D4` Pelagic Habitation, Foundry, Dive Trench & Nomad Fleets)
# ---------------------------------------------------------------------------

func _build_d1_great_ward_ring() -> void:
	moonpool_world_centers.clear()

	# Central Syzygy Lithophone & Chain-Moot Raft at `d1_fleet_root` origin `(0, 0, 0)` -> world `(12, tide_y, -8)`!
	var moot_raft: Node3D = Node3D.new()
	moot_raft.name = "SyzygyLithophoneChainMootRaft"
	d1_fleet_root.add_child(moot_raft)

	_add_cyl(moot_raft, 10.6, 11.2, 2.25, Vector3(0.0, 0.74, 0.0), "cypress_hull", false, Vector3.ZERO, 8)
	_add_cyl(moot_raft, 10.9, 10.9, 0.24, Vector3(0.0, WARD_DECK_Y - 0.12, 0.0), "cypress_deck", true, Vector3.ZERO, 8)
	_add_torus(moot_raft, 10.55, 11.05, Vector3(0.0, WARD_DECK_Y, 0.0), "nephrite")

	# Hero Stations on the Chain-Moot Raft: 7-Bar Nephrite Syzygy Lithophone + Quick-Haul Trench Chain Capstan!
	var litho: Node3D = _build_hero_station("fb_seven_bar_nephrite_lithophone_rig")
	litho.position = Vector3(0.0, WARD_DECK_Y, -3.2)
	moot_raft.add_child(litho)

	var capstan: Node3D = _build_hero_station("fb_trench_chain_capstan_mooring_rig")
	capstan.position = Vector3(3.8, WARD_DECK_Y, 3.6)
	moot_raft.add_child(capstan)

	citizen_posts.append({"pos": Vector3(-0.2, WARD_DECK_Y, -1.6), "yaw": 3.14, "people": "cflit_qbon", "clip": "ual_talk", "floating": true, "d1_local": true, "role": "Syzygy Lithophone Cantor"})
	citizen_posts.append({"pos": Vector3(-3.4, WARD_DECK_Y, 2.2), "yaw": 0.85, "people": "cflit_qbon", "clip": "ual_arms_folded", "floating": true, "d1_local": true, "role": "Senior Chain-Mate bKīl-!Brain"})
	citizen_posts.append({"pos": Vector3(2.2, WARD_DECK_Y, 1.4), "yaw": -1.1, "people": "shore_kin", "clip": "agree", "floating": true, "d1_local": true, "role": "Shore-Kin Byssus Syndic"})

	# Horseshoe Ring of `6×` `arkChainedWard` (`89g`) around `(0, 0)` (open mouth to the East toward the `-85 m` Trench!):
	# Ward `#0` sits at local `(-50.0, 0.0, 0.0)` (`rotation.y = 0.0`) -> world `(-38.0, 0.0, -8.0)`!
	# Its clear `+7.4..+8.0 m` cross-bridge corridor sits at local `z = +8.0` -> world `z = 0.0`!
	# At local `(-62.0, WARD_DECK_Y, 8.0)` -> world `(-50.0, WARD_DECK_Y, 0.0)`, the Shore-to-Ward gangway lands cleanly!
	var ward_local_specs: Array[Dictionary] = [
		{"pos": Vector3(-50.0, 0.0, 0.0), "yaw": 0.0},
		{"pos": Vector3(-34.0, 0.0, -44.0), "yaw": 0.58},
		{"pos": Vector3(14.0, 0.0, -52.0), "yaw": 1.35},
		{"pos": Vector3(-32.0, 0.0, 44.0), "yaw": -0.58},
		{"pos": Vector3(16.0, 0.0, 52.0), "yaw": -1.35},
		{"pos": Vector3(54.0, 0.0, -34.0), "yaw": 2.15},
	]

	for wi: int in range(ward_local_specs.size()):
		var ws: Dictionary = ward_local_specs[wi]
		var wpos: Vector3 = ws["pos"] as Vector3
		var wyaw: float = float(ws["yaw"])
		var ward: Node3D = _spawn_ringsea_hull("arkChainedWard")
		ward.name = "ArkChainedWard_%d" % wi
		ward.position = wpos
		ward.rotation.y = wyaw
		d1_fleet_root.add_child(ward)
		_attach_ward_89g_colliders_and_furnishings(ward, wi)
		stats["d1_wards"] = int(stats["d1_wards"]) + 1

		# Record Moon-Pool center in world space for `clickporpoise` surfacing pods!
		moonpool_world_centers.append(Vector3(D1_BASE_CENTER.x + wpos.x, 0.0, D1_BASE_CENTER.y + wpos.z))

		# Walkable Sawn-Nephrite Hinged Gangway from each Ward's clear `+7.8 m` foredeck boulevard to the Central Moot Raft!
		var fwd_dir: Vector3 = Vector3(sin(wyaw), 0.0, cos(wyaw))
		var rgt_dir: Vector3 = Vector3(cos(wyaw), 0.0, -sin(wyaw))
		var ward_bridge_pt: Vector3 = wpos + fwd_dir * 7.8 + rgt_dir * (12.2 if wi == 0 else 0.0)
		ward_bridge_pt.y = WARD_DECK_Y
		var moot_rim_dir: Vector3 = Vector3(ward_bridge_pt.x, 0.0, ward_bridge_pt.z).normalized()
		var moot_edge_pt: Vector3 = moot_rim_dir * 10.2 + Vector3(0.0, WARD_DECK_Y, 0.0)
		_add_nephrite_gangway(d1_fleet_root, ward_bridge_pt, moot_edge_pt, 2.6, true)

		# Citizens on each Ward deck (moon-pool divers & riggers)
		var deck_p1: Vector3 = wpos + fwd_dir * 4.2
		deck_p1.y = WARD_DECK_Y
		citizen_posts.append({
			"pos": deck_p1,
			"yaw": wyaw + PI,
			"people": "cflit_qbon",
			"clip": "idle_3" if wi % 2 == 0 else "ual_talk",
			"floating": true,
			"d1_local": true,
			"role": "Ark-Ward Deck Rigger",
		})

	# Coupled inter-ward perimeter gangways & `2×` `89o` `arkCisternHulk` Monsoon Freshwater Barges!
	var cistern_specs: Array[Dictionary] = [
		{"pos": Vector3(52.0, 0.0, 32.0), "yaw": -2.10},
		{"pos": Vector3(-8.0, 0.0, -68.0), "yaw": 1.57},
	]
	for ci_idx: int in range(cistern_specs.size()):
		var cs_d: Dictionary = cistern_specs[ci_idx]
		var cpos: Vector3 = cs_d["pos"] as Vector3
		var cistern: Node3D = _spawn_specialist_vessel("arkCisternHulk")
		cistern.name = "ArkCisternHulk_%d" % ci_idx
		cistern.position = cpos
		cistern.rotation.y = float(cs_d["yaw"])
		d1_fleet_root.add_child(cistern)
		stats["d1_cisterns"] = int(stats["d1_cisterns"]) + 1

		var c_rim: Vector3 = cpos.normalized() * 10.2 + Vector3(0.0, WARD_DECK_Y, 0.0)
		var c_deck_in: Vector3 = cpos - cpos.normalized() * 9.8 + Vector3(0.0, WARD_DECK_Y, 0.0)
		_add_nephrite_gangway(d1_fleet_root, c_rim, c_deck_in, 2.2, true)


func _build_d2_smelt_reach() -> void:
	# Downwind SE Foundry Mooring (`center ~ (48, 0, 108)`):
	# `5×` `arkSmelter` (`89d`) + `3×` `arkCatamaran` (`89c`) + `1×` `arkBarterLighter` (`89p`) around Foundry Pontoon!
	var hub_pos: Vector3 = Vector3(48.0, 0.0, 104.0)
	var foundry_hub: Node3D = Node3D.new()
	foundry_hub.name = "SmeltReachFoundryHub"
	foundry_hub.position = hub_pos
	d2_smelt_root.add_child(foundry_hub)

	_add_box(foundry_hub, Vector3(16.0, 2.2, 16.0), Vector3(0.0, 0.72, 0.0), "cypress_hull", false)
	_add_box(foundry_hub, Vector3(15.6, 0.24, 15.6), Vector3(0.0, WARD_DECK_Y - 0.12, 0.0), "laterite_brick", true)

	# Walkable Sawn-Nephrite Gangway linking `D1` SE wing `(28, WARD_DECK_Y, 44)` -> `D2` Foundry Hub `(48, WARD_DECK_Y, 96.5)`!
	_add_nephrite_gangway(d2_smelt_root, Vector3(28.0, WARD_DECK_Y, 48.0), Vector3(48.0, WARD_DECK_Y, 96.4), 2.5, true)

	# Glowing Paktong Bellows Smelt Hearths + Silvery Notched Paktong Ingot Stacks!
	for hx: float in [-4.2, 4.2]:
		var hearth: Node3D = _build_hero_station("fb_paktong_bellows_smelt_hearth_rig")
		hearth.position = Vector3(hx, WARD_DECK_Y, 1.5)
		foundry_hub.add_child(hearth)

	# Trade cargo stacks (`paktong_ingot_nephrite_cradle.glb` if present, else PBR paktong ingots on nephrite cradle!)
	var ingot_glb: Node3D = _try_spawn_dynamic_glb("res://data/props/trade/paktong_ingot_nephrite_cradle.glb")
	if ingot_glb != null:
		ingot_glb.position = Vector3(0.0, WARD_DECK_Y, -4.2)
		foundry_hub.add_child(ingot_glb)
	else:
		_add_box(foundry_hub, Vector3(2.2, 0.24, 1.4), Vector3(0.0, WARD_DECK_Y + 0.12, -4.2), "nephrite", true)
		for row_y: int in range(3):
			for col_x: int in range(4):
				_add_box(foundry_hub, Vector3(0.38, 0.18, 0.95), Vector3(-0.62 + float(col_x) * 0.42, WARD_DECK_Y + 0.34 + float(row_y) * 0.19, -4.2), "paktong", false)

	var sm_plaque: MeshInstance3D = _add_box(foundry_hub, Vector3(1.3, 0.65, 0.06), Vector3(0.0, WARD_DECK_Y + 1.4, -7.6), "plaque_smelt_reach", false)
	sm_plaque.name = "SmeltReachPlaque"

	# `5×` `arkSmelter` (`89d`, `deckY = 1.831 m`) fanned downwind around Foundry Hub
	var smelter_offsets: Array[Vector3] = [
		Vector3(-24.0, 0.0, 6.0),
		Vector3(24.0, 0.0, 6.0),
		Vector3(-18.0, 0.0, 34.0),
		Vector3(0.0, 0.0, 38.0),
		Vector3(18.0, 0.0, 34.0),
	]
	for si: int in range(smelter_offsets.size()):
		var spos: Vector3 = hub_pos + smelter_offsets[si]
		var sm_hull: Node3D = _spawn_ringsea_hull("arkSmelter")
		sm_hull.name = "ArkSmelter_%d" % si
		sm_hull.position = spos
		sm_hull.rotation.y = atan2(hub_pos.x - spos.x, hub_pos.z - spos.z)
		d2_smelt_root.add_child(sm_hull)
		_add_collider_box(sm_hull, Vector3(9.6, 0.32, 24.0), Vector3(0.0, 1.67, 0.0))
		# Glowing foundry hearth ember inside each smelter barge
		_add_cyl(sm_hull, 0.85, 0.95, 0.45, Vector3(0.0, 2.35, 1.2), "molten_paktong", false)
		stats["d2_smelters"] = int(stats["d2_smelters"]) + 1

	# `3×` `arkCatamaran` (`89c`) Foundry Crew Dwelling Arks + `1×` `arkBarterLighter` (`89p`)
	var cat_offsets: Array[Vector3] = [
		Vector3(-34.0, 0.0, -18.0),
		Vector3(34.0, 0.0, -18.0),
		Vector3(42.0, 0.0, 24.0),
	]
	for ci: int in range(cat_offsets.size()):
		var cpos: Vector3 = hub_pos + cat_offsets[ci]
		var cat_h: Node3D = _spawn_ringsea_hull("arkCatamaran")
		cat_h.name = "SmeltCatamaran_%d" % ci
		cat_h.position = cpos
		cat_h.rotation.y = atan2(hub_pos.x - cpos.x, hub_pos.z - cpos.z)
		d2_smelt_root.add_child(cat_h)
		_add_collider_box(cat_h, Vector3(11.2, 0.32, 30.0), Vector3(0.0, 1.70, 0.0))
		stats["d2_catamarans"] = int(stats["d2_catamarans"]) + 1

	var lighter: Node3D = _spawn_specialist_vessel("arkBarterLighter")
	lighter.position = hub_pos + Vector3(14.5, 0.0, -16.0)
	lighter.rotation.y = 0.4
	d2_smelt_root.add_child(lighter)

	citizen_posts.append({"pos": hub_pos + Vector3(-2.6, WARD_DECK_Y, 1.6), "yaw": -1.57, "people": "cflit_qbon", "clip": "ual_talk", "floating": true, "d1_local": false, "role": "Smelt-Master !Taid-!Swel"})
	citizen_posts.append({"pos": hub_pos + Vector3(2.6, WARD_DECK_Y, 1.6), "yaw": 1.57, "people": "cflit_qbon", "clip": "idle_5", "floating": true, "d1_local": false, "role": "Paktong Bellows Founder"})


func _build_d3_trench_lip_and_diving_bell() -> void:
	# D3 Trench-Lip Dive Line moored directly along the `-6 m -> -85 m` SE Fault-Graben Lip (`x ~ 136..178 m`)!
	# Staging Pontoon at `(144, 0, 12)` connected by walkable Sawn-Nephrite Gangway from `D1` East mouth `(22, WARD_DECK_Y, -8)`!
	var stage_pos: Vector3 = Vector3(144.0, 0.0, 12.0)
	var stage_raft: Node3D = Node3D.new()
	stage_raft.name = "TrenchLipDiveStagingPontoon"
	stage_raft.position = stage_pos
	d3_trench_root.add_child(stage_raft)

	_add_box(stage_raft, Vector3(13.0, 2.1, 16.0), Vector3(0.0, 0.70, 0.0), "cypress_hull", false)
	_add_box(stage_raft, Vector3(12.6, 0.24, 15.6), Vector3(0.0, WARD_DECK_Y - 0.12, 0.0), "cypress_deck", true)

	# Walkable gangway from D1 East Chain-Moot Raft `(22.2, WARD_DECK_Y, -6.0)` -> mid-float pontoon `(84, 0, 3)` -> D3 `(137.8, WARD_DECK_Y, 12)`!
	var mid_float: Node3D = Node3D.new()
	mid_float.position = Vector3(82.0, 0.0, 2.0)
	d3_trench_root.add_child(mid_float)
	_add_box(mid_float, Vector3(8.5, 2.0, 8.5), Vector3(0.0, 0.68, 0.0), "cypress_hull", false)
	_add_box(mid_float, Vector3(8.2, 0.24, 8.2), Vector3(0.0, WARD_DECK_Y - 0.12, 0.0), "cypress_deck", true)

	_add_nephrite_gangway(d3_trench_root, Vector3(22.2, WARD_DECK_Y, -6.5), Vector3(78.2, WARD_DECK_Y, 1.5), 2.4, true)
	_add_nephrite_gangway(d3_trench_root, Vector3(85.8, WARD_DECK_Y, 2.5), Vector3(137.8, WARD_DECK_Y, 12.0), 2.4, true)

	# Hero Station: 260 Hz Ceramic/Nephrite Hydrophone & Twin-Striker Paktong Ghost-Tsunami Gong (`[E]` triggers 4-min haul-out!)
	var gong_rig: Node3D = _build_hero_station("fb_trench_hydrophone_tsunami_gong_rig")
	gong_rig.position = Vector3(0.0, WARD_DECK_Y, -4.2)
	stage_raft.add_child(gong_rig)
	hydrophone_gong_world_pos = stage_pos + Vector3(0.0, WARD_DECK_Y, -4.2)

	# Frost-Coral Brine Carboys on D3 staging deck
	var coral_glb: Node3D = _try_spawn_dynamic_glb("res://data/props/trade/frost_coral_brine_carboy.glb")
	if coral_glb != null:
		coral_glb.position = Vector3(-3.8, WARD_DECK_Y, 4.5)
		stage_raft.add_child(coral_glb)
	else:
		for k_cb: int in range(3):
			_add_cyl(stage_raft, 0.34, 0.30, 0.82, Vector3(-3.8 + float(k_cb) * 0.88, WARD_DECK_Y + 0.41, 4.5), "frost_coral", true, Vector3.ZERO, 10)
			_add_torus(stage_raft, 0.31, 0.38, Vector3(-3.8 + float(k_cb) * 0.88, WARD_DECK_Y + 0.62, 4.5), "paktong")

	# `3×` `arkBellScow` (`89m`), with `BellScow #0` at `(158, 0, 12)` joined by walkable gangway & hosting the `[E]` Diving Bell!
	var bell_scow_coords: Array[Vector3] = [
		Vector3(BELL_SCOW_XZ.x, 0.0, BELL_SCOW_XZ.y),
		Vector3(160.0, 0.0, -18.0),
		Vector3(156.0, 0.0, 42.0),
	]
	for bi: int in range(bell_scow_coords.size()):
		var bpos: Vector3 = bell_scow_coords[bi]
		var scow: Node3D = _spawn_specialist_vessel("arkBellScow")
		scow.name = "ArkBellScow_%d" % bi
		scow.position = bpos
		d3_trench_root.add_child(scow)
		stats["d3_bell_scows"] = int(stats["d3_bell_scows"]) + 1
		if bi == 0:
			_add_nephrite_gangway(d3_trench_root, Vector3(150.2, WARD_DECK_Y, 12.0), Vector3(154.8, 1.85, 12.0), 2.2, true)
			_build_interactive_diving_bell(scow)
		else:
			# Static staged bell on secondary scows
			_add_cyl(scow, 1.15, 0.92, 2.35, Vector3(0.0, 2.95, 0.0), "paktong_scale", false, Vector3.ZERO, 14)

	# `6×` `arkDiveTender` (`89e`) along the `-85 m` trench drop-off
	for ti: int in range(6):
		var tz: float = -48.0 + float(ti) * 24.0
		var tx: float = 136.0 - tz * 0.16 + float(ti % 2) * 8.0
		var tender: Node3D = _spawn_ringsea_hull("arkDiveTender")
		tender.name = "ArkDiveTender_%d" % ti
		tender.position = Vector3(tx, 0.0, tz)
		tender.rotation.y = 0.25 + float(ti % 3) * 0.35
		d3_trench_root.add_child(tender)
		_add_collider_box(tender, Vector3(7.6, 0.30, 19.5), Vector3(0.0, 1.52, 0.0))
		stats["d3_tenders"] = int(stats["d3_tenders"]) + 1

	# `4×` `arkHydroSkiff` (`89n`) + `260 Hz` Submerged Hydrophone Watch Buoys along outer tsunami-watch line!
	for hi: int in range(4):
		var hz: float = -42.0 + float(hi) * 34.0
		var hx: float = 192.0 + float(hi % 2) * 10.0
		var skiff: Node3D = _spawn_specialist_vessel("arkHydroSkiff")
		skiff.name = "ArkHydroSkiff_%d" % hi
		skiff.position = Vector3(hx, 0.0, hz)
		skiff.rotation.y = 1.45
		d3_trench_root.add_child(skiff)
		stats["d3_hydro_skiffs"] = int(stats["d3_hydro_skiffs"]) + 1

		var hbuoy: Node3D = _build_setpiece("DW_SubmergedHydrophoneBuoy")
		hbuoy.position = Vector3(hx + 9.0, 0.0, hz + 6.0)
		d3_trench_root.add_child(hbuoy)

	citizen_posts.append({"pos": stage_pos + Vector3(0.0, WARD_DECK_Y, -2.5), "yaw": 0.0, "people": "cflit_qbon", "clip": "idle_13", "floating": true, "d1_local": false, "role": "260 Hz Hydrophone Listener"})
	citizen_posts.append({"pos": Vector3(155.2, 1.85, 12.0), "yaw": 1.57, "people": "cflit_qbon", "clip": "ual_talk", "floating": true, "d1_local": false, "role": "Diving-Bell Tender"})


## Builds the interactive `[E]` Descendable Open-Bottom `Paktong` & Rock-Crystal Air-Pocket Diving Bell
## suspended from `ArkBellScow_0` at `(158.0, 12.0)`, lowering smoothly down to `-52.0 m` in the brucite grotto!
func _build_interactive_diving_bell(scow_node: Node3D) -> void:
	diving_bell_winch = scow_node

	diving_bell_cable = _add_cyl(scow_node, 0.055, 0.055, 4.0, Vector3(0.0, 4.85, 0.0), "paktong", false, Vector3.ZERO, 8)
	diving_bell_cable.name = "DivingBellCable"

	diving_bell_rig = Node3D.new()
	diving_bell_rig.name = "InteractivePaktongDivingBell"
	diving_bell_rig.position = Vector3(0.0, 1.85, 0.0)
	scow_node.add_child(diving_bell_rig)

	# Walkable annular/grated crew stirrup platform (`y = 0.0` inside bell rig) so `CharacterBody3D` stands securely!
	_add_cyl(diving_bell_rig, 1.32, 1.32, 0.16, Vector3(0.0, -0.08, 0.0), "paktong_dark", true, Vector3.ZERO, 16)

	# Cast-Paktong Crown Dome (`y = 2.45..3.10 m`) + Sawn-Nephrite Ballast Collar (`y = 0.18 m`)
	_add_cyl(diving_bell_rig, 1.38, 0.72, 0.72, Vector3(0.0, 2.68, 0.0), "paktong_scale", true, Vector3.ZERO, 16)
	_add_torus(diving_bell_rig, 1.24, 1.48, Vector3(0.0, 0.22, 0.0), "nephrite")
	_add_torus(diving_bell_rig, 1.22, 1.42, Vector3(0.0, 2.32, 0.0), "paktong")
	_add_torus(diving_bell_rig, 0.20, 0.36, Vector3(0.0, 3.16, 0.0), "paktong", Vector3(PI * 0.5, 0.0, 0.0))

	# 6 Paktong vertical mullions framing 360° Rock-Crystal observation panes (`y = 0.25..2.32 m`)!
	for mi_i: int in range(6):
		var mang: float = float(mi_i) * TAU / 6.0
		_add_cyl(diving_bell_rig, 0.075, 0.075, 2.15, Vector3(cos(mang) * 1.32, 1.28, sin(mang) * 1.32), "paktong", false, Vector3.ZERO, 8)

	var crystal_shell: CylinderMesh = CylinderMesh.new()
	crystal_shell.bottom_radius = 1.29
	crystal_shell.top_radius = 1.26
	crystal_shell.height = 2.04
	crystal_shell.radial_segments = 18
	crystal_shell.cap_top = false
	crystal_shell.cap_bottom = false
	var m_crys: MeshInstance3D = MeshInstance3D.new()
	m_crys.mesh = crystal_shell
	m_crys.material_override = mat_lib.call("get_mat", "rock_crystal_glass") as Material
	m_crys.position = Vector3(0.0, 1.28, 0.0)
	diving_bell_rig.add_child(m_crys)

	# Warm frost-coral & oil-lamp interior air-pocket light illuminating nearby `-52 m` brucite vents!
	var bell_lamp: OmniLight3D = OmniLight3D.new()
	bell_lamp.light_color = Color(0.58, 0.96, 1.00)
	bell_lamp.light_energy = 2.6
	bell_lamp.omni_range = 26.0
	bell_lamp.position = Vector3(0.0, 2.15, 0.0)
	diving_bell_rig.add_child(bell_lamp)


func _build_d4_nomad_fleet_berths() -> void:
	# D4 Dynamic 5-Fleet Nomad Roadstead (`z in [-175, -92]`, north roadstead + outer Farport quarantine/barter buoy!)
	nomad_fleet_nodes.clear()

	var fleet_berth_specs: Array[Dictionary] = [
		{"id": "ward_ring", "pos": Vector3(18.0, 0.0, -112.0), "yaw": 0.25, "hulls": ["arkCatamaran", "arkDiveTender", "arkScoutTri"]},
		{"id": "smelt_fleet", "pos": Vector3(68.0, 0.0, -118.0), "yaw": -0.30, "hulls": ["arkSmelter", "arkCatamaran", "arkScoutTri"]},
		{"id": "trench_fleet", "pos": Vector3(122.0, 0.0, -98.0), "yaw": -0.65, "hulls": ["arkDiveTender", "arkCatamaran", "arkScoutTri"]},
		{"id": "outer_whalers", "pos": Vector3(18.0, 0.0, -148.0), "yaw": 0.35, "hulls": ["hkWhaleCat", "hkWhaleCat", "arkCatamaran"]},
		{"id": "island_traders", "pos": Vector3(114.0, 0.0, -148.0), "yaw": -0.45, "hulls": ["arkCatamaran", "arkSmelter", "arkScoutTri"]},
	]

	for fs: Dictionary in fleet_berth_specs:
		var fid: String = str(fs["id"])
		var f_grp: Node3D = Node3D.new()
		f_grp.name = "NomadFleet_%s" % fid
		f_grp.position = fs["pos"] as Vector3
		f_grp.rotation.y = float(fs["yaw"])
		d4_nomad_root.add_child(f_grp)

		var hull_keys: Array = fs["hulls"] as Array
		for hi: int in range(hull_keys.size()):
			var hkey: String = str(hull_keys[hi])
			var hnode: Node3D = _spawn_ringsea_hull(hkey)
			hnode.position = Vector3(float(hi - 1) * 18.5, 0.0, float(hi % 2) * 8.0)
			f_grp.add_child(hnode)
			stats["d4_nomad_berths"] = int(stats["d4_nomad_berths"]) + 1

		nomad_fleet_nodes[fid] = f_grp

	var q_buoy: Node3D = _build_setpiece("FB_FarportQuarantineBoomBuoy")
	q_buoy.position = Vector3(154.0, 0.0, -138.0)
	d4_nomad_root.add_child(q_buoy)


# ---------------------------------------------------------------------------
# Live Frame Updates: KTIDE Heave, Diving-Bell Winch, 5-Fleet Sync & Haul-Out!
# ---------------------------------------------------------------------------

func sync_moored_fleets(active_fleet_ids: Array[String]) -> void:
	for fid_v: Variant in nomad_fleet_nodes.keys():
		var fid: String = str(fid_v)
		var fnode: Node3D = nomad_fleet_nodes[fid] as Node3D
		if fnode != null:
			fnode.visible = active_fleet_ids.has(fid)


func set_diving_bell_world_y(target_y: float) -> void:
	var deck_world_y: float = current_tide_y + 1.85
	var clamped_y: float = clampf(target_y, BELL_MIN_Y, deck_world_y)
	bell_target_y_world = clamped_y
	bell_depth_offset = clamped_y - deck_world_y
	_refresh_diving_bell_transform()


func get_diving_bell_world_pos() -> Vector3:
	if diving_bell_rig != null and diving_bell_rig.is_inside_tree():
		return diving_bell_rig.global_position
	return Vector3(BELL_SCOW_XZ.x, current_tide_y + 1.85 + bell_depth_offset, BELL_SCOW_XZ.y)


func _refresh_diving_bell_transform() -> void:
	if diving_bell_rig == null:
		return
	var local_y: float = 1.85 + bell_depth_offset
	diving_bell_rig.position = Vector3(0.0, local_y, 0.0)
	if diving_bell_cable != null:
		var top_y: float = 6.75
		var bot_y: float = local_y + 3.05
		var c_len: float = maxf(0.4, top_y - bot_y)
		var cm: CylinderMesh = diving_bell_cable.mesh as CylinderMesh
		if cm != null:
			cm.height = c_len
		diving_bell_cable.position = Vector3(0.0, (top_y + bot_y) * 0.5, 0.0)


func update_tide_and_haul(tide_y: float, haul_u: float, dt: float) -> void:
	current_tide_y = tide_y
	current_haul_u = clampf(haul_u, 0.0, 1.0)

	# 1. Smoothly heave all floating zones with `KTIDE`, and warp `D1` eastward over `-85 m` escape trench during drill!
	var d1_xz: Vector2 = D1_BASE_CENTER.lerp(D1_HAUL_TARGET, current_haul_u)
	if d1_fleet_root != null:
		d1_fleet_root.position = Vector3(d1_xz.x, tide_y, d1_xz.y)
	if d2_smelt_root != null:
		d2_smelt_root.position.y = tide_y
	if d3_trench_root != null:
		d3_trench_root.position.y = tide_y
	if d4_nomad_root != null:
		d4_nomad_root.position.y = tide_y

	# Update moonpool world centers for `clickporpoise` pods
	var ward_local_xs: Array[Vector2] = [
		Vector2(-50.0, 0.0), Vector2(-34.0, -44.0), Vector2(14.0, -52.0),
		Vector2(-32.0, 44.0), Vector2(16.0, 52.0), Vector2(54.0, -34.0),
	]
	moonpool_world_centers.clear()
	for wl: Vector2 in ward_local_xs:
		moonpool_world_centers.append(Vector3(d1_xz.x + wl.x, tide_y, d1_xz.y + wl.y))

	# 2. Pitch hinged Shore-to-Ward gangway to track `KTIDE` sea level (retracts onto quay when fleet warps to trench!)
	if shore_gangway_pivot != null:
		if current_haul_u > 0.06:
			shore_gangway_pivot.rotation = Vector3(0.0, 0.0, 0.28)
		else:
			var target_world: Vector3 = Vector3(d1_xz.x + ward0_land_local.x, tide_y + WARD_DECK_Y, d1_xz.y + ward0_land_local.z)
			var d_gw: Vector3 = target_world - shore_gangway_anchor
			var h_gw: float = Vector2(d_gw.x, d_gw.z).length()
			shore_gangway_pivot.rotation = Vector3(0.0, atan2(d_gw.x, d_gw.z) - PI * 0.5, atan2(d_gw.y, maxf(0.1, h_gw)))
			# Note: our gangway extends along +Z inside `shore_gangway_pivot`? Wait: `_add_nephrite_gangway(pivot, ZERO, Vector3(len, 0, 0))`
			# aligned along `+X` (`yaw = PI/2`), so pitching around Z (`atan2(dy, dx)`) tilts `+X` cleanly onto `target_world`!
			shore_gangway_pivot.rotation = Vector3(0.0, 0.0, atan2(d_gw.y, maxf(0.1, d_gw.x)))

	# 3. Step Diving Bell winch smoothly when active
	var deck_wy: float = tide_y + 1.85
	var want_wy: float = BELL_MIN_Y if bell_descending else deck_wy
	if dt > 0.0:
		var cur_wy: float = deck_wy + bell_depth_offset
		var step_m: float = 9.5 * dt
		if absf(want_wy - cur_wy) <= step_m:
			cur_wy = want_wy
		else:
			cur_wy += signf(want_wy - cur_wy) * step_m
		bell_target_y_world = cur_wy
		bell_depth_offset = cur_wy - deck_wy
	_refresh_diving_bell_transform()

	# 4. Animate Hero Station mechanical pivots (`bellows`, `lithophone`, `capstan`, `retort`, `winch`)
	var t_now: float = float(Time.get_ticks_msec()) * 0.001
	var capstan_boost: float = 8.0 if (current_haul_u > 0.001 and current_haul_u < 0.999) else 1.0
	for ap: Dictionary in animated_pivots:
		var nd: Node3D = ap["node"] as Node3D
		if nd == null:
			continue
		var kind: String = str(ap["kind"])
		var amp: float = float(ap["amp"])
		var spd: float = float(ap["speed"])
		var ph: float = float(ap["phase"])
		match kind:
			"rock_x":
				nd.rotation.x = sin(t_now * spd + ph) * amp
			"rock_z":
				nd.rotation.z = sin(t_now * spd + ph) * amp
			"bob_y":
				nd.position.y = 1.45 + sin(t_now * spd + ph) * amp
			"spin_x":
				nd.rotation.x = fmod(nd.rotation.x + dt * spd, TAU)
			"spin_z":
				nd.rotation.z = fmod(nd.rotation.z + dt * spd, TAU)
			"capstan_y":
				nd.rotation.y = fmod(nd.rotation.y + dt * spd * capstan_boost, TAU)


func d1_fleet_center_world() -> Vector3:
	if d1_fleet_root != null:
		return d1_fleet_root.global_position
	var xz: Vector2 = D1_BASE_CENTER.lerp(D1_HAUL_TARGET, current_haul_u)
	return Vector3(xz.x, current_tide_y, xz.y)
