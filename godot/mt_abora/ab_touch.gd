extends "res://sanctum/sn_touch.gd"
## SUMMIT OF MT. ABORA PILGRIMAGE SHRINE INTERFACE (E, Alt, Ctrl, I, Esc):
## Reuses sanctum/sn_touch.gd whole, bound to ab_words.gd & ab_wares.gd,
## with bespoke in-bag inspections and live [Alt] crowd outlines.

const AbWords := preload("res://mt_abora/ab_words.gd")
const AbWares := preload("res://mt_abora/ab_wares.gd")


func _init() -> void:
	words = AbWords
	wares = AbWares


func look_at_own(id: String) -> bool:
	if id == "ab_trail_tally":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.60)
		rd.call("observe", "Grēṭ-Āil Switchback Trail Tally",
			"Notched cedar pilgrim slip from Mount Abora's south-shore trailhead: six graded switchbacks up from Lake Erehwon to crisp 1.174 atm caldera air.")
		return true
	if id == "ab_git_verse_scroll":
		host.call("sound", "dulcimer", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.72)
		rd.call("observe", "Gīt Antiphonal Notation Scroll",
			"Tocharian syllabary stanzas aligned to seven cedar bridges (3:2 · 4:3 · 5:4 · 9:8) — leaving the eighth measure bare for a witness who has circled all eight spokes of Mount Abora.")
		return true
	if id == "ab_eighth_vane_plate":
		host.call("sound", "armillary", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.78)
		rd.call("observe", "Gārdans-Brāit Cross-Lake Transit Calibration Plate",
			"Etched brass sighting-vane and Glazier prism key synchronizing Mount Abora's caldera meridian with Gārdans-Brāit's Three Watchers across Lake Erehwon.")
		return true
	return super.look_at_own(id)


## Override Sanctum robe highlight builder so [Alt] outlines all 54 shrine citizens cleanly!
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
