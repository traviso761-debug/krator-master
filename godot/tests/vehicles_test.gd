# Automated Verification Suite for Krator Objects & Vehicles (`godot/tests/vehicles_test.gd`).
# Covers all 10 Krator Object collections (624 classes, 753 prototypes), A-Z KratorObjectsNav,
# Gallery integration, and 3D Inspector staging.
# Run headless:
#   godot --headless --path godot --script res://tests/vehicles_test.gd
extends SceneTree

const LoaderScript := preload("res://krator/vehicles_loader.gd")
const ObjectsNav := preload("res://krator/krator_objects_nav.gd")

const REQUIRED_COLLECTIONS := [
	"ringsea",
	"port-ships",
	"mechs",
	"extraplanar",
	"motor-vehicles",
	"carts-sleds",
	"fauna",
	"resources",
	"plants",
	"catalog-props",
]

var fails := 0
var _frame := 0
var _loader: LoaderScript = null


func ok(name: String, pass_: bool, detail: String = "") -> void:
	if not pass_:
		fails += 1
	print(("PASS  " if pass_ else "FAIL  ") + name + ("  (" + detail + ")" if detail != "" else ""))


func _initialize() -> void:
	_check_manifest_and_loader()
	_check_objects_nav_alphabetical()


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame == 1:
		_check_gallery_integration()
		return false
	if _frame == 2:
		_check_inspector_scene()
		return false
	_loader = null
	print("%s: %d failed" % ["FAIL" if fails > 0 else "PASS", fails])
	quit(1 if fails > 0 else 0)
	return true


func _check_manifest_and_loader() -> void:
	_loader = LoaderScript.new("res://data/vehicles")
	var mf: Dictionary = _loader.manifest
	var cols: Dictionary = mf.get("collections", {})

	var missing_cols := PackedStringArray()
	for req in REQUIRED_COLLECTIONS:
		if not cols.has(req):
			missing_cols.append(req)
		else:
			var glb := "res://data/vehicles/%s.glb" % req
			var jsn := "res://data/vehicles/%s.glb.json" % req
			if not FileAccess.file_exists(glb) or not FileAccess.file_exists(jsn) or KratorGalleryNav.is_lfs_pointer(glb):
				missing_cols.append(req + "(missing-glb)")

	var tot_pieces := int(mf.get("totalPieces", 0))
	var tot_protos := int(mf.get("totalPrototypes", 0))
	ok("vehicles-manifest.json has all 10 Krator Object collections and >= 620 classes / >= 750 prototypes",
		missing_cols.is_empty() and tot_pieces >= 620 and tot_protos >= 750,
		"collections=%d, classes=%d, protos=%d, missing=%s" % [cols.size(), tot_pieces, tot_protos, str(missing_cols)])

	var loaded_n := _loader.ensure_all()
	ok("KratorVehiclesLoader loads all 10 collections cleanly",
		loaded_n == REQUIRED_COLLECTIONS.size(),
		"loaded=%d/%d" % [loaded_n, REQUIRED_COLLECTIONS.size()])

	var missing_protos := PackedStringArray()
	var lib_mat_cnt := 0
	var cutout_mat_cnt := 0
	var glass_foam_cnt := 0
	var null_tex_errors := PackedStringArray()

	for req in REQUIRED_COLLECTIONS:
		var cinfo: Dictionary = cols.get(req, {})
		var pmap: Dictionary = cinfo.get("pieces", {})
		for pkey_v in pmap:
			var pkey := str(pkey_v)
			var pd: Dictionary = pmap[pkey]
			var nvars := mini(4, maxi(1, int(pd.get("variants", 1))))
			for vi in nvars:
				var P := _loader.get_proto(req, pkey, vi)
				if P.is_empty() or (P.get("surfaces", []) as Array).is_empty():
					missing_protos.append("%s:%s#%d" % [req, pkey, vi])
					continue
				for s_v in (P["surfaces"] as Array):
					var sd: Dictionary = s_v
					var m: Material = sd.get("material", null)
					if m is ShaderMaterial:
						var sm := m as ShaderMaterial
						if KratorKmat.is_lib(sm.shader):
							lib_mat_cnt += 1
						if sm.shader == KratorKmat.LIB_CUTOUT:
							cutout_mat_cnt += 1
						if sm.get_shader_parameter("has_albedo") == true and sm.get_shader_parameter("albedo_tex") == null:
							null_tex_errors.append("%s:%s(%s)" % [req, pkey, str(sd.get("fam", ""))])
					elif m is StandardMaterial3D:
						glass_foam_cnt += 1

	ok("zero missing prototypes across all 624 Krator Object classes & variants",
		missing_protos.is_empty(),
		"checked_protos=%d, missing=%s" % [_loader.protos.size(), str(missing_protos)])

	ok("all surfaces upgraded to KratorKmat library/cutout shaders or glass/foam materials with valid textures",
		lib_mat_cnt > 1200 and cutout_mat_cnt >= 20 and null_tex_errors.is_empty(),
		"lib_surfaces=%d, cutouts=%d, glass_foam=%d, null_tex=%s" % [lib_mat_cnt, cutout_mat_cnt, glass_foam_cnt, str(null_tex_errors)])


func _check_objects_nav_alphabetical() -> void:
	var nav_mf: Dictionary = ObjectsNav.load_manifest()
	var nav_cols: Array = nav_mf.get("collections", [])
	var col_order_ok := (nav_cols.size() == REQUIRED_COLLECTIONS.size())
	var item_order_ok := true
	var col_names := PackedStringArray()
	var prev_cn := ""

	for c_v in nav_cols:
		var c: Dictionary = c_v
		var cname := str(c.get("name", ""))
		col_names.append(cname)
		var cn_key := ObjectsNav._strip_article(cname)
		if prev_cn != "" and cn_key < prev_cn:
			col_order_ok = false
		prev_cn = cn_key

		var prev_in := ""
		for it_v in (c.get("items", []) as Array):
			var it: Dictionary = it_v
			var in_key := ObjectsNav._strip_article(str(it.get("name", it.get("key", ""))))
			if prev_in != "" and in_key < prev_in:
				item_order_ok = false
			prev_in = in_key

	ok("KratorObjectsNav sorts all 10 collections and all 624 nested objects strictly A -> Z",
		col_order_ok and item_order_ok and int(nav_mf.get("ready_collection_count", 0)) == 10,
		"first='%s', last='%s', objs=%d" % [
			col_names[0] if not col_names.is_empty() else "",
			col_names[col_names.size() - 1] if not col_names.is_empty() else "",
			int(nav_mf.get("object_count", 0))
		])


func _check_gallery_integration() -> void:
	var sec_title := ""
	for s in KratorGalleryNav.SECTIONS:
		if str((s as Dictionary).get("key", "")) == "vehicle":
			sec_title = str((s as Dictionary).get("title", ""))
			break
	var entries := KratorGalleryNav.discover_entries()
	var veh_ids := PackedStringArray()
	var all_ready := true
	for e_v in entries:
		var e: Dictionary = e_v
		if str(e.get("section", "")) == "vehicle":
			veh_ids.append(str(e.get("id", "")))
			if not bool(e.get("ready", false)):
				all_ready = false

	ok("KratorGalleryNav exposes 'Krator Objects' section, vehicle:inspector, the settlement builder, and all 10 collection cards ready",
		sec_title == "Krator Objects" and veh_ids.has("vehicle:inspector") and veh_ids.has("vehicle:settlement-builder") and veh_ids.size() == 12 and all_ready,
		"title='%s', count=%d, all_ready=%s" % [sec_title, veh_ids.size(), str(all_ready)])

	var g_packed := load("res://gallery.tscn") as PackedScene
	var g_inst := g_packed.instantiate()
	root.add_child(g_inst)

	var found_nav_btn := false
	var found_insp_btn := false
	var stack: Array[Node] = [g_inst]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Button:
			var t := (n as Button).text
			if t.contains("Krator Objects (10)"):
				found_nav_btn = true
			if t.contains("Objects Inspector"):
				found_insp_btn = true
		for ch in n.get_children():
			stack.append(ch)

	g_inst.call("toggle_objects_nav", true)
	var nav_menu := g_inst.find_child("KratorObjectsNavMenu", true, false) as Control
	var list_box := g_inst.find_child("ObjectCollectionsContainer", true, false)
	var group_cards := list_box.get_child_count() if list_box != null else 0

	ok("Gallery top header displays 'Krator Objects (10) ▾' + 'Objects Inspector →' and opens 10-group A-Z nav overlay",
		found_nav_btn and found_insp_btn and nav_menu != null and nav_menu.visible and group_cards == 10,
		"nav_btn=%s, insp_btn=%s, menu_vis=%s, groups=%d" % [
			str(found_nav_btn), str(found_insp_btn),
			str(nav_menu != null and nav_menu.visible), group_cards
		])
	g_inst.free()


func _check_inspector_scene() -> void:
	var v_packed := load("res://vehicles_inspector.tscn") as PackedScene
	var v_inst := v_packed.instantiate()
	root.add_child(v_inst)

	var ringsea_units: int = (v_inst.get("placed_units") as Array).size()
	var water_node := v_inst.find_child("Water", true, false) as Node3D
	var quay_node := v_inst.find_child("HarborHeadQuay", true, false)
	var pier_node := v_inst.find_child("FingerPier", true, false)
	var plank_node := v_inst.find_child("Gangplank", true, false)
	ok("vehicles_inspector spawns Ring Sea Harbor Basin at y=0 with walkable quay, finger piers & gangplanks",
		ringsea_units >= 50 and water_node != null and is_equal_approx(water_node.position.y, 0.0) and quay_node != null and pier_node != null and plank_node != null,
		"units=%d, water_y=%.2f" % [ringsea_units, water_node.position.y if water_node != null else -999.0])

	v_inst.call("_toggle_drawer", true)
	var drawer_menu := v_inst.find_child("KratorObjectsNavMenu", true, false) as Control
	ok("vehicles_inspector toggles KratorObjectsNavMenu drawer cleanly via O/B",
		drawer_menu != null and drawer_menu.visible)
	v_inst.call("_toggle_drawer", false)

	v_inst.call("_select_collection", "mechs")
	var mech_units: int = (v_inst.get("placed_units") as Array).size()
	var pg_floor := v_inst.find_child("ProvingGroundFloor", true, false)
	ok("vehicles_inspector switches cleanly to Mechs & War-Walkers proving ground",
		mech_units == 31 and pg_floor != null,
		"mechs=%d" % mech_units)

	v_inst.call("_select_collection", "fauna")
	var fauna_units: int = (v_inst.get("placed_units") as Array).size()
	v_inst.call("_select_collection", "resources")
	var res_units: int = (v_inst.get("placed_units") as Array).size()
	v_inst.call("_select_collection", "plants")
	var plant_units: int = (v_inst.get("placed_units") as Array).size()
	v_inst.call("_select_collection", "catalog-props")
	var prop_units: int = (v_inst.get("placed_units") as Array).size()

	ok("vehicles_inspector stages Fauna (>=209), Resources (29), Master Plants (48) & Catalog Props (>=454) cleanly",
		fauna_units >= 209 and res_units == 29 and plant_units == 48 and prop_units >= 454,
		"fauna=%d, resources=%d, plants=%d, catalog_props=%d" % [fauna_units, res_units, plant_units, prop_units])

	v_inst.free()
