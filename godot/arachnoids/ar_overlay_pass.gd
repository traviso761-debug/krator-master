extends Node3D
## Cross-Biome Arachnoid Volcano-Tectonic Dike Boxwork & 0.75 g Catenary Bridge-Web Overlay Pass
## (`godot/arachnoids/ar_overlay_pass.gd`).
##
## Runs AFTER the host biome's regional pass (preserving 100% of host terrain shader, flora, and buildings!)
## on all volcano-tectonic radial-dike / ring-fracture overlap stations around Korona & Outer Wall:
##   - `korona/silkhead`, `korona/trench`, `korona/gorge`, `korona/hoar`
##   - `geyser/corona`
##   - `neouterwall/badlands`
##   - `tiers/lip`
##   - Or on ANY non-`arachnoids` host station when `OS.get_environment("KRATOR_AR_OVERLAY") == "1"` or `force_overlay == true`!
##
## Injects:
##   1. 8-point-seated horizontal-columnar `arch-rift-basalt` & glassy `vitrophyre` dike fins with brick-red `bole` contact aprons.
##   2. Altitude-zoned dike-crevice lithophytes (`dikeclaw` & `vitrophyrelipfern` on warm/temperate stations;
##      `frostcushion` & wind-sheared `rimkrummholz` on sub-zero `ET` rims like `korona/hoar` & `neouterwall/badlands`).
##   3. Frost-free `0.75 g` catenary `bridgeweb` suspension spans (`0.000 m` wall gap!) + patrolling `Tsēk-Mā` `bridgearachnid`
##      weavers (strictly suppressed on cold `ET` stations!).
##   4. Hām whistle-contour carved basalt dike markers + `webtrap` `KHazardWorld` snares (`0` English Label3Ds, `0` glow!).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const ArFloraAndWebs := preload("res://arachnoids/ar_flora_and_webs.gd")
const ArFauna := preload("res://arachnoids/ar_fauna.gd")

# Canonical volcano-tectonic radial-dike & ring-graben overlap stations:
# `{ "biome/station": {"asl_m": float, "frost01": float, "azimuth": float, "dike_count": int, "allow_webs": bool} }`
const OVERLAP_STATIONS: Dictionary = {
	"korona/silkhead":      {"asl_m": 1380.0, "frost01": 0.0,  "azimuth": 0.42,  "dike_count": 6, "allow_webs": true},
	"korona/trench":        {"asl_m": 920.0,  "frost01": 0.0,  "azimuth": -0.35, "dike_count": 7, "allow_webs": true},
	"korona/gorge":         {"asl_m": 780.0,  "frost01": 0.0,  "azimuth": 0.58,  "dike_count": 6, "allow_webs": true},
	"korona/hoar":          {"asl_m": 4250.0, "frost01": 0.88, "azimuth": 0.24,  "dike_count": 7, "allow_webs": false},
	"geyser/corona":        {"asl_m": 840.0,  "frost01": 0.0,  "azimuth": -0.48, "dike_count": 6, "allow_webs": true},
	"neouterwall/badlands": {"asl_m": 4784.0, "frost01": 0.90, "azimuth": 1.12,  "dike_count": 8, "allow_webs": false},
	"tiers/lip":            {"asl_m": 1180.0, "frost01": 0.0,  "azimuth": 0.72,  "dike_count": 6, "allow_webs": true},
}

var force_overlay: bool = false

var _ov_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _flora_protos: Dictionary = {}
var _fauna: RefCounted = null
var _active_key: String = ""
var _active_sampler: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


static func handles_station(biome_id: String, station_id: String, p_force: bool = false) -> bool:
	if biome_id == "arachnoids":
		return false
	if p_force or OS.get_environment("KRATOR_AR_OVERLAY") == "1":
		return true
	return OVERLAP_STATIONS.has(biome_id + "/" + station_id)


func _ready() -> void:
	_ov_root = Node3D.new()
	_ov_root.name = "ArachnoidCrossBiomeOverlayRoot"
	add_child(_ov_root)
	set_process(true)


func _tex(abs_path: String, _kind: String = "albedo") -> Texture2D:
	return KitPbrHydrator.load_tex_cached(abs_path, _tex_cache)


func clear_pass() -> void:
	if _active_hazard_world != null:
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("remove"):
			for hid: String in _hazard_ids:
				hz_set.call("remove", hid)
	_hazard_ids.clear()
	if _fauna != null:
		_fauna.clear_all()
	if _ov_root != null:
		for ch: Node in _ov_root.get_children():
			_ov_root.remove_child(ch)
			ch.free()
	_active_key = ""
	_active_sampler = null
	_active_hazard_world = null


func _ensure_assets() -> void:
	if _assets_ready:
		return
	_assets_ready = true
	var repo := KitPbrHydrator.repo_root()
	var lib := repo + "/core/materials/library/"
	var tf := Callable(self, "_tex")

	_mats["basalt_col"] = OhSereneFauna.make_pbr(lib + "rock.basalt.polygonal", tf, Color(0.32, 0.33, 0.36), 0.84, 0.0, Vector3(0.38, 0.38, 0.38), true)
	_mats["vitrophyre"] = OhSereneFauna.make_pbr(lib + "rock.basalt.flowbanded", tf, Color(0.11, 0.12, 0.14), 0.54, 0.04, Vector3(0.45, 0.45, 0.45), true)
	_mats["red_bole"] = OhSereneFauna.make_pbr(lib + "rock.laterite", tf, Color(0.62, 0.24, 0.16), 0.88, 0.0, Vector3(0.44, 0.44, 0.44), true)
	_mats["golden_silk"] = OhSereneFauna.make_pbr(lib + "cloth.silk", tf, Color(0.86, 0.72, 0.36), 0.62, 0.08, Vector3(2.2, 2.2, 2.2), false)
	(_mats["golden_silk"] as StandardMaterial3D).vertex_color_use_as_albedo = true
	_mats["hum_carving"] = OhSereneFauna.make_pbr(lib + "bark.carved", tf, Color(0.42, 0.43, 0.45), 0.82, 0.0, Vector3(0.75, 0.75, 0.75), true)

	var fl_m := StandardMaterial3D.new()
	fl_m.vertex_color_use_as_albedo = true
	fl_m.roughness = 0.86
	fl_m.metallic = 0.0
	fl_m.metallic_specular = 0.11
	fl_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	fl_m.emission_enabled = false
	fl_m.clearcoat_enabled = false
	_mats["flora_vcol"] = fl_m

	for mk: String in _mats.keys():
		if _mats[mk] is StandardMaterial3D:
			var sm := _mats[mk] as StandardMaterial3D
			sm.emission_enabled = false
			sm.clearcoat_enabled = false
			if sm.metallic < 0.1:
				sm.metallic_specular = 0.14

	_flora_protos = ArFloraAndWebs.build_all_flora_prototypes(_mats)
	_fauna = ArFauna.new()
	_fauna.ensure_materials(repo, tf)


func apply_station(
	biome_id: String,
	station_id: String,
	_world_root: Node3D,
	sampler: RefCounted,
	cam: Camera3D,
	hazard_world: Variant = null
) -> Dictionary:
	clear_pass()
	_ensure_assets()
	_active_key = biome_id + "/" + station_id
	_active_sampler = sampler
	_active_hazard_world = hazard_world

	var cfg: Dictionary = OVERLAP_STATIONS.get(_active_key, {
		"asl_m": 1150.0, "frost01": 0.0, "azimuth": 0.38, "dike_count": 6, "allow_webs": true,
	})
	var asl_m := float(cfg["asl_m"])
	var frost01 := float(cfg["frost01"])
	var az := float(cfg["azimuth"])
	var n_dikes := int(cfg["dike_count"])
	var allow_webs := bool(cfg["allow_webs"]) and (frost01 <= 0.01) and (asl_m <= ArFloraAndWebs.WEB_MAX_ASL_M)

	var rng := KRand.Stream.new(0x41524F56 + _active_key.hash())
	var cam_2d := Vector2(cam.global_position.x, cam.global_position.z) if cam != null else Vector2(-48.0, 32.0)
	var dir_2d := Vector2(cos(az), sin(az))
	var perp_2d := Vector2(-dir_2d.y, dir_2d.x)

	var basalt_mat := _mats["basalt_col"] as Material
	var vitro_mat := _mats["vitrophyre"] as Material
	var bole_mat := _mats["red_bole"] as Material
	var silk_mat := _mats["golden_silk"] as Material
	var carve_mat := _mats["hum_carving"] as Material

	# 1. Anchor the overlay radial-dike corridor ~44 m ahead of the camera so wide center-gorge stations
	#    (like `korona/silkhead`) place dry opposing basalt/vitrophyre dike ribs & 0.75 g bridge-webs cleanly in frame!
	var cam_fwd_2d := Vector2(0.75, -0.55).normalized()
	if cam != null:
		var f3 := -cam.global_transform.basis.z
		if Vector2(f3.x, f3.z).length_squared() > 0.01:
			cam_fwd_2d = Vector2(f3.x, f3.z).normalized()
	var cam_right_2d := Vector2(-cam_fwd_2d.y, cam_fwd_2d.x)
	var anchor_center := cam_2d + cam_fwd_2d * 50.0

	var dike_fins := 0
	var left_tops: Array[Vector3] = []
	var right_tops: Array[Vector3] = []
	var litho_xforms: Dictionary = {"dikeclaw": [], "vitrophyrelipfern": [], "frostcushion": [], "rimkrummholz": []}

	for di: int in range(n_dikes):
		var side := -1.0 if (di % 2 == 0) else 1.0
		var along := -28.0 + float(di / 2) * 28.0 + (rng.next() - 0.5) * 4.0
		var p2 := anchor_center + dir_2d * along + perp_2d * (side * 24.0)
		var rel_cam := p2 - cam_2d
		var fwd_d := rel_cam.dot(cam_fwd_2d)
		var lat_d := rel_cam.dot(cam_right_2d)
		# Keep a clean 32 m unobstructed sightline corridor straight down the camera axis!
		if fwd_d < 62.0 and absf(lat_d) < 16.0:
			var push_sgn := -1.0 if (lat_d < 0.0 or (absf(lat_d) < 0.5 and side < 0.0)) else 1.0
			p2 += cam_right_2d * (push_sgn * (17.5 - absf(lat_d)))
		if p2.distance_to(cam_2d) < 20.0:
			p2 += cam_fwd_2d * 20.0
		var gy := float(sampler.call("terrain_h", p2.x, p2.y))
		var wy := float(sampler.call("water_h", p2.x, p2.y))
		# Step toward dry rim rock if a river/tarn sits under `p2` (keeping pair span within `32..88 m`!)
		for _step_try: int in range(8):
			if wy <= gy + 0.25:
				break
			p2 -= cam_fwd_2d * 7.5
			gy = float(sampler.call("terrain_h", p2.x, p2.y))
			wy = float(sampler.call("water_h", p2.x, p2.y))
		if wy > gy + 0.45:
			continue

		# 8-point ground sample so the dike rib & red-bole contact apron seat deeply (`0` floating rock!)
		var min_y := gy
		for ki: int in range(8):
			var ka := float(ki) * TAU / 8.0
			min_y = minf(min_y, float(sampler.call("terrain_h", p2.x + cos(ka) * 4.5, p2.y + sin(ka) * 4.5)))
		var sink_y := min_y - 1.8
		var fin_h := (15.5 + 4.5 * rng.next()) + (gy - min_y)

		var is_vitro := (frost01 > 0.3) or (di % 3 == 0)
		var dmi := MeshInstance3D.new()
		dmi.name = "ArOverlayDikeRib_%d" % di
		dmi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(3.8, fin_h, 13.5), 0.14, vitro_mat if is_vitro else basalt_mat, 2100 + di * 17, 16, 10)
		dmi.material_override = vitro_mat if is_vitro else basalt_mat
		dmi.position = Vector3(p2.x, sink_y, p2.y)
		dmi.rotation.y = atan2(dir_2d.x, dir_2d.y) + (rng.next() - 0.5) * 0.08
		_ov_root.add_child(dmi)

		# Baked brick-red contact bole collar apron at dike foot!
		var bole_mi := MeshInstance3D.new()
		bole_mi.name = "ArOverlayBoleContactApron_%d" % di
		bole_mi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(6.2, 2.2 + (gy - min_y), 15.2), 0.12, bole_mat, 2200 + di, 12, 8)
		bole_mi.material_override = bole_mat
		bole_mi.position = Vector3(p2.x, sink_y, p2.y)
		bole_mi.rotation.y = dmi.rotation.y
		_ov_root.add_child(bole_mi)

		var crest := Vector3(p2.x, sink_y + fin_h - 1.6, p2.y)
		if side < 0.0:
			left_tops.append(crest)
		else:
			right_tops.append(crest)
		dike_fins += 1

		# Crevice lithophytes clustered along dike foot & ledges
		for li: int in range(5):
			var la := float(li) * TAU / 5.0 + rng.next() * 0.4
			var lx := p2.x + cos(la) * 3.4
			var lz := p2.y + sin(la) * 5.2
			var ly := float(sampler.call("terrain_h", lx, lz))
			var lnrm: Vector3 = sampler.call("terrain_normal", lx, lz, 1.5)
			var l_sp := ""
			if frost01 > 0.3:
				l_sp = "frostcushion" if (li % 2 == 0) else "rimkrummholz"
			else:
				l_sp = "dikeclaw" if (li % 2 == 0) else "vitrophyrelipfern"
			(litho_xforms[l_sp] as Array).append(ArFloraAndWebs._grounded_xform(lx, ly - 0.04, lz, lnrm, az, 0.95 + 0.25 * rng.next(), 0.4))

	# Commit overlay dike-crevice lithophyte MultiMeshes
	var litho_total := 0
	for lsp: String in litho_xforms.keys():
		var larr: Array = litho_xforms[lsp]
		if larr.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = (_flora_protos[lsp] as Array)[3] as Mesh
		mm.instance_count = larr.size()
		for ii: int in range(larr.size()):
			mm.set_instance_transform(ii, larr[ii] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "ArOverlayLithophyte_" + lsp
		mmi.multimesh = mm
		_ov_root.add_child(mmi)
		litho_total += larr.size()

	# 2. Frost-free `0.75 g` Catenary Bridge-Webs + Patrolling Tsēk-Mā `bridgearachnid` Weavers!
	var web_specs: Array[Dictionary] = []
	var spiders_placed := 0
	if allow_webs:
		var pairs := mini(left_tops.size(), right_tops.size())
		for pi: int in range(mini(2, pairs)):
			var wa := left_tops[pi]
			var wb := right_tops[pi]
			var mid_2d := Vector2(0.5 * (wa.x + wb.x), 0.5 * (wa.z + wb.z))
			var mid_ground := maxf(float(sampler.call("terrain_h", mid_2d.x, mid_2d.y)), float(sampler.call("water_h", mid_2d.x, mid_2d.y)))
			# Ensure >= 13.5 m clearance above corridor floor/water
			if minf(wa.y, wb.y) < mid_ground + 15.5:
				var boost := (mid_ground + 16.0) - minf(wa.y, wb.y)
				wa.y += boost
				wb.y += boost
				ArFloraAndWebs._ensure_basalt_web_buttress(_ov_root, Vector2(wa.x, wa.z), wa.y, sampler, basalt_mat, 90 + pi * 2)
				ArFloraAndWebs._ensure_basalt_web_buttress(_ov_root, Vector2(wb.x, wb.z), wb.y, sampler, basalt_mat, 91 + pi * 2)
			var wspec := ArFloraAndWebs.solve_catenary_span(wa, wb, asl_m, frost01, mid_ground)
			if bool(wspec["valid"]):
				ArFloraAndWebs.build_catenary_bridgeweb(_ov_root, "ArOverlayCatenaryBridgeWeb_%d" % pi, wspec, silk_mat)
				web_specs.append(wspec)
				for si: int in range(2):
					var sp_n: Node3D = _fauna.build_tsek_ma_spider(1.08)
					var u0 := 0.34 + 0.32 * float(si)
					sp_n.position = wa.lerp(wb, u0) - Vector3(0.0, float(wspec["sag_m"]) * 0.85, 0.0)
					sp_n.rotation.y = atan2(wb.x - wa.x, wb.z - wa.z)
					_ov_root.add_child(sp_n)
					_fauna._reg("bridgearachnid", sp_n, sp_n.position, float(pi * 2 + si) * 1.5, {"web_a": wa, "web_b": wb, "sag_m": float(wspec["sag_m"])})
					spiders_placed += 1

	# 3. Hām Whistle-Contour Carved Basalt Dike Boundary Marker (`0` English Label3Ds!)
	if not left_tops.is_empty():
		var m_pt := Vector2(left_tops[0].x + 3.2, left_tops[0].z + 2.8)
		ArFloraAndWebs._spawn_hum_windflute_and_stele(_ov_root, m_pt, sampler, basalt_mat, carve_mat)

	# 4. Register `webtrap` snare hazard when overlay webs are present
	var hz_added := 0
	if not web_specs.is_empty() and hazard_world != null:
		var hz_set: Variant = hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("add"):
			var w0 := web_specs[0]
			var mid_w: Vector3 = (w0["anchor_a"] as Vector3).lerp(w0["anchor_b"] as Vector3, 0.5)
			var hid := "arachnoids_overlay:webtrap_" + biome_id + "_" + station_id
			hz_set.call("add", {"id": hid, "kind": "grab", "effect": "hold", "danger": 0.48, "dose": 0.22, "at": [mid_w.x, mid_w.y - 4.0, mid_w.z], "r": 28.0, "h": 24.0})
			_hazard_ids.append(hid)
			hz_added += 1

	last_stats = {
		"host_key": _active_key,
		"dike_fins_placed": dike_fins,
		"lithophytes_placed": litho_total,
		"overlay_webs_built": web_specs.size(),
		"spiders_placed": spiders_placed,
		"hazards_added": hz_added,
		"frost01": frost01,
	}
	return last_stats


func _process(delta: float) -> void:
	if _ov_root == null or not _ov_root.visible or _active_key == "":
		return
	if _fauna != null:
		_fauna.step(clampf(delta, 0.0, 0.1), _active_sampler)
