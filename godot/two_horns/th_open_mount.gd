extends Node3D
## Open-World Drop-In Builder for the 8-Zone Brotherhood of the Two Horns HQ (`godot/two_horns/th_open_mount.gd`)
## in Erehwon City District D7 (`(-698.0, -520.0 + 10.5, -2.0)`) + Dressed Rare Devisers D7 Fondaco Court
## across Fondaco Avenue (`(-668.0, -520.0 + 29.0, 96.0)` -> relative `(30.0, 18.5, 98.0)`).

const Plan := preload("res://two_horns/th_plan.gd")
const ThMats := preload("res://two_horns/th_mats.gd")
const ThZone := preload("res://two_horns/th_zone.gd")
const ThBuild := preload("res://two_horns/th_build.gd")
const WordsWares := preload("res://two_horns/th_words_wares.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Things := preload("res://sanctum/sn_things.gd")

const LIGHT_CULL_M := 145.0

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
	ThMats.add_all(m)
	WordsWares.register(m)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (m.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	m.call("load_all", keys)
	return m


func build_all(prewarmed_mats: RefCounted = null, ground_fn: Callable = Callable(), origin_town := Vector3(-698.0, -509.5, -2.0)) -> Dictionary:
	mats = prewarmed_mats if prewarmed_mats != null else warm_materials()
	var prev_things := Things.data
	Things.data = "res://two_horns/things.json"
	bodies_root = Node3D.new()
	bodies_root.name = "TwoHornsHQBodies"
	add_child(bodies_root)
	var frames: Dictionary = Plan.zone_frames()
	var builders := {
		"gate_court":  Callable(ThBuild, "build_gate_court"),
		"corral":      Callable(ThBuild, "build_corral"),
		"tally_hall":  Callable(ThBuild, "build_tally_hall"),
		"undercroft":  Callable(ThBuild, "build_undercroft"),
		"apothecary":  Callable(ThBuild, "build_apothecary"),
		"guides_loft": Callable(ThBuild, "build_guides_loft"),
		"cartography": Callable(ThBuild, "build_cartography"),
		"sanctuary":   Callable(ThBuild, "build_sanctuary"),
	}
	var lamp_count := 0
	for id: String in Plan.ORDER:
		var z := ThZone.new()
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
	_build_street_aprons_and_devisers_fondaco(ground_fn, origin_town)
	Things.data = prev_things
	stats = {"zones": zones.size(), "lamps": lamp_count}
	return stats


func _build_street_aprons_and_devisers_fondaco(ground_fn: Callable, origin_town: Vector3) -> void:
	var z_ap := ThZone.new()
	mats.set("who", "gate_court")
	z_ap.call("setup", "gate_court", Transform3D.IDENTITY, mats, self, 0)
	add_child(z_ap)
	var k: RefCounted = z_ap.get("kit")
	var y_south := 3.6
	var y_west := -1.8
	if ground_fn.is_valid():
		y_south = float(ground_fn.call(origin_town.x - 4.0, origin_town.z + 48.0)) - origin_town.y
		y_west = float(ground_fn.call(origin_town.x - 35.0, origin_town.z - 8.0)) - origin_town.y
	# South threshold stair from Fondaco Ave (`z = +46`) into Split-Horn Gate (`z = +41, y = +3.6`)
	k.call("stair_flight", "th.cream", Vector3(-4.0, y_south, 46.5), Vector3(-4.0, 3.6, 41.0), 7.2, 8)
	# West corral ramp out to Caravan Cross -735 (`x = -35`)
	k.call("stair_flight", "th.basalt", Vector3(-35.0, y_west, -8.0), Vector3(-29.0, 0.0, -8.0), 5.2, 12)
	# Dressed Rare Devisers D7 Fondaco Assay Pavilion & Moonglass Stele across Fondaco Ave at Erehwon `(-668, y, 78)`!
	var rd_x := 30.0; var rd_z := 80.0
	var rd_y := 14.0
	if ground_fn.is_valid():
		rd_y = float(ground_fn.call(origin_town.x + rd_x, origin_town.z + rd_z)) - origin_town.y
	k.call("bx", "th.basalt", Vector3(rd_x, rd_y + 0.18, rd_z), Vector3(6.4, 0.36, 4.8), true)
	k.call("script_stele", "th.basalt", "th.kashi", Vector3(rd_x - 2.0, rd_y + 0.36, rd_z), true)
	k.call("cyl", "th.bronze", Vector3(rd_x + 1.4, rd_y + 1.15, rd_z), 0.55, 1.55, 14, true)
	k.call("cyl", "th.glow.lake", Vector3(rd_x + 1.4, rd_y + 2.15, rd_z), 0.32, 0.48, 12, false)
	z_ap.call("finish", bodies_root)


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
	return lp.x >= -32.0 and lp.x <= 32.0 and lp.z >= -44.0 and lp.z <= 44.0 and lp.y >= -5.0 and lp.y <= 21.0


func note(key: String) -> String: return str(WordsWares.note(key))
func sound(_kind: String, _at: Vector3 = Vector3.ZERO, _vol: float = 0.8) -> void: pass
func open_chest(_cid: String) -> void: pass
func open_two_horns_trade() -> bool:
	if open_host != null and open_host.has_method("open_nearest_town_trade"):
		return bool(open_host.call("open_nearest_town_trade", sim_ref))
	return false
func action_ring_gong() -> void: flags["gong_rung"] = true
func action_choke_gauge() -> void: flags["choke_tested"] = true
func action_split_tally() -> void: flags["tally_split"] = true
func action_match_tally_114() -> void: flags["tally_114_matched"] = true
func action_trip_trap() -> void: flags["trap_tripped"] = true
func action_flue_damper() -> void: flags["kang_warm"] = not bool(flags.get("kang_warm", false))
func action_brew_viper() -> void: flags["viper_brewed"] = true
func action_drop_chute() -> void: flags["chute_dropped"] = true
func action_toggle_twins_model() -> void: flags["route_b_lit"] = not bool(flags.get("route_b_lit", false))
func action_sound_horns() -> void: flags["horns_sounded"] = true
