# Headless verification gate for Godot-Native 1K PBR character kits (`scyvoi`, `zeijani`, `shumari`).
# Run with:
#   Godot_v4.7.2-stable_win64_console.exe --headless --path godot -s res://tests/character/godot_native_kits_test.gd
extends SceneTree

const KCharNativeKits := preload("res://krator/character/kchar_native_kits.gd")

var passed := 0
var failed := 0


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("  [PASS] ", label)
	else:
		failed += 1
		print("  [FAIL] ", label)


func _init() -> void:
	var t0 := Time.get_ticks_msec()
	print("=== Godot-Native 1K PBR Character Kits Verification Suite (Scyvoi, Zeijani, Shumari) ===")

	var peoples_by_id := {}
	KCharNativeKits.merge_peoples_map("res://data/characters", peoples_by_id)
	check(peoples_by_id.has("scyvoi") and peoples_by_id.has("zeijani") and peoples_by_id.has("shumari"),
		"godot_native_peoples.json registers scyvoi, zeijani, and shumari")

	var figs := {}
	for b_id in ["mpfb_male", "mpfb_female"]:
		var f := KCharFigure.new()
		f.load_body("res://data/characters", b_id)
		root.add_child(f)
		figs[b_id] = f

	var expected_tiers := {"scyvoi": 12, "zeijani": 17, "shumari": 22}    # zeijani +2 zero-iron hero/PC tiers (385681d6a)
	var total_dressed := 0
	var pbr_push_surfaces := 0
	var pbr_rigid_surfaces := 0
	var emissive_hits := 0
	var four_arm_giants_ok := 0

	for cult in ["scyvoi", "zeijani", "shumari"]:
		var p: Dictionary = peoples_by_id.get(cult, {})
		var m_outfits: Dictionary = p.get("outfits", {}).get("male", {})
		var f_outfits: Dictionary = p.get("outfits", {}).get("female", {})
		check(m_outfits.size() == expected_tiers[cult] and f_outfits.size() == expected_tiers[cult],
			"%s defines %d male & %d female tiers (expected %d)" % [cult, m_outfits.size(), f_outfits.size(), expected_tiers[cult]])

		# Verify stranger share sum == 1.000
		var share_sum := 0.0
		for tw in p.get("tiers", []):
			share_sum += float(tw[1])
		check(absf(share_sum - 1.0) <= 0.002,
			"%s stranger tier weights sum to %.4f (~1.000)" % [cult, share_sum])

		for b_id in ["mpfb_male", "mpfb_female"]:
			var sex: String = b_id.trim_prefix("mpfb_")
			var fig: KCharFigure = figs[b_id]
			var outfits_sex: Dictionary = p["outfits"][sex]
			var tier_idx := 0
			for tier_id in outfits_sex.keys():
				tier_idx += 1
				var outfit: Dictionary = outfits_sex[tier_id]
				var rec := KChar.stranger(tier_idx * 41, fig.kit, p, 0.35)
				rec["tier"] = tier_id
				rec["mods"] = []
				for mid in p.get("mods", []) + outfit.get("mods", []):
					rec["mods"].append(mid)
				for sl in ["head", "torso", "gloves", "legs", "feet", "back", "implant"]:
					rec["armour"][sl] = outfit.get(sl)
				if outfit.has("scale"):
					var sc_v = outfit["scale"]
					rec["scale"] = (float(sc_v[0]) + float(sc_v[1])) * 0.5 if sc_v is Array else float(sc_v)
				if outfit.get("skin") is Array and (outfit["skin"] as Array).size() > 0:
					rec["skin"] = outfit["skin"][0]

				fig.apply(rec)
				var hold_spec: Dictionary = outfit.get("hold", {}) if outfit.get("hold") is Dictionary else {}
				fig.hold(hold_spec)
				fig.play("walk")
				fig._process(0.18)
				total_dressed += 1

				if tier_id == "gedu_shu_guard_4arm":
					var has_slv2 := false
					for k_live in fig._live.keys():
						if String(k_live).contains(".sleeves2") and (fig._live[k_live] as Node3D).visible:
							has_slv2 = true
					if fig.four_arms and fig.size >= 1.85 and has_slv2:
						four_arm_giants_ok += 1

				for k_live in fig._live.keys():
					var mi := fig._live[k_live] as MeshInstance3D
					if mi == null or not mi.visible or mi.mesh == null:
						continue
					var pt: Dictionary = mi.get_meta("part")
					if pt.get("role", "") != "armour":
						continue
					for s in mi.mesh.get_surface_count():
						var mat := mi.get_surface_override_material(s)
						if mat is ShaderMaterial:
							var sm := mat as ShaderMaterial
							var nsc_v = sm.get_shader_parameter("nscale")
							if sm.get_shader_parameter("has_orm") == true and (nsc_v is float and float(nsc_v) > 0.5):
								pbr_push_surfaces += 1
							if sm.get_shader_parameter("has_emissive") == true:
								emissive_hits += 1
						elif mat is BaseMaterial3D:
							var bm := mat as BaseMaterial3D
							if bm.normal_enabled and bm.roughness_texture != null:
								pbr_rigid_surfaces += 1
							if bm.emission_enabled:
								emissive_hits += 1
			# Release unequipped armour caches between culture/sex batches so 536 1K-PBR pieces stay <800 MB RAM
			for k_rel in fig._live.keys():
				var mi_rel := fig._live[k_rel] as MeshInstance3D
				if mi_rel != null and (mi_rel.get_meta("part") as Dictionary).get("role", "") == "armour":
					mi_rel.get_parent().remove_child(mi_rel)
					mi_rel.free()
					fig._live.erase(k_rel)
			for ck in KCharFigure._cache.keys():
				if not String(ck).ends_with("/base.glb") and not String(ck).contains("/mod_"):
					KCharFigure._cache.erase(ck)

	check(total_dressed == 102, "Dressed, armed & walk-stepped all %d/102 M/F outfits across Scyvoi, Zeijani & Shumari" % total_dressed)
	check(pbr_push_surfaces + pbr_rigid_surfaces >= 500 and pbr_push_surfaces >= 500,
		"Verified 1K Normal + Per-Pixel ORM active on %d ShaderMaterial garment/armor surfaces (+ %d BaseMaterial3D)" % [
			pbr_push_surfaces, pbr_rigid_surfaces,
		])
	check(emissive_hits >= 4, "Verified bioluminescent/ember emissive maps active on %d surfaces" % emissive_hits)
	check(four_arm_giants_ok == 2, "Verified Shumari Gedu-su 4-arm Giant Mamluk (M & F, 1.96x scale + .sleeves2.glb): %d/2" % four_arm_giants_ok)

	for b_id in figs.keys():
		(figs[b_id] as Node).free()
	KCharFigure._cache.clear()

	var dt_ms := Time.get_ticks_msec() - t0
	print("----------------------------------------------------------------------------------------")
	print("Godot-Native Kits Summary: %d passed, %d failed (completed in %d ms)" % [passed, failed, dt_ms])
	quit(1 if failed > 0 else 0)
