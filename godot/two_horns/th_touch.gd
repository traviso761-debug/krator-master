extends "res://sanctum/sn_touch.gd"
## TWO-HORNS HQ INTERFACE ([E], [Alt], [Ctrl], [I], [P]).

const WordsWares := preload("res://two_horns/th_words_wares.gd")


func _init() -> void:
	words = WordsWares
	wares = WordsWares


func look_at_own(id: String) -> bool:
	if id == "th_half_tally_114a":
		var matched := bool((host.get("flags") as Dictionary).get("tally_114_matched", false))
		rd.call("observe", "Strongbow Half-Tally (#114-A)",
			"Matched grain-for-grain to #114 on the Great Hall wall — tied with a Black Ninth silk knot." if matched else
			"Compare its juniper grain against the Wall of 1,200 Unclaimed Winter Tallies in the Great Hall.")
		return true
	return super.look_at_own(id)


func _people(c: Dictionary) -> Array:
	var out: Array = []
	var fk: Node = host.get("folk")
	if fk == null: return out
	var st: Dictionary = fk.get("_st")
	for id: String in st:
		var s: Dictionary = st[id]
		var at: Vector3 = s["at"]
		if not bool(s.get("on", false)) or at.distance_to(c["viewer"]) > TALK_M:
			continue
		var p_root: Node3D = fk.call("figure_root", id)
		if p_root == null or not is_instance_valid(p_root): continue
		var cit: Dictionary = (host.get("sim") as Node).call("_cit", id)
		out.append({"id": "folk/" + id, "kind": "talk", "at": at + Vector3(0, 1.28, 0), "name": str(((host.get("sim") as Node).call("describe", cit) as Array)[0]), "far": TALK_M + 3.0, "shapes": [p_root]})
	return out
