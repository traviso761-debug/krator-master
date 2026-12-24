extends SceneTree
## The rock scatter (krator/rocks; the rock placement research, phases A-E), headless, on a made ground (rock_test_ground.gd).
##   godot --headless --path godot -s res://tests/third_party/rock_scatter_test.gd
## Each rule is checked with its negative (the gate off, or a fault put in, must fail it):
##   determinism    cells planned in two orders (and a fresh context) give the same uids, pieces and transforms
##   classes        talus, meadow, riverbed, erratic and outcrop all occur where their ground is
##   faces          no rock on a face (up < 0.80 - slope_shift); with the gate off, some
##   seating        every rock's low support points at or under the ground (worst lift <= 0.03 m); lifted 1 m, it fails
##   keep-outs      none in a keep-out, on a trail's tread or in water (riverbed shallows aside); with the gates off, some
##   looks          the cold plateau's rocks take snow, the humid lowland's moss
##   biomes' rules  with a reader of them (opts.lie, krator/biome_lie.gd) talus lies past the biome's own scree angle, in its own rock
##   catalogue      a mirror twin keeps the outward winding (signed volume's sign; flipping positions alone reverses it), a set
##                  without baked maps carries CUSTOM0, one with them tangents; LODs generated
##   formations     each recipe lays out and bakes, a hull a part
##   station (A)    the landform pass with KTP boulders places exactly the icosphere count, each seated on the station ground
##   streamer       blocks drawn with ranges and records; collision bodies round the walker: a capsule moving into a boulder
##                  is stopped, one moving over a pebble is not
## Budgets reported: records per cell, plan ms per cell, nodes and instances of the streamer at one eye.

const Scatter := preload("res://krator/rocks/krock_scatter.gd")
const Cat := preload("res://krator/rocks/krock_catalog.gd")
const Form := preload("res://krator/rocks/krock_formation.gd")
const Stream := preload("res://krator/rocks/krock_stream.gd")
const Ground := preload("res://tests/third_party/rock_test_ground.gd")
const Landforms := preload("res://krator/biome_testbed_landforms.gd")
const Lie := preload("res://krator/biome_lie.gd")


# one biome everywhere: scree from 33 degrees, bare rock from 55, black basalt
class OneBiome:
	extends RefCounted
	var row := Lie.Row.new()

	func _init() -> void:
		row.scree = Vector2(cos(deg_to_rad(33.0)), cos(deg_to_rad(41.0)))
		row.face = cos(deg_to_rad(55.0))
		row.stone = Color(0.14, 0.13, 0.14)
		row.loose = "basalt"
		row.scree_c = Color(0.20, 0.17, 0.15)
		row.floor_c = Color(0.30, 0.24, 0.20)

	func row_at(_x: float, _z: float) -> Object:
		return row

var fails: Array[String] = []
var rep := {}
var G: RefCounted
var stream
var _frames := 0
var _pebble_dir := Vector3.RIGHT
var _boulder: Dictionary = {}
var _pebble: Dictionary = {}


func check(ok: bool, what: String) -> void:
	if not ok:
		fails.append(what)


func neg(fault_seen: bool, what: String) -> void:
	if not fault_seen:
		fails.append("NEGATIVE did not fail: " + what)


func _opts(gates := {}) -> Dictionary:
	return {"slope_shift": 0.15, "keep_rects": [Rect2(-30.0, -30.0, 60.0, 60.0), Rect2(66.0, 100.0, 26.0, 120.0)], "keep_discs": [[-120.0, 250.0, 20.0]], "gates": gates}


func _plan_all(ctx: Dictionary, reverse := false) -> Dictionary:
	var cells: Array = []
	for iz in range(-5, 5):
		for ix in range(-5, 7):
			cells.append(["near", ix, iz])
	for iz in range(-2, 2):
		for ix in range(-2, 2):
			cells.append(["far", ix, iz])
	if reverse:
		cells.reverse()
	var out := {}
	var ms := 0.0
	var n_near := 0
	var worst := 0
	for c: Array in cells:
		var t0 := Time.get_ticks_usec()
		var recs := Scatter.plan_cell(G, c[0], c[1], c[2], ctx)
		ms += (Time.get_ticks_usec() - t0) / 1000.0
		if c[0] == "near":
			n_near += 1
			worst = maxi(worst, recs.size())
		out["%s|%d|%d" % c] = recs
	rep["plan_ms_per_cell"] = snappedf(ms / cells.size(), 0.01)
	rep["max_records_near_cell"] = worst
	return out


static func _sig(cells: Dictionary) -> String:
	var keys := cells.keys()
	keys.sort()
	var s := PackedStringArray()
	for k: String in keys:
		for r: Dictionary in (cells[k] as Array):
			var xf: Transform3D = r["xf"]
			s.append("%s:%d:%s:%s:%.3f,%.3f,%.3f:%.3f,%.3f,%.3f" % [k, r["uid"], r["key"], r["mir"], xf.origin.x, xf.origin.y, xf.origin.z, xf.basis.x.x, xf.basis.x.y, xf.basis.x.z])
	return "\n".join(s)


static func _flat(cells: Dictionary) -> Array:
	var out: Array = []
	for k: String in cells:
		out.append_array(cells[k])
	return out


func _violations(recs: Array, ctx: Dictionary) -> Dictionary:
	var face_up := Scatter.FACE_UP - float(ctx["slope_shift"])
	var v := {"face": 0, "keep": 0, "trail": 0, "water": 0}
	for r: Dictionary in recs:
		var o: Vector3 = (r["xf"] as Transform3D).origin
		if Scatter.normal_at(G, o.x, o.z).y < face_up:
			v["face"] += 1
		if Scatter.kept_out(o.x, o.z, 0.0, ctx):
			v["keep"] += 1
		if (G.call("trail_near", o.x, o.z) as Vector2).x < Scatter.TRAIL_PAD:
			v["trail"] += 1
		var L: Dictionary = G.call("lake_at", o.x, o.z)
		if not L.is_empty():
			var depth := float(L["level"]) - float(G.call("height_at", o.x, o.z))
			if str(r["cls"]) != "riverbed" or depth > 0.4:
				v["water"] += 1
	return v


static func _signed_volume(a: Array) -> float:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var s := 0.0
	for t in range(0, ix.size() - 2, 3):
		s += v[ix[t]].dot(v[ix[t + 1]].cross(v[ix[t + 2]]))
	return s / 6.0


func _initialize() -> void:
	# a script that did not compile still lets _initialize run (its calls fail and are skipped): that is a failure, not a pass
	for sc: GDScript in [Scatter, Cat, Form, Stream, Ground, Landforms]:
		if sc == null or not sc.can_instantiate():
			print("ROCK SCATTER FAIL: a script did not compile: ", sc.resource_path if sc != null else "?")
			quit(1)
			return
	if not Cat.KTP.licensed_present():
		# the rock sets are all in the licensed submodule: a public checkout has nothing to scatter
		print("ROCK SCATTER SKIP: no licensed packs (git submodule update --init godot/assets/third-party/licensed)")
		quit(0)
		return
	G = Ground.new()
	var D := Cat.data()
	check((D.get("meta", {}) as Dictionary).size() >= 35, "rocks.json meta has %d rocks" % (D.get("meta", {}) as Dictionary).size())
	# ---- determinism: two orders, a fresh context and fresh layout caches
	var ctx := Scatter.make_ctx(1234, _opts())
	var A := _plan_all(ctx)
	Form._layouts = {}
	var B := _plan_all(Scatter.make_ctx(1234, _opts()), true)
	var sa := _sig(A)
	check(sa == _sig(B), "planning order changed the records")
	check(sa != _sig(_plan_all(Scatter.make_ctx(1235, _opts()))), "another seed gave the same records")
	var recs := _flat(A)
	rep["records"] = recs.size()
	# ---- classes
	var by := {}
	for r: Dictionary in recs:
		by[r["cls"]] = int(by.get(r["cls"], 0)) + 1
	rep["by_class"] = by
	for cls: String in ["talus", "meadow", "riverbed", "erratic", "outcrop"]:
		check(int(by.get(cls, 0)) > 0, "no %s rocks" % cls)
	# ---- faces, keep-outs, trails, water; then the gates off
	var v := _violations(recs, ctx)
	rep["violations"] = v
	for k: String in v:
		check(int(v[k]) == 0, "%d rocks break the %s rule" % [v[k], k])
	# the same at twenty times the density (the world's density leaves a 60 m keep-out or a trail's tread with less than one
	# rock expected, so a gate switched off would prove nothing): gated, still none; off, some
	var o_dense := _opts()
	o_dense["dens_k"] = 20.0
	var v_dense := _violations(_flat(_plan_all(Scatter.make_ctx(1234, o_dense))), Scatter.make_ctx(1234, o_dense))
	rep["violations_dense"] = v_dense
	for k: String in v_dense:
		check(int(v_dense[k]) == 0, "at twenty times the density %d rocks break the %s rule" % [v_dense[k], k])
	var o_off := _opts({"face": false, "keep": false, "water": false, "trail": false})
	o_off["dens_k"] = 20.0
	var ctx_off := Scatter.make_ctx(1234, o_off)
	var v_off := _violations(_flat(_plan_all(ctx_off)), ctx_off)
	rep["violations_gates_off"] = v_off
	for k: String in v_off:
		neg(int(v_off[k]) > 0, "the %s gate off placed no rock against it" % k)
	_plan_all(ctx)   # the budget numbers for the gated run
	# ---- seating
	var worst := -INF
	for r: Dictionary in recs:
		worst = maxf(worst, Scatter.seat_error(G, r, D))
	rep["worst_lift_m"] = snappedf(worst, 0.001)
	check(worst <= 0.03, "a rock floats: worst lift %.3f m" % worst)
	var lifted: Dictionary = recs[0].duplicate()
	var lx: Transform3D = lifted["xf"]
	lx.origin.y += 1.0
	lifted["xf"] = lx
	neg(Scatter.seat_error(G, lifted, D) > 0.03, "a rock lifted 1 m passed the seat audit")
	# ---- looks follow the climate
	var cold := 0
	var cold_snow := 0
	var humid := 0
	var humid_moss := 0
	for r: Dictionary in recs:
		var o: Vector3 = (r["xf"] as Transform3D).origin
		if o.x > 110.0:
			cold += 1
			cold_snow += int(r["cover"] == "snow")
		elif o.x < 60.0 and o.z > 20.0 and o.y < 3.0:
			humid += 1
			humid_moss += int(r["cover"] == "moss")
	rep["looks"] = {"cold": [cold_snow, cold], "humid": [humid_moss, humid]}
	check(cold > 0 and cold_snow == cold, "cold plateau rocks without snow: %d of %d" % [cold - cold_snow, cold])
	check(humid > 0 and humid_moss == humid, "humid lowland rocks without moss: %d of %d" % [humid - humid_moss, humid])
	# ---- by the biomes' rules
	var o_lie := _opts()
	o_lie["dens_k"] = 6.0
	var o_clim := o_lie.duplicate()
	o_lie["lie"] = OneBiome.new()
	var steep := cos(deg_to_rad(33.0))
	var ruled := {"talus": 0, "gentle": 0, "other rock": 0, "gentle by the climate": 0, "other rock by the climate": 0}
	for r: Dictionary in _flat(_plan_all(Scatter.make_ctx(1234, o_lie))):
		var o: Vector3 = (r["xf"] as Transform3D).origin
		if str(r["cls"]) == "talus":
			ruled["talus"] += 1
			# (a piece is moved a little as it is seated, so half a degree is let go)
			ruled["gentle"] += int(Scatter.normal_at(G, o.x, o.z).y > steep + 0.02)
		ruled["other rock"] += int(r["geo"] != "basalt")
	for r: Dictionary in _flat(_plan_all(Scatter.make_ctx(1234, o_clim))):
		var o: Vector3 = (r["xf"] as Transform3D).origin
		ruled["gentle by the climate"] += int(str(r["cls"]) == "talus" and Scatter.normal_at(G, o.x, o.z).y > steep + 0.02)
		ruled["other rock by the climate"] += int(r["geo"] != "basalt")
	rep["by_rules"] = ruled
	check(int(ruled["other rock"]) == 0, "%d rocks are not the biome's own basalt" % ruled["other rock"])
	check(int(ruled["gentle"]) == 0, "%d talus rocks lie on ground gentler than the biome's scree" % ruled["gentle"])
	neg(int(ruled["other rock by the climate"]) > 0, "without the rules every rock was basalt too")
	neg(int(ruled["gentle by the climate"]) > 0, "without the rules no talus lay on gentler ground either")
	# ---- the signal packs and unpacks
	var u := Scatter.unpack_signal(Scatter.pack_signal(0.5, 0.25, 0.7))
	check(absf(float(u[0]) - 0.5) < 0.02 and absf(float(u[1]) - 0.25) < 0.02 and absf(float(u[2]) - 0.7) < 0.003, "signal round trip %s" % [u])
	check(Scatter.unpack_signal(Scatter.pack_signal(0.1, 0.9, null))[2] == null, "no wet line came back as one")
	# ---- catalogue
	var cat := {}
	for key: String in ["psx/ROCK_Med_Granite_Chunky_A", "godot-rock-pack-1/boulder_a"]:
		var a0: Dictionary = Cat.variant(key, false)
		var a1: Dictionary = Cat.variant(key, true)
		var s0 := _signed_volume(a0["arrays"])
		var s1 := _signed_volume(a1["arrays"])
		check(s0 != 0.0 and signf(s0) == signf(s1), "%s: the mirror twin's winding turned (%.3f vs %.3f)" % [key, s0, s1])
		var bad: Array = (a0["arrays"] as Array).duplicate()
		var pv: PackedVector3Array = (bad[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
		for i in pv.size():
			pv[i].x = -pv[i].x
		bad[Mesh.ARRAY_VERTEX] = pv
		neg(signf(_signed_volume(bad)) != signf(s0), key + ": positions flipped alone kept the winding")
		var arr: Array = a0["arrays"]
		var nv := (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		if Cat.has_mesh_maps(key.get_slice("/", 0)):
			check(arr[Mesh.ARRAY_TANGENT] is PackedFloat32Array and (arr[Mesh.ARRAY_TANGENT] as PackedFloat32Array).size() == nv * 4, key + " has no tangents for its normal atlas")
		else:
			check(arr[Mesh.ARRAY_CUSTOM0] is PackedByteArray and (arr[Mesh.ARRAY_CUSTOM0] as PackedByteArray).size() == nv * 4, key + " has no baked CUSTOM0")
		check((a0["hull"] as PackedVector3Array).size() >= 4, key + " has no hull")
		cat[key] = {"verts": nv, "lods": a0["lods"], "hull": (a0["hull"] as PackedVector3Array).size(), "vol": snappedf(s0, 0.01)}
	rep["catalogue"] = cat
	# ---- formations
	var forms := {}
	for recipe: String in ["tor", "outcrop", "rubble"]:
		var L := Form.layout(D, recipe, "granite", 0)
		var bk := Form.bake(D, recipe, "granite", 0)
		var np := (L.get("parts", []) as Array).size()
		check(np >= 2, "%s has %d parts" % [recipe, np])
		check(bk.get("mesh") != null and (bk.get("hulls", []) as Array).size() == np, "%s did not bake a mesh and a hull a part" % recipe)
		forms[recipe] = {"parts": np, "r": snappedf(float(L.get("r", 0.0)), 0.01), "h": snappedf(float(L.get("h", 0.0)), 0.01), "set": L.get("set")}
	rep["formations"] = forms
	# ---- phase A: the station's landform pass, icospheres and then KTP boulders
	var off := Landforms.new()
	off.ktp_rocks = false
	root.add_child(off)
	off.bind(G, Vector3.ZERO)
	var c_off: Dictionary = (off.get("landform_counts") as Dictionary).duplicate()
	var on := Landforms.new()
	on.ktp_rocks = true
	root.add_child(on)
	on.bind(G, Vector3.ZERO)
	var c_on: Dictionary = on.get("landform_counts")
	var mm: Dictionary = on.get("_mmis")
	var n_ktp := 0
	var a_worst := -INF
	for k: String in mm:
		var mmi: MultiMeshInstance3D = mm[k]
		if not k.begins_with("ktp|"):
			continue
		var cnt := mmi.multimesh.instance_count
		var kb: PackedFloat32Array = (on.get("ktp_buffers") as Dictionary).get(k, PackedFloat32Array())
		n_ktp += cnt
		var kp := k.split("|")
		var sup := Form.sup_of(D, kp[1], kp[2] == "1")
		for i in cnt:
			# from the station's own buffer (row-major 3x4, then colour and custom): headless, the MultiMesh keeps no transforms
			var o := i * 20
			var xf := Transform3D(Basis(Vector3(kb[o], kb[o + 4], kb[o + 8]), Vector3(kb[o + 1], kb[o + 5], kb[o + 9]), Vector3(kb[o + 2], kb[o + 6], kb[o + 10])), Vector3(kb[o + 3], kb[o + 7], kb[o + 11]))
			for q: Vector3 in Scatter.low_points(xf.basis, sup, Scatter.AUDIT_BAND):
				var w := xf.origin + q
				var lift: float = w.y - float(G.call("height_at", w.x, w.z))
				if lift > a_worst:
					a_worst = lift
					rep["station_worst"] = {"key": k, "origin": [xf.origin.x, xf.origin.y, xf.origin.z], "q": [q.x, q.y, q.z], "lift": lift, "scale": [xf.basis.x.length(), xf.basis.y.length(), xf.basis.z.length()], "mmi_pos": [mmi.global_position.x, mmi.global_position.y, mmi.global_position.z], "n_low": Scatter.low_points(xf.basis, sup, Scatter.AUDIT_BAND).size()}
	var ico: int = (mm["boulder"] as MultiMeshInstance3D).multimesh.instance_count
	rep["station"] = {"boulders_off": c_off.get("boulders"), "boulders_on": c_on.get("boulders"), "ktp_instances": n_ktp, "ico_on": ico, "worst_lift_m": snappedf(a_worst, 0.001)}
	check(int(c_off.get("boulders", 0)) > 0, "the station placed no boulders")
	check(int(c_on.get("boulders", -1)) == int(c_off.get("boulders", -2)) and int(c_on.get("total", -1)) == int(c_off.get("total", -2)), "the KTP flag changed the station's counts")
	check(n_ktp == int(c_on.get("boulders", 0)) and ico == 0, "KTP boulders %d of %d (icospheres left %d)" % [n_ktp, c_on.get("boulders"), ico])
	check(a_worst <= 0.03, "a station KTP boulder floats %.3f m" % a_worst)
	off.queue_free()
	on.queue_free()
	# ---- the streamer, its ranges, records and bodies round the walker
	stream = Stream.new()
	root.add_child(stream)
	stream.setup(G, _opts().merged({"seed": 1234}))
	var eye := Vector3(80.0, 20.0, 40.0)
	stream.plan_now(eye, eye)
	var st: Dictionary = stream.get("stats")
	rep["stream"] = st.duplicate(true)
	check(int(st["instances"]) > 0 and int(st["bodies"]) > 0 and int(st["shapes"]) > 0, "the streamer drew %s" % [st])
	# draw calls: one node per piece, mirror and look a block; the far classes' pools keep a far block to a few
	# nodes in range of the eye (a node past its own visibility range is culled before it costs a draw call): within budget
	var live := 0
	for mmi: MultiMeshInstance3D in stream.find_children("*", "MultiMeshInstance3D", true, false):
		var dmin := INF
		for row: Dictionary in (mmi.get_meta("krator_records", []) as Array):
			dmin = minf(dmin, (row["at"] as Vector3).distance_to(eye))
		if dmin <= mmi.visibility_range_end:
			live += 1
	rep["stream_live_nodes"] = live
	check(live > 0 and live <= 220, "the streamer has %d nodes in range at one eye (budget 220)" % live)
	var bad_nodes := 0
	for mmi: MultiMeshInstance3D in stream.find_children("*", "MultiMeshInstance3D", true, false):
		if mmi.visibility_range_end <= 0.0 or (mmi.get_meta("krator_records", []) as Array).size() != mmi.multimesh.instance_count:
			bad_nodes += 1
	check(bad_nodes == 0, "%d rock nodes without a range or their records" % bad_nodes)
	# a boulder and a lone pebble round the walker, for the physics frames
	# the walker's spot: the first of a few where the planned rocks give both (the keep-outs and the trail thin some)
	for we: Vector3 in [eye, Vector3(80.0, 20.0, -120.0), Vector3(80.0, 20.0, -250.0), Vector3(84.0, 25.0, 260.0), Vector3(0.0, 5.0, 180.0)]:
		if not _boulder.is_empty() and not _pebble.is_empty():
			break
		_boulder = {}
		_pebble = {}
		stream.plan_now(we, we)
		var near_recs: Array = []
		var blocks: Dictionary = stream.get("_blocks")
		for bk: String in blocks:
			if (blocks[bk]["body"]) != null:
				near_recs.append_array(blocks[bk]["recs"])
		for r: Dictionary in near_recs:
			if _boulder.is_empty() and float(r["r"]) > 0.9 and not str(r["key"]).begins_with("F:"):
				_boulder = r
		if _boulder.is_empty():
			for r: Dictionary in near_recs:
				if float(r["r"]) > 0.9:
					_boulder = r
					break
		# a pebble (no collision of its own) with a path past it, 3 m long, that no collidable rock's footprint (its radius and the
		# capsule's) crosses: in one of eight directions
		for r: Dictionary in near_recs:
			if float(r["r"]) >= Stream.COLLIDE_MIN_R or not _pebble.is_empty():
				continue
			var o: Vector3 = (r["xf"] as Transform3D).origin
			for k in 8:
				var d := Vector2.from_angle(float(k) * PI * 0.25)
				var a := Vector2(o.x, o.z) + d * 1.5
				var b := Vector2(o.x, o.z) - d * 1.5
				var clear := true
				for q: Dictionary in near_recs:
					if float(q["r"]) < Stream.COLLIDE_MIN_R:
						continue
					var qo: Vector3 = (q["xf"] as Transform3D).origin
					var c := Geometry2D.get_closest_point_to_segment(Vector2(qo.x, qo.z), a, b)
					if c.distance_to(Vector2(qo.x, qo.z)) < float(q["r"]) * 1.3 + 0.45:
						clear = false
						break
				if clear:
					_pebble = r
					_pebble_dir = Vector3(d.x, 0.0, d.y)
					break
	rep["walk_at"] = [_boulder.get("uid"), _pebble.get("uid")]
	check(not _boulder.is_empty() and not _pebble.is_empty(), "no boulder or lone pebble round the walker for the walk check")


func _physics_process(_dt: float) -> bool:
	_frames += 1
	if _frames < 3:
		return false
	if not _boulder.is_empty() and not _pebble.is_empty():
		var body := CharacterBody3D.new()
		var cs := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.3
		cap.height = 1.8
		cs.shape = cap
		body.add_child(cs)
		root.add_child(body)
		var bo: Vector3 = (_boulder["xf"] as Transform3D).origin
		var br := float(_boulder["r"])
		var from := Transform3D(Basis.IDENTITY, bo + Vector3(br + 1.5, float(_boulder["h"]) * 0.4 + 0.9, 0.0))
		var hit_b := body.test_move(from, Vector3(-(br + 1.5), 0.0, 0.0))
		var po: Vector3 = (_pebble["xf"] as Transform3D).origin
		var from_p := Transform3D(Basis.IDENTITY, po + _pebble_dir * 1.5 + Vector3(0.0, 0.9 + float(_pebble["h"]) * 0.2, 0.0))
		var hit_p := body.test_move(from_p, -_pebble_dir * 3.0)
		rep["walk"] = {"boulder_r": snappedf(br, 0.01), "stopped_by_boulder": hit_b, "pebble_r": snappedf(float(_pebble["r"]), 0.01), "stopped_by_pebble": hit_p}
		check(hit_b, "a walker moving into a boulder was not stopped")
		check(not hit_p, "a walker was stopped by a pebble")
		body.queue_free()
	print("rock scatter report ", JSON.stringify(rep))
	if fails.is_empty():
		print("ROCK SCATTER PASS")
	else:
		for f in fails:
			print("FAIL ", f)
		print("ROCK SCATTER FAIL %d" % fails.size())
	quit(0 if fails.is_empty() else 1)
	return true
