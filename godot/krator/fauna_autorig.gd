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
##   "kind"        "quad" (four legs FL FR BL BR, each _Up _Lo _Ft), "wader" (two legs L R, _Up _Lo _Ft; a long neck),
##                 "perch" (two short legs L R, _Up _Ft; wings WingL WingR; a tail),
##                 "hexapod" (six walking legs FL FR ML MR BL BR, each _Up _Lo _Ft, on Pelvis -> Spine -> MidThorax -> Chest;
##                   two-bone planted-foot IK; bakes idle, walk, run and third),
##                 "centaur" (either Krator's six-limbed facultative centaur FL FR arms + ML MR dual/forelegs + BL BR hind legs,
##                   or an upright-torso centaur FL FR BL BR lower legs + UpperSpine -> Torso + ArmL ArmR arms; bakes idle,
##                   walk, run, third, and climb when "climbs": true)
##   "bones"       [[name, parent or "", head Vector3, tip Vector3], ...], parents before children
##   "gates"       {bone: {"box": AABB, "surf": [surface indices]}}: where a bone may weigh (absent: anywhere)
##   "neck"        the bones that bow (graze), "head" and "muzzle" (the head's tip, for the graze's reach)
##   "gait"        quad/bird: "pace", "walk" (four-beat), "bound" (a rodent's hop), "biped"
##                 hexapod:   "tripod" (alternating 3+3), "wave" (metachronal rear-to-front), "ripple" (6-beat)
##                 centaur:   "centaur" / "walk" / "trot" / "pace"; "centaur_mid": "dual" (arms at walk, forelegs at run) or "leg"
##   "cycle"       the walk's period (s); "stride" ground sweep (m); "duty" stance fraction; "lift" step clearance (m)
##   "swing"       the legs' swing (rad); "flex" the lower legs' lift (rad)
##   "graze_y"     where the muzzle reaches in the graze (m over the feet); "third" [clip_name, clip_kind]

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
		var c_planes: Array = []
		var c_hasplanes := PackedByteArray()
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
			var pls: Array = g.get("planes", [])
			c_planes.append(pls)
			c_hasplanes.append(1 if not pls.is_empty() else 0)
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
				if c_hasplanes[ci] == 1:
					var ok_pl := true
					for pl_v: Variant in (c_planes[ci] as Array):
						var pl: Array = pl_v
						if (pl[0] as Vector3).dot(p) < float(pl[1]):
							ok_pl = false
							break
					if not ok_pl:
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
		if _is_ik_spec(spec):
			_enforce_limb_island_coherence(V, arrays[Mesh.ARRAY_INDEX], names, heads, tips, bones, wts, c_id, c_hasbox, c_box, c_hasplanes, c_planes)
			_smooth_limb_junction_weights(V, arrays[Mesh.ARRAY_INDEX], names, parents, heads, tips, idx, bones, wts)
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
	if String(spec.get("kind", "")) == "centaur":
		_calibrate_centaur_limb_ground(rigd)
	rigd["library"] = _clips(rigd)
	return rigd


static func _calibrate_centaur_limb_ground(rigd: Dictionary) -> void:
	var rspec: Dictionary = rigd["spec"]
	if not bool(rspec.get("auto_splay", false)) or bool(rspec.get("lock_limb_ground_y", false)):
		return
	var mesh: ArrayMesh = rigd["mesh"]
	var names: PackedStringArray = rigd["names"]
	var heads: PackedVector3Array = rigd["heads"]
	var n_bones := names.size()
	var samples: Array = []
	for si in range(mesh.get_surface_count()):
		var arr := mesh.surface_get_arrays(si)
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var B: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var W: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		for vi in range(V.size()):
			var b0 := B[vi * 4]
			var bn := names[b0]
			var tag := ""
			for cand: String in ["BL", "BR", "ML", "MR", "FL", "FR"]:
				if bn.begins_with(cand + "_"):
					tag = cand
					break
			if tag == "":
				continue
			samples.append([tag, V[vi], b0, W[vi * 4], B[vi * 4 + 1], W[vi * 4 + 1], B[vi * 4 + 2], W[vi * 4 + 2]])
	if samples.is_empty():
		return
	var lgy_map: Dictionary = (rspec.get("limb_ground_y", {}) as Dictionary).duplicate()
	for _iter in range(2):
		rspec["limb_ground_y"] = lgy_map
		var limbs := _prepare_limbs(rigd)
		var elev_tags: Array[String] = []
		for lt_c: String in ["ML", "MR", "FL", "FR"]:
			if limbs.has(lt_c) and bool(limbs[lt_c]["elevated"]):
				elev_tags.append(lt_c)
		if elev_tags.is_empty():
			return
		var crouch := _calc_stance_crouch(rspec, limbs)
		var root_off := Vector3(0.0, -crouch, 0.0)
		var P := {}
		for ht: String in ["BL", "BR"]:
			if limbs.has(ht):
				_ik_solve(rigd, limbs[ht], P, root_off, limbs[ht]["ground_ankle"] as Vector3, 0.0)
		for lt: String in elev_tags:
			_ik_solve(rigd, limbs[lt], P, root_off, limbs[lt]["ground_ankle"] as Vector3, 0.0)
		var xforms: Array[Transform3D] = []
		xforms.resize(n_bones)
		for bi in range(n_bones):
			xforms[bi] = _bone_global_xf(rigd, P, root_off, bi) * Transform3D(Basis(), -heads[bi])
		var min_y := {"BL": INF, "BR": INF, "ML": INF, "MR": INF, "FL": INF, "FR": INF}
		for s_v: Variant in samples:
			var s: Array = s_v
			var stag := String(s[0])
			var vp: Vector3 = s[1]
			var py := (xforms[int(s[2])] * vp).y * float(s[3])
			var w1 := float(s[5])
			if w1 > 0.0:
				py += (xforms[int(s[4])] * vp).y * w1
			var w2 := float(s[7])
			if w2 > 0.0:
				py += (xforms[int(s[6])] * vp).y * w2
			if py < float(min_y[stag]):
				min_y[stag] = py
		var b_min := minf(float(min_y["BL"]), float(min_y["BR"]))
		var floor_y := b_min if is_finite(b_min) else (rigd["aabb"] as AABB).position.y
		for lt_u: String in elev_tags:
			var rmin := float(min_y[lt_u])
			if not is_finite(rmin):
				continue
			var lb_u: Dictionary = limbs[lt_u]
			var cur_gy := float(lb_u["ground_y"])
			var hip_y := (lb_u["hip"] as Vector3).y
			var tot_l := float(lb_u["tot"])
			var err := rmin - floor_y
			lgy_map[lt_u] = clampf(cur_gy - err, floor_y - 0.12 * tot_l, hip_y - 0.18 * tot_l)
	rspec["limb_ground_y"] = lgy_map


static func _is_ik_spec(spec: Dictionary) -> bool:
	return bool(spec.get("ik_legs", false)) or (String(spec.get("kind", "")) in ["hexapod", "centaur"])


static func _limb_group_of(bname: String) -> String:
	for pfx: String in ["FL_", "FR_", "ML_", "MR_", "BL_", "BR_", "ArmL_", "ArmR_", "L_", "R_"]:
		if bname.begins_with(pfx):
			return pfx.substr(0, pfx.length() - 1)
	return ""


## welds coincident split-normal triangle corners (0.125 mm) and triangle edges into connected mesh-island root indices
static func _build_welded_islands(V: PackedVector3Array, idx_var: Variant) -> PackedInt32Array:
	var n := V.size()
	var parent := PackedInt32Array()
	parent.resize(n)
	for i in range(n):
		parent[i] = i
	var pos_map := {}
	for i in range(n):
		var p := V[i]
		var pk := Vector3i(int(round(p.x * 8000.0)), int(round(p.y * 8000.0)), int(round(p.z * 8000.0)))
		if pos_map.has(pk):
			var r0 := int(pos_map[pk])
			while parent[r0] != r0:
				parent[r0] = parent[parent[r0]]
				r0 = parent[r0]
			var r1 := i
			while parent[r1] != r1:
				parent[r1] = parent[parent[r1]]
				r1 = parent[r1]
			if r0 != r1:
				parent[r1] = r0
		else:
			pos_map[pk] = i
	if idx_var is PackedInt32Array and (idx_var as PackedInt32Array).size() >= 3:
		var IDX: PackedInt32Array = idx_var
		for t in range(0, IDX.size() - 2, 3):
			var i0 := IDX[t]; var i1 := IDX[t + 1]; var i2 := IDX[t + 2]
			if i0 >= n or i1 >= n or i2 >= n:
				continue
			var r0 := i0
			while parent[r0] != r0:
				parent[r0] = parent[parent[r0]]
				r0 = parent[r0]
			var r1 := i1
			while parent[r1] != r1:
				parent[r1] = parent[parent[r1]]
				r1 = parent[r1]
			if r0 != r1:
				parent[r1] = r0
			var r2 := i2
			while parent[r2] != r2:
				parent[r2] = parent[parent[r2]]
				r2 = parent[r2]
			if r0 != r2:
				parent[r2] = r0
	else:
		for t in range(0, n - 2, 3):
			var r0 := t
			while parent[r0] != r0:
				parent[r0] = parent[parent[r0]]
				r0 = parent[r0]
			for j in [t + 1, t + 2]:
				var rj := int(j)
				while parent[rj] != rj:
					parent[rj] = parent[parent[rj]]
					rj = parent[rj]
				if r0 != rj:
					parent[rj] = r0
	for i in range(n):
		var r := i
		while parent[r] != r:
			r = parent[r]
		parent[i] = r
	return parent


## prevents lateral limb islands from splitting across two limbs, insulates midline torso/rump/tail/head islands, and binds biped folded forearms/wings to axial Chest
static func _enforce_limb_island_coherence(V: PackedVector3Array, idx_var: Variant, names: PackedStringArray, heads: PackedVector3Array, tips: PackedVector3Array, bones: PackedInt32Array, wts: PackedFloat32Array, c_id := PackedInt32Array(), c_hasbox := PackedByteArray(), c_box: Array[AABB] = [], c_hasplanes := PackedByteArray(), c_planes: Array = []) -> void:
	var n := V.size()
	if n < 3:
		return
	var nb := names.size()
	var b_grp := PackedStringArray()
	var b_ab := PackedVector3Array()
	var b_l2 := PackedFloat32Array()
	var bi_lup := -1
	var bi_lft := -1
	var bi_fup := -1
	var bi_head := -1
	for bi in range(nb):
		b_grp.append(_limb_group_of(names[bi]))
		if names[bi] == "L_Up":
			bi_lup = bi
		elif names[bi] == "L_Ft":
			bi_lft = bi
		elif names[bi] == "FL_Up":
			bi_fup = bi
		elif names[bi] == "Head":
			bi_head = bi
		var ab := tips[bi] - heads[bi]
		b_ab.append(ab)
		b_l2.append(maxf(ab.length_squared(), 1e-10))
	var is_biped_skel := (bi_lup >= 0 and bi_lft >= 0 and bi_fup < 0)
	var bip_hip := heads[bi_lup] if is_biped_skel else Vector3.ZERO
	var bip_ank := heads[bi_lft] if is_biped_skel else Vector3.ZERO
	var bip_span := maxf(bip_hip.y - bip_ank.y, 0.12) if is_biped_skel else 1.0
	var parent := _build_welded_islands(V, idx_var)
	var comps := {}
	var z_min_all := INF
	var z_max_all := -INF
	for vi in range(n):
		z_min_all = minf(z_min_all, V[vi].z)
		z_max_all = maxf(z_max_all, V[vi].z)
		var r := parent[vi]
		if not comps.has(r):
			comps[r] = {"verts": [], "xmin": V[vi].x, "xmax": V[vi].x, "ymin": V[vi].y, "ymax": V[vi].y, "zmin": V[vi].z, "zmax": V[vi].z, "gw": {}}
		var c: Dictionary = comps[r]
		(c["verts"] as Array).append(vi)
		c["xmin"] = minf(float(c["xmin"]), V[vi].x)
		c["xmax"] = maxf(float(c["xmax"]), V[vi].x)
		c["ymin"] = minf(float(c["ymin"]), V[vi].y)
		c["ymax"] = maxf(float(c["ymax"]), V[vi].y)
		c["zmin"] = minf(float(c["zmin"]), V[vi].z)
		c["zmax"] = maxf(float(c["zmax"]), V[vi].z)
		var gw: Dictionary = c["gw"]
		for k in range(3):
			var w := wts[vi * 4 + k]
			if w <= 0.0:
				continue
			var grp := b_grp[bones[vi * 4 + k]]
			if grp != "":
				gw[grp] = float(gw.get(grp, 0.0)) + w
	var z_span_all := maxf(z_max_all - z_min_all, 0.1)
	var lat_count := 0
	for r0 in comps:
		var cm0: Dictionary = comps[r0]
		if not (float(cm0["xmin"]) < 0.004 and float(cm0["xmax"]) > -0.004) and (cm0["verts"] as Array).size() >= 18:
			lat_count += 1
	var has_gate_arrays := c_id.size() > 0
	for r in comps:
		var c2: Dictionary = comps[r]
		var xmin := float(c2["xmin"])
		var xmax := float(c2["xmax"])
		var is_midline := (xmin < 0.004 and xmax > -0.004) or (float(c2["zmax"]) - float(c2["zmin"]) > 0.78 * z_span_all)
		var is_biped_forearm := is_biped_skel and float(c2["ymin"]) > bip_ank.y + 0.60 * bip_span and float(c2["zmax"]) > bip_hip.z + 0.30 * bip_span
		var is_cranial_appendage := false
		if not is_midline and not is_biped_forearm and bi_head >= 0 and bi_fup >= 0 and (c2["verts"] as Array).size() < 160:
			if float(c2["ymin"]) > heads[bi_fup].y + 0.25 * maxf(heads[bi_head].y - heads[bi_fup].y, 0.15):
				var cmid := 0.5 * Vector3(xmin + xmax, float(c2["ymin"]) + float(c2["ymax"]), float(c2["zmin"]) + float(c2["zmax"]))
				var ap_hd := cmid - heads[bi_head]
				var t_hd := clampf(ap_hd.dot(b_ab[bi_head]) / b_l2[bi_head], 0.0, 1.0)
				var d_hd := (ap_hd - b_ab[bi_head] * t_hd).length()
				var d_arm := INF
				for bi_a in range(nb):
					if b_grp[bi_a] == "FL" or b_grp[bi_a] == "FR":
						var ap_a := cmid - heads[bi_a]
						var t_a := clampf(ap_a.dot(b_ab[bi_a]) / b_l2[bi_a], 0.0, 1.0)
						d_arm = minf(d_arm, (ap_a - b_ab[bi_a] * t_a).length())
				if d_hd < 0.78 * d_arm:
					is_cranial_appendage = true
		if is_midline or is_biped_forearm or is_cranial_appendage:
			# Keep midline body/rump/tail/coxal/head islands, cranial ears/horns, AND biped folded forearms/quills 100% on axial bones!
			if (not is_biped_forearm and not is_cranial_appendage and lat_count < 2) or (c2["gw"] as Dictionary).is_empty():
				continue
			for vi_m_v: Variant in (c2["verts"] as Array):
				var vi_m := int(vi_m_v)
				var has_limb_w := false
				for km in range(3):
					if wts[vi_m * 4 + km] > 0.0 and b_grp[bones[vi_m * 4 + km]] != "":
						has_limb_w = true
						break
				if not has_limb_w:
					continue
				var pm := V[vi_m]
				var bm0 := -1; var bm1 := -1; var bm2 := -1
				var wm0 := 0.0; var wm1 := 0.0; var wm2 := 0.0
				if is_cranial_appendage and bi_head >= 0:
					bm0 = bi_head
					wm0 = 1.0
				elif has_gate_arrays:
					for ci in range(c_id.size()):
						var bi_c := c_id[ci]
						if b_grp[bi_c] != "":
							continue
						if c_hasbox[ci] == 1 and not c_box[ci].has_point(pm):
							continue
						if c_hasplanes[ci] == 1:
							var ok_pl_m := true
							for pl_mv: Variant in (c_planes[ci] as Array):
								var pl_m: Array = pl_mv
								if (pl_m[0] as Vector3).dot(pm) < float(pl_m[1]):
									ok_pl_m = false
									break
							if not ok_pl_m:
								continue
						var ap_m := pm - heads[bi_c]
						var tm_c := clampf(ap_m.dot(b_ab[bi_c]) / b_l2[bi_c], 0.0, 1.0)
						var dm_c := maxf((ap_m - b_ab[bi_c] * tm_c).length(), 0.012)
						var wm_c := 1.0 / (dm_c * dm_c * dm_c * dm_c)
						if wm_c > wm2:
							if wm_c > wm0:
								bm2 = bm1; wm2 = wm1; bm1 = bm0; wm1 = wm0; bm0 = bi_c; wm0 = wm_c
							elif wm_c > wm1:
								bm2 = bm1; wm2 = wm1; bm1 = bi_c; wm1 = wm_c
							else:
								bm2 = bi_c; wm2 = wm_c
				if bm0 < 0:
					for bi_a in range(nb):
						if b_grp[bi_a] != "" or (names[bi_a] in ["Jaw", "Prob1", "Prob2", "EarL", "EarR", "AntL", "AntR"]):
							continue
						var ap_a := pm - heads[bi_a]
						var ta := clampf(ap_a.dot(b_ab[bi_a]) / b_l2[bi_a], 0.0, 1.0)
						var da := maxf((ap_a - b_ab[bi_a] * ta).length(), 0.012)
						var wa := 1.0 / (da * da * da * da)
						if wa > wm2:
							if wa > wm0:
								bm2 = bm1; wm2 = wm1; bm1 = bm0; wm1 = wm0; bm0 = bi_a; wm0 = wa
							elif wa > wm1:
								bm2 = bm1; wm2 = wm1; bm1 = bi_a; wm1 = wa
							else:
								bm2 = bi_a; wm2 = wa
				if bm0 >= 0:
					var tot_m := wm0 + wm1 + wm2
					bones[vi_m * 4] = bm0
					bones[vi_m * 4 + 1] = maxi(bm1, 0)
					bones[vi_m * 4 + 2] = maxi(bm2, 0)
					wts[vi_m * 4] = wm0 / tot_m
					wts[vi_m * 4 + 1] = wm1 / tot_m if bm1 >= 0 else 0.0
					wts[vi_m * 4 + 2] = wm2 / tot_m if bm2 >= 0 else 0.0
			continue
		var gw2: Dictionary = c2["gw"]
		if gw2.size() <= 1:
			continue
		var side_ok := "L" if xmax > 0.0 else "R"
		var win_grp := ""
		var win_w := -1.0
		for g_key: String in gw2:
			if not g_key.ends_with(side_ok):
				continue
			var wv := float(gw2[g_key])
			if wv > win_w or (is_equal_approx(wv, win_w) and g_key < win_grp):
				win_w = wv
				win_grp = g_key
		if win_grp == "":
			continue
		for vi_v: Variant in (c2["verts"] as Array):
			var vi := int(vi_v)
			var tainted := false
			for k in range(3):
				if wts[vi * 4 + k] > 0.0:
					var gk := b_grp[bones[vi * 4 + k]]
					if gk != "" and gk != win_grp:
						tainted = true
						break
			if not tainted:
				continue
			var p := V[vi]
			var b0 := -1; var b1 := -1; var b2 := -1
			var w0 := 0.0; var w1 := 0.0; var w2 := 0.0
			for bi in range(nb):
				var gk2 := b_grp[bi]
				# Allow only the island's winning limb bones (plus trunk/chest parent bones for smooth shoulder roots)
				if gk2 != "" and gk2 != win_grp:
					continue
				if gk2 == "" and not (names[bi] in ["Pelvis", "Spine", "MidThorax", "Chest", "Torso"]):
					continue
				var ap := p - heads[bi]
				var t := clampf(ap.dot(b_ab[bi]) / b_l2[bi], 0.0, 1.0)
				var d := maxf((ap - b_ab[bi] * t).length(), 0.012)
				var w := 1.0 / (d * d * d * d)
				if w > w2:
					if w > w0:
						b2 = b1; w2 = w1; b1 = b0; w1 = w0; b0 = bi; w0 = w
					elif w > w1:
						b2 = b1; w2 = w1; b1 = bi; w1 = w
					else:
						b2 = bi; w2 = w
			if b0 >= 0:
				var tot := w0 + w1 + w2
				bones[vi * 4] = b0
				bones[vi * 4 + 1] = maxi(b1, 0)
				bones[vi * 4 + 2] = maxi(b2, 0)
				wts[vi * 4] = w0 / tot
				wts[vi * 4 + 1] = w1 / tot if b1 >= 0 else 0.0
				wts[vi * 4 + 2] = w2 / tot if b2 >= 0 else 0.0


## blends shoulder/hip haunches into their parent trunk bone and softens knee/elbow/hock/ankle weights across geometric angle-bisector planes
static func _smooth_limb_junction_weights(V: PackedVector3Array, idx_var: Variant, names: PackedStringArray, parents: PackedInt32Array, heads: PackedVector3Array, tips: PackedVector3Array, idx: Dictionary, bones: PackedInt32Array, wts: PackedFloat32Array) -> void:
	var n := V.size()
	if n < 3:
		return
	var nb := names.size()
	var b_grp := PackedStringArray()
	for bi in range(nb):
		b_grp.append(_limb_group_of(names[bi]))
	var parent := _build_welded_islands(V, idx_var)
	var comps := {}
	var z_min_all := INF
	var z_max_all := -INF
	for vi in range(n):
		z_min_all = minf(z_min_all, V[vi].z)
		z_max_all = maxf(z_max_all, V[vi].z)
		var r := parent[vi]
		if not comps.has(r):
			comps[r] = {"verts": [], "xmin": V[vi].x, "xmax": V[vi].x, "zmin": V[vi].z, "zmax": V[vi].z, "gw": {}}
		var c: Dictionary = comps[r]
		(c["verts"] as Array).append(vi)
		c["xmin"] = minf(float(c["xmin"]), V[vi].x)
		c["xmax"] = maxf(float(c["xmax"]), V[vi].x)
		c["zmin"] = minf(float(c["zmin"]), V[vi].z)
		c["zmax"] = maxf(float(c["zmax"]), V[vi].z)
		var gw: Dictionary = c["gw"]
		for k in range(3):
			var w := wts[vi * 4 + k]
			if w > 0.0:
				var grp := b_grp[bones[vi * 4 + k]]
				if grp != "":
					gw[grp] = float(gw.get(grp, 0.0)) + w
	var z_span_all := maxf(z_max_all - z_min_all, 0.1)
	for r in comps:
		var c2: Dictionary = comps[r]
		var xmin := float(c2["xmin"])
		var xmax := float(c2["xmax"])
		if (xmin < 0.004 and xmax > -0.004) or (float(c2["zmax"]) - float(c2["zmin"]) > 0.78 * z_span_all):
			continue
		var verts: Array = c2["verts"]
		var gw2: Dictionary = c2["gw"]
		var win_grp := ""
		var win_w := 0.0
		for g_key: String in gw2:
			var wv := float(gw2[g_key])
			if wv > win_w:
				win_w = wv
				win_grp = g_key
		if win_grp == "" or win_w < 0.25 * float(verts.size()):
			continue
		var i_up := int(idx.get(win_grp + "_Up", -1))
		var i_lo := int(idx.get(win_grp + "_Lo", -1))
		var i_ft := int(idx.get(win_grp + "_Ft", -1))
		if i_up < 0 or i_lo < 0:
			continue
		var i_tr := parents[i_up]
		if i_tr < 0:
			continue
		var H := heads[i_up]
		var K := heads[i_lo]
		var A := heads[i_ft] if i_ft >= 0 else tips[i_lo]
		var T := tips[i_ft] if i_ft >= 0 else (A + (A - K))
		var len_up := maxf(H.distance_to(K), 1e-4)
		var len_lo := maxf(K.distance_to(A), 1e-4)
		var len_ft := maxf(A.distance_to(T), 0.30 * len_lo)
		var u_up := (K - H) / len_up
		var u_lo := (A - K) / len_lo
		var u_ft := (T - A).normalized() if A.distance_to(T) > 1e-4 else u_lo
		var sum_k := u_up + u_lo
		var dir_k := sum_k.normalized() if sum_k.length_squared() > 1e-5 else u_up
		var sum_a := u_lo + u_ft
		var dir_a := sum_a.normalized() if sum_a.length_squared() > 1e-5 else u_lo
		var band_k := 0.28 * minf(len_up, len_lo)
		var r_ank := 0.24 * minf(len_lo, len_ft)
		for vi_v: Variant in verts:
			var vi := int(vi_v)
			var p := V[vi]
			var t_up := (p - H).dot(u_up) / len_up
			var s_k := (p - K).dot(dir_k)
			var t_lo := (p - K).dot(u_lo) / len_lo
			var d_ank := p.distance_to(A)
			# Leave distal foot/toe/claw/hallux vertices outside the ankle blend sphere completely untouched
			if t_lo >= 0.64 and (i_ft < 0 or d_ank >= r_ank):
				continue
			var w_tr := 0.0
			var w_up := 0.0
			var w_lo := 0.0
			var w_ft := 0.0
			if t_lo < 0.64:
				if s_k < -0.08 * len_up:
					w_tr = 0.94 * (1.0 - smoothstep(-0.14, 0.46, t_up))
				var k_lo := smoothstep(-band_k, band_k, s_k)
				var w_limb := 1.0 - w_tr
				w_up = w_limb * (1.0 - k_lo)
				w_lo = w_limb * k_lo
			else:
				# Smooth spherical ankle/fetlock transition that fades seamlessly back into exact 1/d^4 weights at d_ank = r_ank
				var orig_lo := 0.0
				var orig_ft := 0.0
				for k in range(3):
					var bi_cur := bones[vi * 4 + k]
					var wk := wts[vi * 4 + k]
					if bi_cur == i_ft:
						orig_ft += wk
					else:
						orig_lo += wk
				var tot_o := maxf(orig_lo + orig_ft, 1e-5)
				orig_ft /= tot_o
				var s_a := (p - A).dot(dir_a)
				var k_ft_sm := smoothstep(-r_ank, r_ank, s_a)
				var fade := smoothstep(0.45 * r_ank, r_ank, d_ank)
				w_ft = lerpf(k_ft_sm, orig_ft, fade)
				w_lo = 1.0 - w_ft
			var pairs := []
			if w_tr > 0.001:
				pairs.append([i_tr, w_tr])
			if w_up > 0.001:
				pairs.append([i_up, w_up])
			if w_lo > 0.001:
				pairs.append([i_lo, w_lo])
			if i_ft >= 0 and w_ft > 0.001:
				pairs.append([i_ft, w_ft])
			if pairs.is_empty():
				continue
			pairs.sort_custom(func(a: Array, b: Array) -> bool: return float(a[1]) > float(b[1]))
			if pairs.size() > 3:
				pairs.resize(3)
			var tot_p := 0.0
			for pr_v: Variant in pairs:
				tot_p += float((pr_v as Array)[1])
			for sl in range(3):
				if sl < pairs.size():
					var pr: Array = pairs[sl]
					bones[vi * 4 + sl] = int(pr[0])
					wts[vi * 4 + sl] = float(pr[1]) / tot_p
				else:
					bones[vi * 4 + sl] = 0
					wts[vi * 4 + sl] = 0.0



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
	if best < 0 and not V.is_empty():
		var step := maxi(1, V.size() / 256)
		for i2 in range(0, V.size(), step):
			var d2 := V[i2].distance_squared_to(p)
			if d2 < bd:
				bd = d2
				best = i2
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
	var third_name := String(third[0])
	lib.add_animation(third_name, _bake(rigd, String(third[1]), float(spec.get("third_len", 6.0)), true))
	if kind == "perch":
		lib.add_animation("spread", _bake(rigd, "spread", 8.0, true))
	if _is_ik_spec(spec):
		if third_name != "run":
			var rcyc := _effective_run_cycle(spec)
			lib.add_animation("run", _bake(rigd, "run", rcyc, true))
		if kind == "centaur" and bool(spec.get("climbs", false)) and third_name != "climb":
			var ccyc := float(spec.get("climb_cycle", cyc * 1.2))
			lib.add_animation("climb", _bake(rigd, "climb", ccyc, true))
	return lib


static func _pose_basis(v: Variant) -> Basis:
	if v is Basis:
		return (v as Basis).orthonormalized()
	if v is Quaternion:
		return Basis(v as Quaternion).orthonormalized()
	if v is Vector3:
		return Basis.from_euler(v as Vector3)
	return Basis()


static func _pose_quat(v: Variant) -> Quaternion:
	if v is Quaternion:
		return (v as Quaternion).normalized()
	if v is Basis:
		return (v as Basis).orthonormalized().get_rotation_quaternion()
	if v is Vector3:
		return Basis.from_euler(v as Vector3).get_rotation_quaternion()
	return Quaternion.IDENTITY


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
	var min_keys := 24 if _is_ik_spec(spec) else 2
	var n := maxi(min_keys, int(round(length * FPS)))
	for f in range(n + 1):
		var tt := length * float(f) / float(n)
		var u := tt / length
		var pose: Dictionary = _pose(spec, clip, u, length, pre)
		for bn: String in names:
			var v: Variant = pose.get(bn, Vector3.ZERO)
			a.rotation_track_insert_key(rt[bn], tt, _pose_quat(v))
		a.position_track_insert_key(pt, tt, heads[0] + (pose.get("__root", Vector3.ZERO) as Vector3))
	return a


## what a clip needs worked out once: the graze's bow, and for IK rigs the limbs' rest triads and stance crouch
static func _prepare(rigd: Dictionary, clip: String) -> Dictionary:
	var spec: Dictionary = rigd["spec"]
	var pre := {"rigd": rigd}
	if _is_ik_spec(spec):
		pre["limbs"] = _prepare_limbs(rigd)
		if clip in ["walk", "run"]:
			pre["crouch"] = _calc_walk_crouch(spec, pre["limbs"] as Dictionary, clip == "run")
	if clip in ["graze", "feed", "filter", "crouch"] and spec.has("neck") and not (spec["neck"] as Array).is_empty():
		var want_y := float(spec.get("graze_y", 0.06))
		var bow := _bow_to(rigd, spec["neck"], spec["share"], String(spec["head"]), spec["muzzle"],
			want_y, float(spec.get("head_world", 1.4)), float(spec.get("bow_max", 1.9)))
		pre["bow"] = bow
		var rots := {}
		for k in range((spec["neck"] as Array).size()):
			rots[spec["neck"][k]] = Basis(Vector3.RIGHT, bow * float(spec["share"][k]))
		rots[String(spec["head"])] = Basis(Vector3.RIGHT, float(spec.get("head_world", 1.4)) - bow) * (rots.get(String(spec["head"]), Basis()) as Basis)
		var reach := fk_point(rigd, rots, String(spec["head"]), spec["muzzle"])
		# on a tall or short-necked IK animal whose neck alone falls short of graze_y, bend the knees to drop the trunk
		var drop := 0.0
		if _is_ik_spec(spec) and clip in ["graze", "feed"] and reach.y > want_y + 0.02:
			var max_drop := 0.42 * float(spec.get("leg_len", 0.8))
			drop = clampf(reach.y - want_y, 0.0, max_drop)
			reach.y -= drop
		pre["graze_drop"] = drop
		pre["reach"] = reach
		rigd["graze_reach"] = reach
		rigd["graze_bow"] = bow
	return pre


static func _w(u: float, k: float, ph := 0.0) -> float:
	return sin(TAU * (u * k + ph))


## the pose at u (0..1 through the clip): {bone: Vector3(pitch, yaw, roll) or Basis}, "__root": the root's offset
static func _pose(spec: Dictionary, clip: String, u: float, _length: float, pre: Dictionary) -> Dictionary:
	var P := {}
	var kind := String(spec["kind"])
	var neck: Array = spec.get("neck", [])
	var share: Array = spec.get("share", [])
	var head := String(spec.get("head", "Head"))
	var tails: Array = spec.get("tail", [])
	var root := Vector3.ZERO
	var is_multi := _is_ik_spec(spec)
	match clip:
		"idle":
			# the breath; a slow look about (three turns in the loop), the ears' or antennae's flick, the tail's swish
			var look := 0.32 * _w(u, 1.0) + 0.12 * _w(u, 3.0, 0.2)
			if neck.size() > 0:
				P[neck[0]] = Vector3(0.03 * _w(u, 2.0), 0.45 * look, 0.0)
			P[head] = Vector3(0.05 * _w(u, 2.0, 0.3), 0.55 * look, 0.04 * _w(u, 1.0, 0.6))
			root = Vector3(0.0, 0.006 * _w(u, 4.0), 0.0)
			for e: String in ["EarL", "EarR", "AntL", "AntR"]:
				var left_e := e.ends_with("L")
				var flick := maxf(0.0, _w(u, 2.0, 0.1 if left_e else 0.6))
				P[e] = Vector3(-0.1 * pow(flick, 6.0), 0.0, (0.35 if left_e else -0.35) * pow(flick, 8.0))
			for ti in range(tails.size()):
				P[tails[ti]] = Vector3(0.05 * _w(u, 2.0, 0.15 * ti), 0.18 * _w(u, 4.0, 0.12 * ti) * (1.0 + ti * 0.4), 0.0)
			if kind == "perch":
				# the condor shifts on its perch, the wings settle
				P["Body"] = Vector3(0.02 * _w(u, 1.0), 0.0, 0.025 * _w(u, 2.0))
				P["WingL"] = Vector3(0.0, 0.0, 0.04 * maxf(0.0, _w(u, 1.0, 0.3)))
				P["WingR"] = Vector3(0.0, 0.0, -0.04 * maxf(0.0, _w(u, 1.0, 0.3)))
			elif is_multi:
				var st_cr := _calc_stance_crouch(spec, pre["limbs"] as Dictionary)
				root.y -= st_cr
				_multi_stance_and_arms(spec, pre, u, P, root, "idle")
		"walk", "run":
			var is_run := clip == "run"
			if is_multi:
				root = _multi_legs(spec, pre, u, P, is_run)
			else:
				root = _legs(spec, u, P)
			var stance_p := String(spec.get("stance", ""))
			var gait_p := String(spec.get("gait", ""))
			if is_multi and stance_p == "sprawl":
				var syaw := -0.08 * _w(u, 1.0, 0.06)
				if neck.size() > 0:
					P[neck[0]] = Vector3(0.02 * _w(u, 2.0), 0.45 * syaw, 0.0)
				P[head] = Vector3(-0.015 * _w(u, 2.0), 0.55 * syaw, 0.0)
				for ti in range(tails.size()):
					P[tails[ti]] = Vector3(0.03 * _w(u, 2.0, 0.1 * ti), -(0.22 + 0.06 * ti) * _w(u, 1.0, -0.18 - 0.14 * ti), 0.0)
			elif is_multi and gait_p == "bound":
				var hnod := (0.10 if is_run else 0.07) * _w(u, 1.0, 0.05)
				if neck.size() > 0:
					P[neck[0]] = Vector3(hnod, 0.0, 0.0)
				P[head] = Vector3(-0.45 * hnod, 0.0, 0.0)
				for ti in range(tails.size()):
					P[tails[ti]] = Vector3(0.14 * _w(u, 1.0, 0.1 * ti), 0.05 * _w(u, 1.0), 0.0)
			else:
				# the head and neck nod with the step (cursorial bipeds thrust twice per cycle)
				var nod_amp := (0.09 if kind == "biped" else 0.07) if is_run else (0.065 if kind == "biped" else 0.05)
				var nod_k := 1.0 if (is_run and is_multi and kind in ["quad", "centaur"] and gait_p not in ["trot", "pace", "amble"]) else 2.0
				var nod := nod_amp * _w(u, nod_k, 0.1)
				if neck.size() > 0:
					P[neck[0]] = Vector3(nod, 0.0, 0.0)
				P[head] = Vector3(-0.6 * nod, 0.0, 0.0)
				for ti in range(tails.size()):
					var tw := 0.09 if is_run else 0.06
					P[tails[ti]] = Vector3(tw * _w(u, nod_k, 0.1 * ti) - (0.08 if is_run and ti == 0 else 0.0), 0.12 * _w(u, 1.0, 0.1 * ti), 0.0)
		"climb":
			root = _centaur_climb(spec, pre, u, P)
			if neck.size() > 0:
				P[neck[0]] = Vector3(-0.18, 0.08 * _w(u, 1.0), 0.0)
			P[head] = Vector3(-0.15, 0.10 * _w(u, 1.0, 0.2), 0.0)
			for ti in range(tails.size()):
				P[tails[ti]] = Vector3(0.10, 0.16 * _w(u, 1.0, 0.15 * ti), 0.0)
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
			for e: String in ["EarL", "EarR", "AntL", "AntR"]:
				var left_e2 := e.ends_with("L")
				P[e] = Vector3(0.12, 0.0, (0.1 if left_e2 else -0.1) * _w(u, 3.0))
			for ti in range(tails.size()):
				P[tails[ti]] = Vector3(0.04, 0.22 * _w(u, 3.0, 0.1 * ti), 0.0)
			# a shifted weight now and then: the trunk leans (or bends its knees by graze_drop on a tall hexapod/centaur)
			var gz_drop := float(pre.get("graze_drop", 0.0))
			if is_multi:
				gz_drop = maxf(gz_drop, _calc_stance_crouch(spec, pre["limbs"] as Dictionary))
			root = Vector3(0.0, -0.01 - gz_drop, 0.0)
			if is_multi:
				_multi_stance_and_arms(spec, pre, u, P, root, "graze")
		"crouch":
			# low on its ledge, watching: the trunk down on bent legs, the head up, the tail tip twitching
			var dn := float(spec.get("crouch_drop", 0.25 * float(spec.get("leg_len", 1.0))))
			root = Vector3(0.0, -dn, 0.0)
			if is_multi:
				_multi_stance_and_arms(spec, pre, u, P, root, "crouch")
			else:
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
		"rear":
			# a centaur or herd bull rearing on its hind legs, sweeping its arms and tusks
			var hold_r := smoothstep(0.0, 0.22, u) * (1.0 - smoothstep(0.76, 1.0, u))
			var root_bone := String(spec["bones"][0][0])
			var rear_pitch := -float(spec.get("rear_pitch", 0.42)) * hold_r
			P[root_bone] = Vector3(rear_pitch, 0.0, 0.02 * _w(u, 2.0) * hold_r)
			root = Vector3(0.0, -0.04 * float(spec.get("leg_len", 0.8)) * hold_r, 0.0)
			if is_multi:
				_multi_stance_and_arms(spec, pre, u, P, root, "rear", hold_r)
			if neck.size() > 0:
				P[neck[0]] = Vector3(0.18 * hold_r, 0.16 * _w(u, 2.0) * hold_r, 0.0)
			P[head] = Vector3(0.12 * hold_r, 0.22 * _w(u, 2.0, 0.15) * hold_r, 0.0)
			for ti in range(tails.size()):
				P[tails[ti]] = Vector3(0.16 * hold_r, 0.20 * _w(u, 3.0, 0.1 * ti), 0.0)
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
	if bool(spec.get("has_jaw", false)):
		var j_open := 0.0
		var j_yaw := 0.0
		match clip:
			"idle":
				j_open = 0.025 + 0.03 * maxf(0.0, _w(u, 2.0, 0.18)) + 0.14 * pow(maxf(0.0, _w(u, 1.0, 0.62)), 8.0)
			"walk":
				j_open = 0.035 + 0.035 * maxf(0.0, _w(u, 1.0, 0.15))
			"run":
				j_open = 0.13 + 0.08 * maxf(0.0, _w(u, 2.0, 0.10))
			"graze", "feed", "filter":
				var bite := maxf(0.0, _w(u, 6.0, 0.12))
				j_open = 0.04 + 0.22 * bite * bite
				j_yaw = 0.055 * _w(u, 6.0, 0.38)
			"rear":
				var hr_j := smoothstep(0.0, 0.22, u) * (1.0 - smoothstep(0.76, 1.0, u))
				j_open = 0.40 * hr_j * (0.82 + 0.18 * maxf(0.0, _w(u, 4.0)))
			"crouch", "climb":
				j_open = 0.07 + 0.04 * maxf(0.0, _w(u, 2.0))
		P["Jaw"] = Vector3(j_open, j_yaw, 0.0)
	if bool(spec.get("has_prob", false)):
		match clip:
			"idle":
				P["Prob1"] = Vector3(-0.14 * _w(u, 2.0, 0.08), 0.16 * _w(u, 1.0, 0.22), 0.0)
				P["Prob2"] = Vector3(-0.24 * _w(u, 2.0, 0.30), 0.22 * _w(u, 1.0, 0.38), 0.0)
			"walk", "run":
				var pr_lift := -0.18 if clip == "run" else -0.07
				P["Prob1"] = Vector3(pr_lift + 0.09 * _w(u, 2.0, 0.32), 0.08 * _w(u, 1.0), 0.0)
				P["Prob2"] = Vector3(1.35 * pr_lift + 0.15 * _w(u, 2.0, 0.54), 0.12 * _w(u, 1.0, 0.18), 0.0)
			"graze", "feed", "filter":
				P["Prob1"] = Vector3(0.16 * _w(u, 3.0), 0.24 * _w(u, 2.0, 0.10), 0.0)
				P["Prob2"] = Vector3(0.14 + 0.34 * _w(u, 3.0, 0.22), 0.30 * _w(u, 2.0, 0.28), 0.0)
			"rear":
				var hr_p := smoothstep(0.0, 0.22, u) * (1.0 - smoothstep(0.76, 1.0, u))
				P["Prob1"] = Vector3(-0.36 * hr_p, 0.10 * _w(u, 2.0) * hr_p, 0.0)
				P["Prob2"] = Vector3(-0.48 * hr_p, 0.14 * _w(u, 2.0, 0.2) * hr_p, 0.0)
			_:
				P["Prob1"] = Vector3(-0.10 + 0.06 * _w(u, 2.0), 0.08 * _w(u, 1.0), 0.0)
				P["Prob2"] = Vector3(-0.14 + 0.09 * _w(u, 2.0, 0.25), 0.10 * _w(u, 1.0, 0.2), 0.0)
	P["__root"] = root
	return P


## the legs through one walk cycle (quad, wader, perch); returns the root's bob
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


# ---------------------------------------------------------------------------------------------------------------------
# HEXAPOD & CENTAUR LOCOMOTION: two-bone planted-foot IK over arbitrary splay/pillar leg geometry, supporting:
#   hexapod   "tripod" (FL+MR+BL vs FR+ML+BR), "wave" (metachronal BL->ML->FL, right +0.5), "ripple" (6-beat)
#   centaur   Krator's six-limbed facultative centaur (FL/FR arms, BL/BR hind legs, ML/MR dual arms-at-walk / legs-at-run
#             or permanent 4-legged lower body "centaur_mid": "leg"), AND upright-torso centaurs (FL/FR/BL/BR lower legs
#             + UpperSpine -> Torso + ArmL/ArmR arms, counter-pitched and counter-yawed so shoulders stay steady)
# ---------------------------------------------------------------------------------------------------------------------

static func _rot_between(a: Vector3, b: Vector3) -> Basis:
	var ua := a.normalized()
	var ub := b.normalized()
	var d := ua.dot(ub)
	if d > 0.99999:
		return Basis()
	if d < -0.99999:
		var ortho := ua.cross(Vector3.UP if absf(ua.y) < 0.9 else Vector3.RIGHT).normalized()
		return Basis(ortho, PI)
	return Basis(Quaternion(ua, ub))


static func _limbs_from_spec(spec: Dictionary) -> Dictionary:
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
	return _prepare_limbs_data(spec, idx, names, parents, heads, tips)


static func _prepare_limbs(rigd: Dictionary) -> Dictionary:
	return _prepare_limbs_data(rigd["spec"], rigd["idx"], rigd["names"], rigd["parents"], rigd["heads"], rigd["tips"])


static func _prepare_limbs_data(spec: Dictionary, idx: Dictionary, names: PackedStringArray, parents: PackedInt32Array, heads: PackedVector3Array, tips: PackedVector3Array) -> Dictionary:
	var out := {}
	var ground_y := INF
	var hind_ax := 0.0
	var hind_tot := 0.0
	for htag: String in ["BL", "BR", "L", "R"]:
		if idx.has(htag + "_Ft"):
			var ha: Vector3 = heads[int(idx[htag + "_Ft"])]
			ground_y = minf(ground_y, ha.y)
			hind_ax = maxf(hind_ax, absf(ha.x))
		if idx.has(htag + "_Up") and idx.has(htag + "_Lo") and idx.has(htag + "_Ft"):
			var hu: Vector3 = heads[int(idx[htag + "_Up"])]
			var hl: Vector3 = heads[int(idx[htag + "_Lo"])]
			var hf: Vector3 = heads[int(idx[htag + "_Ft"])]
			hind_tot = maxf(hind_tot, hu.distance_to(hl) + hl.distance_to(hf))
	if not is_finite(ground_y):
		ground_y = 0.04
	var fext_map: Dictionary = spec.get("foot_ext", {})
	var lgy_map: Dictionary = spec.get("limb_ground_y", {})
	var lgp_map: Dictionary = spec.get("limb_ground_pitch", {})
	var is_cent_or_hex := String(spec.get("kind", "")) in ["hexapod", "centaur"]
	for L: String in ["FL", "FR", "ML", "MR", "BL", "BR", "L", "R", "ArmL", "ArmR"]:
		if not (idx.has(L + "_Up") and idx.has(L + "_Lo") and idx.has(L + "_Ft")):
			continue
		var ui := int(idx[L + "_Up"])
		var li := int(idx[L + "_Lo"])
		var fi := int(idx[L + "_Ft"])
		var pi := parents[ui]
		var hip: Vector3 = heads[ui]
		var knee: Vector3 = heads[li]
		var ankle: Vector3 = heads[fi]
		var toe: Vector3 = tips[fi]
		var u0 := knee - hip
		var v0 := ankle - knee
		var l1 := maxf(u0.length(), 1e-4)
		var l2 := maxf(v0.length(), 1e-4)
		var u0_hat := u0 / l1
		var v0_hat := v0 / l2
		var d0 := ankle - hip
		var d0_len := maxf(d0.length(), 1e-4)
		var d0_hat := d0 / d0_len
		var kp := u0 - d0_hat * u0.dot(d0_hat)
		var p0_hat: Vector3
		var sx := 1.0 if (hip.x > 0.001 or (absf(hip.x) <= 0.001 and L.ends_with("L"))) else -1.0
		if kp.length() > 1e-3:
			p0_hat = kp.normalized()
		else:
			var raw_p := Vector3(sx * 0.25, 0.15, -1.0 if (L in ["L", "R"] or L.begins_with("F")) else 1.0)
			p0_hat = (raw_p - d0_hat * raw_p.dot(d0_hat)).normalized()
		var n0_hat := d0_hat.cross(p0_hat).normalized()
		var B_u0 := Basis(u0_hat, n0_hat, u0_hat.cross(n0_hat))
		var B_v0 := Basis(v0_hat, n0_hat, v0_hat.cross(n0_hat))
		var tot := l1 + l2
		var row_k := "B" if L in ["L", "R"] else L.substr(0, 1)
		var elevated := L.begins_with("Arm") or (is_cent_or_hex and ankle.y > ground_y + 0.18 * tot)
		var g_ankle := ankle
		var g_foot_pitch := 0.0
		var limb_gy := ankle.y
		if elevated and not L.begins_with("Arm"):
			limb_gy = float(lgy_map[L]) if lgy_map.has(L) else (float(lgy_map[row_k]) if lgy_map.has(row_k) else ground_y)
			var dy_g := maxf(0.05, hip.y - limb_gy)
			var r_comf := 0.91 * tot
			var h_sp := sqrt(maxf(0.01, r_comf * r_comf - minf(dy_g, r_comf * 0.95) * minf(dy_g, r_comf * 0.95)))
			var fwd_z := minf(0.32 * tot, 0.68 * h_sp)
			var rem_x := sqrt(maxf(0.0, h_sp * h_sp - fwd_z * fwd_z))
			var ax: float
			if hind_tot > 1e-3 and tot < 0.95 * hind_tot and hind_ax > absf(hip.x) + 0.30 * hind_tot:
				ax = clampf(absf(hip.x) + 0.45 * rem_x, absf(hip.x) + 0.03, maxf(absf(hip.x) + 0.06, hind_ax - 0.24 * hind_tot))
			else:
				ax = clampf(maxf(hind_ax + 0.10 * tot, absf(hip.x) + 0.58 * rem_x), absf(hip.x) + 0.03, absf(hip.x) + 0.90 * rem_x)
			g_ankle = Vector3(sx * ax, limb_gy, hip.z + fwd_z)
			g_foot_pitch = float(lgp_map[row_k]) if lgp_map.has(row_k) else clampf(atan2(toe.y - ankle.y, maxf(toe.z - ankle.z, 1e-3)), -1.15, 0.75)
		var a_ankle := ankle
		if not elevated:
			a_ankle = Vector3(sx * maxf(absf(hip.x) * 1.28, 0.42 * tot), hip.y - 0.14 * tot, hip.z + 0.62 * tot)
		var lr := float(spec.get("leg_r", 0.03 * tot))
		var fext := Vector4(maxf(1.2 * lr, 0.035 * tot), maxf(0.5 * lr, 0.02 * tot), maxf(1.1 * lr, 0.035 * tot), maxf(1.6 * lr, 0.05 * tot))
		if fext_map.has(L) and fext_map[L] is Vector4:
			fext = fext_map[L]
		elif fext_map.has(row_k) and fext_map[row_k] is Vector4:
			fext = fext_map[row_k]
		out[L] = {
			"tag": L, "sx": sx, "parent_idx": pi, "parent": names[pi] if pi >= 0 else "",
			"hip": hip, "knee": knee, "ankle": ankle, "toe": toe,
			"l1": l1, "l2": l2, "tot": tot, "d0_len": d0_len, "sin_a0": clampf(kp.length() / l1, 0.0, 1.0),
			"d0_hat": d0_hat, "p0_hat": p0_hat, "n0_hat": n0_hat,
			"B_u0": B_u0, "B_v0": B_v0, "elevated": elevated,
			"ground_ankle": g_ankle, "ground_foot_pitch": g_foot_pitch,
			"arm_ankle": a_ankle, "ground_y": limb_gy, "foot_ext": fext,
		}
	# On centaurs whose middle limbs plant on the ground alongside hind legs, separate ML/MR and BL/BR lateral tracks so long claws clear cleanly
	if String(spec.get("kind", "")) == "centaur" and out.has("ML") and out.has("BL") and bool(out["ML"]["elevated"]):
		var gm_l: Vector3 = out["ML"]["ground_ankle"]
		var gb_l: Vector3 = out["BL"]["ground_ankle"]
		var em_l: Vector4 = out["ML"]["foot_ext"]
		var eb_l: Vector4 = out["BL"]["foot_ext"]
		var x_need := (em_l.x + eb_l.x) * 1.12
		if absf(gm_l.x - gb_l.x) < x_need:
			var hip_m: Vector3 = out["ML"]["hip"]
			var tot_m2 := float(out["ML"]["tot"])
			var dy_m := maxf(0.05, hip_m.y - gm_l.y)
			var dz_m := gm_l.z - hip_m.z
			var r_lim := 0.93 * tot_m2
			var max_lat := sqrt(maxf(0.0, r_lim * r_lim - dy_m * dy_m - dz_m * dz_m))
			var ax_out := gb_l.x + x_need
			var ax_in := maxf(hip_m.x + 0.04 * tot_m2, gb_l.x - x_need)
			var pick_x := ax_out if (ax_out - hip_m.x <= max_lat) else ax_in
			for sd_c: String in ["L", "R"]:
				var sxc := 1.0 if sd_c == "L" else -1.0
				var cur_ga: Vector3 = out["M" + sd_c]["ground_ankle"]
				out["M" + sd_c]["ground_ankle"] = Vector3(sxc * pick_x, cur_ga.y, cur_ga.z)
	# Tall stilt hexapods or broad-footed mounts splay fore/hind stance slightly fore-and-aft and middle tarsus outward
	if String(spec.get("kind", "")) == "hexapod" and bool(spec.get("auto_splay", false)):
		if out.has("FL") and out.has("ML") and out.has("BL") and not bool(out["FL"]["elevated"]):
			var ank_f: Vector3 = out["FL"]["ankle"]
			var ank_m: Vector3 = out["ML"]["ankle"]
			var ank_b: Vector3 = out["BL"]["ankle"]
			var ext_f: Vector4 = out["FL"]["foot_ext"]
			var ext_m: Vector4 = out["ML"]["foot_ext"]
			var z_span := absf(ank_f.z - ank_b.z)
			var tot_m := float(out["ML"]["tot"])
			var slender := tot_m / maxf(z_span, 0.05)
			var sp_slender := clampf((slender - 0.72) * 0.16, 0.0, 0.11) * tot_m if slender > 0.72 else 0.0
			var gap_fm := (ank_f.z - ank_m.z) - (ext_f.z + ext_m.w)
			var sp_crowd := clampf(0.55 * (0.44 * tot_m - gap_fm), 0.0, 0.145 * tot_m)
			var sp_z := maxf(sp_slender, sp_crowd)
			if sp_z > 1e-4:
				for sd2: String in ["L", "R"]:
					var sx2 := 1.0 if sd2 == "L" else -1.0
					if out.has("F" + sd2):
						var ga_f: Vector3 = out["F" + sd2]["ground_ankle"]
						out["F" + sd2]["ground_ankle"] = ga_f + Vector3(0.0, 0.0, sp_z)
					if out.has("B" + sd2):
						var ga_b: Vector3 = out["B" + sd2]["ground_ankle"]
						out["B" + sd2]["ground_ankle"] = ga_b - Vector3(0.0, 0.0, sp_z)
					if out.has("M" + sd2):
						var ga_m: Vector3 = out["M" + sd2]["ground_ankle"]
						out["M" + sd2]["ground_ankle"] = ga_m + Vector3(sx2 * 0.45 * sp_z, 0.0, 0.0)
	return out


static func _bone_global_xf(rigd: Dictionary, P: Dictionary, root_off: Vector3, bi: int) -> Transform3D:
	if bi < 0:
		return Transform3D()
	var names: PackedStringArray = rigd["names"]
	var parents: PackedInt32Array = rigd["parents"]
	var heads: PackedVector3Array = rigd["heads"]
	var chain: Array[int] = []
	var c := bi
	while c >= 0:
		chain.push_front(c)
		c = parents[c]
	var G := Transform3D()
	for k in chain:
		var rel: Vector3 = (heads[k] + root_off) if parents[k] < 0 else (heads[k] - heads[parents[k]])
		G = G * Transform3D(Basis(), rel) * Transform3D(_pose_basis(P.get(names[k], Basis())), Vector3.ZERO)
	return G


## analytical two-bone limb IK without axial twist; foot_world_pitch tilts the sole in model space (0 keeps it flat)
static func _ik_solve(rigd: Dictionary, limb: Dictionary, P: Dictionary, root_off: Vector3, target_world: Vector3, foot_world_pitch := 0.0, keep_foot_local := false) -> void:
	var tag := String(limb["tag"])
	var pi := int(limb["parent_idx"])
	var Gp := _bone_global_xf(rigd, P, root_off, pi)
	var Rp := Gp.basis
	var heads: PackedVector3Array = rigd["heads"]
	var hip_rel: Vector3 = (limb["hip"] as Vector3) - (heads[pi] if pi >= 0 else Vector3.ZERO)
	var H_world: Vector3 = Gp * hip_rel
	var d_local: Vector3 = Rp.transposed() * (target_world - H_world)
	var l1 := float(limb["l1"])
	var l2 := float(limb["l2"])
	var raw_len := d_local.length()
	var min_r := absf(l1 - l2) + 1e-3
	var max_r := (l1 + l2) * 0.986
	var D := clampf(raw_len, min_r, max_r)
	var d1_hat: Vector3 = (d_local / raw_len) if raw_len > 1e-5 else (limb["d0_hat"] as Vector3)
	var R_aim := _rot_between(limb["d0_hat"] as Vector3, d1_hat)
	var p_aim: Vector3 = R_aim * (limb["p0_hat"] as Vector3)
	p_aim -= d1_hat * p_aim.dot(d1_hat)
	var p_rest_hat: Vector3 = p_aim.normalized() if p_aim.length_squared() > 1e-8 else (limb["p0_hat"] as Vector3)
	var cos_a := clampf((l1 * l1 + D * D - l2 * l2) / maxf(2.0 * l1 * D, 1e-5), -1.0, 1.0)
	var sin_a := sqrt(maxf(0.0, 1.0 - cos_a * cos_a))
	var p1_hat := p_rest_hat
	if not keep_foot_local and sin_a > 1e-4:
		# Orthonormal (d1_hat, e_sag, e_lat) using longitudinal Z (always well-conditioned against downward limb chord d1_hat):
		# anchors k_lat0 & sag_sign to the constant rest pose so p1_hat is smooth (zero mid-stride sign flip) and dynamic flexion stays sagittal
		var d0_h: Vector3 = limb["d0_hat"]
		var p0_h: Vector3 = limb["p0_hat"]
		var v_sag := Vector3(0.0, 0.0, 1.0) - d1_hat * d1_hat.z
		var v_sag0 := Vector3(0.0, 0.0, 1.0) - d0_h * d0_h.z
		if v_sag.length_squared() > 0.15 and v_sag0.length_squared() > 0.15:
			var e_sag := v_sag.normalized()
			var e_lat := d1_hat.cross(e_sag).normalized()
			var e_sag0 := v_sag0.normalized()
			var e_lat0 := d0_h.cross(e_sag0).normalized()
			var sin_a0 := float(limb.get("sin_a0", sin_a))
			var k_lat0 := p0_h.dot(e_lat0) * sin_a0
			var s_sag0 := p0_h.dot(e_sag0)
			var sag_sign := (-1.0 if s_sag0 < 0.0 else 1.0) if absf(s_sag0) > 1e-4 else (-1.0 if tag.begins_with("F") else 1.0)
			var k_lat := clampf(k_lat0, -0.92 * sin_a, 0.92 * sin_a)
			var k_sag := sag_sign * sqrt(maxf(0.0, sin_a * sin_a - k_lat * k_lat))
			p1_hat = ((e_lat * k_lat + e_sag * k_sag) / sin_a).normalized()
	var n1_hat := d1_hat.cross(p1_hat).normalized()
	var u1_hat := (d1_hat * cos_a + p1_hat * sin_a).normalized()
	var v1 := d1_hat * D - u1_hat * l1
	var v1_hat := v1.normalized() if v1.length_squared() > 1e-8 else (limb["d0_hat"] as Vector3)
	var B_u1 := Basis(u1_hat, n1_hat, u1_hat.cross(n1_hat))
	var B_v1 := Basis(v1_hat, n1_hat, v1_hat.cross(n1_hat))
	var R_up: Basis = B_u1 * (limb["B_u0"] as Basis).transposed()
	var R_lo_parent: Basis = B_v1 * (limb["B_v0"] as Basis).transposed()
	var R_lo: Basis = R_up.transposed() * R_lo_parent
	P[tag + "_Up"] = R_up
	P[tag + "_Lo"] = R_lo
	if keep_foot_local:
		P[tag + "_Ft"] = Basis(Vector3.RIGHT, foot_world_pitch)
	else:
		var R_shin_world: Basis = Rp * R_lo_parent
		var flat_pitch := foot_world_pitch + float(limb.get("ground_foot_pitch", 0.0))
		P[tag + "_Ft"] = R_shin_world.transposed() * Basis(Vector3.RIGHT, flat_pitch)


static func _default_gait_for_spec(spec: Dictionary) -> String:
	var kind := String(spec.get("kind", ""))
	if kind == "hexapod":
		return "tripod"
	if kind == "centaur":
		return "centaur"
	if kind == "biped":
		return "biped"
	match String(spec.get("stance", "")):
		"digitigrade":
			return "stalk"
		"tylopod":
			return "pace"
		"plantigrade":
			return "amble"
		"graviportal":
			return "graviportal"
		"sprawl":
			return "sprawl"
		_:
			return "walk"


static func _multi_stride_duty(spec: Dictionary, is_run: bool) -> Vector2:
	var kind := String(spec["kind"])
	var stance := String(spec.get("stance", ""))
	var gait := String(spec.get("gait", _default_gait_for_spec(spec)))
	var leg_len := float(spec.get("leg_len", 0.8))
	var swing := float(spec.get("swing", 0.34))
	var base_stride := float(spec.get("stride", 2.0 * leg_len * sin(swing)))
	var def_run_mul := 1.38
	if kind == "biped":
		def_run_mul = 1.48
	elif kind == "quad":
		match stance:
			"digitigrade":
				def_run_mul = 1.52
			"unguligrade":
				def_run_mul = 1.46
			"tylopod":
				def_run_mul = 1.36
			"graviportal":
				def_run_mul = 1.24
			"sprawl":
				def_run_mul = 1.34
			_:
				def_run_mul = 1.38
	var stride := base_stride * (float(spec.get("run_stride_mul", def_run_mul)) if is_run else 1.0)
	var def_duty := 0.56
	if is_run:
		var def_rd := 0.46
		if kind == "biped":
			def_rd = 0.38
		elif kind == "quad":
			match stance:
				"digitigrade":
					def_rd = 0.40
				"unguligrade", "tylopod":
					def_rd = 0.42
				"graviportal":
					# Graviportal megafauna fast-amble without an aerial suspension phase (>= 2 feet grounded)
					def_rd = 0.58
				"plantigrade":
					def_rd = 0.40 if gait == "bound" else 0.46
				"sprawl":
					def_rd = 0.46
		def_duty = float(spec.get("run_duty", def_rd))
	else:
		match gait:
			"graviportal":
				def_duty = 0.76
			"wave":
				def_duty = 0.72
			"amble":
				def_duty = 0.66
			"ripple":
				def_duty = 0.65
			"walk", "sprawl":
				def_duty = 0.62
			"stalk":
				def_duty = 0.60
			"pace", "trot", "bound":
				def_duty = 0.55
			_:
				def_duty = 0.56
	var duty := clampf(float(spec.get("duty", def_duty)) if not is_run else def_duty, 0.30, 0.85)
	# Cap stride against ipsilateral 3D foot/claw envelopes so adjacent feet never clip each other
	if spec.has("bones") and not bool(spec.get("allow_foot_overlap", false)):
		var limbs := _limbs_from_spec(spec)
		var ph := _active_walk_phases(spec, limbs, is_run)
		for pair: Array in [["FL", "ML"], ["ML", "BL"], ["FL", "BL"]]:
			var a_tag := String(pair[0])
			var b_tag := String(pair[1])
			if not (ph.has(a_tag) and ph.has(b_tag) and limbs.has(a_tag) and limbs.has(b_tag)):
				continue
			var ank_a: Vector3 = limbs[a_tag]["ground_ankle"]
			var ank_b: Vector3 = limbs[b_tag]["ground_ankle"]
			if ank_a.z <= ank_b.z:
				continue
			var ext_a: Vector4 = limbs[a_tag]["foot_ext"]
			var ext_b: Vector4 = limbs[b_tag]["foot_ext"]
			if absf(ank_a.x - ank_b.x) >= (ext_a.x + ext_b.x) * 1.06:
				continue
			var kappa := 0.15
			var ph_a := float(ph[a_tag])
			var ph_b := float(ph[b_tag])
			for k in range(32):
				var u_s := float(k) / 32.0
				var za := _step_curve(u_s, ph_a, 1.0, duty, 0.0, stance).x
				var zb := _step_curve(u_s, ph_b, 1.0, duty, 0.0, stance).x
				kappa = maxf(kappa, zb - za)
			var d_min := (ext_a.z + ext_b.w) * 1.08 + 0.012
			var avail := (ank_a.z - ank_b.z) - d_min
			stride = minf(stride, maxf(0.05 * leg_len, avail / kappa))
	return Vector2(stride, duty)


static func _active_walk_phases(spec: Dictionary, limbs: Dictionary, is_run: bool) -> Dictionary:
	var kind := String(spec["kind"])
	var stance := String(spec.get("stance", ""))
	var gait := String(spec.get("gait", _default_gait_for_spec(spec)))
	if kind == "biped":
		return {"L": 0.0, "R": 0.5}
	if kind == "quad":
		if gait == "pace" or stance == "tylopod":
			# Ipsilateral 2-beat lateral pace characteristic of camelids / tylopods
			return {"BL": 0.0, "FL": 0.04 if is_run else 0.06, "BR": 0.50, "FR": 0.54 if is_run else 0.56}
		if gait == "bound":
			# Saltatorial paired-hind hop / bound (rabbits, viscachas)
			return {"BL": 0.0, "BR": 0.03, "FL": 0.46, "FR": 0.50}
		if gait == "graviportal" or stance == "graviportal":
			# Columnar 4-beat lateral-sequence walk and fast amble (no aerial phase even in run)
			return {"BL": 0.0, "FL": 0.25, "BR": 0.50, "FR": 0.75}
		if gait == "sprawl" or stance == "sprawl":
			# Diagonal-couplet reptilian / urodele S-wave trot-walk
			return {"BL": 0.0, "FR": 0.04 if is_run else 0.06, "BR": 0.50, "FL": 0.54 if is_run else 0.56}
		if is_run:
			if gait == "trot":
				return {"FL": 0.0, "BR": 0.0, "FR": 0.50, "BL": 0.50}
			if stance == "digitigrade" or gait == "stalk":
				# Flexible-spine rotary gallop of felids and cursorial canids (BL -> BR -> FR -> FL)
				return {"BL": 0.0, "BR": 0.13, "FR": 0.50, "FL": 0.63}
			# Transverse gallop / lope of ungulates and plantigrade amblers (BL -> BR -> FL -> FR)
			return {"BL": 0.0, "BR": 0.16, "FL": 0.50, "FR": 0.66}
		if gait == "trot":
			return {"FL": 0.0, "BR": 0.0, "FR": 0.50, "BL": 0.50}
		if stance == "digitigrade" or gait == "stalk":
			return {"BL": 0.0, "FL": 0.22, "BR": 0.50, "FR": 0.72}
		if stance == "plantigrade" or gait == "amble":
			return {"BL": 0.0, "FL": 0.23, "BR": 0.50, "FR": 0.73}
		return {"BL": 0.0, "FL": 0.25, "BR": 0.50, "FR": 0.75}
	if kind == "hexapod":
		if is_run:
			if gait in ["wave", "ripple"]:
				# Fast rear-to-front metachronal hexapod gallop: forelegs clear forward ahead of mid/hind touch-down
				return {"BL": 0.0, "ML": 0.20, "FL": 0.40, "BR": 0.50, "MR": 0.70, "FR": 0.90}
			# Front-clearing fast tripod sprint: FL/FR lift slightly ahead of ML/MR landing
			return {"BL": 0.0, "MR": 0.06, "FL": 0.14, "BR": 0.50, "ML": 0.56, "FR": 0.64}
		if gait == "tripod":
			return {"FL": 0.0, "MR": 0.0, "BL": 0.0, "FR": 0.5, "ML": 0.5, "BR": 0.5}
		elif gait == "wave":
			return {"BL": 0.0, "ML": 0.17, "FL": 0.34, "BR": 0.50, "MR": 0.67, "FR": 0.84}
		elif gait == "ripple":
			# True rear-to-front 6-beat metachronal ripple (alternating L/R every 1/6 cycle, front clearing before rear)
			return {"BL": 0.0, "FR": 1.0 / 6.0, "ML": 2.0 / 6.0, "BR": 0.5, "FL": 4.0 / 6.0, "MR": 5.0 / 6.0}
		return {"FL": 0.0, "MR": 0.0, "BL": 0.0, "FR": 0.5, "ML": 0.5, "BR": 0.5}
	# centaur: either upright-torso (ArmL/ArmR + FL/FR/BL/BR) or Krator 6-limbed (FL/FR arms + ML/MR dual/leg + BL/BR hind)
	if limbs.has("ArmL"):
		if is_run:
			if gait == "trot":
				return {"FL": 0.0, "BR": 0.0, "FR": 0.5, "BL": 0.5}
			# 4-beat transverse gallop / canter
			return {"BL": 0.0, "BR": 0.18, "FL": 0.50, "FR": 0.68}
		if gait == "pace":
			return {"FL": 0.0, "BL": 0.08, "FR": 0.5, "BR": 0.58}
		if gait == "trot":
			return {"FL": 0.0, "BR": 0.0, "FR": 0.5, "BL": 0.5}
		return {"BL": 0.0, "FL": 0.25, "BR": 0.50, "FR": 0.75}
	var cmid := String(spec.get("centaur_mid", "leg"))
	if not is_run and cmid == "dual":
		return {"BL": 0.0, "BR": 0.5}
	if is_run:
		if gait == "trot":
			return {"ML": 0.0, "BR": 0.0, "MR": 0.5, "BL": 0.5}
		return {"BL": 0.0, "BR": 0.14, "MR": 0.50, "ML": 0.64}
	if gait == "trot":
		return {"ML": 0.0, "BR": 0.0, "MR": 0.5, "BL": 0.5}
	if gait == "pace":
		return {"ML": 0.0, "BL": 0.08, "MR": 0.5, "BR": 0.58}
	return {"BL": 0.0, "ML": 0.25, "BR": 0.50, "MR": 0.75}


static func _calc_stance_crouch(spec: Dictionary, limbs: Dictionary) -> float:
	if spec.has("walk_crouch"):
		return float(spec["walk_crouch"])
	var leg_l := float(spec.get("leg_len", 0.8))
	var ph := _active_walk_phases(spec, limbs, false)
	var crouch := 0.0
	for L: String in ph:
		if not limbs.has(L):
			continue
		var lb: Dictionary = limbs[L]
		var hip: Vector3 = lb["hip"]
		var ank: Vector3 = lb["ground_ankle"]
		var tot_l := maxf(float(lb["tot"]), 1e-4)
		var rest_ratio := 0.945 if bool(lb.get("elevated", false)) else clampf(float(lb.get("d0_len", tot_l * 0.945)) / tot_l, 0.72, 0.985)
		var r_max := minf(0.982, maxf(0.945, rest_ratio - 0.006)) * tot_l
		var dx := hip.x - ank.x
		var dz := absf(hip.z - ank.z)
		var rem := r_max * r_max - dx * dx - dz * dz
		var dy_0 := hip.y - ank.y
		if rem <= 0.01 * r_max * r_max:
			crouch = maxf(crouch, maxf(0.0, dy_0 - 0.35 * r_max))
		else:
			crouch = maxf(crouch, maxf(0.0, dy_0 + 0.008 * leg_l - sqrt(rem)))
	return minf(crouch, 0.36 * leg_l)


## minimum root sink that keeps every walking leg comfortably bent (<= 94.5% of l1 + l2) across the full stride and bob
static func _calc_walk_crouch(spec: Dictionary, limbs: Dictionary, is_run: bool) -> float:
	if spec.has("walk_crouch"):
		return float(spec["walk_crouch"])
	var sd := _multi_stride_duty(spec, is_run)
	var half_s := 0.5 * sd.x
	var leg_l := float(spec.get("leg_len", 0.8))
	var bob_amp := float(spec.get("bob", minf(0.008 * leg_l, 0.018))) * (1.35 if is_run else 1.0)
	var ph := _active_walk_phases(spec, limbs, is_run)
	var crouch := 0.0
	for L: String in ph:
		if not limbs.has(L):
			continue
		var lb: Dictionary = limbs[L]
		var hip: Vector3 = lb["hip"]
		var ank: Vector3 = lb["ground_ankle"]
		var tot_l := maxf(float(lb["tot"]), 1e-4)
		var rest_ratio := 0.945 if bool(lb.get("elevated", false)) else clampf(float(lb.get("d0_len", tot_l * 0.945)) / tot_l, 0.72, 0.985)
		var r_max := minf(0.982, maxf(0.945, rest_ratio - 0.006)) * tot_l
		var dx := hip.x - ank.x
		var dz := absf(hip.z - ank.z) + half_s
		var rem := r_max * r_max - dx * dx - dz * dz
		var dy_0 := hip.y - ank.y
		var tilt_pad := (absf(hip.x) * 0.035 + (0.026 if is_run else 0.010) * tot_l) if String(spec.get("kind", "")) in ["quad", "biped"] else 0.0
		if rem <= 0.01 * r_max * r_max:
			crouch = maxf(crouch, maxf(0.0, dy_0 - 0.35 * r_max))
		else:
			var dy_allow := sqrt(rem)
			crouch = maxf(crouch, maxf(0.0, dy_0 + bob_amp + tilt_pad - dy_allow))
	return minf(crouch, 0.36 * leg_l)


## C1-continuous stance/swing foot offset: Vector3(z_off, y_lift, foot_pitch) tailored to anatomical foot posture
static func _step_curve(u: float, phase: float, stride: float, duty: float, lift_h: float, stance := "") -> Vector3:
	var s := fposmod(u + phase, 1.0)
	if s < duty:
		var tau := s / duty
		var z_off := stride * (0.5 - tau)
		return Vector3(z_off, 0.0, 0.0)
	var sig := (s - duty) / maxf(1.0 - duty, 1e-4)
	var sig2 := sig * sig
	var sig3 := sig2 * sig
	var m := -((1.0 - duty) / duty) * stride
	# clamp endpoint slope on very short stance duties so swing never whips past 1.25x half-stride
	m = clampf(m, -1.2 * stride, 0.0)
	var h00 := 2.0 * sig3 - 3.0 * sig2 + 1.0
	var h10 := sig3 - 2.0 * sig2 + sig
	var h01 := -2.0 * sig3 + 3.0 * sig2
	var h11 := sig3 - sig2
	var z_sw := h00 * (-0.5 * stride) + h10 * m + h01 * (0.5 * stride) + h11 * m
	var s_pi := sin(PI * sig)
	var s_pi2 := s_pi * s_pi
	var y_sw := lift_h * s_pi2
	var f_pitch := 0.14 * s_pi2
	match stance:
		"plantigrade":
			# C1-continuous heel-to-toe roll: plantarflexed push-off in early swing, dorsiflexed heel-first touch-down in late swing
			f_pitch = s_pi2 * (0.06 + 0.16 * sin(TAU * sig))
		"unguligrade":
			f_pitch = 0.24 * s_pi2
		"digitigrade":
			f_pitch = 0.21 * s_pi2
		"tylopod":
			f_pitch = 0.12 * s_pi2
		"graviportal":
			f_pitch = 0.07 * s_pi2
		"sprawl":
			f_pitch = 0.10 * s_pi2
	return Vector3(z_sw, y_sw, f_pitch)


static func _multi_legs(spec: Dictionary, pre: Dictionary, u: float, P: Dictionary, is_run: bool) -> Vector3:
	var rigd: Dictionary = pre["rigd"]
	var idx: Dictionary = rigd["idx"]
	var limbs: Dictionary = pre["limbs"]
	var kind := String(spec["kind"])
	var stance := String(spec.get("stance", ""))
	var gait := String(spec.get("gait", _default_gait_for_spec(spec)))
	var sd := _multi_stride_duty(spec, is_run)
	var stride := sd.x
	var duty := sd.y
	var leg_len := float(spec.get("leg_len", 0.8))
	var lift_mul := 1.25 if is_run else 1.0
	if stance == "graviportal":
		lift_mul = 0.82 if is_run else 0.72
	elif stance == "sprawl":
		lift_mul = 0.95 if is_run else 0.80
	elif kind == "biped":
		lift_mul = 1.40 if is_run else 1.12
	var def_lift := minf(0.16 * leg_len, 0.34 * stride)
	var lift_h := float(spec.get("lift", def_lift)) * lift_mul
	var ph := _active_walk_phases(spec, limbs, is_run)
	var crouch := float(pre.get("crouch", 0.0))
	var bob_scale := 1.35 if is_run else 1.0
	if stance == "graviportal":
		bob_scale = 0.65 if is_run else 0.55
	elif stance == "tylopod":
		bob_scale = 0.85 if is_run else 0.70
	elif gait == "bound":
		bob_scale = 2.10 if is_run else 1.45
	var bob_amp := float(spec.get("bob", minf(0.008 * leg_len, 0.018))) * bob_scale
	var single_beat_bob := (gait == "bound") or (is_run and kind in ["centaur", "quad"] and gait not in ["trot", "pace", "graviportal", "sprawl"])
	var bob_freq := 1.0 if single_beat_bob else 2.0
	var root_off := Vector3(0.0, -crouch + bob_amp * cos(TAU * u * bob_freq), 0.0)

	# 1. Trunk & upper-torso posture (set BEFORE solving IK so hip world transforms are exact)
	var root_bone := String(spec["bones"][0][0])
	var lean_add := 0.06 if is_run else 0.015
	if stance == "graviportal":
		lean_add = 0.025 if is_run else 0.008
	elif stance == "sprawl":
		lean_add = 0.015 if is_run else 0.005
	elif kind == "biped":
		lean_add = 0.11 if is_run else 0.035
	var lean := float(spec.get("lean", 0.0)) + lean_add
	var sway_amp := 0.005 if kind == "hexapod" else 0.011
	var yaw_amp := 0.005 if kind == "hexapod" else 0.011
	if kind == "biped":
		sway_amp = 0.020
		yaw_amp = 0.026
	elif kind == "quad":
		match stance:
			"sprawl":
				sway_amp = 0.018
				yaw_amp = 0.11 if is_run else 0.085
			"tylopod":
				sway_amp = 0.028
				yaw_amp = 0.014
			"plantigrade":
				sway_amp = 0.022 if gait != "bound" else 0.006
				yaw_amp = 0.016 if gait != "bound" else 0.004
			"graviportal":
				sway_amp = 0.014
				yaw_amp = 0.008
			_:
				sway_amp = 0.012
				yaw_amp = 0.012
	var sway := sway_amp * sin(TAU * u)
	var pel_yaw := yaw_amp * sin(TAU * u)
	var pel_pitch := lean
	var spn_pitch := 0.0
	var ch_pitch := 0.0
	if kind == "quad" and gait == "bound":
		pel_pitch = lean - (0.11 if is_run else 0.07) * cos(TAU * u)
		spn_pitch = (0.09 if is_run else 0.06) * cos(TAU * u)
		ch_pitch = (0.07 if is_run else 0.04) * cos(TAU * (u - 0.08))
	elif kind == "quad" and is_run and stance == "digitigrade":
		# Flexible carnivoran sagittal spine coil & extension during rotary gallop
		pel_pitch = lean - 0.065 * cos(TAU * u)
		spn_pitch = 0.070 * cos(TAU * u)
		ch_pitch = 0.050 * cos(TAU * (u - 0.12))
	elif kind == "quad" and is_run and stance == "unguligrade" and gait != "trot":
		pel_pitch = lean - 0.030 * cos(TAU * u)
		spn_pitch = 0.025 * cos(TAU * u)
		ch_pitch = 0.028 * cos(TAU * (u - 0.10))
	elif is_run and kind == "centaur" and not limbs.has("ArmL"):
		ch_pitch = 0.03
	P[root_bone] = Vector3(pel_pitch, pel_yaw, sway)
	if idx.has("Spine") and kind == "quad":
		var sp_yaw := -1.25 * pel_yaw if stance == "sprawl" else -0.45 * pel_yaw
		P["Spine"] = Vector3(spn_pitch, sp_yaw, -0.45 * sway)
	if idx.has("MidThorax"):
		P["MidThorax"] = Vector3(0.01 * cos(TAU * u * bob_freq), -0.8 * pel_yaw, -0.5 * sway)
	if idx.has("Chest"):
		var ch_yaw := -0.85 * pel_yaw if (kind == "quad" and stance == "sprawl") else (-0.55 * pel_yaw if kind == "quad" else -pel_yaw)
		P["Chest"] = Vector3(ch_pitch, ch_yaw, -0.5 * sway)
	# Upright classic centaur torso: keep humanoid spine upright against lower-body gallop lean & counter-yaw shoulders
	if limbs.has("ArmL"):
		var counter_yaw := -0.16 * sin(TAU * u)
		if idx.has("UpperSpine"):
			P["UpperSpine"] = Vector3(-0.65 * lean + 0.02 * cos(TAU * u * bob_freq), 0.45 * counter_yaw, -0.6 * sway)
		if idx.has("Torso"):
			P["Torso"] = Vector3(-0.30 * lean + (0.05 if is_run else 0.02), 0.55 * counter_yaw, -0.3 * sway)

	# 2. Active ground walking legs via two-bone planted-foot IK
	for L: String in ph:
		if not limbs.has(L):
			continue
		var lb: Dictionary = limbs[L]
		var ank: Vector3 = lb["ground_ankle"]
		var sc := _step_curve(u, float(ph[L]), stride, duty, lift_h, stance)
		var lat_arc := 0.0
		if stance == "sprawl" and sc.y > 0.0 and lift_h > 1e-4:
			lat_arc = float(lb["sx"]) * 0.14 * stride * (sc.y / lift_h)
		var target := Vector3(ank.x + lat_arc, ank.y + sc.y, ank.z + sc.x)
		_ik_solve(rigd, lb, P, root_off, target, sc.z)

	# 3. Centaur arms (ArmL/ArmR on upright centaurs, or FL/FR — and ML/MR in dual walk — on Krator 6-limbed centaurs)
	if kind == "centaur":
		_pose_centaur_arms(rigd, limbs, P, root_off, u, ph, is_run)
	return root_off


static func _pose_centaur_arms(rigd: Dictionary, limbs: Dictionary, P: Dictionary, root_off: Vector3, u: float, walk_ph: Dictionary, is_run: bool) -> void:
	if limbs.has("ArmL"):
		for sd: String in ["L", "R"]:
			var tag := "Arm" + sd
			if not limbs.has(tag):
				continue
			var opp_fore := "FR" if sd == "L" else "FL"
			var ph_a := float(walk_ph.get(opp_fore, 0.0 if sd == "L" else 0.5))
			var sw := (0.42 if is_run else 0.26) * sin(TAU * (u + ph_a))
			var elb := (0.65 if is_run else 0.32) + 0.14 * maxf(0.0, sin(TAU * (u + ph_a)))
			var sx := 1.0 if sd == "L" else -1.0
			P[tag + "_Up"] = Vector3(-sw - (0.18 if is_run else 0.05), 0.0, sx * 0.06)
			P[tag + "_Lo"] = Vector3(-elb, 0.0, 0.0)
			P[tag + "_Ft"] = Vector3(-0.15, 0.0, 0.0)
		return
	for pair_prefix: String in ["F", "M"]:
		for sd2: String in ["L", "R"]:
			var L := pair_prefix + sd2
			if walk_ph.has(L) or not limbs.has(L):
				continue
			var lb: Dictionary = limbs[L]
			var is_front := pair_prefix == "F"
			var sx2 := float(lb["sx"])
			var tot := float(lb["tot"])
			var base_a: Vector3 = lb["arm_ankle"]
			# Swing opposite the ipsilateral hind/fore leg so angular momentum balances
			var ref_leg := ("MR" if walk_ph.has("MR") else "BR") if sd2 == "L" else ("ML" if walk_ph.has("ML") else "BL")
			var ph_c := float(walk_ph.get(ref_leg, 0.5 if sd2 == "L" else 0.0))
			var cyc_s := sin(TAU * (u + ph_c))
			var cyc_c := cos(TAU * (u + ph_c))
			# Express arm target relative to parent chest/thorax so arms ride with upper-body lean and counter-yaw
			var pi := int(lb["parent_idx"])
			var heads: PackedVector3Array = rigd["heads"]
			var p_head: Vector3 = heads[pi] if pi >= 0 else Vector3.ZERO
			var rel_base := base_a - p_head
			var tuck_z := (-0.12 * tot if is_run else 0.0) + (0.14 if is_front else 0.11) * tot * cyc_s
			var tuck_y := (0.20 * tot if is_run else 0.0) + 0.05 * tot * maxf(0.0, cyc_c)
			var tuck_x := -sx2 * (0.06 * tot if is_run else 0.02 * tot)
			var Gp := _bone_global_xf(rigd, P, root_off, pi)
			var world_target: Vector3 = Gp * (rel_base + Vector3(tuck_x, tuck_y, tuck_z))
			_ik_solve(rigd, lb, P, root_off, world_target, -0.20 + 0.12 * cyc_s, true)


## keeps grounded legs pinned on y = ground_y during idle, graze, crouch and rear, and animates centaur arms
static func _multi_stance_and_arms(spec: Dictionary, pre: Dictionary, u: float, P: Dictionary, root_off: Vector3, mode: String, hold := 1.0) -> void:
	var rigd: Dictionary = pre["rigd"]
	var limbs: Dictionary = pre["limbs"]
	var kind := String(spec["kind"])
	var planted: Dictionary = _active_walk_phases(spec, limbs, false)
	if mode == "rear":
		planted = {"L": 0.0, "R": 0.5} if kind == "biped" else {"BL": 0.0, "BR": 0.5}
	for L: String in planted:
		if not limbs.has(L):
			continue
		var lb: Dictionary = limbs[L]
		_ik_solve(rigd, lb, P, root_off, lb["ground_ankle"] as Vector3, 0.0)
	if kind != "centaur":
		return
	if limbs.has("ArmL"):
		for sd: String in ["L", "R"]:
			var tag := "Arm" + sd
			if not limbs.has(tag):
				continue
			var sx := 1.0 if sd == "L" else -1.0
			var ph0 := 0.0 if sd == "L" else 0.5
			if mode == "rear":
				P[tag + "_Up"] = Vector3(-0.95 * hold + 0.18 * _w(u, 3.0, ph0) * hold, 0.0, sx * 0.35 * hold)
				P[tag + "_Lo"] = Vector3(-0.55 * hold, 0.0, 0.0)
			elif mode == "graze":
				P[tag + "_Up"] = Vector3(-0.25, 0.0, sx * 0.08)
				P[tag + "_Lo"] = Vector3(-0.35, 0.0, 0.0)
			elif mode == "crouch":
				P[tag + "_Up"] = Vector3(-0.45, 0.0, sx * 0.14)
				P[tag + "_Lo"] = Vector3(-0.80, 0.0, 0.0)
			else:
				P[tag + "_Up"] = Vector3(-0.06 + 0.04 * _w(u, 2.0, ph0), 0.0, sx * 0.06)
				P[tag + "_Lo"] = Vector3(-0.22 + 0.05 * _w(u, 2.0, ph0 + 0.25), 0.0, 0.0)
			P[tag + "_Ft"] = Vector3(-0.1, 0.0, 0.0)
		return
	for pair_prefix: String in ["F", "M"]:
		for sd2: String in ["L", "R"]:
			var L2 := pair_prefix + sd2
			if planted.has(L2) or not limbs.has(L2):
				continue
			var lb2: Dictionary = limbs[L2]
			var sx2 := float(lb2["sx"])
			var tot2 := float(lb2["tot"])
			var pi2 := int(lb2["parent_idx"])
			var heads: PackedVector3Array = rigd["heads"]
			var p_head2: Vector3 = heads[pi2] if pi2 >= 0 else Vector3.ZERO
			var rel2: Vector3 = (lb2["arm_ankle"] as Vector3) - p_head2
			var ph2 := (0.0 if sd2 == "L" else 0.5) + (0.0 if pair_prefix == "F" else 0.25)
			var delta := Vector3.ZERO
			if mode == "rear":
				delta = Vector3(sx2 * 0.22 * tot2 * hold, 0.28 * tot2 * hold, 0.14 * tot2 * _w(u, 3.0, ph2) * hold)
			elif mode == "graze":
				delta = Vector3(0.0, -0.18 * tot2, 0.06 * tot2 * _w(u, 2.0, ph2))
			elif mode == "crouch":
				delta = Vector3(sx2 * 0.06 * tot2, -0.08 * tot2, -0.10 * tot2)
			else:
				delta = Vector3(0.0, 0.03 * tot2 * _w(u, 2.0, ph2), 0.03 * tot2 * _w(u, 1.0, ph2))
			var Gp2 := _bone_global_xf(rigd, P, root_off, pi2)
			_ik_solve(rigd, lb2, P, root_off, Gp2 * (rel2 + delta), -0.15, true)


## arboreal centaur climb: trunk pitched nose-up, all six limbs reaching overhead in alternating tripods
static func _centaur_climb(spec: Dictionary, pre: Dictionary, u: float, P: Dictionary) -> Vector3:
	var rigd: Dictionary = pre["rigd"]
	var limbs: Dictionary = pre["limbs"]
	var root_bone := String(spec["bones"][0][0])
	var cp := -float(spec.get("climb_pitch", 1.05))
	P[root_bone] = Vector3(cp, 0.04 * sin(TAU * u), 0.03 * cos(TAU * u))
	var root_off := Vector3(0.0, 0.03 * float(spec.get("leg_len", 0.5)) * sin(TAU * u * 2.0), 0.0)
	var tri_ph := {"FL": 0.0, "MR": 0.0, "BL": 0.0, "FR": 0.5, "ML": 0.5, "BR": 0.5}
	for L: String in tri_ph:
		if not limbs.has(L):
			continue
		var lb: Dictionary = limbs[L]
		var tot := float(lb["tot"])
		var sx := float(lb["sx"])
		var pi := int(lb["parent_idx"])
		var heads: PackedVector3Array = rigd["heads"]
		var p_head: Vector3 = heads[pi] if pi >= 0 else Vector3.ZERO
		var hip_rel: Vector3 = (lb["hip"] as Vector3) - p_head
		var ph := float(tri_ph[L])
		var pull := 0.24 * tot * sin(TAU * (u + ph))
		var lift := 0.12 * tot * maxf(0.0, -cos(TAU * (u + ph)))
		var reach_z := (0.48 if L.begins_with("F") else (0.28 if L.begins_with("M") else 0.08)) * tot + pull
		var local_t := hip_rel + Vector3(sx * 0.46 * tot, -0.34 * tot + lift, reach_z)
		var Gp := _bone_global_xf(rigd, P, root_off, pi)
		_ik_solve(rigd, lb, P, root_off, Gp * local_t, -0.25, true)
	return root_off


## how fast the clip's feet carry the animal (m/s): for IK rigs, stride / (duty * cycle);
## for legacy Euler quadrupeds/birds, 2 L sin(swing) swept in half the cycle, so the feet do not skate
static func walk_speed(spec: Dictionary) -> float:
	if _is_ik_spec(spec):
		var sd := _multi_stride_duty(spec, false)
		return sd.x / maxf(sd.y * float(spec.get("cycle", 1.0)), 1e-4)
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

static func _effective_run_cycle(spec: Dictionary) -> float:
	var cyc := float(spec.get("cycle", 1.0))
	if spec.has("run_cycle"):
		return float(spec["run_cycle"])
	var rcyc := cyc * (0.68 if String(spec.get("stance", "")) == "graviportal" else 0.58)
	if _is_ik_spec(spec):
		var sd_w := _multi_stride_duty(spec, false)
		var sd_r := _multi_stride_duty(spec, true)
		if sd_r.x < sd_w.x * 1.22:
			rcyc = minf(rcyc, cyc * 0.48 * clampf(sd_r.x / maxf(sd_w.x, 1e-4), 0.72, 1.15))
	return maxf(rcyc, 0.18)


## how fast the "run" clip's feet carry an animal (m/s)
static func run_speed(spec: Dictionary) -> float:
	var rcyc := _effective_run_cycle(spec)
	if _is_ik_spec(spec):
		var sd := _multi_stride_duty(spec, true)
		return sd.x / maxf(sd.y * rcyc, 1e-4)
	return walk_speed(spec) / 0.62


# ---------------------------------------------------------------------------------------------------------------------
# SIX-LIMBED SPEC & MASS BUILDERS:
#   hexapod_spec(m)          builds a 6-limbed "hexapod" or Krator "centaur" spec (Pelvis -> Spine -> MidThorax -> Chest,
#                            FL/FR, ML/MR, BL/BR, oblique sagittal separating planes, and 12-13 muscle masses)
#   centaur_upright_spec(m)  builds an upright-torso "centaur" spec (Pelvis -> Spine -> Chest + FL/FR/BL/BR walking legs
#                            + UpperSpine -> Torso -> Neck -> Head + ArmL/ArmR arms + equine & deltoid masses)
#   fit_proto(proto, opts)   measures any kits/fauna 6-limbed faWdHex prototype directly off its vertex islands,
#                            auto-detecting grounded hexapod vs poised centaur rest pose and foot clearance extents
# ---------------------------------------------------------------------------------------------------------------------

static func _mx(p: Vector3) -> Vector3:
	return Vector3(-p.x, p.y, p.z)


## sagittal half-plane [normal, min_dot] strictly separating anterior limb `ant` from posterior limb `post` in (Y, Z)
static func _limb_sep_plane(ant: Array, post: Array) -> Array:
	var m_hip := 0.5 * ((ant[0] as Vector3) + (post[0] as Vector3))
	var tip_a := (ant[2] as Vector3).lerp(ant[3] as Vector3, 0.5)
	var tip_p := (post[2] as Vector3).lerp(post[3] as Vector3, 0.5)
	var m_tip := 0.5 * (tip_a + tip_p)
	var n := Vector3(0.0, -(m_tip.z - m_hip.z), m_tip.y - m_hip.y)
	if n.length() < 1e-4:
		n = Vector3(0.0, 0.0, 1.0)
	else:
		n = n.normalized()
	if n.dot(((ant[0] as Vector3) + tip_a) - ((post[0] as Vector3) + tip_p)) < 0.0:
		n = -n
	return [n, n.dot(m_hip)]


static func hexapod_spec(m: Dictionary) -> Dictionary:
	var kind := String(m.get("kind", "hexapod"))
	var bones: Array = []
	var neck: Array = m.get("neck", [])
	var pel: Vector3 = m["pelvis"]
	var spn: Vector3 = m["spine"]
	var chs: Vector3 = m["chest"]
	var mth: Vector3 = m.get("mid_thorax", spn.lerp(chs, 0.5))
	var head_p: Vector3 = m["head"]
	var muzzle_p: Vector3 = m["muzzle"]
	bones.append(["Pelvis", "", pel, spn])
	bones.append(["Spine", "Pelvis", spn, mth])
	bones.append(["MidThorax", "Spine", mth, chs])
	bones.append(["Chest", "MidThorax", chs, neck[0] if not neck.is_empty() else head_p])
	var nn: Array = []
	for k in range(neck.size()):
		var nm := "Neck%d" % (k + 1)
		var nxt: Vector3 = neck[k + 1] if k + 1 < neck.size() else head_p
		bones.append([nm, "Chest" if k == 0 else "Neck%d" % k, neck[k], nxt])
		nn.append(nm)
	var head_tip_p: Vector3 = m.get("head_tip", muzzle_p)
	var has_prob := false
	var prob_pts: Array = []
	if m.has("prob") and (m["prob"] as Array).size() >= 3:
		prob_pts = m["prob"]
		head_tip_p = m.get("head_tip", prob_pts[0])
		has_prob = true
	bones.append(["Head", nn[nn.size() - 1] if not nn.is_empty() else "Chest", head_p, head_tip_p])
	var has_jaw := false
	var jaw_pts: Array = []
	if m.has("jaw") and (m["jaw"] as Array).size() >= 2:
		jaw_pts = m["jaw"]
		bones.append(["Jaw", "Head", jaw_pts[0], jaw_pts[1]])
		has_jaw = true
	if has_prob:
		bones.append(["Prob1", "Head", prob_pts[0], prob_pts[1]])
		bones.append(["Prob2", "Prob1", prob_pts[1], prob_pts[2]])
	if m.has("ear"):
		var ear: Array = m["ear"]
		bones.append(["EarL", "Head", ear[0], ear[1]])
		bones.append(["EarR", "Head", _mx(ear[0]), _mx(ear[1])])
	if m.has("ant"):
		var ant: Array = m["ant"]
		bones.append(["AntL", "Head", ant[0], ant[1]])
		bones.append(["AntR", "Head", _mx(ant[0]), _mx(ant[1])])
	var tail: Array = m.get("tail", [])
	var tn: Array = []
	for k in range(maxi(0, tail.size() - 1)):
		var nm2 := "Tail%d" % (k + 1)
		bones.append([nm2, "Pelvis" if k == 0 else "Tail%d" % k, tail[k], tail[k + 1]])
		tn.append(nm2)

	var belly := float(m["belly"])
	var lx := float(m.get("lx", 0.18))
	var foot_x := float(m.get("foot_x", lx))
	var knee_x := float(m.get("knee_x", lerpf(lx, foot_x, 0.62)))
	var fz := float(m.get("fz", chs.z))
	var bz := float(m.get("bz", pel.z))
	var mz := float(m.get("mz", 0.5 * (fz + bz)))
	var limbs_in: Dictionary = m.get("limbs", {})
	var left_joints := {}
	for row: String in ["F", "M", "B"]:
		if limbs_in.has(row):
			left_joints[row] = limbs_in[row]
		else:
			var z0 := fz if row == "F" else (mz if row == "M" else bz)
			var top_y := float(m.get("top_f" if row == "F" else ("top_m" if row == "M" else "top_b"), m.get("top_f", belly + 0.15)))
			var mid_y := float(m.get("knee_f" if row == "F" else ("knee_m" if row == "M" else "knee_b"), m.get("knee" if row != "B" else "hock", 0.5 * top_y)))
			var ft_y := float(m.get("foot", 0.06))
			var dz_f := float(m.get("splay_z", 0.0)) * (0.6 if row == "F" else (0.05 if row == "M" else -0.55))
			left_joints[row] = [
				Vector3(lx, top_y, z0),
				Vector3(knee_x, mid_y, z0 + 0.5 * dz_f),
				Vector3(foot_x, ft_y, z0 + dz_f),
				Vector3(foot_x, 0.0, z0 + dz_f + 0.05),
			]

	var gates := {}
	var leg_xmin := float(m.get("leg_xmin", maxf(0.024, 0.68 * lx)))
	var head_hw := float(m.get("head_hw", maxf(0.85 * lx, 0.15)))
	var tail_hw := float(m.get("tail_hw", maxf(0.65 * lx, 0.12)))
	var pad := float(m.get("zr", maxf(0.18, 0.45 * absf(fz - bz))))
	var trunk_depth := maxf(0.08, float(m.get("top_s", belly + 0.30)) - belly)
	var pl_fm := _limb_sep_plane(left_joints["F"], left_joints["M"])
	var pl_mb := _limb_sep_plane(left_joints["M"], left_joints["B"])
	var n_fm: Vector3 = pl_fm[0]
	var d_fm := float(pl_fm[1])
	var n_mb: Vector3 = pl_mb[0]
	var d_mb := float(pl_mb[1])

	var hind_len := (((left_joints["B"] as Array)[1] as Vector3).distance_to((left_joints["B"] as Array)[0] as Vector3)
		+ ((left_joints["B"] as Array)[2] as Vector3).distance_to((left_joints["B"] as Array)[1] as Vector3))
	for row2: String in ["F", "M", "B"]:
		var lj: Array = left_joints[row2]
		var parent_b := "Chest" if row2 == "F" else ("MidThorax" if row2 == "M" else "Pelvis")
		var ank_l: Vector3 = lj[2]
		var is_elev := (kind == "centaur") and (ank_l.y > belly * 0.42)
		var base_planes: Array = []
		if row2 == "F":
			base_planes.append([n_fm, d_fm])
		elif row2 == "M":
			base_planes.append([-n_fm, -d_fm])
			base_planes.append([n_mb, d_mb])
		else:
			base_planes.append([-n_mb, -d_mb])
		for sd: String in ["L", "R"]:
			var sx := 1.0 if sd == "L" else -1.0
			var tag := row2 + sd
			var h_pt: Vector3 = lj[0] if sd == "L" else _mx(lj[0])
			var k_pt: Vector3 = lj[1] if sd == "L" else _mx(lj[1])
			var a_pt: Vector3 = lj[2] if sd == "L" else _mx(lj[2])
			var t_pt: Vector3 = lj[3] if sd == "L" else _mx(lj[3])
			bones.append([tag + "_Up", parent_b, h_pt, k_pt])
			bones.append([tag + "_Lo", tag + "_Up", k_pt, a_pt])
			bones.append([tag + "_Ft", tag + "_Lo", a_pt, t_pt])
			var x_lo := leg_xmin if sd == "L" else -12.0
			var x_sz := 12.0 - leg_xmin
			if is_elev and row2 == "F":
				var arm_x := maxf(leg_xmin, minf(minf(absf(h_pt.x) * 0.78, absf(a_pt.x) * 0.35), head_hw * 0.92))
				x_lo = arm_x if sd == "L" else -12.0
				x_sz = 12.0 - arm_x
			var z_lo := minf(minf(h_pt.z, k_pt.z), minf(a_pt.z, t_pt.z)) - 0.65 * hind_len - pad
			var z_hi := maxf(maxf(h_pt.z, k_pt.z), maxf(a_pt.z, t_pt.z)) + 0.65 * hind_len + pad
			var y_hi := maxf(belly + 0.16, maxf(maxf(h_pt.y, k_pt.y), maxf(a_pt.y, t_pt.y)) + 0.35 * trunk_depth)
			var box := AABB(Vector3(x_lo, -0.5, z_lo), Vector3(x_sz, y_hi + 0.5, maxf(0.10, z_hi - z_lo)))
			# Dorsal-flank plane scaled by trunk_depth (never hind_len) so tall stilt legs cannot reach over the rump/back
			var planes_sd := base_planes.duplicate()
			var n_dors := Vector3(sx, -0.46, 0.0).normalized()
			var d_dors := n_dors.dot(Vector3(sx * 0.74 * absf(h_pt.x), h_pt.y + 0.14 * trunk_depth, 0.0))
			planes_sd.append([n_dors, d_dors])
			for part: String in ["_Up", "_Lo", "_Ft"]:
				gates[tag + part] = {"box": box, "planes": planes_sd}

	var trunk_hw := float(m.get("hw", maxf(lx * 1.35, 0.2))) * 1.85
	var trunk_y_lo := belly - 0.70 * trunk_depth - 0.12
	for tb: String in ["Pelvis", "Spine", "MidThorax", "Chest"]:
		gates[tb] = {"box": AABB(Vector3(-trunk_hw, trunk_y_lo, -15.0), Vector3(2.0 * trunk_hw, 18.0, 30.0))}
	var hz_min := chs.z - 0.06
	var h_corridor := head_hw if kind == "centaur" else 10.0
	for hb: String in nn + ["Head", "EarL", "EarR", "AntL", "AntR"]:
		gates[hb] = {"box": AABB(Vector3(-h_corridor, -2.0, hz_min), Vector3(2.0 * h_corridor, 17.0, 20.0))}
	var non_eye_surfs: Array = m.get("non_eye_surfs", [])
	var prob_surfs: Array = m.get("prob_surfs", non_eye_surfs)
	if has_jaw:
		var j0: Vector3 = jaw_pts[0]
		var j1: Vector3 = jaw_pts[1]
		var j_hw := float(m.get("jaw_hw", head_hw * 0.72))
		var j_box := AABB(Vector3(-j_hw, -5.0, j0.z - 0.03), Vector3(2.0 * j_hw, j0.y + 5.01, maxf(0.05, j1.z - j0.z + 0.08)))
		var n_oral := Vector3(0.0, -1.0, -0.06).normalized()
		var j_planes: Array = [[n_oral, n_oral.dot(j0 + Vector3(0.0, 0.004, 0.0))]]
		if has_prob:
			var pr0_z := float((prob_pts[0] as Vector3).z)
			j_planes.append([Vector3(0.0, 0.0, -1.0), -(pr0_z + 0.015)])
		var jg := {"box": j_box, "planes": j_planes}
		var j_surfs: Array = prob_surfs if has_prob else non_eye_surfs
		if not j_surfs.is_empty():
			jg["surf"] = j_surfs
		gates["Jaw"] = jg
		# Keep Head above or behind the lower-jaw oral wedge so Jaw opens cleanly without fighting Head weights
		var head_g: Dictionary = (gates["Head"] as Dictionary).duplicate(true)
		gates["Head"] = head_g
	if has_prob:
		var pr0: Vector3 = prob_pts[0]
		var pr_hw := float(m.get("prob_hw", head_hw * 0.56))
		var pr_top_y := pr0.y + 0.72 * pr_hw
		var pr_box := AABB(Vector3(-pr_hw, -5.0, pr0.z - 0.02), Vector3(2.0 * pr_hw, pr_top_y + 5.0, 20.0))
		var n_pr := Vector3(0.0, -0.28, 1.0).normalized()
		var pr_planes: Array = [[n_pr, n_pr.dot(pr0 - Vector3(0.0, 0.0, 0.012))]]
		var pg := {"box": pr_box, "planes": pr_planes}
		if not prob_surfs.is_empty():
			pg["surf"] = prob_surfs
		gates["Prob1"] = pg
		gates["Prob2"] = pg.duplicate(true)
	if not tn.is_empty():
		var tz0 := float((tail[0] as Vector3).z) + 0.08
		var tw_eff := maxf(tail_hw, trunk_hw)
		for tb2: String in tn:
			gates[tb2] = {"box": AABB(Vector3(-tw_eff, -5.0, -20.0), Vector3(2.0 * tw_eff, 18.0, 20.0 + tz0))}

	var def_share: Array = [1.0]
	if nn.size() == 2:
		def_share = [0.6, 0.4]
	elif nn.size() > 2:
		def_share = []
		for _i in range(nn.size()):
			def_share.append(1.0 / float(nn.size()))
	var spec := {
		"kind": kind, "bones": bones, "gates": gates,
		"neck": nn, "share": m.get("share", def_share),
		"head": "Head", "muzzle": muzzle_p, "tail": tn,
		"leg_len": float(m.get("leg_len", maxf(hind_len, 0.2))),
		"has_jaw": has_jaw, "has_prob": has_prob,
	}
	if m.has("hw") and bool(m.get("grow_masses", true)):
		spec["masses"] = _hex_masses(m, left_joints)
	for k2: String in ["gait", "centaur_mid", "climbs", "climb_pitch", "cycle", "run_cycle", "climb_cycle",
			"stride", "duty", "run_duty", "run_stride_mul", "lift", "swing", "flex", "bob", "lean",
			"walk_crouch", "graze_y", "head_world", "bow_max", "third", "third_len", "crouch_drop",
			"rear_pitch", "tint", "mass_surface", "leg_r", "foot_ext", "limb_ground_y", "limb_ground_pitch",
			"auto_splay", "allow_foot_overlap"]:
		if m.has(k2):
			spec[k2] = m[k2]
	return spec


static func _hex_masses(m: Dictionary, left_joints: Dictionary) -> Array:
	var out: Array = []
	var hw := float(m["hw"])
	var belly := float(m["belly"])
	var lr := float(m.get("leg_r", maxf(0.015, 0.14 * hw)))
	if bool(m.get("auto_splay", false)):
		# Sculpted kits/fauna 6-limbed prototypes: compact internal joint cushions that seal flexion creases without protruding outside coat/chitin
		for row_c: String in ["F", "M", "B"]:
			var lj_c: Array = left_joints[row_c]
			var pb_c := "Chest" if row_c == "F" else ("MidThorax" if row_c == "M" else "Pelvis")
			for sd_c: String in ["L", "R"]:
				var tag_c := row_c + sd_c
				var hip_c: Vector3 = lj_c[0] if sd_c == "L" else _mx(lj_c[0])
				var knee_c: Vector3 = lj_c[1] if sd_c == "L" else _mx(lj_c[1])
				var ank_c: Vector3 = lj_c[2] if sd_c == "L" else _mx(lj_c[2])
				var seg_c := maxf(hip_c.distance_to(knee_c), 0.04)
				var rjc := clampf(minf(0.36 * lr, 0.14 * seg_c), 0.005, 0.065)
				out.append({"bones": [pb_c, tag_c + "_Up"], "blend": [0.45, 0.88],
					"pts": [hip_c.lerp(Vector3(0.0, hip_c.y, hip_c.z), 0.18), hip_c, hip_c.lerp(knee_c, 0.24)],
					"rx": [rjc * 0.90, rjc, rjc * 0.85], "rz": [rjc * 0.90, rjc, rjc * 0.85]})
				var rkc := rjc * 0.45
				out.append({"bones": [tag_c + "_Up", tag_c + "_Lo"], "blend": [0.32, 0.68],
					"pts": [knee_c.lerp(hip_c, 0.10), knee_c, knee_c.lerp(ank_c, 0.10)],
					"rx": [rkc * 0.90, rkc, rkc * 0.85], "rz": [rkc * 0.90, rkc, rkc * 0.85]})
		return out
	var top_s := float(m.get("top_s", belly + 1.2 * hw))
	var top_h := float(m.get("top_h", belly + 1.2 * hw))
	var df := maxf(0.06, top_s - belly)
	var dh := maxf(0.06, top_h - belly)
	var ks := float(m.get("ks", 1.0))
	var kh := float(m.get("kh", 1.0))
	var neck: Array = m.get("neck", [])
	if m.has("neck_r") and not neck.is_empty():
		var n0: Vector3 = neck[0]
		var n1: Vector3 = neck[1] if neck.size() > 1 else (m["head"] as Vector3)
		var d := (n1 - n0).normalized()
		var nlen := n0.distance_to(n1)
		if nlen > 1e-3:
			var nr: Array = m["neck_r"]
			var az := d.cross(Vector3.RIGHT).normalized()
			var off := 0.5 * (float(nr[1]) - float(nr[2]))
			var top := n0.lerp(n1, 0.7) + az * off
			var root := n0 - d * (0.35 * nlen) + Vector3(0.0, 0.10 * df, -0.05 * df)
			var mid := n0 + d * (0.15 * nlen) + az * (0.8 * off) + Vector3(0.0, 0.02 * df, 0.02 * df)
			out.append({"bones": ["Chest", "Neck1"], "blend": [0.35, 0.8], "pts": [root, mid, top],
				"rx": [0.60 * hw, 0.48 * hw, 0.94 * float(nr[0])], "rz": [0.32 * df, 0.26 * df, 0.94 * 0.5 * (float(nr[1]) + float(nr[2]))]})
	for row: String in ["F", "M", "B"]:
		var lj: Array = left_joints[row]
		var parent_b := "Chest" if row == "F" else ("MidThorax" if row == "M" else "Pelvis")
		var d_loc := df if row != "B" else dh
		var top_loc := top_s if row != "B" else top_h
		var k_loc := ks if row != "B" else kh
		for sd: String in ["L", "R"]:
			var sx := 1.0 if sd == "L" else -1.0
			var tag := row + sd
			var hip: Vector3 = lj[0] if sd == "L" else _mx(lj[0])
			var knee: Vector3 = lj[1] if sd == "L" else _mx(lj[1])
			var ank: Vector3 = lj[2] if sd == "L" else _mx(lj[2])
			# Tuck shoulder/coxal transition compactly into the ventral-lateral hip socket so it never protrudes over the rump
			var flank_y := minf(hip.y + 0.06 * d_loc, top_loc - 0.30 * d_loc)
			var flank := Vector3(sx * hw * 0.66, flank_y, hip.z - 0.03 * d_loc)
			var elbow := hip.lerp(knee, 0.48)
			var mid_s := flank.lerp(elbow, 0.50)
			var r_cap := lr * 1.32 * k_loc
			out.append({"bones": [parent_b, tag + "_Up"], "blend": [0.45, 0.88],
				"pts": [flank, mid_s, elbow],
				"rx": [minf(0.13 * hw, r_cap), minf(0.16 * hw * k_loc, r_cap), lr * 1.18],
				"rz": [minf(0.10 * d_loc, r_cap), minf(0.13 * d_loc * k_loc, r_cap), lr * 1.22]})
			var shin_top := knee.lerp(ank, 0.16)
			out.append({"bones": [tag + "_Up", tag + "_Lo"], "blend": [0.80, 1.0],
				"pts": [elbow, knee, shin_top],
				"rx": [lr * 1.18, lr * 1.06, lr * 0.84],
				"rz": [lr * 1.22, lr * 1.10, lr * 0.88]})
	return out


## builds a posture-aware IK terrestrial quadruped ("quad") or cursorial bird/raptor ("biped") spec
static func terrestrial_spec(m: Dictionary) -> Dictionary:
	var kind := String(m.get("kind", "quad"))
	var stance := String(m.get("stance", "digitigrade" if kind == "biped" else "unguligrade"))
	var bones: Array = []
	var pel: Vector3 = m["pelvis"]
	var spn: Vector3 = m["spine"]
	var chs: Vector3 = m["chest"]
	var neck: Array = m.get("neck", [chs + Vector3(0.0, 0.06, 0.10)])
	var head_p: Vector3 = m["head"]
	var muzzle_p: Vector3 = m["muzzle"]
	var head_tip: Vector3 = m.get("head_tip", muzzle_p)
	var jaw_pts: Array = m.get("jaw", [])
	var prob_pts: Array = m.get("prob", [])
	var has_jaw := jaw_pts.size() >= 2
	var has_prob := prob_pts.size() >= 3
	bones.append(["Pelvis", "", pel, spn])
	bones.append(["Spine", "Pelvis", spn, chs])
	bones.append(["Chest", "Spine", chs, neck[0]])
	var nn: Array = []
	for k in range(neck.size()):
		var nm := "Neck%d" % (k + 1)
		var nxt: Vector3 = neck[k + 1] if k + 1 < neck.size() else head_p
		bones.append([nm, "Chest" if k == 0 else "Neck%d" % k, neck[k], nxt])
		nn.append(nm)
	bones.append(["Head", nn[nn.size() - 1], head_p, head_tip])
	if has_jaw:
		bones.append(["Jaw", "Head", jaw_pts[0], jaw_pts[1]])
	if has_prob:
		bones.append(["Prob1", "Head", prob_pts[0], prob_pts[1]])
		bones.append(["Prob2", "Prob1", prob_pts[1], prob_pts[2]])
	if m.has("ear"):
		var ear: Array = m["ear"]
		bones.append(["EarL", "Head", ear[0], ear[1]])
		bones.append(["EarR", "Head", _mx(ear[0]), _mx(ear[1])])
	var tail: Array = m.get("tail", [])
	var tn: Array = []
	for k in range(maxi(0, tail.size() - 1)):
		var nm2 := "Tail%d" % (k + 1)
		bones.append([nm2, "Pelvis" if k == 0 else "Tail%d" % k, tail[k], tail[k + 1]])
		tn.append(nm2)

	var left_joints: Dictionary = m["limbs"]
	var belly := float(m["belly"])
	var lx := float(m.get("lx", 0.12))
	var trunk_depth := maxf(0.06, float(m.get("top_s", pel.y + 0.16)) - belly)
	var head_hw := float(m.get("head_hw", maxf(0.10, lx * 1.45)))
	var tail_hw := float(m.get("tail_hw", maxf(0.06, lx * 1.15)))
	var hind_arr: Array = left_joints["B"]
	var hind_len := (hind_arr[0] as Vector3).distance_to(hind_arr[1] as Vector3) + (hind_arr[1] as Vector3).distance_to(hind_arr[2] as Vector3)
	var min_limb_x := absf(lx)
	var min_ank_y := INF
	var rows: Array = ["F", "B"] if kind == "quad" else ["B"]
	for rk_x: String in rows:
		for pt_v: Variant in (left_joints[rk_x] as Array):
			var pt_l: Vector3 = pt_v
			min_limb_x = minf(min_limb_x, absf(pt_l.x))
		min_ank_y = minf(min_ank_y, ((left_joints[rk_x] as Array)[2] as Vector3).y)
	var leg_xmin := maxf(0.002, minf(min_limb_x * 0.35, 0.014))
	var gates := {}
	var pl_fb: Array = []
	if kind == "quad":
		pl_fb = _limb_sep_plane(left_joints["F"], left_joints["B"])

	for row2: String in rows:
		var lj: Array = left_joints[row2]
		var parent_b := "Chest" if (kind == "quad" and row2 == "F") else "Pelvis"
		var base_planes: Array = []
		if kind == "quad":
			var n_fb: Vector3 = pl_fb[0]
			var d_fb := float(pl_fb[1])
			base_planes.append([n_fb, d_fb] if row2 == "F" else [-n_fb, -d_fb])
		for sd: String in ["L", "R"]:
			var sx := 1.0 if sd == "L" else -1.0
			var tag := (row2 + sd) if kind == "quad" else sd
			var h_pt: Vector3 = lj[0] if sd == "L" else _mx(lj[0])
			var k_pt: Vector3 = lj[1] if sd == "L" else _mx(lj[1])
			var a_pt: Vector3 = lj[2] if sd == "L" else _mx(lj[2])
			var t_pt: Vector3 = lj[3] if sd == "L" else _mx(lj[3])
			bones.append([tag + "_Up", parent_b, h_pt, k_pt])
			bones.append([tag + "_Lo", tag + "_Up", k_pt, a_pt])
			bones.append([tag + "_Ft", tag + "_Lo", a_pt, t_pt])
			var x_lo := leg_xmin if sd == "L" else -12.0
			var x_sz := 12.0 - leg_xmin
			var z_pad := 0.55 * hind_len + 0.06
			var z_lo := minf(minf(h_pt.z, k_pt.z), minf(a_pt.z, t_pt.z)) - z_pad
			var z_hi := maxf(maxf(h_pt.z, k_pt.z), maxf(a_pt.z, t_pt.z)) + z_pad
			var y_top := maxf(h_pt.y, k_pt.y) + 0.14 * trunk_depth
			var box := AABB(Vector3(x_lo, -0.5, z_lo), Vector3(x_sz, maxf(belly + 0.18, y_top) + 0.5, maxf(0.10, z_hi - z_lo)))
			# Two-point dorsal/midline half-plane: strictly blocks midline belly/rump/tail (x=0, y>=y_mid_cut) & dorsal back, while allowing all leg & inner toe vertices
			var y_mid_cut := clampf(belly - 0.025 * trunk_depth, min_ank_y + 0.22 * maxf(h_pt.y - min_ank_y, 0.05), h_pt.y - 0.05 * trunk_depth)
			var dy_line := maxf(0.04, y_top - y_mid_cut)
			var dx_line := maxf(0.025, 0.66 * absf(h_pt.x))
			var n_dors := Vector3(sx * dy_line, -dx_line, 0.0).normalized()
			var d_dors := n_dors.dot(Vector3(0.0, y_mid_cut, 0.0))
			var planes_sd := base_planes.duplicate()
			planes_sd.append([n_dors, d_dors])
			if kind == "biped" and chs.z > h_pt.z + 0.24 * hind_len:
				# Exclude elevated anterior pectoral chest, folded forearms/quills, and folded bird wings while leaving forward ground toes unrestricted
				var n_ant := Vector3(0.0, -0.62, -0.785).normalized()
				var p_ant := Vector3(0.0, h_pt.y + 0.02 * hind_len, h_pt.z + 0.38 * hind_len)
				planes_sd.append([n_ant, n_ant.dot(p_ant)])
			for part: String in ["_Up", "_Lo", "_Ft"]:
				gates[tag + part] = {"box": box, "planes": planes_sd}

	var trunk_hw := float(m.get("hw", maxf(lx * 1.35, 0.15))) * 1.90
	var trunk_y_lo := belly - 0.65 * trunk_depth - 0.10
	for tb: String in ["Pelvis", "Spine", "Chest"]:
		gates[tb] = {"box": AABB(Vector3(-trunk_hw, trunk_y_lo, -15.0), Vector3(2.0 * trunk_hw, 18.0, 30.0))}
	var hz_min := minf(chs.z, (neck[0] as Vector3).z) - 0.06
	for hb: String in nn + ["Head", "EarL", "EarR"]:
		gates[hb] = {"box": AABB(Vector3(-10.0, -2.0, hz_min), Vector3(20.0, 17.0, 20.0))}
	var non_eye_surfs: Array = m.get("non_eye_surfs", [])
	var prob_surfs: Array = m.get("prob_surfs", non_eye_surfs)
	if has_jaw:
		var j0: Vector3 = jaw_pts[0]
		var j1: Vector3 = jaw_pts[1]
		var j_hw := float(m.get("jaw_hw", head_hw * 0.72))
		var j_box := AABB(Vector3(-j_hw, -5.0, j0.z - 0.03), Vector3(2.0 * j_hw, j0.y + 5.01, maxf(0.05, j1.z - j0.z + 0.08)))
		var n_oral := Vector3(0.0, -1.0, -0.06).normalized()
		var j_planes: Array = [[n_oral, n_oral.dot(j0 + Vector3(0.0, 0.004, 0.0))]]
		if has_prob:
			var pr0_j: Vector3 = prob_pts[0]
			var pr2_j: Vector3 = prob_pts[prob_pts.size() - 1]
			var is_hang_j := (pr0_j.y - pr2_j.y) > 0.85 * maxf(absf(pr2_j.z - pr0_j.z), 0.02)
			if is_hang_j:
				var n_j_cut := Vector3(0.0, 0.78, -0.62).normalized()
				j_planes.append([n_j_cut, n_j_cut.dot(Vector3(0.0, j1.y - 0.02 * j_hw, j1.z + 0.02 * j_hw))])
			else:
				j_planes.append([Vector3(0.0, 0.0, -1.0), -(pr0_j.z + 0.015)])
		var jg := {"box": j_box, "planes": j_planes}
		var j_surfs: Array = prob_surfs if has_prob else non_eye_surfs
		if not j_surfs.is_empty():
			jg["surf"] = j_surfs
		gates["Jaw"] = jg
	if has_prob:
		var pr0: Vector3 = prob_pts[0]
		var pr2: Vector3 = prob_pts[prob_pts.size() - 1]
		var pr_hw := float(m.get("prob_hw", head_hw * 0.56))
		var is_hang := (pr0.y - pr2.y) > 0.85 * maxf(absf(pr2.z - pr0.z), 0.02)
		var pr_top_y := pr0.y + (0.45 if is_hang else 0.72) * pr_hw
		var pr_z_lo := (pr0.z - 0.95 * pr_hw) if is_hang else (pr0.z - 0.02)
		var pr_box := AABB(Vector3(-pr_hw, -5.0, pr_z_lo), Vector3(2.0 * pr_hw, pr_top_y + 5.0, 20.0))
		var n_pr := (Vector3(0.0, -0.80, 0.60).normalized() if is_hang else Vector3(0.0, -0.28, 1.0).normalized())
		var pr_ref := (pr0 + Vector3(0.0, 0.08 * pr_hw, -0.36 * pr_hw)) if is_hang else (pr0 - Vector3(0.0, 0.0, 0.012))
		var pr_planes: Array = [[n_pr, n_pr.dot(pr_ref)]]
		var pg := {"box": pr_box, "planes": pr_planes}
		if not prob_surfs.is_empty():
			pg["surf"] = prob_surfs
		gates["Prob1"] = pg
		gates["Prob2"] = pg.duplicate(true)
	if not tn.is_empty():
		var tz0 := float((tail[0] as Vector3).z) + 0.08
		var tw_eff := maxf(tail_hw, trunk_hw)
		for tb2: String in tn:
			gates[tb2] = {"box": AABB(Vector3(-tw_eff, -5.0, -20.0), Vector3(2.0 * tw_eff, 18.0, 20.0 + tz0))}

	var def_share: Array = [1.0]
	if nn.size() == 2:
		def_share = [0.6, 0.4]
	elif nn.size() > 2:
		def_share = []
		for _i in range(nn.size()):
			def_share.append(1.0 / float(nn.size()))
	var spec := {
		"kind": kind, "stance": stance, "ik_legs": true,
		"bones": bones, "gates": gates,
		"neck": nn, "share": m.get("share", def_share),
		"head": "Head", "muzzle": muzzle_p, "tail": tn,
		"leg_len": float(m.get("leg_len", maxf(hind_len, 0.15))),
		"has_jaw": has_jaw, "has_prob": has_prob,
	}
	if m.has("hw") and bool(m.get("grow_masses", true)):
		spec["masses"] = _terrestrial_masses(m, left_joints)
	for k2: String in ["gait", "cycle", "run_cycle", "stride", "duty", "run_duty", "run_stride_mul", "lift",
			"swing", "flex", "bob", "lean", "walk_crouch", "graze_y", "head_world", "bow_max",
			"third", "third_len", "crouch_drop", "rear_pitch", "tint", "mass_surface", "leg_r",
			"foot_ext", "allow_foot_overlap"]:
		if m.has(k2):
			spec[k2] = m[k2]
	return spec


static func _terrestrial_masses(m: Dictionary, left_joints: Dictionary) -> Array:
	# Compact internal joint-socket bridge cushions across hip and knee/elbow/hock:
	# seals deep-flexion creases without protruding outside sculpted limb silhouettes or coat markings
	var out: Array = []
	var kind := String(m.get("kind", "quad"))
	var hw := float(m["hw"])
	var lr := float(m.get("leg_r", maxf(0.012, 0.11 * hw)))
	var rows: Array = ["F", "B"] if kind == "quad" else ["B"]
	for row: String in rows:
		var lj: Array = left_joints[row]
		var parent_b := "Chest" if (kind == "quad" and row == "F") else "Pelvis"
		for sd: String in ["L", "R"]:
			var tag := (row + sd) if kind == "quad" else sd
			var hip: Vector3 = lj[0] if sd == "L" else _mx(lj[0])
			var knee: Vector3 = lj[1] if sd == "L" else _mx(lj[1])
			var ank: Vector3 = lj[2] if sd == "L" else _mx(lj[2])
			var seg1 := maxf(hip.distance_to(knee), 0.04)
			var rj := clampf(minf(0.38 * lr, 0.14 * seg1), 0.005, 0.065)
			var p_in := hip.lerp(Vector3(0.0, hip.y, hip.z), 0.18)
			var p_out := hip.lerp(knee, 0.24)
			out.append({"bones": [parent_b, tag + "_Up"], "blend": [0.45, 0.88],
				"pts": [p_in, hip, p_out],
				"rx": [rj * 0.90, rj, rj * 0.85],
				"rz": [rj * 0.90, rj, rj * 0.85]})
			var k_above := knee.lerp(hip, 0.10)
			var k_below := knee.lerp(ank, 0.10)
			var rk := rj * 0.45
			out.append({"bones": [tag + "_Up", tag + "_Lo"], "blend": [0.32, 0.68],
				"pts": [k_above, knee, k_below],
				"rx": [rk * 0.90, rk, rk * 0.85],
				"rz": [rk * 0.90, rk, rk * 0.85]})
	return out


## builds a classic upright-torso centaur spec: 4 walking lower legs (FL, FR, BL, BR) + upright UpperSpine -> Torso + ArmL, ArmR
static func centaur_upright_spec(m: Dictionary) -> Dictionary:
	var bones: Array = []
	var pel: Vector3 = m["pelvis"]
	var spn: Vector3 = m["spine"]
	var chs: Vector3 = m["chest"]
	var wst: Vector3 = m.get("waist", chs + Vector3(0.0, 0.22, 0.08))
	var trs: Vector3 = m["torso"]
	var neck: Array = m.get("neck", [trs + Vector3(0.0, 0.28, 0.02)])
	var head_p: Vector3 = m["head"]
	var muzzle_p: Vector3 = m["muzzle"]
	bones.append(["Pelvis", "", pel, spn])
	bones.append(["Spine", "Pelvis", spn, chs])
	bones.append(["Chest", "Spine", chs, wst])
	bones.append(["UpperSpine", "Chest", wst, trs])
	bones.append(["Torso", "UpperSpine", trs, neck[0]])
	var nn: Array = []
	for k in range(neck.size()):
		var nm := "Neck%d" % (k + 1)
		var nxt: Vector3 = neck[k + 1] if k + 1 < neck.size() else head_p
		bones.append([nm, "Torso" if k == 0 else "Neck%d" % k, neck[k], nxt])
		nn.append(nm)
	bones.append(["Head", nn[nn.size() - 1], head_p, muzzle_p])
	if m.has("ear"):
		var ear: Array = m["ear"]
		bones.append(["EarL", "Head", ear[0], ear[1]])
		bones.append(["EarR", "Head", _mx(ear[0]), _mx(ear[1])])
	var tail: Array = m.get("tail", [])
	var tn: Array = []
	for k in range(maxi(0, tail.size() - 1)):
		var nm2 := "Tail%d" % (k + 1)
		bones.append([nm2, "Pelvis" if k == 0 else "Tail%d" % k, tail[k], tail[k + 1]])
		tn.append(nm2)

	var lx := float(m["lx"])
	var belly := float(m["belly"])
	var zr := float(m.get("zr", 0.20))
	var fz := float(m["fz"])
	var bz := float(m["bz"])
	var gates := {}
	for L: String in ["FL", "FR", "BL", "BR"]:
		var fore := L.begins_with("F")
		var sx := 1.0 if L.ends_with("L") else -1.0
		var z := fz if fore else bz
		var top_y := float(m["top_f" if fore else "top_b"])
		var mid_y := float(m["knee" if fore else "hock"])
		var ft_y := float(m.get("foot", 0.08))
		bones.append([L + "_Up", "Chest" if fore else "Pelvis", Vector3(sx * lx, top_y, z), Vector3(sx * lx, mid_y, z)])
		bones.append([L + "_Lo", L + "_Up", Vector3(sx * lx, mid_y, z), Vector3(sx * lx, ft_y, z)])
		bones.append([L + "_Ft", L + "_Lo", Vector3(sx * lx, ft_y, z), Vector3(sx * lx, 0.0, z + 0.06)])
		var box := AABB(Vector3(0.01 if sx > 0.0 else -5.0, -0.3, z - zr), Vector3(4.99, belly + 0.28, 2.0 * zr))
		for part: String in ["_Up", "_Lo", "_Ft"]:
			gates[L + part] = {"box": box}

	var sh_l: Vector3 = m.get("shoulder", Vector3(lx * 1.25, neck[0].y - 0.06, trs.z))
	var el_l: Vector3 = m.get("elbow", sh_l + Vector3(0.06, -0.26, 0.04))
	var wr_l: Vector3 = m.get("wrist", el_l + Vector3(0.02, -0.22, 0.10))
	var hd_l: Vector3 = m.get("hand", wr_l + Vector3(0.0, -0.06, 0.08))
	var torso_hw := float(m.get("torso_hw", maxf(0.16, sh_l.x * 0.78)))
	for sd: String in ["L", "R"]:
		var tag := "Arm" + sd
		var s_pt := sh_l if sd == "L" else _mx(sh_l)
		var e_pt := el_l if sd == "L" else _mx(el_l)
		var w_pt := wr_l if sd == "L" else _mx(wr_l)
		var h_pt := hd_l if sd == "L" else _mx(hd_l)
		bones.append([tag + "_Up", "Torso", s_pt, e_pt])
		bones.append([tag + "_Lo", tag + "_Up", e_pt, w_pt])
		bones.append([tag + "_Ft", tag + "_Lo", w_pt, h_pt])
		var ax_lo := torso_hw * 0.82 if sd == "L" else -6.0
		var ax_sz := 6.0 - torso_hw * 0.82
		var arm_box := AABB(Vector3(ax_lo, wst.y - 0.15, chs.z - 0.25), Vector3(ax_sz, 6.0, 5.0))
		for part2: String in ["_Up", "_Lo", "_Ft"]:
			gates[tag + part2] = {"box": arm_box}

	for tb: String in ["Pelvis", "Spine", "Chest"]:
		gates[tb] = {"box": AABB(Vector3(-5.0, belly - 0.10, -8.0), Vector3(10.0, wst.y - belly + 0.26, 16.0))}
	for ub: String in ["UpperSpine", "Torso"]:
		gates[ub] = {"box": AABB(Vector3(-torso_hw * 1.05, wst.y - 0.12, chs.z - 0.35), Vector3(2.1 * torso_hw, (neck[0] as Vector3).y - wst.y + 0.22, 4.0))}
	for hb2: String in nn + ["Head", "EarL", "EarR"]:
		gates[hb2] = {"box": AABB(Vector3(-torso_hw * 0.9, (neck[0] as Vector3).y - 0.10, chs.z - 0.25), Vector3(1.8 * torso_hw, 5.0, 5.0))}
	if not tn.is_empty():
		var tz := float((tail[0] as Vector3).z) + 0.04
		for tb2: String in tn:
			gates[tb2] = {"box": AABB(Vector3(-5.0, -5.0, -12.0), Vector3(10.0, 10.0, 12.0 + tz))}

	var spec := {
		"kind": "centaur", "bones": bones, "gates": gates,
		"neck": ["UpperSpine", "Torso"] + nn,
		"share": m.get("share", [0.45, 0.30, 0.25] if nn.size() == 1 else [0.40, 0.25, 0.20, 0.15]),
		"head": "Head", "muzzle": muzzle_p, "tail": tn,
		"leg_len": float(m.get("leg_len", m["top_b"])),
	}
	if m.has("hw") and bool(m.get("grow_masses", true)):
		spec["masses"] = _centaur_upright_masses(m, sh_l, el_l, torso_hw)
	for k2: String in ["gait", "cycle", "run_cycle", "stride", "duty", "run_duty", "run_stride_mul", "lift",
			"swing", "flex", "bob", "lean", "walk_crouch", "graze_y", "head_world", "bow_max",
			"third", "third_len", "crouch_drop", "rear_pitch", "tint", "mass_surface"]:
		if m.has(k2):
			spec[k2] = m[k2]
	return spec


static func _centaur_upright_masses(m: Dictionary, sh_l: Vector3, el_l: Vector3, torso_hw: float) -> Array:
	var out: Array = []
	var hw := float(m["hw"])
	var belly := float(m["belly"])
	var lx := float(m["lx"])
	var fz := float(m["fz"])
	var bz := float(m["bz"])
	var lr := float(m.get("leg_r", 0.04))
	var df := maxf(0.08, float(m.get("top_s", belly + 0.5)) - belly)
	var dh := maxf(0.08, float(m.get("top_h", belly + 0.5)) - belly)
	var chs: Vector3 = m["chest"]
	var trs: Vector3 = m["torso"]
	# Waist flare joining equine brisket/withers smoothly into upright humanoid ribcage
	out.append({"bones": ["Chest", "UpperSpine"], "blend": [0.25, 0.85],
		"pts": [chs + Vector3(0.0, -0.10 * df, -0.12 * df), chs.lerp(trs, 0.45), trs],
		"rx": [0.68 * hw, 0.85 * torso_hw, 0.78 * torso_hw],
		"rz": [0.36 * df, 0.72 * torso_hw, 0.62 * torso_hw]})
	for sd: String in ["L", "R"]:
		var sx := 1.0 if sd == "L" else -1.0
		var elbow_f := Vector3(sx * (lx + 0.012), belly - 0.07 * df, fz + 0.05 * df)
		out.append({"bones": ["Chest", "F" + sd + "_Up"], "blend": [0.35, 0.85],
			"pts": [Vector3(sx * hw * 0.62, belly + 0.74 * df, fz - 0.24 * df), Vector3(sx * hw * 0.80, belly + 0.30 * df, fz - 0.02 * df), elbow_f],
			"rx": [0.18 * hw, 0.30 * hw, lr * 1.5], "rz": [0.10 * df, 0.20 * df, lr * 1.7]})
		out.append({"bones": ["F" + sd + "_Up", "F" + sd + "_Lo"], "blend": [0.85, 1.0],
			"pts": [elbow_f, Vector3(sx * lx, float(m["knee"]), fz)], "rx": [lr * 1.5, lr * 1.3, lr * 0.95], "rz": [lr * 1.7, lr * 1.35, lr * 1.0]})
		var stifle := Vector3(sx * (lx + 0.015), belly - 0.14 * dh, bz + 0.20 * dh)
		out.append({"bones": ["Pelvis", "B" + sd + "_Up"], "blend": [0.3, 0.8],
			"pts": [Vector3(sx * hw * 0.55, belly + 0.82 * dh, bz - 0.20 * dh), Vector3(sx * hw * 0.80, belly + 0.40 * dh, bz - 0.05 * dh), stifle],
			"rx": [0.20 * hw, 0.36 * hw, lr * 1.7], "rz": [0.14 * dh, 0.30 * dh, lr * 2.0]})
		out.append({"bones": ["B" + sd + "_Up", "B" + sd + "_Lo"], "blend": [0.85, 1.0],
			"pts": [stifle, Vector3(sx * lx, float(m["hock"]), bz - 0.02)], "rx": [lr * 1.7, lr * 1.3, lr * 0.9], "rz": [lr * 2.0, lr * 1.5, lr * 1.0]})
		var s_pt := sh_l if sd == "L" else _mx(sh_l)
		var e_pt := el_l if sd == "L" else _mx(el_l)
		var arm_r := maxf(0.025, 0.24 * torso_hw)
		out.append({"bones": ["Torso", "Arm" + sd + "_Up"], "blend": [0.3, 0.82],
			"pts": [Vector3(sx * torso_hw * 0.65, s_pt.y + 0.03, s_pt.z), s_pt, s_pt.lerp(e_pt, 0.65)],
			"rx": [arm_r * 1.15, arm_r * 1.05, arm_r * 0.82], "rz": [arm_r * 1.15, arm_r * 1.0, arm_r * 0.82]})
	return out


## measures any terrestrial kits/fauna prototype (6-limbed hexapod/centaur, 4-limbed quadruped, or 2-limbed biped)
## directly off its vertex arrays, auto-detecting body plan, anatomical foot posture (digitigrade, unguligrade,
## tylopod, plantigrade, graviportal, sprawl), jaw, proboscis, and foot clearance extents
static func fit_proto(proto: Dictionary, opts := {}) -> Dictionary:
	var all_v := PackedVector3Array()
	var eye_v := PackedVector3Array()
	var mouth_v := PackedVector3Array()
	var mid_mouth_v := PackedVector3Array()
	var flesh_v := PackedVector3Array()
	var non_eye_surfs: Array = []
	var prob_surfs: Array = []
	var indexed_surf := -1
	var best_v := 0
	var best_hide_surf := -1
	var best_hide_v := 0
	var has_scale_or_amp := false
	var non_hide_fams := ["eye", "mouth", "horn", "hoof", "metal", "leather", "cloth", "wood", "rope", "strap", "saddle", "pack", "brass", "iron", "gold"]
	var surfs: Array = proto.get("surfaces", [])
	for si in range(surfs.size()):
		var S: Dictionary = surfs[si]
		var sfam := String(S["fam"]) if S.get("fam") != null else ""
		var is_hide := not (sfam in non_hide_fams)
		if sfam == "scale" or sfam.begins_with("sal"):
			has_scale_or_amp = true
		var arr: Array = S["arrays"]
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		all_v.append_array(V)
		if sfam == "eye":
			eye_v.append_array(V)
		else:
			non_eye_surfs.append(si)
			if sfam != "horn" and sfam != "hoof":
				prob_surfs.append(si)
			if sfam == "mouth":
				mouth_v.append_array(V)
				if V.size() >= 3:
					var par_m := _build_welded_islands(V, arr[Mesh.ARRAY_INDEX])
					var mx_min := {}
					var mx_max := {}
					for vi_m in range(V.size()):
						var rm := par_m[vi_m]
						var vmx := V[vi_m].x
						mx_min[rm] = minf(float(mx_min.get(rm, vmx)), vmx)
						mx_max[rm] = maxf(float(mx_max.get(rm, vmx)), vmx)
					for vi_m2 in range(V.size()):
						var rm2 := par_m[vi_m2]
						if float(mx_min[rm2]) < -0.002 and float(mx_max[rm2]) > 0.002:
							mid_mouth_v.append(V[vi_m2])
			elif is_hide and sfam != "chitin" and V.size() >= 3:
				var par_f := _build_welded_islands(V, arr[Mesh.ARRAY_INDEX])
				var fx_min := {}
				var fx_max := {}
				for vi_f in range(V.size()):
					var rf := par_f[vi_f]
					var vx := V[vi_f].x
					fx_min[rf] = minf(float(fx_min.get(rf, vx)), vx)
					fx_max[rf] = maxf(float(fx_max.get(rf, vx)), vx)
				for vi_f2 in range(V.size()):
					var rf2 := par_f[vi_f2]
					if float(fx_min[rf2]) < -0.003 and float(fx_max[rf2]) > 0.003:
						flesh_v.append(V[vi_f2])
		if arr[Mesh.ARRAY_INDEX] is PackedInt32Array:
			if V.size() > best_v:
				best_v = V.size()
				indexed_surf = si
			if is_hide and V.size() > best_hide_v:
				best_hide_v = V.size()
				best_hide_surf = si
	if best_hide_surf >= 0:
		indexed_surf = best_hide_surf
	var min_p := Vector3(INF, INF, INF)
	var max_p := Vector3(-INF, -INF, -INF)
	for v in all_v:
		min_p = min_p.min(v)
		max_p = max_p.max(v)
	var H := maxf(max_p.y - min_p.y, 0.1)
	var L := maxf(max_p.z - min_p.z, 0.1)
	var max_x := maxf(maxf(absf(min_p.x), absf(max_p.x)), 0.05)

	# 1. Central trunk profile near the midline
	var core_ys: Array[float] = []
	var z_core_lo := min_p.z + 0.28 * L
	var z_core_hi := max_p.z - 0.20 * L
	for v in all_v:
		if absf(v.x) < 0.18 * max_x and v.z >= z_core_lo and v.z <= z_core_hi:
			core_ys.append(v.y)
	core_ys.sort()
	var belly := min_p.y + 0.36 * H
	var back_top := min_p.y + 0.82 * H
	if core_ys.size() >= 10:
		belly = core_ys[int(core_ys.size() * 0.12)]
		back_top = core_ys[int(core_ys.size() * 0.90)]
	var trunk_d := maxf(0.06 * H, back_top - belly)
	var trunk_y := belly + 0.52 * trunk_d
	var flank_xs: Array[float] = []
	for v in all_v:
		if v.z >= z_core_lo and v.z <= z_core_hi and absf(v.y - trunk_y) < 0.30 * trunk_d:
			flank_xs.append(absf(v.x))
	flank_xs.sort()
	var trunk_hw := clampf(flank_xs[int(flank_xs.size() * 0.85)] if flank_xs.size() >= 8 else 0.28 * max_x, 0.10 * max_x, 0.85 * max_x)

	var opt_kind := String(opts.get("kind", ""))
	var hip_x := clampf(0.72 * trunk_hw, 0.11 * max_x, 0.72 * max_x)
	var limbs := {}
	var foot_ext := {}
	var limb_ground_y := {}
	var limb_ground_pitch := {}
	var fz := 0.25 * L
	var mz := 0.0
	var bz := -0.25 * L
	var kind := opt_kind
	var stance := String(opts.get("stance", ""))
	var auto_gait := ""

	# 2. Try 6-limbed island detection first (unless caller requested quad/biped), then terrestrial 4-leg / 2-leg fitter
	var hex_fit := {}
	if not (opt_kind in ["quad", "biped"]):
		hex_fit = _fit_left_limb_islands(surfs, min_p, max_p, H, L, max_x, belly, back_top, trunk_d, minf(trunk_hw, 0.46 * max_x))
	if not hex_fit.is_empty():
		var pose_centaur := bool(hex_fit["pose_centaur"])
		kind = opt_kind if opt_kind != "" else ("centaur" if pose_centaur else "hexapod")
		limbs = hex_fit["limbs"]
		foot_ext = hex_fit["foot_ext"]
		limb_ground_y = hex_fit.get("limb_ground_y", {})
		limb_ground_pitch = hex_fit.get("limb_ground_pitch", {})
		fz = float(hex_fit["fz"])
		mz = float(hex_fit["mz"])
		bz = float(hex_fit["bz"])
		hip_x = float(hex_fit["hip_x"])
	elif opt_kind in ["hexapod", "centaur"]:
		# Synthetic/welded 6-limbed fallback when caller explicitly requested hexapod or centaur
		var lat_thresh := maxf(0.46 * max_x, minf(trunk_hw, 0.46 * max_x) * 1.16)
		var lat_L := PackedVector3Array()
		var gnd_L := PackedVector3Array()
		var z_lat_lo := INF
		var z_lat_hi := -INF
		var z_gnd_lo := INF
		var z_gnd_hi := -INF
		var gnd_y_cap := min_p.y + maxf(0.05, 0.09 * H)
		var limb_y_cap := back_top + 0.15 * H
		for v in all_v:
			if v.x >= lat_thresh and v.y <= limb_y_cap:
				lat_L.append(v)
				z_lat_lo = minf(z_lat_lo, v.z)
				z_lat_hi = maxf(z_lat_hi, v.z)
				if v.y <= gnd_y_cap:
					gnd_L.append(v)
					z_gnd_lo = minf(z_gnd_lo, v.z)
					z_gnd_hi = maxf(z_gnd_hi, v.z)
		var z_lat_span := maxf(z_lat_hi - z_lat_lo, 0.05)
		var z_gnd_span := maxf(z_gnd_hi - z_gnd_lo, 0.0) if gnd_L.size() > 0 else 0.0
		var hip_y := belly + 0.38 * trunk_d
		if kind == "hexapod":
			var z1 := lerpf(z_gnd_lo, z_gnd_hi, 1.0 / 3.0)
			var z2 := lerpf(z_gnd_lo, z_gnd_hi, 2.0 / 3.0)
			var sums := {"B": Vector3.ZERO, "M": Vector3.ZERO, "F": Vector3.ZERO}
			var cnts := {"B": 0, "M": 0, "F": 0}
			for v in gnd_L:
				var r := "F" if v.z > z2 else ("M" if v.z > z1 else "B")
				sums[r] = (sums[r] as Vector3) + v
				cnts[r] = int(cnts[r]) + 1
			var ft_B: Vector3 = (sums["B"] as Vector3) / float(maxi(int(cnts["B"]), 1)) if int(cnts["B"]) > 0 else Vector3(0.82 * max_x, min_p.y + 0.02 * H, z_lat_lo)
			var ft_M: Vector3 = (sums["M"] as Vector3) / float(maxi(int(cnts["M"]), 1)) if int(cnts["M"]) > 0 else Vector3(0.88 * max_x, min_p.y + 0.02 * H, 0.5 * (z_lat_lo + z_lat_hi))
			var ft_F: Vector3 = (sums["F"] as Vector3) / float(maxi(int(cnts["F"]), 1)) if int(cnts["F"]) > 0 else Vector3(0.82 * max_x, min_p.y + 0.02 * H, z_lat_hi)
			bz = ft_B.z + 0.12 * z_gnd_span
			mz = ft_M.z
			fz = ft_F.z - 0.12 * z_gnd_span
			for pair_arr: Array in [["F", fz, ft_F], ["M", mz, ft_M], ["B", bz, ft_B]]:
				var row_k := String(pair_arr[0])
				var hz := float(pair_arr[1])
				var fp: Vector3 = pair_arr[2]
				var hip_p := Vector3(hip_x, hip_y, hz)
				var ank_p := Vector3(fp.x, maxf(min_p.y + 0.025 * H, fp.y + 0.015 * H), fp.z)
				var knee_p := Vector3(lerpf(hip_p.x, ank_p.x, 0.56), lerpf(ank_p.y, hip_p.y, 0.62) + 0.06 * H, lerpf(hip_p.z, ank_p.z, 0.50))
				var toe_p := Vector3(ank_p.x, min_p.y, ank_p.z + 0.04 * H)
				limbs[row_k] = [hip_p, knee_p, ank_p, toe_p]
		else:
			var sum_b := Vector3.ZERO
			for v in gnd_L:
				sum_b += v
			var ft_B2 := (sum_b / float(gnd_L.size())) if gnd_L.size() > 0 else Vector3(0.82 * max_x, min_p.y + 0.02 * H, min_p.z + 0.35 * L)
			var elev_L := PackedVector3Array()
			var ze_lo := INF
			var ze_hi := -INF
			var z_cut := (z_gnd_hi if gnd_L.size() > 0 else (min_p.z + 0.35 * L)) + 0.05 * z_lat_span
			for v in lat_L:
				if v.z > z_cut and v.y > min_p.y + 0.06 * H:
					elev_L.append(v)
					ze_lo = minf(ze_lo, v.z)
					ze_hi = maxf(ze_hi, v.z)
			var ze_mid := 0.5 * (ze_lo + ze_hi) if elev_L.size() > 0 else (ft_B2.z + 0.25 * L)
			var arm_m := _distal_tip(elev_L, ze_lo, ze_mid, Vector3(0.82 * max_x, belly + 0.10 * H, ft_B2.z + 0.22 * L))
			var arm_f := _distal_tip(elev_L, ze_mid, ze_hi + 0.01, Vector3(0.80 * max_x, belly + 0.25 * H, ft_B2.z + 0.44 * L))
			bz = clampf(ft_B2.z + 0.06 * L, min_p.z + 0.16 * L, max_p.z - 0.42 * L)
			fz = clampf(arm_f.z - 0.22 * L, bz + 0.18 * L, max_p.z - 0.18 * L)
			mz = 0.5 * (bz + fz)
			var hip_B := Vector3(hip_x, hip_y, bz)
			var ank_B := Vector3(ft_B2.x, maxf(min_p.y + 0.025 * H, ft_B2.y + 0.015 * H), ft_B2.z)
			var knee_B := Vector3(lerpf(hip_B.x, ank_B.x, 0.56), lerpf(ank_B.y, hip_B.y, 0.62) + 0.06 * H, lerpf(hip_B.z, ank_B.z, 0.50))
			limbs["B"] = [hip_B, knee_B, ank_B, Vector3(ank_B.x, min_p.y, ank_B.z + 0.04 * H)]
			for pair_e: Array in [["M", mz, arm_m], ["F", fz, arm_f]]:
				var rk := String(pair_e[0])
				var hz2 := float(pair_e[1])
				var tip_e: Vector3 = pair_e[2]
				var hip_e := Vector3(hip_x, hip_y + (0.08 * trunk_d if rk == "F" else 0.02 * trunk_d), hz2)
				var elb_e := hip_e.lerp(tip_e, 0.52) + Vector3(0.08 * max_x, -0.07 * H, -0.04 * L)
				var dir_e := (tip_e - elb_e).normalized()
				var wr_e := tip_e - dir_e * (0.05 * H)
				limbs[rk] = [hip_e, elb_e, wr_e, tip_e + dir_e * (0.02 * H)]
	else:
		var terr_fit := _fit_terrestrial_limbs(surfs, all_v, eye_v, flesh_v, min_p, max_p, H, L, max_x, belly, back_top, trunk_d, trunk_hw, has_scale_or_amp, opt_kind, stance)
		kind = String(terr_fit["kind"])
		stance = String(terr_fit["stance"])
		auto_gait = String(terr_fit["auto_gait"])
		limbs = terr_fit["limbs"]
		foot_ext = terr_fit["foot_ext"]
		fz = float(terr_fit["fz"])
		mz = 0.5 * (float(terr_fit["bz"]) + fz)
		bz = float(terr_fit["bz"])
		hip_x = float(terr_fit["hip_x"])

	# Refine central thorax height strictly between hind and fore hips so tall forward necks do not lift spine bones above the back
	var thorax_ys: Array[float] = []
	var tz_lo := bz - 0.08 * L
	var tz_hi := fz + 0.04 * L
	for v in all_v:
		if absf(v.x) < 0.20 * max_x and v.z >= tz_lo and v.z <= tz_hi:
			thorax_ys.append(v.y)
	if thorax_ys.size() >= 12:
		thorax_ys.sort()
		belly = thorax_ys[int(thorax_ys.size() * 0.12)]
		back_top = thorax_ys[int(thorax_ys.size() * 0.90)]
		trunk_d = maxf(0.06 * H, back_top - belly)
		trunk_y = belly + 0.52 * trunk_d
		var post_hi := (back_top - 0.04 * trunk_d) if (kind != "quad" or stance == "graviportal") else (belly + 0.48 * trunk_d)
		for rk_c: String in ["B", "M", "F"]:
			if limbs.has(rk_c):
				var lj_c: Array = limbs[rk_c]
				var hp_c: Vector3 = lj_c[0]
				hp_c.y = clampf(hp_c.y, belly + 0.06 * trunk_d, post_hi)
				lj_c[0] = hp_c

	# 3. Head, eyes, oral cleft (Jaw), proboscis (Prob1 -> Prob2), neck and tail along the sagittal midline
	var has_eyes := not eye_v.is_empty()
	var eye_y := trunk_y + 0.08 * H
	var eye_z := fz + 0.14 * L
	var eye_x := 0.35 * trunk_hw
	if has_eyes:
		var esy := 0.0
		var esz := 0.0
		eye_x = 0.015
		for ev in eye_v:
			esy += ev.y
			esz += ev.z
			eye_x = maxf(eye_x, absf(ev.x))
		eye_y = esy / float(eye_v.size())
		eye_z = esz / float(eye_v.size())
	var cranium_hw := maxf(eye_x * 1.24, 0.22 * trunk_hw) if has_eyes else (0.55 * trunk_hw)

	var sag_x := maxf(0.008, 0.08 * cranium_hw)
	var fwd_zs: Array[float] = []
	var rear_zs: Array[float] = []
	for v in all_v:
		if absf(v.x) < sag_x and v.z > fz and v.y < eye_y + 1.4 * cranium_hw:
			fwd_zs.append(v.z)
		if absf(v.x) < 0.35 * trunk_hw and v.z < bz:
			rear_zs.append(v.z)
	if fwd_zs.size() < 6:
		fwd_zs.clear()
		for v in all_v:
			if absf(v.x) < 0.35 * trunk_hw and v.z > fz:
				fwd_zs.append(v.z)
	fwd_zs.sort()
	rear_zs.sort()
	var muz_z := fwd_zs[int(fwd_zs.size() * 0.98)] if fwd_zs.size() >= 6 else max_p.z
	var muz_ys: Array[float] = []
	for v in all_v:
		if absf(v.x) < maxf(sag_x * 2.0, 0.22 * cranium_hw) and v.z >= muz_z - 0.05 * L and v.y < eye_y + 1.2 * cranium_hw:
			muz_ys.append(v.y)
	var muz_y := eye_y - 0.18 * cranium_hw if has_eyes else trunk_y
	if not muz_ys.is_empty():
		var sy := 0.0
		for yv in muz_ys:
			sy += yv
		muz_y = sy / float(muz_ys.size())

	var neck0_z := minf(fz + 0.04 * L, (eye_z - 0.35 * cranium_hw) if has_eyes else (max_p.z - 0.14 * L))
	var neck0 := Vector3(0.0, lerpf(trunk_y, back_top, 0.36), neck0_z)
	var muzzle_p := Vector3(0.0, muz_y, maxf(muz_z, neck0.z + 0.06 * L))
	if not has_eyes:
		eye_y = lerpf(neck0.y, muz_y + 0.05 * H, 0.56)
		eye_z = lerpf(neck0.z, muzzle_p.z, 0.52)
	var head_p := Vector3(0.0, maxf(eye_y, lerpf(neck0.y, eye_y, 0.78)), clampf(eye_z - 0.34 * cranium_hw, neck0.z + 0.015 * L, muzzle_p.z - 0.025 * L))
	var neck_pts: Array = [neck0]
	if head_p.y - back_top > 0.35 * trunk_d and head_p.distance_to(neck0) > 0.22 * H:
		neck_pts.append(neck0.lerp(head_p, 0.54) + Vector3(0.0, 0.03 * trunk_d, -0.02 * L))

	# Oral mucosa & lower-jaw chin landmarks (midline-spanning oral islands exclude paired lateral nostrils, commissures, and proboscis-tip nostrils)
	var oral_min := Vector3(INF, INF, INF)
	var oral_max := Vector3(-INF, -INF, -INF)
	var oral_n := 0
	for mv in mid_mouth_v:
		if absf(mv.x) < maxf(0.014, eye_x * 0.55) and mv.y < eye_y - 0.04 * cranium_hw and mv.y > min_p.y + 0.12 * H and mv.z > neck0.z - 0.10 * cranium_hw:
			oral_min = oral_min.min(mv)
			oral_max = oral_max.max(mv)
			oral_n += 1
	var has_oral := oral_n >= 4
	var chin_y := eye_y - 0.45 * cranium_hw
	var chin_ys: Array[float] = []
	var cz_lo := maxf(neck0.z, eye_z - 0.45 * cranium_hw)
	var cz_hi := oral_max.z + 0.16 * cranium_hw if has_oral else maxf(muzzle_p.z, eye_z + 0.90 * cranium_hw)
	var cy_floor := maxf(min_p.y + 0.12 * H, eye_y - 3.6 * cranium_hw)
	for v in all_v:
		if absf(v.x) < cranium_hw * 0.88 and v.z >= cz_lo and v.z <= cz_hi and v.y < eye_y and v.y > cy_floor:
			chin_ys.append(v.y)
	if not chin_ys.is_empty():
		chin_ys.sort()
		chin_y = chin_ys[int(chin_ys.size() * 0.06)]
	elif has_oral:
		chin_y = oral_min.y - 0.16 * cranium_hw
	var oral_y := (0.5 * (oral_min.y + oral_max.y) + 0.003) if has_oral else lerpf(chin_y, muz_y if has_eyes else eye_y, 0.52)
	oral_y = minf(oral_y, eye_y - 0.15 * maxf(eye_y - chin_y, 0.02 * H))

	# Detect fleshy midline proboscis extending past and drooping below the oral cavity (frost-trunker, badland-digger, jungle-mammoth, forest-tapir)
	var body_h_ref := maxf(back_top - min_p.y, 0.25 * H)
	var oral_ref_z := oral_max.z if has_oral else muzzle_p.z
	var prob_flesh := PackedVector3Array()
	var prob_max_z := -INF
	var prob_min_y := INF
	var prob_tip_acc := Vector3.ZERO
	var prob_tip_n := 0
	for fv in flesh_v:
		if absf(fv.x) < 0.48 * cranium_hw and fv.y < eye_y - 0.02 * cranium_hw and (fv.z > oral_ref_z + 0.22 * cranium_hw or (not has_oral and fv.z > eye_z + 0.35 * cranium_hw and fv.y < chin_y - 0.20 * body_h_ref)):
			prob_flesh.append(fv)
			prob_max_z = maxf(prob_max_z, fv.z)
			prob_min_y = minf(prob_min_y, fv.y)
	var has_prob := false
	var is_hang_prob := false
	var prob_pts: Array = []
	var allow_prob := (has_oral and ((prob_max_z - oral_ref_z) > 0.34 * cranium_hw or (oral_y - prob_min_y) > 0.55 * cranium_hw)) or (not has_oral and (chin_y - prob_min_y) > 0.28 * body_h_ref)
	if prob_flesh.size() >= 6 and allow_prob:
		var drop_heavy := (oral_y - prob_min_y) > maxf(prob_max_z - oral_ref_z, 0.0)
		for pv in prob_flesh:
			var is_tip := (pv.y <= prob_min_y + 0.22 * (oral_y - prob_min_y)) if drop_heavy else (pv.z >= prob_max_z - 0.25 * (prob_max_z - oral_ref_z))
			if is_tip:
				prob_tip_acc += pv
				prob_tip_n += 1
		var p_end := (prob_tip_acc / float(prob_tip_n)) if prob_tip_n > 0 else muzzle_p
		p_end.x = 0.0
		if p_end.y < oral_y - 0.08 * cranium_hw and p_end.y < chin_y + 0.15 * cranium_hw:
			has_prob = true
			is_hang_prob = drop_heavy
			var pr_z := (oral_ref_z + 0.05 * cranium_hw) if drop_heavy else ((oral_ref_z if has_oral else (eye_z + 0.55 * cranium_hw)) + maxf(0.15 * maxf(prob_max_z - oral_ref_z, 0.0), 0.20 * cranium_hw))
			var p_root := Vector3(0.0, lerpf(oral_y, eye_y, 0.24), pr_z)
			var p_mid := Vector3(0.0, lerpf(p_root.y, p_end.y, 0.48), lerpf(p_root.z, p_end.z, 0.72 if drop_heavy else 0.54))
			prob_pts = [p_root, p_mid, p_end]
			muzzle_p = p_end
			if kind == "quad" and stance == "" or (kind == "quad" and not opts.has("stance") and (oral_y - p_end.y) > 0.22 * body_h_ref):
				# Long hanging elephantine trunk with heavy body -> graviportal
				if trunk_hw / body_h_ref > 0.16:
					stance = "graviportal"
					auto_gait = "graviportal"

	var jaw_pts: Array = []
	if has_oral or (eye_y - chin_y > 0.022 * H):
		var j_z0: float = oral_min.z - 0.12 * cranium_hw if has_oral else lerpf(eye_z, muzzle_p.z, 0.22)
		var j_z1: float = (oral_max.z + 0.14 * cranium_hw) if has_oral else (((prob_pts[0] as Vector3).z - 0.04 * cranium_hw) if has_prob else lerpf(eye_z, muzzle_p.z, 0.90))
		if has_prob:
			j_z1 = minf(j_z1, (prob_pts[0] as Vector3).z - 0.02 * cranium_hw)
		j_z0 = clampf(j_z0, head_p.z - 0.10 * cranium_hw, j_z1 - 0.18 * cranium_hw)
		var j_hinge_y := oral_y if has_oral else lerpf(oral_y, eye_y, 0.28)
		var j_tip_y := lerpf(chin_y, oral_y, 0.36)
		jaw_pts = [Vector3(0.0, j_hinge_y, j_z0), Vector3(0.0, j_tip_y, maxf(j_z1, j_z0 + 0.025 * L))]

	var head_tip_z := (prob_pts[0] as Vector3).z if has_prob else (oral_max.z + 0.22 * cranium_hw if has_oral else muzzle_p.z)
	var head_tip := Vector3(0.0, maxf(muz_y, oral_y + 0.36 * maxf(eye_y - chin_y, 0.02 * H)) if not has_oral else maxf(eye_y - 0.06 * cranium_hw, oral_y + 0.36 * maxf(eye_y - chin_y, 0.02 * H)), maxf(head_tip_z, head_p.z + 0.025 * L))

	var tail_pts: Array = []
	var tail_tip_z := rear_zs[int(rear_zs.size() * 0.03)] if rear_zs.size() >= 6 else min_p.z
	if bz - tail_tip_z > 0.14 * L:
		var tr := Vector3(0.0, trunk_y - 0.04 * trunk_d, bz - 0.08 * L)
		var tt_ys: Array[float] = []
		for v in all_v:
			if absf(v.x) < 0.35 * trunk_hw and v.z <= tail_tip_z + 0.08 * L:
				tt_ys.append(v.y)
		var tty := tr.y - 0.06 * H
		if not tt_ys.is_empty():
			var sty := 0.0
			for yv2 in tt_ys:
				sty += yv2
			tty = sty / float(tt_ys.size())
		var tt := Vector3(0.0, tty, tail_tip_z)
		tail_pts = [tr, tr.lerp(tt, 0.5), tt]

	var hind_arr: Array = limbs["B"]
	var l1_hind := (hind_arr[1] as Vector3).distance_to(hind_arr[0] as Vector3)
	var hind_reach := l1_hind + (hind_arr[2] as Vector3).distance_to(hind_arr[1] as Vector3)
	var walk_reach := hind_reach
	if kind == "quad" and limbs.has("F"):
		var fore_arr: Array = limbs["F"]
		var fore_reach := (fore_arr[1] as Vector3).distance_to(fore_arr[0] as Vector3) + (fore_arr[2] as Vector3).distance_to(fore_arr[1] as Vector3)
		walk_reach = minf(hind_reach, fore_reach)
	# Proportionate stride & lift on stilt walkers and short-coxa/long-tibia mounts (Dunewalker l1/tot=0.245) so hips never over-swing
	var trunk_span := maxf(0.18, absf(fz - bz) if kind != "biped" else (0.55 * L))
	var femur_scale := clampf(l1_hind / maxf(0.35 * hind_reach, 0.05), 0.76, 1.0)
	var eff_reach := minf(walk_reach, sqrt(walk_reach * trunk_span * 1.18)) * femur_scale
	var stride_k := 0.36
	if kind == "biped":
		stride_k = 0.56
	elif kind == "quad":
		match stance:
			"digitigrade":
				stride_k = 0.48
			"unguligrade":
				stride_k = 0.46
			"tylopod":
				stride_k = 0.42
			"plantigrade":
				stride_k = 0.44 if auto_gait != "bound" else 0.54
			"graviportal":
				stride_k = 0.34
			"sprawl":
				stride_k = 0.44
	var m := {
		"kind": kind,
		"pelvis": Vector3(0.0, trunk_y, bz),
		"spine": Vector3(0.0, trunk_y + 0.02 * trunk_d, (0.5 * (bz + mz)) if kind in ["hexapod", "centaur"] else (0.5 * (bz + fz))),
		"mid_thorax": Vector3(0.0, trunk_y + 0.03 * trunk_d, mz),
		"chest": Vector3(0.0, trunk_y + 0.02 * trunk_d, fz),
		"neck": neck_pts,
		"head": head_p,
		"head_tip": head_tip,
		"muzzle": muzzle_p,
		"tail": tail_pts,
		"belly": belly,
		"lx": hip_x,
		"hw": trunk_hw,
		"top_s": back_top,
		"top_h": back_top,
		"leg_r": maxf(0.012, 0.11 * trunk_hw),
		"head_hw": maxf(maxf(0.88 * trunk_hw, cranium_hw * 1.92), 0.08),
		"jaw_hw": maxf(cranium_hw * 0.94, 0.045),
		"prob_hw": maxf(cranium_hw * 0.62, 0.036),
		"non_eye_surfs": non_eye_surfs,
		"prob_surfs": prob_surfs,
		"tail_hw": maxf(0.55 * trunk_hw, 0.06),
		"limbs": limbs,
		"foot_ext": foot_ext,
		"auto_splay": true,
		"leg_len": maxf(hind_reach, 0.12),
		"stride": stride_k * eff_reach,
		"lift": clampf((0.085 if kind == "biped" else (0.045 if stance == "graviportal" else 0.065)) * eff_reach, 0.018, 0.160),
		"cycle": clampf((0.88 if kind == "biped" else (1.18 if stance == "graviportal" else 0.98)) * sqrt(maxf(eff_reach, 0.20)), 0.42, 2.10),
		"graze_y": min_p.y + 0.08 * H,
		"head_world": (0.06 if is_hang_prob else 0.36) if has_prob else clampf(0.45 + 1.6 * (neck_pts[0] as Vector3).distance_to(head_p) / maxf(L, 0.25), 0.52, 1.15),
		"bow_max": (0.10 if is_hang_prob else 0.42) if has_prob else 1.55,
		"grow_masses": indexed_surf >= 0,
		"mass_surface": maxi(indexed_surf, 0),
	}
	if not limb_ground_y.is_empty():
		m["limb_ground_y"] = limb_ground_y
	if not limb_ground_pitch.is_empty():
		m["limb_ground_pitch"] = limb_ground_pitch
	if stance != "":
		m["stance"] = stance
	if auto_gait != "":
		m["gait"] = auto_gait
	if not jaw_pts.is_empty():
		m["jaw"] = jaw_pts
	if not prob_pts.is_empty():
		m["prob"] = prob_pts
	for ok: Variant in opts:
		m[String(ok)] = opts[ok]
	if String(m["kind"]) in ["quad", "biped"]:
		return terrestrial_spec(m)
	return hexapod_spec(m)


## extracts the 3 left limbs (B, M, F) of a 6-limbed hexapod/centaur and rejects 4-legged/2-legged meshes (even with ears/frills/packs)
static func _fit_left_limb_islands(surfs: Array, min_p: Vector3, max_p: Vector3, H: float, L: float, max_x: float, belly: float, back_top: float, trunk_d: float, trunk_hw: float) -> Dictionary:
	var lat_islands: Array = []
	var non_shaft_fams := ["horn", "hoof", "eye", "mouth", "metal", "leather", "cloth", "wood", "rope", "strap", "saddle", "pack", "brass", "iron", "gold"]
	for si in range(surfs.size()):
		var S: Dictionary = surfs[si]
		var sfam := String(S["fam"]) if S.get("fam") != null else ""
		var arr: Array = S["arrays"]
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var n := V.size()
		if n < 3:
			continue
		var parent := _build_welded_islands(V, arr[Mesh.ARRAY_INDEX])
		var comps := {}
		for vi in range(n):
			var r := parent[vi]
			if not comps.has(r):
				comps[r] = {"pts": [], "mn": V[vi], "mx": V[vi], "fam": sfam}
			var c: Dictionary = comps[r]
			(c["pts"] as Array).append(V[vi])
			c["mn"] = (c["mn"] as Vector3).min(V[vi])
			c["mx"] = (c["mx"] as Vector3).max(V[vi])
		for r in comps:
			var c2: Dictionary = comps[r]
			var mn: Vector3 = c2["mn"]
			var mx: Vector3 = c2["mx"]
			var pts: Array = c2["pts"]
			# Strictly left-of-midline islands below head-crest/feeler height and outside medial facial features
			if mn.x <= 0.004 * max_x or pts.size() < 18:
				continue
			if mn.y > back_top + 0.05 * H:
				continue
			if mx.x < 0.78 * trunk_hw and mn.z > max_p.z - 0.26 * L:
				continue
			lat_islands.append(c2)

	var shaft_cands: Array = []
	for c3_v: Variant in lat_islands:
		var c3: Dictionary = c3_v
		if String(c3.get("fam", "")) in non_shaft_fams:
			continue
		var mn: Vector3 = c3["mn"]
		var mx: Vector3 = c3["mx"]
		var pts: Array = c3["pts"]
		var diag := (mx - mn).length()
		# Reject flat floor foot-pads and distal outstretched palms/hands (hookstalker) while preserving wide stilt-walker shafts (dunewalker)
		if pts.size() < 36 or mx.x < maxf(0.40 * max_x, trunk_hw * 1.10) or mn.x > minf(0.58 * max_x, trunk_hw * 1.62) or mx.y < maxf(min_p.y + 0.22 * H, belly - 0.16 * trunk_d) or diag < 0.14 * H:
			continue
		var x_cut := mn.x + 0.28 * maxf(mx.x - mn.x, 1e-4)
		var y_prox_lo := mn.y + (0.38 * (mx.y - mn.y) if (mx.y - mn.y) > 0.16 * H else 0.0)
		var p_acc := Vector3.ZERO
		var p_cnt := 0
		var pz_lo := INF
		var pz_hi := -INF
		for v_v: Variant in pts:
			var v: Vector3 = v_v
			if v.x <= x_cut and v.y >= y_prox_lo:
				p_acc += v
				p_cnt += 1
				pz_lo = minf(pz_lo, v.z)
				pz_hi = maxf(pz_hi, v.z)
		if p_cnt == 0:
			for v_fb: Variant in pts:
				var v2: Vector3 = v_fb
				if v2.x <= x_cut:
					p_acc += v2
					p_cnt += 1
					pz_lo = minf(pz_lo, v2.z)
					pz_hi = maxf(pz_hi, v2.z)
		if p_cnt == 0 or (pz_hi - pz_lo) > 0.36 * L:
			continue
		var prox := p_acc / float(p_cnt)
		var max_r := 0.0
		for v_v2: Variant in pts:
			max_r = maxf(max_r, (v_v2 as Vector3).distance_to(prox))
		if max_r < 0.12 * H:
			continue
		var d_acc := Vector3.ZERO
		var d_cnt := 0
		var w_acc := Vector3.ZERO
		var w_cnt := 0
		for v_v3: Variant in pts:
			var v3: Vector3 = v_v3
			var dr3 := v3.distance_to(prox)
			if dr3 >= 0.88 * max_r:
				d_acc += v3
				d_cnt += 1
			if dr3 >= 0.68 * max_r and dr3 <= 0.83 * max_r:
				w_acc += v3
				w_cnt += 1
		var dist_p := (d_acc / float(d_cnt)) if d_cnt > 0 else mx
		var wrist_p := (w_acc / float(w_cnt)) if w_cnt >= 4 else prox.lerp(dist_p, 0.78)
		shaft_cands.append({
			"isl": c3, "prox": prox, "dist": dist_p, "wrist": wrist_p,
			"score": float(pts.size()) * max_r,
		})

	shaft_cands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["score"]) > float(b["score"]))
	var chosen: Array = []
	for sc_v: Variant in shaft_cands:
		var sc: Dictionary = sc_v
		var pz := float((sc["prox"] as Vector3).z)
		var sc_isl: Dictionary = sc["isl"]
		var sc_mid := 0.5 * ((sc_isl["mn"] as Vector3) + (sc_isl["mx"] as Vector3))
		var distinct := true
		for ch_v: Variant in chosen:
			var ch: Dictionary = ch_v
			var ch_isl: Dictionary = ch["isl"]
			var ch_box := AABB(ch_isl["mn"], (ch_isl["mx"] as Vector3) - (ch_isl["mn"] as Vector3)).grow(0.025 * H)
			var is_smaller_sub := (sc_isl["pts"] as Array).size() < int(0.65 * float((ch_isl["pts"] as Array).size()))
			if absf(pz - float((ch["prox"] as Vector3).z)) < 0.055 * L or (is_smaller_sub and ch_box.has_point(sc_mid)):
				distinct = false
				break
		if distinct:
			chosen.append(sc)
			if chosen.size() == 3:
				break
	if chosen.size() < 3:
		return {}

	# Sort proximal-Z ascending -> 0: B (hind), 1: M (middle), 2: F (front)
	chosen.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float((a["prox"] as Vector3).z) < float((b["prox"] as Vector3).z))
	var clusters: Array = [[], [], []]
	var sub_counts := [0, 0, 0]
	var shaft_set := {}
	for k in range(3):
		var pts_k: Array = (chosen[k]["isl"] as Dictionary)["pts"]
		(clusters[k] as Array).append_array(pts_k)
		shaft_set[chosen[k]["isl"]] = k

	# Two-pass sub-island attachment (shaft -> palm/foot -> claws/fingers)
	var pending: Array = []
	for isl_v: Variant in lat_islands:
		var isl: Dictionary = isl_v
		if not shaft_set.has(isl):
			pending.append(isl)
	for pass_i in range(2):
		var next_pending: Array = []
		for isl2_v: Variant in pending:
			var isl2: Dictionary = isl2_v
			var center := 0.5 * ((isl2["mn"] as Vector3) + (isl2["mx"] as Vector3))
			if center.x < 0.72 * trunk_hw:
				continue
			var isl_pts: Array = isl2["pts"]
			var istep := maxi(1, isl_pts.size() / 32)
			var best_k := 0
			var best_d2 := INF
			var sec_d2 := INF
			for k in range(3):
				var cl: Array = clusters[k]
				var kd2 := INF
				var step := maxi(1, cl.size() / 120)
				for ii in range(0, isl_pts.size(), istep):
					var pi_v: Vector3 = isl_pts[ii]
					for vi in range(0, cl.size(), step):
						var d2 := pi_v.distance_squared_to(cl[vi] as Vector3)
						if d2 < kd2:
							kd2 = d2
				if kd2 < best_d2:
					sec_d2 = best_d2
					best_d2 = kd2
					best_k = k
				elif kd2 < sec_d2:
					sec_d2 = kd2
			if pass_i == 0 and best_d2 > 0.45 * sec_d2:
				next_pending.append(isl2)
			else:
				(clusters[best_k] as Array).append_array(isl_pts)
				sub_counts[best_k] = int(sub_counts[best_k]) + 1
		pending = next_pending

	var row_names := ["B", "M", "F"]
	var limbs_out := {}
	var fext_out := {}
	var lgy_out := {}
	var lgp_out := {}
	var hip_xs := 0.0
	var is_elev_row := {"B": false, "M": false, "F": false}
	for k in range(3):
		var rk := String(row_names[k])
		var sh: Dictionary = chosen[k]
		var sh_pts: Array = (sh["isl"] as Dictionary)["pts"]
		var cl_pts: Array = clusters[k]
		var prox: Vector3 = sh["prox"]
		var dist_p: Vector3 = sh["dist"]
		var wrist_p: Vector3 = sh["wrist"]
		var cl_ymin := INF
		for v_c: Variant in cl_pts:
			cl_ymin = minf(cl_ymin, (v_c as Vector3).y)
		var elev := (cl_ymin - min_p.y) > 0.055 * H
		is_elev_row[rk] = elev
		var hx := clampf(prox.x, 0.45 * trunk_hw, 0.95 * trunk_hw)
		var hy := clampf(prox.y, belly + 0.08 * trunk_d, back_top - 0.04 * trunk_d)
		hip_xs += hx
		var hip_p := Vector3(hx, hy, prox.z)
		var ank_p := wrist_p if elev else dist_p
		var foot_cap_y := min_p.y + maxf(0.04, 0.045 * H)
		if not elev:
			var col_lo := min_p.y + maxf(0.025, 0.035 * H)
			var col_hi := min_p.y + maxf(0.085, 0.135 * H)
			var c_acc := Vector3.ZERO
			var c_cnt := 0
			var g_acc := Vector3.ZERO
			var g_cnt := 0
			for v_s2: Variant in sh_pts:
				var vs2: Vector3 = v_s2
				if vs2.y >= col_lo and vs2.y <= col_hi:
					c_acc += vs2
					c_cnt += 1
			for v_g: Variant in cl_pts:
				var vg: Vector3 = v_g
				if vg.y <= foot_cap_y:
					g_acc += vg
					g_cnt += 1
			var g_mid := (g_acc / float(g_cnt)) if g_cnt > 0 else dist_p
			var ank_ref := (c_acc / float(c_cnt)) if c_cnt >= 4 else g_mid.lerp(dist_p, 0.45)
			ank_p = Vector3(ank_ref.x, min_p.y + clampf(0.030 * H, 0.018, 0.095), ank_ref.z)
		# Measure knee/elbow bend from the shaft's mid-span excursion off the hip->ankle chord
		var chord := ank_p - hip_p
		var cl2 := maxf(chord.length_squared(), 1e-6)
		var k_pts := PackedVector3Array()
		var k_sc := PackedFloat32Array()
		for v_s: Variant in sh_pts:
			var v: Vector3 = v_s
			var t := (v - hip_p).dot(chord) / cl2
			if t >= 0.18 and t <= 0.82:
				var perp := v - (hip_p + chord * t)
				k_pts.append(v)
				k_sc.append(perp.length() + 0.35 * maxf(0.0, perp.y))
		var knee_p := hip_p.lerp(ank_p, 0.52) + Vector3(0.08 * max_x, 0.05 * H, 0.0)
		if k_pts.size() >= 6:
			var sorted_ks: Array[float] = []
			for sv in k_sc:
				sorted_ks.append(sv)
			sorted_ks.sort()
			var k_cut := sorted_ks[int(sorted_ks.size() * 0.85)]
			var k_acc := Vector3.ZERO
			var k_cnt := 0
			for i in range(k_pts.size()):
				if k_sc[i] >= k_cut:
					k_acc += k_pts[i]
					k_cnt += 1
			if k_cnt > 0:
				knee_p = k_acc / float(k_cnt)
				var kp_perp := knee_p - (hip_p + chord * clampf((knee_p - hip_p).dot(chord) / cl2, 0.0, 1.0))
				if kp_perp.length() < 0.025 * H:
					knee_p += Vector3(0.06 * max_x, 0.04 * H, 0.0)
		# Anterior/distal extremity of the foot/hand cluster (ahead of ankle and closer to ankle than hip) for toe/claw tip
		var r_hand := 0.52 * hip_p.distance_to(ank_p)
		var d_cand := PackedVector3Array()
		var d_sc := PackedFloat32Array()
		for v_t1: Variant in cl_pts:
			var vt1: Vector3 = v_t1
			var da2 := vt1.distance_squared_to(ank_p)
			if da2 < vt1.distance_squared_to(hip_p) and ((elev and da2 <= r_hand * r_hand) or (not elev and vt1.y <= foot_cap_y + 0.04 * H)):
				d_cand.append(vt1)
				d_sc.append((vt1.z - ank_p.z) + 0.25 * sqrt(da2))
		var toe_p := ank_p + Vector3(0.0, 0.0, 0.04 * H)
		if d_cand.size() >= 4:
			var sorted_ts: Array[float] = []
			for stv in d_sc:
				sorted_ts.append(stv)
			sorted_ts.sort()
			var t_cut := sorted_ts[int(sorted_ts.size() * 0.88)]
			var t_acc := Vector3.ZERO
			var t_cnt := 0
			for ti in range(d_cand.size()):
				if d_sc[ti] >= t_cut:
					t_acc += d_cand[ti]
					t_cnt += 1
			if t_cnt > 0:
				var raw_toe := t_acc / float(t_cnt)
				toe_p = Vector3(lerpf(ank_p.x, raw_toe.x, 0.35), raw_toe.y, maxf(raw_toe.z, ank_p.z + 0.02 * H))
		if not elev and toe_p.distance_to(ank_p) < 0.02 * H:
			toe_p = Vector3(ank_p.x, min_p.y, ank_p.z + 0.04 * H)
		limbs_out[rk] = [hip_p, knee_p, ank_p, toe_p]

		# Physical foot/hand envelope around ankle + exact grounded sole-contact height when an elevated centaur limb plants on y = min_p.y
		var f_mn := ank_p
		var f_mx := ank_p
		var f_cnt := 0
		var r_env := 0.36 * hip_p.distance_to(ank_p)
		var g_pitch_est := clampf(atan2(toe_p.y - ank_p.y, maxf(toe_p.z - ank_p.z, 1e-3)), -1.15, 0.75)
		var rot_est := Basis(Vector3.RIGHT, g_pitch_est)
		var shin_dir := (ank_p - knee_p).normalized()
		var min_rot_y := 0.0
		var has_rot_y := false
		for v_f: Variant in cl_pts:
			var vf: Vector3 = v_f
			var d_ank := vf.distance_to(ank_p)
			var in_foot := (vf.y <= foot_cap_y) if not elev else (d_ank <= r_env)
			if in_foot:
				if f_cnt == 0:
					f_mn = vf; f_mx = vf
				else:
					f_mn = f_mn.min(vf); f_mx = f_mx.max(vf)
				f_cnt += 1
			if elev and d_ank <= r_hand and (vf - ank_p).dot(shin_dir) >= -0.02 * H:
				var ry_rot := (rot_est * (vf - ank_p)).y
				if not has_rot_y or ry_rot < min_rot_y:
					min_rot_y = ry_rot
					has_rot_y = true
		if elev:
			var sole_drop := clampf(-min_rot_y if has_rot_y else (0.03 * H), 0.015 * H, 0.28 * H)
			lgy_out[rk] = min_p.y + sole_drop
			lgp_out[rk] = g_pitch_est
		else:
			lgy_out[rk] = ank_p.y
		var rx := maxf(0.5 * (f_mx.x - f_mn.x), 0.02 * H)
		var ry := maxf(0.5 * (f_mx.y - f_mn.y), 0.015 * H)
		var f_back := maxf(ank_p.z - f_mn.z, 0.02 * H)
		var f_fwd := maxf(f_mx.z - ank_p.z, 0.03 * H)
		fext_out[rk] = Vector4(rx, ry, f_back, f_fwd)

	# Guard against 4-legged quadrupeds with an elevated flank pack (B & F grounded, M elevated) or single-disc cranial ear/frill (B & M grounded, F single-island ear/frill)
	if bool(is_elev_row["B"]):
		return {}
	if not bool(is_elev_row["B"]) and bool(is_elev_row["M"]) and not bool(is_elev_row["F"]):
		return {}
	if not bool(is_elev_row["B"]) and not bool(is_elev_row["M"]) and bool(is_elev_row["F"]):
		var f_prox: Vector3 = (chosen[2] as Dictionary)["prox"]
		if int(sub_counts[2]) < 1 or f_prox.y > back_top - 0.08 * trunk_d:
			return {}

	# Cap elevated centaur hand extents by 1.15x hind foot so long curved fingers don't over-shrink 4-leg run stride
	if fext_out.has("B"):
		var hb_ext: Vector4 = fext_out["B"]
		for rk2: String in ["M", "F"]:
			if bool(is_elev_row[rk2]):
				var e2: Vector4 = fext_out[rk2]
				fext_out[rk2] = Vector4(minf(e2.x, hb_ext.x * 1.25), minf(e2.y, hb_ext.y * 1.25), minf(e2.z, hb_ext.z * 1.15), minf(e2.w, hb_ext.w * 1.15))

	return {
		"pose_centaur": bool(is_elev_row["F"]),
		"limbs": limbs_out,
		"foot_ext": fext_out,
		"limb_ground_y": lgy_out,
		"limb_ground_pitch": lgp_out,
		"bz": float(((limbs_out["B"] as Array)[0] as Vector3).z),
		"mz": float(((limbs_out["M"] as Array)[0] as Vector3).z),
		"fz": float(((limbs_out["F"] as Array)[0] as Vector3).z),
		"hip_x": hip_xs / 3.0,
	}


## chains left-side limb sub-islands (parasagittal or sprawling) into grounded 4-legged ("quad") or 2-legged ("biped")
## limb assemblies, detects foot posture (digitigrade, unguligrade, tylopod, plantigrade, graviportal, sprawl),
## and extracts anatomically faithful [hip, knee, ankle, toe] landmarks
static func _fit_terrestrial_limbs(surfs: Array, all_v: PackedVector3Array, eye_v: PackedVector3Array, _flesh_v: PackedVector3Array,
		min_p: Vector3, max_p: Vector3, H: float, L: float, max_x: float,
		belly: float, back_top: float, trunk_d: float, trunk_hw: float,
		has_scale_or_amp: bool, opt_kind: String, opt_stance: String) -> Dictionary:
	var body_h := maxf(back_top - min_p.y, 0.25 * H)
	var tack_fams := ["eye", "mouth", "hair", "metal", "leather", "cloth", "wood", "rope", "strap", "saddle", "pack", "brass", "iron", "gold"]
	var left_isls: Array = []
	for si in range(surfs.size()):
		var S: Dictionary = surfs[si]
		var sfam := String(S["fam"]) if S.get("fam") != null else ""
		if sfam in tack_fams:
			continue
		var arr: Array = S["arrays"]
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		if V.size() < 3:
			continue
		var par := _build_welded_islands(V, arr[Mesh.ARRAY_INDEX])
		var comps := {}
		for vi in range(V.size()):
			var r := par[vi]
			if not comps.has(r):
				comps[r] = {"pts": [], "mn": V[vi], "mx": V[vi], "fam": sfam}
			var c: Dictionary = comps[r]
			(c["pts"] as Array).append(V[vi])
			c["mn"] = (c["mn"] as Vector3).min(V[vi])
			c["mx"] = (c["mx"] as Vector3).max(V[vi])
		for r in comps:
			var c2: Dictionary = comps[r]
			var mn: Vector3 = c2["mn"]
			var mx: Vector3 = c2["mx"]
			var pts: Array = c2["pts"]
			# Asymmetric left-side primitives only (excludes symmetric midline torso/head/tail where mn.x + mx.x == 0)
			if pts.size() < 6 or (mn.x + mx.x) <= 0.04 * max_x or mn.x < -0.10 * max_x or mx.x < 0.03 * max_x:
				continue
			if mn.y > back_top + 0.04 * body_h:
				continue
			left_isls.append(c2)

	# Chain touching shaft islands first (excluding horn/hoof so wide antlers/tusks never bridge into forelegs), then attach hooves/claws
	var shaft_isls: Array = []
	var tip_isls: Array = []
	for isl_v: Variant in left_isls:
		var isl: Dictionary = isl_v
		var fm := String(isl["fam"])
		if fm == "horn" or fm == "hoof":
			tip_isls.append(isl)
		else:
			shaft_isls.append(isl)

	var ns := shaft_isls.size()
	var dsu := PackedInt32Array()
	dsu.resize(ns)
	for i in range(ns):
		dsu[i] = i
	var tol_join := maxf(0.030 * body_h, 0.014)
	var tol_join2 := tol_join * tol_join
	for i in range(ns):
		var bi: AABB = AABB(shaft_isls[i]["mn"], (shaft_isls[i]["mx"] as Vector3) - (shaft_isls[i]["mn"] as Vector3)).grow(tol_join)
		var pi_arr: Array = shaft_isls[i]["pts"]
		var step_i := maxi(1, pi_arr.size() / 48)
		for j in range(i + 1, ns):
			var r_i := i
			while dsu[r_i] != r_i:
				r_i = dsu[r_i]
			var r_j := j
			while dsu[r_j] != r_j:
				r_j = dsu[r_j]
			if r_i == r_j:
				continue
			var bj := AABB(shaft_isls[j]["mn"], (shaft_isls[j]["mx"] as Vector3) - (shaft_isls[j]["mn"] as Vector3))
			if not bi.intersects(bj):
				continue
			var pj_arr: Array = shaft_isls[j]["pts"]
			var step_j := maxi(1, pj_arr.size() / 48)
			var close := false
			for ii in range(0, pi_arr.size(), step_i):
				var p_a: Vector3 = pi_arr[ii]
				for jj in range(0, pj_arr.size(), step_j):
					if p_a.distance_squared_to(pj_arr[jj] as Vector3) <= tol_join2:
						close = true
						break
				if close:
					break
			if close:
				dsu[r_j] = r_i

	var raw_groups := {}
	for i in range(ns):
		var r_i := i
		while dsu[r_i] != r_i:
			r_i = dsu[r_i]
		if not raw_groups.has(r_i):
			raw_groups[r_i] = {
				"pts": [], "flesh_pts": [],
				"hoof_pts": [], "skin_pts": [],
				"mn": shaft_isls[i]["mn"], "mx": shaft_isls[i]["mx"],
			}
		var g: Dictionary = raw_groups[r_i]
		var pts_i: Array = shaft_isls[i]["pts"]
		var fm_i := String(shaft_isls[i]["fam"])
		(g["pts"] as Array).append_array(pts_i)
		(g["flesh_pts"] as Array).append_array(pts_i)
		if fm_i == "skin":
			(g["skin_pts"] as Array).append_array(pts_i)
		g["mn"] = (g["mn"] as Vector3).min(shaft_isls[i]["mn"])
		g["mx"] = (g["mx"] as Vector3).max(shaft_isls[i]["mx"])

	# Attach low hoof / claw islands (y <= min_p.y + 0.24 * body_h) to their nearest shaft group within 0.085 * body_h
	var g_keys: Array = raw_groups.keys()
	var tol_tip := maxf(0.085 * body_h, 0.03)
	var tol_tip2 := tol_tip * tol_tip
	for t_v: Variant in tip_isls:
		var t_isl: Dictionary = t_v
		var t_mn: Vector3 = t_isl["mn"]
		if t_mn.y > min_p.y + 0.24 * body_h:
			continue
		var t_pts: Array = t_isl["pts"]
		var t_fm := String(t_isl["fam"])
		var best_gk: Variant = null
		var best_d2 := tol_tip2
		var step_t := maxi(1, t_pts.size() / 24)
		for gk: Variant in g_keys:
			var g2: Dictionary = raw_groups[gk]
			var gb := AABB(g2["mn"], (g2["mx"] as Vector3) - (g2["mn"] as Vector3)).grow(tol_tip)
			if not gb.has_point(0.5 * (t_mn + (t_isl["mx"] as Vector3))):
				continue
			var gp: Array = g2["pts"]
			var step_g := maxi(1, gp.size() / 96)
			for ii in range(0, t_pts.size(), step_t):
				var pv: Vector3 = t_pts[ii]
				for jj in range(0, gp.size(), step_g):
					var d2 := pv.distance_squared_to(gp[jj] as Vector3)
					if d2 < best_d2:
						best_d2 = d2
						best_gk = gk
		if best_gk != null:
			var g_hit: Dictionary = raw_groups[best_gk]
			(g_hit["pts"] as Array).append_array(t_pts)
			if t_fm == "hoof":
				(g_hit["hoof_pts"] as Array).append_array(t_pts)
			g_hit["mn"] = (g_hit["mn"] as Vector3).min(t_mn)
			g_hit["mx"] = (g_hit["mx"] as Vector3).max(t_isl["mx"])

	# Filter for grounded limb assemblies (reaches floor <= min_p.y + 0.105 * body_h and rises >= min_p.y + 0.15 * body_h)
	var grounded: Array = []
	for gk2: Variant in g_keys:
		var g3: Dictionary = raw_groups[gk2]
		var mn3: Vector3 = g3["mn"]
		var mx3: Vector3 = g3["mx"]
		if (mn3.y - min_p.y) <= 0.105 * body_h and (mx3.y - min_p.y) >= 0.15 * body_h and (g3["pts"] as Array).size() >= 14:
			# Upper-limb centroid Z for reliable hind-to-fore ordering
			var gp3: Array = g3["flesh_pts"]
			var y_up_cut := lerpf(mn3.y, mx3.y, 0.58)
			var uz_acc := 0.0
			var uz_n := 0
			for v_u_v: Variant in gp3:
				var v_u: Vector3 = v_u_v
				if v_u.y >= y_up_cut:
					uz_acc += v_u.z
					uz_n += 1
			g3["up_z"] = (uz_acc / float(uz_n)) if uz_n > 0 else (0.5 * (mn3.z + mx3.z))
			grounded.append(g3)

	# If a compact crouching quadruped had forepaw & hindfoot touch near the floor, split its upper shafts along Z
	if grounded.size() == 1 and opt_kind != "biped":
		var g_one: Dictionary = grounded[0]
		var gp_one: Array = g_one["flesh_pts"]
		var up_zs: Array[float] = []
		var y_mid_one := min_p.y + 0.20 * body_h
		for vo_v: Variant in gp_one:
			var vo: Vector3 = vo_v
			if vo.y >= y_mid_one:
				up_zs.append(vo.z)
		up_zs.sort()
		var max_gap := 0.0
		var split_z := 0.0
		for ui in range(up_zs.size() - 1):
			var gap := up_zs[ui + 1] - up_zs[ui]
			if gap > max_gap:
				max_gap = gap
				split_z = 0.5 * (up_zs[ui] + up_zs[ui + 1])
		if up_zs.size() >= 12 and (up_zs[up_zs.size() - 1] - up_zs[0]) > 0.30 * L and max_gap > 0.09 * L:
			var g_b := {"pts": [], "flesh_pts": [], "hoof_pts": [], "skin_pts": [], "mn": Vector3(INF, INF, INF), "mx": Vector3(-INF, -INF, -INF)}
			var g_f := {"pts": [], "flesh_pts": [], "hoof_pts": [], "skin_pts": [], "mn": Vector3(INF, INF, INF), "mx": Vector3(-INF, -INF, -INF)}
			for vp_v: Variant in (g_one["pts"] as Array):
				var vp: Vector3 = vp_v
				var dst: Dictionary = g_f if vp.z >= split_z else g_b
				(dst["pts"] as Array).append(vp)
				dst["mn"] = (dst["mn"] as Vector3).min(vp)
				dst["mx"] = (dst["mx"] as Vector3).max(vp)
			for vfp_v: Variant in (g_one["flesh_pts"] as Array):
				var vfp: Vector3 = vfp_v
				((g_f if vfp.z >= split_z else g_b)["flesh_pts"] as Array).append(vfp)
			for vhp_v: Variant in (g_one["hoof_pts"] as Array):
				var vhp: Vector3 = vhp_v
				((g_f if vhp.z >= split_z else g_b)["hoof_pts"] as Array).append(vhp)
			for vsp_v: Variant in (g_one["skin_pts"] as Array):
				var vsp: Vector3 = vsp_v
				((g_f if vsp.z >= split_z else g_b)["skin_pts"] as Array).append(vsp)
			if (g_b["pts"] as Array).size() >= 10 and (g_f["pts"] as Array).size() >= 10:
				g_b["up_z"] = 0.5 * ((g_b["mn"] as Vector3).z + (g_b["mx"] as Vector3).z)
				g_f["up_z"] = 0.5 * ((g_f["mn"] as Vector3).z + (g_f["mx"] as Vector3).z)
				grounded = [g_b, g_f]

	# Monolithic welded-mesh fallback if no separate left limb islands exist
	if grounded.is_empty():
		var gnd_pts: Array = []
		var gz_min := INF
		var gz_max := -INF
		for v in all_v:
			if v.x > 0.04 * max_x and v.y <= min_p.y + 0.085 * body_h:
				gnd_pts.append(v)
				gz_min = minf(gz_min, v.z)
				gz_max = maxf(gz_max, v.z)
		var z_mid := 0.5 * (gz_min + gz_max) if not gnd_pts.is_empty() else (0.5 * (min_p.z + max_p.z))
		var gb_p: Array = []
		var gf_p: Array = []
		for vg2_v: Variant in gnd_pts:
			var vg2: Vector3 = vg2_v
			if vg2.z < z_mid - 0.05 * maxf(gz_max - gz_min, 0.1):
				gb_p.append(vg2)
			elif vg2.z > z_mid + 0.05 * maxf(gz_max - gz_min, 0.1):
				gf_p.append(vg2)
		if opt_kind == "biped" or gf_p.is_empty() or gb_p.is_empty():
			var use_p: Array = gnd_pts if not gnd_pts.is_empty() else [Vector3(0.5 * trunk_hw, min_p.y, z_mid)]
			var mn_w: Vector3 = use_p[0]
			var mx_w: Vector3 = use_p[0]
			for vw_v: Variant in use_p:
				var vw: Vector3 = vw_v
				mn_w = mn_w.min(vw); mx_w = mx_w.max(vw)
			mx_w.y = maxf(mx_w.y, belly + 0.25 * trunk_d)
			grounded = [{"pts": use_p, "flesh_pts": use_p, "hoof_pts": [], "skin_pts": [], "mn": mn_w, "mx": mx_w, "up_z": 0.5 * (mn_w.z + mx_w.z)}]
		else:
			for sub_p: Array in [gb_p, gf_p]:
				var mn_s: Vector3 = sub_p[0]
				var mx_s: Vector3 = sub_p[0]
				for vs_v: Variant in sub_p:
					var vs: Vector3 = vs_v
					mn_s = mn_s.min(vs); mx_s = mx_s.max(vs)
				mx_s.y = maxf(mx_s.y, belly + 0.25 * trunk_d)
				grounded.append({"pts": sub_p, "flesh_pts": sub_p, "hoof_pts": [], "skin_pts": [], "mn": mn_s, "mx": mx_s, "up_z": 0.5 * (mn_s.z + mx_s.z)})

	grounded.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["up_z"]) < float(b["up_z"]))
	# If >2 grounded islands somehow appeared, keep the largest two (hindmost & foremost)
	if grounded.size() > 2:
		grounded = [grounded[0], grounded[grounded.size() - 1]]

	var kind := opt_kind
	if kind == "":
		kind = "biped" if grounded.size() == 1 else "quad"
	if kind == "biped" and grounded.size() > 1:
		var best_g: Dictionary = grounded[0]
		for gg_v: Variant in grounded:
			var gg: Dictionary = gg_v
			if (gg["pts"] as Array).size() > (best_g["pts"] as Array).size():
				best_g = gg
		grounded = [best_g]
	elif kind == "quad" and grounded.size() == 1:
		var dup_f: Dictionary = (grounded[0] as Dictionary).duplicate(true)
		grounded.append(dup_f)

	# Measure foot-contact signals on hind (and fore) assembly to auto-classify stance when not overridden
	var g_hind: Dictionary = grounded[0]
	var g_fore: Dictionary = grounded[1] if grounded.size() > 1 else grounded[0]
	var hind_mx: Vector3 = g_hind["mx"]
	var leg_h_est := maxf(minf(hind_mx.y, back_top) - min_p.y, 0.12 * body_h)
	var sole_y := min_p.y + clampf(0.055 * body_h, 0.012, 0.085)
	var pad_y := min_p.y + clampf(0.036 * leg_h_est, 0.012, 0.052)
	var hoof_low := 0
	var skin_low := 0
	var flesh_sole_zmin := INF
	var flesh_sole_zmax := -INF
	var flesh_sole_xmin := INF
	var flesh_sole_xmax := -INF
	var shank_z_acc := 0.0
	var shank_z_n := 0
	for gp_chk: Dictionary in ([g_hind, g_fore] if kind == "quad" else [g_hind]):
		for vh_v: Variant in (gp_chk["hoof_pts"] as Array):
			var vh: Vector3 = vh_v
			if vh.y <= min_p.y + 0.16 * leg_h_est:
				hoof_low += 1
		for vs_v2: Variant in (gp_chk["skin_pts"] as Array):
			var vs2: Vector3 = vs_v2
			if vs2.y <= pad_y:
				skin_low += 1
	for vfh_v: Variant in (g_hind["flesh_pts"] as Array):
		var vfh: Vector3 = vfh_v
		if vfh.y <= sole_y:
			flesh_sole_zmin = minf(flesh_sole_zmin, vfh.z)
			flesh_sole_zmax = maxf(flesh_sole_zmax, vfh.z)
			flesh_sole_xmin = minf(flesh_sole_xmin, vfh.x)
			flesh_sole_xmax = maxf(flesh_sole_xmax, vfh.x)
		elif vfh.y >= min_p.y + 0.14 * body_h and vfh.y <= min_p.y + 0.28 * body_h:
			shank_z_acc += vfh.z
			shank_z_n += 1
	var fore_sole_zmin := INF
	var fore_sole_zmax := -INF
	for vff_v: Variant in (g_fore["flesh_pts"] as Array):
		var vff: Vector3 = vff_v
		if vff.y <= sole_y:
			fore_sole_zmin = minf(fore_sole_zmin, vff.z)
			fore_sole_zmax = maxf(fore_sole_zmax, vff.z)
	var hind_sole_len := maxf(0.0, flesh_sole_zmax - flesh_sole_zmin) if is_finite(flesh_sole_zmin) else 0.0
	var fore_sole_len := maxf(0.0, fore_sole_zmax - fore_sole_zmin) if is_finite(fore_sole_zmin) else hind_sole_len
	var hind_sole_w := maxf(0.0, flesh_sole_xmax - flesh_sole_xmin) if is_finite(flesh_sole_xmin) else 0.0
	var shank_z_mean := (shank_z_acc / float(shank_z_n)) if shank_z_n > 0 else (0.5 * (flesh_sole_zmin + flesh_sole_zmax))
	var heel_back := ((shank_z_mean - flesh_sole_zmin) / body_h) if is_finite(flesh_sole_zmin) else 0.0
	var eye_top := back_top
	for ev in eye_v:
		eye_top = maxf(eye_top, ev.y)

	var stance := opt_stance
	var auto_gait := ""
	if stance == "":
		if kind == "biped":
			stance = "digitigrade"
			auto_gait = "biped"
		else:
			var lat_splay := hind_mx.x / maxf(trunk_hw, 0.04)
			var low_belly := (belly - min_p.y) < 0.36 * body_h
			if (has_scale_or_amp and lat_splay > 1.20) or (lat_splay > 1.44 and low_belly and hoof_low == 0):
				stance = "sprawl"
				auto_gait = "sprawl"
			elif hoof_low >= 4:
				if skin_low >= 6:
					# Subunguligrade/tylopod cushion pad + nails: tall slender long-necked camelid -> tylopod; broad heavy barrel -> graviportal
					var tall_neck := (eye_top - back_top) > 0.16 * trunk_d and (trunk_hw / maxf(leg_h_est, 0.1)) < 0.36
					if tall_neck:
						stance = "tylopod"
						auto_gait = "pace"
					elif (trunk_hw / maxf(leg_h_est, 0.1)) >= 0.36 or (hind_sole_w / maxf(leg_h_est, 0.1)) > 0.22:
						stance = "graviportal"
						auto_gait = "graviportal"
					else:
						stance = "unguligrade"
						auto_gait = "walk"
				else:
					stance = "unguligrade"
					auto_gait = "walk"
			else:
				var is_hopper := hind_sole_len > 1.22 * maxf(fore_sole_len, 0.01) and L < 1.05
				if is_hopper:
					stance = "plantigrade"
					auto_gait = "bound"
				elif heel_back > 0.050:
					stance = "plantigrade"
					auto_gait = "amble"
				else:
					stance = "digitigrade"
					auto_gait = "stalk"
	else:
		match stance:
			"tylopod":
				auto_gait = "pace"
			"plantigrade":
				auto_gait = "amble"
			"graviportal":
				auto_gait = "graviportal"
			"sprawl":
				auto_gait = "sprawl"
			"digitigrade":
				auto_gait = "biped" if kind == "biped" else "stalk"
			_:
				auto_gait = "walk"

	# Extract posture-accurate [hip, knee, ankle, toe] and foot_ext per limb row
	var row_tags: Array = ["B"] if kind == "biped" else ["B", "F"]
	var limbs_out := {}
	var fext_out := {}
	var hip_xs := 0.0
	for ri in range(row_tags.size()):
		var rk := String(row_tags[ri])
		var grp: Dictionary = grounded[ri]
		var cl_pts: Array = grp["pts"]
		var fl_pts: Array = grp["flesh_pts"]
		var use_shaft: Array = fl_pts if fl_pts.size() >= 8 else cl_pts
		var g_mn: Vector3 = grp["mn"]
		var g_mx: Vector3 = grp["mx"]
		var hi_f := 0.66 if (kind == "biped" or stance == "graviportal") else 0.46
		var top_cap := minf(g_mx.y, belly + (hi_f + 0.04) * trunk_d)
		var bot_y := maxf(min_p.y, g_mn.y)
		var span_y := maxf(top_cap - bot_y, 0.08 * body_h)

		# 1. Proximal glenohumeral shoulder / acetabular hip socket (anchored below dorsal scapular/pelvic haunch crest)
		var hip_band_lo := bot_y + (0.68 if stance == "sprawl" else 0.72) * span_y
		var h_acc := Vector3.ZERO
		var h_cnt := 0
		for vh2_v: Variant in use_shaft:
			var vh2: Vector3 = vh2_v
			if vh2.y >= hip_band_lo and vh2.y <= top_cap + 0.04 * trunk_d:
				h_acc += vh2
				h_cnt += 1
		var raw_hip := (h_acc / float(h_cnt)) if h_cnt > 0 else Vector3(0.65 * trunk_hw, belly + 0.26 * trunk_d, float(grp["up_z"]))
		var hx := clampf(raw_hip.x, 0.14 * trunk_hw, 0.98 * maxf(trunk_hw, raw_hip.x))
		if stance == "sprawl":
			hx = clampf(raw_hip.x, 0.42 * trunk_hw, 1.05 * trunk_hw)
		var hy := clampf(raw_hip.y, belly + 0.06 * trunk_d, belly + hi_f * trunk_d)
		var hip_p := Vector3(hx, hy, raw_hip.z)
		hip_xs += hx
		var leg_h := maxf(hip_p.y - min_p.y, 0.08 * body_h)

		# 2. Grounded foot envelope & posture-specific ankle (_Ft head)
		var foot_cap_y := min_p.y + maxf(0.025, (0.12 if stance in ["unguligrade", "digitigrade"] else 0.085) * leg_h)
		var f_mn := Vector3(INF, INF, INF)
		var f_mx := Vector3(-INF, -INF, -INF)
		var f_acc := Vector3.ZERO
		var f_cnt := 0
		for vf_v: Variant in cl_pts:
			var vf: Vector3 = vf_v
			if vf.y <= foot_cap_y:
				f_mn = f_mn.min(vf)
				f_mx = f_mx.max(vf)
				f_acc += vf
				f_cnt += 1
		if f_cnt == 0:
			f_mn = Vector3(hx - 0.03 * body_h, min_p.y, hip_p.z - 0.03 * body_h)
			f_mx = Vector3(hx + 0.03 * body_h, min_p.y + 0.04 * body_h, hip_p.z + 0.05 * body_h)
			f_acc = 0.5 * (f_mn + f_mx)
			f_cnt = 1
		var f_mid := f_acc / float(f_cnt)
		var ank_y := min_p.y + clampf(0.085 * leg_h, 0.015, 0.14)
		var ank_z := f_mid.z
		var ank_x := f_mid.x
		match stance:
			"plantigrade":
				# Low posterior calcaneal ankle above heel so full heel-to-toe sole plants & rolls on _Ft
				ank_y = min_p.y + clampf(0.052 * leg_h, 0.012, 0.085)
				ank_z = lerpf(f_mn.z, f_mx.z, 0.28)
			"unguligrade":
				# Elevated fetlock/pastern above rigid hoof wall
				ank_y = min_p.y + clampf(0.115 * leg_h, 0.018, 0.18)
				ank_z = lerpf(f_mn.z, f_mx.z, 0.44)
			"tylopod":
				ank_y = min_p.y + clampf(0.082 * leg_h, 0.016, 0.14)
				ank_z = lerpf(f_mn.z, f_mx.z, 0.45)
			"graviportal":
				# Columnar subunguligrade cushion ankle centered over broad pad
				ank_y = min_p.y + clampf(0.068 * leg_h, 0.020, 0.15)
				ank_z = 0.5 * (f_mn.z + f_mx.z)
			"sprawl":
				ank_y = min_p.y + clampf(0.065 * leg_h, 0.010, 0.08)
				ank_z = lerpf(f_mn.z, f_mx.z, 0.36)
			_:
				# Digitigrade (biped tarso-phalangeal base or quad paw wrist/knuckle)
				ank_y = min_p.y + clampf((0.055 if kind == "biped" else 0.088) * leg_h, 0.012, 0.13)
				ank_z = lerpf(f_mn.z, f_mx.z, 0.36 if kind == "biped" else 0.42)
		# Measure shaft X/Z right at ank_y if vertices exist there so ankle sits centered inside the lower shank/fetlock
		var sh_ank_acc := Vector3.ZERO
		var sh_ank_n := 0
		for vsa_v: Variant in use_shaft:
			var vsa: Vector3 = vsa_v
			if absf(vsa.y - ank_y) <= 0.08 * leg_h:
				sh_ank_acc += vsa
				sh_ank_n += 1
		if sh_ank_n >= 4 and stance != "plantigrade":
			var sh_a := sh_ank_acc / float(sh_ank_n)
			ank_x = lerpf(ank_x, sh_a.x, 0.65)
			ank_z = lerpf(ank_z, sh_a.z, 0.55)
		var ank_p := Vector3(ank_x, ank_y, ank_z)

		# 3. Posture-accurate knee / hock / carpus / elbow (_Lo head)
		var chord := ank_p - hip_p
		var chord_len := maxf(chord.length(), 1e-4)
		var knee_y_frac := 0.48
		if kind == "biped":
			knee_y_frac = 0.48
		elif stance in ["unguligrade", "tylopod"]:
			knee_y_frac = 0.44 if rk == "B" else 0.40
		elif stance == "digitigrade":
			knee_y_frac = 0.44 if rk == "B" else 0.46
		var target_ky := lerpf(ank_p.y, hip_p.y, knee_y_frac)
		var mid_acc := Vector3.ZERO
		var mid_n := 0
		var mz_lo := INF
		var mz_hi := -INF
		var lat_max_pt := hip_p.lerp(ank_p, 0.5)
		var lat_max_x := -INF
		for vm_v: Variant in use_shaft:
			var vm: Vector3 = vm_v
			if absf(vm.y - target_ky) <= 0.14 * leg_h:
				mid_acc += vm
				mid_n += 1
				mz_lo = minf(mz_lo, vm.z)
				mz_hi = maxf(mz_hi, vm.z)
			if vm.y >= ank_p.y + 0.12 * leg_h and vm.y <= hip_p.y - 0.05 * leg_h and vm.x > lat_max_x:
				lat_max_x = vm.x
				lat_max_pt = vm
		var knee_p := (mid_acc / float(mid_n)) if mid_n >= 4 else hip_p.lerp(ank_p, 1.0 - knee_y_frac)
		var chord_at_ky := hip_p.lerp(ank_p, clampf((hip_p.y - knee_p.y) / maxf(hip_p.y - ank_p.y, 1e-4), 0.22, 0.78))
		if stance == "sprawl":
			# Wide lateral elbow/knee splay characteristic of reptiles & urodeles
			knee_p = lat_max_pt if lat_max_x > maxf(hip_p.x, ank_p.x) else (chord_at_ky + Vector3(0.16 * leg_h, 0.04 * leg_h, 0.0))
			knee_p.x = maxf(knee_p.x, maxf(hip_p.x, ank_p.x) + 0.10 * leg_h)
		elif kind == "biped":
			# Avian/theropod intertarsal hock always bends backward (-Z)
			knee_p.x = lerpf(chord_at_ky.x, knee_p.x, 0.5)
			knee_p.z = minf(knee_p.z, chord_at_ky.z - 0.085 * chord_len)
		else:
			# Parasagittal mammal: unguligrade/tylopod foreleg carpus flexes forward (+Z) while staying strictly inside the cannon cross-section
			knee_p.x = lerpf(chord_at_ky.x, knee_p.x, 0.35)
			var dz_k := knee_p.z - chord_at_ky.z
			var min_sag := 0.022 * chord_len if (rk == "F" and stance in ["unguligrade", "tylopod"]) else (0.055 * chord_len if stance == "graviportal" else 0.072 * chord_len)
			if rk == "F" and stance in ["unguligrade", "tylopod"]:
				knee_p.z = maxf(knee_p.z, chord_at_ky.z + min_sag)
				if mid_n >= 4 and mz_hi > mz_lo:
					var mpad := 0.18 * (mz_hi - mz_lo)
					knee_p.z = clampf(knee_p.z, maxf(chord_at_ky.z + 0.008 * chord_len, mz_lo + mpad), maxf(chord_at_ky.z + 0.012 * chord_len, mz_hi - mpad))
			elif absf(dz_k) < min_sag:
				var pref_sign := -1.0 if rk == "F" else (1.0 if stance in ["graviportal", "plantigrade"] else (-1.0 if dz_k <= 0.01 * chord_len else 1.0))
				knee_p.z = chord_at_ky.z + pref_sign * min_sag

		# 4. Distal toe tip (_Ft tip)
		var toe_z := maxf(f_mx.z, ank_p.z + 0.04 * leg_h)
		var toe_p := Vector3(lerpf(ank_p.x, 0.5 * (f_mn.x + f_mx.x), 0.5), min_p.y + 0.01 * leg_h, toe_z)
		limbs_out[rk] = [hip_p, knee_p, ank_p, toe_p]

		var rx := maxf(0.5 * (f_mx.x - f_mn.x), 0.02 * body_h)
		var ry := maxf(0.5 * (f_mx.y - f_mn.y), 0.015 * body_h)
		var f_back := maxf(ank_p.z - f_mn.z, 0.02 * body_h)
		var f_fwd := maxf(f_mx.z - ank_p.z, 0.03 * body_h)
		fext_out[rk] = Vector4(rx, ry, f_back, f_fwd)

	var bz_out := float(((limbs_out["B"] as Array)[0] as Vector3).z)
	var fz_out := float(((limbs_out["F"] as Array)[0] as Vector3).z) if kind == "quad" else (bz_out + 0.24 * L)
	if kind == "quad" and fz_out < bz_out + 0.08 * L:
		fz_out = bz_out + 0.16 * L
	return {
		"kind": kind,
		"stance": stance,
		"auto_gait": auto_gait,
		"limbs": limbs_out,
		"foot_ext": fext_out,
		"bz": bz_out,
		"fz": fz_out,
		"hip_x": hip_xs / float(row_tags.size()),
	}


static func _distal_tip(pts: PackedVector3Array, z_lo: float, z_hi: float, fallback: Vector3) -> Vector3:
	var sub := PackedVector3Array()
	var scores := PackedFloat32Array()
	for v in pts:
		if v.z >= z_lo and v.z <= z_hi:
			sub.append(v)
			scores.append(v.z + 0.4 * v.x)
	if sub.is_empty():
		return fallback
	var sorted_s: Array[float] = []
	for s in scores:
		sorted_s.append(s)
	sorted_s.sort()
	var cut := sorted_s[int(sorted_s.size() * 0.75)]
	var acc := Vector3.ZERO
	var cnt := 0
	for i in range(sub.size()):
		if scores[i] >= cut:
			acc += sub[i]
			cnt += 1
	return (acc / float(cnt)) if cnt > 0 else fallback
