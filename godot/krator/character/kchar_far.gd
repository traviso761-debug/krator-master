extends RefCounted
## A crowd figure's FAR MESH (tests/perf/crowd_stress.gd): one skinned mesh in place of the figure's ten to fourteen.
## A crowd figure (KCharFigure, crowd_lite) is about 45,000 triangles in 11 MeshInstance3D and 14 draw calls at any distance,
## and each of its meshes takes the skeleton's pose again when it moves. Past a few tens of metres none of that shows. The
## far mesh is the same figure on the same skeleton, built once from its live meshes after `apply`:
##   - every worn piece's surfaces decimated (ImporterMesh's LODs, meshoptimizer; the topology cached per mesh and surface,
##     so a crowd pays for each piece once), the eyes, brows, lashes and teeth left out
##   - the skin's regions hidden under the clothes (kchar_skin.gdshader's hide_tex by CUSTOM0.x) dropped, so no skin shows
##     through a decimated robe
##   - each vertex coloured from its surface's texture at its UV (a 48 px copy, so a stripe reads and a weave does not
##     sparkle) times the surface's tint, in linear light
##   - a coat's skirts bound to the legs (_with_legs), so it takes none of the cloth's own joints, and what the coat covers
##     drawn in under it (UNDER)
##   - one surface, one material (vertex colour), one Skin whose binds are the bones the kept vertices use
## A figure whose meshes have blend shapes (a crowd's child, shaped by its age) is built as they weigh on it.
## It follows the clips as the full figure does; it does not take the cloth chains' solve, the garments' push off the body,
## fur shells or the gaze: the things that do not read at its distance. krator/sim_crowd.gd swaps it in past `far_mesh_dist`.
const TARGET := 0.10           # of the body's triangles kept (the LOD nearest this; never under MIN_TRIS)
const TARGET_WORN := 0.24      # of a worn piece's (a skirt, a headdress, a basket: thin cloth and small shapes fall apart sooner than the body does)
const MIN_TRIS := 320
const TEX_PX := 48
const BOW := 0.35              # metres (_topology)
const UNDER := 0.03            # metres trousers are drawn in under a coat, from its hem up (kc_push's kcS); the skin in them twice that

static var _topo := {}         # "mesh rid|surface" -> the decimated, compacted arrays
static var _hang := {}         # mesh rid -> its cloth's joints (_hangs)
static var _tex := {}          # texture rid -> its small linear Image
static var _mat: StandardMaterial3D = null
static var _skins := {}        # a skin's binds as text -> the one Skin every far mesh with those binds takes (a shared skeleton then feeds them all from one upload)
static var stats := {"built": 0, "ms": 0, "topo": 0, "tris_in": 0, "tris_out": 0}


static func material() -> StandardMaterial3D:
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.vertex_color_use_as_albedo = true
		_mat.vertex_color_is_srgb = false
		_mat.roughness = 0.86
		_mat.metallic_specular = 0.25
		_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _mat


## the decimated topology of one surface: {v, n, uv, bones (4 a vertex), weights, c0 (CUSTOM0.x a vertex, or empty), idx, shapes (a
## blend shape's {v, n}, each as v and n are)}. `bow`: heights between which the decimation is shown the piece bowed forward (a
## coat's skirts, the hips to the ankles): it keeps no more of a straight robe than a waist and a hem, and that does not bend
## over a lap
static func _topology(mesh: Mesh, s: int, target: float = TARGET, bow := Vector2.ZERO) -> Dictionary:
	var key := "%d|%d|%d" % [mesh.get_rid().get_id(), s, int(target * 100.0)]
	if _topo.has(key):
		return _topo[key]
	var a := mesh.surface_get_arrays(s)
	var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var nv := verts.size()
	var out := {}
	if nv == 0 or a[Mesh.ARRAY_BONES] == null:
		_topo[key] = out
		return out
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	if idx.is_empty():
		idx.resize(nv)
		for i in nv:
			idx[i] = i
	var tris_in := idx.size() / 3
	# the LODs, on the positions, normals and skin alone
	var im := ImporterMesh.new()
	var plain := []
	plain.resize(Mesh.ARRAY_MAX)
	plain[Mesh.ARRAY_VERTEX] = verts
	if bow.x > bow.y:
		var bowed := verts.duplicate()
		for i in nv:
			bowed[i].z += BOW * sin(PI * clampf((bow.x - verts[i].y) / (bow.x - bow.y), 0.0, 1.0))
		plain[Mesh.ARRAY_VERTEX] = bowed
	plain[Mesh.ARRAY_NORMAL] = a[Mesh.ARRAY_NORMAL]
	plain[Mesh.ARRAY_INDEX] = idx
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, plain)
	im.generate_lods(60.0, 60.0, [])
	var want := maxi(MIN_TRIS, int(float(tris_in) * target))
	var pick := idx
	# the LOD nearest the target, and never under two thirds of it: a piece cut past its target is the one that falls apart
	for l in im.get_surface_lod_count(0):
		var li := im.get_surface_lod_indices(0, l)
		var lt := li.size() / 3
		if lt >= pick.size() / 3:
			continue
		if lt >= want or (lt * 3 >= want * 2 and pick.size() / 3 > want * 2):
			pick = li
		if lt <= want:
			break
	# compact: only the vertices the kept triangles use
	var remap := PackedInt32Array()
	remap.resize(nv)
	remap.fill(-1)
	var keep := PackedInt32Array()
	var nidx := PackedInt32Array()
	nidx.resize(pick.size())
	for i in pick.size():
		var o := pick[i]
		if remap[o] < 0:
			remap[o] = keep.size()
			keep.append(o)
		nidx[i] = remap[o]
	var norms: PackedVector3Array = a[Mesh.ARRAY_NORMAL] if a[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
	var uvs: PackedVector2Array = a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]
	var wts: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
	var per := bones.size() / nv          # 4, or 8 a vertex
	var c0 = a[Mesh.ARRAY_CUSTOM0]
	var c0n := 0
	if c0 != null and nv > 0:
		c0n = (c0 as Array).size() / nv if c0 is Array else c0.size() / nv
	var kv := PackedVector3Array()
	var kn := PackedVector3Array()
	var ku := PackedVector2Array()
	var kb := PackedInt32Array()
	var kw := PackedFloat32Array()
	var kc := PackedFloat32Array()
	var n := keep.size()
	kv.resize(n)
	kn.resize(n)
	ku.resize(n)
	kb.resize(n * 4)
	kw.resize(n * 4)
	if c0n > 0:
		kc.resize(n)
	for j in n:
		var o := keep[j]
		kv[j] = verts[o]
		kn[j] = norms[o] if o < norms.size() else Vector3.UP
		ku[j] = uvs[o] if o < uvs.size() else Vector2.ZERO
		if per == 4:
			var tot := 0.0
			for q in 4:
				kb[j * 4 + q] = bones[o * 4 + q]
				kw[j * 4 + q] = wts[o * 4 + q]
				tot += wts[o * 4 + q]
			if tot > 1e-6:
				for q in 4:
					kw[j * 4 + q] /= tot
		else:
			# the four heaviest of eight
			var used := [false, false, false, false, false, false, false, false]
			var tot8 := 0.0
			for q in 4:
				var bi := -1
				var bw := -1.0
				for r in per:
					if not used[r] and wts[o * per + r] > bw:
						bw = wts[o * per + r]
						bi = r
				used[bi] = true
				kb[j * 4 + q] = bones[o * per + bi]
				kw[j * 4 + q] = maxf(bw, 0.0)
				tot8 += maxf(bw, 0.0)
			if tot8 > 1e-6:
				for q in 4:
					kw[j * 4 + q] /= tot8
		if c0n > 0:
			kc[j] = float(c0[o * c0n])
	var shapes: Array = []
	if mesh is ArrayMesh and (mesh as ArrayMesh).get_blend_shape_count() > 0:
		for b: Array in mesh.surface_get_blend_shape_arrays(s):
			var bv: PackedVector3Array = b[Mesh.ARRAY_VERTEX]
			var bn: PackedVector3Array = b[Mesh.ARRAY_NORMAL]
			var sv := PackedVector3Array()
			var sn := PackedVector3Array()
			sv.resize(n)
			sn.resize(n)
			for j in n:
				sv[j] = bv[keep[j]]
				sn[j] = bn[keep[j]]
			shapes.append({"v": sv, "n": sn})
	out = {"v": kv, "n": kn, "uv": ku, "bones": kb, "weights": kw, "c0": kc, "idx": nidx, "tris_in": tris_in, "shapes": shapes}
	_topo[key] = out
	stats["topo"] += 1
	return out


## a coat's skirts, a robe, a cape: what hangs on cloth joints, given to the legs as trousers are: from the hip joints down the
## thighs and the shins, the two sides mixed across the middle. Left to the hips alone it was a stiff tube that stood out
## behind whoever sat, and a walker's knees came through its front
const LEGS := ["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg"]
const LAP_TOP := Vector2(-0.05, 0.12)       # metres below the hip joints between which the cloth goes over to the thighs
const LAP_KNEE := Vector2(-0.05, 0.10)      # below the knees, to the shins
const LAP_SIDE := 1.3                       # times a hip joint's distance from the middle: past it all one leg's


## a piece's cloth joints: the bind of each -> the bind of the joint it hangs from (what hangs from the head stays with it)
static func _hangs(skin: Skin, skeleton: Skeleton3D, base_n: int, up: PackedInt32Array) -> Dictionary:
	var k_of := {}
	for k in skin.get_bind_count():
		k_of[skin.get_bind_bone(k)] = k
	var out := {}
	for b: int in k_of:
		if b >= base_n and b < up.size() and k_of.has(up[b]) and skeleton.get_bone_name(up[b]) != "Head":
			out[k_of[b]] = int(k_of[up[b]])
	return out


## `T`'s weights on the joints of `hangs` over to the legs, whose joints are at `at` (LEGS) and are -1 to -4 in T's bones
static func _with_legs(T: Dictionary, hangs: Dictionary, at: PackedVector3Array) -> void:
	var v: PackedVector3Array = T["v"]
	var b: PackedInt32Array = T["bones"]
	var w: PackedFloat32Array = T["weights"]
	var mid := (at[0] + at[1]) * 0.5
	var out := (at[0] - at[1]) * 0.5                 # from the middle to the left hip joint
	var wide := out.length() * LAP_SIDE
	out = out.normalized()
	var knee_y := (at[2].y + at[3].y) * 0.5
	for j in v.size():
		var o := j * 4
		var hung := 0.0          # its weight on the cloth's joints, and which of its four they are
		var on := 0
		for q in 4:
			if w[o + q] > 0.0 and hangs.has(b[o + q]):
				hung += w[o + q]
				on |= 1 << q
				b[o + q] = hangs[b[o + q]]
		var down := mid.y - v[j].y
		if hung <= 0.0 or down <= LAP_TOP.x:
			continue
		var thigh := smoothstep(LAP_TOP.x, LAP_TOP.y, down)
		var shin := smoothstep(LAP_KNEE.x, LAP_KNEE.y, knee_y - v[j].y)
		var left := smoothstep(-wide, wide, (v[j] - mid).dot(out))
		var legs := [left * (1.0 - shin), (1.0 - left) * (1.0 - shin), left * shin, (1.0 - left) * shin]
		if hung * thigh > 0.99:
			for e in 4:
				b[o + e] = -1 - e
				w[o + e] = legs[e]
			continue
		# between: the four heaviest of both
		var got := {}
		for q in 4:
			if w[o + q] > 0.0:
				got[b[o + q]] = float(got.get(b[o + q], 0.0)) + w[o + q] * (1.0 - thigh if on & (1 << q) else 1.0)
		for e in 4:
			got[-1 - e] = hung * thigh * legs[e]
		var ks := got.keys()
		ks.sort_custom(func(m: int, n: int) -> bool: return got[m] > got[n])
		ks.resize(mini(4, ks.size()))
		var tot := 0.0
		for k: int in ks:
			tot += got[k]
		for q in 4:
			b[o + q] = ks[q] if q < ks.size() else 0
			w[o + q] = float(got[ks[q]]) / tot if q < ks.size() else 0.0
	T["bones"] = b
	T["weights"] = w


## whether the near figure's shader draws a garment in under a coat (kc_push's kcS)
static func _drawn_in(m: ShaderMaterial) -> bool:
	var v: Variant = m.get_shader_parameter("kcS")
	return v != null and float(v) > 0.0


## a topology's vertices and normals as this figure's blend shapes leave them: [v, n]
static func _shaped(T: Dictionary, mi: MeshInstance3D, mode: int) -> Array:
	var v: PackedVector3Array = T["v"]
	var n: PackedVector3Array = T["n"]
	if (T["shapes"] as Array).is_empty():
		return [v, n]
	var out_v := v.duplicate()      # (the topology is every figure's that wears the piece)
	var out_n := n.duplicate()
	for k in (T["shapes"] as Array).size():
		var x := mi.get_blend_shape_value(k)
		if x == 0.0:
			continue
		var sv: PackedVector3Array = T["shapes"][k]["v"]
		var sn: PackedVector3Array = T["shapes"][k]["n"]
		var whole := mode == Mesh.BLEND_SHAPE_MODE_NORMALIZED      # the shape itself, or its offsets
		for j in v.size():
			out_v[j] += x * (sv[j] - v[j] if whole else sv[j])
			out_n[j] += x * (sn[j] - n[j] if whole else sn[j])
	return [out_v, out_n]


## a texture's small copy in linear light (null for none)
static func _small(tex: Texture2D) -> Image:
	if tex == null:
		return null
	var k := tex.get_rid().get_id()
	if _tex.has(k):
		return _tex[k]
	var img := tex.get_image()
	if img != null and not img.is_empty():
		img = img.duplicate()
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		img.resize(TEX_PX, TEX_PX, Image.INTERPOLATE_LANCZOS)
		img.srgb_to_linear()
	else:
		img = null
	_tex[k] = img
	return img


## the far mesh of a dressed figure (after `apply`), parented to its skeleton, hidden; null when it has nothing to draw
static func build(fig: Node) -> MeshInstance3D:
	var t0 := Time.get_ticks_usec()
	var skeleton: Skeleton3D = fig.get("skeleton")
	var live: Dictionary = fig.get("_live")
	var V := PackedVector3Array()
	var Nn := PackedVector3Array()
	var C := PackedColorArray()
	var B := PackedInt32Array()
	var W := PackedFloat32Array()
	var I := PackedInt32Array()
	var skin := Skin.new()
	var bind_of := {}            # "bone|pose" -> the merged bind's index
	# the joints a far figure is not posed by (fingers, the face, a garment's cloth chain): their vertices ride the nearest
	# joint above that is (the hand, the head, the spine), so the merged skin has a few dozen binds, not two hundred
	var nb := skeleton.get_bone_count()
	var base_n: int = ((fig.get("skel") as Dictionary)["joints"] as Array).size()
	var up := PackedInt32Array()
	up.resize(nb)
	for bi in nb:
		var t := bi
		while t >= 0:
			var nm := skeleton.get_bone_name(t)
			if t < base_n and not nm.begins_with("face_") and not (nm.contains("Hand") and not nm.ends_with("Hand")):
				break
			t = skeleton.get_bone_parent(t)
		up[bi] = t if t >= 0 else bi
	# the legs' joints, and where they are in the pose the garments are made in
	var binds: Dictionary = fig.get("_binds")
	var leg_b := PackedInt32Array()
	var leg_at := PackedVector3Array()
	var leg_0 := PackedVector3Array()          # and on the body as it was built, which a piece's own vertices fit: a child's are lower
	var moved: Array = (fig.get("morph") as Dictionary).get("d", [])
	for nm: String in LEGS:
		var lb := skeleton.find_bone(nm)
		if binds.has(lb):
			leg_b.append(lb)
			leg_at.append((binds[lb] as Transform3D).affine_inverse().origin)
			leg_0.append(leg_at[-1] - (moved[lb] as Vector3 if lb < moved.size() else Vector3.ZERO))
	var leg_mid := (leg_at[0].x + leg_at[1].x) * 0.5 if leg_at.size() == 4 else 0.0
	var leg_reach := absf(leg_at[0].x - leg_mid) * 3.0 if leg_at.size() == 4 else 0.0
	var bow := Vector2(leg_at[0].y, 2.0 * leg_at[2].y - leg_at[0].y) if leg_at.size() == 4 else Vector2.ZERO      # (the ankles: a shin is a thigh long)
	var bow_0 := Vector2(leg_0[0].y, 2.0 * leg_0[2].y - leg_0[0].y) if leg_0.size() == 4 else Vector2.ZERO
	# the hem of a coat worn over trousers (INF: none such): it lies closer on them, decimated, than they on the leg
	var hem := INF
	for pm: ShaderMaterial in fig.get("_push_mats"):
		if leg_at.size() == 4 and _drawn_in(pm):
			hem = minf(hem, maxf(leg_at[2].y, bow.x - float(pm.get_shader_parameter("kcSH")) * (bow.x - bow.y)))
	for id: String in live:
		var mi := live[id] as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null or mi.skin == null:
			continue
		var part: Dictionary = mi.get_meta("part") if mi.has_meta("part") else {}
		if String(part.get("role", "")) in ["eyes", "eyebrows", "lashes", "teeth"]:
			continue
		# the full mesh, though the figure may be wearing its middle one (kchar_mid.gd) just now
		var full: Mesh = mi.get_meta("mid_full") if mi.has_meta("mid_full") else mi.mesh
		# the piece's binds onto the merged skin
		var k_of_bone := {}
		for k0 in mi.skin.get_bind_count():
			k_of_bone[mi.skin.get_bind_bone(k0)] = k0
		var rid := full.get_rid().get_id()
		if not _hang.has(rid):
			_hang[rid] = _hangs(mi.skin, skeleton, base_n, up) if leg_at.size() == 4 else {}
		var hangs: Dictionary = _hang[rid]
		for s in full.get_surface_count():
			var mat := mi.get_surface_override_material(s)
			if mat == null:
				mat = full.surface_get_material(s)
			var albedo := Color.WHITE
			var tex: Texture2D = null
			var hide: Image = null
			var under := 0.0           # drawn in under a coat (metres), up to `high` and `wide` of the middle
			var high := 100.0
			var wide := 100.0
			var alpha_cut := 0.0
			if mat is ShaderMaterial:
				var sm := mat as ShaderMaterial
				if sm.shader != null and sm.shader.code.contains("discard;") and sm.shader.code.length() < 120:
					continue                      # KCharFigure._nothing(): a surface hidden under the clothes
				var pa: Variant = sm.get_shader_parameter("albedo")
				if pa is Color:
					albedo = pa
				var pt: Variant = sm.get_shader_parameter("tex")
				if pt is Texture2D:
					tex = pt
				var ph: Variant = sm.get_shader_parameter("hide_tex")
				if ph is Texture2D:
					hide = (ph as Texture2D).get_image()
				if hem != INF and _drawn_in(sm):
					under = UNDER
				elif hem != INF and hide != null:
					under = 2.0 * UNDER
					high = bow.x + 0.1                # (the hips and the thighs, not the trunk nor the hands beside them)
					wide = leg_reach
				var pc: Variant = sm.get_shader_parameter("alpha_cut")
				if pc != null:
					alpha_cut = float(pc)
			elif mat is BaseMaterial3D:
				albedo = (mat as BaseMaterial3D).albedo_color
				tex = (mat as BaseMaterial3D).albedo_texture
			var T := _topology(full, s, TARGET if hide != null else TARGET_WORN, bow_0 if not hangs.is_empty() else Vector2.ZERO)
			if T.is_empty():
				continue
			if not hangs.is_empty() and not T.has("legs"):
				T["legs"] = true
				_with_legs(T, hangs, leg_0)      # (once a piece, on its own vertices: a child's shape is laid on after)
			var shaped := _shaped(T, mi, (full as ArrayMesh).blend_shape_mode if full is ArrayMesh else 0)
			var tv: PackedVector3Array = shaped[0]
			var tn: PackedVector3Array = shaped[1]
			var tu: PackedVector2Array = T["uv"]
			var tb: PackedInt32Array = T["bones"]
			var tw: PackedFloat32Array = T["weights"]
			var tc: PackedFloat32Array = T["c0"]
			var ti: PackedInt32Array = T["idx"]
			if under > 0.0:
				tv = tv.duplicate()
				for j in tv.size():
					var y := tv[j].y
					if y > hem - 0.02 and y < high + 0.1 and absf(tv[j].x - leg_mid) < wide:
						tv[j] -= tn[j] * (under * smoothstep(hem - 0.02, hem + 0.1, y) * (1.0 - smoothstep(high, high + 0.1, y)))
			stats["tris_in"] += int(T["tris_in"])
			var img := _small(tex)
			var lin := albedo.srgb_to_linear()
			var bmap := {}
			var base := V.size()
			var n := tv.size()
			var dead := PackedByteArray()
			dead.resize(n)
			for j in n:
				var col := lin
				var al := 1.0
				if img != null:
					var u := fposmod(tu[j].x, 1.0)
					var v := fposmod(tu[j].y, 1.0)
					var px := img.get_pixel(mini(TEX_PX - 1, int(u * TEX_PX)), mini(TEX_PX - 1, int(v * TEX_PX)))
					col = Color(lin.r * px.r, lin.g * px.g, lin.b * px.b)
					al = px.a
				if alpha_cut > 0.001 and al < alpha_cut:
					dead[j] = 1
				if hide != null and not tc.is_empty():
					var reg := int(tc[j] + 0.5)
					if reg >= 0 and reg < hide.get_width() and hide.get_pixel(reg, 0).r > 0.5:
						dead[j] = 1
				V.append(tv[j])
				Nn.append(tn[j])
				C.append(col)
				for q in 4:
					var k := tb[j * 4 + q]
					var wgt := tw[j * 4 + q]
					if wgt <= 0.0:
						B.append(0)
						W.append(0.0)
						continue
					if not bmap.has(k):
						var bone := mi.skin.get_bind_bone(k) if k >= 0 else leg_b[-1 - k]
						var pose: Transform3D = mi.skin.get_bind_pose(k) if k >= 0 else binds[bone]
						if bone >= 0 and bone < nb and up[bone] != bone and k_of_bone.has(up[bone]):
							bone = up[bone]
							pose = mi.skin.get_bind_pose(int(k_of_bone[bone]))
						var bk := "%d|%s" % [bone, var_to_str(pose.origin.snappedf(0.0005)) + var_to_str(pose.basis.x.snappedf(0.001))]
						if not bind_of.has(bk):
							bind_of[bk] = skin.get_bind_count()
							skin.add_bind(bone, pose)
						bmap[k] = bind_of[bk]
					B.append(int(bmap[k]))
					W.append(wgt)
			for t in ti.size() / 3:
				var i0 := ti[t * 3]
				var i1 := ti[t * 3 + 1]
				var i2 := ti[t * 3 + 2]
				if dead[i0] == 1 or dead[i1] == 1 or dead[i2] == 1:
					continue
				I.append(base + i0)
				I.append(base + i1)
				I.append(base + i2)
	if I.is_empty():
		return null
	# a vertex with no weight at all rides the first bind
	if skin.get_bind_count() == 0:
		return null
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = Nn
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_BONES] = B
	arr[Mesh.ARRAY_WEIGHTS] = W
	arr[Mesh.ARRAY_INDEX] = I
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	am.surface_set_material(0, material())
	# the bounds a clip can reach, so the figure is not culled when its rest box leaves the view
	am.custom_aabb = AABB(Vector3(-1.3, -0.3, -1.3), Vector3(2.6, 2.9, 2.6))
	# figures dressed alike have the same binds: one Skin between them
	var sig := ""
	var max_bone := 0
	for k in skin.get_bind_count():
		var bp := skin.get_bind_pose(k)
		max_bone = maxi(max_bone, skin.get_bind_bone(k))
		sig += "%d:%s%s;" % [skin.get_bind_bone(k), var_to_str(bp.origin.snappedf(0.0005)), var_to_str(bp.basis.x.snappedf(0.001))]
	if _skins.has(sig):
		skin = _skins[sig]
	else:
		_skins[sig] = skin
	var far := MeshInstance3D.new()
	far.name = "FarMesh"
	far.mesh = am
	far.skin = skin
	far.set_meta("max_bone", max_bone)
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	far.visible = false
	skeleton.add_child(far)
	far.skeleton = NodePath("..")
	stats["built"] += 1
	stats["tris_out"] += I.size() / 3
	stats["ms"] += int((Time.get_ticks_usec() - t0) / 1000)
	far.set_meta("tris", I.size() / 3)
	return far
