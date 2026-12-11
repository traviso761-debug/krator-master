extends Node3D
## XANADU OPEN-WORLD FAUNA STREAMER, DETERMINISTIC CELL PLANNER, FOOD-WEB LEDGER & DANGER HOOKS
## (`godot/xanadu/xa_fauna_world.gd` — Milestone X7 / Sub-Session 08 Plug-In Module).
##
## Implements the full open-world contract for `res://xanadu_open.tscn`, `res://xanadu_sphere.tscn`,
## `xsphere/xs_encounters.gd`, `xsphere/xs_danger.gd`, and `08-ECOLOGY-WEATHER.md`:
##   1. Continuous sphere-frame physical field evaluation (`P(y) = 1.60 * exp(-y / 8000)`, elevation,
##      slope, water depth, rainfall, temperature, polygon ID, and town/trail clearance) backed by the
##      git-tracked `res://data/xanadu-sphere/` rasters AND live `XaRegion` (`region.height_at`, `region.lake_at`).
##   2. Order-free deterministic `64 x 64 m` sphere-cell herd planner via `KRand.hash` (`plan_cell`, `plan_box`)
##      so any tile visit order produces bit-identical herds, plus pure minute-indexed poses (`pose_at_minute`).
##   3. Floating-origin ring-pooled `Node3D` streamer parented under `SceneAnchor` (`280 m` active / `320 m`
##      recycle for walkers & swimmers; `620 m` active / `680 m` recycle for soaring `bone_eater` & `lake_plesiosaur`),
##      stepping animations at `60 Hz` (`< 90 m`), `20 Hz` (`90-200 m`), and `6 Hz` (`> 200 m`).
##   4. Non-flat `XsDanger` (`KPARAMS.encounterRate` parity) predator encounter sources (`cloud_leopard`, `gapebill`)
##      coupled directly to live food-web populations (`register_encounter_sources`).
##   5. Annual Lotka-Volterra / carrying-capacity food-web & harvest ledger (`make_default_ledger`,
##      `step_food_web_days`) satisfying `08-ECOLOGY-WEATHER.md`'s equilibrium + predator-removal negative checks.

const XaFauna := preload("res://xanadu/xa_fauna.gd")
const KRand := preload("res://tests/rand/krand.gd")
const XsDanger := preload("res://xsphere/xs_danger.gd")

const SPHERE_DIR := "res://data/xanadu-sphere/"
const WORLD_SEED := 0x58414E38
const XANADU_POLY_IDX := 1
const OPAL_VALLEY_POLY_IDX := 2
const OIDONG_POLY_IDX := 3
const GODSHEARTH_POLY_IDX := 5
const HIGH_RIFT_POLY_IDX := 7
const ACTIVE_SPHERE_POLYGONS: Array[int] = [1, 2, 3, 5, 7]
const CELL_M := 64.0
const ACTIVE_R := 280.0
const RECYCLE_R := 320.0
const FAR_ACTIVE_R := 620.0
const FAR_RECYCLE_R := 680.0
const FAR_SPECIES: Array[String] = ["bone_eater", "fin_owl", "lake_plesiosaur"]

## Canonical scale-model `5.1` hydrothermal vent fields `[px, py, radius_m, peak_heat_c, poly_idx]`:
##   - God's Hearth caldera vent lines (`poly 5`: Grand Prismatic, Outlet, Vent Grove, Terraces)
##   - Oidong North-Rim Cold Hearths (`poly 3`: `biomes/hearths/PLAN.md` §5 `1186,1591` & `1097,1583`)
##   - High Rift Caldron, Lake Verdigris & Singing Gjar fissure vents (`poly 7`)
const GEOTHERMAL_VENTS_PX: Array[Array] = [
	[846.0, 1394.0, 18000.0, 62.0, 5],
	[839.0, 1398.0, 12000.0, 54.0, 5],
	[851.0, 1392.0, 14000.0, 58.0, 5],
	[856.0, 1405.0, 11000.0, 48.0, 5],
	[1186.0, 1591.0, 4200.0, 56.0, 3],
	[1097.0, 1583.0, 3600.0, 48.0, 3],
	[1359.0, 1670.0, 7500.0, 52.0, 7],
	[1458.0, 1658.0, 6200.0, 48.0, 7],
	[1572.0, 1643.0, 5400.0, 44.0, 7],
]

const SALT_SPAWN := 0x7101
const SALT_SPECIES := 0x7102
const SALT_COUNT := 0x7103
const SALT_POSX := 0x7104
const SALT_POSZ := 0x7105
const SALT_YAW := 0x7106
const SALT_SCALE := 0x7107
const SALT_VAR := 0x7108
const SALT_WAY := 0x7109

## Deep lake centres in sphere metres `(sx, sz)` east/south of `px 960, 1540` (`1` solitary `lake_plesiosaur` cell each!):
##   - Lake Erehwon (`px 862, 1502` -> `sx = -196000, sz = -76000`, depth ~924 m)
##   - Lake Gihon (`px 960, 1597` -> `sx = 0, sz = 114000`, depth ~154 m)
##   - Opal Lake (`px 987, 1644` -> `sx = 54000, sz = 208000`, depth ~55 m)
const PLESIOSAUR_CELLS: Array[Vector2i] = [
	Vector2i(-3063, -1188),
	Vector2i(0, 1781),
	Vector2i(843, 3250),
]

## `XsDanger`-compatible predator kinds (`sight_km`, `roam_kmh`, `engage`, `nerve`, 24-hour `activity` curve).
const PREDATOR_KINDS: Dictionary = {
	"cloud_leopard": {
		"sight_km": 0.65,
		"roam_kmh": 1.8,
		"engage": 0.65,
		"nerve": 1.35,
		"activity": [
			0.55, 0.45, 0.40, 0.45, 0.75, 1.00, 0.95, 0.70, 0.35, 0.25, 0.20, 0.20,
			0.20, 0.20, 0.25, 0.40, 0.70, 0.95, 1.00, 0.85, 0.70, 0.65, 0.60, 0.55,
		],
	},
	"gapebill": {
		"sight_km": 0.85,
		"roam_kmh": 1.2,
		"engage": 0.82,
		"nerve": 0.95,
		"activity": [
			0.45, 0.40, 0.35, 0.35, 0.50, 0.70, 0.85, 0.90, 0.85, 0.75, 0.70, 0.65,
			0.65, 0.70, 0.75, 0.85, 0.90, 0.95, 0.85, 0.70, 0.60, 0.55, 0.50, 0.45,
		],
	},
	"hearth_stalker": {
		"sight_km": 0.55,
		"roam_kmh": 1.4,
		"engage": 0.78,
		"nerve": 1.15,
		"activity": [
			0.95, 0.98, 1.00, 0.95, 0.80, 0.55, 0.25, 0.14, 0.10, 0.08, 0.08, 0.08,
			0.08, 0.08, 0.10, 0.15, 0.30, 0.60, 0.85, 0.95, 1.00, 1.00, 0.98, 0.96,
		],
	},
}

const DEFAULT_PARTY_RULE: Dictionary = {"size_ref": 4.0, "size_exp": 0.5, "sneak_k": 0.6}

## Canonical mountain/scarp predator encounter stretches in scale-model `5.1` px (`2 km/px`).
const PREDATOR_SOURCES: Array[Dictionary] = [
	{
		"id": "xa_pred_leopard_thalaba_hearth",
		"kind": "cloud_leopard",
		"species": "cloud_leopard",
		"band": "xanadu_wild_leopard",
		"label": "Xanadu Cloud Leopard",
		"people": "wildlife",
		"tiers": [],
		"base_groups": 3.0,
		"groups": 3.0,
		"size": [1, 2],
		"along": [[843.0, 1489.0], [840.0, 1463.0], [839.0, 1398.0]],
		"reach_km": 3.5,
		"reach_m": 3500.0,
		"skill": 0.62,
	},
	{
		"id": "xa_pred_leopard_strongbow_scarp",
		"kind": "cloud_leopard",
		"species": "cloud_leopard",
		"band": "xanadu_wild_leopard",
		"label": "Scarp Cloud Leopard",
		"people": "wildlife",
		"tiers": [],
		"base_groups": 3.0,
		"groups": 3.0,
		"size": [1, 2],
		"along": [[962.0, 1562.0], [989.0, 1600.0], [1001.0, 1596.0]],
		"reach_km": 3.5,
		"reach_m": 3500.0,
		"skill": 0.62,
	},
	{
		"id": "xa_pred_gapebill_twins_alph",
		"kind": "gapebill",
		"species": "gapebill",
		"band": "xanadu_wild_gapebill",
		"label": "Highland Gapebill",
		"people": "wildlife",
		"tiers": [],
		"base_groups": 2.0,
		"groups": 2.0,
		"size": [1, 2],
		"along": [[908.0, 1535.0], [938.0, 1496.0], [1018.0, 1492.0]],
		"reach_km": 4.0,
		"reach_m": 4000.0,
		"skill": 0.72,
	},
	{
		"id": "xa_pred_gapebill_gold_march",
		"kind": "gapebill",
		"species": "gapebill",
		"band": "xanadu_wild_gapebill",
		"label": "Brow-Crag Gapebill",
		"people": "wildlife",
		"tiers": [],
		"base_groups": 2.0,
		"groups": 2.0,
		"size": [1, 2],
		"along": [[912.0, 1640.0], [917.0, 1648.0], [1016.0, 1655.0]],
		"reach_km": 4.0,
		"reach_m": 4000.0,
		"skill": 0.72,
	},
	{
		"id": "gh_pred_hearth_stalker_caldera",
		"kind": "hearth_stalker",
		"species": "hearth_stalker",
		"band": "godshearth_coal_moss_stalker",
		"label": "Caldera Hearth-Stalker",
		"people": "wildlife",
		"tiers": [],
		"base_groups": 3.0,
		"groups": 3.0,
		"size": [1, 2],
		"along": [[839.0, 1398.0], [846.0, 1394.0], [856.0, 1405.0]],
		"reach_km": 4.5,
		"reach_m": 4500.0,
		"skill": 0.68,
	},
	{
		"id": "ov_pred_leopard_laitwal_terraces",
		"kind": "cloud_leopard",
		"species": "cloud_leopard",
		"band": "opalvalley_terrace_leopard",
		"label": "Sinter-Scarp Cloud Leopard",
		"people": "wildlife",
		"tiers": [],
		"base_groups": 2.5,
		"groups": 2.5,
		"size": [1, 2],
		"along": [[1012.0, 1650.0], [1024.0, 1648.0], [1044.0, 1666.0]],
		"reach_km": 3.5,
		"reach_m": 3500.0,
		"skill": 0.62,
	},
	{
		"id": "hr_pred_gapebill_singing_gjar",
		"kind": "gapebill",
		"species": "gapebill",
		"band": "highrift_horst_gapebill",
		"label": "High-Rift Horst Gapebill",
		"people": "wildlife",
		"tiers": [],
		"base_groups": 2.2,
		"groups": 2.2,
		"size": [1, 2],
		"along": [[1359.0, 1670.0], [1475.0, 1658.0], [1572.0, 1643.0]],
		"reach_km": 4.2,
		"reach_m": 4200.0,
		"skill": 0.74,
	},
]

# Sphere raster state
var rasters_loaded: bool = false
var meta: Dictionary = {}
var _nx: int = 0
var _nz: int = 0
var _m_per_px: float = 2000.0
var _lo: float = -2637.9
var _hi: float = 24822.5
var _box_x0: float = 744.0
var _box_y0: float = 1272.0
var _origin_px := Vector2(960.0, 1540.0)
var _heights := PackedFloat32Array()
var _wlevels := PackedFloat32Array()
var _wmask := PackedByteArray()
var _rain_mm := PackedFloat32Array()
var _temp_c := PackedFloat32Array()
var _poly_idx := PackedByteArray()
var _inside := PackedByteArray()
var _towns: Array[Dictionary] = []

# Live `xanadu_open.gd` streaming state
var fauna_lib: RefCounted = null
var host_scene: Node = null
var region: RefCounted = null
var cam: Camera3D = null
var world_seed: int = WORLD_SEED
var only_xanadu_polygon: bool = false
var allow_ecotone_neighbours: bool = true

var _tex_cache: Dictionary = {}
var _active_cells: Dictionary = {} # Vector2i -> Array[Dictionary] (spawned actor records)
var _rig_pool: Dictionary = {}     # species -> Array[Dictionary] (recycled unparented rigs)
var _scan_accum: float = 99.0
var _clock: float = 0.0
var _frame_i: int = 0
var stats: Dictionary = {
	"active_cells": 0,
	"active_animals": 0,
	"pooled_rigs": 0,
	"species_live": {},
}


# ==============================================================================
# 1. SPHERE RASTER LOADER & CONTINUOUS PHYSICAL FIELD SAMPLER
# ==============================================================================

func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	var key: String = abs_path + "|" + role
	if _tex_cache.has(key):
		return _tex_cache[key]
	if not FileAccess.file_exists(abs_path):
		_tex_cache[key] = null
		return null
	var t: Texture2D = KratorCook.texture_file(abs_path, role)
	_tex_cache[key] = t
	return t


func load_sphere_rasters(dir_path: String = SPHERE_DIR) -> bool:
	if rasters_loaded:
		return true
	if not FileAccess.file_exists(dir_path + "meta.json"):
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir_path + "meta.json"))
	if not (parsed is Dictionary):
		return false
	meta = parsed as Dictionary
	_m_per_px = float(meta.get("m_per_sample", 2000.0))
	var hinfo: Dictionary = meta.get("height", {})
	_lo = float(hinfo.get("lo", -2637.9))
	_hi = float(hinfo.get("hi", 24822.5))
	var box: Array = meta.get("box_px", [744, 1272, 1643, 1721])
	_box_x0 = float(box[0])
	_box_y0 = float(box[1])
	var opx: Array = meta.get("origin_px", [960, 1540])
	_origin_px = Vector2(float(opx[0]), float(opx[1]))

	var himg := Image.new()
	if himg.load(dir_path + "height.png") != OK:
		return false
	_nx = himg.get_width()
	_nz = himg.get_height()
	var n_tot: int = _nx * _nz
	_heights.resize(n_tot)
	_wlevels.resize(n_tot)
	_wmask.resize(n_tot)
	_rain_mm.resize(n_tot)
	_temp_c.resize(n_tot)
	_poly_idx.resize(n_tot)
	_inside.resize(n_tot)

	var wimg := Image.new()
	var has_w: bool = wimg.load(dir_path + "water.png") == OK and wimg.get_width() == _nx
	var limg := Image.new()
	var has_l: bool = limg.load(dir_path + "wlevel_smooth.png") == OK and limg.get_width() == _nx
	if not has_l:
		has_l = limg.load(dir_path + "wlevel.png") == OK and limg.get_width() == _nx
	var rimg := Image.new()
	var has_r: bool = rimg.load(dir_path + "rain.png") == OK and rimg.get_width() == _nx
	var timg := Image.new()
	var has_t: bool = timg.load(dir_path + "temp.png") == OK and timg.get_width() == _nx
	var pimg := Image.new()
	var has_p: bool = pimg.load(dir_path + "polygons.png") == OK and pimg.get_width() == _nx
	var iimg := Image.new()
	var has_i: bool = iimg.load(dir_path + "inside.png") == OK and iimg.get_width() == _nx

	for z: int in range(_nz):
		for x: int in range(_nx):
			var idx: int = z * _nx + x
			var h: float = _lo + himg.get_pixel(x, z).r * (_hi - _lo)
			_heights[idx] = h
			_wmask[idx] = 1 if (has_w and wimg.get_pixel(x, z).r > 0.5) else 0
			_wlevels[idx] = (_lo + limg.get_pixel(x, z).r * (_hi - _lo)) if has_l else h
			_rain_mm[idx] = (rimg.get_pixel(x, z).r if has_r else 0.35) * 4000.0
			_temp_c[idx] = (timg.get_pixel(x, z).r if has_t else 0.45) * 255.0 - 90.0
			_poly_idx[idx] = int(roundf(pimg.get_pixel(x, z).r * 255.0)) if has_p else 1
			_inside[idx] = 1 if (not has_i or iimg.get_pixel(x, z).r > 0.5) else 0

	_towns.clear()
	if FileAccess.file_exists(dir_path + "towns.json"):
		var tdoc: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir_path + "towns.json"))
		if tdoc is Dictionary:
			for tv: Variant in (tdoc as Dictionary).get("towns", []):
				var tr := tv as Dictionary
				_towns.append({
					"id": str(tr.get("id", "")),
					"name": str(tr.get("name", "")),
					"kind": str(tr.get("kind", "town")),
					"sx": float(tr.get("x", 0.0)),
					"sz": float(tr.get("z", 0.0)),
					"core_r": 950.0 if str(tr.get("kind", "")) in ["city", "arcology"] else 420.0,
				})
	rasters_loaded = true
	return true


func px_to_sphere(px: float, py: float) -> Vector2:
	return Vector2((px - _origin_px.x) * _m_per_px, (py - _origin_px.y) * _m_per_px)


static func pressure_atm(elev_m: float) -> float:
	return 1.60 * exp(-elev_m / 8000.0)


func _bilerp(arr: PackedFloat32Array, fx: float, fz: float) -> float:
	var x0: int = clampi(int(floorf(fx)), 0, _nx - 1)
	var z0: int = clampi(int(floorf(fz)), 0, _nz - 1)
	var x1: int = mini(x0 + 1, _nx - 1)
	var z1: int = mini(z0 + 1, _nz - 1)
	var tx: float = clampf(fx - float(x0), 0.0, 1.0)
	var tz: float = clampf(fz - float(z0), 0.0, 1.0)
	var v00: float = arr[z0 * _nx + x0]
	var v10: float = arr[z0 * _nx + x1]
	var v01: float = arr[z1 * _nx + x0]
	var v11: float = arr[z1 * _nx + x1]
	return lerpf(lerpf(v00, v10, tx), lerpf(v01, v11, tx), tz)


## Evaluate all continuous physical & settlement fields at sphere coordinates `(sx, sz)` (metres from `px 960, 1540`).
func sample_sphere(sx: float, sz: float) -> Dictionary:
	var elev_m: float = 0.0
	var water_h: float = -99999.0
	var water_depth: float = 0.0
	var slope_deg: float = 4.0
	var rain_mm: float = 1150.0
	var temp_c: float = 18.0
	var poly_idx: int = 1
	var inside: bool = true

	if rasters_loaded and _nx > 1 and _nz > 1:
		var px: float = _origin_px.x + sx / _m_per_px
		var py: float = _origin_px.y + sz / _m_per_px
		var fx: float = px - _box_x0
		var fz: float = py - _box_y0
		if fx < 0.0 or fz < 0.0 or fx >= float(_nx - 1) or fz >= float(_nz - 1):
			inside = false
			poly_idx = 0
		else:
			var ix: int = clampi(int(roundf(fx)), 0, _nx - 1)
			var iz: int = clampi(int(roundf(fz)), 0, _nz - 1)
			var n_idx: int = iz * _nx + ix
			poly_idx = int(_poly_idx[n_idx])
			inside = (_inside[n_idx] > 0) and (poly_idx > 0)
			elev_m = _bilerp(_heights, fx, fz)
			rain_mm = _bilerp(_rain_mm, fx, fz)
			temp_c = _bilerp(_temp_c, fx, fz)
			var hx1: float = _bilerp(_heights, minf(fx + 0.5, float(_nx - 1)), fz)
			var hx0: float = _bilerp(_heights, maxf(fx - 0.5, 0.0), fz)
			var hz1: float = _bilerp(_heights, fx, minf(fz + 0.5, float(_nz - 1)))
			var hz0: float = _bilerp(_heights, fx, maxf(fz - 0.5, 0.0))
			var grad: float = Vector2(hx1 - hx0, hz1 - hz0).length() / _m_per_px
			slope_deg = rad_to_deg(atan(grad * 2.2))
			if _wmask[n_idx] > 0:
				water_h = _bilerp(_wlevels, fx, fz)
				water_depth = maxf(0.5, water_h - elev_m)

	# Overlay exact fine-grid drawn terrain & lake surfaces when `region` (`XaRegion`) is bound!
	if region != null:
		var sc: Vector2 = region.call("sphere_to_scene", sx, sz) as Vector2
		var rh: float = float(region.call("height_at", sc.x, sc.y))
		if is_finite(rh):
			var rx1: float = float(region.call("height_at", sc.x + 8.0, sc.y))
			var rz1: float = float(region.call("height_at", sc.x, sc.y + 8.0))
			slope_deg = rad_to_deg(atan(Vector2(rx1 - rh, rz1 - rh).length() / 8.0))
			elev_m = rh
			var lk: Dictionary = region.call("lake_at", sc.x, sc.y) as Dictionary
			if not lk.is_empty():
				water_h = float(lk.get("level", rh))
				water_depth = maxf(0.0, water_h - rh)
			else:
				water_depth = maxf(0.0, water_h - rh) if water_h > -90000.0 else 0.0

	var town_dist: float = INF
	var in_town_core: bool = false
	for tr: Dictionary in _towns:
		var d: float = Vector2(sx - float(tr["sx"]), sz - float(tr["sz"])).length()
		if d < town_dist:
			town_dist = d
		if d < float(tr["core_r"]):
			in_town_core = true

	var heat_c: float = hearth_heat_c(sx, sz, poly_idx)

	return {
		"sx": sx,
		"sz": sz,
		"inside": inside,
		"poly_idx": poly_idx,
		"elev_m": elev_m,
		"pressure_atm": pressure_atm(elev_m),
		"water_h": water_h,
		"water_depth_m": water_depth,
		"slope_deg": slope_deg,
		"rain_mm": rain_mm,
		"temp_c": temp_c,
		"heat_c": heat_c,
		"town_dist_m": town_dist,
		"in_town_core": in_town_core,
	}


## Deterministic continuous hydrothermal soil-heat excess (`degC` above ambient) from canonical scale-model `5.1` vents.
func hearth_heat_c(sx: float, sz: float, poly_idx: int) -> float:
	if poly_idx not in [GODSHEARTH_POLY_IDX, OIDONG_POLY_IDX, HIGH_RIFT_POLY_IDX]:
		return 0.0
	var heat: float = 0.0
	for v_arr: Array in GEOTHERMAL_VENTS_PX:
		if int(v_arr[4]) != poly_idx:
			continue
		var v_sp: Vector2 = px_to_sphere(float(v_arr[0]), float(v_arr[1]))
		var rad: float = float(v_arr[2])
		var peak: float = float(v_arr[3])
		var dist: float = Vector2(sx - v_sp.x, sz - v_sp.y).length()
		if dist < rad:
			var k: float = 1.0 - dist / rad
			heat = maxf(heat, peak * k * k)
	# God's Hearth (`poly 5`) caldera floor also carries local vent-fault discs alternating with frosty Kobresia swards!
	if poly_idx == GODSHEARTH_POLY_IDX:
		var disc_wave: float = sin(sx * 0.00052 + 0.7) * cos(sz * 0.00048 - 0.4) + 0.45 * sin((sx + sz) * 0.0011)
		if disc_wave > 0.18:
			heat = maxf(heat, 18.0 + (disc_wave - 0.18) * 34.0)
	return clampf(heat, 0.0, 75.0)


static func _filter_oidong_safe_pool(pool: Array) -> Array:
	var out: Array = []
	for entry_v: Variant in pool:
		var entry := entry_v as Array
		var sp_k: String = str(entry[0])
		var info: Dictionary = XaFauna.SPECIES_CATALOG.get(sp_k, {})
		if XaFauna.is_oidong_safe_record(info):
			out.append(entry)
	return out


## Continuous physical-field guild & weighted species pool selector across all 5 Xanadu-Sphere biomes:
##   `1 = xanadu`, `2 = opal valley`, `3 = Oidong Valley`, `5 = godshearth`, `7 = High Rift`.
func select_guild_and_pool(s: Dictionary) -> Dictionary:
	if not bool(s.get("inside", false)) or bool(s.get("in_town_core", false)):
		return {"guild": "none", "pool": []}
	var pid: int = int(s.get("poly_idx", 0))
	if only_xanadu_polygon and pid != XANADU_POLY_IDX:
		return {"guild": "none", "pool": []}
	if not allow_ecotone_neighbours and pid != XANADU_POLY_IDX:
		return {"guild": "none", "pool": []}
	if pid not in ACTIVE_SPHERE_POLYGONS:
		return {"guild": "none", "pool": []}

	var elev: float = float(s.get("elev_m", 0.0))
	var depth: float = float(s.get("water_depth_m", 0.0))
	var slope: float = float(s.get("slope_deg", 0.0))
	var rain: float = float(s.get("rain_mm", 1100.0))
	var heat_c: float = float(s.get("heat_c", 0.0))
	var tdist: float = float(s.get("town_dist_m", INF))

	# ==================================================================
	# POLYGON 5 — GOD'S HEARTH (`godshearth`: 7 native caldera hexapods)
	# ==================================================================
	if pid == GODSHEARTH_POLY_IDX:
		if depth >= 0.12:
			return {
				"guild": "godshearth_sinter_shoal",
				"density": 0.26,
				"pool": [
					["sinter_strider", 4.2],
					["cinder_crawler", 1.5 if depth <= 0.45 else 0.0],
				],
			}
		if slope > 50.0:
			return {"guild": "godshearth_headwall_sky", "density": 0.16, "pool": [["fin_owl", 3.4]]}
		if slope >= 24.0 or elev >= 4050.0:
			return {
				"guild": "godshearth_headwall_crag",
				"density": 0.20,
				"pool": [
					["cavern_leaper", 3.6],
					["fin_owl", 2.4],
					["frost_trunker", 1.8 if slope <= 34.0 else 0.0],
				],
			}
		if heat_c >= 18.0:
			return {
				"guild": "godshearth_hearth_disc",
				"density": 0.28,
				"pool": [
					["fin_mouse", 3.4],
					["fin_owl", 2.6],
					["cinder_crawler", 2.4],
					["hearth_stalker", 1.4],
					["sinter_strider", 1.4],
				],
			}
		return {
			"guild": "godshearth_kobresia_sward",
			"density": 0.22,
			"pool": [
				["frost_trunker", 3.8],
				["fin_owl", 1.6],
				["cavern_leaper", 1.2],
				["hearth_stalker", 0.6],
			],
		}

	# ==================================================================
	# POLYGON 2 — OPAL VALLEY (`opal valley`: Opal Tahr, Opal Mussel + neighbours)
	# ==================================================================
	if pid == OPAL_VALLEY_POLY_IDX:
		if depth >= 2.2:
			return {
				"guild": "opal_deep_tarn",
				"density": 0.24,
				"pool": [
					["ice_lake_char", 3.6],
					["lake_diver", 2.6],
					["opal_mussel", 2.2],
				],
			}
		if depth >= 0.18:
			return {
				"guild": "opal_sinter_lakebed",
				"density": 0.30,
				"pool": [
					["opal_mussel", 4.0],
					["lake_diver", 2.2],
					["ice_lake_char", 1.8 if elev >= 850.0 else 0.6],
					["opal_damselfly", 2.8 if elev < 2200.0 else 0.0],
				],
			}
		if slope > 46.0:
			return {"guild": "opal_cliff_sky", "density": 0.15, "pool": [["bone_eater", 3.4], ["cloud_leopard", 0.8]]}
		if elev < 380.0:
			return {
				"guild": "opal_rift_mouth",
				"density": 0.24,
				"pool": [
					["lamp_glider", 3.2],
					["opal_damselfly", 3.0],
					["opal_tahr", 1.8],
					["bone_eater", 1.2],
				],
			}
		if elev >= 3250.0:
			return {
				"guild": "opal_glacier_moraine",
				"density": 0.19,
				"pool": [
					["frost_trunker", 3.0],
					["plateau_kiang", 2.4 if slope <= 25.0 else 0.0],
					["opal_tahr", 2.2],
					["bone_eater", 2.2],
				],
			}
		if slope >= 19.0:
			return {
				"guild": "opal_sinter_crag",
				"density": 0.23,
				"pool": [
					["opal_tahr", 4.0],
					["cloud_leopard", 1.2],
					["bone_eater", 2.0],
				],
			}
		return {
			"guild": "opal_terrace_bench",
			"density": 0.24,
			"pool": [
				["opal_tahr", 3.0],
				["yak", 2.4],
				["plateau_kiang", 2.0 if elev >= 1500.0 else 0.5],
				["opal_damselfly", 2.2 if elev < 2100.0 else 0.0],
				["cloud_leopard", 0.8],
				["bone_eater", 1.2],
			],
		}

	# ==================================================================
	# POLYGON 3 — OIDONG VALLEY (`Oidong Valley`: STRICT `aggression == 0`!)
	# ==================================================================
	if pid == OIDONG_POLY_IDX:
		var oi_guild := "oidong_serene_floor"
		var oi_dens: float = 0.17
		var oi_pool: Array = []
		if heat_c >= 18.0:
			# North-Rim Cold Hearths discs (`biomes/oidong/NOTES.md:L113` — stays strictly inside the vent discs; 0 predators!)
			oi_guild = "oidong_cold_hearths"
			oi_dens = 0.22
			oi_pool = [
				["fin_mouse", 3.2],
				["fin_owl", 2.4],
				["cinder_crawler", 2.4],
				["mist_crane", 1.6],
				["yak", 1.4],
			]
		elif depth >= 2.2 and elev >= 2600.0:
			oi_guild = "oidong_cold_tarn"
			oi_dens = 0.20
			oi_pool = [
				["ice_lake_char", 3.8],
				["mist_crane", 1.6],
			]
		elif depth >= 0.20:
			oi_guild = "oidong_lotus_pool"
			oi_dens = 0.24
			oi_pool = [
				["lotus_carp", 4.0],
				["mist_crane", 2.6],
				["shangri_crane", 1.8],
				["ice_lake_char", 1.4 if elev >= 2300.0 else 0.4],
			]
		elif slope > 40.0 or elev >= 3600.0:
			oi_guild = "oidong_high_pass_rim"
			oi_dens = 0.14
			oi_pool = [
				["bone_eater", 2.8],
				["golden_takin", 2.6 if slope <= 38.0 else 0.0],
				["yak", 2.2 if slope <= 30.0 else 0.0],
				["alpaca", 1.6 if slope <= 28.0 else 0.0],
				["eared_pheasant", 1.4 if slope <= 34.0 else 0.0],
			]
		elif rain < 540.0 and slope <= 24.0:
			oi_guild = "oidong_west_gravel"
			oi_dens = 0.16
			oi_pool = [
				["plateau_kiang", 3.0],
				["mist_crane", 2.2],
				["yak", 1.8],
				["eared_pheasant", 1.4],
			]
		elif tdist < 9000.0 and elev < 3200.0:
			oi_guild = "oidong_monastery_terrace"
			oi_dens = 0.20
			oi_pool = [
				["yak", 2.8],
				["giant_honeybee", 2.8],
				["moon_bear", 1.6],
				["pool_deer", 2.2],
				["mist_crane", 2.4],
				["petal_moth", 2.4],
				["alpaca", 1.6],
				["red_panda", 1.6],
			]
		else:
			oi_pool = [
				["moon_bear", 2.0],
				["pool_deer", 2.4],
				["mist_crane", 2.4],
				["petal_moth", 2.4],
				["red_panda", 1.8],
				["giant_honeybee", 1.6],
				["shangri_crane", 1.4],
				["eared_pheasant", 1.4],
			]
		return {
			"guild": oi_guild,
			"density": oi_dens,
			"pool": _filter_oidong_safe_pool(oi_pool),
		}

	# ==================================================================
	# POLYGON 7 — HIGH RIFT (`High Rift`: Gjar pikas, mineral swimmers, Cold Hearths & horst scarps)
	# ==================================================================
	if pid == HIGH_RIFT_POLY_IDX:
		if depth >= 0.18:
			return {
				"guild": "highrift_mineral_water",
				"density": 0.26,
				"pool": [
					["cinnabar_brine_shrimp", 3.6],
					["sinter_strider", 2.6 if depth <= 1.2 else 0.4],
					["ice_lake_char", 2.4 if depth >= 0.50 else 0.0],
				],
			}
		if slope > 48.0:
			return {"guild": "highrift_scarp_sky", "density": 0.16, "pool": [["bone_eater", 3.4], ["cloud_leopard", 0.7]]}
		if heat_c >= 18.0:
			return {
				"guild": "highrift_cold_hearths",
				"density": 0.25,
				"pool": [
					["fin_mouse", 3.0],
					["fin_owl", 2.4],
					["cinder_crawler", 2.2],
					["sinter_strider", 1.6],
					["hearth_stalker", 1.2],
				],
			}
		if slope >= 22.0 or elev >= 3750.0:
			return {
				"guild": "highrift_gjar_and_horst",
				"density": 0.20,
				"pool": [
					["colonnade_pika", 3.2],
					["cavern_leaper", 2.6],
					["frost_trunker", 2.2 if slope <= 34.0 else 0.0],
					["golden_takin", 2.0 if slope <= 38.0 else 0.0],
					["bone_eater", 2.6],
					["gapebill", 1.1 if slope <= 42.0 else 0.0],
					["cloud_leopard", 1.1 if slope <= 44.0 else 0.0],
				],
			}
		return {
			"guild": "highrift_larch_graben",
			"density": 0.22,
			"pool": [
				["golden_takin", 2.4],
				["plateau_kiang", 2.4],
				["reindeer", 2.0],
				["colonnade_pika", 2.0],
				["cloud_musk_deer", 1.8],
				["eared_pheasant", 1.8],
				["shangri_crane", 1.6],
				["cloud_leopard", 0.8],
			],
		}

	# ==================================================================
	# POLYGON 1 — XANADU (`xanadu`: Vale, Caldera Lakes, Cloud Belt & High Ranges)
	# ==================================================================
	# 1. Deep caldera & lower lakes (Erehwon, Gihon, Opal Lake)
	if depth >= 3.2:
		return {
			"guild": "deep_lake",
			"density": 0.22,
			"pool": [
				["ice_lake_char", 3.5],
				["lake_sturgeon", 1.8],
				["lake_diver", 2.0],
				["giant_pike", 0.8],
			],
		}

	# 2. Lotus & reed shallows / garden canals / river margins
	if depth >= 0.22:
		return {
			"guild": "lotus_shallows",
			"density": 0.28,
			"pool": [
				["lotus_koi_carp", 3.4],
				["mandarin_teal", 2.6],
				["giant_pike", 1.4],
				["shangri_crane", 1.8],
				["lake_diver", 1.2],
			],
		}

	if slope > 45.0:
		if elev >= 1400.0:
			return {"guild": "cliff_sky", "density": 0.14, "pool": [["bone_eater", 3.5], ["cloud_leopard", 0.8]]}
		return {"guild": "none", "pool": []}

	# 3. Settlement, monastery & palace-garden belt (peafowl, yaks, alpacas, cranes)
	if pid == 1 and tdist < 7500.0 and elev < 2600.0 and slope <= 25.0:
		return {
			"guild": "palace_garden_pasture",
			"density": 0.26,
			"pool": [
				["imperial_peafowl", 3.2],
				["yak", 2.4],
				["alpaca", 1.8],
				["shangri_crane", 2.0],
				["eared_pheasant", 1.8],
				["cloud_musk_deer", 1.2],
			],
		}

	# 4. High alpine ranges, sky-burial crags & cold plateaus (`>= 3,400 m` or steep high crags)
	if elev >= 3400.0 or (elev >= 2300.0 and slope >= 27.0):
		return {
			"guild": "alpine_crag_and_sky",
			"density": 0.18,
			"pool": [
				["bone_eater", 2.6],
				["frost_trunker", 2.4],
				["golden_takin", 2.2],
				["plateau_kiang", 1.8 if slope <= 24.0 else 0.2],
				["gapebill", 1.1],
				["cloud_leopard", 1.2],
				["reindeer", 1.4 if slope <= 26.0 else 0.0],
				["eared_pheasant", 1.2],
			],
		}

	# 5. Cloud-forest & subalpine escarpment (`1,700 .. 3,400 m`)
	if elev >= 1700.0:
		return {
			"guild": "cloud_belt_escarpment",
			"density": 0.22,
			"pool": [
				["red_panda", 2.4],
				["golden_takin", 2.2],
				["cloud_musk_deer", 2.0],
				["eared_pheasant", 2.0],
				["reindeer", 1.5],
				["alpaca", 1.3],
				["cloud_leopard", 0.9],
				["cloud_gibbon", 1.4 if elev < 2640.0 else 0.0],
				["bone_eater", 1.0],
			],
		}

	# 6. Warm humid Vale canopy forest (`< 1,700 m`, `rain >= 920 mm`)
	if rain >= 920.0:
		return {
			"guild": "vale_canopy_forest",
			"density": 0.25,
			"pool": [
				["cloud_gibbon", 2.5],
				["imperial_peafowl", 2.4],
				["red_panda", 2.2],
				["cloud_musk_deer", 2.2],
				["shangri_crane", 1.8],
				["eared_pheasant", 2.0],
				["yak", 1.0],
			],
		}

	# 7. Open upland orchard steppe & dry rain-shadow spurs
	return {
		"guild": "steppe_and_dry_spur",
		"density": 0.22,
		"pool": [
			["plateau_kiang", 3.0],
			["clubback", 1.6],
			["yak", 2.0],
			["cloud_musk_deer", 1.6],
			["eared_pheasant", 1.8],
			["imperial_peafowl", 1.2],
		],
	}


# ==============================================================================
# 2. ORDER-FREE DETERMINISTIC `64 x 64 m` SPHERE-CELL PLANNER (`KRand.hash_ints`)
# ==============================================================================

static func _kh(sd: int, vals: Array) -> int:
	return KRand.hash_ints(sd, vals)


static func _u01(h: int) -> float:
	return float(h & 0xFFFFFF) / float(0x1000000)


static func _pick_weighted(pool: Array, u: float) -> String:
	var sum_w: float = 0.0
	for p_v: Variant in pool:
		var p := p_v as Array
		sum_w += maxf(0.0, float(p[1]))
	if sum_w <= 0.0:
		return ""
	var rem: float = u * sum_w
	var last_k: String = ""
	for p_v2: Variant in pool:
		var p2 := p_v2 as Array
		var w2: float = maxf(0.0, float(p2[1]))
		if w2 <= 0.0:
			continue
		last_k = str(p2[0])
		rem -= w2
		if rem <= 0.0:
			return last_k
	return last_k


## Pure, order-free deterministic herd record for one `64 x 64 m` sphere cell `(ci, cj)`.
func plan_cell(ci: int, cj: int, seed_val: int = world_seed) -> Dictionary:
	var cx: float = (float(ci) + 0.5) * CELL_M
	var cz: float = (float(cj) + 0.5) * CELL_M
	var s: Dictionary = sample_sphere(cx, cz)
	if not bool(s.get("inside", false)) or bool(s.get("in_town_core", false)):
		return {}

	var cell_coord := Vector2i(ci, cj)
	# Guaranteed solitary `lake_plesiosaur` at each canonical deep-lake basin anchor ("one to a lake")!
	if cell_coord in PLESIOSAUR_CELLS and float(s.get("water_depth_m", 0.0)) >= 2.0:
		var pl_y: float = float(s.get("water_h", float(s.get("elev_m", -520.0))))
		return {
			"cell": cell_coord,
			"guild": "deep_lake_legend",
			"species": "lake_plesiosaur",
			"role": "water",
			"center": Vector3(cx, pl_y, cz),
			"members": [{
				"species": "lake_plesiosaur",
				"pos": Vector3(cx, pl_y, cz),
				"yaw": _u01(_kh(seed_val, [ci, cj, 0, SALT_YAW])) * TAU,
				"scale": 1.04,
				"variant": 0,
				"roam_r": 26.0,
				"slot": 0,
			}],
		}

	var gp: Dictionary = select_guild_and_pool(s)
	var pool: Array = gp.get("pool", [])
	if pool.is_empty():
		return {}
	var dens: float = float(gp.get("density", 0.20))
	var r_spawn: float = _u01(_kh(seed_val, [ci, cj, 0, SALT_SPAWN]))
	if r_spawn > dens:
		return {}

	var sp: String = _pick_weighted(pool, _u01(_kh(seed_val, [ci, cj, 0, SALT_SPECIES])))
	if sp == "" or not XaFauna.SPECIES_CATALOG.has(sp):
		return {}
	var info: Dictionary = XaFauna.SPECIES_CATALOG[sp]
	var h_range: Array = info.get("herd", [1, 3])
	var lo_n: int = maxi(1, int(h_range[0]))
	var hi_n: int = mini(6, maxi(lo_n, int(h_range[1]))) # Cap per-64m-cell visual actors to <= 6 for 60 FPS streaming
	var u_cnt: float = _u01(_kh(seed_val, [ci, cj, 0, SALT_COUNT]))
	var count: int = lo_n + int(floorf(u_cnt * float(hi_n - lo_n + 1)))
	count = clampi(count, lo_n, hi_n)

	var hab: String = str(info.get("habitat", "land"))
	var members: Array[Dictionary] = []
	for mi: int in range(count):
		var ox: float = (_u01(_kh(seed_val, [ci, cj, mi, SALT_POSX])) - 0.5) * (CELL_M * 0.76)
		var oz: float = (_u01(_kh(seed_val, [ci, cj, mi, SALT_POSZ])) - 0.5) * (CELL_M * 0.76)
		var mx: float = cx + ox
		var mz: float = cz + oz
		var ms: Dictionary = sample_sphere(mx, mz)
		if not bool(ms.get("inside", false)) or bool(ms.get("in_town_core", false)):
			continue
		var m_depth: float = float(ms.get("water_depth_m", 0.0))
		var m_elev: float = float(ms.get("elev_m", 0.0))
		var m_wh: float = float(ms.get("water_h", m_elev))
		var my: float = m_elev
		if hab in ["deep_water", "shallow_water"]:
			if m_depth < float(info.get("min_depth_m", 0.20)):
				continue
			if sp in ["mandarin_teal", "lake_diver"]:
				my = m_wh
			elif sp == "opal_mussel":
				my = m_elev
			elif sp == "sinter_strider":
				my = maxf(m_elev, m_wh - 0.28)
			else:
				my = clampf(m_wh - 0.28, m_elev + 0.12, m_wh - 0.06)
		elif hab == "sky":
			var sky_lift: float = 19.0 if sp == "fin_owl" else 34.0
			my = maxf(m_elev, m_wh if m_depth > 0.0 else m_elev) + sky_lift + float(mi) * 3.8
		elif hab == "flutter":
			my = maxf(m_elev, m_wh if m_depth > 0.0 else m_elev) + 1.6 + _u01(_kh(seed_val, [ci, cj, mi, SALT_VAR])) * 1.4
		elif hab == "canopy":
			if m_depth > 0.05:
				continue
			my = m_elev + 4.8 + _u01(_kh(seed_val, [ci, cj, mi, SALT_VAR])) * 2.4
		else:
			if m_depth > 0.05 or float(ms.get("slope_deg", 0.0)) > float(info.get("max_slope_deg", 32.0)):
				continue
			my = m_elev

		var yaw: float = _u01(_kh(seed_val, [ci, cj, mi, SALT_YAW])) * TAU
		var sc_k: float = lerpf(0.90, 1.12, _u01(_kh(seed_val, [ci, cj, mi, SALT_SCALE])))
		var var_i: int = int(_kh(seed_val, [ci, cj, mi, SALT_VAR]) & 0x7)
		var rr_m: float = 0.0 if sp == "opal_mussel" else (22.0 if hab == "sky" else (3.4 if hab == "flutter" else 6.5))
		members.append({
			"species": sp,
			"pos": Vector3(mx, my, mz),
			"yaw": yaw,
			"scale": sc_k,
			"variant": var_i,
			"roam_r": rr_m,
			"slot": mi,
		})

	if members.is_empty():
		return {}
	return {
		"cell": cell_coord,
		"guild": str(gp.get("guild", "")),
		"species": sp,
		"role": str(info.get("role", "grazer")),
		"center": (members[0]["pos"] as Vector3),
		"members": members,
	}


## Order-free box query in sphere metres `[sx0, sz0, sx1, sz1]` — tile splits & reversed loops match bit-for-bit.
func plan_box(sx0: float, sz0: float, sx1: float, sz1: float, seed_val: int = world_seed) -> Dictionary:
	var c0x: int = int(floorf(minf(sx0, sx1) / CELL_M))
	var c1x: int = int(floorf(maxf(sx0, sx1) / CELL_M))
	var c0z: int = int(floorf(minf(sz0, sz1) / CELL_M))
	var c1z: int = int(floorf(maxf(sz0, sz1) / CELL_M))
	var herds: Array[Dictionary] = []
	var by_species: Dictionary = {}
	var total_animals: int = 0
	for cj: int in range(c0z, c1z + 1):
		for ci: int in range(c0x, c1x + 1):
			var cx: float = (float(ci) + 0.5) * CELL_M
			var cz: float = (float(cj) + 0.5) * CELL_M
			if cx < minf(sx0, sx1) or cx >= maxf(sx0, sx1) or cz < minf(sz0, sz1) or cz >= maxf(sz0, sz1):
				continue
			var h: Dictionary = plan_cell(ci, cj, seed_val)
			if h.is_empty():
				continue
			herds.append(h)
			var sp: String = str(h["species"])
			var n_m: int = (h["members"] as Array).size()
			by_species[sp] = int(by_species.get(sp, 0)) + n_m
			total_animals += n_m
	return {"herds": herds, "by_species": by_species, "total_animals": total_animals}


## Pure function of `(herd, member_index, game_minute)` returning `{pos, yaw, mode, speed}` (`PLAN-FAUNA.md` §4).
func pose_at_minute(herd: Dictionary, member_i: int, game_minute: float, seed_val: int = world_seed) -> Dictionary:
	var members: Array = herd.get("members", [])
	if member_i < 0 or member_i >= members.size():
		return {}
	var m: Dictionary = members[member_i]
	var sp: String = str(m["species"])
	var info: Dictionary = XaFauna.SPECIES_CATALOG.get(sp, {})
	var act: String = str(info.get("activity", "diurnal"))
	var hab: String = str(info.get("habitat", "land"))
	var hour_f: float = fposmod(game_minute / 60.0, 24.0)
	var day_i: int = int(floorf(game_minute / 1440.0))
	var cell: Vector2i = herd["cell"] as Vector2i

	var active: bool = true
	if act == "diurnal":
		active = (hour_f >= 5.5 and hour_f <= 19.0)
	elif act == "nocturnal":
		active = (hour_f < 6.0 or hour_f >= 18.5)
	elif act == "crepuscular":
		active = (hour_f >= 4.5 and hour_f <= 9.0) or (hour_f >= 16.5 and hour_f <= 21.0)

	var base_p: Vector3 = m["pos"] as Vector3
	if not active and hab not in ["deep_water", "sky"]:
		return {"pos": base_p, "yaw": float(m["yaw"]), "mode": "rest", "speed": 0.0}

	var slot_a: int = int(floorf(hour_f * 2.0))
	var ang0: float = _u01(_kh(seed_val, [cell.x, cell.y, day_i * 64 + slot_a + member_i, SALT_WAY])) * TAU
	var ang1: float = _u01(_kh(seed_val, [cell.x, cell.y, day_i * 64 + slot_a + 1 + member_i, SALT_WAY])) * TAU
	var frac: float = smoothstep(0.0, 1.0, fposmod(hour_f * 2.0, 1.0))
	var rr: float = float(m.get("roam_r", 6.5))
	var p0 := Vector2(cos(ang0), sin(ang0) * 0.75) * rr
	var p1 := Vector2(cos(ang1), sin(ang1) * 0.75) * rr
	var dp: Vector2 = p0.lerp(p1, frac)
	var dir: Vector2 = p1 - p0
	var yaw: float = atan2(dir.x, dir.y) if dir.length_squared() > 1e-4 else float(m["yaw"])
	var mode: String = "fly" if hab == "sky" else ("swim" if hab in ["deep_water", "shallow_water"] else ("hunt" if str(info.get("role", "")) == "predator" else "graze"))
	return {
		"pos": Vector3(base_p.x + dp.x, base_p.y, base_p.z + dp.y),
		"yaw": yaw,
		"mode": mode,
		"speed": dir.length() / 1800.0,
	}


# ==============================================================================
# 3. FLOATING-ORIGIN RING-POOLED `Node3D` STREAMER FOR `xanadu_open.gd`
# ==============================================================================

## Mount directly under `SceneAnchor` in `xanadu_open.gd :: _setup_life()`:
##   var fw := XaFaunaWorld.new()
##   anchor.add_child(fw)
##   fw.setup_open_world(self, region, cam)
func setup_open_world(p_host: Node, p_region: RefCounted, p_cam: Camera3D) -> bool:
	host_scene = p_host
	region = p_region
	cam = p_cam
	load_sphere_rasters(SPHERE_DIR)
	if fauna_lib == null:
		fauna_lib = XaFauna.new()
	fauna_lib.call("ensure_materials", _repo_root() + "/core/materials/library/", Callable(self, "_tex"))
	set_process(true)
	refresh_around_eye_now()
	return true


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for sp_k: Variant in _rig_pool.keys():
			for rig_v: Variant in (_rig_pool[sp_k] as Array):
				var rn := (rig_v as Dictionary).get("root") as Node3D
				if rn != null and is_instance_valid(rn) and rn.get_parent() == null:
					rn.free()
		_rig_pool.clear()


func _acquire_rig(species: String, variant_i: int) -> Dictionary:
	if _rig_pool.has(species) and not (_rig_pool[species] as Array).is_empty():
		var rec: Dictionary = (_rig_pool[species] as Array).pop_back()
		stats["pooled_rigs"] = maxi(0, int(stats.get("pooled_rigs", 0)) - 1)
		return rec
	if fauna_lib == null:
		fauna_lib = XaFauna.new()
		fauna_lib.call("ensure_materials", _repo_root() + "/core/materials/library/", Callable(self, "_tex"))
	var rig: Dictionary = fauna_lib.call("build_species_rig", species, variant_i, true) as Dictionary
	var root_n := rig["root"] as Node3D
	XaFauna._attach_inspect_pick(root_n, species)
	return rig


func _recycle_rig(species: String, rig: Dictionary) -> void:
	var root_n := rig.get("root") as Node3D
	if root_n != null and is_instance_valid(root_n):
		if root_n.get_parent() != null:
			root_n.get_parent().remove_child(root_n)
		if not _rig_pool.has(species):
			_rig_pool[species] = []
		(_rig_pool[species] as Array).append(rig)
		stats["pooled_rigs"] = int(stats.get("pooled_rigs", 0)) + 1


func _sphere_to_scene_vec3(sp_pos: Vector3) -> Vector3:
	if region != null:
		var sc: Vector2 = region.call("sphere_to_scene", sp_pos.x, sp_pos.z) as Vector2
		return Vector3(sc.x, sp_pos.y, sc.y)
	return sp_pos


func _eye_sphere_xz() -> Vector2:
	if cam == null:
		return Vector2(-238000.0, -64200.0) # Erehwon default
	if region != null:
		var cs: Vector3 = region.call("local_to_scene", cam.global_position) as Vector3
		return region.call("scene_to_sphere", cs.x, cs.z) as Vector2
	return Vector2(cam.global_position.x, cam.global_position.z)


func refresh_around_eye_now() -> void:
	var eye_sp: Vector2 = _eye_sphere_xz()
	# 1. Recycle out-of-range cells
	var to_drop: Array[Vector2i] = []
	for cell_v: Variant in _active_cells.keys():
		var cell := cell_v as Vector2i
		var cx: float = (float(cell.x) + 0.5) * CELL_M
		var cz: float = (float(cell.y) + 0.5) * CELL_M
		var dist: float = Vector2(cx - eye_sp.x, cz - eye_sp.y).length()
		var recs: Array = _active_cells[cell]
		var is_far_kind: bool = (not recs.is_empty()) and str((recs[0] as Dictionary).get("species", "")) in FAR_SPECIES
		var lim: float = FAR_RECYCLE_R if is_far_kind else RECYCLE_R
		if dist > lim:
			to_drop.append(cell)
	for dc: Vector2i in to_drop:
		for rec_v: Variant in (_active_cells[dc] as Array):
			var rec := rec_v as Dictionary
			_recycle_rig(str(rec["species"]), rec["rig"] as Dictionary)
		_active_cells.erase(dc)

	# 2. Stream new cells entering `ACTIVE_R` (and `FAR_ACTIVE_R` for soarers & deep-lake plesiosaurs)
	var r_scan: int = int(ceil(FAR_ACTIVE_R / CELL_M))
	var ci0: int = int(floorf(eye_sp.x / CELL_M))
	var cj0: int = int(floorf(eye_sp.y / CELL_M))
	for dj: int in range(-r_scan, r_scan + 1):
		for di: int in range(-r_scan, r_scan + 1):
			var cell2 := Vector2i(ci0 + di, cj0 + dj)
			if _active_cells.has(cell2):
				continue
			var cx2: float = (float(cell2.x) + 0.5) * CELL_M
			var cz2: float = (float(cell2.y) + 0.5) * CELL_M
			var d2: float = Vector2(cx2 - eye_sp.x, cz2 - eye_sp.y).length()
			if d2 > FAR_ACTIVE_R:
				continue
			var herd: Dictionary = plan_cell(cell2.x, cell2.y, world_seed)
			if herd.is_empty():
				continue
			var sp2: String = str(herd["species"])
			var allow_far: bool = sp2 in FAR_SPECIES
			if d2 > (FAR_ACTIVE_R if allow_far else ACTIVE_R):
				continue
			var spawned: Array[Dictionary] = []
			for m_v: Variant in (herd["members"] as Array):
				var m := m_v as Dictionary
				var rig2: Dictionary = _acquire_rig(sp2, int(m.get("variant", 0)))
				var rn := rig2["root"] as Node3D
				var sc_pos: Vector3 = _sphere_to_scene_vec3(m["pos"] as Vector3)
				rn.position = sc_pos
				rn.rotation = Vector3(0.0, float(m["yaw"]), 0.0)
				rn.scale = Vector3.ONE * float(m.get("scale", 1.0))
				add_child(rn)
				spawned.append({
					"species": sp2,
					"rig": rig2,
					"base_scene": sc_pos,
					"roam_r": float(m.get("roam_r", 6.5)),
					"phase": float(m.get("yaw", 0.0)),
					"habitat": str((XaFauna.SPECIES_CATALOG.get(sp2, {}) as Dictionary).get("habitat", "land")),
				})
			if not spawned.is_empty():
				_active_cells[cell2] = spawned

	# Update live telemetry
	var sp_live: Dictionary = {}
	var tot_a: int = 0
	for cell_k: Variant in _active_cells.keys():
		for r_v: Variant in (_active_cells[cell_k] as Array):
			var sp_k: String = str((r_v as Dictionary)["species"])
			sp_live[sp_k] = int(sp_live.get(sp_k, 0)) + 1
			tot_a += 1
	stats["active_cells"] = _active_cells.size()
	stats["active_animals"] = tot_a
	stats["species_live"] = sp_live


func _process(dt: float) -> void:
	_clock += dt
	_frame_i += 1
	_scan_accum += dt
	if _scan_accum >= 0.65:
		_scan_accum = 0.0
		refresh_around_eye_now()
		if fauna_lib != null and host_scene != null:
			var sky_v: Variant = host_scene.get("sky")
			if sky_v is Object and (sky_v as Object).get("hour") != null:
				var hr_now: float = float((sky_v as Object).get("hour"))
				var nk_now: float = maxf(smoothstep(17.5, 19.8, hr_now), 1.0 - smoothstep(4.8, 7.2, hr_now))
				fauna_lib.call("set_diurnal_glow", nk_now)

	var eye_scene: Vector3 = Vector3.ZERO
	if cam != null:
		eye_scene = (region.call("local_to_scene", cam.global_position) as Vector3) if region != null else cam.global_position

	for cell_k: Variant in _active_cells.keys():
		for rec_v: Variant in (_active_cells[cell_k] as Array):
			var rec := rec_v as Dictionary
			var rig := rec["rig"] as Dictionary
			var rn := rig.get("root") as Node3D
			if rn == null or not is_instance_valid(rn):
				continue
			var dist: float = rn.position.distance_to(eye_scene)
			# 3-Tier Animation Frequency LOD: 60 Hz (< 90 m), 20 Hz (90-200 m), 6 Hz (> 200 m)
			if dist > 200.0 and (_frame_i % 10 != 0):
				continue
			if dist > 90.0 and dist <= 200.0 and (_frame_i % 3 != 0):
				continue
			var ph: float = float(rec["phase"])
			var t: float = _clock + ph * 2.7
			var hab: String = str(rec["habitat"])
			var base_p: Vector3 = rec["base_scene"] as Vector3
			var rr: float = float(rec["roam_r"])
			var walk_w: float = 0.0
			if hab == "sky":
				walk_w = 1.0
				var ang_s: float = ph + _clock * 0.22
				var nx: float = base_p.x + cos(ang_s) * rr
				var nz: float = base_p.z + sin(ang_s) * rr * 0.8
				rn.rotation.y = ang_s + PI * 0.5
				rn.position = Vector3(nx, base_p.y + sin(t * 0.5) * 2.5, nz)
			elif hab == "flutter":
				walk_w = 1.0
				var ang_f: float = ph + _clock * 0.45
				rn.rotation.y = ang_f + PI * 0.5
				rn.position = Vector3(base_p.x + cos(ang_f) * rr * 0.55, base_p.y + sin(t * 1.8) * 0.35, base_p.z + sin(ang_f * 2.0) * rr * 0.40)
			elif hab in ["deep_water", "shallow_water"]:
				walk_w = 1.0
				if rr > 0.1:
					var ang_w: float = ph + _clock * 0.14
					rn.rotation.y = ang_w + PI * 0.5
					rn.position = Vector3(base_p.x + cos(ang_w) * rr * 0.45, base_p.y, base_p.z + sin(ang_w) * rr * 0.35)
			elif hab != "canopy":
				var cyc: float = fmod(t * 0.14, 1.0)
				walk_w = smoothstep(0.0, 0.08, cyc) * (1.0 - smoothstep(0.46, 0.54, cyc))
				if cyc < 0.54:
					var ang_l: float = ph + _clock * 0.11
					var lx: float = base_p.x + cos(ang_l) * rr * 0.5
					var lz: float = base_p.z + sin(ang_l) * rr * 0.4
					var ly: float = float(region.call("height_at", lx, lz)) if region != null else base_p.y
					if is_finite(ly):
						rn.rotation.y = ang_l + PI * 0.5
						rn.position = Vector3(lx, ly, lz)
			XaFauna.pose_rig_at_time(rig, t, walk_w)


# ==============================================================================
# 4. `XsDanger` / `XsEncounters` PREDATOR ENCOUNTER WIRING & ANNUAL FOOD WEB
# ==============================================================================

static func make_default_ledger() -> Dictionary:
	return {
		"day": 0,
		"carrying_cap": {
			"yak": 1800.0,
			"plateau_kiang": 2400.0,
			"golden_takin": 1400.0,
			"cloud_musk_deer": 3200.0,
			"frost_trunker": 1500.0,
			"clubback": 420.0,
			"imperial_peafowl": 2600.0,
			"shangri_crane": 1900.0,
			"red_panda": 1600.0,
			"cloud_gibbon": 1350.0,
			"ice_lake_char": 8500.0,
			"lake_sturgeon": 1200.0,
			"lotus_koi_carp": 6400.0,
			"mandarin_teal": 3800.0,
			"opal_tahr": 1450.0,
			"opal_mussel": 9200.0,
			"moon_bear": 480.0,
			"pool_deer": 2100.0,
			"mist_crane": 1750.0,
			"lotus_carp": 5800.0,
			"giant_honeybee": 4400.0,
			"colonnade_pika": 3600.0,
			"cinnabar_brine_shrimp": 7400.0,
			"fin_mouse": 4200.0,
			"fin_owl": 620.0,
			"sinter_strider": 1150.0,
			"cinder_crawler": 1600.0,
			"cavern_leaper": 1250.0,
			"cloud_leopard": 190.0,
			"gapebill": 110.0,
			"hearth_stalker": 85.0,
			"bone_eater": 340.0,
			"lake_plesiosaur": 3.0,
		},
		"populations": {
			"yak": 1750.0,
			"plateau_kiang": 1920.0,
			"golden_takin": 1140.0,
			"cloud_musk_deer": 2580.0,
			"frost_trunker": 1210.0,
			"clubback": 390.0,
			"imperial_peafowl": 2450.0,
			"shangri_crane": 1820.0,
			"red_panda": 1520.0,
			"cloud_gibbon": 1290.0,
			"ice_lake_char": 7100.0,
			"lake_sturgeon": 990.0,
			"lotus_koi_carp": 6100.0,
			"mandarin_teal": 3620.0,
			"opal_tahr": 1180.0,
			"opal_mussel": 8600.0,
			"moon_bear": 455.0,
			"pool_deer": 1980.0,
			"mist_crane": 1690.0,
			"lotus_carp": 5550.0,
			"giant_honeybee": 4180.0,
			"colonnade_pika": 3350.0,
			"cinnabar_brine_shrimp": 7050.0,
			"fin_mouse": 3550.0,
			"fin_owl": 560.0,
			"sinter_strider": 980.0,
			"cinder_crawler": 1510.0,
			"cavern_leaper": 1170.0,
			"cloud_leopard": 172.0,
			"gapebill": 98.0,
			"hearth_stalker": 76.0,
			"bone_eater": 325.0,
			"lake_plesiosaur": 3.0,
		},
		"harvested_kg": {
			"meat": 0.0, "fish": 0.0, "roe": 0.0, "hide": 0.0, "wool": 0.0,
			"opal_wool": 0.0, "opal_pearl": 0.0, "honey": 0.0, "wax": 0.0, "tallow_wax": 0.0,
		},
	}


## Steps the 5-biome Xanadu-Sphere food web forward by `days` (`08-ECOLOGY-WEATHER.md` acceptance law:
## with predators present, every species remains inside `[0.55*K .. 1.35*K]` over 365 days;
## removing `cloud_leopard`, `gapebill` & `hearth_stalker` lets upland/caldera prey expand toward `K`, `> 1.15x` controlled).
static func step_food_web_days(ledger: Dictionary, days: int = 365, daily_human_hunt_rate: float = 0.00015) -> Dictionary:
	var caps: Dictionary = ledger["carrying_cap"]
	var pops: Dictionary = ledger["populations"]
	var harv: Dictionary = ledger["harvested_kg"]

	var prey_of_leopard: Array[String] = ["plateau_kiang", "cloud_musk_deer", "golden_takin", "opal_tahr"]
	var prey_of_gapebill: Array[String] = ["frost_trunker", "golden_takin", "plateau_kiang"]
	var prey_of_stalker: Array[String] = ["frost_trunker", "fin_mouse", "sinter_strider"]
	var prey_of_plesio: Array[String] = ["ice_lake_char", "lake_sturgeon"]

	for _d: int in range(days):
		ledger["day"] = int(ledger.get("day", 0)) + 1
		var next_p: Dictionary = pops.duplicate()

		var n_leop: float = maxf(0.0, float(pops.get("cloud_leopard", 0.0)))
		var n_gape: float = maxf(0.0, float(pops.get("gapebill", 0.0)))
		var n_stlk: float = maxf(0.0, float(pops.get("hearth_stalker", 0.0)))
		var n_ples: float = maxf(0.0, float(pops.get("lake_plesiosaur", 0.0)))

		var k_leop: float = maxf(1.0, float(caps.get("cloud_leopard", 190.0)))
		var k_gape: float = maxf(1.0, float(caps.get("gapebill", 110.0)))
		var k_stlk: float = maxf(1.0, float(caps.get("hearth_stalker", 85.0)))
		var k_ples: float = maxf(1.0, float(caps.get("lake_plesiosaur", 3.0)))

		# 1. Herbivores, birds, bivalves, bees & fish: logistic intrinsic growth minus predator & human harvest off-take
		for sp: String in caps.keys():
			if sp in ["cloud_leopard", "gapebill", "hearth_stalker", "lake_plesiosaur"]:
				continue
			var n: float = maxf(0.0, float(pops.get(sp, 0.0)))
			var k_cap: float = maxf(1.0, float(caps[sp]))
			var r_day: float = 0.0042 if sp in ["ice_lake_char", "lotus_koi_carp", "lotus_carp", "opal_mussel", "fin_mouse", "mandarin_teal", "cloud_musk_deer"] else 0.0028
			var dn: float = r_day * n * (1.0 - n / k_cap)
			var pred_loss: float = 0.0
			if sp in prey_of_leopard:
				pred_loss += 0.00056 * (n_leop / k_leop) * n
			if sp in prey_of_gapebill:
				pred_loss += 0.00042 * (n_gape / k_gape) * n
			if sp in prey_of_stalker:
				pred_loss += 0.00044 * (n_stlk / k_stlk) * n
			if sp in prey_of_plesio:
				pred_loss += 0.00068 * (n_ples / k_ples) * n

			var hum_take: float = daily_human_hunt_rate * n if sp in [
				"plateau_kiang", "yak", "ice_lake_char", "lake_sturgeon",
				"opal_tahr", "opal_mussel", "giant_honeybee", "fin_mouse"
			] else 0.0
			var info: Dictionary = XaFauna.SPECIES_CATALOG.get(sp, {})
			var yields: Dictionary = info.get("yields", {})
			if hum_take > 0.0:
				for gk: String in ["meat", "fish", "roe", "hide", "wool", "opal_wool", "opal_pearl", "honey", "wax", "tallow_wax"]:
					if yields.has(gk):
						harv[gk] = float(harv.get(gk, 0.0)) + hum_take * float(yields[gk])

			next_p[sp] = maxf(0.0, n + dn - pred_loss - hum_take)

		# 2. Predators: carrying capacity tracks live prey biomass ratio
		if n_leop > 0.0:
			var prey_ratio_l: float = (
				float(pops["plateau_kiang"]) / float(caps["plateau_kiang"])
				+ float(pops["cloud_musk_deer"]) / float(caps["cloud_musk_deer"])
				+ float(pops["golden_takin"]) / float(caps["golden_takin"])
				+ float(pops["opal_tahr"]) / float(caps["opal_tahr"])
			) / 4.0
			var eff_kl: float = maxf(10.0, k_leop * clampf(prey_ratio_l / 0.80, 0.35, 1.25))
			next_p["cloud_leopard"] = maxf(0.0, n_leop + 0.0018 * n_leop * (1.0 - n_leop / eff_kl))
		if n_gape > 0.0:
			var prey_ratio_g: float = (
				float(pops["frost_trunker"]) / float(caps["frost_trunker"])
				+ float(pops["golden_takin"]) / float(caps["golden_takin"])
				+ float(pops["plateau_kiang"]) / float(caps["plateau_kiang"])
			) / 3.0
			var eff_kg: float = maxf(6.0, k_gape * clampf(prey_ratio_g / 0.80, 0.35, 1.25))
			next_p["gapebill"] = maxf(0.0, n_gape + 0.0015 * n_gape * (1.0 - n_gape / eff_kg))
		if n_stlk > 0.0:
			var prey_ratio_s: float = (
				float(pops["frost_trunker"]) / float(caps["frost_trunker"])
				+ float(pops["fin_mouse"]) / float(caps["fin_mouse"])
				+ float(pops["sinter_strider"]) / float(caps["sinter_strider"])
			) / 3.0
			var eff_ks: float = maxf(5.0, k_stlk * clampf(prey_ratio_s / 0.82, 0.35, 1.25))
			next_p["hearth_stalker"] = maxf(0.0, n_stlk + 0.0016 * n_stlk * (1.0 - n_stlk / eff_ks))
		if n_ples > 0.0:
			next_p["lake_plesiosaur"] = clampf(n_ples, 1.0, k_ples)

		pops = next_p
	ledger["populations"] = pops
	return ledger


## Registers Xanadu's crag & highland predator sources (`cloud_leopard`, `gapebill`) into `xs_encounters.gd`,
## driven strictly by `XsDanger.roll_fn` (`KPARAMS.encounterRate`) + live food-web ledger density (no flat rate!).
static func register_encounter_sources(
	encounters: RefCounted,
	party_ctx_fn: Callable = Callable(),
	ledger: Dictionary = {}
) -> Array[Dictionary]:
	var registered: Array[Dictionary] = []
	if encounters == null:
		return registered
	var rule_dict := {"kinds": PREDATOR_KINDS, "party": DEFAULT_PARTY_RULE}
	var pops: Dictionary = ledger.get("populations", {})
	var caps: Dictionary = ledger.get("carrying_cap", {})

	var ctx_cb: Callable = party_ctx_fn if party_ctx_fn.is_valid() else func() -> Dictionary:
		return {"party": 3, "hidden": 0.0, "kmh": 1.2}

	for base_src: Dictionary in PREDATOR_SOURCES:
		var src: Dictionary = base_src.duplicate(true)
		var sp_key: String = str(src.get("species", src.get("kind", "")))
		var pop_scale: float = 1.0
		if pops.has(sp_key) and caps.has(sp_key) and float(caps[sp_key]) > 0.0:
			pop_scale = clampf(float(pops[sp_key]) / float(caps[sp_key]), 0.0, 2.0)
		src["groups"] = float(src.get("base_groups", 2.0)) * pop_scale
		var cspec: Dictionary = XaFauna.combat_spec(sp_key)
		src["combat_spec"] = cspec
		src["roll_fn"] = XsDanger.roll_fn(src, ctx_cb, rule_dict)
		encounters.call("add_source", src)
		registered.append(src)
	return registered
