extends SceneTree
# A crowd's children (KratorSimCrowd, KChar.small_child): a child's height for the years, a head larger for the body, the people's own
# children's clothes, and a figure that is dressed as a grown person again afterwards is as it was. Measured on the skinned vertices.
#   godot --headless --path godot --script res://tests/crowd_child_test.gd
const TOWNS := ["xanadu", "voth", "chichani", "loj", "jimjam"]
var passed := 0
var failed := 0


func ok(c: bool, what: String) -> void:
	if c:
		passed += 1
	else:
		failed += 1
	print(("  ok    " if c else "  FAIL  ") + what)


# {top, neck}: the crown's and the head joint's height over the lowest vertex, metres, at rest
func _measure(fig: KCharFigure) -> Dictionary:
	var sk := fig.skeleton
	var pose: Array = []
	for i in sk.get_bone_count():
		var p := Transform3D(Basis(sk.get_bone_rest(i).basis), sk.get_bone_pose_position(i) if i != fig._hips else sk.get_bone_rest(i).origin + ((fig.morph["d"] as Array)[i] as Vector3))
		var up := sk.get_bone_parent(i)
		pose.append((pose[up] as Transform3D) * p if up >= 0 else p)
	var lo := INF
	var hi := -INF
	for id: String in fig._live:
		var mi: MeshInstance3D = fig._live[id]
		if not mi.visible or str((mi.get_meta("part") as Dictionary)["role"]) != "base":
			continue
		var m: Array = []
		for k in mi.skin.get_bind_count():
			m.append((pose[mi.skin.get_bind_bone(k)] as Transform3D) * mi.skin.get_bind_pose(k))
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var b: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var w: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var per := b.size() / v.size()
			for q in range(0, v.size(), 3):
				var y := 0.0
				var tot := 0.0
				for j in per:
					var x := w[q * per + j]
					if x > 0.0:
						y += x * ((m[b[q * per + j]] as Transform3D) * v[q]).y
						tot += x
				if tot > 0.0:
					lo = minf(lo, y / tot)
					hi = maxf(hi, y / tot)
	var head := (pose[fig._head] as Transform3D).origin.y
	return {"top": (hi - lo) * fig.size, "head": (hi - head) * fig.size, "share": (hi - head) / (hi - lo)}


func _initialize() -> void:
	KratorSimCrowd._ensure_peoples()
	var none: Array = []
	for id: String in TOWNS:
		if KratorSimCrowd._peoples_by_id.has(id) and not (KratorSimCrowd._peoples_by_id[id] as Dictionary).has("children"):
			none.append(id)
	ok(none.is_empty(), "the towns' peoples have their children's wardrobe %s" % str(none))
	var outs: Dictionary = (KratorSimCrowd._peoples_by_id["xanadu"] as Dictionary).get("children", {}).get("outfits", {})
	for body: String in ["mpfb_male", "mpfb_female"]:
		var sex := body.trim_prefix("mpfb_")
		var fig := KratorSimCrowd.create_cached_figure(body)
		root.add_child(fig)
		var grown_spec := {"people": "xanadu", "tier": "town", "seed": 4242, "years": 35, "tall": 1.0}
		fig.apply(KratorSimCrowd._record_of(grown_spec, 0, fig.kit))
		var g := _measure(fig)
		ok(g["top"] > 1.5 and g["top"] < 1.95, "%s: a grown one stands %.2f m (head %.3f of it)" % [sex, g["top"], g["share"]])
		var last := 0.0
		var share := 1.0
		for years: int in [4, 6, 8, 10, 12]:
			var rec := KratorSimCrowd._record_of({"people": "xanadu", "tier": "town", "seed": 900 + years, "years": years, "age": float(years)}, 0, fig.kit)
			fig.apply(rec)
			fig.drop_unworn()
			var c := _measure(fig)
			var want: float = float(KChar.small_child(rec, fig.kit)["stature"]) * float(g["top"])
			ok(absf(float(c["top"]) - want) < 0.09 and float(c["top"]) > last and float(c["top"]) < float(g["top"]) * 0.93, "%s of %d: %.2f m (%.2f looked for)" % [sex, years, c["top"], want])
			ok(float(c["share"]) > float(g["share"]) * 1.02 and float(c["share"]) < share + 0.001, "%s of %d: the head is %.3f of the height" % [sex, years, c["share"]])
			last = c["top"]
			share = c["share"]
		var bad: Array = []
		for i in 40:
			var a: Dictionary = KratorSimCrowd._record_of({"people": "xanadu", "tier": "rich", "seed": i * 7919, "years": 4 + i % 9, "age": float(4 + i % 9)}, 0, fig.kit)["armour"]
			var hit := false
			for o: Dictionary in outs.get(sex, []):
				hit = hit or (o.get("torso") == a.get("torso") and o.get("legs") == a.get("legs") and o.get("feet") == a.get("feet"))
			if not hit or a.get("legs") == null or a.get("torso") == null:
				bad.append("%s/%s" % [a.get("torso"), a.get("legs")])
		ok(bad.is_empty(), "%s: 40 children in their own people's outfits %s" % [sex, str(bad.slice(0, 3))])
		fig.apply(KratorSimCrowd._record_of(grown_spec, 0, fig.kit))
		fig.drop_unworn()
		var g2 := _measure(fig)
		ok(absf(float(g2["top"]) - float(g["top"])) < 0.001 and absf(float(g2["share"]) - float(g["share"])) < 0.001, "%s: grown again, as before (%.3f m)" % [sex, g2["top"]])
		var kids := 0
		for id: String in fig._live:
			kids += int(id.ends_with("#kid"))
		ok(kids == 0, "%s: none of the child's meshes left on" % sex)
		fig.free()
	print("crowd_child_test: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)