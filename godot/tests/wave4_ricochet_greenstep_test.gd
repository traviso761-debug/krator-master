extends SceneTree
## Negative-Paired Headless Verification Suite for Wave 4:
## `ricochetpeaks` (5 stations: `ringlake`, `notch`, `vents`, `glasssheet`, `highbowl` —
## 100% terrestrial flora/fauna, `0` hexapods, `0` bioluminescence, inverted bowl treeline,
## 62 deg Boreal-Yuni snow-shingle over-roofs, Skippers bandit abatis, >60 C bare scald rings,
## Fe-Ni-Au veins & 5 hollow Erebus rime-ice fumarole chimneys) and
## `greenstep` (6 stations: `tallwalls`, `gatestep`, `loamstep`, `rilleforge` [roofed basalt
## tube with 90 m circular skylight & `0` cave glow!], `cloudstep` [3 natural basalt bridges],
## `headvent` — 24 chiral/terrace 5-stage flora, 8 fauna, hydrated `vrivolci.glb` sanctuary)
## (`godot/tests/wave4_ricochet_greenstep_test.gd`).

var passed: int = 0
var failed: int = 0
var _frame: int = 0
var _running: bool = false


func _check(cond: bool, label: String, detail: String = "") -> void:
	if cond:
		passed += 1
		print("PASS  " + label + (" (" + detail + ")" if detail != "" else ""))
	else:
		failed += 1
		print("FAIL  " + label + (" (" + detail + ")" if detail != "" else ""))


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame == 2 and not _running:
		_running = true
		_run_suite()
	return false


func _audit_tree_invariants(root: Node) -> Dictionary:
	var untextured_white := 0
	var emissive_mats := 0
	var label3ds := 0
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Label3D:
			label3ds += 1
		if cur is MeshInstance3D or cur is MultiMeshInstance3D:
			var mats: Array[Material] = []
			if cur is MeshInstance3D:
				var mi := cur as MeshInstance3D
				if mi.material_override != null:
					mats.append(mi.material_override)
				elif mi.mesh != null:
					for si: int in range(mi.mesh.get_surface_count()):
						var m := mi.get_surface_override_material(si)
						if m == null:
							m = mi.mesh.surface_get_material(si)
						if m != null:
							mats.append(m)
			elif cur is MultiMeshInstance3D:
				var mmi := cur as MultiMeshInstance3D
				if mmi.material_override != null:
					mats.append(mmi.material_override)
				elif mmi.multimesh != null and mmi.multimesh.mesh != null:
					var mm_mesh := mmi.multimesh.mesh
					for si2: int in range(mm_mesh.get_surface_count()):
						var m2 := mm_mesh.surface_get_material(si2)
						if m2 != null:
							mats.append(m2)
			for mat: Material in mats:
				if mat is StandardMaterial3D:
					var sm := mat as StandardMaterial3D
					if sm.emission_enabled and sm.emission_energy_multiplier > 0.001:
						emissive_mats += 1
					if sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not sm.vertex_color_use_as_albedo and sm.albedo_texture == null:
						if sm.albedo_color.r > 0.92 and sm.albedo_color.g > 0.92 and sm.albedo_color.b > 0.92:
							untextured_white += 1
		for ch: Node in cur.get_children():
			stack.append(ch)
	return {"untextured_white": untextured_white, "emissive": emissive_mats, "label3ds": label3ds}


func _run_suite() -> void:
	var tb_scene := load("res://biome_testbed.tscn") as PackedScene
	var tb := tb_scene.instantiate() as Node3D
	get_root().add_child(tb)
	await process_frame
	await process_frame

	var rp_pass: Node3D = tb.get("rp_region_pass")
	var gs_pass: Node3D = tb.get("gs_region_pass")
	_check(rp_pass != null and gs_pass != null, "Wave 4 passes attached to BiomeTestbed")
	if rp_pass == null or gs_pass == null:
		quit(1)
		return

	# 1. RICOCHET PEAKS (5 stations: `ringlake`, `notch`, `vents`, `glasssheet`, `highbowl`)
	for sid: String in ["ringlake", "notch", "vents", "glasssheet", "highbowl"]:
		var ok_l := bool(tb.call("load_station", "ricochetpeaks", sid))
		await process_frame
		var st: Dictionary = rp_pass.get("last_stats")
		_check(ok_l and int(st.get("ground_upgraded", 0)) >= 2, "ricochetpeaks/%s loads & upgrades Terrain+FarTerrain" % sid)
		var stages: Array = st.get("stage_totals", [])
		_check(int(st.get("total_flora", 0)) >= 120 and stages.size() == 5 and int(stages[0]) > 0 and int(stages[4]) > 0,
			"ricochetpeaks/%s all 5 boreal flora stages populated" % sid, "total=%d" % int(st.get("total_flora", 0)))
		_check(int(st.get("hexapod_count", -1)) == 0 and int(st.get("fauna_total", 0)) >= 4,
			"ricochetpeaks/%s 100%% terrestrial fauna (strictly 0 hexapods)" % sid)
		_check(int(st.get("buildings_placed", 0)) >= 1 and int(st.get("trade_cargo_placed", 0)) == 5 and int(st.get("hazards_added", 0)) >= 1,
			"ricochetpeaks/%s cultural architecture, 5 trade goods & KHazardWorld hazards" % sid)

		var inv := _audit_tree_invariants(rp_pass)
		_check(int(inv["untextured_white"]) == 0 and int(inv["emissive"]) == 0 and int(inv["label3ds"]) == 0,
			"ricochetpeaks/%s 0 untextured white surfaces, 0 biological emissive, 0 English Label3Ds" % sid)

		if sid == "ringlake":
			_check(int(st.get("inverted_hollow_trees", -1)) == 0 and int(st.get("shatter_tors", 0)) == 8 and int(st.get("snow_overroofs", 0)) >= 3,
				"ricochetpeaks/ringlake inverted bowl treeline (0 trees in <+5.8 m frost hollow), 8 shatter-cone tors & 62 deg snow-shingle over-roofs")
		elif sid == "notch":
			_check(int(st.get("abatis_built", 0)) == 5, "ricochetpeaks/notch 5 spruce chevaux-de-frise abatis frames guarding Skipper's Notch")
		elif sid == "vents":
			_check(int(st.get("fumarole_pools", 0)) == 6, "ricochetpeaks/vents 6 boiling hydrothermal sinter pools with bare >60 C scald exclusion")
		elif sid == "glasssheet":
			_check(int(st.get("feni_veins", 0)) == 4 and int(st.get("nickel_on_veins", 0)) >= 40,
				"ricochetpeaks/glasssheet 4 meteoritic Fe-Ni-Au veins colonized by metallophyte nickel_heather")
		elif sid == "highbowl":
			_check(int(st.get("erebus_chimneys", 0)) == 5, "ricochetpeaks/highbowl 5 hollow Erebus fumarolic rime-ice chimneys")

	# 2. GREENSTEP (6 stations: `tallwalls`, `gatestep`, `loamstep`, `rilleforge`, `cloudstep`, `headvent`)
	for sid2: String in ["tallwalls", "gatestep", "loamstep", "rilleforge", "cloudstep", "headvent"]:
		var ok_g := bool(tb.call("load_station", "greenstep", sid2))
		await process_frame
		var st2: Dictionary = gs_pass.get("last_stats")
		_check(ok_g and int(st2.get("ground_upgraded", 0)) >= 2, "greenstep/%s loads & upgrades Terrain+FarTerrain" % sid2)
		var stages2: Array = st2.get("stage_totals", [])
		_check(int(st2.get("total_flora", 0)) >= 250 and stages2.size() == 5 and int(stages2[0]) > 0 and int(stages2[4]) > 0,
			"greenstep/%s all 5 chiral/terrace flora stages populated" % sid2, "total=%d" % int(st2.get("total_flora", 0)))
		_check(int(st2.get("fauna_total", 0)) >= 6 and int(st2.get("buildings_placed", 0)) >= 2 and int(st2.get("trade_cargo_placed", 0)) == 5 and int(st2.get("hazards_added", 0)) >= 1,
			"greenstep/%s fauna, hydrated vrivolci.glb sanctuary buildings, 5 trade goods & KHazardWorld hazards" % sid2)

		var inv2 := _audit_tree_invariants(gs_pass)
		_check(int(inv2["untextured_white"]) == 0 and int(inv2["emissive"]) == 0 and int(inv2["label3ds"]) == 0,
			"greenstep/%s 0 untextured white surfaces, 0 biological emissive (even inside rilleforge!), 0 English Label3Ds" % sid2)

		if sid2 == "tallwalls":
			_check(int(st2.get("waterfalls_built", 0)) == 2 and int(st2.get("vrivolci_kit_protos", 0)) >= 60,
				"greenstep/tallwalls twin 430 m Great Veil curtain waterfalls & hydrated 72-proto vrivolci.glb kit")
		elif sid2 == "gatestep":
			_check(int(st2.get("waterfalls_built", 0)) == 1, "greenstep/gatestep 600 m Gate Falls plunging into Gate Mere")
		elif sid2 == "loamstep":
			_check(int(st2.get("paddy_terraces", 0)) == 5, "greenstep/loamstep 5 bunded Free-Giant wet rice & taro paddy terraces")
		elif sid2 == "rilleforge":
			_check(int(st2.get("skylight_vault", 0)) == 1 and int(st2.get("waterfalls_built", 0)) == 1,
				"greenstep/rilleforge roofed Da-Holwey lava-tube gallery with 90 m circular skylight & 14 m rille forge waterfall")
		elif sid2 == "cloudstep":
			_check(int(st2.get("natural_bridges", 0)) == 3 and int(st2.get("hexapod_count", 0)) >= 4,
				"greenstep/cloudstep 3 natural columnar-basalt roof bridges & 6-limbed mosshorn/cypress_glider hexapods")
		elif sid2 == "headvent":
			_check(int(st2.get("spatter_cones", 0)) == 3, "greenstep/headvent 3 fissure shield spatter cones & steaming fumarole bog")

	print("WAVE 4 SUMMARY: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
