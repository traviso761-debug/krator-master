extends "res://sanctum/sn_touch.gd"
## HOUSE OF THE RARE DEVISERS HQ INTERFACE ([E], [Alt], [Ctrl], [I], [P]).

const WordsWares := preload("res://rare_devisers/rd_words_wares.gd")


func _init() -> void:
	words = WordsWares
	wares = WordsWares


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
