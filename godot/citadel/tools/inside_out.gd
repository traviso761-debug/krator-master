extends SceneTree
## INSIDE OUT (2026-12-24): every piece of a zone that hangs together, by itself: does it look away from its own middle? Prints those that do not.
##     godot --headless --path godot -s res://citadel/tools/inside_out.gd -- <zone> [<zone> ...]
## A vault, a dome or a pool seen from within rightly does not, nor does a hanging or a long bent thing: read the list, do not obey it.
const Plan := preload("res://citadel/cd_plan.gd")
const Zone := preload("res://citadel/cd_zone.gd")
const Mats := preload("res://citadel/cd_mats.gd")
var done := false
func look(id: String, nm: String, key: String, b: Object) -> void:
	# pieces: runs of vertices that hang together
	var n: int = b.v.size()
	var par := PackedInt32Array()
	par.resize(n)
	for i in n:
		par[i] = i
	var find := func(a: int) -> int:
		while par[a] != a:
			par[a] = par[par[a]]
			a = par[a]
		return a
	for i in range(0, b.i.size(), 3):
		var r: int = find.call(b.i[i])
		for j in 2:
			var q: int = find.call(b.i[i + 1 + j])
			if q != r:
				par[q] = r
	var sum := {}
	for i in n:
		var r: int = find.call(i)
		if not sum.has(r):
			sum[r] = [Vector3.ZERO, 0, 0.0, 0.0, 0, AABB(b.v[i], Vector3.ZERO)]
		sum[r][0] += b.v[i]
		sum[r][1] += 1
		sum[r][5] = (sum[r][5] as AABB).expand(b.v[i])
	for i in range(0, b.i.size(), 3):
		var r: int = find.call(b.i[i])
		var A: Vector3 = b.v[b.i[i]]
		var B: Vector3 = b.v[b.i[i + 1]]
		var C: Vector3 = b.v[b.i[i + 2]]
		var x := (C - A).cross(B - A)
		var c: Vector3 = sum[r][0] / float(sum[r][1])
		sum[r][3] += x.length()
		sum[r][4] += 1
		if x.dot((A + B + C) / 3.0 - c) > 0.0:
			sum[r][2] += x.length()
	for r: int in sum:
		var q: Array = sum[r]
		if q[4] >= 80 and q[3] > 0.0 and q[2] / q[3] < 0.12:
			var bb: AABB = q[5]
			print("%s  %-26s %-14s out %.2f tris %5d  at %s size %s" % [id, nm, key, q[2] / q[3], q[4], bb.get_center().snapped(Vector3.ONE * 0.1), bb.size.snapped(Vector3.ONE * 0.1)])
func _process(_d: float) -> bool:
	if done:
		return true
	done = true
	var mats = Mats.new()
	for id: String in OS.get_cmdline_user_args():
		var z = Zone.new()
		root.add_child(z)
		z.setup(id, Plan.frame(id), mats, null, 1)
		load("res://citadel/cd_z_%s.gd" % id).build(z)
		var k = z.k
		for key: String in k.bufs:
			look(id, "-", key, k.bufs[key])
		for nm: String in k.parts:
			for key: String in k.parts[nm].bufs:
				look(id, nm, key, k.parts[nm].bufs[key])
		z.queue_free()
	quit()
	return true
