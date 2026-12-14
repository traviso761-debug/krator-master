# Biome Testbed 3D Wind-Animated Grass Sward, Seed Plumes & Underfoot Litter (`godot/krator/biome_testbed_grass.gd`).
# Adapts sward density, blade stature, patchiness, ecological palette, and underfoot stones/twigs/litter/flowers across
# all 16 biomes while strictly suppressing grass on glacial ice, active volcanic cones, boiling sinter, cliffs, and water.
extends Node3D

const GRASS_SHADER := preload("res://shaders/grass_sward.gdshader")
const UNDER_SHADER := preload("res://shaders/underfoot.gdshader")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")
const LandformsScript := preload("res://krator/biome_testbed_landforms.gd")

const NEAR_R := 56.0
const NEAR_STEP := 0.52
const MID_R0 := 30.0
const MID_R1 := 124.0
const MID_STEP := 1.32
const FAR_R0 := 78.0
const FAR_R1 := 196.0
const FAR_STEP := 2.65
const PLUME_R := 60.0
const PLUME_STEP := 1.95
const UNDER_R := 20.0
const UNDER_STEP := 0.75
const UNDER_KINDS := ["stone", "twig", "litter", "flower"]
const REBUILD_STEP_SQ := 121.0 # 11 m rebuild step (padded outer radii + shader distance fade = zero hitching & zero popping!)

var sampler: RefCounted
var cam: Camera3D
var near_mmi: MultiMeshInstance3D
var mid_mmi: MultiMeshInstance3D
var far_mmi: MultiMeshInstance3D
var plume_mmi: MultiMeshInstance3D
var _near_mat: ShaderMaterial
var _mid_mat: ShaderMaterial
var _far_mat: ShaderMaterial
var _plume_mat: ShaderMaterial
var under := {}

var enabled := true
## a floating origin (xanadu_open.gd): true samples and places in the parent's frame (the scene frame under a SceneAnchor),
## the eye carried into it, so a rebase moves no blade and re-rolls no lattice. False (every other scene): the world frame
var parent_frame := false
var _last_cam := Vector3(1e12, 1e12, 1e12)
var _task_id := -1
var _pending_res := {}
var _upload_stage := 0
var _staged_res := {}
var _mutex := Mutex.new()
var last_counts := {"near": 0, "mid": 0, "far": 0, "plume": 0, "under": 0}


func _ready() -> void:
	KratorGroundLayers.ensure_s4()

	_near_mat = ShaderMaterial.new()
	_near_mat.shader = GRASS_SHADER
	_near_mat.set_shader_parameter("fade_in_start", 0.0)
	_near_mat.set_shader_parameter("fade_in_end", 0.0)
	_near_mat.set_shader_parameter("fade_start", 33.0)
	_near_mat.set_shader_parameter("fade_end", NEAR_R - 9.0)
	_near_mat.set_shader_parameter("stagger_m", 10.0)
	_near_mat.set_shader_parameter("far_melt", false)
	_near_mat.set_shader_parameter("is_plume_card", false)

	_mid_mat = ShaderMaterial.new()
	_mid_mat.shader = GRASS_SHADER
	_mid_mat.set_shader_parameter("fade_in_start", MID_R0 + 4.0)
	_mid_mat.set_shader_parameter("fade_in_end", 45.0)
	_mid_mat.set_shader_parameter("fade_start", 82.0)
	_mid_mat.set_shader_parameter("fade_end", MID_R1 - 11.0)
	_mid_mat.set_shader_parameter("stagger_m", 18.0)
	_mid_mat.set_shader_parameter("far_melt", false)
	_mid_mat.set_shader_parameter("is_plume_card", false)

	_far_mat = ShaderMaterial.new()
	_far_mat.shader = GRASS_SHADER
	_far_mat.set_shader_parameter("fade_in_start", FAR_R0 + 6.0)
	_far_mat.set_shader_parameter("fade_in_end", 106.0)
	_far_mat.set_shader_parameter("fade_start", 126.0)
	_far_mat.set_shader_parameter("fade_end", FAR_R1 - 14.0)
	_far_mat.set_shader_parameter("stagger_m", 28.0)
	_far_mat.set_shader_parameter("far_melt", true)
	_far_mat.set_shader_parameter("is_plume_card", false)

	_plume_mat = ShaderMaterial.new()
	_plume_mat.shader = GRASS_SHADER
	_plume_mat.set_shader_parameter("fade_in_start", 0.0)
	_plume_mat.set_shader_parameter("fade_in_end", 0.0)
	_plume_mat.set_shader_parameter("fade_start", 38.0)
	_plume_mat.set_shader_parameter("fade_end", PLUME_R - 9.0)
	_plume_mat.set_shader_parameter("stagger_m", 12.0)
	_plume_mat.set_shader_parameter("is_plume_card", true)
	if KratorGroundLayers.plume_tex != null:
		_plume_mat.set_shader_parameter("plume_tex", KratorGroundLayers.plume_tex)

	near_mmi = _make_mmi("GrassNear", _build_clump_mesh(12, 0.48, 0.036, 0.24), _near_mat)
	mid_mmi = _make_mmi("GrassMid", _build_clump_mesh(6, 0.56, 0.052, 0.34), _mid_mat)
	far_mmi = _make_mmi("GrassFar", _build_clump_mesh(3, 0.64, 0.072, 0.44), _far_mat)
	plume_mmi = _make_mmi("GrassPlume", _build_plume_mesh(0.64, 0.76), _plume_mat)
	add_child(near_mmi)
	add_child(mid_mmi)
	add_child(far_mmi)
	add_child(plume_mmi)

	for kind: String in UNDER_KINDS:
		var um := ShaderMaterial.new()
		um.shader = UNDER_SHADER
		um.set_shader_parameter("fade_start", UNDER_R - 6.0)
		um.set_shader_parameter("fade_end", UNDER_R - 3.2)
		um.set_shader_parameter("rough", 0.58 if kind == "stone" else 0.88)
		var ummi := _make_mmi("Under_" + kind, _build_under_mesh(kind), um)
		under[kind] = ummi
		add_child(ummi)


func _exit_tree() -> void:
	if _task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_task_id)
		_task_id = -1


func bind(smp: RefCounted, c: Camera3D) -> void:
	if _task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_task_id)
		_task_id = -1
	sampler = smp
	cam = c
	_last_cam = Vector3(1e12, 1e12, 1e12)
	if cam != null and sampler != null:
		rebuild_now(_eye())


## the camera in the frame the sward is sampled in
func _eye() -> Vector3:
	var par := get_parent() as Node3D
	if parent_frame and par != null and par.is_inside_tree():
		return par.to_local(cam.global_position)
	return cam.global_position


func _put(p: Vector3) -> void:
	if parent_frame:
		position = p
	else:
		global_position = p


func _at() -> Vector3:
	return position if parent_frame else global_position


func clear_all() -> void:
	_staged_res.clear()
	_upload_stage = 0
	for mmi: MultiMeshInstance3D in [near_mmi, mid_mmi, far_mmi, plume_mmi]:
		if mmi != null and mmi.multimesh != null:
			mmi.multimesh.instance_count = 0
			mmi.visible = false
	for k: String in UNDER_KINDS:
		var ummi: MultiMeshInstance3D = under.get(k)
		if ummi != null and ummi.multimesh != null:
			ummi.multimesh.instance_count = 0
			ummi.visible = false
	last_counts = {"near": 0, "mid": 0, "far": 0, "plume": 0, "under": 0}


func rebuild_now(cam_pos: Vector3) -> void:
	if _task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_task_id)
		_task_id = -1
	_pending_res.clear()
	_staged_res.clear()
	_upload_stage = 0
	_last_cam = cam_pos
	if not enabled or not visible or sampler == null:
		clear_all()
		return
	var gh: float = float(sampler.call("terrain_h", cam_pos.x, cam_pos.z))
	if cam_pos.y - gh > 145.0 or cam_pos.y - gh < -4.0:
		clear_all()
		return
	var built := _build_all_buffers(sampler, cam_pos)
	_apply_result(built)


func _process(_dt: float) -> void:
	if sampler == null or cam == null:
		return
	if not enabled or not visible:
		if int(last_counts.get("near", 0)) > 0 or int(last_counts.get("under", 0)) > 0:
			clear_all()
		return
	# Stagger GPU MultiMesh buffer uploads across 3 frames so streaming rebuilds NEVER cause a frame-time hitch!
	if not _staged_res.is_empty():
		_step_staged_upload()
		return
	if _task_id >= 0 and WorkerThreadPool.is_task_completed(_task_id):
		WorkerThreadPool.wait_for_task_completion(_task_id)
		_task_id = -1
		_mutex.lock()
		var done_res := _pending_res
		_pending_res = {}
		_mutex.unlock()
		if not done_res.is_empty():
			_staged_res = done_res
			_upload_stage = 0
			_step_staged_upload()
			return
	if _task_id >= 0:
		return
	var p := _eye()
	if p.distance_squared_to(_last_cam) < REBUILD_STEP_SQ:
		return
	var gh: float = float(sampler.call("terrain_h", p.x, p.z))
	if p.y - gh > 145.0 or p.y - gh < -4.0:
		_last_cam = p
		clear_all()
		return
	_last_cam = p
	var smp_ref := sampler
	var cam_copy := p
	_task_id = WorkerThreadPool.add_task(func() -> void:
		var res := _build_all_buffers(smp_ref, cam_copy)
		_mutex.lock()
		_pending_res = res
		_mutex.unlock()
	)


func _step_staged_upload() -> void:
	if _staged_res.is_empty():
		return
	var origin_v: Vector3 = _staged_res["origin"]
	if _upload_stage == 0:
		# Re-translate existing rings relative to new origin on frame 0 so nothing shifts during 3-frame upload!
		var delta := _at() - origin_v
		_put(origin_v)
		_near_mat.set_shader_parameter("stream_origin", origin_v)
		_upload_mmi(near_mmi, _staged_res["near_buf"], int(_staged_res["near_n"]))
		if delta.length_squared() > 1e-4:
			for mmi_o: MultiMeshInstance3D in [mid_mmi, far_mmi, plume_mmi]:
				if mmi_o != null:
					mmi_o.position += delta
			for k0: String in UNDER_KINDS:
				var um0: MultiMeshInstance3D = under.get(k0)
				if um0 != null:
					um0.position += delta
		_upload_stage = 1
	elif _upload_stage == 1:
		mid_mmi.position = Vector3.ZERO
		_mid_mat.set_shader_parameter("stream_origin", origin_v)
		_upload_mmi(mid_mmi, _staged_res["mid_buf"], int(_staged_res["mid_n"]))
		_upload_stage = 2
	else:
		far_mmi.position = Vector3.ZERO
		plume_mmi.position = Vector3.ZERO
		_far_mat.set_shader_parameter("stream_origin", origin_v)
		_plume_mat.set_shader_parameter("stream_origin", origin_v)
		_upload_mmi(far_mmi, _staged_res["far_buf"], int(_staged_res["far_n"]))
		_upload_mmi(plume_mmi, _staged_res["plume_buf"], int(_staged_res["plume_n"]))
		var u_dict: Dictionary = _staged_res["under"]
		var u_tot := 0
		for k: String in UNDER_KINDS:
			var urec: Dictionary = u_dict[k]
			var un := int(urec["n"])
			u_tot += un
			var um_k: MultiMeshInstance3D = under[k]
			um_k.position = Vector3.ZERO
			_upload_mmi(um_k, urec["buf"], un)
		last_counts = {
			"near": int(_staged_res["near_n"]),
			"mid": int(_staged_res["mid_n"]),
			"far": int(_staged_res["far_n"]),
			"plume": int(_staged_res["plume_n"]),
			"under": u_tot,
		}
		_staged_res.clear()
		_upload_stage = 0


func _apply_result(res: Dictionary) -> void:
	var origin_v: Vector3 = res["origin"]
	_put(origin_v)
	for mmi_r: MultiMeshInstance3D in [near_mmi, mid_mmi, far_mmi, plume_mmi]:
		if mmi_r != null:
			mmi_r.position = Vector3.ZERO
	_near_mat.set_shader_parameter("stream_origin", origin_v)
	_mid_mat.set_shader_parameter("stream_origin", origin_v)
	_far_mat.set_shader_parameter("stream_origin", origin_v)
	_plume_mat.set_shader_parameter("stream_origin", origin_v)
	_upload_mmi(near_mmi, res["near_buf"], int(res["near_n"]))
	_upload_mmi(mid_mmi, res["mid_buf"], int(res["mid_n"]))
	_upload_mmi(far_mmi, res["far_buf"], int(res["far_n"]))
	_upload_mmi(plume_mmi, res["plume_buf"], int(res["plume_n"]))
	var u_dict: Dictionary = res["under"]
	var u_tot := 0
	for k: String in UNDER_KINDS:
		var urec: Dictionary = u_dict[k]
		var un := int(urec["n"])
		u_tot += un
		var um_k2: MultiMeshInstance3D = under[k]
		um_k2.position = Vector3.ZERO
		_upload_mmi(um_k2, urec["buf"], un)
	last_counts = {
		"near": int(res["near_n"]),
		"mid": int(res["mid_n"]),
		"far": int(res["far_n"]),
		"plume": int(res["plume_n"]),
		"under": u_tot,
	}


static func _upload_mmi(mmi: MultiMeshInstance3D, buf: PackedFloat32Array, count: int) -> void:
	if mmi == null or mmi.multimesh == null:
		return
	mmi.multimesh.instance_count = count
	if count > 0:
		mmi.multimesh.buffer = buf
		mmi.visible = true
	else:
		mmi.visible = false


static func _eco_mode_for(bid: String, moist: float, sid := "") -> float:
	if bid == "rift":
		if sid in ["highland", "plateau"]:
			return 3.0 # cool dew-silvered cloud-forest & horst-plateau moss/heath turf (never dry steppe wheat!)
		if sid in ["jungle", "floor"]:
			return 1.0 if moist > 0.22 else 0.0 # lush emerald-teal hyperjungle moss & sedge sward
		return 1.0 if moist > 0.30 else 2.0 # abyssal gold-violet savanna thatch (`savannah`)
	if bid == "riftrim" and OS.get_environment("KRATOR_RR_PASS") != "0":
		if sid in ["escarpment", "gorge"]:
			return 1.0 if moist > 0.25 else 0.0 # copper-moss & cloud-belt bog sward (West Veiled Rim)
		return 3.0 # subalpine glass-rim & high black-barrens fellfield turf (North & South Rim)
	if bid == "labyrinth" and OS.get_environment("KRATOR_LB_PASS") != "0":
		if sid == "pits":
			return 3.0 # subalpine cold-steppe turf around the 2,858 m Pit Tarn
		if sid == "mesas":
			return 2.0 # dry golden feather-grass & wormwood steppe (BSk)
		return 1.0 if moist > 0.28 else 2.0 # riparian sedge along Graben Lake / Gowd Warra -> golden mammoth-steppe
	if bid == "twins" and OS.get_environment("KRATOR_TW_PASS") != "0":
		return 3.0 # geothermal bobby-sock sedge & alpine fumarole turf
	if bid == "catch" and OS.get_environment("KRATOR_CT_PASS") != "0":
		return 1.0 if moist > 0.36 else 2.0 # spring-margin sedge -> dry alkali-steppe bunchgrass
	if bid in ["loom-chasms", "siphon-pits", "slabfields"] and OS.get_environment("KRATOR_TB_PASS") != "0":
		if sid in ["cradle", "spindle-fan", "terraces", "polynya", "siphon-breach", "relay-corridor"]:
			return 1.0 if moist > 0.30 else 2.0 # Yuni irrigated terrace sedge & golden piedmont loess verge
		return 3.0 # cold flood-basalt bench & subpolar rim fellfield turf
	if bid in ["savage-hyperjungle", "northern-hyperjungle", "nwbay", "k-guilin", "swbay", "ringisles"]:
		if sid in ["blind-grass-lanes", "parasol-savanna"]:
			return 2.0 # tall golden-green savanna & termite-lane sward
		return 1.0 if moist > 0.28 else 0.0 # lush emerald tropical forest floor & karst bank sward
	if bid == "throne":
		return 3.0 if sid == "elfin-cloud" else (1.0 if moist > 0.25 else 0.0)
	if bid == "geyser":
		if sid in ["puna", "basin"]:
			return 3.0 # altiplano ichu & Yellowstone hydrothermal turf
		return 1.0 if moist > 0.25 else 0.0
	if bid == "korona":
		if sid in ["silkhead", "summit", "hoar"]:
			return 3.0 # high tepui lip turf & bog fellfield
		return 1.0 if moist > 0.20 else 0.0 # acid black-peat moor & abyssal rainforest sedge
	if bid == "clivobredos":
		if sid in ["bells", "tin-flume"]:
			return 1.0 if moist > 0.22 else 0.0 # humid hyperjungle floor & stream-bench sward
		if sid == "stair":
			return 1.0 # bryophyte cloud-belt bench sedge
		return 3.0 # golden-olive +3,000 m paramo tussock & breath-meadow sward
	if moist > 0.35:
		return 1.0 # moist sedge
	if bid in ["xanadu", "oidong"]:
		return 0.0 # valley lush
	if bid == "ebadlands" and sid == "tundra":
		return 3.0 # alpine fellfield & glacial-margin tundra turf
	if bid in ["bowl-sedesert", "catch", "ebadlands", "eastabyss", "godstep"]:
		return 2.0 # golden steppe / savanna
	return 3.0 # alpine / montane turf (highrift, riftrim, seouterwall, stalker-gate, godthrone, godshearth)


static func _eval_grass_suitability(smp: RefCounted, wx: float, wz: float) -> Vector4:
	# Returns Vector4(prob, scale_y, eco_mode, skip_flag > 0.5)
	var base_dens: float = float(smp.get("grass_density"))
	if base_dens <= 0.01:
		return Vector4(0.0, 0.0, 0.0, 1.0)
	var bid0: String = str(smp.get("biome_id"))
	var sid0: String = str(smp.get("station_id"))
	if LandformsScript._near_ctb_landmark(bid0, sid0, wx, wz):
		return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "opalvalley" and sid0 == "glacier":
		if wx > -348.0 and absf(wz) < 336.0:
			return Vector4(0.0, 0.0, 0.0, 1.0)
		var gcol_gl: Color = smp.call("ground_color_linear", wx, wz)
		if gcol_gl.b > 0.36 and gcol_gl.b >= gcol_gl.r * 1.01:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "ebadlands" and sid0 == "tundra":
		if Vector2((wx - 944.0) / 56.0, (wz - 146.0) / 60.0).length() < 1.0:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	var gh: float = float(smp.call("terrain_h", wx, wz))
	var wh: float = float(smp.call("water_h", wx, wz))
	if wh > gh - 0.05 or (bid0 == "rift" and sid0 in ["savannah", "jungle", "floor"] and gh < 0.18):
		return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "riftrim" and OS.get_environment("KRATOR_RR_PASS") != "0":
		if sid0 in ["barrens", "pass"]:
			return Vector4(0.0, 0.0, 0.0, 1.0)
		if sid0 == "hearths" and Vector2(wx, wz).length() < 68.0:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if OS.get_environment("KRATOR_MVG_PASS") != "0":
		if bid0 in ["godthrone", "copperglacier"]:
			return Vector4(0.0, 0.0, 0.0, 1.0)
		if bid0 == "firebliss" and sid0 == "mons" and Vector2(wx - 450.0, wz - 1205.0).length() < 78.0:
			return Vector4(0.0, 0.0, 0.0, 1.0)
		if bid0 == "firebliss" and sid0 == "glen" and Vector2(wx + 1200.0, wz - 925.0).length() < 56.0:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "galvanic" and OS.get_environment("KRATOR_GV_PASS") != "0":
		return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "labyrinth" and OS.get_environment("KRATOR_LB_PASS") != "0":
		if sid0 == "gate" and Vector2(wx, wz).length() < 245.0:
			return Vector4(0.0, 0.0, 0.0, 1.0)
		if sid0 == "mesas" and Vector2(wx + 685.0, wz - 250.0).length() < 64.0:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "catch" and OS.get_environment("KRATOR_CT_PASS") != "0":
		if sid0 in ["salt-al-ban", "sand-sea", "white-dragon", "gills-candles"]:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "twins" and OS.get_environment("KRATOR_TW_PASS") != "0":
		if sid0 in ["route-a-tally-hall", "trap-red-cistern", "trap-shroud-vale", "erebus-rime-twin", "route-a-choke-portal"]:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "bowl-sedesert" and OS.get_environment("KRATOR_BC_PASS") != "0":
		if sid0 in ["bowl", "jabal-solta"]:
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 in ["loom-chasms", "siphon-pits", "slabfields"] and OS.get_environment("KRATOR_TB_PASS") != "0":
		if (bid0 == "loom-chasms" and sid0 in ["whiteloom", "caelum"]) or (bid0 == "siphon-pits" and sid0 in ["arete", "pitfloor"]):
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if OS.get_environment("KRATOR_RS_PASS") != "0":
		if (bid0 == "throne" and sid0 in ["caldera-rim", "ash-plume", "lava-delta", "rift-vents"]) or (bid0 == "geyser" and sid0 == "ice"):
			return Vector4(0.0, 0.0, 0.0, 1.0)
	if bid0 == "clivobredos" and OS.get_environment("KRATOR_CB_PASS") != "0":
		if sid0 == "husks":
			var z_rim_cb := 92.0 + 12.0 * sin(wx * 0.012)
			if z_rim_cb - wz > 2.0:
				return Vector4(0.0, 0.0, 0.0, 1.0) # raw sturzstrom husk-landslide talus chute is bare rock & huscos drums
		elif sid0 == "mariobredos" and Vector2(wx + 36.0, wz + 34.0).length() < 26.0:
			return Vector4(0.0, 0.0, 0.0, 1.0) # compacted Talovolci flagstone hamlet yard
		elif sid0 == "tin-flume" and absf(wx - (-22.0 + 16.0 * sin(wz * 0.015))) < 18.0:
			return Vector4(0.0, 0.0, 0.0, 1.0) # Gowld Bruk cassiterite placer gravel bar
	if bid0 == "korona" and OS.get_environment("KRATOR_KR_PASS") != "0":
		if sid0 == "hoar":
			var hm: float = float(smp.call("shore_moisture", wx, wz))
			if hm < 0.24:
				return Vector4(0.0, 0.0, 0.0, 1.0) # frost-sorted polygons & rime snow bare except tarn sedge rims
		elif sid0 == "summit":
			var sm_m: float = float(smp.call("shore_moisture", wx, wz))
			var gc_s: Color = smp.call("ground_color_linear", wx, wz)
			if sm_m < 0.14 and (gc_s.g - gc_s.b) < 0.02:
				return Vector4(0.0, 0.0, 0.0, 1.0) # jointed orthoquartzite slabs bare; bog & silt pockets sedge-tufted
		elif sid0 == "silkhead":
			var sk_p := SamplerScript.vnoise2(wx * 0.09, wz * 0.09, 503)
			if sk_p < 0.62:
				return Vector4(0.0, 0.0, 0.0, 1.0) # sparse grike-crevice tussocks only
		elif sid0 == "hollow":
			var gc_h: Color = smp.call("ground_color_linear", wx, wz)
			if gc_h.r > 0.15 and gc_h.b > 0.12:
				return Vector4(0.0, 0.0, 0.0, 1.0) # keep crushed-quartzite Ham-cairn safe causeway clear
		elif sid0 == "gorge" and Vector2(wx - 10.0, wz - (-12.0)).length() > 44.0:
			return Vector4(0.0, 0.0, 0.0, 1.0) # dry rain-shadow red arkose sand outside the single oasis collar
		elif sid0 == "trench" and wx > -24.0:
			return Vector4(0.0, 0.0, 0.0, 1.0) # dry east desert scree & white halite flats
	var sl: float = float(smp.call("slope", wx, wz))
	# the steepest ground the sward takes: a sampler may say (the Eastern Highlands' open world: the ichu climbs the blocks'
	# talus); 0.27 otherwise, as every station had it
	var smax := 0.27
	var sv: Variant = smp.get("grass_slope_max")
	if sv != null:
		smax = float(sv)
	if sl > smax:
		return Vector4(0.0, 0.0, 0.0, 1.0)
	var slope_k := 1.0 - smoothstep(smax * 0.52, smax, sl)
	var moist: float = float(smp.call("shore_moisture", wx, wz))
	var patch := 0.62 * SamplerScript.vnoise2(wx * 0.055, wz * 0.055, 137) + 0.38 * SamplerScript.vnoise2(wx * 0.16, wz * 0.16, 293)

	var prob := base_dens * slope_k
	if base_dens < 0.42:
		# Arid / semi-arid: clump into moisture halos & discrete tussock patches
		var patch_gate := smoothstep(0.56 - moist * 0.36, 0.78 - moist * 0.25, patch)
		prob = clampf((base_dens * 1.35 + moist * 0.68) * patch_gate * slope_k, 0.0, 0.92)
	else:
		prob = clampf((base_dens * (0.68 + 0.52 * patch) + moist * 0.25) * slope_k, 0.0, 0.98)

	var stand: String = str(smp.get("stand_mode"))
	if stand == "climax":
		var cov: float = float(smp.call("canopy_cover", wx, wz))
		# Closed climax canopy shades out dense turf underneath deep crowns, keeping lush glades & banks bright
		prob *= lerpf(1.0, 0.28, smoothstep(0.45, 0.85, cov))

	var bid: String = str(smp.get("biome_id"))
	var eco := _eco_mode_for(bid, moist, sid0)
	var sy := lerpf(0.62, 1.38, clampf(prob * 0.65 + patch * 0.35, 0.0, 1.0))
	if bid == "rift":
		if sid0 == "savannah":
			sy *= 1.24
		elif sid0 in ["jungle", "floor"]:
			sy *= 0.64
			prob *= 0.68
		elif sid0 in ["highland", "plateau"]:
			sy *= 0.72
	elif bid == "riftrim" and OS.get_environment("KRATOR_RR_PASS") != "0":
		if sid0 in ["barrens", "pass"]:
			sy *= 0.52
			prob *= (0.44 if sid0 == "barrens" else 0.28)
		elif sid0 in ["lakes", "hearths"]:
			sy *= 0.72
		else:
			sy *= 0.80
	elif bid == "oidong" and OS.get_environment("KRATOR_OH_PASS") != "0":
		if sid0 in ["passes", "hearths"]:
			sy *= 0.46
			prob *= 0.34
		else:
			sy *= 0.84
	elif bid == "highrift" and OS.get_environment("KRATOR_OH_PASS") != "0":
		if sid0 in ["wedge", "gjar", "coulee"]:
			sy *= 0.48
			prob *= 0.36
		elif sid0 == "valley":
			sy *= 0.62
			prob *= 0.52
		else:
			sy *= 0.78
	elif bid in ["loom-chasms", "siphon-pits", "slabfields"] and OS.get_environment("KRATOR_TB_PASS") != "0":
		if sid0 in ["cradle", "spindle-fan", "terraces", "polynya", "siphon-breach", "relay-corridor"]:
			sy *= 0.82
		else:
			sy *= 0.54
			prob *= 0.46
	elif bid in ["ebadlands", "seouterwall", "highrift", "riftrim"]:
		sy *= 0.86
	return Vector4(prob, sy, eco, 0.0 if prob > 0.03 else 1.0)


static func _append_instance(buf: PackedFloat32Array, nrm: Vector3, yaw: float, sxz: float, sy: float, lx: float, ly: float, lz: float, col: Color) -> void:
	var up := nrm.normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	if right.length_squared() < 1e-5:
		right = Vector3.RIGHT
	else:
		right = right.normalized()
	fwd = right.cross(up).normalized()
	var bx := right * sxz
	var by := up * sy
	var bz := fwd * sxz
	buf.append_array(PackedFloat32Array([
		bx.x, by.x, bz.x, lx,
		bx.y, by.y, bz.y, ly,
		bx.z, by.z, bz.z, lz,
		col.r, col.g, col.b, col.a,
	]))


static func _build_all_buffers(smp: RefCounted, cam_pos: Vector3) -> Dictionary:
	var ox := floorf(cam_pos.x / 8.0) * 8.0
	var oy := floorf(cam_pos.y / 8.0) * 8.0
	var oz := floorf(cam_pos.z / 8.0) * 8.0
	var origin := Vector3(ox, oy, oz)

	var near_buf := PackedFloat32Array()
	var mid_buf := PackedFloat32Array()
	var far_buf := PackedFloat32Array()
	var plume_buf := PackedFloat32Array()
	var near_n := 0
	var mid_n := 0
	var far_n := 0
	var plume_n := 0

	var base_dens: float = float(smp.get("grass_density"))
	var gtint: Vector3 = smp.get("grass_tint")
	var bid_g: String = str(smp.get("biome_id"))
	var sid_g: String = str(smp.get("station_id"))
	var rr_on := (bid_g == "riftrim" and OS.get_environment("KRATOR_RR_PASS") != "0")
	if bid_g == "rift":
		if sid_g in ["highland", "plateau"]:
			gtint = Vector3(0.18, 0.46, 0.28) # cool dew-emerald & sage cloud-forest moss sward
		elif sid_g in ["jungle", "floor"]:
			gtint = Vector3(0.10, 0.42, 0.28) # deep emerald-teal hyperjungle moss turf
	elif rr_on:
		if sid_g in ["lakes", "hearths"]:
			gtint = Vector3(0.14, 0.44, 0.36) # North Glass Rim frosted teal-emerald turf
		elif sid_g in ["barrens", "pass"]:
			gtint = Vector3(0.24, 0.16, 0.24) # South Black Rim dark violet-charcoal & rust high fellfield
		else:
			gtint = Vector3(0.26, 0.44, 0.20) # West Veiled Rim copper-moss & olive cloud-belt bog sward
	var tb_no_plume := (bid_g in ["loom-chasms", "siphon-pits", "slabfields"] and OS.get_environment("KRATOR_TB_PASS") != "0" and not (sid_g in ["cradle", "spindle-fan", "terraces", "polynya", "siphon-breach", "relay-corridor"]))
	var ae_on := (bid_g in ["bowl-sedesert", "ebadlands", "eastabyss"] and OS.get_environment("KRATOR_AE_PASS") != "0")
	if ae_on:
		if sid_g in ["erg-kaluts", "bowl", "jabal-solta", "waste", "lakes"]:
			base_dens = 0.0
		elif bid_g == "eastabyss" and sid_g in ["savanna-belt", "bench"]:
			gtint = Vector3(0.56, 0.46, 0.19) # dense-air golden savannah thatch grass
		elif bid_g == "eastabyss" and sid_g == "chasm":
			gtint = Vector3(0.14, 0.46, 0.26) # emerald coal-swamp clubmoss floor sward
		elif bid_g == "bowl-sedesert" and sid_g in ["steppe", "parabola-apron"]:
			gtint = Vector3(0.54, 0.44, 0.22) # golden semi-arid fairy-circle bunchgrass
	var ae_no_plume := (ae_on and sid_g in ["erg-kaluts", "bowl", "jabal-solta", "waste", "lakes", "hoodoos"])
	var has_plume := KratorGroundLayers.plume_tex != null and not (bid_g == "rift" and sid_g in ["highland", "plateau", "jungle", "floor"]) and not rr_on and not tb_no_plume and not ae_no_plume

	if base_dens > 0.01:
		# 1. Near ring (0..NEAR_R)
		var i0 := int(floor((cam_pos.x - NEAR_R) / NEAR_STEP))
		var i1 := int(ceil((cam_pos.x + NEAR_R) / NEAR_STEP))
		var j0 := int(floor((cam_pos.z - NEAR_R) / NEAR_STEP))
		var j1 := int(ceil((cam_pos.z + NEAR_R) / NEAR_STEP))
		var nr2 := NEAR_R * NEAR_R
		for j: int in range(j0, j1 + 1):
			for i: int in range(i0, i1 + 1):
				var h0 := SamplerScript.hash01(i, j, 17)
				var h1 := SamplerScript.hash01(i, j, 53)
				var wx := (float(i) + (h0 - 0.5) * 0.86) * NEAR_STEP
				var wz := (float(j) + (h1 - 0.5) * 0.86) * NEAR_STEP
				var ddx := wx - cam_pos.x
				var ddz := wz - cam_pos.z
				if ddx * ddx + ddz * ddz > nr2:
					continue
				var suit := _eval_grass_suitability(smp, wx, wz)
				if suit.w > 0.5 or SamplerScript.hash01(i, j, 89) > suit.x:
					continue
				var gh: float = float(smp.call("terrain_h", wx, wz))
				var nrm: Vector3 = smp.call("terrain_normal", wx, wz, 1.5)
				nrm = Vector3(nrm.x * 0.45, 1.0, nrm.z * 0.45).normalized()
				var gcol: Color = smp.call("ground_color_linear", wx, wz)
				var g_clamped := Vector3(minf(gcol.r, 0.34), minf(gcol.g, 0.36), minf(gcol.b, 0.30))
				var rcol := g_clamped.lerp(gtint * 0.44, 0.42)
				var phase := clampf(SamplerScript.hash01(i, j, 131) * 0.96 + 0.02, 0.01, 0.99)
				var custom := Color(rcol.x, rcol.y, rcol.z, suit.z * 4.0 + phase)
				var yaw := SamplerScript.hash01(i, j, 173) * TAU
				var sxz := (0.82 + 0.44 * SamplerScript.hash01(i, j, 211))
				var sy := suit.y * (0.80 + 0.45 * SamplerScript.hash01(i, j, 257))
				_append_instance(near_buf, nrm, yaw, sxz, sy, wx - ox, gh - oy, wz - oz, custom)
				near_n += 1

		# 2. Mid ring (MID_R0..MID_R1)
		var mi0 := int(floor((cam_pos.x - MID_R1) / MID_STEP))
		var mi1 := int(ceil((cam_pos.x + MID_R1) / MID_STEP))
		var mj0 := int(floor((cam_pos.z - MID_R1) / MID_STEP))
		var mj1 := int(ceil((cam_pos.z + MID_R1) / MID_STEP))
		var mr0_2 := MID_R0 * MID_R0
		var mr1_2 := MID_R1 * MID_R1
		for j: int in range(mj0, mj1 + 1):
			for i: int in range(mi0, mi1 + 1):
				var h0 := SamplerScript.hash01(i, j, 311)
				var h1 := SamplerScript.hash01(i, j, 353)
				var wx := (float(i) + (h0 - 0.5) * 0.88) * MID_STEP
				var wz := (float(j) + (h1 - 0.5) * 0.88) * MID_STEP
				var d2 := (wx - cam_pos.x) * (wx - cam_pos.x) + (wz - cam_pos.z) * (wz - cam_pos.z)
				if d2 < mr0_2 or d2 > mr1_2:
					continue
				var suit := _eval_grass_suitability(smp, wx, wz)
				if suit.w > 0.5 or SamplerScript.hash01(i, j, 397) > suit.x:
					continue
				var gh: float = float(smp.call("terrain_h", wx, wz))
				var nrm: Vector3 = smp.call("terrain_normal", wx, wz, 2.0)
				nrm = Vector3(nrm.x * 0.40, 1.0, nrm.z * 0.40).normalized()
				var gcol: Color = smp.call("ground_color_linear", wx, wz)
				var g_clamped := Vector3(minf(gcol.r, 0.34), minf(gcol.g, 0.36), minf(gcol.b, 0.30))
				var rcol := g_clamped.lerp(gtint * 0.44, 0.42)
				var phase := clampf(SamplerScript.hash01(i, j, 433) * 0.96 + 0.02, 0.01, 0.99)
				var custom := Color(rcol.x, rcol.y, rcol.z, suit.z * 4.0 + phase)
				var yaw := SamplerScript.hash01(i, j, 467) * TAU
				var sxz := 1.08 + 0.48 * SamplerScript.hash01(i, j, 503)
				var sy := suit.y * (0.88 + 0.42 * SamplerScript.hash01(i, j, 541))
				_append_instance(mid_buf, nrm, yaw, sxz, sy, wx - ox, gh - oy, wz - oz, custom)
				mid_n += 1

		# 2b. Far ring (FAR_R0..FAR_R1): progressive noise-staggered tussock taper melting into ground tint out to 185 m!
		var fi0 := int(floor((cam_pos.x - FAR_R1) / FAR_STEP))
		var fi1 := int(ceil((cam_pos.x + FAR_R1) / FAR_STEP))
		var fj0 := int(floor((cam_pos.z - FAR_R1) / FAR_STEP))
		var fj1 := int(ceil((cam_pos.z + FAR_R1) / FAR_STEP))
		var fr0_2 := FAR_R0 * FAR_R0
		var fr1_2 := FAR_R1 * FAR_R1
		for j: int in range(fj0, fj1 + 1):
			for i: int in range(fi0, fi1 + 1):
				var h0 := SamplerScript.hash01(i, j, 557)
				var h1 := SamplerScript.hash01(i, j, 571)
				var wx := (float(i) + (h0 - 0.5) * 0.90) * FAR_STEP
				var wz := (float(j) + (h1 - 0.5) * 0.90) * FAR_STEP
				var d2 := (wx - cam_pos.x) * (wx - cam_pos.x) + (wz - cam_pos.z) * (wz - cam_pos.z)
				if d2 < fr0_2 or d2 > fr1_2:
					continue
				var suit := _eval_grass_suitability(smp, wx, wz)
				if suit.w > 0.5 or SamplerScript.hash01(i, j, 587) > suit.x * 0.92:
					continue
				var gh: float = float(smp.call("terrain_h", wx, wz))
				var nrm: Vector3 = smp.call("terrain_normal", wx, wz, 2.5)
				nrm = Vector3(nrm.x * 0.35, 1.0, nrm.z * 0.35).normalized()
				var gcol: Color = smp.call("ground_color_linear", wx, wz)
				var g_clamped := Vector3(minf(gcol.r, 0.34), minf(gcol.g, 0.36), minf(gcol.b, 0.30))
				var rcol := g_clamped.lerp(gtint * 0.44, 0.38)
				var phase := clampf(SamplerScript.hash01(i, j, 593) * 0.96 + 0.02, 0.01, 0.99)
				var custom := Color(rcol.x, rcol.y, rcol.z, suit.z * 4.0 + phase)
				var yaw := SamplerScript.hash01(i, j, 599) * TAU
				var sxz := 1.45 + 0.65 * SamplerScript.hash01(i, j, 607)
				var sy := suit.y * (0.95 + 0.45 * SamplerScript.hash01(i, j, 613))
				_append_instance(far_buf, nrm, yaw, sxz, sy, wx - ox, gh - oy, wz - oz, custom)
				far_n += 1

		# 3. Flowering seed plumes (1.5..PLUME_R)
		if has_plume and base_dens >= 0.22:
			var pi0 := int(floor((cam_pos.x - PLUME_R) / PLUME_STEP))
			var pi1 := int(ceil((cam_pos.x + PLUME_R) / PLUME_STEP))
			var pj0 := int(floor((cam_pos.z - PLUME_R) / PLUME_STEP))
			var pj1 := int(ceil((cam_pos.z + PLUME_R) / PLUME_STEP))
			var pr2 := PLUME_R * PLUME_R
			for j: int in range(pj0, pj1 + 1):
				for i: int in range(pi0, pi1 + 1):
					var wx := (float(i) + (SamplerScript.hash01(i, j, 601) - 0.5) * 0.85) * PLUME_STEP
					var wz := (float(j) + (SamplerScript.hash01(i, j, 641) - 0.5) * 0.85) * PLUME_STEP
					var d2 := (wx - cam_pos.x) * (wx - cam_pos.x) + (wz - cam_pos.z) * (wz - cam_pos.z)
					if d2 < 2.25 or d2 > pr2:
						continue
					var suit := _eval_grass_suitability(smp, wx, wz)
					if suit.w > 0.5 or SamplerScript.hash01(i, j, 677) > suit.x * 0.42:
						continue
					var gh: float = float(smp.call("terrain_h", wx, wz))
					var gcol: Color = smp.call("ground_color_linear", wx, wz)
					var phase := clampf(SamplerScript.hash01(i, j, 719) * 0.96 + 0.02, 0.01, 0.99)
					var custom := Color(gcol.r, gcol.g, gcol.b, suit.z * 4.0 + phase)
					var yaw := SamplerScript.hash01(i, j, 751) * TAU
					var sc := suit.y * (0.85 + 0.42 * SamplerScript.hash01(i, j, 787))
					_append_instance(plume_buf, Vector3.UP, yaw, sc, sc, wx - ox, gh - oy, wz - oz, custom)
					plume_n += 1

	# 4. Underfoot stones, twigs, forest litter & wildflowers (0..UNDER_R across ALL 15 biomes!)
	var u_bufs := {
		"stone": PackedFloat32Array(),
		"twig": PackedFloat32Array(),
		"litter": PackedFloat32Array(),
		"flower": PackedFloat32Array(),
	}
	var u_ns := {"stone": 0, "twig": 0, "litter": 0, "flower": 0}
	var bid: String = str(smp.get("biome_id"))
	var stand: String = str(smp.get("stand_mode"))
	var ui0 := int(floor((cam_pos.x - UNDER_R) / UNDER_STEP))
	var ui1 := int(ceil((cam_pos.x + UNDER_R) / UNDER_STEP))
	var uj0 := int(floor((cam_pos.z - UNDER_R) / UNDER_STEP))
	var uj1 := int(ceil((cam_pos.z + UNDER_R) / UNDER_STEP))
	var ur2 := UNDER_R * UNDER_R
	for j: int in range(uj0, uj1 + 1):
		for i: int in range(ui0, ui1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 821) - 0.5) * 0.88) * UNDER_STEP
			var wz := (float(j) + (SamplerScript.hash01(i, j, 857) - 0.5) * 0.88) * UNDER_STEP
			if (wx - cam_pos.x) * (wx - cam_pos.x) + (wz - cam_pos.z) * (wz - cam_pos.z) > ur2:
				continue
			var gh: float = float(smp.call("terrain_h", wx, wz))
			var wh: float = float(smp.call("water_h", wx, wz))
			if wh > gh - 0.03:
				continue
			var sl: float = float(smp.call("slope", wx, wz))
			if sl > 0.42:
				continue
			var roll := SamplerScript.hash01(i, j, 883)
			var gcol: Color = smp.call("ground_color_linear", wx, wz)
			var nrm: Vector3 = smp.call("terrain_normal", wx, wz, 1.2)
			var yaw := SamplerScript.hash01(i, j, 919) * TAU
			var kind := ""
			var col := Color(gcol.r, gcol.g, gcol.b, 0.5)
			var sc := 0.85 + 0.55 * SamplerScript.hash01(i, j, 947)

			if rr_on and sid_g in ["barrens", "pass"]:
				continue
			if (bid == "korona" and OS.get_environment("KRATOR_KR_PASS") != "0") or (bid == "clivobredos" and OS.get_environment("KRATOR_CB_PASS") != "0"):
				# Dedicated `kr_ground_pass.gd` / `cb_ground_pass.gd` places bevelled slab clasts, 3D hummocks & shed husk shards (suppress polka-dot cube grid)
				continue
			if stand == "treeless":
				var on_ov_glacier_snow := (bid == "opalvalley" and str(smp.get("station_id")) == "glacier" and ((wx > -356.0 and absf(wz) < 340.0) or (gcol.b > 0.34 and gcol.b > gcol.r * 1.03)))
				if not on_ov_glacier_snow and roll < 0.34:
					kind = "stone"
					if bid == "copperglacier":
						var min_r := SamplerScript.hash01(i, j, 977)
						if min_r < 0.28:
							col = Color(0.08, 0.36, 0.24, 0.5) # malachite clast
						elif min_r < 0.46:
							col = Color(0.07, 0.16, 0.42, 0.5) # azurite clast
						else:
							col = Color(gcol.r * 0.88, gcol.g * 0.90, gcol.b * 0.95, 0.5)
					else:
						col = Color(gcol.r * 1.12, gcol.g * 1.08, gcol.b * 1.04, 0.5)
			elif stand == "climax":
				if roll < 0.26:
					kind = "litter"
					col = Color(0.18, 0.12, 0.06, 0.5)
				elif roll < 0.42:
					kind = "twig"
					col = Color(0.16, 0.11, 0.07, 0.5)
				elif roll < 0.50:
					kind = "stone"
					col = Color(gcol.r * 0.95, gcol.g * 0.95, gcol.b * 0.95, 0.5)
				elif roll < 0.56 and base_dens > 0.4:
					kind = "flower"
					col = _flower_tint(SamplerScript.hash01(i, j, 991))
			else:
				if roll < 0.18:
					kind = "stone"
					col = Color(gcol.r * 1.08, gcol.g * 1.05, gcol.b * 1.02, 0.5)
				elif roll < 0.28:
					kind = "twig"
					col = Color(0.18, 0.13, 0.08, 0.5)
				elif roll < 0.36 and base_dens > 0.35:
					kind = "litter"
					col = Color(0.20, 0.15, 0.08, 0.5)
				elif roll < 0.45 and base_dens > 0.48:
					kind = "flower"
					col = _flower_tint(SamplerScript.hash01(i, j, 997))

			if kind != "":
				var kbuf: PackedFloat32Array = u_bufs[kind]
				_append_instance(kbuf, nrm, yaw, sc, sc, wx - ox, gh - oy, wz - oz, col)
				u_ns[kind] = int(u_ns[kind]) + 1

	var under_out := {}
	for k: String in UNDER_KINDS:
		under_out[k] = {"buf": u_bufs[k], "n": u_ns[k]}
	return {
		"origin": origin,
		"near_buf": near_buf, "near_n": near_n,
		"mid_buf": mid_buf, "mid_n": mid_n,
		"far_buf": far_buf, "far_n": far_n,
		"plume_buf": plume_buf, "plume_n": plume_n,
		"under": under_out,
	}


static func _flower_tint(h: float) -> Color:
	if h < 0.34:
		return Color(0.68, 0.52, 0.10, 0.8) # golden buttercup / potentilla
	elif h < 0.67:
		return Color(0.64, 0.62, 0.68, 0.8) # white-lilac anemone
	return Color(0.46, 0.20, 0.52, 0.8)     # alpine violet / gentian


static func _make_mmi(nm: String, mesh: Mesh, mat: Material) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = false
	mm.use_custom_data = true
	mm.mesh = mesh
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nm
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mmi


static func _build_clump_mesh(n_blades: int, base_h: float, half_w: float, spread_r: float) -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for b: int in n_blades:
		var ang := (float(b) + 0.37 * float((b * 5) % 7)) / float(n_blades) * TAU
		var ca := cos(ang); var sa := sin(ang)
		var dir := Vector3(ca, 0.0, sa)
		var side := Vector3(-sa, 0.0, ca)
		var r0 := spread_r * (0.24 + 0.76 * fmod(float(b) * 0.618034, 1.0))
		var h := base_h * (0.74 + 0.54 * fmod(float(b) * 0.381966 + 0.21, 1.0))
		var arch := h * (0.26 + 0.24 * fmod(float(b) * 0.754877, 1.0))
		var hw0 := half_w * (0.85 + 0.30 * float(b & 1))
		var hw1 := hw0 * 0.58
		var base_p := dir * r0 + Vector3(0.0, -0.025, 0.0)
		var mid_p := base_p + dir * (arch * 0.38) + Vector3(0.0, h * 0.54, 0.0)
		var tip_p := base_p + dir * arch + Vector3(0.0, h, 0.0)
		var t0 := (mid_p - base_p).normalized()
		var t1 := (tip_p - mid_p).normalized()
		var n0 := side.cross(t0).normalized()
		var n1 := side.cross(t1).normalized()
		if n0.y < 0.0: n0 = -n0
		if n1.y < 0.0: n1 = -n1
		var v0 := verts.size()
		verts.append(base_p - side * hw0); verts.append(base_p + side * hw0)
		verts.append(mid_p - side * hw1); verts.append(mid_p + side * hw1)
		verts.append(tip_p)
		norms.append((n0 - side * 0.22).normalized()); norms.append((n0 + side * 0.22).normalized())
		norms.append((n1 - side * 0.18).normalized()); norms.append((n1 + side * 0.18).normalized())
		norms.append((n1 + Vector3(0.0, 0.35, 0.0)).normalized())
		uvs.append(Vector2(0.0, 0.0)); uvs.append(Vector2(1.0, 0.0))
		uvs.append(Vector2(0.15, 0.54)); uvs.append(Vector2(0.85, 0.54))
		uvs.append(Vector2(0.5, 1.0))
		indices.append_array([v0, v0 + 1, v0 + 2, v0 + 1, v0 + 3, v0 + 2, v0 + 2, v0 + 3, v0 + 4])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = indices
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


static func _build_plume_mesh(w: float, h: float) -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var hw := w * 0.5
	for q: int in 2:
		var ang := float(q) * (PI * 0.5) + 0.32
		var side := Vector3(cos(ang), 0.0, sin(ang)) * hw
		var nrm := Vector3(-sin(ang), 0.35, cos(ang)).normalized()
		var v0 := verts.size()
		verts.append(Vector3(-side.x, -0.03, -side.z))
		verts.append(Vector3(side.x, -0.03, side.z))
		verts.append(Vector3(-side.x, h, -side.z))
		verts.append(Vector3(side.x, h, side.z))
		for _k: int in 4:
			norms.append(nrm)
		uvs.append(Vector2(0.0, 0.0)); uvs.append(Vector2(1.0, 0.0))
		uvs.append(Vector2(0.0, 1.0)); uvs.append(Vector2(1.0, 1.0))
		indices.append_array([v0, v0 + 1, v0 + 2, v0 + 1, v0 + 3, v0 + 2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = indices
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


static func _tri_u(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, petal: float) -> void:
	for v: Vector3 in [a, b, c]:
		st.set_color(Color(petal, 0.0, 0.0))
		st.add_vertex(v)


static func _build_under_mesh(kind: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if kind == "stone":
		var ring := 6
		var top := Vector3(0.02, 0.065, -0.01)
		var pts: Array = []
		for i: int in ring:
			var a := TAU * float(i) / float(ring)
			var r := 0.08 + 0.028 * sin(a * 2.0 + 0.7)
			pts.append([Vector3(cos(a) * r, 0.032 + 0.01 * cos(a * 3.0), sin(a) * r), Vector3(cos(a) * r * 1.08, -0.02, sin(a) * r * 1.08)])
		for i: int in ring:
			var j := (i + 1) % ring
			_tri_u(st, top, pts[j][0], pts[i][0], 0.0)
			_tri_u(st, pts[i][0], pts[j][0], pts[j][1], 0.0)
			_tri_u(st, pts[i][0], pts[j][1], pts[i][1], 0.0)
	elif kind == "twig":
		var path: Array[Vector3] = [Vector3(-0.15, 0.012, 0.0), Vector3(-0.03, 0.022, 0.02), Vector3(0.09, 0.014, -0.015), Vector3(0.17, 0.02, 0.03)]
		for i: int in path.size() - 1:
			var a: Vector3 = path[i]
			var b: Vector3 = path[i + 1]
			var w := 0.009 * (1.0 - 0.2 * float(i))
			var offs: Array[Vector3] = [Vector3(0, w, 0), Vector3(0, -w * 0.5, w), Vector3(0, -w * 0.5, -w)]
			for k: int in 3:
				var o0: Vector3 = offs[k]
				var o1: Vector3 = offs[(k + 1) % 3]
				_tri_u(st, a + o0, b + o0, b + o1, 0.0)
				_tri_u(st, a + o0, b + o1, a + o1, 0.0)
	elif kind == "litter":
		for l: int in 3:
			var a := TAU * float(l) / 3.0 + 0.5
			var c := Vector3(cos(a) * 0.065, 0.006 + 0.004 * float(l), sin(a) * 0.065)
			var d := Vector3(cos(a + 1.1), 0.0, sin(a + 1.1))
			var sdir := Vector3(-d.z, 0.0, d.x)
			var tip := c + d * 0.055 + Vector3(0, 0.012, 0)
			var tail := c - d * 0.055
			_tri_u(st, tail, c + sdir * 0.026, tip, 0.0)
			_tri_u(st, tail, tip, c - sdir * 0.026, 0.0)
	else:
		var top := Vector3(0.01, 0.19, 0.0)
		for k: int in 3:
			var a := TAU * float(k) / 3.0
			var a2 := TAU * float(k + 1) / 3.0
			_tri_u(st, Vector3(cos(a) * 0.004, 0.0, sin(a) * 0.004), Vector3(cos(a2) * 0.004, 0.0, sin(a2) * 0.004), top, 0.0)
		for k: int in 5:
			var a := TAU * float(k) / 5.0
			var d := Vector3(cos(a), 0.25, sin(a)).normalized()
			var sdir := Vector3(-d.z, 0.0, d.x).normalized()
			_tri_u(st, top, top + d * 0.034 + sdir * 0.014, top + d * 0.048, 1.0)
			_tri_u(st, top, top + d * 0.048, top + d * 0.034 - sdir * 0.014, 1.0)
	st.generate_normals()
	return st.commit()
