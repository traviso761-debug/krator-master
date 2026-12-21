extends SceneTree
## Negative-paired open-world mount test for Full Canonical Kirstabal (`sl758m2396`, `res://xanadu/xa_kirstabal_mount.gd`).
## Run headless on the auto GPU lane:
##   python tools/harness.py lock --desc "gemini gemini/lower-lake: Kirstabal mount test" --lane auto --stall 90 -- <godot> --headless --path godot --script res://tests/xanadu_kirstabal_mount_test.gd -- --drawn

const LAKE_LEVEL := -780.48

var scene: Node3D = null
var region: RefCounted = null
var km: RefCounted = null
var passes := 0
var fails := 0
var frame := 0
var phase := 0
var wait := 0
var orig_drop_r := 14000.0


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


func _process(_dt: float) -> bool:
	frame += 1
	if region == null:
		region = scene.get("region")
		km = scene.get("kirstabal_mount")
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
		print("xanadu_kirstabal_mount_test: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _phase_setup() -> void:
	ok("kirstabal_mount created in drawn mode", km != null)
	if km == null:
		phase = 3
		return
	var laid: Dictionary = km.get("laid")
	var counts: Dictionary = laid.get("counts", {})
	var bldg_lots: Array = laid.get("lots", []) as Array
	var ll_lots: Array = laid.get("ll_lots", []) as Array
	var garden_lots: Array = laid.get("garden_lots", []) as Array
	var miss: Array = counts.get("missing", []) as Array
	ok("Kirstabal lots == 698 (592 base + 106 ll) and garden tiles == 1011, missing == 0",
		bldg_lots.size() == 592 and ll_lots.size() == 106 and garden_lots.size() == 1011 and miss.is_empty(),
		"lots=%d ll=%d gardens=%d missing=%d" % [bldg_lots.size(), ll_lots.size(), garden_lots.size(), miss.size()])
	ok("unmounted beyond mount_r at start", km.get("node") == null)

	var pois: Array = scene.call("site_pois")
	var k_poi := _has_view(pois, "Town · Kirstabal")
	ok("view entry 'Town · Kirstabal' listed", not k_poi.is_empty(), str(k_poi))
	var saved_km := km
	scene.set("kirstabal_mount", null)
	var pois_off: Array = scene.call("site_pois")
	scene.set("kirstabal_mount", saved_km)
	ok("negative: 'Town · Kirstabal' absent when kirstabal_mount is null", _has_view(pois_off, "Town · Kirstabal").is_empty())

	var lod_mi: MeshInstance3D = km.get("lod_mi")
	ok("horizon LOD shell kirstabal_lod.glb loaded and visible before mount", lod_mi != null and lod_mi.visible)

	var cut: Dictionary = km.get("cut_record")
	ok("cut_record uses c0=0, c1=440 and level=-780.48",
		is_equal_approx(float(cut.get("c0", -1.0)), 0.0) and is_equal_approx(float(cut.get("c1", -1.0)), 440.0) and is_equal_approx(float(cut.get("level", 0.0)), LAKE_LEVEL))

	var flora: Object = scene.get("flora")
	if flora != null:
		km.call("keep_plants", flora)
		var gc3: Vector3 = (km.get("xf") as Transform3D) * Vector3(0.0, 0.0, 440.0)
		var gc2 := Vector2(gc3.x, gc3.z)
		var trs: Array = flora.get("towns_r")
		var hit_rel := false
		for t_v: Variant in trs:
			var t: Array = t_v
			if Vector2(float(t[0]), float(t[1])).distance_to(gc2) < 20.0 and float(t[2]) >= 650.0:
				hit_rel = true
				break
		ok("flora.towns_r relocated to Kirstabal centre (0, 440) (core_r >= 650)", hit_rel)
		ok("keep_bins > 0", int((km.get("stats") as Dictionary).get("keep_bins", 0)) > 0, "keep_bins=%d" % int((km.get("stats") as Dictionary).get("keep_bins", 0)))

	orig_drop_r = float(km.get("drop_r"))
	km.set("drop_r", 1e9)
	km.call("mount_now")
	km.call("update_lod", km.call("centre_global"), 1.0, true)


func _phase_mount() -> void:
	var nd: Node3D = km.get("node")
	ok("KirstabalTown mounted", nd != null and is_instance_valid(nd))
	if nd == null:
		phase = 3
		return
	var st: Dictionary = km.get("stats")
	var tst: Dictionary = st.get("town", {}) as Dictionary
	ok("0 massing lots (buildings + ll + gardens)", int(tst.get("massing_lots", -1)) == 0 and int(tst.get("garden_massing_lots", -1)) == 0,
		"massing=%d ll_massing=%d garden_massing=%d" % [int(tst.get("massing_lots", -1)), int(tst.get("ll_massing_lots", -1)), int(tst.get("garden_massing_lots", -1))])
	ok("hollow and furnished lots built", int(tst.get("hollow_lots", 0)) > 0 and int(tst.get("furniture_pieces", 0)) > 0,
		"hollow=%d pieces=%d" % [int(tst.get("hollow_lots", 0)), int(tst.get("furniture_pieces", 0))])
	ok("outer moat ribbon built", int(tst.get("moats", 0)) >= 1, "moats=%d" % int(tst.get("moats", 0)))
	ok("moored boats >= 8", int(tst.get("boats_placed", 0)) >= 8, "boats_placed=%d" % int(tst.get("boats_placed", 0)))
	ok("monastery podium colliders >= 2", int(tst.get("podium_colliders", 0)) >= 2, "podium_colliders=%d" % int(tst.get("podium_colliders", 0)))
	ok("3 LocalBoatFleet boats animated", int(st.get("boats", 0)) == 3 and nd.get_node_or_null("KirstabalHarbourFleet") != null)
	var fleet: Node3D = nd.get_node_or_null("KirstabalHarbourFleet") as Node3D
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
	var lod_mi: MeshInstance3D = km.get("lod_mi")
	ok("horizon LOD shell hidden when KirstabalTown mounted", lod_mi != null and not lod_mi.visible)

	km.set("drop_r", orig_drop_r)
	var far_cam: Vector3 = (km.call("centre_global") as Vector3) + Vector3(0.0, 0.0, orig_drop_r + 500.0)
	km.call("update", far_cam)
	km.call("update_lod", far_cam, 1.0, true)


func _phase_drop() -> void:
	ok("KirstabalTown drops past drop_r", km.get("node") == null and int((km.get("stats") as Dictionary).get("dropped", 0)) >= 1)
	var lod_mi: MeshInstance3D = km.get("lod_mi")
	ok("horizon LOD shell re-shown after drop", lod_mi != null and lod_mi.visible)
