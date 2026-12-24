extends SceneTree
## Physical 3D open-world mount & `CharacterBody3D` walkability audit covering:
##   A) All 8 Lake Erehwon Island & South-Shore Rim Sites (`XaSouthSitesMount`):
##      1. `gret_ail`     — Grēṭ-Āil (Order of the Azure Dream Head Monastery + Summit High Kora)
##      2. `bay_isle`     — Bē-Āil (Sultan's Stone-Walled Fishponds & Royal Char-Bagh Pavilion)
##      3. `west_isle`    — Wesṭ-Āil (Fishermen's Isle off Chāph-Phlēl)
##      4. `east_isle`    — Lāiṭ-Hāus (East-Channel Reef Bastion, Lighthouse & Customs Islet)
##      5. `flashing_eye` — The Flashing Eye / Red Monastery (Way of Shrines Rope Bridge + 3 Stepped Terraces)
##      6. `beacon`       — The Beacon / Yellow Monastery (North Saddle Precinct + Lamp Stair + Watch Fort)
##      7. `march_west`   — West Watch Fort (Western Scarp Bastion & Slate Gate)
##      8. `march_south`  — South Watch Fort (Gold March Road Fortress)
##   B) All 12 Newly Fitted South-Shore & Island Lake Towns (`XsLakeTownsMount`):
##      `pottery`, `hot-bath`, `lotus`, `stack`, `boatyard`, `saffron`,
##      `tea-terraces`, `alph-head`, `garden`, `quarry`, `orchard`, `fish-market`.
##
## Run:
##   & C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe --headless --path godot --script res://tests/xs_south_shore_sites_walk_test.gd

const XaRegion := preload("res://krator/xa_region_ground.gd")
const XsLakeTownsMount := preload("res://xsphere/xs_lake_towns_mount.gd")
const XaSouthSitesMount := preload("res://xanadu/xa_south_sites_mount.gd")

const WALK_SPD := 6.0
const SUBSTEPS := 14
const HEADROOM_M := 2.15
const GOAL_TOL := 1.95

var region: RefCounted = null
var anchor: Node3D = null
var terrain_root: Node3D = null
var water_root: Node3D = null
var lake_mount: RefCounted = null
var south_mount: RefCounted = null

var passes := 0
var fails := 0
var phys_tick := 0
var running := false
var audit_done := false


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("" if detail == "" else "  [" + detail + "]"))
	else:
		fails += 1
		print("FAIL  ", name, "  (", detail, ")")


func _initialize() -> void:
	region = XaRegion.new()
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("FAIL  no drawn ground (godot/data/xanadu-drawn)")
		quit(1)
		return
	anchor = Node3D.new()
	anchor.name = "SceneAnchor"
	root.add_child(anchor)
	terrain_root = Node3D.new()
	terrain_root.name = "TerrainRoot"
	anchor.add_child(terrain_root)
	water_root = Node3D.new()
	water_root.name = "WaterRoot"
	anchor.add_child(water_root)

	region.set("anchor", anchor)
	region.call("build", terrain_root, water_root)
	region.call("carve_rivers")

	var table: Array = []
	var Tdoc: Dictionary = KData.read_json("res://data/xanadu-sphere/towns.json")
	for r_v: Variant in (Tdoc["towns"] as Array):
		var r: Dictionary = (r_v as Dictionary).duplicate()
		var p: Vector2 = region.call("drawn_point", str(r["id"]))
		if p.x == INF:
			continue
		var s: Vector2 = region.call("sphere_to_scene", p.x, p.y)
		r["sx"] = s.x
		r["sz"] = s.y
		table.append(r)

	lake_mount = XsLakeTownsMount.new()
	lake_mount.set("auto", false)
	var n_lt := int(lake_mount.call("setup", region, anchor, table, "drawn"))
	ok("XsLakeTownsMount setup all 20 drawn lake towns", n_lt == 20, "towns=%d" % n_lt)

	south_mount = XaSouthSitesMount.new()
	south_mount.set("auto", false)
	var ss_ok := bool(south_mount.call("setup", region, anchor, table))
	ok("XaSouthSitesMount setup all 24 island, south-shore, Opal Valley & frontier sites", ss_ok and (south_mount.get("sites") as Array).size() == 24,
		"sites=%d cuts=%d" % [(south_mount.get("sites") as Array).size(), (south_mount.get("cut_records") as Array).size()])

	var all_cuts: Array = (region.get("town_cuts") as Array).duplicate()
	all_cuts.append_array(south_mount.get("cut_records") as Array)
	region.call("set_town_cuts", all_cuts)


func _physics_process(_dt: float) -> bool:
	if audit_done:
		print("\n=== SOUTH SHORE & ISLANDS WALK AUDIT: %d PASS, %d FAIL ===" % [passes, fails])
		quit(0 if fails == 0 else 1)
		return true
	phys_tick += 1
	if phys_tick < 5 or running:
		return false
	running = true
	_run_audits()
	return false


func _make_walker(pos_global: Vector3) -> CharacterBody3D:
	var w := CharacterBody3D.new()
	w.collision_layer = 0
	w.collision_mask = 1
	w.floor_max_angle = deg_to_rad(54.0)
	w.floor_snap_length = 0.55
	w.floor_constant_speed = true
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.74
	col.shape = cap
	col.position = Vector3(0.0, 0.87, 0.0)
	w.add_child(col)
	root.add_child(w)
	w.global_position = pos_global
	return w


func _step_esper(w: CharacterBody3D, state: Dictionary, target_glob: Vector3, dt: float) -> void:
	var to_t := Vector3(target_glob.x - w.global_position.x, 0.0, target_glob.z - w.global_position.z)
	var wish := to_t.normalized() if to_t.length_squared() > 1e-4 else Vector3.ZERO
	var vel_y := float(state["vel_y"])
	if w.is_on_floor():
		vel_y = -0.5
		state["floor_ticks"] = int(state["floor_ticks"]) + 1
	else:
		vel_y = maxf(vel_y - 20.0 * dt, -42.0)
	var horiz := wish * WALK_SPD * dt
	if w.is_on_floor() and horiz.length_squared() > 1e-6:
		var kc: KinematicCollision3D = w.move_and_collide(horiz, true)
		if kc != null and kc.get_normal().y < 0.58:
			var up_xf: Transform3D = w.global_transform.translated(Vector3(0.0, 0.65, 0.0))
			if not w.test_move(up_xf, horiz):
				w.global_position.y += 0.42
				state["step_ups"] = int(state["step_ups"]) + 1
	w.velocity = Vector3(wish.x * WALK_SPD, vel_y, wish.z * WALK_SPD)
	w.move_and_slide()
	state["vel_y"] = vel_y


func _walk_route(xf_frame: Transform3D, pts_xz: Array) -> Dictionary:
	var dt := 1.0 / float(Engine.physics_ticks_per_second)
	var space := anchor.get_world_3d().direct_space_state
	var wps := PackedVector3Array()
	var y_hint0 := INF
	for i in range(pts_xz.size()):
		var p: Array = pts_xz[i]
		var sc3 := xf_frame * Vector3(float(p[0]), 0.0, float(p[1]))
		var gy := float(p[2]) if p.size() >= 3 else float(region.call("height_at", sc3.x, sc3.z))
		if i == 0 and p.size() >= 3:
			y_hint0 = float(p[2])
		wps.append(anchor.to_global(Vector3(sc3.x, gy, sc3.z)))

	var mid_sc := anchor.to_local(wps[0])
	region.call("collide_now", Vector3(mid_sc.x, 0.0, mid_sc.z))
	await physics_frame
	await physics_frame

	var p0 := wps[0]
	var cast_top := (anchor.global_position.y + y_hint0 + 8.0) if y_hint0 < 1.0e18 else (p0.y + 18.0)
	var cast_bot := (anchor.global_position.y + y_hint0 - 12.0) if y_hint0 < 1.0e18 else (p0.y - 18.0)
	var rq0 := PhysicsRayQueryParameters3D.create(Vector3(p0.x, cast_top, p0.z), Vector3(p0.x, cast_bot, p0.z))
	var hit0 := space.intersect_ray(rq0)
	var y0 := float((hit0["position"] as Vector3).y) if not hit0.is_empty() else p0.y
	var w := _make_walker(Vector3(p0.x, y0 + 0.22, p0.z))

	var tot_len := 0.0
	for k in range(1, wps.size()):
		tot_len += Vector2(wps[k].x - wps[k - 1].x, wps[k].z - wps[k - 1].z).length() + absf(wps[k].y - wps[k - 1].y) * 1.8
	var budget := maxi(200, int(ceil(tot_len / WALK_SPD * 3.8 * 60.0)) + 200)
	var state := {"vel_y": 0.0, "step_ups": 0, "floor_ticks": 0, "idx": 1, "reached": false, "ticks": 0,
		"headroom_hits": 0, "min_y": INF, "max_y": -INF}

	for _s in range(14):
		_step_esper(w, state, w.global_position, dt)

	var outer_cap := int(ceil(float(budget) / float(SUBSTEPS))) + 4
	for _frame in range(outer_cap):
		if bool(state["reached"]) or int(state["ticks"]) >= budget:
			break
		var cur_sc := anchor.to_local(w.global_position)
		if Vector2(cur_sc.x - mid_sc.x, cur_sc.z - mid_sc.z).length() > 75.0:
			mid_sc = cur_sc
			region.call("collide_now", Vector3(mid_sc.x, 0.0, mid_sc.z))
		await physics_frame
		for _sub in range(SUBSTEPS):
			if bool(state["reached"]) or int(state["ticks"]) >= budget:
				break
			var idx := int(state["idx"])
			var tgt := wps[idx]
			_step_esper(w, state, tgt, dt)
			state["ticks"] = int(state["ticks"]) + 1
			var pos := w.global_position
			var loc_y := anchor.to_local(pos).y
			state["min_y"] = minf(float(state["min_y"]), loc_y)
			state["max_y"] = maxf(float(state["max_y"]), loc_y)
			if int(state["ticks"]) % 4 == 0:
				var hq := PhysicsRayQueryParameters3D.create(pos + Vector3(0.0, 0.45, 0.0), pos + Vector3(0.0, HEADROOM_M, 0.0))
				var hhit := space.intersect_ray(hq)
				if not hhit.is_empty():
					state["headroom_hits"] = int(state["headroom_hits"]) + 1
			var dxz := Vector2(pos.x - tgt.x, pos.z - tgt.z).length()
			if dxz <= (GOAL_TOL if idx == wps.size() - 1 else 1.55):
				if idx + 1 < wps.size():
					state["idx"] = idx + 1
				else:
					state["reached"] = true
					break

	state["end_pos"] = anchor.to_local(w.global_position)
	var probe_kc := w.move_and_collide(Vector3(0.0, 0.0, 0.25), true)
	if probe_kc != null:
		var cobj := probe_kc.get_collider()
		state["hit_collider"] = (cobj as Node).name if cobj is Node else str(cobj)
		state["hit_pos"] = anchor.to_local(probe_kc.get_position())
	w.free()
	return state


func _run_audits() -> void:
	# ==========================================================================
	# PART A: Mount & Walk All 8 Island & South-Shore Rim Sites
	# ==========================================================================
	var site_walks := [
		["gret_ail", "Grēṭ-Āil: Cove Wharf -> Lower Ward -> Stair of Lowered Eyes -> Blue Gate -> Court Terrace",
			[[0, 34], [0, 14], [0, -28], [0, -37.5], [28.5, -50.5], [32, -53], [28.5, -55.5], [-28.5, -71.5], [-32, -74], [-28.5, -76.5], [0, -93.5], [0, -104], [0, -118], [10, -128], [0, -138]]],
		["gret_ail", "Grēṭ-Āil: Upper Precinct Climb (Court -> Monastery -> Lotus -> Hall of Dreaming Terrace)",
			[[0, -138], [-46, -138], [-46, -156], [-46, -203], [-46, -218], [0, -222], [0, -267], [0, -282], [-28, -320], [-28, -380], [0, -380], [0, -395]]],
		["gret_ail", "Grēṭ-Āil: Summit High Kora & Station Watch Terrace",
			[[165, -476], [142, -492], [148, -514], [182, -514], [190, -498]]],
		["bay_isle", "Bē-Āil: Royal Quay -> West Garden Gate -> Royal Char-Bagh Pavilion -> East Gate -> Threshold Chorten",
			[[-136, 2], [-82, 2], [-22, 0], [0, 0], [22, 0], [72, -10], [104, -20]]],
		["west_isle", "Wesṭ-Āil: NE Cove Landing -> Ridge Village Lane & Crown Shrine -> SW Cove Landing",
			[[86, -156], [54, -136], [22, -112], [2, -84], [-4, -40], [-4, 0], [-6, 44], [-14, 86], [-42, 118], [-72, 136]]],
		["east_isle", "Lāiṭ-Hāus: Customs Quay -> Reef Bastion Stair -> Customs House & Channel Lighthouse Terrace",
			[[0, 29, -518.0], [0, 20, -516.6], [0, 6, -516.6], [0, -2, -516.6]]],
		["flashing_eye", "Flashing Eye: Way of Shrines Suspension Rope Bridge #6 -> Gate of the Rift -> Lip Terrace",
			[[-84.0, 35.5, 46.2], [-81.8, 16.0, 50.2], [-80.0, 1.0, 54.0], [-80.0, -8.0, 54.0], [-60.0, -26.0, 54.0]]],
		["flashing_eye", "Flashing Eye: Lip Terrace -> Stair of the Court -> Kora Stairs -> Ember Tower -> Gate of Breath",
			[[0, -26], [0, -49.5], [28, -49.5], [28, -102], [28, -118.5], [16, -128], [16, -142], [0, -142], [0, -150], [0, -162]]],
		["beacon", "The Beacon: North Gate of the Wheel -> Stepped Yellow Monastery Kora -> Lamp Stair -> Watch Fort",
			[[0, -196], [0, -188], [-28, -178], [-28, -150], [-28, -128], [-28, -78], [0, -78], [0, -68], [0, -26], [0, -12]]],
		["march_west", "West Watch Fort: Approach Road -> Slate Gatehouse -> Fort Courtyard",
			[[-1.5, 92], [-1.5, 60], [0, 48], [0, 24], [-12, 24]]],
		["march_south", "South Watch Fort: Contour Gold March Highway -> Fortress Ward -> East Gate",
			[[-132, 2], [-88, 0], [-40, 0], [0, 0], [56, 0], [98, 0]]],
		["strongwall", "Strongwall: West Approach -> Toll Gate -> Fortress Courtyard -> East Road",
			[[-132, 2], [-88, 0], [-40, 0], [0, 0], [56, 0], [98, 0]]],
		["tempest", "House of the Tempest: Barbican Approach -> Main Gate -> Outer Muster Court",
			[[0, 198], [0, 165], [0, 136], [0, 108]]],
		["tempest", "House of the Tempest: Outer Muster -> Utse Stair -> Inner Talus Court -> Monastery",
			[[0, 108], [0, 64], [0, 42], [0, 34], [0, 28]]],
		["renbo_phal", "Rēnbō-Phāl: Lower Court -> Hall of the Bow -> Upper Sanctuary Stair",
			[[-26, 62], [-26, 56], [-26, 50], [-26, 62], [12, 62], [12, 72], [12, 88], [12, 92]]],
		["opal_ford", "Ōpal-Phōrḍ: Main Crossroads -> Waterfront Road -> Wharf Crane",
			[[-60, 0], [0, 0], [0, 36], [0, 68]]],
		["opal_ford_house", "Ōpal-Phōrḍ House: Forecourt -> OpalFordHallOfTheBow",
			[[0, 42], [16, 22], [38, 22], [38, 32], [38, 38]]],
		["opal_mines", "Opal Valley Mines: Crossroads -> OpalMinesAssayHall",
			[[-24, 0], [0, 0], [0, 38], [24, 38], [24, 32], [24, 26]]],
		["opal_adits", "Opal Valley Mines Adits: Adit 0 Bench Walk",
			[[-114, -64], [-114, -58], [-126, -58]]],
		["post_g1", "Gold-Line Post G1: Approach -> Courtyard",
			[[0, 34], [0, 12], [0, 4]]],
		["post_g2", "Gold-Line Post G2: Approach -> Courtyard",
			[[0, 34], [0, 12], [0, 4]]],
		["post_g3", "Gold-Line Post G3: Approach -> Courtyard",
			[[0, 34], [0, 12], [0, 4]]],
		["post_r1", "Rift-Line Post R1: Approach -> Courtyard",
			[[0, 34], [0, 12], [0, 4]]],
		["post_r2", "Rift-Line Post R2: Approach -> Courtyard",
			[[0, 34], [0, 12], [0, 4]]],
		["post_r3", "Rift-Line Post R3: Approach -> Courtyard",
			[[0, 34], [0, 12], [0, 4]]],
		["tempest_lookout", "Tempest West-Brow Lookout: Approach -> Courtyard",
			[[0, 34], [0, 12], [0, 4]]],
		["tears_camp", "Golden Tears Rift Camp: Cross-Camp Walk -> Command Pavilion",
			[[-24, 0], [0, 0], [0, 12], [0, 18]]],
		["koldlod", "Kōlḍ-Lōḍ: Adit Lane -> KoldLodTallyAssayHall",
			[[-24, 108], [6, 108], [6, 74], [20, 74], [20, 86]]],
	]

	var only_site := ""
	for a_s: String in OS.get_cmdline_user_args():
		if a_s.begins_with("--only-site="):
			only_site = a_s.get_slice("=", 1)

	var mounted_checked := {}
	for sw_v: Variant in site_walks:
		var sw: Array = sw_v
		var skey := str(sw[0])
		if only_site != "" and skey != only_site:
			continue
		var label := str(sw[1])
		var pts: Array = sw[2]
		var S: Dictionary = south_mount.call("site_of", skey)
		var pin_sc: Vector2 = S["pin"]
		region.call("rebase_to", pin_sc.x, pin_sc.y)
		if not mounted_checked.has(skey):
			south_mount.call("mount_now", skey)
			var built: Dictionary = ((south_mount.get("stats") as Dictionary)["built"] as Dictionary).get(skey, {})
			ok("%s mounted cleanly with 0 massing boxes" % skey,
				S["node"] != null and int(built.get("lots_placed", 0)) > 0 and int(built.get("massing_lots", -1)) == 0,
				JSON.stringify(built))
			mounted_checked[skey] = true
			await physics_frame
			await physics_frame
		if skey in ["strongwall", "tempest"]:
			var pad_xf: Transform3D = S["xf"]
			var datum_y: float = float(S["datum_y"])
			var p_c: Vector3 = pad_xf * Vector3.ZERO
			var pad_h: float = float(region.call("height_at", p_c.x, p_c.z))
			ok("%s pad centre on cut ground (<= 0.5 m)" % skey, absf(pad_h - datum_y) <= 0.5,
				"ground=%.2f datum=%.2f diff=%.2f" % [pad_h, datum_y, pad_h - datum_y])
			var p_far: Vector3 = pad_xf * Vector3(900.0, 0.0, 900.0)
			var far_h: float = float(region.call("height_at", p_far.x, p_far.z))
			ok("Negative: %s point 1.27 km off-pad is off datum (> 2.0 m)" % skey, absf(far_h - datum_y) > 2.0,
				"far_ground=%.2f datum=%.2f diff=%.2f" % [far_h, datum_y, far_h - datum_y])
		var res := await _walk_route(S["xf"] as Transform3D, pts)
		ok("Walk [%s]" % label,
			bool(res["reached"]) and int(res["floor_ticks"]) > 10,
			"reached=%s ticks=%d y=[%.1f..%.1f] end=%s hit=%s" % [
				str(res["reached"]), int(res["ticks"]), float(res["min_y"]), float(res["max_y"]),
				str(res["end_pos"]), str(res.get("hit_collider", ""))])
		if skey == "strongwall" and not mounted_checked.has("_sw_checked"):
			mounted_checked["_sw_checked"] = true
			var sw_nd: Node3D = S["node"]
			var sw_built: Dictionary = ((south_mount.get("stats") as Dictionary)["built"] as Dictionary).get(skey, {})
			var has_furn := sw_nd != null and sw_nd.find_child("StrongwallAssayFurnace", true, false) != null
			var has_bal := sw_nd != null and sw_nd.find_child("StrongwallAssayBalance", true, false) != null
			var has_box := sw_nd != null and sw_nd.find_child("StrongwallVaultStrongbox", true, false) != null
			var sw_b := sw_nd.get_node_or_null("Buildings") if sw_nd != null else null
			var sw_drig: Dictionary = sw_b.get_meta("door_rig", {}) if (sw_b != null and sw_b.has_meta("door_rig")) else {}
			var sw_locked := 0
			for e_v: Variant in (sw_drig.get("doors", []) as Array):
				var e: Dictionary = e_v
				if str(e.get("piece_key", "")) == "xa_fort_march" and (bool(e.get("locked", false)) or bool((e.get("rec", {}) as Dictionary).get("locked", false))):
					sw_locked += 1
			ok("Strongwall assay stations, strongbox, furniture (>200) & 0 locked xa_fort_march doors",
				has_furn and has_bal and has_box and int(sw_built.get("furniture_pieces", 0)) > 200 and sw_locked == 0,
				"furn=%s bal=%s box=%s pieces=%s locked=%d" % [str(has_furn), str(has_bal), str(has_box), str(sw_built.get("furniture_pieces", 0)), sw_locked])
		if skey == "tempest" and label.contains("Monastery"):
			var tp_nd: Node3D = S["node"]
			var tp_built: Dictionary = ((south_mount.get("stats") as Dictionary)["built"] as Dictionary).get(skey, {})
			var has_arch := tp_nd != null and tp_nd.find_child("TempestArcheryRange", true, false) != null
			var tp_b := tp_nd.get_node_or_null("Buildings") if tp_nd != null else null
			var tp_drig: Dictionary = tp_b.get_meta("door_rig", {}) if (tp_b != null and tp_b.has_meta("door_rig")) else {}
			var tp_locked := 0
			for e_v: Variant in (tp_drig.get("doors", []) as Array):
				var e: Dictionary = e_v
				if str(e.get("piece_key", "")) == "qb_monastery" and (bool(e.get("locked", false)) or bool((e.get("rec", {}) as Dictionary).get("locked", false))):
					tp_locked += 1
			ok("Tempest archery station, hollow qb_monastery (>=1), furniture (>40) & 0 locked monastery doors",
				has_arch and int(tp_built.get("hollow_lots", 0)) >= 1 and int(tp_built.get("furniture_pieces", 0)) > 40 and tp_locked == 0,
				"arch=%s hollow=%s pieces=%s locked=%d" % [str(has_arch), str(tp_built.get("hollow_lots", 0)), str(tp_built.get("furniture_pieces", 0)), tp_locked])

	if OS.get_cmdline_user_args().has("--only-south"):
		audit_done = true
		return

	# ==========================================================================
	# PART B: Physical Walk Audit Across All 12 Newly Fitted South/Island Lake Towns
	# ==========================================================================
	var new_lake_towns := [
		"pottery", "hot-bath", "lotus", "stack",
		"boatyard", "saffron", "tea-terraces", "alph-head",
		"garden", "quarry", "orchard", "fish-market",
	]
	for tkey: String in new_lake_towns:
		var T: Dictionary = lake_mount.call("town_of", tkey)
		if T.is_empty():
			ok("Lake town %s present in XsLakeTownsMount" % tkey, false, "missing")
			continue
		var pin_t: Vector2 = T["pin"]
		region.call("rebase_to", pin_t.x, pin_t.y)
		lake_mount.call("mount_now", tkey)
		var built_t: Dictionary = ((lake_mount.get("stats") as Dictionary)["built"] as Dictionary).get(tkey, {})
		ok("Lake town [%s] mounted (0 massing)" % tkey,
			T["node"] != null and int(built_t.get("massing_lots", -1)) == 0 and int(built_t.get("lots_placed", 0)) > 40,
			"lots=%d ways=%d" % [int(built_t.get("lots_placed", 0)), int(built_t.get("ways", 0))])
		await physics_frame
		await physics_frame

		# Pick the longest main/avenue way in the town and physically walk a 50-90 m stretch of it!
		var ways_arr: Array = (T["town"] as Dictionary).get("ways", [])
		var best_pts: Array = []
		var best_len := 0.0
		for w_v: Variant in ways_arr:
			var wd: Dictionary = w_v
			if str(wd.get("cls", "")) not in ["main", "side"]:
				continue
			var wp: Array = wd.get("pts", [])
			if wp.size() < 2:
				continue
			var l := 0.0
			for i in range(1, wp.size()):
				l += Vector2(float(wp[i][0]) - float(wp[i - 1][0]), float(wp[i][1]) - float(wp[i - 1][1])).length()
			if str(wd.get("cls", "")) == "main":
				l *= 2.0
			if l > best_len:
				best_len = l
				best_pts = wp

		# Trim polyline to ~75 m so all 12 towns finish rapidly while exercising real streets & slopes
		var walk_pts: Array = []
		if best_pts.size() >= 2:
			walk_pts.append(best_pts[0])
			var acc := 0.0
			for i in range(1, best_pts.size()):
				var a := Vector2(float(best_pts[i - 1][0]), float(best_pts[i - 1][1]))
				var b := Vector2(float(best_pts[i][0]), float(best_pts[i][1]))
				var seg := a.distance_to(b)
				if acc + seg >= 75.0:
					var rem := (75.0 - acc) / maxf(0.1, seg)
					var c := a.lerp(b, clampf(rem, 0.2, 1.0))
					walk_pts.append([c.x, c.y])
					break
				walk_pts.append(best_pts[i])
				acc += seg

		var rt := await _walk_route(T["xf"] as Transform3D, walk_pts)
		ok("Walk lake town [%s] main avenue" % tkey,
			bool(rt["reached"]) and float(rt["min_y"]) > -520.2,
			"reached=%s ticks=%d min_y=%.1f hit=%s" % [str(rt["reached"]), int(rt["ticks"]), float(rt["min_y"]), str(rt.get("hit_collider", ""))])

		# Free node after walking so RAM stays compact across all 20 sites
		(T["node"] as Node).free()
		T["node"] = null

	audit_done = true
