extends Node3D
## GODOT-NATIVE 1K-PBR REGIONAL LOOK PASS FOR BATTERED ISLE (`4` STATIONS: `cove`, `plug`, `strait`, `rampart`)
## (`godot/batteredisle/bi_region_look.gd`).
##
## Orchestrates:
##   1. `batteredisle_ground.gdshader` 3 `KSTRATA` lithologies (`worn-scoria-palagonite` 14 deg dip,
##      `olivine-plug-basalt` 82 deg dip + emerald `Ni=180` garnierite veins, `upturned-coal-collar` 42 deg dip
##      black `coal=201` & `oil=78` tar seams) — strictly extinct (`0` fumaroles/lava/thermal geysers) & riverless!
##   2. Interactive 3-Mode Sea & Blowhole Physics (`set_batter_mode("calm" | "gale" | "drawdown")` via `KBatterPhys`):
##      - `calm` (`0.0 m`) / `gale` (`waveEnergy = 1.65`): 3 rhythmic `35.8 Hz` pneumatic wave-compression blowhole
##        salt-spray plumes (`bh-north`, `bh-mid`, `bh-south`) active on `rampart`.
##      - `drawdown` (`-12.0 m` WNW on `rampart`, `-3.4 m` leeward on `cove`/`strait`): drops sea level, exposes
##        submerged radial feeder-dike hogback reefs & subtidal `soundkelp`, drops the gong-well float rod, and
##        **silences all 3 pneumatic blowhole plumes & blowhole hazards**!
##      - Sanitizes upstream JS `haz:wnw-tsunami-bench` dry-rock drowning bug & `0`-dose blowhole/reef hazards.
##   3. 29-species x 5-stage (`102 deg` ESE wind-sheared) flora with strict trimline (`+56 m` WNW vs `+18 m` leeward),
##      leeward-only `coconut` strand, ultramafic-only `Ni=180` metallophytes (`0` on `strait`), `plug`-only endemics,
##      `<= 12 m` palagonite contact-spring herbs, and `<= -0.5 m` submarine `soundkelp` (`0` terrestrial `landkelp`,
##      `0` `Myrmecodia`, `0` brucite stacks!).
##   4. 6 endemic fauna (`BiFauna`), `_exile_dress` unpainted `eternian.glb` exile architecture (`0` gold, `0` masks,
##      `0` cyan glow), `BatteredIsle_ChiselledLintelAndDrawdownGongWell`, `battered_port_tsunami_cliff_hoist_rig`,
##      `bp_blockade_lugger`, `"battered_isle"` trade goods, and `17 km` `KFAR` misted Shroudhills mainland tors!

const KRand := preload("res://tests/rand/krand.gd")
const KBatterPhysScript := preload("res://krator/biome/batter_phys.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const BiFloraAndLandforms := preload("res://batteredisle/bi_flora_and_landforms.gd")
const BiFauna := preload("res://batteredisle/bi_fauna.gd")
const BI_GROUND_SHADER := preload("res://shaders/batteredisle_ground.gdshader")

const STATION_MODES: Dictionary = {
	"cove": 0,
	"plug": 1,
	"rampart": 2,
	"strait": 3,
}

# Blowhole vent throats on `rampart` matching upstream JS & `KBatterPhys.blowholeAt`
const RAMPART_BLOWHOLES: Array[Dictionary] = [
	{"id": "bh-north", "x": -58.0, "z": -112.0, "elev": 8.5, "coast": 18.0, "phase_off": 0.0},
	{"id": "bh-mid", "x": -36.0, "z": 14.0, "elev": 18.5, "coast": 24.0, "phase_off": 0.33},
	{"id": "bh-south", "x": -48.0, "z": 128.0, "elev": 16.5, "coast": 22.0, "phase_off": 0.67},
]

var _bi_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _eternian_protos: Dictionary = {}
var _flora_protos: Dictionary = {}
var _trade_cache: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _sea_nodes: Array[Dictionary] = [] # [{node, base_y}]
var _lugger_nodes: Array[Node3D] = []
var _gong_float_rod: Node3D = null
var _blowholes: Array[Dictionary] = []
var _hazard_ids: Array[String] = []
var _active_hazard_world: Variant = null
var _active_station: String = ""
var _active_sampler: RefCounted = null
var _batter_mode: String = "calm"
var _sea_level_m: float = 0.0
var _clock: float = 0.0

var placed_flora: Array[Dictionary] = []
var exile_dress_stats: Dictionary = {"gold_replaced": 0, "masks_blanked": 0}
var last_stats: Dictionary = {}


func _ready() -> void:
	name = "BatteredIsleRegionLookPass"
	set_process(true)


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "batteredisle"


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	if station_id == "rampart":
		# Frame BOTH the pneumatic blowhole bench AND the WNW sea/dike-reef shelf so `-12.0 m` drawdown is unmistakable!
		var sea_pt := Vector2(-175.0, -48.0)
		var found_sea := false
		for rz: float in [-90.0, -45.0, 0.0, 45.0, 90.0]:
			for rx: float in [-210.0, -180.0, -150.0, -120.0, -90.0]:
				if float(sampler.call("terrain_h", rx, rz)) < -2.2:
					sea_pt = Vector2(rx, rz)
					found_sea = true
					break
			if found_sea:
				break
		var bh_mid := Vector2(-36.0, 14.0)
		var dir_to_sea := (sea_pt - bh_mid).normalized()
		var ep_r := bh_mid - dir_to_sea * 58.0 + Vector2(-dir_to_sea.y, dir_to_sea.x) * 28.0
		var tp_r := bh_mid.lerp(sea_pt, 0.54)
		var ey_r := maxf(float(sampler.call("terrain_h", ep_r.x, ep_r.y)), 0.0) + 13.5
		var ty_r := maxf(float(sampler.call("terrain_h", tp_r.x, tp_r.y)), -2.0) + 2.5
		return {"eye": Vector3(ep_r.x, ey_r, ep_r.y), "target": Vector3(tp_r.x, ty_r, tp_r.y)}
	var specs: Dictionary = {
		"cove": [Vector2(98.0, 96.0), 8.2, Vector2(134.0, 52.0), 4.2],
		"plug": [Vector2(146.0, -52.0), 12.0, Vector2(88.0, 6.0), 14.0],
		"strait": [Vector2(74.0, -48.0), 12.0, Vector2(8.0, 18.0), 3.0],
	}
	if not specs.has(station_id):
		return {}
	var r: Array = specs[station_id]
	var ep: Vector2 = r[0]
	var tp: Vector2 = r[2]
	var ey := maxf(float(sampler.call("terrain_h", ep.x, ep.y)), 0.0) + float(r[1])
	var ty := maxf(float(sampler.call("terrain_h", tp.x, tp.y)), 0.0) + float(r[3])
	return {"eye": Vector3(ep.x, ey, ep.y), "target": Vector3(tp.x, ty, tp.y)}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array[Dictionary]:
	if sampler == null:
		return []
	var rows_by_st: Dictionary = {
		"cove": [
			["Exile Cliff Hoist & Chiselled Lintel Well", Vector2(126.0, 74.0), 8.5, Vector2(148.0, 42.0), 4.0],
			["Leeward Coconut Strand & Blockade Lugger", Vector2(64.0, 96.0), 7.0, Vector2(36.0, 56.0), 2.0],
		],
		"plug": [
			["Emerald Garnierite-Serpentine Seam (+82 deg)", Vector2(138.0, -36.0), 9.0, Vector2(106.0, -8.0), 10.0],
		],
		"rampart": [
			["35.8 Hz Pneumatic Blowhole Bench", Vector2(-82.0, 34.0), 10.0, Vector2(-36.0, 14.0), 6.0],
			["+56 m WNW Megatsunami Trimline & Castaway Hulk", Vector2(74.0, -44.0), 12.0, Vector2(134.0, -68.0), 6.0],
		],
		"strait": [
			["Upturned Coal=201 Collar & 17 km Shroudhills Mist", Vector2(-24.0, -96.0), 14.0, Vector2(180.0, -30.0), 8.0],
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
	# Restore any shifted sea meshes before clearing
	for sn: Dictionary in _sea_nodes:
		var raw_nd: Variant = sn.get("node")
		if raw_nd != null and is_instance_valid(raw_nd):
			(raw_nd as Node3D).position.y = float(sn["base_y"])
	_sea_nodes.clear()
	_lugger_nodes.clear()
	_gong_float_rod = null
	_blowholes.clear()
	placed_flora.clear()
	exile_dress_stats = {"gold_replaced": 0, "masks_blanked": 0}
	_batter_mode = "calm"
	_sea_level_m = 0.0
	_active_station = ""
	_active_sampler = null
	if _fauna != null:
		_fauna.clear_state()
	if _bi_root != null and is_instance_valid(_bi_root):
		if _bi_root.get_parent() != null:
			_bi_root.get_parent().remove_child(_bi_root)
		_bi_root.free()
	_bi_root = Node3D.new()
	_bi_root.name = "BatteredIsleActiveRoot"
	add_child(_bi_root)


func _ensure_assets() -> void:
	if _assets_ready:
		return
	var repo := KitPbrHydrator.repo_root()
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)

	for spec: Array in [
		["basalt", "rock.basalt.polygonal", Color(0.32, 0.34, 0.37), 0.85, 0.0, 0.46, false],
		["palagonite", "rock.palagonite", Color(0.76, 0.56, 0.30), 0.86, 0.0, 0.42, false],
		["slate", "rock.megabreccia", Color(0.36, 0.40, 0.40), 0.82, 0.0, 0.50, false],
		["shroudhills_far", "rock.basalt.polygonal", Color(0.34, 0.42, 0.48), 0.90, 0.0, 0.16, false],
		["bark", "bark.ironbark", Color(0.84, 0.80, 0.76), 0.87, 0.0, 0.85, true],
		["foliage", "bark.mossy", Color(0.88, 0.92, 0.86), 0.84, 0.0, 0.95, true],
		["kelp", "bark.mossy", Color(0.78, 0.82, 0.62), 0.78, 0.0, 0.90, true],
		["timber", "bark.whorled", Color(0.48, 0.36, 0.26), 0.85, 0.0, 0.68, true],
		["sail", "bark.coir", Color(0.72, 0.72, 0.70), 0.88, 0.0, 0.80, true],
		["bronze", "rock.basalt.oxidised", Color(0.58, 0.46, 0.26), 0.62, 0.34, 0.65, false],
		["iron", "rock.ironstone.banded", Color(0.30, 0.31, 0.34), 0.68, 0.36, 0.65, false],
	]:
		var m := OhSereneFauna.make_pbr(
			repo + "/core/materials/library/" + str(spec[1]), tex_fn,
			spec[2] as Color, float(spec[3]), float(spec[4]), Vector3.ONE * float(spec[5]), true
		)
		m.vertex_color_use_as_albedo = bool(spec[6])
		m.emission_enabled = false
		m.clearcoat_enabled = false
		if str(spec[0]) in ["foliage", "kelp"]:
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mats[str(spec[0])] = m

	var spray_mat := StandardMaterial3D.new()
	spray_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	spray_mat.albedo_texture = OrganicLoft.make_soft_radial_puff_texture()
	spray_mat.albedo_color = Color(0.86, 0.91, 0.94, 0.44)
	spray_mat.roughness = 0.88
	spray_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	spray_mat.billboard_keep_scale = true
	spray_mat.emission_enabled = false
	_mats["spray_puff"] = spray_mat

	_flora_protos = BiFloraAndLandforms.build_all_prototypes(_mats)
	_eternian_protos = KitPbrHydrator.load_hydrated_kit("eternian", repo, tex_fn, _kit_mat_cache)
	_fauna = BiFauna.new()
	_assets_ready = true


func _bind_ground_shader(world_root: Node3D, station_id: String, trim_m: float) -> void:
	var repo := KitPbrHydrator.repo_root()
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)
	var slots: Array[Array] = [
		["s0", "rock.palagonite"],
		["s1", "rock.basalt.polygonal"],
		["s2", "ground.scoria"],
		["s3", "rock.serpentinite"],
		["s4", "rock.sandstone_blocks_04"],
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
		sm.shader = BI_GROUND_SHADER
		sm.set_shader_parameter("station_mode", st_mode)
		sm.set_shader_parameter("trimline_m", trim_m)
		sm.set_shader_parameter("sea_level_m", 0.0)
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


func _collect_sea_water_meshes(world_root: Node3D) -> void:
	var is_plug := station_is_dry_plug()
	var host := get_parent()
	var far_root: Node3D = host.get("far_terrain_root") as Node3D if host != null else null
	var sea_mat := OrganicLoft.make_depth_feathered_water_material(
		OrganicLoft.srgb(0.16, 0.40, 0.44),
		OrganicLoft.srgb(0.05, 0.19, 0.26),
		0.085 if _active_station == "rampart" else 0.055,
		Vector2(0.05, 0.04)
	)
	for rt: Node in [world_root, far_root]:
		if rt == null or not is_instance_valid(rt):
			continue
		var stack: Array[Node] = [rt]
		while not stack.is_empty():
			var cur: Node = stack.pop_back()
			if cur == _bi_root:
				continue
			# Hide any legacy exported JS blowhole/steam particles inside `world_root` so `KBatterPhys` owns blowhole plumes 100%!
			if cur is GPUParticles3D or cur is CPUParticles3D:
				(cur as Node3D).visible = false
				continue
			for ch: Node in cur.get_children():
				stack.push_back(ch)
			if not (cur is MeshInstance3D):
				continue
			var mi := cur as MeshInstance3D
			var nm_l := mi.name.to_lower()
			var p_nm := mi.get_parent().name.to_lower() if mi.get_parent() != null else ""
			var km: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
			var is_water_mesh := nm_l.contains("water") or p_nm == "water" or km.has("water") or str(km.get("kind", "")) in ["open", "flow", "fall", "river"]
			if not is_water_mesh:
				continue
			if is_plug:
				mi.visible = false
				continue
			var w_kind := str(km.get("kind", "open")).to_lower()
			var is_river_or_fall := (
				w_kind in ["flow", "fall", "river", "stream", "cascade"]
				or nm_l.contains("flow") or nm_l.contains("fall") or nm_l.contains("river") or nm_l.contains("plunge")
				or float(km.get("level", 0.0)) > 0.5
			)
			if is_river_or_fall:
				mi.visible = false
			else:
				mi.material_override = sea_mat
				if mi.mesh != null:
					for si: int in range(mi.mesh.get_surface_count()):
						mi.set_surface_override_material(si, sea_mat)
				_sea_nodes.append({"node": mi, "base_y": mi.position.y})


func station_is_dry_plug() -> bool:
	return _active_station == "plug"


func _spring_anchors_for_station(station_id: String, cb: Vector4) -> Array[Vector2]:
	var cx := 0.5 * (cb.x + cb.z)
	var cz := 0.5 * (cb.y + cb.w)
	if station_id == "cove":
		return [Vector2(36.0, -82.0), Vector2(118.0, 58.0)]
	if station_id == "plug":
		return [Vector2(4.0, 88.0), Vector2(124.0, -24.0)]
	if station_id == "rampart":
		return [Vector2(34.0, -54.0), Vector2(86.0, 44.0)]
	return [Vector2(cx - 32.0, cz + 18.0), Vector2(cx + 42.0, cz - 26.0)]


func _load_trade_glb(rel_res: String) -> Node3D:
	if _trade_cache.has(rel_res):
		var c: Node3D = _trade_cache[rel_res]
		return c.duplicate() if c != null else null
	var abs_p := ProjectSettings.globalize_path(rel_res)
	if not FileAccess.file_exists(abs_p) or FileAccess.get_size(abs_p) < 512:
		_trade_cache[rel_res] = null
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(abs_p, st) != OK:
		_trade_cache[rel_res] = null
		return null
	var sc := doc.generate_scene(st) as Node3D
	if sc != null:
		BiFloraAndLandforms.apply_exile_dress_to_node(sc, _mats["basalt"], _mats["slate"])
	_trade_cache[rel_res] = sc
	return sc.duplicate() if sc != null else null


func apply_station(
	biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	_cam: Camera3D,
	hazard_world: Variant = null
) -> Dictionary:
	clear_pass()
	if biome_id != "batteredisle" or world_root == null or sampler == null:
		return {}
	_ensure_assets()
	_active_station = station_id
	_active_sampler = sampler
	_active_hazard_world = hazard_world

	# Hide low-poly exported web flora items/buckets while keeping exported terrain/water so our 5-stage 1K-PBR pass owns the biome!
	for sub_p: String in ["Items", "Buckets"]:
		var sn := world_root.get_node_or_null(sub_p) as Node3D
		if sn != null:
			sn.visible = false

	var is_wnw := (station_id == "rampart")
	var az_station := 275.0 if is_wnw else (135.0 if station_id == "strait" else (152.0 if station_id == "cove" else 40.0))
	var ts_rec := KBatterPhysScript.tsunamiShadowAt({"azFromCenterDeg": az_station})
	var trim_m := float(ts_rec["trimElevM"]) # ~56.7 m on WNW `rampart`, ~15.8..18.0 m on leeward `cove`/`strait`!

	_bind_ground_shader(world_root, station_id, trim_m)
	_collect_sea_water_meshes(world_root)

	var cb: Vector4 = sampler.get("core_box")
	var springs := _spring_anchors_for_station(station_id, cb)
	var seed_b := KRand.hash_ints(0x42415452, [station_id.hash(), 31])

	# 1. 3-Tier Geological Landforms: Radial Feeder-Dike Hogback Fins (incl. submerged drawdown reef ribs!),
	#    Palagonite Sea-Arch, Imbricated Tsunami Boulder Bar (`rampart`), and `17 km` `KFAR` Shroudhills Mainland Tors (`strait`)!
	var lf_count := _build_landforms(station_id, sampler, cb, seed_b)

	# 2. Pneumatic `35.8 Hz` Wave-Compression Blowholes on `rampart` (`0` volcanic heat/lava/fumaroles!)
	var bh_count := 0
	if station_id == "rampart":
		bh_count = _build_rampart_blowholes(sampler)

	# 3. 29-Species x 5-Stage Wind-Sheared (`102 deg` ESE) & Strict Trimline/Lithology/Spring-Gated Flora
	var xforms_by_key: Dictionary = {}
	var force_lith := "sedimentary" if station_id == "strait" else ("ultramafic" if station_id in ["plug", "rampart"] else "")
	var px_station := 474.0 if station_id == "plug" else (438.0 if station_id == "rampart" else 486.0)
	var py_station := 248.0 if station_id == "plug" else (244.0 if station_id == "rampart" else 260.0)

	var step_g := 10.5
	var cell_i := 0
	var gz := cb.y + 16.0
	while gz <= cb.w - 16.0:
		var gx := cb.x + 16.0
		while gx <= cb.z - 16.0:
			cell_i += 1
			var px := gx + (KRand.unit(KRand.hash_ints(seed_b, [cell_i, 101])) - 0.5) * 8.2
			var pz := gz + (KRand.unit(KRand.hash_ints(seed_b, [cell_i, 102])) - 0.5) * 8.2
			var py := float(sampler.call("terrain_h", px, pz))
			var stg := clampi(int(floor(KRand.unit(KRand.hash_ints(seed_b, [cell_i, 103])) * 5.0)), 0, 4)

			# Submarine `soundkelp` (`py <= -0.5 m` ONLY — strictly 0 terrestrial kelp!)
			if station_id != "plug" and py <= -0.55 and py >= -15.5:
				if KRand.unit(KRand.hash_ints(seed_b, [cell_i, 104])) < 0.42:
					var k_sc := 0.85 + 0.35 * KRand.unit(KRand.hash_ints(seed_b, [cell_i, 105]))
					var k_yaw := KRand.unit(KRand.hash_ints(seed_b, [cell_i, 106])) * TAU
					var k_xf := Transform3D(Basis(Vector3.UP, k_yaw).scaled(Vector3.ONE * k_sc), Vector3(px, py, pz))
					var kk := "soundkelp#" + str(stg)
					if not xforms_by_key.has(kk):
						xforms_by_key[kk] = []
					(xforms_by_key[kk] as Array).append(k_xf)
					placed_flora.append({"species": "soundkelp", "stage": stg, "x": px, "y": py, "z": pz, "lithology": "submarine"})
				gx += step_g
				continue

			if station_id != "plug" and py < 0.8:
				gx += step_g
				continue

			var cc_opts := {"px": px_station, "py": py_station, "localX": px, "localZ": pz, "elevM": py, "azDeg": az_station}
			if force_lith != "":
				cc_opts["forceLithology"] = force_lith
			elif station_id == "cove" and px > 185.0:
				cc_opts["forceLithology"] = "sedimentary"
			else:
				cc_opts["forceLithology"] = "ultramafic"
			var cc := KBatterPhysScript.cinderConeAt(cc_opts)
			var lith := str(cc["lithology"]) # "ultramafic" (`Ni=180`) or "sedimentary" (`coal=201`)
			var coal_b := int(cc["coalCollarByte"])
			var ni_b := int(cc["nickelByte"])

			var min_spring_d := 999.0
			for sp_pt: Vector2 in springs:
				min_spring_d = minf(min_spring_d, Vector2(px - sp_pt.x, pz - sp_pt.y).length())

			var slope_here := absf(float(sampler.call("terrain_h", px + 2.0, pz)) - float(sampler.call("terrain_h", px - 2.0, pz))) * 0.25
			var coco_suit := KBatterPhysScript.coconutStrandAt({
				"exposedWNW": is_wnw,
				"hasSea": station_id in ["cove", "strait"],
				"elevASL": py,
				"seaClearM": py,
				"slope": slope_here,
				"dikeRib01": float(cc["dikeRib01"]),
				"azFromCenterDeg": az_station,
			})

			var u_pick := KRand.unit(KRand.hash_ints(seed_b, [cell_i, 107]))
			var sp := ""

			# Priority 1: Palagonite aquitard contact-spring micro-guild (`<= 12.0 m` ONLY!)
			if min_spring_d <= 11.8 and u_pick < 0.62:
				sp = BiFloraAndLandforms.SPRING_ONLY_SPECIES[cell_i % 3]
			# Priority 2: Leeward coconut/tamanu/she-oak/pandan strand (`cove` & `strait` ONLY; `0` on `rampart` & `plug`!)
			elif bool(coco_suit["strandOk"]) and not is_wnw and station_id in ["cove", "strait"] and py >= 2.2 and py <= 26.0 and u_pick < 0.54:
				if py >= trim_m:
					sp = BiFloraAndLandforms.LEEWARD_STRAND_SPECIES[cell_i % 4]
				else:
					sp = "covepandan" # Flexible prop-rooted pandan survives lower leeward bench
			# Priority 3: Below megatsunami trimline (`py < trim_m`: `< +56 m` on WNW `rampart`, `< +18 m` leeward) -> ZERO rigid tall trees!
			elif py < trim_m and station_id != "plug":
				if lith == "sedimentary" and coal_b > 0:
					var sed_low := ["coalseamfern", "tarlichen", "cliffsamphire", "wrackgrass", "saltthrift", "sprayfern"]
					sp = sed_low[cell_i % sed_low.size()]
				else:
					var wnw_low := ["dikesedge", "rampartcushion", "saltthrift", "scorialichen", "cliffsamphire", "sprayfern", "wrackgrass"]
					if ni_b > 0 and u_pick < 0.28:
						sp = "nickelphyllanthus"
					else:
						sp = wnw_low[cell_i % wnw_low.size()]
			# Priority 4: Above megatsunami trimline (`py >= trim_m` or `plug` summit) -> wind-sheared `102 deg` ESE forest & guilds!
			else:
				if station_id == "plug" and u_pick < 0.34:
					sp = "plugohia" if (cell_i % 2 == 0) else "plugcushion"
				elif lith == "ultramafic" and ni_b > 0 and u_pick < 0.62:
					var um_hi := ["nickelmyrtle", "olivinesheoak", "nickelphyllanthus", "batteredlaurel", "ironkneepodocarp", "scoriapine"]
					sp = um_hi[cell_i % um_hi.size()]
				elif lith == "sedimentary":
					var sed_hi := ["batteredlaurel", "ironkneepodocarp", "gullytreefern", "coalseamfern", "tarlichen", "brackencoppice", "exilemulberry", "exiletaro"]
					sp = sed_hi[cell_i % sed_hi.size()]
				else:
					var can_hi := ["batteredlaurel", "ironkneepodocarp", "scoriapine", "gullytreefern", "brackencoppice", "exilemulberry", "exiletaro"]
					sp = can_hi[cell_i % can_hi.size()]

			if sp == "" or KRand.unit(KRand.hash_ints(seed_b, [cell_i, 108])) > 0.64:
				gx += step_g
				continue

			# Align wind-sheared trees along `102 deg` ESE (`yaw = 0` +/- `10 deg` gust jitter because prototype leans along `ESE_SHEAR_DIR`!)
			var ws := KBatterPhysScript.windShearAt({"elevM": py, "azFromCenterDeg": az_station, "gullyShelter01": 0.2})
			var is_sheared_tree := sp in BiFloraAndLandforms.TALL_RIGID_TREES
			var yaw_f := (KRand.unit(KRand.hash_ints(seed_b, [cell_i, 109])) - 0.5) * 0.32 if is_sheared_tree else KRand.unit(KRand.hash_ints(seed_b, [cell_i, 109])) * TAU
			var sc_f := (0.82 + 0.32 * KRand.unit(KRand.hash_ints(seed_b, [cell_i, 110]))) * clampf((1.04 - 0.32 * float(ws["shear01"])), 0.58, 1.15)
			var xf := Transform3D(Basis(Vector3.UP, yaw_f).scaled(Vector3.ONE * sc_f), Vector3(px, py, pz))
			var fk := sp + "#" + str(stg)
			if not xforms_by_key.has(fk):
				xforms_by_key[fk] = []
			(xforms_by_key[fk] as Array).append(xf)
			placed_flora.append({
				"species": sp,
				"stage": stg,
				"x": px,
				"y": py,
				"z": pz,
				"lithology": lith,
				"trimline_m": trim_m,
				"min_spring_d": min_spring_d,
			})
			gx += step_g
		gz += step_g

	var flora_holder := Node3D.new()
	flora_holder.name = "BatteredIsleFloraMultiMeshes"
	_bi_root.add_child(flora_holder)
	var total_flora_n := 0
	for fk_s: String in xforms_by_key.keys():
		var pts := fk_s.split("#")
		if pts.size() != 2 or not _flora_protos.has(pts[0]):
			continue
		var xfs_arr: Array = xforms_by_key[fk_s]
		if xfs_arr.is_empty():
			continue
		var mesh_f: ArrayMesh = (_flora_protos[pts[0]] as Array)[int(pts[1])]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh_f
		mm.instance_count = xfs_arr.size()
		for fi: int in range(xfs_arr.size()):
			mm.set_instance_transform(fi, xfs_arr[fi] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "MM_" + pts[0] + "_s" + pts[1]
		mmi.multimesh = mm
		if not (pts[0] in BiFloraAndLandforms.TALL_RIGID_TREES):
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flora_holder.add_child(mmi)
		total_flora_n += xfs_arr.size()

	# 4. Unpainted Eternian Exile Architecture (`_exile_dress`), Hoist Rig, Gong-Well, Lugger & `"battered_isle"` Trade Cargo
	var arch_res := _build_exile_architecture_and_trade(station_id, sampler, cb, trim_m)

	# 5. Spawn 6 Endemic Fauna (`BiFauna`)
	var fauna_n := int(_fauna.call("spawn_station_fauna", _bi_root, station_id, sampler, _tex_cache, _sea_level_m))

	# 6. Sanitize & Register Live `KHazard`s (fixing dry-bench drown bug & 0-dose blowholes/dikes!)
	var haz_n := _sanitize_and_register_hazards(station_id, sampler)

	set_batter_mode("calm")

	last_stats = {
		"station": station_id,
		"trimline_m": trim_m,
		"landforms_placed": lf_count,
		"blowholes_built": bh_count,
		"total_flora": total_flora_n,
		"fauna_total": fauna_n,
		"buildings_placed": int(arch_res["buildings"]),
		"trade_cargo_placed": int(arch_res["trade"]),
		"hazards_added": haz_n,
		"batter_mode": _batter_mode,
	}
	return last_stats


func _build_landforms(station_id: String, sampler: RefCounted, cb: Vector4, seed_b: int) -> int:
	var holder := Node3D.new()
	holder.name = "BatteredIsleLandforms"
	_bi_root.add_child(holder)
	var count := 0

	# Near & Mid Radial Feeder-Dike Hogback Ribs (extending offshore to `-11 m` so Tsunami Drawdown exposes them,
	# while staying >= 22 m clear of exile buildings!)
	var keepout_pts: Array[Vector2] = [
		Vector2(142.0, 56.0), Vector2(158.0, 68.0), Vector2(126.0, 44.0),
		Vector2(96.0, 86.0), Vector2(118.0, 72.0), Vector2(132.0, 52.0),
		Vector2(-38.0, -44.0), Vector2(92.0, -36.0), Vector2(182.0, 64.0), Vector2(78.0, -28.0),
	]
	var dike_mesh := OrganicLoft.build_bevelled_rock_mesh(Vector3(3.4, 6.2, 16.5), 0.14, _mats["basalt"], 701)
	var dike_xfs: Array[Transform3D] = []
	for di: int in range(36):
		var dx := lerpf(cb.x + 14.0, cb.z - 14.0, KRand.unit(KRand.hash_ints(seed_b, [di, 711])))
		var dz := lerpf(cb.y + 14.0, cb.w - 14.0, KRand.unit(KRand.hash_ints(seed_b, [di, 712])))
		var hits_lot := false
		for kp: Vector2 in keepout_pts:
			if Vector2(dx - kp.x, dz - kp.y).length() < 22.0:
				hits_lot = true
				break
		if hits_lot:
			continue
		var dy := float(sampler.call("terrain_h", dx, dz))
		if station_id != "plug" and dy < -12.5:
			continue
		var dyaw := atan2(dx, -dz) + 0.12 * (KRand.unit(KRand.hash_ints(seed_b, [di, 713])) - 0.5)
		var dsc := Vector3(0.75 + 0.55 * KRand.unit(KRand.hash_ints(seed_b, [di, 714])), 0.6 + 0.85 * KRand.unit(KRand.hash_ints(seed_b, [di, 715])), 0.8 + 0.7 * KRand.unit(KRand.hash_ints(seed_b, [di, 716])))
		dike_xfs.append(Transform3D(Basis(Vector3.UP, dyaw).scaled(dsc), Vector3(dx, dy - 1.2, dz)))

	# Dedicated submerged radial feeder-dike reef ribs (`terrain_h in [-11.5 .. -1.2 m]`) exposed during `-12.0 m` Tsunami Drawdown!
	if station_id in ["rampart", "cove", "strait"]:
		var sub_added := 0
		for si_r: int in range(180):
			if sub_added >= 16:
				break
			var rx := lerpf(cb.x + 8.0, cb.z - 8.0, KRand.unit(KRand.hash_ints(seed_b, [si_r, 771])))
			var rz := lerpf(cb.y + 8.0, cb.w - 8.0, KRand.unit(KRand.hash_ints(seed_b, [si_r, 772])))
			var ry := float(sampler.call("terrain_h", rx, rz))
			var min_y := -11.4 if station_id == "rampart" else -3.2
			if ry >= min_y and ry <= -1.1:
				var ryaw := atan2(rx, -rz)
				# Top of reef rib sits at `-0.85 m` (submerged at `0.0 m` calm sea, towering dry above `-12.0 m` / `-3.4 m` drawdown!)
				var rib_h_sc := clampf((-0.85 - (ry - 1.4)) / 6.2, 0.35, 1.45)
				dike_xfs.append(Transform3D(Basis(Vector3.UP, ryaw).scaled(Vector3(1.15, rib_h_sc, 1.35)), Vector3(rx, ry - 1.4, rz)))
				sub_added += 1

	if not dike_xfs.is_empty():
		var dmm := MultiMesh.new()
		dmm.transform_format = MultiMesh.TRANSFORM_3D
		dmm.mesh = dike_mesh
		dmm.instance_count = dike_xfs.size()
		for i: int in range(dike_xfs.size()):
			dmm.set_instance_transform(i, dike_xfs[i])
		var dmmi := MultiMeshInstance3D.new()
		dmmi.name = "RadialFeederDikeHogbacks"
		dmmi.multimesh = dmm
		holder.add_child(dmmi)
		count += dike_xfs.size()

	# Palagonite Sea-Arch strictly at a true sea-level shoreline (`terrain_h in [-1.6 .. +1.2 m]`) on `cove` & `strait`!
	if station_id in ["cove", "strait"]:
		var found_shore := false
		var ax := 0.0
		var az := 0.0
		for stry: int in range(160):
			var tx := lerpf(cb.x + 28.0, cb.z - 28.0, KRand.unit(KRand.hash_ints(seed_b, [stry, 791])))
			var tz := lerpf(cb.y + 28.0, cb.w - 28.0, KRand.unit(KRand.hash_ints(seed_b, [stry, 792])))
			var th := float(sampler.call("terrain_h", tx, tz))
			if th >= -1.6 and th <= 1.2:
				var near_lot := false
				for kp2: Vector2 in keepout_pts:
					if Vector2(tx - kp2.x, tz - kp2.y).length() < 34.0:
						near_lot = true
						break
				if not near_lot:
					ax = tx; az = tz; found_shore = true
					break
		if found_shore:
			var arch := Node3D.new()
			arch.name = "PalagoniteSeaArch"
			arch.position = Vector3(ax, 0.0, az)
			holder.add_child(arch)
			OrganicLoft.build_continuous_limb(arch, [
				Vector3(-9.5, -3.5, 0.0),
				Vector3(-7.2, 6.2, 0.0),
				Vector3(0.0, 9.8, 0.0),
				Vector3(7.2, 6.2, 0.0),
				Vector3(9.5, -3.5, 0.0),
			], [3.2, 2.5, 2.1, 2.5, 3.2], [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE], _mats["palagonite"], 14, 3)
			count += 1

	# `17 km` `KFAR` Misted Shroudhills Mainland Tors Across the East Strait (`strait` & `cove` east horizon!)
	if station_id in ["strait", "cove"]:
		var tor_mesh := OrganicLoft.build_bevelled_rock_mesh(Vector3(420.0, 260.0, 540.0), 0.18, _mats["shroudhills_far"], 733)
		for ti: int in range(6):
			var tz := -1500.0 + float(ti) * 620.0
			var tx := 1950.0 + 180.0 * sin(float(ti) * 1.4)
			var tor := MeshInstance3D.new()
			tor.name = "KFarShroudhillsMainlandTor_%d" % ti
			tor.mesh = tor_mesh
			tor.position = Vector3(tx, -24.0, tz)
			tor.scale = Vector3(1.0 + 0.25 * float(ti % 3), 0.75 + 0.35 * float((ti + 1) % 3), 1.15)
			tor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			holder.add_child(tor)
			count += 1
	return count


func _build_rampart_blowholes(sampler: RefCounted) -> int:
	var holder := Node3D.new()
	holder.name = "PneumaticBlowholeTubes"
	_bi_root.add_child(holder)
	for bh_def: Dictionary in RAMPART_BLOWHOLES:
		var bx := float(bh_def["x"])
		var bz := float(bh_def["z"])
		var by := float(sampler.call("terrain_h", bx, bz))
		var throat := Node3D.new()
		throat.name = "Blowhole_" + str(bh_def["id"])
		throat.position = Vector3(bx, by, bz)
		holder.add_child(throat)

		# Wave-scoured dark basalt collar around pneumatic sea-cave chimney (`volcanic == false`!)
		var rim := MeshInstance3D.new()
		rim.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(4.8, 1.4, 4.6), 0.16, _mats["basalt"], 751)
		rim.position = Vector3(0.0, -0.55, 0.0)
		throat.add_child(rim)

		var gp := GPUParticles3D.new()
		gp.name = "PneumaticSaltSprayPlume"
		gp.amount = 36
		gp.lifetime = 2.2
		gp.explosiveness = 0.22
		gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var pm := ParticleProcessMaterial.new()
		pm.direction = Vector3(0.18, 1.0, 0.04)
		pm.spread = 14.0
		pm.initial_velocity_min = 10.5
		pm.initial_velocity_max = 18.5
		pm.gravity = Vector3(1.8, -5.2, 0.4)
		pm.scale_min = 1.6
		pm.scale_max = 4.4
		gp.process_material = pm
		var qm := QuadMesh.new()
		qm.size = Vector2(2.4, 2.4)
		qm.material = _mats["spray_puff"]
		gp.draw_pass_1 = qm
		gp.position = Vector3(0.0, 0.5, 0.0)
		throat.add_child(gp)

		_blowholes.append({
			"id": str(bh_def["id"]),
			"pos": Vector3(bx, by, bz),
			"elev": maxf(4.5, minf(26.0, by)),
			"coast": float(bh_def["coast"]),
			"phase_off": float(bh_def["phase_off"]),
			"particles": gp,
			"proc_mat": pm,
			"active": true,
			"boom_hz": 35.8,
		})
	return _blowholes.size()


func _build_exile_architecture_and_trade(station_id: String, sampler: RefCounted, cb: Vector4, trim_m: float) -> Dictionary:
	var holder := Node3D.new()
	holder.name = "EternianExileArchitectureAndTrade"
	_bi_root.add_child(holder)
	var bldg_n := 0
	var trade_n := 0

	var cx := 0.5 * (cb.x + cb.z)
	var cz := 0.5 * (cb.y + cb.w)

	# 1. Hydrated `eternian.glb` Exile Buildings (`_exile_dress`: `0` gold, `0` masks, `0` cyan circuits!)
	#    Sited strictly above tsunami trimline (except wave-washed `et_fish_landing` / `et_kelp_rack` at harbour water's edge)
	var lot_specs: Array[Array] = []
	if station_id == "cove":
		lot_specs = [
			["et_mod_exile_common#0", Vector2(142.0, 56.0), -0.6],
			["et_mod_exile_poor#0", Vector2(158.0, 68.0), -0.8],
			["et_mod_exile_poor#1", Vector2(126.0, 44.0), -0.4],
			["et_kelp_kiln#0", Vector2(96.0, 86.0), 0.5],
		]
	elif station_id == "plug":
		# Pick the two flattest summit/saddle benches on `plug` so stone corrals & lighthouse never overhang steep cliffs!
		var best_lh := Vector2(-38.0, -44.0)
		var best_lh_sp := 999.0
		var best_gf := Vector2(36.0, 18.0)
		var best_gf_sp := 999.0
		for gz_p: float in range(-110.0, 115.0, 22.0):
			for gx_p: float in range(-110.0, 115.0, 22.0):
				var hc := float(sampler.call("terrain_h", gx_p, gz_p))
				var he := float(sampler.call("terrain_h", gx_p + 11.0, gz_p))
				var hw := float(sampler.call("terrain_h", gx_p - 11.0, gz_p))
				var hn := float(sampler.call("terrain_h", gx_p, gz_p - 11.0))
				var hs := float(sampler.call("terrain_h", gx_p, gz_p + 11.0))
				var sp_p := maxf(hc, maxf(maxf(he, hw), maxf(hn, hs))) - minf(hc, minf(minf(he, hw), minf(hn, hs)))
				if gx_p < 0.0 and sp_p < best_lh_sp:
					best_lh_sp = sp_p; best_lh = Vector2(gx_p, gz_p)
				elif gx_p >= 12.0 and sp_p < best_gf_sp:
					best_gf_sp = sp_p; best_gf = Vector2(gx_p, gz_p)
		lot_specs = [
			["et_lighthouse#0", best_lh, 0.4],
			["et_mod_exile_poor#0", best_gf, 1.1],
		]
	elif station_id == "rampart":
		# Strictly above `+56 m` WNW megatsunami trimline!
		lot_specs = [
			["et_mod_exile_poor#2", Vector2(182.0, 64.0), 2.8],
			["et_lighthouse#0", Vector2(196.0, 82.0), 3.0],
		]
	else:
		lot_specs = [
			["et_mod_exile_poor#0", Vector2(78.0, -28.0), -1.2],
			["et_kelp_rack#0", Vector2(66.0, 26.0), -0.9],
		]

	var li_idx := 0
	for ls: Array in lot_specs:
		li_idx += 1
		var pkey := str(ls[0])
		var pt: Vector2 = ls[1]
		var eff_key := pkey if _eternian_protos.has(pkey) else pkey.split("#")[0]
		if _eternian_protos.has(eff_key):
			var inst := KitPbrHydrator.spawn_seated_kit_proto(
				holder, _eternian_protos, eff_key, "ExileLot_%d_%s" % [li_idx, eff_key.replace("#", "_")],
				pt.x, pt.y, float(ls[2]), 1.0, sampler, _mats["basalt"]
			)
			if inst != null:
				if station_id == "rampart" and inst.position.y < trim_m + 1.0:
					inst.position.y = trim_m + 1.5
				var d_res := BiFloraAndLandforms.apply_exile_dress_to_node(inst, _mats["basalt"], _mats["slate"])
				exile_dress_stats["gold_replaced"] = int(exile_dress_stats["gold_replaced"]) + int(d_res["gold_replaced"])
				exile_dress_stats["masks_blanked"] = int(exile_dress_stats["masks_blanked"]) + int(d_res["masks_blanked"])
				bldg_n += 1

	# 2. Custom `BatteredIsle_ChiselledLintelAndDrawdownGongWell` Setpiece
	var gw_pos := Vector2(118.0, 72.0) if station_id == "cove" else (Vector2(168.0, 56.0) if station_id == "rampart" else Vector2(cx + 12.0, cz - 14.0))
	var gw_y := float(sampler.call("terrain_h", gw_pos.x, gw_pos.y))
	var gw := BiFloraAndLandforms.build_chiselled_lintel_and_gong_well(_mats["basalt"], _mats["bronze"], _mats["timber"])
	var gw_node: Node3D = gw["root"]
	gw_node.position = Vector3(gw_pos.x, gw_y, gw_pos.y)
	holder.add_child(gw_node)
	_gong_float_rod = gw["float_rod"]
	bldg_n += 1

	# 3. `battered_port_tsunami_cliff_hoist_rig` on `cove` & `bp_blockade_lugger` moored in `cove` / `strait`
	if station_id == "cove":
		var hx := 132.0; var hz := 52.0
		var hy := float(sampler.call("terrain_h", hx, hz))
		var rig: Node3D = KratorHeroStationRig.make(
			"battered_port_tsunami_cliff_hoist_rig",
			Transform3D(Basis(Vector3.UP, -0.7), Vector3(hx, hy, hz))
		)
		if rig != null and rig.get_child_count() > 0:
			BiFloraAndLandforms.apply_exile_dress_to_node(rig, _mats["basalt"], _mats["slate"])
			holder.add_child(rig)
			bldg_n += 1
		elif rig != null:
			rig.free()

	if station_id in ["cove", "strait"]:
		var lx := 28.0 if station_id == "cove" else -18.0
		var lz := 62.0 if station_id == "cove" else -26.0
		# Search nearby deeper water cell (`terrain_h < -2.2 m`) so lugger floats cleanly even in leeward `-3.4 m` drawdown
		for r_try: float in [0.0, 18.0, 36.0, 56.0]:
			for a_try: int in range(8):
				var tx := lx + cos(float(a_try) * PI * 0.25) * r_try
				var tz := lz + sin(float(a_try) * PI * 0.25) * r_try
				if float(sampler.call("terrain_h", tx, tz)) < -3.8:
					lx = tx; lz = tz
					break
		var lugger := BiFloraAndLandforms.build_blockade_lugger(_mats["timber"], _mats["sail"], _mats["iron"])
		lugger.position = Vector3(lx, 0.0, lz)
		lugger.rotation.y = 0.65
		holder.add_child(lugger)
		_lugger_nodes.append(lugger)

	# 4. `"battered_isle"` Packaged Trade Goods (`kelp_potash`, `mulberry_paper`, `sea_salt`, `garnierite_nickel_pigment`)
	var cargo_list: Array[Array] = [
		["res://data/props/trade/farside_kelp_potash_coral_lime_barrel.glb", Vector2(1.8, 1.4), "kelp_potash"],
		["res://data/props/trade/eternian_mulberry_paper_ream_bale.glb", Vector2(-1.6, 1.5), "exile_mulberry_paper"],
		["res://data/props/trade/matted_salt_bale.glb", Vector2(0.4, 2.1), "spray_pan_salt"],
		["res://data/props/trade/mineral_pigment_tus_pack.glb", Vector2(-2.2, 0.4), "garnierite_nickel_pigment"],
	]
	for cg: Array in cargo_list:
		var cinst := _load_trade_glb(str(cg[0]))
		if cinst != null:
			var off: Vector2 = cg[1]
			var wx := gw_pos.x + off.x
			var wz := gw_pos.y + off.y
			cinst.position = Vector3(wx, float(sampler.call("terrain_h", wx, wz)), wz)
			cinst.set_meta("trade_good", str(cg[2]))
			cinst.set_meta("trade_origin", "battered_isle")
			holder.add_child(cinst)
			trade_n += 1

	return {"buildings": bldg_n, "trade": trade_n}


func _sanitize_and_register_hazards(station_id: String, sampler: RefCounted) -> int:
	if _active_hazard_world == null:
		return 0
	var hz_set: Variant = _active_hazard_world.get("hazards")
	if hz_set == null:
		return 0

	# 1. Remove broken upstream `0`-dose records & `haz:wnw-tsunami-bench` static dry-rock drowning hazard!
	if hz_set.has_method("remove"):
		for bad_id: String in [
			"feat_00000", "feat_00002", "feat_00004", "feat_00005", "feat_00006", "feat_00007", "feat_00008",
			"haz:wnw-tsunami-bench", "haz:bh-north", "haz:bh-mid", "haz:bh-south", "haz:radial-dike-reef",
		]:
			hz_set.call("remove", bad_id)

	if not hz_set.has_method("add"):
		return 0

	var added := 0
	# 2. Radial feeder-dike wave-cut reef crush/bleed hazard with positive dose (`0.28`)
	if station_id in ["cove", "strait", "rampart"]:
		var rx := -94.5 if station_id == "cove" else (40.6 if station_id == "strait" else -168.0)
		var rz := 203.0 if station_id == "cove" else (-82.6 if station_id == "strait" else -92.4)
		var rid := "bi:%s:radial_dike_reef" % station_id
		var rrec := KHazard.record(rid, [rx, -1.5, rz], {
			"kind": "crush",
			"effect": "bleed",
			"danger": 0.65,
			"dose": 0.28,
			"falloff": "smooth",
			"shape": {"type": "cyl", "r": 22.0, "y0": -6.0, "y1": 3.5},
		})
		hz_set.call("add", rrec)
		_hazard_ids.append(rid)
		added += 1

	# 3. Pneumatic blowhole blast hazards on `rampart` (`dose = 0.45`, dynamically removed during `drawdown`!)
	if station_id == "rampart":
		for bh: Dictionary in _blowholes:
			var bid := "bi:rampart:" + str(bh["id"])
			var bp: Vector3 = bh["pos"]
			var brec := KHazard.record(bid, [bp.x, bp.y, bp.z], {
				"kind": "crush",
				"effect": "damage",
				"danger": 0.72,
				"dose": 0.45,
				"falloff": "smooth",
				"cycle": {"period": 11.0, "warn": 1.0, "ramp": 0.5, "on": 2.4, "after": 1.0, "afterK": 0.25},
				"shape": {"type": "cyl", "r": 6.5, "y0": -2.0, "y1": 22.0},
			})
			hz_set.call("add", brec)
			_hazard_ids.append(bid)
			added += 1
	return added


func set_batter_mode(mode: String) -> void:
	## Interactive 3-state Battered Isle wave & megatsunami controller: `"calm"`, `"gale"`, `"drawdown"`.
	var m := mode.strip_edges().to_lower()
	if not (m in ["calm", "gale", "drawdown"]):
		m = "calm"
	_batter_mode = m

	var is_wnw := (_active_station == "rampart")
	var wave_e := 1.0 if m == "calm" else (1.68 if m == "gale" else 0.35)
	var dd_m := 0.0
	if m == "drawdown" and _active_station != "plug":
		dd_m = -12.0 if is_wnw else -3.4
	_sea_level_m = dd_m

	for gm: ShaderMaterial in _ground_mats:
		if gm != null:
			gm.set_shader_parameter("sea_level_m", _sea_level_m)

	for sn: Dictionary in _sea_nodes:
		var raw_nd: Variant = sn.get("node")
		if raw_nd != null and is_instance_valid(raw_nd):
			(raw_nd as Node3D).position.y = float(sn["base_y"]) + dd_m

	for lug: Node3D in _lugger_nodes:
		if lug != null and is_instance_valid(lug):
			var bed_y := float(_active_sampler.call("terrain_h", lug.position.x, lug.position.z)) if _active_sampler != null else -6.0
			lug.position.y = maxf(dd_m, bed_y + 0.85)

	if _gong_float_rod != null and is_instance_valid(_gong_float_rod):
		_gong_float_rod.position.y = -0.85 if m == "drawdown" else 0.0

	# Evaluate `KBatterPhys.blowholeAt` for all 3 pneumatic blowholes!
	# When `drawdownM == -12.0 < -6.0`, `KBatterPhys.blowholeAt` returns `active = false` -> plumes shut off 100%!
	var hz_set: Variant = _active_hazard_world.get("hazards") if _active_hazard_world != null else null
	for bh: Dictionary in _blowholes:
		var state := KBatterPhysScript.blowholeAt({
			"dikeRib01": 0.92,
			"palagonite01": 0.68,
			"elevM": float(bh["elev"]),
			"coastDistM": float(bh["coast"]),
			"waveEnergy": wave_e,
			"swellPhase": fposmod(_clock / 11.0 + float(bh["phase_off"]), 1.0),
			"exposedWNW": true,
			"drawdownM": dd_m,
		})
		var is_act := bool(state["active"])
		bh["active"] = is_act
		bh["boom_hz"] = float(state["boomHz"])
		var gp: GPUParticles3D = bh["particles"]
		var pm: ParticleProcessMaterial = bh["proc_mat"]
		if gp != null and is_instance_valid(gp):
			gp.emitting = is_act
			gp.visible = is_act
			if not is_act:
				gp.restart()
				gp.emitting = false
			elif pm != null:
				var jet_h := float(state["jetHeightM"])
				pm.initial_velocity_min = maxf(8.0, jet_h * 0.48)
				pm.initial_velocity_max = maxf(12.0, jet_h * 0.76)
		if hz_set != null:
			var bid := "bi:rampart:" + str(bh["id"])
			if not is_act and hz_set.has_method("remove"):
				hz_set.call("remove", bid)
			elif is_act and hz_set.has_method("add"):
				var bp: Vector3 = bh["pos"]
				hz_set.call("add", KHazard.record(bid, [bp.x, bp.y, bp.z], {
					"kind": "crush", "effect": "damage", "danger": 0.72, "dose": 0.45 if m == "calm" else 0.70,
					"falloff": "smooth",
					"cycle": {"period": 11.0, "warn": 1.0, "ramp": 0.5, "on": 2.4, "after": 1.0, "afterK": 0.25},
					"shape": {"type": "cyl", "r": 6.5, "y0": -2.0, "y1": 22.0},
				}))
				if not (bid in _hazard_ids):
					_hazard_ids.append(bid)


func get_active_blowhole_count() -> int:
	var n := 0
	for bh: Dictionary in _blowholes:
		if bool(bh.get("active", false)):
			n += 1
	return n


func _process(dt: float) -> void:
	if _active_station == "":
		return
	_clock += dt
	if _fauna != null:
		_fauna.call("step_fauna", _clock)
	for lug: Node3D in _lugger_nodes:
		if lug != null and is_instance_valid(lug) and _batter_mode != "drawdown":
			lug.rotation.z = (0.04 if _batter_mode == "calm" else 0.11) * sin(_clock * 1.15)
