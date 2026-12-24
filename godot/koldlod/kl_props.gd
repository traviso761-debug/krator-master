extends RefCounted
## Kōlḍ-Lōḍ's native pieces (godot/koldlod.gd): what the Xanadu kit does not hold, drawn here on library PBR
## (core/materials/library, through XaPbrMaterials' world-PBR shader: triplanar in object metres, so any mesh takes it).
##   - tailings and spoil heaps (crushed quartz, the mill's grey sand) and the lode's quartz reef along the outcrop;
##   - snow patches lying in the lee and frost at the adit mouths (meshes draped on the ground);
##   - dung-cake fuel stacks by the bunkhouses and the cookhouses (the only fuel above the tree line);
##   - the stream (a core/water flow ribbon) from its tarn, the tarn (water_still), the ore road and the adits' spur;
##   - the tally house and the searching house (rubble huts, flat earth roofs on timber), the drainage adit's portal.
## Every heap and hut has a volumetric collider (convex or box), never a trimesh.

const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const FLOW_SHADER := preload("res://shaders/water_flow.gdshader")
const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const L := preload("res://koldlod/kl_layout.gd")

const MAT_SPECS := {
	"snow": {"fam": "ground.snow011", "tile": 3.2, "tint": Vector3(0.80, 0.82, 0.86), "ns": 0.9, "macro": 0.05},
	"drift": {"fam": "ground.snow.drift", "tile": 4.0, "tint": Vector3(0.76, 0.78, 0.83), "ns": 0.9, "macro": 0.05},
	"dung": {"fam": "earth.dung.stack", "tile": 1.2, "tint": Vector3(0.86, 0.80, 0.72), "ns": 1.0, "macro": 0.06},
	"tailings": {"fam": "ground.gravel042", "tile": 2.6, "tint": Vector3(0.80, 0.78, 0.74), "ns": 1.0, "macro": 0.08},
	"spoil": {"fam": "rock.basalt.frostshatter", "tile": 3.0, "tint": Vector3(0.62, 0.60, 0.58), "ns": 1.05, "macro": 0.08},
	"gossan": {"fam": "rock.gossan", "tile": 3.0, "tint": Vector3(0.86, 0.74, 0.60), "ns": 1.05, "macro": 0.08},
	"quartz": {"fam": "rock.quartz.vein", "tile": 2.4, "tint": Vector3(0.92, 0.90, 0.86), "ns": 1.0, "macro": 0.06},
	"road": {"fam": "ground.gravel042", "tile": 2.2, "tint": Vector3(0.66, 0.60, 0.52), "ns": 0.9, "macro": 0.10},
	"rubble": {"fam": "ground.rubble.demolition", "tile": 2.4, "tint": Vector3(0.70, 0.66, 0.60), "ns": 1.05, "macro": 0.08},
	"slate": {"fam": "wall.slate.coursed", "tile": 2.4, "tint": Vector3(0.52, 0.52, 0.54), "ns": 1.1, "macro": 0.08},
	"flag": {"fam": "paving.flagstone", "tile": 2.2, "tint": Vector3(0.58, 0.56, 0.52), "ns": 1.0, "macro": 0.08},
	"beam": {"fam": "wood.beam", "tile": 1.8, "tint": Vector3(0.46, 0.32, 0.20), "ns": 1.0, "macro": 0.08},
	"earth": {"fam": "earth.rammed", "tile": 2.4, "tint": Vector3(0.62, 0.52, 0.42), "ns": 1.0, "macro": 0.08},
	"felt": {"fam": "cloth.felt", "tile": 1.4, "tint": Vector3(0.62, 0.52, 0.40), "ns": 0.9, "macro": 0.05},
	"iron": {"fam": "metal.iron.pitted", "tile": 1.2, "tint": Vector3(0.40, 0.38, 0.36), "ns": 1.0, "macro": 0.05, "metal": 0.6},
	"crag": {"fam": "rock.basalt.frostshatter", "tile": 4.5, "tint": Vector3(0.70, 0.67, 0.63), "ns": 1.1, "macro": 0.12},
	"adit_dark": {"fam": "rock.basalt.frostshatter", "tile": 3.0, "tint": Vector3(0.05, 0.05, 0.05), "ns": 0.6, "macro": 0.02},
}

var host: Node3D = null
var lay: Object = null
var mats: Dictionary = {}
var body: StaticBody3D = null
var stats := {"heaps": 0, "snow_patches": 0, "dung_stacks": 0, "huts": 0, "road_m": 0.0, "stream_m": 0.0, "reef_stones": 0, "boulders": 0}
var heaps: Array = []      # [{name, pos, r, h}] for the tests


func _init(p_host: Node3D, p_lay: RefCounted) -> void:
	host = p_host
	lay = p_lay
	var helper: RefCounted = XaPbrMaterials.get_helper()
	for k: String in MAT_SPECS:
		mats[k] = helper.call("_make_library_world_pbr", MAT_SPECS[k])
	body = StaticBody3D.new()
	body.name = "KoldLodColliders"
	(host.get("town_root") as Node3D).add_child(body)


## the drawn ground (the heightfield's bilinear surface and its collider), not the layout's exact function
func _h(x: float, z: float) -> float:
	return float(host.call("height_at", x, z))


## the CLAUDE.md winding rule: outward faces wind clockwise ((v1 - v0) x (v2 - v0)) . n < 0
static func _tri(I: PackedInt32Array, V: PackedVector3Array, a: int, b: int, c: int, n_out: Vector3) -> void:
	if (V[b] - V[a]).cross(V[c] - V[a]).dot(n_out) < 0.0:
		I.append_array([a, b, c])
	else:
		I.append_array([a, c, b])


static func _mesh(V: PackedVector3Array, I: PackedInt32Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v: Vector3 in V:
		st.add_vertex(v)
	for i: int in I:
		st.add_index(i)
	st.generate_normals()
	return st.commit()


func _mi(parent: Node3D, nm: String, mesh: Mesh, mat_key: String, pos: Vector3 = Vector3.ZERO, shadow := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = mesh
	mi.material_override = mats[mat_key]
	mi.position = pos
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _box(parent: Node3D, nm: String, c: Vector3, sz: Vector3, ry: float, mat_key: String, collide := true) -> void:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := _mi(parent, nm, bm, mat_key)
	mi.transform = Transform3D(Basis(Vector3.UP, ry), c)
	if collide:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = sz
		cs.shape = bs
		cs.transform = mi.transform
		body.add_child(cs)


## a heap: a polar mound (rings x segs) whose edge is irregular, sunk 0.4 m into the ground at its rim so it never floats
func heap(parent: Node3D, nm: String, cx: float, cz: float, rx: float, rz: float, h: float, mat_key: String, seed_i: int, ry := 0.0) -> Node3D:
	var rings := 7
	var segs := 20
	var V := PackedVector3Array()
	var I := PackedInt32Array()
	var base := _h(cx, cz)
	var c := cos(ry)
	var s := sin(ry)
	V.append(Vector3(0.0, h, 0.0))
	for r in range(1, rings + 1):
		var t := float(r) / float(rings)
		for k in range(segs):
			var a := TAU * float(k) / float(segs)
			var wob := 0.82 + 0.36 * L.hash01(seed_i * 97 + k, 31)
			var lx := cos(a) * rx * t * (wob if r == rings else lerpf(1.0, wob, t))
			var lz := sin(a) * rz * t * (wob if r == rings else lerpf(1.0, wob, t))
			var wx := cx + lx * c + lz * s
			var wz := cz - lx * s + lz * c
			var y := h * pow(maxf(0.0, 1.0 - t * t), 0.85) * (0.9 + 0.2 * L.hash01(seed_i * 131 + r * 29 + k, 37))
			var g := _h(wx, wz) - base
			if r == rings:
				y = g - 0.4
			else:
				y = maxf(y, g + 0.15 * (1.0 - t))
			V.append(Vector3(lx * c + lz * s, y, -lx * s + lz * c))
	for k in range(segs):
		_tri(I, V, 0, 1 + k, 1 + (k + 1) % segs, Vector3.UP)
	for r in range(1, rings):
		var o0 := 1 + (r - 1) * segs
		var o1 := 1 + r * segs
		for k in range(segs):
			var k1 := (k + 1) % segs
			var mid := (V[o0 + k] + V[o1 + k1]) * 0.5
			var nout := Vector3(mid.x, maxf(0.3, h / maxf(rx, rz)), mid.z).normalized()
			_tri(I, V, o0 + k, o1 + k, o1 + k1, nout)
			_tri(I, V, o0 + k, o1 + k1, o0 + k1, nout)
	var mesh := _mesh(V, I)
	var n := Node3D.new()
	n.name = nm
	n.position = Vector3(cx, base, cz)
	parent.add_child(n)
	_mi(n, "Mesh", mesh, mat_key)
	var cs := CollisionShape3D.new()
	var cvx := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	for v: Vector3 in V:
		pts.append(v)
	cvx.points = pts
	cs.shape = cvx
	cs.position = n.position
	body.add_child(cs)
	stats["heaps"] = int(stats["heaps"]) + 1
	var rim := PackedVector3Array()
	for k in range(segs):
		rim.append(V[V.size() - segs + k])
	heaps.append({"name": nm, "pos": n.position, "r": maxf(rx, rz), "h": h, "rim": rim})
	return n


## a snow patch draped on the ground: a polar grid with an irregular edge, each vertex on the ground + 4 cm
func snow_patch(parent: Node3D, nm: String, cx: float, cz: float, r: float, seed_i: int, mat_key := "snow") -> void:
	var rings := 4
	var segs := 16
	var V := PackedVector3Array()
	var I := PackedInt32Array()
	var base := _h(cx, cz)
	V.append(Vector3(0.0, 0.06, 0.0))
	for ri in range(1, rings + 1):
		var t := float(ri) / float(rings)
		for k in range(segs):
			var a := TAU * float(k) / float(segs)
			# a soft lobed edge: two low harmonics with a seeded phase, no spikes
			var ph := L.hash01(seed_i, 42) * TAU
			var rr := r * t * (0.78 + 0.16 * sin(a * 2.0 + ph) + 0.10 * sin(a * 3.0 + ph * 1.7) + 0.06 * L.hash01(seed_i * 53 + k, 41))
			var x := cos(a) * rr
			var z := sin(a) * rr * 0.7
			V.append(Vector3(x, _h(cx + x, cz + z) - base + (0.05 if ri < rings else 0.01), z))
	for k in range(segs):
		_tri(I, V, 0, 1 + k, 1 + (k + 1) % segs, Vector3.UP)
	for ri in range(1, rings):
		var o0 := 1 + (ri - 1) * segs
		var o1 := 1 + ri * segs
		for k in range(segs):
			var k1 := (k + 1) % segs
			_tri(I, V, o0 + k, o1 + k, o1 + k1, Vector3.UP)
			_tri(I, V, o0 + k, o1 + k1, o0 + k1, Vector3.UP)
	_mi(parent, nm, _mesh(V, I), mat_key, Vector3(cx, base, cz), false)
	stats["snow_patches"] = int(stats["snow_patches"]) + 1


## a dung-cake fuel stack: the cakes laid in a walled stack under a slab of slate
func dung_stack(parent: Node3D, nm: String, x: float, z: float, ry: float, w: float, d: float, h: float) -> void:
	var y := _h(x, z)
	_box(parent, nm, Vector3(x, y + h * 0.5 - 0.05, z), Vector3(w, h, d), ry, "dung")
	_box(parent, nm + "_Cap", Vector3(x, y + h + 0.03, z), Vector3(w + 0.2, 0.08, d + 0.2), ry, "slate", false)
	stats["dung_stacks"] = int(stats["dung_stacks"]) + 1


## a ribbon over a polyline of ground points: each cross-section's 3 points on the ground (+lift), a road or a track
func ground_ribbon(parent: Node3D, nm: String, pts: PackedVector3Array, width: float, mat_key: String, lift := 0.07) -> float:
	var V := PackedVector3Array()
	var I := PackedInt32Array()
	var length := 0.0
	for i in range(pts.size()):
		var p := pts[i]
		var q := pts[mini(i + 1, pts.size() - 1)]
		var o := pts[maxi(i - 1, 0)]
		var dir := Vector2(q.x - o.x, q.z - o.z)
		if dir.length() < 1e-4:
			dir = Vector2(0.0, 1.0)
		dir = dir.normalized()
		var nrm := Vector2(-dir.y, dir.x)
		for s: float in [-1.0, 0.0, 1.0]:
			var x := p.x + nrm.x * width * 0.5 * s
			var z := p.z + nrm.y * width * 0.5 * s
			V.append(Vector3(x, _h(x, z) + lift, z))
		if i > 0:
			length += p.distance_to(pts[i - 1])
	for i in range(pts.size() - 1):
		var a := i * 3
		for j in range(2):
			_tri(I, V, a + j, a + j + 3, a + j + 4, Vector3.UP)
			_tri(I, V, a + j, a + j + 4, a + j + 1, Vector3.UP)
	_mi(parent, nm, _mesh(V, I), mat_key, Vector3.ZERO, false)
	return length


## the stream: a flow ribbon (water_flow.gdshader, its current in CUSTOM0) from the tarn to the north edge. Cold, clear and
## dark: the current runs calm (the shader's rapids threshold not reached) except at the drops (where the bed steps down
## faster than the valley's own grade, the pad edges' weirs) and at riffles every few tens of metres; no white along the
## banks (the bank channel past the edge-foam width)
func stream(parent: Node3D, line: Array, width: float = 5.0) -> float:
	var foam := PackedFloat32Array()
	var widths := PackedFloat32Array()
	var length := 0.0
	for i in range(line.size()):
		var p: Array = line[i]
		var q: Array = line[mini(i + 1, line.size() - 1)]
		var o: Array = line[maxi(i - 1, 0)]
		var run := maxf(Vector2(float(q[0]) - float(o[0]), float(q[1]) - float(o[1])).length(), 1.0)
		var grade := (float(o[2]) - float(q[2])) / run
		if i > 0:
			length += Vector2(float(p[0]) - float(o[0]), float(p[1]) - float(o[1])).length()
		# calm water: under the shader's rapids threshold (0.012)
		var f := 0.004
		# a drop: the bed falling faster than the valley (0.14), foam in proportion
		if grade > 0.2:
			f = clampf(0.03 + (grade - 0.2) * 0.25, 0.03, 0.12)
		# a riffle: one stretch of ~18 m in eight, broken water over the stones
		elif grade > 0.05 and L.hash01(int(length / 18.0), 63) < 0.12:
			f = 0.02 + 0.012 * L.hash01(int(length / 18.0), 64)
		foam.append(f)
		# 0.9-1.15: the ribbon's edges under the banks (the water at the bed + 0.45, the bank there higher)
		widths.append(width * (0.9 + 0.25 * L.hash01(i, 61)))
	# soften each riffle's ends over one point either side (no hard band across the water)
	var soft := foam.duplicate()
	for i in range(1, foam.size() - 1):
		soft[i] = maxf(foam[i], 0.5 * maxf(foam[i - 1], foam[i + 1]))
	flow_ribbon(parent, "MeltStream", line, widths, soft)
	stats["stream_m"] = length
	return length


## a flow ribbon over [x, z, level] points: per point its width and its foam (the shader's slope channel); the dark, clear
## water of a snowmelt stream
func flow_ribbon(parent: Node3D, nm: String, line: Array, widths: PackedFloat32Array, foam: PackedFloat32Array, speed := 1.4) -> MeshInstance3D:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var CU := PackedFloat32Array()
	var I := PackedInt32Array()
	for i in range(line.size()):
		var p: Array = line[i]
		var q: Array = line[mini(i + 1, line.size() - 1)]
		var o: Array = line[maxi(i - 1, 0)]
		var dir := Vector2(float(q[0]) - float(o[0]), float(q[1]) - float(o[1]))
		if dir.length() < 1e-6:
			dir = Vector2(0.0, -1.0)
		dir = dir.normalized()
		var nrm := Vector2(-dir.y, dir.x)
		var w := widths[i]
		for s: float in [-1.0, 1.0]:
			V.append(Vector3(float(p[0]) + nrm.x * w * 0.5 * s, float(p[2]), float(p[1]) + nrm.y * w * 0.5 * s))
			N.append(Vector3.UP)
			# bank 2.0: past the shader's edge-foam width (1.6), so the banks run clear, not white
			CU.append_array([dir.x * speed, dir.y * speed, foam[i], 2.0])
	for i in range(line.size() - 1):
		var a := i * 2
		I.append_array([a, a + 2, a + 1, a + 1, a + 2, a + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_CUSTOM0] = CU
	arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var mat := ShaderMaterial.new()
	mat.shader = FLOW_SHADER
	# glacial-clear and cold: a dark blue-green body, the bed seen only where it is shallow
	mat.set_shader_parameter("shallow", Vector3(0.030, 0.062, 0.070))
	mat.set_shader_parameter("deep", Vector3(0.004, 0.016, 0.024))
	# a little rough and not metallic: at a grazing view it takes the sky's mean (dark blue), not the pale haze line
	mat.set_shader_parameter("roughness", 0.2)
	mat.set_shader_parameter("metal", 0.0)
	# opaque: the body's own dark colour, not the pale ground behind it refracted through a few decimetres (and the same on
	# every renderer: the screen and depth reads differ between Forward+ and the compatibility renderer)
	mat.set_shader_parameter("transparent", false)
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = m
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## the stamp mill's launder (kl_layout.launder_line): a plank trough on trestles from the intake on the stream to the kit's
## flume over the wheel, the water running in it; the headgate at the intake. Returns its record for the tests
func launder(parent: Node3D, water_parent: Node3D, line: Array) -> Dictionary:
	var root := Node3D.new()
	root.name = "MillLaunder"
	parent.add_child(root)
	var inner := 0.74
	var wall := 0.08
	var side_h := 0.4
	var trestles: Array = []
	var floor_t := 0.12
	for i in range(line.size() - 1):
		var a: Array = line[i]
		var b: Array = line[i + 1]
		var pa := Vector3(float(a[0]), float(a[2]), float(a[1]))
		var pb := Vector3(float(b[0]), float(b[2]), float(b[1]))
		var mid := (pa + pb) * 0.5
		var dv := Vector2(pb.x - pa.x, pb.z - pa.z)
		var ln := dv.length() + 0.08
		var ry := atan2(dv.x, dv.y)
		# the water's surface 0.2 over the trough's floor; the floor's top at level - 0.2
		var fy := mid.y - 0.2
		_box(root, "Floor%d" % i, Vector3(mid.x, fy - floor_t * 0.5, mid.z), Vector3(inner + 2.0 * wall, floor_t, ln), ry, "beam", false)
		var b_ := Basis(Vector3.UP, ry)
		for s: float in [-1.0, 1.0]:
			_box(root, "Side%d_%d" % [i, int(s)], Vector3(mid.x, fy + side_h * 0.5, mid.z) + b_ * Vector3(s * (inner * 0.5 + wall * 0.5), 0.0, 0.0),
				Vector3(wall, side_h, ln), ry, "beam", false)
		# a trestle at each point (two posts and a cap across under the floor, a tie halfway on a tall one)
		var bottom := fy - floor_t
		for s: float in [-1.0, 1.0]:
			var pp := Vector3(pa.x, 0.0, pa.z) + Basis(Vector3.UP, ry) * Vector3(s * 0.42, 0.0, 0.0)
			var g := _h(pp.x, pp.z)
			if bottom - g < 0.15:
				continue
			var ph := bottom - g + 0.3
			_box(root, "Post%d_%d" % [i, int(s)], Vector3(pp.x, g - 0.3 + ph * 0.5, pp.z), Vector3(0.16, ph, 0.16), 0.0, "beam")
			trestles.append(Vector3(pp.x, g, pp.z))
		var gc := _h(pa.x, pa.z)
		if bottom - gc > 0.15:
			_box(root, "Cap%d" % i, Vector3(pa.x, bottom - 0.07, pa.z), Vector3(1.1, 0.14, 0.16), ry, "beam", false)
			# a tall bent: ties across at its thirds and a diagonal brace between them, so it reads as a trestle, not a fence
			if bottom - gc > 3.0:
				var bb := Basis(Vector3.UP, ry)
				var lo := gc + (bottom - gc) / 3.0
				var hi := gc + (bottom - gc) * 2.0 / 3.0
				for k: int in [0, 1]:
					_box(root, "Tie%d_%d" % [i, k], Vector3(pa.x, [lo, hi][k], pa.z), Vector3(1.0, 0.12, 0.1), ry, "beam", false)
				var a0 := Vector3(pa.x, gc + 0.1, pa.z) + bb * Vector3(-0.42, 0.0, 0.0)
				var a1 := Vector3(pa.x, bottom - 0.2, pa.z) + bb * Vector3(0.42, 0.0, 0.0)
				_strut(root, "Brace%d" % i, a0 + bb * Vector3(0.0, 0.0, 0.1), a1 + bb * Vector3(0.0, 0.0, 0.1), 0.1)
	# the water in the trough: fast, smooth, a little broken where it starts at the gate
	var widths := PackedFloat32Array()
	var foam := PackedFloat32Array()
	for i in range(line.size()):
		widths.append(inner - 0.02)
		foam.append(0.05 if i < 2 else 0.006)
	flow_ribbon(water_parent, "LaunderWater", line, widths, foam, 2.2)
	# the headgate at the intake: two posts on the bank and the gate board across the trough's mouth
	var h0: Array = line[0]
	var h1: Array = line[1]
	var gd := Vector2(float(h1[0]) - float(h0[0]), float(h1[1]) - float(h0[1])).normalized()
	var gry := atan2(gd.x, gd.y)
	var gp := Vector3(float(h0[0]), 0.0, float(h0[1]))
	var gg := _h(gp.x, gp.z)
	for s: float in [-1.0, 1.0]:
		var pp := gp + Basis(Vector3.UP, gry) * Vector3(s * 0.62, 0.0, 0.0)
		var top := float(h0[2]) + 0.9
		var g := _h(pp.x, pp.z)
		_box(root, "GatePost%d" % int(s), Vector3(pp.x, (top + g - 0.4) * 0.5, pp.z), Vector3(0.2, top - g + 0.4, 0.2), gry, "beam")
	_box(root, "GateBoard", Vector3(gp.x, float(h0[2]) + 0.35, gp.z), Vector3(1.1, 0.5, 0.06), gry, "beam", false)
	_box(root, "GateBeam", Vector3(gp.x, float(h0[2]) + 0.95, gp.z), Vector3(1.5, 0.16, 0.18), gry, "beam", false)
	return {"root": root, "trestles": trestles, "intake_ground": gg}


## a strut between two points (a square timber, no collider)
func _strut(parent: Node3D, nm: String, a: Vector3, b: Vector3, t: float) -> void:
	var bm := BoxMesh.new()
	bm.size = Vector3(t, t, a.distance_to(b))
	var mi := _mi(parent, nm, bm, "beam")
	var up := Vector3.UP if absf((b - a).normalized().dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	mi.transform = Transform3D(Basis.looking_at(b - a, up), (a + b) * 0.5)


## the mill's tail race: water at the drawn ground (never over it), falling only, down into the stream
func tailrace(water_parent: Node3D, line: Array) -> Array:
	var out: Array = []
	var prev := INF
	for p_v: Variant in line:
		var p: Array = (p_v as Array).duplicate()
		var g := _h(float(p[0]), float(p[1]))
		p[2] = minf(minf(float(p[2]), g + 0.07), prev - 0.005)
		prev = float(p[2])
		out.append(p)
	var widths := PackedFloat32Array()
	var foam := PackedFloat32Array()
	for i in range(out.size()):
		widths.append(1.1 if i < 5 else 1.4)
		# broken water only where it drops down the stream's bank
		foam.append(0.09 if i >= out.size() - 3 else 0.02)
	flow_ribbon(water_parent, "TailRace", out, widths, foam, 1.6)
	return out


func tarn(parent: Node3D, c: Vector2, r: float, level: float) -> MeshInstance3D:
	# the water reaches its bank all round (2026-12-14: a disc of r stopped 1.4 m deep, short of the bowl's rim, leaving a dry
	# ring under the level): each of the rays runs out from r * 0.6 to where the ground comes up through the level, and on
	# 1.5 m under the bank so the shore's foam and the soft contact meet the drawn ground; r where the ground never does
	const RAYS := 96
	const RINGS := 6
	var reach := PackedFloat32Array()
	for k in range(RAYS):
		var a := TAU * float(k) / float(RAYS)
		var d := Vector2(cos(a), sin(a))
		var rr := r
		var t := r * 0.6
		while t < r * 2.2:
			if _h(c.x + d.x * t, c.y + d.y * t) >= level + 0.02:
				rr = t + 1.5
				break
			t += 0.5
		reach.append(rr)
	var V := PackedVector3Array([Vector3.ZERO])
	var N := PackedVector3Array([Vector3.UP])
	var I := PackedInt32Array()
	for ring in range(1, RINGS + 1):
		var f := float(ring) / float(RINGS)
		for k in range(RAYS):
			var a := TAU * float(k) / float(RAYS)
			V.append(Vector3(cos(a), 0.0, sin(a)) * reach[k] * f)
			N.append(Vector3.UP)
	for k in range(RAYS):
		var k1 := (k + 1) % RAYS
		_tri(I, V, 0, 1 + k, 1 + k1, Vector3.UP)
		for ring in range(1, RINGS):
			var a0 := 1 + (ring - 1) * RAYS
			var b0 := 1 + ring * RAYS
			_tri(I, V, a0 + k, b0 + k, b0 + k1, Vector3.UP)
			_tri(I, V, a0 + k, b0 + k1, a0 + k1, Vector3.UP)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_INDEX] = I
	var cm := ArrayMesh.new()
	cm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var wmat := ShaderMaterial.new()
	wmat.shader = STILL_SHADER
	wmat.set_shader_parameter("colour", Vector3(0.02, 0.07, 0.10))
	wmat.set_shader_parameter("roughness", 0.06)
	KWaterBake.shore_material(wmat)   # the shore (krator/water_bake.gd; --no-water-shore off)
	var mi := MeshInstance3D.new()
	mi.name = "Tarn"
	mi.mesh = cm
	mi.material_override = wmat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(c.x, level, c.y)
	parent.add_child(mi)
	return mi


## a rubble hut: walls of rubble on a flagstone floor, the door in the front (+z local), a flat earth roof on timber;
## inner clear height 2.5 m, the door 1.1 x 2.15 m. Returns its floor's level and its frame
func hut(parent: Node3D, nm: String, x: float, z: float, ry: float, w: float, d: float) -> Dictionary:
	var root := Node3D.new()
	root.name = nm
	parent.add_child(root)
	var y := _h(x, z)
	var b := Basis(Vector3.UP, ry)
	var at := func(lx: float, ly: float, lz: float) -> Vector3: return Vector3(x, y, z) + b * Vector3(lx, ly, lz)
	var t := 0.5
	var hh := 2.6
	var door_w := 1.1
	var door_h := 2.15
	# the floor: a flagstone slab whose top is 0.12 over the pad (a step at the door), sunk 0.4
	_box(root, "Floor", at.call(0.0, -0.14, 0.0), Vector3(w, 0.52, d), ry, "flag")
	# the back and the sides (the sides trimmed by the back and front walls' thickness: no corner overlap)
	_box(root, "WallBack", at.call(0.0, hh * 0.5 + 0.12, -d * 0.5 + t * 0.5), Vector3(w, hh, t), ry, "rubble")
	for s: float in [-1.0, 1.0]:
		_box(root, "WallSide%d" % int(s), at.call(s * (w * 0.5 - t * 0.5), hh * 0.5 + 0.12, 0.0), Vector3(t, hh, d - 2.0 * t), ry, "rubble")
	# the front, either side of the door, and the lintel's wall above it
	var side_w := (w - door_w) * 0.5
	for s: float in [-1.0, 1.0]:
		_box(root, "WallFront%d" % int(s), at.call(s * (door_w * 0.5 + side_w * 0.5), hh * 0.5 + 0.12, d * 0.5 - t * 0.5), Vector3(side_w, hh, t), ry, "rubble")
	_box(root, "Lintel", at.call(0.0, 0.12 + door_h + 0.06, d * 0.5 - t * 0.5 + 0.02), Vector3(door_w + 0.5, 0.14, t + 0.06), ry, "beam")
	_box(root, "OverDoor", at.call(0.0, 0.12 + door_h + 0.13 + (hh - door_h - 0.13) * 0.5, d * 0.5 - t * 0.5), Vector3(door_w, hh - door_h - 0.13, t), ry, "rubble", false)
	# the roof: beams across, a mat of brush (felt) and the earth on it, a low parapet
	var n_beams := int(ceil(w / 0.9))
	for k in range(n_beams):
		var bx := -w * 0.5 + 0.35 + float(k) * (w - 0.7) / float(maxi(1, n_beams - 1))
		_box(root, "Beam%d" % k, at.call(bx, 0.12 + hh + 0.09, 0.0), Vector3(0.18, 0.18, d + 0.3), ry, "beam", false)
	_box(root, "RoofEarth", at.call(0.0, 0.12 + hh + 0.18 + 0.14, 0.0), Vector3(w + 0.3, 0.28, d + 0.4), ry, "earth")
	stats["huts"] = int(stats["huts"]) + 1
	return {"root": root, "floor_y": y + 0.12, "basis": b, "origin": Vector3(x, y, z), "w": w, "d": d}


## the drainage adit's portal in the outcrop: a rock mass against the scarp, the black mouth, three timber sets, the lagging
func drain_adit(parent: Node3D, x: float, z_face: float) -> Vector3:
	var root := Node3D.new()
	root.name = "DrainageAdit"
	parent.add_child(root)
	var y := _h(x, z_face - 4.0)
	# the rock the mouth is cut in, its foot below the ground, its back into the scarp
	heap(root, "PortalRock_W", x - 6.5, z_face + 1.0, 5.5, 6.0, 7.5, "spoil", 701)
	heap(root, "PortalRock_E", x + 6.5, z_face + 1.0, 5.5, 6.0, 7.0, "spoil", 702)
	_box(root, "PortalHead", Vector3(x, y + 4.6, z_face + 1.4), Vector3(7.5, 3.4, 5.0), 0.0, "spoil")
	_box(root, "Mouth", Vector3(x, y + 1.25, z_face + 0.6), Vector3(2.2, 2.5, 3.0), 0.0, "adit_dark", false)
	for k in range(3):
		var zz := z_face - 0.9 - float(k) * 1.2
		for s: float in [-1.0, 1.0]:
			_box(root, "SetPost%d_%d" % [k, int(s)], Vector3(x + s * 1.25, y + 1.3, zz), Vector3(0.26, 2.6, 0.26), 0.0, "beam")
		_box(root, "SetCap%d" % k, Vector3(x, y + 2.75, zz), Vector3(2.9, 0.3, 0.3), 0.0, "beam", false)
	_box(root, "Lagging", Vector3(x, y + 2.95, z_face - 2.1), Vector3(3.0, 0.1, 3.0), 0.0, "beam", false)
	# frost on the mouth's sill and the timber
	snow_patch(root, "MouthFrost", x, z_face - 3.0, 2.6, 703, "drift")
	return Vector3(x, y, z_face - 4.0)


## bare rock where the ground is steep: the heightfield's own cells (the same vertices and triangulation as
## xa_scene_base's terrain mesh) where the slope passes `min_slope`, drawn 6 cm over it in frost-shattered rock, so the
## outcrop's face and the walls' crags read as rock rather than a stretched ground layer
func crag_overlay(parent: Node3D, min_slope: float = 0.62) -> int:
	# a pad's low cut banks stay ground (a short bank of earth, not a slab of rock beside a house); a bank cut into the scarp
	# (behind the mine heads, steeper than pad_bank_slope) is rock
	var pad_list: Array = (lay.get("pads") as Array) if lay != null else []
	# the fine patch's cells draw their own rock (koldlod/kl_fine_ground.gd)
	var fine: Object = host.get("fine")
	var hg: PackedFloat32Array = host.get("_h_grid")
	var gn := int(host.get("grid_n"))
	var cell := float(host.get("grid_cell"))
	var half := float(host.get("grid_half"))
	var V := PackedVector3Array()
	var I := PackedInt32Array()
	var idx := {}
	var cells := 0
	var vid := func(i: int, j: int) -> int:
		var k := j * gn + i
		if idx.has(k):
			return int(idx[k])
		V.append(Vector3(-half + float(i) * cell, hg[k] + 0.06, -half + float(j) * cell))
		idx[k] = V.size() - 1
		return V.size() - 1
	for j in range(gn - 1):
		for i in range(gn - 1):
			var a := hg[j * gn + i]
			var b := hg[j * gn + i + 1]
			var c := hg[(j + 1) * gn + i]
			var d := hg[(j + 1) * gn + i + 1]
			var sl := maxf(absf(b - a), absf(d - c)) / cell + maxf(absf(c - a), absf(d - b)) / cell
			if sl < min_slope:
				continue
			if fine != null and bool(fine.call("in_patch", i, j)):
				continue
			var cx := -half + (float(i) + 0.5) * cell
			var cz := -half + (float(j) + 0.5) * cell
			var near_pad := false
			for p_v: Variant in (pad_list if sl < 1.3 else []):
				for o: Vector2 in [Vector2.ZERO, Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(-0.5, 0.5), Vector2(0.5, 0.5)]:
					if L.pad_weight(p_v as Dictionary, cx + o.x * cell, cz + o.y * cell) > 0.0:
						near_pad = true
						break
				if near_pad:
					break
			if near_pad:
				continue
			var va: int = vid.call(i, j)
			var vb: int = vid.call(i + 1, j)
			var vc: int = vid.call(i, j + 1)
			var vd: int = vid.call(i + 1, j + 1)
			_tri(I, V, va, vb, vc, Vector3.UP)
			_tri(I, V, vb, vd, vc, Vector3.UP)
			cells += 1
	if cells == 0:
		return 0
	var mi := _mi(parent, "CragRock", _mesh(V, I), "crag")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return cells


## the valley past the walked heightfield, to 5 km: a coarse ring of the same ground (64 m cells, no collider) so the view down
## the valley and over the walls ends in mountains, not in the sky's haze; steep cells in the crag's rock, the rest in the
## terrain's own material. Its inner edge sits a few metres under the heightfield's rim (no crack where the two meet)
func far_ring(parent: Node3D, ground_mat: Material, reach: float = 5120.0, cell: float = 64.0, min_slope: float = 0.62) -> int:
	var half := float(host.get("grid_half"))
	var n := int(round(reach / cell))
	var hcache := {}
	var hv := func(i: int, j: int) -> Vector3:
		var k := Vector2i(i, j)
		if not hcache.has(k):
			var x := float(i) * cell
			var z := float(j) * cell
			var y: float = lay.call("height", x, z)
			if absf(x) <= half + 0.5 and absf(z) <= half + 0.5:
				y -= 3.0
			# the ranges round the valley's mouth: past ~2 km the ground climbs to a ridge line, so the horizon is mountains
			var r := maxf(absf(x), absf(z))
			y += pow(smoothstep(1900.0, reach, r), 1.4) * (900.0 + 700.0 * L.vnoise(x / 900.0, z / 900.0, 31))
			hcache[k] = Vector3(x, y, z)
		return hcache[k]
	var st_g := SurfaceTool.new()
	var st_r := SurfaceTool.new()
	st_g.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_g.set_color(Color(0.0, 0.0, 0.0, 1.0))
	var cells := 0
	for j in range(-n, n):
		for i in range(-n, n):
			var x0 := float(i) * cell
			var z0 := float(j) * cell
			if x0 >= -half - 0.5 and x0 + cell <= half + 0.5 and z0 >= -half - 0.5 and z0 + cell <= half + 0.5:
				continue
			var a: Vector3 = hv.call(i, j)
			var b: Vector3 = hv.call(i + 1, j)
			var c: Vector3 = hv.call(i, j + 1)
			var d: Vector3 = hv.call(i + 1, j + 1)
			var sl := maxf(absf(b.y - a.y), absf(d.y - c.y)) / cell + maxf(absf(c.y - a.y), absf(d.y - b.y)) / cell
			var st: SurfaceTool = st_r if sl >= min_slope else st_g
			# clockwise seen from above (Godot's front faces): a, b, c and b, d, c with +x then +z
			for v: Vector3 in [a, b, c, b, d, c]:
				st.add_vertex(v)
			cells += 1
	var mesh := ArrayMesh.new()
	for pair: Array in [[st_g, ground_mat], [st_r, mats["crag"]]]:
		var st: SurfaceTool = pair[0]
		st.generate_normals()
		st.commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, pair[1])
	var mi := MeshInstance3D.new()
	mi.name = "FarValley"
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return cells
