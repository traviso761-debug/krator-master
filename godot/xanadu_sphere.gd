# FUNCTIONAL XANADU SPHERE — COMBINED 6-POLYGON OPEN-WORLD SLICE (`godot/xanadu_sphere.gd`)
#
#   godot --path godot xanadu_sphere.tscn
#   godot --path godot xanadu_sphere.tscn -- --at=erehwon_vale --weather=alpenglow
#
# Combines 6 contiguous Scale Model 5.1 biome polygons (1,160 x 886 km at 2 km/px):
#   1. Xanadu (Vale & Lake of Erehwon -> Theodiga Cascades -> Lake Gihon Basin -> West Lizardmen outlet)
#   2. Opal Valley (Lāitwāl, Rēnbō-Phāl, moonglass sinter)
#   3. Oidong Valley (Longsong Monastery, Strongbow Great Cataract)
#   4. Twins Pass (Weighbridge & Red Cisterns)
#   5. God's Hearth (Prismatic geothermal basin & mineral terraces)
#   6. The Catch (Oases, stops & salt pans)
#
# Features:
#   - Live [T] Subregion Look & Terrain Tuner (Vertical Contrast, Dream Saturation, Alpenglow,
#     Terrace Steps, Outside Dim, Sun Hour, Weather, Save Preset JSON)
#   - Full Trade & Diplomacy simulation everywhere in the polygon (`KSimWorldPolities` + `KSimPolityHud` [P])
#   - Latest delivered GLB setpieces across all 6 polygons + rigged `KratorCaravanSpawner` & `KratorWatercraftSpline`
#   - Direct 1:1 entry into playable settlements (`erewhon`, `qiblai`, `strongbow`, `lightwall`, `gihon`, `oidong`, etc.)
extends Node3D

const DATA := "res://data/xanadu-sphere/"
const KratorSky := preload("res://krator/sky.gd")
const KratorCatchBowlCoast := preload("res://krator/catch_bowl_coast.gd")
const PopulatorScript := preload("res://krator/xanadu_sphere_populator.gd")
const GROUND_SHADER := preload("res://shaders/xanadu_sphere_ground.gdshader")
const WATER_SHADER := preload("res://shaders/catch_bowl_water.gdshader")
const KGroundLayersScript := preload("res://krator/kground_layers.gd")
const XsWorldSim := preload("res://xsphere/xs_world_sim.gd")
const XsParty := preload("res://xsphere/xs_party.gd")
const XsTowns := preload("res://xsphere/xs_towns.gd")

const POLITY_IDS := [
	"erewhon",
	"theodiga_city",
	"gihon",
	"longsong_monastery",
	"strongbow",
	"lightwall",
	"godshearth_camp",
	"twins_pass",
]

const PLAYABLE_SCENES := [
	{"label": "Erehwon (1:1 Lake of Dreams)", "scene": "res://erewhon.tscn"},
	{"label": "Qiblai (1:1 Eight-Orders City)", "scene": "res://qiblai.tscn"},
	{"label": "Gihon (1:1 Lower Basin & Mint)", "scene": "res://gihon.tscn"},
	{"label": "Strongbow (1:1 Oidong Cataract)", "scene": "res://strongbow.tscn"},
	{"label": "Lāitwāl (1:1 Opal Valley)", "scene": "res://lightwall.tscn"},
	{"label": "Longsong / Oidong (1:1 Valley)", "scene": "res://oidong.tscn"},
	{"label": "Xanadu Lake Town (1:1)", "scene": "res://xanadu_lake_town.tscn"},
	{"label": "Xanadu March Post (1:1)", "scene": "res://xanadu_march_post.tscn"},
	{"label": "Catch-Bowl Full Host", "scene": "res://catch_bowl.tscn"},
]

var meta: Dictionary = {}
var _nx := 0
var _nz := 0
var _m := 2000.0
var _lo := -2600.0
var _hi := 24822.5
var _box_x0 := 744.0
var _box_y0 := 1272.0

var _heights := PackedFloat32Array()
var _wlevels := PackedFloat32Array()
var _wmask := PackedByteArray()
var _rain_mm := PackedFloat32Array()
var _temp_c := PackedFloat32Array()
var _geol_idx := PackedByteArray()
var _poly_idx := PackedByteArray()
var _inside_mask := PackedByteArray()
var _coast_c := PackedFloat32Array()
var coast: Dictionary = {}               # pre-baked KCOAST metadata & textures
var cb_coast_tex: ImageTexture = null
var populator: Node3D = null

var sky_node: Node3D = null
var env: WorldEnvironment = null
var sun: DirectionalLight3D = null
var fx: KratorAtmosFx = null
var cam: Camera3D = null

var terrain_root: Node3D = null
var _mesh_step := 2                      # the terrain mesh's sample step (the --step argument); drawn_height_at reads it
var terrain: MeshInstance3D = null
var terrain_mat: ShaderMaterial = null
var terrain_body: StaticBody3D = null
var water_mesh: MeshInstance3D = null
var water_mat: ShaderMaterial = null
var setpieces_root: Node3D = null
var routes_root: Node3D = null
var caravans: KratorCaravanSpawner = null
var watercraft_erehwon: KratorWatercraftSpline = null
var watercraft_gihon: KratorWatercraftSpline = null

# Lazy subregion GLB streaming & template cache (keeps startup fast & distant polygons at 0 draw calls)
var _landmark_defs: Array[Dictionary] = []
var _spawned_subregions: Dictionary = {}   # subregion_id -> Node3D
var _glb_templates: Dictionary = {}        # glb_path -> Node3D (off-tree template)
var _caravan_units: Array[Dictionary] = [] # [{root, ap, move_clip, dist_m, speed_mps}]
var _caravan_pts := PackedVector3Array()
var _caravan_cum := PackedFloat32Array()
var _caravan_total_len := 0.0

var norm_tex: ImageTexture = null
var climate_tex: ImageTexture = null
var layer_albedo_arr: Texture2DArray = null
var layer_nr_arr: Texture2DArray = null

# Governance, Trade & Diplomacy (everywhere in Xanadu Sphere)
var world_polities: KSimWorldPolities = null
var polity_hud: KSimPolityHud = null
var active_polity_id: String = "erewhon"

# Live Tuning State
var vertical_exag := 1.45
var dream_saturation := 1.24
var alpenglow_strength := 0.44
var terrace_strength := 0.62
var outside_dim := 0.30
var subregion_tint := Color(1.0, 1.0, 1.0)
var sun_hour := 16.2
var current_weather := "alpenglow"
var active_subregion_id := "erehwon_vale"

# Navigation State
var walk_mode := false

# Dev mode / game mode (krator/game_mode.gd, F9; sub-session 06): the sim steps in both, the party lives in both
var game_clock: KGameClock = null
var game_mode: KGameMode = null
var world_sim: Node = null          # xsphere/xs_world_sim.gd: the clock, the polities' days, encounters, the dead, news
var region_map: CanvasLayer = null
var xs_party: Node3D = null         # xsphere/xs_party.gd: the party, stood at a town the first time game mode is entered
var towns: Array = []               # xsphere/xs_towns.gd rows (a stand-in for 01's town table: the swap is this line's)
var start_town := "s57bkv9741"      # Erehwon (--town=<id or name>)
var cam_yaw := -0.45
var cam_pitch := -0.34
var fly_speed := 18000.0
var _drag_look := false

# Live UI Controls
var hud_layer: CanvasLayer = null
var tuner_panel: PanelContainer = null
var status_lbl: Label = null
var vibe_lbl: Label = null
var polity_opt: OptionButton = null
var scene_opt: OptionButton = null
var _sl_vexag: HSlider = null
var _sl_sat: HSlider = null
var _sl_alpen: HSlider = null
var _sl_terrace: HSlider = null
var _sl_dim: HSlider = null
var _sl_hour: HSlider = null


func _ready() -> void:
	if not _load_meta_and_rasters():
		return
	_build_sky_and_atmos()
	_build_terrain_and_collider()
	_build_water()
	_build_setpieces_and_routes()
	_build_caravans_and_watercraft()
	_build_polities_and_diplomacy()
	_build_camera()
	_build_tuner_hud()
	_build_game_mode()

	var start_sub := _arg("at", "erehwon_vale")
	var start_weather := _arg("weather", "alpenglow")
	set_weather(start_weather)
	fly_to_subregion(start_sub)
	print("xanadu-sphere: %d x %d samples (%.0f m/px), %d polygons, %d sites, %d subregions, %d polities (residual=%.6f T)" % [
		_nx, _nz, _m,
		(meta.get("polygons", []) as Array).size(),
		(meta.get("sites", []) as Array).size(),
		(meta.get("subregions", []) as Array).size(),
		world_polities.governances.size() if world_polities != null else 0,
		world_polities.conservation_residual() if world_polities != null else -1.0,
	])


func _arg(k: String, d: String) -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--" + k + "="):
			return a.substr(k.length() + 3)
	return d


func px_to_world(px: float, py: float) -> Vector2:
	return Vector2((px - _box_x0) * _m, (py - _box_y0) * _m)


func _load_meta_and_rasters() -> bool:
	var f := FileAccess.open(DATA + "meta.json", FileAccess.READ)
	if f == null:
		push_error("xanadu_sphere: missing " + DATA + "meta.json")
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		push_error("xanadu_sphere: invalid meta.json")
		return false
	meta = parsed as Dictionary
	_m = float(meta.get("m_per_sample", 2000.0))
	var hinfo: Dictionary = meta.get("height", {}) as Dictionary
	_lo = float(hinfo.get("lo", -2600.0))
	_hi = float(hinfo.get("hi", 24822.5))
	var box: Array = meta.get("box_px", [744, 1272, 1324, 1715]) as Array
	_box_x0 = float(box[0])
	_box_y0 = float(box[1])

	var himg := Image.new()
	if himg.load(DATA + "height.png") != OK:
		push_error("xanadu_sphere: failed to load height.png")
		return false
	_nx = himg.get_width()
	_nz = himg.get_height()
	var n_tot := _nx * _nz
	_heights.resize(n_tot)
	_wlevels.resize(n_tot)
	_wmask.resize(n_tot)
	_rain_mm.resize(n_tot)
	_temp_c.resize(n_tot)
	_geol_idx.resize(n_tot)
	_poly_idx.resize(n_tot)
	_inside_mask.resize(n_tot)
	_coast_c.resize(n_tot)

	var wimg := Image.new()
	var has_w := wimg.load(DATA + "water.png") == OK and wimg.get_width() == _nx and wimg.get_height() == _nz
	var limg := Image.new()
	var has_l := limg.load(DATA + "wlevel_smooth.png") == OK and limg.get_width() == _nx and limg.get_height() == _nz
	if not has_l:
		has_l = limg.load(DATA + "wlevel.png") == OK and limg.get_width() == _nx and limg.get_height() == _nz
	var cimg := Image.new()
	var has_c := cimg.load(DATA + "coast_c.png") == OK and cimg.get_width() == _nx and cimg.get_height() == _nz
	var rimg := Image.new()
	var has_r := rimg.load(DATA + "rain.png") == OK and rimg.get_width() == _nx and rimg.get_height() == _nz
	var timg := Image.new()
	var has_t := timg.load(DATA + "temp.png") == OK and timg.get_width() == _nx and timg.get_height() == _nz
	var gimg := Image.new()
	var has_g := gimg.load(DATA + "geology.png") == OK and gimg.get_width() == _nx and gimg.get_height() == _nz
	var pimg := Image.new()
	var has_p := pimg.load(DATA + "polygons.png") == OK and pimg.get_width() == _nx and pimg.get_height() == _nz
	var iimg := Image.new()
	var has_i := iimg.load(DATA + "inside.png") == OK and iimg.get_width() == _nx and iimg.get_height() == _nz

	var c_range: Array = meta.get("coast_c_range", [-16000.0, 16000.0]) as Array
	var c_lo := float(c_range[0])
	var c_hi := float(c_range[1])

	var clim_bytes := PackedByteArray()
	clim_bytes.resize(n_tot * 4)
	var coast_im := Image.create(_nx, _nz, false, Image.FORMAT_RGBAH)

	for z: int in range(_nz):
		for x: int in range(_nx):
			var idx := z * _nx + x
			var h := _lo + himg.get_pixel(x, z).r * (_hi - _lo)
			_heights[idx] = h
			var wm := 1 if (has_w and wimg.get_pixel(x, z).r > 0.5) else 0
			_wmask[idx] = wm
			var wl := (_lo + limg.get_pixel(x, z).r * (_hi - _lo)) if has_l else h
			_wlevels[idx] = wl
			var cc := (c_lo + cimg.get_pixel(x, z).r * (c_hi - c_lo)) if has_c else ( -1000.0 if wm == 1 else 8000.0 )
			_coast_c[idx] = cc
			var rn := rimg.get_pixel(x, z).r if has_r else 0.35
			var tn := timg.get_pixel(x, z).r if has_t else 0.45
			var gid := int(roundf(gimg.get_pixel(x, z).r * 255.0)) if has_g else 0
			var pid := int(roundf(pimg.get_pixel(x, z).r * 255.0)) if has_p else 1
			var ins := 255 if (not has_i or iimg.get_pixel(x, z).r > 0.5) else 0
			_rain_mm[idx] = rn * 4000.0
			_temp_c[idx] = tn * 255.0 - 90.0
			_geol_idx[idx] = gid
			_poly_idx[idx] = pid
			_inside_mask[idx] = ins

			var b4 := idx * 4
			clim_bytes[b4] = clampi(int(roundf(rn * 255.0)), 0, 255)
			clim_bytes[b4 + 1] = clampi(int(roundf(tn * 255.0)), 0, 255)
			clim_bytes[b4 + 2] = clampi(int(roundf(float(pid) / 8.0 * 255.0)), 0, 255)
			clim_bytes[b4 + 3] = ins

			# Pack pre-baked KCOAST RGBAH pixel: R=coast_c (m), G=wlevel (m), B=rock_w, A=marsh_w
			var rock_w := 0.55 if pid in [1, 3, 7] else 0.25
			var marsh_w := 0.45 if (pid == 1 and h < -1200.0) else 0.12
			coast_im.set_pixel(x, z, Color(cc, wl, rock_w, marsh_w))

	cb_coast_tex = ImageTexture.create_from_image(coast_im)
	coast = {"prebaked": true, "cnx": _nx, "cnz": _nz, "cb_coast_tex": cb_coast_tex}

	var clim_im := Image.create_from_data(_nx, _nz, false, Image.FORMAT_RGBA8, clim_bytes)
	climate_tex = ImageTexture.create_from_image(clim_im)

	# Smooth finite-difference normal + curvature raster
	var n_bytes := PackedByteArray()
	n_bytes.resize(n_tot * 4)
	for z: int in range(_nz):
		var zm := maxi(z - 1, 0)
		var zp := mini(z + 1, _nz - 1)
		var dz_m := float(zp - zm) * _m
		for x: int in range(_nx):
			var xm := maxi(x - 1, 0)
			var xp := mini(x + 1, _nx - 1)
			var dx_m := float(xp - xm) * _m
			var idx := z * _nx + x
			var hc := _heights[idx]
			var hl := _heights[z * _nx + xm]
			var hr := _heights[z * _nx + xp]
			var hd := _heights[zm * _nx + x]
			var hu := _heights[zp * _nx + x]
			var dhx := (hr - hl) / maxf(dx_m, 1.0)
			var dhz := (hu - hd) / maxf(dz_m, 1.0)
			var nrm := Vector3(-dhx, 1.0, -dhz).normalized()
			var lap := hc - 0.25 * (hl + hr + hd + hu)
			var curv := clampf(0.5 + lap / 240.0, 0.0, 1.0)
			var b4 := idx * 4
			n_bytes[b4] = clampi(int(roundf((nrm.x * 0.5 + 0.5) * 255.0)), 0, 255)
			n_bytes[b4 + 1] = clampi(int(roundf((nrm.y * 0.5 + 0.5) * 255.0)), 0, 255)
			n_bytes[b4 + 2] = clampi(int(roundf((nrm.z * 0.5 + 0.5) * 255.0)), 0, 255)
			n_bytes[b4 + 3] = clampi(int(roundf(curv * 255.0)), 0, 255)
	var n_im := Image.create_from_data(_nx, _nz, false, Image.FORMAT_RGBA8, n_bytes)
	norm_tex = ImageTexture.create_from_image(n_im)
	return true


func raw_height_at(wx: float, wz: float) -> float:
	if _nx < 2 or _nz < 2:
		return 0.0
	var fx := clampf(wx / _m, 0.0, float(_nx - 1))
	var fz := clampf(wz / _m, 0.0, float(_nz - 1))
	var ix := mini(int(fx), _nx - 2)
	var iz := mini(int(fz), _nz - 2)
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	var h00 := _heights[iz * _nx + ix]
	var h10 := _heights[iz * _nx + ix + 1]
	var h01 := _heights[(iz + 1) * _nx + ix]
	var h11 := _heights[(iz + 1) * _nx + ix + 1]
	return lerpf(lerpf(h00, h10, tx), lerpf(h01, h11, tx), tz)


func coast_c_at(wx: float, wz: float) -> float:
	if _nx < 2 or _nz < 2 or _coast_c.is_empty():
		return 10000.0
	var fx := clampf(wx / _m, 0.0, float(_nx - 1))
	var fz := clampf(wz / _m, 0.0, float(_nz - 1))
	var ix := mini(int(fx), _nx - 2)
	var iz := mini(int(fz), _nz - 2)
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	var c00 := _coast_c[iz * _nx + ix]
	var c10 := _coast_c[iz * _nx + ix + 1]
	var c01 := _coast_c[(iz + 1) * _nx + ix]
	var c11 := _coast_c[(iz + 1) * _nx + ix + 1]
	return lerpf(lerpf(c00, c10, tx), lerpf(c01, c11, tx), tz)


func _slope(wx: float, wz: float) -> float:
	var d := _m * 0.5
	var hx := (raw_height_at(wx + d, wz) - raw_height_at(wx - d, wz)) / (2.0 * d)
	var hz := (raw_height_at(wx, wz + d) - raw_height_at(wx, wz - d)) / (2.0 * d)
	return clampf(sqrt(hx * hx + hz * hz), 0.0, 1.0)


func _tint(h: float) -> Color:
	var c := Color(0.14, 0.36, 0.16)
	c = c.lerp(Color(0.22, 0.24, 0.28), smoothstep(2600.0, 4400.0, h))
	c = c.lerp(Color(0.94, 0.96, 1.0), smoothstep(4600.0, 6000.0, h))
	return c


func height_at(wx: float, wz: float) -> float:
	return raw_height_at(wx, wz) * vertical_exag


## the height of the terrain mesh as drawn: its triangles (every _mesh_step-th sample, split a-b-c / b-d-c, the b-c
## diagonal) times vertical_exag. height_at interpolates the 2 km samples bilinearly and differs from the drawn ground by
## up to hundreds of metres inside a step-2 cell; whatever must stand on the ground seats on this
func drawn_height_at(wx: float, wz: float) -> float:
	if not _shore_cell.is_empty():
		var st := maxi(_mesh_step, 1)
		var fx := clampf(wx / _m, 0.0, float(_nx - 1))
		var fz := clampf(wz / _m, 0.0, float(_nz - 1))
		var cx := mini(int(fx / float(st)), _cells_x - 1)
		var cz := mini(int(fz / float(st)), _cells_z - 1)
		if _shore_cell[cz * _cells_x + cx] != 0:
			# the refined cell: the sub-cell's corners (carved) on the same a-b-c / b-d-c split
			var ux := (fx - float(cx * st)) / float(st) * float(SHORE_SUB)
			var uz := (fz - float(cz * st)) / float(st) * float(SHORE_SUB)
			var i := mini(int(ux), SHORE_SUB - 1)
			var j := mini(int(uz), SHORE_SUB - 1)
			var tx := clampf(ux - float(i), 0.0, 1.0)
			var tz := clampf(uz - float(j), 0.0, 1.0)
			var ha := _shore_sub_h(cx, cz, i, j)
			var hb := _shore_sub_h(cx, cz, i + 1, j)
			var hc := _shore_sub_h(cx, cz, i, j + 1)
			var hd := _shore_sub_h(cx, cz, i + 1, j + 1)
			var h: float
			if tx + tz <= 1.0:
				h = ha + (hb - ha) * tx + (hc - ha) * tz
			else:
				h = hd + (hc - hd) * (1.0 - tx) + (hb - hd) * (1.0 - tz)
			return h * vertical_exag
	return _drawn_tri(_heights, wx, wz)


# THE SHORE CELLS (2026-12-04): a step-2 cell (4 km) where the coast data says land somewhere but a corner lies under the
# lake level can draw its triangles under the drawn water sheet; the water shader discards the sheet there (land) and
# its edge hangs over a pit. Those cells, and one ring round them, are drawn as SHORE_SUB x SHORE_SUB sub-cells (500 m)
# whose vertices are carved to the coast data: at least SHORE_LIFT m over the lake where the coast says land, SHORE_SINK
# under it where it says water. A sub-vertex touching an unrefined cell keeps the plain height, so no crack opens.
const SHORE_SUB := 8
const SHORE_LIFT := 2.0
const SHORE_EDGE_SINK := 0.2              # m under the lake for a water vertex next to land: a shallow sliver at the edge
const SHORE_SINK := 0.5
const SHORE_BAND := 1200.0                  # m inland the lift is full; it fades out by twice that
var _shore_cell := PackedByteArray()        # per step-2 cell: 0 plain, 1 refined
var _cells_x := 0
var _cells_z := 0
var shore_cells_refined := 0
var shore_cells_pit := 0


func _mark_shore_cells(cxn: int, czn: int, st: int) -> void:
	_cells_x = cxn
	_cells_z = czn
	var pit := PackedByteArray()
	pit.resize(cxn * czn)
	shore_cells_pit = 0
	for cz: int in range(czn):
		for cx: int in range(cxn):
			var land := false
			var lo_h := INF
			var hi_w := -INF
			for k: int in range(4):
				var sx := mini((cx + (k & 1)) * st, _nx - 1)
				var sz := mini((cz + (k >> 1)) * st, _nz - 1)
				var idx := sz * _nx + sx
				land = land or _coast_c[idx] > 0.0
				lo_h = minf(lo_h, _heights[idx])
				hi_w = maxf(hi_w, _wlevels[idx])
			if land and lo_h < hi_w + SHORE_LIFT and _coast_c[mini(cz * st, _nz - 1) * _nx + mini(cx * st, _nx - 1)] < 6000.0:
				pit[cz * cxn + cx] = 1
				shore_cells_pit += 1
	_shore_cell.resize(cxn * czn)
	_shore_cell.fill(0)
	shore_cells_refined = 0
	for cz: int in range(czn):
		for cx: int in range(cxn):
			var on := false
			for dz: int in range(-1, 2):
				for dx: int in range(-1, 2):
					var x2 := cx + dx
					var z2 := cz + dz
					if x2 >= 0 and z2 >= 0 and x2 < cxn and z2 < czn and pit[z2 * cxn + x2] != 0:
						on = true
			if on:
				_shore_cell[cz * cxn + cx] = 1
				shore_cells_refined += 1


func _is_refined(cx: int, cz: int) -> bool:
	return cx >= 0 and cz >= 0 and cx < _cells_x and cz < _cells_z and _shore_cell[cz * _cells_x + cx] != 0


## a refined cell's sub-vertex (i, j in 0..SHORE_SUB), raw metres: the plain triangles' height, carved to the coast data
## unless the vertex touches an unrefined cell (its edges and corners are shared with the plain mesh)
func _shore_sub_h(cx: int, cz: int, i: int, j: int) -> float:
	var st := maxi(_mesh_step, 1)
	var fx := (float(cx) + float(i) / float(SHORE_SUB)) * float(st)
	var fz := (float(cz) + float(j) / float(SHORE_SUB)) * float(st)
	var wx := fx * _m
	var wz := fz * _m
	var h := _drawn_tri(_heights, wx, wz) / vertical_exag
	# the cells this vertex touches: its own, and across an edge or corner it lies on
	var x_lo := cx - 1 if i == 0 else cx
	var x_hi := cx + 1 if i == SHORE_SUB else cx
	var z_lo := cz - 1 if j == 0 else cz
	var z_hi := cz + 1 if j == SHORE_SUB else cz
	var free := true
	for a: int in range(x_lo, x_hi + 1):
		for b: int in range(z_lo, z_hi + 1):
			if not _is_refined(a, b):
				free = false
	if not free:
		return h
	var w := _drawn_tri(_wlevels, wx, wz, 2) / vertical_exag
	var c := coast_c_at(wx, wz)
	var sub := float(maxi(_mesh_step, 1)) * _m / float(SHORE_SUB)
	if c > 0.0:
		# lifted over the highest sheet round it: where two lakes' levels meet the sheet's big triangles tilt between
		# them, and a sub-cell's straight edge must still clear it
		for dz: int in range(-1, 2):
			for dx: int in range(-1, 2):
				w = maxf(w, _drawn_tri(_wlevels, wx + float(dx) * sub, wz + float(dz) * sub, 2) / vertical_exag)
		# lifted only near the shore, where the sheet's edge can hang over the ground: a dry basin further inland that lies
		# under a nearby lake's level is real ground and the sheet is not drawn over it
		# full one sub-cell past the band, so every sub-cell holding a point within the band is lifted at all its corners
		var lift_w := 1.0 - smoothstep(SHORE_BAND + sub, 2.0 * SHORE_BAND + sub, c)
		return lerpf(h, maxf(h, w + SHORE_LIFT), lift_w)
	# a water vertex next to a land one (any of 8) sits just under the lake, not on the deep bed, so the drawn ground
	# meets the water level on the water side of the coast (h runs from +LIFT to -SINK across one sub-cell)
	for dz: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if (dx != 0 or dz != 0) and coast_c_at(wx + float(dx) * sub, wz + float(dz) * sub) > 0.0:
				return w - SHORE_EDGE_SINK
	return minf(h, w - SHORE_SINK)


func _add_shore_cells(verts: PackedVector3Array, norms: PackedVector3Array, uvs: PackedVector2Array, indices: PackedInt32Array,
		inv_x: float, inv_z: float) -> Array:
	# packed arrays are passed by value: the grown ones are returned
	var st := maxi(_mesh_step, 1)
	var n := SHORE_SUB + 1
	var sub_m := float(st) * _m / float(SHORE_SUB)
	var hs := PackedFloat32Array()
	hs.resize(n * n)
	for cz: int in range(_cells_z):
		for cx: int in range(_cells_x):
			if _shore_cell[cz * _cells_x + cx] == 0:
				continue
			for j: int in range(n):
				for i: int in range(n):
					hs[j * n + i] = _shore_sub_h(cx, cz, i, j)
			var base := verts.size()
			for j: int in range(n):
				for i: int in range(n):
					var fx := (float(cx) + float(i) / float(SHORE_SUB)) * float(st)
					var fz := (float(cz) + float(j) / float(SHORE_SUB)) * float(st)
					verts.append(Vector3(fx * _m, hs[j * n + i], fz * _m))
					var hl := hs[j * n + maxi(i - 1, 0)]
					var hr := hs[j * n + mini(i + 1, n - 1)]
					var hd := hs[maxi(j - 1, 0) * n + i]
					var hu := hs[mini(j + 1, n - 1) * n + i]
					var dx := float(mini(i + 1, n - 1) - maxi(i - 1, 0)) * sub_m
					var dz := float(mini(j + 1, n - 1) - maxi(j - 1, 0)) * sub_m
					norms.append(Vector3(-(hr - hl) / dx, 1.0, -(hu - hd) / dz).normalized())
					uvs.append(Vector2(fx * inv_x, fz * inv_z))
			for j: int in range(SHORE_SUB):
				for i: int in range(SHORE_SUB):
					var a := base + j * n + i
					var b := a + 1
					var c := a + n
					var d := c + 1
					indices.append(a); indices.append(b); indices.append(c)
					indices.append(b); indices.append(d); indices.append(c)
	return [verts, norms, uvs, indices]


## the populator's forest field for the ground shader's canopy tint (box: x0, z0, width, depth in metres)
func set_forest_field(tex: Texture2D, box: Vector4, col: Color) -> void:
	if terrain_mat == null:
		return
	terrain_mat.set_shader_parameter("forest_tex", tex)
	terrain_mat.set_shader_parameter("forest_box", box)
	terrain_mat.set_shader_parameter("forest_col", Vector3(col.r, col.g, col.b))
	terrain_mat.set_shader_parameter("has_forest", tex != null)


## the water mesh's surface as drawn (its step-2 triangles over _wlevels, x vertical_exag), or -INF where no water mesh
## is drawn (all four corners over 2.8 km from water). Where the coarse ground dips under it at a shore the water shader
## discards the sheet (the coast field says land) and its edge hangs over a pit: nothing is placed there
func drawn_water_at(wx: float, wz: float) -> float:
	if _nx < 2 or _nz < 2 or _coast_c.is_empty():
		return -INF
	var x0 := clampi(int(wx / _m / 2.0) * 2, 0, _nx - 1)
	var z0 := clampi(int(wz / _m / 2.0) * 2, 0, _nz - 1)
	var x1 := mini(x0 + 2, _nx - 1)
	var z1 := mini(z0 + 2, _nz - 1)
	if _coast_c[z0 * _nx + x0] > 2800.0 and _coast_c[z0 * _nx + x1] > 2800.0 and _coast_c[z1 * _nx + x0] > 2800.0 and _coast_c[z1 * _nx + x1] > 2800.0:
		return -INF
	return _drawn_tri(_wlevels, wx, wz, 2)


func _drawn_tri(arr: PackedFloat32Array, wx: float, wz: float, step_override: int = 0) -> float:
	if _nx < 2 or _nz < 2:
		return 0.0
	var st := maxi(step_override if step_override > 0 else _mesh_step, 1)
	var fx := clampf(wx / _m, 0.0, float(_nx - 1))
	var fz := clampf(wz / _m, 0.0, float(_nz - 1))
	var gxm := int((_nx - 1) / st)
	var gzm := int((_nz - 1) / st)
	var cx := mini(int(fx / float(st)), maxi(gxm - 1, 0))
	var cz := mini(int(fz / float(st)), maxi(gzm - 1, 0))
	var x0 := mini(cx * st, _nx - 1)
	var x1 := mini((cx + 1) * st, _nx - 1)
	var z0 := mini(cz * st, _nz - 1)
	var z1 := mini((cz + 1) * st, _nz - 1)
	var tx := clampf((fx - float(x0)) / maxf(float(x1 - x0), 1.0), 0.0, 1.0)
	var tz := clampf((fz - float(z0)) / maxf(float(z1 - z0), 1.0), 0.0, 1.0)
	var ha := arr[z0 * _nx + x0]
	var hb := arr[z0 * _nx + x1]
	var hc := arr[z1 * _nx + x0]
	var hd := arr[z1 * _nx + x1]
	var h: float
	if tx + tz <= 1.0:
		h = ha + (hb - ha) * tx + (hc - ha) * tz
	else:
		h = hd + (hc - hd) * (1.0 - tx) + (hb - hd) * (1.0 - tz)
	return h * vertical_exag


## the drawn water's surface at world (x, z): the water mesh's own triangles (step 2 of the grid, _build_water), as the
## ground's are drawn (a ship floats on what is drawn: xsphere/xs_ride.gd), times the vertical exaggeration as
## drawn_height_at is: the mesh hangs under terrain_root, scaled by it (unscaled, the ferry flew 218 m over Lake Erehwon)
func water_y_at(wx: float, wz: float) -> float:
	return _water_level_at(wx, wz) * vertical_exag


func _water_level_at(wx: float, wz: float) -> float:
	if _nx < 2 or _nz < 2 or _wlevels.is_empty():
		return 0.0
	var st := 2
	var cell := _m * float(st)
	var fx := clampf(wx / cell, 0.0, float(int((_nx - 1) / st)) - 0.0001)
	var fz := clampf(wz / cell, 0.0, float(int((_nz - 1) / st)) - 0.0001)
	var ix := int(fx)
	var iz := int(fz)
	var u := fx - float(ix)
	var v := fz - float(iz)
	var wa := _wlevels[mini(iz * st, _nz - 1) * _nx + mini(ix * st, _nx - 1)]
	var wb := _wlevels[mini(iz * st, _nz - 1) * _nx + mini((ix + 1) * st, _nx - 1)]
	var wc := _wlevels[mini((iz + 1) * st, _nz - 1) * _nx + mini(ix * st, _nx - 1)]
	if u + v <= 1.0:
		return wa + u * (wb - wa) + v * (wc - wa)
	var wd := _wlevels[mini((iz + 1) * st, _nz - 1) * _nx + mini((ix + 1) * st, _nx - 1)]
	return wd + (1.0 - u) * (wc - wd) + (1.0 - v) * (wb - wd)


func _grid_h(i: int, j: int, st: int) -> float:
	return _heights[mini(j * st, _nz - 1) * _nx + mini(i * st, _nx - 1)]


func _bilerp(arr: PackedFloat32Array, wx: float, wz: float) -> float:
	if _nx < 2 or _nz < 2 or arr.is_empty():
		return 0.0
	var fx := clampf(wx / _m, 0.0, float(_nx - 1))
	var fz := clampf(wz / _m, 0.0, float(_nz - 1))
	var ix := mini(int(fx), _nx - 2)
	var iz := mini(int(fz), _nz - 2)
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	return lerpf(lerpf(arr[iz * _nx + ix], arr[iz * _nx + ix + 1], tx), lerpf(arr[(iz + 1) * _nx + ix], arr[(iz + 1) * _nx + ix + 1], tx), tz)


## the export's climate at a world point: mean temperature (deg C) and rain (mm a year)
func temp_c_at(wx: float, wz: float) -> float:
	return _bilerp(_temp_c, wx, wz)


func rain_mm_at(wx: float, wz: float) -> float:
	return _bilerp(_rain_mm, wx, wz)


func _build_sky_and_atmos() -> void:
	sky_node = KratorSky.new()
	sky_node.name = "KratorSky"
	sky_node.site_px = Vector2(960.0, 1540.0)
	sky_node.pressure = 1.08
	sky_node.cover = 0.16
	sky_node.hour = sun_hour
	sky_node.day = 112.0
	add_child(sky_node)
	sky_node.set_process(false)
	for ch: Node in sky_node.get_children():
		if ch is WorldEnvironment:
			env = ch as WorldEnvironment
			break
	if sky_node.env != null:
		var e: Environment = sky_node.env
		e.tonemap_mode = Environment.TONE_MAPPER_AGX
		e.tonemap_agx_contrast = 1.32
		e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		e.ambient_light_sky_contribution = 0.65
		e.ambient_light_energy = 0.85
		e.glow_enabled = true
		e.glow_intensity = 0.24
		e.glow_bloom = 0.03
		e.glow_hdr_threshold = 1.40
		e.fog_enabled = true
		e.fog_mode = Environment.FOG_MODE_EXPONENTIAL
		e.fog_density = 0.0000018
		e.fog_light_color = Color(0.56, 0.72, 0.94)
		e.fog_aerial_perspective = 0.28
	sun = sky_node.sun
	if sun != null:
		sun.shadow_enabled = _arg("noshadow", "") == ""
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		sun.directional_shadow_max_distance = 18000.0

	fx = KratorAtmosFx.new()
	fx.name = "AtmosFx"
	fx.region_id = "xanadu"   # res://luts/xanadu_<band>.png, when one is made (KratorLook.lut_for)
	fx.fog_scale = 0.0
	add_child(fx)
	if env != null and sun != null:
		fx.bind(env, sun, sky_node, self)


func _build_terrain_and_collider() -> void:
	terrain_root = Node3D.new()
	terrain_root.name = "TerrainRoot"
	terrain_root.scale = Vector3(1.0, vertical_exag, 1.0)
	add_child(terrain_root)

	# Fast direct ArrayMesh terrain build (~50 ms) paired with pre-baked KCOAST signed-distance contour texture
	var step := maxi(1, int(_arg("step", "2")))
	_mesh_step = step
	var gx := int((_nx - 1) / step) + 1
	var gz := int((_nz - 1) / step) + 1
	var n_v := gx * gz
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	verts.resize(n_v)
	norms.resize(n_v)
	uvs.resize(n_v)
	var inv_x := 1.0 / float(_nx - 1)
	var inv_z := 1.0 / float(_nz - 1)
	var two_m := 2.0 * _m
	for z: int in range(gz):
		var sz := mini(z * step, _nz - 1)
		var zm := maxi(sz - 1, 0)
		var zp := mini(sz + 1, _nz - 1)
		var wz := float(sz) * _m
		var row_off := sz * _nx
		var row_m := zm * _nx
		var row_p := zp * _nx
		for x: int in range(gx):
			var sx := mini(x * step, _nx - 1)
			var xm := maxi(sx - 1, 0)
			var xp := mini(sx + 1, _nx - 1)
			var wx := float(sx) * _m
			var vi := z * gx + x
			verts[vi] = Vector3(wx, _heights[row_off + sx], wz)
			var dhx := (_heights[row_off + xp] - _heights[row_off + xm]) / two_m
			var dhz := (_heights[row_p + sx] - _heights[row_m + sx]) / two_m
			norms[vi] = Vector3(-dhx, 1.0, -dhz).normalized()
			uvs[vi] = Vector2(float(sx) * inv_x, float(sz) * inv_z)
	_mark_shore_cells(gx - 1, gz - 1, step)
	if _arg("shore-sub", "1") == "0":
		_shore_cell.fill(0)                       # the plain mesh, for the frame-time comparison and the pit test negative
		shore_cells_refined = 0
	indices.resize((gx - 1) * (gz - 1) * 6)
	var ii := 0
	for z: int in range(gz - 1):
		for x: int in range(gx - 1):
			if _shore_cell[z * _cells_x + x] != 0:
				continue                         # drawn by _add_shore_cells, refined
			var a := z * gx + x
			var b := a + 1
			var c := a + gx
			var d := c + 1
			indices[ii] = a; indices[ii + 1] = b; indices[ii + 2] = c
			indices[ii + 3] = b; indices[ii + 4] = d; indices[ii + 5] = c
			ii += 6
	indices.resize(ii)
	var shore: Array = _add_shore_cells(verts, norms, uvs, indices, inv_x, inv_z)
	verts = shore[0]
	norms = shore[1]
	uvs = shore[2]
	indices = shore[3]
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var t_mesh := ArrayMesh.new()
	t_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	terrain = MeshInstance3D.new()
	terrain.name = "XanaduSphereTerrain"
	terrain.mesh = t_mesh
	terrain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	terrain_mat = ShaderMaterial.new()
	terrain_mat.shader = GROUND_SHADER
	terrain_mat.set_shader_parameter("xs_world_span", Vector2(float(_nx - 1) * _m, float(_nz - 1) * _m))
	if norm_tex != null and climate_tex != null:
		terrain_mat.set_shader_parameter("xs_norm_tex", norm_tex)
		terrain_mat.set_shader_parameter("xs_climate_tex", climate_tex)
		terrain_mat.set_shader_parameter("has_xs_maps", true)
	if cb_coast_tex != null:
		terrain_mat.set_shader_parameter("cb_coast_tex", cb_coast_tex)
		terrain_mat.set_shader_parameter("has_coast_tex", true)

	# Bind 6-layer KGroundLayers PBR Texture2DArray ("xanadu" or default S4 layers)
	var kgl: Dictionary = KGroundLayersScript.load_set("xanadu")
	if kgl.has("albedo_arr") and kgl.has("nr_arr"):
		layer_albedo_arr = kgl["albedo_arr"] as Texture2DArray
		layer_nr_arr = kgl["nr_arr"] as Texture2DArray
		var tm: PackedFloat32Array = kgl.get("tile_ms", PackedFloat32Array()) as PackedFloat32Array
		if tm.size() >= 6:
			terrain_mat.set_shader_parameter("layer_tile_a", Vector3(tm[0], tm[1], tm[2]))
			terrain_mat.set_shader_parameter("layer_tile_b", Vector3(tm[3], tm[4], tm[5]))
	elif KGroundLayersScript.ensure_s4():
		layer_albedo_arr = KGroundLayersScript.albedo_arr
		layer_nr_arr = KGroundLayersScript.nr_arr
	if layer_albedo_arr != null and layer_nr_arr != null:
		terrain_mat.set_shader_parameter("layer_albedo_arr", layer_albedo_arr)
		terrain_mat.set_shader_parameter("layer_nr_arr", layer_nr_arr)
		terrain_mat.set_shader_parameter("has_layers", true)
	else:
		terrain_mat.set_shader_parameter("has_layers", false)

	# Pass subregion centers in local meters
	terrain_mat.set_shader_parameter("erehwon_xz", px_to_world(846.0, 1502.0))
	terrain_mat.set_shader_parameter("theodiga_xz", px_to_world(895.0, 1546.0))
	terrain_mat.set_shader_parameter("gihon_xz", px_to_world(948.0, 1598.0))
	terrain_mat.set_shader_parameter("opal_xz", px_to_world(1028.0, 1653.0))
	terrain_mat.set_shader_parameter("godshearth_xz", px_to_world(842.0, 1412.0))
	terrain_mat.set_shader_parameter("highrift_xz", px_to_world(1345.0, 1615.0))
	_sync_shader_uniforms()
	terrain.material_override = terrain_mat
	terrain_root.add_child(terrain)

	# The MultiMesh flora & lakeside village populator, on the host (not under terrain_root): it seats every instance on
	# drawn_height_at (the terrain mesh's triangles x vertical_exag) itself, so its houses and trees keep their own proportions (under terrain_root's
	# vertical_exag they stood 1.45x too tall); the Vertical Contrast slider re-seats it (repopulate)
	populator = PopulatorScript.new()
	populator.name = "XanaduSphereFloraAndVillages"
	populator.set("biome_patches_on", _arg("biome-patches", "") != "")
	add_child(populator)

	# Volumetric HeightMapShape3D collider (zero ConcavePolygonShape3D!)
	var hm_step := 4
	var hgx := int((_nx - 1) / hm_step) + 1
	var hgz := int((_nz - 1) / hm_step) + 1
	var hdata := PackedFloat32Array()
	hdata.resize(hgx * hgz)
	for z: int in range(hgz):
		var sz := mini(z * hm_step, _nz - 1)
		for x: int in range(hgx):
			var sx := mini(x * hm_step, _nx - 1)
			hdata[z * hgx + x] = _heights[sz * _nx + sx]
	var hshape := HeightMapShape3D.new()
	hshape.map_width = hgx
	hshape.map_depth = hgz
	hshape.map_data = hdata

	terrain_body = StaticBody3D.new()
	terrain_body.name = "TerrainHeightCollider"
	var col := CollisionShape3D.new()
	col.name = "HeightMapShape"
	col.shape = hshape
	var span_x := float((hgx - 1) * hm_step) * _m
	var span_z := float((hgz - 1) * hm_step) * _m
	col.scale = Vector3(float(hm_step) * _m, 1.0, float(hm_step) * _m)
	col.position = Vector3(span_x * 0.5, 0.0, span_z * 0.5)
	terrain_body.add_child(col)
	terrain_root.add_child(terrain_body)


func _build_water() -> void:
	# Fast contoured water ArrayMesh over all cells within +2,800 m of water; catch_bowl_water.gdshader
	# evaluates the smooth sub-meter KCOAST shoreline from pre-baked cb_coast_tex!
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	var step := 2
	for z: int in range(0, _nz - step, step):
		var z1 := mini(z + step, _nz - 1)
		for x: int in range(0, _nx - step, step):
			var x1 := mini(x + step, _nx - 1)
			var i00 := z * _nx + x
			var i10 := z * _nx + x1
			var i01 := z1 * _nx + x
			var i11 := z1 * _nx + x1
			if _coast_c[i00] > 2800.0 and _coast_c[i10] > 2800.0 and _coast_c[i01] > 2800.0 and _coast_c[i11] > 2800.0:
				continue
			var x0f := float(x) * _m
			var x1f := float(x1) * _m
			var z0f := float(z) * _m
			var z1f := float(z1) * _m
			var y00 := _wlevels[i00]
			var y10 := _wlevels[i10]
			var y01 := _wlevels[i01]
			var y11 := _wlevels[i11]
			var d00 := maxf(0.0, y00 - _heights[i00])
			var d10 := maxf(0.0, y10 - _heights[i10])
			var d01 := maxf(0.0, y01 - _heights[i01])
			var d11 := maxf(0.0, y11 - _heights[i11])
			var p00 := Vector3(x0f, y00, z0f)
			var p10 := Vector3(x1f, y10, z0f)
			var p01 := Vector3(x0f, y01, z1f)
			var p11 := Vector3(x1f, y11, z1f)
			var u00 := Vector2(d00, _coast_c[i00])
			var u10 := Vector2(d10, _coast_c[i10])
			var u01 := Vector2(d01, _coast_c[i01])
			var u11 := Vector2(d11, _coast_c[i11])
			verts.append(p00); verts.append(p10); verts.append(p01)
			verts.append(p10); verts.append(p11); verts.append(p01)
			uvs.append(u00); uvs.append(u10); uvs.append(u01)
			uvs.append(u10); uvs.append(u11); uvs.append(u01)
			for _k: int in range(6):
				norms.append(Vector3.UP)
				cols.append(Color.WHITE)
	if verts.is_empty():
		return
	var arrs := []
	arrs.resize(Mesh.ARRAY_MAX)
	arrs[Mesh.ARRAY_VERTEX] = verts
	arrs[Mesh.ARRAY_NORMAL] = norms
	arrs[Mesh.ARRAY_TEX_UV] = uvs
	arrs[Mesh.ARRAY_COLOR] = cols
	var w_mesh := ArrayMesh.new()
	w_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrs)

	water_mesh = MeshInstance3D.new()
	water_mesh.name = "XanaduSphereWater"
	water_mesh.mesh = w_mesh
	water_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_mat = ShaderMaterial.new()
	water_mat.shader = WATER_SHADER
	water_mat.set_shader_parameter("cb_world_span", Vector2(float(_nx - 1) * _m, float(_nz - 1) * _m))
	water_mat.set_shader_parameter("cb_grid_dims", Vector2(float(_nx), float(_nz)))
	water_mat.set_shader_parameter("cb_coast_dims", Vector2(float(_nx), float(_nz)))
	water_mat.set_shader_parameter("cb_frame_from_model", true)   # (game mode draws the sphere at -origin: the coast and climate maps stay in its frame; off, the water read the coast 194 km away and discarded the lake)
	water_mat.set_shader_parameter("salt_below_y", -1.0e9)   # (the sphere's lakes are fresh: not the Catch Bowl's salt palette)
	if cb_coast_tex != null:
		water_mat.set_shader_parameter("cb_coast_tex", cb_coast_tex)
		water_mat.set_shader_parameter("has_coast_tex", true)
	if climate_tex != null:
		water_mat.set_shader_parameter("cb_climate_tex", climate_tex)
		water_mat.set_shader_parameter("has_cb_maps", true)
	water_mesh.material_override = water_mat
	terrain_root.add_child(water_mesh)


func _strip_trimesh_and_optimize(node: Node, vis_end: float = 180000.0) -> void:
	for ch: Node in node.get_children():
		if ch is CollisionShape3D and (ch as CollisionShape3D).shape is ConcavePolygonShape3D:
			ch.queue_free()
			continue
		if ch is MeshInstance3D:
			var mi := ch as MeshInstance3D
			mi.visibility_range_end = vis_end
			mi.visibility_range_end_margin = 15000.0
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_strip_trimesh_and_optimize(ch, vis_end)


func _load_glb_template(glb_path: String) -> Node3D:
	if _glb_templates.has(glb_path):
		return _glb_templates[glb_path] as Node3D
	if not FileAccess.file_exists(glb_path):
		return null
	var bytes := FileAccess.get_file_as_bytes(glb_path)
	if bytes.is_empty():
		return null
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_buffer(bytes, "", state) != OK:
		return null
	var gen := doc.generate_scene(state)
	if not (gen is Node3D):
		if gen != null:
			gen.free()
		return null
	var n3 := gen as Node3D
	_strip_trimesh_and_optimize(n3, 180000.0)
	_glb_templates[glb_path] = n3
	return n3


func ensure_subregion_setpieces(sub_id: String) -> int:
	if setpieces_root == null:
		return 0
	# Hide distant subregion buckets so only active subregion setpieces incur draw calls
	for sid_key: String in _spawned_subregions.keys():
		var bucket: Node3D = _spawned_subregions[sid_key] as Node3D
		if bucket != null:
			bucket.visible = (sid_key == sub_id)
	if _spawned_subregions.has(sub_id):
		return (_spawned_subregions[sub_id] as Node3D).get_child_count()

	var bucket := Node3D.new()
	bucket.name = ("Setpieces_" + sub_id).validate_node_name()
	setpieces_root.add_child(bucket)
	_spawned_subregions[sub_id] = bucket
	var count := 0
	for lm: Dictionary in _landmark_defs:
		if String(lm.get("sub", "")) != sub_id:
			continue
		var tmpl := _load_glb_template(String(lm["glb"]))
		if tmpl == null:
			continue
		var inst := tmpl.duplicate() as Node3D
		if inst == null:
			continue
		inst.name = String(lm["id"]).validate_node_name()
		var pxa: Array = lm["px"] as Array
		var wxz := px_to_world(float(pxa[0]), float(pxa[1]))
		var wy := raw_height_at(wxz.x, wxz.y)
		inst.position = Vector3(wxz.x, wy + 12.0, wxz.y)
		inst.scale = Vector3.ONE * float(lm["scale"])
		inst.rotation_degrees.y = float(lm["yaw"])
		bucket.add_child(inst)
		count += 1
	return count


func _build_setpieces_and_routes() -> void:
	setpieces_root = Node3D.new()
	setpieces_root.name = "DeliveredSetpieces"
	terrain_root.add_child(setpieces_root)

	# Delivered GLB hero setpieces indexed by subregion for lazy zero-stall streaming
	_landmark_defs = [
		# 1. Xanadu: Erehwon, Theodiga Cascades, Lake Gihon
		{"sub": "erehwon_vale", "glb": "res://data/vehicles/xanadu_palanquin.glb", "id": "ErehwonPalanquin", "px": [846.0, 1502.0], "scale": 140.0, "yaw": 24.0},
		{"sub": "erehwon_vale", "glb": "res://data/xanadu/azure_dream_shutter_and_cot.glb", "id": "ErehwonDreamHall", "px": [852.0, 1508.0], "scale": 160.0, "yaw": 12.0},
		{"sub": "theodiga_cascades", "glb": "res://data/xanadu/theodiga_great_prayer_wheel.glb", "id": "TheodigaPrayerWheel", "px": [895.0, 1546.0], "scale": 180.0, "yaw": 45.0},
		{"sub": "theodiga_cascades", "glb": "res://data/xanadu/flashing_eye_heliograph.glb", "id": "TheodigaHeliograph", "px": [902.0, 1552.0], "scale": 150.0, "yaw": -30.0},
		{"sub": "gihon_basin", "glb": "res://data/xanadu/gihon_fifth_bullion_scale.glb", "id": "GihonBullionScale", "px": [924.0, 1584.0], "scale": 180.0, "yaw": 0.0},
		{"sub": "gihon_basin", "glb": "res://data/xanadu/gihon_qud_coin_press.glb", "id": "GihonCoinPress", "px": [930.0, 1588.0], "scale": 160.0, "yaw": 60.0},
		{"sub": "gihon_basin", "glb": "res://data/xanadu/beacon_shutter_searchlight.glb", "id": "GihonWestWatchBeacon", "px": [878.0, 1598.0], "scale": 170.0, "yaw": -80.0},
		# 2. Opal Valley
		{"sub": "opal_valley", "glb": "res://data/xanadu/xanadu_oidong_trailside_kit.glb", "id": "OpalValleyTrailKit", "px": [962.0, 1470.0], "scale": 120.0, "yaw": 15.0},
		# 3. Oidong Valley (Longsong & Strongbow)
		{"sub": "oidong_valley", "glb": "res://data/oidong/longsong_cham_stage.glb", "id": "LongsongChamStage", "px": [1042.0, 1510.0], "scale": 150.0, "yaw": 30.0},
		{"sub": "oidong_valley", "glb": "res://data/oidong/longsong_krator_map_table.glb", "id": "OidongMapTable", "px": [1034.0, 1518.0], "scale": 140.0, "yaw": -15.0},
		# 4. Twins Pass
		{"sub": "twins_pass", "glb": "res://data/catch_bowl/twins_passes_compounds.glb", "id": "TwinsPassCompounds", "px": [1095.0, 1368.0], "scale": 95.0, "yaw": 18.0},
		{"sub": "twins_pass", "glb": "res://data/catch_bowl/twins_sinter_weighbridge_rig.glb", "id": "TwinsWeighbridge", "px": [1102.0, 1374.0], "scale": 135.0, "yaw": 40.0},
		{"sub": "twins_pass", "glb": "res://data/catch_bowl/twins_red_cistern_portcullis_rig.glb", "id": "TwinsRedCistern", "px": [1088.0, 1362.0], "scale": 130.0, "yaw": -20.0},
		# 5. God's Hearth (geothermal setpieces)
		{"sub": "godshearth", "glb": "res://data/catch_bowl/twins_sinter_weighbridge_rig.glb", "id": "GodsHearthSinterStation", "px": [1134.0, 1424.0], "scale": 155.0, "yaw": 10.0},
		{"sub": "godshearth", "glb": "res://data/xanadu/beacon_shutter_searchlight.glb", "id": "GodsHearthThermalBeacon", "px": [1142.0, 1430.0], "scale": 150.0, "yaw": 75.0},
		# 6. The Catch (oases & salt works setpieces)
		{"sub": "the_catch", "glb": "res://data/catch_bowl/catch_oases_and_stops_compounds.glb", "id": "CatchOasesCompounds", "px": [1185.0, 1356.0], "scale": 95.0, "yaw": 0.0},
		{"sub": "the_catch", "glb": "res://data/catch_bowl/catch_bitta_alkali_ash_leach_mill.glb", "id": "CatchAlkaliMill", "px": [1192.0, 1364.0], "scale": 135.0, "yaw": 35.0},
		{"sub": "the_catch", "glb": "res://data/catch_bowl/dasri_saqiya_salt_rake_rig.glb", "id": "CatchSaqiyaSaltRig", "px": [1176.0, 1348.0], "scale": 135.0, "yaw": -45.0},
	]

	# Trade & river route ribbons (ArrayMesh line strips, 5 draw calls total)
	routes_root = Node3D.new()
	routes_root.name = "TradeAndRiverRoutes"
	terrain_root.add_child(routes_root)
	var route_shader := Shader.new()
	route_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 line_col : source_color = vec3(0.95, 0.76, 0.34);
void fragment() {
	ALBEDO = line_col;
	ALPHA = 0.88;
}
"""
	for rt_any: Variant in (meta.get("routes", []) as Array):
		if not (rt_any is Dictionary):
			continue
		var rt: Dictionary = rt_any as Dictionary
		var pts_px: Array = rt.get("pts", rt.get("pts_px", [])) as Array
		if pts_px.size() < 2:
			continue
		var lverts := PackedVector3Array()
		for p_any: Variant in pts_px:
			var p: Array = p_any as Array
			var wp := px_to_world(float(p[0]), float(p[1]))
			var wy := raw_height_at(wp.x, wp.y) + 160.0
			lverts.append(Vector3(wp.x, wy, wp.y))
		var larr := []
		larr.resize(Mesh.ARRAY_MAX)
		larr[Mesh.ARRAY_VERTEX] = lverts
		var lmesh := ArrayMesh.new()
		lmesh.add_surface_from_arrays(Mesh.PRIMITIVE_LINE_STRIP, larr)
		var mi := MeshInstance3D.new()
		mi.name = ("Route_" + String(rt.get("id", "route"))).validate_node_name()
		mi.mesh = lmesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sm := ShaderMaterial.new()
		sm.shader = route_shader
		var is_river := String(rt.get("kind", "")) == "river"
		sm.set_shader_parameter("line_col", Color(0.26, 0.84, 0.92) if is_river else Color(0.96, 0.78, 0.36))
		mi.material_override = sm
		routes_root.add_child(mi)


func _build_caravans_and_watercraft() -> void:
	# Rigged trade caravans along the Erehwon-Theodiga-Gihon-Oidong-Twins-Catch trunk road
	caravans = KratorCaravanSpawner.new()
	caravans.name = "XanaduSphereCaravans"
	terrain_root.add_child(caravans)

	_caravan_pts.clear()
	_caravan_cum.clear()
	_caravan_total_len = 0.0
	for px_pt: Array in [[846.0, 1502.0], [895.0, 1546.0], [924.0, 1584.0], [1038.0, 1512.0], [1095.0, 1368.0], [1185.0, 1356.0]]:
		var wp := px_to_world(float(px_pt[0]), float(px_pt[1]))
		var p3 := Vector3(wp.x, raw_height_at(wp.x, wp.y) + 25.0, wp.y)
		if _caravan_pts.size() > 0:
			_caravan_total_len += _caravan_pts[_caravan_pts.size() - 1].distance_to(p3)
		_caravan_pts.append(p3)
		_caravan_cum.append(_caravan_total_len)

	var caravan_specs := [
		{"species": "pack-glyptodont", "slots": ["Slot_Tack_XanaduHeavyVault"], "start_t": 0.06, "speed": 650.0, "scale": 110.0},
		{"species": "bactrian-camel", "slots": ["Slot_Tack_XanaduCaravan"], "start_t": 0.38, "speed": 780.0, "scale": 110.0},
		{"species": "yak", "slots": ["Slot_Tack_XanaduSilkTea"], "start_t": 0.68, "speed": 720.0, "scale": 110.0},
	]
	for cs: Dictionary in caravan_specs:
		var spawned: Dictionary = caravans.spawn_fauna(String(cs["species"]), cs["slots"] as Array)
		var froot: Node3D = spawned.get("root") as Node3D
		if froot == null:
			continue
		_strip_trimesh_and_optimize(froot, 180000.0)
		froot.scale = Vector3.ONE * float(cs["scale"])
		caravans.add_child(froot)
		var ap: AnimationPlayer = spawned.get("anim_player") as AnimationPlayer
		var mc := String(spawned.get("move_clip", "walk"))
		if ap != null and ap.has_animation(mc):
			ap.play(mc)
		_caravan_units.append({
			"root": froot,
			"ap": ap,
			"dist_m": float(cs["start_t"]) * _caravan_total_len,
			"speed_mps": float(cs["speed"]),
		})
	_step_caravans(0.0)

	# Lake Erehwon & Lake Gihon cultural watercraft splines
	var ere_c := px_to_world(846.0, 1502.0)
	var ere_y := raw_height_at(ere_c.x, ere_c.y) + 45.0
	watercraft_erehwon = KratorWatercraftSpline.new()
	watercraft_erehwon.name = "LakeErehwonFleet"
	terrain_root.add_child(watercraft_erehwon)
	watercraft_erehwon.setup({
		"closed": true,
		"water_y": ere_y,
		"waypoints": PackedVector3Array([
			Vector3(ere_c.x - 16000.0, ere_y, ere_c.y - 12000.0),
			Vector3(ere_c.x + 18000.0, ere_y, ere_c.y - 14000.0),
			Vector3(ere_c.x + 22000.0, ere_y, ere_c.y + 15000.0),
			Vector3(ere_c.x - 14000.0, ere_y, ere_c.y + 16000.0),
		]),
		"vessels": [
			{"id": "erehwon_barge_1", "hull_id": "xanaduCarrack", "speed_mps": 320.0, "start_t": 0.1},
			{"id": "erehwon_barge_2", "hull_id": "xanaduCarrack", "speed_mps": 280.0, "start_t": 0.6},
		],
	})

	var gih_c := px_to_world(924.0, 1584.0)
	var gih_y := raw_height_at(gih_c.x, gih_c.y) + 45.0
	watercraft_gihon = KratorWatercraftSpline.new()
	watercraft_gihon.name = "LakeGihonFleet"
	terrain_root.add_child(watercraft_gihon)
	watercraft_gihon.setup({
		"closed": true,
		"water_y": gih_y,
		"waypoints": PackedVector3Array([
			Vector3(gih_c.x - 18000.0, gih_y, gih_c.y - 10000.0),
			Vector3(gih_c.x + 16000.0, gih_y, gih_c.y - 12000.0),
			Vector3(gih_c.x + 14000.0, gih_y, gih_c.y + 14000.0),
			Vector3(gih_c.x - 16000.0, gih_y, gih_c.y + 12000.0),
		]),
		"vessels": [
			{"id": "gihon_mint_barge", "hull_id": "xanaduCarrack", "speed_mps": 300.0, "start_t": 0.25},
		],
	})


func _build_polities_and_diplomacy() -> void:
	world_polities = KSimWorldPolities.build_canonical_world()
	polity_hud = KSimPolityHud.new()
	polity_hud.name = "XanaduSpherePolityHud"
	add_child(polity_hud)
	polity_hud.setup(world_polities, active_polity_id, true)


## dev mode / game mode (krator/game_mode.gd): the tuner, the polity HUD and the coarse-scale markers (the 110x
## caravans, the watercraft) are dev; the party's HUD and camera are game. The sim (xs_world_sim.gd) and the party step
## in both. The party is stood at `start_town` the first time game mode is entered (or at once with --mode=game)
func _build_game_mode() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			start_town = a.trim_prefix("--town=")
	towns = XsTowns.table(self)         # 01's towns.json when the checkout has it, else the stand-in
	world_sim = XsWorldSim.new()
	add_child(world_sim)
	world_sim.call("setup", world_polities, towns, Callable(self, "px_to_world"))
	xs_party = XsParty.new()
	add_child(xs_party)
	xs_party.call("setup", self, world_sim, towns)
	world_sim.set("party_ctx", Callable(xs_party, "encounter_ctx"))   # (the danger rule's party: size, stealth, speed)
	var dev: Array = [hud_layer, polity_hud]
	if caravans != null:
		dev.append(caravans)
	for w: Node in [watercraft_erehwon, watercraft_gihon]:
		if w != null:
			dev.append(w)
	# the shared clock control (krator/game_clock.gd, D12): pause, normal and faster, a fight capped; the world below steps
	# through it in both modes, and the party's events (an encounter, an arrival, a stop) drop it back
	var xp := xs_party
	game_mode = KGameMode.attach(self, {"dev": dev, "game": [xs_party.get("hud")], "dev_camera": cam,
		"game_camera": xs_party.get("cam"), "on_change": _on_mode,
		"clock": {}})
	game_clock = game_mode.clock
	game_clock.cap_fn = func() -> float: return game_clock.fight_cap if not (xp.get("fight") as Dictionary).is_empty() else INF
	xs_party.set("clock", game_clock)
	# hitching a ride: the lake ferry (xsphere/xs_ride.gd), from the towns with a quay on Lake Erehwon
	xs_party.call("use_ride", XsRide.lake_ferry(self, towns))
	# the whole sphere on M in both modes (krator/region_map.gd): the camera's in dev mode, the party's in game mode
	var ms: RefCounted = preload("res://xsphere/xs_region_map.gd").new()
	ms.set("sphere", self)
	region_map = preload("res://krator/region_map.gd").attach(self, func() -> RefCounted: return ms)


## one step of the world's time: the sim and the party (krator/game_clock.gd calls it in sub-steps)
func step_world(d: float) -> void:
	if world_sim != null:
		world_sim.call("step", d)
	if xs_party != null:
		xs_party.call("step", d)


## the populator's far-field lakeside villages (krator/xanadu_sphere_populator.gd: boxes 180-320 m across, on the
## unscaled height) are a view from afar: at the party's eye one wall fills the frame (the ferry's bow shot at the
## Erehwon quay). Hidden in game mode until 01 brings them to house scale on the drawn ground (the coordinator,
## 2026-12-04); `game_villages` on draws them in game mode again (turn it on when that lands). Dev mode always draws them
var game_villages := false
const VILLAGE_NODES := ["Villages_Walls", "Villages_Roofs", "Villages_Jetties"]


func _show_villages() -> void:
	if populator == null:
		return
	var game := game_mode != null and game_mode.is_game()
	for n: String in VILLAGE_NODES:
		var mm := populator.find_child(n, false, false) as Node3D
		if mm != null:
			mm.visible = not game or game_villages


func _on_mode(game: bool) -> void:
	if game and not bool(xs_party.get("spawned")):
		var row := XsTowns.find(towns, start_town)
		if row.is_empty():
			row = XsTowns.find(towns, "s57bkv9741")
		xs_party.call("spawn_at", row)
	xs_party.call("draw_near", game)
	_drag_look = false
	_show_villages.call_deferred()


func _build_camera() -> void:
	cam = Camera3D.new()
	cam.name = "XanaduSphereCamera"
	cam.near = 25.0
	cam.far = 1600000.0
	cam.fov = 58.0
	cam.current = true
	add_child(cam)


func _build_tuner_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.name = "XanaduSphereHUD"
	hud_layer.layer = 12
	add_child(hud_layer)

	# Top compact status bar
	var top_bar := PanelContainer.new()
	top_bar.anchor_left = 0.0
	top_bar.anchor_right = 1.0
	top_bar.offset_left = 12.0
	top_bar.offset_right = -12.0
	top_bar.offset_top = 8.0
	top_bar.offset_bottom = 42.0
	var top_style := StyleBoxFlat.new()
	top_style.bg_color = Color(0.06, 0.08, 0.11, 0.84)
	top_style.border_color = Color(0.75, 0.62, 0.34, 0.80)
	top_style.set_border_width_all(1)
	top_style.set_corner_radius_all(4)
	top_style.set_content_margin_all(6)
	top_bar.add_theme_stylebox_override("panel", top_style)
	hud_layer.add_child(top_bar)

	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 8)
	top_bar.add_child(top_hb)

	var btn_gal_xs := Button.new()
	btn_gal_xs.text = "<< Gallery (F2)"
	btn_gal_xs.pressed.connect(func() -> void:
		if ResourceLoader.exists("res://home.tscn"):
			get_tree().change_scene_to_file("res://home.tscn")
	)
	top_hb.add_child(btn_gal_xs)

	status_lbl = Label.new()
	status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_lbl.text = "XANADU SPHERE (6 Polygons) | [T] Tuner  [P] Trade & Diplomacy  [V] Walk/Fly  [WASD+RMB] Fly"
	status_lbl.add_theme_color_override("font_color", Color(0.95, 0.88, 0.68))
	top_hb.add_child(status_lbl)

	var btn_sc_xs := MenuButton.new()
	btn_sc_xs.name = "ShortcutsMenu"
	btn_sc_xs.text = "Shortcuts ▾"
	btn_sc_xs.flat = false
	var pop_xs := btn_sc_xs.get_popup()
	pop_xs.add_separator("XANADU SPHERE SHORTCUTS")
	pop_xs.add_item("Toggle Subregion Tuner Drawer   [T]", 1)
	pop_xs.add_item("Governance, Trade & Diplomacy   [P]", 2)
	pop_xs.add_item("Toggle Low-Skim Walk / Free-Fly   [V]", 3)
	pop_xs.add_item("Toggle Party / Dev Mode   [F9]", 4)
	pop_xs.add_item("Hide / Restore HUD Chrome   [H]", 5)
	pop_xs.add_item("Return to Worlds Gallery   [F2]", 6)
	pop_xs.id_pressed.connect(func(pid: int) -> void:
		match pid:
			1:
				if tuner_panel != null:
					tuner_panel.visible = not tuner_panel.visible
			2:
				if polity_hud != null:
					polity_hud.toggle_panel()
			3:
				walk_mode = not walk_mode
			4:
				if game_mode != null:
					game_mode.toggle()
			5:
				hud_layer.visible = not hud_layer.visible
			6:
				if ResourceLoader.exists("res://home.tscn"):
					get_tree().change_scene_to_file("res://home.tscn")
	)
	top_hb.add_child(btn_sc_xs)

	# Right-side Live Subregion Look & Terrain Tuner drawer ([T])
	tuner_panel = PanelContainer.new()
	tuner_panel.name = "SubregionTunerDrawer"
	tuner_panel.anchor_left = 1.0
	tuner_panel.anchor_right = 1.0
	tuner_panel.anchor_top = 0.0
	tuner_panel.anchor_bottom = 1.0
	tuner_panel.offset_left = -396.0
	tuner_panel.offset_right = -12.0
	tuner_panel.offset_top = 50.0
	tuner_panel.offset_bottom = -12.0
	var pstyle := StyleBoxFlat.new()
	pstyle.bg_color = Color(0.06, 0.07, 0.10, 0.88)
	pstyle.border_color = Color(0.54, 0.72, 0.82, 0.85)
	pstyle.set_border_width_all(2)
	pstyle.set_corner_radius_all(6)
	pstyle.set_content_margin_all(10)
	tuner_panel.add_theme_stylebox_override("panel", pstyle)
	hud_layer.add_child(tuner_panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tuner_panel.add_child(scroll)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 6)
	scroll.add_child(vb)

	var hdr := Label.new()
	hdr.text = "SUBREGION LOOK & TERRAIN TUNER [T]"
	hdr.add_theme_color_override("font_color", Color(0.68, 0.90, 0.98))
	vb.add_child(hdr)

	vibe_lbl = Label.new()
	vibe_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vibe_lbl.add_theme_color_override("font_color", Color(0.86, 0.88, 0.92))
	vb.add_child(vibe_lbl)

	# 8 Subregion Quick-Fly grid
	var sub_grid := GridContainer.new()
	sub_grid.columns = 2
	sub_grid.add_theme_constant_override("h_separation", 4)
	sub_grid.add_theme_constant_override("v_separation", 4)
	vb.add_child(sub_grid)
	for sr_any: Variant in (meta.get("subregions", []) as Array):
		if not (sr_any is Dictionary):
			continue
		var sr: Dictionary = sr_any as Dictionary
		var sid := String(sr.get("id", ""))
		var b := Button.new()
		b.text = String(sr.get("name", sid)).split("(")[0].strip_edges()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(Callable(self, "fly_to_subregion").bind(sid))
		sub_grid.add_child(b)

	# Live Sliders
	_sl_vexag = _add_slider(vb, "Vertical Contrast", 0.5, 3.0, vertical_exag, 0.05, func(v: float) -> void:
		vertical_exag = v
		if terrain_root != null:
			terrain_root.scale = Vector3(1.0, vertical_exag, 1.0)
		_sync_shader_uniforms()
		if populator != null:
			populator.call("repopulate", self)
	)
	_sl_sat = _add_slider(vb, "Dream Saturation", 0.6, 1.85, dream_saturation, 0.02, func(v: float) -> void:
		dream_saturation = v
		_sync_shader_uniforms()
	)
	_sl_alpen = _add_slider(vb, "Snow Alpenglow", 0.0, 1.25, alpenglow_strength, 0.02, func(v: float) -> void:
		alpenglow_strength = v
		_sync_shader_uniforms()
	)
	_sl_terrace = _add_slider(vb, "Theodiga Terraces", 0.0, 1.4, terrace_strength, 0.02, func(v: float) -> void:
		terrace_strength = v
		_sync_shader_uniforms()
	)
	_sl_dim = _add_slider(vb, "Outside Polygon Dim", 0.0, 0.80, outside_dim, 0.02, func(v: float) -> void:
		outside_dim = v
		_sync_shader_uniforms()
	)
	_sl_hour = _add_slider(vb, "Sun Hour", 5.5, 20.5, sun_hour, 0.1, func(v: float) -> void:
		sun_hour = v
		if sky_node != null:
			sky_node.hour = sun_hour
			if sky_node.has_method("apply"):
				sky_node.call("apply")
	)

	# Weather row
	var w_lbl := Label.new()
	w_lbl.text = "Atmosphere & Weather"
	w_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.48))
	vb.add_child(w_lbl)
	var w_grid := GridContainer.new()
	w_grid.columns = 3
	vb.add_child(w_grid)
	for wk: String in ["clear", "mist", "alpenglow", "monsoon", "thermal", "dust"]:
		var wb := Button.new()
		wb.text = wk.capitalize()
		wb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wb.pressed.connect(Callable(self, "set_weather").bind(wk))
		w_grid.add_child(wb)

	# Polity & Diplomacy selector (links directly to KSimPolityHud [P])
	var p_lbl := Label.new()
	p_lbl.text = "Active Polity (Trade & Diplomacy [P])"
	p_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.48))
	vb.add_child(p_lbl)
	var p_row := HBoxContainer.new()
	vb.add_child(p_row)
	polity_opt = OptionButton.new()
	polity_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for pid: String in POLITY_IDS:
		var pf: KSimFaction = world_polities.factions.get(pid) as KSimFaction
		polity_opt.add_item(pf.display_name if pf != null else pid)
	polity_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < POLITY_IDS.size():
			select_polity(POLITY_IDS[idx])
	)
	p_row.add_child(polity_opt)
	var btn_pol := Button.new()
	btn_pol.text = "Open [P]"
	btn_pol.pressed.connect(func() -> void:
		if polity_hud != null:
			polity_hud.toggle_panel()
	)
	p_row.add_child(btn_pol)

	# Enter 1:1 Playable Settlement selector
	var s_lbl := Label.new()
	s_lbl.text = "Enter 1:1 Settlement Scene"
	s_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.48))
	vb.add_child(s_lbl)
	var s_row := HBoxContainer.new()
	vb.add_child(s_row)
	scene_opt = OptionButton.new()
	scene_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for sc: Dictionary in PLAYABLE_SCENES:
		scene_opt.add_item(String(sc["label"]))
	s_row.add_child(scene_opt)
	var btn_go := Button.new()
	btn_go.text = "Enter"
	btn_go.pressed.connect(func() -> void:
		var idx := scene_opt.selected
		if idx >= 0 and idx < PLAYABLE_SCENES.size():
			var path := String(PLAYABLE_SCENES[idx]["scene"])
			if ResourceLoader.exists(path):
				get_tree().change_scene_to_file(path)
	)
	s_row.add_child(btn_go)

	# Save tuning button
	var btn_save := Button.new()
	btn_save.text = "Save Tuned Look JSON"
	btn_save.pressed.connect(Callable(self, "save_tuning_preset"))
	vb.add_child(btn_save)


func _add_slider(parent: Node, title: String, lo: float, hi: float, init_val: float, step_v: float, cb: Callable) -> HSlider:
	var l := Label.new()
	l.text = "%s: %.2f" % [title, init_val]
	parent.add_child(l)
	var sl := HSlider.new()
	sl.min_value = lo
	sl.max_value = hi
	sl.step = step_v
	sl.value = init_val
	sl.value_changed.connect(func(v: float) -> void:
		l.text = "%s: %.2f" % [title, v]
		cb.call(v)
	)
	parent.add_child(sl)
	return sl


func _sync_shader_uniforms() -> void:
	if terrain_mat == null:
		return
	terrain_mat.set_shader_parameter("dream_saturation", dream_saturation)
	terrain_mat.set_shader_parameter("alpenglow_strength", alpenglow_strength)
	terrain_mat.set_shader_parameter("terrace_strength", terrace_strength)
	terrain_mat.set_shader_parameter("outside_dim", outside_dim)
	terrain_mat.set_shader_parameter("vertical_exag", vertical_exag)
	terrain_mat.set_shader_parameter("subregion_tint", Vector3(subregion_tint.r, subregion_tint.g, subregion_tint.b))


func select_polity(pid: String) -> void:
	active_polity_id = pid
	if polity_hud != null:
		polity_hud.switch_settlement(pid)


func set_weather(kind: String) -> void:
	current_weather = kind
	if fx != null and fx.has_method("set_kind"):
		var mapped := "clear"
		match kind:
			"mist": mapped = "haze"
			"alpenglow": mapped = "clear"
			"monsoon": mapped = "storm"
			"thermal": mapped = "haze"
			"dust": mapped = "dust"
			_: mapped = "clear"
		fx.set_kind(mapped)
	if kind == "alpenglow":
		sun_hour = 17.6
		alpenglow_strength = 0.72
		if _sl_hour != null:
			_sl_hour.value = sun_hour
		if _sl_alpen != null:
			_sl_alpen.value = alpenglow_strength
		_sync_shader_uniforms()


func fly_to_subregion(sub_id: String) -> bool:
	for sr_any: Variant in (meta.get("subregions", []) as Array):
		if not (sr_any is Dictionary):
			continue
		var sr: Dictionary = sr_any as Dictionary
		if String(sr.get("id", "")) == sub_id:
			active_subregion_id = sub_id
			var cpx: Array = sr.get("center_px", [960, 1540]) as Array
			var wp := px_to_world(float(cpx[0]), float(cpx[1]))
			var wy := height_at(wp.x, wp.y)
			if cam != null:
				if sub_id == "erehwon_vale":
					# Dramatic Lake Atitlán lakeshore overlook: low over sapphire water facing the volcanic cones & lakeside village
					var eye_xz := px_to_world(856.0, 1516.0)
					var tgt_xz := px_to_world(838.0, 1490.0)
					var eye_y := maxf(height_at(eye_xz.x, eye_xz.y), wy) + 3400.0
					cam.global_position = Vector3(eye_xz.x, eye_y, eye_xz.y)
					cam.look_at(Vector3(tgt_xz.x, wy + 1600.0, tgt_xz.y), Vector3.UP)
				else:
					cam.global_position = Vector3(wp.x + 18000.0, wy + 11000.0, wp.y + 24000.0)
					cam.look_at(Vector3(wp.x, wy + 900.0, wp.y), Vector3.UP)
				cam_yaw = cam.rotation.y
				cam_pitch = cam.rotation.x
			dream_saturation = float(sr.get("dream_sat", 1.26))
			alpenglow_strength = float(sr.get("alpenglow", 0.48))
			var tint_arr: Array = sr.get("tint", [1.0, 1.0, 1.0]) as Array
			subregion_tint = Color(float(tint_arr[0]), float(tint_arr[1]), float(tint_arr[2]))
			if _sl_sat != null:
				_sl_sat.value = dream_saturation
			if _sl_alpen != null:
				_sl_alpen.value = alpenglow_strength
			_sync_shader_uniforms()
			if vibe_lbl != null:
				vibe_lbl.text = "%s\n%s" % [String(sr.get("name", sub_id)), String(sr.get("vibe", ""))]
			# Auto-sync polity drawer to subregion's primary polity
			var sub_to_polity := {
				"erehwon_vale": "erewhon",
				"theodiga_cascades": "theodiga_city",
				"gihon_basin": "gihon",
				"opal_valley": "lightwall",
				"oidong_valley": "strongbow",
				"high_rift": "longsong_monastery",
				"twins_pass": "twins_pass",
				"godshearth": "godshearth_camp",
				"the_catch": "twins_pass",
			}
			if sub_to_polity.has(sub_id):
				var pid := String(sub_to_polity[sub_id])
				select_polity(pid)
				if polity_opt != null:
					var pi := POLITY_IDS.find(pid)
					if pi >= 0:
						polity_opt.select(pi)
			ensure_subregion_setpieces(sub_id)
			if populator != null:
				var rad_m := float(sr.get("radius_px", 56.0)) * _m * 0.72
				populator.populate_subregion(self, sub_id, wp, rad_m)
				_show_villages()
			return true
	return false


func save_tuning_preset() -> String:
	var out := {
		"subregion": active_subregion_id,
		"vertical_exag": vertical_exag,
		"dream_saturation": dream_saturation,
		"alpenglow_strength": alpenglow_strength,
		"terrace_strength": terrace_strength,
		"outside_dim": outside_dim,
		"sun_hour": sun_hour,
		"weather": current_weather,
		"subregion_tint": [subregion_tint.r, subregion_tint.g, subregion_tint.b],
	}
	var path := "user://xanadu_sphere_tuning.json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(out, "  "))
		f.close()
		if status_lbl != null:
			status_lbl.text = "Saved tuning preset -> " + path
	return path


func _unhandled_input(event: InputEvent) -> void:
	if game_mode != null and game_mode.is_game():
		if event is InputEventKey and (event as InputEventKey).pressed and (event as InputEventKey).keycode == KEY_F2:
			if ResourceLoader.exists("res://home.tscn"):
				get_tree().change_scene_to_file("res://home.tscn")
		elif xs_party != null and bool(xs_party.call("handle_input", event)):
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc := (event as InputEventKey).keycode
		if kc == KEY_T and tuner_panel != null:
			tuner_panel.visible = not tuner_panel.visible
		elif kc == KEY_P and polity_hud != null:
			polity_hud.toggle_panel()
		elif kc == KEY_V:
			walk_mode = not walk_mode
		elif kc == KEY_H and hud_layer != null:
			hud_layer.visible = not hud_layer.visible
		elif kc == KEY_F2:
			if ResourceLoader.exists("res://home.tscn"):
				get_tree().change_scene_to_file("res://home.tscn")
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_drag_look = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			fly_speed = clampf(fly_speed * 1.25, 120.0, 120000.0)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			fly_speed = clampf(fly_speed * 0.80, 120.0, 120000.0)
	elif event is InputEventMouseMotion and _drag_look and cam != null:
		var rel := (event as InputEventMouseMotion).relative
		cam_yaw -= rel.x * 0.0045
		cam_pitch = clampf(cam_pitch - rel.y * 0.0045, -1.45, 1.45)
		cam.rotation = Vector3(cam_pitch, cam_yaw, 0.0)


func _sample_caravan_pos(dist_m: float) -> Dictionary:
	if _caravan_pts.size() < 2 or _caravan_total_len <= 0.0:
		return {"pos": Vector3.ZERO, "fwd": Vector3.FORWARD}
	var d := fposmod(dist_m, _caravan_total_len)
	for i: int in range(_caravan_cum.size() - 1):
		if d <= _caravan_cum[i + 1] or i == _caravan_cum.size() - 2:
			var seg_len := maxf(1.0, _caravan_cum[i + 1] - _caravan_cum[i])
			var t := clampf((d - _caravan_cum[i]) / seg_len, 0.0, 1.0)
			var p0 := _caravan_pts[i]
			var p1 := _caravan_pts[i + 1]
			var pos := p0.lerp(p1, t)
			pos.y = raw_height_at(pos.x, pos.z) + 25.0
			var fwd := (p1 - p0)
			fwd.y = 0.0
			fwd = fwd.normalized() if fwd.length_squared() > 0.0001 else Vector3.FORWARD
			return {"pos": pos, "fwd": fwd}
	return {"pos": _caravan_pts[0], "fwd": Vector3.FORWARD}


func _step_caravans(delta: float) -> void:
	for u: Dictionary in _caravan_units:
		var froot: Node3D = u["root"] as Node3D
		if froot == null or not is_instance_valid(froot):
			continue
		var d := float(u["dist_m"]) + float(u["speed_mps"]) * delta
		u["dist_m"] = d
		var s := _sample_caravan_pos(d)
		var pos: Vector3 = s["pos"] as Vector3
		var fwd: Vector3 = s["fwd"] as Vector3
		froot.position = pos
		froot.rotation.y = atan2(fwd.x, fwd.z)
		var ap: AnimationPlayer = u.get("ap") as AnimationPlayer
		if ap != null and delta > 0.0:
			ap.advance(delta)


func _exit_tree() -> void:
	for k: String in _glb_templates.keys():
		var n: Node = _glb_templates[k] as Node
		if n != null and is_instance_valid(n):
			n.free()
	_glb_templates.clear()


func _process(delta: float) -> void:
	_step_caravans(delta)
	# the world goes on in both modes: the sim's clock and the party (game_mode.gd never holds it), at the speed the
	# shared clock is set to (krator/game_clock.gd), in its sub-steps
	if game_clock != null:
		game_clock.advance(delta, step_world)
	else:
		step_world(delta)
	if xs_party != null:
		xs_party.call("view", delta)
	if cam == null or (game_mode != null and game_mode.is_game()):
		return
	var dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): dir -= cam.global_basis.z
	if Input.is_key_pressed(KEY_S): dir += cam.global_basis.z
	if Input.is_key_pressed(KEY_A): dir -= cam.global_basis.x
	if Input.is_key_pressed(KEY_D): dir += cam.global_basis.x
	if Input.is_key_pressed(KEY_E): dir += Vector3.UP
	if Input.is_key_pressed(KEY_Q): dir -= Vector3.UP
	if dir.length_squared() > 0.0001:
		var boost := 2.8 if Input.is_key_pressed(KEY_SHIFT) else 1.0
		var spd := (65.0 if walk_mode else fly_speed) * boost
		cam.global_position += dir.normalized() * spd * delta
		if walk_mode:
			var gy := height_at(cam.global_position.x, cam.global_position.z)
			cam.global_position.y = gy + 24.0
