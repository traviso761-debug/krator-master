extends RefCounted
## Bè-tõ-pò's harbour (settlements/battered-port/PLAN-GODOT.md section 2): the berthed vessels and the chain boom.
##   vessels   the laid berths (battered-port-laid.json `berths`): each vessel's Ring Sea stand-in (`rsKey`, kits/ringsea through
##             krator/vehicles_loader.gd, only the hulls used prepared) at its laid length; on the water at the Kettle's moorings
##             and in the sea vault (origin at the waterline), or up on a hoist's cradle (bp_town.gd's hoist records: the hull's
##             keel on the cradle's deck, its draft above it). A box collider a hull. A stand-in far off the laid length (a
##             barge for a skiff) gives way to the nearest Ring Sea hull of that kind
##   the boom  the feeder dike's nickel-steel chain across the jaws' throat (extras.boom): links alternating flat and edge-on
##             along its sag, on timber balks every 8 m that float it, made fast to the jaw towers' piers (bp_town.gd)

const EsTown := preload("res://esper/es_town.gd")
const COL := "ringsea"
## a hull kind's fallback when the laid stand-in is far off its length
const KIND_FALLBACK := {"bpDeltaSkiff": "izizLighter", "bpBlockadeLugger": "vothDhow"}

var loader: KratorVehiclesLoader = null
const SIM_LAYER := "res://battered_port/bp_sim_layer.gd"
var boom_nodes: Array = []
var stats := {"left_to_sim": 0, "vessels": 0, "hoisted": 0, "boom_links": 0, "balks": 0, "missing": [], "swapped": []}
var placed: Array = []   # [{id, key, pos: Vector3, ry, s, where}]


func build(parent: Node3D, town: RefCounted) -> void:
	var t0 := Time.get_ticks_msec()
	var laid: Dictionary = town.get("laid")
	var root := Node3D.new()
	root.name = "Harbour"
	parent.add_child(root)
	_build_boom(root, town, laid)
	_build_vessels(root, town, laid)
	stats["ms"] = Time.get_ticks_msec() - t0


func _meta(key: String) -> Dictionary:
	var P: Dictionary = loader.get_proto(COL, key, 0)
	return P.get("meta", {}) if not P.is_empty() else {}


func _build_vessels(root: Node3D, town: RefCounted, laid: Dictionary) -> void:
	var berths: Array = laid.get("berths", [])
	if berths.is_empty():
		return
	# the stand-ins' sizes come from the pack's json before the glb is read (so only the hulls drawn are prepared)
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/vehicles/ringsea.glb.json"))
	var protos: Dictionary = (doc as Dictionary).get("prototypes", {}) if doc is Dictionary else {}
	var hoists := {}
	for h_v: Variant in (town.get("hoist_recs") as Array):
		hoists[str((h_v as Dictionary)["id"])] = h_v
	var recs: Array = []
	# with the sim layer present its ships (bp_ships.gd) come and go at the trade lines' berths: no static hull there
	var line_berths := {}
	if ResourceLoader.exists(SIM_LAYER):
		var consts: Dictionary = (load(SIM_LAYER) as GDScript).get_script_constant_map()
		for v_v: Variant in (consts.get("LINE_BERTHS", {}) as Dictionary).values():
			for bid_v: Variant in (v_v as Array):
				line_berths[str(bid_v)] = true
	for b_v: Variant in berths:
		var B: Dictionary = b_v
		if line_berths.has(str(B.get("id", ""))):
			stats["left_to_sim"] = int(stats.get("left_to_sim", 0)) + 1
			continue
		var V: Dictionary = B.get("vessel", {})
		var key := str(V.get("rsKey", ""))
		var L: float = float(V.get("L", 18.0))
		var m: Dictionary = protos.get(key + "#0", {})
		var d: float = float(m.get("d", L))
		if m.is_empty() or L / maxf(d, 0.1) < 0.55:
			var fb := str(KIND_FALLBACK.get(str(V.get("kind", "")), ""))
			if fb != "" and protos.has(fb + "#0"):
				(stats["swapped"] as Array).append("%s %s->%s" % [V.get("id", "?"), key, fb])
				key = fb
				m = protos[fb + "#0"]
				d = float(m.get("d", L))
		if m.is_empty():
			(stats["missing"] as Array).append(key)
			continue
		var s: float = clampf(L / maxf(d, 0.1), 0.55, 1.15)
		var ry: float = float(B.get("ry", 0.0))
		var pos := Vector3(float(B["x"]), float(B.get("y", 0.0)), float(B["z"]))
		var where := str(B.get("where", "kettle"))
		if where == "hoist" and hoists.has(str(B.get("hoist", ""))):
			var H: Dictionary = hoists[str(B["hoist"])]
			if H.has("cradle"):
				var c: Vector3 = H["cradle"]
				# the keel on the deck: the hull's lowest point (bounds' y0 = -draft) set on the cradle's planks
				pos = Vector3(c.x, c.y + 0.18 + float(m.get("draft", 1.0)) * s, c.z)
				ry = 0.0
				stats["hoisted"] += 1
		recs.append({"id": str(V.get("id", "")), "key": key, "pos": pos, "ry": ry, "s": s, "where": where, "m": m})
	loader = KratorVehiclesLoader.new("res://data/vehicles")
	for r_v: Variant in recs:
		loader.only_protos["%s:%s#0" % [COL, str((r_v as Dictionary)["key"])]] = true
	if not loader.ensure_collection(COL):
		stats["error"] = "ringsea not loaded"
		return
	var by_key := {}
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		if not by_key.has(r["key"]):
			by_key[r["key"]] = []
		var bs := Basis(Vector3.UP, float(r["ry"])).scaled(Vector3.ONE * float(r["s"]))
		(by_key[r["key"]] as Array).append(Transform3D(bs, r["pos"]))
		placed.append({"id": r["id"], "key": r["key"], "pos": r["pos"], "ry": r["ry"], "s": r["s"], "where": r["where"]})
	var body := StaticBody3D.new()
	body.name = "HullColliders"
	root.add_child(body)
	for key: String in by_key.keys():
		var P: Dictionary = loader.get_proto(COL, key, 0)
		if P.is_empty():
			(stats["missing"] as Array).append(key)
			continue
		var xfs: Array = by_key[key]
		var si := 0
		for s_v: Variant in (P["surfaces"] as Array):
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = (s_v as Dictionary)["array_mesh"]
			mm.instance_count = xfs.size()
			for i in range(xfs.size()):
				mm.set_instance_transform(i, xfs[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_s%d" % [key, si]
			mmi.multimesh = mm
			mmi.visibility_range_end = 1400.0
			root.add_child(mmi)
			si += 1
		var bd: Array = (P["meta"] as Dictionary).get("bounds", [-2, -1, -6, 2, 3, 6])
		for xf_v: Variant in xfs:
			var xf: Transform3D = xf_v
			var sc: float = xf.basis.get_scale().x
			var lo := Vector3(float(bd[0]), float(bd[1]), float(bd[2])) * sc
			var hi := Vector3(float(bd[3]), float((P["meta"] as Dictionary).get("deckY", 1.0)), float(bd[5])) * sc
			var cs := CollisionShape3D.new()
			var box := BoxShape3D.new()
			box.size = Vector3(hi.x - lo.x, maxf(0.4, hi.y - lo.y), hi.z - lo.z)
			cs.shape = box
			var rot := xf.basis.orthonormalized()
			cs.transform = Transform3D(rot, xf.origin + rot * ((lo + hi) * 0.5))
			body.add_child(cs)
		stats["vessels"] += xfs.size()


## the boom: links of 0.62 m pitch along the catenary from a to b (its sag laid), every other link turned edge-on; a balk
## (a timber log across the chain, floating it) every `balks.every` m
func _build_boom(root: Node3D, town: RefCounted, laid: Dictionary) -> void:
	var ex: Dictionary = laid.get("extras", {}) if laid.get("extras") is Dictionary else {}
	if not (ex.get("boom") is Dictionary):
		return
	var B: Dictionary = ex["boom"]
	var a := Vector3(float(B["a"][0]), float(B.get("y", 1.2)), float(B["a"][1]))
	var b := Vector3(float(B["b"][0]), float(B.get("y", 1.2)), float(B["b"][1]))
	# the ends made fast up the towers' piers, the middle sagging to the floats
	a.y += 2.5
	b.y += 2.5
	var sag: float = float(B.get("sag", 0.35)) * 10.0
	var span: float = a.distance_to(b)
	var dir := (b - a).normalized()
	var side := Vector3.UP.cross(dir).normalized()
	var iron: Material = town.call("lib_mat", "metal.iron.pitted", 0.8)
	var timber: Material = town.call("lib_mat", "wood.weathered_brown_planks", 1.4)
	var mb := EsTown.MeshBuild.new()
	var pitch := 0.62
	var n: int = int(span / pitch)
	var P := func(t: float) -> Vector3:
		var p: Vector3 = a.lerp(b, t)
		p.y -= sag * 4.0 * t * (1.0 - t)
		return p
	for i in range(n):
		var t0 := float(i) / n
		var t1 := float(i + 1) / n
		var p0: Vector3 = P.call(t0)
		var p1: Vector3 = P.call(t1)
		var c := (p0 + p1) * 0.5
		var z := (p1 - p0).normalized()
		var x := side if i % 2 == 0 else z.cross(side).normalized()
		var y := z.cross(x).normalized()
		x = y.cross(z).normalized()
		# a link: two side bars and two end bars (an open oval in boxes), 0.09 m stock
		var hl := pitch * 0.62
		var hw := 0.2
		var st := 0.045
		mb.box(c + x * hw, Vector3(st, st, hl), Basis(x, y, z))
		mb.box(c - x * hw, Vector3(st, st, hl), Basis(x, y, z))
		mb.box(c + z * (hl - st), Vector3(hw, st, st), Basis(x, y, z))
		mb.box(c - z * (hl - st), Vector3(hw, st, st), Basis(x, y, z))
		stats["boom_links"] += 1
	var mi := MeshInstance3D.new()
	mi.name = "BoomChain"
	mi.mesh = mb.mesh(iron)
	mi.visibility_range_end = 900.0
	root.add_child(mi)
	var bal: Dictionary = B.get("balks", {})
	var every: float = float(bal.get("every", 8.0))
	var lb := EsTown.MeshBuild.new()
	var u: float = float(bal.get("from", -52.0))
	var u_end: float = float(bal.get("to", 52.0))
	var mid := (a + b) * 0.5
	while u <= u_end + 1e-3:
		var t: float = clampf(0.5 + u / span, 0.0, 1.0)
		var p: Vector3 = P.call(t)
		var c2 := Vector3(mid.x + dir.x * u, 0.12, mid.z + dir.z * u)
		# the log floats at the waterline, the chain stapled over it: an octagonal log 0.36 m round, 5 m across the chain
		var r := 0.36
		for k in range(8):
			var a0 := TAU * k / 8.0
			var a1 := TAU * (k + 1) / 8.0
			var o0 := Vector3.UP * (sin(a0) * r) + dir * (cos(a0) * r)
			var o1 := Vector3.UP * (sin(a1) * r) + dir * (cos(a1) * r)
			var nn := (Vector3.UP * sin((a0 + a1) * 0.5) + dir * cos((a0 + a1) * 0.5)).normalized()
			lb.quad(c2 - side * 2.5 + o0, c2 + side * 2.5 + o0, c2 + side * 2.5 + o1, c2 - side * 2.5 + o1, nn)
		# the staple: a short iron strap from the log's top up to the chain where it sags onto it
		mb.box((c2 + Vector3(0, r, 0) + p) * 0.5, Vector3(0.05, maxf(0.05, (p.y - c2.y - r) * 0.5), 0.05), Basis.IDENTITY)
		stats["balks"] += 1
		u += every
	var lmi := MeshInstance3D.new()
	lmi.name = "BoomBalks"
	lmi.mesh = lb.mesh(timber)
	lmi.visibility_range_end = 900.0
	root.add_child(lmi)
	boom_nodes = [mi, lmi]
	# the staples were added after the chain's mesh was made: remake it with them
	mi.mesh = mb.mesh(iron)


## the boom raised (taut at the waterline, as drawn) or lowered (sunk 4 m, to the throat's bed, for a ship to pass over it)
func set_boom(up: bool) -> void:
	for n_v: Variant in boom_nodes:
		if is_instance_valid(n_v):
			(n_v as Node3D).position.y = 0.0 if up else -4.0
	stats["boom_up"] = up
