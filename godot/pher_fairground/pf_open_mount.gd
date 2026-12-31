extends Node3D
## Open-World Drop-In Builder for the 8-Zone Phēr Great Fairground, Harbour Quays & Cacao Yards
## (`godot/pher_fairground/pf_open_mount.gd`), anchored on Phēr's Lake Erehwon waterfront & fair spine
## (`(-26.0, -520.0, -50.0)`) inside `res://xanadu_open.tscn --drawn` (`res://xanadu/xa_pher_mount.gd`).
## Builds all 8 walkable zones on Render Layer 1 (`p_bit = 0`) with volumetric `StaticBody3D` collision,
## live day/night 115-globe municipal Oil-Licence electric lighting, distance-culled interior lights,
## subterranean `-1.4 m` Bonded Spirits Vault & Smuggler's Wet Cove underground safety exemption,
## and `[E]` hooks into Phēr's open-world simulation (`XaUpperLakeSim`).

const Plan := preload("res://pher_fairground/pf_plan.gd")
const PfMats := preload("res://pher_fairground/pf_mats.gd")
const PfZone := preload("res://pher_fairground/pf_zone.gd")
const PfWares := preload("res://pher_fairground/pf_wares.gd")
const PfWords := preload("res://pher_fairground/pf_words.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Things := preload("res://sanctum/sn_things.gd")

const BUILDERS := {
	"lake_quays":      "res://pher_fairground/pf_z_lake_quays.gd",
	"customs_horns":   "res://pher_fairground/pf_z_customs_horns.gd",
	"fair_oval":       "res://pher_fairground/pf_z_fair_oval.gd",
	"cacao_yards":     "res://pher_fairground/pf_z_cacao_yards.gd",
	"oil_dynamo":      "res://pher_fairground/pf_z_oil_dynamo.gd",
	"caravan_corral":  "res://pher_fairground/pf_z_caravan_corral.gd",
	"azure_cloister":  "res://pher_fairground/pf_z_azure_cloister.gd",
	"bonded_smuggler": "res://pher_fairground/pf_z_bonded_smuggler.gd",
}

const LIGHT_CULL_M := 155.0
const PRECINCT_RECT := Rect2(-51.5, -46.5, 103.0, 95.3)

var mats: RefCounted = null
var zones := {}
var bodies_root: Node3D = null
var sim_ref: Node = null
var open_host: Node = null
var is_open_world := true
var flags := {"dynamo_on": true, "chute_dropped": false}
var stats := {"zones": 0, "lamps": 0}
var _all_lamps: Array[Light3D] = []
var _lights_awake := true
var _bulb_mat: StandardMaterial3D = null
var _last_dusk := false


static func warm_materials() -> RefCounted:
	var m := Mats.new()
	m.call("common")
	PfMats.add_all(m)
	PfWares.register(m)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (m.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	m.call("load_all", keys)
	return m


func get_electric_bulb_mat() -> StandardMaterial3D:
	if _bulb_mat == null:
		_bulb_mat = StandardMaterial3D.new()
		_bulb_mat.resource_name = "pf_open_electric_bulb"
		_bulb_mat.albedo_color = Color(0.88, 0.90, 0.92)
		_bulb_mat.roughness = 0.22
		_bulb_mat.emission_enabled = true
		_bulb_mat.emission = Color(0.0, 0.0, 0.0)
		_bulb_mat.emission_energy_multiplier = 0.0
	return _bulb_mat


func build_all(prewarmed_mats: RefCounted = null, ground_fn: Callable = Callable(), origin_town := Vector3(-26.0, -520.0, -50.0)) -> Dictionary:
	mats = prewarmed_mats if prewarmed_mats != null else warm_materials()
	get_electric_bulb_mat()
	var prev_things := Things.data
	Things.data = "res://pher_fairground/things.json"
	bodies_root = Node3D.new()
	bodies_root.name = "PherFairgroundBodies"
	add_child(bodies_root)
	var frames: Dictionary = Plan.zone_frames()
	var lamp_count := 0
	for id: String in Plan.ORDER:
		if not BUILDERS.has(id):
			continue
		var z_script: GDScript = load(str(BUILDERS[id]))
		var z: Node3D = PfZone.new()
		mats.set("who", id)
		z.call("setup", id, frames[id] as Transform3D, mats, self, 0)
		add_child(z)
		z_script.call("build", z)
		_trim_standalone_backdrop(z, PRECINCT_RECT)
		z.call("finish", bodies_root)
		for l_v: Variant in (z.get("lamps") as Array):
			if l_v is Light3D:
				var l := l_v as Light3D
				l.shadow_enabled = false
				_all_lamps.append(l)
				lamp_count += 1
		zones[id] = z
	_build_north_caravan_ramp(ground_fn, origin_town)
	preload("res://xanadu/xa_meshy_prop.gd").ensure_textured_materials(self)
	Things.data = prev_things
	_sync_dynamo_lamps(14.0, true)
	stats = {"zones": zones.size(), "lamps": lamp_count}
	return stats


static func _trim_standalone_backdrop(z: Node3D, keep_rect: Rect2) -> void:
	if z.has_meta("exterior_scenery"):
		var sc: Variant = z.get_meta("exterior_scenery")
		if sc is Node:
			if (sc as Node).get_parent() != null:
				(sc as Node).get_parent().remove_child(sc as Node)
			(sc as Node).free()
		z.remove_meta("exterior_scenery")
	var k_obj: Variant = z.get("k")
	if k_obj != null:
		var bufs: Dictionary = k_obj.get("bufs")
		var drop_keys: Array[String] = []
		for mkey: String in bufs.keys():
			if mkey == "pf.lake":
				# Keep only the interior dragon-boat slipway water at z in [39..45], drop outer standalone lake slab at z > 48.8
				var bf_l: Variant = bufs[mkey]
				var vl: PackedVector3Array = bf_l.get("v")
				var il: PackedInt32Array = bf_l.get("i")
				var nl := PackedInt32Array()
				for ti in range(0, il.size(), 3):
					var cz := (vl[il[ti]].z + vl[il[ti + 1]].z + vl[il[ti + 2]].z) / 3.0
					if cz <= 48.5:
						nl.append(il[ti]); nl.append(il[ti + 1]); nl.append(il[ti + 2])
				if nl.is_empty():
					drop_keys.append(mkey)
				else:
					bf_l.set("i", nl)
				continue
			var bf: Variant = bufs[mkey]
			var vv: PackedVector3Array = bf.get("v")
			var ii: PackedInt32Array = bf.get("i")
			var ni := PackedInt32Array()
			for ti in range(0, ii.size(), 3):
				var c := (vv[ii[ti]] + vv[ii[ti + 1]] + vv[ii[ti + 2]]) / 3.0
				if keep_rect.has_point(Vector2(c.x, c.z)):
					ni.append(ii[ti]); ni.append(ii[ti + 1]); ni.append(ii[ti + 2])
			if ni.is_empty():
				drop_keys.append(mkey)
			elif ni.size() != ii.size():
				bf.set("i", ni)
		for dk: String in drop_keys:
			bufs.erase(dk)


func _build_north_caravan_ramp(ground_fn: Callable, origin_town: Vector3) -> void:
	# Connects the North Valley Caravan Gate (`z = -44.0, y = +5.80 m`) smoothly to Phēr's Lower Main Square terrain (`z = -54.0`).
	var y_foot := 3.60
	if ground_fn.is_valid():
		y_foot = float(ground_fn.call(origin_town.x - 12.0, origin_town.z - 54.0)) - origin_town.y
	var z_ramp := PfZone.new()
	mats.set("who", "caravan_corral")
	z_ramp.call("setup", "caravan_corral", Transform3D.IDENTITY, mats, self, 0)
	add_child(z_ramp)
	(z_ramp.get("kit") as RefCounted).call("stair_flight", "pf.trav.d", Vector3(-12.0, 5.80, -44.2), Vector3(-12.0, y_foot, -54.0), 8.4, 14)
	z_ramp.call("finish", bodies_root)


func tick_open(hour: float, cam_global: Vector3) -> void:
	update_lights(cam_global)
	_sync_dynamo_lamps(hour, false)


func _sync_dynamo_lamps(hour: float, force: bool) -> void:
	var is_dusk := (hour >= 17.5 or hour < 6.5)
	if not force and is_dusk == _last_dusk:
		return
	_last_dusk = is_dusk
	var dyn_on := bool(flags.get("dynamo_on", true))
	var lit := dyn_on and is_dusk
	var bm := get_electric_bulb_mat()
	if lit:
		bm.albedo_color = Color(1.00, 0.96, 0.82)
		bm.emission = Color(1.00, 0.82, 0.42)
		bm.emission_energy_multiplier = 5.20
	elif dyn_on:
		bm.albedo_color = Color(0.86, 0.88, 0.90)
		bm.emission = Color(0.0, 0.0, 0.0)
		bm.emission_energy_multiplier = 0.0
	else:
		bm.albedo_color = Color(0.28, 0.30, 0.32)
		bm.emission = Color(0.0, 0.0, 0.0)
		bm.emission_energy_multiplier = 0.0
	if zones.has("fair_oval") and (zones["fair_oval"] as Node3D).has_meta("oval_electric_lights"):
		for l: Variant in ((zones["fair_oval"] as Node3D).get_meta("oval_electric_lights") as Array):
			if l is OmniLight3D:
				(l as OmniLight3D).light_energy = 12.0 if lit else 0.0
	if zones.has("lake_quays") and (zones["lake_quays"] as Node3D).has_meta("quay_electric_lights"):
		for lq: Variant in ((zones["lake_quays"] as Node3D).get_meta("quay_electric_lights") as Array):
			if lq is OmniLight3D:
				(lq as OmniLight3D).light_energy = 9.0 if lit else 0.0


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
	return lp.x >= -52.0 and lp.x <= 52.0 and lp.z >= -47.0 and lp.z <= 50.0 and lp.y >= -3.2 and lp.y <= 16.0


func eye_feet() -> Vector3:
	return global_position


func note(key: String) -> String:
	return str(PfWords.note(key))


func sound(_kind: String, _at: Vector3 = Vector3.ZERO, _vol: float = 0.8) -> void:
	pass


func open_chest(_cid: String) -> void:
	pass


func action_two_horns_trade() -> bool:
	if open_host != null and open_host.has_method("open_nearest_town_trade"):
		return bool(open_host.call("open_nearest_town_trade", sim_ref))
	return false


func action_toggle_dynamo_lamps() -> void:
	flags["dynamo_on"] = not bool(flags.get("dynamo_on", true))
	_sync_dynamo_lamps(19.5 if _last_dusk else 14.0, true)


func action_drop_cask_chute() -> void:
	flags["chute_dropped"] = not bool(flags.get("chute_dropped", false))


func action_crank_wharf_crane() -> void: flags["crane_cranked"] = true
func action_strike_dragon_drum() -> void: flags["dragon_drum"] = true
func action_fishing_tally() -> void: flags["fishing_tally"] = true
func action_customs_stamp() -> void: flags["customs_stamped"] = true
func action_warehouse_plank() -> void: flags["warehouse_plank"] = true
func action_patron_wager() -> void: flags["patron_wager"] = true
func action_ring_fair_bell() -> void: flags["fair_bell"] = true
func action_shrine_incense() -> void: flags["shrine_incense"] = true
func action_ringmaster_podium() -> void: flags["ringmaster"] = true
func action_roast_pit() -> void: flags["roast_pit"] = true
func action_cacao_roaster() -> void: flags["cacao_roaster"] = true
func action_cacao_press() -> void: flags["cacao_press"] = true
func action_cacao_moulds() -> void: flags["cacao_moulds"] = true
func action_qualifying_trial() -> void: flags["qualifying_trial"] = true
func action_livestock_assay() -> void: flags["livestock_assay"] = true
func action_azure_bell() -> void: flags["azure_bell"] = true
func action_azure_meditate() -> void: flags["azure_meditate"] = true
func action_bonded_ledger() -> void: flags["bonded_ledger"] = true
func action_smuggler_stamp() -> void: flags["smuggler_stamp"] = true
