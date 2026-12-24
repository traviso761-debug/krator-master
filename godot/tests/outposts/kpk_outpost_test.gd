extends SceneTree
## KPkOutpost (krator/outposts/kpk_outpost.gd): the Building and Placement Kit as the hand of a player settlement.
## Each check has its negative: the rule refuses where it should and lets the same piece through where it should not.
##   godot --headless --path godot -s res://tests/outposts/kpk_outpost_test.gd
## Prints KPK OUTPOST PASS / FAIL n. The harbour's checks run only with the licensed packs (KThirdParty.licensed_present).

const KTP := preload("res://krator/kthirdparty.gd")
const CAMP := "ps-camp"
var fails := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", what)


func _mk(store: Dictionary, oplog: Array = []) -> Array:
	var B := KModBuilder.new(20261215)
	B.apply({"op": "ADD", "id": CAMP, "rec": {"id": CAMP, "state": "active", "place": {"x": 0.0, "z": 0.0, "r": 60.0}}})
	B.oplog = oplog
	# a house's lot as KModBuilder keeps it (only what the rules read)
	B.houses["ph-test"] = {"id": "ph-test", "outpost": CAMP, "at": {"x": 20.0, "z": 0.0, "ry": 0.0}, "lot": {"w": 10.0, "d": 8.0}}
	var K := KPkOutpost.new(B, CAMP, store)
	K.water_at = func(_x: float, z: float) -> bool: return z < -42.0
	var P := PKBuilder.new()
	K.attach(P)
	return [B, K, P]


func _initialize() -> void:
	var licensed := KTP.licensed_present()
	var parts := _mk({"timber": 5000, "marble": 20000, "iron": 200})
	var B: KModBuilder = parts[0]
	var K: KPkOutpost = parts[1]
	var P: PKBuilder = parts[2]
	var cat := K.catalog()
	check(cat.get_buildable(&"medieval/Prop_Crate") != null, "the medieval crate is in the catalogue")
	check(cat.get_buildable(&"egypt-harbour/Dock_Wood_Plain_3X2") != null if licensed else cat.get_buildable(&"egypt-harbour/Dock_Wood_Plain_3X2") == null,
		"the harbour's docks follow the licensed packs")
	var crate := cat.get_buildable(&"medieval/Prop_Crate")
	var fence := cat.get_buildable(&"medieval/Prop_WoodenFence_Single")
	var ckg := int(crate.cost[&"timber"])
	check(ckg > 5 and ckg < 400, "a crate costs a crate's timber (%d kg)" % ckg)

	# placed: an op, the store paid
	var r := P.place_at(crate, Vector3(0, 0, 10), 30.0)
	check(r.ok, "a crate in the camp is placed (%s)" % r.reason)
	check(B.oplog.size() == 1 and String(B.oplog[0]["op"]) == "PIECE_ADD" and String(B.oplog[0]["id"]) == "pp-1", "its PIECE_ADD op is logged")
	check(int(K.store["timber"]) == 5000 - ckg, "the store paid its timber")

	# the claim: refused outside, the same piece accepted inside
	r = P.place_at(crate, Vector3(0, 0, 70))
	check(not r.ok and r.reason == &"outside_claim", "outside the claim is refused (%s)" % r.reason)
	r = P.place_at(crate, Vector3(0, 0, 55))
	check(r.ok, "inside the claim's edge is accepted (%s)" % r.reason)

	# a house's lot
	r = P.place_at(fence, Vector3(20, 0, 1))
	check(not r.ok and r.reason == &"on_a_house", "on a house's lot is refused (%s)" % r.reason)
	r = P.place_at(fence, Vector3(20, 0, 8))
	check(r.ok, "beside the house's lot is accepted (%s)" % r.reason)

	# water: a crate off it, a dock on it
	r = P.place_at(crate, Vector3(0, 0, -50))
	check(not r.ok and r.reason == &"wrong_zone", "a crate on the water is refused (%s)" % r.reason)
	if licensed:
		var dock := cat.get_buildable(&"egypt-harbour/Dock_Wood_Plain_3X2")
		r = P.place_at(dock, Vector3(0, 0, -50))
		check(r.ok, "a dock on the water is placed (%s)" % r.reason)
		if r.ok:
			check(absf(r.placements[0].get_box().get_aabb().end.y - KPkOutpost.DOCK_DECK) < 0.01, "its deck stands DOCK_DECK above the water")
		r = P.place_at(dock, Vector3(-20, 0, 20))
		check(not r.ok and r.reason == &"wrong_zone", "a dock on land is refused (%s)" % r.reason)

	# overlap (the kit's own rule)
	r = P.place_at(crate, Vector3(0, 0, 10))
	check(not r.ok and r.reason == &"overlap", "a crate on the first crate is refused (%s)" % r.reason)

	# the bill: refused when the store cannot pay, nothing logged
	var n0 := B.oplog.size()
	var t0 := int(K.store["timber"])
	K.store["timber"] = 1
	r = P.place_at(crate, Vector3(-10, 0, 10))
	check(not r.ok and r.reason == &"cannot_afford" and B.oplog.size() == n0, "an empty store refuses, and logs nothing (%s)" % r.reason)
	K.store["timber"] = t0
	r = P.place_at(crate, Vector3(-10, 0, 10))
	check(r.ok and B.oplog.size() == n0 + 1, "the same crate with the timber back is placed")

	# undo: a PIECE_REMOVE, paid back in full
	var t1 := int(K.store["timber"])
	P.undo()
	check(String(B.oplog.back()["op"]) == "PIECE_REMOVE" and int(K.store["timber"]) == t1 + ckg, "undo logs a PIECE_REMOVE and pays back the crate")

	# a house may not be planned on a piece
	var lot_on := [Vector2(-2, 8), Vector2(2, 8), Vector2(2, 12), Vector2(-2, 12)]
	var lot_off := [Vector2(-40, 20), Vector2(-36, 20), Vector2(-36, 24), Vector2(-40, 24)]
	check(K.clear_of(lot_on, P) != "" and K.clear_of(lot_off, P) == "", "a house's lot over a piece is refused, a clear one is not")

	# remove (demolish): the piece's refund share
	var uid := K.uid_of("pp-1")
	var t2 := int(K.store["timber"])
	var rr := P.remove(uid)
	check(rr.ok and int(K.store["timber"]) == t2 + int(round(ckg * 0.8)) and String(B.oplog.back()["op"]) == "PIECE_REMOVE",
		"demolishing gives back its share (%d of %d)" % [int(K.store["timber"]) - t2, ckg])

	# the save: replayed into an empty builder, the same pieces at the same poses, nothing paid
	var live := KPkOutpost.fold(B.oplog, CAMP)
	var parts2 := _mk({}, B.oplog.duplicate(true))
	var K2: KPkOutpost = parts2[1]
	var P2: PKBuilder = parts2[2]
	var bad := K2.replay(P2, (parts2[0] as KModBuilder).oplog)
	check(bad.is_empty(), "the save replays without refusals %s" % [bad])
	check(P2.layout.get_all().size() == live.size() and live.size() == P.layout.get_all().size(),
		"the replay has the live pieces (%d, %d, %d)" % [P2.layout.get_all().size(), live.size(), P.layout.get_all().size()])
	var same := true
	for id: String in live:
		var a := P.layout.get_piece(K.uid_of(id))
		var b := P2.layout.get_piece(K2.uid_of(id))
		if a == null or b == null or a.position.distance_to(b.position) > 0.01 or absf(a.angle - b.angle) > 0.01:
			same = false
	check(same, "every replayed piece stands where it stood")
	check((parts2[0] as KModBuilder).oplog.size() == B.oplog.size(), "a replay logs nothing")
	var any_id: String = live.keys()[0]
	var p2 := P2.layout.get_piece(K2.uid_of(any_id))
	check(p2 != null and p2.paid == P.layout.get_piece(K.uid_of(any_id)).paid, "a replayed piece keeps what it was paid")
	# its negative: a log with a piece moved onto the house is refused on replay
	var hacked: Array = B.oplog.duplicate(true)
	hacked.append({"op": "PIECE_MOVE", "id": live.keys()[0], "at": [20.0, 0.0, 0.0], "ry": 0.0, "flip": false, "day": 2})
	var parts3 := _mk({}, hacked)
	check(not (parts3[1] as KPkOutpost).replay(parts3[2], hacked).is_empty(), "a log that puts a piece on a house is refused on replay")

	print("kpk outpost: ops %d, pieces %d, store %s" % [B.oplog.size(), live.size(), K.store])
	print("KPK OUTPOST PASS" if fails == 0 else "KPK OUTPOST FAIL %d" % fails)
	quit(0 if fails == 0 else 1)
