extends Node3D
## Cross-Biome Floodlands (`floodzone`) & Megaflood Erratic/Wrack Overlay Pass
## (`godot/scablands/sc_overlay_pass.gd`):
## Attaches onto downstream flood-fan / flood-strait host stations (`nsemiarid/steppe`,
## `nwlowlands/lowlands`, `nwlowlands/margins`, or any station when `force_overlay == true`
## / `--floodlands-overlay=1`):
##   - 6 angular rebar-studded dam-concrete erratic boulders colonized by vivid orange `rebarlichen`
##     (with a 32 m clear camera sightline corridor!)
##   - Giant-current-ripple (`GCR`) flood-cobble gravel bar clusters & `+834 m` `DBF` steel flotsam wrack
##   - 4 6-limbed `colonnade_pika` talus dwellers + `thorn` `KHazardWorld` rebar hazard!

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const ScFloraAndCataracts := preload("res://scablands/sc_flora_and_cataracts.gd")
const ScFauna := preload("res://scablands/sc_fauna.gd")

const HOST_STATIONS: Dictionary = {
	"nsemiarid/steppe": true,
	"nwlowlands/lowlands": true,
	"nwlowlands/margins": true,
}

var force_overlay: bool = false
var _ov_root: Node3D = null
var _assets_ready: bool = false
var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _lichen_proto: Mesh = null
var _fauna: RefCounted = null
var _active_hazard_world: Variant = null
var _hazard_ids: Array[String] = []
var last_stats: Dictionary = {}


static func handles_station(biome_id: String, station_id: String, forced: bool = false) -> bool:
	if biome_id == "scablands":
		return false
	if forced:
		return true
	return HOST_STATIONS.has(biome_id + "/" + station_id)


func _ready() -> void:
	_ov_root = Node3D.new()
	_ov_root.name = "ScOverlayPassRoot"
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

	_mats["concrete_slab"] = OhSereneFauna.make_pbr(lib + "rock.megabreccia", tf, Color(0.60, 0.58, 0.54), 0.86, 0.0, Vector3(0.38, 0.38, 0.38), true)
	_mats["hull_rust"] = OhSereneFauna.make_pbr(lib + "rock.laterite", tf, Color(0.56, 0.25, 0.14), 0.80, 0.24, Vector3(0.48, 0.48, 0.48), true)
	_mats["ti_basalt"] = OhSereneFauna.make_pbr(lib + "rock.basalt.titanium", tf, Color(0.24, 0.25, 0.29), 0.84, 0.0, Vector3(0.32, 0.32, 0.32), true)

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

	_lichen_proto = ScFloraAndCataracts._build_species_stage("rebarlichen", 3, fl_m, fl_m)
	_fauna = ScFauna.new()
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
	var rng := KRand.Stream.new(0x53434F56 + (biome_id + "/" + station_id).hash())

	var erratics_placed := 0
	var gcr_bars := 0
	var flotsam_placed := 0
	var pikas_placed := 0

	# 1. 6 Angular Rebar-Studded Dam-Concrete Erratics Colonized by `rebarlichen` (32 m camera clearance!)
	for _try_i: int in range(44):
		if erratics_placed >= 6:
			break
		var ang := rng.next() * TAU
		var rad := 36.0 + 48.0 * rng.next()
		var ex := cam_xz.x + cos(ang) * rad
		var ez := cam_xz.y + sin(ang) * rad
		if Vector2(ex, ez).distance_to(cam_xz) < 32.0:
			continue
		var py := float(sampler.call("terrain_h", ex, ez))
		if float(sampler.call("water_h", ex, ez)) > py - 0.18:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", ex, ez, 2.0)
		if nrm.y < 0.70:
			continue
		var sz := Vector3(2.3 + 1.5 * rng.next(), 1.5 + 1.1 * rng.next(), 1.9 + 1.3 * rng.next())
		ScFloraAndCataracts.build_concrete_rebar_erratic(
			_ov_root, sampler, ex, ez, sz, rng.next() * TAU,
			_mats["concrete_slab"] as Material, _mats["hull_rust"] as Material,
			_lichen_proto, 900 + erratics_placed, "ScOverlayRebarErratic_%d" % erratics_placed
		)
		erratics_placed += 1

		if pikas_placed < 4:
			var pika := _fauna.call("make_colonnade_pika_instance", "ScOverlayCouleeHexapika_%d" % pikas_placed) as Node3D
			if pika != null:
				var px := ex + 2.4
				var pz := ez + 2.0
				pika.position = Vector3(px, float(sampler.call("terrain_h", px, pz)), pz)
				pika.rotation.y = rng.next() * TAU
				_ov_root.add_child(pika)
				pikas_placed += 1

	# 2. Giant-Current-Ripple (`GCR`) Flood-Cobble Ridges & `+834 m` Steel Flotsam Wrack
	for bi: int in range(8):
		var ba := float(bi) * TAU / 8.0 + 0.28
		var br := 38.0 + float(bi % 3) * 18.0
		var bx := cam_xz.x + cos(ba) * br
		var bz := cam_xz.y + sin(ba) * br
		var by := float(sampler.call("terrain_h", bx, bz))
		if float(sampler.call("water_h", bx, bz)) > by - 0.14:
			continue
		var gcr := MeshInstance3D.new()
		gcr.name = "ScOverlayGcrCobbleBar_%d" % bi
		gcr.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(4.2, 0.75, 1.9), 0.22, _mats["ti_basalt"] as Material, 6911 + bi, 12, 8)
		gcr.position = Vector3(bx, by - 0.24, bz)
		gcr.rotation.y = ba + PI * 0.5
		_ov_root.add_child(gcr)
		gcr_bars += 1

		var wrk := MeshInstance3D.new()
		wrk.name = "ScOverlayFloodWrackSteel_%d" % bi
		wrk.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.35, 0.58, 0.85), 0.08, _mats["hull_rust"] as Material, 6951 + bi, 10, 6)
		var wx := bx + 2.5
		var wz := bz - 1.6
		wrk.position = Vector3(wx, float(sampler.call("terrain_h", wx, wz)) - 0.10, wz)
		wrk.rotation = Vector3(0.14, ba * 1.3, 0.20)
		_ov_root.add_child(wrk)
		flotsam_placed += 1

	# 3. `KHazardWorld` Rusted Rebar `thorn` Hazard
	var hz_added := 0
	if hazard_world != null:
		var hz_set: Variant = hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("add"):
			var hy := float(sampler.call("terrain_h", cam_xz.x + 34.0, cam_xz.y + 22.0))
			var hid := "sc_ov_rebar_thorn_" + biome_id + "_" + station_id
			hz_set.call("add", KHazard.record(hid, [cam_xz.x + 34.0, hy, cam_xz.y + 22.0], {"kind": "thorn", "radius": 28.0, "dose": 0.30}))
			_hazard_ids.append(hid)
			hz_added = 1

	last_stats = {
		"biome": biome_id,
		"station": station_id,
		"erratics_placed": erratics_placed,
		"gcr_bars": gcr_bars,
		"flotsam_placed": flotsam_placed,
		"pikas_placed": pikas_placed,
		"hazards_added": hz_added,
	}
	print("sc_overlay_pass (%s/%s): %d rebar erratics, %d GCR bars, %d wrack steel, %d colonnade_pika, %d hazards" % [
		biome_id, station_id, erratics_placed, gcr_bars, flotsam_placed, pikas_placed, hz_added
	])
	return last_stats
