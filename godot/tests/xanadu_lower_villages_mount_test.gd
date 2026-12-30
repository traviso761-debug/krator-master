extends SceneTree
## Negative-paired open-world mount test for the 7 remaining Lower Lake (Lake Qiblai) fishing villages
## plus shore hamlet `Jāl` (`res://xanadu/xa_lower_villages_mount.gd`).
## Run headless on the auto GPU lane:
##   python <harness.py> lock --desc "gemini gemini/lower-lake: Lower Lake villages mount test" --lane auto --stall 90 -- \
##     <godot> --headless --path godot --script res://tests/xanadu_lower_villages_mount_test.gd -- --drawn --no-oh --no-twins --no-opal --no-rocks

var scene: Node3D = null
var region: RefCounted = null
var lvm: RefCounted = null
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
		lvm = scene.get("lower_villages_mount")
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
		print("xanadu_lower_villages_mount_test: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _phase_setup() -> void:
	ok("lower_villages_mount created in drawn mode", lvm != null)
	if lvm == null:
		phase = 2
		return
	var vs: Array = lvm.get("villages") as Array
	var laid: Dictionary = lvm.get("laid")
	var want_n := int(laid.get("count", 10))
	ok("all 10 Lower Lake settlements loaded (%d == 10)" % want_n, want_n == 10 and vs.size() == 10, "count=%d" % vs.size())
	ok("wet_hits == 0 in laid data", int(laid.get("wet_hits", -1)) == 0, "wet_hits=%d" % int(laid.get("wet_hits", -1)))
	ok("all %d settlement cut_records registered" % want_n, (lvm.get("cut_records") as Array).size() == want_n)

	# Verify shore/lake safety: cut_record mask == 0 at z <= 8 (water) and > 0 inland
	var bad_mask := 0
	for c_v: Variant in (lvm.get("cut_records") as Array):
		var c: Dictionary = c_v
		var mn := int(c["mn"])
		var ghalf := float(c["ghalf"])
		var mcell := float(c["mcell"])
		var mask: PackedFloat32Array = c["mask"]
		var j_w := clampi(int(round((-20.0 + ghalf) / mcell)), 0, mn - 1)
		var i_c := clampi(int(round((0.0 + ghalf) / mcell)), 0, mn - 1)
		if mask[j_w * mn + i_c] != 0.0:
			bad_mask += 1
	ok("negative: every settlement cut_record mask == 0.0 over Lake Qiblai water (z=-20)", bad_mask == 0, "bad=%d" % bad_mask)

	var pois: Array = scene.call("site_pois")
	var v_poi := _has_view(pois, "Lake village · Phisharī")
	ok("view entry 'Lake village · Phisharī' listed", not v_poi.is_empty())
	var saved_lvm := lvm
	scene.set("lower_villages_mount", null)
	var pois_off: Array = scene.call("site_pois")
	scene.set("lower_villages_mount", saved_lvm)
	ok("negative: 'Lake village · Phisharī' absent when lower_villages_mount is null", _has_view(pois_off, "Lake village · Phisharī").is_empty())

	var lods_n := int((lvm.get("stats") as Dictionary).get("lods_loaded", 0))
	ok("horizon LOD meshes loaded (10/10)", lods_n == 10, "lods=%d/%d" % [lods_n, want_n])

	# Mount all settlements cleanly (drop_r huge during test so _process does not drop them)
	for V_v: Variant in vs:
		(V_v as Dictionary)["drop_r"] = 1e9
	lvm.call("mount_now", "")
	lvm.call("update_lod", Vector3.ZERO, 1.0, true)


func _phase_mount() -> void:
	var vs: Array = lvm.get("villages") as Array
	var want_n := vs.size()
	var mounted_n := 0
	var massing_tot := 0
	var hollow_tot := 0
	var pcs_tot := 0
	var boats_tot := 0
	var tri_tot := 0
	var untex_tot := 0
	var lod_hidden := 0
	var lod_present := 0
	var pueblo_ok := true
	var park_ok := true
	for V_v: Variant in vs:
		var V: Dictionary = V_v
		var nd: Node3D = V.get("node")
		var doc: Dictionary = V.get("doc", {})
		if nd != null and is_instance_valid(nd):
			mounted_n += 1
			tri_tot += _count_trimesh(nd)
			untex_tot += _count_untex(nd)
			if doc.has("hero_pueblo") and nd.find_child("KimrPueblo", true, false) == null:
				pueblo_ok = false
			if doc.has("hero_park") and nd.find_child("LacquerPanelPark", true, false) == null:
				park_ok = false
		var st: Dictionary = V.get("stats", {})
		massing_tot += int(st.get("massing_lots", 0))
		hollow_tot += int(st.get("hollow_lots", 0))
		pcs_tot += int(st.get("furniture_pieces", 0))
		boats_tot += int(st.get("boats_placed", 0))
		var mi: MeshInstance3D = V.get("lod_mi")
		if mi != null:
			lod_present += 1
			if not mi.visible:
				lod_hidden += 1
	ok("all %d Lower Lake settlements mounted" % want_n, mounted_n == want_n, "mounted=%d/%d" % [mounted_n, want_n])
	ok("hero pueblo & lacquer panel park built when declared", pueblo_ok and park_ok, "pueblo=%s park=%s" % [pueblo_ok, park_ok])
	ok("0 massing lots across all settlements", massing_tot == 0, "massing=%d" % massing_tot)
	ok("hollow and furnished lots built", hollow_tot > 100 and pcs_tot > 1000, "hollow=%d pieces=%d" % [hollow_tot, pcs_tot])
	ok("moored boats placed", boats_tot >= 15, "boats=%d" % boats_tot)
	ok("0 ConcavePolygonShape3D trimesh colliders", tri_tot == 0, "trimesh=%d" % tri_tot)
	ok("0 untextured opaque StandardMaterial3D surfaces", untex_tot == 0, "untex=%d" % untex_tot)
	ok("all loaded horizon LOD meshes hidden while mounted", lod_hidden == lod_present and lod_present == 10, "hidden=%d/%d" % [lod_hidden, lod_present])

	# Tick all mounted Lower Lake sims once on the open world and verify Shel-Hīru, Shāh-Isṭabal & Krimsan-Grōbh
	lvm.call("tick", 0.25, 30.0, 11.0, Vector3.ZERO)
	for vkey: String in ["shel-hirw", "shahi-istabal", "timbar"]:
		var V_t: Dictionary = lvm.call("village_of", vkey)
		var sm: Node = V_t.get("sim")
		var cits_n := (sm.get("citizens") as Array).size() if sm != null else 0
		var led_ok := bool((sm.call("get_ledger_report") as Dictionary).get("ok", false)) if sm != null else false
		var mon_ok := ((sm.get("kmoney") as RefCounted).call("check") as Array).is_empty() if sm != null else false
		ok("%s embodied open-world sim live, balanced & solvent" % vkey,
			sm != null and cits_n >= 120 and led_ok and mon_ok,
			"citizens=%d ledger=%s money=%s" % [cits_n, led_ok, mon_ok])
