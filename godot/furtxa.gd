extends "res://airuna.gd"
## Furtxa ("The Forge") — Hill Talei Crest Iron Works & Cyclopean Tower (settlements/furtxa/PLAN.md):
## Stages F1-F4: ~320 ironworkers/guards at px 1038, 1024 (~3,652 m), commanding cyclopean nuraghe,
## 4 crest wind-bloomery batteries, 2 burdinola forges, Tumak sandstone cliff-tomb approach,
## 4 KHAMLET mining/ranch hamlets, 2 charcoal/ore camps & 2 mounted Hill Talei hero stations.

const FURTXA_DECK_M := 2150.0


func _init() -> void:
	cloud_deck_m = FURTXA_DECK_M
	wx_cold = true


func _site_px() -> Vector2:
	return Vector2(1038.0, 1024.0)


func _site_pressure() -> float:
	return 1.02


func _site_data_dir() -> String:
	return "res://data/furtxa/"


func _site_laid_file() -> String:
	return "furtxa-laid.json"


func site_title() -> String:
	return "Furtxa — Hill Talei Crest Iron Works & Nuraghe"


func site_subtitle() -> String:
	return "Crest Bloomeries & Cyclopean Tower (+3,652 m) · Peak Iron Ore (180/255) & Tumak Tomb Spur"


func ht_host_config() -> Dictionary:
	return {
		"map_half": 800.0,
		"map_title": "FURTXA (+3,652 m) · CREST IRON WORKS & NURAGHE",
		"map_centre_label": "Forge Plaza",
		"map_h_lo": 3480.0,
		"map_h_span": 340.0,
	}


func _mount_ht_hero_stations() -> void:
	hero_stations = []
	var placements := [
		["htalei_burdinola_forge_station", Vector2(-12.0, 26.0), 0.30],
		["htalei_txalaparta_station", Vector2(16.0, -8.0), -0.45],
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
		{"label": "Morning panorama over Furtxa iron crest", "hour": 8.4, "eye": Vector3(-220.0, y0 + 115.0, 200.0), "target": Vector3(0.0, y0 + 4.0, 0.0)},
		{"label": "Cyclopean Nuraghe, Meri Shrine & Forge Plaza", "hour": 11.4, "eye": Vector3(24.0, y.call(24.0, 22.0) + 7.5, 22.0), "target": Vector3(-32.0, y.call(-32.0, -24.0) + 5.0, -24.0)},
		{"label": "Burdinola Forge & Txalaparta Hero Stations", "hour": 13.0, "eye": Vector3(2.0, y.call(2.0, 34.0) + 4.5, 34.0), "target": Vector3(-12.0, y.call(-12.0, 26.0) + 1.5, 26.0)},
	]
	var bl0 := _find_laid_rec("bloomeries", "fx.bloomery.0")
	if not bl0.is_empty():
		var bx := float(bl0["x"])
		var bz := float(bl0["z"])
		out.append({"label": "Windward Crest Iron Bloomery Battery", "hour": 15.2, "eye": Vector3(bx - 22.0, y.call(bx - 22.0, bz + 20.0) + 7.0, bz + 20.0), "target": Vector3(bx, y.call(bx, bz) + 2.0, bz)})
	var tomb := _find_laid_rec("tombs", "fx.tombs.tumak")
	if not tomb.is_empty():
		var tx := float(tomb["x"])
		var tz := float(tomb["z"])
		out.append({"label": "Tumak Approach Painted Sandstone Cliff Tombs", "hour": 16.2, "eye": Vector3(tx + 28.0, y.call(tx + 28.0, tz + 14.0) + 6.5, tz + 14.0), "target": Vector3(tx, y.call(tx, tz) + 2.5, tz)})
	var hamlets: Array = (town.get("laid") as Dictionary).get("hamlets", []) as Array if town != null else []
	if not hamlets.is_empty():
		var hs: Dictionary = (hamlets[0] as Dictionary).get("site", {}) as Dictionary
		var hx := float(hs.get("x", 0.0))
		var hz := float(hs.get("z", 0.0))
		out.append({"label": "Upland Iron-Mining Hamlet", "hour": 14.5, "eye": Vector3(hx - 34.0, y.call(hx - 34.0, hz + 28.0) + 13.0, hz + 28.0), "target": Vector3(hx, y.call(hx, hz) + 2.5, hz)})
	return out
