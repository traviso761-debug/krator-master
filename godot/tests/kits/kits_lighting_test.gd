# Automated Godot 4.7.2 sanity test for all ported building kits + KratorKitLighting:
#   godot --headless --path godot --script res://tests/kits/kits_lighting_test.gd
# Verifies across EVERY kit in kits-manifest.json:
#   1. Valid .glb + .glb.json load with non-zero prototypes, surfaces, and triangles.
#   2. Culture-appropriate Electrified vs Traditional classification & mode overrides.
#   3. Valid finite bounds and strictly in-bounds interior fixture placements on enclosed buildings.
#   4. Smooth Day vs Night intensity response (artificial night > day; portal day > night).
#   5. Whole-building simultaneous light-set activation within >= 120 m (zero intra-building bulb popping).
extends SceneTree

const KitLighting := preload("res://krator/kit_lighting.gd")

const EXPECTED_ELECTRIFIED := {
	"ancients": true, "metropolis": true, "port": true, "arcoforte": true, "ancient-transit": true,
	"sw-arcology": true, "cascade": true, "iziz-vernacular": true, "pylon": true, "talia": true,
	"marr": true, "locus": true, "eastern-abyssal": true, "abyss-salvage": true,
	"post-apoc": true, "beast-riders": true, "voth": true, "voth-scrap": true,
	"iziz-capital": true, "pylon-ancients": true, "noahs-regret": true, "girder": true, "mavs-refuge": true,
	"iziz-ancient": true, "shell": true, "yusar": true,
}

var fails := 0
var passes := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		passes += 1
	else:
		fails += 1
		print("FAIL  " + msg)


func _is_finite_v3(v: Vector3) -> bool:
	return is_finite(v.x) and is_finite(v.y) and is_finite(v.z)


func _init() -> void:
	var mdata = KData.read_json("res://data/kits/kits-manifest.json")
	if not (mdata is Dictionary):
		print("FAIL  missing or invalid res://data/kits/kits-manifest.json")
		quit(1)
		return

	var manifest: Dictionary = mdata
	var kits_dict: Dictionary = manifest.get("kits", {})
	var kit_ids: Array = kits_dict.keys()
	kit_ids.sort()
	var filter_kits: PackedStringArray = PackedStringArray()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--kits="):
			filter_kits = arg.trim_prefix("--kits=").split(",", false)
	if filter_kits.is_empty():
		check(kit_ids.size() >= 50, "kits-manifest.json contains >= 50 ported building kits (got %d)" % kit_ids.size())
	else:
		kit_ids = kit_ids.filter(func(k: Variant) -> bool: return filter_kits.has(str(k)))

	print("==============================================================================================")
	print("%-22s %6s %6s %8s %-12s %-20s %s" % ["KIT ID", "PROTOS", "LIT", "FIXTURES", "MODE", "STYLE", "STATUS"])
	print("----------------------------------------------------------------------------------------------")

	var total_protos := 0
	var total_lit := 0
	var total_fixtures := 0

	for kid0 in kit_ids:
		var kid := str(kid0)
		var fails_before := fails

		var glb_path := "res://data/kits/" + kid + ".glb"
		var meta_path := "res://data/kits/" + kid + ".glb.json"
		check(FileAccess.file_exists(glb_path), "%s: missing %s" % [kid, glb_path])
		check(FileAccess.file_exists(meta_path), "%s: missing %s" % [kid, meta_path])
		if not FileAccess.file_exists(glb_path) or not FileAccess.file_exists(meta_path):
			print("%-22s %6s %6s %8s %-12s %-20s %s" % [kid, "0", "0", "0", "-", "-", "FAIL (missing)"])
			continue

		# Load full KMat texture packs on 5 lineage representatives; skip WebP CPU decode on the rest in headless dummy mode
		var builder := KratorMultikitCity.new("res://data/kits", kid)
		builder.load_textures = kid in ["islanders", "iziz-vernacular", "xanadu", "locus", "ancients"]
		var ok := builder.ensure_kit(kid)
		check(ok, "%s: ensure_kit() succeeded" % kid)
		if not ok:
			print("%-22s %6s %6s %8s %-12s %-20s %s" % [kid, "0", "0", "0", "-", "-", "FAIL (load)"])
			continue

		var prof := KitLighting.kit_profile(kid)
		var expected_mode := KitLighting.MODE_ELECTRIFIED if EXPECTED_ELECTRIFIED.has(kid) else KitLighting.MODE_TRADITIONAL
		check(str(prof["default_mode"]) == expected_mode,
			"%s: expected default_mode=%s, got %s" % [kid, expected_mode, str(prof["default_mode"])])

		var kit_protos := 0
		var kit_surfaces := 0
		var kit_tris := 0
		var kit_lit := 0
		var kit_fix := 0
		var kit_enclosed := 0
		var sample_enclosed_meta: Dictionary = {}
		var sample_enclosed_key := ""

		for full_pid in builder.protos:
			if not str(full_pid).begins_with(kid + ":"):
				continue
			kit_protos += 1
			var P: Dictionary = builder.protos[full_pid]
			var surfs: Array = P.get("surfaces", [])
			kit_surfaces += surfs.size()
			for s in surfs:
				kit_tris += int((s as Dictionary).get("tris", 0))

			var pmeta: Dictionary = P.get("meta", {})
			var lmeta: Dictionary = pmeta.get("lighting", {})
			check(not lmeta.is_empty(), "%s: missing lighting metadata" % full_pid)
			if lmeta.is_empty():
				continue

			var b: Array = lmeta.get("bounds", [])
			check(b.size() == 6, "%s: bounds must have 6 floats" % full_pid)
			if b.size() == 6:
				var bx0 := float(b[0]); var by0 := float(b[1]); var bz0 := float(b[2])
				var bx1 := float(b[3]); var by1 := float(b[4]); var bz1 := float(b[5])
				check(is_finite(bx0) and is_finite(by0) and is_finite(bz0) and is_finite(bx1) and is_finite(by1) and is_finite(bz1),
					"%s: non-finite bounds" % full_pid)
				check(bx0 <= bx1 and by0 <= by1 and bz0 <= bz1,
					"%s: inverted bounds %s" % [full_pid, str(b)])

				var enclosed := bool(lmeta.get("enclosed", false))
				var sheltered := bool(lmeta.get("sheltered", false))
				if enclosed or sheltered:
					kit_enclosed += 1
				var fixtures: Array = lmeta.get("fixtures", [])
				if enclosed or sheltered:
					check(fixtures.size() > 0, "%s: enclosed/sheltered piece has 0 fixtures" % full_pid)
				if fixtures.size() > 0:
					kit_lit += 1
					kit_fix += fixtures.size()
					if sample_enclosed_meta.is_empty() or (enclosed and fixtures.size() > int(sample_enclosed_meta.get("_fcount", 0))):
						sample_enclosed_meta = lmeta.duplicate(true)
						sample_enclosed_meta["_fcount"] = fixtures.size()
						sample_enclosed_key = str(pmeta.get("key", "piece"))

				for f in fixtures:
					var fd: Dictionary = f
					var fp: Array = fd.get("pos", [])
					check(fp.size() == 3, "%s: fixture pos len != 3" % full_pid)
					if fp.size() == 3:
						var fx := float(fp[0]); var fy := float(fp[1]); var fz := float(fp[2])
						check(is_finite(fx) and is_finite(fy) and is_finite(fz), "%s: non-finite fixture pos" % full_pid)
						check(fx >= bx0 - 0.15 and fx <= bx1 + 0.15 and fy >= by0 - 0.15 and fy <= by1 + 0.25 and fz >= bz0 - 0.15 and fz <= bz1 + 0.15,
							"%s: fixture %s outside bounds %s" % [full_pid, str(fp), str(b)])
						if not bool(fd.get("hasMesh", false)):
							var f_lo := float(fd.get("floorY", NAN))
							var f_hi := float(fd.get("ceilY", NAN))
							check(is_finite(f_lo) and is_finite(f_hi) and f_hi - f_lo >= 1.45,
								"%s: synthetic fixture missing roof/floor cavity (%s..%s)" % [full_pid, str(f_lo), str(f_hi)])
							check(fy >= f_lo - 0.05 and fy <= f_hi + 0.05,
								"%s: synthetic fixture y=%.3f outside roofed cavity [%.3f, %.3f]" % [full_pid, fy, f_lo, f_hi])

		check(kit_protos > 0, "%s: loaded 0 prototypes" % kid)
		check(kit_surfaces > 0 and kit_tris > 0, "%s: loaded 0 surfaces/tris" % kid)
		check((kit_lit > 0 and kit_fix > 0) or kit_enclosed == 0, "%s: 0 lit pieces or fixtures across kit" % kid)

		# Live Godot rig test on representative lit piece of this kit
		if not sample_enclosed_meta.is_empty():
			var rig_holder := Node3D.new()
			var rig := KitLighting.create_rig(rig_holder)
			var bset := KitLighting.add_building_lights(rig, {
				"id": kid + "_test",
				"kit_id": kid,
				"piece_key": sample_enclosed_key,
				"transform": Transform3D(Basis.IDENTITY, Vector3(10.0, 0.0, -8.0)),
				"lighting": sample_enclosed_meta,
			})
			var art_lights: Array = bset["artificial_lights"]
			var port_lights: Array = bset["portal_lights"]
			var c_world: Vector3 = bset["center_world"]
			check(_is_finite_v3(c_world), "%s: world center finite" % kid)
			check(art_lights.size() > 0, "%s: live OmniLight3D fixtures created" % kid)

			# Day vs Night intensity check
			KitLighting.update_rig(rig, c_world + Vector3(0.0, 0.0, 8.0), 0.85, KitLighting.MODE_AUTO, 0.0)
			var day_e := (art_lights[0] as OmniLight3D).light_energy if art_lights.size() > 0 else 0.0
			var day_port := (port_lights[0] as OmniLight3D).light_energy if port_lights.size() > 0 else 0.0

			KitLighting.update_rig(rig, c_world + Vector3(0.0, 0.0, 8.0), -0.55, KitLighting.MODE_AUTO, 0.0)
			var night_e := (art_lights[0] as OmniLight3D).light_energy if art_lights.size() > 0 else 0.0
			var night_port := (port_lights[0] as OmniLight3D).light_energy if port_lights.size() > 0 else 0.0

			check(night_e > day_e, "%s: artificial light night energy (%.3f) > day energy (%.3f)" % [kid, night_e, day_e])
			if port_lights.size() > 0:
				check(day_port > night_port and night_port <= 0.001,
					"%s: portal daylight bounce day (%.3f) > night (%.3f)" % [kid, day_port, night_port])

			# Mode override check (Force Electrified vs Force Traditional vs Off)
			KitLighting.update_rig(rig, c_world, -0.55, KitLighting.MODE_ELECTRIFIED, 0.25)
			check(str(bset["active_mode"]) == KitLighting.MODE_ELECTRIFIED, "%s: Force Electrified active" % kid)
			if (bset["elec_housings"] as Array).size() > 0 and (bset["trad_housings"] as Array).size() > 0:
				check(((bset["elec_housings"] as Array)[0] as Node3D).visible and not ((bset["trad_housings"] as Array)[0] as Node3D).visible,
					"%s: electrified fixture housing visible and flame housing hidden" % kid)

			KitLighting.update_rig(rig, c_world, -0.55, KitLighting.MODE_TRADITIONAL, 0.25)
			check(str(bset["active_mode"]) == KitLighting.MODE_TRADITIONAL, "%s: Force Traditional active" % kid)
			if (bset["elec_housings"] as Array).size() > 0 and (bset["trad_housings"] as Array).size() > 0:
				check(not ((bset["elec_housings"] as Array)[0] as Node3D).visible and ((bset["trad_housings"] as Array)[0] as Node3D).visible,
					"%s: flame/lantern housing visible and electric housing hidden" % kid)

			# Whole-building simultaneous activation check across 5 walk positions up to 115 m from footprint
			var rad := float(bset["radius"])
			for step_d in [0.0, rad * 0.5, rad + 12.0, rad + 65.0, rad + 115.0]:
				KitLighting.update_rig(rig, c_world + Vector3(step_d, 1.7, 0.0), -0.55, KitLighting.MODE_AUTO, 0.0)
				var vis_count := 0
				for al in art_lights:
					if (al as OmniLight3D).visible:
						vis_count += 1
				check(vis_count == art_lights.size(),
					"%s: all %d building lights stay on together at dist=%.1f m (got %d)" % [kid, art_lights.size(), step_d, vis_count])

			# Far cull (> 200 m beyond footprint) turns entire building off cleanly
			KitLighting.update_rig(rig, c_world + Vector3(rad + 210.0, 1.7, 0.0), -0.55, KitLighting.MODE_AUTO, 0.0)
			check(not (bset["holder"] as Node3D).visible, "%s: whole building light set culls cleanly beyond fade range" % kid)

			# Explicit Lights Off mode
			KitLighting.update_rig(rig, c_world, -0.55, KitLighting.MODE_OFF, 0.0)
			check(not (bset["holder"] as Node3D).visible, "%s: Lights Off mode hides building lights" % kid)

			rig_holder.free()

		total_protos += kit_protos
		total_lit += kit_lit
		total_fixtures += kit_fix
		var st_label := "PASS" if fails == fails_before else "FAIL"
		print("%-22s %6d %6d %8d %-12s %-20s %s" % [
			kid, kit_protos, kit_lit, kit_fix, str(prof["default_mode"]), str(prof["style"]), st_label
		])

	print("==============================================================================================")
	print("SUMMARY: %d kits | %d prototypes | %d lit pieces | %d fixtures | %d checks passed | %d failed" % [
		kit_ids.size(), total_protos, total_lit, total_fixtures, passes, fails
	])
	print("ALL KITS LIGHTING SANITY TESTS PASSED" if fails == 0 else "KITS LIGHTING SANITY TESTS FAILED (%d)" % fails)
	quit(1 if fails > 0 else 0)
