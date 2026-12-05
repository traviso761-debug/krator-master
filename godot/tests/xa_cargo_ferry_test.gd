# The Xanadu cargo ferry (godot/krator/xa_cargo_ferry.gd), its hold (xa_cargo_hold.gd) and its run at the quays
# (xa_cargo_run.gd on a KratorWatercraftSpline), bound in RideCars.WATERCRAFT_SPECS as `xanadu_cargo_ferry`.
# Checks, each with a negative:
#   - the bounds: the spec's bounds_whd agree with the meshes' extent (a bounds 1 m short fails); the hull 16-18 m by 4-4.4 m,
#     larger than the long-tail ferry (the ferry's own numbers do not pass), its keel at -draft_m (a keel 10 cm high fails)
#   - every face wound clockwise against its normal, the packs' too: 0 inverted (a flipped surface counts)
#   - the hold inside the hull: its walls inside the planking and its ceiling over the keel the length of it (a hold 0.4 m
#     wider is not)
#   - every good's unit within what its pack holds of it (the pack's volume x fill x the good's packed density, CARGO.md),
#     and at least 0.7 of it (a 50 kg sack of grain does not fit)
#   - the hold's rules, on plain data: salt loads to the burden and no further (with no burden it goes on); silk bales fill
#     the room before the burden (a bale more is refused, the weight under the burden); nothing stows on a jar (a floor of
#     jars takes no sack); whole packs only (0.6 of a sack loads nothing); an unknown good is refused; a buried good is got
#     out by restowing, the hold sound after (a buried pack pulled out leaves packs floating: check() says so); check()
#     finds an overlap, a pack over the burden and a stock that disagrees with its packs; the save restores the same hold;
#     the porters' pace (4 porters: 10 packs in a minute; 2: 5)
#   - goods are conserved: a seeded run of loads and unloads between two quays leaves every good's total exact (residual 0;
#     a transfer that drops a pack is caught)
#   - the cargo drawn as stowed: one instance a pack, every instance's box inside the hold over its ceiling, every pack's mesh
#     inside its footprint and height (a pack moved 0.5 m outboard is not)
#   - the sail clears the decks: at the yard's rest and its swing no sail vertex is under 2.1 m over a walkable deck (the yard
#     1.5 m lower does not clear); the awning's crown 2 m over the helm
#   - the decks hold a CharacterBody3D: on a side deck, the poop, the foredeck and the hold's ceiling it stays; the coaming
#     stops a walk into the hold, the rail a walk overboard, and the gangway's port lets a walker through (with no floor the
#     walker falls)
#   - the passenger offsets and the helm are on the deck (an offset over the hold is not)
#   - the pivots exist and all but the gangway move under way; the gangway swings out at a stop (stowed under way)
#   - the run: a spline from quay A to quay B, XaCargoRun serving the vessel: it docks at A and is held there until its order
#     is loaded (without the run it sails with an empty hold), lands its goods at B and takes on B's; every good's ledger
#     balances at every step with the hold counted (left out mid-voyage, it does not)
#   godot --headless --path godot --script res://tests/xa_cargo_ferry_test.gd
extends SceneTree

const C := preload("res://krator/xa_cargo_ferry.gd")
const Hold := preload("res://krator/xa_cargo_hold.gd")
const F := preload("res://krator/xa_longtail_ferry.gd")
const Run := preload("res://krator/xa_cargo_run.gd")
const KEY := "xanadu_cargo_ferry"

var bad := 0
var phase := 0
var frames := 0
var body: AnimatableBody3D
var walker: CharacterBody3D
var spec: Dictionary
var R: RideCars
var walks: Array = []
var wi := 0
var ride_ts: Array = []
var ri := 0
var pose_a := {}
var pivs: Array = []


func ok(name: String, pass_: bool, neg: bool = false) -> void:
	var r := pass_ and not neg
	if not r:
		bad += 1
	print(("PASS  " if r else "FAIL  ") + name + (" (its negative passed)" if neg else ""))


func _initialize() -> void:
	spec = RideCars.WATERCRAFT_SPECS[KEY]
	_bounds()
	_winding()
	_hold_in_hull()
	_hold_rules()
	_conserved()
	_cargo_drawn()
	_sail_clear()
	_run()
	# --- the deck: a body with the hull on it
	body = AnimatableBody3D.new()
	body.name = "Boat"
	root.add_child(body)
	var hl := RideCars.attach_watercraft_hull(body, KEY, true)
	ok("attach_watercraft_hull takes %s (a hull and %d deck colliders)" % [KEY, body.get_child_count()], hl != null and body.get_child_count() > 40)
	walker = CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.25
	cap.height = 1.7
	cs.shape = cap
	cs.position = Vector3(0, 0.85, 0)
	walker.add_child(cs)
	walker.floor_snap_length = 0.2
	root.add_child(walker)
	var dy := C.DECK_Y
	walks = [
		{"name": "a walker on the port side deck stays on it", "from": Vector3(-1.7, dy + 0.02, 0.4), "dir": Vector3.ZERO, "frames": 60, "kind": "stand", "y": dy},
		{"name": "a walker on the poop stays on it", "from": Vector3(0.0, dy + 0.02, -5.6), "dir": Vector3.ZERO, "frames": 60, "kind": "stand", "y": dy},
		{"name": "a walker on the foredeck stays on it", "from": Vector3(0.6, C.fore_y(5.5) + 0.02, 5.5), "dir": Vector3.ZERO, "frames": 60, "kind": "stand", "y": C.fore_y(5.5)},
		{"name": "a walker on the hold's ceiling stays on it", "from": Vector3(0.0, C.HOLD_Y + 0.02, 0.4), "dir": Vector3.ZERO, "frames": 60, "kind": "stand", "y": C.HOLD_Y},
		{"name": "the coaming stops a walk into the hold", "from": Vector3(-1.75, dy + 0.02, 0.4), "dir": Vector3(1, 0, 0), "frames": 120, "kind": "coaming"},
		{"name": "the rail stops a walk overboard", "from": Vector3(-1.7, dy + 0.02, 0.4), "dir": Vector3(-1, 0, 0), "frames": 120, "kind": "rail"},
		{"name": "the gangway's port lets a walker through the starboard rail", "from": Vector3(1.7, dy + 0.02, C.GANG_Z - C.GANG_W * 0.5), "dir": Vector3(1, 0, 0), "frames": 120, "kind": "port"},
		{"name": "(negative) the floors' colliders off: the walker falls through", "from": Vector3(0.0, dy + 0.02, -5.6), "dir": Vector3.ZERO, "frames": 90, "kind": "nofloor"},
	]
	_start_walk()


# ---------------------------------------------------------------------------------------------------------- the craft
func _bounds() -> void:
	var e := C.extent()
	var sz: Vector3 = (e["hi"] as Vector3) - (e["lo"] as Vector3)
	var bw: Array = spec["bounds_whd"]
	var close := func(b: Array) -> bool:
		return absf(sz.x - float(b[0])) < 0.05 and absf(sz.y - float(b[1])) < 0.05 and absf(sz.z - float(b[2])) < 0.05
	print("      measured w %.3f h %.3f d %.3f (spec %s)" % [sz.x, sz.y, sz.z, str(bw)])
	ok("bounds_whd agree with the meshes' extent", close.call(bw), close.call([float(bw[0]), float(bw[1]), float(bw[2]) - 1.0]))
	var hlo: Vector3 = e["hull_lo"]
	var hhi: Vector3 = e["hull_hi"]
	var L := hhi.z - hlo.z
	var W := hhi.x - hlo.x
	var draft := float(spec["draft_m"])
	var ferry: Dictionary = RideCars.WATERCRAFT_SPECS["xanadu_longtail_ferry"]
	var sized := func(l: float, w: float, k: float) -> bool:
		return l >= 16.0 and l <= 18.0 and w >= 4.0 and w <= 4.5 and l > float(ferry["hull_len_m"]) and w > float(ferry["beam_m"]) and absf(k + draft) < 0.01
	print("      hull %.2f m long, %.2f m wide, keel at %.3f m, draft %.2f m (the long-tail ferry %.1f m by %.1f m)" % [L, W, hlo.y, draft, float(ferry["hull_len_m"]), float(ferry["beam_m"])])
	ok("the hull 16-18 m by 4-4.5 m, larger than the long-tail ferry, its keel at -draft", sized.call(L, W, hlo.y),
		sized.call(float(ferry["hull_len_m"]), float(ferry["beam_m"]), hlo.y) or sized.call(L, W, hlo.y + 0.1))


func _winding() -> void:
	var inv := C.inverted()
	var g := C.gather("hull")
	var S = g["fb_red"]
	var flipped: PackedInt32Array = S.i.duplicate()
	for t in range(0, flipped.size(), 3):
		var a: int = flipped[t + 1]
		flipped[t + 1] = flipped[t + 2]
		flipped[t + 2] = a
	S.i = flipped
	ok("every face wound clockwise against its normal, the packs' too (0 inverted; got %d)" % inv, inv == 0, F.inverted_in(g) == 0)


func _hold_in_hull() -> void:
	var inside := func(hw: float) -> bool:
		var z := C.HOLD_Z0 - C.CT
		while z <= C.HOLD_Z1 + C.CT + 1e-4:
			if C.deck_half_width(z, C.HOLD_Y) < hw + C.CT or C.HOLD_Y < C.keel(z) + 0.1:
				print("      at z %.2f the hull's inner half-breadth %.2f, the keel %.2f" % [z, C.deck_half_width(z, C.HOLD_Y), C.keel(z)])
				return false
			z += 0.1
		return true
	ok("the hold's walls inside the planking, its ceiling over the keel, the length of it", inside.call(C.HOLD_HW), inside.call(C.HOLD_HW + 0.4))


func _new_hold() -> RefCounted:
	var hs: Dictionary = spec["hold"]
	var a: Array = hs["lo"]
	var b: Array = hs["hi"]
	return Hold.new(float(hs["cap_kg"]), Vector3(a[0], a[1], a[2]), Vector3(b[0], b[1], b[2]))


func _hold_rules() -> void:
	# every unit within what its pack holds of its good (volume x density), and not a half-empty pack
	var dense := 0
	for g: String in Hold.GOODS.keys():
		var most: float = Hold.pack_m3(Hold.pack_of(g)) * Hold.kg_m3(g)
		if Hold.unit_kg(g) <= most + 1e-6 and Hold.unit_kg(g) >= 0.7 * most:
			dense += 1
		else:
			print("      %s: %.1f kg a %s, which holds %.1f kg of it" % [g, Hold.unit_kg(g), Hold.pack_of(g), most])
	var grain_most: float = Hold.pack_m3("sack") * Hold.kg_m3("grain")
	ok("every good's unit within its pack's volume x its density (%d/%d)" % [dense, Hold.GOODS.size()], dense == Hold.GOODS.size(), 50.0 <= grain_most)
	# the burden: salt until 14 t, and no further
	var h = _new_hold()
	var quay := {"salt": 1000.0}
	var n: int = h.load_now(quay, "salt", 1000)
	var more: int = h.load_now(quay, "salt", 1)
	var h2 = _new_hold()
	h2.cap_kg = 1e9
	var n2: int = h2.load_now({"salt": 1000.0}, "salt", 1000)
	print("      salt: %d sacks, %.0f kg of %.0f, a sack more %d; with no burden %d sacks" % [n, h.kg(), h.cap_kg, more, n2])
	ok("salt loads to the burden and no further (the hold sound)", n == int(floor(h.cap_kg / Hold.unit_kg("salt"))) and more == 0 and h.check().is_empty() and quay["salt"] == 1000.0 - float(n),
		n2 <= n)
	# the room: silk bales fill it before the burden
	var hs = _new_hold()
	var ns: int = hs.load_now({"silk": 1000.0}, "silk", 1000)
	print("      silk: %d bales, %.0f kg of %.0f" % [ns, hs.kg(), hs.cap_kg])
	ok("silk bales fill the room before the burden: a bale more is refused, the weight under it", ns > 50 and not hs.try_stow("silk") and hs.room_kg() > Hold.unit_kg("silk") and hs.check().is_empty(),
		hs.room_kg() <= Hold.unit_kg("silk"))
	# nothing on a jar
	var hj = _new_hold()
	var nj: int = hj.load_now({"honey": 1000.0}, "honey", 1000)
	var hj_one: Dictionary = (hj.packs[0] as Dictionary).duplicate()
	var on_jar: int = hj.load_now({"grain": 10.0}, "grain", 10)
	var hk = _new_hold()
	hk.load_now({"tea": 10.0}, "tea", 1)
	var on_chest: int = hk.load_now({"grain": 10.0}, "grain", 10)
	print("      a floor of %d jars takes %d sacks (a chest takes them: %d)" % [nj, on_jar, on_chest])
	ok("nothing stows on a jar: a floor of jars takes no sack", on_jar == 0 and hj.check().is_empty() and nj > 0 and float(hj_one["y"]) == 0.0, on_chest == 0)
	# whole packs, known goods
	var hw = _new_hold()
	var q6 := {"grain": 0.6, "spice_of_nowhere": 5.0}
	ok("whole packs only: 0.6 of a sack loads nothing", hw.load_now(q6, "grain", 1) == 0 and q6["grain"] == 0.6, hw.load_now({"grain": 1.0}, "grain", 1) == 0)
	ok("an unknown good is refused", hw.load_now(q6, "spice_of_nowhere", 5) == 0 and not hw.try_stow("spice_of_nowhere"), hw.load_now({"tea": 1.0}, "tea", 1) == 0)
	# a buried good: tea on the floor, grain over it; landing the tea restows
	var hb = _new_hold()
	var qb := {"tea": 20.0, "grain": 300.0}
	hb.load_now(qb, "tea", 20)
	hb.load_now(qb, "grain", 200)
	var buried := 0
	for i in hb.packs.size():
		if str(hb.packs[i]["good"]) == "tea" and not hb.is_free(i):
			buried += 1
	var out: int = hb.unload_now(qb, "tea", 20)
	print("      %d of 20 tea chests buried under grain; %d landed; grain aboard %d" % [buried, out, int(hb.units("grain"))])
	var hb2 = _new_hold()
	hb2.load_now({"tea": 20.0}, "tea", 20)
	hb2.load_now({"grain": 300.0}, "grain", 200)
	for i in hb2.packs.size():
		if str(hb2.packs[i]["good"]) == "tea" and not hb2.is_free(i):
			hb2.packs.remove_at(i)
			hb2.stock["tea"] = float(hb2.stock["tea"]) - 1.0
			break
	var floats: Array = hb2.check()
	ok("a buried good is got out by restowing, the hold sound after", buried > 0 and out == 20 and hb.units("grain") == 200.0 and hb.check().is_empty() and qb["tea"] == 20.0,
		floats.is_empty())
	# check() finds the faults
	var hc = _new_hold()
	hc.load_now({"grain": 10.0}, "grain", 10)
	var faults := 0
	var o = Hold.from_dict(hc.to_dict())
	o.packs.append((o.packs[0] as Dictionary).duplicate())
	o.stock["grain"] = float(o.stock["grain"]) + 1.0
	faults += 1 if not o.check().is_empty() else 0
	var o2 = Hold.from_dict(hc.to_dict())
	o2.cap_kg = 100.0
	faults += 1 if not o2.check().is_empty() else 0
	var o3 = Hold.from_dict(hc.to_dict())
	o3.stock["grain"] = 3.0
	faults += 1 if not o3.check().is_empty() else 0
	ok("check() finds an overlap, a pack over the burden and a stock that disagrees with its packs (%d of 3)" % faults, faults == 3, not hc.check().is_empty())
	# the save
	var hd = _new_hold()
	var qd := {"grain": 50.0, "tea": 12.0, "honey": 9.0, "silk": 7.0, "saffron": 5.0}
	for g: String in qd.keys():
		hd.load_now(qd, g, 100)
	var back = Hold.from_dict(JSON.parse_string(JSON.stringify(hd.to_dict())))
	var same: bool = back.packs.size() == hd.packs.size() and back.check().is_empty() and str(back.stock) == str(hd.stock)
	for i in mini(back.packs.size(), hd.packs.size()):
		same = same and str(back.packs[i]) == str(hd.packs[i])
	var back2 = Hold.from_dict(hd.to_dict())
	back2.packs.pop_back()
	ok("the save restores the same hold (%d packs)" % back.packs.size(), same, back2.packs.size() == hd.packs.size())
	# the porters' pace
	var pace := func(porters: int) -> int:
		var hp = _new_hold()
		hp.porters = porters
		var qp := {"grain": 100.0}
		var od := Hold.order({}, {"grain": 50})
		var moved := 0
		for k in 120:
			moved += hp.work(qp, od, 0.5)
		return moved
	var p4: int = pace.call(4)
	var p2: int = pace.call(2)
	print("      a minute's work: %d packs with 4 porters, %d with 2" % [p4, p2])
	ok("the porters' pace: a pack each trip_s / porters (4 porters, 10 packs a minute)", p4 == 10, p2 == 10)


func _total(stores: Array) -> Dictionary:
	var tot := {}
	for s_v: Variant in stores:
		if s_v is Dictionary:
			for g: String in (s_v as Dictionary).keys():
				tot[g] = float(tot.get(g, 0.0)) + float((s_v as Dictionary)[g])
		else:
			(s_v as RefCounted).call("add_to_totals", tot)
	return tot


func _residual(a: Dictionary, b: Dictionary) -> float:
	var m := 0.0
	for g: String in a.keys():
		m = maxf(m, absf(float(a[g]) - float(b.get(g, 0.0))))
	for g: String in b.keys():
		m = maxf(m, absf(float(b[g]) - float(a.get(g, 0.0))))
	return m


func _conserved() -> void:
	var h = _new_hold()
	var A := {"grain": 300.0, "tea": 60.0, "salt": 80.0, "honey": 30.0, "silk": 40.0, "pottery": 25.0}
	var Bq := {"fish": 70.0, "fruit": 60.0, "mats": 50.0, "tools": 30.0, "saffron": 20.0, "brocade": 25.0, "cacao": 60.0, "water": 30.0}
	var open := _total([A, Bq, h])
	var rng := RandomNumberGenerator.new()
	rng.seed = 51205
	var goods: Array = Hold.GOODS.keys()
	var worst := 0.0
	var moved := 0
	for k in 400:
		var g: String = goods[rng.randi() % goods.size()]
		var q: Dictionary = A if rng.randf() < 0.5 else Bq
		var n := rng.randi_range(1, 25)
		if rng.randf() < 0.55:
			moved += h.load_now(q, g, n)
		else:
			moved += h.unload_now(q, g, n)
		worst = maxf(worst, _residual(open, _total([A, Bq, h])))
		if not h.check().is_empty():
			worst = INF
	print("      400 random transfers, %d packs moved, %d aboard (%.0f kg), the worst residual %.6f" % [moved, h.count(), h.kg(), worst])
	# the negative: a transfer that takes from the quay and stows nothing
	var leaky := (A["grain"] as float) - 1.0
	A["grain"] = leaky
	var r2 := _residual(open, _total([A, Bq, h]))
	ok("goods conserved over a seeded run of loads and unloads (residual 0, the hold sound)", worst == 0.0 and moved > 500, r2 == 0.0)


func _cargo_drawn() -> void:
	var e: Dictionary = C.build()
	var hull: Node3D = e["proto"]
	root.add_child(hull)
	var h = C.hold_of(hull)
	var q := {"grain": 60.0, "tea": 18.0, "honey": 12.0, "silk": 10.0, "brocade": 8.0, "pottery": 9.0, "saffron": 6.0,
		"fish": 10.0, "fruit": 10.0, "tools": 8.0, "mats": 10.0, "salt": 20.0, "cacao": 14.0, "water": 6.0}
	for g: String in q.keys():
		h.load_now(q, g, 100)
	C.sync_cargo(hull)
	var n := 0
	var out := 0
	var lo := Vector3(-C.HOLD_HW, C.HOLD_Y - 0.003, C.HOLD_Z0)
	var hi := Vector3(C.HOLD_HW, C.COAM_TOP, C.HOLD_Z1)
	var shifted_out := false
	# (the instances' transforms as sync_cargo gives them: the headless renderer keeps no MultiMesh transforms)
	var xs: Dictionary = C.cargo_xforms(h)
	var drawn := 0
	for mmi_v: Node in hull.get_node("Cargo").get_children():
		var mmi := mmi_v as MultiMeshInstance3D
		drawn += mmi.multimesh.instance_count
		var ab := mmi.multimesh.mesh.get_aabb()
		for xf: Transform3D in (xs[str(mmi.get_meta("good"))] as Array):
			n += 1
			var b := xf * ab
			if b.position.x < lo.x or b.position.y < lo.y or b.position.z < lo.z or b.end.x > hi.x or b.end.y > hi.y or b.end.z > hi.z:
				out += 1
			var b2 := (Transform3D(Basis.IDENTITY, Vector3(0.5, 0, 0)) * xf) * ab
			if b2.end.x > hi.x:
				shifted_out = true
	print("      %d packs stowed, %d instances drawn, %d placed, %d outside the hold" % [h.count(), drawn, n, out])
	ok("the cargo drawn as stowed: one instance a pack, all inside the hold over its ceiling", n == h.count() and drawn == n and n > 100 and out == 0, not shifted_out)
	var fit := 0
	for g: String in Hold.GOODS.keys():
		var P: Dictionary = Hold.PACK[Hold.pack_of(g)]
		var ab2 := C.pack_mesh(g).get_aabb()
		var w := float(P["w"]) * Hold.CELL
		var l := float(P["l"]) * Hold.CELL
		if ab2.position.x >= -w * 0.5 and ab2.end.x <= w * 0.5 and ab2.position.z >= -l * 0.5 and ab2.end.z <= l * 0.5 \
				and ab2.position.y >= -0.001 and ab2.end.y <= float(P["h"]) + 0.004:
			fit += 1
		else:
			print("      %s's mesh %s does not fit %.2f x %.2f x %.2f" % [g, str(ab2), w, float(P["h"]), l])
	ok("every good's pack mesh inside its footprint and height (%d/%d)" % [fit, Hold.GOODS.size()], fit == Hold.GOODS.size())
	hull.queue_free()


## the height of the walkable deck under (x, z), or NAN where there is none (over the hold, outboard, the bow's eyes)
func _deck_at(x: float, z: float) -> float:
	if z < C.ZS + C.TH or z > C.ZB - 0.35:
		return NAN
	if z < C.HOLD_Z0 - C.CT:
		return C.DECK_Y if absf(x) < C.deck_half_width(z, C.DECK_Y) else NAN
	if z <= C.HOLD_Z1 + C.CT:
		return C.DECK_Y if absf(x) > C.HOLD_HW + C.CT and absf(x) < C.deck_half_width(z, C.DECK_Y) else NAN
	return C.fore_y(z) if absf(x) < C.deck_half_width(z, C.fore_y(z)) else NAN


func _sail_clear() -> void:
	var g := C.gather("yard")
	var low := func(dy: float) -> float:
		var m := INF
		for a: float in [-0.16, 0.0, 0.16]:
			var xf := Transform3D(Basis(Vector3.UP, a), Vector3(0.0, C.YARD_Y + dy, C.MAST_Z))
			for mname: String in g.keys():
				for v: Vector3 in g[mname].v:
					var p := xf * v
					var d := _deck_at(p.x, p.z)
					if not is_nan(d):
						m = minf(m, p.y - d)
		return m
	var m0: float = low.call(0.0)
	var m1: float = low.call(-1.5)
	print("      the sail's lowest over a walkable deck: %.2f m (the yard 1.5 m lower: %.2f m)" % [m0, m1])
	ok("the sail clears the decks by 2.1 m at the yard's rest and swing", m0 >= 2.1, m1 >= 2.1)
	var crown := C.awning_y(0.0, C.HELM.z) - C.DECK_Y
	ok("the awning's crown %.2f m over the helm" % crown, crown >= 2.0, C.awning_y(0.0, C.HELM.z) - 0.35 - C.DECK_Y >= 2.0)


# ---------------------------------------------------------------------------------------------------------- the run
func _run() -> void:
	var sp := KratorWatercraftSpline.new()
	sp.auto_step = false
	root.add_child(sp)
	sp.setup({"closed": false, "water_y": 0.0,
		"waypoints": [Vector3(0, 0, 0), Vector3(40, 0, 60), Vector3(0, 0, 120)],
		"vessels": [{"id": "cargo_0", "hull_id": KEY, "speed_mps": 4.0, "start_t": 0.0,
			"quay_stops": [{"t": 0.05, "dwell_s": 5.0, "name": "A"}, {"t": 0.95, "dwell_s": 5.0, "name": "B"}]}]})
	var v: Dictionary = sp.vessel("cargo_0")
	ok("the spline takes the cargo ferry, its walk deck the hold's floor", not v.is_empty() and v["hull"] != null and absf(float(v["deck_y"]) - (C.HOLD_Y - 0.1)) < 1e-4,
		absf(float(v.get("deck_y", 0.0)) - 0.42) < 1e-4)
	var run = Run.new()
	run.auto_step = false
	sp.add_child(run)
	var A := {"grain": 200.0, "tea": 40.0, "salt": 0.0}
	var Bq := {"salt": 120.0, "grain": 0.0, "tea": 0.0}
	run.serve("cargo_0", {"A": {"stock": A, "load": {"grain": 60, "tea": 20}}, "B": {"stock": Bq, "unload": {"grain": 60, "tea": 20}, "load": {"salt": 40}}})
	var dock_log: Array = []
	sp.docked.connect(func(id: String, s: String) -> void: dock_log.append("%s@%s" % [id, s]))
	var h = run.hold("cargo_0")
	var open := _total([A, Bq, h])
	var worst := 0.0
	var aboard_leaving_a := -1
	var gang_out_at_a := false
	var gang_in_under_way := false
	var t := 0.0
	var gp := (v["hull"] as Node3D).find_child("Pivot_Gangway", true, false) as Node3D
	var was := "SAILING"
	var dropped := false
	var r_drop := 0.0
	for k in 6000:
		sp.step(0.5)
		run.step(0.5)
		t += 0.5
		var st := str(v["state"])
		if was == "DWELLING" and st == "SAILING" and aboard_leaving_a < 0:
			aboard_leaving_a = h.count()
		if st == "DWELLING" and str(v["at_stop"]) == "A" and t > 20.0 and absf(gp.rotation.y) < 0.05:
			gang_out_at_a = true
		if st == "SAILING" and float(v["dist_m"]) > 40.0 and absf(gp.rotation.y + PI * 0.5) < 0.05:
			gang_in_under_way = true
		was = st
		var tot := _total([A, Bq, h])
		worst = maxf(worst, _residual(open, tot))
		if st == "SAILING" and not dropped and h.count() > 0:
			dropped = true
			r_drop = _residual(open, _total([A, Bq]))
		if run.visits.size() >= 2 and st == "SAILING":
			break
	print("      docked %s; %.0f s; aboard leaving A %d; A %s; B %s; aboard %s; visits %s" % [str(dock_log), t, aboard_leaving_a, str(A), str(Bq), str(h.stock), str(run.visits)])
	ok("the run holds the vessel at A until its order is loaded (80 packs aboard leaving A)", aboard_leaving_a == 80)
	ok("at B the goods are landed and B's taken on (B: 60 grain, 20 tea; aboard 40 salt)", Bq["grain"] == 60.0 and Bq["tea"] == 20.0 and Bq["salt"] == 80.0 and h.units("salt") == 40.0 and h.units("grain") == 0.0 and h.count() == 40)
	ok("every good balances at every step with the hold counted (worst residual %.6f)" % worst, worst == 0.0 and h.check().is_empty(), r_drop == 0.0)
	ok("the gangway swings out at the quay and is stowed under way", gang_out_at_a and gang_in_under_way)
	# the negative: the same voyage without the run: the vessel sails from A with nothing aboard
	var sp2 := KratorWatercraftSpline.new()
	sp2.auto_step = false
	root.add_child(sp2)
	sp2.setup({"closed": false, "water_y": 0.0,
		"waypoints": [Vector3(0, 0, 0), Vector3(40, 0, 60), Vector3(0, 0, 120)],
		"vessels": [{"id": "cargo_1", "hull_id": KEY, "speed_mps": 4.0, "start_t": 0.0,
			"quay_stops": [{"t": 0.05, "dwell_s": 5.0, "name": "A"}, {"t": 0.95, "dwell_s": 5.0, "name": "B"}]}]})
	var v2: Dictionary = sp2.vessel("cargo_1")
	var dwelt := -1.0
	var at_a := 0.0
	for k in 200:
		sp2.step(0.5)
		if str(v2["state"]) == "DWELLING":
			at_a += 0.5
		elif at_a > 0.0:
			dwelt = at_a
			break
	print("      without the run it lay at A %.1f s and sailed with %d aboard" % [dwelt, C.hold_of(v2["hull"]).count()])
	ok("(control) without the run the vessel sails from A when its 5 s dwell is out, its hold empty", dwelt > 0.0 and dwelt <= 6.0 and C.hold_of(v2["hull"]).count() == 0)
	sp.queue_free()
	sp2.queue_free()


# ---------------------------------------------------------------------------------------------------------- the walks
func _start_walk() -> void:
	var w: Dictionary = walks[wi]
	if str(w["kind"]) == "nofloor":
		for c: Node in body.get_children():
			if c is CollisionShape3D:
				(c as CollisionShape3D).disabled = true
	walker.position = w["from"]
	walker.velocity = Vector3.ZERO
	frames = 0


func _physics_process(delta: float) -> bool:
	if phase == 0:
		var w: Dictionary = walks[wi]
		var vel: Vector3 = (w["dir"] as Vector3) * 1.4
		walker.velocity = Vector3(vel.x, walker.velocity.y - 9.8 * delta, vel.z)
		walker.move_and_slide()
		frames += 1
		if frames >= int(w["frames"]):
			var p := walker.global_position
			var on_deck := absf(p.y - C.DECK_Y) < 0.05
			match str(w["kind"]):
				"stand":
					print("      at %s" % str(p))
					ok(str(w["name"]), absf(p.y - float(w["y"])) < 0.05 and p.distance_to(w["from"]) < 0.2)
				"coaming":
					print("      stopped at x %.2f (the coaming's outer face %.2f)" % [p.x, -C.HOLD_HW - C.CT])
					ok(str(w["name"]), p.x < -C.HOLD_HW - C.CT and on_deck)
				"rail":
					print("      stopped at x %.2f" % p.x)
					ok(str(w["name"]), p.x > -C.deck_half_width(0.4, C.DECK_Y) and on_deck)
				"port":
					print("      walked to x %.2f, y %.2f" % [p.x, p.y])
					ok(str(w["name"]), p.x > C.deck_half_width(C.GANG_Z, C.DECK_Y) + 0.1)
				"nofloor":
					print("      fell to y %.2f" % p.y)
					ok("the decks hold a walker (its negative: no floors, it falls)", true, not (p.y < C.DECK_Y - 0.5))
			wi += 1
			frames = 0
			if wi >= walks.size():
				phase = 1
				for c: Node in body.get_children():
					if c is CollisionShape3D:
						(c as CollisionShape3D).disabled = false
				walker.global_position = Vector3(50, 50, 50)
			else:
				_start_walk()
		return false
	if phase == 1:
		frames += 1
		if frames > 3:
			_offsets()
			_ride()
		return false
	if phase == 3:
		var e: Array = ride_ts[ri]
		R.set_time(float(e[0]))
		if str(e[1]) == "a":
			for p: String in pivs:
				pose_a[p] = (R.cars[0]["hull"] as Node3D).find_child(p, true, false).transform
		ri += 1
		if ri >= ride_ts.size():
			_ride_end()
		return false
	return phase == 2


func _deck_hit(p: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.6, 0), p - Vector3(0, 0.6, 0))
	q.exclude = [walker.get_rid()]
	var hit := root.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty() or hit["collider"] != body:
		return NAN
	return (hit["position"] as Vector3).y


func _offsets() -> void:
	var all := true
	var pts: Array = (spec["passenger_offsets"] as Array).duplicate()
	pts.append(spec["helm_offset"])
	for p: Vector3 in pts:
		var y := _deck_hit(p)
		if is_nan(y) or absf(y - C.DECK_Y) > 0.02:
			all = false
			print("      off the deck: %s" % str(p))
	var over_hold := _deck_hit(Vector3(0.0, C.DECK_Y, 0.4))
	ok("the passenger offsets and the helm are on the deck", all, not is_nan(over_hold) and absf(over_hold - C.DECK_Y) < 0.02)


func _ride() -> void:
	var src := {"id": "cargo.test", "kind": "ferry", "name": "test",
		"track": {"pts": [[0.0, 0.0, 0.0], [0.0, 0.0, 400.0]], "cum": [0.0, 400.0], "len": 400.0},
		"timeline": {"period": 120.0, "phase": 0.0, "segments": [
			{"dur": 30.0, "from": 20.0, "to": 20.0, "ease": "smooth", "name": "stop:a"},
			{"dur": 60.0, "from": 20.0, "to": 380.0, "ease": "linear", "name": "run"},
			{"dur": 30.0, "from": 380.0, "to": 380.0, "ease": "smooth", "name": "stop:b"}]},
		"cars": [{"k": 0, "off": 0.0, "b": 4.0, "sealed": false, "hull": KEY, "doors": [], "seats": [], "stand": []}],
		"stops": {}, "doorLag": 3.0, "doorClose": 3.0}
	var M := {"ride": {"sources": [src]}, "walk": {"frames": [{"id": "cargo.test.0", "source": {"ride": "cargo.test", "k": 0},
		"floors": [], "blocks": [], "vessel": KEY, "add_deck_collider": true}]}}
	R = RideCars.build(M)
	root.add_child(R)
	var h: Node3D = R.cars[0]["hull"]
	pivs = spec["pivots"]
	var found := 0
	for p: String in pivs:
		if h.find_child(p, true, false) != null:
			found += 1
	ok("the craft has its %d pivots" % pivs.size(), found == pivs.size(), h.find_child("Pivot_Propeller", true, false) != null)
	ride_ts = [[40.0, ""], [40.2, "a"]]
	for k in 20:
		ride_ts.append([40.2 + 0.25 * float(k + 1), ""])
	ri = 0
	phase = 3


func _ride_end() -> void:
	var h: Node3D = R.cars[0]["hull"]
	var moved := 0
	var gang_moved := false
	for p: String in pivs:
		var same: bool = h.find_child(p, true, false).transform.is_equal_approx(pose_a[p])
		if p == "Pivot_Gangway":
			gang_moved = not same
			continue
		if not same:
			moved += 1
		else:
			print("      did not move: " + p)
	ok("every pivot but the gangway moves under way (%d/%d)" % [moved, pivs.size() - 1], moved == pivs.size() - 1, gang_moved)
	phase = 2
	print("%s: %d failed" % ["xa_cargo_ferry_test", bad])
	quit(1 if bad > 0 else 0)
