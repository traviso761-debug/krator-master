## THE XANADU SPHERE'S GROUND, STREAMED ROUND THE EYE, WITH A FLOATING ORIGIN (milestone X1; D10: the Eastern Highlands' ring
## lineage, openworld/xanadu-sphere/handoffs/01-TERRAIN-WORLD.md).
##
## krator/eh_region_ground.gd's rings, chunks, collision, lagunas and streams, fed by the Xanadu sphere's bake
## (openworld/xanadu-sphere/tools/bake_xanadu_ground.py: godot/data/xanadu-ground/, git-ignored), with Erehwon's station bake
## (godot/data/erehwon-vale/erehwon/) blended in round the city as the town's own ground. The scene's frame is Erehwon's seat
## (data_dir names the station, as ehighlands_open.gd names Guari's), so erewhon.gd's coordinates hold here.
##
## THE FLOATING ORIGIN (godot/krator/world_stream.gd's rule: rebase when the eye passes 4 km from it). The sphere is 1,160 x 886
## km, and float32 positions 300 km out step by 3 cm. So two frames:
##   - the SCENE frame (metres east and south of Erehwon's seat): the ground's chunks, its collision, its water and the towns
##     live in it, all under one anchor node placed at -origin;
##   - the LOCAL frame (the scene frame less `origin`): the walker, the camera and whatever the scene builds round them. Their
##     positions stay within REBASE of zero, so their float32 steps stay under a millimetre wherever they are on the sphere.
## `origin` is a whole number of metres (snapped to SNAP), so an anchor at -origin plus a chunk's corner (a multiple of its 256 m
## and larger) is exact in float32: the ground never shifts under the walker at a rebase.
## Calls in the local frame: local_h(), local_to_scene(), scene_to_local(). height_at() and the rest of es_ground's sampler
## stay in the scene frame (the towns' builders, the bake's records and the table use it).
extends "res://krator/eh_region_ground.gd"

const XA_IDX_DIR := "res://data/xanadu-ground/"
## THE DRAWN WORLD (X1-C: world_map's adopted 1:30 world with Abora's lens, no place held; openworld/xanadu-sphere/tools/
## bake_drawn_ground.py, git-ignored). The same format in drawn metres, Erehwon drawn where it is, so `off` and the scene's
## frame are the same; it carries no town's own bake (no town is held 1:1: each is rebuilt on the drawn ground) and gives each
## place's drawn point (idx "towns": id -> [x, z, ground]). use_drawn() before load_data()
const DRAWN_DIR := "res://data/xanadu-drawn/"
const STATION_DIR := "res://data/erehwon-vale/erehwon/"
const REBASE := 4000.0                # world_stream.gd's
const SNAP := 64.0

signal rebased(delta: Vector3)

var origin := Vector2.ZERO            # the local frame's zero in the scene frame (metres; a multiple of SNAP)
var anchor: Node3D = null             # the node holding the scene-frame content (the scene's), placed at -origin
var rebases := 0
var drawn := false                    # the drawn world's bake (use_drawn)
## THE FAR RINGS' LIGHTER GROUND (a trial, 2026-12-14; --far-lite=<lv>, off by default): the rings from lv out draw a build of
## the ground's shader with the sward's body, the canopy's cells and the relief compiled out (es_ground.gdshader far_lite_d:
## their means kept), the nearer rings fading them out before the ring's nearest edge. The build's parameters follow the
## ground's own before every frame (only those changed: a set dirties the material)
var far_lite_lv := 0
var mat_far: ShaderMaterial = null
var _far_names: Array = []
var _far_seen := {}
var far_lite_on := true               # (the perf gate's A/B: set_far_lite)
## THE NEAR BUILD (the perf gate, 2026-12-17; on by default, --no-near-lite off): a chunk wholly nearer the eye than the
## far forest's fade-in (es_ground.gdshader forest_fade.x, less NEAR_MARGIN) draws a build of the ground's shader with
## NEAR_BUILD true, the far forest compiled out. Its share there is 0 to the pixel, so nothing drawn changes; the GPU saves
## 1.6-2.0 ms at Erehwon's city_block. Chosen again whenever the eye has moved NEAR_STEP or a chunk has been built; the build's
## parameters follow the ground's before every frame.
## Nearer in height too (2026-12-25): it was measured on the map alone, and an eye more than 900 m up saw the ground right under it
## without its woods, in squares of another green. --near-flat: as it was
const NEAR_STEP := 8.0
const NEAR_MARGIN := 2.0 * NEAR_STEP
var near_lite_on := true
var mat_near: ShaderMaterial = null
var _near_seen := {}
var _near_names: Array = []
var _near_followers: Array[ShaderMaterial] = []
var _near_eye := Vector3(INF, INF, INF)
var _near_built := -1
var near_flat := false               # --near-flat
var site_keeps: Array[Vector3] = []   # (x, z, r), scene frame: a station's own water or lava the plants keep off (dam_keep;
                                      # xa_twins_sites.gd sets the Red Cistern's lava pond before the flora is built)


func _init() -> void:
	idx_dir = XA_IDX_DIR
	data_dir = STATION_DIR
	# the rings morph into their parents' surfaces across their outer bands (eh_region_ground.gd geomorph); --no-geomorph off
	geomorph = not OS.get_cmdline_user_args().has("--no-geomorph")
	near_flat = OS.get_cmdline_user_args().has("--near-flat")
	# the lakes' shores held still as the eye moves (eh_region_ground.gd THE SHORE BAND); --no-shore-band off
	shore_band = not OS.get_cmdline_user_args().has("--no-shore-band")
	# --morph-own: the geomorph's old target, each ring's own surface thinned (the before, for shots)
	morph_parent = not OS.get_cmdline_user_args().has("--morph-own")
	# RAPIDS, NOT A WHITE RIVER (2026-12-15, the owner: the lower Sitar's white blotches): a steep reach's water is white where
	# it breaks (its rocks and steps, baked: river_rapids, water_bake.gd, up to 0.6-0.7), not all over. The drawn rivers run
	# steep (the three steepest over 11% on most of their length, even over 40 m), so the slope alone only streaks them:
	# its foam 0.22 at most (under the 0.3 that reads as white), from 4% over 40 m to full at 20%, and the banks' 0.25 (the
	# shader's own: 0.75 from 1.2% to 7% from row to row, 0.45). --no-river-foam: the shader's own
	if not OS.get_cmdline_user_args().has("--no-river-foam"):
		water_slope_run = 40.0
		water_foam = {"wk_flow_r": Vector4(0.04, 0.2, 2.4, 1.6), "wk_flow_f": Vector2(0.22, 0.25)}
	# the rocks' pillows and wakes white (1.0, the bake's own 0.7: through a hand's breadth of water over a pale bed the
	# shader's foam shows only at its strongest); --no-river-pillow: the bake's own
	if not OS.get_cmdline_user_args().has("--no-river-pillow"):
		water_pillow = 1.0
	# the clear look on its rivers and lakes (KWaterBake.clear_material; --no-clear-water off)
	water_clear = KWaterBake.clear_on()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--far-lite="):
			far_lite_lv = clampi(int(a.substr(11)), 1, LEVEL_CELLS.size() - 1)
	near_lite_on = not OS.get_cmdline_user_args().has("--no-near-lite")
	# the wide layer read as a smooth surface, not from post to post (eh_region_ground.gd _wide); --no-wide-smooth: straight
	wide_smooth = not OS.get_cmdline_user_args().has("--no-wide-smooth")


func _chunk_material(lv: int) -> Material:
	if far_lite_lv <= 0 or not far_lite_on or lv < far_lite_lv or mat_ground == null:
		return mat_ground
	if mat_far == null:
		var sh := Shader.new()
		sh.code = mat_ground.shader.code.replace("uniform int perf_off = 0;", "const int perf_off = 7;")
		mat_far = ShaderMaterial.new()
		mat_far.shader = sh
		for u: Dictionary in mat_ground.shader.get_shader_uniform_list():
			if str(u["name"]) != "far_lite_d":
				_far_names.append(str(u["name"]))
		# the nearest the eye comes to ring (lv - 1)'s edge: its square is 2 parent chunks each way of a centre snapped to
		# the parent's chunk, so 1.5 parent chunks (3 of its own)
		mat_ground.set_shader_parameter("far_lite_d", 3.0 * chunk_m(far_lite_lv - 1))
		_far_sync()
		RenderingServer.frame_pre_draw.connect(_far_sync)
		stats["far_lite"] = {"lv": far_lite_lv, "d": 3.0 * chunk_m(far_lite_lv - 1)}
	return mat_far


## the far rings' lighter build on or off at once (every chunk drawn now), for an A/B within one run
func set_far_lite(on: bool) -> void:
	if far_lite_lv <= 0 or mat_ground == null:
		return
	far_lite_on = on
	for c_v: Variant in chunks.values():
		var c: Dictionary = c_v
		if c.get("node") is MeshInstance3D:
			var ck := _key(int(c["lv"]), int(c["i"]), int(c["j"]))
			(c["node"] as MeshInstance3D).material_override = _hole_material_for(ck, int(c["lv"]), int(c["i"]), int(c["j"]), _chunk_material(int(c["lv"])))
	mat_ground.set_shader_parameter("far_lite_d", 3.0 * chunk_m(far_lite_lv - 1) if on else 0.0)
	_near_built = -1   # the near chunks' build chosen again on the next update


func _far_sync() -> void:
	if mat_far == null or mat_ground == null:
		return
	for n: String in _far_names:
		var v: Variant = mat_ground.get_shader_parameter(n)
		if v == null or (_far_seen.has(n) and _far_seen[n] == v):
			continue
		_far_seen[n] = v
		mat_far.set_shader_parameter(n, v)


## the rings round the eye (eh_region_ground.gd), then each near chunk's build (THE NEAR BUILD)
func update(cam: Vector3, walk_at: Vector3 = Vector3(INF, 0.0, 0.0)) -> void:
	super.update(cam, walk_at)
	_near_step(cam)


func _near_material() -> ShaderMaterial:
	if mat_near == null:
		var code: String = mat_ground.shader.code
		var key := "const bool NEAR_BUILD = false;"
		if not code.contains(key):
			push_warning("xa_region_ground: the ground's shader has no NEAR_BUILD, the near build is off")
			near_lite_on = false
			return null
		var sh := Shader.new()
		sh.code = code.replace(key, "const bool NEAR_BUILD = true;")
		mat_near = ShaderMaterial.new()
		mat_near.shader = sh
		for u: Dictionary in mat_ground.shader.get_shader_uniform_list():
			_near_names.append(str(u["name"]))
		_near_sync()
		RenderingServer.frame_pre_draw.connect(_near_sync)
	return mat_near


func _near_sync() -> void:
	if mat_near == null or mat_ground == null:
		return
	for n: String in _near_names:
		var v: Variant = mat_ground.get_shader_parameter(n)
		if v == null or (_near_seen.has(n) and _near_seen[n] == v):
			continue
		_near_seen[n] = v
		mat_near.set_shader_parameter(n, v)
		for m in _near_followers:
			m.set_shader_parameter(n, v)


## another material built from the ground's shader (krator/near_ground.gd) is given all the ground's own has, now and as it changes
func follow_near(m: ShaderMaterial) -> void:
	_near_material()
	for n: String in _near_names:
		var v: Variant = mat_ground.get_shader_parameter(n)
		if v != null:
			m.set_shader_parameter(n, v)
	if not _near_followers.has(m):
		_near_followers.append(m)


## a chunk wholly nearer the eye (to its farthest corner, the ground's own lowest and highest there) than the far forest's fade-in gets
## the near build
func _near_step(cam: Vector3) -> void:
	if mat_ground == null or (not near_lite_on and mat_near == null):
		return
	var built := int(stats.get("ground_tris", 0))
	if built == _near_built and cam.distance_to(_near_eye) < NEAR_STEP:
		return
	_near_eye = cam
	_near_built = built
	var near_m: ShaderMaterial = _near_material() if near_lite_on else null
	var fv: Variant = mat_ground.get_shader_parameter("forest_fade")
	var reach: float = (fv as Vector2).x if fv is Vector2 else 900.0
	reach -= NEAR_MARGIN
	var n_near := 0
	for c_v: Variant in chunks.values():
		var c: Dictionary = c_v
		var lv: int = c["lv"]
		if lv > 1 or not (c.get("node") is MeshInstance3D):
			continue
		var cm := chunk_m(lv)
		var x0 := float(c["i"]) * cm
		var z0 := float(c["j"]) * cm
		var mi: MeshInstance3D = c["node"]
		var far := Vector3(maxf(absf(cam.x - x0), absf(cam.x - x0 - cm)), 0.0, maxf(absf(cam.z - z0), absf(cam.z - z0 - cm)))
		if not near_flat:
			var box := mi.get_aabb()
			var y0 := mi.position.y + box.position.y
			far.y = maxf(absf(cam.y - y0), absf(cam.y - y0 - box.size.y))
		var want: Material = _chunk_material(lv)
		if near_m != null and far.length() < reach:
			want = near_m
			n_near += 1
		var ck := _key(lv, int(c["i"]), int(c["j"]))
		want = _hole_material_for(ck, lv, int(c["i"]), int(c["j"]), want)
		if mi.material_override != want:
			mi.material_override = want
	stats["near_lite"] = n_near


## the near build on or off at once (the perf gate's A/B within one run)
func set_near_lite(on: bool) -> void:
	near_lite_on = on
	_near_built = -1
	if root != null and _near_eye.x != INF:
		_near_step(_near_eye)


## THE CHUNK CACHE's skip list (krator/eh_region_ground.gd cache_begin): this frame's bookkeeping too, the far rings' sync,
## the rocks' collision queue, the timings
func _cache_skip() -> Array:
	return CACHE_SKIP + ["origin", "anchor", "rebases", "mat_far", "_far_names", "_far_seen", "far_lite_on", "sheet_stats",
		"rock_col_budget_ms", "rock_collide",
		"_shape_kept",        # (the land's shapes while they are off: laying_out)
		# the near build's material and its sync (THE NEAR BUILD: a chunk's material, never its arrays)
		"mat_near", "_near_names", "_near_seen", "_near_eye", "_near_built", "near_lite_on", "near_flat", "_near_followers", "keep_arrays",
		# the lakes' sheet index and the dry list: built from region_lakes and the ground when a lake is first drawn, which
		# may fall before or after the settle (a lake's sheet is drawn by the stream), so they are not state
		"_sheet_of", "_sheet_rows", "_lake_family", "lakes_dry", "_wet_sheet", "sheet_workers", "_sheet_jobs",
		# the town cuts' bins: town_cuts again, by square
		"_town_bins",
		# the cuts' bins: the lists again, by square, made when a height is first asked
		"_feat_bins", "_feat_sig", "_feat_mx",
		# cached bounds and temporary river-carve build grid / precomputed segment table
		# ("idx" is the 15 MB parsed index.json, already covered by KBuildCache.dir_stat(idx_dir) + trail_pts/trail_hc)
		"idx", "_twins_box", "_riv_building", "_riv_build_grid", "_riv_sorted_n", "_riv_dirty_cells", "_riv_pre"]


func use_drawn() -> void:
	idx_dir = DRAWN_DIR
	# another scale's bake beside the adopted one (bake_drawn_ground.py --k=12 --out=xanadu-drawn-k12): --drawn-dir=res://data/<dir>/
	var args: Array = []
	var pend: Variant = KratorGalleryNav.pending_entry.get("args", [])
	if pend is Array:
		args.append_array(pend)
	args.append_array(Array(OS.get_cmdline_user_args()))
	for a_v: Variant in args:
		var a := str(a_v)
		if a.begins_with("--drawn-dir="):
			idx_dir = a.split("=", true, 1)[1].trim_suffix("/") + "/"
	drawn = true


func load_data() -> bool:
	if not super.load_data():
		return false
	_sync_theodiga_frame()
	return true


## a place's drawn point in the sphere's frame (the drawn bake's table), or (INF, INF) when the bake has none
func drawn_point(id: String) -> Vector2:
	var tw: Variant = idx.get("towns")
	if not (tw is Dictionary) or not (tw as Dictionary).has(id):
		return Vector2(INF, INF)
	var v: Array = (tw as Dictionary)[id]
	return Vector2(float(v[0]), float(v[1]))


## the sphere's frame (the bake's, towns.json's) to the scene's: metres from px 960,1540 to metres from Erehwon's seat
func sphere_to_scene(x: float, z: float) -> Vector2:
	return Vector2(x - off.x, z - off.y)


func scene_to_sphere(x: float, z: float) -> Vector2:
	return Vector2(x + off.x, z + off.y)


func local_to_scene(p: Vector3) -> Vector3:
	return Vector3(p.x + origin.x, p.y, p.z + origin.y)


func scene_to_local(p: Vector3) -> Vector3:
	return Vector3(p.x - origin.x, p.y, p.z - origin.y)


## the ground under a local-frame point
func local_h(x: float, z: float) -> float:
	return height_at(x + origin.x, z + origin.y)


## move the local frame's zero to (a snapped) scene point; the anchor follows. Returns the delta every local-frame node must
## be moved by (the walker, the camera, the scene's local roots): new local = old local + delta
func rebase_to(scene_x: float, scene_z: float) -> Vector3:
	var was := origin
	origin = Vector2(roundf(scene_x / SNAP) * SNAP, roundf(scene_z / SNAP) * SNAP)
	if anchor != null:
		anchor.position = Vector3(-origin.x, 0.0, -origin.y)
	var delta := Vector3(was.x - origin.x, 0.0, was.y - origin.y)
	if delta != Vector3.ZERO:
		rebases += 1
		stats["rebases"] = rebases
		rebased.emit(delta)
	return delta


## the rebase rule: the eye (local frame) more than REBASE from zero on either axis brings the origin to it. Returns the delta
## (zero when nothing moved)
func maybe_rebase(local_eye: Vector3) -> Vector3:
	if absf(local_eye.x) > REBASE or absf(local_eye.z) > REBASE:
		return rebase_to(local_eye.x + origin.x, local_eye.z + origin.y)
	return Vector3.ZERO


## ABORA'S GULLIES (the owner, 2026-12-08: "the terrain when the camera is on Mt Abora to have gullies similar to the far
## shots ... when you are actually standing on it"). The drawn bake holds Abora as a smooth cone; the valley walls' gullies are
## in their bake. These cut them into the ground itself, so the walker, the grass and the plants follow them: three sets of
## gullies running down from the rim (about 48, 120 and 300 round the mountain: 190, 75 and 30 m apart at mid-flank, 15, 5 and
## 1.5 m deep), each a V on its line and meandering. They are read on a circle about the centre (its radius in noise cells the
## count round the mountain) drifting slowly outward (the gully's length), so nothing seams where the angle wraps. None in the
## crater; they deepen down the flank and fade out on the plain. A level too coarse to hold a set leaves it out (no aliasing)
var carve_c := Vector2(INF, INF)      # Abora's centre, scene frame (xanadu_open.gd sets it with the forest's thinning)
var carve_r := 0.0                    # its flank's reach, metres (0: no cut)
const GULLY_N: Array[float] = [24.0, 60.0, 150.0]       # noise cells round the mountain (two gully lines a cell)
const GULLY_LEN: Array[float] = [650.0, 240.0, 90.0]    # metres outward a cell
const GULLY_STEEP := 0.055                                # the deepest a gully cuts, as a share of the spacing (gentle walls: the sward stays on them)
const GULLY_D: Array[float] = [15.0, 5.0, 1.5]          # depth, metres (es_ground.gdshader gully() keeps these in step)


## OPAL VALLEY'S BASINS (xanadu/xa_opal_sites.gd: the upper bed's tarns, the lower bed's canyon pools, the cataract's plunge
## pool). The drawn ground holds no closed hollows at the valley's scale, so each basin is dug: a bowl `depth` under its water
## `level` out to `r`, a bank rising BASIN_BANK a metre beyond it until it meets the ground. The level is the lowest ground round
## its rim (add_basin's caller reads it), so the water never runs over the bank; the laguna drawn at it fills the bowl
const BASIN_BANK := 0.45
var basins: Array = []                # {c: Vector2, r, level, depth, out (the bank's reach), wall (a pit's: held, the bank's reach)}


const BASIN_BIN := 256.0
var _basin_bins := {}                 # Vector2i (BASIN_BIN cells) -> Array of basins reaching it: every sample walked every
                                      # basin, and the Great Cataract's broad reach (100 bowls) more than doubled the ground's bake


## `wall`: a pit dug into a slope (the Labyrinth's tarn, whose north side is cut 250 m deep into the foot of a cliff). Its bank ends at
## `reach` under ground that stands far over it, a plumb ring that no grid can draw but as teeth; with a wall the bank steepens past
## PIT_FOOT, and climbs PIT_LEAN more a metre out until it meets the ground, wandering in plan (buttresses and bays) as the steps' do
func add_basin(c: Vector2, r: float, level: float, depth: float, reach: float, wall: float = 0.0) -> void:
	var B := {"c": c, "r": r, "level": level, "depth": depth, "out": r + reach}
	if wall > reach:
		B["wall"] = true
		B["held"] = r + reach                      # what tools/xanadu_stands.gd holds of the bake's ground: the wall takes any
		B["out"] = r + wall
	basins.append(B)
	var o: float = B["out"]
	for bj in range(floori((c.y - o) / BASIN_BIN), floori((c.y + o) / BASIN_BIN) + 1):
		for bi in range(floori((c.x - o) / BASIN_BIN), floori((c.x + o) / BASIN_BIN) + 1):
			var k := Vector2i(bi, bj)
			if not _basin_bins.has(k):
				_basin_bins[k] = []
			(_basin_bins[k] as Array).append(B)
	_invalidate_box(c.x - o, c.y - o, c.x + o, c.y + o)


const PIT_FOOT := 26.0                 # a pit's shore, on the plain bank, before its wall begins
const PIT_TURN := 46.0                 # the metres over which the bank turns up into the wall
const PIT_LEAN := 2.7                  # the wall's climb over the bank's own, metres a metre
const PIT_ROUGH := 14.0                # its wander in plan, metres


## the dug bowl's height at a point (INF beyond its bank)
static func basin_h(B: Dictionary, x: float, z: float) -> float:
	var d := Vector2(x, z).distance_to(B["c"])
	if d >= float(B["out"]):
		return INF
	var r: float = B["r"]
	if d < r:
		var q := d / r
		return float(B["level"]) - float(B["depth"]) * (1.0 - q * q)
	var s := d - r
	if B.has("wall") and s > PIT_FOOT:
		s += PIT_ROUGH * smoothstep(PIT_FOOT, PIT_FOOT + 40.0, s) * (2.0 * vnoise(x / 70.0, z / 70.0, 821) - 1.0 + 0.45 * (2.0 * vnoise(x / 22.0, z / 22.0, 822) - 1.0))
		var t := maxf(s - PIT_FOOT, 0.0)
		var e := minf(t, PIT_TURN)
		return float(B["level"]) + BASIN_BANK * s + PIT_LEAN * (e * e / (2.0 * PIT_TURN) + t - e)
	return float(B["level"]) + BASIN_BANK * s


## THE CATARACT'S STEP (xa_opal_sites.gd): the drawn bed falls gently where the Opal Valley meets the rift, so its fall is cut:
## from the lip line down-valley the floor is held `depth` under the lip (the fall's face within two metres, its plunge hollow
## `pool` deeper still against the face and shoaling over `pool_run`), the floor flat until the bed's own ground falls under it,
## eased back to the bed over the last 40% of `run`; `half` metres either side of the line, the gorge's walls over the outer 30%
## `flank_k`: the walls' lean, metres out a metre down (1.6 for Opal's gorge; the Great Cataract's cauldron stands near sheer).
## `rough`: the walls' and the face's wander in plan, metres (buttresses and bays, two octaves of the ground's value noise, at
## 70 m and 22 m along the rim; 0 a ruled wall, which a near-sheer cut 260 m high read as a sheet). The face holds still
## within 40 m of the lip's line, where the fall leaves it
var steps: Array = []                 # {lip: Vector2, lip_h, d: Vector2 (down-valley), half, depth, pool, pool_run, run, flank_k}


func add_step(lip: Vector2, lip_h: float, d: Vector2, half: float, depth: float, pool: float, pool_run: float, run: float, flank_k: float = 1.6, rough: float = 0.0) -> void:
	steps.append({"lip": lip, "lip_h": lip_h, "d": d.normalized(), "half": half, "depth": depth, "pool": pool, "pool_run": pool_run, "run": run, "flank_k": flank_k, "rough": rough})
	var r := run + half + depth * 1.6
	_invalidate_box(lip.x - r, lip.y - r, lip.x + r, lip.y + r)


## how far from its lip a step reaches, each way
static func step_far(S: Dictionary) -> float:
	return float(S["run"]) + float(S["half"]) + float(S["depth"]) * float(S.get("flank_k", 1.6)) + float(S.get("rough", 0.0)) * 1.5 + 10.0


static func step_h(S: Dictionary, x: float, z: float, h: float) -> float:
	var p := Vector2(x, z) - (S["lip"] as Vector2)
	# far from the cut (its run, its half and flanks, the walls' roughness): nothing (the noise below ran for every sample)
	var far := step_far(S)
	if absf(p.x) > far or absf(p.y) > far:
		return h
	var d: Vector2 = S["d"]
	var a := p.dot(d)
	var cs := p.dot(Vector2(-d.y, d.x))
	var rough := float(S.get("rough", 0.0))
	if rough > 0.0:
		# the face wanders along the rim (cs), the walls along the gorge (a); each side's wall its own field
		var fw := rough * smoothstep(40.0, 90.0, absf(cs))
		a += fw * (2.0 * vnoise(cs / 70.0, 3.1, 811) - 1.0 + 0.45 * (2.0 * vnoise(cs / 22.0, 7.7, 812) - 1.0))
		cs += rough * (2.0 * vnoise(a / 70.0, signf(cs) * 5.3, 813) - 1.0 + 0.45 * (2.0 * vnoise(a / 22.0, signf(cs) * 9.1, 814) - 1.0))
	var run: float = S["run"]
	if a <= -2.0 or a >= run:
		return h
	var half: float = S["half"]
	var c := absf(cs)
	# the gorge's flanks lean back at about 1 in 1.6 from its floor's edge (a box cut's walls read as a trench, not a gorge)
	var flank := float(S["depth"]) * float(S.get("flank_k", 1.6))
	if c >= half + flank:
		return h
	var target := float(S["lip_h"]) - float(S["depth"]) - float(S["pool"]) * (1.0 - smoothstep(4.0, float(S["pool_run"]), a))
	var k := smoothstep(-2.0, 2.0, a) * (1.0 - smoothstep(run * 0.6, run, a))
	var side := clampf((c - half) / flank, 0.0, 1.0)
	return lerpf(h, minf(h, target + side * (h - target)), k)


## THE SCARP (xanadu/xa_oidong_sites.gd: the Oidong table's edge at the Great Cataract). The drawn bake left the table's edge a
## smooth slope (about 0.6 from the table's lip down to the plain); a scarp makes it a cliff along the table's own edge: the
## ground under `c0` (the lip's height) that the plain reaches (`mask`: a flood over the slope from the plain, so a hollow on the
## table is left alone) drops `drop` there, the slope below it eased from c0 - drop down to `c1` (the plain), where it meets the
## ground again: h' = c1 + (h - c1) (c0 - drop - c1) / (c0 - c1). Its height fades from `r0` to `r1` round `ctr`, so the cliff
## lowers into the slope at its ends. {box: Rect2, cell, nx, nz, mask: PackedByteArray, c0, c1, drop, ctr: Vector2, r0, r1}
## SHAPES: a place's own ground laid into the drawn ground: a grid in the place's frame (ax, az: its axes in the scene frame,
## unit; origin c), each node a target height and a weight (1 inside the place, eased to 0 round it), cut and filled. Strongbow's
## bay on the Oidong scarp's spur (xanadu/xa_strongbow_mount.gd: the design's bay, its podium's floor, its lip's yard).
## Laid after the scarps and steps (the cliff it is cut into is theirs), before the basins and rivers
var shapes: Array = []                # {c, ax, az, gx0, gz0, cell, nx, nz, H, W, box, x0, x1, z0, z1}


func add_shape(R: Dictionary) -> Dictionary:
	return _lay(R, shapes)


## LANDS: shapes laid before the scarps, so a cliff is cut into them as into the drawn ground (xanadu/xa_oidong_sites.gd: the
## table brought out to Strongbow's line, the Great Cataract on its edge)
var lands: Array = []


func add_land(R: Dictionary) -> Dictionary:
	return _lay(R, lands)


func _lay(R: Dictionary, onto: Array) -> Dictionary:
	var c: Vector2 = R["c"]
	var ax: Vector2 = R["ax"]
	var az: Vector2 = R["az"]
	var gx1 := float(R["gx0"]) + float(R["cell"]) * float(int(R["nx"]) - 1)
	var gz1 := float(R["gz0"]) + float(R["cell"]) * float(int(R["nz"]) - 1)
	var bx := Rect2(c, Vector2.ZERO)
	for sx: float in [float(R["gx0"]), gx1]:
		for sz: float in [float(R["gz0"]), gz1]:
			bx = bx.expand(c + ax * sx + az * sz)
	R["box"] = bx
	R["humps"] = land_shape != null and land_shape.open and land_shape.soft(("land:" if is_same(onto, lands) else "shape:") + str(R.get("id", "")))
	onto.append(R)
	_invalidate_box_all(bx.position.x, bx.position.y, bx.end.x, bx.end.y)
	return R


## the ground at (x, z) given h (pure: the chunk workers call it): lerp(h, target, weight), both bilinear on the shape's grid
static func shape_h(R: Dictionary, x: float, z: float, h: float) -> float:
	if not (R["box"] as Rect2).has_point(Vector2(x, z)):
		return h
	var p := Vector2(x, z) - (R["c"] as Vector2)
	var cell: float = R["cell"]
	var fx := (p.dot(R["ax"]) - float(R["gx0"])) / cell
	var fz := (p.dot(R["az"]) - float(R["gz0"])) / cell
	var nx: int = R["nx"]
	var nz: int = R["nz"]
	if fx < 0.0 or fz < 0.0 or fx > float(nx - 1) or fz > float(nz - 1):
		return h
	var i := mini(int(fx), nx - 2)
	var j := mini(int(fz), nz - 2)
	var tx := fx - float(i)
	var tz := fz - float(j)
	var W: PackedFloat32Array = R["W"]
	var k := j * nx + i
	var w := lerpf(lerpf(W[k], W[k + 1], tx), lerpf(W[k + nx], W[k + nx + 1], tx), tz)
	if w <= 0.0:
		return h
	var H: PackedFloat32Array = R["H"]
	var t := lerpf(lerpf(H[k], H[k + 1], tx), lerpf(H[k + nx], H[k + nx + 1], tx), tz)
	return lerpf(h, t, w)


## how far it covers the land's own ground at a place, 0 to 1
static func shape_w(R: Dictionary, x: float, z: float) -> float:
	var p := Vector2(x, z) - (R["c"] as Vector2)
	var fx := (p.dot(R["ax"]) - float(R["gx0"])) / float(R["cell"])
	var fz := (p.dot(R["az"]) - float(R["gz0"])) / float(R["cell"])
	var nx: int = R["nx"]
	var nz: int = R["nz"]
	if fx < 0.0 or fz < 0.0 or fx > float(nx - 1) or fz > float(nz - 1):
		return 0.0
	var i := mini(int(fx), nx - 2)
	var j := mini(int(fz), nz - 2)
	var W: PackedFloat32Array = R["W"]
	var k := j * nx + i
	return lerpf(lerpf(W[k], W[k + 1], fx - i), lerpf(W[k + nx], W[k + nx + 1], fx - i), fz - j)


var scarps: Array = []


func add_scarp(S: Dictionary) -> void:
	scarps.append(S)
	var b: Rect2 = S["box"]
	_invalidate_box(b.position.x, b.position.y, b.end.x, b.end.y)


static func scarp_h(S: Dictionary, x: float, z: float, h: float) -> float:
	var c0: float = S["c0"]
	var c1: float = S["c1"]
	if h <= c1 or (h >= c0 and not S.has("trim")):
		return h
	var b: Rect2 = S["box"]
	if not b.has_point(Vector2(x, z)):
		return h
	var cell: float = S["cell"]
	var i := clampi(int((x - b.position.x) / cell), 0, int(S["nx"]) - 1)
	var j := clampi(int((z - b.position.y) / cell), 0, int(S["nz"]) - 1)
	if (S["mask"] as PackedByteArray)[j * int(S["nx"]) + i] == 0:
		return h
	# the table over c0 is cut only in the trim (the mask holds its cells: their H was set under c0 before the flood)
	if h >= c0:
		if not scarp_trim(S, Vector2(x, z)):
			return h
		h = c0 - 0.5
	var w := scarp_w(S, Vector2(x, z))
	if w <= 0.0:
		return h
	var drop := float(S["drop"]) * w
	return c1 + (h - c1) * (c0 - drop - c1) / (c0 - c1)


## whether p lies in a scarp's trim: the table cut back to its cliff's line there ("trim": [a0, k, c_max, side, c_start, slant,
## c_min], about the fall, "fall": its lip, "fall_dir": its way): on the side `side` of the fall's axis, from c_min to c_max across
## (c_max drawing in by `slant` a metre out), from a0 + k (c - c_start)+ (+ a ragged 30 m) out along it; k < 0
## slants the cliff back behind the lip, an amphitheatre opening toward the plain). The Great Cataract's south
## spur ran ~1 km out before the lip and hid the curtain from the lake's shore (the owner, 2026-12-09: "trim the cliff that
## sticks out so the waterfall can be seen better from the south")
static func scarp_trim(S: Dictionary, p: Vector2) -> bool:
	var T: Array = S["trim"]
	var v := p - (S["fall"] as Vector2)
	var dd: Vector2 = S["fall_dir"]
	var c := v.dot(Vector2(-dd.y, dd.x)) * float(T[3])
	var a := v.dot(dd)
	if c < float(T[6]) or c > float(T[2]) - float(T[5]) * maxf(a, 0.0):
		return false
	var line := float(T[0]) + float(T[1]) * maxf(c - float(T[4]), 0.0) + 30.0 * (vnoise(c / 60.0, 2.3, 931) - 0.5) + 14.0 * (vnoise(c / 17.0, 5.1, 932) - 0.5)
	return a > line


## a scarp's weight at p: full within r0 of its centre, none past r1; with "dir" (a scarp falling to a shore, a1 out), the
## distance is taken across dir only, so the plain under the cliff stays eased all the way out to a1, fading by the box's edge
static func scarp_w(S: Dictionary, p: Vector2) -> float:
	var v := p - (S["ctr"] as Vector2)
	if not S.has("a1"):
		return 1.0 - smoothstep(float(S["r0"]), float(S["r1"]), v.length())
	var dd: Vector2 = S["dir"]
	var a := v.dot(dd)
	var c := absf(v.dot(Vector2(-dd.y, dd.x)))
	var a1: float = S["a1"]
	return (1.0 - smoothstep(float(S["r0"]), float(S["r1"]), c)) * (1.0 - smoothstep(a1, a1 + 300.0, a))


func set_carve(c: Vector2, r: float) -> void:
	carve_c = c
	carve_r = r
	if r > 0.0:
		_invalidate_box(c.x - r * 1.4, c.y - r * 1.4, c.x + r * 1.4, c.y + r * 1.4)


## THE LAKE TOWNS' GROUND (xsphere/xs_lake_mount.gd's town cut): round each lake town fitted to this ground, the page's own
## ground (its benches and terraces under the houses), eased into this one past its lots and ways. Set once, before the towns
## mount; read on the chunk workers (the records never change after)
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")
var town_cuts: Array = []:
	set(v):
		town_cuts = v
		_town_bins = _bin_town_cuts(v)
## the cuts by TOWN_BIN square (Vector2i -> Array of the records whose box meets it, in town_cuts' order: overlapping cuts
## apply in turn). Every height the ground gives passed all 94 cuts' boxes (12.6 us of height_at's 36, 2026-12-21: 40% of
## Erehwon City's 85 s build was its 878k height reads). Rebuilt whole with town_cuts (assigned, never edited in place: the
## chunk workers read one or the other)
var _town_bins: Dictionary = {}
const TOWN_BIN := 256.0
var town_keep_beds := true            # (the rivers test's negative turns it off: the cuts then lie over the beds)


## THE TWINS' MOUNTAIN RELIEF (xanadu/xa_twins.gd: the Catch-Bowl region's relief, catch_bowl_relief.gd, carried through the world
## map): its offset is the first carve, so the basins, rivers, trails and town cuts cut what the range makes. Set once, before the
## first chunks; read on the chunk workers (its arrays never change after build)
var twins: RefCounted = null:
	set(v):
		twins = v
		_twins_box = (v.get("box") as Rect2) if (v != null and v.get("box") is Rect2) else Rect2()
var _twins_box := Rect2()


func set_twins(t: RefCounted) -> void:
	twins = t
	if t != null:
		var b: Rect2 = t.get("box")
		_invalidate_box_all(b.position.x, b.position.y, b.end.x, b.end.y)


func set_town_cuts(recs: Array) -> void:
	town_cuts = recs
	for r_v: Variant in recs:
		var b: Rect2 = (r_v as Dictionary)["box"]
		_invalidate_box_all(b.position.x, b.position.y, b.end.x, b.end.y)


func _town_cut_h(x: float, z: float, h: float) -> float:
	var L: Variant = _town_bins.get(Vector2i(floori(x / TOWN_BIN), floori(z / TOWN_BIN)))
	if L == null:
		return h
	for r_v: Variant in (L as Array):
		var r: Dictionary = r_v
		if (r["box"] as Rect2).has_point(Vector2(x, z)):
			h = XsLakeMount.cut_h(r, x, z, h)
	return h


static func _bin_town_cuts(recs: Array) -> Dictionary:
	var bins := {}
	for r_v: Variant in recs:
		var b: Rect2 = (r_v as Dictionary)["box"]
		for bi in range(floori(b.position.x / TOWN_BIN), floori(b.end.x / TOWN_BIN) + 1):
			for bj in range(floori(b.position.y / TOWN_BIN), floori(b.end.y / TOWN_BIN) + 1):
				var k := Vector2i(bi, bj)
				if not bins.has(k):
					bins[k] = []
				(bins[k] as Array).append(r_v)
	return bins

func _carve_box(x0: float, z0: float, x1: float, z1: float) -> bool:
	if KRoadGrade.hits(road_grade, x0, z0, x1, z1) or KRoadGrade.hits(trail_bench, x0, z0, x1, z1):
		return true
	if twins != null:
		var twb: Rect2 = twins.get("box")
		if x1 > twb.position.x and x0 < twb.end.x and z1 > twb.position.y and z0 < twb.end.y:
			return true
	if riv_on and x1 > riv_box.position.x and x0 < riv_box.end.x and z1 > riv_box.position.y and z0 < riv_box.end.y:
		if _riv_cells(x0, z0, x1, z1):
			return true
	if not dam.is_empty():
		var db: Rect2 = dam["box"]
		if x1 > db.position.x and x0 < db.end.x and z1 > db.position.y and z0 < db.end.y:
			return true
	var TR: Dictionary = terrace
	if not TR.is_empty():
		var tb: Rect2 = TR["box"]
		if x1 > tb.position.x and x0 < tb.end.x and z1 > tb.position.y and z0 < tb.end.y:
			return true
	for r_v: Variant in town_cuts:
		var cb: Rect2 = (r_v as Dictionary)["box"]
		if x1 > cb.position.x and x0 < cb.end.x and z1 > cb.position.y and z0 < cb.end.y:
			return true
	if trail_n > 0 and x1 > trail_box.position.x and x0 < trail_box.end.x and z1 > trail_box.position.y and z0 < trail_box.end.y:
		return true
	for La: Dictionary in lands:
		if (La["box"] as Rect2).intersects(Rect2(x0, z0, x1 - x0, z1 - z0)):
			return true
	for Sc: Dictionary in scarps:
		var sb: Rect2 = Sc["box"]
		if x1 > sb.position.x and x0 < sb.end.x and z1 > sb.position.y and z0 < sb.end.y:
			return true
	# (left out until 2026-12-24: a chunk only a shape touched was drawn uncut, while height_at gave the shape's ground)
	for R: Dictionary in shapes:
		if (R["box"] as Rect2).intersects(Rect2(x0, z0, x1 - x0, z1 - z0)):
			return true
	for S: Dictionary in steps:
		var sl: Vector2 = S["lip"]
		var sr := step_far(S)
		if x1 > sl.x - sr and x0 < sl.x + sr and z1 > sl.y - sr and z0 < sl.y + sr:
			return true
	for B: Dictionary in basins:
		var c: Vector2 = B["c"]
		var o: float = B["out"]
		if x1 > c.x - o and x0 < c.x + o and z1 > c.y - o and z0 < c.y + o:
			return true
	if fill_on and x1 > float(fill_box[0]) and x0 < float(fill_box[2]) and z1 > float(fill_box[1]) and z0 < float(fill_box[3]):
		return true
	for K: Dictionary in lake_carves:
		var kb: Rect2 = K["bb"]
		if x1 > kb.position.x and x0 < kb.end.x and z1 > kb.position.y and z0 < kb.end.y:
			return true
	if carve_r <= 0.0:
		return false
	var rr := carve_r * 1.35
	return x1 > carve_c.x - rr and x0 < carve_c.x + rr and z1 > carve_c.y - rr and z0 < carve_c.y + rr


## the carves in order, then the lake towns' cut LAST (xs01, 2026-12-08: dam, steps, basins, fill, lakes, rivers, gully, trail,
## then the town cut), so a town's page ground lies over every one of them and eases into what they made at its rim
func _carve_h(x: float, z: float, h: float, lv: int) -> float:
	var g := _carve_h_towns(x, z, h, lv)
	# the road grade (eh_region_ground.gd, krator/kroad_grade.gd) on the town's ground
	if not road_grade.is_empty():
		g = KRoadGrade.apply(road_grade, x, z, g)
	# and the long trails' benches on all of it, last
	if lv <= TRAIL_LV and not trail_bench.is_empty():
		var e := KRoadGrade.eval(trail_bench, x, z, g)
		if e.x > 0.0:
			g = lerpf(g, e.y, e.x * _off_bed(x, z))
	return g


## the long trails' ledges are the cuts that end with a ring (TRAIL_LV: the next one is too coarse to hold them)
func _cuts_end(lv: int, x0: float, z0: float, x1: float, z1: float) -> bool:
	if lv != TRAIL_LV:
		return false
	return KRoadGrade.hits(trail_bench, x0, z0, x1, z1) or trail_n > 0 and trail_box.intersects(Rect2(x0, z0, x1 - x0, z1 - z0))


func _cut_ends_at(x: float, z: float) -> bool:
	return KRoadGrade.eval(trail_bench, x, z, 0.0).x > 0.0 or trail_n > 0 and trail_near(x, z).x < BENCH_OUT


## THE LONG TRAILS' BENCHES (krator/trail_bench.gd, xanadu_open.gd _bench_trails): the ledges the trails between the towns lie on, laid after every
## cut: the bake, which benched the land for them until 2026-12-27, knows none of the cuts, and a trail hung up to 224 m over its ground where one
## had taken it. A record like the road grade's, set once and whole: the chunk workers read it. {}: none
const BENCH_BED := 6.0                # metres past a river's bed and lower banks (river_in_bed) over which a bench comes in: it moves no bed
var trail_bench: Dictionary = {}


func set_trail_bench(R: Dictionary) -> void:
	var old: Dictionary = trail_bench
	trail_bench = R
	for B: Dictionary in [old, R]:
		if not B.is_empty():
			var bx: Rect2 = B["box"]
			_invalidate_box(bx.position.x, bx.position.y, bx.end.x, bx.end.y)


## how much of a bench a place takes: 0 on a river's bed and its lower banks, 1 from BENCH_BED metres past them (pure)
func _off_bed(x: float, z: float) -> float:
	var lst: Variant = riv_grid.get(floori(x / RIV_CELL) * 65536 + floori(z / RIV_CELL)) if riv_on else null
	if lst == null:
		return 1.0
	var off_ := BENCH_BED
	for si in (lst as PackedInt32Array):
		var o := si * RIV_STRIDE
		var a := Vector2(riv_seg[o], riv_seg[o + 1])
		var d := Vector2(riv_seg[o + 2], riv_seg[o + 3]) - a
		var q := Vector2(x, z) - a
		q -= d * clampf(q.dot(d) / maxf(d.length_squared(), 1e-6), 0.0, 1.0)
		off_ = minf(off_, q.length() - maxf(RIV_BED_KEEP, riv_seg[o + 7] + RIV_BED_KEEP - RIV_HALF))
	return maxf(off_, 0.0) / BENCH_BED


func _carve_h_towns(x: float, z: float, h: float, lv: int) -> float:
	var v := _carve_h_world(x, z, h, lv)
	if town_cuts.is_empty():
		return v
	var t := _town_cut_h(x, z, v)
	# the rivers run through a town's ground: where its page's ground lies over a river's bed (the page's own was fitted to the
	# ground before carve_rivers cut it) the channel is cut again (its bed and its banks at their grade), never filled. A town
	# cut laid over the beds left xd.river.0 climbing 1.97 m by Lake Erehwon, xd.river.9 0.73 m, xd.river.7 90% channelled
	if riv_on and town_keep_beds and t != v:
		# the bed itself and its lower bank (within RIV_BED_KEEP of a river's line) is the world's, raised or dug (a cut's pit there left xd.river.9
		# climbing 0.73 m out of it); its banks are cut through the town's ground at their grade, never filled
		if river_in_bed(x, z):
			return v
		t = minf(t, river_h(x, z, t))
	return t


## THE CUTS NEAR A POINT (2026-12-24, the load's time: nearly all of it is heights asked one by one, and each asked every land,
## scarp, step, shape and dug lake of the region in turn). [lands, scarps, steps, shapes, lake_carves] whose box meets the
## point's FEAT_BIN square, each in its own order; null where none does. Made again when a list has grown (they only grow)
const FEAT_BIN := 256.0
var _feat_bins := {}
var _feat_sig := Vector4i(-1, 0, 0, 0)      # the lists' sizes the bins were made from
var _feat_mx := Mutex.new()


func _feats_at(x: float, z: float) -> Variant:
	if _feat_sig != Vector4i(lands.size() + scarps.size() * 65536, steps.size(), shapes.size(), lake_carves.size()):
		_bin_feats()
	return _feat_bins.get(Vector2i(floori(x / FEAT_BIN), floori(z / FEAT_BIN)))


func _bin_feats() -> void:
	_feat_mx.lock()
	var sig := Vector4i(lands.size() + scarps.size() * 65536, steps.size(), shapes.size(), lake_carves.size())
	if _feat_sig != sig:
		var bins := {}
		var lists := [lands, scarps, steps, shapes, lake_carves]
		for k in lists.size():
			for F: Dictionary in (lists[k] as Array):
				var b: Rect2
				if k == 2:
					var far := step_far(F)
					b = Rect2((F["lip"] as Vector2) - Vector2(far, far), Vector2(far, far) * 2.0)
				else:
					b = F["bb"] if k == 4 else F["box"]
				b = b.grow(1.0)      # (a box's own test is in 32 bits)
				for bi in range(floori(b.position.x / FEAT_BIN), floori(b.end.x / FEAT_BIN) + 1):
					for bj in range(floori(b.position.y / FEAT_BIN), floori(b.end.y / FEAT_BIN) + 1):
						var c := Vector2i(bi, bj)
						if not bins.has(c):
							bins[c] = [[], [], [], [], []]
						((bins[c] as Array)[k] as Array).append(F)
		_feat_bins = bins
		_feat_sig = sig
	_feat_mx.unlock()


## a ground laid over the land's own (a station's, or a land), with the land's low humps on it again by as much as it covers them (krator/land_shape.gd)
func _laid_h(R: Dictionary, x: float, z: float, h: float, lv: int) -> float:
	var g := shape_h(R, x, z, h)
	return g if g == h or land_shape == null or not R.get("humps", false) else g + shape_w(R, x, z) * float(land_shape.low_at(self, x, z, g, lv))


## pre-river carves at (x, z) — shared by _carve_h_world() and _carve_rivers_now()'s dry height cache
func _carve_h_dry(x: float, z: float, h: float, lv: int = 0) -> float:
	if twins != null and x >= _twins_box.position.x and x <= _twins_box.end.x and z >= _twins_box.position.y and z <= _twins_box.end.y:
		h += float(twins.call("offset_at", x, z))
	var in_dam := not dam.is_empty() and (dam["box"] as Rect2).has_point(Vector2(x, z))
	var in_block := in_dam and _in_dam_block(x, z)      # (the block lies inside the box: set_dam)
	# (the basin's fill and Lake Theodiga's bowl stop at the dam's block: its gate on the height lifted the cut's walls where they
	# passed -566..-544, a 6 m/m step 250 m above the dam. Past the block's ends, in the dam's box, the fill is laid on the ground
	# before the dam's cut: laid after it, the cut easing out up the gorge passed through the gate and the fill stood 20 m up in
	# 10 m, 480 m above the block's upstream end)
	if fill_on and not in_block and in_dam:
		h = _filled(x, z, h, lv)
	if in_dam:
		h = dam_h(x, z, h)
	if not terrace.is_empty():
		h = terrace_h(x, z, h)
	var near: Variant = _feats_at(x, z)
	if near != null:
		for La: Dictionary in ((near as Array)[0] as Array):
			h = _laid_h(La, x, z, h, lv)
		for Sc: Dictionary in ((near as Array)[1] as Array):
			h = scarp_h(Sc, x, z, h)
		for S: Dictionary in ((near as Array)[2] as Array):
			h = step_h(S, x, z, h)
		for R: Dictionary in ((near as Array)[3] as Array):
			h = _laid_h(R, x, z, h, lv)
	if not basins.is_empty():
		var bl: Variant = _basin_bins.get(Vector2i(floori(x / BASIN_BIN), floori(z / BASIN_BIN)))
		if bl != null:
			for B: Dictionary in (bl as Array):
				h = minf(h, basin_h(B, x, z))
	if fill_on and not in_block and not in_dam:
		h = _filled(x, z, h, lv)
	# (not in the dam's block: the page's canyon and its plateau are the ground there, Lake Theodiga's water their reservoir)
	if near != null and not in_block:
		for K: Dictionary in ((near as Array)[4] as Array):
			h = lake_h(K, x, z, h)
	return h


func _carve_h_world(x: float, z: float, h: float, lv: int) -> float:
	h = _carve_h_dry(x, z, h, lv)
	var h_dry := h
	var cut := gully_cut(x - carve_c.x, z - carve_c.y, carve_r, LEVEL_CELLS[lv]) if carve_r > 0.0 else 0.0
	var h_riv := river_h(x, z, h) if riv_on else h
	# the gullies and the river's channel share one floor: the lower of the two, never the gully's cut again under the river's
	# (carve_rivers laid its beds on the ground with the gullies in; cut again under the bed and its banks, a bank 12 m out
	# fell up to 2 m under the bed where a gully ran beside the channel: xd.river.7 and 15 at 88% channelled)
	h = minf(h_riv, h_dry - cut)
	if trail_n > 0 and lv <= TRAIL_LV:
		var tn := trail_near(x, z)
		if tn.x < BENCH_OUT:
			# the trail's bench: level across its tread (cut into the slope above, built up below), the gullies eased out
			# where it crosses them, the slope's own ground again a few metres off
			var hb := lerpf(tn.y, minf(h_riv, h_dry - cut * smoothstep(4.0, 14.0, tn.x)), smoothstep(BENCH_HALF, BENCH_OUT, tn.x))
			# a river's bed (carve_rivers) under the bench keeps its channel: the trail fords it (at 1:20, where the corridor's
			# trails are first drawn, their benches filled the Āis Drāi's and others' channels where they ran beside them)
			return minf(hb, h_riv) if h_riv < h_dry - 0.3 else hb
	return h


## per-chunk pre-filtered carving: checks each carve layer's bounds ONCE per chunk instead of 4,489 times per chunk.
## Produces bit-identical heights to calling _carve_h() per vertex.
func _carve_chunk_heights(H: PackedFloat32Array, x0: float, z0: float, cell: float, nb: int, lv: int) -> void:
	var nx := nb - 2
	var bx0 := x0 - cell
	var bz0 := z0 - cell
	var bx1 := x0 + float(nx) * cell
	var bz1 := z0 + float(nx) * cell
	var has_twins := twins != null and bx1 >= _twins_box.position.x and bx0 <= _twins_box.end.x and bz1 >= _twins_box.position.y and bz0 <= _twins_box.end.y
	var tw_x0 := _twins_box.position.x
	var tw_z0 := _twins_box.position.y
	var tw_x1 := _twins_box.end.x
	var tw_z1 := _twins_box.end.y
	var dam_box := Rect2()
	var has_dam := false
	if not dam.is_empty():
		dam_box = dam["box"]
		has_dam = bx1 >= dam_box.position.x and bx0 <= dam_box.end.x and bz1 >= dam_box.position.y and bz0 <= dam_box.end.y
	var TR: Dictionary = terrace
	var has_terrace := false
	if not TR.is_empty():
		var tb: Rect2 = TR["box"]
		has_terrace = bx1 >= tb.position.x and bx0 <= tb.end.x and bz1 >= tb.position.y and bz0 <= tb.end.y
	var has_fill := fill_on and bx1 >= float(fill_box[0]) and bx0 <= float(fill_box[2]) and bz1 >= float(fill_box[1]) and bz0 <= float(fill_box[3])
	var has_feats_1_4 := false
	var has_lake_carves := false
	var chunk_rect := Rect2(bx0, bz0, bx1 - bx0, bz1 - bz0)
	for La: Dictionary in lands:
		if (La["box"] as Rect2).intersects(chunk_rect, true):
			has_feats_1_4 = true
			break
	if not has_feats_1_4:
		for Sc: Dictionary in scarps:
			if (Sc["box"] as Rect2).intersects(chunk_rect, true):
				has_feats_1_4 = true
				break
	if not has_feats_1_4:
		for S: Dictionary in steps:
			var sl: Vector2 = S["lip"]
			var sr := step_far(S)
			if bx1 >= sl.x - sr and bx0 <= sl.x + sr and bz1 >= sl.y - sr and bz0 <= sl.y + sr:
				has_feats_1_4 = true
				break
	if not has_feats_1_4:
		for R: Dictionary in shapes:
			if (R["box"] as Rect2).intersects(chunk_rect, true):
				has_feats_1_4 = true
				break
	for K: Dictionary in lake_carves:
		if (K["bb"] as Rect2).intersects(chunk_rect, true):
			has_lake_carves = true
			break
	var has_feats := has_feats_1_4 or has_lake_carves
	if has_feats and _feat_sig != Vector4i(lands.size() + scarps.size() * 65536, steps.size(), shapes.size(), lake_carves.size()):
		_bin_feats()
	var has_basins := false
	for B: Dictionary in basins:
		var bc: Vector2 = B["c"]
		var bo: float = B["out"]
		if bx1 >= bc.x - bo and bx0 <= bc.x + bo and bz1 >= bc.y - bo and bz0 <= bc.y + bo:
			has_basins = true
			break
	var has_carve := false
	if carve_r > 0.0:
		var rr := carve_r * 1.35
		has_carve = bx1 >= carve_c.x - rr and bx0 <= carve_c.x + rr and bz1 >= carve_c.y - rr and bz0 <= carve_c.y + rr
	var has_riv := riv_on and bx1 >= riv_box.position.x and bx0 <= riv_box.end.x and bz1 >= riv_box.position.y and bz0 <= riv_box.end.y and _riv_cells(bx0, bz0, bx1, bz1)
	var near_steps := false
	if has_riv and not steps.is_empty():
		for S: Dictionary in steps:
			var sl: Vector2 = S["lip"]
			if bx1 >= sl.x - 1500.0 and bx0 <= sl.x + 1500.0 and bz1 >= sl.y - 1500.0 and bz0 <= sl.y + 1500.0:
				near_steps = true
				break
	var has_trail := trail_n > 0 and lv <= TRAIL_LV and bx1 >= trail_box.position.x and bx0 <= trail_box.end.x and bz1 >= trail_box.position.y and bz0 <= trail_box.end.y
	var has_town := false
	for r_v: Variant in town_cuts:
		var cb: Rect2 = (r_v as Dictionary)["box"]
		if bx1 >= cb.position.x and bx0 <= cb.end.x and bz1 >= cb.position.y and bz0 <= cb.end.y:
			has_town = true
			break
	var has_road := not road_grade.is_empty() and KRoadGrade.hits(road_grade, bx0, bz0, bx1, bz1)
	if not (has_twins or has_dam or has_terrace or has_fill or has_feats or has_basins or has_carve or has_riv or has_trail or has_town or has_road):
		return
	var lv_cell: float = LEVEL_CELLS[lv]
	var fbins: Dictionary = _feat_bins
	for jj in range(-1, nx + 1):
		var z := z0 + jj * cell
		var rok := (jj + 1) * nb + 1
		for ii in range(-1, nx + 1):
			var x := x0 + ii * cell
			var h := H[rok + ii]
			if has_twins and x >= tw_x0 and x <= tw_x1 and z >= tw_z0 and z <= tw_z1:
				h += float(twins.call("offset_at", x, z))
			var in_dam := has_dam and dam_box.has_point(Vector2(x, z))
			var in_block := in_dam and _in_dam_block(x, z)
			if has_fill and not in_block and in_dam:
				h = _filled(x, z, h, lv)
			if in_dam:
				h = dam_h(x, z, h)
			if has_terrace:
				h = terrace_h(x, z, h)
			var near: Variant = null
			if has_feats:
				near = fbins.get(Vector2i(floori(x / FEAT_BIN), floori(z / FEAT_BIN)))
				if near != null and has_feats_1_4:
					for La: Dictionary in ((near as Array)[0] as Array):
						h = _laid_h(La, x, z, h, lv)
					for Sc: Dictionary in ((near as Array)[1] as Array):
						h = scarp_h(Sc, x, z, h)
					for S: Dictionary in ((near as Array)[2] as Array):
						h = step_h(S, x, z, h)
					for R: Dictionary in ((near as Array)[3] as Array):
						h = _laid_h(R, x, z, h, lv)
			if has_basins:
				var bl: Variant = _basin_bins.get(Vector2i(floori(x / BASIN_BIN), floori(z / BASIN_BIN)))
				if bl != null:
					for B: Dictionary in (bl as Array):
						h = minf(h, basin_h(B, x, z))
			if has_fill and not in_block and not in_dam:
				h = _filled(x, z, h, lv)
			if has_lake_carves and near != null and not in_block:
				for K: Dictionary in ((near as Array)[4] as Array):
					h = lake_h(K, x, z, h)
			var h_dry := h
			var cut := gully_cut(x - carve_c.x, z - carve_c.y, carve_r, lv_cell) if has_carve else 0.0
			var h_riv := _river_h_ex(x, z, h, near_steps) if has_riv else h
			h = minf(h_riv, h_dry - cut)
			if has_trail:
				var tn := trail_near(x, z)
				if tn.x < BENCH_OUT:
					var hb := lerpf(tn.y, minf(h_riv, h_dry - cut * smoothstep(4.0, 14.0, tn.x)), smoothstep(BENCH_HALF, BENCH_OUT, tn.x))
					h = minf(hb, h_riv) if h_riv < h_dry - 0.3 else hb
			if has_town:
				var t := _town_cut_h(x, z, h)
				if has_riv and town_keep_beds and t != h:
					if not river_in_bed(x, z):
						h = minf(t, _river_h_ex(x, z, t, near_steps))
				else:
					h = t
			if has_road:
				h = KRoadGrade.apply(road_grade, x, z, h)
			H[rok + ii] = h


## THE THEODIGA LAKES (the owner, 2026-12-08: "make the lake behind theodiga a smaller, third lake that's about 20m lower than
## Lake Erewhon; rework the shoreline of Lake Theodiga to get rid of the awkward straight channel and make it a river running from
## an even smaller 4th lake that's about 100m over lake theodiga"; the 4th lake "the area directly north of the east bench").
## The reservoir was a laguna at Lake Erehwon's level over a box: it flooded the Ālph's flat basin east of the lake (the bake's
## ground 7-12 m under Erehwon's level there) in one sheet, the rivers drawn straight across it. Now:
##   - the basin's floor is raised just over Erehwon's level at its west end, falling gently to Lake Theodiga, a valley about
##     the Ālph's line (theo_fill_h), so Erehwon holds its level and the Ālph leaves it as a river and falls 10 m to Theodiga;
##     the fill eases off inside Erehwon's water by a wavering margin (its shore follows the raised ground, not its rows' steps)
##   - Lake Theodiga (THEO_LEVEL) is dug as a bowl inside a wavering outline at the canyon's head (lake_h), its water running on
##     down the canyon to the dam's face (xanadu/xa_dam.gd: its laguna, the dam's sill at its level)
##   - the 4th lake is dug where the Ḍhom Ḍrāi (xd.river.6) comes down the valley north of the shelf east of the basin through
##     THEO_LEVEL + UPPER_OVER: a bowl upstream of that point (its sill), its laguna clipped at the sill, the river running on
##     from it to Theodiga
const THEO_LEVEL := -530.0            # Lake Theodiga, 10 m under Lake Erehwon (the owner, 2026-12-08: "10m lower than lake erewhon instead")
const ERE_LEVEL := -520.01
## the hand-placed points are in the 1:20 world (world_map.K, the owner 2026-12-08: "let's do things in 1:20"), carried from
## the 1:30 frame through the real ground (k30 drawn -> real -> k20 drawn: THEO_C was 6230, -120; FILL_FROM 4746, -1726)
const THEO_C := Vector2(8071.0, 629.0)
const THEO_A := 640.0                 # the outline's half-length along the Ālph (THEO_AX) and half-width
const THEO_B := 360.0
const THEO_DEPTH := 24.0
const SHORE_GRADE := 0.22
const SHORE_RUN := 50.0
const UPPER_RIVER := "xd.river.6"
const UPPER_OVER := 100.0
const UPPER_A := 200.0
const UPPER_B := 120.0
const UPPER_DEPTH := 9.0
const FILL_FROM := Vector2(5757.0, -1561.0)   # the Ālph's start in Lake Erehwon (the reservoir's west end)
const FILL_BOX := [5110.0, -2520.0, 10740.0, 2140.0]   # the 1:30 box [4350, -2500, 8000, 900] carried to 1:20 (to its x 8000: the Āis Drāi's floor east of Theodiga lay 10 m under its level)
const FILL_CELL := 16.0
var lake_carves: Array = []           # {c, ax, a, b, level, depth, seed, bb: Rect2}
var fill_on := false
var _fill_sd := PackedFloat32Array()  # metres to Erehwon's water (negative inside it) over fill_box, FILL_CELL cells
var _fill_n := Vector2i.ZERO
var _fill_places := PackedVector2Array()   # the recorded places (index.json "towns", scene frame) the fill keeps off
const FILL_PLACE := Vector2(150.0, 400.0)  # the fill fades out round a place between these (metres): it keeps its baked ground
var theo_c := THEO_C
var fill_from := FILL_FROM
var fill_box := [5110.0, -2520.0, 10740.0, 2140.0]
var theo_info := {}


static func theo_ax() -> Vector2:
	return (THEO_C - FILL_FROM).normalized()


func theo_axis() -> Vector2:
	return (theo_c - fill_from).normalized()


func _sync_theodiga_frame() -> void:
	theo_c = THEO_C
	fill_from = FILL_FROM
	fill_box = FILL_BOX.duplicate()
	var th: Variant = idx.get("theodiga")
	if not (th is Dictionary):
		return
	var td: Dictionary = th
	if td.get("theo_c") is Array and (td["theo_c"] as Array).size() >= 2:
		theo_c = Vector2(float(td["theo_c"][0]), float(td["theo_c"][1]))
	if td.get("fill_from") is Array and (td["fill_from"] as Array).size() >= 2:
		fill_from = Vector2(float(td["fill_from"][0]), float(td["fill_from"][1]))
	if td.get("fill_box") is Array and (td["fill_box"] as Array).size() >= 4:
		var fb: Array = td["fill_box"]
		fill_box = [float(fb[0]), float(fb[1]), float(fb[2]), float(fb[3])]


## the outline's radius factor at an angle (a lake's shore wavers: three harmonics)
static func _wob(ang: float, sd: float) -> float:
	return 1.0 + 0.12 * sin(2.0 * ang + sd) + 0.08 * sin(3.0 * ang + sd * 2.3) + 0.05 * sin(5.0 * ang + sd * 3.7)


## a dug lake: under its level inside its outline (a bowl), its shore rising at SHORE_GRADE outside it; only ever lowers
static func lake_h(K: Dictionary, x: float, z: float, h: float) -> float:
	var kb: Rect2 = K["bb"]
	if not kb.has_point(Vector2(x, z)):
		return h
	var p := Vector2(x, z) - (K["c"] as Vector2)
	var ax: Vector2 = K["ax"]
	var a: float = K["a"]
	var b: float = K["b"]
	var u := p.dot(ax) / a
	var v := p.dot(Vector2(-ax.y, ax.x)) / b
	var rr := sqrt(u * u + v * v)
	var q := rr / _wob(atan2(v, u), float(K["seed"]))
	var lvl: float = K["level"]
	if q < 1.0:
		return minf(h, lvl - float(K["depth"]) * (1.0 - q * q))
	# the shore: a beach at SHORE_GRADE for SHORE_RUN metres, then steep, so it meets the hills round it within a stone's throw
	# (at the beach's grade all the way out it shaved every hill to the carve's box, a square scar)
	var dist := (q - 1.0) * sqrt(a * b)
	return minf(h, lvl + minf(dist, SHORE_RUN) * SHORE_GRADE + maxf(dist - SHORE_RUN, 0.0) * 2.5)


func _add_lake_carve(c: Vector2, ax: Vector2, a: float, b: float, level: float, depth: float, seed: float) -> Dictionary:
	var R := maxf(a, b) * 1.3 + SHORE_RUN + 300.0 / 2.5
	var K := {"c": c, "ax": ax.normalized(), "a": a, "b": b, "level": level, "depth": depth, "seed": seed,
		"bb": Rect2(c.x - R, c.y - R, 2.0 * R, 2.0 * R)}
	lake_carves.append(K)
	_invalidate_box_all(c.x - R, c.y - R, c.x + R, c.y + R)
	return K


## the raised basin with the land's low humps on it again, by as much as it covers them (krator/land_shape.gd)
func _filled(x: float, z: float, h: float, lv: int) -> float:
	var f := _theo_fill(x, z, h)
	return f.x if f.y <= 0.0 or land_shape == null or not land_shape.open else f.x + f.y * float(land_shape.low_at(self, x, z, f.x, lv))


func theo_fill_h(x: float, z: float, h: float) -> float:
	return _theo_fill(x, z, h).x


## the basin raised over Erehwon's level (see THE THEODIGA LAKES): only ever raises, never inside a dug lake. And in y how far it is what one stands on
func _theo_fill(x: float, z: float, h: float) -> Vector2:
	var bx0 := float(fill_box[0])
	var bz0 := float(fill_box[1])
	var bx1 := float(fill_box[2])
	var bz1 := float(fill_box[3])
	if x <= bx0 or x >= bx1 or z <= bz0 or z >= bz1:
		return Vector2(h, 0.0)
	var e := minf(minf(x - bx0, bx1 - x), minf(z - bz0, bz1 - z))
	# the distance to Erehwon's water, wavered: the fill eases in over 40 m inside it to 80 m outside
	var i := clampi(int((x - bx0) / FILL_CELL), 0, _fill_n.x - 1)
	var j := clampi(int((z - bz0) / FILL_CELL), 0, _fill_n.y - 1)
	# the wavering edge only on the dry side: Erehwon's own water (sd <= 0) is never filled, so its shore stays the bake's and
	# the Ālph's source stays in it (the owner, 2026-12-08: "red alph origin does not lie appropriately in lake erehwon")
	var sd0 := _fill_sd[j * _fill_n.x + i]
	var sd := sd0 + (34.0 * sin(x * 0.0093 + z * 0.0061) + 22.0 * sin(x * 0.021 - z * 0.017 + 1.3)) * smoothstep(0.0, 120.0, sd0)
	var w := smoothstep(0.0, 180.0, e) * smoothstep(8.0, 110.0, sd) * smoothstep(-566.0, -544.0, h)
	if w <= 0.0:
		return Vector2(h, 0.0)
	for pl: Vector2 in _fill_places:
		w *= smoothstep(FILL_PLACE.x, FILL_PLACE.y, pl.distance_to(Vector2(x, z)))
	if w <= 0.0:
		return Vector2(h, 0.0)
	var ax := theo_axis()
	var L := (theo_c - fill_from).length()
	var p := Vector2(x, z) - fill_from
	var t := clampf(p.dot(ax) / L, 0.0, 1.0)
	var across := absf(p.dot(Vector2(-ax.y, ax.x)))
	var F := lerpf(ERE_LEVEL + 2.5, THEO_LEVEL + 3.0, t) + across * 0.035 + (sin(x * 0.011 + z * 0.007) * 0.6 + sin(x * 0.023 - z * 0.017) * 0.4) * 1.6
	# off the Ālph's line, beyond Theodiga (the Āis Drāi's floor to its east): a floor a little over Theodiga rising gently away
	# from it, not the axis' tilt (which would bury that valley tens of metres)
	F = minf(F, THEO_LEVEL + 3.0 + maxf(Vector2(x, z).distance_to(theo_c) - THEO_A, 0.0) * 0.012)
	return Vector2(h + maxf(F - h, 0.0) * w, w * smoothstep(0.0, 0.8, F - h))


## Erehwon's water over fill_box: a grid of its cells (lake_at is Erehwon's, the ground under its level), then the distance to
## its edge (a two-pass chamfer), signed: negative inside
func _fill_field() -> void:
	var bx0 := float(fill_box[0])
	var bz0 := float(fill_box[1])
	var bx1 := float(fill_box[2])
	var bz1 := float(fill_box[3])
	# the places the fill keeps off (at 1:20 the tea terraces lay inside its reach, raised 5 m off their recorded ground)
	_fill_places = PackedVector2Array()
	var tw: Dictionary = idx.get("towns", {})
	for v_v: Variant in tw.values():
		var v: Array = v_v
		var p := Vector2(float(v[0]) - off.x, float(v[1]) - off.y)
		if p.x > bx0 - FILL_PLACE.y and p.x < bx1 + FILL_PLACE.y and p.y > bz0 - FILL_PLACE.y and p.y < bz1 + FILL_PLACE.y:
			_fill_places.append(p)
	var nx := int(ceil((bx1 - bx0) / FILL_CELL))
	var nz := int(ceil((bz1 - bz0) / FILL_CELL))
	_fill_n = Vector2i(nx, nz)
	var inside := PackedByteArray()
	inside.resize(nx * nz)
	for j in nz:
		for i in nx:
			var x := bx0 + (i + 0.5) * FILL_CELL
			var z := bz0 + (j + 0.5) * FILL_CELL
			var L := lake_at(x, z)
			# Lake Erehwon's rows by their level, not their id (xd.lake.333 at 1:30, 478 at 1:20)
			inside[j * nx + i] = 1 if (not L.is_empty() and str(L["id"]).begins_with("xd.lake.") and absf(float(L["level"]) - ERE_LEVEL) < 0.1
				and height_at(x, z) < float(L["level"])) else 0
	var D := PackedFloat32Array()
	for pass_in: int in [1, 0]:
		D.resize(nx * nz)
		for k in nx * nz:
			D[k] = 0.0 if inside[k] == pass_in else 1e9
		var c1 := FILL_CELL
		var c2 := FILL_CELL * 1.4142
		for j in nz:
			for i in nx:
				var k := j * nx + i
				if i > 0: D[k] = minf(D[k], D[k - 1] + c1)
				if j > 0: D[k] = minf(D[k], D[k - nx] + c1)
				if i > 0 and j > 0: D[k] = minf(D[k], D[k - nx - 1] + c2)
				if i < nx - 1 and j > 0: D[k] = minf(D[k], D[k - nx + 1] + c2)
		for j in range(nz - 1, -1, -1):
			for i in range(nx - 1, -1, -1):
				var k := j * nx + i
				if i < nx - 1: D[k] = minf(D[k], D[k + 1] + c1)
				if j < nz - 1: D[k] = minf(D[k], D[k + nx] + c1)
				if i < nx - 1 and j < nz - 1: D[k] = minf(D[k], D[k + nx + 1] + c2)
				if i > 0 and j < nz - 1: D[k] = minf(D[k], D[k + nx - 1] + c2)
		if pass_in == 1:
			_fill_sd = D.duplicate()            # (from the water's cells) every cell's distance to the water
		else:
			for k in nx * nz:
				if inside[k] == 1:
					_fill_sd[k] = -D[k]          # (from the dry cells) inside the water: minus the distance to dry ground


## the lakes, the fill and the 4th lake's laguna (Theodiga's laguna is the dam's, clipped at its face: xanadu/xa_dam.gd; with no
## dam, `own_laguna` adds it here, unclipped). Call before the dam and before carve_rivers
func set_theodiga_lakes(own_laguna: bool) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	_sync_theodiga_frame()
	# the 4th lake's sill: where the Ḍhom Ḍrāi's ground (before any of this) comes down through its level
	var up := {}
	var target := THEO_LEVEL + UPPER_OVER
	for S_v: Variant in region_streams:
		if str((S_v as Dictionary)["id"]) != UPPER_RIVER:
			continue
		var pts: Array = (S_v as Dictionary)["pts"]
		for q in range(pts.size() - 4, 3, -1):
			var p := Vector2(float(pts[q][0]), float(pts[q][1]))
			if height_at(p.x, p.y) >= target:
				var dn := (Vector2(float(pts[q + 3][0]), float(pts[q + 3][1])) - Vector2(float(pts[q - 3][0]), float(pts[q - 3][1]))).normalized()
				up = {"sill": p, "dir": dn, "ground": height_at(p.x, p.y)}
				break
	_fill_field()
	fill_on = true
	_invalidate_box_all(float(fill_box[0]), float(fill_box[1]), float(fill_box[2]), float(fill_box[3]))
	var K := _add_lake_carve(theo_c, theo_axis(), THEO_A, THEO_B, THEO_LEVEL, THEO_DEPTH, 1.7)
	theo_info = {"theodiga": {"level": THEO_LEVEL, "c": theo_c, "a": THEO_A, "b": THEO_B}}
	if own_laguna:
		var tb := theodiga_box()
		add_laguna("xd.theodiga.lake", THEO_LEVEL, tb)
	if not up.is_empty():
		var sill: Vector2 = up["sill"]
		var dn: Vector2 = up["dir"]
		var c := sill - dn * UPPER_A * 0.82
		_add_lake_carve(c, dn, UPPER_A, UPPER_B, target, UPPER_DEPTH, 4.1)
		var R := maxf(UPPER_A, UPPER_B) * 1.35
		add_laguna("xd.theodiga.upper", target, [c.x - R, c.y - R, c.x + R, c.y + R], [sill, dn, 0.0])
		theo_info["upper"] = {"level": target, "c": c, "sill": sill, "ground_at_sill": up["ground"]}
	stats["theodiga_lakes_ms"] = Time.get_ticks_msec() - t0
	return theo_info


## Lake Theodiga's outline's box (its waver's reach)
func theodiga_box() -> Array:
	var R := maxf(THEO_A, THEO_B) * 1.3
	return [theo_c.x - R, theo_c.y - R, theo_c.x + R, theo_c.y + R]


## THE RIVERS' BEDS (the owner, 2026-12-08: "run audit on rivers to make sure they only run downhill and erode properly";
## tests/xanadu_rivers_test.gd). The drawn bake carves its rivers at 16 m cells, and the chunks add the fine rubble octave and the
## dam's, the cataract's and the sites' cuts after it, so a river's water (its ribbon rides the ground) climbed ~1 m over the
## rubble everywhere, and 48 m out of the dam's gorge below Theodiga (the dam's foot is 48 m under the drawn gorge's floor). Each
## drawn river is walked every RIV_STEP m from source to mouth: its bed lies RIV_SINK under the lowest ground RIV_SECT either side
## (a channel with two banks, also where it runs across a slope) and never above the lowest bed upstream of it (a running
## minimum: where the ground rises across its course it cuts through); in a lake or a pool (lake_at) its water is the level, and
## where a settlement's or the dam's own ground takes it (_site_at, _stream_cut) that ground is the bed it leaves from. The
## ground is held under the bed's flat (RIV_HALF either side) and banks rising at RIV_GRADE (the bake's BANK_GRADE) out to a
## reach that ends steep, so the cut joins the ground it leaves. Every height passes through it (_carve_h): the chunks, the
## collision, the sampler, the ribbons. --no-river-carve leaves the bake's beds alone
const RIV_STEP := 8.0
const RIV_SECT := 12.0
const RIV_SINK := 1.0
const RIV_HALF := 4.0
const RIV_GRADE := 0.45
const RIV_CELL := 128.0
const RIV_FADE := 60.0                 # the banks fade back to the ground over this, and RIV_FADE_K a metre of the bed's depth more
# THE LIPS LET DOWN (2026-12-23): a bed kept to its lowest so far runs level under rising ground and then drops all at once at
# the next dip, a straight edge across the channel. Each lip is cut back upstream at RIV_RAMP, or 1.5 times the reach's own fall
# where that is steeper (a steep reach keeps its slope, only its stairs go), never more than RIV_RAMP_CUT a walk
const RIV_RAMP := 0.05
const RIV_RAMP_CUT := 2.0
const RIV_RAMP_RUN := 40.0             # the reach's own fall is taken over this either side
const RIV_RAMP_SUB := 3                # the pieces a graded knot's segment is laid in
const RIV_FADE_K := 1.7                # (a flat 60 stood 3 m/m steps on the dam canyon's walls, over the 58 m slot below it)
const RIV_FADE_DENOM := 1.0 / RIV_GRADE + RIV_FADE_K
## A RIVER'S OWN WIDTH AND CURRENT (the owner, 2026-12-14: "the alph ought to be wider with a stronger flow, including through the
## breach at theodiga"). The drawn bake gives every river w 6 m; a river named here takes its own water width `w` (its ribbon, and
## the bed's flat: half of it, never under RIV_HALF) and `flow`, its current over the ribbon's own (the water's speed, its foam).
## river_profiles() writes them onto region_streams before the beds are walked
const RIVER_PROFILE := {
	"xd.river.0": {"w": 30.0, "flow": 2.4},     # the Ālph: from Lake Erehwon past Theodiga and through the dam's breach
	"xa.river.r070": {"flow": 2.4},             # the real ground's Ālph: its baked bed (35 m) kept, its current raised
}
const RIV_STRIDE := 8                  # riv_seg floats a segment
const RIV_PRE_STRIDE := 12             # _riv_pre floats a segment: ax, az, dx, dz, ll_safe, ha, hb, reach, reach2, half, g, fade
## THE EXPANSIONS' RIVERS (2026-12-22): the SE's and the west's own bakes give their rivers other ids, so they had no bed, width
## or rapids and lay on the slopes as flat ribbons. They take all three; not the ends' walk (_connect_rivers): their bakes cut
## them at tile edges, and a walk from each cut end would dig a pond there. --no-expansion-beds: as they were
const EXPANSION_RIVERS := ["gxse.river.", "gxw.river."]
static func has_bed(id: String) -> bool:
	if id.begins_with("xd.river."):
		return true
	for pre: String in EXPANSION_RIVERS:
		if id.begins_with(pre):
			return not OS.get_cmdline_user_args().has("--no-expansion-beds")
	return false


var riv_on := false
var riv_seg := PackedFloat32Array()     # a segment: ax, az, bx, bz, bed a, bed b, reach, the bed's half-width (RIV_STRIDE floats)
var _riv_pre := PackedFloat32Array()    # precomputed per-segment river_h data (RIV_PRE_STRIDE floats; derived from riv_seg)
var riv_grid := {}                      # cell key -> PackedInt32Array of segment indices
var _riv_building := false              # true during _carve_rivers_now(): _riv_add mutates _riv_build_grid Arrays in O(1)
var _riv_build_grid := {}               # cell key -> Array[int] during _carve_rivers_now(), packed into riv_grid at end
var _riv_sorted_n := {}                 # cell key -> sorted prefix count in _riv_build_grid (enables exact early break)
var _riv_dirty_cells := {}              # cell key -> true for cells appended since the last _sort_riv_build_grid()
var riv_box := Rect2()
var riv_stats := {}                     # river id -> {cut: deepest metres the bed lies under the ground, n: knots}


## RIVER_PROFILE onto the region's streams: each named river's w and flow (once; the ribbons and the beds read them)
func river_profiles() -> void:
	for S_v: Variant in region_streams:
		var S: Dictionary = S_v
		var P: Variant = RIVER_PROFILE.get(str(S["id"]))
		if P is Dictionary and not S.has("profiled"):
			S["w"] = float((P as Dictionary).get("w", S["w"]))
			S["flow"] = float((P as Dictionary).get("flow", 1.0))
			S["profiled"] = true


## the bed's half-width under a river: half its water's width and a metre, never under RIV_HALF
static func riv_half(S: Dictionary) -> float:
	return maxf(RIV_HALF, float(S.get("w", 0.0)) * 0.5 + 1.0)


## the bed's half-width at knot q (t of the way on to q + 1): from the river's own width there (river_widths), else riv_half
static func riv_half_at(S: Dictionary, q: int, t: float) -> float:
	var wq: Variant = S.get("wq")
	if wq is PackedFloat32Array and (wq as PackedFloat32Array).size() == (S["pts"] as Array).size():
		var W: PackedFloat32Array = wq
		return maxf(RIV_HALF, lerpf(W[q], W[mini(q + 1, W.size() - 1)], t) * 0.5 + 1.0)
	return riv_half(S)


## A RIVER AS WIDE AS ITS WATER (the owner, 2026-12-15: "widening rivers as appropriate for their calculated flow"). The drawn
## bake gives every river 6 m. Here each knot's width follows the water that reaches it:
##   - the discharge, in km of channel draining to the knot (each km of channel draining an even strip of ground): the river's
##     own length from its source, every tributary that has joined it (its mouth on this river), and for a lake's outlet the
##     channel draining into that lake and the lake's own shore;
##   - the width, W_K x the square root of that (a channel's width goes as the square root of its discharge: Leopold and Maddock's
##     hydraulic geometry), between W_MIN and W_MAX; the Ālph's owner-set 30 m (RIVER_PROFILE) a floor;
##   - the fall: at one discharge a steep reach runs narrower and faster, a flat one wider and slower (W_SLOPE_K, the power of
##     the fall a metre over 200 m, held within W_SLOPE_LO..HI), eased along the river over W_EASE m.
## Written to S["wq"] (a width a knot; the bed's half-widths, the ribbons and the sward's keep-out read it), S["up_km"] (the
## channel above each knot) and riv_flow (each river's discharge at its mouth, where it went). --no-river-widths keeps the 6 m
const W_K := 4.6
const W_MIN := 4.0
const W_MAX := 44.0
const W_SLOPE_K := 0.15
const W_SLOPE_REF := 0.01
const W_SLOPE_LO := 0.8
const W_SLOPE_HI := 1.2
const W_EASE := 160.0
const W_JOIN := 48.0                    # a mouth within this of another river's knot (not its last few) joins it there
const LAKE_SHORE_K := 0.5               # a lake's own shore drains as much as this many km of channel a km of its box's diagonal
var riv_flow := {}


func river_widths(lt: Variant = null) -> void:
	riv_flow.clear()
	if OS.get_cmdline_user_args().has("--no-river-widths"):
		return
	var R: Array = []                           # [S, PackedVector2Array pts, PackedFloat32Array along km]
	for S_v: Variant in region_streams:
		var S: Dictionary = S_v
		if not has_bed(str(S["id"])) or (S["pts"] as Array).size() < 2:
			continue
		var P := PackedVector2Array()
		var A := PackedFloat32Array()
		for p_v: Variant in (S["pts"] as Array):
			var v := Vector2(float(p_v[0]), float(p_v[1]))
			A.append(0.0 if P.is_empty() else A[A.size() - 1] + v.distance_to(P[P.size() - 1]) / 1000.0)
			P.append(v)
		R.append([S, P, A])
	# where each mouth goes and each source comes from
	var into := {}                              # river index -> [river index, knot] or lake id
	var src_lake := {}                          # river index -> lake id
	var lake_diag := {}
	for i in R.size():
		var P: PackedVector2Array = R[i][1]
		var e := P[P.size() - 1]
		var he := height_at(e.x, e.y, lt)
		var L := lake_at(e.x, e.y, lt, he)
		if not L.is_empty() and he < float(L["level"]) + 0.5:
			into[i] = str(L.get("id", ""))
			lake_diag[into[i]] = L
		else:
			var best := W_JOIN
			for j in R.size():
				if j == i:
					continue
				var Q: PackedVector2Array = R[j][1]
				var b: Array = (R[j][0] as Dictionary)["box"]
				if e.x < float(b[0]) - W_JOIN or e.x > float(b[2]) + W_JOIN or e.y < float(b[1]) - W_JOIN or e.y > float(b[3]) + W_JOIN:
					continue
				for k in Q.size():
					var dk := e.distance_to(Q[k])
					if dk < best:
						best = dk
						into[i] = [j, k]
			# a mouth on another river's own mouth is a shared end, not a junction
			if into.has(i) and into[i] is Array and int(into[i][1]) >= (R[int(into[i][0])][1] as PackedVector2Array).size() - 3:
				into.erase(i)
		var s0 := P[0]
		var hs0 := height_at(s0.x, s0.y, lt)
		var Ls := lake_at(s0.x, s0.y, lt, hs0)
		if not Ls.is_empty() and hs0 < float(Ls["level"]) + OUTLET_SILL:
			var lid := str(Ls.get("id", ""))
			if not (into.get(i) is String and str(into[i]) == lid):
				src_lake[i] = lid
				lake_diag[lid] = Ls
	# the channel above each mouth, relaxed down the network (a tributary's mouth figure from the last pass)
	var up_end := PackedFloat32Array()
	up_end.resize(R.size())
	var ups: Array = []
	ups.resize(R.size())
	for _pass in 10:
		var lake_in := {}
		for lid_v: Variant in lake_diag.keys():
			var Lb: Array = (lake_diag[lid_v] as Dictionary).get("box", [0.0, 0.0, 0.0, 0.0])
			lake_in[lid_v] = LAKE_SHORE_K * Vector2(float(Lb[2]) - float(Lb[0]), float(Lb[3]) - float(Lb[1])).length() / 1000.0
		for i in R.size():
			if into.get(i) is String:
				lake_in[into[i]] = float(lake_in.get(into[i], 0.0)) + up_end[i]
		var changed := false
		for i in R.size():
			var A: PackedFloat32Array = R[i][2]
			var joins := PackedFloat32Array()
			joins.resize(A.size())
			for j in R.size():
				if into.get(j) is Array and int(into[j][0]) == i:
					joins[int(into[j][1])] += up_end[j]
			var U := PackedFloat32Array()
			U.resize(A.size())
			var acc := float(lake_in.get(src_lake[i], 0.0)) if src_lake.has(i) else 0.0
			for k in A.size():
				acc += joins[k]
				U[k] = acc + A[k]
			ups[i] = U
			if absf(U[U.size() - 1] - up_end[i]) > 0.01:
				changed = true
			up_end[i] = U[U.size() - 1]
		if not changed:
			break
	for i in R.size():
		var S: Dictionary = R[i][0]
		var P: PackedVector2Array = R[i][1]
		var A: PackedFloat32Array = R[i][2]
		var U: PackedFloat32Array = ups[i]
		var n := P.size()
		var H := PackedFloat32Array()
		H.resize(n)
		for k in n:
			H[k] = height_at(P[k].x, P[k].y, lt)
		var floor_w := float((RIVER_PROFILE.get(str(S["id"]), {}) as Dictionary).get("w", 0.0))
		var W0 := PackedFloat32Array()
		W0.resize(n)
		var a0 := 0
		var b0 := 0
		for k in n:
			# the fall a metre over the 200 m about the knot
			while A[k] - A[a0] > 0.1:
				a0 += 1
			b0 = maxi(b0, k)
			while b0 < n - 1 and A[b0] - A[k] < 0.1:
				b0 += 1
			var run := maxf((A[b0] - A[a0]) * 1000.0, 1.0)
			var fall := maxf((H[a0] - H[b0]) / run, 0.002)
			var sk := clampf(pow(fall / W_SLOPE_REF, -W_SLOPE_K), W_SLOPE_LO, W_SLOPE_HI)
			W0[k] = clampf(W_K * sqrt(U[k] + 0.3) * sk, W_MIN, W_MAX)
		# eased along the river (a running mean over W_EASE m), then the floor
		var W := PackedFloat32Array()
		W.resize(n)
		var lo := 0
		var hi := 0
		var sum := 0.0
		for k in n:
			while hi < n and A[hi] - A[k] <= W_EASE * 0.0005:
				sum += W0[hi]
				hi += 1
			while A[k] - A[lo] > W_EASE * 0.0005:
				sum -= W0[lo]
				lo += 1
			W[k] = maxf(sum / float(hi - lo), floor_w)
		S["wq"] = W
		S["up_km"] = U
		var wmax := 0.0
		for k in n:
			wmax = maxf(wmax, W[k])
		S["w"] = wmax
		riv_flow[str(S["id"])] = {"up_km": snappedf(up_end[i], 0.1), "w": [snappedf(W[0], 0.1), snappedf(W[n - 1], 0.1)],
			"into": (str(into[i]) if into.get(i) is String else (str((R[int(into[i][0])][0] as Dictionary)["id"]) if into.has(i) else "")),
			"from_lake": str(src_lake.get(i, ""))}


## the beds, from the ground as it stands (the dam, the sites, the steps and the lagunas already in). Call once those are placed.
## Memoised on the ground's state (krator/kbuild_cache.gd memo_state: the variables the carve wrote, read back for the same
## ground; 13 s of Xanadu's load): on a hit the chunks it reaches are marked stale and the rocks' hulls made, as the carve does
func carve_rivers() -> void:
	laying_out(true)
	var hit: bool = KBuildCache.memo_state(self, "xa_rivers", [idx_dir, KBuildCache.dir_stat(idx_dir)], _carve_rivers_now, _cache_skip(),
		CACHE_SKIP_PREFIX, ["stats"], ["res://krator/xa_region_ground.gd"])
	laying_out(false)
	stats["river_cache"] = "hit" if hit else ("built" if KBuildCache.enabled() else "off")
	if hit and riv_on:
		_ensure_riv_pre()
		_invalidate_box_all(riv_box.position.x, riv_box.position.y, riv_box.end.x, riv_box.end.y)
		if rock_collide and not rocks.is_empty() and OS.get_thread_caller_id() == OS.get_main_thread_id():
			rock_hulls()


func _ensure_riv_pre() -> void:
	var n_seg := riv_seg.size() / RIV_STRIDE
	if _riv_pre.size() == n_seg * RIV_PRE_STRIDE:
		return
	_riv_pre = PackedFloat32Array()
	_riv_pre.resize(n_seg * RIV_PRE_STRIDE)
	for si in n_seg:
		var o := si * RIV_STRIDE
		var p := si * RIV_PRE_STRIDE
		var ax := riv_seg[o]
		var az := riv_seg[o + 1]
		var dx := riv_seg[o + 2] - ax
		var dz := riv_seg[o + 3] - az
		var ha := riv_seg[o + 4]
		var hb := riv_seg[o + 5]
		var reach := riv_seg[o + 6]
		var half := riv_seg[o + 7]
		var ll := dx * dx + dz * dz
		_riv_pre[p] = ax
		_riv_pre[p + 1] = az
		_riv_pre[p + 2] = dx
		_riv_pre[p + 3] = dz
		_riv_pre[p + 4] = maxf(ll, 1e-6)
		_riv_pre[p + 5] = ha
		_riv_pre[p + 6] = hb
		_riv_pre[p + 7] = reach
		_riv_pre[p + 8] = reach * reach
		_riv_pre[p + 9] = half
		_riv_pre[p + 10] = maxf(RIV_GRADE, 1.5 * absf(ha - hb) / maxf(sqrt(ll), 1.0))
		_riv_pre[p + 11] = RIV_FADE + RIV_FADE_K * (reach - half - 40.0 - RIV_FADE) / RIV_FADE_DENOM


func _any_site_loaded() -> bool:
	for s_v: Variant in sites:
		if int((s_v as Dictionary).get("state", 0)) == 2:
			return true
	return false


func _carve_dry_h(x: float, z: float, lt: Dictionary, site_loaded: bool = false) -> float:
	var rh := _region_h(x + off.x, z + off.y, 0, lt)
	return _carve_h_dry(x, z, _site_mix(x, z, rh, 0) if site_loaded else rh)


func _has_lake_cand(x: float, z: float, site_loaded: bool = false) -> bool:
	if site_loaded:
		return true
	var hk := int(floor(x / 2000.0)) * 100003 + int(floor(z / 2000.0))
	var lst: Variant = _lake_hash.get(hk)
	if lst == null:
		return false
	for li_v: Variant in (lst as Array):
		var b: Array = (region_lakes[int(li_v)] as Dictionary)["box"]
		if x >= float(b[0]) and x <= float(b[2]) and z >= float(b[1]) and z <= float(b[3]):
			return true
	return false


func _carve_rivers_now() -> void:
	var lt := {}
	var laps := {}
	var tl := Time.get_ticks_msec()
	river_profiles()
	# the bake's lakes the ground no longer holds have no water from here on (A LAKE WITH NO BASIN): the beds run through them
	stats["lakes_dry_judged"] = judge_dry_lakes(lt)
	laps["judge_ms"] = Time.get_ticks_msec() - tl; tl = Time.get_ticks_msec()
	if OS.get_cmdline_user_args().has("--no-river-carve"):
		return
	riv_on = false
	riv_seg = PackedFloat32Array()
	_riv_pre = PackedFloat32Array()
	riv_grid.clear()
	_riv_build_grid.clear()
	_riv_sorted_n.clear()
	_riv_dirty_cells.clear()
	_riv_building = true
	riv_stats.clear()
	riv_ends = _connect_rivers(lt)
	laps["connect_ms"] = Time.get_ticks_msec() - tl; tl = Time.get_ticks_msec()
	if fill_on:
		_meander_rivers(lt)
	river_widths(lt)
	laps["widths_ms"] = Time.get_ticks_msec() - tl; tl = Time.get_ticks_msec()
	var fast_carve := town_cuts.is_empty() and road_grade.is_empty() and trail_n == 0
	var site_loaded := _any_site_loaded()
	var has_gully := carve_r > 0.0
	var lv0_cell: float = LEVEL_CELLS[0]
	var kcache := {}
	var bx0 := INF
	var bz0 := INF
	var bx1 := -INF
	var bz1 := -INF
	for S_v: Variant in region_streams:
		var S: Dictionary = S_v
		var sid := str(S["id"])
		if not has_bed(sid):
			continue
		var pts: Array = S["pts"]
		var half := riv_half(S)
		var sect := maxf(RIV_SECT, half + 8.0)      # the banks sampled clear of a wide river's own bed
		var lo := INF
		var prev := Vector3(0.0, 0.0, NAN)          # x, z, bed of the last knot (bed NAN: none yet, or not carved there)
		var deepest := 0.0
		var nk := 0
		var c_px := PackedFloat64Array()
		var c_pz := PackedFloat64Array()
		var c_hf := PackedFloat64Array()
		var c_ds := PackedFloat64Array()
		var c_lx := PackedFloat64Array()
		var c_lz := PackedFloat64Array()
		var c_rx := PackedFloat64Array()
		var c_rz := PackedFloat64Array()
		var c_hdc := PackedFloat64Array()
		var c_hbc := PackedFloat64Array()
		var c_hdl := PackedFloat64Array()
		var c_hbl := PackedFloat64Array()
		var c_hdr := PackedFloat64Array()
		var c_hbr := PackedFloat64Array()
		var c_fl := PackedByteArray()
		for q in range(pts.size() - 1):
			var a := Vector2(float(pts[q][0]), float(pts[q][1]))
			var b := Vector2(float(pts[q + 1][0]), float(pts[q + 1][1]))
			var L := a.distance_to(b)
			if L < 0.01:
				continue
			var d := (b - a) / L
			var nrm := Vector2(-d.y, d.x)
			var n := maxi(int(ceil(L / RIV_STEP)), 1)
			var step_ds := L / float(n)
			for k in range(n + (1 if q == pts.size() - 2 else 0)):
				var p := a + d * (L * float(k) / float(n))
				half = riv_half_at(S, q, float(k) / float(n))
				sect = maxf(RIV_SECT, half + 8.0)
				var bed := NAN
				var shut := (site_loaded and not _site_at(p.x, p.y).is_empty()) or _stream_cut(p.x, p.y) or (not dam.is_empty() and _in_dam_block(p.x, p.y))
				var has_lk := _has_lake_cand(p.x, p.y, site_loaded)
				var hc: float
				var hdc_v := NAN
				var hbc_v := NAN
				var hdl_v := NAN
				var hbl_v := NAN
				var hdr_v := NAN
				var hbr_v := NAN
				var lx_v := p.x + nrm.x * sect
				var lz_v := p.y + nrm.y * sect
				var rx_v := p.x - nrm.x * sect
				var rz_v := p.y - nrm.y * sect
				if fast_carve:
					hdc_v = _carve_dry_h(p.x, p.y, lt, site_loaded)
					var cut_c := gully_cut(p.x - carve_c.x, p.y - carve_c.y, carve_r, lv0_cell) if has_gully else 0.0
					hbc_v = hdc_v - cut_c
					hc = hbc_v
				else:
					hc = height_at(p.x, p.y, lt)
				if shut:
					lo = minf(lo, hc)
				else:
					var lk := lake_at(p.x, p.y, lt, hc) if has_lk else {}
					# a bake's lake standing LAKE_PERCHED over the water the river has already reached is not its water: the
					# bed is cut on through it and the lake is dry from here on (A LAKE WITH NO BASIN). Below Theodiga's dam the
					# Ālph runs at the foot's -721 for kilometres through ground the bake drew near -693, so its bed cuts a
					# trench under xd.lake.662.525 and 669.526 (level -692.8): left as its water, the river stopped under them
					# and its ribbon climbed 29 m to their level and back
					if not lk.is_empty() and bool(lk.get("model_lake", false)) and float(lk["level"]) > lo + LAKE_PERCHED:
						_dry_ids[str(lk["id"])] = true
						lk = {}
					if not lk.is_empty():
						lo = minf(lo, float(lk["level"]))
					else:
						var hl: float
						var hr: float
						if fast_carve:
							hdl_v = _carve_dry_h(lx_v, lz_v, lt, site_loaded)
							hbl_v = hdl_v - (gully_cut(lx_v - carve_c.x, lz_v - carve_c.y, carve_r, lv0_cell) if has_gully else 0.0)
							hl = hbl_v
							hdr_v = _carve_dry_h(rx_v, rz_v, lt, site_loaded)
							hbr_v = hdr_v - (gully_cut(rx_v - carve_c.x, rz_v - carve_c.y, carve_r, lv0_cell) if has_gully else 0.0)
							hr = hbr_v
						else:
							hl = height_at(lx_v, lz_v, lt)
							hr = height_at(rx_v, rz_v, lt)
						bed = minf(minf(minf(hc, hl), hr) - RIV_SINK, lo)
						lo = bed
						deepest = maxf(deepest, hc - bed)
						nk += 1
				if fast_carve:
					c_px.append(p.x)
					c_pz.append(p.y)
					c_hf.append(half)
					c_ds.append(step_ds)
					c_lx.append(lx_v)
					c_lz.append(lz_v)
					c_rx.append(rx_v)
					c_rz.append(rz_v)
					c_hdc.append(hdc_v)
					c_hbc.append(hbc_v)
					c_hdl.append(hdl_v)
					c_hbl.append(hbl_v)
					c_hdr.append(hdr_v)
					c_hbr.append(hbr_v)
					c_fl.append((1 if shut else 0) | (2 if has_lk else 0))
				if not is_nan(bed) and not is_nan(prev.z):
					var depth := maxf(hc - bed, 1.0)
					_riv_add(prev.x, prev.y, p.x, p.y, prev.z, bed, depth / RIV_GRADE + half + 40.0 + RIV_FADE + RIV_FADE_K * depth, half)
					bx0 = minf(bx0, minf(p.x, prev.x))
					bz0 = minf(bz0, minf(p.y, prev.y))
					bx1 = maxf(bx1, maxf(p.x, prev.x))
					bz1 = maxf(bz1, maxf(p.y, prev.y))
				prev = Vector3(p.x, p.y, bed)
		if fast_carve:
			kcache[sid] = {"px": c_px, "pz": c_pz, "hf": c_hf, "ds": c_ds, "lx": c_lx, "lz": c_lz, "rx": c_rx, "rz": c_rz,
				"hdc": c_hdc, "hbc": c_hbc, "hdl": c_hdl, "hbl": c_hbl, "hdr": c_hdr, "hbr": c_hbr, "fl": c_fl}
		riv_stats[sid] = {"cut": snappedf(deepest, 0.1), "n": nk}
	if bx0 == INF:
		_riv_build_grid.clear()
		_riv_sorted_n.clear()
		_riv_dirty_cells.clear()
		_riv_building = false
		return
	var pad := 400.0
	riv_box = Rect2(bx0 - pad, bz0 - pad, bx1 - bx0 + 2.0 * pad, bz1 - bz0 + 2.0 * pad)
	riv_on = true
	laps["pass1_ms"] = Time.get_ticks_msec() - tl; tl = Time.get_ticks_msec()
	_sort_riv_build_grid()
	var m1 := _riv_monotone(true, lt, kcache)
	laps["mono1_ms"] = Time.get_ticks_msec() - tl; tl = Time.get_ticks_msec()
	_sort_riv_build_grid()
	var m2 := _riv_monotone(true, lt, kcache)
	laps["mono2_ms"] = Time.get_ticks_msec() - tl; tl = Time.get_ticks_msec()
	var relaid := [m1, m2]
	if not OS.get_cmdline_user_args().has("--no-river-grade"):
		_sort_riv_build_grid()
		var tg := Time.get_ticks_msec()
		var g1 := _riv_grade(lt, kcache)
		_sort_riv_build_grid()
		var g2 := _riv_grade(lt, kcache)
		stats["river_graded"] = [g1, g2]
		stats["river_grade_ms"] = Time.get_ticks_msec() - tg
	laps["grade_ms"] = Time.get_ticks_msec() - tl; tl = Time.get_ticks_msec()
	_sort_riv_build_grid()
	relaid.append(_riv_monotone(false, lt, kcache))
	laps["mono3_ms"] = Time.get_ticks_msec() - tl; tl = Time.get_ticks_msec()
	_sort_riv_build_grid()
	for gk: Variant in _riv_build_grid.keys():
		riv_grid[gk] = PackedInt32Array(_riv_build_grid[gk] as Array)
	_riv_build_grid.clear()
	_riv_sorted_n.clear()
	_riv_dirty_cells.clear()
	_riv_building = false
	laps["pack_ms"] = Time.get_ticks_msec() - tl; tl = Time.get_ticks_msec()
	stats["river_relaid"] = relaid
	stats["river_segments"] = riv_seg.size() / RIV_STRIDE
	_invalidate_box_all(riv_box.position.x, riv_box.position.y, riv_box.end.x, riv_box.end.y)
	# the rapids' rocks, on the beds as they now lie (RAPIDS AND ROCKS)
	river_rapids(lt)
	laps["rapids_ms"] = Time.get_ticks_msec() - tl; tl = Time.get_ticks_msec()
	# the dam's lead eased onto the Ālph's line as it is now laid (its meanders and widths: THE ĀLPH FROM THE CASCADE'S FOOT)
	ease_dam_lead()
	# their collision hulls made now, at the load (the walker's first window must not pay for them)
	if rock_collide and not rocks.is_empty() and OS.get_thread_caller_id() == OS.get_main_thread_id():
		rock_hulls()
	laps["tail_ms"] = Time.get_ticks_msec() - tl
	stats["riv_laps"] = laps


func _riv_monotone(banks: bool, lt: Dictionary = {}, kcache: Dictionary = {}) -> int:
	var added := 0
	var has_steps := not steps.is_empty()
	var site_loaded := _any_site_loaded()
	var has_gully := carve_r > 0.0
	var lv0_cell: float = LEVEL_CELLS[0]
	for S_v: Variant in region_streams:
		var S: Dictionary = S_v
		var sid := str(S["id"])
		if not has_bed(sid):
			continue
		if kcache.has(sid):
			var rec: Dictionary = kcache[sid]
			var c_px: PackedFloat64Array = rec["px"]
			var c_pz: PackedFloat64Array = rec["pz"]
			var c_hf: PackedFloat64Array = rec["hf"]
			var c_lx: PackedFloat64Array = rec["lx"]
			var c_lz: PackedFloat64Array = rec["lz"]
			var c_rx: PackedFloat64Array = rec["rx"]
			var c_rz: PackedFloat64Array = rec["rz"]
			var c_hdc: PackedFloat64Array = rec["hdc"]
			var c_hbc: PackedFloat64Array = rec["hbc"]
			var c_hdl: PackedFloat64Array = rec["hdl"]
			var c_hbl: PackedFloat64Array = rec["hbl"]
			var c_hdr: PackedFloat64Array = rec["hdr"]
			var c_hbr: PackedFloat64Array = rec["hbr"]
			var c_fl: PackedByteArray = rec["fl"]
			var lo := INF
			var prev := Vector3(0.0, 0.0, NAN)
			var n_k := c_px.size()
			for idx in n_k:
				var px := c_px[idx]
				var pz := c_pz[idx]
				var fl := c_fl[idx]
				var hc := minf(_river_h_ex(px, pz, c_hdc[idx], has_steps), c_hbc[idx])
				var bed := NAN
				if (fl & 1) != 0:
					lo = INF
				elif (fl & 2) != 0 and not lake_at(px, pz, lt, hc).is_empty():
					lo = INF
				else:
					var want := lo
					if banks:
						var lxv := c_lx[idx]
						var lzv := c_lz[idx]
						var rxv := c_rx[idx]
						var rzv := c_rz[idx]
						var hdl_v := c_hdl[idx]
						if is_nan(hdl_v):
							hdl_v = _carve_dry_h(lxv, lzv, lt, site_loaded)
							c_hdl[idx] = hdl_v
							c_hbl[idx] = hdl_v - (gully_cut(lxv - carve_c.x, lzv - carve_c.y, carve_r, lv0_cell) if has_gully else 0.0)
							var hdr_v := _carve_dry_h(rxv, rzv, lt, site_loaded)
							c_hdr[idx] = hdr_v
							c_hbr[idx] = hdr_v - (gully_cut(rxv - carve_c.x, rzv - carve_c.y, carve_r, lv0_cell) if has_gully else 0.0)
						var hl := minf(_river_h_ex(lxv, lzv, hdl_v, has_steps), c_hbl[idx])
						var hr := minf(_river_h_ex(rxv, rzv, c_hdr[idx], has_steps), c_hbr[idx])
						want = minf(minf(hl, hr) - RIV_SINK, lo)
					if hc > want + 0.05:
						bed = want
						lo = want
					else:
						lo = minf(lo, hc)
				if not is_nan(bed):
					var pb := prev.z if not is_nan(prev.z) else bed
					var depth := maxf(hc - bed, 1.0)
					var half := c_hf[idx]
					_riv_add(prev.x if not is_nan(prev.z) else px, prev.y if not is_nan(prev.z) else pz, px, pz, pb, bed,
						depth / RIV_GRADE + half + 40.0 + RIV_FADE + RIV_FADE_K * depth, half)
					added += 1
				prev = Vector3(px, pz, bed if not is_nan(bed) else (hc if lo == hc else NAN))
			if not _riv_dirty_cells.is_empty():
				_sort_riv_build_grid()
			continue
		var pts: Array = S["pts"]
		var half := riv_half(S)
		var sect := maxf(RIV_SECT, half + 8.0)      # the banks sampled clear of a wide river's own bed
		var lo := INF
		var prev := Vector3(0.0, 0.0, NAN)
		for q in range(pts.size() - 1):
			var a := Vector2(float(pts[q][0]), float(pts[q][1]))
			var b := Vector2(float(pts[q + 1][0]), float(pts[q + 1][1]))
			var L := a.distance_to(b)
			if L < 0.01:
				continue
			var d := (b - a) / L
			var n := maxi(int(ceil(L / RIV_STEP)), 1)
			for k in range(n + (1 if q == pts.size() - 2 else 0)):
				var p := a + d * (L * float(k) / float(n))
				half = riv_half_at(S, q, float(k) / float(n))
				sect = maxf(RIV_SECT, half + 8.0)
				var hc := height_at(p.x, p.y, lt)
				var bed := NAN
				if not _site_at(p.x, p.y).is_empty() or _stream_cut(p.x, p.y) or (not dam.is_empty() and _in_dam_block(p.x, p.y)):
					lo = INF
				elif not lake_at(p.x, p.y, lt, hc).is_empty():
					lo = INF
				else:
					# and 1 m under its banks as they now stand (another river's banks beside it lowered the ground between them:
					# xd.river.7 beside xd.river.5's lower course)
					var nrm := Vector2(-d.y, d.x)
					var hl := height_at(p.x + nrm.x * sect, p.y + nrm.y * sect, lt) if banks else INF
					var hr := height_at(p.x - nrm.x * sect, p.y - nrm.y * sect, lt) if banks else INF
					var want := minf(minf(hl, hr) - RIV_SINK, lo) if banks else lo
					if hc > want + 0.05:
						bed = want
						lo = want
					else:
						lo = minf(lo, hc)
				if not is_nan(bed):
					var pb := prev.z if not is_nan(prev.z) else bed
					var depth := maxf(hc - bed, 1.0)
					_riv_add(prev.x if not is_nan(prev.z) else p.x, prev.y if not is_nan(prev.z) else p.y, p.x, p.y, pb, bed,
						depth / RIV_GRADE + half + 40.0 + RIV_FADE + RIV_FADE_K * depth, half)
					added += 1
				prev = Vector3(p.x, p.y, bed if not is_nan(bed) else (hc if lo == hc else NAN))
		if not _riv_dirty_cells.is_empty():
			_sort_riv_build_grid()
	return added


## THE LIPS LET DOWN (RIV_RAMP): every river walked on the carved ground, each stretch between sites, cuts and lakes graded from
## its foot up. It only cuts, and a knot never goes under the one below it, so the water still only falls.
## Returns {knots cut, lips before, lips after, deepest cut}
func _riv_grade(lt: Dictionary = {}, kcache: Dictionary = {}) -> Dictionary:
	var st := {"knots": 0, "lips": 0, "left": 0, "cut": 0.0}
	var has_steps := not steps.is_empty()
	for S_v: Variant in region_streams:
		var S: Dictionary = S_v
		var sid := str(S["id"])
		if not sid.begins_with("xd.river."):
			continue
		var run := PackedFloat32Array()             # x, z, the bed, the half-width of each knot
		var tail := 0.0                             # metres the stretch has been carried on into a lake
		if kcache.has(sid):
			var rec: Dictionary = kcache[sid]
			var c_px: PackedFloat64Array = rec["px"]
			var c_pz: PackedFloat64Array = rec["pz"]
			var c_hf: PackedFloat64Array = rec["hf"]
			var c_ds: PackedFloat64Array = rec["ds"]
			var c_hdc: PackedFloat64Array = rec["hdc"]
			var c_hbc: PackedFloat64Array = rec["hbc"]
			var c_fl: PackedByteArray = rec["fl"]
			var n_k := c_px.size()
			for idx in n_k:
				var fl := c_fl[idx]
				var shut := (fl & 1) != 0
				var px := c_px[idx]
				var pz := c_pz[idx]
				var hc := 0.0
				var in_lake := false
				if not shut:
					hc = minf(_river_h_ex(px, pz, c_hdc[idx], has_steps), c_hbc[idx])
					in_lake = (fl & 2) != 0 and not lake_at(px, pz, lt, hc).is_empty()
				if not shut and in_lake and not run.is_empty() and tail < run[run.size() - 1]:
					var last_bed := run[run.size() - 2]
					var last_half := run[run.size() - 1]
					run.append(px)
					run.append(pz)
					run.append(last_bed)
					run.append(last_half)
					tail += c_ds[idx]
					continue
				if shut or tail > 0.0 or in_lake:
					_riv_grade_run(run, st)
					run = PackedFloat32Array()
					tail = 0.0
				if not shut and not in_lake:
					run.append(px)
					run.append(pz)
					run.append(hc)
					run.append(c_hf[idx])
			_riv_grade_run(run, st)
			if not _riv_dirty_cells.is_empty():
				_sort_riv_build_grid()
			continue
		var pts: Array = S["pts"]
		for q in range(pts.size() - 1):
			var a := Vector2(float(pts[q][0]), float(pts[q][1]))
			var b := Vector2(float(pts[q + 1][0]), float(pts[q + 1][1]))
			var L := a.distance_to(b)
			if L < 0.01:
				continue
			var n := maxi(int(ceil(L / RIV_STEP)), 1)
			for k in range(n + (1 if q == pts.size() - 2 else 0)):
				var p := a.lerp(b, float(k) / float(n))
				var shut := not _site_at(p.x, p.y).is_empty() or _stream_cut(p.x, p.y) or (not dam.is_empty() and _in_dam_block(p.x, p.y))
				var hc := 0.0 if shut else height_at(p.x, p.y, lt)
				var in_lake := false if shut else not lake_at(p.x, p.y, lt, hc).is_empty()
				# at a lake the stretch is carried on level half a width under its water: the cuts are laid half a width downstream
				# of what they dig, and stopped at the shore they left the mouth's own lip (the Ālph into xd.lake.794: 0.9 m)
				if not shut and in_lake and not run.is_empty() and tail < run[run.size() - 1]:
					var last_bed := run[run.size() - 2]
					var last_half := run[run.size() - 1]
					run.append(p.x)
					run.append(p.y)
					run.append(last_bed)
					run.append(last_half)
					tail += L / float(n)
					continue
				if shut or tail > 0.0 or in_lake:
					_riv_grade_run(run, st)
					run = PackedFloat32Array()
					tail = 0.0
				if not shut and not in_lake:
					run.append(p.x)
					run.append(p.y)
					run.append(hc)
					run.append(riv_half_at(S, q, float(k) / float(n)))
		_riv_grade_run(run, st)
		if not _riv_dirty_cells.is_empty():
			_sort_riv_build_grid()
	st["cut"] = snappedf(st["cut"], 0.01)
	return st


func _riv_grade_run(run: PackedFloat32Array, st: Dictionary) -> void:
	var n := run.size() / 4
	if n < 3:
		return
	var s := PackedFloat32Array()
	var h := PackedFloat32Array()
	s.resize(n)
	h.resize(n)
	for i in n:
		h[i] = run[i * 4 + 2]
		if i > 0:
			s[i] = s[i - 1] + Vector2(run[i * 4] - run[i * 4 - 4], run[i * 4 + 1] - run[i * 4 - 3]).length()
	var g := river_ramps(s, h)
	var w := river_graded(s, h, g)
	for i in n:
		st["cut"] = maxf(st["cut"], h[i] - w[i])
		if h[i] - w[i] > 0.03:
			st["knots"] += 1
	for i in n - 1:
		var ds := maxf(s[i + 1] - s[i], 0.01)
		if h[i] - h[i + 1] > maxf(0.3, 1.6 * g[i] * ds):
			st["lips"] += 1
		if w[i] - w[i + 1] > maxf(0.3, 1.6 * g[i] * ds):
			st["left"] += 1
		# a segment's end is round, as wide as the river (river_h), so on a slope it digs its own height half a width back
		# upstream: laid at the bed's own height it cut 2 m into smooth steep reaches (xd.river.17, .18) and left new stairs there.
		# So each is laid at the height the bed has half a width upstream, in RIV_RAMP_SUB pieces a knot, out to half a width
		# past the last knot dug
		var half := maxf(run[i * 4 + 3], run[i * 4 + 7])
		var dug := 0.0
		var j := i + 1
		while j >= 0 and s[j] >= s[i] - half - RIV_STEP:
			dug = maxf(dug, h[j] - w[j])
			j -= 1
		if dug > 0.03:
			var depth := maxf(dug, 1.0)
			var a := Vector2(run[i * 4], run[i * 4 + 1])
			var b := Vector2(run[i * 4 + 4], run[i * 4 + 5])
			for k in RIV_RAMP_SUB:
				var t0 := float(k) / RIV_RAMP_SUB
				var t1 := float(k + 1) / RIV_RAMP_SUB
				var p0 := a.lerp(b, t0)
				var p1 := a.lerp(b, t1)
				_riv_add(p0.x, p0.y, p1.x, p1.y, _grade_bed_at(s, w, i, lerpf(s[i], s[i + 1], t0) - half), _grade_bed_at(s, w, i, lerpf(s[i], s[i + 1], t1) - half),
					depth / RIV_GRADE + half + 40.0 + RIV_FADE + RIV_FADE_K * depth, half)


## the bed `w` at `x` m along (the knots' own distances `s`), looked for upstream from knot i + 1; held at the stretch's head
static func _grade_bed_at(s: PackedFloat32Array, w: PackedFloat32Array, i: int, x: float) -> float:
	var j := i + 1
	while j > 0 and s[j - 1] > x:
		j -= 1
	if j == 0:
		return w[0]
	return lerpf(w[j - 1], w[j], clampf((x - s[j - 1]) / maxf(s[j] - s[j - 1], 0.01), 0.0, 1.0))


## the steepest a bed may fall at each knot: RIV_RAMP, or 1.5 times what the reach round it falls
static func river_ramps(s: PackedFloat32Array, h: PackedFloat32Array) -> PackedFloat32Array:
	var g := PackedFloat32Array()
	g.resize(s.size())
	var a := 0
	var b := 0
	for i in s.size():
		while s[i] - s[a] > RIV_RAMP_RUN:
			a += 1
		while b < s.size() - 1 and s[b] - s[i] < RIV_RAMP_RUN:
			b += 1
		g[i] = maxf(RIV_RAMP, 1.5 * (h[a] - h[b]) / maxf(s[b] - s[a], 1.0))
	return g


## the beds `h` with their lips let down, from the foot up
static func river_graded(s: PackedFloat32Array, h: PackedFloat32Array, g: PackedFloat32Array) -> PackedFloat32Array:
	var w := h.duplicate()
	for i in range(h.size() - 2, -1, -1):
		w[i] = maxf(minf(h[i], w[i + 1] + g[i] * (s[i + 1] - s[i])), h[i] - RIV_RAMP_CUT)
	return w


func _sort_riv_build_grid() -> void:
	if _riv_dirty_cells.is_empty():
		return
	var pre: PackedFloat32Array = _riv_pre
	for gk: Variant in _riv_dirty_cells.keys():
		var arr: Array = _riv_build_grid[gk]
		var n := arr.size()
		if int(_riv_sorted_n.get(gk, 0)) == n:
			continue
		if n > 1:
			var packed: Array = []
			packed.resize(n)
			for i in n:
				var si: int = arr[i]
				var p := si * RIV_PRE_STRIDE
				var mb := minf(pre[p + 5], pre[p + 6])
				var key_mm := int(floor(clampf(mb + 20000.0, 0.0, 60000.0) * 1000.0))
				packed[i] = (key_mm << 24) | si
			packed.sort()
			for i in n:
				arr[i] = int(packed[i]) & 0xFFFFFF
		_riv_sorted_n[gk] = n
	_riv_dirty_cells.clear()


func _riv_add(ax: float, az: float, bx: float, bz: float, ha: float, hb: float, reach: float, half := RIV_HALF) -> void:
	var si := riv_seg.size() / RIV_STRIDE
	var o := si * RIV_STRIDE
	riv_seg.append(ax)
	riv_seg.append(az)
	riv_seg.append(bx)
	riv_seg.append(bz)
	riv_seg.append(ha)
	riv_seg.append(hb)
	riv_seg.append(reach)
	riv_seg.append(half)
	# derive _riv_pre from the exact float32 values stored in riv_seg so cold and cached runs are 100% bit-identical
	var fax := riv_seg[o]
	var faz := riv_seg[o + 1]
	var fdx := riv_seg[o + 2] - fax
	var fdz := riv_seg[o + 3] - faz
	var fha := riv_seg[o + 4]
	var fhb := riv_seg[o + 5]
	var freach := riv_seg[o + 6]
	var fhalf := riv_seg[o + 7]
	var ll := fdx * fdx + fdz * fdz
	_riv_pre.append(fax)
	_riv_pre.append(faz)
	_riv_pre.append(fdx)
	_riv_pre.append(fdz)
	_riv_pre.append(maxf(ll, 1e-6))
	_riv_pre.append(fha)
	_riv_pre.append(fhb)
	_riv_pre.append(freach)
	_riv_pre.append(freach * freach)
	_riv_pre.append(fhalf)
	_riv_pre.append(maxf(RIV_GRADE, 1.5 * absf(fha - fhb) / maxf(sqrt(ll), 1.0)))
	_riv_pre.append(RIV_FADE + RIV_FADE_K * (freach - fhalf - 40.0 - RIV_FADE) / RIV_FADE_DENOM)
	for cj in range(floori((minf(az, bz) - reach) / RIV_CELL), floori((maxf(az, bz) + reach) / RIV_CELL) + 1):
		for ci in range(floori((minf(ax, bx) - reach) / RIV_CELL), floori((maxf(ax, bx) + reach) / RIV_CELL) + 1):
			var key := ci * 65536 + cj
			if _riv_building:
				var a: Variant = _riv_build_grid.get(key)
				if a == null:
					_riv_build_grid[key] = [si]
				else:
					(a as Array).append(si)
				_riv_dirty_cells[key] = true
			else:
				if not riv_grid.has(key):
					riv_grid[key] = PackedInt32Array()
				var arr: PackedInt32Array = riv_grid[key]
				arr.append(si)
				riv_grid[key] = arr


func _riv_cells(x0: float, z0: float, x1: float, z1: float) -> bool:
	# a far chunk (kilometres of cells): its overlap with the beds' box answers (scanning every cell under it cost 7 ms)
	if (x1 - x0) * (z1 - z0) > 64.0 * RIV_CELL * RIV_CELL:
		return true
	for cj in range(floori(z0 / RIV_CELL), floori(z1 / RIV_CELL) + 1):
		for ci in range(floori(x0 / RIV_CELL), floori(x1 / RIV_CELL) + 1):
			if riv_grid.has(ci * 65536 + cj):
				return true
	return false


## THE RIVERS REACH THEIR ENDS (the owner, 2026-12-08: "make sure all rivers reach their destination / origin completely, i spy
## some disconnected segments too esp alph at lake erehwon"). A river's mouth that is not in water (a lake's, under its level) or
## on another river is walked on downhill (the steepest of 16 ways within 70 degrees of its course, 12 m a step) until it is,
## for at most 5 km; a river whose source lies within 400 m of a lake no lower than its source is that lake's outlet, and is run
## back to the lake's water (and 16 m into it). Returns {id: {mouth: metres added, mouth_to: what it reached, source: metres}}
var riv_ends := {}
const END_STEP := 12.0
const END_MAX := 170                 # 2 km: a mouth that finds no water by then ends where it was, in a pond
const POND_R := 16.0
const FLATS_PAD := 80.0
const OUTLET_SILL := 6.0                # in the raised basin an outlet may start this far over its lake (the Ālph's sill: 2.3 m over Erehwon)
const SOURCE_INTO := 60.0               # an outlet's line starts this far out in its lake's water
const OUTLET_RISE := 3.0                # an outlet's line from its lake to the river's source never rises more than this over the
                                        # lake's level (xa_oidong_sites's scarp set Jeḍ Ḍrāi's source level with the Great
                                        # Cataract's pool 440 m off, over the cauldron's wall: its bed, the pool's, cut a trench
                                        # 350 m deep whose banks reached Strongbow, 575 m from Keb Riwā)
const RIVER_NEAR := 24.0


## the ground along the straight line from a to b stays under `top` (sampled every 8 m)
func _outlet_clear(a: Vector2, b: Vector2, top: float, lt: Variant = null) -> bool:
	var n := maxi(int(ceil(a.distance_to(b) / 8.0)), 1)
	for k in range(n + 1):
		var p := a.lerp(b, float(k) / float(n))
		if height_at(p.x, p.y, lt) > top:
			return false
	return true


func _wet(p: Vector2, lt: Variant = null) -> bool:
	var hp := height_at(p.x, p.y, lt)
	var L := lake_at(p.x, p.y, lt, hp)
	return not L.is_empty() and hp < float(L["level"])


func _near_river(p: Vector2, skip: String) -> bool:
	for S_v: Variant in region_streams:
		var S: Dictionary = S_v
		if str(S["id"]) == skip or not str(S["id"]).begins_with("xd.river."):
			continue
		var b: Array = S["box"]
		if p.x < float(b[0]) - RIVER_NEAR or p.x > float(b[2]) + RIVER_NEAR or p.y < float(b[1]) - RIVER_NEAR or p.y > float(b[3]) + RIVER_NEAR:
			continue
		var pts: Array = S["pts"]
		for q in range(pts.size() - 1):
			var a := Vector2(float(pts[q][0]), float(pts[q][1]))
			var c := Vector2(float(pts[q + 1][0]), float(pts[q + 1][1]))
			if Geometry2D.get_closest_point_to_segment(p, a, c).distance_to(p) < RIVER_NEAR:
				return true
	return false


func _connect_rivers(lt: Variant = null) -> Dictionary:
	var out := {}
	for S_v: Variant in region_streams:
		var S: Dictionary = S_v
		var id := str(S["id"])
		if not id.begins_with("xd.river."):
			continue
		var pts: Array = S["pts"]
		if pts.size() < 2:
			continue
		var rec := {"mouth": 0.0, "mouth_to": "water", "source": 0.0}
		# the mouth
		var e := Vector2(float(pts[-1][0]), float(pts[-1][1]))
		var dirv := (e - Vector2(float(pts[-3][0]), float(pts[-3][1]))).normalized()
		if _wet(e, lt):
			rec["mouth_to"] = "water"
		elif _near_river(e, id):
			rec["mouth_to"] = "river"
		else:
			var added := 0
			var h := height_at(e.x, e.y, lt)
			var reached := "none"
			while added < END_MAX:
				var best := Vector2.INF
				var bh := INF
				for k in 16:
					var ang := TAU * float(k) / 16.0
					var dv := Vector2(cos(ang), sin(ang))
					if dv.dot(dirv) < cos(deg_to_rad(70.0)):
						continue
					var q := e + dv * END_STEP
					var hq := height_at(q.x, q.y, lt)
					if hq < bh:
						bh = hq
						best = q
				if best == Vector2.INF or bh > h + 0.3:
					reached = "a hollow"
					break
				dirv = (best - e).normalized()
				e = best
				h = minf(h, bh)
				pts.append([e.x, e.y])
				added += 1
				if _wet(e, lt):
					reached = "water"
					break
				if _near_river(e, id):
					reached = "river"
					break
			if reached == "none":
				pts.resize(pts.size() - added)       # walked 2 km and met no water: back to its own end
				e = Vector2(float(pts[-1][0]), float(pts[-1][1]))
				added = 0
				reached = "a hollow"
			if added > 2:
				# the walk turns in sixteenths of a circle, 12 m a step: on a steep slope a 22-degree kink put the inner bank 12 m
				# out on the bed a few metres on and lower (xd.river.15's walked mouth: 88% channelled). Eased over three passes
				var i0 := pts.size() - added
				for _pass in 3:
					var sm: Array = []
					for q in range(i0, pts.size() - 1):
						var pa: Array = pts[q - 1]
						var pc: Array = pts[q + 1]
						sm.append([(float(pa[0]) + 2.0 * float(pts[q][0]) + float(pc[0])) * 0.25, (float(pa[1]) + 2.0 * float(pts[q][1]) + float(pc[1])) * 0.25])
					for q in range(i0, pts.size() - 1):
						pts[q] = sm[q - i0]
			if reached == "a hollow":
				# a river with no way on ends in a pond (a closed basin's water): a bowl dug at its end, a laguna in it
				var lvl := height_at(e.x, e.y, lt) + 0.6
				add_basin(e, POND_R, lvl, 2.4, 30.0)
				add_laguna("xd.pond.%s" % id, lvl - 0.3, [e.x - POND_R * 2.0, e.y - POND_R * 2.0, e.x + POND_R * 2.0, e.y + POND_R * 2.0])
				reached = "a pond"
			rec["mouth"] = added * END_STEP
			rec["mouth_to"] = reached
		# THE FLATS: a river whose last stretch runs on ground under the level of the lake it ends in (the bake's rows stop short
		# of the low shore: Lake Erehwon's at rivers 3 and 4 lie 2-5 m under its level for over a kilometre) runs in that lake's
		# water there: the lake laid over the stretch, up to where the ground rises over its level
		var em := Vector2(float(pts[-1][0]), float(pts[-1][1]))
		var LM := lake_at(em.x, em.y, lt)
		if not LM.is_empty() and str(rec["mouth_to"]) == "water":
			var lvl := float(LM["level"])
			var fb := [INF, INF, -INF, -INF]
			var nf := 0
			for q in range(pts.size() - 1, -1, -1):
				var pq := Vector2(float(pts[q][0]), float(pts[q][1]))
				var hpq := height_at(pq.x, pq.y, lt)
				var lq := lake_at(pq.x, pq.y, lt, hpq)
				if not lq.is_empty():
					continue
				if hpq >= lvl:
					break
				fb = [minf(fb[0], pq.x), minf(fb[1], pq.y), maxf(fb[2], pq.x), maxf(fb[3], pq.y)]
				nf += 1
			if nf > 0:
				add_laguna("xd.flats.%s" % id, lvl, [fb[0] - FLATS_PAD, fb[1] - FLATS_PAD, fb[2] + FLATS_PAD, fb[3] + FLATS_PAD])
				rec["flats"] = nf
		# the source: a lake's outlet
		var s0 := Vector2(float(pts[0][0]), float(pts[0][1]))
		if not _wet(s0, lt):
			var hs := height_at(s0.x, s0.y, lt)
			# the raised basin's sill (theo_fill_h) stands a few metres over Erehwon where the Ālph leaves it: there an outlet may
			# start over its lake's level (the bed is cut through the sill to the lake); elsewhere only a lake at or over the source
			var sill := OUTLET_SILL if fill_on and s0.x > float(fill_box[0]) and s0.x < float(fill_box[2]) and s0.y > float(fill_box[1]) and s0.y < float(fill_box[3]) else 0.5
			var hit := Vector2.INF
			for r in range(16, 416, 16):
				for k in 32:
					var ang := TAU * float(k) / 32.0
					var q := s0 + Vector2(cos(ang), sin(ang)) * float(r)
					var hq := height_at(q.x, q.y, lt)
					var L := lake_at(q.x, q.y, lt, hq)
					if not L.is_empty() and float(L["level"]) >= hs - sill and hq < float(L["level"]) \
							and _outlet_clear(s0, q, float(L["level"]) + sill + OUTLET_RISE, lt):
						hit = q
						break
				if hit != Vector2.INF:
					break
			if hit != Vector2.INF:
				var into := hit + (hit - s0).normalized() * SOURCE_INTO
				# where the river's first course runs back alongside the outlet's line (xd.river.7 ran 300 m down beside it and
				# back, its bank on its own other arm), the outlet joins it at the last such point and the loop is dropped
				var j := 0
				var run := 0.0
				for q in range(1, pts.size()):
					var pq := Vector2(float(pts[q][0]), float(pts[q][1]))
					run += pq.distance_to(Vector2(float(pts[q - 1][0]), float(pts[q - 1][1])))
					if run > 1500.0:
						break
					if Geometry2D.get_closest_point_to_segment(pq, into, s0).distance_to(pq) < RIVER_NEAR:
						j = q
				if j > 0:
					pts = pts.slice(j)
					s0 = Vector2(float(pts[0][0]), float(pts[0][1]))
					rec["source_trim"] = j
				var L2 := s0.distance_to(into)
				var n := int(ceil(L2 / 8.0))
				var pre: Array = []
				for k in range(n):
					var t := float(k) / float(n)
					var q2 := into.lerp(s0, t)
					pre.append([q2.x, q2.y])
				pts = pre + pts
				rec["source"] = L2
		S["pts"] = pts
		var bx := [INF, INF, -INF, -INF]
		for p_v: Variant in pts:
			bx = [minf(bx[0], float(p_v[0])), minf(bx[1], float(p_v[1])), maxf(bx[2], float(p_v[0])), maxf(bx[3], float(p_v[1]))]
		S["box"] = bx
		out[id] = rec
	# the ribbons are drawn again from the lines as they are now
	for sid_v: Variant in _stream_nodes.keys():
		(_stream_nodes[sid_v] as Node).queue_free()
	_stream_nodes.clear()
	_last_water = Vector2(INF, INF)
	return out


## the rivers across the raised basin wander (the bake drew them straight under the reservoir's water): a sideways sway of
## MEANDER_A metres a MEANDER_L, eased in from the basin's edges and kept off the lakes' water
const MEANDER_A := 30.0
const MEANDER_L := 380.0
const GORGE_SWAY := 2.0                # the Ḍhom Ḍrāi's gorge: 60 m a bend
const MEANDER_BOX := [5100.0, -2640.0, 11180.0, 2160.0]  # the 1:30 box [4350, -2600, 8300, 900] carried to 1:20: the basin and the slopes east of it (the Āis Drāi's lower course)


func _meander_rivers(lt: Variant = null) -> void:
	for S_v: Variant in region_streams:
		var S: Dictionary = S_v
		if not str(S["id"]).begins_with("xd.river."):
			continue
		var pts: Array = S["pts"]
		var acc := 0.0
		var outp: Array = []
		var w_prev := 0.0
		for q in range(pts.size()):
			var p := Vector2(float(pts[q][0]), float(pts[q][1]))
			if q > 0:
				acc += p.distance_to(Vector2(float(pts[q - 1][0]), float(pts[q - 1][1])))
			var e := minf(minf(p.x - MEANDER_BOX[0], MEANDER_BOX[2] - p.x), minf(p.y - MEANDER_BOX[1], MEANDER_BOX[3] - p.y))
			var w := smoothstep(0.0, 300.0, e)
			if w > 0.0 and _wet(p, lt):
				w = 0.0
			# eased along the line too, so a lake's edge does not kink it
			w = lerpf(w_prev, w, 0.08) if q > 0 else w
			w_prev = w
			if w <= 0.001 or q == 0 or q == pts.size() - 1:
				outp.append([p.x, p.y])
				continue
			var a := Vector2(float(pts[maxi(q - 2, 0)][0]), float(pts[maxi(q - 2, 0)][1]))
			var b := Vector2(float(pts[mini(q + 2, pts.size() - 1)][0]), float(pts[mini(q + 2, pts.size() - 1)][1]))
			var d := (b - a).normalized()
			# the Ḍhom Ḍrāi's gorge from the 4th lake down to Lake Theodiga winds more (the owner, 2026-12-08: "make the
			# straight-running river that carves a gorge to lake theodiga be a bit more sinuous")
			var amp := MEANDER_A * (GORGE_SWAY if str(S["id"]) == UPPER_RIVER else 1.0)
			var wl := MEANDER_L * (1.35 if str(S["id"]) == UPPER_RIVER else 1.0)
			var off := amp * w * (sin(TAU * acc / wl) + 0.35 * sin(TAU * acc / (wl * 0.43) + 1.1) + 0.2 * sin(TAU * acc / (wl * 2.7) + 2.3))
			var m := p + Vector2(-d.y, d.x) * off
			outp.append([m.x, m.y])
		S["pts"] = outp


## inside the dam's canyon block (its ends, out to the plateau sheets' edge): the river carve leaves it to the page
func _in_dam_block(x: float, z: float) -> bool:
	var q := dam_uw(x, z)
	return q.y > DAM_W0 and q.y < DAM_W1 and absf(q.x) < DAM_UO


## THE ĀLPH FROM THE CASCADE'S FOOT (the owner, 2026-12-16: "the theodiga stream doesn't connect to the river. we need to
## reconcile and visually unify them seamlessly"): the region's streams stop in the dam's block, and the page drew its own river
## there, from its pool under the cascade 357 m down the canyon on the page's water: it ended 95 m short of where the Ālph's ribbon
## began again, 60 m to one side of it, in another colour and current. xa_dam.join_river sets the page's river's course here as
## the Ālph's lead ({id, pts: [[x, z, level, width]...]}, the scene frame, from the cascade's foot) and removes the page's river
## and pool; stream_runs puts the lead ahead of the run that leaves the block, so one ribbon runs from the cascade down the gorge
const LEAD_GAP := 20.0                # the lead stops this short of the run's first row (along the canyon)
const LEAD_STEP := 20.0               # its rows this far apart
const LEAD_EASE := 260.0              # over its last this, it eases from the page's course onto the run's line
func stream_runs(S: Dictionary) -> Array:
	var runs: Array = super(S)
	if dam.is_empty() or not dam.has("lead"):
		return runs
	var lead: Dictionary = dam["lead"]
	if str(S.get("id", "")) != str(lead["id"]):
		return runs
	var ri := _lead_run(runs)
	if ri >= 0:
		var rows: Array = lead["rows"] if lead.has("rows") else _lead_rows(runs[ri], S)
		runs[ri] = rows + (runs[ri] as Array)
	return runs


## the eased lead, set once (xa_dam.join_river, after the lead): what the ribbon draws and the flora keep out of. Its rows
func ease_dam_lead() -> int:
	if dam.is_empty() or not dam.has("lead"):
		return 0
	var lead: Dictionary = dam["lead"]
	for S_v: Variant in region_streams:
		var S: Dictionary = S_v
		if str(S["id"]) != str(lead["id"]):
			continue
		var runs: Array = super.stream_runs(S)
		var ri := _lead_run(runs)
		if ri >= 0:
			lead["rows"] = _lead_rows(runs[ri], S)
			return (lead["rows"] as Array).size()
	return 0


## the run leaving the block (it starts just below its downstream end, in the canyon), or -1
func _lead_run(runs: Array) -> int:
	for ri in runs.size():
		var p0: Array = (runs[ri] as Array)[0]
		var q0 := dam_uw(float(p0[0]), float(p0[1]))
		if q0.y >= DAM_W1 - 60.0 and q0.y <= DAM_W1 + 200.0 and absf(q0.x) <= DAM_UO:
			return ri
	return -1


## the lead's rows ahead of `run`: every LEAD_STEP from the head to LEAD_GAP short of the run's first row, on the page's course
## eased over LEAD_EASE onto the run's line (its side and width), so the two meet in a bend, not at a corner (the page's river
## ended 60 m to one side of it). Each [x, z, level, width] (no width where the run's rows have none)
func _lead_rows(run: Array, S: Dictionary) -> Array:
	var lead: Dictionary = dam["lead"]
	var p0: Array = run[0]
	var q0 := dam_uw(float(p0[0]), float(p0[1]))
	var has_w := p0.size() > 3
	var lw: Array = []
	for L_v: Variant in (lead["pts"] as Array):
		var L: Array = L_v
		var ql := dam_uw(float(L[0]), float(L[1]))
		lw.append([ql.y, ql.x, float(L[2]), float(L[3])])
	# the run's line carried back up the canyon
	var p1: Array = run[mini(3, run.size() - 1)]
	var q1 := dam_uw(float(p1[0]), float(p1[1]))
	var du := (q1.x - q0.x) / maxf(q1.y - q0.y, 1.0)
	var w_run := float(p0[3]) if has_w else float(S.get("w", 30.0))
	var rows: Array = []
	var w_end := q0.y - LEAD_GAP
	var w0 := float(lw[0][0])
	var nr := maxi(int(ceil((w_end - w0) / LEAD_STEP)), 1)
	var j := 0
	for k in range(nr + 1):
		var w := lerpf(w0, w_end, float(k) / float(nr))
		while j < lw.size() - 2 and float(lw[j + 1][0]) < w:
			j += 1
		var A: Array = lw[j]
		var B: Array = lw[mini(j + 1, lw.size() - 1)]
		var t := clampf((w - float(A[0])) / maxf(float(B[0]) - float(A[0]), 1e-3), 0.0, 1.0)
		var e := smoothstep(w_end - LEAD_EASE, w_end, w)
		var u := lerpf(lerpf(float(A[1]), float(B[1]), t), q0.x + du * (w - q0.y), e)
		var wd := lerpf(lerpf(float(A[3]), float(B[3]), t), w_run, e)
		var pp: Vector2 = (dam["c"] as Vector2) + (dam["n"] as Vector2) * u + (dam["d"] as Vector2) * w
		# the level: the lead's (the head under the pool) along it, else the ground (as its rows past the head's run are)
		var lv := lerpf(float(A[2]), float(B[2]), t) if w <= float(lw[lw.size() - 1][0]) else height_at(pp.x, pp.y)
		rows.append([pp.x, pp.y, lv, wd] if has_w else [pp.x, pp.y, lv])
	return rows


## within `pad` m of the lead's water (the flora's keep-out in the block, where the carved beds are not the water)
func _in_dam_lead(x: float, z: float, pad: float) -> bool:
	if not dam.has("lead"):
		return false
	var ld: Dictionary = dam["lead"]
	var lp: Array = ld["rows"] if ld.has("rows") else ld["pts"]
	var p := Vector2(x, z)
	for i in range(lp.size() - 1):
		var a := Vector2(float(lp[i][0]), float(lp[i][1]))
		var b := Vector2(float(lp[i + 1][0]), float(lp[i + 1][1]))
		var ab := b - a
		var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
		var wa := float(lp[i][3]) if (lp[i] as Array).size() > 3 else 30.0
		var wb := float(lp[i + 1][3]) if (lp[i + 1] as Array).size() > 3 else 30.0
		var r := lerpf(wa, wb, t) * 0.5 + pad
		if p.distance_squared_to(a + ab * t) < r * r:
			return true
	return false


## the ground at (x, z) under every bed near it: its flat, its banks, a steep foot at the reach (the cut's edge meets the ground)
## whether (x, z) stands on the table behind a step's lip while the bed is well under it: the beds below a fall leave the cliff
## behind it alone (their banks, RIV_GRADE over ~100 m, ate a ramp 100 m back into the Great Cataract's lip: the 500 m probe)
## The highest bed that is left alone there (one at or under it is): once a point, not once a river's segment
func _behind_step(x: float, z: float) -> float:
	var top := -INF
	for S: Dictionary in steps:
		var v := Vector2(x, z) - (S["lip"] as Vector2)
		if absf(v.x) > 1500.0 or absf(v.y) > 1500.0:
			continue
		var d: Vector2 = S["d"]
		if v.dot(d) < -1.0 and absf(v.dot(Vector2(-d.y, d.x))) < float(S["half"]) + float(S["depth"]) * float(S.get("flank_k", 1.6)) + 60.0:
			top = maxf(top, float(S["lip_h"]) - 10.0)
	return top


func river_h(x: float, z: float, h: float) -> float:
	return _river_h_build(x, z, h, not steps.is_empty()) if _riv_building else _river_h_ex(x, z, h, not steps.is_empty())


func _river_h_ex(x: float, z: float, h: float, check_steps: bool) -> float:
	if _riv_building:
		return _river_h_build(x, z, h, check_steps)
	var key := floori(x / RIV_CELL) * 65536 + floori(z / RIV_CELL)
	var lst: Variant = riv_grid.get(key)
	if lst == null:
		return h
	# the dam's block is the page's canyon: its floor is the Ālph's bed there and its walls stand sheer behind the faces
	if not dam.is_empty() and _in_dam_block(x, z):
		return h
	var h0 := h
	var behind := _behind_step(x, z) if check_steps else -INF
	var segs: PackedInt32Array = lst
	var pre: PackedFloat32Array = _riv_pre
	for si in segs:
		var p := si * RIV_PRE_STRIDE
		var ha := pre[p + 5]
		var hb := pre[p + 6]
		if ha >= h and hb >= h:
			# riv_grid cells are sorted by ascending min(ha, hb) to 1 mm: once above h + 0.002, no later segment can lower h
			if ha >= h + 0.002 and hb >= h + 0.002:
				break
			continue
		if ha <= behind and hb <= behind:
			continue
		var ax := pre[p]
		var az := pre[p + 1]
		var dx := pre[p + 2]
		var dz := pre[p + 3]
		var t := clampf(((x - ax) * dx + (z - az) * dz) / pre[p + 4], 0.0, 1.0)
		var px := ax + dx * t - x
		var pz := az + dz * t - z
		var d2 := px * px + pz * pz
		if d2 >= pre[p + 8]:
			continue
		var bed := lerpf(ha, hb, t)
		if bed <= behind or bed >= h:
			continue
		var d := sqrt(d2)
		var reach := pre[p + 7]
		var cone := bed + maxf(d - pre[p + 9], 0.0) * pre[p + 10]
		h = minf(h, lerpf(minf(h0, cone), h0, smoothstep(reach - pre[p + 11], reach, d)))
	return h


func _river_h_build(x: float, z: float, h: float, check_steps: bool) -> float:
	var key := floori(x / RIV_CELL) * 65536 + floori(z / RIV_CELL)
	var lst: Variant = _riv_build_grid.get(key)
	if lst == null:
		return h
	if not dam.is_empty() and _in_dam_block(x, z):
		return h
	var h0 := h
	var behind := _behind_step(x, z) if check_steps else -INF
	var segs: Array = lst
	var pre: PackedFloat32Array = _riv_pre
	var sn := int(_riv_sorted_n.get(key, 0))
	var n_s := segs.size()
	# check newly appended (unsorted) tail first (usually the lowest overrides), then sorted prefix with exact early break
	for idx in range(n_s - 1, sn - 1, -1):
		var si: int = segs[idx]
		var p := si * RIV_PRE_STRIDE
		var ha := pre[p + 5]
		var hb := pre[p + 6]
		if ha >= h and hb >= h:
			continue
		if ha <= behind and hb <= behind:
			continue
		var ax := pre[p]
		var az := pre[p + 1]
		var dx := pre[p + 2]
		var dz := pre[p + 3]
		var t := clampf(((x - ax) * dx + (z - az) * dz) / pre[p + 4], 0.0, 1.0)
		var px := ax + dx * t - x
		var pz := az + dz * t - z
		var d2 := px * px + pz * pz
		if d2 >= pre[p + 8]:
			continue
		var bed := lerpf(ha, hb, t)
		if bed <= behind or bed >= h:
			continue
		var d := sqrt(d2)
		var reach := pre[p + 7]
		var cone := bed + maxf(d - pre[p + 9], 0.0) * pre[p + 10]
		h = minf(h, lerpf(minf(h0, cone), h0, smoothstep(reach - pre[p + 11], reach, d)))
	for idx in sn:
		var si: int = segs[idx]
		var p := si * RIV_PRE_STRIDE
		var ha := pre[p + 5]
		var hb := pre[p + 6]
		if ha >= h and hb >= h:
			if ha >= h + 0.002 and hb >= h + 0.002:
				break
			continue
		if ha <= behind and hb <= behind:
			continue
		var ax := pre[p]
		var az := pre[p + 1]
		var dx := pre[p + 2]
		var dz := pre[p + 3]
		var t := clampf(((x - ax) * dx + (z - az) * dz) / pre[p + 4], 0.0, 1.0)
		var px := ax + dx * t - x
		var pz := az + dz * t - z
		var d2 := px * px + pz * pz
		if d2 >= pre[p + 8]:
			continue
		var bed := lerpf(ha, hb, t)
		if bed <= behind or bed >= h:
			continue
		var d := sqrt(d2)
		var reach := pre[p + 7]
		var cone := bed + maxf(d - pre[p + 9], 0.0) * pre[p + 10]
		h = minf(h, lerpf(minf(h0, cone), h0, smoothstep(reach - pre[p + 11], reach, d)))
	return h


## in a carved river's water, or within `pad` m of its edge (the water's half-width is the bed's less the metre riv_half adds).
## The flora's keep-out: the baked wet field is a 32 m grid that knows nothing of the meanders or the widths (2026-12-15: the
## widened Solṭ Siṭrīm had trees and flowers standing in it). Read-only after carve_rivers: safe on the flora's workers
func in_river(x: float, z: float, pad: float) -> bool:
	if not riv_on:
		return false
	if not dam.is_empty() and _in_dam_block(x, z):
		return _in_dam_lead(x, z, pad)
	var key := floori(x / RIV_CELL) * 65536 + floori(z / RIV_CELL)
	var lst: Variant = _riv_build_grid.get(key) if _riv_building else riv_grid.get(key)
	if lst == null:
		return false
	if _riv_building:
		for si_v: Variant in (lst as Array):
			var si: int = si_v
			var o := si * RIV_STRIDE
			var ax := riv_seg[o]
			var az := riv_seg[o + 1]
			var dx := riv_seg[o + 2] - ax
			var dz := riv_seg[o + 3] - az
			var t := clampf(((x - ax) * dx + (z - az) * dz) / maxf(dx * dx + dz * dz, 1e-6), 0.0, 1.0)
			var px := ax + dx * t - x
			var pz := az + dz * t - z
			var r := riv_seg[o + 7] - 1.0 + pad
			if px * px + pz * pz < r * r:
				return true
		return false
	for si in (lst as PackedInt32Array):
		var o := si * RIV_STRIDE
		var ax := riv_seg[o]
		var az := riv_seg[o + 1]
		var dx := riv_seg[o + 2] - ax
		var dz := riv_seg[o + 3] - az
		var t := clampf(((x - ax) * dx + (z - az) * dz) / maxf(dx * dx + dz * dz, 1e-6), 0.0, 1.0)
		var px := ax + dx * t - x
		var pz := az + dz * t - z
		var r := riv_seg[o + 7] - 1.0 + pad
		if px * px + pz * pz < r * r:
			return true
	return false


## whether (x, z) lies on a river's bed or its lower bank: within RIV_BED_KEEP of the line of a segment river_h cuts there
## (pure). Wider than RIV_HALF: carve_rivers' lines are the streams' smoothed, a few metres off the drawn line in places.
## A river widened past RIV_HALF (river_widths: the segment's own half-width) keeps the same margin past its own bed
const RIV_BED_KEEP := 10.0
func river_in_bed(x: float, z: float) -> bool:
	var key := floori(x / RIV_CELL) * 65536 + floori(z / RIV_CELL)
	var lst: Variant = _riv_build_grid.get(key) if _riv_building else riv_grid.get(key)
	if lst == null:
		return false
	if not dam.is_empty() and _in_dam_block(x, z):
		return false
	if _riv_building:
		for si_v: Variant in (lst as Array):
			var si: int = si_v
			var o := si * RIV_STRIDE
			var ax := riv_seg[o]
			var az := riv_seg[o + 1]
			var dx := riv_seg[o + 2] - ax
			var dz := riv_seg[o + 3] - az
			var t := clampf(((x - ax) * dx + (z - az) * dz) / maxf(dx * dx + dz * dz, 1e-6), 0.0, 1.0)
			var px := ax + dx * t - x
			var pz := az + dz * t - z
			var keep := maxf(RIV_BED_KEEP, riv_seg[o + 7] + RIV_BED_KEEP - RIV_HALF)
			if px * px + pz * pz < keep * keep:
				if not steps.is_empty() and lerpf(riv_seg[o + 4], riv_seg[o + 5], t) <= _behind_step(x, z):
					continue
				return true
		return false
	for si in (lst as PackedInt32Array):
		var o := si * RIV_STRIDE
		var ax := riv_seg[o]
		var az := riv_seg[o + 1]
		var dx := riv_seg[o + 2] - ax
		var dz := riv_seg[o + 3] - az
		var t := clampf(((x - ax) * dx + (z - az) * dz) / maxf(dx * dx + dz * dz, 1e-6), 0.0, 1.0)
		var px := ax + dx * t - x
		var pz := az + dz * t - z
		var keep := maxf(RIV_BED_KEEP, riv_seg[o + 7] + RIV_BED_KEEP - RIV_HALF)
		if px * px + pz * pz < keep * keep:
			if not steps.is_empty() and lerpf(riv_seg[o + 4], riv_seg[o + 5], t) <= _behind_step(x, z):
				continue
			return true
	return false


## RAPIDS AND ROCKS (the owner, 2026-12-15: "adding rocks + rapids in certain regions"). A reach's water follows its bed's fall,
## as Montgomery and Buffington sort mountain channels: under RAP_S0 a plane bed or pools, running clear; from RAP_S0 riffles,
## a few stones breaking the surface; toward RAP_S1 rapids, boulders strewn across a cascade; over RAP_STEP step-pools, lines of
## boulders across the channel with a pool under each. The fall is the carved bed's over RAP_RUN m, times a slow wander along
## each river (0.55..1.25 over RAP_WANDER m), so the rapids come in stretches: a steep reach here runs smoother, a gentler one
## there stonier. The rocks are not ground (height_at, the walker, the sward and the flora keep the bed): the ribbons' flow bake
## reads them as what stands in the water (water_ground_at), so its pillows, wakes and turned current follow them, and each
## stream's holder draws them (_stream_extras). Sizes go with the river's width and the reach's strength. --no-rapids: bare beds
const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const Landforms := preload("res://krator/biome_testbed_landforms.gd")   # its icoboulder, the rapids' rocks
const RockAO := preload("res://krator/rock_contact_ao.gd")              # the rocks' contact shade
const RAP_S0 := 0.02
const RAP_S1 := 0.07
const RAP_STEP := 0.11
const RAP_RUN := 80.0
const RAP_WANDER := 500.0
const RAP_SEED := 20261215
const ROCK_STRIDE := 8                  # x, z, radius (along its x), its z/x ratio, base y, top y, yaw, the reach's strength
const ROCK_CELL := 64.0
const ROCK_CLEAR := 0.24                # the ribbon's water over its bed (eh_region_ground's stream lift)
const ROCK_MAX := 1600                  # a river's most
const ROCK_KINDS := 4
var rocks := PackedFloat32Array()
var rock_grid := {}                     # cell key -> PackedInt32Array of rock indices
var rock_of := {}                       # river id -> PackedInt32Array of its rocks
var rapid_k := {}                       # river id -> PackedFloat32Array: each knot's strength 0..1, and its fall (rapid_fall)
var rapid_fall := {}
static var _rock_meshes: Array = []


func _wander(ri: int, t: float) -> float:
	var i := floori(t)
	var a := KRand.unit(KRand.cell(RAP_SEED, ri, i))
	var b := KRand.unit(KRand.cell(RAP_SEED, ri, i + 1))
	return lerpf(a, b, smoothstep(0.0, 1.0, t - float(i)))


func river_rapids(lt: Variant = null) -> void:
	rocks = PackedFloat32Array()
	rock_grid = {}
	rock_of = {}
	rapid_k = {}
	rapid_fall = {}
	if not riv_on or OS.get_cmdline_user_args().has("--no-rapids"):
		return
	var t0 := Time.get_ticks_usec()
	var ri := 0
	for S_v: Variant in region_streams:
		var S: Dictionary = S_v
		var id := str(S["id"])
		if not has_bed(id):
			continue
		ri += 1
		var pts: Array = S["pts"]
		var n := pts.size()
		if n < 3:
			continue
		var wq: Variant = S.get("wq")
		var has_wq := wq is PackedFloat32Array and (wq as PackedFloat32Array).size() == n
		# the arc length, and the carved bed at each knot (NAN off the carve: a lake, a site, the dam's block)
		var s_at := PackedFloat32Array()
		s_at.resize(n)
		var bed := PackedFloat32Array()
		bed.resize(n)
		for k in n:
			var x := float(pts[k][0])
			var z := float(pts[k][1])
			if k > 0:
				s_at[k] = s_at[k - 1] + Vector2(x - float(pts[k - 1][0]), z - float(pts[k - 1][1])).length()
			var hb := river_h(x, z, 1.0e6)
			bed[k] = hb if hb < 1.0e5 and (not _has_lake_cand(x, z) or lake_at(x, z, lt, hb).is_empty()) and _site_at(x, z).is_empty() else NAN
		var K := PackedFloat32Array()
		K.resize(n)
		var F := PackedFloat32Array()
		F.resize(n)
		var j0 := 0
		var j1 := 0
		for k in n:
			while s_at[k] - s_at[j0] > RAP_RUN * 0.5:
				j0 += 1
			while j1 < n - 1 and s_at[j1] - s_at[k] < RAP_RUN * 0.5:
				j1 += 1
			var fall := 0.0
			if not is_nan(bed[j0]) and not is_nan(bed[j1]) and not is_nan(bed[k]) and s_at[j1] - s_at[j0] > 10.0:
				fall = maxf((bed[j0] - bed[j1]) / (s_at[j1] - s_at[j0]), 0.0)
			F[k] = fall * (0.55 + 0.7 * _wander(ri, s_at[k] / RAP_WANDER))
			K[k] = smoothstep(RAP_S0, RAP_S1, F[k])
		rapid_k[id] = K
		rapid_fall[id] = F
		# the rocks, station by station down the river
		var mine := PackedInt32Array()
		var s := 0.0
		var q := 0
		var st := 0
		var total := s_at[n - 1]
		while s < total and mine.size() < ROCK_MAX:
			while q < n - 2 and s_at[q + 1] <= s:
				q += 1
			var seg := maxf(s_at[q + 1] - s_at[q], 0.01)
			var t := clampf((s - s_at[q]) / seg, 0.0, 1.0)
			var kq := lerpf(K[q], K[q + 1], t)
			var fq := lerpf(F[q], F[q + 1], t)
			var w := lerpf((wq as PackedFloat32Array)[q], (wq as PackedFloat32Array)[q + 1], t) if has_wq else float(S.get("w", 6.0))
			st += 1
			if kq < 0.05 or is_nan(bed[q]) or is_nan(bed[q + 1]):
				s += 10.0
				continue
			var a2 := Vector2(float(pts[q][0]), float(pts[q][1]))
			var b2 := Vector2(float(pts[q + 1][0]), float(pts[q + 1][1]))
			var dir := (b2 - a2).normalized()
			var nrm := Vector2(-dir.y, dir.x)
			var p := a2.lerp(b2, t)
			var sp := clampf(w * lerpf(2.4, 0.9, kq), 3.0, 40.0)
			var h := KRand.cell(RAP_SEED + ri * 7919, st, 1)
			var hw := w * 0.5
			if fq > RAP_STEP:
				# a step: a line of boulders across, a little askew
				var cnt := clampi(int(w / 2.4) + 1, 2, 9)
				var r_st := clampf(w / float(cnt) * 0.45, 0.35, 2.0)
				var skew := (KRand.unit(KRand.mix32(h + 1)) - 0.5) * 0.5
				for j in cnt:
					var hj := KRand.mix32(h + 11 + j * 5)
					# (a gap in about one in four, where the step's water pours through; never the line's middle two)
					if KRand.unit(KRand.mix32(hj + 6)) < 0.25 and absi(2 * j + 1 - cnt) > 2:
						continue
					var u := ((float(j) + 0.5) / float(cnt) * 2.0 - 1.0) + (KRand.unit(hj) - 0.5) * 0.6 / float(cnt)
					var r := r_st * (0.6 + 0.8 * KRand.unit(KRand.mix32(hj + 1)))
					var ia := _rock_add(p + nrm * u * maxf(hw - r * 0.5, 0.2) + dir * (u * skew * w * 0.5 + (KRand.unit(KRand.mix32(hj + 7)) - 0.5) * r),
						r, r * (0.12 + 0.4 * KRand.unit(KRand.mix32(hj + 2))), hj, kq, dir, lt)
					if ia >= 0:
						mine.append(ia)
			else:
				# riffles and rapids: a few strewn about, more and bigger as the reach steepens and the river widens
				var cnt2 := int(floor(kq * (0.7 + w / 7.0) * (0.6 + 0.9 * KRand.unit(KRand.mix32(h + 2))) + KRand.unit(KRand.mix32(h + 3))))
				for j in cnt2:
					var hj := KRand.mix32(h + 31 + j * 7)
					var r := clampf(w * (0.035 + 0.07 * KRand.unit(hj)) * (0.8 + 0.5 * kq), 0.3, 2.2)
					var u := (KRand.unit(KRand.mix32(hj + 1)) * 2.0 - 1.0) * 0.85
					var along := (KRand.unit(KRand.mix32(hj + 2)) - 0.5) * sp
					var em := r * (0.06 + 0.45 * pow(KRand.unit(KRand.mix32(hj + 3)), 1.5) * kq)
					var ib := _rock_add(p + nrm * u * maxf(hw - r * 0.6, 0.2) + dir * along, r, em, hj, kq, dir, lt)
					if ib >= 0:
						mine.append(ib)
			s += sp
		rock_of[id] = mine
	stats["rapid_rocks"] = rocks.size() / ROCK_STRIDE
	stats["rapid_ms"] = float(Time.get_ticks_usec() - t0) / 1000.0


## a rock at p on the bed there: `r` its radius, `em` how far its top stands over the water, `down` the river's way there.
## Its index, or -1 off the carve
func _rock_add(p: Vector2, r: float, em: float, hj: int, kq: float, down: Vector2, lt: Variant = null) -> int:
	var bed := river_h(p.x, p.y, 1.0e6)
	if bed > 1.0e5 or (_has_lake_cand(p.x, p.y) and not lake_at(p.x, p.y, lt, bed).is_empty()) or not _site_at(p.x, p.y).is_empty():
		return -1
	if not dam.is_empty() and _in_dam_block(p.x, p.y):
		return -1
	# (the rocks go by the drawn line, the bed by its smoothed one: in a sharp bend a rock at the edge can miss the water)
	if not in_river(p.x, p.y, 0.3):
		return -1
	# the water over it: a ribbon's water runs straight from row to row, so below a step's lip it lies up to the lip's level,
	# over the bed there (the bed 6 m upstream, where that is higher; half the rock's radius at most, or a boulder under a
	# tall step stands up as a post: it lies under the fall's water instead)
	var wet := bed
	var up := river_h(p.x - down.x * 6.0, p.y - down.y * 6.0, 1.0e6)
	if up < 1.0e5:
		wet = clampf(up, bed, bed + 0.5 * r)
	var i := rocks.size() / ROCK_STRIDE
	rocks.append_array([p.x, p.y, r, 0.65 + 0.35 * KRand.unit(KRand.mix32(hj + 4)), bed - 0.35 * r, wet + ROCK_CLEAR + maxf(em, 0.05),
		TAU * KRand.unit(KRand.mix32(hj + 5)), kq])
	for cj in range(floori((p.y - r) / ROCK_CELL), floori((p.y + r) / ROCK_CELL) + 1):
		for ci in range(floori((p.x - r) / ROCK_CELL), floori((p.x + r) / ROCK_CELL) + 1):
			var key := ci * 65536 + cj
			var l: PackedInt32Array = rock_grid.get(key, PackedInt32Array())
			l.append(i)
			rock_grid[key] = l
	return i


## the ground with the rapids' rocks standing on it (each a dome over its footprint, an ellipse turned by its yaw): what the
## ribbons' flow bake reads as standing in the water. Read-only after river_rapids
func water_ground_at(x: float, z: float) -> float:
	var h := height_at(x, z)
	var lst: Variant = rock_grid.get(floori(x / ROCK_CELL) * 65536 + floori(z / ROCK_CELL))
	if lst == null:
		return h
	for i in (lst as PackedInt32Array):
		var o := i * ROCK_STRIDE
		var dx := x - rocks[o]
		var dz := z - rocks[o + 1]
		var c := cos(rocks[o + 6])
		var sn := sin(rocks[o + 6])
		# into the rock's own axes (Basis(UP, yaw) turns its x to (cos, 0, -sin) and its z to (sin, 0, cos))
		var lx := (dx * c - dz * sn) / rocks[o + 2]
		var lz := (dx * sn + dz * c) / (rocks[o + 2] * rocks[o + 3])
		var qq := lx * lx + lz * lz
		if qq < 1.0:
			h = maxf(h, rocks[o + 4] + (rocks[o + 5] - rocks[o + 4]) * sqrt(1.0 - qq))
	return h


func _water_ground() -> Callable:
	return Callable(self, "water_ground_at") if not rocks.is_empty() else Callable(self, "height_at")


func _water_salt(S: Dictionary) -> String:
	var mine: Variant = rock_of.get(str(S.get("id", "")))
	if rocks.is_empty() or mine == null or (mine as PackedInt32Array).is_empty():
		return ""
	var sig := 0.0
	for i in (mine as PackedInt32Array):
		sig += rocks[i * ROCK_STRIDE] * 0.001 + rocks[i * ROCK_STRIDE + 2] + rocks[i * ROCK_STRIDE + 5] * 0.01
	return ":rocks%d:%.3f" % [(mine as PackedInt32Array).size(), sig]


## the rocks' shapes: rounded boulders (krator/biome_testbed_landforms.gd), unit-sized (x and z -0.5..0.5, y 0..1), on Xanadu's rock
## (its 1K albedo, the library's karst normal and roughness, world-triplanar so a stretched boulder keeps its grain), as the
## flora's own boulders wear it (xa_flora BARK_PBR "rock")
static func rock_meshes() -> Array:
	if not _rock_meshes.is_empty():
		return _rock_meshes
	var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var m := StandardMaterial3D.new()
	m.albedo_texture = _rock_tex(repo + "/biomes/xanadu/tex/rock.albedo.webp", "albedo")
	m.albedo_color = Color(0.78, 0.76, 0.72)
	var nt: Texture2D = _rock_tex(repo + "/core/materials/library/rock.limestone.karst/normal.jpg", "normal")
	if nt != null:
		m.normal_enabled = true
		m.normal_texture = nt
		m.normal_scale = 1.1
	var rt: Texture2D = _rock_tex(repo + "/core/materials/library/rock.limestone.karst/roughness.png", "data")
	if rt != null:
		m.roughness_texture = rt
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.roughness = 0.9
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(0.45, 0.45, 0.45)
	m.uv1_triplanar_sharpness = 2.0
	# rounded, plane-cut river boulders (the testbed's icoboulder: a bevelled block stretched to a stream's rock read as a
	# post); the bevelled block where that is missing
	for k in ROCK_KINDS:
		var raw: ArrayMesh = Landforms._build_icoboulder_mesh(5 + 7 * k)
		var unit := _unit_mesh(raw, m) if raw != null and raw.get_surface_count() > 0 else null
		_rock_meshes.append(unit if unit != null else _unit_mesh(OrganicLoft.build_bevelled_rock_mesh(Vector3.ONE, 0.16 + 0.05 * float(k), m, 211 + 37 * k, 14, 9), m))
	return _rock_meshes


## a mesh's first surface fitted to the unit footprint (x and z -0.5..0.5, y 0..1; its normals carried through the stretch),
## wearing `mat`
static func _unit_mesh(src: ArrayMesh, mat: Material) -> ArrayMesh:
	var arr := src.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	if V.is_empty():
		return null
	var lo := V[0]
	var hi := V[0]
	for v in V:
		lo = lo.min(v)
		hi = hi.max(v)
	var sz := (hi - lo).max(Vector3(1e-4, 1e-4, 1e-4))
	var sc := Vector3(1.0 / sz.x, 1.0 / sz.y, 1.0 / sz.z)
	var c := Vector3((lo.x + hi.x) * 0.5, lo.y, (lo.z + hi.z) * 0.5)
	for i in V.size():
		V[i] = (V[i] - c) * sc
	arr[Mesh.ARRAY_VERTEX] = V
	if arr[Mesh.ARRAY_NORMAL] != null:
		var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		for i in N.size():
			N[i] = (N[i] / sc).normalized()
		arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TANGENT] = null
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	out.surface_set_material(0, mat)
	return out


## THE ROCKS UNDERFOOT (2026-12-15): each rock near the walker a convex shape on the walker's ground, its boulder's hull
## stretched and turned as it is drawn (_stream_extras), out to ROCK_COL_R m round the ground's window (the walker stays
## within COL_MOVE of its centre). --no-rock-collision: none
const ROCK_COL_R := 260.0
var rock_col_budget_ms := 3.0       # a frame's time adding the rocks' shapes (the test raises it for its negative)
var _rock_col_gen := 0
var _rock_col_body: StaticBody3D = null
var _rock_col_tasks: Array = []
var _rock_col_mx := Mutex.new()
var _rock_col_ready: Array = []
var _rock_col_ready_gen := -1
var _rock_col_queue: Array = []
var _rock_col_next := 0
var _rock_col_frame_max := 0.0
var _rock_col_add_frames := 0
var _rock_col_t0 := 0
var rock_collide := not OS.get_cmdline_user_args().has("--no-rock-collision")
static var _rock_hulls: Array = []


## each rock shape's hull, unit-sized as its mesh (x and z -0.5..0.5, y 0..1)
static func rock_hulls() -> Array:
	if _rock_hulls.is_empty():
		for m: ArrayMesh in rock_meshes():
			var sh := m.create_convex_shape(true, true)
			_rock_hulls.append(sh.points if sh != null else PackedVector3Array())
	return _rock_hulls


func _collision_extras(body: StaticBody3D, c: Vector2) -> void:
	if rocks.is_empty() or not rock_collide:
		return
	# OFF THE MAIN THREAD (2026-12-15, the owner: no hitch): the rocks' point sets are made by a worker (_rock_col_job, its
	# hulls read here first: a mesh's arrays come through the render server), then added a few a frame (rock_collision_step,
	# rock_col_budget_ms a frame) to this body. A move before they are all in drops the rest: the next window's start over
	rock_hulls()
	_rock_col_gen += 1
	_rock_col_body = body
	_rock_col_queue = []
	_rock_col_next = 0
	_rock_col_frame_max = 0.0
	_rock_col_add_frames = 0
	_rock_col_t0 = Time.get_ticks_usec()
	stats["rock_colliders"] = 0
	var g := _rock_col_gen
	var id := WorkerThreadPool.add_task(_rock_col_job.bind(c, g), false, "xa rock collision")
	KWorkers.track(id, "xa rock collision")
	_rock_col_tasks.append(id)


## the worker: each rock within ROCK_COL_R of c, its hull stretched and turned ([points, position]); read-only on the rocks
func _rock_col_job(c: Vector2, g: int) -> void:
	var hulls := _rock_hulls
	var seen := {}
	var out: Array = []
	var R := ROCK_COL_R
	for cj in range(floori((c.y - R) / ROCK_CELL), floori((c.y + R) / ROCK_CELL) + 1):
		for ci in range(floori((c.x - R) / ROCK_CELL), floori((c.x + R) / ROCK_CELL) + 1):
			if KWorkers.cancelled() or g != _rock_col_gen:
				return
			var lst: Variant = rock_grid.get(ci * 65536 + cj)
			if lst == null:
				continue
			for i in (lst as PackedInt32Array):
				if seen.has(i):
					continue
				seen[i] = true
				var o := i * ROCK_STRIDE
				if Vector2(rocks[o] - c.x, rocks[o + 1] - c.y).length() > R:
					continue
				var hull: PackedVector3Array = hulls[i % ROCK_KINDS]
				if hull.is_empty():
					continue
				var r := rocks[o + 2]
				var bas := Basis(Vector3.UP, rocks[o + 6]) * Basis.from_scale(Vector3(2.0 * r, rocks[o + 5] - rocks[o + 4], 2.0 * r * rocks[o + 3]))
				var pts := PackedVector3Array()
				pts.resize(hull.size())
				for k in hull.size():
					pts[k] = bas * hull[k]
				out.append([pts, Vector3(rocks[o], rocks[o + 4], rocks[o + 1])])
	_rock_col_mx.lock()
	if g == _rock_col_gen:
		_rock_col_ready = out
		_rock_col_ready_gen = g
	_rock_col_mx.unlock()


func _collision_extras_step() -> void:
	rock_collision_step()


## a frame's rocks onto the walker's ground: the worker's sets taken when done, then shapes added until the frame's budget
## is spent. Returns true while some are still to come (the tests drive it themselves with the scene's frame held still)
func rock_collision_step() -> bool:
	# joined tasks (done) let go; the newest one's sets taken
	var keep: Array = []
	for id: int in _rock_col_tasks:
		if WorkerThreadPool.is_task_completed(id):
			KWorkers.join(id, "xa rock collision")
		else:
			keep.append(id)
	_rock_col_tasks = keep
	_rock_col_mx.lock()
	if _rock_col_ready_gen == _rock_col_gen and not _rock_col_ready.is_empty():
		_rock_col_queue = _rock_col_ready
		_rock_col_next = 0
		_rock_col_ready = []
	_rock_col_mx.unlock()
	if _rock_col_next >= _rock_col_queue.size():
		return not _rock_col_tasks.is_empty()
	if _rock_col_body == null or not is_instance_valid(_rock_col_body):
		_rock_col_queue = []
		return false
	var t0 := Time.get_ticks_usec()
	while _rock_col_next < _rock_col_queue.size():
		var e: Array = _rock_col_queue[_rock_col_next]
		_rock_col_next += 1
		var sh := ConvexPolygonShape3D.new()
		sh.points = e[0]
		var cs := CollisionShape3D.new()
		cs.shape = sh
		cs.position = e[1]
		_rock_col_body.add_child(cs)
		if float(Time.get_ticks_usec() - t0) / 1000.0 >= rock_col_budget_ms:
			break
	var ms := float(Time.get_ticks_usec() - t0) / 1000.0
	_rock_col_frame_max = maxf(_rock_col_frame_max, ms)
	_rock_col_add_frames += 1
	stats["rock_collide_add_frames"] = _rock_col_add_frames
	stats["rock_colliders"] = _rock_col_next
	stats["rock_collide_frame_max_ms"] = _rock_col_frame_max
	if _rock_col_next >= _rock_col_queue.size():
		stats["rock_collide_ms"] = float(Time.get_ticks_usec() - _rock_col_t0) / 1000.0
		return not _rock_col_tasks.is_empty()
	return true


func _collision_extras_pending() -> bool:
	return not _rock_col_tasks.is_empty() or _rock_col_next < _rock_col_queue.size()


## a texture through the cook (krator/cook.gd), or null where the file is missing or an LFS pointer (xa_flora._cook_tex's guard)
static func _rock_tex(path: String, role: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_length() < 256:
		return null
	f.close()
	return KratorCook.texture_file(path, role)


## a stream's rocks, in its holder (the ribbons' frame), one MultiMesh a shape
func _stream_extras(holder: Node3D, S: Dictionary) -> void:
	var mine: Variant = rock_of.get(str(S.get("id", "")))
	if rocks.is_empty() or mine == null or (mine as PackedInt32Array).is_empty():
		return
	var meshes := rock_meshes()
	var by_kind: Array = []             # (Arrays: a packed one comes out of an Array as a copy)
	for k in ROCK_KINDS:
		by_kind.append([])
	for i in (mine as PackedInt32Array):
		(by_kind[i % ROCK_KINDS] as Array).append(i)
	var ao_buf := PackedFloat32Array()   # every rock's transform, for their contact shade (krator/rock_contact_ao.gd)
	for k in ROCK_KINDS:
		var L: Array = by_kind[k]
		if L.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[k]
		mm.instance_count = L.size()
		for j in L.size():
			var o := int(L[j]) * ROCK_STRIDE
			var r := rocks[o + 2]
			var b := Basis(Vector3.UP, rocks[o + 6]) * Basis.from_scale(Vector3(2.0 * r, rocks[o + 5] - rocks[o + 4], 2.0 * r * rocks[o + 3]))
			var t := Transform3D(b, Vector3(rocks[o], rocks[o + 4], rocks[o + 1]))
			mm.set_instance_transform(j, t)
			ao_buf.append_array([t.basis.x.x, t.basis.y.x, t.basis.z.x, t.origin.x, t.basis.x.y, t.basis.y.y, t.basis.z.y, t.origin.y,
				t.basis.x.z, t.basis.y.z, t.basis.z.z, t.origin.z])
		var mi := MultiMeshInstance3D.new()
		mi.name = "Rocks%d" % k
		mi.multimesh = mm
		holder.add_child(mi)
	# the rocks' contact shade on the bed round them: every shape is fitted to the unit footprint (_unit_mesh), so one box
	var ao := RockAO.instance_for(AABB(Vector3(-0.5, 0.0, -0.5), Vector3.ONE), ao_buf, "RocksAO")
	if ao != null:
		holder.add_child(ao)


## ABORA'S TRAIL (the owner, 2026-12-08: "a single winding, scenic trail to the top"). One footpath from the shore on
## Erehwon's side to the rim's highest point, laid on the uncut ground at a walker's grade: across the slope where it is
## steeper than that, switching back at the ends of a leg (a sector of the mountain that turns from the start's side to the
## summit's as the path climbs, so it winds round as it rises), straight at the goal where the ground is gentle. Its line is in
## the scene frame; the ground keeps a bench along it (_carve_h) and xanadu_open hands it to the trails' tread and keep-outs
const TRAIL_GRADE := 0.13             # the path's climb, rise over run (the drawn slopes are about 3x real: a hill path's)
const TRAIL_STEP := 5.0
const TRAIL_LV := 2                   # the bench on the 4, 8 and 16 m levels; the far ones are too coarse to hold it
const BENCH_HALF := 2.2               # metres either side held level (the tread is 1.4)
const BENCH_OUT := 6.5                # the slope's own ground from here out
const TRAIL_BIN_M := 16.0
var trail_pts := PackedVector2Array() # the centreline, scene frame, every ~4 m
var trail_hc := PackedFloat32Array()  # the uncut ground under each point: the bench's level
var trail_n := 0
var trail_bins := {}                  # Vector2i (16 m) -> PackedInt32Array of segment indices within BENCH_OUT
var trail_box := Rect2()


## the route (scene frame, uncut ground: call before set_carve and set_trail): from the shore toward `toward` (the lake at
## water_y) to the rim's highest point. Returns [points, summit] or [] when there is no dry foot
func abora_trail(c: Vector2, toward: Vector2, water_y: float) -> Array:
	var hb := func(x: float, z: float) -> float: return level_h(x, z, 0)
	# the rim round the crater (its crest's distance and height every 2 degrees) and the summit, its highest point
	var rim_r := PackedFloat32Array()
	var rim_h := PackedFloat32Array()
	var ks := 0
	for k in range(180):
		var a := TAU * k / 180.0
		var br := 0.0
		var bh := -INF
		for rq in range(15, 90):
			var h: float = hb.call(c.x + cos(a) * rq * 10.0, c.y + sin(a) * rq * 10.0)
			if h > bh:
				bh = h
				br = rq * 10.0
		rim_r.append(br)
		rim_h.append(bh)
		if bh > rim_h[ks]:
			ks = k
	var phi_s := TAU * ks / 180.0
	var s := c + Vector2(cos(phi_s), sin(phi_s)) * rim_r[ks]
	var sh := rim_h[ks]
	var rim_at := func(phi: float) -> Vector2:
		var k := posmod(roundi(phi / TAU * 180.0), 180)
		return Vector2(rim_r[k], rim_h[k])
	# the foot: out from the centre toward `toward`, the last dry point before the lake
	var fa := (toward - c).angle()
	var foot := Vector2.INF
	for rq in range(60, 400):
		var p := c + Vector2(cos(fa), sin(fa)) * rq * 10.0
		if not lake_at(p.x, p.y).is_empty() or float(hb.call(p.x, p.y)) < water_y + 1.0:
			break
		foot = p
	if foot == Vector2.INF:
		return []
	foot = c + (foot - c) * ((foot - c).length() - 12.0) / (foot - c).length()
	var h0: float = hb.call(foot.x, foot.y)
	var P := PackedVector2Array([foot])
	var p := foot
	var d := (c - foot).normalized()
	var side := 1.0 if vnoise(1.0, 1.0, SEED + 72) > 0.5 else -1.0
	var leg := 0.0
	var walked := 0.0
	var on_crest := false
	for _k in range(6000):
		if p.distance_to(s) < 8.0:
			break
		var phi := (p - c).angle()
		var ra: Vector2 = rim_at.call(phi)
		var h_here: float = hb.call(p.x, p.y)
		if not on_crest and h_here >= ra.y - 10.0:
			on_crest = true
		var want: Vector2
		if on_crest:
			# along the crest toward the summit: the next rim point a step round
			var da := angle_difference(phi, phi_s)
			var nphi := phi + clampf(da, -TRAIL_STEP / maxf(ra.x, 50.0), TRAIL_STEP / maxf(ra.x, 50.0))
			var rn: Vector2 = rim_at.call(nphi)
			var tgt := c + Vector2(cos(nphi), sin(nphi)) * rn.x
			if absf(da) < 0.02:
				tgt = s
			want = (tgt - p).normalized()
			d = want
		else:
			var gx: float = (float(hb.call(p.x + 3.0, p.y)) - float(hb.call(p.x - 3.0, p.y))) / 6.0
			var gz: float = (float(hb.call(p.x, p.y + 3.0)) - float(hb.call(p.x, p.y - 3.0))) / 6.0
			var g := Vector2(gx, gz)
			var sl := g.length()
			var up := g / maxf(sl, 1e-6)
			want = (c + Vector2(cos(phi_s), sin(phi_s)) * ra.x - p).normalized()
			if sl > TRAIL_GRADE:
				var a := asin(TRAIL_GRADE / sl)
				# the leg's sector: its middle turns from the foot's bearing to the summit's as the path climbs
				var frac := clampf((h_here - h0) / maxf(sh - h0, 1.0), 0.0, 1.0)
				var mid := lerp_angle(fa, phi_s, smoothstep(0.05, 0.8, frac))
				var w := 0.2 + 0.25 * vnoise(walked / 500.0, 3.0, SEED + 70)
				var off_mid := angle_difference(mid, phi)
				var cont := Vector2(-up.y, up.x) * side
				var moving := signf(Vector2(-(p - c).y, (p - c).x).dot(cont))     # + when this leg turns the bearing up
				if leg > 120.0 and off_mid * moving > w:
					side = -side
					leg = 0.0
				a = a + vnoise(walked / 90.0, 11.0, SEED + 71) * 0.15 - 0.15      # a slow meander, never steeper
				want = Vector2(-up.y, up.x) * side * cos(maxf(a, 0.0)) + up * sin(maxf(a, 0.0))
			# a hairpin turns through the uphill, 0.8 rad a step (its profile is graded after); the grade holds once it has turned
			var ang := d.angle_to(want)
			var turning := leg < 40.0 and sl > TRAIL_GRADE and absf(ang) > 0.3
			if turning:
				ang = absf(ang) * side
			d = d.rotated(clampf(ang, -0.8, 0.8))
			if not turning:
				# never steeper than the grade on the ground itself: turned toward the leg's contour until it is
				for _t in range(14):
					var nx := p + d * TRAIL_STEP
					if float(hb.call(nx.x, nx.y)) - h_here <= TRAIL_GRADE * TRAIL_STEP * 1.1:
						break
					d = d.rotated(side * 0.12)
		p += d * TRAIL_STEP
		leg += TRAIL_STEP
		walked += TRAIL_STEP
		P.append(p)
	P.append(s)
	# two rounds of corner cutting, then every ~4 m
	for _r in range(2):
		var Q := PackedVector2Array([P[0]])
		for k in range(P.size() - 1):
			Q.append(P[k].lerp(P[k + 1], 0.25))
			Q.append(P[k].lerp(P[k + 1], 0.75))
		Q.append(P[P.size() - 1])
		P = Q
	var R := PackedVector2Array([P[0]])
	var carry := 0.0
	for k in range(P.size() - 1):
		var seg := P[k].distance_to(P[k + 1])
		var t := 4.0 - carry
		while t <= seg:
			R.append(P[k].lerp(P[k + 1], t / seg))
			t += 4.0
		carry = seg - (t - 4.0)
	if R[R.size() - 1].distance_to(P[P.size() - 1]) > 0.5:
		R.append(P[P.size() - 1])
	return [R, s]


## hold the bench along a centreline (scene frame); the drawn chunks it reaches are rebuilt
func set_trail(pts: PackedVector2Array) -> void:
	trail_pts = pts
	trail_hc = PackedFloat32Array()
	trail_n = 0
	for p in pts:
		trail_hc.append(level_h(p.x, p.y, 0))
	# the profile graded: a running mean along the path (the hairpins' steep turns spread over their legs, the ground's bumps
	# cut and filled), its ends held where they are
	for _pass in range(10):
		var sm := trail_hc.duplicate()
		for k in range(1, pts.size() - 1):
			var hw := mini(8, mini(k, pts.size() - 1 - k))       # the window narrows to the ends, which stay on the ground
			var lo := k - hw
			var hi := k + hw
			var acc := 0.0
			for q in range(lo, hi + 1):
				acc += trail_hc[q]
			sm[k] = acc / (hi - lo + 1)
		trail_hc = sm
	# the last step onto the summit no steeper than the climb before it (the window has narrowed to nothing there: a short step rose at 0.38)
	var e := pts.size() - 1
	if e > 4:
		trail_hc[e] = minf(trail_hc[e], trail_hc[e - 1] + maxf(trail_hc[e - 1] - trail_hc[e - 4], 0.0) / pts[e - 1].distance_to(pts[e - 4]) * pts[e].distance_to(pts[e - 1]))
	trail_bins = {}
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for k in range(pts.size() - 1):
		var a := pts[k]
		var b := pts[k + 1]
		var b0 := Vector2i(floori((minf(a.x, b.x) - BENCH_OUT) / TRAIL_BIN_M), floori((minf(a.y, b.y) - BENCH_OUT) / TRAIL_BIN_M))
		var b1 := Vector2i(floori((maxf(a.x, b.x) + BENCH_OUT) / TRAIL_BIN_M), floori((maxf(a.y, b.y) + BENCH_OUT) / TRAIL_BIN_M))
		for j in range(b0.y, b1.y + 1):
			for i in range(b0.x, b1.x + 1):
				var key := Vector2i(i, j)
				var L: PackedInt32Array = trail_bins.get(key, PackedInt32Array())
				L.append(k)
				trail_bins[key] = L
		lo = Vector2(minf(lo.x, minf(a.x, b.x)), minf(lo.y, minf(a.y, b.y)))
		hi = Vector2(maxf(hi.x, maxf(a.x, b.x)), maxf(hi.y, maxf(a.y, b.y)))
	trail_box = Rect2(lo - Vector2.ONE * (BENCH_OUT + 16.0), hi - lo + Vector2.ONE * 2.0 * (BENCH_OUT + 16.0))
	trail_n = maxi(pts.size() - 1, 0)
	if trail_n > 0:
		_invalidate_box(trail_box.position.x, trail_box.position.y, trail_box.end.x, trail_box.end.y)


## (distance to the trail's line, the bench's level there), or (INF, 0) when it is not within BENCH_OUT
func trail_near(x: float, z: float) -> Vector2:
	var L: Variant = trail_bins.get(Vector2i(floori(x / TRAIL_BIN_M), floori(z / TRAIL_BIN_M)))
	if L == null:
		return Vector2(INF, 0.0)
	var best := INF
	var hc := 0.0
	var q := Vector2(x, z)
	for k: int in (L as PackedInt32Array):
		var a := trail_pts[k]
		var ab := trail_pts[k + 1] - a
		var t := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
		var dd := q.distance_to(a + ab * t)
		if dd < best:
			best = dd
			hc = lerpf(trail_hc[k], trail_hc[k + 1], t)
	return Vector2(best, hc)


## THEODIGA'S BROKEN DAM IN THE ĀLPH'S GORGE (the owner, 2026-12-08: "a formerly functional dam now broken with water pouring
## through, ... visible from qiblai"; "we can shrink it plus rework the alph with model work"; scale-model edit 52, 5.1e52): the
## ruin of kits/ancients' theodiga page at 0.7 (DAM_S) (godot/data/theodiga/dam, theodiga-today with ?thworld=1, and the clergy's
## levels: xanadu/xa_dam.gd places it), its axis across the Ālph 500 m below Theodiga's drawn point, its foot where its lake is
## Lake Theodiga's level (the Notch's sill, 273 m on the page, 191 here; Theodiga 10 m under Erehwon since 2026-12-08). The drawn gorge is a V (the bake's
## 480 m averaging holds no 290 m floor): the ground is CUT to take the page's canyon block (its floor and the feet of its faces),
## and raised only under its plateau's sheets; the faces, the plateau's sheets and the dam are the page's meshes. The frame: u across the canyon from the axis
## (the page's +x turned with it), w down it (the river's way at the axis, the page's +z).
##   - THE BLOCK (w DAM_W0 to DAM_W1, |u| under DAM_UI): the floor at the foot; past DAM_UI the ground rises at DAM_WALL behind
##     the faces, cut only, so the faces stand on the floor with rock behind them;
##   - THE PLATEAU (|u| DAM_UI to DAM_UO): where the drawn walls stand under the page's rim the ground is raised to hold its sheets,
##     eased out over DAM_EASE (the one fill: nothing of the page floats);
##   - its ends eased over DAM_RAMP (upstream under the lake, downstream into the drawn gorge, whose floor is the foot's +-5 m)
## THE DAM AT 0.7 (the owner, 2026-12-08: "deleted the cliff walls that came in the original model and upsized the dam portion until
## it fits the open world cliff opening"; chosen: x1.4, the foot lowered): the page's faces and plateau and floor sheets are gone
## (xa_dam.strip_rock), the ground's cut is the canyon, and the dam (the page's 640 across) spans the cut's floor with its ends
## 9 m into the walls. Its sill keeps the lake at Lake Erehwon's level, so the foot is 191 m under it, 55 m lower than at 0.5; the
## floor below the dam rises back to the drawn bed (about 50 m) as the cut eases out past the block
const DAM_S := 0.7                    # the page's scale here
const DAM_W0 := -700.0 * DAM_S        # the page's canyon, upstream end (w; the page's z -700)
const DAM_W1 := 600.0 * DAM_S         # its downstream end (the page's 600)
const DAM_UI := 215.0                 # |u| inside which the floor stands (the dam's half-width 224: its ends in the walls)
const DAM_WALL := 8.0                 # the cut's rise past DAM_UI (behind the faces: the rim within 28 m of them)
const DAM_UO := 385.0                 # |u| to which the page's plateau sheets run (its XEND 770): the ground held under them
const DAM_EASE := 420.0               # past DAM_UO the plateau's fill eases into the drawn ground (a shoulder, never a cliff: at 140 m
                                      # its 100-200 m rise over the drawn V drew white walls down the gorge)
const DAM_FILL_RAMP := 360.0          # past the block's ends the fill eases out along the gorge over this
const DAM_CH := 440.0                 # the page's canyon depth (77-dam.js CH): its rim the foot + DAM_CH x DAM_S
const DAM_RAMP := 160.0               # the block's ends eased into the drawn ground over this
const DAM_SILL := 273.0 * DAM_S       # the Notch's sill over the foot (the page's 273: 77c-theodiga-water.js)
const DAM_OPEN := 820.0               # past the block's ends the cut eases out into the drawn V over this (600 until the foot fell 10 m with Lake Theodiga, 2026-12-08)
const DAM_OPEN_WALL := 1.3            # the cut's walls' rise past the ends (the drawn V's sides run about 1.2 to 1.5)
const DAM_LEAN := 560.0               # past the ends the walls lean back to DAM_OPEN_WALL over this
const DAM_FILL_IN := 200.0            # and the fill's ramp from the floor's edge over this (the faces' line laying back)
const DAM_BURY := 1.5                 # the ground over the page's rim under its plateau sheets (they are buried)
## THE WALLS LAY BACK AWAY FROM THE DAM (open terrain, 2026-12-08): with the page's faces removed the block's walls were the
## fill's step at DAM_UI, 309 m in one 8 m cell, zigzagging along the oblique grid (pale corrugated planes, xs01-shots/wall1).
## Only where the dam meets them (w DAM_D0..DAM_D1: the arch's abutments to its toe) need they stand sheer; away from it the
## fill's rise blends to a DAM_IN_RUN ramp over DAM_IN_LEAN (as past the block's ends), and the cut's wall leans with it
const DAM_D0 := -40.0                 # the dam's reach along w where it meets the walls (the abutments' upstream face, a margin)
const DAM_D1 := 130.0                 # (its downstream toe, page 160 x 0.7, a margin)
const DAM_IN_LEAN := 200.0            # away from the dam the walls lay back over this
const DAM_IN_RUN := 150.0             # to this run (the fill's rise over the floor's edge; past the block's ends the same)
## THE WALLS' FOOT ON THE GRID (the gorge-floor shot, 2026-12-14: a sawtooth where the floor met the walls). The ground is drawn
## on a 4 m grid that runs oblique to the dam's frame, so a crease or a step along the floor's edge (|u| DAM_UI) is drawn as teeth
## a cell long: the wall's cone turned from the floor to its slope in one crease (teeth of about slope x 2 m), and the fill's rise
## to the rim, a lerp of a sheer step and its ramp, kept a sheer part (309 m x (1 - lay)) for 200 m past the dam's toe (225 m in
## one cell 70 m out). Now the cone rounds its foot over DAM_FILLET, or DAM_FILLET_K x its slope where steeper (a parabola, the floor unchanged inside DAM_UI), and the
## fill's run grows from DAM_RUN_MIN at the dam's toe (its ends hide the sheer rise there) by DAM_RUN_K a metre down the gorge,
## to DAM_IN_RUN, so no step stands on the gorge's floor (above the dam the reservoir stands at the walls, as it was)
const DAM_FILLET := 16.0
const DAM_FILLET_K := 5.5             # a steeper wall rounds over more (the bend in 4 m about 16 x slope / fillet, under 3 m)
const DAM_BRINK := 24.0               # the wall's brink, where its cut meets the drawn ground, rounded by a smooth minimum over
                                      # this (one crease there cast a sawtooth shadow down the wall once the fill laid back)
const DAM_RUN_MIN := 1.0
const DAM_RUN_K := 2.0


## the wall's run x metres past the floor's edge, its foot rounded over `fil` (0 inside the edge)
static func _dam_foot(x: float, fil: float) -> float:
	if x <= 0.0:
		return 0.0
	if x < fil:
		return x * x / (2.0 * fil)
	return x - fil * 0.5
var dam := {}                         # {c: the axis (scene), d: the river's way (unit), n: across, b: the foot, box: Rect2}
var terrace := {}                     # Theodiga's crest terrace: {y: its floor, box: Rect2} (set_theodiga_terrace)


## THE DAM'S SHEER WALLS LIT AS ONE FACE (the owner, 2026-12-16: "this texture smearing up/down the cliffside"): where the
## dam's ends sit in them the canyon's walls stand sheer, 300 m in a cell of the 4 m grid, which runs oblique to them. Each
## column's normal (central differences over its two cells) caught the step at another place: turned a few degrees off the
## next, and tilted more or less, so the light, the rock's mottle and its beds (es_ground.gdshader, laid by the normal) stepped
## from column to column in vertical stripes, teeth at the foot and brink. A vertex steeper than WALL_NY in the block, past the
## floor's edge, is given the wall's own normal: square across the canyon, at WALL_TILT (the faces' rise at DAM_WALL is 83
## degrees), where its own points within 60 degrees of it (a rib or a gully turned further keeps its own)
const WALL_TILT := 0.12
func _wall_normal(x: float, z: float, nrm: Vector3) -> Vector3:
	if dam.is_empty() or not (dam["box"] as Rect2).has_point(Vector2(x, z)):
		return nrm
	var q := dam_uw(x, z)
	if absf(q.x) < DAM_UI - 8.0 or q.y < DAM_W0 or q.y > DAM_W1:
		return nrm
	var face: Vector2 = -(dam["n"] as Vector2) * signf(q.x)
	var hz := Vector2(nrm.x, nrm.z)
	if hz.length() < 1e-4 or hz.normalized().dot(face) < 0.5:
		return nrm
	return Vector3(face.x, WALL_TILT, face.y).normalized()


## the site: the axis (scene frame), the river's way there and the foot. The chunks over it are rebuilt
func set_dam(c: Vector2, way: Vector2, b: float) -> Dictionary:
	var d := way.normalized()
	var n := Vector2(d.y, -d.x)          # the page's +x when its +z runs along d (a turn about y)
	var rr := DAM_UO + DAM_EASE + 60.0   # past this the cut's DAM_WALL rise stands over any ground here, and the fill is out
	var corners: Array = []
	for su: float in [-rr, rr]:
		for sw: float in [DAM_W0 - DAM_OPEN, DAM_W1 + DAM_OPEN]:
			corners.append(c + n * su + d * sw)
	var bx := Rect2(corners[0], Vector2.ZERO)
	for q: Vector2 in corners:
		bx = bx.expand(q)
	dam = {"c": c, "d": d, "n": n, "b": b, "box": bx, "yaw": atan2(d.x, d.y)}
	wall_faces = not OS.get_cmdline_user_args().has("--no-dam-wall-faces")
	_invalidate_box_all(bx.position.x, bx.position.y, bx.end.x, bx.end.y)
	return dam


## _invalidate_box on every level: the cut reaches the wide layer's levels (128 m and up) too, which eh_region_ground leaves
## alone (its cuts are fine-ring cuts). Built before set_dam, the wide chunks kept the uncut V beside the cut rings: from a
## kilometre out the gorge drew sheer walls where the two met (the 2026-12-08 dam shots)
func _invalidate_box_all(x0: float, z0: float, x1: float, z1: float) -> void:
	for k_v: Variant in chunks.keys():
		var c: Dictionary = chunks[k_v]
		if int(c["state"]) != 1:
			continue
		var cm := chunk_m(int(c["lv"]))
		var cx0: float = float(c["i"]) * cm
		var cz0: float = float(c["j"]) * cm
		if cx0 > x1 or cx0 + cm < x0 or cz0 > z1 or cz0 + cm < z0:
			continue
		c["stale"] = true


## SMALL LAKES DRAWN TO THE GROUND'S CONTOUR (the owner, 2026-12-08: "make the smaller lakes on abora's island less blocky").
## The bake writes a lake as rows LAKE_BAND deep (bake_drawn_ground.py lake_rows), each drawn as its own flat rectangle, and a
## row's side is stepped back wherever it would stand over dry ground under the level: a small lake's water ended in the rows'
## straight steps. A lake under SHEET_MAX_M2 (its rows' area) is drawn instead as one sheet: the cells of a fine grid over its rows
## whose ground lies under the level, flooded from the rows (4-connected, never past SHEET_REACH of a row, so it cannot run
## down a slope out of its basin), and one ring of cells more, under the bank: the shore is then where the ground meets the
## water, the ground's own contour. Lake Erehwon and the big lakes keep their rows (their shores are the bake's banks).
##   --lake-rows draws every lake as its rows (the before)
const SHEET_MAX_M2 := 10.0e6
const SHEET_MAX_REACH := 2.5e5        # height reads a sheet may cost: the cells its rows reach (see _sheet_index)
const SHEET_MAX_GRID := 1.6e6         # and the cells of the box they lie in (three bytes each while it is built)
const SHEET_WIDE_M2 := 2.4e7          # the west expansion's waters (gxw.*) are sheets to this area, on cells to SHEET_WIDE_CELL
const SHEET_WIDE_CELL := 16.0
const SHEET_REACH := 40.0            # metres past a row's box the flood may reach (the bake's grown cells and a cell's slack)
const SHEET_CELLS := 160.0           # the grid's cells across the lake's longest side (between 4 and 10 m a cell)
var _sheet_of := {}                  # row id -> the lake's key ("xd.lake.<k>"), for rows of lakes drawn as one sheet
var _sheet_rows := {}                # lake key -> its rows
var _lake_family := {}               # lake key -> all its rows (drawn as one sheet or not): what _basinless judges
var sheet_stats := {}                # lake key -> {cells, cell, ms}


func _sheet_index() -> void:
	if not _sheet_rows.is_empty() or OS.get_cmdline_user_args().has("--lake-rows"):
		return
	var groups := {}
	for L_v: Variant in region_lakes:
		var L: Dictionary = L_v
		if not bool(L.get("model_lake", false)):
			continue
		var parts := str(L["id"]).split(".")
		if parts.size() < 4:
			continue
		var key := "%s.%s.%s" % [parts[0], parts[1], parts[2]]
		if not groups.has(key):
			groups[key] = []
		(groups[key] as Array).append(L)
	_lake_family = groups
	for key: String in groups.keys():
		var area := 0.0
		for L2: Dictionary in groups[key]:
			var b: Array = L2["box"]
			area += (float(b[2]) - float(b[0])) * (float(b[3]) - float(b[1]))
		var wide := key.begins_with("gxw.")
		if area > (SHEET_WIDE_M2 if wide else SHEET_MAX_M2):
			continue
		# A SHEET'S COST (the west expansion, 2026-12-22): _lake_sheet reads the ground at every cell its rows reach, on a grid
		# over their whole box. A family of a bake that names its lakes by tile makes a column of tiles one lake 60 km long,
		# whose grid alone is 10 million cells: over either limit the water is drawn by its rows, as the large lakes are
		var bx0 := INF
		var bz0 := INF
		var bx1 := -INF
		var bz1 := -INF
		for L4: Dictionary in groups[key]:
			var b4: Array = L4["box"]
			bx0 = minf(bx0, float(b4[0]))
			bz0 = minf(bz0, float(b4[1]))
			bx1 = maxf(bx1, float(b4[2]))
			bz1 = maxf(bz1, float(b4[3]))
		var c4 := _sheet_cell(key, maxf(bx1 - bx0, bz1 - bz0), area)
		var reads := 0.0
		for L5: Dictionary in groups[key]:
			var b5: Array = L5["box"]
			reads += (float(b5[2]) - float(b5[0]) + 2.0 * SHEET_REACH) * (float(b5[3]) - float(b5[1]) + 2.0 * SHEET_REACH) / (c4 * c4)
		if reads > SHEET_MAX_REACH or (bx1 - bx0 + 2.0 * SHEET_REACH) * (bz1 - bz0 + 2.0 * SHEET_REACH) / (c4 * c4) > SHEET_MAX_GRID:
			continue
		_sheet_rows[key] = groups[key]
		for L3: Dictionary in groups[key]:
			_sheet_of[str(L3["id"])] = key


## a sheet's cell: 4 to 10 m by the lake's length; a wide water of the west expansion 16 m (its edge follows the ground either
## way: a ring of cells runs in under the bank)
func _sheet_cell(key: String, span: float, area: float) -> float:
	if key.begins_with("gxw.") and area > 5.0e6:
		return SHEET_WIDE_CELL
	return clampf(span / SHEET_CELLS, 4.0, 10.0)


## A LAKE WITH NO BASIN (2026-12-14): a bake's lake whose ground has since been cut away under it (the dam's gorge below
## Theodiga, its floor 29 m under xd.lake.662.525's level) would hang in the air as a sheet of glass: when the ground at its
## box's centre and all round its rim lies more than LAKE_DRY m under its level, it is not drawn (a stub keeps the water scan's
## count). It stays in region_lakes, but from the beds on lake_at passes it by: it has no water. Judged at carve_rivers twice:
## before the beds, on the ground as it stands (judge_dry_lakes), and as each river's bed is walked, a lake perched over the
## water the river already reached (LAKE_PERCHED: the bed then cuts through it). While lake_at still found them, the Ālph's
## run stopped under xd.lake.662.525 and xd.lake.669.526 (unseen) and the stream draw's mouth extension climbed to their
## level, 29 m up out of the gorge and back (the owner, 2026-12-20: "river has a wierd hump", "there's a 2nd hump a little
## further down")
const LAKE_DRY := 3.0
const LAKE_PERCHED := 12.0           # a lake this far over a river's water upstream of it is dry (carve_rivers); a backwater's
                                      # bed lies at most RIV_SINK and a few metres under its lake (Lake Erehwon's flats: 2-5 m)
var lakes_dry: Array = []
var _wet_sheet := {}                  # sheet key -> true: found to hold water since the last scan
var _dry_ids := {}                    # lake id -> true: judged dry once, on the ground the beds are cut from (judge_dry_lakes)


## the bake's lakes with no basin, judged as the drawer judges them (_lake: a clipped laguna never; a row of an unindexed
## family never alone), on the ground as it stands before the beds. The count
func judge_dry_lakes(lt: Variant = null) -> int:
	_dry_ids.clear()
	if OS.get_cmdline_user_args().has("--keep-dry-lakes"):
		return 0
	_sheet_index()
	var fam_dry := {}
	for L_v: Variant in region_lakes:
		var L: Dictionary = L_v
		if L.has("clip"):
			continue
		var parts_l := str(L.get("id", "")).split(".")
		var fam_key := "%s.%s.%s" % [parts_l[0], parts_l[1], parts_l[2]] if parts_l.size() >= 4 else ""
		if fam_key != "" and not _lake_family.has(fam_key):
			continue
		var dry: bool
		if fam_key != "" and fam_dry.has(fam_key):
			dry = fam_dry[fam_key]
		else:
			dry = _basinless(_lake_family.get(fam_key, [L]) as Array, lt)
			if fam_key != "":
				fam_dry[fam_key] = dry
		if dry:
			_dry_ids[str(L["id"])] = true
	return _dry_ids.size()


func _basinless(rows: Array, lt: Variant = null) -> bool:
	for R_v: Variant in rows:
		var R: Dictionary = R_v
		var b: Array = R["box"]
		var lv := float(R["level"]) - LAKE_DRY
		var x0 := float(b[0])
		var z0 := float(b[1])
		var x1 := float(b[2])
		var z1 := float(b[3])
		var xm := (x0 + x1) * 0.5
		var zm := (z0 + z1) * 0.5
		# Fast coarse check (center, 4 corners, 4 mid-edges) exits in 2-5 height_at calls on >99% of wet lakes
		for qc: Vector2 in [
			Vector2(xm, zm),
			Vector2(x0, z0), Vector2(x1, z0), Vector2(x0, z1), Vector2(x1, z1),
			Vector2(xm, z0), Vector2(xm, z1), Vector2(x0, zm), Vector2(x1, zm),
		]:
			if height_at(qc.x, qc.y, lt) >= lv:
				return false
		for e in range(1, 15):
			var f := float(e) / 15.0
			for q: Vector2 in [Vector2(lerpf(x0, x1, f), z0), Vector2(lerpf(x0, x1, f), z1), Vector2(x0, lerpf(z0, z1, f)), Vector2(x1, lerpf(z0, z1, f))]:
				if height_at(q.x, q.y, lt) >= lv:
					return false
	return true


## how far off a lake's row counts when the water is laid, nearest first: a sheet is drawn by its first row, which so counts as the nearest of them
## all; the others draw nothing and come last
func _lake_rank(L: Dictionary, off: float, cp: Vector2) -> float:
	var key := str(_sheet_of.get(str(L.get("id", "")), ""))
	if key == "":
		return off
	var rows: Array = _sheet_rows[key]
	if str((rows[0] as Dictionary)["id"]) != str(L["id"]):
		return 1.0e6
	for R: Dictionary in rows:
		off = minf(off, _box_off(R["box"], cp))
	return off


func _lake(parent: Node3D, L: Dictionary) -> void:
	if L.has("clip"):
		_lake_clipped(parent, L)
		return
	_sheet_index()
	var key := str(_sheet_of.get(str(L.get("id", "")), ""))
	var parts_l := str(L.get("id", "")).split(".")
	var fam_key := "%s.%s.%s" % [parts_l[0], parts_l[1], parts_l[2]] if parts_l.size() >= 4 else ""
	var grp: Array = _lake_family.get(fam_key, [L]) as Array
	# (a row of a lake whose family is not indexed, --lake-rows, is never judged alone: a mid-lake row has no shore of its own)
	var judged := fam_key == "" or _lake_family.has(fam_key)
	# another row of a lake drawn just now: its sheet is its first row's, and the lake is not judged again for each of its rows
	if key != "" and _wet_sheet.has(key) and not _dry_ids.has(str(L["id"])) and str(((_sheet_rows[key] as Array)[0] as Dictionary)["id"]) != str(L["id"]):
		_lake_stub(parent, L)
		return
	if _dry_ids.has(str(L.get("id", ""))) or (judged and not OS.get_cmdline_user_args().has("--keep-dry-lakes") and _basinless(grp)):
		var dry := Node3D.new()
		dry.name = str(L["id"])
		dry.set_meta("lake_dry", true)
		parent.add_child(dry)
		if not lakes_dry.has(str(L["id"])):
			lakes_dry.append(str(L["id"]))
		return
	if key == "":
		super._lake(parent, L)
		return
	var rows: Array = _sheet_rows[key]
	if str((rows[0] as Dictionary)["id"]) != str(L["id"]):
		_wet_sheet[key] = true
		_lake_stub(parent, L)
		return
	_wet_sheet[key] = true
	if sheet_workers:
		_sheet_start(parent, key, rows)
	else:
		_lake_sheet(parent, key, rows)


## a lake's other rows: drawn by its first row's sheet (a node all the same, so the water's scan holds them drawn)
func _lake_stub(parent: Node3D, L: Dictionary) -> void:
	var stub := Node3D.new()
	stub.name = str(L["id"])
	parent.add_child(stub)


func _scan_water(cp: Vector2) -> void:
	_wet_sheet.clear()      # (the ground may have been cut since: judged again)
	super._scan_water(cp)


## whether a clipped laguna leaves (x, z) out (add_laguna's clip)
static func _clipped_out(L: Dictionary, x: float, z: float, slack: float = 0.0) -> bool:
	if not L.has("clip"):
		return false
	return _clip_f(L["clip"], Vector2(x, z)) > slack


## the clip's signed distance down its way past the edge at (x, z): the clip is [c, d, w_max] (a line) or [c, d, n, profile]
## (profile: a PackedVector2Array of (|u|, w_edge), |u| rising; an arch's edge, the end values held past its ends)
static func _clip_f(K: Array, p: Vector2) -> float:
	var q := p - (K[0] as Vector2)
	var w := q.dot(K[1] as Vector2)
	if K.size() == 3:
		return w - float(K[2])
	var au := absf(q.dot(K[2] as Vector2))
	var P: PackedVector2Array = K[3]
	if au <= P[0].x:
		return w - P[0].y
	for k in range(1, P.size()):
		if au <= P[k].x:
			return w - lerpf(P[k - 1].y, P[k].y, (au - P[k - 1].x) / maxf(P[k].x - P[k - 1].x, 1e-6))
	return w - P[P.size() - 1].y


func lake_at(x: float, z: float, lt: Variant = null, h_known: float = NAN) -> Dictionary:
	var L := super.lake_at(x, z, lt, h_known)
	if not L.is_empty() and (_clipped_out(L, x, z) or _dry_ids.has(str(L.get("id", "")))):
		return {}
	return L


## a clipped laguna: its box's cells (LAGUNA_CELL), each cut exactly at the line (whole cells past it drew a band of water out
## of the dam's downstream face); the ground above the level hides the rest, as for any laguna
const LAGUNA_CELL := 24.0


func _lake_clipped(parent: Node3D, L: Dictionary) -> void:
	var b: Array = L["box"]
	var x0 := float(b[0])
	var z0 := float(b[1])
	var nx := int(ceil((float(b[2]) - x0) / LAGUNA_CELL))
	var nz := int(ceil((float(b[3]) - z0) / LAGUNA_CELL))
	var cxm := x0 + nx * LAGUNA_CELL * 0.5
	var czm := z0 + nz * LAGUNA_CELL * 0.5
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV := PackedVector2Array()
	var K: Array = L["clip"]
	for j in nz:
		for i in nx:
			# the cell's square cut where the clip's distance crosses 0 (Sutherland-Hodgman on _clip_f, exact for a line, within a
			# cell's chord of an arch's profile), its polygon fanned; wound clockwise seen from
			# above ((0,0),(1,0),(1,1) in (x, z), as the sheets: they face up)
			var poly := PackedVector2Array()
			var sq := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
			for e in 4:
				var a: Vector2 = Vector2(x0, z0) + (Vector2(i, j) + (sq[e] as Vector2)) * LAGUNA_CELL
				var bq: Vector2 = Vector2(x0, z0) + (Vector2(i, j) + (sq[(e + 1) % 4] as Vector2)) * LAGUNA_CELL
				var da := _clip_f(K, a)
				var db := _clip_f(K, bq)
				if da <= 0.0:
					poly.append(a)
				if (da <= 0.0) != (db <= 0.0):
					poly.append(a + (bq - a) * (da / (da - db)))
			if poly.size() < 3:
				continue
			for t in range(1, poly.size() - 1):
				for pv: Vector2 in [poly[0], poly[t], poly[t + 1]]:
					V.append(Vector3(pv.x - cxm, 0.0, pv.y - czm))
					N.append(Vector3.UP)
					UV.append(pv / 64.0)
	if V.is_empty():
		return
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := ShaderMaterial.new()
	mat.shader = STILL_SHADER
	KWaterBake.shore_material(mat)   # the shore (krator/water_bake.gd; --no-water-shore off)
	if water_clear:
		KWaterBake.clear_material(mat, 2.0)
	mat.set_shader_parameter("colour", lake_colour)
	mat.set_shader_parameter("roughness", 0.05)
	var mi := MeshInstance3D.new()
	mi.name = str(L.get("id", "Laguna"))
	mi.mesh = am
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(cxm, float(L["level"]), czm)
	parent.add_child(mi)
	stats["lakes"] = int(stats.get("lakes", 0)) + 1


## one lake's sheet (the header above): a mesh of the flooded cells at the level, under the lake's first row's name
func _lake_sheet(parent: Node3D, key: String, rows: Array) -> void:
	_sheet_node(parent, key, rows, _sheet_arrays(key, rows))


## THE SHEETS ON A WORKER (2026-12-24): a big lake is a hundred thousand heights, 1 to 4 s in one frame at Erehwon and the
## Labyrinth. Once the first ground stands, in a window, a sheet's arrays are made on a worker and its node filled in when they
## are ready, SHEET_JOBS at a time, the water's list held meanwhile. Headless makes them in place (the tests count on it)
const SHEET_JOBS := 2
var sheet_workers := DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--no-sheet-workers")
var _sheet_jobs: Array = []           # {task, node, key, rows, out}


func _sheet_start(parent: Node3D, key: String, rows: Array) -> void:
	var hold := Node3D.new()
	hold.name = str((rows[0] as Dictionary)["id"])
	parent.add_child(hold)
	var out := [{}]      # the worker's alone until it is joined
	var id := KWorkers.track(WorkerThreadPool.add_task(_sheet_work.bind(key, rows, out), false, "xa lake sheet"), "xa lake sheet")
	_sheet_jobs.append({"node": hold, "key": key, "rows": rows, "out": out, "task": id})


func _sheet_work(key: String, rows: Array, out: Array) -> void:
	out[0] = _sheet_arrays(key, rows)


func _sheet_poll() -> void:
	for k in range(_sheet_jobs.size() - 1, -1, -1):
		var job: Dictionary = _sheet_jobs[k]
		if not WorkerThreadPool.is_task_completed(int(job["task"])):
			continue
		KWorkers.join(int(job["task"]))
		_sheet_jobs.remove_at(k)
		var hold: Variant = job["node"]      # (let go by a scan meanwhile: the eye has left)
		if is_instance_valid(hold) and not (hold as Node).is_queued_for_deletion():
			_sheet_node(hold as Node3D, job["key"], job["rows"], (job["out"] as Array)[0])


func _update_water(cam: Vector3) -> void:
	if not _sheet_jobs.is_empty():
		_sheet_poll()
	super._update_water(cam)


func _water_held() -> bool:
	return _sheet_jobs.size() >= SHEET_JOBS


func water_done() -> bool:
	return super.water_done() and _sheet_jobs.is_empty()


## the arrays of a lake's sheet (pure: a worker calls it): {arr (empty: nothing floods), cxm, czm, level, cell, n_wet, open_n, ms}
func _sheet_arrays(key: String, rows: Array) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var level := float((rows[0] as Dictionary)["level"])
	var x0 := INF
	var z0 := INF
	var x1 := -INF
	var z1 := -INF
	for R_v: Variant in rows:
		var b: Array = (R_v as Dictionary)["box"]
		x0 = minf(x0, float(b[0]))
		z0 = minf(z0, float(b[1]))
		x1 = maxf(x1, float(b[2]))
		z1 = maxf(z1, float(b[3]))
	var area := 0.0
	for R1_v: Variant in rows:
		var b1: Array = (R1_v as Dictionary)["box"]
		area += (float(b1[2]) - float(b1[0])) * (float(b1[3]) - float(b1[1]))
	var cell := _sheet_cell(key, maxf(x1 - x0, z1 - z0), area)
	x0 -= SHEET_REACH + cell
	z0 -= SHEET_REACH + cell
	x1 += SHEET_REACH + cell
	z1 += SHEET_REACH + cell
	var nx := int(ceil((x1 - x0) / cell))
	var nz := int(ceil((z1 - z0) / cell))
	var under := PackedByteArray()
	under.resize(nx * nz)
	var reach := PackedByteArray()
	reach.resize(nx * nz)
	var seeds: Array = []
	# row by row, each cell its box reaches (SHEET_REACH past it) read once; the seeds are the cells inside a row over ground
	# under the level (a cell counts by its centre)
	for R2_v: Variant in rows:
		var b2: Array = (R2_v as Dictionary)["box"]
		for j in range(maxi(int(ceil((float(b2[1]) - SHEET_REACH - z0) / cell - 0.5)), 0), mini(int(floor((float(b2[3]) + SHEET_REACH - z0) / cell - 0.5)), nz - 1) + 1):
			var cz := z0 + (float(j) + 0.5) * cell
			for i in range(maxi(int(ceil((float(b2[0]) - SHEET_REACH - x0) / cell - 0.5)), 0), mini(int(floor((float(b2[2]) + SHEET_REACH - x0) / cell - 0.5)), nx - 1) + 1):
				var kc := j * nx + i
				var cx := x0 + (float(i) + 0.5) * cell
				if reach[kc] == 0:
					reach[kc] = 1
					if height_at(cx, cz) < level:
						under[kc] = 1
				if under[kc] == 1 and cx >= float(b2[0]) and cx <= float(b2[2]) and cz >= float(b2[1]) and cz <= float(b2[3]):
					seeds.append(kc)
	# the flood from the rows over ground under the level
	var wet := PackedByteArray()
	wet.resize(nx * nz)
	var stack: Array = seeds.duplicate()
	for s_v: Variant in seeds:
		wet[int(s_v)] = 1
	while not stack.is_empty():
		var k: int = stack.pop_back()
		var ci := k % nx
		var cj := k / nx
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var ni := ci + d.x
			var nj := cj + d.y
			if ni < 0 or nj < 0 or ni >= nx or nj >= nz:
				continue
			var kk := nj * nx + ni
			if wet[kk] == 0 and under[kk] == 1 and reach[kk] == 1:
				wet[kk] = 1
				stack.append(kk)
	# the sheet: the flooded cells and one ring under the bank
	var draw := wet.duplicate()
	var n_wet := 0
	for j2 in nz:
		for i2 in nx:
			if wet[j2 * nx + i2] == 0:
				continue
			n_wet += 1
			for dj in range(-1, 2):
				for di in range(-1, 2):
					var a := i2 + di
					var c := j2 + dj
					if a >= 0 and c >= 0 and a < nx and c < nz:
						draw[c * nx + a] = 1
	var cxm := (x0 + x1) * 0.5
	var czm := (z0 + z1) * 0.5
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV := PackedVector2Array()
	var CL := PackedColorArray()
	# OPEN EDGES (2026-12-14): a corner on the sheet's rim (a cell beside it undrawn) over ground under the level is where the flood
	# stopped at its reach, not at a bank: it goes clear (water_still edge_fade), the water thinning out instead of a cut wall
	var open_n := 0
	for j3 in nz:
		for i3 in nx:
			if draw[j3 * nx + i3] == 0:
				continue
			var ax := x0 + float(i3) * cell - cxm
			var az := z0 + float(j3) * cell - czm
			for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
				var p := Vector3(ax + q.x * cell, 0.0, az + q.y * cell)
				V.append(p)
				N.append(Vector3.UP)
				UV.append(Vector2(p.x, p.z) / 64.0)
				var ci := i3 + int(q.x)
				var cj := j3 + int(q.y)
				var rim := false
				for e: Vector2i in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0)]:
					var ii := ci + e.x
					var jj := cj + e.y
					if ii < 0 or jj < 0 or ii >= nx or jj >= nz or draw[jj * nx + ii] == 0:
						# an undrawn cell beside it: open unless water at this level lies there (another lake's sheet: a seam)
						if not _water_on(x0 + (float(ii) + 0.5) * cell, z0 + (float(jj) + 0.5) * cell, level):
							rim = true
							break
				var a := 1.0
				if rim and height_at(cxm + p.x, czm + p.z) < level - 0.25:
					a = 0.0
					open_n += 1
				CL.append(Color(1.0, 1.0, 1.0, a))
	if V.is_empty():
		return {"arr": []}
	# Godot's front faces wind clockwise ((v1 - v0) x (v2 - v0) . N < 0): (0,0),(1,0),(1,1) in (x, z) gives -y, so these face up
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_COLOR] = CL
	return {"arr": arr, "cxm": cxm, "czm": czm, "level": level, "cell": cell, "n_wet": n_wet, "open_n": open_n, "ms": Time.get_ticks_msec() - t0}


func _sheet_node(parent: Node3D, key: String, rows: Array, A: Dictionary) -> void:
	if (A["arr"] as Array).is_empty():
		super._lake(parent, rows[0])
		return
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A["arr"])
	var mat := ShaderMaterial.new()
	mat.shader = STILL_SHADER
	KWaterBake.shore_material(mat)   # the shore (krator/water_bake.gd; --no-water-shore off)
	if water_clear:
		KWaterBake.clear_material(mat, 2.0)
	mat.set_shader_parameter("colour", lake_colour)
	mat.set_shader_parameter("roughness", 0.05)
	mat.set_shader_parameter("edge_fade", int(A["open_n"]) > 0)
	var mi := MeshInstance3D.new()
	mi.name = str((rows[0] as Dictionary)["id"])
	mi.mesh = am
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(float(A["cxm"]), float(A["level"]), float(A["czm"]))
	mi.set_meta("lake_sheet", key)
	parent.add_child(mi)
	sheet_stats[key] = {"cells": A["n_wet"], "cell": A["cell"], "ms": A["ms"]}
	stats["lakes"] = int(stats.get("lakes", 0)) + 1


## the reservoir: a laguna at a level over an axis-aligned box (the page's own lake fills its canyon)
## a laguna over `box` at `level`; `clip` keeps it upstream of an edge, in lake_at and in its drawing: [c, d, w_max] (a point, a
## unit way and a distance: (p - c) . d <= w_max) or [c, d, n, profile] (the edge's w by |(p - c) . n|, _clip_f; Theodiga's
## reservoir: up to the arch dam's face, never on the floor below it)
func add_laguna(id: String, level: float, box: Array, clip: Array = []) -> void:
	var L := {"id": id, "level": level, "box": box, "x": (float(box[0]) + float(box[2])) * 0.5, "z": (float(box[1]) + float(box[3])) * 0.5}
	if clip.size() == 3 or clip.size() == 4:
		L["clip"] = clip
	region_lakes.append(L)
	_hash_lake(region_lakes.size() - 1)
	if Vector2(float(L["x"]), float(L["z"])).length() < 40000.0:
		lakes.append(L)
	_last_water = Vector2(INF, INF)


func _hash_lake(li: int) -> void:
	var box: Array = (region_lakes[li] as Dictionary)["box"]
	for cj in range(int(floor(float(box[1]) / 2000.0)), int(floor(float(box[3]) / 2000.0)) + 1):
		for ci in range(int(floor(float(box[0]) / 2000.0)), int(floor(float(box[2]) / 2000.0)) + 1):
			var hk := ci * 100003 + cj
			if not _lake_hash.has(hk):
				_lake_hash[hk] = []
			(_lake_hash[hk] as Array).append(li)


## A BAKE'S LAKE THAT GIVES WAY to a station's own water dug in its place (xanadu/xa_west_sites.gd): every bake's lake with a row
## within `r` of `c` whose water would stand over `level` is taken out whole, all its rows, before the beds are cut. The rows gone
func drop_lakes(c: Vector2, r: float, level: float) -> int:
	var gone := {}
	for L: Dictionary in region_lakes:
		var b: Array = L["box"]
		if bool(L.get("model_lake", false)) and float(L["level"]) > level \
				and Vector2(clampf(c.x, float(b[0]), float(b[2])), clampf(c.y, float(b[1]), float(b[3]))).distance_to(c) < r:
			gone[".".join(str(L["id"]).split(".").slice(0, 3))] = true
	if gone.is_empty():
		return 0
	var stays := func(L: Dictionary) -> bool: return not gone.has(".".join(str(L["id"]).split(".").slice(0, 3)))
	var n := region_lakes.size()
	region_lakes = region_lakes.filter(stays)
	lakes = lakes.filter(stays)
	_lake_hash.clear()
	for li in region_lakes.size():
		_hash_lake(li)
	_shore_n = -1
	_last_water = Vector2(INF, INF)
	return n - region_lakes.size()


## THEODIGA'S SHELF, ITS SLOPE AND THE QUAY (scale-model edit 5.1e54; settlements/theodiga/PLAN-PROVINCE.md section 2a; the owner,
## 2026-12-14: the town on the shelf by the dam, "approve as proposed", the slope "cap at 0.8"). The landform records
## (settlements/theodiga/world/landforms.json, copied to TH_LF_PATH) in the DAM'S FRAME (u east across the span from the axis,
## w downstream), their heights over the crest (the foot + the page's crest x DAM_S, set by xa_dam.gd from the dam's record) or
## over Lake Theodiga, so the shelf follows the dam if it is rebuilt. Replaces the A+ crest terrace's hand-placed box (u 205-450,
## w -60..120: xs01, 2026-12-14, records over a fourth constant). Kinds:
##   bench    inside its outline the ground is set to its level (falling `fall` a metre of u from u0, to the gorge); cut_only only
##            lowers it; face_slope holds the ground outside within that slope of the level (cut only, met by a smooth minimum)
##   layback  inside its outline no slope is steeper than max_slope: from its lowest points up, the ground is cut (never filled)
##            to a surface of that slope (a min-plus distance on a TH_LF_CELL grid, sampled once here: the ground the stamp gets,
##            the benches in), up from its floor (floor_over crest or lake, floor_m: the ground under it, the fall to the lake and the
##            gorge, neither starts the slope nor is cut), its cut eased out over TH_LF_EASE past the outline (one ease all round: an ease that varied with the
##            ground cut a point further out than a nearer one, the old terrace's 5 m/m step)
## The stamp stands where the terrace did in _carve_h_world (after the dam's cut and the basin's fill, before the lakes' bowls and
## the rivers' beds: carve_rivers' channels are cut after it, and the quay is cut only, so it never fills a bed or the lake).
## terrace_h is pure: the chunk workers call it (the records turned to the dam's frame once, here)
const TH_LF_PATH := "res://data/theodiga/landforms.json"
const TH_LF_CELL := 4.0              # (8 m missed the 4 m crease where the rim strip's flat meets the 1.15 hillside: 0.87 between its nodes)
const TH_LF_EASE := 160.0
const TH_LF_SMIN := 6.0              # the quay's face meets the ground by a smooth minimum over this (no crease)


func set_theodiga_terrace(y: float) -> Dictionary:
	# (terrace is only ever assigned whole, never written in place: the chunk workers read it through _carve_h while this runs,
	# and a Dictionary written while another thread iterates it is not safe: xs01's review, 2026-12-14)
	if dam.is_empty():
		terrace = {}
		return {}
	if not FileAccess.file_exists(TH_LF_PATH):
		push_warning("xa_region_ground: no Theodiga landforms at %s" % TH_LF_PATH)
		terrace = {}
		return {}
	var J: Variant = JSON.parse_string(FileAccess.get_file_as_string(TH_LF_PATH))
	if not (J is Dictionary):
		push_warning("xa_region_ground: %s does not parse" % TH_LF_PATH)
		terrace = {}
		return {}
	var c: Vector2 = dam["c"]
	var n: Vector2 = dam["n"]
	var d: Vector2 = dam["d"]
	var benches: Array = []
	var lays: Array = []
	var ubox := Rect2()
	var first := true
	for R_v: Variant in ((J as Dictionary).get("landforms", []) as Array):
		var R: Dictionary = R_v
		var poly := PackedVector2Array()
		for p_v: Variant in (R["outline_uw"] as Array):
			poly.append(Vector2(float(p_v[0]), float(p_v[1])))
		var bb := Rect2(poly[0], Vector2.ZERO)
		for p: Vector2 in poly:
			bb = bb.expand(p)
		var kind := str(R["kind"])
		if kind == "bench":
			var base := y if str(R.get("over", "crest")) == "crest" else THEO_LEVEL
			var face := float(R.get("face_slope", 0.0))
			var reach := 0.0
			if face > 0.0:
				reach = 900.0 / face        # a face up to 900 m (the abutment's height) runs out within this
			benches.append({"id": str(R["id"]), "poly": poly, "bb": bb, "ebb": bb.grow(reach), "level": base + float(R.get("level_m", 0.0)),
				"fall": float(R.get("fall", 0.0)), "u0": float(R.get("u0", bb.position.x)), "cut_only": bool(R.get("cut_only", false)),
				"face": face})
			bb = bb.grow(reach)
		elif kind == "layback":
			var floor_y := -INF
			if R.has("floor_over"):
				floor_y = (y if str(R["floor_over"]) == "crest" else THEO_LEVEL) + float(R.get("floor_m", 0.0))
			lays.append({"id": str(R["id"]), "poly": poly, "bb": bb, "slope": float(R["max_slope"]), "floor": floor_y})
			bb = bb.grow(TH_LF_EASE)
		else:
			push_warning("xa_region_ground: Theodiga landform %s: no kind %s" % [str(R.get("id")), kind])
			continue
		ubox = bb if first else ubox.merge(bb)
		first = false
	if first:
		terrace = {}
		return {}
	var corners: Array = [ubox.position, Vector2(ubox.end.x, ubox.position.y), ubox.end, Vector2(ubox.position.x, ubox.end.y)]
	var bx := Rect2(c + n * (corners[0] as Vector2).x + d * (corners[0] as Vector2).y, Vector2.ZERO)
	for q: Vector2 in corners:
		bx = bx.expand(c + n * q.x + d * q.y)
	# the benches first, alone: the layback's ground is sampled with them in (its lowest points the shelf's level)
	terrace = {"y": y, "box": bx, "ubox": ubox, "c": c, "n": n, "d": d, "benches": benches, "lays": [], "ms": 0}
	_invalidate_box_all(bx.position.x, bx.position.y, bx.end.x, bx.end.y)
	var t0 := Time.get_ticks_msec()
	var built: Array = []
	for L: Dictionary in lays:
		built.append(_th_layback(L))
	# the whole record, the laybacks in, assigned at once
	terrace = {"y": y, "box": bx, "ubox": ubox, "c": c, "n": n, "d": d, "benches": benches, "lays": built,
		"ms": Time.get_ticks_msec() - t0}
	_invalidate_box_all(bx.position.x, bx.position.y, bx.end.x, bx.end.y)
	return terrace


## the signed distance from q to a polygon (negative inside)
static func _poly_sd(poly: PackedVector2Array, q: Vector2) -> float:
	var best := INF
	var inside := false
	var m := poly.size()
	for i in range(m):
		var a := poly[i]
		var b := poly[(i + 1) % m]
		var ab := b - a
		var t := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-9), 0.0, 1.0)
		best = minf(best, q.distance_to(a + ab * t))
		if (a.y > q.y) != (b.y > q.y) and q.x < a.x + (q.y - a.y) / (b.y - a.y) * ab.x:
			inside = not inside
	return -best if inside else best


## a layback's cut on its grid (dam frame): the ground sampled (the benches in, the layback not yet), the cap a min-plus distance
## from the points inside its outline at or over its floor, at its slope (two sweeps each way, sixteen neighbours), the cut the
## ground over the cap (ground under the floor is never cut: the cap stands over the floor there),
## eased out past the outline over TH_LF_EASE. {bb, o, nx, nz, D, cut_m3, deepest}
func _th_layback(L: Dictionary) -> Dictionary:
	var bb: Rect2 = (L["bb"] as Rect2).grow(TH_LF_EASE)
	var poly: PackedVector2Array = L["poly"]
	var floor_y: float = float(L.get("floor", -INF))
	var cs := TH_LF_CELL
	var nx := int(ceil(bb.size.x / cs)) + 1
	var nz := int(ceil(bb.size.y / cs)) + 1
	var c: Vector2 = terrace["c"]
	var n: Vector2 = terrace["n"]
	var d: Vector2 = terrace["d"]
	var G := PackedFloat32Array()
	var SD := PackedFloat32Array()
	var C := PackedFloat32Array()
	G.resize(nx * nz)
	SD.resize(nx * nz)
	C.resize(nx * nz)
	for j in range(nz):
		for i in range(nx):
			var q := bb.position + Vector2(i * cs, j * cs)
			var k := j * nx + i
			var sd := _poly_sd(poly, q)
			SD[k] = sd
			var p := c + n * q.x + d * q.y
			var g := height_at(p.x, p.y)
			G[k] = g
			# the slope starts only from ground at or over its floor: the fall under it (to the lake, the gorge) is not laid back
			C[k] = g if sd <= 0.0 and is_finite(g) and g >= floor_y else INF
	# a little under the slope: the sixteen-neighbour distance (the knight's moves in) runs up to 1.3% long off its directions
	var s := float(L["slope"]) * 0.97
	var offs: Array = [Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-2, -1), Vector2i(-1, -2),
		Vector2i(1, -2), Vector2i(2, -1)]
	var cost: Array = []
	for o: Vector2i in offs:
		cost.append(s * cs * Vector2(o).length())
	for _r in range(2):
		for back in [false, true]:
			var sg := -1 if back else 1
			for jj in range(nz):
				var j: int = nz - 1 - jj if back else jj
				for ii in range(nx):
					var i: int = nx - 1 - ii if back else ii
					var k := j * nx + i
					var v := C[k]
					for t in range(offs.size()):
						var oi: int = (offs[t] as Vector2i).x * sg
						var oj: int = (offs[t] as Vector2i).y * sg
						var i2 := i + oi
						var j2 := j + oj
						if i2 >= 0 and i2 < nx and j2 >= 0 and j2 < nz:
							v = minf(v, C[j2 * nx + i2] + float(cost[t]))
					C[k] = v
	# kept as the cap itself and its weight (1 inside, easing to 0 over TH_LF_EASE past the outline), applied as a cap on the ground
	# the stamp is given: a cut (the ground sampled less the cap) subtracted before Lake Theodiga's bowl, which is cut after the
	# stamp and shaves its shore at 2.5, left the bowl's 2.5 on the slope over the floor; a cap is the same in any order
	var CAP := PackedFloat32Array()
	var W := PackedFloat32Array()
	CAP.resize(nx * nz)
	W.resize(nx * nz)
	var vol := 0.0
	var deepest := 0.0
	for k in range(nx * nz):
		var wk := 1.0 - smoothstep(0.0, TH_LF_EASE, maxf(SD[k], 0.0))
		CAP[k] = C[k] if is_finite(C[k]) else 1e6
		W[k] = wk
		if is_finite(G[k]) and is_finite(C[k]) and G[k] > C[k]:
			var cut := (G[k] - C[k]) * wk
			vol += cut * cs * cs
			deepest = maxf(deepest, cut)
	return {"id": L["id"], "poly": poly, "slope": L["slope"], "floor": floor_y, "bb": bb, "nx": nx, "nz": nz, "CAP": CAP, "W": W,
		"cut_m3": vol, "deepest": deepest}


## a bench's ground at q (dam frame) given h
static func _th_bench(B: Dictionary, q: Vector2, h: float) -> float:
	if not (B["ebb"] as Rect2).has_point(q):
		return h
	var lvl: float = float(B["level"]) + float(B["fall"]) * (q.x - float(B["u0"]))
	var sd := _poly_sd(B["poly"], q)
	if sd <= 0.0:
		return minf(h, lvl) if bool(B["cut_only"]) else lvl
	var face: float = B["face"]
	if face <= 0.0:
		return h
	# the face: the ground held within `face` of the level, cut only, met by a smooth minimum
	var f := lvl + sd * face
	var k := TH_LF_SMIN
	var hh := clampf(0.5 + 0.5 * (h - f) / k, 0.0, 1.0)
	return minf(h, lerpf(h, f, hh) - k * hh * (1.0 - hh))


## a layback on the ground h at q (dam frame): its cap and weight on its grid, bilinear; h cut to the cap, eased by the weight
static func _th_lay(Lb: Dictionary, q: Vector2, h: float) -> float:
	var bb: Rect2 = Lb["bb"]
	if not bb.has_point(q):
		return h
	var nx: int = Lb["nx"]
	var nz: int = Lb["nz"]
	var CAP: PackedFloat32Array = Lb["CAP"]
	var W: PackedFloat32Array = Lb["W"]
	var fx := (q.x - bb.position.x) / TH_LF_CELL
	var fz := (q.y - bb.position.y) / TH_LF_CELL
	var i := clampi(floori(fx), 0, nx - 2)
	var j := clampi(floori(fz), 0, nz - 2)
	var tx := clampf(fx - i, 0.0, 1.0)
	var tz := clampf(fz - j, 0.0, 1.0)
	var k := j * nx + i
	var cap := lerpf(lerpf(CAP[k], CAP[k + 1], tx), lerpf(CAP[k + nx], CAP[k + nx + 1], tx), tz)
	if h <= cap:
		return h
	var w := lerpf(lerpf(W[k], W[k + 1], tx), lerpf(W[k + nx], W[k + nx + 1], tx), tz)
	return h - (h - cap) * w


## the ground at (x, z) given h (pure: the chunk workers call it): the laybacks' caps, then the benches
func terrace_h(x: float, z: float, h: float) -> float:
	# one read of the record (set_theodiga_terrace swaps it whole while the workers run: one call sees one record)
	var T: Dictionary = terrace
	if T.is_empty() or not (T["box"] as Rect2).has_point(Vector2(x, z)):
		return h
	var p := Vector2(x, z) - (T["c"] as Vector2)
	var q := Vector2(p.dot(T["n"]), p.dot(T["d"]))
	if not (T["ubox"] as Rect2).has_point(q):
		return h
	for Lb: Dictionary in (T["lays"] as Array):
		h = _th_lay(Lb, q, h)
	for B: Dictionary in (T["benches"] as Array):
		h = _th_bench(B, q, h)
	return h


## Theodiga's landforms at a scene point: [id of the record whose outline holds it, its level or NAN], or ["", NAN] (the tests)
func theodiga_landform_at(x: float, z: float) -> Array:
	if terrace.is_empty():
		return ["", NAN]
	var q := dam_uw(x, z) if not dam.is_empty() else Vector2.ZERO
	for B: Dictionary in (terrace["benches"] as Array):
		if _poly_sd(B["poly"], q) <= 0.0:
			return [B["id"], float(B["level"]) + float(B["fall"]) * (q.x - float(B["u0"]))]
	for Lb: Dictionary in (terrace["lays"] as Array):
		if _poly_sd(Lb["poly"], q) <= 0.0:
			return [Lb["id"], NAN]
	return ["", NAN]


## (u, w) of a scene point in the dam's frame
func dam_uw(x: float, z: float) -> Vector2:
	var p := Vector2(x, z) - (dam["c"] as Vector2)
	return Vector2(p.dot(dam["n"]), p.dot(dam["d"]))


## the ground at (x, z) given the drawn ground h (pure: the chunk workers call it): cut only
func dam_h(x: float, z: float, h: float) -> float:
	var q := dam_uw(x, z)
	var b: float = dam["b"]
	# s: how far past the block's ends (0 inside it)
	var s := maxf(DAM_W0 - q.y, q.y - DAM_W1)
	s = maxf(s, 0.0)
	if s >= DAM_OPEN:
		return h
	var t := 1.0 - smoothstep(0.0, DAM_RAMP, s)
	var au := absf(q.x)
	# THE CANYON OPENS INTO THE GORGE (the owner, 2026-12-08: "blend canyon into gorge"): inside the block the cut's walls are
	# sheer behind the page's faces; past its ends no face hides them, so there they lean back to a gorge's (DAM_OPEN_WALL) over
	# DAM_LEAN while the whole cut eases out over DAM_OPEN. Leaning a wall back cuts the wedge behind it: over DAM_LEAN its depth
	# (at most about 300 m) changes about 1.5 m a metre along the gorge, where the 2026-12-08 dam shots' 100 m lean drew grey walls
	# facing down it; and the section starts as the block's own, so its notch does not end square at the block's ends either
	var f := smoothstep(0.0, DAM_OPEN, s)
	# (its run, metres out a metre up, eased: the slope itself eased stood near-sheer most of the way, the run eased linearly
	# cut 40 m within 10 m of the ends)
	# lay: away from the dam inside the block (THE WALLS LAY BACK), 0 where it meets the walls
	var lay := smoothstep(0.0, DAM_IN_LEAN, maxf(maxf(DAM_D0 - q.y, q.y - DAM_D1), 0.0))
	var inv_in := lerpf(1.0 / DAM_WALL, 1.0 / (DAM_CH * DAM_S / DAM_IN_RUN), lay)
	var wall := 1.0 / lerpf(inv_in, 1.0 / DAM_OPEN_WALL, smoothstep(0.0, DAM_LEAN, s))
	var cw := lerpf(h, b + _dam_foot(au - DAM_UI, maxf(DAM_FILLET, DAM_FILLET_K * wall)) * wall, 1.0 - f)
	var hb := clampf(0.5 + 0.5 * (h - cw) / DAM_BRINK, 0.0, 1.0)
	var g := minf(minf(h, cw), lerpf(h, cw, hb) - DAM_BRINK * hb * (1.0 - hb))
	# the page's floor is the ground: where the drawn bed dips under the foot (the reach's -660 near the downstream end) it is
	# set to the foot, so the floor never stands over air
	if au <= DAM_UI and t > 0.0:
		g = lerpf(g, b, t)
	# the page's plateau sheets are buried: the ground stands just over the rim under them, so the plateau is the ground's
	# (its rock and grass, eased out past DAM_UO and past the block's ends), never the sheets' flat shelves and their cut edges
	var tf := 1.0 - smoothstep(0.0, DAM_FILL_RAMP, s)
	if au > DAM_UI and tf > 0.0:
		var rim := b + DAM_CH * DAM_S + DAM_BURY
		var e := 1.0 - smoothstep(DAM_UO, DAM_UO + DAM_EASE, au)
		# past the block's ends no face stands at DAM_UI to hide the fill's edge: there it rises from the floor's edge over 150 m
		# (eased in over DAM_FILL_IN: the faces' line goes on as a wall that lays back; at 20 m it dropped 200 m in 20 m)
		# and inside it away from the dam (THE WALLS LAY BACK): at the dam the rim at DAM_UI (its ends in the walls)
		# (the run, not the rise, eased: a lerp of the sheer step and the ramp left a sheer part standing in the open; THE WALLS'
		# FOOT ON THE GRID)
		# (below the dam only: above it the reservoir stands at the walls, and the crest terrace's floor is the fill's at the
		# abutment, so there the rise is the lerp as it was)
		if q.y > DAM_D1:
			var run := minf(DAM_IN_RUN, DAM_RUN_MIN + DAM_RUN_K * (q.y - DAM_D1))
			run = maxf(run, lerpf(DAM_RUN_MIN, DAM_IN_RUN, smoothstep(0.0, DAM_FILL_IN, s)))
			e *= smoothstep(DAM_UI, DAM_UI + run, au)
		else:
			e *= lerpf(1.0, smoothstep(DAM_UI, DAM_UI + DAM_IN_RUN, au), maxf(lay, smoothstep(0.0, DAM_FILL_IN, s)))
		g = maxf(g, lerpf(g, rim, e * tf))
	return g


## ROOMS IN A HILLSIDE (the owner, 2026-12-23: "have the interior room mask/override the slope", as Kenshi does). Houses standing
## level in a slope hand the region a mask of their plots: the ground is not drawn in them (es_ground.gdshader house_mask), nothing
## grows in them (dam_keep), and whoever walks the town is let through the ground's collider in them (the town's to do: the
## strongbow mount's let_through). height_at still answers with the hill.
##   m: o (scene frame, whole metres), ax, az (its axes, unit), x0, z0 (its corner along them), cell, nx, nz,
##   D (bytes, a cell's middle each: the distance to the nearest plot's edge, 0 .. 255 for -1 .. +1 m); {}: none. Main thread
const HOUSE_KEEP := 0.8           # the plants stand this far off a plot
var house_mask := {}              # (swapped whole, never written in place: the plants' workers read it)


func set_house_mask(m: Dictionary) -> void:
	house_mask = m
	if mat_ground == null:
		return
	if m.is_empty():
		mat_ground.set_shader_parameter("house_mask_box", Vector4.ZERO)
		return
	var img := Image.create_from_data(int(m["nx"]), int(m["nz"]), false, Image.FORMAT_R8, m["D"])
	var ax: Vector2 = m["ax"]
	var az: Vector2 = m["az"]
	var c := float(m["cell"])
	mat_ground.set_shader_parameter("house_mask", ImageTexture.create_from_image(img))
	mat_ground.set_shader_parameter("house_mask_ax", Vector4(ax.x, ax.y, az.x, az.y))
	mat_ground.set_shader_parameter("house_mask_o", m["o"])
	mat_ground.set_shader_parameter("house_mask_box", Vector4(float(m["x0"]), float(m["z0"]), float(m["nx"]) * c, float(m["nz"]) * c))


## how far a point (scene frame) is from the nearest masked plot, metres: under 0 in one, never over 1
func house_sd(x: float, z: float) -> float:
	var m := house_mask
	if m.is_empty():
		return 1.0
	var d := Vector2(x, z) - (m["o"] as Vector2)
	var c := float(m["cell"])
	var u := (d.dot(m["ax"]) - float(m["x0"])) / c - 0.5
	var v := (d.dot(m["az"]) - float(m["z0"])) / c - 0.5
	var nx := int(m["nx"])
	if u < 0.0 or v < 0.0 or u >= float(nx - 1) or v >= float(int(m["nz"]) - 1):
		return 1.0
	var i := int(u)
	var j := int(v)
	var D: PackedByteArray = m["D"]
	var k := j * nx + i
	return lerpf(lerpf(D[k], D[k + 1], u - i), lerpf(D[k + nx], D[k + nx + 1], u - i), v - j) / 127.5 - 1.0


## a square (scene frame) the mask's town may reach (the sward asks its keep-outs only where something stands: xa_sampler grass_cell)
func house_near(r: Rect2) -> bool:
	var m := house_mask
	if m.is_empty():
		return false
	var s := Vector2(float(m["nx"]), float(m["nz"])) * float(m["cell"]) * 0.5
	var ax: Vector2 = m["ax"]
	var az: Vector2 = m["az"]
	var c := (m["o"] as Vector2) + ax * (float(m["x0"]) + s.x) + az * (float(m["z0"]) + s.y)
	return Rect2(c, Vector2.ZERO).grow(s.length() + 1.0).intersects(r, true)


## what the plants, the sward's bushes and the grass keep off: the block's floor and the faces' feet, the houses in a hillside
func dam_keep(x: float, z: float) -> bool:
	if not house_mask.is_empty() and house_sd(x, z) < HOUSE_KEEP:
		return true
	for s: Vector3 in site_keeps:
		if (x - s.x) * (x - s.x) + (z - s.y) * (z - s.y) < s.z * s.z:
			return true
	if dam.is_empty() or not (dam["box"] as Rect2).has_point(Vector2(x, z)):
		return false
	var q := dam_uw(x, z)
	return q.y >= DAM_W0 - 20.0 and q.y <= DAM_W1 + 20.0 and absf(q.x) <= DAM_UI + 25.0


## the region's streams stop in the block: the page's own water runs there (eh_region_ground's stream draw)
func _stream_cut(x: float, z: float) -> bool:
	if dam.is_empty() or not (dam["box"] as Rect2).has_point(Vector2(x, z)):
		return false
	var q := dam_uw(x, z)
	return q.y >= DAM_W0 - DAM_RAMP and q.y <= DAM_W1 + 20.0 and absf(q.x) <= DAM_UI


## the depth cut at (dx, dz) from Abora's centre, for a level of `cell` metres (pure: the chunk workers call it)
static func gully_cut(dx: float, dz: float, r: float, cell: float) -> float:
	var rd := sqrt(dx * dx + dz * dz)
	if rd >= r * 1.35 or rd < 80.0:
		return 0.0
	var w := (1.0 - smoothstep(r, r * 1.35, rd)) * smoothstep(80.0, 420.0, rd)
	var ux := dx / rd
	var uz := dz / rd
	var cut := 0.0
	for oc in range(3):
		var nn: float = GULLY_N[oc]
		var sp := TAU * rd / (2.0 * nn)                 # metres between gullies here
		var ow := 1.0 - smoothstep(sp * 0.16, sp * 0.33, cell)
		if ow <= 0.0:
			continue
		var k := nn / TAU + rd / GULLY_LEN[oc]
		# the meander: the circle's point turned a little by a slow field of the distance out
		var tw := (vnoise(rd / 300.0, float(oc) * 7.0, SEED + 50 + oc) - 0.5) * 0.9 / k
		var cx := ux * cos(tw) - uz * sin(tw)
		var cz := ux * sin(tw) + uz * cos(tw)
		var n := vnoise(cx * k + 13.0 * (oc + 1), cz * k + 7.0 * (oc + 1), SEED + 40 + oc)
		var v := absf(n * 2.0 - 1.0)                     # 0 on the gully's line
		var prof := 1.0 - smoothstep(0.0, 0.62, v)
		cut += minf(GULLY_D[oc], sp * GULLY_STEEP) * prof * prof * ow   # never deeper than its spacing allows: a gully, not a trench
	return cut * w


## the scene's update, in the local frame: the rings, the collision and the water round the eye
func update_local(local_eye: Vector3, local_walker: Vector3 = Vector3(INF, 0.0, 0.0)) -> void:
	var w := local_walker if local_walker.x == INF else local_to_scene(local_walker)
	update(local_to_scene(local_eye), w)
