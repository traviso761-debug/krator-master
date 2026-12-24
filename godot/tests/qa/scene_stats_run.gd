# Scene statistics for a town (ASSET-PACK-QUALITY-PLAN.md, idea 5): what a built town holds, read back from its tree, the
# way tools/asbuilt reads interiors back. Writes <out>/scene_stats.json:
#
#   placements by kind   every placed piece: a node carrying `krator_piece_record` (its kind is the record's `key`, `kind` or
#                        `id` stem) or a kit prototype's copy (a node named `<key>__v<n>`, as tools/kit_pack.py exports them);
#                        a placement inside another is counted, and its own subtree is not read again
#   lights               by class (omni, spot, directional), and how many cast shadows
#   animated             AnimationPlayer, AnimationTree and particle nodes
#   meshes               MeshInstance3D nodes, MultiMeshInstance3D nodes and their instances
#   refused              placements the builder refused, when it says: the sum of the int entries of the town's `stats`
#                        dictionary whose name holds "refus", "reject" or "skip" (null when it keeps no such count)
#   mobile               placements that move (rigged, or a record or key naming fauna, a mech, a cart, a boat, a crowd):
#                        counted, never paired
#   overlaps             pairs of fixed placements whose footprints overlap by more than 0.5 m2 and that interpenetrate by
#                        more than 0.5 m in height (a piece seated into what it stands on is not a pair). A footprint
#                        is the placement's drawn bounds in its own frame (so a turned house is a turned box), its corners
#                        taken to the world; a placement inside another is never paired with it, nor two of one kind
#                        where one's parent holds the other (the parts of one object a builder marked with one record)
#
#   python tools/harness.py lock --lane auto --stall 30 -- godot --headless --path godot \
#       --script res://tests/qa/scene_stats_run.gd -- --scene=res://skywatch.tscn --out=<dir> [--wait=600] [--settle=120]
#   python tools/check_scene_stats.py <dir> [...]      the ratchet on refused and overlaps (tools/check_scene_stats_baseline.json)
#
# It waits until the tree stops growing (no new node for --settle frames, after at least --wait frames; at most four times
# --wait), so a town that builds over many frames is read whole.
extends SceneTree

const MIN_OVERLAP := 0.5   # m2
const MIN_DEPTH := 0.5     # m: two placements must interpenetrate this far in height (a seat into what a piece stands on is not)
const MOBILE := "(?i)fauna|mech|vehicle|cart|wagon|vessel|boat|ship|barge|ferry|canoe|creature|crowd|mount"
const CELL := 24.0         # m: the grid the pairs are found on
const PIECE := "^(.+)__v(\\d+)"

var scene_path := ""
var out_dir := ""
var wait_frames := 600
var settle := 120
var town: Node = null
var _frame := 0
var _last_count := -1
var _stable := 0
var _rx := RegEx.new()
var _mobile := RegEx.new()


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--scene="):
			scene_path = a.substr(8)
		elif a.begins_with("--out="):
			out_dir = a.substr(6).trim_prefix("\"").trim_suffix("\"")
		elif a.begins_with("--wait="):
			wait_frames = int(a.substr(7))
		elif a.begins_with("--settle="):
			settle = int(a.substr(9))
	if scene_path == "" or out_dir == "":
		printerr("scene_stats_run: --scene=res://<town>.tscn and --out=<dir>, please")
		quit(2)
		return
	_rx.compile(PIECE)
	_mobile.compile(MOBILE)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var ps := load(scene_path) as PackedScene
	if ps == null:
		printerr("scene_stats_run: cannot load ", scene_path)
		quit(2)
		return
	town = ps.instantiate()
	root.add_child(town)
	current_scene = town


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame % 30 != 0:
		return false
	var n := _count(root)
	if n == _last_count:
		_stable += 30
	else:
		_stable = 0
		_last_count = n
	if (_frame >= wait_frames and _stable >= settle) or _frame >= wait_frames * 4:
		_write()
		return true
	return false


func _count(n: Node) -> int:
	var c := 1
	for ch: Node in n.get_children():
		c += _count(ch)
	return c


func town_name() -> String:
	return scene_path.get_file().get_basename()


func kind_of(n: Node) -> String:
	if n.has_meta("krator_piece_record"):
		var rec: Variant = n.get_meta("krator_piece_record")
		if rec is Dictionary:
			for k: String in ["key", "kind", "piece", "def"]:
				if (rec as Dictionary).has(k) and str(rec[k]) != "":
					return str(rec[k])
			if (rec as Dictionary).has("id"):
				return str(rec["id"]).rstrip("0123456789_-")
		return "record"
	var m := _rx.search(String(n.name))
	return m.get_string(1) if m != null else ""


# the placement's drawn bounds in its own frame (a placement inside it excluded)
func _local_bounds(p: Node3D) -> AABB:
	var inv := p.global_transform.affine_inverse()
	var acc := AABB()
	var have := false
	var stack: Array[Node] = [p]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n != p and n is Node3D and kind_of(n) != "":
			continue
		if n is VisualInstance3D and not (n is Light3D) and not (n is GPUParticles3D) and (n as Node3D).is_visible_in_tree():
			var vi := n as VisualInstance3D
			var bb := vi.get_aabb()
			if bb.size != Vector3.ZERO:
				var t: Transform3D = inv * vi.global_transform
				var wb := t * bb
				acc = wb if not have else acc.merge(wb)
				have = true
		for ch: Node in n.get_children():
			stack.append(ch)
	return acc if have else AABB()


func _corners(p: Node3D, bb: AABB) -> PackedVector2Array:
	var out := PackedVector2Array()
	for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		var w: Vector3 = p.global_transform * Vector3(bb.position.x + bb.size.x * c.x, bb.position.y, bb.position.z + bb.size.z * c.y)
		out.append(Vector2(w.x, w.z))
	if _signed_area(out) < 0.0:
		out.reverse()
	return out


static func _signed_area(poly: PackedVector2Array) -> float:
	var s := 0.0
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		s += a.x * b.y - b.x * a.y
	return s * 0.5


static func overlap_area(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var poly := a
	for i in b.size():
		var e0 := b[i]
		var e1 := b[(i + 1) % b.size()]
		var out := PackedVector2Array()
		for k in poly.size():
			var p := poly[k]
			var q := poly[(k + 1) % poly.size()]
			var sp := (e1.x - e0.x) * (p.y - e0.y) - (e1.y - e0.y) * (p.x - e0.x)
			var sq := (e1.x - e0.x) * (q.y - e0.y) - (e1.y - e0.y) * (q.x - e0.x)
			if sp >= 0.0:
				out.append(p)
			if (sp >= 0.0) != (sq >= 0.0):
				out.append(p + (q - p) * (sp / (sp - sq)))
		poly = out
		if poly.size() < 3:
			return 0.0
	return absf(_signed_area(poly))


func _write() -> void:
	var places: Array = []   # [{node, kind, poly, y0, y1, parent}]
	var kinds := {}
	var lights := {"omni": 0, "spot": 0, "directional": 0, "shadowed": 0}
	var animated := {"players": 0, "trees": 0, "particles": 0}
	var meshes := {"nodes": 0, "multimesh_nodes": 0, "multimesh_instances": 0}
	var stack: Array = [[town, -1]]
	while not stack.is_empty():
		var it: Array = stack.pop_back()
		var n: Node = it[0]
		var parent: int = it[1]
		var k := kind_of(n) if n != town else ""
		if k != "" and parent >= 0 and str(places[parent]["kind"]) == k:
			k = ""   # a part of the placement it sits in (a builder marks the hull, the rig and the body with one record)
		if k != "" and n is Node3D:
			kinds[k] = int(kinds.get(k, 0)) + 1
			var bb := _local_bounds(n as Node3D)
			if bb.size.x > 0.05 and bb.size.z > 0.05:
				var y0 := ((n as Node3D).global_transform * bb.position).y
				places.append({"node": n, "kind": k, "poly": _corners(n as Node3D, bb), "y0": y0, "y1": y0 + bb.size.y,
					"parent": parent, "path": str(town.get_path_to(n)), "mobile": _is_mobile(n, k)})
				parent = places.size() - 1
		if n is OmniLight3D:
			lights["omni"] += 1
		elif n is SpotLight3D:
			lights["spot"] += 1
		elif n is DirectionalLight3D:
			lights["directional"] += 1
		if n is Light3D and (n as Light3D).shadow_enabled:
			lights["shadowed"] += 1
		if n is AnimationPlayer:
			animated["players"] += 1
		elif n is AnimationTree:
			animated["trees"] += 1
		elif n is GPUParticles3D or n is CPUParticles3D:
			animated["particles"] += 1
		if n is MeshInstance3D:
			meshes["nodes"] += 1
		elif n is MultiMeshInstance3D:
			meshes["multimesh_nodes"] += 1
			var mm := (n as MultiMeshInstance3D).multimesh
			if mm != null:
				meshes["multimesh_instances"] += mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
		for ch: Node in n.get_children():
			stack.append([ch, parent])

	var overlaps := _overlaps(places)
	var mobile := 0
	for pl: Dictionary in places:
		if pl["mobile"]:
			mobile += 1
	var refused: Variant = null
	if "stats" in town and town.get("stats") is Dictionary:
		var st: Dictionary = town.get("stats")
		for key: Variant in st:
			var ks := str(key).to_lower()
			if (ks.contains("refus") or ks.contains("reject") or ks.contains("skip")) and (st[key] is int or st[key] is float):
				refused = int(refused if refused != null else 0) + int(st[key])
	var doc := {
		"town": town_name(), "scene": scene_path, "frames": _frame, "nodes": _last_count,
		"placements": places.size(), "mobile": mobile, "kinds": kinds, "lights": lights, "animated": animated, "meshes": meshes,
		"refused": refused, "overlaps": overlaps.size(), "overlap_pairs": overlaps.slice(0, 200),
	}
	var f := FileAccess.open(out_dir.path_join("scene_stats.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(doc, " ", false))
	f.close()
	print("scene_stats_run: %s: %d placements of %d kinds, %d lights, %d animated, refused %s, %d overlapping pairs" % [
		town_name(), places.size(), kinds.size(), lights["omni"] + lights["spot"] + lights["directional"],
		animated["players"] + animated["trees"] + animated["particles"], str(refused), overlaps.size()])
	quit(0)


# a placement that moves (fauna, mechs, carts, boats, crowds): counted, never paired, since its footprint is not fixed
func _is_mobile(n: Node, k: String) -> bool:
	if _mobile.search(k) != null:
		return true
	if n.has_meta("krator_piece_record") and n.get_meta("krator_piece_record") is Dictionary:
		var rec: Dictionary = n.get_meta("krator_piece_record")
		if _mobile.search(str(rec.get("family", "")) + " " + str(rec.get("kind", ""))) != null:
			return true
	return not n.find_children("*", "Skeleton3D", true, false).is_empty()


func _ancestor(places: Array, i: int, j: int) -> bool:
	var p: int = places[j]["parent"]
	while p >= 0:
		if p == i:
			return true
		p = places[p]["parent"]
	return false


func _overlaps(places: Array) -> Array:
	var grid := {}
	for i in places.size():
		var poly: PackedVector2Array = places[i]["poly"]
		var lo := poly[0]
		var hi := poly[0]
		for v: Vector2 in poly:
			lo = lo.min(v)
			hi = hi.max(v)
		places[i]["lo"] = lo
		places[i]["hi"] = hi
		for gx in range(floori(lo.x / CELL), floori(hi.x / CELL) + 1):
			for gz in range(floori(lo.y / CELL), floori(hi.y / CELL) + 1):
				var key := Vector2i(gx, gz)
				if not grid.has(key):
					grid[key] = []
				(grid[key] as Array).append(i)
	var seen := {}
	var out: Array = []
	for cell: Vector2i in grid:
		var ids: Array = grid[cell]
		for a in ids.size():
			for b in range(a + 1, ids.size()):
				var i: int = ids[a]
				var j: int = ids[b]
				var pk := Vector2i(mini(i, j), maxi(i, j))
				if seen.has(pk):
					continue
				seen[pk] = true
				var A: Dictionary = places[i]
				var B: Dictionary = places[j]
				if A["hi"].x <= B["lo"].x or B["hi"].x <= A["lo"].x or A["hi"].y <= B["lo"].y or B["hi"].y <= A["lo"].y:
					continue
				if A["mobile"] or B["mobile"]:
					continue
				if minf(float(A["y1"]), float(B["y1"])) - maxf(float(A["y0"]), float(B["y0"])) < MIN_DEPTH:
					continue
				if _ancestor(places, i, j) or _ancestor(places, j, i):
					continue
				var an: Node = A["node"]
				var bn: Node = B["node"]
				if A["kind"] == B["kind"] and (an.get_parent().is_ancestor_of(bn) or bn.get_parent().is_ancestor_of(an)):
					continue   # two parts of one object (a station rig's arm beside its base, both marked with its record)
				var ov := overlap_area(A["poly"], B["poly"])
				if ov > MIN_OVERLAP:
					out.append({"a": A["path"], "b": B["path"], "a_kind": A["kind"], "b_kind": B["kind"], "m2": snappedf(ov, 0.01)})
	out.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x["m2"]) > float(y["m2"]))
	return out
