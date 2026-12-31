extends "res://sanctum/sn_touch.gd"
## MĀITI-PHĀUNTAN HERO BATHHOUSE INTERFACE (E, Alt, Ctrl, I, Esc):
## Reuses sanctum/sn_touch.gd whole, bound to bathhouse lore (mb_words.gd) and wares (mb_wares.gd),
## with bespoke in-bag inspections & live 68-citizen [Alt] highlight outlines.

const MbWords := preload("res://maiti_bathhouse/mb_words.gd")
const MbWares := preload("res://maiti_bathhouse/mb_wares.gd")


func _init() -> void:
	words = MbWords
	wares = MbWares


func look_at_own(id: String) -> bool:
	if id == "mb_public_ticket":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.65)
		rd.call("observe", "Public Bath Clay Tally",
			"Stamped turquoise clay bath token admitting any traveler to the Sinter Cascades, Grand Octagonal Hammam, and Samovar Arbor.")
		return true
	if id == "mb_jade_pass":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.80)
		rd.call("observe", "Bath-Master's Jade Retreat Pass",
			"Cool nephrite crescent tally engraved with the Mighty Fountain wheel. Opens the Screening Lattice Gatehouse, private suites, and Panoramic Dulcimer Loggia.")
		return true
	if id == "mb_smuggler_tally":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.75)
		rd.call("observe", "Sulfur-Smuggler's Stamped Tally-Bit",
			"Off-ledger notched brass tally taken beside waxed powder-sulfur casks in the -3.6 m Contraband Sluice — proof of untaxed sulfur shipments leaving the sea-cave on Sa'arḍē nights.")
		return true
	if id == "mb_signet_ring":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.80)
		rd.call("observe", "Erehwon Guild Gold Signet Ring",
			"Recovered from the bronze overflow grille directly below the Grand Hammam's turquoise glass floor-eye.")
		return true
	return super.look_at_own(id)


## Override Sanctum robe highlight builder so [Alt] outlines all 68 sculpted bathhouse folk & aristocrats cleanly!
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
			"id": "folk/" + id, "kind": "talk", "at": at + Vector3(0, 1.28, 0),
			"name": str(((host.get("sim") as Node).call("describe", cit) as Array)[0]),
			"far": TALK_M + 3.0,
			"shapes": [p_root],
		})
	return out
