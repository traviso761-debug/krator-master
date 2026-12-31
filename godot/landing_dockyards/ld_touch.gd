extends "res://sanctum/sn_touch.gd"
## THE LANDING DOCKYARDS & QUAY INTERFACE (E, Alt, Ctrl, I, Esc):
## Reuses sanctum/sn_touch.gd whole, bound to ld_words.gd & ld_wares.gd,
## with bespoke in-bag inspections and live [Alt] outlines for all 64 harbor citizens.

const LdWords := preload("res://landing_dockyards/ld_words.gd")
const LdWares := preload("res://landing_dockyards/ld_wares.gd")


func _init() -> void:
	words = LdWords
	wares = LdWares


func look_at_own(id: String) -> bool:
	if id == "ld_ferry_ticket":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.65)
		rd.call("observe", "Lake Qiblai Public Ferry Slip",
			"Stamped linen passage slip valid on the Lower Xanadu Lake crossings between The Landing, the three Alph agricultural hamlets, and Gihon.")
		return true
	if id == "ld_sounding_lead":
		host.call("sound", "scale", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.70)
		rd.call("observe", "Brass Harbor Sounding-Lead & Line",
			"A three-pound cast-brass plumb weight with a recessed tallow cup at its heel for picking up bottom silt across the cataract shoals.")
		return true
	if id == "ld_claw_talisman":
		host.call("sound", "mallet", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.75)
		rd.call("observe", "Chalked Claw-Mark Shipping Tally",
			"Recovered beside the smashed Fifth Coffer in the drained drydock pump-cellar: a notched teak dock-tally scarred with three parallel talon marks — somebody inside the yard is counting every bullion wagon leaving for Qiblai.")
		return true
	if id == "ld_sealed_waybill":
		host.call("sound", "scale", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.70)
		rd.call("observe", "Harbormaster's Sealed Bullion Waybill",
			"Countersigned assay register for the forty-eight-kilometre Gihon barge run: four-fifths of Strongwall's gold bullion, Lightwall moonglass crates, and the Sultan's Fifth opal chests.")
		return true
	return super.look_at_own(id)


## Override Sanctum robe highlight builder so [Alt] outlines all 64 harbor citizens cleanly!
func _people(c: Dictionary) -> Array:
	var out: Array = []
	var fk: Node = host.get("folk")
	if fk == null:
		return out
	var st: Dictionary = fk.get("_st")
	var pups: Dictionary = fk.get("_puppets")
	for id: String in st:
		var s: Dictionary = st[id]
		var at: Vector3 = s["at"]
		if not bool(s.get("on", false)) or at.distance_to(c["viewer"]) > TALK_M:
			continue
		var p_root: Node3D = fk.call("figure_root", id) if fk.has_method("figure_root") else (pups.get(id, {}) as Dictionary).get("root", null)
		if p_root == null or not is_instance_valid(p_root):
			continue
		var cit: Dictionary = (host.get("sim") as Node).call("_cit", id)
		out.append({
			"id": "folk/" + id, "kind": "talk", "at": at + Vector3(0, 1.25, 0),
			"name": str(((host.get("sim") as Node).call("describe", cit) as Array)[0]),
			"far": TALK_M + 3.0,
			"shapes": [p_root],
		})
	return out
