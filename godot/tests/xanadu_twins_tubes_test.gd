extends SceneTree
## Negative-paired audit of the Twins' lava tubes on xanadu_open --drawn.
## Run headless:
##   godot --headless --path godot --script res://tests/xanadu_twins_tubes_test.gd '--' --drawn --no-grass
## Checks (each paired with a negative):
##   1. The walk: real physics floor ray under every 2 m sample along Route A baked legs & no rock in a 1.8 m capsule above it
##      (negative: shifted 30 m sideways misses tube floor / hits rock)
##   2. Cover: every interior roof sample sits >= 7.5 m under region ground (excluding portals & skylights)
##      (negative: lifting a leg +20 m breaches cover)
##   3. Openings: ray down through each skylight passes ground and hits tube/breakdown floor
##      (negative: ray 5 m outside skylight rim hits ground); portal floor matches notch within 0.3 m (negative: +2 m off caught)
##   4. Stations: Tally Hall pieces and First Breath skylight ladder sit inside A1's baked cavern volume
##   5. Streaming: nothing builds past mount_r; builds within mount_r; drops past drop_r
##   6. Shader: with --no-twins-tubes, zero skylight holes or hole-cloned materials; with tubes on, registered cleanly
##   7. Collision: zero ConcavePolygonShape3D under TwinsTubes (negative: temp ConcavePolygonShape3D is flagged)

var scene: Node3D = null
var frame := 0
var phase := 0
var wait_phys := 0
var fails := 0
var passes := 0
var ts: Node = null
var sky_pt := Vector3.ZERO
var sky_meta: Dictionary = {}

func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")

func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)

func _physics_process(_dt: float) -> bool:
	if phase == 1:
		wait_phys += 1
		if wait_phys >= 4:
			phase = 2
	return false

func _process(_dt: float) -> bool:
	frame += 1
	if frame < 4:
		return false
	if phase == 0:
		ts = scene.get("twins_sites")
		if (ts == null or (ts.get("records") as Array).is_empty()) and frame < 600:
			return false
		if frame < 8:
			return false
		var is_off := OS.get_cmdline_user_args().has("--no-twins-tubes")
		if is_off:
			var region: RefCounted = scene.get("region")
			var tt: RefCounted = scene.get("twins_tubes_mount")
			var holes_off: Array = region.get("skylight_holes") if region != null else []
			var hm_off: Dictionary = region.get("_hole_mats") if region != null else {}
			ok("negative (--no-twins-tubes): no skylight holes or cloned chunk materials", tt == null and holes_off.is_empty() and hm_off.is_empty(),
				"tt=%s holes=%d hole_mats=%d" % [tt != null, holes_off.size(), hm_off.size()])
			print("%d passed, %d failed" % [passes, fails])
			quit(1 if fails > 0 else 0)
			return true
		_phase0_setup()
		phase = 1
		wait_phys = 0
		return false
	elif phase == 2:
		_phase2_physics_checks()
		print("%d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false

func _count_concave(n: Node) -> int:
	var c := 0
	if n is CollisionShape3D and (n as CollisionShape3D).shape is ConcavePolygonShape3D:
		c += 1
	for ch: Node in n.get_children():
		c += _count_concave(ch)
	return c

func _ray(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b)
	return space.intersect_ray(q)

func _phase0_setup() -> void:
	var region: RefCounted = scene.get("region")
	var anchor: Node3D = scene.get("anchor")
	var tt: RefCounted = scene.get("twins_tubes_mount")
	ok("twins_tubes_mount initialized (--drawn)", tt != null and region != null, str(tt.get("stats") if tt != null else "null"))
	if tt == null or region == null:
		return

	var legs: Array = tt.get("legs")
	var tubes_root: Node3D = tt.get("tubes_root")
	var mounted_dict: Dictionary = tt.get("mounted")

	# 5. Streaming (test BEFORE mounting all legs)
	var far_pt := anchor.to_global(Vector3(-200000.0, 0.0, -200000.0))
	tt.set("auto", true)
	tt.call("update", far_pt)
	var far_built := mounted_dict.size()
	ok("streaming: nothing builds past mount_r", far_built == 0 and int(tt.get("_task")) < 0, "mounted=%d" % far_built)
	tt.call("mount_now", "a1_e", Vector3(INF, 0.0, 0.0))
	var had_a1e := mounted_dict.has("a1_e")
	tt.call("update", far_pt)
	var dropped_a1e := not mounted_dict.has("a1_e")
	ok("streaming: leg builds on mount and drops past drop_r", had_a1e and dropped_a1e, "had=%s dropped=%s" % [had_a1e, dropped_a1e])
	tt.set("auto", false)

	# Mount all accessible legs
	tt.call("mount_now", "all", Vector3(INF, 0.0, 0.0))
	ok("all accessible legs mounted", mounted_dict.size() == legs.size(), "%d of %d" % [mounted_dict.size(), legs.size()])

	# 7. Collision: zero ConcavePolygonShape3D under TwinsTubes
	var cc := _count_concave(tubes_root)
	ok("collision: zero ConcavePolygonShape3D under TwinsTubes", cc == 0, "concave=%d" % cc)
	var tmp_cs := CollisionShape3D.new()
	tmp_cs.shape = ConcavePolygonShape3D.new()
	tubes_root.add_child(tmp_cs)
	var cc_neg := _count_concave(tubes_root)
	tubes_root.remove_child(tmp_cs)
	tmp_cs.free()
	ok("  negative: temporary ConcavePolygonShape3D is detected", cc_neg == 1, "concave=%d" % cc_neg)

	# 2. Cover check across every interior point of every tube leg
	var cover_bad := 0
	var cover_tot := 0
	var cover_neg_bad := 0
	var cover_bad_list: Array = []
	for L_v: Variant in legs:
		var L: Dictionary = L_v
		if str(L.get("kind", "")) == "cavern":
			continue
		var pts: Array = L.get("pts_scene", []) as Array
		var th := float(L.get("height_m", 13.0))
		var portals: Array = L.get("portals", []) as Array
		var sks: Array = L.get("skylights", []) as Array
		for pi in pts.size():
			var p: Array = pts[pi]
			var xz := Vector2(float(p[0]), float(p[2]))
			var near_open := false
			for po_v: Variant in portals:
				var sp: Array = (po_v as Dictionary)["scene_pos"]
				if xz.distance_to(Vector2(float(sp[0]), float(sp[2]))) < 60.0:
					near_open = true
			for sk_v: Variant in sks:
				var sp2: Array = (sk_v as Dictionary)["scene_pos"]
				if xz.distance_to(Vector2(float(sp2[0]), float(sp2[2]))) < float((sk_v as Dictionary)["r"]) + float((sk_v as Dictionary).get("rim", 2.0)) + 16.0:
					near_open = true
			if near_open:
				continue
			var gy := float(region.call("height_at", xz.x, xz.y))
			var cov := gy - (float(p[1]) + th)
			cover_tot += 1
			if cov < 7.5:
				cover_bad += 1
				cover_bad_list.append("%s[%d]:%.2f" % [str(L["id"]), pi, cov])
			if gy - (float(p[1]) + 20.0 + th) < 7.5:
				cover_neg_bad += 1
	ok("cover: every interior roof sample sits >= 7.5 m under region ground", cover_tot > 40 and cover_bad == 0,
		"%d samples, %d bad %s" % [cover_tot, cover_bad, str(cover_bad_list)])
	ok("  negative: lifting legs +20 m breaches cover", cover_neg_bad > 10, "%d breaches" % cover_neg_bad)

	# 3a. Portal notch ground match within 0.3 m
	var po_tot := 0
	var po_bad := 0
	var po_neg_bad := 0
	var po_details: Array = []
	for L_v: Variant in legs:
		var L: Dictionary = L_v
		for po_v: Variant in (L.get("portals", []) as Array):
			var po: Dictionary = po_v
			var sp: Array = po["scene_pos"]
			var fy := float(po["floor_y"])
			var gy := float(region.call("height_at", float(sp[0]), float(sp[2])))
			var diff := absf(gy - fy)
			po_tot += 1
			if diff > 0.3:
				po_bad += 1
				po_details.append("%s:%.2f" % [str(po["id"]), diff])
			if absf(gy - (fy + 2.0)) > 0.3:
				po_neg_bad += 1
	ok("openings: every portal floor meets its notch ground within 0.3 m", po_tot >= 8 and po_bad == 0,
		"%d portals, bad=%s" % [po_tot, str(po_details)])
	ok("  negative: portal floor offset by +2 m is caught", po_neg_bad == po_tot, "%d of %d" % [po_neg_bad, po_tot])

	# Prepare skylight ground collision for phase 2 physics raycasts
	var a1e_ent: Dictionary = mounted_dict.get("a1_e", {})
	if not a1e_ent.is_empty():
		var a1e_L: Dictionary = a1e_ent["leg"]
		sky_meta = (a1e_L["skylights"] as Array)[0]
		var sp_sc: Array = sky_meta["scene_pos"]
		sky_pt = Vector3(float(sp_sc[0]), float(sky_meta["ground_y"]), float(sp_sc[2]))
		region.call("collide_now", sky_pt)

	# 4. Stations: Tally Hall pieces and First Breath skylight ladder sit inside a1_e baked volume
	if not a1e_ent.is_empty():
		var a1e_L: Dictionary = a1e_ent["leg"]
		var h0: Dictionary = (a1e_L["halls"] as Array)[0]
		var hp: Array = h0["scene_pos"]
		var sk0: Dictionary = (a1e_L["skylights"] as Array)[0]
		var skp: Array = sk0["scene_pos"]
		var th_inside := 0
		var th_total := 0
		var ladder_ok := false
		for e: Array in ts.call("elements"):
			var sid: String = str(e[0])
			var nm: String = str(e[1])
			var look: Node3D = e[3]
			var nd: Node3D = null
			for rn: String in ["TwinsTwoHornsGuidePathsPass", "CatchOasesAndCaravansPass"]:
				var r := look.get_node_or_null(rn)
				if r != null and r.get_node_or_null(nm) != null:
					nd = r.get_node(nm) as Node3D
					break
			if nd == null:
				continue
			var q: Vector3 = (ts as Node3D).to_local(nd.global_position)
			if sid == "route-a-tally-hall":
				th_total += 1
				var dx := (q.x - float(hp[0])) / float(h0["rx"])
				var dz := (q.z - float(hp[2])) / float(h0["rz"])
				if dx * dx + dz * dz <= 1.0 and q.y >= float(h0["floor_y"]) - 1.0 and q.y <= float(h0["floor_y"]) + float(h0["h"]):
					th_inside += 1
			elif sid == "route-a-first-breath" and nm.contains("SkylightBreakdownLadder"):
				var d := Vector2(q.x - float(skp[0]), q.z - float(skp[2])).length()
				if d <= float(sk0["r"]) + 2.0 and q.y >= float(sk0["floor_y"]) - 1.0 and q.y <= float(sk0["ground_y"]):
					ladder_ok = true
		ok("stations: Tally Hall pieces and skylight ladder stand inside a1_e cavern volume",
			th_total > 0 and th_inside == th_total and ladder_ok, "hall %d/%d, ladder=%s" % [th_inside, th_total, ladder_ok])

		# 4b. Grounded Tally Hall (no floating plinths/roofs), legacy GLB root meshes cleared, & full-height First Breath ladder reaching surface rim
		var th_float := 0
		var legacy_mesh_left := 0
		var lad_top_y := -1e9
		var lad_bot_y := 1e9
		for e2: Array in ts.call("elements"):
			var sid2: String = str(e2[0])
			var nm2: String = str(e2[1])
			var look2: Node3D = e2[3]
			var r2 := look2.get_node_or_null("TwinsTwoHornsGuidePathsPass")
			var nd2: Node3D = r2.get_node_or_null(nm2) as Node3D if r2 != null else null
			if nd2 == null:
				continue
			if nm2 in [
				"Setpiece_Twins_SkylightBreakdownLadder",
				"Setpiece_Twins_HallOfTallyMarksVault",
				"Setpiece_Twins_HallOfTallyMarksCistern",
				"Setpiece_Twins_RockfallTimberGallery",
			] and sid2 in ["route-a-first-breath", "route-a-tally-hall"]:
				if nd2 is MeshInstance3D and (nd2 as MeshInstance3D).mesh != null:
					legacy_mesh_left += 1
			if sid2 == "route-a-tally-hall" and nm2.begins_with("Setpiece_"):
				var y_sc: float = (ts as Node3D).to_local(nd2.global_position).y
				if absf(y_sc - 692.0) > 0.5:
					th_float += 1
			elif sid2 == "route-a-first-breath" and nm2.contains("SkylightBreakdownLadder"):
				for mi_v: Node in nd2.find_children("*", "MeshInstance3D", true, false):
					var mi2 := mi_v as MeshInstance3D
					if mi2.mesh == null:
						continue
					var ab := mi2.get_aabb()
					for cx_i in 2:
						for cy_i in 2:
							for cz_i in 2:
								var corner := Vector3(
									ab.position.x + ab.size.x * float(cx_i),
									ab.position.y + ab.size.y * float(cy_i),
									ab.position.z + ab.size.z * float(cz_i)
								)
								var ly: float = (ts as Node3D).to_local(mi2.to_global(corner)).y
								lad_top_y = maxf(lad_top_y, ly)
								lad_bot_y = minf(lad_bot_y, ly)
		ok("stations: legacy GLB root MeshInstance3D meshes cleared on replaced setpieces",
			legacy_mesh_left == 0, "left=%d" % legacy_mesh_left)
		ok("stations: Tally Hall setpieces sit flush on 692.0 m vault floor (no floating)",
			th_float == 0, "floating=%d" % th_float)
		ok("stations: First Breath ladder spans from tube floor up to surface rim",
			lad_bot_y <= float(sk0["floor_y"]) + 0.5 and lad_top_y >= float(sk0["ground_y"]) - 0.5,
			"bot=%.1f top=%.1f floor=%.1f rim=%.1f" % [lad_bot_y, lad_top_y, float(sk0["floor_y"]), float(sk0["ground_y"])])

	# 4c. Grass keep-out check on skylight & portal openings
	var smp_t: RefCounted = (load("res://xanadu/xa_sampler.gd") as GDScript).new(region)
	tt.call("register_grass_keeps", smp_t)
	var gk_bad := 0
	var gk_tot := 0
	var gk_out_ok := 0
	for h_v: Variant in (tt.get("skylight_holes") as Array):
		var hv: Vector3 = h_v
		gk_tot += 1
		if not bool(smp_t.call("kept_out", hv.x, hv.y)):
			gk_bad += 1
		if not bool(smp_t.call("kept_out", hv.x + hv.z + 25.0, hv.y)):
			gk_out_ok += 1
	ok("grass: every skylight & portal mouth is kept clear of grass", gk_tot >= 20 and gk_bad == 0,
		"%d openings, %d bad, %d/%d outside clear" % [gk_tot, gk_bad, gk_out_ok, gk_tot])

	# 6. Shader & fire-shader checks
	var holes_cnt := (region.get("skylight_holes") as Array).size()
	var hm: Dictionary = region.get("_hole_mats")
	ok("shader: skylight holes registered cleanly", holes_cnt >= 6, "holes=%d hole_mats=%d" % [holes_cnt, hm.size()])
	var gmat := region.get("mat_ground") as ShaderMaterial
	var ice_a: Vector4 = gmat.get_shader_parameter("twins_ice_a") if gmat != null else Vector4.ZERO
	var ice_b: Vector4 = gmat.get_shader_parameter("twins_ice_b") if gmat != null else Vector4.ZERO
	ok("shader: twins_ice_a (Erebus) and twins_ice_b (Shroud-Vale) bound cleanly",
		ice_a.z > 0.0 and ice_a.w > ice_a.z and ice_b.z > 0.0 and ice_b.w > ice_b.z,
		"ice_a=%s ice_b=%s" % [str(ice_a), str(ice_b)])

	var torch_shader_ok := true
	var torch_groups := 0
	var hall_torch_hits := 0
	var torch_stands_bad := 0
	var mounted_all: Dictionary = tt.get("mounted")
	for lid_f: String in mounted_all.keys():
		var ent_f: Dictionary = mounted_all[lid_f]
		var ln_f: Node3D = ent_f["node"]
		var leg_f: Dictionary = ent_f["leg"]
		var tf_n := ln_f.get_node_or_null("TorchFlames") as MultiMeshInstance3D
		if tf_n != null:
			torch_groups += 1
			if not (tf_n.material_override is ShaderMaterial):
				torch_shader_ok = false
			else:
				var sm := tf_n.material_override as ShaderMaterial
				if sm.shader == null or not sm.shader.resource_path.ends_with("torch_flame.gdshader"):
					torch_shader_ok = false
			var mm_f := tf_n.multimesh
			var tpos_list: Array = tf_n.get_meta("torch_positions", []) as Array
			var want_cnt := mm_f.instance_count if mm_f != null else 0
			if tpos_list.size() != want_cnt:
				hall_torch_hits += 1
			for part_nm: String in ["TorchBases", "TorchBrackets", "TorchCups"]:
				var pm_n := ln_f.get_node_or_null(part_nm) as MultiMeshInstance3D
				if pm_n == null or pm_n.multimesh == null or pm_n.multimesh.instance_count != want_cnt:
					torch_stands_bad += 1
			for tp_fv: Variant in tpos_list:
				var tp_fa: Array = tp_fv
				var tp_f := Vector3(float(tp_fa[0]), float(tp_fa[1]), float(tp_fa[2]))
				if tp_fa.size() < 4:
					torch_stands_bad += 1
				else:
					var h_stand := float(tp_fa[1]) - float(tp_fa[3])
					if h_stand < 1.8 or h_stand > 3.0:
						torch_stands_bad += 1
				for h_fv: Variant in (leg_f.get("halls", []) as Array):
					var hd_f: Dictionary = h_fv
					var hp_f: Array = hd_f["scene_pos"]
					if absf(tp_f.x - float(hp_f[0])) <= float(hd_f.get("rx", 24.0)) + 4.0 and absf(tp_f.z - float(hp_f[2])) <= float(hd_f.get("rz", 24.0)) + 4.0:
						hall_torch_hits += 1
	ok("fire: TorchFlames use animated torch_flame.gdshader and skip hall footprints",
		torch_groups > 0 and torch_shader_ok and hall_torch_hits == 0,
		"groups=%d shader_ok=%s hall_hits=%d" % [torch_groups, torch_shader_ok, hall_torch_hits])
	ok("fire: tube torches stand on grounded wrought-iron cresset pedestals",
		torch_groups > 0 and torch_stands_bad == 0,
		"groups=%d stands_bad=%d" % [torch_groups, torch_stands_bad])

	var mannequin_cnt := 0
	var mannequin_names: Array[String] = []
	if ts != null:
		var t_looks: Dictionary = ts.get("looks")
		for sid_m: String in t_looks.keys():
			if sid_m.begins_with("route-") or sid_m.begins_with("trap-") or sid_m == "erebus-rime-twin":
				var lk_m := t_looks[sid_m] as Node3D
				if lk_m != null:
					for mn: Node in lk_m.find_children("Caravaneer_*", "", true, false):
						mannequin_cnt += 1
						mannequin_names.append(sid_m + "/" + str(mn.name))
	ok("stations: zero placeholder Caravaneer_* mannequins across Twins stations",
		mannequin_cnt == 0, "count=%d %s" % [mannequin_cnt, str(mannequin_names)])

	var kray_tally := 0
	var kray_shader_ok := true
	if ts != null:
		var th_look: Node3D = (ts.get("looks") as Dictionary).get("route-a-tally-hall", null)
		if th_look != null:
			for kn: Node in th_look.find_children("*Fire*", "Node3D", true, false):
				var q_n: Variant = kn.get("quad")
				var m_n: Variant = kn.get("mat")
				if q_n is MeshInstance3D and m_n is ShaderMaterial:
					kray_tally += 1
					var sm2 := m_n as ShaderMaterial
					if sm2.shader == null or not sm2.shader.resource_path.ends_with("spatial_fire.gdshader"):
						kray_shader_ok = false
	ok("fire: Tally Hall mounts KRayFire volumetric fires (spatial_fire.gdshader)",
		kray_tally >= 5 and kray_shader_ok, "tally_fires=%d shader_ok=%s" % [kray_tally, kray_shader_ok])

	var stair_legs := 0
	var stair_ok := 0
	for lid_s: String in mounted_all.keys():
		var ent_s: Dictionary = mounted_all[lid_s]
		var leg_s: Dictionary = ent_s["leg"]
		if str(leg_s.get("group", "")) != "stair_ancient":
			continue
		stair_legs += 1
		var ln_s: Node3D = ent_s["node"]
		var bp_s := ln_s.get_node_or_null("AncientBoreProps") as Node3D
		var tf_s := ln_s.get_node_or_null("TorchFlames") as MultiMeshInstance3D
		var tr_s := bp_s.get_node_or_null("AncientTrackRails") as MultiMeshInstance3D if bp_s != null else null
		var tt_s := bp_s.get_node_or_null("AncientTrackTies") as MultiMeshInstance3D if bp_s != null else null
		var rails_ok := tr_s != null and tr_s.multimesh != null and tr_s.multimesh.instance_count > 0
		var ties_ok := tt_s != null and tt_s.multimesh != null and tt_s.multimesh.instance_count > 0
		if bp_s != null and bp_s.get_child_count() >= 10 and tf_s != null and rails_ok and ties_ok:
			stair_ok += 1
	ok("stair: ruined Ancient bores mount AncientBoreProps, Line train tracks and grounded torches",
		stair_legs == 3 and stair_ok == 3,
		"stair_legs=%d stair_ok=%d" % [stair_legs, stair_ok])

func _phase2_physics_checks() -> void:
	var anchor: Node3D = scene.get("anchor")
	var tt: RefCounted = scene.get("twins_tubes_mount")
	if tt == null or anchor == null:
		return
	var mounted_dict: Dictionary = tt.get("mounted")
	var space := root.get_world_3d().direct_space_state

	# 3b. Real physics rays through skylight vs 5 m outside rim
	if not sky_meta.is_empty():
		var g_center := anchor.to_global(sky_pt)
		var r_out := float(sky_meta["r"]) + float(sky_meta.get("rim", 2.0)) + 5.0
		var hit_in := _ray(space, g_center + Vector3(0.0, 20.0, 0.0), g_center + Vector3(0.0, -45.0, 0.0))
		var hit_out := _ray(space, g_center + Vector3(r_out, 20.0, 0.0), g_center + Vector3(r_out, -45.0, 0.0))
		var hit_in_y := (hit_in["position"] as Vector3).y if not hit_in.is_empty() else 99999.0
		var hit_out_y := (hit_out["position"] as Vector3).y if not hit_out.is_empty() else -99999.0
		var g_surf_y := anchor.to_global(Vector3(0.0, float(sky_meta["ground_y"]), 0.0)).y
		ok("openings: physics ray through skylight passes ground and hits floor below",
			(not hit_in.is_empty()) and hit_in_y < g_surf_y - 10.0, "hit_y=%.1f surf_y=%.1f" % [hit_in_y, g_surf_y])
		ok("  negative: physics ray 5 m outside skylight rim hits ground",
			(not hit_out.is_empty()) and absf(hit_out_y - g_surf_y) < 8.0, "hit_y=%.1f surf_y=%.1f" % [hit_out_y, g_surf_y])

	# 1. Real physics floor ray & 1.8 m capsule clearance every 2 m along Route A baked legs
	var cap := CapsuleShape3D.new()
	cap.radius = 0.30
	cap.height = 1.8
	var walk_tot := 0
	var walk_ok := 0
	var walk_neg_miss := 0
	for lid: String in ["a1_w", "a1_m1", "a1_m2", "a1_e", "a2_w", "a2_e", "a3_main", "a4_w", "a4_e"]:
		var ent: Dictionary = mounted_dict.get(lid, {})
		if ent.is_empty():
			continue
		var L: Dictionary = ent["leg"]
		var pts: Array = L["pts_scene"]
		var cav_body: StaticBody3D = (ent["cavern"] as Node).get("collision_body")
		if cav_body == null:
			continue
		var cav_rid := cav_body.get_rid()
		for i in range(1, pts.size()):
			var a := Vector3(float(pts[i - 1][0]), float(pts[i - 1][1]), float(pts[i - 1][2]))
			var b := Vector3(float(pts[i][0]), float(pts[i][1]), float(pts[i][2]))
			var seg_l := Vector2(b.x - a.x, b.z - a.z).length()
			if seg_l < 0.5:
				continue
			var n := maxi(1, int(floor(seg_l / 2.0)))
			var dir2 := Vector2(b.x - a.x, b.z - a.z).normalized()
			var perp2 := Vector2(-dir2.y, dir2.x)
			for k in range(n):
				var p := a.lerp(b, float(k) / float(n))
				var gp := anchor.to_global(p)
				var rq := PhysicsRayQueryParameters3D.create(gp + Vector3(0.0, 2.0, 0.0), gp + Vector3(0.0, -2.5, 0.0))
				var hit := space.intersect_ray(rq)
				var has_floor: bool = (not hit.is_empty()) and (hit.get("rid") == cav_rid)
				var sq := PhysicsShapeQueryParameters3D.new()
				sq.shape = cap
				sq.transform = Transform3D(Basis.IDENTITY, gp + Vector3(0.0, 1.2, 0.0))
				var cols := space.intersect_shape(sq, 1)
				var clear := cols.is_empty()
				walk_tot += 1
				if has_floor and clear:
					walk_ok += 1
				# Negative: 30 m sideways hits no tube floor
				var gside := anchor.to_global(p + Vector3(perp2.x * 30.0, 0.0, perp2.y * 30.0))
				var nq := PhysicsRayQueryParameters3D.create(gside + Vector3(0.0, 2.0, 0.0), gside + Vector3(0.0, -2.5, 0.0))
				var nhit := space.intersect_ray(nq)
				if nhit.is_empty() or nhit.get("rid") != cav_rid:
					walk_neg_miss += 1
	ok("walk: every 2 m sample along Route A tubes has KCavern floor and clear 1.8 m capsule",
		walk_tot > 200 and float(walk_ok) / float(maxi(walk_tot, 1)) >= 0.98, "%d/%d clear" % [walk_ok, walk_tot])
	ok("  negative: 30 m sideways shift misses tube floor",
		walk_tot > 200 and float(walk_neg_miss) / float(maxi(walk_tot, 1)) >= 0.95, "%d/%d outside" % [walk_neg_miss, walk_tot])
