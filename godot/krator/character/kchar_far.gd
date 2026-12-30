extends RefCounted
## A crowd figure's FAR MESH (tests/perf/crowd_stress.gd): one skinned mesh in place of the figure's ten to fourteen.
## A crowd figure (KCharFigure, crowd_lite) is about 45,000 triangles in 11 MeshInstance3D and 14 draw calls at any distance,
## and each of its meshes takes the skeleton's pose again when it moves. Past a few tens of metres none of that shows. The
## far mesh is the same figure on the same skeleton, built once from its live meshes after `apply`:
##   - every worn piece's surfaces decimated (ImporterMesh's LODs, meshoptimizer; the topology cached per mesh and surface,
##     so a crowd pays for each piece once), the eyes, brows, lashes and teeth left out
##   - the skin's regions hidden under the clothes (kchar_skin.gdshader's hide_tex by CUSTOM0.x) dropped, so no skin shows
##     through a decimated robe
##   - what a loose top hangs over drawn in a little under it, and the skin under a skirt (_hems), or the two cut through
##     each other, a few hundred triangles each
##   - each vertex coloured from its surface's texture at its UV (a 48 px copy, so a stripe reads and a weave does not
##     sparkle) times the surface's tint, in linear light
##   - one surface, one material (vertex colour), one Skin whose binds are the bones the kept vertices use
## It follows the clips as the full figure does; it does not take the cloth chains' solve, the garments' push off the body,
## fur shells or the gaze: the things that do not read at its distance. A chain's bones ride the hips and legs its garment is
## weighed to (_cloth_rides). krator/sim_crowd.gd swaps it in past `far_mesh_dist`.
const TARGET := 0.10           # of the body's triangles kept (the LOD nearest this; never under MIN_TRIS)
const TARGET_WORN := 0.24      # of a worn piece's (a skirt, a headdress, a basket: thin cloth and small shapes fall apart sooner than the body does)
const MIN_TRIS := 320
const TEX_PX := 48
const CLOTH_LEAD := 3.0        # the power a cloth bone's shares of its joints are raised to: the heaviest leads (_cloth_rides)
const BOW := 0.35              # metres (_cut)
const UNDER_IN := 0.08         # how far what hangs under a loose garment is drawn in, in lengths of the thigh (_hems, build)

static var _topo := {}         # "mesh rid|surface" -> the decimated, compacted arrays
static var _cuts := {}         # the same key of a grown mesh -> the triangles its far mesh keeps, for its children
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


## the decimated topology of one surface: {v, n, uv, bones (4 a vertex), weights, c0 (CUSTOM0.x a vertex, or empty), idx}.
## grown: the mesh a crowd child's was baked from, whose triangles it keeps (kchar_mid.gd mesh_for). bow: _cut's
static func _topology(mesh: Mesh, s: int, target: float = TARGET, grown: Mesh = null, bow := Vector2.ZERO) -> Dictionary:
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
	var tris_in: int = (a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else verts).size() / 3
	var pick: PackedInt32Array
	if grown == null:
		pick = _cut(a, target, bow)
	else:
		var gk := "%d|%d|%d" % [grown.get_rid().get_id(), s, int(target * 100.0)]
		if not _cuts.has(gk):
			_cuts[gk] = _cut(grown.surface_get_arrays(s), target, bow)
		pick = _cuts[gk]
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


## the triangles (indices of the surface's own vertices) a surface's far mesh keeps. bow: heights between which the decimation is
## shown the piece bowed forward (a coat's skirts, the hips to the ankles): of a straight robe it keeps no more than a waist and a
## hem, a quarter of a metre without a row of vertices, and that does not bend over a lap
static func _cut(a: Array, target: float, bow := Vector2.ZERO) -> PackedInt32Array:
	var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var nv := verts.size()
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
	return pick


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


## what each bone of a figure's cloth chains rides when nothing solves them: {bone: {joint: share}}, the joints its garment is
## weighed to over that stretch (the kit's bw: the hips, the thighs, under the knee the shins), not the one the chain hangs from.
## A skirt then lies on a seated lap and goes with the legs of a walk; hung from the hips or the spine it came down behind a
## sitter and left the thighs bare, and a walker's legs came through it. The shares are sharpened: as the kit has them a raised
## thigh still came through, and on the heaviest joint alone the two halves of a hem tore apart (crossed legs made a star of it)
static func _cloth_rides(fig: Node) -> Dictionary:
	var skeleton: Skeleton3D = fig.get("skeleton")
	var out := {}
	for c: Dictionary in (fig.get("_cloth") as Dictionary).values():
		for ch: Dictionary in c["chains"]:
			if ch.get("bw") == null:
				continue
			var at: Array[Dictionary] = []        # the shares at each of the chain's points
			for nws: Array in ch["bw"]:
				var w := {}
				var sum := 0.0
				for nw: Array in nws:
					var j := skeleton.find_bone(String(nw[0]))
					if j >= 0 and float(nw[1]) > 0.0:
						w[j] = pow(float(nw[1]), CLOTH_LEAD)
						sum += float(w[j])
				for j: int in w:
					w[j] = float(w[j]) / sum
				at.append(w)
			for k in (ch["bones"] as Array).size():
				var ride := {}
				for w: Dictionary in [at[k], at[k + 1]]:
					for j: int in w:
						ride[j] = float(ride.get(j, 0.0)) + 0.5 * float(w[j])
				if not ride.is_empty():
					out[ch["bones"][k]] = ride
	return out


## a surface's weights with every cloth bone's handed to the joints it rides, the four heaviest kept. Once for a garment: T is
## its topology, which every figure that wears it draws from, and so its binds are its own skin's (k_of_bone: bone -> bind)
static func _cloth_on_joints(T: Dictionary, k_of_bone: Dictionary, rides: Dictionary) -> void:
	T["ridden"] = true
	var ride_of := {}                 # a cloth bone's bind -> {a joint's bind: share}
	for b: int in rides:
		if not k_of_bone.has(b):
			continue
		var ride := {}
		for j: int in rides[b]:
			if k_of_bone.has(j):
				ride[k_of_bone[j]] = rides[b][j]
		if not ride.is_empty():
			ride_of[k_of_bone[b]] = ride
	if ride_of.is_empty():
		return
	var tb: PackedInt32Array = T["bones"]
	var tw: PackedFloat32Array = T["weights"]
	for j in tb.size() / 4:
		var w := {}
		var cloth := false
		for q in 4:
			var k := tb[j * 4 + q]
			var wgt := tw[j * 4 + q]
			if wgt <= 0.0:
				continue
			if not ride_of.has(k):
				w[k] = float(w.get(k, 0.0)) + wgt
				continue
			cloth = true
			for i: int in ride_of[k]:
				w[i] = float(w.get(i, 0.0)) + wgt * float(ride_of[k][i])
		if not cloth:
			continue
		while w.size() > 4:
			var least := -1
			for i: int in w:
				if least < 0 or float(w[i]) < float(w[least]):
					least = i
			w.erase(least)
		var sum := 0.0
		for i: int in w:
			sum += float(w[i])
		for q in 4:
			var i: int = w.keys()[q] if q < w.size() else 0
			tb[j * 4 + q] = i
			tw[j * 4 + q] = float(w[i]) / sum if q < w.size() else 0.0
	T["bones"] = tb
	T["weights"] = tw


## how far down a figure's loose clothes hang, as heights at rest in the space of its meshes: {hip, knee, legs: a loose top's hem,
## over what the legs wear, skin: that or a skirt's, over the skin}; the knee at most, INF where nothing hangs. Near by the
## shader holds a loose garment off what is under it (kchar_push: kcP, kcS). The far mesh has no shader, and a third of a man's
## trousers showed through his coat, and of a woman's thighs through her skirt; so `build` draws in what is under one, as far
## down as it hangs. The skin goes with the trousers, or they would sink into it where they leave it bare
static func _hems(fig: Node) -> Dictionary:
	var skeleton: Skeleton3D = fig.get("skeleton")
	var y := PackedFloat32Array()
	for j: String in ["LeftUpLeg", "LeftLeg", "LeftFoot"]:
		var b := skeleton.find_bone(j)
		y.append(skeleton.get_bone_global_rest(b).origin.y)
		if int(fig.get("crowd_year")) > 0:            # a crowd child's meshes are baked at a child's joints
			y[-1] += ((fig.get("morph") as Dictionary)["d"][b] as Vector3).y
	var out := {"hip": y[0], "knee": y[1], "legs": INF, "skin": INF}
	var top: Variant = KChar.item(fig.get("record"), fig.get("kit"), "torso")
	if top != null and top.get("loose", false) and top.get("tucks", false):        # one that closes round the waist, not an open cloak
		out["legs"] = maxf(y[1], y[0] - float(top.get("hem", 0.0)) * (y[0] - y[2]))        # the kit's hem: of the hip-to-ankle length
		out["skin"] = out["legs"]
	for mi: MeshInstance3D in (fig.get("_live") as Dictionary).values():
		var part: Dictionary = mi.get_meta("part") if mi != null and mi.has_meta("part") else {}
		if part.get("slot") == "legs" and part.get("role") == "armour" and mi.mesh != null and fig.call("_is_loose", part):
			var full: Mesh = mi.get_meta("mid_full") if mi.has_meta("mid_full") else mi.mesh
			out["skin"] = minf(out["skin"], maxf(y[1], full.get_aabb().position.y))
	return out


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
	var rides := {}
	var rides_read := false
	var hems := _hems(fig)
	var hip: float = hems["hip"]
	var thigh := hip - float(hems["knee"])
	var hung := {}                    # the bones of its cloth chains
	for c: Dictionary in (fig.get("_cloth") as Dictionary).values():
		for ch: Dictionary in c["chains"]:
			for b: int in ch["bones"]:
				hung[b] = true
	for id: String in live:
		var mi := live[id] as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null or mi.skin == null:
			continue
		var part: Dictionary = mi.get_meta("part") if mi.has_meta("part") else {}
		if String(part.get("role", "")) in ["eyes", "eyebrows", "lashes", "teeth"]:
			continue
		# the full mesh, though the figure may be wearing its middle one (kchar_mid.gd) just now
		var full: Mesh = mi.get_meta("mid_full") if mi.has_meta("mid_full") else mi.mesh
		var grown := KCharFigure.grown_mesh(mi, full)
		# (what hangs on cloth joints is cut to bend, from the hips to the ankles: a shin is a thigh long. A child's mesh takes its
		# triangles from the grown one, and so that one's heights)
		var hangs := false
		for k0 in mi.skin.get_bind_count():
			hangs = hangs or hung.has(mi.skin.get_bind_bone(k0))
		var bow := Vector2.ZERO
		if hangs:
			var up_leg := hip if grown == null else skeleton.get_bone_global_rest(skeleton.find_bone("LeftUpLeg")).origin.y
			var knee := hip - thigh if grown == null else skeleton.get_bone_global_rest(skeleton.find_bone("LeftLeg")).origin.y
			bow = Vector2(up_leg, 2.0 * knee - up_leg)
		for s in full.get_surface_count():
			var mat := mi.get_surface_override_material(s)
			if mat == null:
				mat = full.surface_get_material(s)
			var albedo := Color.WHITE
			var tex: Texture2D = null
			var hide: Image = null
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
				var pc: Variant = sm.get_shader_parameter("alpha_cut")
				if pc != null:
					alpha_cut = float(pc)
			elif mat is BaseMaterial3D:
				albedo = (mat as BaseMaterial3D).albedo_color
				tex = (mat as BaseMaterial3D).albedo_texture
			var T := _topology(full, s, TARGET if hide != null else TARGET_WORN, grown, bow)
			if T.is_empty():
				continue
			# the surface's binds onto the merged skin
			var k_of_bone := {}
			for k0 in mi.skin.get_bind_count():
				k_of_bone[mi.skin.get_bind_bone(k0)] = k0
			if not T.has("ridden"):
				if not rides_read:
					rides = _cloth_rides(fig)
					rides_read = true
				_cloth_on_joints(T, k_of_bone, rides)
				T["hangs"] = hangs
			var tv: PackedVector3Array = T["v"]
			var tn: PackedVector3Array = T["n"]
			var skin_part: bool = part.get("role") in ["base", "mod"]
			var hem: float = hems["skin"] if skin_part else hems["legs"] if part.get("slot") == "legs" else INF
			var tu: PackedVector2Array = T["uv"]
			var tb: PackedInt32Array = T["bones"]
			var tw: PackedFloat32Array = T["weights"]
			var tc: PackedFloat32Array = T["c0"]
			var ti: PackedInt32Array = T["idx"]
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
				var at := tv[j]
				# drawn in under what hangs over it, fading out at its hem and over the waist; not the hands, which hang beside it
				if at.y > hem and not (skin_part and absf(at.x) > 0.65 * thigh):
					at -= tn[j] * UNDER_IN * thigh * smoothstep(hem, hem + 0.2 * thigh, at.y) \
						* (1.0 - smoothstep(hip + 0.25 * thigh, hip + 0.5 * thigh, at.y))
				V.append(at)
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
						var bone := mi.skin.get_bind_bone(k)
						var pose := mi.skin.get_bind_pose(k)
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
	far.layers = int(fig.get("render_layers"))
	far.visible = false
	skeleton.add_child(far)
	far.skeleton = NodePath("..")
	stats["built"] += 1
	stats["tris_out"] += I.size() / 3
	stats["ms"] += int((Time.get_ticks_usec() - t0) / 1000)
	far.set_meta("tris", I.size() / 3)
	return far
