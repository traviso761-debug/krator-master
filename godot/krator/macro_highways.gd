# Open-world 3-tier modern highway & surface Ex-Ancient road network (`godot/krator/macro_highways.gd`).
# Loads terrain-routed polylines exported from `openworld/macro-highways.json` into
# `res://data/sim/openworld_highways.json`, streams 3D ground-hugging graded ribbons around the camera,
# supplies cartographic hierarchy lines for the Region Map (`M`) and minimap, provides flora/rock/sward
# keep-out bins, and evaluates O(1) graded road-quality movement speed bonuses:
#   - Off-road wild terrain:                         1.00x (+0%)
#   - Tier 3 (local_spur_caravan_track / trail):     1.08x (+8%)
#   - Tier 2 (provincial_market_road / town street): 1.15x (+15%)
#   - Tier 1 (major_trunk_highway / ex-Ancient):     1.22x (+22%)
class_name KratorMacroHighways
extends Node3D

const DATA_PATH := "res://data/sim/openworld_highways.json"
const ROAD_SHADER := preload("res://shaders/macro_highway.gdshader")

const SPEED_OFF_ROAD := 1.00
const SPEED_TIER_3 := 1.08
const SPEED_TIER_2 := 1.15
const SPEED_TIER_1 := 1.22

const BIN_M := 64.0
const PIECE_PTS := 22
const STEP_SAMPLE_M := 2.2
const MAX_BUILD_PER_FRAME := 5

var region: RefCounted = null
var region_key: String = "xanadu_drawn"
var piece_r: float = 2800.0
var drop_r: float = 3900.0
var lift_m: float = 0.22
var roads: Array = []          # [{id, name, from, to, tier, tier_name, mode, surface, width_m, drawn_w, half_w, quality_rank, speed_mult, pts: PackedVector2Array, draw_3d: bool}]
var pieces: Array = []         # [{r_idx: int, k0: int, k1: int, c: Vector2, rad: float, node: MeshInstance3D}]
var stats := {"roads": 0, "tier_1": 0, "tier_2": 0, "tier_3": 0, "ex_ancient": 0, "pieces_total": 0, "pieces_built": 0}

var _bins: Dictionary = {}     # Vector2i -> Array of [r_idx, ax, az, bx, bz, half_w]
var _mats: Dictionary = {}
var _last_cam := Vector2(INF, INF)

static var _json_cache: Dictionary = {}


static func speed_for_rank(qrank: int) -> float:
	match qrank:
		3:
			return SPEED_TIER_1
		2:
			return SPEED_TIER_2
		1:
			return SPEED_TIER_3
		_:
			return SPEED_OFF_ROAD


static func tier_label(tier: int, mode: String = "modern_highway") -> String:
	if mode == "ex_ancient_surface":
		return "Ex-Ancient Surface Highway" if tier <= 1 else ("Worn Ex-Ancient Scarp Road" if tier == 2 else "Ruined Ex-Ancient Way")
	match tier:
		1:
			return "Major Trunk Highway"
		2:
			return "Provincial Market Road"
		3:
			return "Caravan Track"
		_:
			return "Trail"


static func surface_material_desc(rec: Dictionary) -> String:
	var mode := str(rec.get("mode", "modern_highway"))
	var tier := int(rec.get("tier", 3))
	if mode == "ex_ancient_surface":
		var cond := str(rec.get("condition", "partly_maintained"))
		if cond == "partly_maintained":
			return "Fitted Ancient basalt-concrete slabs, rock-cut kerbs & refurbished stone crown"
		elif cond.contains("worn"):
			return "Weathered Ancient scarp-cut stone slabs & compacted scree infill"
		return "Broken Ancient roadbed slabs, scoured masonry & cairned gravel track"
	match tier:
		1:
			return "Crowned stone paving, crushed basalt metalling & dressed masonry kerbs"
		2:
			return "Graded river-gravel roadbed, stone kerbs & drainage culverts"
		_:
			return "Compacted earth, trodden gravel & stone way-cairns"


static func _load_payload() -> Dictionary:
	if _json_cache.is_empty() and FileAccess.file_exists(DATA_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		if parsed is Dictionary:
			_json_cache = parsed as Dictionary
	return _json_cache


func setup(p_region: RefCounted, p_region_key: String = "xanadu_drawn", opts: Dictionary = {}) -> bool:
	region = p_region
	region_key = p_region_key
	piece_r = float(opts.get("piece_r", 5200.0 if p_region_key == "ehighlands" else 2800.0))
	drop_r = float(opts.get("drop_r", 7200.0 if p_region_key == "ehighlands" else 3900.0))
	lift_m = float(opts.get("lift_m", 0.36))
	var draw_all_3d: bool = not OS.get_cmdline_user_args().has("--no-highways")
	_init_materials()
	var doc := _load_payload()
	var raw_list: Array = doc.get(region_key, []) if doc.get(region_key) is Array else []
	if region == null or raw_list.is_empty():
		return false
	var use_sphere: bool = region.has_method("sphere_to_scene") and region_key != "ehighlands"
	var off: Vector2 = region.get("off") if region.get("off") is Vector2 else Vector2.ZERO
	for r_v: Variant in raw_list:
		if not (r_v is Dictionary):
			continue
		var r: Dictionary = r_v
		var raw_pts: Array = r.get("pts", [])
		if raw_pts.size() < 2:
			continue
		var pts := PackedVector2Array()
		for p_v: Variant in raw_pts:
			var p: Array = p_v
			var sc: Vector2 = region.call("sphere_to_scene", float(p[0]), float(p[1])) if use_sphere else (Vector2(float(p[0]), float(p[1])) - off)
			if pts.is_empty() or pts[pts.size() - 1].distance_to(sc) > 1.0:
				pts.append(sc)
		if pts.size() < 2:
			continue
		var tier := clampi(int(r.get("tier", 3)), 1, 3)
		var qrank := clampi(int(r.get("quality_rank", 4 - tier)), 1, 3)
		var mode := str(r.get("mode", "modern_highway"))
		var dw := float(r.get("drawn_w", 6.4 if tier == 1 else (4.4 if tier == 2 else 2.8)))
		var rec := {
			"id": str(r.get("id", "")),
			"name": str(r.get("name", "")),
			"from": str(r.get("from", "")),
			"to": str(r.get("to", "")),
			"tier": tier,
			"tier_name": str(r.get("tier_name", "")),
			"mode": mode,
			"condition": str(r.get("condition", "")),
			"surface": str(r.get("surface", "")),
			"width_m": float(r.get("width_m", dw)),
			"drawn_w": dw,
			"half_w": dw * 0.5,
			"quality_rank": qrank,
			"speed_mult": speed_for_rank(qrank),
			"pts": pts,
			"draw_3d": draw_all_3d,
		}
		_register_road(rec)
	stats["roads"] = roads.size()
	stats["pieces_total"] = pieces.size()
	return not roads.is_empty()


## Register an additional local street, trail, or regional way for speed bonus & click inspection
## (set `draw_3d = false` when another builder already renders its mesh).
func add_auxiliary_way(id: String, way_name: String, pts: PackedVector2Array, half_w: float, qrank: int, mode: String = "town_street", draw_3d: bool = false) -> void:
	if pts.size() < 2:
		return
	var tier := 1 if qrank >= 3 else (2 if qrank == 2 else 3)
	var rec := {
		"id": id,
		"name": way_name,
		"from": "",
		"to": "",
		"tier": tier,
		"tier_name": mode,
		"mode": mode,
		"condition": "maintained",
		"surface": mode,
		"width_m": half_w * 2.0,
		"drawn_w": half_w * 2.0,
		"half_w": maxf(1.2, half_w),
		"quality_rank": clampi(qrank, 1, 3),
		"speed_mult": speed_for_rank(clampi(qrank, 1, 3)),
		"pts": pts,
		"draw_3d": draw_3d,
	}
	_register_road(rec)
	stats["roads"] = roads.size()
	stats["pieces_total"] = pieces.size()


func _register_road(rec: Dictionary) -> void:
	var r_idx := roads.size()
	roads.append(rec)
	var tier := int(rec["tier"])
	var mode := str(rec["mode"])
	if mode == "ex_ancient_surface":
		stats["ex_ancient"] = int(stats["ex_ancient"]) + 1
	elif tier == 1:
		stats["tier_1"] = int(stats["tier_1"]) + 1
	elif tier == 2:
		stats["tier_2"] = int(stats["tier_2"]) + 1
	else:
		stats["tier_3"] = int(stats["tier_3"]) + 1

	var pts: PackedVector2Array = rec["pts"]
	var hw: float = float(rec["half_w"])
	for i in range(pts.size() - 1):
		var a := pts[i]
		var b := pts[i + 1]
		var seg := [r_idx, a.x, a.y, b.x, b.y, hw]
		var i0 := floori((minf(a.x, b.x) - hw - 3.0) / BIN_M)
		var i1 := floori((maxf(a.x, b.x) + hw + 3.0) / BIN_M)
		var j0 := floori((minf(a.y, b.y) - hw - 3.0) / BIN_M)
		var j1 := floori((maxf(a.y, b.y) + hw + 3.0) / BIN_M)
		for bj in range(j0, j1 + 1):
			for bi in range(i0, i1 + 1):
				var cell := Vector2i(bi, bj)
				if not _bins.has(cell):
					_bins[cell] = []
				(_bins[cell] as Array).append(seg)

	if bool(rec.get("draw_3d", true)):
		var k0 := 0
		while k0 < pts.size() - 1:
			var k1 := mini(k0 + PIECE_PTS, pts.size() - 1)
			var box := Rect2(pts[k0], Vector2.ZERO)
			for k in range(k0 + 1, k1 + 1):
				box = box.expand(pts[k])
			var c := box.get_center()
			var rad := box.size.length() * 0.5 + hw + 8.0
			pieces.append({"r_idx": r_idx, "k0": k0, "k1": k1, "c": c, "rad": rad, "node": null})
			k0 = k1


func _init_materials() -> void:
	if not _mats.is_empty():
		return
	var specs := {
		"tier_1": [Vector3(0.50, 0.46, 0.40), Vector3(0.59, 0.55, 0.49), Vector3(0.38, 0.34, 0.28), 0.76, 1.0],
		"tier_2": [Vector3(0.44, 0.38, 0.29), Vector3(0.50, 0.45, 0.37), Vector3(0.35, 0.30, 0.23), 0.86, 0.0],
		"tier_3": [Vector3(0.37, 0.31, 0.23), Vector3(0.37, 0.31, 0.23), Vector3(0.30, 0.25, 0.18), 0.93, 0.0],
		"ex_ancient": [Vector3(0.53, 0.52, 0.50), Vector3(0.61, 0.60, 0.57), Vector3(0.41, 0.39, 0.35), 0.72, 2.0],
	}
	for k: String in specs.keys():
		var sp: Array = specs[k]
		var sm := ShaderMaterial.new()
		sm.shader = ROAD_SHADER
		sm.set_shader_parameter("road_colour", sp[0])
		sm.set_shader_parameter("kerb_colour", sp[1])
		sm.set_shader_parameter("shoulder_colour", sp[2])
		sm.set_shader_parameter("roughness_val", float(sp[3]))
		sm.set_shader_parameter("stone_courses", float(sp[4]))
		_mats[k] = sm


func _mat_for(rec: Dictionary) -> ShaderMaterial:
	if str(rec.get("mode", "")) == "ex_ancient_surface":
		return _mats["ex_ancient"]
	return _mats.get("tier_%d" % clampi(int(rec.get("tier", 3)), 1, 3), _mats["tier_3"])


## Stream 3D highway ribbons around `cam_scene` (scene-frame coordinates).
func update(cam_scene: Vector3, immediate: bool = false) -> void:
	if pieces.is_empty() or region == null:
		return
	var cp := Vector2(cam_scene.x, cam_scene.z)
	if not immediate and cp.distance_to(_last_cam) < 48.0:
		return
	_last_cam = cp
	var budget := 9999 if immediate else MAX_BUILD_PER_FRAME
	var built := 0
	var live := 0
	for p_v: Variant in pieces:
		var P: Dictionary = p_v
		var d := maxf(0.0, cp.distance_to(P["c"]) - float(P["rad"]))
		if P["node"] == null and d <= piece_r:
			if built < budget:
				P["node"] = _build_piece(roads[int(P["r_idx"])], int(P["k0"]), int(P["k1"]))
				built += 1
				if P["node"] != null:
					live += 1
		elif P["node"] != null:
			if d > drop_r:
				(P["node"] as Node).queue_free()
				P["node"] = null
			else:
				live += 1
	if built >= budget and not immediate:
		_last_cam = Vector2(INF, INF)
	stats["pieces_built"] = live


func _build_piece(rec: Dictionary, k0: int, k1: int) -> MeshInstance3D:
	var pts: PackedVector2Array = rec["pts"]
	var dense := PackedVector2Array()
	dense.append(pts[k0])
	for k in range(k0, k1):
		var a := pts[k]
		var b := pts[k + 1]
		var seg_len := a.distance_to(b)
		var n := maxi(1, int(ceil(seg_len / STEP_SAMPLE_M)))
		for s in range(1, n + 1):
			dense.append(a.lerp(b, float(s) / float(n)))
	if dense.size() < 2:
		return null

	var hw := float(rec["half_w"])
	var full_hw := hw * 1.44
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var arc_m := 0.0
	var prev_ok := false
	var prev_l := Vector3.ZERO
	var prev_c := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var prev_arc := 0.0
	var tri_n := 0

	var tier_lift := lift_m if int(rec.get("tier", 3)) == 1 else (lift_m * 0.82 if int(rec.get("tier", 3)) == 2 else lift_m * 0.68)
	var prev_l2 := Vector3.ZERO
	var prev_l1 := Vector3.ZERO
	var prev_r1 := Vector3.ZERO
	var prev_r2 := Vector3.ZERO

	for i in range(dense.size()):
		var p := dense[i]
		if i > 0:
			arc_m += p.distance_to(dense[i - 1])
		var h_c := float(region.call("height_at", p.x, p.y))
		if not is_finite(h_c):
			prev_ok = false
			continue
		if region.has_method("lake_at"):
			var lk: Dictionary = region.call("lake_at", p.x, p.y)
			if not lk.is_empty() and float(lk.get("level", -INF)) - h_c > 0.75:
				prev_ok = false
				continue
		var p_prev := dense[maxi(0, i - 1)]
		var p_next := dense[mini(dense.size() - 1, i + 1)]
		var dir := (p_next - p_prev).normalized()
		if dir.length_squared() < 1e-4:
			dir = Vector2(1.0, 0.0)
		var side := Vector2(-dir.y, dir.x)
		var pl2 := p - side * full_hw
		var pl1 := p - side * (hw * 0.68)
		var pr1 := p + side * (hw * 0.68)
		var pr2 := p + side * full_hw
		var hl2 := float(region.call("height_at", pl2.x, pl2.y))
		var hl1 := float(region.call("height_at", pl1.x, pl1.y))
		var hr1 := float(region.call("height_at", pr1.x, pr1.y))
		var hr2 := float(region.call("height_at", pr2.x, pr2.y))
		var gl2 := hl2 if is_finite(hl2) else h_c
		var gl1 := hl1 if is_finite(hl1) else h_c
		var gr1 := hr1 if is_finite(hr1) else h_c
		var gr2 := hr2 if is_finite(hr2) else h_c
		var base_crown := maxf(h_c, 0.5 * (gl1 + gr1))
		var yl2 := gl2 - 0.18
		var yr2 := gr2 - 0.18
		var yl1 := maxf(gl1, base_crown - 0.35) + tier_lift * 0.90
		var yr1 := maxf(gr1, base_crown - 0.35) + tier_lift * 0.90
		var yc := maxf(maxf(h_c, base_crown) + tier_lift * 1.08, maxf(yl1, yr1) + 0.05)
		var vl2 := Vector3(pl2.x, yl2, pl2.y)
		var vl1 := Vector3(pl1.x, yl1, pl1.y)
		var vc := Vector3(p.x, yc, p.y)
		var vr1 := Vector3(pr1.x, yr1, pr1.y)
		var vr2 := Vector3(pr2.x, yr2, pr2.y)
		if prev_ok:
			_emit_strip(st, prev_l2, prev_l1, vl1, vl2, -1.44, -0.68, prev_arc, arc_m)
			_emit_strip(st, prev_l1, prev_c, vc, vl1, -0.68, 0.0, prev_arc, arc_m)
			_emit_strip(st, prev_c, prev_r1, vr1, vc, 0.0, 0.68, prev_arc, arc_m)
			_emit_strip(st, prev_r1, prev_r2, vr2, vr1, 0.68, 1.44, prev_arc, arc_m)
			tri_n += 8
		prev_l2 = vl2
		prev_l1 = vl1
		prev_c = vc
		prev_r1 = vr1
		prev_r2 = vr2
		prev_arc = arc_m
		prev_ok = true

	if tri_n == 0:
		return null
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = ("Hwy_%s_%d" % [str(rec["id"]), k0]).validate_node_name()
	mi.mesh = st.commit()
	mi.material_override = _mat_for(rec)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = piece_r + 350.0
	mi.visibility_range_end_margin = 120.0
	mi.set_meta("krator_highway", rec)
	mi.set_meta("krator", {
		"kit": "macro-highways",
		"id": str(rec["id"]),
		"label": "%s (%s)" % [str(rec["name"]), tier_label(int(rec["tier"]), str(rec["mode"]))],
	})
	add_child(mi)
	return mi


static func _emit_strip(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, u0: float, u1: float, v0: float, v1: float) -> void:
	var uv_a := Vector2(u0, v0 * 0.18)
	var uv_b := Vector2(u1, v0 * 0.18)
	var uv_c := Vector2(u1, v1 * 0.18)
	var uv_d := Vector2(u0, v1 * 0.18)
	st.set_uv(uv_a); st.add_vertex(a)
	st.set_uv(uv_c); st.add_vertex(c)
	st.set_uv(uv_b); st.add_vertex(b)
	st.set_uv(uv_a); st.add_vertex(a)
	st.set_uv(uv_d); st.add_vertex(d)
	st.set_uv(uv_c); st.add_vertex(c)


## O(1) graded road quality lookup at scene coordinates `(scene_x, scene_z)`.
## Picks the highest quality_rank road whose carriageway + shoulder covers `(scene_x, scene_z)`.
func road_at(scene_x: float, scene_z: float, extra_margin: float = 1.8) -> Dictionary:
	var q := Vector2(scene_x, scene_z)
	var ci := floori(scene_x / BIN_M)
	var cj := floori(scene_z / BIN_M)
	var best_rank := 0
	var best_d := INF
	var best_rec: Dictionary = {}
	for dj in range(-1, 2):
		for di in range(-1, 2):
			var bucket: Variant = _bins.get(Vector2i(ci + di, cj + dj))
			if bucket == null:
				continue
			for seg: Array in (bucket as Array):
				var r_idx: int = seg[0]
				var rec: Dictionary = roads[r_idx]
				var qrank: int = rec["quality_rank"]
				if qrank < best_rank:
					continue
				var a := Vector2(float(seg[1]), float(seg[2]))
				var ab := Vector2(float(seg[3]), float(seg[4])) - a
				var t := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
				var d := q.distance_to(a + ab * t)
				var reach := float(seg[5]) + extra_margin
				if d <= reach and (qrank > best_rank or d < best_d):
					best_rank = qrank
					best_d = d
					best_rec = rec
	if best_rank <= 0:
		return {
			"on_road": false,
			"quality_rank": 0,
			"tier": 0,
			"speed_mult": SPEED_OFF_ROAD,
			"label": "Off-road",
			"name": "",
		}
	return {
		"on_road": true,
		"id": str(best_rec.get("id", "")),
		"name": str(best_rec.get("name", "")),
		"tier": int(best_rec.get("tier", 3)),
		"mode": str(best_rec.get("mode", "modern_highway")),
		"quality_rank": best_rank,
		"speed_mult": float(best_rec.get("speed_mult", speed_for_rank(best_rank))),
		"width_m": float(best_rec.get("width_m", 4.0)),
		"label": tier_label(int(best_rec.get("tier", 3)), str(best_rec.get("mode", "modern_highway"))),
		"made_of": surface_material_desc(best_rec),
		"distance_m": best_d,
		"record": best_rec,
	}


func speed_mult_at(scene_x: float, scene_z: float) -> float:
	return float(road_at(scene_x, scene_z)["speed_mult"])


## Distance to nearest highway edge for rock scatter (`krock_scatter.gd` `trail_near` signature).
func trail_near(scene_x: float, scene_z: float) -> Vector2:
	var q := Vector2(scene_x, scene_z)
	var ci := floori(scene_x / BIN_M)
	var cj := floori(scene_z / BIN_M)
	var best := INF
	for dj in range(-1, 2):
		for di in range(-1, 2):
			var bucket: Variant = _bins.get(Vector2i(ci + di, cj + dj))
			if bucket == null:
				continue
			for seg: Array in (bucket as Array):
				var a := Vector2(float(seg[1]), float(seg[2]))
				var ab := Vector2(float(seg[3]), float(seg[4])) - a
				var t := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
				best = minf(best, q.distance_to(a + ab * t) - float(seg[5]))
	return Vector2(maxf(0.0, best) if best < INF else INF, 0.0)


## Keep-out bins (`Vector2i(4 m cell) -> true`) so trees and tall meadow grass leave highways clear.
func road_bins(cell_m: float = 4.0, max_tier: int = 2) -> Dictionary:
	var out := {}
	for rec_v: Variant in roads:
		var rec: Dictionary = rec_v
		if not bool(rec.get("draw_3d", true)) or int(rec.get("tier", 3)) > max_tier:
			continue
		var pts: PackedVector2Array = rec["pts"]
		var hw := float(rec["half_w"]) + 0.8
		for i in range(pts.size() - 1):
			var a := pts[i]
			var b := pts[i + 1]
			var n := maxi(1, int(ceil(a.distance_to(b) / (cell_m * 0.75))))
			for k in range(n + 1):
				var p := a.lerp(b, float(k) / float(n))
				var r_cells := ceili(hw / cell_m)
				var cx := floori(p.x / cell_m)
				var cz := floori(p.y / cell_m)
				for dz in range(-r_cells, r_cells + 1):
					for dx in range(-r_cells, r_cells + 1):
						out[Vector2i(cx + dx, cz + dz)] = true
	return out


## Cartographic line rows for `region_map_ground.gd` (`M` region map & minimap).
## Export `ways` dictionaries (`{pts: [[x, z], ...], w: float}`) for `NearGround.pave_tiles_of` so 3D sward & micro-lumps clear the highway carriageway.
func paving_ways() -> Array:
	var out: Array = []
	for r_v: Variant in roads:
		var r: Dictionary = r_v
		if not bool(r.get("draw_3d", true)):
			continue
		var pts: PackedVector2Array = r["pts"]
		if pts.size() < 2:
			continue
		var arr: Array = []
		arr.resize(pts.size())
		for i in pts.size():
			arr[i] = [pts[i].x, pts[i].y]
		out.append({"pts": arr, "w": float(r["half_w"]) * 2.2})
	return out


static func _short_endpoint(s: String) -> String:
	var out := s.strip_edges()
	for sep: String in [": ", ", ", " — ", " ("]:
		var idx := out.find(sep)
		if idx > 1:
			out = out.substr(0, idx).strip_edges()
	return out


static func _short_road_label(raw: String) -> String:
	var s := raw.strip_edges()
	if s.contains("<>"):
		var a := _short_endpoint(s.get_slice("<>", 0))
		var b := _short_endpoint(s.get_slice("<>", 1))
		if a != "" and b != "":
			return "%s – %s" % [a, b]
	return s


func map_line_specs() -> Array:
	var out: Array = []
	# Paint Tier 3 first, Tier 2 over it, Tier 1 & Ex-Ancient on top
	for pass_tier in [3, 2, 1]:
		for rec_v: Variant in roads:
			var rec: Dictionary = rec_v
			if not bool(rec.get("draw_3d", true)):
				continue
			var tier := int(rec.get("tier", 3))
			if tier != pass_tier:
				continue
			var mode := str(rec.get("mode", "modern_highway"))
			var col := Color(0.84, 0.72, 0.54, 0.72)
			var w := 1.35
			var max_mpp := 180.0
			if mode == "ex_ancient_surface":
				col = Color(0.86, 0.89, 0.92, 0.92)
				w = 2.6
				max_mpp = INF
			elif tier == 1:
				col = Color(0.99, 0.79, 0.32, 0.95)
				w = 2.9
				max_mpp = INF
			elif tier == 2:
				col = Color(0.93, 0.71, 0.42, 0.88)
				w = 2.0
				max_mpp = INF
			out.append({
				"name": "%s (%s)" % [_short_road_label(str(rec.get("name", ""))), tier_label(tier, mode)],
				"pts": rec["pts"],
				"col": col,
				"w": w,
				"max_mpp": max_mpp,
			})
	return out


## Universal helper for any scene (`xanadu_open`, `se_basins_open`, `ehighlands_open`, `esper` towns):
## evaluates road quality at `local_pos` (automatically converting floating-origin local -> scene).
static func scene_road_at(scene: Node, local_pos: Vector3) -> Dictionary:
	if scene == null:
		return {"on_road": false, "quality_rank": 0, "tier": 0, "speed_mult": SPEED_OFF_ROAD, "label": "Off-road", "name": ""}
	if scene.has_method("road_quality_at"):
		return scene.call("road_quality_at", local_pos)
	var sp := local_pos
	var reg: Variant = scene.get("region")
	if reg is RefCounted and (reg as RefCounted).has_method("local_to_scene"):
		sp = (reg as RefCounted).call("local_to_scene", local_pos)
	var hw: Variant = scene.get("highways")
	if hw is KratorMacroHighways:
		var r := (hw as KratorMacroHighways).road_at(sp.x, sp.z)
		if bool(r.get("on_road", false)):
			return r
	# Check `EhTrails` (`ehighlands_open.gd`)
	var tr: Variant = scene.get("trails")
	if tr is Node and (tr as Node).get("trails") is Array:
		var best_rk := 0
		var best_nm := ""
		for t_v: Variant in ((tr as Node).get("trails") as Array):
			var td: Dictionary = t_v
			var kind := str(td.get("kind", "trail"))
			var qrk := 3 if kind == "highway" else (2 if kind == "road" else 1)
			if qrk <= best_rk:
				continue
			var hw_t := 4.2 if kind == "highway" else (2.6 if kind == "road" else 1.8)
			var pts_a: Array = td.get("pts", [])
			var q2 := Vector2(sp.x, sp.z)
			for k in range(1, pts_a.size()):
				var a := Vector2(float((pts_a[k - 1] as Array)[0]), float((pts_a[k - 1] as Array)[1]))
				var ab := Vector2(float((pts_a[k] as Array)[0]), float((pts_a[k] as Array)[1])) - a
				var u := clampf((q2 - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
				if q2.distance_to(a + ab * u) <= hw_t:
					best_rk = qrk
					best_nm = str(td.get("name", td.get("id", kind)))
					break
		if best_rk > 0:
			return {
				"on_road": true,
				"quality_rank": best_rk,
				"tier": 4 - best_rk,
				"speed_mult": speed_for_rank(best_rk),
				"label": tier_label(4 - best_rk),
				"name": best_nm,
			}
	# Check `LandWays` trails (`xanadu_open.gd` / `se_basins_open.gd`)
	if reg is RefCounted and (reg as RefCounted).get("land_ways") is RefCounted:
		var lw := (reg as RefCounted).get("land_ways") as RefCounted
		if lw.has_method("near"):
			var d_lw: float = absf(float(lw.call("near", sp.x, sp.z, 4.0)))
			if d_lw <= 3.2:
				return {
					"on_road": true,
					"quality_rank": 1,
					"tier": 3,
					"speed_mult": SPEED_TIER_3,
					"label": "Trodden Trail",
					"name": "Overland Trail",
				}
	return {"on_road": false, "quality_rank": 0, "tier": 0, "speed_mult": SPEED_OFF_ROAD, "label": "Off-road", "name": ""}
