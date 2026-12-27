extends RefCounted
## What somebody of a town's crowd carries, drawn on him: the goods his town says he has, the kilograms it says, as full-size units of the item catalogue
## (KratorItemCatalog.instantiate_cargo, krator/CARGO.md), and the clip he goes in with them. A sack hangs over his shoulder, its neck in his fist; what is
## too long to be held before him lies on his shoulder, a hand on it; everything else he has in both arms.
##
## The load hangs on the node that the town moves (an entry's "actor"), not on a bone. So it is as large on a short body as on a tall one, keeps upright
## while he sways, turns with him, and is out of sight when he is. put() lays it where his hands are, each time his figure has been stepped: his
## clip has his hands where a load is held (KCharLaden's walk_armful, walk_sack), and the load follows them, whoever's hands they are.
##
## KratorSimCrowd.loads_from asks for it. tests/character/carried_load_test.gd holds it to the hands, and out of the body and the face.
const KCharLoad := preload("res://krator/character/kchar_load.gd")
const KCharLaden := preload("res://krator/character/kchar_laden.gd")

const CLIP := {"arms": "walk_armful", "back": "walk_sack", "shoulder": "walk_sack"}      # how he has it -> what he goes in
const LONG := 0.9                # metres: what is wider lies on a shoulder
const BED := Vector2(0.7, 0.5)   # metres, across and ahead: what his arms take, for the layout of the units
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

var good := ""
var culture := ""
var kg := 0.0
var how := ""                    # "arms", "back" or "shoulder"
var clip := ""                   # what he goes in
var node: Node3D                 # the units, on his actor
var his := 1.0                   # how long his arms are, against a man's
var turned := Basis.IDENTITY     # its longer side across, in his arms, or ahead, on his shoulder
var reaches := 0.0               # metres from its middle to the side towards him
var sinks := 0.0                 # how far it goes down between his palms
var neck := 0.0                  # how far up a sack his fist is
var _parts: Array[MeshInstance3D] = []          # what is large enough of them to be seen from afar
var _shades := false
var _drawn := ""                 # the units, as the catalogue names what it has laid out


## somebody's load made, changed or taken away, as his entry has it now: "load", a good ("" for nothing), "load_kg", and "load_culture", whose
## marks it bears. `cat`: his town's catalogue. What is drawn of it is his entry's "carries"; there is none if he has nothing. Who takes a load up puts
## away what he was holding: a tool, or that of whoever had his place in the pool before him
static func sync(e: Dictionary, cat: KratorItemCatalog) -> void:
	var has: KCharLoad = e.get("carries")
	var goods: String = e.get("load", "")
	var kilos: float = e.get("load_kg", 0.0) if goods != "" and e["fig"] is KCharFigure and not bool(e.get("fight", false)) else 0.0
	var marks: String = e.get("load_culture", "")
	if has != null and (kilos <= 0.0 or has.good != goods or has.culture != marks):
		has.node.queue_free()
		e.erase("carries")
		has = null
	if kilos <= 0.0:
		return
	if has == null:
		has = KCharLoad.new()
		has._take(goods, kilos, marks, cat, e["fig"])
		(e["actor"] as Node3D).add_child(has.node)
		e["carries"] = has
		if e["fig"].held["R"] != null or e["fig"].held["L"] != null:
			e["fig"].hold({})
			e["last_hold_sig"] = ""              # (the crowd gives it back when it is asked for again)
	elif has.kg != kilos:
		has.kg = kilos
		cat.sync_cargo(has.node, kilos)
		has._look()


func _take(goods: String, kilos: float, marks: String, cat: KratorItemCatalog, fig: KCharFigure) -> void:
	good = goods
	kg = kilos
	culture = marks
	node = cat.instantiate_cargo(goods, kilos, marks, {"bed": BED})
	node.visible = false                     # (until it is in his hands)
	his = fig.size * (fig.skeleton.get_bone_pose_position(fig.skeleton.find_bone("RightForeArm")).length()
		+ fig.skeleton.get_bone_pose_position(fig.skeleton.find_bone("RightHand")).length()) / KCharLaden.ARM
	how = "back" if str(cat.cargo_prop_ids(goods)[0]).contains("sack") else "arms"
	_look()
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
	var size := Vector3.ZERO
	for part in all:
		var at := part.transform
		var up := part.get_parent() as Node3D
		while up != node:
			at = up.transform * at
			up = up.get_parent() as Node3D
		to.append(at)
		var box := at * part.get_aabb()
		size = size.max(box.position.abs().max(box.end.abs()) * Vector3(2.0, 1.0, 2.0))
		if box.get_longest_axis_size() >= SMALL:
			part.visibility_range_end = 0.0
			_parts.append(part)
	if how == "arms" and maxf(size.x, size.z) > LONG:
		how = "shoulder"
	turned = Basis.IDENTITY
	if how == "arms" and size.z > size.x:
		turned = Basis(Vector3.UP, PI * 0.5)
	elif how == "shoulder" and size.x > size.z:
		turned = Basis(Vector3.UP, -PI * 0.5)     # (its front is on the outside)
	reaches = minf(size.x, size.z) * 0.5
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


## whether it casts a shadow, as he does near by
func shade(on: bool) -> void:
	if on == _shades:
		return
	_shades = on
	for part in _parts:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## put where his hands are, as his figure has just been posed or as `on` is, the skeleton that he shares with other far people
func put(e: Dictionary, on: Skeleton3D = null) -> void:
	var fig: KCharFigure = e["fig"]
	var sk := on if on != null else fig.skeleton
	var to := fig.transform * fig.skeleton.transform
	var right := to * _joint(sk, "RightHand")
	node.visible = true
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


# where a joint is in its skeleton's space (Skeleton3D's own answer comes a frame late)
static func _joint(sk: Skeleton3D, bone: String) -> Vector3:
	var b := sk.find_bone(bone)
	var at := sk.get_bone_pose_position(b)
	b = sk.get_bone_parent(b)
	while b >= 0:
		at = sk.get_bone_pose(b) * at
		b = sk.get_bone_parent(b)
	return at
