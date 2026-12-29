# Biome Testbed 3D Wind-Animated Grass Sward, Seed Plumes & Underfoot Litter (`godot/krator/biome_testbed_grass.gd`).
# Adapts sward density, blade stature, patchiness, ecological palette, and underfoot stones/twigs/litter/flowers across
# all 16 biomes while strictly suppressing grass on glacial ice, active volcanic cones, boiling sinter, cliffs, and water.
#
# THE SWARD IN CELLS (the owner, 2026-12-13: "camera often can way outrun the pace of grass drawing"). Each ring (near, mid,
# far, the plumes, the underfoot) is cut into fixed world cells (16, 32, 64, 16, 16 m). A cell's instances depend only on
# its lattice (the same lattice, hashes and sampler calls the whole-ring build had), so a cell is built once, on a worker,
# and kept while the eye is near: moving builds only the cells coming into range, never the whole ring again (the whole
# ring was ~110k lattice points, 1.5 s in the meadow and ~5 s on the carved ground, rebuilt every 11 m: at 40 m/s the eye
# had left the near ring before it landed). Several cells build at once (`workers_max`), nearest first to where the eye
# will be (`lookahead_s` along its velocity), and the cells round the eye are drawn by concatenating their buffers into
# one MultiMesh per ring and 1 km block (instances relative to the block's corner, so a cell's buffer never changes and
# the rings never re-translate). A cell is drawn whole: its blades past the ring's radius are scaled to nothing by the
# shader's distance fade, as the old ring's padding was. Where the sampler reads in bulk (Xanadu), a cell asks it once a
# field, not ten times a blade (_build_cell_fast: script calls on the workers slow the main thread's). While the near
# ring's cells are still building (a fast flight), the mid ring's cell over them is drawn as the fill, faded as the near
# ring is, so the ground round the eye is never bare while it waits.
extends Node3D

const GRASS_SHADER := preload("res://shaders/grass_sward.gdshader")
const UNDER_SHADER := preload("res://shaders/underfoot.gdshader")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")
const LandformsScript := preload("res://krator/biome_testbed_landforms.gd")

const NEAR_R := 56.0
const NEAR_STEP := 0.52
const MID_R0 := 30.0
const MID_R1 := 124.0
const MID_STEP := 1.32
const FAR_R0 := 78.0
const FAR_R1 := 196.0
const FAR_STEP := 2.65
const PLUME_R := 60.0
const PLUME_STEP := 1.95
const UNDER_R := 20.0
const UNDER_STEP := 0.75
const UNDER_KINDS := ["stone", "twig", "litter", "flower"]

## the rings, by index: their lattice step, cell size, radii and the outputs (MultiMeshes) a cell of them fills
const L_NAME := ["near", "mid", "far", "plume", "under"]
const L_STEP := [NEAR_STEP, MID_STEP, FAR_STEP, PLUME_STEP, UNDER_STEP]
const L_CELL := [16.0, 32.0, 64.0, 16.0, 16.0]
const L_R0 := [0.0, MID_R0, FAR_R0, 0.0, 0.0]
const L_R1 := [NEAR_R, MID_R1, FAR_R1, PLUME_R, UNDER_R]
const L_OUTS := [["near"], ["mid"], ["far"], ["plume"], ["stone", "twig", "litter", "flower"]]
const OUT_NAMES := ["near", "mid", "far", "plume", "stone", "twig", "litter", "flower", "fill"]
const OUT_IDX := {"near": 0, "mid": 1, "far": 2, "plume": 3, "stone": 4, "twig": 5, "litter": 6, "flower": 7, "fill": 8}
## the band of each grass ring's blades the shader draws at all (its fades and their staggers, _ready's parameters): a cell
## wholly outside it is built (the plan's reach) but not drawn, its blades all shrunk to nothing there
const L_VIS0 := [0.0, 29.9, 77.6, 0.0, 0.0]
const L_VIS1 := [52.0, 122.0, 196.0, PLUME_R + PLUME_STEP, UNDER_R + UNDER_STEP]
const BLOCK := 1024.0                # m: the instances' frame (a multiple of every cell size)
const PLAN_STEP := 2.0               # m the eye moves before the wanted cells are listed again
const ASM_STEP := 3.0                # m the eye moves before the drawn cells are chosen again
const LOOK_MAX := 260.0              # m: the farthest the look-ahead reaches
const AIM_S := 0.25                  # s ahead along the velocity the build order is measured from
const EVICT_PAD := 96.0              # m past a ring's reach (and the look-ahead) a kept cell is dropped
const UPLOAD_BYTES := 1572864        # buffer bytes uploaded a frame (at least one MultiMesh a frame)

var sampler: RefCounted
var cam: Camera3D
var _near_mat: ShaderMaterial
var _mid_mat: ShaderMaterial
var _far_mat: ShaderMaterial
var _plume_mat: ShaderMaterial
var _fill_mat: ShaderMaterial
var _out_mat := {}                   # output name -> material
var _out_mesh := {}                  # output name -> mesh
var _out_node := {"near": "GrassNear", "mid": "GrassMid", "far": "GrassFar", "plume": "GrassPlume",
	"stone": "Under_stone", "twig": "Under_twig", "litter": "Under_litter", "flower": "Under_flower", "fill": "GrassFill"}
var _mmis := {}                      # output name -> {Vector2i block -> MultiMeshInstance3D}
var _mmi_sig := {}                   # Vector3i(output, bx, bz) -> the hash of the cells it holds

var enabled := true
## somebody else draws the grass within the near ring's reach (krator/near_ground.gd, by the biomes' own soils): no near ring, no plumes, no fill
var near_elsewhere := false:
	set(v):
		if v != near_elsewhere:
			near_elsewhere = v
			_ctx = {}      # (_check_ctx: every cell again)
## and who that is (krator/near_ground.gd). It has no grass on a town's lawn or a camp's floor, and until 2026-12-27 nobody had: the grass ended 34 m from
## whoever walked there. Now the near ring and the plumes stand where its own does not. null: they stand nowhere (--bare-lawns)
var near_by: Object = null:
	set(v):
		if v != near_by:
			near_by = v
			_whose = {}
			_ctx = {}
var _whose := {}                     # Vector3i(ring, cx, cz) -> true: every blade of that cell is near_by's
## a floating origin (xanadu_open.gd): true samples and places in the parent's frame (the scene frame under a SceneAnchor),
## the eye carried into it, so a rebase moves no blade and re-rolls no lattice. False (every other scene): the world frame
var parent_frame := false
## cells built at once on the worker pool (-1: by the processor count); 1 is the old single worker's pace
var workers_max := -1
## THE PAUSE AT SPEED (2026-12-14): over pause_speed (the eye's smoothed m/s) no cell is planned or started, and they start
## again under resume_speed. At 160 m/s the rings cannot be built in time on any count of workers (the near ring stayed 88%
## bare), while their builds slow every script call on the main thread (tests/perf/sward_cell_probe.gd: the frames' node
## time went from 63 to 155 ms): flying that fast, the sward keeps what it has drawn and builds again as the eye slows
var pause_speed := 110.0
var resume_speed := 90.0
var _paused := false
## seconds ahead along the eye's velocity whose cells are fetched before they come into range (0: none)
var lookahead_s := 0.8

var _cells := {}                     # Vector3i(ring, cx, cz) -> {output name -> PackedFloat32Array}
var _inflight := {}                  # Vector3i -> true
var _cell_tasks := {}                # task id -> Vector3i
var _done: Array = []                # [key, gen, cell, us] from the workers (under _mutex)
var _gen := 0                        # bumped when the cells are dropped: a task of an older gen is thrown away
var _ctx := {}
var _ctx_sig := ""
var _pending: Array = []             # keys wanted and not built, nearest first
var _plan_eye := Vector3(1e12, 0.0, 1e12)
var _asm_eye := Vector3(1e12, 0.0, 1e12)
var _asm_task := -1
var _asm_res := {}
var _asm_dirty := true
var _vel := Vector3.ZERO
var _prev_eye := Vector3.INF
var _cleared := false
var _stream_o := Vector3.INF
var _shown := {}                     # Vector3i -> true: the cells on the GPU
var _shown_eye := Vector3.INF
var _staged_keys := {}
var _staged_eye := Vector3.INF
var _frame := 0
var _mutex := Mutex.new()
## true while anything is built or uploaded (a cell task, the assembly): the old single task's id, read by tests as busy
var _task_id := -1
var _staged_res := {}                # Vector3i(output, bx, bz) -> [out, block, buffer, count, hash]: the uploads waiting
var last_counts := {"near": 0, "mid": 0, "far": 0, "plume": 0, "under": 0, "fill": 0}
var _counts_by := {}                 # Vector3i(output, bx, bz) -> count
# the pace (tests/xanadu_sward_pace_test.gd): cells built, their time, the assemblies
var _st_cells := 0
var _st_cell_us := 0
var _st_asm := 0
var _st_asm_us := 0
var _st_new: Array = []
var _st_proc_us := 0
var _st_proc_max := 0
var _st_proc_n := 0
var _clear_gen := 0                  # bumped by clear_all: an assembly started before it is thrown away
var _asm_clear_gen := 0
var _quick_h := false                 # the sampler reads the eye's ground without filling its lattice (terrain_h_quick)


static var _env_cache := {}


static func _static_init() -> void:
	for k: String in ["KRATOR_RR_PASS", "KRATOR_LB_PASS", "KRATOR_TW_PASS", "KRATOR_CT_PASS", "KRATOR_TB_PASS",
			"KRATOR_MVG_PASS", "KRATOR_GV_PASS", "KRATOR_BC_PASS", "KRATOR_RS_PASS", "KRATOR_CB_PASS", "KRATOR_KR_PASS",
			"KRATOR_OH_PASS", "KRATOR_AE_PASS"]:
		_env_cache[k] = OS.get_environment(k) != "0"


## a KRATOR_*_PASS switch: on unless the environment says 0 (read once: the cell workers only read the table)
static func _env_on(k: String) -> bool:
	var v: Variant = _env_cache.get(k)
	if v == null:
		return OS.get_environment(k) != "0"
	return v


func _ready() -> void:
	KratorGroundLayers.ensure_s4()
	if workers_max < 0:
		workers_max = clampi(OS.get_processor_count() / 3, 1, 5)

	_near_mat = ShaderMaterial.new()
	_near_mat.shader = GRASS_SHADER
	_near_mat.set_shader_parameter("fade_in_start", 0.0)
	_near_mat.set_shader_parameter("fade_in_end", 0.0)
	_near_mat.set_shader_parameter("fade_start", 33.0)
	_near_mat.set_shader_parameter("fade_end", NEAR_R - 9.0)
	_near_mat.set_shader_parameter("stagger_m", 10.0)
	_near_mat.set_shader_parameter("far_melt", false)
	_near_mat.set_shader_parameter("is_plume_card", false)

	_mid_mat = ShaderMaterial.new()
	_mid_mat.shader = GRASS_SHADER
	_mid_mat.set_shader_parameter("fade_in_start", MID_R0 + 4.0)
	_mid_mat.set_shader_parameter("fade_in_end", 45.0)
	_mid_mat.set_shader_parameter("fade_start", 82.0)
	_mid_mat.set_shader_parameter("fade_end", MID_R1 - 11.0)
	_mid_mat.set_shader_parameter("stagger_m", 18.0)
	_mid_mat.set_shader_parameter("far_melt", false)
	_mid_mat.set_shader_parameter("is_plume_card", false)

	_far_mat = ShaderMaterial.new()
	_far_mat.shader = GRASS_SHADER
	_far_mat.set_shader_parameter("fade_in_start", FAR_R0 + 6.0)
	_far_mat.set_shader_parameter("fade_in_end", 106.0)
	_far_mat.set_shader_parameter("fade_start", 126.0)
	_far_mat.set_shader_parameter("fade_end", FAR_R1 - 14.0)
	_far_mat.set_shader_parameter("stagger_m", 28.0)
	_far_mat.set_shader_parameter("far_melt", true)
	_far_mat.set_shader_parameter("is_plume_card", false)

	_plume_mat = ShaderMaterial.new()
	_plume_mat.shader = GRASS_SHADER
	_plume_mat.set_shader_parameter("fade_in_start", 0.0)
	_plume_mat.set_shader_parameter("fade_in_end", 0.0)
	_plume_mat.set_shader_parameter("fade_start", 38.0)
	_plume_mat.set_shader_parameter("fade_end", PLUME_R - 9.0)
	_plume_mat.set_shader_parameter("stagger_m", 12.0)
	_plume_mat.set_shader_parameter("is_plume_card", true)
	if KratorGroundLayers.plume_tex != null:
		_plume_mat.set_shader_parameter("plume_tex", KratorGroundLayers.plume_tex)

	# THE FILL: the mid ring's cells drawn over the near ring's ground where its cells are not built yet (a fast flight: a mid
	# cell is four near cells' ground at a sixth of their cost), faded as the near ring is (the mid ring's own material fades
	# its blades in only past 34 m)
	_fill_mat = _near_mat.duplicate() as ShaderMaterial
	_fill_mat.set_shader_parameter("stagger_m", 14.0)
	# whoever is in the group k_trampler bends the near blades (the field is in the stream's frame, as the blades are)
	KratorFlora.attach_trample(self, [_near_mat, _mid_mat, _plume_mat, _fill_mat], 24.0, func() -> Vector3: return _stream_o if _stream_o != Vector3.INF else Vector3.ZERO)
	_out_mat = {"near": _near_mat, "mid": _mid_mat, "far": _far_mat, "plume": _plume_mat, "fill": _fill_mat}
	_out_mesh = {"near": _build_clump_mesh(12, 0.48, 0.036, 0.24), "mid": _build_clump_mesh(6, 0.56, 0.052, 0.34),
		"far": _build_clump_mesh(3, 0.64, 0.072, 0.44), "plume": _build_plume_mesh(0.64, 0.76)}
	_out_mesh["fill"] = _out_mesh["mid"]
	for kind: String in UNDER_KINDS:
		var um := ShaderMaterial.new()
		um.shader = UNDER_SHADER
		um.set_shader_parameter("fade_start", UNDER_R - 6.0)
		um.set_shader_parameter("fade_end", UNDER_R - 3.2)
		um.set_shader_parameter("rough", 0.58 if kind == "stone" else 0.88)
		_out_mat[kind] = um
		_out_mesh[kind] = _build_under_mesh(kind)
	for o: String in _out_node.keys():
		_mmis[o] = {}


func _exit_tree() -> void:
	_wait_all()


func _wait_all() -> void:
	for id: int in _cell_tasks.keys():
		preload("res://krator/kworkers.gd").join(id)
	_cell_tasks.clear()
	_inflight.clear()
	if _asm_task >= 0:
		preload("res://krator/kworkers.gd").join(_asm_task)
		_asm_task = -1
	_mutex.lock()
	_done.clear()
	_asm_res = {}
	_mutex.unlock()


func bind(smp: RefCounted, c: Camera3D) -> void:
	_wait_all()
	sampler = smp
	cam = c
	invalidate_cells()
	if cam != null and sampler != null:
		rebuild_now(_eye())


## every kept cell dropped (the sampler's ground or keep-outs changed): the rings build again round the eye
func invalidate_cells() -> void:
	_gen += 1
	_cells.clear()
	_pending.clear()
	_inflight.clear()
	_plan_eye = Vector3(1e12, 0.0, 1e12)
	_asm_dirty = true
	_ctx_sig = ""


## the camera in the frame the sward is sampled in
func _eye() -> Vector3:
	var par := get_parent() as Node3D
	if parent_frame and par != null and par.is_inside_tree():
		return par.to_local(cam.global_position)
	return cam.global_position


## true while a cell, the assembly or an upload is in flight
func is_busy() -> bool:
	return not _cell_tasks.is_empty() or _asm_task >= 0 or not _staged_res.is_empty() or not _pending.is_empty()


## the MultiMeshInstances an output draws with (one per 1 km block the rings reach), for tests
func out_mmis(out_name: String) -> Array:
	var a: Array = []
	for b: Variant in (_mmis.get(out_name, {}) as Dictionary).keys():
		var m: MultiMeshInstance3D = _mmis[out_name][b]
		if m.visible and m.multimesh.instance_count > 0:
			a.append(m)
	return a


func clear_all() -> void:
	_staged_res.clear()
	_staged_keys = {}
	for o: String in _mmis.keys():
		for b: Variant in (_mmis[o] as Dictionary).keys():
			var mmi: MultiMeshInstance3D = _mmis[o][b]
			mmi.multimesh.instance_count = 0
			mmi.visible = false
	_mmi_sig.clear()
	_counts_by.clear()
	_shown = {}
	_shown_eye = Vector3.INF
	_cleared = true
	_clear_gen += 1
	_asm_dirty = true
	last_counts = {"near": 0, "mid": 0, "far": 0, "plume": 0, "under": 0, "fill": 0}


## the rings round cam_pos built and drawn before this returns (a test, a jump): the missing cells on the worker pool at
## once (or here, with one worker), then every output uploaded
func rebuild_now(cam_pos: Vector3) -> void:
	# the cells in flight finished and kept; an assembly in flight dropped (this one replaces it)
	for id: int in _cell_tasks.keys():
		preload("res://krator/kworkers.gd").join(id)
	_cell_tasks.clear()
	if _asm_task >= 0:
		preload("res://krator/kworkers.gd").join(_asm_task)
		_asm_task = -1
	_mutex.lock()
	_asm_res = {}
	_mutex.unlock()
	_drain_done()
	_inflight.clear()
	_staged_res.clear()
	if not enabled or not visible or sampler == null:
		clear_all()
		return
	var gh: float = float(sampler.call("terrain_h", cam_pos.x, cam_pos.z))
	if cam_pos.y - gh > 145.0 or cam_pos.y - gh < -4.0:
		clear_all()
		return
	_check_ctx()
	_vel = Vector3.ZERO
	_prev_eye = cam_pos
	_plan(cam_pos)
	var todo: Array = _pending.map(func(p: Array) -> Vector3i: return p[1])
	_pending.clear()
	if not todo.is_empty():
		var smp_ref := sampler
		var ctx := _ctx
		var g := _gen
		if workers_max > 1 and todo.size() > 1:
			var gid := WorkerThreadPool.add_group_task(func(i: int) -> void: _cell_job(todo[i], g, smp_ref, ctx), todo.size(), workers_max, true)
			preload("res://krator/kworkers.gd").join_group(gid)
		else:
			for k: Vector3i in todo:
				_cell_job(k, g, smp_ref, ctx)
		_drain_done()
	var snap := _snapshot(cam_pos)
	var res := _assemble(snap)
	_staged_res.clear()
	_stage(res)
	while not _staged_res.is_empty():
		_upload_some(1 << 30)
	_plan_eye = cam_pos
	_asm_eye = cam_pos
	_asm_dirty = false
	_cleared = false
	_set_task_id()


func _process(dt: float) -> void:
	if sampler == null or cam == null:
		return
	var t_us := Time.get_ticks_usec()
	_step(dt)
	var us := Time.get_ticks_usec() - t_us
	_st_proc_us += us
	_st_proc_n += 1
	_st_proc_max = maxi(_st_proc_max, us)


func _step(dt: float) -> void:
	_frame += 1
	if not enabled or not visible:
		if not _cleared:
			clear_all()
		_idle_plan()
		_set_task_id()
		return
	_reap_tasks()
	_drain_done()
	if not _staged_res.is_empty():
		_upload_some(UPLOAD_BYTES)
	_take_assembly()
	var p := _eye()
	# the eye's velocity, smoothed (a jump of more than 60 m in a frame is a teleport: no velocity)
	if _prev_eye != Vector3.INF and dt > 0.0:
		var d := p - _prev_eye
		d.y = 0.0
		if d.length() > 60.0:
			_vel = Vector3.ZERO
		else:
			_vel = _vel.lerp(d / dt, clampf(dt * 6.0, 0.05, 1.0))
	_prev_eye = p
	if _frame % 30 == 0:
		_check_ctx()
	# the eye's height over the ground: a sampler that offers it reads its lattice only where it is filled (a fill on this
	# thread, 1,089 height field calls, was the flight's longest sward frame)
	var gh: float = float(sampler.call(&"terrain_h_quick" if _quick_h else &"terrain_h", p.x, p.z))
	if p.y - gh > 145.0 or p.y - gh < -4.0:
		if not _cleared:
			clear_all()
		_idle_plan()
		_set_task_id()
		return
	if _ctx.is_empty():
		_check_ctx()
	# the plan again every PLAN_STEP, or a tenth of a second's flight when that is farther (at 160 m/s a frame's move)
	var plan_d := maxf(PLAN_STEP, Vector2(_vel.x, _vel.z).length() * 0.1)
	var moved_plan := Vector2(p.x - _plan_eye.x, p.z - _plan_eye.z).length_squared() >= plan_d * plan_d
	var spd := Vector2(_vel.x, _vel.z).length()
	if _paused and spd < resume_speed:
		_paused = false
	elif not _paused and spd > pause_speed:
		_paused = true
		_idle_plan()
	if moved_plan and not _paused:
		_plan(p)
		_plan_eye = p
	if not _paused:
		_dispatch()
	if _frame % 30 == 0:
		_evict(p)
	# the drawn cells chosen again: when the eye has moved, or a cell it wanted has landed, and nothing is uploading
	var moved_asm := Vector2(p.x - _asm_eye.x, p.z - _asm_eye.z).length_squared() >= ASM_STEP * ASM_STEP
	if _asm_task < 0 and _staged_res.is_empty() and (_asm_dirty or moved_asm or _cleared):
		_start_assembly(p)
	_set_task_id()


## nothing drawn (off, or the eye too high or under the ground): the planned cells dropped, planned again on return
func _idle_plan() -> void:
	_pending.clear()
	_plan_eye = Vector3(1e12, 0.0, 1e12)


func _set_task_id() -> void:
	if _asm_task >= 0:
		_task_id = _asm_task
	elif not _cell_tasks.is_empty():
		_task_id = int(_cell_tasks.keys()[0])
	elif not _pending.is_empty():
		_task_id = 0
	else:
		_task_id = -1


## the sampler's per-scene switches (biome, station, density, tint, the plumes): read once; a change drops every cell
func _check_ctx() -> void:
	_quick_h = sampler.has_method("terrain_h_quick")
	var c := _make_ctx(sampler)
	c["fast"] = bool(c["fast"]) and fast_cells
	c["near_elsewhere"] = near_elsewhere
	c["near_by"] = near_by if near_elsewhere else null
	var sig := str(c)
	if sig != _ctx_sig:
		if _ctx_sig != "":
			_gen += 1
			_plan_eye = Vector3(1e12, 0.0, 1e12)
			_cells.clear()
			_pending.clear()
			_inflight.clear()
			_asm_dirty = true
		_ctx_sig = sig
		_ctx = c
	elif _ctx.is_empty():      # (a switch thrown and thrown back between two steps: every cell is as it was)
		_ctx = c


## does near_by grow every blade of a cell of the near ring or the plumes? (asked once a cell)
func _theirs(k: Vector3i) -> bool:
	if not near_elsewhere or near_by == null or (k.x != 0 and k.x != 3):
		return false
	var v: Variant = _whose.get(k)
	if v == null:
		if _whose.size() > 20000:
			_whose = {}
		var C: float = L_CELL[k.x]
		v = bool(near_by.call(&"ours", Rect2(float(k.y) * C, float(k.z) * C, C, C).grow(1.0)))
		_whose[k] = v
	return v


## the cells wanted: those of each ring whose reach (its outer radius and a lattice step) meets the eye's path over the
## look-ahead, and whose inner hole does not swallow them; the missing ones listed nearest first to the eye a little ahead
func _plan(p: Vector3) -> void:
	var a := Vector2(p.x, p.z)
	var v2 := Vector2(_vel.x, _vel.z)
	var look := v2 * lookahead_s
	if look.length() > LOOK_MAX:
		look = look.normalized() * LOOK_MAX
	var b := a + look
	var aim := a + v2 * AIM_S
	var ab := b - a
	var ab2 := ab.length_squared()
	var grass_on := float(_ctx.get("base_dens", 0.0)) > 0.01
	var plume_on := bool(_ctx.get("plume_on", false))
	var pend: Array = []
	for li in 5:
		if li < 3 and not grass_on:
			continue
		if li == 3 and not plume_on:
			continue
		if near_elsewhere and near_by == null and (li == 0 or li == 3):
			continue
		var C: float = L_CELL[li]
		var hd := C * 0.7072
		var reach: float = L_R1[li] + L_STEP[li]
		var inner: float = L_R0[li] - L_STEP[li]
		var cx0 := floori((minf(a.x, b.x) - reach) / C)
		var cx1 := floori((maxf(a.x, b.x) + reach) / C)
		var cz0 := floori((minf(a.y, b.y) - reach) / C)
		var cz1 := floori((maxf(a.y, b.y) + reach) / C)
		for cz in range(cz0, cz1 + 1):
			for cx in range(cx0, cx1 + 1):
				var cc := Vector2((float(cx) + 0.5) * C, (float(cz) + 0.5) * C)
				var t := 0.0 if ab2 < 1e-6 else clampf((cc - a).dot(ab) / ab2, 0.0, 1.0)
				var ds := cc.distance_to(a + ab * t)
				if ds - hd > reach:
					continue
				# the inner hole (far): a cell inside it at both ends of the path is not wanted (the mid ring's are: the fill)
				if li != 1 and inner > 0.0 and cc.distance_to(a) + hd < inner and cc.distance_to(b) + hd < inner:
					continue
				var k := Vector3i(li, cx, cz)
				if _cells.has(k) or _inflight.has(k) or _theirs(k):
					continue
				# the order: distance from the eye a moment ahead (the near cells, the most seen, first)
				pend.append([maxf(0.0, cc.distance_to(aim) - hd), k])
	pend.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	_pending = pend


func _dispatch() -> void:
	if _pending.is_empty():
		return
	var smp_ref := sampler
	var ctx := _ctx
	var g := _gen
	var i := 0
	while _cell_tasks.size() < workers_max and i < _pending.size():
		var k: Vector3i = _pending[i][1]
		i += 1
		if _cells.has(k) or _inflight.has(k):
			continue
		_inflight[k] = true
		var id := WorkerThreadPool.add_task(func() -> void: _cell_job(k, g, smp_ref, ctx), true)
		_cell_tasks[id] = k
	_pending = _pending.slice(i)


func _cell_job(k: Vector3i, g: int, smp: RefCounted, ctx: Dictionary) -> void:
	var t0 := Time.get_ticks_usec()
	var cell := _build_cell(smp, ctx, k.x, k.y, k.z)
	_sub_sort(cell, k.x, k.y, k.z)
	var us := Time.get_ticks_usec() - t0
	_mutex.lock()
	_done.append([k, g, cell, us])
	_mutex.unlock()


## THE CELL IN SUB-SQUARES (2026-12-14). A ring's cell is square and its band round: a cell the band's edge crosses drew
## every blade, and the drawn blades ran half again over the old rings' (the shader shrinks those past its band to nothing,
## but each is still uploaded and its vertices run). Each output's blades are put in order of the cell's SUB x SUB squares
## (row by row, the blades' order within a square kept) and cell["_sub"][output] holds the squares' first blades
## (SUB * SUB + 1 offsets): _snapshot draws a crossed cell's squares in the band only, each a slice of the buffer
const SUB := 4
const SUB_QUARTER := [0x0033, 0x00CC, 0x3300, 0xCC00]  # the squares of each quarter (x low, z low first), SUB 4
var sub_cells := true                                    # false: a crossed cell drawn whole (a test's negative)


static func _sub_sort(cell: Dictionary, li: int, cx: int, cz: int) -> void:
	var C: float = L_CELL[li]
	var x0 := float(cx) * C - floorf(float(cx) * C / BLOCK) * BLOCK
	var z0 := float(cz) * C - floorf(float(cz) * C / BLOCK) * BLOCK
	var kq := float(SUB) / C
	var ns := SUB * SUB
	var subs := {}
	for o: String in cell.keys():
		var buf: PackedFloat32Array = cell[o]
		var n := buf.size() / 16
		var off := PackedInt32Array()
		off.resize(ns + 1)
		if n == 0:
			subs[o] = off
			continue
		var ids := PackedByteArray()
		ids.resize(n)
		var cnt := PackedInt32Array()
		cnt.resize(ns)
		var in_order := true
		var prev := 0
		for q in n:
			var si := clampi(floori((buf[q * 16 + 3] - x0) * kq), 0, SUB - 1)
			var sj := clampi(floori((buf[q * 16 + 11] - z0) * kq), 0, SUB - 1)
			var s := sj * SUB + si
			ids[q] = s
			cnt[s] += 1
			if s < prev:
				in_order = false
			prev = s
		for s in ns:
			off[s + 1] = off[s] + cnt[s]
		subs[o] = off
		if in_order:
			continue
		# the runs of one square (a row's blades in one square follow each other), gathered square by square
		var runs: Array = []
		runs.resize(ns)
		for s in ns:
			runs[s] = PackedInt32Array()
		var a := 0
		while a < n:
			var s := ids[a]
			var b := a + 1
			while b < n and ids[b] == s:
				b += 1
			var r: PackedInt32Array = runs[s]
			r.append(a)
			r.append(b)
			runs[s] = r
			a = b
		var nb := PackedFloat32Array()
		for s in ns:
			var r: PackedInt32Array = runs[s]
			for q in range(0, r.size(), 2):
				nb.append_array(buf.slice(r[q] * 16, r[q + 1] * 16))
		cell[o] = nb
	cell["_sub"] = subs


## the squares of a cell (corner x0, z0, square side sq) that meet the band [inner, reach] round a (a square counts by its
## centre, its half diagonal and pad), as runs [first, last + 1) of square indices; the squares whose bit is set in skip are
## left out. Empty: none
static func _sub_runs(a: Vector2, x0: float, z0: float, sq: float, pad: float, reach: float, inner: float, skip := 0) -> PackedInt32Array:
	var hs := sq * 0.7072 + pad
	var runs := PackedInt32Array()
	var open := -1
	for s in SUB * SUB:
		var dx := x0 + (float(s % SUB) + 0.5) * sq - a.x
		var dz := z0 + (float(s / SUB) + 0.5) * sq - a.y
		var ds := sqrt(dx * dx + dz * dz)
		var inc := ((skip >> s) & 1) == 0 and ds - hs <= reach and not (inner > 0.0 and ds + hs < inner)
		if inc and open < 0:
			open = s
		elif not inc and open >= 0:
			runs.append(open)
			runs.append(s)
			open = -1
	if open >= 0:
		runs.append(open)
		runs.append(SUB * SUB)
	return runs


func _reap_tasks() -> void:
	for id: int in _cell_tasks.keys():
		if WorkerThreadPool.is_task_completed(id):
			WorkerThreadPool.wait_for_task_completion(id)
			_cell_tasks.erase(id)


## the cells the workers finished, kept (a cell of an older gen is thrown away); a cell inside the drawn rings re-assembles
func _drain_done() -> void:
	_mutex.lock()
	var got := _done
	_done = []
	_mutex.unlock()
	for d: Array in got:
		var k: Vector3i = d[0]
		_inflight.erase(k)
		_st_cells += 1
		_st_cell_us += int(d[3])
		_st_new.append({"ms": float(d[3]) / 1000.0, "ring": L_NAME[k.x]})
		if int(d[1]) != _gen:
			continue
		_cells[k] = d[2]
		_asm_dirty = true


func _evict(p: Vector3) -> void:
	var look := minf(Vector2(_vel.x, _vel.z).length() * lookahead_s, LOOK_MAX)
	var drop: Array = []
	for k: Vector3i in _cells.keys():
		var C: float = L_CELL[k.x]
		var cc := Vector2((float(k.y) + 0.5) * C, (float(k.z) + 0.5) * C)
		if cc.distance_to(Vector2(p.x, p.z)) > float(L_R1[k.x]) + C + look + EVICT_PAD:
			drop.append(k)
	for k: Vector3i in drop:
		_cells.erase(k)


## the cells to draw round the eye now (built ones only: a missing cell is drawn when it lands), grouped by output and block
func _snapshot(p: Vector3) -> Dictionary:
	var a := Vector2(p.x, p.z)
	var groups := {}                 # Vector3i(output, bx, bz) -> [out, Vector2i, Array of [buffer, from, to], Array of keys]
	var keys := {}
	for li in 5:
		if near_elsewhere and near_by == null and (li == 0 or li == 3):
			continue
		var C: float = L_CELL[li]
		var hd := C * 0.7072
		var reach: float = L_VIS1[li]
		var inner: float = L_VIS0[li]
		var cx0 := floori((a.x - reach) / C)
		var cx1 := floori((a.x + reach) / C)
		var cz0 := floori((a.y - reach) / C)
		var cz1 := floori((a.y + reach) / C)
		var outs: Array = L_OUTS[li]
		for cz in range(cz0, cz1 + 1):
			for cx in range(cx0, cx1 + 1):
				var k := Vector3i(li, cx, cz)
				var cell: Variant = _cells.get(k)
				if cell == null:
					continue
				var dc := Vector2((float(cx) + 0.5) * C, (float(cz) + 0.5) * C).distance_to(a)
				if dc - hd > reach or (inner > 0.0 and dc + hd < inner):
					continue
				# a cell the band's edge crosses: its squares in the band only
				var runs := PackedInt32Array()
				var whole := dc + hd <= reach and (inner <= 0.0 or dc - hd >= inner)
				if not whole and sub_cells and (cell as Dictionary).has("_sub"):
					runs = _sub_runs(a, float(cx) * C, float(cz) * C, C / float(SUB), float(L_STEP[li]), reach, inner)
					if runs.is_empty():
						continue
				else:
					whole = true
				keys[k] = true
				var blk := Vector2i(floori(float(cx) * C / BLOCK), floori(float(cz) * C / BLOCK))
				for o: String in outs:
					_group_add(groups, o, blk, cell, o, k, runs if not whole else PackedInt32Array())
	if near_elsewhere and near_by == null:
		return {"eye": p, "groups": groups, "keys": keys}
	# the fill: a built mid cell's squares over the near ring's reach whose near cell is not built (keyed Vector3i(-1, ...))
	var Cm: float = L_CELL[1]
	var hdm := Cm * 0.7072
	var rn: float = L_R1[0] + L_STEP[0]
	for cz in range(floori((a.y - rn) / Cm), floori((a.y + rn) / Cm) + 1):
		for cx in range(floori((a.x - rn) / Cm), floori((a.x + rn) / Cm) + 1):
			var cell: Variant = _cells.get(Vector3i(1, cx, cz))
			if cell == null:
				continue
			if Vector2((float(cx) + 0.5) * Cm, (float(cz) + 0.5) * Cm).distance_to(a) - hdm > rn:
				continue
			# the squares over each built near cell (a quarter of the mid cell's squares) left out
			var skip := 0
			for q in 4:
				var nk := Vector3i(0, 2 * cx + (q & 1), 2 * cz + (q >> 1))
				if _cells.has(nk) or _theirs(nk):
					skip |= int(SUB_QUARTER[q])
			if skip == 0xFFFF:
				continue
			var runs := PackedInt32Array()
			if sub_cells and (cell as Dictionary).has("_sub"):
				runs = _sub_runs(a, float(cx) * Cm, float(cz) * Cm, Cm / float(SUB), MID_STEP, rn, 0.0, skip)
				if runs.is_empty():
					continue
			var fk := Vector3i(-1, cx, cz)
			keys[fk] = true
			var blk := Vector2i(floori(float(cx) * Cm / BLOCK), floori(float(cz) * Cm / BLOCK))
			_group_add(groups, "fill", blk, cell, "mid", fk, runs)
	return {"eye": p, "groups": groups, "keys": keys}


## a cell's output into its output and block's group: the whole buffer (no runs), or its squares' runs as slices
static func _group_add(groups: Dictionary, o: String, blk: Vector2i, cell: Dictionary, src: String, k: Vector3i, runs: PackedInt32Array) -> void:
	var buf: PackedFloat32Array = cell[src]
	if buf.is_empty():
		return
	var gk := Vector3i(OUT_IDX[o], blk.x, blk.y)
	if not groups.has(gk):
		groups[gk] = [o, blk, [], []]
	var parts: Array = groups[gk][2]
	var ks: Array = groups[gk][3]
	ks.append(k)
	if runs.is_empty():
		parts.append([buf, 0, -1])
		return
	var off: PackedInt32Array = (cell["_sub"] as Dictionary)[src]
	for q in range(0, runs.size(), 2):
		var f := off[runs[q]]
		var t := off[runs[q + 1]]
		if t > f:
			parts.append([buf, f, t])
			ks.append(Vector2i(f, t))


## the snapshot's buffers concatenated per output and block (a worker, or here)
static func _assemble(snap: Dictionary) -> Dictionary:
	var out := {}
	for gk: Vector3i in (snap["groups"] as Dictionary).keys():
		var g: Array = snap["groups"][gk]
		var buf := PackedFloat32Array()
		for e: Array in (g[2] as Array):
			var b: PackedFloat32Array = e[0]
			if int(e[2]) < 0:
				buf.append_array(b)
			else:
				buf.append_array(b.slice(int(e[1]) * 16, int(e[2]) * 16))
		out[gk] = [g[0], g[1], buf, buf.size() / 16, hash(g[3])]
	return {"eye": snap["eye"], "out": out, "keys": snap["keys"]}


func _start_assembly(p: Vector3) -> void:
	_asm_dirty = false
	_cleared = false
	_asm_clear_gen = _clear_gen
	_asm_eye = p
	var snap := _snapshot(p)
	_asm_task = WorkerThreadPool.add_task(func() -> void:
		var t0 := Time.get_ticks_usec()
		var r := _assemble(snap)
		r["us"] = Time.get_ticks_usec() - t0
		_mutex.lock()
		_asm_res = r
		_mutex.unlock()
	, true)


func _take_assembly() -> void:
	if _asm_task < 0 or not WorkerThreadPool.is_task_completed(_asm_task):
		return
	WorkerThreadPool.wait_for_task_completion(_asm_task)
	_asm_task = -1
	_mutex.lock()
	var r := _asm_res
	_asm_res = {}
	_mutex.unlock()
	if r.is_empty() or _asm_clear_gen != _clear_gen:
		return
	_st_asm += 1
	_st_asm_us += int(r.get("us", 0))
	_stage(r)
	_upload_some(UPLOAD_BYTES)


## an assembly's outputs queued for upload (an unchanged output and block skipped); the blocks it left emptied at once
func _stage(r: Dictionary) -> void:
	var outs: Dictionary = r["out"]
	# the stream origin: the instances' frame is the parent's (or the world's), so the wind and the horizon read it unshifted
	_set_stream_origin()
	if not parent_frame:
		global_position = Vector3.ZERO
	else:
		position = Vector3.ZERO
	for gk: Vector3i in _mmi_sig.keys():
		if not outs.has(gk):
			var mmi: MultiMeshInstance3D = (_mmis[OUT_NAMES[gk.x]] as Dictionary).get(Vector2i(gk.y, gk.z))
			if mmi != null:
				mmi.multimesh.instance_count = 0
				mmi.visible = false
			_mmi_sig.erase(gk)
			_counts_by.erase(gk)
	# near first: the order L_OUTS gives
	for o: String in ["near", "fill", "under", "stone", "twig", "litter", "flower", "plume", "mid", "far"]:
		for gk: Vector3i in outs.keys():
			var e: Array = outs[gk]
			if str(e[0]) != o:
				continue
			if _mmi_sig.get(gk, null) == e[4]:
				continue
			_staged_res[gk] = e
	_staged_keys = r["keys"]
	_staged_eye = r["eye"]
	if _staged_res.is_empty():
		_shown = _staged_keys
		_shown_eye = _staged_eye
		_recount()


## the blades take the far ranges' shade, as the ground under them does (the open worlds: a sward in a mountain's shadow stood sunlit on dark ground)
func shade_by_ranges() -> void:
	for m: ShaderMaterial in [_near_mat, _mid_mat, _far_mat, _plume_mat, _fill_mat]:
		if m != null and m.shader == GRASS_SHADER:
			m.set_shader_parameter("range_shade", 1.0)


func _set_stream_origin() -> void:
	var so := Vector3.ZERO
	var par := get_parent() as Node3D
	if parent_frame and par != null and par.is_inside_tree():
		so = -par.global_position
	if so != _stream_o:
		_stream_o = so
		for m: ShaderMaterial in [_near_mat, _mid_mat, _far_mat, _plume_mat, _fill_mat]:
			m.set_shader_parameter("stream_origin", so)


func _upload_some(budget: int) -> void:
	var used := 0
	while not _staged_res.is_empty() and (used == 0 or used < budget):
		var gk: Vector3i = _staged_res.keys()[0]
		var e: Array = _staged_res[gk]
		_staged_res.erase(gk)
		var o: String = e[0]
		var blk: Vector2i = e[1]
		var mmi: MultiMeshInstance3D = (_mmis[o] as Dictionary).get(blk)
		if mmi == null:
			mmi = _make_mmi("%s_%d_%d" % [_out_node[o], blk.x, blk.y], _out_mesh[o], _out_mat[o])
			mmi.position = Vector3(float(blk.x) * BLOCK, 0.0, float(blk.y) * BLOCK)
			add_child(mmi)
			_mmis[o][blk] = mmi
		_upload_mmi(mmi, e[2], int(e[3]))
		_mmi_sig[gk] = e[4]
		_counts_by[gk] = int(e[3])
		used += (e[2] as PackedFloat32Array).size() * 4
	if _staged_res.is_empty():
		_shown = _staged_keys
		_shown_eye = _staged_eye
		_recount()


func _recount() -> void:
	var c := {"near": 0, "mid": 0, "far": 0, "plume": 0, "under": 0, "fill": 0}
	for gk: Vector3i in _counts_by.keys():
		var o: String = OUT_NAMES[gk.x]
		var slot := "under" if o in UNDER_KINDS else o
		c[slot] = int(c[slot]) + int(_counts_by[gk])
	last_counts = c


## the pace (tests/xanadu_sward_pace_test.gd): Vector3(near, mid, near alone) radius round the eye the drawn rings cover.
## A ring's cover is its radius, or the distance to the nearest cell it wants round the eye that is not drawn; the near
## ring's ground counts as covered where its mid cell is drawn as the fill (x), or only by its own cells (z)
func pace_cover(eye: Vector3) -> Vector3:
	var a := Vector2(eye.x, eye.z)
	var r := Vector3(NEAR_R, MID_R1, NEAR_R)
	for q in 3:
		var li := 1 if q == 1 else 0
		var C: float = L_CELL[li]
		var hd := C * 0.7072
		var R: float = L_R1[li]
		var inner: float = L_R0[li]
		var best := R
		for cz in range(floori((a.y - R) / C), floori((a.y + R) / C) + 1):
			for cx in range(floori((a.x - R) / C), floori((a.x + R) / C) + 1):
				var dc := Vector2((float(cx) + 0.5) * C, (float(cz) + 0.5) * C).distance_to(a)
				var dn := maxf(0.0, dc - hd)
				if dn >= best or (inner > 0.0 and dc + hd < inner):
					continue
				if not _shown.has(Vector3i(li, cx, cz)) and (q != 0 or not _shown.has(Vector3i(-1, floori(float(cx) / 2.0), floori(float(cz) / 2.0)))):
					best = dn
		r[q] = best
	return r


func pace_stats() -> Dictionary:
	var s := {"workers": workers_max, "lookahead_s": lookahead_s, "cells_built": _st_cells,
		"cell_ms_avg": snappedf(_st_cell_us / 1000.0 / maxf(1.0, float(_st_cells)), 0.01), "cells_kept": _cells.size(),
		"assemblies": _st_asm, "asm_ms_avg": snappedf(_st_asm_us / 1000.0 / maxf(1.0, float(_st_asm)), 0.01),
		"process_us_avg": int(_st_proc_us / maxi(1, _st_proc_n)), "process_us_max": _st_proc_max, "new_batches": _st_new}
	_st_new = []
	return s


## the pace's counters from zero (a test's measured stretch)
func pace_reset() -> void:
	_st_cells = 0
	_st_cell_us = 0
	_st_asm = 0
	_st_asm_us = 0
	_st_new = []
	_st_proc_us = 0
	_st_proc_n = 0
	_st_proc_max = 0


static func _upload_mmi(mmi: MultiMeshInstance3D, buf: PackedFloat32Array, count: int) -> void:
	if mmi == null or mmi.multimesh == null:
		return
	mmi.multimesh.instance_count = count
	if count > 0:
		mmi.multimesh.buffer = buf
		mmi.visible = true
	else:
		mmi.visible = false


static func _eco_mode_for(bid: String, moist: float, sid := "") -> float:
	if bid == "rift":
		if sid in ["highland", "plateau"]:
			return 3.0 # cool dew-silvered cloud-forest & horst-plateau moss/heath turf (never dry steppe wheat!)
		if sid in ["jungle", "floor"]:
			return 1.0 if moist > 0.22 else 0.0 # lush emerald-teal hyperjungle moss & sedge sward
		return 1.0 if moist > 0.30 else 2.0 # abyssal gold-violet savanna thatch (`savannah`)
	if bid == "riftrim" and _env_on("KRATOR_RR_PASS"):
		if sid in ["escarpment", "gorge"]:
			return 1.0 if moist > 0.25 else 0.0 # copper-moss & cloud-belt bog sward (West Veiled Rim)
		return 3.0 # subalpine glass-rim & high black-barrens fellfield turf (North & South Rim)
	if bid == "labyrinth" and _env_on("KRATOR_LB_PASS"):
		if sid == "pits":
			return 3.0 # subalpine cold-steppe turf around the 2,858 m Pit Tarn
		if sid == "mesas":
			return 2.0 # dry golden feather-grass & wormwood steppe (BSk)
		return 1.0 if moist > 0.28 else 2.0 # riparian sedge along Graben Lake / Gowd Warra -> golden mammoth-steppe
	if bid == "twins" and _env_on("KRATOR_TW_PASS"):
		return 3.0 # geothermal bobby-sock sedge & alpine fumarole turf
	if bid == "catch" and _env_on("KRATOR_CT_PASS"):
		return 1.0 if moist > 0.36 else 2.0 # spring-margin sedge -> dry alkali-steppe bunchgrass
	if bid in ["loom-chasms", "siphon-pits", "slabfields"] and _env_on("KRATOR_TB_PASS"):
		if sid in ["cradle", "spindle-fan", "terraces", "polynya", "siphon-breach", "relay-corridor"]:
			return 1.0 if moist > 0.30 else 2.0 # Yuni irrigated terrace sedge & golden piedmont loess verge
		return 3.0 # cold flood-basalt bench & subpolar rim fellfield turf
	if bid in ["savage-hyperjungle", "northern-hyperjungle", "nwbay", "k-guilin", "swbay", "ringisles"]:
		if sid in ["blind-grass-lanes", "parasol-savanna"]:
			return 2.0 # tall golden-green savanna & termite-lane sward
		return 1.0 if moist > 0.28 else 0.0 # lush emerald tropical forest floor & karst bank sward
	if bid == "throne":
		return 3.0 if sid == "elfin-cloud" else (1.0 if moist > 0.25 else 0.0)
	if bid == "geyser":
		if sid in ["puna", "basin"]:
			return 3.0 # altiplano ichu & Yellowstone hydrothermal turf
		return 1.0 if moist > 0.25 else 0.0
	if bid == "korona":
		if sid in ["silkhead", "summit", "hoar"]:
			return 3.0 # high tepui lip turf & bog fellfield
		return 1.0 if moist > 0.20 else 0.0 # acid black-peat moor & abyssal rainforest sedge
	if bid == "clivobredos":
		if sid in ["bells", "tin-flume"]:
			return 1.0 if moist > 0.22 else 0.0 # humid hyperjungle floor & stream-bench sward
		if sid == "stair":
			return 1.0 # bryophyte cloud-belt bench sedge
		return 3.0 # golden-olive +3,000 m paramo tussock & breath-meadow sward
	if moist > 0.35:
		return 1.0 # moist sedge
	if bid in ["xanadu", "oidong"]:
		return 0.0 # valley lush
	if bid == "ebadlands" and sid == "tundra":
		return 3.0 # alpine fellfield & glacial-margin tundra turf
	if bid in ["bowl-sedesert", "catch", "ebadlands", "eastabyss", "godstep"]:
		return 2.0 # golden steppe / savanna
	return 3.0 # alpine / montane turf (highrift, riftrim, seouterwall, stalker-gate, godthrone, godshearth)


static func _eval_grass_suitability(smp: RefCounted, wx: float, wz: float) -> Vector4:
	# Returns Vector4(prob, scale_y, eco_mode, skip_flag > 0.5)
	var base_dens: float = float(smp.get("grass_density"))
	if base_dens <= 0.01:
		return Vector4(0.0, 0.0, 0.0, 1.0)
	var bid0: String = str(smp.get("biome_id"))
	var sid0: String = str(smp.get("station_id"))
	var is_oasis_station := (bid0 == "bowl-sedesert" and sid0 in ["mantis", "oasis"]) or (bid0 == "catch" and sid0 in ["kolli", "arfwai"])
	if is_oasis_station:
		if bid0 == "catch" and sid0 == "kolli":
			if Vector2(wx - 310.0, wz - 2020.0).length() < 7.5:
				return Vector4(0.0, 0.0, 0.0, 1.0)
			if Vector2(wx - 274.0, wz - 2012.0).length() < 12.0 or Vector2(wx - 346.0, wz - 2030.0).length() < 12.0:
				return Vector4(0.0, 0.0, 0.0, 1.0)
			if Vector2(wx - 322.0, wz - 2006.0).length() < 5.5:
				return Vector4(0.0, 0.0, 0.0, 1.0)
		elif bid0 == "catch" and sid0 == "arfwai":
			if Vector2(wx - (-640.0), wz - (-1400.0)).length() < 8.5 or Vector2(wx - (-612.0), wz - (-1380.0)).length() < 8.5:
				return Vector4(0.0, 0.0, 0.0, 1.0)
		elif bid0 == "bowl-sedesert" and sid0 == "mantis":
			if Vector2(wx - (-1138.5), wz - 758.5).length() < 5.5:
				return Vector4(0.0, 0.0, 0.0, 1.0)
	elif LandformsScript._near_ctb_landmark(bid0, sid0, wx, wz):
		return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "opalvalley" and sid0 == "glacier":
		if wx > -348.0 and absf(wz) < 336.0:
			return Vector4(0.0, 0.0, 0.0, 1.0)
		var gcol_gl: Color = smp.call("ground_color_linear", wx, wz)
		if gcol_gl.b > 0.36 and gcol_gl.b >= gcol_gl.r * 1.01:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "ebadlands" and sid0 == "tundra":
		if Vector2((wx - 944.0) / 56.0, (wz - 146.0) / 60.0).length() < 1.0:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	var gh: float = float(smp.call("terrain_h", wx, wz))
	var wh: float = float(smp.call("water_h", wx, wz))
	if wh > gh - 0.05 or (bid0 == "rift" and sid0 in ["savannah", "jungle", "floor"] and gh < 0.18):
		return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "riftrim" and _env_on("KRATOR_RR_PASS"):
		if sid0 in ["barrens", "pass"]:
			return Vector4(0.0, 0.0, 0.0, 1.0)
		if sid0 == "hearths" and Vector2(wx, wz).length() < 68.0:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if _env_on("KRATOR_MVG_PASS"):
		if bid0 in ["godthrone", "copperglacier"]:
			return Vector4(0.0, 0.0, 0.0, 1.0)
		if bid0 == "firebliss" and sid0 == "mons" and Vector2(wx - 450.0, wz - 1205.0).length() < 78.0:
			return Vector4(0.0, 0.0, 0.0, 1.0)
		if bid0 == "firebliss" and sid0 == "glen" and Vector2(wx + 1200.0, wz - 925.0).length() < 56.0:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "galvanic" and _env_on("KRATOR_GV_PASS"):
		return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "labyrinth" and _env_on("KRATOR_LB_PASS"):
		if sid0 == "gate" and Vector2(wx, wz).length() < 245.0:
			return Vector4(0.0, 0.0, 0.0, 1.0)
		if sid0 == "mesas" and Vector2(wx + 685.0, wz - 250.0).length() < 64.0:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "catch" and _env_on("KRATOR_CT_PASS"):
		if sid0 in ["salt-al-ban", "sand-sea", "white-dragon", "gills-candles"]:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "twins" and _env_on("KRATOR_TW_PASS"):
		if sid0 in ["route-a-tally-hall", "trap-red-cistern", "trap-shroud-vale", "erebus-rime-twin", "route-a-choke-portal"]:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "bowl-sedesert" and _env_on("KRATOR_BC_PASS"):
		if sid0 in ["bowl", "jabal-solta"]:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 in ["loom-chasms", "siphon-pits", "slabfields"] and _env_on("KRATOR_TB_PASS"):
		if (bid0 == "loom-chasms" and sid0 in ["whiteloom", "caelum"]) or (bid0 == "siphon-pits" and sid0 in ["arete", "pitfloor"]):
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if _env_on("KRATOR_RS_PASS"):
		if (bid0 == "throne" and sid0 in ["caldera-rim", "ash-plume", "lava-delta", "rift-vents"]) or (bid0 == "geyser" and sid0 == "ice"):
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "clivobredos" and _env_on("KRATOR_CB_PASS"):
		if sid0 == "husks":
			var z_rim_cb := 92.0 + 12.0 * sin(wx * 0.012)
			if z_rim_cb - wz > 2.0:
				return Vector4(0.0, 0.0, 0.0, 1.0) # raw sturzstrom husk-landslide talus chute is bare rock & huscos drums
		elif sid0 == "mariobredos" and Vector2(wx + 36.0, wz + 34.0).length() < 26.0:
			return Vector4(0.0, 0.0, 0.0, 1.0) # compacted Talovolci flagstone hamlet yard
		elif sid0 == "tin-flume" and absf(wx - (-22.0 + 16.0 * sin(wz * 0.015))) < 18.0:
			return Vector4(0.0, 0.0, 0.0, 1.0) # Gowld Bruk cassiterite placer gravel bar
	if bid0 == "korona" and _env_on("KRATOR_KR_PASS"):
		if sid0 == "hoar":
			var hm: float = float(smp.call("shore_moisture", wx, wz))
			if hm < 0.24:
				return Vector4(0.0, 0.0, 0.0, 1.0) # frost-sorted polygons & rime snow bare except tarn sedge rims
		elif sid0 == "summit":
			var sm_m: float = float(smp.call("shore_moisture", wx, wz))
			var gc_s: Color = smp.call("ground_color_linear", wx, wz)
			if sm_m < 0.14 and (gc_s.g - gc_s.b) < 0.02:
				return Vector4(0.0, 0.0, 0.0, 1.0) # jointed orthoquartzite slabs bare; bog & silt pockets sedge-tufted
		elif sid0 == "silkhead":
			var sk_p := SamplerScript.vnoise2(wx * 0.09, wz * 0.09, 503)
			if sk_p < 0.62:
				return Vector4(0.0, 0.0, 0.0, 1.0) # sparse grike-crevice tussocks only
		elif sid0 == "hollow":
			var gc_h: Color = smp.call("ground_color_linear", wx, wz)
			if gc_h.r > 0.15 and gc_h.b > 0.12:
				return Vector4(0.0, 0.0, 0.0, 1.0) # keep crushed-quartzite Ham-cairn safe causeway clear
		elif sid0 == "gorge" and Vector2(wx - 10.0, wz - (-12.0)).length() > 44.0:
			return Vector4(0.0, 0.0, 0.0, 1.0) # dry rain-shadow red arkose sand outside the single oasis collar
		elif sid0 == "trench" and wx > -24.0:
			return Vector4(0.0, 0.0, 0.0, 1.0) # dry east desert scree & white halite flats
	var sl: float = float(smp.call("slope", wx, wz))
	# the steepest ground the sward takes: a sampler may say (the Eastern Highlands' open world: the ichu climbs the blocks'
	# talus); 0.27 otherwise, as every station had it
	var smax := 0.27
	var sv: Variant = smp.get("grass_slope_max")
	if sv != null:
		smax = float(sv)
	if sl > smax:
		return Vector4(0.0, 0.0, 0.0, 1.0)
	var slope_k := 1.0 - smoothstep(smax * 0.52, smax, sl)
	var moist: float = float(smp.call("shore_moisture", wx, wz))
	var patch := 0.62 * SamplerScript.vnoise2(wx * 0.055, wz * 0.055, 137) + 0.38 * SamplerScript.vnoise2(wx * 0.16, wz * 0.16, 293)

	var prob := base_dens * slope_k
	if base_dens < 0.42:
		# Arid / semi-arid: clump into moisture halos & discrete tussock patches
		var patch_gate := smoothstep(0.56 - moist * 0.36, 0.78 - moist * 0.25, patch)
		prob = clampf((base_dens * 1.35 + moist * 0.68) * patch_gate * slope_k, 0.0, 0.92)
	else:
		prob = clampf((base_dens * (0.68 + 0.52 * patch) + moist * 0.25) * slope_k, 0.0, 0.98)

	var stand: String = str(smp.get("stand_mode"))
	if stand == "climax":
		var cov: float = float(smp.call("canopy_cover", wx, wz))
		# Closed climax canopy shades out dense turf underneath deep crowns, keeping lush glades & banks bright
		prob *= lerpf(1.0, 0.28, smoothstep(0.45, 0.85, cov))

	var bid: String = str(smp.get("biome_id"))
	var eco := _eco_mode_for(bid, moist, sid0)
	var sy := lerpf(0.62, 1.38, clampf(prob * 0.65 + patch * 0.35, 0.0, 1.0))
	if bid == "bowl-sedesert" and sid0 == "mantis":
		prob = clampf(maxf(prob, 0.62 * slope_k) + moist * 0.28, 0.0, 0.96)
		eco = 1.0 if moist > 0.28 else 0.0
		sy *= 1.05
	elif (bid == "catch" and sid0 in ["kolli", "arfwai"]) or (bid == "bowl-sedesert" and sid0 == "oasis"):
		var o_ctr := Vector2(310.0, 2020.0) if (bid == "catch" and sid0 == "kolli") else (Vector2(-640.0, -1400.0) if (bid == "catch" and sid0 == "arfwai") else Vector2(590.0, 86.0))
		var d_oasis := Vector2(wx, wz).distance_to(o_ctr)
		var r_hi := 92.0 if sid0 == "kolli" else 68.0
		var r_lo := 32.0 if sid0 == "kolli" else 22.0
		var oasis_k := 1.0 - smoothstep(r_lo, r_hi, d_oasis)
		var clump := smoothstep(0.24, 0.72, patch)
		if oasis_k > 0.01 or moist > 0.12:
			prob = clampf(maxf(prob, (0.58 * oasis_k * (0.45 + 0.55 * clump) + moist * 0.55) * slope_k), 0.0, 0.92)
			eco = 1.0 if moist > 0.22 else 2.0
			sy *= lerpf(0.88, 1.12, maxf(oasis_k, moist))
	if bid == "rift":
		if sid0 == "savannah":
			sy *= 1.24
		elif sid0 in ["jungle", "floor"]:
			sy *= 0.64
			prob *= 0.68
		elif sid0 in ["highland", "plateau"]:
			sy *= 0.72
	elif bid == "riftrim" and _env_on("KRATOR_RR_PASS"):
		if sid0 in ["barrens", "pass"]:
			sy *= 0.52
			prob *= (0.44 if sid0 == "barrens" else 0.28)
		elif sid0 in ["lakes", "hearths"]:
			sy *= 0.72
		else:
			sy *= 0.80
	elif bid == "oidong" and _env_on("KRATOR_OH_PASS"):
		if sid0 in ["passes", "hearths"]:
			sy *= 0.46
			prob *= 0.34
		else:
			sy *= 0.84
	elif bid == "highrift" and _env_on("KRATOR_OH_PASS"):
		if sid0 in ["wedge", "gjar", "coulee"]:
			sy *= 0.48
			prob *= 0.36
		elif sid0 == "valley":
			sy *= 0.62
			prob *= 0.52
		else:
			sy *= 0.78
	elif bid in ["loom-chasms", "siphon-pits", "slabfields"] and _env_on("KRATOR_TB_PASS"):
		if sid0 in ["cradle", "spindle-fan", "terraces", "polynya", "siphon-breach", "relay-corridor"]:
			sy *= 0.82
		else:
			sy *= 0.54
			prob *= 0.46
	elif bid in ["ebadlands", "seouterwall", "highrift", "riftrim"]:
		sy *= 0.86
	return Vector4(prob, sy, eco, 0.0 if prob > 0.03 else 1.0)


static func _append_instance(buf: PackedFloat32Array, nrm: Vector3, yaw: float, sxz: float, sy: float, lx: float, ly: float, lz: float, col: Color) -> void:
	var up := nrm.normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	if right.length_squared() < 1e-5:
		right = Vector3.RIGHT
	else:
		right = right.normalized()
	fwd = right.cross(up).normalized()
	var bx := right * sxz
	var by := up * sy
	var bz := fwd * sxz
	buf.append_array(PackedFloat32Array([
		bx.x, by.x, bz.x, lx,
		bx.y, by.y, bz.y, ly,
		bx.z, by.z, bz.z, lz,
		col.r, col.g, col.b, col.a,
	]))


## the sampler's per-scene switches the cells are built by (read once, on the main thread)
static func _make_ctx(smp: RefCounted) -> Dictionary:
	var base_dens: float = float(smp.get("grass_density"))
	var gtint: Vector3 = smp.get("grass_tint")
	var bid_g: String = str(smp.get("biome_id"))
	var sid_g: String = str(smp.get("station_id"))
	var rr_on := (bid_g == "riftrim" and _env_on("KRATOR_RR_PASS"))
	if bid_g == "rift":
		if sid_g in ["highland", "plateau"]:
			gtint = Vector3(0.18, 0.46, 0.28) # cool dew-emerald & sage cloud-forest moss sward
		elif sid_g in ["jungle", "floor"]:
			gtint = Vector3(0.10, 0.42, 0.28) # deep emerald-teal hyperjungle moss turf
	elif rr_on:
		if sid_g in ["lakes", "hearths"]:
			gtint = Vector3(0.14, 0.44, 0.36) # North Glass Rim frosted teal-emerald turf
		elif sid_g in ["barrens", "pass"]:
			gtint = Vector3(0.24, 0.16, 0.24) # South Black Rim dark violet-charcoal & rust high fellfield
		else:
			gtint = Vector3(0.26, 0.44, 0.20) # West Veiled Rim copper-moss & olive cloud-belt bog sward
	var tb_no_plume := (bid_g in ["loom-chasms", "siphon-pits", "slabfields"] and _env_on("KRATOR_TB_PASS") and not (sid_g in ["cradle", "spindle-fan", "terraces", "polynya", "siphon-breach", "relay-corridor"]))
	var ae_on := (bid_g in ["bowl-sedesert", "ebadlands", "eastabyss"] and _env_on("KRATOR_AE_PASS"))
	if ae_on:
		if sid_g in ["erg-kaluts", "bowl", "jabal-solta", "waste", "lakes"]:
			base_dens = 0.0
		elif bid_g == "eastabyss" and sid_g in ["savanna-belt", "bench"]:
			gtint = Vector3(0.56, 0.46, 0.19) # dense-air golden savannah thatch grass
		elif bid_g == "eastabyss" and sid_g == "chasm":
			gtint = Vector3(0.14, 0.46, 0.26) # emerald coal-swamp clubmoss floor sward
		elif bid_g == "bowl-sedesert" and sid_g in ["steppe", "parabola-apron"]:
			gtint = Vector3(0.54, 0.44, 0.22) # golden semi-arid fairy-circle bunchgrass
		elif bid_g == "bowl-sedesert" and sid_g == "mantis":
			gtint = Vector3(0.24, 0.44, 0.18) # rich warm monsoon oasis green
	if bid_g == "catch" and sid_g in ["kolli", "arfwai"]:
		gtint = Vector3(0.34, 0.44, 0.20) # warm olive-green oasis grass
	var ae_no_plume := (ae_on and sid_g in ["erg-kaluts", "bowl", "jabal-solta", "waste", "lakes", "hoodoos"])
	var has_plume := KratorGroundLayers.plume_tex != null and not (bid_g == "rift" and sid_g in ["highland", "plateau", "jungle", "floor"]) and not rr_on and not tb_no_plume and not ae_no_plume
	# the mid and far rings on the sampler's coarser height lattices where it has them (xanadu/xa_sampler.gd lod_sampler:
	# their blades stand 1.3-2.7 m apart and 30-196 m off, where the 1 m lattice cost a tile's fill a blade)
	var ring_smp: Array = [smp, smp, smp, smp, smp]
	if smp.has_method("lod_sampler"):
		ring_smp[1] = smp.call("lod_sampler", 2.0)
		ring_smp[2] = smp.call("lod_sampler", 4.0)
	var smax := 0.27
	var sv: Variant = smp.get("grass_slope_max")
	if sv != null:
		smax = float(sv)
	# the cells read in bulk (_build_cell_fast): a sampler that offers it, a biome with no station's special case
	var fast := smp.has_method("grass_cell") and bid_g == "xanadu" and str(smp.get("stand_mode")) != "climax"
	var land: Variant = smp.get("ground") if smp.has_method("height_exact") else null
	return {"bent": land != null and land.get("land_shape") != null, "base_dens": base_dens, "gtint": gtint, "bid": bid_g, "sid": sid_g, "rr_on": rr_on, "ring_smp": ring_smp, "smax": smax, "fast": fast,
		"plume_on": has_plume and base_dens >= 0.22, "stand": str(smp.get("stand_mode")),
		"kr_cb": (bid_g == "korona" and _env_on("KRATOR_KR_PASS")) or (bid_g == "clivobredos" and _env_on("KRATOR_CB_PASS"))}


## the lattice indices of cell c along one axis: those whose node (i * step) falls in [c * C, (c + 1) * C). The same
## expression decides every index, so the cells tile the lattice with no index twice and none left out
static func _cell_span(c: int, C: float, step: float) -> Vector2i:
	var lo := ceili(float(c) * C / step) - 1
	var hi := ceili(float(c + 1) * C / step) + 1
	while floori(float(lo) * step / C) < c:
		lo += 1
	while floori(float(hi) * step / C) > c:
		hi -= 1
	return Vector2i(lo, hi)


## one cell of ring li: {output name -> PackedFloat32Array} with every instance the whole-ring build placed on its lattice
## (the same hashes, sampler calls and per-instance values), translated to the cell's 1 km block corner, the height kept.
## Runs on a worker: reads the sampler only
static func _build_cell(smp0: RefCounted, ctx: Dictionary, li: int, cx: int, cz: int) -> Dictionary:
	var smp: RefCounted = (ctx["ring_smp"] as Array)[li] if ctx.has("ring_smp") else smp0
	if bool(ctx.get("fast", false)):
		var fr := _build_cell_fast(smp0, smp, ctx, li, cx, cz) if li < 4 else _build_under_fast(smp0, ctx, cx, cz)
		if not fr.is_empty():
			return fr
	if (li == 0 or li == 3) and ctx.get("near_by") != null:
		return {L_NAME[li]: PackedFloat32Array()}      # (only the bulk build knows whose a blade is)
	var C: float = L_CELL[li]
	var step: float = L_STEP[li]
	var bx := floorf(float(cx) * C / BLOCK) * BLOCK
	var bz := floorf(float(cz) * C / BLOCK) * BLOCK
	var si := _cell_span(cx, C, step)
	var sj := _cell_span(cz, C, step)
	var gtint: Vector3 = ctx["gtint"]
	var out := {}
	if li == 0:
		var buf := PackedFloat32Array()
		for j: int in range(sj.x, sj.y + 1):
			for i: int in range(si.x, si.y + 1):
				var h0 := SamplerScript.hash01(i, j, 17)
				var h1 := SamplerScript.hash01(i, j, 53)
				var wx := (float(i) + (h0 - 0.5) * 0.86) * NEAR_STEP
				var wz := (float(j) + (h1 - 0.5) * 0.86) * NEAR_STEP
				var suit := _eval_grass_suitability(smp, wx, wz)
				if suit.w > 0.5 or SamplerScript.hash01(i, j, 89) > suit.x:
					continue
				var gh: float = float(smp.call("terrain_h", wx, wz))
				var nrm: Vector3 = smp.call("terrain_normal", wx, wz, 1.5)
				nrm = Vector3(nrm.x * 0.45, 1.0, nrm.z * 0.45).normalized()
				var gcol: Color = smp.call("ground_color_linear", wx, wz)
				var g_clamped := Vector3(minf(gcol.r, 0.34), minf(gcol.g, 0.36), minf(gcol.b, 0.30))
				var rcol := g_clamped.lerp(gtint * 0.44, 0.42)
				var phase := clampf(SamplerScript.hash01(i, j, 131) * 0.96 + 0.02, 0.01, 0.99)
				var custom := Color(rcol.x, rcol.y, rcol.z, suit.z * 4.0 + phase)
				var yaw := SamplerScript.hash01(i, j, 173) * TAU
				var sxz := (0.82 + 0.44 * SamplerScript.hash01(i, j, 211))
				var sy := suit.y * (0.80 + 0.45 * SamplerScript.hash01(i, j, 257))
				_append_instance(buf, nrm, yaw, sxz, sy, wx - bx, gh, wz - bz, custom)
		out["near"] = buf
	elif li == 1:
		var buf := PackedFloat32Array()
		for j: int in range(sj.x, sj.y + 1):
			for i: int in range(si.x, si.y + 1):
				var h0 := SamplerScript.hash01(i, j, 311)
				var h1 := SamplerScript.hash01(i, j, 353)
				var wx := (float(i) + (h0 - 0.5) * 0.88) * MID_STEP
				var wz := (float(j) + (h1 - 0.5) * 0.88) * MID_STEP
				var suit := _eval_grass_suitability(smp, wx, wz)
				if suit.w > 0.5 or SamplerScript.hash01(i, j, 397) > suit.x:
					continue
				var gh: float = float(smp.call("terrain_h", wx, wz))
				var nrm: Vector3 = smp.call("terrain_normal", wx, wz, 2.0)
				nrm = Vector3(nrm.x * 0.40, 1.0, nrm.z * 0.40).normalized()
				var gcol: Color = smp.call("ground_color_linear", wx, wz)
				var g_clamped := Vector3(minf(gcol.r, 0.34), minf(gcol.g, 0.36), minf(gcol.b, 0.30))
				var rcol := g_clamped.lerp(gtint * 0.44, 0.42)
				var phase := clampf(SamplerScript.hash01(i, j, 433) * 0.96 + 0.02, 0.01, 0.99)
				var custom := Color(rcol.x, rcol.y, rcol.z, suit.z * 4.0 + phase)
				var yaw := SamplerScript.hash01(i, j, 467) * TAU
				var sxz := 1.08 + 0.48 * SamplerScript.hash01(i, j, 503)
				var sy := suit.y * (0.88 + 0.42 * SamplerScript.hash01(i, j, 541))
				_append_instance(buf, nrm, yaw, sxz, sy, wx - bx, gh, wz - bz, custom)
		out["mid"] = buf
	elif li == 2:
		# the far ring: progressive noise-staggered tussock taper melting into ground tint out to 185 m
		var buf := PackedFloat32Array()
		for j: int in range(sj.x, sj.y + 1):
			for i: int in range(si.x, si.y + 1):
				var h0 := SamplerScript.hash01(i, j, 557)
				var h1 := SamplerScript.hash01(i, j, 571)
				var wx := (float(i) + (h0 - 0.5) * 0.90) * FAR_STEP
				var wz := (float(j) + (h1 - 0.5) * 0.90) * FAR_STEP
				var suit := _eval_grass_suitability(smp, wx, wz)
				if suit.w > 0.5 or SamplerScript.hash01(i, j, 587) > suit.x * 0.92:
					continue
				var gh: float = float(smp.call("terrain_h", wx, wz))
				var nrm: Vector3 = smp.call("terrain_normal", wx, wz, 2.5)
				nrm = Vector3(nrm.x * 0.35, 1.0, nrm.z * 0.35).normalized()
				var gcol: Color = smp.call("ground_color_linear", wx, wz)
				var g_clamped := Vector3(minf(gcol.r, 0.34), minf(gcol.g, 0.36), minf(gcol.b, 0.30))
				var rcol := g_clamped.lerp(gtint * 0.44, 0.38)
				var phase := clampf(SamplerScript.hash01(i, j, 593) * 0.96 + 0.02, 0.01, 0.99)
				var custom := Color(rcol.x, rcol.y, rcol.z, suit.z * 4.0 + phase)
				var yaw := SamplerScript.hash01(i, j, 599) * TAU
				var sxz := 1.45 + 0.65 * SamplerScript.hash01(i, j, 607)
				var sy := suit.y * (0.95 + 0.45 * SamplerScript.hash01(i, j, 613))
				_append_instance(buf, nrm, yaw, sxz, sy, wx - bx, gh, wz - bz, custom)
		out["far"] = buf
	elif li == 3:
		# flowering seed plumes
		var buf := PackedFloat32Array()
		for j: int in range(sj.x, sj.y + 1):
			for i: int in range(si.x, si.y + 1):
				var wx := (float(i) + (SamplerScript.hash01(i, j, 601) - 0.5) * 0.85) * PLUME_STEP
				var wz := (float(j) + (SamplerScript.hash01(i, j, 641) - 0.5) * 0.85) * PLUME_STEP
				var suit := _eval_grass_suitability(smp, wx, wz)
				if suit.w > 0.5 or SamplerScript.hash01(i, j, 677) > suit.x * 0.42:
					continue
				var gh: float = float(smp.call("terrain_h", wx, wz))
				var gcol: Color = smp.call("ground_color_linear", wx, wz)
				var phase := clampf(SamplerScript.hash01(i, j, 719) * 0.96 + 0.02, 0.01, 0.99)
				var custom := Color(gcol.r, gcol.g, gcol.b, suit.z * 4.0 + phase)
				var yaw := SamplerScript.hash01(i, j, 751) * TAU
				var sc := suit.y * (0.85 + 0.42 * SamplerScript.hash01(i, j, 787))
				_append_instance(buf, Vector3.UP, yaw, sc, sc, wx - bx, gh, wz - bz, custom)
		out["plume"] = buf
	else:
		out = _build_under_cell(smp, ctx, si, sj, bx, bz)
	return out


## THE CELL IN BULK (2026-12-14). A script function called on a worker slows every script call on the main thread three
## to seven times over in this Godot, and five workers call little faster than one (tests/perf/sward_cell_probe.gd's scaling
## rows): the blade-at-a-time build (fifty-odd sampler calls a lattice point, 70-1100 us) kept the workers busy the whole
## flight and the frames slow with them. Where the sampler reads in bulk (xanadu/xa_sampler.gd height_patch, grass_fields,
## grass_cell) and the biome takes no station's special case (Xanadu's meadow), a cell asks it once a field: the lattice's
## heights round the cell (each blade on the lattice's two triangles, as terrain_h; the normal from the nodes' differences
## over terrain_normal's span), the wet and the ground's colour on a 2-8 m grid, blended; water_h a blade only in a cell some
## water or keep-out can reach. The hashes are hash01's, inlined; the rules are _eval_grass_suitability's generic path
const F_SALT := [[17, 53, 89, 131, 173, 211, 257], [311, 353, 397, 433, 467, 503, 541], [557, 571, 587, 593, 599, 607, 613],
	[601, 641, 677, 719, 751, 787, 787]]
const F_JIT := [0.86, 0.88, 0.90, 0.85]
const F_ACC := [1.0, 1.0, 0.92, 0.42]          # the acceptance hash against prob times this
const F_FLAT := [0.45, 0.40, 0.35, 0.0]        # the normal's tilt kept (0: the plume stands upright)
const F_TINT := [0.42, 0.42, 0.38, 0.0]        # the blend toward the sward's tint (0: the plume takes the ground's colour)
const F_SXZ := [Vector2(0.82, 0.44), Vector2(1.08, 0.48), Vector2(1.45, 0.65), Vector2(0.85, 0.42)]
const F_SY := [Vector2(0.80, 0.45), Vector2(0.88, 0.42), Vector2(0.95, 0.45), Vector2(0.85, 0.42)]
const F_LAT := [1.0, 2.0, 4.0, 1.0]            # the ring's height lattice (the sampler's 1 m; lod_sampler's 2 and 4 m)
const F_NK := [2, 1, 1, 2]                     # the normal's half span in lattice nodes (terrain_normal's 1.5-2.5 m)
const F_GRID := [2.0, 4.0, 8.0, 2.0]           # the wet and colour grid
const F_TALL := [0.48, 0.56, 0.64, 0.76]       # metres the clumps of a ring stand (_out_mesh): by the biomes' rules they stand as their grass does
const F_BENT := 0.40                           # metres: the lattice's own bend (a second difference) from which a foot is read off the land
var fast_cells := true                         # false: every cell a blade at a time (a test's negative)


static func _build_cell_fast(base: RefCounted, ring: RefCounted, ctx: Dictionary, li: int, cx: int, cz: int) -> Dictionary:
	var C: float = L_CELL[li]
	var step: float = L_STEP[li]
	var ox := floorf(float(cx) * C / BLOCK) * BLOCK
	var oz := floorf(float(cz) * C / BLOCK) * BLOCK
	var si := _cell_span(cx, C, step)
	var sj := _cell_span(cz, C, step)
	var c: float = F_LAT[li]
	var nk: int = F_NK[li]
	var jit: float = F_JIT[li]
	# the square every blade of the cell can stand in (its lattice nodes, jittered by under half a step)
	var x0 := (float(si.x) - 0.5) * step
	var z0 := (float(sj.x) - 0.5) * step
	var x1 := (float(si.y) + 0.5) * step
	var z1 := (float(sj.y) + 0.5) * step
	var i0 := floori(x0 / c) - nk - 1
	var j0 := floori(z0 / c) - nk - 1
	var n := ceili(maxf(x1 - x0, z1 - z0) / c) + 2 * nk + 4
	var H: PackedFloat32Array = ring.call(&"height_patch", i0, j0, n)
	if H.size() != n * n:
		return {}
	# the nodes' differences over the normal's span (terrain_normal: Vector3(h(x - e) - h(x + e), 2 e, h(z - e) - h(z + e)))
	var GX := PackedFloat32Array()
	var GZ := PackedFloat32Array()
	GX.resize(n * n)
	GZ.resize(n * n)
	for j in range(nk, n - nk):
		for i in range(nk, n - nk):
			var a := j * n + i
			GX[a] = H[a - nk] - H[a + nk]
			GZ[a] = H[a - nk * n] - H[a + nk * n]
	var ny := 2.0 * float(nk) * c
	var g: float = F_GRID[li]
	var fx0 := floorf(x0 / g) * g
	var fz0 := floorf(z0 / g) * g
	var m := ceili(maxf(x1 - fx0, z1 - fz0) / g) + 2
	var F: PackedFloat32Array = base.call(&"grass_fields", fx0, fz0, m, g)
	var clear := bool(base.call(&"grass_cell", x0, z0, x1, z1))
	# where the land has washes and gullies a few metres across (krator/land_shape.gd) the lattice cuts across their edges, by up to 1.2 m on the mid ring's
	# 2 m: a blade there takes its foot from the land itself. That is in a square of the lattice with a bend at any of its corners, or a twist in itself.
	# (Not the far ring: the land under it is drawn on posts of 4 m too)
	var bent: bool = li != 2 and bool(ctx.get("bent", false))
	var BN := PackedByteArray()
	if bent:
		BN.resize(n * n)
		for j in range(1, n - 1):
			for i in range(1, n - 1):
				var a := j * n + i
				var two := 2.0 * H[a]
				BN[a] = int(absf(H[a - 1] + H[a + 1] - two) > F_BENT or absf(H[a - n] + H[a + n] - two) > F_BENT)
	var base_dens: float = ctx["base_dens"]
	# a sampler may thin its sward cell by cell (xanadu/xa_sampler.gd grass_cell_dens: by the cell's rain); under 0.42 the
	# cell takes the arid mode below (tussocks round the moisture). Not where the biomes' rules say how much is grass: they
	# have counted the rain already (the sampler's `lie`, below)
	if base.get(&"lie") == null and base.has_method(&"grass_cell_dens"):
		base_dens = float(base.call(&"grass_cell_dens", x0, z0, x1, z1, base_dens))
	var smax: float = ctx["smax"]
	var gtint: Vector3 = ctx["gtint"]
	var S: Array = F_SALT[li]
	var k0 := int(S[0]) * 1442695041
	var k1 := int(S[1]) * 1442695041
	var k2 := int(S[2]) * 1442695041
	var k3 := int(S[3]) * 1442695041
	var k4 := int(S[4]) * 1442695041
	var k5 := int(S[5]) * 1442695041
	var k6 := int(S[6]) * 1442695041
	var acc_k: float = F_ACC[li]
	var flat: float = F_FLAT[li]
	var tint_t: float = F_TINT[li]
	var sxz_v: Vector2 = F_SXZ[li]
	var sy_v: Vector2 = F_SY[li]
	var plume := li == 3
	# the biomes' rules (the sampler's `lie`, krator/biome_lie.gd): how much of the ground is grass at each node, and its colour there
	var R := PackedFloat32Array()
	var own := m * m * 4
	# (and how much of it near_by grows, at the land's posts)
	var B := PackedFloat32Array()
	var bi := floori(x0 / 4.0)
	var bj := floori(z0 / 4.0)
	var bn := ceili(maxf(x1 - x0, z1 - z0) / 4.0) + 3
	if (li == 0 or li == 3) and ctx.get("near_by") != null:
		B = (ctx["near_by"] as Object).call(&"grass_share", bi, bj, bn)
	var lie: Variant = base.get(&"lie")
	if lie != null:
		R = _rules_fields(lie, F, H, GX, GZ, Vector3(fx0, fz0, g), m, Vector3(i0, j0, c), Vector2i(n, nk), ny)
	var buf := PackedFloat32Array()
	buf.resize((si.y - si.x + 1) * (sj.y - sj.x + 1) * 16)
	var w := 0
	for j: int in range(sj.x, sj.y + 1):
		for i: int in range(si.x, si.y + 1):
			var hb := i * 374761393 + j * 668265263
			var hn := (hb + k0) & 0x7FFFFFFF
			hn = ((hn ^ (hn >> 13)) * 1274126177) & 0x7FFFFFFF
			var h0 := float((hn ^ (hn >> 16)) & 0xFFFFFF) / 16777216.0
			hn = (hb + k1) & 0x7FFFFFFF
			hn = ((hn ^ (hn >> 13)) * 1274126177) & 0x7FFFFFFF
			var h1 := float((hn ^ (hn >> 16)) & 0xFFFFFF) / 16777216.0
			var wx := (float(i) + (h0 - 0.5) * jit) * step
			var wz := (float(j) + (h1 - 0.5) * jit) * step
			# the height on the lattice's two triangles (as the sampler's terrain_h)
			var fx := wx / c - float(i0)
			var fz := wz / c - float(j0)
			var ix := floori(fx)
			var iz := floori(fz)
			var tx := fx - float(ix)
			var tz := fz - float(iz)
			var a := iz * n + ix
			var h00 := H[a]
			var h11 := H[a + n + 1]
			var gh := 0.0
			if tx >= tz:
				gh = h00 + tx * (H[a + 1] - h00) + tz * (h11 - H[a + 1])
			else:
				gh = h00 + tz * (H[a + n] - h00) + tx * (h11 - H[a + n])
			if not clear and float(ring.call(&"water_h", wx, wz)) > gh - 0.05:
				continue
			var gx := lerpf(lerpf(GX[a], GX[a + 1], tx), lerpf(GX[a + n], GX[a + n + 1], tx), tz)
			var gz := lerpf(lerpf(GZ[a], GZ[a + 1], tx), lerpf(GZ[a + n], GZ[a + n + 1], tx), tz)
			var tn := Vector3(gx, ny, gz).normalized()
			var sl := 1.0 - tn.y
			if sl > smax:
				continue
			var slope_k := 1.0 - smoothstep(smax * 0.52, smax, sl)
			var qx := (wx - fx0) / g
			var qz := (wz - fz0) / g
			var qi := floori(qx)
			var qj := floori(qz)
			var ux := qx - float(qi)
			var uz := qz - float(qj)
			var b0 := (qj * m + qi) * 4
			var b1 := b0 + 4
			var b2 := b0 + m * 4
			var b3 := b2 + 4
			var moist := lerpf(lerpf(F[b0], F[b1], ux), lerpf(F[b2], F[b3], ux), uz)
			# the patch noise: SamplerScript.vnoise2 at two scales (salts 137 and 293), inlined (the same values)
			var patch := 0.0
			for oc in 2:
				var px := wx * (0.055 if oc == 0 else 0.16)
				var pz := wz * (0.055 if oc == 0 else 0.16)
				var pix := floori(px)
				var piz := floori(pz)
				var pfx := px - float(pix)
				var pfz := pz - float(piz)
				var pux := pfx * pfx * (3.0 - 2.0 * pfx)
				var puz := pfz * pfz * (3.0 - 2.0 * pfz)
				var pb := pix * 374761393 + piz * 668265263 + (197649220617 if oc == 0 else 422709647013)
				var pn := pb & 0x7FFFFFFF
				pn = ((pn ^ (pn >> 13)) * 1274126177) & 0x7FFFFFFF
				var va := float((pn ^ (pn >> 16)) & 0xFFFFFF) / 16777216.0
				pn = (pb + 374761393) & 0x7FFFFFFF
				pn = ((pn ^ (pn >> 13)) * 1274126177) & 0x7FFFFFFF
				var vb := float((pn ^ (pn >> 16)) & 0xFFFFFF) / 16777216.0
				pn = (pb + 668265263) & 0x7FFFFFFF
				pn = ((pn ^ (pn >> 13)) * 1274126177) & 0x7FFFFFFF
				var vc := float((pn ^ (pn >> 16)) & 0xFFFFFF) / 16777216.0
				pn = (pb + 1043026656) & 0x7FFFFFFF
				pn = ((pn ^ (pn >> 13)) * 1274126177) & 0x7FFFFFFF
				var vd := float((pn ^ (pn >> 16)) & 0xFFFFFF) / 16777216.0
				patch += (0.62 if oc == 0 else 0.38) * (va + (vb - va) * pux + (vc - va) * puz + (va - vb - vc + vd) * pux * puz)
			var prob := 0.0
			if base_dens < 0.42:
				var patch_gate := smoothstep(0.56 - moist * 0.36, 0.78 - moist * 0.25, patch)
				prob = clampf((base_dens * 1.35 + moist * 0.68) * patch_gate * slope_k, 0.0, 0.92)
			else:
				prob = clampf((base_dens * (0.68 + 0.52 * patch) + moist * 0.25) * slope_k, 0.0, 0.98)
			if lie != null:
				prob *= lerpf(lerpf(R[b0], R[b1], ux), lerpf(R[b2], R[b3], ux), uz)
			if bn > 0 and not B.is_empty():
				var ex := wx * 0.25 - float(bi)
				var ez := wz * 0.25 - float(bj)
				var ea := int(ez) * bn + int(ex)
				prob *= 1.0 - lerpf(lerpf(B[ea], B[ea + 1], fmod(ex, 1.0)), lerpf(B[ea + bn], B[ea + bn + 1], fmod(ex, 1.0)), fmod(ez, 1.0))
			if prob <= 0.03:
				continue
			hn = (hb + k2) & 0x7FFFFFFF
			hn = ((hn ^ (hn >> 13)) * 1274126177) & 0x7FFFFFFF
			if float((hn ^ (hn >> 16)) & 0xFFFFFF) / 16777216.0 > prob * acc_k:
				continue
			if bent and (BN[a] + BN[a + 1] + BN[a + n] + BN[a + n + 1] > 0 or absf(H[a] + H[a + n + 1] - H[a + 1] - H[a + n]) > F_BENT):
				gh = float(base.call(&"height_exact", wx, wz))
			var eco := 1.0 if moist > 0.35 else 0.0
			var sy0 := lerpf(0.62, 1.38, clampf(prob * 0.65 + patch * 0.35, 0.0, 1.0))
			var cr := lerpf(lerpf(F[b0 + 1], F[b1 + 1], ux), lerpf(F[b2 + 1], F[b3 + 1], ux), uz)
			var cg := lerpf(lerpf(F[b0 + 2], F[b1 + 2], ux), lerpf(F[b2 + 2], F[b3 + 2], ux), uz)
			var cb := lerpf(lerpf(F[b0 + 3], F[b1 + 3], ux), lerpf(F[b2 + 3], F[b3 + 3], ux), uz)
			if not plume:
				cr = lerpf(minf(cr, 0.34), gtint.x * 0.44, tint_t)
				cg = lerpf(minf(cg, 0.36), gtint.y * 0.44, tint_t)
				cb = lerpf(minf(cb, 0.30), gtint.z * 0.44, tint_t)
			if lie != null:
				# (the shader's fifth palette: the colour as it is, the biome's own)
				eco = 4.0
				cr = lerpf(lerpf(R[b0 + 1], R[b1 + 1], ux), lerpf(R[b2 + 1], R[b3 + 1], ux), uz)
				cg = lerpf(lerpf(R[b0 + 2], R[b1 + 2], ux), lerpf(R[b2 + 2], R[b3 + 2], ux), uz)
				cb = lerpf(lerpf(R[b0 + 3], R[b1 + 3], ux), lerpf(R[b2 + 3], R[b3 + 3], ux), uz)
			hn = (hb + k3) & 0x7FFFFFFF
			hn = ((hn ^ (hn >> 13)) * 1274126177) & 0x7FFFFFFF
			var phase := clampf(float((hn ^ (hn >> 16)) & 0xFFFFFF) / 16777216.0 * 0.96 + 0.02, 0.01, 0.99)
			hn = (hb + k4) & 0x7FFFFFFF
			hn = ((hn ^ (hn >> 13)) * 1274126177) & 0x7FFFFFFF
			var yaw := float((hn ^ (hn >> 16)) & 0xFFFFFF) / 16777216.0 * TAU
			hn = (hb + k5) & 0x7FFFFFFF
			hn = ((hn ^ (hn >> 13)) * 1274126177) & 0x7FFFFFFF
			var h5 := float((hn ^ (hn >> 16)) & 0xFFFFFF) / 16777216.0
			hn = (hb + k6) & 0x7FFFFFFF
			hn = ((hn ^ (hn >> 13)) * 1274126177) & 0x7FFFFFFF
			var h6 := float((hn ^ (hn >> 16)) & 0xFFFFFF) / 16777216.0
			var sxz := sxz_v.x + sxz_v.y * h5
			var sy := sy0 * (sy_v.x + sy_v.y * h6)
			if lie != null:
				# (a biome's tussock is as tall as that at the most: the near ground's stand so, and past them a taller meadow was a ring)
				var t := lerpf(lerpf(R[own + (b0 >> 2)], R[own + (b1 >> 2)], ux), lerpf(R[own + (b2 >> 2)], R[own + (b3 >> 2)], ux), uz) * 0.80 / float(F_TALL[li])
				sy0 *= t
				sy *= t
				sxz *= sqrt(minf(t, 1.0))
			var up := Vector3.UP
			if plume:
				sxz = sy0 * (sxz_v.x + sxz_v.y * h5)
				sy = sxz
			else:
				up = Vector3(tn.x * flat, 1.0, tn.z * flat).normalized()
			# _append_instance, inlined
			var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
			var right := up.cross(fwd)
			if right.length_squared() < 1e-5:
				right = Vector3.RIGHT
			else:
				right = right.normalized()
			fwd = right.cross(up).normalized()
			buf[w] = right.x * sxz
			buf[w + 1] = up.x * sy
			buf[w + 2] = fwd.x * sxz
			buf[w + 3] = wx - ox
			buf[w + 4] = right.y * sxz
			buf[w + 5] = up.y * sy
			buf[w + 6] = fwd.y * sxz
			buf[w + 7] = gh
			buf[w + 8] = right.z * sxz
			buf[w + 9] = up.z * sy
			buf[w + 10] = fwd.z * sxz
			buf[w + 11] = wz - oz
			buf[w + 12] = cr
			buf[w + 13] = cg
			buf[w + 14] = cb
			buf[w + 15] = eco * 4.0 + phase
			w += 16
	buf.resize(w)
	return {L_NAME[li]: buf}


## at each node of a cell's colour grid (from.x, from.y, from.z apart, m a side) the grass by the biomes' rules: [share, r, g, b], and after them
## all how tall it stands at each. H, GX, GZ: the cell's heights and their differences over ny, a lattice of n a side from (at.x, at.y), at.z apart
static func _rules_fields(lie: RefCounted, F: PackedFloat32Array, H: PackedFloat32Array, GX: PackedFloat32Array, GZ: PackedFloat32Array,
		from: Vector3, m: int, at: Vector3, size: Vector2i, ny: float) -> PackedFloat32Array:
	var R := PackedFloat32Array()
	R.resize(m * m * 5)
	for j in m:
		for i in m:
			var x := from.x + float(i) * from.z
			var z := from.y + float(j) * from.z
			var a := clampi(roundi(z / at.z - at.y), size.y, size.x - size.y - 1) * size.x + clampi(roundi(x / at.z - at.x), size.y, size.x - size.y - 1)
			var k := (j * m + i) * 4
			var q: PackedFloat32Array = lie.call(&"grass", x, z, H[a], ny / sqrt(GX[a] * GX[a] + ny * ny + GZ[a] * GZ[a]), F[k])
			for o in 4:
				R[k + o] = q[o]
			R[m * m * 4 + j * m + i] = q[5]
	return R


## the underfoot cell in bulk (as _build_cell_fast; _build_under_cell's open and treeless stands): a point's kind is drawn
## from its roll first, so the points that take none (over half in the open) ask nothing of the sampler
static func _build_under_fast(base: RefCounted, ctx: Dictionary, cx: int, cz: int) -> Dictionary:
	var stand: String = ctx["stand"]
	if stand == "climax":
		return {}
	var C: float = L_CELL[4]
	var step := UNDER_STEP
	var ox := floorf(float(cx) * C / BLOCK) * BLOCK
	var oz := floorf(float(cz) * C / BLOCK) * BLOCK
	var si := _cell_span(cx, C, step)
	var sj := _cell_span(cz, C, step)
	var x0 := (float(si.x) - 0.5) * step
	var z0 := (float(sj.x) - 0.5) * step
	var x1 := (float(si.y) + 0.5) * step
	var z1 := (float(sj.y) + 0.5) * step
	var i0 := floori(x0) - 2
	var j0 := floori(z0) - 2
	var n := ceili(maxf(x1 - x0, z1 - z0)) + 6
	var H: PackedFloat32Array = base.call(&"height_patch", i0, j0, n)
	if H.size() != n * n:
		return {}
	var g := 2.0
	var fx0 := floorf(x0 / g) * g
	var fz0 := floorf(z0 / g) * g
	var m := ceili(maxf(x1 - fx0, z1 - fz0) / g) + 2
	var F: PackedFloat32Array = base.call(&"grass_fields", fx0, fz0, m, g)
	var clear := bool(base.call(&"grass_cell", x0, z0, x1, z1))
	var base_dens: float = ctx["base_dens"]
	var lie: Variant = base.get(&"lie")      # (_build_cell_fast)
	# (the near ground brings its own stones and its soils their own litter, and the flowers' layer real flowers: beside them these stood out as what they
	# are, five triangles on a stick and tan shards; the twigs stay)
	var own := not bool(ctx.get("near_elsewhere", false))
	var treeless := stand == "treeless"
	var out := {"stone": PackedFloat32Array(), "twig": PackedFloat32Array(), "litter": PackedFloat32Array(),
		"flower": PackedFloat32Array()}
	for j: int in range(sj.x, sj.y + 1):
		for i: int in range(si.x, si.y + 1):
			var hb := i * 374761393 + j * 668265263
			# the roll (salt 883) first: a point with no kind is skipped before any read
			var hn := (hb + 1273899721203) & 0x7FFFFFFF
			hn = ((hn ^ (hn >> 13)) * 1274126177) & 0x7FFFFFFF
			var roll := float((hn ^ (hn >> 16)) & 0xFFFFFF) / 16777216.0
			var kind := ""
			if treeless:
				if roll < 0.34:
					kind = "stone"
			elif roll < 0.18:
				kind = "stone"
			elif roll < 0.28:
				kind = "twig"
			elif roll < 0.36 and base_dens > 0.35:
				kind = "litter"
			elif roll < 0.45 and base_dens > 0.48:
				kind = "flower"
			if kind == "" or (kind != "twig" and not own):
				continue
			hn = (hb + 1184452628661) & 0x7FFFFFFF
			hn = ((hn ^ (hn >> 13)) * 1274126177) & 0x7FFFFFFF
			var h0 := float((hn ^ (hn >> 16)) & 0xFFFFFF) / 16777216.0
			hn = (hb + 1236389650137) & 0x7FFFFFFF
			hn = ((hn ^ (hn >> 13)) * 1274126177) & 0x7FFFFFFF
			var h1 := float((hn ^ (hn >> 16)) & 0xFFFFFF) / 16777216.0
			var wx := (float(i) + (h0 - 0.5) * 0.88) * step
			var wz := (float(j) + (h1 - 0.5) * 0.88) * step
			var fx := wx - float(i0)
			var fz := wz - float(j0)
			var ix := floori(fx)
			var iz := floori(fz)
			var tx := fx - float(ix)
			var tz := fz - float(iz)
			var a := iz * n + ix
			var h00 := H[a]
			var h11 := H[a + n + 1]
			var gh := 0.0
			if tx >= tz:
				gh = h00 + tx * (H[a + 1] - h00) + tz * (h11 - H[a + 1])
			else:
				gh = h00 + tz * (H[a + n] - h00) + tx * (h11 - H[a + n])
			if not clear and float(base.call(&"water_h", wx, wz)) > gh - 0.03:
				continue
			# the normal over 1 m each way (terrain_normal's 1.2 m), the nodes' differences blended
			var gx := lerpf(lerpf(H[a - 1] - H[a + 1], H[a] - H[a + 2], tx), lerpf(H[a + n - 1] - H[a + n + 1], H[a + n] - H[a + n + 2], tx), tz)
			var gz := lerpf(lerpf(H[a - n] - H[a + n], H[a + 1 - n] - H[a + 1 + n], tx), lerpf(H[a] - H[a + 2 * n], H[a + 1] - H[a + 1 + 2 * n], tx), tz)
			var up := Vector3(gx, 2.0, gz).normalized()
			if 1.0 - up.y > 0.42:
				continue
			if lie != null and kind != "stone":
				# (flowers want the green of the year; twigs and litter lie under what grows)
				var q: PackedFloat32Array = lie.call(&"grass", wx, wz, gh, up.y, float(base.call(&"shore_moisture", wx, wz)))
				if q[0] * (smoothstep(0.35, 0.65, q[4]) if kind == "flower" else 1.0) < 0.2 + 0.6 * SamplerScript.hash01(i, j, 1009):
					continue
			var qx := (wx - fx0) / g
			var qz := (wz - fz0) / g
			var qi := floori(qx)
			var qj := floori(qz)
			var ux := qx - float(qi)
			var uz := qz - float(qj)
			var b0 := (qj * m + qi) * 4
			var b2 := b0 + m * 4
			var gr := lerpf(lerpf(F[b0 + 1], F[b0 + 5], ux), lerpf(F[b2 + 1], F[b2 + 5], ux), uz)
			var gg := lerpf(lerpf(F[b0 + 2], F[b0 + 6], ux), lerpf(F[b2 + 2], F[b2 + 6], ux), uz)
			var gb := lerpf(lerpf(F[b0 + 3], F[b0 + 7], ux), lerpf(F[b2 + 3], F[b2 + 7], ux), uz)
			var col := Color(0.18, 0.13, 0.08, 0.5)
			if kind == "stone":
				col = Color(gr * 1.12, gg * 1.08, gb * 1.04, 0.5) if treeless else Color(gr * 1.08, gg * 1.05, gb * 1.02, 0.5)
			elif kind == "litter":
				col = Color(0.20, 0.15, 0.08, 0.5)
			elif kind == "flower":
				col = _flower_tint(SamplerScript.hash01(i, j, 997))
			hn = (hb + 1325836742679) & 0x7FFFFFFF
			hn = ((hn ^ (hn >> 13)) * 1274126177) & 0x7FFFFFFF
			var yaw := float((hn ^ (hn >> 16)) & 0xFFFFFF) / 16777216.0 * TAU
			hn = (hb + 1366232203827) & 0x7FFFFFFF
			hn = ((hn ^ (hn >> 13)) * 1274126177) & 0x7FFFFFFF
			var sc := 0.85 + 0.55 * float((hn ^ (hn >> 16)) & 0xFFFFFF) / 16777216.0
			_append_instance(out[kind], up, yaw, sc, sc, wx - ox, gh, wz - oz, col)
	return out


## the underfoot stones, twigs, forest litter & wildflowers of one cell (across ALL 15 biomes)
static func _build_under_cell(smp: RefCounted, ctx: Dictionary, si: Vector2i, sj: Vector2i, bx: float, bz: float) -> Dictionary:
	var u_bufs := {
		"stone": PackedFloat32Array(),
		"twig": PackedFloat32Array(),
		"litter": PackedFloat32Array(),
		"flower": PackedFloat32Array(),
	}
	var base_dens: float = ctx["base_dens"]
	var bid: String = ctx["bid"]
	var sid_g: String = ctx["sid"]
	var stand: String = ctx["stand"]
	var rr_on: bool = ctx["rr_on"]
	if (rr_on and sid_g in ["barrens", "pass"]) or bool(ctx["kr_cb"]):
		# the black rim's barrens bare; Korona and Clivobredos: their own ground passes (kr_ground_pass.gd, cb_ground_pass.gd)
		# place bevelled slab clasts, 3D hummocks & shed husk shards (no polka-dot cube grid)
		return u_bufs
	for j: int in range(sj.x, sj.y + 1):
		for i: int in range(si.x, si.y + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 821) - 0.5) * 0.88) * UNDER_STEP
			var wz := (float(j) + (SamplerScript.hash01(i, j, 857) - 0.5) * 0.88) * UNDER_STEP
			var gh: float = float(smp.call("terrain_h", wx, wz))
			var wh: float = float(smp.call("water_h", wx, wz))
			if wh > gh - 0.03:
				continue
			var sl: float = float(smp.call("slope", wx, wz))
			if sl > 0.42:
				continue
			var roll := SamplerScript.hash01(i, j, 883)
			var gcol: Color = smp.call("ground_color_linear", wx, wz)
			var nrm: Vector3 = smp.call("terrain_normal", wx, wz, 1.2)
			var yaw := SamplerScript.hash01(i, j, 919) * TAU
			var kind := ""
			var col := Color(gcol.r, gcol.g, gcol.b, 0.5)
			var sc := 0.85 + 0.55 * SamplerScript.hash01(i, j, 947)

			if stand == "treeless":
				var on_ov_glacier_snow := (bid == "opalvalley" and sid_g == "glacier" and ((wx > -356.0 and absf(wz) < 340.0) or (gcol.b > 0.34 and gcol.b > gcol.r * 1.03)))
				if not on_ov_glacier_snow and roll < 0.34:
					kind = "stone"
					if bid == "copperglacier":
						var min_r := SamplerScript.hash01(i, j, 977)
						if min_r < 0.28:
							col = Color(0.08, 0.36, 0.24, 0.5) # malachite clast
						elif min_r < 0.46:
							col = Color(0.07, 0.16, 0.42, 0.5) # azurite clast
						else:
							col = Color(gcol.r * 0.88, gcol.g * 0.90, gcol.b * 0.95, 0.5)
					else:
						col = Color(gcol.r * 1.12, gcol.g * 1.08, gcol.b * 1.04, 0.5)
			elif stand == "climax":
				if roll < 0.26:
					kind = "litter"
					col = Color(0.18, 0.12, 0.06, 0.5)
				elif roll < 0.42:
					kind = "twig"
					col = Color(0.16, 0.11, 0.07, 0.5)
				elif roll < 0.50:
					kind = "stone"
					col = Color(gcol.r * 0.95, gcol.g * 0.95, gcol.b * 0.95, 0.5)
				elif roll < 0.56 and base_dens > 0.4:
					kind = "flower"
					col = _flower_tint(SamplerScript.hash01(i, j, 991))
			else:
				if roll < 0.18:
					kind = "stone"
					col = Color(gcol.r * 1.08, gcol.g * 1.05, gcol.b * 1.02, 0.5)
				elif roll < 0.28:
					kind = "twig"
					col = Color(0.18, 0.13, 0.08, 0.5)
				elif roll < 0.36 and base_dens > 0.35:
					kind = "litter"
					col = Color(0.20, 0.15, 0.08, 0.5)
				elif roll < 0.45 and base_dens > 0.48:
					kind = "flower"
					col = _flower_tint(SamplerScript.hash01(i, j, 997))

			if kind != "":
				var kbuf: PackedFloat32Array = u_bufs[kind]
				_append_instance(kbuf, nrm, yaw, sc, sc, wx - bx, gh, wz - bz, col)
	return u_bufs


static func _flower_tint(h: float) -> Color:
	if h < 0.34:
		return Color(0.68, 0.52, 0.10, 0.8) # golden buttercup / potentilla
	elif h < 0.67:
		return Color(0.64, 0.62, 0.68, 0.8) # white-lilac anemone
	return Color(0.46, 0.20, 0.52, 0.8)     # alpine violet / gentian


static func _make_mmi(nm: String, mesh: Mesh, mat: Material) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = false
	mm.use_custom_data = true
	mm.mesh = mesh
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nm
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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


## a twig's stem or shoot: three-sided, through `pts` (its corners rounded by one ring between two), from radius r0 to r1
static func _add_twig(st: SurfaceTool, pts: Array[Vector3], r0: float, r1: float) -> void:
	var P: Array[Vector3] = []
	var n := pts.size()
	for i: int in n - 1:
		P.append(pts[i])
		P.append(pts[i].cubic_interpolate(pts[i + 1], pts[maxi(i - 1, 0)], pts[mini(i + 2, n - 1)], 0.5))
	P.append(pts[n - 1])
	var rings: Array = []
	for i: int in P.size():
		var d := (P[mini(i + 1, P.size() - 1)] - P[maxi(i - 1, 0)]).normalized()
		var u := (Vector3.UP - d * d.y).normalized()
		var w := d.cross(u)
		var r := lerpf(r0, r1, float(i) / float(P.size() - 1))
		var ring: Array[Vector3] = []
		for k: int in 3:
			var a := TAU * float(k) / 3.0
			ring.append(P[i] + (u * cos(a) + w * sin(a)) * r)
		rings.append(ring)
	for i: int in P.size() - 1:
		for k: int in 3:
			var k1 := (k + 1) % 3
			_tri_u(st, rings[i][k], rings[i + 1][k], rings[i + 1][k1], 0.0)
			_tri_u(st, rings[i][k], rings[i + 1][k1], rings[i][k1], 0.0)


static func _build_under_mesh(kind: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if kind == "stone":
		var ring := 6
		var top := Vector3(0.02, 0.065, -0.01)
		var pts: Array = []
		for i: int in ring:
			var a := TAU * float(i) / float(ring)
			var r := 0.08 + 0.028 * sin(a * 2.0 + 0.7)
			pts.append([Vector3(cos(a) * r, 0.032 + 0.01 * cos(a * 3.0), sin(a) * r), Vector3(cos(a) * r * 1.08, -0.02, sin(a) * r * 1.08)])
		for i: int in ring:
			var j := (i + 1) % ring
			_tri_u(st, top, pts[j][0], pts[i][0], 0.0)
			_tri_u(st, pts[i][0], pts[j][0], pts[j][1], 0.0)
			_tri_u(st, pts[i][0], pts[j][1], pts[i][1], 0.0)
	elif kind == "twig" and not OS.get_cmdline_user_args().has("--old-meadow"):
		# (2026-12-27: a stem that bends as a twig does, thinner toward its end, with two shoots; it was three straight beams end to end)
		_add_twig(st, [Vector3(-0.17, 0.008, 0.004), Vector3(-0.10, 0.013, -0.006), Vector3(-0.03, 0.014, 0.003), Vector3(0.035, 0.018, 0.018), Vector3(0.10, 0.015, 0.022),
			Vector3(0.165, 0.020, 0.012)], 0.0078, 0.0022)
		_add_twig(st, [Vector3(-0.032, 0.014, 0.003), Vector3(0.008, 0.020, -0.028), Vector3(0.052, 0.018, -0.046)], 0.0040, 0.0012)
		_add_twig(st, [Vector3(0.070, 0.017, 0.021), Vector3(0.100, 0.024, 0.048), Vector3(0.122, 0.022, 0.080)], 0.0032, 0.0010)
	elif kind == "twig":
		var path: Array[Vector3] = [Vector3(-0.15, 0.012, 0.0), Vector3(-0.03, 0.022, 0.02), Vector3(0.09, 0.014, -0.015), Vector3(0.17, 0.02, 0.03)]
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
			var c := Vector3(cos(a) * 0.065, 0.006 + 0.004 * float(l), sin(a) * 0.065)
			var d := Vector3(cos(a + 1.1), 0.0, sin(a + 1.1))
			var sdir := Vector3(-d.z, 0.0, d.x)
			var tip := c + d * 0.055 + Vector3(0, 0.012, 0)
			var tail := c - d * 0.055
			_tri_u(st, tail, c + sdir * 0.026, tip, 0.0)
			_tri_u(st, tail, tip, c - sdir * 0.026, 0.0)
	else:
		var top := Vector3(0.01, 0.19, 0.0)
		for k: int in 3:
			var a := TAU * float(k) / 3.0
			var a2 := TAU * float(k + 1) / 3.0
			_tri_u(st, Vector3(cos(a) * 0.004, 0.0, sin(a) * 0.004), Vector3(cos(a2) * 0.004, 0.0, sin(a2) * 0.004), top, 0.0)
		for k: int in 5:
			var a := TAU * float(k) / 5.0
			var d := Vector3(cos(a), 0.25, sin(a)).normalized()
			var sdir := Vector3(-d.z, 0.0, d.x).normalized()
			_tri_u(st, top, top + d * 0.034 + sdir * 0.014, top + d * 0.048, 1.0)
			_tri_u(st, top, top + d * 0.048, top + d * 0.034 - sdir * 0.014, 1.0)
	st.generate_normals()
	return st.commit()
