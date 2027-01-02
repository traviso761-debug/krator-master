extends "res://sanctum/sn_touch.gd"
## BLAKHED MEETING GROUNDS INTERFACE (E, Alt, Ctrl, I, Esc):
## Reuses sanctum/sn_touch.gd whole, bound to bm_words.gd & bm_wares.gd,
## with crisp [Alt] 3D node outlines (`hl_shapes`) and curated NPC principal outlines.

const BmWords := preload("res://blakhed_meeting/bm_words.gd")
const BmWares := preload("res://blakhed_meeting/bm_wares.gd")

const KEY_ROLES := [
	"blakhed_town_head", "fairfell_head_judge", "kradz_deep_lamp_warden",
	"blakhed_elder", "dalab_factor", "tears_merchant", "tungang_fixer", "wildcat_envoy",
]


func _init() -> void:
	words = BmWords
	wares = BmWares


func look_at_own(id: String) -> bool:
	if id == "bm_peace_cord":
		host.call("sound", "cord", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.65)
		rd.call("observe", "Braided Hemp Peace Cord",
			"Raw braided hemp peace-cord issued at Blakhed's sixteen Truce Monoliths. Bind it around your hilt at a cardinal rail and lay your palm on the Peace Stone to claim full Market Peace standing.")
		return true
	if id == "bm_salt_bread":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.50)
		rd.call("observe", "Rim Trail Oatcake & Salt Twist",
			"Hearty frostoat bannock and western-basin salt carried by every rim traveler climbing to Blakhed's Autumn Fair.")
		return true
	return super.look_at_own(id)


func _record(z: Node3D, u: Dictionary) -> Dictionary:
	var rec := super._record(z, u)
	var uid := str(u.get("id", ""))
	if z.has_meta("hl_shapes"):
		var map: Dictionary = z.get_meta("hl_shapes")
		if map.has(uid):
			rec["shapes"] = map[uid]
	var k_raw := str(u.get("kind", ""))
	if k_raw == "loot":
		rec["kind"] = "store"
	elif k_raw in ["read", "look", "use", "store", "take", "talk"]:
		rec["kind"] = k_raw
	rec["far"] = 58.0
	return rec


func _people(c: Dictionary) -> Array:
	var out: Array = []
	var fk: Node = host.get("folk")
	var sim_n: Node = host.get("sim")
	if fk == null or sim_n == null:
		return out
	var st: Dictionary = fk.get("_st")
	var pups: Dictionary = fk.get("_puppets")
	var viewer: Vector3 = c["viewer"]
	var generics: Array = []
	for id: String in st:
		var s: Dictionary = st[id]
		var at: Vector3 = s["at"]
		var d := at.distance_to(viewer)
		if not bool(s.get("on", false)) or d > 22.0:
			continue
		var p_root: Node3D = fk.call("figure_root", id) if fk.has_method("figure_root") else (pups.get(id, {}) as Dictionary).get("root", null)
		if p_root == null or not is_instance_valid(p_root):
			continue
		var cit: Dictionary = sim_n.call("_cit", id)
		var rec := {
			"id": "folk/" + id, "kind": "talk", "at": at + Vector3(0, 1.20, 0),
			"name": str((sim_n.call("describe", cit) as Array)[0]),
			"far": 24.0,
			"shapes": [p_root],
		}
		if str(cit.get("bm_role", "")) in KEY_ROLES:
			out.append(rec)
		else:
			generics.append([d, rec])
	generics.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	for gi in mini(3, generics.size()):
		out.append(generics[gi][1])
	return out
