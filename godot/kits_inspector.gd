# Walkable Godot-native Kits Inspector & Interior Lighting Host (`res://kits_inspector.tscn`).
# Reachable from the main Krator Worlds Gallery (`res://gallery.tscn` -> "Kits Inspector" or any Building Kit card).
# Features:
#   - Live Kit Browser Drawer (`B`) & Top-Bar Switcher across all 51 ported cultural & architectural building kits
#   - Spacious walkable street/plaza grid grouped by family & wealth, with 3D placards and piece jump POIs (Door & Inside)
#   - Static structural `ConcavePolygonShape3D` collision with passable doorway apertures + Grounded `CharacterBody3D` Walker
#   - `F` Walk <-> Free-Fly, `V` 1st/3rd-person, `G` Fly Pin / Drop Ground, `0.5x/1x/2x/4x` speed
#   - `C` / Double-click 3D Cursor Pin, `I` Object/Surface/Fixture Record Inspector, `P` 3D Polygon/Distance/Area tool, `M` Minimap
#   - Full `KratorSky` Day/Night clock (`00:00..24:00` slider, Day/Dusk/Night presets, `[` / `]` hour step, Hold/1x/60x/300x)
#   - Real-time Interior Lighting Mode toggle (`Auto by Culture` | `Force Electrified` | `Force Flame/Lantern` | `Lights Off`)
extends Node3D

const KitLighting := preload("res://krator/kit_lighting.gd")
const SkyScript := preload("res://krator/sky.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")

var manifest: Dictionary = {}
var kit_ids: Array = []
var current_kit_id := "iziz-vernacular"
var current_variant := 0
var modular_showcase_mode := false
var modular_seed: int = 0
var lighting_mode := KitLighting.MODE_AUTO
var placards_visible := true
var buildings_visible := true
var sdfgi_on := false
var clock_rate := 0.0   # default Hold so inspector time stays where set unless running

var sky: Node3D = null
var host_ui: KratorHostUI = null
var plaza_root: Node3D = null
var placard_root: Node3D = null
var light_rig: Dictionary = {}
var door_rig: Dictionary = {}
var doors_open_all := false
var btn_doors_all: Button = null
var placed_lots: Array = []     # [{key, name, family, wealth, trades, w, d, h, tris, pos: Vector3, door_world: Vector3, inside_world: Vector3, lighting: Dictionary, bset: Dictionary, surfaces: Array}]
var builder: KratorMultikitCity = null

# Walker & Camera
var walker: CharacterBody3D = null
var walker_mesh: MeshInstance3D = null
var avatar_rig: PlayerAvatar.WalkerAvatarRig = null
var cam: Camera3D = null
var walk_mode := true
var first_person := true
var speed_mult := 1.0
var yaw := 0.0
var pitch := -0.08
var tp_dist := 5.5
var _dragging_look := false
var _dragging_pan := false
var _press_pos := Vector2.ZERO

# Cursor Pin, Inspector & Polygon Measure Tool
var has_pin := false
var pin_pos := Vector3.ZERO
var pin_node: Node3D = null
var poly_pts: Array[Vector3] = []
var poly_node: Node3D = null
var last_inspect_title := ""
var last_inspect_body := ""
var _inspect_pinned := false

# Extra Kit Inspector UI controls & Kit Browser Drawer
var kit_summary_lbl: Label = null
var btn_mod_showcase: Button = null
var btn_reroll_seed: Button = null
var btn_copy_seed: Button = null
var seed_badge_lbl: Label = null
var mode_btns := {}
var var_btns := {}
var drawer_panel: PanelContainer = null
var drawer_search: LineEdit = null
var drawer_list: VBoxContainer = null
var drawer_lineage_filter := ""
var drawer_light_filter := ""
var drawer_mod_only := false
var btn_drawer_mod: Button = null
var drawer_lin_btns := {}
var drawer_lit_btns := {}


static func _is_modular_piece(key: String, pd: Dictionary = {}) -> bool:
	if key.contains("_mod_") or key.contains("-mod-") or key.ends_with("_mod") or key.ends_with("-mod") or key.begins_with("zj_catacomb"):
		return true
	return str(pd.get("family", "")).to_lower() == "modular"


func _kit_modular_count(kit_id: String) -> int:
	var kits_map: Dictionary = manifest.get("kits", {})
	var kd: Dictionary = kits_map.get(kit_id, {})
	var pieces_dict: Dictionary = kd.get("pieces", {}) if kd.get("pieces") is Dictionary else {}
	var n := 0
	for pk in pieces_dict:
		var pd: Dictionary = pieces_dict[pk] if pieces_dict[pk] is Dictionary else {}
		if _is_modular_piece(str(pk), pd):
			n += 1
	return n

# CLI / Screenshot automation
var _cli_piece := ""
var _cli_view := ""
var _cli_cam := ""
var _cli_rel_eye: Array = []
var _cli_rel_at: Array = []
var _cli_doors := ""
var _cli_inspect_center := false
var _shot_path := ""
var _shot_frames := 0
var _shot_batch: Array = []
var _shot_batch_idx := -1
var _elapsed := 0.0
var _coyote_time := 0.0
var _stuck_time := 0.0
var _last_walker_pos := Vector3.ZERO


func _ready() -> void:
	_load_manifest_index()
	_parse_startup_context()
	_setup_sky()
	_setup_walker_and_camera()
	_setup_markers()
	_setup_ui()
	_load_kit(current_kit_id)
	_apply_cli_initial_view()


func _load_manifest_index() -> void:
	var m = KData.read_json("res://data/kits/kits-manifest.json")
	if m is Dictionary:
		manifest = KratorGalleryNav.with_unlisted_kits(m)   # also the exported packs the manifest misses
		var kmap: Dictionary = manifest.get("kits", {})
		kit_ids = kmap.keys()
		kit_ids.sort()
	if not kit_ids.has(current_kit_id) and not kit_ids.is_empty():
		current_kit_id = str(kit_ids[0])


func _parse_startup_context() -> void:
	var pe := KratorGalleryNav.pending_entry
	if not pe.is_empty():
		if pe.has("kit_id"):
			var pk := str(pe["kit_id"])
			if kit_ids.has(pk):
				current_kit_id = pk
		if pe.has("modular_only"):
			modular_showcase_mode = bool(pe["modular_only"])

	for arg in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if arg.begins_with("--kit="):
			var k := arg.trim_prefix("--kit=").strip_edges()
			if kit_ids.has(k):
				current_kit_id = k
		elif arg == "--modular" or arg == "--modular=1" or arg == "--modular=true":
			modular_showcase_mode = true
		elif arg == "--modular=0" or arg == "--modular=false":
			modular_showcase_mode = false
		elif arg.begins_with("--variant="):
			current_variant = maxi(0, int(arg.trim_prefix("--variant=").strip_edges()))
		elif arg.begins_with("--piece="):
			_cli_piece = arg.trim_prefix("--piece=").strip_edges()
		elif arg.begins_with("--view="):
			_cli_view = arg.trim_prefix("--view=").strip_edges().to_lower()
		elif arg.begins_with("--cam="):
			_cli_cam = arg.trim_prefix("--cam=").strip_edges()
		elif arg.begins_with("--hour="):
			var hv := float(arg.trim_prefix("--hour="))
			set_meta("_init_hour", fposmod(hv, 24.0))
		elif arg.begins_with("--lighting="):
			var lm := arg.trim_prefix("--lighting=").strip_edges().to_lower()
			if lm in [KitLighting.MODE_AUTO, KitLighting.MODE_ELECTRIFIED, KitLighting.MODE_TRADITIONAL, KitLighting.MODE_OFF]:
				lighting_mode = lm
		elif arg == "--hide-ui":
			set_meta("_init_hide_ui", true)
		elif arg.begins_with("--doors="):
			_cli_doors = arg.trim_prefix("--doors=").strip_edges().to_lower()
			doors_open_all = (_cli_doors == "open")
		elif arg == "--inspect-center":
			_cli_inspect_center = true
		elif arg == "--third-person":
			first_person = false
		elif arg == "--first-person":
			first_person = true
		elif arg.begins_with("--shot="):
			_shot_path = arg.trim_prefix("--shot=").strip_edges()
		elif arg.begins_with("--shot-batch="):
			var bp := arg.trim_prefix("--shot-batch=").strip_edges()
			var abs_bp := ProjectSettings.globalize_path(bp) if bp.begins_with("res://") else bp
			if FileAccess.file_exists(abs_bp):
				var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(abs_bp))
				if parsed is Array and not (parsed as Array).is_empty():
					_shot_batch = parsed as Array
					_shot_batch_idx = 0
					var first_s: Dictionary = _shot_batch[0]
					if first_s.has("kit") and kit_ids.has(str(first_s["kit"])):
						current_kit_id = str(first_s["kit"])
					if first_s.has("modular_only"):
						modular_showcase_mode = bool(first_s["modular_only"])
					if first_s.has("variant"):
						current_variant = maxi(0, int(first_s["variant"]))


func _setup_sky() -> void:
	sky = SkyScript.new()
	sky.name = "KratorSky"
	sky.hour = float(get_meta("_init_hour", 10.5))
	sky.running = false
	add_child(sky)
	KitLighting.configure_exterior_sun(sky.sun, sky.shine)
	# Enable surface detail, architectural weathering, crisp near sun shadows, SSAO, SSIL bounce, AgX bloom & 16x aniso
	KratorWeather.apply({"weather": 0.65, "wet": 0.0, "aridity": 0.22})
	KratorDetail.apply({"detail": 0.65, "tangents": true})
	var is_gpu := RenderingServer.get_current_rendering_method() != "gl_compatibility" and DisplayServer.get_name() != "headless"
	var is_discrete := is_gpu and RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_DISCRETE_GPU
	if is_gpu:
		var vp := get_viewport()
		if vp != null:
			vp.anisotropic_filtering_level = Viewport.ANISOTROPY_16X if is_discrete else Viewport.ANISOTROPY_8X
			vp.msaa_3d = Viewport.MSAA_4X if is_discrete else Viewport.MSAA_2X
			vp.use_debanding = true
		RenderingServer.directional_shadow_atlas_set_size(8192 if is_discrete else 4096, true)
		RenderingServer.directional_soft_shadow_filter_set_quality(
			RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM if is_discrete else RenderingServer.SHADOW_QUALITY_SOFT_LOW
		)
	if sky.sun != null:
		sky.sun.directional_shadow_max_distance = 380.0
		sky.sun.directional_shadow_split_1 = 0.045
		sky.sun.directional_shadow_split_2 = 0.15
		sky.sun.directional_shadow_split_3 = 0.40
		sky.sun.directional_shadow_blend_splits = true
		if is_discrete:
			sky.sun.light_angular_distance = 0.35
	if sky.env != null:
		sky.env.tonemap_mode = Environment.TONE_MAPPER_AGX
		sky.env.tonemap_agx_contrast = 1.22
		sky.env.ambient_light_sky_contribution = 0.88
		sky.env.ambient_light_color = Color(0.76, 0.70, 0.60)
		sky.env.ambient_light_energy = 1.32
		if is_gpu:
			sky.env.ssao_enabled = true
			sky.env.ssao_radius = 1.0
			sky.env.ssao_intensity = 1.65
			sky.env.ssao_power = 1.45
			sky.env.ssao_light_affect = 0.28
			sky.env.ssao_sharpness = 0.92
			if is_discrete:
				sky.env.ssil_enabled = true
				sky.env.ssil_radius = 3.8
				sky.env.ssil_intensity = 0.85
				sky.env.ssil_sharpness = 0.92
				sky.env.glow_enabled = true
				sky.env.glow_intensity = 0.28
				sky.env.glow_bloom = 0.04
				sky.env.glow_hdr_threshold = 1.12


func _setup_walker_and_camera() -> void:
	walker = CharacterBody3D.new()
	walker.name = "KitWalker"
	walker.floor_snap_length = 0.45
	walker.floor_max_angle = deg_to_rad(52.0)
	walker.floor_stop_on_slope = true
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.72
	col.shape = cap
	col.position = Vector3(0.0, 0.86, 0.0)
	walker.add_child(col)

	# Stylized 3rd-person surveyor figure
	walker_mesh = MeshInstance3D.new()
	var body_cap := CapsuleMesh.new()
	body_cap.radius = 0.28
	body_cap.height = 1.66
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.78, 0.62, 0.34)
	wmat.roughness = 0.65
	body_cap.material = wmat
	walker_mesh.mesh = body_cap
	walker_mesh.position = Vector3(0.0, 0.83, 0.0)
	walker_mesh.visible = false
	walker.add_child(walker_mesh)
	add_child(walker)
	avatar_rig = PlayerAvatar.attach_to_walker(walker, 0.0, walker_mesh)

	cam = Camera3D.new()
	cam.name = "InspectorCamera"
	cam.fov = 62.0
	cam.near = 0.12
	cam.far = 6000.0
	cam.cull_mask = 0xFFFFF   # sees both Layer 1 exterior and Layer 2 indoor surfaces
	cam.current = true
	add_child(cam)


func _setup_markers() -> void:
	pin_node = Node3D.new()
	pin_node.name = "CursorPin"
	pin_node.visible = false
	var stem := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.05
	cyl.bottom_radius = 0.05
	cyl.height = 2.6
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.albedo_color = Color(1.0, 0.82, 0.28)
	cyl.material = pmat
	stem.mesh = cyl
	stem.position = Vector3(0.0, 1.3, 0.0)
	pin_node.add_child(stem)
	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.24
	sph.height = 0.48
	sph.material = pmat
	head.mesh = sph
	head.position = Vector3(0.0, 2.7, 0.0)
	pin_node.add_child(head)
	add_child(pin_node)

	poly_node = Node3D.new()
	poly_node.name = "PolyMeasure"
	add_child(poly_node)


func _setup_ui() -> void:
	host_ui = KratorHostUI.new()
	host_ui.name = "HostUI"
	add_child(host_ui)

	host_ui.btn_ride.visible = false
	host_ui.btn_flora.text = "Placards"
	host_ui.btn_flora.tooltip_text = "Show / hide 3D street building placards"

	# Populate top-bar case switcher with all ported kits (badging modular showcase kits)
	var kit_cases: Array = []
	var kits_map: Dictionary = manifest.get("kits", {})
	for kid0 in kit_ids:
		var kid := str(kid0)
		var kd: Dictionary = kits_map.get(kid, {})
		var mcnt := _kit_modular_count(kid)
		var clbl := ("%s (%d ★%d)" % [kid, int(kd.get("pieceCount", 0)), mcnt]) if mcnt > 0 else ("%s (%d)" % [kid, int(kd.get("pieceCount", 0))])
		kit_cases.append({
			"label": clbl,
			"path": kid,
		})
	host_ui.set_custom_cases(kit_cases, current_kit_id)

	# Connect standard KratorHostUI signals
	host_ui.case_selected.connect(func(kid: String): _load_kit(kid))
	host_ui.poi_selected.connect(_on_poi_selected)
	host_ui.walk_toggled.connect(func(on: bool): _set_walk_mode(on))
	host_ui.first_person_toggled.connect(func(on: bool): _set_first_person(on))
	host_ui.ground_requested.connect(_drop_to_ground)
	host_ui.speed_selected.connect(func(m: float): speed_mult = m)
	host_ui.tool_changed.connect(_on_tool_changed)
	host_ui.pin_action.connect(_on_pin_action)
	host_ui.layer_toggled.connect(_on_layer_toggled)
	host_ui.gi_toggled.connect(_on_gi_toggled)
	host_ui.hour_changed.connect(func(h: float):
		sky.hour = fposmod(h, 24.0)
		sky._update()
	)
	host_ui.clock_rate_selected.connect(_set_clock_rate)
	host_ui.poly_action.connect(_on_poly_action)
	host_ui.gallery_requested.connect(func(): KratorGalleryNav.return_to_gallery(get_tree()))
	host_ui.minimap_picked.connect(_on_minimap_picked)
	host_ui.btn_copy_cam.pressed.connect(_copy_view_json)
	host_ui.btn_copy_xz.pressed.connect(_copy_xz_json)

	# Inject Kit Browser & Lighting Mode rows directly into host_ui.left_body
	var r_kit := HBoxContainer.new()
	r_kit.add_theme_constant_override("separation", 4)
	host_ui.left_body.add_child(r_kit)
	host_ui.left_body.move_child(r_kit, 0)
	r_kit.add_child(KratorHostUI._tag_lbl("Kit:"))

	var btn_drawer := KratorHostUI._make_btn("Browse All %d Kits (B)" % kit_ids.size(), "Open searchable Kit Browser drawer with culture, lineage & lighting filters (B)")
	btn_drawer.add_theme_color_override("font_color", Color(1.0, 0.90, 0.58))
	btn_drawer.pressed.connect(func(): _toggle_drawer())
	r_kit.add_child(btn_drawer)

	var b_pk := KratorHostUI._make_btn("< Kit", "Previous building kit")
	b_pk.pressed.connect(func(): _step_kit(-1))
	r_kit.add_child(b_pk)

	var b_nk := KratorHostUI._make_btn("Kit >", "Next building kit")
	b_nk.pressed.connect(func(): _step_kit(1))
	r_kit.add_child(b_nk)

	btn_mod_showcase = KratorHostUI._make_btn("★ Modular Showcase", "Toggle dedicated Multi-Variant Modular Showcase view (spawns 6 distinct procedural seeds side by side for every modular archetype in this kit)", true)
	btn_mod_showcase.add_theme_color_override("font_color", Color(1.0, 0.90, 0.44))
	btn_mod_showcase.button_pressed = modular_showcase_mode
	btn_mod_showcase.toggled.connect(func(on: bool):
		modular_showcase_mode = on
		_load_kit(current_kit_id)
	)
	r_kit.add_child(btn_mod_showcase)

	btn_reroll_seed = KratorHostUI._make_btn("Reroll Seed", "Pick a fresh deterministic seed to shuffle modular variants & showcase rows")
	btn_reroll_seed.add_theme_color_override("font_color", Color(0.76, 0.96, 0.82))
	btn_reroll_seed.pressed.connect(func(): _reroll_modular_seed())
	r_kit.add_child(btn_reroll_seed)

	btn_copy_seed = KratorHostUI._make_btn("Copy Seed", "Copy the active modular seed string to the clipboard")
	btn_copy_seed.add_theme_color_override("font_color", Color(0.84, 0.90, 1.0))
	btn_copy_seed.pressed.connect(func(): _copy_modular_seed())
	r_kit.add_child(btn_copy_seed)

	seed_badge_lbl = KratorHostUI._tag_lbl("Seed: 0")
	seed_badge_lbl.add_theme_color_override("font_color", Color(0.95, 0.88, 0.56))
	r_kit.add_child(seed_badge_lbl)

	var r_kit2 := HBoxContainer.new()
	r_kit2.add_theme_constant_override("separation", 4)
	host_ui.left_body.add_child(r_kit2)
	host_ui.left_body.move_child(r_kit2, 1)

	r_kit2.add_child(KratorHostUI._tag_lbl("Var:"))
	for vi in [0, 1, 2, 3, 4, 5]:
		var v_idx: int = int(vi)
		var vb := KratorHostUI._make_btn("v%d" % v_idx, "Prototype variant %d" % v_idx, true)
		vb.button_pressed = (v_idx == current_variant)
		vb.visible = (v_idx < 2)
		vb.pressed.connect(func():
			current_variant = v_idx
			_load_kit(current_kit_id)
		)
		var_btns[v_idx] = vb
		r_kit2.add_child(vb)

	btn_doors_all = KratorHostUI._make_btn("Doors (O): Shut", "Open or shut all building doors in the active kit (O) — or press E / click any door to toggle one", true)
	btn_doors_all.button_pressed = doors_open_all
	btn_doors_all.text = "Doors (O): Open All" if doors_open_all else "Doors (O): Shut"
	btn_doors_all.toggled.connect(func(on: bool):
		doors_open_all = on
		btn_doors_all.text = "Doors (O): Open All" if on else "Doors (O): Shut"
		KratorKitDoors.set_all_open(door_rig, 1.0 if on else 0.0, false)
	)
	r_kit2.add_child(btn_doors_all)

	kit_summary_lbl = KratorHostUI._tag_lbl("")
	kit_summary_lbl.add_theme_color_override("font_color", Color(0.92, 0.84, 0.64))
	r_kit2.add_child(kit_summary_lbl)

	# Lighting Mode & Day/Dusk/Night Quick Presets row
	var r_lit := HBoxContainer.new()
	r_lit.add_theme_constant_override("separation", 4)
	host_ui.left_body.add_child(r_lit)
	host_ui.left_body.move_child(r_lit, host_ui.left_body.get_child_count() - 2)
	r_lit.add_child(KratorHostUI._tag_lbl("Lights (L):"))

	for lm_pair in [
		[KitLighting.MODE_AUTO, "Auto (Culture)", "Use the kit culture's authentic lighting (Electrified vs Flame/Lantern)"],
		[KitLighting.MODE_ELECTRIFIED, "Electrified", "Force crisp electric ceiling/wall fixtures (lumen panels / tungsten / industrial amber)"],
		[KitLighting.MODE_TRADITIONAL, "Flame / Lantern", "Force pre-industrial hearth, brazier, butter-lamp, or oil-lantern fixtures"],
		[KitLighting.MODE_OFF, "Off", "Turn off all artificial building fixtures"],
	]:
		var mkey := str(lm_pair[0])
		var mb := KratorHostUI._make_btn(str(lm_pair[1]), str(lm_pair[2]), true)
		mb.button_pressed = (mkey == lighting_mode)
		mb.pressed.connect(func(): _set_lighting_mode(mkey))
		mode_btns[mkey] = mb
		r_lit.add_child(mb)

	r_lit.add_child(KratorHostUI._tag_lbl("  Preset:"))
	for tp in [["Day", 10.5], ["Dusk", 18.25], ["Night", 22.5]]:
		var pname := str(tp[0])
		var phour := float(tp[1])
		var pb := KratorHostUI._make_btn(pname, "Set sky clock to %s (%02d:%02d)" % [pname, int(phour), int(fmod(phour * 60.0, 60.0))])
		pb.pressed.connect(func():
			_set_clock_rate(0.0)
			sky.hour = phour
			sky._update()
		)
		r_lit.add_child(pb)

	_build_kit_drawer()
	_set_clock_rate(0.0)
	if bool(get_meta("_init_hide_ui", false)):
		host_ui.set_chrome_visible(false)


func _build_kit_drawer() -> void:
	drawer_panel = PanelContainer.new()
	drawer_panel.name = "KitBrowserDrawer"
	drawer_panel.visible = false
	drawer_panel.position = Vector2(16, 62)
	drawer_panel.custom_minimum_size = Vector2(660, 560)
	drawer_panel.add_theme_stylebox_override("panel", KratorHostUI._box_style(
		Color(0.082, 0.072, 0.054, 0.97), Color(0.76, 0.56, 0.24, 0.95), 8, 12, 10
	))
	host_ui.add_child(drawer_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	drawer_panel.add_child(vbox)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	vbox.add_child(hdr)
	var ttl := Label.new()
	ttl.text = "BUILDING KITS BROWSER (%d PORTED KITS)" % kit_ids.size()
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl.add_theme_font_size_override("font_size", 14)
	ttl.add_theme_color_override("font_color", Color(0.94, 0.82, 0.52))
	hdr.add_child(ttl)
	var b_cls := KratorHostUI._make_btn("Close (B / Esc)", "Close Kit Browser drawer")
	b_cls.pressed.connect(func(): drawer_panel.visible = false)
	hdr.add_child(b_cls)

	drawer_search = LineEdit.new()
	drawer_search.placeholder_text = "Filter kits by ID, name, culture, lineage, or pack…"
	drawer_search.clear_button_enabled = true
	drawer_search.text_changed.connect(func(_t: String): _refresh_drawer_list())
	vbox.add_child(drawer_search)

	var frow := HBoxContainer.new()
	frow.add_theme_constant_override("separation", 4)
	vbox.add_child(frow)
	frow.add_child(KratorHostUI._tag_lbl("Lineage:"))
	for lin in [["", "All"], ["core_engine", "core_engine"], ["vernacular", "vernacular"], ["xanadu", "xanadu"], ["yuni", "yuni"], ["catalog", "catalog"]]:
		var lk := str(lin[0])
		var lb := KratorHostUI._make_btn(str(lin[1]), "Filter lineage", true)
		lb.button_pressed = (lk == "")
		lb.pressed.connect(func():
			drawer_lineage_filter = lk
			_refresh_drawer_list()
		)
		drawer_lin_btns[lk] = lb
		frow.add_child(lb)

	frow.add_child(KratorHostUI._tag_lbl("  Lights:"))
	for lf in [["", "All"], ["electrified", "Electrified"], ["traditional", "Flame/Lantern"]]:
		var lfk := str(lf[0])
		var lfb := KratorHostUI._make_btn(str(lf[1]), "Filter default culture lighting", true)
		lfb.button_pressed = (lfk == "")
		lfb.pressed.connect(func():
			drawer_light_filter = lfk
			_refresh_drawer_list()
		)
		drawer_lit_btns[lfk] = lfb
		frow.add_child(lfb)

	btn_drawer_mod = KratorHostUI._make_btn("★ Modular", "Show only kits with procedural modular showcases", true)
	btn_drawer_mod.add_theme_color_override("font_color", Color(1.0, 0.90, 0.44))
	btn_drawer_mod.button_pressed = drawer_mod_only
	btn_drawer_mod.toggled.connect(func(on: bool):
		drawer_mod_only = on
		_refresh_drawer_list()
	)
	frow.add_child(btn_drawer_mod)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.custom_minimum_size = Vector2(636, 420)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(sc)

	drawer_list = VBoxContainer.new()
	drawer_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	drawer_list.add_theme_constant_override("separation", 4)
	sc.add_child(drawer_list)
	_refresh_drawer_list()


func _toggle_drawer() -> void:
	if drawer_panel == null:
		return
	drawer_panel.visible = not drawer_panel.visible
	if drawer_panel.visible:
		_refresh_drawer_list()
		drawer_search.grab_focus.call_deferred()


func _refresh_drawer_list() -> void:
	if drawer_list == null:
		return
	for k in drawer_lin_btns:
		(drawer_lin_btns[k] as Button).button_pressed = (k == drawer_lineage_filter)
	for k2 in drawer_lit_btns:
		(drawer_lit_btns[k2] as Button).button_pressed = (k2 == drawer_light_filter)
	if btn_drawer_mod != null:
		btn_drawer_mod.set_pressed_no_signal(drawer_mod_only)
	for ch in drawer_list.get_children():
		ch.queue_free()

	var q := drawer_search.text.strip_edges().to_lower() if drawer_search != null else ""
	var kits_map: Dictionary = manifest.get("kits", {})
	for kid0 in kit_ids:
		var kid := str(kid0)
		var kd: Dictionary = kits_map.get(kid, {})
		var lin := str(kd.get("lineage", ""))
		var cult := str(kd.get("culture", ""))
		var kname := str(kd.get("name", kid))
		var mcnt := _kit_modular_count(kid)
		var prof := KitLighting.kit_profile(kid, cult)
		var def_m := str(prof["default_mode"])
		if drawer_mod_only and mcnt <= 0:
			continue
		if drawer_lineage_filter != "" and lin != drawer_lineage_filter:
			continue
		if drawer_light_filter != "" and def_m != drawer_light_filter:
			continue
		if q != "":
			var hay := ("%s %s %s %s %s %s %s" % [kid, kname, cult, lin, str(kd.get("pack", "")), def_m, "modular" if mcnt > 0 else ""]).to_lower()
			var ok_q := true
			for w in q.split(" ", false):
				if not hay.contains(w):
					ok_q = false
					break
			if not ok_q:
				continue

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var sel_mark := "● " if kid == current_kit_id else "   "
		var b_open := KratorHostUI._make_btn("%s%s — %s" % [sel_mark, kid, kname], "Load all pieces of %s into the walkable 3D Kits Inspector" % kid)
		b_open.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b_open.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if kid == current_kit_id:
			b_open.add_theme_color_override("font_color", Color(1.0, 0.92, 0.56))
		b_open.pressed.connect(func():
			drawer_panel.visible = false
			modular_showcase_mode = false
			_load_kit(kid)
		)
		row.add_child(b_open)

		if mcnt > 0:
			var b_mod := KratorHostUI._make_btn("★ %d×6 Mod" % mcnt, "Open %s directly in 6-variant Modular Showcase mode" % kid)
			b_mod.add_theme_color_override("font_color", Color(1.0, 0.90, 0.44))
			b_mod.pressed.connect(func():
				drawer_panel.visible = false
				modular_showcase_mode = true
				_load_kit(kid)
			)
			row.add_child(b_mod)

		var meta_txt := "%3d pcs · %-11s · %-11s" % [
			int(kd.get("pieceCount", 0)), lin,
			"Electrified" if def_m == "electrified" else "Flame/Lant."
		]
		var ml := KratorHostUI._tag_lbl(meta_txt)
		ml.custom_minimum_size = Vector2(205, 0)
		row.add_child(ml)
		drawer_list.add_child(row)


func _step_kit(delta: int) -> void:
	if kit_ids.is_empty():
		return
	var idx := kit_ids.find(current_kit_id)
	var nxt := posmod((0 if idx < 0 else idx) + delta, kit_ids.size())
	_load_kit(str(kit_ids[nxt]))


func _set_lighting_mode(m: String) -> void:
	lighting_mode = m
	for k in mode_btns:
		(mode_btns[k] as Button).button_pressed = (k == lighting_mode)
	_update_lighting_now()


func _cycle_lighting_mode() -> void:
	var order := [KitLighting.MODE_AUTO, KitLighting.MODE_ELECTRIFIED, KitLighting.MODE_TRADITIONAL, KitLighting.MODE_OFF]
	var i := order.find(lighting_mode)
	_set_lighting_mode(str(order[(i + 1) % order.size()]))


func _set_clock_rate(rv: float) -> void:
	clock_rate = rv
	if sky != null:
		if rv <= 0.0:
			sky.running = false
		else:
			sky.running = true
			sky.day_seconds = 86400.0 / rv


func _load_kit(kit_id: String) -> void:
	if not kit_ids.has(kit_id):
		return
	current_kit_id = kit_id
	for vi in var_btns:
		(var_btns[vi] as Button).button_pressed = (int(vi) == current_variant)

	# Sync top-bar dropdown
	if host_ui != null:
		var idx := kit_ids.find(kit_id)
		if idx >= 0 and idx < host_ui.case_opt.item_count:
			host_ui._syncing = true
			host_ui.case_opt.select(idx)
			host_ui._syncing = false

	if plaza_root != null:
		plaza_root.free()
		plaza_root = null
	placed_lots.clear()
	light_rig.clear()
	door_rig.clear()

	plaza_root = Node3D.new()
	plaza_root.name = "KitPlaza_" + kit_id.validate_node_name()
	add_child(plaza_root)

	placard_root = Node3D.new()
	placard_root.name = "Placards"
	placard_root.visible = placards_visible
	plaza_root.add_child(placard_root)

	light_rig = KitLighting.create_rig(plaza_root, "KitLights")
	door_rig = KratorKitDoors.create_rig(plaza_root, "KitDoors")
	door_rig["open_all"] = doors_open_all

	builder = KratorMultikitCity.new("res://data/kits", kit_id)
	var ok := builder.ensure_kit(kit_id)
	var kits_map: Dictionary = manifest.get("kits", {})
	var kmeta: Dictionary = kits_map.get(kit_id, {})
	var prof := KitLighting.kit_profile(kit_id, str(kmeta.get("culture", "")))
	var is_elec_default := str(prof["default_mode"]) == KitLighting.MODE_ELECTRIFIED

	# Build reverse trade lookup {piece_key -> [trades]}
	var trades_by_piece := {}
	var raw_trades: Dictionary = kmeta.get("trades", {})
	for tr in raw_trades:
		for pk in raw_trades[tr]:
			var pks := str(pk)
			if not trades_by_piece.has(pks):
				trades_by_piece[pks] = PackedStringArray()
			var arr: PackedStringArray = trades_by_piece[pks]
			if arr.size() < 3:
				arr.append(str(tr))
			trades_by_piece[pks] = arr

	var order: Array = kmeta.get("order", [])
	var pieces_dict: Dictionary = kmeta.get("pieces", {})
	var mod_keys_in_kit: Array = []
	for mk0 in order:
		var mks := str(mk0)
		var mpd: Dictionary = pieces_dict.get(mks, {})
		if _is_modular_piece(mks, mpd):
			mod_keys_in_kit.append(mks)
	var mod_cnt := mod_keys_in_kit.size()
	var active_mod_mode := modular_showcase_mode and mod_cnt > 0
	if btn_mod_showcase != null:
		btn_mod_showcase.visible = (mod_cnt > 0)
		btn_mod_showcase.set_pressed_no_signal(active_mod_mode)
		btn_mod_showcase.text = ("★ Modular Showcase (%d×6): ON" % mod_cnt) if active_mod_mode else ("★ Modular Showcase (%d×6)" % mod_cnt)
	if btn_reroll_seed != null:
		btn_reroll_seed.visible = (mod_cnt > 0)
	if btn_copy_seed != null:
		btn_copy_seed.visible = (mod_cnt > 0)
	if seed_badge_lbl != null:
		seed_badge_lbl.visible = (mod_cnt > 0)
		seed_badge_lbl.text = ("Seed: %d" % modular_seed) if modular_seed != 0 else ("Seed: default (v%d)" % current_variant)
	for vi2 in var_btns:
		var vb2: Button = var_btns[vi2]
		vb2.visible = (not active_mod_mode) and (int(vi2) < (6 if mod_cnt > 0 else 2))
		vb2.button_pressed = (int(vi2) == current_variant)

	# Sort pieces cleanly by (family, wealth, key) into walkable street rows (preserving exact All-Pieces coordinates!)
	var sorted_keys := order.duplicate()
	sorted_keys.sort_custom(func(a, b) -> bool:
		var pa: Dictionary = pieces_dict.get(str(a), {})
		var pb: Dictionary = pieces_dict.get(str(b), {})
		var fa := str(pa.get("family", "misc"))
		var fb := str(pb.get("family", "misc"))
		if fa != fb:
			return fa < fb
		var wa := float(pa.get("wealth", 0.5)) if (pa.get("wealth") is float or pa.get("wealth") is int) else 0.5
		var wb := float(pb.get("wealth", 0.5)) if (pb.get("wealth") is float or pb.get("wealth") is int) else 0.5
		if not is_equal_approx(wa, wb):
			return wa < wb
		return str(a) < str(b)
	)

	var max_piece_w := 12.0
	var total_w_sum := 0.0
	var rows: Array = []
	var street_gap := 16.0
	var lot_gap := 6.0
	var mod_missing: Array = []   # modular keys the manifest lists that the loaded pack lacks

	if active_mod_mode:
		# Dedicated Multi-Variant Modular Showcase: 1 avenue row per modular archetype showing all exported seeds (#0..#5) side by side!
		mod_keys_in_kit.sort_custom(func(a, b) -> bool:
			var pa: Dictionary = pieces_dict.get(str(a), {})
			var pb: Dictionary = pieces_dict.get(str(b), {})
			var wa := float(pa.get("wealth", 0.5)) if (pa.get("wealth") is float or pa.get("wealth") is int) else 0.5
			var wb := float(pb.get("wealth", 0.5)) if (pb.get("wealth") is float or pb.get("wealth") is int) else 0.5
			if not is_equal_approx(wa, wb):
				return wa < wb
			return str(a) < str(b)
		)
		for mk in mod_keys_in_kit:
			var mpd2: Dictionary = pieces_dict.get(str(mk), {})
			max_piece_w = maxf(max_piece_w, maxf(4.0, float(mpd2.get("w", 8.0))))
		street_gap = clampf(max_piece_w * 0.30, 14.0, 36.0)
		lot_gap = clampf(max_piece_w * 0.14, 5.5, 18.0)
		for mk2 in mod_keys_in_kit:
			var key_m := str(mk2)
			var pd_m: Dictionary = pieces_dict.get(key_m, {})
			var pw_m := maxf(4.0, float(pd_m.get("w", 8.0)))
			var pd_depth := maxf(4.0, float(pd_m.get("d", 8.0)))
			var row_items: Array = []
			var rw_m := 0.0
			var avail_vars: Array = []
			for cand_v in range(6):
				if ok and builder.protos.has("%s:%s#%d" % [kit_id, key_m, cand_v]):
					avail_vars.append(cand_v)
			if avail_vars.is_empty():
				# the manifest (tracked) lists the piece but this checkout's pack (gitignored) predates it: an empty row of
				# lots drew as an invisible kit; leave it out and say which pack to export
				mod_missing.append(key_m)
				continue
			if modular_seed != 0 and avail_vars.size() > 1:
				var rng_s := RandomNumberGenerator.new()
				rng_s.seed = int(abs(modular_seed * 2654435761 + key_m.hash()))
				for si in range(avail_vars.size() - 1, 0, -1):
					var sj := rng_s.randi_range(0, si)
					var tmp_v: Variant = avail_vars[si]
					avail_vars[si] = avail_vars[sj]
					avail_vars[sj] = tmp_v
			for cv in avail_vars:
				row_items.append({"key": key_m, "v": int(cv)})
				rw_m += pw_m + lot_gap
			rows.append({"items": row_items, "width": maxf(pw_m, rw_m - lot_gap), "max_d": pd_depth})
	else:
		# Compute adaptive row width so both village kits and 300 m arcology kits lay out cleanly
		for k0 in sorted_keys:
			var pd0: Dictionary = pieces_dict.get(str(k0), {})
			var pw := maxf(4.0, float(pd0.get("w", 8.0)))
			max_piece_w = maxf(max_piece_w, pw)
			total_w_sum += pw + 8.0
		var target_row_w := maxf(max_piece_w * 2.2, clampf(sqrt(total_w_sum * 42.0), 85.0, 900.0))
		street_gap = clampf(max_piece_w * 0.28, 14.0, 44.0)
		lot_gap = clampf(max_piece_w * 0.14, 6.0, 24.0)

		var cur_row: Array = []
		var cur_w := 0.0
		var cur_max_d := 8.0
		for k0 in sorted_keys:
			var key := str(k0)
			var pd: Dictionary = pieces_dict.get(key, {})
			var pw := maxf(4.0, float(pd.get("w", 8.0)))
			var pdepth := maxf(4.0, float(pd.get("d", 8.0)))
			if not cur_row.is_empty() and (cur_w + pw > target_row_w):
				rows.append({"items": cur_row, "width": cur_w - lot_gap, "max_d": cur_max_d})
				cur_row = []
				cur_w = 0.0
				cur_max_d = 8.0
			cur_row.append({"key": key, "v": current_variant})
			cur_w += pw + lot_gap
			cur_max_d = maxf(cur_max_d, pdepth)
		if not cur_row.is_empty():
			rows.append({"items": cur_row, "width": cur_w - lot_gap, "max_d": cur_max_d})

	var bldg_container := Node3D.new()
	bldg_container.name = "Buildings"
	bldg_container.visible = buildings_visible
	plaza_root.add_child(bldg_container)

	var z_cursor := 0.0
	var min_x := -30.0; var max_x := 30.0
	var min_z := -20.0; var max_z := 40.0
	var max_h_seen := 10.0
	var avenue_strips: Array = []

	for ri in rows.size():
		var rinfo: Dictionary = rows[ri]
		var ritems: Array = rinfo["items"]
		var rw := float(rinfo["width"])
		var rmax_d := float(rinfo["max_d"])
		var road_z := z_cursor + rmax_d + street_gap * 0.5
		var x_cursor := -rw * 0.5
		min_x = minf(min_x, x_cursor - 14.0)
		max_x = maxf(max_x, rw * 0.5 + 14.0)
		min_z = minf(min_z, z_cursor - 14.0)
		max_z = maxf(max_z, road_z + street_gap * 0.5 + 14.0)
		avenue_strips.append({"x0": -rw * 0.5 - 10.0, "x1": rw * 0.5 + 10.0, "z": road_z, "w": street_gap * 0.58})

		for it0 in ritems:
			var itd: Dictionary = it0
			var key := str(itd["key"])
			var lot_var := int(itd.get("v", current_variant))
			var lot_id := ("%s#%d" % [key, lot_var]) if active_mod_mode else key
			var pd: Dictionary = pieces_dict.get(key, {})
			var is_mod := _is_modular_piece(key, pd)
			var pw := maxf(4.0, float(pd.get("w", 8.0)))
			var pdepth := maxf(4.0, float(pd.get("d", 8.0)))
			var ph := maxf(2.5, float(pd.get("h", 6.0)))
			max_h_seen = maxf(max_h_seen, ph)

			var lot_x := x_cursor + pw * 0.5
			# Align front (+Z) of every lot neatly along the avenue sidewalk
			var lot_z := (z_cursor + rmax_d) - pdepth * 0.5
			x_cursor += pw + lot_gap
			var lot_pos := Vector3(lot_x, 0.0, lot_z)
			var lot_xf := Transform3D(Basis.IDENTITY, lot_pos)

			var pid := "%s:%s#%d" % [kit_id, key, lot_var]
			if ok and not builder.protos.has(pid):
				pid = "%s:%s#0" % [kit_id, key]

			var lot_node := Node3D.new()
			lot_node.name = ("Lot_" + lot_id).validate_node_name()
			lot_node.transform = lot_xf
			bldg_container.add_child(lot_node)

			var lmeta: Dictionary = {}
			var tri_total := 0
			var surf_info_list: Array = []

			if ok and builder.protos.has(pid):
				var P: Dictionary = builder.protos[pid]
				var pmeta: Dictionary = P.get("meta", {})
				lmeta = pmeta.get("lighting", {})
				var surfs: Array = P.get("surfaces", [])
				var col_faces := PackedVector3Array()

				for si in surfs.size():
					var surf: Dictionary = surfs[si]
					tri_total += int(surf.get("tris", 0))
					var split := KitLighting.split_indoor_surface(surf, lmeta, light_rig, is_elec_default)
					var ext_m: ArrayMesh = split["exterior_mesh"]
					var ind_m: ArrayMesh = split["indoor_mesh"]
					var non_struct := bool(surf.get("non_structural", false))
					var fam_str := str(surf.get("fam", ""))
					var lib_str := str(surf.get("lib", ""))

					if ext_m != null and ext_m.get_surface_count() > 0:
						var mi := MeshInstance3D.new()
						mi.name = "ext_%d" % si
						mi.layers = 1
						mi.mesh = ext_m
						if not non_struct:
							mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
						lot_node.add_child(mi)

					if ind_m != null and ind_m.get_surface_count() > 0:
						var imi := MeshInstance3D.new()
						imi.name = "ind_%d" % si
						imi.layers = KitLighting.INDOOR_LAYER
						imi.mesh = ind_m
						imi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
						lot_node.add_child(imi)

					surf_info_list.append({
						"surface": si,
						"tris": int(surf.get("tris", 0)),
						"fam": fam_str,
						"lib": lib_str,
						"non_structural": non_struct,
						"indoor_tris": int(split.get("indoor_tris", 0)),
					})

					var fam_low := fam_str.to_lower()
					var skip_col := non_struct or fam_low.contains("door") or fam_low.contains("water") or fam_low.contains("valance") or fam_low.contains("curtain") or fam_low.contains("rope") or fam_low.contains("pennant")
					if not skip_col:
						_append_collision_faces(col_faces, surf.get("arrays", []), lmeta)

				if col_faces.size() >= 3:
					var sb := StaticBody3D.new()
					sb.name = "Body"
					var cs := CollisionShape3D.new()
					var shape := ConcavePolygonShape3D.new()
					shape.backface_collision = true
					shape.set_faces(col_faces)
					cs.shape = shape
					sb.add_child(cs)
					lot_node.add_child(sb)

				var fnt_list: Array = lmeta.get("fountains", []) if lmeta.get("fountains") is Array else []
				if not fnt_list.is_empty():
					var fnt_node := KratorKitFountains.build_fountains_for_proto(fnt_list, 160.0)
					if fnt_node != null:
						lot_node.add_child(fnt_node)

			var bset: Dictionary = {}
			if not lmeta.is_empty() and ((lmeta.get("fixtures", []) as Array).size() > 0 or bool(lmeta.get("enclosed", false))):
				bset = KitLighting.add_building_lights(light_rig, {
					"id": lot_id,
					"kit_id": kit_id,
					"culture": str(kmeta.get("culture", "")),
					"piece_key": key,
					"transform": lot_xf,
					"lighting": lmeta,
				})

			var lot_doors: Array = []
			if not lmeta.is_empty():
				lot_doors = KratorKitDoors.add_building_doors(door_rig, {
					"id": lot_id,
					"kit_id": kit_id,
					"culture": str(kmeta.get("culture", "")),
					"piece_key": key,
					"building_name": str(pd.get("name", key)),
					"transform": lot_xf,
					"lighting": lmeta,
				}, true)

			# Compute front-door & inside walk targets
			var door_local := Vector3(0.0, float(lmeta.get("habY0", 0.0)), pdepth * 0.5 + 3.2)
			var door_portal_local := Vector3(0.0, float(lmeta.get("habY0", 0.0)) + 1.1, pdepth * 0.5)
			var portals: Array = lmeta.get("portals", [])
			for prt in portals:
				var prd: Dictionary = prt
				if str(prd.get("kind", "")) == "door" and (prd.get("pos") is Array) and (prd["pos"] as Array).size() >= 3:
					var dp: Array = prd["pos"]
					var out_dir := Vector3(float(dp[0]), 0.0, float(dp[2]))
					if prd.get("yaw") != null:
						var dyaw := float(prd["yaw"])
						out_dir = Vector3(sin(dyaw), 0.0, cos(dyaw))
					elif out_dir.length() > 0.2:
						out_dir = out_dir.normalized()
					else:
						out_dir = Vector3(0.0, 0.0, 1.0)
					door_portal_local = Vector3(float(dp[0]), maxf(0.0, float(dp[1])) + 1.15, float(dp[2]))
					door_local = Vector3(float(dp[0]), maxf(0.0, float(dp[1])), float(dp[2])) + out_dir * 3.1
					break
			var ib: Array = lmeta.get("interiorBox", [-1.0, 0.0, -1.0, 1.0, 3.0, 1.0])
			var inside_local := Vector3(
				(float(ib[0]) + float(ib[3])) * 0.5 if ib.size() >= 6 else 0.0,
				maxf(0.05, float(lmeta.get("habY0", 0.0)) + 0.05),
				(float(ib[2]) + float(ib[5])) * 0.5 if ib.size() >= 6 else 0.0
			)

			var tr_arr: PackedStringArray = trades_by_piece.get(key, PackedStringArray())
			var lot_rec := {
				"kit_id": kit_id,
				"kit_name": str(kmeta.get("name", kit_id)),
				"culture": str(kmeta.get("culture", "")),
				"lineage": str(kmeta.get("lineage", "")),
				"pack": str(kmeta.get("pack", "-")),
				"key": key,
				"lot_id": lot_id,
				"variant": lot_var,
				"is_mod": is_mod,
				"name": str(pd.get("name", key)),
				"family": str(pd.get("family", "misc")),
				"wealth": pd.get("wealth", 0.5),
				"trades": ", ".join(tr_arr) if not tr_arr.is_empty() else "—",
				"w": pw,
				"d": pdepth,
				"h": ph,
				"tris": tri_total,
				"pos": lot_pos,
				"door_world": lot_xf * door_local,
				"door_portal_world": lot_xf * door_portal_local,
				"inside_world": lot_xf * inside_local,
				"lighting": lmeta,
				"bset": bset,
				"doors": lot_doors,
				"door_count": lot_doors.size(),
				"surfaces": surf_info_list,
			}
			lot_node.set_meta("krator_piece_record", lot_rec)
			for ch in lot_node.get_children():
				if ch is StaticBody3D:
					ch.set_meta("krator_piece_record", lot_rec)
			placed_lots.append(lot_rec)

			_spawn_lot_placard(lot_rec, Vector3(lot_x - maxf(2.6, pw * 0.38), 0.0, z_cursor + rmax_d + 1.6))

		z_cursor = road_z + street_gap * 0.5

	_build_plaza_ground(min_x, max_x, min_z, max_z, avenue_strips)
	_populate_pois_and_minimap(kmeta, min_x, max_x, min_z, max_z, max_h_seen, avenue_strips)

	if kit_summary_lbl != null:
		var mode_tag := " · ★ MODULAR SHOWCASE" if active_mod_mode else ((" · ★ %d mod" % mod_cnt) if mod_cnt > 0 else "")
		if not mod_missing.is_empty():
			mode_tag += " · %d modular pieces not in this pack: python tools/kit_pack.py --export-glb %s --out godot/data/kits" % [mod_missing.size(), kit_id]
		kit_summary_lbl.text = "  [%s · %s · %d lots%s · default: %s]" % [
			str(kmeta.get("lineage", "")), str(kmeta.get("culture", "")),
			placed_lots.size(), mode_tag, str(prof["default_mode"])
		]

	# Place viewer on the main street facing the first avenue row
	if not placed_lots.is_empty():
		var first_lot: Dictionary = placed_lots[0]
		var start_p: Vector3 = first_lot["door_world"] + Vector3(0.0, 0.0, 6.0)
		_place_viewer(start_p, first_lot["pos"] + Vector3(0.0, minf(4.0, float(first_lot["h"]) * 0.4), 0.0), true)
	else:
		_place_viewer(Vector3(0.0, 0.0, 14.0), Vector3(0.0, 3.0, 0.0), true)

	_update_lighting_now()


# Carves a 1.5 m wide doorway clearance aperture around known door portals so closed door slabs never block entry
static func _append_collision_faces(out_faces: PackedVector3Array, arrays: Array, lmeta: Dictionary) -> void:
	if arrays.is_empty() or not (arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return
	var V: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var IDX: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
	var n_tri := int(IDX.size() / 3) if IDX.size() > 0 else int(V.size() / 3)
	if n_tri <= 0 or n_tri > 45000:
		return

	var doors: Array = []
	for p in (lmeta.get("portals", []) as Array):
		var pd: Dictionary = p
		if str(pd.get("kind", "")) == "door" and (pd.get("pos") is Array) and (pd["pos"] as Array).size() >= 3:
			var pa: Array = pd["pos"]
			var clear_r := maxf(0.88, float(pd.get("w", 1.3)) * 0.56)
			doors.append([Vector3(float(pa[0]), float(pa[1]), float(pa[2])), maxf(2.0, float(pd.get("h", 2.3))), clear_r])

	for ti in n_tri:
		var i0 := IDX[ti * 3] if IDX.size() > 0 else ti * 3
		var i1 := IDX[ti * 3 + 1] if IDX.size() > 0 else ti * 3 + 1
		var i2 := IDX[ti * 3 + 2] if IDX.size() > 0 else ti * 3 + 2
		var va := V[i0]; var vb := V[i1]; var vc := V[i2]
		if not doors.is_empty():
			var nrm := (vb - va).cross(vc - va)
			var nlen := nrm.length()
			if nlen > 1e-6:
				var abs_ny := absf(nrm.y / nlen)
				var tri_area := nlen * 0.5
				var mc := (va + vb + vc) * (1.0 / 3.0)
				var ty0 := minf(va.y, minf(vb.y, vc.y))
				var ty1 := maxf(va.y, maxf(vb.y, vc.y))
				# Carve vertical/sloped doorway panels & skirt lips above threshold, plus thin horizontal trim strips spanning portals (never real floor slabs!)
				var is_wall_or_lip := abs_ny < 0.68
				var is_thin_trim_bar := (abs_ny >= 0.68 and tri_area < 0.65)
				if is_wall_or_lip or is_thin_trim_bar:
					var in_door := false
					for dv in doors:
						var da: Array = dv
						var dp_v: Vector3 = da[0]
						var dh_v: float = float(da[1])
						var dr_v: float = float(da[2])
						var d_xz := Vector2(mc.x - dp_v.x, mc.z - dp_v.z).length()
						# Also check closest point on triangle XZ to portal center so wide dado/skirt bands across doors are caught
						var d_min_xz := minf(d_xz, minf(Vector2(va.x - dp_v.x, va.z - dp_v.z).length(), minf(Vector2(vb.x - dp_v.x, vb.z - dp_v.z).length(), Vector2(vc.x - dp_v.x, vc.z - dp_v.z).length())))
						if is_wall_or_lip:
							if ty1 > dp_v.y + 0.06 and ty0 < dp_v.y + dh_v - 0.04 and d_min_xz < dr_v:
								# Keep sub-threshold step risers whose top is at or below dp_v.y + 0.05
								in_door = true
								break
						elif is_thin_trim_bar:
							if mc.y > dp_v.y + 0.08 and mc.y < dp_v.y + dh_v - 0.05 and d_min_xz < dr_v * 0.92:
								in_door = true
								break
					if in_door:
						continue
		out_faces.append(va)
		out_faces.append(vb)
		out_faces.append(vc)


func _build_plaza_ground(min_x: float, max_x: float, min_z: float, max_z: float, avenues: Array) -> void:
	var pad := 160.0
	var gx0 := min_x - pad; var gx1 := max_x + pad
	var gz0 := min_z - pad; var gz1 := max_z + pad
	var gw := gx1 - gx0; var gd := gz1 - gz0
	var gcx := (gx0 + gx1) * 0.5; var gcz := (gz0 + gz1) * 0.5

	var gbody := StaticBody3D.new()
	gbody.name = "PlazaGround"
	gbody.position = Vector3(gcx, -0.25, gcz)
	var gcol := CollisionShape3D.new()
	var gbox := BoxShape3D.new()
	gbox.size = Vector3(gw, 0.5, gd)
	gcol.shape = gbox
	gbody.add_child(gcol)

	var gmi := MeshInstance3D.new()
	var gmesh := PlaneMesh.new()
	gmesh.size = Vector2(gw, gd)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.42, 0.38, 0.32)
	gmat.roughness = 0.92
	gmesh.material = gmat
	gmi.mesh = gmesh
	gmi.position = Vector3(0.0, 0.25, 0.0)
	gbody.add_child(gmi)
	gbody.set_meta("krator_ground", true)
	plaza_root.add_child(gbody)

	# Avenue roadway paving strips
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.35, 0.32, 0.27)
	rmat.roughness = 0.86
	for av in avenues:
		var ad: Dictionary = av
		var aw := float(ad["x1"]) - float(ad["x0"])
		var rmi := MeshInstance3D.new()
		var rbm := BoxMesh.new()
		rbm.size = Vector3(aw, 0.04, float(ad["w"]))
		rbm.material = rmat
		rmi.mesh = rbm
		rmi.position = Vector3((float(ad["x0"]) + float(ad["x1"])) * 0.5, 0.02, float(ad["z"]))
		plaza_root.add_child(rmi)


func _spawn_lot_placard(rec: Dictionary, pos: Vector3) -> void:
	var pnode := Node3D.new()
	pnode.position = pos
	placard_root.add_child(pnode)

	var post := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.035
	cyl.bottom_radius = 0.045
	cyl.height = 1.45
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.22, 0.19, 0.14)
	pmat.metallic = 0.5
	pmat.roughness = 0.55
	cyl.material = pmat
	post.mesh = cyl
	post.position = Vector3(0.0, 0.725, 0.0)
	pnode.add_child(post)

	var lmeta: Dictionary = rec.get("lighting", {})
	var n_fix := (lmeta.get("fixtures", []) as Array).size()
	var is_mod := bool(rec.get("is_mod", false))
	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 1.32, 0.0)
	lbl.pixel_size = 0.0032
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.modulate = Color(1.0, 0.89, 0.44) if is_mod else Color(0.96, 0.90, 0.72)
	lbl.outline_modulate = Color(0.06, 0.05, 0.04, 0.95)
	lbl.outline_size = 8
	lbl.font_size = 34
	var pfx := "★ MODULAR · " if is_mod else ""
	var ktag := str(rec.get("lot_id", rec["key"]))
	lbl.text = "%s%s [%s]\n%.0f×%.0f×%.1f m · %s · %d lights" % [
		pfx, str(rec["name"]), ktag,
		float(rec["w"]), float(rec["d"]), float(rec["h"]),
		str(rec["family"]), n_fix
	]
	pnode.add_child(lbl)


func _populate_pois_and_minimap(kmeta: Dictionary, min_x: float, max_x: float, min_z: float, max_z: float, max_h: float, avenues: Array) -> void:
	var cx := (min_x + max_x) * 0.5
	var cz := (min_z + max_z) * 0.5
	var span := maxf(40.0, maxf(max_x - min_x, max_z - min_z))

	var poi_list: Array = []
	poi_list.append({
		"label": "[Overview] %s Plaza" % str(kmeta.get("name", current_kit_id)),
		"eye": Vector3(cx + span * 0.28, maxf(18.0, span * 0.36 + max_h * 0.35), max_z + span * 0.42),
		"target": Vector3(cx, minf(12.0, max_h * 0.25), cz),
		"walk": false,
	})
	if not avenues.is_empty():
		var a0: Dictionary = avenues[0]
		var az := float(a0["z"])
		poi_list.append({
			"label": "[Street] Main Avenue Walk",
			"eye": Vector3(float(a0["x0"]) + 8.0, 1.7, az),
			"target": Vector3(float(a0["x1"]), 2.2, az - 4.0),
			"walk": true,
		})
	for rec0 in placed_lots:
		var mr: Dictionary = rec0
		if bool(mr.get("is_mod", false)):
			var mdw: Vector3 = mr["door_world"]
			poi_list.append({
				"label": "[★ Modular Row] %s — %s" % [str(mr.get("lot_id", mr["key"])), str(mr["name"])],
				"eye": mdw + Vector3(0.0, 0.0, 4.5),
				"target": (mr["pos"] as Vector3) + Vector3(0.0, minf(3.5, float(mr["h"]) * 0.4), 0.0),
				"walk": true,
			})
			break

	for rec in placed_lots:
		var r: Dictionary = rec
		var rkey := str(r.get("lot_id", r["key"]))
		var rname := str(r["name"])
		var mod_badge := "★ " if bool(r.get("is_mod", false)) else ""
		var dw: Vector3 = r["door_world"]
		var iw: Vector3 = r["inside_world"]
		var cpos: Vector3 = r["pos"]
		poi_list.append({
			"label": "[Door] %s%s — %s" % [mod_badge, rkey, rname],
			"eye": dw,
			"target": cpos + Vector3(0.0, minf(2.6, float(r["h"]) * 0.35), 0.0),
			"walk": true,
		})
		if bool((r["lighting"] as Dictionary).get("enclosed", false)):
			poi_list.append({
				"label": "[Inside] %s%s — %s" % [mod_badge, rkey, rname],
				"eye": iw,
				"target": iw + Vector3(0.4, 0.35, -2.5),
				"walk": true,
			})
	host_ui.set_custom_pois(poi_list)

	# Populate KratorMinimap
	var mm := host_ui.minimap
	if mm != null:
		mm.clear()
		mm.set_frame(min_x - 16.0, max_x + 16.0, min_z - 16.0, max_z + 16.0)
		host_ui.minimap_title.text = "KIT MAP — %s%s" % [current_kit_id.to_upper(), " (MODULAR 6×)" if modular_showcase_mode else ""]
		for av in avenues:
			var ad: Dictionary = av
			mm.add_strip(Vector2(float(ad["x0"]), float(ad["z"])), Vector2(float(ad["x1"]), float(ad["z"])), float(ad["w"]), {"tag": "road", "name": "Avenue"})
		var label_stride := maxi(1, int(ceil(float(placed_lots.size()) / 14.0)))
		for li in placed_lots.size():
			var r2: Dictionary = placed_lots[li]
			var lp: Vector3 = r2["pos"]
			var hw := float(r2["w"]) * 0.5
			var hd := float(r2["d"]) * 0.5
			var fam := str(r2["family"]).to_lower()
			var is_m2 := bool(r2.get("is_mod", false))
			var tag := "arcology" if (is_m2 or fam.contains("arcolog") or fam.contains("tower") or fam.contains("civic")) else "building"
			var lid2 := str(r2.get("lot_id", r2["key"]))
			mm.add_rect(lp.x - hw, lp.x + hw, lp.z - hd, lp.z + hd, {
				"tag": tag,
				"name": "%s (%s)" % [str(r2["name"]), lid2],
				"piece_key": lid2,
			})
			if is_m2 or li % label_stride == 0:
				mm.add_label(lp.x, lp.z, lid2, {"size": 9, "col": Color(1.0, 0.88, 0.42) if is_m2 else Color(0.95, 0.90, 0.76)})
		mm.reset_view()


func _apply_batch_shot_entry(entry: Dictionary) -> void:
	var want_kit := str(entry.get("kit", current_kit_id))
	var want_var := int(entry.get("variant", 0))
	var want_mod := bool(entry.get("modular_only", modular_showcase_mode)) if entry.has("modular_only") else modular_showcase_mode
	if entry.has("hour") and sky != null:
		sky.hour = fposmod(float(entry["hour"]), 24.0)
		sky._update()
	if entry.has("lighting"):
		_set_lighting_mode(str(entry["lighting"]))
	if entry.has("doors"):
		doors_open_all = (str(entry["doors"]).to_lower() == "open")
		if btn_doors_all != null:
			btn_doors_all.set_pressed_no_signal(doors_open_all)
			btn_doors_all.text = "Doors (O): Open All" if doors_open_all else "Doors (O): Shut"
	if host_ui != null and entry.has("hide_ui"):
		host_ui.set_chrome_visible(not bool(entry["hide_ui"]))
	if want_kit != current_kit_id or want_var != current_variant or want_mod != modular_showcase_mode:
		current_variant = want_var
		modular_showcase_mode = want_mod
		_load_kit(want_kit)
	else:
		KratorKitDoors.set_all_open(door_rig, 1.0 if doors_open_all else 0.0, true)
	_cli_cam = str(entry.get("cam", ""))
	_cli_piece = str(entry.get("piece", ""))
	_cli_view = str(entry.get("view", "")).to_lower()
	_cli_rel_eye = entry.get("rel_eye", []) if entry.get("rel_eye") is Array else []
	_cli_rel_at = entry.get("rel_at", []) if entry.get("rel_at") is Array else []
	_shot_frames = 0
	_apply_cli_initial_view_core()


func _apply_cli_initial_view() -> void:
	if _shot_batch_idx >= 0 and _shot_batch_idx < _shot_batch.size():
		_apply_batch_shot_entry(_shot_batch[_shot_batch_idx])
		return
	_apply_cli_initial_view_core()


func _apply_cli_initial_view_core() -> void:
	if doors_open_all:
		KratorKitDoors.set_all_open(door_rig, 1.0, true)
	if _cli_cam != "":
		var cp := _cli_cam.split(",", false)
		if cp.size() >= 5:
			walk_mode = false
			if avatar_rig != null:
				avatar_rig.sync_walker(0.0, false, first_person, Vector3.ZERO, yaw, false)
			else:
				walker_mesh.visible = false
			cam.global_position = Vector3(float(cp[0]), float(cp[1]), float(cp[2]))
			yaw = -deg_to_rad(float(cp[3]))
			pitch = deg_to_rad(float(cp[4]))
			cam.rotation = Vector3(pitch, yaw, 0.0)
			_update_lighting_now()
			if _cli_inspect_center and host_ui != null:
				host_ui.set_active_tool("inspect")
			return
	if _cli_piece != "":
		for rec in placed_lots:
			var r: Dictionary = rec
			if str(r.get("lot_id", "")) == _cli_piece or str(r["key"]) == _cli_piece:
				if _cli_rel_eye.size() >= 3:
					var c0: Vector3 = r["pos"]
					var eye_v := c0 + Vector3(float(_cli_rel_eye[0]), float(_cli_rel_eye[1]), float(_cli_rel_eye[2]))
					var at_v := c0 + (Vector3(float(_cli_rel_at[0]), float(_cli_rel_at[1]), float(_cli_rel_at[2])) if _cli_rel_at.size() >= 3 else Vector3(0.0, minf(3.0, float(r["h"]) * 0.35), 0.0))
					_place_viewer(eye_v, at_v, false)
					_update_lighting_now()
				elif _cli_view == "inside":
					_place_viewer(r["inside_world"], (r["inside_world"] as Vector3) + Vector3(0.3, 0.25, -3.0), false, 1.55)
				elif _cli_view == "door":
					var dp_w: Vector3 = r.get("door_portal_world", r["pos"] + Vector3(0.0, 1.4, 0.0))
					_place_viewer(r["door_world"], dp_w, true)
				else:
					_place_viewer(r["door_world"] + Vector3(2.5, 0.0, 4.5), r["pos"] + Vector3(0.0, minf(4.0, float(r["h"]) * 0.4), 0.0), true)
				if _cli_inspect_center and host_ui != null:
					host_ui.set_active_tool("inspect")
				return
	if _cli_view == "overview" and host_ui.pois.size() > 0:
		_on_poi_selected(host_ui.pois[0])
	elif _cli_view == "inside":
		# Pick a rich enclosed building with multiple interior fixtures
		var best: Dictionary = {}
		var best_score := -1.0
		for rec in placed_lots:
			var r: Dictionary = rec
			var lm: Dictionary = r["lighting"]
			if bool(lm.get("enclosed", false)):
				var sc := float((lm.get("fixtures", []) as Array).size()) * 10.0 + minf(25.0, float(r["w"]) + float(r["d"]))
				if sc > best_score:
					best_score = sc
					best = r
		if not best.is_empty():
			var iw: Vector3 = best["inside_world"]
			var cpos: Vector3 = best["pos"]
			_place_viewer(iw + Vector3(0.0, 1.55, maxf(1.2, float(best["d"]) * 0.24)), cpos + Vector3(0.0, iw.y + 1.75, 0.0), false)


func _place_viewer(pos: Vector3, look_at_pt: Vector3, use_walk: bool, exact_y := -9999.0) -> void:
	walk_mode = use_walk
	var dir := look_at_pt - (pos + Vector3(0.0, 1.65 if use_walk else 0.0, 0.0))
	if dir.length_squared() < 1e-4:
		dir = Vector3(0.0, 0.0, -1.0)
	var flat_len := Vector2(dir.x, dir.z).length()
	yaw = atan2(-dir.x, -dir.z)
	pitch = clampf(atan2(dir.y, maxf(1e-4, flat_len)), -1.42, 1.42)

	if use_walk:
		var wy := exact_y if exact_y > -9000.0 else pos.y
		walker.global_position = Vector3(pos.x, wy + 0.08, pos.z)
		walker.velocity = Vector3.ZERO
		if avatar_rig != null:
			avatar_rig.snap_yaw(yaw)
			avatar_rig.sync_walker(0.0, true, first_person, Vector3.ZERO, yaw, false)
		else:
			walker_mesh.visible = not first_person
		_sync_camera_to_walker()
	else:
		if avatar_rig != null:
			avatar_rig.sync_walker(0.0, false, first_person, Vector3.ZERO, yaw, false)
		else:
			walker_mesh.visible = false
		cam.global_position = pos
		cam.rotation = Vector3(pitch, yaw, 0.0)


func _on_poi_selected(poi: Dictionary) -> void:
	var eye: Vector3 = poi.get("eye", Vector3(0.0, 2.0, 12.0))
	var tgt: Vector3 = poi.get("target", Vector3.ZERO)
	var w := bool(poi.get("walk", false))
	_place_viewer(eye, tgt, w, eye.y if w else -9999.0)


func _set_walk_mode(on: bool) -> void:
	walk_mode = on
	if walk_mode:
		var gh := _sample_ground_y(cam.global_position)
		walker.global_position = Vector3(cam.global_position.x, (gh if is_finite(gh) else 0.0) + 0.05, cam.global_position.z)
		walker.velocity = Vector3.ZERO
		if avatar_rig != null:
			avatar_rig.snap_yaw(yaw)
			avatar_rig.sync_walker(0.0, true, first_person, Vector3.ZERO, yaw, false)
		else:
			walker_mesh.visible = not first_person
		_sync_camera_to_walker()
	else:
		if avatar_rig != null:
			avatar_rig.sync_walker(0.0, false, first_person, Vector3.ZERO, yaw, false)
		else:
			walker_mesh.visible = false


func _set_first_person(on: bool) -> void:
	first_person = on
	if avatar_rig != null:
		avatar_rig.sync_walker(0.0, walk_mode, first_person, Vector3.ZERO, yaw, false)
	else:
		walker_mesh.visible = walk_mode and not first_person
	if walk_mode:
		_sync_camera_to_walker()


func _drop_to_ground() -> void:
	var p := walker.global_position if walk_mode else cam.global_position
	var gh := _sample_ground_y(p + Vector3(0.0, 50.0, 0.0))
	var y := gh if is_finite(gh) else 0.0
	walk_mode = true
	walker.global_position = Vector3(p.x, y + 0.06, p.z)
	walker.velocity = Vector3.ZERO
	if avatar_rig != null:
		avatar_rig.snap_yaw(yaw)
		avatar_rig.sync_walker(0.0, true, first_person, Vector3.ZERO, yaw, false)
	else:
		walker_mesh.visible = not first_person
	_sync_camera_to_walker()


func _on_tool_changed(t: String) -> void:
	if t == "inspect" and last_inspect_body == "":
		host_ui.set_detail_text("OBJECT, SURFACE & LIGHT INSPECTOR", "Hover or click any building, doorway, or interior light fixture to inspect its kit record, dimensions, library surface, and lighting parameters.", false)
	elif t == "poly":
		_update_poly_readout()


func _on_pin_action(act: String) -> void:
	if act == "clear":
		has_pin = false
		pin_node.visible = false
	elif act == "fly" and has_pin:
		_place_viewer(pin_pos + Vector3(8.0, 7.5, 11.0), pin_pos + Vector3(0.0, 1.5, 0.0), false)
	elif act == "walk" and has_pin:
		_place_viewer(pin_pos, pin_pos + Vector3(0.0, 1.6, -4.0), true, pin_pos.y)


func _on_layer_toggled(lname: String, on: bool) -> void:
	if lname == "flora":
		placards_visible = on
		if placard_root != null:
			placard_root.visible = on
	elif lname == "buildings":
		buildings_visible = on
		if plaza_root != null and plaza_root.has_node("Buildings"):
			(plaza_root.get_node("Buildings") as Node3D).visible = on
		if plaza_root != null and plaza_root.has_node("KitDoors"):
			(plaza_root.get_node("KitDoors") as Node3D).visible = on


func _on_gi_toggled(on: bool) -> void:
	sdfgi_on = on
	if sky != null and sky.env != null:
		sky.env.sdfgi_enabled = on
		sky.env.sdfgi_use_occlusion = on


func _on_minimap_picked(xz: Vector2, shift_pressed: bool, rec: Dictionary) -> void:
	var pkey := str(rec.get("piece_key", ""))
	if pkey != "":
		for lot in placed_lots:
			var lr: Dictionary = lot
			if str(lr.get("lot_id", "")) == pkey or str(lr["key"]) == pkey:
				if shift_pressed:
					_place_viewer(lr["door_world"], lr["pos"] + Vector3(0.0, 2.0, 0.0), true)
				else:
					_place_viewer(lr["door_world"] + Vector3(4.0, 6.0, 8.0), lr["pos"] + Vector3(0.0, 2.5, 0.0), false)
				return
	var tgt := Vector3(xz.x, 0.0, xz.y)
	if shift_pressed:
		_place_viewer(tgt, tgt + Vector3(0.0, 1.6, -5.0), true, 0.0)
	else:
		_place_viewer(tgt + Vector3(0.0, 14.0, 16.0), tgt, false)


func _sample_ground_y(from_pt: Vector3) -> float:
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(from_pt + Vector3(0.0, 4.0, 0.0), from_pt + Vector3(0.0, -200.0, 0.0))
	q.exclude = [walker.get_rid()]
	var hit := space.intersect_ray(q)
	if not hit.is_empty():
		return float((hit["position"] as Vector3).y)
	return 0.0


func _raycast_screen(screen_pos: Vector2) -> Dictionary:
	var ro := cam.project_ray_origin(screen_pos)
	var rd := cam.project_ray_normal(screen_pos)
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(ro, ro + rd * 2500.0)
	q.exclude = [walker.get_rid()]
	var hit := space.intersect_ray(q)
	if not hit.is_empty():
		return hit
	# Fallback mathematical ground plane y = 0
	if absf(rd.y) > 1e-4:
		var t := -ro.y / rd.y
		if t > 0.0 and t < 2500.0:
			return {"position": ro + rd * t, "normal": Vector3.UP, "collider": null}
	return {}


func _inspect_at_screen(screen_pos: Vector2, lock_title := false) -> Dictionary:
	var roots: Array = [plaza_root] if plaza_root != null else []
	var ctx := {
		"exclude_rids": [walker.get_rid()] if walker != null else [],
		"placed_lots": placed_lots,
		"ground_label": "Kit Plaza (%s)" % current_kit_id,
		"ground_tags": "role:ground · kit:%s · %d pieces" % [current_kit_id, placed_lots.size()],
		"max_dist": 2500.0,
	}
	var res := KratorObjectInspector.pick(get_viewport(), cam, screen_pos, roots, ctx)
	last_inspect_title = str(res.get("title", "OBJECT INSPECTOR"))
	last_inspect_body = str(res.get("body", ""))
	if lock_title:
		_inspect_pinned = bool(res.get("hit", false))
	var suffix := " [PINNED — Esc to unlock]" if _inspect_pinned else ""
	host_ui.set_detail_text(last_inspect_title + suffix, last_inspect_body, false)
	if bool(res.get("hit", false)) and (host_ui.active_tool == "inspect" or Input.is_key_pressed(KEY_ALT)):
		host_ui.set_tooltip(str(res.get("tooltip", "")), screen_pos)
	else:
		host_ui.hide_tooltip()
	return res


func _add_poly_point(pt: Vector3) -> void:
	poly_pts.append(pt)
	_rebuild_poly_mesh()
	_update_poly_readout()


func _on_poly_action(act: String) -> void:
	if act == "undo" and not poly_pts.is_empty():
		poly_pts.pop_back()
		_rebuild_poly_mesh()
		_update_poly_readout()
	elif act == "clear":
		poly_pts.clear()
		_rebuild_poly_mesh()
		_update_poly_readout()
	elif act == "copy":
		var out := []
		for p in poly_pts:
			out.append([snappedf(p.x, 0.01), snappedf(p.z, 0.01)])
		DisplayServer.clipboard_set(JSON.stringify(out))
		host_ui.flash_copied("Copied Poly!")


func _rebuild_poly_mesh() -> void:
	for ch in poly_node.get_children():
		ch.queue_free()
	if poly_pts.is_empty():
		return
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.albedo_color = Color(0.45, 0.92, 1.0)
	var sph := SphereMesh.new()
	sph.radius = 0.14
	sph.height = 0.28
	sph.material = pmat
	for p in poly_pts:
		var m := MeshInstance3D.new()
		m.mesh = sph
		m.position = p + Vector3(0.0, 0.08, 0.0)
		poly_node.add_child(m)
	if poly_pts.size() >= 2:
		var im := ImmediateMesh.new()
		im.surface_begin(Mesh.PRIMITIVE_LINE_STRIP, pmat)
		for p in poly_pts:
			im.surface_add_vertex(p + Vector3(0.0, 0.10, 0.0))
		if poly_pts.size() >= 3:
			im.surface_add_vertex(poly_pts[0] + Vector3(0.0, 0.10, 0.0))
		im.surface_end()
		var lmi := MeshInstance3D.new()
		lmi.mesh = im
		poly_node.add_child(lmi)


func _update_poly_readout() -> void:
	if poly_pts.is_empty():
		host_ui.set_detail_text("POLYGON & DISTANCE MEASURE", "Click 3D points on buildings or ground to measure segment lengths and footprint area.", true)
		return
	var dist := 0.0
	for i in range(1, poly_pts.size()):
		dist += poly_pts[i - 1].distance_to(poly_pts[i])
	var area := 0.0
	if poly_pts.size() >= 3:
		for i in poly_pts.size():
			var a := poly_pts[i]
			var b := poly_pts[(i + 1) % poly_pts.size()]
			area += a.x * b.z - b.x * a.z
		area = absf(area) * 0.5
	var last := poly_pts[-1]
	var txt := "Points: %d   |   Path length: %.2f m   |   Closed XZ area: %.2f m²\nLast vertex: [%.2f, %.2f, %.2f]" % [
		poly_pts.size(), dist, area, last.x, last.y, last.z
	]
	host_ui.set_detail_text("POLYGON & DISTANCE MEASURE", txt, true)


func _copy_view_json() -> void:
	var p := cam.global_position
	var lk := p - cam.global_transform.basis.z * 20.0
	var doc := {
		"kit": current_kit_id,
		"hour": snappedf(sky.hour, 0.01),
		"lighting": lighting_mode,
		"eye": [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)],
		"target": [snappedf(lk.x, 0.01), snappedf(lk.y, 0.01), snappedf(lk.z, 0.01)],
	}
	DisplayServer.clipboard_set(JSON.stringify(doc))
	host_ui.flash_copied("Copied View!")


func _copy_xz_json() -> void:
	var p := pin_pos if has_pin else (walker.global_position if walk_mode else cam.global_position)
	DisplayServer.clipboard_set("[%.2f, %.2f]" % [p.x, p.z])
	host_ui.flash_copied("Copied XZ!")


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var kev := ev as InputEventKey
		match kev.keycode:
			KEY_F2:
				KratorGalleryNav.return_to_gallery(get_tree())
			KEY_H, KEY_F1:
				host_ui.set_chrome_visible(not host_ui.chrome_visible)
			KEY_B:
				_toggle_drawer()
			KEY_ESCAPE:
				if drawer_panel != null and drawer_panel.visible:
					drawer_panel.visible = false
				elif _inspect_pinned:
					_inspect_pinned = false
				elif host_ui.active_tool != "":
					host_ui.set_active_tool("")
			KEY_E:
				if walk_mode or host_ui.active_tool == "inspect":
					var v_origin := walker.global_position + Vector3(0.0, 1.4, 0.0) if walk_mode else cam.global_position
					var toggled := KratorKitDoors.toggle_nearest(door_rig, v_origin, 5.2, cam.global_position, -cam.global_transform.basis.z)
					if not toggled.is_empty() and host_ui.active_tool == "inspect":
						_inspect_at_screen(get_viewport().get_mouse_position(), false)
			KEY_O:
				doors_open_all = not doors_open_all
				if btn_doors_all != null:
					btn_doors_all.set_pressed_no_signal(doors_open_all)
					btn_doors_all.text = "Doors (O): Open All" if doors_open_all else "Doors (O): Shut"
				KratorKitDoors.set_all_open(door_rig, 1.0 if doors_open_all else 0.0, false)
			KEY_F:
				if kev.shift_pressed and has_pin:
					_on_pin_action("walk")
				else:
					_set_walk_mode(not walk_mode)
			KEY_V:
				_set_first_person(not first_person)
			KEY_G:
				if has_pin:
					_on_pin_action("fly")
				else:
					_drop_to_ground()
			KEY_C:
				host_ui.set_active_tool("" if host_ui.active_tool == "pin" else "pin")
			KEY_I:
				var nt := "" if host_ui.active_tool == "inspect" else "inspect"
				host_ui.set_active_tool(nt)
				_on_tool_changed(nt)
			KEY_P:
				var np := "" if host_ui.active_tool == "poly" else "poly"
				host_ui.set_active_tool(np)
				_on_tool_changed(np)
			KEY_Z:
				if host_ui.active_tool == "poly":
					_on_poly_action("undo")
			KEY_M:
				host_ui.toggle_minimap()
			KEY_L:
				_cycle_lighting_mode()
			KEY_BRACKETLEFT:
				sky.hour = fposmod(sky.hour - 1.0, 24.0)
				sky._update()
			KEY_BRACKETRIGHT:
				sky.hour = fposmod(sky.hour + 1.0, 24.0)
				sky._update()

	elif ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.double_click and mb.pressed:
				var dhit := _raycast_screen(mb.position)
				if not dhit.is_empty():
					pin_pos = dhit["position"]
					has_pin = true
					pin_node.position = pin_pos
					pin_node.visible = true
					if mb.shift_pressed:
						_on_pin_action("walk")
				return
			if mb.pressed:
				_press_pos = mb.position
				_dragging_look = true
			else:
				_dragging_look = false
				if mb.position.distance_to(_press_pos) < 5.0:
					if host_ui.active_tool == "pin":
						var phit := _raycast_screen(mb.position)
						if not phit.is_empty():
							pin_pos = phit["position"]
							has_pin = true
							pin_node.position = pin_pos
							pin_node.visible = true
					elif host_ui.active_tool == "poly":
						var mhit := _raycast_screen(mb.position)
						if not mhit.is_empty():
							_add_poly_point(mhit["position"])
					else:
						# Clicking an interactive door leaf toggles it open/shut in both normal and Inspect modes!
						var chit := _raycast_screen(mb.position)
						var ccol: Object = chit.get("collider", null)
						if ccol is Node and (ccol as Node).has_meta("krator_door_entry"):
							var dent: Dictionary = (ccol as Node).get_meta("krator_door_entry")
							var v_from := walker.global_position if walk_mode else cam.global_position
							KratorKitDoors.toggle_entry(dent, v_from)
							if host_ui.active_tool == "inspect":
								_inspect_at_screen(mb.position, false)
						elif host_ui.active_tool == "inspect":
							_inspect_at_screen(mb.position, true)
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			_dragging_look = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			_dragging_pan = mb.pressed
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			if walk_mode and not first_person:
				tp_dist = maxf(2.0, tp_dist - 0.7)
			elif not walk_mode:
				cam.global_position += -cam.global_transform.basis.z * (3.5 * speed_mult)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if walk_mode and not first_person:
				tp_dist = minf(18.0, tp_dist + 0.7)
			elif not walk_mode:
				cam.global_position -= -cam.global_transform.basis.z * (3.5 * speed_mult)

	elif ev is InputEventMouseMotion:
		var mm := ev as InputEventMouseMotion
		if _dragging_look:
			yaw -= mm.relative.x * 0.0032
			pitch = clampf(pitch - mm.relative.y * 0.0032, -1.46, 1.46)
		elif _dragging_pan and not walk_mode:
			var right := cam.global_transform.basis.x
			var up := cam.global_transform.basis.y
			cam.global_position += (-right * mm.relative.x + up * mm.relative.y) * (0.045 * speed_mult)
		elif (host_ui.active_tool == "inspect" and not _inspect_pinned) or Input.is_key_pressed(KEY_ALT):
			_inspect_at_screen(mm.position, false)
		elif host_ui != null:
			host_ui.hide_tooltip()


func _physics_process(dt: float) -> void:
	if get_viewport().gui_get_focus_owner() is LineEdit:
		if avatar_rig != null:
			avatar_rig.sync_walker(dt, walk_mode, first_person, Vector3.ZERO, yaw, false)
		return

	var ix := 0.0
	var iz := 0.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		iz -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		iz += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		ix -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		ix += 1.0

	var sprint := 2.2 if Input.is_key_pressed(KEY_SHIFT) else 1.0

	if walk_mode:
		var flat_basis := Basis(Vector3.UP, yaw)
		var move_dir := (flat_basis * Vector3(ix, 0.0, iz))
		if move_dir.length() > 1.0:
			move_dir = move_dir.normalized()
		var walk_spd := 6.2 * speed_mult * sprint
		walker.velocity.x = move_dir.x * walk_spd
		walker.velocity.z = move_dir.z * walk_spd

		if walker.is_on_floor():
			_coyote_time = 0.24
		else:
			_coyote_time = maxf(0.0, _coyote_time - dt)

		var want_jump := Input.is_key_pressed(KEY_SPACE)
		if walker.is_on_floor() or _coyote_time > 0.0:
			if want_jump:
				walker.velocity.y = 6.5
				_coyote_time = 0.0
			elif walker.is_on_floor():
				walker.velocity.y = -0.5
			else:
				walker.velocity.y = maxf(walker.velocity.y - 19.6 * dt, -38.0)
		else:
			walker.velocity.y = maxf(walker.velocity.y - 19.6 * dt, -38.0)

		var pre_pos := walker.global_position
		walker.rotation.y = yaw
		walker.move_and_slide()

		# Kinematic test_move stair/threshold step-up (climbs steps & thresholds up to 0.62 m smoothly without jumping!)
		var horiz_want := Vector2(move_dir.x, move_dir.z) * (walk_spd * dt)
		var horiz_got := Vector2(walker.global_position.x - pre_pos.x, walker.global_position.z - pre_pos.z)
		if move_dir.length_squared() > 0.02 and walker.velocity.y <= 0.6 and horiz_want.length() > 0.004 and horiz_got.length() < horiz_want.length() * 0.72:
			var mdir := Vector3(move_dir.x, 0.0, move_dir.z).normalized()
			var base_xf := Transform3D(walker.global_transform.basis, pre_pos)
			for step_try in [0.26, 0.44, 0.62]:
				var sh_try := float(step_try)
				if walker.test_move(base_xf, Vector3(0.0, sh_try, 0.0)):
					continue
				var up_xf := base_xf.translated(Vector3(0.0, sh_try, 0.0))
				var fwd_vec := mdir * maxf(horiz_want.length() * 1.15, 0.16)
				if walker.test_move(up_xf, fwd_vec):
					continue
				var over_xf := up_xf.translated(fwd_vec)
				var col_down := KinematicCollision3D.new()
				var hit_down := walker.test_move(over_xf, Vector3(0.0, -(sh_try + 0.14), 0.0), col_down)
				if hit_down and col_down.get_normal().y > 0.58:
					var land_pos := over_xf.origin + col_down.get_travel() + Vector3(0.0, 0.015, 0.0)
					if land_pos.y >= pre_pos.y - 0.05 and land_pos.y <= pre_pos.y + 0.64:
						walker.global_position = land_pos
						walker.velocity.y = -0.5
						break

		# Anti-wedge escape: if player is holding movement or Space and wedged in tight geometry, smoothly unwedge!
		var moved_3d := walker.global_position.distance_to(_last_walker_pos)
		if (move_dir.length_squared() > 0.05 or want_jump) and moved_3d < 0.018:
			_stuck_time += dt
			if want_jump and _stuck_time > 0.06:
				var push_away := Vector3.ZERO
				for ci in range(walker.get_slide_collision_count()):
					var sc := walker.get_slide_collision(ci)
					if sc != null:
						push_away += sc.get_normal()
				if push_away.length_squared() > 0.01:
					push_away = push_away.normalized() * 0.28
				walker.global_position += Vector3(0.0, 0.52, 0.0) + Vector3(push_away.x, 0.0, push_away.z)
				walker.velocity.y = 6.2
				_stuck_time = 0.0
			elif _stuck_time > 0.32:
				var escape_n := Vector3.ZERO
				for ci2 in range(walker.get_slide_collision_count()):
					var sc2 := walker.get_slide_collision(ci2)
					if sc2 != null:
						escape_n += sc2.get_normal()
				var horiz_esc := Vector3(escape_n.x, 0.0, escape_n.z)
				if horiz_esc.length_squared() > 0.01:
					horiz_esc = horiz_esc.normalized() * 0.22
				else:
					horiz_esc = -Vector3(move_dir.x, 0.0, move_dir.z).normalized() * 0.22
				walker.global_position += Vector3(horiz_esc.x, 0.36, horiz_esc.z)
				walker.velocity.y = 2.4
				_stuck_time = 0.0
		else:
			_stuck_time = 0.0
		_last_walker_pos = walker.global_position
		if avatar_rig != null:
			avatar_rig.sync_walker(dt, true, first_person, Vector3(walker.velocity.x, 0.0, walker.velocity.z), yaw, sprint > 1.5)

		_sync_camera_to_walker()
	else:
		if avatar_rig != null:
			avatar_rig.sync_walker(dt, false, first_person, Vector3.ZERO, yaw, false)
		var iy := 0.0
		if Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_SPACE):
			iy += 1.0
		if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_CTRL):
			iy -= 1.0
		cam.rotation = Vector3(pitch, yaw, 0.0)
		var f_basis := cam.global_transform.basis
		var vel := (f_basis.x * ix + f_basis.z * iz + Vector3.UP * iy)
		if vel.length() > 1.0:
			vel = vel.normalized()
		cam.global_position += vel * (22.0 * speed_mult * sprint * dt)


func _sync_camera_to_walker() -> void:
	var head := walker.global_position + Vector3(0.0, 1.64, 0.0)
	if first_person:
		cam.global_position = head
		cam.rotation = Vector3(pitch, yaw, 0.0)
	else:
		var rot_b := Basis.from_euler(Vector3(pitch, yaw, 0.0))
		cam.global_position = head + rot_b.z * tp_dist
		cam.rotation = Vector3(pitch, yaw, 0.0)


func _update_lighting_now() -> Dictionary:
	var sun_alt := 0.45
	if sky != null and sky.state != null and sky.state.has("sunDir"):
		var sdir: Vector3 = sky.state["sunDir"]
		sun_alt = asin(clampf(sdir.y, -1.0, 1.0))
	return KitLighting.update_rig(light_rig, cam.global_position, sun_alt, lighting_mode, _elapsed)


func _process(dt: float) -> void:
	_elapsed += dt
	KratorKitDoors.tick(door_rig, dt)
	var lstats := _update_lighting_now()
	if _cli_inspect_center and host_ui != null and get_viewport() != null:
		var c_scr := get_viewport().get_visible_rect().size * 0.5
		_inspect_at_screen(c_scr, false)

	# Sync HostUI state, telemetry & minimap
	if host_ui != null:
		host_ui._syncing = true
		host_ui.title_lbl.text = "KITS INSPECTOR — %s" % current_kit_id.to_upper()
		host_ui.btn_walk.button_pressed = walk_mode
		host_ui.btn_walk.text = "Walk (F)" if walk_mode else "Free Fly (F)"
		host_ui.btn_fp.disabled = not walk_mode
		host_ui.btn_fp.button_pressed = first_person
		host_ui.btn_fp.text = "1st Person (V)" if first_person else "3rd Person (V)"
		host_ui.btn_gi.button_pressed = sdfgi_on
		host_ui.btn_fly_pin.disabled = not has_pin
		host_ui.btn_walk_pin.disabled = not has_pin
		host_ui.btn_clr_pin.disabled = not has_pin
		var hr := fposmod(sky.hour, 24.0)
		if not host_ui.hour_slider.has_focus():
			host_ui.hour_slider.value = hr
		host_ui.clock_lbl.text = "%02d:%02d" % [int(hr), int(fmod(hr * 60.0, 60.0))]
		host_ui._select_rate_btn(clock_rate)
		host_ui._syncing = false

		var eff_m := KitLighting.resolve_mode(current_kit_id, lighting_mode)
		var total_d := (door_rig.get("doors", []) as Array).size()
		var open_d := KratorKitDoors.count_open(door_rig)
		var extra := "Kit:    %s (%d pcs) | Lights: %s (%d bldgs, %d lamps) | Doors: %d/%d open" % [
			current_kit_id, placed_lots.size(), eff_m,
			int(lstats.get("active_buildings", 0)), int(lstats.get("active_artificial_lights", 0)),
			open_d, total_d
		]
		var pin_v: Variant = pin_pos if has_pin else null
		host_ui.coords_lbl.text = KratorHostUI.format_standalone_coords(cam, 0.0, pin_v, extra)

		if host_ui.minimap != null:
			var vpos := walker.global_position if walk_mode else cam.global_position
			var f := -cam.global_transform.basis.z
			host_ui.minimap.has_viewer = true
			host_ui.minimap.viewer_xz = Vector2(vpos.x, vpos.z)
			host_ui.minimap.viewer_dir = Vector2(f.x, f.z).normalized() if Vector2(f.x, f.z).length() > 1e-3 else Vector2(0.0, -1.0)
			host_ui.minimap.has_pin = has_pin
			host_ui.minimap.pin_xz = Vector2(pin_pos.x, pin_pos.z)
			host_ui.minimap.queue_redraw()

	if _shot_batch_idx >= 0 and _shot_batch_idx < _shot_batch.size():
		_shot_frames += 1
		var cur_entry: Dictionary = _shot_batch[_shot_batch_idx]
		var wait_f := int(cur_entry.get("frames", 10))
		if _shot_frames >= wait_f:
			var out_p := str(cur_entry.get("out", ""))
			if out_p != "":
				var b_img := get_viewport().get_texture().get_image()
				if b_img != null:
					var abs_bp := ProjectSettings.globalize_path(out_p) if out_p.begins_with("res://") else out_p
					DirAccess.make_dir_recursive_absolute(abs_bp.get_base_dir())
					b_img.save_png(abs_bp)
					print("WROTE_SHOT " + abs_bp)
			_shot_batch_idx += 1
			if _shot_batch_idx < _shot_batch.size():
				_apply_batch_shot_entry(_shot_batch[_shot_batch_idx])
			else:
				get_tree().quit(0)
	elif _shot_path != "":
		_shot_frames += 1
		if _shot_frames >= 14:
			var img := get_viewport().get_texture().get_image()
			if img != null:
				var abs_p := ProjectSettings.globalize_path(_shot_path) if _shot_path.begins_with("res://") else _shot_path
				DirAccess.make_dir_recursive_absolute(abs_p.get_base_dir())
				img.save_png(abs_p)
				print("WROTE_SHOT " + abs_p)
			_shot_path = ""
			get_tree().quit(0)


func _active_seed_string() -> String:
	if modular_showcase_mode:
		return "%s:showcase (seed=%d)" % [current_kit_id, modular_seed]
	var near_key := ""
	if walker != null and not placed_lots.is_empty():
		var best_d := 1e9
		for lt: Variant in placed_lots:
			if lt is Dictionary:
				var p: Vector3 = (lt as Dictionary).get("pos", Vector3.ZERO)
				var d := walker.global_position.distance_to(p)
				if d < best_d:
					best_d = d
					near_key = str((lt as Dictionary).get("key", ""))
	if near_key != "":
		return "%s:%s#v%d (seed=%d)" % [current_kit_id, near_key, current_variant, modular_seed]
	return "%s#v%d (seed=%d)" % [current_kit_id, current_variant, modular_seed]


func _reroll_modular_seed() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var next_seed := rng.randi_range(10000, 99999)
	if next_seed == modular_seed:
		next_seed = 10000 + ((next_seed + 7919) % 90000)
	modular_seed = next_seed
	if not modular_showcase_mode:
		var next_v := modular_seed % 6
		if next_v == current_variant:
			next_v = (current_variant + 1) % 6
		current_variant = next_v
	_load_kit(current_kit_id)


func _copy_modular_seed() -> void:
	var txt := _active_seed_string()
	DisplayServer.clipboard_set(txt)
	if btn_copy_seed != null:
		btn_copy_seed.text = "Copied!"
	if seed_badge_lbl != null:
		seed_badge_lbl.text = "Copied seed: " + txt
	get_tree().create_timer(1.8).timeout.connect(func():
		if is_instance_valid(btn_copy_seed):
			btn_copy_seed.text = "Copy Seed"
		if is_instance_valid(seed_badge_lbl):
			seed_badge_lbl.text = ("Seed: %d" % modular_seed) if modular_seed != 0 else ("Seed: default (v%d)" % current_variant)
	)
