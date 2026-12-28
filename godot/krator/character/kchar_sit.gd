extends "res://krator/character/kchar_lie.gd"
## How one its host has sat down sits on what is there (krator/party/kcaptives.gd: on a cage's planks, on the bench of a
## cell; a town's people on the ground, krator/sim_crowd.gd). A seated clip has the hips where its actor's chair had them:
## over this seat, or in it on another build; the one on the ground has its knees 7 cm in it. Worked out once (3 ms, and 6
## for a coat), on the skin as for one lying, as turns the joints take after the clip's own: the seat comes down, or up,
## onto what is under it, the legs lie on the floor (off a bench the feet stand flat on it), a hand goes with the thigh it
## rests on, and a second pair of hands lies on the seat. On the floor itself a long garment lies round the one who sits,
## and the hands on that.
##
##   KCharFigure.sits_on           a captive, put there: worked out in its next step on the pose it has then, and taken in
##                                 every step of that clip: `put`, then `bring_own`, and in the cloth's step `lay`
##   KCharFigure.sit_down          a town's person, on the ground: worked out on the clip's own pose. In a clip made for a
##                                 chair (one who talks) the legs are crossed as in the ground's own. The figures of a
##                                 crowd's body are one skeleton: what is worked out for the first serves them all

const BENCH := 0.15             # metres: off a seat higher than this the feet stand on the floor, else the legs lie on it
const GIVE := 0.02              # metres the flesh it sits on gives (SINK: the rest of it)
const RESTS := 0.55             # a wrist nearer a thigh than so much of its length rests on it
const FINGER := 0.01            # metres of flesh under a finger's joints
const BESIDE := 0.05            # metres the second hands are off its sides
const HOCK := 0.4               # a beast's feet are so much of a hock's length further out: the hock bends back under the seat
const CROSSED := "sit_crosslegged"      # the clip of one who sits on the ground
const CHAIR := 0.3              # a clip whose seat is over the ground by so much of a thigh's length, or more, is a chair's
const LEGS := ["UpLeg", "Leg", "Foot", "ToeBase"]

static var _known := {}         # what is worked out for a crowd's figures, by what tells one kind from the next (_kind)

var high := 0.0                 # the seat over what its node stands on, in metres
var back := INF                 # how far behind its node its back comes (a wall); INF: it is in the middle of its place
var room := INF                 # how far to each side of its node its clothes may lie (the bars)
var k := 1.0                    # how much of it there is: it goes as another clip comes
var worked := false
var goes_down := false          # a town's person, on the ground: on the clip's own pose
var legs := {}                  # a joint of its legs -> the turn it lies in, whatever the clip does with it (a thigh's: the skeleton's space)


func _init(of := "", seat := 0.0, behind := INF, wide := INF) -> void:
	clip = of
	high = seat
	back = behind
	room = wide


## one who sits on the ground its node stands on
static func on_ground(of: String) -> RefCounted:
	var s := new(of)
	s.goes_down = true
	return s


## the same, for another build or outfit of the figure: worked out anew
func again() -> RefCounted:
	var s := new(clip, high, back, room)
	s.goes_down = goes_down
	s.k = k
	s.from = from
	return s


func off_a_bench() -> bool:
	return high > BENCH


func work(fig: KCharFigure) -> void:
	worked = true
	fig._arms2(-1.0)                     # (they follow the first arms by and by: where they come to)
	var kind := _kind(fig) if goes_down and fig.crowd_lite else ""
	if _known.has(kind):
		for what: String in ["ix", "turn", "own", "hips", "legs"]:
			set(what, _known[kind].get(what))
	else:
		_work_out(fig)
		if kind != "":
			_known[kind] = self
	if goes_down:
		for b: int in own:
			if not from.has(b):
				from[b] = fig.skeleton.get_bone_pose_rotation(b)


## what one of a crowd sits by: its body and year (they have no other shape), its mods, its size, its soles and how its
## clothes lie over its legs
func _kind(fig: KCharFigure) -> String:
	var mods := KChar.mods(fig.record, fig.kit).map(func(m: Dictionary) -> String: return m["id"])
	return "%s|%d|%s|%s|%.2f|%.2f|%.3f|%.3f" % [fig.body, fig.crowd_year, clip, ",".join(mods), fig.size,
		fig.skeleton.position.y, _cloth_over(fig, 1.0), _cloth_over(fig, -1.0)]


func _work_out(fig: KCharFigure) -> void:
	var q0 := _posed(fig)
	var h := fig._hips
	var hp := _in_its_clip(fig, clip, q0) if goes_down else fig.skeleton.get_bone_pose_position(h)
	var up_to := Vector3(0.0, fig.skeleton.position.y / fig.size, 0.0)
	_stand(q0, Transform3D(Basis(q0[h]), hp + up_to))
	P = _skin(fig)
	if P.is_empty():
		return
	var was: Array[Transform3D] = G.duplicate()
	if goes_down:
		_cross(fig)
	var at_rest := KChar.fk(fig.skel, fig.morph["t"])
	var beast := not fig._dg.is_empty()
	if beast:
		fig._digi_rest()
	for n in 3:                          # (a thigh brings its buttock along)
		_move(h, Basis(), Vector3.ZERO, _to_seat(fig.size))
		var on := G[h].origin - was[h].origin
		for s: String in ["Left", "Right"]:
			if off_a_bench():
				# (KCharFigure._digitigrade sets a beast's paw by the foot)
				var further := HOCK * float(fig._dg["sides"][0 if s == "Left" else 1]["l3"]) if beast else 0.0
				_foot_down(s, was, at_rest, Vector3(on.x, up_to.y, on.z + further))
				if beast:
					_as_leg(fig, s)
			elif beast:
				_beast(fig, s)
			else:
				_leg(s, "Right" if s == "Left" else "Left")
	for s: String in ["Left", "Right"]:
		_hand(fig, s, was)
		if fig.four_arms:
			_beside(s, h, fig.size)
		if beast and not off_a_bench():
			for nm: String in BEAST:
				own[ix[s + nm]] = 0
	if fig.four_arms:
		for L: Dictionary in fig._low:
			own[L["d"]] = 0
	for b in G.size():
		var par := Basis() if up[b] < 0 else G[up[b]].basis
		var is_q := (par.inverse() * G[b].basis).get_rotation_quaternion()
		if own.has(b):
			own[b] = is_q
			continue
		if goes_down and _is_leg(fig, b):
			legs[b] = is_q if up[b] != h else G[b].basis.get_rotation_quaternion()
			continue
		var by := (q0[b].inverse() * is_q).normalized()
		if absf(by.w) < 0.99999:
			turn[b] = by if by.w >= 0.0 else -by
	hips = G[h].origin - up_to - hp


## the joints' turns as a clip has them at its start, whatever the figure is in now -> where it has the hips
func _in_its_clip(fig: KCharFigure, of: String, q: Array[Quaternion]) -> Vector3:
	var rest := KChar._v(fig.skel["joints"][fig._hips]["t"])
	var hp := rest
	var a := fig.player.get_animation(of)
	for t in a.get_track_count() if a != null else 0:
		var path := a.track_get_path(t)
		var b := int(ix.get(String(path.get_subname(0)), -1)) if path.get_subname_count() > 0 else -1
		if b >= 0 and a.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			q[b] = a.rotation_track_interpolate(t, 0.0)
		elif b == fig._hips and a.track_get_type(t) == Animation.TYPE_POSITION_3D:
			hp = a.position_track_interpolate(t, 0.0)
	return rest + (hp - rest) * fig.hips_scale(of) + (fig.morph["d"][fig._hips] as Vector3)


static func _is_leg(fig: KCharFigure, b: int) -> bool:
	var nm := String(fig.skel["joints"][b]["name"])
	return LEGS.has(nm.trim_prefix("Left").trim_prefix("Right"))


## off a chair onto the ground: the legs go the way they go in the ground's own clip
func _cross(fig: KCharFigure) -> void:
	var seat := INF
	for p in _seat_skin():
		seat = minf(seat, p.y)
	if seat < CHAIR * G[ix["LeftUpLeg"]].origin.distance_to(G[ix["LeftLeg"]].origin) or not fig.player.has_animation(CROSSED):
		return
	var L := new(CROSSED)
	var q := L._posed(fig)
	var hp := L._in_its_clip(fig, CROSSED, q)
	L._stand(q, Transform3D(Basis(q[fig._hips]), hp))
	for s: String in ["Left", "Right"]:
		for nm: String in LEGS:
			var b: int = ix[s + nm]
			_move(b, L.G[b].basis * G[b].basis.inverse(), G[b].origin)


## (what no clip moves comes after the passes that do: bring_own)
func put(fig: KCharFigure, some: float) -> void:
	put_on(fig.skeleton, fig._hips, some)


## `some` of it on the pose a skeleton has: the figure's, or one that a crowd's far figures share
func put_on(sk: Skeleton3D, h: int, some: float) -> void:
	for b: int in turn:
		sk.set_bone_pose_rotation(b, (sk.get_bone_pose_rotation(b) * Quaternion.IDENTITY.slerp(turn[b], some)).normalized())
	sk.set_bone_pose_position(h, sk.get_bone_pose_position(h) + hips * some)


## the legs of one who sits on the ground lie still there: a clip made for a chair shifts them
func put_legs(sk: Skeleton3D, h: int) -> void:
	var on := sk.get_bone_pose_rotation(h).inverse()
	for b: int in legs:
		sk.set_bone_pose_rotation(b, on * (legs[b] as Quaternion) if sk.get_bone_parent(b) == h else legs[b])


## how much of it the figure takes now
func some() -> float:
	return k if goes_down else smoothstep(0.0, 1.0, k)


## the way the hips go for it to be on its seat, its back or its middle in its place
func _to_seat(size: float) -> Vector3:
	var low := Vector3.INF
	var most := -Vector3.INF
	var seat := _seat_skin()
	for p in seat:
		low = low.min(p)
		most = most.max(p)
	var by := Vector3(0.0, high / size - GIVE - low.y, 0.0)
	if back != INF:
		by.z = -back / size - low.z
		return by
	for s: String in ["Left", "Right"]:
		for nm: String in ["UpLeg", "Leg", "Foot", "DigiThigh", "DigiShin", "DigiHock", "DigiPaw"]:
			if P.has(ix[s + nm]):
				for p in G[ix[s + nm]] * (P[ix[s + nm]] as PackedVector3Array):
					low = low.min(p)
					most = most.max(p)
	by.x = -(low.x + most.x) * 0.5
	by.z = -(low.z + most.z) * 0.5
	return by


## the trunk's skin and the buttocks'
func _seat_skin() -> PackedVector3Array:
	var pts := _trunk_skin()
	for nm: String in ["LeftDigiThigh", "RightDigiThigh"]:
		if P.has(ix[nm]):
			for p in G[ix[nm]] * (P[ix[nm]] as PackedVector3Array):
				if p.distance_to(G[ix[nm]].origin) < 0.15:
					pts.append(p)
	return pts


## a foot flat on the floor, as at rest, turned out as the clip has it and `by` from where that has it: a clip's may be up
## on its toes
func _foot_down(s: String, was: Array[Transform3D], at_rest: Dictionary, by: Vector3) -> void:
	var foot: int = ix[s + "Foot"]
	var toe: int = ix[s + "ToeBase"]
	var ankle: Vector3 = at_rest["P"][foot]
	var ahead: Vector3 = at_rest["P"][toe] - ankle
	var way := was[foot].basis * Basis(at_rest["R"][foot]).inverse() * ahead
	var out := Basis(Quaternion(Vector3(ahead.x, 0.0, ahead.z).normalized(), Vector3(way.x, 0.0, way.z).normalized()))
	_reach(s + "UpLeg", s + "Leg", s + "Foot", Transform3D(out * Basis(at_rest["R"][foot]), Vector3(was[foot].origin.x, ankle.y, was[foot].origin.z) + by))
	_move(toe, out * Basis(at_rest["R"][toe]) * G[toe].basis.inverse(), G[toe].origin)


## the lowest skin of a joint and of what hangs from it
func _lowest(joint: String) -> float:
	var on := _under(ix[joint])
	var low := INF
	for b: int in P:
		if on[b] == 1:
			for p in G[b] * (P[b] as PackedVector3Array):
				low = minf(low, p.y)
	return low


## a hand that rests on a thigh goes where that has gone, and lies on what is there
func _hand(fig: KCharFigure, s: String, was: Array[Transform3D]) -> void:
	var hand: Transform3D = was[ix[s + "Hand"]]
	var on := -1
	var near := RESTS
	for t: String in ["Left", "Right"]:
		var a: Vector3 = was[ix[t + "UpLeg"]].origin
		var b: Vector3 = was[ix[t + "Leg"]].origin
		var d := hand.origin.distance_to(Geometry3D.get_closest_point_to_segment(hand.origin, a, b)) / a.distance_to(b)
		if d < near:
			near = d
			on = ix[t + "UpLeg"]
	if on < 0:
		return
	var there := G[on] * was[on].affine_inverse() * hand
	_reach(s + "Arm", s + "ForeArm", s + "Hand", there)
	there.origin.y -= _over(fig, ix[s + "Hand"])
	_reach(s + "Arm", s + "ForeArm", s + "Hand", there)


## how far a hand's lowest joint is over what it lies on: the legs, and a coat or a skirt that will lie over them (`lay`),
## which reaches over a hollow to what is higher further out
func _over(fig: KCharFigure, hand: int) -> float:
	var legs := _legs(fig)
	var cloth := _cloth_over(fig, G[hand].origin.x - G[fig._hips].origin.x)
	var by := INF
	var on := _under(hand)
	for b in range(hand + 1, G.size()):
		if on[b] == 0:
			continue
		var p := G[b].origin
		var out := Vector3(p.x - G[fig._hips].origin.x, 0.0, p.z - G[fig._hips].origin.z).normalized() * 0.06 / fig.size
		var top := -INF
		for i in (5 if cloth > 0.0 else 1):
			for cp: Dictionary in legs:
				top = maxf(top, _top(cp, p + out * float(i), cloth / fig.size))
		by = minf(by, p.y - FINGER / fig.size - top)
	return by if is_finite(by) else 0.0


## the legs as the cloth has them (KCharFigure._cloth_step), in the pose that is worked out here
func _legs(fig: KCharFigure) -> Array:
	var out := []
	if not fig._dg.is_empty():
		for i in 6:
			var ds := fig._digi_seg(i)
			out.append({"a": G[int(ds["ba"])].origin, "b": G[int(ds["bb"])].origin, "r": ds["ra"], "ra": ds["ra"], "rb": ds["rb"]})
		return out
	for cp: Dictionary in fig._caps:
		var of := String(fig.skel["joints"][int(cp["a"])]["name"])
		if not of.ends_with("Leg") or cp.get("pa") != null:
			continue
		out.append({"a": G[int(cp["a"])].origin, "b": G[int(cp["b"])].origin, "r": cp["r"], "ra": cp.get("ra", cp["r"]), "rb": cp.get("rb", cp["r"])})
		if not of.ends_with("UpLeg"):
			out.append({"a": G[int(cp["b"])].origin, "b": G[ix[of.trim_suffix("Leg") + "ToeBase"]].origin, "r": fig._foot_r(cp)})
	return out


## how high a coat or a skirt will lie over a leg on that side, in metres
func _cloth_over(fig: KCharFigure, side: float) -> float:
	var most := 0.0
	if off_a_bench():
		return most
	var hip := (fig._binds[fig._hips] as Transform3D).affine_inverse().origin
	for c: Dictionary in fig._cloth.values():
		if not c["on"] or c["item"].get("slot", "") == "back":
			continue
		for ch: Dictionary in c["chains"]:
			var by: Vector3 = (ch["p"][-1] as Vector3) - hip
			if by.x * signf(side) > absf(by.z) and by.y < -hip.y * SHORT:
				most = maxf(most, OVER + LAYER * float(int(ch.get("layer", 0))))
	return most


## the second hand of a side flat on the seat next to it, the fingers forward
func _beside(s: String, h: int, size: float) -> void:
	var sx := 1.0 if s == "Left" else -1.0
	var wide := 0.0
	for p in _seat_skin():
		wide = maxf(wide, (p.x - G[h].origin.x) * sx)
	s += "2"
	var hand := G[ix[s + "Hand"]]
	var flat := _frame(G[ix[s + "HandIndex1"]].origin - G[ix[s + "HandPinky1"]].origin, G[ix[s + "HandMiddle1"]].origin - hand.origin)
	var to_be := _frame(Vector3(-sx, 0.0, 0.0), Vector3(0.0, 0.0, 1.0)) * flat.transposed() * hand.basis
	var there := Vector3(G[h].origin.x + sx * (wide + BESIDE), high / size + 0.04, G[h].origin.z)
	for n in 2:
		_reach(s + "Arm", s + "ForeArm", s + "Hand", Transform3D(to_be, there))
		there.y += high / size - SINK - _lowest(s + "Hand")


# ---- what hangs from its waist ----
const OVER := 0.03              # metres a garment lies over a leg ...
const ON_IT := 0.004            # ... and over the floor its cloth keeps to (KCharFigure._cloth_step's ground) ...
const LAYER := 0.004            # ... and one worn over another so much higher
const CLOAK := 6                # a cloak goes over them all ...
const APRON := 3                # ... and a coat's own apron over the coat
const GATHERED := 0.75          # so much of its length it reaches: the rest is taken up in folds
const SHORT := 0.3              # one that ends so much of the hips' height below them, or higher, has its hem in the lap
const NARROW := 0.26            # a piece (an apron, a cloak) whose strands hang within 75 degrees (its cosine) of its middle


## off a bench a coat hangs as KCharFigure._seated_shelf has it; on the floor itself it lies round the one who sits
func lies_round() -> bool:
	return worked and not off_a_bench()


## a garment that hangs below the hips falls from the waist onto the legs and the floor, and lies on outward from there, each
## strand to the side it hangs on when standing. (From hips tipped back they all aimed forward and down into the floor: a
## coat's tails came out under the thighs, a skirt lay bunched in the lap.) Worked out once for a garment and kept with it:
## one who sits there does not stir it
func lay(fig: KCharFigure, c: Dictionary, legs: Array, ground: float) -> void:
	if c.get("laid_by", 0) != get_instance_id():
		c["laid_by"] = get_instance_id()
		var hip: Vector3 = (fig._binds[fig._hips] as Transform3D).affine_inverse().origin
		var slot: String = c["item"].get("slot", "")
		var chest := _level(fig, ix["Spine2"])
		var ways := _ways(c, hip, _level(fig, fig._hips), chest, slot == "back")
		var low := INF
		for ch: Dictionary in c["chains"]:
			low = minf(low, (ch["p"][-1] as Vector3).y)
		for i in ways.size():
			var ch: Dictionary = c["chains"][i]
			var layer: int = CLOAK if slot == "back" else int(ch.get("layer", 0)) + (APRON if slot == "torso" and ch["turn"] == chest else 0)
			ch["round"] = PackedVector3Array() if ways[i] == Vector3.ZERO or (ch["p"][-1] as Vector3).y > hip.y \
				else _lay_out(ch, ways[i], legs, ground, LAYER * float(layer), fig.size, low > hip.y * (1.0 - SHORT))
	for ch: Dictionary in c["chains"]:
		var tw: Array = ch["tw"]
		var by: PackedVector3Array = ch["round"]
		for i in range(1, by.size()):    # (the first goes with the body, as it breathes; what lies stays where it is)
			tw[i] = (tw[i] as Vector3).lerp(by[i], smoothstep(0.0, 1.0, k))


## which way a joint faces, level
static func _level(fig: KCharFigure, b: int) -> Basis:
	var across := (fig._gp(b) * (fig._binds.get(b, fig.skeleton.get_bone_global_rest(b).affine_inverse()) as Transform3D)).basis.x
	across = Vector3(across.x, 0.0, across.z).normalized()
	return Basis(across, Vector3.UP, across.cross(Vector3.UP))


## the level way each strand of a garment lies: out from the hips on its side, and turned with them (its "turn"). Those of
## a narrow piece lie side by side and turn with the chest: hips on the floor may be turned 30 degrees from that and the
## legs, and an apron went out over one knee. A flap that hangs behind is sat on (none)
static func _ways(c: Dictionary, hip: Vector3, hips: Basis, chest: Basis, cloak: bool) -> Array[Vector3]:
	var ways: Array[Vector3] = []
	var piece := {}                      # a strand (its first joint) -> the piece it is in, by the lowest of its strands
	for ch: Dictionary in c["chains"]:
		var way := Vector3.ZERO
		for p: Vector3 in ch["p"]:
			way += p - hip
		piece[ch["bones"][0]] = ways.size()
		ways.append(Vector3(way.x, 0.0, way.z).normalized())
	for r: Array in c["ring"]:           # (what is sewn together)
		var a: int = piece[r[0]["bones"][0]]
		var b: int = piece[r[1]["bones"][0]]
		for b0: int in piece:
			if piece[b0] == maxi(a, b):
				piece[b0] = mini(a, b)
	var of: Array = piece.values()
	for one in ways.size():
		var mine := range(ways.size()).filter(func(i: int) -> bool: return of[i] == one)
		var mid := Vector3.ZERO
		for i: int in mine:
			mid += ways[i]
		mid = mid.normalized()
		var narrow := mine.all(func(i: int) -> bool: return ways[i].dot(mid) > NARROW)
		for i: int in mine:
			c["chains"][i]["turn"] = chest if narrow else hips
			ways[i] = hips * ways[i] if not narrow else (chest * mid if cloak or mid.z > 0.0 else Vector3.ZERO)
	return ways


## where a strand's points lie, `way` from its first on. The hem of a short one falls in the lap, and what of it is sat on
## stays there (none)
func _lay_out(ch: Dictionary, way: Vector3, legs: Array, ground: float, layer: float, size: float, short: bool) -> PackedVector3Array:
	var out := PackedVector3Array()
	var root: Vector3 = ch["tw"][0]
	var long := 0.0
	for l: float in ch["len"]:
		long += l
	var far := INF
	for q: int in [Vector3.AXIS_X, Vector3.AXIS_Z]:
		if absf(way[q]) > 0.001:
			far = minf(far, (signf(way[q]) * room / size - root[q]) / way[q])
	var some := minf(GATHERED, maxf(far, 0.05) / long)
	# what bears it, every 2 cm outward (a long one reaches over a hollow to a higher place)
	var step := 0.02 / size
	var under := PackedFloat32Array()
	under.resize(ceili(long * some / step) + 2)
	for i in range(under.size() - 1, -1, -1):
		var top := ground + (ON_IT + layer) / size if short or i == under.size() - 1 else under[i + 1]
		for cp: Dictionary in legs:
			if cp.get("leg", false):
				top = maxf(top, _top(cp, root + way * step * float(i), (OVER + layer) / size))
		under[i] = top
	if short and root.y < under[0] - OVER / size:
		return out
	# each stretch of it as far down as that lets it, its whole length: the cloth on a joint keeps that. (A tail that is sat
	# on comes out over the seat, and falls behind it as the rest does: left under it, it opened a hollow in the coat's back)
	var d := 0.0
	var y := maxf(root.y, under[0])
	out.append(root)
	for l: float in ch["len"]:
		var a := 0.0
		var by := PI / 24.0
		while a < PI * 0.5 and not _clear(under, d / step, y, l, step, a):
			a += by
		for n in 3:
			by *= 0.5
			if a > by and _clear(under, d / step, y, l, step, a - by):
				a -= by
		d += sin(a) * l * some
		y -= cos(a) * l * some
		out.append(Vector3(root.x + way.x * d, y, root.z + way.z * d))
	return out


## whether a stretch `l` long, `a` from straight down, stays over what bears it from there on
static func _clear(under: PackedFloat32Array, at: float, y: float, l: float, step: float, a: float) -> bool:
	for part: float in [0.25, 0.5, 0.75, 1.0]:
		var on := minf(at + sin(a) * l * part / step, float(under.size() - 1))
		var i := mini(int(on), under.size() - 2)
		if y - cos(a) * l * part < lerpf(under[i], under[i + 1], on - float(i)) - 0.002:
			return false
	return true


## how high a leg's capsule and the cloth over it stand at a place
static func _top(cp: Dictionary, at: Vector3, over: float) -> float:
	var a: Vector3 = cp["a"]
	var ab: Vector3 = (cp["b"] as Vector3) - a
	var t := clampf(((at.x - a.x) * ab.x + (at.z - a.z) * ab.z) / maxf(ab.x * ab.x + ab.z * ab.z, 1e-9), 0.0, 1.0)
	var r := lerpf(float(cp.get("ra", cp["r"])), float(cp.get("rb", cp["r"])), t) + over
	var off := Vector2(at.x - a.x - ab.x * t, at.z - a.z - ab.z * t).length_squared()
	return a.y + ab.y * t + sqrt(r * r - off) if off < r * r else -INF


static func _frame(across: Vector3, way: Vector3) -> Basis:
	way = way.normalized()
	across = (across - way * across.dot(way)).normalized()
	return Basis(across, across.cross(way), way)


## a limb bent and swung until its end is there and turned so, its knee or elbow on the side it is on
func _reach(top: String, mid: String, end: String, there: Transform3D) -> void:
	var S := G[ix[top]].origin
	var E := G[ix[mid]].origin
	var l1 := S.distance_to(E)
	var l2 := E.distance_to(G[ix[end]].origin)
	var way := there.origin - S
	var d := clampf(way.length(), absf(l1 - l2) + 0.001, l1 + l2 - 0.001)
	way = way.normalized()
	var side := (E - S) - way * way.dot(E - S)
	if side.length() < 1e-5:
		return
	var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var knee := way * a + side.normalized() * sqrt(maxf(0.0, l1 * l1 - a * a))
	_move(ix[top], Basis(Quaternion((E - S).normalized(), knee.normalized())), S)
	E = G[ix[mid]].origin
	_move(ix[mid], Basis(Quaternion((G[ix[end]].origin - E).normalized(), (S + way * d - E).normalized())), E)
	_move(ix[end], there.basis * G[ix[end]].basis.inverse(), G[ix[end]].origin)
