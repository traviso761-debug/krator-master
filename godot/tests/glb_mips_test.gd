extends SceneTree
## Mipmaps on props loaded at run time (krator/glb_mips.gd; docs/PROP-AUDIT-2026-12-22.md, fix 2):
##   - a station, a boat, a caravan pack and a trade good, through the game's own loaders, have mipmaps on every texture
##   - the picture is the one the engine decodes: same size, same format, same full-size bytes; its materials ask for mipmaps
##   - a load that does not ask is untouched (the negative)
##   - every prop loader still asks
##   - a crowd figure's textures are capped, packed (S3TC) where the game packs its maps, and have mipmaps; the player's and a close-up's are full size (the negative)
##   godot --headless --path godot -s res://tests/glb_mips_test.gd

const Mips := preload("res://krator/glb_mips.gd")
const Rig := preload("res://krator/hero_station_rig.gd")
const STATION := "res://data/stations/xanadu_gold/xau_horse_whim_hoist.glb"
const TRADE := "res://data/props/trade/tea_chest.glb"
const MIP_FILTERS := [BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS,
	BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC, BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC]
## the loaders of stations, boats, trailers, trade goods, setpieces, ruins and vehicles
const LOADERS := ["krator/hero_station_rig.gd", "krator/trailside_setpieces.gd", "krator/ruin_props.gd", "krator/ride_cars.gd",
	"krator/caravan_spawner.gd", "krator/item_catalog.gd", "krator/items/item_thumbs.gd", "krator/items/kitem_gaps.gd",
	"krator/vehicles_loader.gd", "krator/kit_pbr_hydrator.gd", "xanadu/xa_scene_base.gd", "xanadu/xa_caves_of_ice_town.gd",
	"oidong/ov_kit_piece.gd", "erewhon/er_interiors.gd", "erewhon/er_works.gd", "deep_ward/dw_zones.gd"]

var fails := 0
var checks := 0
var started := false


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL ", msg)


func _process(_dt: float) -> bool:
	if started:
		return true
	started = true
	_piece("station", Rig._instantiate_cached_glb(STATION))
	var pack := ""
	for k: String in RideCars.WATERCRAFT_SPECS:
		var p := str((RideCars.WATERCRAFT_SPECS[k] as Dictionary).get("glb_path", ""))
		if p.begins_with("res://data/vehicles/") and not p.contains("ringsea") and FileAccess.file_exists(p):
			pack = k
			break
	_check(pack != "", "a boat pack is there to test")
	if pack != "":
		var body := AnimatableBody3D.new()
		root.add_child(body)
		RideCars.attach_watercraft_hull(body, pack, false)
		_piece("boat " + pack, body)
	_piece("caravan pack", KratorCaravanSpawner._get_pack_scene("res://data/vehicles/xanadu_palanquin.glb"))
	var cat := KratorItemCatalog.new()
	var ex: Dictionary = cat._extract_glb_meshes_and_sockets(TRADE, 1.0, true)
	var tx := {}
	for pt: Dictionary in ex.get("parts", []):
		_mat_textures(pt.get("mat") as Material, tx)
		var m := pt.get("mesh") as Mesh
		if m != null:
			for i in m.get_surface_count():
				_mat_textures(m.surface_get_material(i), tx)
	_all_mipped("trade good", tx)
	_same_picture()
	_mislabelled()
	_crowd_figure()
	for f: String in LOADERS:
		var src := FileAccess.get_file_as_string("res://" + f)
		_check(src.contains("glb_mips.gd\").want("), "%s asks for mipmaps" % f)
	print("GLB_MIPS %d passed, %d failed (%d images, %.1f ms each)" % [checks - fails, fails, int(Mips.stats["images"]),
		float(Mips.stats["ms"]) / maxf(1.0, float(Mips.stats["images"]))])
	quit(1 if fails > 0 else 0)
	return true


func _mat_textures(m: Material, out: Dictionary) -> void:
	var bm := m as BaseMaterial3D
	if bm == null:
		return
	for p in BaseMaterial3D.TEXTURE_MAX:
		var t := bm.get_texture(p)
		if t != null:
			out[t] = bm


func _piece(what: String, n: Node) -> void:
	_check(n != null, "%s loads" % what)
	if n == null:
		return
	var tx := {}
	var all := n.find_children("*", "MeshInstance3D", true, false)
	for c: Node in all:
		var mi := c as MeshInstance3D
		if mi.mesh != null:
			for i in mi.mesh.get_surface_count():
				_mat_textures(mi.get_active_material(i), tx)
	_all_mipped(what, tx)


func _all_mipped(what: String, tx: Dictionary) -> void:
	_check(not tx.is_empty(), "%s has textures to check" % what)
	for t: Texture2D in tx:
		var img := t.get_image()
		_check(img != null and img.has_mipmaps(), "%s: %s has mipmaps" % [what, t.resource_name])
		_check((tx[t] as BaseMaterial3D).texture_filter in MIP_FILTERS, "%s: %s is drawn with them" % [what, t.resource_name])


func _images(ask: bool) -> Array:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if ask:
		Mips.want(st)
	doc.append_from_file(ProjectSettings.globalize_path(STATION), st)
	return st.get_images()


func _same_picture() -> void:
	var a := _images(false)
	var b := _images(true)
	_check(a.size() == b.size() and a.size() > 0, "as many images either way")
	for i in mini(a.size(), b.size()):
		var x := (a[i] as Texture2D).get_image()
		var y := (b[i] as Texture2D).get_image()
		_check(not x.has_mipmaps(), "negative: image %d has none unless asked" % i)
		_check(y.has_mipmaps(), "image %d has them when asked" % i)
		_check(x.get_size() == y.get_size() and x.get_format() == y.get_format(), "image %d: same size and format" % i)
		var n := x.get_data().size()
		_check(y.get_data().slice(0, n) == x.get_data(), "image %d: same picture" % i)
		_check((a[i] as Texture2D).resource_name == (b[i] as Texture2D).resource_name, "image %d: same name" % i)


# a PNG that says it is a JPEG, and the other way round (pieces/*/mindfront_kimono.glb): read by what its bytes are
func _mislabelled() -> void:
	var src := Image.create(64, 32, false, Image.FORMAT_RGB8)
	src.fill(Color(0.2, 0.6, 0.9))
	var ext: GLTFDocumentExtension = Mips.new()
	for c: Array in [["a PNG labelled JPEG", src.save_png_to_buffer(), "image/jpeg"], ["a JPEG labelled PNG", src.save_jpg_to_buffer(), "image/png"]]:
		var st := GLTFState.new()
		st.set_additional_data(Mips.KEY, 0)
		var img := Image.new()
		ext.call("_parse_image_data", st, c[1], c[2], img)
		_check(img.get_size() == Vector2i(64, 32) and img.has_mipmaps(), "%s is read, with mipmaps" % c[0])
	var bad := Image.new()
	var st2 := GLTFState.new()
	st2.set_additional_data(Mips.KEY, 0)
	ext.call("_parse_image_data", st2, PackedByteArray([1, 2, 3, 4, 5, 6]), "image/webp", bad)
	_check(bad.is_empty(), "negative: bytes that are neither are left to the engine")


func _crowd_figure() -> void:
	const PIECE := "res://data/characters/pieces/mpfb_male/mod_head_beaked.glb"
	if not FileAccess.file_exists(PIECE):
		print("INFO the character pieces are not here: the crowd figure not checked")
		return
	var big := {false: 0, true: 0}
	for lite: bool in [false, true]:
		var n := KCharFigure._scene(PIECE, lite)
		var tx := {}
		for c: Node in n.find_children("*", "MeshInstance3D", true, false):
			var m := (c as MeshInstance3D).mesh
			for i in m.get_surface_count():
				_mat_textures(m.surface_get_material(i), tx)
		_check(not tx.is_empty(), "a crowd figure's piece has textures (crowd %s)" % lite)
		for t: Texture2D in tx:
			big[lite] = maxi(big[lite], maxi(t.get_width(), t.get_height()))
			_check(t.get_image().has_mipmaps() == lite, "%s: mipmaps for the crowd's alone (crowd %s)" % [t.resource_name, lite])
		n.free()
	_check(big[true] > 0 and big[true] <= KCharFigure.LITE_TEX_PX, "a crowd figure's textures are at most %d px (%d)" % [KCharFigure.LITE_TEX_PX, big[true]])
	_check(big[false] > KCharFigure.LITE_TEX_PX, "negative: the player's piece keeps its full size (%d)" % big[false])
	# packed as in a window (headless packs nothing unless KRATOR_VRAM says so)
	if not RenderingServer.has_os_feature("s3tc"):
		print("INFO this renderer reports no s3tc: the packing not checked")
		return
	var env0 := [OS.get_environment("KRATOR_VRAM"), OS.get_environment("KRATOR_CROWD_PACK")]
	OS.set_environment("KRATOR_VRAM", "bptc")
	for off: String in ["", "0"]:
		OS.set_environment("KRATOR_CROWD_PACK", off)
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		Mips.want(st, KCharFigure.LITE_TEX_PX)
		doc.append_from_file(ProjectSettings.globalize_path(PIECE), st)
		var packed := 0
		for t: Texture2D in st.get_images():
			packed += 1 if t.get_image().is_compressed() and t.get_image().has_mipmaps() else 0
		if off == "":
			_check(packed == st.get_images().size() and packed > 0, "a crowd figure's textures are packed, mipmaps and all (%d of %d)" % [packed, st.get_images().size()])
		else:
			_check(packed == 0, "negative: KRATOR_CROWD_PACK=0 packs none (%d)" % packed)
	OS.set_environment("KRATOR_VRAM", env0[0])
	OS.set_environment("KRATOR_CROWD_PACK", env0[1])
