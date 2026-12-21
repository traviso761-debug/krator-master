extends "res://krator/xa_region_ground.gd"
## THE SE BASINS' GROUND (openworld/se-basins/PLAN.md): Greater Xanadu's drawn-world runtime (krator/xa_region_ground.gd,
## krator/eh_region_ground.gd) on the SE region's own bake (openworld/se-basins/tools/bake_se_drawn.py, git-ignored:
## res://data/se-basins-drawn/). The bake is in the drawn world's own frame and tile grid (world_map K=20, metres east and
## south of px 960,1540, 16 km tiles of 16 m cells), so its tiles are Greater Xanadu's tiles and join its index without a
## re-bake. The scene frame is Greater Xanadu's too: metres from Erehwon's seat (se_basins/frame/ground.json px 841,1507.9).
## Nothing here changes the shared runtime: the subclass only points it at this region's bake and frame.

const SB_IDX_DIR := "res://data/se-basins-drawn/"
const SB_FRAME_DIR := "res://se_basins/frame/"


func _init() -> void:
	idx_dir = SB_IDX_DIR
	data_dir = SB_FRAME_DIR
	drawn = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--se-dir="):
			idx_dir = a.split("=", true, 1)[1].trim_suffix("/") + "/"


## the SE block of the bake's index (stations, regions, the lapse): {} before load_data
func se() -> Dictionary:
	return idx.get("se", {}) if idx is Dictionary else {}


## a station's drawn point in the scene frame, or (INF, INF)
func station_point(sid: String) -> Vector2:
	var st: Dictionary = se().get("stations", {})
	if not st.has(sid):
		return Vector2(INF, INF)
	var d: Array = (st[sid] as Dictionary)["drawn"]
	return sphere_to_scene(float(d[0]), float(d[1]))


## which of the SE regions holds a scene point (the scale model's polygons, drawn): "" outside them all
func region_of(x: float, z: float) -> String:
	var sp := scene_to_sphere(x, z)
	var R: Dictionary = se().get("regions", {})
	for rid: String in R.keys():
		var poly: Variant = (R[rid] as Dictionary).get("_poly")
		if poly == null:
			var pts := PackedVector2Array()
			for p_v: Variant in ((R[rid] as Dictionary).get("drawn", []) as Array):
				pts.append(Vector2(float((p_v as Array)[0]), float((p_v as Array)[1])))
			(R[rid] as Dictionary)["_poly"] = pts
			poly = pts
		if (poly as PackedVector2Array).size() >= 3 and Geometry2D.is_point_in_polygon(sp, poly):
			return rid
	return ""


## the drawn height a real height maps to (bake_drawn_ground.py version c: drawn = BASE + (real - BASE) / sqrt(K))
func drawn_of_real(real_m: float) -> float:
	var k := float(se().get("k", 20.0))
	var base := float(se().get("base_m", -520.0))
	return base + (real_m - base) / sqrt(k)


func real_of_drawn(drawn_m: float) -> float:
	var k := float(se().get("k", 20.0))
	var base := float(se().get("base_m", -520.0))
	return base + (drawn_m - base) * sqrt(k)
