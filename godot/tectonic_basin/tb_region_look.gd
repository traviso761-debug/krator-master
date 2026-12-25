extends Node3D
## SE TECTONIC BASIN REGIONAL GRAPHICAL, GEOLOGICAL, XENO-BIOLOGY, FAUNA & YUNI HOMESTEAD PASS
## (`godot/tectonic_basin/tb_region_look.gd`).
##
## Orchestrates all 18 walkable stations across the three connected SE volcano-tectonic provinces:
##   - `loom-chasms` (6 stations: `loom`, `cradle`, `monocline`, `caelum`, `whiteloom`, `spindle-fan`)
##   - `siphon-pits` (6 stations: `pitfloor`, `terraces`, `scarp`, `arete`, `polynya`, `gjar-siphon-hinge`)
##   - `slabfields`  (6 stations: `foot`, `leaner`, `halves`, `siphon-breach`, `warp-head`, `relay-corridor`)
## Enforces 100% 1K-PBR textured surfaces, 5-stage (`seedling`..`veteran`) alien & introduced Yuni flora,
## articulated endemic hexapods with glossy 3D eyes (`roughness <= 0.03`), embodied Yuni homesteads & hero rigs,
## and sky-coupled atmosphere with strictly zero night-haze glow (`volumetric_fog_emission_energy = 0.0`).

const StationCamps := preload("res://krator/station_camps.gd")
const TbTerrain := preload("res://tectonic_basin/tb_terrain.gd")
const TbFlora := preload("res://tectonic_basin/tb_flora.gd")
const TbFaunaHome := preload("res://tectonic_basin/tb_fauna_and_homesteads.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")

var _tex_cache: Dictionary = {}
var _assets_ready := false
var _flora_protos: Dictionary = {}
var _flora_mats: Dictionary = {}
var _pbr_mats: Dictionary = {}
var _fh: RefCounted = null
var _tb_root: Node3D = null
var _active_biome := ""
var _active_station := ""
var _active_sampler: RefCounted = null
var _inversion_deck: Node3D = null
var last_stats: Dictionary = {}


func _ready() -> void:
	_tb_root = Node3D.new()
	_tb_root.name = "TectonicBasinCohesivePass"
	add_child(_tb_root)
	set_process(true)


func clear_pass() -> void:
	_active_biome = ""
	_active_station = ""
	_active_sampler = null
	_inversion_deck = null
	if _fh != null:
		_fh.call("clear_all")
	if _tb_root != null:
		for ch: Node in _tb_root.get_children():
			_tb_root.remove_child(ch)
			ch.free()
		_tb_root.visible = false
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var env := (sky_v as Object).get("env") as Environment
			env.volumetric_fog_enabled = false
			env.volumetric_fog_emission = Color.BLACK
			env.volumetric_fog_emission_energy = 0.0
			env.fog_aerial_perspective = 0.0


func _process(delta: float) -> void:
	if _tb_root == null or not _tb_root.visible:
		return
	if _fh != null:
		_fh.call("step", clampf(delta, 0.0, 0.1), _active_sampler)
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("hour") != null and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour"))
			var night_k := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
			_sync_tb_env((sky_v as Object).get("env") as Environment, _active_biome, _active_station, night_k)


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	return RfGeo._tex(abs_path, role, _tex_cache)


func _ensure_shared_assets() -> void:
	var repo := _repo_root()
	var lib_dir := repo + "/core/materials/library/"
	if not _assets_ready:
		_assets_ready = true
		_flora_mats = TbFlora.build_all_prototypes(_flora_protos, repo, _tex_cache)
		var tf := Callable(self, "_tex")
		_pbr_mats["basalt_vesic"] = OhFauna.make_pbr(lib_dir + "rock.basalt.vesicular", tf, Color(0.46, 0.44, 0.42), 0.84, 0.04, Vector3(0.18, 0.18, 0.18), true)
		_pbr_mats["basalt_col"] = OhFauna.make_pbr(lib_dir + "rock.columnar", tf, Color(0.42, 0.42, 0.44), 0.80, 0.05, Vector3(0.16, 0.16, 0.16), true)
		_pbr_mats["agate_onyx"] = OhFauna.make_pbr(lib_dir + "stone.onyx", tf, Color(0.84, 0.86, 0.92), 0.28, 0.06, Vector3(0.32, 0.32, 0.32), true)
		var am_dr := OhFauna.make_pbr(lib_dir + "mineral.selenite", tf, Color(0.74, 0.28, 0.96), 0.14, 0.16, Vector3(0.55, 0.55, 0.55), true)
		var am_nrm := _tex(lib_dir + "stone.geode.druze/normal.jpg", "normal")
		if am_nrm != null:
			am_dr.normal_enabled = true
			am_dr.normal_texture = am_nrm
			am_dr.normal_scale = 0.95
		am_dr.clearcoat_enabled = true
		am_dr.clearcoat_roughness = 0.06
		_pbr_mats["amethyst_druze"] = am_dr
		_pbr_mats["silicified_tuff"] = OhFauna.make_pbr(lib_dir + "rock.loess", tf, Color(0.88, 0.80, 0.64), 0.74, 0.03, Vector3(0.14, 0.14, 0.14), true)
		_pbr_mats["travertine_sill"] = OhFauna.make_pbr(lib_dir + "ground.travertine.white", tf, Color(0.95, 0.92, 0.84), 0.56, 0.04, Vector3(0.22, 0.22, 0.22), true)
		_pbr_mats["halite_rim"] = OhFauna.make_pbr(lib_dir + "mineral.selenite", tf, Color(0.95, 0.91, 0.82), 0.36, 0.06, Vector3(0.35, 0.35, 0.35), true)
		_pbr_mats["wadi_cobble"] = OhFauna.make_pbr(lib_dir + "ground.wadi.cobble", tf, Color(0.76, 0.72, 0.64), 0.88, 0.0, Vector3(0.28, 0.28, 0.28), true)
		_pbr_mats["weathered_iron"] = OhFauna.make_pbr(lib_dir + "metal.bronze", tf, Color(0.30, 0.28, 0.27), 0.52, 0.82, Vector3(0.80, 0.80, 0.80), true)

		var brine_pool := StandardMaterial3D.new()
		brine_pool.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		brine_pool.albedo_color = Color(0.14, 0.56, 0.46, 0.88)
		brine_pool.roughness = 0.06
		brine_pool.metallic = 0.08
		_pbr_mats["danakil_brine"] = brine_pool

	if _fh == null:
		_fh = TbFaunaHome.new()
	_fh.call("ensure_materials", lib_dir, Callable(self, "_tex"))


func _read_station_meta(biome_id: String, station_id: String) -> Dictionary:
	var p := "res://data/biome-testbed/%s/%s/station_meta.json" % [biome_id, station_id]
	if FileAccess.file_exists(p):
		var d: Variant = KData.read_json(p)
		if d is Dictionary:
			return d
	return {}


func _upgrade_exported_buckets(world_root: Node3D) -> int:
	var upgraded := 0
	# On clear high-pressure thermal-inversion stations (`siphon-pits`), suppress imported whiteout blizzard snow-veils/flecks
	# so the crisp upper air reveals the physical SiphonInversionFogDeck cloud-sea below (and never glows white at night!).
	if _active_biome == "siphon-pits":
		var atm_n := world_root.get_node_or_null("Atmos")
		if atm_n != null:
			for ach: Node in atm_n.get_children():
				var anm := ach.name.to_lower()
				if anm.contains("snow") or anm.contains("veil") or anm.contains("blizzard") or anm.contains("fleck") or anm.contains("streak"):
					if ach is Node3D:
						(ach as Node3D).visible = false
	# Smoothly distance-fade tiny exported ground-crust/rime/lichen/dwarf-pore MultiMeshes past 220 m so close-up
	# walkable detail stays 100% crisp while eliminating sub-pixel 1px white glints across 2-4 km maar floors!
	var inode := world_root.get_node_or_null("Items")
	if inode != null:
		var max_clutter_sz := 6.5 if (_active_biome == "siphon-pits" and _active_station == "arete") else 1.85
		for ich: Node in inode.get_children():
			var immi := ich as MultiMeshInstance3D
			if immi == null or immi.multimesh == null or immi.multimesh.mesh == null:
				continue
			var msz := immi.multimesh.mesh.get_aabb().size
			if maxf(msz.x, maxf(msz.y, msz.z)) <= max_clutter_sz and immi.visibility_range_end <= 0.0:
				immi.visibility_range_end = 220.0
				immi.visibility_range_end_margin = 35.0
				immi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	var bnode := world_root.get_node_or_null("Buckets")
	if bnode == null:
		return 0
	for ch: Node in bnode.get_children():
		var mi := ch as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var bmeta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
		var lbl := (str(bmeta.get("label", "")) + " " + str(bmeta.get("id", "")) + " " + mi.name).to_lower()
		if lbl.contains("stand-in") or lbl.contains("placeholder"):
			mi.visible = false
			continue
		if lbl.contains("blockrock") or lbl.contains("blocks of the") or lbl.contains("flood basalt") or lbl.contains("stack") or lbl.contains("boulder") or lbl.contains("kerb"):
			mi.material_override = _pbr_mats["basalt_vesic"]
			upgraded += 1
		elif lbl.contains("halite rim"):
			mi.material_override = _pbr_mats["halite_rim"]
			upgraded += 1
		elif lbl.contains("caravan road"):
			mi.material_override = _pbr_mats["wadi_cobble"]
			upgraded += 1
		elif lbl.contains("stanchions and chains"):
			mi.material_override = _pbr_mats["weathered_iron"]
			upgraded += 1
		elif lbl.contains("flesh") or lbl.contains("siphon"):
			mi.material_override = _flora_mats["flesh_pipe"]
			upgraded += 1
	return upgraded


func _is_clear_of_structures(wx: float, wz: float, pad: float = 1.5) -> bool:
	var excls: Array = _fh.get("structure_exclusions")
	for ex_v: Variant in excls:
		var ex: Vector3 = ex_v
		if Vector2(wx - ex.x, wz - ex.y).length() < ex.z + pad:
			return false
	return true


func _scatter_5stage_species(
	parent: Node3D,
	sampler: RefCounted,
	species_id: String,
	center: Vector2,
	radius_m: float,
	target_count: int,
	seed_i: int,
	stage_weights: Array = [0.16, 0.20, 0.24, 0.26, 0.14],
	max_slope: float = 0.52,
	row_grid: bool = false,
	row_yaw: float = 0.0
) -> Dictionary:
	## Scatters a 5-stage (`seedling`..`veteran`) species via `MultiMeshInstance3D` batches (one per growth stage),
	## strictly clamped to dry terrain and clear of buildings/roads!
	var xforms_by_stage := [[], [], [], [], []]
	var cols_by_stage := [[], [], [], [], []]
	var placed := 0
	var attempts := maxi(target_count * 5, 24)
	var cs := cos(row_yaw)
	var sn := sin(row_yaw)

	for a_i: int in attempts:
		if placed >= target_count:
			break
		var wx := 0.0
		var wz := 0.0
		if row_grid:
			# Structured agricultural terrace furrow spacing (1.4 m row pitch)!
			var cols_n := maxi(4, int(sqrt(float(target_count) * 1.4)))
			var r_idx := int(a_i / cols_n)
			var c_idx := a_i % cols_n
			var lx := (float(c_idx) - float(cols_n) * 0.5) * 2.1 + 0.25 * (KRand.unit(KRand._hash3(seed_i, a_i, 1, 11)) - 0.5)
			var lz := (float(r_idx) - float(cols_n) * 0.35) * 1.45 + 0.18 * (KRand.unit(KRand._hash3(seed_i, a_i, 2, 11)) - 0.5)
			wx = center.x + lx * cs - lz * sn
			wz = center.y + lx * sn + lz * cs
			if Vector2(wx - center.x, wz - center.y).length() > radius_m:
				continue
		else:
			var u1 := KRand.unit(KRand._hash3(seed_i, a_i, 1, 17))
			var u2 := KRand.unit(KRand._hash3(seed_i, a_i, 2, 17))
			var rr := radius_m * sqrt(u1)
			var ang := u2 * TAU
			wx = center.x + cos(ang) * rr
			wz = center.y + sin(ang) * rr

		if not _is_clear_of_structures(wx, wz, 1.2):
			continue
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		if wh > gh - 0.08:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", wx, wz)
		var sl := 1.0 - clampf(nrm.y, 0.0, 1.0)
		if sl > max_slope:
			continue

		# Deterministic 5-stage cohort draw ensuring all 5 stages appear across cohorts!
		var st_i := placed % 5 if placed < 5 else 3
		if placed >= 5:
			var pick_u := KRand.unit(KRand._hash3(seed_i, a_i, 3, 23))
			var acc_w := 0.0
			for wi: int in 5:
				acc_w += float(stage_weights[wi])
				if pick_u <= acc_w or wi == 4:
					st_i = wi
					break

		var yaw := row_yaw + 0.18 * (KRand.unit(KRand._hash3(seed_i, a_i, 4, 29)) - 0.5) if row_grid else KRand.unit(KRand._hash3(seed_i, a_i, 4, 29)) * TAU
		var sc := lerpf(0.88, 1.14, KRand.unit(KRand._hash3(seed_i, a_i, 5, 31)))
		var up_v := Vector3.UP.lerp(nrm, 0.25).normalized()
		var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
		var rx_v := up_v.cross(fwd).normalized()
		var rz_v := rx_v.cross(up_v).normalized()
		(xforms_by_stage[st_i] as Array).append(Transform3D(Basis(rx_v * sc, up_v * sc, rz_v * sc), Vector3(wx, gh - 0.04, wz)))
		var tint_v := lerpf(0.90, 1.08, KRand.unit(KRand._hash3(seed_i, a_i, 6, 37)))
		(cols_by_stage[st_i] as Array).append(Color(tint_v, tint_v, tint_v, 1.0))
		placed += 1

	var stage_counts := {}
	for st_k: int in 5:
		var st_nm: String = TbFlora.STAGES[st_k]
		var xf_arr: Array = xforms_by_stage[st_k]
		stage_counts[st_nm] = xf_arr.size()
		if xf_arr.is_empty():
			continue
		var pkey := "%s:%s" % [species_id, st_nm]
		if not _flora_protos.has(pkey):
			continue
		var p_mesh: Mesh = _flora_protos[pkey]
		var s0m := p_mesh.surface_get_material(0) as ShaderMaterial if p_mesh.get_surface_count() > 0 else null
		var is_lplant := s0m != null and s0m.shader != null and s0m.shader.resource_path.ends_with("realistic_tree.gdshader")
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = not is_lplant
		mm.mesh = p_mesh
		mm.instance_count = xf_arr.size()
		var col_arr: Array = cols_by_stage[st_k]
		for ii: int in xf_arr.size():
			mm.set_instance_transform(ii, xf_arr[ii])
			if not is_lplant:
				mm.set_instance_color(ii, col_arr[ii])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Flora5_%s_%s" % [species_id, st_nm]
		mmi.multimesh = mm
		parent.add_child(mmi)
	return {"total": placed, "stages": stage_counts}


func _build_slot_cable_web(
	parent: Node3D,
	spans_spec: Array,
	seed_i: int,
	thick_parent: bool = false,
	stryder_count: int = 2
) -> int:
	var built := 0
	var stryders_added := 0
	for i: int in spans_spec.size():
		var sp: Array = spans_spec[i]
		var pa: Vector3 = sp[0]
		var pb: Vector3 = sp[1]
		if _active_sampler != null:
			var ends := _seat_span_on_walls(_active_sampler, pa, pb)
			pa = ends[0]
			pb = ends[1]
		var is_pioneer := bool(sp[2])
		var rad := lerpf(0.15, 0.20, float(i % 3) * 0.5) if thick_parent else (0.032 if is_pioneer else lerpf(0.082, 0.115, float(i % 3) * 0.5))
		var slack := 0.038 if is_pioneer else 0.024
		var solved := TbTerrain.solve_kspan_catenary(pa, pb, slack, is_pioneer, rad, 0.92)
		if not bool(solved.get("ok", false)):
			continue
		var node := TbTerrain.build_kspan_cable_span(solved, _flora_mats["iron_cable"], _flora_mats["pleat_bladder"], seed_i + i * 31)
		parent.add_child(node)
		built += 1
		if (not is_pioneer) and stryders_added < stryder_count:
			var is_sleep := (stryders_added % 2 == 1)
			_fh.call("spawn_cable_stryder_on_span", parent, solved, 0.34 + 0.18 * float(stryders_added % 3), is_sleep, seed_i + i * 17)
			stryders_added += 1
	return built


## A SPAN'S ENDS IN ITS WALLS (2026-12-21; the owner, of the Loom in the open world: "cables don't seem to connect to opposite
## wall"). The webs give each end at one rim height less a drop, a few metres off the slot's lip: on the page the two rims
## stand level and the ends hung 8-25 m out in front of the upper walls, over the benches; in an open world the rims differ
## (the slot is cut into the drawn ground) and one end hung far off its wall. Each end now takes its own side's rim (the
## highest ground within WALL_REACH outward, away from the other end), less the drop the spec gave it under the higher rim,
## and is moved along the span's line, outward to the first ground at that height (or inward, out of the rock), and set
## WALL_BITE into the face. An end with no wall within reach is left as given
const WALL_REACH := 90.0
const WALL_BITE := 0.5
var _ends_walled := 0                  # this station's span ends set in a wall, and all its span ends (apply_station's stats)
var _ends_all := 0


func _seat_span_on_walls(sampler: RefCounted, pa: Vector3, pb: Vector3) -> Array:
	var d := Vector2(pb.x - pa.x, pb.z - pa.z)
	if d.length() < 1.0:
		return [pa, pb]
	d = d.normalized()
	var rim_a := _rim_outward(sampler, pa, -d)
	var rim_b := _rim_outward(sampler, pb, d)
	var top := maxf(rim_a, rim_b)
	var ea := _end_on_wall(sampler, pa, -d, rim_a - (top - pa.y))
	var eb := _end_on_wall(sampler, pb, d, rim_b - (top - pb.y))
	_ends_all += 2
	_ends_walled += (1 if ea != pa else 0) + (1 if eb != pb else 0)
	return [ea, eb]


func _rim_outward(sampler: RefCounted, p: Vector3, out: Vector2) -> float:
	var r := -INF
	var t := 0.0
	while t <= WALL_REACH:
		r = maxf(r, float(sampler.call("terrain_h", p.x + out.x * t, p.z + out.y * t)))
		t += 2.0
	return r


func _end_on_wall(sampler: RefCounted, p: Vector3, out: Vector2, y: float) -> Vector3:
	var h0 := float(sampler.call("terrain_h", p.x, p.z))
	var step := 0.5
	var t := 0.0
	if h0 >= y:
		# in the rock: back toward the span until the ground is under the end, then into the face
		while t < WALL_REACH and float(sampler.call("terrain_h", p.x - out.x * t, p.z - out.y * t)) >= y:
			t += step
		if t >= WALL_REACH:
			return p
		t = -t + WALL_BITE
	else:
		while t < WALL_REACH and float(sampler.call("terrain_h", p.x + out.x * t, p.z + out.y * t)) < y:
			t += step
		if t >= WALL_REACH:
			return p
		t += WALL_BITE
	return Vector3(p.x + out.x * t, y, p.z + out.y * t)


func apply_station(biome_id: String, station_id: String, world_root: Node3D, sampler: RefCounted) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()
	_tb_root.visible = true
	_active_biome = biome_id
	_active_station = station_id
	_active_sampler = sampler
	_ends_walled = 0
	_ends_all = 0

	var smeta := _read_station_meta(biome_id, station_id)
	var core_box: Array = smeta.get("box", [-320.0, -320.0, 320.0, 320.0])
	var site_recs: Array = smeta.get("site_records", [])
	var upgraded_buckets := _upgrade_exported_buckets(world_root)
	var hydrated_sites := 0
	if not (biome_id == "siphon-pits" and station_id == "arete"):
		hydrated_sites = int(_fh.call("hydrate_exported_site_records", _tb_root, sampler, site_recs, core_box))

	var flora_totals := {"alien": 0, "yuni": 0}
	var cables_built := 0
	var stage_coverage := {}

	var add_flora := func(sp_id: String, ctr: Vector2, rad: float, cnt: int, sd: int, is_yuni: bool, rows: bool = false, ry: float = 0.0, max_sl: float = 0.50) -> void:
		var res := _scatter_5stage_species(_tb_root, sampler, sp_id, ctr, rad, cnt, sd, [0.16, 0.20, 0.24, 0.26, 0.14], max_sl, rows, ry)
		var tot := int(res.get("total", 0))
		if is_yuni:
			flora_totals["yuni"] = int(flora_totals["yuni"]) + tot
		else:
			flora_totals["alien"] = int(flora_totals["alien"]) + tot
		var st_d: Dictionary = res.get("stages", {})
		for k_st: String in TbFlora.STAGES:
			stage_coverage[k_st] = int(stage_coverage.get(k_st, 0)) + int(st_d.get(k_st, 0))

	# ==========================================================================
	# 1. LOOM CHASMS (6 STATIONS)
	# ==========================================================================
	if biome_id == "loom-chasms":
		if station_id == "loom":
			# Shuttle Mesa rim (+1,488 m) & 230 m-wide slot canyon around x ~ 1125, z ~ -40
			var rim_w_y := float(sampler.call("terrain_h", 1005.0, -40.0))
			var rim_e_y := float(sampler.call("terrain_h", 1245.0, -40.0))
			var top_y := maxf(rim_w_y, rim_e_y)
			cables_built += _build_slot_cable_web(_tb_root, [
				[Vector3(1018.0, top_y - 12.0, -78.0), Vector3(1228.0, top_y - 14.0, -64.0), false],
				[Vector3(1015.0, top_y - 26.0, -36.0), Vector3(1232.0, top_y - 24.0, -44.0), false],
				[Vector3(1022.0, top_y - 18.0, 14.0), Vector3(1226.0, top_y - 20.0, 22.0), false],
				[Vector3(1020.0, top_y - 8.0, -14.0), Vector3(1225.0, top_y - 10.0, -4.0), true],
				[Vector3(1026.0, top_y - 10.0, -112.0), Vector3(1222.0, top_y - 12.0, -98.0), true],
			], 99310, false, 3)
			# Yuni rim spinner-cord harvester post on west mesa lip
			_fh.call("place_bespoke_rig", _tb_root, sampler, "yuni_trailside", "LoomChasms_SpinnerCordAnchorBollard", 988.0, -28.0, 1.4, 0.14, 1.0, 5.5)
			_fh.call("place_bespoke_rig", _tb_root, sampler, "cableway_hoist", "", 982.0, -14.0, 1.5, 0.18, 0.85, 7.5)
			_fh.call("place_trade_cargo", _tb_root, sampler, "spinner_cord", 976.0, -22.0, 0.4, 1.15)
			_fh.call("place_trade_cargo", _tb_root, sampler, "spinner_cord", 974.5, -19.0, 1.1, 1.05)
			_fh.call("place_yuni_piece", _tb_root, sampler, "tents", "tn-dress-yuni", 968.0, -32.0, 1.2, 0, 0.14, 6.5)
			_fh.call("spawn_rigged_frontier_endemics", _tb_root, sampler, [
				["slot_glider", 1118.0, -48.0, 0.4, 24.0],
				["slot_glider", 1136.0, 12.0, -2.2, 32.0],
				["chamber_climber", 996.0, -56.0, 1.1, 0.0],
			])
			add_flora.call("cable_anchor_rosette", Vector2(985.0, -35.0), 115.0, 34, 99321, false)
			add_flora.call("cable_epiphyte_cluster", Vector2(1255.0, -30.0), 110.0, 32, 99322, false)
			add_flora.call("slot_shade_drape", Vector2(1122.0, -35.0), 140.0, 36, 99323, false, false, 0.0, 0.82)

		elif station_id == "cradle":
			# Weavers' Cradle (+2,168 m): 53 Yuni village records already hydrated around (-760, +740)!
			_fh.call("place_bespoke_rig", _tb_root, sampler, "yuni_trailside", "Yuni_QanatMotherWellAndWindcatcher", -715.0, 705.0, 0.5, 0.16, 1.0, 6.5)
			_fh.call("spawn_yuni_livestock_and_caravan", _tb_root, sampler, Vector2(-690.0, 685.0), 0.35, true, true)
			add_flora.call("yuni_crop_grain", Vector2(-430.0, 560.0), 145.0, 64, 99541, true, true, 0.25)
			add_flora.call("yuni_crop_flax_woad", Vector2(-340.0, 640.0), 125.0, 52, 99542, true, true, 0.25)
			add_flora.call("yuni_crop_saffron_yam", Vector2(-510.0, 520.0), 110.0, 46, 99543, true, true, 0.25)
			add_flora.call("yuni_crop_helix_bean", Vector2(-390.0, 470.0), 95.0, 38, 99544, true, true, 0.25)
			add_flora.call("yuni_homestead_tree", Vector2(-680.0, 710.0), 175.0, 28, 99545, true)
			add_flora.call("cable_anchor_rosette", Vector2(-840.0, 420.0), 130.0, 24, 99546, false)
			add_flora.call("slot_shade_drape", Vector2(-810.0, 380.0), 120.0, 22, 99547, false)

		elif station_id == "spindle-fan":
			# Native Godot Piedmont-to-Chasm Transition & canonical `sloomspindle01` Yuni settlement!
			_fh.call("build_yuni_homestead_compound", _tb_root, sampler, Vector2(-56.0, -18.0), 0.18, "terrace_farm")
			_fh.call("place_bespoke_rig", _tb_root, sampler, "yuni_trailside", "Yuni_GateStencilMilestoneAndArcPost", 18.0, 38.0, -0.2, 0.14, 1.0, 4.5)
			# Eastern monocline slot cableway hoist & living cables spanning slot at x ~ +168!
			_fh.call("place_bespoke_rig", _tb_root, sampler, "cableway_hoist", "", 92.0, -16.0, 1.55, 0.18, 0.9, 8.0)
			_fh.call("place_bespoke_rig", _tb_root, sampler, "yuni_trailside", "LoomChasms_SpinnerCordAnchorBollard", 96.0, -28.0, 1.5, 0.14, 1.0, 5.5)
			_fh.call("place_trade_cargo", _tb_root, sampler, "spinner_cord", 85.0, -24.0, 0.3, 1.2)
			var slot_rim_y := float(sampler.call("terrain_h", 98.0, -25.0))
			cables_built += _build_slot_cable_web(_tb_root, [
				[Vector3(106.0, slot_rim_y - 10.0, -68.0), Vector3(236.0, slot_rim_y - 16.0, -58.0), false],
				[Vector3(104.0, slot_rim_y - 22.0, -24.0), Vector3(234.0, slot_rim_y - 26.0, -32.0), false],
				[Vector3(108.0, slot_rim_y - 14.0, 18.0), Vector3(228.0, slot_rim_y - 18.0, 24.0), false],
				[Vector3(105.0, slot_rim_y - 8.0, -44.0), Vector3(232.0, slot_rim_y - 12.0, -38.0), true],
				[Vector3(110.0, slot_rim_y - 9.0, 48.0), Vector3(220.0, slot_rim_y - 12.0, 52.0), true],
			], 99610, false, 2)
			_fh.call("spawn_yuni_livestock_and_caravan", _tb_root, sampler, Vector2(-56.0, -18.0), 0.18, true, true)
			_fh.call("spawn_rigged_frontier_endemics", _tb_root, sampler, [["slot_glider", 168.0, -22.0, 0.2, 18.0]])
			add_flora.call("yuni_crop_grain", Vector2(-62.0, -108.0), 78.0, 56, 99621, true, true, 0.08)
			add_flora.call("yuni_crop_flax_woad", Vector2(-58.0, 96.0), 74.0, 48, 99622, true, true, 0.08)
			add_flora.call("yuni_crop_saffron_yam", Vector2(-148.0, -34.0), 68.0, 42, 99623, true, true, 0.08)
			add_flora.call("yuni_crop_helix_bean", Vector2(-144.0, 62.0), 62.0, 34, 99624, true, true, 0.08)
			add_flora.call("yuni_homestead_tree", Vector2(-88.0, -12.0), 125.0, 22, 99625, true)
			add_flora.call("cable_anchor_rosette", Vector2(88.0, -35.0), 85.0, 28, 99626, false)
			add_flora.call("cable_epiphyte_cluster", Vector2(246.0, -28.0), 80.0, 24, 99627, false)
			add_flora.call("slot_shade_drape", Vector2(168.0, -18.0), 95.0, 26, 99628, false, false, 0.0, 0.82)

		elif station_id == "monocline":
			# Weave-Step (+1,479 m): 23 waystation records hydrated at (-420, -115) + planned vesicular-basalt Amethyst Geode!
			_fh.call("place_bespoke_rig", _tb_root, sampler, "yuni_trailside", "Yuni_GateStencilMilestoneAndArcPost", -372.0, -68.0, 0.45, 0.14, 1.0, 5.0)
			var geode_m := TbTerrain.build_walkin_amethyst_geode(_pbr_mats["basalt_vesic"], _pbr_mats["agate_onyx"], _pbr_mats["amethyst_druze"], 0.92, 99280)
			var gx_m := -328.0
			var gz_m := -142.0
			geode_m.position = Vector3(gx_m, float(sampler.call("terrain_h", gx_m, gz_m)) - 0.15, gz_m)
			geode_m.rotation.y = -0.65
			_tb_root.add_child(geode_m)
			(_fh.get("structure_exclusions") as Array).append(Vector3(gx_m, gz_m, 7.5))
			_fh.call("spawn_yuni_livestock_and_caravan", _tb_root, sampler, Vector2(-408.0, -96.0), 0.32, true, false)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "slabhorn", -285.0, -45.0, -1.2, 1.0, 9.0, 0.7)
			add_flora.call("cable_anchor_rosette", Vector2(-340.0, -60.0), 165.0, 32, 99291, false)
			add_flora.call("cable_epiphyte_cluster", Vector2(-280.0, -120.0), 150.0, 28, 99292, false)
			add_flora.call("slab_sturzstrom_xeno", Vector2(-450.0, 20.0), 150.0, 30, 99293, false)
			add_flora.call("yuni_crop_saffron_yam", Vector2(-446.0, -142.0), 22.0, 18, 99294, true, true, 0.32)
			add_flora.call("yuni_homestead_tree", Vector2(-418.0, -118.0), 42.0, 8, 99295, true)

		elif station_id == "caelum":
			# Mount Caelum (+4,431 m): summit caldera fumaroles & ancient thick parent cable-spinner colony
			var cal_y := float(sampler.call("terrain_h", 460.0, -380.0))
			cables_built += _build_slot_cable_web(_tb_root, [
				[Vector3(485.0, cal_y - 6.0, -445.0), Vector3(595.0, cal_y - 8.0, -355.0), false],
				[Vector3(515.0, cal_y - 14.0, -475.0), Vector3(625.0, cal_y - 12.0, -385.0), false],
				[Vector3(495.0, cal_y - 4.0, -458.0), Vector3(610.0, cal_y - 6.0, -368.0), true],
				[Vector3(535.0, cal_y - 5.0, -495.0), Vector3(645.0, cal_y - 7.0, -405.0), true],
			], 99420, true, 0) # stryders: 0 at +4.4 km ET summit!
			_fh.call("place_bespoke_rig", _tb_root, sampler, "yuni_trailside", "SiphonPits_FumaroleSulfurCondenser", 238.0, -158.0, 0.8, 0.14, 1.0, 6.0)
			for vp: Vector2 in [Vector2(185.0, -115.0), Vector2(265.0, -175.0), Vector2(345.0, -235.0)]:
				var vy := float(sampler.call("terrain_h", vp.x, vp.y))
				_fh.call("add_steam_wisp_column", _tb_root, Vector3(vp.x, vy, vp.y), Color(0.94, 0.90, 0.72, 0.16), 13.0, 3.8)
			add_flora.call("fumarole_broodcone", Vector2(245.0, -165.0), 185.0, 48, 99431, false)
			add_flora.call("cable_anchor_rosette", Vector2(490.0, -380.0), 155.0, 34, 99432, false)
			add_flora.call("frost_wax_wirebush", Vector2(320.0, -240.0), 195.0, 36, 99433, false)

		elif station_id == "whiteloom":
			# The White Loom (+243 m): 11-record Yuni salt-cutters' camp around (-700, -650) + Danakil brine pool & Halite-Sifters!
			var pool_ctr := Vector2(-615.0, -575.0)
			var py_b := float(sampler.call("terrain_h", pool_ctr.x, pool_ctr.y))
			var disc := CylinderMesh.new()
			disc.top_radius = 22.0
			disc.bottom_radius = 21.0
			disc.height = 0.12
			disc.radial_segments = 32
			disc.material = _pbr_mats["danakil_brine"]
			var p_mi := MeshInstance3D.new()
			p_mi.name = "DanakilBrineLens"
			p_mi.mesh = disc
			p_mi.position = Vector3(pool_ctr.x, py_b + 0.08, pool_ctr.y)
			_tb_root.add_child(p_mi)
			(_fh.get("structure_exclusions") as Array).append(Vector3(pool_ctr.x, pool_ctr.y, 22.5))
			# 5 Armored 2.2-tonne Halite-Sifter hexapods grazing the carmine brine-mat rim!
			for si_h: int in 5:
				var ang_h := (float(si_h) / 5.0) * TAU + 0.35
				var sx_h := pool_ctr.x + cos(ang_h) * 27.5
				var sz_h := pool_ctr.y + sin(ang_h) * 27.5
				_fh.call("spawn_ground_hexapod", _tb_root, sampler, "halite-sifter", sx_h, sz_h, ang_h + PI, 1.0, 4.5, 0.45)
			# Yuni salt-pack donkeys & salt sledges at camp (-695, -645)
			_fh.call("place_vloader_prop", _tb_root, sampler, "carts-sleds", "nomad_camel_cart", -682.0, -636.0, 0.6, 1.0)
			_fh.call("spawn_yuni_livestock_and_caravan", _tb_root, sampler, Vector2(-695.0, -645.0), 0.55, true, false)
			add_flora.call("brine_stromatolite", pool_ctr, 56.0, 46, 99591, false)
			add_flora.call("brine_stromatolite", Vector2(-470.0, -440.0), 165.0, 38, 99592, false)

	# ==========================================================================
	# 2. SIPHON PITS (6 STATIONS)
	# ==========================================================================
	elif biome_id == "siphon-pits":
		if station_id == "terraces":
			# Ostrukh Terraces (+2,157 m): embodied Yuni farmstead overlooking meltwater braids & crop terraces
			_fh.call("build_yuni_homestead_compound", _tb_root, sampler, Vector2(192.0, 128.0), -0.25, "terrace_farm")
			_fh.call("spawn_yuni_livestock_and_caravan", _tb_root, sampler, Vector2(192.0, 128.0), -0.25, true, true)
			# Second yoked Woolly Ghaunt-Ox plough team out in the lower contour fields!
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "ghaunt-ox", 148.0, 62.0, 0.85, 0.98, 2.5, 0.30, true)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "ghaunt-ox", 151.0, 60.5, 0.85, 0.95, 2.5, 0.30, false)
			add_flora.call("yuni_crop_grain", Vector2(165.0, 75.0), 135.0, 62, 98101, true, true, 0.12)
			add_flora.call("yuni_crop_saffron_yam", Vector2(245.0, 92.0), 115.0, 48, 98102, true, true, 0.12)
			add_flora.call("yuni_crop_helix_bean", Vector2(115.0, 118.0), 105.0, 40, 98103, true, true, 0.12)
			add_flora.call("yuni_homestead_tree", Vector2(180.0, 40.0), 165.0, 26, 98104, true)
			add_flora.call("frost_wax_wirebush", Vector2(170.0, -95.0), 155.0, 42, 98105, false)

		elif station_id == "polynya":
			# Ostrukh-on-Water (+1,925 -> +1,850 m): 7 waterfront records hydrated + embodied Yuni/Geomancer town edge & frost smoke!
			_fh.call("build_yuni_homestead_compound", _tb_root, sampler, Vector2(545.0, -58.0), 1.52, "terrace_farm")
			_fh.call("place_yuni_piece", _tb_root, sampler, "yuni", "mid_bluewash_townhouse", 618.0, -34.0, 1.55, 0, 0.24, 8.5)
			_fh.call("place_vloader_prop", _tb_root, sampler, "carts-sleds", "fellgang_common_ice_sledge", 785.0, -18.0, 1.2, 1.0)
			_fh.call("place_trade_cargo", _tb_root, sampler, "machine_wax", 782.0, -14.0, 0.4, 1.2)
			_fh.call("spawn_yuni_livestock_and_caravan", _tb_root, sampler, Vector2(545.0, -58.0), 1.52, true, true)
			for sp_p: Vector2 in [Vector2(935.0, -45.0), Vector2(960.0, 35.0), Vector2(918.0, 95.0)]:
				_fh.call("add_steam_wisp_column", _tb_root, Vector3(sp_p.x, 1850.3, sp_p.y), Color(0.88, 0.92, 0.96, 0.13), 9.5, 4.6)
			add_flora.call("yuni_crop_grain", Vector2(610.0, 45.0), 135.0, 56, 98141, true, true, 1.55)
			add_flora.call("yuni_crop_saffron_yam", Vector2(585.0, -135.0), 115.0, 44, 98142, true, true, 1.55)
			add_flora.call("yuni_homestead_tree", Vector2(560.0, -40.0), 160.0, 22, 98143, true)
			add_flora.call("frost_wax_wirebush", Vector2(825.0, 10.0), 145.0, 44, 98144, false)

		elif station_id == "scarp":
			# The Scarp Pass (+3,289 m): rock-cut Yuni/Geomancer Ravine Tollhouse, wild Ghaunt-Ox herd & Flenser-Hounds!
			var tx_s := -585.0
			var tz_s := -185.0
			_fh.call("place_yuni_piece", _tb_root, sampler, "yuni", "mid_round_tower_house", tx_s, tz_s, 0.42, 0, 0.30, 9.5)
			_fh.call("place_yuni_piece", _tb_root, sampler, "yuni", "trade_tavern", tx_s + 14.0, tz_s + 6.0, 0.42, 0, 0.28, 8.5)
			_fh.call("place_yuni_piece", _tb_root, sampler, "yuni", "park_gatehouse", tx_s - 12.0, tz_s + 9.0, 0.42, 0, 0.28, 8.0)
			_fh.call("place_bespoke_rig", _tb_root, sampler, "yuni_trailside", "Yuni_GateStencilMilestoneAndArcPost", tx_s - 18.0, tz_s + 15.0, 0.42, 0.14, 1.0, 4.5)
			_fh.call("spawn_yuni_livestock_and_caravan", _tb_root, sampler, Vector2(tx_s, tz_s), 0.42, true, false)
			_house_camp(station_id, sampler, [["yuni", "mid_round_tower_house#0", tx_s, tz_s], ["yuni", "trade_tavern#0", tx_s + 14.0, tz_s + 6.0]])
			# Wild Woolly Ghaunt-Ox migrating herd (7 individuals: 5 adults + 2 juveniles)!
			for gi: int in 7:
				var ga := float(gi) * 0.92
				var gx := -510.0 + cos(ga) * (16.0 + float(gi) * 3.5)
				var gz := -245.0 + sin(ga) * (14.0 + float(gi) * 3.0)
				var g_sc := 0.64 if gi >= 5 else lerpf(0.94, 1.08, float(gi % 3) * 0.5)
				_fh.call("spawn_ground_hexapod", _tb_root, sampler, "ghaunt-ox", gx, gz, 0.6 + float(gi) * 0.2, g_sc, 8.0, 0.65)
			# Stalking Flenser-Hound ambush pair on upper basalt crags
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "flenser-hound", -445.0, -135.0, -2.2, 1.0, 10.0, 1.35)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "flenser-hound", -432.0, -148.0, -2.0, 0.94, 10.0, 1.35)
			_fh.call("spawn_rigged_frontier_endemics", _tb_root, sampler, [["chamber_climber", -475.0, -165.0, 0.9, 0.0]])
			add_flora.call("frost_wax_wirebush", Vector2(-560.0, -195.0), 210.0, 58, 98201, false)
			add_flora.call("slab_sturzstrom_xeno", Vector2(-490.0, -150.0), 175.0, 34, 98202, false)

		elif station_id == "pitfloor":
			# Siphon Maar Floor (+2,277 m): Pit-Head 04 Sulfur-Wax Cauldron Works, Walk-In Amethyst Geode, 5-Stage Woolly Siphons & Pipe-Borers!
			var cx_p := 236.0
			var cz_p := -192.0
			_fh.call("place_bespoke_rig", _tb_root, sampler, "wax_cauldron", "", cx_p, cz_p, 0.65, 0.10, 1.0, 7.5)
			_fh.call("place_bespoke_rig", _tb_root, sampler, "yuni_trailside", "SiphonPits_FumaroleSulfurCondenser", cx_p + 11.5, cz_p - 6.5, -0.4, 0.14, 1.0, 6.0)
			_fh.call("place_bespoke_rig", _tb_root, sampler, "cableway_hoist", "", cx_p - 14.5, cz_p + 10.5, 0.4, 0.16, 0.85, 7.5)
			_fh.call("place_vloader_prop", _tb_root, sampler, "catalog-props", "geo_works_siphon_wax_mould_table", cx_p + 5.8, cz_p + 4.2, 0.65, 1.1)
			_fh.call("place_trade_cargo", _tb_root, sampler, "machine_wax", cx_p + 7.8, cz_p + 3.2, 0.4, 1.2)
			_fh.call("place_trade_cargo", _tb_root, sampler, "machine_wax", cx_p + 9.2, cz_p + 4.6, 1.1, 1.1)
			_fh.call("place_trade_cargo", _tb_root, sampler, "sulfur_stack", cx_p + 13.5, cz_p - 2.5, -0.2, 1.1)
			for ti_p: int in 3:
				var ta_p := float(ti_p) * 1.15 + 2.1
				_fh.call("place_yuni_piece", _tb_root, sampler, "tents", "tn-dress-yuni", cx_p + cos(ta_p) * 19.5, cz_p + sin(ta_p) * 19.5, ta_p + PI, ti_p % 2, 0.14, 6.5)

			# Walk-In Split Amethyst Geode Ejecta Block (`stations/pitfloor/87g-host-geode.js`) inside walkable core box!
			var geode_p := TbTerrain.build_walkin_amethyst_geode(_pbr_mats["basalt_vesic"], _pbr_mats["agate_onyx"], _pbr_mats["amethyst_druze"], 1.05, 98901)
			var gx_p := 184.0
			var gz_p := -152.0
			geode_p.position = Vector3(gx_p, float(sampler.call("terrain_h", gx_p, gz_p)) - 0.18, gz_p)
			geode_p.rotation.y = 0.72
			_tb_root.add_child(geode_p)
			(_fh.get("structure_exclusions") as Array).append(Vector3(gx_p, gz_p, 8.0))

			# Boiling 96 degC geyser & fumarole amber-tinted steam columns
			for gp: Vector2 in [Vector2(320.0, -260.0), Vector2(230.0, -420.0), Vector2(460.0, -120.0), Vector2(cx_p + 11.5, cz_p - 6.5)]:
				var gy_p := float(sampler.call("terrain_h", gp.x, gp.y))
				_fh.call("add_steam_wisp_column", _tb_root, Vector3(gp.x, gy_p, gp.y), Color(0.95, 0.82, 0.56, 0.18), 16.0, 4.4)

			# Basalt Pipe-Borer warrens (5) + wild Woolly Ghaunt-Ox grazers (4)
			for bi_p: int in 5:
				var ba_p := float(bi_p) * 1.25
				_fh.call("spawn_ground_hexapod", _tb_root, sampler, "pipe-borer", 272.0 + cos(ba_p) * 18.0, -168.0 + sin(ba_p) * 16.0, ba_p, 1.0, 5.5, 0.75)
			for oi_p: int in 4:
				_fh.call("spawn_ground_hexapod", _tb_root, sampler, "ghaunt-ox", 155.0 + float(oi_p) * 9.5, -228.0 + float(oi_p % 2) * 7.0, 0.9, 1.0, 7.0, 0.55)

			add_flora.call("woolly_siphon", Vector2(235.0, -215.0), 195.0, 26, 98311, false)
			add_flora.call("wax_cistern_bellows", Vector2(235.0, -215.0), 195.0, 58, 98312, false)
			add_flora.call("fumarole_broodcone", Vector2(315.0, -255.0), 95.0, 34, 98313, false)
			add_flora.call("slot_shade_drape", Vector2(185.0, -150.0), 120.0, 26, 98314, false)

		elif station_id == "arete":
			# The Arete Way (+4,269 m): true 6.0 m razor-edge septum around x = -60..+40, z = 0 + Rim Windlass Gantry & Flenser-Hounds!
			_fh.call("place_bespoke_rig", _tb_root, sampler, "arete_windlass", "", -46.0, 1.8, 0.0, 0.16, 1.0, 7.5)
			_fh.call("place_vloader_prop", _tb_root, sampler, "carts-sleds", "fellgang_common_ice_sledge", -34.0, 0.3, 1.57, 0.95)
			_fh.call("place_trade_cargo", _tb_root, sampler, "machine_wax", -37.2, 0.7, 0.2, 1.05)
			# 4 Flenser-Hound ambush predators stalking the subpolar 6.0 m bridge crest
			for fi_a: int in 4:
				var fx_a := -24.0 + float(fi_a) * 18.0
				var fz_a := (-1.1 if (fi_a % 2 == 0) else 1.1)
				_fh.call("spawn_ground_hexapod", _tb_root, sampler, "flenser-hound", fx_a, fz_a, -1.57 if fi_a < 2 else 1.57, 1.0, 1.6, 0.85)
			add_flora.call("frost_wax_wirebush", Vector2(-35.0, 0.0), 165.0, 34, 98411, false, false, 0.0, 0.42)

		elif station_id == "gjar-siphon-hinge":
			# Native Godot Singing Gjar -> Siphon Maar Pit-Chain Transition + Yuni Roper Relay Homestead!
			_fh.call("build_yuni_homestead_compound", _tb_root, sampler, Vector2(-96.0, -82.0), 0.72, "roper_relay")
			# Rim roper cableway hoist on the upper 3,620 m stepped maar bench (-18, -76) lowering lines to the maar floor
			_fh.call("place_bespoke_rig", _tb_root, sampler, "cableway_hoist", "", -18.0, -76.0, 0.46, 0.16, 0.90, 7.5)
			_fh.call("place_trade_cargo", _tb_root, sampler, "machine_wax", -14.2, -73.5, 0.3, 1.15)
			# Amethyst/quartz vug outcrop right at the gjar fissure tip (-26, +12) where it detonates into the maar!
			var vug_g := TbTerrain.build_walkin_amethyst_geode(_pbr_mats["basalt_col"], _pbr_mats["agate_onyx"], _pbr_mats["amethyst_druze"], 0.86, 98701)
			vug_g.position = Vector3(-26.0, float(sampler.call("terrain_h", -26.0, 12.0)) - 0.2, 12.0)
			vug_g.rotation.y = 0.85
			_tb_root.add_child(vug_g)
			(_fh.get("structure_exclusions") as Array).append(Vector3(-26.0, 12.0, 7.0))

			# Steaming maar floor vents at (+102, -68) + pioneer 5-stage Woolly Siphons!
			for mp: Vector2 in [Vector2(114.0, -76.0), Vector2(92.0, -58.0)]:
				_fh.call("add_steam_wisp_column", _tb_root, Vector3(mp.x, float(sampler.call("terrain_h", mp.x, mp.y)), mp.y), Color(0.94, 0.84, 0.60, 0.17), 13.0, 3.8)

			_fh.call("spawn_yuni_livestock_and_caravan", _tb_root, sampler, Vector2(-96.0, -82.0), 0.72, true, true)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "flenser-hound", 36.0, -142.0, 2.4, 1.0, 9.0, 1.25)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "flenser-hound", 48.0, -134.0, 2.1, 0.95, 9.0, 1.25)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "pipe-borer", 96.0, -52.0, 0.5, 1.0, 5.0, 0.70)

			add_flora.call("woolly_siphon", Vector2(102.0, -68.0), 68.0, 14, 98711, false)
			add_flora.call("wax_cistern_bellows", Vector2(102.0, -68.0), 74.0, 32, 98712, false)
			add_flora.call("fumarole_broodcone", Vector2(102.0, -68.0), 62.0, 24, 98713, false)
			add_flora.call("frost_wax_wirebush", Vector2(-35.0, -35.0), 195.0, 48, 98714, false)
			add_flora.call("yuni_crop_saffron_yam", Vector2(-118.0, -62.0), 26.0, 22, 98715, true, true, 0.72)
			add_flora.call("yuni_crop_grain", Vector2(-78.0, -108.0), 26.0, 24, 98716, true, true, 0.72)

		# Physical Siphon Pits Thermal Inversion Fog & Cloud-Sea Deck (`SiphonInversionFogDeck`):
		#   - `pitfloor`: +2,580 m sunlit amber-gold thermal lid 303 m overhead + drifting maar-floor geothermal veil
		#   - `arete`: +4,055 m billowing Alpine/maar cloud-sea filling both 420 m deep twin craters below the +4,269 m knife-edge bridge
		#   - `gjar-siphon-hinge`: +3,538 m geothermal cloud deck pooling inside the lower breached pioneer maar below the +3,620 m roper hoist
		#   - `scarp`: +2,725 m lower basin cloud-sea below the Ostrukh Fault Wall switchbacks
		#   - `polynya`: +1,861.5 m steaming winter-dawn frost-smoke inversion veil hovering over Lake Ostrukh's open thermal leads
		if station_id == "pitfloor":
			_inversion_deck = TbTerrain.build_siphon_inversion_fog_deck(Vector2(208.0, -192.0), 2580.0, 2277.0, 52.0, 5200.0, 0.50, 0.94, 28.0, true, 0.0022)
		elif station_id == "arete":
			_inversion_deck = TbTerrain.build_siphon_inversion_fog_deck(Vector2(-240.0, 0.0), 4128.0, 3849.0, 62.0, 6200.0, 0.12, 0.96, 32.0, false, 0.00025)
		elif station_id == "gjar-siphon-hinge":
			_inversion_deck = TbTerrain.build_siphon_inversion_fog_deck(Vector2(102.0, -68.0), 3562.0, 3478.0, 36.0, 4200.0, 0.30, 0.94, 18.0, false, 0.00035)
		elif station_id == "scarp":
			_inversion_deck = TbTerrain.build_siphon_inversion_fog_deck(Vector2(-608.0, -192.0), 2725.0, 2575.0, 46.0, 5400.0, 0.18, 0.94, 22.0, false, 0.00030)
		elif station_id == "polynya":
			_inversion_deck = TbTerrain.build_siphon_inversion_fog_deck(Vector2(960.0, -24.0), 1861.5, 1849.8, 10.5, 3800.0, 0.10, 0.42, 4.5, false, 0.00090)
		if _inversion_deck != null:
			_tb_root.add_child(_inversion_deck)

	# ==========================================================================
	# 3. SLAB FIELDS (6 STATIONS)
	# ==========================================================================
	elif biome_id == "slabfields":
		if station_id == "foot":
			# The Anvil's Foot (+3,290 m): walk-in cold block-talus caves under megablocks + Anvil 2 km KSlab cliff south!
			for cave_spec: Array in [[138.0, 438.0, 14.5, 0.35], [196.0, 505.0, 17.0, -0.55]]:
				var cx_c := float(cave_spec[0])
				var cz_c := float(cave_spec[1])
				var cave_n := TbTerrain.build_sturzstrom_megablock_cave(float(cave_spec[2]), _pbr_mats["basalt_vesic"], 5131 + int(cx_c))
				cave_n.position = Vector3(cx_c, float(sampler.call("terrain_h", cx_c, cz_c)) - 0.35, cz_c)
				cave_n.rotation.y = float(cave_spec[3])
				_tb_root.add_child(cave_n)
				(_fh.get("structure_exclusions") as Array).append(Vector3(cx_c, cz_c, float(cave_spec[2]) * 0.65))

			# Wild Ghaunt-Oxen, Slabhorns, Flenser-Hound & Scree-Runners
			for oi_f: int in 4:
				_fh.call("spawn_ground_hexapod", _tb_root, sampler, "ghaunt-ox", 96.0 + float(oi_f) * 10.5, 395.0 + float(oi_f % 2) * 8.0, 0.3, 1.0, 9.0, 0.65)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "slabhorn", 168.0, 412.0, -0.7, 1.05, 8.0, 0.70)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "slabhorn", 178.0, 418.0, -0.5, 0.96, 8.0, 0.70)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "flenser-hound", 224.0, 488.0, -2.4, 1.0, 11.0, 1.30)
			_fh.call("spawn_rigged_frontier_endemics", _tb_root, sampler, [
				["scree_runner", 152.0, 462.0, 0.4, 0.0],
				["scree_runner", 158.0, 468.0, 0.8, 0.0],
				["chamber_climber", 142.0, 442.0, -1.1, 0.0],
			])
			add_flora.call("slab_sturzstrom_xeno", Vector2(155.0, 445.0), 195.0, 62, 51321, false)
			add_flora.call("slot_shade_drape", Vector2(165.0, 470.0), 145.0, 34, 51322, false)
			add_flora.call("frost_wax_wirebush", Vector2(135.0, 390.0), 185.0, 38, 51323, false)

		elif station_id == "leaner":
			# The Leaner (+2,110 -> +3,355 m): Bradyseismic 11.5 deg Tilted Watch-Ruin (`KNOWN_ISSUES.md` l. 20) + Spindle-Ostrukh caravan!
			_fh.call("build_leaning_bradyseism_watch_ruin", _tb_root, sampler, -945.0, -415.0, 11.5)
			_fh.call("place_bespoke_rig", _tb_root, sampler, "yuni_trailside", "Yuni_GateStencilMilestoneAndArcPost", -968.0, -428.0, 0.55, 0.14, 1.0, 4.5)
			_fh.call("spawn_yuni_livestock_and_caravan", _tb_root, sampler, Vector2(-962.0, -432.0), 0.52, true, false)
			for sp_l: Vector2 in [Vector2(-910.0, -455.0), Vector2(-875.0, -435.0)]:
				_fh.call("add_steam_wisp_column", _tb_root, Vector3(sp_l.x, float(sampler.call("terrain_h", sp_l.x, sp_l.y)), sp_l.y), Color(0.92, 0.88, 0.68, 0.14), 8.5, 3.0)
			for si_l: int in 3:
				_fh.call("spawn_ground_hexapod", _tb_root, sampler, "slabhorn", -885.0 + float(si_l) * 12.0, -378.0 + float(si_l) * 6.0, 0.8, 1.0, 9.0, 0.75)
			_fh.call("spawn_rigged_frontier_endemics", _tb_root, sampler, [
				["scree_runner", -922.0, -392.0, 0.5, 0.0],
				["scree_runner", -914.0, -386.0, 1.1, 0.0],
			])
			add_flora.call("slab_sturzstrom_xeno", Vector2(-915.0, -405.0), 195.0, 56, 51711, false)
			add_flora.call("fumarole_broodcone", Vector2(-895.0, -445.0), 95.0, 28, 51712, false)

		elif station_id == "halves":
			# The Halves (+3,102 -> +4,875 m): Yuni *Ranjos/Bushis* Outlaws' Seat (`PLAN.md` §12 & `NOTES.md` l. 128)!
			_fh.call("build_ranjos_outlaw_fortress", _tb_root, sampler, Vector2(335.0, 435.0), 0.38)
			# the fortress's beds (keep, musgum, tavern, two tents) count first; its rampart ring (about 21 m) is kept clear
			(_fh.get("structure_exclusions") as Array).append(Vector3(335.0, 435.0, 24.0))
			_house_camp(station_id, sampler, [["yuni", "rich_tower_house#0", 335.0, 435.0], ["yuni", "poor_musgum#0", 335.0, 435.0],
				["yuni", "trade_tavern#0", 335.0, 435.0], ["tents", "tn-dress-yuni#0", 335.0, 435.0], ["tents", "tn-dress-yuni#1", 335.0, 435.0]])
			_fh.call("spawn_yuni_livestock_and_caravan", _tb_root, sampler, Vector2(335.0, 435.0), 0.38, true, false)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "slabhorn", 405.0, 495.0, -0.9, 1.04, 9.0, 0.70)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "slabhorn", 416.0, 504.0, -1.2, 0.96, 9.0, 0.70)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "flenser-hound", 448.0, 535.0, -2.5, 1.0, 10.0, 1.35)
			_fh.call("spawn_rigged_frontier_endemics", _tb_root, sampler, [["scree_runner", 382.0, 468.0, 0.7, 0.0]])
			add_flora.call("slab_sturzstrom_xeno", Vector2(355.0, 455.0), 195.0, 58, 51811, false)
			add_flora.call("frost_wax_wirebush", Vector2(290.0, 385.0), 175.0, 36, 51812, false)

		elif station_id == "siphon-breach":
			# Slabfields Planned Station 4 — The Siphon-Breach (+2,040 m warm maar lake, +2,050.5 m travertine dam & Yuni oasis homestead)!
			_fh.call("build_yuni_homestead_compound", _tb_root, sampler, Vector2(-152.0, 32.0), 1.35, "oasis_bath")
			_fh.call("place_bespoke_rig", _tb_root, sampler, "yuni_trailside", "Yuni_GateStencilMilestoneAndArcPost", -124.0, 56.0, 1.2, 0.14, 1.0, 4.5)
			# Sculpted travertine rimstone terrace blocks accentuating the northern +2,050.5 m travertine dam crest
			for ti_sb: int in 7:
				var tx_sb := -34.0 + float(ti_sb) * 14.5
				var tz_sb := -154.0 + sin(float(ti_sb) * 0.9) * 5.5
				var ty_sb := float(sampler.call("terrain_h", tx_sb, tz_sb))
				var tmi := MeshInstance3D.new()
				tmi.name = "TravertineRimstoneApron_%d" % ti_sb
				tmi.mesh = TbTerrain.build_angular_basalt_block(Vector3(11.5, 1.4, 7.5), _pbr_mats["travertine_sill"], 5140 + ti_sb * 13)
				tmi.position = Vector3(tx_sb, ty_sb + 0.15, tz_sb)
				_tb_root.add_child(tmi)
			for sp_sb: Vector2 in [Vector2(-12.0, -136.0), Vector2(26.0, -128.0), Vector2(-68.0, -45.0)]:
				_fh.call("add_steam_wisp_column", _tb_root, Vector3(sp_sb.x, 2040.3, sp_sb.y), Color(0.92, 0.90, 0.84, 0.14), 10.0, 4.0)

			_fh.call("spawn_yuni_livestock_and_caravan", _tb_root, sampler, Vector2(-152.0, 32.0), 1.35, true, true)
			for bi_sb: int in 3:
				_fh.call("spawn_ground_hexapod", _tb_root, sampler, "pipe-borer", 196.0 + float(bi_sb) * 8.0, -32.0 + float(bi_sb) * 6.0, float(bi_sb), 1.0, 5.0, 0.70)

			# Northernmost 5-stage Woolly Siphon refuge grove around the warm maar shore + Yuni oasis crops!
			add_flora.call("woolly_siphon", Vector2(45.0, -148.0), 95.0, 14, 51421, false)
			add_flora.call("woolly_siphon", Vector2(142.0, -25.0), 75.0, 10, 51422, false)
			add_flora.call("wax_cistern_bellows", Vector2(95.0, -95.0), 135.0, 42, 51423, false)
			add_flora.call("yuni_crop_saffron_yam", Vector2(-162.0, -36.0), 58.0, 44, 51424, true, true, 1.35)
			add_flora.call("yuni_crop_grain", Vector2(-168.0, 96.0), 62.0, 48, 51425, true, true, 1.35)
			add_flora.call("yuni_crop_flax_woad", Vector2(-118.0, 88.0), 48.0, 34, 51426, true, true, 1.35)
			add_flora.call("yuni_homestead_tree", Vector2(-148.0, 28.0), 115.0, 22, 51427, true)

		elif station_id == "warp-head":
			# Slabfields Planned Station 5 — The Warp Head (+2,080 m rim -> +1,870 m pinching amphitheatre, living cables & silicified needles)!
			# 1. 14 Hydrothermal Silicified Loess/Tuff Tent-Rock Needles (`16..38 m`) along western fault terrace (`x in [-215..-128]`)!
			for ni_w: int in 14:
				var u1 := KRand.unit(KRand._hash3(5195, ni_w, 1, 7))
				var u2 := KRand.unit(KRand._hash3(5195, ni_w, 2, 7))
				var nx_w := lerpf(-212.0, -126.0, u1)
				var nz_w := lerpf(-165.0, 85.0, u2)
				var nh_w := lerpf(16.0, 36.0, KRand.unit(KRand._hash3(5195, ni_w, 3, 7)))
				var nr_w := nh_w * lerpf(0.18, 0.25, KRand.unit(KRand._hash3(5195, ni_w, 4, 7)))
				var nmi := MeshInstance3D.new()
				nmi.name = "SilicifiedLoessNeedle_%d" % ni_w
				nmi.mesh = TbTerrain.build_silicified_loess_needle(nh_w, nr_w, _pbr_mats["silicified_tuff"], 5195 + ni_w * 23)
				nmi.position = Vector3(nx_w, float(sampler.call("terrain_h", nx_w, nz_w)), nz_w)
				nmi.create_trimesh_collision()
				_tb_root.add_child(nmi)
				(_fh.get("structure_exclusions") as Array).append(Vector3(nx_w, nz_w, nr_w + 1.5))

			# 2. Southernmost Living-Cable Canopy (`Chordephytum ferreum`) & Cable-Stryders spanning the pinching amphitheatre throat!
			var wr_y := float(sampler.call("terrain_h", -112.0, 42.0))
			cables_built += _build_slot_cable_web(_tb_root, [
				[Vector3(-88.0, wr_y - 12.0, 82.0), Vector3(62.0, wr_y - 14.0, 78.0), false],
				[Vector3(-96.0, wr_y - 24.0, 46.0), Vector3(74.0, wr_y - 22.0, 42.0), false],
				[Vector3(-102.0, wr_y - 16.0, 4.0), Vector3(86.0, wr_y - 18.0, 8.0), false],
				[Vector3(-106.0, wr_y - 28.0, -42.0), Vector3(96.0, wr_y - 26.0, -36.0), false],
				[Vector3(-92.0, wr_y - 8.0, 62.0), Vector3(68.0, wr_y - 10.0, 58.0), true],
				[Vector3(-104.0, wr_y - 9.0, -18.0), Vector3(92.0, wr_y - 11.0, -14.0), true],
			], 51970, false, 3)

			_fh.call("place_bespoke_rig", _tb_root, sampler, "yuni_trailside", "LoomChasms_SpinnerCordAnchorBollard", -112.0, 52.0, 1.4, 0.14, 1.0, 5.5)
			_fh.call("place_yuni_piece", _tb_root, sampler, "tents", "tn-dress-yuni", -124.0, 62.0, 0.9, 0, 0.14, 6.0)
			_fh.call("place_trade_cargo", _tb_root, sampler, "spinner_cord", -117.0, 57.0, 0.3, 1.1)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "slabhorn", 122.0, 45.0, -1.8, 1.0, 9.0, 0.70)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "slabhorn", 132.0, 54.0, -2.1, 0.95, 9.0, 0.70)
			_fh.call("spawn_rigged_frontier_endemics", _tb_root, sampler, [
				["slot_glider", -12.0, 45.0, 0.1, 22.0],
				["scree_runner", -148.0, -35.0, 0.8, 0.0],
			])
			add_flora.call("cable_anchor_rosette", Vector2(-108.0, 25.0), 95.0, 30, 51981, false)
			add_flora.call("cable_epiphyte_cluster", Vector2(102.0, 20.0), 95.0, 26, 51982, false)
			add_flora.call("slot_shade_drape", Vector2(-14.0, 96.0), 58.0, 34, 51983, false, false, 0.0, 0.82)
			add_flora.call("brine_stromatolite", Vector2(16.0, -108.0), 42.0, 22, 51984, false)
			add_flora.call("slab_sturzstrom_xeno", Vector2(-165.0, -45.0), 115.0, 34, 51985, false)

		elif station_id == "relay-corridor":
			# Native Godot Ostrukh-Weave En-Echelon Relay Ramp & Yuni Qanat Homestead Transition!
			_fh.call("build_yuni_homestead_compound", _tb_root, sampler, Vector2(-84.0, 28.0), 0.32, "terrace_farm")
			_fh.call("place_bespoke_rig", _tb_root, sampler, "yuni_trailside", "Yuni_QanatMotherWellAndWindcatcher", 28.0, -72.0, -2.2, 0.16, 1.05, 6.5)
			_fh.call("place_bespoke_rig", _tb_root, sampler, "yuni_trailside", "Yuni_GateStencilMilestoneAndArcPost", -42.0, 8.0, 0.4, 0.14, 1.0, 4.5)
			_fh.call("spawn_yuni_livestock_and_caravan", _tb_root, sampler, Vector2(-84.0, 28.0), 0.32, true, true)
			# Wild Slabhorns & Ghaunt-Ox on the overlapping eastern tilted flood-basalt relay ramps!
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "slabhorn", 86.0, -18.0, -1.6, 1.04, 10.0, 0.72)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "slabhorn", 98.0, -8.0, -1.9, 0.96, 10.0, 0.72)
			_fh.call("spawn_ground_hexapod", _tb_root, sampler, "ghaunt-ox", 118.0, 46.0, -2.1, 1.0, 9.0, 0.60)
			add_flora.call("yuni_crop_grain", Vector2(-62.0, -48.0), 76.0, 56, 51991, true, true, 0.22)
			add_flora.call("yuni_crop_flax_woad", Vector2(-74.0, 108.0), 72.0, 48, 51992, true, true, 0.22)
			add_flora.call("yuni_crop_saffron_yam", Vector2(-152.0, -18.0), 66.0, 42, 51993, true, true, 0.22)
			add_flora.call("yuni_crop_helix_bean", Vector2(-148.0, 76.0), 58.0, 34, 51994, true, true, 0.22)
			add_flora.call("yuni_homestead_tree", Vector2(-72.0, 12.0), 135.0, 24, 51995, true)
			add_flora.call("slab_sturzstrom_xeno", Vector2(96.0, 10.0), 145.0, 48, 51996, false)
			add_flora.call("cable_anchor_rosette", Vector2(64.0, -52.0), 85.0, 24, 51997, false)

	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("hour") != null and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour"))
			var night_k := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
			_sync_tb_env((sky_v as Object).get("env") as Environment, biome_id, station_id, night_k)

	var sp_cnts: Dictionary = (_fh.get("species_counts") as Dictionary).duplicate()
	last_stats = {
		"biome": biome_id,
		"station": station_id,
		"upgraded_buckets": upgraded_buckets,
		"hydrated_sites": hydrated_sites,
		"homestead_pieces": int(_fh.get("homestead_count")),
		"census": camp_census.duplicate(true),
		"cables_built": cables_built,
		"cable_ends_walled": [_ends_walled, _ends_all],
		"alien_flora": int(flora_totals["alien"]),
		"yuni_flora": int(flora_totals["yuni"]),
		"stages": stage_coverage,
		"fauna": sp_cnts,
	}
	return last_stats


func _sync_tb_env(env: Environment, biome_id: String, station_id: String, night_k: float) -> void:
	if env == null:
		return
	var day_light := clampf(1.0 - night_k, 0.0, 1.0)
	var day_w := 1.0 - 0.88 * clampf(night_k, 0.0, 1.0)

	# Coupling SiphonInversionFogDeck cloud-sea & FogVolume shaders strictly to sun direction & daylight (`0` night glow!)
	if _inversion_deck != null and is_instance_valid(_inversion_deck):
		_inversion_deck.visible = day_light > 0.025
		var sun_dir := Vector3(0.42, 0.68, 0.60).normalized()
		var host_p := get_parent()
		if host_p != null:
			var sky_v: Variant = host_p.get("sky")
			if sky_v is Object and (sky_v as Object).get("sun") is DirectionalLight3D:
				var sun_n := (sky_v as Object).get("sun") as DirectionalLight3D
				sun_dir = sun_n.global_transform.basis.z.normalized()
				if sun_dir.y < -0.05:
					sun_dir = -sun_dir
		var cm: ShaderMaterial = _inversion_deck.get_meta("cloud_mat", null) as ShaderMaterial
		if cm != null:
			cm.set_shader_parameter("u_daylight", day_light)
			cm.set_shader_parameter("u_sun_dir", sun_dir)
		var fm: ShaderMaterial = _inversion_deck.get_meta("fog_vol_mat", null) as ShaderMaterial
		if fm != null:
			fm.set_shader_parameter("u_daylight", day_light)

	env.fog_enabled = true
	if biome_id == "siphon-pits" and station_id == "pitfloor":
		# Signature `+2,580 m` warm amber thermal-inversion hothouse fog lid (strictly zero emission at night!)
		env.fog_light_color = Color(0.84, 0.67, 0.42).lerp(Color(0.03, 0.03, 0.04), night_k)
		env.fog_density = 0.00038 * day_w
		env.fog_aerial_perspective = 0.32 * day_w
		env.volumetric_fog_enabled = day_light > 0.14
		env.volumetric_fog_density = 0.00035 * day_light
		env.volumetric_fog_length = 240.0
		env.volumetric_fog_albedo = Color(0.88, 0.72, 0.46)
	elif biome_id == "siphon-pits" and station_id in ["arete", "gjar-siphon-hinge", "scarp"]:
		# Crisp high-rim air above the maar inversion cloud-sea + localized FogVolume pooling inside the pits below!
		env.fog_light_color = Color(0.79, 0.83, 0.89).lerp(Color(0.025, 0.03, 0.04), night_k)
		env.fog_density = 0.00009 * day_w
		env.fog_aerial_perspective = 0.22 * day_w
		env.volumetric_fog_enabled = day_light > 0.14
		env.volumetric_fog_density = 0.00010 * day_light
		env.volumetric_fog_length = 240.0
		env.volumetric_fog_albedo = Color(0.88, 0.86, 0.82)
	elif biome_id == "siphon-pits" and station_id == "polynya":
		# Steaming winter-dawn frost smoke over Lake Ostrukh
		env.fog_light_color = Color(0.76, 0.84, 0.92).lerp(Color(0.03, 0.04, 0.05), night_k)
		env.fog_density = 0.00022 * day_w
		env.fog_aerial_perspective = 0.28 * day_w
		env.volumetric_fog_enabled = day_light > 0.14
		env.volumetric_fog_density = 0.00014 * day_light
		env.volumetric_fog_length = 240.0
		env.volumetric_fog_albedo = Color(0.84, 0.90, 0.96)
	else:
		# Crisp sun-sculpted flood-basalt chasm, halite playa, and high tilted-slab air
		env.fog_light_color = Color(0.78, 0.81, 0.86).lerp(Color(0.025, 0.03, 0.04), night_k)
		env.fog_density = 0.00010 * day_w
		env.fog_aerial_perspective = 0.22 * day_w
		env.volumetric_fog_enabled = false
	# STRICT ZERO NIGHT-HAZE GLOW INVARIANT
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0


static func _pt_agl(sampler: RefCounted, wx: float, wz: float, agl: float) -> Vector3:
	var gh := float(sampler.call("terrain_h", wx, wz)) if sampler != null else 0.0
	var wh := float(sampler.call("water_h", wx, wz)) if sampler != null else -1e9
	return Vector3(wx, maxf(gh, wh) + agl, wz)


static func curated_hero_override(biome_id: String, station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	if biome_id == "loom-chasms":
		if station_id == "loom":
			var rim_y := float(sampler.call("terrain_h", 1005.0, -40.0))
			return {"eye": _pt_agl(sampler, 954.0, -4.0, 9.5), "target": Vector3(1142.0, rim_y - 15.0, -46.0)}
		if station_id == "cradle":
			return {"eye": _pt_agl(sampler, -736.0, 738.0, 10.5), "target": _pt_agl(sampler, -540.0, 610.0, 4.0)}
		if station_id == "spindle-fan":
			var slot_y := float(sampler.call("terrain_h", 98.0, -25.0))
			return {"eye": _pt_agl(sampler, -102.0, 22.0, 11.5), "target": Vector3(138.0, slot_y - 10.0, -24.0)}
		if station_id == "monocline":
			return {"eye": _pt_agl(sampler, -454.0, -62.0, 9.5), "target": _pt_agl(sampler, -328.0, -142.0, 3.0)}
		if station_id == "caelum":
			return {"eye": _pt_agl(sampler, 206.0, -124.0, 8.0), "target": _pt_agl(sampler, 420.0, -310.0, 6.0)}
		if station_id == "whiteloom":
			return {"eye": _pt_agl(sampler, -664.0, -618.0, 6.5), "target": _pt_agl(sampler, -598.0, -560.0, 1.5)}
	elif biome_id == "siphon-pits":
		if station_id == "pitfloor":
			return {"eye": _pt_agl(sampler, 192.0, -126.0, 6.8), "target": _pt_agl(sampler, 258.0, -212.0, 8.5)}
		if station_id == "terraces":
			return {"eye": _pt_agl(sampler, 224.0, 162.0, 9.5), "target": _pt_agl(sampler, 142.0, 48.0, 2.5)}
		if station_id == "polynya":
			return {"eye": _pt_agl(sampler, 622.0, -72.0, 11.5), "target": Vector3(895.0, 1852.5, -8.0)}
		if station_id == "scarp":
			return {"eye": _pt_agl(sampler, -626.0, -158.0, 9.5), "target": _pt_agl(sampler, -505.0, -232.0, 4.0)}
		if station_id == "arete":
			return {"eye": _pt_agl(sampler, 16.0, -0.8, 6.8), "target": Vector3(-46.0, 4265.2, 1.0)}
		if station_id == "gjar-siphon-hinge":
			var maar_y := float(sampler.call("terrain_h", 102.0, -68.0))
			return {"eye": _pt_agl(sampler, -31.0, -92.0, 8.5), "target": Vector3(78.0, maar_y + 24.0, -38.0)}
	elif biome_id == "slabfields":
		if station_id == "foot":
			return {"eye": _pt_agl(sampler, 116.0, 362.0, 7.5), "target": _pt_agl(sampler, 168.0, 520.0, 34.0)}
		if station_id == "leaner":
			return {"eye": _pt_agl(sampler, -974.0, -438.0, 5.8), "target": _pt_agl(sampler, -905.0, -395.0, 8.0)}
		if station_id == "halves":
			return {"eye": _pt_agl(sampler, 294.0, 396.0, 9.5), "target": _pt_agl(sampler, 415.0, 505.0, 14.0)}
		if station_id == "siphon-breach":
			return {"eye": _pt_agl(sampler, -188.0, 52.0, 12.0), "target": Vector3(35.0, 2046.0, -112.0)}
		if station_id == "warp-head":
			var wr_y := float(sampler.call("terrain_h", -112.0, 42.0))
			return {"eye": _pt_agl(sampler, -146.0, 92.0, 10.5), "target": Vector3(-8.0, wr_y - 18.0, 24.0)}
		if station_id == "relay-corridor":
			return {"eye": _pt_agl(sampler, -112.0, 46.0, 9.5), "target": _pt_agl(sampler, 76.0, -12.0, 6.0)}
	return {}



## THE CAMPS' CENSUS (openworld/se-basins/settlements.json): the settlement a station's builder draws the heart of, housed round it in
## its culture's dwellings by krator/station_camps.gd, through this builder's own place_yuni_piece (its seating and hillside plinths)
const CAMPS := {
	# the pass is a ravine under the fault wall: its houses stand on place_yuni_piece's ashlar terrace plinths (6 m of fall)
	"scarp": [{"id": "scarp-toll", "people": 40, "at": Vector2(-585.0, -185.0), "side": 0, "step": 6.0, "reach": 240.0,
		"homes": [["yuni", "poor_mud_house#0", 6], ["yuni", "poor_shack#0", 4], ["yuni", "poor_mud_house#1", 6]]}],
	"halves": [{"id": "halves-outlaws", "people": 80, "at": Vector2(335.0, 435.0), "side": 0,
		"homes": [["yuni", "poor_musgum#1", 5], ["tents", "tn-dress-yuni#0", 5], ["yuni", "poor_shack#1", 4], ["tents", "tn-dress-yuni#1", 5]]}],
}
var camp_census := {}


func _house_camp(station_id: String, sampler: RefCounted, set_pieces: Array) -> void:
	var spawn := func(kit: String, key: String, x: float, z: float, yaw: float) -> Node3D:
		return _fh.call("place_yuni_piece", _tb_root, sampler, kit, key.get_slice("#", 0), x, z, yaw, int(key.get_slice("#", 1)), 0.24, 0.0)
	var got := StationCamps.house(_tb_root, station_id, CAMPS.get(station_id, []), {}, set_pieces, sampler,
		_fh.get("structure_exclusions") as Array, null, 2000.0, Callable(), spawn)
	camp_census.merge(got.groups as Dictionary, true)


static func extra_station_pois(biome_id: String, station_id: String, sampler: RefCounted) -> Array:
	var out: Array = []
	if sampler == null:
		return out
	var hero := curated_hero_override(biome_id, station_id, sampler)
	if hero.has("eye") and hero.has("target"):
		out.append({"label": "[Hero] %s / %s" % [biome_id, station_id], "eye": hero["eye"], "target": hero["target"], "walk": false})

	if biome_id == "loom-chasms":
		if station_id == "loom":
			var ry := float(sampler.call("terrain_h", 1005.0, -40.0))
			out.append({"label": "[Cables] Living KSPAN Catenary & Cable-Stryders", "eye": Vector3(1038.0, ry - 9.0, -56.0), "target": Vector3(1118.0, ry - 20.0, -42.0), "walk": false})
			out.append({"label": "[Yuni] Rim Spinner-Cord Hoist & Reels", "eye": _pt_agl(sampler, 962.0, -8.0, 3.2), "target": _pt_agl(sampler, 984.0, -22.0, 1.8), "walk": false})
		elif station_id == "cradle":
			out.append({"label": "[Homestead] Weavers' Cradle Yuni Village & Caravan", "eye": _pt_agl(sampler, -712.0, 666.0, 3.8), "target": _pt_agl(sampler, -692.0, 694.0, 2.0), "walk": false})
			out.append({"label": "[Crops] 5-Stage Yuni Grain & Flax-Woad Terraces", "eye": _pt_agl(sampler, -465.0, 585.0, 4.2), "target": _pt_agl(sampler, -412.0, 552.0, 1.2), "walk": false})
		elif station_id == "spindle-fan":
			var sy := float(sampler.call("terrain_h", 98.0, -25.0))
			out.append({"label": "[Homestead] Spindle Fan Yuni Compound & Ghaunt-Oxen", "eye": _pt_agl(sampler, -84.0, -36.0, 3.8), "target": _pt_agl(sampler, -56.0, -16.0, 2.2), "walk": false})
			out.append({"label": "[Transition] Monocline Cableway Hoist & Slot", "eye": _pt_agl(sampler, 74.0, -4.0, 4.5), "target": Vector3(148.0, sy - 16.0, -28.0), "walk": false})
		elif station_id == "monocline":
			out.append({"label": "[Geode] Walk-In Split Amethyst Geode", "eye": _pt_agl(sampler, -333.5, -135.2, 2.1), "target": _pt_agl(sampler, -328.0, -142.0, 1.5), "walk": false})
		elif station_id == "caelum":
			out.append({"label": "[Fumarole] Brood-Cones & Sulfur Condenser", "eye": _pt_agl(sampler, 224.0, -144.0, 3.0), "target": _pt_agl(sampler, 242.0, -160.0, 1.6), "walk": false})
		elif station_id == "whiteloom":
			out.append({"label": "[Fauna] Danakil Brine Lens & Halite-Sifters", "eye": _pt_agl(sampler, -648.0, -592.0, 3.2), "target": _pt_agl(sampler, -615.0, -575.0, 1.0), "walk": false})
	elif biome_id == "siphon-pits":
		if station_id == "pitfloor":
			out.append({"label": "[Inversion] +2,580 m Amber Thermal Lid Overlook", "eye": Vector3(-340.0, 2678.0, -520.0), "target": Vector3(208.0, 2525.0, -192.0), "walk": false})
			out.append({"label": "[Geode] Walk-In Amethyst Geode Druze Vault", "eye": _pt_agl(sampler, 190.2, -144.8, 2.0), "target": _pt_agl(sampler, 184.0, -152.0, 1.5), "walk": false})
			out.append({"label": "[Works] Pit-Head 04 Sulfur-Wax Cauldron & Woolly Siphons", "eye": _pt_agl(sampler, 218.0, -176.0, 3.6), "target": _pt_agl(sampler, 238.0, -196.0, 4.5), "walk": false})
			out.append({"label": "[Fauna] Basalt Pipe-Borer Warren", "eye": _pt_agl(sampler, 254.0, -156.0, 2.6), "target": _pt_agl(sampler, 272.0, -168.0, 0.9), "walk": false})
		elif station_id == "terraces":
			out.append({"label": "[Plough] Yoked Woolly Ghaunt-Ox Terrace Team", "eye": _pt_agl(sampler, 138.0, 52.0, 2.6), "target": _pt_agl(sampler, 149.5, 61.5, 1.2), "walk": false})
		elif station_id == "polynya":
			out.append({"label": "[Quay] Machine-Wax Ice Sledge & Frost-Smoke Bay", "eye": _pt_agl(sampler, 768.0, -28.0, 3.4), "target": Vector3(835.0, 1851.5, -8.0), "walk": false})
		elif station_id == "scarp":
			out.append({"label": "[Herd] Wild Migrating Woolly Ghaunt-Oxen", "eye": _pt_agl(sampler, -536.0, -226.0, 3.2), "target": _pt_agl(sampler, -506.0, -246.0, 1.6), "walk": false})
		elif station_id == "arete":
			out.append({"label": "[Inversion] Twin-Maar Cloud-Sea Overlook", "eye": Vector3(34.0, 4282.0, -3.5), "target": Vector3(-240.0, 4188.0, -36.0), "walk": false})
			out.append({"label": "[Gantry] Arete Rim Windlass & Flenser-Hounds", "eye": _pt_agl(sampler, -22.0, -0.8, 2.6), "target": _pt_agl(sampler, -46.0, 1.6, 2.0), "walk": false})
		elif station_id == "gjar-siphon-hinge":
			out.append({"label": "[Hinge] Breached Amethyst Vug & Pioneer Maar", "eye": _pt_agl(sampler, -36.0, 22.0, 3.2), "target": _pt_agl(sampler, -22.0, 8.0, 1.4), "walk": false})
			out.append({"label": "[Homestead] Yuni Roper Relay & Yoked Ghaunt-Oxen", "eye": _pt_agl(sampler, -124.0, -104.0, 4.2), "target": _pt_agl(sampler, -96.0, -82.0, 2.2), "walk": false})
	elif biome_id == "slabfields":
		if station_id == "foot":
			out.append({"label": "[Cave] Walk-In Sturzstrom Megablock Shelter", "eye": _pt_agl(sampler, 124.0, 422.0, 2.8), "target": _pt_agl(sampler, 138.0, 438.0, 2.6), "walk": false})
		elif station_id == "leaner":
			out.append({"label": "[Bradyseism] 11.5 deg Tilted Watch-Station Ruin", "eye": _pt_agl(sampler, -964.0, -430.0, 3.4), "target": _pt_agl(sampler, -945.0, -415.0, 3.5), "walk": false})
		elif station_id == "halves":
			out.append({"label": "[Outlaws] Ranjos Outlaw Seat Courtyard & Trophies", "eye": _pt_agl(sampler, 336.0, 464.0, 3.6), "target": _pt_agl(sampler, 335.0, 435.0, 2.8), "walk": false})
		elif station_id == "siphon-breach":
			out.append({"label": "[Dam] Travertine Sill & Northern Woolly Siphon Grove", "eye": _pt_agl(sampler, -28.0, -172.0, 4.2), "target": _pt_agl(sampler, 38.0, -148.0, 5.5), "walk": false})
		elif station_id == "warp-head":
			out.append({"label": "[Needles] Hydrothermal Silicified Loess Spires", "eye": _pt_agl(sampler, -112.0, -18.0, 4.5), "target": _pt_agl(sampler, -168.0, -42.0, 12.0), "walk": false})
		elif station_id == "relay-corridor":
			out.append({"label": "[Qanat] Mother-Well Windcatcher & Relay Ramps", "eye": _pt_agl(sampler, 6.0, -88.0, 3.6), "target": _pt_agl(sampler, 52.0, -48.0, 3.5), "walk": false})
	return out

