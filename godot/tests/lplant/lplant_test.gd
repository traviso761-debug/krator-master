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
	ok("the shader keeps the page's wood test, alpha scissor 0.4 and cull_disabled, and sets distance_from_center_factor",
		sh.contains("cull_disabled") and sh.contains("leaf_alpha_scissors_threshold : hint_range(0.0, 1.0, 0.01) = 0.4") and sh.contains("uniform float distance_from_center_factor = 1.0;") and sh.contains("c.r > 0.99"))

	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
