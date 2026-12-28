extends SceneTree
## Which children the shared crowd (krator/sim_crowd.gd: a spawn spec with an `age` in years) can draw, and in what, headless:
##   python3 tools/harness.py lock --desc "the crowd's children" --lane auto --stall 60 -- godot --headless --path godot --script res://tests/character/crowd_children_test.gd
## Until 2026-12-27 the children of 31 peoples had lost their own clothes to those peoples' native records, and a boy whose people
## dress him in a kilt alone counted as undressed and was drawn as a grown man. Here: every people's children keep their clothes;
## each of those outfits counts as dressed where its pieces are there with a child's shape in them, and as undressed where a top, a
## bottom or the shape in one is missing; and in the place of a child who cannot be dressed stands a grown figure, which is counted.
## The first two need the repository alone (the pieces, which are not in git, are stood in for by files with nothing but a header);
## the last wants the character pieces and is skipped without them. How a drawn child looks is crowd_child_test.gd's.
const DIR := "res://data/characters"
const TMP := "user://crowd_children_test"
const Native := preload("res://krator/character/kchar_native_kits.gd")
const BODIES := {"male": "mpfb_male", "female": "mpfb_female"}

var frame := 0
var passes := 0
var fails := 0


func ok(good: bool, what: String) -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("PASS  " if good else "FAIL  ", what)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false                             # (a figure takes its poses once the tree runs)
	if frame > 3:
		quit(1)                                  # (it stopped half way)
		return true
	_peoples()
	_dressed()
	if KratorSimCrowd.has_character_pieces():
		_stand_ins()
	else:
		print("crowd_children_test: the stand-ins skipped, this checkout has no character pieces")
	print("crowd_children_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## a people's `children` in peoples.json are its children still when a native record takes the place of the people's
func _peoples() -> void:
	var page := {}
	for p: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(DIR + "/peoples.json"))["peoples"]:
		if p.has("children"):
			page[p["id"]] = p["children"]
	var native := {}
	for p: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(DIR + "/godot_native_peoples.json"))["peoples"]:
		native[p["id"]] = p
	KratorSimCrowd._ensure_peoples()
	var listed := {}
	for p: Dictionary in Native.load_merged_peoples_array(DIR):
		listed[p["id"]] = p
	var lost := []
	for id: String in page:
		var want: Dictionary = (native.get(id, {}) as Dictionary).get("children", page[id])
		if KratorSimCrowd._peoples_by_id[id].get("children") != want or listed[id].get("children") != want:
			lost.append(id)
	var over: int = page.keys().filter(func(id: String) -> bool: return native.has(id)).size()
	ok(page.size() > 30 and over > 0 and lost.is_empty(), "all %d peoples with children keep their clothes and ages, %d of them under a native record%s" % [page.size(), over, "" if lost.is_empty() else ": not " + ", ".join(lost)])


## a piece's two files with nothing in them but the header that names its shapes
static func _write(glb: String, shapes: Array) -> void:
	DirAccess.make_dir_recursive_absolute(glb.get_base_dir())
	FileAccess.open(glb, FileAccess.WRITE).store_8(0)
	var head := JSON.stringify({"meshes": {"0/0": {"shapes": shapes}}}).to_utf8_buffer()
	var f := FileAccess.open(glb.trim_suffix(".glb") + ".gshapes.bin", FileAccess.WRITE)
	f.store_buffer("GSH1".to_ascii_buffer())
	f.store_32(head.size())
	f.store_buffer(head)


static func _here(fig: KCharFigure, wear: Dictionary) -> bool:
	KCharFigure._has_shape.clear()
	return KratorSimCrowd._child_here(fig, {"armour": wear})


## every outfit of every people's children, with all the pieces there and then without one of them
func _dressed() -> void:
	var outfits := 0
	var kilts := 0
	var wrong := []
	for sex: String in BODIES:
		var fig := KCharFigure.new()
		fig.dir = TMP
		fig.body = BODIES[sex]
		fig.kit = (KratorSimCrowd._get_body_template(fig.body) as Dictionary)["kit"]
		var shape := int(fig.kit["morph"]["child"][0][1])
		var base := "%s/pieces/%s/base.glb" % [TMP, fig.body]
		_write(base, [3, shape])
		var glb := func(id: Variant, slot: String) -> String:
			return "%s/%s" % [TMP, (KChar.item({"armour": {slot: id}}, fig.kit, slot) as Dictionary)["glb"]]
		for id: String in KratorSimCrowd._peoples_by_id:
			var of: Dictionary = KratorSimCrowd._peoples_by_id[id].get("children", {})
			for o: Dictionary in (of.get("outfits", {}) as Dictionary).get(sex, []):
				outfits += 1
				var bare: bool = o.get("torso") == null
				kilts += int(bare)
				for slot: String in ["torso", "legs"]:
					if o.get(slot) != null:
						_write(glb.call(o[slot], slot), [3, shape])
				if not _here(fig, o):
					wrong.append("%s %s: %s" % [id, sex, o])
				_write(glb.call(o["legs"], "legs"), [3])
				if _here(fig, o):
					wrong.append("%s %s, with no child's shape in the %s" % [id, sex, o["legs"]])
				_write(glb.call(o["legs"], "legs"), [3, shape])
				if not bare:
					DirAccess.remove_absolute(glb.call(o["torso"], "torso"))
					if _here(fig, o):
						wrong.append("%s %s, without the %s" % [id, sex, o["torso"]])
		ok(not _here(fig, {"torso": null, "legs": null}) and not _here(fig, {"torso": "no_such_shirt", "legs": null}), "a %s child in nothing, or whose shirt no kit has, is undressed" % sex)
		_write(base, [3])
		KCharFigure._gsh_heads.clear()
		var any: Dictionary = KratorSimCrowd._peoples_by_id["voth_arcologies"]["children"]["outfits"][sex][-1]
		if _here(fig, any):
			wrong.append("%s, with no child's shape in the body" % sex)
		KCharFigure._gsh_heads.clear()
		KCharFigure._has_shape.clear()
		fig.free()
	ok(outfits > 100 and kilts > 0 and wrong.is_empty(), "each of the %d outfits of the peoples' children, %d of them a kilt alone, is dressed with its pieces there, and not without one of them or its child's shape%s" % [
		outfits, kilts, "" if wrong.is_empty() else ": NOT %d, %s" % [wrong.size(), ", ".join(wrong.slice(0, 3))]])


func _stand_ins() -> void:
	# (a people whose children's clothes no checkout has)
	KratorSimCrowd._peoples_by_id["test_no_clothes"] = {"id": "test_no_clothes", "children": {"ages": [3, 12],
		"outfits": {"male": [{"torso": "no_such_shirt", "legs": "no_such_trousers", "feet": null}]}}}
	var crowd := KratorSimCrowd.new()
	crowd.external_sim_driven = true
	var specs: Array[Dictionary] = []
	for of: Array in [["boy", "islanders", "mpfb_male", 5.0], ["girl", "islanders", "mpfb_female", 9.0], ["bare", "test_no_clothes", "mpfb_male", 6.0], ["man", "xanadu", "mpfb_male", null]]:
		var spec := {"id": of[0], "people": of[1], "tier": "town", "body": of[2], "seed": 4100 + 37 * specs.size(), "group": "x", "schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}}
		if of[3] != null:
			spec["age"] = of[3]
		specs.append(spec)
	crowd.spawn_specs = specs
	root.add_child(crowd)
	crowd.flush_spawns()
	var npcs: Array = crowd.npcs
	ok(npcs.map(func(e: Dictionary) -> String: return e["id"]) == ["boy", "girl", "bare", "man"], "everyone has a body, in the order they were asked for")
	var grown: Array = npcs.map(func(e: Dictionary) -> bool: return KChar.youth(e["fig"].record, e["fig"].kit).is_empty())
	ok(grown[2] and grown[3] and crowd.children_left_out == grown.slice(0, 3).count(true), "a child whose clothes are missing is drawn by a grown figure, and counted (%d of three)" % crowd.children_left_out)
	ok(npcs.map(func(e: Dictionary) -> bool: return not KratorSimCrowd.is_child(e)) == grown, "an entry says who is drawn: a child's has its age, a grown one's none, a child's stand-in's neither")
	crowd.queue_free()
