## A RIVER'S CURRENT AND WHITE WATER, BAKED, AND A LAKE'S SHORE: the one place every Godot scene takes them from (the owner,
## 2026-12-14: roll the open world's water out to every scene that draws rivers or lakes; first built in es_ground._ribbon for
## Greater Xanadu, after Waterways, godotengine.org asset 805: its flow and foam maps baked from the river's curve and what stands
## in the water).
##
## THE BAKE (water_flow.gdshader use_bake): per ribbon vertex the current (CUSTOM0.xy) and CUSTOM1 = (keep, foam, speed, 0).
##   - the current: a row's speed, fastest mid-channel (x 1 - 0.55 u^2 across), turned aside round ground that stands over the
##     channel's floor (down its fall line) and slowed there;
##   - the white water: bars and rocks standing over the floor near the surface (only where a ground sampler is given), fast
##     water (3.2..7 m/s), and what the caller adds for the reach (a channel narrowing, a steep reach: `extra`).
##   es_ground._ribbon (Greater Xanadu, the Eastern Highlands, Esper) bakes as it builds; bake_flow_mesh bakes a ribbon already
##   built (core/export's, krator/water_import.gd, after a host has conformed it to its ground; the stations' own).
## THE SHORE (water_still.gdshader shore): the bed refracted through the shallows, a broken foam line, the contact softened.
##   shore_still turns it on where a still surface lies on ground (a lake, a tarn, a pond), not on a basin in the air (a
##   fountain, a trough, a thermal pool keeps its own look).
## A/B: --no-water-bake and --no-water-shore turn each off everywhere they are taken from here.
class_name KWaterBake
extends RefCounted

const BASE_SPEED := 1.2     # m/s, a river's current at flow 1 on the flat


static func on() -> bool:
	return not OS.get_cmdline_user_args().has("--no-water-bake")


static func shore_on() -> bool:
	return not OS.get_cmdline_user_args().has("--no-water-shore")


## a row's current: `base` m/s faster down a slope (x 1 + 3 slope)
static func row_speed(base: float, slope: float) -> float:
	return base * (1.0 + 3.0 * slope)


## one ribbon vertex: Vector4(vx, vz, foam, speed). `dir` the row's downstream direction, `row_v` its speed, `u_s` -1..1
## across, `bank_d` metres in from the bank (<= 0 on the margin), `surf_y` the water's surface, `hg` the ground under the
## vertex and `floor_y` the row's channel floor (the lowest ground under its water; INF without a ground), `ground` (x, z) ->
## height for the fall line, `extra` white water the caller adds (a narrowing, a steep reach)
static func vertex(dir: Vector2, row_v: float, u_s: float, bank_d: float, surf_y: float, hg: float, floor_y: float,
		ground: Callable, x: float, z: float, extra := 0.0) -> Vector4:
	var vs := row_v * (1.0 - 0.55 * u_s * u_s)
	var vdir := dir
	var foam := 0.0
	if bank_d > 0.0:
		if floor_y < INF and ground.is_valid():
			# what stands over the floor breaks the surface; a flat (carved) bed runs clear. (Not the water's depth: a ribbon
			# rides a hand's breadth over its bed everywhere, so depth alone would whiten every river.) Near the surface only:
			# a lip far under the water, a lake's outlet over its own deep floor, runs smooth
			var shoal := smoothstep(0.12, 0.6, hg - floor_y) * smoothstep(0.0, 3.0, bank_d) * (1.0 - smoothstep(0.35, 1.2, surf_y - hg))
			if shoal > 0.0:
				var gx := float(ground.call(x + 1.5, z)) - float(ground.call(x - 1.5, z))
				var gz := float(ground.call(x, z + 1.5)) - float(ground.call(x, z - 1.5))
				var g2 := Vector2(-gx, -gz)
				if g2.length() > 0.02:
					vdir = (dir + g2.normalized() * 0.6 * shoal).normalized()
				vs *= 1.0 - 0.35 * shoal
			foam = maxf(foam, shoal * 0.6)
		foam = maxf(foam, smoothstep(3.2, 7.0, vs) * 0.7)
		if extra > 0.0:
			foam = maxf(foam, extra * smoothstep(0.0, 2.0, bank_d))
	return Vector4(vdir.x * vs, vdir.y * vs, foam, vs)


## bake a ribbon already built: rows of `cols` vertices (CUSTOM0 = vx, vz, slope, bank as WATER.ribbon and es_ground write it;
## CUSTOM1.x its keep, if any). `ground` (x, z) -> height in the mesh's own frame (an invalid Callable: no shoals). The current:
## the ribbon's own speed (the export's v) where it has one; where it has none, BASE_SPEED x flow_k down its slope, the slope the
## record's or, without one, from the ribbon's heights. White water also where the channel narrows (to 1/1.15..1/1.8 of its
## width upstream) and on steep reaches (slope 0.10..0.28). Sets use_bake on its material. Returns {rows, cols, foamy, ms} or
## {skipped: why}. Baking again (a host that moved the ribbon onto its ground after the import baked it) starts from the
## ribbon's own speed, kept in CUSTOM1.w (1 + it; 0 on a ribbon never baked here).
static func bake_flow_mesh(mi: MeshInstance3D, ground := Callable(), cols := 0, flow_k := 1.0) -> Dictionary:
	if not on():
		return {"skipped": "--no-water-bake"}
	if mi == null or not (mi.mesh is ArrayMesh) or (mi.mesh as ArrayMesh).get_surface_count() == 0:
		return {"skipped": "no mesh"}
	var am := mi.mesh as ArrayMesh
	if am.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
		return {"skipped": "not triangles"}
	var arr := am.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_CUSTOM0] is PackedFloat32Array):
		return {"skipped": "no current (CUSTOM0)"}
	if cols <= 0 and mi.has_meta("krator") and (mi.get_meta("krator") as Dictionary).has("across"):
		cols = int(mi.get_meta("krator")["across"]) + 1
	var c1_in: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM1] if arr[Mesh.ARRAY_CUSTOM1] is PackedFloat32Array else PackedFloat32Array()
	var B := bake_arrays(arr[Mesh.ARRAY_VERTEX], arr[Mesh.ARRAY_CUSTOM0], c1_in, cols, ground, flow_k)
	if B.has("skipped"):
		return B
	arr[Mesh.ARRAY_CUSTOM0] = B["c0"]
	arr[Mesh.ARRAY_CUSTOM1] = B["c1"]
	var mat := am.surface_get_material(0)
	var m2 := ArrayMesh.new()
	m2.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		| (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	if mat != null:
		m2.surface_set_material(0, mat)
	mi.mesh = m2
	var sm := mi.material_override as ShaderMaterial
	if sm == null:
		sm = mat as ShaderMaterial
	if sm != null:
		sm.set_shader_parameter("use_bake", true)
	var st: Dictionary = B["stats"]
	mi.set_meta("water_bake", st)
	return st


## the bake on a ribbon's arrays (bake_flow_mesh's): {c0, c1, stats} or {skipped: why}
static func bake_arrays(V: PackedVector3Array, C0: PackedFloat32Array, C1_in: PackedFloat32Array, cols: int, ground := Callable(),
		flow_k := 1.0) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var n := V.size()
	if cols < 2 or n < cols * 2 or n % cols != 0 or C0.size() != n * 4:
		return {"skipped": "not a ribbon of rows (%d vertices, %d across)" % [n, cols]}
	var has_c1 := C1_in.size() == n * 4
	var rows := n / cols
	var mid := cols / 2
	# the ribbon's own current, row by row: its speed along the mid line (or the one kept from an earlier bake)
	var v_row := PackedFloat32Array()
	v_row.resize(rows)
	var baked_before := has_c1 and C1_in[mid * 4 + 3] > 0.0
	var v_max := 0.0
	for r in rows:
		var i := (r * cols + mid) * 4
		v_row[r] = (C1_in[i + 3] - 1.0) if baked_before else Vector2(C0[i], C0[i + 1]).length()
		v_max = maxf(v_max, v_row[r])
	var has_v := v_max > 0.05
	# which way it runs: its own current's way, else down its heights
	var downhill := 1.0
	if has_v:
		var g := Vector2(V[(rows - 1) * cols + mid].x - V[mid].x, V[(rows - 1) * cols + mid].z - V[mid].z)
		var c := Vector2.ZERO
		for r in rows:
			c += Vector2(C0[(r * cols + mid) * 4], C0[(r * cols + mid) * 4 + 1])
		if g.dot(c) < 0.0:
			downhill = -1.0
	elif V[mid].y < V[(rows - 1) * cols + mid].y:
		downhill = -1.0
	# each row's width (twice its widest bank) for the narrowing
	var widths := PackedFloat32Array()
	widths.resize(rows)
	for r in rows:
		var wb := 0.0
		for k in cols:
			wb = maxf(wb, C0[(r * cols + k) * 4 + 3])
		widths[r] = 2.0 * wb
	var C0o := PackedFloat32Array()
	C0o.resize(n * 4)
	var C1o := PackedFloat32Array()
	C1o.resize(n * 4)
	var hgs := PackedFloat32Array()
	hgs.resize(cols)
	var has_g := ground.is_valid()
	var foamy := 0
	for r in rows:
		var o := V[maxi(r - 1, 0) * cols + mid]
		var q := V[mini(r + 1, rows - 1) * cols + mid]
		var im := (r * cols + mid) * 4
		var run := maxf(Vector2(q.x - o.x, q.z - o.z).length(), 0.5)
		var slope_attr := C0[im + 2]
		var slope := slope_attr if slope_attr > 0.0 else clampf(downhill * (o.y - q.y) / run, 0.0, 0.35)
		var dir := Vector2(q.x - o.x, q.z - o.z) * downhill
		dir = dir.normalized() if dir.length() > 1e-6 else Vector2(1.0, 0.0)
		var row_v := v_row[r] * flow_k if has_v else row_speed(BASE_SPEED * flow_k, slope)
		# the reach's own white water: narrowing against the width three rows upstream, and a steep reach
		var w_up := widths[maxi(r - 3, 0)] if downhill > 0.0 else widths[mini(r + 3, rows - 1)]
		var narrow := smoothstep(1.15, 1.8, w_up / maxf(widths[r], 0.1)) * 0.55
		var steep := smoothstep(0.10, 0.28, slope) * 0.6
		var extra := maxf(narrow, steep)
		var floor_y := INF
		if has_g:
			for k in cols:
				var vk := V[r * cols + k]
				hgs[k] = float(ground.call(vk.x, vk.z))
				if C0[(r * cols + k) * 4 + 3] > 0.0:
					floor_y = minf(floor_y, hgs[k])
		for k in cols:
			var i := r * cols + k
			var vk := V[i]
			# (two vertices across: both edges of one strip, the current even across it)
			var u_s := ((float(k) / float(cols - 1)) * 2.0 - 1.0) if cols >= 3 else 0.0
			var bank_d := C0[i * 4 + 3]
			var b := vertex(dir, row_v, u_s, bank_d, vk.y, hgs[k] if has_g else -INF, floor_y, ground, vk.x, vk.z, extra)
			var keep := C1_in[i * 4] if has_c1 else 1.0
			C0o[i * 4] = b.x
			C0o[i * 4 + 1] = b.y
			C0o[i * 4 + 2] = C0[i * 4 + 2]
			C0o[i * 4 + 3] = bank_d
			C1o[i * 4] = keep
			C1o[i * 4 + 1] = b.z * keep
			C1o[i * 4 + 2] = b.w
			C1o[i * 4 + 3] = 1.0 + (v_row[r] if has_v else 0.0)
			if b.z > 0.25:
				foamy += 1
	return {"c0": C0o, "c1": C1o, "stats": {"rows": rows, "cols": cols, "foamy": foamy, "ground": has_g, "own_v": has_v,
		"ms": float(Time.get_ticks_usec() - t0) / 1000.0}}


## a ribbon built as rows of quads with no current of its own (a station's stream: UVs or colours only): CUSTOM0 written from
## its geometry (down its heights), then baked. `cols` vertices a row, `width` its wet width (the outer columns past it are
## margin; a strip two vertices across is all water). Returns an ArrayMesh carrying both customs, or null.
static func ribbon_mesh(V: PackedVector3Array, idx: PackedInt32Array, cols: int, width: float, ground := Callable(), flow_k := 1.0) -> ArrayMesh:
	var n := V.size()
	if cols < 2 or n % cols != 0 or n < cols * 2:
		return null
	var rows := n / cols
	var C0 := PackedFloat32Array()
	C0.resize(n * 4)
	for r in rows:
		var a := V[r * cols]
		var b := V[r * cols + cols - 1]
		var cx := (a + b) * 0.5
		for k in cols:
			var i := r * cols + k
			var d := Vector2(V[i].x - cx.x, V[i].z - cx.z).length()
			# (a strip two vertices across is all water: 2 m in from a bank, past the shader's edge foam and the bake's fade)
			C0[i * 4 + 3] = (width * 0.5 - d) if cols >= 3 else 2.0
	var N := PackedVector3Array()
	N.resize(n)
	N.fill(Vector3.UP)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_CUSTOM0] = C0
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var tmp := MeshInstance3D.new()
	tmp.mesh = m
	bake_flow_mesh(tmp, ground, cols, flow_k)
	var out := tmp.mesh as ArrayMesh
	tmp.free()
	return out


## a stream's ribbon along a polyline (Vector2s or [x, z, ...]): `width` m of water and 0.3 m of margin each side over the
## banks, `cols` vertices across, rows every `step` m; each row's surface surf_fn(x, z) at its centre, held `clear` m over the
## ground across its water (the margin 0.02 m over it). Its current and white water baked down its heights (ground for the
## shoals). Returns the ArrayMesh, or null for too short a line. For the streams the towns drew as flat boxes with no current
static func stream_mesh(pts: Array, width: float, surf_fn: Callable, ground: Callable, step := 3.0, cols := 5, clear := 0.06,
		flow_k := 1.0) -> ArrayMesh:
	var P: Array[Vector2] = []
	for i in range(pts.size() - 1):
		var a := _v2(pts[i])
		var b := _v2(pts[i + 1])
		var n_s := maxi(1, int(ceil(a.distance_to(b) / step)))
		for s_i in n_s:
			var q := a.lerp(b, float(s_i) / float(n_s))
			if P.is_empty() or P[P.size() - 1].distance_to(q) > 0.05:
				P.append(q)
	if pts.size() > 0:
		var e := _v2(pts[pts.size() - 1])
		if P.is_empty() or P[P.size() - 1].distance_to(e) > 0.05:
			P.append(e)
	if P.size() < 2 or cols < 2:
		return null
	var hw := width * 0.5 + 0.3
	var V := PackedVector3Array()
	var C0 := PackedFloat32Array()
	var I := PackedInt32Array()
	var nr := P.size()
	for r in nr:
		var dir := P[mini(r + 1, nr - 1)] - P[maxi(r - 1, 0)]
		dir = dir.normalized() if dir.length() > 1e-6 else Vector2(1.0, 0.0)
		var nrm := Vector2(-dir.y, dir.x)
		var y := float(surf_fn.call(P[r].x, P[r].y))
		for frac: float in [-0.55, 0.0, 0.55]:
			var bp := P[r] + nrm * (width * 0.5 * frac)
			y = maxf(y, float(ground.call(bp.x, bp.y)) + clear)
		for k in cols:
			var u := (float(k) / float(cols - 1)) * 2.0 - 1.0
			var vp := P[r] + nrm * (u * hw)
			var vy := maxf(y, float(ground.call(vp.x, vp.y)) + (clear if absf(u) * hw <= width * 0.5 else 0.02))
			V.append(Vector3(vp.x, vy, vp.y))
			C0.append_array([0.0, 0.0, 0.0, width * 0.5 - absf(u) * hw])
	for r2 in nr - 1:
		for k2 in cols - 1:
			var a0 := r2 * cols + k2
			var b0 := a0 + cols
			I.append_array([a0, b0, a0 + 1, a0 + 1, b0, b0 + 1])
	var C1 := PackedFloat32Array()
	if on():
		var B := bake_arrays(V, C0, PackedFloat32Array(), cols, ground, flow_k)
		if not B.has("skipped"):
			C0 = B["c0"]
			C1 = B["c1"]
	if C1.is_empty():
		# --no-water-bake: an even current down the line, no white water
		for r3 in nr:
			var d3 := P[mini(r3 + 1, nr - 1)] - P[maxi(r3 - 1, 0)]
			d3 = d3.normalized() if d3.length() > 1e-6 else Vector2(1.0, 0.0)
			if V[0].y < V[(nr - 1) * cols].y:
				d3 = -d3
			for k3 in cols:
				var i3 := r3 * cols + k3
				C0[i3 * 4] = d3.x * BASE_SPEED * flow_k
				C0[i3 * 4 + 1] = d3.y * BASE_SPEED * flow_k
				C1.append_array([1.0, 0.0, BASE_SPEED * flow_k, 0.0])
	var N := PackedVector3Array()
	N.resize(V.size())
	N.fill(Vector3.UP)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_CUSTOM0] = C0
	arr[Mesh.ARRAY_CUSTOM1] = C1
	arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		| (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	return m


static func _v2(p: Variant) -> Vector2:
	if p is Vector2:
		return p
	if p is Vector3:
		return Vector2((p as Vector3).x, (p as Vector3).z)
	return Vector2(float(p[0]), float(p[1]))


## the shore on a still surface's material where it lies on ground: `ground` (x, z) -> height in the mesh's frame, sampled on
## a 12 x 12 lattice over the mesh's box, the samples inside its triangles kept. On where at least half of them lie under the
## water, it is deeper than 1.2 m somewhere (the foam line is the water under 0.55 m: a paddy, a flooded pan, a cistern a hand
## deep would turn white all over), the ground comes up to its level somewhere round its box (not a basin raised over the
## ground) and it is wider than a trough (40 m2). Off on a fountain's or a thermal pool's water.
## `force`: on without a test (the caller knows it lies on ground). Returns whether it is on; meta water_shore its numbers.
static func shore_still(mi: MeshInstance3D, ground := Callable(), force := false) -> bool:
	if not shore_on() or mi == null:
		return false
	var sm := mi.material_override as ShaderMaterial
	if sm == null or sm.shader == null or not sm.shader.resource_path.ends_with("water_still.gdshader"):
		return false
	if int(sm.get_shader_parameter("thermal_mode") if sm.get_shader_parameter("thermal_mode") != null else 0) != 0:
		return false
	var wf = sm.get_shader_parameter("wk_fountain")
	if wf is Vector4 and (wf as Vector4).z > 0.0:
		return false
	var on_it := force
	var rec := {}
	if not force:
		if not ground.is_valid() or mi.mesh == null or mi.mesh.get_surface_count() == 0:
			return false
		var bb := mi.mesh.get_aabb()
		if bb.size.x * bb.size.z < 40.0:
			return false
		var level := bb.position.y + bb.size.y * 0.5
		var arr := mi.mesh.surface_get_arrays(0)
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
		if I.is_empty():
			for i in V.size():
				I.append(i)
		var n_in := 0
		var wet := 0
		var deep := 0.0
		for i in 12:
			for j in 12:
				var x := bb.position.x + bb.size.x * (float(i) + 0.5) / 12.0
				var z := bb.position.z + bb.size.z * (float(j) + 0.5) / 12.0
				var q := Vector2(x, z)
				var inside := false
				for t in range(0, I.size() - 2, 3):
					var a := V[I[t]]
					var b := V[I[t + 1]]
					var c := V[I[t + 2]]
					if Geometry2D.point_is_inside_triangle(q, Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(c.x, c.z)):
						inside = true
						break
				if not inside:
					continue
				n_in += 1
				var h := float(ground.call(x, z))
				if h < level - 0.02:
					wet += 1
					deep = maxf(deep, level - h)
		# the rim: the ground comes up to the water somewhere round it (a basin raised over the ground, a fountain's, a tank's,
		# has none: its foam would run round its walls)
		var rim := 0
		var gw := maxf(1.5, 0.02 * maxf(bb.size.x, bb.size.z))
		for k in 32:
			var an := TAU * float(k) / 32.0
			var rx := bb.position.x + bb.size.x * 0.5 + cos(an) * (bb.size.x * 0.5 + gw)
			var rz := bb.position.z + bb.size.z * 0.5 + sin(an) * (bb.size.z * 0.5 + gw)
			if float(ground.call(rx, rz)) >= level - 0.3:
				rim += 1
		on_it = n_in >= 4 and wet * 2 >= n_in and deep >= 1.2 and rim >= 2
		rec = {"inside": n_in, "wet": wet, "deep_m": snappedf(deep, 0.01), "rim": rim}
	sm.set_shader_parameter("shore", on_it)
	rec["on"] = on_it
	mi.set_meta("water_shore", rec)
	return on_it


## the shore on a still material a station builds on ground itself (a lake, a tarn, a pond): on unless --no-water-shore
static func shore_material(sm: ShaderMaterial) -> void:
	if sm != null and shore_on():
		sm.set_shader_parameter("shore", true)
