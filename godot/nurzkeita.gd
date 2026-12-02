extends "res://airuna.gd"
## Nurzkeita — Hill Talei Wet North-Gate Pass & Tally Crossing (settlements/nurzkeita/PLAN.md):
## Stages N1-N4: ~310 dwellers at px 1084, 954 (~2,532 m Cfa), twin pass gatehouses
## (Talia NW & Guari NNE), Tally Council Hall, Burdinola Forge, 6 stores, 4 mule folds,
## 4 pass hamlets, 2 mule-drover camps, and 2 mounted hero stations.

const NURZKEITA_DECK_M := 1750.0


func _init() -> void:
	cloud_deck_m = NURZKEITA_DECK_M
	wx_cold = false


func _site_px() -> Vector2:
	return Vector2(1084.0, 954.0)


func _site_pressure() -> float:
	return 1.16


func _site_data_dir() -> String:
	return "res://data/nurzkeita/"


func _site_laid_file() -> String:
	return "nurzkeita-laid.json"


func site_title() -> String:
	return "Nurzkeita — Hill Talei North-Gate Pass"


func site_subtitle() -> String:
	return "North Gate Market (+2,532 m Cfa) · Talia Tally Gate & Guari Night-Iron Track"


func ht_host_config() -> Dictionary:
	return {
		"map_half": 800.0,
		"map_title": "NURZKEITA (+2,532 m) · NORTH GATE PASS & TALLY MARKET",
		"map_centre_label": "Pass Market Saddle",
		"map_h_lo": 2350.0,
		"map_h_span": 340.0,
	}


func _mount_ht_hero_stations() -> void:
	hero_stations = []
	var placements := [
		["htalei_burdinola_forge_station", Vector2(22.0, 14.0), -0.45],
		["htalei_txalaparta_station", Vector2(-18.0, 6.0), 0.35],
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
		{"label": "Morning mist over Nurzkeita pass saddle", "hour": 8.4, "eye": Vector3(-210.0, y0 + 115.0, 195.0), "target": Vector3(0.0, y0 + 4.0, 0.0)},
		{"label": "Pass Market Square, Council Hall & North Gates", "hour": 11.4, "eye": Vector3(24.0, y.call(24.0, 22.0) + 7.5, 22.0), "target": Vector3(-10.0, y.call(-10.0, -30.0) + 3.5, -30.0)},
	]
	var gt := _find_laid_rec("fixed", "nk.gate.talia")
	if not gt.is_empty():
		var gx := float(gt["x"])
		var gz := float(gt["z"])
		out.append({"label": "Talia Tally Gatehouse on NW Scarp", "hour": 15.2, "eye": Vector3(gx + 22.0, y.call(gx + 22.0, gz + 22.0) + 8.0, gz + 22.0), "target": Vector3(gx, y.call(gx, gz) + 2.5, gz)})
	var gg := _find_laid_rec("fixed", "nk.gate.guari")
	if not gg.is_empty():
		var gx2 := float(gg["x"])
		var gz2 := float(gg["z"])
		out.append({"label": "Guari Night-Road Gatehouse", "hour": 16.4, "eye": Vector3(gx2 - 20.0, y.call(gx2 - 20.0, gz2 + 22.0) + 8.0, gz2 + 22.0), "target": Vector3(gx2, y.call(gx2, gz2) + 2.5, gz2)})
	return out
