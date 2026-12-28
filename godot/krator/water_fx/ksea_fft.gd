class_name KSeaFFT
extends RefCounted
## The open sea drawn by Godot FFT Water (Water Wizard, the owner's purchase, 2026-12-20): an FFT ocean to the horizon,
## following the camera, with its own buoyancy, wakes, splashes and underwater view. Krator's side of the pack; the
## pack itself is licensed (its LICENSE.txt: ship it in the game, never redistribute it as a product, never in a public
## repo) and lives only in the private submodule, at res://assets/third-party/licensed/fft-water/ (patched there for the
## floating origin: FFTWater.world_origin). Reached only through load(), so this parses without it. Absent, or with the
## "sea_fft" switch off (KFxSwitch), make() gives null and the host keeps shaders/water.gdshader's sea.
##
##   var sea := KSeaFFT.make(parent, 0.0, {"follow": cam, "beaufort": 4})     # null without the pack
##   KSeaFFT.set_origin(sea, Vector3(ox, oy, oz))     # the stream's origin, at open and at every rebase
##   KSeaFFT.set_wind(sea, atm.wind_now())             # Atmos's wind (its units: 1 ~ a fresh breeze)
##   KSeaFFT.height(sea, x, z)                          # world metres in, world y out (the FFT's readback, a frame old)
##   KratorWater.build(sec, box, atm, 2.0, {"sea_fft": {...}})   # the open surfaces of a water section, by the FFT sea
##
## For open seas only: lakes, rivers, falls and pans stay on Krator's shaders (they are data from core/water). The FFT
## sea has no JS twin; core/water's trochoid sea stays the twin and the fallback, and the parity tests run without it.

const ROOT := "res://assets/third-party/licensed/fft-water/"
const SCRIPT := ROOT + "scripts/fft_water.gd"
const SPECTRUM := ROOT + "scripts/fft_water_spectrum.gd"
const TRANSPARENT := ROOT + "shaders/fft_water_transparent.gdshader"
const OPAQUE_MATERIAL := ROOT + "materials/fft_water_open_ocean.tres"
const FOAM := ROOT + "textures/foam_patterns.png"
## Krator's own surfaces over the pack's (in the submodule, as they include it): the waves damped in shallow water, as
## KWater.damp damps the trochoid sea, from a texture of it (k_damp) over the beds' rect
const SHORE_OPAQUE := ROOT + "krator/fft_water_opaque_shore.gdshader"
const SHORE_TRANSPARENT := ROOT + "krator/fft_water_transparent_shore.gdshader"
## the damping texture's largest side (texels); never finer than the beds' own cells
const DAMP_MAX := 512
const GROUP := &"k_sea_fft"
## the quality presets: [resolution, cascades, vertex spacing (m), detail cells, transparent]. "opaque" measured
## +0.63 ms on the RTX bench against +1.34 for water.gdshader's sea (ADDON-EVAL-SHADERS-2026-12-20.md)
const QUALITY := {
	"opaque": [256, 4, 0.25, 64, false],
	"medium": [256, 3, 0.35, 48, true],
	"high": [256, 4, 0.25, 64, true],
}
## Atmos's wind (|wind_now()|, ~0.87 on a clear day, 2.4x in a storm) to metres a second at 10 m
const WIND_MS := 8.0

static var _present := -1


## the licensed pack is here, the switch is on, and something draws (headless, the FFT cannot run: its waves read flat,
## so a headless run keeps the trochoid sea and its twin's heights)
static func present() -> bool:
	if _present < 0:
		_present = 1 if ResourceLoader.exists(SCRIPT) and OS.get_environment("KRATOR_NO_LICENSED") != "1" \
			and DisplayServer.get_name() != "headless" else 0
	return _present == 1 and KFxSwitch.on("sea_fft")


## an FFT sea at world height `level` under `parent`, or null. opts: quality (QUALITY's key, default "opaque"),
## beaufort (0-12, default 4), wind_deg (the way the wind blows towards, degrees from +z towards +x), follow (a Node3D the
## mesh centres on; default the current camera), origin (Vector3, the stream's origin: the world point at the scene's 0,0,0),
## damp ({"image": Image (FORMAT_RF, 1 deep water, 0 still), "rect": [x0, z0, x1, z1] world metres}: the waves in shallow water)
static func make(parent: Node, level: float, opts := {}) -> Node3D:
	if not present() or parent == null:
		return null
	var q: Array = QUALITY.get(String(opts.get("quality", "opaque")), QUALITY["opaque"])
	var w := (load(SCRIPT) as GDScript).new() as Node3D
	w.name = "SeaFFT"
	w.set("resolution", int(q[0]))
	w.set("cascade_count", int(q[1]))
	w.set("vertex_spacing", float(q[2]))
	w.set("detail_cells", int(q[3]))
	var spec = (load(SPECTRUM) as GDScript).call("from_beaufort", int(round(float(opts.get("beaufort", 4.0)))))
	# a sea state by its significant wave height (a station's own waves: replace_open), as a fractional Beaufort force
	if opts.has("hs"):
		spec.call("apply_beaufort", beaufort_for_hs(float(opts["hs"])))
		# (the pack's swell grows with the force from 0.15 m: at a small hs it would outgrow the sea it is given)
		spec.set("swell_height", minf(float(spec.get("swell_height")), float(opts["hs"]) * 0.6))
	if opts.has("wind_deg"):
		spec.set("wind_direction_degrees", float(opts["wind_deg"]))
	w.set("spectrum", spec)
	var dm: Dictionary = opts.get("damp", {}) if opts.get("damp") is Dictionary else {}
	# damp_from (KWaters with beds): the same, baked when the sea first enters the tree; a build whose world is thrown
	# away unshown (bp_flora takes only the flora) never pays for it
	var lazy: Array = opts.get("damp_from", []) if opts.get("damp_from") is Array else []
	var shore := not lazy.is_empty() or (not dm.is_empty() and dm.get("image") is Image)
	if bool(q[4]):
		var m := ShaderMaterial.new()
		m.shader = load(TRANSPARENT)
		m.set_shader_parameter("foam_texture", load(FOAM))
		w.set("material", m)
	elif shore:
		w.set("material", (load(OPAQUE_MATERIAL) as ShaderMaterial).duplicate())
	if shore:
		var sm := w.get("material") as ShaderMaterial
		sm.shader = load(SHORE_TRANSPARENT if bool(q[4]) else SHORE_OPAQUE)
		for key in ["tint", "clarity", "lit"]:
			if opts.has("k_" + key):
				sm.set_shader_parameter("k_" + key, float(opts["k_" + key]))
		if lazy.is_empty():
			_apply_damp(w, dm)
	# on first entering the tree: one FFT sea per level (opts on_duplicate, a Callable: a second sea at a level one
	# already holds stands down, frees itself and calls it, so its host keeps its own water: two coastal places of a
	# streamed world never run two horizon-wide simulations), then the lazy bake
	var dup = opts.get("on_duplicate", null)
	if lazy.size() > 0 or dup is Callable:
		w.tree_entered.connect(func() -> void:
			if dup is Callable:
				for other in w.get_tree().get_nodes_in_group(GROUP):
					if other != w and other.is_inside_tree() and absf((other as Node3D).global_position.y - w.global_position.y) < 0.5:
						w.remove_from_group(GROUP)
						(dup as Callable).call()
						w.queue_free()
						return
			if lazy.size() > 0:
				var t0 := Time.get_ticks_usec()
				var d2 := bake_damp(lazy)
				w.set_meta("k_damp_ms", (Time.get_ticks_usec() - t0) / 1000.0)
				_apply_damp(w, d2)
				set_origin(w, w.get_meta("k_origin", Vector3.ZERO)), CONNECT_ONE_SHOT)
	if opts.get("follow") is Node3D:
		w.set("follow_target", opts["follow"])
	var o: Vector3 = opts.get("origin", Vector3.ZERO)
	w.set_meta("k_level", level)
	w.add_to_group(GROUP)
	parent.add_child(w)
	set_origin(w, o)
	# the sea state follows Atmos's wind (opts wind false keeps the beaufort given), looked at every 2 s
	var atm = opts.get("atmos", null)
	if atm == null and w.is_inside_tree():
		atm = w.get_tree().root.get_node_or_null("Atmos")
	if bool(opts.get("wind", not opts.has("beaufort"))) and atm != null and atm.has_method("wind_now"):
		var tm := Timer.new()
		tm.wait_time = 2.0
		tm.autostart = true
		tm.timeout.connect(func() -> void:
			if is_instance_valid(w) and is_instance_valid(atm):
				set_wind(w, atm.wind_now()))
		w.add_child(tm)
		set_wind(w, atm.wind_now())
	return w


## the Beaufort force (fractional) whose significant wave height is hs metres (the pack's own table, inverted)
static func beaufort_for_hs(hs: float) -> float:
	var tbl: Array = Array((load(SPECTRUM) as GDScript).get_script_constant_map().get("BEAUFORT_WAVE_HEIGHT", []))
	if tbl.size() < 2:
		return 4.0
	if hs <= float(tbl[0]):
		return 0.0
	for i in range(1, tbl.size()):
		if hs <= float(tbl[i]):
			return float(i - 1) + (hs - float(tbl[i - 1])) / maxf(1e-6, float(tbl[i]) - float(tbl[i - 1]))
	return float(tbl.size() - 1)


## a surface's own sea, from its record's trochoids (core/water: each wave's crest-to-trough H): the significant wave
## height sqrt(sum H^2), and the way the largest wave runs, in degrees from +z towards +x; {} without waves
static func record_sea(raw: Dictionary) -> Dictionary:
	var ws: Array = raw.get("waves", []) if raw.get("waves") is Array else []
	var s := 0.0
	var big := -1.0
	var deg := 0.0
	for w in ws:
		if not (w is Dictionary and w.has("H")):
			continue
		var h := float(w["H"])
		s += h * h
		if h > big and w.get("dir") is Array:
			big = h
			deg = rad_to_deg(atan2(float(w["dir"][0]), float(w["dir"][1])))
	if s <= 0.0:
		return {}
	return {"hs": sqrt(s), "wind_deg": deg}


## a damping texture (bake_damp's) onto a sea whose material is a shore shader
static func _apply_damp(w: Node3D, dm: Dictionary) -> void:
	if dm.is_empty() or not (dm.get("image") is Image):
		return
	var sm := w.get("material") as ShaderMaterial
	if sm == null:
		return
	sm.set_shader_parameter("k_damp", ImageTexture.create_from_image(dm["image"]))
	for key in ["shallow", "deep"]:
		if dm.get(key) is Vector3:
			sm.set_shader_parameter("k_" + key, dm[key])
	w.set_meta("k_damp", dm)


## the stream's origin (world metres at the scene's 0,0,0): the sea keeps its waves on the world across a rebase
static func set_origin(sea: Node3D, origin: Vector3) -> void:
	if sea == null or not is_instance_valid(sea):
		return
	sea.set_meta("k_origin", origin)
	sea.set("world_origin", Vector2(origin.x, origin.z))
	var gp := sea.global_position if sea.is_inside_tree() else sea.position
	gp.y = float(sea.get_meta("k_level", 0.0)) - origin.y
	if sea.is_inside_tree():
		sea.global_position = gp
	else:
		sea.position = gp
	# the damping rect, in the scene's coordinates about this origin (the shader reads it at v_rest_xz)
	if sea.has_meta("k_damp"):
		var r: Array = (sea.get_meta("k_damp") as Dictionary)["rect"]
		var sm := sea.get("material") as ShaderMaterial
		if sm != null:
			sm.set_shader_parameter("k_damp_rect", Vector4(float(r[0]) - origin.x, float(r[1]) - origin.z,
				1.0 / (float(r[2]) - float(r[0])), 1.0 / (float(r[3]) - float(r[1]))))


## every FFT sea in the tree to a new origin (world_stream.rebase calls this as it calls KratorWeather.set_origin)
static func set_origin_all(tree: SceneTree, origin: Array) -> void:
	if tree == null or _present != 1:
		return
	var o := Vector3(float(origin[0]), float(origin[1]), float(origin[2])) if origin.size() >= 3 else Vector3.ZERO
	for n in tree.get_nodes_in_group(GROUP):
		set_origin(n as Node3D, o)


## the sea state from Atmos's wind (a Vector2 in its units, blowing towards x, z): speed and direction
static func set_wind(sea: Node3D, wind: Vector2) -> void:
	if sea == null or not is_instance_valid(sea):
		return
	var spec = sea.get("spectrum")
	if spec == null:
		return
	var ms := wind.length() * WIND_MS
	# (a change re-makes the spectrum: only a real one, 1 m/s or 6 degrees)
	if absf(float(spec.get("wind_speed")) - ms) > 1.0:
		spec.set("wind_speed", ms)
	if wind.length_squared() > 1e-6:
		var deg := rad_to_deg(atan2(wind.x, wind.y))
		if absf(angle_difference(deg_to_rad(float(spec.get("wind_direction_degrees"))), deg_to_rad(deg))) > 0.1:
			spec.set("wind_direction_degrees", deg)


## the sea's height (world y) at world (x, z); its level before the simulation runs. Damped as the shader damps it.
static func height(sea: Node3D, x: float, z: float) -> float:
	var o: Vector3 = sea.get_meta("k_origin", Vector3.ZERO)
	var lv := float(sea.get_meta("k_level", 0.0))
	var h := float(sea.call("get_height", Vector3(x - o.x, 0.0, z - o.z))) + o.y
	return lv + (h - lv) * damp_at(sea, x, z)


## the waves' share at world (x, z): 1 on open sea, less in shallow water (the k_damp texture the shader reads)
static func damp_at(sea: Node3D, x: float, z: float) -> float:
	if not sea.has_meta("k_damp"):
		return 1.0
	var dm: Dictionary = sea.get_meta("k_damp")
	var r: Array = dm["rect"]
	var img: Image = dm["image"]
	var u := (x - float(r[0])) / (float(r[2]) - float(r[0]))
	var v := (z - float(r[1])) / (float(r[3]) - float(r[1]))
	if u < 0.0 or v < 0.0 or u > 1.0 or v > 1.0:
		return 1.0
	# bilinear about the texel centres, as the shader's filter_linear (clamped at the edge)
	var fx := u * img.get_width() - 0.5
	var fz := v * img.get_height() - 0.5
	var i0 := clampi(int(floor(fx)), 0, img.get_width() - 1)
	var j0 := clampi(int(floor(fz)), 0, img.get_height() - 1)
	var i1 := mini(i0 + 1, img.get_width() - 1)
	var j1 := mini(j0 + 1, img.get_height() - 1)
	var ax := clampf(fx - floor(fx), 0.0, 1.0) if fx >= 0.0 else 0.0
	var az := clampf(fz - floor(fz), 0.0, 1.0) if fz >= 0.0 else 0.0
	return lerpf(lerpf(img.get_pixel(i0, j0).r, img.get_pixel(i1, j0).r, ax), lerpf(img.get_pixel(i0, j1).r, img.get_pixel(i1, j1).r, ax), az)


## the FFT sea at a scene point whose flat water level is `flat_y` (the scene's metres): the sea's wave height there,
## when an FFT sea in the tree lies at that level (within 0.5 m); otherwise flat_y. For a host that knows only a level
## (a boat's water_y, the underwater view's water height): it gets the waves where the FFT draws them, and nothing changes
## elsewhere, or without the pack.
static func wave_y(tree: SceneTree, x: float, z: float, flat_y: float) -> float:
	var sea := sea_at(tree, flat_y)
	if sea == null:
		return flat_y
	var o: Vector3 = sea.get_meta("k_origin", Vector3.ZERO)
	return height(sea, x + o.x, z + o.z) - o.y


## an FFT sea is in the tree (a cheap test for a per-frame host)
static func any(tree: SceneTree) -> bool:
	return _present == 1 and tree != null and tree.has_group(GROUP)


## the FFT sea in the tree at the scene height `flat_y` (within 0.5 m), or null
static func sea_at(tree: SceneTree, flat_y: float) -> Node3D:
	if tree == null or _present != 1 or not is_finite(flat_y):
		return null
	for n in tree.get_nodes_in_group(GROUP):
		var s := n as Node3D
		if s != null and s.is_inside_tree() and absf(s.global_position.y - flat_y) < 0.5:
			return s
	return null


## a hull's pose on the waves: `xf` (its global transform, y at the flat level `flat_y`) lifted to the sea at its centre and
## tilted to the plane through four points: bow and stern at +-half_len along its forward (-basis.z, or +z when plus_z),
## port and starboard at +-half_beam; no sea there: xf as given
static func float_pose(tree: SceneTree, xf: Transform3D, flat_y: float, half_len := 2.0, half_beam := 0.8, plus_z := false) -> Transform3D:
	var sea := sea_at(tree, flat_y)
	if sea == null:
		return xf
	var o: Vector3 = sea.get_meta("k_origin", Vector3.ZERO)
	var c := xf.origin
	var fwd := xf.basis.z.normalized() if plus_z else -xf.basis.z.normalized()
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 1e-8 else Vector3.FORWARD
	var right := fwd.cross(Vector3.UP).normalized()
	var hy := func(p: Vector3) -> float:
		return height(sea, p.x + o.x, p.z + o.z) - o.y
	var yb: float = hy.call(c + fwd * half_len)
	var ys: float = hy.call(c - fwd * half_len)
	var yp: float = hy.call(c - right * half_beam)
	var yr: float = hy.call(c + right * half_beam)
	var yc: float = hy.call(c)
	var lift := (yc * 2.0 + yb + ys + yp + yr) / 6.0 - flat_y
	var pitch := atan2(yb - ys, 2.0 * half_len)
	var roll := atan2(yr - yp, 2.0 * half_beam)
	var b := Basis(fwd.cross(Vector3.UP).normalized(), pitch) * Basis(fwd, -roll) * xf.basis
	return Transform3D(b.orthonormalized(), Vector3(c.x, c.y + lift, c.z))


## KratorWater.build's opts "sea_fft": the open surfaces under `water_root` give way to one FFT sea at the first one's
## level; each open KWater's height() then reads the FFT (meta "k_sea_fft"). Returns the sea, or null (nothing changed).
## opts as make(), and shore (default true: the waves damped over the beds, KSeaFFT.bake_damp); local_origin (build's own opt, [x, y, z]) is the origin when origin is not given.
static func replace_open(water_root: Node3D, opts := {}) -> Node3D:
	if not present() or water_root == null:
		return null
	var surfaces: Dictionary = water_root.get_meta("surfaces", {})
	var opened: Array = []
	# only a sea: an open surface with no extent (it runs to the horizon) or one min_span m across or more (default
	# 2000). The FFT sea fills to the horizon at its level, so an inland lake given to it would flood all below it.
	var min_span := float(opts.get("min_span", 2000.0))
	for c in water_root.get_children():
		var k: Dictionary = c.get_meta("krator", {})
		if not (k.has("rect") and k.has("waves")):     # an open surface's grid (KratorWater.build)
			continue
		var w = surfaces.get(String(k["id"]))
		var e = (w.extent if w.extent is Array else w.bounds) if w != null else null
		if e is Array and (e as Array).size() >= 4 and maxf(float(e[2]) - float(e[0]), float(e[3]) - float(e[1])) < min_span:
			continue
		opened.append(c)
	if opened.is_empty():
		return null
	var o2 := opts.duplicate()
	if not o2.has("origin") and opts.get("local_origin") is Array and (opts["local_origin"] as Array).size() == 3:
		var lo: Array = opts["local_origin"]
		o2["origin"] = Vector3(float(lo[0]), float(lo[1]), float(lo[2]))
	# one level: the widest surface's (an unbounded one first); a sheet at another level stays as it is
	var best: Node = opened[0]
	var best_span := -1.0
	for c in opened:
		var w = surfaces.get(String(c.get_meta("krator")["id"]))
		var e = (w.extent if w.extent is Array else w.bounds) if w != null else null
		var span := INF if not (e is Array and (e as Array).size() >= 4) else maxf(float(e[2]) - float(e[0]), float(e[3]) - float(e[1]))
		if span > best_span:
			best_span = span
			best = c
	var level := float(best.get_meta("krator")["level"])
	opened = opened.filter(func(c: Node) -> bool: return absf(float(c.get_meta("krator")["level"]) - level) < 0.5)
	if bool(opts.get("shore", true)):
		var ks: Array = []
		for c in opened:
			var w = surfaces.get(String(c.get_meta("krator")["id"]))
			if w != null and w.bed is Dictionary:
				ks.append(w)
		# (baked when the sea enters the tree: make's damp_from)
		if not ks.is_empty():
			o2["damp_from"] = ks
	# (opaque on coasts too: on batteredisle/cove the see-through "medium" cost +1.1 ms against +0.5-0.8 and still did
	# not show the cove's shallows or kelp, 2026-12-21)
	# the sea state: the surface's own waves (a sheltered cove's are small), unless a beaufort or hs is given; then it
	# keeps them (Atmos's wind does not change a station's authored sea)
	if not (o2.has("beaufort") or o2.has("hs")):
		var bw = surfaces.get(String(best.get_meta("krator")["id"]))
		var rs := record_sea(bw.get_meta("raw", {}) if bw != null and bw.has_meta("raw") else {})
		if not rs.is_empty():
			o2["hs"] = rs["hs"]
			if not o2.has("wind_deg"):
				o2["wind_deg"] = rs["wind_deg"]
			if not o2.has("wind"):
				o2["wind"] = false
	# a level another FFT sea already holds (a streamed world's second coastal place): this one stands down and the
	# surfaces keep Krator's own water
	var kws: Array = []
	for c in opened:
		var kw = surfaces.get(String(c.get_meta("krator")["id"]))
		if kw != null:
			kws.append(kw)
	o2["on_duplicate"] = func() -> void:
		for c in opened:
			if is_instance_valid(c):
				(c as Node3D).visible = true
		for kw in kws:
			if is_instance_valid(kw) and kw.has_meta("k_sea_fft"):
				kw.remove_meta("k_sea_fft")
		water_root.set_meta("k_sea_fft_shared", true)
	var sea := make(water_root, level, o2)
	if sea == null:
		return null
	sea.set_meta("k_hs", o2.get("hs", -1.0))
	for c in opened:
		(c as Node3D).visible = false
		var w = surfaces.get(String(c.get_meta("krator")["id"]))
		if w != null:
			w.set_meta("k_sea_fft", sea)
	return sea


## the waves' share over the open surfaces' beds (KWater.damp, the trochoid sea's own shallow-water damping: the depth
## under damp_depth and the shore's shoaling) in r, and the water's depth (KWater.depth_at, m, for Krator's shallow tint)
## in g, as {"image": Image FORMAT_RGF, "rect": [x0, z0, x1, z1] world metres, "shallow", "deep": the first surface's
## look, as water_import gives water.gdshader them, when it gives them}, or {} with no bed. At each texel the least of the surfaces whose bed holds it (the
## shallowest reading); outside every bed, 1 and 1000 m.
static func bake_damp(kwaters: Array) -> Dictionary:
	var beds: Array = []
	var x0 := INF; var z0 := INF; var x1 := -INF; var z1 := -INF
	var cell := INF
	for w in kwaters:
		if w == null or not (w.bed is Dictionary):
			continue
		var B: Dictionary = w.bed
		var bx1: float = B["x0"] + B["cell"] * B["nx"]
		var bz1: float = B["z0"] + B["cell"] * B["nz"]
		beds.append([w, B["x0"], B["z0"], bx1, bz1])
		x0 = minf(x0, B["x0"]); z0 = minf(z0, B["z0"]); x1 = maxf(x1, bx1); z1 = maxf(z1, bz1)
		cell = minf(cell, float(B["cell"]))
	if beds.is_empty():
		return {}
	var nx := clampi(int(ceil((x1 - x0) / cell)), 2, DAMP_MAX)
	var nz := clampi(int(ceil((z1 - z0) / cell)), 2, DAMP_MAX)
	var img := Image.create(nx, nz, false, Image.FORMAT_RGF)
	var dx := (x1 - x0) / nx
	var dz := (z1 - z0) / nz
	for j in nz:
		var z := z0 + (j + 0.5) * dz
		for i in nx:
			var x := x0 + (i + 0.5) * dx
			var d := 1.0
			var dep := 1000.0
			for b in beds:
				if x >= b[1] and x <= b[3] and z >= b[2] and z <= b[4]:
					# KWater.damp, its depth read once for both channels (the bake's cost is the bed reads)
					var kw: KWater = b[0]
					var dd := kw.depth_at(x, z, 0.0)
					var dk := KWater._ss(0.0, kw.damp_depth, dd)
					if kw.shore != null:
						dk *= kw.shoal_k(dd)
					d = minf(d, dk)
					dep = minf(dep, maxf(0.0, dd))
			img.set_pixel(i, j, Color(d, dep, 0.0))
	var out := {"image": img, "rect": [x0, z0, x1, z1]}
	# the look's own shallow and deep colours (as water_import gives water.gdshader them), when the record has them
	var raw = beds[0][0].get_meta("raw", {}) if beds[0][0].has_meta("raw") else {}
	var L: Dictionary = raw.get("look", {}) if raw is Dictionary and raw.get("look") is Dictionary else {}
	for key in ["shallow", "deep"]:
		if L.has(key):
			out[key] = KratorWater._lin(L[key])
	return out
