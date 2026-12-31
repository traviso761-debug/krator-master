extends "res://sanctum/sn_touch.gd"
## THE FAIRGROUND AT PHĒR — INTERFACE (E, Alt, Ctrl, I, Esc):
## Reuses sanctum/sn_touch.gd whole, bound to pf_words.gd & pf_wares.gd,
## with bespoke in-bag inspections and live [Alt] crowd outlines.

const PfWords := preload("res://pher_fairground/pf_words.gd")
const PfWares := preload("res://pher_fairground/pf_wares.gd")


func _init() -> void:
	words = PfWords
	wares = PfWares


func look_at_own(id: String) -> bool:
	if id == "pf_ferry_manifest":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.65)
		rd.call("observe", "Cross-Lake Ferry Passage Slip (Erehwon -> Phēr)",
			"Stamped harbour receipt for the north-shore crossing across Lake Erehwon to Phēr's Lower Fair Square.")
		return true
	if id == "pf_broken_seal":
		host.call("sound", "glass", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.65)
		rd.call("observe", "Broken Scarlet Excise Wax-Seal",
			"Half a scarlet Queue-3 Bonded Spirits seal found by the wharf — scraped clean along one edge and re-pressed with a slightly too-wide rim. Compare it at the Customs Excise Stamp Bench or trace its match down beneath the jetty.")
		return true
	if id == "pf_forged_die":
		host.call("sound", "stamp", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.70)
		rd.call("observe", "Smuggler's Counterfeit Brass Excise Die",
			"Heavy brass hand-cut forgery of Phēr's Queue-3 Customs Bonded Spirits seal — proof of how twenty casks slipped straight down the timber cask-chute into the Swīṭ Siṭrīm reed cove!")
		return true
	if id == "pf_champion_rosette":
		host.call("sound", "bell", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.70)
		rd.call("observe", "Phēr Fairground Contender's Rosette",
			"Braided saffron-and-cobalt silk rosette earned in the North Gate qualifying trial — unlocks the Ringmaster's formal exhibition summons in the Grand Exhibition Arena!")
		return true
	return super.look_at_own(id)


## Override Sanctum robe highlight builder so [Alt] outlines all 68 fairground citizens cleanly!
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
