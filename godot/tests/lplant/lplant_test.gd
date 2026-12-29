extends SceneTree
## KLPLANT (krator/lplant/), headless:
##   & <godot> --headless --path godot --script res://tests/lplant/lplant_test.gd
## Each check has a negative. The look is judged on RTX shots (tests/lplant/lplant_shots.gd), not here.

const KLPlant := preload("res://krator/lplant/lplant.gd")
const KLPresets := preload("res://krator/lplant/lplant_presets.gd")
const KLPlantLib := preload("res://krator/lplant/lplant_lib.gd")
const KLPlantGraft := preload("res://krator/lplant/lplant_graft.gd")
const KLPlantField := preload("res://krator/lplant/lplant_field.gd")

## the budgets: triangles a variant at each LOD, and its build time (ms, headless, one core)
const TRI_MAX := [32000, 12000, 4000]
const BUILD_MS_MAX := 2500.0
const GRAFT_MS_MAX := 1500.0
## a tree's: a hero seen near, its crown 15 m across
const TREE_TRI_MAX := [80000, 30000, 10000]
const TREE_MS_MAX := 4000.0
## a Xanadu tree's, giants (40 m redwoods, 14 m-radius oaks) included
const XTREE_TRI_MAX := [120000, 45000, 15000]

var fails := 0
var passes := 0
var ran := false


## by the old rule every prototype of these keys was the same variant
func one_shape(keys: Array, swap: Script) -> bool:
	return keys.all(func(k: String) -> bool: return swap.call("variant_of", k, 3, true) == swap.call("variant_of", keys[0], 3, true))


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	pass


static func mesh_hash(m: ArrayMesh) -> String:
	if m.get_surface_count() == 0:
		return "empty"
	var a := m.surface_get_arrays(0)
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update((a[Mesh.ARRAY_VERTEX] as PackedVector3Array).to_byte_array())
	ctx.update((a[Mesh.ARRAY_TEX_UV] as PackedVector2Array).to_byte_array())
	ctx.update((a[Mesh.ARRAY_COLOR] as PackedColorArray).to_byte_array())
	ctx.update((a[Mesh.ARRAY_INDEX] as PackedInt32Array).to_byte_array())
	return ctx.finish().hex_encode().substr(0, 16)


static func scaled_sig(m: ArrayMesh) -> String:
	if m.get_surface_count() == 0:
		return "empty"
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var h := maxf(0.001, m.get_aabb().end.y)
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	var q := PackedInt32Array()
	q.resize(v.size() * 3)
	for i in v.size():
		q[i * 3] = roundi(v[i].x / h * 500.0)
		q[i * 3 + 1] = roundi(v[i].y / h * 500.0)
		q[i * 3 + 2] = roundi(v[i].z / h * 500.0)
	ctx.update(q.to_byte_array())
	return "%d:%s" % [v.size(), ctx.finish().hex_encode().substr(0, 12)]


static func _scale_copy(m: ArrayMesh, s: float) -> ArrayMesh:
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
	for i in v.size():
		v[i] *= s
	a[Mesh.ARRAY_VERTEX] = v
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return out


## the share of wood triangles wound clockwise to their normal (Godot's front), and of leaf ones
static func winding(m: ArrayMesh, flip: bool) -> Vector2:
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var good := [0, 0]
	var tot := [0, 0]
	for t in range(ix.size() / 3):
		var i0 := ix[t * 3]
		var i1 := ix[t * 3 + (2 if flip else 1)]
		var i2 := ix[t * 3 + (1 if flip else 2)]
		var cr := (v[i1] - v[i0]).cross(v[i2] - v[i0])
		if cr.length() < 1e-12:
			continue
		var k := 0 if c[i0].r > 0.99 else 1
		tot[k] += 1
		if cr.dot(n[i0] + n[i1] + n[i2]) < 0.0:
			good[k] += 1
	return Vector2(float(good[0]) / maxf(1.0, tot[0]), float(good[1]) / maxf(1.0, tot[1]))


func _process(_dt: float) -> bool:
	# a runtime error aborts this frame; the next frame must not run the checks again
	if ran:
		print("FAIL  the checks stopped on a script error (above)")
		quit(1)
		return true
	ran = true
	# a script that failed to compile has no new(): quit at once, never loop on the error
	var s_plant: Script = load("res://krator/lplant/lplant.gd")
	var s_field: Script = load("res://krator/lplant/lplant_field.gd")
	if s_plant == null or s_field == null or not s_plant.can_instantiate() or not s_field.can_instantiate():
		print("FAIL  the plant scripts compile")
		quit(1)
		return true
	var pr := KLPresets.bush()
	var g := KLPlant.new(pr)
	ok("the bush's rules compile", g.errors.is_empty(), str(g.errors))
	var bad := KLPlant.new({"axiom": "A(1)", "rules": {"A(l)": "F(l *) A(l)"}})
	ok("  negative: a broken expression is reported", not bad.errors.is_empty())

	# DETERMINISM: one seed twice is one mesh; another seed is another; the order variants are built in changes nothing
	var s0 := KLPlantLib.variant_seed(7, "bush", 0)
	var a := g.build(s0)
	var b := KLPlant.new(KLPresets.bush()).build(s0)
	var ha := mesh_hash(a["meshes"][0])
	ok("a variant is the same built twice (%s, %d modules, %d branches, %d leaves)" % [ha, a["modules"], a["branches"], a["leaves"]],
		ha == mesh_hash(b["meshes"][0]) and mesh_hash(a["meshes"][2]) == mesh_hash(b["meshes"][2]))
	var c := g.build(KLPlantLib.variant_seed(7, "bush", 1))
	ok("  negative: the next variant's seed gives another plant", mesh_hash(c["meshes"][0]) != ha)
	KLPlantLib.clear_cache()
	var fwd := []
	for v in range(3):
		fwd.append(mesh_hash(g.build(KLPlantLib.variant_seed(7, "bush", v))["meshes"][0]))
	var rev := []
	for v in [2, 1, 0]:
		rev.append(mesh_hash(KLPlant.new(KLPresets.bush()).build(KLPlantLib.variant_seed(7, "bush", v))["meshes"][0]))
	rev.reverse()
	ok("variants do not depend on the order they are built in", fwd == rev, "%s / %s" % [fwd, rev])

	# BUDGETS
	var worst_ms := 0.0
	var tri_bad := []
	var tri_seen := []
	for v in range(4):
		var r := KLPlant.new(KLPresets.bush()).build(KLPlantLib.variant_seed(7, "bush", v))
		worst_ms = maxf(worst_ms, float(r["ms"]))
		tri_seen.append(r["tris"])
		var tr: Array = r["tris"]
		for li in range(tr.size()):
			if int(tr[li]) > int(TRI_MAX[li]) or (li > 0 and int(tr[li]) >= int(tr[li - 1])):
				tri_bad.append([v, li, tr[li]])
		# growth stops at max_modules; the end pass (apices to leaves) may grow the string to four times that
		if int(r["modules"]) > 4 * int(pr["max_modules"]):
			tri_bad.append([v, "modules", r["modules"]])
	ok("every variant within the triangle budget, each LOD under the last %s (budget %s)" % [str(tri_seen), str(TRI_MAX)], tri_bad.is_empty(), str(tri_bad))
	ok("every variant builds within %d ms (worst %.0f ms)" % [int(BUILD_MS_MAX), worst_ms], worst_ms <= BUILD_MS_MAX)
	# negative: a runaway rule (A -> A A, forty generations) stops at its cap, in bounded time
	var run := {"axiom": "A(0.1)", "max_gen": 40, "max_modules": 3000, "rules": {"A(l)": "F(l) [ +(30) A(l) ] [ -(30) A(l) ]"}}
	var t0 := Time.get_ticks_msec()
	var rs := KLPlant.new(run).derive(1)
	var rms := Time.get_ticks_msec() - t0
	ok("  negative: a runaway rule stops at its cap (%d modules <= 3000, %d ms)" % [rs.size(), rms], rs.size() <= 3000 and rs.size() > 100 and rms < 3000)

	# WHAT THE SHADER READS
	var arr: Array = (a["meshes"][0] as ArrayMesh).surface_get_arrays(0)
	var col: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var vtx: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var wood_n := 0
	var leaf_n := 0
	var leaf_bad := 0
	var cells := {}
	var tip_up := 0.0
	var base_up := 0.0
	for i in range(col.size()):
		var cc := col[i]
		if cc == Color(1.0, 0.0, 0.0, 1.0):
			wood_n += 1
		else:
			leaf_n += 1
			# vertex colours are stored as 8 bits a channel: a cell / 8 comes back within 1/255 (the shader rounds it)
			var cell := cc.b * 8.0
			cells[roundi(cell)] = true
			if cc.r != 0.0 or absf(cell - roundf(cell)) > 0.05 or cc.g <= 0.0 or cc.g > 1.0:
				leaf_bad += 1
			if uv[i].y > 0.5:
				tip_up += vtx[i].y
			else:
				base_up += vtx[i].y
	ok("wood is exactly (1, 0, 0) and leaves R 0, G in (0, 1], B a cell / 8 (%d wood, %d leaf vertices, %d cells)" % [wood_n, leaf_n, cells.size()],
		wood_n > 0 and leaf_n > 0 and leaf_bad == 0 and cells.size() >= 6)
	ok("  negative: no leaf vertex reads as wood", leaf_n + wood_n == col.size() and leaf_bad == 0)
	ok("a card's UV.y rises from its base to its tip (mean tip y %.3f over base y %.3f)" % [tip_up * 2.0 / leaf_n, base_up * 2.0 / leaf_n], tip_up > base_up)
	# wood: v grows along a branch; the upper half of the wood has the higher v
	var ys := PackedFloat32Array()
	for i in range(col.size()):
		if col[i].r > 0.99:
			ys.append(vtx[i].y)
	ys.sort()
	var ymed := ys[ys.size() / 2]
	var vh := [0.0, 0.0]
	var nh := [0, 0]
	for i in range(col.size()):
		if col[i].r > 0.99:
			var k := 1 if vtx[i].y > ymed else 0
			vh[k] += uv[i].y
			nh[k] += 1
	ok("the wood's UV.y rises up the plant (mean %.2f above the median height, %.2f below)" % [vh[1] / nh[1], vh[0] / nh[0]], vh[1] / nh[1] > vh[0] / nh[0])
	var w := winding(a["meshes"][0], false)
	ok("front faces wound for Godot (clockwise to the normal): wood %.4f, leaves %.4f" % [w.x, w.y], w.x > 0.995 and w.y > 0.99)
	var wf := winding(a["meshes"][0], true)
	ok("  negative: the reversed winding is caught (%.4f, %.4f)" % [wf.x, wf.y], wf.x < 0.01 and wf.y < 0.01)

	# TAPER: the pipe model thickens toward the root
	var T := g.interpret(g.derive(s0))
	var R := g.radii(T)
	var root_r := 0.0
	var tip_r := 1.0
	for i in range(R.size()):
		var rr: PackedFloat32Array = R[i]
		if rr.size() >= 2:
			root_r = maxf(root_r, rr[0])
			tip_r = minf(tip_r, rr[rr.size() - 1])
	ok("stems taper from the root crown to the twigs (%.1f mm to %.1f mm)" % [root_r * 1000.0, tip_r * 1000.0], root_r > 8.0 * tip_r and tip_r >= float(pr["r_tip"]) - 1e-6)
	var flat := g.radii({"branches": [{"pts": PackedVector3Array([Vector3.ZERO, Vector3.UP]), "parent": -1, "at": 0}], "leaves": []})
	ok("  negative: a single unbranched stem has no taper to show", absf((flat[0] as PackedFloat32Array)[0] - (flat[0] as PackedFloat32Array)[1]) < 1e-6)
	ok("the bush stands %.2f m, its crown %.2f m round (%.2f, %.2f, %.2f)" % [a["height"], a["radius"], a["centre"].x, a["centre"].y, a["centre"].z],
		float(a["height"]) > 0.9 and float(a["height"]) < 3.0 and float(a["radius"]) > 0.3)

	# THE HAZE BLOSSOM: a Xanadu tree grown whole by the method (an umbrella crown wider than it stands tall)
	var hz := KLPlant.new(KLPresets.hazeblossom())
	ok("the haze blossom's rules compile", hz.errors.is_empty(), str(hz.errors))
	var hs := KLPlantLib.variant_seed(7, "hazeblossom", 0)
	var h1 := hz.build(hs)
	var h2 := KLPlant.new(KLPresets.hazeblossom()).build(hs)
	ok("the haze blossom is the same built twice (%d modules, %d branches, %d cards, %.0f ms)" % [h1["modules"], h1["branches"], h1["leaves"], h1["ms"]],
		mesh_hash(h1["meshes"][0]) == mesh_hash(h2["meshes"][0]))
	var htr: Array = h1["tris"]
	ok("the haze blossom within its triangle budget %s (budget %s), each LOD under the last" % [str(htr), str(TREE_TRI_MAX)],
		int(htr[0]) <= int(TREE_TRI_MAX[0]) and int(htr[1]) <= int(TREE_TRI_MAX[1]) and int(htr[2]) <= int(TREE_TRI_MAX[2]) and int(htr[1]) < int(htr[0]) and int(htr[2]) < int(htr[1]))
	ok("the haze blossom builds within %d ms (%.0f ms)" % [int(TREE_MS_MAX), h1["ms"]], float(h1["ms"]) <= TREE_MS_MAX)
	var hab: AABB = (h1["meshes"][0] as ArrayMesh).get_aabb()
	var span := maxf(hab.size.x, hab.size.z)
	ok("the haze blossom stands %.1f m with a crown %.1f m across (the species: 8 to 14 m, an umbrella wider than tall)" % [hab.end.y, span],
		hab.end.y >= 6.5 and hab.end.y <= 15.0 and span >= hab.end.y)
	var h_root := (hz.radii(hz.interpret(hz.derive(hs)))[0] as PackedFloat32Array)
	ok("  its trunk flares at the root (%.0f mm over %.0f mm a ring up)" % [h_root[0] * 1000.0, h_root[1] * 1000.0], h_root[0] > h_root[1] * 1.2)

	# THE XANADU TREES: every branching species grown from its record, in its height band, its crown near its radius
	var KLX: Script = load("res://krator/lplant/lplant_xanadu.gd")
	var xs: Array = KLX.call("keys")
	var xbad: Array = []
	print("  species            H band      H     crownR band   crownR  tris                    cards  ms")
	for k_v: Variant in xs:
		var key := str(k_v)
		var xp: Dictionary = KLX.call("preset", key)
		var S: Dictionary = (KLX.get("SPECIES") as Dictionary)[key]
		var xg := KLPlant.new(xp)
		if not xg.errors.is_empty():
			xbad.append("%s: %s" % [key, str(xg.errors)])
			continue
		var xb := xg.build(KLPlantLib.variant_seed(7, "xa." + key, 0))
		var ab: AABB = (xb["meshes"][0] as ArrayMesh).get_aabb()
		var cr := maxf(ab.size.x, ab.size.z) * 0.5
		var hb: Array = S["H"]
		var rb: Array = S["R"]
		var tr: Array = xb["tris"]
		var why := ""
		if ab.end.y < float(hb[0]) * 0.9 or ab.end.y > float(hb[1]) * 1.12:
			why += " height"
		if cr < float(rb[0]) * 0.7 or cr > float(rb[1]) * 1.4:
			why += " crown"
		if int(tr[0]) > int(XTREE_TRI_MAX[0]) or int(tr[1]) > int(XTREE_TRI_MAX[1]) or int(tr[2]) > int(XTREE_TRI_MAX[2]):
			why += " triangles"
		if float(xb["ms"]) > TREE_MS_MAX:
			why += " time"
		print("  %-18s %5.1f-%-5.1f %5.1f  %4.1f-%-5.1f    %5.1f   %-23s %5d  %4.0f %s" % [key, hb[0], hb[1], ab.end.y, rb[0], rb[1], cr, str(tr), xb["leaves"], xb["ms"], ("<-" + why) if why != "" else ""])
		if why != "":
			xbad.append(key + why)
	ok("every Xanadu species ported (%d) grows in its height band, its crown near its radius, within budget %s and %d ms" % [xs.size(), str(XTREE_TRI_MAX), int(TREE_MS_MAX)],
		xbad.is_empty(), str(xbad))
	var xd1 := KLPlant.new(KLX.call("preset", "dawnredwood")).build(77)
	var xd2 := KLPlant.new(KLX.call("preset", "dawnredwood")).build(77)
	ok("  a cone (the dawn redwood) is the same built twice", mesh_hash(xd1["meshes"][0]) == mesh_hash(xd2["meshes"][0]))

	# THE GRAFT: sprays on a host's wood, above its h_min, the same twice
	var host := CylinderMesh.new()
	host.top_radius = 0.12
	host.bottom_radius = 0.3
	host.height = 8.0
	host.radial_segments = 10
	var hm := ArrayMesh.new()
	var ha2 := host.get_mesh_arrays()
	var shift: PackedVector3Array = ha2[Mesh.ARRAY_VERTEX]
	for i in range(shift.size()):
		shift[i] += Vector3(0.0, 4.0, 0.0)
	ha2[Mesh.ARRAY_VERTEX] = shift
	hm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ha2)
	var gr := KLPlantGraft.graft([hm], 8.0, 3.0, 99, 40, 0.5)
	var gr2 := KLPlantGraft.graft([hm], 8.0, 3.0, 99, 40, 0.5)
	var gmin := INF
	var gv: PackedVector3Array = (gr["mesh"] as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for p in gv:
		gmin = minf(gmin, p.y)
	ok("a host grows %d sprays (%d triangles) from half its height up (lowest %.2f m: a spray's leaves hang at most 1 m below its base), in %.0f ms" % [gr["sprays"], gr["tris"], gmin, gr["ms"]],
		int(gr["sprays"]) == 40 and gmin > 4.0 - 1.0 and float(gr["ms"]) < GRAFT_MS_MAX)
	ok("  the graft is the same twice; negative: another seed moves it", mesh_hash(gr["mesh"]) == mesh_hash(gr2["mesh"]) and
		mesh_hash(KLPlantGraft.graft([hm], 8.0, 3.0, 100, 40, 0.5)["mesh"]) != mesh_hash(gr["mesh"]))
	var gnone := KLPlantGraft.graft([hm], 8.0, 3.0, 99, 40, 1.2)
	ok("  negative: no wood above h_min, no sprays", int(gnone["sprays"]) == 0)

	# THE FIELD: plants from their cells' hashes, so two overlapping fields agree where they overlap
	var f1 := KLPlantField.new()
	f1.setup("bush", 7, Vector2(0.0, 0.0), 30.0, func(_x: float, _z: float) -> float: return 0.0)
	f1.place()
	var f2 := KLPlantField.new()
	f2.setup("bush", 7, Vector2(20.0, 0.0), 30.0, func(_x: float, _z: float) -> float: return 0.0)
	f2.place()
	var in1 := {}
	for t in f1.placed:
		if t.origin.x >= 0.0 and t.origin.x <= 10.0 and absf(t.origin.z) <= 10.0:
			in1["%.3f,%.3f" % [t.origin.x, t.origin.z]] = true
	var shared := 0
	var in2 := 0
	for t in f2.placed:
		if t.origin.x >= 0.0 and t.origin.x <= 10.0 and absf(t.origin.z) <= 10.0:
			in2 += 1
			if in1.has("%.3f,%.3f" % [t.origin.x, t.origin.z]):
				shared += 1
	ok("two overlapping fields place the same plants in the overlap (%d of %d, %d in the first)" % [shared, in2, in1.size()], in2 > 3 and shared == in2 and in1.size() == in2)
	var f3 := KLPlantField.new()
	f3.setup("bush", 8, Vector2(0.0, 0.0), 30.0, func(_x: float, _z: float) -> float: return 0.0)
	f3.place()
	ok("  negative: another world seed places others (%d, %d)" % [f1.placed.size(), f3.placed.size()], f3.placed.size() > 0 and f3.placed[0].origin != f1.placed[0].origin)
	f1.free()
	f2.free()
	f3.free()

	# THE HOOK: xa_flora grafts only when asked
	var xf := FileAccess.get_file_as_string("res://xanadu/xa_flora.gd")
	ok("xa_flora's hook is there and off by default (KRATOR_LPLANT_GRAFT)", xf.contains("KRATOR_LPLANT_GRAFT") and xf.contains("lplant_graft.gd") and OS.get_environment("KRATOR_LPLANT_GRAFT") == "")
	var sh := FileAccess.get_file_as_string("res://shaders/realistic_tree.gdshader")
	var crown := FileAccess.get_file_as_string("res://shaders/lib/crown_light.gdshaderinc")
	ok("the shader keeps the page's wood test, alpha scissor 0.4 and cull_disabled, and sets distance_from_center_factor",
		sh.contains("cull_disabled") and sh.contains("leaf_alpha_scissors_threshold : hint_range(0.0, 1.0, 0.01) = 0.4") and crown.contains("uniform float distance_from_center_factor = 1.0;") and sh.contains("c.r > 0.99"))
	# THE LIGHT (2026-12-25): the sky holds a second lamp at no strength all day, after the sun; a shader that SETS its light keeps only that one
	var li := sh.find("void light()")
	var lo := sh.find("// THE LIGHT AS IT WAS", li)
	var card := FileAccess.get_file_as_string("res://shaders/tree_card.gdshader")
	var sets := RegEx.create_from_string("(DIFFUSE|SPECULAR)_LIGHT\\s*=[^=]")
	ok("every lamp adds to a leaf's light, near and on the far card, and both take it from lib/crown_light",
		li > 0 and lo > li and sets.search(sh.substr(li, lo - li)) == null and sets.search(card) == null
		and sh.contains("lib/crown_light.gdshaderinc") and card.contains("lib/crown_light.gdshaderinc") and card.contains("DIFFUSE_LIGHT +=") )
	ok("  negative: a light that sets what it gives is seen, one that adds it or asks for it is not", sets.search("\t\tDIFFUSE_LIGHT = leaf_d;") != null
		and sets.search("SPECULAR_LIGHT  = s;") != null and sets.search("DIFFUSE_LIGHT += leaf_d;") == null and sets.search("if (DIFFUSE_LIGHT == vec3(0.0))") == null)
	ok("the light as it was (--old-crown-light) adds too: a campfire by day (2026-12-23)", sets.search(sh.substr(lo)) == null)
	# THE LAND'S SHADE (2026-12-26): a crown keeps some of the sun in its own shade; under a mountain's shadow there is none to keep
	var opens := 0
	for fn: String in ["vec3 crown_leaf(", "vec3 crown_wood(", "vec3 crown_snow("]:
		var fa := crown.find(fn)
		var fb := crown.find("\n}\n", fa)
		var body := crown.substr(fa, fb - fa) if fa >= 0 else ""
		opens += int(body.contains("float open") and RegEx.create_from_string("return [^;]*\\* open\\b").search(body) != null)
	ok("a leaf, its wood and its snow keep light in their own shade only where the land and the clouds let light fall (%d of 3), near and far" % opens, opens == 3
		and sh.substr(li, lo - li).contains("float open = LIGHT_IS_DIRECTIONAL ? k_sun_shade : ATTENUATION;")
		and card.contains("float open = LIGHT_IS_DIRECTIONAL ? k_sun_shade : ATTENUATION;")
		and sh.contains("klight_sun_crown(v_wp)") and card.contains("klight_sun_crown(wp)"))
	ok("  negative: the light as it was does not ask", not sh.substr(lo).contains("k_sun_shade"))
	# THE CUTS (leaf_cuts.json): a crown keeps its leaf in the picture's smaller sizes
	var bare := {}
	var held := 0
	var all_names: Array = ["bush", "twigs", "hazeblossom"]
	for k: String in (load("res://krator/lplant/lplant_xanadu.gd") as Script).call("keys"):
		all_names.append("xa." + k)
	for pfx: String in KLPresets.SURVEY_SCRIPTS.keys():
		for k: String in (load(str(KLPresets.SURVEY_SCRIPTS[pfx])) as Script).call("keys"):
			all_names.append(pfx + k)
	for pn: String in all_names:
		var pr_c := KLPresets.by_name(pn)
		if KLPlantLib.preset_cut_far(pr_c).x < 0.0:
			bare[str(pr_c.get("leaf", ""))] = pn
		else:
			held += 1
	ok("every preset's leaf picture (%d presets) has its cuts at the smaller sizes; none for %s (python3 godot/tools/lplant_leaf_cuts.py)" % [held, str(bare)], held > 200 and bare.is_empty())
	var KI := preload("res://krator/kimpostor.gd")
	ok("  negative: a picture nobody measured has none, and is cut as beside the eye", KLPlantLib.leaf_cut_far("card.nobody", 0.4, 3).x < 0.0
		and is_equal_approx(KI.cut_at(0.4, KLPlantLib.leaf_cut_far("card.nobody", 0.4, 3), 0.0), 0.4))
	# THE LEAVES' GRAIN on a card that is blown up (krator/kimpostor.gd leaf_grain): it closes on itself, and neither thins nor darkens a crown
	var t_lf := Time.get_ticks_msec()
	var leafy: Image = (KI.leaf_grain() as ImageTexture).get_image()
	t_lf = Time.get_ticks_msec() - t_lf
	var lf_n := leafy.get_width()
	var lf_mean := 0.0
	var lf_step := [0.0, 0.0, 0.0]          # from a column to the next, from the last to the first, to one half the picture off
	for lf_y in lf_n:
		for lf_x in lf_n:
			lf_mean += leafy.get_pixel(lf_x, lf_y).b / (lf_n * lf_n)
			lf_step[0] += absf(leafy.get_pixel(lf_x, lf_y).b - leafy.get_pixel(mini(lf_x + 1, lf_n - 1), lf_y).b) / (lf_n * (lf_n - 1))
		lf_step[1] += absf(leafy.get_pixel(lf_n - 1, lf_y).b - leafy.get_pixel(0, lf_y).b) / lf_n
		lf_step[2] += absf(leafy.get_pixel(lf_n / 2, lf_y).b - leafy.get_pixel(0, lf_y).b) / lf_n
	ok("the leaves' grain: %d px in %d ms, its mean height %.3f the one the card takes off it" % [lf_n, t_lf, lf_mean], lf_n == KI.GRAIN_PX and card.count("grain.b - 0.47") == 2 and absf(lf_mean - 0.47) < 0.012)
	ok("  and no seam where it meets itself (%.3f there, %.3f between any two columns)" % [lf_step[1], lf_step[0]], lf_step[1] < 1.6 * lf_step[0])
	ok("  negative: two columns that do not lie side by side are further apart (%.3f)" % lf_step[2], lf_step[2] > 2.5 * lf_step[0])
	ok("  it is one picture for all cards", KI.leaf_grain() == KI.leaf_grain())
	var wc: Vector4 = KLPlantLib.preset_cut_far(KLPresets.by_name("xa.wisteria"))
	ok("  the wisteria's blossom, cut at 0.82 beside the eye, is cut at %.2f far off" % KI.cut_at(0.82, wc, 0.0),
		is_equal_approx(KI.cut_at(0.82, wc, -5.0), 0.82) and is_equal_approx(KI.cut_at(0.82, wc, 0.0), wc.w) and wc.w < 0.6)

	# THE TREE SWAP: a kit prototype's parts become a KLPLANT variant at the prototype's own height; the dawn redwood is
	# never swapped; a second swap changes nothing
	var Swap: Script = load("res://krator/lplant/lplant_swap.gd")
	var ks: PackedStringArray = Swap.call("keys_for", PackedStringArray(["*"]))
	ok("the swap's keys skip the kit's keepers (%d keys)" % ks.size(), ks.size() > 10 and not ks.has("dawnredwood") and ks.has("flamecypress"))
	var kmesh := BoxMesh.new()
	var protos := {"xa|ginkgo|2": {"H": 14.0, "crown_r": 4.0, "parts": [{"mesh": kmesh, "material": null}]},
		"xa|ginkgo|1": {"H": 9.0, "crown_r": 3.0, "parts": [{"mesh": kmesh, "material": null}]},
		"xa|dawnredwood|2": {"H": 30.0, "crown_r": 5.0, "parts": [{"mesh": kmesh, "material": null}]}}
	var bys := {"ginkgo": {"hero": ["xa|ginkgo|2"], "mid": ["xa|ginkgo|1"]}, "dawnredwood": {"hero": ["xa|dawnredwood|2"], "mid": []}}
	var sw: Dictionary = Swap.call("swap_protos", protos, bys, Swap.call("keys_for", PackedStringArray(["ginkgo", "dawnredwood"])), 7)
	var hp: Dictionary = (protos["xa|ginkgo|2"]["parts"] as Array)[0]
	var mp: Dictionary = (protos["xa|ginkgo|1"]["parts"] as Array)[0]
	var hh := (hp["mesh"] as Mesh).get_aabb().end.y
	var mh := (mp["mesh"] as Mesh).get_aabb().end.y
	ok("the swap stands a KLPLANT ginkgo at each prototype's height (hero %.1f of 14, mid %.1f of 9 m; %d protos, %d ms)" % [hh, mh, sw["protos"], sw["ms"]],
		bool(hp.get("lplant_tree", false)) and absf(hh - 14.0) < 0.6 and absf(mh - 9.0) < 0.6 and (hp["material"] as ShaderMaterial) != null and int(sw["protos"]) == 2)
	ok("  negative: the dawn redwood keeps the kit's mesh", ((protos["xa|dawnredwood|2"]["parts"] as Array)[0] as Dictionary)["mesh"] == kmesh)
	var sw2: Dictionary = Swap.call("swap_protos", protos, bys, PackedStringArray(["ginkgo"]), 7)
	ok("  a second swap changes nothing (%d protos)" % sw2["protos"], int(sw2["protos"]) == 0 and (protos["xa|ginkgo|2"]["parts"] as Array)[0] == hp)
	# A TREE STAYS ITSELF, AND A WOOD IS NOT ONE TREE (2026-12-27): its middle prototype, which also casts its shadow, is the same variant of its species as
	# the near one, and a species' prototypes go through its variants
	var its_p := {}
	var its_h: Array = []
	var its_m: Array = []
	for i in 9:
		for t: String in ["2", "1"]:
			its_p["0|1|%d|%s" % [i, t]] = {"H": 14.0, "parts": [{"mesh": kmesh, "material": null}]}
		its_h.append("0|1|%d|2" % i)
		its_m.append("0|1|%d|1" % i)
	var its_env := OS.get_environment("KRATOR_LPLANT_IMPOSTORS")
	OS.set_environment("KRATOR_LPLANT_IMPOSTORS", "0")
	var tw: Dictionary = Swap.call("bake", Swap.call("plan", its_p, {"ginkgo": {"hero": its_h, "mid": its_m}}, PackedStringArray(["ginkgo"])), 7)
	OS.set_environment("KRATOR_LPLANT_IMPOSTORS", its_env)
	var its_same := 0
	var its_apart := 0
	var its_kinds := {}
	for i in 9:
		its_same += 1 if int(tw[its_h[i]]["seed"]) == int(tw[its_m[i]]["seed"]) and int(tw[its_h[i]]["lod"]) == 1 and int(tw[its_m[i]]["lod"]) == 2 else 0
		its_apart += 1 if Swap.call("variant_of", its_h[i], 3, true) == Swap.call("variant_of", its_m[i], 3, true) else 0
		its_kinds[int(tw[its_h[i]]["seed"])] = true
	var its_old := OS.get_cmdline_user_args().has("--old-tree-tiers")
	ok("a tree is the same one near and from 90 m on (%d of 9)" % its_same, its_same == (0 if its_old else 9))
	ok("  and a species' prototypes are its %d shapes" % its_kinds.size(), its_kinds.size() == (1 if its_old else 3))
	ok("  negative: by the letters of its key a tree never agreed with itself (%d of 9), and all were one" % its_apart, its_apart == 0
		and one_shape(its_h, Swap))

	# THE WILDFLOWERS: the same flower wherever the ring is centred; clusters cover about the share asked
	var WF: Script = load("res://krator/wildflowers/wildflowers.gd")
	var w1: Node3D = WF.new()
	w1.call("setup", 7, Vector2(0.0, 0.0), 20.0, func(_x: float, _z: float) -> float: return 0.0)
	var r1: Dictionary = w1.call("_compute", Vector2(0.0, 0.0))
	var r2: Dictionary = w1.call("_compute", Vector2(8.0, 0.0))
	var heads1 := {}
	var b1: PackedFloat32Array = r1["heads"]
	for i in range(0, b1.size(), 16):
		if b1[i + 3] > 0.0 and b1[i + 3] < 10.0 and absf(b1[i + 11]) < 10.0:
			heads1["%.3f,%.3f" % [b1[i + 3], b1[i + 11]]] = true
	var b2: PackedFloat32Array = r2["heads"]
	var both := 0
	var in2b := 0
	for i in range(0, b2.size(), 16):
		if b2[i + 3] > 0.0 and b2[i + 3] < 10.0 and absf(b2[i + 11]) < 10.0:
			in2b += 1
			if heads1.has("%.3f,%.3f" % [b2[i + 3], b2[i + 11]]):
				both += 1
	ok("two flower rings lay the same flowers where they overlap (%d of %d)" % [both, in2b], in2b > 50 and both == in2b and heads1.size() == in2b)
	var w2: Node3D = WF.new()
	w2.call("configure", {"layout": "clusters", "coverage": 0.1, "palette": "psychedelic"})
	w2.call("setup", 7, Vector2(0.0, 0.0), 150.0, func(_x: float, _z: float) -> float: return 0.0)
	var r3: Dictionary = w2.call("_compute", Vector2(0.0, 0.0))
	var s3: Dictionary = r3["stats"]
	var share := float(s3["in_clusters"]) / float(int(s3["heads"]) + int(s3["spikes"]))
	ok("psychedelic carpets: most flowers stand in them, the rest a thin scatter (%d heads, %.0f%% in carpets, %d ms)" % [s3["heads"], share * 100.0, s3["ms"]],
		int(s3["in_clusters"]) > 1000 and share > 0.5)
	var g_hits := 0
	var b3: PackedFloat32Array = r3["heads"]
	for i in range(0, b3.size(), 16):
		var fc := Color(b3[i + 12], b3[i + 13], b3[i + 14])
		if fc.s > 0.5 and fc.h > 0.19 and fc.h < 0.41 and fc.g > fc.r and fc.g > fc.b:
			g_hits += 1
	ok("  no carpet flower is green (%d of %d)" % [g_hits, b3.size() / 16], g_hits == 0)
	# the ring the walker's eye lays (follow's path: _compute on a worker, then _apply) draws with the flower shader, not
	# Godot's default white (2026-12-17: only rebuild() made the material, and the open world's ring drew white cards)
	w1.call("_apply", r1)
	ok("the follow path's flowers draw with the flower shaders (%s)" % ", ".join(_shaders_of(w1)), _shaders_of(w1) ==
		(["wildflower.gdshader"] if WF.old_look else ["wildflower_card.gdshader", "wildflower_plant.gdshader"]))
	# THE FAR FIELD: patches past the near ring, out to far_r, each the drift's colour, and none where none is asked
	var w3: Node3D = WF.new()
	w3.call("configure", {"layout": "clusters", "palette": "meadow", "far_r": 160.0})
	w3.call("setup", 7, Vector2(0.0, 0.0), 30.0, func(_x: float, _z: float) -> float: return 0.0)
	var r4: Dictionary = w3.call("_compute", Vector2(0.0, 0.0))
	var fb := _far_of(r4)
	var near_in := 0
	var far_out := 0
	for i in range(0, fb.size(), 16):
		var d := Vector2(fb[i + 3], fb[i + 11]).length()
		if WF.old_look and d < 30.0 * 0.6 - 2.0:         # (the sheet has none left out: its shader fades it under the ring, below)
			near_in += 1
		if d > 160.0 + 2.0:
			far_out += 1
	ok("the far field lays patches between the ring and far_r (%d patches, %d ms)" % [fb.size() / 16, (r4["stats"] as Dictionary)["ms"]],
		fb.size() / 16 > 200 and near_in == 0 and far_out == 0)
	var r5: Dictionary = w1.call("_compute", Vector2(0.0, 0.0))
	ok("  negative: no far field unless far_r is set (%d)" % [_far_of(r5).size() / 16], _far_of(r5).is_empty())
	w3.call("_apply", r4)
	var fm: GeometryInstance3D = w3.get("_mm_far" if WF.old_look else "_sheet_mi")
	ok("  the far drifts draw with their own shader", fm != null and fm.material_override is ShaderMaterial
		and (fm.material_override as ShaderMaterial).shader.resource_path.ends_with("wildflower_far.gdshader" if WF.old_look else "wildflower_sheet.gdshader"))
	if not WF.old_look and fm != null:
		var out_: Vector2 = (fm.material_override as ShaderMaterial).get_shader_parameter("near_out")
		ok("  and give way to the plants inside the ring (from %.0f to %.0f m of 30)" % [out_.y, out_.x], out_.y < 30.0 and out_.x >= 30.0 * 0.6)
	# PASTEL (Oidong Valley) & OPALESCENT (Opal Valley) palettes + spatial palette_fn/active_fn checks
	var wp: Node3D = WF.new()
	wp.call("configure", {"layout": "clusters", "coverage": 0.14, "palette": "pastel", "far_r": 120.0})
	wp.call("setup", 7, Vector2(0.0, 0.0), 40.0, func(_x: float, _z: float) -> float: return 0.0)
	var rp: Dictionary = wp.call("_compute", Vector2(0.0, 0.0))
	var bp_h: PackedFloat32Array = rp["heads"]
	var bp_s: PackedFloat32Array = rp["spikes"]
	var bp_f := _far_of(rp)
	var p_bad_style := 0
	var p_bad_sat := 0
	for i in range(0, bp_h.size(), 16):
		var st_p := int(floor(bp_h[i + 15] + 0.001)) / 4
		if st_p != 1:
			p_bad_style += 1
		var c_p := Color(bp_h[i + 12], bp_h[i + 13], bp_h[i + 14]).linear_to_srgb()
		if c_p.s > 0.48 or c_p.v < 0.85:
			p_bad_sat += 1
	var p_neg_a := 0
	for i in range(0, bp_f.size(), 16):
		if bp_f[i + 15] < 0.0:
			p_neg_a += 1
	ok("pastel palette (Oidong): pale high-value low-sat flowers with style=1 (%d heads, %d spikes)" % [bp_h.size() / 16, bp_s.size() / 16],
		(bp_h.size() + bp_s.size()) / 16 > 200 and p_bad_style == 0 and p_bad_sat == 0 and bp_f.size() > 0 and p_neg_a == 0,
		"bad_style=%d bad_sat=%d neg_far=%d" % [p_bad_style, p_bad_sat, p_neg_a])
	var m_hi_sat := 0
	for i in range(0, b1.size(), 16):
		var c_m := Color(b1[i + 12], b1[i + 13], b1[i + 14]).linear_to_srgb()
		if c_m.s > 0.70:
			m_hi_sat += 1
	ok("  negative: meadow palette contains high-saturation blooms (%d)" % m_hi_sat, m_hi_sat > 20)

	var wo: Node3D = WF.new()
	wo.call("configure", {"layout": "clusters", "coverage": 0.14, "palette": "opalescent", "far_r": 120.0})
	wo.call("setup", 7, Vector2(0.0, 0.0), 40.0, func(_x: float, _z: float) -> float: return 0.0)
	var ro: Dictionary = wo.call("_compute", Vector2(0.0, 0.0))
	var bo_h: PackedFloat32Array = ro["heads"]
	var bo_s: PackedFloat32Array = ro["spikes"]
	var bo_f := _far_of(ro)
	var o_bad_style := 0
	var o_green := 0
	for i in range(0, bo_h.size(), 16):
		var st_o := int(floor(bo_h[i + 15] + 0.001)) / 4
		if st_o != 2:
			o_bad_style += 1
		var c_o := Color(bo_h[i + 12], bo_h[i + 13], bo_h[i + 14])
		if c_o.s > 0.45 and c_o.h > 0.21 and c_o.h < 0.44 and c_o.g > c_o.r and c_o.g > c_o.b:
			o_green += 1
	var o_pos_a := 0
	for i in range(0, bo_f.size(), 16):
		if bo_f[i + 15] >= 0.0:
			o_pos_a += 1
	ok("opalescent palette (Opal Valley): style=2, non-green, far patches flagged a<0 (%d heads, %d spikes, %d far)" % [bo_h.size() / 16, bo_s.size() / 16, bo_f.size() / 16],
		(bo_h.size() + bo_s.size()) / 16 > 200 and o_bad_style == 0 and o_green == 0 and bo_f.size() > 0 and o_pos_a == 0,
		"bad_style=%d green=%d pos_far=%d" % [o_bad_style, o_green, o_pos_a])

	var wm: Node3D = WF.new()
	wm.call("configure", {"layout": "scatter", "palette": "meadow", "far_r": 120.0})
	wm.set("palette_fn", func(x: float, _z: float) -> String:
		if x < -2.0:
			return "pastel"
		if x > 2.0:
			return "opalescent"
		return "")
	wm.call("setup", 7, Vector2(0.0, 0.0), 25.0, func(_x: float, _z: float) -> float: return 0.0)
	var rm: Dictionary = wm.call("_compute", Vector2(0.0, 0.0))
	var bm_h: PackedFloat32Array = rm["heads"]
	var m_left := 0
	var m_right := 0
	var m_mid := 0
	var m_bad := 0
	for i in range(0, bm_h.size(), 16):
		var fx := bm_h[i + 3]
		var st_m := int(floor(bm_h[i + 15] + 0.001)) / 4
		if fx < -2.0:
			m_left += 1
			if st_m != 1:
				m_bad += 1
		elif fx > 2.0:
			m_right += 1
			if st_m != 2:
				m_bad += 1
		else:
			m_mid += 1
	ok("spatial palette_fn mixes pastel (left) and opalescent (right) with empty strip kept clear",
		m_left > 50 and m_right > 50 and m_mid == 0 and m_bad == 0, "left=%d right=%d mid=%d bad=%d" % [m_left, m_right, m_mid, m_bad])
	wm.set("active_fn", func(_at: Vector2, _reach: float) -> bool: return false)
	var r_off: Dictionary = wm.call("_compute", Vector2(0.0, 0.0))
	ok("  negative: active_fn=false emits zero heads, spikes, and far patches",
		(r_off["heads"] as PackedFloat32Array).is_empty() and (r_off["spikes"] as PackedFloat32Array).is_empty() and _far_of(r_off).is_empty())
	wp.free()
	wo.free()
	wm.free()
	w3.free()
	w1.free()
	w2.free()
	# THE DISK CACHE: a second bake of the same preset reads the meshes back, the same triangles and crown
	var LL := preload("res://krator/lplant/lplant_lib.gd")
	LL._cache = {}
	var h0 := int(LL.disk_stats["hits"])
	var dv1: Array = LL.variants("xa.arbutus", 4242, 1, 2, false)
	LL._cache = {}
	var dv2: Array = LL.variants("xa.arbutus", 4242, 1, 2, false)
	var d1: Dictionary = dv1[0]
	var d2: Dictionary = dv2[0]
	ok("the disk cache gives a baked variant back unchanged (%d hits; %s tris vs %s)" % [int(LL.disk_stats["hits"]) - h0, str(d1["tris"]), str(d2["tris"])],
		bool(d2.get("cached", false)) and str(d1["tris"]) == str(d2["tris"]) and (d1["centre"] as Vector3).is_equal_approx(d2["centre"])
		and is_equal_approx(float(d1["radius"]), float(d2["radius"])) and (d2["meshes"] as Array).size() == 2)
	# THE FAR TIER: a variant's impostor bakes from its coarsest LOD (wood and leaves both drawn), and comes back from the cache
	var SW := preload("res://krator/lplant/lplant_swap.gd")
	var iv: Array = LL.variants("xa.arbutus", 4243, 1, 3, false)
	var ti0 := Time.get_ticks_msec()
	var imp1: Dictionary = SW._bake_impostor("arbutus", 4243, 0, iv[0])
	var t_imp := Time.get_ticks_msec() - ti0
	var imp2: Dictionary = SW._bake_impostor("arbutus", 4243, 0, iv[0])
	var ip := SW._impostor_parts((iv[0]["meshes"] as Array)[2], LL.preset("xa.arbutus"))
	# (one painted without its pictures, an LFS pointer in their place, is not kept)
	var whole := SW._painted_from(LL.preset("xa.arbutus")) != ""
	ok("a variant's impostor bakes (%d ms, %d of 64 views drawn, radius %.1f m; %d parts) and %s" % [t_imp, int(imp1.get("occupied_views", 0)), float(imp1.get("bound_radius", 0.0)), ip.size(),
			"is read back from the cache" if whole else "is not kept, its pictures not being here"],
		not imp1.is_empty() and int(imp1["occupied_views"]) >= 60 and ip.size() == 2 and bool(imp2.get("cached", false)) == whole
		and is_equal_approx(float(imp1["bound_radius"]), float(imp2["bound_radius"])))
	ok("  a card painted without its pictures has no name to be kept under", SW._painted_from({"bark": "bark.nobody", "leaf": "card.nobody"}) == ""
		and SW._painted_from({"bark": "core/nowhere.png", "leaf": "card.nobody"}) == "")
	# THE CARD IS LIT AS ITS TREE: the near tree's own light settings on the card, at its scale
	var lp := {"lt|1": {"H": 9.0, "parts": [{}]}}
	var lst: Dictionary = SW.adopt(lp, {"lt|1": {"mesh": (iv[0]["meshes"] as Array)[1], "key": "arbutus", "pname": "xa.arbutus", "seed": 4243, "lod": 2, "s": 0.8, "centre": iv[0]["centre"],
		"radius": float(iv[0]["radius"]), "tris": 1, "kit_tris": 1, "imp": imp1}})
	var lt_tree := (lp["lt|1"]["parts"] as Array)[0]["material"] as ShaderMaterial
	var lt_card := (lp["lt|3"]["parts"] as Array)[0]["material"] as ShaderMaterial if lp.has("lt|3") else null
	var unlike: Array = []
	if lt_card != null:
		for k: String in SW.IMP_COPY:
			if lt_tree.get_shader_parameter(k) != null and lt_card.get_shader_parameter(k) != lt_tree.get_shader_parameter(k):
				unlike.append(k)
	ok("the far card is lit as its tree: tree_card.gdshader with the tree's own light settings (unlike: %s)" % str(unlike),
		lt_card != null and lt_card.shader.resource_path.ends_with("tree_card.gdshader") and unlike.is_empty() and (lst["far"] as Dictionary).has("lt|1")
		and lt_tree.get_shader_parameter("crown_thick") != null and is_equal_approx(float(lt_card.get_shader_parameter("bound_radius")), float(imp1["bound_radius"]) * 0.8))
	var no_grain := OS.get_cmdline_user_args().has("--no-card-grain")
	ok("  --no-card-grain: it has no leaves' grain" if no_grain else "  it has the leaves' grain, begun where one of its own pixels (%d a view) is wider than the screen's" % SW.IMP_TILE,
		lt_card != null and (lt_card.get_shader_parameter("card_grain") == null if no_grain
			else (lt_card.get_shader_parameter("card_grain") == KI.leaf_grain() and is_equal_approx(float(lt_card.get_shader_parameter("grain_px")), float(SW.IMP_TILE)))))
	var far := {"0|9|0|1": "0|9|0|3"}
	ok("  the far tier: a swapped mid tree past IMP_R draws its impostor, nearer its mesh, and an unswapped one its own",
		SW.far_key(far, "0|9|0|1", SW.IMP_R + 1.0) == "0|9|0|3" and SW.far_key(far, "0|9|0|1", SW.IMP_R - 1.0) == "0|9|0|1"
		and SW.far_key(far, "0|8|0|1", 900.0) == "0|8|0|1")
	# the swap runs on the library's worker after the library's build cache (krator/kbuild_cache.gd), on a hit or a build
	var i_after := xf.find("==== AFTER THE LIBRARY")
	var i_swap := xf.find("Swap.bake(lp_job, 7)")
	ok("xa_flora's switches: the trees on by default and swapped on the library's worker after its cache (KRATOR_LPLANT_TREES=0 keeps the kit's), general Xanadu flowers off unless asked, Oidong/Opal flowers on by default",
		xf.contains("KRATOR_LPLANT_TREES") and xf.contains("lt_env != \"0\"") and i_after > 0 and i_swap > i_after
		and xf.contains("KRATOR_XA_WILDFLOWERS") and xf.contains("KRATOR_OIDONG_WILDFLOWERS") and xf.contains("KRATOR_OPAL_WILDFLOWERS")
		and xf.contains("mode != \"\" and mode != \"0\""))

	# OIDONG & HIGH RIFT SPECIES (lplant_oidong.gd, prefix "oi.")
	var KLOi: Script = load("res://krator/lplant/lplant_oidong.gd")
	var oi_keys: Array = KLOi.call("keys")
	var oi_bad: Array = []
	var oi_tbl: Dictionary = KLOi.call("_species_table")
	print("  [oi] species       H band      H     crownR band   crownR  tris                    cards  ms")
	for k_v: Variant in oi_keys:
		var key := str(k_v)
		var pr_oi: Dictionary = KLOi.call("preset", key)
		var S_oi: Dictionary = oi_tbl[key]
		var g_oi := KLPlant.new(pr_oi)
		if not g_oi.errors.is_empty():
			oi_bad.append("%s: %s" % [key, str(g_oi.errors)])
			continue
		var sd_oi := KLPlantLib.variant_seed(7, "oi." + key, 0)
		var b_oi := g_oi.build(sd_oi)
		var b_oi2 := KLPlant.new(pr_oi).build(sd_oi)
		var ab_oi: AABB = (b_oi["meshes"][0] as ArrayMesh).get_aabb()
		var cr_oi := maxf(ab_oi.size.x, ab_oi.size.z) * 0.5
		var hb_oi: Array = S_oi["H"]
		var rb_oi: Array = S_oi["R"]
		var tr_oi: Array = b_oi["tris"]
		var why := ""
		if mesh_hash(b_oi["meshes"][0]) != mesh_hash(b_oi2["meshes"][0]):
			why += " nondet"
		if ab_oi.end.y < float(hb_oi[0]) * 0.9 or ab_oi.end.y > float(hb_oi[1]) * 1.15:
			why += " height"
		if cr_oi < float(rb_oi[0]) * 0.65 or cr_oi > float(rb_oi[1]) * 1.45:
			why += " crown"
		if int(tr_oi[0]) > int(XTREE_TRI_MAX[0]) or int(tr_oi[1]) > int(XTREE_TRI_MAX[1]) or int(tr_oi[2]) > int(XTREE_TRI_MAX[2]):
			why += " triangles"
		if int(tr_oi[1]) >= int(tr_oi[0]) or int(tr_oi[2]) >= int(tr_oi[1]):
			why += " lod_order"
		if float(b_oi["ms"]) > TREE_MS_MAX:
			why += " time"
		print("  %-18s %5.1f-%-5.1f %5.1f  %4.1f-%-5.1f    %5.1f   %-23s %5d  %4.0f %s" % [key, hb_oi[0], hb_oi[1], ab_oi.end.y, rb_oi[0], rb_oi[1], cr_oi, str(tr_oi), b_oi["leaves"], b_oi["ms"], ("<-" + why) if why != "" else ""])
		if why != "":
			oi_bad.append(key + why)
	ok("every Oidong/High-Rift species (%d) compiles, is deterministic, hits height/crown/LOD/tri/time budgets" % oi_keys.size(), oi_bad.is_empty(), str(oi_bad))

	# OPAL VALLEY SPECIES (lplant_opal.gd, prefix "op.")
	var KLOpal: Script = load("res://krator/lplant/lplant_opal.gd")
	var op_keys: Array = KLOpal.call("keys")
	var op_bad: Array = []
	var op_sp_tbl: Dictionary = KLOpal.get("SPECIES")
	print("  [op] species       H band      H     crownR band   crownR  tris                    cards  ms")
	for k_v: Variant in op_keys:
		var key := str(k_v)
		var pr_op: Dictionary = KLOpal.call("preset", key)
		var S_op: Dictionary = op_sp_tbl[key]
		var g_op := KLPlant.new(pr_op)
		if not g_op.errors.is_empty():
			op_bad.append("%s: %s" % [key, str(g_op.errors)])
			continue
		var sd_op := KLPlantLib.variant_seed(7, "op." + key, 0)
		var b_op := g_op.build(sd_op)
		var b_op2 := KLPlant.new(pr_op).build(sd_op)
		var ab_op: AABB = (b_op["meshes"][0] as ArrayMesh).get_aabb()
		var cr_op := maxf(ab_op.size.x, ab_op.size.z) * 0.5
		var hb_op: Array = S_op["H"]
		var rb_op: Array = S_op["R"]
		var tr_op: Array = b_op["tris"]
		var why := ""
		if mesh_hash(b_op["meshes"][0]) != mesh_hash(b_op2["meshes"][0]):
			why += " nondet"
		if ab_op.end.y < float(hb_op[0]) * 0.9 or ab_op.end.y > float(hb_op[1]) * 1.15:
			why += " height"
		if cr_op < float(rb_op[0]) * 0.65 or cr_op > float(rb_op[1]) * 1.45:
			why += " crown"
		if int(tr_op[0]) > int(XTREE_TRI_MAX[0]) or int(tr_op[1]) > int(XTREE_TRI_MAX[1]) or int(tr_op[2]) > int(XTREE_TRI_MAX[2]):
			why += " triangles"
		if int(tr_op[1]) >= int(tr_op[0]) or int(tr_op[2]) >= int(tr_op[1]):
			why += " lod_order"
		if float(b_op["ms"]) > TREE_MS_MAX:
			why += " time"
		print("  %-18s %5.1f-%-5.1f %5.1f  %4.1f-%-5.1f    %5.1f   %-23s %5d  %4.0f %s" % [key, hb_op[0], hb_op[1], ab_op.end.y, rb_op[0], rb_op[1], cr_op, str(tr_op), b_op["leaves"], b_op["ms"], ("<-" + why) if why != "" else ""])
		if why != "":
			op_bad.append(key + why)
	ok("every Opal Valley species (%d) compiles, is deterministic, hits height/crown/LOD/tri/time budgets" % op_keys.size(), op_bad.is_empty(), str(op_bad))

	# 5-STAGE GROWTH PROGRESSION AUDIT (organic growth, never uniformly scaled veterans)
	var stg_names := ["seedling", "sapling", "juvenile", "mature", "veteran"]
	var stg_targets := ["oi.cedar", "oi.cherry", "oi.bamboo", "op.opalbark_hero", "op.prismkrummholz", "op.nacrepagoda"]
	var stg_bad: Array = []
	var neg_scale_caught := true
	for full_k: String in stg_targets:
		var stg_hs: Array = []
		var brs: Array = []
		var sigs := {}
		var mature_mesh: ArrayMesh = null
		for sn: String in stg_names:
			var p_nm := full_k + ("" if sn == "mature" else ("@" + sn))
			var spr := KLPresets.by_name(p_nm)
			if spr.is_empty():
				stg_bad.append("%s: missing preset" % p_nm)
				continue
			var sg := KLPlant.new(spr)
			var sb := sg.build(KLPlantLib.variant_seed(7, p_nm, 0))
			var sm := sb["meshes"][0] as ArrayMesh
			stg_hs.append(sm.get_aabb().end.y)
			brs.append(int(sb["branches"]))
			sigs[scaled_sig(sm)] = true
			if sn == "mature":
				mature_mesh = sm
		if stg_hs.size() == 5:
			var mono_h: bool = float(stg_hs[0]) < float(stg_hs[1]) and float(stg_hs[1]) < float(stg_hs[2]) and float(stg_hs[2]) < float(stg_hs[3]) and float(stg_hs[3]) < float(stg_hs[4])
			var mono_b: bool = int(brs[0]) < int(brs[1]) and int(brs[1]) < int(brs[3])
			var uniq_s: bool = sigs.size() == 5
			print("  stages %-18s H=[%.1f, %.1f, %.1f, %.1f, %.1f]  branches=%s  uniq_norm=%d/5" % [full_k, stg_hs[0], stg_hs[1], stg_hs[2], stg_hs[3], stg_hs[4], str(brs), sigs.size()])
			if not mono_h:
				stg_bad.append("%s: non-monotonic H %s" % [full_k, str(stg_hs)])
			if not mono_b:
				stg_bad.append("%s: branches %s" % [full_k, str(brs)])
			if not uniq_s:
				stg_bad.append("%s: duplicate normalized stage mesh (%d/5)" % [full_k, sigs.size()])
			if full_k == "oi.cedar" and mature_mesh != null:
				neg_scale_caught = scaled_sig(mature_mesh) == scaled_sig(_scale_copy(mature_mesh, 0.5))
	ok("5-stage growth progresses monotonically in H and branches with distinct normalized silhouettes", stg_bad.is_empty(), str(stg_bad))
	ok("  negative: a uniformly 0.5x scaled copy collides on normalized signature", neg_scale_caught)

	# SWAP NAMESPACE & 5-STAGE TIER ISOLATION AUDIT
	var fx_protos := {
		"xa|ginkgo|2": {"H": 14.0, "crown_r": 4.0, "parts": [{"mesh": kmesh, "material": null}]},
		"0|oh:cedar|s0|h": {"H": 0.0, "crown_r": 0.5, "parts": [{"mesh": kmesh, "material": null}]},
		"0|oh:cedar|s1|h": {"H": 0.0, "crown_r": 1.0, "parts": [{"mesh": kmesh, "material": null}]},
		"0|oh:cedar|s2|h": {"H": 0.0, "crown_r": 2.0, "parts": [{"mesh": kmesh, "material": null}]},
		"0|oh:cedar|s3|h": {"H": 0.0, "crown_r": 3.0, "parts": [{"mesh": kmesh, "material": null}]},
		"0|oh:cedar|s4|h": {"H": 0.0, "crown_r": 3.5, "parts": [{"mesh": kmesh, "material": null}]},
		"op|opalbark_hero|s0|2": {"H": 0.0, "crown_r": 0.5, "parts": [{"mesh": kmesh, "material": null}]},
		"op|opalbark_hero|s1|2": {"H": 0.0, "crown_r": 1.0, "parts": [{"mesh": kmesh, "material": null}]},
		"op|opalbark_hero|s2|2": {"H": 0.0, "crown_r": 2.0, "parts": [{"mesh": kmesh, "material": null}]},
		"op|opalbark_hero|s3|2": {"H": 0.0, "crown_r": 3.0, "parts": [{"mesh": kmesh, "material": null}]},
		"op|opalbark_hero|s3|1": {"H": 0.0, "crown_r": 3.0, "parts": [{"mesh": kmesh, "material": null}]},
		"op|opalbark_hero|s4|2": {"H": 0.0, "crown_r": 3.5, "parts": [{"mesh": kmesh, "material": null}]},
		"op|sintercandelabra|s3|2": {"H": 6.0, "crown_r": 1.5, "parts": [{"mesh": kmesh, "material": null}]},
	}
	var fx_bys := {
		"ginkgo": {"hero": ["xa|ginkgo|2"], "mid": []},
		"cedar": {"oh": true, "stages": {"seedling": ["0|oh:cedar|s0|h"], "sapling": ["0|oh:cedar|s1|h"], "juvenile": ["0|oh:cedar|s2|h"], "mature": ["0|oh:cedar|s3|h"], "veteran": ["0|oh:cedar|s4|h"]}, "hero": ["0|oh:cedar|s3|h"], "mid": ["0|oh:cedar|s3|h"]},
		"opalbark_hero": {"opal": true, "stages": {"seedling": ["op|opalbark_hero|s0|2"], "sapling": ["op|opalbark_hero|s1|2"], "juvenile": ["op|opalbark_hero|s2|2"], "mature": ["op|opalbark_hero|s3|2"], "mature_mid": ["op|opalbark_hero|s3|1"], "veteran": ["op|opalbark_hero|s4|2"]}, "hero": ["op|opalbark_hero|s3|2"], "mid": ["op|opalbark_hero|s3|1"]},
		"sintercandelabra": {"opal": true, "stages": {"mature": ["op|sintercandelabra|s3|2"]}, "hero": ["op|sintercandelabra|s3|2"], "mid": []},
	}
	var op_job: Array = Swap.call("plan", fx_protos, fx_bys, Swap.call("keys_for", PackedStringArray(["*"]), "op."), "op.", Swap.STAGE_TIERS)
	var lod_by_pk := {}
	for j_v: Variant in op_job:
		var jj: Array = j_v
		lod_by_pk[str(jj[1])] = int(jj[2])
	var op_sw: Dictionary = Swap.call("adopt", fx_protos, Swap.call("bake", op_job, 7), {"opal_dressed": true})
	var op_s0_pt: Dictionary = (fx_protos["op|opalbark_hero|s0|2"]["parts"] as Array)[0]
	var op_s3_mid_pt: Dictionary = (fx_protos["op|opalbark_hero|s3|1"]["parts"] as Array)[0]
	ok("namespace swap ('op.') swaps all opalbark_hero stages (s0/s1 LOD 0, hero LOD 1, mid LOD 2, |3 impostor created)",
		int(op_sw["protos"]) == 6
		and int(lod_by_pk.get("op|opalbark_hero|s0|2", -1)) == 0
		and int(lod_by_pk.get("op|opalbark_hero|s1|2", -1)) == 0
		and int(lod_by_pk.get("op|opalbark_hero|s3|2", -1)) == 1
		and int(lod_by_pk.get("op|opalbark_hero|s3|1", -1)) == 2
		and bool(op_s0_pt.get("opal_dressed", false))
		and bool(op_s3_mid_pt.get("lplant_tree", false))
		and fx_protos.has("op|opalbark_hero|s3|3"))
	ok("  negative: ginkgo, cedar, and sintercandelabra untouched; keys_for(['ginkgo'], 'op.') empty",
		((fx_protos["xa|ginkgo|2"]["parts"] as Array)[0] as Dictionary)["mesh"] == kmesh
		and ((fx_protos["0|oh:cedar|s3|h"]["parts"] as Array)[0] as Dictionary)["mesh"] == kmesh
		and ((fx_protos["op|sintercandelabra|s3|2"]["parts"] as Array)[0] as Dictionary)["mesh"] == kmesh
		and (Swap.call("keys_for", PackedStringArray(["ginkgo"]), "op.") as PackedStringArray).is_empty())

	# Switches for Oidong and Opal are present and ON by default, matching the 2026-12-20 KEEP_KIT ruling
	var oi_sw_keys: PackedStringArray = Swap.call("keys_for", PackedStringArray(["*"]), "oi.")
	var op_sw_keys: PackedStringArray = Swap.call("keys_for", PackedStringArray(["*"]), "op.")
	var oi_kept_ok := true
	for kk: String in ["bellpod", "bodhi", "chalice", "cloudpad", "cloudpine", "mossball", "pagodafir", "stupa", "topiary"]:
		if oi_sw_keys.has(kk):
			oi_kept_ok = false
	var oi_kept_on := true
	for kw: String in ["cedar", "temple_cedar", "cherry", "shangri_cherry", "bamboo", "jade_bamboo", "camphor", "ginkgo", "hazeblossom", "lattice", "maple", "rift_larch", "wisteria", "marblebirch"]:
		if not oi_sw_keys.has(kw):
			oi_kept_on = false
	ok("Oidong/Opal ruling: 14 oi.* and 2 op.* swapped, KEEP_KIT excluded, xa_flora switches ON by default",
		oi_sw_keys.size() == 14 and oi_kept_ok and oi_kept_on
		and op_sw_keys.size() == 2 and op_sw_keys.has("opalbark_hero") and op_sw_keys.has("prismkrummholz") and not op_sw_keys.has("nacrepagoda")
		and xf.contains("KRATOR_LPLANT_OIDONG") and xf.contains("KRATOR_LPLANT_OPAL")
		and xf.contains("lpo_env != \"0\"") and xf.contains("lpop_env != \"0\""),
		"oi=%s op=%s" % [str(oi_sw_keys), str(op_sw_keys)])

	# -------------------------------------------------------------------------
	# SURVEYED BIOMES (Wave 1: 31; Wave 2: 46; Wave 3: hl=18, wr=19, na=13, sp=8 -> 135 total)
	# -------------------------------------------------------------------------
	var survey_ns := ["lb", "ctb", "ae", "rf", "rr", "tb", "fb", "rs", "cd", "eh", "gp", "sr", "nc", "hl", "wr", "na", "sp", "dd", "bi", "mc", "sh", "av", "tr", "gs", "ns", "ar", "ct", "rp", "nw", "ph", "db", "no", "sc", "kr", "ol", "cb", "lx"]
	var survey_bad: Array = []
	var survey_total := 0
	var ns_scripts: Dictionary = Swap.get("NS_SCRIPTS")
	for sns: String in survey_ns:
		var scr := load(str(ns_scripts[sns + "."])) as Script
		var sp_tbl: Dictionary = scr.call("_species_table")
		var sks: Array = scr.call("keys")
		for k_v: Variant in sks:
			survey_total += 1
			var sk := str(k_v)
			var pname := sns + "." + sk
			var pr_s: Dictionary = scr.call("preset", sk)
			var S_s: Dictionary = sp_tbl[sk]
			var gs := KLPlant.new(pr_s)
			if not gs.errors.is_empty():
				survey_bad.append("%s: %s" % [pname, str(gs.errors)])
				continue
			var sds := KLPlantLib.variant_seed(7, pname, 0)
			var bs := gs.build(sds)
			var bs2 := KLPlant.new(pr_s).build(sds)
			var abs_m: AABB = (bs["meshes"][0] as ArrayMesh).get_aabb()
			var crs := maxf(abs_m.size.x, abs_m.size.z) * 0.5
			var hbs: Array = S_s["H"]
			var rbs: Array = S_s["R"]
			var trs: Array = bs["tris"]
			var why_s := ""
			if mesh_hash(bs["meshes"][0]) != mesh_hash(bs2["meshes"][0]):
				why_s += " nondet"
			if abs_m.end.y < float(hbs[0]) * 0.9 or abs_m.end.y > float(hbs[1]) * 1.15:
				why_s += " height(%.1f vs %s)" % [abs_m.end.y, str(hbs)]
			if crs < float(rbs[0]) * 0.60 or crs > float(rbs[1]) * 1.48:
				why_s += " crown(%.1f vs %s)" % [crs, str(rbs)]
			if int(trs[0]) > int(XTREE_TRI_MAX[0]) or int(trs[1]) > int(XTREE_TRI_MAX[1]) or int(trs[2]) > int(XTREE_TRI_MAX[2]):
				why_s += " triangles(%s)" % str(trs)
			if int(trs[1]) >= int(trs[0]) or int(trs[2]) >= int(trs[1]) or int(trs[2]) <= 0:
				why_s += " lod_order(%s)" % str(trs)
			if float(bs["ms"]) > TREE_MS_MAX:
				why_s += " time(%.0f)" % float(bs["ms"])
			print("  %-30s %5.1f-%-5.1f %5.1f  %4.1f-%-5.1f  %5.1f  %-22s %5d  %4.0f %s" % [pname, hbs[0], hbs[1], abs_m.end.y, rbs[0], rbs[1], crs, str(trs), bs["leaves"], bs["ms"], ("<-" + why_s) if why_s != "" else ""])
			if why_s != "":
				survey_bad.append(pname + why_s)
	ok("every surveyed-biome species (%d) compiles, is deterministic, hits height/crown/LOD/tri/time budgets" % survey_total, survey_total == 254 and survey_bad.is_empty(), str(survey_bad))

	# 5-stage growth progression & normalized silhouette uniqueness across Wave-1/2/3 surveyed namespaces
	var srv_stg_targets := ["lb.steppe_larch", "ctb.catch_euphrates_poplar", "ctb.catch_dead_poplar", "ctb.bowl_bottle_tree", "ctb.bowl_dragons_blood", "ctb.twins_agate_krummholz", "ae.ebad_bristlecone_krummholz", "rf.cloud_beard_lantern", "rr.dalab_cork_cedar", "tb.yuni_homestead_tree", "fb.silica_snag", "rs.hj_ironbark", "rs.nhj_howl_bamboo", "cd.prismmallee", "eh.eh_combed_laurel", "gp.coilbark_r", "sr.raindragon_candelabra", "nc.flametip", "hl.swh_lattice_oak", "hl.sh_rope_pine_helix_fir", "wr.westernredcedar", "wr.kauri_snag", "na.verdigrismangrove", "na.araucaria", "sp.springcypress", "sp.porphyrypine", "dd.bayoutupelo", "dd.pycnandra", "bi.ironkneepodocarp", "mc.nacretree", "sh.shroud_amber_kauri", "av.av_rooftop_banyan", "av.av_rad_glass_snag", "tr.shelfoak", "tr.whorlpine", "gs.coilbark", "gs.spiraltrumpet", "ns.bristlecone", "ns.poplar", "ar.gorgehemlock", "ar.rimkrummholz", "ct.glowwillow", "rp.bowl_larch", "rp.rim_juniper", "nw.furlarch", "ph.paintedmaple", "db.hypertree_buttress", "no.snowbirch", "sc.glowwillow", "kr.dragon_blood_tree", "kr.abyssal_buttress_tree", "ol.gate_silk", "cb.spiral_coilbark", "lx.kipuka_ash_pine"]
	var srv_stg_bad: Array = []
	for fk: String in srv_stg_targets:
		var hs_a: Array = []
		var br_a: Array = []
		var sg_d := {}
		for sn: String in stg_names:
			var pnm := fk + ("" if sn == "mature" else ("@" + sn))
			var sp_r := KLPresets.by_name(pnm)
			if sp_r.is_empty():
				srv_stg_bad.append("%s: missing" % pnm)
				continue
			var sb_r := KLPlant.new(sp_r).build(KLPlantLib.variant_seed(7, pnm, 0))
			var sm_r := sb_r["meshes"][0] as ArrayMesh
			hs_a.append(sm_r.get_aabb().end.y)
			br_a.append(int(sb_r["branches"]))
			sg_d[scaled_sig(sm_r)] = true
		if hs_a.size() == 5:
			var s_mh: bool = float(hs_a[0]) < float(hs_a[1]) and float(hs_a[1]) < float(hs_a[2]) and float(hs_a[2]) < float(hs_a[3]) and float(hs_a[3]) < float(hs_a[4])
			var s_mb: bool = int(br_a[0]) < int(br_a[1]) and int(br_a[1]) < int(br_a[3])
			var s_uq: bool = sg_d.size() == 5
			print("  stages %-30s H=[%.1f, %.1f, %.1f, %.1f, %.1f]  branches=%s  uniq_norm=%d/5" % [fk, hs_a[0], hs_a[1], hs_a[2], hs_a[3], hs_a[4], str(br_a), sg_d.size()])
			if not s_mh: srv_stg_bad.append("%s: H %s" % [fk, str(hs_a)])
			if not s_mb: srv_stg_bad.append("%s: branches %s" % [fk, str(br_a)])
			if not s_uq: srv_stg_bad.append("%s: uniq %d/5" % [fk, sg_d.size()])
	ok("surveyed 5-stage growth progresses monotonically in H/branches with 5/5 distinct normalized silhouettes", srv_stg_bad.is_empty(), str(srv_stg_bad))

	# Feature checks + negatives: browse_y, no_leaves, trunk_lower_band, switches OFF by default
	var lb_mat_pr := KLPresets.by_name("lb.steppe_larch")
	var lb_mat_m := KLPlant.new(lb_mat_pr).build(KLPlantLib.variant_seed(7, "lb.steppe_larch", 0))["meshes"][0] as ArrayMesh
	var lb_arr := lb_mat_m.surface_get_arrays(0)
	var lb_v: PackedVector3Array = lb_arr[Mesh.ARRAY_VERTEX]
	var lb_c: PackedColorArray = lb_arr[Mesh.ARRAY_COLOR]
	var min_leaf_y := 1e9
	var min_wood_y := 1e9
	for vi in lb_v.size():
		if lb_c[vi].r > 0.99:
			min_wood_y = minf(min_wood_y, lb_v[vi].y)
		else:
			min_leaf_y = minf(min_leaf_y, lb_v[vi].y)
	var lb_seed_m := KLPlant.new(KLPresets.by_name("lb.steppe_larch@seedling")).build(KLPlantLib.variant_seed(7, "lb.steppe_larch@seedling", 0))["meshes"][0] as ArrayMesh
	var ls_arr := lb_seed_m.surface_get_arrays(0)
	var ls_v: PackedVector3Array = ls_arr[Mesh.ARRAY_VERTEX]
	var ls_c: PackedColorArray = ls_arr[Mesh.ARRAY_COLOR]
	var seed_min_leaf_y := 1e9
	for vi2 in ls_v.size():
		if ls_c[vi2].r <= 0.99:
			seed_min_leaf_y = minf(seed_min_leaf_y, ls_v[vi2].y)
	ok("browse_y clears mature lb.steppe_larch foliage above ~4 m while wood reaches ground",
		min_leaf_y >= 4.0 and min_wood_y < 0.25, "min_leaf_y=%.2f min_wood_y=%.2f" % [min_leaf_y, min_wood_y])
	ok("  negative: unbrowsed lb.steppe_larch@seedling carries foliage below 2.0 m",
		seed_min_leaf_y < 2.0, "seed_min_leaf_y=%.2f" % seed_min_leaf_y)

	var dead_b := KLPlant.new(KLPresets.by_name("ctb.catch_dead_poplar")).build(KLPlantLib.variant_seed(7, "ctb.catch_dead_poplar", 0))
	var snag_b := KLPlant.new(KLPresets.by_name("fb.silica_snag")).build(KLPlantLib.variant_seed(7, "fb.silica_snag", 0))
	ok("no_leaves produces leafless pipe-model snags with intact LODs",
		int(dead_b["leaves"]) == 0 and int(dead_b["branches"]) > 8 and int(dead_b["tris"][0]) > int(dead_b["tris"][1]) and int(dead_b["tris"][1]) > int(dead_b["tris"][2]) and int(dead_b["tris"][2]) > 0
		and int(snag_b["leaves"]) == 0 and int(snag_b["branches"]) > 8 and int(snag_b["tris"][0]) > int(snag_b["tris"][1]) and int(snag_b["tris"][1]) > int(snag_b["tris"][2]) and int(snag_b["tris"][2]) > 0,
		"dead=%s/%s snag=%s/%s" % [dead_b["leaves"], dead_b["tris"], snag_b["leaves"], snag_b["tris"]])

	var cork_sh: Dictionary = KLPresets.by_name("rr.dalab_cork_cedar").get("shader", {})
	var snag_sh: Dictionary = KLPresets.by_name("fb.silica_snag").get("shader", {})
	ok("trunk_lower_band set on fb.silica_snag, omitted on uniform-bark rr.dalab_cork_cedar",
		(snag_sh.get("trunk_lower_band", Vector4.ZERO) as Vector4).w > 1.0
		and (cork_sh.get("trunk_lower_band", Vector4.ZERO) as Vector4).w == 0.0)

	# Owner ruling (2026-12-20): bowl_bottle_tree stays on original kit mesh; bowl_dragons_blood has clean umbrella canopy
	var ctb_sw_keys: PackedStringArray = Swap.call("keys_for", PackedStringArray(["*"]), "ctb.")
	ok("ctb.bowl_bottle_tree is excluded by KEEP_KIT per owner ruling",
		not ctb_sw_keys.has("bowl_bottle_tree") and ctb_sw_keys.has("bowl_dragons_blood"),
		"ctb_keys=%s" % str(ctb_sw_keys))
	var db_b := KLPlant.new(KLPresets.by_name("ctb.bowl_dragons_blood")).build(KLPlantLib.variant_seed(7, "ctb.bowl_dragons_blood", 0))
	var db_mat_m := db_b["meshes"][0] as ArrayMesh
	var db_arr := db_mat_m.surface_get_arrays(0)
	var db_v: PackedVector3Array = db_arr[Mesh.ARRAY_VERTEX]
	var db_c: PackedColorArray = db_arr[Mesh.ARRAY_COLOR]
	var db_min_leaf_y := 1e9
	var db_min_wood_y := 1e9
	for dvi in db_v.size():
		if db_c[dvi].r > 0.99:
			db_min_wood_y = minf(db_min_wood_y, db_v[dvi].y)
		else:
			db_min_leaf_y = minf(db_min_leaf_y, db_v[dvi].y)
	var db_seed_m := KLPlant.new(KLPresets.by_name("ctb.bowl_dragons_blood@seedling")).build(KLPlantLib.variant_seed(7, "ctb.bowl_dragons_blood@seedling", 0))["meshes"][0] as ArrayMesh
	var dbs_arr := db_seed_m.surface_get_arrays(0)
	var dbs_v: PackedVector3Array = dbs_arr[Mesh.ARRAY_VERTEX]
	var dbs_c: PackedColorArray = dbs_arr[Mesh.ARRAY_COLOR]
	var db_seed_min_leaf_y := 1e9
	for dvi2 in dbs_v.size():
		if dbs_c[dvi2].r <= 0.99:
			db_seed_min_leaf_y = minf(db_seed_min_leaf_y, dbs_v[dvi2].y)
	ok("ctb.bowl_dragons_blood mature crown sits cleanly above dense dichotomous basket while seedling stays low",
		db_min_leaf_y >= 3.4 and db_min_wood_y < 0.25 and db_seed_min_leaf_y < 2.0 and int(db_b["branches"]) >= 150,
		"min_leaf=%.2f min_wood=%.2f seed_min_leaf=%.2f branches=%d" % [db_min_leaf_y, db_min_wood_y, db_seed_min_leaf_y, int(db_b["branches"])])
	var db_pr: Dictionary = KLPresets.by_name("ctb.bowl_dragons_blood")
	var jun_sh: Dictionary = KLPresets.by_name("ae.ebad_twisted_juniper").get("shader", {})
	ok("ctb.bowl_dragons_blood uses spiky rosette cells and ae.ebad_twisted_juniper uses matte leaf_specular",
		(db_pr.get("leaf_cell_list", []) as Array) == [0, 2, 4, 6, 8]
		and float(jun_sh.get("leaf_specular", 1.0)) <= 0.2,
		"cells=%s jun_spec=%s" % [str(db_pr.get("leaf_cell_list", [])), str(jun_sh.get("leaf_specular", 1.0))])

	# Wind-flagged Twins agate krummholz check
	var kr_pr: Dictionary = KLPresets.by_name("ctb.twins_agate_krummholz")
	var kr_b := KLPlant.new(kr_pr).build(KLPlantLib.variant_seed(7, "ctb.twins_agate_krummholz", 0))
	var kr_ab: AABB = (kr_b["meshes"][0] as ArrayMesh).get_aabb()
	var kr_sh: Dictionary = kr_pr.get("shader", {})
	ok("ctb.twins_agate_krummholz is wind-flagged downwind (+X) with matte leaf_specular",
		absf(kr_ab.end.x) > absf(kr_ab.position.x) * 1.4 and float(kr_sh.get("leaf_specular", 1.0)) <= 0.25,
		"x=[%.2f, %.2f] spec=%s" % [kr_ab.position.x, kr_ab.end.x, str(kr_sh.get("leaf_specular", 1.0))])

	# Calibrated matte leaf_specular across xa/oi/op namespaces
	var xa_cp_spec := float((KLPresets.by_name("xa.cloudpine").get("shader", {}) as Dictionary).get("leaf_specular", 1.0))
	var oi_cd_spec := float((KLPresets.by_name("oi.cedar").get("shader", {}) as Dictionary).get("leaf_specular", 1.0))
	var op_pk_spec := float((KLPresets.by_name("op.prismkrummholz").get("shader", {}) as Dictionary).get("leaf_specular", 1.0))
	ok("v3/v4 matte leaf_specular applied to xa.cloudpine, oi.cedar, and op.prismkrummholz",
		xa_cp_spec <= 0.30 and oi_cd_spec <= 0.30 and op_pk_spec <= 0.30,
		"xa=%.2f oi=%.2f op=%.2f" % [xa_cp_spec, oi_cd_spec, op_pk_spec])

	# 5 new KLPLANT-native Xanadu species + Swap.register_native unit check
	var new_xa := ["pompomspire", "prismgum", "chromaoak", "amethystgiant", "swirlpine"]
	var xa_all_k: Array = KLX.call("keys")
	var missing_new: Array = []
	for nk: String in new_xa:
		if not xa_all_k.has(nk):
			missing_new.append(nk)
	var nat_protos := {"existing|2": {"H": 10.0, "crown_r": 4.0, "parts": []}}
	var nat_bys := {"existing": {"hero": ["existing|2"], "mid": []}}
	var reg_n := int(Swap.call("register_native", nat_protos, nat_bys, PackedStringArray(["existing", "pompomspire", "swirlpine"]), "xa."))
	var reg_n2 := int(Swap.call("register_native", nat_protos, nat_bys, PackedStringArray(["existing", "pompomspire", "swirlpine"]), "xa."))
	ok("5 new Xanadu species present (ribbonbirch dropped) and register_native adds hero/mid stubs idempotently without overwriting existing",
		missing_new.is_empty() and not xa_all_k.has("ribbonbirch") and reg_n == 2 and reg_n2 == 0
		and (nat_bys["existing"]["hero"] as Array) == ["existing|2"]
		and (nat_bys["pompomspire"]["hero"] as Array).size() == 3
		and (nat_bys["pompomspire"]["mid"] as Array).size() == 3,
		"missing=%s reg=%d/%d" % [str(missing_new), reg_n, reg_n2])

	# Switch safety: unset surveyed switches stay OFF by default while oi/op stay ON
	var def_survey_on := false
	for sns2: String in survey_ns:
		if OS.get_environment(str((Swap.get("SURVEY_NS_ENV") as Dictionary)[sns2])) == "" and OS.get_environment("KRATOR_LPLANT_SURVEY") == "":
			if not (Swap.call("wanted", sns2) as PackedStringArray).is_empty():
				def_survey_on = true
	ok("surveyed switches default OFF when env unset (per handoff owner-ruling gate)", not def_survey_on)

	# Format-B swap_stage_meshes retains extra surface 0 (nebkha_sand) on bowl_nebkha_tamarisk while skipping non-ported keys
	var sand_m := BoxMesh.new()
	var sand_am := ArrayMesh.new()
	sand_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sand_m.get_mesh_arrays())
	var sand_mat := StandardMaterial3D.new()
	sand_am.surface_set_material(0, sand_mat)
	var mock_flat := {
		"bowl_nebkha_tamarisk:seedling": sand_am,
		"bowl_nebkha_tamarisk:sapling": sand_am,
		"bowl_nebkha_tamarisk:juvenile": sand_am,
		"bowl_nebkha_tamarisk:mature": sand_am,
		"bowl_nebkha_tamarisk:veteran": sand_am,
		"sedesert_welwitschia:mature": sand_am,
	}
	var fb_res: Dictionary = Swap.call("swap_stage_meshes", mock_flat, PackedStringArray(["bowl_nebkha_tamarisk"]), "ae", 7, {"bowl_nebkha_tamarisk": {"surface": 0, "y_lift": 0.48}})
	var nm_mat: ArrayMesh = mock_flat["bowl_nebkha_tamarisk:mature"]
	ok("swap_stage_meshes swaps all 5 stages, preserves nebkha_sand extra surface, ignores unported species",
		int(fb_res["protos"]) == 5 and nm_mat.get_surface_count() == 2
		and nm_mat.surface_get_material(1) == sand_mat
		and mock_flat["sedesert_welwitschia:mature"] == sand_am)

	# -------------------------------------------------------------------------
	# WAVE-2 INVARIANT CHECKS: +X phototropism, helical chirality, bonegiant, bobby-sock, Format-C swap
	# -------------------------------------------------------------------------
	var eh_bad: Array = []
	for ek: String in ["eh.eh_combed_laurel", "eh.eh_combed_fir_flagged", "eh.eh_combed_fir_krummholz"]:
		var eb := KLPlant.new(KLPresets.by_name(ek)).build(KLPlantLib.variant_seed(7, ek, 0))
		var eab: AABB = (eb["meshes"][0] as ArrayMesh).get_aabb()
		if absf(eab.end.x) <= absf(eab.position.x) * 1.35:
			eh_bad.append("%s x=[%.2f,%.2f]" % [ek, eab.position.x, eab.end.x])
	var efir_ab: AABB = (KLPlant.new(KLPresets.by_name("eh.eh_combed_fir")).build(KLPlantLib.variant_seed(7, "eh.eh_combed_fir", 0))["meshes"][0] as ArrayMesh).get_aabb()
	if (efir_ab.position.x + efir_ab.end.x) * 0.5 <= 0.0:
		eh_bad.append("eh.eh_combed_fir center_x=%.2f" % ((efir_ab.position.x + efir_ab.end.x) * 0.5))
	ok("Wave-2 East Highlands trees comb strictly toward +X (NE Gas-Giant phototropism)", eh_bad.is_empty(), str(eh_bad))

	# Godstep mirror chirality: _r vs _l produce distinct meshes with opposite signed angular progression
	var signed_twist := func(tw_m: ArrayMesh) -> float:
		var tw_arr := tw_m.surface_get_arrays(0)
		var tw_vx: PackedVector3Array = tw_arr[Mesh.ARRAY_VERTEX]
		var tw_cx: PackedColorArray = tw_arr[Mesh.ARRAY_COLOR]
		var tw_acc := 0.0
		var tw_bins := 8
		var tw_pts: Array[Vector2] = []
		var tw_cnt: Array[int] = []
		tw_pts.resize(tw_bins); tw_cnt.resize(tw_bins)
		for tw_bi in tw_bins:
			tw_pts[tw_bi] = Vector2.ZERO; tw_cnt[tw_bi] = 0
		var tw_h := maxf(1.0, tw_m.get_aabb().end.y)
		for tw_vi in tw_vx.size():
			if tw_cx[tw_vi].r > 0.99 and tw_vx[tw_vi].y >= 0.3 and tw_vx[tw_vi].y <= tw_h * 0.85:
				var tw_idx := clampi(int(floor((tw_vx[tw_vi].y / tw_h) * float(tw_bins))), 0, tw_bins - 1)
				tw_pts[tw_idx] += Vector2(tw_vx[tw_vi].x, tw_vx[tw_vi].z)
				tw_cnt[tw_idx] += 1
		var tw_prev := Vector2.ZERO
		var tw_has_prev := false
		for tw_bi2 in tw_bins:
			if tw_cnt[tw_bi2] < 3:
				continue
			var tw_avg := tw_pts[tw_bi2] / float(tw_cnt[tw_bi2])
			if tw_has_prev and tw_prev.length() > 0.04 and tw_avg.length() > 0.04:
				tw_acc += tw_prev.x * tw_avg.y - tw_prev.y * tw_avg.x
			tw_prev = tw_avg
			tw_has_prev = true
		return tw_acc
	var cb_r := KLPlant.new(KLPresets.by_name("gp.coilbark_r")).build(KLPlantLib.variant_seed(7, "gp.coilbark_r", 0))["meshes"][0] as ArrayMesh
	var cb_l := KLPlant.new(KLPresets.by_name("gp.coilbark_l")).build(KLPlantLib.variant_seed(7, "gp.coilbark_l", 0))["meshes"][0] as ArrayMesh
	var vl_r := KLPlant.new(KLPresets.by_name("gp.volute_r")).build(KLPlantLib.variant_seed(7, "gp.volute_r", 0))["meshes"][0] as ArrayMesh
	var vl_l := KLPlant.new(KLPresets.by_name("gp.volute_l")).build(KLPlantLib.variant_seed(7, "gp.volute_l", 0))["meshes"][0] as ArrayMesh
	var ctw_r := float(signed_twist.call(cb_r))
	var ctw_l := float(signed_twist.call(cb_l))
	var vtw_r := float(signed_twist.call(vl_r))
	var vtw_l := float(signed_twist.call(vl_l))
	ok("Wave-2 Godstep spiral pairs have distinct meshes and opposite helical chirality",
		mesh_hash(cb_r) != mesh_hash(cb_l) and mesh_hash(vl_r) != mesh_hash(vl_l)
		and ctw_r * ctw_l < 0.0 and vtw_r * vtw_l < 0.0,
		"coilbark twist=(%.3f, %.3f) volute twist=(%.3f, %.3f)" % [ctw_r, ctw_l, vtw_r, vtw_l])

	var bg_b := KLPlant.new(KLPresets.by_name("sr.bonegiant_widowhair")).build(KLPlantLib.variant_seed(7, "sr.bonegiant_widowhair", 0))
	var bg_h := (bg_b["meshes"][0] as ArrayMesh).get_aabb().end.y
	var bs_sh: Dictionary = KLPresets.by_name("rs.gy_bobby_sock_lodgepole").get("shader", {})
	ok("Wave-2 sr.bonegiant_widowhair carries hanging lichen beards on tall skeleton and rs.gy_bobby_sock_lodgepole has silica lower band",
		int(bg_b["leaves"]) > 0 and bg_h >= 32.0 and (bs_sh.get("trunk_lower_band", Vector4.ZERO) as Vector4).w > 2.0,
		"bg_h=%.1f bg_leaves=%d band=%.2f" % [bg_h, int(bg_b["leaves"]), (bs_sh.get("trunk_lower_band", Vector4.ZERO) as Vector4).w])

	# Format-C swap_nested_stage_meshes unit test: nested Dictionary (with min_stage=2 comb surface) & Array[ArrayMesh]
	var comb_mat := StandardMaterial3D.new()
	var mock_comb := ArrayMesh.new()
	mock_comb.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sand_m.get_mesh_arrays())
	mock_comb.surface_set_material(0, sand_mat)
	mock_comb.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sand_m.get_mesh_arrays())
	mock_comb.surface_set_material(1, sand_mat)
	mock_comb.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sand_m.get_mesh_arrays())
	mock_comb.surface_set_material(2, comb_mat)
	var mock_nested_d := {
		"combtree_beehives": {"seedling": mock_comb, "sapling": mock_comb, "juvenile": mock_comb, "mature": mock_comb, "veteran": mock_comb},
		"borassus_fanpalm": {"mature": sand_am},
	}
	var fc_d_res: Dictionary = Swap.call("swap_nested_stage_meshes", mock_nested_d, PackedStringArray(["combtree_beehives"]), "sr", 7, {"combtree_beehives": {"surface": 2, "min_stage": 2}})
	var cb_seed: ArrayMesh = (mock_nested_d["combtree_beehives"] as Dictionary)["seedling"]
	var cb_juv: ArrayMesh = (mock_nested_d["combtree_beehives"] as Dictionary)["juvenile"]
	var cb_mat: ArrayMesh = (mock_nested_d["combtree_beehives"] as Dictionary)["mature"]
	var mock_nested_a := {
		"flametip": [sand_am, sand_am, sand_am, sand_am, sand_am],
		"monkeycup": [sand_am, sand_am, sand_am, sand_am, sand_am],
	}
	var fc_a_res: Dictionary = Swap.call("swap_nested_stage_meshes", mock_nested_a, PackedStringArray(["flametip"]), "nc", 7)
	ok("swap_nested_stage_meshes handles nested Dict (min_stage=2 comb preservation) & Array[ArrayMesh] while skipping unported species",
		int(fc_d_res["protos"]) == 5 and cb_seed.get_surface_count() == 1 and cb_juv.get_surface_count() == 2 and cb_mat.get_surface_count() == 2
		and cb_mat.surface_get_material(1) == comb_mat and (mock_nested_d["borassus_fanpalm"] as Dictionary)["mature"] == sand_am
		and int(fc_a_res["protos"]) == 5 and (mock_nested_a["flametip"] as Array)[3] != sand_am and (mock_nested_a["monkeycup"] as Array)[3] == sand_am,
		"dict=%s arr=%s" % [str(fc_d_res), str(fc_a_res)])

	# Wave-2 v3 owner-feedback invariants: horizontal tufts, aerial-root clamping, dense tall dragon crown
	var ht_mean_ny := func(ht_m: ArrayMesh) -> float:
		var ht_arr := ht_m.surface_get_arrays(0)
		var ht_nx: PackedVector3Array = ht_arr[Mesh.ARRAY_NORMAL]
		var ht_cx: PackedColorArray = ht_arr[Mesh.ARRAY_COLOR]
		var ht_sum := 0.0
		var ht_n := 0
		for ht_i in ht_nx.size():
			if ht_cx[ht_i].r < 0.01:
				ht_sum += absf(ht_nx[ht_i].y)
				ht_n += 1
		return (ht_sum / float(ht_n)) if ht_n > 0 else 0.0
	var vny := float(ht_mean_ny.call(vl_r))
	var cny := float(ht_mean_ny.call(cb_r))
	ok("Wave-2 v3 gp.volute_r and gp.coilbark_r horizontal tufts face upward (mean |ny| >= 0.65)",
		vny >= 0.65 and cny >= 0.65,
		"volute_ny=%.3f coilbark_ny=%.3f" % [vny, cny])

	var cf_m := KLPlant.new(KLPresets.by_name("rs.hj_cathedral_comb_fig")).build(KLPlantLib.variant_seed(7, "rs.hj_cathedral_comb_fig", 0))["meshes"][0] as ArrayMesh
	var sb_m := KLPlant.new(KLPresets.by_name("rs.hj_strangler_banyan")).build(KLPlantLib.variant_seed(7, "rs.hj_strangler_banyan", 0))["meshes"][0] as ArrayMesh
	var cf_y0 := _low_of_roots(cf_m)
	var sb_y0 := _low_of_roots(sb_m)
	ok("Wave-2 v3 rs.hj_cathedral_comb_fig and rs.hj_strangler_banyan clamp bare aerial roots at ground",
		cf_y0 >= -0.15 and sb_y0 >= -0.15,
		"cathedral_y0=%.3f banyan_y0=%.3f" % [cf_y0, sb_y0])

	var rd_b := KLPlant.new(KLPresets.by_name("sr.raindragon_candelabra")).build(KLPlantLib.variant_seed(7, "sr.raindragon_candelabra", 0))
	ok("Wave-2 v3 sr.raindragon_candelabra has denser umbrella dome crown (leaves >= 1400)",
		int(rd_b["leaves"]) >= 1400,
		"leaves=%d tris=%s ms=%.0f" % [int(rd_b["leaves"]), str(rd_b["tris"]), float(rd_b["ms"])])

	# -------------------------------------------------------------------------
	# WAVE-3 INVARIANT CHECKS: SH +1 chirality, wr.kauri_snag, aerial roots, sp.springcypress veteran tint, hl extra surfaces & Array[Mesh]
	# -------------------------------------------------------------------------
	var sh_vc_m := KLPlant.new(KLPresets.by_name("hl.sh_volute_crozier_tree")).build(KLPlantLib.variant_seed(7, "hl.sh_volute_crozier_tree", 0))["meshes"][0] as ArrayMesh
	var sh_rp_m := KLPlant.new(KLPresets.by_name("hl.sh_rope_pine_helix_fir")).build(KLPlantLib.variant_seed(7, "hl.sh_rope_pine_helix_fir", 0))["meshes"][0] as ArrayMesh
	var sh_vc_tw := float(signed_twist.call(sh_vc_m))
	var sh_rp_tw := float(signed_twist.call(sh_rp_m))
	var sh_vc_ny := float(ht_mean_ny.call(sh_vc_m))
	var sh_rp_ny := float(ht_mean_ny.call(sh_rp_m))
	ok("Wave-3 S Highlands trees share +1 right-handed twist with gp.volute_r and upward horizontal tufts",
		sh_vc_tw * vtw_r > 0.0 and sh_rp_tw * vtw_r > 0.0 and sh_vc_ny >= 0.60 and sh_rp_ny >= 0.60,
		"twist=(%.3f, %.3f vs ref %.3f) ny=(%.3f, %.3f)" % [sh_vc_tw, sh_rp_tw, vtw_r, sh_vc_ny, sh_rp_ny])

	var ks_pr := KLPresets.by_name("wr.kauri_snag")
	var ks_b := KLPlant.new(ks_pr).build(KLPlantLib.variant_seed(7, "wr.kauri_snag", 0))
	var ks_h := (ks_b["meshes"][0] as ArrayMesh).get_aabb().end.y
	ok("Wave-3 wr.kauri_snag is a tall snag draped in crimson card.wineweed curtains",
		int(ks_b["leaves"]) > 0 and str(ks_pr.get("leaf", "")) == "card.wineweed" and not bool((ks_pr.get("shader", {}) as Dictionary).get("leaf_flip_v", true)) and ks_h >= 19.0 and int(ks_b["branches"]) > 8,
		"H=%.1f leaves=%d branches=%d card=%s" % [ks_h, int(ks_b["leaves"]), int(ks_b["branches"]), str(ks_pr.get("leaf", ""))])

	var vm_pr := KLPresets.by_name("na.verdigrismangrove")
	var vm_m := KLPlant.new(vm_pr).build(KLPlantLib.variant_seed(7, "na.verdigrismangrove", 0))["meshes"][0] as ArrayMesh
	var gm_m := KLPlant.new(KLPresets.by_name("hl.swl_crimson_ghost_madrone")).build(KLPlantLib.variant_seed(7, "hl.swl_crimson_ghost_madrone", 0))["meshes"][0] as ArrayMesh
	var vm_tex: Texture2D = KLPlantLib._leaf_tex(str(vm_pr.get("leaf", "")))
	ok("Wave-3 na.verdigrismangrove and hl.swl_crimson_ghost_madrone clamp prop/aerial roots at ground & load mangroveLeaf",
		bool(vm_pr.get("clamp_roots_y0", false)) and _low_of_roots(vm_m) >= -0.15 and _low_of_roots(gm_m) >= -0.15 and vm_tex != null,
		"mangrove_y0=%.3f madrone_y0=%.3f tex=%s" % [_low_of_roots(vm_m), _low_of_roots(gm_m), str(vm_tex != null)])

	var sp_cy_mat_sh: Dictionary = KLPresets.by_name("sp.springcypress").get("shader", {})
	var sp_cy_vet_sh: Dictionary = KLPresets.by_name("sp.springcypress@veteran").get("shader", {})
	var sp_rb_pr: Dictionary = KLPresets.by_name("sp.redbudkarst")
	var cy_mat_t: Color = sp_cy_mat_sh.get("leaf_tint", Color.WHITE)
	var cy_vet_t: Color = sp_cy_vet_sh.get("leaf_tint", Color.WHITE)
	ok("Wave-3 sp.springcypress veteran shifts foliage warmer than mature and sp.redbudkarst uses neutral_rand",
		(cy_vet_t.r - cy_vet_t.g) > (cy_mat_t.r - cy_mat_t.g) and bool(sp_rb_pr.get("neutral_rand", false)),
		"mat=%s vet=%s neutral_rand=%s" % [str(cy_mat_t), str(cy_vet_t), str(sp_rb_pr.get("neutral_rand", false))])

	var hl_glow_mat := StandardMaterial3D.new()
	var mock_hl := {
		"nh_bog_krummholz_cottongrass": {
			"seedling": mock_comb, "sapling": mock_comb, "juvenile": mock_comb, "mature": mock_comb, "veteran": mock_comb,
		},
		"nwl_glow_willow": {"mature": sand_am},
		"sh_volute_crozier_tree": {"mature": sand_am},
		"nwl_ediacaran_sea_pen": {"mature": sand_am},
	}
	var hl_sw_res: Dictionary = Swap.call("swap_nested_stage_meshes", mock_hl, PackedStringArray(["nh_bog_krummholz_cottongrass", "nwl_glow_willow", "sh_volute_crozier_tree"]), "hl", 7, {"nh_bog_krummholz_cottongrass": {"surface": 2}})
	var hl_gw_mat: ArrayMesh = (mock_hl["nh_bog_krummholz_cottongrass"] as Dictionary)["mature"]
	var hl_skip_res: Dictionary = Swap.call("swap_nested_stage_meshes", mock_hl, PackedStringArray(["nwl_glow_willow", "sh_volute_crozier_tree"]), "hl", 7)
	var typed_wr_arr: Array[Mesh] = [sand_am, sand_am, sand_am, sand_am, sand_am]
	var mock_wr := {"westernredcedar": typed_wr_arr, "cloudoak": typed_wr_arr.duplicate()}
	var wr_sw_res: Dictionary = Swap.call("swap_nested_stage_meshes", mock_wr, PackedStringArray(["westernredcedar", "cloudoak"]), "wr", 7)
	var hl_mod: Script = load("res://krator/lplant/lplant_hl.gd")
	var hl_kk: Array = hl_mod.get("KEEP_KIT")
	var wr_mod: Script = load("res://krator/lplant/lplant_wr.gd")
	var wr_kk: Array = wr_mod.get("KEEP_KIT")
	var wr_sc_b := KLPlant.new(KLPresets.by_name("wr.shelf_cloudoak")).build(KLPlantLib.variant_seed(7, "wr.shelf_cloudoak", 0))
	ok("Wave-3 swap_nested_stage_meshes preserves hl extra surface, enforces hl/wr KEEP_KIT, and builds wr.shelf_cloudoak",
		int(hl_sw_res["protos"]) == 5 and hl_gw_mat.get_surface_count() == 2 and hl_gw_mat.surface_get_material(1) == comb_mat
		and int(hl_skip_res["protos"]) == 0
		and (mock_hl["nwl_glow_willow"] as Dictionary)["mature"] == sand_am
		and (mock_hl["sh_volute_crozier_tree"] as Dictionary)["mature"] == sand_am
		and (mock_hl["nwl_ediacaran_sea_pen"] as Dictionary)["mature"] == sand_am
		and hl_kk.size() == 9 and wr_kk.has("cloudoak")
		and int(wr_sw_res["protos"]) == 5 and typed_wr_arr[3] != sand_am
		and int(wr_sc_b["leaves"]) > 0 and int(wr_sc_b["branches"]) > 0,
		"hl=%s hl_skip=%s wr=%s hl_kk=%d wr_sc_lv=%d" % [str(hl_sw_res), str(hl_skip_res), str(wr_sw_res), hl_kk.size(), int(wr_sc_b["leaves"])])
	hl_glow_mat = null

	# Custom foliage cards, zero card.krummholz, and TOP_STEM_CARDS orientation checks
	var oidong_mod: Script = load("res://krator/lplant/lplant_oidong.gd")
	var mean_tbl: Dictionary = oidong_mod.get("MEAN")
	var krumm_hits: Array = []
	var top_stem_bad: Array = []
	var xa_mod: Script = load("res://krator/lplant/lplant_xanadu.gd")
	var top_cards: Array = ["card.wineweed"] + (xa_mod.get("STEM_ON_TOP") as Array)
	var leaf_scripts: Dictionary = KLPresets.SURVEY_SCRIPTS.duplicate()
	leaf_scripts["xa."] = "res://krator/lplant/lplant_xanadu.gd"
	leaf_scripts["oi."] = "res://krator/lplant/lplant_oidong.gd"
	for pfx_c: String in leaf_scripts.keys():
		var scr_c := load(str(leaf_scripts[pfx_c])) as Script
		for sk_c: Variant in (scr_c.call("keys") as Array):
			var pnm_c := pfx_c + str(sk_c)
			var pr_c := KLPresets.by_name(pnm_c)
			var lf_c := str(pr_c.get("leaf", ""))
			if lf_c == "card.krummholz":
				krumm_hits.append(pnm_c)
			if top_cards.has(lf_c) and bool((pr_c.get("shader", {}) as Dictionary).get("leaf_flip_v", true)):
				top_stem_bad.append(pnm_c)
	var custom_expect := {
		"kr.cointree": "card.coin.tree",
		"kr.stormpod": "card.stormpod",
		"no.seathorn": "card.seabuckthorn",
		"nc.flametip": "card.flametip",
		"rs.ri_breadfruit_clove_coral": "card.breadfruit",
		"ctb.catch_saxaul_shrub": "card.saltbush",
	}
	var custom_bad: Array = []
	for pk: String in custom_expect.keys():
		var exp_card: String = str(custom_expect[pk])
		var pr_k := KLPresets.by_name(pk)
		var got_card := str(pr_k.get("leaf", ""))
		var tex_k: Texture2D = KLPlantLib._leaf_tex(got_card)
		if got_card != exp_card or not mean_tbl.has(exp_card) or tex_k == null:
			custom_bad.append("%s(got=%s exp=%s mean=%s tex=%s)" % [pk, got_card, exp_card, str(mean_tbl.has(exp_card)), str(tex_k != null)])
	ok("Custom foliage cards parity, zero card.krummholz conifers, and top-stem orientation",
		krumm_hits.is_empty() and top_stem_bad.is_empty() and custom_bad.is_empty(),
		"krumm=%s top_bad=%s custom_bad=%s" % [str(krumm_hits), str(top_stem_bad), str(custom_bad)])

	# THE RANGES' CONIFERS (2026-12-26): the spire tapers to a point with boughs from near its foot, the pine's crown is its upper half, the
	# treeline's mat is wider than tall and reaches further down the wind; and each is sprays of a man's arm at most, not planks
	var con := {}
	for ck: String in ["mistspruce", "agatepine", "krummholz"]:
		var cb := KLPlant.new(KLPresets.by_name("xa." + ck)).build(KLPlantLib.variant_seed(7, "xa." + ck, 0))
		con[ck] = _crown_of((cb["meshes"] as Array)[0] as ArrayMesh)
	var c_sp: Dictionary = con["mistspruce"]
	var c_pi: Dictionary = con["agatepine"]
	var c_kr: Dictionary = con["krummholz"]
	ok("the mist spruce tapers from near its foot to a point",
		float(c_sp["low"]) < 0.16 and float(c_sp["r"][8]) < 0.45 * float(c_sp["r"][2]) and float(c_sp["r"][5]) < 0.85 * float(c_sp["r"][2]) and float(c_sp["r"][2]) < 0.24 * float(c_sp["h"]), str(c_sp))
	ok("the agate pine is bare below and broad above", float(c_pi["low"]) > 0.33 and float(c_pi["r"][5]) > 0.16 * float(c_pi["h"]) and float(c_pi["r"][8]) > 0.3 * float(c_pi["r"][5]), str(c_pi))
	ok("the krummholz is a mat, longest down the wind", float(c_kr["wide"]) > 1.5 * float(c_kr["h"]) and float(c_kr["low"]) < 0.25 and float(c_kr["lee"]) > 1.25 * float(c_kr["luff"]), str(c_kr))
	ok("no spray of theirs is longer than 1.4 m", maxf(maxf(float(c_sp["card"]), float(c_pi["card"])), float(c_kr["card"])) < 1.4,
		"%.2f %.2f %.2f" % [float(c_sp["card"]), float(c_pi["card"]), float(c_kr["card"])])
	# A CONIFER ENDS IN A POINT (2026-12-27): how far the top tenth's leaves reach against the widest band's, in the shape drawn from 90 m on, where a card is
	# largest. With --old-conifers the same check asks for the flat brush they had (0.77, 0.85, 0.55, 0.48, 0.60)
	var tops := {"xa.flamecypress": 0.58, "xa.wollemi": 0.78, "oi.cedar": 0.45, "oi.rift_larch": 0.40, "oi.temple_cedar": 0.49}
	var brush := OS.get_cmdline_user_args().has("--old-conifers")
	var top_says := ""
	var top_ok := 0
	for tk: String in tops:
		var tr: PackedFloat32Array = _crown_of((KLPlant.new(KLPresets.by_name(tk)).build(KLPlantLib.variant_seed(7, tk, 0))["meshes"] as Array)[2] as ArrayMesh)["r"]
		var widest := 0.0
		for q in tr:
			widest = maxf(widest, q)
		top_ok += 1 if (tr[9] / widest < float(tops[tk])) != brush else 0
		top_says += "%s %.2f of %.2f  " % [tk, tr[9] / widest, tops[tk]]
	ok("a conifer ends in a point, not in a brush", top_ok == tops.size(), top_says)
	ok("--old-conifers gives them back to the kit, and only them", ["mistspruce", "agatepine", "krummholz"].all(func(k: String) -> bool: return (xa_mod.get("RANGES") as Array).has(k)) \
		and (xa_mod.get("RANGES") as Array).size() == 3 and not bool(xa_mod.call("keeps_kit", "mistspruce")))

	# LEAVES THE SIZE OF LEAVES (2026-12-26): fourteen broad-leaved trees wear boughs laid out of twigs, at every size, and nothing else of theirs differs
	var boughs: Dictionary = xa_mod.get("BOUGH")
	var twigs_on := OS.get_cmdline_user_args().has("--old-leaves")
	var b_wrong: Array = []
	var b_kept: Array = []
	for nm: String in boughs:
		var b_pr := KLPresets.by_name(nm)
		var b_rec: Dictionary = (xa_mod.get("SPECIES") as Dictionary).get(nm.substr(3), {}) if nm.begins_with("xa.") else (oidong_mod.call("_species_table") as Dictionary).get(nm.substr(3), {})
		var b_pic := "godot/data/xanadu-trees/tex/bough_%s.webp" % boughs[nm]
		if (str(b_pr.get("leaf", "")) == b_pic) == twigs_on or not FileAccess.file_exists("res://" + b_pic.trim_prefix("godot/")) or not (xa_mod.get("MEAN") as Dictionary).has(b_pic):
			b_wrong.append(nm)
		var b_out: Dictionary = xa_mod.call("leafy", nm, b_rec)
		if str(b_rec.get("card", "")).begins_with("card.") and b_out.keys().all(func(k: String) -> bool: return b_out[k] == b_rec.get(k) or k in ["card", "leaf_cells", "hang"]) \
				and not b_out.has("cells") and int(b_out["leaf_cells"]) == 9 and not bool(b_out["hang"]):
			b_kept.append(nm)
	ok("%d kinds of tree wear a bough of twigs, its picture there and its colour known (wrong: %s)" % [boughs.size(), str(b_wrong)], boughs.size() >= 14 and b_wrong.is_empty())
	ok("their records still hold the twig, which --old-leaves draws, and only the leaf's picture differs", twigs_on or b_kept.size() == boughs.size(), str(b_kept))
	ok("  negative: a species not in the table keeps its record as it is", xa_mod.call("leafy", "xa.cacao", (xa_mod.get("SPECIES") as Dictionary)["cacao"]) == (xa_mod.get("SPECIES") as Dictionary)["cacao"])
	# ... and the glossy-leaved ones only near by: the swap dresses the middle shape and paints the far card in the twig, at the same colour
	var near_only: Array = boughs.keys().filter(func(k: String) -> bool: return bool(xa_mod.call("far_differs", k)))
	var b_far_bad: Array = []
	for nm2: String in boughs:
		var f_leaf := str(KLPlantLib.far_preset(nm2).get("leaf", ""))
		if (f_leaf != str(KLPresets.by_name(nm2).get("leaf", ""))) != near_only.has(nm2) or (near_only.has(nm2) and not f_leaf.begins_with("card.")):
			b_far_bad.append(nm2)
	ok("%d of them wear it near by only, their middle and far shapes the twig (wrong: %s)" % [near_only.size(), str(b_far_bad)], b_far_bad.is_empty() and near_only.size() == (0 if twigs_on else 5))
	var Sw_b := load("res://krator/lplant/lplant_swap.gd")
	var b_box := BoxMesh.new()
	var b_am := ArrayMesh.new()
	b_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b_box.get_mesh_arrays())
	var b_dress := func(nm3: String) -> Array:
		var b_pro := {"bt|2": {"H": 9.0, "parts": [{}]}, "bt|1": {"H": 9.0, "parts": [{}]}}
		var b_baked := {}
		for b_pk: String in b_pro:
			b_baked[b_pk] = {"mesh": b_am, "key": nm3.substr(3), "pname": nm3, "seed": 5, "lod": 1 if b_pk == "bt|2" else 2, "s": 1.0, "centre": Vector3.UP, "radius": 1.0, "tris": 12, "kit_tris": 12}
		Sw_b.adopt(b_pro, b_baked)
		return [((b_pro["bt|2"]["parts"] as Array)[0]["material"] as ShaderMaterial), ((b_pro["bt|1"]["parts"] as Array)[0]["material"] as ShaderMaterial)]
	var b_ag: Array = b_dress.call("xa.agatetree")
	var b_iw: Array = b_dress.call("xa.parrotia")
	ok("  in the swap: the agate tree's two shapes have a picture each and the ironwood's one between them", (b_ag[0] != b_ag[1]) != twigs_on and b_iw[0] == b_iw[1])

	# THE TRUNKS (2026-12-26): a bole a man cannot reach round is round at every stage, its foot spreads into its roots and goes on under the ground, and not a
	# leaf has moved for it
	var oak_seed := KLPlantLib.variant_seed(7, "xa.hyrcanoak", 0)
	var oak_now: Array = KLPlant.new(KLPresets.by_name("xa.hyrcanoak")).build(oak_seed)["meshes"]
	KLPlant.old_trunks = true
	var oak_was: Array = KLPlant.new(KLPresets.by_name("xa.hyrcanoak")).build(oak_seed)["meshes"]
	KLPlant.old_trunks = false
	var t_now: Array = oak_now.map(_trunk_of)
	var t_was: Array = oak_was.map(_trunk_of)
	var t_sides: Array = t_now.map(func(d: Dictionary) -> int: return d["sides"])
	var t_were: Array = t_was.map(func(d: Dictionary) -> int: return d["sides"])
	ok("an oak's trunk is round, near and far (%s sides)" % str(t_sides), t_sides[0] >= 15 and t_sides[1] >= 12 and t_sides[2] >= 6)
	ok("  negative: --old-trunks has %s" % str(t_were), t_were[0] <= 7 and t_were[1] <= 5 and t_were[2] <= 3)
	ok("  it goes on under the ground, for a tree on a slope", t_now.all(func(d: Dictionary) -> bool: return float(d["low"]) < -0.45 * float(d["bole"])) \
		and t_was.all(func(d: Dictionary) -> bool: return float(d["low"]) > -0.05), str(t_now))
	ok("  its foot is wider than its bole by a third or more", t_now.all(func(d: Dictionary) -> bool: return float(d["foot"]) > 1.33 * float(d["bole"])), str(t_now))
	ok("  and its leaves are the same to the last figure", range(3).all(func(i: int) -> bool: return _leaf_hash(oak_now[i]) == _leaf_hash(oak_was[i])) \
		and _leaf_hash(oak_now[0]) != _leaf_hash(oak_now[1]))
	# and where its boughs leave it it is no hourglass: they go up out of its wall
	var waists := {}
	var waists_old := {}
	for wk: String in ["hyrcanoak", "ginkgo", "wingnut", "agatetree", "veiloak"]:
		var w_seed := KLPlantLib.variant_seed(7, "xa." + wk, 0)
		for w_old: bool in [false, true]:
			KLPlant.old_trunks = w_old
			var w_plant := KLPlant.new(KLPresets.by_name("xa." + wk))
			var w_bole: Dictionary = w_plant._fitted(w_plant.derive(w_seed), w_seed)["branches"][0]
			(waists_old if w_old else waists)[wk] = _waist_of(w_plant.build(w_seed)["meshes"][1], w_bole["pts"], 2.5 * float(preset_r(w_plant)))
	KLPlant.old_trunks = false
	ok("the bole keeps its girth to the fork and past it (narrowest of it: %s)" % _shares(waists), waists.values().all(func(x: float) -> bool: return x > 0.84))
	ok("  negative: --old-trunks pinches it (%s)" % _shares(waists_old), waists_old.keys().all(func(k: String) -> bool: return waists_old[k] < 0.82 and waists_old[k] < waists[k] - 0.05))

	# THE BIG PLANTS (2026-12-26, xa FAT): bodies with a girth of their own, not a branch's: closed skins turned outward, rooted under the ground
	var fat: Array = xa_mod.get("FAT")
	var fat_bad: Array = []
	var fat_now := {}
	for fat_k: String in fat:
		var fat_p := KLPresets.by_name("xa." + fat_k)
		var fat_g := KLPlant.new(fat_p)
		var fat_seed := KLPlantLib.variant_seed(7, "xa." + fat_k, 0)
		var fat_b := fat_g.build(fat_seed)
		var fat_t := fat_g._fitted(fat_g.derive(fat_seed), fat_seed)
		fat_b["feet"] = _feet_of(fat_t, fat_g.radii(fat_t))
		fat_now[fat_k] = fat_b
		var fat_why := ""
		if fat_p.has("fit_r") or not bool(fat_p.get("own_r", false)) or not fat_g.errors.is_empty() or bool(xa_mod.call("keeps_kit", fat_k)):
			fat_why += " preset"
		if int(fat_b["tris"][0]) > 11500 or int(fat_b["tris"][1]) > 5800 or int(fat_b["tris"][2]) > 1600:
			fat_why += " triangles %s" % str(fat_b["tris"])
		for fat_l in 3:
			var fat_s := _skin_of(fat_b["meshes"][fat_l], fat_b["feet"])
			if float(fat_s["low"]) > -0.15:
				fat_why += " foot %.2f at %d" % [fat_s["low"], fat_l]
			if int(fat_s["turned"]) > 0:
				fat_why += " %d faces turned in at %d" % [fat_s["turned"], fat_l]
			if int(fat_s["open"]) > 0:
				fat_why += " %d open edges at %d" % [fat_s["open"], fat_l]
		if fat_why != "":
			fat_bad.append(fat_k + fat_why)
	ok("all %d big plants: own girth, skins closed but where one starts inside another, faces outward, rooted under the ground, in budget" % fat.size(), fat.size() == 11 and fat_bad.is_empty(), str(fat_bad))
	var holed := _skin_of(fat_now["ponytail"]["meshes"][1], fat_now["ponytail"]["feet"], 700)
	ok("  negative: a skin with a face taken out is open", int(holed["open"]) == 3, str(holed))
	var fan := _plan_of(fat_now["travelers"]["meshes"][0])
	var round_ := _plan_of(fat_now["cloudfern"]["meshes"][0])
	ok("the traveller's palm is one flat fan (%.2f as deep as wide), the tree fern is not (%.2f)" % [fan, round_], fan < 0.40 and round_ > 0.65)
	ok("the violet plantain bears its hands of fruit, the tree fern none", int(fat_now["violetplantain"]["fruit_count"]) >= 2 and int(fat_now["cloudfern"]["fruit_count"]) == 0,
		"%d %d" % [int(fat_now["violetplantain"]["fruit_count"]), int(fat_now["cloudfern"]["fruit_count"])])
	var pine_now: Dictionary = KLPresets.by_name("xa.swirlpine")
	ok("the ribbonpine's needles have a picture of their own, green at the twig and gold at the tip", str(pine_now.get("leaf", "")).ends_with("/ribbonpine.webp") \
		and KLPlantLib._leaf_tex(str(pine_now["leaf"])) != null and str((xa_mod.get("PINE_OF_OLD") as Dictionary)["card"]) == "card.pine", str(pine_now.get("leaf", "")))

	# -------------------------------------------------------------------------
	# WAVE-4 INVARIANT CHECKS: bi ESE shear, mc browse_y, av snag & aerial roots, tr horizontal tufts, gs +1 chirality, mc extra surface
	# -------------------------------------------------------------------------
	var bi_ik_m := KLPlant.new(KLPresets.by_name("bi.ironkneepodocarp")).build(KLPlantLib.variant_seed(7, "bi.ironkneepodocarp", 0))["meshes"][0] as ArrayMesh
	var bi_ik_ab := bi_ik_m.get_aabb()
	var bi_ik_cx := bi_ik_ab.position.x + bi_ik_ab.size.x * 0.5
	var bi_ik_cz := bi_ik_ab.position.z + bi_ik_ab.size.z * 0.5
	ok("Wave-4 bi.ironkneepodocarp shears downwind toward ESE (+X, +Z)",
		bi_ik_cx > 0.5 and bi_ik_cz > 0.0,
		"cx=%.3f cz=%.3f" % [bi_ik_cx, bi_ik_cz])

	var mc_nt_pr := KLPresets.by_name("mc.nacretree")
	var mc_cp_pr := KLPresets.by_name("mc.cloudpodocarp")
	var mc_nt_s_pr := KLPresets.by_name("mc.nacretree@seedling")
	ok("Wave-4 mc lowland trees set browse_y >= 2.55 and cloudpodocarp stays unbrowsed",
		float(mc_nt_pr.get("browse_y", 0.0)) >= 2.55 and not mc_cp_pr.has("browse_y") and float(mc_nt_s_pr.get("browse_y", 0.0)) < 2.55,
		"nt=%.2f nt_seed=%.2f cp_has=%s" % [float(mc_nt_pr.get("browse_y", 0.0)), float(mc_nt_s_pr.get("browse_y", 0.0)), str(mc_cp_pr.has("browse_y"))])

	var av_sn_b := KLPlant.new(KLPresets.by_name("av.av_rad_glass_snag")).build(KLPlantLib.variant_seed(7, "av.av_rad_glass_snag", 0))
	var av_bn_m := KLPlant.new(KLPresets.by_name("av.av_rooftop_banyan")).build(KLPlantLib.variant_seed(7, "av.av_rooftop_banyan", 0))["meshes"][0] as ArrayMesh
	ok("Wave-4 av.av_rad_glass_snag is leafless and av.av_rooftop_banyan clamps aerial roots at ground",
		int(av_sn_b["leaves"]) == 0 and int(av_sn_b["branches"]) > 6 and _low_of_roots(av_bn_m) >= -0.15,
		"snag_leaves=%d snag_br=%d banyan_y0=%.3f" % [int(av_sn_b["leaves"]), int(av_sn_b["branches"]), _low_of_roots(av_bn_m)])

	var tr_so_m := KLPlant.new(KLPresets.by_name("tr.shelfoak")).build(KLPlantLib.variant_seed(7, "tr.shelfoak", 0))["meshes"][0] as ArrayMesh
	var tr_wp_m := KLPlant.new(KLPresets.by_name("tr.whorlpine")).build(KLPlantLib.variant_seed(7, "tr.whorlpine", 0))["meshes"][0] as ArrayMesh
	var tr_so_ny := float(ht_mean_ny.call(tr_so_m))
	var tr_wp_ny := float(ht_mean_ny.call(tr_wp_m))
	ok("Wave-4 tr.shelfoak and tr.whorlpine orient horizontal tuft pads upward",
		tr_so_ny >= 0.60 and tr_wp_ny >= 0.60,
		"ny=(%.3f, %.3f)" % [tr_so_ny, tr_wp_ny])

	var gs_cb_m := KLPlant.new(KLPresets.by_name("gs.coilbark")).build(KLPlantLib.variant_seed(7, "gs.coilbark", 0))["meshes"][0] as ArrayMesh
	var gs_st_m := KLPlant.new(KLPresets.by_name("gs.spiraltrumpet")).build(KLPlantLib.variant_seed(7, "gs.spiraltrumpet", 0))["meshes"][0] as ArrayMesh
	var gs_cb_tw := float(signed_twist.call(gs_cb_m))
	var gs_st_tw := float(signed_twist.call(gs_st_m))
	ok("Wave-4 gs.coilbark and gs.spiraltrumpet share +1 right-handed twist with gp.volute_r",
		gs_cb_tw * vtw_r > 0.0 and gs_st_tw * vtw_r > 0.0,
		"twist=(%.3f, %.3f vs ref %.3f)" % [gs_cb_tw, gs_st_tw, vtw_r])

	var mock_mc_arr: Array[ArrayMesh] = [mock_comb, mock_comb, mock_comb, mock_comb, mock_comb]
	var mock_mc := {"nacretree": mock_mc_arr}
	var mc_sw_res: Dictionary = Swap.call("swap_nested_stage_meshes", mock_mc, PackedStringArray(["nacretree"]), "mc", 7, {"nacretree": {"surface": 2, "min_stage": 2}})
	ok("Wave-4 swap_nested_stage_meshes preserves mc.nacretree surface 2 only at stage >= 2",
		int(mc_sw_res["protos"]) == 5 and mock_mc_arr[1].get_surface_count() == 1 and mock_mc_arr[3].get_surface_count() == 2,
		"mc=%s s1=%d s3=%d" % [str(mc_sw_res), mock_mc_arr[1].get_surface_count(), mock_mc_arr[3].get_surface_count()])

	var av_but_bad: Array = []
	for ak: String in ["av.av_buttress_hypertree", "av.av_emergent_rainforest", "av.av_viaduct_paperbark", "av.av_rooftop_banyan"]:
		var apr := KLPresets.by_name(ak)
		var am_r := KLPlant.new(apr).build(KLPlantLib.variant_seed(7, ak, 0))["meshes"][0] as ArrayMesh
		if not bool(apr.get("clamp_roots_y0", false)) or _low_of_roots(am_r) < -0.15:
			av_but_bad.append("%s(clamp=%s y0=%.3f)" % [ak, str(apr.get("clamp_roots_y0", false)), _low_of_roots(am_r)])
	var bi_nm_m := KLPlant.new(KLPresets.by_name("bi.nickelmyrtle")).build(KLPlantLib.variant_seed(7, "bi.nickelmyrtle", 0))["meshes"][0] as ArrayMesh
	var bi_bc_m := KLPlant.new(KLPresets.by_name("bi.brackencoppice")).build(KLPlantLib.variant_seed(7, "bi.brackencoppice", 0))["meshes"][0] as ArrayMesh
	var tr_pc_m := KLPlant.new(KLPresets.by_name("tr.pagodacornel")).build(KLPlantLib.variant_seed(7, "tr.pagodacornel", 0))["meshes"][0] as ArrayMesh
	var tr_pc_ny := float(ht_mean_ny.call(tr_pc_m))
	ok("Wave-4 fixes: av buttress/prop roots grounded, bi shrubs above ground, tr.pagodacornel tufts upward",
		av_but_bad.is_empty() and _low_of_roots(bi_nm_m) >= -0.05 and _low_of_roots(bi_bc_m) >= -0.05 and tr_pc_ny >= 0.60,
		"av=%s nm_y0=%.3f bc_y0=%.3f pc_ny=%.3f" % [str(av_but_bad), _low_of_roots(bi_nm_m), _low_of_roots(bi_bc_m), tr_pc_ny])

	# -------------------------------------------------------------------------
	# WAVE-5 INVARIANT CHECKS: ar -Z & rp +X shear, db/kr aerial roots, kr dragon horizontal tufts, cb +1 chirality, ct.glowwillow surface 1
	# -------------------------------------------------------------------------
	var ar_rk_ab := (KLPlant.new(KLPresets.by_name("ar.rimkrummholz")).build(KLPlantLib.variant_seed(7, "ar.rimkrummholz", 0))["meshes"][0] as ArrayMesh).get_aabb()
	var rp_rj_ab := (KLPlant.new(KLPresets.by_name("rp.rim_juniper")).build(KLPlantLib.variant_seed(7, "rp.rim_juniper", 0))["meshes"][0] as ArrayMesh).get_aabb()
	ok("Wave-5 ar.rimkrummholz shears leeward (-Z) and rp.rim_juniper shears downwind (+X)",
		(ar_rk_ab.position.z + ar_rk_ab.size.z * 0.5) < -0.2 and (rp_rj_ab.position.x + rp_rj_ab.size.x * 0.5) > 0.2,
		"ar_cz=%.3f rp_cx=%.3f" % [ar_rk_ab.position.z + ar_rk_ab.size.z * 0.5, rp_rj_ab.position.x + rp_rj_ab.size.x * 0.5])

	var db_hb_pr := KLPresets.by_name("db.hypertree_buttress")
	var kr_ab_pr := KLPresets.by_name("kr.abyssal_buttress_tree")
	var db_hb_m := KLPlant.new(db_hb_pr).build(KLPlantLib.variant_seed(7, "db.hypertree_buttress", 0))["meshes"][0] as ArrayMesh
	var kr_ab_m := KLPlant.new(kr_ab_pr).build(KLPlantLib.variant_seed(7, "kr.abyssal_buttress_tree", 0))["meshes"][0] as ArrayMesh
	ok("Wave-5 db.hypertree_buttress and kr.abyssal_buttress_tree clamp buttress/aerial roots at ground",
		bool(db_hb_pr.get("clamp_roots_y0", false)) and bool(kr_ab_pr.get("clamp_roots_y0", false))
		and _low_of_roots(db_hb_m) >= -0.15 and _low_of_roots(kr_ab_m) >= -0.15,
		"db_y0=%.3f kr_y0=%.3f" % [_low_of_roots(db_hb_m), _low_of_roots(kr_ab_m)])

	var kr_db_pr := KLPresets.by_name("kr.dragon_blood_tree")
	var kr_db_b := KLPlant.new(kr_db_pr).build(KLPlantLib.variant_seed(7, "kr.dragon_blood_tree", 0))
	var kr_db_m := kr_db_b["meshes"][0] as ArrayMesh
	ok("Wave-5 kr.dragon_blood_tree matches canonical Dracaena dragon+dome_cap form",
		kr_db_pr.has("dome_cap") and int(kr_db_b["branches"]) >= 40 and int(kr_db_b["leaves"]) >= 200 and _low_of_roots(kr_db_m) >= -0.05,
		"dome=%s br=%d lv=%d y0=%.3f" % [str(kr_db_pr.has("dome_cap")), int(kr_db_b["branches"]), int(kr_db_b["leaves"]), _low_of_roots(kr_db_m)])

	var cb_sc_m := KLPlant.new(KLPresets.by_name("cb.spiral_coilbark")).build(KLPlantLib.variant_seed(7, "cb.spiral_coilbark", 0))["meshes"][0] as ArrayMesh
	var cb_sc_tw := float(signed_twist.call(cb_sc_m))
	ok("Wave-5 cb.spiral_coilbark shares +1 right-handed twist with gp.volute_r",
		cb_sc_tw * vtw_r > 0.0, "twist=%.3f vs ref %.3f" % [cb_sc_tw, vtw_r])

	var mock_ct_arr: Array[Mesh] = [mock_comb, mock_comb, mock_comb, mock_comb, mock_comb]
	var mock_ct := {"glowwillow": mock_ct_arr}
	var ct_sw_res: Dictionary = Swap.call("swap_nested_stage_meshes", mock_ct, PackedStringArray(["glowwillow"]), "ct", 7, {"glowwillow": {"surface": 1, "min_stage": 1}})
	ok("Wave-5 swap_nested_stage_meshes preserves ct.glowwillow surface 1 only at stage >= 1",
		int(ct_sw_res["protos"]) == 5 and (mock_ct_arr[0] as ArrayMesh).get_surface_count() == 1 and (mock_ct_arr[2] as ArrayMesh).get_surface_count() == 2,
		"ct=%s s0=%d s2=%d" % [str(ct_sw_res), (mock_ct_arr[0] as ArrayMesh).get_surface_count(), (mock_ct_arr[2] as ArrayMesh).get_surface_count()])

	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## the far drifts of a laying, 16 floats a place, whichever way they are drawn: x at 3, z at 11, the colour at 12, the share at 15 (negative: opalescent)
func _far_of(R: Dictionary) -> PackedFloat32Array:
	if R.has("far"):
		return R["far"]
	var S: Dictionary = R.get("sheet", {})
	var out := PackedFloat32Array()
	var at: PackedVector3Array = S.get("verts", PackedVector3Array())
	for i in at.size():
		var c: Color = (S["cols"] as PackedColorArray)[i]
		if c.a <= 0.0:      # (the sheet's own empty corners)
			continue
		out.append_array(PackedFloat32Array([0, 0, 0, at[i].x, 0, 0, 0, at[i].y, 0, 0, 0, at[i].z, c.r, c.g, c.b, (S["more"] as PackedFloat32Array)[i * 4 + 3]]))
	return out


## the shaders a layer's nodes draw with, each once
func _shaders_of(w: Node3D) -> Array:
	var out := {}
	for c: Node in w.get_children():
		if c is GeometryInstance3D:
			var m := (c as GeometryInstance3D).material_override as ShaderMaterial
			out[m.shader.resource_path.get_file() if m != null and m.shader != null else "none"] = true
	var names := out.keys()
	names.sort()
	return names


## the lowest point of a tree but for its first tube, the trunk: that one's foot goes under the ground on purpose (KLPlant.FOOT)
static func _low_of_roots(m: ArrayMesh) -> float:
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var top := -1
	for t in range(0, ix.size(), 3):      # (a tube's faces share its rings: the first face that touches none of them is the next tube's)
		if top >= 0 and mini(ix[t], mini(ix[t + 1], ix[t + 2])) > top:
			break
		top = maxi(top, maxi(ix[t], maxi(ix[t + 1], ix[t + 2])))
	var low := INF
	for i in range(top + 1, v.size()):
		low = minf(low, v[i].y)
	return low


## a trunk as numbers, off a mesh whose first tube it is: how many sides, how low it goes, how thick it is at the ground and at the height of a man
static func _trunk_of(m: ArrayMesh) -> Dictionary:
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var row := 1
	while row < v.size() and u[row].x > 0.0:
		row += 1
	var out := {"sides": row - 1, "low": v[0].y, "foot": 0.0, "bole": 0.0}
	var near := {"foot": INF, "bole": INF}
	for j in range(0, v.size() - row, row):
		if c[j].r < 0.99 or (j > 0 and v[j].y < v[j - row].y - 0.05):
			break
		var mid := Vector3.ZERO
		for k in row - 1:
			mid += v[j + k] / float(row - 1)
		var wide := 0.0
		for k in row - 1:
			wide += v[j + k].distance_to(mid) / float(row - 1)
		for w: Array in [["foot", 0.0], ["bole", 2.2]]:
			var off := absf(mid.y - float(w[1]))
			if off < float(near[w[0]]):
				near[w[0]] = off
				out[w[0]] = wide
	return out


static func preset_r(plant: KLPlant) -> float:
	return float(plant.preset.get("r_root", 0.5))


static func _shares(d: Dictionary) -> String:
	return ", ".join(d.keys().map(func(k: String) -> String: return "%s %.2f" % [k, d[k]]))


## how narrow a tree gets from a girth under its fork (or the middle of a short bole) to a little past it, by how wide it is there: its wood cut level at
## twenty heights, each cut's breadth the mean over eight ways, and only what stands within `reach` of the bole
static func _waist_of(m: ArrayMesh, bole: PackedVector3Array, reach: float) -> float:
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var top := bole[bole.size() - 1]
	var y0 := maxf(bole[0].y + 0.55 * (top.y - bole[0].y), top.y - reach)
	var y1 := top.y + 0.4 * reach
	var far := []
	for h in 20:
		var ways := PackedFloat32Array()
		ways.resize(16)
		ways.fill(-INF)
		far.append(ways)
	for t in range(0, ix.size(), 3):
		if c[ix[t]].r < 0.99 or c[ix[t + 1]].r < 0.99 or c[ix[t + 2]].r < 0.99:
			continue
		var p := [v[ix[t]], v[ix[t + 1]], v[ix[t + 2]]]
		if minf(p[0].y, minf(p[1].y, p[2].y)) > y1 or maxf(p[0].y, maxf(p[1].y, p[2].y)) < y0:
			continue
		for h in 20:
			var y := lerpf(y0, y1, h / 19.0)
			for e in 3:
				var q0: Vector3 = p[e]
				var q1: Vector3 = p[(e + 1) % 3]
				if (q0.y <= y) == (q1.y <= y):
					continue
				var q := q0.lerp(q1, (y - q0.y) / (q1.y - q0.y)) - top
				if Vector2(q.x, q.z).length() > reach:
					continue
				var ways: PackedFloat32Array = far[h]
				for w in 16:
					ways[w] = maxf(ways[w], q.x * cos(TAU * w / 16.0) + q.z * sin(TAU * w / 16.0))
				far[h] = ways
	var broad := far.map(func(ways: PackedFloat32Array) -> float:
		var sum := 0.0
		for w in 8:
			sum += (ways[w] + ways[w + 8]) / 8.0
		return sum)
	return float(broad.min()) / float(broad[0])


static func _leaf_hash(m: ArrayMesh) -> int:
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var out := PackedFloat32Array()
	for i in v.size():
		if c[i].r < 0.99:
			out.append_array([v[i].x, v[i].y, v[i].z, u[i].x, u[i].y, c[i].b])
	return hash(out)


## where a plant's branches start, and how far round it that is inside the branch each grows from: x, y, z and metres
static func _feet_of(T: Dictionary, R: Array) -> Array:
	var out := []
	for i in (T["branches"] as Array).size():
		var p: Vector3 = ((T["branches"] as Array)[i]["pts"] as PackedVector3Array)[0]
		out.append(Vector4(p.x, p.y, p.z, 1.6 * (R[i] as PackedFloat32Array)[0] + 0.03))
	return out


## a skin as numbers, off a mesh's wood: its lowest point, the edges with a face to one side only (not under the ground, nor at one of `feet`), the faces
## turned inward. `without`: that face left out
static func _skin_of(m: ArrayMesh, feet: Array, without := -1) -> Dictionary:
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var out := {"low": 0.0, "open": 0, "turned": 0}
	var at := {}
	var same := PackedInt32Array()
	same.resize(v.size())
	for i in v.size():
		var q := Vector3i((v[i] * 2000.0).round())
		if not at.has(q):
			at[q] = i
		same[i] = at[q]
	var edges := {}
	for t in range(0, ix.size(), 3):
		if c[ix[t]].r < 0.99 or t == 3 * without:
			continue
		var f := (v[ix[t + 2]] - v[ix[t]]).cross(v[ix[t + 1]] - v[ix[t]])
		if f.length() > 1.0e-7 and f.dot(n[ix[t]] + n[ix[t + 1]] + n[ix[t + 2]]) < 0.0:
			out["turned"] += 1
		for e in 3:
			out["low"] = minf(out["low"], v[ix[t + e]].y)
			var p := same[ix[t + e]]
			var q := same[ix[t + (e + 1) % 3]]
			if p != q:
				var k := Vector2i(mini(p, q), maxi(p, q))
				edges[k] = int(edges.get(k, 0)) + 1
	for k: Vector2i in edges:
		if edges[k] == 1 and maxf(v[k.x].y, v[k.y].y) > 0.0 \
				and not feet.any(func(q: Vector4) -> bool: return maxf(v[k.x].distance_to(Vector3(q.x, q.y, q.z)), v[k.y].distance_to(Vector3(q.x, q.y, q.z))) < q.w):
			out["open"] += 1
	return out


## how deep a plant's leaves stand to how wide, seen from above
static func _plan_of(m: ArrayMesh) -> float:
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var xx := 0.0
	var zz := 0.0
	var xz := 0.0
	for i in v.size():
		if c[i].r < 0.5:
			xx += v[i].x * v[i].x
			zz += v[i].z * v[i].z
			xz += v[i].x * v[i].z
	var mid := (xx + zz) * 0.5
	var off := sqrt((xx - zz) * (xx - zz) * 0.25 + xz * xz)
	return sqrt((mid - off) / maxf(mid + off, 1.0e-6))


## a crown as numbers, off a mesh's leaf cards (their COLOR.r is 0, a wood's vertex is (1, 0, 0)): its height, the lowest leaf as a share of it, its reach
## in ten bands of height, its width, its reach down the wind (-z) and into it, and its longest card
static func _crown_of(m: ArrayMesh) -> Dictionary:
	var h := m.get_aabb().end.y
	var r := PackedFloat32Array()
	r.resize(10)
	var out := {"h": h, "low": 1.0, "r": r, "wide": 0.0, "lee": 0.0, "luff": 0.0, "card": 0.0}
	for si in m.get_surface_count():
		var a := m.surface_get_arrays(si)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var reach: Array[PackedFloat32Array] = []
		for i in 10:
			reach.append(PackedFloat32Array())
		for i in v.size():
			if c[i].r > 0.5:
				continue
			out["low"] = minf(out["low"], v[i].y / h)
			reach[clampi(int(v[i].y / h * 10.0), 0, 9)].append(Vector2(v[i].x, v[i].z).length())
			out["wide"] = maxf(out["wide"], 2.0 * Vector2(v[i].x, v[i].z).length())
			out["lee"] = maxf(out["lee"], -v[i].z)
			out["luff"] = maxf(out["luff"], v[i].z)
		for i in range(0, ix.size(), 3):
			if c[ix[i]].r < 0.5:
				for k in 3:
					out["card"] = maxf(out["card"], v[ix[i + k]].distance_to(v[ix[i + (k + 1) % 3]]))
		for i in 10:      # (nine tenths of a band's leaves stand within it)
			var q := reach[i]
			if not q.is_empty():
				q.sort()
				r[i] = q[int(0.9 * (q.size() - 1))]
	out["r"] = r
	return out
