extends SceneTree
## The sizes the bestiary lists its animals at (KCombatBestiary.FAUNA) against the rigs they are read off, headless:
##   <godot> --headless --path godot --script res://tests/fauna_sizes_test.gd
## Every listed animal's rig is loaded, with the loads on that its row names, and measured: its box as it is drawn, and its body's, which is
## what is left without its wings, its tail and legs that stand out to the sides (told by the bones that move them). Checks:
##   both are what the row says, each side within 3 cm or 3%. A row that is off is printed as it should be, to be pasted in;
##   a row whose rig has wings, a tail or such legs, and gives no body, is off too: they would be counted as bulk;
##   one with wings is listed as winged, a flyer or not: it falls on its body, not on the tip of its wing;
##   its nose is where its reach is counted from: half its length ahead, or as far as its row says;
##   struck down, it lies on the ground, not in it nor over it.
## Faults: the tiger's row as it was before anybody compared it with its rig, the tiger's with no body, the dragonfly's with its wings
## for a body and the horse's with no nose are all caught.
## '--' --rows prints every row as the rigs have it, no checks.
## The rigs are Git LFS files: git lfs pull --include="godot/data/vehicles/*_rigged.glb". An animal whose pack is only a pointer is skipped,
## and the test then ends with 77, couldn't check: never a pass.

const COULDNT := 77
const NEAR_M := 0.03
const NEAR_PART := 0.03
const LIES_M := 0.25               # how far off the ground, up or down, the lowest of a fallen one may be
const MIDDLE_M := 0.1              # and how far off half its length the nose may be of one whose row does not say where it is
## the bones, and all that hang on them, that are not body: "wingL" (and the thirteen of the bat's under it), "midsheet" (the skin between a
## pterosaur's legs), "Tail1", and "leg0L" of the many-legged, which stand out to the sides. ("legL" and "FrontL_Upper" stand under it)
const NOT_BODY := "(?i)^(wing|midsheet|tail|leg\\d)"

var fails := 0
var passes := 0
var not_body := RegEx.create_from_string(NOT_BODY)


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var spawner := KratorCaravanSpawner.new()
	root.add_child(spawner)
	var just_rows := OS.get_cmdline_user_args().has("--rows")
	var got := {}                                    # key -> [its box as it is drawn, its body's] (AABB)
	var bad: PackedStringArray = []
	var skipped: PackedStringArray = []
	var lies: PackedStringArray = []
	var wings: PackedStringArray = []
	var worst := 0.0
	for key: String in KCombatBestiary.FAUNA:
		if KratorGalleryNav.is_lfs_pointer(String(KratorCaravanSpawner.FAUNA_SPECS.get(key, {}).get("glb_path", ""))):
			skipped.append(key)
			continue
		var row: Array = KCombatBestiary.FAUNA[key]
		var c := KCombatCreature.fauna(spawner, key)
		if c == null:
			bad.append("%s: no rig" % key)
			continue
		root.add_child(c)
		var low := _lowest_fallen(c, c.spec["winged"])
		if _has_wings(c) != bool(c.spec["winged"]):
			wings.append(key)
		for load_name: String in _more(row).get("loads", []):
			if c.rig.find_child(load_name, true, false) == null:
				bad.append("%s: its rig has no %s" % [key, load_name])
		KratorCaravanSpawner.apply_slot_visibility(c.rig, _more(row).get("loads", []))
		got[key] = [c.drawn_box(), _box_of(c, true)]
		c.free()
		if just_rows:
			print("\t", _row(key, row, got[key]))
			continue
		var wrong := _wrong(row, got[key])
		if wrong != "":
			bad.append("%s: %s. It should be\n\t%s" % [key, wrong, _row(key, row, got[key])])
		if absf(low) > LIES_M:
			lies.append("%s %.2f m %s" % [key, absf(low), "over it" if low > 0.0 else "in it"])
		worst = maxf(worst, absf(low))
	if not skipped.is_empty():
		print("SKIP  %d of %d animals: their rigs are Git LFS pointers here (git lfs pull --include=\"godot/data/vehicles/*_rigged.glb\"): %s" % [
			skipped.size(), KCombatBestiary.FAUNA.size(), ", ".join(skipped)])
	if just_rows or (got.is_empty() and bad.is_empty()):
		quit(0 if skipped.is_empty() else COULDNT)
		return

	ok("every animal is listed at the size its rig is drawn", bad.is_empty(), "%d compared" % got.size() if bad.is_empty() else "%d of %d are not" % [bad.size(), got.size()])
	for b: String in bad:
		print("      ", b)
	ok("those that have wings are listed as winged, and no others", wings.is_empty(), ", ".join(wings))
	ok("struck down, each lies on the ground", lies.is_empty(), ", ".join(lies) if not lies.is_empty() else "at most %.2f m off it" % worst)
	if got.has("br_arena_tiger") and got.has("br_giant_dragonfly"):
		ok("a row nobody has measured is caught (fault: the tiger's as it was)", _wrong(["cat", [0.95, 1.84, 2.65]], got["br_arena_tiger"]) != "")
		var fly: AABB = got["br_giant_dragonfly"][0]
		var span := [fly.size.x, fly.size.y, fly.size.z]
		ok("so is one whose tail is counted as bulk (fault: the tiger's, no body given)", _wrong(["cat", [0.97, 1.70, 4.80]], got["br_arena_tiger"]) != "")
		ok("so are wings listed as body (fault: the dragonfly's)", _wrong(["flyer", span, {"body": span}], got["br_giant_dragonfly"]) != "")
	if got.has("horse"):
		var h: Array = KCombatBestiary.FAUNA["horse"]
		ok("so is one whose nose is not where its reach is counted from (fault: the horse's, no nose given)",
			_wrong(h, got["horse"]) == "" and _wrong([h[0], h[1], {"body": h[2]["body"]}], got["horse"]) != "")
	print("SUMMARY fauna_sizes passes=%d fails=%d" % [passes, fails])
	quit(1 if fails > 0 else (0 if skipped.is_empty() else COULDNT))


static func _more(row: Array) -> Dictionary:
	return row[2] if row.size() > 2 else {}


## what is wrong with a row, beside what its rig measures ("": nothing)
static func _wrong(row: Array, boxes: Array) -> String:
	var out: PackedStringArray = []
	if not _near(row[1], boxes[0]):
		out.append("listed %s, drawn %s" % [_metres(row[1]), _metres(boxes[0].size)])
	if _more(row).has("body") and not _near(_more(row)["body"], boxes[1]):
		out.append("its body listed %s, measured %s" % [_metres(_more(row)["body"]), _metres(boxes[1].size)])
	elif not _more(row).has("body") and not _near(row[1], boxes[1]):
		out.append("its body is not listed")
	var far := _front(row, boxes) - maxf((boxes[0] as AABB).end.z, (boxes[1] as AABB).size.x * 0.5)
	if absf(far) > (NEAR_M if _more(row).has("nose") else MIDDLE_M):
		out.append("its reach counts from %.2f m %s its nose" % [absf(far), "past" if far > 0.0 else "short of"])
	return "; ".join(out)


## how far ahead of where it stands a row has its front, as the bestiary counts it. (Its body as measured: that one is compared by itself)
static func _front(row: Array, boxes: Array) -> float:
	return maxf(float(_more(row).get("nose", float(row[1][2]) * 0.5)), (boxes[1] as AABB).size.x * 0.5)


static func _near(listed: Array, box: AABB) -> bool:
	for i in 3:
		if absf(float(listed[i]) - box.size[i]) > maxf(NEAR_M, NEAR_PART * box.size[i]):
			return false
	return true


static func _metres(v: Variant) -> String:
	return "[%.2f, %.2f, %.2f]" % [v[0], v[1], v[2]]


## a row as the rig has it, as the bestiary writes it: with its body, where that is not the whole of it
static func _row(key: String, row: Array, boxes: Array) -> String:
	var more: PackedStringArray = []
	var all := boxes[0] as AABB
	if _more(row).has("body") or not _near([all.size.x, all.size.y, all.size.z], boxes[1]):
		more.append("\"body\": " + _metres(boxes[1].size))
	if _more(row).has("nose") or absf(all.end.z - all.size.z * 0.5) > MIDDLE_M:
		more.append("\"nose\": %.2f" % all.end.z)
	if _more(row).has("winged"):
		more.append("\"winged\": true")
	if _more(row).has("loads"):
		more.append("\"loads\": " + JSON.stringify(_more(row)["loads"]).replace("\",\"", "\", \""))
	return "\"%s\": [\"%s\", %s%s]," % [key, row[0], _metres(all.size), "" if more.is_empty() else ", {%s}" % ", ".join(more)]


## the box of its skin at rest, in its pivot's space, or of its body's alone: that one from the ground up. A point is the body's unless the
## bones of NOT_BODY hold more than half of it
func _box_of(c: KCombatCreature, body: bool, lies: Transform3D = Transform3D.IDENTITY) -> AABB:
	var out := AABB()
	for mi: MeshInstance3D in c.rig.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or not _shown(mi, c.pose):
			continue
		var bones := mi.get_node_or_null(mi.skeleton) as Skeleton3D
		var skinned := bones != null and mi.skin != null and mi.skin.get_bind_count() > 0
		var at := lies * c._in_pose(mi)
		var out_bone: Array[bool] = []
		if skinned:
			at = lies * c._in_pose(bones) * bones.get_bone_global_rest(_bone(mi, bones, 0)) * mi.skin.get_bind_pose(0)
			for b in mi.skin.get_bind_count():
				out_bone.append(_is_out(bones, _bone(mi, bones, b)))
		for s in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(s)
			var pts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var by: PackedInt32Array = arr[Mesh.ARRAY_BONES] if skinned and body else PackedInt32Array()
			var how: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS] if skinned and body else PackedFloat32Array()
			var per := by.size() / pts.size()
			for v in pts.size():
				var held := 0.0
				var all := 0.0
				for k in per:
					var w := how[v * per + k]
					all += w
					if w > 0.0 and out_bone[by[v * per + k]]:
						held += w
				if held * 2.0 > all:
					continue
				var p := at * pts[v]
				out = AABB(p, Vector3.ZERO) if out == AABB() else out.expand(p)
	if body and lies == Transform3D.IDENTITY:
		out = out.expand(Vector3(out.position.x, 0.0, out.position.z))
	return out


static func _has_wings(c: KCombatCreature) -> bool:
	for bones: Skeleton3D in c.rig.find_children("*", "Skeleton3D", true, false):
		for b in bones.get_bone_count():
			if bones.get_bone_name(b).to_lower().begins_with("wing"):
				return true
	return false


## not put away, nor anything it hangs on (a load is, unless it is asked for)
static func _shown(n: Node, up_to: Node) -> bool:
	while n != up_to:
		if n is Node3D and not (n as Node3D).visible:
			return false
		n = n.get_parent()
	return true


static func _bone(mi: MeshInstance3D, bones: Skeleton3D, bind: int) -> int:
	var b := mi.skin.get_bind_bone(bind)
	return b if b >= 0 else maxi(0, bones.find_bone(mi.skin.get_bind_name(bind)))


func _is_out(bones: Skeleton3D, b: int) -> bool:
	while b >= 0:
		if not_body.search(bones.get_bone_name(b)) != null:
			return true
		b = bones.get_bone_parent(b)
	return false


## the height of the lowest of it at the end of its fall: of a winged one, of its body (the wing under it goes into the ground)
func _lowest_fallen(c: KCombatCreature, winged: bool) -> float:
	var clip := c.ap.get_animation("knock_down")
	var way := NodePath(String(c.ap.get_node(c.ap.root_node).get_path_to(c.pose)))
	var lies := Transform3D(Basis(clip.rotation_track_interpolate(clip.find_track(way, Animation.TYPE_ROTATION_3D), clip.length)),
		clip.position_track_interpolate(clip.find_track(way, Animation.TYPE_POSITION_3D), clip.length))
	return _box_of(c, winged, lies).position.y
