extends Node3D
## Open-World Drop-In Builder for the 8-Zone Qiblai Concession (`LC-06` Geomancers & Independent Yuni Mission)
## anchored at Qiblai local `(-1010.0, datum_m + 18.2, -55.0)` inside `res://xanadu/xa_qiblai_mount.gd`.
## Builds all 8 walkable zones on Layer 1 (`p_bit = 0`) with volumetric `StaticBody3D` collision,
## animated nodding pumpjack walking-beam, distance-culled interior lights (`<= 145 m`), and live `[E]`
## hooks into Qiblai's trade & `KSimWorldPolities` organizations (`yuni_geomancers`, `yuni_merchants_guild`).

const Plan := preload("res://qiblai_concession/qc_plan.gd")
const QcMats := preload("res://qiblai_concession/qc_mats.gd")
const QcZone := preload("res://qiblai_concession/qc_zone.gd")
const QcWares := preload("res://qiblai_concession/qc_wares.gd")
const QcWords := preload("res://qiblai_concession/qc_words.gd")
const BuildGeo := preload("res://qiblai_concession/qc_build_geomancers.gd")
const BuildYuni := preload("res://qiblai_concession/qc_build_yuni.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Things := preload("res://sanctum/sn_things.gd")

const LIGHT_CULL_M := 145.0

var mats: RefCounted = null
var zones := {}
var bodies_root: Node3D = null
var sim_ref: Node = null
var open_host: Node = null
var is_open_world := true
var flags := {"pumpjack_on": true}
var stats := {"zones": 0, "lamps": 0}
var _all_lamps: Array[Light3D] = []
var _lights_awake := true
var _pump_t := 0.0


static func warm_materials() -> RefCounted:
	var m := Mats.new()
	m.call("common")
	QcMats.add_all(m)
	QcWares.register(m)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (m.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	m.call("load_all", keys)
	return m


func build_all(prewarmed_mats: RefCounted = null, ground_fn: Callable = Callable(), origin_town := Vector3(-1010.0, -762.28, -55.0)) -> Dictionary:
	mats = prewarmed_mats if prewarmed_mats != null else warm_materials()
	var prev_things := Things.data
	Things.data = "res://qiblai_concession/things.json"
	bodies_root = Node3D.new()
	bodies_root.name = "QiblaiConcessionBodies"
	add_child(bodies_root)
	var frames: Dictionary = Plan.zone_frames()
	var builders := {
		"threshold": Callable(BuildGeo, "build_threshold"),
		"pipeline_lane": Callable(BuildGeo, "build_pipeline_lane"),
		"refinery": Callable(BuildGeo, "build_refinery"),
		"chapterhouse": Callable(BuildGeo, "build_chapterhouse"),
		"deep_rig": Callable(BuildGeo, "build_deep_rig"),
		"yuni_cloister": Callable(BuildYuni, "build_yuni_cloister"),
		"yuni_school_bath": Callable(BuildYuni, "build_yuni_school_bath"),
		"bell_tower": Callable(BuildYuni, "build_bell_tower"),
	}
	var lamp_count := 0
	for id: String in Plan.ORDER:
		var z := QcZone.new()
		mats.set("who", id)
		z.call("setup", id, frames[id] as Transform3D, mats, self, 0)
		add_child(z)
		(builders[id] as Callable).call(z)
		z.call("finish", bodies_root)
		for l_v: Variant in (z.get("lamps") as Array):
			if l_v is Light3D:
				var l := l_v as Light3D
				l.shadow_enabled = false
				_all_lamps.append(l)
				lamp_count += 1
		zones[id] = z
	_build_east_gate_ramp(ground_fn, origin_town)
	Things.data = prev_things
	stats = {"zones": zones.size(), "lamps": lamp_count}
	return stats


func _build_east_gate_ramp(ground_fn: Callable, origin_town: Vector3) -> void:
	var y_foot := 0.0
	if ground_fn.is_valid():
		y_foot = float(ground_fn.call(origin_town.x + 92.0, origin_town.z)) - origin_town.y
	var z_ramp := QcZone.new()
	mats.set("who", "threshold")
	z_ramp.call("setup", "threshold", Transform3D.IDENTITY, mats, self, 0)
	add_child(z_ramp)
	(z_ramp.get("kit") as RefCounted).call("stair_flight", "qc.sandstone", Vector3(85.8, 4.0, 0.0), Vector3(94.5, y_foot, 0.0), 9.0, 18)
	z_ramp.call("finish", bodies_root)


func tick_anim(dt: float, cam_global: Vector3) -> void:
	update_lights(cam_global)
	if not _lights_awake:
		return
	if bool(flags.get("pumpjack_on", true)) and zones.has("pipeline_lane"):
		var pz: Node3D = zones["pipeline_lane"]
		if pz.has_meta("pumpjack_pivot"):
			_pump_t += dt
			# 9 strokes/min = 0.15 Hz
			(pz.get_meta("pumpjack_pivot") as Node3D).rotation.z = sin(_pump_t * TAU * 0.15) * 0.24


func update_lights(cam_global: Vector3) -> void:
	if not is_inside_tree() or _all_lamps.is_empty():
		return
	var want := global_position.distance_to(cam_global) <= LIGHT_CULL_M
	if want == _lights_awake:
		return
	_lights_awake = want
	for l: Light3D in _all_lamps:
		if is_instance_valid(l):
			l.visible = want


func contains_underground(world_p: Vector3) -> bool:
	if not is_inside_tree():
		return false
	var lp := global_transform.affine_inverse() * world_p
	return lp.x >= -88.0 and lp.x <= 92.0 and lp.z >= -106.0 and lp.z <= 104.0 and lp.y >= -4.8 and lp.y <= 24.0


func note(key: String) -> String:
	return str(QcWords.note(key))

func sound(_kind: String, _at: Vector3 = Vector3.ZERO, _vol: float = 0.8) -> void:
	pass

func open_chest(_cid: String) -> void:
	pass

func open_geomancer_trade() -> bool:
	if open_host != null and open_host.has_method("open_nearest_town_trade"):
		return bool(open_host.call("open_nearest_town_trade", sim_ref))
	return false

func open_yuni_trade() -> bool:
	if open_host != null and open_host.has_method("open_nearest_town_trade"):
		return bool(open_host.call("open_nearest_town_trade", sim_ref))
	return false

func action_sound_tithe() -> void:
	flags["tithe_sounded"] = true

func action_generator_bus() -> void:
	flags["avenue_bus_on"] = not bool(flags.get("avenue_bus_on", true))

func action_toggle_pumpjack() -> void:
	flags["pumpjack_on"] = not bool(flags.get("pumpjack_on", true))

func action_shift_manifold() -> void:
	flags["naphtha_cut"] = not bool(flags.get("naphtha_cut", false))

func action_inspect_burst_box() -> void:
	flags["burst_box_inspected"] = true

func action_clamp_bop() -> void:
	flags["bop_clamped"] = not bool(flags.get("bop_clamped", false))

func action_crank_dynamo() -> void:
	flags["dynamo_lit"] = true

func action_bath_steam() -> void:
	flags["bath_steam"] = not bool(flags.get("bath_steam", false))

func action_ring_bell() -> void:
	flags["bell_rung"] = true
