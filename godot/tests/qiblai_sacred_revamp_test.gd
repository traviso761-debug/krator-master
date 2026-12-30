extends SceneTree
## Comprehensive Sacred Precinct Verification Suite (`godot/tests/qiblai_sacred_revamp_test.gd`).
## Verifies:
##   1. Zero missing PBR textures, zero untextured opaque StandardMaterial3D, zero trimesh colliders, zero Label3D.
##   2. All 8 Great Monasteries strict square-footage parity (<= 8% variance from mean in BOTH compound & roofed m^2)
##      and prints the full 8-Order Square Footage Table.
##   3. Grand Prismatic Council Chamber geometry: 8 Prismarch throne alcoves + 9th empty elevated Sultan seat,
##      inlaid Broken Wheel floor, rotating hero Great Prayer Wheels (>= 12), total prayer wheels (>= 200).
##   4. Walkable floor grounding (solid raycast + real CharacterBody3D walker landing) across Temple, Kora, Avenues,
##      all 4 Corner Meditation Gardens, and all 8 Monasteries (including White Lily Hospital Wards & Apothecary).
##   5. Day vs Night electrification coupling & zero-night-glow sky invariant (`volumetric_fog_emission_energy == 0.0`).

var passes := 0
var fails := 0
var scene: Node3D = null
var phase := 0
var ticks := 0
var walk_probes: Array = []
var probe_i := 0
var probe_hits := 0
var probe_misses: Array = []


func ok(label: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _is_untex(m: Material) -> bool:
	if not (m is StandardMaterial3D):
		return false
	var sm := m as StandardMaterial3D
	return sm.albedo_texture == null and not sm.emission_enabled and sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED


func _count_untex(n: Node) -> int:
	var bad := 0
	for ch in n.find_children("*", "MeshInstance3D", true, false):
		var mi := ch as MeshInstance3D
		if mi.mesh == null:
			continue
		if mi.material_override != null:
			if _is_untex(mi.material_override):
				bad += 1
		else:
			for si in range(mi.mesh.get_surface_count()):
				if _is_untex(mi.mesh.surface_get_material(si)):
					bad += 1
	return bad


func _count_trimesh(n: Node) -> int:
	var c := 0
	for ch in n.find_children("*", "CollisionShape3D", true, false):
		if (ch as CollisionShape3D).shape is ConcavePolygonShape3D:
			c += 1
	return c


func _initialize() -> void:
	scene = (load("res://qiblai.tscn") as PackedScene).instantiate() as Node3D
	scene.set("enable_crowd", false)
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	ticks += 1
	if phase == 0 and ticks == 4:
		var city_v: Variant = scene.get("city") if scene != null else null
		if not (city_v is RefCounted):
			ok("Qiblai scene script loaded cleanly (city initialized)", false, "city=%s" % str(city_v))
			quit(1)
			return true
		var city: RefCounted = city_v as RefCounted
		var pr: RefCounted = city.get("precinct")
		ok("QbPrecinct built and attached", pr != null)
		if pr == null:
			quit(1)
			return true
		var pm: Dictionary = pr.get("metrics")

		# 1. PBR, Colliders & Zero English Text
		var missing: Array = pm.get("missing_textures", []) as Array
		ok("Zero missing PBR textures in QbMats", missing.is_empty(), str(missing))
		var ir: Node = scene.get("interiors_root")
		ok("Zero untextured opaque StandardMaterial3D in SacredPrecinct", _count_untex(ir) == 0, "untex=%d" % _count_untex(ir))
		ok("Zero ConcavePolygonShape3D trimesh colliders in scene", _count_trimesh(scene) == 0, "trimesh=%d" % _count_trimesh(scene))
		ok("Zero English Label3D nodes in scene", scene.find_children("*", "Label3D", true, false).is_empty())

		# 2. Grand Prismatic Council Chamber & Prayer Wheels
		ok("Grand Prismatic Council Chamber: 8 Prismarch alcoves + 9th Sultan seat",
			int(pm.get("prismarch_seats", 0)) == 8 and bool(pm.get("sultan_seat", false)),
			"seats=%d sultan=%s" % [int(pm.get("prismarch_seats", 0)), str(pm.get("sultan_seat", false))])
		ok("Prayer wheels & rotating hero wheels built (>= 200 total, >= 12 rotating)",
			int(pm.get("prayer_wheels", 0)) >= 200 and int(pm.get("rotating_wheels", 0)) >= 12,
			"total=%d rotating=%d" % [int(pm.get("prayer_wheels", 0)), int(pm.get("rotating_wheels", 0))])
		ok("All 4 Corner Meditation Gardens built", int(pm.get("gardens", 0)) == 4)
		ok("All 8 Great Monasteries built", int(pm.get("monasteries", 0)) == 8)

		# 3. 8-Order Square-Footage Parity Table
		var areas: Array = pm.get("monastery_areas", []) as Array
		var c_mean := float(pm.get("compound_mean_m2", 0.0))
		var r_mean := float(pm.get("roofed_mean_m2", 0.0))
		var c_var := float(pm.get("compound_max_var_pct", 99.0))
		var r_var := float(pm.get("roofed_max_var_pct", 99.0))
		print("\n=== 8-ORDER MONASTERY SQUARE FOOTAGE PARITY TABLE ===")
		print("Spoke | Order      | House                     | Archetype | Compound m2 (var%%)   | Roofed m2 (var%%)")
		print("------+------------+---------------------------+-----------+----------------------+---------------------")
		for a_v: Variant in areas:
			var a: Dictionary = a_v
			print("  %d   | %-10s | %-25s | %-9s | %7.1f (%+6.2f%%)    | %7.1f (%+6.2f%%)" % [
				int(a["spoke"]), str(a["name"]), str(a["house"]), str(a["archetype"]),
				float(a["compound_m2"]), float(a["compound_var_pct"]),
				float(a["roofed_m2"]), float(a["roofed_var_pct"]),
			])
		print("MEAN  |            |                           |           | %7.1f (max %.2f%%) | %7.1f (max %.2f%%)\n" % [
			c_mean, c_var, r_mean, r_var])
		ok("8-Order Compound footprint parity <= 8.0%% of mean", areas.size() == 8 and c_var <= 8.0, "mean=%.1f m2 max_var=%.2f%%" % [c_mean, c_var])
		ok("8-Order Roofed/Interior area parity <= 8.0%% of mean", areas.size() == 8 and r_var <= 8.0, "mean=%.1f m2 max_var=%.2f%%" % [r_mean, r_var])

		# 4. Day vs Night Electrification & Zero-Night-Glow Sky Invariant
		var sky: Node3D = scene.get("sky")
		sky.hour = 14.5
		sky.call("_update")
		scene.call("_sync_precinct_lighting", 0.0)
		var nf_day := float(pr.get("night_factor"))
		var fog_e_day := float(sky.env.volumetric_fog_emission_energy)

		sky.hour = 22.5
		sky.call("_update")
		scene.call("_sync_precinct_lighting", 0.0)
		var nf_night := float(pr.get("night_factor"))
		var fog_e_night := float(sky.env.volumetric_fog_emission_energy)
		var lights_arr: Array = pr.get("lights") as Array
		var lit_night := 0
		for l_v: Variant in lights_arr:
			var L: Light3D = (l_v as Dictionary)["node"]
			if L != null and L.visible and L.light_energy > 0.1:
				lit_night += 1

		ok("Daytime electrification smoothly quiet (night_factor < 0.05)", nf_day < 0.05, "nf_day=%.3f" % nf_day)
		ok("Nighttime electrification fully active (night_factor > 0.95 & >= 60 lights on)",
			nf_night > 0.95 and lit_night >= 60, "nf_night=%.3f lit=%d/%d" % [nf_night, lit_night, lights_arr.size()])
		ok("Sky-coupled zero-night-glow invariant (volumetric_fog_emission_energy == 0.0)",
			fog_e_day == 0.0 and fog_e_night == 0.0, "day=%.3f night=%.3f" % [fog_e_day, fog_e_night])

		# 5. Solid Walkable Colliders Across Every Sacred Zone (Raycast + Real Walker Drop!)
		walk_probes = (pm.get("walk_probes", []) as Array).duplicate()
		var space := root.world_3d.direct_space_state
		var ray_ok := 0
		for wp: Vector3 in walk_probes:
			var q := PhysicsRayQueryParameters3D.create(wp + Vector3(0.0, 2.2, 0.0), wp + Vector3(0.0, -1.5, 0.0))
			var hit := space.intersect_ray(q)
			if not hit.is_empty() and absf(float((hit["position"] as Vector3).y) - wp.y) < 0.65:
				ray_ok += 1
			else:
				probe_misses.append({"pos": wp, "hit": hit.get("position", "NONE")})
		ok("All Sacred Precinct walk probes have solid floor colliders (Temple, Kora, Avenues, 4 Gardens, 8 Monasteries)",
			ray_ok == walk_probes.size(), "%d/%d grounded (misses=%s)" % [ray_ok, walk_probes.size(), str(probe_misses)])

		# Real CharacterBody3D Walker grounding test inside the Grand Prismatic Council Chamber & White Lily Hospital!
		scene.set("walk_mode", true)
		probe_i = 0
		probe_hits = 0
		# Test 4 hero walker spots: Temple Center, Sultan Dais approach, SE Lotus Island, White Lily Ward
		walk_probes = [
			Vector3(0.0, -1892.60, 4.8),          # Rainbow Temple Council Chamber open Broken Wheel floor
			Vector3(0.0, -1891.25, -14.0),        # Standing on Sultan's elevated Honor Dais
			Vector3(178.4, -1897.84, 176.0),      # SE Lotus Water Garden island pavilion
			Vector3(-116.0, -1897.50, -116.0),    # White Lily Hospital physic courtyard
		]
		var p0: Vector3 = walk_probes[0]
		scene.call("_place_walker", p0.x, p0.z, p0.y + 0.55)
		phase = 1
		ticks = 0
	elif phase == 1 and ticks >= 18:
		var wk: CharacterBody3D = scene.get("walker")
		var target_p: Vector3 = walk_probes[probe_i]
		var grounded := wk.is_on_floor() and absf(wk.global_position.y - target_p.y) < 0.55
		if grounded:
			probe_hits += 1
		else:
			print("  WARN walker probe %d at %s landed y=%.2f on_floor=%s" % [probe_i, str(target_p), wk.global_position.y, str(wk.is_on_floor())])
		probe_i += 1
		if probe_i < walk_probes.size():
			var np: Vector3 = walk_probes[probe_i]
			scene.call("_place_walker", np.x, np.z, np.y + 0.55)
			ticks = 0
		else:
			ok("CharacterBody3D walker grounds cleanly in Council Chamber, Lotus Island & White Lily Hospital",
				probe_hits == walk_probes.size(), "%d/%d" % [probe_hits, walk_probes.size()])
			print("\n=== QIBLAI SACRED REVAMP TEST SUMMARY: %d passed, %d failed ===" % [passes, fails])
			quit(0 if fails == 0 else 1)
			return true
	return false
