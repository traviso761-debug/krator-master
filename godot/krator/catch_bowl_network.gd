# THE CATCH-BOWL NETWORK, CARAVANS, OUTLAWS & AMBIENT HAZARDS IN GODOT (`krator/catch_bowl_network.gd`)
# Drawn on top of `catch_bowl.gd`'s 2 km scale-model terrain before the 1:1 region cut:
#   - Surface highways, graben trails, Twins trails and caravan tracks as terrain-hugging ribbons (`R` toggles);
#   - Underground Ancient bores and Route A lava tubes as dashed subterranean lines (`U` toggles — off by default);
#   - Kept wayhouses (10 on the Stalker Gate + 5 Twins oases + Bab al-Hawa + Rangers' Last Cairn + 5 highland tarns)
#     and the 39 unmanned day-march bothies;
#   - Live moving caravan trains along the 7 provisioned rounds (`CATCH_TUNE`, `BOWL_TUNE`, `STALKER_TUNE`), plus
#     outlaw brotherhood HQs & sub-camps (`BF-05` Salt-Thirsters, `BF-06` Glass-Eaters, `BF-07` Tin-Skulls, `O` toggles);
#   - Live `KHAZ`-equivalent ambient & weather hazard evaluator (`pressure_atm`, `temp_c`, `thin_air`, `hot`, `cold`,
#     `caustic_dust`, `death_zone`, `stalker_risk`) — strictly keeping Stalkers invisible in the scene/markers and
#     NEVER naming Hub 01 (`sodpa02bfv`) or `"pressure"` (its hidden source counter) in any UI text!
class_name KratorCatchBowlNetwork
extends Node3D

const KRand := preload("res://tests/rand/krand.gd")

var host: Node3D
var cam: Camera3D
var fx: KratorAtmosFx

const COMPOUND_SPAWN_RADIUS := 4200.0
const COMPOUND_HIDE_RADIUS := 4550.0
const KIT_DASRI_GLB := "res://data/kits/dasri.glb"
const KIT_TENTS_GLB := "res://data/kits/tents.glb"

var surface_routes_node: Node3D
var under_routes_node: Node3D
var stops_node: Node3D
var outlaws_node: Node3D
var caravans_node: Node3D
var compounds_node: Node3D
var setpieces_host: KratorTrailsideSetpieces
var compound_caravan_spawner: Node3D

var sim_day := 0.0
var sim_speed_days_per_sec := 0.25   # 1 sim day every 4 real seconds when unpaused
var paused := false

var _temp_img: Image
var _water_img: Image
var _box_x0 := 0.0
var _box_y0 := 0.0
var _m := 2000.0
var _trains: Array[Dictionary] = []
var _compound_specs: Array[Dictionary] = []
var _compound_stations: Array[Node3D] = []

static var _kit_proto_cache: Dictionary = {}
static var _loaded_kit_glbs: Dictionary = {}

const ROUTE_COLORS := {
	"trunk": Color(0.86, 0.72, 0.42),
	"izani": Color(0.92, 0.56, 0.22),
	"yuni": Color(0.36, 0.78, 0.56),
	"stalker_gate": Color(0.42, 0.84, 0.62),
	"twins_trail": Color(0.94, 0.76, 0.34),
	"twins_path": Color(0.84, 0.88, 0.96),
	"caravan": Color(0.88, 0.66, 0.36),
	"line": Color(0.46, 0.62, 0.92),
	"possible": Color(0.55, 0.48, 0.78),
	"twins_tube": Color(0.86, 0.38, 0.26),
}


func bind(h: Node3D, c: Camera3D, atmos: KratorAtmosFx) -> void:
	host = h
	cam = c
	fx = atmos
	var meta: Dictionary = host.meta
	var bx: Array = meta.get("box_px", [0, 0, 0, 0])
	_box_x0 = float(bx[0])
	_box_y0 = float(bx[1])
	_m = float(meta.get("m_per_sample", 2000.0))
	_load_rasters()
	_build_routes(meta)
	_build_stops_and_bothies(meta)
	_build_outlaws(meta)
	_build_caravans(meta)
	_build_compound_registry(meta)
	if cam != null:
		_sync_compounds(cam.global_position)


func _load_rasters() -> void:
	var ti := Image.new()
	if ti.load("res://data/catch-bowl/temp.png") == OK:
		_temp_img = ti
	var wi := Image.new()
	if wi.load("res://data/catch-bowl/water.png") == OK:
		_water_img = wi


func px_to_world(px: float, py: float) -> Vector3:
	var wx := (px - _box_x0) * _m
	var wz := (py - _box_y0) * _m
	var wy := float(host.height_at(wx, wz)) if host != null else 0.0
	return Vector3(wx, wy, wz)


# Barometric pressure law matching core/world/41-world-fields.js (`M.pressure: {atm0: 1.60, scale_m: 8000}`:
# `1.86 atm` at -1,206 m Bowl floor, `1.03 atm` at +3,550 m Godsgate, `< 0.60 atm` thin-air above ~7,850 m, `0.07 atm` Godthrone rim)
static func pressure_at_elev(elev_m: float) -> float:
	return clampf(1.60 * exp(-elev_m / 8000.0), 0.02, 2.20)


## THE SEASON (2026-11-30, the owner: "Yes, add it", from Esper's heat: settlements/esper/PLAN.md section 6). The
## Bowl tune's year: year day = (clock day + YEAR_DAY0 259) mod 365 (core/region/data/shumar-tune.js clockDay), its hottest
## weeks the tune's `deadheat` window (year days 20-70). A cosine of SEASON_AMP about the raster's base, peaking mid-window.
## Godot-native Esper (godot/esper/es_climate.gd) reads these same functions, so the town and the region agree.
const SEASON_AMP := 9.0
const SEASON_PEAK_YD := 45.0
const YEAR_DAY0 := 259
const DIURNAL_AMP := 6.5


static func year_day(day: float) -> float:
	return fposmod(floor(day) + YEAR_DAY0, 365.0)


static func season_c(day: float) -> float:
	return SEASON_AMP * cos(TAU * (year_day(day) - SEASON_PEAK_YD) / 365.0)


static func diurnal_c(hour: float) -> float:
	return -cos((hour - 3.0) / 24.0 * TAU) * DIURNAL_AMP


## a weather's shift on the season's air. The dead heat was +14 on the base and stands for high summer: with the season in,
## it lifts by 14 less what the season already gives (never under 5), so the Bowl floor's high-summer dead heat is the same
## +47 degC as before and a winter heat wave is still a heat wave
static func weather_shift_c(weather_id: String, season: float) -> float:
	match weather_id:
		"deadheat":
			return maxf(5.0, 14.0 - maxf(0.0, season))
		"gale":
			return -14.0
		"whiteout":
			return -18.0
		"dust":
			return 4.0
	return 0.0


## the air at a map px. `day` (the clock's day, minute / 1440) adds the season; without it (NAN, the old callers) the
## season is left out as before
func temp_at_px(px: float, py: float, elev_m: float, weather_id: String = "clear", hour: float = 14.0, day: float = NAN) -> float:
	var base := 16.0 - (elev_m - 1500.0) * 0.0062
	if _temp_img != null:
		var ix := clampi(int(round(px - _box_x0)), 0, _temp_img.get_width() - 1)
		var iz := clampi(int(round(py - _box_y0)), 0, _temp_img.get_height() - 1)
		base = _temp_img.get_pixel(ix, iz).r * 255.0 - 90.0
	# Diurnal + season + weather (deadheat pushes the Bowl floor past +47 degC; God-Bore & whiteout plunge passes below -18 degC)
	var season := season_c(day) if is_finite(day) else 0.0
	return base + season + diurnal_c(hour) + weather_shift_c(weather_id, season)


# Pure hazard evaluation at `(px, py, elev_m)` for both the HUD and headless Godot tests (`catch_bowl_test.gd`).
# Note: NEVER exposes any reference to Hub 01 (`sodpa02bfv`); Stalkers are reported ONLY as an anonymous ambient danger
# envelope for simulation logic, never as a visible marker or named source!
static func evaluate_hazards(meta: Dictionary, px: float, py: float, elev_m: float, base_temp_c: float, weather_id: String, wind_mult: float = 1.0) -> Dictionary:
	var rules: Dictionary = meta.get("hazard_rules", {})
	var atm := pressure_at_elev(elev_m)
	var thin_start := float(rules.get("thin_air_start_atm", 0.60))
	var thin_lethal := float(rules.get("thin_air_lethal_atm", 0.18))
	var hot_start := float(rules.get("hot_start_c", 38.0))
	var hot_worst := float(rules.get("hot_worst_c", 52.0))
	var cold_start := float(rules.get("cold_start_c", 0.0))
	var cold_worst := float(rules.get("cold_worst_c", -30.0))

	var doses := {}
	if atm < thin_start:
		doses["thin-air"] = snappedf(clampf((thin_start - atm) / maxf(0.05, thin_start - thin_lethal), 0.0, 1.0), 0.01)
	if base_temp_c > hot_start:
		doses["hot"] = snappedf(clampf((base_temp_c - hot_start) / maxf(1.0, hot_worst - hot_start), 0.0, 1.0), 0.01)
	if base_temp_c < cold_start:
		var wind_bite := 1.0 + maxf(0.0, wind_mult - 1.0) * 0.35
		doses["cold"] = snappedf(clampf(((cold_start - base_temp_c) / maxf(1.0, cold_start - cold_worst)) * wind_bite, 0.0, 1.0), 0.01)
	# Caustic alkali dust: fierce in the Catch's black storms (and Salt-Draught upslope), mild ochre dust in the Bowl
	if weather_id == "dust" or weather_id == "duststorm_season":
		var in_catch_or_wall := py >= 1220.0 and px <= 1220.0
		var alk := 0.85 if (weather_id == "dust" and in_catch_or_wall) else (0.35 if in_catch_or_wall else 0.08)
		if alk >= 0.20:
			doses["caustic-dust"] = snappedf(alk, 0.01)
		doses["dust"] = 0.90 if weather_id == "dust" else 0.40

	# Anonymous Stalker hunting envelope check (zero tell on UI unless caller explicitly queries internal simulation risk)
	var in_stalker_ground := false
	for env in meta.get("stalker_envelopes", []):
		if env is Dictionary and env.get("center_px") is Array:
			var c: Array = env["center_px"]
			var d_km := Vector2(px - float(c[0]), py - float(c[1])).length() * 2.0
			if d_km <= float(env.get("radius_km", 80.0)) and elev_m < 6500.0:
				in_stalker_ground = true
				break

	return {
		"atm": snappedf(atm, 0.01),
		"temp_c": snappedf(base_temp_c, 0.1),
		"death_zone": elev_m >= float(rules.get("death_zone_m", 8000.0)),
		"doses": doses,
		"stalker_ground": in_stalker_ground
	}


func _build_routes(meta: Dictionary) -> void:
	surface_routes_node = Node3D.new()
	surface_routes_node.name = "SurfaceRoutes"
	add_child(surface_routes_node)

	under_routes_node = Node3D.new()
	under_routes_node.name = "UndergroundRoutes"
	under_routes_node.visible = false   # Ruined bores & lava tubes hidden by default (`U` toggles)
	add_child(under_routes_node)

	for r in meta.get("routes", []):
		if not (r is Dictionary):
			continue
		var pts: Array = r.get("px", [])
		if pts.size() < 2:
			continue
		var under := bool(r.get("underground", false))
		var rcls := String(r.get("cls", "trunk"))
		var col: Color = ROUTE_COLORS.get(rcls, Color(0.85, 0.70, 0.40))
		var half_w := 280.0 if (rcls == "trunk" or rcls == "izani" or rcls == "yuni") else 180.0
		var lift := -120.0 if under else 55.0
		var mesh := _ribbon_mesh(pts, half_w, lift, col, under)
		if mesh == null:
			continue
		var mi := MeshInstance3D.new()
		mi.name = String(r.get("id", "route"))
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		if under:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mi.material_override = mat
		if under:
			under_routes_node.add_child(mi)
		else:
			surface_routes_node.add_child(mi)


func _ribbon_mesh(pts: Array, half_w: float, lift: float, col: Color, dashed: bool) -> ArrayMesh:
	# Resample at <= 1.5 px (3 km) intervals so the ribbon drapes smoothly over every 2 km ridge and graben floor
	var dense: Array[Vector3] = []
	for i in pts.size() - 1:
		var a: Array = pts[i]
		var b: Array = pts[i + 1]
		var dist_px := Vector2(float(b[0]) - float(a[0]), float(b[1]) - float(a[1])).length()
		var steps := maxi(1, int(ceil(dist_px / 0.75)))
		var start_k := 0 if i == 0 else 1
		for k in range(start_k, steps + 1):
			var t := float(k) / float(steps)
			var px := lerpf(float(a[0]), float(b[0]), t)
			var py := lerpf(float(a[1]), float(b[1]), t)
			var p := px_to_world(px, py)
			p.y += lift
			dense.append(p)
	if dense.size() < 2:
		return null
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c := col
	if dashed:
		c.a = 0.65
	var quad_n := 0
	for i in dense.size() - 1:
		if dashed and (i % 2 == 1):
			continue
		var p0 := dense[i]
		var p1 := dense[i + 1]
		var dir := Vector2(p1.x - p0.x, p1.z - p0.z)
		if dir.length() < 1.0:
			continue
		dir = dir.normalized()
		var nx := -dir.y * half_w
		var nz := dir.x * half_w
		var v0 := Vector3(p0.x - nx, p0.y, p0.z - nz)
		var v1 := Vector3(p0.x + nx, p0.y, p0.z + nz)
		var v2 := Vector3(p1.x + nx, p1.y, p1.z + nz)
		var v3 := Vector3(p1.x - nx, p1.y, p1.z - nz)
		for v in [v0, v1, v2, v3]:
			st.set_color(c)
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
		var base := quad_n * 4
		st.add_index(base); st.add_index(base + 1); st.add_index(base + 2)
		st.add_index(base); st.add_index(base + 2); st.add_index(base + 3)
		quad_n += 1
	return st.commit() if quad_n > 0 else null


func _build_stops_and_bothies(meta: Dictionary) -> void:
	stops_node = Node3D.new()
	stops_node.name = "StopsAndWaystations"
	add_child(stops_node)

	var kept_mat := StandardMaterial3D.new()
	kept_mat.albedo_color = Color(0.36, 0.80, 0.62)
	kept_mat.emission_enabled = true
	kept_mat.emission = Color(0.24, 0.60, 0.45)
	kept_mat.emission_energy_multiplier = 0.35

	var setpiece_mat := StandardMaterial3D.new()
	setpiece_mat.albedo_color = Color(0.94, 0.76, 0.34)
	setpiece_mat.emission_enabled = true
	setpiece_mat.emission = Color(0.84, 0.62, 0.20)
	setpiece_mat.emission_energy_multiplier = 0.35

	var tarn_mat := StandardMaterial3D.new()
	tarn_mat.albedo_color = Color(0.35, 0.72, 0.95)
	tarn_mat.emission_enabled = true
	tarn_mat.emission = Color(0.25, 0.58, 0.85)
	tarn_mat.emission_energy_multiplier = 0.30

	var box_mesh := CylinderMesh.new()
	box_mesh.top_radius = 65.0
	box_mesh.bottom_radius = 165.0
	box_mesh.height = 520.0

	var tarn_cairn := CylinderMesh.new()
	tarn_cairn.top_radius = 8.0
	tarn_cairn.bottom_radius = 42.0
	tarn_cairn.height = 95.0

	for sp in meta.get("stops", []):
		if not (sp is Dictionary):
			continue
		var skind := String(sp.get("kind", "waystation"))
		var spx := float(sp["px"])
		var spy := float(sp["py"])
		# Offset highland tarn cairns slightly onto the dry shore rather than planting a giant block inside the tarn water!
		if skind == "tarn" and _water_img != null:
			for off_v in [Vector2(0.8, 0.6), Vector2(-0.8, 0.6), Vector2(0.8, -0.6), Vector2(-0.8, -0.6), Vector2(1.2, 0.0)]:
				var tx := clampi(int(round(spx + off_v.x - _box_x0)), 0, _water_img.get_width() - 1)
				var tz := clampi(int(round(spy + off_v.y - _box_y0)), 0, _water_img.get_height() - 1)
				if _water_img.get_pixel(tx, tz).r < 0.3:
					spx += off_v.x
					spy += off_v.y
					break
		var p := px_to_world(spx, spy)
		var m := MeshInstance3D.new()
		m.name = String(sp["id"])
		m.mesh = tarn_cairn if skind == "tarn" else box_mesh
		m.material_override = tarn_mat if skind == "tarn" else (kept_mat if bool(sp.get("kept", false)) else setpiece_mat)
		m.position = Vector3(p.x, p.y + (47.5 if skind == "tarn" else 260.0), p.z)
		stops_node.add_child(m)
		var lb := Label3D.new()
		lb.text = String(sp.get("name", sp["id"])).split("(")[0].strip_edges()
		lb.font_size = 46
		lb.fixed_size = true
		lb.pixel_size = 0.0005
		lb.outline_size = 12
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb.no_depth_test = false
		lb.position = Vector3(p.x, p.y + (420.0 if skind == "tarn" else 1100.0), p.z)
		stops_node.add_child(lb)

	# MultiMesh for the 39 unmanned day-march bothies along the Stalker Gate graben trails
	var bothies: Array = meta.get("bothies", [])
	if not bothies.is_empty():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var bm := BoxMesh.new()
		bm.size = Vector3(220.0, 380.0, 220.0)
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = Color(0.68, 0.72, 0.66)
		bm.material = bmat
		mm.mesh = bm
		mm.instance_count = bothies.size()
		for i in bothies.size():
			var b: Dictionary = bothies[i]
			var bp := px_to_world(float(b["px"]), float(b["py"]))
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(bp.x, bp.y + 190.0, bp.z)))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "UnmannedBothies"
		mmi.multimesh = mm
		stops_node.add_child(mmi)


func _build_outlaws(meta: Dictionary) -> void:
	outlaws_node = Node3D.new()
	outlaws_node.name = "OutlawCamps"
	add_child(outlaws_node)

	var hq_mat := StandardMaterial3D.new()
	hq_mat.albedo_color = Color(0.86, 0.24, 0.18)
	hq_mat.emission_enabled = true
	hq_mat.emission = Color(0.75, 0.16, 0.12)
	hq_mat.emission_energy_multiplier = 0.45

	var sub_mat := StandardMaterial3D.new()
	sub_mat.albedo_color = Color(0.82, 0.42, 0.20)

	var hq_mesh := PrismMesh.new()
	hq_mesh.size = Vector3(650.0, 1400.0, 650.0)
	var sub_mesh := PrismMesh.new()
	sub_mesh.size = Vector3(380.0, 750.0, 380.0)

	for ol in meta.get("outlaws", []):
		if not (ol is Dictionary):
			continue
		var hq_px: Array = ol.get("hq_px", [1100, 1200])
		var hp := px_to_world(float(hq_px[0]), float(hq_px[1]))
		var hm := MeshInstance3D.new()
		hm.name = String(ol["id"]) + "_HQ"
		hm.mesh = hq_mesh
		hm.material_override = hq_mat
		hm.position = Vector3(hp.x, hp.y + 700.0, hp.z)
		outlaws_node.add_child(hm)

		var lb := Label3D.new()
		lb.text = "%s HQ (%dT bounty)" % [String(ol.get("id", "")), int(ol.get("bounty_talents", 500))]
		lb.modulate = Color(1.0, 0.55, 0.45)
		lb.font_size = 44
		lb.fixed_size = true
		lb.pixel_size = 0.0005
		lb.outline_size = 12
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb.no_depth_test = false
		lb.position = Vector3(hp.x, hp.y + 1900.0, hp.z)
		outlaws_node.add_child(lb)

		var subs: Array = ol.get("subs_px", [])
		for idx in subs.size():
			var spx: Array = subs[idx]
			var sp := px_to_world(float(spx[0]), float(spx[1]))
			var sm := MeshInstance3D.new()
			sm.name = "%s_sub_%d" % [String(ol["id"]), idx + 1]
			sm.mesh = sub_mesh
			sm.material_override = sub_mat
			sm.position = Vector3(sp.x, sp.y + 375.0, sp.z)
			outlaws_node.add_child(sm)


func _build_caravans(meta: Dictionary) -> void:
	caravans_node = Node3D.new()
	caravans_node.name = "Caravans"
	add_child(caravans_node)
	_trains.clear()

	var train_mesh := BoxMesh.new()
	train_mesh.size = Vector3(340.0, 320.0, 720.0)

	for cv in meta.get("caravans", []):
		if not (cv is Dictionary):
			continue
		var pts: Array = cv.get("px", [])
		if pts.size() < 2:
			continue
		# Precompute cumulative km along the round (out-and-back ping-pong)
		var cum_km: Array[float] = [0.0]
		for i in range(1, pts.size()):
			var a: Array = pts[i - 1]
			var b: Array = pts[i]
			cum_km.append(cum_km[i - 1] + Vector2(float(b[0]) - float(a[0]), float(b[1]) - float(a[1])).length() * 2.0)
		var total_km := cum_km[cum_km.size() - 1]
		if total_km < 1.0:
			continue
		var col := Color.from_string(String(cv.get("color", "#e6b830")), Color(0.9, 0.72, 0.25))
		var mat := StandardMaterial3D.new()
		mat.albedo_color = col
		mat.emission_enabled = true
		mat.emission = col
		mat.emission_energy_multiplier = 0.55

		var n_trains := maxi(1, int(cv.get("trains", 2)))
		var speed_km := float(cv.get("speed_km_day", 28.0))
		for k in n_trains:
			var mi := MeshInstance3D.new()
			mi.name = "%s_%d" % [String(cv["id"]), k + 1]
			mi.mesh = train_mesh
			mi.material_override = mat
			caravans_node.add_child(mi)
			var phase_km := (float(k) / float(n_trains)) * (total_km * 2.0)
			_trains.append({
				"node": mi,
				"round_id": String(cv["id"]),
				"pts": pts,
				"cum_km": cum_km,
				"total_km": total_km,
				"speed_km_day": speed_km,
				"phase_km": phase_km
			})
	_update_caravans(0.0)


# Deterministic position of train `idx` at `day` (pure math so headless tests can verify movement)
func train_pos_at_day(idx: int, day: float) -> Vector3:
	if idx < 0 or idx >= _trains.size():
		return Vector3.ZERO
	var tr: Dictionary = _trains[idx]
	var total_km: float = tr["total_km"]
	var cycle := total_km * 2.0
	var u := fposmod(float(tr["phase_km"]) + day * float(tr["speed_km_day"]), cycle)
	var d_km := u if u <= total_km else (cycle - u)
	var cum: Array = tr["cum_km"]
	var pts: Array = tr["pts"]
	var seg := 1
	while seg < cum.size() - 1 and float(cum[seg]) < d_km:
		seg += 1
	var seg_len := maxf(0.001, float(cum[seg]) - float(cum[seg - 1]))
	var t := clampf((d_km - float(cum[seg - 1])) / seg_len, 0.0, 1.0)
	var a: Array = pts[seg - 1]
	var b: Array = pts[seg]
	var px := lerpf(float(a[0]), float(b[0]), t)
	var py := lerpf(float(a[1]), float(b[1]), t)
	var p := px_to_world(px, py)
	p.y += 220.0
	return p


func _update_caravans(day: float) -> void:
	for i in _trains.size():
		var tr: Dictionary = _trains[i]
		var mi: MeshInstance3D = tr["node"]
		var p0 := train_pos_at_day(i, day)
		var p1 := train_pos_at_day(i, day + 0.05)
		mi.position = p0
		var dir := Vector3(p1.x - p0.x, 0.0, p1.z - p0.z)
		if dir.length_squared() > 1.0:
			mi.rotation.y = atan2(dir.x, dir.z)


var routes_enabled := true
var outlaws_enabled := true
var force_low_altitude := false


func toggle_routes() -> void:
	if cam != null and host != null and host.has_method("height_at"):
		var agl := cam.global_position.y - float(host.height_at(cam.global_position.x, cam.global_position.z))
		if agl < 2400.0 and not force_low_altitude:
			force_low_altitude = true
			routes_enabled = true
			return
	routes_enabled = not routes_enabled
	if not routes_enabled:
		force_low_altitude = false


func toggle_outlaws() -> void:
	if cam != null and host != null and host.has_method("height_at"):
		var agl := cam.global_position.y - float(host.height_at(cam.global_position.x, cam.global_position.z))
		if agl < 2400.0 and not force_low_altitude:
			force_low_altitude = true
			outlaws_enabled = true
			return
	outlaws_enabled = not outlaws_enabled


func _process(delta: float) -> void:
	if not paused:
		sim_day += delta * sim_speed_days_per_sec
		_update_caravans(sim_day)
	# Cull regional map-scale ribbons & giant cones up close so ground-level cameras never see floating 560m map overlays
	# (unless explicitly toggled on via R/O force_low_altitude), without overwriting parent UI-button `.visible`!
	if cam != null:
		var reach: float = float(fx.row().get("visibility_km", 200.0)) * 1000.0 * 1.4 if fx != null else 280000.0
		var eye := cam.global_position
		var g_here: float = float(host.height_at(eye.x, eye.z)) if (host != null and host.has_method("height_at")) else 0.0
		var show_map_ribbons := (eye.y - g_here) >= 450.0 or force_low_altitude
		if surface_routes_node != null and surface_routes_node.visible:
			for r_ch in surface_routes_node.get_children():
				if r_ch is Node3D:
					(r_ch as Node3D).visible = routes_enabled and show_map_ribbons
		for grp in [stops_node, outlaws_node, caravans_node]:
			if grp == null or not grp.visible:
				continue
			var grp_on := outlaws_enabled if grp == outlaws_node else routes_enabled
			for ch in grp.get_children():
				if ch is MultiMeshInstance3D:
					(ch as Node3D).visible = grp_on and show_map_ribbons
				elif ch is Node3D:
					var d := eye.distance_to((ch as Node3D).global_position)
					var min_d := 1800.0 if (ch is Label3D) else (0.0 if force_low_altitude else COMPOUND_SPAWN_RADIUS)
					(ch as Node3D).visible = grp_on and d <= reach and d > min_d
		_sync_compounds(eye)


func _exit_tree() -> void:
	clear_kit_cache()


static func clear_kit_cache() -> void:
	for k in _kit_proto_cache.keys():
		var n: Variant = _kit_proto_cache[k]
		if n is Node and is_instance_valid(n):
			(n as Node).free()
	_kit_proto_cache.clear()
	_loaded_kit_glbs.clear()


## the pieces the compounds stand (the _site_ and _stop_compound_layouts'), read from their kit with its textures by the kit
## reader every town uses. A pack's pieces lie under one root and carry no textures: read as a plain scene, none was found
## (2026-12-22). tn-camp-halt is a caravan's whole laager, 40 m by 55, so no layout takes it
const KIT_PIECES := ["ds_vil_compound", "ds_vil_granary", "ds_vil_house_elder", "ds_vil_house_mid", "ds_vil_oasis_qasr", "ds_vil_salt_shed", "ds_vil_saqiya_well", "ds_vil_shade_loggia", "ds_vil_watch_post", "tn-bell-m", "tn-black-l", "tn-black-m", "tn-fly-m", "tn-marquee-m", "tn-ridge-m", "tn-yurt-m"]


static func _ensure_kit_loaded(glb_path: String) -> void:
	if _loaded_kit_glbs.has(glb_path):
		return
	_loaded_kit_glbs[glb_path] = true
	if not FileAccess.file_exists(glb_path) or KratorGalleryNav.is_lfs_pointer(glb_path):
		return
	var kit := glb_path.get_file().get_basename()
	var city := KratorMultikitCity.new(glb_path.get_base_dir(), kit)
	for nm: String in KIT_PIECES:
		if (kit == "tents") == nm.begins_with("tn-"):
			city.only_protos["%s:%s#0" % [kit, nm]] = true
	city.ensure_kit(kit)
	for pid: String in city.only_protos:
		var P: Dictionary = city.protos.get(pid, {})
		if P.is_empty():
			push_warning("catch_bowl_network: %s has no %s" % [glb_path, pid])
			continue
		var pname := pid.get_slice(":", 1).trim_suffix("#0")
		var proto := Node3D.new()
		proto.name = pname
		for sf_v: Variant in (P["surfaces"] as Array):
			var sf: Dictionary = sf_v
			var am := ArrayMesh.new()
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sf["arrays"])
			if sf["material"] != null:
				am.surface_set_material(0, sf["material"])
			var mi := MeshInstance3D.new()
			mi.mesh = am
			proto.add_child(mi)
		proto.set_meta("krator_piece_record", {"id": pname, "name": pname.replace("_", " "), "key": pname, "family": "Oasis Compound Structure"})
		_kit_proto_cache[pname + "__v0"] = proto


static func _instantiate_kit_piece(piece_name: String) -> Node3D:
	var glb_path := KIT_DASRI_GLB if piece_name.begins_with("ds_") else KIT_TENTS_GLB
	_ensure_kit_loaded(glb_path)
	var key := piece_name if _kit_proto_cache.has(piece_name) else (piece_name + "__v0")
	if not _kit_proto_cache.has(key):
		return null
	var proto := _kit_proto_cache[key] as Node3D
	return proto.duplicate() as Node3D


func _terrain_normal_at(wx: float, wz: float) -> Vector3:
	if host == null or not host.has_method("height_at"):
		return Vector3.UP
	var hl := float(host.height_at(wx - 2.0, wz))
	var hr := float(host.height_at(wx + 2.0, wz))
	var hd := float(host.height_at(wx, wz - 2.0))
	var hu := float(host.height_at(wx, wz + 2.0))
	return Vector3(hl - hr, 4.0, hd - hu).normalized()


func _min_corner_dh(wx: float, wz: float, center_y: float, half_span: float = 4.5) -> float:
	if host == null or not host.has_method("height_at"):
		return 0.0
	var mn := 0.0
	for sx in [-half_span, half_span]:
		for sz in [-half_span, half_span]:
			mn = minf(mn, float(host.height_at(wx + sx, wz + sz)) - center_y)
	return mn


static func _site_compound_layout(sid: String) -> Dictionary:
	match sid:
		"s2o8f4p123": # Stair
			return {
				"setpieces": [
					["Catch_StairTheodigaBorePortal", Vector2(0.0, -24.0), 0.0],
					["Catch_StairTwoHornsGuildhouse", Vector2(22.0, 4.0), -PI * 0.5],
					["Stair_TheodigaBoreDiversWinchCamp", Vector2(-18.0, -8.0), 0.35],
					["Xanadu_ExpatFactorCompoundGate", Vector2(22.0, 22.0), 0.0],
					["Catch_DomedSabilAndBirka", Vector2(-16.0, 16.0), 0.2],
					["Catch_FourTongueWaterRationBoard", Vector2(4.0, 20.0), 0.0],
				],
				"kits": [
					["ds_vil_oasis_qasr__v0", Vector2(-34.0, 4.0), 0.5],
					["ds_vil_shade_loggia__v0", Vector2(6.0, 34.0), PI],
				],
				"stations": [],
			}
		"scatchkolli01": # Kolli
			return {
				"setpieces": [
					["Catch_KolliSharedWellBoundary", Vector2(0.0, 0.0), 0.0],
					["Catch_DomedSabilAndBirka", Vector2(18.0, -10.0), -0.4],
					["Catch_FourTongueWaterRationBoard", Vector2(-12.0, 10.0), 0.25],
					["Catch_KarezAirShaftLine", Vector2(-26.0, -18.0), 0.6],
				],
				"kits": [
					["ds_vil_saqiya_well__v0", Vector2(24.0, 16.0), PI],
					["ds_vil_house_mid__v0", Vector2(-24.0, 20.0), 0.4],
					["tn-black-l__v0", Vector2(8.0, 28.0), -0.3],
				],
				"stations": [],
			}
		"scatcharfwai01": # Arfwai
			return {
				"setpieces": [
					["Catch_ArfwaiRegWellAndSablah", Vector2(0.0, 0.0), 0.0],
					["Catch_WindBaffleManzilCourt", Vector2(-24.0, -10.0), 0.3],
					["Catch_DomedSabilAndBirka", Vector2(20.0, -12.0), -0.4],
					["Catch_FourTongueWaterRationBoard", Vector2(10.0, 16.0), 0.0],
				],
				"kits": [
					["ds_vil_shade_loggia__v0", Vector2(-20.0, 18.0), 0.2],
					["ds_vil_house_mid__v0", Vector2(28.0, 14.0), -0.6],
					["tn-black-m__v0", Vector2(0.0, -24.0), 0.0],
				],
				"stations": [
					["dasri_copper_mezcal_alembic_rig", Vector2(16.0, 12.0), -0.4],
				],
			}
		"scatchbitta01": # Bitta
			return {
				"setpieces": [
					["Catch_BittaAlkaliSoapWorks", Vector2(0.0, 0.0), 0.0],
					["Catch_BittaAshBoilingHearth", Vector2(-20.0, -8.0), 0.35],
					["Catch_DomedSabilAndBirka", Vector2(22.0, -10.0), -0.3],
					["Catch_SaltCrustTimberPlankway", Vector2(0.0, 22.0), 0.0],
				],
				"kits": [
					["ds_vil_salt_shed__v0", Vector2(-24.0, 16.0), 0.4],
					["ds_vil_compound__v0", Vector2(28.0, 16.0), PI],
				],
				"stations": [
					["catch_bitta_alkali_ash_leach_mill", Vector2(16.0, 14.0), 0.25],
				],
			}
		"scatchlasso01": # Lasso
			return {
				"setpieces": [
					["Catch_LassoFreightTransferYard", Vector2(0.0, 0.0), 0.0],
					["Xanadu_ExpatFactorCompoundGate", Vector2(20.0, 14.0), -0.3],
					["Catch_WindBaffleManzilCourt", Vector2(-24.0, -6.0), 0.25],
					["Catch_FourTongueWaterRationBoard", Vector2(12.0, -14.0), 0.0],
				],
				"kits": [
					["ds_vil_granary__v0", Vector2(-22.0, 20.0), 0.4],
					["ds_vil_watch_post__v0", Vector2(26.0, -18.0), -0.5],
					["tn-marquee-m__v0", Vector2(0.0, 24.0), PI],
				],
				"stations": [],
			}
		"svhmyhf33w": # Salt al-Ban
			return {
				"setpieces": [
					["Catch_SaltAlBanEvaporitePans", Vector2(0.0, 0.0), 0.0],
					["Catch_SaltCrustTimberPlankway", Vector2(-18.0, 14.0), 0.2],
					["Catch_DomedSabilAndBirka", Vector2(20.0, -10.0), -0.3],
					["Dasri_BowlBeastBreakingCorral", Vector2(-22.0, -14.0), 0.4],
				],
				"kits": [
					["ds_vil_salt_shed__v0", Vector2(22.0, 16.0), PI],
					["ds_vil_saqiya_well__v0", Vector2(0.0, -24.0), 0.0],
				],
				"stations": [],
			}
		"s0zgu7u6yb": # Solta
			return {
				"setpieces": [
					["Catch_SaltAlBanEvaporitePans", Vector2(0.0, -6.0), 0.2],
					["Dasri_BowlBeastBreakingCorral", Vector2(-22.0, 10.0), 0.4],
					["Catch_DomedSabilAndBirka", Vector2(22.0, -12.0), -0.35],
					["Catch_SaltCrustTimberPlankway", Vector2(0.0, 20.0), 0.0],
				],
				"kits": [
					["ds_vil_salt_shed__v0", Vector2(-24.0, -16.0), 0.3],
					["ds_vil_compound__v0", Vector2(30.0, 16.0), PI],
				],
				"stations": [
					["dasri_saqiya_salt_rake_rig", Vector2(18.0, 14.0), 0.4],
				],
			}
		"sa5o6dvjdv": # Jabal
			return {
				"setpieces": [
					["Catch_DomedSabilAndBirka", Vector2(0.0, 0.0), 0.0],
					["Catch_WindBaffleManzilCourt", Vector2(-24.0, -8.0), 0.35],
					["Catch_KarezAirShaftLine", Vector2(24.0, -16.0), -0.4],
					["Dasri_BowlBeastBreakingCorral", Vector2(-18.0, 20.0), 0.2],
				],
				"kits": [
					["ds_vil_oasis_qasr__v0", Vector2(28.0, 10.0), -0.5],
					["ds_vil_house_elder__v0", Vector2(4.0, -24.0), 0.0],
					["ds_vil_shade_loggia__v0", Vector2(14.0, 28.0), PI],
				],
				"stations": [
					["dasri_copper_mezcal_alembic_rig", Vector2(18.0, 14.0), 0.5],
				],
			}
		"slw9dufqfs": # Mantis
			return {
				"setpieces": [
					["Catch_DomedSabilAndBirka", Vector2(0.0, 0.0), 0.0],
					["Catch_FourTongueWaterRationBoard", Vector2(-12.0, 12.0), 0.3],
					["Dasri_BowlBeastBreakingCorral", Vector2(-24.0, -12.0), 0.4],
				],
				"kits": [
					["ds_vil_house_elder__v0", Vector2(26.0, -10.0), -0.4],
					["ds_vil_shade_loggia__v0", Vector2(4.0, 24.0), PI],
					["ds_vil_granary__v0", Vector2(-20.0, 22.0), 0.25],
				],
				"stations": [
					["mantis_resin_steelyard_winnow_rig", Vector2(16.0, 14.0), -0.35],
				],
			}
		"sbabalhawa01": # Bab al-Hawa
			return {
				"setpieces": [
					["Catch_BabAlHawaVentSanctuary", Vector2(0.0, -8.0), 0.0],
					["Catch_WindBaffleManzilCourt", Vector2(-26.0, 10.0), 0.35],
					["Catch_FourTongueWaterRationBoard", Vector2(14.0, 18.0), -0.2],
					["Godsgate_FourTongueRimeShrine", Vector2(-12.0, -24.0), 0.15],
				],
				"kits": [
					["ds_vil_watch_post__v0", Vector2(28.0, -10.0), -0.5],
					["ds_vil_compound__v0", Vector2(26.0, 20.0), PI],
				],
				"stations": [
					["catch_bab_al_hawa_shaft_winch", Vector2(18.0, 14.0), 0.0],
				],
			}
		"sttkxo9ndy": # White Gills Hermitage
			return {
				"setpieces": [
					["WhiteGills_MonkSaltcupApron", Vector2(0.0, 0.0), 0.0],
					["WhiteGills_CoreArchiveAndBloomery", Vector2(-16.0, -8.0), 0.4],
					["Catch_SaltCrustTimberPlankway", Vector2(4.0, 18.0), 0.15],
				],
				"kits": [
					["tn-bell-m__v0", Vector2(-18.0, 14.0), 0.3],
				],
				"stations": [
					["gills_pipe_corer_gashouse_rig", Vector2(16.0, 12.0), -0.3],
				],
			}
		"scyeauyek7": # Parabola
			return {
				"setpieces": [
					["Catch_ParabolaMusteringApron", Vector2(0.0, 0.0), 0.0],
					["Parabola_AncientHighwayWaterBoard", Vector2(16.0, 12.0), -0.3],
					["Catch_DomedSabilAndBirka", Vector2(-18.0, 10.0), 0.25],
					["Xanadu_ExpatFactorCompoundGate", Vector2(0.0, 22.0), 0.0],
				],
				"kits": [
					["ds_vil_shade_loggia__v0", Vector2(24.0, -12.0), -0.5],
					["tn-marquee-m__v0", Vector2(-22.0, -14.0), 0.4],
				],
				"stations": [],
			}
		"sq11desertw7": # Esper
			return {
				"setpieces": [
					["Catch_DomedSabilAndBirka", Vector2(0.0, 0.0), 0.0],
					["Catch_WindBaffleManzilCourt", Vector2(-22.0, 8.0), 0.3],
					["Catch_KarezAirShaftLine", Vector2(20.0, -14.0), -0.35],
					["Catch_FourTongueWaterRationBoard", Vector2(12.0, 14.0), 0.0],
				],
				"kits": [
					["ds_vil_oasis_qasr__v0", Vector2(26.0, 12.0), -0.4],
					["ds_vil_house_mid__v0", Vector2(-18.0, -18.0), 0.2],
				],
				"stations": [],
			}
		"skz25tuq0w": # Arcbeam
			return {
				"setpieces": [
					["Xanadu_ExpatFactorCompoundGate", Vector2(0.0, 0.0), 0.0],
					["Catch_FourTongueWaterRationBoard", Vector2(12.0, 10.0), -0.25],
					["Catch_WindBaffleManzilCourt", Vector2(-22.0, -6.0), 0.3],
				],
				"kits": [
					["ds_vil_watch_post__v0", Vector2(22.0, -12.0), -0.4],
					["tn-ridge-m__v0", Vector2(-14.0, 18.0), 0.2],
				],
				"stations": [],
			}
		"sz85a8i5js": # Ranger HQ
			return {
				"setpieces": [
					["StalkerGate_KeptWayhouseAndTank", Vector2(0.0, 0.0), 0.0],
					["Frontier_RangersLastCairnAndSillStones", Vector2(-16.0, 12.0), 0.35],
					["Catch_FourTongueWaterRationBoard", Vector2(14.0, 12.0), -0.25],
				],
				"kits": [
					["tn-ridge-m__v0", Vector2(-22.0, -12.0), 0.4],
					["tn-fly-m__v0", Vector2(22.0, -14.0), -0.4],
				],
				"stations": [
					["stalker_pneumatic_gategun_turret", Vector2(0.0, 20.0), 0.0],
				],
			}
		_:
			return {
				"setpieces": [["Catch_DomedSabilAndBirka", Vector2.ZERO, 0.0]],
				"kits": [],
				"stations": [],
			}


static func _stop_compound_layout(stop_id: String, skind: String) -> Dictionary:
	match stop_id:
		"twins.sinter":
			return {
				"setpieces": [
					["Twins_SinterGateTollCompound", Vector2(0.0, 0.0), 0.0],
					["Catch_FourTongueWaterRationBoard", Vector2(-16.0, 12.0), 0.3],
					["Xanadu_ExpatFactorCompoundGate", Vector2(0.0, -22.0), PI],
				],
				"kits": [
					["ds_vil_watch_post__v0", Vector2(-24.0, -10.0), 0.4],
					["tn-black-m__v0", Vector2(24.0, -12.0), -0.35],
				],
				"stations": [
					["twins_sinter_weighbridge_rig", Vector2(18.0, 14.0), 0.0],
				],
			}
		"twins.kettle":
			return {
				"setpieces": [
					["Twins_MudKettleLaundryHollow", Vector2(0.0, 0.0), 0.0],
					["Twins_MudKettleAndLookoutBasins", Vector2(-18.0, -10.0), 0.4],
					["TwinsGodshearth_SplitHornAndSulfurSet", Vector2(16.0, 10.0), -0.3],
				],
				"kits": [
					["tn-fly-m__v0", Vector2(20.0, -12.0), -0.4],
					["tn-fly-m__v0", Vector2(-14.0, 16.0), 0.25],
				],
				"stations": [],
			}
		"twins.brazier":
			return {
				"setpieces": [
					["Twins_BrazierSplitHornSanctuary", Vector2(0.0, 0.0), 0.0],
					["TwinsGodshearth_SplitHornAndSulfurSet", Vector2(16.0, -10.0), -0.35],
					["Twins_ThreeBreathsWindbreakBothy", Vector2(-20.0, 8.0), 0.3],
				],
				"kits": [
					["tn-yurt-m__v0", Vector2(20.0, 14.0), -0.5],
					["tn-black-m__v0", Vector2(-16.0, -16.0), 0.2],
				],
				"stations": [],
			}
		"twins.tarn":
			return {
				"setpieces": [
					["Twins_BrimstoneTarnSulfurStage", Vector2(0.0, 0.0), 0.0],
					["TwinsGodshearth_SplitHornAndSulfurSet", Vector2(15.0, 10.0), -0.3],
					["Twins_ThreeBreathsWindbreakBothy", Vector2(-18.0, -8.0), 0.35],
				],
				"kits": [
					["tn-bell-m__v0", Vector2(18.0, -12.0), -0.4],
				],
				"stations": [],
			}
		"twins.lookout":
			return {
				"setpieces": [
					["Twins_CatchLookoutSpringTerraces", Vector2(0.0, 0.0), 0.0],
					["Catch_DomedSabilAndBirka", Vector2(-18.0, 10.0), 0.3],
					["Catch_FourTongueWaterRationBoard", Vector2(14.0, 12.0), -0.25],
				],
				"kits": [
					["ds_vil_shade_loggia__v0", Vector2(22.0, -12.0), -0.4],
					["tn-black-m__v0", Vector2(-18.0, -14.0), 0.3],
				],
				"stations": [],
			}
		"twins.hall":
			return {
				"setpieces": [
					["Twins_HallOfTallyMarksVault", Vector2(0.0, 0.0), 0.0],
					["Twins_ChokeGaugeAndValePortal", Vector2(0.0, 18.0), 0.0],
					["Twins_SkylightBreakdownLadder", Vector2(-18.0, -8.0), 0.35],
					["Twins_ThreeBreathsWindbreakBothy", Vector2(18.0, -10.0), -0.35],
				],
				"kits": [],
				"stations": [],
			}
		"twins.arch":
			return {
				"setpieces": [
					["Twins_NorthBasaltArchMouth", Vector2(0.0, -12.0), 0.0],
					["Twins_RedCisternAmbushCourt", Vector2(0.0, 10.0), 0.0],
					["Twins_GuidesNeedleRimeSlot", Vector2(-22.0, 4.0), 0.35],
					["Twins_RockfallTimberGallery", Vector2(24.0, -4.0), -0.25],
					["Twins_CliffCutPassingBay", Vector2(-20.0, 24.0), 0.15],
				],
				"kits": [],
				"stations": [
					["twins_red_cistern_portcullis_rig", Vector2(18.0, 14.0), PI],
				],
			}
		"rangers.last_cairn":
			return {
				"setpieces": [
					["Frontier_RangersLastCairnAndSillStones", Vector2(0.0, 0.0), 0.0],
					["StalkerGate_KeptWayhouseAndTank", Vector2(-18.0, -10.0), 0.3],
				],
				"kits": [
					["tn-fly-m__v0", Vector2(16.0, 10.0), -0.4],
				],
				"stations": [],
			}
		_:
			if skind == "tarn" or stop_id.begins_with("tarn."):
				return {
					"setpieces": [
						["Godsgate_FourTongueRimeShrine", Vector2(0.0, 0.0), 0.0],
						["Twins_ThreeBreathsWindbreakBothy", Vector2(-16.0, 8.0), 0.35],
					],
					"kits": [],
					"stations": [],
				}
			var add_turret := stop_id == "gate.fork" or stop_id == "gate.west_1" or stop_id == "gate.ne_1"
			return {
				"setpieces": [
					["StalkerGate_KeptWayhouseAndTank", Vector2(0.0, 0.0), 0.0],
					["SEWall_GateBellFoghornCache", Vector2(14.0, 10.0), -0.3],
				],
				"kits": [
					["tn-ridge-m__v0", Vector2(-18.0, 10.0), 0.3],
				],
				"stations": [["stalker_pneumatic_gategun_turret", Vector2(0.0, 18.0), 0.0]] if add_turret else [],
			}


func _build_compound_registry(meta: Dictionary) -> void:
	compounds_node = Node3D.new()
	compounds_node.name = "GroundCompounds"
	add_child(compounds_node)

	setpieces_host = KratorTrailsideSetpieces.new()
	setpieces_host.name = "CompoundSetpieces"
	compounds_node.add_child(setpieces_host)

	_compound_specs.clear()
	_compound_stations.clear()
	var off: Array = meta.get("origin_offset_m", [0.0, 0.0])

	# 1. All inhabited Catch & Bowl sites (strictly skipping ancient_ruin so Hub 01 is NEVER touched or named!)
	for s_v in meta.get("sites", []):
		if not (s_v is Dictionary) or bool((s_v as Dictionary).get("ancient_ruin", false)):
			continue
		var s := s_v as Dictionary
		var sid := String(s.get("id", ""))
		var wx := float(s["x"]) - float(off[0])
		var wz := float(s["z"]) - float(off[1])
		var wy := float(host.height_at(wx, wz)) if (host != null and host.has_method("height_at")) else 0.0
		var layout := _site_compound_layout(sid)
		_compound_specs.append({
			"id": sid,
			"anchor": Vector3(wx, wy, wz),
			"is_outlaw": false,
			"layout": layout,
			"spawned": false,
			"root": null,
		})

	# 2. All named Twins, Stalker Gate, Tarn & Cairn stops (skipping godsgate.babalhawa since sbabalhawa01 covers that exact site)
	for sp_v in meta.get("stops", []):
		if not (sp_v is Dictionary):
			continue
		var sp := sp_v as Dictionary
		var stop_id := String(sp.get("id", ""))
		if stop_id == "godsgate.babalhawa":
			continue
		var skind := String(sp.get("kind", "waystation"))
		var spx := float(sp["px"])
		var spy := float(sp["py"])
		if skind == "tarn" and _water_img != null:
			for off_v in [Vector2(0.8, 0.6), Vector2(-0.8, 0.6), Vector2(0.8, -0.6), Vector2(-0.8, -0.6), Vector2(1.2, 0.0)]:
				var tx := clampi(int(round(spx + off_v.x - _box_x0)), 0, _water_img.get_width() - 1)
				var tz := clampi(int(round(spy + off_v.y - _box_y0)), 0, _water_img.get_height() - 1)
				if _water_img.get_pixel(tx, tz).r < 0.3:
					spx += off_v.x
					spy += off_v.y
					break
		var p := px_to_world(spx, spy)
		_compound_specs.append({
			"id": stop_id,
			"anchor": p,
			"is_outlaw": false,
			"layout": _stop_compound_layout(stop_id, skind),
			"spawned": false,
			"root": null,
		})

	# 3. Dedicated Catch Floor Trailside Setpiece Stops (White-Dragon Yardang Shelter & Stalker Ambush Wreck)
	for trail_stop in [
		{
			"id": "catch.whitedragon_yardang",
			"px": 1074.0, "py": 1412.0,
			"layout": {
				"setpieces": [
					["Catch_WhiteDragonYardangShelterSlot", Vector2(0.0, 0.0), 0.0],
					["Catch_YardangStormShelterAndWreck", Vector2(18.0, -10.0), -0.35],
				],
				"kits": [],
				"stations": [],
			},
		},
		{
			"id": "catch.stalker_ambush_wreck",
			"px": 1084.0, "py": 1442.0,
			"layout": {
				"setpieces": [
					["Catch_StalkerAmbushWreckAndHarpoonLine", Vector2(0.0, 0.0), 0.25],
					["Catch_SaltCrustTimberPlankway", Vector2(-16.0, 10.0), 0.0],
				],
				"kits": [],
				"stations": [],
			},
		},
	]:
		var tp := px_to_world(float(trail_stop["px"]), float(trail_stop["py"]))
		_compound_specs.append({
			"id": String(trail_stop["id"]),
			"anchor": tp,
			"is_outlaw": false,
			"layout": trail_stop["layout"],
			"spawned": false,
			"root": null,
		})

	# 4. Outlaw Brotherhood HQs (BF-05 Salt-Thirsters, BF-06 Glass-Eaters, BF-07 Tin-Skulls)
	for ol_v in meta.get("outlaws", []):
		if not (ol_v is Dictionary):
			continue
		var ol := ol_v as Dictionary
		var oid := String(ol.get("id", ""))
		var hq_px: Array = ol.get("hq_px", [1100, 1200])
		var hp := px_to_world(float(hq_px[0]), float(hq_px[1]))
		var sp_root := "Outlaws_BrokenCountAndSaltThirsters" if oid == "BF-05" else "Outlaws_GlassEatersAndTinSkulls"
		_compound_specs.append({
			"id": oid + "_Compound",
			"anchor": hp,
			"is_outlaw": true,
			"layout": {
				"setpieces": [[sp_root, Vector2(0.0, 0.0), 0.0]],
				"kits": [["tn-black-l__v0", Vector2(-16.0, 10.0), 0.4], ["tn-fly-m__v0", Vector2(14.0, -10.0), -0.3]],
				"stations": [],
			},
			"spawned": false,
			"root": null,
		})


func _materialize_compound(cspec: Dictionary) -> void:
	if bool(cspec.get("spawned", false)):
		return
	cspec["spawned"] = true
	var root := Node3D.new()
	root.name = ("Compound_" + String(cspec["id"])).validate_node_name()
	compounds_node.add_child(root)
	cspec["root"] = root

	var anchor: Vector3 = cspec["anchor"]
	var layout: Dictionary = cspec["layout"]

	# 1. Grounded Trailside & Oasis Setpieces
	for sp_item in layout.get("setpieces", []):
		var rname := String(sp_item[0])
		var off2: Vector2 = sp_item[1]
		var yaw := float(sp_item[2])
		var wx := anchor.x + off2.x
		var wz := anchor.z + off2.y
		var wy := float(host.height_at(wx, wz)) if (host != null and host.has_method("height_at")) else anchor.y
		var nrm := _terrain_normal_at(wx, wz)
		var mdh := _min_corner_dh(wx, wz, wy, 4.5)
		var inst := KratorTrailsideSetpieces.instantiate_setpiece(rname)
		if inst != null:
			inst.transform = KratorTrailsideSetpieces.compute_aligned_transform(rname, Vector3(wx, wy, wz), yaw, nrm, mdh)
			root.add_child(inst)
			if setpieces_host != null:
				var spec_d: Dictionary = KratorTrailsideSetpieces.SETPIECE_SPECS.get(rname, {}) as Dictionary
				setpieces_host.spawned_entries.append({
					"root_name": rname,
					"node": inst,
					"reg_pos": inst.position,
					"basis": inst.transform.basis,
					"title": String(spec_d.get("title", rname)),
					"prompt": String(spec_d.get("prompt", "Inspect Wayside Landmark")),
					"lore": String(spec_d.get("lore", "")),
				})

	# 2. Flanking Dasri Mudbrick / Qadad Village Structures & Black Goat-Hair Tents (lazy-loaded on first approach)
	for kt_item in layout.get("kits", []):
		var kname := String(kt_item[0])
		var off_k: Vector2 = kt_item[1]
		var yaw_k := float(kt_item[2])
		var kx := anchor.x + off_k.x
		var kz := anchor.z + off_k.y
		var ky := float(host.height_at(kx, kz)) if (host != null and host.has_method("height_at")) else anchor.y
		var k_mdh := _min_corner_dh(kx, kz, ky, 5.0)
		var k_inst := _instantiate_kit_piece(kname)
		if k_inst != null:
			k_inst.transform = Transform3D(Basis(Vector3.UP, yaw_k), Vector3(kx, ky + minf(0.0, k_mdh) - 0.18, kz))
			root.add_child(k_inst)

	# 3. Live Animated KratorHeroStationRig Workshop & Sanctuary Stations
	for st_item in layout.get("stations", []):
		var sid := String(st_item[0])
		var off_s: Vector2 = st_item[1]
		var yaw_s := float(st_item[2])
		var sx := anchor.x + off_s.x
		var sz := anchor.z + off_s.y
		var sy := float(host.height_at(sx, sz)) if (host != null and host.has_method("height_at")) else anchor.y
		var rig := KratorHeroStationRig.make(sid, Transform3D(Basis(Vector3.UP, yaw_s), Vector3(sx, sy - 0.04, sz)))
		if rig != null:
			root.add_child(rig)
			_compound_stations.append(rig)

	# 4. Ground-scale 1:1 Halted Caravan Pack-Beasts at Oasis & Guide-Path Compounds
	if not bool(cspec.get("is_outlaw", false)):
		var cid := String(cspec.get("id", "")).to_lower()
		var presets := ["dasri_salt_train", "xanadu_camel_caravan"]
		if cid.begins_with("twins.") or cid.contains("babalhawa") or cid.begins_with("tarn."):
			presets = ["two_horns_sinter_convoy", "two_horns_tube_pack"]
		elif cid.begins_with("gate.") or cid.begins_with("rangers.") or cid.contains("lasso"):
			presets = ["yuni_high_wagon", "two_horns_tube_pack"]
		if compound_caravan_spawner == null or not is_instance_valid(compound_caravan_spawner):
			compound_caravan_spawner = KratorCaravanSpawner.make()
			compound_caravan_spawner.name = "CompoundCaravans"
			compounds_node.add_child(compound_caravan_spawner)
		var csp := compound_caravan_spawner as KratorCaravanSpawner
		for bi: int in range(presets.size()):
			var b_rec := csp.spawn_fauna(
				"yak" if presets[bi] == "two_horns_sinter_convoy" else ("strongbow_basalt_mule" if presets[bi] == "two_horns_tube_pack" else ("bactrian-camel" if presets[bi] in ["xanadu_camel_caravan", "yuni_high_wagon"] else "dasri_train_salt_dromedary")),
				["Slot_Tack_TwoHorns"] if presets[bi] == "two_horns_sinter_convoy" else (["Slot_Tack_LavaTubePack"] if presets[bi] == "two_horns_tube_pack" else (["Slot_Tack_XanaduCaravan"] if presets[bi] in ["xanadu_camel_caravan", "yuni_high_wagon"] else ["Slot_Tack_SaltTrain"]))
			)
			if b_rec.is_empty():
				continue
			var broot := b_rec["root"] as Node3D
			var bx_c := anchor.x + 15.0 + float(bi) * 5.2
			var bz_c := anchor.z - 13.0 + float(bi) * 3.4
			var by_c := float(host.height_at(bx_c, bz_c)) if (host != null and host.has_method("height_at")) else anchor.y
			broot.transform = Transform3D(Basis(Vector3.UP, -0.55 + float(bi) * 0.65), Vector3(bx_c, by_c, bz_c))
			root.add_child(broot)


func _sync_compounds(eye: Vector3) -> void:
	if compounds_node == null:
		return
	for cspec: Dictionary in _compound_specs:
		var anchor: Vector3 = cspec["anchor"]
		var d_xz := Vector2(eye.x - anchor.x, eye.z - anchor.z).length()
		var d_3d := eye.distance_to(anchor)
		var is_outlaw := bool(cspec.get("is_outlaw", false))
		var allowed := (outlaws_enabled and (outlaws_node == null or outlaws_node.visible)) if is_outlaw else true
		if d_xz <= COMPOUND_SPAWN_RADIUS and d_3d <= COMPOUND_HIDE_RADIUS and allowed:
			if not bool(cspec["spawned"]):
				_materialize_compound(cspec)
			var rnode := cspec["root"] as Node3D
			if rnode != null:
				rnode.visible = true
		elif bool(cspec["spawned"]):
			var rnode2 := cspec["root"] as Node3D
			if rnode2 != null and (d_xz > COMPOUND_HIDE_RADIUS or not allowed):
				rnode2.visible = false


func interact_nearest(viewer_pos: Vector3, forward_xz: Vector2 = Vector2.ZERO, ui_ref: Node = null) -> Dictionary:
	var near_st := KratorHeroStationRig.find_nearest_interactable(_compound_stations, viewer_pos, 5.0, forward_xz)
	if near_st != null and near_st.has_method("trigger_interaction"):
		var res: Dictionary = near_st.call("trigger_interaction", null)
		if ui_ref != null and ui_ref.has_method("set_detail_text"):
			ui_ref.call("set_detail_text", "HERO STATION — " + String(res.get("title", "")), String(res.get("lore", "")), true)
		return res
	if setpieces_host != null:
		var near_sp := setpieces_host.find_nearest_interactable(viewer_pos, 6.0)
		if not near_sp.is_empty():
			var res2 := setpieces_host.trigger_interaction(near_sp, null)
			if ui_ref != null and ui_ref.has_method("set_detail_text"):
				ui_ref.call("set_detail_text", "WAYSIDE LANDMARK — " + String(res2.get("title", "")), String(res2.get("lore", "")), true)
			return res2
	return {}
