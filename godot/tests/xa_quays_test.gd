extends SceneTree
## The Xanadu towns' low quays (kits/xanadu xa_quay, seated by xanadu/xa_shore.gd) on every town's own laid plan and ground,
## headless, no kit pack needed; each check with a negative (the quays as they were seated before 2026-12-26):
##   - a quay's origin is its lake's level, so its boats float, and there is water under them;
##   - no ground stands over its paving, and once slid to its berth it is clear of the town's other lots and moored boats;
##   - it faces the lake: the ground behind it is higher than the bed before it;
##   - a walker on the land behind it walks onto its deck (its landing's own colliders, the quay's, the ground's).
##   python3 tools/harness.py lock --desc "quays" --lane auto --stall 60 -- godot --headless --path godot --script res://tests/xa_quays_test.gd
## The south isles' and the lake towns' ground in the open world is the drawn bake (git-ignored): the lake towns are checked
## on their page ground (xanadu-lake/ground), the east isle on its platform, the bay and west isles for their level alone.

const XaShore := preload("res://xanadu/xa_shore.gd")
const Plans := preload("res://tests/xa_quays_plans.gd")
const LAKE := -520.0
const WET := 0.2          # the least water under a boat's hull that keeps it off a dry bed (its draught is XaShore.KEEL)
const OLD := {"erehwon": 2.4, "pher": 1.3, "lightwall": 1.25, "lower": 1.4, "lake": 1.2, "theodiga": 0.3, "gihon": 2.2, "south": 1.6}

var passes := 0
var fails := 0


func ok(label: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("PASS  " if good else "FAIL  ", label, "" if detail == "" else "  (" + detail + ")")


func corners(L: Dictionary, hw: float, z0: float, z1: float) -> PackedVector2Array:
	var c := cos(float(L.get("ry", 0.0)))
	var s := sin(float(L.get("ry", 0.0)))
	var out := PackedVector2Array()
	for q: Vector2 in [Vector2(-hw, z0), Vector2(hw, z0), Vector2(hw, z1), Vector2(-hw, z1)]:
		out.append(Vector2(float(L["x"]) + q.x * c + q.y * s, float(L["z"]) - q.x * s + q.y * c))
	return out


## a boat laid without its size: the kit's (xa_launch 5 x 15, xa_dugout 2 x 7, a barge 9 x 30)
func _dim(L: Dictionary, k: String) -> float:
	if L.has(k):
		return float(L[k])
	var key := str(L.get("key", ""))
	var s := Vector2(9.0, 30.0) if key.contains("barge") else (Vector2(2.0, 7.0) if key.contains("dugout") else Vector2(5.0, 15.0))
	return s.x if k == "w" else s.y


func hits(Q: Dictionary) -> Array:
	var me := corners(Q["L"], XaShore.half_l(Q["L"]), -XaShore.HALF_D, XaShore.BOAT_Z)
	var out: Array = []
	for L: Dictionary in (Q["lots"] as Array) + (Q["boats"] as Array):
		if str(L.get("id", "")) == str(Q["L"].get("id", "?")) or Vector2(float(L["x"]) - float(Q["L"]["x"]), float(L["z"]) - float(Q["L"]["z"])).length() > 60.0:
			continue
		if Geometry2D.intersect_polygons(me, corners(L, _dim(L, "w") * 0.45, -_dim(L, "d") * 0.45, _dim(L, "d") * 0.45)).size() > 0:
			out.append(str(L.get("id", L.get("key", "?"))))
	return out


## a body on the ground, `run` m behind the quay, walked at the lake: true once it stands on the deck
func walk(Q: Dictionary, L: Dictionary, landed: bool, at: Vector3) -> bool:
	var root := Node3D.new()
	root.position = at
	get_root().add_child(root)
	var town := Node3D.new()          # the quay's frame's origin at the root, the lake at 0
	town.position = -Vector3(float(L["x"]), float(L["y"]) if landed else float(Q["level"]), float(L["z"]))
	root.add_child(town)
	var h: Callable = Q["h"]
	var gb := StaticBody3D.new()
	var hs := HeightMapShape3D.new()
	hs.map_width = 97
	hs.map_depth = 97
	var md := PackedFloat32Array()
	for j in 97:
		for i in 97:
			md.append(float(h.call(float(L["x"]) + i - 48.0, float(L["z"]) + j - 48.0)) - float(Q["level"]))
	hs.map_data = md
	var gc := CollisionShape3D.new()
	gc.shape = hs
	gb.add_child(gc)
	root.add_child(gb)
	var qb := StaticBody3D.new()
	town.add_child(qb)
	XaShore.add_quay_colliders(L, qb)
	var A := {"d": 0.0}
	if landed:
		XaShore.build_landings(town, [L], h)
		A = XaShore.landing(L, h)
	var f := Vector3(sin(float(L["ry"])), 0.0, cos(float(L["ry"])))
	var start := -f * (XaShore.HALF_D + float(A["d"]) + 4.0)
	var w := CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.7
	cs.shape = cap
	cs.position.y = 0.85
	w.add_child(cs)
	w.floor_max_angle = deg_to_rad(50.0)
	w.floor_snap_length = 0.4
	root.add_child(w)
	var gy := float(h.call(float(L["x"]) + start.x, float(L["z"]) + start.z)) - float(Q["level"])
	w.position = Vector3(start.x, gy + 0.6, start.z)
	await physics_frame
	await physics_frame
	var got := false
	for i in 900:
		w.velocity = Vector3(f.x * 4.0, w.velocity.y - 9.8 / 60.0 if not w.is_on_floor() else 0.0, f.z * 4.0)
		w.move_and_slide()
		var p := w.position.dot(f)
		if p > -3.0:
			got = absf(w.position.y - (float(L["y"]) - float(Q["level"]) + XaShore.DECK)) < 0.25
			break
		if i % 30 == 29:
			await physics_frame
	root.free()
	return got


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var plans := Plans.new()
	plans.gather()
	var quays: Array = plans.quays
	for L: Dictionary in plans.level_only:
		ok("%s: the quay's origin is the lake's level" % L["id"], absf(float(L["y"]) - LAKE) < 0.05, str(L["y"]))
	ok("every town's quays are read (46 in all, 2 of them level alone here)", quays.size() == 44, "%d" % quays.size())
	var bad := {"level": [], "dry": [], "buried": [], "hit": [], "back": [], "walk": []}
	var old := {"air": 0, "berth": 0, "walk": 0}
	var n := 0
	for Q: Dictionary in quays:
		var L: Dictionary = Q["L"]
		var h: Callable = Q["h"]
		var id := str(L["id"])
		if absf(float(L["y"]) - float(Q["level"])) > 0.05:
			bad["level"].append("%s %.2f" % [id, float(L["y"]) - float(Q["level"])])
		var B0 := XaShore.berth(L, h)
		if float(B0["earth"]) > XaShore.DECK or float(B0["bed"]) > -WET:
			old["berth"] += 1
		var slide := float(XaShore.seat_quays([L], h)[0])
		var B := XaShore.berth(L, h)
		var A := XaShore.landing(L, h)
		if float(B["bed"]) > -WET:
			bad["dry"].append("%s %.2f" % [id, B["bed"]])
		if float(B["earth"]) > XaShore.DECK:
			bad["buried"].append("%s %.2f" % [id, B["earth"]])
		if XaShore._over(L, h, 0.0, -16.0) < XaShore._over(L, h, 0.0, 8.0):
			bad["back"].append(id)
		var H := hits(Q)
		if not H.is_empty():
			bad["hit"].append("%s: %s" % [id, H])
		if not await walk(Q, L, true, Vector3(n * 200.0, 0.0, 0.0)):
			bad["walk"].append(id)
		var R: Dictionary = Q["raw"]
		R["y"] = float(Q["level"]) + float(OLD[Q["town"]])
		if XaShore.KEEL < float(OLD[Q["town"]]):
			old["air"] += 1
		if not await walk(Q, R, false, Vector3(n * 200.0, 0.0, 400.0)):
			old["walk"] += 1
		print("      %-26s slid %4.1f  bed %5.2f  earth %5.2f  landing %4.1f m to %5.2f %s" % [id, slide, B["bed"], B["earth"], A["d"], A["y"], "" if A["ok"] else "NOT REACHED"])
		n += 1
	for c: Array in [["level", "every quay's origin is its lake's level: its boats float"], ["dry", "there is water under every quay's boats"],
			["buried", "no ground stands over a quay's paving"], ["hit", "a quay at its berth is clear of the town's lots and boats"],
			["back", "every quay faces its lake"], ["walk", "a walker from the land stands on every quay's deck"]]:
		ok(str(c[1]), (bad[c[0]] as Array).is_empty(), str(bad[c[0]]) if not (bad[c[0]] as Array).is_empty() else "%d quays" % quays.size())
	ok("  negative: seated as before, boats hang in the air", int(old["air"]) >= 40, "%d of %d" % [old["air"], quays.size()])
	ok("  negative: lowered where they stood, quays are buried or their boats aground", int(old["berth"]) > 10, "%d" % old["berth"])
	ok("  negative: seated as before with no landing, decks are not walked onto", int(old["walk"]) > 10, "%d" % old["walk"])
	print("\n=== XANADU QUAYS: %d passed, %d failed ===  (%.1f s)" % [passes, fails, Time.get_ticks_msec() / 1000.0])
	quit(1 if fails > 0 else 0)
