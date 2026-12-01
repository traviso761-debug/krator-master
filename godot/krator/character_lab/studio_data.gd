# Canonical Data & Atomic Disk Persistence Controller for the 5-Tab Godot Character Studio (`res://krator/character_lab/studio_data.gd`).
# Reads & writes directly to `res://data/characters/` (`ProjectSettings.globalize_path("res://data/characters/...")`),
# merges `KCharNativeKits` (`godot_native_peoples.json`, `godot_native_props.json`, `kit_godot_native.json`),
# and maintains append-only history logs (`comments_history.jsonl`, `anim_reviews_history.jsonl`).
class_name KratorCharStudioData
extends RefCounted

const DATA_DIR := "res://data/characters"
const KCharNativeKits := preload("res://krator/character/kchar_native_kits.gd")

const ROLE_FILTERS := ["all", "military", "priest", "trade", "civilian", "important_npc", "pc"]
const CLASS_FILTERS := ["all", "noble", "military", "clergy", "trade", "commoner", "captive"]

const MILITARY_WORDS := [
	"guard", "soldier", "warrior", "knight", "spear", "archer", "bow", "cavalry", "cataphract",
	"mamluk", "warden", "sentinel", "janissary", "ordinator", "legion", "praetorian", "corsair",
	"raider", "reiver", "vanguard", "sellsword", "pike", "gunner", "musket", "halberd", "scout",
	"outrider", "bannerman", "officer", "captain", "admiral", "warleader", "champion", "gladiator",
	"stalker", "breacher", "patrol", "militia", "hoplite", "peltast", "lancer", "slinger", "brave",
]
const PRIEST_WORDS := [
	"monk", "priest", "cleric", "abbot", "novice", "ascetic", "shaman", "oracle", "sibyl",
	"hierophant", "pontifex", "flamen", "heliarch", "cantor", "penitent", "acolyte", "pilgrim",
	"astrologer", "temple", "shrine", "liturgist", "theurgist", "reliquary", "lich", "archon",
]
const TRADE_WORDS := [
	"merchant", "trader", "caravan", "drover", "smith", "mason", "glazier", "weaver", "potter",
	"scribe", "printer", "scholar", "chronicler", "engineer", "chirurgeon", "biologist", "miner",
	"porter", "stairman", "fowler", "sawyer", "cooper", "brewer", "baker", "cook", "factor",
	"steward", "assay", "mint", "geomancer", "lithomancer", "cartographer", "delver", "alchemist",
]
const NOBLE_WORDS := [
	"noble", "king", "queen", "raja", "sovereign", "vizier", "magnate", "minister", "censor",
	"magistrate", "aedile", "patriarch", "emir", "khagan", "ariki", "elder", "chancellor", "lord",
]


static func abs_data_path(rel_file: String) -> String:
	var clean_rel: String = rel_file.trim_prefix("/")
	return ProjectSettings.globalize_path("%s/%s" % [DATA_DIR, clean_rel])


static func read_json_dict(rel_file: String) -> Dictionary:
	var res_p: String = "%s/%s" % [DATA_DIR, rel_file.trim_prefix("/")]
	if not FileAccess.file_exists(res_p):
		var abs_p: String = abs_data_path(rel_file)
		if not FileAccess.file_exists(abs_p):
			return {}
		res_p = abs_p
	var raw_txt: String = FileAccess.get_file_as_string(res_p)
	if raw_txt == "":
		return {}
	var parsed: Variant = JSON.parse_string(raw_txt)
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}


static func write_json_atomic(rel_file: String, payload: Variant, indent: String = "  ") -> int:
	var abs_p: String = abs_data_path(rel_file)
	var base_d: String = abs_p.get_base_dir()
	if base_d != "":
		DirAccess.make_dir_recursive_absolute(base_d)
	var tmp_p: String = abs_p + ".tmp"
	var txt: String = JSON.stringify(payload, indent, false) + "\n"
	var f: FileAccess = FileAccess.open(tmp_p, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(txt)
	f.flush()
	f.close()
	if FileAccess.file_exists(abs_p):
		var rem_err: int = DirAccess.remove_absolute(abs_p)
		if rem_err != OK:
			var f_direct: FileAccess = FileAccess.open(abs_p, FileAccess.WRITE)
			if f_direct == null:
				return rem_err
			f_direct.store_string(txt)
			f_direct.flush()
			f_direct.close()
			DirAccess.remove_absolute(tmp_p)
			return OK
	var ren_err: int = DirAccess.rename_absolute(tmp_p, abs_p)
	return ren_err


static func append_jsonl_log(rel_log_file: String, record_obj: Dictionary) -> int:
	var abs_p: String = abs_data_path(rel_log_file)
	var base_d: String = abs_p.get_base_dir()
	if base_d != "":
		DirAccess.make_dir_recursive_absolute(base_d)
	var existing: String = ""
	if FileAccess.file_exists(abs_p):
		existing = FileAccess.get_file_as_string(abs_p)
		if existing != "" and not existing.ends_with("\n"):
			existing += "\n"
	var f: FileAccess = FileAccess.open(abs_p, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(existing + JSON.stringify(record_obj) + "\n")
	f.flush()
	f.close()
	return OK


static func iso_now() -> String:
	return Time.get_datetime_string_from_system(true, false) + "Z"


# ---------------------------------------------------------------------------
# Merged Peoples, Role-First Formatting & Outfit Catalog
# ---------------------------------------------------------------------------

static func load_merged_peoples() -> Array:
	return KCharNativeKits.load_merged_peoples_array(DATA_DIR)


static func build_peoples_by_id(peoples_arr: Array) -> Dictionary:
	var out: Dictionary = {}
	for p_v: Variant in peoples_arr:
		if p_v is Dictionary:
			var p: Dictionary = p_v as Dictionary
			var pid: String = str(p.get("id", ""))
			if pid != "":
				out[pid] = p
	return out


static func apply_outfit_set_overrides(rec: Dictionary, people: Dictionary, body_id: String, tier_id: String) -> void:
	if people.is_empty() or tier_id == "":
		return
	var sex: String = body_id.trim_prefix("mpfb_")
	var outfits_all: Dictionary = people.get("outfits", {}) as Dictionary if people.get("outfits") is Dictionary else {}
	var smap: Dictionary = outfits_all.get(sex, {}) as Dictionary if outfits_all.get(sex) is Dictionary else {}
	if smap.is_empty() and sex == "giant" and outfits_all.get("male") is Dictionary:
		smap = outfits_all["male"] as Dictionary
	var oset: Dictionary = smap.get(tier_id, {}) as Dictionary if smap.get(tier_id) is Dictionary else {}
	if oset.is_empty():
		return

	var mods_combined: Array = []
	for m0: Variant in (people.get("mods", []) as Array if people.get("mods") is Array else []):
		mods_combined.append(str(m0))
	for m1: Variant in (oset.get("mods", []) as Array if oset.get("mods") is Array else []):
		if not mods_combined.has(str(m1)):
			mods_combined.append(str(m1))
	if not mods_combined.is_empty():
		rec["mods"] = mods_combined

	if not (rec.get("armour") is Dictionary):
		rec["armour"] = {}
	var arm: Dictionary = rec["armour"] as Dictionary
	for sl: String in ["head", "implant", "torso", "gloves", "back", "legs", "feet"]:
		if oset.has(sl):
			arm[sl] = oset.get(sl)

	if oset.has("scale"):
		var sc_v: Variant = oset["scale"]
		rec["scale"] = (float((sc_v as Array)[0]) + float((sc_v as Array)[1])) * 0.5 if sc_v is Array else float(sc_v)
	if oset.has("hair"):
		rec["hair"] = oset.get("hair")
	if oset.has("beard"):
		rec["beard"] = oset.get("beard")
	if oset.get("skin") is Array and not (oset["skin"] as Array).is_empty():
		rec["skin"] = str((oset["skin"] as Array)[0])
	if oset.get("hair_colors") is Array and not (oset["hair_colors"] as Array).is_empty():
		rec["hair_color"] = str((oset["hair_colors"] as Array)[0])
	if oset.get("eye_colors") is Array and not (oset["eye_colors"] as Array).is_empty():
		rec["eye_color"] = str((oset["eye_colors"] as Array)[0])
	if oset.get("morph") is Dictionary:
		if not (rec.get("morph") is Dictionary):
			rec["morph"] = {}
		var om: Dictionary = oset["morph"] as Dictionary
		for mk_v: Variant in om.keys():
			var mv_s: Variant = om[mk_v]
			(rec["morph"] as Dictionary)[str(mk_v)] = (float((mv_s as Array)[0]) + float((mv_s as Array)[1])) * 0.5 if mv_s is Array else float(mv_s)
	if oset.get("sliders") is Dictionary:
		rec["sliders"] = (oset["sliders"] as Dictionary).duplicate(true)
	if oset.get("ancestry") is Dictionary:
		rec["ancestry"] = (oset["ancestry"] as Dictionary).duplicate(true)
	if oset.get("hold") is Dictionary:
		rec["hold"] = (oset["hold"] as Dictionary).duplicate(true)


static func short_culture_name(people: Dictionary) -> String:
	var raw_nm: String = str(people.get("name", people.get("id", "Unknown")))
	if raw_nm.contains("·"):
		return raw_nm.get_slice("·", 0).strip_edges()
	if raw_nm.contains("("):
		return raw_nm.get_slice("(", 0).strip_edges()
	return raw_nm.strip_edges()


static func format_role_first(tier_id: String, outfit: Dictionary, people: Dictionary) -> String:
	var t_labels: Dictionary = people.get("tier_labels", {}) as Dictionary if people.get("tier_labels") is Dictionary else {}
	var role_lbl: String = str(t_labels.get(tier_id, outfit.get("label", tier_id.replace("_", " ").capitalize()))).strip_edges()
	var cult_short: String = short_culture_name(people)
	if role_lbl.to_lower().contains(cult_short.to_lower()):
		return role_lbl
	return "%s · %s" % [role_lbl, cult_short]


static func classify_tier_roles(tier_id: String, outfit: Dictionary, share_weight: float) -> Dictionary:
	var low: String = (tier_id + " " + str(outfit.get("label", ""))).to_lower()
	var roles: Dictionary = {}
	var char_tp: String = str(outfit.get("char_type", outfit.get("type", "")))
	if tier_id.begins_with("pc_") or char_tp == "pc" or tier_id.begins_with("geo_"):
		roles["pc"] = true
	if char_tp == "important_npc" or (share_weight <= 0.0001 and not roles.has("pc") and (
		low.contains("hero") or low.contains("sovereign") or low.contains("raja") or low.contains("boss")
		or low.contains("master") or low.contains("lu_tze") or low.contains("phil") or low.contains("tzintzun")
		or low.contains("archon") or low.contains("djinn") or low.contains("revenant") or low.contains("admiral")
	)):
		roles["important_npc"] = true

	var hold_d: Dictionary = outfit.get("hold", {}) as Dictionary if outfit.get("hold") is Dictionary else {}
	var has_arms: bool = hold_d.has("R") or hold_d.has("L")
	var is_mil: bool = false
	for w: String in MILITARY_WORDS:
		if low.contains(w):
			is_mil = true
			break
	if is_mil:
		roles["military"] = true
	for w2: String in PRIEST_WORDS:
		if low.contains(w2):
			roles["priest"] = true
			break
	for w3: String in TRADE_WORDS:
		if low.contains(w3):
			roles["trade"] = true
			break
	if not roles.has("military") and not roles.has("priest") and not roles.has("important_npc") and not roles.has("pc"):
		roles["civilian"] = true
	elif not is_mil and not has_arms and share_weight > 0.0:
		roles["civilian"] = true

	var cls: String = "commoner"
	if low.contains("captive") or low.contains("slave") or low.contains("thrall") or low.contains("prisoner"):
		cls = "captive"
	elif roles.has("military"):
		cls = "military"
	elif roles.has("priest"):
		cls = "clergy"
	else:
		var is_nob: bool = false
		for wn: String in NOBLE_WORDS:
			if low.contains(wn):
				is_nob = true
				break
		if is_nob:
			cls = "noble"
		elif roles.has("trade"):
			cls = "trade"

	return {"roles": roles, "class": cls}


static func build_outfit_entries(peoples_arr: Array, body_id: String) -> Array:
	var sex: String = body_id.trim_prefix("mpfb_")
	var out: Array = []
	for p_v: Variant in peoples_arr:
		if not (p_v is Dictionary):
			continue
		var p: Dictionary = p_v as Dictionary
		var pid: String = str(p.get("id", ""))
		var outfits_all: Dictionary = p.get("outfits", {}) as Dictionary if p.get("outfits") is Dictionary else {}
		var outfits_sex: Dictionary = outfits_all.get(sex, {}) as Dictionary if outfits_all.get(sex) is Dictionary else {}
		if outfits_sex.is_empty() and sex == "giant" and outfits_all.get("male") is Dictionary:
			outfits_sex = outfits_all["male"] as Dictionary
		if outfits_sex.is_empty():
			continue

		var share_map: Dictionary = {}
		var tier_order: Array[String] = []
		var tiers_arr: Array = p.get("tiers", []) as Array if p.get("tiers") is Array else []
		for tw_v: Variant in tiers_arr:
			if tw_v is Array and (tw_v as Array).size() >= 2:
				var tid0: String = str((tw_v as Array)[0])
				share_map[tid0] = float((tw_v as Array)[1])
				if not tier_order.has(tid0):
					tier_order.append(tid0)
		for ok_v: Variant in outfits_sex.keys():
			var ok_s: String = str(ok_v)
			if not tier_order.has(ok_s):
				tier_order.append(ok_s)

		for tid: String in tier_order:
			if not outfits_sex.has(tid) or not (outfits_sex[tid] is Dictionary):
				continue
			var oset: Dictionary = outfits_sex[tid] as Dictionary
			var sh: float = float(share_map.get(tid, 0.0))
			var meta: Dictionary = classify_tier_roles(tid, oset, sh)
			var disp: String = format_role_first(tid, oset, p)
			out.append({
				"id": "%s.%s" % [pid, tid],
				"people_id": pid,
				"people_name": str(p.get("name", pid)),
				"culture_short": short_culture_name(p),
				"tier": tid,
				"share": sh,
				"label": disp,
				"class": str(meta["class"]),
				"roles": meta["roles"] as Dictionary,
				"set": oset,
				"people": p,
			})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a["label"]).naturalnocasecmp_to(str(b["label"])) < 0
	)
	return out


# ---------------------------------------------------------------------------
# Comments (`comments.json` + `comments_history.jsonl`)
# ---------------------------------------------------------------------------

static func load_comments_map() -> Dictionary:
	var doc: Dictionary = read_json_dict("comments.json")
	if doc.get("comments") is Dictionary:
		return (doc["comments"] as Dictionary).duplicate(true)
	return doc.duplicate(true)


static func save_comment_entry(key: String, entry: Dictionary) -> int:
	var doc: Dictionary = read_json_dict("comments.json")
	var cmap: Dictionary = (doc.get("comments", {}) as Dictionary).duplicate(true) if doc.get("comments") is Dictionary else {}
	var clean_txt: String = str(entry.get("text", "")).strip_edges()
	var action_kind: String = "save"
	if clean_txt == "":
		cmap.erase(key)
		action_kind = "clear"
	else:
		var rec_entry: Dictionary = entry.duplicate(true)
		rec_entry["key"] = key
		rec_entry["text"] = clean_txt
		rec_entry["updated"] = str(entry.get("updated", iso_now()))
		cmap[key] = rec_entry
	doc["comments"] = cmap
	var err: int = write_json_atomic("comments.json", doc, "  ")
	if err == OK:
		append_jsonl_log("comments_history.jsonl", {
			"ts": iso_now(),
			"action": action_kind,
			"key": key,
			"text": clean_txt,
			"label": str(entry.get("label", key)),
			"outfitId": entry.get("outfitId", null),
			"body": str(entry.get("body", "mpfb_male")),
		})
	return err


static func find_comment_for_outfit(comments_map: Dictionary, outfit_id: String, torso_id: String = "") -> Dictionary:
	var ok_key: String = "outfit:" + outfit_id
	if comments_map.has(ok_key) and comments_map[ok_key] is Dictionary:
		var ce: Dictionary = comments_map[ok_key] as Dictionary
		if str(ce.get("text", "")).strip_edges() != "":
			return ce
	if torso_id != "":
		var tk_key: String = "torso:" + torso_id
		if comments_map.has(tk_key) and comments_map[tk_key] is Dictionary:
			var ct: Dictionary = comments_map[tk_key] as Dictionary
			if str(ct.get("text", "")).strip_edges() != "":
				return ct
	for k_v: Variant in comments_map.keys():
		var v: Variant = comments_map[k_v]
		if v is Dictionary:
			var vd: Dictionary = v as Dictionary
			if str(vd.get("text", "")).strip_edges() == "":
				continue
			if outfit_id != "" and str(vd.get("outfitId", "")) == outfit_id:
				return vd
			if torso_id != "" and str(vd.get("torso", "")) == torso_id:
				return vd
	return {}


# ---------------------------------------------------------------------------
# Named NPC / PC Preset Baker -> `peoples.json` / `godot_native_peoples.json`
# Appends `0.0` crowd share safely at the END of `tiers` per `peoples.json` law!
# ---------------------------------------------------------------------------

static func slugify_id(raw: String) -> String:
	var low: String = raw.strip_edges().to_lower()
	var out: String = ""
	var prev_us: bool = false
	for i: int in range(low.length()):
		var ch: int = low.unicode_at(i)
		var is_alnum: bool = (ch >= 97 and ch <= 122) or (ch >= 48 and ch <= 57)
		if is_alnum:
			out += char(ch)
			prev_us = false
		elif not prev_us and out != "":
			out += "_"
			prev_us = true
	return out.trim_suffix("_")


static func bake_named_preset_to_peoples(
	people_id: String,
	preset_name: String,
	role_type: String,
	body_id: String,
	rec: Dictionary,
	held_spec: Dictionary
) -> Dictionary:
	var slug_base: String = slugify_id(preset_name)
	if slug_base == "":
		slug_base = "custom_hero"
	var prefix: String = "pc_" if role_type == "pc" else "npc_"
	var tier_id: String = slug_base if (slug_base.begins_with("pc_") or slug_base.begins_with("npc_")) else (prefix + slug_base)

	var nat_doc: Dictionary = read_json_dict("godot_native_peoples.json")
	var base_doc: Dictionary = read_json_dict("peoples.json")
	var target_file: String = "peoples.json"
	var target_doc: Dictionary = base_doc

	if nat_doc.get("peoples") is Array:
		for np_v: Variant in (nat_doc["peoples"] as Array):
			if np_v is Dictionary and str((np_v as Dictionary).get("id", "")) == people_id:
				target_file = "godot_native_peoples.json"
				target_doc = nat_doc
				break

	var plist: Array = target_doc.get("peoples", []) as Array if target_doc.get("peoples") is Array else []
	var found_p: Dictionary = {}
	for pv: Variant in plist:
		if pv is Dictionary and str((pv as Dictionary).get("id", "")) == people_id:
			found_p = pv as Dictionary
			break
	if found_p.is_empty():
		return {"ok": false, "error": "Culture '%s' not found in %s" % [people_id, target_file]}

	var sex: String = body_id.trim_prefix("mpfb_")
	if not (found_p.get("outfits") is Dictionary):
		found_p["outfits"] = {}
	var outfits_map: Dictionary = found_p["outfits"] as Dictionary
	if not (outfits_map.get(sex) is Dictionary):
		outfits_map[sex] = {}
	var sex_map: Dictionary = outfits_map[sex] as Dictionary

	var arm: Dictionary = rec.get("armour", {}) as Dictionary if rec.get("armour") is Dictionary else {}
	var outfit_entry: Dictionary = {
		"label": preset_name,
		"char_type": role_type,
		"head": arm.get("head", null),
		"implant": arm.get("implant", null),
		"torso": arm.get("torso", null),
		"gloves": arm.get("gloves", null),
		"back": arm.get("back", null),
		"legs": arm.get("legs", null),
		"feet": arm.get("feet", null),
	}
	if rec.get("hair") != null:
		outfit_entry["hair"] = rec.get("hair")
	if rec.get("beard") != null:
		outfit_entry["beard"] = rec.get("beard")
	if rec.get("mods") is Array and not (rec["mods"] as Array).is_empty():
		outfit_entry["mods"] = (rec["mods"] as Array).duplicate(true)
	if rec.get("morph") is Dictionary and not (rec["morph"] as Dictionary).is_empty():
		outfit_entry["morph"] = (rec["morph"] as Dictionary).duplicate(true)
	if rec.get("skin") != null:
		outfit_entry["skin"] = [str(rec["skin"])]
	var clean_hold: Dictionary = {}
	for hk: String in ["R", "L", "R2", "L2"]:
		if held_spec.get(hk) != null and str(held_spec.get(hk)) != "":
			clean_hold[hk] = str(held_spec[hk])
	if bool(held_spec.get("both", false)):
		clean_hold["both"] = true
	if not clean_hold.is_empty():
		outfit_entry["hold"] = clean_hold

	sex_map[tier_id] = outfit_entry
	if not (found_p.get("tier_labels") is Dictionary):
		found_p["tier_labels"] = {}
	(found_p["tier_labels"] as Dictionary)[tier_id] = preset_name

	# Law: Positive shares stay untouched first; 0.0-share presets sit strictly at the END of `tiers`!
	if not (found_p.get("tiers") is Array):
		found_p["tiers"] = []
	var tiers_list: Array = found_p["tiers"] as Array
	var already_in_tiers: bool = false
	for tw_v: Variant in tiers_list:
		if tw_v is Array and (tw_v as Array).size() >= 1 and str((tw_v as Array)[0]) == tier_id:
			already_in_tiers = true
			break
	if not already_in_tiers:
		tiers_list.append([tier_id, 0.0])

	var err: int = write_json_atomic(target_file, target_doc, " ")
	if err == OK:
		append_jsonl_log("comments_history.jsonl", {
			"ts": iso_now(),
			"action": "bake_preset",
			"file": target_file,
			"people": people_id,
			"tier": tier_id,
			"label": preset_name,
			"char_type": role_type,
			"body": body_id,
		})
	return {
		"ok": err == OK,
		"err": err,
		"file": target_file,
		"tier_id": tier_id,
		"outfit_id": "%s.%s" % [people_id, tier_id],
	}


# ---------------------------------------------------------------------------
# Posture (`posture.json`) & Clip Reviews (`anim_reviews.json` + JSONL)
# ---------------------------------------------------------------------------

static func load_posture_doc() -> Dictionary:
	return read_json_dict("posture.json")


static func save_posture_doc(posture_doc: Dictionary) -> int:
	return write_json_atomic("posture.json", posture_doc, " ")


static func load_anim_reviews_doc() -> Dictionary:
	var doc: Dictionary = read_json_dict("anim_reviews.json")
	if not (doc.get("reviews") is Dictionary):
		doc["reviews"] = {}
	return doc


static func save_anim_review(clip_key: String, verdict: String, note_txt: String, label_txt: String = "", extra: Dictionary = {}) -> int:
	var doc: Dictionary = load_anim_reviews_doc()
	var revs: Dictionary = (doc["reviews"] as Dictionary).duplicate(true)
	var clean_v: String = verdict.strip_edges()
	var clean_n: String = note_txt.strip_edges()
	var action_s: String = "save"
	if clean_v == "" and clean_n == "":
		revs.erase(clip_key)
		action_s = "clear"
	else:
		var entry: Dictionary = {
			"clip": clip_key,
			"label": label_txt if label_txt != "" else clip_key,
			"verdict": clean_v if clean_v != "" else null,
			"note": clean_n,
			"bodies": extra.get("bodies", []),
			"dress": extra.get("dress", null),
			"prop": extra.get("prop", null),
			"at": iso_now(),
		}
		revs[clip_key] = entry
	doc["reviews"] = revs
	var err: int = write_json_atomic("anim_reviews.json", doc, "  ")
	if err == OK:
		append_jsonl_log("anim_reviews_history.jsonl", {
			"ts": iso_now(),
			"action": action_s,
			"clip": clip_key,
			"verdict": clean_v,
			"note": clean_n,
		})
	return err


# ---------------------------------------------------------------------------
# Props (`props.json` + `godot_native_props.json`)
# ---------------------------------------------------------------------------

static func load_merged_props_list() -> Array:
	var out: Array = []
	var by_id: Dictionary = {}
	var base_d: Dictionary = read_json_dict("props.json")
	if base_d.get("props") is Array:
		for pv: Variant in (base_d["props"] as Array):
			if pv is Dictionary and (pv as Dictionary).has("id"):
				var pd: Dictionary = (pv as Dictionary).duplicate(true)
				var pid: String = str(pd["id"])
				by_id[pid] = out.size()
				out.append(pd)
	var nat_d: Dictionary = read_json_dict("godot_native_props.json")
	if nat_d.get("props") is Array:
		for nv: Variant in (nat_d["props"] as Array):
			if nv is Dictionary and (nv as Dictionary).has("id"):
				var nd: Dictionary = (nv as Dictionary).duplicate(true)
				nd["godot_native"] = true
				var nid: String = str(nd["id"])
				if by_id.has(nid):
					out[int(by_id[nid])] = nd
				else:
					by_id[nid] = out.size()
					out.append(nd)
	return out


static func save_prop_grip_patch(prop_id: String, patch: Dictionary) -> Dictionary:
	var nat_d: Dictionary = read_json_dict("godot_native_props.json")
	if nat_d.get("props") is Array:
		var nat_arr: Array = nat_d["props"] as Array
		for i: int in range(nat_arr.size()):
			if nat_arr[i] is Dictionary and str((nat_arr[i] as Dictionary).get("id", "")) == prop_id:
				var p_ed: Dictionary = (nat_arr[i] as Dictionary).duplicate(true)
				_apply_prop_patch_fields(p_ed, patch)
				nat_arr[i] = p_ed
				var err_n: int = write_json_atomic("godot_native_props.json", nat_d, " ")
				return {"ok": err_n == OK, "err": err_n, "file": "godot_native_props.json", "prop": p_ed}

	var base_d: Dictionary = read_json_dict("props.json")
	if base_d.get("props") is Array:
		var base_arr: Array = base_d["props"] as Array
		for j: int in range(base_arr.size()):
			if base_arr[j] is Dictionary and str((base_arr[j] as Dictionary).get("id", "")) == prop_id:
				var b_ed: Dictionary = (base_arr[j] as Dictionary).duplicate(true)
				_apply_prop_patch_fields(b_ed, patch)
				base_arr[j] = b_ed
				var err_b: int = write_json_atomic("props.json", base_d, " ")
				return {"ok": err_b == OK, "err": err_b, "file": "props.json", "prop": b_ed}

	return {"ok": false, "err": ERR_DOES_NOT_EXIST, "file": ""}


static func _apply_prop_patch_fields(target: Dictionary, patch: Dictionary) -> void:
	for k_v: Variant in patch.keys():
		var k: String = str(k_v)
		var val: Variant = patch[k]
		if val == null:
			target.erase(k)
		else:
			target[k] = val
