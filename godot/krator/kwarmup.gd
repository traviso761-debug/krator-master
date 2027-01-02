extends Node
## KWARMUP (2026-12-22): the pipelines a place draws with, compiled behind the loading screen and not in play.
## Take it by path: `const KWarmup := preload("res://krator/kwarmup.gd")`.
##
##   var w: Node = KWarmup.warm(self, world_root, {"screen": ls, "step": 3})      # a LoadScreen and its step, both optional
##   var report: Dictionary = await w.finished                                    # w frees itself and all it drew
##   KWarmup.warm(self, null, {"items": [spark_scene, smoke_material, crate_mesh], "cover": true})   # things not built yet
##
## It walks the root (a few thousand nodes a frame; a node freed under it is passed over), lists every material once and
## every (shader, vertex layout, variant) once, then draws one tiny copy of each as a child of the viewport's camera, a few
## a frame, each for a few frames, under whatever covers the screen. A key drawn once in the process is not drawn again
## (the static registry), so a second town costs only what is new in it.
##
## WHAT GODOT 4.7 DOES ITSELF (docs: tutorials/performance/pipeline_compilations, Forward+ and Mobile only), and so what
## this pass is not for:
##   - ubershaders: one general pipeline per shader and vertex layout is compiled ahead, the specialised ones later on
##     workers while the general one draws (monitor PIPELINE_COMPILATIONS_SPECIALIZATION: no stall, a slower frame);
##   - at a mesh's load (..._MESH) and when a node first enters the tree, seen or not (..._SURFACE: "the stutter occurs on
##     that first frame"), the general pipelines of what the render server has met are compiled. A node already in the
##     tree a frame ago has had that done: drawing it again compiles nothing.
## WHAT THIS ADDS:
##   1. what is not in the tree yet: effects spawned in play (hit sparks, smoke: `items`), a streamed chunk or town warmed
##      from its built root before it is attached. The engine's own answer is a hidden copy kept in the scene; this is that
##      copy, freed afterwards. A GPUParticles3D's process shader is among them: it is made when the system first runs;
##   2. pairings the mesh's load cannot know: material_override and material_overlay, surface overrides, the same
##      material on a MultiMesh, on a skinned mesh, on particles or their trails, and a two-sided shadow caster;
##   3. the features the engine only learns by meeting them ("features that must be enabled early"): an omni or spot
##      light that casts shadows, met here in a 4 cm light if the walked root holds one or `lights` asks for it. (MSAA,
##      SDFGI, VoxelGI, probes and motion vectors are the viewport's and the environment's: the host must set the look
##      BEFORE it calls this, since everything compiled before a feature is met is compiled again after);
##   4. the wait: it holds the cover until the pipeline counters have stood still for three frames, so the first-frame
##      _SURFACE compile and the worker compiles fall behind the screen, and reports the counters before and after.
## It cannot bake anything to disk (the driver's cache does that; the 4.5 shader baker is an export setting).
##
## HEADLESS (no GPU): the walk and the registry run the same, nothing is drawn and no node is made ("draw": false in
## the report). The keys: a ShaderMaterial by its Shader, any other material by itself, each with the surface's vertex
## format (ArrayMesh) or the mesh's class, and the variant bits below. A material alone (no mesh given) is drawn on a
## one-triangle mesh with normals, tangents and UVs: right for a kit's layout, a guess for any other.
## Main thread only (it reads nodes). It starts no worker task, so there is nothing for KWorkers to join.

signal progress(done: int, total: int, label: String)
signal finished(report: Dictionary)

# (the variant bits; the Collector below carries the same)
const V_MULTIMESH := 1
const V_SKINNED := 2
const V_PARTICLES := 4
const V_TRAILS := 8
const V_OVERLAY := 16
const V_TWO_SIDED_SHADOW := 32
const V_PROCESS := 64


const LoadScreen := preload("res://krator/load_screen.gd")


static func defaults() -> Dictionary:
	var gpu := not is_headless()
	return {
		"per_frame": 32 if gpu else 8,    # new draws a frame
		"hold_frames": 2 if gpu else 3,   # frames each stays drawn
		"node_budget": 16000 if gpu else 4000, # nodes walked a frame
		"settle_max": 10 if gpu else 30,  # frames at most waited for the counters to stand still
		"items": [],                      # Material, Mesh, MultiMesh, PackedScene (instanced, walked, freed), Node; or Arrays of them
		"lights": [],                     # "omni_cube", "omni_dp", "spot": shadow kinds to meet even if the root has none
		"cover": false,                   # its own plain cover and bar (a host with no loading screen up)
		"screen": null, "step": -1,       # a LoadScreen and the step whose share of the bar this fills
		"on_progress": Callable(),        # called (fraction 0..1, label)
		"force": false,                   # draw even what the registry holds
		"dedup_base_materials": gpu,      # group StandardMaterial3D / ORMMaterial3D by shader pipeline features instead of instance ID
		"fast_proxy": gpu,                # draw 16-quad format-matched proxies and skip synchronous mesh.get_aabb() flushes
	}


static var _warm := {}                # key -> true: drawn once in this process

var report := {}
var is_done := false
var _col: Collector
var _o := {}
var _draw_on := true
var _state := 0
var _next := 0
var _total := 0
var _done := 0
var _drawn := 0
var _skipped := 0
var _frames := 0
var _slot := 0
var _live: Array = []                 # [node, frame born, job]
var _rig: Node3D
var _rig_cam: Camera3D
var _own_cam: Camera3D
var _cover: CanvasLayer
var _cover_bar: ProgressBar
var _dist := 0.5
var _size := 0.002
var _layer := 1
var _settle := 0
var _quiet := 0
var _last_pipes := -1
var _pipes0 := {}
var _t0 := 0
var _holds_vsync := false


## the walk: every material once, every pipeline key once, and the draws that cover them
class Collector extends RefCounted:
	const V_MULTIMESH := 1
	const V_SKINNED := 2
	const V_PARTICLES := 4
	const V_TRAILS := 8
	const V_OVERLAY := 16
	const V_TWO_SIDED_SHADOW := 32
	const V_PROCESS := 64             # a particle system's process shader (a compute pipeline)

	static var _proxy: ArrayMesh
	static var _fmt_proxies := {}     # "fmt.prim" -> 1-surface 1-triangle ArrayMesh (or false if format differs)

	## shader-pipeline feature signature for StandardMaterial3D / ORMMaterial3D when dedup_base_materials is enabled
	static func base_mat_sig(bm: BaseMaterial3D) -> String:
		var flags := 0
		if bm is ORMMaterial3D:
			flags |= 1 << 0
			if (bm as ORMMaterial3D).orm_texture != null:
				flags |= 1 << 1
		elif bm is StandardMaterial3D:
			var std := bm as StandardMaterial3D
			if std.metallic_texture != null:
				flags |= 1 << 2
			if std.roughness_texture != null:
				flags |= 1 << 3
			flags |= (int(std.metallic_texture_channel) & 3) << 24
			flags |= (int(std.roughness_texture_channel) & 3) << 26
		if bm.albedo_texture != null: flags |= 1 << 4
		if bm.emission_enabled: flags |= 1 << 5
		if bm.emission_texture != null: flags |= 1 << 6
		if bm.normal_enabled: flags |= 1 << 7
		if bm.rim_enabled: flags |= 1 << 8
		if bm.clearcoat_enabled: flags |= 1 << 9
		if bm.anisotropy_enabled: flags |= 1 << 10
		if bm.ao_enabled: flags |= 1 << 11
		if bm.heightmap_enabled: flags |= 1 << 12
		if bm.subsurf_scatter_enabled: flags |= 1 << 13
		if bm.backlight_enabled: flags |= 1 << 14
		if bm.refraction_enabled: flags |= 1 << 15
		if bm.detail_enabled: flags |= 1 << 16
		if bm.vertex_color_use_as_albedo: flags |= 1 << 17
		if bm.uv1_triplanar: flags |= 1 << 18
		if bm.uv1_world_triplanar: flags |= 1 << 19
		if bm.uv2_triplanar: flags |= 1 << 20
		if bm.uv2_world_triplanar: flags |= 1 << 21
		if bm.grow: flags |= 1 << 22
		if bm.no_depth_test: flags |= 1 << 23
		var flags2 := 0
		if bm.fixed_size: flags2 |= 1 << 0
		if bm.billboard_keep_scale: flags2 |= 1 << 1
		if bm.use_particle_trails: flags2 |= 1 << 2
		if bm.use_point_size: flags2 |= 1 << 3
		return "B%x.%x.%d.%d.%d.%d.%d.%d.%d.%d.%d" % [
			flags, flags2,
			int(bm.shading_mode), int(bm.transparency), int(bm.alpha_antialiasing_mode),
			int(bm.cull_mode), int(bm.depth_draw_mode), int(bm.diffuse_mode),
			int(bm.specular_mode), int(bm.billboard_mode), int(bm.distance_fade_mode),
		]

	## the key one pipeline family is filed under
	static func key_of(mat: Material, sig: String, variant: int, dedup_base: bool = false) -> String:
		var base := "M%d" % mat.get_instance_id()
		var sm := mat as ShaderMaterial
		if sm != null and sm.shader != null:
			base = "S%d" % sm.shader.get_instance_id()
		elif dedup_base and mat is BaseMaterial3D:
			base = base_mat_sig(mat as BaseMaterial3D)
		return "%s|%s|%d" % [base, sig, variant]

	## cached 1-primitive ArrayMesh matching a standard surface format, or null when custom/skinned flags require the original mesh
	static func format_proxy_mesh(fmt: int, prim: int) -> ArrayMesh:
		const CUSTOM_OR_BONES := (
			Mesh.ARRAY_FORMAT_BONES | Mesh.ARRAY_FORMAT_WEIGHTS
			| Mesh.ARRAY_FORMAT_CUSTOM0 | Mesh.ARRAY_FORMAT_CUSTOM1
			| Mesh.ARRAY_FORMAT_CUSTOM2 | Mesh.ARRAY_FORMAT_CUSTOM3
		)
		if (fmt & CUSTOM_OR_BONES) != 0:
			return null
		var fkey := "%x.%d" % [fmt, prim]
		if _fmt_proxies.has(fkey):
			var cached: Variant = _fmt_proxies[fkey]
			return cached as ArrayMesh if cached is ArrayMesh else null
		var nv := 3
		if prim == Mesh.PRIMITIVE_POINTS:
			nv = 1
		elif prim == Mesh.PRIMITIVE_LINES or prim == Mesh.PRIMITIVE_LINE_STRIP:
			nv = 2
		var arr: Array = []
		arr.resize(Mesh.ARRAY_MAX)
		var vts := PackedVector3Array([Vector3(-0.5, -0.5, 0.0), Vector3(0.0, 0.5, 0.0), Vector3(0.5, -0.5, 0.0)])
		vts.resize(nv)
		arr[Mesh.ARRAY_VERTEX] = vts
		if (fmt & Mesh.ARRAY_FORMAT_NORMAL) != 0:
			var nrm := PackedVector3Array()
			nrm.resize(nv)
			nrm.fill(Vector3.BACK)
			arr[Mesh.ARRAY_NORMAL] = nrm
		if (fmt & Mesh.ARRAY_FORMAT_TANGENT) != 0:
			var tng := PackedFloat32Array()
			tng.resize(nv * 4)
			for k in nv:
				tng[k * 4] = 1.0
				tng[k * 4 + 3] = 1.0
			arr[Mesh.ARRAY_TANGENT] = tng
		if (fmt & Mesh.ARRAY_FORMAT_COLOR) != 0:
			var col := PackedColorArray()
			col.resize(nv)
			col.fill(Color.WHITE)
			arr[Mesh.ARRAY_COLOR] = col
		if (fmt & Mesh.ARRAY_FORMAT_TEX_UV) != 0:
			var uv := PackedVector2Array([Vector2(0.0, 1.0), Vector2(0.5, 0.0), Vector2(1.0, 1.0)])
			uv.resize(nv)
			arr[Mesh.ARRAY_TEX_UV] = uv
		if (fmt & Mesh.ARRAY_FORMAT_TEX_UV2) != 0:
			var uv2 := PackedVector2Array([Vector2(0.0, 1.0), Vector2(0.5, 0.0), Vector2(1.0, 1.0)])
			uv2.resize(nv)
			arr[Mesh.ARRAY_TEX_UV2] = uv2
		if (fmt & Mesh.ARRAY_FORMAT_INDEX) != 0:
			var idx := PackedInt32Array([0, 1, 2])
			idx.resize(nv)
			arr[Mesh.ARRAY_INDEX] = idx
		var pm := ArrayMesh.new()
		pm.add_surface_from_arrays(prim as Mesh.PrimitiveType, arr)
		if pm.get_surface_count() == 1 and pm.surface_get_format(0) == fmt:
			_fmt_proxies[fkey] = pm
			return pm
		_fmt_proxies[fkey] = false
		return null

	## the one-triangle mesh a material given alone is drawn on
	static func proxy_mesh() -> ArrayMesh:
		if _proxy == null:
			var arr: Array = []
			arr.resize(Mesh.ARRAY_MAX)
			arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.5, -0.5, 0.0), Vector3(0.0, 0.5, 0.0), Vector3(0.5, -0.5, 0.0)])
			arr[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK])
			arr[Mesh.ARRAY_TANGENT] = PackedFloat32Array([1.0, 0.0, 0.0, 1.0, 1.0, 0.0, 0.0, 1.0, 1.0, 0.0, 0.0, 1.0])
			arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0.0, 1.0), Vector2(0.5, 0.0), Vector2(1.0, 1.0)])
			_proxy = ArrayMesh.new()
			_proxy.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		return _proxy

	var materials := {}               # instance id -> Material
	var entries := {}                 # key -> the first node that needed it
	var jobs: Array = []
	var features := {}                # "omni_cube" | "omni_dp" | "spot" -> true
	var dedup_base_materials := false
	var stats := {"nodes": 0, "freed": 0, "meshes": 0, "multimeshes": 0, "particles": 0, "no_material": 0, "shared": 0}
	var _stack := PackedInt64Array()
	var _temp: Array = []

	func add_root(n: Node) -> void:
		if n != null and is_instance_valid(n):
			_stack.push_back(n.get_instance_id())

	func add_item(v: Variant) -> void:
		if v is Array:
			for e: Variant in (v as Array):
				add_item(e)
		elif v is PackedScene:
			var inst: Node = (v as PackedScene).instantiate()
			if inst != null:
				_temp.append(inst)
				add_root(inst)
		elif v is Node:
			add_root(v as Node)
		elif v is Material:
			_draw(proxy_mesh(), [], v as Material, null, GeometryInstance3D.SHADOW_CASTING_SETTING_ON, 0, {}, "material")
		elif v is MultiMesh:
			var mm := v as MultiMesh
			if mm.mesh != null:
				_draw(mm.mesh, [], null, null, GeometryInstance3D.SHADOW_CASTING_SETTING_ON, V_MULTIMESH, _mm_extra(mm), "multimesh")
		elif v is Mesh:
			_draw(v as Mesh, [], null, null, GeometryInstance3D.SHADOW_CASTING_SETTING_ON, 0, {}, "mesh")

	## walk up to max_nodes more; true once the walk is over
	func step(max_nodes: int) -> bool:
		var n := 0
		while not _stack.is_empty() and n < max_nodes:
			var id := _stack[_stack.size() - 1]
			_stack.resize(_stack.size() - 1)
			n += 1
			var o: Object = instance_from_id(id)
			if o == null or not is_instance_valid(o) or not (o is Node) or (o as Node).is_queued_for_deletion():
				stats["freed"] += 1
				continue
			var node := o as Node
			stats["nodes"] += 1
			_visit(node)
			for c: Node in node.get_children():
				_stack.push_back(c.get_instance_id())
		return _stack.is_empty()

	## the instanced scenes of `items` go once the walk is over (the jobs hold resources, not nodes)
	func finish() -> void:
		for t: Variant in _temp:
			if is_instance_valid(t):
				(t as Node).free()
		_temp.clear()

	func _visit(n: Node) -> void:
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			if mi.mesh == null:
				return
			stats["meshes"] += 1
			var ov: Array = []
			for i: int in range(mi.get_surface_override_material_count()):
				ov.append(mi.get_surface_override_material(i))
			var bones := _bones_of(mi)
			_draw(mi.mesh, ov, mi.material_override, mi.material_overlay, mi.cast_shadow, V_SKINNED if bones > 0 else 0,
				{"skin": mi.skin, "bones": bones}, str(n.name))
		elif n is MultiMeshInstance3D:
			var mmi := n as MultiMeshInstance3D
			var mm := mmi.multimesh
			if mm == null or mm.mesh == null:
				return
			stats["multimeshes"] += 1
			_draw(mm.mesh, [], mmi.material_override, mmi.material_overlay, mmi.cast_shadow, V_MULTIMESH, _mm_extra(mm), str(n.name))
		elif n is GPUParticles3D:
			var gp := n as GPUParticles3D
			stats["particles"] += 1
			var meshes: Array = []
			for i: int in range(gp.draw_passes):
				var pm: Mesh = gp.get_draw_pass_mesh(i)
				if pm != null:
					meshes.append(pm)
			var keys: Array = []
			if gp.process_material != null:
				for m: Material in _chain(gp.process_material):
					materials[m.get_instance_id()] = m
				keys.append(key_of(gp.process_material, "process", V_PROCESS, dedup_base_materials))
			var v := V_PARTICLES | (V_TRAILS if gp.trail_enabled else 0)
			for pm2: Variant in meshes:
				keys.append_array(_mesh_keys(pm2 as Mesh, [], gp.material_override, v))
			_push({"kind": "particles", "proc": gp.process_material, "meshes": meshes, "override": gp.material_override, "overlay": null,
				"trails": gp.trail_enabled, "skin": gp.draw_skin, "align": int(gp.transform_align), "cast": int(gp.cast_shadow), "variant": v}, keys, str(n.name))
		elif n is CPUParticles3D:
			var cp := n as CPUParticles3D
			if cp.mesh == null:
				return
			stats["particles"] += 1
			_draw(cp.mesh, [], cp.material_override, cp.material_overlay, cp.cast_shadow, V_MULTIMESH, {"colors": true, "custom": true, "tf2d": false}, str(n.name))
		elif n is CSGPrimitive3D:
			var cm: Variant = n.get("material")
			var g := n as GeometryInstance3D
			var use: Material = g.material_override if g.material_override != null else (cm as Material)
			if use != null:
				_draw(proxy_mesh(), [], use, g.material_overlay, g.cast_shadow, 0, {}, str(n.name))
		elif n is OmniLight3D:
			var ol := n as OmniLight3D
			if ol.shadow_enabled:
				features["omni_dp" if ol.omni_shadow_mode == OmniLight3D.SHADOW_DUAL_PARABOLOID else "omni_cube"] = true
		elif n is SpotLight3D:
			if (n as SpotLight3D).shadow_enabled:
				features["spot"] = true

	func _mm_extra(mm: MultiMesh) -> Dictionary:
		return {"colors": mm.use_colors, "custom": mm.use_custom_data, "tf2d": mm.transform_format == MultiMesh.TRANSFORM_2D}

	## how many bones the instance is skinned with (0: it is not)
	func _bones_of(mi: MeshInstance3D) -> int:
		if mi.skin != null:
			var n := maxi(1, mi.skin.get_bind_count())
			for b: int in range(mi.skin.get_bind_count()):
				n = maxi(n, mi.skin.get_bind_bone(b) + 1)
			return n
		if mi.skeleton.is_empty():
			return 0
		var sk := mi.get_node_or_null(mi.skeleton) as Skeleton3D
		var am := mi.mesh as ArrayMesh
		if sk == null or am == null or am.get_surface_count() == 0 or (am.surface_get_format(0) & Mesh.ARRAY_FORMAT_BONES) == 0:
			return 0
		return maxi(1, sk.get_bone_count())

	## a material and the passes drawn after it
	func _chain(mat: Material) -> Array:
		var out: Array = []
		var m := mat
		while m != null and out.size() < 8 and not out.has(m):
			out.append(m)
			m = m.next_pass
		return out

	func _mesh_keys(mesh: Mesh, ov: Array, override: Material, variant: int) -> Array:
		var keys: Array = []
		var am := mesh as ArrayMesh
		for i: int in range(mesh.get_surface_count()):
			var mat: Material = override
			if mat == null and i < ov.size():
				mat = ov[i] as Material
			if mat == null:
				mat = mesh.surface_get_material(i)
			if mat == null:
				stats["no_material"] += 1
				continue
			var sig := mesh.get_class()
			if am != null:
				sig = "A%x.%d" % [am.surface_get_format(i), am.surface_get_primitive_type(i)]
			for m: Material in _chain(mat):
				materials[m.get_instance_id()] = m
				keys.append(key_of(m, sig, variant, dedup_base_materials))
		return keys

	func _draw(mesh: Mesh, ov: Array, override: Material, overlay: Material, cast: int, variant: int, extra: Dictionary, label: String) -> void:
		if cast == GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED:
			variant |= V_TWO_SIDED_SHADOW
		var keys := _mesh_keys(mesh, ov, override, variant)
		if overlay != null:
			for m: Material in _chain(overlay):
				materials[m.get_instance_id()] = m
				keys.append(key_of(m, "overlay", variant | V_OVERLAY, dedup_base_materials))
		var job := {"kind": "mesh", "mesh": mesh, "ov": ov, "override": override, "overlay": overlay, "cast": cast, "variant": variant}
		job.merge(extra)
		_push(job, keys, label)

	## a draw is kept only if it brings a key no earlier draw of this walk covers
	func _push(job: Dictionary, keys: Array, label: String) -> void:
		var fresh: Array = []
		for k: Variant in keys:
			if not entries.has(k) and not fresh.has(k):
				fresh.append(k)
		if fresh.is_empty():
			if not keys.is_empty():
				stats["shared"] += 1
			return
		for k2: Variant in fresh:
			entries[k2] = label
		job["keys"] = fresh
		job["label"] = label
		jobs.append(job)


static func is_headless() -> bool:
	return DisplayServer.get_name() == "headless"


static func key_of(mat: Material, sig: String, variant: int) -> String:
	return Collector.key_of(mat, sig, variant)


static func is_warm(key: String) -> bool:
	return _warm.has(key)


static func registry_size() -> int:
	return _warm.size()


static func registry_clear() -> void:
	_warm.clear()


## the draws of a walk the registry does not cover yet
static func pending(jobs: Array) -> Array:
	var out: Array = []
	for j: Variant in jobs:
		if not _all_warm((j as Dictionary)["keys"] as Array):
			out.append(j)
	return out


static func _all_warm(keys: Array) -> bool:
	for k: Variant in keys:
		if not _warm.has(k):
			return false
	return true


## the engine's pipeline counters (they only grow; all 0 headless)
static func pipelines() -> Dictionary:
	var d := {
		"canvas": int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_CANVAS)),
		"mesh": int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_MESH)),
		"surface": int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE)),
		"draw": int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW)),
		"specialization": int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION)),
	}
	d["total"] = int(d["canvas"]) + int(d["mesh"]) + int(d["surface"]) + int(d["draw"]) + int(d["specialization"])
	return d


static func proxy_mesh() -> ArrayMesh:
	return Collector.proxy_mesh()


## the whole walk at once (a test, a report); the caller need not call finish()
static func collect(root: Node, items: Array = []) -> Collector:
	var c := Collector.new()
	c.add_root(root)
	c.add_item(items)
	while not c.step(1 << 20):
		pass
	c.finish()
	return c


## start a warm-up under `host` (any node in the tree): `await w.finished` for the report. root may be null with "items".
static func warm(host: Node, root: Node, opts: Dictionary = {}) -> Node:
	var w: Variant = new()
	w.name = "KWarmup"
	w.setup(root, opts)
	host.add_child(w as Node)
	return w as Node


func setup(root: Node, opts: Dictionary = {}) -> void:
	_o = defaults()
	_o.merge(opts, true)
	_draw_on = bool(_o.get("draw", not is_headless())) and not is_headless()
	_col = Collector.new()
	_col.dedup_base_materials = bool(_o.get("dedup_base_materials", false))
	_col.add_root(root)
	_col.add_item(_o["items"])
	process_mode = Node.PROCESS_MODE_ALWAYS
	_t0 = Time.get_ticks_msec()


func _ready() -> void:
	if _col == null:
		setup(null)
	if _draw_on and not _holds_vsync:
		_holds_vsync = LoadScreen.uncap_vsync_push()
	if bool(_o["cover"]) and _draw_on:
		_make_cover()


func _process(_dt: float) -> void:
	if is_done:
		return
	_frames += 1
	if _frames == 1 and OS.get_cmdline_user_args().has("--no-warmup"):
		# (the switch for every host that calls warm(): nothing walked, nothing drawn, the report still sent)
		_col.finish()
		_finish()
		return
	match _state:
		0:
			if _col.step(int(_o["node_budget"])):
				_col.finish()
				_total = _col.jobs.size()
				_pipes0 = pipelines()
				_state = 1
			_tell("Reading the materials")
		1:
			_retire(false)
			var n := 0
			while _next < _total and n < int(_o["per_frame"]):
				var job: Dictionary = _col.jobs[_next]
				_next += 1
				if not bool(_o["force"]) and _all_warm(job["keys"] as Array):
					_skipped += 1
					_done += 1
					continue
				n += 1
				if _draw_on:
					_spawn(job)
				else:
					_mark(job)
					_done += 1
			_tell("Warming the shaders")
			if _next >= _total and _live.is_empty():
				_state = 2
		2:
			_settle += 1
			var p := int(pipelines()["total"])
			_quiet = _quiet + 1 if p == _last_pipes else 0
			_last_pipes = p
			if not _draw_on or _quiet >= 3 or _settle >= int(_o["settle_max"]):
				_finish()


func _exit_tree() -> void:
	if _holds_vsync:
		_holds_vsync = false
		LoadScreen.uncap_vsync_pop()
	_retire(true)
	_drop_rig()


func _mark(job: Dictionary) -> void:
	for k: Variant in (job["keys"] as Array):
		_warm[k] = true


## the draws that have been up long enough go, their keys filed (all: every one, unfiled, as the pass is torn down)
func _retire(all: bool) -> void:
	var keep: Array = []
	var redo: Array = []
	for e: Variant in _live:
		var a := e as Array
		var node: Variant = a[0]
		if all:
			if is_instance_valid(node):
				(node as Node).queue_free()
		elif not is_instance_valid(node):
			# (its camera went, and the draw with it: it is drawn again)
			redo.append(a[2])
		elif _frames - int(a[1]) >= int(_o["hold_frames"]):
			(node as Node).queue_free()
			_mark(a[2] as Dictionary)
			_done += 1
			_drawn += 1
		else:
			keep.append(a)
	_live = keep
	for j: Variant in redo:
		_spawn(j as Dictionary)


func _ensure_rig() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or not is_instance_valid(cam):
		if _own_cam == null or not is_instance_valid(_own_cam):
			_own_cam = Camera3D.new()
			_own_cam.name = "KWarmupCamera"
			add_child(_own_cam)
		_own_cam.make_current()
		cam = _own_cam
	if _rig != null and is_instance_valid(_rig):
		if cam != _rig_cam:
			_rig.reparent(cam, false)
			_rig_cam = cam
		return
	_rig_cam = cam
	_dist = maxf(cam.near * 4.0, 0.5)
	_size = _dist * 0.004
	_layer = 1
	for b: int in range(20):
		if cam.cull_mask & (1 << b):
			_layer = 1 << b
			break
	_rig = Node3D.new()
	_rig.name = "KWarmupRig"
	cam.add_child(_rig)
	_rig.position = Vector3(0.0, 0.0, -_dist)
	var kinds := _col.features.duplicate()
	for l: Variant in (_o["lights"] as Array):
		kinds[str(l)] = true
	for kind: Variant in kinds:
		var light: Light3D
		if str(kind) == "spot":
			var sl := SpotLight3D.new()
			sl.spot_range = _size * 60.0
			light = sl
		else:
			var ol := OmniLight3D.new()
			ol.omni_range = _size * 60.0
			ol.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID if str(kind) == "omni_dp" else OmniLight3D.SHADOW_CUBE
			light = ol
		light.shadow_enabled = true
		light.light_energy = 0.01
		light.light_cull_mask = _layer
		_rig.add_child(light)
		light.position = Vector3(0.0, 0.0, _size * 20.0)


func _drop_rig() -> void:
	if _rig != null and is_instance_valid(_rig):
		_rig.queue_free()
	_rig = null
	if _own_cam != null and is_instance_valid(_own_cam):
		_own_cam.queue_free()
	_own_cam = null
	if _cover != null and is_instance_valid(_cover):
		_cover.queue_free()
	_cover = null


func _spawn(job: Dictionary) -> void:
	_ensure_rig()
	var top := _make(job)
	if top == null:
		_mark(job)
		_done += 1
		return
	_rig.add_child(top)
	# (a grid a few millimetres across, on the camera's axis)
	var i := _slot % 64
	_slot += 1
	top.position += Vector3(float(i % 8) - 3.5, float(i >> 3) - 3.5, 0.0) * _size * 1.5
	_live.append([top, _frames, job])


## Build a lightweight 1-triangle-per-surface proxy mesh for `mesh` when every active surface matches a standard ArrayMesh format.
static func _build_fast_job_mesh(mesh: Mesh, ov: Array, override: Material) -> ArrayMesh:
	var am := mesh as ArrayMesh
	if am == null:
		return null
	var sc := am.get_surface_count()
	if sc <= 0:
		return null
	var out := ArrayMesh.new()
	var seen_fmt := {}
	for i in range(sc):
		var mat: Material = override
		if mat == null and i < ov.size():
			mat = ov[i] as Material
		if mat == null:
			mat = am.surface_get_material(i)
		if mat == null:
			continue
		var fmt := am.surface_get_format(i)
		var prim := am.surface_get_primitive_type(i)
		if override != null:
			var fk := "%x.%d" % [fmt, prim]
			if seen_fmt.has(fk):
				continue
			seen_fmt[fk] = true
		var fp := Collector.format_proxy_mesh(fmt, prim)
		if fp == null:
			return null
		var s_idx := out.get_surface_count()
		out.add_surface_from_arrays(prim, fp.surface_get_arrays(0))
		if override == null:
			out.surface_set_material(s_idx, mat)
	return out if out.get_surface_count() > 0 else null


## the node that draws a job: the same mesh and materials, a couple of pixels across
func _make(job: Dictionary) -> Node3D:
	var variant := int(job.get("variant", 0))
	var mesh := job.get("mesh") as Mesh
	var fast_proxy := bool(_o.get("fast_proxy", false))
	var used_proxy := false
	var gi: GeometryInstance3D
	var top: Node3D
	if str(job["kind"]) == "particles":
		var gp := GPUParticles3D.new()
		var meshes: Array = job["meshes"]
		gp.amount = 1
		gp.lifetime = 1.0
		gp.local_coords = true
		gp.process_material = job["proc"] as Material
		gp.draw_passes = maxi(1, mini(4, meshes.size()))
		for i: int in range(mini(4, meshes.size())):
			gp.set_draw_pass_mesh(i, meshes[i] as Mesh)
		gp.trail_enabled = bool(job["trails"])
		gp.draw_skin = job["skin"] as Skin
		gp.transform_align = int(job["align"]) as GPUParticles3D.TransformAlign
		gp.emitting = true
		mesh = (meshes[0] as Mesh) if not meshes.is_empty() else null
		gi = gp
		top = gp
	elif mesh == null:
		return null
	elif variant & V_MULTIMESH:
		var draw_mesh := mesh
		if fast_proxy:
			var pm_mm := _build_fast_job_mesh(mesh, [], job.get("override") as Material)
			if pm_mm != null:
				draw_mesh = pm_mm
				used_proxy = true
		var mm := MultiMesh.new()
		var tf2d := bool(job.get("tf2d", false))
		mm.transform_format = MultiMesh.TRANSFORM_2D if tf2d else MultiMesh.TRANSFORM_3D
		mm.use_colors = bool(job.get("colors", false))
		mm.use_custom_data = bool(job.get("custom", false))
		mm.mesh = draw_mesh
		mm.instance_count = 1
		if tf2d:
			mm.set_instance_transform_2d(0, Transform2D.IDENTITY)
		else:
			mm.set_instance_transform(0, Transform3D.IDENTITY)
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		gi = mmi
		top = mmi
	else:
		var ov: Array = job.get("ov", [])
		var draw_mesh2 := mesh
		if fast_proxy and (variant & V_SKINNED) == 0:
			var pm_mi := _build_fast_job_mesh(mesh, ov, job.get("override") as Material)
			if pm_mi != null:
				draw_mesh2 = pm_mi
				used_proxy = true
		var mi := MeshInstance3D.new()
		mi.mesh = draw_mesh2
		if not used_proxy:
			for i: int in range(mini(ov.size(), draw_mesh2.get_surface_count())):
				if ov[i] != null:
					mi.set_surface_override_material(i, ov[i] as Material)
		gi = mi
		top = mi
		if variant & V_SKINNED:
			# (a skeleton with the skin's bones, at rest: the skinned vertex path is what is wanted, not a pose)
			var skin := job.get("skin") as Skin
			var sk := Skeleton3D.new()
			var used := {}
			for b: int in range(int(job.get("bones", 1))):
				var bn := "b%d" % b
				if skin != null and b < skin.get_bind_count() and str(skin.get_bind_name(b)) != "" and not used.has(str(skin.get_bind_name(b))):
					bn = str(skin.get_bind_name(b))
				used[bn] = true
				sk.add_bone(bn)
			sk.add_child(mi)
			mi.skin = skin
			top = sk
	gi.material_override = job.get("override") as Material
	gi.material_overlay = job.get("overlay") as Material
	# (cast on: the colour pass and the shadow pass are both drawn; a two-sided caster is its own cull mode)
	gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if variant & V_TWO_SIDED_SHADOW else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	gi.layers = _layer
	gi.ignore_occlusion_culling = true
	gi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var s := 1.0
	var centre := Vector3.ZERO
	if fast_proxy:
		s = _size if used_proxy else (_size * 0.001)
		gi.custom_aabb = AABB(Vector3(-64.0, -64.0, -64.0), Vector3(128.0, 128.0, 128.0))
	elif mesh != null:
		var bb := mesh.get_aabb()
		var longest := maxf(bb.size.x, maxf(bb.size.y, bb.size.z))
		if longest > 1.0e-5:
			s = _size / longest
		centre = bb.get_center() * s
	else:
		s = _size
	top.scale = Vector3.ONE * s
	top.position = -centre
	if gi is GPUParticles3D:
		var h := 2.0 * _size / maxf(s, 1.0e-6)
		(gi as GPUParticles3D).visibility_aabb = AABB(Vector3(-h, -h, -h), Vector3(h, h, h) * 2.0)
	return top


func _tell(label: String) -> void:
	var f := 1.0 if _total <= 0 else clampf(float(_done) / float(_total), 0.0, 1.0)
	if _state == 0:
		f = 0.0
	progress.emit(_done, _total, label)
	var scr: Variant = _o["screen"]
	if scr != null and is_instance_valid(scr) and int(_o["step"]) >= 0:
		(scr as Object).call("progress", int(_o["step"]), f)
	var cb: Callable = _o["on_progress"]
	if cb.is_valid():
		cb.call(f, label)
	if _cover_bar != null and is_instance_valid(_cover_bar):
		_cover_bar.value = f * 100.0


## a host with no loading screen of its own: a plain cover and a bar, no art
func _make_cover() -> void:
	_cover = CanvasLayer.new()
	_cover.layer = 99
	_cover.name = "KWarmupCover"
	add_child(_cover)
	var bg := ColorRect.new()
	bg.color = Color(0.035, 0.032, 0.045, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_cover.add_child(bg)
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cover.add_child(mid)
	_cover_bar = ProgressBar.new()
	_cover_bar.custom_minimum_size = Vector2(480.0, 14.0)
	_cover_bar.show_percentage = false
	_cover_bar.max_value = 100.0
	mid.add_child(_cover_bar)


func _finish() -> void:
	_state = 3
	_done = _total
	_tell("Shaders warm")
	_retire(true)
	_drop_rig()
	report = {
		"draw": _draw_on, "materials": _col.materials.size(), "entries": _col.entries.size(), "jobs": _total,
		"drawn": _drawn, "skipped": _skipped, "frames": _frames, "ms": Time.get_ticks_msec() - _t0,
		"stats": _col.stats, "features": _col.features.keys(), "registry": _warm.size(),
		"pipelines_before": _pipes0, "pipelines_after": pipelines(),
	}
	print("[warmup] %d materials, %d keys, %d draws (%d already warm), %d frames, %d ms%s; pipelines %d -> %d" % [_col.materials.size(), _col.entries.size(),
		_total, _skipped, _frames, int(report["ms"]), "" if _draw_on else " (headless: nothing drawn)", int(_pipes0.get("total", 0)), int((report["pipelines_after"] as Dictionary)["total"])])
	_col.jobs.clear()
	is_done = true
	finished.emit(report)
	queue_free()
