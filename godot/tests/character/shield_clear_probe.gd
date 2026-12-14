extends SceneTree
## Whether a shield held in one hand keeps the forearm behind its board on a clip (the owner's review of 2026-12-14:
## "shield clipping (held L)", "shield clips arm during walk"). Each outfit is dressed as the Character Lab's Wardrobe
## tab dresses it, its hold kept, its clip stepped at 60 Hz; on every frame the forearm (elbow to wrist, a capsule of
## ARM_R) is taken into the shield's own frame (the GLB's: the board in its YZ plane, its face toward -X, its back at
## x = back) and measured:
##   pen    the most any forearm point within the board's radius lies in front of the board's back plus ARM_R (cm):
##          0 is clear, more is the arm through the board
##   frames the share of frames with any such point
##   body   the most a leg (thigh ARM_R*1.6, shin ARM_R*1.2) or the trunk (0.12) reaches into the board's slab (its back
##          to BOARD_FRONT in front of it) within its radius (cm): the board swung into the body
## --sweep: the same for a grid of the shield's turn in the hand (rotation y, z in degrees, the board moved out along
## its face by dx m), and the ten best printed, least change from the figure's own turn first among equals.
## Headless:  <godot> --headless --path godot -s res://tests/character/shield_clear_probe.gd -- \
##     --ids=historians.hsn_ink_hooksword_chronicler,fellgangs.wildcat_boast_hero [--clip=walk] [--secs=3] [--sweep]
## --all-shields: every outfit of the man holding a shield in one hand.
## Prints "SHIELD <id> <prop> pen <cm> frames <share> body <cm> rot <y> <z> ..." per outfit (the figure's own turn).
const StudioData := preload("res://krator/character_lab/studio_data.gd")
const ARM_R := 0.045
const BOARD_FRONT := 0.06

var ids: Array = []
var clip := "walk"
var secs := 3.0
var sweep := false
var all_shields := false


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--ids="):
			ids = Array(a.trim_prefix("--ids=").split(",", false))
		elif a.begins_with("--clip="):
			clip = a.trim_prefix("--clip=")
		elif a.begins_with("--secs="):
			secs = float(a.trim_prefix("--secs="))
		elif a == "--sweep":
			sweep = true
		elif a == "--all-shields":
			all_shields = true


func _bounds(m: Node3D) -> Array:
	# the board's radius about the grip axis (X) and its back (the largest x), in the GLB's frame
	# the back from the board's outer ring only (r > 0.6 of the radius): a grip, an enarme or a strap behind the boss is
	# where the forearm goes, not the board
	var r := 0.0
	var pts := []
	for mi_v: Variant in m.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		var to_m: Transform3D = m.global_transform.affine_inverse() * mi.global_transform if mi.is_inside_tree() else mi.transform
		for s in mi.mesh.get_surface_count():
			var arr: Array = mi.mesh.surface_get_arrays(s)
			for v: Vector3 in (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array):
				var p := to_m * v
				r = maxf(r, Vector2(p.y, p.z).length())
				pts.append(p)
	var back := -1e9
	for p: Vector3 in pts:
		if Vector2(p.y, p.z).length() > 0.6 * r:
			back = maxf(back, p.x)
	return [r, back]


func _pen(pts: Array, xf: Transform3D, rad: float, back: float) -> float:
	var inv := xf.affine_inverse()
	var worst := 0.0
	for p: Vector3 in pts:
		var q := inv * p
		if Vector2(q.y, q.z).length() < rad + ARM_R:
			worst = maxf(worst, back + ARM_R - q.x)
	return worst


func _body_pen(caps: Array, xf: Transform3D, rad: float, back: float) -> float:
	var inv := xf.affine_inverse()
	var worst := 0.0
	for cp: Array in caps:
		var a: Vector3 = cp[0]
		var b: Vector3 = cp[1]
		var r: float = cp[2]
		for i in 9:
			var q := inv * a.lerp(b, float(i) / 8.0)
			if Vector2(q.y, q.z).length() < rad + r * 0.5:
				var inside := minf(back + r - q.x, q.x - (back - BOARD_FRONT - r))
				worst = maxf(worst, inside)
	return worst


func _process(_dt: float) -> bool:
	var peoples_by_id: Dictionary = StudioData.build_peoples_by_id(StudioData.load_merged_peoples())
	var fig: KCharFigure = KratorSimCrowd.create_cached_figure("mpfb_male")
	fig.cloth = true
	root.add_child(fig)
	if all_shields:
		for pid: Variant in peoples_by_id.keys():
			var pp: Dictionary = peoples_by_id[pid]
			var om: Dictionary = (pp.get("outfits", {}) as Dictionary).get("male", {}) if pp.get("outfits") is Dictionary else {}
			for tid: Variant in om.keys():
				var o: Dictionary = om[tid] if om[tid] is Dictionary else {}
				var hd: Dictionary = o.get("hold", {}) if o.get("hold") is Dictionary else {}
				for sd: String in ["L", "R"]:
					var hid = hd.get(sd)
					if hid != null and String(fig.props.get(hid, {}).get("kind", "")) == "shield":
						ids.append("%s.%s" % [pid, tid])
						break
	var tot_pen := 0.0
	var tot_old := 0.0
	var tot_bpen := 0.0
	var tot_bold := 0.0
	var n_sh := 0
	for id_v: Variant in ids:
		var oid := str(id_v)
		var people := oid.get_slice(".", 0)
		var tier := oid.substr(people.length() + 1)
		var rec: Dictionary = KratorSimCrowd.build_cultural_record(11, fig.kit, people, tier)
		StudioData.apply_outfit_set_overrides(rec, peoples_by_id.get(people, {}) as Dictionary, "mpfb_male", tier)
		fig.apply(rec)
		if rec.has("hold"):
			fig.hold(rec["hold"])
		fig.play(clip)
		for side: String in ["L", "R"]:
			var pid = fig.held.get(side)
			if pid == null or String(fig.props.get(pid, {}).get("kind", "")) != "shield":
				continue
			var holder: Node3D = fig._holder(side)
			if holder.get_child_count() == 0:
				continue
			var m := holder.get_child(0) as Node3D
			var bd := _bounds(m)
			var arm: Array = fig.skel["hands"][side]["arm"]
			var gt: Transform3D = fig._grip_t(side)
			var own := m.transform
			var cands := [[own, 0.0, 0.0, 0.0]]
			# the turn before the review (21 / -11 degrees, 1.5 cm in), for comparison
			var sg0 := 1.0 if side == "L" else -1.0
			var b_old := Basis.from_euler(Vector3(0.0, sg0 * 0.36, -sg0 * 0.20), EULER_ORDER_XYZ)
			cands.append([Transform3D(b_old.scaled(m.scale), Vector3(-0.015 * sg0, 0.0, 0.0)), 21.0, -11.0, 0.0])
			if sweep:
				var sg := 1.0 if side == "L" else -1.0
				for ry in range(-70, 91, 10):
					for rz in range(-40, 41, 10):
						for dx: float in [0.0, 0.02, 0.04, 0.06]:
							var b := Basis.from_euler(Vector3(0.0, deg_to_rad(ry) * sg, deg_to_rad(rz) * sg), EULER_ORDER_XYZ)
							var t := Transform3D(b.scaled(m.scale), Vector3(-0.015 * sg, 0.0, 0.0) + b * Vector3(-dx, 0.0, 0.0))
							cands.append([t, float(ry), float(rz), dx])
			var pen := []
			var hit := []
			var bpen := []
			for c in cands.size():
				pen.append(0.0)
				hit.append(0)
				bpen.append(0.0)
			var sk := fig.skeleton
			var segs := []
			for nm: Array in [["LeftUpLeg", "LeftLeg", ARM_R * 1.6], ["LeftLeg", "LeftFoot", ARM_R * 1.2], ["RightUpLeg", "RightLeg", ARM_R * 1.6], ["RightLeg", "RightFoot", ARM_R * 1.2], ["Hips", "Spine2", 0.12]]:
				var ia := sk.find_bone(String(nm[0]))
				var ib := sk.find_bone(String(nm[1]))
				if ia >= 0 and ib >= 0:
					segs.append([ia, ib, float(nm[2])])
			var n := int(secs * 60.0)
			if all_shields:
				n = mini(n, 120)
			var frames := 0
			for f in n:
				fig._process(1.0 / 60.0)
				if f < 30:
					continue
				frames += 1
				var el: Vector3 = fig.skeleton.get_bone_global_pose(int(arm[1])).origin
				var wr: Vector3 = fig.skeleton.get_bone_global_pose(int(arm[2])).origin
				var pts := []
				for i in 7:
					pts.append(el.lerp(wr, float(i) / 6.0))
				var hx: Transform3D = fig.skeleton.get_bone_global_pose(int(arm[2])) * gt
				var caps := []
				for sg2: Array in segs:
					caps.append([sk.get_bone_global_pose(int(sg2[0])).origin, sk.get_bone_global_pose(int(sg2[1])).origin, float(sg2[2])])
				for c in cands.size():
					var pv := _pen(pts, hx * (cands[c][0] as Transform3D), float(bd[0]), float(bd[1]))
					pen[c] = maxf(float(pen[c]), pv)
					bpen[c] = maxf(float(bpen[c]), _body_pen(caps, hx * (cands[c][0] as Transform3D), float(bd[0]), float(bd[1])))
					if pv > 0.0:
						hit[c] = int(hit[c]) + 1
			var r0 := own.basis.get_euler(EULER_ORDER_XYZ)
			tot_pen += float(pen[0])
			tot_old += float(pen[1])
			tot_bpen += float(bpen[0])
			tot_bold += float(bpen[1])
			n_sh += 1
			print("SHIELD %s %s pen %.1f frames %.2f body %.1f old_pen %.1f old_body %.1f rot %.0f %.0f radius %.2f back %.3f" % [oid, pid, float(pen[0]) * 100.0, float(hit[0]) / maxf(1.0, frames), float(bpen[0]) * 100.0, float(pen[1]) * 100.0, float(bpen[1]) * 100.0, rad_to_deg(r0.y), rad_to_deg(r0.z), bd[0], bd[1]])
			if sweep:
				var order := range(2, cands.size())
				order.sort_custom(func(a: int, b2: int) -> bool:
					var ka := (float(pen[a]) + float(bpen[a])) * 100.0 + absf(float(cands[a][1])) * 0.02 + absf(float(cands[a][2])) * 0.02 + float(cands[a][3]) * 20.0
					var kb := (float(pen[b2]) + float(bpen[b2])) * 100.0 + absf(float(cands[b2][1])) * 0.02 + absf(float(cands[b2][2])) * 0.02 + float(cands[b2][3]) * 20.0
					return ka < kb)
				for i in mini(10, order.size()):
					var c2: int = order[i]
					print("  SWEEP ry %.0f rz %.0f dx %.2f pen %.1f frames %.2f body %.1f" % [cands[c2][1], cands[c2][2], cands[c2][3], float(pen[c2]) * 100.0, float(hit[c2]) / maxf(1.0, frames), float(bpen[c2]) * 100.0])
	if n_sh > 0:
		print("SHIELD_MEAN shields %d pen %.2f body %.2f old_pen %.2f old_body %.2f" % [n_sh, tot_pen / n_sh * 100.0, tot_bpen / n_sh * 100.0, tot_old / n_sh * 100.0, tot_bold / n_sh * 100.0])
	quit(0)
	return true
