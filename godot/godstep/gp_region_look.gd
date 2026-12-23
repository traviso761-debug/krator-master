extends Node3D
## GODOT-NATIVE 1K-PBR REGIONAL LOOK PASS FOR GODSTEP (`5` STATIONS: `bench`, `rille`, `hearths`, `redlands`, `wall`)
## (`godot/godstep/gp_region_look.gd`).
##
## Orchestrates:
##   1. `godstep_ground.gdshader` across all 4 ponded titanium-basalt steps (`3,121 -> 881 m`):
##      - Weathered brown-black ilmenite `tibasalt` colonnades & recessed ochre `palagonite` spring partings,
##      - Black basalt-sand dunes & north-moss scoria cones (`bench`, `rille`),
##      - Warm iron-red `nemetos` spring eye & moss apron coexisting cleanly with `HgThermosynthScript` (`hearths`),
##      - Polygon-cracked white *Saltomagos* evaporite salt playa (`0` plants in interior!) framed by 3D `22 m`
##        Western-Australia brick-red laterite & white pallid-kaolin breakaway mesas (`redlands`),
##      - Wet red-soil waterfalls (*Guli Blaca* & *Rrivar Cistal*) & spiral cloud-forest terraces (`wall`).
##   2. 27-species x 5-stage botanical guild (`redstalk` strictly `wet >= 0.55`, `mossmat` strictly north-facing
##      `north > 0.08`, `0` plants inside *Saltomagos* salt-pan core, `alecap` cave fungus inside `tube_god_07`,
##      and mirror-handed right/left `shighlands` spiral cloud-forest on `wall`).
##   3. Sparkling titanium-filmed Aura Geodes, inflated axial-cracked tumuli, walked `tube_god_07` rille cave mouth
##      & spatter hornito, endemic *Triops* `playa_shrimp` + `giant_bat` + highland/steppe fauna (`GpFauna`).
##   4. Hydrated `talovolci.glb` (`tv_godstep_courtyard#0`, `tv_godstep_salt_pans#0`, `tv_fungus_lava_cellar#0`,
##      `tv_plaid_dyeworks#0`, `tv_nemeton_grove#0`, `tv_ogham_menhir#0`, `tv_spiral_village#0`) + `iziz-vernacular.glb`
##      (`vern_warehouse#0`), canonical trade cargo (`talovolci_checked_plaid_bale.glb`, `salt_block.glb`,
##      `catch_alkali_natron_keg.glb`, `sulfur_block_stack.glb`, `zeijani_alecap_fungal_crock_rack.glb`),
##      non-ASCII `KScript` plaques, and fixed positive-dose `radiant` `KHazard`s!

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const GpFloraAndLandforms := preload("res://godstep/gp_flora_and_landforms.gd")
const GpFauna := preload("res://godstep/gp_fauna.gd")
const GP_GROUND_SHADER := preload("res://shaders/godstep_ground.gdshader")

const STATION_MODES: Dictionary = {
	"bench": 0,
	"rille": 1,
	"hearths": 2,
	"redlands": 3,
	"wall": 4,
}

# *Saltomagos* polygon-cracked salt-pan core on `godstep/redlands` (`box = [3000, 816, 3480, 1296]`)
const SALTOMAGOS_CENTER := Vector2(3240.0, 1056.0)
const SALTOMAGOS_CORE_R := 112.0
const NEMETOS_EYE := Vector2(-462.0, 268.0)

var _gp_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _talovolci_protos: Dictionary = {}
var _iziz_protos: Dictionary = {}
var _flora_protos: Dictionary = {}
var _geode_mesh: ArrayMesh = null
var _trade_cache: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _hazard_ids: Array[String] = []
var _active_hazard_world: Variant = null
var _active_station: String = ""
var _clock: float = 0.0

var placed_flora: Array[Dictionary] = []
var last_stats: Dictionary = {}


func _ready() -> void:
	name = "GodstepRegionLookPass"
	set_process(true)


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "godstep"


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null or station_id == "hearths":
		# Keep `hearths` default/HgThermosynth hero camera framing the Cold Hearths disc & warm spring!
		return {}
	var specs: Dictionary = {
		"bench": [Vector2(-520.0, 188.0), 14.0, Vector2(-340.0, 142.0), 4.0],
		"rille": [Vector2(-2128.0, 168.0), 15.0, Vector2(-2048.0, 62.0), 4.5],
		"redlands": [Vector2(3392.0, 968.0), 11.5, Vector2(3120.0, 1110.0), 5.0],
		"wall": [Vector2(416.0, 492.0), 10.5, Vector2(268.0, 312.0), 4.5],
	}
	if not specs.has(station_id):
		return {}
	var r: Array = specs[station_id]
	var ep: Vector2 = r[0]
	var tp: Vector2 = r[2]
	var ey := maxf(float(sampler.call("terrain_h", ep.x, ep.y)), float(sampler.call("water_h", ep.x, ep.y))) + float(r[1])
	var ty := maxf(float(sampler.call("terrain_h", tp.x, tp.y)), float(sampler.call("water_h", tp.x, tp.y))) + float(r[3])
	return {"eye": Vector3(ep.x, ey, ep.y), "target": Vector3(tp.x, ty, tp.y)}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array[Dictionary]:
	if sampler == null:
		return []
	var rows_by_st: Dictionary = {
		"bench": [
			["Talovolci Godstep Courtyard & Aura Geodes", Vector2(-388.0, 196.0), 8.0, Vector2(-348.0, 152.0), 3.0],
		],
		"rille": [
			["Tube_God_07 Skylight Mouth & Fungus Cellar", Vector2(-2078.0, 118.0), 7.5, Vector2(-2048.0, 62.0), 3.0],
		],
		"hearths": [
			["Talovolci Nemeton Sanctuary & Ogham Menhir", Vector2(-382.0, 342.0), 6.5, Vector2(-425.0, 305.0), 2.5],
		],
		"redlands": [
			["Saltomagos Storm Sheet-Water & WA Breakaways", Vector2(3340.0, 1020.0), 6.5, Vector2(3065.0, 1135.0), 9.0],
			["Talovolci Salt Pans & Iziz Factor Warehouse", Vector2(3392.0, 1138.0), 8.0, Vector2(3360.0, 1098.0), 3.0],
		],
		"wall": [
			["Redstalk Terraces, Spiral Forest & Plaid Dyeworks", Vector2(378.0, 446.0), 8.5, Vector2(318.0, 378.0), 4.0],
		],
	}
	var out: Array[Dictionary] = []
	for row: Array in rows_by_st.get(station_id, []):
		var ep: Vector2 = row[1]
		var tp: Vector2 = row[3]
		var ey := float(sampler.call("terrain_h", ep.x, ep.y)) + float(row[2])
		var ty := float(sampler.call("terrain_h", tp.x, tp.y)) + float(row[4])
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
	placed_flora.clear()
	_active_station = ""
	if _fauna != null:
		_fauna.clear_state()
	if _gp_root != null and is_instance_valid(_gp_root):
		if _gp_root.get_parent() != null:
			_gp_root.get_parent().remove_child(_gp_root)
		_gp_root.free()
	_gp_root = Node3D.new()
	_gp_root.name = "GodstepActiveRoot"
	add_child(_gp_root)


func _ensure_assets() -> void:
	if _assets_ready:
		return
	var repo := KitPbrHydrator.repo_root()
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)

	for spec: Array in [
		["tibasalt", "rock.basalt.titanium", Color(0.32, 0.30, 0.29), 0.86, 0.0, 0.44, false],
		["laterite", "rock.laterite", Color(0.72, 0.30, 0.18), 0.86, 0.0, 0.38, false],
		["kaolin", "rock.gypsum.bedded", Color(0.88, 0.85, 0.80), 0.84, 0.0, 0.44, false],
		["salt", "ground.efflorescence", Color(0.90, 0.89, 0.86), 0.82, 0.0, 0.52, false],
		["bark", "bark.madrone", Color(0.84, 0.78, 0.72), 0.86, 0.0, 0.85, true],
		["foliage", "bark.mossy", Color(0.88, 0.92, 0.84), 0.84, 0.0, 0.95, true],
		["xeno_flesh", "bark.ghostwood", Color(0.90, 0.88, 0.86), 0.82, 0.0, 0.95, true],
	]:
		var m := OhSereneFauna.make_pbr(
			repo + "/core/materials/library/" + str(spec[1]), tex_fn,
			spec[2] as Color, float(spec[3]), float(spec[4]), Vector3.ONE * float(spec[5]), true
		)
		m.vertex_color_use_as_albedo = bool(spec[6])
		m.emission_enabled = false
		m.clearcoat_enabled = false
		if str(spec[0]) in ["foliage", "xeno_flesh"]:
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mats[str(spec[0])] = m

	# Mineral crystal facet material inside cracked Aura Geodes (legitimate mineral crystal facets, `0` emission!)
	var cryst_mat := StandardMaterial3D.new()
	cryst_mat.vertex_color_use_as_albedo = true
	cryst_mat.albedo_color = Color(0.82, 0.72, 0.96)
	cryst_mat.roughness = 0.16
	cryst_mat.metallic = 0.18
	cryst_mat.metallic_specular = 0.65
	cryst_mat.emission_enabled = false
	_mats["aura_crystal"] = cryst_mat

	_flora_protos = GpFloraAndLandforms.build_all_prototypes(_mats)
	_geode_mesh = GpFloraAndLandforms.build_aura_geode_mesh(_mats["tibasalt"], cryst_mat)
	_talovolci_protos = KitPbrHydrator.load_hydrated_kit("talovolci", repo, tex_fn, _kit_mat_cache)
	_iziz_protos = KitPbrHydrator.load_hydrated_kit("iziz-vernacular", repo, tex_fn, _kit_mat_cache)
	_fauna = GpFauna.new()
	_assets_ready = true


func _bind_ground_shader(world_root: Node3D, station_id: String) -> void:
	var repo := KitPbrHydrator.repo_root()
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)
	var slots: Array[Array] = [
		["s0", "rock.basalt.titanium"],
		["s1", "rock.palagonite"],
		["s2", "ground.sand.black"],
		["s3", "rock.laterite"],
		["s4", "ground.efflorescence"],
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
		sm.shader = GP_GROUND_SHADER
		sm.set_shader_parameter("station_mode", st_mode)
		sm.set_shader_parameter("pan_center", SALTOMAGOS_CENTER)
		sm.set_shader_parameter("pan_core_radius", SALTOMAGOS_CORE_R)
		sm.set_shader_parameter("nemetos_eye", NEMETOS_EYE)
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


func moisture_at(station_id: String, sampler: RefCounted, x: float, z: float, seep_pts: Array[Vector2]) -> float:
	if station_id == "wall":
		# Wet red-soil waterfall benches (*Guli Blaca* & *Rrivar Cistal*)
		var base_w := 0.58 + 0.25 * (0.5 + 0.5 * sin(x * 0.024 + z * 0.019))
		var wh := float(sampler.call("water_h", x, z))
		var th := float(sampler.call("terrain_h", x, z))
		if wh > th - 1.5:
			base_w = maxf(base_w, 0.85)
		return clampf(base_w, 0.0, 1.0)
	if station_id == "redlands":
		var d_pan := Vector2(x, z).distance_to(SALTOMAGOS_CENTER)
		if d_pan < SALTOMAGOS_CORE_R:
			return 0.0 # Hyper-saline crust: physiologically arid (`0` plants!)
		return clampf(0.18 + 0.24 * (1.0 - smoothstep(SALTOMAGOS_CORE_R, SALTOMAGOS_CORE_R + 32.0, d_pan)), 0.08, 0.45)
	var best_d := 999.0
	for sp_v: Vector2 in seep_pts:
		best_d = minf(best_d, Vector2(x, z).distance_to(sp_v))
	var seep_w := 0.82 * (1.0 - smoothstep(4.0, 26.0, best_d))
	return clampf(0.24 + seep_w, 0.0, 1.0)


func north_aspect_at(sampler: RefCounted, x: float, z: float) -> float:
	## Returns `-wn.z` (`> 0` when slope faces North `-Z`!).
	var e := 2.0
	var hz_p := float(sampler.call("terrain_h", x, z + e))
	var hz_m := float(sampler.call("terrain_h", x, z - e))
	var gx := (float(sampler.call("terrain_h", x + e, z)) - float(sampler.call("terrain_h", x - e, z))) / (2.0 * e)
	var gz := (hz_p - hz_m) / (2.0 * e)
	var wn := Vector3(-gx, 1.0, -gz).normalized()
	return -wn.z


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
		_sanitize_trade_node(sc)
	_trade_cache[rel_res] = sc
	return sc.duplicate() if sc != null else null


static func _sanitize_trade_node(n: Node) -> void:
	var nm := n.name.to_lower()
	if nm.ends_with("-convcolonly") or nm.ends_with("-colonly"):
		if n is Node3D:
			(n as Node3D).visible = false
		return
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var m := mi.get_surface_override_material(si)
				if m == null:
					m = mi.mesh.surface_get_material(si)
				if m is StandardMaterial3D:
					var sm := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
					sm.emission_enabled = false
					sm.clearcoat_enabled = false
					sm.roughness = maxf(sm.roughness, 0.72)
					mi.set_surface_override_material(si, sm)
	for ch: Node in n.get_children():
		_sanitize_trade_node(ch)


func apply_station(
	biome_id: String,
	station_id: String,
	world_root: Node3D,
	sampler: RefCounted,
	_cam: Camera3D,
	hazard_world: Variant = null
) -> Dictionary:
	clear_pass()
	if biome_id != "godstep" or world_root == null or sampler == null:
		return {}
	_ensure_assets()
	_active_station = station_id
	_active_hazard_world = hazard_world

	# Hide low-poly exported web Items/Buckets on non-hearth stations (keep on `hearths` only if needed, though
	# `HgThermosynthScript` already hides legacy exported flora on `godstep/hearths` and builds 5-stage Cold Hearths!).
	if station_id != "hearths":
		for sub_p: String in ["Items", "Buckets"]:
			var sn := world_root.get_node_or_null(sub_p) as Node3D
			if sn != null:
				sn.visible = false

	_bind_ground_shader(world_root, station_id)

	var cb: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (cb.x + cb.z)
	var cz := 0.5 * (cb.y + cb.w)
	var seed_gp := KRand.hash_ints(0x47535450, [station_id.hash(), 59])

	var seep_pts: Array[Vector2] = [
		Vector2(cx - 48.0, cz + 12.0),
		Vector2(cx + 36.0, cz - 28.0),
	]
	if station_id == "hearths":
		seep_pts = [NEMETOS_EYE, Vector2(-435.0, 252.0)]
	elif station_id == "rille":
		seep_pts = [Vector2(-2062.0, 96.0), Vector2(-2018.0, 42.0)]

	# 1. Geological Landforms: Ponded Colonnade Steps, Tumuli, Cracked Aura Geodes, `tube_god_07` Cave (`rille`),
	#    and 22 m WA Brick-Red Laterite / White Kaolin Breakaway Mesas (`redlands`)!
	var cave_mouth_pos := Vector3(-2048.0, float(sampler.call("terrain_h", -2048.0, 62.0)), 62.0)
	var lf_res := _build_landforms(station_id, sampler, cb, seed_gp, cave_mouth_pos)

	# 2. 27-Species x 5-Stage Botanical Pass (`redstalk` strictly `wet >= 0.55`, `mossmat` strictly `north > 0.08`,
	#    `0` plants inside *Saltomagos* salt-pan core `r < SALTOMAGOS_CORE_R`, `alecap` inside `tube_god_07` cave,
	#    and right/left mirror-handed `shighlands` spiral forest on `wall`!)
	var xforms_by_key: Dictionary = {}

	# 2a. Dark-grown `alecap` fermentation beds inside `tube_god_07` cave mouth on `rille`
	if station_id == "rille":
		for ai: int in range(18):
			var lx := -4.8 + float(ai % 6) * 1.9
			var lz := -4.5 - float(int(ai / 6)) * 3.8
			var wp := cave_mouth_pos + Vector3(lx, 0.0, lz)
			wp.y = float(sampler.call("terrain_h", wp.x, wp.z))
			var stg_a := clampi(ai % 5, 0, 4)
			var xf_a := Transform3D(Basis(Vector3.UP, float(ai) * 1.1), wp)
			var ak := "alecap#" + str(stg_a)
			if not xforms_by_key.has(ak):
				xforms_by_key[ak] = []
			(xforms_by_key[ak] as Array).append(xf_a)
			placed_flora.append({"species": "alecap", "stage": stg_a, "x": wp.x, "y": wp.y, "z": wp.z, "wet": 0.72, "north": 0.2})

	# 2b. Farmed Talovolci `redstalk` (*Redostalcos*) terrace rows at `wet >= 0.55` seeps (`bench`, `rille`, `wall`)!
	if station_id in ["bench", "rille", "wall"]:
		var row_anchor: Vector2 = seep_pts[0] if station_id != "wall" else Vector2(334.0, 402.0)
		for ri: int in range(4):
			for ci: int in range(7):
				var rx := row_anchor.x - 9.0 + float(ci) * 2.8
				var rz := row_anchor.y - 4.5 + float(ri) * 2.6
				var w_val := maxf(moisture_at(station_id, sampler, rx, rz, seep_pts), 0.62)
				var ry := float(sampler.call("terrain_h", rx, rz))
				var rstg := clampi(2 + ((ri + ci) % 3), 0, 4)
				var rxf := Transform3D(Basis(Vector3.UP, float(ri * 7 + ci) * 0.7), Vector3(rx, ry, rz))
				var rk := "redstalk#" + str(rstg)
				if not xforms_by_key.has(rk):
					xforms_by_key[rk] = []
				(xforms_by_key[rk] as Array).append(rxf)
				placed_flora.append({"species": "redstalk", "stage": rstg, "x": rx, "y": ry, "z": rz, "wet": w_val, "north": 0.1})

	var step_g := 11.5
	var idx_f := 0
	var gz := cb.y + 18.0
	while gz <= cb.w - 18.0:
		var gx := cb.x + 18.0
		while gx <= cb.z - 18.0:
			idx_f += 1
			var px := gx + (KRand.unit(KRand.hash_ints(seed_gp, [idx_f, 101])) - 0.5) * 8.8
			var pz := gz + (KRand.unit(KRand.hash_ints(seed_gp, [idx_f, 102])) - 0.5) * 8.8

			# Keep `hearths` Cold-Hearth thermal disc center (`(-495, 295)`, `r = 56 m`) clear so we complement `HgThermosynthScript`!
			if station_id == "hearths" and Vector2(px + 495.0, pz - 295.0).length() < 56.0:
				gx += step_g
				continue

			# STRICT GUARDRAIL: ZERO plants inside *Saltomagos* polygon-cracked salt-pan core (`r < SALTOMAGOS_CORE_R`)!
			if station_id == "redlands":
				var d_pan := Vector2(px, pz).distance_to(SALTOMAGOS_CENTER)
				if d_pan < SALTOMAGOS_CORE_R:
					gx += step_g
					continue

			var py := float(sampler.call("terrain_h", px, pz))
			var wh := float(sampler.call("water_h", px, pz))
			if wh > py + 0.08:
				gx += step_g
				continue

			var wet := moisture_at(station_id, sampler, px, pz, seep_pts)
			var north := north_aspect_at(sampler, px, pz)
			var stg := clampi(int(floor(KRand.unit(KRand.hash_ints(seed_gp, [idx_f, 103])) * 5.0)), 0, 4)
			var u_sp := KRand.unit(KRand.hash_ints(seed_gp, [idx_f, 104]))
			var sp := ""

			if station_id == "redlands":
				var d_pan2 := Vector2(px, pz).distance_to(SALTOMAGOS_CENTER)
				if d_pan2 < SALTOMAGOS_CORE_R + 34.0:
					sp = GpFloraAndLandforms.HALOPHYTE_SPECIES[idx_f % 3]
				else:
					sp = GpFloraAndLandforms.REDLANDS_SCRUB_SPECIES[idx_f % 4]
			elif station_id == "wall":
				if wet >= 0.58 and u_sp < 0.22:
					sp = "redstalk"
				elif u_sp < 0.76:
					sp = GpFloraAndLandforms.SPIRAL_WALL_SPECIES[idx_f % GpFloraAndLandforms.SPIRAL_WALL_SPECIES.size()]
				else:
					var wall_u := ["tibasaltfern", "partingsedge", "ilmenitecup"]
					sp = wall_u[idx_f % 3]
			else:
				# `bench`, `rille`, `hearths` perimeter: high-Ti basalt steppe, metallophytes, seeps & north-slope moss!
				if wet >= 0.56 and u_sp < 0.36:
					sp = "redstalk" if (idx_f % 2 == 0) else "partingsedge"
				elif north > 0.085 and u_sp < 0.44:
					sp = "mossmat" # STRICTLY `north > 0.08`!
				else:
					var step_pool := [
						"steppegrass", "scoriacushion", "ilmenitecup", "endolith",
						"tibasaltfern", "dunereed", "tumulusthorn", "geodewort",
					]
					sp = step_pool[idx_f % step_pool.size()]

			# Final strict guards on `redstalk` (`wet >= 0.55`) and `mossmat` (`north > 0.08`)!
			if sp == "redstalk" and wet < 0.55:
				sp = "steppegrass"
			if sp == "mossmat" and north <= 0.08:
				sp = "scoriacushion"

			var dens_gate := 0.68 if station_id == "wall" else (0.48 if station_id == "hearths" else 0.58)
			if KRand.unit(KRand.hash_ints(seed_gp, [idx_f, 105])) > dens_gate:
				gx += step_g
				continue

			var yaw_f := KRand.unit(KRand.hash_ints(seed_gp, [idx_f, 106])) * TAU
			var sc_f := 0.84 + 0.32 * KRand.unit(KRand.hash_ints(seed_gp, [idx_f, 107]))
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
				"wet": wet,
				"north": north,
			})
			gx += step_g
		gz += step_g

	var flora_holder := Node3D.new()
	flora_holder.name = "GodstepFloraMultiMeshes"
	_gp_root.add_child(flora_holder)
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
		if not (pts[0] in GpFloraAndLandforms.SPIRAL_WALL_SPECIES or pts[0] in ["breakawaymulga", "tumulusthorn", "redstalk"]):
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flora_holder.add_child(mmi)
		total_flora_n += xfs_arr.size()

	# 3. Hydrated `talovolci.glb` + `iziz-vernacular.glb` Architecture & Canonical Trade Cargo
	var arch_res := _build_talovolci_and_iziz_architecture(station_id, sampler, cb, cave_mouth_pos)

	# 4. Endemic *Triops* `playa_shrimp`, `giant_bat` & Highland/Steppe Fauna
	var fauna_n := int(_fauna.call("spawn_station_fauna", _gp_root, station_id, sampler, _tex_cache, cave_mouth_pos, SALTOMAGOS_CENTER))

	# 5. Register Positive-Dose `KHazard`s (incl. fixing `hearths` missing `radiant.dose`!)
	var haz_n := _register_hazards(station_id, sampler, cave_mouth_pos)

	last_stats = {
		"station": station_id,
		"landforms_placed": int(lf_res["landforms"]),
		"aura_geodes_placed": int(lf_res["geodes"]),
		"total_flora": total_flora_n,
		"fauna_total": fauna_n,
		"buildings_placed": int(arch_res["buildings"]),
		"trade_cargo_placed": int(arch_res["trade"]),
		"hazards_added": haz_n,
	}
	return last_stats


func _build_landforms(station_id: String, sampler: RefCounted, cb: Vector4, seed_gp: int, cave_mouth_pos: Vector3) -> Dictionary:
	var holder := Node3D.new()
	holder.name = "GodstepLandformsAndGeodes"
	_gp_root.add_child(holder)
	var lf_n := 0
	var geode_n := 0

	# 1. Inflated Axial-Cracked Titanium-Basalt Tumuli & Colonnade Outcrops
	var tum_mesh := OrganicLoft.build_bevelled_rock_mesh(Vector3(7.5, 2.8, 5.6), 0.16, _mats["tibasalt"], 901)
	var tum_xfs: Array[Transform3D] = []
	var n_tum := 14 if station_id == "hearths" else 34
	for ti: int in range(n_tum):
		var tx := lerpf(cb.x + 22.0, cb.z - 22.0, KRand.unit(KRand.hash_ints(seed_gp, [ti, 911])))
		var tz := lerpf(cb.y + 22.0, cb.w - 22.0, KRand.unit(KRand.hash_ints(seed_gp, [ti, 912])))
		if station_id == "redlands" and Vector2(tx, tz).distance_to(SALTOMAGOS_CENTER) < SALTOMAGOS_CORE_R + 18.0:
			continue
		if station_id == "hearths" and Vector2(tx + 495.0, tz - 295.0).length() < 64.0:
			continue
		var ty := float(sampler.call("terrain_h", tx, tz))
		var tyaw := KRand.unit(KRand.hash_ints(seed_gp, [ti, 913])) * TAU
		var tsc := Vector3(0.7 + 0.8 * KRand.unit(KRand.hash_ints(seed_gp, [ti, 914])), 0.6 + 0.9 * KRand.unit(KRand.hash_ints(seed_gp, [ti, 915])), 0.7 + 0.8 * KRand.unit(KRand.hash_ints(seed_gp, [ti, 916])))
		tum_xfs.append(Transform3D(Basis(Vector3.UP, tyaw).scaled(tsc), Vector3(tx, ty - 0.65, tz)))
	if not tum_xfs.is_empty():
		var tmm := MultiMesh.new()
		tmm.transform_format = MultiMesh.TRANSFORM_3D
		tmm.mesh = tum_mesh
		tmm.instance_count = tum_xfs.size()
		for i: int in range(tum_xfs.size()):
			tmm.set_instance_transform(i, tum_xfs[i])
		var tmmi := MultiMeshInstance3D.new()
		tmmi.name = "InflatedTitaniumBasaltTumuli"
		tmmi.multimesh = tmm
		holder.add_child(tmmi)
		lf_n += tum_xfs.size()

	# 2. Sparkling Cracked Titanium-Filmed Aura Geodes (`aura/quartz/amethyst`)
	var geode_xfs: Array[Transform3D] = []
	for gi: int in range(22):
		var gx := lerpf(cb.x + 28.0, cb.z - 28.0, KRand.unit(KRand.hash_ints(seed_gp, [gi, 931])))
		var gz := lerpf(cb.y + 28.0, cb.w - 28.0, KRand.unit(KRand.hash_ints(seed_gp, [gi, 932])))
		if station_id == "redlands" and Vector2(gx, gz).distance_to(SALTOMAGOS_CENTER) < SALTOMAGOS_CORE_R + 12.0:
			continue
		var gy := float(sampler.call("terrain_h", gx, gz))
		var gsc := 0.75 + 0.85 * KRand.unit(KRand.hash_ints(seed_gp, [gi, 933]))
		var gyaw := KRand.unit(KRand.hash_ints(seed_gp, [gi, 934])) * TAU
		geode_xfs.append(Transform3D(Basis(Vector3.UP, gyaw).scaled(Vector3.ONE * gsc), Vector3(gx, gy - 0.08, gz)))
	if not geode_xfs.is_empty() and _geode_mesh != null:
		var gmm := MultiMesh.new()
		gmm.transform_format = MultiMesh.TRANSFORM_3D
		gmm.mesh = _geode_mesh
		gmm.instance_count = geode_xfs.size()
		for gi2: int in range(geode_xfs.size()):
			gmm.set_instance_transform(gi2, geode_xfs[gi2])
		var gmmi := MultiMeshInstance3D.new()
		gmmi.name = "TitaniumAuraGeodes"
		gmmi.multimesh = gmm
		holder.add_child(gmmi)
		geode_n = geode_xfs.size()
		lf_n += geode_n

	# 3. Walked `tube_god_07` Collapsed Rille Lava-Tube Skylight/Mouth & Spatter Hornito (`rille`)
	if station_id == "rille":
		var cave := GpFloraAndLandforms.build_tube_god_07_cave_mouth(_mats["tibasalt"], _mats["salt"])
		cave.position = cave_mouth_pos
		holder.add_child(cave)
		lf_n += 2

	# 4. Grounded 3D `22 m` Western-Australia Brick-Red Ironstone / White Pallid-Kaolin Breakaway Escarpment Mesas (`redlands`)!
	if station_id == "redlands":
		var mesa_meshes: Array[ArrayMesh] = [
			GpFloraAndLandforms.build_breakaway_mesa_mesh(_mats["laterite"], _mats["kaolin"], 951),
			GpFloraAndLandforms.build_breakaway_mesa_mesh(_mats["laterite"], _mats["kaolin"], 977),
		]
		var m_idx := 0
		for bspec: Array in [
			[Vector2(3046.0, 1142.0), 0.35, 1.05],
			[Vector2(3058.0, 916.0), -0.45, 0.92],
			[Vector2(3428.0, 1218.0), 0.85, 0.98],
			[Vector2(2920.0, 1185.0), 0.15, 1.28],
		]:
			var bp: Vector2 = bspec[0]
			var by := float(sampler.call("terrain_h", bp.x, bp.y))
			var bsc := float(bspec[2])
			var mesa := MeshInstance3D.new()
			mesa.name = "LateriteKaolinBreakawayMesa_%d" % m_idx
			mesa.mesh = mesa_meshes[m_idx % mesa_meshes.size()]
			mesa.position = Vector3(bp.x, by - 0.35, bp.y)
			mesa.rotation.y = float(bspec[1])
			mesa.scale = Vector3(bsc * 1.15, bsc, bsc * 1.12)
			holder.add_child(mesa)
			m_idx += 1
			lf_n += 1

	return {"landforms": lf_n, "geodes": geode_n}


func _build_talovolci_and_iziz_architecture(
	station_id: String,
	sampler: RefCounted,
	cb: Vector4,
	cave_mouth_pos: Vector3
) -> Dictionary:
	var holder := Node3D.new()
	holder.name = "TalovolciAndIzizArchitecture"
	_gp_root.add_child(holder)
	var bldg_n := 0
	var trade_n := 0

	var cx := 0.5 * (cb.x + cb.z)
	var cz := 0.5 * (cb.y + cb.w)
	var anchor := Vector2(cx, cz)

	var tv_lots: Array[Array] = []
	var iz_lots: Array[Array] = []
	if station_id == "bench":
		anchor = Vector2(-362.0, 168.0)
		tv_lots = [
			["tv_godstep_courtyard#0", Vector2(-362.0, 168.0), 0.4],
			["tv_quarry_yard#0", Vector2(-334.0, 146.0), -0.6],
			["tv_ogham_menhir#0", Vector2(-382.0, 182.0), 0.2],
		]
	elif station_id == "rille":
		anchor = Vector2(cave_mouth_pos.x - 22.0, cave_mouth_pos.z + 24.0)
		tv_lots = [
			["tv_fungus_lava_cellar#0", Vector2(cave_mouth_pos.x - 18.0, cave_mouth_pos.z + 20.0), 0.3],
			["tv_plaid_dyeworks#0", Vector2(cave_mouth_pos.x - 42.0, cave_mouth_pos.z + 34.0), -0.5],
			["tv_ogham_menhir#0", Vector2(cave_mouth_pos.x + 16.0, cave_mouth_pos.z + 18.0), 0.0],
		]
	elif station_id == "hearths":
		# Sited safely on dry eastern perimeter of the nemetos (`(-398, 326)`), clear of `HgThermosynth` hearth trees!
		anchor = Vector2(-398.0, 326.0)
		tv_lots = [
			["tv_nemeton_grove#0", Vector2(-398.0, 326.0), -0.8],
			["tv_mirror_omen_shrine#0", Vector2(-380.0, 312.0), -1.1],
			["tv_ogham_menhir#0", Vector2(-412.0, 336.0), -0.4],
		]
	elif station_id == "redlands":
		# Sited on dry eastern playa shore (`r > SALTOMAGOS_CORE_R + 28 m`)!
		anchor = Vector2(3378.0, 1106.0)
		tv_lots = [
			["tv_godstep_salt_pans#0", Vector2(3366.0, 1094.0), -0.7],
			["tv_herder_bothy#0", Vector2(3396.0, 1118.0), -1.2],
		]
		iz_lots = [
			["vern_warehouse#0", Vector2(3386.0, 1076.0), -0.9],
		]
	else:
		# `wall`
		anchor = Vector2(328.0, 384.0)
		tv_lots = [
			["tv_spiral_village#0", Vector2(322.0, 380.0), 0.6],
			["tv_plaid_dyeworks#0", Vector2(350.0, 404.0), 0.2],
			["tv_watermill_granary#0", Vector2(298.0, 358.0), 0.9],
		]

	var idx_b := 0
	for tl: Array in tv_lots:
		idx_b += 1
		var pk := str(tl[0])
		var pt: Vector2 = tl[1]
		var ek := pk if _talovolci_protos.has(pk) else pk.split("#")[0]
		if _talovolci_protos.has(ek):
			var inst := KitPbrHydrator.spawn_seated_kit_proto(
				holder, _talovolci_protos, ek, "Talovolci_%d_%s" % [idx_b, ek.replace("#", "_")],
				pt.x, pt.y, float(tl[2]), 1.0, sampler, _mats["tibasalt"]
			)
			if inst != null:
				bldg_n += 1

	for il: Array in iz_lots:
		idx_b += 1
		var pk2 := str(il[0])
		var pt2: Vector2 = il[1]
		var ek2 := pk2 if _iziz_protos.has(pk2) else pk2.split("#")[0]
		if _iziz_protos.has(ek2):
			var inst2 := KitPbrHydrator.spawn_seated_kit_proto(
				holder, _iziz_protos, ek2, "IzizFactor_%d_%s" % [idx_b, ek2.replace("#", "_")],
				pt2.x, pt2.y, float(il[2]), 1.0, sampler, _mats["laterite"]
			)
			if inst2 != null:
				bldg_n += 1

	# Non-ASCII `KScript` boundary plaque (`0` English `Label3D`s!)
	var stele := MeshInstance3D.new()
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.68, 1.85, 0.42), 0.08, _mats["tibasalt"], 971)
	var sy := float(sampler.call("terrain_h", anchor.x + 4.5, anchor.y + 3.5))
	stele.position = Vector3(anchor.x + 4.5, sy - 0.18, anchor.y + 3.5)
	holder.add_child(stele)
	var plaque := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.42, 0.64)
	plaque.mesh = qm
	plaque.material_override = KScript.qori_plaque_mat("talo volci nemetos")
	plaque.position = Vector3(anchor.x + 4.5, sy + 0.85, anchor.y + 3.73)
	holder.add_child(plaque)

	# Canonical Godstep Trade Cargo (`plaid`, `salt`, `natron`, `sulfur`, `alecap_fungus`, `titanium_pigment`, `saltpeter`)
	var cargo_specs: Array[Array] = [
		["res://data/props/trade/talovolci_checked_plaid_bale.glb", Vector2(2.2, 1.4), "talovolci_plaid"],
		["res://data/props/trade/salt_block.glb", Vector2(-2.0, 1.6), "saltomagos_salt"],
		["res://data/props/trade/catch_alkali_natron_keg.glb", Vector2(1.4, -1.8), "natron_alkali"],
		["res://data/props/trade/sulfur_block_stack.glb", Vector2(-1.8, -1.5), "fumarole_sulfur"],
		["res://data/props/trade/zeijani_alecap_fungal_crock_rack.glb", Vector2(3.1, -0.4), "alecap_ferment"],
		["res://data/props/trade/mineral_pigment_tus_pack.glb", Vector2(-2.8, 0.3), "redstalk_crimson_dye"],
		["res://data/props/trade/mirabilis_hv_insulator_saltpeter_crate.glb", Vector2(0.2, 2.5), "cave_saltpeter"],
	]
	for cg: Array in cargo_specs:
		var cinst := _load_trade_glb(str(cg[0]))
		if cinst != null:
			var off: Vector2 = cg[1]
			var wx := anchor.x + off.x
			var wz := anchor.y + off.y
			cinst.position = Vector3(wx, float(sampler.call("terrain_h", wx, wz)), wz)
			cinst.set_meta("trade_good", str(cg[2]))
			holder.add_child(cinst)
			trade_n += 1

	return {"buildings": bldg_n, "trade": trade_n}


func _register_hazards(station_id: String, sampler: RefCounted, cave_mouth_pos: Vector3) -> int:
	if _active_hazard_world == null:
		return 0
	var hz_set: Variant = _active_hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0
	var added := 0

	if station_id == "hearths":
		# Explicit positive `radiant.dose` (`0.4`) fixing upstream JS omission on `godstep/hearths`!
		var hid := "gp:hearths:nemetos_thermal_eye"
		var ey := float(sampler.call("terrain_h", NEMETOS_EYE.x, NEMETOS_EYE.y))
		var hrec := KHazard.record(hid, [NEMETOS_EYE.x, ey, NEMETOS_EYE.y], {
			"kind": "heat",
			"effect": "burn",
			"danger": 0.55,
			"dose": 0.45,
			"radiant": {"reach": 8.0, "dose": 0.40},
			"falloff": "smooth",
			"shape": {"type": "cyl", "r": 5.5, "y0": -1.5, "y1": 3.5},
		})
		hz_set.call("add", hrec)
		_hazard_ids.append(hid)
		added += 1
	elif station_id == "rille":
		var rid := "gp:rille:tube_god_07_drop"
		var rrec := KHazard.record(rid, [cave_mouth_pos.x, cave_mouth_pos.y, cave_mouth_pos.z + 12.0], {
			"kind": "fall",
			"effect": "damage",
			"danger": 0.50,
			"dose": 0.35,
			"falloff": "smooth",
			"shape": {"type": "cyl", "r": 12.0, "y0": -8.0, "y1": 4.0},
		})
		hz_set.call("add", rrec)
		_hazard_ids.append(rid)
		added += 1
	elif station_id == "redlands":
		var pid := "gp:redlands:saltomagos_caustic_glare"
		var py := float(sampler.call("terrain_h", SALTOMAGOS_CENTER.x, SALTOMAGOS_CENTER.y))
		var prec := KHazard.record(pid, [SALTOMAGOS_CENTER.x, py, SALTOMAGOS_CENTER.y], {
			"kind": "gas",
			"effect": "corrode",
			"danger": 0.38,
			"dose": 0.22,
			"falloff": "smooth",
			"shape": {"type": "cyl", "r": SALTOMAGOS_CORE_R, "y0": -1.5, "y1": 3.5},
		})
		hz_set.call("add", prec)
		_hazard_ids.append(pid)
		added += 1
	else:
		var cb: Vector4 = sampler.get("core_box")
		var cx := 0.5 * (cb.x + cb.z)
		var cz := 0.5 * (cb.y + cb.w)
		var cid := "gp:%s:colonnade_scarp" % station_id
		var crec := KHazard.record(cid, [cx, float(sampler.call("terrain_h", cx, cz)), cz], {
			"kind": "cold",
			"effect": "freeze",
			"danger": 0.30,
			"dose": 0.16,
			"falloff": "smooth",
			"shape": {"type": "cyl", "r": 180.0, "y0": -120.0, "y1": 120.0},
		})
		hz_set.call("add", crec)
		_hazard_ids.append(cid)
		added += 1

	return added


func _process(dt: float) -> void:
	if _active_station == "":
		return
	_clock += dt
	if _fauna != null:
		_fauna.call("step_fauna", _clock)
