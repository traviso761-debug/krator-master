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
## THE FLOW TEXTURE (water_flow.gdshader use_flow_tex; 2026-12-14, after Waterways' own bake, Arnklit/Waterways
##   river_manager.gd + filter shaders): what the vertices are too coarse to carry (five across a river), baked per ribbon into
##   a texture in its own space (u across, v down its rows, UV2): the ground under each texel; what stands at or over the
##   surface an obstacle; their near field (the mask blurred); the current turned along that field's contours round them and
##   pushed off them; quickened where a row is blocked (the water squeezed through what is left of it, Waterways' pressure);
##   white water in pillows round what breaks the surface and in wakes trailing downstream of it (Waterways' foam pass).
##   RGBA half floats: rg the current (0.5 +- 0.5 for +-TEX_VMAX m/s), b the white water, a the near field (rougher water there).
## A/B: --no-water-bake, --no-water-flowtex and --no-water-shore turn each off everywhere they are taken from here.
class_name KWaterBake
extends RefCounted

const BASE_SPEED := 1.2     # m/s, a river's current at flow 1 on the flat
const TEX_ACROSS := 4       # flow-texture texels between two vertices across
const TEX_MAX_H := 8192     # its rows at most (a longer ribbon takes 2, 3... of its rows a texel)
const TEX_VMAX := 8.0       # m/s at the texture's full scale
const NEAR_M := 1.6         # the obstacles' near field, metres
const WAKE_M := 5.0         # a wake's length at 1.5 m/s (longer in faster water)
const CACHE_VER := 4        # bump when the bake's numbers change: older cache files are then never read
const CACHE_DIR := "user://water_bake"


static func on() -> bool:
	return not OS.get_cmdline_user_args().has("--no-water-bake")


static func tex_on() -> bool:
	return on() and not OS.get_cmdline_user_args().has("--no-water-flowtex")


## THE CACHE: a ribbon's bake (its vertices' and its texture's) kept under user://water_bake, keyed by the ribbon's arrays, the
## ground sampled along it and CACHE_VER; a second load of the same ribbon on the same ground reads it back (Keb Riwa's upper
## reach: ~1.5 s baked, a few ms read). --no-water-cache bakes every time and keeps nothing.
static func cache_on() -> bool:
	return not OS.get_cmdline_user_args().has("--no-water-cache")


static func _cache_key(tag: String, V: PackedVector3Array, parts: Array, ground: Callable) -> String:
	var hc := HashingContext.new()
	hc.start(HashingContext.HASH_SHA1)
	hc.update(("%s/%d" % [tag, CACHE_VER]).to_utf8_buffer())
	hc.update(V.to_byte_array())
	for p in parts:
		var pb: PackedByteArray = p.to_byte_array() if (p is PackedFloat32Array or p is PackedVector3Array) else var_to_bytes(p)
		if not pb.is_empty():
			hc.update(pb)
	# the ground along it: 96 points down the ribbon, each beside its vertex (a carved or raised ground misses the cache)
	if ground.is_valid() and V.size() > 0:
		var sig := PackedFloat32Array()
		for j in 96:
			var q := V[int(float(j) / 96.0 * float(V.size() - 1))]
			sig.append(float(ground.call(q.x + 0.7, q.z - 0.4)))
		hc.update(sig.to_byte_array())
	return hc.finish().hex_encode()


static func _cache_read(key: String) -> Variant:
	if not cache_on():
		return null
	var path := "%s/%s.bin" % [CACHE_DIR, key]
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		return null
	var v: Variant = f.get_var()
	f.close()
	return v if v is Dictionary else null


static func _cache_write(key: String, d: Dictionary) -> void:
	if not cache_on():
		return
	DirAccess.make_dir_recursive_absolute(CACHE_DIR)
	var f := FileAccess.open_compressed("%s/%s.bin" % [CACHE_DIR, key], FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if f != null:
		f.store_var(d)
		f.close()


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
	var FT := flow_texture(arr[Mesh.ARRAY_VERTEX], B["c0"], B["c1"], cols, ground) if tex_on() else {"skipped": "--no-water-flowtex"}
	if FT.has("uv2"):
		arr[Mesh.ARRAY_TEX_UV2] = FT["uv2"]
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
	st["tex"] = FT.get("stats", FT)
	if FT.has("tex"):
		m2.set_meta("flow_tex", FT["tex"])
		flow_tex_material(sm, FT["tex"])
	mi.set_meta("water_bake", st)
	return st


## the bake on a ribbon's arrays (bake_flow_mesh's): {c0, c1, stats} or {skipped: why}
static func bake_arrays(V: PackedVector3Array, C0: PackedFloat32Array, C1_in: PackedFloat32Array, cols: int, ground := Callable(),
		flow_k := 1.0) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var n := V.size()
	if cols < 2 or n < cols * 2 or n % cols != 0 or C0.size() != n * 4:
		return {"skipped": "not a ribbon of rows (%d vertices, %d across)" % [n, cols]}
	var ck := _cache_key("arrays", V, [C0, C1_in, cols, flow_k, ground.is_valid()], ground) if n >= 2000 and cache_on() else ""
	if ck != "":
		var hit: Variant = _cache_read(ck)
		if hit != null and (hit["c0"] as PackedFloat32Array).size() == n * 4:
			var st0: Dictionary = (hit["stats"] as Dictionary).duplicate()
			st0["cached"] = true
			st0["ms"] = float(Time.get_ticks_usec() - t0) / 1000.0
			return {"c0": hit["c0"], "c1": hit["c1"], "stats": st0}
	var R := _bake_arrays(V, C0, C1_in, cols, ground, flow_k, t0)
	if ck != "":
		_cache_write(ck, R)
	return R


static func _bake_arrays(V: PackedVector3Array, C0: PackedFloat32Array, C1_in: PackedFloat32Array, cols: int, ground: Callable,
		flow_k: float, t0: int) -> Dictionary:
	var n := V.size()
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


## the flow texture of a baked ribbon (V, its baked C0 and C1, `cols` across; `ground` (x, z) -> height in its frame; `salt`
## what that ground holds that its samples may miss, for the cache: a region's rocks in the channel; `pillow` the white water
## round what breaks the surface, at its strongest (its wakes 0.55 / 0.7 of it)):
## {tex: ImageTexture, uv2: PackedVector2Array (one a vertex), stats} or {skipped: why}. See THE FLOW TEXTURE above.
static func flow_texture(V: PackedVector3Array, C0: PackedFloat32Array, C1: PackedFloat32Array, cols: int, ground: Callable, salt := "",
		pillow := 0.7) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var n := V.size()
	if not ground.is_valid():
		return {"skipped": "no ground"}
	if cols < 3 or n % cols != 0 or n < cols * 2 or C0.size() != n * 4 or C1.size() != n * 4:
		return {"skipped": "not a ribbon of rows with a bake (%d vertices, %d across)" % [n, cols]}
	var rows := n / cols
	var ck := _cache_key("tex" + salt + (":p%.2f" % pillow if pillow != 0.7 else ""), V, [C0, C1, cols], ground) if cache_on() and n >= 1000 else ""
	if ck != "":
		var hit: Variant = _cache_read(ck)
		if hit != null:
			var img0 := Image.create_from_data(int(hit["w"]), int(hit["h"]), false, Image.FORMAT_RGBAH, hit["data"]) if hit.has("data") else null
			if img0 != null and not img0.is_empty():
				img0.generate_mipmaps()
				var st0: Dictionary = (hit["stats"] as Dictionary).duplicate()
				st0["cached"] = true
				st0["ms"] = float(Time.get_ticks_usec() - t0) / 1000.0
				return {"tex": ImageTexture.create_from_image(img0), "uv2": _uv2(n, cols, int(st0["w"]), int(st0["h"]), int(st0["rows_a_texel"])), "stats": st0}
	var R := _flow_texture(V, C0, C1, cols, ground, t0, pillow)
	if ck != "" and R.has("img"):
		var im: Image = R["img"]
		_cache_write(ck, {"w": im.get_width(), "h": im.get_height(), "data": im.get_data(), "stats": R["stats"]})
	R.erase("img")
	return R


static func _uv2(n: int, cols: int, W: int, H: int, f: int) -> PackedVector2Array:
	var uv2 := PackedVector2Array(); uv2.resize(n)
	for i in n:
		uv2[i] = Vector2((float((i % cols) * TEX_ACROSS) + 0.5) / float(W), (float(i / cols) / float(f) + 0.5) / float(H))
	return uv2


static func _flow_texture(V: PackedVector3Array, C0: PackedFloat32Array, C1: PackedFloat32Array, cols: int, ground: Callable, t0: int,
		pillow := 0.7) -> Dictionary:
	var n := V.size()
	var rows := n / cols
	var f := maxi(1, int(ceil(float(rows) / float(TEX_MAX_H))))
	var H := (rows - 1) / f + 1
	var W := (cols - 1) * TEX_ACROSS + 1
	var cnt := W * H
	var D := PackedFloat32Array(); D.resize(cnt)       # the water's depth over the ground
	var G := PackedFloat32Array(); G.resize(cnt)       # the ground
	var FX := PackedFloat32Array(); FX.resize(cnt)     # the vertex bake's current, interpolated
	var FY := PackedFloat32Array(); FY.resize(cnt)
	var FO := PackedFloat32Array(); FO.resize(cnt)     # its white water
	var BK := PackedFloat32Array(); BK.resize(cnt)     # metres in from the bank
	for y in H:
		var b0 := mini(y * f, rows - 1) * cols
		for x in W:
			var k := x / TEX_ACROSS
			var fr := float(x % TEX_ACROSS) / float(TEX_ACROSS)
			if k >= cols - 1:
				k = cols - 2
				fr = 1.0
			var i0 := b0 + k
			var i1 := i0 + 1
			var p := V[i0].lerp(V[i1], fr)
			var t := y * W + x
			G[t] = float(ground.call(p.x, p.z))
			D[t] = p.y - G[t]
			FX[t] = lerpf(C0[i0 * 4], C0[i1 * 4], fr)
			FY[t] = lerpf(C0[i0 * 4 + 1], C0[i1 * 4 + 1], fr)
			BK[t] = lerpf(C0[i0 * 4 + 3], C0[i1 * 4 + 3], fr)
			FO[t] = lerpf(C1[i0 * 4 + 1], C1[i1 * 4 + 1], fr)
	var t_g := Time.get_ticks_usec()
	# texel spacing: across (the rows' widths), along (the mid line's length)
	var mid := cols / 2
	var across_m := 0.0
	var along_m := 0.0
	for y in H:
		var r := mini(y * f, rows - 1)
		across_m += Vector2(V[r * cols + cols - 1].x - V[r * cols].x, V[r * cols + cols - 1].z - V[r * cols].z).length()
		if y > 0:
			var q := V[mini((y - 1) * f, rows - 1) * cols + mid]
			along_m += Vector2(V[r * cols + mid].x - q.x, V[r * cols + mid].z - q.z).length()
	var dx := maxf(across_m / float(H) / float(W - 1), 0.05)
	var dy := maxf(along_m / float(maxi(H - 1, 1)), 0.05)
	# what stands in the water: the ground standing up over its row's channel floor (the lowest ground under the water) near
	# the surface, the vertex bake's shoal (not the depth alone: a ribbon rides a hand's breadth over its bed everywhere), in
	# the channel only (the banks keep the shader's own edge)
	var O := PackedFloat32Array(); O.resize(cnt)
	for y in H:
		var fl := INF
		var n_wet := 0
		var n_under := 0
		for x in W:
			if BK[y * W + x] > 0.0:
				fl = minf(fl, G[y * W + x])
				n_wet += 1
				if D[y * W + x] < 0.0:
					n_under += 1
		# (a row lying under the ground over much of its width runs in a cut the ground does not carry, a leat's or a
		# canal's: no obstacles read there)
		if fl == INF or n_under * 5 > n_wet * 2:
			continue
		for x in W:
			var t := y * W + x
			if BK[t] > 0.0:
				O[t] = smoothstep(0.12, 0.6, G[t] - fl) * (1.0 - smoothstep(0.35, 1.2, D[t])) * smoothstep(0.0, 1.0, BK[t])
	var NB := _blur2(O, W, H, clampi(int(round(NEAR_M / dx)), 1, W), clampi(int(round(NEAR_M / dy)), 1, 96))
	# each row's blocked share of its water (pressure), smoothed down the river
	var blk := PackedFloat32Array(); blk.resize(H)
	for y in H:
		var wet := 0.0
		var hit := 0.0
		for x in W:
			var t := y * W + x
			if BK[t] > 0.0:
				wet += 1.0
				hit += O[t]
		blk[y] = hit / wet if wet > 0.0 else 0.0
	blk = _blur1(blk, clampi(int(round(4.0 / dy)), 1, 128))
	# which way the rows run downstream (+1: down the texture)
	var down := 0.0
	for y in range(0, H, maxi(1, H / 16)):
		var r := mini(y * f, rows - 1)
		var o := V[maxi(r - 1, 0) * cols + mid]
		var q2 := V[mini(r + 1, rows - 1) * cols + mid]
		down += Vector2(q2.x - o.x, q2.z - o.z).dot(Vector2(C0[(r * cols + mid) * 4], C0[(r * cols + mid) * 4 + 1]))
	var dsgn := 1 if down >= 0.0 else -1
	# the current turned round what stands in it and quickened through what is left of a blocked row
	var SP := PackedFloat32Array(); SP.resize(cnt)
	for y in H:
		var r := mini(y * f, rows - 1)
		var a_v := V[r * cols + cols - 1] - V[r * cols]
		var a_hat := Vector2(a_v.x, a_v.z).normalized()
		var l_v := V[mini(r + f, rows - 1) * cols + mid] - V[maxi(r - f, 0) * cols + mid]
		var l_hat := Vector2(l_v.x, l_v.z).normalized()
		var press := clampf(1.0 / (1.0 - 0.7 * blk[y]), 1.0, 1.9)
		for x in W:
			var t := y * W + x
			var v := Vector2(FX[t], FY[t])
			var sp := v.length()
			var gx := (NB[y * W + mini(x + 1, W - 1)] - NB[y * W + maxi(x - 1, 0)]) / (2.0 * dx)
			var gy := (NB[mini(y + 1, H - 1) * W + x] - NB[maxi(y - 1, 0) * W + x]) / (2.0 * dy)
			var nw := -(a_hat * gx + l_hat * gy)
			var inf := clampf(NB[t] * 1.6, 0.0, 1.0) * (1.0 - O[t])
			if inf > 0.0 and sp > 1e-3 and nw.length() > 1e-3:
				var nn := nw.normalized()
				var into := v.dot(nn)
				if into < 0.0:
					v -= nn * into * inf
				v += nn * sp * 0.18 * inf
				v = v.normalized() * sp
			v *= lerpf(1.0, press, 1.0 - O[t])
			FX[t] = v.x
			FY[t] = v.y
			SP[t] = v.length()
	# white water: pillows round what breaks the surface, wakes trailing downstream (faster water, longer wakes)
	var WK := PackedFloat32Array(); WK.resize(cnt)
	var y_a := 0 if dsgn > 0 else H - 1
	for x in W:
		var acc := 0.0
		for j in H:
			var y := y_a + j * dsgn
			var t := y * W + x
			var near := smoothstep(0.16, 0.55, NB[t]) * (1.0 - O[t])
			var decay := exp(-dy / (WAKE_M * clampf(SP[t] / 1.5, 0.6, 2.5)))
			acc = maxf(near, acc * decay)
			WK[t] = acc
	var data := PackedFloat32Array(); data.resize(cnt * 4)
	var n_obst := 0
	var n_white := 0
	for t in cnt:
		var near2 := smoothstep(0.16, 0.55, NB[t]) * (1.0 - O[t])
		var fo := maxf(maxf(FO[t], near2 * pillow), maxf(WK[t] * pillow * (0.55 / 0.7), smoothstep(3.2, 7.0, SP[t]) * 0.7))
		if BK[t] > 0.0 and O[t] > 0.5:
			n_obst += 1
		if fo > 0.25:
			n_white += 1
		data[t * 4] = clampf(FX[t] / TEX_VMAX * 0.5 + 0.5, 0.0, 1.0)
		data[t * 4 + 1] = clampf(FY[t] / TEX_VMAX * 0.5 + 0.5, 0.0, 1.0)
		data[t * 4 + 2] = clampf(fo, 0.0, 1.0)
		data[t * 4 + 3] = clampf(NB[t], 0.0, 1.0)
	# half floats (an 8-bit current steps 0.06 m/s from texel to texel, and the advected ripples shear into streaks on it)
	var img := Image.create_from_data(W, H, false, Image.FORMAT_RGBAF, data.to_byte_array())
	img.convert(Image.FORMAT_RGBAH)
	var img_m := img.duplicate() as Image
	img_m.generate_mipmaps()
	return {"tex": ImageTexture.create_from_image(img_m), "img": img, "uv2": _uv2(n, cols, W, H, f), "stats": {"w": W, "h": H, "rows_a_texel": f,
		"ms_sample": float(t_g - t0) / 1000.0, "obstacle_texels": n_obst, "white_texels": n_white, "texels": cnt, "ms": float(Time.get_ticks_usec() - t0) / 1000.0}}


## the flow texture on a water_flow material (or off without one)
static func flow_tex_material(sm: ShaderMaterial, tex: Texture2D) -> void:
	if sm == null:
		return
	sm.set_shader_parameter("use_flow_tex", tex != null)
	sm.set_shader_parameter("flow_tex", tex)
	sm.set_shader_parameter("flow_tex_vmax", TEX_VMAX)


## a box blur, rx texels across then ry along (running sums)
static func _blur2(A: PackedFloat32Array, W: int, H: int, rx: int, ry: int) -> PackedFloat32Array:
	var T := PackedFloat32Array(); T.resize(A.size())
	for y in H:
		var acc := 0.0
		var cnt := 0
		for x in range(0, mini(rx, W - 1) + 1):
			acc += A[y * W + x]
			cnt += 1
		for x in W:
			T[y * W + x] = acc / float(cnt)
			var xa := x + rx + 1
			if xa < W:
				acc += A[y * W + xa]
				cnt += 1
			var xr := x - rx
			if xr >= 0:
				acc -= A[y * W + xr]
				cnt -= 1
	var O := PackedFloat32Array(); O.resize(A.size())
	for x in W:
		var acc := 0.0
		var cnt := 0
		for y in range(0, mini(ry, H - 1) + 1):
			acc += T[y * W + x]
			cnt += 1
		for y in H:
			O[y * W + x] = acc / float(cnt)
			var ya := y + ry + 1
			if ya < H:
				acc += T[ya * W + x]
				cnt += 1
			var yr := y - ry
			if yr >= 0:
				acc -= T[yr * W + x]
				cnt -= 1
	return O


static func _blur1(A: PackedFloat32Array, r: int) -> PackedFloat32Array:
	var n := A.size()
	var O := PackedFloat32Array(); O.resize(n)
	var acc := 0.0
	var cnt := 0
	for i in range(0, mini(r, n - 1) + 1):
		acc += A[i]
		cnt += 1
	for i in n:
		O[i] = acc / float(cnt)
		if i + r + 1 < n:
			acc += A[i + r + 1]
			cnt += 1
		if i - r >= 0:
			acc -= A[i - r]
			cnt -= 1
	return O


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
	var FT := {}
	if on():
		var B := bake_arrays(V, C0, PackedFloat32Array(), cols, ground, flow_k)
		if not B.has("skipped"):
			C0 = B["c0"]
			C1 = B["c1"]
			if tex_on():
				FT = flow_texture(V, C0, C1, cols, ground)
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
	if FT.has("uv2"):
		arr[Mesh.ARRAY_TEX_UV2] = FT["uv2"]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		| (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	if FT.has("tex"):
		m.set_meta("flow_tex", FT["tex"])   # the caller's material: flow_tex_material(mat, m.get_meta("flow_tex"))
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


## THE CLEAR LOOK (2026-12-15, after QZVFX water3d, CC0: water_flow / water_still clear_look): the bed seen through the water
## as the light that left it, dimmed along the view ray, with caustics in the shallows. On a water_flow or water_still
## material (a still one also needs its shore). --no-clear-water: off
const CAUSTIC_PATH := "res://shaders/tex/water_caustics.png"
static var _caustic_tex: Texture2D = null


static func clear_on() -> bool:
	return not OS.get_cmdline_user_args().has("--no-clear-water")


## the caustic pattern (QZVFX's, one channel), read straight from its file (no import) with its mipmaps
static func caustic_texture() -> Texture2D:
	if _caustic_tex == null:
		var img := Image.load_from_file(ProjectSettings.globalize_path(CAUSTIC_PATH))
		if img != null and not img.is_empty():
			img.generate_mipmaps()
			_caustic_tex = ImageTexture.create_from_image(img)
	return _caustic_tex


## THE VARIED RIPPLE (2026-12-16, the owner: the dam's water "repetitive at a certain distance"): a water_flow or water_still
## surface's ripple bent through a still warp and its strength varied in patches (the shaders' vary_k), so a straight sheet's
## glints stand in no lattice. On wherever the clear look goes, and on the dam's flowing water. --no-water-vary off
static func vary_material(sm: ShaderMaterial, k := 1.0) -> void:
	if sm == null or OS.get_cmdline_user_args().has("--no-water-vary"):
		return
	sm.set_shader_parameter("vary_k", k)


## THE SIERRA PASS (2026-12-21, the owner: "do 1-3" of godot/ADDON-EVAL-SIERRA-WATER.md; after Sierra Water by Rehan, MIT,
## godot/THIRD_PARTY_NOTICES.md): lib/water_sierra.gdshaderinc's three layers on a water_flow or water_still material, each off
## in the shaders until set here. On wherever the clear look goes:
##   ssr_k    the shore, trees and towns mirrored (a march against the depth buffer; the sky where it finds nothing)  --no-water-ssr
##   glint_k  the sun's glitter: the lobe widened with distance, stretched along the wind, the old metal let go       --no-water-glint
##   waves_k  a lake's wind waves from Sierra's spectrum (tools/bake_lake_waves.py), with their caustics (water_still) --no-lake-waves
## --no-sierra-water: all three off
const WAVES_PATH := "res://shaders/tex/lake_waves.png"
const WAVES_CURV_PATH := "res://shaders/tex/lake_waves_curv.png"
const WAVES_META_PATH := "res://shaders/tex/lake_waves.json"
static var _waves: Array = []   # [slopes Texture2DArray, curvature Texture2DArray, meta Dictionary]


static func _sierra_off(flag: String) -> bool:
	var ua := OS.get_cmdline_user_args()
	return ua.has("--no-sierra-water") or ua.has(flag)


static func ssr_on() -> bool:
	return not _sierra_off("--no-water-ssr")


static func glint_on() -> bool:
	return not _sierra_off("--no-water-glint")


static func waves_on() -> bool:
	return not _sierra_off("--no-lake-waves")


## the baked waves (tools/bake_lake_waves.py): each atlas cut into its frames, each frame with its mipmaps (the shader's
## footprint filter), as one Texture2DArray; read straight from the files (no import), once. [] when a file is missing
static func lake_waves() -> Array:
	if _waves.is_empty():
		var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(WAVES_META_PATH))
		if not (meta is Dictionary):
			return []
		var a := _atlas_array(WAVES_PATH, meta)
		var b := _atlas_array(WAVES_CURV_PATH, meta)
		if a == null or b == null:
			return []
		_waves = [a, b, meta]
	return _waves


static func _atlas_array(path: String, meta: Dictionary) -> Texture2DArray:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	if img == null or img.is_empty():
		return null
	img.convert(Image.FORMAT_RGBA8)
	var n := int(meta["n"])
	var g := int(meta["grid"])
	var imgs: Array[Image] = []
	for f in int(meta["frames"]):
		var sub := img.get_region(Rect2i((f % g) * n, floori(float(f) / float(g)) * n, n, n))
		sub.generate_mipmaps()
		imgs.append(sub)
	var arr := Texture2DArray.new()
	if arr.create_from_images(imgs) != OK:
		return null
	return arr


static func sierra_material(sm: ShaderMaterial) -> void:
	if sm == null or sm.shader == null:
		return
	if ssr_on():
		sm.set_shader_parameter("ssr_k", 1.0)
		# a lake's far shore stands kilometres off (A/B run 2 mirrored nothing at 320 m, run 3 only the near band at 2.5 km:
		# the hills behind a big lake stand 4-5 km away); a river's banks are near. The march keeps its 32 steps either way
		var still := sm.shader.resource_path.ends_with("water_still.gdshader")
		sm.set_shader_parameter("ssr_far", 8000.0 if still else 600.0)
		if not still:       # (a river under a cliff mirrors past the top of the screen: over the lakes' narrow fade its image ended in a line)
			sm.set_shader_parameter("ssr_edge", Vector2(0.22, 0.4))
	if glint_on():
		sm.set_shader_parameter("glint_k", 1.0)
	if waves_on() and sm.shader.resource_path.ends_with("water_still.gdshader"):
		var W := lake_waves()
		if not W.is_empty():
			var meta: Dictionary = W[2]
			var bands: Array = meta["bands"]
			sm.set_shader_parameter("wave_tex", W[0])
			sm.set_shader_parameter("wave_curv", W[1])
			sm.set_shader_parameter("wave_scale", Vector4(float(bands[0]["tile"]), float(bands[1]["tile"]), float(bands[0]["smax"]), float(bands[1]["smax"])))
			sm.set_shader_parameter("wave_hmax", float(bands[1]["hmax"]))
			sm.set_shader_parameter("wave_loop", float(meta["loop_s"]))
			sm.set_shader_parameter("waves_k", 1.0)
			sm.set_shader_parameter("waves_caustic_k", 1.0)
	if lace_on() and sm.shader.resource_path.ends_with("water_flow.gdshader"):
		var lt := lace_texture()
		if lt != null:
			sm.set_shader_parameter("lace_tex", lt)
			sm.set_shader_parameter("lace_k", 1.0)


## THE FOAM'S LACE (2026-12-22, ADDON-EVAL-SIERRA-WATER.md W6, shortlist 9): a river's white water drawn as stirred threads
## and patches (tools/bake_foam_lace.py, after Sierra Water's foam_field.py, MIT) rather than as blotches of value noise,
## carried by the current's two phases (water_flow lace_k). --no-foam-lace (or --no-sierra-water) off
const LACE_PATH := "res://shaders/tex/foam_lace.png"
static var _lace_tex: Texture2D


static func lace_on() -> bool:
	return not _sierra_off("--no-foam-lace")


static func lace_texture() -> Texture2D:
	if _lace_tex == null:
		var img := Image.load_from_file(ProjectSettings.globalize_path(LACE_PATH))
		if img != null and not img.is_empty():
			img.generate_mipmaps()
			_lace_tex = ImageTexture.create_from_image(img)
	return _lace_tex


static func clear_material(sm: ShaderMaterial, clarity := 3.0) -> void:
	vary_material(sm)   # the varied ripple goes with it (its own flag)
	sierra_material(sm)   # and the Sierra pass (its own flags)
	if sm == null or not clear_on():
		return
	var ct := caustic_texture()
	sm.set_shader_parameter("clear_look", true)
	sm.set_shader_parameter("clarity", clarity)
	sm.set_shader_parameter("caustic_tex", ct)
	sm.set_shader_parameter("caustic_k", 0.6 if ct != null else 0.0)
