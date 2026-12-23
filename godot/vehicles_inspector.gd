# Walkable & Flyable Godot-native 3D Inspector for all Krator Vessels, Mechs, Walkers & Vehicles (`res://vehicles_inspector.tscn`).
# Reachable from the main Krator Worlds Gallery (`res://gallery.tscn` -> "Vehicles & Vessels ->" or any Vehicle/Vessel card).
# Features:
#   - 6 Complete Collections (134 classes, 193 prototypes):
#       1. `ringsea`        — 50 Ring Sea, Dalab Lake, Eternian Canal & Xanadu Lake watercraft at true y=0 waterline
#       2. `port-ships`     —  5 Monumental Ancient Port ocean ships & submarines (intact & floating-town variants)
#       3. `mechs`          — 31 Ancient, Iziz & Stalker war-walkers & mechs (posed IK stance + painted legion banners)
#       4. `extraplanar`    —  4 Extraplanar rigged walkers & hunters
#       5. `motor-vehicles` — 23 Motor vehicles, crawlers, aircraft & Line rolling stock across 8 factions
#       6. `carts-sleds`    — 21 Cultural caravan carts, carved vardos, wagons, sleds, litters & Ancient standard-gauge rail
#   - Realistic Ring Sea Harbor Basin at y=0 (animated Gerstner/ripple shader with Beer-Lambert depth absorption so
#     submerged bronze rams, keels, outriggers, and submarine hulls remain subtly visible below the waterline!)
#   - Walkable Stone Head-Quay + Timber Finger Piers + Boarding Gangplanks onto every ship's deck (`deckY`)
#   - Proving-Ground Motor Pool & Standard-Gauge Steel Rail Yard for Mechs, Motor Vehicles, Rolling Stock & Carts,
#     complete with 1.75 m human scale figures and 3D placards
#   - Searchable Browser Drawer (`B`) with Category & Faction/Culture filters, Variant selector (`v0..v3` + `All Vars`),
#     Dusk/Night pooled `SpotLight3D` headlights & `OmniLight3D` lanterns, Free Fly (`F`), 1st/3rd-Person Walk (`V`),
#     Pin (`C`), Inspector (`I`), Polygon Measure (`P`), Minimap (`M`), and `<< Gallery (F2)`.
extends Node3D

const KTexWire := preload("res://krator/ktex_wire.gd")
const SkyScript := preload("res://krator/sky.gd")
const LoaderScript := preload("res://krator/vehicles_loader.gd")
const ObjectsNav := preload("res://krator/krator_objects_nav.gd")
const StudioData := preload("res://krator/character_lab/studio_data.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")

const LIGHT_AUTO := "auto"
const LIGHT_ON := "on"
const LIGHT_OFF := "off"

const MAX_ACTIVE_SPOTS := 24
const MAX_ACTIVE_OMNIS := 48

const WATER_SHADER_CODE := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 shallow_col : source_color = vec3(0.085, 0.34, 0.35);
uniform vec3 deep_col : source_color = vec3(0.020, 0.105, 0.16);
uniform float wave_amp = 0.042;
uniform float clarity_m = 4.5;

varying vec3 v_world;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float w1 = sin(dot(wp.xz, vec2(0.38, 0.21)) + TIME * 1.25);
	float w2 = sin(dot(wp.xz, vec2(-0.29, 0.44)) - TIME * 0.95) * 0.65;
	VERTEX.y += (w1 + w2) * wave_amp;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float cam_dist = length(v_world - INV_VIEW_MATRIX[3].xyz);
	float dist_aa = 1.0 / (1.0 + cam_dist * 0.022);

	vec2 xz = v_world.xz;
	float ph1 = dot(xz, vec2(0.86, 0.51)) * 1.35 + TIME * 1.15;
	float ph2 = dot(xz, vec2(-0.42, 0.91)) * 2.15 - TIME * 1.45;
	float ph3 = dot(xz, vec2(0.64, -0.77)) * 3.40 + TIME * 1.85;
	float ph4 = dot(xz, vec2(-0.93, -0.36)) * 0.72 - TIME * 0.75;

	vec2 grad = (
		vec2(0.86, 0.51) * cos(ph1) * 0.032 +
		vec2(-0.42, 0.91) * cos(ph2) * 0.024 +
		vec2(0.64, -0.77) * cos(ph3) * 0.015 * dist_aa +
		vec2(-0.93, -0.36) * cos(ph4) * 0.028
	) * dist_aa;
	vec3 wn = normalize(vec3(grad.x, 1.0, grad.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);

	float raw_d = texture(depth_tex, SCREEN_UV).r;
	vec4 ndc = vec4(SCREEN_UV * 2.0 - 1.0, raw_d, 1.0);
	vec4 view_bg = INV_PROJECTION_MATRIX * ndc;
	view_bg.xyz /= max(1e-6, view_bg.w);
	float water_depth = max(0.0, (-view_bg.z) - (-VERTEX.z));

	float absorb = 1.0 - exp(-water_depth / max(0.35, clarity_m));
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	vec3 base = mix(shallow_col, deep_col, clamp(absorb * 1.15, 0.0, 1.0));

	ALBEDO = base;
	ROUGHNESS = mix(0.065, 0.13, 1.0 - dist_aa);
	METALLIC = 0.04;
	SPECULAR = 0.70;
	ALPHA = clamp(mix(0.36, 0.94, absorb) + fres * 0.45, 0.38, 0.97);
}
"""

var loader: LoaderScript = null
var manifest: Dictionary = {}
var collection_ids: Array = []

var current_collection := "ringsea"   # "all" or one of the 6 collection IDs
var current_culture := ""             # "" = all cultures in active collection
var current_variant := 0              # 0..3
var show_all_variants := false        # when true, spawns every variant v0..vN side by side
var lighting_mode := LIGHT_AUTO
var placards_visible := true
var units_visible := true
var sdfgi_on := false
var clock_rate := 0.0

var sky: Node3D = null
var host_ui: KratorHostUI = null
var stage_root: Node3D = null
var units_root: Node3D = null
var placard_root: Node3D = null
var lights_root: Node3D = null
var water_mat: ShaderMaterial = null

var placed_units: Array = []          # Array[Dictionary] of placed vessels/mechs/vehicles
var all_fixtures: Array = []          # [{world_pos, world_dir, kind, color, range, amp, bulb_mi}]
var spot_pool: Array[SpotLight3D] = []
var omni_pool: Array[OmniLight3D] = []
var active_light_count := 0

# Walker & Camera
var walker: CharacterBody3D = null
var walker_mesh: MeshInstance3D = null
var avatar_rig: PlayerAvatar.WalkerAvatarRig = null
var cam: Camera3D = null
var walk_mode := false                # Free-fly overview by default so giant ships/mechs frame majestically; `F` walks piers/decks!
var first_person := true
var speed_mult := 1.0
var yaw := 0.0
var pitch := -0.18
var tp_dist := 6.0
var _dragging_look := false
var _dragging_pan := false
var _press_pos := Vector2.ZERO

# Pin, Inspector & Polygon Measure
var has_pin := false
var pin_pos := Vector3.ZERO
var pin_node: Node3D = null
var poly_pts: Array[Vector3] = []
var poly_node: Node3D = null
var last_inspect_title := ""
var last_inspect_body := ""
var _inspect_pinned := false

# Extra UI controls & Searchable Browser Drawer
var summary_lbl: Label = null
var culture_opt: OptionButton = null
var var_btns := {}
var btn_all_vars: Button = null
var light_btns := {}
var drawer_panel: PanelContainer = null
var objects_nav_drawer: Dictionary = {}
var btn_nav_drawer: Button = null
var _init_open_nav := false
var _commented_obj_key: String = ""
var _commented_obj_label: String = ""
var _obj_comment_target_lbl: Label = null
var _obj_comment_badge_lbl: Label = null
var _obj_comment_edit: TextEdit = null
var _obj_comment_copy_btn: Button = null

# Shared procedural materials
var _mat_pier_wood: StandardMaterial3D = null
var _mat_pier_pile: StandardMaterial3D = null
var _mat_quay_stone: StandardMaterial3D = null
var _mat_display_wall: StandardMaterial3D = null
var _mat_bollard: StandardMaterial3D = null
var _mat_proving_ground: StandardMaterial3D = null
var _mat_pad_concrete: StandardMaterial3D = null
var _mat_pad_trim: StandardMaterial3D = null
var _mat_ballast: StandardMaterial3D = null
var _mat_sleeper: StandardMaterial3D = null
var _mat_rail_steel: StandardMaterial3D = null
var _mat_scale_human: StandardMaterial3D = null
var _human_mesh: ArrayMesh = null
var _placard_post_mesh: CylinderMesh = null

# CLI / Screenshot automation
var _cli_piece := ""
var _cli_keys := PackedStringArray()
var _cli_anchor := ""
var _cli_view := ""
var _cli_cam := ""
var _cli_inspect_center := false
var _shot_path := ""
var _shot_frames := 0
var _elapsed := 0.0


func _ready() -> void:
	loader = LoaderScript.new("res://data/vehicles")
	manifest = loader.manifest
	collection_ids = loader.collection_ids.duplicate()
	if collection_ids.is_empty():
		collection_ids = ["ringsea", "port-ships", "mechs", "extraplanar", "motor-vehicles", "carts-sleds"]

	_init_shared_materials()
	_parse_startup_context()
	_setup_sky()
	_setup_walker_and_camera()
	_setup_markers()
	_setup_light_pools()
	_setup_ui()
	_rebuild_stage()
	_apply_cli_initial_view()
	if _init_open_nav:
		_toggle_drawer(true)


func _parse_startup_context() -> void:
	if ObjectsNav.pending_collection_id != "":
		if ObjectsNav.pending_collection_id == "all" or collection_ids.has(ObjectsNav.pending_collection_id):
			current_collection = ObjectsNav.pending_collection_id
		if ObjectsNav.pending_piece_key != "":
			_cli_piece = ObjectsNav.pending_piece_key
		if ObjectsNav.pending_walk:
			_cli_view = "walk"
		ObjectsNav.pending_collection_id = ""
		ObjectsNav.pending_piece_key = ""
		ObjectsNav.pending_walk = false

	var pe := KratorGalleryNav.pending_entry
	if not pe.is_empty():
		if pe.has("collection_id"):
			var pc := str(pe["collection_id"])
			if pc == "all" or collection_ids.has(pc):
				current_collection = pc
		if pe.has("culture"):
			current_culture = str(pe["culture"])
		if pe.has("piece_key") and str(pe["piece_key"]) != "":
			_cli_piece = str(pe["piece_key"])
		if bool(pe.get("walk", false)):
			_cli_view = "walk"

	for arg in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if arg.begins_with("--collection="):
			var cid := arg.trim_prefix("--collection=").strip_edges()
			if cid == "all" or collection_ids.has(cid):
				current_collection = cid
		elif arg.begins_with("--culture="):
			current_culture = arg.trim_prefix("--culture=").strip_edges()
		elif arg.begins_with("--keys="):
			_cli_keys = arg.trim_prefix("--keys=").strip_edges().split(",", false)
		elif arg.begins_with("--anchor="):
			_cli_anchor = arg.trim_prefix("--anchor=").strip_edges().to_lower()
		elif arg.begins_with("--piece="):
			_cli_piece = arg.trim_prefix("--piece=").strip_edges()
			# Automatically switch to the collection owning _cli_piece if needed
			var owner_col := _find_collection_for_piece(_cli_piece)
			if owner_col != "" and current_collection != "all":
				current_collection = owner_col
		elif arg.begins_with("--variant="):
			var vs := arg.trim_prefix("--variant=").strip_edges().to_lower()
			if vs == "all":
				show_all_variants = true
			else:
				current_variant = clampi(int(vs), 0, 3)
				show_all_variants = false
		elif arg.begins_with("--view="):
			_cli_view = arg.trim_prefix("--view=").strip_edges().to_lower()
		elif arg.begins_with("--cam="):
			_cli_cam = arg.trim_prefix("--cam=").strip_edges()
		elif arg.begins_with("--hour="):
			var hv := float(arg.trim_prefix("--hour="))
			set_meta("_init_hour", fposmod(hv, 24.0))
		elif arg.begins_with("--lights="):
			var lm := arg.trim_prefix("--lights=").strip_edges().to_lower()
			if lm in [LIGHT_AUTO, LIGHT_ON, LIGHT_OFF]:
				lighting_mode = lm
		elif arg == "--hide-ui":
			set_meta("_init_hide_ui", true)
		elif arg == "--open-nav":
			_init_open_nav = true
		elif arg == "--third-person":
			first_person = false
		elif arg == "--first-person":
			first_person = true
		elif arg == "--inspect-center":
			_cli_inspect_center = true
		elif arg.begins_with("--shot="):
			_shot_path = arg.trim_prefix("--shot=").strip_edges()


func _find_collection_for_piece(pkey: String) -> String:
	var cols: Dictionary = manifest.get("collections", {})
	for cid_v in collection_ids:
		var cid := str(cid_v)
		var cinfo: Dictionary = cols.get(cid, {})
		var pmap: Dictionary = cinfo.get("pieces", {})
		if pmap.has(pkey):
			return cid
	return ""


func _init_shared_materials() -> void:
	_mat_pier_wood = StandardMaterial3D.new()
	_mat_pier_wood.albedo_color = Color(0.36, 0.27, 0.19)
	_mat_pier_wood.roughness = 0.86
	KTexWire.dress(_mat_pier_wood, "wood.weathered_brown_planks", 2.0)

	_mat_pier_pile = StandardMaterial3D.new()
	_mat_pier_pile.albedo_color = Color(0.22, 0.17, 0.12)
	_mat_pier_pile.roughness = 0.92
	KTexWire.dress(_mat_pier_pile, "wood.beam", 1.4)

	_mat_quay_stone = StandardMaterial3D.new()
	_mat_quay_stone.albedo_color = Color(0.52, 0.48, 0.41)
	_mat_quay_stone.roughness = 0.88
	KTexWire.dress(_mat_quay_stone, "stone.cut", 2.0)

	_mat_display_wall = StandardMaterial3D.new()
	_mat_display_wall.albedo_color = Color(0.68, 0.64, 0.56)
	_mat_display_wall.roughness = 0.89
	KTexWire.dress(_mat_display_wall, "plaster.white_stucco_02", 2.4)

	_mat_bollard = StandardMaterial3D.new()
	_mat_bollard.albedo_color = Color(0.18, 0.16, 0.14)
	_mat_bollard.metallic = 0.55
	_mat_bollard.roughness = 0.48
	KTexWire.dress(_mat_bollard, "metal.iron", 0.8)

	_mat_proving_ground = StandardMaterial3D.new()
	_mat_proving_ground.albedo_color = Color(0.38, 0.35, 0.30)
	_mat_proving_ground.roughness = 0.93
	KTexWire.dress(_mat_proving_ground, "concrete.slab", 3.0)

	_mat_pad_concrete = StandardMaterial3D.new()
	_mat_pad_concrete.albedo_color = Color(0.46, 0.43, 0.38)
	_mat_pad_concrete.roughness = 0.84
	KTexWire.dress(_mat_pad_concrete, "concrete.brushed_concrete", 2.5)

	_mat_pad_trim = StandardMaterial3D.new()
	_mat_pad_trim.albedo_color = Color(0.68, 0.56, 0.32)
	_mat_pad_trim.metallic = 0.35
	_mat_pad_trim.roughness = 0.58
	KTexWire.dress(_mat_pad_trim, "metal.brass.burnished", 0.8)

	_mat_ballast = StandardMaterial3D.new()
	_mat_ballast.albedo_color = Color(0.30, 0.28, 0.26)
	_mat_ballast.roughness = 0.95
	KTexWire.dress(_mat_ballast, "ground.ballast.rail", 1.2)

	_mat_sleeper = StandardMaterial3D.new()
	_mat_sleeper.albedo_color = Color(0.26, 0.20, 0.15)
	_mat_sleeper.roughness = 0.88
	KTexWire.dress(_mat_sleeper, "wood.beam", 1.4)

	_mat_rail_steel = StandardMaterial3D.new()
	_mat_rail_steel.albedo_color = Color(0.56, 0.58, 0.62)
	_mat_rail_steel.metallic = 0.82
	_mat_rail_steel.roughness = 0.32
	KTexWire.dress(_mat_rail_steel, "metal.steel.brushed", 0.8)

	_mat_scale_human = StandardMaterial3D.new()
	_mat_scale_human.albedo_color = Color(0.76, 0.62, 0.38)
	_mat_scale_human.metallic = 0.25
	_mat_scale_human.roughness = 0.55
	_human_mesh = _build_scale_human_mesh()
	if _human_mesh.get_surface_count() > 0:
		_human_mesh.surface_set_material(0, _mat_scale_human)

	_placard_post_mesh = CylinderMesh.new()
	_placard_post_mesh.top_radius = 0.032
	_placard_post_mesh.bottom_radius = 0.042
	_placard_post_mesh.height = 1.42
	_placard_post_mesh.material = _mat_bollard

	var wsh := Shader.new()
	wsh.code = WATER_SHADER_CODE
	water_mat = ShaderMaterial.new()
	water_mat.shader = wsh


static func _build_scale_human_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Plinth disc + legs + torso + head = exact 1.75 m human surveyor silhouette
	var parts := [
		[Vector3(0.0, 0.015, 0.0), Vector3(0.42, 0.03, 0.42)],
		[Vector3(-0.09, 0.44, 0.0), Vector3(0.11, 0.82, 0.12)],
		[Vector3(0.09, 0.44, 0.0), Vector3(0.11, 0.82, 0.12)],
		[Vector3(0.0, 1.14, 0.0), Vector3(0.36, 0.60, 0.20)],
		[Vector3(-0.23, 1.12, 0.0), Vector3(0.09, 0.54, 0.10)],
		[Vector3(0.23, 1.12, 0.0), Vector3(0.09, 0.54, 0.10)],
		[Vector3(0.0, 1.60, 0.0), Vector3(0.21, 0.26, 0.21)],
	]
	for p_v in parts:
		var pa: Array = p_v
		var c: Vector3 = pa[0]
		var s: Vector3 = pa[1] * 0.5
		var v := [
			c + Vector3(-s.x, -s.y, -s.z), c + Vector3(s.x, -s.y, -s.z),
			c + Vector3(s.x, s.y, -s.z), c + Vector3(-s.x, s.y, -s.z),
			c + Vector3(-s.x, -s.y, s.z), c + Vector3(s.x, -s.y, s.z),
			c + Vector3(s.x, s.y, s.z), c + Vector3(-s.x, s.y, s.z),
		]
		var faces := [
			[0, 1, 2, 3, Vector3(0, 0, -1)], [5, 4, 7, 6, Vector3(0, 0, 1)],
			[4, 0, 3, 7, Vector3(-1, 0, 0)], [1, 5, 6, 2, Vector3(1, 0, 0)],
			[3, 2, 6, 7, Vector3(0, 1, 0)], [4, 5, 1, 0, Vector3(0, -1, 0)],
		]
		for f_v in faces:
			var f: Array = f_v
			var n: Vector3 = f[4]
			for idx_i in [f[0], f[2], f[1], f[0], f[3], f[2]]:
				st.set_normal(n)
				st.add_vertex(v[int(idx_i)])
	return st.commit()


func _setup_sky() -> void:
	sky = SkyScript.new()
	sky.name = "KratorSky"
	sky.hour = float(get_meta("_init_hour", 10.5))
	sky.running = false
	add_child(sky)

	KratorWeather.apply({"weather": 0.42, "wet": 0.0, "aridity": 0.20})
	KratorDetail.apply({"detail": 0.55, "tangents": true})
	if sky.sun != null:
		sky.sun.shadow_enabled = true
		sky.sun.directional_shadow_max_distance = 520.0
		sky.sun.directional_shadow_split_1 = 0.05
		sky.sun.directional_shadow_split_2 = 0.16
		sky.sun.directional_shadow_split_3 = 0.42
		sky.sun.directional_shadow_blend_splits = true
	if sky.env != null:
		sky.env.tonemap_mode = Environment.TONE_MAPPER_AGX
		sky.env.tonemap_agx_contrast = 1.18
		sky.env.ambient_light_sky_contribution = 0.88
		sky.env.ambient_light_color = Color(0.76, 0.72, 0.64)
		sky.env.ambient_light_energy = 1.30
		if RenderingServer.get_current_rendering_method() != "gl_compatibility" and DisplayServer.get_name() != "headless":
			sky.env.ssao_enabled = true
			sky.env.ssao_radius = 0.95
			sky.env.ssao_intensity = 1.10
			sky.env.ssao_power = 1.30


func _setup_walker_and_camera() -> void:
	walker = CharacterBody3D.new()
	walker.name = "InspectorWalker"
	walker.floor_snap_length = 0.48
	walker.floor_max_angle = deg_to_rad(52.0)
	walker.floor_stop_on_slope = true
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.72
	col.shape = cap
	col.position = Vector3(0.0, 0.86, 0.0)
	walker.add_child(col)

	walker_mesh = MeshInstance3D.new()
	var body_cap := CapsuleMesh.new()
	body_cap.radius = 0.28
	body_cap.height = 1.66
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.80, 0.64, 0.36)
	wmat.roughness = 0.62
	body_cap.material = wmat
	walker_mesh.mesh = body_cap
	walker_mesh.position = Vector3(0.0, 0.83, 0.0)
	walker_mesh.visible = false
	walker.add_child(walker_mesh)
	add_child(walker)
	avatar_rig = PlayerAvatar.attach_to_walker(walker, 0.0, walker_mesh)

	cam = Camera3D.new()
	cam.name = "InspectorCamera"
	cam.fov = 60.0
	cam.near = 0.15
	cam.far = 9000.0
	cam.current = true
	add_child(cam)


func _setup_markers() -> void:
	pin_node = Node3D.new()
	pin_node.name = "CursorPin"
	pin_node.visible = false
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.albedo_color = Color(1.0, 0.82, 0.28)
	var stem := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.05
	cyl.bottom_radius = 0.05
	cyl.height = 2.6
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


func _setup_light_pools() -> void:
	lights_root = Node3D.new()
	lights_root.name = "LightPools"
	add_child(lights_root)

	for i in MAX_ACTIVE_SPOTS:
		var sp := SpotLight3D.new()
		sp.name = "Spot_%d" % i
		sp.visible = false
		sp.shadow_enabled = false
		sp.spot_angle = 36.0
		sp.spot_attenuation = 1.35
		lights_root.add_child(sp)
		spot_pool.append(sp)

	for i in MAX_ACTIVE_OMNIS:
		var om := OmniLight3D.new()
		om.name = "Omni_%d" % i
		om.visible = false
		om.shadow_enabled = false
		om.omni_attenuation = 1.4
		lights_root.add_child(om)
		omni_pool.append(om)


func _setup_ui() -> void:
	host_ui = KratorHostUI.new()
	host_ui.name = "HostUI"
	add_child(host_ui)

	host_ui.btn_ride.visible = false
	host_ui.btn_flora.text = "Placards"
	host_ui.btn_flora.tooltip_text = "Show / hide 3D placards & 1.75 m human scale figures"
	host_ui.btn_builds.text = "Units"
	host_ui.btn_builds.tooltip_text = "Show / hide vessel, mech & vehicle meshes"

	var cases: Array = []
	var total_all := int(manifest.get("totalPieces", 134))
	cases.append({"label": "All Collections (%d)" % total_all, "path": "all"})
	var cols: Dictionary = manifest.get("collections", {})
	for cid_v in collection_ids:
		var cid := str(cid_v)
		var cinfo: Dictionary = cols.get(cid, {})
		cases.append({
			"label": "%s (%d)" % [str(cinfo.get("name", cid)), int(cinfo.get("pieceCount", 0))],
			"path": cid,
		})
	host_ui.set_custom_cases(cases, current_collection)

	host_ui.case_selected.connect(func(cid: String): _select_collection(cid))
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
	host_ui.clock_rate_selected.connect(func(r: float):
		clock_rate = r
		sky.running = r > 0.0
		if r > 0.0:
			sky.day_seconds = 86400.0 / r
	)
	host_ui.poly_action.connect(_on_poly_action)
	host_ui.gallery_requested.connect(func(): KratorGalleryNav.return_to_gallery(get_tree()))
	host_ui.minimap_picked.connect(_on_minimap_picked)
	host_ui.btn_copy_cam.pressed.connect(_copy_view_json)
	host_ui.btn_copy_xz.pressed.connect(_copy_xz_json)

	# Row 1: Browser Drawer, Collection Stepper, Faction/Culture Filter, Variant Selector
	var r_top := HBoxContainer.new()
	r_top.add_theme_constant_override("separation", 4)
	host_ui.left_body.add_child(r_top)
	host_ui.left_body.move_child(r_top, 0)

	btn_nav_drawer = KratorHostUI._make_btn("Krator Objects (10 A→Z) (B)", "Open Alphabetical Krator Objects Navigation Menu (%d objects across 10 collections) (B / O)" % total_all, true)
	btn_nav_drawer.add_theme_color_override("font_color", Color(0.68, 0.95, 0.98))
	btn_nav_drawer.toggled.connect(func(on: bool): _toggle_drawer(on))
	r_top.add_child(btn_nav_drawer)

	var b_prev := KratorHostUI._make_btn("< Col", "Previous collection")
	b_prev.pressed.connect(func(): _step_collection(-1))
	r_top.add_child(b_prev)

	var b_next := KratorHostUI._make_btn("Col >", "Next collection")
	b_next.pressed.connect(func(): _step_collection(1))
	r_top.add_child(b_next)

	r_top.add_child(KratorHostUI._tag_lbl("Culture:"))
	culture_opt = OptionButton.new()
	culture_opt.custom_minimum_size = Vector2(138, 0)
	culture_opt.add_theme_font_size_override("font_size", 11)
	culture_opt.item_selected.connect(_on_culture_selected)
	r_top.add_child(culture_opt)

	r_top.add_child(KratorHostUI._tag_lbl("Var:"))
	for vi in [0, 1, 2, 3]:
		var v_i: int = int(vi)
		var vb := KratorHostUI._make_btn("v%d" % v_i, "Show variant %d (where defined; falls back to v0)" % v_i, true)
		vb.button_pressed = (not show_all_variants and current_variant == v_i)
		vb.pressed.connect(func():
			show_all_variants = false
			current_variant = v_i
			_sync_var_buttons()
			_rebuild_stage()
		)
		var_btns[v_i] = vb
		r_top.add_child(vb)

	btn_all_vars = KratorHostUI._make_btn("All Vars", "Lay out every variant (v0..vN) side by side", true)
	btn_all_vars.button_pressed = show_all_variants
	btn_all_vars.pressed.connect(func():
		show_all_variants = not show_all_variants
		_sync_var_buttons()
		_rebuild_stage()
	)
	r_top.add_child(btn_all_vars)

	summary_lbl = KratorHostUI._tag_lbl("")
	summary_lbl.add_theme_color_override("font_color", Color(0.92, 0.84, 0.64))
	r_top.add_child(summary_lbl)

	# Row 2: Lights Mode & Day / Dusk / Night Quick Presets
	var r_lit := HBoxContainer.new()
	r_lit.add_theme_constant_override("separation", 4)
	host_ui.left_body.add_child(r_lit)
	host_ui.left_body.move_child(r_lit, host_ui.left_body.get_child_count() - 2)
	r_lit.add_child(KratorHostUI._tag_lbl("Lights (L):"))

	for lp in [
		[LIGHT_AUTO, "Auto (Dusk/Night)", "Turn on headlights, running lanterns & harbor lamps automatically at Dusk & Night"],
		[LIGHT_ON, "Force On", "Keep all vehicle headlights, mech optics & ship lanterns illuminated at any hour"],
		[LIGHT_OFF, "Off", "Turn off dynamic point/spot lights"],
	]:
		var lkey := str(lp[0])
		var lb := KratorHostUI._make_btn(str(lp[1]), str(lp[2]), true)
		lb.button_pressed = (lighting_mode == lkey)
		lb.pressed.connect(func(): _set_lighting_mode(lkey))
		light_btns[lkey] = lb
		r_lit.add_child(lb)

	r_lit.add_child(KratorHostUI._tag_lbl("  Time:"))
	for tp in [
		["Day", 10.5, "Bright mid-morning Ring Sea & proving-ground sun (10:30)"],
		["Dusk", 18.25, "Golden-hour dusk with headlights, lanterns & water reflections (18:15)"],
		["Night", 22.5, "Starlit night showcase with full ship lanterns, headlights & mech optics (22:30)"],
	]:
		var tb := KratorHostUI._make_btn(str(tp[0]), str(tp[2]))
		var th := float(tp[1])
		tb.pressed.connect(func():
			sky.hour = th
			sky._update()
		)
		r_lit.add_child(tb)

	_build_browser_drawer()
	_build_object_comment_panel()

	if bool(get_meta("_init_hide_ui", false)):
		host_ui.set_chrome_visible(false)


func _sync_var_buttons() -> void:
	for k_v in var_btns:
		var k := int(k_v)
		(var_btns[k] as Button).set_pressed_no_signal(not show_all_variants and current_variant == k)
	if btn_all_vars != null:
		btn_all_vars.set_pressed_no_signal(show_all_variants)


func _set_lighting_mode(m: String) -> void:
	lighting_mode = m
	for k_v in light_btns:
		var k := str(k_v)
		(light_btns[k] as Button).set_pressed_no_signal(k == lighting_mode)
	_update_dynamic_lights()


func _cycle_lighting_mode() -> void:
	var order := [LIGHT_AUTO, LIGHT_ON, LIGHT_OFF]
	var idx := order.find(lighting_mode)
	_set_lighting_mode(order[(idx + 1) % order.size()])


func _build_object_comment_panel() -> void:
	if host_ui == null or host_ui.right_body == null:
		return
	var sep := HSeparator.new()
	host_ui.right_body.add_child(sep)
	var hdr := KratorHostUI._tag_lbl("OBJECT / TRADE PIECE REVIEW COMMENT")
	hdr.add_theme_color_override("font_color", Color(0.94, 0.82, 0.50))
	host_ui.right_body.add_child(hdr)
	var r1 := HBoxContainer.new()
	host_ui.right_body.add_child(r1)
	_obj_comment_target_lbl = KratorHostUI._tag_lbl("Target: (Click or select piece)")
	_obj_comment_target_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_obj_comment_target_lbl.clip_text = true
	r1.add_child(_obj_comment_target_lbl)
	_obj_comment_badge_lbl = KratorHostUI._tag_lbl("No comment")
	r1.add_child(_obj_comment_badge_lbl)
	_obj_comment_edit = TextEdit.new()
	_obj_comment_edit.placeholder_text = "Write review note on selected object/trade piece (saves directly to comments.json)..."
	_obj_comment_edit.custom_minimum_size = Vector2(260, 52)
	_obj_comment_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_obj_comment_edit.add_theme_font_size_override("font_size", 11)
	host_ui.right_body.add_child(_obj_comment_edit)
	var b_row := HBoxContainer.new()
	b_row.add_theme_constant_override("separation", 4)
	host_ui.right_body.add_child(b_row)
	var sv_b := KratorHostUI._make_btn("Save Comment", "Write comment directly to godot/data/characters/comments.json + JSONL")
	sv_b.add_theme_color_override("font_color", Color(0.58, 0.96, 0.68))
	sv_b.pressed.connect(func(): _save_object_comment(_obj_comment_edit.text))
	b_row.add_child(sv_b)
	var cl_b := KratorHostUI._make_btn("Clear", "Clear comment on selected piece")
	cl_b.pressed.connect(func():
		_obj_comment_edit.text = ""
		_save_object_comment("")
	)
	b_row.add_child(cl_b)
	_obj_comment_copy_btn = KratorHostUI._make_btn("Copy JSON", "Copy all comments JSON to clipboard")
	_obj_comment_copy_btn.pressed.connect(func():
		var cmap: Dictionary = StudioData.load_comments_map()
		DisplayServer.clipboard_set(JSON.stringify({"comments": cmap}, "  "))
		host_ui.flash_copied("Copied %d comments!" % cmap.size())
	)
	b_row.add_child(_obj_comment_copy_btn)


func _set_comment_object_target(col_id: String, pkey: String, pname: String) -> void:
	if pkey == "":
		return
	_commented_obj_key = "object:%s.%s" % [col_id, pkey] if col_id != "" else ("object:" + pkey)
	_commented_obj_label = "%s (%s)" % [pname if pname != "" else pkey, col_id]
	if _obj_comment_target_lbl == null or _obj_comment_edit == null:
		return
	var cmap: Dictionary = StudioData.load_comments_map()
	var entry: Dictionary = cmap.get(_commented_obj_key, {}) as Dictionary if cmap.get(_commented_obj_key) is Dictionary else {}
	_obj_comment_target_lbl.text = "Target: " + _commented_obj_label
	var txt: String = str(entry.get("text", ""))
	_obj_comment_edit.text = txt
	_obj_comment_badge_lbl.text = "💬 Saved" if txt.strip_edges() != "" else "No comment"
	_obj_comment_badge_lbl.add_theme_color_override("font_color", Color(0.56, 0.96, 0.68) if txt.strip_edges() != "" else Color(0.72, 0.68, 0.58))
	if _obj_comment_copy_btn != null:
		_obj_comment_copy_btn.text = "Copy JSON (%d)" % cmap.size()


func _save_object_comment(text_val: String) -> int:
	if _commented_obj_key == "":
		return ERR_INVALID_PARAMETER
	var err: int = StudioData.save_comment_entry(_commented_obj_key, {
		"key": _commented_obj_key,
		"label": _commented_obj_label,
		"text": text_val.strip_edges(),
		"collection": current_collection,
		"updated": StudioData.iso_now(),
	})
	_set_comment_object_target("", _commented_obj_key.trim_prefix("object:"), _commented_obj_label)
	return err


func _build_browser_drawer() -> void:
	objects_nav_drawer = ObjectsNav.build_nav_drawer(
		"KRATOR OBJECTS — ALPHABETICAL COLLECTIONS & ITEMS (A → Z)",
		func(cid: String, pkey: String, want_walk: bool) -> void:
			_toggle_drawer(false)
			if cid != "" and current_collection != cid:
				current_collection = cid
				current_culture = ""
				_rebuild_stage()
			elif current_culture != "":
				current_culture = ""
				_rebuild_stage()
			if pkey != "":
				_focus_piece(pkey, want_walk),
		func() -> void: _toggle_drawer(false),
		false
	)
	drawer_panel = objects_nav_drawer["panel"]
	drawer_panel.position = Vector2(16, 94)
	drawer_panel.size = Vector2(880, 660)
	host_ui.add_child(drawer_panel)


func _toggle_drawer(force_state: Variant = null) -> void:
	if drawer_panel == null:
		return
	var next_vis: bool = bool(force_state) if force_state is bool else not drawer_panel.visible
	drawer_panel.visible = next_vis
	if btn_nav_drawer != null and btn_nav_drawer.button_pressed != next_vis:
		btn_nav_drawer.set_pressed_no_signal(next_vis)
	if next_vis and not objects_nav_drawer.is_empty():
		var rf: Callable = objects_nav_drawer["refresh"]
		rf.call(current_collection, _cli_piece)
		if _shot_path == "":
			(objects_nav_drawer["search"] as LineEdit).grab_focus.call_deferred()


func _select_collection(cid: String) -> void:
	if cid == current_collection:
		return
	current_collection = cid
	current_culture = ""
	_rebuild_stage()


func _step_collection(delta: int) -> void:
	var nav_ids: Array = ["all"] + collection_ids
	var idx := nav_ids.find(current_collection)
	if idx < 0:
		idx = 0
	var next_id := str(nav_ids[(idx + delta + nav_ids.size()) % nav_ids.size()])
	_select_collection(next_id)


func _refresh_culture_dropdown(active_cols: Array) -> void:
	if culture_opt == null:
		return
	var seen := {}
	var cols: Dictionary = manifest.get("collections", {})
	for cid_v in active_cols:
		var cinfo: Dictionary = cols.get(str(cid_v), {})
		for cu_v in (cinfo.get("cultures", []) as Array):
			seen[str(cu_v)] = true
	var c_list := PackedStringArray()
	for k in seen.keys():
		c_list.append(str(k))
	c_list.sort()

	culture_opt.clear()
	culture_opt.add_item("All (%d)" % c_list.size())
	culture_opt.set_item_metadata(0, "")
	var sel_idx := 0
	for i in c_list.size():
		var cu := c_list[i]
		var idx := culture_opt.item_count
		culture_opt.add_item(cu)
		culture_opt.set_item_metadata(idx, cu)
		if cu == current_culture:
			sel_idx = idx
	if sel_idx == 0 and current_culture != "":
		current_culture = ""
	culture_opt.select(sel_idx)


func _on_culture_selected(idx: int) -> void:
	var next_c := str(culture_opt.get_item_metadata(idx))
	if next_c == current_culture:
		return
	current_culture = next_c
	_rebuild_stage()


# ==============================================================================
# 3D STAGE BUILDER: HARBOR BASIN + WALKABLE PIERS + PROVING GROUND / RAIL YARD
# ==============================================================================
func _rebuild_stage() -> void:
	if stage_root != null:
		stage_root.queue_free()
		stage_root = null
	placed_units.clear()
	all_fixtures.clear()

	stage_root = Node3D.new()
	stage_root.name = "VehiclesStage"
	add_child(stage_root)

	units_root = Node3D.new()
	units_root.name = "Units"
	units_root.visible = units_visible
	stage_root.add_child(units_root)

	placard_root = Node3D.new()
	placard_root.name = "Placards"
	placard_root.visible = placards_visible
	stage_root.add_child(placard_root)

	var active_cols: Array = collection_ids.duplicate() if current_collection == "all" else [current_collection]
	_refresh_culture_dropdown(active_cols)

	var cols: Dictionary = manifest.get("collections", {})
	var key_filter := {}
	if not _cli_keys.is_empty():
		for kv in _cli_keys:
			var ks := str(kv).strip_edges()
			if ks != "":
				key_filter[ks] = true

	loader.only_protos.clear()
	if not key_filter.is_empty():
		for cid_v in active_cols:
			var cid := str(cid_v)
			if loader.loaded_collections.has(cid):
				continue
			var pmap_f: Dictionary = (cols.get(cid, {}) as Dictionary).get("pieces", {})
			for ks in key_filter:
				if pmap_f.has(ks):
					var nv := maxi(1, int((pmap_f[ks] as Dictionary).get("variants", 1)))
					for vi in nv:
						loader.only_protos["%s:%s#%d" % [cid, ks, vi]] = true

	for cid_v in active_cols:
		loader.ensure_collection(str(cid_v))

	var water_items: Array = []
	var land_items: Array = []

	for cid_v in active_cols:
		var cid := str(cid_v)
		var cinfo: Dictionary = cols.get(cid, {})
		var is_water := bool(cinfo.get("waterline", false))
		var pmap: Dictionary = cinfo.get("pieces", {})
		var porder: Array = []
		if not _cli_keys.is_empty():
			for kv in _cli_keys:
				var ks := str(kv).strip_edges()
				if pmap.has(ks) and not porder.has(ks):
					porder.append(ks)
		else:
			porder = cinfo.get("order", pmap.keys())
		for pk_v in porder:
			var pkey := str(pk_v)
			if not pmap.has(pkey):
				continue
			if not key_filter.is_empty() and not key_filter.has(pkey):
				continue
			var pd: Dictionary = pmap[pkey]
			if current_culture != "" and str(pd.get("culture", "")) != current_culture:
				continue
			if _cli_anchor != "" and str(pd.get("anchor", "floor")).to_lower() != _cli_anchor:
				continue
			var n_vars := maxi(1, int(pd.get("variants", 1)))
			if show_all_variants:
				for vi in n_vars:
					var item := {"col_id": cid, "col_info": cinfo, "key": pkey, "piece": pd, "variant": vi}
					if is_water:
						water_items.append(item)
					else:
						land_items.append(item)
			else:
				var use_v := mini(current_variant, n_vars - 1)
				var item2 := {"col_id": cid, "col_info": cinfo, "key": pkey, "piece": pd, "variant": use_v}
				if is_water:
					water_items.append(item2)
				else:
					land_items.append(item2)

	var bounds := {
		"min_x": INF, "max_x": -INF,
		"min_z": INF, "max_z": -INF,
		"max_h": 6.0,
	}
	var minimap_strips: Array = []

	#When showing both Harbor and Land ("All Collections"), Harbor sits at X >= +18 m and Proving Ground sits at X <= -18 m!
	var harbor_x0 := 20.0 if (not water_items.is_empty() and not land_items.is_empty()) else 0.0
	var land_x_right := -20.0 if (not water_items.is_empty() and not land_items.is_empty()) else 0.0

	if not water_items.is_empty():
		_build_harbor_zone(water_items, harbor_x0, bounds, minimap_strips)
	if not land_items.is_empty():
		_build_proving_ground_zone(land_items, land_x_right, not water_items.is_empty(), bounds, minimap_strips)

	# Connect Harbor Head-Quay to Land Proving Ground with a walkable stone causeway when both are active!
	if not water_items.is_empty() and not land_items.is_empty():
		_build_causeway_bridge(land_x_right, harbor_x0)

	if not is_finite(float(bounds["min_x"])):
		bounds = {"min_x": -30.0, "max_x": 30.0, "min_z": -30.0, "max_z": 30.0, "max_h": 8.0}

	_populate_pois_and_minimap(bounds, minimap_strips)
	_place_default_overview(bounds)
	_update_dynamic_lights()

	if summary_lbl != null:
		var tri_sum := 0
		for u in placed_units:
			tri_sum += int((u as Dictionary).get("tris", 0))
		summary_lbl.text = "  [%d units · %s tris · %d lamps]" % [
			placed_units.size(), _fmt_int(tri_sum), all_fixtures.size()
		]


static func _fmt_int(n: int) -> String:
	var s := str(maxi(0, n))
	var out := ""
	var cnt := 0
	for i in range(s.length() - 1, -1, -1):
		if cnt > 0 and cnt % 3 == 0:
			out = "," + out
		out = s[i] + out
		cnt += 1
	return out


func _build_harbor_zone(items: Array, start_x: float, bounds: Dictionary, strips: Array) -> void:
	# Sort rows cleanly so agile craft moor in the inner rows and monumental ships moor in outer deep-water rows
	var rows: Array = []
	var cur_row: Array = []
	var cur_span := 0.0
	var max_row_span := 155.0

	for it_v in items:
		var it: Dictionary = it_v
		var pd: Dictionary = it["piece"]
		var w := maxf(3.0, float(pd.get("w", 6.0)))
		var l := maxf(6.0, float(pd.get("d", 16.0)))
		# Giant ocean ships (> 90 m long) get wider row budget
		var budget := 520.0 if l > 90.0 else max_row_span
		var slot_x := w + clampf(w * 0.42, 4.5, 22.0)
		if not cur_row.is_empty() and (cur_span + slot_x > budget or (l > 95.0) != (float((cur_row[0]["piece"] as Dictionary).get("d", 16.0)) > 95.0)):
			rows.append(cur_row)
			cur_row = []
			cur_span = 0.0
		cur_row.append(it)
		cur_span += slot_x
	if not cur_row.is_empty():
		rows.append(cur_row)

	var harbor_node := Node3D.new()
	harbor_node.name = "HarborBasin"
	stage_root.add_child(harbor_node)

	var pier_y := 0.95
	var pier_w := 4.8
	var quay_w := 10.0
	var quay_x := start_x + quay_w * 0.5
	var slips_x0 := start_x + quay_w + 3.0

	var z_cursor := 0.0
	var max_pier_x := slips_x0 + 40.0
	var max_draft := 4.0
	var pier_z_list: Array = []

	for ri in rows.size():
		var row: Array = rows[ri]
		var row_max_l := 12.0
		var row_max_h := 6.0
		for it_v in row:
			var pd0: Dictionary = (it_v as Dictionary)["piece"]
			row_max_l = maxf(row_max_l, float(pd0.get("d", 16.0)))
			row_max_h = maxf(row_max_h, float(pd0.get("airH", pd0.get("h", 8.0))))
			max_draft = maxf(max_draft, float(pd0.get("draft", 2.0)))

		var pier_z := z_cursor
		pier_z_list.append(pier_z)
		var slip_center_z := pier_z + pier_w * 0.5 + 3.2 + row_max_l * 0.5
		var x_cursor := slips_x0

		for it_v in row:
			var it2: Dictionary = it_v
			var cid := str(it2["col_id"])
			var pkey := str(it2["key"])
			var v_idx := int(it2["variant"])
			var pd2: Dictionary = it2["piece"]
			var P := loader.get_proto(cid, pkey, v_idx)
			if P.is_empty():
				continue
			var pmeta: Dictionary = P.get("meta", {})
			var w := maxf(2.4, float(pmeta.get("w", pd2.get("w", 6.0))))
			var l := maxf(4.0, float(pmeta.get("d", pd2.get("d", 16.0))))
			var h := maxf(1.5, float(pmeta.get("h", pd2.get("h", 8.0))))
			var draft := maxf(0.25, float(pmeta.get("draft", pd2.get("draft", 1.2))))
			var deck_y := clampf(float(pmeta.get("deckY", pd2.get("deckY", 1.0))), 0.35, 22.0)
			var bnds: Array = pmeta.get("bounds", [-w * 0.5, -draft, -l * 0.5, w * 0.5, h - draft, l * 0.5])
			var min_z_local := float(bnds[2]) if bnds.size() >= 6 else -l * 0.5

			var gap_x := clampf(w * 0.38, 5.0, 20.0)
			var ship_x := x_cursor + w * 0.5 + 2.0
			# Align stern close to the finger pier so gangplank reaches cleanly onto the aft/midships deck!
			var stern_target_z := pier_z + pier_w * 0.5 + 2.6
			var ship_z := stern_target_z - min_z_local

			var ship_pos := Vector3(ship_x, 0.0, ship_z)
			var rec := _spawn_unit_instance(it2, P, ship_pos, true)

			# Build walkable boarding gangplank from finger pier (y=pier_y) onto the vessel's stern/quarter deck!
			var plank_end_y := clampf(deck_y, 0.45, pier_y + 4.5)
			var plank_start := Vector3(ship_x, pier_y, pier_z + pier_w * 0.42)
			var plank_end := Vector3(ship_x, plank_end_y, stern_target_z + minf(2.2, l * 0.16))
			_build_gangplank(harbor_node, plank_start, plank_end)

			rec["walk_pos"] = Vector3(ship_x, pier_y + 0.05, pier_z)
			rec["deck_world"] = Vector3(ship_x, deck_y + 0.10, ship_z)

			# Spawn harbor placard on the finger pier right at the slip entrance
			_spawn_placard(rec, Vector3(ship_x - minf(2.2, w * 0.25), pier_y, pier_z + pier_w * 0.36))

			x_cursor = ship_x + w * 0.5 + gap_x
			max_pier_x = maxf(max_pier_x, x_cursor + 4.0)

			bounds["min_x"] = minf(float(bounds["min_x"]), start_x)
			bounds["max_x"] = maxf(float(bounds["max_x"]), x_cursor)
			bounds["min_z"] = minf(float(bounds["min_z"]), pier_z - 6.0)
			bounds["max_z"] = maxf(float(bounds["max_z"]), ship_z + l * 0.6)
			bounds["max_h"] = maxf(float(bounds["max_h"]), row_max_h)

		# Build the walkable timber finger pier for this row
		var pier_len := max_pier_x - (start_x + quay_w)
		var pier_cx := start_x + quay_w + pier_len * 0.5
		_build_finger_pier(harbor_node, pier_cx, pier_y, pier_z, pier_len, pier_w, max_draft + 5.5)
		strips.append({"x0": start_x + quay_w, "x1": max_pier_x, "z": pier_z, "w": pier_w, "name": "Harbor Pier %d" % (ri + 1)})

		z_cursor = slip_center_z + row_max_l * 0.5 + clampf(row_max_l * 0.24, 10.0, 28.0)

	# Build broad stone Head-Quay connecting all finger piers along X = quay_x
	var q_z0 := -14.0
	var q_z1 := maxf(24.0, z_cursor + 8.0)
	var q_len := q_z1 - q_z0
	var q_cz := (q_z0 + q_z1) * 0.5
	var q_body := StaticBody3D.new()
	q_body.name = "HarborHeadQuay"
	q_body.position = Vector3(quay_x, (pier_y - (max_draft + 5.0)) * 0.5, q_cz)
	var q_h := pier_y + max_draft + 5.0
	var q_col := CollisionShape3D.new()
	var q_box := BoxShape3D.new()
	q_box.size = Vector3(quay_w, q_h, q_len)
	q_col.shape = q_box
	q_body.add_child(q_col)
	var q_mi := MeshInstance3D.new()
	var q_bm := BoxMesh.new()
	q_bm.size = Vector3(quay_w, q_h, q_len)
	q_bm.material = _mat_quay_stone
	q_mi.mesh = q_bm
	q_body.add_child(q_mi)
	q_body.set_meta("krator_ground", true)
	harbor_node.add_child(q_body)
	strips.append({"x0": quay_x, "x1": quay_x + 0.01, "z": q_cz, "w": quay_w, "z0": q_z0, "z1": q_z1, "is_quay": true})

	# Ring Sea Water Surface at exact y = 0.0 + Sandy Seabed Floor below max_draft!
	var sea_pad := 420.0
	var wx0 := start_x - 16.0
	var wx1 := max_pier_x + sea_pad
	var wz0 := q_z0 - sea_pad * 0.65
	var wz1 := q_z1 + sea_pad * 0.85
	var ww := wx1 - wx0
	var wd := wz1 - wz0
	var wcx := (wx0 + wx1) * 0.5
	var wcz := (wz0 + wz1) * 0.5

	var water_mi := MeshInstance3D.new()
	water_mi.name = "Water"
	var wplane := PlaneMesh.new()
	wplane.size = Vector2(ww, wd)
	wplane.subdivide_width = 96
	wplane.subdivide_depth = 96
	wplane.material = water_mat
	water_mi.mesh = wplane
	water_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_mi.position = Vector3(wcx, 0.0, wcz)
	harbor_node.add_child(water_mi)

	var seabed_y := -(max_draft + 5.5)
	var bed_body := StaticBody3D.new()
	bed_body.name = "HarborSeabed"
	bed_body.position = Vector3(wcx, seabed_y - 0.5, wcz)
	var bed_col := CollisionShape3D.new()
	var bed_box := BoxShape3D.new()
	bed_box.size = Vector3(ww, 1.0, wd)
	bed_col.shape = bed_box
	bed_body.add_child(bed_col)
	var bed_mi := MeshInstance3D.new()
	var bed_pm := PlaneMesh.new()
	bed_pm.size = Vector2(ww, wd)
	var bed_mat := StandardMaterial3D.new()
	bed_mat.albedo_color = Color(0.28, 0.30, 0.25)
	bed_mat.roughness = 0.96
	bed_pm.material = bed_mat
	bed_mi.mesh = bed_pm
	bed_mi.position = Vector3(0.0, 0.5, 0.0)
	bed_body.add_child(bed_mi)
	harbor_node.add_child(bed_body)


func _build_finger_pier(parent: Node3D, cx: float, top_y: float, cz: float, length_x: float, width_z: float, pile_depth: float) -> void:
	var pbody := StaticBody3D.new()
	pbody.name = "FingerPier"
	var deck_th := 0.28
	pbody.position = Vector3(cx, top_y - deck_th * 0.5, cz)
	var cshape := CollisionShape3D.new()
	var cbox := BoxShape3D.new()
	cbox.size = Vector3(length_x, deck_th, width_z)
	cshape.shape = cbox
	pbody.add_child(cshape)

	var dmi := MeshInstance3D.new()
	var dbm := BoxMesh.new()
	dbm.size = Vector3(length_x, deck_th, width_z)
	dbm.material = _mat_pier_wood
	dmi.mesh = dbm
	pbody.add_child(dmi)
	pbody.set_meta("krator_ground", true)
	parent.add_child(pbody)

	# Timber pilings into seabed, mooring bollards, and warm harbor pier lanterns every 22 m
	var x0 := cx - length_x * 0.5 + 3.0
	var x1 := cx + length_x * 0.5 - 2.0
	var n_bays := maxi(2, int(floor((x1 - x0) / 11.0)))
	var pile_h := top_y + pile_depth
	var pile_mesh := CylinderMesh.new()
	pile_mesh.top_radius = 0.16
	pile_mesh.bottom_radius = 0.18
	pile_mesh.height = pile_h
	pile_mesh.material = _mat_pier_pile

	var bol_mesh := CylinderMesh.new()
	bol_mesh.top_radius = 0.13
	bol_mesh.bottom_radius = 0.16
	bol_mesh.height = 0.52
	bol_mesh.material = _mat_bollard

	var post_mesh := CylinderMesh.new()
	post_mesh.top_radius = 0.045
	post_mesh.bottom_radius = 0.06
	post_mesh.height = 2.7
	post_mesh.material = _mat_bollard

	for bi in range(n_bays + 1):
		var t := float(bi) / float(maxi(1, n_bays))
		var px := lerpf(x0, x1, t)
		for sz in [-1.0, 1.0]:
			var pmi := MeshInstance3D.new()
			pmi.mesh = pile_mesh
			pmi.position = Vector3(px, top_y - pile_h * 0.5, cz + sz * (width_z * 0.44))
			parent.add_child(pmi)
		if bi % 2 == 0:
			var bmi := MeshInstance3D.new()
			bmi.mesh = bol_mesh
			bmi.position = Vector3(px, top_y + 0.26, cz + width_z * 0.40)
			parent.add_child(bmi)
		if bi % 2 == 1:
			var lpost := MeshInstance3D.new()
			lpost.mesh = post_mesh
			lpost.position = Vector3(px, top_y + 1.35, cz - width_z * 0.38)
			parent.add_child(lpost)
			var lpos := Vector3(px, top_y + 2.78, cz - width_z * 0.38)
			var bulb := _make_lamp_bulb(lpos, Color(1.0, 0.76, 0.38), 0.11)
			parent.add_child(bulb)
			all_fixtures.append({
				"world_pos": lpos,
				"world_dir": Vector3.DOWN,
				"kind": "lantern",
				"color": Color(1.0, 0.76, 0.38),
				"range": 16.0,
				"amp": 1.15,
				"bulb_mi": bulb,
			})


func _build_gangplank(parent: Node3D, a: Vector3, b: Vector3) -> void:
	var span := b - a
	var len_m := span.length()
	if len_m < 0.4 or len_m > 26.0:
		return
	var slope_deg := rad_to_deg(asin(clampf(absf(span.y) / len_m, 0.0, 1.0)))
	if slope_deg > 46.0:
		# Very tall hull (e.g. giant container ship): step ramp up to walkable observation brow
		b.y = a.y + signf(span.y) * len_m * sin(deg_to_rad(36.0))
		span = b - a
		len_m = span.length()

	var mid := (a + b) * 0.5
	var dir := span / len_m
	var up := Vector3.UP
	var right := up.cross(dir).normalized()
	if right.length_squared() < 1e-4:
		right = Vector3.RIGHT
	var nrm := dir.cross(right).normalized()
	var basis := Basis(right, nrm, dir)

	var gbody := StaticBody3D.new()
	gbody.name = "Gangplank"
	gbody.transform = Transform3D(basis, mid)
	var cs := CollisionShape3D.new()
	var cbox := BoxShape3D.new()
	cbox.size = Vector3(1.45, 0.14, len_m + 0.3)
	cs.shape = cbox
	gbody.add_child(cs)

	var gmi := MeshInstance3D.new()
	var gbm := BoxMesh.new()
	gbm.size = Vector3(1.45, 0.12, len_m + 0.2)
	gbm.material = _mat_pier_wood
	gmi.mesh = gbm
	gbody.add_child(gmi)
	parent.add_child(gbody)


func _build_causeway_bridge(land_x_right: float, harbor_x0: float) -> void:
	var w := harbor_x0 - land_x_right + 6.0
	if w <= 0.5:
		return
	var cx := (land_x_right + harbor_x0) * 0.5
	var ramp := StaticBody3D.new()
	ramp.name = "HarborCauseway"
	var a := Vector3(land_x_right - 2.0, 0.02, 0.0)
	var b := Vector3(harbor_x0 + 2.0, 0.95, 0.0)
	var span := b - a
	var len_m := span.length()
	var dir := span / len_m
	var right := Vector3.UP.cross(dir).normalized()
	var nrm := dir.cross(right).normalized()
	ramp.transform = Transform3D(Basis(right, nrm, dir), (a + b) * 0.5)
	var cs := CollisionShape3D.new()
	var cb := BoxShape3D.new()
	cb.size = Vector3(7.0, 0.3, len_m)
	cs.shape = cb
	ramp.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(7.0, 0.28, len_m)
	bm.material = _mat_quay_stone
	mi.mesh = bm
	ramp.add_child(mi)
	ramp.position.x = cx
	stage_root.add_child(ramp)


static func _emit_box_multimesh(parent: Node3D, node_name: String, mat: Material, xf_list: Array) -> void:
	if xf_list.is_empty():
		return
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE
	bm.material = mat
	_emit_mesh_multimesh(parent, node_name, bm, xf_list)


static func _emit_mesh_multimesh(parent: Node3D, node_name: String, msh: Mesh, xf_list: Array) -> void:
	if xf_list.is_empty() or msh == null:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = msh
	mm.instance_count = xf_list.size()
	for i in xf_list.size():
		mm.set_instance_transform(i, xf_list[i] as Transform3D)
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	parent.add_child(mmi)


func _build_proving_ground_zone(items: Array, right_edge_x: float, grow_left: bool, bounds: Dictionary, strips: Array) -> void:
	var pg_node := Node3D.new()
	pg_node.name = "ProvingGround"
	stage_root.add_child(pg_node)

	# Group into clean rows keeping rail rolling stock together on continuous steel tracks!
	var use_trimesh := items.size() <= 65
	var dense_batch := items.size() > 260
	var non_rail: Array = []
	var rail_items: Array = []
	for it_v in items:
		var it: Dictionary = it_v
		var pd: Dictionary = it["piece"]
		if bool(pd.get("rail", false)):
			rail_items.append(it)
		else:
			non_rail.append(it)

	var ordered := non_rail + rail_items
	var rows: Array = []
	var cur_row: Array = []
	var cur_span := 0.0
	var cur_is_rail := false

	for it_v in ordered:
		var it2: Dictionary = it_v
		var pd2: Dictionary = it2["piece"]
		var is_r := bool(pd2.get("rail", false))
		var is_prop2 := str(it2.get("col_id", "")) == "catalog-props"
		var w := maxf(1.05 if is_prop2 else 1.5, float(pd2.get("w", 3.5)))
		var slot_w := w + clampf(w * 0.55, 1.35 if is_prop2 else 2.8, 11.0)
		var row_budget := 78.0 if is_prop2 else 110.0
		if not cur_row.is_empty() and (is_r != cur_is_rail or cur_span + slot_w > row_budget):
			rows.append({"items": cur_row, "rail": cur_is_rail})
			cur_row = []
			cur_span = 0.0
		cur_is_rail = is_r
		cur_row.append(it2)
		cur_span += slot_w
	if not cur_row.is_empty():
		rows.append({"items": cur_row, "rail": cur_is_rail})

	var xf_pad_conc: Array = []
	var xf_pad_trim: Array = []
	var xf_disp_wall: Array = []
	var xf_wood: Array = []
	var xf_stone: Array = []
	var xf_humans: Array = []
	var xf_posts: Array = []

	var z_cursor := 0.0
	var min_x := right_edge_x if grow_left else 0.0
	var max_x := right_edge_x if grow_left else 0.0
	var spawned_count := 0

	for ri in rows.size():
		var rdict: Dictionary = rows[ri]
		var ritems: Array = rdict["items"]
		var is_rail_row := bool(rdict["rail"])

		var row_max_d := 1.8
		var row_max_h := 2.2
		var total_w := 0.0
		for it_v in ritems:
			var it0: Dictionary = it_v
			var pd0: Dictionary = it0["piece"]
			var is_prop0 := str(it0.get("col_id", "")) == "catalog-props"
			var w0 := maxf(1.05 if is_prop0 else 1.5, float(pd0.get("w", 3.5)))
			var d0 := maxf(1.10 if is_prop0 else 1.8, float(pd0.get("d", 3.0)))
			var h0 := maxf(0.8, float(pd0.get("h", 2.5)))
			var anc0 := str(pd0.get("anchor", "floor")).to_lower()
			if anc0 == "ceiling":
				h0 = maxf(3.05, h0 + 1.55)
			elif anc0 == "wall":
				h0 = maxf(2.55, float(pd0.get("mountY", 0.0)) + h0 + 0.35)
			elif anc0 == "surface":
				h0 += 0.80
			row_max_d = maxf(row_max_d, d0)
			row_max_h = maxf(row_max_h, h0)
			total_w += w0 + clampf(w0 * 0.55, 1.35 if is_prop0 else 2.8, 11.0)

		var pad_center_z := z_cursor + row_max_d * 0.5 + 2.0
		var walk_lane_z := pad_center_z + row_max_d * 0.5 + (3.4 if row_max_d < 3.2 else 4.8)
		var x_start := (right_edge_x - total_w) if grow_left else (-total_w * 0.5)
		var x_cursor := x_start

		for it_v in ritems:
			var it3: Dictionary = it_v
			var cid := str(it3["col_id"])
			var pkey := str(it3["key"])
			var v_idx := int(it3["variant"])
			var pd3: Dictionary = it3["piece"]
			var P := loader.get_proto(cid, pkey, v_idx)
			if P.is_empty():
				continue
			var pmeta: Dictionary = P.get("meta", {})
			var is_prop3 := (cid == "catalog-props")
			var real_w := maxf(0.05, float(pmeta.get("w", pd3.get("w", 3.5))))
			var real_d := maxf(0.05, float(pmeta.get("d", pd3.get("d", 5.0))))
			var real_h := maxf(0.05, float(pmeta.get("h", pd3.get("h", 4.0))))
			var w := maxf(1.05 if is_prop3 else 1.5, real_w)
			var d := maxf(1.10 if is_prop3 else 1.8, real_d)
			var gap_x := clampf(w * 0.55, 1.35 if is_prop3 else 2.8, 11.0)

			var anchor := str(pmeta.get("anchor", pd3.get("anchor", "floor"))).to_lower()
			var mount_y := maxf(0.0, float(pmeta.get("mountY", pd3.get("mountY", 0.0))))

			var unit_x := x_cursor + w * 0.5 + gap_x * 0.5
			var unit_y := 0.16 if is_rail_row else 0.03
			var eff_h := maxf(1.0, real_h)

			if not is_rail_row:
				if anchor == "surface":
					# Dressed 0.76 m tabletop exhibition plinth so tabletop lamps/vessels/instruments sit at waist height
					var pl_w := maxf(0.56, real_w + 0.22)
					var pl_d := maxf(0.56, real_d + 0.22)
					xf_stone.append(Transform3D(Basis.IDENTITY.scaled(Vector3(pl_w, 0.70, pl_d)), Vector3(unit_x, 0.03 + 0.35, pad_center_z)))
					xf_wood.append(Transform3D(Basis.IDENTITY.scaled(Vector3(pl_w + 0.08, 0.06, pl_d + 0.08)), Vector3(unit_x, 0.03 + 0.73, pad_center_z)))
					unit_y = 0.79
					eff_h = 0.79 + real_h
				elif anchor == "wall":
					# Dressed plaster-and-timber architectural backing wall flush behind -real_d * 0.5
					unit_y = 0.03 + mount_y
					var wall_th := 0.18
					var wall_w := maxf(1.30, real_w + 0.52)
					var wall_h := maxf(2.50, mount_y + real_h + 0.32)
					var wall_z := pad_center_z - real_d * 0.5 - wall_th * 0.5 + 0.004
					xf_disp_wall.append(Transform3D(Basis.IDENTITY.scaled(Vector3(wall_w, wall_h, wall_th)), Vector3(unit_x, 0.03 + wall_h * 0.5, wall_z)))
					xf_wood.append(Transform3D(Basis.IDENTITY.scaled(Vector3(wall_w + 0.08, 0.07, wall_th + 0.08)), Vector3(unit_x, 0.03 + wall_h + 0.035, wall_z)))
					eff_h = wall_h + 0.10
				elif anchor == "ceiling":
					# Dressed timber pergola gantry crossbeam so chandeliers, censers & hanging lamps suspend cleanly overhead
					var ceil_y := maxf(3.05, real_h + 1.55)
					unit_y = ceil_y - real_h + 0.005
					var g_span := maxf(1.80, real_w + 0.90)
					var beam_d := maxf(0.22, minf(1.10, real_d * 0.45))
					for sx in [-1.0, 1.0]:
						xf_wood.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.14, ceil_y, 0.14)), Vector3(unit_x + sx * (g_span * 0.5), 0.03 + ceil_y * 0.5, pad_center_z)))
					xf_wood.append(Transform3D(Basis.IDENTITY.scaled(Vector3(g_span + 0.34, 0.16, beam_d)), Vector3(unit_x, 0.03 + ceil_y + 0.08, pad_center_z)))
					eff_h = ceil_y + 0.24

			var unit_pos := Vector3(unit_x, unit_y, pad_center_z)
			var with_collider := (not dense_batch) or (spawned_count < 240) or (pkey == _cli_piece)
			var rec := _spawn_unit_instance(it3, P, unit_pos, false, use_trimesh, with_collider)
			rec["anchor"] = anchor
			rec["mount_y"] = mount_y
			rec["eff_h"] = eff_h
			rec["walk_pos"] = Vector3(unit_x, 0.05, walk_lane_z)
			rec["deck_world"] = Vector3(unit_x + w * 0.5 + 1.8, 0.05, pad_center_z)

			if is_rail_row:
				_build_rail_pad(pg_node, Vector3(unit_x, 0.0, pad_center_z), d + 3.6)
			else:
				var pw := w + (1.1 if is_prop3 else 2.0)
				var pd_len := d + (1.3 if is_prop3 else 2.2)
				xf_pad_conc.append(Transform3D(Basis.IDENTITY.scaled(Vector3(pw, 0.03, pd_len)), Vector3(unit_x, 0.015, pad_center_z)))
				for sz in [-1.0, 1.0]:
					xf_pad_trim.append(Transform3D(Basis.IDENTITY.scaled(Vector3(pw, 0.042, 0.09)), Vector3(unit_x, 0.021, pad_center_z + sz * (pd_len * 0.5))))

			# 1.75 m human scale figure beside the pad + 3D Placard at +Z front of pad
			xf_humans.append(Transform3D(Basis.IDENTITY, Vector3(unit_x + w * 0.5 + (0.62 if is_prop3 else 0.95), 0.02, pad_center_z + minf(1.5, d * 0.28))))

			var plac_pos := Vector3(unit_x, 0.0, pad_center_z + d * 0.5 + (1.05 if is_prop3 else 1.55))
			xf_posts.append(Transform3D(Basis.IDENTITY, plac_pos + Vector3(0.0, 0.71, 0.0)))
			if (not dense_batch) or (spawned_count < 220) or (pkey == _cli_piece):
				_spawn_placard_label(rec, plac_pos)

			spawned_count += 1
			min_x = minf(min_x, unit_x - w * 0.5 - 6.0)
			max_x = maxf(max_x, unit_x + w * 0.5 + 6.0)
			bounds["min_x"] = minf(float(bounds["min_x"]), min_x)
			bounds["max_x"] = maxf(float(bounds["max_x"]), max_x)
			bounds["min_z"] = minf(float(bounds["min_z"]), pad_center_z - d * 0.5 - 8.0)
			bounds["max_z"] = maxf(float(bounds["max_z"]), walk_lane_z + 8.0)
			bounds["max_h"] = maxf(float(bounds["max_h"]), maxf(row_max_h, eff_h))

			x_cursor += w + gap_x

		# Paved walkway avenue in front (+Z) of the row
		var av_w := maxf(20.0, x_cursor - x_start + 8.0)
		var av_cx := x_start + (x_cursor - x_start) * 0.5
		xf_pad_conc.append(Transform3D(Basis.IDENTITY.scaled(Vector3(av_w, 0.03, 4.0)), Vector3(av_cx, 0.015, walk_lane_z)))
		strips.append({"x0": av_cx - av_w * 0.5, "x1": av_cx + av_w * 0.5, "z": walk_lane_z, "w": 4.0, "name": "Motor Pool Row %d" % (ri + 1)})

		z_cursor = walk_lane_z + clampf(row_max_h * 0.35 + (4.6 if items.size() > 120 else 6.0), 5.4, 18.0)

	_emit_box_multimesh(pg_node, "InspectionPads", _mat_pad_concrete, xf_pad_conc)
	_emit_box_multimesh(pg_node, "InspectionPadTrims", _mat_pad_trim, xf_pad_trim)
	_emit_box_multimesh(pg_node, "ArchitecturalBackingWalls", _mat_display_wall, xf_disp_wall)
	_emit_box_multimesh(pg_node, "ArchitecturalTimberFrames", _mat_pier_wood, xf_wood)
	_emit_box_multimesh(pg_node, "ExhibitionPlinths", _mat_quay_stone, xf_stone)
	_emit_mesh_multimesh(placard_root, "HumanScaleFigures", _human_mesh, xf_humans)
	_emit_mesh_multimesh(placard_root, "PlacardPosts", _placard_post_mesh, xf_posts)

	# Dressed Proving Ground Ground Collider & Surface
	var pad_ext := 220.0
	var gx0 := min_x - pad_ext
	var gx1 := (right_edge_x + 4.0) if grow_left else (max_x + pad_ext)
	var gz0 := -pad_ext * 0.6
	var gz1 := z_cursor + pad_ext * 0.8
	var gw := maxf(40.0, gx1 - gx0)
	var gd := maxf(40.0, gz1 - gz0)
	var gcx := (gx0 + gx1) * 0.5
	var gcz := (gz0 + gz1) * 0.5

	var gbody := StaticBody3D.new()
	gbody.name = "ProvingGroundFloor"
	gbody.position = Vector3(gcx, -0.25, gcz)
	var gcol := CollisionShape3D.new()
	var gbox := BoxShape3D.new()
	gbox.size = Vector3(gw, 0.5, gd)
	gcol.shape = gbox
	gbody.add_child(gcol)

	var gmi := MeshInstance3D.new()
	var gpm := PlaneMesh.new()
	gpm.size = Vector2(gw, gd)
	gpm.material = _mat_proving_ground
	gmi.mesh = gpm
	gmi.position = Vector3(0.0, 0.25, 0.0)
	gbody.add_child(gmi)
	gbody.set_meta("krator_ground", true)
	pg_node.add_child(gbody)


func _build_rail_pad(parent: Node3D, center: Vector3, track_len: float) -> void:
	# Crushed granite ballast bed + timber sleepers + 1.435 m standard-gauge steel rails along Z!
	var bmi := MeshInstance3D.new()
	var bbm := BoxMesh.new()
	bbm.size = Vector3(3.2, 0.08, track_len)
	bbm.material = _mat_ballast
	bmi.mesh = bbm
	bmi.position = center + Vector3(0.0, 0.04, 0.0)
	parent.add_child(bmi)

	var n_sleep := maxi(4, int(floor(track_len / 0.68)))
	var smesh := BoxMesh.new()
	smesh.size = Vector3(2.35, 0.05, 0.22)
	smesh.material = _mat_sleeper
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = smesh
	mm.instance_count = n_sleep
	var z0 := -track_len * 0.5 + 0.35
	var z1 := track_len * 0.5 - 0.35
	for i in n_sleep:
		var z := lerpf(z0, z1, float(i) / float(maxi(1, n_sleep - 1)))
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, center + Vector3(0.0, 0.095, z)))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	parent.add_child(mmi)

	var gauge_half := 0.7175
	for sx in [-1.0, 1.0]:
		var rmi := MeshInstance3D.new()
		var rbm := BoxMesh.new()
		rbm.size = Vector3(0.075, 0.06, track_len)
		rbm.material = _mat_rail_steel
		rmi.mesh = rbm
		rmi.position = center + Vector3(sx * gauge_half, 0.135, 0.0)
		parent.add_child(rmi)


func _spawn_unit_instance(item: Dictionary, P: Dictionary, world_pos: Vector3, is_water: bool, use_trimesh: bool = true, with_collider: bool = true) -> Dictionary:
	var cid := str(item["col_id"])
	var cinfo: Dictionary = item["col_info"]
	var pkey := str(item["key"])
	var v_idx := int(item["variant"])
	var pd: Dictionary = item["piece"]
	var pmeta: Dictionary = P.get("meta", {})
	var surfs: Array = P.get("surfaces", [])

	var unode := Node3D.new()
	unode.name = "%s_%s_v%d" % [cid, pkey, v_idx]
	unode.position = world_pos
	units_root.add_child(unode)

	var tri_total := 0
	var col_faces := PackedVector3Array()
	var surf_list: Array = []

	for si in surfs.size():
		var surf: Dictionary = surfs[si]
		var am: ArrayMesh = surf.get("array_mesh", null)
		if am == null or am.get_surface_count() == 0:
			continue
		var tris := int(surf.get("tris", 0))
		tri_total += tris
		var non_struct := bool(surf.get("non_structural", false))

		var mi := MeshInstance3D.new()
		mi.name = "s_%d" % si
		mi.mesh = am
		if non_struct:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		else:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		unode.add_child(mi)

		surf_list.append({
			"surface": si,
			"tris": tris,
			"fam": _clean_str(surf.get("fam", "")),
			"lib": _clean_str(surf.get("lib", "")),
			"gen_tex": _clean_str(surf.get("gen_tex", "")),
			"non_structural": non_struct,
		})

		if with_collider and use_trimesh and not non_struct and col_faces.size() < 120000:
			_append_mesh_faces(col_faces, surf.get("arrays", []), 36000)

	var real_w := maxf(0.05, float(pmeta.get("w", pd.get("w", 4.0))))
	var real_d := maxf(0.05, float(pmeta.get("d", pd.get("d", 6.0))))
	var real_h := maxf(0.05, float(pmeta.get("h", pd.get("h", 4.0))))
	var w := maxf(0.55, real_w)
	var d := maxf(0.55, real_d)
	var h := maxf(0.45, real_h)
	var draft := float(pmeta.get("draft", pd.get("draft", 0.0)))
	var deck_y := float(pmeta.get("deckY", pd.get("deckY", 0.0)))

	var sb: StaticBody3D = null
	if with_collider:
		sb = StaticBody3D.new()
		sb.name = "UnitCollider"
		if use_trimesh and col_faces.size() >= 9:
			var cs := CollisionShape3D.new()
			var cshape := ConcavePolygonShape3D.new()
			cshape.backface_collision = true
			cshape.set_faces(col_faces)
			cs.shape = cshape
			sb.add_child(cs)
		else:
			# Fast bounding deck/chassis/pedestal collider for dense 200+ item collections
			var cs2 := CollisionShape3D.new()
			var bshape := BoxShape3D.new()
			var box_h := maxf(0.8, deck_y + draft) if is_water else h
			bshape.size = Vector3(maxf(0.5, w * 0.88), box_h, maxf(0.5, d * 0.88))
			cs2.shape = bshape
			cs2.position = Vector3(0.0, (deck_y - draft) * 0.5 if is_water else h * 0.5, 0.0)
			sb.add_child(cs2)
		unode.add_child(sb)

	# Register light fixtures (headlights, taillights, ship lanterns, plasma cells, mech optics)
	var fix_arr: Array = pmeta.get("fixtures", [])
	for fx_v in fix_arr:
		var fx: Dictionary = fx_v
		var p_a: Array = fx.get("pos", [0.0, 1.2, 0.0])
		var d_a: Array = fx.get("dir", [0.0, 0.0, 1.0])
		var c_a: Array = fx.get("color", [1.0, 0.85, 0.6])
		var lpos := world_pos + Vector3(float(p_a[0]), float(p_a[1]), float(p_a[2]))
		var ldir := Vector3(float(d_a[0]), float(d_a[1]), float(d_a[2])).normalized()
		if ldir.length_squared() < 1e-4:
			ldir = Vector3(0.0, 0.0, 1.0)
		var lcol := Color(float(c_a[0]), float(c_a[1]), float(c_a[2]))
		var kind := str(fx.get("kind", "lantern"))
		var bulb := _make_lamp_bulb(lpos - world_pos, lcol, 0.08 if kind != "head" else 0.11)
		unode.add_child(bulb)
		all_fixtures.append({
			"world_pos": lpos,
			"world_dir": ldir,
			"kind": kind,
			"color": lcol,
			"range": float(fx.get("range", 14.0)),
			"amp": float(fx.get("amp", 1.0)),
			"bulb_mi": bulb,
		})

	var v_name := str(pmeta.get("variantName", "v%d" % v_idx))
	var rec := {
		"collection_id": cid,
		"collection_name": str(cinfo.get("name", cid)),
		"category": str(cinfo.get("category", "vehicle")),
		"waterline": is_water,
		"key": pkey,
		"variant": v_idx,
		"variant_name": v_name,
		"variants_total": int(pd.get("variants", 1)),
		"name": str(pd.get("name", pkey)),
		"culture": str(pd.get("culture", "")),
		"family": str(pd.get("family", "unit")),
		"role": str(pd.get("role", "")),
		"blurb": str(pd.get("blurb", "")),
		"crew": pd.get("crew", 1),
		"rail": bool(pd.get("rail", false)),
		"anchor": str(pmeta.get("anchor", pd.get("anchor", "floor"))),
		"w": real_w,
		"d": real_d,
		"h": real_h,
		"draft": draft,
		"deck_y": deck_y,
		"tris": tri_total,
		"fixtures": fix_arr.size(),
		"pos": world_pos,
		"surfaces": surf_list,
		# Compatible keys so KratorObjectInspector also works natively
		"kit_id": cid,
		"lineage": str(cinfo.get("category", "vehicle")),
		"wealth": str(pd.get("role", "")),
		"trades": v_name,
	}
	unode.set_meta("krator_vehicle_record", rec)
	unode.set_meta("krator_piece_record", rec)
	if sb != null:
		sb.set_meta("krator_vehicle_record", rec)
		sb.set_meta("krator_piece_record", rec)
	placed_units.append(rec)
	return rec


static func _clean_str(v: Variant) -> String:
	if v == null:
		return ""
	var s := str(v)
	return "" if s == "<null>" else s


static func _append_mesh_faces(out_faces: PackedVector3Array, arrays: Array, max_tris: int) -> void:
	if arrays.is_empty() or not (arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return
	var V: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var IDX: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
	var n_tri := int(IDX.size() / 3) if IDX.size() > 0 else int(V.size() / 3)
	if n_tri <= 0 or n_tri > max_tris:
		return
	for ti in n_tri:
		var i0 := IDX[ti * 3] if IDX.size() > 0 else ti * 3
		var i1 := IDX[ti * 3 + 1] if IDX.size() > 0 else ti * 3 + 1
		var i2 := IDX[ti * 3 + 2] if IDX.size() > 0 else ti * 3 + 2
		out_faces.append(V[i0])
		out_faces.append(V[i1])
		out_faces.append(V[i2])


static func _make_lamp_bulb(local_pos: Vector3, col: Color, radius: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = radius
	sph.height = radius * 2.0
	sph.radial_segments = 8
	sph.rings = 4
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(col.r * 1.4, col.g * 1.4, col.b * 1.4)
	sph.material = m
	mi.mesh = sph
	mi.position = local_pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false
	return mi


func _spawn_placard_label(rec: Dictionary, pos: Vector3) -> void:
	var v_tag := " (%s)" % str(rec["variant_name"]) if int(rec["variants_total"]) > 1 else ""
	var dim_s := "%.1f×%.1f×%.1f m" % [float(rec["d"]), float(rec["w"]), float(rec["h"])]
	if bool(rec["waterline"]) and float(rec["draft"]) > 0.05:
		dim_s += " (draft %.1f m)" % float(rec["draft"])

	var lbl := Label3D.new()
	lbl.position = pos + Vector3(0.0, 1.72, 0.0)
	lbl.pixel_size = 0.0042
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.modulate = Color(0.96, 0.90, 0.72)
	lbl.outline_modulate = Color(0.05, 0.05, 0.04, 0.95)
	lbl.outline_size = 8
	lbl.font_size = 33
	lbl.text = "%s%s [%s]\n%s · %s · %s · %s tris" % [
		str(rec["name"]), v_tag, str(rec["key"]),
		str(rec["culture"]), str(rec["role"] if str(rec["role"]) != "" else rec["family"]),
		dim_s, _fmt_int(int(rec["tris"]))
	]
	placard_root.add_child(lbl)


func _spawn_placard(rec: Dictionary, pos: Vector3) -> void:
	var post := MeshInstance3D.new()
	post.mesh = _placard_post_mesh
	post.position = pos + Vector3(0.0, 0.71, 0.0)
	placard_root.add_child(post)
	_spawn_placard_label(rec, pos)


# ==============================================================================
# POIs, MINIMAP, CAMERA FRAMING & DYNAMIC LIGHT POOLING
# ==============================================================================
func _populate_pois_and_minimap(bounds: Dictionary, strips: Array) -> void:
	var min_x := float(bounds["min_x"])
	var max_x := float(bounds["max_x"])
	var min_z := float(bounds["min_z"])
	var max_z := float(bounds["max_z"])
	var max_h := float(bounds["max_h"])
	var cx := (min_x + max_x) * 0.5
	var cz := (min_z + max_z) * 0.5
	var span := maxf(32.0, maxf(max_x - min_x, max_z - min_z))

	var pois: Array = []
	pois.append({
		"label": "[Overview] %s" % current_collection.to_upper(),
		"eye": Vector3(cx - span * 0.26, maxf(14.0, span * 0.28 + max_h * 0.25), max_z + span * 0.22),
		"target": Vector3(cx, minf(8.0, max_h * 0.22), cz),
		"walk": false,
	})

	var poi_cap := mini(placed_units.size(), 240)
	for pi_idx in poi_cap:
		var u: Dictionary = placed_units[pi_idx]
		var upos: Vector3 = u["pos"]
		var uw := float(u["w"])
		var ud := float(u["d"])
		var uh := float(u["h"])
		var dist := maxf(7.5, maxf(uw, ud) * 0.82 + uh * 0.45)
		pois.append({
			"label": "[Fly] %s — %s" % [str(u["key"]), str(u["name"])],
			"eye": upos + Vector3(-dist * 0.62, maxf(2.6, uh * 0.42 + dist * 0.22), dist * 0.72),
			"target": upos + Vector3(0.0, clampf(uh * 0.30, 0.8, 12.0), 0.0),
			"walk": false,
		})
		if bool(u["waterline"]):
			var dk: Vector3 = u.get("deck_world", upos + Vector3(0.0, 1.5, 0.0))
			pois.append({
				"label": "[Deck Walk] %s — %s" % [str(u["key"]), str(u["name"])],
				"eye": dk,
				"target": dk + Vector3(0.0, 0.3, 6.0),
				"walk": true,
			})
	host_ui.set_custom_pois(pois)

	var mm := host_ui.minimap
	if mm != null:
		mm.clear()
		mm.set_frame(min_x - 20.0, max_x + 20.0, min_z - 20.0, max_z + 20.0)
		host_ui.minimap_title.text = "OBJECTS MAP — %s" % current_collection.to_upper()
		for st_v in strips:
			var st: Dictionary = st_v
			if bool(st.get("is_quay", false)):
				mm.add_strip(Vector2(float(st["x0"]), float(st["z0"])), Vector2(float(st["x0"]), float(st["z1"])), float(st["w"]), {"tag": "road", "name": "Harbor Head-Quay"})
			else:
				mm.add_strip(Vector2(float(st["x0"]), float(st["z"])), Vector2(float(st["x1"]), float(st["z"])), float(st["w"]), {"tag": "road", "name": str(st.get("name", "Pier"))})
		var rect_stride := maxi(1, int(ceil(float(placed_units.size()) / 600.0)))
		var label_stride := maxi(1, int(ceil(float(placed_units.size()) / 18.0)))
		for ui in range(0, placed_units.size(), rect_stride):
			var r: Dictionary = placed_units[ui]
			var lp: Vector3 = r["pos"]
			var hw := float(r["w"]) * 0.5
			var hd := float(r["d"]) * 0.5
			var tag := "arcology" if bool(r["waterline"]) else "building"
			mm.add_rect(lp.x - hw, lp.x + hw, lp.z - hd, lp.z + hd, {
				"tag": tag,
				"name": "%s (%s)" % [str(r["name"]), str(r["key"])],
				"piece_key": str(r["key"]),
			})
		for ui2 in range(0, placed_units.size(), label_stride):
			var r2: Dictionary = placed_units[ui2]
			var lp2: Vector3 = r2["pos"]
			mm.add_label(lp2.x, lp2.z, str(r2["key"]), {"size": 9, "col": Color(0.95, 0.90, 0.76)})
		mm.reset_view()


func _place_default_overview(bounds: Dictionary) -> void:
	if placed_units.is_empty():
		_place_viewer(Vector3(0.0, 12.0, -24.0), Vector3(0.0, 2.0, 0.0), false)
		return
	# Frame the first 6-10 units closely so ships/mechs/vehicles fill the viewport richly on arrival!
	var sample_n := mini(placed_units.size(), 8)
	var sx0 := INF; var sx1 := -INF
	var sz0 := INF; var sz1 := -INF
	var max_h := 3.0
	for i in sample_n:
		var u: Dictionary = placed_units[i]
		var p: Vector3 = u["pos"]
		var hw := float(u["w"]) * 0.5
		var hd := float(u["d"]) * 0.5
		sx0 = minf(sx0, p.x - hw); sx1 = maxf(sx1, p.x + hw)
		sz0 = minf(sz0, p.z - hd); sz1 = maxf(sz1, p.z + hd)
		max_h = maxf(max_h, float(u.get("eff_h", u["h"])))
	var cx := (sx0 + sx1) * 0.5
	var cz := (sz0 + sz1) * 0.5
	var span := maxf(8.5, maxf(sx1 - sx0, sz1 - sz0))
	var eye := Vector3(cx - span * 0.11, clampf(span * 0.27 + max_h * 0.30, 3.6, 95.0), sz1 + span * 0.56)
	var tgt := Vector3(cx, clampf(max_h * 0.30, 0.95, 18.0), cz)
	_place_viewer(eye, tgt, false)
	# Also park walker safely on the first pier or walkway so pressing `F` immediately walks!
	var u0: Dictionary = placed_units[0]
	var wp0: Vector3 = u0.get("walk_pos", Vector3(0.0, 1.0, 0.0))
	walker.global_position = wp0 + Vector3(0.0, 0.08, 0.0)


func _focus_piece(pkey: String, use_walk: bool) -> bool:
	for u_v in placed_units:
		var u: Dictionary = u_v
		if str(u["key"]) == pkey:
			_set_comment_object_target(str(u.get("collection_id", current_collection)), pkey, str(u.get("name", pkey)))
			var upos: Vector3 = u["pos"]
			var uw := float(u["w"])
			var ud := float(u["d"])
			var uh := float(u["h"])
			if use_walk:
				if _cli_view == "deck" and bool(u["waterline"]):
					var dk: Vector3 = u.get("deck_world", upos + Vector3(0.0, 1.5, 0.0))
					_place_viewer(dk, dk + Vector3(0.0, 0.3, 6.0), true, dk.y)
				else:
					var wp: Vector3 = u.get("walk_pos", upos + Vector3(0.0, 0.1, -ud * 0.65))
					_place_viewer(wp, upos + Vector3(0.0, clampf(uh * 0.32, 1.2, 8.0), 0.0), true, wp.y)
			else:
				var dist := maxf(5.5, maxf(uw, ud) * 0.76 + uh * 0.42)
				# View bow-quarter (+Z/+X or -X/+Z) so headlights, prows, rams, and banners shine!
				var eye := upos + Vector3(-dist * 0.62, maxf(1.9, uh * 0.38 + dist * 0.18), dist * 0.72)
				var tgt := upos + Vector3(0.0, clampf(uh * 0.30, 0.7, 14.0), 0.0)
				_place_viewer(eye, tgt, false)
			return true
	return false


func _apply_cli_initial_view() -> void:
	if _cli_cam != "":
		var cp := _cli_cam.split(",", false)
		if cp.size() >= 5:
			walk_mode = false
			walker_mesh.visible = false
			cam.global_position = Vector3(float(cp[0]), float(cp[1]), float(cp[2]))
			yaw = -deg_to_rad(float(cp[3]))
			pitch = deg_to_rad(float(cp[4]))
			cam.rotation = Vector3(pitch, yaw, 0.0)
			_update_dynamic_lights()
			if _cli_inspect_center and host_ui != null:
				host_ui.set_active_tool("inspect")
			return
	if _cli_piece != "":
		var want_walk := _cli_view in ["pier", "deck", "walk"]
		if _focus_piece(_cli_piece, want_walk):
			_update_dynamic_lights()
			if _cli_inspect_center and host_ui != null:
				host_ui.set_active_tool("inspect")
			return
	if _cli_view == "pier" and not placed_units.is_empty():
		var u0: Dictionary = placed_units[0]
		var wp0: Vector3 = u0.get("walk_pos", Vector3(0.0, 1.0, 0.0))
		_place_viewer(wp0, u0["pos"] + Vector3(0.0, 2.5, 0.0), true, wp0.y)
	elif _cli_view == "deck" and not placed_units.is_empty():
		var u1: Dictionary = placed_units[0]
		var dk1: Vector3 = u1.get("deck_world", u1["pos"] + Vector3(0.0, 1.5, 0.0))
		_place_viewer(dk1, dk1 + Vector3(0.0, 0.3, 6.0), true, dk1.y)


func _update_dynamic_lights() -> void:
	var sun_alt := 0.45
	if sky != null and sky.state != null and sky.state.has("sunDir"):
		var sdir: Vector3 = sky.state["sunDir"]
		sun_alt = asin(clampf(sdir.y, -1.0, 1.0))

	var intensity := 0.0
	if lighting_mode == LIGHT_ON:
		intensity = 1.0
	elif lighting_mode == LIGHT_OFF:
		intensity = 0.0
	else:
		# Smooth ramp on at dusk (sun_alt < 0.16 rad ~ 9 deg)
		intensity = clampf((0.16 - sun_alt) / 0.22, 0.0, 1.0)

	for sp in spot_pool:
		sp.visible = false
	for om in omni_pool:
		om.visible = false
	active_light_count = 0

	var show_bulbs := intensity > 0.04
	for fx_v in all_fixtures:
		var fx: Dictionary = fx_v
		var bmi: MeshInstance3D = fx.get("bulb_mi", null)
		if bmi != null:
			bmi.visible = show_bulbs

	if intensity <= 0.02 or all_fixtures.is_empty() or cam == null:
		return

	var cpos := cam.global_position
	var head_cands: Array = []
	var omni_cands: Array = []

	for fx_v in all_fixtures:
		var fx2: Dictionary = fx_v
		var d2 := cpos.distance_squared_to(fx2["world_pos"] as Vector3)
		if d2 > 340.0 * 340.0:
			continue
		if str(fx2["kind"]) == "head":
			head_cands.append([d2, fx2])
		else:
			omni_cands.append([d2, fx2])

	head_cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	omni_cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))

	var ns := mini(head_cands.size(), spot_pool.size())
	for i in ns:
		var fx_s: Dictionary = (head_cands[i] as Array)[1]
		var sp := spot_pool[i]
		var wp: Vector3 = fx_s["world_pos"]
		var wd: Vector3 = fx_s["world_dir"]
		sp.global_position = wp
		var tgt := wp + wd * 5.0
		if absf(wd.dot(Vector3.UP)) < 0.98:
			sp.look_at_from_position(wp, tgt, Vector3.UP)
		sp.light_color = fx_s["color"]
		sp.spot_range = float(fx_s["range"])
		sp.light_energy = 3.2 * float(fx_s["amp"]) * intensity
		sp.visible = true
		active_light_count += 1

	var no := mini(omni_cands.size(), omni_pool.size())
	for i in no:
		var fx_o: Dictionary = (omni_cands[i] as Array)[1]
		var om := omni_pool[i]
		om.global_position = fx_o["world_pos"]
		om.light_color = fx_o["color"]
		om.omni_range = float(fx_o["range"])
		om.light_energy = 1.85 * float(fx_o["amp"]) * intensity
		om.visible = true
		active_light_count += 1


# ==============================================================================
# NAVIGATION, INSPECTOR, PIN, POLYGON & SCREENSHOT LOOP
# ==============================================================================
func _place_viewer(pos: Vector3, look_at_pt: Vector3, use_walk: bool, exact_y := -9999.0) -> void:
	walk_mode = use_walk
	var eye_pt := pos + Vector3(0.0, 1.64 if use_walk else 0.0, 0.0)
	var dir := look_at_pt - eye_pt
	if dir.length_squared() < 1e-4:
		dir = Vector3(0.0, 0.0, 1.0)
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
	var eye: Vector3 = poi.get("eye", Vector3(0.0, 10.0, -20.0))
	var tgt: Vector3 = poi.get("target", Vector3.ZERO)
	var w := bool(poi.get("walk", false))
	_place_viewer(eye, tgt, w, eye.y if w else -9999.0)


func _set_walk_mode(on: bool) -> void:
	walk_mode = on
	if walk_mode:
		var gh := _sample_ground_y(cam.global_position)
		walker.global_position = Vector3(cam.global_position.x, (gh if is_finite(gh) else 0.95) + 0.08, cam.global_position.z)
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
	var gh := _sample_ground_y(p + Vector3(0.0, 60.0, 0.0))
	var y := gh if is_finite(gh) else 0.95
	walk_mode = true
	walker.global_position = Vector3(p.x, y + 0.08, p.z)
	walker.velocity = Vector3.ZERO
	if avatar_rig != null:
		avatar_rig.snap_yaw(yaw)
		avatar_rig.sync_walker(0.0, true, first_person, Vector3.ZERO, yaw, false)
	else:
		walker_mesh.visible = not first_person
	_sync_camera_to_walker()


func _sample_ground_y(from_pt: Vector3) -> float:
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(from_pt + Vector3(0.0, 15.0, 0.0), from_pt + Vector3(0.0, -250.0, 0.0))
	q.exclude = [walker.get_rid()]
	var hit := space.intersect_ray(q)
	if not hit.is_empty():
		var hy := float((hit["position"] as Vector3).y)
		# Avoid dropping onto submerged harbor seabed below y = -0.3; snap up to water/pier level if over open sea
		return hy if hy >= -0.3 else 0.95
	return 0.0


func _raycast_screen(screen_pos: Vector2) -> Dictionary:
	var ro := cam.project_ray_origin(screen_pos)
	var rd := cam.project_ray_normal(screen_pos)
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(ro, ro + rd * 3500.0)
	q.exclude = [walker.get_rid()]
	var hit := space.intersect_ray(q)
	if not hit.is_empty():
		return hit
	if absf(rd.y) > 1e-4:
		var t := -ro.y / rd.y
		if t > 0.0 and t < 3500.0:
			return {"position": ro + rd * t, "normal": Vector3.UP, "collider": null}
	return {}


func _inspect_at_screen(screen_pos: Vector2, lock_title := false) -> Dictionary:
	var hit := _raycast_screen(screen_pos)
	var col_obj: Object = hit.get("collider", null)
	if col_obj is Node and (col_obj as Node).has_meta("krator_vehicle_record"):
		var rec: Dictionary = (col_obj as Node).get_meta("krator_vehicle_record")
		var hp: Vector3 = hit["position"]
		var dist := cam.global_position.distance_to(hp)
		var surf_names := PackedStringArray()
		for s_v in (rec.get("surfaces", []) as Array):
			var sd: Dictionary = s_v
			var lbl := str(sd.get("gen_tex", "")) if str(sd.get("gen_tex", "")) != "" else (str(sd.get("lib", "")) if str(sd.get("lib", "")) != "" else str(sd.get("fam", "mat")))
			if surf_names.size() < 7 and lbl != "" and not surf_names.has(lbl):
				surf_names.append(lbl)
		var dim_line := "%.2f m L × %.2f m W × %.2f m H" % [float(rec["d"]), float(rec["w"]), float(rec["h"])]
		if bool(rec["waterline"]):
			dim_line += "   |   Draft: %.2f m   |   Deck Y: +%.2f m" % [float(rec["draft"]), float(rec["deck_y"])]
		var title := "%s — %s:%s (v%d: %s)" % [
			str(rec["category"]).to_upper(), str(rec["collection_id"]), str(rec["key"]),
			int(rec["variant"]), str(rec["variant_name"])
		]
		var body := "\n".join([
			"Name:       %s   [%s · crew %s]" % [str(rec["name"]), str(rec["culture"]), str(rec["crew"])],
			"Role/Type:  %s · %s%s" % [str(rec["family"]), str(rec["role"]), (" · standard-gauge rail" if bool(rec["rail"]) else "")],
			"Dimensions: %s" % dim_line,
			"Geometry:   %s tris across %d surfaces (%s) · %d light fixtures" % [
				_fmt_int(int(rec["tris"])), (rec.get("surfaces", []) as Array).size(), ", ".join(surf_names), int(rec["fixtures"])
			],
			"Lore/Notes: %s" % (str(rec["blurb"]) if str(rec["blurb"]) != "" else "—"),
		])
		last_inspect_title = title
		last_inspect_body = body
		if lock_title:
			_inspect_pinned = true
			_set_comment_object_target(str(rec.get("collection_id", "")), str(rec.get("key", "")), str(rec.get("name", "")))
		elif not _inspect_pinned and (_obj_comment_edit == null or not _obj_comment_edit.has_focus()):
			_set_comment_object_target(str(rec.get("collection_id", "")), str(rec.get("key", "")), str(rec.get("name", "")))
		var sfx := " [PINNED — Esc to unlock]" if _inspect_pinned else ""
		host_ui.set_detail_text(title + sfx, body, false)
		if host_ui.active_tool == "inspect" or Input.is_key_pressed(KEY_ALT):
			host_ui.set_tooltip("%s (%s)\n%s\n%.1f m away" % [str(rec["name"]), str(rec["culture"]), dim_line, dist], screen_pos)
		return {"hit": true, "record": rec}

	var roots: Array = [stage_root] if stage_root != null else []
	var ctx := {
		"exclude_rids": [walker.get_rid()] if walker != null else [],
		"ground_label": "Harbor Basin / Proving Ground (%s)" % current_collection,
		"ground_tags": "collection:%s · %d units" % [current_collection, placed_units.size()],
		"max_dist": 3500.0,
	}
	var res := KratorObjectInspector.pick(get_viewport(), cam, screen_pos, roots, ctx)
	last_inspect_title = str(res.get("title", "VEHICLES & VESSELS INSPECTOR"))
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


func _on_tool_changed(t: String) -> void:
	if t == "inspect" and last_inspect_body == "":
		host_ui.set_detail_text("VESSELS, MECHS & VEHICLES INSPECTOR", "Hover or click any ship, mech, walker, motor vehicle, rail car, or cart to inspect its culture, dimensions, waterline draft, triangle count, and library materials.", false)
	elif t == "poly":
		_update_poly_readout()


func _on_pin_action(act: String) -> void:
	if act == "clear":
		has_pin = false
		pin_node.visible = false
	elif act == "fly" and has_pin:
		_place_viewer(pin_pos + Vector3(-9.0, 7.5, 11.0), pin_pos + Vector3(0.0, 1.5, 0.0), false)
	elif act == "walk" and has_pin:
		_place_viewer(pin_pos, pin_pos + Vector3(0.0, 1.6, 5.0), true, pin_pos.y)


func _on_layer_toggled(lname: String, on: bool) -> void:
	if lname == "flora":
		placards_visible = on
		if placard_root != null:
			placard_root.visible = on
	elif lname == "buildings":
		units_visible = on
		if units_root != null:
			units_root.visible = on


func _on_gi_toggled(on: bool) -> void:
	sdfgi_on = on
	if sky != null and sky.env != null:
		sky.env.sdfgi_enabled = on
		sky.env.sdfgi_use_occlusion = on


func _on_minimap_picked(xz: Vector2, shift_pressed: bool, rec: Dictionary) -> void:
	var pkey := str(rec.get("piece_key", ""))
	if pkey != "":
		_focus_piece(pkey, shift_pressed)
		return
	var tgt := Vector3(xz.x, 0.95, xz.y)
	if shift_pressed:
		_place_viewer(tgt, tgt + Vector3(0.0, 1.6, 6.0), true, 0.95)
	else:
		_place_viewer(tgt + Vector3(-12.0, 16.0, -18.0), tgt, false)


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
		host_ui.set_detail_text("POLYGON & HULL/CHASSIS MEASURE", "Click 3D points on hulls, masts, mechs, or piers to measure length, beam, mast height, or deck area.", true)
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
	host_ui.set_detail_text("POLYGON & HULL/CHASSIS MEASURE", "Points: %d   |   3D span: %.2f m   |   XZ area: %.2f m²\nLast point: [%.2f, %.2f, %.2f]" % [
		poly_pts.size(), dist, area, last.x, last.y, last.z
	], true)


func _copy_view_json() -> void:
	var p := cam.global_position
	var lk := p - cam.global_transform.basis.z * 20.0
	var doc := {
		"collection": current_collection,
		"culture": current_culture,
		"hour": snappedf(sky.hour, 0.01),
		"lights": lighting_mode,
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
		var foc := get_viewport().gui_get_focus_owner()
		if (foc is LineEdit or foc is TextEdit) and kev.keycode != KEY_ESCAPE and kev.keycode != KEY_F2:
			return
		match kev.keycode:
			KEY_F2:
				KratorGalleryNav.return_to_gallery(get_tree())
			KEY_H, KEY_F1:
				host_ui.set_chrome_visible(not host_ui.chrome_visible)
			KEY_B, KEY_O:
				_toggle_drawer()
			KEY_ESCAPE:
				if drawer_panel != null and drawer_panel.visible:
					_toggle_drawer(false)
				elif _inspect_pinned:
					_inspect_pinned = false
				elif host_ui.active_tool != "":
					host_ui.set_active_tool("")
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
				cam.global_position += -cam.global_transform.basis.z * (4.0 * speed_mult)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if walk_mode and not first_person:
				tp_dist = minf(24.0, tp_dist + 0.7)
			elif not walk_mode:
				cam.global_position -= -cam.global_transform.basis.z * (4.0 * speed_mult)

	elif ev is InputEventMouseMotion:
		var mm := ev as InputEventMouseMotion
		if _dragging_look:
			yaw -= mm.relative.x * 0.0032
			pitch = clampf(pitch - mm.relative.y * 0.0032, -1.46, 1.46)
		elif _dragging_pan and not walk_mode:
			var right := cam.global_transform.basis.x
			var up := cam.global_transform.basis.y
			cam.global_position += (-right * mm.relative.x + up * mm.relative.y) * (0.055 * speed_mult)
		elif (host_ui.active_tool == "inspect" and not _inspect_pinned) or Input.is_key_pressed(KEY_ALT):
			_inspect_at_screen(mm.position, false)
		elif host_ui != null:
			host_ui.hide_tooltip()


func _physics_process(dt: float) -> void:
	var foc := get_viewport().gui_get_focus_owner()
	if foc is LineEdit or foc is TextEdit:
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

	var sprint := 2.4 if Input.is_key_pressed(KEY_SHIFT) else 1.0

	if walk_mode:
		var flat_basis := Basis(Vector3.UP, yaw)
		var move_dir := flat_basis * Vector3(ix, 0.0, iz)
		if move_dir.length() > 1.0:
			move_dir = move_dir.normalized()
		var walk_spd := 6.5 * speed_mult * sprint
		walker.velocity.x = move_dir.x * walk_spd
		walker.velocity.z = move_dir.z * walk_spd
		if walker.is_on_floor():
			if Input.is_key_pressed(KEY_SPACE):
				walker.velocity.y = 6.4
			else:
				walker.velocity.y = -0.5
		else:
			walker.velocity.y = maxf(walker.velocity.y - 19.6 * dt, -38.0)

		# Step-up assist for gangplanks, coamings, and deck steps up to 0.56 m
		if walker.is_on_floor() and move_dir.length_squared() > 0.05:
			var space := get_world_3d().direct_space_state
			var feet := walker.global_position
			var probe_xz := feet + move_dir.normalized() * 0.54
			var rq := PhysicsRayQueryParameters3D.create(probe_xz + Vector3(0.0, 0.60, 0.0), probe_xz + Vector3(0.0, 0.04, 0.0))
			rq.exclude = [walker.get_rid()]
			var sh := space.intersect_ray(rq)
			if not sh.is_empty():
				var step_h := float((sh["position"] as Vector3).y) - feet.y
				if step_h > 0.05 and step_h <= 0.56 and float((sh["normal"] as Vector3).y) > 0.62:
					walker.global_position.y += step_h + 0.03

		walker.rotation.y = yaw
		walker.move_and_slide()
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
		var vel := f_basis.x * ix + f_basis.z * iz + Vector3.UP * iy
		if vel.length() > 1.0:
			vel = vel.normalized()
		cam.global_position += vel * (26.0 * speed_mult * sprint * dt)


func _sync_camera_to_walker() -> void:
	var head := walker.global_position + Vector3(0.0, 1.64, 0.0)
	if first_person:
		cam.global_position = head
		cam.rotation = Vector3(pitch, yaw, 0.0)
	else:
		var rot_b := Basis.from_euler(Vector3(pitch, yaw, 0.0))
		cam.global_position = head + rot_b.z * tp_dist
		cam.rotation = Vector3(pitch, yaw, 0.0)


func _process(dt: float) -> void:
	_elapsed += dt
	_update_dynamic_lights()

	if _cli_inspect_center and host_ui != null and get_viewport() != null:
		var c_scr := get_viewport().get_visible_rect().size * 0.5
		_inspect_at_screen(c_scr, false)

	if host_ui != null:
		host_ui._syncing = true
		var cult_tag := (" · " + current_culture.to_upper()) if current_culture != "" else ""
		host_ui.title_lbl.text = "KRATOR OBJECTS — %s%s" % [current_collection.to_upper(), cult_tag]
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

		var extra := "Collection: %s (%d units) | Lights: %s (%d active) | Waterline: y=0.0 m" % [
			current_collection, placed_units.size(), lighting_mode, active_light_count
		]
		var pin_v: Variant = pin_pos if has_pin else null
		host_ui.coords_lbl.text = KratorHostUI.format_standalone_coords(cam, 0.0, pin_v, extra)

		if host_ui.minimap != null:
			var vpos := walker.global_position if walk_mode else cam.global_position
			var f := -cam.global_transform.basis.z
			host_ui.minimap.has_viewer = true
			host_ui.minimap.viewer_xz = Vector2(vpos.x, vpos.z)
			host_ui.minimap.viewer_dir = Vector2(f.x, f.z).normalized() if Vector2(f.x, f.z).length() > 1e-3 else Vector2(0.0, 1.0)
			host_ui.minimap.has_pin = has_pin
			host_ui.minimap.pin_xz = Vector2(pin_pos.x, pin_pos.z)
			host_ui.minimap.queue_redraw()

	if _shot_path != "":
		_shot_frames += 1
		if _shot_frames >= 16:
			var img := get_viewport().get_texture().get_image()
			if img != null:
				var abs_p := ProjectSettings.globalize_path(_shot_path) if _shot_path.begins_with("res://") else _shot_path
				DirAccess.make_dir_recursive_absolute(abs_p.get_base_dir())
				img.save_png(abs_p)
				print("WROTE_SHOT " + abs_p)
			_shot_path = ""
			get_tree().quit(0)
