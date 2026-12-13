## Loj Twenny: the hold's own stairs (2026-12-13).
## The Ancients left station 3 four stairs between the platforms and the mezzanines: two at z 476-500, and the island's two up
## to the footbridge at 447.5. That left the north end of each mezzanine a long walk from its platform. An n1 Fixer's walk to
## the shop at z 330 was 298 m (90 game minutes at the drawn pace), and n4's walk to the signal box was 336 m. So the hold
## built two steel stairs of its own at the north ends, in two flights with a landing between, painted the hold's red. Each
## lands on the balcony through a cut in the Ancients' rail.
##   splice(hold)              adds the stairs to the hold's records (the nav's nodes and edges, KWALK's floors, the lamps)
##                             before the scene or the sim reads them
##   build(root, station, hold) cuts the rails, then draws the stairs, their supports and their lamps
##   STAIRS, geom(s)           the records and their worked dimensions (the tests read them)
extends RefCounted

const PY := 1.8      # the platforms' walk height
const DK := 7.6      # the mezzanines' deck
const W := 1.4       # the stair's clear width
const RISERS := 31   # 5.8 m by the step rule: 0.187 m risers
const TREAD := 0.28
const LANDING := 1.2 # the half-landing after riser 15
const HEAD := 1.8    # the head landing's depth along z, the rail's cut

## x: the stair's centre line. z0: its foot. way_x: the platform's walk line, split for the foot. mezz_x: the mezzanine's
## walk line. edge_x: the balcony's edge. rail_x: the Ancients' rail on it. Both stairs rise south, toward the homes' sidings.
## The west stair stands east of the road on the west apron (x -29.4 to -22.8), and its head bridges over the road to the
## balcony.
const STAIRS := [
	{"id": "lt.stair.ne", "name": "the hold's stair, north-east", "x": 17.4, "z0": 342.73, "way_x": 18.9, "mezz_x": 21.0,
		"edge_x": 19.5, "rail_x": 19.55},
	{"id": "lt.stair.nw", "name": "the hold's stair, north-west", "x": -21.0, "z0": 342.73, "way_x": -22.65, "mezz_x": -28.2,
		"edge_x": -26.4, "rail_x": -26.45},
]


static func geom(s: Dictionary) -> Dictionary:
	var r := (DK - PY) / float(RISERS)
	var z0 := float(s["z0"])
	var z_land := z0 + 14.0 * TREAD                 # the half-landing's near edge (after 14 treads, riser 15 onto it)
	var z_f2 := z_land + LANDING                    # the second flight's first tread
	var z_head := z_f2 + 15.0 * TREAD               # the head landing's near edge (riser 31 onto it)
	var x := float(s["x"])
	var ex := float(s["edge_x"])
	return {"r": r, "z0": z0, "z_land": z_land, "y_land": PY + 15.0 * r, "z_f2": z_f2, "z_head": z_head,
		"z_head1": z_head + HEAD, "x0": x - W * 0.5, "x1": x + W * 0.5,
		"hx0": minf(x - W * 0.5, ex), "hx1": maxf(x + W * 0.5, ex),
		# the head landing's outer edge (away from the balcony) and the way out from it
		"far": (x - W * 0.5) if ex > x else (x + W * 0.5), "out": -1.0 if ex > x else 1.0}


# ================================================================================================================ records
static func splice(hold: Dictionary) -> void:
	var nav: Dictionary = hold["nav"]
	var nodes: Array = nav["nodes"]
	var edges: Array = nav["edges"]
	var walk: Dictionary = hold.get("walk", {})
	var floors: Array = walk.get("floors", [])
	var lamps: Array = hold.get("lamps", [])
	var by_id := {}
	for n_v: Variant in nodes:
		by_id[str((n_v as Dictionary)["id"])] = n_v
	for s_v: Variant in STAIRS:
		var s: Dictionary = s_v
		var id := str(s["id"])
		if by_id.has(id + ":foot"):
			continue
		var g := geom(s)
		var x := float(s["x"])
		var zf := float(g["z0"]) - 0.6
		var zm := float(g["z_land"]) + LANDING * 0.5
		var zh := (float(g["z_head"]) + float(g["z_head1"])) * 0.5
		var add := func(nid: String, p: Vector3) -> void:
			var n := {"id": nid, "x": p.x, "y": p.y, "z": p.z}
			nodes.append(n)
			by_id[nid] = n
		add.call(id + ":on", Vector3(float(s["way_x"]), PY, zf))
		add.call(id + ":foot", Vector3(x, PY, zf))
		add.call(id + ":mid", Vector3(x, float(g["y_land"]), zm))
		add.call(id + ":head", Vector3(x, DK, zh))
		add.call(id + ":land", Vector3(float(s["mezz_x"]), DK, zh))
		_split(edges, by_id, id + ":on", float(s["way_x"]), PY, zf)
		_split(edges, by_id, id + ":land", float(s["mezz_x"]), DK, zh)
		edges.append({"a": id + ":on", "b": id + ":foot", "kind": "passage"})
		edges.append({"a": id + ":foot", "b": id + ":mid", "kind": "stair"})
		edges.append({"a": id + ":mid", "b": id + ":head", "kind": "stair"})
		edges.append({"a": id + ":head", "b": id + ":land", "kind": "passage"})
		# KWALK's floors: the two flights as strips ([x, z, y] ends), the landings as rects
		var r := float(g["r"])
		floors.append({"kind": "strip", "a": [x, float(g["z0"]), PY], "b": [x, float(g["z_land"]), PY + 14.0 * r], "w": W,
			"name": str(s["name"]) + ", the first flight", "tag": "lt.stair"})
		floors.append({"kind": "rect", "rect": [float(g["x0"]), float(g["x1"]), float(g["z_land"]), float(g["z_f2"])],
			"y": float(g["y_land"]), "name": str(s["name"]) + ", the half-landing", "tag": "lt.stair"})
		floors.append({"kind": "strip", "a": [x, float(g["z_f2"]), float(g["y_land"])], "b": [x, float(g["z_head"]), DK - r], "w": W,
			"name": str(s["name"]) + ", the second flight", "tag": "lt.stair"})
		floors.append({"kind": "rect", "rect": [float(g["hx0"]), float(g["hx1"]), float(g["z_head"]), float(g["z_head1"])],
			"y": DK, "name": str(s["name"]) + ", the head landing", "tag": "lt.stair"})
		# its lamps: green over the half-landing (the Line deck's), red over the head (the quiet deck's)
		lamps.append({"id": "lt.lamp." + id + ".0", "kind": "lamp-green", "x": float(g["x1"]) + 0.15, "y": float(g["y_land"]) + 2.1,
			"z": zm, "deck": 0, "owner": id})
		lamps.append({"id": "lt.lamp." + id + ".1", "kind": "lamp-red", "x": float(g["far"]) + 0.15 * float(g["out"]), "y": DK + 2.3,
			"z": (float(g["z_head"]) + float(g["z_head1"])) * 0.5,
			"deck": 1, "owner": id})
	hold["lamps"] = lamps


## split the walk line's edge (both ends on x, at height y) that passes z, at node nid
static func _split(edges: Array, by_id: Dictionary, nid: String, x: float, y: float, z: float) -> void:
	for i in edges.size():
		var e: Dictionary = edges[i]
		var A: Dictionary = by_id.get(str(e["a"]), {})
		var B: Dictionary = by_id.get(str(e["b"]), {})
		if A.is_empty() or B.is_empty():
			continue
		if absf(float(A["x"]) - x) > 0.01 or absf(float(B["x"]) - x) > 0.01:
			continue
		if absf(float(A["y"]) - y) > 0.01 or absf(float(B["y"]) - y) > 0.01:
			continue
		var za := float(A["z"])
		var zb := float(B["z"])
		if z <= minf(za, zb) or z >= maxf(za, zb):
			continue
		edges[i] = {"a": e["a"], "b": nid, "kind": e["kind"]}
		edges.append({"a": nid, "b": e["b"], "kind": e["kind"]})
		return
	push_error("lt_stairs: no walk line at x %.2f y %.2f passes z %.2f" % [x, y, z])


# ================================================================================================================ drawing
static func build(root: Node3D, station: Node3D, hold: Dictionary) -> Dictionary:
	var st := {"cut_tris": 0, "dropped_tris": 0, "stairs": 0, "tris": 0}
	if station != null:
		for s_v: Variant in STAIRS:
			var s: Dictionary = s_v
			var g := geom(s)
			_cut_rail(station, float(s["rail_x"]), float(g["z_head"]), float(g["z_head1"]), st)
	var mats := _materials(station)
	var node := Node3D.new()
	node.name = "HoldStairs"
	root.add_child(node)
	for s_v: Variant in STAIRS:
		var s: Dictionary = s_v
		var parts := {"tread": SurfaceTool.new(), "paint": SurfaceTool.new(), "rail": SurfaceTool.new(), "glow": SurfaceTool.new()}
		for k: String in parts:
			(parts[k] as SurfaceTool).begin(Mesh.PRIMITIVE_TRIANGLES)
		_draw_stair(s, parts)
		var mesh := ArrayMesh.new()
		for k: String in ["tread", "paint", "rail", "glow"]:
			var stl: SurfaceTool = parts[k]
			stl.generate_tangents()
			var a := stl.commit_to_arrays()
			if (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty():
				continue
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			mesh.surface_set_material(mesh.get_surface_count() - 1, mats[k])
			st["tris"] += (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
		var mi := MeshInstance3D.new()
		mi.name = str(s["id"]).validate_node_name()
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("label", str(s["name"]))
		node.add_child(mi)
		st["stairs"] += 1
	return st


static func _draw_stair(s: Dictionary, P: Dictionary) -> void:
	var g := geom(s)
	var r := float(g["r"])
	var x0 := float(g["x0"])
	var x1 := float(g["x1"])
	var x := float(s["x"])
	var T: SurfaceTool = P["tread"]
	var Pt: SurfaceTool = P["paint"]
	var Rl: SurfaceTool = P["rail"]
	# the treads: plate on the stringers, 4 cm thick, with a 2 cm nosing over the riser below
	var z := float(g["z0"])
	for i in range(1, RISERS):
		var y := PY + float(i) * r
		var d := LANDING if i == 15 else TREAD
		_box(T, Vector3(x0, y - 0.04, z - 0.02), Vector3(x1, y, z + d))
		# the riser plate under each tread's nosing
		_box(T, Vector3(x0 + 0.02, y - r, z - 0.01), Vector3(x1 - 0.02, y - 0.04, z + 0.005))
		z += d
	# the head landing: plate over the stair's head and the bridge to the balcony, on two channel girders under its z edges
	var zh0 := float(g["z_head"])
	var zh1 := float(g["z_head1"])
	var hx0 := float(g["hx0"])
	var hx1 := float(g["hx1"])
	_box(T, Vector3(hx0, DK - 0.05, zh0 - 0.02), Vector3(hx1, DK, zh1))
	_box(T, Vector3(x0 + 0.02, DK - r, zh0 - 0.01), Vector3(x1 - 0.02, DK - 0.05, zh0 + 0.005))
	for zg: float in [zh0 + 0.05, zh1 - 0.17]:
		_box(Pt, Vector3(hx0, DK - 0.33, zg), Vector3(hx1, DK - 0.05, zg + 0.12))
	# the half-landing's frame: a channel round its edge
	var zl0 := float(g["z_land"])
	var zl1 := float(g["z_f2"])
	var yl := float(g["y_land"])
	_box(Pt, Vector3(x0 - 0.02, yl - 0.3, zl1 - 0.1), Vector3(x1 + 0.02, yl - 0.04, zl1))
	# the stringers: two painted channels each flight, 30 cm deep, under the treads' ends
	var flights := [[Vector3(0, PY, float(g["z0"])), Vector3(0, PY + 14.0 * r, zl0)],
		[Vector3(0, yl, zl1), Vector3(0, DK - r, zh0)]]
	for f_v: Variant in flights:
		var f: Array = f_v
		var a: Vector3 = f[0]
		var b: Vector3 = f[1]
		for sx: float in [x0 - 0.04, x1 + 0.04]:
			_slab(Pt, Vector3(sx, a.y - 0.04, a.z - 0.25), Vector3(sx, b.y - 0.04, b.z + 0.1), 0.06, 0.32)
	# the posts: square steel tube from the platform to the landings (two under the half-landing, two under the head landing
	# on the platform side; the balcony carries the head landing's other end)
	var posts: Array = [Vector3(x0 - 0.04, yl - 0.3, zl1 - 0.05), Vector3(x1 + 0.04, yl - 0.3, zl1 - 0.05),
		Vector3(x0 - 0.04, yl - 0.3, zl0 + 0.05), Vector3(x1 + 0.04, yl - 0.3, zl0 + 0.05)]
	var px := float(g["hx0"]) + 0.06 if float(s["edge_x"]) > x else float(g["hx1"]) - 0.06
	posts.append(Vector3(px, DK - 0.33, zh0 + 0.11))
	posts.append(Vector3(px, DK - 0.33, zh1 - 0.11))
	for p_v: Variant in posts:
		var p: Vector3 = p_v
		_box(Pt, Vector3(p.x - 0.06, PY, p.z - 0.06), Vector3(p.x + 0.06, p.y, p.z + 0.06))
		_box(Pt, Vector3(p.x - 0.14, PY, p.z - 0.14), Vector3(p.x + 0.14, PY + 0.02, p.z + 0.14))
	# the rails: a top rail and a knee rail each side, posts every flight end and every 1.2 m along it
	var rh := 1.0
	for f_v: Variant in flights:
		var f: Array = f_v
		var a: Vector3 = f[0]
		var b: Vector3 = f[1]
		for sx: float in [x0 - 0.02, x1 + 0.02]:
			_slab(Rl, Vector3(sx, a.y + rh, a.z), Vector3(sx, b.y + rh, b.z), 0.05, 0.05)
			_slab(Rl, Vector3(sx, a.y + rh * 0.5, a.z), Vector3(sx, b.y + rh * 0.5, b.z), 0.03, 0.03)
			var n := maxi(2, int(ceil((b.z - a.z) / 1.2)))
			for k in n + 1:
				var t := float(k) / float(n)
				var pz := lerpf(a.z, b.z, t)
				var py := lerpf(a.y, b.y, t)
				_box(Rl, Vector3(sx - 0.025, py, pz - 0.025), Vector3(sx + 0.025, py + rh, pz + 0.025))
	# round the half-landing: its open sides and its far edge
	for sx: float in [x0 - 0.02, x1 + 0.02]:
		_box(Rl, Vector3(sx - 0.025, yl + rh - 0.025, zl0), Vector3(sx + 0.025, yl + rh + 0.025, zl1))
		_box(Rl, Vector3(sx - 0.025, yl, zl1 - 0.03), Vector3(sx + 0.025, yl + rh, zl1 + 0.02))
	# round the head landing: its two z edges (the bridge's sides) and the stair's open end, open onto the balcony
	var far := float(g["hx0"]) if float(s["edge_x"]) > x else float(g["hx1"])
	for zr: float in [zh0 + 0.02, zh1 - 0.02]:
		var xa := minf(far, x1 + 0.02) if float(s["edge_x"]) > x else maxf(far, x0 - 0.02)
		var xb := float(s["edge_x"])
		var lo := minf(xa, xb)
		var hi := maxf(xa, xb)
		if zr < zh0 + 0.1:
			# the head's near edge is the stair's arrival: railed only beside the bridge, not over the stair
			lo = x1 + 0.02 if float(s["edge_x"]) > x else lo
			hi = hi if float(s["edge_x"]) > x else x0 - 0.02
		if hi - lo < 0.1:
			continue
		_box(Rl, Vector3(lo, DK + rh - 0.025, zr - 0.025), Vector3(hi, DK + rh + 0.025, zr + 0.025))
		_box(Rl, Vector3(lo, DK + rh * 0.5 - 0.015, zr - 0.015), Vector3(hi, DK + rh * 0.5 + 0.015, zr + 0.015))
		var m := maxi(1, int(ceil((hi - lo) / 1.2)))
		for k in m + 1:
			var px2 := lerpf(lo, hi, float(k) / float(m))
			_box(Rl, Vector3(px2 - 0.025, DK, zr - 0.025), Vector3(px2 + 0.025, DK + rh, zr + 0.025))
	var xe := far
	_box(Rl, Vector3(xe - 0.025, DK + rh - 0.025, zh0), Vector3(xe + 0.025, DK + rh + 0.025, zh1))
	_box(Rl, Vector3(xe - 0.025, DK, (zh0 + zh1) * 0.5 - 0.025), Vector3(xe + 0.025, DK + rh, (zh0 + zh1) * 0.5 + 0.025))
	# the lamps: a steel housing on a bracket and the bulb (its light is the hold's lamp record, lit by the host)
	var G: SurfaceTool = P["glow"]
	var lamp_pts := [Vector3(x1 + 0.15, yl + 2.1, (zl0 + zl1) * 0.5),
		Vector3(float(g["far"]) + 0.15 * float(g["out"]), DK + 2.3, (zh0 + zh1) * 0.5)]
	for i in lamp_pts.size():
		var l: Vector3 = lamp_pts[i]
		_box(Rl, Vector3(l.x - 0.11, l.y + 0.05, l.z - 0.11), Vector3(l.x + 0.11, l.y + 0.35, l.z + 0.11))
		_box(G, Vector3(l.x - 0.07, l.y - 0.08, l.z - 0.07), Vector3(l.x + 0.07, l.y + 0.05, l.z + 0.07))
		# the bracket's post: up from the half-landing's rail, or from the head landing's outer edge
		var base_y := yl + rh if i == 0 else DK
		var bx := x1 + 0.02 if i == 0 else float(g["far"])
		var pz := l.z if i == 0 else l.z + 0.06
		_box(Rl, Vector3(bx - 0.025, base_y, pz - 0.025), Vector3(bx + 0.025, l.y + 0.35, pz + 0.025))
		_box(Rl, Vector3(minf(bx, l.x), l.y + 0.33, l.z - 0.02), Vector3(maxf(bx, l.x), l.y + 0.37, l.z + 0.02))


## an axis-aligned box (faces wound for Godot: clockwise from outside), UVs in metres on each face's plane
static func _box(st: SurfaceTool, mn: Vector3, mx: Vector3) -> void:
	var c := [Vector3(mn.x, mn.y, mn.z), Vector3(mx.x, mn.y, mn.z), Vector3(mx.x, mx.y, mn.z), Vector3(mn.x, mx.y, mn.z),
		Vector3(mn.x, mn.y, mx.z), Vector3(mx.x, mn.y, mx.z), Vector3(mx.x, mx.y, mx.z), Vector3(mn.x, mx.y, mx.z)]
	_hexa(st, c)


## a slab along a sloped line in the yz plane at x: thickness tx across x, depth ty below the line
static func _slab(st: SurfaceTool, a: Vector3, b: Vector3, tx: float, ty: float) -> void:
	var hx := tx * 0.5
	var c := [Vector3(a.x - hx, a.y - ty, a.z), Vector3(a.x + hx, a.y - ty, a.z), Vector3(a.x + hx, a.y, a.z), Vector3(a.x - hx, a.y, a.z),
		Vector3(b.x - hx, b.y - ty, b.z), Vector3(b.x + hx, b.y - ty, b.z), Vector3(b.x + hx, b.y, b.z), Vector3(b.x - hx, b.y, b.z)]
	_hexa(st, c)


## six faces of a hexahedron given as [near 0-3, far 4-7] in matching order
static func _hexa(st: SurfaceTool, c: Array) -> void:
	var ctr := Vector3.ZERO
	for p: Vector3 in c:
		ctr += p
	ctr /= 8.0
	for f: Array in [[0, 1, 2, 3], [5, 4, 7, 6], [4, 0, 3, 7], [1, 5, 6, 2], [3, 2, 6, 7], [4, 5, 1, 0]]:
		_quad(st, c[f[0]], c[f[1]], c[f[2]], c[f[3]], ctr)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, ctr: Vector3) -> void:
	var n := (b - a).cross(c - a)
	if n.length_squared() < 1e-12:
		n = (c - a).cross(d - a)
	if n.length_squared() < 1e-12:
		return
	n = n.normalized()
	var mid := (a + b + c + d) * 0.25
	if n.dot(mid - ctr) < 0.0:
		n = -n
	# UVs on the face's plane: drop its dominant axis
	var an := n.abs()
	var uv := func(p: Vector3) -> Vector2:
		if an.y >= an.x and an.y >= an.z:
			return Vector2(p.x, p.z)
		if an.x >= an.z:
			return Vector2(p.z, p.y)
		return Vector2(p.x, p.y)
	for tri: Array in [[a, b, c], [a, c, d]]:
		var v0: Vector3 = tri[0]
		var v1: Vector3 = tri[1]
		var v2: Vector3 = tri[2]
		if ((v1 - v0).cross(v2 - v0)).length_squared() < 1e-14:
			continue
		# Godot's front faces wind clockwise: ((v1 - v0) x (v2 - v0)) . N < 0
		if ((v1 - v0).cross(v2 - v0)).dot(n) > 0.0:
			var t := v1
			v1 = v2
			v2 = t
		for v: Vector3 in [v0, v1, v2]:
			st.set_normal(n)
			st.set_uv(uv.call(v))
			st.add_vertex(v)


static func _materials(station: Node3D) -> Dictionary:
	var found := {}
	if station != null:
		for mi_v: Node in station.find_children("*", "MeshInstance3D", true, false):
			var mi := mi_v as MeshInstance3D
			if mi.mesh == null:
				continue
			for i in mi.mesh.get_surface_count():
				var m := mi.mesh.surface_get_material(i)
				if m != null and not found.has(m.resource_name):
					found[m.resource_name] = m
	var paint := StandardMaterial3D.new()
	paint.resource_name = "lt:stair-paint"
	paint.albedo_color = Color("8a3e2a").srgb_to_linear()
	paint.roughness = 0.62
	paint.metallic = 0.25
	var plate := StandardMaterial3D.new()
	plate.resource_name = "lt:stair-plate"
	plate.albedo_color = Color("5c5852").srgb_to_linear()
	plate.roughness = 0.5
	plate.metallic = 0.7
	var glow := StandardMaterial3D.new()
	glow.resource_name = "lt:stair-glow"
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color("ffe2b0")
	glow.emission_enabled = true
	glow.emission = Color("ffe2b0")
	glow.emission_energy_multiplier = 0.55
	# the station's own grate and steel, without its vertex colours (this mesh carries none): tinted as the page tints its steel
	var own := func(key: String, tint: Color) -> Material:
		var src := found.get(key) as BaseMaterial3D
		if src == null:
			return plate
		var d := src.duplicate() as BaseMaterial3D
		d.vertex_color_use_as_albedo = false
		d.albedo_color = tint
		return d
	return {"tread": own.call("line:grate", Color(0.16, 0.16, 0.17)), "paint": paint, "rail": own.call("line:metal", Color(0.09, 0.094, 0.106)),
		"glow": glow}


# ================================================================================================================ the rail's cut
## remove the Ancients' balcony rail (its posts, top rail and knee rail: x within 7 cm of rail_x, from the deck to 1.13 m above
## it) between z0 and z1, clipping the long rails at the two planes
static func _cut_rail(station: Node3D, rail_x: float, z0: float, z1: float, st: Dictionary) -> void:
	var g0 := z0 + 0.03
	var g1 := z1 + 0.08
	for mi_v: Node in station.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		var am := mi.mesh as ArrayMesh
		if am == null:
			continue
		var xf := mi.global_transform if mi.is_inside_tree() else _xf_to(mi, station)
		var inv := xf.affine_inverse()
		var changed := false
		var out := ArrayMesh.new()
		var mats: Array = []
		for si in am.get_surface_count():
			var arr := am.surface_get_arrays(si)
			var res := _cut_surface(arr, xf, inv, rail_x, g0, g1, st)
			if not res.is_empty():
				arr = res
				changed = true
			out.add_surface_from_arrays(am.surface_get_primitive_type(si), arr)
			mats.append(am.surface_get_material(si))
		if changed:
			for i in mats.size():
				out.surface_set_material(i, mats[i])
			mi.mesh = out


static func _xf_to(n: Node, top: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	var c := n
	while c != null and c != top:
		if c is Node3D:
			t = (c as Node3D).transform * t
		c = c.get_parent()
	return t


static func _in_band(p: Vector3, rail_x: float) -> bool:
	return absf(p.x - rail_x) <= 0.07 and p.y >= DK - 0.002 and p.y <= DK + 1.13


## the surface's arrays with the rail's triangles cut between g0 and g1 (world z), or [] when it has none there. The kept
## triangles keep their vertices; the clipped pieces' new corners are appended, and the surface comes back indexed.
static func _cut_surface(arr: Array, xf: Transform3D, inv: Transform3D, rail_x: float, g0: float, g1: float, st: Dictionary) -> Array:
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx := PackedInt32Array()
	if arr[Mesh.ARRAY_INDEX] != null and not (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
		idx = arr[Mesh.ARRAY_INDEX]
	else:
		idx.resize(V.size())
		for i in V.size():
			idx[i] = i
	var W := PackedVector3Array()
	W.resize(V.size())
	for i in V.size():
		W[i] = xf * V[i]
	var hit := func(a: int, b: int, c: int) -> bool:
		if not (_in_band(W[a], rail_x) and _in_band(W[b], rail_x) and _in_band(W[c], rail_x)):
			return false
		return maxf(W[a].z, maxf(W[b].z, W[c].z)) > g0 and minf(W[a].z, minf(W[b].z, W[c].z)) < g1
	var any := false
	for t in idx.size() / 3:
		if hit.call(idx[t * 3], idx[t * 3 + 1], idx[t * 3 + 2]):
			any = true
			break
	if not any:
		return []
	for k: int in [Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1]:
		if arr[k] != null:
			push_warning("lt_stairs: a rail surface with extra arrays left uncut")
			return []
	var keys := [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TANGENT, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]
	var corner := func(i: int) -> Dictionary:
		var d := {}
		for k: int in keys:
			if arr[k] == null:
				continue
			if k == Mesh.ARRAY_TANGENT:
				var ta: PackedFloat32Array = arr[k]
				d[k] = Vector4(ta[i * 4], ta[i * 4 + 1], ta[i * 4 + 2], ta[i * 4 + 3])
			elif k == Mesh.ARRAY_VERTEX:
				d[k] = W[i]
			else:
				d[k] = arr[k][i]
		return d
	var out_idx := PackedInt32Array()
	var extra: Array = []
	for t in idx.size() / 3:
		var a := idx[t * 3]
		var b := idx[t * 3 + 1]
		var c := idx[t * 3 + 2]
		if not hit.call(a, b, c):
			out_idx.append_array([a, b, c])
			continue
		st["cut_tris"] += 1
		var poly: Array = [corner.call(a), corner.call(b), corner.call(c)]
		var dropped := true
		for side: int in [-1, 1]:
			var piece := _clip(poly, g0 if side < 0 else g1, side)
			if piece.size() < 3:
				continue
			dropped = false
			var base := V.size() + extra.size()
			extra.append_array(piece)
			for k in range(1, piece.size() - 1):
				out_idx.append_array([base, base + k, base + k + 1])
		if dropped:
			st["dropped_tris"] += 1
	var out := arr.duplicate()
	for k: int in keys:
		if arr[k] == null:
			continue
		var cur: Variant = (arr[k] as Variant).duplicate()
		for d: Dictionary in extra:
			match k:
				Mesh.ARRAY_VERTEX:
					cur.append(inv * (d[k] as Vector3))
				Mesh.ARRAY_NORMAL:
					cur.append((d[k] as Vector3).normalized())
				Mesh.ARRAY_TANGENT:
					var t4: Vector4 = d[k]
					cur.append_array(PackedFloat32Array([t4.x, t4.y, t4.z, t4.w]))
				_:
					cur.append(d[k])
		out[k] = cur
	out[Mesh.ARRAY_INDEX] = out_idx
	return out


## Sutherland-Hodgman against one z plane: side -1 keeps z <= g, side 1 keeps z >= g
static func _clip(poly: Array, g: float, side: int) -> Array:
	var out: Array = []
	var n := poly.size()
	for i in n:
		var P: Dictionary = poly[i]
		var Q: Dictionary = poly[(i + 1) % n]
		var pz: float = (P[Mesh.ARRAY_VERTEX] as Vector3).z
		var qz: float = (Q[Mesh.ARRAY_VERTEX] as Vector3).z
		var pin := (pz - g) * side >= 0.0
		var qin := (qz - g) * side >= 0.0
		if pin:
			out.append(P)
		if pin != qin:
			var t := (g - pz) / (qz - pz)
			var R := {}
			for k: int in P:
				R[k] = lerp(P[k], Q[k], t)
			out.append(R)
	return out
