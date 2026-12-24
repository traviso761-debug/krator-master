class_name KFallDress
extends Node3D
## A hero fall's dressing, from Stylized Waterfall (TinyLanternDev, the owner's purchase, 2026-12-20): the aerated veil,
## falling plumes, the boil at the foot, churning puffs, the foam apron, mist, a rainbow in the mist, spray and splash
## arcs, round the curtain Krator already draws (KWater.curtain on water_fall.gdshader, data from core/water). The pack's
## own core curtain is hidden: the water is Krator's, the pack only dresses it. The pack is licensed (its LICENSE.md:
## ship it in games, never redistribute it) and lives only in the private submodule, at
## res://assets/third-party/licensed/stylized-waterfall/. Reached only through load(); absent, headless, or with the
## "fall_dress" switch off (KFxSwitch), on() gives null and the fall looks as before.
##
##   var d := KFallDress.on(parent, k)                    # k: the fall's KWater; null without the pack
##   var d := KFallDress.on(parent, k, {"preset": "mountain_torrent", "cull": 180.0, "origin": Vector3(...)})
##   KratorWater.build(sec, box, atm, 2.0, {"fall_dress": {"min_drop": 8.0}})   # every fall of 8 m or more
##
## Cost: 0.72 ms GPU a fall at the pack's defaults (the RTX bench, ADDON-EVAL-SHADERS-2026-12-20.md), most of it the
## particles; hidden beyond `cull` metres from the camera (default 160). Only hero falls: the min_drop gate.

const ROOT := "res://assets/third-party/licensed/stylized-waterfall/"
const SCRIPT := ROOT + "scripts/stylized_waterfall.gd"
const PRESETS := {"mountain_torrent": ROOT + "presets/mountain_torrent.tres", "tropical_cascade": ROOT + "presets/tropical_cascade.tres",
	"mystic_lagoon": ROOT + "presets/mystic_lagoon.tres"}

## the pack's own limits (its height and crest_reach ranges): a fall past either is TALL, and is dressed over the lowest
## stretch of its curtain that is within both, so the boil, foam and mist stand where the water lands, and the whole pack is
## scaled up to the fall first, MAX_SCALE at most (its layers are all in its own space: a 1 m boil and 6 m mist cards were
## lost at a 190 m fall's foot), its particles slowed by the root of that. (Hung from the lip, Theodiga's 271 m cascade,
## landing 79 m out, had its foam inside the dam: 2026-12-23)
const MAX_SCALE := 5.0
const MAX_HEIGHT := 60.0
const MAX_REACH := 16.0
const MAX_WIDTH := 40.0

static var _present := -1

var dress: Node3D = null     # the pack's StylizedWaterfall
var cull := 160.0
var slow := 1.0              # the particles' speed (a scaled-up fall's)
var apron_half := 0.0        # hold_apron's (0: the pack's own width)
var _t := 0.0


## the licensed pack is here, the switch is on, and something draws
static func present() -> bool:
	if _present < 0:
		_present = 1 if ResourceLoader.exists(SCRIPT) and OS.get_environment("KRATOR_NO_LICENSED") != "1" \
			and DisplayServer.get_name() != "headless" else 0
	return _present == 1 and KFxSwitch.on("fall_dress")


## the pack's numbers for a fall: its lip (world, x y z), width, height over the pool, crest reach (how far out the foot
## lands), and its frame (basis: +z the way the water goes, +x along the lip). k: a fall's KWater. A tall fall (MAX_HEIGHT,
## MAX_REACH) gives "tall" true, "scale" (1 on the rest: width, height and reach are before it) and the curtain's point at
## the top of its dressed stretch as the lip
static func fit(k: KWater) -> Dictionary:
	var a := k.curtain_at(0.5, 0.0)
	var b := k.curtain_at(0.5, 1.0)
	var P := k.plunge()
	var lip := Vector3(a[0], a[1], a[2])
	var foot := Vector3(b[0], b[1], b[2])
	var fwd := Vector3(k.dir[0], 0.0, k.dir[1])
	if fwd.length_squared() < 1e-8:
		fwd = Vector3(foot.x - lip.x, 0.0, foot.z - lip.z)
	fwd = fwd.normalized() if fwd.length_squared() > 1e-8 else Vector3.FORWARD
	var x := Vector3.UP.cross(fwd).normalized()
	var reach := Vector2(foot.x - lip.x, foot.z - lip.z).dot(Vector2(fwd.x, fwd.z))
	var width := maxf(0.6, k.lip_w)
	var tall := lip.y - float(P[1]) > MAX_HEIGHT or reach > MAX_REACH
	var sc := 1.0
	if tall:
		sc = clampf(maxf((lip.y - float(P[1])) / MAX_HEIGHT, reach / MAX_REACH), 1.0, MAX_SCALE)
		# down the curtain (it only falls, and only goes out) to the first point within both limits of the foot
		var f0 := 0.0
		var f1 := 1.0
		for _i in range(24):
			var fm := (f0 + f1) * 0.5
			var c := k.curtain_at(0.5, fm)
			var out := Vector2(foot.x - c[0], foot.z - c[2]).dot(Vector2(fwd.x, fwd.z))
			if c[1] - float(P[1]) > MAX_HEIGHT * sc or out > MAX_REACH * sc:
				f0 = fm
			else:
				f1 = fm
		var t := k.curtain_at(0.5, f1)
		lip = Vector3(t[0], t[1], t[2])
		reach = Vector2(foot.x - lip.x, foot.z - lip.z).dot(Vector2(fwd.x, fwd.z))
		width = minf((width + k.spread * 2.0) / sc, MAX_WIDTH)
	return {"lip": lip, "pool_y": float(P[1]), "width": width, "height": maxf(1.0, (lip.y - float(P[1])) / sc), "tall": tall, "scale": sc,
		"reach": clampf(reach / sc, 0.4, MAX_REACH), "basis": Basis(x, Vector3.UP, fwd), "plunge_r": float(P[3])}


## the dressing on fall k under parent, or null. opts: preset (PRESETS' key, default "mountain_torrent"), cull (m)
## (default 160, or 1.5 x the drop where that is more),
## origin (Vector3: world metres at the scene's 0,0,0, when the water is built about a local origin), veil (default true;
## false on a tall fall, whose veil would start in mid-air), rainbow (default true)
static func on(parent: Node, k: KWater, opts := {}) -> KFallDress:
	if not present() or parent == null or k == null or k.kind != "fall" or k.lip.is_empty():
		return null
	var f := fit(k)
	var o: Vector3 = opts.get("origin", Vector3.ZERO)
	var d := KFallDress.new()
	d.name = "FallDress_" + k.id.replace(":", "_")
	d.cull = float(opts.get("cull", maxf(160.0, k.drop * 1.5)))
	var w := (load(SCRIPT) as GDScript).new() as Node3D
	var pp: String = PRESETS.get(String(opts.get("preset", "mountain_torrent")), PRESETS["mountain_torrent"])
	w.set("preset", load(pp))
	w.set("width", float(f["width"]))
	w.set("height", clampf(float(f["height"]), 1.0, MAX_HEIGHT))
	w.set("crest_reach", float(f["reach"]))
	w.set("crest_back", clampf(float(f["width"]) * 0.3, 0.2, 3.4))
	w.set("enable_outer_veil", bool(opts.get("veil", not bool(f["tall"]))))
	if bool(f["tall"]):   # (its plumes fall on the pack's own curve, off a tall fall's face)
		w.set("enable_falling_plumes", false)
	w.set("enable_rainbow", bool(opts.get("rainbow", true)))
	# the boil, apron and ripples to the plunge disc Krator draws
	w.set("boil_radius", clampf(float(f["plunge_r"]) / float(f["scale"]) * 0.6, 0.5, 8.0))
	# (the apron's foam to the disc's edge: at 1.6x the disc it ran onto dry ground, shot 2026-12-21)
	w.set("ripple_radius", clampf(float(f["plunge_r"]) / float(f["scale"]) * float(opts.get("apron", 0.9)), 1.2, 24.0))
	d.dress = w
	d.slow = 1.0 / sqrt(float(f["scale"]))
	d.add_child(w)
	var lip: Vector3 = f["lip"]
	d.transform = Transform3D((f["basis"] as Basis).scaled(Vector3.ONE * float(f["scale"])), Vector3(lip.x, float(f["pool_y"]), lip.z) - o)
	d.set_meta("krator", {"id": k.id, "kind": "fall_dress", "fit": f})
	parent.add_child(d)
	d._hide_core()
	return d


## KratorWater.build's opts "fall_dress": a dressing on each fall of at least min_drop m (default 8) under water_root
## (its meta "surfaces"); opts as on(), local_origin (build's own) the origin when origin is not given. Gives the dressings.
static func dress_falls(water_root: Node3D, opts := {}) -> Array:
	var out: Array = []
	if not present() or water_root == null:
		return out
	var o2 := opts.duplicate()
	if not o2.has("origin") and opts.get("local_origin") is Array and (opts["local_origin"] as Array).size() == 3:
		var lo: Array = opts["local_origin"]
		o2["origin"] = Vector3(float(lo[0]), float(lo[1]), float(lo[2]))
	var min_drop := float(opts.get("min_drop", 8.0))
	var surfaces: Dictionary = water_root.get_meta("surfaces", {})
	for id in surfaces:
		var k = surfaces[id]
		if k is KWater and (k as KWater).kind == "fall" and (k as KWater).drop >= min_drop:
			var d := on(water_root, k, o2)
			if d != null:
				out.append(d)
	return out


## the water at the foot (the foam apron, the boil and its billows) drawn no wider than `half` metres each side of the fall's
## middle, the water it lands on: the pack takes their width from the fall's, and Theodiga's boil churned 27 m out over each
## bank's grass. Returns {layer: [its half width before, after]} in metres
const FOOT_LAYERS := ["_SwfRippleApron", "_SwfBoilMound", "_SwfBoilBillows"]

func hold_apron(half: float) -> Dictionary:
	apron_half = half
	return _fit_apron()


func _fit_apron() -> Dictionary:
	var out := {}
	if dress == null or apron_half <= 0.0:
		return out
	for c in dress.get_children(true):
		if c is MeshInstance3D and String(c.name) in FOOT_LAYERS and (c as MeshInstance3D).mesh != null:
			var was := (c as MeshInstance3D).mesh.get_aabb().size.x * 0.5 * transform.basis.x.length()
			var k := clampf(apron_half / maxf(was, 0.01), 0.05, 1.0)
			(c as MeshInstance3D).scale.x = k
			out[String(c.name)] = [was, was * k]
	return out


func _hide_core() -> void:
	# the pack builds its layers in its _ready (and again after a change to its numbers); its core curtain is Krator's
	if dress == null:
		return
	var core := dress.get_node_or_null("_SwfCurtainCore") as Node3D
	if core == null:
		for c in dress.get_children(true):
			if String(c.name) == "_SwfCurtainCore":
				core = c
	if core != null:
		core.visible = false
	if slow < 1.0:
		for c in dress.get_children(true):
			if c is GPUParticles3D:
				(c as GPUParticles3D).speed_scale = slow


func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0 or dress == null:
		return
	_t = 0.5
	_hide_core()
	_fit_apron()
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null:
		return
	var near := cam.global_position.distance_to(global_position) < cull
	if dress.visible != near:
		dress.visible = near
