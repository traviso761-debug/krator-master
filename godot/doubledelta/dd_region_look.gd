extends Node3D
## GODOT-NATIVE 1K-PBR REGIONAL LOOK PASS FOR DOUBLE DELTA (`5` STATIONS: `bioherm` [alias `braid`],
## `bitumen` [alias `scour`], `throat`, `bar`, `lip`) (`godot/doubledelta/dd_region_look.gd`).
##
## Orchestrates (`biomes/doubledelta/PLAN.md` & `CROOK-RIA-DECISIONS.md` §2.1):
##   1. `doubledelta_ground.gdshader` dual-lobe stratigraphy: golden `Riwa-Wata` calcareous silt & spicule bioherms vs
##      northern `Mere-Upe` slate-blue glauconite clay scours, black `coal=228` lignite ledges, glossy liquid `bitumen`
##      tar-seeps, `throat` `ria-carbonate-bluff` + golden loess cap, and `lip` west waxy green serpentinite / red laterite!
##   2. Locked cultural & trimline invariants:
##      - Flat, island-less `< +25 m` alluvial bowl (`0` basalt sea-stacks east of `X = 514`)
##      - STRICTLY `0` permanent `class == "building"` structures `< +45 m` (ephemeral bamboo racks, sluices, chimes & skiffs only!)
##      - Crisp `+38.0 m` woody tsunami trimline on `throat` (`0` rigid bluff trees `< +38.0 m`; `>= +76 m` `ria.glb` landmarks!)
##      - Sharp fault contact on `lip` (west ultramafic `pycnandra`/`verdigris`/`>= +25 m` `araucaria` + `+52.5 m` `sk_byssus_court` vs east sponge spit!)
##   3. Interactive 3-mode Ghost-Tsunami controller `set_surge_mode("calm" | "drawdown" | "surge")`:
##      - `"calm"` (`0.0 m`): open sponge oscula + vapour puffs, upright sea-pens/reeds, bore `KHazard` OFF
##      - `"drawdown"` (`-2.2 m`): water pulls back exposing pen-shell byssus bars, silences sponge vapour, drops float-chimes, bore `KHazard` OFF
##      - `"surge"` (`+4.2 m`): compresses `chimneysponge` `~42%`, bends `seapen`/`whippen`/reeds `85 deg` flat, floats `peatmat` rafts & skiffs `+4.2 m`, enables dynamic `drown` bore `KHazard`!

const KRand := preload("res://tests/rand/krand.gd")
const KDDeltaPhys := preload("res://krator/biome/ddelta_phys.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const DdFloraAndBioherms := preload("res://doubledelta/dd_flora_and_bioherms.gd")
const DdFaunaAndWorks := preload("res://doubledelta/dd_fauna_and_works.gd")
const DD_GROUND_SHADER := preload("res://shaders/doubledelta_ground.gdshader")

const STATION_MODES: Dictionary = {
	"bioherm": 0,
	"bitumen": 1,
	"throat": 2,
	"bar": 3,
	"lip": 4,
}

const MIN_WOODY_TRIMLINE_M: float = 38.0
const MIN_SAFE_BUILDING_M: float = 45.0

var _dd_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _ria_protos: Dictionary = {}
var _shorekin_protos: Dictionary = {}
var _flora_protos: Dictionary = {}
var _trade_cache: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mats: Array[ShaderMaterial] = []
var _water_nodes: Array[Dictionary] = [] # [{node, base_y}]
var _sponge_mmi_records: Array[Dictionary] = [] # [{mm, base_xforms}]
var _bend_mmi_records: Array[Dictionary] = [] # [{mm, base_xforms}]
var _raft_root: Node3D = null
var _raft_base_y: float = 0.0
var _oscular_puffs: Array[GPUParticles3D] = []

var _static_hazard_ids: Array[String] = []
var _bore_hazard_id: String = ""
var _active_hazard_world: Variant = null
var _active_station: String = ""
var _active_sampler: RefCounted = null
var _surge_mode: String = "calm"
var _water_offset_m: float = 0.0
var _active_sponge_scale_y: float = 1.0
var _active_seapen_tilt_deg: float = 0.0
var _clock: float = 0.0

var placed_flora: Array[Dictionary] = []
var last_stats: Dictionary = {}


func _ready() -> void:
	name = "DoubleDeltaRegionLookPass"
	set_process(true)


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "doubledelta"


static func resolve_station_alias(station_id: String) -> String:
	return KDDeltaPhys.resolve_station_id(station_id)


static func owns_dedicated_landforms() -> bool:
	return true


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var sid := KDDeltaPhys.resolve_station_id(station_id)
	var specs: Dictionary = {
		"bioherm": [Vector2(-74.0, -34.0), 3.3, Vector2(-46.0, -50.0), 1.3],
		"bitumen": [Vector2(-118.0, -32.0), 6.5, Vector2(-48.0, -76.0), 1.6],
		"throat": [Vector2(34.0, -98.0), 32.0, Vector2(218.0, -46.0), 56.0],
		"bar": [Vector2(-36.0, 44.0), 6.8, Vector2(18.0, -12.0), 1.4],
		"lip": [Vector2(64.0, -88.0), 8.8, Vector2(-56.0, -22.0), 8.5],
	}
	if not specs.has(sid):
		return {}
	var r: Array = specs[sid]
	var ep: Vector2 = r[0]
	var tp: Vector2 = r[2]
	var ey := maxf(float(sampler.call("terrain_h", ep.x, ep.y)), maxf(0.0, float(sampler.call("water_h", ep.x, ep.y)))) + float(r[1])
	var ty := maxf(float(sampler.call("terrain_h", tp.x, tp.y)), maxf(0.0, float(sampler.call("water_h", tp.x, tp.y)))) + float(r[3])
	return {"eye": Vector3(ep.x, ey, ep.y), "target": Vector3(tp.x, ty, tp.y)}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array[Dictionary]:
	if sampler == null:
		return []
	var sid := KDDeltaPhys.resolve_station_id(station_id)
	var rows_by_st: Dictionary = {
		"bioherm": [
			["Tethered Floating Peat-Mat Bamboo-Rice Pond", Vector2(114.0, -64.0), 5.5, Vector2(168.0, -42.0), 1.8],
			["Ephemeral Bamboo Sponge-Drying Racks & Drawdown Chime", Vector2(-84.0, -32.0), 4.5, Vector2(-58.0, -46.0), 2.0],
		],
		"bitumen": [
			["Blue-Clay Ria-Amber Eddy Bar & Portable Sluice", Vector2(-124.0, 34.0), 4.8, Vector2(-90.0, 20.0), 1.4],
			["Glossy Bitumen Tar-Seep Collar & Tar-Striders", Vector2(-78.0, -82.0), 4.5, Vector2(-46.0, -96.0), 1.2],
		],
		"throat": [
			["Safe +78..+86 m Loess-Capped Ria Sound Bluff & Tea Terraces", Vector2(204.0, -82.0), 9.5, Vector2(262.0, -44.0), 8.0],
			["+41.3 m Stone Slipway & Moored Ria Palace Barge", Vector2(72.0, -24.0), 7.5, Vector2(118.0, -48.0), 3.5],
		],
		"bar": [
			["Sea-Byssus Golden Pen-Shell Surf-Bar Crest", Vector2(-18.0, 26.0), 3.8, Vector2(6.0, 12.0), 1.0],
			["Drift-Sown Coconut & Pandan Shell-Chenier Spit", Vector2(116.0, 56.0), 5.5, Vector2(168.0, 92.0), 3.0],
		],
		"lip": [
			["West Ultramafic Serpentinite Scarp & +52.5 m Shore-Kin Court", Vector2(-196.0, -42.0), 8.0, Vector2(-258.0, -74.0), 4.5],
			["East Sedimentary Sponge-Bioherm Spit Across Fault Channel", Vector2(48.0, -14.0), 4.5, Vector2(108.0, -42.0), 2.2],
		],
	}
	var out: Array[Dictionary] = []
	for row: Array in rows_by_st.get(sid, []):
		var ep: Vector2 = row[1]
		var tp: Vector2 = row[3]
		var ey := maxf(float(sampler.call("terrain_h", ep.x, ep.y)), 0.0) + float(row[2])
		var ty := maxf(float(sampler.call("terrain_h", tp.x, tp.y)), 0.0) + float(row[4])
		out.append({"label": "[POI] " + str(row[0]), "name": str(row[0]), "eye": Vector3(ep.x, ey, ep.y), "pos": Vector3(ep.x, ey, ep.y), "target": Vector3(tp.x, ty, tp.y), "walk": false})
	return out


func clear_pass() -> void:
	if _active_hazard_world != null:
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("remove"):
			for hid: String in _static_hazard_ids:
				hz_set.call("remove", hid)
			if not _bore_hazard_id.is_empty():
				hz_set.call("remove", _bore_hazard_id)
	_static_hazard_ids.clear()
	_bore_hazard_id = ""
	for wn: Dictionary in _water_nodes:
		var raw_w: Variant = wn.get("node")
		if raw_w != null and is_instance_valid(raw_w):
			(raw_w as Node3D).position.y = float(wn["base_y"])
	_water_nodes.clear()
	_ground_mats.clear()
	_water_mats.clear()
	_sponge_mmi_records.clear()
	_bend_mmi_records.clear()
	_oscular_puffs.clear()
	_raft_root = null
	placed_flora.clear()
	_surge_mode = "calm"
	_water_offset_m = 0.0
	_active_sponge_scale_y = 1.0
	_active_seapen_tilt_deg = 0.0
	_active_station = ""
	_active_sampler = null
	if _fauna != null:
		_fauna.clear_state()
	if _dd_root != null and is_instance_valid(_dd_root):
		if _dd_root.get_parent() != null:
			_dd_root.get_parent().remove_child(_dd_root)
		_dd_root.free()
	_dd_root = Node3D.new()
	_dd_root.name = "DoubleDeltaActiveRoot"
	add_child(_dd_root)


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


func _ensure_assets() -> void:
	if _assets_ready:
		return
	var repo := KitPbrHydrator.repo_root()
	var btex := repo + "/biomes/"
	var cbtex := repo + "/godot/data/catch-bowl/tex/"
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)

	for spec: Array in [
		["limestone", "rock.limestone.karst", Color(0.78, 0.75, 0.66), 0.84, 0.0, 0.44, false],
		["serpentinite", "rock.serpentinite", Color(0.20, 0.34, 0.27), 0.80, 0.0, 0.46, false],
		["sponge_chimney", "organic.sponge.chimney", Color(0.90, 0.86, 0.80), 0.84, 0.0, 0.88, true],
		["sponge_brain", "organic.coral.brain", Color(0.90, 0.86, 0.80), 0.84, 0.0, 0.90, true],
		["seapen_flesh", "organic.cap.gillcoral", Color(0.92, 0.86, 0.84), 0.80, 0.0, 0.92, true],
		["shell", "shell.ribbed", Color(0.88, 0.85, 0.80), 0.80, 0.0, 0.88, true],
		["byssus_gold", "cloth.silk.golden_cable", Color(0.92, 0.76, 0.26), 0.76, 0.04, 0.95, true],
		["bark", "bark.ironbark", Color(0.84, 0.80, 0.76), 0.87, 0.0, 0.82, true],
		["foliage", "bark.mossy", Color(0.88, 0.92, 0.86), 0.84, 0.0, 0.94, true],
		["bamboo", "wood.bamboo001c", Color(0.76, 0.70, 0.48), 0.82, 0.0, 0.84, true],
		["chitin", "chitin.shroudant.bronze", Color(0.88, 0.84, 0.78), 0.78, 0.04, 0.92, true],
		["fauna_hide", "leather.shagreen.rayskin", Color(0.88, 0.88, 0.86), 0.80, 0.0, 0.90, true],
		["bronze", "rock.basalt.oxidised", Color(0.62, 0.48, 0.26), 0.58, 0.36, 0.65, false],
	]:
		var m := OhSereneFauna.make_pbr(
			repo + "/core/materials/library/" + str(spec[1]), tex_fn,
			spec[2] as Color, float(spec[3]), float(spec[4]), Vector3.ONE * float(spec[5]), true
		)
		m.vertex_color_use_as_albedo = bool(spec[6])
		m.vertex_color_is_srgb = true
		m.emission_enabled = false
		m.clearcoat_enabled = false
		if str(spec[0]) in ["foliage", "seapen_flesh", "shell", "sponge_chimney"]:
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mats[str(spec[0])] = m

	# 1K Alpha-Cutout Botanical Leaf-Card Atlases
	_mats["leaf_broad"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/cloudoak.albedo.webp", 0.28)
	_mats["leaf_maple"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/maple.albedo.webp", 0.28)
	_mats["leaf_podocarp"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/cedar.albedo.webp", 0.26)
	_mats["leaf_palm"] = _make_flora_leaf_mat(cbtex + "leaf_palm.webp", 0.28)
	_mats["leaf_bamboo"] = _make_flora_leaf_mat(btex + "crook/tex/bamboo.albedo.webp", 0.26)
	_mats["leaf_fern"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/swordfern.albedo.webp", 0.28)
	_mats["leaf_horsetail"] = _make_flora_leaf_mat(btex + "crook/tex/horsetail.albedo.webp", 0.24)
	_mats["leaf_strap"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/tankstrap.albedo.webp", 0.28)

	# Non-emissive translucent golden `ria-amber` nodules (`roughness = 0.18`, `emission_enabled = false`!)
	var ria_amb := StandardMaterial3D.new()
	ria_amb.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ria_amb.albedo_color = Color(0.88, 0.54, 0.10, 0.88)
	ria_amb.roughness = 0.18
	ria_amb.metallic = 0.02
	ria_amb.vertex_color_use_as_albedo = true
	ria_amb.emission_enabled = false
	_mats["ria_amber"] = ria_amb

	# Mirror-black glossy liquid `bitumen` tar-seep pool disc (`roughness = 0.08`, zero emission!)
	var tar_liq := StandardMaterial3D.new()
	tar_liq.albedo_color = Color(0.025, 0.026, 0.032)
	tar_liq.roughness = 0.08
	tar_liq.metallic = 0.06
	tar_liq.emission_enabled = false
	_mats["liquid_bitumen"] = tar_liq

	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.03, 0.03, 0.04)
	eye_mat.roughness = 0.03
	eye_mat.emission_enabled = false
	_mats["cornea_eye"] = eye_mat

	var puff := StandardMaterial3D.new()
	puff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	puff.albedo_texture = OrganicLoft.make_soft_radial_puff_texture()
	puff.albedo_color = Color(0.88, 0.91, 0.90, 0.30)
	puff.roughness = 0.92
	puff.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	puff.billboard_keep_scale = true
	puff.emission_enabled = false
	_mats["oscular_puff"] = puff

	_flora_protos = DdFloraAndBioherms.build_all_prototypes(_mats)
	_ria_protos = KitPbrHydrator.load_hydrated_kit("ria", repo, tex_fn, _kit_mat_cache)
	_shorekin_protos = KitPbrHydrator.load_hydrated_kit("shore-kin", repo, tex_fn, _kit_mat_cache)
	_fauna = DdFaunaAndWorks.new()
	_assets_ready = true


func _bind_ground_and_water(world_root: Node3D, station_id: String, sampler: RefCounted) -> Array[Vector2]:
	var repo := KitPbrHydrator.repo_root()
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)
	var slots: Array[Array] = [
		["s0", "ground.damp_beach_sand"],
		["s1", "rock.marl.blue"],
		["s2", "ground.peat.black"],
		["s3", "rock.limestone.karst"],
		["s4", "rock.serpentinite"],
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
		sm.shader = DD_GROUND_SHADER
		sm.set_shader_parameter("station_mode", st_mode)
		sm.set_shader_parameter("water_offset_m", 0.0)
		sm.set_shader_parameter("trimline_m", MIN_WOODY_TRIMLINE_M)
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

	# Dual-Lobe Estuarine Water Colouring:
	#   - `bioherm` / `throat`: golden-ochre `Riwa-Wata` calcareous loess-silt plume
	#   - `bitumen`: slate-blue `Mere-Upe` glauconite scour channels (+ separate glossy mirror-black tar-seep discs!)
	#   - `bar`: emerald surf mixing with ochre silt front
	#   - `lip`: emerald-indigo fault-channel sound
	var w_shallow := Color(0.28, 0.24, 0.13)
	var w_deep := Color(0.11, 0.12, 0.08)
	if station_id == "bitumen":
		w_shallow = Color(0.10, 0.18, 0.24)
		w_deep = Color(0.04, 0.08, 0.13)
	elif station_id == "bar":
		w_shallow = Color(0.16, 0.24, 0.18)
		w_deep = Color(0.04, 0.11, 0.13)
	elif station_id == "lip":
		w_shallow = Color(0.07, 0.22, 0.22)
		w_deep = Color(0.02, 0.09, 0.12)

	var w_mat := OrganicLoft.make_depth_feathered_water_material(w_shallow, w_deep, 0.08, Vector2(-0.07, 0.03))
	_water_mats.append(w_mat)
	for root_scan: Variant in [world_root, far_root]:
		if root_scan == null:
			continue
		var stack: Array[Node] = [root_scan as Node]
		while not stack.is_empty():
			var cur: Node = stack.pop_back()
			if cur is MeshInstance3D and cur.name.to_lower().contains("water"):
				var wmi := cur as MeshInstance3D
				wmi.material_override = w_mat
				_water_nodes.append({"node": wmi, "base_y": wmi.position.y})
			for ch2: Node in cur.get_children():
				stack.append(ch2)

	# On `bitumen`, overlay dedicated mirror-black liquid asphalt discs (`roughness = 0.08`) over the 3 raised-collar tar seeps!
	var seeps: Array[Vector2] = []
	if station_id == "bitumen":
		for ts: Array in [[-46.0, -96.0, 21.4], [134.0, 82.0, 19.4], [-168.0, 152.0, 23.4]]:
			var tx := float(ts[0])
			var tz := float(ts[1])
			var tr_r := float(ts[2])
			seeps.append(Vector2(tx, tz))
			var tw := float(sampler.call("water_h", tx, tz))
			var ty_t := tw if tw > -1e8 else (float(sampler.call("terrain_h", tx, tz)) + 0.45)
			var disc := MeshInstance3D.new()
			disc.name = "LiquidBitumenTarPool_%d" % seeps.size()
			var cyl := CylinderMesh.new()
			cyl.top_radius = tr_r
			cyl.bottom_radius = tr_r
			cyl.height = 0.06
			cyl.radial_segments = 28
			cyl.material = _mats["liquid_bitumen"]
			disc.mesh = cyl
			disc.position = Vector3(tx, ty_t + 0.03, tz)
			_dd_root.add_child(disc)
	return seeps


static func _amber_lag_at(station_id: String, x: float, z: float) -> float:
	if station_id != "bitumen":
		return 0.0
	var best := 0.0
	for ap: Array in [[-92.0, 20.0, 32.0], [118.0, -42.0, 30.0], [-196.0, 82.0, 28.0]]:
		var d := Vector2(x - float(ap[0]), z - float(ap[1])).length()
		var r := float(ap[2])
		if d < r * 1.15:
			best = maxf(best, 1.0 - smoothstep(r * 0.25, r * 1.15, d))
	return best


func _populate_flora_and_bioherms(station_id: String, sampler: RefCounted, seeps: Array[Vector2]) -> Array[Vector3]:
	var fl_root := Node3D.new()
	fl_root.name = "DoubleDeltaHydroElasticFlora"
	_dd_root.add_child(fl_root)

	_raft_root = Node3D.new()
	_raft_root.name = "TetheredFloatingPeatMatRafts"
	_raft_base_y = 0.0
	_dd_root.add_child(_raft_root)

	var site := KDDeltaPhys.site_for(station_id)
	var st_rng := KRand.Stream.new(int(site.get("seed", 0x5D1A01)))
	var xforms_by_key: Dictionary = {}
	var raft_xforms_by_key: Dictionary = {}
	var sponge_positions: Array[Vector3] = []

	var push_inst := func(sp: String, st_i: int, xf: Transform3D, on_raft: bool, amber_lag: float, west_ultra: bool) -> void:
		var dict_tgt := raft_xforms_by_key if on_raft else xforms_by_key
		var k := "%s:%d" % [sp, st_i]
		if not dict_tgt.has(k):
			dict_tgt[k] = []
		(dict_tgt[k] as Array).append(xf)
		placed_flora.append({
			"species": sp,
			"stage": st_i,
			"pos": xf.origin,
			"on_raft": on_raft,
			"amber_lag01": amber_lag,
			"west_ultramafic": west_ultra,
		})

	# A0. Dedicated Hero Foreground Sponge, Sea-Pen, Golden-Byssus & Reed Reef Cluster on `bioherm` (`-70..-40, -56..-34`)
	#     so calm -> drawdown -> surge showcases 42% sponge compression & 85-deg sea-pen bending right in front of the camera!
	if station_id == "bioherm":
		for hsi: int in range(26):
			var hsx := st_rng.range_f(-68.0, -40.0)
			var hsz := st_rng.range_f(-56.0, -34.0)
			if Vector2(hsx + 58.0, hsz + 46.0).length() < 5.5 or Vector2(hsx + 74.0, hsz + 34.0).length() < 4.5:
				continue # Keep ephemeral bamboo drying-rack reserve & camera eye clear
			var hsy := float(sampler.call("terrain_h", hsx, hsz))
			var hsw := float(sampler.call("water_h", hsx, hsz))
			if hsy < -0.65 or (hsw > -1e8 and hsw > hsy + 0.45):
				continue
			var h_sp: String = ["chimneysponge", "chimneysponge", "brainsponge", "glassbasket"][hsi % 4]
			var h_st := 3 + (hsi % 2)
			var h_xf := Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(hsx, hsy - 0.06, hsz))
			push_inst.call(h_sp, h_st, h_xf, false, 0.0, false)
			if h_sp == "chimneysponge":
				sponge_positions.append(Vector3(hsx, hsy, hsz))
		for hpi: int in range(38):
			var hpx := st_rng.range_f(-70.0, -38.0)
			var hpz := st_rng.range_f(-58.0, -32.0)
			if Vector2(hpx + 74.0, hpz + 34.0).length() < 3.8:
				continue
			var hpy := float(sampler.call("terrain_h", hpx, hpz))
			if hpy < -2.0 or hpy > 5.4:
				continue
			var hp_sp: String = ["seapen", "whippen", "penshell", "bellowsreed"][hpi % 4]
			push_inst.call(hp_sp, 3 + (hpi % 2), Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(hpx, hpy - 0.04, hpz)), false, 0.0, false)

	# A. Sponge Bioherms (`chimneysponge`, `brainsponge`, `glassbasket`) & Tar-Seep `tarfelt`!
	for i: int in range(290):
		var sx := st_rng.range_f(-310.0, 310.0)
		var sz := st_rng.range_f(-310.0, 310.0)
		if station_id == "lip":
			var x_ch := -18.0 + 0.12 * sz + 14.0 * sin(sz * 0.014)
			if sx < x_ch + 58.0:
				continue # Sponges live STRICTLY on the east sedimentary Double Delta spit (`ultramafic == 0`)!
		elif station_id == "throat" and sx > 22.0:
			continue
		var sy := float(sampler.call("terrain_h", sx, sz))
		var sw := float(sampler.call("water_h", sx, sz))
		if sy < -0.45 or sy > 8.5 or (sw > -1e8 and sw > sy + 0.45):
			continue
		if station_id == "bitumen":
			var near_tar := false
			for sc_p: Vector2 in seeps:
				var td := sc_p.distance_to(Vector2(sx, sz))
				if td < 22.5:
					near_tar = true
					break
				elif td < 29.0:
					push_inst.call("tarfelt", i % 5, Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(sx, sy - 0.02, sz)), false, 0.0, false)
					near_tar = true
					break
			if near_tar:
				continue
		var sp_s: String = ["chimneysponge", "chimneysponge", "brainsponge", "glassbasket"][i % 4]
		var st_s := clampi(2 + (i % 3), 0, 4) if i >= 5 else i
		var s_xf := Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(sx, sy - 0.06, sz))
		push_inst.call(sp_s, st_s, s_xf, false, 0.0, false)
		if sp_s == "chimneysponge" and st_s >= 3:
			sponge_positions.append(Vector3(sx, sy, sz))

	# Oscular vapour mist emitters on top of 8 hero `chimneysponge` clusters (silenced in `"drawdown"` & `"surge"`!)
	for pi: int in range(mini(8, sponge_positions.size())):
		var gp := GPUParticles3D.new()
		gp.name = "ChimneySpongeOscularVapour_%d" % pi
		gp.amount = 10
		gp.lifetime = 2.4
		var pm := ParticleProcessMaterial.new()
		pm.direction = Vector3(0.15, 1.0, 0.05)
		pm.spread = 18.0
		pm.initial_velocity_min = 0.25
		pm.initial_velocity_max = 0.65
		pm.gravity = Vector3(0.0, 0.14, 0.0)
		pm.scale_min = 0.8
		pm.scale_max = 1.8
		gp.process_material = pm
		var pq := QuadMesh.new()
		pq.size = Vector2(0.85, 0.85)
		pq.material = _mats["oscular_puff"]
		gp.draw_pass_1 = pq
		gp.position = sponge_positions[pi] + Vector3(0.0, 2.25, 0.0)
		fl_root.add_child(gp)
		_oscular_puffs.append(gp)

	# B. 3D Mudflat `seapen`, `whippen`, `snaphydroid`, `penshell` (with golden *Sea-Byssus*) & `visoroyster`!
	for mi: int in range(280):
		var mx := st_rng.range_f(-315.0, 315.0)
		var mz := st_rng.range_f(-315.0, 315.0)
		if station_id == "lip":
			var x_ch2 := -18.0 + 0.12 * mz + 14.0 * sin(mz * 0.014)
			if mx < x_ch2 + 48.0:
				continue
		elif station_id == "throat" and mx > 36.0:
			continue
		var my := float(sampler.call("terrain_h", mx, mz))
		var mw := float(sampler.call("water_h", mx, mz))
		if station_id == "throat" and mx > 16.0 and mx <= 36.0 and my >= -0.8 and my <= 2.4:
			# `0 m` limestone cliff-foot `visoroyster` tidal notch!
			push_inst.call("visoroyster", mi % 5, Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(mx, my - 0.02, mz)), false, 0.0, false)
			continue
		if my < -2.2 or my > 2.6:
			continue
		if station_id == "bitumen" and seeps.any(func(p: Vector2) -> bool: return p.distance_to(Vector2(mx, mz)) < 25.0):
			continue
		var sp_m := "seapen"
		if station_id == "bar" and my > 0.2:
			sp_m = "penshell" if (mi % 3 != 0) else "visoroyster"
		else:
			sp_m = ["seapen", "whippen", "snaphydroid", "penshell", "visoroyster"][mi % 5]
		if mw > my + 1.8:
			continue
		push_inst.call(sp_m, mi % 5, Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(mx, my - 0.04, mz)), false, 0.0, false)

	# C. Tethered Floating `peatmat` Rafts (`bamboorice`, `tetherpad`, `deltalotus`, `redwaterfern` on `bioherm` ponds!)
	if station_id == "bioherm":
		for pond: Array in [[168.0, -42.0, 48.0, 1.35], [-22.0, 118.0, 44.0, 1.18]]:
			var px0 := float(pond[0])
			var pz0 := float(pond[1])
			var pr0 := float(pond[2])
			var plvl := float(pond[3])
			# 3D fibrous peat-mat floating raft disc (`d < pr0 * 0.52`) that uncoils & lifts `+4.2 m` in `"surge"`!
			var raft_mi := MeshInstance3D.new()
			raft_mi.name = "FloatingPeatMatDisc_%d" % int(abs(px0))
			raft_mi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(pr0 * 0.48, 0.55, pr0 * 0.48), 0.12, _mats["bark"], 503, 20, 8)
			raft_mi.position = Vector3(px0, plvl - 0.15, pz0)
			_raft_root.add_child(raft_mi)
			for ri2: int in range(42):
				var ra := st_rng.next() * TAU
				var rr := st_rng.range_f(2.0, pr0 * 0.86)
				var rx := px0 + cos(ra) * rr
				var rz := pz0 + sin(ra) * rr
				var on_central_raft := (rr < pr0 * 0.48)
				var ry := maxf(float(sampler.call("terrain_h", rx, rz)), plvl)
				var sp_r := ("bamboorice" if ri2 % 2 == 0 else "redwaterfern") if on_central_raft else ("tetherpad" if ri2 % 2 == 0 else "deltalotus")
				push_inst.call(sp_r, ri2 % 5, Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(rx, ry, rz)), true, 0.0, false)

	# D. Non-Emissive Golden `riaamber` Lag Nodules (STRICTLY where `amberLag01 > 0.35` on `bitumen` eddy bars!)
	if station_id == "bitumen":
		for ai: int in range(110):
			var ap: Array = [[-92.0, 20.0, 32.0], [118.0, -42.0, 30.0], [-196.0, 82.0, 28.0]][ai % 3]
			var aa := st_rng.next() * TAU
			var ar := st_rng.range_f(1.0, float(ap[2]) * 0.72)
			var ax := float(ap[0]) + cos(aa) * ar
			var az := float(ap[1]) + sin(aa) * ar
			var alag := _amber_lag_at(station_id, ax, az)
			if alag <= 0.35:
				continue
			var ay := float(sampler.call("terrain_h", ax, az))
			push_inst.call("riaamber", ai % 5, Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(ax, ay - 0.02, az)), false, alag, false)

	# E. Flexible Marsh Graminoids, `driftwrack` & Elevated Shell-Chenier Strand Palms (`KDDeltaPhys.coconut_strand_at`!)
	for gi: int in range(360):
		var gx := st_rng.range_f(-320.0, 320.0)
		var gz := st_rng.range_f(-320.0, 320.0)
		if station_id == "lip":
			var x_ch3 := -18.0 + 0.12 * gz + 14.0 * sin(gz * 0.014)
			if gx < x_ch3 + 54.0:
				continue
		elif station_id == "throat" and gx > 24.0:
			continue
		var gy := float(sampler.call("terrain_h", gx, gz))
		var gw := float(sampler.call("water_h", gx, gz))
		if gw > -1e8 or gy < 0.25 or gy > 22.0:
			continue
		if station_id == "bitumen" and seeps.any(func(p: Vector2) -> bool: return p.distance_to(Vector2(gx, gz)) < 25.0):
			continue
		var slp := absf(float(sampler.call("terrain_h", gx + 2.0, gz)) - float(sampler.call("terrain_h", gx - 2.0, gz))) * 0.25
		var strand := KDDeltaPhys.coconut_strand_at({
			"elevM": gy,
			"waterM": -1e9,
			"nearWaterM": 0.6,
			"chenier01": 0.65 if gy >= 2.35 else 0.10,
			"bitumen01": 0.0,
			"mire01": 0.0,
			"slope": slp,
			"psu": 18.0,
		})
		if bool(strand["strandOk"]) and gi % 3 == 0:
			var sp_c: String = ["coconut", "bayoufanpalm", "chenierpandan", "bayouhibiscus", "chenierglory", "bayoutupelo"][gi % 6]
			push_inst.call(sp_c, gi % 5, Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(gx, gy - 0.06, gz)), false, 0.0, false)
		else:
			var sp_g: String = ["bellowsreed", "wildrice", "bayoucattail", "silicarush", "brimreed", "fensedge", "bayoulily", "driftwrack"][gi % 8]
			push_inst.call(sp_g, gi % 5, Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(gx, gy - 0.03, gz)), false, 0.0, false)

	# F. `throat`-ONLY Safe Ria Sound Bluff Forest & Terraced Tea/Citrus (`STRICTLY y >= +38.0 m` Tsunami Trimline!)
	if station_id == "throat":
		for bi: int in range(280):
			var bx := st_rng.range_f(48.0, 340.0)
			var bz := st_rng.range_f(-320.0, 320.0)
			var by := float(sampler.call("terrain_h", bx, bz))
			var bw := float(sampler.call("water_h", bx, bz))
			if by < MIN_WOODY_TRIMLINE_M + 0.5 or bw > -1e8:
				continue # ZERO rigid bluff trees below `+38.0 m`!
			if Vector2(bx - 118.0, bz + 48.0).length() < 34.0 or Vector2(bx - 258.0, bz + 52.0).length() < 26.0 or Vector2(bx - 286.0, bz - 48.0).length() < 24.0:
				continue
			var sp_b := "bluffoak"
			if by >= 68.0 and bi % 2 == 0:
				sp_b = "tea" if (bi % 4 == 0) else "citrus"
			else:
				sp_b = ["bluffoak", "bluffcedar", "bluffcypress", "bluffpine", "bluffbamboo"][bi % 5]
			push_inst.call(sp_b, bi % 5, Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(bx, by - 0.06, bz)), false, 0.0, false)

	# G. `lip`-ONLY West-Bank (`x < x_chan - 56 m`) Arch Ultramafic Metallophytes & `>= +25.0 m` Araucaria (`0` east of fault!)
	if station_id == "lip":
		for ui: int in range(240):
			var uz := st_rng.range_f(-320.0, 320.0)
			var x_ch4 := -18.0 + 0.12 * uz + 14.0 * sin(uz * 0.014)
			var ux := st_rng.range_f(-340.0, x_ch4 - 60.0)
			var uy := float(sampler.call("terrain_h", ux, uz))
			var uw := float(sampler.call("water_h", ux, uz))
			if uy < 1.8 or uw > -1e8 or Vector2(ux + 258.0, uz + 74.0).length() < 26.0:
				continue
			var sp_u := "verdigris"
			if uy >= 25.5 and ui % 3 == 0:
				sp_u = "araucaria"
			else:
				sp_u = ["pycnandra", "verdigris", "gymnostoma", "limeshelf"][ui % 4]
			push_inst.call(sp_u, ui % 5, Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(ux, uy - 0.06, uz)), false, 0.0, true)

	# Commit main MultiMeshes (tracking sponge-compression & 85-deg bore-bend groups!)
	for k_key: String in xforms_by_key.keys():
		var parts := k_key.split(":")
		var sp_nm := parts[0]
		var st_nm := int(parts[1])
		var xfs: Array = xforms_by_key[k_key]
		if xfs.is_empty() or not _flora_protos.has(sp_nm):
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = (_flora_protos[sp_nm] as Array)[st_nm]
		mm.instance_count = xfs.size()
		for idx: int in range(xfs.size()):
			mm.set_instance_transform(idx, xfs[idx] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "MM_%s_S%d" % [sp_nm, st_nm]
		mmi.multimesh = mm
		fl_root.add_child(mmi)
		if sp_nm in DdFloraAndBioherms.SPONGE_COMPRESS_SPECIES:
			_sponge_mmi_records.append({"mm": mm, "base_xforms": xfs.duplicate()})
		elif sp_nm in DdFloraAndBioherms.BORE_BEND_85_SPECIES:
			_bend_mmi_records.append({"mm": mm, "base_xforms": xfs.duplicate()})

	# Commit floating-raft MultiMeshes under `_raft_root`
	for r_key: String in raft_xforms_by_key.keys():
		var rparts := r_key.split(":")
		var rsp := rparts[0]
		var rst := int(rparts[1])
		var rxfs: Array = raft_xforms_by_key[r_key]
		if rxfs.is_empty() or not _flora_protos.has(rsp):
			continue
		var rmm := MultiMesh.new()
		rmm.transform_format = MultiMesh.TRANSFORM_3D
		rmm.mesh = (_flora_protos[rsp] as Array)[rst]
		rmm.instance_count = rxfs.size()
		for ridx: int in range(rxfs.size()):
			rmm.set_instance_transform(ridx, rxfs[ridx] as Transform3D)
		var rmmi := MultiMeshInstance3D.new()
		rmmi.name = "RaftMM_%s_S%d" % [rsp, rst]
		rmmi.multimesh = rmm
		_raft_root.add_child(rmmi)

	return sponge_positions


func _register_static_hazards(station_id: String, sampler: RefCounted, seeps: Array[Vector2], host: Node) -> void:
	_active_hazard_world = host.get("hazard_world") if host != null else null
	if _active_hazard_world == null:
		return
	var hz_set: Variant = _active_hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return

	if station_id == "bitumen":
		# 3 liquid `bitumen` tar-seep `sink` hazards + 2 thixotropic blue-clay quicksand `mire` `sink` hazards!
		for si: int in range(seeps.size()):
			var sp := seeps[si]
			var hid := "dd:bitumen:tarseep:%d" % si
			var sy := float(sampler.call("terrain_h", sp.x, sp.y))
			var sw := float(sampler.call("water_h", sp.x, sp.y))
			var surf_y := maxf(sy, sw if sw > -1e8 else sy)
			hz_set.call("add", KHazard.record(hid, [sp.x, surf_y, sp.y], {
				"kind": "sink",
				"effect": "drown",
				"danger": 0.84,
				"dose": 0.48,
				"falloff": "smooth",
				"move": {"speed": 0.25, "sink": 0.88, "slip": 0.15},
				"tell": {"colour": "#24201c", "sign": "Viscous liquid bitumen asphalt seep trap"},
				"shape": {"type": "cyl", "r": 21.0, "y0": -5.0, "y1": 4.5},
			}))
			_static_hazard_ids.append(hid)
		for mi: int in range(2):
			var mp := Vector2(-182.0, -28.0) if mi == 0 else Vector2(196.0, -128.0)
			var mhid := "dd:bitumen:mire:%d" % mi
			var my := float(sampler.call("terrain_h", mp.x, mp.y))
			var mw := float(sampler.call("water_h", mp.x, mp.y))
			var msurf_y := maxf(my, mw if mw > -1e8 else my)
			hz_set.call("add", KHazard.record(mhid, [mp.x, msurf_y, mp.y], {
				"kind": "sink",
				"effect": "drown",
				"danger": 0.72,
				"dose": 0.36,
				"falloff": "smooth",
				"move": {"speed": 0.35, "sink": 0.78, "slip": 0.45},
				"tell": {"colour": "#4e6478", "sign": "Thixotropic scoured blue-clay glauconite quicksand mire"},
				"shape": {"type": "cyl", "r": 24.0, "y0": -4.5, "y1": 4.5},
			}))
			_static_hazard_ids.append(mhid)


func set_surge_mode(mode_name: String) -> void:
	var m := mode_name.to_lower()
	if m not in ["calm", "drawdown", "surge"]:
		m = "calm"
	_surge_mode = m
	_water_offset_m = -2.2 if m == "drawdown" else (4.2 if m == "surge" else 0.0)

	# 1. Shift water planes & update ground shader `water_offset_m`
	for wn: Dictionary in _water_nodes:
		var raw_w: Variant = wn.get("node")
		if raw_w != null and is_instance_valid(raw_w):
			(raw_w as Node3D).position.y = float(wn["base_y"]) + _water_offset_m
	for gm: ShaderMaterial in _ground_mats:
		if gm != null:
			gm.set_shader_parameter("water_offset_m", _water_offset_m)

	# 2. Hydro-Elastic Sponge Compression (`~42%` vertical compression in `"surge"`, silenced vapour in `"drawdown"`/`"surge"`)!
	var sp_scale := Vector3(1.18, 0.58, 1.18) if m == "surge" else (Vector3(0.94, 0.92, 0.94) if m == "drawdown" else Vector3.ONE)
	var recorded_sp_y := false
	for s_rec: Dictionary in _sponge_mmi_records:
		var mm := s_rec["mm"] as MultiMesh
		var bxfs: Array = s_rec["base_xforms"]
		for i: int in range(bxfs.size()):
			var bxf := bxfs[i] as Transform3D
			var nxf := Transform3D(bxf.basis.scaled(sp_scale), bxf.origin)
			mm.set_instance_transform(i, nxf)
			if not recorded_sp_y:
				_active_sponge_scale_y = nxf.basis.y.length() / maxf(1e-4, bxf.basis.y.length())
				recorded_sp_y = true
	for gp: GPUParticles3D in _oscular_puffs:
		if gp != null and is_instance_valid(gp):
			gp.emitting = (m == "calm")
			gp.visible = (m == "calm")

	# 3. Vogel Hydrodynamic Reconfiguration: bend `seapen`, `whippen` & flexible reeds `85 deg` flat along `+X` bore flow in `"surge"`!
	var bend_basis := Basis(Vector3.BACK, deg_to_rad(-85.0)) if m == "surge" else Basis.IDENTITY
	var recorded_bend := false
	for b_rec: Dictionary in _bend_mmi_records:
		var mm2 := b_rec["mm"] as MultiMesh
		var bxfs2: Array = b_rec["base_xforms"]
		for j: int in range(bxfs2.size()):
			var bxf2 := bxfs2[j] as Transform3D
			var nxf2 := Transform3D(bend_basis * bxf2.basis, bxf2.origin)
			mm2.set_instance_transform(j, nxf2)
			if not recorded_bend:
				var up_v := nxf2.basis.y.normalized()
				_active_seapen_tilt_deg = rad_to_deg(acos(clampf(up_v.dot(Vector3.UP), -1.0, 1.0)))
				recorded_bend = true

	# 4. Helical Tap-Rhizome Uncoiling: float `peatmat` rafts & moored vessels with the bore crest (`+4.2 m` in `"surge"`),
	#    and drop acoustic tsunami-drawdown warning float rods in `"drawdown"`!
	if _raft_root != null and is_instance_valid(_raft_root):
		_raft_root.position.y = _raft_base_y + (4.2 if m == "surge" else (-0.25 if m == "drawdown" else 0.0))
	if _fauna != null:
		for fv: Dictionary in _fauna.floating_vessels:
			var vnd: Variant = fv.get("node")
			if vnd != null and is_instance_valid(vnd):
				(vnd as Node3D).position.y = maxf(-1.2, float(fv["base_y"]) + _water_offset_m)
		for cf: Dictionary in _fauna.chime_floats:
			var cnd: Variant = cf.get("node")
			if cnd != null and is_instance_valid(cnd):
				(cnd as Node3D).position.y = float(cf["base_y"]) + (-1.15 if m == "drawdown" else (0.55 if m == "surge" else 0.0))

	# 5. Dynamic Ghost-Tsunami Bore `drown` `KHazard`: strictly OFF in `"calm"` & `"drawdown"`, ON in `"surge"` (`y < +32 m` only, so safe `+78 m` bluff stays `0.0`!)
	if _active_hazard_world != null:
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null:
			if not _bore_hazard_id.is_empty() and hz_set.has_method("remove"):
				hz_set.call("remove", _bore_hazard_id)
				_bore_hazard_id = ""
			if m == "surge" and hz_set.has_method("add"):
				_bore_hazard_id = "dd:%s:ghost_tsunami_bore" % _active_station
				var cx_b := -75.0 if _active_station == "throat" else (110.0 if _active_station == "lip" else 0.0)
				var r_b := 95.0 if _active_station in ["throat", "lip"] else 340.0
				hz_set.call("add", KHazard.record(_bore_hazard_id, [cx_b, 0.0, 0.0], {
					"kind": "drown",
					"effect": "drown",
					"danger": 0.92,
					"dose": 0.68,
					"falloff": "linear",
					"tell": {"colour": "#bfa25a", "sign": "Farside Shield Ghost-Tsunami silt bore sweeping the <+25 m delta bowl"},
					"shape": {"type": "cyl", "r": r_b, "y0": -8.0, "y1": 28.0},
				}))


func get_surge_mode() -> String:
	return _surge_mode


func get_water_offset_m() -> float:
	return _water_offset_m


func get_sponge_scale_y() -> float:
	return _active_sponge_scale_y


func get_seapen_tilt_deg() -> float:
	return _active_seapen_tilt_deg


func get_raft_lift_m() -> float:
	return (_raft_root.position.y - _raft_base_y) if (_raft_root != null and is_instance_valid(_raft_root)) else 0.0


func get_placed_structures() -> Array[Dictionary]:
	return _fauna.placed_structures if _fauna != null else []


func get_placed_fauna() -> Array[Dictionary]:
	return _fauna.placed_fauna if _fauna != null else []


func get_placed_trade_goods() -> Array[String]:
	return _fauna.placed_trade_goods if _fauna != null else []


func apply_station(world_root: Node3D, station_id_raw: String, sampler: RefCounted, host: Node) -> Dictionary:
	clear_pass()
	_ensure_assets()
	var station_id := KDDeltaPhys.resolve_station_id(station_id_raw)
	_active_station = station_id
	_active_sampler = sampler

	var seeps := _bind_ground_and_water(world_root, station_id, sampler)
	var sponge_positions := _populate_flora_and_bioherms(station_id, sampler, seeps)
	var fw_stats: Dictionary = _fauna.populate_fauna_and_works(
		_dd_root, station_id, sampler, sponge_positions, seeps, _ria_protos, _shorekin_protos, _mats, _trade_cache
	)
	_register_static_hazards(station_id, sampler, seeps, host)
	set_surge_mode("calm")

	var stg_arr := [0, 0, 0, 0, 0]
	for fl_rec: Dictionary in placed_flora:
		var si := clampi(int(fl_rec.get("stage", 0)), 0, 4)
		stg_arr[si] = int(stg_arr[si]) + 1

	last_stats = {
		"biome": "doubledelta",
		"station": station_id,
		"total_flora": placed_flora.size(),
		"flora_instances": placed_flora.size(),
		"stages": stg_arr,
		"fauna_instances": int(fw_stats.get("fauna_count", 0)),
		"structures": int(fw_stats.get("structures", 0)),
		"trade_goods": int(fw_stats.get("trade_goods", 0)),
		"static_hazards": _static_hazard_ids.size(),
	}
	return last_stats


func _process(delta: float) -> void:
	if _active_station.is_empty():
		return
	_clock += delta
	if _fauna != null:
		_fauna.tick_fauna(delta, _clock, _water_offset_m)
	var host := get_parent()
	if host != null:
		var sky_n: Variant = host.get("sky")
		var hr := float(sky_n.get("hour")) if (sky_n != null and sky_n.get("hour") != null) else 15.0
		var sun_alt := sin((hr - 6.0) / 12.0 * PI)
		var nk := clampf((-sun_alt + 0.08) / 0.28, 0.0, 1.0)
		for wm: ShaderMaterial in _water_mats:
			if wm != null:
				wm.set_shader_parameter("night_k", nk)
		var env: Environment = sky_n.get("env") as Environment if (sky_n != null and sky_n.get("env") is Environment) else null
		if env != null:
			env.volumetric_fog_emission_energy = 0.0
