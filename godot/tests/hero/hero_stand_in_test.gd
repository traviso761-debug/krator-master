extends SceneTree
# The hero as the player's figure in Krator's worlds (--hero-pc): WalkerAvatarRig hands him the walker, rays put his feet down.
#   python tools/harness.py lock --lane auto --stall 60 --desc hero -- godot --headless --path godot --script res://tests/hero/hero_stand_in_test.gd
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const DT := 1.0 / 60.0
const DROP := 0.9                          # the capsule's middle over its foot, as in world_walk.gd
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


# walk him for so long; what his feet did
func _go(w: CharacterBody3D, rig: Node3D, secs: float, pace: Vector3, shift := Vector3.ZERO) -> Dictionary:
	var out := {"slide": 0.0, "in": 0.0, "over": 0.0, "joint": 0.0, "nan": false, "rays": 0, "far": 0.0}
	var h: Node3D = rig.hero.hero if rig.hero != null else null
	var was: Array[Quaternion] = []
	var old := [Vector3.INF, Vector3.INF]
	var held := [0, 0]
	var n := int(secs / DT)
	for i in n:
		await physics_frame
		if shift != Vector3.ZERO and i == n / 2:
			w.position += shift
			old = [Vector3.INF, Vector3.INF]
		w.velocity = Vector3(pace.x, (w.velocity.y - 9.8 * DT) if not w.is_on_floor() else -0.5, pace.z)
		w.move_and_slide()
		rig.sync_walker(DT, true, false, Vector3(pace.x, 0, pace.z), 0.0, false)
		if h == null:
			continue
		var m: RefCounted = h.motion
		out["rays"] = maxi(out["rays"], rig.hero.rays)
		for b in m.bones:
			out["nan"] = out["nan"] or not (m.q[b] as Quaternion).is_finite()
			if was.size() == m.bones and i > 30:
				out["joint"] = maxf(out["joint"], rad_to_deg((was[b] as Quaternion).angle_to(m.q[b])) / DT)
		was = (m.q as Array[Quaternion]).duplicate()
		out["far"] = maxf(out["far"], Vector2(h.global_position.x - w.global_position.x, h.global_position.z - w.global_position.z).length())
		for s in 2:
			var ends: Array = m.soles(s)
			var k: int = 0 if m._on_heel[s] else 1
			var p: Vector3 = h.global_transform * (ends[k] as Vector3)
			held[s] = held[s] + 1 if m._held[s] and m._down[s] > 0.98 else 0
			if held[s] > 6 and i > 30:
				var gy: float = rig.hero._height(p.x, p.z)
				out["in"] = maxf(out["in"], (gy - p.y) * 1000.0)
				out["over"] = maxf(out["over"], (p.y - gy) * 1000.0)
				if (old[s] as Vector3).is_finite() and k == int((old[s + 0] as Vector3).is_finite()) * k:
					var d := (p - (old[s] as Vector3)) * Vector3(1, 0, 1)
					if d.length() < 0.05:      # heel to ball is a change of what holds him, not a slide
						out["slide"] = maxf(out["slide"], d.length() / DT * 1000.0)
			old[s] = p
	return out


func _run() -> void:
	await process_frame
	_slab(Vector3(400, 1, 400), Vector3(0, -0.5, 0))                          # the flat
	var up := deg_to_rad(15.0)
	_slab(Vector3(8, 1, 30), Vector3(40, 15.0 * sin(up) - 0.5 / cos(up) + 0.0, 15.0 * cos(up)), -up)      # a ramp up toward +z, from z = 0
	_slab(Vector3(8, 0.16, 4), Vector3(80, 0.08, 6))                         # a step
	var w0 := _walker(Vector3(-20, 0, 0))
	OS.set_environment("KRATOR_HERO_PC", "")
	var plain := PlayerAvatar.attach_to_walker(w0, -DROP, null)
	plain.sync_walker(DT, true, false, Vector3(0, 0, 1.4), 0.0, false)
	ok("nobody asked for him: the figure is shown as before", plain.hero == null and plain.current_clip != "hero" and (plain.fig == null or plain.fig.visible))
	OS.set_environment("KRATOR_HERO_PC", "1")

	var w := _walker(Vector3(0, 0, -20))
	var rig := PlayerAvatar.attach_to_walker(w, -DROP, null)
	await process_frame
	ok("he is made while the world loads, before he is first seen", rig.hero != null and not rig.visible and plain.hero == null)
	rig.sync_walker(0.0, true, false, Vector3.ZERO, PI, false)
	ok("asked for, he stands in its place", rig.hero != null and rig.hero.visible and rig.visible and (rig.fig == null or not rig.fig.visible))
	if rig.hero == null:
		quit(1)
		return
	var r: Dictionary = await _go(w, rig, 3.0, Vector3(0, 0, 1.45))
	ok("walking on a collider, his feet hold and touch it", r["slide"] < 60.0 and r["in"] < 12.0 and r["over"] < 16.0, "%.0f mm/s, %.0f mm in, %.0f mm over, %d rays a frame" % [r["slide"], r["in"], r["over"], r["rays"]])
	ok("he is where the walker is", r["far"] < 0.03, "%.3f m" % r["far"])
	r = await _go(w, rig, 3.0, Vector3(0, 0, 6.0))
	ok("at the worlds' own pace, 6 m/s, he runs, and into nothing", not r["nan"] and r["in"] < 30.0, "%.0f mm in, %.0f mm over, %.0f mm/s, joints %.0f degrees a second" % [r["in"], r["over"], r["slide"], r["joint"]])
	r = await _go(w, rig, 1.5, Vector3(0, 0, 30.0))
	ok("at 30 m/s his legs do what legs can and no more", not r["nan"] and r["joint"] < 2600.0, "joints %.0f degrees a second" % r["joint"])
	r = await _go(w, rig, 2.0, Vector3(1.45, 0, 0))
	r = await _go(w, rig, 3.0, Vector3(1.45, 0, 0), Vector3(-90.0, 0, -60.0))
	ok("the world moved from under him: his feet come along", r["joint"] < 1300.0 and not r["nan"], "joints %.0f degrees a second" % r["joint"])
	r = await _go(w, rig, 1.5, Vector3.ZERO)
	ok("he stops", r["slide"] < 60.0 and rig.hero.hero.motion.speed == 0.0, "%.0f mm/s" % r["slide"])
	w.position = Vector3(40, DROP + 0.02, -1.0)
	r = await _go(w, rig, 5.0, Vector3(0, 0, 1.45))
	ok("up a ramp of 15 degrees", w.position.y > 2.0 and r["in"] < 25.0 and r["over"] < 25.0, "%.1f m up, %.0f mm in, %.0f mm over, %.0f mm/s" % [w.position.y - DROP, r["in"], r["over"], r["slide"]])
	w.position = Vector3(80, DROP + 0.18, 5.0)
	r = await _go(w, rig, 1.5, Vector3(0, 0, 0.0))
	r = await _go(w, rig, 4.0, Vector3(0, 0, 1.2))
	ok("off a kerb of 16 cm", w.position.y < DROP + 0.05 and not r["nan"] and r["joint"] < 1600.0, "joints %.0f degrees a second" % r["joint"])
	rig.sync_mounted(DT, false, 0.0, 1.4)
	ok("in a saddle the old figure takes over", not rig.hero.visible and (rig.fig == null or rig.fig.visible))
	rig.sync_walker(DT, true, true, Vector3.ZERO, 0.0, false)
	ok("and in first person neither is seen", not rig.visible)
	if FileAccess.file_exists("res://data/characters/pieces/mpfb_female/base.glb"):        # (the figure tells him which body the preset has)
		var was: float = rig.hero.hero.metre
		rig.reload_from_preset({"id": "other", "culture": "iziz", "gender": "female", "morph": {"height": -1.0}})
		rig.sync_walker(DT, true, false, Vector3.ZERO, 0.0, false)
		ok("another preset: he is fitted to its build", rig.hero != null and rig.hero.hero.fit != null and rig.hero.hero.fit.woman and rig.hero.hero.metre < 0.85, "legs %.2f of his, %.2f before" % [rig.hero.hero.metre if rig.hero != null else 0.0, was])
	else:
		print("     another preset: the woman's pieces are not in this checkout")
	print("hero_stand_in_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
