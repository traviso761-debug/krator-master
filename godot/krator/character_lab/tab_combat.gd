# Tab 4 Extension — Custom Cross-Culture, 4-Arm Giant & Extraplanar Matchup Builder (`res://krator/character_lab/tab_combat.gd`).
# Integrates cleanly into `character_lab.gd`'s Kenshi+ Combat control box while preserving 100% of existing
# `Monk vs Monk` presets, `KCombatDirector`, `KCombatBrain`, `KCombatAudio`, manual buttons, and K.O. banner!
class_name KratorCharTabCombat
extends RefCounted

const StudioData := preload("res://krator/character_lab/studio_data.gd")

var host: Node3D = null
var peoples: Array = []
var peoples_by_id: Dictionary = {}
var props_list: Array = []
var props_by_id: Dictionary = {}

var _cult_ids: Array[String] = []
var _tier_ids_a: Array[String] = []
var _tier_ids_b: Array[String] = []

var _cult_a_opt: OptionButton
var _tier_a_opt: OptionButton
var _body_a_opt: OptionButton
var _cult_b_opt: OptionButton
var _tier_b_opt: OptionButton
var _body_b_opt: OptionButton


func setup(p_host: Node3D, combat_box: VBoxContainer, p_peoples: Array, p_props: Array) -> void:
	host = p_host
	peoples = p_peoples
	peoples_by_id = StudioData.build_peoples_by_id(peoples)
	props_list = p_props
	for pv: Variant in props_list:
		if pv is Dictionary:
			var pd: Dictionary = pv as Dictionary
			props_by_id[str(pd.get("id", ""))] = pd
	_build_custom_matchup_ui(combat_box)


func _build_custom_matchup_ui(combat_box: VBoxContainer) -> void:
	var sep := HSeparator.new()
	combat_box.add_child(sep)

	var hdr := Label.new()
	hdr.text = "CUSTOM CROSS-CULTURE & EXTRAPLANAR DUEL"
	hdr.add_theme_font_size_override("font_size", 10)
	hdr.add_theme_color_override("font_color", Color(0.96, 0.84, 0.50))
	combat_box.add_child(hdr)

	_cult_ids.clear()
	var sorted_p: Array = peoples.duplicate()
	sorted_p.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return StudioData.short_culture_name(a).naturalnocasecmp_to(StudioData.short_culture_name(b)) < 0
	)
	for pv: Variant in sorted_p:
		_cult_ids.append(str((pv as Dictionary).get("id", "")))

	_cult_a_opt = _make_compact_row(combat_box, "A Cult:")
	_tier_a_opt = _make_compact_row(combat_box, "A Tier:")
	_body_a_opt = _make_compact_row(combat_box, "A Body:")

	_cult_b_opt = _make_compact_row(combat_box, "B Cult:")
	_tier_b_opt = _make_compact_row(combat_box, "B Tier:")
	_body_b_opt = _make_compact_row(combat_box, "B Body:")

	for b_id: String in ["mpfb_male", "mpfb_female", "mpfb_giant"]:
		_body_a_opt.add_item(b_id)
		_body_b_opt.add_item(b_id)
	_body_b_opt.select(1)

	for pv2: Variant in sorted_p:
		var pd: Dictionary = pv2 as Dictionary
		var lbl: String = StudioData.short_culture_name(pd)
		_cult_a_opt.add_item(lbl)
		_cult_b_opt.add_item(lbl)

	var def_a: int = maxi(0, _cult_ids.find("scyvoi" if peoples_by_id.has("scyvoi") else "xanadu"))
	var def_b: int = maxi(0, _cult_ids.find("shumari" if peoples_by_id.has("shumari") else "izani"))
	_cult_a_opt.select(def_a)
	_cult_b_opt.select(def_b)

	_populate_tiers_for(true)
	_populate_tiers_for(false)

	_cult_a_opt.item_selected.connect(func(_i: int): _populate_tiers_for(true))
	_body_a_opt.item_selected.connect(func(_i: int): _populate_tiers_for(true))
	_cult_b_opt.item_selected.connect(func(_i: int): _populate_tiers_for(false))
	_body_b_opt.item_selected.connect(func(_i: int): _populate_tiers_for(false))

	var btn_spawn := KratorHostUI._make_btn("Fight Custom Matchup!", "Spawn custom cross-culture duel (supports 4-arm Mamluks, armed soldiers & Extraplanar entities)")
	btn_spawn.add_theme_color_override("font_color", Color(0.58, 0.96, 0.72))
	btn_spawn.pressed.connect(_on_spawn_custom_pressed)
	combat_box.add_child(btn_spawn)


static func _make_compact_row(parent: Control, lbl_txt: String) -> OptionButton:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 4)
	parent.add_child(hb)
	var l := KratorHostUI._tag_lbl(lbl_txt)
	l.custom_minimum_size = Vector2(52, 0)
	hb.add_child(l)
	var opt := OptionButton.new()
	opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opt.custom_minimum_size = Vector2(180, 0)
	opt.clip_text = true
	opt.fit_to_longest_item = false
	KratorHostUI._style_btn(opt)
	hb.add_child(opt)
	return opt


func _populate_tiers_for(is_a: bool) -> void:
	var c_opt: OptionButton = _cult_a_opt if is_a else _cult_b_opt
	var b_opt: OptionButton = _body_a_opt if is_a else _body_b_opt
	var t_opt: OptionButton = _tier_a_opt if is_a else _tier_b_opt
	if _cult_ids.is_empty():
		return
	var cid: String = _cult_ids[clampi(c_opt.selected, 0, _cult_ids.size() - 1)]
	var bid: String = b_opt.get_item_text(maxi(0, b_opt.selected))
	var sex: String = bid.trim_prefix("mpfb_")
	var p: Dictionary = peoples_by_id.get(cid, {}) as Dictionary
	var outfits_all: Dictionary = p.get("outfits", {}) as Dictionary if p.get("outfits") is Dictionary else {}
	var omap: Dictionary = outfits_all.get(sex, outfits_all.get("male", {})) as Dictionary if outfits_all.get(sex, outfits_all.get("male", {})) is Dictionary else {}
	var tlabels: Dictionary = p.get("tier_labels", {}) as Dictionary if p.get("tier_labels") is Dictionary else {}

	t_opt.clear()
	var tids: Array[String] = []
	# Prefer military/4-arm/important tiers first for exciting combat defaults
	var prio: Array[String] = []
	var others: Array[String] = []
	for tk_v: Variant in omap.keys():
		var tk: String = str(tk_v)
		var od: Dictionary = omap[tk] as Dictionary if omap[tk] is Dictionary else {}
		var meta: Dictionary = StudioData.classify_tier_roles(tk, od, 0.1)
		var rmap: Dictionary = meta["roles"] as Dictionary
		if tk.contains("4arm") or rmap.has("military") or rmap.has("important_npc"):
			prio.append(tk)
		else:
			others.append(tk)

	for tk2: String in (prio + others):
		tids.append(tk2)
		t_opt.add_item(str(tlabels.get(tk2, tk2.replace("_", " ").capitalize())))

	if is_a:
		_tier_ids_a = tids
	else:
		_tier_ids_b = tids
	if not tids.is_empty():
		t_opt.select(0)


func _on_spawn_custom_pressed() -> void:
	if _cult_ids.is_empty():
		return
	var ca: String = _cult_ids[clampi(_cult_a_opt.selected, 0, _cult_ids.size() - 1)]
	var ta: String = _tier_ids_a[clampi(_tier_a_opt.selected, 0, _tier_ids_a.size() - 1)] if not _tier_ids_a.is_empty() else ""
	var ba: String = _body_a_opt.get_item_text(maxi(0, _body_a_opt.selected))

	var cb: String = _cult_ids[clampi(_cult_b_opt.selected, 0, _cult_ids.size() - 1)]
	var tb: String = _tier_ids_b[clampi(_tier_b_opt.selected, 0, _tier_ids_b.size() - 1)] if not _tier_ids_b.is_empty() else ""
	var bb: String = _body_b_opt.get_item_text(maxi(0, _body_b_opt.selected))

	spawn_custom_duel(ca, ta, ba, cb, tb, bb)


func spawn_custom_duel(cult_a: String, tier_a: String, body_a: String, cult_b: String, tier_b: String, body_b: String) -> void:
	var spec_a: Dictionary = build_custom_fighter_spec(cult_a, tier_a, body_a, 137, KCombatBrain.Stance.AGGRESSIVE)
	var spec_b: Dictionary = build_custom_fighter_spec(cult_b, tier_b, body_b, 251, KCombatBrain.Stance.GUARD)
	if host != null and host.has_method("spawn_custom_combat_pair"):
		host.call("spawn_custom_combat_pair", spec_a, spec_b)


func build_custom_fighter_spec(cult_id: String, tier_id: String, body_id: String, seed_v: int, stance_val: int) -> Dictionary:
	var p: Dictionary = peoples_by_id.get(cult_id, {}) as Dictionary
	var sex: String = body_id.trim_prefix("mpfb_")
	var outfits_all: Dictionary = p.get("outfits", {}) as Dictionary if p.get("outfits") is Dictionary else {}
	var omap: Dictionary = outfits_all.get(sex, outfits_all.get("male", {})) as Dictionary if outfits_all.get(sex, outfits_all.get("male", {})) is Dictionary else {}
	var eff_tier: String = tier_id
	if eff_tier == "" or not omap.has(eff_tier):
		eff_tier = str(omap.keys()[0]) if not omap.is_empty() else ""
	var oset: Dictionary = omap.get(eff_tier, {}) as Dictionary if omap.get(eff_tier) is Dictionary else {}

	var cult_short: String = StudioData.short_culture_name(p)
	var role_lbl: String = StudioData.format_role_first(eff_tier, oset, p) if not p.is_empty() else eff_tier
	var hold_d: Dictionary = (oset.get("hold", {}) as Dictionary).duplicate(true) if oset.get("hold") is Dictionary else {}

	# Auto-arm military/custom fighters with authentic cultural arms when `outfit.hold` is empty
	if hold_d.is_empty() and cult_id != "historians":
		hold_d = _pick_cultural_weapon_loadout(cult_id)

	var r_id: String = str(hold_d.get("R", ""))
	var r_prop: Dictionary = props_by_id.get(r_id, {}) as Dictionary
	var r_kind: String = str(r_prop.get("kind", ""))
	var style_s: String = "martial_arts"
	if r_kind in ["spear", "staff", "polearm", "halberd", "glaive"] or r_id.contains("spear") or r_id.contains("lance"):
		style_s = "polearm"
		if hold_d.get("L") == null:
			hold_d["both"] = true
	elif r_id != "":
		style_s = "martial_arts" # Uses unarmed/sword links seamlessly while holding weapon + shield!

	var mods_arr: Array = []
	for m0: Variant in (p.get("mods", []) as Array if p.get("mods") is Array else []):
		mods_arr.append(str(m0))
	for m1: Variant in (oset.get("mods", []) as Array if oset.get("mods") is Array else []):
		if not mods_arr.has(str(m1)):
			mods_arr.append(str(m1))

	var sc_val: float = 1.0
	if oset.has("scale"):
		var sv: Variant = oset["scale"]
		sc_val = (float((sv as Array)[0]) + float((sv as Array)[1])) * 0.5 if sv is Array else float(sv)
	elif p.has("scale"):
		var pv_sc: Variant = p["scale"]
		sc_val = (float((pv_sc as Array)[0]) + float((pv_sc as Array)[1])) * 0.5 if pv_sc is Array else float(pv_sc)

	return {
		"id": "%s_%s" % [cult_id, eff_tier],
		"name": role_lbl.get_slice("·", 0).strip_edges(),
		"title": "%s · %s" % [cult_short, eff_tier.replace("_", " ").capitalize()],
		"people": cult_id,
		"tier": eff_tier,
		"body": body_id,
		"seed": seed_v,
		"style": style_s,
		"clear_back": false,
		"hold": hold_d,
		"mods": mods_arr,
		"scale": sc_val,
		"morph": {"muscle": 0.42, "height": 0.08},
		"stats": {"martial_arts": 80.0, "melee_atk": 82.0, "melee_def": 80.0, "dodge": 76.0, "toughness": 76.0, "strength": 74.0, "dexterity": 80.0},
		"stance": stance_val,
	}


func _pick_cultural_weapon_loadout(cult_id: String) -> Dictionary:
	var best_weap: String = ""
	var best_shld: String = ""
	for pv: Variant in props_list:
		var pd: Dictionary = pv as Dictionary
		if str(pd.get("people", "")) != cult_id:
			continue
		var pid: String = str(pd.get("id", ""))
		if not FileAccess.file_exists("%s/pieces/props/%s.glb" % [StudioData.DATA_DIR, pid]):
			continue
		var pk: String = str(pd.get("kind", ""))
		if best_weap == "" and pk in ["spear", "sword", "scimitar", "axe", "mace", "polearm"]:
			best_weap = pid
		elif best_shld == "" and pk == "shield":
			best_shld = pid
	var out: Dictionary = {}
	if best_weap != "":
		out["R"] = best_weap
	if best_shld != "" and not best_weap.contains("spear") and not best_weap.contains("lance"):
		out["L"] = best_shld
	return out
