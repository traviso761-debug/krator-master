extends RefCounted
## Skyroost's sites round the valley: the log bridge below the falls, the farming village and its paddies, the
## bamboo stand on the river, the tribal village, the spider nest in the north-west gully, the bat roost in the
## north-east cliff, the rock garden in the south (hoodoos, karst spires, basalt columns, a natural arch to fly
## through), and the forest scattered over the floor.
##
## Every site keeps a plan (positions, radii) so the tests and the flora's keep-outs read the same numbers.
##
##   var s := SkSites.new(layout, ground); s.build(parent)

const MyMesh := preload("res://mycelia/my_mesh.gd")
const SB := preload("res://skyroost/sk_build.gd")
const SkLayout := preload("res://skyroost/sk_layout.gd")

var L: SkLayout
var G: RefCounted
var body: StaticBody3D
## Keep-outs for the scattered forest: [Vector2 centre, radius].
var keepouts: Array = []
var huts: Array = []           # {at, r, site}; the farm's stilt houses add door, ladder_top, ladder_foot
var farm_floor := Vector3.ZERO # the farm's threshing floor (the granary stands on its centre, 3 m round)
var rocks: Array = []          # {at, r, top, kind}
var arch: Dictionary = {}      # {a, b, span, crown_y, clear_y}
var log_bridge: Dictionary = {}
var bat_mouth := Vector3.ZERO
var paddy_plots: Array = []    # each paddy's centre at its water level
var trees := 0
var tree_pts: PackedVector3Array = []   # every forest tree's foot (a headless MultiMesh does not keep its transforms)
var bamboo := 0
var rice := 0
var tris := 0
var fauna_spots: Array = []    # {kind, at, yaw}: where the fauna step will put spiders and bats
var _rng := RandomNumberGenerator.new()


func _init(layout: SkLayout, ground: RefCounted) -> void:
	L = layout
	G = ground
	_rng.seed = 6060


func gy(x: float, z: float) -> float:
	return G.call("height_at", x, z)


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Sites"
	parent.add_child(root)
	body = StaticBody3D.new()
	body.name = "SitesBody"
	root.add_child(body)
	_log_bridge(root)
	_farm_village(root)
	_bamboo_stand(root)
	_tribal_village(root)
	_rock_garden(root)
	_spider_nest(root)
	_bat_roost(root)
	# the Great Tree's pad and the river keep the forest off
	var tp := L.site("tree")
	keepouts.append([Vector2(tp.x, tp.z), 75.0])
	_forest(root)


func _add_mesh(root: Node3D, name_s: String, parts: Array, shadows := true) -> MeshInstance3D:
	var mesh := MyMesh.build(parts)
	var mi := MeshInstance3D.new()
	mi.name = name_s
	mi.mesh = mesh
	if not shadows:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	for s in mesh.get_surface_count():
		tris += mesh.surface_get_array_index_len(s) / 3
	return mi


# ------------------------------------------------------------------------------------------------------------------
# The log bridge: a fallen giant across the river below the falls, its top adzed flat to walk, a hand rope

func _log_bridge(root: Node3D) -> void:
	var s: Vector2 = L.sites["log_bridge"]["at"]
	var rn := L.river_near(s.x, s.y)
	var c: Vector3 = L.river_pts[int(rn["i"])]
	var a: Vector3 = L.river_pts[maxi(0, int(rn["i"]) - 3)]
	var b: Vector3 = L.river_pts[mini(L.river_pts.size() - 1, int(rn["i"]) + 3)]
	var along := Vector3(b.x - a.x, 0, b.z - a.z).normalized()
	var across := Vector3(-along.z, 0, along.x)
	var half := SkLayout.RIVER_HALF_W + 16.0
	var e0 := Vector3(c.x, 0, c.z) - across * half
	var e1 := Vector3(c.x, 0, c.z) + across * half
	e0.y = gy(e0.x, e0.z)
	e1.y = gy(e1.x, e1.z)
	var R := 1.5
	# the log's axis sits R - 0.35 above the bank at each end (it has settled into the soil), sagging a little
	var pts: Array = []
	var rads: Array = []
	var cols: Array = []
	var n := 16
	for i in n + 1:
		var t := float(i) / float(n)
		var p := e0.lerp(e1, t) + Vector3(0, R - 0.35, 0) - Vector3(0, sin(t * PI) * 0.5, 0)
		# never below the water's surface + 0.6 at the middle
		p.y = maxf(p.y, c.y + R + 0.6)
		pts.append(p)
		rads.append(R * lerpf(1.15, 0.85, t))
		cols.append(MyMesh.lin("#7a6a58"))
	var bark := MyMesh.buf()
	var wood := MyMesh.buf()
	var rope := MyMesh.buf()
	MyMesh.tube(bark, pts, rads, cols, 18, 4.0, 0.15, 7, 0.05, true)
	# the root plate at e0: a disc of roots and earth standing up
	var root_c: Vector3 = (pts[0] as Vector3) - across * 1.0
	MyMesh.lathe(bark, [Vector2(0.2, -0.6), Vector2(R * 2.6, -0.2), Vector2(R * 2.9, 0.4), Vector2(0.2, 0.6)],
			[MyMesh.lin("#6a5a48"), MyMesh.lin("#5a4c3c"), MyMesh.lin("#5a4c3c"), MyMesh.lin("#6a5a48")], 20, root_c, -across)
	for k in 9:
		var ang := TAU * float(k) / 9.0
		var dirr := (Vector3.UP * cos(ang) + along * sin(ang)).normalized()
		MyMesh.tube(bark, [root_c, root_c + dirr * R * 2.2 - across * 0.6, root_c + dirr * R * 3.4 - across * 1.6 + Vector3(0, -0.6, 0)],
				[0.45, 0.3, 0.12], [cols[0], cols[0], cols[0]], 7, 1.0, 0.3, 0, 0.0, true)
	# the walk: planks pegged along the top, and a hand rope on stakes on the downstream side
	var walk: Array = []
	for i in n:
		var p: Vector3 = (pts[i] as Vector3).lerp(pts[i + 1], 0.5)
		var top := p + Vector3(0, float(rads[i]) * 0.92, 0)
		walk.append(top)
		var dir := ((pts[i + 1] as Vector3) - (pts[i] as Vector3)).normalized()
		var bx := along
		var by := dir.cross(bx).normalized()
		if by.y < 0.0:
			bx = -along
			by = dir.cross(bx).normalized()
		SB.box(wood, Transform3D(Basis(bx, by, dir), top), Vector3(1.3, 0.12, (pts[i] as Vector3).distance_to(pts[i + 1]) + 0.02),
				MyMesh.lin("#a48c6c"), 0.6)
		SB.beam_collider(body, (pts[i] as Vector3) + Vector3(0, float(rads[i]) * 0.92, 0), (pts[i + 1] as Vector3) + Vector3(0, float(rads[i + 1]) * 0.92, 0), 1.3, 0.2)
	var rope_pts: Array = []
	for i in range(0, n + 1, 2):
		var p: Vector3 = (pts[i] as Vector3) + along * 0.75 + Vector3(0, float(rads[i]) * 0.9, 0)
		SB.beam(wood, p, p + Vector3(0, 1.1, 0), 0.12, 0.12, MyMesh.lin("#7d6850"))
		rope_pts.append(p + Vector3(0, 1.05, 0))
	var rr: Array = []
	var rc: Array = []
	for i in rope_pts.size():
		rr.append(0.04)
		rc.append(MyMesh.lin("#c8b48a"))
	MyMesh.tube(rope, rope_pts, rr, rc, 5, 1.0, 1.0, 0, 0.0, false)
	for i in pts.size() - 1:
		SB.beam_collider(body, pts[i], pts[i + 1], float(rads[i]) * 1.6, float(rads[i]) * 1.6)
	_add_mesh(root, "LogBridge", [[bark, MyMesh.body("bark.mossy", 0.9)], [wood, MyMesh.body("wood.weathered_brown_planks", 0.86)],
			[rope, MyMesh.body("wood.lash", 0.9)]])
	log_bridge = {"a": walk[0], "b": walk[walk.size() - 1], "walk": walk, "river_y": c.y}
	keepouts.append([Vector2(c.x, c.z), half + 6.0])


# ------------------------------------------------------------------------------------------------------------------
# The farming village: stilt houses round a threshing floor, a granary, a well; bunded rice paddies and dry fields

func _farm_village(root: Node3D) -> void:
	var site: Dictionary = L.sites["farm"]
	var c2: Vector2 = site["at"]
	var y0: float = site["y"]
	var pr: float = site["pad"]
	var wall := MyMesh.buf()
	var thatch := MyMesh.buf()
	var wood := MyMesh.buf()
	var plank := MyMesh.buf()
	var bund := MyMesh.buf()
	# the paddies: a grid of plots on the pad's river side (south-west), each a level sheet of water held in an earth
	# bund. A plot must lie wholly on the flat pad (its corners inside 0.8 of the pad's radius), and its water stands
	# 0.08 m over the highest ground under it, the bund rising from the lowest: a terrace, never cut into a slope
	var paddy_water := MyMesh.buf()
	var plots: Array = []
	var origin := Vector3(c2.x - pr * 0.82, y0, c2.y - pr * 0.3)
	var side := 20.0
	for i in 5:
		for j in 5:
			var pc := origin + Vector3(float(i) * (side + 1.2) + side * 0.5, 0, float(j) * (side + 1.2) + side * 0.5)
			var inside := true
			var g_hi := -INF
			var g_lo := INF
			for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2.ZERO]:
				var cx := pc.x + q.x * side * 0.5
				var cz := pc.z + q.y * side * 0.5
				if Vector2(cx - c2.x, cz - c2.y).length() > pr * 0.8:
					inside = false
				var gv := gy(cx, cz)
				g_hi = maxf(g_hi, gv)
				g_lo = minf(g_lo, gv)
			if not inside:
				continue
			# keep clear of the stilt houses round the threshing floor in the north
			if pc.z < c2.y - pr * 0.3:
				continue
			var ph := g_hi + 0.08
			pc.y = ph
			plots.append(pc)
			SB.box(paddy_water, Transform3D(Basis(), Vector3(pc.x, ph, pc.z)), Vector3(side, 0.04, side), MyMesh.lin("#5a6a58"))
			var bund_bot := g_lo - 0.4
			var bund_top := ph + 0.25
			for k in 4:
				var ang := float(k) * PI * 0.5
				var o := Vector3(cos(ang), 0, sin(ang)) * (side * 0.5 + 0.4)
				var w := Vector3(absf(sin(ang)) * (side + 1.6) + 0.8, bund_top - bund_bot, absf(cos(ang)) * (side + 1.6) + 0.8)
				SB.box(bund, Transform3D(Basis(), Vector3(pc.x, (bund_top + bund_bot) * 0.5, pc.z) + o), w, MyMesh.lin("#8a7458"), 0.4)
	paddy_plots = plots
	# rice in the paddies: tufts of crossed cards standing in the water
	var rice_mm := _card_tufts(plots, side, 1.1, 0.85, "card.crop.rice", Color(0.72, 0.86, 0.5), 0.9, true)
	root.add_child(rice_mm)
	# dry fields on the east: rows of grain and greens
	var dry: Array = []
	for i in 3:
		for j in 3:
			var pc := Vector3(c2.x + pr * 0.2 + float(i) * 26.0, y0, c2.y + 12.0 + float(j) * 30.0)
			if Vector2(pc.x - c2.x, pc.z - c2.y).length() > pr * 0.92:
				continue
			dry.append(pc)
	var half_dry := dry.slice(0, dry.size() / 2)
	var rest_dry := dry.slice(dry.size() / 2)
	root.add_child(_card_tufts(half_dry, 24.0, 1.3, 1.0, "card.crop.grainhead", Color(0.9, 0.82, 0.55), 1.1))
	root.add_child(_card_tufts(rest_dry, 24.0, 0.8, 0.7, "card.crop.greens", Color(0.6, 0.8, 0.45), 1.1))
	# the houses: stilt houses (deck 1.8 m up on posts) round the threshing floor at the pad's north
	var hc := Vector3(c2.x + pr * 0.1, y0, c2.y - pr * 0.62)
	var n_h := 10
	for k in n_h:
		var ang := TAU * float(k) / float(n_h) + 0.2
		var hp := hc + Vector3(cos(ang), 0, sin(ang)) * 34.0
		hp.y = gy(hp.x, hp.z)
		var deck_y := hp.y + 1.8
		var dc := Vector3(hp.x, deck_y, hp.z)
		for s in 6:
			var pa := TAU * float(s) / 6.0
			var pp := hp + Vector3(cos(pa) * 3.4, 0, sin(pa) * 3.4)
			SB.beam(wood, pp + Vector3(0, -0.3, 0), Vector3(pp.x, deck_y, pp.z), 0.22, 0.22, MyMesh.lin("#7d6850"))
		SB.disc_deck(plank, dc, 0.0, 4.0, 0.25, MyMesh.lin("#a88e6c"))
		var door := atan2(hc.z - hp.z, hc.x - hp.x)
		SB.hut(wall, thatch, dc, 3.3, 2.4, door, MyMesh.lin("#c2a878"), MyMesh.lin("#b49860"))
		# a ladder down to the floor, by the door
		var dvec := Vector3(cos(door), 0, sin(door))
		var lt := dc + dvec * 4.0
		var lb := Vector3(lt.x, hp.y, lt.z) + dvec * 1.2
		SB.beam(wood, lt + dvec.cross(Vector3.UP) * 0.35, lb + dvec.cross(Vector3.UP) * 0.35, 0.08, 0.08, MyMesh.lin("#7d6850"))
		SB.beam(wood, lt - dvec.cross(Vector3.UP) * 0.35, lb - dvec.cross(Vector3.UP) * 0.35, 0.08, 0.08, MyMesh.lin("#7d6850"))
		for r in 5:
			var t := (float(r) + 0.5) / 5.0
			var rp := lt.lerp(lb, t)
			SB.beam(wood, rp + dvec.cross(Vector3.UP) * 0.35, rp - dvec.cross(Vector3.UP) * 0.35, 0.06, 0.06, MyMesh.lin("#8a7458"))
		SB.cyl_collider(body, dc - Vector3(0, 0.15, 0), 4.0, 0.3)
		SB.cyl_collider(body, dc + Vector3(0, 1.2, 0), 3.3, 2.4)
		huts.append({"at": dc, "r": 4.0, "site": "farm", "door": door, "ladder_top": lt, "ladder_foot": lb})
	# the granary: a tall raised drum with a steep cone; the well: a stone ring with a sweep
	var gp := hc + Vector3(0, 0, 0)
	gp.y = gy(gp.x, gp.z)
	farm_floor = gp
	for s in 8:
		var pa := TAU * float(s) / 8.0
		SB.beam(wood, gp + Vector3(cos(pa) * 2.6, -0.3, sin(pa) * 2.6), gp + Vector3(cos(pa) * 2.6, 2.4, sin(pa) * 2.6), 0.26, 0.26,
				MyMesh.lin("#7d6850"))
	SB.disc_deck(plank, gp + Vector3(0, 2.4, 0), 0.0, 3.0, 0.3, MyMesh.lin("#a88e6c"))
	SB.hut(wall, thatch, gp + Vector3(0, 2.4, 0), 2.6, 3.4, 0.0, MyMesh.lin("#b89a6a"), MyMesh.lin("#a88c58"))
	SB.cyl_collider(body, gp + Vector3(0, 2.5, 0), 3.0, 5.0)
	keepouts.append([Vector2(c2.x, c2.y), pr + 10.0])
	_add_mesh(root, "FarmVillage", [[wall, MyMesh.body("wood.bamboo_wall", 0.88)], [thatch, MyMesh.body("roof.thatch.reed", 0.92)],
			[wood, MyMesh.body("wood.log.carved", 0.86)], [plank, MyMesh.body("wood.weathered_brown_planks", 0.86)],
			[bund, MyMesh.body("ground.paddy.wet", 0.9)]])
	# still paddy water: a dark, slightly glossy, mostly opaque sheet (the river's shader read as white tiles here:
	# its foam keys on the depth below, and a paddy is a few centimetres deep)
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.13, 0.17, 0.13, 0.9)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wmat.roughness = 0.12
	wmat.metallic_specular = 0.6
	var pw := _add_mesh(root, "PaddyWater", [[paddy_water, MyMesh.body("ground.paddy.wet", 0.9)]], false)
	pw.material_override = wmat


## A MultiMesh of crossed-card tufts filling square plots of side `side`, a tuft every `step` m, each `h` tall.
func _card_tufts(plots: Array, side: float, h: float, step: float, card_set: String, tint: Color, w_k: float,
		on_water := false) -> MultiMeshInstance3D:
	var B := MyMesh.buf()
	for k in 3:
		var ang := float(k) * PI / 3.0
		var u := Vector3(cos(ang), 0, sin(ang)) * h * 0.5 * w_k
		var V: PackedVector3Array = B["v"]
		var N: PackedVector3Array = B["n"]
		var UV: PackedVector2Array = B["uv"]
		var C: PackedColorArray = B["c"]
		var base := V.size()
		for q: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(1, 1), Vector2(-1, 1)]:
			V.append(u * q.x + Vector3(0, h * q.y, 0))
			N.append(Vector3.UP)
			UV.append(Vector2(q.x * 0.5 + 0.5, 1.0 - q.y))
			C.append(Color(lerpf(0.75, 1.0, q.y), lerpf(0.75, 1.0, q.y), lerpf(0.75, 1.0, q.y)))
		var Iq: PackedInt32Array = B["idx"]
		Iq.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = B["v"]
	arr[Mesh.ARRAY_NORMAL] = B["n"]
	arr[Mesh.ARRAY_TEX_UV] = B["uv"]
	arr[Mesh.ARRAY_COLOR] = B["c"]
	arr[Mesh.ARRAY_INDEX] = B["idx"]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var xf: Array[Transform3D] = []
	for pc: Vector3 in plots:
		var n := int(side / step)
		for i in n:
			for j in n:
				var x := pc.x - side * 0.5 + (float(i) + 0.5 + _rng.randf_range(-0.3, 0.3)) * step
				var z := pc.z - side * 0.5 + (float(j) + 0.5 + _rng.randf_range(-0.3, 0.3)) * step
				var s := _rng.randf_range(0.8, 1.15)
				xf.append(Transform3D(Basis(Vector3.UP, _rng.randf_range(0, TAU)).scaled(Vector3(s, s, s)), Vector3(x, (pc.y - 0.05) if on_water else (gy(x, z) + 0.02), z)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
	rice += xf.size()
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Crop_" + card_set
	mmi.multimesh = mm
	var mat := SB.leaf_mat(card_set, tint)
	mat.backlight_enabled = false
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mmi


# ------------------------------------------------------------------------------------------------------------------
# The bamboo stand: clumps of tall jade culms, ringed, leaning out, leaf sprays in their upper half

func _bamboo_stand(root: Node3D) -> void:
	var site: Dictionary = L.sites["bamboo"]
	var c2: Vector2 = site["at"]
	var variants: Array = []
	for v in 3:
		variants.append(_bamboo_clump(v))
	var xf_by_v := [[], [], []]
	var n := 46
	for k in n:
		var ang := _rng.randf_range(0, TAU)
		var d := sqrt(_rng.randf()) * 58.0
		var x := c2.x + cos(ang) * d
		var z := c2.y + sin(ang) * d
		if float(L.river_near(x, z)["d"]) < SkLayout.RIVER_HALF_W + 4.0:
			continue
		var y := gy(x, z) - 0.2
		var s := _rng.randf_range(0.8, 1.2)
		(xf_by_v[k % 3] as Array).append(Transform3D(Basis(Vector3.UP, _rng.randf_range(0, TAU)).scaled(Vector3(s, s, s)), Vector3(x, y, z)))
		SB.cyl_collider(body, Vector3(x, y + 4.0, z), 1.0 * s, 8.0)
	for v in 3:
		var vb: Array = variants[v]
		for part in 2:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = vb[part]
			var xs: Array = xf_by_v[v]
			mm.instance_count = xs.size()
			for i in xs.size():
				mm.set_instance_transform(i, xs[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "Bamboo%d_%d" % [v, part]
			mmi.multimesh = mm
			root.add_child(mmi)
			bamboo += xs.size() if part == 0 else 0
	keepouts.append([c2, 64.0])


## One bamboo clump: [culms mesh, leaves mesh].
func _bamboo_clump(v: int) -> Array:
	var culms := MyMesh.buf()
	var rng := RandomNumberGenerator.new()
	rng.seed = 900 + v
	var leaf_at: Array = []
	var nc := 14 + v * 4
	for k in nc:
		var ang := rng.randf_range(0, TAU)
		var d := rng.randf_range(0.0, 1.4)
		var base := Vector3(cos(ang) * d, 0, sin(ang) * d)
		var h := rng.randf_range(10.0, 19.0)
		var lean := Vector3(cos(ang), 0, sin(ang)) * rng.randf_range(0.6, 2.6)
		var pts: Array = []
		var rads: Array = []
		var cols: Array = []
		var segs := 10
		for i in segs + 1:
			var t := float(i) / float(segs)
			pts.append(base + lean * t * t + Vector3(0, h * t, 0))
			rads.append(lerpf(0.11, 0.05, t))
			cols.append(MyMesh.lin("#8fae62").lerp(MyMesh.lin("#b8c47a"), t))
		MyMesh.tube(culms, pts, rads, cols, 7, 1.0, 1.4, 0, 0.0, true)
		# nodes: a ring every segment
		for i in range(1, segs):
			var p: Vector3 = pts[i]
			MyMesh.tube(culms, [p - Vector3(0, 0.03, 0), p + Vector3(0, 0.03, 0)], [float(rads[i]) * 1.18, float(rads[i]) * 1.18],
					[MyMesh.lin("#6f8a48"), MyMesh.lin("#6f8a48")], 7, 1.0, 1.0, 0, 0.0, false)
		for i in range(int(segs * 0.45), segs + 1):
			leaf_at.append(pts[i])
	var leaves := MyMesh.buf()
	var V: PackedVector3Array = leaves["v"]
	var N: PackedVector3Array = leaves["n"]
	var UV: PackedVector2Array = leaves["uv"]
	var C: PackedColorArray = leaves["c"]
	var I: PackedInt32Array = leaves["idx"]
	for p: Vector3 in leaf_at:
		for q in 2:
			var basis := Basis(Vector3.UP, rng.randf_range(0, TAU)) * Basis(Vector3.RIGHT, rng.randf_range(-0.5, 0.9))
			var u := basis.x * 1.3
			var w := basis.z * 1.3
			var c := p + basis.z * 0.9
			var base := V.size()
			var sh := rng.randf_range(0.8, 1.1)
			for qq: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				V.append(c + u * qq.x + w * qq.y)
				N.append((basis.y * 0.5 + Vector3.UP * 0.5).normalized())
				UV.append(Vector2(qq.x * 0.5 + 0.5, qq.y * 0.5 + 0.5))
				C.append(Color(sh, sh, sh))
			I.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
	var culm_mesh := MyMesh.build([[culms, MyMesh.body("bark.bamboo.jade", 0.84)]])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var leaf_mesh := ArrayMesh.new()
	leaf_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	leaf_mesh.surface_set_material(0, SB.leaf_mat("card.bamboo.leaf", Color(0.7, 0.85, 0.5)))
	return [culm_mesh, leaf_mesh]


# ------------------------------------------------------------------------------------------------------------------
# The tribal village: a palisade ring, tall conical lodges round the totem ground and its fire pit, drying racks,
# the long hall

func _tribal_village(root: Node3D) -> void:
	var site: Dictionary = L.sites["tribal"]
	var c2: Vector2 = site["at"]
	var y0: float = site["y"]
	var pr: float = site["pad"]
	var c := Vector3(c2.x, y0, c2.y)
	var wall := MyMesh.buf()
	var thatch := MyMesh.buf()
	var wood := MyMesh.buf()
	var totem := MyMesh.buf()
	var hide := MyMesh.buf()
	# the palisade: sharpened stakes round the pad's rim, a gate facing the river (east)
	var pal_r := pr * 0.88
	var n := int(TAU * pal_r / 0.45)
	var gate_a := 0.0
	for k in n:
		var ang := TAU * float(k) / float(n)
		if absf(wrapf(ang - gate_a, -PI, PI)) * pal_r < 3.5:
			continue
		var p := c + Vector3(cos(ang) * pal_r, 0, sin(ang) * pal_r)
		p.y = gy(p.x, p.z)
		var h := 3.6 + 0.5 * sin(float(k) * 1.7)
		MyMesh.tube(wood, [p + Vector3(0, -0.4, 0), p + Vector3(0, h, 0), p + Vector3(0, h + 0.5, 0)], [0.2, 0.19, 0.02],
				[MyMesh.lin("#7a6650"), MyMesh.lin("#8a7458"), MyMesh.lin("#9a8468")], 6, 1.0, 0.4, 0, 0.0, true)
	for k in 72:
		var a0 := TAU * float(k) / 72.0
		var a1 := TAU * float(k + 1) / 72.0
		if absf(wrapf((a0 + a1) * 0.5 - gate_a, -PI, PI)) * pal_r < 3.5:
			continue
		var p0 := c + Vector3(cos(a0) * pal_r, 0, sin(a0) * pal_r)
		var p1 := c + Vector3(cos(a1) * pal_r, 0, sin(a1) * pal_r)
		p0.y = gy(p0.x, p0.z)
		p1.y = gy(p1.x, p1.z)
		SB.beam_collider(body, p0 + Vector3(0, 1.8, 0), p1 + Vector3(0, 1.8, 0), 0.4, 3.6)
	# the gate posts and lintel
	for s: float in [-1.0, 1.0]:
		var gp := c + Vector3(pal_r, 0, s * 3.5)
		gp.y = gy(gp.x, gp.z)
		SB.beam(totem, gp + Vector3(0, -0.5, 0), gp + Vector3(0, 6.5, 0), 0.6, 0.6, MyMesh.lin("#c8b8a0"))
	var gl := c + Vector3(pal_r, 0, 0)
	gl.y = gy(gl.x, gl.z)
	SB.beam(wood, gl + Vector3(0, 6.0, -4.4), gl + Vector3(0, 6.0, 4.4), 0.5, 0.6, MyMesh.lin("#7a6650"))
	# lodges: two rings round the totem ground
	for ring in 2:
		var rr := 30.0 + float(ring) * 24.0
		var nl := 8 + ring * 5
		for k in nl:
			var ang := TAU * (float(k) + 0.5 * float(ring)) / float(nl)
			if absf(wrapf(ang - gate_a, -PI, PI)) < 0.32:
				continue   # the way in from the gate
			if ring == 1 and absf(wrapf(ang - PI, -PI, PI)) < 0.4:
				continue   # the long hall stands there
			var p := c + Vector3(cos(ang), 0, sin(ang)) * rr
			p.y = gy(p.x, p.z)
			var lr := 3.6 + float(ring) * 0.4 + _rng.randf_range(-0.3, 0.3)
			var door := atan2(c.z - p.z, c.x - p.x)
			_lodge(hide, wood, thatch, p, lr, door)
			_hut_collider(p, lr, 2.0, door)
			huts.append({"at": p, "r": lr, "site": "tribal"})
	# the long hall on the far (west) side
	var hall_c := c + Vector3(-pr * 0.6, 0, 0)
	hall_c.y = gy(hall_c.x, hall_c.z)
	_long_hall(wall, wood, thatch, hall_c, 24.0, 9.0)
	# the totem ground: four carved poles round a fire pit of stones
	for k in 4:
		var ang := TAU * float(k) / 4.0 + PI * 0.25
		var p := c + Vector3(cos(ang), 0, sin(ang)) * 9.0
		p.y = gy(p.x, p.z)
		var pts: Array = []
		var rads: Array = []
		var cols: Array = []
		for i in 7:
			pts.append(p + Vector3(0, -0.5 + float(i) * 1.6, 0))
			rads.append(0.55 - float(i) * 0.03)
			cols.append(MyMesh.lin("#d8c8a8"))
		MyMesh.tube(totem, pts, rads, cols, 16, 2.0, 0.2, 0, 0.0, true)
		# the clan's wings: two boards spread from the pole's top
		var top: Vector3 = pts[pts.size() - 2]
		var side := Vector3(-sin(ang), 0, cos(ang))
		for s: float in [-1.0, 1.0]:
			SB.beam(totem, top, top + side * s * 2.6 + Vector3(0, 0.9, 0), 0.9, 0.12, MyMesh.lin("#c8a878"))
		SB.cyl_collider(body, p + Vector3(0, 4.5, 0), 0.6, 9.0)
	for k in 14:
		var ang := TAU * float(k) / 14.0
		var p := c + Vector3(cos(ang) * 2.2, 0, sin(ang) * 2.2)
		p.y = gy(p.x, p.z)
		SB.box(wood, Transform3D(Basis(Vector3.UP, ang), p + Vector3(0, 0.15, 0)), Vector3(0.6, 0.4, 0.5), MyMesh.lin("#6a6460"))
	# drying racks of hides
	for k in 5:
		var ang := TAU * float(k) / 5.0 + 0.6
		var p := c + Vector3(cos(ang), 0, sin(ang)) * 19.0
		p.y = gy(p.x, p.z)
		var side := Vector3(-sin(ang), 0, cos(ang))
		for s: float in [-1.0, 1.0]:
			SB.beam(wood, p + side * 1.6 * s, p + side * 1.6 * s + Vector3(0, 2.2, 0), 0.12, 0.12, MyMesh.lin("#7a6650"))
		SB.beam(wood, p - side * 1.7 + Vector3(0, 2.1, 0), p + side * 1.7 + Vector3(0, 2.1, 0), 0.1, 0.1, MyMesh.lin("#7a6650"))
		SB.box(hide, Transform3D(Basis(Vector3.UP, -ang + PI * 0.5), p + Vector3(0, 1.4, 0)), Vector3(2.6, 1.3, 0.04), MyMesh.lin("#c8a07a"))
	keepouts.append([c2, pr + 8.0])
	_add_mesh(root, "TribalVillage", [[wall, MyMesh.body("wood.timber", 0.88)], [thatch, MyMesh.body("roof.thatch", 0.92)],
			[wood, MyMesh.body("wood.log.carved", 0.86)], [totem, MyMesh.body("wood.totem.adzed", 0.86)],
			[hide, MyMesh.body("hide.panels.sewn", 0.88, Vector2.ONE, true)]])


## A lodge: a low drum of hide panels on a timber ring, under a tall steep cone of thatch.
func _lodge(hide: Dictionary, wood: Dictionary, thatch: Dictionary, at: Vector3, r: float, door: float) -> void:
	var wh := 2.0
	var n := 10
	for k in n:
		var a0 := TAU * float(k) / float(n)
		var a1 := TAU * float(k + 1) / float(n)
		var mid := (a0 + a1) * 0.5
		var p0 := at + Vector3(cos(a0) * r, 0, sin(a0) * r)
		var p1 := at + Vector3(cos(a1) * r, 0, sin(a1) * r)
		SB.beam(wood, p0 + Vector3(0, -0.2, 0), p0 + Vector3(0, wh, 0), 0.18, 0.18, MyMesh.lin("#7a6650"))
		if absf(wrapf(mid - door, -PI, PI)) < 0.35:
			continue
		SB.box(hide, Transform3D(Basis(Vector3.UP, -mid + PI * 0.5), (p0 + p1) * 0.5 + Vector3(0, wh * 0.5, 0)),
				Vector3(p0.distance_to(p1) + 0.05, wh, 0.06), MyMesh.lin("#c49c74") * (0.9 + 0.1 * sin(float(k) * 2.1)))
	var eave := r + 0.7
	var peak := r * 2.0 + 2.0
	MyMesh.lathe(thatch, [Vector2(eave, -0.3), Vector2(eave * 0.45, peak * 0.6), Vector2(0.12, peak)],
			[MyMesh.lin("#a88a56"), MyMesh.lin("#b89a62"), MyMesh.lin("#9a7e4e")], 24, at + Vector3(0, wh, 0), Vector3.UP, false, false, 3.0, 0.6)
	MyMesh.lathe(thatch, [Vector2(eave, -0.3), Vector2(0.12, 0.5)], [MyMesh.lin("#5a4830"), MyMesh.lin("#4a3c28")], 24,
			at + Vector3(0, wh, 0), Vector3.UP, true, false, 3.0, 0.6)
	# the smoke-hole poles crossing above the peak
	for k in 3:
		var a := TAU * float(k) / 3.0
		SB.beam(wood, at + Vector3(cos(a) * r * 0.3, wh + peak * 0.75, sin(a) * r * 0.3),
				at + Vector3(-cos(a) * 0.5, wh + peak + 1.2, -sin(a) * 0.5), 0.1, 0.1, MyMesh.lin("#7a6650"))


func _hut_collider(c: Vector3, r: float, wh: float, door: float) -> void:
	var n := 10
	for i in n:
		var a0 := TAU * float(i) / float(n)
		var a1 := TAU * float(i + 1) / float(n)
		if absf(wrapf((a0 + a1) * 0.5 - door, -PI, PI)) < 0.35:
			continue
		SB.beam_collider(body, c + Vector3(cos(a0) * r, wh * 0.5, sin(a0) * r), c + Vector3(cos(a1) * r, wh * 0.5, sin(a1) * r), 0.2, wh)


## The long hall: a timber hall `len_m` by `w`, its ridge roof thatched, a door at each end.
func _long_hall(wall: Dictionary, wood: Dictionary, thatch: Dictionary, c: Vector3, len_m: float, w: float) -> void:
	var wh := 3.0
	var hx := w * 0.5
	var hz := len_m * 0.5
	for s: float in [-1.0, 1.0]:
		SB.box(wall, Transform3D(Basis(), c + Vector3(hx * s, wh * 0.5, 0)), Vector3(0.25, wh, len_m), MyMesh.lin("#a88e6c"))
		SB.box_collider(body, Transform3D(Basis(), c + Vector3(hx * s, wh * 0.5, 0)), Vector3(0.25, wh, len_m))
		# end walls with a door gap
		for t: float in [-1.0, 1.0]:
			SB.box(wall, Transform3D(Basis(), c + Vector3(t * (hx * 0.5 + 0.8), wh * 0.5, hz * s)), Vector3(hx - 1.6, wh, 0.25), MyMesh.lin("#a88e6c"))
			SB.box_collider(body, Transform3D(Basis(), c + Vector3(t * (hx * 0.5 + 0.8), wh * 0.5, hz * s)), Vector3(hx - 1.6, wh, 0.25))
	# the roof: two thatched slopes to the ridge, and the gables
	var ridge := wh + w * 0.55
	for s: float in [-1.0, 1.0]:
		var a := c + Vector3(s * (hx + 1.2), wh - 0.4, 0)
		var b := c + Vector3(0, ridge, 0)
		var mid := (a + b) * 0.5
		var d := b - a
		var slope_len := d.length()
		var ang := atan2(d.y, absf(d.x))
		var basis := Basis(Vector3(0, 0, 1), -ang * s)
		SB.box(thatch, Transform3D(basis, mid), Vector3(slope_len, 0.5, len_m + 2.0), MyMesh.lin("#b0945e"), 0.3)
	SB.beam(wood, c + Vector3(0, ridge + 0.2, -hz - 1.2), c + Vector3(0, ridge + 0.2, hz + 1.2), 0.4, 0.4, MyMesh.lin("#6a5640"))
	for s: float in [-1.0, 1.0]:
		SB.beam(wood, c + Vector3(-hx, wh, hz * s), c + Vector3(0, ridge, hz * s), 0.3, 0.3, MyMesh.lin("#7a6650"))
		SB.beam(wood, c + Vector3(hx, wh, hz * s), c + Vector3(0, ridge, hz * s), 0.3, 0.3, MyMesh.lin("#7a6650"))
	huts.append({"at": c, "r": hz, "site": "tribal"})


# ------------------------------------------------------------------------------------------------------------------
# Rocks: noise-displaced lofts, drawn with the ground's own triplanar shader (rock on the faces, grass on the tops)

var _rock_mat: ShaderMaterial
var _rock_n := FastNoiseLite.new()


func _rock_material() -> ShaderMaterial:
	if _rock_mat == null:
		var sk_ground: GDScript = load("res://skyroost/sk_ground.gd")
		_rock_mat = sk_ground.call("make_material")
		_rock_n.seed = 81
		_rock_n.frequency = 0.08
		_rock_n.fractal_octaves = 4
	return _rock_mat


## A rock along pts (bottom to top) with a radius at each, its surface pushed in and out by 3D noise (rough_k of
## the radius) and banded horizontally (strata); written with flat-ish colour (the shader textures it).
func _rock_loft(B: Dictionary, pts: Array, rads: Array, rough_k: float, segs := 20, band_k := 0.12,
		side_ref := Vector3.ZERO) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	var n_r := pts.size()
	for i in n_r:
		var p: Vector3 = pts[i]
		var tan_v: Vector3 = ((pts[mini(i + 1, n_r - 1)] as Vector3) - (pts[maxi(i - 1, 0)] as Vector3)).normalized()
		var fr := MyMesh.frame(tan_v)
		var e1: Vector3 = fr[0]
		var e2: Vector3 = fr[1]
		# a bent loft (the arch) keeps one side direction all along, or its rings twist where the frame's reference flips
		if side_ref != Vector3.ZERO:
			e1 = (side_ref - tan_v * tan_v.dot(side_ref)).normalized()
			e2 = tan_v.cross(e1).normalized()
		for s in segs + 1:
			var a := TAU * float(s) / float(segs)
			var radial := e1 * cos(a) + e2 * sin(a)
			var r: float = rads[i]
			var q := p + radial * r
			var nz := _rock_n.get_noise_3dv(q * 0.6)
			var band := sin(q.y * 1.3 + nz * 2.0) * band_k
			var rr := r * (1.0 + nz * rough_k + band * rough_k)
			V.append(p + radial * maxf(0.05, rr))
			N.append(radial)
			UV.append(Vector2(float(s) / float(segs), float(i)))
			C.append(Color(0, 0, 0, 1))
	var st := segs + 1
	for i in n_r - 1:
		for s in segs:
			var i00 := base + i * st + s
			var i10 := i00 + 1
			var i01 := i00 + st
			var i11 := i01 + 1
			var na := (V[i00] - (pts[i] as Vector3)).normalized()
			MyMesh.tri(B, i00, i10, i11, na)
			MyMesh.tri(B, i00, i11, i01, na)
	# cap the top
	var top: Vector3 = pts[n_r - 1]
	var ci := V.size()
	V.append(top + Vector3(0, float(rads[n_r - 1]) * 0.15, 0))
	N.append(Vector3.UP)
	UV.append(Vector2(0.5, 0.5))
	C.append(Color(0, 0, 0, 1))
	for s in segs:
		MyMesh.tri(B, ci, base + (n_r - 1) * st + s, base + (n_r - 1) * st + s + 1, Vector3.UP)


## Smooth normals for a rock buffer: area-weighted face normals averaged per vertex position.
static func _smooth(B: Dictionary) -> void:
	var V: PackedVector3Array = B["v"]
	var I: PackedInt32Array = B["idx"]
	var acc := {}
	for t in range(0, I.size(), 3):
		var a := V[I[t]]
		var b := V[I[t + 1]]
		var c := V[I[t + 2]]
		var fn := (c - a).cross(b - a)
		for k in 3:
			var key := V[I[t + k]].snapped(Vector3(0.01, 0.01, 0.01))
			acc[key] = (acc.get(key, Vector3.ZERO) as Vector3) + fn
	var N := PackedVector3Array()
	N.resize(V.size())
	for i in V.size():
		var nn: Vector3 = acc.get(V[i].snapped(Vector3(0.01, 0.01, 0.01)), Vector3.UP)
		N[i] = nn.normalized() if nn.length_squared() > 1e-10 else Vector3.UP
	B["n"] = N


func _rock_node(root: Node3D, name_s: String, B: Dictionary) -> void:
	_smooth(B)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = B["v"]
	arr[Mesh.ARRAY_NORMAL] = B["n"]
	arr[Mesh.ARRAY_TEX_UV] = B["uv"]
	arr[Mesh.ARRAY_COLOR] = B["c"]
	arr[Mesh.ARRAY_INDEX] = B["idx"]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.name = name_s
	mi.mesh = m
	mi.material_override = _rock_material()
	root.add_child(mi)
	tris += (B["idx"] as PackedInt32Array).size() / 3
	var cs := CollisionShape3D.new()
	cs.shape = m.create_trimesh_shape()
	body.add_child(cs)


func _rock_garden(root: Node3D) -> void:
	var site: Dictionary = L.sites["rocks"]
	var c2: Vector2 = site["at"]
	_rock_material()
	var B := MyMesh.buf()
	# hoodoos: slender eroded columns with a wider cap stone, in a loose band
	for k in 9:
		var ang := _rng.randf_range(0, TAU)
		var d := _rng.randf_range(40.0, 120.0)
		var x := c2.x + cos(ang) * d
		var z := c2.y + sin(ang) * d
		if float(L.river_near(x, z)["d"]) < 30.0:
			continue
		# not under the arch (it stands at the garden's centre + (40, -70)): its opening is the flyers' way through
		if Vector2(x, z).distance_to(c2 + Vector2(40.0, -70.0)) < 50.0:
			continue
		var y := gy(x, z) - 1.0
		var h := _rng.randf_range(16.0, 34.0)
		var r0 := _rng.randf_range(3.0, 5.0)
		var pts: Array = []
		var rads: Array = []
		for i in 12:
			var t := float(i) / 11.0
			pts.append(Vector3(x, y + h * t, z))
			# thick foot, waisted neck, the cap stone flaring at the top
			var waist := lerpf(1.0, 0.55, smoothstep(0.1, 0.8, t))
			var cap := smoothstep(0.82, 0.9, t) * (1.0 - smoothstep(0.97, 1.0, t)) * 1.1
			rads.append(r0 * (waist + cap))
		_rock_loft(B, pts, rads, 0.22)
		rocks.append({"at": Vector3(x, y, z), "r": r0, "top": y + h, "kind": "hoodoo"})
		keepouts.append([Vector2(x, z), r0 + 4.0])
	# karst spires: tall fluted needles in a cluster
	var kc := Vector2(c2.x - 150.0, c2.y + 40.0)
	for k in 6:
		var x := kc.x + _rng.randf_range(-40.0, 40.0)
		var z := kc.y + _rng.randf_range(-40.0, 40.0)
		var y := gy(x, z) - 1.5
		var h := _rng.randf_range(45.0, 85.0)
		var r0 := _rng.randf_range(7.0, 11.0)
		var pts: Array = []
		var rads: Array = []
		for i in 14:
			var t := float(i) / 13.0
			pts.append(Vector3(x + sin(t * 2.0 + float(k)) * 2.0, y + h * t, z + cos(t * 1.7 + float(k)) * 2.0))
			rads.append(r0 * lerpf(1.0, 0.12, pow(t, 0.9)))
		_rock_loft(B, pts, rads, 0.3, 22, 0.05)
		rocks.append({"at": Vector3(x, y, z), "r": r0, "top": y + h, "kind": "karst"})
		keepouts.append([Vector2(x, z), r0 + 5.0])
	# basalt columns: a cluster of hexagonal prisms stepping up like organ pipes
	var bc := Vector2(c2.x + 140.0, c2.y + 90.0)
	var cols := MyMesh.buf()
	for i in range(-4, 5):
		for j in range(-3, 4):
			var x := bc.x + float(i) * 3.3 + float(j % 2) * 1.65
			var z := bc.y + float(j) * 2.86
			if Vector2(float(i), float(j)).length() > 4.2:
				continue
			var y := gy(x, z) - 1.0
			var h := 6.0 + 18.0 * (1.0 - Vector2(float(i), float(j)).length() / 4.5) + _rng.randf_range(-2.0, 2.0)
			var pts := [Vector3(x, y, z), Vector3(x, y + h, z)]
			var rads := [1.75, 1.7]
			_rock_loft(cols, pts, rads, 0.0, 6, 0.0)
	_rock_node(root, "BasaltColumns", cols)
	rocks.append({"at": Vector3(bc.x, gy(bc.x, bc.y), bc.y), "r": 16.0, "top": gy(bc.x, bc.y) + 24.0, "kind": "basalt"})
	keepouts.append([bc, 20.0])
	# the natural arch: a great rock bow 64 m across and ~64 m high, its two feet planted, wide enough to fly through
	var ac := Vector2(c2.x + 40.0, c2.y - 70.0)
	var axis := Vector3(1, 0, 0.35).normalized()
	var span := 64.0
	var fa := Vector3(ac.x, 0, ac.y) - axis * span * 0.5
	var fb := Vector3(ac.x, 0, ac.y) + axis * span * 0.5
	fa.y = gy(fa.x, fa.z) - 2.0
	fb.y = gy(fb.x, fb.z) - 2.0
	var apts: Array = []
	var arads: Array = []
	var n := 26
	var crown_h := 64.0
	for i in n + 1:
		var t := float(i) / float(n)
		var ang := PI * t
		var p := fa.lerp(fb, t) + Vector3(0, sin(ang) * crown_h, 0)
		# legs thick, the bow thinning to the crown
		apts.append(p)
		arads.append(lerpf(8.0, 4.8, sin(ang)))
	_rock_loft(B, apts, arads, 0.25, 22, 0.1, Vector3(-axis.z, 0, axis.x))
	var crown_y := maxf(fa.y, fb.y) + crown_h
	arch = {"a": fa, "b": fb, "span": span, "crown_y": crown_y, "clear_y": crown_y - 5.0 * 1.25, "axis": axis,
			"centre": Vector3(ac.x, gy(ac.x, ac.y), ac.y)}
	keepouts.append([Vector2(fa.x, fa.z), 14.0])
	keepouts.append([Vector2(fb.x, fb.z), 14.0])
	keepouts.append([ac, 24.0])
	# and no tree under the bow, nor in the run-up either side: the way through stays open for flyers
	for k in 9:
		var along := (float(k) - 4.0) * 8.0
		for side_m: float in [-40.0, -20.0, 0.0, 20.0, 40.0]:
			var p := Vector3(ac.x, 0, ac.y) + axis * along + Vector3(-axis.z, 0, axis.x) * side_m
			keepouts.append([Vector2(p.x, p.z), 12.0])
	# a balanced rock on a low pedestal
	var brc := Vector2(c2.x - 60.0, c2.y + 110.0)
	var by := gy(brc.x, brc.y) - 0.5
	_rock_loft(B, [Vector3(brc.x, by, brc.y), Vector3(brc.x, by + 5.0, brc.y), Vector3(brc.x, by + 8.0, brc.y)], [4.5, 2.2, 1.6], 0.2)
	var bpts: Array = []
	var brads: Array = []
	for i in 9:
		var t := float(i) / 8.0
		bpts.append(Vector3(brc.x + 1.0, by + 7.6 + t * 10.0, brc.y))
		brads.append(maxf(0.5, sin(t * PI) * 7.0))
	_rock_loft(B, bpts, brads, 0.18)
	rocks.append({"at": Vector3(brc.x, by, brc.y), "r": 7.0, "top": by + 17.6, "kind": "balanced"})
	keepouts.append([brc, 10.0])
	_rock_node(root, "RockGarden", B)


# ------------------------------------------------------------------------------------------------------------------
# The spider nest: a gully at the ring's foot strung with silk: sheet webs between dead trees and rocks, cables
# across, egg sacs, cocooned prey; the giant spiders' places (the fauna step puts them there)

func _spider_nest(root: Node3D) -> void:
	var c2: Vector2 = L.sites["spider"]["at"]
	var dead := MyMesh.buf()
	var silk := MyMesh.buf()
	var sacs := MyMesh.buf()
	var anchors: Array = []
	# dead trees: grey snags with a few bare limbs
	for k in 9:
		var ang := TAU * float(k) / 9.0 + _rng.randf_range(-0.2, 0.2)
		var d := _rng.randf_range(14.0, 46.0)
		var x := c2.x + cos(ang) * d
		var z := c2.y + sin(ang) * d
		var y := gy(x, z) - 0.5
		var h := _rng.randf_range(12.0, 22.0)
		var top := Vector3(x + _rng.randf_range(-1.5, 1.5), y + h, z + _rng.randf_range(-1.5, 1.5))
		MyMesh.tube(dead, [Vector3(x, y, z), Vector3(x, y, z).lerp(top, 0.5), top], [0.9, 0.6, 0.15],
				[MyMesh.lin("#8a8278"), MyMesh.lin("#9a9288"), MyMesh.lin("#aaa298")], 9, 1.5, 0.15, 5, 0.06, true)
		SB.cyl_collider(body, Vector3(x, y + h * 0.5, z), 0.8, h)
		anchors.append(top)
		anchors.append(Vector3(x, y, z).lerp(top, 0.6))
		for b in 3:
			var ba := _rng.randf_range(0, TAU)
			var bp := Vector3(x, y, z).lerp(top, _rng.randf_range(0.45, 0.85))
			var be := bp + Vector3(cos(ba) * 4.5, _rng.randf_range(1.0, 3.0), sin(ba) * 4.5)
			MyMesh.tube(dead, [bp, be], [0.22, 0.05], [MyMesh.lin("#9a9288"), MyMesh.lin("#aaa298")], 6, 1.0, 0.3, 0, 0.0, true)
			anchors.append(be)
		keepouts.append([Vector2(x, z), 3.0])
	# orb webs: between pairs of anchors, a wheel of spokes and a spiral of threads in a near-vertical plane, held by
	# guy lines to the anchors; and funnel sheets low between the roots (thin threads, so they read as silk, not cloth)
	var webs := 0
	for k in anchors.size():
		var a: Vector3 = anchors[k]
		var b: Vector3 = anchors[(k * 7 + 3) % anchors.size()]
		var span := a.distance_to(b)
		if span < 6.0 or span > 26.0 or webs >= 12:
			continue
		webs += 1
		var ctr := a.lerp(b, 0.5) - Vector3(0, span * 0.12, 0)
		var ax := (b - a).normalized()
		var up := (Vector3.UP - ax * ax.dot(Vector3.UP)).normalized()
		var R := span * 0.36
		var spokes := 16
		var col := MyMesh.lin("#eeeae0")
		for s in spokes:
			var ang := TAU * float(s) / float(spokes)
			var tip := ctr + (ax * cos(ang) + up * sin(ang)) * R
			MyMesh.tube(silk, [ctr, tip], [0.018, 0.012], [col, col], 3, 1.0, 1.0, 0, 0.0, false)
		var turns := 11
		var prev := Vector3.INF
		for q in turns * spokes + 1:
			var t := float(q) / float(turns * spokes)
			var ang := TAU * float(q) / float(spokes)
			var rr := R * lerpf(0.12, 0.97, t)
			var p := ctr + (ax * cos(ang) + up * sin(ang)) * rr
			if prev != Vector3.INF:
				MyMesh.tube(silk, [prev, p], [0.01, 0.01], [col, col], 3, 1.0, 1.0, 0, 0.0, false)
			prev = p
		# guy lines from the wheel's rim to both anchors and down to the ground
		for e: Vector3 in [a, b]:
			var rim := ctr + (e - ctr).normalized() * R
			MyMesh.tube(silk, [rim, e], [0.02, 0.02], [col, col], 3, 1.0, 1.0, 0, 0.0, false)
		var gnd := ctr - up * R
		var g_pt := Vector3(gnd.x, gy(gnd.x, gnd.z), gnd.z)
		MyMesh.tube(silk, [gnd, g_pt], [0.02, 0.02], [col, col], 3, 1.0, 1.0, 0, 0.0, false)
	# funnel sheets: low tents of silk from a snag's foot out to stakes on the ground (radial threads and rings)
	for k in 5:
		var a: Vector3 = anchors[(k * 3 + 1) % anchors.size()]
		var foot := Vector3(a.x, gy(a.x, a.z) + 1.2, a.z)
		var col := MyMesh.lin("#e4e0d6")
		for s in 10:
			var ang := TAU * float(s) / 10.0
			var rim := foot + Vector3(cos(ang) * 4.0, 0, sin(ang) * 4.0)
			rim.y = gy(rim.x, rim.z) + 0.15
			MyMesh.tube(silk, [foot, foot.lerp(rim, 0.5) - Vector3(0, 0.2, 0), rim], [0.015, 0.012, 0.01], [col, col, col], 3, 1.0, 1.0, 0, 0.0, false)
		for ring in 4:
			var rf := (float(ring) + 1.0) / 5.0
			var prevp := Vector3.INF
			for s in 21:
				var ang := TAU * float(s) / 20.0
				var rim := foot + Vector3(cos(ang) * 4.0, 0, sin(ang) * 4.0)
				rim.y = gy(rim.x, rim.z) + 0.15
				var p := foot.lerp(rim, rf) - Vector3(0, sin(rf * PI) * 0.2, 0)
				if prevp != Vector3.INF:
					MyMesh.tube(silk, [prevp, p], [0.01, 0.01], [col, col], 3, 1.0, 1.0, 0, 0.0, false)
				prevp = p
	# egg sacs and cocooned prey
	for k in 14:
		var ang := _rng.randf_range(0, TAU)
		var d := _rng.randf_range(5.0, 40.0)
		var x := c2.x + cos(ang) * d
		var z := c2.y + sin(ang) * d
		var y := gy(x, z)
		var sz := _rng.randf_range(0.5, 1.4)
		MyMesh.ellipsoid(sacs, Vector3(x, y + sz * 0.8, z), Vector3(sz, sz * 1.3, sz), MyMesh.lin("#ece6d8"), MyMesh.lin("#c8c0b0"), 12, 8)
	for k in 6:
		var a: Vector3 = anchors[(k * 5) % anchors.size()]
		var hang := a - Vector3(0, 3.0, 0)
		MyMesh.tube(sacs, [a, hang], [0.03, 0.03], [MyMesh.lin("#e8e2d4"), MyMesh.lin("#e8e2d4")], 4, 1.0, 1.0, 0, 0.0, false)
		MyMesh.ellipsoid(sacs, hang - Vector3(0, 1.0, 0), Vector3(0.6, 1.1, 0.6), MyMesh.lin("#e0d8c8"), MyMesh.lin("#b8b0a0"), 12, 8)
	_add_mesh(root, "SpiderSnags", [[dead, MyMesh.body("bark.alder.lichen", 0.9)], [sacs, MyMesh.body("cloth.silk.spider", 0.8)]])
	var threads_mesh := MyMesh.build([[silk, MyMesh.body("cloth.silk.spider", 0.8)]])
	var wmi := MeshInstance3D.new()
	wmi.name = "SpiderWebs"
	wmi.mesh = threads_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.93, 0.93, 0.9, 0.75)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.5
	mat.backlight_enabled = true
	mat.backlight = Color(0.5, 0.5, 0.48)
	wmi.material_override = mat
	wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(wmi)
	keepouts.append([c2, 50.0])
	for k in 3:
		var ang := TAU * float(k) / 3.0 + 0.4
		var p := Vector3(c2.x + cos(ang) * 12.0, 0, c2.y + sin(ang) * 12.0)
		p.y = gy(p.x, p.z)
		fauna_spots.append({"kind": "spider", "at": p, "yaw": ang + PI})


# ------------------------------------------------------------------------------------------------------------------
# The bat roost: a cave mouth in the north-east cliff (a rock hood over a dark recess), guano below, bats hanging

func _bat_roost(root: Node3D) -> void:
	var c2: Vector2 = L.sites["bats"]["at"]
	# find the ring's face: step outward from the site until the ground climbs steeper than 50 degrees
	var out2 := Vector2(c2.x, c2.y).normalized()
	var face_dir := -Vector3(out2.x, 0, out2.y)   # the cave looks inward, over the valley
	var side := Vector3(-face_dir.z, 0, face_dir.x)
	var r_face := c2.length()
	var r := c2.length()
	while r < 950.0:
		var p0 := out2 * r
		var p1 := out2 * (r + 6.0)
		if (gy(p1.x, p1.y) - gy(p0.x, p0.y)) / 6.0 > 1.2:
			r_face = r
			break
		r += 3.0
	var m2 := out2 * r_face
	var mouth := Vector3(m2.x, gy(m2.x, m2.y), m2.y)
	bat_mouth = mouth
	var B := MyMesh.buf()
	_rock_material()
	# the hood: an arch of rock standing against the face, its feet sunk 3 m into the ground, 30 m wide, 22 m high
	var hpts: Array = []
	var hrads: Array = []
	for i in 17:
		var t := float(i) / 16.0
		var ang := PI * t
		var q := mouth + side * cos(ang) * 15.0
		var foot_y := gy(q.x, q.z) - 3.0
		hpts.append(Vector3(q.x, lerpf(foot_y, mouth.y, sin(ang)) + sin(ang) * 20.0, q.z) + face_dir * 1.5)
		hrads.append(lerpf(6.5, 4.5, sin(ang)))
	_rock_loft(B, hpts, hrads, 0.25, 18, 0.1, face_dir)
	_rock_node(root, "BatRoostHood", B)
	# the mouth's darkness: a half-disc of near-black inside the hood, just proud of the face (the ground is not cut:
	# from the valley it reads as the cave's depth)
	var dark := MyMesh.buf()
	var V: PackedVector3Array = dark["v"]
	var N: PackedVector3Array = dark["n"]
	var UV: PackedVector2Array = dark["uv"]
	var C: PackedColorArray = dark["c"]
	var ci := V.size()
	var back := mouth + face_dir * 0.6 + Vector3(0, 1.0, 0)
	V.append(back)
	N.append(face_dir)
	UV.append(Vector2(0.5, 0.0))
	C.append(Color(1, 1, 1))
	for i in 17:
		var ang := PI * float(i) / 16.0
		var q := back + side * cos(ang) * 11.0 + Vector3(0, sin(ang) * 15.0, 0)
		q.y = maxf(q.y, gy(q.x, q.z) - 1.0)
		V.append(q)
		N.append(face_dir)
		UV.append(Vector2(float(i) / 16.0, 1.0))
		C.append(Color(1, 1, 1))
	for i in 16:
		MyMesh.tri(dark, ci, ci + 1 + i, ci + 2 + i, face_dir)
	var dmi := _add_mesh(root, "BatRoostDark", [[dark, MyMesh.body("rock.wet.dark", 0.95)]], false)
	var dm := StandardMaterial3D.new()
	dm.albedo_color = Color(0.015, 0.014, 0.012)
	dm.roughness = 1.0
	dmi.material_override = dm
	# guano: a pale stain draped on the ground below the mouth (a grid on the ground's heights, fading at its edge)
	var guano := MyMesh.buf()
	var gc := mouth + face_dir * 10.0
	var gn := 12
	var GV: PackedVector3Array = guano["v"]
	var GN: PackedVector3Array = guano["n"]
	var GU: PackedVector2Array = guano["uv"]
	var GC: PackedColorArray = guano["c"]
	for j in gn + 1:
		for i in gn + 1:
			var u := float(i) / float(gn) * 2.0 - 1.0
			var w := float(j) / float(gn) * 2.0 - 1.0
			var q := gc + side * u * 14.0 + face_dir * w * 9.0
			q.y = gy(q.x, q.z) + 0.06
			GV.append(q)
			GN.append(G.call("normal_at", q.x, q.z))
			GU.append(Vector2(u, w) * 4.0)
			var fade := clampf(1.0 - Vector2(u, w).length(), 0.0, 1.0)
			GC.append(Color(1, 1, 1).lerp(Color(0.55, 0.6, 0.4), 1.0 - fade))
	for j in gn:
		for i in gn:
			var a := j * (gn + 1) + i
			MyMesh.tri(guano, a, a + 1, a + gn + 2, Vector3.UP)
			MyMesh.tri(guano, a, a + gn + 2, a + gn + 1, Vector3.UP)
	_add_mesh(root, "Guano", [[guano, MyMesh.body("wood.guano", 0.95)]], false)
	keepouts.append([Vector2(mouth.x, mouth.z), 34.0])
	keepouts.append([c2, 30.0])
	# the bats hang from the hood's underside (br_nightwing_bat hangs from y = +2.47 m of its rig, lifted 1.45 m)
	for k in 7:
		var t := (float(k) + 1.0) / 8.0
		var p: Vector3 = (hpts[int(t * 16.0)] as Vector3) - Vector3(0, float(hrads[int(t * 16.0)]) * 0.8 + 2.47, 0) - face_dir * 0.5
		fauna_spots.append({"kind": "bat", "at": p, "yaw": atan2(face_dir.x, face_dir.z)})
	fauna_spots.append({"kind": "bat_cave", "at": mouth + Vector3(0, 8.0, 0), "yaw": atan2(face_dir.x, face_dir.z)})


# ------------------------------------------------------------------------------------------------------------------
# The forest: broadleaf trees over the floor (four forms), clear of the river, the sites and the ring's rock

func _forest(root: Node3D) -> void:
	var forms: Array = []
	for v in 4:
		forms.append(_tree_form(v))
	var xf := [[], [], [], []]
	var noise := FastNoiseLite.new()
	noise.seed = 333
	noise.frequency = 1.0 / 180.0
	var tries := 9000
	for k in tries:
		var x := _rng.randf_range(-880.0, 880.0)
		var z := _rng.randf_range(-880.0, 880.0)
		# groves: dense where the noise is high, open meadow where it is low
		if noise.get_noise_2d(x, z) < -0.05:
			continue
		var d := SkLayout.ring_d(x, z)
		if d > 860.0:
			continue
		var gn: Vector3 = G.call("normal_at", x, z)
		if gn.y < 0.82:
			continue
		if float(L.river_near(x, z)["d"]) < SkLayout.RIVER_HALF_W + 9.0:
			continue
		var pp := L.plunge()
		if Vector2(x - pp.x, z - pp.z).length() < 50.0:
			continue
		var blocked := false
		for ko: Array in keepouts:
			if Vector2(x, z).distance_to(ko[0] as Vector2) < float(ko[1]):
				blocked = true
				break
		if blocked:
			continue
		var v := k % 4
		var s := _rng.randf_range(0.75, 1.35) * lerpf(1.0, 0.7, smoothstep(600.0, 860.0, d))
		var y := gy(x, z) - 0.3
		(xf[v] as Array).append(Transform3D(Basis(Vector3.UP, _rng.randf_range(0, TAU)).scaled(Vector3(s, s, s)), Vector3(x, y, z)))
		tree_pts.append(Vector3(x, y, z))
		SB.cyl_collider(body, Vector3(x, y + 3.0 * s, z), 0.55 * s, 6.0 * s)
	for v in 4:
		var f: Array = forms[v]
		var xs: Array = xf[v]
		for part in 2:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = f[part]
			mm.instance_count = xs.size()
			for i in xs.size():
				mm.set_instance_transform(i, xs[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "Forest%d_%d" % [v, part]
			mmi.multimesh = mm
			mmi.visibility_range_end = 2600.0
			root.add_child(mmi)
		trees += xs.size()


## A tree form: [trunk and limbs mesh, canopy mesh]. Four kinds, so the forest is not one tree repeated:
## 0 a spreading umbrella (flat-topped, wide), 1 a round-crowned broadleaf (a dome of clumps), 2 a tall columnar
## emergent (narrow tiers up a straight bole), 3 a multi-stemmed clump (three leaning trunks, a broken crown).
func _tree_form(v: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1200 + v
	var bark := MyMesh.buf()
	var c0 := MyMesh.lin("#6e5e4c")
	var c1 := MyMesh.lin("#86765f")
	var tips: Array = []
	var clump_r := Vector3(2.8, 2.0, 2.8)
	match v:
		0:
			var h := 9.0
			var trunk := [Vector3(0, -0.5, 0), Vector3(0.2, h * 0.45, 0.1), Vector3(-0.1, h * 0.8, 0.2), Vector3(0.1, h, 0)]
			MyMesh.tube(bark, trunk, [0.55, 0.42, 0.3, 0.18], [c0, c0, c1, c1], 10, 2.0, 0.2, 0, 0.0, true)
			for b in 6:
				var ang := TAU * float(b) / 6.0 + rng.randf_range(-0.3, 0.3)
				var start: Vector3 = (trunk[1] as Vector3).lerp(trunk[3], rng.randf_range(0.5, 0.9))
				var end := start + Vector3(cos(ang) * h * 0.55, h * 0.12, sin(ang) * h * 0.55)
				MyMesh.tube(bark, [start, start.lerp(end, 0.5) + Vector3(0, 0.8, 0), end], [0.2, 0.12, 0.05], [c0, c1, c1], 6, 1.0, 0.3, 0, 0.0, true)
				tips.append(end)
			clump_r = Vector3(3.4, 1.3, 3.4)
		1:
			var h := 11.0
			var trunk := [Vector3(0, -0.5, 0), Vector3(-0.2, h * 0.35, 0.1), Vector3(0.1, h * 0.6, -0.1)]
			MyMesh.tube(bark, trunk, [0.7, 0.55, 0.4], [c0, c0, c1], 10, 2.0, 0.2, 0, 0.0, true)
			var fork: Vector3 = trunk[2]
			for b in 5:
				var ang := TAU * float(b) / 5.0 + rng.randf_range(-0.3, 0.3)
				var end := fork + Vector3(cos(ang) * 3.5, rng.randf_range(2.5, 4.5), sin(ang) * 3.5)
				MyMesh.tube(bark, [fork, fork.lerp(end, 0.5) + Vector3(0, 0.4, 0), end], [0.32, 0.2, 0.08], [c0, c1, c1], 7, 1.0, 0.3, 0, 0.0, true)
				tips.append(end)
			# fill the dome
			for q in 6:
				var ang := rng.randf_range(0, TAU)
				tips.append(fork + Vector3(cos(ang) * rng.randf_range(1.0, 3.0), rng.randf_range(4.0, 6.5), sin(ang) * rng.randf_range(1.0, 3.0)))
			clump_r = Vector3(3.0, 2.6, 3.0)
		2:
			var h := 22.0
			var trunk := [Vector3(0, -0.5, 0), Vector3(0.1, h * 0.5, 0.0), Vector3(-0.1, h * 0.85, 0.1), Vector3(0, h, 0)]
			MyMesh.tube(bark, trunk, [0.7, 0.45, 0.28, 0.12], [c0, c0, c1, c1], 10, 2.0, 0.15, 0, 0.0, true)
			for tier in 6:
				var y := lerpf(h * 0.4, h * 0.95, float(tier) / 5.0)
				var reach := lerpf(3.4, 1.4, float(tier) / 5.0)
				for b in 3:
					var ang := TAU * float(b) / 3.0 + float(tier) * 1.1
					var start := Vector3(0, y, 0)
					var end := start + Vector3(cos(ang) * reach, 0.6, sin(ang) * reach)
					MyMesh.tube(bark, [start, end], [0.12, 0.04], [c1, c1], 5, 1.0, 0.3, 0, 0.0, true)
					tips.append(end)
			tips.append(trunk[3])
			clump_r = Vector3(1.9, 1.5, 1.9)
		3:
			for s in 3:
				var ang := TAU * float(s) / 3.0 + rng.randf_range(-0.2, 0.2)
				var lean := Vector3(cos(ang), 0, sin(ang))
				var h := rng.randf_range(8.0, 12.0)
				var top := lean * rng.randf_range(2.0, 3.5) + Vector3(0, h, 0)
				MyMesh.tube(bark, [lean * 0.4 + Vector3(0, -0.5, 0), lean * 0.9 + Vector3(0, h * 0.5, 0), top], [0.4, 0.3, 0.14],
						[c0, c1, c1], 8, 1.5, 0.2, 0, 0.0, true)
				tips.append(top)
				for b in 2:
					var a2 := ang + (float(b) - 0.5) * 1.4
					var end := lean * 0.9 + Vector3(0, h * 0.6, 0) + Vector3(cos(a2) * 3.0, 2.0, sin(a2) * 3.0)
					MyMesh.tube(bark, [lean * 0.9 + Vector3(0, h * 0.55, 0), end], [0.14, 0.05], [c1, c1], 5, 1.0, 0.3, 0, 0.0, true)
					tips.append(end)
			clump_r = Vector3(2.4, 1.8, 2.4)
	var trunk_mesh := MyMesh.build([[bark, MyMesh.body("bark.tualang" if v != 2 else "bark.mossy", 0.9)]])
	# the canopy: a clump at every tip and a few between, merged into one mesh
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV := PackedVector2Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	var tint: Color = [Color(0.62, 0.78, 0.46), Color(0.7, 0.8, 0.42), Color(0.55, 0.72, 0.44), Color(0.68, 0.74, 0.4)][v]
	for t: Vector3 in tips:
		var cm := SB.leaf_clump(12, clump_r, 2.6, rng.randi())
		var arr0 := cm.surface_get_arrays(0)
		var base := V.size()
		for p: Vector3 in arr0[Mesh.ARRAY_VERTEX]:
			V.append(p + t + Vector3(0, 0.8, 0))
		N.append_array(arr0[Mesh.ARRAY_NORMAL])
		UV.append_array(arr0[Mesh.ARRAY_TEX_UV])
		C.append_array(arr0[Mesh.ARRAY_COLOR])
		for i: int in arr0[Mesh.ARRAY_INDEX]:
			I.append(base + i)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var canopy := ArrayMesh.new()
	canopy.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	canopy.surface_set_material(0, SB.leaf_mat("card.broadleaf.cloud" if v % 2 == 0 else "card.broadleaf", tint))
	return [trunk_mesh, canopy]
