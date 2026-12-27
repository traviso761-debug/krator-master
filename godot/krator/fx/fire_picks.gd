class_name KFirePicks
extends RefCounted
## The fire chosen for each situation (README.md, "Fire candidates"): QZVFX's volumetric fires and real explosions
## (addons/QZVFX, CC0) at the quality each was timed at. One call places one:
##   KFirePicks.place(parent, "campfire", at)              a fire, burning from the start
##   KFirePicks.place(parent, "torch", at, {"post": 1.7})  on a wooden post that high (its foot at `at`)
##   KFirePicks.place(parent, "fuel_tank", at)             an explosion: it plays once and frees itself

## kind -> [scene under addons/QZVFX, quality (0 the project's, 1 high .. 4 very low), smoke]
const PICKS := {
	"candle": ["fire/fire_volumetric/burning/candle_volumetric.tscn", 0, false],
	"torch": ["fire/fire_volumetric/burning/torch_volumetric.tscn", 0, true],
	"campfire": ["fire/fire_volumetric/burning/campfire_volumetric.tscn", 3, true],
	"brazier": ["fire/fire_volumetric/burning/brazier_volumetric.tscn", 3, true],
	"bonfire": ["fire/fire_volumetric/burning/bonfire_volumetric.tscn", 0, true],
	"fire_wall": ["fire/fire_volumetric/fire_zone/wall_volumetric.tscn", 3, true],
	"fire_pillar": ["fire/fire_volumetric/fire_zone/pillar_volumetric.tscn", 0, true],
	"flamethrower": ["fire/fire_volumetric/flame_jet/flamethrower_volumetric.tscn", 0, true],
	"vent": ["fire/fire_volumetric/flame_jet/vent_volumetric.tscn", 0, true],
	"fuel_tank": ["explosion/explosions_real/vehicle/fuel_tank_real.tscn", 0, true],
	"napalm": ["explosion/explosions_real/incendiary/napalm_real.tscn", 0, true],
	"molotov": ["explosion/explosions_real/incendiary/molotov_real.tscn", 0, true],
}

const GROUP := "k_fire_pick"

static var _scenes := {}
static var _mx := Mutex.new()


static func _scene_of(kind: String) -> PackedScene:
	_mx.lock()
	var ps := _scenes.get(kind) as PackedScene
	_mx.unlock()
	if ps == null:
		ps = load("res://addons/QZVFX/" + String(PICKS[kind][0])) as PackedScene
		_mx.lock()
		_scenes[kind] = ps
		_mx.unlock()
	return ps


## a pick's scene, its shaders and its maps read ahead, on a town's worker: the first fire placed held the frame 0.15 s
static func warm(kind: String) -> void:
	var ps := _scene_of(kind)
	if ps != null:
		ps.instantiate().free()


## opts: scale (1), yaw (degrees), quality (overrides the pick's), post (a wooden post this high, the fire on its top),
## haze (false: the pack's heat haze stays off), smoke (false: none, as indoors under a roof), light (false: the host
## lights it already)
static func place(parent: Node, kind: String, at: Vector3, opts: Dictionary = {}) -> Node3D:
	var pick: Array = PICKS.get(kind, [])
	if pick.is_empty():
		push_error("KFirePicks: no pick for '%s'" % kind)
		return null
	var ps := _scene_of(kind)
	if ps == null:
		push_error("KFirePicks: %s did not load" % pick[0])
		return null
	var f := ps.instantiate() as Node3D
	f.name = ("Fire_" + kind).validate_node_name()
	f.add_to_group(GROUP)   # a host that merges or batches its static meshes must skip these (the fire keeps its own meshes)
	var post := float(opts.get("post", 0.0))
	f.position = at + Vector3(0.0, post, 0.0)
	f.rotation_degrees.y = float(opts.get("yaw", 0.0))
	f.scale = Vector3.ONE * float(opts.get("scale", 1.0))
	parent.add_child(f)
	# after add_child: the fire finds its flames and particles on _ready, and the quality acts on what it found
	# a fire's quality goes in as the custom level, filled from the pick's preset, so the pack's own heat haze can be
	# off whatever the level: Krator's haze is KHeatHaze.over(fire), one per scene where it is wanted
	if "quality_level" in f:
		var q := clampi(int(opts.get("quality", pick[1])), 0, 4)
		var pr: Dictionary = QZFireVolumetricQuality.PRESETS[q if q > 0 else 1]
		f.set("custom_flame_samples", int(pr["samples"]))
		f.set("custom_flame_detail", bool(pr["detail"]))
		f.set("custom_particles", float(pr["particles"]))
		f.set("custom_smoke", bool(pr["smoke"]) and bool(pick[2]) and bool(opts.get("smoke", true)))
		f.set("custom_heat_haze", bool(opts.get("haze", false)))
		f.set("custom_light", bool(pr["light"]) and bool(opts.get("light", true)))
		f.set("custom_light_shadows", bool(pr["shadows"]))
		f.set("quality_level", 5)
	if post > 0.0:
		parent.add_child(_post(at, post))
	return f


## a peeled pole, its foot sunk 0.2 m
static func _post(at: Vector3, h: float) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = 0.04
	cm.bottom_radius = 0.055
	cm.height = h + 0.2
	cm.radial_segments = 8
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.20, 0.13, 0.08)   # linear: a smoked brown
	m.roughness = 0.9
	cm.material = m
	var mi := MeshInstance3D.new()
	mi.name = "TorchPost"
	mi.mesh = cm
	mi.position = at + Vector3(0.0, (h - 0.2) * 0.5, 0.0)
	return mi
