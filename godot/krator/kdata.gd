# Shared decoding for Krator's exports: typed arrays ({type, n, b64}), column-major matrices, colours, data URLs,
# and three.js geometry records to Godot ArrayMesh. Conventions: biomes/GODOT.md and core/atmos/GODOT.md
# (metres, +Y up, x east, z south, right-handed: the same as Godot).
class_name KData
extends RefCounted

# a world's ground (ground_material): the page's own, the terrain without one
const GROUND_SHADERS := ["res://shaders/ground.gdshader", "res://shaders/terrain.gdshader"]


static func read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		push_error("krator: no file %s" % path)
		return null
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		push_error("krator: cannot read %s" % path)
		return null
	return JSON.parse_string(text)


static func raw(t: Dictionary) -> PackedByteArray:
	return Marshalls.base64_to_raw(t["b64"])


static func floats(t: Dictionary) -> PackedFloat32Array:
	if t["type"] != "Float32Array":
		push_error("krator: expected Float32Array, got %s" % t["type"])
	return raw(t).to_float32_array()


static func ints(t: Dictionary) -> PackedInt32Array:
	var b := raw(t)
	match t["type"]:
		"Uint32Array":
			return b.to_int32_array()
		"Uint16Array":
			var n: int = int(t["n"])
			var out := PackedInt32Array()
			out.resize(n)
			for i in n:
				out[i] = b.decode_u16(i * 2)
			return out
		_:
			push_error("krator: unexpected index type %s" % t["type"])
			return PackedInt32Array()


# a three.js column-major 4x4 at offset o: Basis takes the three columns, the fourth is the origin
static func mat4(m: PackedFloat32Array, o: int) -> Transform3D:
	return Transform3D(Basis(Vector3(m[o], m[o + 1], m[o + 2]), Vector3(m[o + 4], m[o + 5], m[o + 6]),
		Vector3(m[o + 8], m[o + 9], m[o + 10])), Vector3(m[o + 12], m[o + 13], m[o + 14]))


# '#rrggbb' or [r,g,b]; srgb=true converts display-space values (the atmosphere's convention) to linear
static func colour(v: Variant, srgb: bool) -> Color:
	var c := Color(1, 1, 1)
	if v is String and (v as String).begins_with("#"):
		c = Color.html(v)
	elif v is Array and (v as Array).size() >= 3:
		c = Color(float(v[0]), float(v[1]), float(v[2]))
	return c.srgb_to_linear() if srgb else c


static func texture_from_data_url(url: String) -> ImageTexture:
	var comma := url.find(",")
	if comma < 0:
		return null
	var bytes := Marshalls.base64_to_raw(url.substr(comma + 1))
	var img := Image.new()
	var err: Error = ERR_INVALID_DATA
	if url.begins_with("data:image/png"):
		err = img.load_png_from_buffer(bytes)
	elif url.begins_with("data:image/webp"):
		err = img.load_webp_from_buffer(bytes)
	else:
		err = img.load_jpg_from_buffer(bytes)
	if err != OK:
		push_warning("krator: texture decode failed (%d)" % err)
		return null
	_fill_clear(img)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func texture_from_file(path: String, role := "albedo", cooked := true) -> ImageTexture:
	if path == "" or not FileAccess.file_exists(path):
		return null
	if cooked:
		return KratorCook.texture_file(path, role)
	var eff := KratorCook.resolve_lfs_path(path)
	var bytes := FileAccess.get_file_as_bytes(eff)
	if bytes.is_empty() or (bytes.size() < 256 and bytes.size() >= 8 and bytes[0] == 0x76 and bytes[1] == 0x65 and bytes[2] == 0x72 and bytes[3] == 0x73):
		return null
	var img := Image.new()
	var ext := path.get_extension().to_lower()
	var err := img.load_webp_from_buffer(bytes) if ext == "webp" else (img.load_jpg_from_buffer(bytes) if ext in ["jpg", "jpeg"] else img.load_png_from_buffer(bytes))
	if err != OK:
		return null
	_fill_clear(img)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


# BIO.alphaTex fills a cut-out's clear texels with a grey (fillRGB) so its mipmaps do not pull black into the leaf edges
# and twig strokes; a PNG from the browser's canvas loses that fill (alpha 0 is stored black). Put back the mean colour
# of the solid texels where alpha < 48 (alphaTex's own test), else Godot's mipmaps outline every leaf and twig in black
static func _fill_clear(img: Image) -> void:
	if img.detect_alpha() == Image.ALPHA_NONE:
		return
	img.convert(Image.FORMAT_RGBA8)
	var d := img.get_data()
	var s := Vector3.ZERO
	var n := 0
	for o in range(0, d.size(), 4):
		if d[o + 3] >= 48:
			s += Vector3(d[o], d[o + 1], d[o + 2])
			n += 1
	if n == 0:
		return
	var r := int(s.x / n)
	var g := int(s.y / n)
	var b := int(s.z / n)
	for o in range(0, d.size(), 4):
		if d[o + 3] < 48:
			d[o] = r
			d[o + 1] = g
			d[o + 2] = b
	img.set_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d)


# A three.js geometry record ({position, normal, uv, color, index}) as an ArrayMesh surface.
# three's front faces wind counter-clockwise, Godot's clockwise: every triangle is reversed here.
# UVs are left as three wrote them (v up, image flipped on upload); the shaders flip v (see krator_uv in the shaders).
# origin is subtracted from positions (a LOD chunk's node sits at the chunk's centre).
static func array_mesh(g: Dictionary, material: Material, origin := Vector3.ZERO) -> ArrayMesh:
	var pos := floats(g["position"])
	var nv := pos.size() / 3
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var v3 := PackedVector3Array()
	v3.resize(nv)
	for i in nv:
		v3[i] = Vector3(pos[i * 3], pos[i * 3 + 1], pos[i * 3 + 2]) - origin
	arrays[Mesh.ARRAY_VERTEX] = v3
	if g.has("normal"):
		var nr := floats(g["normal"])
		var n3 := PackedVector3Array()
		n3.resize(nv)
		for i in nv:
			n3[i] = Vector3(nr[i * 3], nr[i * 3 + 1], nr[i * 3 + 2])
		arrays[Mesh.ARRAY_NORMAL] = n3
	if g.has("uv"):
		var uv := floats(g["uv"])
		var u2 := PackedVector2Array()
		u2.resize(nv)
		for i in nv:
			u2[i] = Vector2(uv[i * 2], uv[i * 2 + 1])
		arrays[Mesh.ARRAY_TEX_UV] = u2
	if g.has("color"):
		var cl := floats(g["color"])
		var size := cl.size() / nv   # three's colour attribute is rgb or rgba; the record does not say which
		var cc := PackedColorArray()
		cc.resize(nv)
		for i in nv:
			cc[i] = Color(cl[i * size], cl[i * size + 1], cl[i * size + 2], cl[i * size + 3] if size == 4 else 1.0)
		arrays[Mesh.ARRAY_COLOR] = cc
	var idx: PackedInt32Array
	if g.has("index"):
		idx = ints(g["index"])
	else:
		idx = PackedInt32Array()
		idx.resize(nv)
		for i in nv:
			idx[i] = i
	for t in range(0, idx.size() - 2, 3):
		var b := idx[t + 1]
		idx[t + 1] = idx[t + 2]
		idx[t + 2] = b
	arrays[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if material:
		m.surface_set_material(0, material)
	return m


# octahedral encoding of a unit vector into two floats (biomes/GODOT.md; decoded by oct_decode in atmos.gdshaderinc)
static func oct_encode(v: Vector3) -> Vector2:
	var l: float = abs(v.x) + abs(v.y) + abs(v.z)
	if l < 1e-8:
		return Vector2(0, 0)
	var p := Vector2(v.x / l, v.y / l)
	if v.z < 0.0:
		p = Vector2((1.0 - abs(p.y)) * (1.0 if p.x >= 0.0 else -1.0), (1.0 - abs(p.x)) * (1.0 if p.y >= 0.0 else -1.0))
	return p


# krator-heightfield (written by godot/tools/export_spike.py): a grid mesh with the spike's ground shader,
# a biome tile's ground (BIO.export's `ground`: the same grid, heights and water) as the same mesh, with water
# over the cells where it stands above the ground
static func ground(g: Dictionary, look = null) -> Node3D:
	var hf := {"format": "krator-biome ground", "nx": g["nx"], "nz": g["nz"], "step": g["step"], "x0": g["x0"], "z0": g["z0"],
		"heights": g["heights"], "water": g.get("water"), "surface": g.get("surface"), "_origin": g.get("_origin", [0.0, 0.0, 0.0])}
	var n := _grid(hf, look)
	var wm := water_sheet(g)
	if wm:
		n.add_child(wm)
	return n


# BIO.export's ground water (waterH on the ground's grid): a quad per wet cell at its own level, or null
static func water_sheet(g: Dictionary) -> MeshInstance3D:
	if g.get("water") is Dictionary and (g["water"] as Dictionary).get("type") == "Float32Array":   # core/export's terrain writes water: null where the build has none
		var w := floats(g["water"])
		var h := floats(g["heights"])
		# a quad per grid cell with a wet corner, each corner at its own water level (a dry corner takes the cell's
		# wet mean), so a brook or a tarn stays where it is instead of one sheet across the tile
		var nx: int = int(g["nx"])
		var nz: int = int(g["nz"])
		var st: float = float(g["step"])
		var x0: float = float(g["x0"])
		var z0: float = float(g["z0"])
		var st_mesh := SurfaceTool.new()
		st_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
		var cells := 0
		for j in nz - 1:
			for i in nx - 1:
				var ids := [j * nx + i, j * nx + i + 1, (j + 1) * nx + i + 1, (j + 1) * nx + i]
				var sum := 0.0
				var k := 0
				for id in ids:
					if w[id] > h[id] + 0.01:
						sum += w[id]
						k += 1
				if k == 0:
					continue
				cells += 1
				var p := []
				for c in 4:
					var id: int = ids[c]
					var y: float = w[id] if w[id] > h[id] + 0.01 else sum / k
					p.append(Vector3(x0 + (i + (1 if c == 1 or c == 2 else 0)) * st, y, z0 + (j + (1 if c >= 2 else 0)) * st))
				for v in [p[0], p[2], p[1], p[0], p[3], p[2]]:
					st_mesh.set_normal(Vector3.UP)
					st_mesh.add_vertex(v)
		if cells > 0:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.12, 0.22, 0.26, 0.75)
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.roughness = 0.08
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			var wm := MeshInstance3D.new()
			wm.name = "Water"
			wm.mesh = st_mesh.commit()
			wm.material_override = mat
			wm.set_meta("krator", {"note": "a quad per wet cell (%d of %d)" % [cells, (nx - 1) * (nz - 1)]})
			return wm
	return null


static func heightfield(path: String, look = null) -> Node3D:
	var hf = read_json(path)
	if not (hf is Dictionary):
		return null
	return _grid(hf, look)


# look: the stage's ground (KSTAGE.ground) on the same grid: per-sample uvs and colours and the page's ground material
static func _grid(hf: Dictionary, look = null) -> Node3D:
	var nx: int = int(hf["nx"])
	var nz: int = int(hf["nz"])
	var step: float = float(hf["step"])
	var x0: float = float(hf["x0"])
	var z0: float = float(hf["z0"])
	var h := floats(hf["heights"])
	var lk: Dictionary = look if look is Dictionary and int(look.get("nx", -1)) == nx and int(look.get("nz", -1)) == nz else {}
	var UV := floats(lk["uv"]) if lk.has("uv") and lk["uv"] != null else PackedFloat32Array()
	var CO := floats(lk["colour"]) if lk.has("colour") and lk["colour"] != null else PackedFloat32Array()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in nz:
		for i in nx:
			var s := j * nx + i
			if UV.size() > 0:
				st.set_uv(Vector2(UV[s * 2], UV[s * 2 + 1]))
			else:
				st.set_uv(Vector2((float(i) + 0.5) / float(nx), (float(j) + 0.5) / float(nz)))
			if CO.size() > 0:
				st.set_color(Color(CO[s * 3], CO[s * 3 + 1], CO[s * 3 + 2]))
			st.add_vertex(Vector3(x0 + i * step, h[s], z0 + j * step))
	for j in nz - 1:
		for i in nx - 1:
			var a := j * nx + i
			# clockwise seen from above (+Y): Godot's front face
			st.add_index(a); st.add_index(a + 1); st.add_index(a + nx)
			st.add_index(a + 1); st.add_index(a + nx + 1); st.add_index(a + nx)
	st.generate_normals()
	var mesh := st.commit()
	var mat := ground_material(lk, CO.size() > 0)
	var surf_b := {}
	if not lk.has("material"):
		surf_b = _bind_terrain_surface(mat, hf, nx, nz, step, h)
	mesh.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.name = "Terrain"
	mi.mesh = mesh
	mi.set_meta("krator", {"format": hf["format"], "step": step, "nx": nx, "nz": nz})
	mi.set_meta("grid", {"h": h, "nx": nx, "nz": nz, "x0": x0, "z0": z0, "step": step,
		"ar": surf_b.get("ar", PackedByteArray()), "nc": surf_b.get("nc", PackedByteArray()),
		"s3_ms": surf_b.get("s3_ms", 0.0), "s3_bytes": surf_b.get("s3_bytes", 0),
		"s3_dims": surf_b.get("s3_dims", Vector2i(nx, nz))})
	return mi


# the stage's ground material (look: KSTAGE.ground) for a grid mesh, or the open-world PBR terrain shader without one
static func ground_material(lk: Dictionary, has_colours: bool) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	if lk.has("material"):   # the page's own ground: its texture, colour and vertex colours
		var m: Dictionary = lk["material"]
		mat.shader = load(GROUND_SHADERS[0])
		if m.get("map") != null:
			var mp := str(m["map"])
			var mtex: Texture2D = texture_from_data_url(mp) if mp.begins_with("data:") else texture_from_file(str(lk.get("_dir", "")).path_join(mp))
			if mtex != null:
				mat.set_shader_parameter("map_tex", mtex)
				mat.set_shader_parameter("has_map", true)
		mat.set_shader_parameter("colour", colour(m.get("colour", "#ffffff"), false))
		var rp: Array = m.get("repeat", [1, 1])
		var of: Array = m.get("offset", [0, 0])
		mat.set_shader_parameter("uv_repeat", Vector2(float(rp[0]), float(rp[1])))
		mat.set_shader_parameter("uv_offset", Vector2(float(of[0]), float(of[1])))
		mat.set_shader_parameter("flip_v", bool(m.get("flipY", true)))
		mat.set_shader_parameter("use_vc", has_colours and bool(m.get("vertexColours", false)))
	else:
		mat.shader = load(GROUND_SHADERS[1])
	return mat


# Populate terrain.gdshader's smooth normal + multi-ring cavity AO + wetness texture and WORLD.ground albedo + rock texture.
# Uses core/world 94's exported RGBA8 surface maps when present, and synthesizes both from heights + water otherwise so
# pre-existing chunks on disk and standalone heightfields still get smooth texel normals, gully cavity AO, and cliff rock.
static func _bind_terrain_surface(mat: ShaderMaterial, hf: Dictionary, nx: int, nz: int, step: float, h: PackedFloat32Array) -> Dictionary:
	if nx < 2 or nz < 2 or h.size() < nx * nz:
		return {}
	var org := [0.0, 0.0, 0.0]
	if hf.get("_origin") is Array and (hf["_origin"] as Array).size() == 3:
		org = [float(hf["_origin"][0]), float(hf["_origin"][1]), float(hf["_origin"][2])]
	mat.set_shader_parameter("case_origin", Vector3(org[0], org[1], org[2]))
	mat.set_shader_parameter("macro_origin", Vector2(fposmod(org[0], 32000.0), fposmod(org[2], 32000.0)))
	mat.set_shader_parameter("detail_origin", Vector2(fposmod(org[0], 4000.0), fposmod(org[2], 4000.0)))
	mat.set_shader_parameter("grid_step", step)
	var n := nx * nz
	var surf = hf.get("surface")
	var ar := PackedByteArray()
	var nc := PackedByteArray()
	var from_export := false
	if surf is Dictionary and surf.get("albedoRock") is Dictionary and surf.get("normalCav") is Dictionary:
		ar = raw(surf["albedoRock"])
		nc = raw(surf["normalCav"])
		from_export = ar.size() == n * 4 and nc.size() == n * 4
	if not from_export:
		var w := floats(hf["water"]) if hf.get("water") is Dictionary and (hf["water"] as Dictionary).get("type") == "Float32Array" else PackedFloat32Array()
		var has_w := w.size() >= n
		ar.resize(n * 4)
		nc.resize(n * 4)
		var inv_s := 1.0 / maxf(step, 0.25)
		for j in nz:
			var jm1 := maxi(j - 1, 0)
			var jp1 := mini(j + 1, nz - 1)
			var jm3 := maxi(j - 3, 0)
			var jp3 := mini(j + 3, nz - 1)
			var dy := float(jp1 - jm1) * step
			for i in nx:
				var im1 := maxi(i - 1, 0)
				var ip1 := mini(i + 1, nx - 1)
				var im3 := maxi(i - 3, 0)
				var ip3 := mini(i + 3, nx - 1)
				var s := j * nx + i
				var o := s * 4
				var hs := h[s]
				var m1 := 0.25 * (h[j * nx + im1] + h[j * nx + ip1] + h[jm1 * nx + i] + h[jp1 * nx + i]) - hs
				var m3 := 0.25 * (h[j * nx + im3] + h[j * nx + ip3] + h[jm3 * nx + i] + h[jp3 * nx + i]) - hs
				var conc := maxf(0.0, m1 * inv_s * 1.35) + maxf(0.0, m3 * inv_s * 0.45)
				var conv := maxf(0.0, -m1 * inv_s * 0.35)
				var macro_cav := clampf(1.0 - conc * 0.55 + conv * 0.08, 0.32, 1.0)
				var dx := float(ip1 - im1) * step
				var hx := (h[j * nx + ip1] - h[j * nx + im1]) / maxf(dx, 0.25)
				var hz := (h[jp1 * nx + i] - h[jm1 * nx + i]) / maxf(dy, 0.25)
				var nl := sqrt(hx * hx + 1.0 + hz * hz)
				var ny := 1.0 / nl
				var slope := 1.0 - clampf(ny, 0.0, 1.0)
				var wet := 0.0
				if has_w and w[s] > -1e7:
					wet = clampf((5.0 - (hs - w[s])) / 5.5, 0.0, 1.0)
				wet = maxf(wet, clampf(conc * 0.45 * (1.0 - smoothstep(0.2, 0.5, slope)), 0.0, 0.65))
				nc[o] = clampi(int(roundf(((-hx / nl) * 0.5 + 0.5) * 255.0)), 0, 255)
				nc[o + 1] = clampi(int(roundf(((-hz / nl) * 0.5 + 0.5) * 255.0)), 0, 255)
				nc[o + 2] = clampi(int(roundf(macro_cav * 255.0)), 48, 255)
				nc[o + 3] = clampi(int(roundf(wet * 255.0)), 0, 255)
				var rock := smoothstep(0.16, 0.44, slope)
				var up := clampf((hs + 400.0) / 3200.0, 0.0, 1.0)
				var c_val := Vector3(0.17, 0.21, 0.11).lerp(Vector3(0.26, 0.24, 0.16), up)
				var c_crest := c_val.lerp(Vector3(0.33, 0.30, 0.22), clampf(conv * 2.2, 0.0, 0.65))
				var c_damp := c_crest.lerp(Vector3(0.10, 0.12, 0.08), wet * 0.55)
				var c_rock := Vector3(0.28, 0.25, 0.22).lerp(Vector3(0.36, 0.33, 0.30), up)
				var c_lin := c_damp.lerp(c_rock, rock * 0.85)
				if hs > 3600.0:
					var sn := smoothstep(3600.0, 4500.0, hs) * (1.0 - smoothstep(0.30, 0.58, slope))
					c_lin = c_lin.lerp(Vector3(0.78, 0.82, 0.86), sn)
					rock *= 1.0 - sn * 0.8
				var sr := Color(c_lin.x, c_lin.y, c_lin.z, 1.0).linear_to_srgb()
				ar[o] = clampi(int(roundf(sr.r * 255.0)), 0, 255)
				ar[o + 1] = clampi(int(roundf(sr.g * 255.0)), 0, 255)
				ar[o + 2] = clampi(int(roundf(sr.b * 255.0)), 0, 255)
				ar[o + 3] = clampi(int(roundf(rock * 255.0)), 0, 255)
	var img_ar := Image.create_from_data(nx, nz, false, Image.FORMAT_RGBA8, ar)
	var nc_tex_w := nx
	var nc_tex_h := nz
	var nc_upload := nc
	var s3_ms := 0.0
	if step >= 32.0 and nx >= 8 and nz >= 8:
		var t_s3 := Time.get_ticks_usec()
		nc_upload = _build_s3_subgrid_nc(nc, ar, h, nx, nz, step, float(hf["x0"]) + org[0], float(hf["z0"]) + org[2])
		nc_tex_w = nx * 2 - 1
		nc_tex_h = nz * 2 - 1
		s3_ms = float(Time.get_ticks_usec() - t_s3) / 1000.0
	var img_nc := Image.create_from_data(nc_tex_w, nc_tex_h, false, Image.FORMAT_RGBA8, nc_upload)
	mat.set_shader_parameter("ar_dims", Vector2(float(nx), float(nz)))
	mat.set_shader_parameter("nc_dims", Vector2(float(nc_tex_w), float(nc_tex_h)))
	mat.set_shader_parameter("albedo_rock_tex", ImageTexture.create_from_image(img_ar))
	mat.set_shader_parameter("normal_cav_tex", ImageTexture.create_from_image(img_nc))
	mat.set_shader_parameter("has_surface_tex", true)
	mat.set_meta("surface_from", "export+s3" if (from_export and nc_tex_w > nx) else ("export" if from_export else "synthesized"))
	return {"ar": ar, "nc": nc, "s3_ms": s3_ms, "s3_bytes": nc_upload.size(), "s3_dims": Vector2i(nc_tex_w, nc_tex_h)}


# Stage 4 (S3): Build a 2x denser (2*nx-1 by 2*nz-1, 32 m texels on 64 m chunks) normal-and-crease map on the chunk thread.
# Preserves exact exported normals at grid vertices while resolving sub-grid 32-90 m downslope erosional rills and creases.
static func _build_s3_subgrid_nc(nc: PackedByteArray, ar: PackedByteArray, _h: PackedFloat32Array,
		nx: int, nz: int, step: float, wx0: float, wz0: float) -> PackedByteArray:
	var n2x := nx * 2 - 1
	var n2z := nz * 2 - 1
	var img_up := Image.create_from_data(nx, nz, false, Image.FORMAT_RGBA8, nc)
	img_up.resize(n2x, n2z, Image.INTERPOLATE_CUBIC)
	var out := img_up.get_data()

	var half_s := step * 0.5
	var w_wrap_x := fposmod(wx0, 16000.0)
	var w_wrap_z := fposmod(wz0, 16000.0)

	for j0 in nz:
		var j1 := mini(j0 + 1, nz - 1)
		var r0 := j0 * nx
		var r1 := j1 * nx
		var j2_end := 1 if j0 == nz - 1 else 2
		for i0 in nx:
			var o00 := (r0 + i0) * 4
			if nc[o00 + 3] >= 250:
				var d_w := (j0 * 2 * n2x + i0 * 2) * 4
				out[d_w + 3] = 255
			var i1 := mini(i0 + 1, nx - 1)
			var rk_max := maxi(maxi(int(ar[o00 + 3]), int(ar[(r0 + i1) * 4 + 3])),
				maxi(int(ar[(r1 + i0) * 4 + 3]), int(ar[(r1 + i1) * 4 + 3])))
			if rk_max <= 42:
				continue
			var amp_rk := clampf(float(rk_max - 42) / 145.0, 0.0, 1.0) * 0.21
			var i2_end := 1 if i0 == nx - 1 else 2
			for dj in j2_end:
				var j2 := j0 * 2 + dj
				var wz := w_wrap_z + float(j2) * half_s
				var row_out := j2 * n2x * 4
				for di in i2_end:
					var i2 := i0 * 2 + di
					var dst := row_out + i2 * 4
					if out[dst + 3] >= 235:
						continue
					var fnx := float(out[dst]) * 0.007843137 - 1.0
					var fnz := float(out[dst + 1]) * 0.007843137 - 1.0
					var slp2 := fnx * fnx + fnz * fnz
					if slp2 <= 0.015:
						continue
					var inv_slp := 1.0 / sqrt(slp2)
					var wx := w_wrap_x + float(i2) * half_s
					var px := -fnz * inv_slp
					var pz := fnx * inv_slp
					var across := wx * px + wz * pz
					var along := (wx * fnx + wz * fnz) * inv_slp
					var mw := along * 0.0022 + wx * 0.0006
					var meander := (absf((mw - floorf(mw)) * 4.0 - 2.0) - 1.0) * 14.0
					var u1 := (across + meander) * 0.0115
					var s1 := (u1 - floorf(u1)) * 2.0 - 1.0
					var u2 := (across - meander * 0.6) * 0.0235
					var s2 := (u2 - floorf(u2)) * 2.0 - 1.0
					var t1 := 1.0 - absf(s1)
					var t2 := 1.0 - absf(s2)
					var d_rill := clampf(s1 * 5.0, -1.0, 1.0) * t1 * 0.65 + clampf(s2 * 5.0, -1.0, 1.0) * t2 * 0.35
					var trough := maxf(0.0, t1 * 0.65 + t2 * 0.35 - 0.45)
					var amp := amp_rk * minf(1.0 / inv_slp * 1.4, 0.85)
					fnx = clampf(fnx + px * d_rill * amp, -0.98, 0.98)
					fnz = clampf(fnz + pz * d_rill * amp, -0.98, 0.98)
					out[dst] = clampi(int((fnx * 0.5 + 0.5) * 255.0 + 0.5), 0, 255)
					out[dst + 1] = clampi(int((fnz * 0.5 + 0.5) * 255.0 + 0.5), 0, 255)
					out[dst + 2] = clampi(int(float(out[dst + 2]) - trough * amp * 165.0 + 0.5), 36, 255)
	return out


static func height_at(hf_node: Node3D, x: float, z: float) -> float:
	if hf_node != null and hf_node.has_meta("field"):   # a krator-field (krator/field_import.gd): sampled as the page does
		return (hf_node.get_meta("field") as KField).h(x, z)
	if hf_node == null or not hf_node.has_meta("grid"):
		return 0.0
	var g: Dictionary = hf_node.get_meta("grid")
	var h: PackedFloat32Array = g["h"]
	var nx: int = g["nx"]
	var nz: int = g["nz"]
	var fx: float = clamp((x - g["x0"]) / g["step"], 0.0, nx - 1.001)
	var fz: float = clamp((z - g["z0"]) / g["step"], 0.0, nz - 1.001)
	var i := int(fx)
	var j := int(fz)
	var u := fx - i
	var v := fz - j
	var a := lerpf(h[j * nx + i], h[j * nx + i + 1], u)
	var b := lerpf(h[(j + 1) * nx + i], h[(j + 1) * nx + i + 1], u)
	return lerpf(a, b, v)
