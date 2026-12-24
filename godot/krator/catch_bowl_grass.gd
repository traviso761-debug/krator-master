# Catch & Bowl Oidong-Grade Multi-Ring 3D Grass Sward, Plume Grass & Underfoot Layer (`godot/krator/catch_bowl_grass.gd`)
# Preloaded by `catch_bowl.gd` (no `class_name` -> zero `--import` dependency).
# Reuses `res://shaders/grass_sward.gdshader` and `res://shaders/underfoot.gdshader` + `KratorGroundLayers.plume_tex`:
#   - `GrassNear` (0..46 m, 12-blade arched 3D tufts), `GrassMid` (27..94 m, 6-blade tufts), `GrassPlume` (1.2..54 m
#     alpha-cutout Themeda seed plumes), and `Underfoot` (0..16 m stones, twigs, leaf litter & wildflowers).
#   - Built off-thread on `WorkerThreadPool` (zero main-thread stutter; synchronous `force=true` on teleport / `--shot`).
#   - Adapts density, blade height, root color & ecological mode (`0=lush monsoon`, `1=wet sedge/oasis`,
#     `2=savannah/Bitta bunchgrass`, `3=Stalker Gate / Twins / Godsgate alpine turf`) across all 7 Catch & Bowl biomes!
extends Node3D

const ReliefScript := preload("res://krator/catch_bowl_relief.gd")

const GRASS_SHADER := preload("res://shaders/grass_sward.gdshader")
const UNDER_SHADER := preload("res://shaders/underfoot.gdshader")
const KRand := preload("res://tests/rand/krand.gd")

const NEAR_R := 46.0
const NEAR_STEP := 0.48
const MID_R0 := 27.0
const MID_R1 := 94.0
const MID_STEP := 1.22
const PLUME_R := 54.0
const PLUME_STEP := 1.95
const UNDER_R := 16.0
const UNDER_STEP := 0.68
const UNDER_KINDS := ["stone", "twig", "litter", "flower"]
const REBUILD_STEP_SQ := 12.25   # 3.5 m (< 4.5 m shader taper margin -> zero pop!)

var host: Node3D
var cam: Camera3D
var near_mmi: MultiMeshInstance3D
var mid_mmi: MultiMeshInstance3D
var plume_mmi: MultiMeshInstance3D
var _near_mat: ShaderMaterial
var _mid_mat: ShaderMaterial
var _plume_mat: ShaderMaterial
var under := {}

var enabled := true
var _last_cam := Vector3(1e12, 1e12, 1e12)
var _task_id := -1
var _pending_res := {}
var _mutex := Mutex.new()
var _snap_static := {}
var last_counts := {"near": 0, "mid": 0, "plume": 0}


func _ready() -> void:
	KratorGroundLayers.ensure_s4()

	_near_mat = ShaderMaterial.new()
	_near_mat.shader = GRASS_SHADER
	_near_mat.set_shader_parameter("fade_in_start", 0.0)
	_near_mat.set_shader_parameter("fade_in_end", 0.0)
	_near_mat.set_shader_parameter("fade_start", 31.5)
	_near_mat.set_shader_parameter("fade_end", NEAR_R - 4.5)
	_near_mat.set_shader_parameter("is_plume_card", false)

	_mid_mat = ShaderMaterial.new()
	_mid_mat.shader = GRASS_SHADER
	_mid_mat.set_shader_parameter("fade_in_start", MID_R0 + 4.5)
	_mid_mat.set_shader_parameter("fade_in_end", 41.0)
	_mid_mat.set_shader_parameter("fade_start", 66.0)
	_mid_mat.set_shader_parameter("fade_end", MID_R1 - 5.0)
	_mid_mat.set_shader_parameter("is_plume_card", false)

	_plume_mat = ShaderMaterial.new()
	_plume_mat.shader = GRASS_SHADER
	_plume_mat.set_shader_parameter("fade_in_start", 0.0)
	_plume_mat.set_shader_parameter("fade_in_end", 0.0)
	_plume_mat.set_shader_parameter("fade_start", 38.0)
	_plume_mat.set_shader_parameter("fade_end", PLUME_R - 4.5)
	_plume_mat.set_shader_parameter("is_plume_card", true)
	if KratorGroundLayers.plume_tex != null:
		_plume_mat.set_shader_parameter("plume_tex", KratorGroundLayers.plume_tex)

	near_mmi = _make_mmi("GrassNear", _build_clump_mesh(12, 0.50, 0.038, 0.25), _near_mat)
	mid_mmi = _make_mmi("GrassMid", _build_clump_mesh(6, 0.58, 0.055, 0.35), _mid_mat)
	plume_mmi = _make_mmi("GrassPlume", _build_plume_mesh(0.66, 0.78), _plume_mat)
	add_child(near_mmi)
	add_child(mid_mmi)
	add_child(plume_mmi)
	KratorFlora.attach_trample(self, [_near_mat, _mid_mat, _plume_mat])   # whoever is in the group k_trampler bends it

	for kind: String in UNDER_KINDS:
		var um := ShaderMaterial.new()
		um.shader = UNDER_SHADER
		um.set_shader_parameter("fade_start", UNDER_R - 6.5)
		um.set_shader_parameter("fade_end", UNDER_R - 3.8)
		um.set_shader_parameter("rough", 0.62 if kind == "stone" else 0.90)
		var ummi := _make_mmi("Under_" + kind, _build_under_mesh(kind), um)
		under[kind] = ummi
		add_child(ummi)


func _exit_tree() -> void:
	if _task_id >= 0:
		preload("res://krator/kworkers.gd").join(_task_id)
		_task_id = -1


func bind(h: Node3D, c: Camera3D, coast_obj: RefCounted, springs: PackedVector2Array, thermal_sites: Array) -> void:
	host = h
	cam = c
	_snap_static = {
		"nx": int(h._nx),
		"nz": int(h._nz),
		"step_m": float(h._m),
		"heights": h._heights,
		"relief": (coast_obj.relief.call("snap") if (coast_obj != null and coast_obj.relief != null) else {}),
		"rain_mm": h._rain_mm,
		"temp_c": h._temp_c,
		"cnx": int(coast_obj.cnx) if coast_obj != null else 0,
		"cnz": int(coast_obj.cnz) if coast_obj != null else 0,
		"c_step_m": float(coast_obj.c_step_m) if coast_obj != null else 1000.0,
		"c0_grid": coast_obj.c0_grid if coast_obj != null else PackedFloat32Array(),
		"cwlev_grid": coast_obj.cwlev_grid if coast_obj != null else PackedFloat32Array(),
		"crock_grid": coast_obj.crock_grid if coast_obj != null else PackedFloat32Array(),
		"cmarsh_grid": coast_obj.cmarsh_grid if coast_obj != null else PackedFloat32Array(),
		"clanh_grid": coast_obj.clanh_grid if coast_obj != null else PackedFloat32Array(),
		"f_raw_m": coast_obj.f_raw_m if coast_obj != null else PackedFloat32Array(),
		"bio_twins": coast_obj.bio_twins if coast_obj != null else PackedFloat32Array(),
		"bio_gills": coast_obj.bio_gills if coast_obj != null else PackedFloat32Array(),
		"bio_sgate": coast_obj.bio_sgate if coast_obj != null else PackedFloat32Array(),
		"bio_srange": coast_obj.bio_srange if coast_obj != null else PackedFloat32Array(),
		"springs": springs,
		"thermal_sites": thermal_sites,
		"has_plume": KratorGroundLayers.plume_tex != null,
	}
	if cam != null:
		rebuild_now(cam.global_position)


func is_busy() -> bool:
	return _task_id >= 0


func clear_all() -> void:
	for mmi: MultiMeshInstance3D in [near_mmi, mid_mmi, plume_mmi]:
		if mmi != null and mmi.multimesh != null:
			mmi.multimesh.instance_count = 0
			mmi.visible = false
	for k: String in UNDER_KINDS:
		var ummi: MultiMeshInstance3D = under.get(k)
		if ummi != null and ummi.multimesh != null:
			ummi.multimesh.instance_count = 0
			ummi.visible = false
	last_counts = {"near": 0, "mid": 0, "plume": 0}


func rebuild_now(cam_pos: Vector3) -> void:
	if _task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_task_id)
		_task_id = -1
	_pending_res.clear()
	_last_cam = cam_pos
	if not enabled or not visible or _snap_static.is_empty():
		clear_all()
		return
	var gh := _sample_shaped_h(_snap_static, cam_pos.x, cam_pos.z)
	if cam_pos.y - gh > 115.0 or cam_pos.y - gh < -3.0:
		clear_all()
		return
	var res := _build_all_buffers(_snap_static, cam_pos)
	_apply_result(res)


func _process(_dt: float) -> void:
	if host == null or cam == null or _snap_static.is_empty():
		return
	if not enabled or not visible:
		if last_counts.get("near", 0) > 0 or last_counts.get("mid", 0) > 0:
			clear_all()
		return

	if _task_id >= 0 and WorkerThreadPool.is_task_completed(_task_id):
		WorkerThreadPool.wait_for_task_completion(_task_id)
		_task_id = -1
		_mutex.lock()
		var done_res := _pending_res
		_pending_res = {}
		_mutex.unlock()
		if not done_res.is_empty():
			_apply_result(done_res)

	if _task_id >= 0:
		return

	var p := cam.global_position
	if p.distance_squared_to(_last_cam) < REBUILD_STEP_SQ:
		return
	var gh := _sample_shaped_h(_snap_static, p.x, p.z)
	if p.y - gh > 115.0 or p.y - gh < -3.0:
		_last_cam = p
		clear_all()
		return

	_last_cam = p
	var snap_copy := _snap_static
	var cam_copy := p
	_task_id = WorkerThreadPool.add_task(func() -> void:
		var built := _build_all_buffers(snap_copy, cam_copy)
		_mutex.lock()
		_pending_res = built
		_mutex.unlock()
	)


func _apply_result(res: Dictionary) -> void:
	var origin_v: Vector3 = res["origin"]
	# Shift MultiMesh node global_position to camera-snapped origin so `MODEL_MATRIX` stays small (float32 sub-mm!)
	global_position = origin_v
	_near_mat.set_shader_parameter("stream_origin", origin_v)
	_mid_mat.set_shader_parameter("stream_origin", origin_v)
	_plume_mat.set_shader_parameter("stream_origin", origin_v)

	var near_n := int(res.get("near_n", 0))
	var mid_n := int(res.get("mid_n", 0))
	var plume_n := int(res.get("plume_n", 0))
	_set_mm_buf(near_mmi, res.get("near_buf", PackedFloat32Array()), near_n)
	_set_mm_buf(mid_mmi, res.get("mid_buf", PackedFloat32Array()), mid_n)
	_set_mm_buf(plume_mmi, res.get("plume_buf", PackedFloat32Array()), plume_n)

	var ubufs: Dictionary = res.get("under_bufs", {})
	for k: String in UNDER_KINDS:
		var ummi: MultiMeshInstance3D = under.get(k)
		if ummi != null:
			var u_mat := ummi.material_override as ShaderMaterial
			if u_mat != null:
				u_mat.set_shader_parameter("stream_origin", origin_v)
			if ubufs.has(k):
				var ub: PackedFloat32Array = ubufs[k]
				_set_mm_buf(ummi, ub, int(ub.size() / 16))
			else:
				_set_mm_buf(ummi, PackedFloat32Array(), 0)
	last_counts = {"near": near_n, "mid": mid_n, "plume": plume_n}


static func _set_mm_buf(mmi: MultiMeshInstance3D, buf: PackedFloat32Array, cnt: int) -> void:
	mmi.multimesh.instance_count = cnt
	if cnt > 0:
		mmi.multimesh.buffer = buf
	mmi.visible = cnt > 0


static func _ghash(ix: int, iz: int, salt: int) -> int:
	var h := (ix * 374761393 + iz * 668265263 + salt * 1442695041) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return h ^ (h >> 16)


static func _gu01(h: int) -> float:
	return float(h & 0xffffff) / 16777216.0


static func _gpatch(x: float, z: float, cell_m: float, salt: int) -> float:
	var gx := x / cell_m
	var gz := z / cell_m
	var ix := int(floorf(gx))
	var iz := int(floorf(gz))
	var fx := gx - float(ix)
	var fz := gz - float(iz)
	fx = fx * fx * (3.0 - 2.0 * fx)
	fz = fz * fz * (3.0 - 2.0 * fz)
	var a := _gu01(_ghash(ix, iz, salt))
	var b := _gu01(_ghash(ix + 1, iz, salt))
	var c := _gu01(_ghash(ix, iz + 1, salt))
	var d := _gu01(_ghash(ix + 1, iz + 1, salt))
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fz)


static func _srgb_to_lin_c(c: float) -> float:
	var v := clampf(c, 0.0, 1.0)
	return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)


static func _srgb_to_lin3(r: float, g: float, b: float) -> Vector3:
	return Vector3(_srgb_to_lin_c(r), _srgb_to_lin_c(g), _srgb_to_lin_c(b))


# Evaluates exact coastal-shaped height off-thread using immutable CoW arrays
static func _sample_shaped_h(snap: Dictionary, wx: float, wz: float) -> float:
	var nx: int = int(snap["nx"])
	var nz: int = int(snap["nz"])
	var step_m: float = float(snap["step_m"])
	var heights: PackedFloat32Array = snap["heights"]
	if nx < 2:
		return 0.0
	var fx0 := clampf(wx / step_m, 0.0, float(nx - 1))
	var fz0 := clampf(wz / step_m, 0.0, float(nz - 1))
	var ix := mini(int(fx0), nx - 2)
	var iz := mini(int(fz0), nz - 2)
	var tx := fx0 - float(ix)
	var tz := fz0 - float(iz)
	var h00 := heights[iz * nx + ix]
	var h10 := heights[iz * nx + ix + 1]
	var h01 := heights[(iz + 1) * nx + ix]
	var h11 := heights[(iz + 1) * nx + ix + 1]
	var h_raw := (h00 + tx * (h10 - h00) + tz * (h01 - h00)) if (tx + tz <= 1.0) else (h11 + (1.0 - tx) * (h01 - h11) + (1.0 - tz) * (h10 - h11))
	if snap.has("relief"):
		h_raw += ReliefScript.at_snap(snap["relief"], wx, wz)

	var cnx: int = int(snap["cnx"])
	if cnx < 2:
		return h_raw
	var f_raw_m: PackedFloat32Array = snap["f_raw_m"]
	if absf(f_raw_m[iz * nx + ix]) > 5800.0:
		return h_raw

	var cnz: int = int(snap["cnz"])
	var c_step_m: float = float(snap["c_step_m"])
	var c0_grid: PackedFloat32Array = snap["c0_grid"]
	var cwlev_grid: PackedFloat32Array = snap["cwlev_grid"]
	var crock_grid: PackedFloat32Array = snap["crock_grid"]
	var cmarsh_grid: PackedFloat32Array = snap["cmarsh_grid"]
	var clanh_grid: PackedFloat32Array = snap["clanh_grid"]

	var cgx := clampf(wx / c_step_m, 0.0, float(cnx - 1))
	var cgz := clampf(wz / c_step_m, 0.0, float(cnz - 1))
	var c := _bilerp_flat(c0_grid, cnx, cnz, cgx, cgz)
	var rw := _bilerp_flat(crock_grid, cnx, cnz, cgx, cgz)
	var mw := _bilerp_flat(cmarsh_grid, cnx, cnz, cgx, cgz)
	if absf(c) > 4600.0:
		return h_raw
	var lv := _bilerp_flat(cwlev_grid, cnx, cnz, cgx, cgz)
	var h_land := _bilerp_flat(clanh_grid, cnx, cnz, cgx, cgz)
	var beach_slope := lerpf(lerpf(0.034, 0.011, mw), 0.26, rw)
	var shoal_slope := lerpf(lerpf(0.026, 0.014, mw), 0.16, rw)
	var h_prof := h_raw
	if c >= 0.0:
		var rise := 0.38 + c * beach_slope
		if h_raw < lv + 1.5:
			var spit_t := smoothstep(80.0, lerpf(1100.0, 550.0, rw), c)
			h_prof = lerpf(lv + rise, maxf(h_land, lv + rise), spit_t)
		else:
			h_prof = lerpf(lv + rise, h_raw, smoothstep(0.0, 160.0, c))
		h_prof = maxf(h_prof, lv + minf(0.38 + c * 0.018, 4.5))
	else:
		var d_s := -c
		var drop := 0.45 + d_s * shoal_slope
		h_prof = minf(lerpf(lv - drop, minf(minf(h_raw, lv - 1.2), lv - drop * 0.55), smoothstep(90.0, 1500.0, d_s)), lv - minf(0.42 + d_s * 0.020, 6.0))
	return lerpf(h_raw, h_prof, 1.0 - smoothstep(3200.0, 4500.0, absf(c)))


static func _bilerp_flat(g: PackedFloat32Array, w: int, h: int, fx: float, fz: float) -> float:
	var ix := clampi(int(fx), 0, w - 2)
	var iz := clampi(int(fz), 0, h - 2)
	var tx := clampf(fx - float(ix), 0.0, 1.0)
	var tz := clampf(fz - float(iz), 0.0, 1.0)
	var i00 := iz * w + ix
	return lerpf(lerpf(g[i00], g[i00 + 1], tx), lerpf(g[i00 + w], g[i00 + w + 1], tx), tz)


# Evaluates grass suitability, ecological mode (0..3), height scale, plume chance & linear root color at `(wx, wz)`
static func _sample_eco_at(snap: Dictionary, wx: float, wz: float, out_info: PackedFloat32Array) -> bool:
	var nx: int = int(snap["nx"])
	var nz: int = int(snap["nz"])
	var step_m: float = float(snap["step_m"])
	if wx < 0.0 or wz < 0.0 or wx > float(nx - 1) * step_m or wz > float(nz - 1) * step_m:
		return false

	# Check shoreline distance (`c_m < 1.5 m` = underwater / wet swash)
	var cnx: int = int(snap["cnx"])
	var cnz: int = int(snap["cnz"])
	var c_step_m: float = float(snap["c_step_m"])
	var coast_c := 9999.0
	if cnx >= 2:
		coast_c = _bilerp_flat(snap["c0_grid"], cnx, cnz, clampf(wx / c_step_m, 0.0, float(cnx - 1)), clampf(wz / c_step_m, 0.0, float(cnz - 1)))
		if coast_c < 2.5:
			return false

	var gy := _sample_shaped_h(snap, wx, wz)
	var eps := 16.0
	var dhx := (_sample_shaped_h(snap, wx + eps, wz) - _sample_shaped_h(snap, wx - eps, wz)) / (2.0 * eps)
	var dhz := (_sample_shaped_h(snap, wx, wz + eps) - _sample_shaped_h(snap, wx, wz - eps)) / (2.0 * eps)
	var nrm := Vector3(-dhx, 1.0, -dhz).normalized()
	var slope := clampf(1.0 - nrm.y, 0.0, 1.0)
	if slope > 0.34:
		return false

	var gx := clampf(wx / step_m, 0.0, float(nx - 1))
	var gz := clampf(wz / step_m, 0.0, float(nz - 1))
	var rain := _bilerp_flat(snap["rain_mm"], nx, nz, gx, gz)
	var temp := _bilerp_flat(snap["temp_c"], nx, nz, gx, gz)
	var twins_w := _bilerp_flat(snap["bio_twins"], nx, nz, gx, gz)
	var gills_w := _bilerp_flat(snap["bio_gills"], nx, nz, gx, gz)
	var sgate_w := _bilerp_flat(snap["bio_sgate"], nx, nz, gx, gz)
	var srange_w := _bilerp_flat(snap["bio_srange"], nx, nz, gx, gz)

	# Check proximity to Catch oasis springs (Bitta, Kolli, Arfwai, Stair, Lasso) & Twins/Vapora thermal oases
	var springs: PackedVector2Array = snap["springs"]
	var d_spring := 1.0e9
	for sp: Vector2 in springs:
		var ds := Vector2(wx - sp.x, wz - sp.y).length()
		if ds < d_spring:
			d_spring = ds

	var therm_sites: Array = snap["thermal_sites"]
	var therm_turf := 0.0
	for ts_any in therm_sites:
		var ts: Vector4 = ts_any
		var dr := Vector2(wx - ts.x, wz - ts.y).length() / maxf(ts.z, 50.0)
		if dr > 0.22 and dr < 1.15:
			therm_turf = maxf(therm_turf, (1.0 - absf(dr - 0.62) / 0.52) * ts.w)

	var dens := 0.0
	var eco := 2       # 0=lush monsoon, 1=wet sedge, 2=savannah/steppe tussock, 3=alpine turf
	var h_scale := 1.0
	var plume_k := 0.0
	var root_lin := _srgb_to_lin3(0.45, 0.38, 0.26)

	var tuss_patch := smoothstep(0.40, 0.78, _gpatch(wx, wz, 5.8, 919))

	if rain >= 720.0 and temp >= 12.0:
		# 1. Mantis Monsoon Forest & Golden Savannah Woodland (dense Oidong-grade sward + tall seed plumes!)
		var mon_t := smoothstep(980.0, 1320.0, rain)
		dens = lerpf(0.78, 0.96, mon_t)
		eco = 0 if mon_t > 0.45 else (1 if coast_c < 220.0 else 2)
		h_scale = lerpf(0.92, 1.18, mon_t)
		plume_k = lerpf(0.66, 0.50, mon_t)
		root_lin = _srgb_to_lin3(0.42, 0.44, 0.20).lerp(_srgb_to_lin3(0.20, 0.32, 0.13), mon_t)
	elif therm_turf > 0.12:
		# 2. Montane Twins Five Steaming Stones Geothermal Oases & Lake Vapora warm bobby-sock sedge turf!
		dens = clampf(therm_turf * 0.90, 0.0, 0.90)
		eco = 1
		h_scale = 0.78
		plume_k = 0.32
		root_lin = _srgb_to_lin3(0.28, 0.45, 0.18)
	elif gills_w > 0.22 and gy >= 2900.0 and gy <= 5600.0:
		# 3. White Gills (`card.turf.limed`): clumped limed steppe-tussock rings around carbonate dew meadows!
		var ring_fiss := sin((wx * 0.0042 + wz * 0.0031) + 1.8 * sin(wx * 0.0011 - wz * 0.0014))
		var meadow := 1.0 - smoothstep(0.15, 0.65, absf(ring_fiss))
		dens = meadow * (0.28 + 0.72 * tuss_patch) * gills_w * 0.46
		eco = 3
		h_scale = 0.52
		plume_k = 0.14
		root_lin = _srgb_to_lin3(0.58, 0.59, 0.52)
	elif sgate_w > 0.25 and gy < 3150.0:
		# 4. Stalker Gate (`slotgrass` / Venturi grass tussocks in sheltered graben floors!)
		dens = sgate_w * (0.35 + 0.65 * tuss_patch) * (1.0 - smoothstep(2600.0, 3150.0, gy)) * 0.58
		eco = 3
		h_scale = 0.68
		plume_k = 0.24
		root_lin = _srgb_to_lin3(0.32, 0.37, 0.24)
	elif d_spring < 7500.0 or (coast_c < 900.0 and gy > -650.0 and gy < 4300.0):
		# 5. Bitta, Kolli, Arfwai, Stair, Lasso Tugai Oases & Highland Tarn Meadows!
		var oas_core := 1.0 - smoothstep(450.0, 2200.0, d_spring)
		var oas_fringe := 1.0 - smoothstep(1800.0, 7200.0, d_spring)
		var shore_m := 1.0 - smoothstep(80.0, 850.0, coast_c)
		var oas_k := maxf(lerpf(oas_fringe * tuss_patch, 0.85, oas_core), shore_m * (0.45 + 0.55 * tuss_patch))
		dens = oas_k * (0.56 if rain > 180.0 else 0.40)
		eco = 3 if gy > 2800.0 else 2
		h_scale = lerpf(0.54, 0.76, oas_core) if gy < 2800.0 else 0.60
		plume_k = 0.26 if gy < 2800.0 else 0.16
		root_lin = _srgb_to_lin3(0.52, 0.44, 0.28) if gy < 2800.0 else _srgb_to_lin3(0.34, 0.36, 0.24)
	elif gy > -450.0 and gy < 2600.0 and rain >= 32.0 and twins_w < 0.25 and srange_w < 0.35:
		# 6. Semiarid desert-steppe bunchgrass clumps in shallow Catch/Bowl swales (zero on Bowl halite pans < -650 m!)
		var swale := _gpatch(wx, wz, 42.0, 881)
		if swale > 0.56:
			dens = (swale - 0.56) * 0.85 * smoothstep(32.0, 140.0, rain)
			eco = 2
			h_scale = 0.68
			plume_k = 0.22
			root_lin = _srgb_to_lin3(0.56, 0.45, 0.30)

	dens *= 1.0 - smoothstep(0.16, 0.34, slope)
	if dens <= 0.015:
		return false

	# a pasture eaten down (krator/bands/band_living.gd `graze_discs`: x, z, the eaten radius): cropped short and thinned
	var gdiscs: Variant = snap.get("graze_discs")
	if gdiscs != null:
		for gd: Vector3 in (gdiscs as Array):
			var gdx := wx - gd.x
			var gdz := wz - gd.y
			if gdx * gdx + gdz * gdz < gd.z * gd.z:
				h_scale *= 0.34
				dens *= 0.62
				break

	out_info[0] = gy
	out_info[1] = nrm.x
	out_info[2] = nrm.y
	out_info[3] = nrm.z
	out_info[4] = root_lin.x
	out_info[5] = root_lin.y
	out_info[6] = root_lin.z
	out_info[7] = dens
	out_info[8] = float(eco)
	out_info[9] = h_scale
	out_info[10] = plume_k
	return true


static func _build_all_buffers(snap: Dictionary, cam_pos: Vector3) -> Dictionary:
	# Snap local origin to 64 m grid so MultiMesh vertex coordinates stay within +-120 m of origin
	var ox := floorf(cam_pos.x / 64.0) * 64.0
	var oy := floorf(cam_pos.y / 64.0) * 64.0
	var oz := floorf(cam_pos.z / 64.0) * 64.0
	var origin_v := Vector3(ox, oy, oz)

	var gs := PackedFloat32Array()
	gs.resize(11)
	var near_buf := PackedFloat32Array()
	var mid_buf := PackedFloat32Array()
	var plume_buf := PackedFloat32Array()

	var near_n := _populate_ring(snap, cam_pos, ox, oy, oz, 0.0, NEAR_R, NEAR_STEP, 7103, 1.0, false, gs, near_buf)
	var mid_n := _populate_ring(snap, cam_pos, ox, oy, oz, MID_R0, MID_R1, MID_STEP, 7309, 1.16, false, gs, mid_buf)
	var plume_n := 0
	if bool(snap.get("has_plume", false)):
		plume_n = _populate_ring(snap, cam_pos, ox, oy, oz, 1.4, PLUME_R, PLUME_STEP, 7517, 1.05, true, gs, plume_buf)
	var under_bufs := _populate_under(snap, cam_pos, ox, oy, oz, gs)

	return {
		"origin": origin_v,
		"near_buf": near_buf,
		"near_n": near_n,
		"mid_buf": mid_buf,
		"mid_n": mid_n,
		"plume_buf": plume_buf,
		"plume_n": plume_n,
		"under_bufs": under_bufs,
	}


static func _populate_ring(
		snap: Dictionary, cam_pos: Vector3, ox: float, oy: float, oz: float,
		r_min: float, r_max: float, step: float, salt: int, sc_mul: float, is_plume: bool,
		gs: PackedFloat32Array, out: PackedFloat32Array) -> int:
	var r_min2 := r_min * r_min
	var r_max2 := r_max * r_max
	var ix0 := int(floorf((cam_pos.x - r_max) / step))
	var ix1 := int(floorf((cam_pos.x + r_max) / step))
	var iz0 := int(floorf((cam_pos.z - r_max) / step))
	var iz1 := int(floorf((cam_pos.z + r_max) / step))
	var cnt := 0

	for iz: int in range(iz0, iz1 + 1):
		for ix: int in range(ix0, ix1 + 1):
			var h0 := _ghash(ix, iz, salt)
			var wx := (float(ix) + 0.12 + 0.76 * _gu01(h0)) * step
			var wz := (float(iz) + 0.12 + 0.76 * _gu01(_ghash(ix, iz, salt + 11))) * step
			var dx := wx - cam_pos.x
			var dz := wz - cam_pos.z
			var d2 := dx * dx + dz * dz
			if d2 < r_min2 or d2 > r_max2:
				continue
			if not _sample_eco_at(snap, wx, wz, gs):
				continue
			var gy := gs[0]
			if d2 + (gy - cam_pos.y) * (gy - cam_pos.y) > r_max2:
				continue

			var patch := _gpatch(wx, wz, 13.5, salt + 17)
			var bare := _gpatch(wx, wz, 3.8, salt + 71) * 0.65 + _gpatch(wx, wz, 1.3, salt + 73) * 0.35
			var dens := gs[7] * (0.68 + 0.42 * patch) * smoothstep(0.16, 0.28, bare)
			if is_plume:
				dens *= gs[10] * smoothstep(0.30, 0.76, patch)
			if _gu01(_ghash(ix, iz, salt + 23)) > dens:
				continue

			var nrm := Vector3(gs[1], gs[2], gs[3])
			var yaw := _gu01(_ghash(ix, iz, salt + 37)) * TAU
			var u_sc := _gu01(_ghash(ix, iz, salt + 43))
			var sc := (0.76 + 0.58 * u_sc) * sc_mul * gs[9] * (0.70 + 0.42 * patch)

			var up := Vector3.UP.lerp(nrm, 0.46).normalized()
			var fwd0 := Vector3(sin(yaw), 0.0, cos(yaw))
			var rgt := up.cross(fwd0)
			rgt = Vector3.RIGHT if rgt.length_squared() < 1e-5 else rgt.normalized()
			var fwd := rgt.cross(up).normalized()
			rgt *= sc
			up *= sc
			fwd *= sc

			var eco := int(gs[8])
			var phase := clampf(_gu01(_ghash(ix, iz, salt + 59)), 0.002, 0.996)
			var packed_a := float(eco) * 4.0 + phase

			out.append(rgt.x); out.append(up.x); out.append(fwd.x); out.append(wx - ox)
			out.append(rgt.y); out.append(up.y); out.append(fwd.y); out.append(gy - oy)
			out.append(rgt.z); out.append(up.z); out.append(fwd.z); out.append(wz - oz)
			out.append(gs[4]); out.append(gs[5]); out.append(gs[6]); out.append(packed_a)
			cnt += 1
	return cnt


static func _populate_under(
		snap: Dictionary, cam_pos: Vector3, ox: float, oy: float, oz: float, gs: PackedFloat32Array) -> Dictionary:
	var lists := {}
	var r2 := UNDER_R * UNDER_R
	var ix0 := int(floorf((cam_pos.x - UNDER_R) / UNDER_STEP))
	var ix1 := int(floorf((cam_pos.x + UNDER_R) / UNDER_STEP))
	var iz0 := int(floorf((cam_pos.z - UNDER_R) / UNDER_STEP))
	var iz1 := int(floorf((cam_pos.z + UNDER_R) / UNDER_STEP))
	var pal: Array[Vector3] = [
		Vector3(0.88, 0.78, 0.24),
		Vector3(0.84, 0.86, 0.90),
		Vector3(0.82, 0.34, 0.28),
		Vector3(0.58, 0.42, 0.78),
	]
	for iz: int in range(iz0, iz1 + 1):
		for ix: int in range(ix0, ix1 + 1):
			var h := KRand.cell(5311, ix, iz)
			var u0 := KRand.unit(h)
			if u0 > 0.44:
				continue
			var u1 := KRand.unit(KRand.mix32(h + 1))
			var u2 := KRand.unit(KRand.mix32(h + 2))
			var u3 := KRand.unit(KRand.mix32(h + 3))
			var wx := (float(ix) + 0.1 + 0.8 * u1) * UNDER_STEP
			var wz := (float(iz) + 0.1 + 0.8 * u2) * UNDER_STEP
			var dx := wx - cam_pos.x
			var dz := wz - cam_pos.z
			if dx * dx + dz * dz > r2:
				continue
			var has_grass := _sample_eco_at(snap, wx, wz, gs)
			if not has_grass:
				# On arid desert/volcanic ground, scatter occasional small pebbles only
				if u3 > 0.14:
					continue
				var gy_b := _sample_shaped_h(snap, wx, wz)
				gs[0] = gy_b; gs[1] = 0.0; gs[2] = 1.0; gs[3] = 0.0
				gs[4] = 0.26; gs[5] = 0.22; gs[6] = 0.18; gs[7] = 0.0

			var lush := gs[7]
			var kind := "stone"
			if lush > 0.45:
				if u3 > 0.83:
					kind = "flower"
				elif u3 > 0.52:
					kind = "litter"
				elif u3 > 0.26:
					kind = "twig"
			elif lush > 0.10 and u3 > 0.55:
				kind = "twig"

			var col := Vector3(gs[4], gs[5], gs[6])
			var tint := Vector3(0.26, 0.24, 0.21) * (0.75 + 0.50 * u1)
			if kind == "twig":
				tint = Vector3(0.20, 0.15, 0.10) * (0.75 + 0.45 * u1)
			elif kind == "litter":
				tint = Vector3(0.28, 0.20, 0.09).lerp(Vector3(0.18, 0.24, 0.08), u1)
			elif kind == "flower":
				tint = pal[clampi(int(u1 * 3.999), 0, 3)]
			else:
				tint = tint.lerp(col * 1.08, 0.55)

			var nrm := Vector3(gs[1], gs[2], gs[3])
			var yaw := u2 * TAU
			var sc := (1.0 + 1.5 * u1 * u1) * (1.6 if kind == "stone" and u2 > 0.82 else 1.0)
			var up := Vector3.UP.lerp(nrm, 0.88 if kind != "flower" else 0.30).normalized()
			var fwd0 := Vector3(sin(yaw), 0.0, cos(yaw))
			var rgt := up.cross(fwd0)
			rgt = Vector3.RIGHT if rgt.length_squared() < 1e-5 else rgt.normalized()
			var fwd := rgt.cross(up).normalized()
			var arr: Array
			if lists.has(kind):
				arr = lists[kind]
			else:
				arr = []
				lists[kind] = arr
			arr.append(rgt.x * sc); arr.append(up.x * sc); arr.append(fwd.x * sc); arr.append(wx - ox)
			arr.append(rgt.y * sc); arr.append(up.y * sc); arr.append(fwd.y * sc); arr.append(gs[0] - oy)
			arr.append(rgt.z * sc); arr.append(up.z * sc); arr.append(fwd.z * sc); arr.append(wz - oz)
			arr.append(tint.x); arr.append(tint.y); arr.append(tint.z); arr.append(u3)

	var out := {}
	for k: String in lists:
		out[k] = PackedFloat32Array(lists[k] as Array)
	return out


static func _make_mmi(nm: String, mesh: ArrayMesh, mat: ShaderMaterial) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = false
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = 0
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nm
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visible = false
	return mmi


static func _build_clump_mesh(n_blades: int, base_h: float, half_w: float, spread_r: float) -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for b: int in n_blades:
		var ang := (float(b) + 0.37 * float((b * 5) % 7)) / float(n_blades) * TAU
		var ca := cos(ang); var sa := sin(ang)
		var dir := Vector3(ca, 0.0, sa)
		var side := Vector3(-sa, 0.0, ca)
		var r0 := spread_r * (0.24 + 0.76 * fmod(float(b) * 0.618034, 1.0))
		var h := base_h * (0.74 + 0.54 * fmod(float(b) * 0.381966 + 0.21, 1.0))
		var arch := h * (0.26 + 0.24 * fmod(float(b) * 0.754877, 1.0))
		var hw0 := half_w * (0.85 + 0.30 * float(b & 1))
		var hw1 := hw0 * 0.58
		var base_p := dir * r0 + Vector3(0.0, -0.025, 0.0)
		var mid_p := base_p + dir * (arch * 0.38) + Vector3(0.0, h * 0.54, 0.0)
		var tip_p := base_p + dir * arch + Vector3(0.0, h, 0.0)
		var t0 := (mid_p - base_p).normalized()
		var t1 := (tip_p - mid_p).normalized()
		var n0 := side.cross(t0).normalized()
		var n1 := side.cross(t1).normalized()
		if n0.y < 0.0: n0 = -n0
		if n1.y < 0.0: n1 = -n1
		var v0 := verts.size()
		verts.append(base_p - side * hw0); verts.append(base_p + side * hw0)
		verts.append(mid_p - side * hw1); verts.append(mid_p + side * hw1)
		verts.append(tip_p)
		norms.append((n0 - side * 0.22).normalized()); norms.append((n0 + side * 0.22).normalized())
		norms.append((n1 - side * 0.18).normalized()); norms.append((n1 + side * 0.18).normalized())
		norms.append((n1 + Vector3(0.0, 0.35, 0.0)).normalized())
		uvs.append(Vector2(0.0, 0.0)); uvs.append(Vector2(1.0, 0.0))
		uvs.append(Vector2(0.15, 0.54)); uvs.append(Vector2(0.85, 0.54))
		uvs.append(Vector2(0.5, 1.0))
		indices.append_array([v0, v0 + 1, v0 + 2, v0 + 1, v0 + 3, v0 + 2, v0 + 2, v0 + 3, v0 + 4])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = indices
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


static func _build_plume_mesh(w: float, h: float) -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var hw := w * 0.5
	for q: int in 2:
		var ang := float(q) * (PI * 0.5) + 0.32
		var side := Vector3(cos(ang), 0.0, sin(ang)) * hw
		var nrm := Vector3(-sin(ang), 0.35, cos(ang)).normalized()
		var v0 := verts.size()
		verts.append(Vector3(-side.x, -0.03, -side.z))
		verts.append(Vector3(side.x, -0.03, side.z))
		verts.append(Vector3(-side.x, h, -side.z))
		verts.append(Vector3(side.x, h, side.z))
		for _k: int in 4:
			norms.append(nrm)
		uvs.append(Vector2(0.0, 0.0)); uvs.append(Vector2(1.0, 0.0))
		uvs.append(Vector2(0.0, 1.0)); uvs.append(Vector2(1.0, 1.0))
		indices.append_array([v0, v0 + 1, v0 + 2, v0 + 1, v0 + 3, v0 + 2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = indices
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


static func _tri_u(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, petal: float) -> void:
	for v: Vector3 in [a, b, c]:
		st.set_color(Color(petal, 0.0, 0.0))
		st.add_vertex(v)


static func _build_under_mesh(kind: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if kind == "stone":
		var ring := 6
		var top := Vector3(0.02, 0.07, -0.01)
		var pts: Array = []
		for i: int in ring:
			var a := TAU * float(i) / float(ring)
			var r := 0.085 + 0.03 * sin(a * 2.0 + 0.7)
			pts.append([Vector3(cos(a) * r, 0.035 + 0.012 * cos(a * 3.0), sin(a) * r), Vector3(cos(a) * r * 1.08, -0.02, sin(a) * r * 1.08)])
		for i: int in ring:
			var j := (i + 1) % ring
			_tri_u(st, top, pts[j][0], pts[i][0], 0.0)
			_tri_u(st, pts[i][0], pts[j][0], pts[j][1], 0.0)
			_tri_u(st, pts[i][0], pts[j][1], pts[i][1], 0.0)
	elif kind == "twig":
		var path: Array[Vector3] = [Vector3(-0.16, 0.012, 0.0), Vector3(-0.03, 0.022, 0.02), Vector3(0.09, 0.014, -0.015), Vector3(0.18, 0.02, 0.03)]
		for i: int in path.size() - 1:
			var a: Vector3 = path[i]
			var b: Vector3 = path[i + 1]
			var w := 0.009 * (1.0 - 0.2 * float(i))
			var offs: Array[Vector3] = [Vector3(0, w, 0), Vector3(0, -w * 0.5, w), Vector3(0, -w * 0.5, -w)]
			for k: int in 3:
				var o0: Vector3 = offs[k]
				var o1: Vector3 = offs[(k + 1) % 3]
				_tri_u(st, a + o0, b + o0, b + o1, 0.0)
				_tri_u(st, a + o0, b + o1, a + o1, 0.0)
	elif kind == "litter":
		for l: int in 3:
			var a := TAU * float(l) / 3.0 + 0.5
			var c := Vector3(cos(a) * 0.07, 0.006 + 0.004 * float(l), sin(a) * 0.07)
			var d := Vector3(cos(a + 1.1), 0.0, sin(a + 1.1))
			var sdir := Vector3(-d.z, 0.0, d.x)
			var tip := c + d * 0.06 + Vector3(0, 0.012, 0)
			var tail := c - d * 0.06
			_tri_u(st, tail, c + sdir * 0.028, tip, 0.0)
			_tri_u(st, tail, tip, c - sdir * 0.028, 0.0)
	else:
		var top := Vector3(0.01, 0.20, 0.0)
		for k: int in 3:
			var a := TAU * float(k) / 3.0
			var a2 := TAU * float(k + 1) / 3.0
			_tri_u(st, Vector3(cos(a) * 0.004, 0.0, sin(a) * 0.004), Vector3(cos(a2) * 0.004, 0.0, sin(a2) * 0.004), top, 0.0)
		for k: int in 5:
			var a := TAU * float(k) / 5.0
			var d := Vector3(cos(a), 0.25, sin(a)).normalized()
			var sdir := Vector3(-d.z, 0.0, d.x).normalized()
			_tri_u(st, top, top + d * 0.035 + sdir * 0.014, top + d * 0.05, 1.0)
			_tri_u(st, top, top + d * 0.05, top + d * 0.035 - sdir * 0.014, 1.0)
	st.generate_normals()
	return st.commit()
