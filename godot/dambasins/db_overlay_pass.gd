extends Node3D
## Cross-Biome Dam-Basin Lakebed & Stranded-Wreck Overlay Pass (`godot/dambasins/db_overlay_pass.gd`):
## Attaches onto pre-breach lake-floor / recession-margin host stations (`nsemiarid/strandlines`,
## `korona/trench`, `northern-hyperjungle/savanna-edge`, or any station when `force_overlay == true`
## / `--dambasin-overlay=1`):
##   - +640 m white calcite bathtub-ring tufa benches
##   - 3 stranded `DBW` procedural 1K-PBR rusted steel boat hulks draped with `hulkvine` rust gardens
##     (with a 32 m clear camera sightline corridor so hulks never block the hero lens!)
##   - `DBF` rusted steel flotsam drums & cargo containers
##   - 4 6-limbed `rust_crab` scavengers + `caustic-dust` & `thorn` `KHazardWorld` hazards!

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const DbWrecksAndFlora := preload("res://dambasins/db_wrecks_and_flora.gd")
const DbFauna := preload("res://dambasins/db_fauna.gd")

const HOST_STATIONS: Dictionary = {
	"nsemiarid/strandlines": true,
	"korona/trench": true,
	"northern-hyperjungle/savanna-edge": true,
}

var force_overlay: bool = false
var _ov_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _fauna: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


static func handles_station(biome_id: String, station_id: String, forced: bool = false) -> bool:
	if biome_id == "dambasins":
		return false
	if forced:
		return true
	return HOST_STATIONS.has(biome_id + "/" + station_id)


func _ready() -> void:
	_ov_root = Node3D.new()
	_ov_root.name = "DbOverlayPassRoot"
	add_child(_ov_root)


func _tex(abs_path: String, _kind: String = "albedo") -> Texture2D:
	return KitPbrHydrator.load_tex_cached(abs_path, _tex_cache)


func clear_pass() -> void:
	if _active_hazard_world != null:
		var hz_set: Variant = _active_hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("remove"):
			for hid: String in _hazard_ids:
				hz_set.call("remove", hid)
	_hazard_ids.clear()
	if _ov_root != null:
		for ch: Node in _ov_root.get_children():
			_ov_root.remove_child(ch)
			ch.free()
	_active_hazard_world = null
	last_stats = {}


func _ensure_assets() -> void:
	if _assets_ready:
		return
	_assets_ready = true
	var repo := KitPbrHydrator.repo_root()
	var lib := repo + "/core/materials/library/"
	var tf := Callable(self, "_tex")

	_mats["hull_rust"] = OhSereneFauna.make_pbr(lib + "rock.laterite", tf, Color(0.56, 0.25, 0.14), 0.80, 0.24, Vector3(0.48, 0.48, 0.48), true)
	_mats["dark_steel"] = OhSereneFauna.make_pbr(lib + "rock.ironstone.banded", tf, Color(0.32, 0.34, 0.37), 0.64, 0.38, Vector3(0.55, 0.55, 0.55), true)
	_mats["calcite_tufa"] = OhSereneFauna.make_pbr(lib + "rock.gypsum.bedded", tf, Color(0.84, 0.82, 0.76), 0.82, 0.0, Vector3(0.45, 0.45, 0.45), true)

	var fl_m := StandardMaterial3D.new()
	fl_m.vertex_color_use_as_albedo = true
	fl_m.vertex_color_is_srgb = true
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

	_fauna = DbFauna.new()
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
	_active_hazard_world = hazard_world

	var cam_xz := Vector2(cam.global_position.x, cam.global_position.z) if cam != null else Vector2.ZERO
	var rng := KRand.Stream.new(0x44424F56 + (biome_id + "/" + station_id).hash())

	var wrecks_placed := 0
	var calcite_markers := 0
	var flotsam_placed := 0
	var crabs_placed := 0

	# 1. 3 Stranded `DBW` Rusted Steel Boat Hulks with `hulkvine` Rust Gardens (32 m camera clearance!)
	for _try_i: int in range(32):
		if wrecks_placed >= 3:
			break
		var ang := rng.next() * TAU
		var rad := 44.0 + 42.0 * rng.next()
		var wx := cam_xz.x + cos(ang) * rad
		var wz := cam_xz.y + sin(ang) * rad
		if Vector2(wx, wz).distance_to(cam_xz) < 34.0:
			continue
		var py := float(sampler.call("terrain_h", wx, wz))
		if float(sampler.call("water_h", wx, wz)) > py - 0.20:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", wx, wz, 2.0)
		if nrm.y < 0.72:
			continue
		DbWrecksAndFlora.build_rusted_vessel_hulk(
			_ov_root, sampler, wx, wz, rng.next() * TAU, 24.0 + 10.0 * rng.next(),
			(rng.next() - 0.5) * 0.48, 0.03, _mats["hull_rust"] as Material, _mats["dark_steel"] as Material,
			_mats["flora_vcol"] as Material, true, "DbOverlayStrandedHulk_%d" % wrecks_placed
		)
		wrecks_placed += 1

		# Spawn a 6-limbed `rust_crab` scavenger beside each stranded hulk + 1 extra!
		var crab := _fauna.call("make_rust_crab_instance", "DbOverlayRustCrab_%d" % crabs_placed) as Node3D
		if crab != null:
			var cx := wx + 4.5
			var cz := wz + 3.5
			crab.position = Vector3(cx, float(sampler.call("terrain_h", cx, cz)), cz)
			crab.rotation.y = rng.next() * TAU
			_ov_root.add_child(crab)
			crabs_placed += 1

	# 2. +640 m White Calcite Bathtub-Ring Tufa Shelves & `DBF` Rusted Steel Flotsam Drums
	for fi: int in range(10):
		var fa := float(fi) * TAU / 10.0 + 0.35
		var fr := 36.0 + float(fi % 3) * 20.0
		var fx := cam_xz.x + cos(fa) * fr
		var fz := cam_xz.y + sin(fa) * fr
		var fy := float(sampler.call("terrain_h", fx, fz))
		if float(sampler.call("water_h", fx, fz)) > fy - 0.15:
			continue
		var tufa := MeshInstance3D.new()
		tufa.name = "DbOverlayCalciteBathtubShelf_%d" % fi
		tufa.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(3.4, 0.85, 2.1), 0.14, _mats["calcite_tufa"] as Material, 5751 + fi, 12, 8)
		tufa.position = Vector3(fx, fy - 0.25, fz)
		tufa.rotation.y = fa
		_ov_root.add_child(tufa)
		calcite_markers += 1

		var drum := MeshInstance3D.new()
		drum.name = "DbOverlaySteelFlotsam_%d" % fi
		drum.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.15, 0.82, 1.85), 0.08, _mats["hull_rust"] as Material, 5781 + fi, 10, 6)
		var dx := fx + 2.6
		var dz := fz - 1.8
		drum.position = Vector3(dx, float(sampler.call("terrain_h", dx, dz)) - 0.12, dz)
		drum.rotation = Vector3(0.18, fa * 1.4, 0.25)
		_ov_root.add_child(drum)
		flotsam_placed += 1

	# 3. Overlay `KHazardWorld` Hazards (`caustic-dust`, `thorn`)
	var hz_added := 0
	if hazard_world != null:
		var hz_set: Variant = hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("add"):
			var hy := float(sampler.call("terrain_h", cam_xz.x + 28.0, cam_xz.y - 24.0))
			var hid1 := "db_ov_caustic_" + biome_id + "_" + station_id
			hz_set.call("add", KHazard.record(hid1, [cam_xz.x + 28.0, hy, cam_xz.y - 24.0], {"kind": "acid", "radius": 32.0, "dose": 0.35}))
			_hazard_ids.append(hid1)
			var hid2 := "db_ov_thorn_" + biome_id + "_" + station_id
			hz_set.call("add", KHazard.record(hid2, [cam_xz.x - 28.0, hy, cam_xz.y + 24.0], {"kind": "thorn", "radius": 24.0, "dose": 0.30}))
			_hazard_ids.append(hid2)
			hz_added = 2

	last_stats = {
		"biome": biome_id,
		"station": station_id,
		"wrecks_placed": wrecks_placed,
		"calcite_markers": calcite_markers,
		"flotsam_placed": flotsam_placed,
		"crabs_placed": crabs_placed,
		"hazards_added": hz_added,
	}
	return last_stats
