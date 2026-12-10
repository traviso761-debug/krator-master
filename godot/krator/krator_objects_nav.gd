# Shared Catalog, Readiness Check, Scene Router & Alphabetical Navigation Menu Builder for Krator Objects
# (`godot/krator/krator_objects_nav.gd` — twin of `godot/krator/biome_testbed_nav.gd` and `kits_inspector.gd`).
# Covers all placeable Krator world objects (`gallery/index.template.html` section `objects`):
#   - Watercraft & Ocean Ships (`ringsea`, `port-ships`)
#   - Mechs & Extraplanar Walkers (`mechs`, `extraplanar`)
#   - Motor Vehicles, Crawlers, Rail Rolling Stock & Cultural Carts (`motor-vehicles`, `carts-sleds`)
#   - Fauna (`fauna`), Geological Resource Nodes (`resources`), Master Plants (`plants`), and Master Catalog Props (`catalog-props`)
# Used by both `res://gallery.tscn` (Gallery header "Krator Objects (...) ▾" nav page) and `res://vehicles_inspector.tscn` (`B` drawer).
class_name KratorObjectsNav
extends RefCounted

const MANIFEST_PATH := "res://data/vehicles/vehicles-manifest.json"
const SCENE_PATH := "res://vehicles_inspector.tscn"
const PREVIEW_CAP_PER_GROUP := 12

static var pending_collection_id := ""
static var pending_piece_key := ""
static var pending_walk := false
static var _cached_manifest := {}
static var _cached_mtime := -1
static var _cached_size := -1


static func _strip_article(s: String) -> String:
	var low := s.strip_edges().to_lower()
	for pfx in ["the ", "a ", "an "]:
		if low.begins_with(pfx):
			return low.substr(pfx.length()).strip_edges()
	return low


static func load_manifest() -> Dictionary:
	var cur_mtime := int(FileAccess.get_modified_time(MANIFEST_PATH)) if FileAccess.file_exists(MANIFEST_PATH) else -2
	var cur_size := int(FileAccess.get_size(MANIFEST_PATH)) if FileAccess.file_exists(MANIFEST_PATH) else -2
	if not _cached_manifest.is_empty() and cur_mtime == _cached_mtime and cur_size == _cached_size:
		return _cached_manifest

	var raw: Variant = KData.read_json(MANIFEST_PATH)
	if not (raw is Dictionary):
		return {
			"collections": [],
			"collection_count": 0,
			"ready_collection_count": 0,
			"object_count": 0,
			"proto_count": 0,
		}
	var doc: Dictionary = raw as Dictionary
	var cols_dict: Dictionary = doc.get("collections", {}) if doc.get("collections") is Dictionary else {}

	var col_arr: Array = []
	var total_objs := 0
	var total_protos := 0
	var ready_cols := 0

	for cid_v: Variant in cols_dict.keys():
		var cid := str(cid_v)
		var src_c: Dictionary = cols_dict[cid_v] as Dictionary
		var cinfo := {
			"id": cid,
			"name": src_c.get("name", cid),
			"category": src_c.get("category", "prop"),
			"waterline": src_c.get("waterline", false),
			"source": src_c.get("source", ""),
			"blurb": src_c.get("blurb", ""),
			"protoCount": src_c.get("protoCount", 0),
			"_sort": _strip_article(str(src_c.get("name", cid))),
		}
		var glb_path := "res://data/vehicles/%s.glb" % cid
		var ready := FileAccess.file_exists(glb_path) and not KratorGalleryNav.is_lfs_pointer(glb_path)
		cinfo["ready"] = ready
		if ready:
			ready_cols += 1

		var pmap: Dictionary = src_c.get("pieces", {}) if src_c.get("pieces") is Dictionary else {}
		var items: Array = []
		for pk_v: Variant in pmap.keys():
			var pk := str(pk_v)
			var src_p: Dictionary = pmap[pk_v] as Dictionary
			var nm := str(src_p.get("name", pk))
			items.append({
				"key": pk,
				"name": nm,
				"culture": src_p.get("culture", "generic"),
				"family": src_p.get("family", "object"),
				"role": src_p.get("role", ""),
				"blurb": src_p.get("blurb", ""),
				"w": src_p.get("w", 0.0),
				"d": src_p.get("d", 0.0),
				"h": src_p.get("h", 0.0),
				"draft": src_p.get("draft", 0.0),
				"variants": src_p.get("variants", 1),
				"ready": ready,
				"_sort": _strip_article(nm),
			})

		# Strictly alphabetical A -> Z by item name (ignoring leading article "The ")
		items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var an := str(a["_sort"])
			var bn := str(b["_sort"])
			return an < bn if an != bn else str(a["key"]) < str(b["key"])
		)
		cinfo["items"] = items
		total_objs += items.size()
		total_protos += int(cinfo.get("protoCount", items.size()))
		col_arr.append(cinfo)

	# Strictly alphabetical A -> Z by Collection Name
	col_arr.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var an := str(a["_sort"])
		var bn := str(b["_sort"])
		return an < bn if an != bn else str(a["id"]) < str(b["id"])
	)

	_cached_mtime = cur_mtime
	_cached_size = cur_size
	_cached_manifest = {
		"collections": col_arr,
		"collection_count": col_arr.size(),
		"ready_collection_count": ready_cols,
		"object_count": total_objs,
		"proto_count": total_protos,
		"total_tris": int(doc.get("totalTris", 0)),
	}
	return _cached_manifest


static func open_object(tree: SceneTree, collection_id: String, piece_key: String = "", walk: bool = false) -> int:
	if tree == null or not FileAccess.file_exists(SCENE_PATH):
		return ERR_CANT_OPEN
	pending_collection_id = collection_id if collection_id != "" else "ringsea"
	pending_piece_key = piece_key
	pending_walk = walk
	KratorGalleryNav.opened_from_gallery = true
	KratorGalleryNav.pending_entry = {
		"id": "object:inspector",
		"name": "Krator Objects Inspector",
		"scene": SCENE_PATH,
		"collection_id": pending_collection_id,
		"piece_key": piece_key,
		"walk": walk,
	}
	return tree.change_scene_to_file(SCENE_PATH)


static func _item_badge_text(pd: Dictionary, is_waterline: bool) -> String:
	var cult := str(pd.get("culture", "generic"))
	var role_s := str(pd.get("role", pd.get("family", "object")))
	var dim_s := "%.1f×%.1f×%.1f m" % [float(pd.get("d", 0.0)), float(pd.get("w", 0.0)), float(pd.get("h", 0.0))]
	if is_waterline and float(pd.get("draft", 0.0)) > 0.05:
		dim_s += " (draft %.1f m)" % float(pd.get("draft", 0.0))
	var nvars := int(pd.get("variants", 1))
	var v_lbl := (" · %d vars" % nvars) if nvars > 1 else ""
	return "%s · %s · %s%s" % [cult, role_s, dim_s, v_lbl]


static func build_nav_drawer(
		title_text: String,
		on_pick_object: Callable,
		on_close: Callable,
		show_open_default_btn: bool = false,
		on_open_default: Callable = Callable()) -> Dictionary:
	var panel := PanelContainer.new()
	panel.name = "KratorObjectsNavMenu"
	panel.visible = false
	panel.custom_minimum_size = Vector2(820, 640)
	panel.add_theme_stylebox_override("panel", KratorHostUI._box_style(
		Color(0.072, 0.078, 0.076, 0.98), Color(0.34, 0.78, 0.84, 0.96), 8, 14, 12
	))

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	# Header Row
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	vbox.add_child(hdr)

	var ttl := Label.new()
	ttl.text = title_text
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl.add_theme_font_size_override("font_size", 16)
	ttl.add_theme_color_override("font_color", Color(0.68, 0.95, 0.98))
	hdr.add_child(ttl)

	if show_open_default_btn and on_open_default.is_valid():
		var b_go := KratorHostUI._make_btn("Open 3D Objects Inspector  →", "Launch the walkable & flyable 3D Krator Objects Inspector")
		b_go.add_theme_color_override("font_color", Color(1.0, 0.92, 0.60))
		b_go.pressed.connect(func() -> void: on_open_default.call())
		hdr.add_child(b_go)

	var b_cls := KratorHostUI._make_btn("Close (O / B / Esc)", "Close Krator Objects navigation page")
	b_cls.pressed.connect(func() -> void:
		if on_close.is_valid():
			on_close.call()
		else:
			panel.visible = false
	)
	hdr.add_child(b_cls)

	var sub := Label.new()
	sub.text = "Placeable Krator world objects organized alphabetically A → Z by Collection, with every vessel, mech, vehicle, animal, resource node, plant & catalog prop underneath."
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", Color(0.72, 0.76, 0.72))
	vbox.add_child(sub)

	# Search & Summary Row
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 8)
	vbox.add_child(srow)

	var search := LineEdit.new()
	search.name = "ObjectNavSearch"
	search.placeholder_text = "Filter Krator objects (e.g. Trireme, Centurion, Caravan, Salamander, Copper, Mushroom, Throne)…"
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.clear_button_enabled = true
	srow.add_child(search)

	var summary_lbl := Label.new()
	summary_lbl.add_theme_font_size_override("font_size", 12)
	summary_lbl.add_theme_color_override("font_color", Color(0.86, 0.92, 0.88))
	srow.add_child(summary_lbl)

	# Category Filter Pills Row
	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 5)
	vbox.add_child(crow)
	crow.add_child(KratorHostUI._tag_lbl("Domain:"))

	var cat_btns := {}
	var state := {
		"active_collection": "",
		"active_piece": "",
		"category_filter": "",
		"expanded": {},
		"manifest": load_manifest(),
		"rendered_collections": PackedStringArray(),
	}

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var list_box := VBoxContainer.new()
	list_box.name = "ObjectCollectionsContainer"
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 10)
	scroll.add_child(list_box)

	for cp in [
		["", "All Objects"],
		["vessel", "Vessels & Ships"],
		["mech", "Mechs & Walkers"],
		["vehicle", "Vehicles, Rail & Carts"],
		["fauna", "Fauna"],
		["resource", "Resources"],
		["plant", "Plants"],
		["prop", "Catalog & Props"],
	]:
		var ck := str(cp[0])
		var cb := KratorHostUI._make_btn(str(cp[1]), "Filter Krator Objects domain", true)
		cb.button_pressed = (ck == "")
		cb.pressed.connect(func() -> void:
			state["category_filter"] = ck
			for ok_v in cat_btns:
				(cat_btns[ok_v] as Button).set_pressed_no_signal(str(ok_v) == ck)
			_populate_nav_list(list_box, search, summary_lbl, state, on_pick_object)
		)
		cat_btns[ck] = cb
		crow.add_child(cb)

	vbox.add_child(scroll)

	var refresh_fn := func(active_col: String = "", active_key: String = "") -> void:
		if active_col != "":
			state["active_collection"] = active_col
		if active_key != "":
			state["active_piece"] = active_key
		_populate_nav_list(list_box, search, summary_lbl, state, on_pick_object)

	search.text_changed.connect(func(_t: String) -> void:
		_populate_nav_list(list_box, search, summary_lbl, state, on_pick_object)
	)
	_populate_nav_list(list_box, search, summary_lbl, state, on_pick_object)

	return {
		"panel": panel,
		"search": search,
		"list_box": list_box,
		"summary_lbl": summary_lbl,
		"state": state,
		"refresh": refresh_fn,
	}


static func _populate_nav_list(
		list_box: VBoxContainer,
		search: LineEdit,
		summary_lbl: Label,
		state: Dictionary,
		on_pick_object: Callable) -> void:
	var cur_c := str(state["active_collection"])
	var cur_k := str(state["active_piece"])
	var cat_f := str(state["category_filter"])
	var expanded_map: Dictionary = state["expanded"]
	var mf: Dictionary = load_manifest()
	state["manifest"] = mf

	for ch: Node in list_box.get_children():
		list_box.remove_child(ch)
		ch.free()

	var q := search.text.strip_edges().to_lower()
	var cols: Array = mf.get("collections", [])
	var shown_c := 0
	var shown_items := 0
	var rendered_names := PackedStringArray()

	for c_v: Variant in cols:
		if not (c_v is Dictionary):
			continue
		var c: Dictionary = c_v
		var cid := str(c.get("id", ""))
		var cname := str(c.get("name", cid))
		var ccat := str(c.get("category", "prop"))
		if cat_f != "" and ccat != cat_f:
			continue
		var csrc := str(c.get("source", ""))
		var cblurb := str(c.get("blurb", ""))
		var is_water := bool(c.get("waterline", false))
		var items: Array = c.get("items", [])

		var c_hay := ("%s %s %s %s %s" % [cname, cid, ccat, csrc, cblurb]).to_lower()
		var c_match := (q == "") or c_hay.contains(q)
		var matching_items: Array = []
		for it_v: Variant in items:
			if not (it_v is Dictionary):
				continue
			var it: Dictionary = it_v
			if c_match and q == "":
				matching_items.append(it)
			else:
				var i_hay := "%s %s %s %s %s %s" % [
					str(it.get("name", "")), str(it.get("key", "")),
					str(it.get("culture", "")), str(it.get("family", "")),
					str(it.get("role", "")), str(it.get("blurb", ""))
				]
				if c_hay.contains(q) or i_hay.to_lower().contains(q):
					matching_items.append(it)

		if matching_items.is_empty():
			continue

		shown_c += 1
		shown_items += matching_items.size()
		rendered_names.append(cname)
		var is_cur_col := (cid == cur_c)

		var c_card := PanelContainer.new()
		c_card.name = "ObjectGroup_" + cid
		c_card.add_theme_stylebox_override("panel", KratorHostUI._box_style(
			Color(0.105, 0.125, 0.122, 0.96) if is_cur_col else Color(0.092, 0.098, 0.094, 0.94),
			Color(0.42, 0.86, 0.92, 0.98) if is_cur_col else Color(0.28, 0.44, 0.46, 0.85),
			6, 10, 8
		))
		list_box.add_child(c_card)

		var c_col := VBoxContainer.new()
		c_col.add_theme_constant_override("separation", 5)
		c_card.add_child(c_col)

		# Collection Header Row (Alphabetical Title + Source & Count + Enter Collection Button)
		var ch_row := HBoxContainer.new()
		ch_row.add_theme_constant_override("separation", 8)
		c_col.add_child(ch_row)

		var c_lbl := Label.new()
		c_lbl.text = cname
		c_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c_lbl.add_theme_font_size_override("font_size", 15)
		c_lbl.add_theme_color_override("font_color", Color(0.74, 0.97, 1.0) if is_cur_col else Color(0.92, 0.86, 0.62))
		ch_row.add_child(c_lbl)

		var src_lbl := Label.new()
		src_lbl.text = "%s · %d objects" % [csrc, matching_items.size()]
		src_lbl.add_theme_font_size_override("font_size", 11)
		src_lbl.add_theme_color_override("font_color", Color(0.66, 0.72, 0.68))
		ch_row.add_child(src_lbl)

		var c_open := KratorHostUI._make_btn("Enter Collection →", "Open the full %s showcase in 3D" % cname)
		c_open.pressed.connect(func() -> void:
			on_pick_object.call(cid, "", false)
		)
		ch_row.add_child(c_open)

		if cblurb != "":
			var n_lbl := Label.new()
			n_lbl.text = cblurb
			n_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			n_lbl.add_theme_font_size_override("font_size", 11)
			n_lbl.add_theme_color_override("font_color", Color(0.72, 0.74, 0.68))
			c_col.add_child(n_lbl)

		# Indented Alphabetical Object List Underneath Collection
		var indent := MarginContainer.new()
		indent.add_theme_constant_override("margin_left", 18)
		indent.add_theme_constant_override("margin_top", 2)
		c_col.add_child(indent)

		var it_vbox := VBoxContainer.new()
		it_vbox.name = "ObjectsList_" + cid
		it_vbox.add_theme_constant_override("separation", 4)
		indent.add_child(it_vbox)

		var is_exp := bool(expanded_map.get(cid, false)) or (q != "") or (cat_f != "")
		var cap_n := matching_items.size() if is_exp else mini(matching_items.size(), PREVIEW_CAP_PER_GROUP)

		for idx_i in cap_n:
			var it_d: Dictionary = matching_items[idx_i]
			var pkey := str(it_d.get("key", ""))
			var pname := str(it_d.get("name", pkey))
			var pready := bool(it_d.get("ready", false))
			var is_active_it := is_cur_col and (pkey == cur_k)

			var it_row := HBoxContainer.new()
			it_row.add_theme_constant_override("separation", 8)
			it_vbox.add_child(it_row)

			var prefix := "▸ " if is_active_it else "• "
			var it_btn := KratorHostUI._make_btn("%s%s [%s]" % [prefix, pname, pkey], str(it_d.get("blurb", pname)))
			it_btn.custom_minimum_size = Vector2(310, 0)
			it_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			it_btn.disabled = not pready
			if is_active_it:
				it_btn.add_theme_color_override("font_color", Color(1.0, 0.92, 0.58))
			it_btn.pressed.connect(func() -> void:
				on_pick_object.call(cid, pkey, false)
			)
			it_row.add_child(it_btn)

			var walk_btn := KratorHostUI._make_btn("Walk Deck" if is_water else "Walk Pad", "Walk beside or aboard %s" % pname)
			walk_btn.disabled = not pready
			walk_btn.pressed.connect(func() -> void:
				on_pick_object.call(cid, pkey, true)
			)
			it_row.add_child(walk_btn)

			var badge := Label.new()
			badge.text = _item_badge_text(it_d, is_water) if pready else "Not exported yet (run tools/vehicles_pack.py --export-glb)"
			badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			badge.clip_text = true
			badge.add_theme_font_size_override("font_size", 11)
			badge.add_theme_color_override("font_color", Color(0.76, 0.82, 0.78) if pready else Color(0.88, 0.52, 0.42))
			it_row.add_child(badge)

		if matching_items.size() > cap_n:
			var more_btn := KratorHostUI._make_btn(
				"Show all %d objects in %s (A → Z)  ▾" % [matching_items.size(), cname],
				"Expand all %d objects in %s" % [matching_items.size(), cname]
			)
			more_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			more_btn.add_theme_color_override("font_color", Color(0.68, 0.94, 0.98))
			more_btn.pressed.connect(func() -> void:
				expanded_map[cid] = true
				_populate_nav_list(list_box, search, summary_lbl, state, on_pick_object)
			)
			it_vbox.add_child(more_btn)
		elif bool(expanded_map.get(cid, false)) and q == "" and cat_f == "" and matching_items.size() > PREVIEW_CAP_PER_GROUP:
			var less_btn := KratorHostUI._make_btn("Collapse to top %d  ▴" % PREVIEW_CAP_PER_GROUP, "Collapse list")
			less_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			less_btn.pressed.connect(func() -> void:
				expanded_map[cid] = false
				_populate_nav_list(list_box, search, summary_lbl, state, on_pick_object)
			)
			it_vbox.add_child(less_btn)

	state["rendered_collections"] = rendered_names
	summary_lbl.text = "%d / %d Collections (A→Z) · %d Objects" % [
		shown_c, int(mf.get("collection_count", 0)), shown_items
	]
