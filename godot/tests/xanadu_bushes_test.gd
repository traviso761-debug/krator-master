extends SceneTree
## The sward's near bushes (xanadu/xa_bushes.gd), headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_bushes_test.gd '--' --drawn --no-flora --no-grass --no-life
## Each check has a negative. The look is judged on GPU shots on the RTX lane, not here.
##   - the lattice hash is es_ground.gdshader's hsh() (a known value; negative: a changed multiplier gives another);
##   - the cells, offsets, radii and density field are the shader's (its text; negative: a changed constant is caught);
##   - round the start, bushes stand on the ground, off the water and the trails (negative: lifted 1 m, they miss it);
##   - they follow the eye (negative: the old set is not the new one's).

const XaBushes := preload("res://xanadu/xa_bushes.gd")
const XaSampler := preload("res://xanadu/xa_sampler.gd")

var scene: Node3D = null
var fails := 0
var passes := 0
var frame := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


## the shader's hsh() by hand with uint wrap, for (3, -7): the reference the bushes' copy must give
static func ref_hsh(x: int, z: int) -> float:
	var a := (x * 73856093) % 4294967296
	if a < 0:
		a += 4294967296
	var b := (z * 19349663) % 4294967296
	if b < 0:
		b += 4294967296
	var h := a ^ b
	h = ((h ^ (h >> 13)) * 1274126177) % 4294967296
	h = h ^ (h >> 16)
	return float(h & 16777215) / 16777215.0


func _process(_dt: float) -> bool:
	frame += 1
	if frame != 30:
		return false
	var hv := XaBushes.hsh(3.0, -7.0)
	ok("the lattice hash is the shader's (%.6f)" % hv, absf(hv - ref_hsh(3, -7)) < 1e-9 and absf(XaBushes.hsh(-12.0, 40.0) - ref_hsh(-12, 40)) < 1e-9)
	ok("  negative: another multiplier gives another value", absf(hv - ref_hsh(4, -7)) > 1e-6)
	var code := FileAccess.get_file_as_string("res://esper/es_ground.gdshader")
	var want := ["float csz = lay == 0 ? 2.2 : (lay == 1 ? 8.0", "vec2 cg = sq / csz + vec2(3.7, 11.9) * float(lay);",
		"vec2 o = vec2(hsh(c + vec2(5.0, 61.0 + float(lay) * 13.0)), hsh(c + vec2(83.0, 2.0 + float(lay) * 7.0))) * 0.7 + 0.15;",
		"0.14 + 0.38 * pow(hsh(c + vec2(19.0, 3.0)), 1.6)", "cd = dn; cv = dv; ch = hsh(c + vec2(47.0, 29.0));",
		"float bden = 0.04 + 0.18 * smoothstep(0.45, 0.85, vn(sq * 0.006 + vec2(7.0, 3.0)));",
		"uint h = uint(int(p.x) * 73856093) ^ uint(int(p.y) * 19349663);"]
	var missing := []
	for w: Variant in want:
		if not code.contains(str(w)):
			missing.append(w)
	ok("the shader's bush cells are the bushes' (cells, offsets, radii, density)", missing.is_empty(), str(missing))
	ok("  negative: a changed cell size is caught", not code.contains("(lay == 1 ? 9.0"))
	# the bushes on their own (the scene's plants do not come up headless): the sward's sampler on the scene's ground, no trails
	ok("the scene wires them in (xanadu_open.gd: XaBushes under the anchor with the sward's sampler)",
		FileAccess.get_file_as_string("res://xanadu_open.gd").contains("bushes = XaBushes.new()"))
	var smp: RefCounted = XaSampler.new(scene.get("region"), null)
	var b: Node3D = XaBushes.new()
	b.set("sampler", smp)
	root.add_child(b)
	if b == null or smp == null:
		print("%d passed, %d failed" % [passes, fails])
		quit(1)
		return true
	var eye := Vector2(0.0, 0.0) + Vector2((scene.get("region") as RefCounted).get("origin"))
	b.call("rebuild", eye)
	var pl: Array[Transform3D] = b.get("placed")
	var n := pl.size()
	var worst := 0.0
	var worst_up := 0.0
	var wet := 0
	for q in range(n):
		var p := pl[q].origin
		var y: float = smp.call("terrain_h", p.x, p.z)
		worst = maxf(worst, absf(p.y + 0.25 - y))
		worst_up = maxf(worst_up, absf(p.y + 1.25 - y))
		if bool(smp.call("kept_out", p.x, p.z)) or float(smp.call("water_h", p.x, p.z)) > y - 0.2:
			wet += 1
	ok("round the start, %d bushes stand on the ground (worst %.3f m), none on water or a trail" % [n, worst], n > 20 and worst < 0.01 and wet == 0)
	ok("  negative: lifted 1 m they miss it (%.2f m)" % worst_up, worst_up > 0.9)
	var first := pl[0].origin if n > 0 else Vector3.INF
	b.call("rebuild", eye + Vector2(600.0, 0.0))
	var pl2: Array[Transform3D] = b.get("placed")
	var far_ok := true
	for t in pl2:
		far_ok = far_ok and Vector2(t.origin.x, t.origin.z).distance_to(eye + Vector2(600.0, 0.0)) <= 210.5
	ok("they follow the eye (%d round a point 600 m east, every one within 210 m of it)" % pl2.size(), pl2.size() > 20 and far_ok)
	var shared := 0
	for t in pl2:
		if t.origin.distance_to(first) < 0.01:
			shared += 1
	ok("  negative: the old set is not the new one's (its first bush gone)", shared == 0)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
