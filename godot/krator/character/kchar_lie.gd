extends RefCounted
## How one who stays down lies on the ground. A fall's clip leaves the body where its actor's lay: over the ground by a
## hand's breadth or some way in it, another way on each body, as often as not in a bridge on its shoulders and heels. A
## body thrown loose (KRagdoll) comes to rest with its head and its hands as far off. Here is worked out how the joints
## give for it to lie as one gone limp: the back and the neck go slack, the trunk comes down on both its ends, then the
## head, the legs and the arms sink (or rise) until they touch. Kept as turns of the joints, worked out once a fall (3 ms;
## 10 to 25 more for the first of a body or of a mod), and taken bit by bit:
##
##   KCharFigure._lie_down    a clip it stays down in: `fall`, then `bring_down` in every step
##   KRagdoll.go_limp         one thrown, once it has come to rest: `rest_as`, then `put`
##   settle                   one posed by its host and not stepped: laid at once
##
## What touches is the skin (`_skin`). The capsules the cloth and the arms are kept out of (skeleton.json colliders) are
## round where a back is flat: they lie up to 7 cm deeper.

const SINK := 0.008             # metres the flesh gives where it lies
const SOFT := 0.02              # ... and more by so much at a joint, by none SOFT_TO further out
const SOFT_TO := 0.1
const UPRIGHT := 0.65           # the way from the hips to the neck climbs more than this of its length: it sits or kneels
const LYING := 0.3              # ... less than this, and the hips are over the legs' lowest skin by less than ...
const LOW := 0.75               # ... so much of that length: it lies. One propped on arms or knees is only let down
const SLACK := {"Spine": 0.6, "Spine1": 0.6, "Spine2": 0.6, "Neck": 0.6, "Head": 0.4}     # of the way back to the rest pose
const TILT := 45.0              # degrees the trunk turns at most, lengthwise ...
const ROLL := 35.0              # ... and sideways: one lying on a side stays on it
const NECK := 35.0              # ... the neck, and the head on it
const LEG := 40.0
const KNEE := 45.0
const FOOT := [45.0, 20.0]      # a foot whose toes would hold the leg up points by so much, to so near the shin's line
const ARM := 80.0
const ELBOW := 100.0
const WRIST := 45.0
const TRUNK := ["Hips", "Spine", "Spine1", "Spine2", "LeftShoulder", "RightShoulder"]
const BEAST := {"DigiThigh": "UpLeg", "DigiShin": "Leg", "DigiHock": "Foot", "DigiPaw": "Foot"}     # a beast leg's joints turn as the leg's
const CORNERS := {"LeftUpLeg": 0.15, "RightUpLeg": 0.15, "LeftArm": 0.08, "RightArm": 0.08}     # what of the limbs it lies on too

const NEAR := [0.3, 1.1]        # radians a joint is from the clip's last pose: it takes all of its turn; none
const LIFT := 0.3               # metres it is raised out of the ground at most in the time a joint takes all of its turn

const SPOTS := [["Head", "Head"], ["Spine2", "Spine2"], ["Hips", "Hips"], ["LeftLeg", "RightLeg"], ["LeftFoot", "RightFoot"]]
const ASIDE := 0.2              # the ground is felt for under the middle of each of these, and so far to both its sides
const LEAN := 40.0              # degrees it leans with the ground at most
const LEDGE := 0.15             # ground so far off the slope of the rest is another level (a step, a drop): left out
const OTHER := 0.5              # ... and one that lies so far off all of it is on something else: a floor, a deck

const SECTORS := 12             # the skin's outermost points round a joint: one in each of so many directions ...
const SLICE := 0.045            # ... in every slice so thick along it (metres; a long limb: a quarter of its length)

static var _picked := {}        # "body|mesh" -> {joint: PackedVector3Array}, in the joint's space

var clip := ""                  # the fall it is of ("": a pose)
var turn := {}                  # joint -> the turn it takes after its clip's (in its own space)
var end := {}                   # joint -> its clip's own turn at the end
var loose := {}                 # those its clip has no track for (a fighter's fall: the collar bones, the hands, the toes)
var own := {}                   # joint -> its turn lying, for those no clip moves (a second pair of arms, beast legs)
var from := {}                  # ... and their turn as it fell
var shift := {}                 # joint -> where on its parent it was, and where it goes: one thrown on its feet has its posture's shifts still
var hips := Vector3.ZERO        # the way the hips go (in the skeleton's space)
var lies := false               # the clip ends in lying (else nothing is done)
var rests := false              # it is down, and nothing of it has further to go
var lean := Quaternion.IDENTITY # the skeleton's turn with the ground's slope, and how much higher the ground is there
var rise := 0.0

var G: Array[Transform3D] = []  # the joints, in the ground's frame: y out of it
var up := PackedInt32Array()    # their parents
var to := PackedVector3Array()  # where each is on its parent
var ix := {}                    # name -> joint
var P := {}                     # joint -> its skin
var fl := -SINK                 # the ground, as deep as the flesh gives
var _heavy := {}                # the trunk's and the head's skin: what lands heavily ...
var _deep := 0.0                # ... and how deep it lies in the end
var _k := PackedFloat32Array()  # how much of its turn each joint has taken
var _up := 0.0                  # how far it is raised out of the ground
var _put := {}                  # loose joint -> the turn it was given last, and the one it had before
var _was := {}
var _spots := PackedVector3Array()     # where it lies, in the skeleton's space
var _at := Transform3D(Basis(), Vector3(INF, INF, INF))     # where its node was when the ground was felt for


## how it lies at a clip's end. False when that is no lying down
func fall(fig: KCharFigure, of: String) -> bool:
	clip = of
	var a := fig.player.get_animation(of)
	if a == null:
		return false
	var q0 := _posed(fig)
	var h := fig._hips
	var rest := KChar._v(fig.skel["joints"][h]["t"])
	var hp := rest
	for nm: String in KCharFigure.LOOSE:       # (they go limp)
		loose[ix[nm]] = true
		q0[ix[nm]] = KChar._q(fig.skel["joints"][ix[nm]]["r"])
	for t in a.get_track_count():
		var path := a.track_get_path(t)
		var b := int(ix.get(String(path.get_subname(0)), -1)) if path.get_subname_count() > 0 else -1
		if b < 0:
			continue
		if a.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			q0[b] = a.rotation_track_interpolate(t, a.length)
			loose.erase(b)
		elif a.track_get_type(t) == Animation.TYPE_POSITION_3D and b == h:
			hp = a.position_track_interpolate(t, a.length)
	hp = rest + (hp - rest) * fig.hips_scale(of) + (fig.morph["d"][h] as Vector3)
	to = PackedVector3Array(fig.morph["t"] as Array)
	return _work(fig, q0, hp, Transform3D(Basis(), Vector3(0.0, -fig.skeleton.position.y / fig.size, 0.0)), true)


## how it lies from the pose it is in, on the ground there: `ground`, a point of the world -> the ground's height under it
func rest_as(fig: KCharFigure, ground: Callable) -> bool:
	var q0 := _posed(fig)
	for e: Array in fig.shifts():        # (the hunch of one on its feet is up to 16 cm of them: it goes, as the back goes slack)
		if shift.has(e[0]):
			continue
		shift[e[0]] = [fig.skeleton.get_bone_pose_position(e[0]), e[1]]
		if int(e[0]) < to.size():        # (not a cloth's own joint, held in its place over one of the body's)
			to[e[0]] = e[1]
	var hp := fig.skeleton.get_bone_pose_position(fig._hips)
	_stand(q0, Transform3D(Basis(q0[fig._hips]), hp))
	_feel_at(fig)
	var on := _ground(fig.skeleton.global_transform, ground)
	return _work(fig, q0, hp, Transform3D(Basis(_to(on[0])), on[1]), false)


## a body posed by its host and not stepped, laid on the ground where it is, at once
static func settle(fig: KCharFigure, ground: Callable) -> void:
	var L := new()
	upright(fig)
	if L.rest_as(fig, ground):
		L.put(fig, 1.0)
		fig.lying = true


## the skeleton as straight up as its node again (one taken off the slope it lies on: carried)
static func upright(fig: KCharFigure) -> void:
	fig.skeleton.basis = Basis.from_scale(Vector3.ONE * fig.size)
	if fig._lie != null:
		fig._lie.lean = Quaternion.IDENTITY
		fig._lie.rise = 0.0


## `k` of it on the pose the joints have
func put(fig: KCharFigure, k: float) -> void:
	var sk := fig.skeleton
	for b: int in turn:
		sk.set_bone_pose_rotation(b, (sk.get_bone_pose_rotation(b) * Quaternion.IDENTITY.slerp(turn[b], k)).normalized())
	for b: int in own:
		sk.set_bone_pose_rotation(b, (from[b] as Quaternion).slerp(own[b], k))
	for b: int in shift:
		sk.set_bone_pose_position(b, (shift[b][0] as Vector3).lerp(shift[b][1], k))
	sk.set_bone_pose_position(fig._hips, sk.get_bone_pose_position(fig._hips) + hips * k)


## this step of the fall: `let`, how far down it is; `give`, how much further a joint may go. Each joint takes its turn as
## the clip brings it near its last pose, the hips theirs as the trunk goes down, and on the way neither the trunk nor the
## head goes into the ground. `ended`: the clip is over
func bring_down(fig: KCharFigure, let: float, give: float, ended: bool) -> void:
	if not lies:
		return
	var sk := fig.skeleton
	if _k.is_empty():
		_k.resize(sk.get_bone_count())
		_k.fill(0.0)
	_lie_along(fig, let)
	rests = ended and let == 1.0
	for b: int in turn:
		var q := sk.get_bone_pose_rotation(b)
		if loose.has(b):                 # (nothing brings it near its end, or back to where it was a step ago)
			if q != _put.get(b):
				_was[b] = q
			_k[b] = move_toward(_k[b], let, give)
			_put[b] = (_was[b] as Quaternion).slerp(((end[b] as Quaternion) * (turn[b] as Quaternion)).normalized(), _k[b])
			sk.set_bone_pose_rotation(b, _put[b])
			_put[b] = sk.get_bone_pose_rotation(b)
			rests = rests and _k[b] == 1.0
			continue
		var k := move_toward(_k[b], let * (1.0 - smoothstep(NEAR[0], NEAR[1], q.angle_to(end[b]))), give)
		_k[b] = k
		rests = rests and k == 1.0
		if k > 0.0:
			sk.set_bone_pose_rotation(b, (q * Quaternion.IDENTITY.slerp(turn[b], k)).normalized())
	var hp := sk.get_bone_pose_position(fig._hips) + (hips + Vector3(0.0, rise, 0.0)) * let
	sk.set_bone_pose_position(fig._hips, hp)
	if rests and _up == 0.0:
		return
	var low := INF
	for b: int in _heavy:
		for p in fig._gp(b) * (_heavy[b] as PackedVector3Array):
			low = minf(low, p.y)
	var under := rise * let - fig.skeleton.position.y / fig.size - SINK - _deep - low
	_up = move_toward(_up, under if under > 0.001 else 0.0, give * LIFT / fig.size)
	rests = rests and _up == 0.0
	sk.set_bone_pose_position(fig._hips, hp + Vector3(0.0, _up, 0.0))


## the limbs no clip moves go limp with it, from the pose the step gave them; in the light step, which gives them none
## (`posed` false), from the one they had when it fell
func bring_own(fig: KCharFigure, let: float, posed: bool) -> void:
	if posed and let <= 0.0:
		return
	for b: int in own:
		var q: Quaternion = fig.skeleton.get_bone_pose_rotation(b) if posed else from[b]
		fig.skeleton.set_bone_pose_rotation(b, q.slerp(own[b], let))


## up again: as straight as its node, the limbs no clip moves as they were
func let_go(fig: KCharFigure) -> void:
	if lies:
		upright(fig)
		bring_own(fig, 0.0, false)


## along the ground's slope, where its host tells of one (KCharFigure.ground): felt for again when its node has been moved
func _lie_along(fig: KCharFigure, let: float) -> void:
	if fig.ground.is_valid() and fig.is_inside_tree() and not fig.global_transform.is_equal_approx(_at):
		_at = fig.global_transform
		var on := _ground(_at * Transform3D(Basis.from_scale(Vector3.ONE * fig.size), fig.skeleton.position), fig.ground)
		var higher := (on[1] as Vector3).dot(on[0]) + fig.skeleton.position.y / fig.size
		var is_on := absf(higher) * fig.size < OTHER
		lean = _to(on[0]) if is_on else Quaternion.IDENTITY
		rise = higher if is_on else 0.0
	if lean != Quaternion.IDENTITY:
		fig.skeleton.basis = Basis(Quaternion.IDENTITY.slerp(lean, let)).scaled(Vector3.ONE * fig.size)


## the turn that takes straight up to `n`
static func _to(n: Vector3) -> Quaternion:
	return Quaternion(Vector3.UP, n) if n.y < 0.99999 else Quaternion.IDENTITY


func _feel_at(fig: KCharFigure) -> void:
	_spots.clear()
	var along := G[ix["Head"]].origin - G[ix["LeftFoot"]].origin.lerp(G[ix["RightFoot"]].origin, 0.5)
	var side := Vector3(along.z, 0.0, -along.x).normalized() * ASIDE / fig.size
	for s: Array in SPOTS:
		var p := G[ix[s[0]]].origin.lerp(G[ix[s[1]]].origin, 0.5)
		_spots.append_array([p, p + side, p - side])


## the ground where it lies, in the skeleton's space (`W`: the skeleton in the world): [out of it, a point of it]. The
## plane nearest to all it feels there, but for another level's
func _ground(W: Transform3D, ground: Callable) -> Array:
	var pts := PackedVector3Array()
	for s in _spots:
		var p := W * s
		pts.append(Vector3(p.x, float(ground.call(p)), p.z))
	var n := Vector3.UP
	var mid := Vector3.ZERO
	while true:
		mid = Vector3.ZERO
		for p in pts:
			mid += p / pts.size()
		var xx := 0.0
		var xz := 0.0
		var zz := 0.0
		var xy := 0.0
		var zy := 0.0
		for p in pts:
			var d := p - mid
			xx += d.x * d.x
			xz += d.x * d.z
			zz += d.z * d.z
			xy += d.x * d.y
			zy += d.z * d.y
		var det := xx * zz - xz * xz
		n = Vector3(-(xy * zz - zy * xz) / det, 1.0, -(zy * xx - xy * xz) / det).normalized() if det > 1e-6 else Vector3.UP
		var worst := -1
		var off := LEDGE
		for i in pts.size():
			var o := absf((pts[i] - mid).dot(n))
			if o > off:
				off = o
				worst = i
		if worst < 0 or pts.size() <= 6:
			break
		pts.remove_at(worst)
	var steep := Vector3.UP.angle_to(n)
	if steep > deg_to_rad(LEAN):
		n = Vector3.UP.slerp(n, deg_to_rad(LEAN) / steep)
	return [(W.basis.inverse() * n).normalized(), W.affine_inverse() * mid]


# ---- how the joints give ----

## the joints' turns and places as they are, their parents and names
func _posed(fig: KCharFigure) -> Array[Quaternion]:
	var J: Array = fig.skel["joints"]
	var q0: Array[Quaternion] = []
	q0.resize(J.size())
	up.resize(J.size())
	to.resize(J.size())
	for b in J.size():
		q0[b] = fig.skeleton.get_bone_pose_rotation(b)
		to[b] = fig.skeleton.get_bone_pose_position(b)
		up[b] = int(J[b]["parent"])
		ix[String(J[b]["name"])] = b
	return q0


## for the pose of these turns, the hips at hp, on the ground `on` (a frame in the skeleton's space). `may_sit`: it may be
## a clip that ends sitting, or propped on the arms
func _work(fig: KCharFigure, q0: Array[Quaternion], hp: Vector3, on: Transform3D, may_sit: bool) -> bool:
	var J: Array = fig.skel["joints"]
	var h := fig._hips
	# (the second arms do as the first in a fall: KCharFigure._arms2)
	if fig.four_arms:
		for L: Dictionary in fig._low:
			own[L["d"]] = 0
			q0[L["d"]] = ((L["rest"] as Quaternion) * (L["rest_s"] as Quaternion).inverse() * q0[L["s"]]).normalized()
	var root := on.affine_inverse() * Transform3D(Basis(q0[h]), hp)
	_stand(q0, root)
	var back := G[ix["Neck"]].origin - G[h].origin
	var climb := back.normalized().y
	if climb > UPRIGHT and may_sit:
		return false
	P = _skin(fig)
	if P.is_empty():
		return false
	lies = true
	for nm: String in TRUNK + ["Neck", "Head"]:
		if P.has(ix[nm]):
			_heavy[ix[nm]] = P[ix[nm]]
	var low := INF
	var legs := INF                      # (not the arms: a clip's may end in the ground, and it lies for all that)
	for b: int in P:
		var nm := String(J[b]["name"])
		for p in G[b] * (P[b] as PackedVector3Array):
			low = minf(low, p.y)
			if not nm.contains("Arm") and not nm.contains("Hand"):
				legs = minf(legs, p.y)
	if may_sit and (climb > LYING or G[h].origin.y - legs > LOW * back.length()):
		_feel_at(fig)
		_at_home(on)
		hips = on.basis * Vector3(0.0, fl - low, 0.0)
		own.clear()
		return true
	var q := q0.duplicate()
	for nm: String in SLACK:
		q[ix[nm]] = q0[ix[nm]].slerp(KChar._q(J[ix[nm]]["r"]), SLACK[nm])
	_stand(q, root)
	_trunk(h)
	_let_down("Neck", "Head", NECK, 0.05, 0.5)
	_let_down("Head", "Head", NECK, 0.05)
	for s: String in ["Left", "Right"]:
		if fig._dg.is_empty():
			_leg(s, "Right" if s == "Left" else "Left")
			continue
		_beast(fig, s)
		for nm: String in BEAST:
			own[ix[s + nm]] = 0
	for s: String in ["Left", "Right", "Left2", "Right2"] if fig.four_arms else ["Left", "Right"]:
		_arm(s)
	_feel_at(fig)
	_at_home(on)
	for b in J.size():
		var par := on.basis.inverse() if up[b] < 0 else G[up[b]].basis
		var is_q := (par.inverse() * G[b].basis).get_rotation_quaternion()
		if own.has(b):
			own[b] = is_q
			from[b] = fig.skeleton.get_bone_pose_rotation(b)
			continue
		var by := (q0[b].inverse() * is_q).normalized()
		if absf(by.w) < 0.99999 or loose.has(b):
			turn[b] = by if by.w >= 0.0 else -by
			end[b] = q0[b]
	hips = on * G[h].origin - hp
	for b: int in _heavy:
		for p in G[b] * (_heavy[b] as PackedVector3Array):
			_deep = maxf(_deep, fl - p.y)
	return true


## where it lies, in the skeleton's space
func _at_home(on: Transform3D) -> void:
	_spots = on * _spots


func _stand(q: Array[Quaternion], root: Transform3D) -> void:
	G.resize(q.size())
	for b in q.size():
		G[b] = root if up[b] < 0 else G[up[b]] * Transform3D(Basis(q[b]), to[b])


## joint b and all that hangs from it, turned about a point and moved
func _move(b: int, R: Basis, about: Vector3, by := Vector3.ZERO) -> void:
	var M := Transform3D(R, about - R * about + by)
	var on := _under(b)
	for i in range(b, G.size()):
		if on[i] == 1:
			G[i] = M * G[i]


func _under(b: int) -> PackedByteArray:
	var on := PackedByteArray()
	on.resize(G.size())
	on[b] = 1
	for i in range(b + 1, G.size()):
		if up[i] >= 0 and on[up[i]] == 1:
			on[i] = 1
	return on


## the trunk on the ground at both its ends, and both its sides, as a board comes down
func _trunk(h: int) -> void:
	for lengthwise: bool in [true, false, true, false]:
		var pts := _trunk_skin()
		var at := G[h].origin
		var e := G[ix["Neck"]].origin - at
		e.y = 0.0
		var mid := 0.45 * e.length()
		e = e.normalized()
		if not lengthwise:
			e = Vector3.UP.cross(e)
			mid = 0.0
		var flat := PackedVector2Array()
		for p in pts:
			flat.append(Vector2((p - at).dot(e), p.y))
		var most := deg_to_rad(TILT if lengthwise else ROLL)
		var th := _slope(flat, mid)
		if not lengthwise and absf(th) > most:
			continue
		_move(h, Basis(Vector3.UP.cross(e), clampf(th, -most, most)), at)
	var low := INF
	for p in _trunk_skin():
		low = minf(low, p.y)
	_move(h, Basis(), Vector3.ZERO, Vector3(0.0, fl - low, 0.0))


func _trunk_skin() -> PackedVector3Array:
	var pts := PackedVector3Array()
	for nm: String in TRUNK:
		if P.has(ix[nm]):                # (a collar bone has no skin of its own)
			pts.append_array(G[ix[nm]] * (P[ix[nm]] as PackedVector3Array))
	for nm: String in CORNERS:
		var o := G[ix[nm]].origin
		for p in G[ix[nm]] * (P[ix[nm]] as PackedVector3Array):
			if p.distance_to(o) < float(CORNERS[nm]):
				pts.append(p)
	return pts


## the slope of what these points (along, height) lie on: the edge of their outline under `mid`
func _slope(pts: PackedVector2Array, mid: float) -> float:
	var H := Geometry2D.convex_hull(pts)
	var low := INF
	var out := 0.0
	for i in H.size() - 1:
		var a := H[i] if H[i].x < H[i + 1].x else H[i + 1]
		var b := H[i + 1] if H[i].x < H[i + 1].x else H[i]
		if a.x <= mid and b.x >= mid and b.x - a.x > 1e-5:
			var y := lerpf(a.y, b.y, (mid - a.x) / (b.x - a.x))
			if y < low:
				low = y
				out = atan2(b.y - a.y, b.x - a.x)
	return out


## a limb let down about its joint until the skin of `part` and of what hangs from it touches (lifted, where it has sunk
## in): `most` degrees, `share` of the way. Its skin nearer the joint than `near` is the joint's own, and turns with it.
## `alone`: by the skin of `part` only, what hangs from it is let down after it
func _let_down(joint: String, part: String, most: float, near: float, share := 1.0, clear := [], alone := false) -> void:
	var b: int = ix[joint]
	var at := G[b].origin
	var on := _under(ix[part])
	var pts := PackedVector3Array()
	for i: int in P:
		if i == ix[part] or on[i] == 1 and not alone:
			pts.append_array(G[i] * (P[i] as PackedVector3Array))
	# (an arm goes down the way it points: bent back on itself, the middle of its skin is another way altogether)
	var ax := Vector3.ZERO
	if joint.ends_with("Arm"):
		ax = (G[ix[joint.trim_suffix("ForeArm") + "Hand" if joint.ends_with("ForeArm") else joint.trim_suffix("Arm") + "ForeArm"]].origin - at).normalized()
	var e := Vector3(ax.x, 0.0, ax.z)
	if e.length() < 0.2:
		e = Vector3.ZERO
		for p in pts:
			e += (p - at) / pts.size()
		e.y = 0.0
	if e.length() < 0.01:
		return
	e = e.normalized()
	var th := deg_to_rad(most)
	for p in pts:
		var far := (p.distance_to(at) if ax == Vector3.ZERO else (p - at).dot(ax)) - near      # (the armpit hangs beside an arm)
		if far < 0.0:
			continue
		var s := (p - at).dot(e)
		var h := p.y - at.y
		var r := sqrt(s * s + h * h)
		var c := fl - at.y - SOFT * maxf(0.0, 1.0 - far / SOFT_TO)
		if r > absf(c) and (s > 0.0 or h > 0.0):
			th = minf(th, atan2(h, s) - asin(c / r))
	th = maxf(th, -deg_to_rad(most)) * share
	if th > 0.0 and not clear.is_empty():
		th = _until(at, e, th, clear[0], clear[1])
	_move(b, Basis(Vector3.UP.cross(e), th), at)


## how much of a turn a limb takes before it goes into the rest of the body: [from joint, to joint, radius] of its own
## stretches and of the others'. Where it lies on them already it comes no nearer
func _until(at: Vector3, e: Vector3, th: float, mine: Array, others: Array) -> float:
	var ax := Vector3.UP.cross(e)
	var ok := 0.0
	var least := PackedFloat32Array()
	for k in 9:
		var R := Basis(ax, th * float(k) / 8.0)
		var i := 0
		for m: Array in mine:
			for o: Array in others:
				var c := Geometry3D.get_closest_points_between_segments(at + R * (G[ix[m[0]]].origin - at), at + R * (G[ix[m[1]]].origin - at), G[ix[o[0]]].origin, G[ix[o[1]]].origin)
				var d := c[0].distance_to(c[1])
				if k == 0:
					least.append(minf(d, float(m[2]) + float(o[2])) - 0.004)
				elif d < least[i]:
					return ok
				i += 1
		ok = th * float(k) / 8.0
	return ok


func _leg(s: String, o: String) -> void:
	# (face down its toes would hold the leg up: the foot points first, and comes back down on them after)
	var ankle := G[ix[s + "Foot"]].origin
	var toes := (G[ix[s + "ToeBase"]].origin - ankle).normalized()
	var on := (ankle - G[ix[s + "Leg"]].origin).normalized()
	var ax := toes.cross(on)
	var give := minf(FOOT[0], rad_to_deg(toes.angle_to(on)) - FOOT[1]) * smoothstep(0.2, 0.6, -toes.y)
	if give > 0.0 and ax.length() > 0.01:
		_move(ix[s + "Foot"], Basis(ax.normalized(), deg_to_rad(give)), ankle)
	var thigh := [s + "UpLeg", s + "Leg", 0.07]
	var shin := [s + "Leg", s + "Foot", 0.05]
	var others := [[o + "UpLeg", o + "Leg", 0.07], [o + "Leg", o + "Foot", 0.05]]
	_let_down(s + "UpLeg", s + "UpLeg", LEG, 0.45 * G[ix[s + "UpLeg"]].origin.distance_to(G[ix[s + "Leg"]].origin), 1.0, [[thigh, shin], others])
	_let_down(s + "Leg", s + "Leg", KNEE, 0.09, 1.0, [[shin], others])
	if give > 0.0:
		_let_down(s + "Foot", s + "Foot", give, 0.05)


## a beast leg (kit mods digitigrade): as the leg lies, then let down joint by joint
func _beast(fig: KCharFigure, s: String) -> void:
	_as_leg(fig, s)
	for one: Array in [["DigiThigh", LEG, 0.15], ["DigiShin", KNEE, 0.06], ["DigiHock", KNEE, 0.05], ["DigiPaw", WRIST, 0.03]]:
		_let_down(s + String(one[0]), s + String(one[0]), one[1], one[2])


func _as_leg(fig: KCharFigure, s: String) -> void:
	for nm: String in BEAST:
		var a: int = ix[s + String(BEAST[nm])]
		var b: int = ix[s + nm]
		var as_leg := G[a].basis * fig.skeleton.get_bone_global_rest(a).basis.inverse() * fig.skeleton.get_bone_global_rest(b).basis
		_move(b, as_leg * G[b].basis.inverse(), G[b].origin)


func _arm(s: String) -> void:
	var fore := [s + "ForeArm", s + "Hand", 0.035]
	var hand := [s + "Hand", s + "HandMiddle1", 0.025]
	var others := [["Hips", "Neck", 0.10], ["Neck", "Head", 0.08], ["LeftUpLeg", "LeftLeg", 0.07], ["RightUpLeg", "RightLeg", 0.07]]
	if s.ends_with("2"):
		var first := s.trim_suffix("2")
		others.append_array([[first + "Arm", first + "ForeArm", 0.05], [first + "ForeArm", first + "Hand", 0.035]])
	_let_down(s + "Arm", s + "Arm", ARM, 0.10, 1.0, [[fore, hand], others], true)
	_let_down(s + "ForeArm", s + "ForeArm", ELBOW, 0.07, 1.0, [[fore, hand], others])
	_let_down(s + "Hand", s + "Hand", WRIST, 0.04, 1.0, [[hand], others])


# ---- the skin that can touch ----

## the capsule (skeleton.json colliders, by the joint it starts from) each joint's skin is taken to be as thick as
const GROWS := {"Hips": "Hips", "Spine": "Hips", "Spine1": "Spine1", "Spine2": "Spine1", "LeftShoulder": "Spine1", "RightShoulder": "Spine1",
	"LeftUpLeg": "LeftUpLeg", "LeftLeg": "LeftLeg", "LeftFoot": "LeftLeg", "RightUpLeg": "RightUpLeg", "RightLeg": "RightLeg", "RightFoot": "RightLeg",
	"LeftArm": "LeftArm", "LeftForeArm": "LeftForeArm", "LeftHand": "LeftForeArm", "RightArm": "RightArm", "RightForeArm": "RightForeArm", "RightHand": "RightForeArm"}


## joint -> its skin's outermost points, in its own space, for the body as this figure has it, with what its mods put in
## the skin's place (an animal's head, a machine's frame). A crowd figure's mesh is its body (a child's has the child's
## shape in it); one made by hand has its shape in blend shapes, 90 MB nothing here reads: its points are the plain
## body's, drawn out as its joints and its capsules are
static func _skin(fig: KCharFigure) -> Dictionary:
	var out := {}
	var gone := []
	var bare := true
	for m: Dictionary in KChar.mods(fig.record, fig.kit):
		bare = bare and not m.get("replaces_body", false)
		if m.get("replaces_head", false):
			gone.append("Head")
		if m.get("replaces_feet", false):
			gone.append_array(["LeftLeg", "LeftFoot", "LeftToeBase", "RightLeg", "RightFoot", "RightToeBase"])
	for k: String in fig._live:
		var mi := fig._live[k] as MeshInstance3D
		# (one of a crowd drawn as its far mesh has its own hidden, and off its skeleton: KratorSimCrowd._far_swap)
		if mi == null or not mi.visible and mi.skeleton != NodePath("") or mi.skin == null or not mi.has_meta("built") or not mi.has_meta("part"):
			continue
		var role := String((mi.get_meta("part") as Dictionary).get("role", ""))
		var b: Dictionary = mi.get_meta("built")
		if role != "mod" and not (role == "base" and bare and (b["regions"] as Array).has(true)):
			continue
		var id := fig.body + "|" + k
		if not _picked.has(id):
			_picked[id] = _pick(fig, mi, b, role == "mod")
		for j: int in _picked[id]:
			if role == "mod" or not String(fig.skel["joints"][j]["name"]) in gone:
				var pts: PackedVector3Array = _picked[id][j]
				out[j] = (out[j] as PackedVector3Array) + pts if out.has(j) else pts
	return out if fig.crowd_lite else _grown(fig, out)


static func _grown(fig: KCharFigure, P0: Dictionary) -> Dictionary:
	var J: Array = fig.skel["joints"]
	var wide := {}
	var caps: Array = fig.skel.get("colliders", [])
	for i in mini(caps.size(), fig._caps.size()):
		if not (caps[i] as Dictionary).has("pa"):
			wide[String(J[int(caps[i]["a"])]["name"])] = float(fig._caps[i]["r"]) / float(caps[i]["r"])
	var out := {}
	for b: int in P0:
		var ax := _axis(J, b)
		var kid: int = ax[1]
		var nm := String(J[b]["name"])
		var by := (fig.morph["t"][kid] as Vector3).length() / maxf(float(ax[2]), 1e-6) if kid >= 0 else 1.0
		var k: float = wide.get(String(GROWS.get(nm.replace("Left2", "Left").replace("Right2", "Right"), "")), 1.0)
		if nm == "Head" or nm == "Neck":
			k = fig.head_k
			by = fig.head_k
		# along the joint's axis by `by`, away from it by `k`
		var a: Vector3 = ax[0]
		var M := Basis.IDENTITY.scaled(Vector3.ONE * k)
		for c in 3:
			M[c] += a * a[c] * (by - k)
		out[b] = Transform3D(M, Vector3.ZERO) * (P0[b] as PackedVector3Array)
	return out


## a joint's axis in its own space, toward the next joint down, that joint and how far it is; an end's (the head, the
## fingertips): the way it came, no joint
static func _axis(J: Array, i: int) -> Array:
	for j in range(i + 1, J.size()):
		var nm := String(J[j]["name"])
		if int(J[j]["parent"]) == i and not (nm.begins_with("face_") or nm.contains("Digi") or nm.begins_with("Tail") or nm.contains("UpLeg") or nm.contains("2Shoulder")):
			var kid := KChar._v(J[j]["t"])
			return [kid.normalized(), j, kid.length()]
	var came := KChar._q(J[i]["r"]).inverse() * KChar._v(J[i]["t"])
	return [came.normalized(), -1, came.length()]


static func _pick(fig: KCharFigure, mi: MeshInstance3D, b: Dictionary, whole: bool) -> Dictionary:
	var J: Array = fig.skel["joints"]
	var bind0: Array = mi.get_meta("bind0")
	# per joint of the mesh: its bind, its joint, its axis, a way across, a way across that, how thick a slice is
	var of := []
	for k in mi.skin.get_bind_count():
		var bi := mi.skin.get_bind_bone(k)
		if bi < 0 or bi >= J.size():
			of.append(null)
			continue
		if String(J[bi]["name"]).begins_with("Tail"):          # (a tail finds the ground for itself: KCharFigure._tail)
			of.append(null)
			continue
		var ax := _axis(J, bi)
		var z: Vector3 = ax[0]
		var x := z.cross(Vector3.UP if absf(z.y) < 0.8 else Vector3.RIGHT).normalized()
		of.append([mi.skin.get_bind_pose(k) if b.has("grown") else bind0[k], bi, z, x, z.cross(x), maxf(SLICE, 0.25 * float(ax[2]))])
	var far := {}
	for s in mi.mesh.get_surface_count():
		if not (whole or b["regions"][s]) or mi.mesh.surface_get_name(s).begins_with("Skin."):     # (a carrier of textures)
			continue
		var a: Array = b["joined"] if b["regions"][s] and b.get("joined") != null and not b.has("grown") else mi.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]
		var wts: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
		var per := bones.size() / verts.size()
		for i in range(0, verts.size(), clampi(verts.size() / 5000, 1, 8)):
			var w := 0.0
			var k := -1
			for q in range(i * per, i * per + per):
				if wts[q] > w:
					w = wts[q]
					k = bones[q]
			if k < 0 or of[k] == null:
				continue
			var o: Array = of[k]
			var p: Vector3 = (o[0] as Transform3D) * verts[i]
			var y := p.dot(o[4])
			var x := p.dot(o[3])
			var d := x * x + y * y
			var key := (int(o[1]) * 100 + int(p.dot(o[2]) / float(o[5]) + 40.0)) * 100 + int((atan2(y, x) + PI) / TAU * SECTORS)
			if not far.has(key) or d > (far[key] as Vector4).w:
				far[key] = Vector4(p.x, p.y, p.z, d)
	var out := {}
	for key: int in far:
		var p: Vector4 = far[key]
		(out.get_or_add(key / 10000, []) as Array).append(Vector3(p.x, p.y, p.z))
	for bi: int in out:
		out[bi] = PackedVector3Array(out[bi])
	return out
