extends "res://sanctum/sn_touch.gd"
## GĀRDANS-BRĀIT TRIO-MEGALITH SHRINE INTERFACE (E, Alt, Ctrl, I, Esc):
## Reuses sanctum/sn_touch.gd whole, bound to gb_words.gd & gb_wares.gd,
## with bespoke in-bag inspections and live [Alt] crowd outlines.

const GbWords := preload("res://gardans_brait/gb_words.gd")
const GbWares := preload("res://gardans_brait/gb_wares.gd")


func _init() -> void:
	words = GbWords
	wares = GbWares


func look_at_own(id: String) -> bool:
	if id == "gb_traveler_pass":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.65)
		rd.call("observe", "Lake-Launch Ferry Slip (Erehwon -> Gārdans-Brāit)",
			"Stamped linen ferry slip for the ten-kilometre western lake crossing to Gārdans-Brāit's apricot bluff.")
		return true
	if id == "gb_singers_scroll":
		host.call("sound", "stone_chord", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.70)
		rd.call("observe", "Contraband Singers' Pitch-Scroll",
			"Charcoal intervals hidden inside a Begging-Bowl wrapper: 'North stone C-sharp, West stone A, East stone E — aim the western bronze mirror during a high Station transit to wake the locked brass reed beneath the stones.'")
		return true
	if id == "gb_orbital_diagram":
		host.call("sound", "astrolabe", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.75)
		rd.call("observe", "Annotated Pre-Cataclysm Orbital Plate",
			"Etched brass-and-vellum plate charting how the three buried copper-ceramic roots couple inductively to the shattered torus sailing 2,187 kilometres overhead every two hours and twenty-eight minutes.")
		return true
	return super.look_at_own(id)


## Override Sanctum robe highlight builder so [Alt] outlines all 60 sculpted shrine citizens cleanly!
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
