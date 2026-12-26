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


## THE RIVERS FROM THE AIR (PLAN issue 9): every river here is 6 m wide, so past FOAM_FAR its white water is under a pixel
## and drew as dotted white lines over the land; it fades out with distance (water_flow.gdshader foam_far)
const FOAM_FAR := 1400.0


func _ribbon(parent: Node3D, name: String, line: Array, width: float, lift: float, shallow: Color, deep: Color, S: Dictionary = {}) -> void:
	var n0 := parent.get_child_count()
	super._ribbon(parent, name, line, width, lift, shallow, deep, S)
	for i in range(n0, parent.get_child_count()):
		var mi := parent.get_child(i) as MeshInstance3D
		var mat := mi.material_override as ShaderMaterial if mi != null else null
		if mat == null and mi != null and mi.mesh != null and mi.mesh.get_surface_count() > 0:
			mat = mi.mesh.surface_get_material(0) as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("foam_far", FOAM_FAR)
			stats["foam_far_ribbons"] = int(stats.get("foam_far_ribbons", 0)) + 1


## THE LAKES' SHEETS (2026-12-23: the grey diamond in the sky over Terraces). The shared index keys a lake by its id's first
## three parts ("xd.lake.<k>", its rows "xd.lake.<k>.<row>"); this bake names rows "se.lake.<tile i>.<tile j>.<n>"
## (bake_se_drawn.py), so that key lumped a whole column of tiles, every lake in it at whatever level, into one sheet drawn
## at its first row's level: se.lake.-11.-8.0 drew a 15 x 74 km sheet 1 km over Terraces. Here a lake is the tile's rows
## that share a level; a group wider than SB_SHEET_SPAN is drawn row by row (two lakes at one level far apart in a tile).
## _lake_family is keyed the same, so the shared three-part judgement (_basinless) passes these rows by; the SE's own pass
## (se_basins_open.gd _dry_dug_lakes) judges them
const SB_SHEET_SPAN := 4000.0


func _sheet_index() -> void:
	if not _sheet_rows.is_empty() or OS.get_cmdline_user_args().has("--lake-rows"):
		return
	var groups := {}
	for L_v: Variant in region_lakes:
		var L: Dictionary = L_v
		if not bool(L.get("model_lake", false)):
			continue
		var id := str(L["id"])
		var cut := id.rfind(".")
		if cut <= 0:
			continue
		var key := "%s@%.2f" % [id.substr(0, cut), float(L["level"])]
		if not groups.has(key):
			groups[key] = []
		(groups[key] as Array).append(L)
	_lake_family = groups
	for key: String in groups.keys():
		var area := 0.0
		var bb := Rect2()
		var first := true
		for L2: Dictionary in groups[key]:
			var b: Array = L2["box"]
			area += (float(b[2]) - float(b[0])) * (float(b[3]) - float(b[1]))
			var r := Rect2(float(b[0]), float(b[1]), float(b[2]) - float(b[0]), float(b[3]) - float(b[1]))
			bb = r if first else bb.merge(r)
			first = false
		if area > SHEET_MAX_M2 or maxf(bb.size.x, bb.size.y) > SB_SHEET_SPAN:
			continue
		_sheet_rows[key] = groups[key]
		for L3: Dictionary in groups[key]:
			_sheet_of[str(L3["id"])] = key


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
