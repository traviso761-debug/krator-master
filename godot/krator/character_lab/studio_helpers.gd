# Shared UI Builders, Posture Store, Wardrobe Slot Populators & Arsenal Gizmo Helpers
# (`res://krator/character_lab/studio_helpers.gd`) keeping every sub-controller `< 700` lines.
extends RefCounted

const StudioData := preload("res://krator/character_lab/studio_data.gd")
const KCharPosture := preload("res://krator/character/kchar_posture.gd")


# ---------------------------------------------------------------------------
# Shared Studio Sidebar & Control Builders
# ---------------------------------------------------------------------------

static func make_side_panel(is_left: bool) -> PanelContainer:
	var p := PanelContainer.new()
	p.clip_contents = true
	p.anchor_top = 0.0
	p.anchor_bottom = 1.0
	p.offset_top = 52
	p.offset_bottom = -10
	if is_left:
		p.anchor_left = 0.0
		p.anchor_right = 0.0
		p.offset_left = 10
		p.offset_right = 356
	else:
		p.anchor_left = 1.0
		p.anchor_right = 1.0
		p.offset_left = -356
		p.offset_right = -10
	p.add_theme_stylebox_override("panel", KratorHostUI._box_style(
		Color(0.082, 0.072, 0.055, 0.93), Color(0.46, 0.34, 0.21, 0.88), 6, 8, 7
	))
	return p


static func make_scroll_vbox(panel: PanelContainer) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(sc)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 4)
	sc.add_child(vb)
	return vb


static func sec_hdr(parent: Control, txt: String) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", Color(0.95, 0.82, 0.50))
	parent.add_child(l)
	return l


static func labeled_opt(parent: Control, lbl_txt: String) -> OptionButton:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 4)
	parent.add_child(hb)
	var l := KratorHostUI._tag_lbl(lbl_txt)
	l.custom_minimum_size = Vector2(56, 0)
	hb.add_child(l)
	var opt := OptionButton.new()
	opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opt.clip_text = true
	opt.fit_to_longest_item = false
	KratorHostUI._style_btn(opt)
	hb.add_child(opt)
	return opt


static func make_slider_row(parent: Control, lbl_txt: String, lo: float, hi: float, def_v: float, on_chg: Callable) -> Dictionary:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 4)
	parent.add_child(hb)
	var l := KratorHostUI._tag_lbl(lbl_txt)
	l.custom_minimum_size = Vector2(56, 0)
	hb.add_child(l)
	var sl := HSlider.new()
	sl.min_value = lo
	sl.max_value = hi
	sl.step = 0.02
	sl.value = def_v
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.focus_mode = Control.FOCUS_NONE
	hb.add_child(sl)
	var vl := KratorHostUI._tag_lbl("%.2f" % def_v)
	vl.custom_minimum_size = Vector2(38, 0)
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hb.add_child(vl)
	sl.value_changed.connect(func(v: float):
		vl.text = "%.2f" % v
		on_chg.call(v)
	)
	return {"slider": sl, "val_lbl": vl}


static func make_color_btn(parent: Control, lbl_txt: String, col: Color, on_col: Callable) -> ColorPickerButton:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 3)
	parent.add_child(hb)
	hb.add_child(KratorHostUI._tag_lbl(lbl_txt))
	var cp := ColorPickerButton.new()
	cp.edit_alpha = false
	cp.color = col
	cp.custom_minimum_size = Vector2(28, 22)
	cp.focus_mode = Control.FOCUS_NONE
	cp.color_changed.connect(on_col)
	hb.add_child(cp)
	return cp


# ---------------------------------------------------------------------------
# Wardrobe Slot, Hand & Face Target Populators
# ---------------------------------------------------------------------------

static func worn_slot_id(rec: Dictionary, sl: String) -> String:
	if sl == "hair" or sl == "beard":
		return str(rec.get(sl, "")) if rec.get(sl) != null else ""
	var arm: Dictionary = rec.get("armour", {}) as Dictionary if rec.get("armour") is Dictionary else {}
	return str(arm.get(sl, "")) if arm.get(sl) != null else ""


static func populate_face_targets(fig: KCharFigure, sliders_doc: Dictionary, face_opt: OptionButton) -> Array[String]:
	var face_ids: Array[String] = []
	face_opt.clear()
	if fig == null:
		return face_ids
	var morph_meta: Dictionary = fig.kit.get("morph", {}) as Dictionary if fig.kit.get("morph") is Dictionary else {}
	var mlist: Array = morph_meta.get("morphs", []) as Array if morph_meta.get("morphs") is Array else []
	for mv: Variant in mlist:
		if mv is Dictionary:
			var md: Dictionary = mv as Dictionary
			if str(md.get("group", "")) == "Face":
				var fid: String = str(md.get("id", ""))
				face_ids.append(fid)
				face_opt.add_item(str(md.get("label", fid)))
	if face_ids.is_empty():
		for sv: Variant in (sliders_doc.get("sliders", []) as Array):
			if sv is Dictionary and str((sv as Dictionary).get("group", "")) == "Face":
				var sid: String = str((sv as Dictionary).get("id", ""))
				face_ids.append(sid)
				face_opt.add_item(str((sv as Dictionary).get("label", sid)))
	return face_ids


static func populate_hand_dropdowns(props_list: Array, hand_opts: Dictionary) -> Dictionary:
	var out: Dictionary = {"R": [], "L": []}
	for side: String in ["R", "L"]:
		var opt: OptionButton = hand_opts[side] as OptionButton
		opt.clear()
		var ids: Array[String] = [""]
		opt.add_item("(Empty)")
		for pv: Variant in props_list:
			var pd: Dictionary = pv as Dictionary
			var pid: String = str(pd.get("id", ""))
			var p_kind: String = str(pd.get("kind", ""))
			if p_kind == "sheath" or pid == "arrow":
				continue
			if side == "L" and not (str(pd.get("hand", "R")) == "L" or p_kind in ["shield", "bow", "lantern", "tool", "drink", "food"]):
				continue
			ids.append(pid)
			opt.add_item("%s (%s)" % [str(pd.get("label", pid)), str(pd.get("people", "gen"))])
		out[side] = ids
	return out


static func populate_slot_dropdowns(fig: KCharFigure, current_rec: Dictionary, mixer_slots: Array, slot_opts: Dictionary, show_all: bool) -> Dictionary:
	var out: Dictionary = {}
	if fig == null:
		return out
	var cur_cult: String = str(current_rec.get("people", ""))
	var items: Array = fig.kit.get("items", []) as Array if fig.kit.get("items") is Array else []
	for sl_v: Variant in mixer_slots:
		var sl: String = str(sl_v)
		var opt: OptionButton = slot_opts[sl] as OptionButton
		opt.clear()
		var ids: Array[String] = [""]
		opt.add_item("(None)")
		var worn_id: String = worn_slot_id(current_rec, sl)
		for it_v: Variant in items:
			if not (it_v is Dictionary):
				continue
			var it: Dictionary = it_v as Dictionary
			if str(it.get("slot", "")) != sl:
				continue
			var iid: String = str(it.get("id", ""))
			var it_cult: String = str(it.get("culture", ""))
			var keep: bool = show_all or iid == worn_id or sl in ["hair", "beard", "implant"] or cur_cult == "" or it_cult == "" or it_cult == cur_cult
			if not keep:
				continue
			if not KChar.fits(it, current_rec, fig.kit) and iid != worn_id:
				continue
			ids.append(iid)
			opt.add_item(str(it.get("name", iid)))
		out[sl] = ids
		opt.select(maxi(0, ids.find(worn_id)))
	return out


# ---------------------------------------------------------------------------
# Posture Document Helpers (`posture.json`)
# ---------------------------------------------------------------------------

# What a body has in the document for every clip.
static func posture_of_body(posture_doc: Dictionary, body_key: String) -> Dictionary:
	var bodies_d: Variant = posture_doc.get("bodies")
	var holds: Variant = (bodies_d as Dictionary).get(body_key) if bodies_d is Dictionary else null
	return holds as Dictionary if holds is Dictionary else {}


# What each clip changes in the document for one body, by clip.
static func clip_postures(posture_doc: Dictionary, body_key: String) -> Dictionary:
	var by_clip: Dictionary = {}
	var clips_d: Dictionary = posture_doc.get("clips", {}) as Dictionary if posture_doc.get("clips") is Dictionary else {}
	for ck_v: Variant in clips_d.keys():
		var ce: Variant = clips_d[ck_v]
		if ce is Dictionary and (ce as Dictionary).get(body_key) is Dictionary:
			by_clip[str(ck_v)] = ((ce as Dictionary)[body_key] as Dictionary).duplicate(true)
	return by_clip


# What the figures in the lineup take for one clip: its own entry, or without one another clip's (`KCharPosture.records`: a clip made of the walk takes the walk's).
static func clip_posture(posture_doc: Dictionary, body_key: String, clip: String, lineup_entries: Array) -> Dictionary:
	var by_clip: Dictionary = clip_postures(posture_doc, body_key)
	if not lineup_entries.is_empty():
		KCharPosture.records(by_clip, ((lineup_entries[0] as Dictionary)["fig"] as KCharFigure).clip_data, body_key, posture_of_body(posture_doc, body_key))
	return by_clip.get(clip, {}) as Dictionary


static func get_posture_val(posture_doc: Dictionary, posture_body_key: String, posture_scope: String, current_clip: String, pkey: String, lineup_entries: Array = []) -> float:
	var base_v: float = float(posture_of_body(posture_doc, posture_body_key).get(pkey, 0.0))
	if posture_scope == "body":
		return base_v
	return base_v + float(clip_posture(posture_doc, posture_body_key, current_clip, lineup_entries).get(pkey, 0.0))


static func set_posture_joint_value(posture_doc: Dictionary, posture_body_key: String, posture_scope: String, current_clip: String, pkey: String, total_val: float, lineup_entries: Array = []) -> void:
	if not (posture_doc.get("bodies") is Dictionary):
		posture_doc["bodies"] = {"mpfb_male": {}, "mpfb_female": {}}
	var bodies_d: Dictionary = posture_doc["bodies"] as Dictionary
	if not (bodies_d.get(posture_body_key) is Dictionary):
		bodies_d[posture_body_key] = {}
	var bmap: Dictionary = bodies_d[posture_body_key] as Dictionary
	if posture_scope == "body":
		bmap[pkey] = snappedf(total_val, 0.5)
		return
	var base_v: float = float(bmap.get(pkey, 0.0))
	var delta: float = snappedf(total_val - base_v, 0.5)
	if not (posture_doc.get("clips") is Dictionary):
		posture_doc["clips"] = {}
	var clips_d: Dictionary = posture_doc["clips"] as Dictionary
	if not (clips_d.get(current_clip) is Dictionary):
		clips_d[current_clip] = {}
	var cmap: Dictionary = clips_d[current_clip] as Dictionary
	if not (cmap.get(posture_body_key) is Dictionary):    # its first change of its own: on top of what it took until now
		cmap[posture_body_key] = clip_posture(posture_doc, posture_body_key, current_clip, lineup_entries).duplicate(true)
	var cbmap: Dictionary = cmap[posture_body_key] as Dictionary
	if absf(delta) < 0.01:
		cbmap.erase(pkey)
	else:
		cbmap[pkey] = delta


static func push_posture_doc_to_figures(posture_doc: Dictionary, lineup_entries: Array) -> void:
	for e_v: Variant in lineup_entries:
		var e: Dictionary = e_v as Dictionary
		var fg: KCharFigure = e["fig"] as KCharFigure
		var pk: String = "mpfb_female" if fg.body == "mpfb_female" else "mpfb_male"
		fg.posture = posture_of_body(posture_doc, pk).duplicate(true)
		var by_clip: Dictionary = clip_postures(posture_doc, pk)
		KCharPosture.records(by_clip, fg.clip_data, pk, fg.posture)
		fg.posture_clips = by_clip


# ---------------------------------------------------------------------------
# Arsenal Stage, Gizmo & Tuner Helpers
# ---------------------------------------------------------------------------

static func make_gizmo_sphere(col: Color, rad: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = rad
	sm.height = rad * 2.0
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.no_depth_test = true
	mat.albedo_color = col
	sm.material = mat
	mi.mesh = sm
	mi.visible = false
	return mi


static func rebuild_livery_stand(stand_root: Node3D, r_id: String, l_id: String) -> void:
	if stand_root == null:
		return
	for ch: Node in stand_root.get_children():
		stand_root.remove_child(ch)
		ch.queue_free()
	var ped_mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.28
	cyl.bottom_radius = 0.32
	cyl.height = 0.06
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.24, 0.18, 0.13)
	pmat.roughness = 0.72
	cyl.material = pmat
	ped_mi.mesh = cyl
	ped_mi.position.y = 0.03
	stand_root.add_child(ped_mi)
	if r_id != "" and FileAccess.file_exists("%s/pieces/props/%s.glb" % [StudioData.DATA_DIR, r_id]):
		var rn := KCharFigure._scene("%s/pieces/props/%s.glb" % [StudioData.DATA_DIR, r_id]) as Node3D
		if rn != null:
			rn.position = Vector3(-0.10, 0.88, 0.0)
			stand_root.add_child(rn)
	if l_id != "" and FileAccess.file_exists("%s/pieces/props/%s.glb" % [StudioData.DATA_DIR, l_id]):
		var ln := KCharFigure._scene("%s/pieces/props/%s.glb" % [StudioData.DATA_DIR, l_id]) as Node3D
		if ln != null:
			ln.position = Vector3(0.14, 0.88, 0.08)
			stand_root.add_child(ln)


static func matches_kind_filter(pd: Dictionary, kf: String) -> bool:
	if kf == "all":
		return true
	var pk: String = str(pd.get("kind", "")).to_lower()
	if kf == "polearm":
		return pk in ["spear", "staff", "polearm", "halberd", "glaive"]
	if kf == "blunt":
		return pk in ["mace", "blunt", "club", "hammer", "flail"]
	if kf == "sword":
		return pk in ["sword", "scimitar", "dagger", "sabre"]
	if kf == "food" or kf == "drink":
		if pk == kf:
			return true
		if pd.get("edible") is Dictionary:
			return str((pd["edible"] as Dictionary).get("kind", "")) == kf
	return pk == kf


static func build_tuner_patch(grip_modes: Array, grip_idx: int, low_turn_v: float, sup_spins: Array, stock_spins: Array, pt_spins: Array) -> Dictionary:
	var patch: Dictionary = {"grip": grip_modes[clampi(grip_idx, 0, grip_modes.size() - 1)]}
	patch["low_turn"] = low_turn_v if absf(low_turn_v) > 0.01 else null
	var sup_arr: Array = []
	var has_sup: bool = false
	for i: int in range(6):
		var sv: float = snappedf((sup_spins[i] as SpinBox).value, 0.001)
		sup_arr.append(sv)
		if absf(sv) > 0.0005:
			has_sup = true
	if has_sup:
		patch["support"] = sup_arr
	var s0: float = (stock_spins[0] as SpinBox).value
	var s1: float = (stock_spins[1] as SpinBox).value
	var s2: float = (stock_spins[2] as SpinBox).value
	if absf(s0) > 0.001 or absf(s1) > 0.001 or absf(s2) > 0.001:
		var hw: float = maxf(0.02, s2)
		patch["stock"] = [snappedf(s0, 0.001), snappedf(s1, 0.001), hw, hw, hw]
	var p0: float = (pt_spins[0] as SpinBox).value
	var p1: float = (pt_spins[1] as SpinBox).value
	var p2: float = (pt_spins[2] as SpinBox).value
	if absf(p0) > 0.001 or absf(p1) > 0.001 or absf(p2) > 0.001:
		patch["point"] = [snappedf(p0, 0.001), snappedf(p1, 0.001), snappedf(p2, 0.001)]
	return patch


static func build_clip_catalog(clips_doc: Dictionary) -> Dictionary:
	var all_clips: Array[Dictionary] = []
	var group_ids: Array[String] = ["all", "idle"]
	for gv: Variant in (clips_doc.get("groups", []) as Array if clips_doc.get("groups") is Array else []):
		if gv is Dictionary:
			var gid: String = str((gv as Dictionary).get("id", ""))
			if gid != "" and not group_ids.has(gid):
				group_ids.append(gid)
	var dropped: Array = clips_doc.get("dropped", []) as Array if clips_doc.get("dropped") is Array else []
	var seen: Dictionary = {}
	for base_k: String in ["idle", "walk", "run", "idle_1", "idle_3", "idle_5", "idle_6"]:
		if not dropped.has(base_k):
			seen[base_k] = true
			all_clips.append({
				"key": base_k,
				"label": base_k.replace("_", " ").capitalize(),
				"group": "move" if base_k in ["walk", "run"] else "idle",
				"loop": true,
			})
	for cv: Variant in (clips_doc.get("clips", []) as Array if clips_doc.get("clips") is Array else []):
		if not (cv is Dictionary):
			continue
		var cd: Dictionary = cv as Dictionary
		var ck: String = str(cd.get("key", ""))
		if ck == "" or dropped.has(ck) or seen.has(ck):
			continue
		seen[ck] = true
		all_clips.append({
			"key": ck,
			"label": str(cd.get("label", ck)),
			"group": str(cd.get("group", "other")),
			"loop": bool(cd.get("loop", true)),
			"hold": cd.get("hold", {}),
			"two_hands": cd.get("two_hands", []),
		})
	return {"clips": all_clips, "groups": group_ids}


static func make_posture_slider_rows(rv: VBoxContainer, defs: Array, on_joint_edit: Callable) -> Dictionary:
	var out: Dictionary = {}
	for pdef_v: Variant in defs:
		var pdef: Dictionary = pdef_v as Dictionary
		var pkey: String = str(pdef["key"])
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 4)
		rv.add_child(hb)
		var lbl := KratorHostUI._tag_lbl(str(pdef["label"]))
		lbl.custom_minimum_size = Vector2(92, 0)
		hb.add_child(lbl)
		var sl := HSlider.new()
		sl.min_value = float(pdef["lo"])
		sl.max_value = float(pdef["hi"])
		sl.step = 0.5
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sl.focus_mode = Control.FOCUS_NONE
		hb.add_child(sl)
		var sp := SpinBox.new()
		sp.min_value = float(pdef["lo"])
		sp.max_value = float(pdef["hi"])
		sp.step = 0.5
		sp.custom_minimum_size = Vector2(64, 0)
		hb.add_child(sp)
		sl.value_changed.connect(func(v: float): on_joint_edit.call(pkey, v, true))
		sp.value_changed.connect(func(v: float): on_joint_edit.call(pkey, v, false))
		out[pkey] = {"slider": sl, "spin": sp}
	return out


static func filter_wardrobe_outfits(
	all_outfits: Array,
	want_cult: String,
	want_role: String,
	want_cls: String,
	query_raw: String,
	only_comm: bool,
	comments_map: Dictionary,
	outfit_list: ItemList
) -> Array:
	var q: String = query_raw.strip_edges().to_lower()
	var filtered: Array = []
	outfit_list.clear()
	for ov: Variant in all_outfits:
		var oe: Dictionary = ov as Dictionary
		if want_cult != "all" and str(oe["people_id"]) != want_cult:
			continue
		if want_cls != "all" and str(oe["class"]) != want_cls:
			continue
		if want_role != "all" and not (oe["roles"] as Dictionary).has(want_role):
			continue
		var oset: Dictionary = oe["set"] as Dictionary
		var torso_s: String = str(oset.get("torso", "")) if oset.get("torso") != null else ""
		var cm: Dictionary = StudioData.find_comment_for_outfit(comments_map, str(oe["id"]), torso_s)
		if only_comm and cm.is_empty():
			continue
		if q != "":
			var hay: String = (str(oe["label"]) + " " + str(oe["id"]) + " " + str(cm.get("text", ""))).to_lower()
			if not hay.contains(q):
				continue
		filtered.append(oe)
		outfit_list.add_item(("💬 " if not cm.is_empty() else "") + str(oe["label"]))
	return filtered
