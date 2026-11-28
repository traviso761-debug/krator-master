# Shared Catalog, Readiness Check, Scene Router & Alphabetical Navigation Menu Builder for the 15-Biome Godot Testbed
# (`godot/krator/biome_testbed_nav.gd`).
# Used by both `res://gallery.tscn` (Gallery header "Biomes Testbed (15)" nav menu) and `res://biome_testbed.tscn` (`B` drawer).
extends RefCounted

const MANIFEST_PATH := "res://data/biome-testbed/manifest.json"
const SCENE_PATH := "res://biome_testbed.tscn"

static var pending_biome_id := ""
static var pending_station_id := ""


static func load_manifest() -> Dictionary:
	var raw: Variant = KData.read_json(MANIFEST_PATH)
	if not (raw is Dictionary):
		return {"biomes": [], "biome_count": 0, "station_count": 0}
	var doc: Dictionary = (raw as Dictionary).duplicate(true)
	var b_arr: Array = doc.get("biomes", []) if doc.get("biomes") is Array else []

	# Strictly enforce alphabetical order: Biome Name (A -> Z), then Stations underneath each biome (A -> Z)
	b_arr.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var an := str(a.get("name", "")).to_lower()
		var bn := str(b.get("name", "")).to_lower()
		return an < bn if an != bn else str(a.get("name", "")) < str(b.get("name", ""))
	)

	var total_st := 0
	var ready_st := 0
	for b_v: Variant in b_arr:
		if not (b_v is Dictionary):
			continue
		var b: Dictionary = b_v
		var st_arr: Array = b.get("stations", []) if b.get("stations") is Array else []
		st_arr.sort_custom(func(sa: Dictionary, sb: Dictionary) -> bool:
			var san := str(sa.get("name", "")).to_lower()
			var sbn := str(sb.get("name", "")).to_lower()
			return san < sbn if san != sbn else str(sa.get("name", "")) < str(sb.get("name", ""))
		)
		var b_ready := not st_arr.is_empty()
		for st_v: Variant in st_arr:
			if not (st_v is Dictionary):
				continue
			var st: Dictionary = st_v
			var wp := str(st.get("world_path", ""))
			var ok := wp != "" and FileAccess.file_exists(wp) and not KratorGalleryNav.is_lfs_pointer(wp)
			st["ready"] = ok
			total_st += 1
			if ok:
				ready_st += 1
			else:
				b_ready = false
		b["ready"] = b_ready
		b["stations"] = st_arr

	doc["biomes"] = b_arr
	doc["biome_count"] = b_arr.size()
	doc["station_count"] = total_st
	doc["ready_station_count"] = ready_st
	return doc


static func open_station(tree: SceneTree, biome_id: String, station_id: String = "") -> int:
	if tree == null or not FileAccess.file_exists(SCENE_PATH):
		return ERR_CANT_OPEN
	pending_biome_id = biome_id
	pending_station_id = station_id
	KratorGalleryNav.opened_from_gallery = true
	KratorGalleryNav.pending_entry = {
		"id": "biome:testbed",
		"name": "Biome Testbed",
		"scene": SCENE_PATH,
		"biome_id": biome_id,
		"station_id": station_id,
	}
	return tree.change_scene_to_file(SCENE_PATH)


static func _stand_badge_text(stand_mode: String, grass_dens: float, landform: String) -> String:
	var s_lbl := "Climax Canopy" if stand_mode == "climax" else ("Open Multi-Age" if stand_mode == "open" else ("Margin Pioneer" if stand_mode == "sparse_margin" else "Treeless"))
	var g_lbl := "Lush Grass" if grass_dens >= 0.65 else ("Patchy Sward" if grass_dens >= 0.20 else ("Sparse Seep" if grass_dens > 0.01 else "No Grass"))
	return "%s · %s · %s" % [s_lbl, g_lbl, landform.replace("_", " ").capitalize()]


static func build_nav_drawer(
		title_text: String,
		on_pick_station: Callable,
		on_close: Callable,
		show_open_default_btn: bool = false,
		on_open_default: Callable = Callable()) -> Dictionary:
	var panel := PanelContainer.new()
	panel.name = "BiomeTestbedNavMenu"
	panel.visible = false
	panel.custom_minimum_size = Vector2(760, 620)
	panel.add_theme_stylebox_override("panel", KratorHostUI._box_style(
		Color(0.078, 0.068, 0.051, 0.98), Color(0.82, 0.62, 0.26, 0.96), 8, 14, 12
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
	ttl.add_theme_color_override("font_color", Color(0.95, 0.83, 0.52))
	hdr.add_child(ttl)

	if show_open_default_btn and on_open_default.is_valid():
		var b_go := KratorHostUI._make_btn("Open Testbed Scene  →", "Launch the 3D walkable Biome Testbed at the first ready biome")
		b_go.add_theme_color_override("font_color", Color(1.0, 0.92, 0.60))
		b_go.pressed.connect(func() -> void: on_open_default.call())
		hdr.add_child(b_go)

	var b_cls := KratorHostUI._make_btn("Close (B / Esc)", "Close Biomes & Stations navigation menu")
	b_cls.pressed.connect(func() -> void:
		if on_close.is_valid():
			on_close.call()
		else:
			panel.visible = false
	)
	hdr.add_child(b_cls)

	var sub := Label.new()
	sub.text = "Organized alphabetically A → Z by Biome Name, with each biome's walkable 3D stations underneath it."
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", Color(0.72, 0.65, 0.52))
	vbox.add_child(sub)

	# Search & summary bar
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 8)
	vbox.add_child(srow)

	var search := LineEdit.new()
	search.name = "BiomeNavSearch"
	search.placeholder_text = "Filter biomes or stations (e.g. Xanadu, Copper Glacier, Stalker, Climax, Oasis)…"
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.clear_button_enabled = true
	srow.add_child(search)

	var summary_lbl := Label.new()
	summary_lbl.add_theme_font_size_override("font_size", 12)
	summary_lbl.add_theme_color_override("font_color", Color(0.90, 0.84, 0.70))
	srow.add_child(summary_lbl)

	# Scrollable Biome -> Stations Hierarchy
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)

	var list_box := VBoxContainer.new()
	list_box.name = "BiomeListContainer"
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 10)
	scroll.add_child(list_box)

	var state := {
		"active_biome": "",
		"active_station": "",
		"manifest": load_manifest(),
		"rendered_biomes": PackedStringArray(),
	}

	var refresh_fn := func(active_b: String = "", active_s: String = "") -> void:
		if active_b != "":
			state["active_biome"] = active_b
		if active_s != "":
			state["active_station"] = active_s
		var cur_b := str(state["active_biome"])
		var cur_s := str(state["active_station"])
		var mf: Dictionary = load_manifest()
		state["manifest"] = mf

		for ch: Node in list_box.get_children():
			list_box.remove_child(ch)
			ch.queue_free()

		var q := search.text.strip_edges().to_lower()
		var biomes: Array = mf.get("biomes", [])
		var shown_b := 0
		var shown_s := 0
		var rendered_names := PackedStringArray()

		for b_v: Variant in biomes:
			if not (b_v is Dictionary):
				continue
			var b: Dictionary = b_v
			var bid := str(b.get("id", ""))
			var bname := str(b.get("name", bid))
			var bsrc := str(b.get("source", ""))
			var bnote := str(b.get("region_note", ""))
			var def_sid := str(b.get("default_station", ""))
			var stations: Array = b.get("stations", [])

			var b_hay := (bname + " " + bid + " " + bsrc + " " + bnote).to_lower()
			var b_match := q == "" or b_hay.contains(q)
			var matching_stations: Array = []
			for st_v: Variant in stations:
				if not (st_v is Dictionary):
					continue
				var st: Dictionary = st_v
				if b_match:
					matching_stations.append(st)
				else:
					var s_hay := "%s %s %s %s %s" % [
						str(st.get("name", "")), str(st.get("id", "")),
						str(st.get("summary", "")), str(st.get("stand_mode", "")), str(st.get("landform", ""))
					]
					if s_hay.to_lower().contains(q):
						matching_stations.append(st)

			if matching_stations.is_empty():
				continue

			shown_b += 1
			rendered_names.append(bname)
			var is_cur_biome := (bid == cur_b)

			var b_card := PanelContainer.new()
			b_card.name = "BiomeGroup_" + bid
			b_card.add_theme_stylebox_override("panel", KratorHostUI._box_style(
				Color(0.135, 0.114, 0.082, 0.96) if is_cur_biome else Color(0.105, 0.092, 0.068, 0.94),
				Color(0.92, 0.74, 0.32, 0.98) if is_cur_biome else Color(0.40, 0.29, 0.19, 0.85),
				6, 10, 8
			))
			list_box.add_child(b_card)

			var b_col := VBoxContainer.new()
			b_col.add_theme_constant_override("separation", 5)
			b_card.add_child(b_col)

			# Biome Header Row (Alphabetical Biome Title + Source Slug + Default Jump)
			var bh_row := HBoxContainer.new()
			bh_row.add_theme_constant_override("separation", 8)
			b_col.add_child(bh_row)

			var b_lbl := Label.new()
			b_lbl.text = bname
			b_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b_lbl.add_theme_font_size_override("font_size", 15)
			b_lbl.add_theme_color_override("font_color", Color(0.98, 0.88, 0.56) if is_cur_biome else Color(0.93, 0.83, 0.54))
			bh_row.add_child(b_lbl)

			var src_lbl := Label.new()
			src_lbl.text = "%s · %d stations" % [bsrc, matching_stations.size()]
			src_lbl.add_theme_font_size_override("font_size", 11)
			src_lbl.add_theme_color_override("font_color", Color(0.68, 0.61, 0.48))
			bh_row.add_child(src_lbl)

			var target_def := def_sid if def_sid != "" else (str(matching_stations[0].get("id", "")) if not matching_stations.is_empty() else "")
			var b_open := KratorHostUI._make_btn("Enter Biome →", "Open %s default hero station" % bname)
			b_open.pressed.connect(func() -> void:
				on_pick_station.call(bid, target_def)
			)
			bh_row.add_child(b_open)

			if bnote != "":
				var n_lbl := Label.new()
				n_lbl.text = bnote
				n_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				n_lbl.add_theme_font_size_override("font_size", 11)
				n_lbl.add_theme_color_override("font_color", Color(0.74, 0.68, 0.56))
				b_col.add_child(n_lbl)

			# Indented Stations List Underneath Biome
			var indent := MarginContainer.new()
			indent.add_theme_constant_override("margin_left", 18)
			indent.add_theme_constant_override("margin_top", 2)
			b_col.add_child(indent)

			var st_vbox := VBoxContainer.new()
			st_vbox.name = "StationsList_" + bid
			st_vbox.add_theme_constant_override("separation", 4)
			indent.add_child(st_vbox)

			for st_d_v: Variant in matching_stations:
				var st_d: Dictionary = st_d_v
				var sid := str(st_d.get("id", ""))
				var sname := str(st_d.get("name", sid))
				var ssum := str(st_d.get("summary", ""))
				var sready := bool(st_d.get("ready", false))
				var is_active_st := is_cur_biome and (sid == cur_s)
				shown_s += 1

				var st_row := HBoxContainer.new()
				st_row.add_theme_constant_override("separation", 8)
				st_vbox.add_child(st_row)

				var prefix := "▸ " if is_active_st else "• "
				var def_tag := "  ★" if sid == def_sid else ""
				var st_btn := KratorHostUI._make_btn(prefix + sname + def_tag, ssum)
				st_btn.custom_minimum_size = Vector2(290, 0)
				st_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
				st_btn.disabled = not sready
				if is_active_st:
					st_btn.add_theme_color_override("font_color", Color(1.0, 0.96, 0.80))
					st_btn.add_theme_stylebox_override("normal", KratorHostUI._box_style(
						Color(0.52, 0.38, 0.12, 0.96), Color(0.95, 0.80, 0.38, 1.0), 4, 8, 4
					))
				st_btn.pressed.connect(func() -> void:
					on_pick_station.call(bid, sid)
				)
				st_row.add_child(st_btn)

				var badge_txt := _stand_badge_text(
					str(st_d.get("stand_mode", "open")),
					float(st_d.get("grass_density", 0.5)),
					str(st_d.get("landform", "tor"))
				)
				var meta_lbl := Label.new()
				meta_lbl.text = badge_txt if sready else "[Export pending]"
				meta_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				meta_lbl.clip_text = true
				meta_lbl.add_theme_font_size_override("font_size", 11)
				meta_lbl.add_theme_color_override("font_color", Color(0.68, 0.78, 0.62) if sready else Color(0.85, 0.55, 0.40))
				st_row.add_child(meta_lbl)

		state["rendered_biomes"] = rendered_names
		summary_lbl.text = "%d / %d Biomes (A→Z) · %d Stations" % [shown_b, biomes.size(), shown_s]

	search.text_changed.connect(func(_t: String) -> void:
		refresh_fn.call(str(state["active_biome"]), str(state["active_station"]))
	)
	refresh_fn.call("", "")

	return {
		"panel": panel,
		"search": search,
		"list_box": list_box,
		"refresh": refresh_fn,
		"state": state,
	}
