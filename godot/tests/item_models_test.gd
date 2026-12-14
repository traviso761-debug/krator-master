extends SceneTree
## The item models drawn in GDScript (krator/items/kitem_models.gd) and their inventory thumbnails (item_thumbs.gd),
## headless:   <godot> --headless --path godot --script res://tests/item_models_test.gd
## Each id resolves to a model (so the thumbnail is drawn from it, not left the grey tile), on the ground at min y = 0,
## its origin at its footprint's middle, of a plausible size, wound clockwise; every item has an inventory picture (its
## own model, or a baked one for the hosts' model-less goods: _check_pictures); negatives must fail. Windowed, with
## -- --out=<folder>, it also draws the thumbnails through KItemThumbs and saves them (the GPU check).
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
const KItemModels := preload("res://krator/items/kitem_models.gd")
const KItemGaps := preload("res://krator/items/kitem_gaps.gd")
const KItems := preload("res://krator/items/kitems.gd")
## id ->[smallest, largest] longest side, metres
const SIZES := {"white_belt": [0.25, 0.55], "bandage": [0.12, 0.45], "ration": [0.15, 0.3]}
var fails := 0
var passes := 0
var out_dir := ""
var thumbs: Node = null
var f := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if raw.begins_with("--out="):
			out_dir = raw.trim_prefix("--out=").trim_prefix("\"").trim_suffix("\"")
	for id: String in SIZES:
		ok("%s: KItemThumbs has a model for it (not the placeholder tile)" % id, KItemThumbs.has_model(id))
		var m := KItemThumbs.model(id)
		ok("%s: the model builds" % id, m != null)
		if m == null:
			continue
		var b := KAncientLauncher.bounds(m)
		var longest := maxf(b.size.x, maxf(b.size.y, b.size.z))
		var sz: Array = SIZES[id]
		ok("%s: rests at min y = 0 within 1 mm" % id, absf(b.position.y) <= 0.001, "%.5f" % b.position.y)
		ok("%s: origin at the footprint's middle" % id, absf(b.get_center().x) < 0.002 and absf(b.get_center().z) < 0.002, str(b.get_center()))
		ok("%s: %.2f-%.2f m across" % [id, sz[0], sz[1]], longest >= float(sz[0]) and longest <= float(sz[1]), str(b.size))
		var t := KAncientLauncher.triangles(m)
		ok("%s: 300-8000 triangles" % id, t >= 300 and t <= 8000, str(t))
		ok("%s: winding clockwise" % id, KAncientLauncher.check_winding(m) == 0, str(KAncientLauncher.check_winding(m)))
		ok("%s: textured from the library" % id, _textured(m))
		m.free()
	# negatives
	ok("NEG an id with no model and no glb has none", not KItemThumbs.has_model("no_such_item_xyz") and KItemThumbs.model("no_such_item_xyz") == null)
	ok("NEG KItemModels builds nothing for an id it does not draw", KItemModels.build("bread") == null and not KItemModels.has("bread"))
	var sunk := KItemModels.build("ration")
	(sunk.get_child(0) as Node3D).position.y -= 0.01
	ok("NEG a model sunk 1 cm fails the ground check", absf(KAncientLauncher.bounds(sunk).position.y) > 0.001)
	sunk.free()
	_check_pictures()
	if out_dir == "" or DisplayServer.get_name() == "headless":
		_end()
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	# drop any cached picture of these, so they are drawn now
	for id: String in SIZES:
		var c := "%s/%s.png" % [KItemThumbs.CACHE_DIR, id]
		if FileAccess.file_exists(c):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(c))
	thumbs = KItemThumbs.new()
	root.add_child(thumbs)


func _process(_dt: float) -> bool:
	if thumbs == null:
		return false
	f += 1
	if f == 2:
		for id: String in SIZES:
			thumbs.call("texture", id)
	if f > 4 and int(thumbs.call("pending")) == 0:
		var sheet := Image.create(KItemThumbs.SIZE * 3 + 40, KItemThumbs.SIZE + 20, false, Image.FORMAT_RGBA8)
		sheet.fill(Color(0.16, 0.15, 0.14))
		var x := 10
		for id: String in SIZES:
			var img: Image = (thumbs.call("texture", id) as Texture2D).get_image()
			img.convert(Image.FORMAT_RGBA8)
			img.save_png(out_dir.path_join(id + ".png"))
			ok("%s: the thumbnail is drawn (not the plain tile)" % id, not _is_tile(img, id))
			sheet.blend_rect(img, Rect2i(0, 0, img.get_width(), img.get_height()), Vector2i(x, 10))
			x += KItemThumbs.SIZE + 10
		sheet.save_png(out_dir.path_join("item_thumbs_sheet.png"))
		print("sheet ", out_dir.path_join("item_thumbs_sheet.png"))
		_end()
		return true
	if f > 600:
		ok("thumbnails drawn within 600 frames", false)
		_end()
		return true
	return false


## every item has an inventory picture that is not the plain tile: its own model (drawn when shown) or, with none (the
## hosts' goods and supplies, krator/items/kitem_gaps.gd), a picture baked in data/items/thumbs by the Prop Viewer
## (prop_viewer.tscn -- --bake-gaps) from its stand-in; shown at once, headless too
func _check_pictures() -> void:
	KItemGaps.register_hosts()
	var gaps := KItemGaps.ids()
	ok("the hosts' goods and supplies are registered (%d items with no model of their own)" % gaps.size(), gaps.size() >= 40)
	var no_stand_in: Array = []
	var no_baked: Array = []
	var bad_baked: Array = []
	for id_v: Variant in KItems.all_ids():
		var id := str(id_v)
		if KItemThumbs.has_model(id):
			continue
		if KItemGaps.stand_in_path(id) == "":
			no_stand_in.append(id)
		if not KItemThumbs.has_baked(id):
			no_baked.append(id)
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(KItemThumbs.baked_path(id)))
		if img == null or img.get_width() != KItemThumbs.SIZE or img.get_height() != KItemThumbs.SIZE:
			bad_baked.append(id)
	ok("every item with no model of its own has a stand-in (data/items/thumb_models.json)", no_stand_in.is_empty(), str(no_stand_in))
	ok("every item with no model of its own has a baked picture", no_baked.is_empty(), str(no_baked))
	ok("every baked picture is %dx%d" % [KItemThumbs.SIZE, KItemThumbs.SIZE], bad_baked.is_empty(), str(bad_baked))
	var pics: Node = KItemThumbs.new()
	root.add_child(pics)
	var tiled: Array = []
	for id: String in gaps:
		var tex: Texture2D = pics.call("texture", id)
		if tex == null or _is_tile(tex.get_image(), id):
			tiled.append(id)
	ok("KItemThumbs shows each one's baked picture at once, headless too (not the tile)", tiled.is_empty(), str(tiled))
	# negatives: a good a host registers with no model, no stand-in and no picture is caught
	KItems.register_goods({"zz_test_unpictured_good": {"label": "Nothing", "unit_kg": 1.0}})
	ok("NEG a new model-less good is a gap", KItemGaps.ids().has("zz_test_unpictured_good"))
	ok("NEG it has no stand-in and no baked picture", KItemGaps.stand_in_path("zz_test_unpictured_good") == "" and not KItemThumbs.has_baked("zz_test_unpictured_good"))
	var t2: Texture2D = pics.call("texture", "zz_test_unpictured_good")
	ok("NEG its inventory picture is the plain tile", _is_tile(t2.get_image(), "zz_test_unpictured_good"))
	pics.free()


func _end() -> void:
	# the thumbnailer keeps one template per id, out of the tree: free them before quitting
	for t: Variant in KItemThumbs._templates.values():
		if t != null:
			(t as Node).free()
	KItemThumbs._templates.clear()
	print("item_models_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _textured(n: Node3D) -> bool:
	for c: Node in n.find_children("*", "MeshInstance3D", true, false):
		var mesh := (c as MeshInstance3D).mesh
		for s in mesh.get_surface_count():
			var mat := mesh.surface_get_material(s) as StandardMaterial3D
			if mat == null or mat.albedo_texture == null:
				return false
	return true


func _is_tile(img: Image, id: String) -> bool:
	var t := KItemThumbs.tile(id)
	for p: Vector2i in [Vector2i(5, 5), Vector2i(56, 56), Vector2i(30, 80), Vector2i(80, 30)]:
		if not img.get_pixelv(p).is_equal_approx(t.get_pixelv(p)):
			return false
	return true
