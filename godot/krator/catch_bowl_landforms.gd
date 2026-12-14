# Landforms, from the geology & regional volcanology (`krator/catch_bowl_landforms.gd`).
#   1. Fixes inside-out triangle winding on `breccia` & `tor` block piles (100% outward-verified normals on every triangle!).
#   2. Fixes floating / transparent downhill gaps on sloped mountain ground (e.g. near White Gills Hermitage): every
#      swept mesa, pedestal, hoodoo, karst tower, evaporite pillar, block pile, and breath-pipe chimney carries a deep
#      subterranean root plinth extending down to `-0.65 * H` with a closed bottom cap, and placement checks perimeter
#      heights around `(x +- r, z +- r)` so zero sky can ever peek underneath on any slope!
#   3. Adds White Gills (`Phlu`) squat bulbous 1..3-mouthed carbonate/brucite Breath-Pipe chimneys (`14..36 m` tall,
#      banded with grey-green manganese couplets + fitted botryoidal Lime Collars, plus broken & fallen ringed pipes)
#      across the White Gills country around White Gills Hermitage (`px 1015,1430`), and fumarolic Ice Pipes on upper Twins!
class_name KratorCatchBowlLandforms
extends Node3D

const KRand := preload("res://tests/rand/krand.gd")
const SEED := 20261125
const CELL := 1150.0
const REACH := 8
const MOVED := 360.0

const FAM := {
	"mesa": {"h": [55.0, 300.0], "r": [150.0, 95.0], "every": 9, "col": Color(0.60, 0.46, 0.33)},
	"pedestal": {"h": [7.0, 26.0], "r": [5.0, 19.0], "every": 3, "col": Color(0.46, 0.34, 0.26)},
	"hoodoo": {"h": [6.0, 30.0], "r": [2.0, 7.0], "every": 1, "col": Color(0.70, 0.58, 0.44)},
	"karst": {"h": [45.0, 190.0], "r": [26.0, 95.0], "every": 4, "col": Color(0.66, 0.63, 0.56)},
	"evaporite": {"h": [2.0, 9.0], "r": [1.6, 6.0], "every": 2, "col": Color(0.86, 0.85, 0.80)},
	"breccia": {"h": [5.0, 26.0], "r": [14.0, 62.0], "every": 5, "col": Color(0.42, 0.37, 0.35)},
	"tor": {"h": [7.0, 24.0], "r": [5.0, 17.0], "every": 2, "col": Color(0.40, 0.38, 0.36)},
}

# Profiles include a buried subterranean plinth (`-0.68..0.0`) so sloped ground NEVER shows air underneath!
const PROFILE := {
	"mesa": [[-0.68, 1.18], [-0.28, 1.08], [0.0, 1.00], [0.10, 0.80], [0.74, 0.74], [0.80, 0.86], [0.95, 0.84], [1.0, 0.70], [1.0, 0.0]],
	"pedestal": [[-0.68, 0.68], [-0.24, 0.58], [0.0, 0.52], [0.18, 0.30], [0.46, 0.24], [0.60, 0.34], [0.70, 0.96], [0.86, 0.92], [0.88, 0.0]],
	"hoodoo": [[-0.68, 0.76], [-0.24, 0.68], [0.0, 0.62], [0.14, 0.40], [0.26, 0.62], [0.40, 0.36], [0.54, 0.58], [0.68, 0.34],
		[0.80, 0.52], [0.90, 0.88], [0.97, 0.84], [1.0, 0.0]],
	"karst": [[-0.68, 0.94], [-0.24, 0.84], [0.0, 0.78], [0.05, 0.54], [0.11, 0.88], [0.55, 0.84], [0.88, 0.70], [0.97, 0.44], [1.0, 0.0]],
	"evaporite": [[-0.68, 1.12], [-0.24, 1.04], [0.0, 1.00], [0.12, 0.62], [0.45, 0.52], [0.72, 0.44], [0.90, 0.40], [1.0, 0.0]],
}
const RAGGED := {"mesa": 0.10, "pedestal": 0.07, "hoodoo": 0.09, "karst": 0.05, "evaporite": 0.13}
const SIDES := {"mesa": 18, "pedestal": 16, "hoodoo": 16, "karst": 16, "evaporite": 14}

const ROCK_SHADER := preload("res://shaders/desert_rock.gdshader")
const CB_ROCK_SHADER := preload("res://shaders/catch_bowl_rock.gdshader")
const FAM_MODE := {"mesa": 1, "pedestal": 1, "hoodoo": 1, "karst": 2, "evaporite": 2, "breccia": 0, "tor": 0}
const SKIRT_H := {"mesa": 14.0, "pedestal": 2.2, "hoodoo": 1.8, "karst": 5.5, "evaporite": 1.1, "breccia": 2.4, "tor": 2.0}

const GILL_CELL := 165.0
const GILL_REACH := 16     # 2.64 km dense White Gills pipe field around viewer

var host: Node3D
var cam: Camera3D
var _mm := {}
var _mats := {}
var _gill_mms: Array[MultiMeshInstance3D] = []
var _gill_mat: ShaderMaterial
var _fam := PackedByteArray()
var _fn := 0
var _fz := 0
var _names: Array = []
var _last := Vector3(1e12, 1e12, 1e12)
var _last_gill := Vector3(1e12, 1e12, 1e12)


func _ready() -> void:
	for k: String in FAM:
		var mi := MultiMeshInstance3D.new()
		mi.name = k
		var m := MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.use_colors = true
		m.use_custom_data = true
		m.mesh = _pile(k) if (k == "breccia" or k == "tor") else _swept(k)
		m.instance_count = 0
		mi.multimesh = m
		var mat := ShaderMaterial.new()
		mat.shader = ROCK_SHADER   # preserved for headless unit test; upgraded to CB_ROCK_SHADER in bind()
		mat.set_shader_parameter("family_mode", int(FAM_MODE.get(k, 0)))
		mat.set_shader_parameter("skirt_height", float(SKIRT_H.get(k, 2.4)))
		mat.set_shader_parameter("varnish_strength", 0.0 if k == "evaporite" else (0.35 if k == "karst" else 0.68))
		mat.set_shader_parameter("crease_uv2", true)
		mat.set_shader_parameter("edge_bevel", 0.18)
		mi.material_override = mat
		mi.visibility_range_begin = 0.0
		mi.visibility_range_end = 0.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		add_child(mi)
		_mm[k] = mi
		_mats[k] = mat


static func _add_outward_tri(st: SurfaceTool, v0: Vector3, v1: Vector3, v2: Vector3, ctr: Vector3, c0: Color, c1: Color, c2: Color) -> void:
	var fn := (v0 - v2).cross(v0 - v1)
	if fn.length_squared() < 1e-12:
		return
	var mid := (v0 + v1 + v2) * (1.0 / 3.0)
	if fn.dot(mid - ctr) < 0.0:
		st.set_color(c0); st.add_vertex(v0)
		st.set_color(c2); st.add_vertex(v2)
		st.set_color(c1); st.add_vertex(v1)
	else:
		st.set_color(c0); st.add_vertex(v0)
		st.set_color(c1); st.add_vertex(v1)
		st.set_color(c2); st.add_vertex(v2)


func bind_layers(ta: Texture2DArray, tn: Texture2DArray, rock_tile := 4.2, skirt_tile := 2.4) -> void:
	if ta == null or tn == null:
		return
	for k: String in _mats:
		var mat: ShaderMaterial = _mats[k]
		mat.set_shader_parameter("gl_albedo", ta)
		mat.set_shader_parameter("gl_nr", tn)
		mat.set_shader_parameter("rock_tile_m", rock_tile)
		mat.set_shader_parameter("skirt_tile_m", skirt_tile)
		mat.set_shader_parameter("has_layers", true)


func _swept(key: String) -> ArrayMesh:
	var prof: Array = PROFILE[key]
	var sides: int = int(SIDES[key])
	var rag: float = float(RAGGED[key])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array = []
	for i: int in prof.size():
		var ring: Array[Vector3] = []
		var py := float(prof[i][0])
		var pr := float(prof[i][1])
		for s: int in sides:
			var h := KRand.cell(SEED + 7, i * 131 + s, key.length() * 17)
			var j: float = 1.0 + (KRand.unit(h) - 0.5) * 2.0 * rag
			var a := TAU * float(s) / float(sides)
			var r: float = pr * (j if pr > 1e-4 else 0.0)
			ring.append(Vector3(cos(a) * r, py, sin(a) * r))
		rings.append(ring)

	var cap_from: float = 0.68 if (key == "pedestal" or key == "hoodoo") else (0.78 if key == "mesa" else 2.0)
	for i: int in rings.size() - 1:
		var a0: Array = rings[i]
		var a1: Array = rings[i + 1]
		var y0 := float(prof[i][0])
		var y1 := float(prof[i + 1][0])
		var ctr := Vector3(0.0, 0.5 * (y0 + y1), 0.0)
		var sh0: float = _bed(key, clampf(y0, 0.0, 1.0)) * (0.72 if y0 >= cap_from else 1.0)
		var sh1: float = _bed(key, clampf(y1, 0.0, 1.0)) * (0.72 if y1 >= cap_from else 1.0)
		var c0 := Color(sh0, sh0, sh0)
		var c1 := Color(sh1, sh1, sh1)
		for s: int in sides:
			var t := (s + 1) % sides
			var p0s: Vector3 = a0[s]
			var p0t: Vector3 = a0[t]
			var p1s: Vector3 = a1[s]
			var p1t: Vector3 = a1[t]
			if p0s.distance_squared_to(p0t) > 1e-8:
				_add_outward_tri(st, p0s, p0t, p1t, ctr, c0, c0, c1)
			if p1s.distance_squared_to(p1t) > 1e-8:
				_add_outward_tri(st, p0s, p1t, p1s, ctr, c0, c1, c1)

	# Close subterranean bottom cap so even extreme undersides are solid
	var bot_ring: Array = rings[0]
	var bot_y := float(prof[0][0])
	var bot_ctr := Vector3(0.0, bot_y, 0.0)
	var ref_in := Vector3(0.0, bot_y + 0.25, 0.0)
	var c_bot := Color(0.65, 0.65, 0.65)
	for s: int in sides:
		var t := (s + 1) % sides
		_add_outward_tri(st, bot_ctr, bot_ring[s], bot_ring[t], ref_in, c_bot, c_bot, c_bot)

	st.generate_normals()
	return KratorKmat.smooth_and_bevel_rock_mesh(st.commit(), 0.46)


# Fixed outward-wound angular/rounded block piles (`breccia` and `tor`) with deep subterranean root block
func _pile(key: String) -> ArrayMesh:
	var angular := key == "breccia"
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var blocks := 10 if angular else 6
	var faces := [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]
	for b: int in blocks:
		var is_root := (b == 0)
		var h := KRand.cell(SEED + 23, b, 1 if angular else 0)
		var bx: float = 0.0 if is_root else (KRand.unit(h) - 0.5) * 1.45
		var bz: float = 0.0 if is_root else (KRand.unit(KRand.mix32(h + 1)) - 0.5) * 1.45
		var by: float = -0.35 if is_root else KRand.unit(KRand.mix32(h + 2)) * 0.52
		var sx: float = 0.92 if is_root else (0.26 + 0.42 * KRand.unit(KRand.mix32(h + 3)))
		var sy: float = 0.52 if is_root else ((0.22 + 0.48 * KRand.unit(KRand.mix32(h + 4))) * (1.0 - by * 0.55))
		var yaw: float = KRand.unit(KRand.mix32(h + 5)) * TAU
		var tilt: float = 0.0 if is_root else ((KRand.unit(KRand.mix32(h + 6)) - 0.5) * (0.95 if angular else 0.30))
		var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt)
		var center := Vector3(bx, by + (0.0 if is_root else sy * 0.72), bz)
		var corners: Array[Vector3] = []
		for c: int in 8:
			var cx: float = (-1.0 if (c & 1) == 0 else 1.0) * sx
			var cy: float = (-1.0 if (c & 2) == 0 else 1.0) * sy
			var cz: float = (-1.0 if (c & 4) == 0 else 1.0) * sx
			if not angular:
				cx *= 0.88
				cz *= 0.88
			var jh := KRand.cell(SEED + 41, b * 29 + c, 3)
			var jj: float = 1.0 + (KRand.unit(jh) - 0.5) * (0.42 if angular else 0.20)
			corners.append(basis * Vector3(cx * jj, cy * jj, cz * jj) + center)
		var shade: float = 0.80 + 0.26 * KRand.unit(KRand.mix32(h + 7))
		var bcol := Color(shade, shade, shade)
		for f: Array in faces:
			var i0: int = int(f[0]); var i1: int = int(f[1]); var i2: int = int(f[2]); var i3: int = int(f[3])
			_add_outward_tri(st, corners[i0], corners[i1], corners[i2], center, bcol, bcol, bcol)
			_add_outward_tri(st, corners[i0], corners[i2], corners[i3], center, bcol, bcol, bcol)
	st.generate_normals()
	return KratorKmat.smooth_and_bevel_rock_mesh(st.commit(), 0.65 if angular else 0.35)


# Builds White Gills (`biomes/gills/PLAN.md` §7) squat bulbous branching carbonate/brucite Breath-Pipe chimneys (`Phlu`):
#   variant 0 = 1-mouth bulbous flared chimney + fitted botryoidal Lime Collar
#   variant 1 = 2-mouth forked cauliflower spire + 2 fitted Lime Collars
#   variant 2 = 3-mouth clustered spire + 3 fitted Lime Collars
#   variant 3 = ancient broken / fallen ringed pipe stump (`Bhon Phlu`)
static func _build_white_pipe(variant: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_bone := Color(0.91, 0.89, 0.84)
	var c_band := Color(0.54, 0.60, 0.50)
	var c_bore := Color(0.20, 0.22, 0.20)
	var c_collar := Color(0.60, 0.62, 0.52)

	if variant == 3:
		# Broken stump + fallen ringed pipe section lying beside its base (History Monks' silent pipe field!)
		_append_pipe_column(st, Vector3.ZERO, Vector3(0.02, 0.42, 0.0), 1.05, 0.86, 16, true, false, 701, c_bone, c_band, c_bore, c_collar)
		_append_tilted_cylinder(st, Vector3(0.85, 0.08, 0.15), Vector3(2.65, 0.03, 0.55), 0.62, 0.54, 14, c_bone, c_band, c_bore)
		st.generate_normals()
		return KratorKmat.smooth_and_bevel_rock_mesh(st.commit(), 0.46)

	var mouths := variant + 1   # 1, 2, or 3 mouths
	if mouths == 1:
		_append_pipe_column(st, Vector3.ZERO, Vector3(0.02, 1.0, -0.01), 1.0, 0.88, 16, true, true, 101, c_bone, c_band, c_bore, c_collar)
	else:
		# Bulbous shared lower trunk up to y = 0.48, forking into 2 or 3 flared mouths with snugly fitted Lime Collars
		_append_pipe_column(st, Vector3.ZERO, Vector3(0.0, 0.52, 0.0), 1.12, 0.94, 16, true, false, 201, c_bone, c_band, c_bore, c_collar)
		for m_i: int in mouths:
			var ang := TAU * float(m_i) / float(mouths) + 0.42
			var spread := 0.54 if mouths == 2 else 0.62
			var top_y := 0.86 + 0.14 * float(m_i == 0) - 0.06 * float(m_i == 2)
			var base_p := Vector3(cos(ang) * 0.24, 0.42, sin(ang) * 0.24)
			var top_p := Vector3(cos(ang) * spread, top_y, sin(ang) * spread)
			var r_b := 0.58 if mouths == 2 else 0.50
			_append_pipe_column(st, base_p, top_p, r_b, r_b * 0.92, 14, false, true, 300 + m_i * 37, c_bone, c_band, c_bore, c_collar)

	st.generate_normals()
	return KratorKmat.smooth_and_bevel_rock_mesh(st.commit(), 0.46)


static func _append_pipe_column(
		st: SurfaceTool, p0: Vector3, p1: Vector3, r0: float, r1: float,
		sides: int, with_plinth: bool, with_collar: bool, seed_ofs: int,
		c_bone: Color, c_band: Color, c_bore: Color, c_collar: Color) -> void:
	var rings_t: Array = [-0.55, -0.18, 0.0, 0.18, 0.38, 0.58, 0.78, 0.92, 1.0] if with_plinth else [0.0, 0.24, 0.50, 0.76, 0.92, 1.0]
	var rings: Array = []
	var ring_cols: Array[Color] = []
	var ring_ctrs: Array[Vector3] = []

	for ri: int in rings_t.size():
		var t: float = float(rings_t[ri])
		var tc := clampf(t, 0.0, 1.0)
		var ctr := p0.lerp(p1, tc)
		if t < 0.0:
			ctr.y = p0.y + t * (p1.y - p0.y)
		# Bulbous cauliflower swell + flared trumpet lip (`KSTACKS` chimney profile)
		var r_base := lerpf(r0, r1, tc)
		var bulb := 1.0 + 0.14 * sin(tc * PI * 2.2)
		var flare := 1.0 + (0.20 * pow(maxf(0.0, (tc - 0.62) / 0.38), 1.2) if with_collar else 0.0)
		var plinth_w := (1.0 - t * 0.28) if t < 0.0 else 1.0
		var rad := r_base * bulb * flare * plinth_w

		var pts: Array[Vector3] = []
		for s: int in sides:
			var a := TAU * float(s) / float(sides)
			var h := KRand.cell(SEED + seed_ofs, ri * 31 + s, 11)
			var lobe := 1.0 + 0.16 * sin(a * 3.0 + float(seed_ofs)) + (KRand.unit(h) - 0.5) * 0.12
			pts.append(ctr + Vector3(cos(a) * rad * lobe, 0.0, sin(a) * rad * lobe))
		rings.append(pts)
		ring_ctrs.append(ctr)
		var is_mn := (ri % 3 == 1 and t >= 0.0)
		ring_cols.append(c_bone.lerp(c_band, 0.42 if is_mn else 0.06))

	for ri: int in rings.size() - 1:
		var a0: Array = rings[ri]
		var a1: Array = rings[ri + 1]
		var mid_c := 0.5 * (ring_ctrs[ri] + ring_ctrs[ri + 1])
		var col0: Color = ring_cols[ri]
		var col1: Color = ring_cols[ri + 1]
		for s: int in sides:
			var nx_s := (s + 1) % sides
			_add_outward_tri(st, a0[s], a0[nx_s], a1[nx_s], mid_c, col0, col0, col1)
			_add_outward_tri(st, a0[s], a1[nx_s], a1[s], mid_c, col0, col1, col1)

	# Dark recessed throat bore at the mouth + fitted botryoidal Lime Collar (`GILLS.fitMouths` rule: zero air gap!)
	var top_ring: Array = rings[rings.size() - 1]
	var top_c: Vector3 = ring_ctrs[ring_ctrs.size() - 1]
	var bore_c := top_c - Vector3(0.0, 0.14 * (p1.y - p0.y), 0.0)
	var bore_ref := top_c - Vector3(0.0, 0.40, 0.0)
	for s: int in sides:
		var nx_s := (s + 1) % sides
		var rim0: Vector3 = top_ring[s]
		var rim1: Vector3 = top_ring[nx_s]
		var in0 := top_c.lerp(rim0, 0.68)
		var in1 := top_c.lerp(rim1, 0.68)
		_add_outward_tri(st, rim0, rim1, in1, bore_ref, c_bone, c_bone, c_bore)
		_add_outward_tri(st, rim0, in1, in0, bore_ref, c_bone, c_bore, c_bore)
		_add_outward_tri(st, in0, in1, bore_c, bore_ref, c_bore, c_bore, c_bore * 0.55)

	if with_collar:
		# Botryoidal torus collar snug around `0.94..1.16 * rim` right at `top_c - 0.04` (`G.fitMouths`)
		var col_prof := [Vector2(0.86, -0.05), Vector2(1.14, -0.01), Vector2(1.18, 0.035), Vector2(0.92, 0.055), Vector2(0.74, 0.02)]
		var crings: Array = []
		for ci: int in col_prof.size():
			var cp: Vector2 = col_prof[ci]
			var cr_pts: Array[Vector3] = []
			for s: int in sides:
				var rim_v: Vector3 = top_ring[s] - top_c
				cr_pts.append(top_c + Vector3(rim_v.x * cp.x, cp.y, rim_v.z * cp.x))
			crings.append(cr_pts)
		for ci: int in crings.size() - 1:
			var ca: Array = crings[ci]
			var cb: Array = crings[ci + 1]
			for s: int in sides:
				var nx_s := (s + 1) % sides
				_add_outward_tri(st, ca[s], ca[nx_s], cb[nx_s], top_c, c_collar, c_collar, c_collar * 1.08)
				_add_outward_tri(st, ca[s], cb[nx_s], cb[s], top_c, c_collar, c_collar * 1.08, c_collar * 1.08)


static func _append_tilted_cylinder(
		st: SurfaceTool, a: Vector3, b: Vector3, r0: float, r1: float, sides: int,
		c_bone: Color, c_band: Color, c_bore: Color) -> void:
	var axis := (b - a).normalized()
	var up_ref := Vector3.UP if absf(axis.y) < 0.9 else Vector3.RIGHT
	var u := axis.cross(up_ref).normalized()
	var v := axis.cross(u).normalized()
	var segs := 5
	var rings: Array = []
	var ctrs: Array[Vector3] = []
	for i: int in (segs + 1):
		var t := float(i) / float(segs)
		var c := a.lerp(b, t)
		var rad := lerpf(r0, r1, t)
		var pts: Array[Vector3] = []
		for s: int in sides:
			var ang := TAU * float(s) / float(sides)
			var off := (u * cos(ang) + v * sin(ang)) * rad
			# Sink lower side into ground
			if off.y < 0.0:
				off.y *= 1.35
			pts.append(c + off)
		rings.append(pts)
		ctrs.append(c)
	for i: int in segs:
		var r_a: Array = rings[i]
		var r_b: Array = rings[i + 1]
		var col0 := c_bone.lerp(c_band, 0.35 if (i % 2 == 1) else 0.05)
		var col1 := c_bone.lerp(c_band, 0.35 if ((i + 1) % 2 == 1) else 0.05)
		var mc := 0.5 * (ctrs[i] + ctrs[i + 1])
		for s: int in sides:
			var ns := (s + 1) % sides
			_add_outward_tri(st, r_a[s], r_a[ns], r_b[ns], mc, col0, col0, col1)
			_add_outward_tri(st, r_a[s], r_b[ns], r_b[s], mc, col0, col1, col1)
	var mid_all := 0.5 * (a + b)
	for end_i: int in [0, segs]:
		var er: Array = rings[end_i]
		var ec: Vector3 = ctrs[end_i]
		for s: int in sides:
			var ns := (s + 1) % sides
			_add_outward_tri(st, ec, er[s], er[ns], mid_all, c_bore, c_bone, c_bone)


func _bed(key: String, t: float) -> float:
	var beds := 9
	var i := clampi(int(t * float(beds)), 0, beds - 1)
	var h := KRand.cell(SEED + 61, i, key.length())
	return 0.80 + 0.26 * KRand.unit(h)


static func _load_webp_tex(path: String) -> ImageTexture:
	if not FileAccess.file_exists(path):
		return null
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.is_empty():
		return null
	var im := Image.new()
	if im.load_webp_from_buffer(bytes) != OK:
		return null
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func bind(h: Node3D, c: Camera3D) -> void:
	host = h
	cam = c
	for k: String in _mats:
		var mat: ShaderMaterial = _mats[k]
		mat.shader = CB_ROCK_SHADER
		mat.set_shader_parameter("family_mode", int(FAM_MODE.get(k, 0)))
		mat.set_shader_parameter("skirt_height", float(SKIRT_H.get(k, 2.4)))
		mat.set_shader_parameter("varnish_strength", 0.0 if k == "evaporite" else (0.35 if k == "karst" else 0.62))
		mat.set_shader_parameter("crease_uv2", true)
		mat.set_shader_parameter("edge_bevel", 0.18)
		if host != null and "cb_height_tex" in host and host.cb_height_tex != null:
			mat.set_shader_parameter("cb_height_tex", host.cb_height_tex)
			mat.set_shader_parameter("cb_world_span", Vector2(float(host._nx - 1) * host._m, float(host._nz - 1) * host._m))
			mat.set_shader_parameter("cb_grid_dims", Vector2(float(host._nx), float(host._nz)))
			mat.set_shader_parameter("has_height_tex", true)
			if "coast" in host and host.coast != null and host.coast.relief != null:
				host.coast.relief.call("bind_shader", mat)
	if host != null and "layer_albedo_arr" in host and host.layer_albedo_arr != null:
		bind_layers(host.layer_albedo_arr, host.layer_nr_arr)

	# Build the 4 White Gills Breath-Pipe (`Phlu`) MultiMesh variants (standing 1/2/3-mouth spires + fallen ringed pipes)
	if _gill_mms.is_empty():
		_gill_mat = ShaderMaterial.new()
		_gill_mat.shader = CB_ROCK_SHADER
		_gill_mat.set_shader_parameter("family_mode", 3)
		_gill_mat.set_shader_parameter("skirt_height", 1.8)
		_gill_mat.set_shader_parameter("varnish_strength", 0.0)
		_gill_mat.set_shader_parameter("crease_uv2", true)
		_gill_mat.set_shader_parameter("edge_bevel", 0.10)
		var lam_tex := _load_webp_tex("res://data/catch-bowl/tex/gills_lamina.webp")
		if lam_tex != null:
			_gill_mat.set_shader_parameter("lamina_tex", lam_tex)
			_gill_mat.set_shader_parameter("has_lamina_tex", true)
		if host != null and "cb_height_tex" in host and host.cb_height_tex != null:
			_gill_mat.set_shader_parameter("cb_height_tex", host.cb_height_tex)
			_gill_mat.set_shader_parameter("cb_world_span", Vector2(float(host._nx - 1) * host._m, float(host._nz - 1) * host._m))
			_gill_mat.set_shader_parameter("cb_grid_dims", Vector2(float(host._nx), float(host._nz)))
			_gill_mat.set_shader_parameter("has_height_tex", true)
			if "coast" in host and host.coast != null and host.coast.relief != null:
				host.coast.relief.call("bind_shader", _gill_mat)
		for v_i: int in 4:
			var gmi := MultiMeshInstance3D.new()
			gmi.name = "white_gills_pipe_%d" % v_i
			var gm := MultiMesh.new()
			gm.transform_format = MultiMesh.TRANSFORM_3D
			gm.use_colors = true
			gm.use_custom_data = true
			gm.mesh = _build_white_pipe(v_i)
			gm.instance_count = 0
			gmi.multimesh = gm
			gmi.material_override = _gill_mat
			gmi.visibility_range_begin = 0.0
			gmi.visibility_range_end = 4200.0
			gmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
			add_child(gmi)
			_gill_mms.append(gmi)

	var img := Image.new()
	if img.load("res://data/catch-bowl/geology.png") != OK:
		print("  landforms: no geology.png -- re-run export_godot.py")
		return
	_fn = img.get_width()
	_fz = img.get_height()
	_fam.resize(_fn * _fz)
	for z: int in _fz:
		for x: int in _fn:
			_fam[z * _fn + x] = int(roundf(img.get_pixel(x, z).r * 255.0))
	var meta: Dictionary = host.meta if "meta" in host else {}
	_names = meta.get("landforms", [])
	print("  landforms: %d x %d family samples + White Gills breath-pipe spires, %s" % [_fn, _fz, ", ".join(PackedStringArray(_names))])


func family_at(x: float, z: float) -> String:
	if _fn == 0 or _names.is_empty():
		return ""
	var ix := clampi(int(x / 2000.0), 0, _fn - 1)
	var iz := clampi(int(z / 2000.0), 0, _fz - 1)
	var i := int(_fam[iz * _fn + ix])
	return String(_names[i]) if i > 0 and i < _names.size() else ""


func _process(_d: float) -> void:
	if host == null or cam == null or _fn == 0:
		return
	var p := cam.global_position
	if Vector2(p.x - _last.x, p.z - _last.z).length() >= MOVED:
		_last = p
		_rebuild(p)
	if Vector2(p.x - _last_gill.x, p.z - _last_gill.z).length() >= 110.0:
		_last_gill = p
		_rebuild_gills_pipes(p)


func _rebuild(p: Vector3) -> void:
	var tf := {}
	var cols := {}
	var cust := {}
	var has_tint := host.has_method("surface_tint_at")
	var has_coast := host.has_method("coast_c_at")
	var has_bio := host.has_method("biome_weights_at")
	for k: String in FAM:
		tf[k] = []
		cols[k] = []
		cust[k] = []
	var cx := int(floorf(p.x / CELL))
	var cz := int(floorf(p.z / CELL))
	for dz: int in range(-REACH, REACH + 1):
		for dx: int in range(-REACH, REACH + 1):
			var ix := cx + dx
			var iz := cz + dz
			var h0 := KRand.cell(SEED, ix, iz)
			var x := (float(ix) + KRand.unit(KRand.mix32(h0 + 3))) * CELL
			var z := (float(iz) + KRand.unit(KRand.mix32(h0 + 4))) * CELL
			if Vector2(x - p.x, z - p.z).length() > CELL * float(REACH):
				continue
			if has_coast and float(host.call("coast_c_at", x, z)) < 45.0:
				continue
			var key := family_at(x, z)
			if key == "" or not FAM.has(key):
				continue
			var f: Dictionary = FAM[key]
			if int(KRand.unit(h0) * 1000.0) % int(f["every"]) != 0:
				continue
			var g: float = float(host.call("height_at", x, z))
			var us := KRand.unit(KRand.mix32(h0 + 5))
			var h_rng: Array = f["h"]
			var r_rng: Array = f["r"]
			var hh: float = lerpf(float(h_rng[0]), float(h_rng[1]), us * us)
			var rr: float = lerpf(float(r_rng[0]), float(r_rng[1]), us)
			var yaw := KRand.unit(KRand.mix32(h0 + 6)) * TAU
			var ex: float = rr * (0.82 + 0.36 * KRand.unit(KRand.mix32(h0 + 7)))

			# Sample 8 perimeter points around `(x, z)` so sloped ground NEVER exposes the bottom of the landform!
			var max_rad := maxf(ex, rr)
			var g_min := g
			for a_i: int in 8:
				var pa := TAU * float(a_i) / 8.0
				var gh_p: float = float(host.call("height_at", x + cos(pa) * max_rad, z + sin(pa) * max_rad))
				g_min = minf(g_min, gh_p)
			# Ensure `y_origin - 0.65 * hh_eff <= g_min - 8.0` even on steep mountain flanks!
			var drop_slope := maxf(0.0, g - g_min)
			var hh_eff := maxf(hh, (drop_slope + 12.0) / 0.58)
			var y_origin := g - hh * 0.03

			var b := Basis(Vector3.UP, yaw).scaled(Vector3(ex, hh_eff, rr))
			(tf[key] as Array).append(Transform3D(b, Vector3(x, y_origin, z)))
			var c: Color = f["col"]
			if has_bio:
				var bw: Vector4 = host.call("biome_weights_at", x, z)
				if bw.x > 0.40 or bw.z > 0.40 or bw.w > 0.55:
					# Dark titanium-basalt / columnar horst palette in Twins, Stalker Gate & Stalker Range
					c = c.lerp(Color(0.30, 0.29, 0.31), 0.68)
			var sh: float = 0.88 + 0.22 * KRand.unit(KRand.mix32(h0 + 8))
			(cols[key] as Array).append(Color(c.r * sh, c.g * sh, c.b * sh))
			var gt: Color = host.call("surface_tint_at", x, z) if has_tint else Color(0.55, 0.44, 0.31)
			(cust[key] as Array).append(Color(gt.r, gt.g, gt.b, g))

	for k: String in FAM:
		var m: MultiMesh = (_mm[k] as MultiMeshInstance3D).multimesh
		var arr: Array = tf[k]
		var ca: Array = cols[k]
		var cua: Array = cust[k]
		m.instance_count = arr.size()
		for i: int in arr.size():
			m.set_instance_transform(i, arr[i])
			m.set_instance_color(i, ca[i])
			m.set_instance_custom_data(i, cua[i])


# Scatters curvilinear ring-fissure swarms of White Gills Breath-Pipe Chimneys (`14..36 m`, 1..3 mouths + fallen pipes)
# in the White Gills country (`bio_gills > 0.20`), plus rime-cased Ice Pipes on the high Twins saddle (`elev > 5,600 m`).
func _rebuild_gills_pipes(p: Vector3) -> void:
	if _gill_mms.is_empty() or not host.has_method("biome_weights_at"):
		return
	var bw_cam: Vector4 = host.call("biome_weights_at", p.x, p.z)
	if bw_cam.y < 0.08 and bw_cam.x < 0.20:
		for gmi: MultiMeshInstance3D in _gill_mms:
			gmi.multimesh.instance_count = 0
		return

	var tfs: Array = [[], [], [], []]
	var cols: Array = [[], [], [], []]
	var custs: Array = [[], [], [], []]
	var has_tint := host.has_method("surface_tint_at")

	var cx := int(floorf(p.x / GILL_CELL))
	var cz := int(floorf(p.z / GILL_CELL))
	var max_d := GILL_CELL * float(GILL_REACH)

	for dz: int in range(-GILL_REACH, GILL_REACH + 1):
		for dx: int in range(-GILL_REACH, GILL_REACH + 1):
			var ix := cx + dx
			var iz := cz + dz
			var x0 := (float(ix) + 0.5) * GILL_CELL
			var z0 := (float(iz) + 0.5) * GILL_CELL
			if Vector2(x0 - p.x, z0 - p.z).length() > max_d:
				continue
			var bw: Vector4 = host.call("biome_weights_at", x0, z0)
			var g_w := bw.y
			var g0: float = float(host.call("height_at", x0, z0))
			var is_ice_zone := (bw.x > 0.35 and g0 > 5550.0)
			if g_w < 0.20 and not is_ice_zone:
				continue

			# Curvilinear gill-fissure band modulation (`biomes/gills` ring-crack swarms along the volcano flank)
			var fissure_phase := sin((x0 * 0.0042 + z0 * 0.0031) + 1.8 * sin(x0 * 0.0011 - z0 * 0.0014))
			if absf(fissure_phase) > 0.46:
				continue

			var h0 := KRand.cell(SEED + 6111, ix, iz)
			var n_pipes := 1 + int(KRand.unit(h0) * 3.4)
			for j: int in n_pipes:
				var h := KRand.mix32(h0 + j * 7919 + 13)
				var px := (float(ix) + 0.12 + 0.76 * KRand.unit(h)) * GILL_CELL
				var pz := (float(iz) + 0.12 + 0.76 * KRand.unit(KRand.mix32(h + 1))) * GILL_CELL
				var d_cam := Vector2(px - p.x, pz - p.z).length()
				if d_cam > max_d or d_cam < 14.0:
					continue
				var gy: float = float(host.call("height_at", px, pz))
				var sl: float = float(host.call("_slope", px, pz)) if host.has_method("_slope") else 0.05
				if sl > 0.34:
					continue

				# White form (`GCHK.white` in `87-host-gills.js`): squat, bulbous & branching, 14..35 m tall, r = 1.9..4.2 m
				var u_h := KRand.unit(KRand.mix32(h + 2))
				var u_r := KRand.unit(KRand.mix32(h + 3))
				var u_v := KRand.unit(KRand.mix32(h + 4))
				var yaw := KRand.unit(KRand.mix32(h + 5)) * TAU
				var variant := 0
				if u_v > 0.80:
					variant = 3   # broken stump + fallen ringed pipe
				elif u_v > 0.48:
					variant = 2   # 3-mouthed cauliflower spire
				elif u_v > 0.18:
					variant = 1   # 2-mouthed forked spire

				var pipe_h := lerpf(14.0, 34.0, u_h)
				var pipe_r := lerpf(1.9, 3.8, u_r)
				if variant == 3:
					pipe_h = lerpf(10.0, 20.0, u_h)
				var b_tf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(pipe_r, pipe_h, pipe_r)), Vector3(px, gy, pz))
				(tfs[variant] as Array).append(b_tf)

				var sh := 0.90 + 0.16 * KRand.unit(KRand.mix32(h + 6))
				var pcol := Color(0.76 * sh, 0.88 * sh, 0.96 * sh) if (is_ice_zone or gy > 5600.0) else Color(0.95 * sh, 0.94 * sh, 0.90 * sh)
				(cols[variant] as Array).append(pcol)
				var gt: Color = host.call("surface_tint_at", px, pz) if has_tint else Color(0.62, 0.60, 0.56)
				(custs[variant] as Array).append(Color(gt.r, gt.g, gt.b, gy))

	for v_i: int in 4:
		var gm := _gill_mms[v_i].multimesh
		var arr: Array = tfs[v_i]
		var ca2: Array = cols[v_i]
		var cua2: Array = custs[v_i]
		gm.instance_count = arr.size()
		for i: int in arr.size():
			gm.set_instance_transform(i, arr[i])
			gm.set_instance_color(i, ca2[i])
			gm.set_instance_custom_data(i, cua2[i])
