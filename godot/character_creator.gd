# Standalone Krator Character Creator (`res://character_creator.tscn`):
# Studio-lit 3D turntable customizer for human Adventurer & Caravaneer presets across the 17 Verified
# Human Cultures, persisted to `user://character_presets.json` via `KratorPlayerAvatar`, selectable on
# the Main Gallery & Demo Hub, playable in 3rd-person across exploration worlds, and ready for 1v1 duels
# in the Kenshi+ Sparring Test Mode (`res://character_lab.tscn`).
extends Node3D

const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KGame := preload("res://krator/kgame.gd")
const KOrigins := preload("res://krator/korigins.gd")
const OriginPicker := preload("res://krator/origin_picker.gd")
const PANEL_BG := Color(0.088, 0.076, 0.056, 0.95)
const CARD_BG := Color(0.118, 0.102, 0.076, 0.96)
const BORDER := Color(0.46, 0.33, 0.21, 0.90)
const BRASS := Color(0.92, 0.80, 0.50)
const INK := Color(0.95, 0.91, 0.83)
const MUTED := Color(0.72, 0.65, 0.52)
const ACTIVE_GOLD := Color(1.0, 0.88, 0.44)

const NATURAL_SKIN_SWATCHES := [
	"#f4dccb", "#f0d5be", "#e3bfa5", "#d8b08c", "#c69670",
	"#b07a52", "#9c6d4c", "#80583a", "#64432c", "#4e2e1c",
]
const NATURAL_HAIR_SWATCHES := [
	"#0f0c0b", "#1c1612", "#2f2218", "#4d3320", "#6e472b",
	"#8e4f2a", "#a87b3e", "#d4b475", "#76726e", "#c8c4be",
]
const NATURAL_EYE_SWATCHES := [
	"#24160e", "#3b2414", "#5a3a22", "#7a5a2a", "#4a5e3a",
	"#4a7c59", "#3b6e8c", "#4e6a80", "#6a7a86", "#524a58",
]

# Studio 3D nodes
var cam: Camera3D = null
var turntable_root: Node3D = null
var figure_pivot: Node3D = null
var fig: KCharFigure = null
var portrait_fill_light: OmniLight3D = null

# Camera & turntable state
var _yaw: float = 0.20
var _pitch: float = -0.07
var _dist: float = 2.82
var _want_dist: float = 2.82
var _target := Vector3(0.0, 0.95, 0.0)
var _want_target := Vector3(0.0, 0.95, 0.0)
var _face_framing: bool = false
var _turntable_spin: bool = false
var _dragging_orbit: bool = false
var _current_pose_clip: String = "a_pose"

# Data & state
var cultures: Array[Dictionary] = []
var idle_clips: Array[Dictionary] = []
var current_preset: Dictionary = {}
var _unsaved_changes: bool = false
var _dirty_apply: bool = false
var _syncing_ui: bool = false
var _hair_items: Array[Dictionary] = []
var _beard_items: Array[Dictionary] = []

# CLI options
var _cli_preset_id: String = ""
var _cli_culture: String = ""
var _cli_gender: String = ""
var _cli_pose: String = ""
var _cli_idle_clip: String = ""
var _cli_face_cam: bool = false
var _cli_no_headgear: bool = false
var _cli_open_presets: bool = false
var _cli_tab: int = -1
var _cli_outfit: Dictionary = {}
## New Game (krator/kgame.gd): opened by the home screen's New Game (KGame.creating) or --new-game; the Pick Origin
## panel (krator/origin_picker.gd) over the creator, and Begin. --origin=<id> chooses one at the start (a shot)
var new_game_mode := false
var origin_id := ""
var origin_picker: Control = null
var _cli_origin := ""
var begin_opens := true       # Begin opens the game's place (a test turns it off)
var _shot_path: String = ""
var _shot_frames: int = 0

# UI references
var ui_layer: CanvasLayer = null
var top_bar: PanelContainer = null
var left_panel: PanelContainer = null
var right_panel: PanelContainer = null
var preset_screen_modal: PanelContainer = null
var _preset_modal_grid: GridContainer = null
var _preset_tab_grid: GridContainer = null
var _preset_filter_mode: String = "all" # "all" | "pc" | "custom"
var _preset_search_query: String = ""
var _preset_filter_btns: Dictionary = {}
var _preset_modal_filter_btns: Dictionary = {}
var _preset_search_edit: LineEdit = null
var _preset_modal_search_edit: LineEdit = null
var _active_thumb_rect: TextureRect = null
var _active_card_name_lbl: Label = null
var _active_card_sub_lbl: Label = null
var _preset_card_count: int = 0

var _preset_opt: OptionButton = null
var _preset_ids_in_opt: Array[String] = []
var _active_badge_btn: Button = null
var _save_btn: Button = null

var _name_edit: LineEdit = null
var _btn_male: Button = null
var _btn_female: Button = null
var _culture_opt: OptionButton = null
var _outfit_badge_lbl: Label = null
var _spar_badge_lbl: Label = null
var _culture_lore_lbl: Label = null
var _headgear_chk: CheckBox = null
var _idle_opt: OptionButton = null
var _pose_btns: Dictionary = {}
var _cam_body_btn: Button = null
var _cam_face_btn: Button = null
var _spin_btn: Button = null
var _status_lbl: Label = null
var _status_timer: float = 0.0

# Right panel tabs & dynamic controls
var _active_tab: int = 0
var _tab_btns: Array[Button] = []
var _tab_pages: Array[Control] = []
var _morph_sliders: Dictionary = {}     # morph_id -> {slider: HSlider, val_lbl: Label}
var _ancestry_sliders: Dictionary = {}  # race_id -> {slider: HSlider, val_lbl: Label}

var _skin_swatches_flow: HFlowContainer = null
var _skin_picker: ColorPickerButton = null
var _hair_opt: OptionButton = null
var _hair_cover_hint: Label = null
var _outfit_opts: Dictionary = {}          # slot -> OptionButton (the Outfit tab); each item's metadata is a piece id, "" or "-"
var _headgear_btn: Button = null           # the top bar's head & face gear switch (G): on every screen
var _hair_swatches_flow: HFlowContainer = null
var _hair_picker: ColorPickerButton = null
var _beard_section: VBoxContainer = null
var _beard_opt: OptionButton = null
var _beard_prev_btn: Button = null
var _beard_next_btn: Button = null
var _beard_note_lbl: Label = null
var _eye_swatches_flow: HFlowContainer = null
var _eye_picker: ColorPickerButton = null


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	cultures = PlayerAvatar.get_allowed_cultures()
	idle_clips = PlayerAvatar.get_allowed_idle_clips()
	_parse_cli_args()
	if _cli_pose != "":
		_current_pose_clip = _cli_pose
	_build_3d_studio()
	_build_ui()

	# Load initial preset (from pending_entry, CLI, or active preset store)
	var init_id := _cli_preset_id
	if init_id == "" and KratorGalleryNav.pending_entry.has("user_preset_id"):
		init_id = String(KratorGalleryNav.pending_entry.get("user_preset_id", ""))
	if init_id != "":
		var found := PlayerAvatar.get_preset_by_id(init_id)
		if not found.is_empty():
			current_preset = found
	if current_preset.is_empty():
		current_preset = PlayerAvatar.get_active_preset()

	if _cli_culture != "" and PlayerAvatar.is_allowed_culture(_cli_culture):
		current_preset["culture"] = _cli_culture
	if _cli_gender in ["male", "female"]:
		current_preset["gender"] = _cli_gender
	if _cli_idle_clip != "" and PlayerAvatar.is_allowed_idle_clip(_cli_idle_clip):
		current_preset["idle_clip"] = _cli_idle_clip
	if _cli_no_headgear:
		current_preset["show_headgear"] = false
	if not _cli_outfit.is_empty():
		current_preset["outfit"] = _cli_outfit.duplicate()
	current_preset = PlayerAvatar.sanitize_preset(current_preset)

	_rebuild_figure_and_controls(true)
	_refresh_preset_dropdown()
	if _cli_open_presets or bool(KratorGalleryNav.pending_entry.get("open_presets", false)):
		toggle_preset_screen(true)
	if _cli_tab >= 0:
		_select_tab(_cli_tab)
	if _cli_face_cam:
		_set_camera_framing(true, true)
	else:
		_set_camera_framing(false, true)
	_set_status("Ready in A-Pose — pick a Recruitable PC or custom preset, sculpt appearance, & Save Preset.")
	if KGame.creating:
		new_game_mode = true
		KGame.creating = false
	if new_game_mode:
		_start_new_game()


## New Game: a fresh character drafted (the saved ones kept), the origin picker opened over it
func _start_new_game() -> void:
	_on_new_preset()
	origin_picker = OriginPicker.new()
	origin_picker.name = "OriginPickerLayer"
	ui_layer.add_child(origin_picker)
	origin_picker.call("setup", str(current_preset.get("gender", "male")))
	origin_picker.connect("origin_chosen", _on_origin_chosen)
	origin_picker.connect("begin_pressed", begin_game)
	if _cli_origin != "":
		origin_picker.call("show_origin", _cli_origin)
		origin_picker.call("choose", _cli_origin)
	_set_status("New Game: pick an origin, make your look, then Begin.")


func _on_origin_chosen(id: String) -> void:
	origin_id = id
	_mark_modified()
	_rebuild_figure_and_controls(false)
	_refresh_active_identity_card()
	_set_status("Origin: %s. Make your look, then Begin." % str(KOrigins.get_origin(id).get("name", id)))


## Begin: the character in the origin's clothes and stats, saved as a game (user://saves), and its place opened
func begin_game() -> Dictionary:
	if origin_id == "":
		_set_status("Pick an origin first.")
		return {}
	if _name_edit != null and _name_edit.text.strip_edges() != "":
		current_preset["name"] = _name_edit.text.strip_edges()
	var rec := KGame.new_game(current_preset, origin_id)
	if rec.is_empty() or not KGame.write(rec):
		_set_status("The game could not be saved.")
		return {}
	if begin_opens and get_tree() != null:
		KGame.begin(get_tree(), rec)
	return rec


func _parse_cli_args() -> void:
	var all_args := OS.get_cmdline_args() + OS.get_cmdline_user_args()
	for raw in all_args:
		var a := String(raw).strip_edges()
		if a.begins_with("--shot="):
			_shot_path = a.trim_prefix("--shot=").strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")
		elif a.begins_with("--preset-id="):
			_cli_preset_id = a.trim_prefix("--preset-id=").strip_edges().trim_prefix("\"").trim_suffix("\"")
		elif a.begins_with("--culture="):
			_cli_culture = a.trim_prefix("--culture=").strip_edges().to_lower()
		elif a.begins_with("--gender="):
			_cli_gender = a.trim_prefix("--gender=").strip_edges().to_lower()
		elif a.begins_with("--pose="):
			_cli_pose = a.trim_prefix("--pose=").strip_edges().to_lower()
		elif a.begins_with("--idle-clip="):
			_cli_idle_clip = a.trim_prefix("--idle-clip=").strip_edges().to_lower()
		elif a == "--face-cam":
			_cli_face_cam = true
		elif a == "--no-headgear":
			_cli_no_headgear = true
		elif a == "--new-game":
			new_game_mode = true
		elif a.begins_with("--origin="):
			_cli_origin = a.trim_prefix("--origin=").strip_edges()
		elif a == "--open-presets":
			_cli_open_presets = true
		elif a.begins_with("--tab="):
			_cli_tab = int(a.trim_prefix("--tab="))
		elif a.begins_with("--outfit="):
			# slot:id,slot:id (a shot of a character dressed from the Outfit tab)
			for pair in a.trim_prefix("--outfit=").split(","):
				if pair.contains(":"):
					_cli_outfit[pair.get_slice(":", 0)] = pair.get_slice(":", 1)


# ---------------------------------------------------------------------------
# 3D Studio Turntable & 3-Point Portrait Lighting
# ---------------------------------------------------------------------------

func _build_3d_studio() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.11, 0.13, 0.19)
	psm.sky_horizon_color = Color(0.32, 0.27, 0.22)
	psm.ground_horizon_color = Color(0.18, 0.15, 0.12)
	psm.ground_bottom_color = Color(0.08, 0.07, 0.06)
	sky.sky_material = psm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.88
	if RenderingServer.get_current_rendering_method() != "gl_compatibility":
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		env.tonemap_agx_contrast = 1.14
		if DisplayServer.get_name() != "headless":
			env.ssao_enabled = true
			env.ssao_radius = 0.65
			env.ssao_intensity = 1.05
	else:
		env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	add_child(we)

	# Warm golden key light
	var key := DirectionalLight3D.new()
	key.name = "StudioKeyLight"
	key.rotation_degrees = Vector3(-34.0, 32.0, 0.0)
	key.light_color = Color(1.0, 0.95, 0.87)
	key.light_energy = 1.72
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 18.0
	add_child(key)

	# Cool cerulean rim light for crisp hair & shoulder silhouette separation
	var rim := DirectionalLight3D.new()
	rim.name = "StudioRimLight"
	rim.rotation_degrees = Vector3(-20.0, -148.0, 0.0)
	rim.light_color = Color(0.72, 0.85, 1.0)
	rim.light_energy = 0.78
	add_child(rim)

	# Warm lower studio bounce
	var bounce := OmniLight3D.new()
	bounce.name = "StudioBounceFill"
	bounce.position = Vector3(-1.4, 1.25, 2.2)
	bounce.light_color = Color(1.0, 0.88, 0.72)
	bounce.light_energy = 0.55
	bounce.omni_range = 7.5
	add_child(bounce)

	# Gentle portrait catchlight near face height
	portrait_fill_light = OmniLight3D.new()
	portrait_fill_light.name = "PortraitCatchLight"
	portrait_fill_light.position = Vector3(0.55, 1.68, 1.65)
	portrait_fill_light.light_color = Color(1.0, 0.96, 0.90)
	portrait_fill_light.light_energy = 0.36
	portrait_fill_light.omni_range = 4.2
	add_child(portrait_fill_light)

	# Studio floor backdrop plane
	var studio_floor := MeshInstance3D.new()
	var fplane := CylinderMesh.new()
	fplane.top_radius = 9.0
	fplane.bottom_radius = 9.0
	fplane.height = 0.04
	fplane.radial_segments = 64
	var m_floor := StandardMaterial3D.new()
	m_floor.albedo_color = Color(0.13, 0.115, 0.098)
	m_floor.roughness = 0.90
	fplane.material = m_floor
	studio_floor.mesh = fplane
	studio_floor.position = Vector3(0.0, -0.14, 0.0)
	add_child(studio_floor)

	# Sculpted stone & brass turntable plinth (top surface strictly at y = 0.0)
	turntable_root = Node3D.new()
	turntable_root.name = "TurntablePlinth"
	add_child(turntable_root)

	var m_basalt := StandardMaterial3D.new()
	m_basalt.albedo_color = Color(0.21, 0.19, 0.17)
	m_basalt.roughness = 0.82

	var m_stage := StandardMaterial3D.new()
	m_stage.albedo_color = Color(0.30, 0.26, 0.21)
	m_stage.roughness = 0.72

	var m_brass := StandardMaterial3D.new()
	m_brass.albedo_color = Color(0.80, 0.62, 0.28)
	m_brass.metallic = 0.76
	m_brass.roughness = 0.30

	var lower_step := MeshInstance3D.new()
	var c_low := CylinderMesh.new()
	c_low.top_radius = 1.26
	c_low.bottom_radius = 1.34
	c_low.height = 0.08
	c_low.radial_segments = 64
	c_low.material = m_basalt
	lower_step.mesh = c_low
	lower_step.position = Vector3(0.0, -0.08, 0.0)
	turntable_root.add_child(lower_step)

	var upper_disc := MeshInstance3D.new()
	var c_top := CylinderMesh.new()
	c_top.top_radius = 1.06
	c_top.bottom_radius = 1.10
	c_top.height = 0.04
	c_top.radial_segments = 64
	c_top.material = m_stage
	upper_disc.mesh = c_top
	upper_disc.position = Vector3(0.0, -0.02, 0.0)
	turntable_root.add_child(upper_disc)

	for r_spec in [[1.065, 0.018, -0.004], [0.78, 0.009, 0.001], [1.265, 0.014, -0.042]]:
		var ring_mi := MeshInstance3D.new()
		var torus := TorusMesh.new()
		var rad := float(r_spec[0])
		var hw := float(r_spec[1])
		torus.inner_radius = rad - hw
		torus.outer_radius = rad + hw
		torus.rings = 64
		torus.ring_segments = 14
		torus.material = m_brass
		ring_mi.mesh = torus
		ring_mi.position = Vector3(0.0, float(r_spec[2]), 0.0)
		turntable_root.add_child(ring_mi)

	# Subtle cardinal compass ticks on the brass rim so Slow Spin rotation is visually tangible
	for ki in 8:
		var ang := float(ki) * TAU / 8.0
		var tick := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.028, 0.008, 0.09)
		bm.material = m_brass
		tick.mesh = bm
		tick.position = Vector3(sin(ang) * 0.92, 0.002, cos(ang) * 0.92)
		tick.rotation.y = ang
		turntable_root.add_child(tick)

	# Warm atelier braziers flanking the back of the studio
	var m_ember := StandardMaterial3D.new()
	m_ember.albedo_color = Color(1.0, 0.56, 0.18)
	m_ember.emission_enabled = true
	m_ember.emission = Color(1.0, 0.48, 0.12)
	m_ember.emission_energy_multiplier = 2.2
	for sx in [-1.95, 1.95]:
		var ped := MeshInstance3D.new()
		var pc := CylinderMesh.new()
		pc.top_radius = 0.16
		pc.bottom_radius = 0.22
		pc.height = 0.86
		pc.material = m_basalt
		ped.mesh = pc
		ped.position = Vector3(float(sx), 0.31, -1.85)
		add_child(ped)

		var bowl := MeshInstance3D.new()
		var bc := CylinderMesh.new()
		bc.top_radius = 0.24
		bc.bottom_radius = 0.14
		bc.height = 0.12
		bc.material = m_brass
		bowl.mesh = bc
		bowl.position = Vector3(float(sx), 0.78, -1.85)
		add_child(bowl)

		var emb := MeshInstance3D.new()
		var es := SphereMesh.new()
		es.radius = 0.13
		es.height = 0.14
		es.material = m_ember
		emb.mesh = es
		emb.position = Vector3(float(sx), 0.84, -1.85)
		add_child(emb)

		var fl := OmniLight3D.new()
		fl.position = Vector3(float(sx), 1.12, -1.85)
		fl.light_color = Color(1.0, 0.64, 0.28)
		fl.light_energy = 0.65
		fl.omni_range = 4.8
		add_child(fl)

	figure_pivot = Node3D.new()
	figure_pivot.name = "FigurePivot"
	turntable_root.add_child(figure_pivot)

	cam = Camera3D.new()
	cam.name = "CreatorCamera"
	cam.fov = 38.0
	cam.near = 0.08
	cam.far = 60.0
	cam.current = true
	add_child(cam)
	_apply_camera_transform()


func _head_focus_point() -> Vector3:
	if fig != null and is_instance_valid(fig) and fig.skeleton != null and fig._head >= 0 and fig._head < fig.skeleton.get_bone_count():
		var hp := fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig._head).origin
		return Vector3(hp.x, clampf(hp.y + 0.02, 1.25, 1.95), hp.z)
	var h_m := float((current_preset.get("morph", {}) as Dictionary).get("height", 0.0))
	return Vector3(0.0, 1.56 + h_m * 0.10, 0.0)


func _body_focus_point() -> Vector3:
	var h_m := float((current_preset.get("morph", {}) as Dictionary).get("height", 0.0))
	return Vector3(0.0, 0.93 + h_m * 0.06, 0.0)


func _set_camera_framing(face_close_up: bool, instant: bool = false) -> void:
	_face_framing = face_close_up
	if face_close_up:
		_want_target = _head_focus_point()
		_want_dist = 0.94
		_pitch = -0.04
		var t_rot := turntable_root.rotation.y if turntable_root != null else 0.0
		var active_idle := String(current_preset.get("idle_clip", "idle"))
		var pose_yaw := 0.08 if _current_pose_clip == "a_pose" else (0.58 if (_current_pose_clip == "idle" and active_idle == "idle") else 0.14)
		_yaw = wrapf(t_rot + pose_yaw, -PI, PI)
	else:
		_want_target = _body_focus_point()
		_want_dist = 2.82
		_pitch = -0.07
		if instant:
			_yaw = 0.14 if _current_pose_clip == "a_pose" else 0.20
	if instant:
		_target = _want_target
		_dist = _want_dist
		_apply_camera_transform()
	if _cam_body_btn != null and _cam_face_btn != null:
		_cam_body_btn.set_pressed_no_signal(not face_close_up)
		_cam_face_btn.set_pressed_no_signal(face_close_up)


func _apply_camera_transform() -> void:
	if cam == null:
		return
	var off := Vector3(sin(_yaw) * cos(_pitch), -sin(_pitch), cos(_yaw) * cos(_pitch)) * _dist
	cam.look_at_from_position(_target + off, _target, Vector3.UP)


# ---------------------------------------------------------------------------
# UI Styling & Construction
# ---------------------------------------------------------------------------

static func _sb(bg: Color, border: Color, radius := 6, px := 10, py := 8) -> StyleBoxFlat:
	return KratorHostUI._box_style(bg, border, radius, px, py)


static func _make_accent_btn(txt: String, tip: String, bg: Color, border: Color, fg: Color, toggle := false) -> Button:
	var b := KratorHostUI._make_btn(txt, tip, toggle)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_stylebox_override("normal", _sb(bg, border, 5, 10, 5))
	b.add_theme_stylebox_override("hover", _sb(bg.lightened(0.14), border.lightened(0.18), 5, 10, 5))
	b.add_theme_stylebox_override("pressed", _sb(bg.lightened(0.24), ACTIVE_GOLD, 5, 10, 5))
	return b


static func _section_hdr(txt: String) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", BRASS)
	return l


func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 10
	add_child(ui_layer)

	# ===================== 1. TOP BAR =====================
	top_bar = PanelContainer.new()
	top_bar.anchor_left = 0.0
	top_bar.anchor_right = 1.0
	top_bar.anchor_top = 0.0
	top_bar.anchor_bottom = 0.0
	top_bar.offset_left = 12.0
	top_bar.offset_right = -12.0
	top_bar.offset_top = 10.0
	top_bar.offset_bottom = 58.0
	top_bar.add_theme_stylebox_override("panel", _sb(PANEL_BG, BORDER, 6, 12, 7))
	ui_layer.add_child(top_bar)

	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 8)
	top_bar.add_child(top_h)

	var btn_gal := _make_accent_btn(
		"<< Gallery (F2)",
		"Return to the Krator Worlds Gallery (F2)",
		Color(0.26, 0.18, 0.08, 0.96),
		Color(0.76, 0.56, 0.24, 0.95),
		Color(1.0, 0.88, 0.56)
	)
	btn_gal.pressed.connect(func(): KratorGalleryNav.return_to_gallery(get_tree()))
	top_h.add_child(btn_gal)
	_headgear_btn = KratorHostUI._make_btn("Head & Face Gear (G)", "Show or hide what is worn on the head and over the face (G)", true)
	_headgear_btn.focus_mode = Control.FOCUS_NONE
	_headgear_btn.toggled.connect(func(on: bool):
		if _syncing_ui:
			return
		_set_headgear(on))
	top_h.add_child(_headgear_btn)

	var ttl := Label.new()
	ttl.text = "KRATOR CHARACTER CREATOR"
	ttl.add_theme_font_size_override("font_size", 14)
	ttl.add_theme_color_override("font_color", BRASS)
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl.clip_text = true
	top_h.add_child(ttl)

	top_h.add_child(KratorHostUI._tag_lbl("Preset:"))

	_preset_opt = OptionButton.new()
	_preset_opt.custom_minimum_size = Vector2(205.0, 0.0)
	_preset_opt.tooltip_text = "Load any Recruitable PC or saved character preset"
	KratorHostUI._style_btn(_preset_opt)
	_preset_opt.item_selected.connect(_on_preset_selected)
	top_h.add_child(_preset_opt)

	var btn_preset_grid := _make_accent_btn(
		"Preset Screen (P)",
		"Open the full Character Preset Screen showing medium-size thumbnails and character names (P)",
		Color(0.24, 0.18, 0.08, 0.98),
		Color(0.86, 0.68, 0.28, 0.96),
		Color(1.0, 0.92, 0.60)
	)
	btn_preset_grid.pressed.connect(func(): toggle_preset_screen())
	top_h.add_child(btn_preset_grid)

	var btn_new := KratorHostUI._make_btn("New", "Start a fresh character preset draft")
	btn_new.pressed.connect(_on_new_preset)
	top_h.add_child(btn_new)

	_save_btn = _make_accent_btn(
		"Save Preset",
		"Save changes to this preset and activate it as your 3rd-person avatar (Ctrl+S)",
		Color(0.14, 0.25, 0.12, 0.98),
		Color(0.50, 0.82, 0.36, 0.96),
		Color(0.88, 1.0, 0.74)
	)
	_save_btn.pressed.connect(_on_save_preset)
	top_h.add_child(_save_btn)

	var btn_save_as := KratorHostUI._make_btn("Save As New", "Save current appearance as a brand-new preset slot")
	btn_save_as.pressed.connect(_on_save_as_new)
	top_h.add_child(btn_save_as)

	var btn_del := KratorHostUI._make_btn("Delete", "Delete the currently loaded preset")
	btn_del.add_theme_color_override("font_color", Color(1.0, 0.72, 0.64))
	btn_del.pressed.connect(_on_delete_preset)
	top_h.add_child(btn_del)

	_active_badge_btn = _make_accent_btn(
		"★ Active Scene Avatar",
		"Save and mark this character as your active 3rd-person exploration avatar across all Krator worlds",
		Color(0.28, 0.20, 0.07, 0.98),
		Color(0.92, 0.74, 0.28, 0.98),
		ACTIVE_GOLD
	)
	_active_badge_btn.pressed.connect(_on_set_active_avatar)
	top_h.add_child(_active_badge_btn)

	var btn_spar := _make_accent_btn(
		"Spar in Arena  →",
		"Save & activate this character, then enter the Kenshi+ Sparring Ring as Fighter A!",
		Color(0.32, 0.12, 0.09, 0.98),
		Color(0.92, 0.44, 0.32, 0.98),
		Color(1.0, 0.86, 0.76)
	)
	btn_spar.pressed.connect(_on_spar_in_arena)
	top_h.add_child(btn_spar)

	# ===================== 2. LEFT PANEL — IDENTITY, CULTURE & POSE =====================
	left_panel = PanelContainer.new()
	left_panel.anchor_left = 0.0
	left_panel.anchor_right = 0.0
	left_panel.anchor_top = 0.0
	left_panel.anchor_bottom = 1.0
	left_panel.offset_left = 12.0
	left_panel.offset_right = 372.0
	left_panel.offset_top = 68.0
	left_panel.offset_bottom = -12.0
	left_panel.add_theme_stylebox_override("panel", _sb(PANEL_BG, BORDER, 6, 12, 10))
	ui_layer.add_child(left_panel)

	var left_scroll := ScrollContainer.new()
	left_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel.add_child(left_scroll)

	var lv := VBoxContainer.new()
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lv.add_theme_constant_override("separation", 8)
	left_scroll.add_child(lv)

	lv.add_child(_section_hdr("ACTIVE PRESET & IDENTITY"))

	# Medium-size active character thumbnail + name card
	var active_card := PanelContainer.new()
	active_card.add_theme_stylebox_override("panel", _sb(CARD_BG, Color(0.72, 0.54, 0.24, 0.92), 6, 8, 8))
	lv.add_child(active_card)
	var ac_row := HBoxContainer.new()
	ac_row.add_theme_constant_override("separation", 10)
	active_card.add_child(ac_row)
	var thumb_frame := PanelContainer.new()
	thumb_frame.add_theme_stylebox_override("panel", _sb(Color(0.06, 0.055, 0.05, 0.98), Color(0.84, 0.66, 0.28, 0.95), 5, 2, 2))
	ac_row.add_child(thumb_frame)
	_active_thumb_rect = TextureRect.new()
	_active_thumb_rect.custom_minimum_size = Vector2(104.0, 128.0)
	_active_thumb_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_active_thumb_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	thumb_frame.add_child(_active_thumb_rect)
	var ac_info := VBoxContainer.new()
	ac_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ac_info.alignment = BoxContainer.ALIGNMENT_CENTER
	ac_info.add_theme_constant_override("separation", 5)
	ac_row.add_child(ac_info)
	_active_card_name_lbl = Label.new()
	_active_card_name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_active_card_name_lbl.add_theme_font_size_override("font_size", 15)
	_active_card_name_lbl.add_theme_color_override("font_color", ACTIVE_GOLD)
	ac_info.add_child(_active_card_name_lbl)
	_active_card_sub_lbl = Label.new()
	_active_card_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_active_card_sub_lbl.add_theme_font_size_override("font_size", 11)
	_active_card_sub_lbl.add_theme_color_override("font_color", INK)
	ac_info.add_child(_active_card_sub_lbl)
	var btn_open_pgrid := KratorHostUI._make_btn("Browse All Presets (P) →", "Open the full Character Preset Screen with medium-size thumbnails and names")
	btn_open_pgrid.add_theme_color_override("font_color", Color(1.0, 0.90, 0.56))
	btn_open_pgrid.pressed.connect(func(): toggle_preset_screen(true))
	ac_info.add_child(btn_open_pgrid)

	# Name row
	var r_name := HBoxContainer.new()
	r_name.add_theme_constant_override("separation", 6)
	lv.add_child(r_name)
	var name_lbl := KratorHostUI._tag_lbl("Name:")
	name_lbl.custom_minimum_size = Vector2(54.0, 0.0)
	r_name.add_child(name_lbl)
	_name_edit = LineEdit.new()
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_edit.placeholder_text = "Adventurer name…"
	_name_edit.text_changed.connect(func(txt: String):
		if _syncing_ui:
			return
		current_preset["name"] = txt.strip_edges() if txt.strip_edges() != "" else "Wayfarer"
		_mark_modified()
	)
	r_name.add_child(_name_edit)
	var btn_dice := KratorHostUI._make_btn("🎲 Name", "Roll an authentic cultural name for this culture & gender")
	btn_dice.pressed.connect(_on_roll_cultural_name)
	r_name.add_child(btn_dice)

	# Gender row (Male / Female strictly — mpfb_giant banned)
	var r_gen := HBoxContainer.new()
	r_gen.add_theme_constant_override("separation", 6)
	lv.add_child(r_gen)
	var gen_lbl := KratorHostUI._tag_lbl("Body:")
	gen_lbl.custom_minimum_size = Vector2(54.0, 0.0)
	r_gen.add_child(gen_lbl)
	_btn_male = KratorHostUI._make_btn("Male", "Human Male physique (mpfb_male)", true)
	_btn_male.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_male.pressed.connect(func(): _set_gender("male"))
	r_gen.add_child(_btn_male)
	_btn_female = KratorHostUI._make_btn("Female", "Human Female physique (mpfb_female)", true)
	_btn_female.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_female.pressed.connect(func(): _set_gender("female"))
	r_gen.add_child(_btn_female)

	# Culture selector row (17 Verified Human Cultures ONLY)
	lv.add_child(_section_hdr("HUMAN CULTURE (%d VERIFIED PEOPLES)" % maxi(18, cultures.size())))
	var r_cult := HBoxContainer.new()
	r_cult.add_theme_constant_override("separation", 4)
	lv.add_child(r_cult)
	var b_cp := KratorHostUI._make_btn("<", "Previous culture")
	b_cp.pressed.connect(func(): _step_culture(-1))
	r_cult.add_child(b_cp)

	_culture_opt = OptionButton.new()
	_culture_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_culture_opt.clip_text = true
	KratorHostUI._style_btn(_culture_opt)
	for c in cultures:
		_culture_opt.add_item(String(c["label"]))
	_culture_opt.item_selected.connect(func(idx: int):
		if _syncing_ui or idx < 0 or idx >= cultures.size():
			return
		_set_culture(String(cultures[idx]["id"]), true)
	)
	r_cult.add_child(_culture_opt)

	var b_cn := KratorHostUI._make_btn(">", "Next culture")
	b_cn.pressed.connect(func(): _step_culture(1))
	r_cult.add_child(b_cn)

	# Culture & Starter Outfit Card
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _sb(CARD_BG, Color(0.56, 0.42, 0.24, 0.88), 6, 10, 8))
	lv.add_child(card)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 5)
	card.add_child(cv)

	_outfit_badge_lbl = Label.new()
	_outfit_badge_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_outfit_badge_lbl.add_theme_font_size_override("font_size", 12)
	_outfit_badge_lbl.add_theme_color_override("font_color", ACTIVE_GOLD)
	cv.add_child(_outfit_badge_lbl)

	_spar_badge_lbl = Label.new()
	_spar_badge_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_spar_badge_lbl.add_theme_font_size_override("font_size", 11)
	_spar_badge_lbl.add_theme_color_override("font_color", Color(0.76, 0.90, 0.98))
	cv.add_child(_spar_badge_lbl)

	_culture_lore_lbl = Label.new()
	_culture_lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_culture_lore_lbl.add_theme_font_size_override("font_size", 11)
	_culture_lore_lbl.add_theme_color_override("font_color", Color(0.84, 0.80, 0.72))
	_culture_lore_lbl.max_lines_visible = 5
	cv.add_child(_culture_lore_lbl)

	_headgear_chk = CheckBox.new()
	_headgear_chk.text = "Show Cultural Headgear (Hat / Turban / Hood)"
	_headgear_chk.focus_mode = Control.FOCUS_NONE
	_headgear_chk.add_theme_font_size_override("font_size", 12)
	_headgear_chk.add_theme_color_override("font_color", INK)
	_headgear_chk.toggled.connect(func(on: bool):
		if _syncing_ui:
			return
		_set_headgear(on)
	)
	cv.add_child(_headgear_chk)

	# Randomize & Reset Row
	var r_rand := HBoxContainer.new()
	r_rand.add_theme_constant_override("separation", 6)
	lv.add_child(r_rand)
	var btn_rand := _make_accent_btn(
		"Randomize Appearance (R)",
		"Roll a randomized cultural face, physique, hair, beard & skin tone (R)",
		Color(0.22, 0.17, 0.09, 0.96),
		Color(0.72, 0.54, 0.24, 0.92),
		Color(1.0, 0.90, 0.58)
	)
	btn_rand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_rand.pressed.connect(_randomize_appearance)
	r_rand.add_child(btn_rand)

	var btn_rst := KratorHostUI._make_btn("Reset Sliders", "Zero all body & facial morph sliders to neutral")
	btn_rst.pressed.connect(_reset_all_sliders)
	r_rand.add_child(btn_rst)

	# Default Idle & Studio Pose Controls
	lv.add_child(HSeparator.new())
	lv.add_child(_section_hdr("DEFAULT IDLE & STUDIO POSE"))

	var r_idle := HBoxContainer.new()
	r_idle.add_theme_constant_override("separation", 4)
	lv.add_child(r_idle)
	var idle_lbl := KratorHostUI._tag_lbl("Idle:")
	idle_lbl.custom_minimum_size = Vector2(36.0, 0.0)
	idle_lbl.tooltip_text = "Saved per-character Default Idle played in 3rd-person worlds"
	r_idle.add_child(idle_lbl)

	var b_ip := KratorHostUI._make_btn("<", "Previous Default Idle ([)")
	b_ip.pressed.connect(func(): _step_idle_clip(-1))
	r_idle.add_child(b_ip)

	_idle_opt = OptionButton.new()
	_idle_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_idle_opt.clip_text = true
	_idle_opt.tooltip_text = "Choose this character's saved Default Idle animation (auto-previews on change; press A to return to A-Pose)"
	KratorHostUI._style_btn(_idle_opt)
	for i_ic in idle_clips.size():
		var ic: Dictionary = idle_clips[i_ic]
		_idle_opt.add_item("%d. %s" % [i_ic + 1, String(ic["label"])])
	_idle_opt.item_selected.connect(_on_idle_clip_selected)
	r_idle.add_child(_idle_opt)

	var b_in := KratorHostUI._make_btn(">", "Next Default Idle (])")
	b_in.pressed.connect(func(): _step_idle_clip(1))
	r_idle.add_child(b_in)

	var r_pose := HBoxContainer.new()
	r_pose.add_theme_constant_override("separation", 4)
	lv.add_child(r_pose)
	for p_pair in [["a_pose", "A-Pose"], ["idle", "Idle"], ["walk", "Walk"], ["run", "Run"], ["unarmed_guard", "Guard"]]:
		var ckey := String(p_pair[0])
		var clbl := String(p_pair[1])
		var pb := KratorHostUI._make_btn(clbl, "Preview %s on turntable" % clbl, true)
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.button_pressed = (ckey == _current_pose_clip)
		pb.pressed.connect(func(): _set_preview_pose(ckey))
		_pose_btns[ckey] = pb
		r_pose.add_child(pb)

	var r_cam := HBoxContainer.new()
	r_cam.add_theme_constant_override("separation", 5)
	lv.add_child(r_cam)
	_cam_body_btn = KratorHostUI._make_btn("Frame Body (1)", "Frame full standing adventurer & outfit (1)", true)
	_cam_body_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cam_body_btn.button_pressed = true
	_cam_body_btn.pressed.connect(func(): _set_camera_framing(false, false))
	r_cam.add_child(_cam_body_btn)

	_cam_face_btn = KratorHostUI._make_btn("Frame Face (2)", "Zoom in to portrait close-up for facial sculpting (2)", true)
	_cam_face_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cam_face_btn.pressed.connect(func(): _set_camera_framing(true, false))
	r_cam.add_child(_cam_face_btn)

	_spin_btn = KratorHostUI._make_btn("Slow Spin", "Toggle slow 360° turntable rotation", true)
	_spin_btn.toggled.connect(func(on: bool): _turntable_spin = on)
	r_cam.add_child(_spin_btn)

	lv.add_child(KratorHostUI._tag_lbl("Orbit: Drag  ·  Zoom: Wheel  ·  [ / ] Cycle Idle  ·  A A-Pose"))

	_status_lbl = Label.new()
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 11)
	_status_lbl.add_theme_color_override("font_color", Color(0.78, 0.94, 0.72))
	lv.add_child(_status_lbl)

	# ===================== 3. RIGHT PANEL — PRESET ROSTER & APPEARANCE CUSTOMIZER =====================
	right_panel = PanelContainer.new()
	right_panel.anchor_left = 1.0
	right_panel.anchor_right = 1.0
	right_panel.anchor_top = 0.0
	right_panel.anchor_bottom = 1.0
	right_panel.offset_left = -438.0
	right_panel.offset_right = -12.0
	right_panel.offset_top = 68.0
	right_panel.offset_bottom = -12.0
	right_panel.add_theme_stylebox_override("panel", _sb(PANEL_BG, BORDER, 6, 12, 10))
	ui_layer.add_child(right_panel)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 8)
	right_panel.add_child(rv)

	# Tab selector bar (Tab 0 = Character Presets w/ medium-size thumbnails & names!)
	var tab_bar := HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 4)
	rv.add_child(tab_bar)
	var tab_titles := ["Presets", "Body", "Face", "Hair & Colors", "Outfit"]
	for ti in tab_titles.size():
		var idx_t: int = ti
		var tb := KratorHostUI._make_btn(tab_titles[ti], "Open %s tab" % tab_titles[ti], true)
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.button_pressed = (ti == 0)
		tb.pressed.connect(func(): _select_tab(idx_t))
		_tab_btns.append(tb)
		tab_bar.add_child(tb)

	rv.add_child(HSeparator.new())

	# --- TAB 0: Character Preset Cards (Medium-Size Thumbnail + Name) ---
	var page_presets := VBoxContainer.new()
	page_presets.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_presets.add_theme_constant_override("separation", 6)
	rv.add_child(page_presets)
	_tab_pages.append(page_presets)

	var pf_row := HBoxContainer.new()
	pf_row.add_theme_constant_override("separation", 4)
	page_presets.add_child(pf_row)
	for fpair in [["all", "All"], ["pc", "Recruitable PCs"], ["custom", "Custom"]]:
		var fkey := String(fpair[0])
		var flbl := String(fpair[1])
		var fb := KratorHostUI._make_btn(flbl, "Filter presets: %s" % flbl, true)
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fb.button_pressed = (fkey == "all")
		fb.pressed.connect(func(): _set_preset_filter(fkey))
		_preset_filter_btns[fkey] = fb
		pf_row.add_child(fb)

	var ps_row := HBoxContainer.new()
	ps_row.add_theme_constant_override("separation", 4)
	page_presets.add_child(ps_row)
	_preset_search_edit = LineEdit.new()
	_preset_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_search_edit.placeholder_text = "Filter character name or culture…"
	_preset_search_edit.clear_button_enabled = true
	_preset_search_edit.text_changed.connect(func(q: String): _set_preset_search(q, true))
	ps_row.add_child(_preset_search_edit)
	var b_expand_modal := KratorHostUI._make_btn("Full Grid (P)", "Open full-screen Character Preset Screen")
	b_expand_modal.pressed.connect(func(): toggle_preset_screen(true))
	ps_row.add_child(b_expand_modal)

	var p_scroll := ScrollContainer.new()
	p_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page_presets.add_child(p_scroll)

	_preset_tab_grid = GridContainer.new()
	_preset_tab_grid.columns = 2
	_preset_tab_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_tab_grid.add_theme_constant_override("h_separation", 8)
	_preset_tab_grid.add_theme_constant_override("v_separation", 8)
	p_scroll.add_child(_preset_tab_grid)

	var kit_m := PlayerAvatar.get_kit_dict("mpfb_male")
	var all_morphs: Array = kit_m.get("morph", {}).get("morphs", [])

	# --- TAB 1: Body & Ancestry ---
	var page_body := ScrollContainer.new()
	page_body.visible = false
	page_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_body.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rv.add_child(page_body)
	_tab_pages.append(page_body)

	var vb_body := VBoxContainer.new()
	vb_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb_body.add_theme_constant_override("separation", 7)
	page_body.add_child(vb_body)

	vb_body.add_child(_section_hdr("BODY PROPORTIONS (-1.00 .. +1.00)"))
	for m_v in all_morphs:
		var md: Dictionary = m_v
		var mid := String(md.get("id", ""))
		if String(md.get("group", "")) == "Body" and not PlayerAvatar.BANNED_MORPH_IDS.has(mid):
			_add_morph_slider_row(vb_body, mid, String(md.get("label", mid)))

	vb_body.add_child(HSeparator.new())
	vb_body.add_child(_section_hdr("ANCESTRY BLEND (0.00 .. 1.00)"))
	for anc_pair in [["african", "African"], ["asian", "East / High-Pass Asian"], ["caucasian", "West / Highland Caucasian"]]:
		_add_ancestry_slider_row(vb_body, String(anc_pair[0]), String(anc_pair[1]))

	# --- TAB 1: Facial Features ---
	var page_face := ScrollContainer.new()
	page_face.visible = false
	page_face.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_face.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rv.add_child(page_face)
	_tab_pages.append(page_face)

	var vb_face := VBoxContainer.new()
	vb_face.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb_face.add_theme_constant_override("separation", 6)
	page_face.add_child(vb_face)

	var face_tip := HBoxContainer.new()
	vb_face.add_child(face_tip)
	var ft_lbl := KratorHostUI._tag_lbl("Sculpt human facial structure:")
	ft_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	face_tip.add_child(ft_lbl)
	var b_zoom_face := KratorHostUI._make_btn("Zoom to Face", "Switch camera to close-up portrait framing")
	b_zoom_face.pressed.connect(func(): _set_camera_framing(true, false))
	face_tip.add_child(b_zoom_face)

	vb_face.add_child(_section_hdr("SPEECH & EXPRESSION PREVIEW"))
	var say_edit := LineEdit.new()
	say_edit.name = "CreatorSayLine"
	say_edit.text = "Welcome, traveler! Mind the mist by the harbour, and share a warm cup of chai."
	say_edit.placeholder_text = "Type a line for your character to speak..."
	say_edit.text_submitted.connect(func(txt: String):
		_set_camera_framing(true, false)
		if fig != null and is_instance_valid(fig):
			fig.talking = false
			fig.say(txt))
	vb_face.add_child(say_edit)
	var expr_row := HBoxContainer.new()
	expr_row.add_theme_constant_override("separation", 4)
	vb_face.add_child(expr_row)
	var b_say := KratorHostUI._make_btn("Say Line", "Speak the text line above with timed vowels, m/b/p closures & pauses")
	b_say.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_say.pressed.connect(func():
		_set_camera_framing(true, false)
		if fig != null and is_instance_valid(fig):
			fig.talking = false
			fig.expr_live = {}
			fig.say(say_edit.text))
	expr_row.add_child(b_say)
	var b_tloop := KratorHostUI._make_btn("Talk Loop", "Continuous conversational syllables & blinks")
	b_tloop.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_tloop.pressed.connect(func():
		_set_camera_framing(true, false)
		if fig != null and is_instance_valid(fig):
			fig.stop_say()
			fig.expr_live = {}
			fig.talking = true)
	expr_row.add_child(b_tloop)
	var b_tsmile := KratorHostUI._make_btn("Talk Smiling", "Speak the line while smiling")
	b_tsmile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_tsmile.pressed.connect(func():
		_set_camera_framing(true, false)
		if fig != null and is_instance_valid(fig):
			fig.talking = false
			fig.expr_live = {"grin": 0.5}
			fig.say(say_edit.text))
	expr_row.add_child(b_tsmile)
	var b_blink := KratorHostUI._make_btn("Blink", "Trigger an eye blink")
	b_blink.pressed.connect(func():
		if fig != null and is_instance_valid(fig):
			fig.blink())
	expr_row.add_child(b_blink)
	var b_tstop := KratorHostUI._make_btn("Stop", "Stop talking and reset live expression")
	b_tstop.pressed.connect(func():
		if fig != null and is_instance_valid(fig):
			fig.stop_say()
			fig.talking = false
			fig.expr_live = {})
	expr_row.add_child(b_tstop)

	var face_groups := [
		["NOSE", ["nose-"]],
		["MOUTH & LIPS", ["mouth-"]],
		["EYES & BROWS", ["eye-", "eyebrows-"]],
		["CHIN, JAW & CHEEKS", ["chin-", "cheek-"]],
		["FOREHEAD, HEAD, EARS & NECK", ["forehead-", "head-", "ear-", "measure-"]],
	]
	for fg_spec in face_groups:
		var g_title := String(fg_spec[0])
		var prefixes: Array = fg_spec[1]
		vb_face.add_child(_section_hdr(g_title))
		for m_v2 in all_morphs:
			var md2: Dictionary = m_v2
			var mid2 := String(md2.get("id", ""))
			if String(md2.get("group", "")) != "Face" or PlayerAvatar.BANNED_MORPH_IDS.has(mid2):
				continue
			var matched := false
			for pfx in prefixes:
				if mid2.begins_with(String(pfx)):
					matched = true
					break
			if matched:
				_add_morph_slider_row(vb_face, mid2, String(md2.get("label", mid2)))

	# --- TAB 2: Skin, Hair, Beard & Eyes ---
	var page_colors := ScrollContainer.new()
	page_colors.visible = false
	page_colors.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_colors.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rv.add_child(page_colors)
	_tab_pages.append(page_colors)

	var vb_col := VBoxContainer.new()
	vb_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb_col.add_theme_constant_override("separation", 8)
	page_colors.add_child(vb_col)

	# Skin Tone
	var r_skin_hdr := HBoxContainer.new()
	vb_col.add_child(r_skin_hdr)
	var sh_lbl := _section_hdr("SKIN TONE")
	sh_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_skin_hdr.add_child(sh_lbl)
	r_skin_hdr.add_child(KratorHostUI._tag_lbl("Fine:"))
	_skin_picker = ColorPickerButton.new()
	_skin_picker.edit_alpha = false
	_skin_picker.custom_minimum_size = Vector2(52.0, 24.0)
	_skin_picker.color_changed.connect(func(c: Color):
		if _syncing_ui:
			return
		current_preset["skin"] = "#" + c.to_html(false)
		_mark_modified()
		_queue_apply()
	)
	r_skin_hdr.add_child(_skin_picker)

	_skin_swatches_flow = HFlowContainer.new()
	_skin_swatches_flow.add_theme_constant_override("h_separation", 5)
	_skin_swatches_flow.add_theme_constant_override("v_separation", 5)
	vb_col.add_child(_skin_swatches_flow)

	vb_col.add_child(HSeparator.new())

	# Hair Style
	vb_col.add_child(_section_hdr("HAIR STYLE"))
	var r_hair := HBoxContainer.new()
	r_hair.add_theme_constant_override("separation", 4)
	vb_col.add_child(r_hair)
	var b_hp := KratorHostUI._make_btn("< Prev", "Previous hairstyle")
	b_hp.pressed.connect(func(): _step_hair(-1))
	r_hair.add_child(b_hp)
	_hair_opt = OptionButton.new()
	_hair_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hair_opt.clip_text = true
	KratorHostUI._style_btn(_hair_opt)
	_hair_opt.item_selected.connect(_on_hair_selected)
	r_hair.add_child(_hair_opt)
	var b_hn := KratorHostUI._make_btn("Next >", "Next hairstyle")
	b_hn.pressed.connect(func(): _step_hair(1))
	r_hair.add_child(b_hn)

	_hair_cover_hint = Label.new()
	_hair_cover_hint.visible = false
	_hair_cover_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hair_cover_hint.add_theme_font_size_override("font_size", 11)
	_hair_cover_hint.add_theme_color_override("font_color", Color(0.96, 0.78, 0.44))
	vb_col.add_child(_hair_cover_hint)

	# Hair Color
	var r_hc_hdr := HBoxContainer.new()
	vb_col.add_child(r_hc_hdr)
	var hch_lbl := _section_hdr("HAIR & BEARD COLOR")
	hch_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_hc_hdr.add_child(hch_lbl)
	r_hc_hdr.add_child(KratorHostUI._tag_lbl("Fine:"))
	_hair_picker = ColorPickerButton.new()
	_hair_picker.edit_alpha = false
	_hair_picker.custom_minimum_size = Vector2(52.0, 24.0)
	_hair_picker.color_changed.connect(func(c: Color):
		if _syncing_ui:
			return
		current_preset["hair_color"] = "#" + c.to_html(false)
		_mark_modified()
		_queue_apply()
	)
	r_hc_hdr.add_child(_hair_picker)

	_hair_swatches_flow = HFlowContainer.new()
	_hair_swatches_flow.add_theme_constant_override("h_separation", 5)
	_hair_swatches_flow.add_theme_constant_override("v_separation", 5)
	vb_col.add_child(_hair_swatches_flow)

	vb_col.add_child(HSeparator.new())

	# Beard Style (Male enabled; Female disabled/clean-shaven)
	_beard_section = VBoxContainer.new()
	_beard_section.add_theme_constant_override("separation", 5)
	vb_col.add_child(_beard_section)
	_beard_section.add_child(_section_hdr("BEARD & MOUSTACHE"))
	var r_beard := HBoxContainer.new()
	r_beard.add_theme_constant_override("separation", 4)
	_beard_section.add_child(r_beard)
	_beard_prev_btn = KratorHostUI._make_btn("< Prev", "Previous beard style")
	_beard_prev_btn.pressed.connect(func(): _step_beard(-1))
	r_beard.add_child(_beard_prev_btn)
	_beard_opt = OptionButton.new()
	_beard_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_beard_opt.clip_text = true
	KratorHostUI._style_btn(_beard_opt)
	_beard_opt.item_selected.connect(_on_beard_selected)
	r_beard.add_child(_beard_opt)
	_beard_next_btn = KratorHostUI._make_btn("Next >", "Next beard style")
	_beard_next_btn.pressed.connect(func(): _step_beard(1))
	r_beard.add_child(_beard_next_btn)

	_beard_note_lbl = KratorHostUI._tag_lbl("")
	_beard_section.add_child(_beard_note_lbl)

	vb_col.add_child(HSeparator.new())

	# Eye Color
	var r_eye_hdr := HBoxContainer.new()
	vb_col.add_child(r_eye_hdr)
	var eh_lbl := _section_hdr("EYE COLOR")
	eh_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_eye_hdr.add_child(eh_lbl)
	r_eye_hdr.add_child(KratorHostUI._tag_lbl("Fine:"))
	_eye_picker = ColorPickerButton.new()
	_eye_picker.edit_alpha = false
	_eye_picker.custom_minimum_size = Vector2(52.0, 24.0)
	_eye_picker.color_changed.connect(func(c: Color):
		if _syncing_ui:
			return
		current_preset["eye_color"] = "#" + c.to_html(false)
		_mark_modified()
		_queue_apply()
	)
	r_eye_hdr.add_child(_eye_picker)

	_eye_swatches_flow = HFlowContainer.new()
	_eye_swatches_flow.add_theme_constant_override("h_separation", 5)
	_eye_swatches_flow.add_theme_constant_override("v_separation", 5)
	vb_col.add_child(_eye_swatches_flow)

	# --- TAB 4: Outfit, slot by slot (the people's own, another people's, or a piece in no outfit) ---
	var page_outfit := ScrollContainer.new()
	page_outfit.visible = false
	page_outfit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_outfit.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rv.add_child(page_outfit)
	_tab_pages.append(page_outfit)
	var vb_out := VBoxContainer.new()
	vb_out.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb_out.add_theme_constant_override("separation", 8)
	page_outfit.add_child(vb_out)
	vb_out.add_child(_section_hdr("OUTFIT, SLOT BY SLOT"))
	var out_note := Label.new()
	out_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	out_note.add_theme_font_size_override("font_size", 11)
	out_note.add_theme_color_override("font_color", MUTED)
	out_note.text = "Each slot: their people's own, nothing, a piece of their people's, another people's, or an orphan (a piece no people's outfit uses)."
	vb_out.add_child(out_note)
	for sl_o: String in PlayerAvatar.OUTFIT_SLOTS:
		var row_o := HBoxContainer.new()
		row_o.add_theme_constant_override("separation", 6)
		vb_out.add_child(row_o)
		var lbl_o := Label.new()
		lbl_o.text = sl_o.capitalize()
		lbl_o.custom_minimum_size = Vector2(64.0, 0.0)
		lbl_o.add_theme_font_size_override("font_size", 12)
		lbl_o.add_theme_color_override("font_color", INK)
		row_o.add_child(lbl_o)
		var ob_o := OptionButton.new()
		ob_o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ob_o.focus_mode = Control.FOCUS_NONE
		ob_o.fit_to_longest_item = false
		ob_o.clip_text = true
		ob_o.add_theme_font_size_override("font_size", 12)
		var slot_c: String = sl_o
		ob_o.item_selected.connect(func(i: int): _on_outfit_pick(slot_c, i))
		row_o.add_child(ob_o)
		_outfit_opts[sl_o] = ob_o
	var b_out_reset := KratorHostUI._make_btn("Their people's outfit again", "Clear every slot's choice")
	b_out_reset.pressed.connect(func():
		current_preset.erase("outfit")
		_mark_modified()
		_fill_outfit_options()
		_queue_apply())
	vb_out.add_child(b_out_reset)

	# ===================== 4. FULL-SCREEN CHARACTER PRESET SCREEN MODAL =====================
	preset_screen_modal = PanelContainer.new()
	preset_screen_modal.visible = false
	preset_screen_modal.anchor_left = 0.0
	preset_screen_modal.anchor_right = 1.0
	preset_screen_modal.anchor_top = 0.0
	preset_screen_modal.anchor_bottom = 1.0
	preset_screen_modal.offset_left = 44.0
	preset_screen_modal.offset_right = -44.0
	preset_screen_modal.offset_top = 68.0
	preset_screen_modal.offset_bottom = -24.0
	preset_screen_modal.add_theme_stylebox_override("panel", _sb(Color(0.072, 0.064, 0.050, 0.98), Color(0.88, 0.68, 0.28, 0.96), 8, 18, 14))
	ui_layer.add_child(preset_screen_modal)

	var mv_root := VBoxContainer.new()
	mv_root.add_theme_constant_override("separation", 10)
	preset_screen_modal.add_child(mv_root)

	var m_hdr := HBoxContainer.new()
	m_hdr.add_theme_constant_override("separation", 10)
	mv_root.add_child(m_hdr)

	var m_ttl := Label.new()
	m_ttl.text = "CHARACTER PRESETS — RECRUITABLE PCs & CUSTOM ADVENTURERS"
	m_ttl.add_theme_font_size_override("font_size", 17)
	m_ttl.add_theme_color_override("font_color", ACTIVE_GOLD)
	m_ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_hdr.add_child(m_ttl)

	for fpair2 in [["all", "All Characters"], ["pc", "Recruitable PCs"], ["custom", "Custom Adventurers"]]:
		var fk2 := String(fpair2[0])
		var fl2 := String(fpair2[1])
		var mb_f := KratorHostUI._make_btn(fl2, "Filter: %s" % fl2, true)
		mb_f.button_pressed = (fk2 == "all")
		mb_f.pressed.connect(func(): _set_preset_filter(fk2))
		_preset_modal_filter_btns[fk2] = mb_f
		m_hdr.add_child(mb_f)

	_preset_modal_search_edit = LineEdit.new()
	_preset_modal_search_edit.custom_minimum_size = Vector2(220.0, 0.0)
	_preset_modal_search_edit.placeholder_text = "Search character or culture…"
	_preset_modal_search_edit.clear_button_enabled = true
	_preset_modal_search_edit.text_changed.connect(func(q: String): _set_preset_search(q, false))
	m_hdr.add_child(_preset_modal_search_edit)

	var b_close_m := _make_accent_btn(
		"Close (P / Esc)",
		"Close Character Preset Screen and return to 3D Studio",
		Color(0.28, 0.14, 0.10, 0.98),
		Color(0.86, 0.48, 0.34, 0.96),
		Color(1.0, 0.88, 0.78)
	)
	b_close_m.pressed.connect(func(): toggle_preset_screen(false))
	m_hdr.add_child(b_close_m)

	mv_root.add_child(KratorHostUI._tag_lbl("Click any character card to load & activate them for 3rd-person world spawn and 3D Studio customization."))

	var m_scroll := ScrollContainer.new()
	m_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	mv_root.add_child(m_scroll)

	_preset_modal_grid = GridContainer.new()
	_preset_modal_grid.columns = 5
	_preset_modal_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_modal_grid.add_theme_constant_override("h_separation", 12)
	_preset_modal_grid.add_theme_constant_override("v_separation", 12)
	m_scroll.add_child(_preset_modal_grid)


func _add_morph_slider_row(parent: VBoxContainer, morph_id: String, label_txt: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)

	var lbl := Label.new()
	lbl.text = label_txt
	lbl.custom_minimum_size = Vector2(118.0, 0.0)
	lbl.clip_text = true
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", INK)
	row.add_child(lbl)

	var sl := HSlider.new()
	sl.min_value = -1.0
	sl.max_value = 1.0
	sl.step = 0.01
	sl.value = 0.0
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.custom_minimum_size = Vector2(130.0, 18.0)
	row.add_child(sl)

	var v_lbl := Label.new()
	v_lbl.text = "+0.00"
	v_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v_lbl.custom_minimum_size = Vector2(42.0, 0.0)
	v_lbl.add_theme_font_size_override("font_size", 11)
	v_lbl.add_theme_color_override("font_color", BRASS)
	row.add_child(v_lbl)

	var b_zero := KratorHostUI._make_btn("0", "Reset %s to 0.00" % label_txt)
	b_zero.custom_minimum_size = Vector2(22.0, 0.0)
	b_zero.pressed.connect(func():
		sl.value = 0.0
	)
	row.add_child(b_zero)

	sl.value_changed.connect(func(v: float):
		v_lbl.text = "%+.2f" % v
		if _syncing_ui:
			return
		if not (current_preset.get("morph") is Dictionary):
			current_preset["morph"] = {}
		if absf(v) < 0.005:
			(current_preset["morph"] as Dictionary).erase(morph_id)
		else:
			(current_preset["morph"] as Dictionary)[morph_id] = snappedf(v, 0.01)
		_mark_modified()
		_queue_apply()
	)
	_morph_sliders[morph_id] = {"slider": sl, "val_lbl": v_lbl}


func _add_ancestry_slider_row(parent: VBoxContainer, race_key: String, label_txt: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)

	var lbl := Label.new()
	lbl.text = label_txt
	lbl.custom_minimum_size = Vector2(142.0, 0.0)
	lbl.clip_text = true
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", INK)
	row.add_child(lbl)

	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.01
	sl.value = 0.33
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.custom_minimum_size = Vector2(115.0, 18.0)
	row.add_child(sl)

	var v_lbl := Label.new()
	v_lbl.text = "0.33"
	v_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v_lbl.custom_minimum_size = Vector2(40.0, 0.0)
	v_lbl.add_theme_font_size_override("font_size", 11)
	v_lbl.add_theme_color_override("font_color", BRASS)
	row.add_child(v_lbl)

	sl.value_changed.connect(func(v: float):
		v_lbl.text = "%.2f" % v
		if _syncing_ui:
			return
		if not (current_preset.get("ancestry") is Dictionary):
			current_preset["ancestry"] = {"african": 0.2, "asian": 0.3, "caucasian": 0.5}
		(current_preset["ancestry"] as Dictionary)[race_key] = snappedf(v, 0.01)
		_mark_modified()
		_queue_apply()
	)
	_ancestry_sliders[race_key] = {"slider": sl, "val_lbl": v_lbl}


func _select_tab(idx: int) -> void:
	_active_tab = clampi(idx, 0, _tab_pages.size() - 1)
	for i in _tab_pages.size():
		_tab_pages[i].visible = (i == _active_tab)
		_tab_btns[i].set_pressed_no_signal(i == _active_tab)


# ---------------------------------------------------------------------------
# Figure Rebuilding, Swatch Population & Control Sync
# ---------------------------------------------------------------------------

static func _pretty_item_label(raw_id: String, is_cultural: bool = false) -> String:
	var s := raw_id
	for pfx in ["cortu_", "elvs_", "punkduck_alpha7_", "rehmanpolanski_", "grinsegold_", "culturalibre_", "toigo_", "sonntag78_", "wdg_", "o4saken_"]:
		if s.begins_with(pfx):
			s = s.trim_prefix(pfx)
	s = s.replace("_", " ").replace("-", " ").strip_edges()
	var words := s.split(" ", false)
	for i in words.size():
		if words[i].length() > 0:
			words[i] = words[i].substr(0, 1).to_upper() + words[i].substr(1)
	var clean := " ".join(words)
	return ("★ " + clean) if is_cultural else clean


func _rebuild_figure_and_controls(force_new_body: bool = false) -> void:
	if origin_id != "":     # (a New Game's origin: its clothes and stats, whatever the body or people picked)
		current_preset = KOrigins.apply_to_preset(current_preset, origin_id)
		if origin_picker != null:
			origin_picker.call("set_gender", str(current_preset.get("gender", "male")))
	current_preset = PlayerAvatar.sanitize_preset(current_preset)
	var want_body := "mpfb_female" if String(current_preset["gender"]) == "female" else "mpfb_male"

	if KratorSimCrowd.has_character_pieces():
		if fig == null or not is_instance_valid(fig) or fig.body != want_body or force_new_body:
			if fig != null and is_instance_valid(fig):
				if fig.get_parent() == figure_pivot:
					figure_pivot.remove_child(fig)
				fig.queue_free()
			# a full figure, with its pieces' blend shapes: the crowd's cached figure (crowd_lite) builds its meshes without
			# them and leaves the morphs out, so no body, face or ancestry slider did anything
			fig = KCharFigure.new()
			fig.load_body(KratorSimCrowd.CHAR_DIR, want_body)
			fig.eye_window = true            # a head piece that hangs over the eyes leaves them clear (the Dasri drover's keffiyeh)
			fig.name = "CreatorFigure"
			fig.cloth = true
			figure_pivot.add_child(fig)
		var rec := PlayerAvatar.build_kchar_record(current_preset, fig.kit)
		# Keep preset's resolved hair/beard aligned if gender switch auto-picked a valid fallback hair
		current_preset["hair"] = String(rec["hair"]) if rec.get("hair") != null else ""
		if want_body == "mpfb_male":
			current_preset["beard"] = String(rec["beard"]) if rec.get("beard") != null else ""
		fig.apply(rec)
		var h_spec: Dictionary = rec.get("hold", {}) if rec.get("hold") is Dictionary else {}
		fig.hold(h_spec)
		_set_preview_pose(_current_pose_clip)
		fig._process(0.12)

	_populate_hair_and_beard_lists()
	_populate_color_swatches()
	_sync_controls_from_preset()
	if _face_framing:
		_want_target = _head_focus_point()
	else:
		_want_target = _body_focus_point()
	_dirty_apply = false


func _apply_current_preset_fast() -> void:
	if fig == null or not is_instance_valid(fig):
		return
	var want_body := "mpfb_female" if String(current_preset["gender"]) == "female" else "mpfb_male"
	if fig.body != want_body:
		_rebuild_figure_and_controls(true)
		return
	var rec := PlayerAvatar.build_kchar_record(current_preset, fig.kit)
	fig.apply(rec)
	var h_spec: Dictionary = rec.get("hold", {}) if rec.get("hold") is Dictionary else {}
	fig.hold(h_spec)
	fig._process(0.016)
	if _face_framing:
		_want_target = _head_focus_point()
	else:
		_want_target = _body_focus_point()
	_dirty_apply = false


func _queue_apply() -> void:
	_dirty_apply = true


func _populate_hair_and_beard_lists() -> void:
	var body_id := "mpfb_female" if String(current_preset["gender"]) == "female" else "mpfb_male"
	var kit := fig.kit if (fig != null and is_instance_valid(fig)) else PlayerAvatar.get_kit_dict(body_id)
	var cid := String(current_preset["culture"])
	var pdict := PlayerAvatar.get_people_dict(cid)
	var sex := body_id.trim_prefix("mpfb_")
	var cstyles: Array = pdict.get("styles", {}).get(sex, []) if pdict.get("styles") is Dictionary else []
	var cstyle_set := {}
	for s in cstyles:
		cstyle_set[String(s)] = true

	_hair_items = PlayerAvatar.get_verified_hairs(kit, cid)
	_hair_opt.clear()
	_hair_opt.add_item("None / Shaved")
	for hit in _hair_items:
		var hid := String(hit["id"])
		_hair_opt.add_item(_pretty_item_label(String(hit.get("label", hid)), cstyle_set.has(hid)))

	_beard_items = PlayerAvatar.get_verified_beards(kit)
	_beard_opt.clear()
	_beard_opt.add_item("Clean-Shaven")
	for bit in _beard_items:
		var bid := String(bit["id"])
		_beard_opt.add_item(_pretty_item_label(String(bit.get("label", bid)), false))

	var is_male := (sex == "male")
	_beard_opt.disabled = not is_male
	_beard_prev_btn.disabled = not is_male
	_beard_next_btn.disabled = not is_male
	_beard_note_lbl.text = "20 morph-verified beard & moustache styles available." if is_male else "Beard styles apply to Male characters only."


func _populate_color_swatches() -> void:
	var cid := String(current_preset["culture"])
	var pdict := PlayerAvatar.get_people_dict(cid)

	var c_skins: Array = PlayerAvatar.ETERNIAN_HUMAN_SKINS if cid == "eternian" else (pdict.get("skin", []) as Array)
	_fill_swatch_container(_skin_swatches_flow, c_skins, NATURAL_SKIN_SWATCHES, func(hex: String):
		current_preset["skin"] = hex
		_skin_picker.color = Color.html(hex)
		_mark_modified()
		_queue_apply()
	)

	var c_hairs: Array = pdict.get("hair", []) as Array
	_fill_swatch_container(_hair_swatches_flow, c_hairs, NATURAL_HAIR_SWATCHES, func(hex: String):
		current_preset["hair_color"] = hex
		_hair_picker.color = Color.html(hex)
		_mark_modified()
		_queue_apply()
	)

	var c_eyes: Array = pdict.get("eyes", []) as Array
	_fill_swatch_container(_eye_swatches_flow, c_eyes, NATURAL_EYE_SWATCHES, func(hex: String):
		current_preset["eye_color"] = hex
		_eye_picker.color = Color.html(hex)
		_mark_modified()
		_queue_apply()
	)


func _fill_swatch_container(flow: HFlowContainer, cultural_hexes: Array, general_hexes: Array, on_pick: Callable) -> void:
	for ch in flow.get_children():
		ch.queue_free()
	var seen := {}
	var combined: Array[Dictionary] = []
	for chx in cultural_hexes:
		var hx := String(chx).to_lower()
		if hx.begins_with("#") and not seen.has(hx):
			seen[hx] = true
			combined.append({"hex": hx, "cultural": true})
	for ghx in general_hexes:
		var hx2 := String(ghx).to_lower()
		if hx2.begins_with("#") and not seen.has(hx2):
			seen[hx2] = true
			combined.append({"hex": hx2, "cultural": false})

	for entry in combined:
		var hex_s := String(entry["hex"])
		var is_cult := bool(entry["cultural"])
		var col := Color.html(hex_s)
		var sw := Button.new()
		sw.custom_minimum_size = Vector2(28.0, 24.0)
		sw.focus_mode = Control.FOCUS_NONE
		sw.tooltip_text = ("%s (Cultural palette)" % hex_s) if is_cult else hex_s
		var b_col := ACTIVE_GOLD if is_cult else Color(0.45, 0.36, 0.24, 0.85)
		sw.add_theme_stylebox_override("normal", _sb(col, b_col, 4, 2, 2))
		sw.add_theme_stylebox_override("hover", _sb(col.lightened(0.08), Color.WHITE, 4, 2, 2))
		sw.add_theme_stylebox_override("pressed", _sb(col, ACTIVE_GOLD, 4, 2, 2))
		sw.pressed.connect(func(): on_pick.call(hex_s))
		flow.add_child(sw)


func _sync_controls_from_preset() -> void:
	_syncing_ui = true

	_name_edit.text = String(current_preset.get("name", ""))
	var is_fem := String(current_preset.get("gender", "male")) == "female"
	_btn_male.set_pressed_no_signal(not is_fem)
	_btn_female.set_pressed_no_signal(is_fem)

	var cid := String(current_preset.get("culture", "jimjam"))
	# a hero's own people outside the list (the Coyote Men, the Korona tribes) is shown as itself at the list's end,
	# not left on whatever was picked before (it read Jimjam for Coyote); picking it again changes nothing
	while _culture_opt.item_count > cultures.size():
		_culture_opt.remove_item(_culture_opt.item_count - 1)
	var c_found := false
	for i in cultures.size():
		if String(cultures[i]["id"]) == cid:
			_culture_opt.select(i)
			c_found = true
			break
	if not c_found:
		_culture_opt.add_item(String(PlayerAvatar.get_culture_meta(cid).get("label", cid)))
		_culture_opt.select(_culture_opt.item_count - 1)

	var cmeta := PlayerAvatar.get_culture_meta(cid)
	var pdict := PlayerAvatar.get_people_dict(cid)
	_outfit_badge_lbl.text = "Starter Outfit: %s" % String(cmeta.get("outfit_label", "Caravaneer"))
	var st_lbl := "Polearm / Spear & Shield" if String(cmeta.get("spar_style", "")) == "polearm" else "Monastic / Unarmed Martial Arts"
	_spar_badge_lbl.text = "Arena Sparring Loadout: %s" % st_lbl
	_culture_lore_lbl.text = String(pdict.get("note", ""))

	_headgear_chk.set_pressed_no_signal(bool(current_preset.get("show_headgear", true)))

	var mv: Dictionary = current_preset.get("morph", {}) if current_preset.get("morph") is Dictionary else {}
	for mid in _morph_sliders.keys():
		var w: Dictionary = _morph_sliders[mid]
		var v := clampf(float(mv.get(mid, 0.0)), -1.0, 1.0)
		(w["slider"] as HSlider).value = v
		(w["val_lbl"] as Label).text = "%+.2f" % v

	var anc: Dictionary = current_preset.get("ancestry", {}) if current_preset.get("ancestry") is Dictionary else {}
	for rkey in _ancestry_sliders.keys():
		var aw: Dictionary = _ancestry_sliders[rkey]
		var av := clampf(float(anc.get(rkey, 0.33)), 0.0, 1.0)
		(aw["slider"] as HSlider).value = av
		(aw["val_lbl"] as Label).text = "%.2f" % av

	_skin_picker.color = Color.html(String(current_preset.get("skin", "#c0926b")))
	_hair_picker.color = Color.html(String(current_preset.get("hair_color", "#1f1813")))
	_eye_picker.color = Color.html(String(current_preset.get("eye_color", "#3b2414")))

	var cur_hair := String(current_preset.get("hair", ""))
	var h_idx := 0
	for i in _hair_items.size():
		if String(_hair_items[i]["id"]) == cur_hair:
			h_idx = i + 1
			break
	_hair_opt.select(h_idx)

	var cur_beard := String(current_preset.get("beard", ""))
	var b_idx := 0
	for i in _beard_items.size():
		if String(_beard_items[i]["id"]) == cur_beard:
			b_idx = i + 1
			break
	_beard_opt.select(b_idx)

	if _idle_opt != null:
		var cur_idle := String(current_preset.get("idle_clip", "idle"))
		var ic_idx := 0
		for i in idle_clips.size():
			if String(idle_clips[i]["id"]) == cur_idle:
				ic_idx = i
				break
		if _idle_opt.item_count > 0:
			_idle_opt.select(ic_idx)

	_update_hair_cover_hint()
	_refresh_active_badge()
	if _headgear_btn != null:
		_headgear_btn.set_pressed_no_signal(bool(current_preset.get("show_headgear", true)))
	_fill_outfit_options()
	_syncing_ui = false


## head and face gear shown or not (the top bar's switch, the culture card's box and G all come here)
func _set_headgear(on: bool) -> void:
	current_preset["show_headgear"] = on
	_syncing_ui = true
	if _headgear_chk != null:
		_headgear_chk.set_pressed_no_signal(on)
	if _headgear_btn != null:
		_headgear_btn.set_pressed_no_signal(on)
	_syncing_ui = false
	_mark_modified()
	_queue_apply()
	_update_hair_cover_hint()
	_set_status("Head & face gear %s." % ("shown" if on else "hidden"))


## the Outfit tab's lists for this body and people, each set to the character's choice
func _fill_outfit_options() -> void:
	if _outfit_opts.is_empty():
		return
	var was_sync := _syncing_ui
	_syncing_ui = true
	var body_id := "mpfb_female" if String(current_preset.get("gender", "male")) == "female" else "mpfb_male"
	var cid := String(current_preset.get("culture", "jimjam"))
	var cmeta := PlayerAvatar.get_culture_meta(cid)
	var chosen: Dictionary = current_preset.get("outfit", {}) if current_preset.get("outfit") is Dictionary else {}
	for sl: String in _outfit_opts:
		var ob := _outfit_opts[sl] as OptionButton
		ob.clear()
		ob.add_item("Their people's own")
		ob.set_item_metadata(0, "")
		ob.add_item("Nothing")
		ob.set_item_metadata(1, "-")
		var groups: Dictionary = PlayerAvatar.outfit_choices(body_id, cid, sl)
		for g: Array in [["own", "%s's" % String(cmeta.get("label", cid)).split("(")[0].strip_edges()], ["others", "Other peoples'"], ["orphaned", "Orphaned (in no outfit)"]]:
			var lst: Array = groups.get(g[0], [])
			if lst.is_empty():
				continue
			ob.add_separator("%s (%d)" % [String(g[1]), lst.size()])
			for it: Array in lst:
				ob.add_item(String(it[0]))
				ob.set_item_metadata(ob.item_count - 1, String(it[1]))
		var want := String(chosen.get(sl, ""))
		var sel := 0
		for i in ob.item_count:
			if not ob.is_item_separator(i) and String(ob.get_item_metadata(i)) == want:
				sel = i
				break
		ob.select(sel)
	_syncing_ui = was_sync


func _on_outfit_pick(slot: String, idx: int) -> void:
	if _syncing_ui:
		return
	var ob := _outfit_opts[slot] as OptionButton
	var id := String(ob.get_item_metadata(idx))
	var o: Dictionary = current_preset.get("outfit", {}) if current_preset.get("outfit") is Dictionary else {}
	if id == "":
		o.erase(slot)
	else:
		o[slot] = id
	if o.is_empty():
		current_preset.erase("outfit")
	else:
		current_preset["outfit"] = o
	_mark_modified()
	_queue_apply()
	_set_status("%s: %s" % [slot.capitalize(), ob.get_item_text(idx)])


func _update_hair_cover_hint() -> void:
	if _hair_cover_hint == null:
		return
	var covers := false
	if bool(current_preset.get("show_headgear", true)) and fig != null and is_instance_valid(fig):
		var rec := fig.record
		var hat = KChar.item(rec, fig.kit, "head")
		if hat is Dictionary and bool((hat as Dictionary).get("covers_hair", false)):
			covers = true
	_hair_cover_hint.visible = covers
	if covers:
		_hair_cover_hint.text = "Note: This culture's headgear covers hair while worn. Uncheck 'Show Cultural Headgear' on the left to display hair!"


# ---------------------------------------------------------------------------
# User Actions & Preset Persistence
# ---------------------------------------------------------------------------

func _mark_modified() -> void:
	_unsaved_changes = true
	_refresh_active_badge()


func _refresh_active_badge() -> void:
	if _active_badge_btn == null:
		return
	var st := PlayerAvatar.load_store()
	var is_act := String(st.get("selected_id", "")) == String(current_preset.get("id", ""))
	if is_act and not _unsaved_changes:
		_active_badge_btn.text = "★ Active Scene Avatar"
		_active_badge_btn.add_theme_color_override("font_color", ACTIVE_GOLD)
	elif is_act and _unsaved_changes:
		_active_badge_btn.text = "★ Active (Save Changes)"
		_active_badge_btn.add_theme_color_override("font_color", Color(1.0, 0.78, 0.36))
	else:
		_active_badge_btn.text = "Set as Active Avatar"
		_active_badge_btn.add_theme_color_override("font_color", INK)


func _refresh_preset_dropdown() -> void:
	if _preset_opt == null:
		return
	_syncing_ui = true
	var st := PlayerAvatar.load_store()
	var active_id := String(st.get("selected_id", ""))
	var list: Array = st.get("presets", [])
	_preset_opt.clear()
	_preset_ids_in_opt.clear()
	var sel_idx := -1
	for i in list.size():
		var p: Dictionary = list[i]
		var pid := String(p.get("id", ""))
		var cmeta := PlayerAvatar.get_culture_meta(String(p.get("culture", "jimjam")))
		var star := "★ " if pid == active_id else ""
		var pc_tag := "[PC] " if String(p.get("preset_kind", "")) == "pc" else ""
		var short_cult := String(cmeta.get("label", p.get("culture", ""))).split("(")[0].strip_edges()
		_preset_opt.add_item("%s%s%s (%s)" % [star, pc_tag, String(p.get("name", "Wayfarer")), short_cult])
		_preset_ids_in_opt.append(pid)
		if pid == String(current_preset.get("id", "")):
			sel_idx = i
	if sel_idx >= 0:
		_preset_opt.select(sel_idx)
	_syncing_ui = false
	_refresh_active_badge()
	_refresh_active_identity_card()
	_rebuild_preset_card_grids(list, active_id)


func _refresh_active_identity_card() -> void:
	if _active_thumb_rect != null:
		_active_thumb_rect.texture = PlayerAvatar.get_preset_thumbnail_texture(current_preset)
	if _active_card_name_lbl != null:
		_active_card_name_lbl.text = String(current_preset.get("name", "Wayfarer"))
	if _active_card_sub_lbl != null:
		var sub := String(current_preset.get("subtitle", ""))
		if sub == "":
			var cm := PlayerAvatar.get_culture_meta(String(current_preset.get("culture", "jimjam")))
			sub = "%s · %s" % [String(cm.get("outfit_label", "Adventurer")), String(cm.get("label", ""))]
		_active_card_sub_lbl.text = sub


func toggle_preset_screen(force_val: Variant = null) -> void:
	if preset_screen_modal == null:
		return
	var next_on := (not preset_screen_modal.visible) if force_val == null else bool(force_val)
	preset_screen_modal.visible = next_on
	if next_on:
		var st := PlayerAvatar.load_store()
		_rebuild_preset_card_grids(st.get("presets", []) as Array, String(st.get("selected_id", "")))


func _set_preset_filter(mode_s: String) -> void:
	_preset_filter_mode = mode_s
	for k in _preset_filter_btns.keys():
		(_preset_filter_btns[k] as Button).set_pressed_no_signal(String(k) == mode_s)
	for k2 in _preset_modal_filter_btns.keys():
		(_preset_modal_filter_btns[k2] as Button).set_pressed_no_signal(String(k2) == mode_s)
	var st := PlayerAvatar.load_store()
	_rebuild_preset_card_grids(st.get("presets", []) as Array, String(st.get("selected_id", "")))


func _set_preset_search(q: String, from_tab: bool) -> void:
	_preset_search_query = q.strip_edges().to_lower()
	if from_tab and _preset_modal_search_edit != null and _preset_modal_search_edit.text != q:
		_preset_modal_search_edit.text = q
	elif not from_tab and _preset_search_edit != null and _preset_search_edit.text != q:
		_preset_search_edit.text = q
	var st := PlayerAvatar.load_store()
	_rebuild_preset_card_grids(st.get("presets", []) as Array, String(st.get("selected_id", "")))


func _make_preset_thumb_card(p: Dictionary, active_id: String, thumb_size: Vector2) -> Control:
	var pid := String(p.get("id", ""))
	var is_active := (pid == active_id)
	var is_loaded := (pid == String(current_preset.get("id", "")))
	var is_pc := String(p.get("preset_kind", "")) == "pc"
	var border_col := ACTIVE_GOLD if (is_active or is_loaded) else (Color(0.68, 0.50, 0.24, 0.90) if is_pc else BORDER)
	var bg_col := Color(0.18, 0.145, 0.088, 0.98) if (is_active or is_loaded) else CARD_BG

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(thumb_size.x + 18.0, thumb_size.y + 62.0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _sb(bg_col, border_col, 6, 8, 8))

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 5)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(vb)

	var img_frame := PanelContainer.new()
	img_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	img_frame.add_theme_stylebox_override("panel", _sb(Color(0.055, 0.05, 0.045, 0.98), border_col.darkened(0.15), 5, 2, 2))
	vb.add_child(img_frame)

	var tr := TextureRect.new()
	tr.name = "PresetThumb"
	tr.custom_minimum_size = thumb_size
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.texture = PlayerAvatar.get_preset_thumbnail_texture(p)
	img_frame.add_child(tr)

	var nm_lbl := Label.new()
	nm_lbl.name = "PresetName"
	var star_pfx := "★ " if is_active else ""
	nm_lbl.text = star_pfx + String(p.get("name", "Wayfarer"))
	nm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm_lbl.max_lines_visible = 2
	nm_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nm_lbl.add_theme_font_size_override("font_size", 13)
	nm_lbl.add_theme_color_override("font_color", ACTIVE_GOLD if is_active else INK)
	vb.add_child(nm_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = String(p.get("subtitle", ""))
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.clip_text = true
	sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub_lbl.add_theme_font_size_override("font_size", 10)
	sub_lbl.add_theme_color_override("font_color", Color(0.84, 0.92, 0.72) if is_pc else MUTED)
	vb.add_child(sub_lbl)

	# Transparent full-card button overlay for 1-click selection
	var hit_btn := Button.new()
	hit_btn.flat = true
	hit_btn.focus_mode = Control.FOCUS_NONE
	hit_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	hit_btn.tooltip_text = "%s\n%s\nClick to select & activate for world spawn" % [String(p.get("name", "")), String(p.get("subtitle", ""))]
	hit_btn.pressed.connect(func(): _select_preset_by_id(pid))
	card.add_child(hit_btn)
	return card


func _rebuild_preset_card_grids(list: Array, active_id: String) -> void:
	var filtered: Array[Dictionary] = []
	for pv in list:
		if not (pv is Dictionary):
			continue
		var p: Dictionary = pv
		var pkind := String(p.get("preset_kind", "custom"))
		if _preset_filter_mode == "pc" and pkind != "pc":
			continue
		if _preset_filter_mode == "custom" and pkind == "pc":
			continue
		if _preset_search_query != "":
			var hay := ("%s %s %s" % [String(p.get("name", "")), String(p.get("subtitle", "")), String(p.get("culture", ""))]).to_lower()
			if not hay.contains(_preset_search_query):
				continue
		filtered.append(p)

	_preset_card_count = filtered.size()
	if _preset_tab_grid != null:
		for ch in _preset_tab_grid.get_children():
			ch.queue_free()
		for p_tab in filtered:
			_preset_tab_grid.add_child(_make_preset_thumb_card(p_tab, active_id, Vector2(168.0, 204.0)))

	if _preset_modal_grid != null:
		for ch2 in _preset_modal_grid.get_children():
			ch2.queue_free()
		for p_mod in filtered:
			_preset_modal_grid.add_child(_make_preset_thumb_card(p_mod, active_id, Vector2(172.0, 210.0)))


func _select_preset_by_id(pid: String) -> void:
	var loaded := PlayerAvatar.get_preset_by_id(pid)
	if loaded.is_empty():
		return
	current_preset = loaded
	PlayerAvatar.set_active_preset_id(pid)
	_unsaved_changes = false
	if preset_screen_modal != null and preset_screen_modal.visible:
		preset_screen_modal.visible = false
	_rebuild_figure_and_controls(false)
	_refresh_preset_dropdown()
	_set_status("★ Selected & activated character preset: %s" % String(current_preset["name"]))


func _capture_live_thumbnail_for_preset(pid: String) -> void:
	if pid == "" or DisplayServer.get_name() == "headless" or get_viewport() == null:
		return
	# Preserve pre-baked crisp studio thumbnails for unmodified built-in Recruitable PCs unless user customized & saved
	var tex := get_viewport().get_texture()
	if tex == null:
		return
	var vimg := tex.get_image()
	if vimg == null or vimg.is_empty():
		return
	# Crop the center turntable region (between left_panel and right_panel) so UI panels aren't in the thumbnail!
	var vw := vimg.get_width()
	var vh := vimg.get_height()
	var x0 := clampi(380, 0, maxi(0, vw - 64))
	var x1 := clampi(vw - 446, x0 + 64, vw)
	var y0 := clampi(66, 0, maxi(0, vh - 64))
	var y1 := clampi(vh - 20, y0 + 64, vh)
	if x1 - x0 >= 120 and y1 - y0 >= 140:
		var center_crop := vimg.get_region(Rect2i(x0, y0, x1 - x0, y1 - y0))
		PlayerAvatar.save_preset_thumbnail_image(pid, center_crop)


func _on_preset_selected(idx: int) -> void:
	if _syncing_ui or idx < 0 or idx >= _preset_ids_in_opt.size():
		return
	_select_preset_by_id(_preset_ids_in_opt[idx])


func _on_new_preset() -> void:
	var cid := String(current_preset.get("culture", "jimjam"))
	var gen := String(current_preset.get("gender", "male"))
	var new_seed := int(Time.get_ticks_usec() % 900000) + 100
	var fresh_id := "preset_%d" % int(Time.get_unix_time_from_system() * 1000.0)
	current_preset = PlayerAvatar.roll_random_preset(new_seed, cid, gen, fresh_id, "")
	current_preset["morph"] = {}
	_unsaved_changes = true
	_rebuild_figure_and_controls(false)
	_refresh_active_identity_card()
	_set_status("New draft started (%s). Click 'Save Preset' to store & activate." % String(current_preset["name"]))


func _on_save_preset() -> void:
	if _name_edit != null and _name_edit.text.strip_edges() != "":
		current_preset["name"] = _name_edit.text.strip_edges()
	current_preset = PlayerAvatar.upsert_preset(current_preset, true)
	if not String(current_preset.get("id", "")).begins_with("pc_") or _unsaved_changes:
		_capture_live_thumbnail_for_preset(String(current_preset.get("id", "")))
	_unsaved_changes = false
	_refresh_preset_dropdown()
	_set_status("★ Saved & set as Active Scene Avatar: %s" % String(current_preset["name"]))


func _on_save_as_new() -> void:
	if _name_edit != null and _name_edit.text.strip_edges() != "":
		current_preset["name"] = _name_edit.text.strip_edges()
	var dup := current_preset.duplicate(true)
	dup["id"] = "preset_%d_%d" % [int(Time.get_unix_time_from_system()), int(Time.get_ticks_usec() % 1000)]
	dup["preset_kind"] = "custom"
	current_preset = PlayerAvatar.upsert_preset(dup, true)
	_capture_live_thumbnail_for_preset(String(current_preset.get("id", "")))
	_unsaved_changes = false
	_refresh_preset_dropdown()
	_set_status("★ Saved new preset & set as Active Scene Avatar: %s" % String(current_preset["name"]))


func _on_delete_preset() -> void:
	var del_name := String(current_preset.get("name", "Preset"))
	var del_id := String(current_preset.get("id", ""))
	PlayerAvatar.delete_preset(del_id)
	current_preset = PlayerAvatar.get_active_preset()
	_unsaved_changes = false
	_rebuild_figure_and_controls(false)
	_refresh_preset_dropdown()
	_set_status("Deleted '%s'. Active preset is now: %s" % [del_name, String(current_preset["name"])])


func _on_set_active_avatar() -> void:
	_on_save_preset()


func _on_spar_in_arena() -> void:
	_on_save_preset()
	KratorGalleryNav.open_entry(get_tree(), {
		"id": "lab:character_creator_spar",
		"name": "Sparring Arena — " + String(current_preset.get("name", "Adventurer")),
		"scene": "res://character_lab.tscn",
		"mode": "combat",
		"preset": "player_preset_duel",
		"user_preset_id": String(current_preset.get("id", "")),
	})


func _on_roll_cultural_name() -> void:
	var sd := int(current_preset.get("seed", 101)) + 1
	current_preset["seed"] = sd
	current_preset["name"] = PlayerAvatar.random_cultural_name(
		String(current_preset.get("culture", "jimjam")),
		String(current_preset.get("gender", "male")),
		sd
	)
	_syncing_ui = true
	_name_edit.text = String(current_preset["name"])
	_syncing_ui = false
	_mark_modified()


func _set_gender(gen: String) -> void:
	var want := "female" if gen == "female" else "male"
	if String(current_preset.get("gender", "male")) == want:
		_btn_male.set_pressed_no_signal(want == "male")
		_btn_female.set_pressed_no_signal(want == "female")
		return
	current_preset["gender"] = want
	if want == "female":
		current_preset["beard"] = ""
	# Roll matching cultural name if current name matches one of the built-in opposite-sex sample names
	var cid := String(current_preset.get("culture", "jimjam"))
	var cmeta := PlayerAvatar.get_culture_meta(cid)
	var other_names: Array = cmeta.get("names_m" if want == "female" else "names_f", [])
	if other_names.has(String(current_preset.get("name", ""))):
		current_preset["name"] = PlayerAvatar.random_cultural_name(cid, want, int(current_preset.get("seed", 101)))
	_mark_modified()
	_rebuild_figure_and_controls(true)


func _set_culture(cid: String, adopt_cultural_palette: bool) -> void:
	if not PlayerAvatar.is_allowed_culture(cid):
		return
	var prev_cid := String(current_preset.get("culture", ""))
	current_preset["culture"] = cid
	if adopt_cultural_palette and cid != prev_cid:
		current_preset["tier"] = ""
		current_preset["preset_kind"] = "custom"
		current_preset["subtitle"] = ""
		current_preset.erase("hold")
		var pdict := PlayerAvatar.get_people_dict(cid)
		var skins: Array = PlayerAvatar.ETERNIAN_HUMAN_SKINS if cid == "eternian" else (pdict.get("skin", []) as Array)
		var hairs: Array = pdict.get("hair", []) as Array
		var eyes: Array = pdict.get("eyes", []) as Array
		var sd := absi(int(current_preset.get("seed", 101)))
		if not skins.is_empty():
			current_preset["skin"] = String(skins[sd % skins.size()])
		if not hairs.is_empty():
			current_preset["hair_color"] = String(hairs[sd % hairs.size()])
		if not eyes.is_empty():
			current_preset["eye_color"] = String(eyes[sd % eyes.size()])
		var p_anc: Dictionary = pdict.get("ancestry", {}) if pdict.get("ancestry") is Dictionary else {}
		current_preset["ancestry"] = {
			"african": PlayerAvatar._mid_range(p_anc.get("african", [0.15, 0.30]), 0.20),
			"asian": PlayerAvatar._mid_range(p_anc.get("asian", [0.20, 0.40]), 0.30),
			"caucasian": PlayerAvatar._mid_range(p_anc.get("caucasian", [0.35, 0.65]), 0.50),
		}
	_mark_modified()
	_rebuild_figure_and_controls(false)
	var cmeta := PlayerAvatar.get_culture_meta(cid)
	_set_status("Culture: %s — Starter Outfit: %s" % [String(cmeta["label"]), String(cmeta["outfit_label"])])


func _step_culture(delta_i: int) -> void:
	var cid := String(current_preset.get("culture", "jimjam"))
	var cur := 0
	for i in cultures.size():
		if String(cultures[i]["id"]) == cid:
			cur = i
			break
	var nxt := posmod(cur + delta_i, cultures.size())
	_set_culture(String(cultures[nxt]["id"]), true)


func _on_hair_selected(idx: int) -> void:
	if _syncing_ui:
		return
	if idx <= 0 or idx - 1 >= _hair_items.size():
		current_preset["hair"] = ""
	else:
		current_preset["hair"] = String(_hair_items[idx - 1]["id"])
	_mark_modified()
	_queue_apply()


func _step_hair(delta_i: int) -> void:
	if _hair_opt.item_count == 0:
		return
	var nxt := posmod(_hair_opt.selected + delta_i, _hair_opt.item_count)
	_hair_opt.select(nxt)
	_on_hair_selected(nxt)


func _on_beard_selected(idx: int) -> void:
	if _syncing_ui:
		return
	if idx <= 0 or idx - 1 >= _beard_items.size():
		current_preset["beard"] = ""
	else:
		current_preset["beard"] = String(_beard_items[idx - 1]["id"])
	_mark_modified()
	_queue_apply()


func _step_beard(delta_i: int) -> void:
	if _beard_opt.disabled or _beard_opt.item_count == 0:
		return
	var nxt := posmod(_beard_opt.selected + delta_i, _beard_opt.item_count)
	_beard_opt.select(nxt)
	_on_beard_selected(nxt)


func _randomize_appearance() -> void:
	var next_seed := int(current_preset.get("seed", 101)) * 1664525 + 1013904223
	next_seed = absi(next_seed % 999983) + 17
	var keep_id := String(current_preset.get("id", ""))
	var keep_hat := bool(current_preset.get("show_headgear", true))
	var keep_idle := String(current_preset.get("idle_clip", "idle"))
	var cid := String(current_preset.get("culture", "jimjam"))
	var gen := String(current_preset.get("gender", "male"))
	var keep_nm := String(current_preset.get("name", ""))
	current_preset = PlayerAvatar.roll_random_preset(next_seed, cid, gen, keep_id, keep_nm, keep_idle)
	current_preset["show_headgear"] = keep_hat
	_mark_modified()
	_rebuild_figure_and_controls(false)
	_set_status("Rolled new cultural appearance (seed %d)." % next_seed)


func _on_idle_clip_selected(idx: int) -> void:
	if _syncing_ui or idx < 0 or idx >= idle_clips.size():
		return
	var chosen_id := String(idle_clips[idx]["id"])
	var chosen_lbl := String(idle_clips[idx]["label"])
	current_preset["idle_clip"] = chosen_id
	_mark_modified()
	_set_preview_pose("idle")
	_set_status("Default Idle for %s: %s  (press A or click 'A-Pose' to return to A-Pose)." % [String(current_preset.get("name", "Wayfarer")), chosen_lbl])


func _step_idle_clip(delta_i: int) -> void:
	if _idle_opt == null or _idle_opt.item_count == 0 or idle_clips.is_empty():
		return
	var nxt := posmod(_idle_opt.selected + delta_i, _idle_opt.item_count)
	_idle_opt.select(nxt)
	_on_idle_clip_selected(nxt)


func _reset_all_sliders() -> void:
	current_preset["morph"] = {}
	var pdict := PlayerAvatar.get_people_dict(String(current_preset.get("culture", "jimjam")))
	var p_anc: Dictionary = pdict.get("ancestry", {}) if pdict.get("ancestry") is Dictionary else {}
	current_preset["ancestry"] = {
		"african": PlayerAvatar._mid_range(p_anc.get("african", [0.15, 0.30]), 0.20),
		"asian": PlayerAvatar._mid_range(p_anc.get("asian", [0.20, 0.40]), 0.30),
		"caucasian": PlayerAvatar._mid_range(p_anc.get("caucasian", [0.35, 0.65]), 0.50),
	}
	_mark_modified()
	_sync_controls_from_preset()
	_queue_apply()
	_set_status("Reset all body & facial morph sliders to neutral.")


func _set_preview_pose(clip_key: String) -> void:
	_current_pose_clip = "a_pose" if (clip_key == "" or clip_key == "a_pose") else clip_key
	for k in _pose_btns.keys():
		(_pose_btns[k] as Button).set_pressed_no_signal(String(k) == _current_pose_clip)
	if fig != null and is_instance_valid(fig):
		if _current_pose_clip == "a_pose":
			fig.play("")
			return
		if fig.player != null:
			var resolved := String(current_preset.get("idle_clip", "idle")) if _current_pose_clip == "idle" else _current_pose_clip
			if not fig.player.has_animation(resolved):
				for fb in ["idle", "combat_idle", "ual_sword_idle", "walk"]:
					if fig.player.has_animation(fb):
						resolved = fb
						break
			fig.play(resolved)


func _set_status(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
	_status_timer = 7.0


# ---------------------------------------------------------------------------
# Viewport Orbit Input & Frame Loop
# ---------------------------------------------------------------------------

func _is_over_side_panels(pos: Vector2) -> bool:
	for p in [top_bar, left_panel, right_panel, preset_screen_modal]:
		if p != null and p.visible and p.get_global_rect().has_point(pos):
			return true
	return false


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			if mb.pressed and not _is_over_side_panels(mb.position):
				_dragging_orbit = true
				var fo := get_viewport().gui_get_focus_owner()
				if fo is LineEdit:
					fo.release_focus()
			elif not mb.pressed:
				_dragging_orbit = false
		elif mb.pressed and not _is_over_side_panels(mb.position):
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_want_dist = clampf(_want_dist * 0.88, 0.58, 5.20)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_want_dist = clampf(_want_dist * 1.14, 0.58, 5.20)

	elif ev is InputEventMouseMotion and _dragging_orbit:
		var mm := ev as InputEventMouseMotion
		_yaw -= mm.relative.x * 0.0085
		_pitch = clampf(_pitch - mm.relative.y * 0.0065, -0.75, 0.55)

	elif ev is InputEventKey and ev.pressed and not ev.echo:
		var ke := ev as InputEventKey
		if ke.keycode == KEY_ESCAPE and preset_screen_modal != null and preset_screen_modal.visible:
			toggle_preset_screen(false)
			return
		if ke.keycode == KEY_F2:
			KratorGalleryNav.return_to_gallery(get_tree())
			return
		if ke.ctrl_pressed and ke.keycode == KEY_S:
			_on_save_preset()
			return
		var fo_k := get_viewport().gui_get_focus_owner()
		if fo_k is LineEdit:
			return
		if ke.keycode == KEY_O and origin_picker != null:
			origin_picker.call("open_picker", not bool(origin_picker.call("is_open")))
			return
		match ke.keycode:
			KEY_G:
				_set_headgear(not bool(current_preset.get("show_headgear", true)))
			KEY_P:
				toggle_preset_screen()
			KEY_R:
				_randomize_appearance()
			KEY_A:
				_set_preview_pose("a_pose")
				_set_status("Switched turntable to A-Pose.")
			KEY_I:
				_set_preview_pose("idle")
				_set_status("Previewing Default Idle: %s" % PlayerAvatar.get_idle_clip_label(String(current_preset.get("idle_clip", "idle"))))
			KEY_BRACKETLEFT:
				_step_idle_clip(-1)
			KEY_BRACKETRIGHT:
				_step_idle_clip(1)
			KEY_1:
				_set_camera_framing(false, false)
			KEY_2:
				_set_camera_framing(true, false)
			KEY_T:
				if fig != null and is_instance_valid(fig):
					if fig.is_saying() or fig.talking:
						fig.stop_say()
						fig.talking = false
						_set_status("Stopped talking preview.")
					else:
						_set_camera_framing(true, false)
						var se := find_child("CreatorSayLine", true, false) as LineEdit
						var ln := se.text if se != null and se.text.strip_edges() != "" else "Welcome, traveler! Mind the mist by the harbour, and share a warm cup of chai."
						fig.say(ln)
						_set_status("Speaking preview line...")


func _process(dt: float) -> void:
	if _dirty_apply:
		_apply_current_preset_fast()

	if _turntable_spin and turntable_root != null:
		turntable_root.rotation.y = wrapf(turntable_root.rotation.y + dt * 0.48, -PI, PI)

	if fig != null and is_instance_valid(fig):
		fig.cloth = true
		fig._process(clampf(dt, 0.0, 0.05))
		if _face_framing:
			_want_target = _head_focus_point()
		if portrait_fill_light != null:
			var hp := _head_focus_point()
			portrait_fill_light.position = Vector3(sin(_yaw + 0.35) * 1.35, hp.y + 0.08, cos(_yaw + 0.35) * 1.35)

	var blend := clampf(dt * 11.0, 0.0, 1.0)
	_target = _target.lerp(_want_target, blend)
	_dist = lerpf(_dist, _want_dist, blend)
	_apply_camera_transform()

	if _status_timer > 0.0:
		_status_timer -= dt

	if _shot_path != "":
		_shot_frames += 1
		if _shot_frames >= 14:
			var img := get_viewport().get_texture().get_image()
			if img != null:
				var abs_p := ProjectSettings.globalize_path(_shot_path) if _shot_path.begins_with("res://") else _shot_path
				DirAccess.make_dir_recursive_absolute(abs_p.get_base_dir())
				img.save_png(abs_p)
				print("WROTE_CREATOR_SHOT " + abs_p)
			_shot_path = ""
			get_tree().quit(0)
