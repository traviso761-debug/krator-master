extends "res://sanctum/sn_touch.gd"
## DALAB TRADE MISSION & BIO-HUB INTERFACE (E, Alt, Ctrl, I, Esc):
## Reuses sanctum/sn_touch.gd whole, bound to Dalab lore (td_words.gd) and wares (td_wares.gd),
## with bespoke in-bag inspections for the Assessor's clues & live crowd highlight shapes.

const TdWords := preload("res://thalaba_dalab/td_words.gd")
const TdWares := preload("res://thalaba_dalab/td_wares.gd")


func _init() -> void:
	words = TdWords
	wares = TdWares


func look_at_own(id: String) -> bool:
	if id == "td_tally_stick":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.70)
		var stamped := bool((host.get("flags") as Dictionary).get("tithe_stamped", false))
		rd.call("observe", "Thalaba Sultan's Tally-Stick",
			"Stamped and sealed at the Counting-House scales: 40 kg hearthseed & 8 t hearth-wax certified for Thalaba's tithe." if stamped else
			"Unstamped cedar revenue stick. Present it at the Sultan's 10%/20% Haul Tithe Scales in the Counting-House.")
		return true
	if id == "td_dagod_token":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.85)
		rd.call("observe", "Dagod's Eye-Token",
			"Heavy turquoise stoneware scrip embossed with the Radiating Eye. Accepted at the Token Post and for KMods bio-grafts in the Grafting Rotunda.")
		return true
	if id == "td_boot_buckle":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.65)
		var matched := bool((host.get("flags") as Dictionary).get("buckle_matched", false))
		rd.call("observe", "Missing Muleteer's Brass Boot-Buckle",
			"Matches left boot #11 in the hidden Specimen Wing beneath the clinic — proving the 'Discharged Recovered' ledger entry was a lie." if matched else
			"Stamped with a valley drover's double-crescent mark. Compare it against the Public Patient Discharge Ledger — and whatever lies beneath the clinic.")
		return true
	if id == "td_phial_09":
		host.call("sound", "bell", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.55)
		rd.call("observe", "Cracked Teal Phial (#09) & Vrivolci Tartan",
			"Exogenous Giant-hormone glass phial wrapped in Free-Giant checked wool from beyond the passes. Unrest is quietly stirring inside the Giant Guardhouse.")
		return true
	return super.look_at_own(id)


## Override Sanctum robe highlight builder so [Alt] outlines all 60 sculpted Dalabites, Giants & locals cleanly!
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
		var is_giant := bool(cit.get("is_giant", false))
		out.append({
			"id": "folk/" + id, "kind": "talk", "at": at + Vector3(0, 2.5 if is_giant else 1.25, 0),
			"name": str(((host.get("sim") as Node).call("describe", cit) as Array)[0]),
			"far": TALK_M + 3.0,
			"shapes": [p_root],
		})
	return out
