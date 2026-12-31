extends "res://sanctum/sn_touch.gd"
## SINYUAS-RILZ MOVING REED SHRINE INTERFACE (E, Alt, Ctrl, I, Esc):
## Reuses sanctum/sn_touch.gd whole, bound to sr_words.gd & sr_wares.gd,
## with moving-vessel highlight cache invalidation and live [Alt] crowd outlines!

const SrWords := preload("res://sinyuas_shrine/sr_words.gd")
const SrWares := preload("res://sinyuas_shrine/sr_wares.gd")


func _init() -> void:
	words = SrWords
	wares = SrWares


## Called whenever the Moving Reed Shrine shifts berths or moves so vessel prompt AABBs & outlines stay locked!
func invalidate_vessel_boxes() -> void:
	var kill: Array[String] = []
	for k: String in _boxes.keys():
		if k.begins_with("shrine_"):
			kill.append(k)
	for k: String in kill:
		_boxes.erase(k)
		if hl != null:
			hl.call("forget", k)


func look_at_own(id: String) -> bool:
	if id == "sr_lake_ferry_slip":
		host.call("sound", "chime", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.65)
		rd.call("observe", "Western Round-Boat Slip (Erehwon -> Sinyuas-Rilz)",
			"Stamped linen landing slip for Call Four on Lake Erehwon's western round-boat, forty-three kilometres west of the Golden Pleasure Dome.")
		return true
	if id == "sr_prayer_mat":
		host.call("sound", "loom", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.70)
		rd.call("observe", "Woven Sinuous-Rill Prayer Mat",
			"Tightly braided ochre-and-indigo totora reed mat smelling faintly of sunlit marsh grass and indigo dye.")
		return true
	if id == "sr_dream_cup":
		host.call("sound", "organ", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.70)
		rd.call("observe", "Steeped Blue-Lotus Dream Cup",
			"Warm sweet milk infused with crushed blue-lotus stamens — a brief iridescent shimmer of the Broken Wheel seems to hang above the reeds.")
		return true
	return super.look_at_own(id)


## Override Sanctum robe highlight builder so [Alt] outlines all 58 shrine citizens cleanly!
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
