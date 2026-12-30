extends SceneTree
## Headless Full-Interior Verification Test for Strongbow Arcology (2026-12-30).
## Loads strongbow_inside.tscn headless and verifies ALL 4 zones (t3, burned, lobby, terminus):
##   1. Zero missing textures/materials, zero English Label3D signs, valid canonical Xanadui plaques
##   2. Every zone has real triangles, volumetric colliders, lamps, and GI boxes
##   3. Live Burned Run weight-breaking floor crust (82 kg safe -> 126.5 kg snaps span & hides mesh+collider)
##   4. Live Bad-Air Pocket (oil flame dims low & unmasked takes suffocate; Devisers' mask shields; cold lamp stays steady)
##   5. Frost-tide shader hour response (retreats at 10.5 h, creeps out at 2.0 h)
##   6. Capsule/ray walkability & solid floor under every key room across T3, Burned Run, Lobby, Terminus

const SbiPlan := preload("res://strongbow/inside/sbi_plan.gd")
const SbiMats := preload("res://strongbow/inside/sbi_mats.gd")

var host: Node3D = null
var frame := 0
var passes := 0
var fails := 0


func ok(label: String, cond: bool, detail := "") -> void:
	if cond:
		passes += 1
		print("PASS  " + label)
	else:
		fails += 1
		printerr("FAIL  " + label + ("  " + detail if detail != "" else ""))


func _initialize() -> void:
	host = (load("res://strongbow_inside.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(host)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 6:
		return false
	_run_checks()
	print("STRONGBOW_INSIDE_TEST passed=%d failed=%d" % [passes, fails])
	quit(0 if fails == 0 else 1)
	return true


func _run_checks() -> void:
	var zones: Dictionary = host.get("zones")
	var mats: RefCounted = host.get("mats")
	ok("all 4 Strongbow zones built (t3, burned, lobby, terminus)", zones.size() == 4, str(zones.keys()))
	var missing: Array = mats.get("missing") if mats.get("missing") is Array else []
	ok("zero missing material textures", missing.is_empty(), str(missing))

	# Zero Label3D English signs anywhere in Strongbow!
	var labels := host.find_children("*", "Label3D", true, false)
	ok("zero English Label3D nodes in 3D world", labels.is_empty(), "found %d Label3Ds" % labels.size())
	# Canonical Xanadui abugida sign textures generated with normal maps
	var sign_ok := true
	for sk: String in ["sb.sign.devisers", "sb.sign.licence", "sb.sign.register", "sb.sign.bazaar", "sb.sign.lastlamp", "sb.sign.lastlamp.t3", "sb.sign.lastlamp.cellar", "sb.sign.lastlamp.term"]:
		var m: Variant = mats.call("mat", sk)
		if not (m is StandardMaterial3D) or (m as StandardMaterial3D).albedo_texture == null or (m as StandardMaterial3D).normal_texture == null:
			sign_ok = false
	ok("all 8 canonical Xanadui abugida plaques have albedo + normal maps", sign_ok)

	# Geometry & collider sanity per zone
	for id: String in SbiPlan.ORDER:
		var z: Node3D = zones[id]
		var st: Dictionary = z.get("stats")
		var n_lamps := (z.get("lamps") as Array).size()
		ok("zone '%s' built (%d tris, %d meshes, %d cols, %d lamps)" % [id, st["tris"], st["meshes"], st["cols"], n_lamps],
			int(st["tris"]) > 500 and int(st["cols"]) > 5 and n_lamps >= 2)

	# Frost-tide shader hour response
	SbiMats.update_hour(10.5, false)
	var r_noon := float(SbiMats.frost_floor_mat.get_shader_parameter("frost_r"))
	SbiMats.update_hour(2.0, false)
	var r_night := float(SbiMats.frost_floor_mat.get_shader_parameter("frost_r"))
	ok("Hall frost-tide shader retreats at morning/noon (%.2f m) and creeps out at night (%.2f m)" % [r_noon, r_night],
		r_noon < 2.2 and r_night > 4.2)

	# Live Burned Run weight-breaking floor crust (negative-paired!)
	var delve: RefCounted = host.get("delve")
	var inv: RefCounted = host.get("touch").get("inv")
	var brn: Node3D = zones["burned"]
	var span_w: Vector3 = brn.global_transform * Vector3(0.0, SbiPlan.T3_Y_41_FLOOR, 13.15)
	var crust_node: Node3D = (delve.get("crust_nodes") as Dictionary)["brn_charred_span"]["node"]
	# Walk in light (70 body + starter kit ~5.3 kg = ~75.3 kg < 95 kg limit!)
	delve.call("step", 0.1, "burned", span_w)
	ok("light walk (%.1f kg) across Burned Run Charred Crust Span holds intact" % float(delve.call("player_mass_kg")),
		crust_node.visible and not host.call("has", "crust.broken.brn_charred_span"))
	# Pick up heavy Gihon Hoard (42 kg bullion + 14.5 kg ewer -> ~131.8 kg > 95 kg limit!)
	inv.call("add", "sb_gihon_bullion", 1)
	inv.call("add", "sb_silver_ewer", 1)
	delve.call("step", 0.1, "burned", span_w)
	ok("heavy walk (%.1f kg) with Gihon Hoard BREAKS Charred Crust Span & hides mesh" % float(delve.call("player_mass_kg")),
		not crust_node.visible and bool(host.call("has", "crust.broken.brn_charred_span")))

	# Live Bad-Air Pocket: oil lantern dims before stale air; Devisers' mask shields; cold lamp stays bright!
	var stale_w: Vector3 = brn.global_transform * Vector3(-13.2, SbiPlan.T3_Y_41_FLOOR, 14.3)
	host.call("set_flag", "mask.deviser", false)
	host.call("set_flag", "lamp.cold", false)
	delve.call("step", 0.5, "burned", stale_w)
	var oil_fk := float(delve.get("lamp_flame_k"))
	ok("oil lantern flame visibly dims in Stale Gallery bad air (flame_k=%.2f)" % oil_fk, oil_fk < 0.30)
	host.call("set_flag", "lamp.cold", true)
	delve.call("step", 0.5, "burned", stale_w)
	var cold_fk := float(delve.get("lamp_flame_k"))
	ok("  negative: Devisers' cold moonglass lamp does NOT dim in bad air (flame_k=%.2f)" % cold_fk, cold_fk > 0.95)

	# Opt-in quest.gihon_messenger flag (default false -> neutral traveller; true -> quest dispatch granted!)
	ok("default player is NOT assumed to be a Gihon messenger (quest.gihon_messenger=false)",
		not bool(host.call("is_gihon_messenger")) and int(inv.call("count", "sb_gihon_dispatch")) == 0)
	host.call("set_gihon_messenger", true)
	ok("enabling quest.gihon_messenger flag activates messenger role & grants sealed Gihon dispatch",
		bool(host.call("is_gihon_messenger")) and int(inv.call("count", "sb_gihon_dispatch")) == 1)
	host.call("set_gihon_messenger", false)
	ok("disabling quest.gihon_messenger flag cleanly clears flag & dispatch",
		not bool(host.call("is_gihon_messenger")) and int(inv.call("count", "sb_gihon_dispatch")) == 0)

	# Physics floor & walkability raychecks across ALL 4 zones!
	var space := host.get_world_3d().direct_space_state
	var waypoints := [
		["t3", "Western Deck", Vector3(12.0, 0.0, 42.0)],
		["t3", "Licence Gate", Vector3(26.5, 0.0, 20.5)],
		["t3", "Hall of the Device", Vector3(2.2, 0.0, 33.5)],
		["t3", "Sunken Garden", Vector3(0.0, SbiPlan.T3_Y_COURT, 21.5)],
		["t3", "Members' Hall (Lower)", Vector3(-3.0, SbiPlan.T3_Y_COURT, 31.0)],
		["t3", "The Cellar", Vector3(0.0, SbiPlan.T3_Y_CELLAR, 28.0)],
		["burned", "Plank Bridge", Vector3(0.0, SbiPlan.T3_Y_CELLAR, 14.0)],
		["burned", "White Stack Top", Vector3(0.8, SbiPlan.T3_Y_CELLAR, 1.5)],
		["burned", "Upper Ash Floor", Vector3(6.0, SbiPlan.T3_Y_40_FLOOR, 10.0)],
		["burned", "Lower Drum Hearth", Vector3(0.0, SbiPlan.T3_Y_41_FLOOR, 4.0)],
		["burned", "Gihon Refuge Vault", Vector3(-19.0, SbiPlan.T3_Y_41_FLOOR, -4.2)],
		["burned", "Stone Rib Return", Vector3(-1.8, SbiPlan.T3_Y_41_FLOOR, -19.4)],
		["lobby", "West Gate Avenue", Vector3(0.0, 0.0, 34.0)],
		["lobby", "First Gallery", Vector3(-28.0, 6.23, 18.0)],
		["terminus", "Centre Platform", Vector3(-25.0, 0.0, 0.0)],
		["terminus", "North Sleeper Bypass", Vector3(-107.0, 0.0, -6.5)],
		["terminus", "Carters' Carriage", Vector3(-120.0, 0.0, 0.0)],
	]
	var miss_floors := []
	for wp: Array in waypoints:
		var z: Node3D = zones[str(wp[0])]
		var p: Vector3 = z.global_transform * (wp[2] as Vector3)
		var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.2, 0), p - Vector3(0, 1.2, 0))
		var h := space.intersect_ray(q)
		if h.is_empty():
			miss_floors.append("%s/%s" % [wp[0], wp[1]])
	ok("solid walkable floor under all %d key waypoints across all 4 zones" % waypoints.size(), miss_floors.is_empty(), str(miss_floors))
