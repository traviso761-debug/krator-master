extends SceneTree
## THE COMPRESSED-GROUND TEST STRIP's shots (coordinator, 2026-12-03: "a test strip ... the owner judges"). Reads the strip's
## bake (godot/data/xanadu-strip/, openworld/xanadu-sphere/tools/bake_strip.py: Erehwon to the west watch fort, and Erehwon's
## shore to Mount Abora, at k 7 under height versions a, b, c, d and at k 13 under c) and draws each version's ground with the
## sphere's own ground material (the X1 bake's layers), Lake Erehwon's water at -520 m (core water_still), the road between
## the towns as a gravel ribbon and the midday sky (krator/sky.gd at Erehwon, day 30). No flora, no towns: the ground alone.
## GPU only, on the RTX lane (never headless: godot/CLAUDE.md):
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --script res://tests/xanadu_strip_shots.gd -- --out=<dir> [--only=fort-k7c,...]
## Views: fort-*: eye (from Erehwon toward the fort at 1.7 m), oblique (high, the whole strip), seam (Erehwon's footprint edge
## and its blend band, from 140 m); abora-*: eye (from Erehwon's shore at 1.7 m), oblique (high, the lake and the cone).

const XaRegion := preload("res://krator/xa_region_ground.gd")
const SkyScript := preload("res://krator/sky.gd")
const STILL_SHADER := preload("res://shaders/water_still.gdshader")
var STRIP := "res://data/xanadu-strip/"   # --data=corridor: the walk's corridor (bake_corridor.py), godot/data/xanadu-corridor/
var corridor := false                     # the corridor's frame: t south (Godot z = t); its water per cell, its rivers and views
const ER_PX := Vector2(841.0, 1507.9)
const CHUNK := 128
const SETTLE := 40
const VIEW_FRAMES := 24
## the far skirt's slope blend (the patch's ground keeps xanadu_open.gd's 2.0): see _far
const FAR_SLOPE_SOFT := 6.0
# THE CORRIDOR'S LOOK (its first shots, 2026-12-04): its steep faces drew as pale mist, the model's white limestone and blue
# basalt under the haze, scree from about 21 degrees. A wet green valley's slopes are grassed to about 30 degrees and its rock is
# dark and mossy: the slope blend wider (3) and the rock two moss-dark greys. A trail is a footpath, 2 m (a 4 m ribbon filled
# the eye shots' foreground)
const CORR_SLOPE_SOFT := 3.0
const CORR_SLOPE_SHIFT := 0.15    # es_ground's thresholds on steeper ground: the drawn slopes are about 3x the real ones
const CORR_ROCK_A := Vector3(0.075, 0.072, 0.058)
const CORR_ROCK_B := Vector3(0.13, 0.125, 0.095)
const TRAIL_W := 2.0

var out_dir := ""
var only: Array = []
var doc: Dictionary = {}
var entries: Array = []
var mat_ground: ShaderMaterial = null
var mat_road: StandardMaterial3D = null
var sky: Node = null
var cam: Camera3D = null
var holder: Node3D = null

var ei := -1                     # the entry being drawn
var H := PackedFloat32Array()
var TW := PackedFloat32Array()       # the corridor's terrace weight per cell (CUSTOM2.x; es_ground.gdshader THE TERRACES)
var mat_corr: ShaderMaterial = null    # the corridor's own ground material (CORR_* below)
var nx := 0
var nz := 0
var s0 := 0.0
var t0 := 0.0
var cell := 10.0
var base := -520.0
var todo: Array = []             # chunks still to build: [i0, j0]
var views: Array = []            # [name, eye, at]
var vi := 0
var wait := 0
var drawn0 := 0
var shots: Array = []
var fails := 0
var sky_tuned := false
var rings: Array = []
var fog_world := 0.0                # the sky's fog at 1.7 atm; the high obliques draw at a tenth of it (14-20 km views)
var clim_uv := Vector2(1150.0 / 4080.0, (20.0 + 40.0) / 63.75)   # the shader's climate bytes (rain, mean temperature): Erehwon's, the whole strip


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.get_slice("=", 1)
		elif a.begins_with("--only="):
			only = Array(a.get_slice("=", 1).split(","))
		elif a == "--data=corridor":
			corridor = true
			STRIP = "res://data/xanadu-corridor/"
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://../shots/xanadu-strip")
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	DisplayServer.window_set_size(Vector2i(1600, 900))
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(STRIP + ("corridor.json" if corridor else "strip.json")))
	if not (d is Dictionary):
		push_error("xanadu_strip_shots: no strip (python openworld/xanadu-sphere/tools/bake_strip.py)")
		quit(2)
		return
	doc = d
	base = float(doc["base_m"])
	cell = float(doc["cell_m"])
	for e_v: Variant in (doc["entries"] as Array):
		var e: Dictionary = e_v
		if only.is_empty() or only.has("%s-%s" % [e["patch"], e["version"]]):
			entries.append(e)
	_setup_material()
	_setup_sky()
	cam = Camera3D.new()
	cam.near = 0.5
	cam.far = 90000.0
	cam.fov = 60.0
	root.add_child(cam)
	cam.current = true
	_next_entry()


## the sphere's ground material, as xanadu_open.gd sets it (the X1 bake's layers and climate)
func _setup_material() -> void:
	var region: RefCounted = XaRegion.new()
	if not bool(region.call("load_data")):
		push_error("xanadu_strip_shots: the X1 ground index will not load (bake_xanadu_ground.py)")
	mat_ground = region.call("_layers_material")
	var meta: Dictionary = region.get("meta")
	var clim: Dictionary = meta.get("climate", {})
	(load("res://xanadu_open.gd") as GDScript).call("ground_look", mat_ground, meta)
	if not clim.is_empty():
		clim_uv = Vector2(float(clim.get("rain_mm", 1150.0)) / 4080.0, (float(clim.get("tm", 20.0)) + 40.0) / 63.75)
		print("climate: rain %.0f mm, mean %.1f C, snow line %.0f m" % [float(clim.get("rain_mm", 1150.0)), float(clim.get("tm", 20.0)), float(clim.get("snowline_m", 99999.0))])
	# the road: the same layers' gravel, world-projected (a marker of where the road runs, not a road kit)
	mat_road = StandardMaterial3D.new()
	var alb: Variant = mat_ground.get_shader_parameter("tex_scree_albedo")
	if alb is Texture2D:
		mat_road.albedo_texture = alb
	mat_road.albedo_color = Color(0.92, 0.86, 0.74)
	mat_road.uv1_triplanar = true
	mat_road.uv1_world_triplanar = true
	mat_road.uv1_scale = Vector3(0.35, 0.35, 0.35)
	mat_road.roughness = 0.95


func _setup_sky() -> void:
	sky = SkyScript.new()
	sky.set("site_px", ER_PX)
	sky.set("pressure", 1.70)
	sky.set("cover", 0.06)
	sky.set("hour", 12.0)
	sky.set("day", 30.0)
	sky.set("running", false)
	root.add_child(sky)


## after the sky's own _ready (it builds its model, environment and sun there): esper.gd's tuning, dry air for long views
func _tune_sky() -> void:
	var pr: Variant = sky.get("preset")
	if pr is Dictionary and (pr as Dictionary).get("air") is Dictionary:
		((pr as Dictionary)["air"] as Dictionary)["fogDensity"] = 0.000022
	sky.call("_update")
	var env: Variant = sky.get("env")
	if env is Environment:
		(env as Environment).tonemap_mode = Environment.TONE_MAPPER_AGX
		(env as Environment).tonemap_white = 6.0
		(env as Environment).ssao_enabled = true
	var sun: Variant = sky.get("sun")
	if sun is DirectionalLight3D:
		(sun as DirectionalLight3D).directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		(sun as DirectionalLight3D).directional_shadow_max_distance = 4000.0
	sky_tuned = true
	if env is Environment:
		fog_world = (env as Environment).fog_density
		print("fog density %.7f" % fog_world)


func _hs(s: float, t: float) -> float:
	var fi := clampf((s - s0) / cell, 0.0, nx - 1.001)
	var fj := clampf((t - t0) / cell, 0.0, nz - 1.001)
	var i := int(fi)
	var j := int(fj)
	var a := fi - i
	var b := fj - j
	var h00 := H[j * nx + i]
	var h10 := H[j * nx + i + 1]
	var h01 := H[(j + 1) * nx + i]
	var h11 := H[(j + 1) * nx + i + 1]
	return lerpf(lerpf(h00, h10, a), lerpf(h01, h11, a), b)


## drawn (s, t) and a height to the Godot frame: x = s, z = -t (the map is not mirrored); the corridor's t runs south: z = t
func _p(s: float, t: float, y: float) -> Vector3:
	return Vector3(s, y, t if corridor else -t)


func _next_entry() -> void:
	if holder != null:
		holder.queue_free()
		holder = null
	ei += 1
	if ei >= entries.size():
		_report()
		quit(1 if fails > 0 else 0)
		return
	var e: Dictionary = entries[ei]
	nx = int(e["nx"])
	nz = int(e["nz"])
	s0 = float(e["s0"])
	t0 = float(e["t0"])
	H = FileAccess.get_file_as_bytes(STRIP + str(e["file"])).to_float32_array()
	if H.size() != nx * nz:
		push_error("xanadu_strip_shots: %s holds %d heights, wants %d" % [e["file"], H.size(), nx * nz])
		fails += 1
		_next_entry()
		return
	holder = Node3D.new()
	holder.name = "%s-%s" % [e["patch"], e["version"]]
	root.add_child(holder)
	todo = []
	for j in range(0, nz - 1, CHUNK):
		for i in range(0, nx - 1, CHUNK):
			todo.append([i, j])
	if corridor:
		TW = PackedFloat32Array()
		if e.has("terrace_file"):
			TW = FileAccess.get_file_as_bytes(STRIP + str(e["terrace_file"])).to_float32_array()
		mat_corr = mat_ground.duplicate() as ShaderMaterial
		mat_corr.set_shader_parameter("slope_soft", CORR_SLOPE_SOFT)
		mat_corr.set_shader_parameter("slope_shift", CORR_SLOPE_SHIFT)
		mat_corr.set_shader_parameter("far_rock_a", CORR_ROCK_A)
		mat_corr.set_shader_parameter("far_rock_b", CORR_ROCK_B)
		mat_corr.set_shader_parameter("terrace_rise", float(e.get("terrace_rise", 2.5)))
		mat_corr.set_shader_parameter("terrace_riser", float(e.get("terrace_riser", 0.3)))
		_corridor_water(e)
		for tr_v: Variant in (e.get("trails", []) as Array):
			if tr_v is Array:
				_road(tr_v as Array, TRAIL_W).name = "Trail"
	else:
		_water(e)
	if e.get("far") is Dictionary:
		_far(e["far"] as Dictionary)
	if e.get("road") is Array:
		_road(e["road"] as Array)
	var fa: Dictionary = (e["footprints"] as Array)[0]
	rings = []
	for rr: float in [float(fa["r"]), float(fa["r"]) + float(doc["blend_m"])]:
		var ring: Array = []
		for q in range(721):
			var an := TAU * q / 720.0
			ring.append([float(fa["s"]) + rr * cos(an), float(fa["t"]) + rr * sin(an)])
		var mi_r := _road(ring, 2.0)
		mi_r.name = "SeamMark"
		mi_r.visible = false
		rings.append(mi_r)
	_make_views(e)
	vi = -1
	wait = 0
	print("%s: %d x %d cells, %d chunks" % [holder.name, nx, nz, todo.size()])


## the far land (bake_strip.py FAR_*: the owner's "another mountain in the distance on the left"): a coarse skirt round the patch,
## cast from the scale model through the same drawn -> real map. Quads wholly inside the patch are skipped; the skirt's corners
## inside it sink 20 m, so where the two overlap at the patch's edge the patch's own ground is the one drawn
func _far(f: Dictionary) -> void:
	var fnx := int(f["nx"])
	var fnz := int(f["nz"])
	var fc := float(f["cell_m"])
	var fs0 := float(f["s0"])
	var ft0 := float(f["t0"])
	var FH := FileAccess.get_file_as_bytes(STRIP + str(f["file"])).to_float32_array()
	if FH.size() != fnx * fnz:
		push_error("xanadu_strip_shots: %s holds %d heights, wants %d" % [f["file"], FH.size(), fnx * fnz])
		fails += 1
		return
	var ps1 := s0 + (nx - 1) * cell
	var pt1 := t0 + (nz - 1) * cell
	var inside := func(s: float, t: float) -> bool:
		return s > s0 and s < ps1 and t > t0 and t < pt1
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var col := PackedColorArray()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	for j in range(fnz):
		for i in range(fnx):
			var s := fs0 + i * fc
			var t := ft0 + j * fc
			var h := FH[j * fnx + i] - (20.0 if inside.call(s, t) else 0.0)
			var hx := (FH[j * fnx + mini(i + 1, fnx - 1)] - FH[j * fnx + maxi(i - 1, 0)]) / ((mini(i + 1, fnx - 1) - maxi(i - 1, 0)) * fc)
			var ht := (FH[mini(j + 1, fnz - 1) * fnx + i] - FH[maxi(j - 1, 0) * fnx + i]) / ((mini(j + 1, fnz - 1) - maxi(j - 1, 0)) * fc)
			v.append(_p(s, t, h))
			n.append(Vector3(-hx, 1.0, ht).normalized())
			col.append(Color(0.0, 0.0, 0.0, 1.0))
			uv.append(clim_uv)
	for j in range(fnz - 1):
		for i in range(fnx - 1):
			var sa := fs0 + i * fc
			var ta := ft0 + j * fc
			if inside.call(sa, ta) and inside.call(sa + fc, ta) and inside.call(sa, ta + fc) and inside.call(sa + fc, ta + fc):
				continue
			var a := j * fnx + i
			idx.append_array([a, a + fnx, a + 1, a + 1, a + fnx, a + fnx + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = col
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.name = "FarLand"
	mi.mesh = am
	# the skirt's own copy of the ground: its 250 m triangles carry the slope in their blended normals, and the ground's
	# scree/rock threshold (slope_soft 2) drew a white sawtooth stripe across the right-hand ridge where the contour of that
	# threshold crossed them. Here the slope blends over a far wider range (es_ground.gdshader: slope_soft), with no edge to kink
	var far_mat := mat_ground.duplicate() as ShaderMaterial
	far_mat.set_shader_parameter("slope_soft", FAR_SLOPE_SOFT)
	mi.material_override = far_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(mi)
	# the lake reaches the skirt's edge too
	var lake := holder.get_node("LakeErehwon") as MeshInstance3D
	var w := (fnx - 1) * fc
	var d := (fnz - 1) * fc
	(lake.mesh as PlaneMesh).size = Vector2(w, d)
	lake.position = _p(fs0 + w * 0.5, ft0 + d * 0.5, base)


func _water(_e: Dictionary) -> void:
	var w := (nx - 1) * cell
	var d := (nz - 1) * cell
	var pm := PlaneMesh.new()
	pm.size = Vector2(w, d)
	pm.subdivide_width = 64
	pm.subdivide_depth = 32
	var m := ShaderMaterial.new()
	m.shader = STILL_SHADER
	m.set_shader_parameter("colour", Vector3(0.035, 0.085, 0.11))
	m.set_shader_parameter("roughness", 0.05)
	var mi := MeshInstance3D.new()
	mi.name = "LakeErehwon"
	mi.mesh = pm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = _p(s0 + w * 0.5, t0 + d * 0.5, base)
	holder.add_child(mi)


## a gravel ribbon (7 m: the bake's least-cost road; 2 m: the seam view's marks of the footprint edge r and the band's outer edge
## r + bw) 0.25 m over the ground
func _road(rd: Array, width := 7.0) -> MeshInstance3D:
	var pts: Array = []
	for p_v: Variant in rd:
		var p: Array = p_v
		pts.append(Vector2(float(p[0]), float(p[1])))
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var idx := PackedInt32Array()
	for k in range(pts.size()):
		var a: Vector2 = pts[maxi(k - 1, 0)]
		var b: Vector2 = pts[mini(k + 1, pts.size() - 1)]
		var dir := (b - a).normalized()
		var side := Vector2(-dir.y, dir.x) * width * 0.5
		var c: Vector2 = pts[k]
		for q: Vector2 in [c + side, c - side]:
			v.append(_p(q.x, q.y, _hs(q.x, q.y) + 0.25))
			n.append(Vector3.UP)
		if k > 0:
			var i0 := (k - 1) * 2
			# clockwise seen from above (Vulkan front faces; the corridor's z = t mirrors it)
			if corridor:
				idx.append_array([i0, i0 + 1, i0 + 2, i0 + 1, i0 + 3, i0 + 2])
			else:
				idx.append_array([i0, i0 + 2, i0 + 1, i0 + 1, i0 + 2, i0 + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.name = "Road"
	mi.mesh = am
	mi.material_override = mat_road
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(mi)
	return mi


func _chunk(i0: int, j0: int) -> void:
	var i1 := mini(i0 + CHUNK, nx - 1)
	var j1 := mini(j0 + CHUNK, nz - 1)
	var w := i1 - i0 + 1
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var col := PackedColorArray()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	var cu := PackedFloat32Array()
	var terr := corridor and TW.size() == nx * nz
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var h := H[j * nx + i]
			var hx := (H[j * nx + mini(i + 1, nx - 1)] - H[j * nx + maxi(i - 1, 0)]) / ((mini(i + 1, nx - 1) - maxi(i - 1, 0)) * cell)
			var ht := (H[mini(j + 1, nz - 1) * nx + i] - H[maxi(j - 1, 0) * nx + i]) / ((mini(j + 1, nz - 1) - maxi(j - 1, 0)) * cell)
			v.append(_p(s0 + i * cell, t0 + j * cell, h))
			n.append(Vector3(-hx, 1.0, -ht if corridor else ht).normalized())     # z = -t, so dh/dz = -dh/dt (the corridor: z = t)
			col.append(Color(0.0, 0.0, 0.0, 1.0))
			uv.append(clim_uv)
			if terr:
				cu.append_array([TW[j * nx + i], 0.0, 0.0, 0.0])
	for j in range(j1 - j0):
		for i in range(i1 - i0):
			var a := j * w + i
			var b := a + 1
			var c := a + w
			var d := c + 1
			# clockwise from above: the strip's z = -t; the corridor's z = t mirrors the rows, so its triangles turn the other way
			if corridor:
				idx.append_array([a, b, c, b, d, c])
			else:
				idx.append_array([a, c, b, b, c, d])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = col
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = idx
	var fmt := 0
	if terr:
		arr[Mesh.ARRAY_CUSTOM2] = cu
		fmt = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, fmt)
	var mi := MeshInstance3D.new()
	mi.mesh = am
	mi.material_override = mat_corr if corridor and mat_corr != null else mat_ground
	holder.add_child(mi)


## the corridor's water: each lake cell a quad at its own level (Lake Erehwon, the lagunas, the Rift's lakes), and each river a
## ribbon on its drawn bed, carved into the ground by the bake (its steep reaches fall as cascades)
func _corridor_water(e: Dictionary) -> void:
	var L := FileAccess.get_file_as_bytes(STRIP + str(e["water_file"])).to_float32_array()
	var m := ShaderMaterial.new()
	m.shader = STILL_SHADER
	m.set_shader_parameter("colour", Vector3(0.035, 0.085, 0.11))
	m.set_shader_parameter("roughness", 0.05)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var idx := PackedInt32Array()
	for j in range(nz - 1):
		for i in range(nx - 1):
			var lv := L[j * nx + i]
			if lv < -1e5:
				continue
			var q := v.size()
			var hs := cell * 0.5
			var c := Vector2(s0 + i * cell, t0 + j * cell)
			for o: Vector2 in [Vector2(-hs, -hs), Vector2(hs, -hs), Vector2(-hs, hs), Vector2(hs, hs)]:
				v.append(_p(c.x + o.x, c.y + o.y, lv))
				n.append(Vector3.UP)
			idx.append_array([q, q + 1, q + 2, q + 1, q + 3, q + 2])
	if v.size() > 0:
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_INDEX] = idx
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mi := MeshInstance3D.new()
		mi.name = "Lakes"
		mi.mesh = am
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(mi)
	for r_v: Variant in (e.get("rivers", []) as Array):
		var pts: Array = (r_v as Dictionary)["pts"]
		var rv := PackedVector3Array()
		var rn := PackedVector3Array()
		var ri := PackedInt32Array()
		for k in range(pts.size()):
			var a: Array = pts[maxi(k - 1, 0)]
			var b: Array = pts[mini(k + 1, pts.size() - 1)]
			var dir := Vector2(float(b[0]) - float(a[0]), float(b[1]) - float(a[1])).normalized()
			var side := Vector2(-dir.y, dir.x) * 3.0
			var p: Array = pts[k]
			var c := Vector2(float(p[0]), float(p[1]))
			for q: Vector2 in [c + side, c - side]:
				rv.append(_p(q.x, q.y, float(p[2]) - 0.2))
				rn.append(Vector3.UP)
			if k > 0:
				var i0 := (k - 1) * 2
				ri.append_array([i0, i0 + 1, i0 + 2, i0 + 1, i0 + 3, i0 + 2])
		if rv.size() < 4:
			continue
		var arr2 := []
		arr2.resize(Mesh.ARRAY_MAX)
		arr2[Mesh.ARRAY_VERTEX] = rv
		arr2[Mesh.ARRAY_NORMAL] = rn
		arr2[Mesh.ARRAY_INDEX] = ri
		var am2 := ArrayMesh.new()
		am2.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr2)
		var mr := MeshInstance3D.new()
		mr.name = "River"
		mr.mesh = am2
		mr.material_override = m
		mr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(mr)


func _make_views(e: Dictionary) -> void:
	views = []
	if corridor:
		for w_v: Variant in (e.get("views", []) as Array):
			var w: Dictionary = w_v
			var ey: Array = w["eye"]
			var at: Array = w["at"]
			views.append([str(w["name"]), _p(float(ey[0]), float(ey[1]), float(ey[2])), _p(float(at[0]), float(at[1]), float(at[2]))])
		return
	var fps: Array = e["footprints"]
	var A: Dictionary = fps[0]
	var B: Dictionary = fps[1]
	var bw := float(doc["blend_m"])
	if str(e["patch"]) == "fort":
		var dc := float(B["s"])
		# eye: in Erehwon, 1.7 m over its ground (or the water), toward the fort
		var es := 900.0
		var ey := maxf(_hs(es, 0.0), base) + 1.7
		views.append(["eye", _p(es, 0.0, ey), _p(dc, 0.0, maxf(_hs(dc, 0.0), base) + 30.0)])
		# oblique: high over Erehwon's flank, the whole strip in view
		var span := dc + 2.0 * float(A["r"])
		var mid := dc * 0.5
		# (about 8 km from the strip's middle, a 75-degree lens: from 15 km the 1.7 atm air's own haze hides the ground)
		views.append(["oblique", _p(mid - span * 0.32, -span * 0.42, base + span * 0.24), _p(mid, 0.0, _hs(mid, 0.0))])
		# seam: Erehwon's footprint edge (r) and its blend band (r .. r + bw) toward the fort, from 140 m to the side
		# (on the dry south side, 60 degrees off the axis: toward the fort the band runs into a 2,777 m peak 10 km west of the city)
		var sm := float(A["r"]) + bw * 0.5
		var u := Vector2(cos(deg_to_rad(60.0)), sin(deg_to_rad(60.0)))
		var tg := Vector2(-u.y, u.x)
		var c := u * sm
		var ev := c + u * 900.0 - tg * 1300.0
		var gy := maxf(_hs(c.x, c.y), base)
		views.append(["seam", _p(ev.x, ev.y, maxf(_hs(ev.x, ev.y), base) + 450.0), _p(c.x, c.y, gy)])
	else:
		var sa := float(B["s"])
		var ta := float(B["t"])
		var top := _hs(sa, ta)
		# eye: Erehwon's shore toward the summit (the last land before the lake, walking from the town)
		var shore := 0.0
		for k in range(0, 600):
			var s := 10.0 * k
			if _hs(s, 0.0) > base + 0.2 and _hs(s + 40.0, 0.0) < base - 0.2:
				shore = s
				break
		views.append(["eye", _p(shore, 0.0, maxf(_hs(shore, 0.0), base) + 1.7), _p(sa, ta, base + (top - base) * 0.45)])
		var span2 := sa - shore
		views.append(["oblique", _p(shore + span2 * 0.3, ta - span2 * 1.05, base + span2 * 0.55), _p(sa * 0.85, ta, base + (top - base) * 0.3)])


func _process(_dt: float) -> bool:
	if ei >= entries.size() or holder == null:
		return false
	if not sky_tuned:
		if sky.get("env") == null:
			return false
		_tune_sky()
	# build a few chunks a frame: never one long stall (the OS ghosts a window that stops answering, and its shots go stale)
	if not todo.is_empty():
		for _k in range(4):
			if todo.is_empty():
				break
			var c: Array = todo.pop_back()
			_chunk(int(c[0]), int(c[1]))
		return false
	if vi < 0:
		wait += 1
		if wait < SETTLE:
			return false
		vi = 0
		_aim()
		return false
	wait += 1
	if wait < VIEW_FRAMES:
		return false
	var e: Dictionary = entries[ei]
	var v: Array = views[vi]
	var name := "%s-%s-%s" % [e["patch"], e["version"], v[0]]
	var drawn := Engine.get_frames_drawn() - drawn0
	var img: Image = root.get_viewport().get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))
	var good := drawn >= VIEW_FRAMES - 3
	if not good:
		fails += 1
	shots.append({"shot": name + ".png", "eye": [v[1].x, v[1].y, v[1].z], "at": [v[2].x, v[2].y, v[2].z], "frames_drawn": drawn, "pass": good})
	print("%s  %s  (eye %.0f, %.0f, %.0f; %d of %d frames drawn)" % ["PASS" if good else "FAIL", name, v[1].x, v[1].y, v[1].z, drawn, VIEW_FRAMES])
	vi += 1
	if vi >= views.size():
		_next_entry()
	else:
		_aim()
	return false


func _aim() -> void:
	var v: Array = views[vi]
	for r_v: Variant in rings:
		(r_v as Node3D).visible = str(v[0]) == "seam"
	var env: Variant = sky.get("env")
	if env is Environment and fog_world > 0.0:
		(env as Environment).fog_density = fog_world * (0.1 if str(v[0]).ends_with("oblique") else 1.0)
	cam.global_position = v[1]
	cam.look_at(v[2], Vector3.UP)
	cam.fov = 75.0 if str(v[0]) == "oblique" and str((entries[ei] as Dictionary)["patch"]) == "fort" else 60.0
	wait = 0
	drawn0 = Engine.get_frames_drawn()


func _report() -> void:
	var f := FileAccess.open(out_dir.path_join("shots.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"probe": "godot/tests/xanadu_strip_shots.gd", "adapter": RenderingServer.get_video_adapter_name(), "shots": shots}, " "))
	f.close()
	print("xanadu_strip_shots: %d shots, %d failed; %s" % [shots.size(), fails, out_dir])
