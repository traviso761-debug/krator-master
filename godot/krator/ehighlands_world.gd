# THE EASTERN HIGHLANDS PLATEAU (`e highlands`), GODOT-NATIVE OPEN WORLD (`godot/krator/ehighlands_world.gd`)
#
#   godot --path godot res://ehighlands.tscn
#   godot --path godot res://ehighlands.tscn -- --at=guari --ley=1 --hour=14.5
#   godot --path godot res://ehighlands.tscn -- --ley=1 --shot-pois=C:/path/to/out
#
# Built on `res://data/ehighlands-world/` (276x415 samples at 2 km/px, 552x830 km, -2,416..6,880 m) with:
#   - Dedicated `ehighlands_ground.gdshader` using `res://data/ground_layers/ehighlands/layers.json` (puna/turf/ignimbrite/scree)
#   - Volumetric `HeightMapShape3D` ground collider (0 ConcavePolygonShape3D, 0 Label3D)
#   - Ancient highways (`R`), modular highland trail pieces & basalt apacheta cairns (`T`),
#     all 26 MR-0 Megaliths & 3 Eye-Stones via `KMegalith` with live lunar phase sync,
#     toggleable LEY-1/2/3 & 15 spurs (`L` / `--ley=1`), and 21 regional caravan routes (`ehighlands_sim.json`).
extends Node3D

const DATA := "res://data/ehighlands-world/"
const LAYERS_JSON := "res://data/ground_layers/ehighlands/layers.json"
const GROUND_SHADER := preload("res://shaders/ehighlands_ground.gdshader")
const KratorSky := preload("res://krator/sky.gd")
const KratorEHighlandsNetworkScript := preload("res://krator/ehighlands_network.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")

const WALK_H := 1.8

var meta := {}
var sky_node: Node3D
var env: WorldEnvironment
var sun: DirectionalLight3D
var fx: KratorAtmosFx
var cam: Camera3D
var terrain: MeshInstance3D
var terrain_body: StaticBody3D
var terrain_mat: ShaderMaterial
var water: MeshInstance3D
var network: KratorEHighlandsNetwork

var layer_albedo_arr: Texture2DArray
var layer_nr_arr: Texture2DArray
var eh_height_tex: ImageTexture
var eh_climate_tex: ImageTexture

var _heights := PackedFloat32Array()
var _wlevels := PackedFloat32Array()
var _wmask := PackedFloat32Array()
var _rain_mm := PackedFloat32Array()
var _temp_c := PackedFloat32Array()
var _inside := PackedFloat32Array()
var _nx := 0
var _nz := 0
var _m := 2000.0
var _lo := 0.0
var _hi := 1.0

var ui: KratorHostUI
var _btn_highways: Button
var _btn_trails: Button
var _btn_ley: Button
var _wx_btns := {}

var walk_mode := false
var first_person := false
var walker_pos := Vector3.ZERO
var _walker_holder: Node3D
var avatar_rig: PlayerAvatar.WalkerAvatarRig = null
var _walk_yaw := 0.0
var chase_dist := 9.0
var speed_mul := 1.0
var minute := 14.5 * 60.0
var clock_rate := 0.0
var _gi_on := false
var _last_sync_min := -1.0

var _shot_pois_dir := ""
var _shot_items: Array[Dictionary] = []
var _shot_idx := 0
var _shot_frames := 0
var _init_frames := 0


func _ready() -> void:
	var f := FileAccess.open(DATA + "meta.json", FileAccess.READ)
	if f == null:
		push_error("ehighlands_world: missing " + DATA + "meta.json")
		return
	var txt := f.get_as_text().lstrip("\ufeff")
	f.close()
	var parsed = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		push_error("ehighlands_world: invalid meta.json")
		return
	meta = parsed
	_m = float(meta.get("m_per_sample", 2000.0))
	_lo = float(meta["height"]["lo"])
	_hi = float(meta["height"]["hi"])
	minute = float(_arg("hour", "14.5")) * 60.0

	_load_rasters()
	_build_sky()
	_build_terrain()
	_build_water()
	_setup_camera(_arg("at", "overview"))

	fx = KratorAtmosFx.new()
	fx.name = "AtmosFx"
	add_child(fx)
	if _arg("nofog", "") != "":
		fx.fog_scale = 0.0
	elif _arg("weather", "clear") == "clear":
		# Thin 0.72 atm high-plateau clear air lets the entire polygon & ley network read from orbit
		fx.fog_scale = 0.22
	fx.bind(env, sun, sky_node, self)
	_apply_weather(_arg("weather", "clear"))

	network = KratorEHighlandsNetworkScript.new()
	network.name = "Network"
	network.ley_visible = (_arg("ley", "0") == "1" or _arg("ley", "0") == "true")
	add_child(network)
	network.bind(self, cam, sky_node)

	_walker_holder = Node3D.new()
	_walker_holder.name = "Walker"
	add_child(_walker_holder)
	avatar_rig = PlayerAvatar.attach_to_walker(_walker_holder, 0.0, null)
	_snap_walker()

	_build_ui()
	_setup_shot_pois(_arg("shot-pois", _arg("shot_pois", "")))


func _arg(key: String, def: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--" + key + "="):
			return a.substr(key.length() + 3)
		elif a == "--" + key:
			return "1"
	return def


func _px_x(px: float) -> float:
	var bx: Array = meta.get("box_px", [0, 0, 0, 0])
	return (px - float(bx[0])) * _m


func _px_z(py: float) -> float:
	var bx: Array = meta.get("box_px", [0, 0, 0, 0])
	return (py - float(bx[1])) * _m


func _load_rasters() -> void:
	var him := Image.new()
	if him.load(DATA + "height.png") != OK:
		push_error("ehighlands_world: cannot load height.png")
		return
	_nx = him.get_width()
	_nz = him.get_height()
	var n_tot := _nx * _nz
	_heights.resize(n_tot)
	_wlevels.resize(n_tot)
	_wmask.resize(n_tot)
	_rain_mm.resize(n_tot)
	_temp_c.resize(n_tot)
	_inside.resize(n_tot)

	var wim := Image.new()
	var has_w := wim.load(DATA + "water.png") == OK and wim.get_width() == _nx and wim.get_height() == _nz
	var lim := Image.new()
	var has_l := lim.load(DATA + "wlevel.png") == OK and lim.get_width() == _nx and lim.get_height() == _nz
	var rim := Image.new()
	var has_r := rim.load(DATA + "rain.png") == OK and rim.get_width() == _nx and rim.get_height() == _nz
	var tim := Image.new()
	var has_t := tim.load(DATA + "temp.png") == OK and tim.get_width() == _nx and tim.get_height() == _nz
	var iim := Image.new()
	var has_i := iim.load(DATA + "inside.png") == OK and iim.get_width() == _nx and iim.get_height() == _nz

	var hf_bytes := PackedByteArray()
	hf_bytes.resize(n_tot * 4)
	var clim_bytes := PackedByteArray()
	clim_bytes.resize(n_tot * 4)

	for z in range(_nz):
		for x in range(_nx):
			var idx := z * _nx + x
			var h := _lo + him.get_pixel(x, z).r * (_hi - _lo)
			var wm := (1.0 if wim.get_pixel(x, z).r > 0.5 else 0.0) if has_w else 0.0
			var wl := (_lo + lim.get_pixel(x, z).r * (_hi - _lo)) if (has_l and wm > 0.5) else h
			var rm := (rim.get_pixel(x, z).r * 4000.0) if has_r else 420.0
			var tc := (tim.get_pixel(x, z).r * 255.0 - 90.0) if has_t else 4.0
			var ins := iim.get_pixel(x, z).r if has_i else 1.0
			_heights[idx] = h
			_wmask[idx] = wm
			_wlevels[idx] = wl
			_rain_mm[idx] = rm
			_temp_c[idx] = tc
			_inside[idx] = ins

			hf_bytes.encode_float(idx * 4, h)
			var c4 := idx * 4
			clim_bytes[c4] = clampi(int(roundf((rm / 4000.0) * 255.0)), 0, 255)
			clim_bytes[c4 + 1] = clampi(int(roundf(tc + 90.0)), 0, 255)
			clim_bytes[c4 + 2] = clampi(int(roundf(ins * 255.0)), 0, 255)
			clim_bytes[c4 + 3] = clampi(int(roundf(wm * 255.0)), 0, 255)

	var him_f := Image.create_from_data(_nx, _nz, false, Image.FORMAT_RF, hf_bytes)
	eh_height_tex = ImageTexture.create_from_image(him_f)
	var cim := Image.create_from_data(_nx, _nz, false, Image.FORMAT_RGBA8, clim_bytes)
	eh_climate_tex = ImageTexture.create_from_image(cim)


func height_at(wx: float, wz: float) -> float:
	if _nx == 0:
		return 0.0
	var fx := clampf(wx / _m, 0.0, float(_nx - 1))
	var fz := clampf(wz / _m, 0.0, float(_nz - 1))
	var x0 := int(floorf(fx))
	var z0 := int(floorf(fz))
	var x1 := mini(x0 + 1, _nx - 1)
	var z1 := mini(z0 + 1, _nz - 1)
	var tx := fx - float(x0)
	var tz := fz - float(z0)
	var h00 := _heights[z0 * _nx + x0]
	var h10 := _heights[z0 * _nx + x1]
	var h01 := _heights[z1 * _nx + x0]
	var h11 := _heights[z1 * _nx + x1]
	return lerpf(lerpf(h00, h10, tx), lerpf(h01, h11, tx), tz)


func _slope(wx: float, wz: float) -> float:
	var d := _m * 0.5
	var hx0 := height_at(wx - d, wz)
	var hx1 := height_at(wx + d, wz)
	var hz0 := height_at(wx, wz - d)
	var hz1 := height_at(wx, wz + d)
	var dx := (hx1 - hx0) / (2.0 * d)
	var dz := (hz1 - hz0) / (2.0 * d)
	return clampf(sqrt(dx * dx + dz * dz), 0.0, 2.5)


func _build_sky() -> void:
	sky_node = KratorSky.new()
	sky_node.name = "KratorSky"
	sky_node.site_px = Vector2(1074.0, 888.0)
	sky_node.pressure = 0.72
	sky_node.cover = 0.14
	sky_node.hour = fposmod(minute / 60.0, 24.0)
	sky_node.day = 75.0
	add_child(sky_node)
	sky_node.set_process(false)
	for ch in sky_node.get_children():
		if ch is WorldEnvironment:
			env = ch
			break
	if env != null and env.environment != null:
		var e := env.environment
		e.tonemap_mode = Environment.TONE_MAPPER_AGX
		e.tonemap_agx_contrast = 1.22
		e.tonemap_agx_white = 14.0
		e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		e.ambient_light_sky_contribution = 0.56
		e.ambient_light_energy = 0.78
		e.glow_enabled = true
		e.glow_intensity = 0.20
		e.glow_bloom = 0.02
	sun = sky_node.sun
	if sun != null:
		sun.shadow_enabled = _arg("noshadow", "") == ""
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		sun.directional_shadow_max_distance = 3500.0


func _bind_layers(sh: ShaderMaterial) -> void:
	var f := FileAccess.open(LAYERS_JSON, FileAccess.READ)
	if f == null:
		return
	var doc = JSON.parse_string(f.get_as_text())
	f.close()
	if not (doc is Dictionary):
		return
	var rows: Array = (doc as Dictionary).get("layers", [])
	if rows.is_empty():
		return
	var alb: Array[Image] = []
	var nr: Array[Image] = []
	var tiles := PackedFloat32Array()
	var base := LAYERS_JSON.get_base_dir() + "/"
	for r_v in rows:
		if not (r_v is Dictionary):
			continue
		var r: Dictionary = r_v
		var ia := Image.load_from_file(base + String(r["albedo"]))
		var inr := Image.load_from_file(base + String(r["normal_rough"]))
		if ia == null or inr == null:
			continue
		ia.convert(Image.FORMAT_RGB8)
		ia.generate_mipmaps()
		inr.convert(Image.FORMAT_RGBA8)
		inr.generate_mipmaps()
		alb.append(ia)
		nr.append(inr)
		tiles.append(float(r.get("tile_m", 2.0)))
	if alb.is_empty():
		return
	var ta := Texture2DArray.new()
	var tn := Texture2DArray.new()
	if ta.create_from_images(alb) != OK or tn.create_from_images(nr) != OK:
		return
	layer_albedo_arr = ta
	layer_nr_arr = tn
	sh.set_shader_parameter("gl_albedo", ta)
	sh.set_shader_parameter("gl_nr", tn)
	sh.set_shader_parameter("tile_m", tiles)
	sh.set_shader_parameter("has_layers", true)


func _build_terrain() -> void:
	if _nx < 2 or _nz < 2:
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(_nz):
		for x in range(_nx):
			var wx := float(x) * _m
			var wz := float(z) * _m
			var h := _heights[z * _nx + x]
			st.set_uv(Vector2(float(x) / float(_nx - 1), float(z) / float(_nz - 1)))
			st.add_vertex(Vector3(wx, h, wz))
	for z in range(_nz - 1):
		for x in range(_nx - 1):
			var a := z * _nx + x
			var b := a + 1
			var c := a + _nx
			var d := c + 1
			st.add_index(a); st.add_index(b); st.add_index(c)
			st.add_index(b); st.add_index(d); st.add_index(c)
	st.generate_normals()

	terrain = MeshInstance3D.new()
	terrain.name = "Terrain"
	terrain.mesh = st.commit()
	terrain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	terrain_mat = ShaderMaterial.new()
	terrain_mat.shader = GROUND_SHADER
	var span_v := Vector2(float(_nx - 1) * _m, float(_nz - 1) * _m)
	terrain_mat.set_shader_parameter("eh_world_span", span_v)
	terrain_mat.set_shader_parameter("eh_grid_dims", Vector2(float(_nx), float(_nz)))
	if eh_height_tex != null and eh_climate_tex != null:
		terrain_mat.set_shader_parameter("eh_height_tex", eh_height_tex)
		terrain_mat.set_shader_parameter("eh_climate_tex", eh_climate_tex)
		terrain_mat.set_shader_parameter("has_eh_maps", true)
	_bind_layers(terrain_mat)
	terrain.material_override = terrain_mat
	add_child(terrain)

	# Volumetric HeightMapShape3D collider (zero ConcavePolygonShape3D!)
	var hm := HeightMapShape3D.new()
	hm.map_width = _nx
	hm.map_depth = _nz
	hm.map_data = _heights
	var cs := CollisionShape3D.new()
	cs.shape = hm
	cs.scale = Vector3(_m, 1.0, _m)
	terrain_body = StaticBody3D.new()
	terrain_body.name = "TerrainBody"
	terrain_body.position = Vector3(span_v.x * 0.5, 0.0, span_v.y * 0.5)
	terrain_body.add_child(cs)
	add_child(terrain_body)


func _build_water() -> void:
	if _nx < 2 or _nz < 2:
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var v_cnt := 0
	for z in range(_nz - 1):
		for x in range(_nx - 1):
			var i0 := z * _nx + x
			var i1 := i0 + 1
			var i2 := i0 + _nx
			var i3 := i2 + 1
			if _wmask[i0] + _wmask[i1] + _wmask[i2] + _wmask[i3] < 3.5:
				continue
			var y0 := _wlevels[i0] + 0.6
			var y1 := _wlevels[i1] + 0.6
			var y2 := _wlevels[i2] + 0.6
			var y3 := _wlevels[i3] + 0.6
			var x0 := float(x) * _m
			var z0 := float(z) * _m
			var x1 := float(x + 1) * _m
			var z1 := float(z + 1) * _m
			st.set_normal(Vector3.UP); st.set_uv(Vector2(0, 0)); st.add_vertex(Vector3(x0, y0, z0))
			st.set_normal(Vector3.UP); st.set_uv(Vector2(1, 0)); st.add_vertex(Vector3(x1, y1, z0))
			st.set_normal(Vector3.UP); st.set_uv(Vector2(0, 1)); st.add_vertex(Vector3(x0, y2, z1))
			st.set_normal(Vector3.UP); st.set_uv(Vector2(0, 1)); st.add_vertex(Vector3(x0, y2, z1))
			st.set_normal(Vector3.UP); st.set_uv(Vector2(1, 0)); st.add_vertex(Vector3(x1, y1, z0))
			st.set_normal(Vector3.UP); st.set_uv(Vector2(1, 1)); st.add_vertex(Vector3(x1, y3, z1))
			v_cnt += 6
	if v_cnt == 0:
		return
	water = MeshInstance3D.new()
	water.name = "Water"
	water.mesh = st.commit()
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wm := StandardMaterial3D.new()
	wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wm.cull_mode = BaseMaterial3D.CULL_DISABLED
	wm.albedo_color = Color(0.16, 0.44, 0.56, 0.72)
	wm.roughness = 0.22
	var ntex_img := Image.new()
	if ntex_img.load("res://data/ground_layers/ehighlands/tex/layer_1_turf.nr.webp") == OK:
		ntex_img.generate_mipmaps()
		wm.normal_enabled = true
		wm.normal_texture = ImageTexture.create_from_image(ntex_img)
		wm.normal_scale = 0.08
	water.material_override = wm
	add_child(water)


func _site_by_name(q: String) -> Dictionary:
	var ql := q.to_lower()
	for s_v in meta.get("sites", []):
		if s_v is Dictionary:
			var s: Dictionary = s_v
			if str(s.get("id", "")).to_lower() == ql or str(s.get("name", "")).to_lower().contains(ql):
				return s
	return {}


func _setup_camera(at: String) -> void:
	cam = Camera3D.new()
	cam.set_script(load("res://krator/fly_camera.gd"))
	cam.near = 2.0
	cam.far = 900000.0
	cam.fov = 58.0
	add_child(cam)
	cam.current = true
	_move_cam_to_slug(at)


func _move_cam_to_slug(at: String) -> void:
	var s := _site_by_name(at)
	if not s.is_empty():
		var wx := _px_x(float(s["px"]))
		var wz := _px_z(float(s["py"]))
		var gy := height_at(wx, wz)
		var eye := Vector3(wx - 4500.0, gy + 3200.0, wz + 5500.0)
		var tgt := Vector3(wx, gy + 40.0, wz)
		cam.call("look_from", eye, tgt)
		cam.speed = 6500.0
		walker_pos = Vector3(wx, gy, wz)
	else:
		var cx := float(_nx) * _m * 0.50
		var cz := float(_nz) * _m * 0.52
		var gy := height_at(cx, cz)
		var eye := Vector3(cx + 85000.0, 145000.0, cz + 210000.0)
		var tgt := Vector3(cx, gy, cz)
		cam.call("look_from", eye, tgt)
		cam.speed = 18000.0
		walker_pos = Vector3(cx, gy, cz)


func _snap_walker() -> void:
	walker_pos.y = height_at(walker_pos.x, walker_pos.z)
	if _walker_holder != null:
		_walker_holder.global_position = walker_pos
		_walker_holder.visible = walk_mode
	if avatar_rig != null:
		avatar_rig.sync_walker(0.0, walk_mode, first_person, Vector3.ZERO, _walk_yaw, false)


func _set_walk_mode(on: bool) -> void:
	walk_mode = on
	if walk_mode:
		walker_pos.x = clampf(cam.global_position.x, 0.0, float(_nx - 1) * _m)
		walker_pos.z = clampf(cam.global_position.z, 0.0, float(_nz - 1) * _m)
		walker_pos.y = height_at(walker_pos.x, walker_pos.z)
		_snap_walker()
		cam.set_process_unhandled_input(false)
		cam.call("look_from", walker_pos + Vector3(0.0, WALK_H if first_person else 4.5, 0.0 if first_person else chase_dist), walker_pos + Vector3(0.0, 1.4, 0.0))
	else:
		if _walker_holder != null:
			_walker_holder.visible = false
		cam.set_process_unhandled_input(true)


func _apply_weather(kind_raw: String) -> void:
	if fx == null:
		return
	var map_w := {"clear": "clear", "mist": "monsoon", "gale": "gale", "whiteout": "whiteout"}
	var k := str(map_w.get(kind_raw, kind_raw))
	if not KratorAtmosFx.KINDS.has(k):
		k = "clear"
	fx.set_kind(k)
	for wk in _wx_btns.keys():
		(_wx_btns[wk] as Button).button_pressed = (wk == kind_raw)


func _build_pois() -> Array:
	var list: Array = []
	var cx := float(_nx) * _m * 0.50
	var cz := float(_nz) * _m * 0.52
	list.append({
		"label": "Overview: Eastern Highlands Plateau (LEY-1/2/3)",
		"eye": Vector3(cx + 38000.0, 68000.0, cz + 110000.0),
		"target": Vector3(cx, height_at(cx, cz), cz),
		"file": "01_overview_leys.png",
	})
	# All 11 settlements
	var order_ids := [
		"s5p5j083tj", "sguariqorip1", "sguariviejo1", "sguariumapa1", "sguarikallp1", "sguarichaki1",
		"stalei000001", "stalei000005", "stalei000002", "stalei000003", "stalei000004"
	]
	for sid in order_ids:
		var s := _site_by_name(sid)
		if s.is_empty():
			continue
		var wx := _px_x(float(s["px"]))
		var wz := _px_z(float(s["py"]))
		var gy := height_at(wx, wz)
		var fslug := str(s.get("name", sid)).to_lower().replace(" ", "_").replace("'", "")
		list.append({
			"label": "%s (%s · %d m)" % [str(s["name"]), str(s.get("polity", "")).capitalize(), int(round(gy))],
			"eye": Vector3(wx - 4200.0, gy + 2800.0, wz + 5200.0),
			"target": Vector3(wx, gy + 45.0, wz),
			"file": "site_%s.png" % fslug,
		})
	# Key megaliths, eye-stones & trails
	if network.megalith_records.has("mg_umapampa_circle"):
		var mp: Vector3 = network.megalith_records["mg_umapampa_circle"]["pos"]
		list.append({
			"label": "Megalith: Umapampa Seven-Monolith Lunar Circle",
			"eye": mp + Vector3(0.0, 34.0, 88.0),
			"target": mp + Vector3(0.0, 9.0, 0.0),
			"file": "03_umapampa_circle.png",
		})
	if network.eye_records.has("es_tiguantin_pass"):
		var ep: Vector3 = network.eye_records["es_tiguantin_pass"]["pos"]
		list.append({
			"label": "Eye-Stone: Tiguantin Pass Wayside Marker",
			"eye": ep + Vector3(-5.0, 3.8, -14.0),
			"target": ep + Vector3(0.0, 2.2, 0.0),
			"file": "04_tiguantin_eye_stone.png",
		})
	if network.megalith_records.has("mg_ai_north_gate"):
		var ap: Vector3 = network.megalith_records["mg_ai_north_gate"]["pos"]
		list.append({
			"label": "Megalith: Airuna North Gate & Hill Talei Spurs",
			"eye": ap + Vector3(-28.0, 20.0, 60.0),
			"target": ap + Vector3(0.0, 8.0, 0.0),
			"file": "05_airuna_megalith.png",
		})
	if network.apacheta_positions.size() > 2:
		var cp: Vector3 = network.apacheta_positions[mini(2, network.apacheta_positions.size() - 1)]
		list.append({
			"label": "Highland Trail & Stone Apacheta Cairn",
			"eye": cp + Vector3(-16.0, 12.0, 28.0),
			"target": cp + Vector3(0.0, 4.5, 0.0),
			"file": "06_apacheta_cairn.png",
		})
	return list


func _go_to_poi(p: Dictionary) -> void:
	if p.is_empty():
		return
	var eye: Vector3 = p.get("eye", cam.global_position)
	var tgt: Vector3 = p.get("target", Vector3.ZERO)
	if walk_mode:
		_set_walk_mode(false)
		ui.btn_walk.button_pressed = false
	cam.call("look_from", eye, tgt)
	var dist := eye.distance_to(tgt)
	cam.speed = clampf(dist * 0.25, 18.0, 24000.0) * speed_mul
	walker_pos = Vector3(tgt.x, height_at(tgt.x, tgt.z), tgt.z)
	_snap_walker()


func _build_ui() -> void:
	ui = KratorHostUI.new()
	ui.name = "HostUI"
	add_child(ui)
	ui.set_standalone_mode(true)
	ui.case_opt.visible = false
	ui.btn_flora.visible = false
	ui.btn_builds.visible = false
	ui.btn_ride.visible = false

	var r_lay := ui.btn_map.get_parent() as HBoxContainer
	if r_lay != null:
		_btn_highways = KratorHostUI._make_btn("Highways (R)", "Show / hide Ancient highways & roads (R)", true)
		_btn_highways.button_pressed = network.highways_visible
		_btn_highways.toggled.connect(func(on: bool): network.set_highways_visible(on))
		r_lay.add_child(_btn_highways)

		_btn_trails = KratorHostUI._make_btn("Trails (T)", "Show / hide highland trail pieces & basalt apachetas (T)", true)
		_btn_trails.button_pressed = network.trails_visible
		_btn_trails.toggled.connect(func(on: bool): network.set_trails_visible(on))
		r_lay.add_child(_btn_trails)

		_btn_ley = KratorHostUI._make_btn("Ley Lines (L)", "Show / hide LEY-1/2/3 & 15 MR-0 spurs (L)", true)
		_btn_ley.button_pressed = network.ley_visible
		_btn_ley.toggled.connect(func(on: bool): network.set_ley_visible(on))
		r_lay.add_child(_btn_ley)

	var r_wx := HBoxContainer.new()
	r_wx.add_child(KratorHostUI._tag_lbl("Weather:"))
	for row_v in [["clear", "Clear"], ["mist", "Mist"], ["gale", "Wind"], ["whiteout", "Whiteout"]]:
		var wid := String(row_v[0])
		var wlbl := String(row_v[1])
		var wb := KratorHostUI._make_btn(wlbl, "Eastern Highlands weather: " + wlbl, true)
		wb.button_pressed = (wid == "clear")
		wb.pressed.connect(func(): _apply_weather(wid))
		r_wx.add_child(wb)
		_wx_btns[wid] = wb
	ui.left_body.add_child(r_wx)

	ui.set_custom_pois(_build_pois())
	ui.poi_selected.connect(_go_to_poi)
	ui.walk_toggled.connect(_set_walk_mode)
	ui.first_person_toggled.connect(func(on: bool):
		first_person = on
		_snap_walker()
	)
	ui.hour_changed.connect(func(hv: float):
		minute = clampf(hv * 60.0, 0.0, 1440.0)
		if sky_node != null:
			sky_node.hour = fposmod(minute / 60.0, 24.0)
	)
	ui.clock_rate_selected.connect(func(r: float): clock_rate = r)
	ui.speed_selected.connect(func(m: float): speed_mul = m)
	ui.gallery_requested.connect(func(): KratorGalleryNav.return_to_gallery(get_tree()))
	ui.sync_standalone_state("Eastern Highlands Plateau", minute / 60.0, clock_rate, _gi_on, false)
	if _arg("hide-ui", "") != "" or _arg("hide_ui", "") != "":
		ui.set_chrome_visible(false)


func _setup_shot_pois(dir_path: String) -> void:
	if dir_path == "":
		return
	_shot_pois_dir = dir_path.replace("\\", "/")
	DirAccess.make_dir_recursive_absolute(_shot_pois_dir)
	var all_pois := _build_pois()
	var wanted := [
		"01_overview_leys.png",
		"site_guari.png",
		"03_umapampa_circle.png",
		"04_tiguantin_eye_stone.png",
		"05_airuna_megalith.png",
		"06_apacheta_cairn.png",
		"site_tiguantin_viejo.png",
	]
	_shot_items.clear()
	for wf in wanted:
		for p in all_pois:
			if str(p.get("file", "")) == wf:
				_shot_items.append(p)
				break
	if not _shot_items.is_empty():
		_go_to_poi(_shot_items[0])
		_shot_idx = 0
		_shot_frames = 0


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey:
		var k := e as InputEventKey
		if k.pressed and not k.echo:
			if k.keycode == KEY_R and _btn_highways != null:
				_btn_highways.button_pressed = not network.highways_visible
			elif k.keycode == KEY_T and _btn_trails != null:
				_btn_trails.button_pressed = not network.trails_visible
			elif k.keycode == KEY_L and _btn_ley != null:
				_btn_ley.button_pressed = not network.ley_visible
			elif k.keycode == KEY_F2:
				KratorGalleryNav.return_to_gallery(get_tree())


func _process(dt: float) -> void:
	if clock_rate > 0.0:
		minute = fposmod(minute + dt * clock_rate, 1440.0)
	if sky_node != null:
		sky_node.hour = fposmod(minute / 60.0, 24.0)
	if ui != null and absf(minute - _last_sync_min) >= 0.5:
		_last_sync_min = minute
		ui.sync_standalone_state("Eastern Highlands Plateau", minute / 60.0, clock_rate, _gi_on, false)

	if _shot_pois_dir != "" and not _shot_items.is_empty():
		_init_frames += 1
		if _init_frames < 8:
			return
		_shot_frames += 1
		if _shot_frames >= 22:
			var cur := _shot_items[_shot_idx]
			var out_p := _shot_pois_dir.path_join(str(cur["file"]))
			var img := get_viewport().get_texture().get_image()
			if img != null:
				img.save_png(out_p)
				print("shot [%d/%d] %s" % [_shot_idx + 1, _shot_items.size(), out_p])
			_shot_idx += 1
			if _shot_idx >= _shot_items.size():
				get_tree().quit(0)
				return
			_go_to_poi(_shot_items[_shot_idx])
			_shot_frames = 0
