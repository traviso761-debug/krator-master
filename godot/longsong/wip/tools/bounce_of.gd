extends "res://tests/longsong_walk_test.gd"
## how much of the light that should bounce in a room does the engine's bounce know of? The house lets some of a room's lamps bounce, each for its neighbours
## too (sn_light.choose). For one that throws shadows the engine asks of every filled cell whether the lamp's ray comes to it, from a point as much as one and
## a half cells behind the lamp: whatever stands in a filled cell, or close before one, bounces nothing, and the light of all it stands for is lost with it.
## This fills the cells as the bake does and asks the same question. Run it like the walk test: --script <this> -- --zones=<a,b> --part=lamps --no-crowd
func _cells_of(z: Node3D, g: Dictionary) -> Dictionary:
	var s: Vector3 = g["s"]
	var n: int = {0: 64, 1: 128, 2: 256, 3: 512}[int(g["sub"])]
	var cell := maxf(s.x, maxf(s.y, s.z)) / n
	var W := Vector3i((s / cell).ceil()) + Vector3i.ONE
	var grid := PackedInt32Array()
	grid.resize(W.x * W.y * W.z)
	var names: Array = [""]
	var to := (Transform3D(Basis(Vector3.UP, float(g.get("yaw", 0.0))), g["c"]) * Transform3D(Basis.IDENTITY, -s * 0.5)).affine_inverse()
	to = Transform3D(Basis.from_scale(Vector3.ONE / cell), Vector3.ZERO) * to
	var out: Array = g.get("without", [])
	var inv := z.global_transform.affine_inverse()
	for c: Node in z.find_children("*", "GeometryInstance3D", true, false):
		var gi := c as GeometryInstance3D
		if gi.gi_mode != GeometryInstance3D.GI_MODE_STATIC:
			continue
		var key := str(c.get_meta("key", ""))
		var mesh: Mesh = null
		var xfs: Array = []
		if c is MeshInstance3D:
			if out.has(key):
				continue
			mesh = (c as MeshInstance3D).mesh
			xfs.append(Transform3D.IDENTITY)
		elif c is MultiMeshInstance3D and (c as MultiMeshInstance3D).multimesh != null:
			var mm := (c as MultiMeshInstance3D).multimesh
			mesh = mm.mesh
			xfs = c.get_meta("xfs", [])
		if mesh == null:
			continue
		names.append(String(c.name))
		var who := names.size() - 1
		var f := mesh.get_faces()
		for x: Transform3D in xfs:
			var q: PackedVector3Array = (to * inv * gi.global_transform * x) * f
			for i in range(0, q.size() - 2, 3):
				var a := q[i]
				var u := q[i + 1] - a
				var v := q[i + 2] - a
				var m := int(ceilf(sqrt(maxf(u.length_squared(), maxf(v.length_squared(), (u - v).length_squared()))) * 1.7))
				if m <= 1:
					var p := Vector3i((a + (u + v) * 0.3333).floor())
					if p.x >= 0 and p.y >= 0 and p.z >= 0 and p.x < W.x and p.y < W.y and p.z < W.z:
						grid[p.x + W.x * (p.y + W.y * p.z)] = who
					continue
				for j in m + 1:
					for l in m + 1 - j:
						var p := Vector3i((a + u * (float(j) / m) + v * (float(l) / m)).floor())
						if p.x >= 0 and p.y >= 0 and p.z >= 0 and p.x < W.x and p.y < W.y and p.z < W.z:
							grid[p.x + W.x * (p.y + W.y * p.z)] = who
	return {"grid": grid, "W": W, "to": to, "cell": cell, "names": names}


static func _at(C: Dictionary, p: Vector3) -> int:
	var W: Vector3i = C["W"]
	var q := Vector3i(p.floor())
	if q.x < 0 or q.y < 0 or q.z < 0 or q.x >= W.x or q.y >= W.y or q.z >= W.z:
		return 0
	return (C["grid"] as PackedInt32Array)[q.x + W.x * (q.y + W.y * q.z)]


func _knows(C: Dictionary, l: Light3D, off: Vector3) -> int:
	var p: Vector3 = (C["to"] as Transform3D) * (l.position + off)
	var W: Vector3i = C["W"]
	if p.x < 0.0 or p.y < 0.0 or p.z < 0.0 or p.x > W.x or p.y > W.y or p.z > W.z:
		return -1
	var fwd := -l.transform.basis.z.normalized()
	var of := 0
	var lit := 0
	for i in 500:
		var y := 1.0 - 2.0 * (i + 0.5) / 500
		var a := i * 2.399963
		var r := sqrt(1.0 - y * y)
		var d := Vector3(cos(a) * r, y, sin(a) * r)
		if l is SpotLight3D and d.dot(fwd) < cos(deg_to_rad((l as SpotLight3D).spot_angle)) or l is AreaLight3D and d.dot(fwd) < 0.17:
			continue
		var t := 2.6
		while t < 400.0 and _at(C, p + d * t) == 0:
			t += 0.4
			var e := p + d * t
			if e.x < 0.0 or e.y < 0.0 or e.z < 0.0 or e.x > W.x or e.y > W.y or e.z > W.z:
				t = 1e9
		if t > 400.0:
			continue
		var at := (p + d * t).floor() + Vector3.ONE * 0.5
		var ld := (at - p).normalized()
		var adv := 1.0 / maxf(absf(ld.x), maxf(absf(ld.y), absf(ld.z)))
		var far := at.distance_to(p)
		far += adv - fmod(far, adv)
		var from := at - ld * far - ld.sign() * 0.45
		of += 1
		while far > -adv:
			if _at(C, from) != 0:
				if Vector3i(from.floor()) == Vector3i(at.floor()):
					lit += 1
				break
			from += ld * adv
			far -= adv
	return 100 * lit / of if of > 0 else -1


func _lamps(_share: float) -> void:
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		var z: Node3D = zones[id]
		var vols: Array = []
		var fast := "--fast" in OS.get_cmdline_user_args()      # (only who stands for whom, not who is walled in)
		for g: Dictionary in [z.get("gi_spec")] + (z.get("gi_more") as Array):
			if not g.is_empty():
				vols.append({} if fast else _cells_of(z, g))
		if vols.is_empty():
			continue
		var before := {}
		var had := {}
		var rooms: Array = Light._boxes(z)
		for l: Light3D in (z.get("lamps") as Array):
			before[l] = l.light_indirect_energy
			var reach: AABB = l.global_transform * l.get_aabb()
			had[l] = Light.strength(l) if l.light_bake_mode != Light3D.BAKE_DISABLED and rooms.any(func(x: AABB) -> bool: return x.intersects(reach)) else 0.0
		Light.choose(z)
		var kind := {}
		for q: Array in (z.get("hours") as Array):
			kind[q[0]] = str(q[2])
		var all := {}      # when -> [what should bounce, what does]
		for l: Light3D in (z.get("lamps") as Array):
			if l.light_bake_mode == Light3D.BAKE_DISABLED:
				continue
			var got: Array = []
			for C: Dictionary in vols:
				got.append(100 if fast or not l.shadow_enabled else _knows(C, l, Vector3.ZERO))
			var best: int = 0
			var inside := false
			for x: int in got:
				if x >= 0:
					inside = true
					best = maxi(best, x)
			if not inside:
				best = 100
			var w := Light.strength(l)
			var k: String = kind.get(l, "always")
			if w < 1e5:
				if not all.has(k):
					all[k] = [0.0, 0.0]
				all[k][0] += w
				all[k][1] += w * best / 100.0
			if not fast:
				print("  %s: %s %s at (%.2f, %.2f, %.2f), e %.2f, shadow %s, gi %.2f, carries %.2f times its own; strength %.1f; known %s" % [id, k, l.get_class().trim_suffix("3D"), l.position.x, l.position.y, l.position.z,
				float(l.get_meta("e", l.light_energy)), l.shadow_enabled, before[l], l.light_indirect_energy / maxf(0.0001, float(before[l])), w, got])
		# who stands for whom, and do the two burn at the same hours?
		var odd := {}
		for l: Light3D in had:
			var w: float = had[l]
			if l.light_bake_mode != Light3D.BAKE_DISABLED or w <= 0.0 or w > 1e5:
				continue
			var to: Light3D = null
			var near := INF
			for q: Light3D in had:
				if q.light_bake_mode == Light3D.BAKE_DISABLED or float(had[q]) > 1e5 or float(had[q]) <= 0.0:
					continue
				var d: float = Light._apart(q, l)
				if d < near:
					near = d
					to = q
			if to != null and str(kind.get(to, "always")) != str(kind.get(l, "always")):
				var t := "%s (%.1f, %.1f, %.1f) stands for lamps of the %s" % [kind.get(to, "always"), to.position.x, to.position.y, to.position.z, kind.get(l, "always")]
				odd[t] = float(odd.get(t, 0.0)) + w
		for t: String in odd:
			if float(odd[t]) > 8.0:
				print("  %s: HOURS %s: %.0f" % [id, t, odd[t]])
		for k: String in (all if not fast else {}):
			print("  %s, %s: %.0f of %.0f of what should bounce does (%d%%)" % [id, k, all[k][1], all[k][0], 100.0 * float(all[k][1]) / maxf(0.001, float(all[k][0]))])
		if id == "cells" and "--try" in OS.get_cmdline_user_args():
			_tries(z, vols)
	ok("looked", true)


func _tries(z: Node3D, vols: Array) -> void:
	for l: Light3D in (z.get("lamps") as Array):
		if not l.shadow_enabled:
			continue
		var tries: Array = []
		if l is AreaLight3D and l.position.y > 11.0:
			for dy: float in [0.0, -0.2, -0.4, -0.5, -0.6, -0.7, -0.8]:
				for dx: float in ([0.0, 0.5, 0.8, 1.2, 1.6] if absf(l.position.x) < 2.0 else [0.0, 0.8]):
					tries.append(Vector3(dx, dy, 0))
		elif l is AreaLight3D and l.position.y > 4.4 and l.position.z > 15.0 and l.position.x < 0.0:
			for dy: float in [0.0, -0.2, -0.3, -0.4, -0.5, -0.6, -0.7]:
				tries.append(Vector3(0, dy, 0))
		elif l is OmniLight3D and l.position.y > 2.8 and l.position.z > 15.0 and l.position.x < -2.0:
			for dy: float in [0.0, 0.1, 0.2, 0.3, 0.4, 0.5]:
				tries.append(Vector3(0, dy, 0))
		for o: Vector3 in tries:
			var got: Array = []
			for C: Dictionary in vols:
				got.append(_knows(C, l, o))
			print("  TRY %s (%.2f, %.2f, %.2f) moved by (%.1f, %.1f): %s" % [l.get_class(), l.position.x, l.position.y, l.position.z, o.x, o.y, got])
