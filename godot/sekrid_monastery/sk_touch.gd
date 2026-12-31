extends "res://sanctum/sn_touch.gd"
## SEKRIḌ CRIMSON MONASTERY INTERFACE (E, Alt, Ctrl, I, Esc):
## Reuses sanctum/sn_touch.gd whole, bound to sk_words.gd & sk_wares.gd,
## with bespoke in-bag inspections and live [Alt] crowd outlines for all 64 citizens.

const SkWords := preload("res://sekrid_monastery/sk_words.gd")
const SkWares := preload("res://sekrid_monastery/sk_wares.gd")


func _init() -> void:
	words = SkWords
	wares = SkWares


func look_at_own(id: String) -> bool:
	if id == "sk_ferry_slip":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.65)
		rd.call("observe", "Lower-Lake Launch Ticket (Kirstabal -> Sekriḍ)",
			"Reed-paper receipt for the twenty-five-kilometre crossing north across warm Lake Qiblai to Sekriḍ's crimson shore headland.")
		return true
	if id == "sk_speculum_mirror":
		host.call("sound", "polish", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.72)
		rd.call("observe", "Burnished Silver-Tin Speculum Mirror Disc",
			"Gleaming like noon lake water — its bevelled bronze rim fits the empty gimbal seat atop the Cracked Rare Deviser Brass Acoustic Horn in the Trophy Reliquary.")
		return true
	if id == "sk_deviser_compact":
		host.call("sound", "acoustic_horn", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.75)
		rd.call("observe", "Sealed 800-Year Battle Account & Deviser Compact",
			"Twin bronze-bound folios detailing how Rare Deviser engineers tuned three ancient acoustic horns along Sekriḍ Ḍrāi to shatter the Lizardman advance — and swore a silent pact with the unarmed Crimson Order to seal the surviving resonance plates beneath the Oath-Stone.")
		return true
	return super.look_at_own(id)


## Override Sanctum robe highlight builder so [Alt] outlines all 64 monastery citizens cleanly!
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
