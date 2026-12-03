extends "res://guari.gd"
## Qoripata ("Silver-Smelters' Town & Izani Tollhouse", settlements/qoripata/PLAN.md):
## Stages Q1-Q3: 2.1k Guari southern bench seat at ~3,408 m (px 1097, 919), Apu's Sweat Silver Huaca,
## Assay & Silversmith Guildhalls, 4 downwind Blowpipe Smelter Yards, 2 Mine Adits, South Izani Tollhouse,
## 16 qollqas, 6 outlying hamlets, 4 seasonal charcoal/prospector camps, and Guari llama fauna + Hero Stations.

const QpMaterials := preload("res://qoripata/qp_materials.gd")
const QpTown := preload("res://qoripata/qp_town.gd")
const QpHost := preload("res://qoripata/qp_host.gd")

const QORIPATA_DECK_M := 2350.0
var _want_qp_town := false


func _init() -> void:
	cloud_deck_m = QORIPATA_DECK_M
	wx_cold = true


func _parse_cli_args() -> void:
	super._parse_cli_args()
	_want_qp_town = build_town and FileAccess.file_exists(_site_data_dir() + _site_laid_file())
	build_town = false   # prevent GuariTown from loading in super._setup_world()


func _site_px() -> Vector2:
	return Vector2(1097.0, 919.0)


func _site_pressure() -> float:
	return 1.05


func _site_data_dir() -> String:
	return "res://data/qoripata/"


func _site_laid_file() -> String:
	return "qoripata-laid.json"


func site_title() -> String:
	return "Qoripata — Silver-Smelters' Town & Izani Tollhouse"


func site_subtitle() -> String:
	return "Qollana Guari (+3,408 m) · Silver Huaca, Blowpipe Smelters & Izani Highway Tollhouse"


func _setup_world() -> void:
	super._setup_world()
	if not metrics.get("ground_loaded", false):
		return
	town = QpTown.new()
	metrics["town_loaded"] = false
	if _want_qp_town and town.call("load_data", _site_data_dir() + _site_laid_file()):
		var t1 := Time.get_ticks_msec()
		var mats: Dictionary = QpMaterials.new().build(repo_root)
		set_meta("town_mats", mats)
		metrics["town_mats_ms"] = Time.get_ticks_msec() - t1
		town.call("build", town_root, mats, func(x: float, z: float) -> float: return height_at(x, z))
		town.call("build_streets", town_root, repo_root, ground)
		hero_stations = KratorHeroStationRig.place_world_stations(town_root, "guari", Callable(self, "height_at"))
		metrics["hero_stations"] = hero_stations.size()
		_register_outskirt_keepouts()
		metrics["town_loaded"] = true
		var ts: Dictionary = town.get("stats") as Dictionary
		for k3: String in ts.keys():
			stats["town_" + k3] = ts[k3]


func _setup_hud() -> void:
	host = QpHost.new()
	host.name = "QpHost"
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
	for cm_v: Variant in (laid.get("camps", []) as Array):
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
		{"label": "Morning panorama over Qoripata silver basin", "hour": 8.4, "eye": Vector3(-260.0, y0 + 145.0, 250.0), "target": Vector3(0.0, y0 + 5.0, 0.0)},
		{"label": "Silver Plaza — Apu Sweat Huaca & Blowpipe Station", "hour": 11.2, "eye": Vector3(24.0, y.call(24.0, 26.0) + 6.5, 26.0), "target": Vector3(-36.0, y.call(-36.0, 2.0) + 4.0, 2.0)},
	]
	var sm0 := _find_laid_rec("fixed", "qp.smelter.0")
	if not sm0.is_empty():
		var sx := float(sm0["x"])
		var sz := float(sm0["z"])
		out.append({"label": "Downwind Blowpipe Smelters Quarter", "hour": 16.5, "eye": Vector3(sx - 24.0, y.call(sx - 24.0, sz + 22.0) + 7.5, sz + 22.0), "target": Vector3(sx, y.call(sx, sz) + 2.2, sz)})
	var toll := _find_laid_rec("fixed", "qp.tollhouse.izani")
	if not toll.is_empty():
		var tx := float(toll["x"])
		var tz := float(toll["z"])
		out.append({"label": "South Izani Highway Tollhouse", "hour": 14.0, "eye": Vector3(tx - 24.0, y.call(tx - 24.0, tz + 26.0) + 6.0, tz + 26.0), "target": Vector3(tx, y.call(tx, tz) + 2.5, tz)})
	var ad0 := _find_laid_rec("fixed", "qp.adit.0")
	if not ad0.is_empty():
		var ax := float(ad0["x"])
		var az := float(ad0["z"])
		out.append({"label": "Rock-Cut Silver Mine Adit", "hour": 10.6, "eye": Vector3(ax + 18.0, y.call(ax + 18.0, az + 20.0) + 5.5, az + 20.0), "target": Vector3(ax, y.call(ax, az) + 2.0, az)})
	var hamlets: Array = (town.get("laid") as Dictionary).get("hamlets", []) as Array if town != null else []
	if not hamlets.is_empty():
		var hs: Dictionary = (hamlets[0] as Dictionary).get("site", {}) as Dictionary
		var hx := float(hs.get("x", 0.0))
		var hz := float(hs.get("z", 0.0))
		out.append({"label": "Outlying Guari Silver-Road Hamlet", "hour": 15.2, "eye": Vector3(hx - 38.0, y.call(hx - 38.0, hz + 32.0) + 15.0, hz + 32.0), "target": Vector3(hx, y.call(hx, hz) + 2.5, hz)})
	var camps: Array = (town.get("laid") as Dictionary).get("camps", []) as Array if town != null else []
	if not camps.is_empty():
		var cs: Dictionary = (camps[0] as Dictionary).get("site", {}) as Dictionary
		var cx := float(cs.get("x", 0.0))
		var cz := float(cs.get("z", 0.0))
		out.append({"label": "Seasonal Charcoal and Prospector Puna Camp", "hour": 17.0, "eye": Vector3(cx + 24.0, y.call(cx + 24.0, cz + 22.0) + 8.5, cz + 22.0), "target": Vector3(cx, y.call(cx, cz) + 1.8, cz)})
	return out
