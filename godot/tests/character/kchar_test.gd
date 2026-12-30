# core/charactermodels in Godot: kchar.gd against the JS golden, and a MakeHuman figure built from the pieces.
#   python3 godot/tools/sync_core.py && godot --headless --path godot --script res://tests/character/kchar_test.gd
# exits 0 when everything matches. The golden is core/charactermodels/tests/golden-mpfb.json (make-golden.js).
extends SceneTree

const DIR := "res://data/characters"
var fails := 0


func ok(c: bool, msg: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", msg)


func j(path: String):
	return JSON.parse_string(FileAccess.get_file_as_string(DIR + "/" + path))


func near_v(a: Vector3, b: Array, e := 1e-5) -> bool:
	return absf(a.x - b[0]) <= e and absf(a.y - b[1]) <= e and absf(a.z - b[2]) <= e


# a record from JS against one from GDScript: same keys, same values (floats to 1e-9)
func same(a, b) -> bool:
	if a is Dictionary and b is Dictionary:
		if a.size() != b.size():
			return false
		for k in a:
			if not b.has(k) or not same(a[k], b[k]):
				return false
		return true
	if (a is float or a is int) and (b is float or b is int):
		return absf(float(a) - float(b)) < 1e-9
	return a == b


# a bone's pose in skeleton space from the local poses (Skeleton3D's own global cache only refreshes on a frame,
# and this test runs inside _init)
func glob(sk: Skeleton3D, b: int) -> Transform3D:
	var t := sk.get_bone_pose(b)
	var p := sk.get_bone_parent(b)
	while p >= 0:
		t = sk.get_bone_pose(p) * t
		p = sk.get_bone_parent(p)
	return t


func _init() -> void:
	var golden = j("golden-mpfb.json")
	var peoples := {}
	for p in j("peoples.json")["peoples"]:
		peoples[p["id"]] = p
	for body in golden["bodies"]:
		var skel = j(body + "/skeleton.json")
		var kit = j(body + "/kit.json")
		var g: Dictionary = golden["bodies"][body]
		# 1. morph weights and the morphed joints
		for m in g["morphs"]:
			var w := KChar.morph_weights(m["record"], kit)
			var tag: String = body + " " + JSON.stringify(m["record"]).left(50)
			var wok: bool = w.size() == m["w"].size()
			for i in w.size():
				wok = wok and absf(w[i] - float(m["w"][i])) < 1e-6   # the JS keeps them in a Float32Array
			ok(wok, "weights " + tag)
			var cr := KChar.colliders(skel, w)
			var crok: bool = cr.size() == m.get("cr", []).size()
			for i in cr.size():
				crok = crok and absf(float(cr[i]["r"]) - float(m["cr"][i])) < 1e-6
			ok(crok, "collider radii " + tag)
			var mj := KChar.morph_joints(skel, kit, w)
			for i in mj["t"].size():
				if not near_v(mj["t"][i], m["t"][i]) or not near_v(mj["d"][i], m["d"][i]):
					ok(false, "joint %d %s" % [i, tag])
					break
		# 2. strangers: the same KRand stream, the same draws and rounding
		for s in g["strangers"]:
			var r := KChar.stranger(int(s["seed"]), kit, peoples.get(s["people"]) if s["people"] != null else null)
			ok(same(JSON.parse_string(JSON.stringify(r)), s["record"]), "stranger %s seed %d: %s" % [s["people"], s["seed"], JSON.stringify(r).left(160)])
		# 2b. children (KCHAR.child): the same draws, and every part they wear from the children's wardrobe
		for c in g.get("children", []):
			var rc := KChar.child(int(c["seed"]), kit, peoples.get(c["people"]) if c["people"] != null else null, float(c["age"]))
			ok(same(JSON.parse_string(JSON.stringify(rc)), c["record"]), "child %s seed %d: %s" % [c["people"], c["seed"], JSON.stringify(rc).left(160)])
			for p in KChar.parts(rc, kit):
				if p["role"] != "base":
					var worn := false
					for it in kit["items"]:
						if "pieces/%s.glb" % p["key"] == it["glb"] and bool(it.get("child", false)):
							worn = true
					ok(worn, "child wears %s from the wardrobe" % p["key"])
		# 3. parts and hidden skin
		for pl in g["parts"]:
			var got := []
			for p in KChar.parts(pl["record"], kit):
				got.append("%s:%s:%s" % [p["key"], p["role"], p["slot"]])
			ok(got == pl["parts"], "parts " + str(got))
			var hid := KChar.hidden(pl["record"], kit)
			var n := 0
			for x in hid:
				n += x
			ok(n == int(pl["hidden"]), "hidden %d vs %d" % [n, pl["hidden"]])
			var hp := KChar.hidden_parts(pl["record"], kit).keys()
			hp.sort()
			ok(hp == pl.get("hidden_parts", []), "hidden parts %s vs %s" % [hp, pl.get("hidden_parts", [])])
		# 3b. Hub 01's worker robot replaces the body: every garment slot refused, mods still fit (10-rig.js replacesBody)
		var rb_item = null
		var plain := {"sex": "male", "items": {}}
		for it in kit["items"]:
			if it["slot"] == "torso" and KChar.fits(it, plain, kit):
				rb_item = it
				break
		var robo := {"sex": "male", "items": {}, "mods": ["mod_robot_hub", "mod_arms_loader"]}
		var loader = null
		for it in kit["items"]:
			if it["id"] == "mod_arms_loader":
				loader = it
		ok(KChar.replaces_body(robo, kit) and not KChar.replaces_body(plain, kit), body + ": the robot frame replaces the body")
		ok(rb_item != null and not KChar.fits(rb_item, robo, kit) and (loader == null or KChar.fits(loader, robo, kit)),
			body + ": the robot frame refuses the shirt and takes the loader arms")

	# activities (data/activities.json): KChar.activity against KCHAR.activity
	var at = j("activities.json")
	var bad := 0
	for c in golden.get("activities", []):
		var got := KChar.activity(at, c["act"], c["ctx"])
		if not same(JSON.parse_string(JSON.stringify(got)), c["out"]):
			bad += 1
			if bad <= 3:
				print("activity %s %s: %s vs %s" % [c["act"], JSON.stringify(c["ctx"]), JSON.stringify(got), JSON.stringify(c["out"])])
	ok(bad == 0 and golden.get("activities", []).size() > 0, "activities: %d of %d differ" % [bad, golden.get("activities", []).size()])

	# 4. a figure from the pieces
	if not DirAccess.dir_exists_absolute(DIR + "/pieces/mpfb_male"):
		print("kchar_test: no pieces (run godot/tools/sync_core.py after make_mpfb.py): figure checks skipped")
	else:
		var t0 := Time.get_ticks_msec()
		var fig := KCharFigure.new()
		fig.load_body(DIR, "mpfb_male")
		root.add_child(fig)
		var people = j("peoples.json")["peoples"][0]
		var rec := KChar.stranger(11, fig.kit, people)
		rec["armour"] = {"torso": "toigo_fisherman_sweater", "legs": "cortu_cargo_pants", "feet": "culturalibre_hero_boots_1"}
		rec["morph"]["height"] = 0.8
		rec["morph"]["weight"] = -0.5
		fig.apply(rec)
		print("kchar_test: built and dressed in %d ms" % (Time.get_ticks_msec() - t0))
		var shown := {}
		for mi in fig.skeleton.get_children():
			if mi is MeshInstance3D and mi.visible:
				shown[mi.get_meta("part")["key"]] = true
		var want := {}
		for p in KChar.parts(rec, fig.kit):
			want[p["key"]] = true
		ok(shown.keys().size() == want.keys().size(), "figure shows %s, want %s" % [shown.keys(), want.keys()])
		ok(fig.player.has_animation("walk") and fig.player.has_animation("idle"), "clips: %s" % fig.player.get_animation_list())
		ok(fig.player.get_animation_list().size() >= 100 and fig.player.has_animation("thrust") and fig.player.has_animation("ual_harvest"),
			"the action clips (data/clips.json): %d" % fig.player.get_animation_list().size())
		# the morph reaches the meshes: blend shapes exist and carry the record's weights
		var base: MeshInstance3D = null
		for mi in fig.skeleton.get_children():
			if mi is MeshInstance3D and mi.visible and mi.get_meta("part")["role"] == "base" and mi.mesh.get_blend_shape_count() > 50:
				base = mi
		ok(base != null, "a base mesh with the body's blend shapes")
		if base:
			var w := KChar.morph_weights(rec, fig.kit)
			var shapes: PackedInt32Array = base.get_meta("built")["shapes"]
			var wok := true
			for s in shapes.size():
				wok = wok and absf(base.get_blend_shape_value(s) - w[shapes[s]]) < 1e-6
			ok(wok, "blend shape weights are the record's")
			# the sweater hides skin: the skin is one surface, some of its regions drawn as nothing, and not all of them
			var hid := 0
			var nreg: int = int(base.get_meta("built")["cover_n"])
			var joined := 0
			for s in base.mesh.get_surface_count():
				if base.get_meta("built")["regions"][s]:
					joined += 1
					var h: Image = (base.get_surface_override_material(s).get_shader_parameter("hide_tex") as ImageTexture).get_image()
					for r in nreg:
						hid += int(h.get_pixel(r, 0).r > 0.5)
			ok(joined == 1 and nreg > 8, "the skin is one surface of %d regions" % nreg)
			ok(hid > 0 and hid < nreg - 3, "worn items hide %d of %d skin regions" % [hid, nreg])
		# at rest every bone's global pose times its (moved) bind is the identity: the skinned rest is the morphed mesh
		fig.rest_pose()
		var worst := 0.0
		var worst_at := ""
		for mi in fig.skeleton.get_children():
			if not (mi is MeshInstance3D and mi.visible and mi.skin):
				continue
			for k in mi.skin.get_bind_count():
				var b: int = mi.skin.get_bind_bone(k)
				var m: Transform3D = glob(fig.skeleton, b) * mi.skin.get_bind_pose(k)
				var e := m.origin.length() + (m.basis.x - Vector3.RIGHT).length() + (m.basis.y - Vector3.UP).length()
				if e > worst:
					worst = e
					worst_at = "%s %s" % [mi.name, fig.skeleton.get_bone_name(b)]
		ok(worst < 1e-3, "rest pose x bind = identity (worst %f at %s)" % [worst, worst_at])
		# taller: the hips rise, the skeleton is lifted or lowered to keep the soles on the ground
		var hips0 := glob(fig.skeleton, fig._hips).origin.y
		rec["morph"]["height"] = -0.8
		fig.apply(rec)
		var hips1 := glob(fig.skeleton, fig._hips).origin.y
		ok(hips1 < hips0 - 0.03, "height -0.8 lowers the hips: %f -> %f" % [hips0, hips1])
		# a prop textured from the material library (make_props.py TEX): its mesh carries the texture
		if FileAccess.file_exists(DIR + "/pieces/props/ladle.glb"):
			fig.hold({"R": "ladle", "L": null})
			var tex_ok := false
			for n in fig._holders["R"].find_children("*", "MeshInstance3D", true, false):
				var mat = (n as MeshInstance3D).get_active_material(0)
				if mat is BaseMaterial3D and mat.albedo_texture != null:
					tex_ok = true
			ok(tex_ok, "the ladle is drawn with its library texture")
		# props: a sword in the right hand under its bone, and that hand's fingers closed
		fig.hold({"R": "sword", "L": "shield"})
		ok(fig._holders.has("R") and fig._holders["R"].get_child_count() == 1 and fig._holders["L"].get_child_count() == 1, "sword and shield held")
		var idx2 := fig.skeleton.find_bone("RightHandIndex2")
		var rest_q := KChar._q(fig.skel["joints"][idx2]["r"])
		ok(fig.skeleton.get_bone_pose_rotation(idx2).angle_to(rest_q) > 0.5, "the right index finger curls round the grip")
		# a pistol: the trigger finger stays straighter than the others
		fig.hold({"R": "pistol", "L": null})
		var mid2 := fig.skeleton.find_bone("RightHandMiddle2")
		ok(fig.skeleton.get_bone_pose_rotation(idx2).angle_to(rest_q) < 0.6 * fig.skeleton.get_bone_pose_rotation(mid2).angle_to(KChar._q(fig.skel["joints"][mid2]["r"])),
			"the pistol's trigger finger stays out of the fist")
		# two hands: in the hoe chop and the long-gun shot the left hand holds the right's prop at its support
		for c in [["ual_chop", "hoe"], ["gun_shot", "rifle"], ["spear_walk", "spear"]]:
			fig.hold({"R": c[1], "L": null, "both": true})
			fig.play(c[0])
			var worst2 := 0.0
			for k in 8:
				fig._process(0.11)
				worst2 = maxf(worst2, fig.reach)
			var hl: Vector3 = glob(fig.skeleton, fig.skeleton.find_bone("LeftHand")).origin
			var hr: Vector3 = glob(fig.skeleton, fig.skeleton.find_bone("RightHand")).origin
			ok(worst2 < 0.03 and hl.distance_to(hr) > 0.08, "%s: the left hand holds the %s (short by %.3f m, hands %.2f m apart)" % [c[0], c[1], worst2, hl.distance_to(hr)])
		# contact (data/clips.json contact): the left jab passes its one moment of touch, the left hand to the head
		ok(fig.player.has_animation("jab_l"), "the hand-to-hand clips are in anims.glb")
		if fig.player.has_animation("jab_l"):
			var hits := []
			fig.contact.connect(func(c, t, e, g): hits.append([c, t, e, g]))
			fig.hold({"R": null, "L": null})
			fig.play("jab_l")
			for k in 60:
				fig._process(1.0 / 30.0)
			ok(hits.size() == 1 and hits[0][2] == "LeftHand" and hits[0][3] == "Head", "jab_l: one contact, the left hand to the head: %s" % [hits])
			# fist (data/clips.json fist): the empty hands close in a strike, and stay open in a wave (a clip without it)
			fig.play("jab_l")
			for k in 9:
				fig._process(1.0 / 30.0)
			ok(fig.skeleton.get_bone_pose_rotation(idx2).angle_to(rest_q) > 0.5, "jab_l: the empty right hand is a fist")
			if fig.player.has_animation("wave"):
				fig.play("wave")
				for k in 15:
					fig._process(1.0 / 30.0)
				ok(fig.skeleton.get_bone_pose_rotation(idx2).angle_to(rest_q) < 0.5, "wave: the hand stays open")
		# the bow: drawn in the aim-and-scan loop, its arrow shown
		fig.hold({"R": null, "L": "bow"})
		fig.play("bow_scan")
		# frames, not one step: the arms ease back from the spear's two-hand hold over a few of them
		for k in 3:
			fig._process(0.1)
		ok(fig.drawn and fig._bow["arrow"] != null and fig._bow["arrow"].visible, "bow_scan draws the string and nocks an arrow")
		# the owner's review (2026-10-20), as verify.py checks the page: the arrow comes off at the loose, the string hand
		# at the jaw at full draw, the bow's limbs out of the legs
		fig.play("bow_draw")
		fig.player.seek(4.0, true)
		for k in 30:
			fig._process(1.0 / 30.0)
		ok(fig.bow_state()["arrow"] and fig.face_w > 0.99, "bow_draw at 5 s: the arrow nocked, the string hand at the jaw (%.2f)" % fig.face_w)
		fig.player.seek(6.2, true)
		fig._process(0.0)
		ok(not fig.bow_state()["arrow"], "bow_draw after the loose: no arrow")
		fig.play("bow_scan")
		var legs := 0.0
		for k in 150:
			fig._process(1.0 / 30.0)
			legs = maxf(legs, fig.bow_state()["in_legs"])
		ok(legs < 0.01, "bow_scan: the bow's limbs out of the legs (%.3f m in)" % legs)
		# a bucket hangs plumb from its bail; a blade keeps out of the head; a two-handed parry's forearms stay apart
		fig.hold({"R": "bucket", "L": null})
		fig.play("walk_bucket")
		for k in 30:
			fig._process(1.0 / 30.0)
		var hg: Dictionary = fig._hangs["R"]
		var gq: Quaternion = (fig._gp(int(fig.skel["hands"]["R"]["bone"])) * fig._grip_t("R")).basis.get_rotation_quaternion()
		ok(((gq * (hg["pivot"] as Node3D).quaternion) * (hg["axis"] as Vector3)).y < -0.999, "walk_bucket: the bucket hangs plumb")
		fig.hold({"R": "sword", "L": null})
		fig.play("block_2")
		var need := 0.0
		for k in 47:
			fig._process(1.0 / 30.0)
			if fig.blade_need.size() > 0:
				need = maxf(need, fig.blade_need[-1])
		ok(need < 0.01, "block_2: the blade keeps out of the head and neck (%.3f m in)" % need)
		# the owner's review of 2026-11-26: the new and renamed clips; the head and eyes toward the target ahead in
		# Charged slash (its clip looked 115 degrees aside, the chest square on); the cart's wheels on the ground
		for c in ["slash_up", "slash_left", "walk_shoot_high", "walk_shoot", "craft_bench"]:
			ok(fig.player.has_animation(c), "the clip %s (data/clips.json)" % c)
		var looks := {}
		for on in [false, true]:
			var keep: Dictionary = fig.look
			if not on:
				fig.look = {}
			fig.play("slash_charged")
			fig.player.seek(0.0, true)          # the same clip again does not restart on its own
			var off2 := 0.0
			var eyes2 := 0.0
			for k in 60:
				fig._process(1.0 / 30.0)
				if k > 12:
					off2 = maxf(off2, rad_to_deg(fig.face_forward().angle_to(fig.look_target() - (fig._look_from()[0] as Vector3))))
					eyes2 = maxf(eyes2, absf(float(fig.look_state["eyes"][0])))
			fig.look = keep
			looks[on] = [off2, eyes2]
		ok(looks[true][0] < 75.0 and looks[false][0] > 100.0 and looks[true][1] > 0.1,
			"slash_charged: the face within 75 degrees of the target with the look pass (%.0f; %.0f without), the eyes turned (%.2f rad)" % [looks[true][0], looks[false][0], looks[true][1]])
		fig.hold({"R": "cart", "L": null, "both": true})
		fig.play("push")
		var ground_err := 0.0
		var short := 0.0
		for k in 90:
			fig._process(1.0 / 30.0)
			var gy := (fig._gp(int(fig.skel["hands"]["R"]["bone"])) * fig._grip_t("R")).origin.y
			# (the first frames after the change of clip ease the two-hand hold in from the clip before: 1.6 cm at frame 0)
			if k >= 3:
				ground_err = maxf(ground_err, absf(gy - (-fig.skeleton.position.y / fig.size + float(fig.props["cart"]["ground"]["height"]))))
			short = maxf(short, fig.reach)
		ok(ground_err < 0.01 and short < 0.03, "push: the cart's bar %.3f m off its height over the ground, the left hand %.3f m short of it" % [ground_err, short])
		fig.hold({"R": "sword", "L": null, "both": true})
		fig.play("parry_2h")
		var fore := 9.0
		for k in 39:
			fig._process(1.0 / 30.0)
			if String(fig.player.current_animation) != "parry_2h":      # (its last frame is out: the idle after it)
				break
			var la: Vector3 = fig._gp(fig.skeleton.find_bone("LeftForeArm")).origin
			var lb: Vector3 = fig._gp(fig.skeleton.find_bone("LeftHand")).origin
			var ra: Vector3 = fig._gp(fig.skeleton.find_bone("RightForeArm")).origin
			var rb: Vector3 = fig._gp(fig.skeleton.find_bone("RightHand")).origin
			for i in 11:
				for j in 11:
					fore = minf(fore, la.lerp(lb, i / 10.0).distance_to(ra.lerp(rb, j / 10.0)))
		ok(fore > 0.06, "parry_2h: the forearms stay apart (%.3f m)" % fore)
		# the second round (2026-10-21): the parry's left hand never flips round the hilt; the arrow's head stays in
		# front of the bow; the cup stands upright; the bowl stands level on the palm in front of the belly
		fig.play("parry_2h")
		var spin := 0.0
		var prev_q := Quaternion()
		for k in int(fig.player.current_animation_length * 30.0) - 1:
			fig._process(1.0 / 30.0)
			var q: Quaternion = fig._gp(fig.skeleton.find_bone("LeftHand")).basis.get_rotation_quaternion()
			if k > 1:
				spin = maxf(spin, prev_q.angle_to(q))
			prev_q = q
		ok(spin < 0.8, "parry_2h: the left hand does not flip round the hilt (%.2f rad in a frame)" % spin)
		fig.hold({"R": null, "L": "bow"})
		for clip in ["bow_draw", "bow_shot", "bow_walk", "bow_scan"]:
			fig.play(clip)
			var ahead := 9.0
			for k in int(fig.player.current_animation_length * 30.0) - 1:     # the clip alone, not the loop after a one-shot
				fig._process(1.0 / 30.0)
				var bs: Dictionary = fig.bow_state()
				if bs["arrow"] and bs["ahead"] != null:
					ahead = minf(ahead, bs["ahead"])
			ok(ahead > 0.03, "%s: the arrow's head stays in front of the bow (%.3f m)" % [clip, ahead])
		# the third round (2026-11-26): the left hand's index side up the haft as the right's (their grip frames' +Y point
		# apart), whatever played before; a gun's stock out of the upper arms; the empty hand off the other hand's blade
		for c in [["axe_chop", "axe", Vector3.UP], ["parry_2h", "sword", Vector3.UP], ["spear_walk", "spear", Vector3.UP], ["gun_shot", "rifle", Vector3.BACK]]:
			fig.hold({"R": c[1], "L": null, "both": true})
			fig.play(c[0])
			var thumb := -1.0
			for k in mini(40, int(fig.player.current_animation_length * 30.0) - 1):    # the clip alone, not the loop after a one-shot
				fig._process(1.0 / 30.0)
				if k < 9 or fig.reach > 0.05 or fig._hold2 < 0.99:   # past the cross-fade from the clip before, both hands holding
					continue
				var ql: Quaternion = (fig._gp(int(fig.skel["hands"]["L"]["bone"])) * fig._grip_t("L")).basis.get_rotation_quaternion()
				var qr: Quaternion = (fig._gp(int(fig.skel["hands"]["R"]["bone"])) * fig._grip_t("R")).basis.get_rotation_quaternion()
				thumb = maxf(thumb, (ql * Vector3.UP).dot(qr * (c[2] as Vector3)))
			ok(thumb < -0.5, "%s: the left hand's index side up the %s (%.2f)" % [c[0], c[1], thumb])
		fig.hold({"R": "rifle", "L": null, "both": true})
		fig.play("gun_shot")
		var stock := 0.0
		for k in 119:
			fig._process(1.0 / 30.0)
			if fig.stock_need.size() > 0:
				stock = maxf(stock, fig.stock_need[-1])
		ok(stock < 0.01, "gun_shot: the rifle's stock keeps out of the upper arms (%.3f m in)" % stock)
		fig.hold({"R": "dagger", "L": null})
		fig.play("thrust")
		var offn := 0.0
		for k in 38:
			fig._process(1.0 / 30.0)
			offn = maxf(offn, fig.off_need)
		ok(offn < 0.01, "thrust: the empty hand keeps off the dagger (%.3f m in)" % offn)
		# the fifth round (2026-11-26, 07:16): the drawing elbow out and back, not up; the arrow in the hand from the quiver;
		# the right forearm beside the rifle's butt
		fig.hold({"R": null, "L": "bow"})
		for c in [["bow_scan", 4.59], ["bow_shot", 3.4]]:
			fig.play(c[0])
			fig.player.seek(float(c[1]) - 1.0, true)
			for k in 30:
				fig._process(1.0 / 30.0)
			var S: Vector3 = fig._gp(fig.skeleton.find_bone("RightArm")).origin
			var E: Vector3 = fig._gp(fig.skeleton.find_bone("RightForeArm")).origin
			var H: Vector3 = fig._gp(fig.skeleton.find_bone("RightHand")).origin
			var back: Vector3 = (H - fig._gp(fig.skeleton.find_bone("LeftHand")).origin).normalized()
			ok(E.y - S.y < 0.03 and (E - H).dot(back) > 0.15, "%s at %.2f s: the drawing elbow out and back (%.2f m over the shoulder, %.2f behind the hand)" % [c[0], c[1], E.y - S.y, (E - H).dot(back)])
		fig.play("bow_draw")
		fig.player.seek(0.45, true)
		for k in 30:
			fig._process(1.0 / 30.0)
		ok(fig.bow_state().get("in_hand", false), "bow_draw at 1.45 s: an arrow in the drawing hand")
		fig.hold({"R": "rifle", "L": null, "both": true})
		fig.play("gun_shot")
		var sarm := 0.0
		for k in 119:
			fig._process(1.0 / 30.0)
			sarm = maxf(sarm, fig.stock_arm_need)
		ok(sarm < 0.03, "gun_shot: the right forearm beside the butt (%.3f m in)" % sarm)
		fig.hold({"R": null, "L": "cup"})
		fig.play("drink")
		for k in 30:
			fig._process(1.0 / 30.0)
		var cq: Quaternion = (fig._gp(int(fig.skel["hands"]["L"]["bone"])) * fig._grip_t("L")).basis.get_rotation_quaternion()
		var mq: Quaternion = (fig._holders["L"].get_child(0) as Node3D).transform.basis.get_rotation_quaternion()
		ok(((cq * mq) * Vector3.UP).y > 0.95 and (cq * Vector3.DOWN).y > 0.95, "drink at 1 s: the cup stands upright with left thumb on top")
		fig.hold({"R": "bowl", "L": "bread"})
		fig.play("ual_consume")
		for k in 21:
			fig._process(1.0 / 30.0)
		var bq: Quaternion = (fig._gp(int(fig.skel["hands"]["R"]["bone"])) * fig._grip_t("R")).basis.get_rotation_quaternion()
		var wz: float = fig._gp(fig.skeleton.find_bone("RightHand")).origin.z - fig._gp(fig.skeleton.find_bone("Spine")).origin.z
		ok((bq * Vector3.RIGHT).y > 0.95 and wz > 0.12, "ual_consume: the bowl level on the palm in front of the belly")
		# the third round (2026-11-26), as verify.py checks the page: the bowl's shoulder not hiked; the bucket's bail in
		# the fist and its body out of the legs; Chop's left arm out of the jaw; Sit and drink's cup at the lips
		var ia := fig.skeleton.find_bone("RightArm")
		var ic := fig.skeleton.find_bone("RightShoulder")
		var rp: Array = KChar.fk(fig.skel, fig.morph["t"])["P"]
		var e0 := asin(((rp[ia] as Vector3) - (rp[ic] as Vector3)).normalized().y)
		var e1 := asin((fig._gp(ia).origin - fig._gp(ic).origin).normalized().y)
		ok(e1 - e0 < deg_to_rad(6.0), "ual_consume: the bowl's shoulder not hiked (%.0f degrees over its rest)" % rad_to_deg(e1 - e0))
		for c in ["walk_bucket", "ual_water"]:
			fig.hold({"R": "bucket", "L": null})
			fig.play(c)
			var legs2 := 0.0
			var bail := 0.0
			var flip2 := 0.0
			var prev_h := Quaternion()
			var rh := fig.skeleton.find_bone("RightHand")
			for k in int(fig.player.current_animation_length * 30.0) - 1:
				fig._process(1.0 / 30.0)
				legs2 = maxf(legs2, fig.hang_need)
				bail = maxf(bail, ((fig._hangs["R"]["pivot"] as Node3D).quaternion * Vector3.UP).angle_to(Vector3.UP))
				var qh: Quaternion = fig._gp(rh).basis.get_rotation_quaternion()
				if k > 1:
					flip2 = maxf(flip2, prev_h.angle_to(qh))
				prev_h = qh
			ok(legs2 < 0.015 and bail < 0.01, "%s: the bail in the fist (%.3f rad), the bucket out of the legs (%.3f m in)" % [c, bail, legs2])
			# round 5 (2026-11-27): the hand does not flip from frame to frame
			ok(flip2 < 0.35, "%s: the bucket hand turns at most %.2f rad in a frame" % [c, flip2])
		fig.hold({"R": "axe", "L": null, "both": true})
		fig.play("ual_chop")
		var jaw2 := 0.0
		for k in int(fig.player.current_animation_length * 30.0) - 1:
			fig._process(1.0 / 30.0)
			jaw2 = maxf(jaw2, fig.jaw_need)
		ok(jaw2 < 0.015, "ual_chop: the left arm out of the jaw (%.3f m in)" % jaw2)
		fig.hold({"R": "cup", "L": null})
		fig.play("sit_drink")
		fig.player.seek(4.5, true)
		for k in 30:
			fig._process(1.0 / 30.0)
		ok(fig.face_w > 0.99, "sit_drink at 5.5 s: the cup at the lips (%.2f)" % fig.face_w)
		fig.hold({"R": null, "L": null})
		# cloth: the court skirt's chains are bones of the skeleton, hang at rest, and swing in a walk
		var rec2 := rec.duplicate(true)
		rec2["armour"] = {"torso": "voth_m_noble_robe", "legs": "voth_m_noble_skirt", "feet": "voth_m_noble_sandals"}
		fig.apply(rec2)
		var cb := -1
		for i in fig.skeleton.get_bone_count():
			if fig.skeleton.get_bone_name(i).begins_with("cloth_voth_m_noble_skirt"):
				cb = i
		ok(cb >= 0, "the court skirt's cloth chains are in the skeleton")
		if cb >= 0:
			fig.play("walk")
			# how far the chains turn from one frame to the next, on average (their turn from rest is no measure: some
			# robe chains fold near half a turn from it whether they swing or not, KNOWN_ISSUES)
			# (seen is a Dictionary: the lambda has its own copy of a local bool, and a false set there was lost)
			var seen := {"finite": true}
			var motion := func(frames: int) -> float:
				var prev := {}
				var tot := 0.0
				var n := 0
				for k in frames:
					fig._process(1.0 / 30.0)
					for i in fig.skeleton.get_bone_count():
						if fig.skeleton.get_bone_name(i).begins_with("cloth_"):
							var q := fig.skeleton.get_bone_pose_rotation(i)
							seen["finite"] = seen["finite"] and q.is_finite()
							if prev.has(i):
								tot += q.angle_to(prev[i])
								n += 1
							prev[i] = q
				return tot / maxi(n, 1)
			var moved: float = motion.call(40)
			ok(seen["finite"] and moved > 0.01, "cloth swings in a walk (%.3f rad a frame, finite %s)" % [moved, seen["finite"]])
			# the drape, which the swing misses (a mantle lifted whole turns a few root bones only): each chain's last
			# point from its rest, and the bones that pass 1.5 rad from their rest pose (the fold, KNOWN_ISSUES); with
			# the chains' rest following the body (kit bw) and, for comparison, held rigid by their parent joints
			var drape := func(frames: int) -> Array:
				var tot := 0.0
				var mx := 0.0
				var n := 0
				var folded := {}
				for k in frames:
					fig._process(1.0 / 30.0)
					for key in fig._cloth:
						var c: Dictionary = fig._cloth[key]
						if not c["on"]:
							continue
						for ch in c["chains"]:
							if ch["x"].size() and ch["tw"].size():
								var d: float = ((ch["x"][-1] as Vector3) - (ch["tw"][-1] as Vector3)).length()
								tot += d
								mx = maxf(mx, d)
								n += 1
					for i in fig.skeleton.get_bone_count():
						if fig.skeleton.get_bone_name(i).begins_with("cloth_"):
							var r := fig.skeleton.get_bone_rest(i).basis.get_rotation_quaternion()
							if fig.skeleton.get_bone_pose_rotation(i).angle_to(r) > 1.5:
								folded[i] = true
				return [tot / maxi(n, 1), mx, folded.size()]
			var dr: Array = drape.call(40)
			var saved_bw := []
			for key in fig._cloth:
				for ch in fig._cloth[key]["chains"]:
					saved_bw.append([ch, ch.get("bw")])
					ch["bw"] = null
			var dr0: Array = drape.call(40)
			for pair in saved_bw:
				pair[0]["bw"] = pair[1]
			print("kchar_test: court robe in a walk, last point off rest mean %.3f max %.3f m, %d bones past 1.5 rad; rigid rests %.3f / %.3f m, %d bones" % [dr[0], dr[1], dr[2], dr0[0], dr0[1], dr0[2]])
			ok(dr[0] < 0.25, "cloth drapes near its rest in a walk (last point %.3f m off on average)" % dr[0])
			# cloth off: no swing, only the legs' push; with no clip the chains hang at rest
			fig.cloth = false
			var off: float = motion.call(30)
			ok(seen["finite"] and off < moved, "cloth off: the legs push the chains but they do not swing (%.3f < %.3f rad a frame)" % [off, moved])
			fig.play("")
			ok(fig.skeleton.get_bone_pose_rotation(cb).is_equal_approx(fig.skeleton.get_bone_rest(cb).basis.get_rotation_quaternion()), "cloth off: with no clip the chains hang at rest")
			fig.cloth = true
		fig.apply(rec)
		# a clip moves the bones
		fig.play("walk")
		var q0 := fig.skeleton.get_bone_pose_rotation(fig.skeleton.find_bone("LeftUpLeg"))
		fig._process(0.4)
		ok(not q0.is_equal_approx(fig.skeleton.get_bone_pose_rotation(fig.skeleton.find_bone("LeftUpLeg"))), "walk moves the thigh")
		_lizard(fig, rec)
		_coyote(fig, rec)
		_frog(fig, rec)

	# a Giant of Dalab (core/charactermodels/tools/giant.py): the man's body made big, a second pair of arms that no clip
	# moves but the figure drives from the upper pair; two arms leaves them out
	if FileAccess.file_exists(DIR + "/mpfb_giant/kit.json") and not DirAccess.dir_exists_absolute(DIR + "/pieces/mpfb_giant"):
		print("kchar_test: no giant pieces: the giant checks skipped")
	elif FileAccess.file_exists(DIR + "/mpfb_giant/kit.json"):
		var g := KCharFigure.new()
		g.load_body(DIR, "mpfb_giant")
		root.add_child(g)
		ok(g.skeleton.find_bone("Left2Arm") >= 0 and g.skeleton.find_bone("Right2HandIndex3") >= 0 and g.size > 1.5,
			"giant: the lower pair's joints, scale %.2f" % g.size)
		ok(g.player.has_animation("walk") and is_equal_approx(g.cadence, 1.0 / sqrt(g.size)), "giant: the man's clips, at %.2f pace" % g.cadence)
		var grec := KChar.blank(g.kit)
		grec["armour"]["legs"] = "voth_m_peasant_maxtlatl"
		grec["mods"] = ["mod_arms_flesh"]
		g.apply(grec)
		ok(g.four_arms, "giant: the flesh pair (a mod) gives four arms")
		var la := g.skeleton.find_bone("Left2Arm")
		var lf := g.skeleton.find_bone("Left2ForeArm")
		g.play("idle")
		for k in 30:
			g._process(1.0 / 30.0)
		var bent := g.skeleton.get_bone_pose_rotation(lf).angle_to(KChar._q(g.skel["joints"][lf]["r"]))
		ok(bent > 0.6, "giant: in the idle the lower elbows bend into the guard (%.2f rad)" % bent)
		var a0 := g.skeleton.get_bone_pose_rotation(la)
		g.play("ladder")
		for k in 30:
			g._process(1.0 / 30.0)
		var up := g.skeleton.find_bone("LeftArm")
		var d_up := KChar._q(g.skel["joints"][up]["r"]).inverse() * g.skeleton.get_bone_pose_rotation(up)
		var d_lo := KChar._q(g.skel["joints"][la]["r"]).inverse() * g.skeleton.get_bone_pose_rotation(la)
		ok(d_up.angle_to(d_lo) < 0.25 and not a0.is_equal_approx(g.skeleton.get_bone_pose_rotation(la)),
			"giant: on the ladder the lower arms copy the upper (%.2f rad apart)" % d_up.angle_to(d_lo))
		var shown := func(prefix: String) -> bool:
			for mi in g._live.values():
				if mi.visible and String(mi.get_meta("part")["key"]).contains(prefix):
					return true
			return false
		ok(shown.call("mod_arms_flesh"), "giant: the flesh pair's piece is drawn")
		grec["mods"] = ["mod_arms_cyber", "mod_gills"]
		g.apply(grec)
		ok(g.four_arms and shown.call("mod_arms_cyber") and shown.call("mod_gills") and not shown.call("mod_arms_flesh"), "giant: cybernetic arms and gills instead")
		grec["mods"] = []
		g.apply(grec)
		ok(not g.four_arms and not shown.call("mod_arms"), "giant: no mod, two arms")
		# a four-armed top's lower sleeves: over flesh arms, not over a cybernetic pair
		grec["armour"]["torso"] = "giant_free_m_tunic4"
		grec["mods"] = ["mod_arms_flesh"]
		g.apply(grec)
		var over_flesh: bool = shown.call("giant_free_m_tunic4.sleeves2")
		grec["mods"] = ["mod_arms_loader"]
		g.apply(grec)
		ok(over_flesh and shown.call("giant_free_m_tunic4") and not shown.call("giant_free_m_tunic4.sleeves2"),
			"giant: lower sleeves over flesh arms, left off the loader arms")
		var p_h = null
		for pp in j("peoples.json")["peoples"]:
			if pp["id"] == "hykkousoi":
				p_h = pp
		ok(KChar.stranger(3, g.kit, p_h).get("mods", []).has("mod_gills"), "the Hykkousoi's strangers have rib gills")
		# the cybernetic designs on the normal-size bodies: each makes a man or a woman four-armed and is drawn
		for body in ["mpfb_male", "mpfb_female"]:
			var nf := KCharFigure.new()
			nf.load_body(DIR, body)
			root.add_child(nf)
			var nrec := KChar.blank(nf.kit)
			var good := true
			for mid in ["mod_arms_cyber", "mod_arms_loader", "mod_arms_surgical"]:
				nrec["mods"] = [mid]
				nf.apply(nrec)
				var drawn := false
				for mi in nf._live.values():
					if mi.visible and String(mi.get_meta("part")["key"]).contains(mid):
						drawn = true
				good = good and nf.four_arms and drawn
			ok(good, "%s: the three cybernetic pairs, four-armed and drawn" % body)
			nf.queue_free()
		print("kchar_test: the giant checked (%d bones, %d clips)" % [g.skeleton.get_bone_count(), g.player.get_animation_list().size()])

	print("kchar_test: %s" % ("all passed" if fails == 0 else "%d failed" % fails))
	quit(1 if fails else 0)


# the non-human parts (core/charactermodels/tools/nonhuman.py, a spike; as verify.py's nonhuman): the Lizardman's tail and
# head drawn in place of the hair and the head's skin, its face parts left out; at rest every bone carrying them at its
# bind; in the idle, a walk and a crouch the tail's points finite, out of the thighs and shins (their radius less 5 mm)
# and above the floor, lagging behind the hips in the walk; the jaw opens now and then
func _lizard(fig: KCharFigure, rec: Dictionary) -> void:
	var tl := {}
	for it in fig.kit["items"]:
		if it["id"] == "mod_tail":
			tl = it["tail"]
	if tl.is_empty():
		return
	var has_lz_legs := false
	for it in fig.kit["items"]:
		if it["id"] == "mod_legs_lizard":
			has_lz_legs = FileAccess.file_exists(DIR + "/pieces/mpfb_male/mod_legs_lizard.glb")
	var r2 := rec.duplicate(true)
	r2["mods"] = ["mod_tail", "mod_head_lizard", "mod_legs_lizard"] if has_lz_legs else ["mod_tail", "mod_head_lizard"]
	if has_lz_legs:
		r2["armour"]["legs"] = "voth_m_peasant_maxtlatl"
		r2["armour"]["feet"] = "culturalibre_hero_boots_1"
	if r2.get("hair") == null:
		r2["hair"] = "short02"
	fig.play("")
	fig.apply(r2)
	var shown := {}
	for mi in fig.skeleton.get_children():
		if mi is MeshInstance3D and mi.visible:
			shown[mi.get_meta("part")["key"]] = true
	var want := {}
	for p in KChar.parts(r2, fig.kit):
		want[p["key"]] = true
	ok(shown.keys().size() == want.keys().size() and shown.has("mpfb_male/mod_tail") and shown.has("mpfb_male/mod_head_lizard")
		and (not has_lz_legs or (shown.has("mpfb_male/mod_legs_lizard") and not shown.has("mpfb_male/culturalibre_hero_boots_1")))
		and not shown.has("mpfb_male/short02"), "lizard: tail, head and digitigrade legs drawn, hair and human boots not (%s)" % [shown.keys()])
	var fake_dg_boot := {"id": "test_dg_boot", "slot": "feet", "digitigrade": true}
	var fake_pl_boot := {"id": "test_pl_boot", "slot": "feet"}
	ok(not KChar.fits(fake_dg_boot, rec, fig.kit) and KChar.fits(fake_pl_boot, rec, fig.kit)
		and (not has_lz_legs or (KChar.fits(fake_dg_boot, r2, fig.kit) and not KChar.fits(fake_pl_boot, r2, fig.kit))),
		"footwear: digitigrade and non-digitigrade characters reject each others' boots")
	var nothing := 0
	for mi in fig.skeleton.get_children():
		if mi is MeshInstance3D and mi.visible and mi.get_meta("part")["role"] == "base":
			for s in mi.mesh.get_surface_count():
				if mi.mesh.surface_get_name(s) in ["Human.lips", "Human.low-poly", "Human.eyebrow001"] and mi.get_surface_override_material(s) == KCharFigure._nothing():
					nothing += 1
	ok(nothing == 3, "lizard: the lips, eyes and brows are left out (%d of 3)" % nothing)
	fig.rest_pose()
	var worst := 0.0
	for mi in fig.skeleton.get_children():
		if mi is MeshInstance3D and mi.visible and mi.skin and mi.get_meta("part")["role"] == "mod":
			for k in mi.skin.get_bind_count():
				var m: Transform3D = glob(fig.skeleton, mi.skin.get_bind_bone(k)) * mi.skin.get_bind_pose(k)
				worst = maxf(worst, m.origin.length() + (m.basis.x - Vector3.RIGHT).length() + (m.basis.y - Vector3.UP).length())
	ok(worst < 1e-3, "lizard: at rest the tail's, head's and digitigrade legs' bones are at their binds (worst %f)" % worst)
	var legs := []
	for cp in fig._caps:
		var nm := fig.skeleton.get_bone_name(cp["a"])
		if cp.get("pa") == null and (nm.contains("Leg") or nm.contains("Foot") or nm.contains("Toe")):
			legs.append(cp)
	var rad: Array = tl["radius"]
	for c in ["idle", "walk", "ual_crouch"]:
		fig.play(c)
		var deep := 0.0
		var low := 0
		var bad := 0
		var lag := 0.0
		for f in 90:
			fig._process(1.0 / 30.0)
			var st := fig.tail_state()
			var floor_y := -fig.skeleton.position.y / fig.size
			var segs := []
			if not fig.digi_state().is_empty():
				for di in 6:
					var ds := fig._digi_seg(di)
					if not ds.is_empty():
						segs.append(ds)
			else:
				for cp in legs:
					var e := fig._cap_ends(cp)
					segs.append({"a": e[0], "b": e[1], "ra": cp["ra"], "rb": cp["rb"]})
			for i in st["x"].size():
				var x: Vector3 = st["x"][i]
				if not x.is_finite():
					bad += 1
					continue
				if i == 0:
					continue
				lag = maxf(lag, (x - st["tw"][i]).length())
				if x.y < floor_y - 0.001:
					low += 1
				for cp in segs:
					var ab: Vector3 = (cp["b"] as Vector3) - (cp["a"] as Vector3)
					var t := clampf((x - (cp["a"] as Vector3)).dot(ab) / maxf(1e-12, ab.length_squared()), 0.0, 1.0)
					var rr := float(cp["ra"]) + (float(cp["rb"]) - float(cp["ra"])) * t + float(rad[mini(i, rad.size() - 1)])
					deep = maxf(deep, rr - x.distance_to((cp["a"] as Vector3) + ab * t))
		ok(bad == 0 and low == 0, "lizard %s: tail points finite and above the floor (%d, %d)" % [c, bad, low])
		ok(deep < 0.005, "lizard %s: the tail keeps out of the legs (%.3f m in)" % [c, deep])
		if c == "walk":
			ok(lag > 0.01, "lizard walk: the tail lags behind the hips (%.3f m)" % lag)
	var jb := fig.skeleton.find_bone("face_jaw")
	var open := 0.0
	for f in 180:
		fig._process(1.0 / 30.0)
		open = maxf(open, fig.skeleton.get_bone_pose_rotation(jb).angle_to(KChar._q(fig.skel["joints"][jb]["r"])))
	ok(open > 0.05, "lizard: the jaw opens (%.3f rad)" % open)
	print("kchar_test: the lizard checked (tail in idle, walk and crouch; jaw open %.2f rad)" % open)
	fig.play("")
	fig.apply(rec)


# Coyote Men digitigrade legs, tail & head (core/charactermodels/tools/digitigrade.py; twin of verify.py's coyote check)
func _coyote(fig: KCharFigure, rec: Dictionary) -> void:
	var has_dg := false
	for it in fig.kit["items"]:
		if it["id"] == "mod_legs_coyote":
			has_dg = true
	if not has_dg or not FileAccess.file_exists(DIR + "/pieces/mpfb_male/mod_legs_coyote.glb"):
		return
	var r2 := rec.duplicate(true)
	r2["coat"] = "coyote"
	r2["hair_color"] = "#9a7a52"
	r2["mods"] = ["mod_head_coyote", "mod_tail_coyote", "mod_legs_coyote"]
	r2["armour"] = {"torso": "toigo_fisherman_sweater", "legs": "dalab_m_peasant_kilt", "feet": "culturalibre_hero_boots_1"}
	fig.play("")
	fig.apply(r2)
	var shown := {}
	for mi in fig.skeleton.get_children():
		if mi is MeshInstance3D and mi.visible:
			shown[mi.get_meta("part")["key"]] = true
	ok(shown.has("mpfb_male/mod_legs_coyote") and shown.has("mpfb_male/dalab_m_peasant_kilt")
		and not shown.has("mpfb_male/culturalibre_hero_boots_1"), "coyote: digitigrade legs and kilt drawn, human boots rejected (%s)" % [shown.keys()])
	var toenails_hidden := false
	for mi in fig.skeleton.get_children():
		if mi is MeshInstance3D and mi.visible and mi.get_meta("part")["role"] == "base":
			for s in mi.mesh.get_surface_count():
				if mi.mesh.surface_get_name(s) == "Human.toenails" and mi.get_surface_override_material(s) == KCharFigure._nothing():
					toenails_hidden = true
	ok(toenails_hidden, "coyote: Human.toenails surface is hidden")
	fig.rest_pose()
	var worst := 0.0
	for mi in fig.skeleton.get_children():
		if mi is MeshInstance3D and mi.visible and mi.skin:
			for k in mi.skin.get_bind_count():
				var m: Transform3D = glob(fig.skeleton, mi.skin.get_bind_bone(k)) * mi.skin.get_bind_pose(k)
				worst = maxf(worst, m.origin.length() + (m.basis.x - Vector3.RIGHT).length() + (m.basis.y - Vector3.UP).length())
	ok(worst < 1e-3, "coyote: at rest all Digi* and body bones match their binds (worst %f)" % worst)
	var idle_hock := 0.0
	for c in ["idle", "walk", "run", "ual_crouch"]:
		if not fig.player.has_animation(c):
			continue
		fig.play(c)
		var h_min := 1e9
		var h_max := -1e9
		var ang_min := 1e9
		var ang_max := -1e9
		var paw_bad := 0
		var snap_bad := 0
		var prev_hz := [null, null]
		for f in 75:
			fig._process(1.0 / 30.0)
			if f < 15:
				continue
			var ds := fig.digi_state()
			if ds.is_empty():
				paw_bad += 1
				continue
			for si in 2:
				var st: Dictionary = ds["state"][si]
				var sd: Dictionary = ds["sides"][si]
				h_min = minf(h_min, float(st["hock_y"]))
				h_max = maxf(h_max, float(st["hock_y"]))
				ang_min = minf(ang_min, float(st["hock_ang"]))
				ang_max = maxf(ang_max, float(st["hock_ang"]))
				if float(st["paw_y"]) < 0.008 or (float(st["stance"]) > 0.96 and absf(float(st["paw_y"]) - float(sd["paw_h"])) > 0.025):
					paw_bad += 1
				var hz := float(st["hock_fwd"])
				if hz > -0.04 or (c == "walk" and prev_hz[si] != null and absf(hz - float(prev_hz[si])) > 0.045):
					snap_bad += 1
				prev_hz[si] = hz
		if c == "idle":
			idle_hock = 0.5 * (h_min + h_max)
		if c != "ual_crouch":
			ok(h_min >= 0.13, "coyote %s: hock stays elevated (min %.3f m)" % [c, h_min])
		if c == "walk" or c == "run":
			ok(ang_max - ang_min >= 0.16, "coyote %s: hock flexes and extends dynamically (range %.3f rad)" % [c, ang_max - ang_min])
		if c == "ual_crouch" and idle_hock > 0.0:
			ok(h_min <= idle_hock - 0.02, "coyote crouch: hock coils lower (%.3f vs %.3f m)" % [h_min, idle_hock])
		ok(paw_bad == 0 and snap_bad == 0, "coyote %s: paws planted and hock smooth (%d paw, %d snap)" % [c, paw_bad, snap_bad])
	print("kchar_test: coyote digitigrade checked (idle hock %.2f m)" % idle_hock)
	fig.play("")
	fig.apply(rec)


func _frog(fig: KCharFigure, rec: Dictionary) -> void:
	var has_fg := false
	for it in fig.kit["items"]:
		if it["id"] == "mod_legs_frog":
			has_fg = FileAccess.file_exists(DIR + "/pieces/mpfb_male/mod_legs_frog.glb")
	if not has_fg:
		return
	var r2 := rec.duplicate(true)
	r2["skin"] = "#5f8a36"
	r2["eye_color"] = "#d6a22a"
	r2["hair"] = null
	r2["beard"] = null
	r2["mods"] = ["mod_head_frog", "mod_legs_frog"]
	r2["armour"] = {"torso": null, "legs": "voth_m_peasant_maxtlatl", "feet": "culturalibre_hero_boots_1"}
	fig.play("")
	fig.apply(r2)
	var shown := {}
	var has_pat_mat := false
	for mi in fig.skeleton.get_children():
		if mi is MeshInstance3D and mi.visible:
			shown[mi.get_meta("part")["key"]] = true
			if mi.get_meta("part")["key"] == "mpfb_male/mod_legs_frog" and mi.get_surface_override_material(0) is ShaderMaterial:
				has_pat_mat = true
	ok(shown.has("mpfb_male/mod_head_frog") and shown.has("mpfb_male/mod_legs_frog") and has_pat_mat
		and not shown.has("mpfb_male/culturalibre_hero_boots_1"),
		"frog: head and patterned digitigrade webbed legs drawn, human boots rejected (%s)" % [shown.keys()])
	fig.rest_pose()
	var worst := 0.0
	for mi in fig.skeleton.get_children():
		if mi is MeshInstance3D and mi.visible and mi.skin:
			for k in mi.skin.get_bind_count():
				var m: Transform3D = glob(fig.skeleton, mi.skin.get_bind_bone(k)) * mi.skin.get_bind_pose(k)
				worst = maxf(worst, m.origin.length() + (m.basis.x - Vector3.RIGHT).length() + (m.basis.y - Vector3.UP).length())
	ok(worst < 1e-3, "frog: at rest all Digi* and body bones match their binds (worst %f)" % worst)
	print("kchar_test: frog digitigrade checked")
	fig.play("")
	fig.apply(rec)
