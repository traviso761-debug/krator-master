extends SceneTree
## The low plants out of real leaves (xanadu/xa_undergrowth.gd) and the slope they stand on (xanadu/xa_flora.gd _lay), headless, in a few seconds:
##   godot --headless --path godot --script res://tests/xanadu_undergrowth_test.gd
## Each check has a negative. The look is judged on pictures, not here.
##   - every kind grows in all its shapes, near and coarse, and every card lies inside a piece of the leaf picture (negative: a card a little to the side);
##   - none is near-black and none is lit from within (negative: a fern a tenth as light);
##   - a round body wears a skin and a card never does, and its light normals look the way its faces do (negatives: a fern's cards, a chalice turned inside out);
##   - a cluster costs what it may, and the coarse one a third at most (negative: the near one in its place);
##   - the coarse one is the same plants in the same places (negative: another shape of the kind);
##   - on a hillside the feet lie on the ground and what stands upright stays upright (negative: set level, as they were);
##   - set in place of the library's: the old prototypes gone, the new ones named and dressed, a kind that joins the library late as well (negative: a kind
##     the library has not is not added).

const U := preload("res://xanadu/xa_undergrowth.gd")
const XaFlora := preload("res://xanadu/xa_flora.gd")
const NEAR_MOST := 1200
const DARK := 0.022                 # the least a kind may give back of the light, by and large (wet soil gives back about .03, a yew .025)
const PALE := 0.42

var passes := 0
var fails := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("PASS  " if good else "FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


## a hillside: a plane, so what stands on it is known everywhere
class Hill:
	extends RefCounted
	var gx := 0.0
	var gz := 0.0
	func height_at(x: float, z: float) -> float:
		return 40.0 + gx * x + gz * z


func _arrays(P: Dictionary, key: String) -> Array:
	return (P[key]["parts"][0]["mesh"] as ArrayMesh).surface_get_arrays(0)


func _in_a_piece(uv: Vector2, rects: Array) -> bool:
	for r: Rect2 in rects:
		if r.grow(0.0002).has_point(uv):
			return true
	return false


func _feet(P: Dictionary, key: String) -> Dictionary:
	var out := {}
	var c: PackedFloat32Array = _arrays(P, key)[Mesh.ARRAY_CUSTOM0]
	for i in range(0, c.size(), 4):
		out[Vector2i(roundi(c[i] * 100.0), roundi(c[i + 2] * 100.0))] = true
	return out


func _shared(a: Dictionary, b: Dictionary) -> float:
	var n := 0
	for k: Vector2i in a:
		n += 1 if b.has(k) else 0
	return float(n) / maxf(1.0, a.size())


func _corners(P: Dictionary, key: String) -> int:
	return (_arrays(P, key)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()


## the round bodies of a cluster (UV2.y): [its corners that wear no skin, the cards' that do, its faces, those whose light normals look the way they face]
func _round(P: Dictionary, key: String, skins: Array, inside_out := false) -> Array:
	var a := _arrays(P, key)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var T: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var O: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var out := [0, 0, 0, 0]
	for i in V.size():
		var skin := _in_a_piece(T[i], skins)
		if O[i].y > 0.5 and not skin:
			out[0] += 1
		elif O[i].y < 0.5 and skin:
			out[1] += 1
	for t in range(0, I.size(), 3):
		var p := [I[t], I[t + 1], I[t + 2]]
		if O[p[0]].y < 0.5:
			continue
		var g := (V[p[2]] - V[p[0]]).cross(V[p[1]] - V[p[0]])      # (front faces wind clockwise)
		if g.length() < 1.0e-8:
			continue
		out[2] += 1
		if g.normalized().dot((N[p[0]] + N[p[1]] + N[p[2]]).normalized()) * (-1.0 if inside_out else 1.0) > 0.0:
			out[3] += 1
	return out


## a cluster that costs too much near, or whose coarse build is not worth having
func _dear(near: int, far: int) -> bool:
	return near > NEAR_MOST or (near > 600 and far * 3 > near)


## how much of the light a cluster gives back, by and large: each card's picture times its tone, by its area
func _gives_back(P: Dictionary, key: String, means: Array) -> float:
	var a := _arrays(P, key)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var T: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var C: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var sum := 0.0
	var area := 0.0
	for t in range(0, I.size(), 3):
		var w := (V[I[t + 1]] - V[I[t]]).cross(V[I[t + 2]] - V[I[t]]).length()
		var uv := (T[I[t]] + T[I[t + 1]] + T[I[t + 2]]) / 3.0
		for m: Array in means:
			if (m[0] as Rect2).has_point(uv):
				var c := (C[I[t]] + C[I[t + 1]] + C[I[t + 2]]) / (3.0 * U.Sheet.TONE)
				var p: Color = m[1]
				sum += w * (0.2126 * p.r * c.r + 0.7152 * p.g * c.g + 0.0722 * p.b * c.b)
				area += w
				break
	return sum / maxf(area, 1e-9)


## the farthest a foot is off the hill, up and down, and how far from upright the cluster's upright is
func _off(hill: Hill, buf: PackedFloat32Array, P: Dictionary, key: String) -> Vector3:
	var worst := Vector3.ZERO
	for f: Vector2i in _feet(P, key):
		var lx := f.x * 0.01
		var lz := f.y * 0.01
		var x := buf[0] * lx + buf[2] * lz + buf[3]
		var y := buf[4] * lx + buf[6] * lz + buf[7]
		var z := buf[8] * lx + buf[10] * lz + buf[11]
		var d := y - hill.height_at(x, z)
		worst.x = maxf(worst.x, d)
		worst.y = maxf(worst.y, -d)
	worst.z = Vector3(buf[1], buf[5], buf[9]).normalized().distance_to(Vector3.UP)
	return worst


func _initialize() -> void:
	var t0 := Time.get_ticks_msec()
	var g: Dictionary = U.grow()
	var ms := Time.get_ticks_msec() - t0
	var P: Dictionary = g["protos"]
	var B: Dictionary = g["by"]
	var rects: Array = []
	var img: Image = (load(U.LEAVES) as Image).duplicate()
	var size := Vector2(img.get_width(), img.get_height())
	img.clear_mipmaps()
	ok("the leaf picture opens", img.decompress() == OK, "%d x %d" % [size.x, size.y])
	var means: Array = []
	for n: String in U.places():
		var e: Array = U.places()[n]
		var r := Rect2(float(e[0]), float(e[1]), float(e[2]), float(e[3]))
		rects.append(r)
		var c := Color(0, 0, 0)
		var k := 0
		for j in 24:
			for i in 24:
				var px := img.get_pixelv(Vector2i((r.position + r.size * Vector2((i + 0.5) / 24.0, (j + 0.5) / 24.0)) * size))
				if px.a > 0.38:
					c += px.srgb_to_linear()
					k += 1
		means.append([r, c / maxf(1.0, k)])

	# every kind, in all its shapes
	var bad: PackedStringArray = []
	var out_of := 0
	var cards := 0
	for sp: String in U.KINDS:
		if not B.has(sp) or (B[sp] as Array).size() != int(U.KINDS[sp]):
			bad.append(sp)
			continue
		for key: String in B[sp]:
			for k: String in [key, key + "|far"]:
				if not P.has(k) or (P[k]["parts"] as Array).size() != 1:
					bad.append(k)
					continue
				for uv: Vector2 in _arrays(P, k)[Mesh.ARRAY_TEX_UV]:
					cards += 1
					out_of += 0 if _in_a_piece(uv, rects) else 1
	ok("every kind grows in all its shapes, near and coarse", bad.is_empty(), "%d kinds, %d prototypes, %d ms%s" % [U.KINDS.size(), P.size(), ms, "" if bad.is_empty() else ": " + ", ".join(bad)])
	ok("every card lies inside a piece of the leaf picture", out_of == 0, "%d corners" % cards)
	var beside := 0
	for uv: Vector2 in _arrays(P, "ug|xa_fern|n0")[Mesh.ARRAY_TEX_UV]:
		beside += 0 if _in_a_piece(uv + Vector2(0.03, 0.0), rects) else 1
	ok("  negative: cards a little to the side are caught", beside > 0, "%d" % beside)

	# the round ones
	var skins: Array = []
	for n: String in U.places():
		if n.begins_with("skin."):
			skins.append(rects[U.places().keys().find(n)])
	var bare := 0
	var dressed_card := 0
	var faces := 0
	var right := 0
	var round_kinds := {}
	for k: String in P:
		var o := _round(P, k, skins)
		bare += int(o[0])
		dressed_card += int(o[1])
		faces += int(o[2])
		right += int(o[3])
		if int(o[2]) > 0:
			round_kinds[k.get_slice("|", 1)] = true
	ok("a round body wears a skin and a card never does", bare == 0 and dressed_card == 0 and round_kinds.size() >= 6, "%d skins; round bodies in %s" % [skins.size(), ", ".join(round_kinds.keys())])
	ok("and its light normals look the way its faces do, every one", faces > 5000 and right == faces, "%d of %d faces" % [right, faces])
	var io := _round(P, "ug|xa_chalicebloom|n0", skins, true)
	ok("  negatives: a fern has no round body, and a chalice turned inside out is caught", int(_round(P, "ug|xa_fern|n0", skins)[2]) == 0 and int(io[3]) < int(io[2]) * 0.1, "%d of %d" % [io[3], io[2]])

	# neither near-black nor lit from within
	var least := INF
	var most := 0.0
	var who := ["", ""]
	for k: String in P:
		var v := _gives_back(P, k, means)
		if v < least:
			least = v
			who[0] = k
		if v > most:
			most = v
			who[1] = k
	ok("none is near-black and none is lit from within", least > DARK and most < PALE, "%.3f (%s) to %.3f (%s)" % [least, who[0], most, who[1]])
	ok("  negative: a fern a tenth as light is caught", _gives_back(P, "ug|xa_fern|n0", means) * 0.1 < DARK)

	# what a cluster costs
	var dear := 0
	var over := 0
	var a_coarse := 0.0
	var a_near := 0.0
	for sp: String in B:
		for key: String in B[sp]:
			var n := _corners(P, key)
			var f := _corners(P, key + "|far")
			dear = maxi(dear, n)
			over += 1 if _dear(n, f) else 0
			a_near += n
			a_coarse += f
	ok("a cluster costs what it may, and a large one's coarse build a third at most", over == 0, "the dearest %d corners; all of them %d near, %d coarse" % [dear, a_near, a_coarse])
	ok("  negative: the near build in the coarse one's place is caught", _dear(_corners(P, "ug|xa_fern|n0"), _corners(P, "ug|xa_fern|n0")))

	# the same plants in the same places
	var few := 1.0
	var few_of := ""
	for sp: String in B:
		for key: String in B[sp]:
			var s := _shared(_feet(P, key + "|far"), _feet(P, key))
			if s < few:
				few = s
				few_of = key
	ok("the coarse build is the same plants in the same places", few > 0.99, "at the least %.0f %% of its feet%s" % [few * 100.0, "" if few_of == "" else " (" + few_of + ")"])
	ok("  negative: another shape's plants stand elsewhere", _shared(_feet(P, "ug|xa_fern|n1|far"), _feet(P, "ug|xa_fern|n0")) < 0.3)

	# on a hillside
	var fl: Node3D = XaFlora.new()
	var hill := Hill.new()
	fl.set("ground", hill)
	var up := 0.0
	var down := 0.0
	var tilt := 0.0
	var level := 0.0
	var at := 0
	for sl: Vector2 in [Vector2(0.0, 0.0), Vector2(0.5, 0.0), Vector2(-0.3, 0.6), Vector2(0.0, -0.8)]:
		hill.gx = sl.x
		hill.gz = sl.y
		for yaw: float in [0.0, 0.9, 2.4, 4.4]:
			for key: String in ["ug|xa_fern|n1", "ug|xa_giantfern|n0", "ug|xa_garrigue|n0"]:
				var buf := PackedFloat32Array()
				fl.call("_xform", buf, 12.0, hill.height_at(12.0, -7.0) - 0.04, -7.0, yaw, 1.3)
				var before := _off(hill, buf, P, key)
				if sl.length() > 0.4:
					level = maxf(level, before.x)
				fl.call("_lay", buf, float(P[key]["crown_r"]) * 1.3)
				var o := _off(hill, buf, P, key)
				up = maxf(up, o.x)
				down = maxf(down, o.y)
				tilt = maxf(tilt, o.z)
				at += 1
	ok("on a hillside the feet lie on the ground", up <= 0.0 and down < 0.12, "%d stands on slopes to 39 degrees: at the most %.3f m over it, %.3f under" % [at, up, down])
	ok("and what stands upright stays upright", tilt < 1e-4, "%.5f" % tilt)
	ok("  negative: set level, half of a cluster hangs in the air", level > 1.0, "%.2f m" % level)
	fl.free()

	# in place of the library's
	var lib := {"ug|xa_fern|a|0": {"parts": []}, "ug|xa_lotus|a|0": {"parts": []}, "ug|opstalk|a": {"parts": []}}
	var by := {"xa_fern": {"ug": ["ug|xa_fern|a|0"]}, "xa_lotus": {"ug": ["ug|xa_lotus|a|0"]}, "opstalk": {"ug": ["ug|opstalk|a"], "ug_scale": 0.2}}
	var st: Dictionary = U.adopt(lib, by, g)
	var dressed := true
	for sp: String in ["xa_fern", "opstalk"]:
		for key: String in by[sp]["ug"]:
			dressed = dressed and lib.has(key) and lib.has(key + "|far") and lib[key]["parts"][0]["material"] is ShaderMaterial
	ok("set in place of the library's own", int(st["kinds"]) == 2 and dressed and not lib.has("ug|xa_fern|a|0") and not lib.has("ug|opstalk|a") and float(by["opstalk"]["ug_scale"]) == 1.0
		and by["xa_lotus"]["ug"] == ["ug|xa_lotus|a|0"] and lib.has("ug|xa_lotus|a|0"), str(st))
	ok("  negative: a kind the library has not is not added", not by.has("xa_moss") and not lib.has("ug|xa_moss|n0"))
	# (Oidong's and the High Rift's own join the library after it is adopted: xa_flora.gd _merge_oh)
	lib["0|oh:snow_lotus_rosette|s3|h"] = {"parts": []}
	by["snow_lotus_rosette"] = {"ug": ["0|oh:snow_lotus_rosette|s3|h"], "oh": true}
	var fern_was: Dictionary = lib["ug|xa_fern|n0"]
	st = U.adopt(lib, by, g)
	ok("a kind that joins the library late is set in place then, and the others are left", int(st["kinds"]) == 1 and by["snow_lotus_rosette"]["ug"] == g["by"]["snow_lotus_rosette"]
		and not lib.has("0|oh:snow_lotus_rosette|s3|h") and is_same(lib["ug|xa_fern|n0"], fern_was), str(st))
	print("xanadu_undergrowth_test: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
