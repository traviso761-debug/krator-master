extends "res://sanctum/sn_touch.gd"
## EREWHON IZIZ EMBASSY INTERFACE (E, Alt, Ctrl, I, Esc):
## Reuses sanctum/sn_touch.gd whole, bound to iz_words.gd & iz_wares.gd, with bespoke in-bag
## inspections and live crowd highlight shapes for all 66 citizens.

const IzWords := preload("res://erewhon_iziz/iz_words.gd")
const IzWares := preload("res://erewhon_iziz/iz_wares.gd")


func _init() -> void:
	words = IzWords
	wares = IzWares


func look_at_own(id: String) -> bool:
	if id == "iz_fondaco_pass":
		host.call("sound", "latch", host.call("eye_feet") + Vector3(0, 1.3, 0), 0.55)
		rd.call("observe", "Fondaco Public Entry Pass",
			"Ochre-clay visitor tally stamped at South Fondaco Gate. Admits ordinary travelers to the Forecourt, Twin-House Factors' Bourse, and Solar Chapel.")
		return true
	if id == "iz_vernier_caliper":
		host.call("sound", "scale", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.65)
		rd.call("observe", "Forgemaster's Brass Vernier Caliper",
			"Precision bronze measuring gauge used to check Twins 3.5 x 3.2-metre shipping clearances and war-walker actuator tolerances.")
		return true
	if id == "iz_exchange_tally":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.65)
		rd.call("observe", "Notched Cedar Exchange Tally",
			"Split-stick trade receipt recording the official Embassy rate: twenty Erehwon gold quds equal one stamped Izani Talent.")
		return true
	if id == "iz_crescent_seal_rubbing":
		host.call("sound", "latch", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.72)
		var weighed := bool((host.get("flags") as Dictionary).get("pouch_weighed", false))
		rd.call("observe", "Crescent-Nick Lead Pouch Seal Rubbing",
			"Matched directly to the tampered black-lacquer crate inside the 498/500 kg subterranean diplomatic pouch cage — proof of Watch Intelligence smuggling!" if weighed else
			"Taken in the Quiet-Copy cipher attic: shows a lead 0.5-tonne pouch seal cracked and re-soldered with a hairline crescent nick. Compare it against the diplomatic pouch cage below.")
		return true
	return super.look_at_own(id)


## Override Sanctum robe highlight builder so [Alt] cleanly outlines all 66 sculpted citizens!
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
