extends Node3D
## Open-World Drop-In Builder for the 8-Zone House of the Rare Devisers HQ & 6.5 m Bore-to-Stair Portal
## sited at `(176.0, 0.0, 340.0)` in `TheodigaTownFrame` (`res://xanadu/xa_theodiga_mount.gd`).

const Plan := preload("res://rare_devisers/rd_plan.gd")
const RdMats := preload("res://rare_devisers/rd_mats.gd")
const RdZone := preload("res://rare_devisers/rd_zone.gd")
const RdBuild := preload("res://rare_devisers/rd_build.gd")
const WordsWares := preload("res://rare_devisers/rd_words_wares.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Things := preload("res://sanctum/sn_things.gd")

const LIGHT_CULL_M := 155.0

var mats: RefCounted = null
var zones := {}
var bodies_root: Node3D = null
var sim_ref: Node = null
var open_host: Node = null
var is_open_world := true
var flags := {}
var stats := {"zones": 0, "lamps": 0}
var _all_lamps: Array[Light3D] = []
var _lights_awake := true


static func warm_materials() -> RefCounted:
	var m := Mats.new()
	m.call("common")
	RdMats.add_all(m)
	WordsWares.register(m)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (m.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	m.call("load_all", keys)
	return m


func build_all(prewarmed_mats: RefCounted = null) -> Dictionary:
	mats = prewarmed_mats if prewarmed_mats != null else warm_materials()
	var prev_things := Things.data
	Things.data = "res://rare_devisers/things.json"
	bodies_root = Node3D.new()
	bodies_root.name = "RareDevisersHQBodies"
	add_child(bodies_root)
	var frames: Dictionary = Plan.zone_frames()
	var builders := {
		"forecourt":        Callable(RdBuild, "build_forecourt"),
		"haulage_vault":    Callable(RdBuild, "build_haulage_vault"),
		"bore_portal":      Callable(RdBuild, "build_bore_portal"),
		"assay_rotunda":    Callable(RdBuild, "build_assay_rotunda"),
		"devising_floor":   Callable(RdBuild, "build_devising_floor"),
		"outfitting_store": Callable(RdBuild, "build_outfitting_store"),
		"hm04_gallery":     Callable(RdBuild, "build_hm04_gallery"),
		"conclave_loggia":  Callable(RdBuild, "build_conclave_loggia"),
	}
	var lamp_count := 0
	for id: String in Plan.ORDER:
		var z := RdZone.new()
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
	Things.data = prev_things
	stats = {"zones": zones.size(), "lamps": lamp_count}
	return stats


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
	return lp.x >= -38.0 and lp.x <= 90.0 and lp.z >= -44.0 and lp.z <= 44.0 and lp.y >= -1.5 and lp.y <= 18.0


func note(key: String) -> String: return str(WordsWares.note(key))
func sound(_kind: String, _at: Vector3 = Vector3.ZERO, _vol: float = 0.8) -> void: pass
func open_chest(_cid: String) -> void: pass
func open_devisers_trade() -> bool:
	if open_host != null and open_host.has_method("open_nearest_town_trade"):
		return bool(open_host.call("open_nearest_town_trade", sim_ref))
	return false
func action_licence_gate() -> void: flags["gate_cycled"] = true
func action_remit_royal_fifth() -> void: flags["fifth_remitted"] = true
func action_stamp_hm04() -> void: flags["hm04_stamped"] = true
