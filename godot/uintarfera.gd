extends "res://airuna.gd"
## Uintarfera — Hill Talei Lee-Valley Winter Fair Market Village (settlements/uintarfera/PLAN.md):
## Stages Uf1-Uf4: ~310 villagers at px 1080, 1052 (~2,651 m BSk), Council Hall, Meri Shrine,
## Lee Forge, ruined Nuraghe knoll, 8 stockyard folds, 5 stores, 5 hamlets, 2 winter camps,
## 2 toggleable Winter Fair tent camps ([Shift+F] / --fair=1), and 2 mounted hero stations.

const UINTARFERA_DECK_M := 1750.0
var fair_active := false


func _init() -> void:
	cloud_deck_m = UINTARFERA_DECK_M
	wx_cold = false


func _parse_cli_args() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a == "--fair=1" or a == "--fair=true" or a == "--fair":
			fair_active = true
		elif a == "--fair=0" or a == "--fair=false":
			fair_active = false
	super._parse_cli_args()


func _site_px() -> Vector2:
	return Vector2(1080.0, 1052.0)


func _site_pressure() -> float:
	return 1.15


func _site_data_dir() -> String:
	return "res://data/uintarfera/"


func _site_laid_file() -> String:
	return "uintarfera-laid.json"


func site_title() -> String:
	return "Uintarfera — Hill Talei Winter Fair Valley"


func site_subtitle() -> String:
	return "Winter Meeting Ground (+2,651 m BSk) · Lee-Valley Stockyards & Fair Tents ([Shift+F])"


func ht_host_config() -> Dictionary:
	return {
		"map_half": 850.0,
		"map_title": "UINTARFERA (+2,651 m) · LEE VALLEY & WINTER FAIR",
		"map_centre_label": "Winter Fair Plaza",
		"map_h_lo": 2480.0,
		"map_h_span": 320.0,
		"fair_button": "Winter Fair",
	}


func _setup_world() -> void:
	super._setup_world()
	if metrics.get("town_loaded", false):
		set_fair_active(fair_active)


func _mount_ht_hero_stations() -> void:
	hero_stations = []
	var placements := [
		["htalei_burdinola_forge_station", Vector2(20.0, 14.0), -0.40],
		["htalei_txalaparta_station", Vector2(-18.0, -10.0), 0.35],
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
		{"label": "Morning panorama over Uintarfera lee valley", "hour": 8.4, "eye": Vector3(-230.0, y0 + 115.0, 210.0), "target": Vector3(0.0, y0 + 4.0, 0.0)},
		{"label": "Council Hall, Ruined Nuraghe & Winter Fair Plaza", "hour": 11.4, "eye": Vector3(26.0, y.call(26.0, 24.0) + 7.5, 24.0), "target": Vector3(-16.0, y.call(-16.0, -34.0) + 3.5, -34.0)},
	]
	var fcamps: Array = (town.get("laid") as Dictionary).get("fair_camps", []) as Array if town != null else []
	if not fcamps.is_empty():
		var fs: Dictionary = (fcamps[0] as Dictionary).get("site", {}) as Dictionary
		var fx := float(fs.get("x", 168.0))
		var fz := float(fs.get("z", -24.0))
		out.append({"label": "Winter Flock Fair Tent Ring & Stockyards", "hour": 15.8, "eye": Vector3(fx - 26.0, y.call(fx - 26.0, fz + 24.0) + 8.5, fz + 24.0), "target": Vector3(fx, y.call(fx, fz) + 2.0, fz)})
	var hamlets: Array = (town.get("laid") as Dictionary).get("hamlets", []) as Array if town != null else []
	if not hamlets.is_empty():
		var hs: Dictionary = (hamlets[0] as Dictionary).get("site", {}) as Dictionary
		var hx := float(hs.get("x", 0.0))
		var hz := float(hs.get("z", 0.0))
		out.append({"label": "Lee-Steppe Pastoral Hamlet", "hour": 14.5, "eye": Vector3(hx - 34.0, y.call(hx - 34.0, hz + 28.0) + 13.0, hz + 28.0), "target": Vector3(hx, y.call(hx, hz) + 2.5, hz)})
	return out
