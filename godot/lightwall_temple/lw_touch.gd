extends "res://sanctum/sn_touch.gd"
## LIGHTWALL HALF-UNDERGROUND GLAZIERS' TEMPLE INTERFACE (E, Alt, Ctrl, I, Esc):
## Reuses sanctum/sn_touch.gd whole, bound to lw_words.gd & lw_wares.gd,
## with bespoke in-bag inspections and live [Alt] crowd outlines.

const LwWords := preload("res://lightwall_temple/lw_words.gd")
const LwWares := preload("res://lightwall_temple/lw_wares.gd")


func _init() -> void:
	words = LwWords
	wares = LwWares


func look_at_own(id: String) -> bool:
	if id == "lw_cove_ferry_slip":
		host.call("sound", "coin", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.60)
		rd.call("observe", "Sinter-Cove Ferry Receipt (Lightwall Stair Foot)",
			"Stamped highland ferry slip from Sinter Lake Cove to Stair Foot Bazaar — marking the public threshold below Band 1 of Lightwall's four-band opal fault cliff.")
		return true
	if id == "lw_wet_dust_mask":
		host.call("sound", "pour", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.55)
		rd.call("observe", "Clean Wet Linen Dust-Mask",
			"Freshly dampened linen cloth tied over nose and mouth in the wet gangsaw hall and potch adits to keep fine silica dust out of the lungs.")
		return true
	if id == "lw_opal_goggles":
		host.call("sound", "click_wheel", host.call("eye_feet") + Vector3(0, 1.4, 0), 0.65)
		rd.call("observe", "Brass-Rimmed Opal Goggles",
			"Round hinged brass goggles fitted with pale translucent moonglass lenses, guarding luminous nocturnal Glazier eyes from bright surface glare and flying glass chips.")
		return true
	return super.look_at_own(id)


## Override Sanctum _record to bind real 3D node shapes from zone metadata (`hl_shapes`) for crisp [Alt] outlines!
func _record(z: Node3D, u: Dictionary) -> Dictionary:
	var rec := super._record(z, u)
	var uid := str(u.get("id", ""))
	if z.has_meta("hl_shapes"):
		var map: Dictionary = z.get_meta("hl_shapes")
		if map.has(uid):
			rec["shapes"] = map[uid]
	# Ensure prompt kind maps cleanly to KHighlight color palette (use=yellow, read/look=green, store=blue, take=orange)
	var k_raw := str(u.get("kind", ""))
	if k_raw == "loot":
		rec["kind"] = "store"
	elif k_raw in ["read", "look", "use", "store", "take", "talk"]:
		rec["kind"] = k_raw
	rec["far"] = 55.0
	return rec


## Override Sanctum robe highlight builder so [Alt] cleanly outlines key civic principals + nearest citizens (never 30-voter spam!).
const KEY_ROLES := ["steward", "count_wall_elder", "master_glazier", "scarp_watchman", "fifth_assessor", "oidong_archivist", "oidong_miller"]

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
		if not bool(s.get("on", false)) or d > 18.0:
			continue
		var p_root: Node3D = fk.call("figure_root", id) if fk.has_method("figure_root") else (pups.get(id, {}) as Dictionary).get("root", null)
		if p_root == null or not is_instance_valid(p_root):
			continue
		var cit: Dictionary = sim_n.call("_cit", id)
		var rec := {
			"id": "folk/" + id, "kind": "talk", "at": at + Vector3(0, 1.20, 0),
			"name": str((sim_n.call("describe", cit) as Array)[0]),
			"far": 22.0,
			"shapes": [p_root],
		}
		if str(cit.get("lw_role", "")) in KEY_ROLES:
			out.append(rec)
		else:
			generics.append([d, rec])
	generics.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	for gi in mini(2, generics.size()):
		out.append(generics[gi][1])
	return out
