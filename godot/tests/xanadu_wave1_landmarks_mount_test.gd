extends SceneTree
## Consolidated negative-paired open-world mount test for all 5 Wave-1 Xanadu Landmarks (`277657474`):
##   1. Phēr Great Fairground (`res://pher_fairground/pf_open_mount.gd` in `xa_pher_mount.gd`)
##   2. The Landing Cataract Dockyards & Lighthouse (`res://landing_dockyards/ld_open_mount.gd` in `xa_landing_mount.gd`)
##   3. Gihon Inner Forbidden City, Royal Mint & Heir's Palace (`res://gihon_mint/gm_open_mount.gd` in `xa_gihon_mount.gd`)
##   4. Māiti-Phāuntan Mighty Fountain Bathhouse (`res://maiti_bathhouse/mb_open_mount.gd` in `xs_lake_towns_mount.gd` `hot-bath`)
##   5. Gārdans-Brāit Trio-Megalith Shrine (`res://gardans_brait/gb_open_mount.gd` in `xs_lake_towns_mount.gd` `garden`)
## Run headless on the auto GPU lane:
##   python tools/harness.py lock --desc "gemini main-fold: wave1 landmarks open-world mount test" --lane auto --stall 120 -- <godot> --headless --path godot --script res://tests/xanadu_wave1_landmarks_mount_test.gd -- --drawn --no-flora --no-grass --no-life --no-pher-sim --no-gihon-sim --no-lake-towns-sim

var scene: Node3D = null
var region: RefCounted = null
var passes := 0
var fails := 0
var frame := 0
var phase := 0
var wait := 0


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _has_view(pois: Array, want_label: String) -> bool:
	for pv_v: Variant in pois:
		if str((pv_v as Dictionary).get("label", "")) == want_label:
			return true
	return false


func _ray_hits(world_from: Vector3, world_to: Vector3) -> bool:
	var space := root.world_3d.direct_space_state
	return not space.intersect_ray(PhysicsRayQueryParameters3D.create(world_from, world_to)).is_empty()


func _process(_dt: float) -> bool:
	frame += 1
	if region == null:
		region = scene.get("region")
		if region == null:
			return false
		scene.set("_hold_all_towns", true)
	if frame > 25000:
		print("FAIL timed out in phase %d" % phase)
		quit(1)
		return true

	if phase == 0 and frame == 5:
		_check_pois()
		var pm: RefCounted = scene.get("pher_mount")
		pm.set("drop_r", 1e9)
		pm.call("mount_now")
		phase = 1
		wait = 0
	elif phase == 1:
		wait += 1
		if wait == 3:
			_check_pher()
			var lm: RefCounted = scene.get("landing_mount")
			lm.set("drop_r", 1e9)
			lm.call("mount_now")
			phase = 2
			wait = 0
	elif phase == 2:
		wait += 1
		if wait == 3:
			_check_landing()
			var gm: RefCounted = scene.get("gihon_mount")
			gm.set("drop_r", 1e9)
			gm.call("mount_now")
			phase = 3
			wait = 0
	elif phase == 3:
		wait += 1
		if wait == 3:
			_check_gihon()
			var lt: RefCounted = scene.get("lake_towns")
			var hb: Dictionary = lt.call("town_of", "hot-bath")
			hb["drop_r"] = 1e9
			lt.call("mount_now", "hot-bath")
			var gd: Dictionary = lt.call("town_of", "garden")
			gd["drop_r"] = 1e9
			lt.call("mount_now", "garden")
			phase = 4
			wait = 0
	elif phase == 4:
		wait += 1
		if wait == 3:
			_check_lake_landmarks()
			print("xanadu_wave1_landmarks_mount_test: %d passed, %d failed" % [passes, fails])
			quit(1 if fails > 0 else 0)
			return true
	return false


func _check_pois() -> void:
	var pois: Array = scene.call("site_pois")
	for lbl: String in [
		"Phēr · Great Fairground & Cacao Yards",
		"The Landing · Cataract Dockyards & Lighthouse",
		"Gihon · Forbidden City, Royal Mint & Heir's Palace",
		"Māiti-Phāuntan · Mighty Fountain Bathhouse & Retreat",
		"Gārdans-Brāit · Terrace of the Three Watchers",
	]:
		ok("POI view listed: " + lbl, _has_view(pois, lbl))


func _check_pher() -> void:
	var pm: RefCounted = scene.get("pher_mount")
	var fg: Node3D = pm.get("fairground")
	ok("PherFairground mounted with 8 zones", fg != null and is_instance_valid(fg) and (fg.get("zones") as Dictionary).size() == 8)
	if fg != null:
		var vault_w := fg.global_transform * Vector3(-8.0, -1.2, 24.0)
		var far_w := fg.global_transform * Vector3(600.0, 10.0, 600.0)
		ok("PherFairground contains_underground true in -1.4 m Bonded Vault & false 600 m away",
			bool(scene.call("_under_ground_ok", vault_w)) and not bool(pm.call("contains_underground", far_w)))
		var gh := float(scene.call("height_at", vault_w.x, vault_w.z))
		ok("Pher terrain excavated below -1.4 m Bonded Vault floor", gh < vault_w.y - 0.15, "ground=%.2f floor=%.2f" % [gh, vault_w.y])
		var oval_hi := fg.global_transform * Vector3(0.0, 9.0, 5.0)
		var oval_lo := fg.global_transform * Vector3(0.0, 4.0, 5.0)
		ok("PherFairground Fair Oval floor collider raycast hits", _ray_hits(oval_hi, oval_lo))
	pm.set("drop_r", 10667.0)
	pm.call("update", (pm.call("centre_global") as Vector3) + Vector3(0, 0, 20000.0))


func _check_landing() -> void:
	var lm: RefCounted = scene.get("landing_mount")
	var dy: Node3D = lm.get("dockyards")
	ok("LandingDockyards mounted with 8 zones", dy != null and is_instance_valid(dy) and (dy.get("zones") as Dictionary).size() == 8)
	if dy != null:
		var dry_w := dy.global_transform * Vector3(-24.0, -1.6, 8.0)
		var far_w := dy.global_transform * Vector3(600.0, 10.0, 600.0)
		ok("LandingDockyards contains_underground true in -1.8 m Graving Drydock & false 600 m away",
			bool(scene.call("_under_ground_ok", dry_w)) and not bool(lm.call("contains_underground", far_w)))
		var gh := float(scene.call("height_at", dry_w.x, dry_w.z))
		ok("Landing terrain excavated below -1.8 m Graving Drydock floor", gh < dry_w.y - 0.15, "ground=%.2f floor=%.2f" % [gh, dry_w.y])
		var pier_hi := dy.global_transform * Vector3(30.0, 7.0, -3.0)
		var pier_lo := dy.global_transform * Vector3(30.0, 2.0, -3.0)
		ok("LandingDockyards South Pier deck collider raycast hits", _ray_hits(pier_hi, pier_lo))
	lm.set("drop_r", 13000.0)
	lm.call("update", (lm.call("centre_global") as Vector3) + Vector3(0, 0, 25000.0))


func _check_gihon() -> void:
	var gm: RefCounted = scene.get("gihon_mount")
	var fm: Node3D = gm.get("forbidden_mint")
	ok("GihonForbiddenMint mounted with 8 zones", fm != null and is_instance_valid(fm) and (fm.get("zones") as Dictionary).size() == 8)
	if fm != null:
		var vlt_w := fm.global_transform * Vector3(-28.0, -4.0, 0.0)
		var far_w := fm.global_transform * Vector3(600.0, 10.0, 600.0)
		ok("GihonForbiddenMint contains_underground true in -4.2 m Gold Bullion Vault & false 600 m away",
			bool(scene.call("_under_ground_ok", vlt_w)) and not bool(gm.call("contains_underground", far_w)))
		var gh := float(scene.call("height_at", vlt_w.x, vlt_w.z))
		ok("Gihon terrain excavated below -4.2 m Bullion Vault floor", gh < vlt_w.y - 0.15, "ground=%.2f floor=%.2f" % [gh, vlt_w.y])
		var thr_hi := fm.global_transform * Vector3(28.0, 6.0, 2.0)
		var thr_lo := fm.global_transform * Vector3(28.0, 1.0, 2.0)
		ok("GihonForbiddenMint Heir's Throne Hall floor collider raycast hits", _ray_hits(thr_hi, thr_lo))
	gm.set("drop_r", 16000.0)
	gm.call("update", (gm.call("centre_global") as Vector3) + Vector3(0, 0, 28000.0))


func _check_lake_landmarks() -> void:
	var lt: RefCounted = scene.get("lake_towns")
	var hb: Dictionary = lt.call("town_of", "hot-bath")
	var mb: Node3D = hb.get("landmark")
	ok("MaitiBathhouse mounted in hot-bath with 8 zones", mb != null and is_instance_valid(mb) and (mb.get("zones") as Dictionary).size() == 8)
	if mb != null:
		var hyp_w := mb.global_transform * Vector3(0.0, -3.4, -10.0)
		ok("MaitiBathhouse contains_underground true in -3.6 m Geothermal Hypocaust", bool(scene.call("_under_ground_ok", hyp_w)))
		var gh := float(scene.call("height_at", hyp_w.x, hyp_w.z))
		ok("Maiti-Phauntan terrain excavated below -3.6 m Hypocaust floor", gh < hyp_w.y - 0.15, "ground=%.2f floor=%.2f" % [gh, hyp_w.y])
		var ham_hi := mb.global_transform * Vector3(0.0, 6.0, -5.0)
		var ham_lo := mb.global_transform * Vector3(0.0, 1.0, -5.0)
		ok("MaitiBathhouse Grand Hammam floor collider raycast hits", _ray_hits(ham_hi, ham_lo))

	var gd: Dictionary = lt.call("town_of", "garden")
	var gb: Node3D = gd.get("landmark")
	ok("GardansBraitShrine mounted in garden with 8 zones", gb != null and is_instance_valid(gb) and (gb.get("zones") as Dictionary).size() == 8)
	if gb != null:
		var cry_w := gb.global_transform * Vector3(0.0, -3.4, 5.0)
		var far_w := gb.global_transform * Vector3(800.0, 10.0, 800.0)
		ok("GardansBraitShrine contains_underground true in -3.6 m Resonator Crypt & false 800 m away",
			bool(scene.call("_under_ground_ok", cry_w)) and not bool(lt.call("contains_underground", far_w)))
		var gh2 := float(scene.call("height_at", cry_w.x, cry_w.z))
		ok("Gardans-Brait terrain excavated below -3.6 m Resonator Crypt floor", gh2 < cry_w.y - 0.15, "ground=%.2f floor=%.2f" % [gh2, cry_w.y])
		var san_hi := gb.global_transform * Vector3(0.0, 6.0, 8.0)
		var san_lo := gb.global_transform * Vector3(0.0, 1.5, 8.0)
		ok("GardansBraitShrine Triplet Sanctum floor collider raycast hits", _ray_hits(san_hi, san_lo))
		# Verify live Broken Station ephemeris ignition responds to KratorSky!
		var sky: Object = scene.get("sky")
		if sky != null:
			sky.set("day", 50.0)
			sky.set("hour", 11.60)
			sky.call("_update")
			gb.call("tick_ephemeris", 0.1, sky, gb.global_position)
			ok("GardansBraitShrine live KratorSky Station pass ignites _pass_k > 0.2", float(gb.get("_pass_k")) > 0.2,
				"pass_k=%.2f" % float(gb.get("_pass_k")))
