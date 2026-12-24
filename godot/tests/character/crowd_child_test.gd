extends SceneTree
## A child spawned through the crowd (krator/sim_crowd.gd: a spawn spec with an `age` in years) against the same child made
## by hand (its record on a KCharFigure of its own: load_body, apply), headless:
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "crowd child test" -- \
##     godot --headless --path godot --script res://tests/character/crowd_child_test.gd
## A crowd figure's light meshes have no blend shapes, so a child's shape is baked into them by year of age
## (KCharFigure._build_child; core/charactermodels/CHILDREN.md, "In the crowd"). On both bodies, at 5, 9 and 12 years and
## between steps: the head joint's height above the ball of the foot and the leg's length are the hand-made child's, and so
## are the drawn skin, the clothes and the ground under them; the middle, far and shared-pose tiers are a child's too, and a
## seated child's skirt lies on its lap in them; two children of one age share their meshes, which are no bigger than a grown
## figure's; a child whose clothes are not in the checkout is not drawn; a grown figure is as it was. PASS or FAIL per check;
## without the git-ignored character pieces only the record's own numbers are checked.
const KCharFar := preload("res://krator/character/kchar_far.gd")
const KCharMid := preload("res://krator/character/kchar_mid.gd")
const BODIES := ["mpfb_male", "mpfb_female"]
const AGES := [5.0, 9.0, 12.0, 3.0, 7.4, 15.6]        # the three asked for, then under the first knot and between two steps
const PEOPLE := "beast_riders"
const HEIGHT_TOL := 0.01         # of the hand-made child's: the head joint above the ball of the foot
const LEG_TOL := 0.02            # hip to knee to ankle
const SKIN_TOL := 0.02           # the drawn skin's height, sole to crown
const SKIN_MEAN := 0.012         # metres: how far a drawn skin vertex lies from the hand-made child's, on average

var crowd: Node3D = null
var cam: Camera3D = null
var f := 0
var fails := 0
var passes := 0
var _gsh_cache := {}


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	cam = Camera3D.new()
	root.add_child(cam)
	cam.make_current()
	crowd = KratorSimCrowd.new()
	crowd.set("external_sim_driven", true)
	crowd.set("cloth_hero_dist", 0.0)
	var specs: Array[Dictionary] = []
	for b in BODIES.size():
		for a in AGES.size():
			specs.append(_spec("C_%d_%d" % [b, a], BODIES[b], 5200 + 97 * a + 13 * b, AGES[a]))
		specs.append(_spec("T_%d" % b, BODIES[b], 6100 + b, 9.0))             # another nine-year-old
		specs.append(_spec("G_%d" % b, BODIES[b], 6200 + b, -1.0))            # and a grown neighbour
	crowd.set("spawn_specs", specs)
	root.add_child(crowd)


func _spec(id: String, body: String, sd: int, age: float) -> Dictionary:
	var s := {"id": id, "people": PEOPLE, "tier": "peasant", "body": body, "seed": sd, "group": "x", "talk_lines": ["..."],
		"schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}}
	if age >= 0.0:
		s["age"] = age
	return s


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	_numbers()
	if not KratorSimCrowd.has_character_pieces():
		print("SKIP  the figures: no character pieces")
	else:
		_run()
	print("crowd_child_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


# ---- measures ----

## the joints' own places on a figure's skeleton: the posture's shifts (which come and go with a clip) put back, and the hips,
## which a clip moves, from the figure's morph
func _places(fig: KCharFigure) -> Array:
	fig._unshift()
	var t: Array = []
	for i in (fig.skel["joints"] as Array).size():
		t.append(fig.morph["t"][i] if i == fig._hips else fig.skeleton.get_bone_pose_position(i))
	return t


## the joints as they stand at their rest turns, in metres: whatever clip the figure is in
func _joints(fig: KCharFigure) -> Array:
	var out: Array = []
	for p: Vector3 in KChar.fk(fig.skel, _places(fig))["P"]:
		out.append(p * fig.skeleton.scale.x)
	return out


func _measure(fig: KCharFigure) -> Dictionary:
	var P := _joints(fig)
	var at := func(nm: String) -> Vector3:
		return P[fig.skeleton.find_bone(nm)]
	var hip: Vector3 = at.call("LeftUpLeg")
	var knee: Vector3 = at.call("LeftLeg")
	var ankle: Vector3 = at.call("LeftFoot")
	return {"head": (at.call("Head") as Vector3).y - (at.call("LeftToeBase") as Vector3).y, "leg": hip.distance_to(knee) + knee.distance_to(ankle)}


## the rest pose's skinning, one Transform3D a bind of `mi`'s skin: the skeleton as it stands with its rest turns
func _binds(fig: KCharFigure, mi: MeshInstance3D) -> Array:
	var F := KChar.fk(fig.skel, _places(fig))
	var out: Array = []
	for k in mi.skin.get_bind_count():
		var bone := mi.skin.get_bind_bone(k)
		if bone < (F["P"] as Array).size():
			out.append(Transform3D(Basis(F["R"][bone] as Quaternion), F["P"][bone]) * mi.skin.get_bind_pose(k))
		else:
			out.append(null)          # a cloth chain's own joint
	return out


## vertices drawn at rest, in metres above the ground (the figure's scale and height with them)
func _drawn(fig: KCharFigure, mi: MeshInstance3D, v: PackedVector3Array, bones: PackedInt32Array, wts: PackedFloat32Array, step: int) -> PackedVector3Array:
	var M := _binds(fig, mi)
	var per := bones.size() / v.size()
	var out := PackedVector3Array()
	for i in range(0, v.size(), step):
		var p := Vector3.ZERO
		var tot := 0.0
		for q in per:
			var w := wts[i * per + q]
			if w > 0.0 and M[bones[i * per + q]] != null:
				p += (M[bones[i * per + q]] as Transform3D) * v[i] * w
				tot += w
		p = p / tot if tot > 1e-6 else v[i]
		out.append(p * fig.skeleton.scale.x + Vector3(0.0, fig.skeleton.position.y, 0.0))
	return out


func _mesh_of(fig: KCharFigure, role: String, slot: String = "") -> Array:
	var out: Array = []
	for id: String in fig._live:
		var mi := fig._live[id] as MeshInstance3D
		if mi == null or not mi.visible:
			continue
		var part: Dictionary = mi.get_meta("part")
		if String(part["role"]) == role and (slot == "" or String(part["slot"]) == slot):
			out.append(mi)
	return out


func _skin_surface(mi: MeshInstance3D) -> int:
	return (mi.get_meta("built")["regions"] as Array).find(true)


## the skin's vertices under a record's own weights, as the hand-made figure's blend shapes make them (the dummy renderer
## keeps no blend shapes to read back): read from the piece's shapes file, in the order KCharFigure._build joins the regions
func _hand_skin(fig: KCharFigure, base_v: PackedVector3Array) -> PackedVector3Array:
	var path := "%s/pieces/%s/base_godot_native.gshapes.bin" % [fig.dir, fig.body]
	if not FileAccess.file_exists(path):
		path = "%s/pieces/%s/base.gshapes.bin" % [fig.dir, fig.body]
	if not _gsh_cache.has(path):
		_gsh_cache[path] = KCharFigure._gsh(path)
	var g: Dictionary = _gsh_cache[path]
	var out := base_v.duplicate()
	for nm: String in g["h"]["meshes"]:
		var info: Dictionary = g["h"]["meshes"][nm]
		if not (info["surfaces"] as Array).any(func(x: Dictionary) -> bool: return x.has("keep")):
			continue
		var shapes: Array = info["shapes"]
		var at := 0
		for sf: Dictionary in info["surfaces"]:
			if not sf.has("keep"):
				continue
			var n := int(sf["n"])
			for k in mini(shapes.size(), (sf["pos"] as Array).size()):
				var w: float = fig._morph_w[int(shapes[k])]
				if w == 0.0:
					continue
				var off := int(g["base"]) + int(sf["pos"][k])
				var s: PackedVector3Array = (g["b"] as PackedByteArray).slice(off, off + 12 * n).to_vector3_array()
				for i in n:
					out[at + i] += w * (s[i] - base_v[at + i] if bool(g["h"].get("whole", false)) else s[i])
			at += n
	return out


func _hand_piece(fig: KCharFigure, b: Dictionary) -> PackedVector3Array:
	var v0: PackedVector3Array = b["verts0"]
	var out := v0.duplicate()
	var shapes: PackedInt32Array = b["shapes"]
	for k in shapes.size():
		var w: float = fig._morph_w[shapes[k]]
		if w == 0.0:
			continue
		var s: PackedVector3Array = b["offs0"][k]
		for i in out.size():
			out[i] += w * (s[i] - v0[i] if bool(b["whole"]) else s[i])
	return out


static func _span(v: PackedVector3Array) -> Vector2:
	var lo := INF
	var hi := -INF
	for p in v:
		lo = minf(lo, p.y)
		hi = maxf(hi, p.y)
	return Vector2(lo, hi)


static func _apart(a: PackedVector3Array, b: PackedVector3Array) -> float:
	var s := 0.0
	for i in a.size():
		s += a[i].distance_to(b[i])
	return s / float(maxi(1, a.size()))


# ---- the record's own numbers (no pieces needed) ----

## what a crowd figure stands on (KChar.crowd_child) against KChar's hand-made body, over many drawn children
func _numbers() -> void:
	var has := false
	for m: Dictionary in (KChar as GDScript).get_script_method_list():
		if String(m["name"]) == "crowd_child":
			has = true
	if not has:
		ok("KChar.crowd_child says what a crowd child stands on", false, "no such function")
		return
	KratorSimCrowd._ensure_peoples()
	for body: String in BODIES:
		var skel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("%s/%s/skeleton.json" % [KratorSimCrowd.CHAR_DIR, body]))
		var kit: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("%s/%s/kit.json" % [KratorSimCrowd.CHAR_DIR, body]))
		var worst_h := 0.0
		var worst_l := 0.0
		var steps := {}
		var n := 0
		for pid: String in [PEOPLE, "chichani", "rustic_clansmen", "xanadu", "dasri"]:
			for i in 24:
				var age := 2.0 + 17.0 * float(i) / 23.0
				var rec := KratorSimCrowd.build_child_record(900 + 31 * i, kit, pid, age)
				var c: Dictionary = (KChar as GDScript).call("crowd_child", skel, kit, rec)
				var hand := _fk_measure(skel, KChar.morph_joints(skel, kit, KChar.morph_weights(rec, kit)), float(KChar.youth(rec, kit)["scale"]))
				var own := _fk_measure(skel, c["morph"], float(c["scale"]))
				worst_h = maxf(worst_h, absf(own["head"] / hand["head"] - 1.0))
				worst_l = maxf(worst_l, absf(own["leg"] / hand["leg"] - 1.0))
				steps[int(c["step"])] = true
				n += 1
		ok("%s: %d drawn children of five peoples, 2 to 19 years, stand as tall in the crowd as by hand" % [body, n], worst_h < 0.002, "the worst %.2f %%" % (worst_h * 100.0))
		ok("%s: their legs are within %.0f %%" % [body, LEG_TOL * 100.0], worst_l < LEG_TOL, "the worst %.2f %%, %d age steps" % [worst_l * 100.0, steps.size()])
		ok("%s: a grown record has no age step" % body, ((KChar as GDScript).call("crowd_child", skel, kit, {"age": null}) as Dictionary).is_empty()
			and ((KChar as GDScript).call("crowd_child", skel, kit, {"age": KChar.ADULT}) as Dictionary).is_empty())


func _fk_measure(skel: Dictionary, morph: Dictionary, sc: float) -> Dictionary:
	var ix := {}
	for i in (skel["joints"] as Array).size():
		ix[String(skel["joints"][i]["name"])] = i
	var P: Array = KChar.fk(skel, morph["t"])["P"]
	var hip: Vector3 = P[ix["LeftUpLeg"]]
	var knee: Vector3 = P[ix["LeftLeg"]]
	return {"head": ((P[ix["Head"]] as Vector3).y - (P[ix["LeftToeBase"]] as Vector3).y) * sc,
		"leg": (hip.distance_to(knee) + knee.distance_to(P[ix["LeftFoot"]])) * sc}


# ---- the figures ----

func _run() -> void:
	crowd.call("flush_spawns")
	var by := {}
	for e: Dictionary in (crowd.get("npcs") as Array):
		by[String(e["id"])] = e
	var hands := {}
	for b in BODIES.size():
		var hand := KCharFigure.new()
		root.add_child(hand)
		hand.load_body(KratorSimCrowd.CHAR_DIR, BODIES[b])
		hand.set_process(false)
		hands[BODIES[b]] = hand
		var grown: KCharFigure = by["G_%d" % b]["fig"]
		var g := _measure(grown)
		for a in AGES.size():
			var e: Dictionary = by["C_%d_%d" % [b, a]]
			_child(e["fig"], hand, "%s, %s years" % [BODIES[b], str(AGES[a])], g)
		_grown(by, b, hand)
	_shared(by)
	_tiers(by, hands)
	_seated()
	_unclothed()


func _child(fig: KCharFigure, hand: KCharFigure, who: String, g: Dictionary) -> void:
	var rec: Dictionary = fig.record.duplicate(true)
	var bare: Array = []
	for sl: String in ["torso", "legs"]:
		if KChar.item(rec, fig.kit, sl) == null:
			bare.append(sl)
	ok(who + ": dressed, a top and a bottom on", bare.is_empty(), "wears %s" % str((rec["armour"] as Dictionary).values().filter(func(x: Variant) -> bool: return x != null)))
	hand.apply(rec)
	var c := _measure(fig)
	var h := _measure(hand)
	ok(who + ": the head stands as high as the hand-made child's", absf(c["head"] / h["head"] - 1.0) < HEIGHT_TOL,
		"%.3f m in the crowd, %.3f m by hand, grown %.3f m" % [c["head"], h["head"], g["head"]])
	ok(who + ": the legs are as long", absf(c["leg"] / h["leg"] - 1.0) < LEG_TOL, "%.3f m, %.3f m, grown %.3f m" % [c["leg"], h["leg"], g["leg"]])
	# the skin as it is drawn
	var bc: MeshInstance3D = _mesh_of(fig, "base").filter(func(m: MeshInstance3D) -> bool: return _skin_surface(m) >= 0)[0]
	var bh: MeshInstance3D = _mesh_of(hand, "base").filter(func(m: MeshInstance3D) -> bool: return _skin_surface(m) >= 0)[0]
	var ac := bc.mesh.surface_get_arrays(_skin_surface(bc))
	var ah := bh.mesh.surface_get_arrays(_skin_surface(bh))
	var vc := _drawn(fig, bc, ac[Mesh.ARRAY_VERTEX], ac[Mesh.ARRAY_BONES], ac[Mesh.ARRAY_WEIGHTS], 7)
	var vh := _drawn(hand, bh, _hand_skin(hand, ah[Mesh.ARRAY_VERTEX]), ah[Mesh.ARRAY_BONES], ah[Mesh.ARRAY_WEIGHTS], 7)
	var sc := _span(vc)
	var sh := _span(vh)
	ok(who + ": the drawn skin is a child's", absf((sc.y - sc.x) / (sh.y - sh.x) - 1.0) < SKIN_TOL and _apart(vc, vh) < SKIN_MEAN,
		"sole to crown %.3f m, by hand %.3f m; a vertex %.1f mm off on average" % [sc.y - sc.x, sh.y - sh.x, _apart(vc, vh) * 1000.0])
	ok(who + ": its soles are on the ground", absf(sc.x - sh.x) < 0.006, "%.1f mm, by hand %.1f mm" % [sc.x * 1000.0, sh.x * 1000.0])
	# (a grown body's box is 1.84 m: a man's crown, 0.22 m over a woman's)
	var box := fig.get_parent().get_node("TalkHitbox").get_child(0) as CollisionShape3D
	var top: float = box.position.y + (box.shape as CapsuleShape3D).height * 0.5
	ok(who + ": the box it is spoken to by is its height", top > sc.y - 0.05 and top < sc.y + 0.22, "%.2f m, the crown at %.2f m" % [top, sc.y])
	# and what it wears
	var worst := 0.0
	var worst_nm := ""
	var n := 0
	for role: String in ["armour", "hair"]:
		for mc: MeshInstance3D in _mesh_of(fig, role):
			var part: Dictionary = mc.get_meta("part")
			for mh: MeshInstance3D in _mesh_of(hand, role, String(part["slot"])):
				if mh.get_meta("built")["verts0"].size() != mc.get_meta("built")["verts0"].size():
					continue
				var xc: Array = (mc.get_meta("built")["mesh"] as Mesh).surface_get_arrays(0)
				var pc := _drawn(fig, mc, xc[Mesh.ARRAY_VERTEX], xc[Mesh.ARRAY_BONES], xc[Mesh.ARRAY_WEIGHTS], 5)
				var ph := _drawn(hand, mh, _hand_piece(hand, mh.get_meta("built")), xc[Mesh.ARRAY_BONES], xc[Mesh.ARRAY_WEIGHTS], 5)
				var ap := _apart(pc, ph)
				n += 1
				if ap > worst:
					worst = ap
					worst_nm = String(part["key"]).get_file()
	ok(who + ": its %d pieces are the child's size" % n, n >= 2 and worst < SKIN_MEAN * 1.5, "the worst, %s, %.1f mm off on average" % [worst_nm, worst * 1000.0])


## a child whose top this checkout has not got is not drawn (the pieces are git-ignored); with it, it is
func _unclothed() -> void:
	var kit: Dictionary = (KratorSimCrowd._get_body_template(BODIES[0]) as Dictionary)["kit"]
	var tops: Array = (kit["items"] as Array).filter(func(it: Dictionary) -> bool: return it.get("child", false) and it["slot"] == "torso")
	var files: Array = tops.map(func(it: Dictionary) -> String: return it["glb"])
	for lost: bool in [false, true]:
		for i in tops.size():
			tops[i]["glb"] = "pieces/not_in_this_checkout.glb" if lost else files[i]
		var e: Dictionary = crowd.call("_instantiate_npc", _spec("U_%s" % lost, BODIES[0], 6300, 9.0))
		for i in tops.size():
			tops[i]["glb"] = files[i]
		var fig: KCharFigure = e["fig"]
		var bare := KChar.item(fig.record, fig.kit, "torso") == null
		ok("a child %s its top in this checkout is %s" % ["without" if lost else "with", "not drawn" if lost else "drawn"], bare == lost and fig.is_visible_in_tree() != lost)


## a child that sits down past the crowd's near radius, where no cloth is stepped, in a kilt or a skirt: it lies on the lap in
## its own meshes and in the far one (the cloth's chains at their rest hang down behind, and the legs came out bare)
func _seated() -> void:
	for b in BODIES.size():
		var fig := KratorSimCrowd.create_cached_figure(BODIES[b])
		root.add_child(fig)
		var rec := KratorSimCrowd.build_child_record(6400 + b, fig.kit, PEOPLE, 9.0)
		rec["hair"] = null
		for slot: String in rec["armour"]:
			rec["armour"][slot] = null
		rec["armour"]["torso"] = ["beast_m_peasant_shirt", "beast_f_peasant_shirt"][b]
		rec["armour"]["legs"] = ["voth_m_trade_kilt", "voth_f_trade_skirt"][b]
		fig.apply(rec)
		fig.cloth = false
		fig.play("sit_floor")
		for k in 12:
			fig.step_crowd_lod(0.05, false)
		var worn := _mesh_of(fig, "armour")
		var near := _covered(fig, worn)
		for mi: MeshInstance3D in fig._live.values():
			mi.visible = worn.has(mi)
		var far := _covered(fig, [KCharFar.build(fig)])
		ok("%s: a seated nine-year-old's %s lies on its lap" % [BODIES[b], ["kilt", "skirt"][b]], worn.size() == 2 and near > 0.75 and far > 0.75,
			"%d %% of the thighs' front and outside under cloth, %d %% in the far mesh" % [roundi(near * 100.0), roundi(far * 100.0)])
		fig.free()


## the share of a figure's thighs, from the front round to the outside, that has a garment before it as the figure stands
func _covered(fig: KCharFigure, worn: Array) -> float:
	var sk := fig.skeleton
	var tri := PackedVector3Array()
	for mi: MeshInstance3D in worn:
		var M := []
		for k in mi.skin.get_bind_count():
			M.append(sk.get_bone_global_pose(mi.skin.get_bind_bone(k)) * mi.skin.get_bind_pose(k))
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var wts: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var per := bones.size() / v.size()
			var at := PackedVector3Array()
			for i in v.size():
				var p := Vector3.ZERO
				for q in per:
					p += wts[i * per + q] * (M[bones[i * per + q]] * v[i])
				at.append(p)
			for i: int in a[Mesh.ARRAY_INDEX]:
				tri.append(at[i])
	var hit := 0
	var n := 0
	for side: String in ["Left", "Right"]:
		var ul := sk.find_bone(side + "UpLeg")
		var hip := sk.get_bone_global_pose(ul)
		var knee := sk.get_bone_global_pose(sk.find_bone(side + "Leg")).origin
		var turn := hip.basis.orthonormalized() * sk.get_bone_global_rest(ul).basis.orthonormalized().inverse()
		for k in 6:
			for d: Vector3 in [Vector3(0, 0, 1), Vector3(0.7 if side == "Left" else -0.7, 0, 0.7), Vector3(1 if side == "Left" else -1, 0, 0)]:
				n += 1
				for t in range(0, tri.size(), 3):
					if Geometry3D.ray_intersects_triangle(hip.origin.lerp(knee, 0.12 + 0.13 * k), turn * d, tri[t], tri[t + 1], tri[t + 2]) != null:
						hit += 1
						break
	return float(hit) / n


## a grown crowd figure stands on the default body in the grown meshes, whatever children were made beside it
func _grown(by: Dictionary, b: int, hand: KCharFigure) -> void:
	var body: String = BODIES[b]
	var fig: KCharFigure = by["G_%d" % b]["fig"]
	var want: Array = KChar.morph_joints(fig.skel, fig.kit, KChar.morph_weights({}, fig.kit))["t"]
	var own := _places(fig)
	var off := 0.0
	for i in want.size():
		off = maxf(off, (want[i] as Vector3).distance_to(own[i]))
	ok(body + ": a grown crowd figure stands on the default joints", off < 1e-6 and fig.size == float(fig.kit.get("scale", 1.0)) * float(fig.record.get("scale", 1.0)), "%.4f mm off" % (off * 1000.0))
	var same := true
	for mi: MeshInstance3D in _mesh_of(fig, "base") + _mesh_of(fig, "armour"):
		var part: Dictionary = mi.get_meta("part")
		var glb := KCharFigure._build("%s/pieces/%s.glb" % [fig.dir, part["key"]], true)
		same = same and glb.has(mi.get_meta("built"))
	ok(body + ": and wears the grown light meshes", same)
	# one figure given a child's record, then a grown one again
	var kid: Dictionary = (by["C_%d_1" % b]["fig"] as KCharFigure).record
	var f2 := KratorSimCrowd.create_cached_figure(body)
	root.add_child(f2)
	f2.apply(fig.record.duplicate(true))
	var m0 := _measure(f2)
	f2.apply(kid.duplicate(true))
	var m1 := _measure(f2)
	hand.apply(kid.duplicate(true))
	var mh := _measure(hand)
	f2.apply(fig.record.duplicate(true))
	var m2 := _measure(f2)
	var base_grown := true
	for mi: MeshInstance3D in _mesh_of(f2, "base"):
		base_grown = base_grown and KCharFigure._build("%s/pieces/%s/base.glb" % [f2.dir, body], true).has(mi.get_meta("built"))
	ok(body + ": one figure dressed as a grown-up, a child and a grown-up again is each in turn",
		absf(m1["head"] / mh["head"] - 1.0) < HEIGHT_TOL and absf(m0["head"] - m2["head"]) < 1e-5 and base_grown, "%.3f, %.3f, %.3f m" % [m0["head"], m1["head"], m2["head"]])
	f2.free()


## a mesh's buffers in bytes: its vertices by their format, and its indices
static func _bytes(m: ArrayMesh) -> int:
	var t := 0
	for s in m.get_surface_count():
		var n := m.surface_get_array_len(s)
		var fm := m.surface_get_format(s)
		t += n * (RenderingServer.mesh_surface_get_format_vertex_stride(fm, n) + RenderingServer.mesh_surface_get_format_normal_tangent_stride(fm, n)
			+ RenderingServer.mesh_surface_get_format_attribute_stride(fm, n) + RenderingServer.mesh_surface_get_format_skin_stride(fm, n))
		t += m.surface_get_array_index_len(s) * (2 if n <= 65536 else 4)
	return t


## two children of one body and age share the meshes, and a year of age costs what a grown figure's light meshes do
func _shared(by: Dictionary) -> void:
	for b in BODIES.size():
		var a: KCharFigure = by["C_%d_1" % b]["fig"]
		var t: KCharFigure = by["T_%d" % b]["fig"]
		var ma: Array = _mesh_of(a, "base").map(func(m: MeshInstance3D) -> Mesh: return m.mesh)
		var mt: Array = _mesh_of(t, "base").map(func(m: MeshInstance3D) -> Mesh: return m.mesh)
		var g: Array = _mesh_of(by["G_%d" % b]["fig"], "base").map(func(m: MeshInstance3D) -> Mesh: return m.mesh)
		ok("%s: two nine-year-olds share one body, a grown figure's is another" % BODIES[b], ma.size() > 0 and ma == mt and not g.has(ma[0]))
		var mine := 0
		var theirs := 0
		var plain := true
		for role: String in ["base", "armour", "hair"]:
			for mi: MeshInstance3D in _mesh_of(a, role):
				var bt: Dictionary = mi.get_meta("built")
				mine += _bytes(bt["mesh"])
				theirs += _bytes((bt.get("grown", bt) as Dictionary)["mesh"])
				plain = plain and bt.has("grown") and (bt["mesh"] as Mesh).get_blend_shape_count() == 0
		ok("%s: a nine-year-old's meshes carry no blend shapes and are no bigger than the grown ones" % BODIES[b], plain and mine > 0 and mine <= theirs,
			"%.2f MB, grown %.2f MB" % [mine / 1048576.0, theirs / 1048576.0])


func _place(by: Dictionary, z: float) -> Dictionary:
	var slots := {}
	var npcs: Array = crowd.get("npcs")
	for i in npcs.size():
		var e: Dictionary = npcs[i]
		e["world_pos"] = Vector3(float(i % 8) * 1.5 - 6.0, 0.0, z - float(i / 8))
		e["yaw"] = 0.0
		e["moving"] = true
		e["idle_clip"] = "idle"
		e["exact_y"] = true
		slots[i] = "f%d" % i
	return slots


## the middle and far meshes and the shared far pose are the child's
func _tiers(by: Dictionary, hands: Dictionary) -> void:
	cam.position = Vector3(0.0, 1.7, 0.0)
	crowd.set("mid_mesh_dist", 9.0)
	crowd.set("far_mesh_dist", 22.0)
	crowd.set("far_build_ms", 60000.0)
	var slots := _place(by, -15.0)
	for k in 3:
		crowd.call("step_external_pool", 0.05, cam.global_position, slots)
	var mid_ok := true
	var cut_ok := true
	var mid_n := 0
	for id: String in by:
		if not id.begins_with("C_"):
			continue
		var fig: KCharFigure = by[id]["fig"]
		for lid: String in fig._live:
			var mi := fig._live[lid] as MeshInstance3D
			if mi == null or not mi.visible or not mi.has_meta("mid_full"):
				continue
			mid_n += 1
			var full: Mesh = mi.get_meta("mid_full")
			var bt: Dictionary = mi.get_meta("built")
			var grown_mid := KCharMid.mesh_for((bt.get("grown", bt) as Dictionary)["mesh"])
			for s in full.get_surface_count():
				var am := mi.mesh.surface_get_arrays(s)
				mid_ok = mid_ok and am[Mesh.ARRAY_VERTEX] == full.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
				cut_ok = cut_ok and am[Mesh.ARRAY_INDEX] == grown_mid.surface_get_arrays(s)[Mesh.ARRAY_INDEX]
	ok("15 m off, a child's middle meshes are its own vertices", mid_ok and mid_n > 20, "%d pieces" % mid_n)
	# (cut from its own shape, a girl of nine's hair went a level further than the scalp under it, which showed through)
	ok("and keep the triangles the grown ones keep", cut_ok and mid_n > 20)
	slots = _place(by, -30.0)
	for k in 3:
		crowd.call("step_external_pool", 0.05, cam.global_position, slots)
	for b in BODIES.size():
		for a in 3:
			var e: Dictionary = by["C_%d_%d" % [b, a]]
			var fig: KCharFigure = e["fig"]
			var hand: KCharFigure = hands[BODIES[b]]
			hand.apply(fig.record.duplicate(true))
			var h := _measure(hand)
			var far := e.get("far_mesh") as MeshInstance3D
			if far == null:
				ok("%s, %s years: has a far mesh" % [BODIES[b], str(AGES[a])], false)
				continue
			var arr := far.mesh.surface_get_arrays(0)
			var v := _drawn(fig, far, arr[Mesh.ARRAY_VERTEX], arr[Mesh.ARRAY_BONES], arr[Mesh.ARRAY_WEIGHTS], 1)
			var sp := _span(v)
			# the crown stands over the head joint by about a seventh of the head's height over the ball of the foot
			var tall := (sp.y - sp.x) / float(h["head"])
			ok("%s, %s years: the far mesh is a child's" % [BODIES[b], str(AGES[a])], tall > 1.05 and tall < 1.42, "%.3f m tall, the hand-made head joint at %.3f m" % [sp.y - sp.x, h["head"]])
			# a grown crowd figure in the same clothes
			var f2 := KratorSimCrowd.create_cached_figure(BODIES[b])
			root.add_child(f2)
			var rec: Dictionary = fig.record.duplicate(true)
			rec.erase("age")
			f2.apply(rec)
			ok("%s, %s years: and keeps the triangles a grown one's does" % [BODIES[b], str(AGES[a])], KCharFar.build(f2).mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] == arr[Mesh.ARRAY_INDEX], "%d" % (arr[Mesh.ARRAY_INDEX].size() / 3))
			f2.free()
	# past far_share_dist, on the shared skeletons
	crowd.set("far_share_dist", 38.0)
	slots = _place(by, -70.0)
	for k in 40:
		crowd.call("step_external_pool", 0.05, cam.global_position, slots)
	var poses: Dictionary = crowd.get("_far_poses")
	for b in BODIES.size():
		var g_key := String(by["G_%d" % b].get("far_pose_key", ""))
		for a in 3:
			var e: Dictionary = by["C_%d_%d" % [b, a]]
			var fig: KCharFigure = e["fig"]
			var key := String(e.get("far_pose_key", ""))
			if key == "" or not poses.has(key):
				ok("%s, %s years: 70 m off on a shared pose" % [BODIES[b], str(AGES[a])], false, "no shared pose")
				continue
			var sk: Skeleton3D = poses[key]["sk"]
			var off := 0.0
			for i in (fig.skel["joints"] as Array).size():
				if i != fig._hips:
					off = maxf(off, sk.get_bone_pose_position(i).distance_to(fig.morph["t"][i]))
			# the hips where a child's are: its own height over the ground, not a grown body's
			var hip_c: float = sk.get_bone_pose_position(fig._hips).y
			var hip_w: float = (fig.morph["t"][fig._hips] as Vector3).y
			ok("%s, %s years: the shared pose 70 m off stands on this child's joints" % [BODIES[b], str(AGES[a])], off < 1e-5 and key != g_key and absf(hip_c - hip_w) < 0.08,
				"%.1f mm off; the hips at %.3f, at rest %.3f" % [off * 1000.0, hip_c, hip_w])
			var hand: KCharFigure = hands[BODIES[b]]
			hand.apply(fig.record.duplicate(true))
			ok("%s, %s years: and is the hand-made child's height" % [BODIES[b], str(AGES[a])], absf(_measure(fig)["head"] / _measure(hand)["head"] - 1.0) < HEIGHT_TOL)
