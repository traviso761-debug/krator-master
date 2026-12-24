extends RefCounted
## The feet of a figure that is one model with bones and clips of its own (KratorSimCrowd.HeroGlbFigure: Phil). His clips held them tilted
## too, each clip by an angle of its own: he stood with his heels as much as 4 cm in the floor, or with the balls of his feet as much as 7 cm
## off it, and walked 2 to 3 cm up in the air. They are put right as everybody's are (KCharTread), under the names our bones have. And while one
## gives way to another his boots are kept out of the floor (KCharFigure does as much for the others).
##
## tests/character/feet_elsewhere_test.gd holds them to it.

const KCharTread := preload("res://krator/character/kchar_tread.gd")
const DEEP := 0.012              # metres: no deeper does a clip of his own have a boot that stands


## every clip of `player`, which moves `skeleton`: at rest that stands flat on the floor
static func put_right(player: AnimationPlayer, skeleton: Skeleton3D) -> void:
	var sk := _as_ours(skeleton)
	if sk.find_bone("LeftToeBase") >= 0 and sk.find_bone("RightToeBase") >= 0:
		for nm: String in player.get_animation_list():
			var a := player.get_animation(nm)
			var on := String(a.track_get_path(0)).get_slice(":", 0)
			for t in a.get_track_count():
				a.track_set_path(t, NodePath("Skeleton3D:" + _ours(String(a.track_get_path(t)).get_slice(":", 1))))
			if nm in KCharTread.WALKS:
				KCharTread.mend(nm, a, sk, {}, null)
			else:
				_untilt(a, sk)
				KCharTread.mend("own", a, sk, {"own": {"glb": "none/" + nm}}, null)
			for t in a.get_track_count():
				a.track_set_path(t, NodePath(on + ":" + skeleton.get_bone_name(sk.find_bone(String(a.track_get_path(t)).get_slice(":", 1)))))
	sk.free()


static func _ours(bone: String) -> String:
	return bone.trim_prefix("mixamorig_").trim_prefix("mixamorig:")


# the same bones at rest, but for the feet, which point ahead, as ours do: his are turned out by 28 degrees
static func _as_ours(skeleton: Skeleton3D) -> Skeleton3D:
	var sk := Skeleton3D.new()
	for b in skeleton.get_bone_count():
		sk.add_bone(_ours(skeleton.get_bone_name(b)))
		sk.set_bone_parent(b, skeleton.get_bone_parent(b))
		sk.set_bone_rest(b, skeleton.get_bone_rest(b))
	for side: String in ["Left", "Right"]:
		var foot := sk.find_bone(side + "Foot")
		var ball := sk.find_bone(side + "ToeBase")
		if foot >= 0 and ball >= 0:
			var at := sk.get_bone_global_rest(foot)
			var to := sk.get_bone_global_rest(ball).origin - at.origin
			var ahead := Transform3D(Basis(Vector3.UP, -atan2(to.x, to.z)) * at.basis, at.origin)
			sk.set_bone_rest(foot, sk.get_bone_global_rest(sk.get_bone_parent(foot)).affine_inverse() * ahead)
	return sk


# each foot, and its toes, turned flat by what they are out by for most of the time they are down
static func _untilt(a: Animation, sk: Skeleton3D) -> void:
	KCharTread._give_toes(a, sk)
	var legs := KCharTread._legs(a, sk, 1, true)
	if legs.is_empty():
		return
	KCharTread._find_down(legs, a.length / maxi(legs[0].foot.size() - 1, 1))
	for g: KCharTread.Leg in legs:
		var down := range(g.down.size()).filter(func(k: int) -> bool: return g.down[k] == 1)
		if down.is_empty():
			continue
		down.sort_custom(func(k: int, m: int) -> bool: return g.tilt[k].x < g.tilt[m].x)
		var foot: Array[Quaternion] = []
		var toes: Array[Quaternion] = []
		for k: int in down.slice(down.size() / 3, down.size() - down.size() / 3):
			foot.append(g.foot[k])
			toes.append(g.toes[k])
		# (a turn from rest, taken into the bone's own space)
		var by := g.foot_rest.inverse() * KCharTread._flat(foot) * g.foot_rest
		var toes_by := g.toes_rest.inverse() * KCharTread._flat(toes) * g.toes_rest
		for k in g.foot.size():
			a.track_set_key_value(g.tracks[2], k, (a.track_get_key_value(g.tracks[2], k) as Quaternion) * by)
			a.track_set_key_value(g.tracks[3], k, by.inverse() * (a.track_get_key_value(g.tracks[3], k) as Quaternion) * toes_by)


## the legs of `skeleton`, which stands at rest, for out_of_floor: each one's thigh, shin, foot and toes, the sole under heel and ball in the
## foot's own space, and the toes' end in theirs
static func legs_of(skeleton: Skeleton3D) -> Array:
	var out := []
	for side: String in ["Left", "Right"]:
		var leg := []
		for part: String in ["UpLeg", "Leg", "Foot", "ToeBase"]:
			for b in skeleton.get_bone_count():
				if _ours(skeleton.get_bone_name(b)) == side + part:
					leg.append(b)
		if leg.size() < 4:
			return []
		var foot := skeleton.get_bone_global_rest(leg[2])
		var toes := skeleton.get_bone_global_rest(leg[3])
		var ball := toes.origin * Vector3(1.0, 0.0, 1.0)
		var under := foot.origin * Vector3(1.0, 0.0, 1.0)
		var ahead := (ball - under).normalized()
		out.append(leg + [foot.affine_inverse() * (under - ahead * KCharTread.HEEL), foot.affine_inverse() * ball, toes.affine_inverse() * (ball + ahead * KCharTread.TOES)])
	return out


## a boot that the mix of two clips has in the floor comes up out of it: both with the whole body, for on bent knees alone those would jut
## out, and what is then left of one, or of its toes, on its own
static func out_of_floor(skeleton: Skeleton3D, legs: Array) -> void:
	var soles := []                  # how deep the soles are,
	var deep := []                   # and with their toes' ends
	for leg: Array in legs:
		var foot := skeleton.get_bone_global_pose(leg[2])
		soles.append(maxf(0.0, -DEEP - minf((foot * (leg[4] as Vector3)).y, (foot * (leg[5] as Vector3)).y)))
		deep.append(maxf(soles[-1], -DEEP - (skeleton.get_bone_global_pose(leg[3]) * (leg[6] as Vector3)).y))
	if deep.is_empty() or deep.max() == 0.0:
		return
	var up: float = soles.min()
	var hips := skeleton.get_bone_parent(legs[0][0])
	skeleton.set_bone_pose_position(hips, skeleton.get_bone_pose_position(hips) + Vector3(0.0, up, 0.0))
	for i in 2:
		if deep[i] > up:
			var thigh := skeleton.get_bone_global_pose(legs[i][0])
			var shin := skeleton.get_bone_global_pose(legs[i][1])
			var foot := skeleton.get_bone_global_pose(legs[i][2])
			var knee := (shin.origin - thigh.origin).slide((foot.origin - thigh.origin).normalized())      # (it goes its own way, or in a straight leg the foot's)
			var ahead := (foot.basis * ((legs[i][5] as Vector3) - (legs[i][4] as Vector3))).normalized()
			var turns := KCharTread.bend(thigh.origin, shin.origin, foot.origin, foot.origin + Vector3(0.0, deep[i] - up, 0.0),
				ahead.lerp(knee.normalized(), smoothstep(0.01, 0.03, knee.length())))
			var was := skeleton.get_bone_global_pose(hips).basis.get_rotation_quaternion()
			var now := [turns[0] * thigh.basis.get_rotation_quaternion(), turns[1] * turns[0] * shin.basis.get_rotation_quaternion(), foot.basis.get_rotation_quaternion()]
			for b in 3:
				skeleton.set_bone_pose_rotation(legs[i][b], (was.inverse() * (now[b] as Quaternion)).normalized())
				was = now[b]
