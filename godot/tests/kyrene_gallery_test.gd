extends SceneTree
## The south-east basins, Kyrene Fall and Darling from the menus (krator/gallery_nav.gd, data/home/home.json), headless:
##   <godot> --headless --path godot --script res://tests/kyrene_gallery_test.gd
## The three are Gallery entries and on the home screen, the basins' bake is no card of its own, Darling's entry opens Darling, the keys are
## told, and F2 goes back to the home screen. Negative: with no entry's args the same scene opens the wreck.

const KYRENE := "res://kyrene_fall/kf_sites.tscn"
var passes := 0
var fails := 0


func ok(label: String, good: bool, detail := "") -> void:
	passes += 1 if good else 0
	fails += 0 if good else 1
	print("%s  %s  (%s)" % ["PASS" if good else "FAIL", label, detail])


func _open(args: Array) -> Node:
	KratorGalleryNav.pending_entry = {"args": args}
	var s: Node = (load(KYRENE) as PackedScene).instantiate()
	root.add_child(s)
	return s


func _initialize() -> void:
	await process_frame
	var by := {}
	for e: Dictionary in KratorGalleryNav.discover_entries():
		by[str(e.id)] = e
	var have_bake := FileAccess.file_exists("res://data/se-basins-drawn/index.json")
	ok("Kyrene Fall and Darling are Gallery entries, ready to open", by.has("native:kyrene-fall") and by.has("native:darling")
		and bool(by["native:kyrene-fall"].ready) and bool(by["native:darling"].ready))
	ok("the basins are one where their bake is", by.has("native:se-basins") == have_bake, "bake here: %s" % have_bake)
	ok("the bake is no streamed-region card", not by.has("stream:se-basins-drawn"))
	var home := FileAccess.get_file_as_string("res://data/home/home.json")
	ok("the home screen names all three", home.contains("\"native:se-basins\"") and home.contains("\"native:kyrene-fall\"") and home.contains("\"native:darling\""))
	var s := _open([])
	ok("  negative: with no entry's args it is the wreck", s.site == "kf-wreck", s.site)
	s.free()
	s = _open(KratorGalleryNav.CURATED["native:darling"].args)
	ok("Darling's entry opens Darling", s.site == "kf-darling" and s._darling != null, s.site)
	await process_frame
	await process_frame
	ok("the keys are told, F2 among them", s._hint.text == s.HINT_VIEW and s.HINT_VIEW.contains("F2") and s.HINT_FOOT.contains("F2"))
	current_scene = s
	KratorGalleryNav.opened_from_home = true
	var k := InputEventKey.new()
	k.keycode = KEY_F2
	k.pressed = true
	root.push_input(k)
	for i in 30:
		await process_frame
		if current_scene != null and current_scene.scene_file_path == "res://home.tscn":
			break
	ok("F2 goes back to the home screen", current_scene != null and current_scene.scene_file_path == "res://home.tscn",
		current_scene.scene_file_path if current_scene != null else "no scene")
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
