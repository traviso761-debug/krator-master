extends Node3D
## GODOT-NATIVE 1K-PBR REGIONAL LOOK PASS FOR LEUCOXENE (`3` STATIONS: `upper-lee`, `heartland`, `cloud-edge`)
## (`godot/leucoxene/lx_region_look.gd`).
##
## Orchestrates (`biomes/leucoxene/PLAN.md`):
##   1. `leucoxene_ground.gdshader` + station-baked `256x256` RGBA8 `collar_tail_tex` (bare `30-90 cm` `H2O2`
##      peroxide collars, fall-line green partner tails, and saltpeter hollows) + dawn `hoar_k` frost rime.
##   2. 9-species x 5-stage (`seedling`..`veteran`) 1K-PBR botanical & photocatalytic anatase guild:
##      - Strictly horizontal `dish`, `shelf`, and `table` bowls (`up_dot >= 0.998`) + flush `paper` crack-films.
##      - Live `LEUCO.wet(hour)` morning meltwater film (`07:15..11:05`) inside bowls (`0.0` at noon & night!).
##      - Strictly `0` dishes on `< 30 yr` young basalt (`upper-lee` west lobe) and `0` dishes under `cloud-edge`
##        kipuka canopy shade; strictly `0` plants inside any `30-90 cm` `H2O2` peroxide collar; strictly `0`
##        partner tail crossings over downslope dishes!
##   3. Goat-sized 6-limbed `salt_licker` hexapods patrolling dish rims in the morning (`07:00..11:30`) and
##      grazing green partner tails otherwise.
##   4. Gatherers' dry-stone scrape camp, `saltpeter` (`mirabilis_hv_insulator_saltpeter_crate.glb`) &
##      `titanium_white` / `disinfectant` (`mineral_pigment_tus_pack.glb`) trade goods, non-ASCII `KScript`
##      tally plaque (`0` English `Label3D`s), and `cold` / `acid` (peroxide) / `dust` `KHazard`s.
##   5. Strictly `0` biological glow, `0` iridescence, and `volumetric_fog_emission_energy == 0.0` at all hours!

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const LxFloraAndFauna := preload("res://leucoxene/lx_flora_and_fauna.gd")
const RsFaunaSites := preload("res://ring_sea_hyperjungle/rs_fauna_and_sites.gd")
const LX_GROUND_SHADER := preload("res://shaders/leucoxene_ground.gdshader")

const STATION_MODES: Dictionary = {
	"upper-lee": 0,
	"heartland": 1,
	"cloud-edge": 2,
}

var _lx_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _protos: Dictionary = {}
var _wet_film_mesh: ArrayMesh = null
var _wet_film_mat: StandardMaterial3D = null
var _clast_mesh: ArrayMesh = null
var _trade_cache: Dictionary = {}

var _ground_mats: Array[ShaderMaterial] = []
var _wet_film_mmi: MultiMeshInstance3D = null
var _lickers: Array[Dictionary] = []
var _aux_flyers: Array[Dictionary] = []
var _aux_crawlers: Array[Dictionary] = []
var _hazard_ids: Array[String] = []
var _active_hazard_world: Variant = null
var _active_station: String = ""
var _active_sampler: RefCounted = null
var _clock: float = 0.0

# Diagnostic records exposed for negative-paired verification tests
var placed_dishes: Array[Dictionary] = []
var placed_tails: Array[Dictionary] = []
var placed_flora: Array[Dictionary] = []
var last_stats: Dictionary = {}


func _ready() -> void:
	name = "LeucoxeneRegionLookPass"
	set_process(true)


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "leucoxene"


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var specs: Dictionary = {
		"upper-lee": [Vector2(174.0, 12.0), 3.4, Vector2(212.0, 62.0), 0.9],
		"heartland": [Vector2(-12.0, -36.0), 3.6, Vector2(18.0, 26.0), 1.0],
		"cloud-edge": [Vector2(-28.0, -48.0), 5.2, Vector2(16.0, 42.0), 2.2],
	}
	if not specs.has(station_id):
		return {}
	var r: Array = specs[station_id]
	var ep: Vector2 = r[0]
	var tp: Vector2 = r[2]
	var ey := float(sampler.call("terrain_h", ep.x, ep.y)) + float(r[1])
	var ty := float(sampler.call("terrain_h", tp.x, tp.y)) + float(r[3])
	return {"eye": Vector3(ep.x, ey, ep.y), "target": Vector3(tp.x, ty, tp.y)}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array[Dictionary]:
	if sampler == null:
		return []
	var rows_by_st: Dictionary = {
		"upper-lee": [
			["<30 yr Bare Glassy Flow Contact", Vector2(-132.0, -28.0), 5.6, Vector2(-196.0, 36.0), 1.5],
			["4,500-yr Anatase Tables & Saltpeter Hollow", Vector2(204.0, 28.0), 6.0, Vector2(232.0, 108.0), 1.4],
		],
		"heartland": [
			["Collapsed Rille Anatase Shelves", Vector2(-46.0, -58.0), 5.8, Vector2(-44.0, 18.0), 1.2],
			["Gatherers' Saltpeter & Pigment Scrape", Vector2(8.0, 62.0), 5.2, Vector2(26.0, 92.0), 1.4],
		],
		"cloud-edge": [
			["Kipuka Canopy Shade Ecotone (+4,490 m)", Vector2(26.0, 58.0), 6.2, Vector2(-14.0, -36.0), 2.2],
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
	_wet_film_mmi = null
	_lickers.clear()
	_aux_flyers.clear()
	_aux_crawlers.clear()
	placed_dishes.clear()
	placed_tails.clear()
	placed_flora.clear()
	_active_station = ""
	_active_sampler = null
	if _lx_root != null and is_instance_valid(_lx_root):
		if _lx_root.get_parent() != null:
			_lx_root.get_parent().remove_child(_lx_root)
		_lx_root.free()
	_lx_root = Node3D.new()
	_lx_root.name = "LeucoxeneActiveRoot"
	add_child(_lx_root)


func _ensure_assets() -> void:
	if _assets_ready:
		return
	var repo := KitPbrHydrator.repo_root()
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)
	RsFaunaSites._ensure_vloader_only()
	RsFaunaSites.ensure_shared_fauna_pbr_mats(repo + "/core/materials/library/", tex_fn)

	# 1. All 1K-PBR Materials (strictly `emission_enabled = false`, `clearcoat_enabled = false`, `roughness >= 0.80`!)
	var m_anatase := OhSereneFauna.make_pbr(
		repo + "/core/materials/library/rock.marble.white", tex_fn,
		Color(0.92, 0.94, 0.98), 0.86, 0.0, Vector3(0.85, 0.85, 0.85), true
	)
	m_anatase.vertex_color_use_as_albedo = true
	m_anatase.emission_enabled = false
	m_anatase.clearcoat_enabled = false
	m_anatase.metallic_specular = 0.14
	_mats["anatase"] = m_anatase

	var m_flesh := OhSereneFauna.make_pbr(
		repo + "/core/materials/library/bark.ghostwood", tex_fn,
		Color(0.76, 0.72, 0.68), 0.88, 0.0, Vector3(0.95, 0.95, 0.95), true
	)
	m_flesh.vertex_color_use_as_albedo = true
	m_flesh.emission_enabled = false
	m_flesh.clearcoat_enabled = false
	_mats["flesh"] = m_flesh

	var m_cushion := OhSereneFauna.make_pbr(
		repo + "/core/materials/library/ground.biocrust.fog", tex_fn,
		Color(0.84, 0.92, 0.86), 0.88, 0.0, Vector3(1.1, 1.1, 1.1), true
	)
	m_cushion.vertex_color_use_as_albedo = true
	m_cushion.emission_enabled = false
	m_cushion.clearcoat_enabled = false
	_mats["cushion"] = m_cushion

	var m_tussock := OhSereneFauna.make_pbr(
		repo + "/core/materials/library/bark.mossy", tex_fn,
		Color(0.86, 0.90, 0.78), 0.88, 0.0, Vector3(1.1, 1.1, 1.1), true
	)
	m_tussock.vertex_color_use_as_albedo = true
	m_tussock.cull_mode = BaseMaterial3D.CULL_DISABLED
	m_tussock.emission_enabled = false
	m_tussock.clearcoat_enabled = false
	_mats["tussock"] = m_tussock

	var m_wood := OhSereneFauna.make_pbr(
		repo + "/core/materials/library/bark.char", tex_fn,
		Color(0.82, 0.78, 0.74), 0.88, 0.0, Vector3(0.9, 0.9, 0.9), true
	)
	m_wood.vertex_color_use_as_albedo = true
	m_wood.emission_enabled = false
	m_wood.clearcoat_enabled = false
	_mats["wood"] = m_wood

	var m_fol := OhSereneFauna.make_pbr(
		repo + "/core/materials/library/bark.mossy", tex_fn,
		Color(0.88, 0.90, 0.86), 0.85, 0.0, Vector3(1.0, 1.0, 1.0), true
	)
	m_fol.vertex_color_use_as_albedo = true
	m_fol.emission_enabled = false
	m_fol.clearcoat_enabled = false
	_mats["foliage"] = m_fol

	var m_basalt := OhSereneFauna.make_pbr(
		repo + "/core/materials/library/rock.basalt.titanium", tex_fn,
		Color(0.32, 0.33, 0.36), 0.86, 0.0, Vector3(0.45, 0.45, 0.45), true
	)
	m_basalt.emission_enabled = false
	m_basalt.clearcoat_enabled = false
	_mats["basalt"] = m_basalt

	var m_hide := OhSereneFauna.make_pbr(
		repo + "/core/materials/library/rock.basalt.vesicular", tex_fn,
		Color(0.86, 0.85, 0.84), 0.85, 0.0, Vector3(1.2, 1.2, 1.2), true
	)
	m_hide.vertex_color_use_as_albedo = true
	m_hide.emission_enabled = false
	m_hide.clearcoat_enabled = false
	_mats["licker_hide"] = m_hide

	var m_horn := OhSereneFauna.make_pbr(
		repo + "/core/materials/library/rock.basalt.polygonal", tex_fn,
		Color(0.68, 0.66, 0.64), 0.80, 0.0, Vector3(1.0, 1.0, 1.0), true
	)
	m_horn.vertex_color_use_as_albedo = true
	m_horn.emission_enabled = false
	m_horn.clearcoat_enabled = false
	_mats["licker_horn"] = m_horn

	var m_eye := StandardMaterial3D.new()
	m_eye.albedo_color = Color(0.03, 0.035, 0.045)
	m_eye.roughness = 0.03
	m_eye.metallic = 0.05
	m_eye.emission_enabled = false
	_mats["licker_eye"] = m_eye

	# Morning meltwater film material inside level bowls (only low-roughness water film, active during `LEUCO.wet`)
	_wet_film_mat = StandardMaterial3D.new()
	_wet_film_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_wet_film_mat.albedo_color = Color(0.56, 0.72, 0.86, 0.0)
	_wet_film_mat.roughness = 0.06
	_wet_film_mat.metallic = 0.06
	_wet_film_mat.metallic_specular = 0.48
	_wet_film_mat.emission_enabled = false
	_wet_film_mesh = LxFloraAndFauna.build_wet_film_disc_mesh(_wet_film_mat)

	_protos = LxFloraAndFauna.build_all_prototypes(_mats)
	_clast_mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(2.4, 1.35, 1.85), 0.16, m_basalt, 409)
	_assets_ready = true


func _bind_ground_shader(world_root: Node3D, station_id: String, sampler: RefCounted, collar_tex: ImageTexture) -> void:
	var repo := KitPbrHydrator.repo_root()
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)
	RsFaunaSites._ensure_vloader_only()
	RsFaunaSites.ensure_shared_fauna_pbr_mats(repo + "/core/materials/library/", tex_fn)
	var slots: Array[Array] = [
		["s0", "rock.basalt.titanium"],
		["s1", "rock.basalt.vesicular"],
		["s2", "ground.scoria"],
		["s3", "ground.biocrust.fog"],
		["s4", "ground.efflorescence"],
	]
	var st_mode := int(STATION_MODES.get(station_id, 0))
	var cb: Vector4 = sampler.get("core_box")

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
		sm.shader = LX_GROUND_SHADER
		sm.set_shader_parameter("station_mode", st_mode)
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
			if ta == null:
				ta = tex_fn.call(ldir + "/albedo.webp") as Texture2D
			var tn: Texture2D = tex_fn.call(ldir + "/normal.jpg") as Texture2D
			if tn == null:
				tn = tex_fn.call(ldir + "/normal.png") as Texture2D
			var tr: Texture2D = tex_fn.call(ldir + "/roughness.png") as Texture2D
			if tr == null:
				tr = tex_fn.call(ldir + "/roughness.jpg") as Texture2D
			if ta != null:
				sm.set_shader_parameter(spref + "_alb", ta)
			if tn != null:
				sm.set_shader_parameter(spref + "_nrm", tn)
			if tr != null:
				sm.set_shader_parameter(spref + "_rgh", tr)
		if collar_tex != null:
			sm.set_shader_parameter("has_collar_tail_tex", true)
			sm.set_shader_parameter("collar_tail_tex", collar_tex)
			sm.set_shader_parameter("collar_tail_box", Vector4(cb.x, cb.y, cb.z - cb.x, cb.w - cb.y))
		mi.material_override = sm
		_ground_mats.append(sm)


func _terrain_fall_dir(sampler: RefCounted, x: float, z: float) -> Vector2:
	var e := 1.6
	var hx1 := float(sampler.call("terrain_h", x + e, z))
	var hx0 := float(sampler.call("terrain_h", x - e, z))
	var hz1 := float(sampler.call("terrain_h", x, z + e))
	var hz0 := float(sampler.call("terrain_h", x, z - e))
	var gx := (hx1 - hx0) / (2.0 * e)
	var gz := (hz1 - hz0) / (2.0 * e)
	var v := Vector2(-gx, -gz)
	return v.normalized() if v.length_squared() > 1e-6 else Vector2(0.0, 1.0)


func _terrain_slope(sampler: RefCounted, x: float, z: float) -> float:
	var e := 1.6
	var gx := (float(sampler.call("terrain_h", x + e, z)) - float(sampler.call("terrain_h", x - e, z))) / (2.0 * e)
	var gz := (float(sampler.call("terrain_h", x, z + e)) - float(sampler.call("terrain_h", x, z - e))) / (2.0 * e)
	return sqrt(gx * gx + gz * gz)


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


func _sanitize_trade_node(n: Node) -> void:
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
					if sm.albedo_texture == null and sm.albedo_color.r > 0.90 and sm.albedo_color.g > 0.90 and sm.albedo_color.b > 0.90:
						sm.albedo_color = Color(0.76, 0.72, 0.64)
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
	if biome_id != "leucoxene" or world_root == null or sampler == null:
		return {}
	_ensure_assets()
	_active_station = station_id
	_active_sampler = sampler
	_active_hazard_world = hazard_world

	var cb: Vector4 = sampler.get("core_box")
	var ti_grade := 1.0 if station_id == "heartland" else (0.64 if station_id == "upper-lee" else 0.70)
	var seed_base := KRand.hash_ints(0x4C455543, [int(STATION_MODES.get(station_id, 0)), 17])

	# 1. On `cloud-edge`, place lower-altitude kipuka trees (`kipuka_ash_pine`, `lehua_scrub`, `glassfern`) FIRST
	#    below `+4,498 m` and record canopy shade circles (`canopy_shades`) so dishes strictly lose under canopy shade!
	var xforms_by_key: Dictionary = {}
	var canopy_shades: Array[Vector3] = [] # (x, z, shade_r)
	if station_id == "cloud-edge":
		var idx_k := 0
		var gz_k := cb.y + 18.0
		while gz_k <= cb.w - 18.0:
			var gx_k := cb.x + 18.0
			while gx_k <= cb.z - 18.0:
				idx_k += 1
				var h_j := KRand.hash_ints(seed_base, [idx_k, 101])
				var px_k := gx_k + (KRand.unit(h_j) - 0.5) * 13.0
				var pz_k := gz_k + (KRand.unit(KRand.hash_ints(seed_base, [idx_k, 102])) - 0.5) * 13.0
				var py_k := float(sampler.call("terrain_h", px_k, pz_k))
				if py_k < 4498.5:
					var u_sp := KRand.unit(KRand.hash_ints(seed_base, [idx_k, 103]))
					var stg_k := clampi(int(floor(KRand.unit(KRand.hash_ints(seed_base, [idx_k, 104])) * 5.0)), 0, 4)
					var sp_k := "kipuka_ash_pine" if u_sp < 0.36 else ("lehua_scrub" if u_sp < 0.70 else "glassfern")
					var yaw_k := KRand.unit(KRand.hash_ints(seed_base, [idx_k, 105])) * TAU
					var sc_k := 0.86 + 0.32 * KRand.unit(KRand.hash_ints(seed_base, [idx_k, 106]))
					var xf_k := Transform3D(Basis(Vector3.UP, yaw_k).scaled(Vector3.ONE * sc_k), Vector3(px_k, py_k, pz_k))
					var kk := sp_k + "#" + str(stg_k)
					if not xforms_by_key.has(kk):
						xforms_by_key[kk] = []
					(xforms_by_key[kk] as Array).append(xf_k)
					placed_flora.append({"species": sp_k, "stage": stg_k, "x": px_k, "y": py_k, "z": pz_k})
					if sp_k == "kipuka_ash_pine" and stg_k >= 1:
						canopy_shades.append(Vector3(px_k, pz_k, 3.8 + 1.4 * float(stg_k)))
					elif sp_k == "lehua_scrub" and stg_k >= 2:
						canopy_shades.append(Vector3(px_k, pz_k, 2.6 + 0.7 * float(stg_k)))
				gx_k += 15.5
			gz_k += 15.5

	# 2. Place Anatase Guild (`paper`, `dish`, `shelf`, `table`) with strict `KSPACE` spacing, flow-age gating,
	#    shade exclusion, scrape-camp clearance, and zenith levelling (`up_dot >= 0.998`)!
	var camp_pos := Vector2(18.0, 82.0) if station_id == "heartland" else Vector2(216.0, 96.0)
	var wet_film_xforms: Array[Transform3D] = []
	var cell_step := 10.5 if station_id == "heartland" else 11.5
	var dish_idx := 0
	var gz := cb.y + 20.0
	while gz <= cb.w - 20.0:
		var gx := cb.x + 20.0
		while gx <= cb.z - 20.0:
			dish_idx += 1
			var px := gx + (KRand.unit(KRand.hash_ints(seed_base, [dish_idx, 201])) - 0.5) * (cell_step * 0.76)
			var pz := gz + (KRand.unit(KRand.hash_ints(seed_base, [dish_idx, 202])) - 0.5) * (cell_step * 0.76)
			if absf(px - camp_pos.x) < 15.0 and absf(pz - camp_pos.y) < 15.0 and station_id in ["heartland", "upper-lee"]:
				if Vector2(px, pz).distance_to(camp_pos) < 14.5:
					gx += cell_step
					continue
			var py := float(sampler.call("terrain_h", px, pz))
			var slope := _terrain_slope(sampler, px, pz)
			var flow_age := 3200.0
			if station_id == "upper-lee":
				flow_age = LxFloraAndFauna.flow_age_at_upper_lee(px, pz)
			elif station_id == "cloud-edge":
				flow_age = 1400.0

			# Rule A: `< 30 yr` fresh black flow holds NOTHING (`0` dishes, `0` paper)!
			if flow_age < 30.0:
				gx += cell_step
				continue

			# Rule B: Lower limit & canopy shade exclusion on `cloud-edge`!
			if station_id == "cloud-edge":
				if py < 4484.0:
					gx += cell_step
					continue
				var shaded := false
				for cs: Vector3 in canopy_shades:
					if Vector2(px - cs.x, pz - cs.y).length_squared() < cs.z * cs.z:
						shaded = true
						break
				if shaded:
					gx += cell_step
					continue

			# Rule C: Saltpeter scrape hollow cores stay clear of dishes (`z > 80` scrape pan centres)
			if station_id == "heartland" and (
				Vector2(px - 24.0, pz - 88.0).length() < 16.0
				or Vector2(px - 96.0, pz - 118.0).length() < 14.0
			):
				gx += cell_step
				continue

			# Density & species selection monotonically driven by `flow_age` and `slope`!
			var dens_prob := 0.28
			if flow_age < 120.0:
				dens_prob = 0.34 # `paper` crack-films only!
			elif flow_age < 400.0:
				dens_prob = 0.42
			elif flow_age < 1500.0:
				dens_prob = 0.64
			else:
				dens_prob = 0.80

			if KRand.unit(KRand.hash_ints(seed_base, [dish_idx, 203])) > dens_prob:
				gx += cell_step
				continue

			var u_kind := KRand.unit(KRand.hash_ints(seed_base, [dish_idx, 204]))
			var sp := "dish"
			var stg := clampi(int(floor(KRand.unit(KRand.hash_ints(seed_base, [dish_idx, 205])) * 5.0)), 0, 4)
			if flow_age < 120.0:
				sp = "paper"
			elif slope > 0.36:
				sp = "shelf"
			elif flow_age >= 1500.0 and u_kind < 0.34:
				sp = "table"
			elif u_kind < 0.14:
				sp = "paper"

			var sc := 0.88 + 0.26 * KRand.unit(KRand.hash_ints(seed_base, [dish_idx, 206]))
			var base_r := 0.25
			if sp == "paper":
				base_r = 0.28 * LxFloraAndFauna.STAGE_SCALES[stg] * sc
			elif sp == "dish":
				base_r = 0.62 * LxFloraAndFauna.STAGE_SCALES[stg] * sc
			elif sp == "shelf":
				base_r = 0.72 * LxFloraAndFauna.STAGE_SCALES[stg] * sc
			else:
				base_r = 1.65 * (0.42 + 0.58 * LxFloraAndFauna.STAGE_SCALES[stg]) * sc
			var collar_w := LxFloraAndFauna.collar_width_for_radius(base_r) if sp != "paper" else 0.18

			# Spacing check against already-placed dishes so collars never overlap dishes
			var collides := false
			for prev_d: Dictionary in placed_dishes:
				var min_sep := base_r + collar_w + float(prev_d["radius"]) + float(prev_d["collar_w"]) + 0.35
				if Vector2(px - float(prev_d["x"]), pz - float(prev_d["z"])).length_squared() < min_sep * min_sep:
					collides = true
					break
			if collides:
				gx += cell_step
				continue

			var fall_dir := _terrain_fall_dir(sampler, px, pz)
			var xf: Transform3D
			if sp == "paper":
				var yaw_p := atan2(fall_dir.x, fall_dir.y)
				xf = Transform3D(Basis(Vector3.UP, yaw_p).scaled(Vector3.ONE * sc), Vector3(px, py, pz))
			else:
				xf = LxFloraAndFauna.level_dish_xform(px, py, pz, fall_dir, sc)

			var key_m := sp + "#" + str(stg)
			if not xforms_by_key.has(key_m):
				xforms_by_key[key_m] = []
			(xforms_by_key[key_m] as Array).append(xf)

			var yld := LxFloraAndFauna.leuco_yield(base_r, flow_age, ti_grade) if sp != "paper" else 0.35
			var up_n := xf.basis.y.normalized()
			var rec_d := {
				"species": sp,
				"stage": stg,
				"x": px,
				"y": py,
				"z": pz,
				"radius": base_r,
				"collar_w": collar_w,
				"flow_age": flow_age,
				"yield": yld,
				"fall_dir": fall_dir,
				"up_dot": up_n.y,
			}
			placed_dishes.append(rec_d)
			placed_flora.append(rec_d)

			# Add morning meltwater puddle disc inside concave bowl of `dish` and `table`
			if sp in ["dish", "table"] and stg >= 1:
				var stalk_h := (0.68 * (0.48 + 0.52 * LxFloraAndFauna.STAGE_SCALES[stg]) if sp == "table" else 0.32 * LxFloraAndFauna.STAGE_SCALES[stg]) * sc
				var bowl_d := (0.085 * (0.5 + 0.5 * LxFloraAndFauna.STAGE_SCALES[stg]) if sp == "table" else 0.055 * LxFloraAndFauna.STAGE_SCALES[stg]) * sc
				var film_r := base_r * 0.78
				var film_xf := Transform3D(
					xf.basis.orthonormalized().scaled(Vector3(film_r, 1.0, film_r)),
					Vector3(px, py + stalk_h - bowl_d * 0.42, pz)
				)
				wet_film_xforms.append(film_xf)

			gx += cell_step
		gz += cell_step

	# 3. Lay Fall-Line Partner `tail` Strips Straight Down `-grad(h)` From Each Dish's Overflow Lip!
	#    Enforces:
	#      - Tail starts STRICTLY OUTSIDE the dish's bare `30-90 cm` `H2O2` peroxide collar (`start_d = radius + collar_w + 0.14 m`)!
	#      - Tail runs monotonically downhill (`curr_y <= prev_y`) and truncates immediately before any downslope dish + collar!
	#      - ZERO partner plants ever spawn inside ANY dish's bare `H2O2` collar!
	var img_sz := 512
	var ct_img := Image.create(img_sz, img_sz, false, Image.FORMAT_RGBA8)
	ct_img.fill(Color(0.0, 0.0, 0.0, 1.0))
	var box_w := maxf(cb.z - cb.x, 1.0)
	var box_h := maxf(cb.w - cb.y, 1.0)

	for di: int in range(placed_dishes.size()):
		var d: Dictionary = placed_dishes[di]
		var dsp := str(d["species"])
		var dx := float(d["x"])
		var dz := float(d["z"])
		var dr := float(d["radius"])
		var cw := float(d["collar_w"])

		# Rasterize bare black H2O2 peroxide collar into channel R
		if dsp != "paper":
			var outer_r := dr + cw
			var ix0 := clampi(int(floor((dx - outer_r - cb.x) / box_w * float(img_sz))), 0, img_sz - 1)
			var ix1 := clampi(int(ceil((dx + outer_r - cb.x) / box_w * float(img_sz))), 0, img_sz - 1)
			var iz0 := clampi(int(floor((dz - outer_r - cb.y) / box_h * float(img_sz))), 0, img_sz - 1)
			var iz1 := clampi(int(ceil((dz + outer_r - cb.y) / box_h * float(img_sz))), 0, img_sz - 1)
			for iz: int in range(iz0, iz1 + 1):
				var wz := cb.y + (float(iz) + 0.5) / float(img_sz) * box_h
				for ix: int in range(ix0, ix1 + 1):
					var wx := cb.x + (float(ix) + 0.5) / float(img_sz) * box_w
					var dist_c := Vector2(wx - dx, wz - dz).length()
					if dist_c <= outer_r:
						var rk := 1.0 - smoothstep(dr + cw * 0.45, outer_r, dist_c)
						var cur := ct_img.get_pixel(ix, iz)
						ct_img.set_pixel(ix, iz, Color(maxf(cur.r, rk), cur.g, cur.b, 1.0))

		if dsp == "paper":
			continue
		var t_len := LxFloraAndFauna.tail_length_for_yield(float(d["yield"]), dr)
		var start_off := dr + cw + 0.16
		var cur_p := Vector2(dx, dz) + (d["fall_dir"] as Vector2) * start_off
		var prev_h := float(sampler.call("terrain_h", cur_p.x, cur_p.y))
		if prev_h > float(d["y"]) + 0.05:
			continue

		var pts: Array[Vector3] = [Vector3(cur_p.x, prev_h, cur_p.y)]
		var step_m := 0.95
		var n_steps := int(floor(t_len / step_m))
		var traveled := 0.0
		for si_t: int in range(n_steps):
			var fd_here := _terrain_fall_dir(sampler, cur_p.x, cur_p.y)
			var nxt_p := cur_p + fd_here * step_m
			if nxt_p.x <= cb.x + 6.0 or nxt_p.x >= cb.z - 6.0 or nxt_p.y <= cb.y + 6.0 or nxt_p.y >= cb.w - 6.0:
				break
			var nxt_h := float(sampler.call("terrain_h", nxt_p.x, nxt_p.y))
			if nxt_h > prev_h + 0.01:
				break # Never climb uphill!
			# Check non-crossing against EVERY other dish's outer peroxide collar!
			var hits_dish := false
			for dj: int in range(placed_dishes.size()):
				if dj == di:
					continue
				var od: Dictionary = placed_dishes[dj]
				var excl_r := float(od["radius"]) + float(od["collar_w"]) + 0.20
				if Vector2(nxt_p.x - float(od["x"]), nxt_p.y - float(od["z"])).length_squared() <= excl_r * excl_r:
					hits_dish = true
					break
			if hits_dish:
				break

			cur_p = nxt_p
			prev_h = nxt_h
			traveled += step_m
			pts.append(Vector3(cur_p.x, prev_h, cur_p.y))

			# Paint fall-line green partner tail into channel G with smooth radial distance falloff (`0` square pixel blocks!)
			var tail_u := clampf(traveled / maxf(t_len, 1.0), 0.0, 1.0)
			var half_w := maxf(0.55, dr * lerpf(0.95, 0.55, tail_u))
			var tx0 := clampi(int(floor((cur_p.x - half_w - cb.x) / box_w * float(img_sz))), 0, img_sz - 1)
			var tx1 := clampi(int(ceil((cur_p.x + half_w - cb.x) / box_w * float(img_sz))), 0, img_sz - 1)
			var tz0 := clampi(int(floor((cur_p.y - half_w - cb.y) / box_h * float(img_sz))), 0, img_sz - 1)
			var tz1 := clampi(int(ceil((cur_p.y + half_w - cb.y) / box_h * float(img_sz))), 0, img_sz - 1)
			for tz: int in range(tz0, tz1 + 1):
				var wz_t := cb.y + (float(tz) + 0.5) / float(img_sz) * box_h
				for tx: int in range(tx0, tx1 + 1):
					var wx_t := cb.x + (float(tx) + 0.5) / float(img_sz) * box_w
					var d_tail := Vector2(wx_t - cur_p.x, wz_t - cur_p.y).length()
					if d_tail <= half_w:
						var w_g := 0.88 * (1.0 - 0.35 * tail_u) * (1.0 - smoothstep(half_w * 0.25, half_w, d_tail))
						var cp2 := ct_img.get_pixel(tx, tz)
						ct_img.set_pixel(tx, tz, Color(cp2.r, maxf(cp2.g, w_g), cp2.b, 1.0))

			# Spawn 3D partner cushion (near dish) / tussock grass (downslope) STRICTLY outside all collars!
			if si_t % 2 == 0:
				var p_sp := "tail_cushion" if tail_u < 0.38 else "tail_tussock"
				var p_stg := clampi(int(d["stage"]), 0, 4)
				var p_yaw := KRand.unit(KRand.hash_ints(seed_base, [di * 31 + si_t, 301])) * TAU
				var p_sc := (0.72 + 0.42 * (1.0 - 0.4 * tail_u))
				var inside_any_collar := false
				for dk: int in range(placed_dishes.size()):
					var cd_rec: Dictionary = placed_dishes[dk]
					if str(cd_rec["species"]) == "paper":
						continue
					var cr_lim := float(cd_rec["radius"]) + float(cd_rec["collar_w"]) + 0.05
					if Vector2(cur_p.x - float(cd_rec["x"]), cur_p.y - float(cd_rec["z"])).length_squared() < cr_lim * cr_lim:
						inside_any_collar = true
						break
				if not inside_any_collar:
					var p_xf := Transform3D(Basis(Vector3.UP, p_yaw).scaled(Vector3.ONE * p_sc), Vector3(cur_p.x, prev_h, cur_p.y))
					var pk := p_sp + "#" + str(p_stg)
					if not xforms_by_key.has(pk):
						xforms_by_key[pk] = []
					(xforms_by_key[pk] as Array).append(p_xf)
					placed_flora.append({"species": p_sp, "stage": p_stg, "x": cur_p.x, "y": prev_h, "z": cur_p.y})

		if pts.size() >= 2:
			# Paint white saltpeter efflorescence bloom at the dry tail terminus of mature/table tails (`flow_age >= 800 yr`)
			if float(d["flow_age"]) >= 800.0 and traveled >= 4.0:
				var end_p: Vector3 = pts[pts.size() - 1]
				var sr := maxf(1.25, dr * 1.15)
				var sx0 := clampi(int(floor((end_p.x - sr - cb.x) / box_w * float(img_sz))), 0, img_sz - 1)
				var sx1 := clampi(int(ceil((end_p.x + sr - cb.x) / box_w * float(img_sz))), 0, img_sz - 1)
				var sz0 := clampi(int(floor((end_p.z - sr - cb.y) / box_h * float(img_sz))), 0, img_sz - 1)
				var sz1 := clampi(int(ceil((end_p.z + sr - cb.y) / box_h * float(img_sz))), 0, img_sz - 1)
				for sz_i: int in range(sz0, sz1 + 1):
					var wz_s := cb.y + (float(sz_i) + 0.5) / float(img_sz) * box_h
					for sx_i: int in range(sx0, sx1 + 1):
						var wx_s := cb.x + (float(sx_i) + 0.5) / float(img_sz) * box_w
						var d_sp := Vector2(wx_s - end_p.x, wz_s - end_p.z).length()
						if d_sp <= sr:
							var w_sp := 0.78 * (1.0 - smoothstep(sr * 0.18, sr, d_sp))
							var cp3 := ct_img.get_pixel(sx_i, sz_i)
							ct_img.set_pixel(sx_i, sz_i, Color(cp3.r, cp3.g, maxf(cp3.b, w_sp), 1.0))
			placed_tails.append({
				"dish_idx": di,
				"points": pts,
				"length_m": traveled,
				"start_y": pts[0].y,
				"end_y": pts[pts.size() - 1].y,
			})

	var collar_tex := ImageTexture.create_from_image(ct_img)
	_bind_ground_shader(world_root, station_id, sampler, collar_tex)

	# 4. Instantiate Batched MultiMeshes for All Flora/Anatase Prototypes + Basalt Landform Outcrops + Morning Wet Film
	var flora_holder := Node3D.new()
	flora_holder.name = "LeucoxeneFloraMultiMeshes"
	_lx_root.add_child(flora_holder)
	var total_flora_inst := 0
	for key_s: String in xforms_by_key.keys():
		var parts := key_s.split("#")
		if parts.size() != 2 or not _protos.has(parts[0]):
			continue
		var xfs: Array = xforms_by_key[key_s]
		if xfs.is_empty():
			continue
		var stg_i := int(parts[1])
		var mesh_p: ArrayMesh = (_protos[parts[0]] as Array)[stg_i]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh_p
		mm.instance_count = xfs.size()
		for ii: int in range(xfs.size()):
			mm.set_instance_transform(ii, xfs[ii] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "MM_" + parts[0] + "_s" + parts[1]
		mmi.multimesh = mm
		if parts[0] in ["paper", "tail_cushion", "tail_tussock"]:
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flora_holder.add_child(mmi)
		total_flora_inst += xfs.size()

	if not wet_film_xforms.is_empty() and _wet_film_mesh != null:
		var wmm := MultiMesh.new()
		wmm.transform_format = MultiMesh.TRANSFORM_3D
		wmm.mesh = _wet_film_mesh
		wmm.instance_count = wet_film_xforms.size()
		for wi: int in range(wet_film_xforms.size()):
			wmm.set_instance_transform(wi, wet_film_xforms[wi])
		_wet_film_mmi = MultiMeshInstance3D.new()
		_wet_film_mmi.name = "MorningMeltwaterBowlFilms"
		_wet_film_mmi.multimesh = wmm
		_wet_film_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_lx_root.add_child(_wet_film_mmi)

	# 3-tier bevelled basalt / tumulus / aa clast outcrops
	var rock_xfs: Array[Transform3D] = []
	for ri: int in range(110):
		var rx := lerpf(cb.x + 16.0, cb.z - 16.0, KRand.unit(KRand.hash_ints(seed_base, [ri, 401])))
		var rz := lerpf(cb.y + 16.0, cb.w - 16.0, KRand.unit(KRand.hash_ints(seed_base, [ri, 402])))
		var ry := float(sampler.call("terrain_h", rx, rz))
		var rsc := Vector3(
			0.7 + 1.5 * KRand.unit(KRand.hash_ints(seed_base, [ri, 403])),
			0.5 + 1.1 * KRand.unit(KRand.hash_ints(seed_base, [ri, 404])),
			0.7 + 1.4 * KRand.unit(KRand.hash_ints(seed_base, [ri, 405]))
		)
		var ryaw := KRand.unit(KRand.hash_ints(seed_base, [ri, 406])) * TAU
		rock_xfs.append(Transform3D(Basis(Vector3.UP, ryaw).scaled(rsc), Vector3(rx, ry - 0.28, rz)))
	if not rock_xfs.is_empty() and _clast_mesh != null:
		var rmm := MultiMesh.new()
		rmm.transform_format = MultiMesh.TRANSFORM_3D
		rmm.mesh = _clast_mesh
		rmm.instance_count = rock_xfs.size()
		for r_i: int in range(rock_xfs.size()):
			rmm.set_instance_transform(r_i, rock_xfs[r_i])
		var rmmi := MultiMeshInstance3D.new()
		rmmi.name = "BasaltFlowClasts"
		rmmi.multimesh = rmm
		_lx_root.add_child(rmmi)

	# 5. Spawn 6-Limbed `salt_licker` Hexapod Herds (`6` on `upper-lee` >=220 yr flows, `8` on `heartland`, `4` on `cloud-edge`)
	var n_lickers := 8 if station_id == "heartland" else (6 if station_id == "upper-lee" else 4)
	var candidate_dishes: Array[Dictionary] = []
	for d_c: Dictionary in placed_dishes:
		if str(d_c["species"]) in ["dish", "table"] and int(d_c["stage"]) >= 2:
			candidate_dishes.append(d_c)
	var fauna_holder := Node3D.new()
	fauna_holder.name = "SaltLickerHexapods"
	_lx_root.add_child(fauna_holder)
	for li_f: int in range(n_lickers):
		var anchor := Vector2(24.0 * float(li_f - 2), 18.0)
		var rim_pt := anchor
		var tail_pt := anchor + Vector2(0.0, 3.5)
		if not candidate_dishes.is_empty():
			var pick_d: Dictionary = candidate_dishes[(li_f * 7 + 3) % candidate_dishes.size()]
			var fd_l: Vector2 = pick_d["fall_dir"]
			var side_l := Vector2(fd_l.y, -fd_l.x)
			var dr_l := float(pick_d["radius"])
			rim_pt = Vector2(float(pick_d["x"]), float(pick_d["z"])) + side_l * (dr_l + 0.55)
			tail_pt = Vector2(float(pick_d["x"]), float(pick_d["z"])) + fd_l * (dr_l + float(pick_d["collar_w"]) + 1.85)
		var sc_l := 0.88 + 0.24 * KRand.unit(KRand.hash_ints(seed_base, [li_f, 501]))
		var rig := LxFloraAndFauna.build_salt_licker_rig(_mats["licker_hide"], _mats["licker_horn"], _mats["licker_eye"], sc_l)
		var lnode: Node3D = rig["root"]
		lnode.set_meta("species", "salt_licker")
		fauna_holder.add_child(lnode)
		rig["rim_pt"] = rim_pt
		rig["tail_pt"] = tail_pt
		rig["phase"] = float(li_f) * 1.37
		_lickers.append(rig)

	# 5b. 2-Trophic-Level Food Web: Soaring `thin-air-kite` Raptors (predators on juvenile `salt_licker`s)
	#     + `cinder-crawler` Basalt-Scoria Detritivores on `cloud-edge` kipukas & `upper-lee` scoria (`0` emissives!)
	var n_kites := 3 if station_id == "cloud-edge" else 2
	for ki_l: int in range(n_kites):
		var kite_n := RsFaunaSites._instantiate_vloader_fauna("thin-air-kite")
		if kite_n != null:
			_sanitize_trade_node(kite_n)
			kite_n.set_meta("species", "thin-air-kite")
			var kx := lerpf(-44.0, 62.0, float(ki_l) / float(maxi(1, n_kites - 1)))
			var kz := 18.0 + float(ki_l % 2) * 34.0
			var ky := float(sampler.call("terrain_h", kx, kz)) + 16.0 + float(ki_l) * 3.5
			kite_n.position = Vector3(kx, ky, kz)
			fauna_holder.add_child(kite_n)
			_aux_flyers.append({"node": kite_n, "center": Vector3(kx, ky, kz), "rad": 22.0 + float(ki_l) * 4.5, "phase": float(ki_l) * 2.3})

	var n_cinder := 3 if station_id == "cloud-edge" else (2 if station_id == "upper-lee" else 0)
	for ci_l: int in range(n_cinder):
		var cin_n := RsFaunaSites._instantiate_vloader_fauna("cinder-crawler")
		if cin_n != null:
			_sanitize_trade_node(cin_n)
			cin_n.set_meta("species", "cinder-crawler")
			var cx_l := -52.0 + float(ci_l) * 38.0
			var cz_l := -34.0 + float(ci_l % 2) * 26.0
			var cy_l := float(sampler.call("terrain_h", cx_l, cz_l))
			cin_n.position = Vector3(cx_l, cy_l - 0.02, cz_l)
			cin_n.rotation.y = float(ci_l) * 1.9
			fauna_holder.add_child(cin_n)
			_aux_crawlers.append({"node": cin_n, "anchor": Vector2(cx_l, cz_l), "rad": 3.2, "phase": float(ci_l) * 1.7})

	# 6. Gatherers' Dry-Stone Scrape Camp & Strategic Trade Goods (`saltpeter`, `titanium_white`, `disinfectant`)
	var trade_count := _build_gatherers_scrape_camp(station_id, sampler, camp_pos)

	# 7. Register `KHazard`s (`cold`, `acid` peroxide sting on wet tables, `dust` crushed anatase rind)
	var haz_count := _register_hazards(station_id, sampler, camp_pos)

	# Apply current sky clock state immediately
	var cur_hour := _current_sky_hour()
	_apply_clock_state(cur_hour, 0.0)

	var sp_present := 1 + (1 if not _aux_flyers.is_empty() else 0) + (1 if not _aux_crawlers.is_empty() else 0)
	last_stats = {
		"station": station_id,
		"dishes_placed": placed_dishes.size(),
		"tails_placed": placed_tails.size(),
		"total_flora": total_flora_inst,
		"fauna_total": _lickers.size() + _aux_flyers.size() + _aux_crawlers.size(),
		"fauna_species": sp_present,
		"salt_lickers": _lickers.size(),
		"thin_air_kites": _aux_flyers.size(),
		"cinder_crawlers": _aux_crawlers.size(),
		"trade_cargo_placed": trade_count,
		"hazards_added": haz_count,
	}
	return last_stats


func _build_gatherers_scrape_camp(station_id: String, sampler: RefCounted, camp_pos: Vector2) -> int:
	var camp := Node3D.new()
	camp.name = "GatherersSaltpeterAndPigmentScrape"
	var cy := float(sampler.call("terrain_h", camp_pos.x, camp_pos.y))
	camp.position = Vector3(camp_pos.x, cy, camp_pos.y)
	_lx_root.add_child(camp)

	# C-shaped dry-stone basalt windbreak wall (`11` chamfer-bevelled basalt courses, `0` urban buildings per PLAN.md §8)
	for wi: int in range(11):
		var a := lerpf(-1.85, 1.85, float(wi) / 10.0)
		var blk := MeshInstance3D.new()
		blk.mesh = _clast_mesh
		blk.position = Vector3(cos(a) * 3.4, 0.25, sin(a) * 3.4 - 1.2)
		blk.rotation.y = -a + PI * 0.5
		blk.scale = Vector3(0.46, 0.72, 0.36)
		camp.add_child(blk)

	# Carved basalt tally stele with non-ASCII `KScript` Qori plaque (`0` English `Label3D`s!)
	var stele := MeshInstance3D.new()
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.75, 1.65, 0.42), 0.08, _mats["basalt"], 517)
	stele.position = Vector3(-2.6, -0.18, 1.4)
	camp.add_child(stele)
	var plaque := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.46, 0.62)
	plaque.mesh = qm
	plaque.material_override = KScript.qori_plaque_mat("kura salta tita")
	plaque.position = Vector3(-2.6, 0.82, 1.63)
	camp.add_child(plaque)

	# Strategic Trade Cargo GLBs (`saltpeter` crates & `titanium_white` / `disinfectant` mineral pigment packs)
	var trade_placed := 0
	var cargo_specs: Array[Array] = [
		["res://data/props/trade/mirabilis_hv_insulator_saltpeter_crate.glb", Vector3(1.15, 0.0, 0.55), 0.35, "saltpeter"],
		["res://data/props/trade/mirabilis_hv_insulator_saltpeter_crate.glb", Vector3(2.05, 0.0, 0.85), -0.42, "saltpeter"],
		["res://data/props/trade/mineral_pigment_tus_pack.glb", Vector3(-0.95, 0.0, 0.65), 0.78, "titanium_white"],
		["res://data/props/trade/mineral_pigment_tus_pack.glb", Vector3(-0.10, 0.0, 1.35), -0.25, "anatase_disinfectant"],
	]
	if station_id == "heartland":
		cargo_specs.append(["res://data/props/trade/mirabilis_hv_insulator_saltpeter_crate.glb", Vector3(1.55, 0.0, 1.65), 1.15, "saltpeter"])
		cargo_specs.append(["res://data/props/trade/mineral_pigment_tus_pack.glb", Vector3(-1.45, 0.0, 1.45), 0.12, "titanium_white"])

	for cs: Array in cargo_specs:
		var inst := _load_trade_glb(str(cs[0]))
		if inst != null:
			var lp: Vector3 = cs[1]
			var wy := float(sampler.call("terrain_h", camp_pos.x + lp.x, camp_pos.y + lp.z)) - cy
			inst.position = Vector3(lp.x, wy, lp.z)
			inst.rotation.y = float(cs[2])
			inst.set_meta("trade_good", str(cs[3]))
			camp.add_child(inst)
			trade_placed += 1
	return trade_placed


func _register_hazards(station_id: String, sampler: RefCounted, camp_pos: Vector2) -> int:
	if _active_hazard_world == null:
		return 0
	var hz_set: Variant = _active_hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return 0
	var added := 0
	var cy := float(sampler.call("terrain_h", camp_pos.x, camp_pos.y))

	# 1. High-altitude cold / thin-air exposure
	var id_cold := "lx:%s:high_lee_cold" % station_id
	var rec_cold := KHazard.record(id_cold, [0.0, cy, 0.0], {
		"kind": "cold",
		"effect": "freeze",
		"danger": 0.45,
		"dose": 0.22,
		"falloff": "smooth",
		"shape": {"type": "cyl", "r": 260.0, "y0": -180.0, "y1": 180.0},
	})
	hz_set.call("add", rec_cold)
	_hazard_ids.append(id_cold)
	added += 1

	# 2. Crushed anatase rind dust hazard at the gatherers' scrape pan
	var id_dust := "lx:%s:anatase_rind_dust" % station_id
	var rec_dust := KHazard.record(id_dust, [camp_pos.x, cy, camp_pos.y], {
		"kind": "gas",
		"effect": "suffocate",
		"danger": 0.40,
		"dose": 0.24,
		"falloff": "smooth",
		"shape": {"type": "cyl", "r": 14.0, "y0": -2.0, "y1": 4.5},
	})
	hz_set.call("add", rec_dust)
	_hazard_ids.append(id_dust)
	added += 1

	# 3. Morning `H2O2` peroxide sting on major `table` & `dish` clusters
	var per_n := 0
	for d: Dictionary in placed_dishes:
		if str(d["species"]) in ["table", "dish"] and int(d["stage"]) >= 3 and per_n < 6:
			per_n += 1
			var hid := "lx:%s:peroxide_%d" % [station_id, per_n]
			var hr := float(d["radius"]) + float(d["collar_w"])
			var hrec := KHazard.record(hid, [float(d["x"]), float(d["y"]), float(d["z"])], {
				"kind": "acid",
				"effect": "corrode",
				"danger": 0.35,
				"dose": 0.20,
				"falloff": "smooth",
				"shape": {"type": "cyl", "r": hr, "y0": -0.6, "y1": 1.6},
			})
			hz_set.call("add", hrec)
			_hazard_ids.append(hid)
			added += 1
	return added


func _current_sky_hour() -> float:
	var host := get_parent()
	if host != null:
		var sky_n: Variant = host.get("sky")
		if sky_n != null and sky_n.get("hour") != null:
			return float(sky_n.get("hour"))
	return 9.2


func set_clock_hour(hour: float) -> void:
	_apply_clock_state(hour, 0.0)


func _apply_clock_state(hour: float, dt: float) -> void:
	var hoar := LxFloraAndFauna.leuco_hoar(hour)
	var wet := LxFloraAndFauna.leuco_wet(hour)
	var bloom := LxFloraAndFauna.leuco_bloom(hour)

	for gm: ShaderMaterial in _ground_mats:
		if gm != null:
			gm.set_shader_parameter("hoar_k", hoar)

	if _wet_film_mat != null:
		_wet_film_mat.albedo_color = Color(0.56, 0.72, 0.86, clampf(wet * 0.74, 0.0, 0.78))
	if _wet_film_mmi != null:
		_wet_film_mmi.visible = (wet > 0.02)

	# 6-limbed `salt_licker` hexapods patrol dish rims during morning wet/bloom window (`07:00..11:35`)
	# and graze green partner tails at midday/evening/night!
	if _active_sampler == null:
		return
	var morning_lick := clampf(maxf(wet, smoothstep(7.0, 8.2, hour) * (1.0 - smoothstep(10.8, 11.6, hour))), 0.0, 1.0)
	for rig: Dictionary in _lickers:
		var lnode: Node3D = rig["root"]
		if lnode == null or not is_instance_valid(lnode):
			continue
		var rim_p: Vector2 = rig["rim_pt"]
		var tail_p: Vector2 = rig["tail_pt"]
		var ph := float(rig["phase"])
		var wander := Vector2(cos(_clock * 0.45 + ph), sin(_clock * 0.37 + ph * 1.3)) * (0.45 + 0.35 * morning_lick)
		var pos2 := tail_p.lerp(rim_p, morning_lick) + wander
		var gy := float(_active_sampler.call("terrain_h", pos2.x, pos2.y))
		lnode.position = Vector3(pos2.x, gy, pos2.y)
		var look_tgt := rim_p if morning_lick < 0.5 else (rim_p - (rim_p - tail_p).normalized() * 0.8)
		var dir2 := (look_tgt - pos2)
		if dir2.length_squared() > 1e-4:
			lnode.rotation.y = atan2(dir2.x, dir2.y)
		var neck: Node3D = rig["neck"]
		var tongue: Node3D = rig["tongue"]
		var legs: Array = rig["legs"]
		var dip := lerpf(-0.34, -0.48 - 0.14 * sin(_clock * 3.8 + ph), maxf(morning_lick, bloom * 0.3))
		neck.rotation.x = -dip
		neck.rotation.y = 0.14 * sin(_clock * 1.1 + ph)
		tongue.scale.z = 1.0 + 0.65 * morning_lick * (0.5 + 0.5 * sin(_clock * 7.5 + ph))
		var gait_amp := 0.16 * (0.35 + 0.65 * morning_lick) * (1.0 if dt > 0.0 else 0.25)
		for li: int in range(legs.size()):
			var lp: Node3D = legs[li]
			var tripod_sign := 1.0 if (li % 2 == 0) else -1.0
			lp.rotation.x = gait_amp * sin(_clock * 2.4 + ph + (0.0 if tripod_sign > 0.0 else PI))

	for fl: Dictionary in _aux_flyers:
		var fn := fl["node"] as Node3D
		if fn == null or not is_instance_valid(fn):
			continue
		var c_f: Vector3 = fl["center"]
		var rf := float(fl["rad"])
		var ang_f := _clock * 0.24 + float(fl["phase"])
		fn.position = Vector3(c_f.x + cos(ang_f) * rf, c_f.y + sin(ang_f * 1.8) * 1.4, c_f.z + sin(ang_f) * rf)
		fn.rotation.y = atan2(-sin(ang_f), cos(ang_f))
		fn.rotation.z = -0.15

	for cr: Dictionary in _aux_crawlers:
		var cn := cr["node"] as Node3D
		if cn == null or not is_instance_valid(cn):
			continue
		var anc_c: Vector2 = cr["anchor"]
		var rc := float(cr["rad"])
		var ph_c := _clock * 0.28 + float(cr["phase"])
		var ncx := anc_c.x + cos(ph_c) * rc
		var ncz := anc_c.y + sin(ph_c * 0.85) * rc
		var ncy := float(_active_sampler.call("terrain_h", ncx, ncz)) - 0.02
		cn.position = Vector3(ncx, ncy, ncz)
		cn.rotation.y = atan2(-sin(ph_c) * rc, cos(ph_c * 0.85) * 0.85 * rc)


func _process(dt: float) -> void:
	if _active_station == "":
		return
	_clock += dt
	_apply_clock_state(_current_sky_hour(), dt)
