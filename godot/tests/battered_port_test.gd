extends SceneTree
## Bè-tõ-pò's headless test (settlements/battered-port/PLAN-GODOT.md; Esper's harness shape, godot/tests/esper_test.gd):
##   & <godot> --headless --path godot --script res://tests/battered_port_test.gd
## The data, the ground (its rings' seams, the Kettle's water), the town (every laid lot placed, none floating or buried
## more than 0.5 m, the exiles' dress), the plants (crowns on their trunks), the walker (rim street, down the cliff stair,
## onto the quay; held by a house's walls and a hoist's shaft), no box people, and the sim's books and beds when the sim
## layer is there. Every check prints PASS or FAIL; any FAIL exits 1.

const DATA := "res://data/battered-port/"
const REQUIRED_FILES := ["ground.json", "near.bin", "mid.bin", "wide.bin", "battered-port-laid.json"]

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var missing: Array = []
	for f: String in REQUIRED_FILES:
		if not FileAccess.file_exists(DATA + f):
			missing.append(f)
	for f2: String in ["res://battered_port.tscn", "res://data/kits/eternian.glb", "res://data/vehicles/ringsea.glb", "res://data/vehicles/catalog-props.glb"]:
		if not FileAccess.file_exists(f2):
			missing.append(f2)
	ok("the port's data, kits and scene are present", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://battered_port.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	print("scene ready in ", Time.get_ticks_msec() - t0, " ms")
	var m: Dictionary = scene.get("metrics")
	var keys: Array = m.keys()
	keys.sort()
	var parts: Array = []
	for k: String in keys:
		if k.begins_with("ms_") or k.ends_with("_ms"):
			parts.append("%s %s" % [k, str(m[k])])
	print("  load: ", ", ".join(parts))


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_town()
		_check_dress()
		_check_works()
		_check_flora()
		_check_interiors()
		_check_people()
	if frame == 5:
		_start_route()
	if frame > 5 and _phase != "":
		_step()
	if _phase == "done" or frame > 9000:
		if _phase != "done":
			ok("the walks finished", false, "phase %s at frame %d" % [_phase, frame])
		_finish()
		return true
	return false


# ------------------------------------------------------------------------------------------------------------ the ground
func _check_ground() -> void:
	var g: RefCounted = scene.get("ground")
	var m: Dictionary = scene.get("metrics")
	ok("the ground loads and builds (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)))
	var hn: float = float(g.get("h_near"))
	var hm: float = float(g.get("h_mid"))
	var worst := 0.0
	var worst_at := Vector2.ZERO
	for s: float in [-1.0, 1.0]:
		for t in range(-int(hn) + 50, int(hn) - 49, 50):
			for ax in range(2):
				var e: float = (hn - 6.0) * s
				var x: float = e if ax == 0 else float(t)
				var z: float = float(t) if ax == 0 else e
				var d: float = absf(float(g.call("_near_at", x, z)) - float(g.call("_mid_at", x, z)))
				if d > worst:
					worst = d
					worst_at = Vector2(x, z)
	ok("the near and mid rings meet within the skirt's 8 m (worst %.2f m at %s)" % [worst, str(worst_at)], worst < 6.0)
	var worst2 := 0.0
	if not (g.get("wide") as PackedFloat32Array).is_empty():
		for s: float in [-1.0, 1.0]:
			for t in range(-int(hm) + 400, int(hm) - 399, 400):
				var e2: float = (hm - 40.0) * s
				worst2 = maxf(worst2, absf(float(g.call("_mid_at", e2, float(t))) - float(g.call("_wide_at", e2, float(t)))))
				worst2 = maxf(worst2, absf(float(g.call("_mid_at", float(t), e2)) - float(g.call("_wide_at", float(t), e2))))
		ok("the mid and wide rings meet within 25 m (worst %.2f m)" % worst2, worst2 < 25.0)
	var bad := 0
	for zi in range(-40, 41, 2):
		for xi in range(-40, 41, 2):
			var h: float = g.height_at(xi * 50.0, zi * 50.0)
			if is_nan(h) or h < -400.0 or h > 1500.0:
				bad += 1
	ok("no NaN or wild heights over 4 km (%d bad)" % bad, bad == 0)
	# the Kettle: water drawn over it, its floor under the sea's level
	var lakes: Array = g.get("lakes")
	var sea: Dictionary = {}
	for L_v: Variant in lakes:
		sea = L_v
	var laid: Dictionary = (scene.get("town") as RefCounted).get("laid")
	var k: Dictionary = laid.get("kettle", {})
	var kx: float = float(k.get("x", 0.0))
	var kz: float = float(k.get("z", 90.0))
	var wr: Node = scene.get("water_root")
	var water_nodes := _count_class(wr, "MeshInstance3D")
	ok("the Kettle's water is there (%d water nodes, level %.1f m over a %.1f m floor at the Kettle's centre)" % [water_nodes, float(sea.get("level", INF)), g.height_at(kx, kz)],
		water_nodes >= 1 and not sea.is_empty() and g.height_at(kx, kz) < float(sea.get("level", -INF)) - 2.0)
	var st: Dictionary = scene.get("stats")
	print("  ground: %d chunks, %.2f M tris; the vault's mouth cut %d triangles" % [int(st.get("ground_chunks", 0)), float(st.get("ground_tris", 0)) / 1e6, int(st.get("vault_ground_cut", 0))])


# ------------------------------------------------------------------------------------------------------------ the town
func _check_town() -> void:
	var t: RefCounted = scene.get("town")
	var st: Dictionary = scene.get("stats")
	var laid: Dictionary = t.get("laid")
	var want: int = (laid["lots"] as Array).size()
	ok("every laid lot is placed (%d of %d; %d as kit pieces, %d massing; %d ms)" % [int(st.get("lots_placed", 0)), want, int(st.get("kit_lots", 0)), int(st.get("massing_lots", 0)), int((scene.get("metrics") as Dictionary).get("town_ms", -1))],
		int(st.get("lots_placed", 0)) == want and int(st.get("massing_lots", 0)) == 0)
	var floating: Array = []
	var buried: Array = []
	var g: RefCounted = scene.get("ground")
	for L_v: Variant in (t.call("_plan_lots") as Array):
		var L: Dictionary = L_v
		var seat := str(L.get("seat", ""))
		var y: float = float(L["y"])
		if seat == "vault":
			# on the gallery or the cave's floor, under the dome
			# (a lot at the cave's edge, past the dome's ellipse, stands in the gallery under the hood: the crown bounds it)
			var V: Dictionary = t.get("vault")
			var roof: float = float(t.call("vault_roof_y", float(L["x"]), float(L["z"])))
			if not is_finite(roof) or roof < y:
				roof = maxf(roof if is_finite(roof) else -INF, float(V.get("crownY", V.get("floorY", -6.5) + 12.0)))
			if y < float(V.get("floorY", -6.5)) - 0.5 or y > roof:
				floating.append("%s(vault y %.1f)" % [L["id"], y])
			continue
		# its footprint's ground again, independently: the 3 x 3 lattice and the centre
		var lo: float = float(L["lo"])
		var hi: float = float(L["hi"])
		var sup: float = float(L.get("plinth", 0.0))
		if y - lo > 0.15 and sup < y - lo - 0.05:
			floating.append("%s(+%.2f)" % [L["id"], y - lo])
		if hi - y > 0.5 + 1e-3:
			buried.append("%s(-%.2f)" % [L["id"], hi - y])
		var hc: float = g.height_at(float(L["x"]), float(L["z"]))
		if hc - y > 0.5 + 1e-3 and seat != "pier":
			buried.append("%s(centre -%.2f)" % [L["id"], hc - y])
	ok("no lot floats: every one over its ground stands on a terrace (%d not)" % floating.size(), floating.is_empty(), ", ".join(floating.slice(0, 8)))
	ok("no lot is buried more than 0.5 m (%d are)" % buried.size(), buried.is_empty(), ", ".join(buried.slice(0, 8)))
	print("  terraces: %d plinths, %d over 8 m; data faults: %s" % [int(st.get("plinths", 0)), int(st.get("tall_plinths", 0)), str(t.get("faults"))])
	var mi_cap := _count_class(scene.get_node("EsperWorld/TownRoot"), "MeshInstance3D")
	var by_part: Array = []
	for ch in scene.get_node("EsperWorld/TownRoot").get_children():
		by_part.append("%s %d" % [ch.name, _count_class(ch, "MeshInstance3D")])
		for ch2 in ch.get_children():
			var c2 := _count_class(ch2, "MeshInstance3D")
			if c2 > 40:
				by_part.append("  %s/%s %d" % [ch.name, ch2.name, c2])
	print("  town MeshInstance3D by part: ", ", ".join(by_part))
	print("  lots moved off the cliff stair: ", st.get("lots_off_stairs", []), "; faults: ", t.get("faults"))
	print("  town: %d MeshInstance3D, %d colliders, %d street strips, %d stair steps" % [mi_cap, int(st.get("colliders", 0)), int(st.get("street_strips", 0)), int(st.get("stair_steps", 0))])


func _check_dress() -> void:
	var t: RefCounted = scene.get("town")
	var st: Dictionary = scene.get("stats")
	var city: KratorMultikitCity = t.get("city")
	var masks_left := 0
	var gold_left := 0
	for pk: String in city.protos.keys():
		var P: Dictionary = city.protos[pk]
		var lm: Dictionary = (P.get("meta", {}) as Dictionary).get("lighting", {})
		var tops: Array = []
		for po_v: Variant in (lm.get("portals", []) as Array):
			var po: Dictionary = po_v
			if str(po.get("kind", "door")) == "door":
				var p: Vector3 = t.call("_v3", po["pos"])
				tops.append(Vector3(p.x, p.y + float(po.get("h", 2.4)), p.z))
		var stone_mats := {}
		for S_v: Variant in (P["surfaces"] as Array):
			var S: Dictionary = S_v
			var fam := str(S.get("fam", ""))
			if fam in ["stone", "block", "paving", "lime", "brick"]:
				stone_mats[S.get("material")] = true
		for S_v: Variant in (P["surfaces"] as Array):
			var S: Dictionary = S_v
			var fam := str(S.get("fam", ""))
			if (fam == "gold" or fam == "gilt") and not stone_mats.has(S.get("material")):
				gold_left += 1
			if not (fam in ["terracotta", "lead"]) or tops.is_empty():
				continue
			var arr: Array = S["arrays"]
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
			for ti in range(0, I.size(), 3):
				var c: Vector3 = (V[I[ti]] + V[I[ti + 1]] + V[I[ti + 2]]) / 3.0
				for s_v: Variant in tops:
					var s: Vector3 = s_v
					if Vector2(c.x - s.x, c.z - s.z).length() < 0.5 and c.y > s.y + 0.3 and c.y < s.y + 1.0:
						masks_left += 1
						break
	ok("every ancestor-mask lintel is blank (%d masks cut, a chiselled slab each; %d mask triangles left)" % [int(st.get("masks_blanked", 0)), masks_left],
		int(st.get("masks_blanked", 0)) > 0 and masks_left == 0)
	ok("no Heirs' gold on the exiles' houses (%d gilt surfaces turned to stone, %d left)" % [int(st.get("gold_surfaces", 0)), gold_left], gold_left == 0)


func _check_works() -> void:
	var t: RefCounted = scene.get("town")
	var st: Dictionary = scene.get("stats")
	var hs: Array = t.get("hoist_recs")
	var rigs := 0
	for H_v: Variant in hs:
		if bool((H_v as Dictionary).get("rig", false)):
			rigs += 1
	ok("four hoists with their winding rigs (%d hoists, %d rigs, %d crossings of the stair)" % [hs.size(), rigs, int(st.get("hoist_crossings", 0))], hs.size() == 4 and rigs == 4)
	ok("the four cisterns and the gong (%d cisterns, gong %s)" % [int(st.get("cisterns", 0)), str(scene.find_child("TsunamiGong", true, false) != null)],
		int(st.get("cisterns", 0)) == 4 and scene.find_child("TsunamiGong", true, false) != null)
	ok("the sea vault: its shell, the mouth's ground cut and its collision put back (%d triangles cut)" % int(st.get("vault_ground_cut", 0)),
		scene.find_child("VaultShell", true, false) != null and int(st.get("vault_ground_cut", 0)) > 0 and scene.find_child("VaultHoleGround", true, false) != null)
	var hb: RefCounted = scene.get("harbour")
	var hst: Dictionary = hb.get("stats")
	var laid: Dictionary = t.get("laid")
	# (a berth the sim's ships use is left to bp_ships.gd: no static hull doubles a moving one)
	ok("the berths' hulls and the boom (%d of %d hulls drawn, %d left to the sim's ships, %d hoisted, %d links, %d balks; swapped %s; missing %s)" % [int(hst.get("vessels", 0)), (laid.get("berths", []) as Array).size(),
		int(hst.get("left_to_sim", 0)), int(hst.get("hoisted", 0)), int(hst.get("boom_links", 0)), int(hst.get("balks", 0)), str(hst.get("swapped")), str(hst.get("missing"))],
		int(hst.get("vessels", 0)) + int(hst.get("left_to_sim", 0)) == (laid.get("berths", []) as Array).size() and int(hst.get("boom_links", 0)) > 100)
	# the sim's calls: the boom lowered and raised, a lot burnt
	t.call("set_boom", false)
	var sunk: bool = not (hb.get("boom_nodes") as Array).is_empty() and ((hb.get("boom_nodes") as Array)[0] as Node3D).position.y < -1.0
	t.call("set_boom", true)
	var burn_id := ""
	for L_v: Variant in (t.call("_plan_lots") as Array):
		if str((L_v as Dictionary).get("district", "")) == "D3" and not (t.get("walk_in_lots") as Dictionary).has(str((L_v as Dictionary)["id"])):
			burn_id = str((L_v as Dictionary)["id"])
			break
	var b1: bool = burn_id != "" and bool(t.call("burn_lot", burn_id))
	var b2: bool = burn_id != "" and bool(t.call("burn_lot", burn_id))
	ok("the sim's hooks: the boom lowers and rises, a lot burns once (%s)" % burn_id, sunk and b1 and not b2 and ((hb.get("boom_nodes") as Array)[0] as Node3D).position.y == 0.0,
		"boom sunk %s, burnt %s, again %s, %s" % [sunk, b1, b2, str(st.get("burn_miss", ""))])
	var vf: float = float(scene.call("height_at", float((t.get("vault") as Dictionary).get("cx", 0.0)), float((t.get("vault") as Dictionary).get("cz", 0.0))))
	ok("height_at in the vault is its gallery floor (%.1f m)" % vf, absf(vf - float((t.get("vault") as Dictionary).get("galleryY", 5.2))) < 0.01)


func _check_flora() -> void:
	var st: Dictionary = scene.get("stats")
	var fl: Node = scene.get("flora")
	if fl == null:
		ok("the isle's plants", false, "no flora")
		return
	var fs: Dictionary = fl.get("stats")
	var kept: int = int(fs.get("trunks_grounded_kept", 0))
	var crowned: int = int(fs.get("trunks_crowned", 0))
	print("  flora: %s" % JSON.stringify(fs))
	ok("the isle's plants are laid off the town (%d of %d instances on %d tiles, %d nodes, %d ms)" % [int(fs.get("items_kept", 0)), int(fs.get("items_in", 0)), int(fs.get("tiles", 0)), int(fs.get("nodes", 0)), int(fs.get("ms", -1))],
		int(fs.get("items_kept", 0)) > 5000 and int(fs.get("tiles", 0)) == 9)
	ok("no bare stems: a crown on nearly every grounded trunk laid (%d of %d; %d crowns with no trunk dropped)" % [crowned, kept, int(fs.get("crowns_orphan", 0))],
		kept > 0 and float(crowned) / float(kept) > 0.85)
	# nothing of the plants stands on a lot or a way: every flora instance's cell is free of the town
	var on_town := 0
	var checked := 0
	for mmi_v in fl.get_children():
		var mmi := mmi_v as MultiMeshInstance3D
		if mmi == null:
			continue
		var mm := mmi.multimesh
		for i in range(0, mm.instance_count, 7):
			var p := mm.get_instance_transform(i).origin
			checked += 1
			if bool(fl.call("_occupied", p.x, p.z)):
				on_town += 1
	ok("no plant grows in the town's lots and ways (%d of %d sampled)" % [on_town, checked], on_town * 50 <= checked)


func _check_interiors() -> void:
	var it: RefCounted = scene.get("interiors")
	if it == null:
		ok("the interiors", false, "none built")
		return
	var s: Dictionary = it.get("stats")
	var rooms: Dictionary = s.get("rooms", {})
	ok("the Council's counting-court and a factor's house are furnished (%d pieces in %d rooms, %d dropped %s, missing %s)" % [int(s.get("pieces", 0)), rooms.size(), int(s.get("dropped", 0)), str(s.get("dropped_keys", [])), str(s.get("missing", []))],
		rooms.has("council") and rooms.has("factor") and int(s.get("pieces", 0)) >= 20 and (s.get("missing", []) as Array).is_empty())


func _check_people() -> void:
	var sim: Node = scene.get("sim")
	var pr: Node = scene.get_node("EsperWorld/PeopleRoot")
	if sim == null:
		ok("no placeholder box NPCs (no sim layer yet: %d meshes under the people)" % _count_class(pr, "MeshInstance3D"), _count_class(pr, "MeshInstance3D") == 0)
		print("  sim: res://battered_port/bp_sim_layer.gd not present; its ledger and beds are not checked")
		return
	var sm: Dictionary = sim.get("metrics")
	ok("no placeholder box NPCs (%d)" % int(sm.get("box_npcs_vis", -1)), int(sm.get("box_npcs_vis", 1)) == 0)
	if sim.has_method("reset_ledger"):
		sim.call("reset_ledger")
	var d0: float = floor(float(sim.get("clock_min")) / 1440.0)
	var off_bed := -1
	var asleep := 0
	for hstep in range(1, 27):
		sim.call("step_minutes", (d0 + 1.0) * 1440.0 + float(hstep) * 60.0 - float(sim.get("clock_min")))
		if hstep == 2:
			off_bed = int(sim.call("off_bed_sleepers")) if sim.has_method("off_bed_sleepers") else -1
			for c_v: Variant in (sim.get("citizens") as Array):
				if str((c_v as Dictionary).get("act", "")) == "SLEEP":
					asleep += 1
	ok("at 2 in the night nobody sleeps off a bed (%d asleep, %d off a bed)" % [asleep, off_bed], off_bed == 0)
	if sim.has_method("get_ledger_report"):
		var rep: Dictionary = sim.call("get_ledger_report")
		ok("the ledger closes: goods residual %.5f, money %.5f" % [float(rep.get("max_abs_residual", INF)), float(rep.get("money_residual", INF))], bool(rep.get("ok", false)))


# ------------------------------------------------------------------------------------------------------------ the walks
## 1. the route: from a rim street to the head of the cliff stair, down its flights, onto the quay
## 2. a house: the walker pushed into a house's wall for 3 s must stay outside it
## 3. a hoist: pushed across a hoist's shaft for 3 s, it must stay on its own side of the parapet
var _phase := ""
var _pts: Array = []
var _quay: Dictionary = {}     # the quay lot the walk ends on (an et_quay landmark on the cove front)
var _pi := 0
var _frames := 0
var _push := {}


## a walker's straight line (1.2 m either side) clear of every lot's box
func _clear_of_lots(lots: Array, a: Vector2, b: Vector2) -> bool:
	var n := maxi(1, int(ceil(a.distance_to(b))))
	var side := (b - a).orthogonal().normalized() if a.distance_to(b) > 0.01 else Vector2.ZERO
	for i in range(n + 1):
		for o: float in [-1.2, 0.0, 1.2]:
			var p := a.lerp(b, float(i) / float(n)) + side * o
			for L_v: Variant in lots:
				var L: Dictionary = L_v
				var ry := float(L.get("ry", 0.0))
				var dx := p.x - float(L["x"])
				var dz := p.y - float(L["z"])
				if absf(dx * cos(ry) - dz * sin(ry)) < float(L["w"]) * 0.5 and absf(dx * sin(ry) + dz * cos(ry)) < float(L["d"]) * 0.5:
					return false
	return true


func _start_route() -> void:
	var t: RefCounted = scene.get("town")
	var prof: Array = t.get("stair_prof")
	if prof.is_empty():
		ok("the cliff stair is built", false)
		_phase = "house"
		_start_house()
		return
	var a := Vector2(float(prof[0][0]), float(prof[0][1]))
	var b := Vector2(float(prof[1][0]), float(prof[1][1]))
	var d := (b - a).normalized()
	var sh: Vector4 = scene.call("stair_head")
	_pts = [Vector2(sh.x, sh.z), a + d * 1.0]
	for i in range(3, prof.size(), 3):
		_pts.append(Vector2(float(prof[i][0]), float(prof[i][1])))
	var e := Vector2(float(prof[-1][0]), float(prof[-1][1]))
	_pts.append(e)
	# out onto the quay: the stair ends on the Hoist-Foot Service Way (z -168), whose fronts are built up; along it to the
	# nearest gap where a straight walk down to the quay (z -118) is clear of every lot, then down, then along the quay
	var lots: Array = (t.get("laid") as Dictionary).get("lots", [])
	# off the stair's end first (its rails run along its sides), on in its last flight's direction
	var fd := (e - Vector2(float(prof[-4][0]), float(prof[-4][1]))).normalized()
	e = e + fd * 3.0
	_pts.append(e)
	var gx := e.x
	for k in range(0, 61):
		var x := e.x + (float((k + 1) / 2) * 2.0) * (1.0 if k % 2 == 1 else -1.0)
		if _clear_of_lots(lots, Vector2(e.x, e.y), Vector2(x, e.y)) and _clear_of_lots(lots, Vector2(x, e.y), Vector2(x, -118.0)):
			gx = x
			break
	if gx != e.x:
		_pts.append(Vector2(gx, e.y))
	# then to the nearest quay: along its rock-cut yard's apron to its middle, at the quay's own level (the quay is a built
	# landmark with its own collision: the walk ends at its back, on the yard floor beside it)
	var best := INF
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if str(L.get("key", "")) == "et_quay" and absf(float(L["x"]) - gx) < best:
			best = absf(float(L["x"]) - gx)
			_quay = L
	if _quay.is_empty():
		ok("the cove has a quay to walk onto (an et_quay lot in the laid town)", false)
		_phase = "house"
		_start_house()
		return
	var qx: float = float(_quay["x"])
	var qz: float = float(_quay["z"])
	var back: float = qz - float(_quay["d"]) * 0.5 - 2.0
	_pts.append(Vector2(gx, back))
	_pts.append(Vector2(qx, back))
	_pi = 1
	_frames = 0
	_phase = "route"
	scene.call("_place_walker", (_pts[0] as Vector2).x, (_pts[0] as Vector2).y)
	var w: CharacterBody3D = scene.get("walker")
	print("  route: %d waypoints from %s (y %.1f) to %s" % [_pts.size(), str(_pts[0]), w.global_position.y, str(_pts[-1])])


func _drive(w: CharacterBody3D, dir: Vector2, spd: float) -> void:
	scene.set("yaw", atan2(-dir.x, -dir.y))
	w.velocity = Vector3(dir.x * spd, -2.0, dir.y * spd)
	w.move_and_slide()


func _step() -> void:
	var w: CharacterBody3D = scene.get("walker")
	_frames += 1
	var p := Vector2(w.global_position.x, w.global_position.z)
	match _phase:
		"route":
			var tgt: Vector2 = _pts[_pi]
			if p.distance_to(tgt) < 1.5:
				_pi += 1
				if _pi >= _pts.size():
					var g: float = float(scene.call("height_at", p.x, p.y))
					# at the quay: within its span, at most 3 m behind its back, and on its level (its floor y, within a metre)
					var behind: float = (float(_quay["z"]) - float(_quay["d"]) * 0.5) - p.y
					var at_quay: bool = absf(p.x - float(_quay["x"])) < float(_quay["w"]) * 0.5 and behind > -0.5 and behind < 3.0 \
						and absf(w.global_position.y - float(_quay["y"])) < 1.0
					ok("the walker goes from the rim street down the cliff stair to the quay %s (%d frames; ends at %s, %.1f m, the quay's floor %.1f, %.1f over the ground)" % [str(_quay["id"]), _frames, str(p), w.global_position.y, float(_quay["y"]), w.global_position.y - g],
						at_quay and w.global_position.y - g < 1.5)
					_phase = "house"
					_start_house()
					return
				tgt = _pts[_pi]
			_drive(w, (tgt - p).normalized(), 6.0)
			if _frames > 5200:
				ok("the walker goes from the rim street down the cliff stair onto the quay", false, "stuck at %s (y %.1f) heading for waypoint %d %s%s" % [str(p), w.global_position.y, _pi, str(tgt), _hits(w)])
				_phase = "house"
				_start_house()
		"house", "hoist":
			_drive(w, _push["dir"], 6.0)
			if _frames >= 180:
				var depth: float = (p - (_push["face"] as Vector2)).dot(_push["dir"] as Vector2)
				ok(str(_push["name"]) + " (%.2f m past the face after 3 s of pushing)" % depth, depth < 0.05, str(p))
				if _phase == "house":
					_phase = "hoist"
					_start_hoist()
				else:
					_phase = "done"


func _hits(w: CharacterBody3D) -> String:
	var hit := ""
	for ci in range(w.get_slide_collision_count()):
		var kc := w.get_slide_collision(ci)
		var cn: Node = kc.get_collider() as Node
		hit += " | %s/%s shape %d at %s n %s" % [str(cn.get_parent().name) if cn != null and cn.get_parent() != null else "?", str(cn.name) if cn != null else "?", kc.get_collider_shape_index(), str(kc.get_position()), str(kc.get_normal())]
	return hit


## a rim house on level ground (no plinth), the walker set 4 m off its front and pushed straight at it
func _start_house() -> void:
	var t: RefCounted = scene.get("town")
	var best := {}
	for L_v: Variant in (t.call("_plan_lots") as Array):
		var L: Dictionary = L_v
		if str(L.get("district", "")) in ["D2", "D3", "D4"] and float(L.get("plinth", 1.0)) < 0.2 and not (t.get("walk_in_lots") as Dictionary).has(str(L["id"])) and float(L.get("d", 0.0)) > 6.0:
			best = L
			break
	if best.is_empty():
		ok("a house's walls hold the walker", false, "no level house found")
		_phase = "hoist"
		_start_hoist()
		return
	var ry: float = float(best.get("ry", 0.0))
	var dims: Dictionary = t.call("_kit_dims", "eternian", str(best["key"]))
	var hd: float = float(dims.get("d", best["d"])) * 0.46
	var fwd := Vector2(sin(ry), cos(ry))
	var c := Vector2(float(best["x"]), float(best["z"]))
	var face := c + fwd * hd
	_push = {"name": "a house's walls hold the walker (%s %s)" % [best["id"], best["key"]], "dir": -fwd, "face": face}
	var s := face + fwd * 4.0
	scene.call("_place_walker", s.x, s.y)
	_frames = 0


## Hoist 3's shaft halfway up: the walker beside its east parapet, pushed west across it
func _start_hoist() -> void:
	var t: RefCounted = scene.get("town")
	var hs: Array = t.get("hoist_recs")
	if hs.size() < 3:
		_phase = "done"
		return
	var H: Dictionary = hs[2]
	var prof: Array = H["prof"]
	var x: float = float(H["x"])
	# where the bed lies on the cliff (not up on its piers, which a walker passes under)
	var k: int = int(prof.size() * 0.4)
	var best := INF
	for i in range(int(prof.size() * 0.2), int(prof.size() * 0.8)):
		var gap: float = float(prof[i][1]) - float(scene.call("height_at", x + 4.4, float(prof[i][0])))
		if absf(gap) < best and int(i) % 2 == 1:
			best = absf(gap)
			k = i
	var z: float = float(prof[k][0])
	var face := Vector2(x + 2.6 + 0.2, z)
	_push = {"name": "a hoist's shaft holds the walker (%s at z %.0f)" % [H["id"], z], "dir": Vector2(-1, 0), "face": face}
	scene.call("_place_walker", x + 4.4, z)
	_frames = 0


func _count_class(n: Node, cls: String) -> int:
	if n == null:
		return 0
	var c := 1 if n.is_class(cls) else 0
	for ch in n.get_children():
		c += _count_class(ch, cls)
	return c


func _finish() -> void:
	print("battered_port_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
