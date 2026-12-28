# The Character Lab & Kenshi+ Tactical Combat Screen in the Godot Gallery (`res://character_lab.tscn`):
#   1) Character Lab Mode ("lab"): MakeHuman MPFB2 male, female, and Giant bodies (`KCharFigure`), cultural peoples,
#      morphs, skin/hair tint, retargeted animations, and interactive hover inspector.
#   2) Kenshi+ Combat Screen ("combat"): Paired 1v1 Order of Historians `Monk vs Monk` & cultural weapon duels driven by
#      `KCombatDirector` + `KCombatBrain` + `KCombatStats` + `KCombatLinks` + `KCombatAudio`, complete with:
#        - Unmistakable 3D Hit / Block / Parry / Dodge impact VFX, floating 3D callouts, fighter flashes & camera punch
#        - Dual-layer auditory confirmation (CC0 combat MP3s + crisp synthesized hit/block/parry/dodge/sweep transients)
#        - Instant-response manual buttons & hotkeys (interrupting Auto-Bout cleanly, plus persistent recovery queue)
#        - Anatomically true low-crouch 130° spinning `leg_sweep` & two-handed point-forward `spear_thrust`
#
# Launch directly into Monk vs Monk in the Kenshi+ Combat Screen via:
#   godot --path godot res://character_lab.tscn -- --preset=monk_vs_monk
#   godot --path godot res://character_lab.tscn -- --monk-vs-monk --shot=C:/path/to/shot.png
# or from GDScript via `KratorGalleryNav.open_entry(tree, {"scene": "res://character_lab.tscn", "preset": "monk_vs_monk"})`.
extends Node3D

const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KCharPlanted := preload("res://krator/character/kchar_planted.gd")
const DIR := "res://data/characters"
const BODIES := ["mpfb_male", "mpfb_female", "mpfb_giant"]

const LIMB_ORDER := [
	{"key": "head", "short": "Head"},
	{"key": "chest", "short": "Chest"},
	{"key": "stomach", "short": "Stomach"},
	{"key": "left_arm", "short": "L.Arm"},
	{"key": "right_arm", "short": "R.Arm"},
	{"key": "left_leg", "short": "L.Leg"},
	{"key": "right_leg", "short": "R.Leg"},
]

const STANCE_META := [
	{"stance": KCombatBrain.Stance.AGGRESSIVE, "short": "AGG", "tip": "Aggressive: +20% attack speed & Poise dmg, tighter 0.75x defense window"},
	{"stance": KCombatBrain.Stance.BALANCED, "short": "BAL", "tip": "Balanced: 1.0x attack speed, Poise dmg, and defense window"},
	{"stance": KCombatBrain.Stance.GUARD, "short": "GRD", "tip": "Guard: -20% block Poise taken, +15% parry window, blocks frontal ranged"},
	{"stance": KCombatBrain.Stance.EVASIVE, "short": "EVA", "tip": "Evasive: prioritizes lateral dodge & counterstrike ripostes (+15% dodge window)"},
]

const COMBAT_FIGHTERS := [
	{
		"id": "senior_history_monk",
		"name": "Brother Tenzin",
		"title": "Order of Historians · Visiting Senior Monk",
		"people": "historians",
		"tier": "skywatch_visiting_scholar",
		"body": "mpfb_male",
		"seed": 108,
		"style": "martial_arts",
		"clear_back": true,
		"hold": {},
		"morph": {"height": 0.10, "muscle": 0.38, "weight": -0.08, "age": 0.32},
		"stats": {"martial_arts": 86.0, "melee_atk": 76.0, "melee_def": 82.0, "dodge": 80.0, "toughness": 72.0, "strength": 66.0, "dexterity": 84.0},
		"stance": KCombatBrain.Stance.BALANCED,
	},
	{
		"id": "chronomonk_ascetic",
		"name": "Sister Dolma",
		"title": "Order of Historians · Chrono-Monk Ascetic",
		"people": "historians",
		"tier": "chronomonk",
		"body": "mpfb_female",
		"seed": 219,
		"style": "martial_arts",
		"clear_back": true,
		"hold": {},
		"morph": {"height": 0.04, "muscle": 0.42, "weight": -0.12, "age": 0.18},
		"stats": {"martial_arts": 84.0, "melee_atk": 74.0, "melee_def": 78.0, "dodge": 84.0, "toughness": 68.0, "strength": 62.0, "dexterity": 86.0},
		"stance": KCombatBrain.Stance.EVASIVE,
	},
	{
		"id": "lu_tze_master",
		"name": "Lu-Tze",
		"title": "Order of Historians · Sweeper & Melon Monk",
		"people": "historians",
		"tier": "lu_tze_melon_monk",
		"body": "mpfb_male",
		"seed": 311,
		"style": "martial_arts",
		"clear_back": false,
		"hold": {},
		"morph": {"height": -0.22, "muscle": 0.28, "weight": -0.14, "age": 0.68},
		"stats": {"martial_arts": 92.0, "melee_atk": 78.0, "melee_def": 88.0, "dodge": 90.0, "toughness": 74.0, "strength": 58.0, "dexterity": 88.0},
		"stance": KCombatBrain.Stance.EVASIVE,
	},
	{
		"id": "mirror_gate_warden",
		"name": "Warden Kelsang",
		"title": "Order of Historians · Mirror Gate Spear-Staff",
		"people": "historians",
		"tier": "warden",
		"body": "mpfb_male",
		"seed": 405,
		"style": "polearm",
		"clear_back": false,
		"hold": {"R": "msh_xanadu_spear", "both": true},
		"morph": {"height": 0.18, "muscle": 0.48, "weight": 0.04, "age": 0.28},
		"stats": {"martial_arts": 72.0, "melee_atk": 84.0, "melee_def": 82.0, "dodge": 66.0, "toughness": 78.0, "strength": 78.0, "dexterity": 76.0},
		"stance": KCombatBrain.Stance.GUARD,
	},
	{
		"id": "novice_ascetic",
		"name": "Novice Lobsang",
		"title": "Order of Historians · Debate Court Novice",
		"people": "historians",
		"tier": "novice",
		"body": "mpfb_male",
		"seed": 517,
		"style": "martial_arts",
		"clear_back": true,
		"hold": {},
		"morph": {"height": -0.04, "muscle": 0.30, "weight": -0.14, "age": 0.08},
		"stats": {"martial_arts": 68.0, "melee_atk": 60.0, "melee_def": 66.0, "dodge": 74.0, "toughness": 58.0, "strength": 56.0, "dexterity": 74.0},
		"stance": KCombatBrain.Stance.AGGRESSIVE,
	},
	{
		"id": "viridian_tea_monk",
		"name": "Sister Pema",
		"title": "Xanadu · Viridian Thought Tea-Monk",
		"people": "xanadu",
		"tier": "monk_viridian",
		"body": "mpfb_female",
		"seed": 623,
		"style": "martial_arts",
		"clear_back": true,
		"hold": {},
		"morph": {"height": 0.02, "muscle": 0.26, "weight": -0.12, "age": 0.22},
		"stats": {"martial_arts": 76.0, "melee_atk": 64.0, "melee_def": 74.0, "dodge": 80.0, "toughness": 62.0, "strength": 54.0, "dexterity": 80.0},
		"stance": KCombatBrain.Stance.BALANCED,
	},
	{
		"id": "skywatch_royal_guard",
		"name": "Subadar Kavita",
		"title": "Royal Skywatch · Observatory Citadel Guard",
		"people": "jimjam",
		"tier": "skywatch_guard",
		"body": "mpfb_female",
		"seed": 731,
		"style": "polearm",
		"clear_back": false,
		"hold": {"R": "msh_xanadu_spear", "L": "msh_xanadu_round_shield", "both": false},
		"morph": {"height": 0.14, "muscle": 0.44, "weight": -0.04, "age": 0.26},
		"stats": {"martial_arts": 66.0, "melee_atk": 82.0, "melee_def": 84.0, "dodge": 68.0, "toughness": 80.0, "strength": 74.0, "dexterity": 76.0},
		"stance": KCombatBrain.Stance.GUARD,
	},
]

const COMBAT_PRESETS := [
	{
		"id": "monk_vs_monk",
		"label": "Monk vs Monk — Senior Monk vs Chrono-Monk",
		"banner": "MONK VS MONK · ORDER OF HISTORIANS DUEL",
		"a": "senior_history_monk",
		"b": "chronomonk_ascetic",
	},
	{
		"id": "monk_staff_vs_master",
		"label": "Mirror Gate Spear-Staff Warden vs Lu-Tze",
		"banner": "MONASTIC SPEAR-STAFF VS MELON MONK MASTER",
		"a": "mirror_gate_warden",
		"b": "lu_tze_master",
	},
	{
		"id": "senior_vs_novice",
		"label": "Debate Court — Senior Monk vs Novice",
		"banner": "DEBATE COURT · SENIOR MONK VS NOVICE ASCETIC",
		"a": "senior_history_monk",
		"b": "novice_ascetic",
	},
	{
		"id": "skywatch_envoy_duel",
		"label": "Visiting Monk vs Skywatch Citadel Guard",
		"banner": "SKYWATCH CITADEL · MONK SCHOLAR VS ROYAL GUARD",
		"a": "senior_history_monk",
		"b": "skywatch_royal_guard",
	},
]

const MONK_BOUT_SCRIPT := [
	{"attacker": 0, "attack": "jab_r", "outcome": "block", "note": "Opening palm-cross checked on raised forearm guard"},
	{"attacker": 1, "attack": "kick_front", "outcome": "dodge", "note": "Front snap-kick slipped laterally -> Riposte window"},
	{"attacker": 0, "attack": "kick_roundhouse", "outcome": "parry", "note": "High roundhouse kick deflected at the wrist"},
	{"attacker": 1, "attack": "punch_combo_2", "outcome": "hit", "note": "Rapid monastic combination lands cleanly on chest"},
	{"attacker": 0, "attack": "leg_sweep", "outcome": "hit", "note": "Low 130° spinning sweep cuts the ankles -> knockdown!"},
	{"attacker": 1, "attack": "hook_l", "outcome": "perfect_parry", "note": "Timed Perfect Parry (0 Poise lost) -> Counterstrike!"},
	{"attacker": 0, "attack": "counterstrike", "outcome": "hit", "note": "Instant Riposte palm-strike drives defender back"},
]

const StudioData := preload("res://krator/character_lab/studio_data.gd")
const DebugViews := preload("res://krator/character_lab/debug_views.gd")
const TabWardrobeScript := preload("res://krator/character_lab/tab_wardrobe.gd")
const TabAnimScript := preload("res://krator/character_lab/tab_anim_posture.gd")
const TabArsenalScript := preload("res://krator/character_lab/tab_arsenal.gd")
const TabCombatScript := preload("res://krator/character_lab/tab_combat.gd")
const TabTradeScript := preload("res://krator/character_lab/tab_trade.gd")
const CliBatchScript := preload("res://krator/character_lab/cli_batch.gd")

const STUDIO_TABS := [
	{"id": "wardrobe", "label": "1. Wardrobe"},
	{"id": "anim", "label": "2. Anim & Posture"},
	{"id": "arms", "label": "3. Arsenal & Grips"},
	{"id": "combat", "label": "4. Kenshi+ Combat"},
	{"id": "trade", "label": "5. Jobs & Trade"},
]

var cam: Camera3D
var env_ref: Environment
var psm_ref: ProceduralSkyMaterial
var key_light: DirectionalLight3D
var rim_light: DirectionalLight3D
var bounce_light: OmniLight3D
var floor_mi: MeshInstance3D
var ring_root: Node3D
var lab_root: Node3D
var anim_root: Node3D
var arms_root: Node3D
var combat_root: Node3D
var trade_root: Node3D
var vfx_root: Node3D

var fig: KCharFigure = null
var peoples: Array = []
var peoples_by_id: Dictionary = {}
var props_all: Array = []

# Modular 5-Tab Studio sub-controllers
var tab_wardrobe: TabWardrobeScript = null
var tab_anim: TabAnimScript = null
var tab_arsenal: TabArsenalScript = null
var tab_combat: TabCombatScript = null
var tab_trade: TabTradeScript = null
var cli_batch: CliBatchScript = null

# UI common & Shared Top Bar
var ui_layer: CanvasLayer
var _studio_ui_root: Control
var _topbar_panel: PanelContainer
var _combat_panel: PanelContainer
var _tab_btns: Dictionary = {}
var _weather_opt: OptionButton
var _weather_slider: HSlider
var _light_opt: OptionButton
var _debug_opt: OptionButton
var _quick_shot_lbl: Label = null
var _quick_shot_timer: float = 0.0
var _title_lbl: Label
var _mode_btn: Button
var _btn_insp: Button = null
var _tip_panel: PanelContainer = null
var _tip_lbl: Label = null
var _lab_box: VBoxContainer
var _combat_box: VBoxContainer
var _combat_hud_root: Control

# Legacy compatibility controls
var body_opt: OptionButton
var people_opt: OptionButton
var clip_opt: OptionButton
var info_lbl: Label
var seed_val := 7

# Camera orbit + combat impact shake state
var _yaw := 0.42
var _pitch := -0.10
var _dist := 3.65
var _drag := false
var _target := Vector3(0, 0.95, 0)
var _cam_punch := Vector3.ZERO
var _inspect_on := false

# Studio Tab, Weather, Lighting, Debug & CLI options
var active_tab := "wardrobe"                # "wardrobe" | "anim" | "arms" | "combat" | "trade"
var _mode := "lab"                          # "lab" | "combat" (kept for backward compatibility)
var _init_tab_override := ""
var _init_people := ""
var _init_tier := ""
var _init_body := ""
var _active_preset := "monk_vs_monk"
var _requested_user_preset_id := ""
var _demo_action := ""                      # optional CLI showcase: "sweep" | "spear" | "hit" | "block" | "dodge"
var _shot_path := ""
var _shot_frames := 0
var _shot_saved := false
var _combat_fighters_all: Array[Dictionary] = []
var _combat_presets_all: Array[Dictionary] = []

var weather_preset_idx: int = 0             # 0 = Clean Showroom (k_weather == Vector4.ZERO)
var weather_intensity: float = 1.0
var current_weather_v4: Vector4 = Vector4.ZERO
var lighting_preset_idx: int = 0
var debug_view_mode: int = 0

# Kenshi+ Combat Screen runtime state
var combat_links: KCombatLinks = null
var combat_director: KCombatDirector = null
var combat_audio: KCombatAudio = null
var _synth_players: Array[AudioStreamPlayer] = []
var _synth_cursor := 0
var _synth_streams: Dictionary = {}
var _sfx_on := true

var fighter_a: Dictionary = {}              # {spec, fig, brain, stats}
var fighter_b: Dictionary = {}
var _auto_bout := true
var _bout_cursor := 0
var _bout_cooldown := 0.22
var _manual_holdoff := 0.0                  # Pauses Auto-Bout briefly when user clicks manual combat buttons!
var _queued_player_cmd: Dictionary = {}     # Persistent player action when clicked mid-stagger/downed
var _active_parry_guard_t := 0.0            # Active manual parry stance window when pressed before enemy swing
var _combat_log_lines: Array[String] = []

# Live 3D Impact VFX & Fighter Flash state
var _active_vfx: Array[Dictionary] = []
var _flash_a := {"t": 0.0, "dur": 0.2, "col": Color.WHITE}
var _flash_b := {"t": 0.0, "dur": 0.2, "col": Color.WHITE}

# Kenshi+ Combat HUD widgets
var _preset_opt: OptionButton
var _fa_opt: OptionButton
var _fb_opt: OptionButton
var _stance_btns: Array[Button] = []
var _slot_btns: Array[Button] = []
var _pause_btn: Button
var _auto_btn: Button
var _sfx_btn: Button
var _btn_strike: Button
var _btn_kick: Button
var _btn_sweep: Button
var _btn_parry: Button
var _btn_dodge: Button
var _banner_panel: PanelContainer
var _banner_sb: StyleBoxFlat
var _banner_title_lbl: Label
var _banner_sub_lbl: Label
var _outcome_badge_lbl: Label
var _log_lbl: Label
var _card_a: Dictionary = {}
var _card_b: Dictionary = {}

# Knockout ("K.O.!") center-screen banner & bout state
var _ko_panel: PanelContainer = null
var _ko_title_lbl: Label = null
var _ko_sub_lbl: Label = null
var _ko_hint_lbl: Label = null
var _ko_active: bool = false
var _ko_timer: float = 0.0
var _ko_loser_is_a: bool = false
var _zone_rng := RandomNumberGenerator.new()

static var _sweep_anim_cache: Dictionary = {}     # body_id -> Animation
static var _knockdown_anim_cache: Dictionary = {} # body_id -> Animation
static var _spear_anim_cache: Dictionary = {}     # body_id -> Dictionary[clip_name -> Animation]


func _ready() -> void:
	# Mandatory Showroom Default: Clean Showroom (`k_weather == Vector4.ZERO`)
	RenderingServer.global_shader_parameter_set("k_weather", Vector4.ZERO)
	current_weather_v4 = DebugViews.apply_weather(0, 1.0)
	weather_preset_idx = 0
	weather_intensity = 1.0

	_parse_launch_options()
	_stage()

	peoples = StudioData.load_merged_peoples()
	peoples_by_id = StudioData.build_peoples_by_id(peoples)
	props_all = StudioData.load_merged_props_list()

	_build_ui()
	if not has_pieces():
		if info_lbl != null:
			info_lbl.text = "The MakeHuman pieces are not in this checkout.\nThey are gitignored and built locally:\n  python3 core/charactermodels/tools/make_mpfb.py\n  python3 godot/tools/sync_core.py\nthen reopen the lab."
		return

	if _mode == "combat" or _init_tab_override == "combat":
		switch_studio_tab("combat", _active_preset)
		if _shot_path != "":
			_warmup_combat_for_shot()
	elif _init_tab_override != "":
		switch_studio_tab(_init_tab_override)
	else:
		switch_studio_tab("wardrobe")
	_apply_initial_entry_filters()


func _parse_launch_options() -> void:
	var args: PackedStringArray = OS.get_cmdline_args() + OS.get_cmdline_user_args()
	for raw: String in args:
		var a: String = raw.strip_edges()
		if a == "--monk-vs-monk" or a == "--preset=monk_vs_monk" or a == "--preset=monk-vs-monk":
			_mode = "combat"
			_init_tab_override = "combat"
			_active_preset = "monk_vs_monk"
		elif a.begins_with("--preset="):
			_mode = "combat"
			_init_tab_override = "combat"
			_active_preset = _clean_cli_val(a.trim_prefix("--preset=")).replace("-", "_")
		elif a.begins_with("--demo-action="):
			_mode = "combat"
			_init_tab_override = "combat"
			_demo_action = _clean_cli_val(a.trim_prefix("--demo-action="))
		elif a == "--mode=combat" or a == "--combat":
			_mode = "combat"
			_init_tab_override = "combat"
		elif a.begins_with("--user-preset-id="):
			_mode = "combat"
			_init_tab_override = "combat"
			_requested_user_preset_id = _clean_cli_val(a.trim_prefix("--user-preset-id="))
			if _active_preset == "monk_vs_monk":
				_active_preset = "player_preset_duel"
		elif a in ["--studio", "--wardrobe", "--cosmetic"]:
			_init_tab_override = "wardrobe"
		elif a in ["--anim", "--animation", "--posture"]:
			_init_tab_override = "anim"
		elif a in ["--arms", "--arsenal"]:
			_init_tab_override = "arms"
		elif a in ["--trade", "--jobs"]:
			_init_tab_override = "trade"
		elif a.begins_with("--people="):
			_init_people = _clean_cli_val(a.trim_prefix("--people="))
		elif a.begins_with("--tier="):
			_init_tier = _clean_cli_val(a.trim_prefix("--tier="))
		elif a.begins_with("--body="):
			_init_body = _clean_cli_val(a.trim_prefix("--body="))
		elif a.begins_with("--user-preset-id="):
			_mode = "combat"
			_init_tab_override = "combat"
			_requested_user_preset_id = _clean_cli_val(a.trim_prefix("--user-preset-id="))
			if _active_preset == "monk_vs_monk":
				_active_preset = "player_preset_duel"
		elif a.begins_with("--shot="):
			_shot_path = _clean_cli_val(a.trim_prefix("--shot="))

	cli_batch = CliBatchScript.new()
	var batch_cfg: Dictionary = cli_batch.parse_and_prepare(self, args)
	var cli_tab: String = String(batch_cfg.get("init_tab", ""))
	if cli_tab != "":
		_init_tab_override = cli_tab
		if cli_tab == "combat":
			_mode = "combat"

	var pe: Dictionary = KratorGalleryNav.pending_entry
	if not pe.is_empty():
		var pend_uid: String = String(pe.get("user_preset_id", "")).strip_edges()
		if pend_uid != "":
			_requested_user_preset_id = pend_uid
		var pend_preset: String = String(pe.get("preset", "")).strip_edges()
		var pend_tab: String = String(pe.get("tab", "")).strip_edges().to_lower()
		var pend_people: String = String(pe.get("people", "")).strip_edges()
		var pend_tier: String = String(pe.get("tier", "")).strip_edges()
		var pend_body: String = String(pe.get("body", "")).strip_edges()
		if pend_people != "":
			_init_people = pend_people
		if pend_tier != "":
			_init_tier = pend_tier
		if pend_body != "":
			_init_body = pend_body
		if pend_preset != "":
			_mode = "combat"
			_init_tab_override = "combat"
			_active_preset = pend_preset.replace("-", "_")
		elif pend_uid != "":
			_mode = "combat"
			_init_tab_override = "combat"
			_active_preset = "player_preset_duel"
		elif String(pe.get("mode", "")) == "combat":
			_mode = "combat"
			_init_tab_override = "combat"
		if pend_tab != "":
			_init_tab_override = pend_tab
			if pend_tab == "combat":
				_mode = "combat"


static func _clean_cli_val(s: String) -> String:
	return s.strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")


func _apply_initial_entry_filters() -> void:
	if _init_people == "" and _init_tier == "" and _init_body == "":
		return
	var b_use := _init_body if _init_body != "" else "mpfb_male"
	match active_tab:
		"wardrobe":
			if tab_wardrobe != null and _init_people != "":
				tab_wardrobe.select_culture_and_tier(_init_people, _init_tier, b_use)
				fig = tab_wardrobe.fig
		"arms":
			if tab_arsenal != null and _init_people != "":
				tab_arsenal.current_livery_people = _init_people
				tab_arsenal._populate_livery_tiers(_init_people)
				if _init_tier != "":
					tab_arsenal.current_livery_tier = _init_tier
				tab_arsenal._apply_livery_outfit()
		"trade":
			if tab_trade != null and _init_people != "":
				tab_trade.set_packaging_culture(_init_people)


static func has_pieces(body := "mpfb_male") -> bool:
	var base_glb := "%s/pieces/%s/base.glb" % [DIR, body]
	if ResourceLoader.exists(base_glb) or FileAccess.file_exists(base_glb):
		return true
	var d := DirAccess.open("%s/pieces/%s" % [DIR, body])
	return d != null or DirAccess.dir_exists_absolute("%s/pieces/%s" % [DIR, body])


# ---------------------------------------------------------------------------
# 3D Stage & Monastic Sparring Ring
# ---------------------------------------------------------------------------

func _stage() -> void:
	var we := WorldEnvironment.new()
	env_ref = Environment.new()
	var sky := Sky.new()
	psm_ref = ProceduralSkyMaterial.new()
	psm_ref.sky_top_color = Color(0.18, 0.22, 0.31)
	psm_ref.sky_horizon_color = Color(0.50, 0.44, 0.37)
	psm_ref.ground_horizon_color = Color(0.28, 0.25, 0.22)
	sky.sky_material = psm_ref
	env_ref.background_mode = Environment.BG_SKY
	env_ref.sky = sky
	env_ref.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env_ref.ambient_light_energy = 0.78
	env_ref.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env_ref
	add_child(we)

	key_light = DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-38, 34, 0)
	key_light.light_color = Color(1.0, 0.96, 0.89)
	key_light.light_energy = 1.65
	key_light.shadow_enabled = true
	add_child(key_light)

	rim_light = DirectionalLight3D.new()
	rim_light.rotation_degrees = Vector3(-22, -155, 0)
	rim_light.light_color = Color(0.76, 0.86, 1.0)
	rim_light.light_energy = 0.62
	add_child(rim_light)

	bounce_light = OmniLight3D.new()
	bounce_light.position = Vector3(0.0, 2.2, 2.2)
	bounce_light.light_color = Color(1.0, 0.88, 0.72)
	bounce_light.light_energy = 0.45
	bounce_light.omni_range = 10.5
	add_child(bounce_light)

	floor_mi = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 5.4
	cyl.bottom_radius = 5.5
	cyl.radial_segments = 64
	cyl.height = 0.04
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.29, 0.25, 0.20)
	fm.roughness = 0.86
	cyl.material = fm
	floor_mi.mesh = cyl
	floor_mi.position.y = -0.02
	add_child(floor_mi)

	ring_root = _build_combat_sparring_ring()
	ring_root.visible = false
	add_child(ring_root)

	lab_root = Node3D.new()
	lab_root.name = "WardrobeStageRoot"
	add_child(lab_root)

	anim_root = Node3D.new()
	anim_root.name = "AnimLineupStageRoot"
	anim_root.visible = false
	add_child(anim_root)

	arms_root = Node3D.new()
	arms_root.name = "ArsenalStageRoot"
	arms_root.visible = false
	add_child(arms_root)

	combat_root = Node3D.new()
	combat_root.name = "CombatRoot"
	combat_root.visible = false
	add_child(combat_root)

	vfx_root = Node3D.new()
	vfx_root.name = "CombatVfxRoot"
	combat_root.add_child(vfx_root)

	trade_root = Node3D.new()
	trade_root.name = "TradeStageRoot"
	trade_root.visible = false
	add_child(trade_root)

	cam = Camera3D.new()
	cam.fov = 39.0
	add_child(cam)
	cam.current = true
	_place_cam()

	DebugViews.apply_lighting_preset(
		0, env_ref, psm_ref, key_light, rim_light, bounce_light, get_viewport(), Vector4.ZERO
	)


func _build_combat_sparring_ring() -> Node3D:
	var r := Node3D.new()
	r.name = "MonasticSparringRing"

	var outer_mi := MeshInstance3D.new()
	var outer_cyl := CylinderMesh.new()
	outer_cyl.top_radius = 4.15
	outer_cyl.bottom_radius = 4.30
	outer_cyl.height = 0.08
	outer_cyl.radial_segments = 48
	var m_stone := StandardMaterial3D.new()
	m_stone.albedo_color = Color(0.24, 0.23, 0.22)
	m_stone.roughness = 0.86
	outer_cyl.material = m_stone
	outer_mi.mesh = outer_cyl
	outer_mi.position.y = -0.042
	r.add_child(outer_mi)

	var inner_mi := MeshInstance3D.new()
	var inner_cyl := CylinderMesh.new()
	inner_cyl.top_radius = 3.55
	inner_cyl.bottom_radius = 3.58
	inner_cyl.height = 0.024
	inner_cyl.radial_segments = 48
	var m_court := StandardMaterial3D.new()
	m_court.albedo_color = Color(0.34, 0.30, 0.25)
	m_court.roughness = 0.78
	inner_cyl.material = m_court
	inner_mi.mesh = inner_cyl
	inner_mi.position.y = -0.012
	r.add_child(inner_mi)

	var m_brass := StandardMaterial3D.new()
	m_brass.albedo_color = Color(0.76, 0.58, 0.24)
	m_brass.metallic = 0.72
	m_brass.roughness = 0.34

	for rad in [2.95, 0.92]:
		var t_mi := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = rad - 0.025
		torus.outer_radius = rad + 0.025
		torus.rings = 48
		torus.ring_segments = 12
		torus.material = m_brass
		t_mi.mesh = torus
		t_mi.position.y = 0.002
		r.add_child(t_mi)

	var m_brazier := StandardMaterial3D.new()
	m_brazier.albedo_color = Color(0.20, 0.16, 0.13)
	m_brazier.metallic = 0.45
	m_brazier.roughness = 0.55
	var m_ember := StandardMaterial3D.new()
	m_ember.albedo_color = Color(1.0, 0.52, 0.14)
	m_ember.emission_enabled = true
	m_ember.emission = Color(1.0, 0.46, 0.10)
	m_ember.emission_energy_multiplier = 2.4

	for sx in [-2.45, 2.45]:
		var ped := MeshInstance3D.new()
		var pc := CylinderMesh.new()
		pc.top_radius = 0.22
		pc.bottom_radius = 0.28
		pc.height = 0.72
		pc.material = m_brazier
		ped.mesh = pc
		ped.position = Vector3(sx, 0.36, -2.15)
		r.add_child(ped)

		var ember := MeshInstance3D.new()
		var es := SphereMesh.new()
		es.radius = 0.16
		es.height = 0.18
		es.material = m_ember
		ember.mesh = es
		ember.position = Vector3(sx, 0.75, -2.15)
		r.add_child(ember)

		var fl := OmniLight3D.new()
		fl.position = Vector3(sx, 1.05, -2.15)
		fl.light_color = Color(1.0, 0.62, 0.26)
		fl.light_energy = 0.85
		fl.omni_range = 5.5
		r.add_child(fl)

	return r


func _place_cam() -> void:
	if cam == null:
		return
	var off := Vector3(sin(_yaw) * cos(_pitch), -sin(_pitch), cos(_yaw) * cos(_pitch)) * _dist
	var focus_pt := _target + _cam_punch
	cam.look_at_from_position(focus_pt + off, focus_pt, Vector3.UP)


# ---------------------------------------------------------------------------
# UI Construction (Lab Panel + Kenshi+ Tactical Combat HUD)
# ---------------------------------------------------------------------------

static func _nofocus(c: Control) -> Control:
	c.focus_mode = Control.FOCUS_NONE
	return c


func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)

	_studio_ui_root = Control.new()
	_studio_ui_root.name = "StudioUIRoot"
	_studio_ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_studio_ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(_studio_ui_root)

	# --- Shared Top Bar Across All 5 Tabs (`y = 4..46`) ---
	_topbar_panel = PanelContainer.new()
	_topbar_panel.name = "StudioTopBar"
	_topbar_panel.anchor_left = 0.0
	_topbar_panel.anchor_right = 1.0
	_topbar_panel.anchor_top = 0.0
	_topbar_panel.anchor_bottom = 0.0
	_topbar_panel.offset_left = 10
	_topbar_panel.offset_right = -10
	_topbar_panel.offset_top = 4
	_topbar_panel.offset_bottom = 46
	_topbar_panel.add_theme_stylebox_override(
		"panel",
		KratorHostUI._box_style(Color(0.082, 0.070, 0.052, 0.94), Color(0.52, 0.39, 0.24, 0.90), 6, 8, 5)
	)
	_studio_ui_root.add_child(_topbar_panel)

	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 5)
	_topbar_panel.add_child(top_hb)

	var bg := _nofocus(KratorHostUI._make_btn("← Gallery (F2)", "Return to Krator Worlds Gallery / Demo Hub (F2 / Esc)")) as Button
	bg.add_theme_color_override("font_color", Color(1.0, 0.90, 0.58))
	bg.add_theme_stylebox_override(
		"normal",
		KratorHostUI._box_style(Color(0.22, 0.15, 0.07, 0.96), Color(0.84, 0.64, 0.26, 0.96), 5, 10, 4)
	)
	bg.pressed.connect(_return_to_launcher_or_gallery)
	top_hb.add_child(bg)

	_title_lbl = Label.new()
	_title_lbl.text = "STUDIO"
	_title_lbl.add_theme_font_size_override("font_size", 11)
	_title_lbl.add_theme_color_override("font_color", Color(0.94, 0.82, 0.52))
	top_hb.add_child(_title_lbl)

	_tab_btns.clear()
	for t_meta: Dictionary in STUDIO_TABS:
		var tid: String = String(t_meta["id"])
		var tlbl: String = String(t_meta["label"])
		var tb := _nofocus(KratorHostUI._make_btn(tlbl, "Switch Studio Tab: " + tlbl, true)) as Button
		tb.custom_minimum_size = Vector2(106, 0)
		var captured_tid: String = tid
		tb.pressed.connect(func(): switch_studio_tab(captured_tid))
		top_hb.add_child(tb)
		_tab_btns[tid] = tb

	if FileAccess.file_exists("res://character_creator.tscn"):
		var cc_btn := _nofocus(KratorHostUI._make_btn("Creator", "Open the 3D Character Creator to customize your own Adventurer preset")) as Button
		cc_btn.add_theme_color_override("font_color", Color(1.0, 0.90, 0.54))
		cc_btn.pressed.connect(func():
			KratorGalleryNav.open_entry(get_tree(), {
				"id": "lab:character_creator",
				"name": "Character Creator",
				"scene": "res://character_creator.tscn",
			})
		)
		top_hb.add_child(cc_btn)

	var top_spacer := Control.new()
	top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hb.add_child(top_spacer)

	# Weather Preset (`Clean Showroom k_weather=0` default) + Intensity Slider
	var w_lbl := KratorHostUI._tag_lbl("Weather:")
	top_hb.add_child(w_lbl)
	_weather_opt = OptionButton.new()
	_weather_opt.custom_minimum_size = Vector2(124, 0)
	_weather_opt.clip_text = true
	_weather_opt.focus_mode = Control.FOCUS_NONE
	KratorHostUI._style_btn(_weather_opt)
	for wp: Dictionary in DebugViews.WEATHER_PRESETS:
		_weather_opt.add_item(String(wp["label"]))
	_weather_opt.select(0)
	_weather_opt.item_selected.connect(func(idx: int): set_weather_preset(idx, weather_intensity))
	top_hb.add_child(_weather_opt)

	_weather_slider = HSlider.new()
	_weather_slider.min_value = 0.0
	_weather_slider.max_value = 1.25
	_weather_slider.step = 0.05
	_weather_slider.value = 1.0
	_weather_slider.custom_minimum_size = Vector2(58, 0)
	_weather_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_weather_slider.tooltip_text = "Weather Intensity Multiplier (0.0 .. 1.25)"
	_weather_slider.focus_mode = Control.FOCUS_NONE
	_weather_slider.value_changed.connect(func(v_int: float): set_weather_preset(weather_preset_idx, v_int))
	top_hb.add_child(_weather_slider)

	# Lighting / KratorLook Stage Switcher
	var l_lbl := KratorHostUI._tag_lbl("Light:")
	top_hb.add_child(l_lbl)
	_light_opt = OptionButton.new()
	_light_opt.custom_minimum_size = Vector2(120, 0)
	_light_opt.clip_text = true
	_light_opt.focus_mode = Control.FOCUS_NONE
	KratorHostUI._style_btn(_light_opt)
	for lp: Dictionary in DebugViews.LIGHTING_PRESETS:
		_light_opt.add_item(String(lp["label"]))
	_light_opt.select(0)
	_light_opt.item_selected.connect(func(idx: int): set_lighting_preset(idx))
	top_hb.add_child(_light_opt)

	# Debug View Mode (`PBR`, `RGB Layer Audit`, `Normals`, `ORM`, `Edge Bevel`, `Wireframe`)
	var d_lbl := KratorHostUI._tag_lbl("View:")
	top_hb.add_child(d_lbl)
	_debug_opt = OptionButton.new()
	_debug_opt.custom_minimum_size = Vector2(126, 0)
	_debug_opt.clip_text = true
	_debug_opt.focus_mode = Control.FOCUS_NONE
	KratorHostUI._style_btn(_debug_opt)
	for dlbl: String in DebugViews.DEBUG_MODE_LABELS:
		_debug_opt.add_item(dlbl)
	_debug_opt.select(0)
	_debug_opt.item_selected.connect(func(idx: int): set_debug_view_mode(idx))
	top_hb.add_child(_debug_opt)

	# R as a button: a new seed in the anim, arms and trade tabs (the wardrobe rolls a stranger, combat resets the duel)
	var roll_btn := _nofocus(KratorHostUI._make_btn("Roll (R)", "A new roll in this tab (R): a new seed; in the wardrobe a stranger, in combat the duel reset")) as Button
	roll_btn.pressed.connect(_roll)
	top_hb.add_child(roll_btn)

	_btn_insp = _nofocus(KratorHostUI._make_btn("Inspect", "Hover figure to inspect body, outfit, stats & clip status (I)", true)) as Button
	_btn_insp.toggled.connect(func(on: bool):
		_inspect_on = on
		if not on and _tip_panel != null:
			_tip_panel.visible = false
	)
	top_hb.add_child(_btn_insp)

	var shot_btn := _nofocus(KratorHostUI._make_btn("Shot", "Capture high-res PNG screenshot of viewport to user://screenshots/")) as Button
	shot_btn.add_theme_color_override("font_color", Color(0.66, 0.96, 0.78))
	shot_btn.pressed.connect(_save_quick_screenshot)
	top_hb.add_child(_shot_btn_ref(shot_btn))

	_quick_shot_lbl = Label.new()
	_quick_shot_lbl.visible = false
	_quick_shot_lbl.anchor_left = 1.0
	_quick_shot_lbl.anchor_right = 1.0
	_quick_shot_lbl.offset_left = -420
	_quick_shot_lbl.offset_right = -14
	_quick_shot_lbl.offset_top = 50
	_quick_shot_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_quick_shot_lbl.add_theme_font_size_override("font_size", 11)
	_quick_shot_lbl.add_theme_color_override("font_color", Color(0.66, 0.98, 0.76))
	_studio_ui_root.add_child(_quick_shot_lbl)

	_tip_panel = PanelContainer.new()
	_tip_panel.visible = false
	_tip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip_panel.add_theme_stylebox_override("panel", KratorHostUI._box_style(Color(0.065, 0.062, 0.052, 0.94), Color(0.52, 0.84, 0.96, 0.92), 5, 9, 6))
	_tip_lbl = Label.new()
	_tip_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip_lbl.add_theme_font_size_override("font_size", 11)
	_tip_lbl.add_theme_color_override("font_color", Color(0.95, 0.96, 0.98))
	_tip_panel.add_child(_tip_lbl)
	ui_layer.add_child(_tip_panel)

	# Legacy hidden compatibility box so existing callers never touch null controls
	_mode_btn = Button.new()
	_mode_btn.visible = false
	_lab_box = VBoxContainer.new()
	_lab_box.visible = false
	_studio_ui_root.add_child(_lab_box)
	body_opt = _row(_lab_box, "Body:")
	for b in BODIES:
		body_opt.add_item(b)
	people_opt = _row(_lab_box, "People:")
	for p in peoples:
		people_opt.add_item(str((p as Dictionary).get("name", (p as Dictionary).get("id", "?"))))
	clip_opt = _row(_lab_box, "Clip:")
	info_lbl = KratorHostUI._tag_lbl("")
	_lab_box.add_child(info_lbl)

	# --- Tab 4: Kenshi+ Combat Control Panel (`top=52 .. bottom=-232` so zero overlap with Fighter Card A!) ---
	_combat_panel = PanelContainer.new()
	_combat_panel.name = "CombatControlPanel"
	_combat_panel.visible = false
	_combat_panel.anchor_left = 0.0
	_combat_panel.anchor_right = 0.0
	_combat_panel.anchor_top = 0.0
	_combat_panel.anchor_bottom = 1.0
	_combat_panel.offset_left = 10
	_combat_panel.offset_right = 342
	_combat_panel.offset_top = 52
	_combat_panel.offset_bottom = -232
	_combat_panel.add_theme_stylebox_override(
		"panel",
		KratorHostUI._box_style(Color(0.086, 0.075, 0.056, 0.93), Color(0.46, 0.34, 0.22, 0.88), 6, 8, 7)
	)
	_studio_ui_root.add_child(_combat_panel)

	var combat_sc := ScrollContainer.new()
	combat_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	combat_sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	combat_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_combat_panel.add_child(combat_sc)

	_combat_box = VBoxContainer.new()
	_combat_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_combat_box.add_theme_constant_override("separation", 5)
	combat_sc.add_child(_combat_box)

	_preset_opt = _row(_combat_box, "Preset:", 236)
	_fa_opt = _row(_combat_box, "Monk A:", 236)
	_fb_opt = _row(_combat_box, "Monk B:", 236)
	_refresh_combat_rosters()
	_preset_opt.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < _combat_presets_all.size():
			_apply_combat_preset(String(_combat_presets_all[idx]["id"]))
	)
	_fa_opt.item_selected.connect(func(_i: int): _rebuild_combat_pair_from_selectors())
	_fb_opt.item_selected.connect(func(_i: int): _rebuild_combat_pair_from_selectors())

	# Stance bar for Fighter A
	var st_row := HBoxContainer.new()
	st_row.add_theme_constant_override("separation", 4)
	_combat_box.add_child(st_row)
	var st_lbl := KratorHostUI._tag_lbl("Stance:")
	st_lbl.custom_minimum_size = Vector2(52, 0)
	st_row.add_child(st_lbl)
	_stance_btns.clear()
	for sm in STANCE_META:
		var sb := _nofocus(KratorHostUI._make_btn(String(sm["short"]), String(sm["tip"]), true)) as Button
		sb.custom_minimum_size = Vector2(48, 0)
		var st_enum: KCombatBrain.Stance = sm["stance"]
		sb.pressed.connect(func(): _set_fighter_a_stance(st_enum))
		st_row.add_child(sb)
		_stance_btns.append(sb)

	# Squad Attack Slots & RTWP Pause
	var sl_row := HBoxContainer.new()
	sl_row.add_theme_constant_override("separation", 4)
	_combat_box.add_child(sl_row)
	var sl_lbl := KratorHostUI._tag_lbl("Slots:")
	sl_lbl.custom_minimum_size = Vector2(52, 0)
	sl_row.add_child(sl_lbl)
	_slot_btns.clear()
	for cap in [1, 2, 3]:
		var cb := _nofocus(KratorHostUI._make_btn("%dx" % cap, "Max simultaneous melee Attack Slots per defender (%d)" % cap, true)) as Button
		cb.custom_minimum_size = Vector2(36, 0)
		var c_val: int = cap
		cb.pressed.connect(func(): _set_attack_slots(c_val))
		sl_row.add_child(cb)
		_slot_btns.append(cb)

	_pause_btn = _nofocus(KratorHostUI._make_btn("RTWP Pause", "Toggle Real-Time-with-Pause tactical command queue (Space)", true)) as Button
	_pause_btn.toggled.connect(func(on: bool):
		if combat_director != null:
			combat_director.set_tactical_pause(on)
			_sync_combat_hud()
	)
	sl_row.add_child(_pause_btn)

	# Instant-Response Manual Offense & Defense Buttons
	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 4)
	_combat_box.add_child(act_row)

	_btn_strike = _nofocus(KratorHostUI._make_btn("Strike (J)", "Execute fast palm/hook combo or two-handed Spear Thrust immediately!")) as Button
	_btn_strike.pressed.connect(func(): _trigger_manual_move("strike"))
	act_row.add_child(_btn_strike)

	_btn_kick = _nofocus(KratorHostUI._make_btn("Kick (U)", "Execute high Roundhouse Kick or lunging weapon strike immediately!")) as Button
	_btn_kick.pressed.connect(func(): _trigger_manual_move("kick"))
	act_row.add_child(_btn_kick)

	_btn_sweep = _nofocus(KratorHostUI._make_btn("Sweep (L)", "Drop into a deep 130° spinning Low Leg Sweep knockdown!")) as Button
	_btn_sweep.add_theme_color_override("font_color", Color(1.0, 0.86, 0.50))
	_btn_sweep.pressed.connect(func(): _trigger_manual_move("sweep"))
	act_row.add_child(_btn_sweep)

	var def_row := HBoxContainer.new()
	def_row.add_theme_constant_override("separation", 4)
	_combat_box.add_child(def_row)

	_btn_parry = _nofocus(KratorHostUI._make_btn("Timed Parry (F)", "Deflect incoming blow for 0 Poise + Riposte, or raise active Parry Guard!")) as Button
	_btn_parry.add_theme_color_override("font_color", Color(0.60, 0.94, 1.0))
	_btn_parry.pressed.connect(func(): _trigger_manual_move("parry"))
	def_row.add_child(_btn_parry)

	_btn_dodge = _nofocus(KratorHostUI._make_btn("Evade / Dodge (D)", "Slip incoming attack with lateral wind-step + Riposte!")) as Button
	_btn_dodge.add_theme_color_override("font_color", Color(0.72, 0.88, 1.0))
	_btn_dodge.pressed.connect(func(): _trigger_manual_move("dodge"))
	def_row.add_child(_btn_dodge)

	var rst_btn := _nofocus(KratorHostUI._make_btn("Reset (R)", "Restore full 7-limb HP, Poise, Focus & restart bout")) as Button
	rst_btn.pressed.connect(_reset_combat_duel)
	def_row.add_child(rst_btn)

	var opt_row := HBoxContainer.new()
	opt_row.add_theme_constant_override("separation", 5)
	_combat_box.add_child(opt_row)
	_auto_btn = _nofocus(KratorHostUI._make_btn("Auto-Bout: ON", "Automatically choreograph continuous Kenshi+ exchanges (pauses automatically when you click moves!)", true)) as Button
	_auto_btn.set_pressed_no_signal(true)
	_auto_btn.toggled.connect(func(on: bool):
		_auto_bout = on
		_auto_btn.text = "Auto-Bout: ON" if on else "Auto-Bout: OFF"
	)
	opt_row.add_child(_auto_btn)

	_sfx_btn = _nofocus(KratorHostUI._make_btn("SFX: ON", "Toggle combat impact, block, parry & dodge audio cues", true)) as Button
	_sfx_btn.set_pressed_no_signal(true)
	_sfx_btn.toggled.connect(func(on: bool):
		_sfx_on = on
		if combat_audio != null:
			combat_audio.enabled = on
		_sfx_btn.text = "SFX: ON" if on else "SFX: OFF"
	)
	opt_row.add_child(_sfx_btn)

	_combat_box.add_child(KratorHostUI._tag_lbl("J: Strike | U: Kick | L: Sweep | F: Parry | D: Dodge"))

	# Custom Cross-Culture, 4-Arm Giant & Extraplanar Matchup Selectors
	tab_combat = TabCombatScript.new()
	tab_combat.setup(self, _combat_box, peoples, props_all)

	# --- Full-Viewport Kenshi+ Overlay (Top Banner, 7-Limb Fighter Cards & Exchange Log) ---
	_build_combat_overlay()

	# --- Instantiate Tabs 1, 2, 3, and 5 Sub-Controllers ---
	tab_wardrobe = TabWardrobeScript.new()
	tab_wardrobe.setup(self, lab_root, _studio_ui_root, peoples, props_all)
	tab_wardrobe.set_active(false)

	tab_anim = TabAnimScript.new()
	tab_anim.setup(self, anim_root, _studio_ui_root, peoples)
	tab_anim.set_active(false)

	tab_arsenal = TabArsenalScript.new()
	tab_arsenal.setup(self, arms_root, _studio_ui_root, peoples, props_all)
	tab_arsenal.set_active(false)

	tab_trade = TabTradeScript.new()
	tab_trade.setup(self, trade_root, _studio_ui_root, peoples, props_all)
	tab_trade.set_active(false)


static func _shot_btn_ref(b: Button) -> Button:
	return b


func _build_combat_overlay() -> void:
	_combat_hud_root = Control.new()
	_combat_hud_root.visible = false
	_combat_hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_combat_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_studio_ui_root.add_child(_combat_hud_root)

	_banner_panel = PanelContainer.new()
	_banner_panel.anchor_left = 0.56
	_banner_panel.anchor_right = 0.56
	_banner_panel.anchor_top = 0.0
	_banner_panel.anchor_bottom = 0.0
	_banner_panel.offset_left = -265
	_banner_panel.offset_right = 265
	_banner_panel.offset_top = 52
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_sb = KratorHostUI._box_style(Color(0.082, 0.070, 0.054, 0.92), Color(0.78, 0.58, 0.26, 0.92), 6, 14, 7) as StyleBoxFlat
	_banner_panel.add_theme_stylebox_override("panel", _banner_sb)
	_combat_hud_root.add_child(_banner_panel)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 2)
	bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.add_child(bv)

	_banner_title_lbl = Label.new()
	_banner_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_title_lbl.text = "KENSHI+ TACTICAL COMBAT — MONK VS MONK"
	_banner_title_lbl.add_theme_font_size_override("font_size", 13)
	_banner_title_lbl.add_theme_color_override("font_color", Color(0.98, 0.86, 0.54))
	bv.add_child(_banner_title_lbl)

	_outcome_badge_lbl = Label.new()
	_outcome_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_outcome_badge_lbl.text = "READY · CLICK STRIKE / SWEEP / PARRY OR WATCH AUTO-BOUT"
	_outcome_badge_lbl.add_theme_font_size_override("font_size", 13)
	_outcome_badge_lbl.add_theme_color_override("font_color", Color(0.96, 0.90, 0.68))
	bv.add_child(_outcome_badge_lbl)

	_banner_sub_lbl = Label.new()
	_banner_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_sub_lbl.text = "Paired Exchange · 7-Limb Health · Poise & Timed Parry Windows"
	_banner_sub_lbl.add_theme_font_size_override("font_size", 11)
	_banner_sub_lbl.add_theme_color_override("font_color", Color(0.84, 0.90, 0.96))
	bv.add_child(_banner_sub_lbl)

	_card_a = _create_fighter_card(true)
	_card_b = _create_fighter_card(false)

	var log_panel := PanelContainer.new()
	log_panel.anchor_left = 0.5
	log_panel.anchor_right = 0.5
	log_panel.anchor_top = 1.0
	log_panel.anchor_bottom = 1.0
	log_panel.offset_left = -225
	log_panel.offset_right = 225
	log_panel.offset_top = -118
	log_panel.offset_bottom = -12
	log_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	log_panel.add_theme_stylebox_override("panel", KratorHostUI._box_style(Color(0.068, 0.064, 0.054, 0.88), Color(0.42, 0.34, 0.23, 0.82), 6, 10, 6))
	_combat_hud_root.add_child(log_panel)

	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 2)
	log_panel.add_child(lv)
	var lh := Label.new()
	lh.text = "COMBAT EXCHANGE TELEMETRY"
	lh.add_theme_font_size_override("font_size", 10)
	lh.add_theme_color_override("font_color", Color(0.88, 0.76, 0.48))
	lv.add_child(lh)

	_log_lbl = Label.new()
	_log_lbl.text = ""
	_log_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_log_lbl.add_theme_font_size_override("font_size", 10)
	_log_lbl.add_theme_color_override("font_color", Color(0.88, 0.90, 0.92))
	lv.add_child(_log_lbl)

	# --- Dramatic Center-Screen "K.O.!" Emblem & Rematch Banner ---
	_ko_panel = PanelContainer.new()
	_ko_panel.visible = false
	_ko_panel.anchor_left = 0.56
	_ko_panel.anchor_right = 0.56
	_ko_panel.anchor_top = 0.23
	_ko_panel.anchor_bottom = 0.23
	_ko_panel.offset_left = -245
	_ko_panel.offset_right = 245
	_ko_panel.offset_top = -58
	_ko_panel.offset_bottom = 58
	_ko_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ko_sb := KratorHostUI._box_style(Color(0.085, 0.032, 0.030, 0.95), Color(1.0, 0.82, 0.28, 0.98), 10, 18, 12) as StyleBoxFlat
	ko_sb.set_border_width_all(3)
	_ko_panel.add_theme_stylebox_override("panel", ko_sb)
	_combat_hud_root.add_child(_ko_panel)

	var kv := VBoxContainer.new()
	kv.add_theme_constant_override("separation", 4)
	kv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ko_panel.add_child(kv)

	_ko_title_lbl = Label.new()
	_ko_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ko_title_lbl.text = "★  K. O. !  ★"
	_ko_title_lbl.add_theme_font_size_override("font_size", 38)
	_ko_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.34))
	_ko_title_lbl.add_theme_color_override("font_outline_color", Color(0.28, 0.04, 0.02, 0.98))
	_ko_title_lbl.add_theme_constant_override("outline_size", 8)
	kv.add_child(_ko_title_lbl)

	_ko_sub_lbl = Label.new()
	_ko_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ko_sub_lbl.text = ""
	_ko_sub_lbl.add_theme_font_size_override("font_size", 13)
	_ko_sub_lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.86))
	kv.add_child(_ko_sub_lbl)

	_ko_hint_lbl = Label.new()
	_ko_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ko_hint_lbl.text = ""
	_ko_hint_lbl.add_theme_font_size_override("font_size", 11)
	_ko_hint_lbl.add_theme_color_override("font_color", Color(0.96, 0.76, 0.56))
	kv.add_child(_ko_hint_lbl)


func _create_fighter_card(is_left: bool) -> Dictionary:
	var p := PanelContainer.new()
	p.anchor_top = 1.0
	p.anchor_bottom = 1.0
	if is_left:
		p.anchor_left = 0.0
		p.anchor_right = 0.0
		p.offset_left = 12
		p.offset_right = 342
	else:
		p.anchor_left = 1.0
		p.anchor_right = 1.0
		p.offset_left = -342
		p.offset_right = -12
	p.offset_top = -226
	p.offset_bottom = -12
	p.clip_contents = true
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var border_col := Color(0.82, 0.54, 0.24, 0.90) if is_left else Color(0.38, 0.72, 0.92, 0.90)
	p.add_theme_stylebox_override("panel", KratorHostUI._box_style(Color(0.078, 0.070, 0.056, 0.92), border_col, 6, 10, 7))
	_combat_hud_root.add_child(p)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 3)
	p.add_child(v)

	var top_r := HBoxContainer.new()
	v.add_child(top_r)
	var name_lbl := Label.new()
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.clip_text = true
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.58) if is_left else Color(0.72, 0.90, 1.0))
	top_r.add_child(name_lbl)

	var state_lbl := Label.new()
	state_lbl.add_theme_font_size_override("font_size", 11)
	state_lbl.add_theme_color_override("font_color", Color(0.95, 0.95, 0.98))
	top_r.add_child(state_lbl)

	var sub_lbl := Label.new()
	sub_lbl.clip_text = true
	sub_lbl.add_theme_font_size_override("font_size", 10)
	sub_lbl.add_theme_color_override("font_color", Color(0.78, 0.76, 0.70))
	v.add_child(sub_lbl)

	var skill_lbl := Label.new()
	skill_lbl.clip_text = true
	skill_lbl.add_theme_font_size_override("font_size", 10)
	skill_lbl.add_theme_color_override("font_color", Color(0.86, 0.88, 0.78))
	v.add_child(skill_lbl)

	# the animation the fighter is playing now, and the move it belongs to with its numbers (the owner, 2026-11-30)
	var anim_lbl := Label.new()
	anim_lbl.clip_text = true
	anim_lbl.add_theme_font_size_override("font_size", 10)
	anim_lbl.add_theme_color_override("font_color", Color(0.62, 0.86, 0.98))
	v.add_child(anim_lbl)
	var move_lbl := Label.new()
	move_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	move_lbl.custom_minimum_size = Vector2(0.0, 26.0)
	move_lbl.add_theme_font_size_override("font_size", 10)
	move_lbl.add_theme_color_override("font_color", Color(0.98, 0.84, 0.56))
	v.add_child(move_lbl)

	var gauge_row := HBoxContainer.new()
	gauge_row.add_theme_constant_override("separation", 8)
	v.add_child(gauge_row)
	var poise_bar := _make_mini_bar(gauge_row, "Poise", Color(0.90, 0.68, 0.20), 148)
	var focus_bar := _make_mini_bar(gauge_row, "Focus", Color(0.28, 0.72, 0.92), 148)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 3)
	v.add_child(grid)

	var limb_widgets := {}
	for lm in LIMB_ORDER:
		var lkey := String(lm["key"])
		limb_widgets[lkey] = _make_mini_bar(grid, String(lm["short"]), Color(0.32, 0.78, 0.42), 148)

	return {
		"panel": p,
		"name_lbl": name_lbl,
		"state_lbl": state_lbl,
		"sub_lbl": sub_lbl,
		"skill_lbl": skill_lbl,
		"anim_lbl": anim_lbl,
		"move_lbl": move_lbl,
		"poise": poise_bar,
		"focus": focus_bar,
		"limbs": limb_widgets,
	}


func _make_mini_bar(parent: Control, label_txt: String, fill_col: Color, total_w: float) -> Dictionary:
	var hb := HBoxContainer.new()
	hb.custom_minimum_size = Vector2(total_w, 15)
	hb.add_theme_constant_override("separation", 4)
	parent.add_child(hb)

	var lbl := Label.new()
	lbl.text = label_txt
	lbl.custom_minimum_size = Vector2(46, 0)
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", Color(0.86, 0.85, 0.80))
	hb.add_child(lbl)

	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.value = 100.0
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.custom_minimum_size = Vector2(58, 11)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.14, 0.13, 0.12, 0.95)
	bg_sb.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("background", bg_sb)

	var fg_sb := StyleBoxFlat.new()
	fg_sb.bg_color = fill_col
	fg_sb.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("fill", fg_sb)
	hb.add_child(bar)

	var val_lbl := Label.new()
	val_lbl.text = "100"
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_lbl.custom_minimum_size = Vector2(28, 0)
	val_lbl.add_theme_font_size_override("font_size", 10)
	val_lbl.add_theme_color_override("font_color", Color(0.92, 0.93, 0.95))
	hb.add_child(val_lbl)

	return {"bar": bar, "fill": fg_sb, "val": val_lbl, "base_col": fill_col}


func _row(parent: Control, label: String, opt_w: float = 240.0) -> OptionButton:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	parent.add_child(h)
	var l := KratorHostUI._tag_lbl(label)
	l.custom_minimum_size = Vector2(52, 0)
	h.add_child(l)
	var o := OptionButton.new()
	o.custom_minimum_size = Vector2(opt_w, 0)
	o.focus_mode = Control.FOCUS_NONE
	KratorHostUI._style_btn(o)
	h.add_child(o)
	return o


# ---------------------------------------------------------------------------
# 5-Tab Studio Switching, Weather, Lighting, Debug Views & Camera Helpers
# ---------------------------------------------------------------------------

func _return_to_launcher_or_gallery() -> void:
	KratorGalleryNav.return_to_gallery(get_tree())


func _toggle_mode() -> void:
	if active_tab == "combat":
		switch_studio_tab("wardrobe")
	else:
		switch_studio_tab("combat", _active_preset if _active_preset != "" else "monk_vs_monk")


func _enter_lab_mode() -> void:
	switch_studio_tab("wardrobe")


func _enter_combat_mode(preset_id: String = "monk_vs_monk") -> void:
	switch_studio_tab("combat", preset_id)

func switch_studio_tab(tab_id: String, combat_preset: String = "") -> void:
	var norm_id: String = tab_id.strip_edges().to_lower()
	if norm_id in ["cosmetic", "lab", "studio", "characters"]:
		norm_id = "wardrobe"
	elif norm_id in ["animation", "posture"]:
		norm_id = "anim"
	elif norm_id in ["arsenal", "weapons"]:
		norm_id = "arms"
	elif norm_id in ["arena"]:
		norm_id = "combat"
	elif norm_id in ["jobs", "stations"]:
		norm_id = "trade"
	if not (norm_id in ["wardrobe", "anim", "arms", "combat", "trade"]):
		norm_id = "wardrobe"

	active_tab = norm_id
	_mode = "combat" if norm_id == "combat" else "lab"

	for k_v: Variant in _tab_btns.keys():
		var k_id: String = str(k_v)
		var btn: Button = _tab_btns[k_id] as Button
		if btn != null:
			var is_sel: bool = (k_id == norm_id)
			btn.set_pressed_no_signal(is_sel)
			btn.add_theme_color_override(
				"font_color",
				Color(1.0, 0.90, 0.56) if is_sel else Color(0.84, 0.86, 0.90)
			)

	if norm_id != "combat" and combat_director != null:
		combat_director.set_tactical_pause(true)

	# Show/hide stage roots & sub-controller UIs cleanly
	if tab_wardrobe != null:
		tab_wardrobe.set_active(norm_id == "wardrobe")
		fig = tab_wardrobe.fig
	if tab_anim != null:
		tab_anim.set_active(norm_id == "anim")
	if tab_arsenal != null:
		tab_arsenal.set_active(norm_id == "arms")
	if tab_trade != null:
		tab_trade.set_active(norm_id == "trade")

	var in_combat: bool = (norm_id == "combat")
	combat_root.visible = in_combat
	ring_root.visible = in_combat
	floor_mi.visible = not in_combat
	if _combat_panel != null:
		_combat_panel.visible = in_combat
	if _combat_box != null:
		_combat_box.visible = in_combat
	if _combat_hud_root != null:
		_combat_hud_root.visible = in_combat

	if in_combat:
		_ensure_combat_systems()
		if combat_preset != "":
			_active_preset = combat_preset
			_refresh_combat_rosters()
			_apply_combat_preset(_active_preset)
		elif fighter_a.is_empty() or fighter_b.is_empty():
			_refresh_combat_rosters()
			_apply_combat_preset(_active_preset if _active_preset != "" else "monk_vs_monk")
		else:
			combat_director.set_tactical_pause(false)
			if _pause_btn != null:
				_pause_btn.set_pressed_no_signal(false)
		cam.fov = 39.0
		_yaw = 0.12
		_pitch = -0.14
		_dist = 3.95
		_target = Vector3(-0.06, 0.86, 0.0)
		_place_cam()
	else:
		cam.fov = 39.0

	refresh_active_debug_mode()


func set_studio_camera(target_pt: Vector3, dist_m: float, yaw_rad: float, pitch_rad: float) -> void:
	_target = target_pt
	_dist = clampf(dist_m, 0.7, 40.0)
	_yaw = yaw_rad
	_pitch = clampf(pitch_rad, -1.2, 0.6)
	_cam_punch = Vector3.ZERO
	_place_cam()


func set_weather_preset(preset_idx: int, intensity: float = 1.0) -> void:
	weather_preset_idx = clampi(preset_idx, 0, DebugViews.WEATHER_PRESETS.size() - 1)
	weather_intensity = clampf(intensity, 0.0, 1.5)
	if _weather_opt != null and _weather_opt.selected != weather_preset_idx:
		_weather_opt.select(weather_preset_idx)
	if _weather_slider != null and absf(_weather_slider.value - weather_intensity) > 0.01:
		_weather_slider.set_value_no_signal(weather_intensity)
	current_weather_v4 = DebugViews.apply_weather(weather_preset_idx, weather_intensity)


func set_lighting_preset(preset_idx: int) -> void:
	lighting_preset_idx = clampi(preset_idx, 0, DebugViews.LIGHTING_PRESETS.size() - 1)
	if _light_opt != null and _light_opt.selected != lighting_preset_idx:
		_light_opt.select(lighting_preset_idx)
	DebugViews.apply_lighting_preset(
		lighting_preset_idx, env_ref, psm_ref, key_light, rim_light, bounce_light, get_viewport(), current_weather_v4
	)


func set_debug_view_mode(mode: int) -> void:
	debug_view_mode = clampi(mode, 0, DebugViews.DEBUG_MODE_LABELS.size() - 1)
	if _debug_opt != null and _debug_opt.selected != debug_view_mode:
		_debug_opt.select(debug_view_mode)
	refresh_active_debug_mode()


func refresh_active_debug_mode() -> void:
	DebugViews.apply_debug_mode_to_viewport_and_figures(get_viewport(), _active_tab_figures(), debug_view_mode)


func _active_tab_figures() -> Array:
	match active_tab:
		"wardrobe":
			return tab_wardrobe.get_active_figures() if tab_wardrobe != null else []
		"anim":
			return tab_anim.get_active_figures() if tab_anim != null else []
		"arms":
			return tab_arsenal.get_active_figures() if tab_arsenal != null else []
		"combat":
			var out: Array = []
			if not fighter_a.is_empty() and fighter_a.get("fig") != null:
				out.append(fighter_a["fig"])
			if not fighter_b.is_empty() and fighter_b.get("fig") != null:
				out.append(fighter_b["fig"])
			return out
		"trade":
			return tab_trade.get_active_figures() if tab_trade != null else []
	return []


func set_studio_chrome_visible(vis: bool) -> void:
	if _studio_ui_root != null:
		_studio_ui_root.visible = vis
	if not vis and _tip_panel != null:
		_tip_panel.visible = false


func spawn_custom_combat_pair(spec_a: Dictionary, spec_b: Dictionary) -> void:
	if active_tab != "combat":
		switch_studio_tab("combat")
	_ensure_combat_systems()
	if _banner_title_lbl != null:
		_banner_title_lbl.text = "KENSHI+ CUSTOM DUEL — %s VS %s" % [
			String(spec_a.get("name", "A")).to_upper(),
			String(spec_b.get("name", "B")).to_upper(),
		]
	_spawn_combat_pair(spec_a, spec_b)


func _save_quick_screenshot() -> void:
	var vp: Viewport = get_viewport()
	if vp == null or vp.get_texture() == null:
		return
	var img: Image = vp.get_texture().get_image()
	if img == null or img.is_empty():
		return
	var dir_abs: String = ProjectSettings.globalize_path("user://screenshots")
	DirAccess.make_dir_recursive_absolute(dir_abs)
	var stamp: String = Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var out_p: String = "%s/character_studio_%s_%s.png" % [dir_abs, active_tab, stamp]
	var err: int = img.save_png(out_p)
	if _quick_shot_lbl != null and err == OK:
		_quick_shot_lbl.text = "Saved PNG -> " + out_p.get_file()
		_quick_shot_lbl.visible = true
		_quick_shot_timer = 3.2


func _ensure_combat_systems() -> void:
	if combat_links == null:
		_zone_rng.seed = 0x5A0E7711
		combat_links = KCombatLinks.new()
		# Tune leg_sweep link timing to match our 130° low-crouch spinning leg sweep contact at t = 0.44 s!
		var sw_lnk := combat_links.get_link("leg_sweep")
		if not sw_lnk.is_empty():
			sw_lnk["clip"] = "leg_sweep_true"
			sw_lnk["hit_t"] = 0.44
			sw_lnk["hit_y"] = 0.20
			sw_lnk["dist_m"] = 1.12
			sw_lnk["focus_cost"] = 0.0
			sw_lnk["sweep"] = true
			combat_links._register_link(sw_lnk)

		# Tune spear_thrust & register spear_jab to launch seamlessly from low-at-the-side two-handed spear guard!
		var sp_lnk := combat_links.get_link("spear_thrust")
		if not sp_lnk.is_empty():
			sp_lnk["clip"] = "spear_thrust_low"
			sp_lnk["hit_t"] = 0.42
			sp_lnk["hit_y"] = 1.16
			sp_lnk["dist_m"] = 1.66
			sp_lnk["dmg_type"] = "pierce"
			sp_lnk["outcomes"]["parry"]["clips"] = ["spear_parry_2h", "parry"]
			sp_lnk["outcomes"]["perfect_parry"]["clips"] = ["spear_parry_2h", "parry"]
			combat_links._register_link(sp_lnk)

		combat_links._register_link(KCombatLinks._normalize_link({
			"attack": "spear_jab",
			"clip": "spear_quick_jab",
			"label": "Quick Spear Jab",
			"short": "Spear Jab",
			"style": "polearm",
			"skill_min": 0.0,
			"hit_t": 0.26,
			"hit_y": 1.20,
			"dist_m": 1.62,
			"base_dmg": 22.0,
			"poise_dmg": 16.0,
			"dmg_type": "pierce",
			"target_zone": "left_arm",
		}))

	if combat_director == null:
		combat_director = KCombatDirector.new(combat_links)
		combat_director.name = "KCombatDirector"
		combat_root.add_child(combat_director)
		combat_director.exchange_started.connect(_on_exchange_started)
		combat_director.exchange_reaction.connect(_on_exchange_reaction)
		combat_director.exchange_contact.connect(_on_exchange_contact)

	if combat_audio == null:
		combat_audio = KCombatAudio.new()
		combat_audio.name = "KCombatAudio"
		combat_root.add_child(combat_audio)
		combat_audio.bind_director(combat_director)
		for p3 in combat_audio._players:
			p3.unit_size = 10.0

	_ensure_synth_audio_layer()
	_set_attack_slots(combat_director.default_attack_slots)


# ---------------------------------------------------------------------------
# Procedural Crisp Audio Confirmation Layer (Hit / Cut / Sweep / Block / Parry / Dodge)
# ---------------------------------------------------------------------------

func _ensure_synth_audio_layer() -> void:
	if not _synth_streams.is_empty():
		return
	for i in 6:
		var sp := AudioStreamPlayer.new()
		sp.name = "ConfirmSfx_%d" % i
		sp.bus = &"Master"
		combat_root.add_child(sp)
		_synth_players.append(sp)

	_synth_streams["whoosh"] = _make_pcm_wav(0.15, func(t: float) -> float:
		var env := sin(PI * clampf(t / 0.15, 0.0, 1.0))
		var n := sin(t * 2100.0 + sin(t * 370.0) * 5.0) * 0.28 + sin(t * 620.0) * 0.18
		return n * env * 0.45
	)
	_synth_streams["hit_blunt"] = _make_pcm_wav(0.20, func(t: float) -> float:
		var env := exp(-t * 22.0)
		var sub := sin(TAU * lerpf(118.0, 40.0, clampf(t * 8.0, 0.0, 1.0)) * t) * 0.85
		var snap := sin(TAU * 920.0 * t + sin(t * 4300.0) * 3.0) * exp(-t * 65.0) * 0.55
		return clampf((sub + snap) * env, -1.0, 1.0)
	)
	_synth_streams["hit_cut"] = _make_pcm_wav(0.22, func(t: float) -> float:
		var sub := sin(TAU * lerpf(135.0, 48.0, clampf(t * 7.0, 0.0, 1.0)) * t) * exp(-t * 20.0) * 0.72
		var slice := sin(TAU * lerpf(2600.0, 780.0, clampf(t * 9.0, 0.0, 1.0)) * t + sin(t * 6100.0) * 2.2) * exp(-t * 32.0) * 0.58
		return clampf(sub + slice, -1.0, 1.0)
	)
	_synth_streams["sweep_slam"] = _make_pcm_wav(0.30, func(t: float) -> float:
		var swish := sin(TAU * 420.0 * t + sin(t * 1900.0) * 2.5) * exp(-t * 28.0) * 0.42
		var t2 := maxf(0.0, t - 0.05)
		var slam := sin(TAU * lerpf(88.0, 32.0, clampf(t2 * 6.0, 0.0, 1.0)) * t2) * exp(-t2 * 14.0) * (0.95 if t >= 0.05 else 0.0)
		return clampf(swish + slam, -1.0, 1.0)
	)
	_synth_streams["block"] = _make_pcm_wav(0.16, func(t: float) -> float:
		# Distinct dry hollow forearm/wood guard double-knock (completely distinct from flesh hit!)
		var env := exp(-t * 34.0)
		var knock := (sin(TAU * 265.0 * t) * 0.62 + sin(TAU * 438.0 * t) * 0.45 + sin(TAU * 810.0 * t) * 0.22) * env
		return clampf(knock, -1.0, 1.0)
	)
	_synth_streams["parry"] = _make_pcm_wav(0.34, func(t: float) -> float:
		# Crisp metallic / monastic bronze chime ring
		var ring := (sin(TAU * 1188.0 * t) * 0.50 + sin(TAU * 1782.0 * t) * 0.35 + sin(TAU * 2890.0 * t) * 0.22) * exp(-t * 11.5)
		var ping := sin(TAU * 3600.0 * t) * exp(-t * 48.0) * 0.35
		return clampf(ring + ping, -1.0, 1.0)
	)
	_synth_streams["perfect_parry"] = _make_pcm_wav(0.46, func(t: float) -> float:
		# Bright harmonic dual-bell shimmer for Perfect Parry -> Riposte!
		var ring := (sin(TAU * 1480.0 * t) * 0.52 + sin(TAU * 2220.0 * t) * 0.38 + sin(TAU * 3330.0 * t) * 0.26) * exp(-t * 8.2)
		return clampf(ring, -1.0, 1.0)
	)
	_synth_streams["dodge"] = _make_pcm_wav(0.20, func(t: float) -> float:
		# Airy cloth slip-whoosh rising then tapering cleanly
		var env := sin(PI * clampf(t / 0.20, 0.0, 1.0))
		var air := sin(TAU * lerpf(320.0, 880.0, t / 0.20) * t + sin(t * 4800.0) * 3.8) * 0.38
		return clampf(air * env, -1.0, 1.0)
	)
	_synth_streams["ko_gong"] = _make_pcm_wav(0.85, func(t: float) -> float:
		# Deep monastic temple gong + heavy knockout sub-impact!
		var boom := sin(TAU * lerpf(96.0, 34.0, clampf(t * 4.5, 0.0, 1.0)) * t) * exp(-t * 8.0) * 0.68
		var gong := (
			sin(TAU * 220.0 * t) * 0.48
			+ sin(TAU * 330.0 * t + sin(TAU * 5.5 * t) * 0.4) * 0.34
			+ sin(TAU * 554.37 * t) * 0.24
			+ sin(TAU * 880.0 * t) * 0.14 * exp(-t * 7.0)
		) * exp(-t * 3.2)
		return clampf(boom + gong, -1.0, 1.0)
	)


static func _make_pcm_wav(duration_s: float, sample_fn: Callable) -> AudioStreamWAV:
	var rate := 44100
	var count := maxi(1, int(round(duration_s * float(rate))))
	var pcm := PackedByteArray()
	pcm.resize(count * 2)
	for i in count:
		var t := float(i) / float(rate)
		var v := clampf(float(sample_fn.call(t)), -1.0, 1.0)
		var s16 := clampi(int(round(v * 30000.0)), -32767, 32767)
		pcm.encode_s16(i * 2, s16)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = pcm
	return wav


func _play_confirm_sfx(key: String, vol_db: float = -2.0, pitch: float = 1.0) -> void:
	if not _sfx_on or not _synth_streams.has(key) or _synth_players.is_empty():
		return
	var p := _synth_players[_synth_cursor % _synth_players.size()]
	_synth_cursor += 1
	p.stream = _synth_streams[key] as AudioStream
	p.volume_db = vol_db
	p.pitch_scale = pitch
	if p.is_inside_tree():
		p.play()


# ---------------------------------------------------------------------------
# Anatomically Exact Low-Crouch 130° Spinning Leg Sweep (`leg_sweep_true`)
# ---------------------------------------------------------------------------

static func _q_ax(ax: Vector3, deg: float) -> Quaternion:
	return Quaternion(ax.normalized(), deg_to_rad(deg))


static func _fk_pose_for_skel(skel_json: Dictionary, hips_delta: Vector3, fig_turns: Array) -> Dictionary:
	var J: Array = skel_json["joints"]
	var n := J.size()
	var name_to_idx := {}
	var local_r: Array[Quaternion] = []
	var local_t: Array[Vector3] = []
	for i in n:
		name_to_idx[String(J[i]["name"])] = i
		local_r.append(KChar._q(J[i]["r"]))
		local_t.append(KChar._v(J[i]["t"]))
	var hips_i: int = int(name_to_idx.get("Hips", 0))
	local_t[hips_i] += hips_delta * (local_t[hips_i].y / 1.004)          # (a man's, whose hips are 1.004 m up: a shorter body drops less)

	var compute_globals := func() -> Array:
		var gp_t: Array[Vector3] = []
		var gp_q: Array[Quaternion] = []
		gp_t.resize(n)
		gp_q.resize(n)
		for i in n:
			var p := int(J[i]["parent"])
			if p < 0:
				gp_t[i] = local_t[i]
				gp_q[i] = local_r[i]
			else:
				gp_t[i] = gp_t[p] + gp_q[p] * local_t[i]
				gp_q[i] = (gp_q[p] * local_r[i]).normalized()
		return [gp_t, gp_q]

	for step in fig_turns:
		var bname: String = step[0]
		if not name_to_idx.has(bname):
			continue
		var bi: int = int(name_to_idx[bname])
		var q_fig: Quaternion = step[1]
		var g: Array = compute_globals.call()
		var gp_q: Array[Quaternion] = g[1]
		var par := int(J[bi]["parent"])
		var pq: Quaternion = gp_q[par] if par >= 0 else Quaternion()
		local_r[bi] = (pq.inverse() * q_fig * pq * local_r[bi]).normalized()

	return {"local_r": local_r, "hips_pos": local_t[hips_i], "names": name_to_idx}


static func _get_or_build_sweep_anim(body_id: String, skel_json: Dictionary) -> Animation:
	if _sweep_anim_cache.has(body_id):
		return _sweep_anim_cache[body_id]

	var X := Vector3(1, 0, 0)
	var Y := Vector3(0, 1, 0)
	var Z := Vector3(0, 0, 1)

	# 6-keyframe martial-arts Low Spinning Leg Sweep:
	# Hips drop -0.52m into a deep ground crouch on planted LeftFoot while extended RightLeg scythes 130° across ankle height!
	var keyframes := [
		# k0 (t=0.00): Guard stance
		{"t": 0.00, "hips": Vector3(0.0, -0.06, 0.0), "turns": [
			["Hips", _q_ax(Y, -16.0)],
			["Spine", _q_ax(X, 12.0)],
			["LeftUpLeg", _q_ax(Y, 20.0) * _q_ax(X, -22.0)], ["LeftLeg", _q_ax(X, 34.0)], ["LeftFoot", _q_ax(X, -12.0)],
			["RightUpLeg", _q_ax(X, -18.0)], ["RightLeg", _q_ax(X, 30.0)], ["RightFoot", _q_ax(X, -12.0)],
			["LeftArm", _q_ax(X, -35.0) * _q_ax(Z, -18.0)], ["LeftForeArm", _q_ax(X, -65.0)],
			["RightArm", _q_ax(X, -35.0) * _q_ax(Z, 18.0)], ["RightForeArm", _q_ax(X, -70.0)],
		]},
		# k1 (t=0.18): Deep drop-crouch & chamber extended RightLeg wide right (-62° azimuth)
		{"t": 0.18, "hips": Vector3(0.05, -0.52, -0.04), "turns": [
			["Hips", _q_ax(Y, -38.0)],
			["Spine", _q_ax(Y, 16.0) * _q_ax(X, 28.0)],
			["Spine1", _q_ax(X, 14.0)],
			["LeftUpLeg", _q_ax(Y, 44.0) * _q_ax(X, -74.0)], ["LeftLeg", _q_ax(X, 120.0)], ["LeftFoot", _q_ax(X, -44.0)],
			["RightUpLeg", _q_ax(Y, -28.0) * _q_ax(X, -74.0)], ["RightLeg", _q_ax(X, 6.0)], ["RightFoot", _q_ax(Z, 26.0)],
			["LeftArm", _q_ax(X, 24.0) * _q_ax(Z, -14.0)], ["LeftForeArm", _q_ax(X, -14.0)],
			["RightArm", _q_ax(X, -52.0) * _q_ax(Y, 28.0)], ["RightForeArm", _q_ax(X, -78.0)],
		]},
		# k2 (t=0.31): Whipping low straight leg forward-right into the ankle zone!
		{"t": 0.31, "hips": Vector3(0.02, -0.53, 0.04), "turns": [
			["Hips", _q_ax(Y, -10.0)],
			["Spine", _q_ax(X, 25.0) * _q_ax(Z, 10.0)],
			["Spine1", _q_ax(X, 14.0)],
			["LeftUpLeg", _q_ax(Y, 16.0) * _q_ax(X, -75.0)], ["LeftLeg", _q_ax(X, 122.0)], ["LeftFoot", _q_ax(X, -45.0)],
			["RightUpLeg", _q_ax(Y, -14.0) * _q_ax(X, -76.0)], ["RightLeg", _q_ax(X, 4.0)], ["RightFoot", _q_ax(Z, 28.0)],
			["LeftArm", _q_ax(X, 30.0) * _q_ax(Z, -8.0)], ["LeftForeArm", _q_ax(X, -10.0)],
			["RightArm", _q_ax(X, -48.0) * _q_ax(Y, 34.0)], ["RightForeArm", _q_ax(X, -80.0)],
		]},
		# k3 (t=0.44): CONTACT APEX — Straight extended RightLeg slicing dead-center (+0.95m Z, y=0.14m) through opponent's shins!
		{"t": 0.44, "hips": Vector3(0.0, -0.53, 0.08), "turns": [
			["Hips", _q_ax(Y, 22.0)],
			["Spine", _q_ax(Y, -14.0) * _q_ax(X, 24.0) * _q_ax(Z, 14.0)],
			["Spine1", _q_ax(X, 14.0)],
			["LeftUpLeg", _q_ax(Y, -16.0) * _q_ax(X, -75.0)], ["LeftLeg", _q_ax(X, 122.0)], ["LeftFoot", _q_ax(X, -45.0)],
			["RightUpLeg", _q_ax(Y, -10.0) * _q_ax(X, -77.0)], ["RightLeg", _q_ax(X, 3.0)], ["RightFoot", _q_ax(Z, 28.0)],
			["LeftArm", _q_ax(X, 32.0) * _q_ax(Z, -6.0)], ["LeftForeArm", _q_ax(X, -8.0)],
			["RightArm", _q_ax(X, -45.0) * _q_ax(Y, 38.0)], ["RightForeArm", _q_ax(X, -82.0)],
		]},
		# k4 (t=0.63): Wide follow-through across to front-left (+68° azimuth)!
		{"t": 0.63, "hips": Vector3(-0.02, -0.45, 0.04), "turns": [
			["Hips", _q_ax(Y, 56.0)],
			["Spine", _q_ax(Y, -32.0) * _q_ax(X, 20.0)],
			["Spine1", _q_ax(X, 10.0)],
			["LeftUpLeg", _q_ax(Y, -50.0) * _q_ax(X, -68.0)], ["LeftLeg", _q_ax(X, 112.0)], ["LeftFoot", _q_ax(X, -40.0)],
			["RightUpLeg", _q_ax(Y, 12.0) * _q_ax(X, -72.0)], ["RightLeg", _q_ax(X, 18.0)], ["RightFoot", _q_ax(Z, 18.0)],
			["LeftArm", _q_ax(X, 14.0)], ["LeftForeArm", _q_ax(X, -24.0)],
			["RightArm", _q_ax(X, -40.0) * _q_ax(Y, 24.0)], ["RightForeArm", _q_ax(X, -72.0)],
		]},
		# k5 (t=0.92): Spring cleanly back up into martial-arts guard!
		{"t": 0.92, "hips": Vector3(0.0, -0.06, 0.0), "turns": [
			["Hips", _q_ax(Y, -14.0)],
			["Spine", _q_ax(X, 12.0)],
			["LeftUpLeg", _q_ax(Y, 18.0) * _q_ax(X, -20.0)], ["LeftLeg", _q_ax(X, 32.0)], ["LeftFoot", _q_ax(X, -12.0)],
			["RightUpLeg", _q_ax(X, -18.0)], ["RightLeg", _q_ax(X, 28.0)], ["RightFoot", _q_ax(X, -10.0)],
			["LeftArm", _q_ax(X, -35.0) * _q_ax(Z, -18.0)], ["LeftForeArm", _q_ax(X, -65.0)],
			["RightArm", _q_ax(X, -35.0) * _q_ax(Z, 18.0)], ["RightForeArm", _q_ax(X, -70.0)],
		]},
	]

	var solved: Array[Dictionary] = []
	for kf in keyframes:
		solved.append(_fk_pose_for_skel(skel_json, kf["hips"], kf["turns"]))

	var anim := Animation.new()
	anim.length = 0.92
	anim.loop_mode = Animation.LOOP_NONE

	var p_trk := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(p_trk, NodePath("Skeleton3D:Hips"))
	anim.track_set_interpolation_type(p_trk, Animation.INTERPOLATION_CUBIC)
	for ki in keyframes.size():
		anim.position_track_insert_key(p_trk, float(keyframes[ki]["t"]), solved[ki]["hips_pos"])

	var tracked_bones := [
		"Hips", "Spine", "Spine1", "Spine2", "Neck", "Head",
		"LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot",
		"LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand",
	]
	var nm_map: Dictionary = solved[0]["names"]
	for bname in tracked_bones:
		if not nm_map.has(bname):
			continue
		var bi: int = int(nm_map[bname])
		var r_trk := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(r_trk, NodePath("Skeleton3D:" + bname))
		anim.track_set_interpolation_type(r_trk, Animation.INTERPOLATION_CUBIC)
		for ki in keyframes.size():
			var lr: Array = solved[ki]["local_r"]
			anim.rotation_track_insert_key(r_trk, float(keyframes[ki]["t"]), lr[bi] as Quaternion)

	# (one foot goes under him as he drops, and he turns on its ball; the other sweeps)
	var bones := KCharPlanted.rig(skel_json)
	KCharPlanted.put_down(anim, bones, {"Left": [[0.0, 0.03, 0.0], [0.15, 0.66, 0.40, 0.5], [0.86, 0.92, 0.92]], "Right": [[0.0, 0.02, 0.0], [0.88, 0.92, 0.92]]})
	bones.free()
	_sweep_anim_cache[body_id] = anim
	return anim


static func _solve_spear_ik_keyframe(fg: KCharFigure, hips_delta: Vector3, body_turns: Array, r_grip_pos: Vector3, shaft_dir: Vector3) -> Dictionary:
	fg.rest_pose()
	var hips_i: int = fg.skeleton.find_bone("Hips")
	fg.skeleton.set_bone_pose_position(hips_i, KChar._v(fg.skel["joints"][hips_i]["t"]) + hips_delta)
	for step in body_turns:
		var bi: int = fg.skeleton.find_bone(String(step[0]))
		if bi >= 0:
			fg._turn(bi, step[1] as Quaternion)
	fg.skeleton.set_bone_pose_position(hips_i, fg.skeleton.get_bone_pose_position(hips_i) - Vector3(0.0, KCharPlanted.over_floor(fg.skeleton), 0.0))

	var r_arm: Array = fg.skel["hands"]["R"]["arm"]
	var r_up: int = int(r_arm[0])
	var r_fore: int = int(r_arm[1])
	var r_hand: int = int(r_arm[2])
	var gr_local: Transform3D = fg._grip_t("R")

	var y_ax: Vector3 = shaft_dir.normalized()
	var ref_z: Vector3 = Vector3(-0.85, -0.45, 0.25).normalized()
	var x_ax: Vector3 = y_ax.cross(ref_z).normalized()
	var z_ax: Vector3 = x_ax.cross(y_ax).normalized()
	var want_grip := Transform3D(Basis(x_ax, y_ax, z_ax), r_grip_pos)
	var hand_xf: Transform3D = want_grip * gr_local.affine_inverse()
	fg._reach_arm(r_up, r_fore, r_hand, hand_xf.origin, hand_xf.basis.get_rotation_quaternion(), Vector3(-0.6, -0.7, -0.3).normalized(), 0.75)

	var l_arm: Array = fg.skel["hands"]["L"]["arm"]
	var l_up: int = int(l_arm[0])
	var l_fore: int = int(l_arm[1])
	var l_hand: int = int(l_arm[2])
	var seed_l: Vector3 = r_grip_pos + y_ax * 0.48
	var cur_lq: Quaternion = fg._gp(l_hand).basis.get_rotation_quaternion()
	fg._reach_arm(l_up, l_fore, l_hand, seed_l, cur_lq, Vector3(0.5, -0.8, -0.2).normalized(), 0.75)
	fg._two_hands(-1.0)

	var rots := {}
	for i in fg.skeleton.get_bone_count():
		rots[fg.skeleton.get_bone_name(i)] = fg.skeleton.get_bone_pose_rotation(i)
	return {
		"hips_pos": fg.skeleton.get_bone_pose_position(hips_i),
		"rots": rots,
	}


static func _bake_spear_anim(solver: KCharFigure, dur: float, loop_mode: Animation.LoopMode, kfs: Array) -> Animation:
	var solved: Array[Dictionary] = []
	for kf in kfs:
		var kd: Dictionary = kf
		solved.append(_solve_spear_ik_keyframe(solver, kd["hips"] as Vector3, kd["turns"] as Array, kd["r_pos"] as Vector3, kd["shaft"] as Vector3))

	var anim := Animation.new()
	anim.length = dur
	anim.loop_mode = loop_mode

	var p_trk := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(p_trk, NodePath("Skeleton3D:Hips"))
	anim.track_set_interpolation_type(p_trk, Animation.INTERPOLATION_CUBIC)
	for ki in kfs.size():
		var kd_p: Dictionary = kfs[ki]
		anim.position_track_insert_key(p_trk, float(kd_p["t"]), solved[ki]["hips_pos"] as Vector3)

	var tracked_bones := [
		"Hips", "Spine", "Spine1", "Spine2", "Neck", "Head",
		"LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot",
		"LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand",
		"RightShoulder", "RightArm", "RightForeArm", "RightHand",
	]
	var r0_map: Dictionary = solved[0]["rots"]
	for bname: String in tracked_bones:
		if not r0_map.has(bname):
			continue
		var r_trk := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(r_trk, NodePath("Skeleton3D:" + bname))
		anim.track_set_interpolation_type(r_trk, Animation.INTERPOLATION_CUBIC)
		for ki in kfs.size():
			var kd_r: Dictionary = kfs[ki]
			var r_dict: Dictionary = solved[ki]["rots"]
			anim.rotation_track_insert_key(r_trk, float(kd_r["t"]), r_dict[bname] as Quaternion)
	return anim


static func _get_or_build_spear_anims(body_id: String) -> Dictionary:
	if _spear_anim_cache.has(body_id):
		return _spear_anim_cache[body_id]

	var solver := KratorSimCrowd.create_cached_figure(body_id)
	var prop_id := "msh_xanadu_spear" if FileAccess.file_exists("%s/pieces/props/msh_xanadu_spear.glb" % DIR) else "spear"
	solver.hold({"R": prop_id, "both": true})

	var X := Vector3(1, 0, 0)
	var Y := Vector3(0, 1, 0)
	var Z := Vector3(0, 0, 1)

	var base_turns := [
		["Hips", _q_ax(Y, 26.0)], ["Spine", _q_ax(Y, -8.0) * _q_ax(X, 8.0)], ["Neck", _q_ax(Y, -16.0)],
		["LeftUpLeg", _q_ax(Y, -20.0) * _q_ax(X, -20.0)], ["LeftLeg", _q_ax(X, 32.0)], ["LeftFoot", _q_ax(X, -12.0)],
		["RightUpLeg", _q_ax(Y, -16.0) * _q_ax(X, 14.0)], ["RightLeg", _q_ax(X, 20.0)], ["RightFoot", _q_ax(X, -28.0)],
	]
	var breath_turns := [
		["Hips", _q_ax(Y, 25.0)], ["Spine", _q_ax(Y, -7.0) * _q_ax(X, 6.5)], ["Neck", _q_ax(Y, -15.0)],
		["LeftUpLeg", _q_ax(Y, -20.0) * _q_ax(X, -19.0)], ["LeftLeg", _q_ax(X, 30.0)], ["LeftFoot", _q_ax(X, -11.0)],
		["RightUpLeg", _q_ax(Y, -16.0) * _q_ax(X, 13.0)], ["RightLeg", _q_ax(X, 19.0)], ["RightFoot", _q_ax(X, -27.0)],
	]
	var coil_turns := [
		["Hips", _q_ax(Y, 38.0)], ["Spine", _q_ax(Y, -10.0) * _q_ax(X, 10.0)], ["Neck", _q_ax(Y, -24.0)],
		["LeftUpLeg", _q_ax(Y, -28.0) * _q_ax(X, -24.0)], ["LeftLeg", _q_ax(X, 38.0)], ["LeftFoot", _q_ax(X, -14.0)],
		["RightUpLeg", _q_ax(Y, -20.0) * _q_ax(X, 18.0)], ["RightLeg", _q_ax(X, 24.0)], ["RightFoot", _q_ax(X, -32.0)],
	]
	var thrust_turns := [
		["Hips", _q_ax(Y, -8.0)], ["Spine", _q_ax(Y, 10.0) * _q_ax(X, 15.0)], ["Neck", _q_ax(X, -12.0)],
		["LeftUpLeg", _q_ax(Y, 8.0) * _q_ax(X, -42.0)], ["LeftLeg", _q_ax(X, 56.0)], ["LeftFoot", _q_ax(X, -14.0)],
		["RightUpLeg", _q_ax(Y, 10.0) * _q_ax(X, 32.0)], ["RightLeg", _q_ax(X, 10.0)], ["RightFoot", _q_ax(X, -34.0)],
	]
	var parry_turns := [
		["Hips", _q_ax(Y, 20.0)], ["Spine", _q_ax(Y, -6.0) * _q_ax(X, 6.0)], ["Neck", _q_ax(Y, -14.0)],
		["LeftUpLeg", _q_ax(Y, -18.0) * _q_ax(X, -22.0)], ["LeftLeg", _q_ax(X, 34.0)], ["LeftFoot", _q_ax(X, -12.0)],
		["RightUpLeg", _q_ax(Y, -14.0) * _q_ax(X, 14.0)], ["RightLeg", _q_ax(X, 20.0)], ["RightFoot", _q_ax(X, -26.0)],
	]

	var r_idle := Vector3(-0.26, 0.86, 0.24)
	var s_idle := Vector3(0.18, 0.08, 0.98).normalized()

	var out := {}
	# 1) Low-at-the-side two-handed spear combat idle (both hands held low along the side pointing forward!)
	out["spear_guard_low"] = _bake_spear_anim(solver, 2.20, Animation.LOOP_LINEAR, [
		{"t": 0.00, "hips": Vector3(0, -0.05, 0.00), "turns": base_turns, "r_pos": r_idle, "shaft": s_idle},
		{"t": 1.10, "hips": Vector3(0, -0.038, 0.014), "turns": breath_turns, "r_pos": Vector3(-0.26, 0.878, 0.252), "shaft": Vector3(0.175, 0.105, 0.979).normalized()},
		{"t": 2.20, "hips": Vector3(0, -0.05, 0.00), "turns": base_turns, "r_pos": r_idle, "shaft": s_idle},
	])

	# 2) Seamless straight-line two-handed spear thrust from low side guard (hit_t = 0.42s)
	out["spear_thrust_low"] = _bake_spear_anim(solver, 0.86, Animation.LOOP_NONE, [
		{"t": 0.00, "hips": Vector3(0, -0.05, 0.00), "turns": base_turns, "r_pos": r_idle, "shaft": s_idle},
		{"t": 0.16, "hips": Vector3(0, -0.07, -0.07), "turns": coil_turns, "r_pos": Vector3(-0.23, 0.80, -0.14), "shaft": Vector3(0.16, 0.14, 0.977)},
		{"t": 0.42, "hips": Vector3(0, -0.09, 0.22), "turns": thrust_turns, "r_pos": Vector3(-0.06, 0.94, 0.44), "shaft": Vector3(0.06, 0.16, 0.985)},
		{"t": 0.56, "hips": Vector3(0, -0.08, 0.14), "turns": thrust_turns, "r_pos": Vector3(-0.10, 0.90, 0.28), "shaft": Vector3(0.09, 0.15, 0.984)},
		{"t": 0.86, "hips": Vector3(0, -0.05, 0.00), "turns": base_turns, "r_pos": r_idle, "shaft": s_idle},
	])

	# 3) Fast darting front-hand quick spear jab (hit_t = 0.26s)
	out["spear_quick_jab"] = _bake_spear_anim(solver, 0.60, Animation.LOOP_NONE, [
		{"t": 0.00, "hips": Vector3(0, -0.05, 0.00), "turns": base_turns, "r_pos": r_idle, "shaft": s_idle},
		{"t": 0.10, "hips": Vector3(0, -0.06, -0.04), "turns": coil_turns, "r_pos": Vector3(-0.22, 0.82, -0.06), "shaft": Vector3(0.15, 0.16, 0.976)},
		{"t": 0.26, "hips": Vector3(0, -0.07, 0.14), "turns": thrust_turns, "r_pos": Vector3(-0.08, 0.96, 0.36), "shaft": Vector3(0.07, 0.20, 0.977)},
		{"t": 0.60, "hips": Vector3(0, -0.05, 0.00), "turns": base_turns, "r_pos": r_idle, "shaft": s_idle},
	])

	# 4) Two-handed forward diagonal shaft parry/block (never flips spear backwards!)
	out["spear_parry_2h"] = _bake_spear_anim(solver, 0.54, Animation.LOOP_NONE, [
		{"t": 0.00, "hips": Vector3(0, -0.05, 0.00), "turns": base_turns, "r_pos": r_idle, "shaft": s_idle},
		{"t": 0.15, "hips": Vector3(0, -0.06, -0.04), "turns": parry_turns, "r_pos": Vector3(-0.22, 0.96, 0.24), "shaft": Vector3(0.46, 0.48, 0.747)},
		{"t": 0.32, "hips": Vector3(0, -0.06, -0.03), "turns": parry_turns, "r_pos": Vector3(-0.21, 0.95, 0.22), "shaft": Vector3(0.42, 0.44, 0.794)},
		{"t": 0.54, "hips": Vector3(0, -0.05, 0.00), "turns": base_turns, "r_pos": r_idle, "shaft": s_idle},
	])

	# the back foot keeps its place, and the front one steps out into a thrust and back
	var stays := [[0.0, 9.0, 0.0]]
	var steps := {"spear_thrust_low": [[0.0, 0.18, 0.0], [0.38, 0.58, 0.42], [0.80, 0.86, 0.86]], "spear_quick_jab": [[0.0, 0.10, 0.0], [0.25, 0.34, 0.26], [0.54, 0.60, 0.60]]}
	for nm: String in out:
		KCharPlanted.put_down(out[nm], solver.skeleton, {"Left": steps.get(nm, stays), "Right": stays})
	solver.free()
	_spear_anim_cache[body_id] = out
	return out


static func _register_clip_meta(fig_node: KCharFigure, clip_nm: String, is_loop: bool) -> void:
	if not (fig_node.skel.get("clips") is Array):
		return
	var clips_arr: Array = fig_node.skel["clips"]
	for c in clips_arr:
		if c is Dictionary and String(c.get("name", "")) == clip_nm:
			c["loop"] = is_loop
			return
	clips_arr.append({"name": clip_nm, "loop": is_loop})


static func _get_or_build_knockdown_anim(body_id: String, skel_json: Dictionary) -> Animation:
	if _knockdown_anim_cache.has(body_id):
		return _knockdown_anim_cache[body_id]

	var X := Vector3(1, 0, 0)
	var Y := Vector3(0, 1, 0)
	var Z := Vector3(0, 0, 1)

	# Grounded backward mat-slam knockdown (replaces Meshy's broken Z-up flying knock_down!): his heels skid ahead of him, and he ends
	# flat on his back, arms and heels on the floor
	var keyframes := [
		{"t": 0.00, "hips": Vector3(0.0, -0.06, 0.0), "turns": [
			["Hips", _q_ax(X, -14.0)], ["Spine", _q_ax(X, -10.0)], ["Neck", _q_ax(X, 12.0)],
			["LeftUpLeg", _q_ax(X, -10.0)], ["LeftLeg", _q_ax(X, 24.0)],
			["RightUpLeg", _q_ax(X, -8.0)], ["RightLeg", _q_ax(X, 20.0)],
			["LeftArm", _q_ax(X, -20.0) * _q_ax(Z, -26.0)], ["LeftForeArm", _q_ax(X, -35.0)],
			["RightArm", _q_ax(X, -20.0) * _q_ax(Z, 26.0)], ["RightForeArm", _q_ax(X, -35.0)],
		]},
		{"t": 0.20, "hips": Vector3(0.0, -0.40, -0.18), "turns": [
			["Hips", _q_ax(X, -46.0)], ["Spine", _q_ax(X, -4.0)], ["Neck", _q_ax(X, 22.0)],
			["LeftUpLeg", _q_ax(X, -14.0) * _q_ax(Z, 6.0)], ["LeftLeg", _q_ax(X, 36.0)],
			["RightUpLeg", _q_ax(X, -10.0) * _q_ax(Z, -6.0)], ["RightLeg", _q_ax(X, 30.0)],
			["LeftArm", _q_ax(X, 10.0) * _q_ax(Z, -10.0)], ["LeftForeArm", _q_ax(X, -10.0)],
			["RightArm", _q_ax(X, 10.0) * _q_ax(Z, 10.0)], ["RightForeArm", _q_ax(X, -10.0)],
		]},
		{"t": 0.38, "hips": Vector3(0.0, -0.853, -0.34), "turns": [
			["Hips", _q_ax(X, -80.0)], ["Spine", _q_ax(X, 6.0)], ["Neck", _q_ax(X, 20.0)],
			["LeftUpLeg", _q_ax(Y, 7.0) * _q_ax(Z, -6.0)], ["LeftLeg", _q_ax(X, 18.0)], ["LeftFoot", _q_ax(X, 10.0)],
			["RightUpLeg", _q_ax(X, 2.0) * _q_ax(Y, -7.0) * _q_ax(Z, 6.0)], ["RightLeg", _q_ax(X, 14.0)], ["RightFoot", _q_ax(X, 10.0)],
			["LeftArm", _q_ax(X, 16.0)], ["LeftForeArm", _q_ax(X, 16.0)],
			["RightArm", _q_ax(X, 16.0)], ["RightForeArm", _q_ax(X, 16.0)],
		]},
		{"t": 0.52, "hips": Vector3(0.0, -0.884, -0.36), "turns": [
			["Hips", _q_ax(X, -90.0)], ["Spine", _q_ax(X, 2.0)], ["Neck", _q_ax(X, 4.0)],
			["LeftUpLeg", _q_ax(X, 4.0) * _q_ax(Y, 8.0) * _q_ax(Z, -14.0)], ["LeftLeg", _q_ax(X, 8.0)], ["LeftFoot", _q_ax(X, 22.0)],
			["RightUpLeg", _q_ax(X, 5.0) * _q_ax(Y, -8.0) * _q_ax(Z, 14.0)], ["RightLeg", _q_ax(X, 6.0)], ["RightFoot", _q_ax(X, 22.0)],
			["LeftArm", _q_ax(X, 22.0)], ["LeftForeArm", _q_ax(X, 30.0)],
			["RightArm", _q_ax(X, 22.0)], ["RightForeArm", _q_ax(X, 30.0)],
		]},
		{"t": 0.72, "hips": Vector3(0.0, -0.884, -0.36), "turns": [
			["Hips", _q_ax(X, -90.0)], ["Neck", _q_ax(X, -8.0)],
			["LeftUpLeg", _q_ax(X, 4.0) * _q_ax(Y, 9.0) * _q_ax(Z, -18.0)], ["LeftLeg", _q_ax(X, 7.0)], ["LeftFoot", _q_ax(X, 26.0)],
			["RightUpLeg", _q_ax(X, 5.0) * _q_ax(Y, -9.0) * _q_ax(Z, 18.0)], ["RightLeg", _q_ax(X, 5.0)], ["RightFoot", _q_ax(X, 26.0)],
			["LeftArm", _q_ax(X, 24.0)], ["LeftForeArm", _q_ax(X, 30.0)],
			["RightArm", _q_ax(X, 24.0)], ["RightForeArm", _q_ax(X, 30.0)],
		]},
	]

	var solved: Array[Dictionary] = []
	for kf in keyframes:
		solved.append(_fk_pose_for_skel(skel_json, kf["hips"], kf["turns"]))

	var anim := Animation.new()
	anim.length = 0.72
	anim.loop_mode = Animation.LOOP_NONE

	var p_trk := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(p_trk, NodePath("Skeleton3D:Hips"))
	anim.track_set_interpolation_type(p_trk, Animation.INTERPOLATION_CUBIC)
	for ki in keyframes.size():
		anim.position_track_insert_key(p_trk, float(keyframes[ki]["t"]), solved[ki]["hips_pos"])

	var tracked_bones := [
		"Hips", "Spine", "Spine1", "Spine2", "Neck", "Head",
		"LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot",
		"LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand",
	]
	var nm_map: Dictionary = solved[0]["names"]
	for bname: String in tracked_bones:
		if not nm_map.has(bname):
			continue
		var bi: int = int(nm_map[bname])
		var r_trk := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(r_trk, NodePath("Skeleton3D:" + bname))
		anim.track_set_interpolation_type(r_trk, Animation.INTERPOLATION_CUBIC)
		for ki in keyframes.size():
			var lr: Array = solved[ki]["local_r"]
			anim.rotation_track_insert_key(r_trk, float(keyframes[ki]["t"]), lr[bi] as Quaternion)

	var bones := KCharPlanted.rig(skel_json)
	KCharPlanted.put_down(anim, bones, {})
	bones.free()
	_knockdown_anim_cache[body_id] = anim
	return anim


static func _install_combat_clips_on(fig_node: KCharFigure) -> void:
	if fig_node == null or fig_node.player == null:
		return
	var lib := fig_node.player.get_animation_library("")
	if lib == null:
		return
	if not lib.has_animation("leg_sweep_true"):
		lib.add_animation("leg_sweep_true", _get_or_build_sweep_anim(fig_node.body, fig_node.skel))
	_register_clip_meta(fig_node, "leg_sweep_true", false)

	# Override broken Z-up flying `knock_down` with grounded mat-slam knockdown!
	# (once a library: every figure of the body plays from it, and a clip taken out or put in has the player of each of them
	# read all its tracks afresh in its next step)
	var kd := _get_or_build_knockdown_anim(fig_node.body, fig_node.skel)
	if not lib.has_animation("knock_down") or lib.get_animation("knock_down") != kd:
		if lib.has_animation("knock_down"):
			lib.remove_animation("knock_down")
		lib.add_animation("knock_down", kd)
	_register_clip_meta(fig_node, "knock_down", false)

	var sp_anims: Dictionary = _get_or_build_spear_anims(fig_node.body)
	for sp_k: String in sp_anims.keys():
		if not lib.has_animation(sp_k):
			lib.add_animation(sp_k, sp_anims[sp_k] as Animation)
		_register_clip_meta(fig_node, sp_k, sp_k == "spear_guard_low")


# ---------------------------------------------------------------------------
# Fighter Pair Spawning & Warmup
# ---------------------------------------------------------------------------

func _refresh_combat_rosters() -> void:
	_combat_fighters_all.clear()
	for cf in COMBAT_FIGHTERS:
		var cd := (cf as Dictionary).duplicate(true)
		cd["selector_label"] = "%s (%s)" % [String(cd["name"]), String(cd["id"]).replace("_", " ")]
		_combat_fighters_all.append(cd)

	var st := PlayerAvatar.load_store()
	var active_pid := String(st.get("selected_id", ""))
	var p_list: Array = st.get("presets", [])
	for pv in p_list:
		if not (pv is Dictionary):
			continue
		var cspec := PlayerAvatar.build_combat_spec_from_preset(pv as Dictionary)
		var star := "★ " if String((pv as Dictionary).get("id", "")) == active_pid else ""
		cspec["selector_label"] = "%s%s [Preset]" % [star, String(cspec["name"])]
		_combat_fighters_all.append(cspec)

	var target_pid := _requested_user_preset_id if _requested_user_preset_id != "" else active_pid
	var target_fid := "user_preset_" + target_pid
	var has_target := false
	for fs in _combat_fighters_all:
		if String(fs.get("id", "")) == target_fid:
			has_target = true
			break
	if not has_target:
		target_fid = "user_preset_" + active_pid
		for fs2 in _combat_fighters_all:
			if String(fs2.get("id", "")) == target_fid:
				has_target = true
				break
	if not has_target:
		target_fid = "senior_history_monk"

	_combat_presets_all.clear()
	for pr in COMBAT_PRESETS:
		_combat_presets_all.append((pr as Dictionary).duplicate(true))
	_combat_presets_all.append({
		"id": "player_preset_duel",
		"label": "★ Active Player Preset vs Senior Monk",
		"banner": "PLAYER ADVENTURER PRESET VS SENIOR MONK",
		"a": target_fid,
		"b": "senior_history_monk",
	})

	if _preset_opt != null:
		_preset_opt.clear()
		for pr2 in _combat_presets_all:
			_preset_opt.add_item(String(pr2["label"]))

	if _fa_opt != null and _fb_opt != null:
		_fa_opt.clear()
		_fb_opt.clear()
		for cf2 in _combat_fighters_all:
			var lbl := String(cf2.get("selector_label", "%s (%s)" % [String(cf2["name"]), String(cf2["id"]).replace("_", " ")]))
			_fa_opt.add_item(lbl)
			_fb_opt.add_item(lbl)


func _find_fighter_spec_idx(fid: String) -> int:
	if _combat_fighters_all.is_empty():
		_refresh_combat_rosters()
	for i in _combat_fighters_all.size():
		if String(_combat_fighters_all[i]["id"]) == fid:
			return i
	return 0


func _apply_combat_preset(preset_id: String) -> void:
	_refresh_combat_rosters()
	var chosen: Dictionary = _combat_presets_all[0]
	var p_idx := 0
	for i in _combat_presets_all.size():
		if String(_combat_presets_all[i]["id"]) == preset_id:
			chosen = _combat_presets_all[i]
			p_idx = i
			break
	_active_preset = String(chosen["id"])
	if _preset_opt != null:
		_preset_opt.select(p_idx)
	var idx_a := _find_fighter_spec_idx(String(chosen["a"]))
	var idx_b := _find_fighter_spec_idx(String(chosen["b"]))
	if _fa_opt != null:
		_fa_opt.select(idx_a)
	if _fb_opt != null:
		_fb_opt.select(idx_b)
	if _banner_title_lbl != null:
		_banner_title_lbl.text = "KENSHI+ TACTICAL COMBAT — " + String(chosen["banner"])
	_spawn_combat_pair(_combat_fighters_all[idx_a], _combat_fighters_all[idx_b])


func _rebuild_combat_pair_from_selectors() -> void:
	if _combat_fighters_all.is_empty():
		_refresh_combat_rosters()
	var idx_a := clampi(_fa_opt.selected, 0, _combat_fighters_all.size() - 1)
	var idx_b := clampi(_fb_opt.selected, 0, _combat_fighters_all.size() - 1)
	var sa: Dictionary = _combat_fighters_all[idx_a]
	var sb: Dictionary = _combat_fighters_all[idx_b]
	_banner_title_lbl.text = "KENSHI+ TACTICAL COMBAT — %s VS %s" % [String(sa["name"]).to_upper(), String(sb["name"]).to_upper()]
	_spawn_combat_pair(sa, sb)


func _clear_fighter_slot(slot: Dictionary) -> void:
	if slot.is_empty():
		return
	var br := slot.get("brain") as KCombatBrain
	if br != null and is_instance_valid(br):
		if combat_director != null:
			combat_director.unregister_fighter(br)
		if br.get_parent() != null:
			br.get_parent().remove_child(br)
		br.queue_free()
	var fg := slot.get("fig") as KCharFigure
	if fg != null and is_instance_valid(fg):
		if fg.get_parent() != null:
			fg.get_parent().remove_child(fg)
		fg.queue_free()


func _clear_all_vfx() -> void:
	for v in _active_vfx:
		var nd := v.get("node") as Node
		if nd != null and is_instance_valid(nd):
			nd.queue_free()
	_active_vfx.clear()


func _spawn_combat_pair(spec_a: Dictionary, spec_b: Dictionary) -> void:
	_clear_fighter_slot(fighter_a)
	_clear_fighter_slot(fighter_b)
	_clear_all_vfx()
	_queued_player_cmd.clear()
	_manual_holdoff = 0.0
	_active_parry_guard_t = 0.0
	_ko_active = false
	_ko_timer = 0.0
	if _ko_panel != null:
		_ko_panel.visible = false
	combat_director._exchanges.clear()
	combat_director.set_tactical_pause(false)
	if _pause_btn != null:
		_pause_btn.set_pressed_no_signal(false)

	var is_polearm_duel := String(spec_a.get("style", "")) == "polearm" or String(spec_b.get("style", "")) == "polearm"
	var sc_max_est: float = maxf(float(spec_a.get("scale", 1.0)), float(spec_b.get("scale", 1.0)))
	var half_sep := (0.82 if is_polearm_duel else 0.56) * lerpf(1.0, maxf(1.0, sc_max_est), 0.35)
	fighter_a = _build_combatant(spec_a, "monk_a", Vector3(-half_sep, 0.0, 0.0), PI * 0.5)
	fighter_b = _build_combatant(spec_b, "monk_b", Vector3(half_sep, 0.0, 0.0), -PI * 0.5)

	var fga_sz: float = (fighter_a["fig"] as KCharFigure).size
	var fgb_sz: float = (fighter_b["fig"] as KCharFigure).size
	var max_fig_sz: float = maxf(fga_sz, fgb_sz)
	if max_fig_sz > 1.25:
		_dist = 3.95 * lerpf(1.0, max_fig_sz, 0.78)
		_target = Vector3(-0.04, 0.88 * lerpf(1.0, max_fig_sz, 0.68), 0.0)
		_place_cam()
	elif active_tab == "combat":
		_dist = 3.95
		_target = Vector3(-0.06, 0.86, 0.0)
		_place_cam()

	var ba := fighter_a["brain"] as KCombatBrain
	var bb := fighter_b["brain"] as KCombatBrain
	ba.target_brain = bb
	bb.target_brain = ba
	combat_director.register_fighter(ba)
	combat_director.register_fighter(bb)
	combat_director.set_defender_max_slots(ba, combat_director.default_attack_slots)
	combat_director.set_defender_max_slots(bb, combat_director.default_attack_slots)

	# Update Strike/Kick button labels dynamically for Armed Spear vs Martial Arts!
	if _btn_strike != null and _btn_kick != null:
		if String(spec_a.get("style", "")) == "polearm":
			_btn_strike.text = "Spear Thrust (J)"
			_btn_kick.text = "Quick Stab (U)"
		else:
			_btn_strike.text = "Strike (J)"
			_btn_kick.text = "Roundhouse (U)"

	_bout_cursor = 0
	_bout_cooldown = 0.25
	_combat_log_lines.clear()
	_push_combat_log("Duel ready: %s vs %s (%d Attack Slots)" % [
		String(spec_a["name"]), String(spec_b["name"]), combat_director.default_attack_slots
	])
	_set_outcome_banner("READY · PRESS J / U / L / F / D OR WATCH AUTO-BOUT", Color(0.96, 0.88, 0.58), Color(0.78, 0.58, 0.26, 0.92))
	_banner_sub_lbl.text = "%s (%s)  vs  %s (%s)" % [
		String(spec_a["name"]), String(spec_a["tier"]).replace("_", " "),
		String(spec_b["name"]), String(spec_b["tier"]).replace("_", " "),
	]
	_sync_stance_buttons()
	_sync_combat_hud()
	refresh_active_debug_mode()


func _build_combatant(spec: Dictionary, id_tag: String, start_pos: Vector3, yaw_rad: float) -> Dictionary:
	var body_id := String(spec.get("body", "mpfb_male"))
	var people_id := String(spec.get("people", "historians"))
	var tier_id := String(spec.get("tier", "monk"))
	var sd := int(spec.get("seed", 108))

	var fg := KratorSimCrowd.create_cached_figure(body_id)
	fg.name = "Fig_" + id_tag
	fg.cloth = false
	_install_combat_clips_on(fg)
	combat_root.add_child(fg)

	var rec: Dictionary = {}
	if bool(spec.get("is_user_preset", false)) and spec.get("preset_data") is Dictionary:
		rec = PlayerAvatar.build_kchar_record(spec["preset_data"] as Dictionary, fg.kit)
		if bool(spec.get("clear_back", false)) and rec.get("armour") is Dictionary:
			rec["armour"]["back"] = null
	else:
		rec = KratorSimCrowd.build_cultural_record(sd, fg.kit, people_id, tier_id)
		if peoples_by_id.has(people_id):
			StudioData.apply_outfit_set_overrides(rec, peoples_by_id[people_id] as Dictionary, body_id, tier_id)
		if bool(spec.get("clear_back", false)) and rec.get("armour") is Dictionary:
			rec["armour"]["back"] = null
	if spec.get("mods") is Array and not (spec["mods"] as Array).is_empty():
		rec["mods"] = (spec["mods"] as Array).duplicate()
	if spec.has("scale") and float(spec.get("scale", 1.0)) > 0.05:
		rec["scale"] = float(spec["scale"])
	if spec.get("morph") is Dictionary:
		if not (rec.get("morph") is Dictionary):
			rec["morph"] = {}
		for mk in spec["morph"]:
			rec["morph"][mk] = spec["morph"][mk]
	fg.apply(rec)

	var hold_spec: Dictionary = spec.get("hold", {}) if spec.get("hold") is Dictionary else {}
	if not hold_spec.is_empty():
		var clean_hold := {}
		for side in ["R", "L", "R2", "L2"]:
			var pid = hold_spec.get(side)
			if pid != null and FileAccess.file_exists("%s/pieces/props/%s.glb" % [DIR, String(pid)]):
				clean_hold[side] = pid
		if hold_spec.has("both"):
			clean_hold["both"] = bool(hold_spec["both"])
		elif clean_hold.get("R") != null and clean_hold.get("L") == null and String(clean_hold["R"]).contains("spear"):
			clean_hold["both"] = true
		if not clean_hold.is_empty():
			fg.hold(clean_hold)

	fg.position = start_pos
	fg.rotation.y = yaw_rad

	var st := KCombatStats.new("human", 100.0)
	st.configure_from_kchar(rec, fg.kit)
	var sdict: Dictionary = spec.get("stats", {})
	st.martial_arts = float(sdict.get("martial_arts", 75.0))
	st.melee_attack = float(sdict.get("melee_atk", 70.0))
	st.melee_defense = float(sdict.get("melee_def", 75.0))
	st.dodge = float(sdict.get("dodge", 75.0))
	st.toughness = float(sdict.get("toughness", 65.0))
	st.strength = float(sdict.get("strength", 62.0))
	st.dexterity = float(sdict.get("dexterity", 78.0))
	st.armor_weight_kg = 3.5 if String(spec.get("style", "martial_arts")) == "martial_arts" else 9.0
	st.recalculate_derived(true)

	var br := KCombatBrain.new()
	br.name = "Brain_" + id_tag
	combat_root.add_child(br)
	br.setup(id_tag, st, combat_links, combat_director, fg)
	br.bind_figure(fg, true)

	var style_name := String(spec.get("style", "martial_arts"))
	br.set_stance(int(spec.get("stance", KCombatBrain.Stance.BALANCED)) as KCombatBrain.Stance)
	# IMPORTANT: assign weapon-authentic idle_clip AFTER set_stance() so GUARD/BALANCED never overwrites spear_guard_low!
	br.idle_clip = _preferred_idle_for_fig(fg, style_name)
	fg.looping = br.idle_clip
	br.play_resolved_clip(br.idle_clip)
	fg._process(0.18)

	return {
		"spec": spec,
		"fig": fg,
		"brain": br,
		"stats": st,
	}


static func clean_hold_is_two_handed_spear(fg: KCharFigure) -> bool:
	if fg == null or not bool(fg.held.get("both", false)) or fg.held.get("R") == null:
		return false
	var rid := String(fg.held["R"])
	return rid.contains("spear") or String(fg.props.get(rid, {}).get("kind", "")) == "spear"


func _preferred_idle_for_fig(fg: KCharFigure, style_name: String) -> String:
	if clean_hold_is_two_handed_spear(fg):
		return "spear_guard_low"
	if combat_links != null:
		return String(combat_links.style_idles.get(style_name, "unarmed_guard"))
	return "unarmed_guard"


func _warmup_combat_for_shot() -> void:
	if fighter_a.is_empty() or fighter_b.is_empty():
		return
	var prev_sfx := _sfx_on
	_sfx_on = false
	if combat_audio != null:
		combat_audio.enabled = false

	var dt := 1.0 / 60.0
	var ba := fighter_a["brain"] as KCombatBrain
	var bb := fighter_b["brain"] as KCombatBrain
	var fa := fighter_a["fig"] as KCharFigure
	var fb := fighter_b["fig"] as KCharFigure

	if _demo_action == "sweep":
		_auto_bout = false
		fa.position = Vector3(-0.54, 0.0, 0.0)
		fb.position = Vector3(0.54, 0.0, 0.0)
		_keep_fighters_facing_and_centered(0.1)
		combat_director.begin_exchange(ba, bb, "leg_sweep", "hit")
		for _k in 27: # 27 / 60 = 0.45s -> right at t = 0.44s sweep contact + knockdown + floor shockwave!
			combat_director.tick(dt)
			_keep_fighters_facing_and_centered(dt)
			_tick_vfx_and_flashes(dt)
	elif _demo_action == "spear_idle":
		_apply_combat_preset("monk_staff_vs_master")
		ba = fighter_a["brain"] as KCombatBrain
		bb = fighter_b["brain"] as KCombatBrain
		fa = fighter_a["fig"] as KCharFigure
		fb = fighter_b["fig"] as KCharFigure
		_auto_bout = false
		# Run non-knockdown exchanges so multiple limbs (leg, arm, stomach/head) show live damage, then settle cleanly in low spear idle!
		combat_director.begin_exchange(ba, bb, "spear_jab", "hit")
		for _k1 in 42:
			_step_combat_frame(dt)
		combat_director.begin_exchange(bb, ba, "jab_r", "hit")
		for _k2 in 42:
			_step_combat_frame(dt)
		combat_director.begin_exchange(ba, bb, "spear_thrust", "hit")
		for _k3 in 56:
			_step_combat_frame(dt)
		combat_director._exchanges.clear()
		_clear_all_vfx()
		ba._set_state(KCombatBrain.State.IDLE, 0.0)
		bb._set_state(KCombatBrain.State.IDLE, 0.0)
		ba.play_resolved_clip(ba.idle_clip)
		bb.play_resolved_clip(bb.idle_clip)
		fa.position = Vector3(-0.82, 0.0, 0.0)
		fb.position = Vector3(0.82, 0.0, 0.0)
		for _k4 in 30:
			fa._process(dt)
			fb._process(dt)
			_keep_fighters_facing_and_centered(dt)
	elif _demo_action == "spear":
		_apply_combat_preset("monk_staff_vs_master")
		ba = fighter_a["brain"] as KCombatBrain
		bb = fighter_b["brain"] as KCombatBrain
		fa = fighter_a["fig"] as KCharFigure
		fb = fighter_b["fig"] as KCharFigure
		_auto_bout = false
		fa.position = Vector3(-0.84, 0.0, 0.0)
		fb.position = Vector3(0.84, 0.0, 0.0)
		_keep_fighters_facing_and_centered(0.1)
		combat_director.begin_exchange(ba, bb, "spear_thrust", "hit")
		for _k in 26: # 26 / 60 = 0.433s -> right at spear_thrust_low hit_t = 0.42s steel blade contact!
			combat_director.tick(dt)
			_keep_fighters_facing_and_centered(dt)
			_tick_vfx_and_flashes(dt)
	elif _demo_action == "ko":
		_auto_bout = false
		var sb_st := fighter_b["stats"] as KCombatStats
		# Pre-wear diverse limbs (L.Arm, Stomach, R.Leg, Head) so multi-limb trauma + clean KO trigger show together!
		sb_st.limbs["left_arm"]["hp"] = 58.0
		sb_st.limbs["stomach"]["hp"] = 44.0
		sb_st.limbs["right_leg"]["hp"] = 62.0
		sb_st.limbs["head"]["hp"] = 18.0
		fa.position = Vector3(-0.56, 0.0, 0.0)
		fb.position = Vector3(0.56, 0.0, 0.0)
		_keep_fighters_facing_and_centered(0.1)
		var ko_lnk: Dictionary = combat_links.get_link("kick_roundhouse").duplicate(true)
		var ex_ko := combat_director.begin_exchange(ba, bb, ko_lnk, "hit")
		ex_ko["link"]["target_zone"] = "head"
		ex_ko["link"]["hit_y"] = 1.52
		for _k in 62:
			_step_combat_frame(dt)
	else:
		for _step in 220:
			_step_combat_frame(dt)
		combat_director._exchanges.clear()
		_clear_all_vfx()
		ba._set_state(KCombatBrain.State.IDLE, 0.0)
		bb._set_state(KCombatBrain.State.IDLE, 0.0)
		fa.position = Vector3(-0.54, 0.0, 0.0)
		fb.position = Vector3(0.54, 0.0, 0.0)
		_keep_fighters_facing_and_centered(0.1)
		combat_director.begin_exchange(ba, bb, "hook_l", "parry")
		for _k in 22: # right after parry contact so cyan-gold deflection sparks & PARRIED! callout show live!
			combat_director.tick(dt)
			_keep_fighters_facing_and_centered(dt)
			_tick_vfx_and_flashes(dt)

	_sfx_on = prev_sfx
	if combat_audio != null:
		combat_audio.enabled = prev_sfx
	_sync_combat_hud()


# ---------------------------------------------------------------------------
# Instant-Response Manual Combat Agency (Strike, Kick, Sweep, Parry, Dodge)
# ---------------------------------------------------------------------------

func _trigger_manual_move(kind: String) -> void:
	if fighter_a.is_empty() or fighter_b.is_empty() or combat_director == null:
		return
	if _ko_active:
		_finish_ko_and_rematch()
	var ba := fighter_a["brain"] as KCombatBrain
	var bb := fighter_b["brain"] as KCombatBrain
	var style_a := String(fighter_a["spec"].get("style", "martial_arts"))

	var act := {}
	match kind:
		"strike":
			var atk_s := "spear_thrust" if style_a == "polearm" else (ba.riposte_counter_clip if ba.has_riposte() else "punch_combo_2")
			act = {"type": "attack", "attack": atk_s, "target": bb, "label": "Spear Thrust" if style_a == "polearm" else "Combo Strike"}
		"kick":
			var atk_k := "spear_jab" if style_a == "polearm" else "kick_roundhouse"
			act = {"type": "attack", "attack": atk_k, "target": bb, "label": "Quick Spear Jab" if style_a == "polearm" else "Roundhouse Kick"}
		"sweep":
			act = {"type": "attack", "attack": "leg_sweep", "target": bb, "forced_outcome": "hit", "label": "Low Leg Sweep"}
		"parry":
			act = {"type": "parry", "target": bb, "label": "Timed Parry"}
		"dodge":
			act = {"type": "dodge", "target": bb, "label": "Active Dodge"}

	if combat_director.tactical_paused:
		ba.queue_action(act)
		_set_outcome_banner("RTWP QUEUED: %s (Press Space to Unpause)" % String(act["label"]).to_upper(), Color(1.0, 0.88, 0.48), Color(0.92, 0.72, 0.28, 0.95))
		_push_combat_log("[RTWP Queued] %s -> %s (%d queued)" % [String(fighter_a["spec"]["name"]), String(act["label"]), ba.paused_queue.size()])
		_sync_combat_hud()
		return

	# Hold off Auto-Bout for 3.4s so the player has full immediate agency over exchanges!
	_manual_holdoff = 3.4

	if kind == "parry":
		_execute_instant_parry(ba, bb)
		_sync_combat_hud()
		return
	elif kind == "dodge":
		_execute_instant_dodge(ba, bb)
		_sync_combat_hud()
		return

	# Offense ("strike", "kick", "sweep"):
	# If Fighter A is downed or staggered by a hit, hold in persistent _queued_player_cmd so it fires frame 1 on standup!
	if ba.state in [KCombatBrain.State.DOWNED, KCombatBrain.State.STAGGER]:
		_queued_player_cmd = act
		_set_outcome_banner("QUEUED NEXT: %s" % String(act["label"]).to_upper(), Color(1.0, 0.86, 0.46), Color(0.86, 0.66, 0.26, 0.92))
		_push_combat_log("[Buffered] %s will execute %s on recovery" % [String(fighter_a["spec"]["name"]), String(act["label"])])
		_sync_combat_hud()
		return

	# Otherwise interrupt any idle/recovery/auto-bout swing cleanly and launch the player's attack IMMEDIATELY!
	_cancel_uncontacted_exchanges_involving(ba)
	combat_director.release_slot(ba, bb)
	ba._set_state(KCombatBrain.State.IDLE, 0.0)
	if bb.state in [KCombatBrain.State.APPROACH, KCombatBrain.State.RECOVERY]:
		bb._set_state(KCombatBrain.State.IDLE, 0.0)
	var forced_out := String(act.get("forced_outcome", ""))
	combat_director.begin_exchange(ba, bb, String(act["attack"]), forced_out)
	_play_confirm_sfx("whoosh", -4.0, 0.92 if kind == "sweep" else 1.05)
	_sync_combat_hud()


func _execute_instant_parry(ba: KCombatBrain, bb: KCombatBrain) -> void:
	var is_spear_a := clean_hold_is_two_handed_spear(ba.figure)
	var parry_clip_a := "spear_parry_2h" if is_spear_a else "parry"
	var incoming := combat_director.find_incoming_exchange_for(ba)
	if not incoming.is_empty():
		var ok := combat_director.upgrade_exchange_defense(int(incoming["id"]), "perfect_parry", {"manual": true})
		if ok:
			if is_spear_a:
				incoming["react_clip"] = "spear_parry_2h"
			ba.grant_riposte_window(1.35, "spear_thrust" if is_spear_a else "counterstrike")
			_set_outcome_banner("★ TIMED PARRY LOCKED · RIPOSTE READY!", Color(0.55, 0.98, 1.0), Color(0.35, 0.88, 0.98, 0.95))
			return

	# No incoming blow yet: snap Fighter A into visible Parry Guard stance AND prompt rival test strike!
	_cancel_uncontacted_exchanges_involving(ba)
	ba.enter_defense_reaction("parry", parry_clip_a, 0.42, false)
	_active_parry_guard_t = 0.50
	_play_confirm_sfx("whoosh", -5.0, 1.22)
	_trigger_fighter_flash(true, Color(0.45, 0.88, 1.0), 0.18)
	_set_outcome_banner("PARRY STANCE RAISED (220ms Deflect Window)", Color(0.62, 0.94, 1.0), Color(0.38, 0.80, 0.96, 0.92))
	if bb.state == KCombatBrain.State.IDLE and combat_director._exchanges.is_empty():
		var rival_atk := "spear_thrust" if String(fighter_b["spec"].get("style", "")) == "polearm" else "hook_l"
		combat_director.begin_exchange(bb, ba, rival_atk, "perfect_parry")


func _execute_instant_dodge(ba: KCombatBrain, bb: KCombatBrain) -> void:
	var incoming := combat_director.find_incoming_exchange_for(ba)
	if not incoming.is_empty():
		var ok := combat_director.upgrade_exchange_defense(int(incoming["id"]), "dodge", {"manual": true})
		if ok:
			ba.grant_riposte_window(1.20, "counterstrike")
			_set_outcome_banner("EVASIVE STEP LOCKED · RIPOSTE READY!", Color(0.64, 0.90, 1.0), Color(0.38, 0.76, 0.98, 0.95))
			return

	_cancel_uncontacted_exchanges_involving(ba)
	ba.enter_defense_reaction("dodge", "dodge_back", 0.42, false)
	var fa := fighter_a["fig"] as KCharFigure
	fa.position.x -= 0.28
	_play_confirm_sfx("dodge", -2.5, 1.04)
	_spawn_dodge_vfx(fa.global_position)
	_spawn_floating_callout(fa.global_position + Vector3(0.0, 1.75, 0.0), "EVADE STEP!", Color(0.58, 0.88, 1.0))
	_set_outcome_banner("EVASIVE BACK-STEP!", Color(0.64, 0.90, 1.0), Color(0.38, 0.76, 0.98, 0.92))
	if bb != null:
		_push_combat_log("%s executes manual evasive step" % String(fighter_a["spec"]["name"]))


func _cancel_uncontacted_exchanges_involving(brain: KCombatBrain) -> void:
	if combat_director == null:
		return
	for i in range(combat_director._exchanges.size() - 1, -1, -1):
		var ex: Dictionary = combat_director._exchanges[i]
		if (ex.get("attacker") == brain or ex.get("defender") == brain) and not bool(ex.get("contacted", false)):
			var atk_b := ex.get("attacker") as KCombatBrain
			var def_b := ex.get("defender") as KCombatBrain
			if atk_b != null and def_b != null:
				combat_director.release_slot(atk_b, def_b)
			combat_director._exchanges.remove_at(i)


# ---------------------------------------------------------------------------
# Combat Per-Frame Choreography, Spacing, 3D Impact VFX & HUD Sync
# ---------------------------------------------------------------------------

func _step_combat_frame(dt: float) -> void:
	if combat_director == null or fighter_a.is_empty() or fighter_b.is_empty():
		return
	var ba := fighter_a["brain"] as KCombatBrain
	var bb := fighter_b["brain"] as KCombatBrain
	if not is_instance_valid(ba) or not is_instance_valid(bb):
		return

	if not combat_director.tactical_paused:
		if _manual_holdoff > 0.0:
			_manual_holdoff = maxf(0.0, _manual_holdoff - dt)
		if _active_parry_guard_t > 0.0:
			_active_parry_guard_t = maxf(0.0, _active_parry_guard_t - dt)

	# When a fighter is Knocked Out ("K.O.!"), hold the dramatic KO state & countdown cleanly!
	if _ko_active:
		if not combat_director.tactical_paused:
			if _auto_bout and _shot_path == "":
				_ko_timer -= dt
				if _ko_hint_lbl != null:
					_ko_hint_lbl.text = "Next round in %.1fs  ·  Press R or Strike (J) to rematch now" % maxf(0.0, _ko_timer)
				if _ko_timer <= 0.0:
					_finish_ko_and_rematch()
					return
			else:
				if _ko_hint_lbl != null:
					_ko_hint_lbl.text = "Press Reset (R) or Strike (J) to start next round"
		combat_director.tick(dt)
		_keep_fighters_facing_and_centered(dt)
		_tick_vfx_and_flashes(dt)
		return

	# Catch any bleed-induced incapacitation between contacts!
	var sta := fighter_a["stats"] as KCombatStats
	var stb := fighter_b["stats"] as KCombatStats
	if stb.is_incapacitated():
		_trigger_ko(fighter_a, fighter_b, "bleedout" if stb.blood_pool <= 0.0 else _find_ko_vital_limb(stb))
		return
	elif sta.is_incapacitated():
		_trigger_ko(fighter_b, fighter_a, "bleedout" if sta.blood_pool <= 0.0 else _find_ko_vital_limb(sta))
		return

	# Execute persistent player queued command immediately when Fighter A recovers from stagger/downed!
	if not combat_director.tactical_paused and not _queued_player_cmd.is_empty() and ba.can_act_immediately():
		var cmd := _queued_player_cmd.duplicate()
		_queued_player_cmd.clear()
		var forced_c := String(cmd.get("forced_outcome", ""))
		combat_director.begin_exchange(ba, bb, String(cmd["attack"]), forced_c)
		_play_confirm_sfx("whoosh", -4.0, 1.0)

	if not combat_director.tactical_paused and _auto_bout and _manual_holdoff <= 0.0 and combat_director._exchanges.is_empty():
		if ba.state == KCombatBrain.State.IDLE and bb.state == KCombatBrain.State.IDLE:
			_bout_cooldown -= dt
			if _bout_cooldown <= 0.0:
				_trigger_next_bout_exchange()
				_bout_cooldown = 0.34

	combat_director.tick(dt)
	_keep_fighters_facing_and_centered(dt)
	_tick_vfx_and_flashes(dt)


func _trigger_next_bout_exchange() -> void:
	var ba := fighter_a["brain"] as KCombatBrain
	var bb := fighter_b["brain"] as KCombatBrain
	var sa: Dictionary = fighter_a["spec"]
	var sb: Dictionary = fighter_b["spec"]
	var both_ma := String(sa.get("style", "")) == "martial_arts" and String(sb.get("style", "")) == "martial_arts"

	if both_ma and _bout_cursor < MONK_BOUT_SCRIPT.size():
		var step: Dictionary = MONK_BOUT_SCRIPT[_bout_cursor]
		_bout_cursor += 1
		var atk := ba if int(step["attacker"]) == 0 else bb
		var def := bb if atk == ba else ba
		var forced := String(step.get("outcome", ""))
		combat_director.begin_exchange(atk, def, String(step["attack"]), forced)
	else:
		var atk2 := ba if (_bout_cursor % 2 == 0) else bb
		var def2 := bb if atk2 == ba else ba
		var spec_atk: Dictionary = sa if atk2 == ba else sb
		_bout_cursor += 1
		var style_s := String(spec_atk.get("style", "martial_arts"))
		var move_key := "spear_thrust"
		if style_s == "polearm":
			var sp_cycle := ["spear_thrust", "spear_jab", "spear_thrust", "leg_sweep"]
			move_key = String(sp_cycle[_bout_cursor % sp_cycle.size()])
		else:
			var ma_cycle := [
				"jab_r", "kick_roundhouse", "knee_strike", "punch_combo_2",
				"elbow_strike", "leg_sweep", "uppercut_r", "kick_front",
			]
			move_key = String(ma_cycle[_bout_cursor % ma_cycle.size()])
		combat_director.begin_exchange(atk2, def2, move_key)


func _keep_fighters_facing_and_centered(dt: float) -> void:
	var fa := fighter_a.get("fig") as KCharFigure
	var fb := fighter_b.get("fig") as KCharFigure
	if fa == null or fb == null:
		return
	var mid_x := (fa.position.x + fb.position.x) * 0.5
	var drift := clampf(dt * 3.0, 0.0, 1.0)
	fa.position.x -= mid_x * drift
	fb.position.x -= mid_x * drift
	fa.position.z = lerpf(fa.position.z, 0.0, drift)
	fb.position.z = lerpf(fb.position.z, 0.0, drift)

	var min_sep := 0.82
	var sep := fb.position.x - fa.position.x
	if absf(sep) < min_sep:
		var push := (min_sep - absf(sep)) * 0.5
		var sgn := 1.0 if sep >= 0.0 else -1.0
		fa.position.x -= sgn * push
		fb.position.x += sgn * push

	var dab := fb.position - fa.position
	if Vector2(dab.x, dab.z).length_squared() > 1e-5:
		fa.rotation.y = atan2(dab.x, dab.z)
		fb.rotation.y = atan2(-dab.x, -dab.z)

	var d_dist := clampf(fa.position.distance_to(fb.position), 0.7, 3.0)
	fa.look_at = Vector3(0.0, 1.42, d_dist)
	fb.look_at = Vector3(0.0, 1.42, d_dist)


# ---------------------------------------------------------------------------
# 3D Impact VFX, Floating Callouts, Fighter Flash & Exchange Signals
# ---------------------------------------------------------------------------

func _set_outcome_banner(badge_txt: String, txt_col: Color, border_col: Color) -> void:
	if _outcome_badge_lbl != null:
		_outcome_badge_lbl.text = badge_txt
		_outcome_badge_lbl.add_theme_color_override("font_color", txt_col)
	if _banner_sb != null:
		_banner_sb.border_color = border_col


# Kenshi-style 7-limb anatomical hit table weighted by attack trajectory so all 7 limbs take natural combat trauma!
func _roll_anatomical_hit_zone(atk_key: String, is_sweep: bool) -> String:
	var r: float = _zone_rng.randf()
	if is_sweep or atk_key == "leg_sweep":
		return "left_leg" if r < 0.50 else "right_leg"
	if atk_key in ["knee_strike", "kick_front"]:
		if r < 0.38:
			return "stomach"
		elif r < 0.62:
			return "left_leg"
		elif r < 0.86:
			return "right_leg"
		return "chest"
	if atk_key in ["kick_roundhouse", "jab_l", "jab_r", "ual_jab", "ual_cross", "hook_l", "uppercut_l", "uppercut_r", "elbow_strike"]:
		if r < 0.38:
			return "head"
		elif r < 0.60:
			return "left_arm"
		elif r < 0.82:
			return "right_arm"
		return "chest"
	# Mid-level thrusts, combos, counters, slashes & throws distribute across all 7 Kenshi zones:
	if r < 0.20:
		return "stomach"
	elif r < 0.38:
		return "left_arm"
	elif r < 0.56:
		return "right_arm"
	elif r < 0.72:
		return "head"
	elif r < 0.86:
		return "chest"
	elif r < 0.93:
		return "left_leg"
	return "right_leg"


static func _hit_height_for_zone(zone: String, is_sweep: bool) -> float:
	if is_sweep:
		return 0.20
	match zone:
		"head": return 1.52
		"chest": return 1.24
		"left_arm", "right_arm": return 1.15
		"stomach": return 0.98
		"left_leg", "right_leg": return 0.48
	return 1.20


func _on_exchange_started(ex: Dictionary) -> void:
	var atk: KCombatBrain = ex["attacker"]
	var def: KCombatBrain = ex["defender"]

	# Duplicate link per exchange and roll Kenshi 7-limb target zone so damage spreads naturally across all 7 limbs!
	var lnk: Dictionary = (ex["link"] as Dictionary).duplicate(true)
	var atk_key := String(lnk.get("attack", ""))
	var is_sweep := bool(lnk.get("sweep", false)) or atk_key == "leg_sweep"
	var rolled_zone := _roll_anatomical_hit_zone(atk_key, is_sweep)
	lnk["target_zone"] = rolled_zone
	lnk["hit_y"] = _hit_height_for_zone(rolled_zone, is_sweep)
	ex["link"] = lnk

	if _active_parry_guard_t > 0.0 and def == fighter_a.get("brain"):
		combat_director.upgrade_exchange_defense(int(ex["id"]), "perfect_parry", {"manual": true})
		def.grant_riposte_window(1.35, "spear_thrust" if clean_hold_is_two_handed_spear(def.figure) else "counterstrike")
		_active_parry_guard_t = 0.0

	# Ensure two-handed spear defenders deflect on the forward shaft (`spear_parry_2h`) instead of backward sword blocks!
	if clean_hold_is_two_handed_spear(def.figure) and String(ex.get("outcome", "")) in ["block", "parry", "perfect_parry"]:
		ex["react_clip"] = "spear_parry_2h"

	var aname := _name_for_brain(atk)
	var dname := _name_for_brain(def)
	var pwin_ms := int(round(def.get_parry_window_sec() * 1000.0))
	if _banner_sub_lbl != null:
		_banner_sub_lbl.text = "%s -> %s (%s)  |  %s Parry Window: %d ms (Press F / D!)" % [
			aname, String(lnk.get("label", lnk.get("attack", "Strike"))), rolled_zone.replace("_", " "), dname, pwin_ms
		]


func _on_exchange_reaction(ex: Dictionary) -> void:
	var def: KCombatBrain = ex["defender"]
	var out := String(ex.get("outcome", ""))
	if out == "dodge" and def.actor_3d != null:
		_play_confirm_sfx("dodge", -2.5, 1.0)
		_spawn_dodge_vfx(def.actor_3d.global_position)


func _on_exchange_contact(ex: Dictionary, report: Dictionary) -> void:
	var atk: KCombatBrain = ex["attacker"]
	var def: KCombatBrain = ex["defender"]
	var lnk: Dictionary = ex["link"]
	var aname := _name_for_brain(atk)
	var dname := _name_for_brain(def)
	var mlabel := String(lnk.get("short", lnk.get("label", lnk.get("attack", "Strike"))))
	var out := String(report.get("outcome", ex.get("outcome", "hit")))
	var is_def_a: bool = (not fighter_a.is_empty() and fighter_a.get("brain") == def)

	var pa := atk.actor_3d.global_position if atk.actor_3d != null else Vector3(-0.5, 0, 0)
	var pd := def.actor_3d.global_position if def.actor_3d != null else Vector3(0.5, 0, 0)
	var hit_y := clampf(float(lnk.get("hit_y", 1.24)), 0.16, 1.65)
	var contact_pt := pa.lerp(pd, 0.66) + Vector3(0.0, hit_y, 0.0)
	var is_sweep := bool(lnk.get("sweep", false)) or String(lnk.get("attack", "")) == "leg_sweep"
	var dmg_type := String(lnk.get("dmg_type", "blunt"))

	var line := ""
	match out:
		"perfect_parry":
			line = "%s [%s] -> ★ PERFECT PARRY by %s! (0 Poise · Riposte!)" % [aname, mlabel, dname]
			_set_outcome_banner("★ PERFECT PARRY! · 0 POISE LOST · RIPOSTE READY!", Color(1.0, 0.94, 0.50), Color(0.42, 0.96, 1.0, 0.98))
			_play_confirm_sfx("perfect_parry", -0.5, 1.06)
			_spawn_parry_vfx(contact_pt, true)
			_trigger_fighter_flash(is_def_a, Color(0.55, 0.98, 1.0), 0.24)
			_spawn_floating_callout(pd + Vector3(0.0, 1.56, 0.22), "★ PERFECT PARRY · RIPOSTE!", Color(1.0, 0.92, 0.44))
			_cam_punch = Vector3(0.0, 0.025, 0.0)

		"parry":
			var p_chip := float(report.get("defender_poise_lost", 0.0))
			line = "%s [%s] -> Parried by %s (-%.1f Poise)" % [aname, mlabel, dname, p_chip]
			_set_outcome_banner("PARRIED BY %s! (-%.0f Poise)" % [dname.to_upper(), p_chip], Color(0.58, 0.96, 1.0), Color(0.36, 0.88, 1.0, 0.95))
			_play_confirm_sfx("parry", -1.5, 1.0)
			_spawn_parry_vfx(contact_pt, false)
			_trigger_fighter_flash(is_def_a, Color(0.45, 0.90, 1.0), 0.20)
			_spawn_floating_callout(pd + Vector3(0.0, 1.54, 0.22), "PARRIED!", Color(0.54, 0.96, 1.0))
			_cam_punch = Vector3(0.0, 0.018, 0.0)

		"block":
			var b_poise := float(report.get("defender_poise_lost", 0.0))
			line = "%s [%s] -> Blocked by %s (-%.1f Poise)" % [aname, mlabel, dname, b_poise]
			_set_outcome_banner("BLOCKED BY %s (-%.0f Poise)" % [dname.to_upper(), b_poise], Color(1.0, 0.82, 0.38), Color(0.94, 0.70, 0.24, 0.95))
			_play_confirm_sfx("block", -1.5, 1.0)
			_spawn_block_vfx(contact_pt)
			_trigger_fighter_flash(is_def_a, Color(1.0, 0.76, 0.28), 0.18)
			_spawn_floating_callout(pd + Vector3(0.0, 1.52, 0.22), "BLOCKED (-%.0f Poise)" % b_poise, Color(1.0, 0.80, 0.34))
			_cam_punch = Vector3((pd.x - pa.x) * 0.02, 0.0, 0.0)

		"guard_break":
			line = "%s [%s] -> GUARD BREAK on %s! Knockdown!" % [aname, mlabel, dname]
			_set_outcome_banner("⚡ GUARD BROKEN · KNOCKDOWN!", Color(1.0, 0.44, 0.24), Color(1.0, 0.38, 0.18, 0.98))
			_play_confirm_sfx("sweep_slam", 0.0, 0.92)
			_spawn_hit_vfx(contact_pt, true)
			_spawn_floor_shockwave(pd, Color(1.0, 0.56, 0.18))
			_trigger_fighter_flash(is_def_a, Color(1.0, 0.30, 0.18), 0.30)
			_spawn_floating_callout(pd + Vector3(0.0, 1.56, 0.22), "GUARD BREAK!", Color(1.0, 0.42, 0.20))
			_cam_punch = Vector3((pd.x - pa.x) * 0.05, -0.05, 0.0)

		"dodge":
			line = "%s [%s] -> Evaded by %s%s" % [aname, mlabel, dname, " (Riposte!)" if def.has_riposte() else ""]
			_set_outcome_banner("EVADED BY %s!%s" % [dname.to_upper(), " · RIPOSTE!" if def.has_riposte() else ""], Color(0.64, 0.90, 1.0), Color(0.38, 0.78, 0.98, 0.95))
			if not bool(ex.get("reacted", false)):
				_play_confirm_sfx("dodge", -2.5, 1.0)
				_spawn_dodge_vfx(pd)
			_trigger_fighter_flash(is_def_a, Color(0.50, 0.82, 1.0), 0.16)
			_spawn_floating_callout(pd + Vector3(0.0, 1.52, 0.22), "DODGED!", Color(0.62, 0.90, 1.0))

		_:
			var lr: Dictionary = report.get("limb_report", {}) if report.get("limb_report") is Dictionary else {}
			var zone := String(lr.get("limb", lnk.get("target_zone", "chest"))).replace("_", " ")
			var dmg := float(lr.get("damage", lnk.get("base_dmg", 16.0)))
			var kd := bool(report.get("knocked_down", false))
			line = "%s [%s] -> HIT %s's %s (-%.1f HP%s)" % [aname, mlabel, dname, zone, dmg, " · Knockdown!" if kd else ""]
			if is_sweep or kd:
				_set_outcome_banner("SWEEP HIT! · %s KNOCKED DOWN (-%.0f %s)" % [dname.to_upper(), dmg, zone.to_upper()], Color(1.0, 0.56, 0.28), Color(1.0, 0.42, 0.20, 0.98))
				_play_confirm_sfx("sweep_slam", 0.0, 1.0)
				_spawn_floor_shockwave(pd, Color(1.0, 0.62, 0.22))
				_spawn_hit_vfx(Vector3(pa.lerp(pd, 0.72).x, 0.20, 0.05), true)
				_spawn_floating_callout(pd + Vector3(-0.15, 1.38, 0.22), "SWEEP! -%.0f (%s)" % [dmg, zone.to_upper()], Color(1.0, 0.60, 0.24))
				_cam_punch = Vector3(0.0, -0.055, 0.0)
			else:
				_set_outcome_banner("CLEAN HIT! · -%.0f %s (%s)" % [dmg, zone.to_upper(), dmg_type.to_upper()], Color(1.0, 0.42, 0.36), Color(0.98, 0.30, 0.24, 0.98))
				_play_confirm_sfx("hit_cut" if (dmg_type == "cut" or dmg_type == "pierce") else "hit_blunt", -0.5, 1.0)
				_spawn_hit_vfx(contact_pt, false)
				_spawn_floating_callout(pd + Vector3(0.0, 1.54, 0.22), "HIT! -%.0f %s" % [dmg, zone.to_upper()], Color(1.0, 0.38, 0.32))
				_cam_punch = Vector3(signf(pd.x - pa.x) * 0.045, -0.025, 0.0)
			_trigger_fighter_flash(is_def_a, Color(1.0, 0.24, 0.20), 0.24)

	_push_combat_log(line)
	if _banner_sub_lbl != null:
		_banner_sub_lbl.text = line

	# Trigger dramatic "K.O.!" sequence immediately when a vital limb (Head, Chest, Stomach) or Blood drops <= 0!
	if not _ko_active and def.stats != null and def.stats.is_incapacitated():
		var win_slot: Dictionary = fighter_a if not is_def_a else fighter_b
		var lose_slot: Dictionary = fighter_a if is_def_a else fighter_b
		var ko_zone := _find_ko_vital_limb(def.stats)
		_trigger_ko(win_slot, lose_slot, ko_zone)


static func _find_ko_vital_limb(st: KCombatStats) -> String:
	for v: String in ["head", "chest", "stomach"]:
		if st.limbs.has(v) and float(st.limbs[v]["hp"]) < 0.0:
			return v
	return "blood_loss"


func _trigger_ko(winner_slot: Dictionary, loser_slot: Dictionary, fatal_zone: String) -> void:
	if winner_slot.is_empty() or loser_slot.is_empty():
		return
	_ko_active = true
	_ko_timer = 3.2
	_ko_loser_is_a = (loser_slot.get("brain") == fighter_a.get("brain"))

	var w_name := String(winner_slot["spec"]["name"])
	var l_name := String(loser_slot["spec"]["name"])
	var w_brain := winner_slot["brain"] as KCombatBrain
	var l_brain := loser_slot["brain"] as KCombatBrain
	var l_stats := loser_slot["stats"] as KCombatStats
	var l_fig := loser_slot["fig"] as KCharFigure

	combat_director._exchanges.clear()
	_queued_player_cmd.clear()

	# Keep defeated fighter flat on the mat for the full KO celebration!
	l_brain.enter_downed("knock_down", "ual_get_up", 99.0, 0.65)
	w_brain._set_state(KCombatBrain.State.IDLE, 0.0)
	w_brain.play_resolved_clip(w_brain.idle_clip)

	var zone_pretty := fatal_zone.replace("_", " ").to_upper()
	var hp_note := ""
	if l_stats.limbs.has(fatal_zone):
		hp_note = " (%d HP)" % int(round(float(l_stats.limbs[fatal_zone]["hp"])))

	var ko_msg := "%s KNOCKS OUT %s! — %s%s" % [w_name.to_upper(), l_name.to_upper(), zone_pretty, hp_note]
	_set_outcome_banner("★  K. O. !  ·  %s WINS BY KNOCKOUT!  ★" % w_name.to_upper(), Color(1.0, 0.90, 0.36), Color(1.0, 0.80, 0.24, 0.99))
	if _banner_sub_lbl != null:
		_banner_sub_lbl.text = ko_msg
	_push_combat_log("★ K.O.! %s knocked out %s (%s%s)" % [w_name, l_name, zone_pretty, hp_note])

	if _ko_panel != null:
		_ko_sub_lbl.text = ko_msg
		_ko_hint_lbl.text = "Next round in %.1fs  ·  Press R or Strike (J) to rematch now" % _ko_timer
		_ko_panel.visible = true

	# Clear prior floating text callouts so the center-screen "K.O.!" emblem reads cleanly without overlap!
	for vi in range(_active_vfx.size() - 1, -1, -1):
		var vd: Dictionary = _active_vfx[vi]
		if String(vd.get("kind", "")) == "callout":
			var cnd := vd.get("node") as Node
			if cnd != null and is_instance_valid(cnd):
				cnd.queue_free()
			_active_vfx.remove_at(vi)

	_play_confirm_sfx("ko_gong", 0.0, 1.0)
	if l_fig != null:
		_spawn_floor_shockwave(l_fig.global_position, Color(1.0, 0.80, 0.22))
		_spawn_hit_vfx(l_fig.global_position + Vector3(0.0, 0.72, 0.0), true)
	_trigger_fighter_flash(_ko_loser_is_a, Color(1.0, 0.22, 0.16), 0.45)
	_cam_punch = Vector3(0.0, -0.075, 0.0)
	_sync_combat_hud()


func _finish_ko_and_rematch() -> void:
	_ko_active = false
	_ko_timer = 0.0
	if _ko_panel != null:
		_ko_panel.visible = false
	if fighter_a.is_empty() or fighter_b.is_empty():
		return
	for slot_d: Dictionary in [fighter_a, fighter_b]:
		var st := slot_d["stats"] as KCombatStats
		var br := slot_d["brain"] as KCombatBrain
		var fg := slot_d["fig"] as KCharFigure
		var sp: Dictionary = slot_d["spec"]
		st._init_limbs(100.0)
		st.recalculate_derived(true)
		br.idle_clip = _preferred_idle_for_fig(fg, String(sp.get("style", "martial_arts")))
		fg.looping = br.idle_clip
		br._set_state(KCombatBrain.State.IDLE, 0.0)
		br.play_resolved_clip(br.idle_clip)

	var is_polearm := String(fighter_a["spec"].get("style", "")) == "polearm" or String(fighter_b["spec"].get("style", "")) == "polearm"
	var half_sep := 0.82 if is_polearm else 0.56
	(fighter_a["fig"] as KCharFigure).position = Vector3(-half_sep, 0.0, 0.0)
	(fighter_b["fig"] as KCharFigure).position = Vector3(half_sep, 0.0, 0.0)
	_keep_fighters_facing_and_centered(0.2)
	_bout_cooldown = 0.35
	_set_outcome_banner("NEW ROUND · FIGHT!", Color(0.96, 0.90, 0.62), Color(0.78, 0.58, 0.26, 0.92))
	_push_combat_log("New sparring round started — all 7 limbs & Poise restored")
	_sync_combat_hud()


static func _unshaded_mat(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = col
	return m


func _spawn_hit_vfx(pos: Vector3, heavy: bool) -> void:
	var grp := Node3D.new()
	grp.position = pos
	vfx_root.add_child(grp)

	var core_mat := _unshaded_mat(Color(1.0, 0.38, 0.16, 0.95))
	var ring_mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.11
	tm.outer_radius = 0.17
	tm.rings = 24
	tm.ring_segments = 8
	tm.material = core_mat
	ring_mi.mesh = tm
	ring_mi.rotation.z = PI * 0.5
	grp.add_child(ring_mi)

	var shards: Array[Dictionary] = []
	var n_sh := 10 if heavy else 8
	for i in n_sh:
		var ang := TAU * float(i) / float(n_sh)
		var smi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.015, 0.015, 0.19 if heavy else 0.14)
		bm.material = core_mat
		smi.mesh = bm
		var dir := Vector3(cos(ang) * 0.45, sin(ang) * 0.85, sin(ang * 2.0 + 0.4) * 0.45).normalized()
		smi.look_at_from_position(dir * 0.07, dir * 0.65, Vector3.UP)
		grp.add_child(smi)
		shards.append({"mi": smi, "dir": dir})

	_active_vfx.append({"kind": "burst", "node": grp, "ring": ring_mi, "shards": shards, "mat": core_mat, "t": 0.0, "dur": 0.34 if heavy else 0.26, "scale_to": 2.9 if heavy else 2.2})


func _spawn_block_vfx(pos: Vector3) -> void:
	var grp := Node3D.new()
	grp.position = pos
	vfx_root.add_child(grp)

	var mat := _unshaded_mat(Color(1.0, 0.76, 0.24, 0.92))
	var ring_mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.16
	tm.outer_radius = 0.21
	tm.rings = 8   # Crisp octagonal monastic guard glyph!
	tm.ring_segments = 6
	tm.material = mat
	ring_mi.mesh = tm
	ring_mi.rotation.z = PI * 0.5
	grp.add_child(ring_mi)

	_active_vfx.append({"kind": "burst", "node": grp, "ring": ring_mi, "shards": [], "mat": mat, "t": 0.0, "dur": 0.28, "scale_to": 2.1})


func _spawn_parry_vfx(pos: Vector3, perfect: bool) -> void:
	var grp := Node3D.new()
	grp.position = pos
	vfx_root.add_child(grp)

	var col := Color(1.0, 0.94, 0.46, 0.98) if perfect else Color(0.42, 0.95, 1.0, 0.96)
	var mat := _unshaded_mat(col)
	var ring_mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.13
	tm.outer_radius = 0.18
	tm.rings = 24
	tm.ring_segments = 8
	tm.material = mat
	ring_mi.mesh = tm
	ring_mi.rotation.z = PI * 0.5
	grp.add_child(ring_mi)

	var sparks: Array[Dictionary] = []
	for i in 10:
		var ang := TAU * float(i) / 10.0
		var smi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.025, 0.025, 0.18 if perfect else 0.13)
		bm.material = mat
		smi.mesh = bm
		var dir := Vector3(cos(ang) * 0.30, sin(ang), cos(ang * 2.0) * 0.70).normalized()
		smi.look_at_from_position(dir * 0.05, dir * 0.6, Vector3.UP)
		grp.add_child(smi)
		sparks.append({"mi": smi, "dir": dir})

	_active_vfx.append({"kind": "burst", "node": grp, "ring": ring_mi, "shards": sparks, "mat": mat, "t": 0.0, "dur": 0.36 if perfect else 0.28, "scale_to": 2.8 if perfect else 2.2})


func _spawn_floor_shockwave(center: Vector3, col: Color) -> void:
	var grp := Node3D.new()
	grp.position = Vector3(center.x, 0.03, center.z)
	vfx_root.add_child(grp)

	var mat := _unshaded_mat(Color(col.r, col.g, col.b, 0.90))
	var ring_mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.28
	tm.outer_radius = 0.36
	tm.rings = 32
	tm.ring_segments = 8
	tm.material = mat
	ring_mi.mesh = tm
	grp.add_child(ring_mi)

	_active_vfx.append({"kind": "burst", "node": grp, "ring": ring_mi, "shards": [], "mat": mat, "t": 0.0, "dur": 0.42, "scale_to": 3.4})


func _spawn_dodge_vfx(foot_pos: Vector3) -> void:
	_spawn_floor_shockwave(foot_pos, Color(0.46, 0.86, 1.0))


func _spawn_floating_callout(world_pos: Vector3, txt: String, col: Color) -> void:
	var lbl := Label3D.new()
	lbl.text = txt
	lbl.font_size = 34
	lbl.outline_size = 10
	lbl.modulate = col
	lbl.outline_modulate = Color(0.05, 0.04, 0.04, 0.96)
	lbl.pixel_size = 0.0034
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.position = world_pos
	vfx_root.add_child(lbl)
	_active_vfx.append({"kind": "callout", "node": lbl, "col": col, "y0": world_pos.y, "t": 0.0, "dur": 0.85})


func _trigger_fighter_flash(is_a: bool, col: Color, dur: float) -> void:
	var target_f := _flash_a if is_a else _flash_b
	target_f["t"] = dur
	target_f["dur"] = maxf(0.05, dur)
	target_f["col"] = col
	_apply_flash_overlay(fighter_a.get("fig") as KCharFigure if is_a else fighter_b.get("fig") as KCharFigure, col, 0.55)


static func _apply_flash_overlay(fg: KCharFigure, col: Color, alpha: float) -> void:
	if fg == null or not is_instance_valid(fg):
		return
	var ov: StandardMaterial3D = null
	if alpha > 0.01:
		ov = StandardMaterial3D.new()
		ov.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ov.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ov.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		ov.albedo_color = Color(col.r, col.g, col.b, clampf(alpha, 0.0, 0.7))
	for ch in fg.find_children("*", "MeshInstance3D", true, false):
		(ch as MeshInstance3D).material_overlay = ov


func _tick_vfx_and_flashes(dt: float) -> void:
	# Camera punch spring return
	if _cam_punch.length_squared() > 1e-6:
		_cam_punch = _cam_punch.lerp(Vector3.ZERO, clampf(dt * 14.0, 0.0, 1.0))
		if _cam_punch.length_squared() <= 1e-6:
			_cam_punch = Vector3.ZERO
		_place_cam()

	# Fighter hit/guard additive flashes
	for pair in [[_flash_a, fighter_a.get("fig")], [_flash_b, fighter_b.get("fig")]]:
		var fl: Dictionary = pair[0]
		var fg_n := pair[1] as KCharFigure
		if float(fl["t"]) > 0.0:
			fl["t"] = maxf(0.0, float(fl["t"]) - dt)
			var u := float(fl["t"]) / float(fl["dur"])
			_apply_flash_overlay(fg_n, fl["col"] as Color, u * 0.55)

	# 3D bursts & floating callouts
	for i in range(_active_vfx.size() - 1, -1, -1):
		var v: Dictionary = _active_vfx[i]
		v["t"] = float(v["t"]) + dt
		var u := clampf(float(v["t"]) / maxf(0.01, float(v["dur"])), 0.0, 1.0)
		var nd := v.get("node") as Node3D
		if nd == null or not is_instance_valid(nd):
			_active_vfx.remove_at(i)
			continue
		if String(v["kind"]) == "burst":
			var r_mi := v["ring"] as MeshInstance3D
			var sc := lerpf(0.65, float(v["scale_to"]), 1.0 - pow(1.0 - u, 2.0))
			r_mi.scale = Vector3.ONE * sc
			var sh_list: Array = v["shards"]
			for sh in sh_list:
				var smi := sh["mi"] as MeshInstance3D
				var sdir: Vector3 = sh["dir"]
				smi.position = sdir * (0.06 + u * 0.52)
				smi.scale = Vector3.ONE * (1.0 - u * 0.65)
			var mat := v["mat"] as StandardMaterial3D
			mat.albedo_color.a = (1.0 - u) * 0.92
		elif String(v["kind"]) == "callout":
			var lbl := nd as Label3D
			lbl.position.y = float(v["y0"]) + u * 0.22
			var c0: Color = v["col"]
			var fade := 1.0 if u < 0.55 else (1.0 - (u - 0.55) / 0.45)
			lbl.modulate = Color(c0.r, c0.g, c0.b, fade)
			lbl.outline_modulate.a = fade * 0.95
		if u >= 1.0:
			nd.queue_free()
			_active_vfx.remove_at(i)


func _name_for_brain(b: KCombatBrain) -> String:
	if not fighter_a.is_empty() and fighter_a.get("brain") == b:
		return String(fighter_a["spec"]["name"])
	if not fighter_b.is_empty() and fighter_b.get("brain") == b:
		return String(fighter_b["spec"]["name"])
	return b.fighter_id if b != null else "Monk"


func _push_combat_log(line: String) -> void:
	_combat_log_lines.append(line)
	while _combat_log_lines.size() > 4:
		_combat_log_lines.pop_front()
	if _log_lbl != null:
		_log_lbl.text = "\n".join(_combat_log_lines)


func _set_fighter_a_stance(st: KCombatBrain.Stance) -> void:
	if not fighter_a.is_empty() and fighter_a.get("brain") is KCombatBrain:
		var ba := fighter_a["brain"] as KCombatBrain
		var fa := fighter_a["fig"] as KCharFigure
		var style_a := String(fighter_a["spec"].get("style", "martial_arts"))
		ba.set_stance(st)
		# Preserve weapon-authentic idle clip (e.g. spear_guard_low) across stance switches!
		ba.idle_clip = _preferred_idle_for_fig(fa, style_a)
		if fa != null:
			fa.looping = ba.idle_clip
		if ba.state == KCombatBrain.State.IDLE:
			ba.play_resolved_clip(ba.idle_clip)
		var st_nm := "BALANCED"
		for sm in STANCE_META:
			if sm["stance"] == st:
				st_nm = String(sm["short"])
		_push_combat_log("%s switched to %s stance" % [String(fighter_a["spec"]["name"]), st_nm])
	_sync_stance_buttons()
	_sync_combat_hud()


func _sync_stance_buttons() -> void:
	if fighter_a.is_empty() or not (fighter_a.get("brain") is KCombatBrain):
		return
	var cur := (fighter_a["brain"] as KCombatBrain).stance
	for i in _stance_btns.size():
		_stance_btns[i].set_pressed_no_signal(STANCE_META[i]["stance"] == cur)


func _set_attack_slots(cap: int) -> void:
	if combat_director != null:
		combat_director.default_attack_slots = clampi(cap, 1, 3)
		if not fighter_a.is_empty() and fighter_a.get("brain") != null:
			combat_director.set_defender_max_slots(fighter_a["brain"], cap)
		if not fighter_b.is_empty() and fighter_b.get("brain") != null:
			combat_director.set_defender_max_slots(fighter_b["brain"], cap)
	for i in _slot_btns.size():
		_slot_btns[i].set_pressed_no_signal((i + 1) == cap)


func _reset_combat_duel() -> void:
	_rebuild_combat_pair_from_selectors()


func _sync_combat_hud() -> void:
	if _mode != "combat":
		return
	if not fighter_a.is_empty():
		_update_fighter_card(_card_a, fighter_a)
	if not fighter_b.is_empty():
		_update_fighter_card(_card_b, fighter_b)


func _update_fighter_card(card: Dictionary, slot: Dictionary) -> void:
	if card.is_empty() or slot.is_empty():
		return
	var spec: Dictionary = slot["spec"]
	var br: KCombatBrain = slot["brain"]
	var st: KCombatStats = slot["stats"]

	(card["name_lbl"] as Label).text = String(spec["name"])
	var state_names := ["IDLE", "APPROACH", "WINDUP", "ACTIVE", "RECOVERY", "PARRY", "BLOCK", "DODGE", "STAGGER", "DOWNED", "RELOAD"]
	var sname: String = state_names[clampi(int(br.state), 0, state_names.size() - 1)]
	var is_ko_out: bool = st.is_incapacitated() or (_ko_active and ((slot.get("brain") == fighter_a.get("brain")) == _ko_loser_is_a))
	if is_ko_out:
		sname = "KO · OUT COLD"
	elif br.has_riposte():
		sname = "RIPOSTE!"
	elif combat_director != null and combat_director.tactical_paused:
		sname = "PAUSED (%d)" % br.paused_queue.size()
	var st_short := "BAL"
	for sm in STANCE_META:
		if sm["stance"] == br.stance:
			st_short = String(sm["short"])
			break
	var state_lbl_ctrl := card["state_lbl"] as Label
	state_lbl_ctrl.text = "[%s · %s]" % [st_short, sname]
	state_lbl_ctrl.add_theme_color_override("font_color", Color(1.0, 0.36, 0.30) if is_ko_out else Color(0.95, 0.95, 0.98))
	(card["sub_lbl"] as Label).text = String(spec["title"])
	# the animation now: its name, where it is in it and its length; then the move it belongs to with the numbers the
	# exchange uses (combat-links.json), kept on the card until the next move so it can be read
	var fig_c: Variant = slot.get("fig")
	var pos_s := 0.0
	var len_s := br.get_clip_duration(br.current_clip) if br.current_clip != "" else 0.0
	if fig_c is KCharFigure and (fig_c as KCharFigure).player != null and (fig_c as KCharFigure).player.current_animation != "":
		pos_s = (fig_c as KCharFigure).player.current_animation_position
		len_s = (fig_c as KCharFigure).player.current_animation_length
	(card["anim_lbl"] as Label).text = "Anim: %s   %.2f / %.2f s" % [br.current_clip if br.current_clip != "" else "-", pos_s, len_s]
	var lk: Dictionary = br.active_attack_link
	if not lk.is_empty():
		card["last_move"] = lk
	elif card.get("last_move") is Dictionary:
		lk = card["last_move"]
	if lk.is_empty():
		(card["move_lbl"] as Label).text = "Move: -"
	else:
		(card["move_lbl"] as Label).text = "%s: %s (%s) · dmg %.0f %s · poise %.0f · aims %s
lands %.2f s at %.2f m up · reach %.2f m · skill %.0f+" % [
			"Move" if not br.active_attack_link.is_empty() else "Last move", String(lk.get("label", lk.get("attack", "?"))), String(lk.get("style", "?")),
			float(lk.get("base_dmg", 0.0)), String(lk.get("dmg_type", "")), float(lk.get("poise_dmg", 0.0)), String(lk.get("target_zone", "?")).replace("_", " "),
			float(lk.get("hit_t", 0.0)), float(lk.get("hit_y", 0.0)), float(lk.get("dist_m", 0.0)), float(lk.get("skill_min", 0.0))]
	(card["skill_lbl"] as Label).text = "MA %.0f · ATK %.0f · DEF %.0f · DOD %.0f · TGH %.0f" % [
		st.martial_arts, st.melee_attack, st.melee_defense, st.dodge, st.toughness
	]

	_set_bar_value(card["poise"], st.poise, st.max_poise, false)
	_set_bar_value(card["focus"], st.focus, st.max_focus, false)

	var lw: Dictionary = card["limbs"]
	for lm in LIMB_ORDER:
		var k := String(lm["key"])
		var ld: Dictionary = st.limbs[k]
		_set_bar_value(lw[k], float(ld["hp"]), float(ld["max_hp"]), true, bool(ld["crippled"]), bool(ld["severed"]))


func _set_bar_value(w: Dictionary, val: float, max_val: float, is_limb: bool, crippled := false, severed := false) -> void:
	var bar := w["bar"] as ProgressBar
	var fill := w["fill"] as StyleBoxFlat
	var vlbl := w["val"] as Label
	bar.max_value = maxf(1.0, max_val)
	bar.value = clampf(val, 0.0, bar.max_value)
	vlbl.text = "SEV" if severed else "%d" % int(round(val))
	if is_limb:
		var ratio := val / maxf(1.0, max_val)
		if severed or crippled or val < 0.0 or ratio < 0.25:
			fill.bg_color = Color(0.86, 0.22, 0.20)
			vlbl.add_theme_color_override("font_color", Color(1.0, 0.42, 0.36) if val < 0.0 else Color(0.92, 0.93, 0.95))
		elif ratio < 0.65:
			fill.bg_color = Color(0.88, 0.66, 0.20)
			vlbl.add_theme_color_override("font_color", Color(0.98, 0.88, 0.56))
		else:
			fill.bg_color = w["base_col"]
			vlbl.add_theme_color_override("font_color", Color(0.92, 0.93, 0.95))


# ---------------------------------------------------------------------------
# Single-Stranger Character Lab Rebuild
# ---------------------------------------------------------------------------

func _roll() -> void:
	if active_tab == "combat":
		_reset_combat_duel()
		return
	if active_tab == "wardrobe" and tab_wardrobe != null:
		tab_wardrobe.roll_stranger()
		fig = tab_wardrobe.fig
		return
	seed_val += 1
	_rebuild()


func _rebuild() -> void:
	var body: String = body_opt.get_item_text(maxi(0, body_opt.selected)) if (body_opt != null and body_opt.item_count > 0) else "mpfb_male"
	if not has_pieces(body):
		info_lbl.text = "No pieces for %s in res://data/characters/pieces/ (make_mpfb.py, then sync_core.py)." % body
		return
	if fig != null:
		if fig.get_parent() != null:
			fig.get_parent().remove_child(fig)
		fig.queue_free()
		fig = null
	fig = KCharFigure.new()
	fig.load_body(DIR, body)
	lab_root.add_child(fig)
	var people = peoples[people_opt.selected] if people_opt.selected >= 0 and people_opt.selected < peoples.size() else null
	fig.apply(KChar.stranger(seed_val, fig.kit, people))
	var prev := clip_opt.get_item_text(clip_opt.selected) if clip_opt.selected >= 0 else "idle"
	clip_opt.clear()
	var sel := 0
	var i := 0
	for c in fig.skel.get("clips", []):
		var nm := str(c.get("name", ""))
		if nm == "":
			continue
		clip_opt.add_item(nm)
		if nm == prev:
			sel = i
		i += 1
	if clip_opt.item_count > 0:
		clip_opt.select(sel)
		fig.play(clip_opt.get_item_text(sel))
	_target = Vector3(0, 0.95 * fig.size, 0)
	_dist = 4.2 * fig.size
	_place_cam()
	info_lbl.text = "%s, %s, seed %d" % [body, str(people.get("name", "no people")) if people is Dictionary else "no people", seed_val]


# ---------------------------------------------------------------------------
# Input, Per-Frame Loop, Hover Inspector & GPU `--shot=` / Batch Capture
# ---------------------------------------------------------------------------

func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		var mb := e as InputEventMouseButton
		if not mb.pressed and mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			_drag = false
	elif e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).keycode == KEY_F2:
		get_viewport().set_input_as_handled()
		KratorGalleryNav.return_to_gallery(get_tree())


func _is_typing_in_text_control() -> bool:
	var vp: Viewport = get_viewport()
	if vp == null:
		return false
	var fc: Control = vp.gui_get_focus_owner()
	return fc is LineEdit or fc is TextEdit


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		var mb := e as InputEventMouseButton
		if mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			_drag = mb.pressed
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_dist = maxf(0.7, _dist / 1.1)
			_place_cam()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_dist = minf(40.0, _dist * 1.1)
			_place_cam()
	elif e is InputEventMouseMotion and _drag:
		var mm := e as InputEventMouseMotion
		_yaw -= mm.relative.x * 0.008
		_pitch = clampf(_pitch + mm.relative.y * 0.006, -1.2, 0.6)
		_place_cam()
	elif e is InputEventKey and e.pressed and not e.echo:
		var k := (e as InputEventKey).keycode
		if k == KEY_F2 or k == KEY_ESCAPE:
			if k == KEY_ESCAPE and _is_typing_in_text_control():
				var fc_esc: Control = get_viewport().gui_get_focus_owner()
				if fc_esc != null:
					fc_esc.release_focus()
				return
			_return_to_launcher_or_gallery()
			return

		if _is_typing_in_text_control():
			return

		if k == KEY_1:
			switch_studio_tab("wardrobe")
		elif k == KEY_2:
			switch_studio_tab("anim")
		elif k == KEY_3:
			switch_studio_tab("arms")
		elif k == KEY_4:
			switch_studio_tab("combat")
		elif k == KEY_5:
			switch_studio_tab("trade")
		elif k == KEY_K or k == KEY_M:
			_toggle_mode()
		elif k == KEY_R:
			_roll()
		elif k == KEY_T:
			var sample_say := "Welcome, traveler! Watch your footing on the stone steps, and mind the evening wind."
			# through call(): a direct call to a method this script does not define is a parse error, has_method guard or not
			var figs_now: Array = call("_get_current_tab_figures") if has_method("_get_current_tab_figures") else ([fig] if fig != null else [])
			if figs_now.is_empty() and fig != null:
				figs_now = [fig]
			for fv in figs_now:
				if fv is KCharFigure and is_instance_valid(fv):
					var kf := fv as KCharFigure
					if kf.is_saying() or kf.talking:
						kf.stop_say()
						kf.talking = false
					else:
						kf.say(sample_say)
		elif k == KEY_I:
			_inspect_on = not _inspect_on
			if _btn_insp != null:
				_btn_insp.set_pressed_no_signal(_inspect_on)
			if not _inspect_on and _tip_panel != null:
				_tip_panel.visible = false
		elif active_tab == "trade" and k == KEY_E and tab_trade != null:
			tab_trade.trigger_active_station()
		elif active_tab == "combat":
			if k == KEY_SPACE and combat_director != null:
				var p := combat_director.toggle_tactical_pause()
				if _pause_btn != null:
					_pause_btn.set_pressed_no_signal(p)
				_sync_combat_hud()
			elif k == KEY_J:
				_trigger_manual_move("strike")
			elif k == KEY_U:
				_trigger_manual_move("kick")
			elif k == KEY_L:
				_trigger_manual_move("sweep")
			elif k == KEY_F:
				_trigger_manual_move("parry")
			elif k == KEY_D:
				_trigger_manual_move("dodge")


func _process(dt: float) -> void:
	if _quick_shot_timer > 0.0:
		_quick_shot_timer -= dt
		if _quick_shot_timer <= 0.0 and _quick_shot_lbl != null:
			_quick_shot_lbl.visible = false

	if cli_batch != null and cli_batch.active:
		cli_batch.tick_batch()
		return

	var sdt: float = clampf(dt, 0.0, 0.05)
	match active_tab:
		"wardrobe":
			if tab_wardrobe != null:
				tab_wardrobe.step_tab(sdt)
				fig = tab_wardrobe.fig
		"anim":
			if tab_anim != null:
				tab_anim.step_tab(sdt)
		"arms":
			if tab_arsenal != null:
				tab_arsenal.step_tab(sdt)
		"combat":
			if _shot_path == "":
				_step_combat_frame(sdt)
			_sync_combat_hud()
		"trade":
			if tab_trade != null:
				tab_trade.step_tab(sdt)

	_handle_shot_capture()
	_update_hover_inspector()


func _handle_shot_capture() -> void:
	if _shot_path == "" or _shot_saved:
		return
	_shot_frames += 1
	if _shot_frames < 18:
		return
	_shot_saved = true
	var vp := get_viewport()
	if vp != null and vp.get_texture() != null:
		var img := vp.get_texture().get_image()
		if img != null:
			var abs_dir := _shot_path.get_base_dir()
			if abs_dir != "":
				DirAccess.make_dir_recursive_absolute(abs_dir)
			var err := img.save_png(_shot_path)
			print("character_lab: saved shot (%dx%d, err=%d) -> %s" % [img.get_width(), img.get_height(), err, _shot_path])
	get_tree().quit()


func _update_hover_inspector() -> void:
	if _tip_panel == null or cam == null:
		return
	if not (_inspect_on or Input.is_key_pressed(KEY_ALT)):
		_tip_panel.visible = false
		return

	var mpos := get_viewport().get_mouse_position()
	var ro := cam.project_ray_origin(mpos)
	var rd := cam.project_ray_normal(mpos)

	if active_tab == "combat":
		for slot in [fighter_a, fighter_b]:
			if slot.is_empty() or slot.get("fig") == null:
				continue
			var cf := slot["fig"] as KCharFigure
			var cbox := AABB(cf.global_position + Vector3(-0.48 * cf.size, 0.0, -0.48 * cf.size), Vector3(0.96 * cf.size, 1.95 * cf.size, 0.96 * cf.size))
			var hit_c: Variant = cbox.intersects_ray(ro, rd)
			if hit_c is Vector3:
				var sp: Dictionary = slot["spec"]
				var st: KCombatStats = slot["stats"]
				var br: KCombatBrain = slot["brain"]
				var mesh_cnt := cf.find_children("*", "MeshInstance3D", true, false).size()
				_tip_lbl.text = "%s — %s\nCulture: %s · Tier: %s · Clip: %s\nPoise: %.0f/%.0f · MA %.0f · DEF %.0f · DOD %.0f · %d meshes" % [
					String(sp["name"]), String(sp["title"]), String(sp["people"]), String(sp["tier"]),
					br.current_clip, st.poise, st.max_poise, st.martial_arts, st.melee_defense, st.dodge, mesh_cnt
				]
				_tip_panel.reset_size()
				_tip_panel.position = mpos + Vector2(16, 16)
				_tip_panel.visible = true
				return
		_tip_panel.visible = false
		return

	var figs_arr: Array = _active_tab_figures()
	for fv: Variant in figs_arr:
		var fg: KCharFigure = fv as KCharFigure
		if fg == null or not is_instance_valid(fg):
			continue
		var fbox := AABB(fg.global_position + Vector3(-0.55 * fg.size, 0.0, -0.45 * fg.size), Vector3(1.10 * fg.size, 1.95 * fg.size, 0.90 * fg.size))
		var hit_f: Variant = fbox.intersects_ray(ro, rd)
		if hit_f is Vector3:
			var mesh_n: int = fg.find_children("*", "MeshInstance3D", true, false).size()
			var cur_c: String = fg.player.current_animation if (fg.player != null and fg.player.current_animation != "") else fg.looping
			_tip_lbl.text = "Tab: %s · Node: %s\nClip: %s · Scale: %.2f · %d mesh pieces · %.1f m away" % [
				active_tab, fg.name, cur_c, fg.size, mesh_n, ro.distance_to(hit_f as Vector3)
			]
			_tip_panel.reset_size()
			_tip_panel.position = mpos + Vector2(16, 16)
			_tip_panel.visible = true
			return
	_tip_panel.visible = false
