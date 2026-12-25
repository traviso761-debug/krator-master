extends SceneTree
# Krator's own figures moving as the hero does (--hero-gait, krator/hero/hero_gait.gd): the strides and the feet on bodies they
# were not fitted to, in the clothes and at the heights of the character creator.
#   python tools/harness.py lock --lane auto --stall 60 --desc hero -- godot --headless --path godot --script res://tests/hero/hero_gait_test.gd
# Needs the man's pieces (data/characters/pieces/mpfb_male) and any of the test's garments that are there.
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const Motion := preload("res://krator/hero/hero_motion.gd")
const DIR := "res://data/characters"
const DT := 1.0 / 60.0
const DROP := 0.9
const FLAT := 3.0                          # degrees a foot that bears it may lie over to a side, on level ground
const WEAR := {"torso": ["iziz_m_trade_coat"], "legs": ["iziz_m_trade_trousers"], "feet": ["iziz_m_trade_boots"]}
var bad := 0


func ok(what: String, good: bool, more := "") -> void:
	print(("ok   " if good else "FAIL ") + what + ("  (%s)" % more if more != "" else ""))
	if not good:
		bad += 1


func _initialize() -> void:
	_run()


func _slab(size: Vector3, at: Vector3, tilt := 0.0) -> void:
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var x := BoxShape3D.new()
	x.size = size
	c.shape = x
	b.add_child(c)
	b.transform = Transform3D(Basis(Vector3.RIGHT, tilt), at)
	root.add_child(b)


func _walker(at: Vector3) -> CharacterBody3D:
	var w := CharacterBody3D.new()
	var c := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.8
	c.shape = cap
	w.add_child(c)
	w.floor_snap_length = 0.6
	w.position = at + Vector3(0, DROP, 0)
	root.add_child(w)
	return w


func _figure(body: String, morph: Dictionary) -> KCharFigure:
	var f := KCharFigure.new()
	f.load_body(DIR, body)
	var rec := KChar.blank(f.kit)
	for slot: String in WEAR:
		for id: String in WEAR[slot]:
			if FileAccess.file_exists("%s/pieces/%s/%s.glb" % [DIR, body, id]):
				rec["armour"][slot] = id
	rec["morph"] = morph
	f.ready.connect(f.set_process.bind(false), CONNECT_ONE_SHOT)
	root.add_child(f)
	f.apply(rec)
	f.cloth = true
	f.play("idle")
	root.remove_child(f)
	return f


# walk him for so long; what the skeleton as drawn did: its bones, not the motion's idea of them
func _go(w: CharacterBody3D, rig: Node3D, secs: float, pace: Vector3) -> Dictionary:
	var out := {"slide": 0.0, "in": 0.0, "over": 0.0, "edge": 0.0, "joint": 0.0, "which": "", "nan": false, "ms": 0.0}
	var fig: KCharFigure = rig.fig
	var sk := fig.skeleton
	var was: Array[Quaternion] = []
	var old := [Vector3.INF, Vector3.INF]
	var held := [0, 0]
	var end := [-1, -1]
	var n := int(secs / DT)
	for i in n:
		await physics_frame
		w.velocity = Vector3(pace.x, (w.velocity.y - 9.8 * DT) if not w.is_on_floor() else -0.5, pace.z)
		w.move_and_slide()
		var t := Time.get_ticks_usec()
		rig.sync_walker(DT, true, false, Vector3(pace.x, 0, pace.z), 0.0, false)
		out["ms"] += (Time.get_ticks_usec() - t) / 1000.0 / n
		if rig.strides == null:
			continue
		var g: Node3D = rig.strides.hero
		var m: RefCounted = g.motion
		var now: Array[Quaternion] = []
		for b in Motion.MAIN:
			var q := sk.get_bone_pose_rotation(g._bone[b])
			out["nan"] = out["nan"] or not q.is_finite()
			if was.size() == Motion.MAIN and i > 30:
				var fast := rad_to_deg(was[b].angle_to(q)) / DT
				if fast > float(out["joint"]):
					out["joint"] = fast
					out["which"] = "%s at %.2f s" % [m.names[b], i * DT]
			now.append(q)
		was = now
		for s in 2:
			var k: int = 0 if m._on_heel[s] else 1
			var bone := sk.get_bone_global_pose(g._bone[Motion.FOOT[s]])
			# the sole's two ends ride the foot bone, in the motion's metres and its bone's axes
			var p: Vector3 = sk.global_transform * (bone.origin + bone.basis.get_rotation_quaternion() * g._lay[Motion.FOOT[s]].inverse() * (m._under[s][k] as Vector3) * g.metre / fig.size)
			if m.contact[s] > 0.8 and i > 30:                        # how far foot and toes lie over to a side: at rest they are flat
				for l: int in [Motion.FOOT[s], Motion.TOE[s]]:
					var to := sk.get_bone_global_pose(g._bone[l]).basis.get_rotation_quaternion() * sk.get_bone_global_rest(g._bone[l]).basis.get_rotation_quaternion().inverse()
					var across := (sk.global_transform.basis * (to * Vector3.RIGHT)).normalized()
					out["edge"] = maxf(out["edge"], rad_to_deg(absf(PI / 2.0 - across.angle_to(rig.strides._normal(p.x, p.z)))))
			held[s] = held[s] + 1 if m._held[s] and m._down[s] > 0.98 and k == end[s] else 0
			end[s] = k
			if held[s] > 6 and i > 30:
				var gy: float = rig.strides._height(p.x, p.z)
				out["in"] = maxf(out["in"], (gy - p.y) * 1000.0)
				out["over"] = maxf(out["over"], (p.y - gy) * 1000.0)
				var slid := ((p - (old[s] as Vector3)) * Vector3(1, 0, 1)).length() / DT * 1000.0
				if slid > float(out["slide"]):
					out["slide"] = slid
					if slid > 60.0:
						out["when"] = "%s %.2f s, held %d frames, on the %s, contact %.2f, leg %.3f of its length, leant %.2f" % ["LR"[s], i * DT, held[s], "heel" if k == 0 else "ball", m.contact[s],
							(m.g[Motion.UPLEG[s]] as Transform3D).origin.distance_to((m.g[Motion.FOOT[s]] as Transform3D).origin) / float(m._long[s]), m._raised[s]]
			old[s] = p
	return out


func _say(r: Dictionary) -> String:
	return "%.0f mm/s%s, %.0f mm in, %.0f mm over, joints %.0f degrees a second (%s), %.1f ms a frame" % [r["slide"], " (%s)" % r["when"] if r.has("when") else "", r["in"], r["over"], r["joint"], r["which"], r["ms"]]


func _run() -> void:
	await process_frame
	# a turn too small for the engine's own Quaternion(from, to), which is then none: a held foot jumped by it
	var a := Vector3(0.03, -1.0, 0.05).normalized()
	var b := a.rotated(Vector3.RIGHT.cross(a).normalized(), deg_to_rad(0.02))
	ok("a leg can be turned by a 50th of a degree", (Motion.arc(a, b) * a).distance_to(b) < 2.0e-6)
	ok("  negative: the engine's own turn does not move it (once it does, arc() can go)", (Quaternion(a, b) * a).distance_to(b) > 2.0e-4)
	_slab(Vector3(400, 1, 400), Vector3(0, -0.5, 0))
	var up := deg_to_rad(15.0)
	_slab(Vector3(8, 1, 30), Vector3(40, 15.0 * sin(up) - 0.5 / cos(up), 15.0 * cos(up)), -up)
	OS.set_environment("KRATOR_HERO_PC", "")
	var x := 0.0
	for who: Array in [["mpfb_male", "as made", {}], ["mpfb_male", "short and stout", {"height": -1.0, "weight": 0.9}], ["mpfb_male", "tall and thin", {"height": 1.0, "weight": -0.8}], ["mpfb_female", "as made", {}]]:
		var tag := "%s, %s: " % [who[0], who[1]]
		if not FileAccess.file_exists("%s/pieces/%s/base.glb" % [DIR, who[0]]):
			print("     %sits pieces are not in this checkout" % tag)
			continue
		OS.set_environment("KRATOR_HERO_GAIT", "")
		var w := _walker(Vector3(x, 0, -20))
		x += 3.0
		var rig := PlayerAvatar.attach_to_walker(w, -DROP, null)
		if rig.fig != null:
			rig.remove_child(rig.fig)
			rig.fig.queue_free()
		rig.fig = _figure(who[0], who[2])
		rig.add_child(rig.fig)
		var r: Dictionary
		if x < 4.0:
			r = await _go(w, rig, 1.0, Vector3(0, 0, 1.45))
			ok("nobody asked: the figure plays its clips as before", rig.strides == null and rig.fig.gait == null and rig.fig._clip == "walk", "%.1f ms a frame" % r["ms"])
			rig._strides_for = null
		OS.set_environment("KRATOR_HERO_GAIT", "1")
		r = await _go(w, rig, 2.0, Vector3.ZERO)
		if rig.strides == null:
			ok(tag + "his strides fit it", false)
			continue
		var hip := (rig.fig.skeleton.global_transform * rig.fig.skeleton.get_bone_global_pose(rig.fig._hips).origin).y
		ok(tag + "it stands, and its feet do not creep", not r["nan"] and r["slide"] < 8.0 and r["in"] < 14.0 and r["over"] < 14.0, "one of his metres is %.3f of its own, hips at %.2f m; %s" % [rig.strides.hero.metre, hip, _say(r)])
		r = await _go(w, rig, 3.0, Vector3(0, 0, 1.45))
		ok(tag + "it walks, and the foot that bears it holds", not r["nan"] and r["slide"] < 70.0 and r["in"] < 14.0 and r["over"] < 18.0 and r["joint"] < 1300.0, _say(r))
		var edge: float = r["edge"]
		r = await _go(w, rig, 3.0, Vector3(0, 0, 4.0))
		ok(tag + "it runs", not r["nan"] and r["slide"] < 90.0 and r["in"] < 30.0, _say(r))
		ok(tag + "and in both that foot lies flat from side to side", edge < FLAT and r["edge"] < FLAT, "%.1f and %.1f degrees over at the most" % [edge, r["edge"]])
		r = await _go(w, rig, 1.5, Vector3.ZERO)
		w.position = Vector3(40, DROP + 0.02, -1.0)
		r = await _go(w, rig, 4.0, Vector3(0, 0, 1.45))
		ok(tag + "up a ramp of 15 degrees", w.position.y > 1.6 and r["in"] < 25.0 and r["over"] < 25.0, "%.1f m up, %s" % [w.position.y - DROP, _say(r)])
		if x < 4.0:
			rig.sync_mounted(DT, false, 0.0, 1.4)
			ok("in a saddle it has its own clips back", rig.strides == null and rig.fig.gait == null)
			w.position = Vector3(0, DROP, -20)
			r = await _go(w, rig, 1.0, Vector3(0, 0, 1.45))
			ok("and out of it the strides", rig.strides != null and rig.fig.gait != null and not r["nan"])
		w.queue_free()
	print("hero_gait_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
