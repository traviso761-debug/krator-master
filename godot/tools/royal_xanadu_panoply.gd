extends Node3D
## FAST ROYAL XANADU INTERIOR & STREET PANOPLY SHOT HARNESS (`godot/tools/royal_xanadu_panoply.gd`)
## Builds the full Royal Xanadu Erehwon City (`XaErehwonCityTown`) on a warm late-afternoon Vulkan Forward+ sky
## and captures 18 representative interior shots (all classes of residential spaces, 5 distinct shop specialties,
## 3 active multi-bay workshops, Harbour Sailor Tavern, Grand Copper-Samovar Teahouse, and Caravanserai Inn)
## plus 2 street-level bazaar sign & sprinkled garden check shots!

const XaErehwonCityTown := preload("res://xanadu/xa_erehwon_city_town.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const KWorkers := preload("res://krator/kworkers.gd")

const TARGETS := [
	{"file": "rx_panoply_01_res_poor_porter_cottage.png", "label": "Residential (Poor — Working Porter Cottage)", "role": "residential", "wealth": "poor", "sub_kind": "living", "idx": 0, "cam_left": false},
	{"file": "rx_panoply_02_res_poor_fisher_dwelling.png", "label": "Residential (Poor — Lakeshore Fisher Dwelling)", "role": "residential", "wealth": "poor", "sub_kind": "living", "idx": 1, "cam_left": true, "prefer_no_stair": true},
	{"file": "rx_panoply_03_res_mid_clerk_townhouse.png", "label": "Residential (Middle — Chancery Clerk & Scribe Townhouse)", "role": "residential", "wealth": "mid", "persona_even": true, "cam_left": true},
	{"file": "rx_panoply_04_res_mid_weaver_house.png", "label": "Residential (Middle — Artisan Silk-Weaver House)", "role": "residential", "wealth": "mid", "persona_odd": true, "cam_left": false},
	{"file": "rx_panoply_05_res_rich_courtier_salon.png", "label": "Residential (Rich — Patrician Courtier & Music Salon)", "role": "residential", "wealth": "rich", "sub_kind": "salon", "persona_even": true, "cam_left": false},
	{"file": "rx_panoply_06_res_rich_merchant_salon.png", "label": "Residential (Rich — Merchant-Prince Reception Salon)", "role": "residential", "wealth": "rich", "sub_kind": "salon", "persona_odd": true, "cam_left": true},
	{"file": "rx_panoply_07_res_upper_bedchamber.png", "label": "Residential (Upper-Storey Patrician Bedchamber)", "role": "residential", "wealth": "rich", "sub_kind": "bedroom", "cam_left": false},
	{"file": "rx_panoply_08_shop_spice_tea_factor.png", "label": "Shop (Saffron, Tea & Cacao Factor)", "role": "shop", "specialty": "spice_tea_factor", "cam_left": true},
	{"file": "rx_panoply_09_shop_silk_carpet_draper.png", "label": "Shop (Silk, Brocade & Court Carpet Draper)", "role": "shop", "specialty": "silk_carpet_draper", "cam_left": false},
	{"file": "rx_panoply_10_shop_bookseller_scribe.png", "label": "Shop (Bookseller, Mapmaker & Calligrapher)", "role": "shop", "specialty": "bookseller_scribe", "cam_left": true},
	{"file": "rx_panoply_11_shop_goldsmith_changer.png", "label": "Shop (Goldsmith, Assayer & Moneychanger)", "role": "shop", "specialty": "goldsmith_changer", "cam_left": true},
	{"file": "rx_panoply_12_shop_tannur_bakery.png", "label": "Shop (Ward Tannur Bakery & Flatbread Shop)", "role": "shop", "specialty": "baker_tannur", "cam_left": false},
	{"file": "rx_panoply_13_workshop_smithy_forge.png", "label": "Workshop (Blacksmith, Tool & Bronze Forge)", "role": "workshop", "craft": "smithy_forge", "cam_left": false},
	{"file": "rx_panoply_14_workshop_silk_loom_hall.png", "label": "Workshop (Imperial Silk Loom & Dyeworks Hall)", "role": "workshop", "craft": "weaver_loom", "cam_left": true},
	{"file": "rx_panoply_15_workshop_fermentary_still.png", "label": "Workshop (Fruit-Wine Fermentary & Copper Stillhouse)", "role": "workshop", "craft": "fermentary_still", "cam_left": false},
	{"file": "rx_panoply_16_tavern_sailor_taproom.png", "label": "Tavern (Harbour Sailor Taproom & Supper House)", "role": "tavern", "archetype": "harbour_sailor_tavern", "cam_left": true, "min_side": 8.0, "max_side": 15.0},
	{"file": "rx_panoply_17_teahouse_grand_samovar.png", "label": "Teahouse (Grand Copper-Samovar Teahouse)", "role": "tavern", "archetype": "grand_samovar_teahouse", "cam_left": false, "min_side": 8.2, "max_side": 15.0},
	{"file": "rx_panoply_18_inn_caravanserai_hall.png", "label": "Inn (Chartered Caravanserai & Travellers' Inn)", "role": "tavern", "archetype": "caravanserai_inn", "cam_left": false, "min_side": 8.0, "max_side": 15.0},
]

var _cam: Camera3D = null
var _city_root: Node3D = null
var _light_pool: Node = null
var _shots: Array = []
var _out_dir := ""
var _cur := -1
var _wait_frames := 0


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out-dir="):
			_out_dir = a.trim_prefix("--out-dir=")
	if _out_dir == "":
		_out_dir = ProjectSettings.globalize_path("user://")

	_setup_lighting_and_camera()

	var t0 := Time.get_ticks_msec()
	var town := XaErehwonCityTown.new()
	if not town.load_data():
		push_error("Failed to load erehwon-city data")
		get_tree().quit(1)
		return
	_city_root = Node3D.new()
	_city_root.name = "ErehwonCity"
	add_child(_city_root)
	_build_panoply_ground_and_lake(town)
	var st := town.build(_city_root)
	print("ROYAL XANADU PANOPLY CITY BUILT in %d ms: %s" % [Time.get_ticks_msec() - t0, JSON.stringify(st)])

	_light_pool = _city_root.get_node_or_null("RxRoomLights")
	_build_shot_queue(town.rx_plans)
	print("Queued %d panoply shots -> %s" % [_shots.size(), _out_dir])
	_cur = 0
	_aim_shot(_shots[0])
	_wait_frames = 14


func _build_panoply_ground_and_lake(town: RefCounted) -> void:
	var pal := XaPbrMaterials.get_palette()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step := 8.0
	var x0 := -800.0
	var x1 := 800.0
	var z0 := -320.0
	var z1 := 960.0
	var nx := int((x1 - x0) / step)
	var nz := int((z1 - z0) / step)
	for iz in range(nz):
		var za := z0 + float(iz) * step
		var zb := za + step
		for ix in range(nx):
			var xa := x0 + float(ix) * step
			var xb := xa + step
			var p00 := Vector3(xa, float(town.call("height_at", xa, za)) - 0.04, za)
			var p10 := Vector3(xb, float(town.call("height_at", xb, za)) - 0.04, za)
			var p11 := Vector3(xb, float(town.call("height_at", xb, zb)) - 0.04, zb)
			var p01 := Vector3(xa, float(town.call("height_at", xa, zb)) - 0.04, zb)
			for p: Vector3 in [p00, p10, p11, p00, p11, p01]:
				st.set_uv(Vector2(p.x * 0.25, p.z * 0.25))
				st.add_vertex(p)
	st.generate_normals()
	var gmi := MeshInstance3D.new()
	gmi.name = "PanoplyTerrain"
	gmi.mesh = st.commit()
	gmi.material_override = pal.get("rubble_limewash") as Material
	_city_root.add_child(gmi)

	var lmi := MeshInstance3D.new()
	lmi.name = "PanoplyLake"
	var pm := PlaneMesh.new()
	pm.size = Vector2(4000.0, 2600.0)
	lmi.mesh = pm
	lmi.position = Vector3(0.0, -520.02, -1100.0)
	var lmat := StandardMaterial3D.new()
	lmat.albedo_color = Color(0.07, 0.26, 0.36)
	lmat.roughness = 0.08
	lmat.metallic = 0.15
	lmi.material_override = lmat
	_city_root.add_child(lmi)


func _setup_lighting_and_camera() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var smat := ProceduralSkyMaterial.new()
	smat.sky_top_color = Color(0.24, 0.45, 0.74)
	smat.sky_horizon_color = Color(0.76, 0.74, 0.68)
	smat.ground_horizon_color = Color(0.52, 0.46, 0.38)
	smat.ground_bottom_color = Color(0.24, 0.21, 0.18)
	sky.sky_material = smat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.45
	env.ambient_light_color = Color(0.95, 0.85, 0.72)
	env.ambient_light_energy = 0.38
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.06
	env.ssao_enabled = true
	env.ssao_radius = 0.95
	env.ssao_intensity = 1.85
	env.ssil_enabled = true
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_bloom = 0.04
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.91, 0.78)
	sun.light_energy = 2.1
	sun.shadow_enabled = true
	sun.rotation_degrees = Vector3(-34.0, -38.0, 0.0)
	add_child(sun)

	_cam = Camera3D.new()
	_cam.fov = 68.0
	_cam.near = 0.08
	_cam.far = 4000.0
	_cam.current = true
	add_child(_cam)


func _build_shot_queue(plans: Array) -> void:
	for tgt: Dictionary in TARGETS:
		var cand := _find_best_room(plans, tgt)
		if cand.is_empty():
			push_warning("No room matched panoply target: " + str(tgt["file"]))
			continue
		_shots.append({
			"file": str(tgt["file"]),
			"label": str(tgt["label"]),
			"cam_pos": cand["cam_pos"],
			"look_at": cand["look_at"],
		})
	# Street-level shop sign & sprinkled garden check shots
	var sign_reg := _city_root.get_node_or_null("RxShopSigns")
	if sign_reg != null and not (sign_reg.get("signs") as Array).is_empty():
		var signs: Array = sign_reg.get("signs")
		var pick_s: Dictionary = signs[0]
		for cand_s_v: Variant in signs:
			var cand_s: Dictionary = cand_s_v
			var fpos: Vector3 = cand_s["front_pos"]
			var sppos: Vector3 = cand_s["local_pos"]
			if str(cand_s.get("role", "")) == "shop" and absf(fpos.x) < 220.0 and fpos.distance_to(sppos) < 4.4:
				pick_s = cand_s
				break
		var fp: Vector3 = pick_s["front_pos"]
		var sp_w: Vector3 = pick_s["local_pos"]
		var syaw := float(pick_s["yaw"])
		var st_fwd := Basis(Vector3.UP, syaw) * Vector3.BACK
		var st_right := Basis(Vector3.UP, syaw) * Vector3.RIGHT
		var c_street := fp + st_fwd * 4.8 + st_right * 2.2 + Vector3(0.0, 1.65, 0.0)
		sign_reg.call("show_sign_card", pick_s)
		_shots.append({
			"file": "rx_street_01_dressed_shopfront_sign.png",
			"label": "Street-Level Dressed Shopfront & [E] Sign",
			"cam_pos": c_street,
			"look_at": fp.lerp(sp_w, 0.42) + Vector3(0.0, 0.85, 0.0),
			"show_sign": pick_s,
		})
	_shots.append({
		"file": "rx_street_02_charbagh_gardens_city.png",
		"label": "Royal Xanadu City & Sprinkled Char-Bagh Gardens",
		"cam_pos": Vector3(-24.0, -456.0, 118.0),
		"look_at": Vector3(58.0, -478.0, 84.0),
		"hide_sign": true,
	})


func _find_best_room(plans: Array, tgt: Dictionary) -> Dictionary:
	var want_role := str(tgt.get("role", ""))
	var want_wealth := str(tgt.get("wealth", ""))
	var want_sub := str(tgt.get("sub_kind", ""))
	var want_spec := str(tgt.get("specialty", ""))
	var want_craft := str(tgt.get("craft", ""))
	var want_arch := str(tgt.get("archetype", ""))
	var matches: Array = []

	for p_v: Variant in plans:
		var P: Dictionary = p_v
		if str(P.get("special", "")) != "":
			continue
		var cls: Dictionary = P.get("cls", {})
		for r_idx in range((P.get("rooms", []) as Array).size()):
			var R: Dictionary = P["rooms"][r_idx]
			if str(R.get("role", "")) != want_role:
				continue
			if want_wealth != "" and str(R.get("wealth", "")) != want_wealth:
				continue
			if want_sub != "" and str(R.get("sub_kind", "")) != want_sub:
				continue
			if want_sub == "" and want_role == "residential" and not (str(R.get("sub_kind", "main")) in ["main", "living", "salon"]):
				continue
			if want_spec != "" and str(cls.get("specialty", "")) != want_spec:
				continue
			if want_craft != "" and str(cls.get("craft", "")) != want_craft:
				continue
			if want_arch != "" and str(cls.get("archetype", "")) != want_arch:
				continue
			var bx: Array = R["box"]
			var rw := float(bx[3]) - float(bx[0])
			var rh := float(bx[4]) - float(bx[1])
			var rd := float(bx[5]) - float(bx[2])
			if rw < 4.4 or rd < 4.2 or rh < 2.75 or rw > 28.0 or rd > 28.0:
				continue
			# Check persona parity if requested (so Shot 1 vs 2, 3 vs 4, 5 vs 6 pick distinct fisher/porter, clerk/weaver, courtier/merchant!)
			var seed_s := "%s/r%d" % [str(P["id"]), r_idx]
			if tgt.has("idx"):
				var is_f := str(cls.get("persona", "")).contains("fisher") or ((_hash_u32(seed_s) % 2) == 1)
				if (int(tgt["idx"]) == 1) != is_f:
					continue
			if bool(tgt.get("persona_even", false)):
				var is_w := str(cls.get("persona", "")).contains("weaver") or ((_hash_u32(seed_s + "|mw") % 2) == 1)
				if want_wealth == "mid" and is_w:
					continue
				if want_wealth == "rich" and not (str(cls.get("persona", "")).contains("music") or ((_hash_u32(seed_s + "|rc") % 2) == 0)):
					continue
			if bool(tgt.get("persona_odd", false)):
				var is_w2 := str(cls.get("persona", "")).contains("weaver") or ((_hash_u32(seed_s + "|mw") % 2) == 1)
				if want_wealth == "mid" and not is_w2:
					continue
				if want_wealth == "rich" and (str(cls.get("persona", "")).contains("music") or ((_hash_u32(seed_s + "|rc") % 2) == 0)):
					continue

			# Prefer human-proportioned rooms (~6..11 m) for crisp camera framing!
			var ideal_area := 40.0 if want_wealth == "poor" else (58.0 if want_wealth == "mid" else 82.0)
			if want_role == "shop":
				ideal_area = 58.0
			elif want_role in ["workshop", "tavern"]:
				ideal_area = 96.0 if want_arch == "caravanserai_inn" else 88.0
			var score := absf((rw * rd) - ideal_area)
			var min_side := float(tgt.get("min_side", 0.0))
			if min_side > 0.0 and minf(rw, rd) < min_side:
				score += 450.0
			var max_side := float(tgt.get("max_side", 0.0))
			if max_side > 0.0 and (maxf(rw, rd) > max_side or rh > 4.9):
				score += 900.0
			if bool(tgt.get("prefer_no_stair", false)) and not (R.get("stair", {}) as Dictionary).is_empty():
				score += 220.0
			matches.append([score, P, R])

	if matches.is_empty():
		return {}
	matches.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var pick_P: Dictionary = matches[0][1]
	var pick_R: Dictionary = matches[0][2]
	var bx: Array = pick_R["box"]
	var x0 := float(bx[0])
	var y0 := float(bx[1])
	var z0 := float(bx[2])
	var x1 := float(bx[3])
	var y1 := float(bx[4])
	var z1 := float(bx[5])
	var rh := y1 - y0

	var b_xf := Transform3D(Basis(Vector3.UP, float(pick_P["ry"])), Vector3(float(pick_P["x"]), float(pick_P["y"]), float(pick_P["z"])))
	# Stand near the entrance wall looking diagonally across center furniture toward the opposite focal wall!
	var ext_back := false
	var ext_front := false
	for dv: Variant in (pick_R.get("doors", []) as Array):
		var d_c: Dictionary = dv
		if not bool(d_c.get("internal", false)):
			if str(d_c.get("wall", "")) == "back":
				ext_back = true
			elif str(d_c.get("wall", "")) == "front":
				ext_front = true
	var flip_z := ext_back and not ext_front
	var rd_len := z1 - z0
	var step_in := clampf(rd_len * 0.14, 0.65, 2.10)
	var cam_z := (z0 + step_in) if flip_z else (z1 - step_in)
	var look_z := lerpf(z1, z0, 0.25) if flip_z else lerpf(z0, z1, 0.25)
	var want_left := bool(tgt.get("cam_left", false))
	var st_up: Dictionary = pick_R.get("stair", {})
	if want_left and not st_up.is_empty():
		if cam_z >= float(st_up["z0"]) - 0.5 and cam_z <= float(st_up["z1"]) + 0.85:
			want_left = false
	var cam_x_t := 0.22 if want_left else 0.78
	var look_x_t := 0.60 if want_left else 0.38
	var cam_loc := Vector3(lerpf(x0, x1, cam_x_t), y0 + clampf(rh * 0.48, 1.58, 1.84), cam_z)
	var look_loc := Vector3(lerpf(x0, x1, look_x_t), y0 + 0.98, look_z)
	return {
		"cam_pos": b_xf * cam_loc,
		"look_at": b_xf * look_loc,
	}


static func _hash_u32(s: String) -> int:
	var h := 2166136261
	for b: int in s.to_utf8_buffer():
		h = ((h ^ b) * 16777619) & 0xFFFFFFFF
	h ^= h >> 16
	h = (h * 0x85EBCA6B) & 0xFFFFFFFF
	h ^= h >> 13
	h = (h * 0xC2B2AE35) & 0xFFFFFFFF
	h ^= h >> 16
	return h & 0x7FFFFFFF


func _aim_shot(s: Dictionary) -> void:
	var cp: Vector3 = s["cam_pos"]
	var la: Vector3 = s["look_at"]
	_cam.look_at_from_position(cp, la, Vector3.UP)
	var sign_reg := _city_root.get_node_or_null("RxShopSigns")
	if sign_reg != null:
		sign_reg.set_process(s.has("show_sign"))
		if s.has("show_sign"):
			sign_reg.call("show_sign_card", s["show_sign"])
		else:
			var cp_card: Control = sign_reg.get("_card_panel")
			if cp_card != null:
				cp_card.visible = false
			var pr_pan: Control = sign_reg.get("_prompt_panel")
			if pr_pan != null:
				pr_pan.visible = false
	var lw_reg := _city_root.get_node_or_null("RxLivingWorld")
	if lw_reg != null:
		lw_reg.set_process(false)
		var lw_pr: Control = lw_reg.get("_prompt_panel")
		if lw_pr != null:
			lw_pr.visible = false
	if _light_pool != null and _light_pool.has_method("force_refresh_for_camera"):
		_light_pool.call("force_refresh_for_camera", cp)


func _process(_delta: float) -> void:
	if _cur < 0 or _cur >= _shots.size():
		return
	if _wait_frames > 0:
		_wait_frames -= 1
		return
	var s: Dictionary = _shots[_cur]
	var img := get_viewport().get_texture().get_image()
	var out_p := _out_dir.path_join(str(s["file"]))
	img.save_png(out_p)
	print("Saved [%d/%d] %s (%s)" % [_cur + 1, _shots.size(), out_p, str(s["label"])])
	_cur += 1
	if _cur >= _shots.size():
		KWorkers.drain(30000)
		get_tree().quit(0)
		return
	_aim_shot(_shots[_cur])
	_wait_frames = 5
