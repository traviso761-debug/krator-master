extends Node3D
## GODOT-NATIVE 1K-PBR REGIONAL LOOK PASS FOR SHROUDED HILLS (`3` STATIONS: `cove`, `canopy`, `cloaktor`)
## (`godot/shroudhills/sh_region_look.gd`).
##
## Orchestrates (`biomes/shroudhills/PLAN.md` & `KNOWN_ISSUES.md`):
##   1. `shroudhills_ground.gdshader` 2 `KSTRATA` formations (`shroudhills-ironcoal` with 4 bevelled `coal=219` ledges
##      on `canopy`; `shroudhills-granite` tors on `cloaktor` & `cove`), dressed granite safe-trail flagstones, and
##      depth-feathered emerald cove / cobble ravine / `+204.2 m` gnamma tarn waters (`0` sky-pond water pollution!).
##   2. 23-species x 5-stage super-epiphyte cloud-rainforest & Cloak-Tor flora:
##      - `cove`-only littoral `coconut`, `covepandan`, `covehibiscus` (`== 0` on `canopy` & `cloaktor`!)
##      - 3D parabolic-catenary `shroud_rata_bridge` `Root-Hammocks` (`a != b`) topped with `50 cm` suspended peat
##        sky-turf + `crimsonorchid` + `canopyberry` + hanging `shroudlichen`
##      - Paired `shroud_sister_cups` bough-fork cisterns + single-draw-call elevated rainwater lenses
##      - Bole `shroud_drum_gall` tubers + white saltpeter crusts (strictly `path <= 0.18` at both trunk & gall)
##      - Treeless `cloaktor` (`tor > 0.45`: `0` host trees & `0` Drum-Galls!) draped in scarlet/saffron lithophyte cloaks
##   3. Cat-sized (`28-44 cm`) eusocial *Shroud-Ants* (*Khroma-Mira*) marching along 3D `Root-Hammock` splines &
##      guarding Drum-Galls with interactive 3-state `set_shroud_ant_mode("peaceful" | "drum_rattle" | "phalanx")`,
##      plus path-clamped `corrode` / `hunter` `KHazard`s (`dose > 0` at galls, `dose == 0.0` on safe *Smudge-Myrtle* path!).
##   4. Reciprocal `16 km` `KFAR` Battered Isle plug on `cove`, `+156 m` cloud-sea belt on `cloaktor`, zero-podium
##      round `yc1_plinth` + hydrated `yonni.glb`, squall-hooded *myrtle-smudge* braziers, and 6 Yonni trade goods!

const KRand := preload("res://tests/rand/krand.gd")
const KShroudhillsPhys := preload("res://krator/biome/shroudhills_phys.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const WrLandformsAndCulture := preload("res://western_region/wr_landforms_and_culture.gd")
const ShFloraAndEpiphytes := preload("res://shroudhills/sh_flora_and_epiphytes.gd")
const ShFaunaAndWorks := preload("res://shroudhills/sh_fauna_and_works.gd")
const SH_GROUND_SHADER := preload("res://shaders/shroudhills_ground.gdshader")

const STATION_MODES: Dictionary = {
	"cove": 0,
	"canopy": 1,
	"cloaktor": 2,
}

var _sh_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _kit_mat_cache: Dictionary = {}
var _yonni_protos: Dictionary = {}
var _flora_protos: Dictionary = {}
var _trade_cache: Dictionary = {}
var _fauna: RefCounted = null

var _ground_mats: Array[ShaderMaterial] = []
var _water_mats: Array[ShaderMaterial] = []
var _hazard_ids: Array[String] = []
var _active_hazard_world: Variant = null
var _active_station: String = ""
var _active_sampler: RefCounted = null
var _clock: float = 0.0

var placed_flora: Array[Dictionary] = []
var hammock_spans: Array[Dictionary] = []
var drum_galls: Array[Dictionary] = []
var sister_cup_lenses: Array[Vector3] = []
var placed_trade_goods: Array[String] = []
var last_stats: Dictionary = {}


func _ready() -> void:
	name = "ShroudhillsRegionLookPass"
	set_process(true)


static func handles_biome(biome_id: String) -> bool:
	return biome_id == "shroudhills"


static func owns_dedicated_landforms() -> bool:
	return true


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	if station_id == "canopy":
		var ez := -64.0
		var tz := 14.0
		var eax := 28.0 * sin(ez * 0.0036 + 0.4) + 12.0 * cos(ez * 0.0085 - 0.7)
		var tax := 28.0 * sin(tz * 0.0036 + 0.4) + 12.0 * cos(tz * 0.0085 - 0.7)
		var ey_c := float(sampler.call("terrain_h", eax + 16.0, ez)) + 4.2
		var ty_c := float(sampler.call("terrain_h", tax, tz)) + 14.5
		return {"eye": Vector3(eax + 16.0, ey_c, ez), "target": Vector3(tax, ty_c, tz)}
	var specs: Dictionary = {
		"cove": [Vector2(88.0, -14.0), 8.5, Vector2(-36.0, -96.0), 4.0],
		"cloaktor": [Vector2(-44.0, 34.0), 6.2, Vector2(2.0, 1.0), 5.5],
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
			["Yonni Fish-Quay, Canoe-Shed & Myrtle-Smudge Brazier", Vector2(104.0, -18.0), 6.5, Vector2(68.0, -42.0), 3.0],
			["16 km Reciprocal View Toward Battered Isle Plug", Vector2(56.0, -56.0), 7.0, Vector2(-320.0, -310.0), 12.0],
		],
		"canopy": [
			["Safe Smudge-Myrtle Granite Footpath & Brazier", Vector2(22.0, -108.0), 3.0, Vector2(22.0, -76.0), 2.2],
			["Coal=219 Ravine Ledges Under Root-Hammock Vault", Vector2(4.0, -78.0), 3.4, Vector2(-8.0, -38.0), 3.5],
		],
		"cloaktor": [
			["Round Zero-Podium YC1 Watch-Drum & Signal Brazier", Vector2(-24.0, 16.0), 4.5, Vector2(0.0, 0.0), 4.8],
			["Summit Granite Gnamma Storm-Tarn (+204.2 m) Above Cloud Belt", Vector2(39.0, 5.0), 8.2, Vector2(58.0, 18.0), -1.8],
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
	_water_mats.clear()
	placed_flora.clear()
	hammock_spans.clear()
	drum_galls.clear()
	sister_cup_lenses.clear()
	placed_trade_goods.clear()
	_active_station = ""
	_active_sampler = null
	if _fauna != null:
		_fauna.clear_state()
	if _sh_root != null and is_instance_valid(_sh_root):
		if _sh_root.get_parent() != null:
			_sh_root.get_parent().remove_child(_sh_root)
		_sh_root.free()
	_sh_root = Node3D.new()
	_sh_root.name = "ShroudhillsActiveRoot"
	add_child(_sh_root)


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
		["granite", "rock.granite.tor", Color(0.68, 0.67, 0.65), 0.84, 0.0, 0.44, false],
		["ironstone", "rock.ironstone.banded", Color(0.56, 0.38, 0.24), 0.85, 0.0, 0.48, false],
		["coal", "rock.coal", Color(0.11, 0.11, 0.12), 0.78, 0.0, 0.54, false],
		["battered_far", "rock.basalt.polygonal", Color(0.28, 0.36, 0.44), 0.90, 0.0, 0.14, false],
		["bark", "bark.mahogany", Color(0.84, 0.80, 0.76), 0.87, 0.0, 0.82, true],
		["foliage", "bark.mossy", Color(0.88, 0.92, 0.86), 0.84, 0.0, 0.94, true],
		["saltpeter", "ground.efflorescence", Color(0.92, 0.93, 0.95), 0.86, 0.0, 0.92, true],
		["ant_chitin", "chitin.shroudant.bronze", Color(0.88, 0.82, 0.76), 0.78, 0.04, 0.92, true],
		["vert_hide", "skin.amphibian.warty_toad", Color(0.88, 0.88, 0.86), 0.80, 0.0, 0.92, true],
		["bronze", "rock.basalt.oxidised", Color(0.60, 0.46, 0.26), 0.62, 0.34, 0.65, false],
	]:
		var m := OhSereneFauna.make_pbr(
			repo + "/core/materials/library/" + str(spec[1]), tex_fn,
			spec[2] as Color, float(spec[3]), float(spec[4]), Vector3.ONE * float(spec[5]), true
		)
		m.vertex_color_use_as_albedo = bool(spec[6])
		m.vertex_color_is_srgb = true
		m.emission_enabled = false
		m.clearcoat_enabled = false
		if str(spec[0]) == "foliage":
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mats[str(spec[0])] = m

	# 1K Alpha-Cutout Botanical Leaf-Card Atlases
	_mats["leaf_broad"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/cloudoak.albedo.webp", 0.28)
	_mats["leaf_maple"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/maple.albedo.webp", 0.28)
	_mats["leaf_podocarp"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/cedar.albedo.webp", 0.26)
	_mats["leaf_palm"] = _make_flora_leaf_mat(cbtex + "leaf_palm.webp", 0.28)
	_mats["leaf_fern"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/swordfern.albedo.webp", 0.28)
	_mats["leaf_strap"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/tankstrap.albedo.webp", 0.28)
	_mats["leaf_rosette"] = _make_flora_leaf_mat(btex + "crook/tex/rosette.albedo.webp", 0.26)
	_mats["leaf_drape"] = _make_flora_leaf_mat(btex + "veiledmountains/tex/drape.albedo.webp", 0.22)

	# Non-emissive weeping kauri amber & glistening dew-strand mucilage
	var amb_mat := StandardMaterial3D.new()
	amb_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	amb_mat.albedo_color = Color(0.84, 0.52, 0.12, 0.86)
	amb_mat.roughness = 0.20
	amb_mat.vertex_color_use_as_albedo = true
	amb_mat.emission_enabled = false
	_mats["amber_resin"] = amb_mat

	var dew_mat := StandardMaterial3D.new()
	dew_mat.albedo_color = Color(0.86, 0.92, 0.92)
	dew_mat.roughness = 0.24
	dew_mat.vertex_color_use_as_albedo = true
	dew_mat.emission_enabled = false
	_mats["dew_strand"] = dew_mat

	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.03, 0.03, 0.04)
	eye_mat.roughness = 0.03
	eye_mat.emission_enabled = false
	_mats["cornea_eye"] = eye_mat

	var lens_mat := StandardMaterial3D.new()
	lens_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lens_mat.albedo_color = Color(0.16, 0.26, 0.18, 0.84)
	lens_mat.roughness = 0.12
	lens_mat.emission_enabled = false
	_mats["sky_pond_lens"] = lens_mat

	# Burning myrtle-smudge brazier coals (ONLY firelight emission in the biome!)
	var emb := StandardMaterial3D.new()
	emb.albedo_color = Color(0.24, 0.10, 0.06)
	emb.roughness = 0.85
	emb.emission_enabled = true
	emb.emission = Color(0.95, 0.42, 0.12)
	emb.emission_energy_multiplier = 1.65
	_mats["brazier_ember"] = emb

	var puff := StandardMaterial3D.new()
	puff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	puff.albedo_texture = OrganicLoft.make_soft_radial_puff_texture()
	puff.albedo_color = Color(0.84, 0.88, 0.90, 0.34)
	puff.roughness = 0.90
	puff.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	puff.billboard_keep_scale = true
	puff.emission_enabled = false
	_mats["smudge_puff"] = puff

	var cloud_belt_mat := StandardMaterial3D.new()
	cloud_belt_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cloud_belt_mat.albedo_texture = OrganicLoft.make_soft_radial_puff_texture()
	cloud_belt_mat.albedo_color = Color(0.86, 0.89, 0.92, 0.28)
	cloud_belt_mat.roughness = 0.95
	cloud_belt_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	cloud_belt_mat.emission_enabled = false
	_mats["cloud_belt"] = cloud_belt_mat

	_flora_protos = ShFloraAndEpiphytes.build_all_prototypes(_mats)
	_yonni_protos = KitPbrHydrator.load_hydrated_kit("yonni", repo, tex_fn, _kit_mat_cache)
	_fauna = ShFaunaAndWorks.new()
	_assets_ready = true


static func _path_share_at(station_id: String, x: float, z: float) -> float:
	if station_id == "canopy":
		var ax := 28.0 * sin(z * 0.0036 + 0.4) + 12.0 * cos(z * 0.0085 - 0.7)
		var px := ax + 23.0 + 3.5 * sin(z * 0.009)
		return 1.0 - smoothstep(1.8, 5.2, absf(x - px))
	var pts: Array[Vector2] = [Vector2(76.0, -38.0), Vector2(98.0, 10.0), Vector2(126.0, 68.0), Vector2(162.0, 134.0), Vector2(208.0, 205.0)]
	if station_id == "cloaktor":
		pts = [Vector2(-240.0, 165.0), Vector2(-175.0, 118.0), Vector2(-118.0, 76.0), Vector2(-68.0, 42.0), Vector2(-26.0, 16.0), Vector2(0.0, 0.0)]
	var best := 1e9
	var p := Vector2(x, z)
	for i: int in range(pts.size() - 1):
		var a := pts[i]
		var b := pts[i + 1]
		var v := b - a
		var l2 := v.length_squared()
		var u := clampf((p - a).dot(v) / l2, 0.0, 1.0) if l2 > 1e-6 else 0.0
		best = minf(best, (a + v * u).distance_to(p))
	return 1.0 - smoothstep(1.8, 5.2, best)


static func tor_share_at(station_id: String, y: float) -> float:
	if station_id != "cloaktor":
		return 0.0
	return smoothstep(118.0, 146.0, y)


func safe_footpath_point(station_id: String, z_val: float = -72.0) -> Vector3:
	var px := 84.0
	var pz := -24.0
	if station_id == "canopy":
		pz = z_val
		var ax := 28.0 * sin(pz * 0.0036 + 0.4) + 12.0 * cos(pz * 0.0085 - 0.7)
		px = ax + 23.0 + 3.5 * sin(pz * 0.009)
	elif station_id == "cloaktor":
		px = -26.0
		pz = 16.0
	var py := float(_active_sampler.call("terrain_h", px, pz)) if _active_sampler != null else 0.0
	return Vector3(px, py + 1.0, pz)


func _bind_ground_and_water(world_root: Node3D, station_id: String) -> void:
	var repo := KitPbrHydrator.repo_root()
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, _tex_cache)
	var slots: Array[Array] = [
		["s0", "ground.cloudforest.litter"],
		["s1", "rock.granite.tor"],
		["s2", "rock.ironstone.banded"],
		["s3", "rock.coal"],
		["s4", "paving.flagstone"],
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
		sm.shader = SH_GROUND_SHADER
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

	var w_mat := OrganicLoft.make_depth_feathered_water_material(Color(0.06, 0.22, 0.20), Color(0.02, 0.08, 0.10), 0.08, Vector2(0.04, 0.06))
	_water_mats.append(w_mat)
	for root_scan: Variant in [world_root, far_root]:
		if root_scan == null:
			continue
		var stack: Array[Node] = [root_scan as Node]
		while not stack.is_empty():
			var cur: Node = stack.pop_back()
			if cur is MeshInstance3D and cur.name.to_lower().contains("water"):
				(cur as MeshInstance3D).material_override = w_mat
			for ch2: Node in cur.get_children():
				stack.append(ch2)


func _build_station_landforms(station_id: String, sampler: RefCounted) -> void:
	var lf_root := Node3D.new()
	lf_root.name = "ShroudhillsStrataAndHorizon"
	_sh_root.add_child(lf_root)

	if station_id == "cove":
		# Reciprocal `16 km` NW ocean `KFAR` silhouette of Battered Isle!
		ShFloraAndEpiphytes.build_battered_isle_kfar_horizon(lf_root, _mats["battered_far"])

	elif station_id == "canopy":
		# Smooth bank-buried ravine cobble stream ribbon (`0` 2 m grid staircase triangles!)
		if not _water_mats.is_empty():
			var st_cr := SurfaceTool.new()
			st_cr.begin(Mesh.PRIMITIVE_TRIANGLES)
			var n_seg := 96
			var hw_s := 5.2
			for iseg: int in range(n_seg):
				var z0 := lerpf(-325.0, 325.0, float(iseg) / float(n_seg))
				var z1 := lerpf(-325.0, 325.0, float(iseg + 1) / float(n_seg))
				var ax0 := 28.0 * sin(z0 * 0.0036 + 0.4) + 12.0 * cos(z0 * 0.0085 - 0.7)
				var ax1 := 28.0 * sin(z1 * 0.0036 + 0.4) + 12.0 * cos(z1 * 0.0085 - 0.7)
				var y0 := 20.44 + 0.0165 * z0
				var y1 := 20.44 + 0.0165 * z1
				var p00 := Vector3(ax0 - hw_s, y0, z0)
				var p10 := Vector3(ax0 + hw_s, y0, z0)
				var p01 := Vector3(ax1 - hw_s, y1, z1)
				var p11 := Vector3(ax1 + hw_s, y1, z1)
				for tri: Array in [
					[p00, p01, p10, Vector2(0.0, float(iseg) * 0.25), Vector2(0.0, float(iseg + 1) * 0.25), Vector2(1.0, float(iseg) * 0.25)],
					[p10, p01, p11, Vector2(1.0, float(iseg) * 0.25), Vector2(0.0, float(iseg + 1) * 0.25), Vector2(1.0, float(iseg + 1) * 0.25)],
				]:
					for vi: int in range(3):
						st_cr.set_normal(Vector3.UP)
						st_cr.set_uv(tri[3 + vi] as Vector2)
						st_cr.add_vertex(tri[vi] as Vector3)
			var cr_mi := MeshInstance3D.new()
			cr_mi.name = "RavineCobbleStreamWater"
			cr_mi.mesh = st_cr.commit()
			cr_mi.material_override = _water_mats[0]
			lf_root.add_child(cr_mi)

		# 4 sculpted `coal = 219` coal-seam & ironstone-caprock ravine ledges matching upstream `coalLedges`!
		for idx: int in range(4):
			var specs: Array[Array] = [
				[-45.0, -10.5, 9.5, 2.6, 3.4, 0.12],
				[28.0, -11.2, 11.0, 3.0, 3.8, -0.08],
				[96.0, -10.0, 8.8, 2.4, 3.2, 0.15],
				[-118.0, 11.5, 9.2, 2.5, 3.2, -0.10],
			]
			var sp: Array = specs[idx]
			var zz := float(sp[0])
			var ax := 28.0 * sin(zz * 0.0036 + 0.4) + 12.0 * cos(zz * 0.0085 - 0.7)
			var lx := ax + float(sp[1])
			var ly := float(sampler.call("terrain_h", lx, zz))
			var ly_min := WrLandformsAndCulture._min_footprint_terrain_y(sampler, lx, zz, maxf(float(sp[3]), float(sp[4])) * 0.60)
			var drop_l := maxf(0.0, ly - ly_min)
			var coal_mi := MeshInstance3D.new()
			coal_mi.name = "RavineCoalSeamLedge_%d" % idx
			coal_mi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(float(sp[3]), float(sp[2]) * 0.28 + drop_l, float(sp[4])), 0.10, _mats["coal"], 311 + idx, 16, 10)
			coal_mi.position = Vector3(lx, ly_min - 0.55, zz)
			coal_mi.rotation.y = float(sp[5])
			lf_root.add_child(coal_mi)

			var cap_mi := MeshInstance3D.new()
			cap_mi.name = "RavineIronstoneCaprock_%d" % idx
			cap_mi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(float(sp[3]) * 1.08, 1.15, float(sp[4]) * 1.06), 0.12, _mats["ironstone"], 331 + idx, 16, 10)
			cap_mi.position = Vector3(lx, ly + float(sp[2]) * 0.18, zz)
			cap_mi.rotation.y = float(sp[5])
			lf_root.add_child(cap_mi)

	elif station_id == "cloaktor":
		# Smooth elliptical water disc brimming inside the `+205.2 m` summit granite gnamma storm-tarn bowl `(58, 18)`!
		if not _water_mats.is_empty():
			var tarn_mi := MeshInstance3D.new()
			tarn_mi.name = "GnammaStormTarnWater"
			tarn_mi.mesh = WrLandformsAndCulture._build_disc_mesh(1.0, 36, _water_mats[0])
			tarn_mi.scale = Vector3(14.8, 1.0, 11.8)
			tarn_mi.position = Vector3(58.0, 205.22, 18.0)
			lf_root.add_child(tarn_mi)

		# `+156 m` Sea-Mist Cloud-Belt encircling below `cloaktor`'s `+204.2 m` gnamma tarn & `+232.2 m` summit!
		var cloud_ring := Node3D.new()
		cloud_ring.name = "CloakTorSeaMistCloudBelt"
		lf_root.add_child(cloud_ring)
		var qm := QuadMesh.new()
		qm.size = Vector2(185.0, 185.0)
		qm.material = _mats["cloud_belt"]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = qm
		mm.instance_count = 28
		for ci: int in range(28):
			var ca := float(ci) / 28.0 * TAU
			var cr := 255.0 + 38.0 * sin(float(ci) * 2.3)
			var cy := 142.0 + 8.0 * cos(float(ci) * 1.7)
			var xf := Transform3D(Basis(Vector3.UP, ca) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(cos(ca) * cr, cy, sin(ca) * cr))
			mm.set_instance_transform(ci, xf)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "CloudSeaMistDecks"
		mmi.multimesh = mm
		cloud_ring.add_child(mmi)


func _populate_flora_and_epiphytes(station_id: String, sampler: RefCounted) -> void:
	var fl_root := Node3D.new()
	fl_root.name = "ShroudhillsSuperEpiphyteFlora"
	_sh_root.add_child(fl_root)

	var site_meta: Dictionary = KShroudhillsPhys.SITES.get(station_id, KShroudhillsPhys.SITES["cove"])
	var elev_off := 1052.0 if station_id == "cloaktor" else float(site_meta.get("elevM", 50.0))
	var seed_base := 5101 if station_id == "cove" else (5202 if station_id == "canopy" else 5303)
	var st_rng := KRand.Stream.new(seed_base)

	var xforms_by_key: Dictionary = {}
	var lens_xforms: Array[Transform3D] = []
	var bough_anchors: Array[Dictionary] = []
	var next_anchor_id := 1
	var next_tree_id := 1

	var push_inst := func(sp: String, st_i: int, xf: Transform3D, tor_val: float, path_val: float) -> void:
		var k := "%s:%d" % [sp, st_i]
		if not xforms_by_key.has(k):
			xforms_by_key[k] = []
		(xforms_by_key[k] as Array).append(xf)
		placed_flora.append({
			"species": sp,
			"stage": st_i,
			"pos": xf.origin,
			"tor": tor_val,
			"path": path_val,
		})

	# A. `cove`-ONLY Littoral Strand Palms, Pandan & Hibiscus (`> 0` on `cove`, STRICTLY `0` on `canopy` & `cloaktor`!)
	if station_id == "cove":
		for li: int in range(180):
			var lx := st_rng.range_f(-220.0, 220.0)
			var lz := st_rng.range_f(-220.0, 120.0)
			var ly := float(sampler.call("terrain_h", lx, lz))
			var lw := float(sampler.call("water_h", lx, lz))
			if lw > -1e8:
				continue
			var p_sh := _path_share_at(station_id, lx, lz)
			var slp := absf(float(sampler.call("terrain_h", lx + 2.0, lz)) - float(sampler.call("terrain_h", lx - 2.0, lz))) * 0.25
			var coast_k := 1.0 - smoothstep(0.0, 45.0, ly)
			var ok := KShroudhillsPhys.cove_strand_palm_ok({
				"coast": coast_k,
				"elevASL": elev_off + ly,
				"y": ly,
				"seaLevel": 0.0,
				"tor": 0.0,
				"granite": 0.20,
				"path": p_sh,
				"slope": slp,
			})
			if not ok or Vector2(lx - 70.0, lz + 40.0).length() < 16.0:
				continue
			var sp_l: String = ShFloraAndEpiphytes.COVE_ONLY_LITTORAL[li % 3]
			var st_l := clampi(2 + (li % 3), 0, 4) if li >= 5 else li
			push_inst.call(sp_l, st_l, Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(lx, ly - 0.08, lz)), 0.0, p_sh)

	# B. Cloud-Forest Host Canopy (`0` where `tor > 0.45`!) + Bough Anchors + Bole `Drum-Galls` + `Sister-Cup` Sky-Ponds!
	var n_tries := 460 if station_id == "canopy" else 340
	for ti: int in range(n_tries):
		var tx: float
		var tz: float
		if station_id == "canopy" and ti < 150:
			# Concentrate paired gallery boles along both ravine shoulders (`6..20 m` from axis, clear of safe footpath!)
			# so overhead `6..16.5 m` Root-Hammock catenary bridges vault right across the ravine!
			tz = st_rng.range_f(-260.0, 260.0)
			var ax_r := 28.0 * sin(tz * 0.0036 + 0.4) + 12.0 * cos(tz * 0.0085 - 0.7)
			var side_r := -1.0 if (ti % 2 == 0) else 1.0
			tx = ax_r + side_r * st_rng.range_f(5.5, 16.5)
		else:
			tx = st_rng.range_f(-300.0, 300.0)
			tz = st_rng.range_f(-300.0, 300.0)

		var ty := float(sampler.call("terrain_h", tx, tz))
		var tw := float(sampler.call("water_h", tx, tz))
		if ty < maxf(1.8, tw + 0.55):
			continue
		if station_id == "canopy":
			var ax_chk := 28.0 * sin(tz * 0.0036 + 0.4) + 12.0 * cos(tz * 0.0085 - 0.7)
			if absf(tx - ax_chk) < 5.2:
				continue # Keep cobble creek channel clear of tree trunks!
		var tor_v := tor_share_at(station_id, ty)
		if tor_v > 0.45:
			continue # STRICT LAW: Treeless above `tor > 0.45` on `cloaktor`!
		var path_v := _path_share_at(station_id, tx, tz)
		if path_v > 0.22:
			continue
		if station_id == "cove" and Vector2(tx - 70.0, tz + 40.0).length() < 18.0:
			continue

		var sp_t: String = ShFloraAndEpiphytes.HOST_TREES[int(floor(st_rng.next() * 4.0))]
		var st_t := clampi(3 + int(floor(st_rng.next() * 2.0)) if st_rng.next() < 0.80 else int(floor(st_rng.next() * 3.0)), 0, 4)
		var sc_j := lerpf(0.92, 1.12, st_rng.next())
		var yaw_t := st_rng.next() * TAU
		push_inst.call(sp_t, st_t, Transform3D(Basis(Vector3.UP, yaw_t).scaled(Vector3.ONE * sc_j), Vector3(tx, ty - 0.10, tz)), tor_v, path_v)

		var cur_tree_id := next_tree_id
		next_tree_id += 1
		var sc_eff := ShFloraAndEpiphytes.STAGE_SCALES[st_t] * sc_j

		if sp_t != "shroudnikau" and st_t >= 3:
			# Register 2 bough anchors per climax tree for `KShroudhillsPhys.pair_hammocks`!
			for bi: int in range(2):
				var ba := yaw_t + float(bi) * PI + 0.4
				var b_pos := Vector3(tx + cos(ba) * 1.75 * sc_eff, ty + (7.6 + float(bi) * 1.4) * sc_eff, tz + sin(ba) * 1.75 * sc_eff)
				bough_anchors.append({"id": next_anchor_id, "treeId": cur_tree_id, "pos": b_pos})
				next_anchor_id += 1

			# Paired `shroud_sister_cups` Cistern Sky-Pond + elevated rainwater lenses welded snug into trunk fork (`0` floating epiphytes!)
			if cur_tree_id % 2 == 0:
				var cup_st := clampi(st_t - 1, 1, 4)
				var cup_sc := ShFloraAndEpiphytes.STAGE_SCALES[cup_st]
				var ca := yaw_t + 1.1
				var cup_p := Vector3(tx + cos(ca) * 0.38 * sc_eff, ty + 6.4 * sc_eff, tz + sin(ca) * 0.38 * sc_eff)
				var cyaw := st_rng.next() * TAU
				push_inst.call("shroud_sister_cups", cup_st, Transform3D(Basis(Vector3.UP, cyaw), cup_p), tor_v, path_v)
				var cup_r := 0.44 * cup_sc
				var sep := cup_r * 1.08
				var cb := Basis(Vector3.UP, cyaw)
				for s_side: float in [-1.0, 1.0]:
					var lp := cup_p + cb * Vector3(s_side * sep, 0.27 * cup_sc, 0.0)
					lens_xforms.append(Transform3D(Basis().scaled(Vector3(cup_r * 0.84, 1.0, cup_r * 0.84)), lp))
					sister_cup_lenses.append(lp)

			# Bole `shroud_drum_gall` + saltpeter crust: STRICTLY `path <= 0.18` at BOTH trunk & gall AND `>= 14.5 m` off safe footpath!
			if cur_tree_id % 3 == 0:
				var ga := st_rng.next() * TAU
				var gx := tx + cos(ga) * 0.42 * sc_eff
				var gz := tz + sin(ga) * 0.42 * sc_eff
				var gall_path := _path_share_at(station_id, gx, gz)
				var safe_clear := true
				if station_id == "canopy":
					var ax_g := 28.0 * sin(gz * 0.0036 + 0.4) + 12.0 * cos(gz * 0.0085 - 0.7)
					var px_g := ax_g + 23.0 + 3.5 * sin(gz * 0.009)
					safe_clear = absf(gx - px_g) >= 14.5
				if path_v <= 0.18 and gall_path <= 0.18 and tor_v <= 0.45 and safe_clear:
					var g_st := clampi(st_t - 1, 1, 4)
					var g_sc := ShFloraAndEpiphytes.STAGE_SCALES[g_st]
					var gp := Vector3(gx, ty + 0.72 * g_sc, gz)
					push_inst.call("shroud_drum_gall", g_st, Transform3D(Basis(Vector3.UP, -ga), gp), tor_v, gall_path)
					drum_galls.append({"pos": gp, "tree_id": cur_tree_id})

			# Bole-climbing `kiekievine`
			if cur_tree_id % 4 == 0:
				push_inst.call("kiekievine", clampi(st_t - 1, 1, 4), Transform3D(Basis(Vector3.UP, yaw_t), Vector3(tx, ty + 1.4, tz)), tor_v, path_v)

	# C. Solve & Build 3D Parabolic-Catenary `shroud_rata_bridge` `Root-Hammocks` + Suspended Epiphytes (`crimsonorchid`, `canopyberry`, `shroudlichen`)!
	hammock_spans = KShroudhillsPhys.pair_hammocks(bough_anchors, {"minSpan": 5.8, "maxSpan": 22.0, "maxDy": 7.5, "maxDegree": 3, "seed": seed_base + 77})
	if not hammock_spans.is_empty():
		var hm_mi := MeshInstance3D.new()
		hm_mi.name = "CatenaryRootHammockSkyTurfBridges"
		hm_mi.mesh = ShFloraAndEpiphytes.build_catenary_hammock_mesh(hammock_spans, _mats)
		fl_root.add_child(hm_mi)
		for sp_idx: int in range(hammock_spans.size()):
			var sp_rec := hammock_spans[sp_idx]
			var mid_rec := sp_rec["mid"] as Dictionary
			var mp: Vector3 = mid_rec["pos"]
			placed_flora.append({"species": "shroud_rata_bridge", "stage": 4, "pos": mp, "tor": 0.0, "path": 0.0})
			var pts_s: Array = sp_rec["pts"]
			for k_ep: int in [2, 4, 6]:
				if k_ep >= pts_s.size():
					continue
				var pr := pts_s[k_ep] as Dictionary
				var ep_p: Vector3 = pr["pos"]
				var th_p := float(pr["thick"])
				var ep_sp := "crimsonorchid" if ((sp_idx + k_ep) % 2 == 0) else "canopyberry"
				push_inst.call(ep_sp, (sp_idx + k_ep) % 5, Transform3D(Basis(Vector3.UP, float(k_ep) * 1.3), ep_p + Vector3(0.0, th_p * 0.48, 0.0)), 0.0, 0.0)
				push_inst.call("shroudlichen", (sp_idx + k_ep) % 5, Transform3D(Basis(Vector3.UP, float(sp_idx)), ep_p - Vector3(0.0, th_p * 0.25, 0.0)), 0.0, 0.0)

	# D. Safe-Trail Shoulder Aromatic `shroud_myrtle_smudge` + Ravine Ferns (`shroud_tree_fern`, `ravineblechnum`, `giantleaf`)
	for si: int in range(44):
		var zz_m := lerpf(-220.0, 220.0, float(si) / 43.0)
		var mx := 82.0 + float(si) * 2.2
		if station_id == "canopy":
			var ax_m := 28.0 * sin(zz_m * 0.0036 + 0.4) + 12.0 * cos(zz_m * 0.0085 - 0.7)
			mx = ax_m + 23.0 + 3.5 * sin(zz_m * 0.009) + (3.2 if si % 2 == 0 else -3.2)
		elif station_id == "cloaktor":
			mx = lerpf(-185.0, -34.0, float(si) / 43.0) + (2.8 if si % 2 == 0 else -2.8)
			zz_m = lerpf(126.0, 22.0, float(si) / 43.0)
		var my := float(sampler.call("terrain_h", mx, zz_m))
		if tor_share_at(station_id, my) <= 0.45:
			push_inst.call("shroud_myrtle_smudge", si % 5, Transform3D(Basis(Vector3.UP, float(si) * 1.7), Vector3(mx, my - 0.05, zz_m)), 0.0, 0.28)

	for fi: int in range(190):
		var fx := st_rng.range_f(-270.0, 270.0)
		var fz := st_rng.range_f(-270.0, 270.0)
		if station_id == "canopy":
			var ax_f := 28.0 * sin(fz * 0.0036 + 0.4) + 12.0 * cos(fz * 0.0085 - 0.7)
			if absf(fx - ax_f) < 5.0:
				continue
		var fy := float(sampler.call("terrain_h", fx, fz))
		var fw := float(sampler.call("water_h", fx, fz))
		if fy < maxf(0.5, fw + 0.15) or tor_share_at(station_id, fy) > 0.42 or _path_share_at(station_id, fx, fz) > 0.25:
			continue
		var f_sp: String = ["shroud_tree_fern", "ravineblechnum", "giantleaf"][fi % 3]
		push_inst.call(f_sp, fi % 5, Transform3D(Basis(Vector3.UP, st_rng.next() * TAU), Vector3(fx, fy - 0.04, fz)), 0.0, 0.0)

	# E. `cloaktor` Treeless Granite Dome Lithophyte Cloaks (`tor > 0.45`: FBM-banded scarlet/saffron/silver tapestries!)
	if station_id == "cloaktor":
		for ci2: int in range(1180):
			var cx: float
			var cz: float
			if ci2 < 260:
				# Dense foreground scarlet/saffron lithophyte cloak clusters around summit crown & gnamma tarn rim!
				var ctr_c := Vector2(0.0, 0.0) if (ci2 % 2 == 0) else Vector2(58.0, 18.0)
				var ca_c := st_rng.next() * TAU
				var cr_c := st_rng.range_f(11.5, 56.0)
				cx = ctr_c.x + cos(ca_c) * cr_c
				cz = ctr_c.y + sin(ca_c) * cr_c
			else:
				cx = st_rng.range_f(-245.0, 245.0)
				cz = st_rng.range_f(-245.0, 245.0)
			var cy := float(sampler.call("terrain_h", cx, cz))
			var cw := float(sampler.call("water_h", cx, cz))
			var tv := tor_share_at(station_id, cy)
			if tv <= 0.45 or cw > cy - 0.12 or Vector2(cx, cz).length() < 9.8 or _path_share_at(station_id, cx, cz) > 0.25:
				continue
			var d_tarn := Vector2((cx - 58.0) / 15.2, (cz - 18.0) / 12.2).length()
			if d_tarn < 1.04:
				continue # Keep gnamma storm-tarn water open!
			var cloak_fbm := KRand.fbm(cx * 0.028 + 2.1, 0.5, cz * 0.028 - 1.4, 2, 733)
			var c_sp := "torcushion"
			if d_tarn < 1.35:
				c_sp = "torbutterwort" if (ci2 % 2 == 0) else "shroud_cloak_bromeliad"
			elif cloak_fbm > 0.48:
				c_sp = "shroud_cloak_bromeliad"
			elif cloak_fbm > 0.36:
				c_sp = "saffroncloak"
			elif ci2 % 5 == 0:
				c_sp = "shroud_dew_strand"
			var sc_cl := 1.45 if ci2 < 260 else 1.12
			var st_cl := (3 + (ci2 % 2)) if ci2 < 260 else (ci2 % 5)
			push_inst.call(c_sp, st_cl, Transform3D(Basis(Vector3.UP, st_rng.next() * TAU).scaled(Vector3.ONE * sc_cl), Vector3(cx, cy - 0.03, cz)), tv, 0.0)

	# Commit MultiMeshes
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
		for idx2: int in range(xfs.size()):
			mm.set_instance_transform(idx2, xfs[idx2] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "MM_%s_S%d" % [sp_nm, st_nm]
		mmi.multimesh = mm
		fl_root.add_child(mmi)

	if not lens_xforms.is_empty():
		var cyl := CylinderMesh.new()
		cyl.top_radius = 1.0
		cyl.bottom_radius = 0.92
		cyl.height = 0.035
		cyl.radial_segments = 14
		cyl.material = _mats["sky_pond_lens"]
		var lmm := MultiMesh.new()
		lmm.transform_format = MultiMesh.TRANSFORM_3D
		lmm.mesh = cyl
		lmm.instance_count = lens_xforms.size()
		for li3: int in range(lens_xforms.size()):
			lmm.set_instance_transform(li3, lens_xforms[li3])
		var lmmi := MultiMeshInstance3D.new()
		lmmi.name = "SisterCupElevatedSkyPondLenses"
		lmmi.multimesh = lmm
		fl_root.add_child(lmmi)


func _register_hazards(station_id: String, host: Node) -> void:
	_active_hazard_world = host.get("hazard_world") if host != null else null
	if _active_hazard_world == null:
		return
	var hz_set: Variant = _active_hazard_world.get("hazards")
	if hz_set == null or not hz_set.has_method("add"):
		return

	# Register `acid` (`corrode` formic-acid spray) & `hunter` (Shroud-Ant soldier phalanx) strictly around off-trail Drum-Galls
	# (`radius = 8.0 m` while galls sit `>= 14.5 m` from the safe Smudge-Myrtle granite footpath -> `dose == 0.0` on trail!)
	var max_hz := mini(10, drum_galls.size())
	for gi: int in range(max_hz):
		var gp: Vector3 = (drum_galls[gi] as Dictionary)["pos"]
		var hid_c := "sh:%s:gall_acid:%d" % [station_id, gi]
		hz_set.call("add", KHazard.record(hid_c, [gp.x, gp.y, gp.z], {
			"kind": "acid",
			"effect": "corrode",
			"danger": 0.72,
			"dose": 0.46,
			"falloff": "smooth",
			"tell": {"colour": "#c86828", "sign": "6 Hz mandible rattle & formic-acid spray of Khroma-Mira Shroud-Ant Drum-Gall"},
			"shape": {"type": "cyl", "r": 8.0, "y0": -4.0, "y1": 4.5},
		}))
		_hazard_ids.append(hid_c)

		if gi < 4:
			var hid_h := "sh:%s:gall_phalanx:%d" % [station_id, gi]
			hz_set.call("add", KHazard.record(hid_h, [gp.x, gp.y, gp.z], {
				"kind": "hunter",
				"effect": "bleed",
				"danger": 0.80,
				"dose": 0.52,
				"falloff": "smooth",
				"tell": {"colour": "#a83818", "sign": "42 cm Shroud-Ant soldier phalanx territory"},
				"shape": {"type": "cyl", "r": 6.5, "y0": -4.0, "y1": 4.0},
			}))
			_hazard_ids.append(hid_h)


func set_shroud_ant_mode(mode_name: String) -> void:
	if _fauna != null:
		_fauna.set_ant_mode(mode_name)


func get_shroud_ant_mode() -> String:
	return _fauna.ant_mode if _fauna != null else "peaceful"


func get_fauna_driver() -> RefCounted:
	return _fauna


func apply_station(world_root: Node3D, station_id: String, sampler: RefCounted, host: Node) -> Dictionary:
	clear_pass()
	_ensure_assets()
	_active_station = station_id
	_active_sampler = sampler

	_bind_ground_and_water(world_root, station_id)
	_build_station_landforms(station_id, sampler)
	_populate_flora_and_epiphytes(station_id, sampler)
	var fw_stats: Dictionary = _fauna.populate_fauna_and_works(
		_sh_root, station_id, sampler, hammock_spans, drum_galls, sister_cup_lenses, _yonni_protos, _mats, _trade_cache
	)
	placed_trade_goods = fw_stats.get("trade_goods", [])
	_register_hazards(station_id, host)

	var stg_arr := [0, 0, 0, 0, 0]
	for fl_rec: Dictionary in placed_flora:
		var si := clampi(int(fl_rec.get("stage", 0)), 0, 4)
		stg_arr[si] = int(stg_arr[si]) + 1

	last_stats = {
		"biome": "shroudhills",
		"station": station_id,
		"total_flora": placed_flora.size(),
		"flora_instances": placed_flora.size(),
		"stages": stg_arr,
		"hammock_spans": hammock_spans.size(),
		"drum_galls": drum_galls.size(),
		"sky_pond_lenses": sister_cup_lenses.size(),
		"fauna_instances": int(fw_stats.get("fauna_count", 0)),
		"trade_goods": placed_trade_goods.size(),
		"hazards": _hazard_ids.size(),
	}
	return last_stats


func _process(delta: float) -> void:
	if _active_station.is_empty():
		return
	_clock += delta
	if _fauna != null:
		_fauna.tick_fauna(delta, _clock)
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
