extends SceneTree
## The Ancient rocket launcher and its rocket (krator/combat/kancient_launcher.gd), headless:
##   <godot> --headless --path godot --script res://tests/ancient_launcher_test.gd
## The contract the rocket code relies on (Aim, Muzzle on Aim's -Z, Breech, Exhaust, min y = 0, the nose along -Z, no
## light), the triangle budgets, the winding (clockwise fronts), that aiming moves only what is under Aim, and negative
## cases that each must fail the same checks. PASS or FAIL per check; any FAIL exits 1.
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var l := KAncientLauncher.launcher()
	var r := KAncientLauncher.rocket()
	var lb := KAncientLauncher.check_launcher(l)
	ok("launcher meets the contract", lb.is_empty(), str(lb))
	var rb := KAncientLauncher.check_rocket(r)
	ok("rocket meets the contract", rb.is_empty(), str(rb))

	var aim := l.get_node_or_null("Aim") as Node3D
	ok("Aim exists, 1.0-1.3 m up", aim != null and aim.position.y >= 1.0 and aim.position.y <= 1.3)
	var mz := l.get_node_or_null("Aim/Muzzle") as Marker3D
	ok("Muzzle is a Marker3D under Aim", mz != null)
	ok("Muzzle on Aim's -Z axis, in front of the pivot", mz != null and absf(mz.position.x) < 1e-4 and absf(mz.position.y) < 1e-4 and mz.position.z < -0.8, str(mz.position) if mz else "")
	var br := l.get_node_or_null("Aim/Breech") as Marker3D
	ok("Breech behind the pivot on the axis", br != null and absf(br.position.x) < 1e-4 and absf(br.position.y) < 1e-4 and br.position.z > 0.4)
	var b := KAncientLauncher.bounds(l)
	ok("launcher min y = 0 within 1 mm", absf(b.position.y) <= 0.001, "%.5f" % b.position.y)
	ok("launcher size plausible (1.3-1.9 m across, 1.2-1.5 m tall)", b.size.x > 1.2 and b.size.x < 1.9 and b.size.y > 1.2 and b.size.y < 1.5, str(b.size))
	# the muzzle clears the column: the bore's mouth is beyond the base
	var ex := r.get_node_or_null("Exhaust") as Marker3D
	ok("Exhaust is a Marker3D at the tail", ex != null and ex.position.z > 0.4)
	var rbb := KAncientLauncher.bounds(r)
	ok("rocket 0.8-1.1 m long", rbb.size.z >= 0.8 and rbb.size.z <= 1.1, "%.3f" % rbb.size.z)
	ok("rocket fits the bore (and its fins)", maxf(rbb.size.x, rbb.size.y) * 0.5 < KAncientLauncher.BORE_R, "%.4f vs %.4f" % [maxf(rbb.size.x, rbb.size.y) * 0.5, KAncientLauncher.BORE_R])
	var tip := Vector3(0, 0, INF)
	var tail := Vector3(0, 0, -INF)
	for p: Vector3 in KAncientLauncher.points(r):
		if p.z < tip.z:
			tip = p
		if p.z > tail.z:
			tail = p
	ok("the rocket's nose points along -Z", tip.z < -0.45 and Vector2(tip.x, tip.y).length() < 0.03, str(tip))
	ok("no light or flame on the rocket", r.find_children("*", "Light3D", true, false).is_empty() and r.find_children("*", "GPUParticles3D", true, false).is_empty())

	var lt := KAncientLauncher.triangles(l)
	var rt := KAncientLauncher.triangles(r)
	ok("launcher triangles 2k-15k", lt > 2000 and lt < 15000, str(lt))
	ok("rocket triangles 400-4k", rt > 400 and rt < 4000, str(rt))
	ok("launcher winding clockwise", KAncientLauncher.check_winding(l) == 0, str(KAncientLauncher.check_winding(l)))
	ok("rocket winding clockwise", KAncientLauncher.check_winding(r) == 0, str(KAncientLauncher.check_winding(r)))
	# outward normals: on the column and tube, normals point away from the axis on average
	var out_l := _outward(l.get_node("Base") as MeshInstance3D, Vector3(0, 0, 0), Vector3.UP)
	ok("base normals outward", out_l > 0.0, "%.3f" % out_l)
	var out_r := _outward(r.get_node("Body") as MeshInstance3D, Vector3.ZERO, Vector3.FORWARD)
	ok("rocket normals outward", out_r > 0.0, "%.3f" % out_r)

	# aiming: turning Aim moves the muzzle and nothing in the base
	var base_before := KAncientLauncher.points(l.get_node("Base") as Node3D)
	aim.basis = Basis.looking_at(Vector3(1.0, 0.4, -1.0).normalized(), Vector3.UP)
	var mw := KAncientLauncher._rel(l, mz).origin
	var expect := aim.position + Vector3(1.0, 0.4, -1.0).normalized() * absf(mz.position.z)
	ok("the muzzle follows Aim", mw.distance_to(expect) < 1e-3, "%s vs %s" % [mw, expect])
	var base_after := KAncientLauncher.points(l.get_node("Base") as Node3D)
	ok("the base does not move with Aim", base_before == base_after)
	var b2 := KAncientLauncher.bounds(l)
	ok("aimed up 22 deg, the tube stays off the ground", b2.position.y > -0.001, "%.4f" % b2.position.y)
	aim.basis = Basis.IDENTITY

	# the handheld variant, in the character props' grip frame
	var h := KAncientLauncher.handheld()
	var hb := KAncientLauncher.check_handheld(h)
	ok("handheld meets the grip-frame contract", hb.is_empty(), str(hb))
	var hm := h.get_node_or_null("Muzzle") as Marker3D
	var hr := h.get_node_or_null("Breech") as Marker3D
	ok("handheld Muzzle ahead (+Z), Breech behind, on one axis above the grip", hm != null and hr != null and hm.position.z > 0.6 and hr.position.z < -0.4 \
		and absf(hm.position.y - hr.position.y) < 1e-4 and hm.position.y > 0.08)
	var hbb := KAncientLauncher.bounds(h)
	ok("handheld 1.0-1.6 m long, under 0.35 m tall", hbb.size.z > 1.0 and hbb.size.z < 1.6 and hbb.size.y < 0.35, str(hbb.size))
	ok("the rocket fits the handheld bore", maxf(rbb.size.x, rbb.size.y) * 0.5 < KAncientLauncher.H_BORE_R)
	var su: Array = KAncientLauncher.HAND_PROP["support"]
	var gl := h.get_node_or_null("GripL") as Marker3D
	ok("GripL lies on HAND_PROP's support segment", gl != null and absf(gl.position.y - float(su[1])) < 0.01 and gl.position.z > float(su[2]) and gl.position.z < float(su[5]))
	var sh := h.get_node_or_null("Shoulder") as Marker3D
	var stk: Array = KAncientLauncher.HAND_PROP["stock"]
	ok("Shoulder lies within HAND_PROP's stock span", sh != null and sh.position.z < float(stk[2]) and sh.position.z > float(stk[5]))
	var htr := KAncientLauncher.triangles(h)
	ok("handheld triangles 2k-12k", htr > 2000 and htr < 12000, str(htr))
	ok("handheld winding clockwise", KAncientLauncher.check_winding(h) == 0, str(KAncientLauncher.check_winding(h)))
	var out_h := _outward(h.get_node("Body") as MeshInstance3D, Vector3(0.0, KAncientLauncher.H_AXIS_Y, 0.0), Vector3.BACK)
	ok("handheld normals outward", out_h > 0.0, "%.3f" % out_h)
	ok("no Aim on the handheld (the hand aims it)", h.get_node_or_null("Aim") == null)
	var n8 := KAncientLauncher.handheld()
	(n8.get_node("Muzzle") as Node3D).position.z = -0.9
	ok("NEG a handheld with its muzzle behind fails", not KAncientLauncher.check_handheld(n8).is_empty())
	var n9 := KAncientLauncher.handheld()
	var g9 := n9.get_node("GripL")
	n9.remove_child(g9)
	g9.free()
	ok("NEG a handheld without GripL fails", not KAncientLauncher.check_handheld(n9).is_empty())
	var n10 := KAncientLauncher.handheld()
	(n10.get_node("Body") as Node3D).position = Vector3(0.0, 0.5, 0.0)
	ok("NEG a handheld whose grip is off the origin fails", not KAncientLauncher.check_handheld(n10).is_empty())
	for n: Node in [h, n8, n9, n10]:
		n.free()

	# negative cases: each must be caught
	var n1 := KAncientLauncher.launcher()
	var a1 := n1.get_node("Aim")
	n1.remove_child(a1)
	a1.free()
	ok("NEG a launcher without Aim fails", not KAncientLauncher.check_launcher(n1).is_empty(), str(KAncientLauncher.check_launcher(n1)))
	var n2 := KAncientLauncher.launcher()
	(n2.get_node("Aim/Muzzle") as Node3D).position = Vector3(0.05, 0.0, -1.0)
	ok("NEG a muzzle off the axis fails", not KAncientLauncher.check_launcher(n2).is_empty())
	var n3 := KAncientLauncher.launcher()
	(n3.get_node("Base") as Node3D).position.y = -0.01
	ok("NEG a launcher sunk 1 cm fails", not KAncientLauncher.check_launcher(n3).is_empty())
	var n4 := KAncientLauncher.rocket()
	(n4.get_node("Body") as Node3D).rotation.y = PI
	ok("NEG a rocket turned nose-back fails", not KAncientLauncher.check_rocket(n4).is_empty(), str(KAncientLauncher.check_rocket(n4)))
	var n5 := KAncientLauncher.rocket()
	n5.add_child(OmniLight3D.new())
	ok("NEG a rocket with a light fails", not KAncientLauncher.check_rocket(n5).is_empty())
	var n6 := KAncientLauncher.rocket()
	var e6 := n6.get_node("Exhaust")
	n6.remove_child(e6)
	e6.free()
	ok("NEG a rocket without Exhaust fails", not KAncientLauncher.check_rocket(n6).is_empty())
	# a flipped triangle is caught by the winding check
	var mi := MeshInstance3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v: Vector3 in [Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0)]:
		st.set_normal(Vector3(0, 0, 1))
		st.add_vertex(v)
	mi.mesh = st.commit()
	var n7 := Node3D.new()
	n7.add_child(mi)
	ok("NEG a counter-clockwise triangle is caught", KAncientLauncher.check_winding(n7) == 1)
	for n: Node in [l, n1, n2, n3, n4, n5, n6, n7, r]:
		n.free()
	print("ancient_launcher_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## the mean of (normal . the direction away from an axis through `c` along `ax`) over a mesh's vertices
func _outward(mi: MeshInstance3D, c: Vector3, ax: Vector3) -> float:
	var t := 0.0
	var n := 0
	for s in mi.mesh.get_surface_count():
		var a := mi.mesh.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var nn: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		for i in v.size():
			var p := mi.transform * v[i] - c
			var radial := p - ax * p.dot(ax)
			if radial.length() < 0.02:
				continue
			t += nn[i].dot(radial.normalized())
			n += 1
	return t / maxf(1.0, float(n))
