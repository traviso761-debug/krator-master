extends SceneTree
## Every Gallery entry has its card picture: data/home/thumbs/<id>.jpg (the id with ":" as "_"), which the Gallery
## (gallery.gd _load_card_thumb) and the home screen (home.gd thumb_path) show, a 384x216 JPEG that loads. Every entry
## the home screen names (data/home/home.json) has its picture too, and every streamed-region card opens an index
## walk.tscn streams (not another scene's bake found in data/). Negatives must fail.
##   <godot> --headless --path godot --script res://tests/gallery/gallery_thumbs_test.gd
## A missing picture is drawn with godot/tools/gallery_thumbs.py (under a GPU lane: its docstring).

const W := 384
const H := 216
const HOME_JSON := "res://data/home/home.json"

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


static func thumb_path(id: String) -> String:
	return "res://data/home/thumbs/%s.jpg" % id.replace(":", "_")


## "" when the entry's picture is there and right, else what is wrong
static func picture_fault(id: String) -> String:
	return file_fault(thumb_path(id))


static func file_fault(p: String) -> String:
	if not FileAccess.file_exists(p):
		return "no " + p
	var img := Image.load_from_file(ProjectSettings.globalize_path(p))
	if img == null or img.is_empty():
		return "does not load: " + p
	if img.get_width() != W or img.get_height() != H:
		return "%dx%d, not %dx%d: %s" % [img.get_width(), img.get_height(), W, H, p]
	return ""


## "" when a walk.tscn card's index is one walk.tscn streams (a region's: its region and chunk), else what is wrong. A
## region-sized bake another scene reads (the Highlands' ehighlands-ground, the Xanadu sphere's) is not a card of its own:
## KratorGalleryNav.SKIP_DIRS keeps it out of the auto-discovered streamed regions
static func stream_fault(case_path: String) -> String:
	if not FileAccess.file_exists(case_path):
		return "no " + case_path
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(case_path))
	if not (d is Dictionary) or not (d as Dictionary).has("region") or not (d as Dictionary).has("chunk"):
		return "not a streamed region's index (no region and chunk): " + case_path
	return ""


## every entry id home.json names (groups' entries, a major's `near` places)
static func home_ids() -> Array:
	var out: Array = []
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(HOME_JSON)) if FileAccess.file_exists(HOME_JSON) else null
	if not (doc is Dictionary):
		return out
	for q: Variant in (doc as Dictionary).get("quadrants", []):
		for g: Variant in (q as Dictionary).get("groups", []):
			for e: Variant in (g as Dictionary).get("entries", []):
				if e is String:
					out.append(str(e))
				elif e is Dictionary:
					out.append(str((e as Dictionary).get("id", "")))
					for n: Variant in (e as Dictionary).get("near", []):
						out.append(str((n as Dictionary).get("id", "")) if n is Dictionary else str(n))
	return out


func _initialize() -> void:
	var entries := KratorGalleryNav.discover_entries()
	ok("the Gallery lists entries", entries.size() > 100, str(entries.size()))
	var missing: Array = []
	var by_section := {}
	var ids := {}
	for e: Variant in entries:
		var id := str((e as Dictionary).get("id", ""))
		ids[id] = true
		var sec := str((e as Dictionary).get("section", ""))
		by_section[sec] = int(by_section.get(sec, 0)) + 1
		var fault := picture_fault(id)
		if fault != "":
			missing.append("%s: %s" % [id, fault])
	for m: String in missing.slice(0, 40):
		print("      ", m)
	ok("every Gallery entry has a %dx%d picture (%d entries: %s)" % [W, H, entries.size(), str(by_section)], missing.is_empty(),
		"%d without" % missing.size())
	# every biome of the testbed's manifest is an entry (so it is covered above)
	var bm: Variant = KData.read_json("res://data/biome-testbed/manifest.json") if FileAccess.file_exists("res://data/biome-testbed/manifest.json") else null
	if bm is Dictionary:
		var not_listed: Array = []
		for b: Variant in (bm as Dictionary).get("biomes", []):
			var bid := "biome:" + str((b as Dictionary).get("id", ""))
			if not ids.has(bid):
				not_listed.append(bid)
		ok("every biome of the testbed's manifest is a Gallery entry (%d biomes)" % ((bm as Dictionary).get("biomes", []) as Array).size(),
			not_listed.is_empty(), str(not_listed))
	var home_missing: Array = []
	for hid: String in home_ids():
		# (a home entry whose data is local-only, Greater Xanadu's drawn bakes, is not listed in every checkout: its
		# picture is still owed)
		var canon := str(KratorGalleryNav.ALIASES.get(hid, hid))
		if picture_fault(canon) != "":
			home_missing.append(hid)
	ok("every entry the home screen names has its picture", home_missing.is_empty(), str(home_missing))
	ok("the Prop Viewer is a Gallery entry", ids.has("lab:props"))
	var bad_streams: Array = []
	var n_streams := 0
	for e: Variant in entries:
		var ed := e as Dictionary
		if str(ed.get("scene", "")) == "res://walk.tscn" and str(ed.get("case_path", "")) != "":
			n_streams += 1
			var sf := stream_fault(str(ed["case_path"]))
			if sf != "":
				bad_streams.append("%s: %s" % [str(ed.get("id", "")), sf])
	ok("every streamed-region card opens a region walk.tscn streams (%d)" % n_streams, bad_streams.is_empty(), str(bad_streams))
	# negatives: the check must see a missing picture and a wrong-sized one
	ok("NEG an entry with no picture fails", picture_fault("biome:no-such-biome-xyz") != "")
	var tmp := "user://gallery_thumbs_test_wrong.jpg"
	var small := Image.create(100, 50, false, Image.FORMAT_RGB8)
	small.save_jpg(tmp)
	ok("NEG a picture of the wrong size fails", file_fault(tmp).contains("not %dx%d" % [W, H]), file_fault(tmp))
	var right := Image.create(W, H, false, Image.FORMAT_RGB8)
	right.save_jpg(tmp)
	ok("NEG-fix the same file at %dx%d passes" % [W, H], file_fault(tmp) == "", file_fault(tmp))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
	# a ground bake's index (its boxes, layers and streams) is not a region's; a region's is
	var tj := "user://gallery_thumbs_test_index.json"
	var fj := FileAccess.open(tj, FileAccess.WRITE)
	fj.store_string(JSON.stringify({"format": "eh-ground", "boxes": [], "layers": [], "streams": []}))
	fj.close()
	ok("NEG a ground bake's index is not a streamed region", stream_fault(tj) != "", stream_fault(tj))
	fj = FileAccess.open(tj, FileAccess.WRITE)
	fj.store_string(JSON.stringify({"format": "region", "region": {}, "chunk": 128}))
	fj.close()
	ok("NEG-fix a region's index passes", stream_fault(tj) == "", stream_fault(tj))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tj))
	print("gallery_thumbs_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
