# KCharNativeKits: Merges Godot-native character kits (`kit_godot_native.json`), peoples (`godot_native_peoples.json`),
# and props (`godot_native_props.json`) at runtime without touching `core/charactermodels/` or causing `sync_core.py --check` drift.
extends RefCounted


static func merge_kit(data_dir: String, body_id: String, kit: Dictionary) -> Dictionary:
	var nat_path := "%s/%s/kit_godot_native.json" % [data_dir, body_id]
	if not FileAccess.file_exists(nat_path):
		return kit
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(nat_path))
	if not (parsed is Dictionary):
		return kit
	var items: Array = kit.get("items", [])
	var by_id := {}
	for i in items.size():
		var eid := String((items[i] as Dictionary).get("id", ""))
		if eid != "":
			by_id[eid] = i
	for nat_it in parsed.get("items", []):
		if not (nat_it is Dictionary):
			continue
		var nid := String(nat_it.get("id", ""))
		if nid == "":
			continue
		if by_id.has(nid):
			items[int(by_id[nid])] = nat_it
		else:
			by_id[nid] = items.size()
			items.append(nat_it)
	var roles: Dictionary = kit.get("tint", {}).get("roles", {})
	var nat_roles: Dictionary = parsed.get("roles", {})
	for rk in nat_roles.keys():
		if not roles.has(rk):
			roles[rk] = nat_roles[rk]
	return kit


static func merge_peoples_map(data_dir: String, peoples_by_id: Dictionary) -> void:
	var nat_path := "%s/godot_native_peoples.json" % data_dir
	if not FileAccess.file_exists(nat_path):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(nat_path))
	if not (parsed is Dictionary):
		return
	for p in parsed.get("peoples", []):
		if p is Dictionary and p.has("id"):
			peoples_by_id[String(p["id"])] = p


static func load_merged_peoples_array(data_dir: String) -> Array:
	var out: Array = []
	var by_id := {}
	var base_path := "%s/peoples.json" % data_dir
	if FileAccess.file_exists(base_path):
		var bp = JSON.parse_string(FileAccess.get_file_as_string(base_path))
		if bp is Dictionary:
			for p in bp.get("peoples", []):
				if p is Dictionary and p.has("id"):
					by_id[String(p["id"])] = out.size()
					out.append(p)
	var nat_path := "%s/godot_native_peoples.json" % data_dir
	if FileAccess.file_exists(nat_path):
		var np = JSON.parse_string(FileAccess.get_file_as_string(nat_path))
		if np is Dictionary:
			for p in np.get("peoples", []):
				if p is Dictionary and p.has("id"):
					var pid := String(p["id"])
					if by_id.has(pid):
						out[int(by_id[pid])] = p
					else:
						by_id[pid] = out.size()
						out.append(p)
	return out


static func merge_props_map(data_dir: String, props_map: Dictionary) -> void:
	var nat_path := "%s/godot_native_props.json" % data_dir
	if not FileAccess.file_exists(nat_path):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(nat_path))
	if not (parsed is Dictionary):
		return
	for p in parsed.get("props", []):
		if p is Dictionary and p.has("id"):
			props_map[String(p["id"])] = p
