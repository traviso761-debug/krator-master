extends SceneTree
## Negative-paired open-world mount test for Full Canonical The Landing (`slanding001`, `res://xanadu/xa_landing_mount.gd`).
## Run headless on the auto GPU lane:
##   python tools/harness.py lock --desc "gemini gemini/lower-lake: Landing mount test" --lane auto --stall 90 -- <godot> --headless --path godot --script res://tests/xanadu_landing_mount_test.gd -- --drawn --no-flora --no-grass
## (without the last two, xa_flora's plant worker races mount_now in the headless renderer, which can crash)

const LAKE_LEVEL := -780.48

var scene: Node3D = null
var region: RefCounted = null
var lm: RefCounted = null
var passes := 0
var fails := 0
var frame := 0
var phase := 0
var wait := 0
var orig_drop_r := 13000.0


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


func _count_trimesh(nd: Node) -> int:
	var c := 0
	for ch in nd.find_children("*", "CollisionShape3D", true, false):
		if (ch as CollisionShape3D).shape is ConcavePolygonShape3D:
			c += 1
	return c


func _is_untex(m: Material) -> bool:
	if not (m is StandardMaterial3D):
		return false
	var sm := m as StandardMaterial3D
	return sm.albedo_texture == null and not sm.emission_enabled and sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not sm.vertex_color_use_as_albedo


func _count_untex(nd: Node) -> int:
	var bad := 0
	for ch in nd.find_children("*", "MeshInstance3D", true, false):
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


func _has_view(pois: Array, want_label: String) -> Dictionary:
	for pv_v: Variant in pois:
		var pv: Dictionary = pv_v
		if str(pv.get("label", "")) == want_label:
			return pv
	return {}


func _mask_at(cut: Dictionary, lx: float, lz: float) -> float:
	var c0 := float(cut["c0"])
	var c1 := float(cut["c1"])
	var ghalf := float(cut["ghalf"])
	var mcell := float(cut["mcell"])
	var mn := int(cut["mn"])
	var mask: PackedFloat32Array = cut["mask"]
	var i := clampi(int(round(((lx - c0) + ghalf) / mcell)), 0, mn - 1)
	var j := clampi(int(round(((lz - c1) + ghalf) / mcell)), 0, mn - 1)
	return mask[j * mn + i]


func _process(_dt: float) -> bool:
	frame += 1
	if region == null:
		region = scene.get("region")
		lm = scene.get("landing_mount")
		if region == null:
			return false
		scene.set("_hold_all_towns", true)
	if frame > 25000:
		print("FAIL timed out in phase %d" % phase)
		quit(1)
		return true
	if phase == 0 and frame == 4:
		_phase_setup()
		phase = 1
	elif phase == 1:
		wait += 1
		if wait == 3:
			_phase_mount()
			phase = 2
	elif phase == 2:
		_phase_drop()
		phase = 3
	elif phase == 3:
		print("xanadu_landing_mount_test: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _phase_setup() -> void:
	ok("landing_mount created in drawn mode", lm != null)
	if lm == null:
		phase = 3
		return
	var laid: Dictionary = lm.get("laid")
	var counts: Dictionary = laid.get("counts", {})
	var bldg_lots: Array = laid.get("lots", []) as Array
	var ll_lots: Array = laid.get("ll_lots", []) as Array
	var miss: Array = counts.get("missing", []) as Array
	var has_customs := false
	for L_v: Variant in ll_lots:
		if str((L_v as Dictionary).get("key", "")) == "xa_customs_house":
			has_customs = true
			break
	ok("Landing lots == 145 base + 5 ll (including xa_customs_house), qiblai_hits == 0, wet_hits == 0, missing == 0",
		bldg_lots.size() == 145 and ll_lots.size() == 5 and has_customs and int(counts.get("qiblai_hits", -1)) == 0 and int(counts.get("wet_hits", -1)) == 0 and miss.is_empty(),
		"lots=%d ll=%d customs=%s qb_hits=%d wet=%d missing=%d" % [bldg_lots.size(), ll_lots.size(), str(has_customs), int(counts.get("qiblai_hits", -1)), int(counts.get("wet_hits", -1)), miss.size()])
	ok("unmounted beyond mount_r at start", lm.get("node") == null)

	var pois: Array = scene.call("site_pois")
	var l_poi := _has_view(pois, "Town · The Landing")
	ok("view entry 'Town · The Landing' listed", not l_poi.is_empty(), str(l_poi))
	var saved_lm := lm
	scene.set("landing_mount", null)
	var pois_off: Array = scene.call("site_pois")
	scene.set("landing_mount", saved_lm)
	ok("negative: 'Town · The Landing' absent when landing_mount is null", _has_view(pois_off, "Town · The Landing").is_empty())

	var lod_mi: MeshInstance3D = lm.get("lod_mi")
	ok("horizon LOD shell landing_lod.glb loaded and visible before mount", lod_mi != null and lod_mi.visible)

	# Verify cut_record strictly masks out Qiblai's NE corner & interior
	var cut: Dictionary = lm.get("cut_record")
	var m_ne := _mask_at(cut, 20.3, 74.2)
	var m_in1 := _mask_at(cut, -200.0, 400.0)
	var m_in2 := _mask_at(cut, -500.0, 500.0)
	var m_north := _mask_at(cut, -200.0, -150.0)
	ok("cut_record mask == 0 at Qiblai NE corner (20.3, 74.2) and interior, > 0 on north bank",
		m_ne == 0.0 and m_in1 == 0.0 and m_in2 == 0.0 and m_north > 0.5,
		"ne=%.3f in1=%.3f in2=%.3f north=%.3f" % [m_ne, m_in1, m_in2, m_north])

	# Verify 2 stone piers + lighthouses present
	var pier_runs := 0
	var pier_lights := 0
	for L_v: Variant in bldg_lots:
		var L: Dictionary = L_v
		if str(L.get("kind", "")) == "mole":
			pier_runs += 1
		elif str(L.get("kind", "")) == "lighthouse":
			pier_lights += 1
	ok("two stone piers with 2 lighthouses present", pier_runs >= 10 and pier_lights == 2, "runs=%d lights=%d" % [pier_runs, pier_lights])

	orig_drop_r = float(lm.get("drop_r"))
	lm.set("drop_r", 1e9)
	lm.call("mount_now")
	lm.call("update_lod", lm.call("centre_global"), 1.0, true)


func _phase_mount() -> void:
	var nd: Node3D = lm.get("node")
	ok("LandingTown mounted", nd != null and is_instance_valid(nd))
	if nd == null:
		phase = 3
		return
	var st: Dictionary = lm.get("stats")
	var tst: Dictionary = st.get("town", {}) as Dictionary
	ok("0 massing lots (buildings + ll)", int(tst.get("massing_lots", -1)) == 0 and int(tst.get("ll_massing_lots", -1)) == 0,
		"massing=%d ll_massing=%d" % [int(tst.get("massing_lots", -1)), int(tst.get("ll_massing_lots", -1))])
	ok("hollow and furnished lots built", int(tst.get("hollow_lots", 0)) > 0 and int(tst.get("furniture_pieces", 0)) > 0,
		"hollow=%d pieces=%d" % [int(tst.get("hollow_lots", 0)), int(tst.get("furniture_pieces", 0))])
	ok("5 moored boats placed", int(tst.get("boats_placed", 0)) == 5, "boats_placed=%d" % int(tst.get("boats_placed", 0)))
	ok("3 LocalBoatFleet boats animated", int(st.get("boats", 0)) == 3 and nd.get_node_or_null("LandingHarbourFleet") != null)
	var fleet: Node3D = nd.get_node_or_null("LandingHarbourFleet") as Node3D
	if fleet != null:
		var boats: Array = fleet.get("boats") as Array
		var p0 := ((boats[0] as Dictionary)["body"] as AnimatableBody3D).transform.origin
		fleet.call("step", 2.0)
		var p1 := ((boats[0] as Dictionary)["body"] as AnimatableBody3D).transform.origin
		ok("LocalBoatFleet moves boat along spline in local frame", p0.distance_to(p1) > 1.0, "moved=%.2f m" % p0.distance_to(p1))
	var n_tri := _count_trimesh(nd)
	ok("0 ConcavePolygonShape3D trimesh colliders", n_tri == 0, "trimesh=%d" % n_tri)
	var n_untex := _count_untex(nd)
	ok("0 untextured opaque StandardMaterial3D surfaces", n_untex == 0, "untex=%d" % n_untex)
	var lod_mi: MeshInstance3D = lm.get("lod_mi")
	ok("horizon LOD shell hidden when LandingTown mounted", lod_mi != null and not lod_mi.visible)

	lm.set("drop_r", orig_drop_r)
	var far_cam: Vector3 = (lm.call("centre_global") as Vector3) + Vector3(0.0, 0.0, orig_drop_r + 500.0)
	lm.call("update", far_cam)
	lm.call("update_lod", far_cam, 1.0, true)


func _phase_drop() -> void:
	ok("LandingTown drops past drop_r", lm.get("node") == null and int((lm.get("stats") as Dictionary).get("dropped", 0)) >= 1)
	var lod_mi: MeshInstance3D = lm.get("lod_mi")
	ok("horizon LOD shell re-shown after drop", lod_mi != null and lod_mi.visible)
