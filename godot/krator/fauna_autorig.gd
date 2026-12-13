class_name KratorFaunaAutorig
extends RefCounted
## Rigs a static fauna prototype at run time (krator/vehicles_loader.gd's get_proto: its surfaces' arrays and library
## materials), so the pack's own animals walk, graze and look about with their own look and textures:
##   rig(proto, spec)     the skinned mesh (one ArrayMesh, the proto's surfaces and materials), its Skin, the bones' heads,
##                        each vertex weighted to its two or three nearest bones (a bone takes only the vertices its gate
##                        lets it: a leg its own side below the trunk, a wing its own surface), and the clips
##   instance(rigd)       an animal: a Node3D holding a Skeleton3D (rests from the spec), the MeshInstance3D and an
##                        AnimationPlayer sharing the rig's library (Node.duplicate()-cheap: only the skeleton is its own)
## Every bone's rest is unrotated (its head relative to its parent's), so a clip turns bones about the model's own axes:
## X pitches (a leg swings fore and aft, a neck bows), Y turns, Z rolls. The model faces +Z, +X is its left.
##
## A spec (the species' anatomy, measured off its mesh; godot/guari/gu_fauna_rigs.gd has the Andean ones):
##   "kind"    "quad" (four legs FL FR BL BR, each _Up _Lo _Ft), "wader" (two legs L R, _Up _Lo _Ft; a long neck),
##             "perch" (two short legs L R, _Up _Ft; wings WingL WingR; a tail)
##   "bones"   [[name, parent or "", head Vector3, tip Vector3], ...], parents before children
##   "gates"   {bone: {"box": AABB, "surf": [surface indices]}}: where a bone may weigh (absent: anywhere)
##   "neck"    the bones that bow (graze), "head" and "muzzle" (the head's tip, for the graze's reach)
##   "gait"    "pace" (camelids: a side's legs together), "walk" (four-beat), "bound" (a rodent's hop), "biped"
##   "cycle"   the walk's period (s); "swing" the legs' swing (rad); "flex" the lower legs' lift (rad)
##   "graze_y" where the muzzle reaches in the graze (m over the feet); "clips" the third clip's name and kind

const FPS := 15.0


## the rigged species: mesh, skin, bones, clips (pure data; safe on a worker thread)
static func rig(proto: Dictionary, spec: Dictionary) -> Dictionary:
	var B: Array = spec["bones"]
	var names := PackedStringArray()
	var parents := PackedInt32Array()
	var heads := PackedVector3Array()
	var tips := PackedVector3Array()
	var idx := {}
	for b_v: Variant in B:
		var b: Array = b_v
		idx[String(b[0])] = names.size()
		names.append(String(b[0]))
		parents.append(int(idx.get(String(b[1]), -1)))
		heads.append(b[2])
		tips.append(b[3])
	var gates: Dictionary = spec.get("gates", {})
	var mesh := ArrayMesh.new()
	var aabb := AABB()
	var rigd_masses := 0
	var first := true
	var si := 0
	for s_v: Variant in (proto["surfaces"] as Array):
		var S: Dictionary = s_v
		var arrays: Array = (S["arrays"] as Array).duplicate()
		var V: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var n := V.size()
		var bones := PackedInt32Array()
		var wts := PackedFloat32Array()
		bones.resize(n * 4)
		wts.resize(n * 4)
		# the bones this surface may take, and their gates, unpacked once (the loop below runs for every vertex)
		var c_id := PackedInt32Array()
		var c_a := PackedVector3Array()
		var c_ab := PackedVector3Array()
		var c_l2 := PackedFloat32Array()
		var c_box: Array[AABB] = []
		var c_hasbox := PackedByteArray()
		for bi in range(names.size()):
			var g: Dictionary = gates.get(names[bi], {})
			if g.has("surf") and not (g["surf"] as Array).has(si):
				continue
			c_id.append(bi)
			c_a.append(heads[bi])
			c_ab.append(tips[bi] - heads[bi])
			c_l2.append(maxf((tips[bi] - heads[bi]).length_squared(), 1e-10))
			c_box.append(g["box"] if g.has("box") else AABB())
			c_hasbox.append(1 if g.has("box") else 0)
		var nc := c_id.size()
		for vi in range(n):
			var p: Vector3 = V[vi]
			if first:
				aabb = AABB(p, Vector3.ZERO)
				first = false
			else:
				aabb = aabb.expand(p)
			var b0 := -1
			var b1 := -1
			var b2 := -1
			var w0 := 0.0
			var w1 := 0.0
			var w2 := 0.0
			for ci in range(nc):
				if c_hasbox[ci] == 1 and not c_box[ci].has_point(p):
					continue
				var ap: Vector3 = p - c_a[ci]
				var t := clampf(ap.dot(c_ab[ci]) / c_l2[ci], 0.0, 1.0)
				var d := maxf((ap - c_ab[ci] * t).length(), 0.012)
				var w := 1.0 / (d * d * d * d)
				if w > w2:
					if w > w0:
						b2 = b1; w2 = w1
						b1 = b0; w1 = w0
						b0 = c_id[ci]; w0 = w
					elif w > w1:
						b2 = b1; w2 = w1
						b1 = c_id[ci]; w1 = w
					else:
						b2 = c_id[ci]; w2 = w
			if b0 < 0:
				b0 = 0
				w0 = 1.0
			var tot := w0 + w1 + w2
			bones[vi * 4] = b0
			bones[vi * 4 + 1] = maxi(b1, 0)
			bones[vi * 4 + 2] = maxi(b2, 0)
			bones[vi * 4 + 3] = 0
			wts[vi * 4] = w0 / tot
			wts[vi * 4 + 1] = w1 / tot if b1 >= 0 else 0.0
			wts[vi * 4 + 2] = w2 / tot if b2 >= 0 else 0.0
			wts[vi * 4 + 3] = 0.0
		arrays[Mesh.ARRAY_BONES] = bones
		arrays[Mesh.ARRAY_WEIGHTS] = wts
		# the masses (shoulders, haunches, forearms, gaskins) grown onto the surface they belong to, weighted by hand
		if spec.has("masses") and si == int(spec.get("mass_surface", 0)):
			var added := _add_masses(arrays, spec["masses"], idx)
			rigd_masses += added
			for p in (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array):
				aabb = aabb.expand(p)
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var mat: Variant = S.get("material")
		if spec.has("tint") and mat is ShaderMaterial and String(S.get("fam", "")) in ["coat", "shag"]:
			var tm := (mat as ShaderMaterial).duplicate() as ShaderMaterial
			# the tint shades the coat's own colour (it does not replace it: the coat's pattern is in its vertex colours)
			var c: Color = spec["tint"]
			var lc := c.srgb_to_linear()
			var cur: Variant = tm.get_shader_parameter("colour")
			var base: Vector3 = cur if cur is Vector3 else Vector3.ONE
			tm.set_shader_parameter("colour", Vector3(base.x * lc.r, base.y * lc.g, base.z * lc.b))
			mat = tm
		if mat is Material:
			mesh.surface_set_material(si, mat)
		si += 1
	var skin := Skin.new()
	for bi in range(names.size()):
		skin.add_named_bind(names[bi], Transform3D(Basis(), -heads[bi]))
	var rigd := {"spec": spec, "names": names, "parents": parents, "heads": heads, "tips": tips, "idx": idx,
		"mesh": mesh, "skin": skin, "aabb": aabb, "mass_verts": rigd_masses}
	rigd["library"] = _clips(rigd)
	return rigd


# ---------------------------------------------------------------------------------------------------------------------
# THE MASSES: a pack's quadruped hangs its legs from under the trunk, as tubes out of the belly. A mass is the muscle that
# joins a leg to the body at its side: the shoulder (the scapula and the upper arm, from high on the withers down to the
# elbow), the haunch (the thigh, from the rump down and forward to the stifle), the forearm and the gaskin (tapering to the
# knee and the hock). Each is a loft of ellipses along its line ("pts", two or three points), its lateral half-width "rx"
# and its fore-and-aft half-depth "rz" at the start, the middle and the end; weighted by hand from "bones"[0] (the trunk's,
# at its start) to "bones"[1] (the leg's) over "blend" of its length, so its top stays on the body as the leg swings. Its
# colour is the nearest vertex's of the surface it is grown onto (the coat's pattern carries over); its UVs run in metres.
# ---------------------------------------------------------------------------------------------------------------------

const MASS_RINGS := 10
const MASS_SEGS := 14


static func _add_masses(arrays: Array, masses: Array, idx: Dictionary) -> int:
	if not (arrays[Mesh.ARRAY_INDEX] is PackedInt32Array):
		push_warning("fauna_autorig: an unindexed surface takes no masses")
		return 0
	var V: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var C: Variant = arrays[Mesh.ARRAY_COLOR]
	# the original vertices' colours, by a 6 cm grid (the nearest one a mass vertex takes)
	var grid := {}
	if C is PackedColorArray:
		for i in range(V.size()):
			var key := Vector3i(floori(V[i].x / 0.06), floori(V[i].y / 0.06), floori(V[i].z / 0.06))
			if not grid.has(key):
				grid[key] = []
			(grid[key] as Array).append(i)
	var nv := PackedVector3Array()
	var nn := PackedVector3Array()
	var nuv := PackedVector2Array()
	var nc := PackedColorArray()
	var nb := PackedInt32Array()
	var nw := PackedFloat32Array()
	var ni := PackedInt32Array()
	var base := V.size()
	for M_v: Variant in masses:
		var M: Dictionary = M_v
		var pts: Array = M["pts"]
		var rx: Array = M["rx"]
		var rz: Array = M["rz"]
		var bl: Array = M.get("blend", [0.3, 0.8])
		var b0: int = idx[String(M["bones"][0])]
		var b1: int = idx[String(M["bones"][1])]
		var start := nv.size()
		for r in range(MASS_RINGS + 1):
			var t := float(r) / float(MASS_RINGS)
			var c: Vector3
			var tan: Vector3
			if pts.size() == 3:
				var p0: Vector3 = pts[0]
				var p1: Vector3 = pts[1]
				var p2: Vector3 = pts[2]
				c = p0.lerp(p1, t).lerp(p1.lerp(p2, t), t)
				tan = (2.0 * (1.0 - t) * (p1 - p0) + 2.0 * t * (p2 - p1)).normalized()
			else:
				c = (pts[0] as Vector3).lerp(pts[1], t)
				tan = ((pts[1] as Vector3) - (pts[0] as Vector3)).normalized()
			# the ellipse's lateral axis outward (+X for the left side, -X for the right), its other fore and aft
			var side := 1.0 if c.x >= 0.0 else -1.0
			var ax := (Vector3(side, 0.0, 0.0) - tan * tan.x * side).normalized()
			var az := tan.cross(ax).normalized()
			# the profile: a quadratic through start, middle and end, closed to a fifth at the very ends
			var close := lerpf(0.2, 1.0, smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.88, 1.0, t)))
			var qx := _q3(float(rx[0]), float(rx[1]), float(rx[2]), t) * close
			var qz := _q3(float(rz[0]), float(rz[1]), float(rz[2]), t) * close
			var w1 := smoothstep(float(bl[0]), float(bl[1]), t)
			for k in range(MASS_SEGS + 1):
				var a := TAU * float(k) / float(MASS_SEGS)
				var p := c + ax * (qx * cos(a)) + az * (qz * sin(a))
				nv.append(p)
				nn.append((ax * (cos(a) / maxf(qx, 1e-4)) + az * (sin(a) / maxf(qz, 1e-4))).normalized())
				nuv.append(Vector2(a * 0.5 * (qx + qz), c.distance_to(pts[0])) * 1.2)
				nc.append(_near_colour(grid, V, C, p) if C is PackedColorArray else Color.WHITE)
				nb.append_array(PackedInt32Array([b0, b1, 0, 0]))
				nw.append_array(PackedFloat32Array([1.0 - w1, w1, 0.0, 0.0]))
		var row := MASS_SEGS + 1
		for r in range(MASS_RINGS):
			for k in range(MASS_SEGS):
				var i00 := start + r * row + k
				var i01 := i00 + 1
				var i10 := i00 + row
				var i11 := i10 + 1
				for tri: Array in [[i00, i10, i11], [i00, i11, i01]]:
					var A: Vector3 = nv[tri[0]]
					var Bv: Vector3 = nv[tri[1]]
					var Cv: Vector3 = nv[tri[2]]
					var out: Vector3 = nn[tri[0]] + nn[tri[1]] + nn[tri[2]]
					# wound clockwise seen from outside (Vulkan's front face)
					if (Bv - A).cross(Cv - A).dot(out) > 0.0:
						ni.append_array(PackedInt32Array([base + tri[0], base + tri[2], base + tri[1]]))
					else:
						ni.append_array(PackedInt32Array([base + tri[0], base + tri[1], base + tri[2]]))
	# onto the surface's arrays (any channel the surface has, the masses take too)
	var n_new := nv.size()
	arrays[Mesh.ARRAY_VERTEX] = V + nv
	if arrays[Mesh.ARRAY_NORMAL] is PackedVector3Array:
		arrays[Mesh.ARRAY_NORMAL] = (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array) + nn
	if arrays[Mesh.ARRAY_TANGENT] is PackedFloat32Array:
		var tg := PackedFloat32Array()
		for i in range(n_new):
			var t2 := nn[i].cross(Vector3.UP if absf(nn[i].y) < 0.9 else Vector3.RIGHT).normalized()
			tg.append_array(PackedFloat32Array([t2.x, t2.y, t2.z, 1.0]))
		arrays[Mesh.ARRAY_TANGENT] = (arrays[Mesh.ARRAY_TANGENT] as PackedFloat32Array) + tg
	if arrays[Mesh.ARRAY_TEX_UV] is PackedVector2Array:
		arrays[Mesh.ARRAY_TEX_UV] = (arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array) + nuv
	if arrays[Mesh.ARRAY_TEX_UV2] is PackedVector2Array:
		var u2 := PackedVector2Array()
		u2.resize(n_new)
		arrays[Mesh.ARRAY_TEX_UV2] = (arrays[Mesh.ARRAY_TEX_UV2] as PackedVector2Array) + u2
	if C is PackedColorArray:
		arrays[Mesh.ARRAY_COLOR] = (C as PackedColorArray) + nc
	arrays[Mesh.ARRAY_BONES] = (arrays[Mesh.ARRAY_BONES] as PackedInt32Array) + nb
	arrays[Mesh.ARRAY_WEIGHTS] = (arrays[Mesh.ARRAY_WEIGHTS] as PackedFloat32Array) + nw
	arrays[Mesh.ARRAY_INDEX] = (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array) + ni
	return n_new


static func _q3(a: float, m: float, b: float, t: float) -> float:
	# a quadratic Bezier whose middle reaches m at t = 0.5 (its control point 2m - (a + b) / 2)
	var c := 2.0 * m - 0.5 * (a + b)
	return (1.0 - t) * (1.0 - t) * a + 2.0 * t * (1.0 - t) * c + t * t * b


static func _near_colour(grid: Dictionary, V: PackedVector3Array, C: PackedColorArray, p: Vector3) -> Color:
	var k0 := Vector3i(floori(p.x / 0.06), floori(p.y / 0.06), floori(p.z / 0.06))
	var best := -1
	var bd := INF
	for ring in range(4):
		for dx in range(-ring, ring + 1):
			for dy in range(-ring, ring + 1):
				for dz in range(-ring, ring + 1):
					if maxi(absi(dx), maxi(absi(dy), absi(dz))) != ring:
						continue
					var key := k0 + Vector3i(dx, dy, dz)
					if not grid.has(key):
						continue
					for i: int in (grid[key] as Array):
						var d := V[i].distance_squared_to(p)
						if d < bd:
							bd = d
							best = i
		if best >= 0:
			break
	return C[best] if best >= 0 else Color.WHITE


static func _seg_dist(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 1e-10:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)


## an animal (call on the main thread): root Node3D > Skeleton3D > MeshInstance3D, and its AnimationPlayer
static func instance(rigd: Dictionary) -> Node3D:
	var root := Node3D.new()
	var sk := Skeleton3D.new()
	sk.name = "Skeleton3D"
	var names: PackedStringArray = rigd["names"]
	var parents: PackedInt32Array = rigd["parents"]
	var heads: PackedVector3Array = rigd["heads"]
	for bi in range(names.size()):
		sk.add_bone(names[bi])
	for bi in range(names.size()):
		sk.set_bone_parent(bi, parents[bi])
		var rel: Vector3 = heads[bi] - (heads[parents[bi]] if parents[bi] >= 0 else Vector3.ZERO)
		sk.set_bone_rest(bi, Transform3D(Basis(), rel))
	sk.reset_bone_poses()
	root.add_child(sk)
	var mi := MeshInstance3D.new()
	mi.name = "Body"
	mi.mesh = rigd["mesh"]
	mi.skin = rigd["skin"]
	sk.add_child(mi)
	mi.skeleton = NodePath("..")
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	root.add_child(ap)
	ap.add_animation_library("", rigd["library"])
	return root


## the bones' global rests turned by `rots` ({bone: Basis}): the point `p` (model space, carried by `bone`) where it goes
static func fk_point(rigd: Dictionary, rots: Dictionary, bone: String, p: Vector3) -> Vector3:
	var names: PackedStringArray = rigd["names"]
	var parents: PackedInt32Array = rigd["parents"]
	var heads: PackedVector3Array = rigd["heads"]
	var bi: int = (rigd["idx"] as Dictionary)[bone]
	var chain: Array[int] = []
	var c := bi
	while c >= 0:
		chain.push_front(c)
		c = parents[c]
	var G := Transform3D()
	for k in chain:
		var rel: Vector3 = heads[k] - (heads[parents[k]] if parents[k] >= 0 else Vector3.ZERO)
		G = G * Transform3D(Basis(), rel) * Transform3D(rots.get(names[k], Basis()), Vector3.ZERO)
	return G * (p - heads[bi])


## the bow of the neck that brings the muzzle down to `y`, split over the neck's bones by `share`, the head held at `down`
## (its pitch in the world: about 1.5 hangs it nose to the ground, whatever the neck's bow): the least bow that reaches,
## scanned up to `most` (a long neck's own limit; past the lowest point the neck folds under, so the reach is not monotonic
## and a bisection lands on the fold); where nothing reaches, the bow of the lowest point
static func _bow_to(rigd: Dictionary, neck: Array, share: Array, head: String, muzzle: Vector3, y: float, down: float, most := 1.9) -> float:
	var best := 0.0
	var best_y := INF
	var a := 0.0
	while a <= most:
		var rots := {}
		for k in range(neck.size()):
			rots[neck[k]] = Basis(Vector3.RIGHT, a * float(share[k]))
		rots[head] = Basis(Vector3.RIGHT, down - a) * (rots.get(head, Basis()) as Basis)
		var my := fk_point(rigd, rots, head, muzzle).y
		if my <= y:
			return a
		if my < best_y:
			best_y = my
			best = a
		a += 0.02
	return best


# ---------------------------------------------------------------------------------------------------------------------
# THE CLIPS: every clip keys every bone (a rotation track each, the root a position track too), so a cross-fade from any
# clip to any other has every bone to go to. Loops are whole periods of every wave in them.
# ---------------------------------------------------------------------------------------------------------------------

static func _clips(rigd: Dictionary) -> AnimationLibrary:
	var spec: Dictionary = rigd["spec"]
	var lib := AnimationLibrary.new()
	var kind := String(spec["kind"])
	var cyc := float(spec.get("cycle", 1.0))
	lib.add_animation("idle", _bake(rigd, "idle", 8.0, true))
	lib.add_animation("walk", _bake(rigd, "walk", cyc, true))
	var third: Array = spec.get("third", ["graze", "graze"])
	lib.add_animation(String(third[0]), _bake(rigd, String(third[1]), float(spec.get("third_len", 6.0)), true))
	if kind == "perch":
		lib.add_animation("spread", _bake(rigd, "spread", 8.0, true))
	return lib


static func _bake(rigd: Dictionary, clip: String, length: float, loop: bool) -> Animation:
	var spec: Dictionary = rigd["spec"]
	var names: PackedStringArray = rigd["names"]
	var heads: PackedVector3Array = rigd["heads"]
	var a := Animation.new()
	a.length = length
	a.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	var rt := {}
	for bi in range(names.size()):
		var t := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(t, NodePath("Skeleton3D:" + names[bi]))
		a.track_set_interpolation_type(t, Animation.INTERPOLATION_CUBIC)
		rt[names[bi]] = t
	var root := names[0]
	var pt := a.add_track(Animation.TYPE_POSITION_3D)
	a.track_set_path(pt, NodePath("Skeleton3D:" + root))
	a.track_set_interpolation_type(pt, Animation.INTERPOLATION_CUBIC)
	var pre := _prepare(rigd, clip)
	var n := maxi(2, int(round(length * FPS)))
	for f in range(n + 1):
		var tt := length * float(f) / float(n)
		var u := tt / length
		var pose: Dictionary = _pose(spec, clip, u, length, pre)
		for bn: String in names:
			var e: Vector3 = pose.get(bn, Vector3.ZERO)
			a.rotation_track_insert_key(rt[bn], tt, Basis.from_euler(e).get_rotation_quaternion())
		a.position_track_insert_key(pt, tt, heads[0] + (pose.get("__root", Vector3.ZERO) as Vector3))
	return a


## what a clip needs worked out once: the graze's bow
static func _prepare(rigd: Dictionary, clip: String) -> Dictionary:
	var spec: Dictionary = rigd["spec"]
	var pre := {}
	if clip in ["graze", "feed", "filter", "crouch"] and spec.has("neck"):
		pre["bow"] = _bow_to(rigd, spec["neck"], spec["share"], String(spec["head"]), spec["muzzle"],
			float(spec.get("graze_y", 0.06)), float(spec.get("head_world", 1.4)), float(spec.get("bow_max", 1.9)))
		var rots := {}
		for k in range((spec["neck"] as Array).size()):
			rots[spec["neck"][k]] = Basis(Vector3.RIGHT, float(pre["bow"]) * float(spec["share"][k]))
		rots[String(spec["head"])] = Basis(Vector3.RIGHT, float(spec.get("head_world", 1.4)) - float(pre["bow"])) * (rots.get(String(spec["head"]), Basis()) as Basis)
		pre["reach"] = fk_point(rigd, rots, String(spec["head"]), spec["muzzle"])
		rigd["graze_reach"] = pre["reach"]
		rigd["graze_bow"] = pre["bow"]
	return pre


static func _w(u: float, k: float, ph := 0.0) -> float:
	return sin(TAU * (u * k + ph))


## the pose at u (0..1 through the clip): {bone: Vector3(pitch, yaw, roll)}, "__root": the root's offset
static func _pose(spec: Dictionary, clip: String, u: float, length: float, pre: Dictionary) -> Dictionary:
	var P := {}
	var kind := String(spec["kind"])
	var neck: Array = spec.get("neck", [])
	var share: Array = spec.get("share", [])
	var head := String(spec.get("head", "Head"))
	var tails: Array = spec.get("tail", [])
	var root := Vector3.ZERO
	match clip:
		"idle":
			# the breath; a slow look about (three turns in the loop), the ears' flick, the tail's swish
			var look := 0.32 * _w(u, 1.0) + 0.12 * _w(u, 3.0, 0.2)
			if neck.size() > 0:
				P[neck[0]] = Vector3(0.03 * _w(u, 2.0), 0.45 * look, 0.0)
			P[head] = Vector3(0.05 * _w(u, 2.0, 0.3), 0.55 * look, 0.04 * _w(u, 1.0, 0.6))
			root = Vector3(0.0, 0.006 * _w(u, 4.0), 0.0)
			for e: String in ["EarL", "EarR"]:
				var flick := maxf(0.0, _w(u, 2.0, 0.1 if e == "EarL" else 0.6))
				P[e] = Vector3(-0.1 * pow(flick, 6.0), 0.0, (0.35 if e == "EarL" else -0.35) * pow(flick, 8.0))
			for ti in range(tails.size()):
				P[tails[ti]] = Vector3(0.05 * _w(u, 2.0, 0.15 * ti), 0.18 * _w(u, 4.0, 0.12 * ti) * (1.0 + ti * 0.4), 0.0)
			if kind == "perch":
				# the condor shifts on its perch, the wings settle
				P["Body"] = Vector3(0.02 * _w(u, 1.0), 0.0, 0.025 * _w(u, 2.0))
				P["WingL"] = Vector3(0.0, 0.0, 0.04 * maxf(0.0, _w(u, 1.0, 0.3)))
				P["WingR"] = Vector3(0.0, 0.0, -0.04 * maxf(0.0, _w(u, 1.0, 0.3)))
		"walk":
			root = _legs(spec, u, P)
			# the head and neck nod with the step; a pacer sways side to side
			var nod := 0.05 * _w(u, 2.0, 0.1)
			if neck.size() > 0:
				P[neck[0]] = Vector3(nod, 0.0, 0.0)
			P[head] = Vector3(-0.6 * nod, 0.0, 0.0)
			for ti in range(tails.size()):
				P[tails[ti]] = Vector3(0.06 * _w(u, 2.0, 0.1 * ti), 0.10 * _w(u, 1.0, 0.1 * ti), 0.0)
		"graze", "feed", "filter":
			var bow: float = pre.get("bow", 0.8)
			# down, cropping: the head works at the sward (or sweeps the water upside down: the flamingo's filter)
			var crop := 0.06 * _w(u, 6.0)
			var sweep := 0.0
			if clip == "filter":
				sweep = 0.30 * _w(u, 2.0)
			for k in range(neck.size()):
				P[neck[k]] = Vector3(bow * float(share[k]) + (0.5 * crop if k == neck.size() - 1 else 0.0), sweep * (0.6 if k == 0 else 0.2), 0.0)
			var hl := float(spec.get("head_world", 1.4)) - bow
			P[head] = Vector3(hl + crop, sweep * 0.3, 0.0)
			if clip == "filter":
				# the head turned over, the bill upside down in the water
				P[head] = Vector3(hl + 0.04 * _w(u, 6.0), sweep * 0.3, 0.0)
			if clip == "feed" and kind == "perch":
				# the condor tears at a carcass: hard tugs
				P[head] = Vector3(hl + 0.22 * pow(maxf(0.0, _w(u, 4.0)), 3.0), 0.1 * _w(u, 2.0), 0.0)
			for e: String in ["EarL", "EarR"]:
				P[e] = Vector3(0.12, 0.0, (0.1 if e == "EarL" else -0.1) * _w(u, 3.0))
			for ti in range(tails.size()):
				P[tails[ti]] = Vector3(0.04, 0.22 * _w(u, 3.0, 0.1 * ti), 0.0)
			# a shifted weight now and then: the trunk leans
			root = Vector3(0.0, -0.01, 0.0)
		"crouch":
			# the puma low on its ledge, watching: the trunk down on bent legs, the head up, the tail tip twitching
			var dn := float(spec.get("crouch_drop", 0.25))
			root = Vector3(0.0, -dn, 0.0)
			for L: String in ["FL", "FR"]:
				P[L + "_Up"] = Vector3(-0.35, 0.0, 0.0)
				P[L + "_Lo"] = Vector3(0.75, 0.0, 0.0)
				P[L + "_Ft"] = Vector3(-0.4, 0.0, 0.0)
			for L: String in ["BL", "BR"]:
				P[L + "_Up"] = Vector3(0.55, 0.0, 0.0)
				P[L + "_Lo"] = Vector3(-0.95, 0.0, 0.0)
				P[L + "_Ft"] = Vector3(0.4, 0.0, 0.0)
			if neck.size() > 0:
				P[neck[0]] = Vector3(0.15, 0.25 * _w(u, 1.0), 0.0)
			P[head] = Vector3(-0.2, 0.2 * _w(u, 1.0, 0.1), 0.0)
			for ti in range(tails.size()):
				P[tails[ti]] = Vector3(0.05 if ti == 0 else 0.0, (0.05 + 0.25 * ti) * _w(u, 3.0, 0.15 * ti), 0.0)
		"spread":
			# the condor suns: the wings held out and down, the head drawn in
			var hold := smoothstep(0.0, 0.25, u) * (1.0 - smoothstep(0.75, 1.0, u))
			P["WingL"] = Vector3(0.0, -0.35 * hold, 1.15 * hold)
			P["WingR"] = Vector3(0.0, 0.35 * hold, -1.15 * hold)
			if neck.size() > 0:
				P[neck[0]] = Vector3(-0.15 * hold, 0.2 * _w(u, 2.0), 0.0)
			P[head] = Vector3(0.1 * hold, 0.3 * _w(u, 2.0, 0.2), 0.0)
			for ti in range(tails.size()):
				P[tails[ti]] = Vector3(-0.2 * hold, 0.0, 0.0)
	P["__root"] = root
	return P


## the legs through one walk cycle; returns the root's bob
static func _legs(spec: Dictionary, u: float, P: Dictionary) -> Vector3:
	var gait := String(spec.get("gait", "walk"))
	var A := float(spec.get("swing", 0.35))
	var F := float(spec.get("flex", 0.7))
	var ph := {}
	match gait:
		"pace":
			ph = {"FL": 0.0, "BL": 0.08, "FR": 0.5, "BR": 0.58}
		"walk":
			ph = {"BL": 0.0, "FL": 0.25, "BR": 0.5, "FR": 0.75}
		"bound":
			ph = {"BL": 0.0, "BR": 0.04, "FL": 0.5, "FR": 0.54}
		"biped":
			ph = {"L": 0.0, "R": 0.5}
	var bob := 0.0
	for L: String in ph:
		var t := u + float(ph[L])
		var a := A * sin(TAU * t)
		# the foot goes forward (the swing) while the leg's angle falls: then it lifts
		var lift := pow(maxf(0.0, -cos(TAU * t)), 1.4)
		var hind := L.begins_with("B") or gait == "biped"
		if gait == "biped":
			# a bird's leg: the visible joint is the ankle, it folds back as the foot comes forward
			P[L + "_Up"] = Vector3(a, 0.0, 0.0)
			P[L + "_Lo"] = Vector3(-F * lift, 0.0, 0.0)
			P[L + "_Ft"] = Vector3(0.6 * F * lift, 0.0, 0.0)
		else:
			P[L + "_Up"] = Vector3(a, 0.0, 0.0)
			# a knee folds back (the fore), a hock forward (the hind)
			P[L + "_Lo"] = Vector3((-F if hind else F) * lift, 0.0, 0.0)
			P[L + "_Ft"] = Vector3((0.5 * F if hind else -0.5 * F) * lift, 0.0, 0.0)
		bob += lift
	var lean := 0.0
	var sway := 0.0
	var amp := float(spec.get("bob", 0.02))
	match gait:
		"pace":
			sway = 0.035 * sin(TAU * u)
		"bound":
			lean = 0.12 * sin(TAU * u)
			amp *= 2.5
		"biped":
			sway = 0.05 * sin(TAU * u)
	var root_bone := String(spec["bones"][0][0])
	P[root_bone] = Vector3(lean, 0.0, sway)
	return Vector3(0.0, amp * cos(TAU * u * (1.0 if gait == "bound" else 2.0)), 0.0)


## how fast the clip's feet carry the animal (m/s): a foot sweeps back 2 L sin(swing) under the body in its stance, half
## the cycle, so the feet do not skate
static func walk_speed(spec: Dictionary) -> float:
	return 4.0 * float(spec.get("leg_len", 0.8)) * sin(float(spec.get("swing", 0.35))) / float(spec.get("cycle", 1.0))


# ---------------------------------------------------------------------------------------------------------------------
# PHASE 6: NATIVE GODOT 4.7 TwoBoneIK3D TERRAIN SLOPE FOOT-PLANTING (< 35 m HERO TIER)
# ---------------------------------------------------------------------------------------------------------------------

static func _discover_ik_legs(rigd: Dictionary) -> Array:
	var idx: Dictionary = rigd["idx"]
	var legs := []
	for tag: String in ["FL", "FR", "BL", "BR", "L", "R"]:
		var u_nm := tag + "_Up"
		var l_nm := tag + "_Lo"
		var f_nm := tag + "_Ft"
		if idx.has(u_nm) and idx.has(l_nm) and idx.has(f_nm):
			var is_hind := tag.begins_with("B")
			legs.append([tag, int(idx[u_nm]), int(idx[l_nm]), int(idx[f_nm]), is_hind])
	return legs


## Attaches a Godot 4.7 `TwoBoneIK3D` modifier + per-foot `Marker3D` targets & poles onto `inst` (`instance(rigd)`).
## Call `update_slope_ik(ik_rig, world_xz, yaw_rad, terrain_h)` when placing or moving the animal on uneven ground.
static func attach_slope_ik(inst: Node3D, rigd: Dictionary) -> Dictionary:
	var skel := inst.get_node_or_null("Skeleton3D") as Skeleton3D
	if skel == null:
		return {}
	var legs := _discover_ik_legs(rigd)
	if legs.is_empty():
		return {}
	var heads: PackedVector3Array = rigd["heads"]
	var aabb: AABB = rigd["aabb"]
	var sole_y := aabb.position.y

	var ik := TwoBoneIK3D.new()
	ik.name = "SlopeTwoBoneIK47"
	skel.add_child(ik)
	ik.set_setting_count(legs.size())

	var targets: Array[Marker3D] = []
	var poles: Array[Marker3D] = []
	var sole_offs := PackedFloat32Array()
	var max_reaches := PackedFloat32Array()

	for li in range(legs.size()):
		var lg: Array = legs[li]
		var tag: String = lg[0]
		var up_bi: int = lg[1]
		var lo_bi: int = lg[2]
		var ft_bi: int = lg[3]
		var is_hind: bool = lg[4]

		var tgt := Marker3D.new()
		tgt.name = "IKTarget_" + tag
		inst.add_child(tgt)
		tgt.position = heads[ft_bi]
		targets.append(tgt)

		var pole := Marker3D.new()
		pole.name = "IKPole_" + tag
		inst.add_child(pole)
		# Foreleg knee bends back (-Z) or forward (+Z) according to rest bend; hind hock bends backward (-Z)
		var bend_z := -1.0 if is_hind else 1.0
		pole.position = heads[lo_bi] + Vector3(0.0, 0.05, bend_z * 0.95)
		poles.append(pole)

		sole_offs.append(maxf(heads[ft_bi].y - sole_y, 0.0))
		var reach := (heads[up_bi].distance_to(heads[lo_bi]) + heads[lo_bi].distance_to(heads[ft_bi])) * 0.975
		max_reaches.append(maxf(reach, 0.08))

		ik.set_root_bone(li, up_bi)
		ik.set_middle_bone(li, lo_bi)
		ik.set_end_bone(li, ft_bi)
		ik.set_pole_direction(li, SkeletonModifier3D.SECONDARY_DIRECTION_PLUS_Z if bend_z > 0.0 else SkeletonModifier3D.SECONDARY_DIRECTION_MINUS_Z)
		ik.set_target_node(li, ik.get_path_to(tgt))
		ik.set_pole_node(li, ik.get_path_to(pole))

	var state := {
		"instance": inst,
		"skeleton": skel,
		"rigd": rigd,
		"ik_node": ik,
		"legs": legs,
		"targets": targets,
		"poles": poles,
		"sole_offs": sole_offs,
		"max_reaches": max_reaches,
		"sole_y": sole_y,
		"terrain_h": Callable(),
		"live_foot_err_m": -1.0,
	}
	skel.skeleton_updated.connect(func():
		var fn: Callable = state["terrain_h"]
		if fn.is_valid():
			state["live_foot_err_m"] = _compute_live_foot_err(skel, legs, sole_offs, inst.scale.y, fn)
	)
	return state


## Plants all leg `TwoBoneIK3D` targets onto `terrain_h(x, z)` and pitches/seats `inst` so hips never over-extend.
static func update_slope_ik(state: Dictionary, world_xz: Vector2, yaw_rad: float, terrain_h: Callable, scale_f := 1.0) -> void:
	if state.is_empty() or not terrain_h.is_valid():
		return
	var inst: Node3D = state["instance"]
	if not inst.is_inside_tree():
		return
	state["terrain_h"] = terrain_h
	var heads: PackedVector3Array = state["rigd"]["heads"]
	var legs: Array = state["legs"]
	var targets: Array = state["targets"]
	var sole_offs: PackedFloat32Array = state["sole_offs"]
	var max_reaches: PackedFloat32Array = state["max_reaches"]
	var sole_y := float(state["sole_y"])

	var yaw_b := Basis.from_euler(Vector3(0.0, yaw_rad, 0.0))
	var foot_w := PackedVector3Array()
	var sum_gy := 0.0
	for li in range(legs.size()):
		var ft_bi: int = legs[li][3]
		var loc_ft := heads[ft_bi] * scale_f
		var off_xz := yaw_b * Vector3(loc_ft.x, 0.0, loc_ft.z)
		var wx := world_xz.x + off_xz.x
		var wz := world_xz.y + off_xz.z
		var gy := float(terrain_h.call(wx, wz))
		if not is_finite(gy):
			gy = 0.0
		sum_gy += gy
		foot_w.append(Vector3(wx, gy + sole_offs[li] * scale_f, wz))

	# Estimate terrain normal under body for subtle natural pitch/roll lean (55% blend so legs absorb micro-relief)
	var eps := 0.45 * scale_f
	var h_xp := float(terrain_h.call(world_xz.x + eps, world_xz.y))
	var h_xn := float(terrain_h.call(world_xz.x - eps, world_xz.y))
	var h_zp := float(terrain_h.call(world_xz.x, world_xz.y + eps))
	var h_zn := float(terrain_h.call(world_xz.x, world_xz.y - eps))
	var gn := Vector3(h_xn - h_xp, 2.0 * eps, h_zn - h_zp).normalized() if (is_finite(h_xp) and is_finite(h_zp)) else Vector3.UP
	var up_lean := Vector3.UP.lerp(gn, 0.52).normalized()
	var fwd_raw := yaw_b.z
	var rgt := up_lean.cross(fwd_raw).normalized()
	var fwd := rgt.cross(up_lean).normalized()
	var full_basis := Basis(rgt, up_lean, fwd).scaled(Vector3.ONE * scale_f)

	var body_y := (sum_gy / float(legs.size())) - sole_y * scale_f
	for _it in range(4):
		var cand_xf := Transform3D(full_basis, Vector3(world_xz.x, body_y, world_xz.y))
		var max_over := 0.0
		for li in range(legs.size()):
			var up_bi: int = legs[li][1]
			var hip_w := cand_xf * heads[up_bi]
			var max_r := max_reaches[li] * scale_f
			var d := hip_w.distance_to(foot_w[li])
			if d > max_r and hip_w.y > foot_w[li].y:
				max_over = maxf(max_over, (d - max_r) * 1.12)
		if max_over <= 1e-4:
			break
		body_y -= max_over

	inst.global_transform = Transform3D(full_basis, Vector3(world_xz.x, body_y, world_xz.y))
	for li in range(legs.size()):
		(targets[li] as Marker3D).global_position = foot_w[li]


static func measure_slope_foot_error(state: Dictionary) -> float:
	if float(state.get("live_foot_err_m", -1.0)) >= 0.0:
		return float(state["live_foot_err_m"])
	var fn: Callable = state.get("terrain_h", Callable())
	if not fn.is_valid():
		return -1.0
	var inst: Node3D = state["instance"]
	return _compute_live_foot_err(state["skeleton"], state["legs"], state["sole_offs"], inst.scale.y, fn)


static func _compute_live_foot_err(skel: Skeleton3D, legs: Array, sole_offs: PackedFloat32Array, scale_y: float, terrain_h: Callable) -> float:
	var max_err := 0.0
	for li in range(legs.size()):
		var ft_bi: int = legs[li][3]
		var gp := (skel.global_transform * skel.get_bone_global_pose(ft_bi)).origin
		var sole_wy := gp.y - sole_offs[li] * scale_y
		var gy := float(terrain_h.call(gp.x, gp.z))
		if is_finite(gy):
			max_err = maxf(max_err, absf(sole_wy - gy))
	return max_err

