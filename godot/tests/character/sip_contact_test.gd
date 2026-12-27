extends SceneTree
## A sip or a bite meets the lips with the held prop's own contact (props.json point: its rim, its spout's tip, its first
## bite), headless:
##   python3 tools/harness.py lock --desc "the prop's own point at the lips" --lane auto --stall 60 -- godot --headless --path godot --script res://tests/character/sip_contact_test.gd
## Until 2026-12-25 KCharFigure._to_face took one point per clip to the lips, the plain cup's, whatever the hand held: a
## 15 cm goblet's rim stood at the eyes. On the man, the woman and the giant, in every clip with a face record at sip or
## mouth and at the middle of its span:
##   - the lips meet the drawn model of each prop with a point at that point, held in the clip's hand;
##   - a prop without a point, and the empty hand, stand as the clip's own point puts them;
## and in either hand each point is a contact on the prop's model: a vessel's on the top edge of its rim, on the face's
## side; a spout's or a pipe's at its end; a food's on its first bite.
## And the drink or the food is in the hand the clip lifts (KCharFigure.hold_for): in every row of activities.json, standing
## and at each piece of furniture, and for Skywatch's citizens and the traders at its taverns, who have their own table.
## A pot that leaves in the left hand stands ahead of the fist, as in the right.
## Negatives: the old rule (class Old), three of the old points, the hands the rows name and the pots' old turn fail the same
## measures. A prop whose model this checkout lacks is left out and counted (pieces/ is not in git).

const DIR := "res://data/characters"
const BODIES := ["mpfb_male", "mpfb_female", "mpfb_giant"]
const LIPS := 0.005                  # metres the contact may stand off the lips
const FACE := Vector3(0.788, 0.0, -0.616)   # out of the grip toward the face in every sip and bite clip, either hand
const BIG := 1000.0                  # models are asked at this size: the engine's rays pass over triangles under 5 mm2
const SPOUTS := ["liz_shang_jue_spore_cup", "coy_ostrich_egg_spout_flask"]
## Longer than the woman's arm in the drinking clips: it is straight, and she has them deeper in the mouth
const TOO_LONG := ["coy_snout_mutton_fungus_skewer", "kor_roasted_stormpod_cone", "br_smoked_riverfish_skewer", "Bite_BdtTeiLeteDriedFish", "Bite_BdtLakeReaverSmokedFish", "Bite_BdtBargewreckerEel", "coy_ostrich_egg_spout_flask"]
## Points the props had before they were measured: a rim's far side, a mug's open middle, a loaf's top behind the bite
const OLD_POINTS := {"guari_double_dark_goblet": [0.038, 0.146, 0.058], "Sip_HookfleetRanjrumTotMug": [0.028, 0.092, 0.0], "fg_bellseed_starberry_bannock": [0.0, 0.028, -0.002]}


## the rule before: the clip's own point for every prop, and only an upright one turned over in the left hand
class Old extends KCharFigure:
	func _own_point(_side: String) -> Variant:
		return null

	func _half_round(side: String, id: Variant) -> bool:
		return id != null and props.get(id, {}).get("upright") != null and super(side, id)


var passes := 0
var fails := 0


func ok(good: bool, what: String) -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("PASS  " if good else "FAIL  ", what)


func _init() -> void:
	for body: String in BODIES:
		if not FileAccess.file_exists("%s/pieces/%s/anims.glb" % [DIR, body]) and body != "mpfb_giant":
			print("sip_contact_test: skipped, this checkout has no character pieces (godot/tools/link_pieces.py)")
			print("sip_contact_test: 0 passed, 0 failed")
			quit(0)
			return
	for body: String in BODIES:
		var fig := _figure(KCharFigure.new(), body)
		var old := _figure(Old.new(), body)
		var pointed := _pointed(fig)
		if body == BODIES[0]:
			_contacts(fig, pointed)
			_hands(fig)
		for clip: String in _clips(fig):
			_settle(fig, clip)
			_settle(old, clip)
			var off := []
			var long := []
			var missed := 0
			for id: String in pointed:
				var d := _off(fig, clip, id)
				if d > LIPS and body == "mpfb_female" and TOO_LONG.has(id) and _arm_straight(fig, clip):
					long.append(id)
				elif d > LIPS:
					off.append("%s %.0f mm" % [id, d * 1000.0])
				missed += int(_off(old, clip, id) > LIPS)
			var what := "%s %s (%s): " % [body, clip, fig.clip_data[clip]["face"]["hand"]]
			ok(pointed.size() > 0 and off.is_empty(), "%s%d props' own points at the lips%s%s" % [what, pointed.size() - long.size() - off.size(), "" if long.is_empty() else ", %d longer than the arm" % long.size(), "" if off.is_empty() else ", OFF: " + ", ".join(off)])
			ok(missed > 0.9 * pointed.size(), "%sthe old rule fails this for %d of the %d%s" % [what, missed, pointed.size(), _goblet(old, clip)])
			var plain := _plain(fig, clip)
			var moved: Array = plain.filter(func(id: Variant) -> bool: return _clips_own(fig, clip, id) > LIPS or not _same(fig, old, clip, id))
			ok(plain.size() > 1 and moved.is_empty(), "%s%d props without a point and the empty hand as before%s" % [what, plain.size() - 1, "" if moved.is_empty() else ", NOT " + str(moved)])
		fig.free()
		old.free()
	print("sip_contact_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _figure(fig: KCharFigure, body: String) -> KCharFigure:
	fig.load_body(DIR, body)
	root.add_child(fig)
	fig.apply({"sex": "female" if body == "mpfb_female" else "male", "morph": {}})
	return fig


## the clips that bring a cup or a bite to the mouth and are baked here
func _clips(fig: KCharFigure) -> Array:
	return fig.clip_data.keys().filter(func(c: String) -> bool:
		return fig.player.has_animation(c) and String(fig.clip_data[c].get("face", {}).get("at", "")) in ["sip", "mouth"])


## the props with a point whose models are here
func _pointed(fig: KCharFigure) -> Array:
	var all: Array = fig.props.keys().filter(func(id: String) -> bool: return fig.props[id].get("point") != null)
	var here: Array = all.filter(func(id: String) -> bool: return _here(fig, id))
	print("%d props have a point of their own, %d of them have their model here" % [all.size(), here.size()])
	return here


func _here(fig: KCharFigure, id: String) -> bool:
	return FileAccess.file_exists("%s/%s" % [DIR, fig.props[id].get("glb", "pieces/props/%s.glb" % id)])


## what the clip may hold in that hand that has no point, and the empty hand
func _plain(fig: KCharFigure, clip: String) -> Array:
	var out: Array = [null]
	for id: String in ["cup", "bread"] + Array(fig.clip_data[clip].get("hold", {}).get(_side(fig, clip), [])):
		if not out.has(id) and fig.props.has(id) and fig.props[id].get("point") == null and _here(fig, id):
			out.append(id)
	return out


## the blend from the clip before is over
func _settle(fig: KCharFigure, clip: String) -> void:
	fig.play(clip)
	for k in 12:
		fig._process(1.0 / 30.0)


func _side(fig: KCharFigure, clip: String) -> String:
	return String(fig.clip_data[clip]["face"]["hand"])


## the clip at the middle of its first span with the hand at the face, that prop in the hand
func _pose(fig: KCharFigure, clip: String, id: Variant) -> void:
	var fc: Dictionary = fig.clip_data[clip]["face"]
	var span: Array = fc["when"][0]
	fig.hold({_side(fig, clip): id})
	fig.player.seek((float(span[0]) + float(fc.get("ease", 0.2)) + float(span[1])) * 0.5, true)
	fig._process(0.001)


func _grip(fig: KCharFigure, side: String) -> Transform3D:
	return fig._gp(int(fig.skel["hands"][side]["bone"])) * fig._grip_t(side)


func _model(fig: KCharFigure, side: String) -> Node3D:
	return fig._holders[side].get_child(0) as Node3D


func _food(p: Dictionary) -> bool:
	return String((p.get("edible", {}) as Dictionary).get("kind", "")) == "food"


## the prop's contact in its model's own frame: point; in the left hand, where a vessel has gone half round the grip's X, a
## round rim's edge toward the face is the mirrored one, and a horn's or a spout's is point_l; a food with a point_l lies
## there as it is modelled
func _contact(p: Dictionary, side: String) -> Vector3:
	var pt: Array = p["point"]
	var own: Variant = p.get("point_l") if side == "L" else null
	if side == "R" or _food(p) or p.get("upright") == null:
		return Vector3(pt[0], pt[1], pt[2]) if own == null else Vector3(own[0], own[1], own[2])
	return Vector3(pt[0], pt[1], -float(pt[2])) if own == null else Vector3(own[0], -float(own[1]), -float(own[2]))


## how far from its contact the lips meet the drawn prop
func _off(fig: KCharFigure, clip: String, id: String) -> float:
	_pose(fig, clip, id)
	if fig.face_w < 0.99:
		return INF
	var side := _side(fig, clip)
	var at: Vector3 = (_grip(fig, side) * _model(fig, side).transform).affine_inverse() * (fig._face_point("mouth")[0] as Vector3)
	return at.distance_to(_contact(fig.props[id], side))


func _arm_straight(fig: KCharFigure, clip: String) -> bool:
	var arm: Array = fig.skel["hands"][_side(fig, clip)]["arm"]
	var elbow := fig._gp(int(arm[1])).origin
	return (elbow - fig._gp(int(arm[0])).origin).angle_to(fig._gp(int(arm[2])).origin - elbow) < deg_to_rad(10.0)


func _goblet(old: KCharFigure, clip: String) -> String:
	var id := "guari_double_dark_goblet"
	return ", the double goblet's rim %.0f mm off" % (_off(old, clip, id) * 1000.0) if _here(old, id) else ""


## how far the clip's own point stands from the clip's place at the face, for a prop without a point
func _clips_own(fig: KCharFigure, clip: String, id: Variant) -> float:
	_pose(fig, clip, id)
	var fc: Dictionary = fig.clip_data[clip]["face"]
	var pt: Array = fc["point"]
	var over: bool = fc["hand"] == "L" and id != null and fig.props[id].get("upright") != null and float(fig.props[id]["upright"][1]) != 0.0
	return (_grip(fig, fc["hand"]) * Vector3(pt[0], -float(pt[1]) if over else float(pt[1]), pt[2])).distance_to(fig._face_point(fc["at"])[0])


## the hand and the prop of the pose _clips_own left stand as under the old rule
func _same(fig: KCharFigure, old: KCharFigure, clip: String, id: Variant) -> bool:
	_pose(old, clip, id)
	var side := _side(fig, clip)
	return _grip(fig, side).is_equal_approx(_grip(old, side)) and (id == null or _model(fig, side).transform.is_equal_approx(_model(old, side).transform))


# ---- is what the clip brings to the mouth in the hand it lifts
func _hands(fig: KCharFigure) -> void:
	var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR + "/activities.json"))
	var clips := _clips(fig)
	var n := 0
	var wrong := []
	var named := 0
	for act: String in table["activities"]:
		var a: Dictionary = table["activities"][act]
		if not clips.any(func(c: String) -> bool: return JSON.stringify(a).contains('"%s"' % c)):
			continue
		var who: Array = [["people", null]]
		for by: String in ["people", "role", "trade"]:
			for k: String in a.get("by_" + by, {}):
				who.append([by, k])
		for at: Variant in [null] + a.get("by_furniture", {}).keys():
			for w: Array in who:
				var seen := []
				for sd in 24:                                    # a row with several clips draws one by the seed
					var r := KChar.activity(table, act, {"seed": sd, "furniture": at, w[0]: w[1]})
					if seen.has(r["clip"]) or not clips.has(r["clip"]):
						continue
					seen.append(r["clip"])
					var row: Dictionary = r["prop"] if r["prop"] is Dictionary else {}
					if row.values() == ["qirba_waterskin"]:   # it hangs from its sling: lifted, the bag goes through the neck
						continue
					n += 1
					named += int(not _lifts(fig, r["clip"], row))
					if not _lifts(fig, r["clip"], fig.hold_for(r["clip"], row)):
						wrong.append("%s %s %s %s %s" % [act, w[1], at, r["clip"], row])
	ok(n > 200 and wrong.is_empty(), "%d times a row of activities.json sips or bites, the drink or the food is in the hand lifted%s" % [n, "" if wrong.is_empty() else ", NOT:\n        " + "\n        ".join(wrong)])
	ok(named > 40, "in the hands the rows name, %d of them are not" % named)
	var town: GDScript = load("res://skywatch/sw_sim_layer.gd")
	var off := []
	for act: String in ["DRINK", "EAT"]:
		for sd in 6:
			for hero: String in ["", "barista", "ambro"]:
				var c := {"act": act, "seed": sd, "hero_kind": hero, "role": ""}
				var clip: String = town.call("_clip_for_citizen_activity", c)
				if clips.has(clip) and not _lifts(fig, clip, town.call("_hold_spec_for_citizen", c)):
					off.append("%s %s %s" % [hero if hero != "" else "seed %d" % sd, act, clip])
	for good: String in ["spiced_chai", "spirits", "flatbread"]:
		var v := {"task": "tavern", "moving": false, "acted": true, "has_look": false, "bought": good}
		if not _lifts(fig, town.call("_visitor_clip", v), {"R": "goad", "L": town.call("_visitor_table_prop", v)}):
			off.append("a trader's " + good)
	var none: bool = _lifts(fig, "drink", {"R": "copper_lota"}) or _lifts(fig, "drink", {"R": "brass_astrolabe"}) or _lifts(fig, "drink", {"R": "goad", "L": "abacus_ledger"})
	ok(off.is_empty() and not none, "Skywatch's citizens and traders lift what they drink and eat%s" % ("" if off.is_empty() else ", NOT " + str(off)))
	for id: String in ["dasri_qishr_jebena_pot", "ord_viridian_council_kettle"]:
		if not _here(fig, id):
			print("left out, no model here: ", id)
			continue
		fig.hold({"R": null, "L": id})
		var pot := _model(fig, "L")
		var mid := KCharFigure._prop_box(pot).get_center()
		var old := Basis(Vector3.RIGHT, PI) * mid                 # half round the grip's X, over the forearm
		ok((pot.transform * mid).z > 0.05 and old.z < -0.05, "%s, in the left hand by its handle, stands %.0f mm ahead of the fist (turned the old way %.0f)" % [id, (pot.transform * mid).z * 1000.0, old.z * 1000.0])


## the hand the clip lifts has the food, in a clip that eats, or the drink, in one that drinks; or the other where neither
## hand has that; or what the clip is made round (a conch is blown)
func _lifts(fig: KCharFigure, clip: String, hold: Dictionary) -> bool:
	if ((fig.clip_data[clip].get("hold", {}) as Dictionary).get(_side(fig, clip), []) as Array).has(hold.get(_side(fig, clip))):
		return true
	var kinds := {}
	for side: String in ["R", "L"]:
		kinds[side] = {"cup": "drink", "bread": "food", "bowl": "food"}.get(hold.get(side), fig._edible_kind(hold.get(side)))
	var want := ["food", "drink"] if clip in ["ual_consume", "voth_eat_tamale_flatbread"] else ["drink", "food"]
	return kinds[_side(fig, clip)] == want[0 if kinds.values().has(want[0]) else 1]


# ---- is each point where a mouth meets the prop: asked of its model
func _contacts(fig: KCharFigure, pointed: Array) -> void:
	var bad := []
	for id: String in pointed:
		fig.hold({"R": id})
		var s := _shape(_model(fig, "R"))
		for side: String in ["R", "L"]:
			var why := _wrong(id, fig.props[id], s, _contact(fig.props[id], side), side)
			if why != "":
				bad.append("%s in %s: %s" % [id, side, why])
		if OLD_POINTS.has(id):
			var o: Array = OLD_POINTS[id]
			var was := _wrong(id, fig.props[id], s, Vector3(o[0], o[1], o[2]), "R")
			ok(was != "", "%s's old point is caught: %s" % [id, was])
	fig.hold({})
	ok(bad.is_empty(), "%d props' points are contacts in either hand%s" % [pointed.size(), "" if bad.is_empty() else ", NOT:\n        " + "\n        ".join(bad)])


## what is wrong with a contact c (in the model's frame) for a mouth on the face's side of that hand; "" when nothing is
func _wrong(id: String, p: Dictionary, s: Dictionary, c: Vector3, side: String) -> String:
	if _food(p):
		return "" if s.has("Bite_0") and _touches(s["Bite_0"], c, 0.008) else "not on the first bite"
	if not _touches(s["all"], c, 0.004):
		return "not on the model"
	if p.get("upright") == null or SPOUTS.has(id):   # a pipe's end, a spout's tip: nothing of it lies farther out
		var out := (c if p.get("upright") == null else Vector3(c.x, 0.0, c.z)).normalized()
		for v: Vector3 in s["points"]:
			if (v - c).dot(out) > 0.015:
				return "not at the end, which is %.0f mm on" % ((v - c).dot(out) * 1000.0)
		return ""
	var face := FACE if side == "R" else Vector3(FACE.x, 0.0, -FACE.z)
	for v: Vector3 in s["points"]:
		var o := v - c
		var flat := Vector3(o.x, 0.0, o.z)
		if o.y > 0.012 and flat.length() < 0.012:
			return "not at the rim, which is %.0f mm up" % (o.y * 1000.0)
		if absf(o.y) < 0.012 and o.dot(face) > 0.012 and (flat - face * o.dot(face)).length() < 0.015:
			return "not on the face's side of the rim, which is %.0f mm on" % (o.dot(face) * 1000.0)
	return ""


## a model without its liquid: its points, its triangles (all) and its first bite's (Bite_0)
func _shape(m: Node3D) -> Dictionary:
	var out := {}
	var all := PackedVector3Array()
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false) + ([m] if m is MeshInstance3D else []):
		var t := Transform3D()
		var n: Node = mi
		while n != m:
			t = (n as Node3D).transform * t
			n = n.get_parent()
		var f: PackedVector3Array = t * mi.mesh.get_faces()
		if mi.name == "Bite_0":
			out["Bite_0"] = _tri(f)
		if not String(mi.name) in ["Sip_0", "Sip_1", "Sip_2"]:
			all.append_array(f)
	out["all"] = _tri(all)
	out["points"] = all
	return out


func _tri(f: PackedVector3Array) -> TriangleMesh:
	var t := TriangleMesh.new()
	t.create_from_faces(Transform3D(Basis.from_scale(Vector3.ONE * BIG), Vector3.ZERO) * f)
	return t


## a surface of the mesh lies within r of p, along one of 26 ways through it
func _touches(t: TriangleMesh, p: Vector3, r: float) -> bool:
	for x: int in [-1, 0, 1]:
		for y: int in [-1, 0, 1]:
			for z: int in [-1, 0, 1]:
				if x != 0 or y != 0 or z != 0:
					var d := Vector3(x, y, z).normalized()
					var hit := t.intersect_ray((p - d * r) * BIG, d)
					if not hit.is_empty() and (hit["position"] as Vector3).distance_to(p * BIG) <= r * BIG:
						return true
	return false
