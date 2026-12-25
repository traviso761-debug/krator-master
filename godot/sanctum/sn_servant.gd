extends RefCounted
## THE SERVITORS, KEPT: the Ancients' machines in a servant's dress (PLAN-INTERIORS 5.1: "the Ancients' own machines kept, not
## feral"). They are not citizens: no bed, no wage, no name in the sim. Nobody sees what they go on. A STEWARD is two metres of
## pleated cloth on a bronze frame, a blank porcelain face with one closed line across it, a ring behind the head with a lamp on it.
## It turns its face to whoever is near, and it never comes nearer than a metre and a half. A TRAY is a table that arrives.
## All face +z; build(z) once a servitor, then `round` (a walk there and back) or `stand` (it only turns its head).

const Kit := preload("res://sanctum/sn_kit.gd")
const Face := preload("res://sanctum/sn_face.gd")

const KEYS := ["mask", "brass", "gilt", "brzb", "brz", "dam", "velv", "obs", "g.warm", "cel", "blkc", "musl"]


## a pleated skirt as a closed surface: prof [(r, y)], n pleats, amp: how deep, at the hem and at the waist
static func pleats(k: Kit, key: String, prof: PackedVector2Array, n: int, amp: Vector2) -> void:
	var rows: Array = []
	var m := n * 6
	for j in prof.size():
		var t := float(j) / (prof.size() - 1)
		var row := PackedVector3Array()
		for i in m + 1:
			var a := TAU * (i % m) / m
			var w := cos(a * n)
			var r := prof[j].x * (1.0 + lerpf(amp.x, amp.y, t) * signf(w) * pow(absf(w), 0.6))
			row.append(Vector3(cos(a) * r, prof[j].y, sin(a) * r))
		rows.append(row)
	k.sheet(key, rows, true, -1.0)


## o: cloth, sash, holds ("tea" | "lamp" | "mask" | ""), reach (its arms up and before it, taking something down), h (its height over 2.15), glow
static func steward(z: Node3D, nm: String, xf: Transform3D, o := {}) -> Dictionary:
	var cloth: String = o.get("cloth", "dam")
	var glow: String = o.get("glow", "g.warm")
	var k := Kit.new()
	pleats(k, cloth, PackedVector2Array([Vector2(0.40, 0.015), Vector2(0.375, 0.12), Vector2(0.315, 0.45), Vector2(0.245, 0.85), Vector2(0.190, 1.12), Vector2(0.165, 1.24)]), 15, Vector2(0.10, 0.03))
	k.lathe("gilt", PackedVector2Array([Vector2(0.408, 0.0), Vector2(0.414, 0.03), Vector2(0.395, 0.035)]), 30)
	k.lathe(str(o.get("sash", "velv")), PackedVector2Array([Vector2(0.172, 1.17), Vector2(0.186, 1.19), Vector2(0.186, 1.31), Vector2(0.172, 1.33), Vector2(0.172, 1.33), Vector2(0.10, 1.334)]), 22)      # (closed over the top: the body in it is flatter than round, and one looked down into the hoop)
	k.lathe("gilt", PackedVector2Array([Vector2(0.176, 1.235), Vector2(0.194, 1.240), Vector2(0.194, 1.262), Vector2(0.176, 1.268)]), 22)
	k.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.78)), Vector3.ZERO))
	k.lathe(cloth, PackedVector2Array([Vector2(0.170, 1.31), Vector2(0.196, 1.42), Vector2(0.222, 1.56), Vector2(0.205, 1.645), Vector2(0.120, 1.70)]), 26)
	k.pop()
	# the collar: three plates standing off the shoulders, the last a dish the face stands in
	for q: Array in [[0.235, 1.600, 0.150, 1.655], [0.195, 1.650, 0.120, 1.700], [0.150, 1.692, 0.085, 1.745]]:
		k.lathe("gilt" if q[0] == 0.195 else "brzb", PackedVector2Array([Vector2(q[0], q[1]), Vector2(float(q[0]) + 0.004, float(q[1]) + 0.012), Vector2(q[2], q[3])]), 28)
	k.lathe("brass", PackedVector2Array([Vector2(0.040, 1.70), Vector2(0.040, 1.86)]), 12)
	for y: float in [1.755, 1.785, 1.815]:
		k.lathe("gilt", PackedVector2Array([Vector2(0.040, y - 0.008), Vector2(0.052, y), Vector2(0.040, y + 0.008)]), 14)
	var root: Node3D = z.call("mover", nm, k, xf)
	var hk := Kit.new()          # the head: its middle at the origin
	hk.push(Transform3D(Basis.from_scale(Vector3(0.86, 1.30, 0.90)), Vector3.ZERO))
	hk.lathe("mask", PackedVector2Array([Vector2(0.0, -0.140), Vector2(0.034, -0.133), Vector2(0.066, -0.112), Vector2(0.095, -0.076), Vector2(0.113, -0.030), Vector2(0.119, 0.018), Vector2(0.114, 0.062), Vector2(0.096, 0.102), Vector2(0.064, 0.131), Vector2(0.030, 0.143), Vector2(0.0, 0.146)]), 30)
	hk.pop()
	var line := PackedVector3Array()
	for j in 13:
		var a := deg_to_rad(-52.0 + 104.0 * j / 12.0)
		line.append(Vector3(sin(a) * 0.1035, 0.012 - 0.010 * cos(a * 1.7), cos(a) * 0.1085))
	hk.tube("obs", line, 0.0042, 6, true)
	hk.push(Transform3D(Basis.from_scale(Vector3(0.90, 1.0, 0.94)), Vector3(0, 0, -0.004)))
	for q: Array in [[0.120, 0.075, 0.105], [0.106, 0.105, 0.140], [0.080, 0.140, 0.180], [0.045, 0.180, 0.228]]:
		hk.lathe("gilt", PackedVector2Array([Vector2(float(q[0]) - 0.03, q[1]), Vector2(q[0], q[1]), Vector2(q[0], q[1]), Vector2(q[0], q[2]), Vector2(float(q[0]) - 0.028, float(q[2]) + 0.001)]), 26)
	hk.pop()
	var ring := PackedVector3Array()
	for j in 41:
		var a := TAU * j / 40.0
		ring.append(Vector3(cos(a) * 0.255, 0.045 + sin(a) * 0.255, -0.085))
	hk.tube("brass", ring, 0.0075, 7)
	for s: float in [-1.0, 1.0]:
		hk.tube("brass", PackedVector3Array([Vector3(s * 0.100, 0.05, -0.04), Vector3(s * 0.255, 0.045, -0.085)]), 0.0045, 5)
	hk.ball(glow, Vector3(0, 0.318, -0.085), 0.026, 12)
	hk.lathe_at("brass", Vector2(0, -0.085), PackedVector2Array([Vector2(0.020, 0.292), Vector2(0.024, 0.300), Vector2(0.012, 0.305)]), 10)
	var head: Node3D = z.call("mover", nm + "Head", hk)
	var ak := Kit.new()          # the arms: the shoulders' line at the origin's height
	for s: float in [-1.0, 1.0]:
		var sh := Vector3(s * 0.205, 0.0, 0.0)
		var up: bool = o.get("reach", false)
		var el := Vector3(s * 0.300, 0.030, 0.190) if up else Vector3(s * 0.285, -0.285, 0.075)
		var wr := Vector3(s * 0.105, 0.235, 0.330) if up else Vector3(s * 0.085, -0.335, 0.315)
		ak.tube(cloth, PackedVector3Array([sh, sh.lerp(el, 0.5) + Vector3(s * 0.015, 0, 0), el, el.lerp(wr, 0.42)]), PackedFloat32Array([0.060, 0.056, 0.058, 0.070]), 12, true)
		ak.tube("mask", PackedVector3Array([el.lerp(wr, 0.36), wr]), PackedFloat32Array([0.026, 0.019]), 9, true)
		ak.push(Transform3D(Basis(Vector3.UP, s * 0.7) * Basis.from_scale(Vector3(1.0, 0.45, 1.6)), wr + Vector3(-s * 0.018, 0.0, 0.028)))
		ak.ball("mask", Vector3.ZERO, 0.030, 12)
		ak.pop()
	match str(o.get("holds", "")):
		"tea":
			ak.push(Transform3D(Basis.IDENTITY, Vector3(0, -0.318, 0.37)))
			ak.lathe("brz", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.17, 0.0), Vector2(0.185, 0.022), Vector2(0.178, 0.022), Vector2(0.165, 0.008), Vector2(0.0, 0.008)]), 26)
			ak.lathe("cel", PackedVector2Array([Vector2(0.0, 0.01), Vector2(0.040, 0.01), Vector2(0.068, 0.045), Vector2(0.066, 0.082), Vector2(0.034, 0.112), Vector2(0.016, 0.116), Vector2(0.0, 0.130)]), 16)
			ak.tube("cel", PackedVector3Array([Vector3(0.055, 0.045, 0), Vector3(0.095, 0.070, 0), Vector3(0.108, 0.098, 0)]), 0.009, 6, true)
			for a: float in [2.3, 3.5]:
				ak.push(Transform3D(Basis.IDENTITY, Vector3(cos(a) * 0.12, 0.008, sin(a) * 0.12)))
				ak.lathe("cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.018, 0.0), Vector2(0.031, 0.045), Vector2(0.027, 0.045), Vector2(0.014, 0.008), Vector2(0.0, 0.008)]), 12)
				ak.pop()
			ak.pop()
		"lamp":
			ak.push(Transform3D(Basis.IDENTITY, Vector3(0, -0.36, 0.345)))
			ak.prism("brz", Kit.cruci(0.075, 0.075, 2, 0.02), -0.02, 0.0, {"bot": true})
			ak.prism(glow, Kit.cruci(0.055, 0.055, 2, 0.014), 0.0, 0.15, {"top": false})
			ak.prism("brz", Kit.cruci(0.075, 0.075, 2, 0.02), 0.15, 0.17, {"bot": true})
			ak.prism("brz", Kit.cruci(0.040, 0.040, 2, 0.012), 0.17, 0.20)
			ak.pop()
		"mask":      # (a cushion on a tray, and on it, leaning back, one white face. It is a node of its own, `gift`: whoever takes it leaves the cushion)
			ak.push(Transform3D(Basis.IDENTITY, Vector3(0, -0.318, 0.40)))
			ak.bx("brz", -0.205, 0.0, -0.170, 0.205, 0.016, 0.170, 0.006)
			ak.bx("velv", -0.180, 0.016, -0.145, 0.180, 0.066, 0.145, 0.022, "b")
			ak.tube("gilt", PackedVector3Array([Vector3(-0.178, 0.041, -0.143), Vector3(0.178, 0.041, -0.143), Vector3(0.178, 0.041, 0.143), Vector3(-0.178, 0.041, 0.143), Vector3(-0.178, 0.041, -0.143)]), 0.0055, 6)
			for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				ak.ball("gilt", Vector3(q.x * 0.181, 0.041, q.y * 0.146), 0.013, 8)
			ak.tube("brass", PackedVector3Array([Vector3(0, 0.05, -0.105), Vector3(0, 0.235, -0.150)]), 0.006, 6, true)      # (what it leans on)
			ak.pop()
	var arms: Node3D = z.call("mover", nm + "Arms", ak)
	var gift: Node3D = null
	if o.get("holds", "") == "mask":
		var gk := Kit.new()
		Face.draw(gk, "mask", 0.125, 0.13, 26, 38)
		gift = z.call("mover", nm + "Gift", gk)
		gift.transform = Transform3D(Basis(Vector3.RIGHT, -0.50), Vector3(0, -0.318 + 0.205, 0.385))
		z.remove_child(gift)
		arms.add_child(gift)
	for n: Node3D in [head, arms]:
		z.remove_child(n)
		root.add_child(n)
	head.position = Vector3(0, 1.985, 0.012)
	arms.position = Vector3(0, 1.555, 0.0)
	var s: float = o.get("s", 1.0)
	root.transform = xf * Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3.ZERO)
	_solid(z, nm, root, s)
	return {"root": root, "head": head, "arms": arms, "gift": gift, "s": s, "yaw": xf.basis.get_euler().y, "hy": 0.0, "hp": 0.0, "bow": 0.0, "t": 0.0}


## two metres of bronze and cloth stop whoever comes against them, and let by whoever goes on leaning for a second (as the residents do: sn_folk.gd).
## A body of its own beside the figure: the figure is scaled, and a scaled body is no body
const GIVES_S := 0.9
static func _solid(z: Node3D, nm: String, root: Node3D, s: float) -> void:
	var host: Node = z.get("host")
	var b := AnimatableBody3D.new()
	b.name = nm + "Body"
	b.sync_to_physics = false
	var cs := CollisionShape3D.new()
	var cy := CylinderShape3D.new()
	cy.radius = 0.31 * s
	cy.height = 2.0 * s
	cs.shape = cy
	cs.position = Vector3(0, 1.0 * s, 0)
	b.add_child(cs)
	z.add_child(b)
	b.position = root.position
	root.set_meta("body", b)
	var lean := [0.0]
	(z.get("pticks") as Array).append(func(dt: float) -> void:
		var at := z.transform * root.position
		var v: Vector3 = host.call("eye_feet")
		var q := Vector2(at.x - v.x, at.z - v.z).length() if absf(at.y - v.y) < 2.0 else 9.0
		var t: float = lean[0]
		t = minf(t + dt, 9.0) if q < 0.78 else (t if t >= GIVES_S and q < 1.2 else 0.0)
		lean[0] = t
		b.position = root.position if q > 0.66 and t < GIVES_S else Vector3(root.position.x, root.position.y - 60.0, root.position.z))


## its face to whoever is within `reach` and in front of it, and a small nod in its walk
static func look(z: Node3D, a: Dictionary, dt: float, reach := 7.0) -> void:
	var host: Node = z.get("host")
	var root: Node3D = a["root"]
	var eye: Vector3 = (host.call("eye_feet") as Vector3) + Vector3(0, 1.6, 0)
	var l: Vector3 = root.global_transform.affine_inverse() * eye
	var hy := 0.0
	var hp := 0.0
	if l.length() < reach and absf(atan2(l.x, l.z)) < 1.9:
		hy = clampf(atan2(l.x, l.z), -1.15, 1.15)
		hp = clampf(-atan2(l.y - 1.98, Vector2(l.x, l.z).length()), -0.3, 0.45)
	a["hy"] = lerpf(float(a["hy"]), hy, clampf(dt * 1.7, 0.0, 1.0))
	a["hp"] = lerpf(float(a["hp"]), hp + 0.35 * float(a["bow"]), clampf(dt * 1.7, 0.0, 1.0))
	(a["head"] as Node3D).rotation = Vector3(a["hp"], a["hy"], 0.0)


static func stand(z: Node3D, a: Dictionary) -> void:
	z.call("tick", func(dt: float) -> void:
		look(z, a, dt))


## there and back along pts (the zone's own axes), `wait` seconds at each end; it stops for whoever is in its way
static func beat(z: Node3D, a: Dictionary, pts: PackedVector3Array, speed := 0.55, wait := 9.0, at0 := 0.0) -> void:
	var host: Node = z.get("host")
	var run := PackedFloat32Array([0.0])
	for j in range(1, pts.size()):
		run.append(run[j - 1] + pts[j].distance_to(pts[j - 1]))
	var L := run[run.size() - 1]
	a.merge({"d": at0 * L, "dir": 1.0, "hold": 0.0}, true)
	var pos := func(d: float) -> Vector3:
		var j := 0
		while j < run.size() - 2 and d > run[j + 1]:
			j += 1
		return pts[j].lerp(pts[j + 1], clampf((d - run[j]) / maxf(run[j + 1] - run[j], 1e-4), 0.0, 1.0))
	z.call("tick", func(dt: float) -> void:
		var root: Node3D = a["root"]
		a["t"] = float(a["t"]) + dt
		look(z, a, dt)
		var p: Vector3 = root.position
		var foot: Vector3 = (z as Node3D).global_transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		var ahead: Vector3 = (pos.call(clampf(float(a["d"]) + 0.8 * float(a["dir"]), 0.0, L)) as Vector3) - p
		var to := foot - p
		var blocked: bool = to.length() < 1.6 and (ahead.length() < 0.05 or to.normalized().dot(ahead.normalized()) > 0.2)
		if float(a["hold"]) > 0.0:
			a["hold"] = float(a["hold"]) - dt
		elif not blocked:
			var d := float(a["d"]) + dt * speed * float(a["dir"])
			if d <= 0.0 or d >= L:
				d = clampf(d, 0.0, L)
				a["dir"] = -float(a["dir"])
				a["hold"] = wait
			a["d"] = d
			root.position = (pos.call(d) as Vector3) + Vector3(0, 0.004 + 0.004 * sin(float(a["t"]) * 1.9), 0)
			if ahead.length() > 0.05:
				a["yaw"] = lerp_angle(float(a["yaw"]), atan2(ahead.x, ahead.z), clampf(dt * 1.5, 0.0, 1.0))
		root.basis = Basis(Vector3.UP, a["yaw"]).scaled(Vector3.ONE * float(a["s"])))
	var first: Node3D = a["root"]
	first.position = pos.call(float(a["d"]))
	(first.get_meta("body") as Node3D).position = first.position      # (or it stands where the figure was made until the zone is first shown, and stops one there)
