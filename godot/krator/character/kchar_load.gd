extends RefCounted
## What somebody of a town's crowd carries, drawn on him: the goods his town says he has, the kilograms it says, as full-size units of the item catalogue
## (KratorItemCatalog.instantiate_cargo, krator/CARGO.md), and the clip he goes in with them. A sack hangs over his shoulder, its neck in his fist; what is
## too long to be held before him lies on his shoulder, a hand on it; what is heavy, or more than he can hold, is stacked on a frame on his back (KCharPack);
## everything else he has in both arms.
##
## The load hangs on the node that the town moves (an entry's "actor"), not on a bone. So it is as large on a short body as on a tall one, keeps upright
## while he sways, turns with him, and is out of sight when he is. put() lays it where his hands are, each time his figure has been stepped: his
## clip has his hands where a load is held (KCharLaden's walk_armful, walk_sack), and the load follows them, whoever's hands they are.
##
## Where he stands he sets it down, if his town says that there is room (KratorSimCrowd.loads_down): behind him what he has on his back, before him what he has
## in his arms, or else as near by him as it can stand. His hands are his own then, and he takes it up again as he goes on.
##
## KratorSimCrowd.loads_from asks for it. tests/character/carried_load_test.gd holds it to the hands, and out of the body and the face.
const KCharLoad := preload("res://krator/character/kchar_load.gd")
const KCharLaden := preload("res://krator/character/kchar_laden.gd")
const KCharPack := preload("res://krator/character/kchar_pack.gd")

const CLIP := {"arms": "walk_armful", "back": "walk_sack", "shoulder": "walk_sack", "pack": "walk_pack"}      # how he has it -> what he goes in
const LONG := 0.9                # metres: what is wider lies on a shoulder
const BED := Vector2(0.7, 0.5)   # metres, across and ahead: what his arms take, for the layout of the units
const HEAVY := 25.0              # kg: so much his arms take, or his shoulder; more goes on his back
const SMALL := 0.15              # a part smaller than this, metres, is not drawn as far as he is, but as far as the catalogue has it
# metres for a man's arm (KCharLaden.ARM); a load in his arms, from his wrists: its underside is so far over them, its middle on his palms or farther
# ahead, so that it comes no nearer to him than so far behind them
const OVER := 0.035
const PALM := 0.055
const BEHIND := 0.10
const GRIP := 0.21               # so far to either side of its middle his palms take it,
const SINKS := 0.10              # and one with a round belly goes down between them, by so much at the most
# a sack hangs from his fist down along his back, held so far up its height
const HANGS := Vector3(0.20, -0.72, -0.62)
const NECK := 0.86
const FIST := Vector3(-0.02, 0.06, -0.05)
# and what lies on his shoulder is so far over the joint, and over his hand, and begins so far beside the middle of his head
const ON_SHOULDER := 0.145
const ON_HAND := 0.03
const BESIDE := 0.11
# a frame on his back rests against it over his clothes, so thick; what is on it begins so far up from his hips
const CLOTHES := 0.012
const FROM_HIPS := -0.05
# seconds: he stands so long before he sets it down, and that takes so long, as does taking it up; if there is no room, he looks again after
const WAITS := 0.2
const SETS := 0.6
const ASKS := 1.5
const REACH := 2.0               # metres: farther from it than this he has it with him again
# where he looks for room: which way from him, degrees from how he faces, and how far from the middle of him to its side, metres
const WAYS := {"pack": [180.0, 135.0, -135.0, 90.0, -90.0, 45.0, -45.0, 0.0], "": [0.0, 45.0, -45.0, 90.0, -90.0, 135.0, -135.0, 180.0]}
const OFF := [0.32, 0.45, 0.65, 0.9]

var good := ""
var culture := ""
var kg := 0.0
var whose := -1                  # who has it, as his town counts its people ("load_of"), if it says
var how := ""                    # "arms", "back", "shoulder" or "pack"
var clip := ""                   # what he goes in
var node: Node3D                 # the units, on his actor
var size := Vector3.ZERO         # metres, as it stands on the ground: its longer side, its height, its shorter side
var down := false                # whether he has set it down, or is about to
var his := 1.0                   # how long his arms are, against a man's
var turned := Basis.IDENTITY     # its longer side across, in his arms, or ahead, on his shoulder
var _deep := false               # (it is deeper than it is wide)
var reaches := 0.0               # metres from its middle to the side towards him
var sinks := 0.0                 # how far it goes down between his palms
var neck := 0.0                  # how far up a sack his fist is
var _pack: KCharPack             # its frame, if it is on his back,
var _thick := Vector2.ZERO       # and how thick he is behind his hips and behind his ribs
var _bare := false               # what he wears on his back is off it while the frame is there
var _low := 0.0                  # how far down it is: 0 on him, 1 on the ground,
var _there := Transform3D.IDENTITY               # there, as his actor is placed
var _stands := 0.0               # for how long he has stood
var _asks := 0.0                 # and until his town is asked again where it can stand
var _parts: Array[MeshInstance3D] = []          # what is large enough of them to be seen from afar
var _shades := false
var _drawn := ""                 # the units, as the catalogue names what it has laid out


## somebody's load made, changed or taken away, as his entry has it now: "load", a good ("" for nothing), "load_kg", "load_culture", whose marks it
## bears, and "load_of", who he is, if others may be drawn by the same entry. `cat`: his town's catalogue. What is drawn of it is his entry's "carries";
## there is none if he has nothing. Who takes a load up puts away what he was holding: a tool, or that of whoever had his place in the pool before him
static func sync(e: Dictionary, cat: KratorItemCatalog) -> void:
	var has: KCharLoad = e.get("carries")
	var goods: String = e.get("load", "")
	var kilos: float = e.get("load_kg", 0.0) if goods != "" and e["fig"] is KCharFigure and not bool(e.get("fight", false)) else 0.0
	var marks: String = e.get("load_culture", "")
	var of: int = e.get("load_of", -1)
	var was: KCharLoad = null                    # (more or less of it than he had: in the same place)
	if has != null and (kilos <= 0.0 or has.good != goods or has.culture != marks or has.whose != of
			or has.kg != kilos and (has.how == "pack" or _much(goods, kilos, cat))):
		if kilos > 0.0 and has.good == goods and has.whose == of:
			was = has
		has._gone(e)
		has = null
	if kilos <= 0.0:
		return
	if has == null:
		has = KCharLoad.new()
		has.whose = of
		has._take(goods, kilos, marks, cat, e["fig"])
		(e["actor"] as Node3D).add_child(has.node)
		e["carries"] = has
		if was != null:
			has.down = was.down
			has._low = was._low
			has._there = was._there
		if e["fig"].held["R"] != null or e["fig"].held["L"] != null:
			e["fig"].hold({})
			e["last_hold_sig"] = ""              # (the crowd gives it back when it is asked for again)
	elif has.kg != kilos:
		has.kg = kilos
		cat.sync_cargo(has.node, kilos)
		has._look()


# whether it is more than his arms take
static func _much(goods: String, kilos: float, cat: KratorItemCatalog) -> bool:
	return kilos > HEAVY or kilos > cat.cargo_bed_kg(goods, BED) + 0.001


func _take(goods: String, kilos: float, marks: String, cat: KratorItemCatalog, fig: KCharFigure) -> void:
	good = goods
	kg = kilos
	culture = marks
	his = fig.size * (fig.skeleton.get_bone_pose_position(fig.skeleton.find_bone("RightForeArm")).length()
		+ fig.skeleton.get_bone_pose_position(fig.skeleton.find_bone("RightHand")).length()) / KCharLaden.ARM
	var each := float(cat.cargo_holds(goods)["unit_kg"])
	if each > 0.0 and _much(goods, kilos, cat):
		how = "pack"
		var unit := cat.cargo_unit_size(goods)
		var bed := KCharPack.bed(ceili(kilos / each - 1e-6), unit)
		node = cat.instantiate_cargo(goods, kilos, marks, bed)
		_look()
		size.z += KCharPack.behind(unit) - unit.z * 0.5
		size.y += KCharPack.FOOT
		reaches = KCharPack.behind(unit)
		_pack = KCharPack.new(node, unit, bed["across"], fig)
		for cap: Dictionary in fig._caps:
			if cap.get("pa") == null and fig.skeleton.get_bone_name(cap["a"]) in ["Hips", "Spine1"]:
				_thick[0 if cap["a"] == fig._hips else 1] = float(cap["r"]) * fig.size
	else:
		node = cat.instantiate_cargo(goods, kilos, marks, {"bed": BED})
		how = "back" if str(cat.cargo_prop_ids(goods)[0]).contains("sack") else "arms"
		_look()
	node.visible = false                     # (until it is in his hands)
	clip = CLIP[how]


# how large it is now, and how it lies in his hands. It is drawn as far as he is (the crowd hides him past its distance): the catalogue has its parts
# for a shelf, to 48 m and with no shadow
func _look() -> void:
	if str(node.get_meta("cargo_sig", "")) == _drawn:
		return
	_drawn = str(node.get_meta("cargo_sig", ""))
	_parts.clear()
	_shades = false
	var all: Array[MeshInstance3D] = []
	all.assign(node.find_children("*", "MeshInstance3D", true, false))
	var to: Array[Transform3D] = []          # (each part's place in it)
	var across := Vector3.ZERO
	for part in all:
		var at := part.transform
		var up := part.get_parent() as Node3D
		while up != node:
			at = up.transform * at
			up = up.get_parent() as Node3D
		to.append(at)
		var box := at * part.get_aabb()
		across = across.max(box.position.abs().max(box.end.abs()) * Vector3(2.0, 1.0, 2.0))
		if box.get_longest_axis_size() >= SMALL:
			part.visibility_range_end = 0.0
			_parts.append(part)
	_deep = how != "pack" and across.z > across.x
	size = Vector3(across.z, across.y, across.x) if _deep else across
	if how == "arms" and size.x > LONG:
		how = "shoulder"
	turned = Basis.IDENTITY
	if how == "arms" and _deep:
		turned = Basis(Vector3.UP, PI * 0.5)
	elif how == "shoulder" and not _deep:
		turned = Basis(Vector3.UP, -PI * 0.5)     # (its front is on the outside)
	reaches = size.z * 0.5
	neck = size.y * NECK
	if how != "arms":
		return
	# how much higher than its lowest point its underside is where his palms take it: nothing for a crate, more for a bale or a cask
	sinks = SINKS
	for side: float in [-GRIP * his, GRIP * his]:
		for along: float in [-0.05, 0.0, 0.05]:
			var from := turned.inverse() * Vector3(side, -0.1, along)
			for i in all.size():
				var into := to[i].affine_inverse()
				var hit := all[i].mesh.generate_triangle_mesh().intersect_ray(into * from, into.basis * Vector3.UP)
				if not hit.is_empty():
					sinks = minf(sinks, maxf(0.0, (to[i] * (hit["position"] as Vector3)).y))


# he has it no more
func _gone(e: Dictionary) -> void:
	_strip(e["fig"], false)
	node.queue_free()
	e.erase("carries")


## whether it casts a shadow, as he does near by
func shade(on: bool) -> void:
	if on == _shades:
		return
	_shades = on
	for part in _parts:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# ---- on the ground

## `dt` seconds on, his town having him at `to`: whether he has set it down, or has it on him, as he does when he goes. `where`: his town's word on whether it
## can stand somewhere (KratorSimCrowd.loads_down); without that he keeps it. `people`: the entries of his crowd, whose loads are in the way as well.
## `at_once`: nobody has seen him till now
func rest(e: Dictionary, to: Vector3, dt: float, where: Callable, people: Array[Dictionary], at_once: bool) -> bool:
	if down:
		down = not bool(e["moving"]) and _there.origin.distance_to(to) < REACH
	elif bool(e["moving"]) or not where.is_valid():
		_stands = 0.0
		_asks = 0.0
	elif not e.has("turn") or at_once:            # (he has done with stopping)
		_stands += dt
		_asks -= dt
		if (_stands > WAITS or at_once) and _asks <= 0.0:
			_asks = ASKS
			var at: Variant = _room(e, to, where, people)
			if at is Transform3D:
				down = true
				_there = at
	_low = float(down) if at_once else move_toward(_low, float(down), dt / SETS)
	return down


## the seconds until he has it on him, who takes it up
func lifts() -> float:
	return 0.0 if down else _low * SETS


# the first place by him where it can stand, on the floor, or null
func _room(e: Dictionary, to: Vector3, where: Callable, people: Array[Dictionary]) -> Variant:
	for off: float in OFF:
		for way: float in WAYS["pack" if how == "pack" else ""]:
			var turn := Basis(Vector3.UP, float(e["yaw"]) + deg_to_rad(way))
			var at := Transform3D(turn, to + turn * Vector3(0.0, 0.0, off + size.z * 0.5))
			if people.any(func(o: Dictionary) -> bool: return o.has("carries") and (o["carries"] as KCharLoad)._in_the_way(self, at)):
				continue
			var on: Variant = where.call(at, size, e)
			if on is Transform3D:
				return on
	return null


# whether it stands where `other` would
func _in_the_way(other: KCharLoad, at: Transform3D) -> bool:
	return down and other != self and Vector2(at.origin.x - _there.origin.x, at.origin.z - _there.origin.z).length() \
		< 0.45 * (Vector2(size.x, size.z).length() + Vector2(other.size.x, other.size.z).length())


# what he wears on his back (a bedroll) off it, for the frame, or on it again
func _strip(fig: KCharFigure, off: bool) -> void:
	if off == _bare:
		return
	_bare = off
	for part: Dictionary in KChar.parts(fig.record, fig.kit):
		if part["slot"] == "back":
			for id: String in fig._live:
				if id.get_slice("|", 0) == part["key"]:
					(fig._live[id] as MeshInstance3D).visible = not off


# on its way from him to the ground, `along` of it done: round him, not through him. `on`: on him; all as his actor is placed
func _between(him: Vector3, on: Transform3D, along: float) -> Transform3D:
	var to := _there * Transform3D(Basis(Vector3.UP, PI * 0.5) if _deep else Basis.IDENTITY, Vector3(0.0, KCharPack.FOOT if how == "pack" else 0.0, 0.0))
	if along >= 1.0:
		return to
	var a := on.origin - him
	var b := to.origin - him
	var way := lerp_angle(atan2(a.x, a.z), atan2(b.x, b.z), along)
	var off := lerpf(Vector2(a.x, a.z).length(), Vector2(b.x, b.z).length(), along)
	return Transform3D(on.basis.get_rotation_quaternion().slerp(to.basis.get_rotation_quaternion(), along),
		him + Vector3(sin(way) * off, lerpf(a.y, b.y, along), cos(way) * off))


# ---- on him

## put where his hands are, as his figure has just been posed or as `on` is, the skeleton that he shares with other far people; or where he has set it down
func put(e: Dictionary, on: Skeleton3D = null) -> void:
	var fig: KCharFigure = e["fig"]
	node.visible = true
	if _pack != null:
		_strip(fig, _low < 0.5)
		_pack.hide_band(_low > 0.0)
	var actor := e["actor"] as Node3D
	if _low >= 1.0:
		# it stands where it is, whichever way he turns
		var at := (actor.get_parent() as Node3D).global_transform * _between(Vector3.ZERO, Transform3D.IDENTITY, 1.0)
		if not node.top_level:
			node.top_level = true
			node.global_transform = at
		elif node.global_transform != at:
			node.global_transform = at
		return
	node.top_level = false
	var sk := on if on != null else fig.skeleton
	_on_him(fig, sk, fig.transform * fig.skeleton.transform)
	if _low > 0.0:
		node.transform = actor.transform.affine_inverse() * _between(actor.position, actor.transform * node.transform, smoothstep(0.0, 1.0, _low))


func _on_him(fig: KCharFigure, sk: Skeleton3D, to: Transform3D) -> void:
	if how == "pack":
		# along his back from his hips to his neck, square to his shoulders
		var hips := to * _joint(sk, "Hips")
		var up := (to * _joint(sk, "Neck") - hips).normalized()
		var across := to * _joint(sk, "LeftArm") - to * _joint(sk, "RightArm")
		across = (across - up * across.dot(up)).normalized()
		var ahead := across.cross(up)
		var back := maxf(_thick.x, _thick.y - (to * _joint(sk, "Spine1") - hips).dot(ahead)) + CLOTHES * fig.size
		node.transform = Transform3D(Basis(-across, up, -ahead), hips + up * FROM_HIPS - ahead * (back + reaches))
		_pack.worn(to * _whole(sk, "Head"), to * _whole(sk, "RightHand"), to * _whole(sk, "LeftHand"), node.transform)
		return
	var right := to * _joint(sk, "RightHand")
	match how:
		"arms":
			var left := to * _joint(sk, "LeftHand")
			var across := (left - right).normalized()
			var ahead := across.cross(Vector3.UP).normalized()
			var up := ahead.cross(across)
			node.basis = Basis(across, up, ahead) * turned
			node.position = (left + right) * 0.5 + up * (OVER * his - sinks) + ahead * maxf(PALM * his, reaches - BEHIND * his)
		"back":
			var up := -HANGS.normalized()
			var ahead := (Vector3.BACK - up * up.z).normalized()
			node.basis = Basis(up.cross(ahead), up, ahead)
			node.position = right + FIST * his - up * neck
		"shoulder":
			var shoulder := to * _joint(sk, "RightArm")
			node.basis = turned
			node.position = Vector3((to * _joint(sk, "Head")).x - BESIDE * fig.size - reaches, maxf(shoulder.y + ON_SHOULDER * his, right.y + ON_HAND), shoulder.z)


# where a joint is in its skeleton's space (Skeleton3D's own answer comes a frame late),
static func _joint(sk: Skeleton3D, bone: String) -> Vector3:
	var b := sk.find_bone(bone)
	var at := sk.get_bone_pose_position(b)
	b = sk.get_bone_parent(b)
	while b >= 0:
		at = sk.get_bone_pose(b) * at
		b = sk.get_bone_parent(b)
	return at


# and how it is turned as well
static func _whole(sk: Skeleton3D, bone: String) -> Transform3D:
	var b := sk.find_bone(bone)
	var at := sk.get_bone_pose(b)
	b = sk.get_bone_parent(b)
	while b >= 0:
		at = sk.get_bone_pose(b) * at
		b = sk.get_bone_parent(b)
	return at
