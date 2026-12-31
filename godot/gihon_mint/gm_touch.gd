extends "res://sanctum/sn_touch.gd"
## GIHON FORBIDDEN CITY, IMPERIAL MINT & HEIR'S PALACE INTERFACE (E, Alt, Ctrl, I, Esc):
## Reuses sanctum/sn_touch.gd whole, bound to gm_words.gd & gm_wares.gd, with bespoke in-bag
## inspections and live crowd highlight shapes for all 76 citizens.

const GmWords := preload("res://gihon_mint/gm_words.gd")
const GmWares := preload("res://gihon_mint/gm_wares.gd")


func _init() -> void:
	words = GmWords
	wares = GmWares


func look_at_own(id: String) -> bool:
	if id == "gm_master_qud_weight":
		host.call("sound", "scale", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.72)
		var verified := bool((host.get("flags") as Dictionary).get("seal_verified", false))
		rd.call("observe", "Standard 4.00 g Brass Qud Reference Weight",
			"Verified against Gihon's Fifth Assay Balance and countermarked — the Chamberlain now recognizes your Trial-of-the-Pyx seal!" if verified else
			"Exact 4.00-gram sovereign standard (250 quds/kg). Test it on the Fifth Bullion Balance in the Assay Court and strike a verified planchet at the Screw-Press.")
		return true
	if id == "gm_opal_loupe":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.60)
		rd.call("observe", "Jeweler's Lightwall Opal Loupe",
			"Polished brass lens for reading Lightwall fire-opal depth and checking gold qud rim milling for clipped counterfeit blanks.")
		return true
	if id == "gm_gorget_tooth":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.78)
		var matched := bool((host.get("flags") as Dictionary).get("gorget_matched", false))
		rd.call("observe", "Loose Hammered Bronze Gorget Tooth",
			"Matched directly onto the captured missing-tooth Goldclaw gorget inside Golden Tears HQ — unmasking the Mint insider leaking convoy hours!" if matched else
			"Broken cleanly from a serrated bronze collar and dropped inside the Mint's Blank-Cutter waste tray. Compare it against the captured Goldclaw evidence inside Golden Tears HQ.")
		return true
	if id == "gm_gate_pass":
		host.call("sound", "cipher", host.call("eye_feet") + Vector3(0, 1.3, 0), 0.55)
		rd.call("observe", "North Gate Public Assay Pass",
			"Issued to ordinary visitors crossing the North Slate-Moat Drawbridge. Grants free entry to the Parade Court and Public Coin-Exchange Cloister.")
		return true
	return super.look_at_own(id)


## Override Sanctum robe highlight builder so [Alt] outlines all 76 sculpted citizens & guards cleanly!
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
		if not bool(s.get("on", false)) or at.distance_to(c["viewer"]) > 22.0:
			continue
		var p_root: Node3D = fk.call("figure_root", id) if fk.has_method("figure_root") else (pups.get(id, {}) as Dictionary).get("root", null)
		if p_root == null or not is_instance_valid(p_root):
			continue
		var cit: Dictionary = (host.get("sim") as Node).call("_cit", id)
		out.append({
			"id": "folk/" + id, "kind": "talk", "at": at + Vector3(0, 1.25, 0),
			"name": str(((host.get("sim") as Node).call("describe", cit) as Array)[0]),
			"far": 24.0,
			"shapes": [p_root],
		})
	return out
