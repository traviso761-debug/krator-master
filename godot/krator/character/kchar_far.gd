extends RefCounted
## A crowd figure's FAR MESH (tests/perf/crowd_stress.gd): one skinned mesh in place of the figure's ten to fourteen.
## A crowd figure (KCharFigure, crowd_lite) is about 45,000 triangles in 11 MeshInstance3D and 14 draw calls at any distance,
## and each of its meshes takes the skeleton's pose again when it moves. Past a few tens of metres none of that shows. The
## far mesh is the same figure on the same skeleton, built once from its live meshes after `apply`:
##   - every worn piece's surfaces decimated (ImporterMesh's LODs, meshoptimizer; the topology cached per mesh and surface,
##     so a crowd pays for each piece once), the eyes, brows, lashes and teeth left out
##   - the skin's regions hidden under the clothes (kchar_skin.gdshader's hide_tex by CUSTOM0.x) dropped, so no skin shows
##     through a decimated robe, and trousers under a loose top (drawn in by kchar_push.gdshaderinc: kcS) cut off a little over
##     its hem (HEM_OVER) if it is closed all round, so no thigh shows through it in a stride; not under the knee, for a shin swings
##     out of a robe
##   - each vertex coloured from its surface's texture at its UV (a 48 px copy, so a stripe reads and a weave does not
##     sparkle) times the surface's tint, in linear light
##   - one surface, one material (vertex colour), one Skin whose binds are the bones the kept vertices use
## It follows the clips as the full figure does; it does not take the cloth chains' solve, the garments' push off the body,
## fur shells or the gaze: the things that do not read at its distance. What hangs on cloth chains (kchar_hang.gd has it nearer by)
## goes with the body by the garment's own weights for each point of a chain (the kit's `bw`): with the thighs, and under the knees
## with the shins. krator/sim_crowd.gd swaps it in past `far_mesh_dist`.
const TARGET := 0.10           # of the body's triangles kept (the LOD nearest this; never under MIN_TRIS)
const TARGET_WORN := 0.24      # of a worn piece's (a skirt, a headdress, a basket: thin cloth and small shapes fall apart sooner than the body does)
const MIN_TRIS := 320
const TEX_PX := 48
const HEM_OVER := 0.10         # metres of the trousers that are left under a coat over its hem

static var _topo := {}         # "mesh rid|surface" -> the decimated, compacted arrays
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


## the decimated topology of one surface: {v, n, uv, bones (4 a vertex), weights, c0 (CUSTOM0.x a vertex, or empty), idx}
static func _topology(mesh: Mesh, s: int, target: float = TARGET) -> Dictionary:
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
	out = {"v": kv, "n": kn, "uv": ku, "bones": kb, "weights": kw, "c0": kc, "idx": nidx, "tris_in": tris_in}
	_topo[key] = out
	stats["topo"] += 1
	return out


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


## the last vertex of `B` and `W`, the `j`-th of its surface, weighed by all that its joints there stand for (`bmap`)
static func _spread(B: PackedInt32Array, W: PackedFloat32Array, tb: PackedInt32Array, tw: PackedFloat32Array, j: int, bmap: Dictionary) -> void:
	var all := {}
	for q in 4:
		var wgt := tw[j * 4 + q]
		if wgt > 0.0:
			var binds: Dictionary = bmap[tb[j * 4 + q]]
			var tot := 0.0
			for k: int in binds:
				tot += float(binds[k])
			for k: int in binds:
				all[k] = float(all.get(k, 0.0)) + wgt * float(binds[k]) / tot
	_four(all, B, W)


## the four of `all` that weigh most (a bind's index -> its weight), as the weights of the last vertex of `B` and `W`
static func _four(all: Dictionary, B: PackedInt32Array, W: PackedFloat32Array) -> void:
	var at := B.size() - 4
	var sum := 0.0
	for q in 4:
		var most := -1
		for k: int in all:
			if most < 0 or float(all[k]) > float(all[most]):
				most = k
		B[at + q] = maxi(most, 0)
		W[at + q] = float(all[most]) if most >= 0 else 0.0
		sum += W[at + q]
		all.erase(most)
	for q in 4:
		W[at + q] /= maxf(sum, 1e-6)


## what of a triangle (corners `at`) lies under the height `top`, its corners in order: its own that do, and new ones where its sides cross that
static func _cut(at: PackedInt32Array, top: float, V: PackedVector3Array, N: PackedVector3Array, C: PackedColorArray, B: PackedInt32Array, W: PackedFloat32Array) -> PackedInt32Array:
	var left := PackedInt32Array()
	for q in 3:
		var a := at[q]
		var b := at[(q + 1) % 3]
		if V[a].y <= top:
			left.append(a)
		if (V[a].y <= top) != (V[b].y <= top):
			var f := (top - V[a].y) / (V[b].y - V[a].y)
			left.append(V.size())
			V.append(V[a].lerp(V[b], f))
			N.append(N[a].lerp(N[b], f).normalized())
			C.append(C[a].lerp(C[b], f))
			var all := {}
			for h in 4:
				all[B[a * 4 + h]] = float(all.get(B[a * 4 + h], 0.0)) + W[a * 4 + h] * (1.0 - f)
				all[B[b * 4 + h]] = float(all.get(B[b * 4 + h], 0.0)) + W[b * 4 + h] * f
				B.append(0)
				W.append(0.0)
			_four(all, B, W)
	return left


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
	var binds_of: Dictionary = fig.get("_binds")
	var bind := func(b: int) -> Transform3D: return binds_of[b] if binds_of.has(b) else skeleton.get_bone_global_rest(b).affine_inverse()
	var knee: float = (bind.call(skeleton.find_bone("LeftLeg")) as Transform3D).affine_inverse().origin.y
	# a cloth chain's joints lie between two points of it each: they go as those two would, half and half. (Under the knee the shins have what
	# the garment gives to the thighs: a robe stood out in front of somebody who sat)
	var worn_on := {}            # joint of a chain -> {joint of the body: its share}
	var hem := INF               # of a top that is closed all round
	for c: Dictionary in (fig.get("_cloth") as Dictionary).values():
		if not c["on"]:
			continue
		for pt: Dictionary in c["parts"]:
			if String(c["item"].get("slot", "")) == "torso" and pt.get("closed", false) and float(pt.get("slit", -1.0)) < 0.0:
				var ends := -INF
				for g: int in pt["chains"]:
					ends = maxf(ends, (c["chains"][g]["p"][-1] as Vector3).y)
				hem = minf(hem, ends)
		for ch: Dictionary in c["chains"]:
			if ch.get("bw") == null:
				continue
			for k in (ch["bones"] as Array).size():
				var by := {}
				for q in 2:
					var low := clampf((knee - (ch["p"][k + q] as Vector3).y) / 0.1 + 0.5, 0.0, 1.0)
					for nw: Array in ch["bw"][k + q]:
						for part in 2:
							var b := skeleton.find_bone(String(nw[0]).replace("UpLeg", "Leg") if part == 1 else String(nw[0]))
							var has := float(nw[1]) * (low if part == 1 else 1.0 - low)
							if b >= 0 and has > 0.0:
								by[b] = float(by.get(b, 0.0)) + has
				worn_on[int(ch["bones"][k])] = by
	for id: String in live:
		var mi := live[id] as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null or mi.skin == null:
			continue
		var part: Dictionary = mi.get_meta("part") if mi.has_meta("part") else {}
		if String(part.get("role", "")) in ["eyes", "eyebrows", "lashes", "teeth"]:
			continue
		# the full mesh, though the figure may be wearing its middle one (kchar_mid.gd) just now
		var full: Mesh = mi.get_meta("mid_full") if mi.has_meta("mid_full") else mi.mesh
		for s in full.get_surface_count():
			var mat := mi.get_surface_override_material(s)
			if mat == null:
				mat = full.surface_get_material(s)
			var albedo := Color.WHITE
			var tex: Texture2D = null
			var hide: Image = null
			var alpha_cut := 0.0
			var under := INF              # hidden over this height, as bound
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
				var pc: Variant = sm.get_shader_parameter("alpha_cut")
				if pc != null:
					alpha_cut = float(pc)
				var ps: Variant = sm.get_shader_parameter("kcS")
				if ps != null and float(ps) > 0.0:
					under = maxf(hem + HEM_OVER, knee)
			elif mat is BaseMaterial3D:
				albedo = (mat as BaseMaterial3D).albedo_color
				tex = (mat as BaseMaterial3D).albedo_texture
			var T := _topology(full, s, TARGET if hide != null else TARGET_WORN)
			if T.is_empty():
				continue
			var tv: PackedVector3Array = T["v"]
			var tn: PackedVector3Array = T["n"]
			var tu: PackedVector2Array = T["uv"]
			var tb: PackedInt32Array = T["bones"]
			var tw: PackedFloat32Array = T["weights"]
			var tc: PackedFloat32Array = T["c0"]
			var ti: PackedInt32Array = T["idx"]
			stats["tris_in"] += int(T["tris_in"])
			var img := _small(tex)
			var lin := albedo.srgb_to_linear()
			# the surface's binds onto the merged skin
			var k_of_bone := {}
			for k0 in mi.skin.get_bind_count():
				k_of_bone[mi.skin.get_bind_bone(k0)] = k0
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
				var hangs := false
				for q in 4:
					var k := tb[j * 4 + q]
					var wgt := tw[j * 4 + q]
					if wgt <= 0.0:
						B.append(0)
						W.append(0.0)
						continue
					if not bmap.has(k):
						var bone := mi.skin.get_bind_bone(k)
						var on := {bone: 1.0}
						if worn_on.has(bone):
							on = worn_on[bone]
						elif bone >= 0 and bone < nb and up[bone] != bone and k_of_bone.has(up[bone]):
							on = {up[bone]: 1.0}
						var to := {}
						for b: int in on:
							var pose: Transform3D = mi.skin.get_bind_pose(int(k_of_bone[b])) if k_of_bone.has(b) else mi.skin.get_bind_pose(k) if b == bone else bind.call(b)
							var bk := "%d|%s" % [b, var_to_str(pose.origin.snappedf(0.0005)) + var_to_str(pose.basis.x.snappedf(0.001))]
							if not bind_of.has(bk):
								bind_of[bk] = skin.get_bind_count()
								skin.add_bind(b, pose)
							to[int(bind_of[bk])] = on[b]
						bmap[k] = to
					var binds: Dictionary = bmap[k]
					hangs = hangs or binds.size() > 1
					B.append(int(binds.keys()[0]))
					W.append(wgt)
				if hangs:
					_spread(B, W, tb, tw, j, bmap)
			for t in ti.size() / 3:
				var i0 := ti[t * 3]
				var i1 := ti[t * 3 + 1]
				var i2 := ti[t * 3 + 2]
				if dead[i0] == 1 or dead[i1] == 1 or dead[i2] == 1:
					continue
				if maxf(maxf(tv[i0].y, tv[i1].y), tv[i2].y) > under:
					var left := _cut(PackedInt32Array([base + i0, base + i1, base + i2]), under, V, Nn, C, B, W)
					for q in range(2, left.size()):
						I.append(left[0])
						I.append(left[q - 1])
						I.append(left[q])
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
