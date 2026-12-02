extends "res://guari.gd"
## Umapampa ("High-Puna Sanctuary, Jimjamite Quarter & Regional Astrology Center", settlements/umapampa/PLAN.md):
## Stages U1–U2: 4.5k puna sanctuary town at ~3,751 m (px 1104, 828), Guari Core + highland-adapted Jimjamite Quarter
## (Umapampa-Pēṭṭai), 13-stone lunar-aligned Megalith Sanctuary Ridge, Eighty-One Second Hearth, Foreign Factor Row,
## and SE Bright-Fair & Red-Pass Maidan. Extends guari.gd (sky, terrain shader, GuariPuna flora, landforms, llama fauna).

const UmMaterials := preload("res://umapampa/um_materials.gd")
const UmTown := preload("res://umapampa/um_town.gd")
const UmHost := preload("res://umapampa/um_host.gd")
const KMegalith := preload("res://krator/kmegalith.gd")

const UMAPAMPA_DECK_M := 2500.0
var _want_um_town := false
var festival_mode := "live"


func _init() -> void:
	cloud_deck_m = UMAPAMPA_DECK_M
	wx_cold = true


func _parse_cli_args() -> void:
	super._parse_cli_args()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--festival="):
			festival_mode = a.substr(11).strip_edges().to_lower()
	_want_um_town = build_town and FileAccess.file_exists(_site_data_dir() + _site_laid_file())
	build_town = false   # prevent GuariTown from loading in super._setup_world()


func _site_px() -> Vector2:
	return Vector2(1104.0, 828.0)


func _site_pressure() -> float:
	return 0.99


func _site_data_dir() -> String:
	return "res://data/umapampa/"


func _site_laid_file() -> String:
	return "umapampa-laid.json"


func site_title() -> String:
	return "Umapampa — High-Puna Sanctuary & Eastern Astrology Center"


func site_subtitle() -> String:
	return "T2 Hatun Puna (+3,751 m) · Guari Core, Umapampa-Pēṭṭai & Double Bright / Cinder-Split Sanctuary"


func _setup_world() -> void:
	super._setup_world()
	if not metrics.get("ground_loaded", false):
		return
	town = UmTown.new()
	metrics["town_loaded"] = false
	if _want_um_town and town.call("load_data", _site_data_dir() + _site_laid_file()):
		var t1 := Time.get_ticks_msec()
		var mats: Dictionary = UmMaterials.new().build(repo_root)
		set_meta("town_mats", mats)
		metrics["town_mats_ms"] = Time.get_ticks_msec() - t1
		town.call("build", town_root, mats, func(x: float, z: float) -> float: return height_at(x, z))
		town.call("build_streets", town_root, repo_root, ground)
		_register_outskirt_keepouts()
		set_festival_mode(festival_mode)
		metrics["town_loaded"] = true
		var ts: Dictionary = town.get("stats") as Dictionary
		for k3: String in ts.keys():
			stats["town_" + k3] = ts[k3]


func _setup_hud() -> void:
	host = UmHost.new()
	host.name = "UmHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


func _register_outskirt_keepouts() -> void:
	if town == null or ground == null:
		return
	var ko: Array = (ground.get_meta("keep_outs", []) as Array).duplicate()
	var laid: Dictionary = town.get("laid") as Dictionary
	for f_v: Variant in (laid.get("fixed", []) as Array):
		var f: Dictionary = f_v as Dictionary
		ko.append([float(f["x"]), float(f["z"]), float(f.get("hx", 8.0)) + 2.0, float(f.get("hz", 8.0)) + 2.0, float(f.get("yaw", 0.0))])
	for p_v: Variant in (laid.get("maidan", []) as Array):
		var p: Dictionary = p_v as Dictionary
		ko.append([float(p["x"]), float(p["z"]), 6.5, 5.5, float(p.get("yaw", 0.0))])
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v as Dictionary
		var tid := str(w.get("id", ""))
		if tid == "um.way.maidan_avenue" or tid == "um.way.sanctuary_climb":
			var pts: Array = w.get("pts", []) as Array
			var hw := float(w.get("w", 8.0)) * 0.55
			for i in range(1, pts.size()):
				var a := Vector2(float(pts[i - 1][0]), float(pts[i - 1][1]))
				var b := Vector2(float(pts[i][0]), float(pts[i][1]))
				var mid := (a + b) * 0.5
				var dvec := b - a
				ko.append([mid.x, mid.y, hw, dvec.length() * 0.5 + 2.0, atan2(dvec.x, dvec.y)])
	for c_v: Variant in (laid.get("cairns", []) as Array):
		var c: Dictionary = c_v as Dictionary
		ko.append([float(c["x"]), float(c["z"]), 4.0, 4.0, float(c.get("yaw", 0.0))])
	for cm_v: Variant in (laid.get("camps", []) as Array) + (laid.get("maidan_camps", []) as Array):
		var cm: Dictionary = cm_v as Dictionary
		var site: Dictionary = cm.get("site", {}) as Dictionary
		if site.has("x"):
			ko.append([float(site["x"]), float(site["z"]), 9.0, 9.0, 0.0])
		for t_v: Variant in (cm.get("records", []) as Array):
			var t: Dictionary = t_v as Dictionary
			ko.append([float(t["x"]), float(t["z"]), float(t.get("w", 6.0)) * 0.5 + 1.5, float(t.get("d", 5.0)) * 0.5 + 1.5, float(t.get("ry", 0.0))])
	ground.set_meta("keep_outs", ko)


func set_festival_mode(mode: String) -> float:
	festival_mode = mode.strip_edges().to_lower()
	var mats: Dictionary = get_meta("town_mats", {}) as Dictionary
	var phase := 0.65
	var ember_mult := 2.4
	if festival_mode == "double-bright":
		phase = 1.0
		ember_mult = 2.8
	elif festival_mode == "double-dark":
		phase = 0.0
		ember_mult = 0.15
	elif festival_mode == "rust-cinder":
		phase = 0.62
		ember_mult = 2.2
	else:
		phase = KMegalith.update_lunar_phase(mats, sky, "double")
		ember_mult = 2.4
	if festival_mode != "live":
		for k: String in ["mega_lunar_cyan", "mega_slit_lunar"]:
			if mats.has(k) and mats[k] is ShaderMaterial:
				(mats[k] as ShaderMaterial).set_shader_parameter("lunar_phase", phase)
	if mats.has("jj_ember_glow") and mats["jj_ember_glow"] is StandardMaterial3D:
		(mats["jj_ember_glow"] as StandardMaterial3D).emission_energy_multiplier = ember_mult
	var camp_on := festival_mode != "double-dark"
	var camp_pieces := 0
	if town != null and town.has_method("set_festival_camp_active"):
		camp_pieces = int(town.call("set_festival_camp_active", camp_on))
	metrics["festival_mode"] = festival_mode
	metrics["lunar_phase"] = phase
	metrics["maidan_camp_active"] = camp_on
	metrics["maidan_camp_pieces"] = camp_pieces
	return phase


func _process(dt: float) -> void:
	super._process(dt)
	if festival_mode == "live":
		KMegalith.update_lunar_phase(get_meta("town_mats", {}), sky, "double")


func _find_laid_rec(arr_key: String, rec_id: String) -> Dictionary:
	if town == null:
		return {}
	var laid: Dictionary = town.get("laid") as Dictionary
	for item: Variant in (laid.get(arr_key, []) as Array):
		if item is Dictionary and str((item as Dictionary).get("id", "")) == rec_id:
			return item as Dictionary
	return {}


func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	var y0: float = y.call(0.0, 0.0)
	var out: Array = [
		{"label": "Morning panorama over 4.5k Umapampa", "hour": 8.4, "eye": Vector3(-340.0, y0 + 185.0, 320.0), "target": Vector3(40.0, y0 + 6.0, -35.0)},
		{"label": "Central Plaza — Hatun Puna Hall & Eastern Almanac Press", "hour": 10.5, "eye": Vector3(-36.0, y0 + 9.0, 26.0), "target": Vector3(24.0, y0 + 5.0, -34.0)},
		{"label": "Jimjamite Quarter (Umapampa-Pēṭṭai) banded lime & copper cupolas", "hour": 14.2, "eye": Vector3(58.0, y.call(58.0, -38.0) + 3.4, -38.0), "target": Vector3(115.0, y.call(115.0, -95.0) + 6.0, -95.0)},
	]
	var hearth := _find_laid_rec("fixed", "um.hearth.eightyone")
	if not hearth.is_empty():
		var hx := float(hearth["x"])
		var hz := float(hearth["z"])
		var hy: float = y.call(hx, hz)
		out.append({"label": "Eighty-One Heresy Second Hearth courtyard", "hour": 15.6, "eye": Vector3(hx - 7.5, hy + 4.4, hz + 15.0), "target": Vector3(hx, hy + 2.0, hz + 1.5)})
	var mega := _find_laid_rec("megaliths", "um.megalith.lunar")
	if not mega.is_empty():
		var mx := float(mega["x"])
		var mz := float(mega["z"])
		var my: float = y.call(mx, mz)
		var vigil := _find_laid_rec("fixed", "um.vigil_hall")
		var vx := float(vigil.get("x", mx - 42.0))
		var vz := float(vigil.get("z", mz + 42.0))
		out.append({"label": "NE Sanctuary Ridge — Lunar Circle, Vigil Hall & Observatory", "hour": 16.0, "eye": Vector3(vx - 32.0, y.call(vx - 32.0, vz + 26.0) + 18.0, vz + 26.0), "target": Vector3(mx, my + 8.0, mz)})
		out.append({"label": "Lunar Megalith Circle glowing at twilight", "hour": 19.3, "eye": Vector3(mx - 42.0, y.call(mx - 42.0, mz + 34.0) + 9.0, mz + 34.0), "target": Vector3(mx, my + 7.5, mz)})
	var piers: Array = (town.get("laid") as Dictionary).get("maidan", []) as Array if town != null else []
	var mcamps: Array = (town.get("laid") as Dictionary).get("maidan_camps", []) as Array if town != null else []
	if not piers.is_empty():
		var p0: Dictionary = piers[0]
		var px0 := float(p0["x"])
		var pz0 := float(p0["z"])
		out.append({"label": "SE Bright-Fair & Red-Pass Maidan piers", "hour": 11.8, "eye": Vector3(px0 - 28.0, y.call(px0 - 28.0, pz0 - 22.0) + 6.5, pz0 - 22.0), "target": Vector3(px0 + 18.0, y.call(px0 + 18.0, pz0 + 14.0) + 2.0, pz0 + 14.0)})
	if not mcamps.is_empty():
		var mcs: Dictionary = (mcamps[0] as Dictionary).get("site", {}) as Dictionary
		var mcx := float(mcs.get("x", 0.0))
		var mcz := float(mcs.get("z", 0.0))
		out.append({"label": "SE Maidan Festival Pilgrim Camp", "hour": 12.2, "eye": Vector3(mcx - 28.0, y.call(mcx - 28.0, mcz - 24.0) + 10.5, mcz - 24.0), "target": Vector3(mcx, y.call(mcx, mcz) + 2.0, mcz)})
	var cairns: Array = (town.get("laid") as Dictionary).get("cairns", []) as Array if town != null else []
	var hamlets: Array = (town.get("laid") as Dictionary).get("hamlets", []) as Array if town != null else []
	if not cairns.is_empty() and not hamlets.is_empty():
		var c0: Dictionary = cairns[0]
		var cx := float(c0["x"])
		var cz := float(c0["z"])
		var h0: Dictionary = hamlets[0]
		var hs: Dictionary = h0.get("site", {}) as Dictionary
		var hmx := float(hs.get("x", cx - 18.0))
		var hmz := float(hs.get("z", cz - 18.0))
		out.append({"label": "Apu Pasture Boundary Cairn", "hour": 15.0, "eye": Vector3(cx + 9.0, y.call(cx + 9.0, cz + 11.0) + 3.2, cz + 11.0), "target": Vector3(cx, y.call(cx, cz) + 2.4, cz)})
		out.append({"label": "Outlying Guari Puna Hamlet", "hour": 10.2, "eye": Vector3(hmx - 42.0, y.call(hmx - 42.0, hmz + 34.0) + 18.0, hmz + 34.0), "target": Vector3(hmx, y.call(hmx, hmz) + 3.0, hmz)})
	var camps: Array = (town.get("laid") as Dictionary).get("camps", []) as Array if town != null else []
	if not camps.is_empty():
		var cm0: Dictionary = camps[0]
		var cs: Dictionary = cm0.get("site", {}) as Dictionary
		var cmx := float(cs.get("x", 0.0))
		var cmz := float(cs.get("z", 0.0))
		out.append({"label": "Seasonal Wormwick & Shearing Puna Camp", "hour": 16.5, "eye": Vector3(cmx + 26.0, y.call(cmx + 26.0, cmz + 24.0) + 9.5, cmz + 24.0), "target": Vector3(cmx, y.call(cmx, cmz) + 2.0, cmz)})
	return out
