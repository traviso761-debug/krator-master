extends "res://guari.gd"
## Chakipunku ("Chaki Punku — Eastern Lee-Slope Oasis & Dasri Salt Fair Gate", settlements/chakipunku/PLAN.md):
## Stages C1-C3: ~1.3k Guari T4 eastern oasis town at ~2,376 m (px 1170, 867), Salt Huaca, Chaki Punku Bench,
## Salt & Wool Weigh-House, East-Gate Dasri Caravan Serai, 4 Saltpeter Nitre Yards, 12 qollqas,
## contact spring-house/canal/terraces, 9 hamlets, 2 saltpeter/gum camps, 2 toggleable Dasri Salt-Fair camps,
## and 3 mounted Hero Stations. Extends guari.gd.

const CkMaterials := preload("res://chakipunku/ck_materials.gd")
const CkTown := preload("res://chakipunku/ck_town.gd")
const CkHost := preload("res://chakipunku/ck_host.gd")

const CHAKIPUNKU_DECK_M := 1500.0
var _want_ck_town := false
var fair_active := false


func _init() -> void:
	cloud_deck_m = CHAKIPUNKU_DECK_M
	wx_cold = false


func _parse_cli_args() -> void:
	super._parse_cli_args()
	for a: String in OS.get_cmdline_user_args():
		if a == "--fair=1" or a == "--fair=true" or a == "--fair":
			fair_active = true
		elif a == "--fair=0" or a == "--fair=false":
			fair_active = false
	_want_ck_town = build_town and FileAccess.file_exists(_site_data_dir() + _site_laid_file())
	build_town = false   # prevent GuariTown from loading in super._setup_world()


func _site_px() -> Vector2:
	return Vector2(1170.0, 867.0)


func _site_pressure() -> float:
	return 1.12


func _site_data_dir() -> String:
	return "res://data/chakipunku/"


func _site_laid_file() -> String:
	return "chakipunku-laid.json"


func _settlement_polity_id() -> String:
	return "guari"


func site_title() -> String:
	return "Chakipunku — Eastern Lee-Slope Oasis & Dasri Salt-Fair Gate"


func site_subtitle() -> String:
	return "T4 Chaki Punku (+2,376 m) · Salt-Fair Plaza, Dasri Caravan Serai & Nitre Yards ([Shift+F] Fair Camps)"


func _setup_world() -> void:
	super._setup_world()
	if not metrics.get("ground_loaded", false):
		return
	town = CkTown.new()
	metrics["town_loaded"] = false
	if _want_ck_town and town.call("load_data", _site_data_dir() + _site_laid_file()):
		var t1 := Time.get_ticks_msec()
		var mats: Dictionary = CkMaterials.new().build(repo_root)
		set_meta("town_mats", mats)
		metrics["town_mats_ms"] = Time.get_ticks_msec() - t1
		town.call("build", town_root, mats, func(x: float, z: float) -> float: return height_at(x, z))
		town.call("build_streets", town_root, repo_root, ground)
		_mount_chakipunku_hero_stations()
		_register_outskirt_keepouts()
		set_fair_active(fair_active)
		metrics["town_loaded"] = true
		var ts: Dictionary = town.get("stats") as Dictionary
		for k3: String in ts.keys():
			stats["town_" + k3] = ts[k3]


func _mount_chakipunku_hero_stations() -> void:
	hero_stations = []
	var serai := _find_laid_rec("fixed", "ck.serai.dasri")
	var ny0 := _find_laid_rec("fixed", "ck.nitre.0")
	var placements := [
		["dasri_copper_mezcal_alembic_rig", Vector2(float(serai.get("x", 146.0)) + 2.5, float(serai.get("z", 6.0)) + 4.5), 0.35],
		["dasri_saqiya_salt_rake_rig", Vector2(float(ny0.get("x", 165.0)) - 2.0, float(ny0.get("z", -135.0)) + 3.2), -0.45],
		["guari_backstrap_loom_station", Vector2(22.0, -14.0), PI * 0.85],
	]
	for p_v: Variant in placements:
		var arr: Array = p_v as Array
		var sid := str(arr[0])
		var pos2 := arr[1] as Vector2
		var yaw := float(arr[2])
		var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(pos2.x, height_at(pos2.x, pos2.y), pos2.y))
		var rig: Node3D = KratorHeroStationRig.make(sid, xf)
		if rig != null:
			town_root.add_child(rig)
			hero_stations.append(rig)
	metrics["hero_stations"] = hero_stations.size()


func _setup_hud() -> void:
	host = CkHost.new()
	host.name = "CkHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


func set_fair_active(active: bool) -> int:
	fair_active = active
	var pieces := 0
	if town != null and town.has_method("set_fair_active"):
		pieces = int(town.call("set_fair_active", active))
	metrics["fair_active"] = fair_active
	metrics["fair_camp_pieces"] = pieces
	return pieces


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		var kev := ev as InputEventKey
		if kev.keycode == KEY_F and kev.shift_pressed:
			set_fair_active(not fair_active)
			get_viewport().set_input_as_handled()
			return
	super._unhandled_input(ev)


func _register_outskirt_keepouts() -> void:
	if town == null or ground == null:
		return
	var ko: Array = (ground.get_meta("keep_outs", []) as Array).duplicate()
	var laid: Dictionary = town.get("laid") as Dictionary
	for f_v: Variant in (laid.get("fixed", []) as Array):
		var f: Dictionary = f_v as Dictionary
		ko.append([float(f["x"]), float(f["z"]), float(f.get("hx", 8.0)) + 2.0, float(f.get("hz", 8.0)) + 2.0, float(f.get("yaw", 0.0))])
	for cm_v: Variant in (laid.get("camps", []) as Array) + (laid.get("fair_camps", []) as Array):
		var cm: Dictionary = cm_v as Dictionary
		var site: Dictionary = cm.get("site", {}) as Dictionary
		if site.has("x"):
			ko.append([float(site["x"]), float(site["z"]), 9.0, 9.0, 0.0])
		for t_v: Variant in (cm.get("records", []) as Array):
			var t: Dictionary = t_v as Dictionary
			ko.append([float(t["x"]), float(t["z"]), float(t.get("w", 6.0)) * 0.5 + 1.5, float(t.get("d", 5.0)) * 0.5 + 1.5, float(t.get("ry", 0.0))])
	ground.set_meta("keep_outs", ko)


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
		{"label": "Morning panorama over Chakipunku oasis basin", "hour": 8.4, "eye": Vector3(-240.0, y0 + 130.0, 220.0), "target": Vector3(20.0, y0 + 4.0, 0.0)},
		{"label": "Salt-Fair Plaza — Salt Huaca & Bench Hall", "hour": 11.2, "eye": Vector3(26.0, y.call(26.0, 24.0) + 6.5, 24.0), "target": Vector3(-32.0, y.call(-32.0, 0.0) + 4.0, 0.0)},
	]
	var serai := _find_laid_rec("fixed", "ck.serai.dasri")
	if not serai.is_empty():
		var sx := float(serai["x"])
		var sz := float(serai["z"])
		out.append({"label": "East-Gate Dasri Caravan Serai & Salt Stacks", "hour": 15.8, "eye": Vector3(sx - 28.0, y.call(sx - 28.0, sz + 26.0) + 8.5, sz + 26.0), "target": Vector3(sx, y.call(sx, sz) + 2.5, sz)})
	var ny0 := _find_laid_rec("fixed", "ck.nitre.0")
	if not ny0.is_empty():
		var nx := float(ny0["x"])
		var nz := float(ny0["z"])
		out.append({"label": "Saltpeter Nitre-Evaporator Yard & Brine Saqiya", "hour": 13.8, "eye": Vector3(nx - 22.0, y.call(nx - 22.0, nz + 22.0) + 7.5, nz + 22.0), "target": Vector3(nx, y.call(nx, nz) + 2.0, nz)})
	var fcamps: Array = (town.get("laid") as Dictionary).get("fair_camps", []) as Array if town != null else []
	if not fcamps.is_empty():
		var fs: Dictionary = (fcamps[0] as Dictionary).get("site", {}) as Dictionary
		var fx := float(fs.get("x", 220.0))
		var fz := float(fs.get("z", -36.0))
		out.append({"label": "Autumn Dasri Salt-Fair Pavilion Maidan", "hour": 16.6, "eye": Vector3(fx - 26.0, y.call(fx - 26.0, fz + 24.0) + 8.0, fz + 24.0), "target": Vector3(fx, y.call(fx, fz) + 2.0, fz)})
	var hamlets: Array = (town.get("laid") as Dictionary).get("hamlets", []) as Array if town != null else []
	if not hamlets.is_empty():
		var hs: Dictionary = (hamlets[0] as Dictionary).get("site", {}) as Dictionary
		var hx := float(hs.get("x", 0.0))
		var hz := float(hs.get("z", 0.0))
		out.append({"label": "Outlying Lee-Slope Oasis Hamlet", "hour": 14.5, "eye": Vector3(hx - 36.0, y.call(hx - 36.0, hz + 30.0) + 14.0, hz + 30.0), "target": Vector3(hx, y.call(hx, hz) + 2.5, hz)})
	return out
