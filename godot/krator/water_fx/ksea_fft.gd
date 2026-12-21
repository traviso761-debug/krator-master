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
const FOAM := ROOT + "textures/foam_patterns.png"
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
## mesh centres on; default the current camera), origin (Vector3, the stream's origin: the world point at the scene's 0,0,0)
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
	if opts.has("wind_deg"):
		spec.set("wind_direction_degrees", float(opts["wind_deg"]))
	w.set("spectrum", spec)
	if bool(q[4]):
		var m := ShaderMaterial.new()
		m.shader = load(TRANSPARENT)
		m.set_shader_parameter("foam_texture", load(FOAM))
		w.set("material", m)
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


## the sea's height (world y) at world (x, z); its level before the simulation runs
static func height(sea: Node3D, x: float, z: float) -> float:
	var o: Vector3 = sea.get_meta("k_origin", Vector3.ZERO)
	return float(sea.call("get_height", Vector3(x - o.x, 0.0, z - o.z))) + o.y


## KratorWater.build's opts "sea_fft": the open surfaces under `water_root` give way to one FFT sea at the first one's
## level; each open KWater's height() then reads the FFT (meta "k_sea_fft"). Returns the sea, or null (nothing changed).
## opts as make(); local_origin (build's own opt, [x, y, z]) is the origin when origin is not given.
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
	var level := float((opened[0] as Node).get_meta("krator")["level"])
	var sea := make(water_root, level, o2)
	if sea == null:
		return null
	for c in opened:
		(c as Node3D).visible = false
		var w = surfaces.get(String(c.get_meta("krator")["id"]))
		if w != null:
			w.set_meta("k_sea_fft", sea)
	return sea
