# Krator R&D Prototype Showcase Lab (`res://proto_lab.tscn` / `godot/proto_lab.gd`).
# Interactive & batch-renderable side-by-side A/B benchmark across 5 rendering & procedural worldbuilding upgrades:
#   Station 1 (`arch`):     Weighted Straight-Skeleton L/T roofs + 2x2 PBR Raycast Interior Mapping + 12-step Secant POM & Cavity Wear
#   Station 2 (`lighting`): Godot 4.7 `AreaLight3D` portals/lantern + Box `ReflectionProbe` + Local `VoxelGI` vs 5x `OmniLight3D`
#   Station 3 (`flora`):    Auto-computed `crown_c`/`crown_b` Dome Normals + Chlorophyll `BACKLIGHT` + Viscoelastic Foliage Trampling
#   Station 4 (`impostor`): Runtime 8x8 Hemisphere Octahedral Impostor (2 tris, dynamic sun relighting + 320-tree hillside MultiMesh)
#   Station 5 (`fauna`):    Godot 4.7 `TwoBoneIK3D` + `SpringBoneSimulator3D` + `LookAtModifier3D` slope stance, 160-horse VAT MultiMesh,
#                           and 256-bird `#version 450` Vulkan Compute-Shader Boids flock (`kits/fauna/models/*.json`, 0 Meshy calls).
#
# CLI usage:
#   godot --path godot res://proto_lab.tscn
#   godot --path godot res://proto_lab.tscn '--' '--station=arch' '--shot=/abs/out.png'
#   godot --path godot res://proto_lab.tscn '--' '--shot-batch=/abs/jobs.json'
#
# Keys: 1-5 jump to station, [ / ] or H / J step hour, WASD/QE + Right-Drag fly camera, Shift x3 speed, F1 hide HUD, F2 Gallery.
extends Node3D

const KratorSky := preload("res://krator/sky.gd")
const SwMaterials := preload("res://skywatch/sw_materials.gd")

const STATIONS := {
	"arch": {
		"idx": 1,
		"title": "1. Architecture: Weighted Straight-Skeleton L/T Roofs + Raycast Interior Mapping + Secant POM/Cavity",
		"sub": "LEFT (Baseline): Overlapping BoxMesh roof clash, flat masonry, flat window cards  |  RIGHT (Prototype): Watertight L & T Straight-Skeleton roofs, 2x2 PBR Interior Mapping, 12-step POM + dihedral cavity/arris wear",
		"cam": Vector3(-160.0, 10.8, 17.5),
		"look": Vector3(-159.5, 3.4, -1.5),
		"hour": 16.15,
	},
	"arch_closeup": {
		"idx": 1,
		"title": "1B. Architecture Close-Up: Single-Quad 3D Interior Mapping + Contact-Shadowed POM & Arris Wear",
		"sub": "2 triangles per window raycasting Longsong bookshelves, coffered ceilings, rugs & glass Fresnel + 12-step POM recessed mortar shadows",
		"cam": Vector3(-156.8, 3.55, 8.15),
		"look": Vector3(-152.2, 2.85, 1.8),
		"hour": 16.45,
	},
	"lighting": {
		"idx": 2,
		"title": "2. Lighting (Godot 4.7): Rectangular AreaLight3D + Box ReflectionProbe + VoxelGI Bounce vs 5x OmniLight3D",
		"sub": "LEFT (Baseline): 5x OmniLight3D point smears & dark coffer corners  |  RIGHT (Prototype): 3x Godot 4.7 AreaLight3D rectangular emitters + box-projected ReflectionProbe + baked VoxelGI warm rug/sandstone bounce",
		"cam": Vector3(-80.0, 2.75, 12.6),
		"look": Vector3(-80.0, 2.55, -2.5),
		"hour": 17.70,
	},
	"flora": {
		"idx": 3,
		"title": "3. Flora: Auto Canopy Dome Normals + Chlorophyll BACKLIGHT + Viscoelastic Beast Trampling Wake",
		"sub": "LEFT (Baseline): Unbent flat card normals, zero BACKLIGHT, rigid grass clipping horse  |  RIGHT (Prototype): Auto crown_c/crown_b dome normals, warm chlorophyll BACKLIGHT transmittance & live parted trampling trail",
		"cam": Vector3(0.0, 5.25, -12.8),
		"look": Vector3(0.0, 1.85, 0.3),
		"hour": 16.55,
	},
	"impostor": {
		"idx": 4,
		"title": "4. Flora Far-LOD: Runtime 8x8 Hemisphere Octahedral Impostor vs Crossed Billboard (40° Mesa Overlook)",
		"sub": "LEFT: Full 3D Tree (~1,150 tris)  |  CENTER (Baseline): 2-Card Crossed Billboard (collapses to X from above)  |  RIGHT (Prototype): 2-Triangle Octahedral Impostor (dynamic sun relit) + 320-Tree Hillside MultiMesh (1 draw)",
		"cam": Vector3(80.0, 13.8, 16.8),
		"look": Vector3(80.0, 3.2, -6.0),
		"hour": 15.80,
	},
	"fauna": {
		"idx": 5,
		"title": "5. Fauna: Godot 4.7 TwoBoneIK3D + SpringBone Slope Stance, 160-Horse VAT MultiMesh & 256-Bird GPU Compute Boids",
		"sub": "FOREGROUND 22° SIDE RAMPS — LEFT (Baseline): Floating/clipping hooves  |  RIGHT (Prototype): 4x Godot 4.7 TwoBoneIK3D + SpringBone tail + LookAt head  |  MIDGROUND: 160 VAT Horses (1 draw)  |  SKY: 256 Compute Boids",
		"cam": Vector3(160.0, 3.35, 11.2),
		"look": Vector3(160.0, 2.75, -7.5),
		"hour": 15.50,
	},
}

const STATION_KEYS := ["arch", "lighting", "flora", "impostor", "fauna"]

var repo_root := ""
var sky: Node3D = null
var cam: Camera3D = null
var sw_mats: RefCounted = null
var look_spec: Dictionary = {}

# Exposed prototype metrics for `tests/proto_lab_test.gd`
var metrics := {
	"ready": false,
	"arch_l_faces": 0,
	"arch_l_valleys": 0,
	"arch_t_faces": 0,
	"arch_t_valleys": 0,
	"lighting_area_count": 0,
	"lighting_omni_count": 0,
	"flora_trample_max": 0.0,
	"impostor_views": 0,
	"impostor_bake_ms": 0.0,
	"impostor_forest_count": 0,
	"fauna_baseline_foot_err_m": 0.0,
	"fauna_ik47_foot_err_m": 0.0,
	"vat_herd_count": 0,
	"vat_frames": 0,
	"boids_count": 0,
	"boids_gpu_compute": false,
}

# Live simulation state
var trample_field: KProtoFlora.TrampleField = null
var trample_horse: Node3D = null
var trample_angle := -1.6
var vat_material: ShaderMaterial = null
var boids_flock: KProtoFauna.GpuBoidsFlock = null
var beast_baseline: Dictionary = {}
var beast_ik47: Dictionary = {}
var lighting_proto_info: Dictionary = {}

# Camera & UI state
var current_station := "arch"
var hour := 16.15
var hud_layer: CanvasLayer = null
var title_lbl: Label = null
var sub_lbl: Label = null
var stats_lbl: Label = null
var _hide_hud_on_shot := false
var _dragging := false
var _yaw := 0.0
var _pitch := -0.15
var _sim_t := 0.0

# CLI batch screenshot runner
var _shot_single := ""
var _batch_jobs: Array = []
var _batch_idx := -1
var _wait_frames := 0


func _ready() -> void:
	repo_root = ProjectSettings.globalize_path("res://..").trim_suffix("/")
	_parse_cli_args()
	_setup_environment_and_sky()
	_setup_ground()

	sw_mats = SwMaterials.new()
	sw_mats.build_all(repo_root)

	_build_station_1_architecture(Vector3(-160.0, 0.0, 0.0))
	_build_station_2_lighting(Vector3(-80.0, 0.0, 0.0))
	_build_station_3_flora(Vector3(0.0, 0.0, 0.0))
	_build_station_4_impostor(Vector3(80.0, 0.0, 0.0))
	_build_station_5_fauna(Vector3(160.0, 0.0, 0.0))

	_setup_hud()
	apply_station(current_station)

	# Pre-advance trampling trail, boids, and VAT clock so frame 0 already exhibits bold wakes & flocks
	for _step in range(64):
		_step_simulations(0.05)

	metrics["ready"] = true

	if not _batch_jobs.is_empty():
		_batch_idx = 0
		_start_batch_job(_batch_jobs[0])
	elif _shot_single != "":
		_wait_frames = 8


func _parse_cli_args() -> void:
	var args := OS.get_cmdline_user_args()
	look_spec = KratorLook.from_args(args)
	if not Array(args).any(func(a: String): return a.begins_with("--look=")):
		look_spec = KratorLook.tier("high")
		# Disable delayed occlusion pop for immediate deterministic A/B captures
		look_spec["occlusion"] = false
	for raw_a: String in args:
		var a := raw_a.trim_prefix("\"").trim_suffix("\"")
		if a.begins_with("--station="):
			var st := a.trim_prefix("--station=").trim_prefix("\"").trim_suffix("\"")
			if STATIONS.has(st):
				current_station = st
		elif a.begins_with("--hour="):
			hour = float(a.trim_prefix("--hour="))
		elif a.begins_with("--shot="):
			_shot_single = a.trim_prefix("--shot=").trim_prefix("\"").trim_suffix("\"")
		elif a == "--hide-ui":
			_hide_hud_on_shot = true
		elif a.begins_with("--shot-batch="):
			var bp := a.trim_prefix("--shot-batch=").trim_prefix("\"").trim_suffix("\"")
			if FileAccess.file_exists(bp):
				var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(bp))
				if parsed is Array:
					_batch_jobs = parsed
				elif parsed is Dictionary and (parsed as Dictionary).get("shots") is Array:
					_batch_jobs = (parsed as Dictionary)["shots"]


func _setup_environment_and_sky() -> void:
	sky = KratorSky.new()
	sky.name = "KratorSky"
	sky.site_px = Vector2(1306.0, 1634.0)
	sky.day = 75.0
	add_child(sky)
	sky.set_process(false)

	cam = Camera3D.new()
	cam.name = "LabCamera"
	cam.fov = 48.0
	cam.near = 0.15
	cam.far = 2500.0
	add_child(cam)
	cam.current = true

	KratorLook.apply(look_spec, sky.env, sky.sun, get_viewport())
	sky.env.glow_hdr_luminance_cap = 5.5
	_set_hour(hour)


func _set_hour(h: float) -> void:
	hour = fposmod(h, 24.0)
	if sky != null:
		sky.hour = hour
		if sky.has_method("_update"):
			sky.call("_update")
	RenderingServer.global_shader_parameter_set("atm_hour", hour)
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun_l: DirectionalLight3D = sky.get("sun")
		var sdir: Vector3 = sun_l.global_transform.basis.z.normalized()
		RenderingServer.global_shader_parameter_set("atm_sun_dir", sdir)


func _setup_ground() -> void:
	var ls := repo_root + "/settlements/longsong/tex/"
	var pave_mat := StandardMaterial3D.new()
	pave_mat.albedo_texture = ImageTexture.create_from_image(KProtoArch._load_img_safe(ls + "paving.albedo.webp", Color(0.54, 0.50, 0.44), 256))
	pave_mat.albedo_color = Color(0.76, 0.72, 0.66)
	pave_mat.normal_enabled = true
	pave_mat.normal_texture = ImageTexture.create_from_image(KProtoArch._load_img_safe(ls + "paving.normal.webp", Color(0.5, 0.5, 1.0), 256))
	pave_mat.roughness_texture = ImageTexture.create_from_image(KProtoArch._load_img_safe(ls + "paving.rough.webp", Color(0.82, 0.82, 0.82), 256))
	pave_mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	pave_mat.roughness = 0.88
	pave_mat.uv1_triplanar = true
	pave_mat.uv1_world_triplanar = true
	pave_mat.uv1_scale = Vector3(0.38, 0.38, 0.38)

	var g_mi := MeshInstance3D.new()
	g_mi.name = "LabGroundPlane"
	var bm := BoxMesh.new()
	bm.size = Vector3(560.0, 1.0, 220.0)
	g_mi.mesh = bm
	g_mi.position = Vector3(0.0, -0.5, -15.0)
	g_mi.material_override = pave_mat
	add_child(g_mi)


# ======================================================================================================================
# STATION 1: BUILDING ARCHITECTURE (Straight-Skeleton L/T Roofs + Interior Mapping + Secant POM / Cavity Wear)
# ======================================================================================================================

func _build_station_1_architecture(center: Vector3) -> void:
	var st := Node3D.new()
	st.name = "Station1_Architecture"
	st.position = center
	add_child(st)

	var ls_tex := repo_root + "/settlements/longsong/tex"
	var jj_tex := repo_root + "/settlements/jimjam/tex"

	var room_atlas := KProtoArch.build_room_atlas_texture(repo_root)
	var mat_win_base := KProtoArch.build_interior_window_material(repo_root, room_atlas, true, Vector2(3.0, 2.0))
	var mat_win_proto := KProtoArch.build_interior_window_material(repo_root, room_atlas, false, Vector2(3.0, 2.0))

	var mat_wall_base := KProtoArch.build_pom_material(ls_tex, "ashlar", Vector2(1.90, 1.90), Vector3(0.88, 0.82, 0.73), 0.0, true, true)
	var mat_wall_proto := KProtoArch.build_pom_material(ls_tex, "ashlar", Vector2(1.90, 1.90), Vector3(0.88, 0.82, 0.73), 0.042, true, false)
	var mat_tile := KProtoArch.build_pom_material(jj_tex, "domeTerracotta", Vector2(1.45, 1.45), Vector3(0.95, 0.86, 0.80), 0.026, false, false)
	var mat_tile_base := KProtoArch.build_pom_material(jj_tex, "domeTerracotta", Vector2(1.45, 1.45), Vector3(0.95, 0.86, 0.80), 0.0, true, true)
	var mat_soffit: Material = (sw_mats.get("mats") as Dictionary).get("timber_dark")
	var mat_ridge: Material = (sw_mats.get("mats") as Dictionary).get("brick_ochre")

	# Shared L-shaped guildhall footprint (CCW in 2D XZ: outer corner at (-3.6, 3.2), two wings 7.2 m x 6.4 m)
	var l_poly := PackedVector2Array([
		Vector2(-3.6, -3.2),
		Vector2(3.6, -3.2),
		Vector2(3.6, 0.4),
		Vector2(0.2, 0.4),
		Vector2(0.2, 3.6),
		Vector2(-3.6, 3.6),
	])
	var wall_h := 5.2

	# --- LEFT: BASELINE L-BUILDING (Overlapping BoxMesh pitched roofs clashing at corner + flat walls + flat windows) ---
	var left_b := Node3D.new()
	left_b.name = "BaselineLBuilding"
	left_b.position = Vector3(-7.4, 0.0, 0.0)
	st.add_child(left_b)

	var base_walls := _extrude_footprint_walls(l_poly, 0.0, wall_h, mat_wall_base)
	var mi_bw := MeshInstance3D.new()
	mi_bw.mesh = base_walls
	mi_bw.material_override = mat_wall_base
	left_b.add_child(mi_bw)

	# Naive overlapping pitched prism blocks on the two L-wings (creates ugly interpenetrating gable/valley clash)
	_add_naive_box_gable(left_b, Vector3(0.0, wall_h, -1.4), Vector2(7.6, 4.0), 1.65, 0.0, mat_tile_base)
	_add_naive_box_gable(left_b, Vector3(-1.7, wall_h, 1.1), Vector2(4.2, 5.4), 1.85, PI * 0.5, mat_tile_base)
	_add_facade_windows(left_b, l_poly, wall_h, mat_win_base)

	# --- RIGHT: PROTOTYPE L-GUILDHALL (Weighted Straight-Skeleton Roof + POM/Cavity Wear + Raycast Interior Mapping) ---
	var right_b := Node3D.new()
	right_b.name = "ProtoLGuildhall"
	right_b.position = Vector3(7.4, 0.0, 0.0)
	st.add_child(right_b)

	var proto_walls_raw := _extrude_footprint_walls(l_poly, 0.0, wall_h, mat_wall_proto)
	var proto_walls := KProtoArch.bake_mesh_cavity_curvature(proto_walls_raw, 0.0, 2.8)
	var mi_pw := MeshInstance3D.new()
	mi_pw.mesh = proto_walls
	mi_pw.material_override = mat_wall_proto
	right_b.add_child(mi_pw)

	var l_weights := PackedFloat32Array([1.0, 1.25, 1.0, 1.0, 1.25, 1.0])
	var l_roof := KProtoArch.build_straight_skeleton_roof(l_poly, l_weights, wall_h, 0.58, 0.42, mat_tile, mat_soffit, mat_ridge)
	metrics["arch_l_faces"] = int(l_roof["face_count"])
	metrics["arch_l_valleys"] = int(l_roof["valley_count"])

	var mi_lr := MeshInstance3D.new()
	mi_lr.name = "StraightSkeletonRoofL"
	mi_lr.mesh = l_roof["mesh"]
	right_b.add_child(mi_lr)

	var mi_lcap := MeshInstance3D.new()
	mi_lcap.name = "RidgeCapsL"
	mi_lcap.mesh = l_roof["ridge_mesh"]
	right_b.add_child(mi_lcap)

	_add_facade_windows(right_b, l_poly, wall_h, mat_win_proto)

	# Canonical Jamṭōkku embossed cultural script lintel plaque (0 English in-world!)
	if sw_mats.has_method("make_jamtokku_sign_material"):
		var plaque_mat: Material = sw_mats.call("make_jamtokku_sign_material", "kashala", true)
		KProtoLighting._add_box(right_b, "JamtokkuPlaque", Vector3(-1.7, 4.74, 3.64), Vector3(1.55, 0.42, 0.08), plaque_mat)

	# --- REAR RIGHT: T-SHAPED ANNEX (Proving dual-reflex-valley T-junction straight-skeleton roof!) ---
	var t_b := Node3D.new()
	t_b.name = "ProtoTHall"
	t_b.position = Vector3(7.6, 0.0, -10.8)
	st.add_child(t_b)

	var t_poly := PackedVector2Array([
		Vector2(-4.4, -2.6),
		Vector2(4.4, -2.6),
		Vector2(4.4, 0.4),
		Vector2(1.6, 0.4),
		Vector2(1.6, 3.4),
		Vector2(-1.6, 3.4),
		Vector2(-1.6, 0.4),
		Vector2(-4.4, 0.4),
	])
	var t_walls := KProtoArch.bake_mesh_cavity_curvature(_extrude_footprint_walls(t_poly, 0.0, 4.6, mat_wall_proto), 0.0, 2.5)
	var mi_tw := MeshInstance3D.new()
	mi_tw.mesh = t_walls
	mi_tw.material_override = mat_wall_proto
	t_b.add_child(mi_tw)

	var t_roof := KProtoArch.build_straight_skeleton_roof(t_poly, PackedFloat32Array(), 4.6, 0.56, 0.38, mat_tile, mat_soffit, mat_ridge)
	metrics["arch_t_faces"] = int(t_roof["face_count"])
	metrics["arch_t_valleys"] = int(t_roof["valley_count"])

	var mi_tr := MeshInstance3D.new()
	mi_tr.mesh = t_roof["mesh"]
	t_b.add_child(mi_tr)
	var mi_tcap := MeshInstance3D.new()
	mi_tcap.mesh = t_roof["ridge_mesh"]
	t_b.add_child(mi_tcap)
	_add_facade_windows(t_b, t_poly, 4.6, mat_win_proto)


func _extrude_footprint_walls(poly: PackedVector2Array, y0: float, y1: float, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
	var n := poly.size()
	for i in range(n):
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var dir := (b - a).normalized()
		# Outward normal for 2D CCW polygon in XZ plane (where +Y is up): (dir.y, 0, -dir.x)
		var n_out := Vector3(dir.y, 0.0, -dir.x).normalized()
		var len_e := a.distance_to(b)
		var p0 := Vector3(a.x, y0, a.y)
		var p1 := Vector3(b.x, y0, b.y)
		var p2 := Vector3(b.x, y1, b.y)
		var p3 := Vector3(a.x, y1, a.y)
		# Subdivide wall vertically & horizontally so vertex curvature/ground AO interpolates smoothly!
		var nx := maxi(2, int(ceil(len_e / 1.2)))
		var ny := 4
		for ix in range(nx):
			var u0 := float(ix) / float(nx)
			var u1 := float(ix + 1) / float(nx)
			var xa := p0.lerp(p1, u0)
			var xb := p0.lerp(p1, u1)
			for iy in range(ny):
				var v0 := float(iy) / float(ny)
				var v1 := float(iy + 1) / float(ny)
				var q00 := Vector3(xa.x, lerpf(y0, y1, v0), xa.z)
				var q10 := Vector3(xb.x, lerpf(y0, y1, v0), xb.z)
				var q11 := Vector3(xb.x, lerpf(y0, y1, v1), xb.z)
				var q01 := Vector3(xa.x, lerpf(y0, y1, v1), xa.z)
				KProtoArch._emit_cw_quad(st, q00, q10, q11, q01, n_out, n_out, n_out, n_out,
					Vector2(u0 * len_e, v0 * (y1 - y0)), Vector2(u1 * len_e, v0 * (y1 - y0)),
					Vector2(u1 * len_e, v1 * (y1 - y0)), Vector2(u0 * len_e, v1 * (y1 - y0)),
					Color.WHITE)
	st.generate_tangents()
	return st.commit()


func _add_facade_windows(parent: Node3D, poly: PackedVector2Array, wall_h: float, win_mat: ShaderMaterial) -> void:
	var n := poly.size()
	for i in range(n):
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var len_e := a.distance_to(b)
		if len_e < 2.6:
			continue
		var dir := (b - a) / len_e
		var n_out := Vector3(dir.y, 0.0, -dir.x).normalized()
		var cols := maxi(1, int(floor((len_e - 0.8) / 2.1)))
		var rows := 2 if wall_h >= 4.4 else 1
		var w_span := float(cols) * 1.65
		var h_span := float(rows) * 1.65
		var mid := (a + b) * 0.5
		var center3 := Vector3(mid.x, wall_h * 0.54, mid.y) + n_out * 0.035

		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var mat_inst := win_mat.duplicate() as ShaderMaterial
		mat_inst.set_shader_parameter("room_grid", Vector2(float(cols), float(rows)))
		mat_inst.set_shader_parameter("seed_offset", float(i) * 7.3)
		st.set_material(mat_inst)

		var right3 := Vector3(dir.x, 0.0, dir.y)
		var hw := w_span * 0.5
		var hh := h_span * 0.5
		var p0 := center3 - right3 * hw - Vector3.UP * hh
		var p1 := center3 + right3 * hw - Vector3.UP * hh
		var p2 := center3 + right3 * hw + Vector3.UP * hh
		var p3 := center3 - right3 * hw + Vector3.UP * hh
		KProtoArch._emit_cw_quad(st, p0, p1, p2, p3, n_out, n_out, n_out, n_out,
			Vector2(0.0, 1.0), Vector2(1.0, 1.0), Vector2(1.0, 0.0), Vector2(0.0, 0.0), Color.WHITE)
		st.generate_tangents()

		var mi := MeshInstance3D.new()
		mi.name = "WindowBank_%d" % i
		mi.mesh = st.commit()
		parent.add_child(mi)


func _add_naive_box_gable(parent: Node3D, pos: Vector3, sz_xz: Vector2, rise: float, ry: float, mat: Material) -> void:
	var pm := PrismMesh.new()
	pm.size = Vector3(sz_xz.x, rise, sz_xz.y)
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.position = pos + Vector3(0.0, rise * 0.5, 0.0)
	mi.rotation.y = ry
	mi.material_override = mat
	parent.add_child(mi)


# ======================================================================================================================
# STATION 2: GODOT 4.7 LIGHTING (`AreaLight3D` + `ReflectionProbe` + `VoxelGI` vs 5x `OmniLight3D`)
# ======================================================================================================================

func _build_station_2_lighting(center: Vector3) -> void:
	var st := Node3D.new()
	st.name = "Station2_Lighting"
	st.position = center
	add_child(st)

	var base_info := KProtoLighting.build_pavilion_bay(st, sw_mats, repo_root, Vector3(-5.8, 0.0, 0.0), false, false)
	lighting_proto_info = KProtoLighting.build_pavilion_bay(st, sw_mats, repo_root, Vector3(5.8, 0.0, 0.0), true, true)

	metrics["lighting_omni_count"] = int(base_info["omni_count"])
	metrics["lighting_area_count"] = int(lighting_proto_info["area_count"])


# ======================================================================================================================
# STATION 3: FLORA CANOPY DOME NORMALS, CHLOROPHYLL BACKLIGHT & VISCOELASTIC TRAMPLING
# ======================================================================================================================

func _build_station_3_flora(center: Vector3) -> void:
	var st := Node3D.new()
	st.name = "Station3_Flora"
	st.position = center
	add_child(st)

	var tree_assets := KProtoFlora.build_hero_tree_assets(repo_root, 42, 6.8)
	var horse_sp := KProtoFauna.decode_species_json(repo_root + "/kits/fauna/models/horse.json", 1.15)

	# Note: Station 3 camera sits at z = -12.8 looking toward +Z (into afternoon backlight),
	# so Screen-LEFT is +X (+5.6) and Screen-RIGHT is -X (-5.6)!
	# --- SCREEN LEFT (+X): BASELINE TREE + RIGID UNTRAMPLED MEADOW ---
	var base_pos := Vector3(5.6, 0.0, 0.0)
	var t_base := Node3D.new()
	t_base.name = "TreeBaseline"
	t_base.position = base_pos + Vector3(0.0, 0.0, 2.2)
	st.add_child(t_base)

	var mi_tb := MeshInstance3D.new()
	mi_tb.mesh = tree_assets["trunk_mesh"]
	t_base.add_child(mi_tb)

	var mat_crown_base := KProtoFlora.make_foliage_material(tree_assets["leaf_texture"], tree_assets["crown_mesh"], true, false)
	var mi_cb := MeshInstance3D.new()
	mi_cb.mesh = tree_assets["crown_mesh"]
	mi_cb.material_override = mat_crown_base
	t_base.add_child(mi_cb)

	KProtoFlora.build_meadow_sward(st, repo_root, base_pos, Vector2(4.6, 5.2), 1050, true, 108)
	if not horse_sp.is_empty():
		var h_base := KProtoFauna.instantiate_beast(horse_sp, "walk")
		var hr_b: Node3D = h_base["root"]
		hr_b.position = base_pos + Vector3(0.1, 0.0, -1.7)
		hr_b.rotation.y = -1.25
		st.add_child(hr_b)

	# --- SCREEN RIGHT (-X): PROTOTYPE TREE (Auto Dome Normals + BACKLIGHT) + VISCOELASTIC TRAMPLED MEADOW ---
	var proto_pos := Vector3(-5.6, 0.0, 0.0)
	var t_proto := Node3D.new()
	t_proto.name = "TreeProtoDomeBacklight"
	t_proto.position = proto_pos + Vector3(0.0, 0.0, 2.2)
	st.add_child(t_proto)

	var mi_tp := MeshInstance3D.new()
	mi_tp.mesh = tree_assets["trunk_mesh"]
	t_proto.add_child(mi_tp)

	var mat_crown_proto := KProtoFlora.make_foliage_material(tree_assets["leaf_texture"], tree_assets["crown_mesh"], false, false)
	var mi_cp := MeshInstance3D.new()
	mi_cp.mesh = tree_assets["crown_mesh"]
	mi_cp.material_override = mat_crown_proto
	t_proto.add_child(mi_cp)

	var sward_proto := KProtoFlora.build_meadow_sward(st, repo_root, proto_pos, Vector2(4.6, 5.2), 1050, false, 108)
	trample_field = KProtoFlora.TrampleField.new(Vector2(center.x + proto_pos.x, center.z + proto_pos.z), 12.0, 128)
	trample_field.recovery_rate = 0.032 # Long viscoelastic turf wake across foreground patrol arc
	trample_field.bend_dist_m = 0.95
	trample_field.bind_material(sward_proto["material"])

	if not horse_sp.is_empty():
		var h_pr := KProtoFauna.instantiate_beast(horse_sp, "walk")
		trample_horse = h_pr["root"]
		st.add_child(trample_horse)
		trample_horse.global_position = Vector3(center.x + proto_pos.x + 2.25 * cos(trample_angle), 0.0, -1.55 + 1.45 * sin(trample_angle))


# ======================================================================================================================
# STATION 4: RUNTIME HEMISPHERE OCTAHEDRAL IMPOSTOR BAKER & 320-TREE HILLSIDE MULTIMESH
# ======================================================================================================================

func _build_station_4_impostor(center: Vector3) -> void:
	var st := Node3D.new()
	st.name = "Station4_OctahedralImpostor"
	st.position = center
	add_child(st)

	var tree_assets := KProtoFlora.build_hero_tree_assets(repo_root, 42, 6.8)
	var cp: Dictionary = tree_assets["crown_params"]
	var cc: Vector4 = cp["crown_c"]

	var parts := [
		{
			"mesh": tree_assets["trunk_mesh"],
			"image": tree_assets["bark_image"],
			"tint": Color(0.76, 0.66, 0.54),
			"alpha_cut": 0.0,
			"dome_center": Vector3.ZERO,
			"dome_k": 0.0,
		},
		{
			"mesh": tree_assets["crown_mesh"],
			"image": tree_assets["leaf_image"],
			"tint": Color(0.58, 0.72, 0.36),
			"alpha_cut": 0.34,
			"dome_center": Vector3(cc.x, cc.y, cc.z),
			"dome_k": 0.78,
		},
	]

	var imp := KProtoImpostor.bake_octahedral(parts, 8, 44)
	metrics["impostor_views"] = int(imp["occupied_views"])
	metrics["impostor_bake_ms"] = float(imp["bake_ms"])

	# 1. Left: Full 3D Reference Tree
	var ref_node := Node3D.new()
	ref_node.name = "Full3DReferenceTree"
	ref_node.position = Vector3(-5.8, 0.0, 2.5)
	st.add_child(ref_node)
	var mi_t := MeshInstance3D.new()
	mi_t.mesh = tree_assets["trunk_mesh"]
	ref_node.add_child(mi_t)
	var mi_c := MeshInstance3D.new()
	mi_c.mesh = tree_assets["crown_mesh"]
	mi_c.material_override = KProtoFlora.make_foliage_material(tree_assets["leaf_texture"], tree_assets["crown_mesh"], false, false)
	ref_node.add_child(mi_c)

	# 2. Center: Naive 2-Card Crossed Flat Billboard (4 tris — collapses into X-shape from 40° mesa camera)
	var bb_mi := MeshInstance3D.new()
	bb_mi.name = "BaselineCrossedBillboard"
	bb_mi.mesh = KProtoImpostor.build_naive_crossed_billboard(imp)
	bb_mi.position = Vector3(0.0, 0.0, 2.5)
	st.add_child(bb_mi)

	# 3. Right: 2-Triangle Hemisphere Octahedral Impostor (dynamic sun relighting + depth-blended top-down crown!)
	var oct_mi := MeshInstance3D.new()
	oct_mi.name = "ProtoOctahedralImpostor"
	oct_mi.mesh = imp["quad_mesh"]
	oct_mi.material_override = imp["material"]
	oct_mi.position = Vector3(5.8, 0.0, 2.5)
	st.add_child(oct_mi)

	# 4. Background Hillside: 320 Octahedral Impostor Trees in ONE `MultiMeshInstance3D` draw call!
	var forest_cnt := 320
	metrics["impostor_forest_count"] = forest_cnt
	var hill_mat: Material = (sw_mats.get("mats") as Dictionary).get("rubble")
	var hill_mesh := _build_hillside_mesh(46.0, 42.0, 8.5, hill_mat)
	var hill_mi := MeshInstance3D.new()
	hill_mi.name = "DistantHillside"
	hill_mi.mesh = hill_mesh
	hill_mi.position = Vector3(0.0, 0.0, -32.0)
	st.add_child(hill_mi)

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = imp["quad_mesh"]
	mm.instance_count = forest_cnt

	var rng := RandomNumberGenerator.new()
	rng.seed = 4040
	for i in range(forest_cnt):
		var fx := rng.randf_range(-21.0, 21.0)
		var fz := rng.randf_range(-19.0, 19.0)
		var slope_t := clampf((19.0 - fz) / 38.0, 0.0, 1.0)
		var fy := slope_t * 8.5 + sin(fx * 0.22) * 0.45
		var sc := rng.randf_range(0.78, 1.24)
		var ry := rng.randf_range(0.0, TAU)
		var b := Basis.from_euler(Vector3(0.0, ry, 0.0)).scaled(Vector3.ONE * sc)
		mm.set_instance_transform(i, Transform3D(b, Vector3(fx, fy, fz - 32.0)))
		var g := rng.randf_range(0.84, 1.16)
		mm.set_instance_color(i, Color(g * rng.randf_range(0.92, 1.08), g, g * 0.94, 1.0))

	var forest_mmi := MultiMeshInstance3D.new()
	forest_mmi.name = "ImpostorForest320"
	forest_mmi.multimesh = mm
	forest_mmi.material_override = imp["material"]
	st.add_child(forest_mmi)


func _build_hillside_mesh(width: float, depth: float, rise: float, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
	var nx := 20
	var nz := 16
	for iz in range(nz):
		var vz0 := float(iz) / float(nz)
		var vz1 := float(iz + 1) / float(nz)
		var z0 := lerpf(-depth * 0.5, depth * 0.5, vz0)
		var z1 := lerpf(-depth * 0.5, depth * 0.5, vz1)
		for ix in range(nx):
			var ux0 := float(ix) / float(nx)
			var ux1 := float(ix + 1) / float(nx)
			var x0 := lerpf(-width * 0.5, width * 0.5, ux0)
			var x1 := lerpf(-width * 0.5, width * 0.5, ux1)
			var h00 := (1.0 - vz0) * rise + sin(x0 * 0.22) * 0.45 * (1.0 - vz0)
			var h10 := (1.0 - vz0) * rise + sin(x1 * 0.22) * 0.45 * (1.0 - vz0)
			var h11 := (1.0 - vz1) * rise + sin(x1 * 0.22) * 0.45 * (1.0 - vz1)
			var h01 := (1.0 - vz1) * rise + sin(x0 * 0.22) * 0.45 * (1.0 - vz1)
			var p00 := Vector3(x0, maxf(h00, 0.0), z0)
			var p10 := Vector3(x1, maxf(h10, 0.0), z0)
			var p11 := Vector3(x1, maxf(h11, 0.0), z1)
			var p01 := Vector3(x0, maxf(h01, 0.0), z1)
			var n := (p01 - p00).cross(p10 - p00).normalized()
			if n.y < 0.0:
				n = -n
			KProtoArch._emit_cw_quad(st, p00, p10, p11, p01, n, n, n, n,
				Vector2(ux0 * 12.0, vz0 * 12.0), Vector2(ux1 * 12.0, vz0 * 12.0),
				Vector2(ux1 * 12.0, vz1 * 12.0), Vector2(ux0 * 12.0, vz1 * 12.0), Color.WHITE)
	st.generate_tangents()
	return st.commit()


# ======================================================================================================================
# STATION 5: FAUNA (Godot 4.7 `TwoBoneIK3D` + `SpringBone` Slope Rig, 160-Horse VAT MultiMesh & 256-Bird GPU Boids)
# ======================================================================================================================

func _ramp_height_world(wx: float, wz: float) -> float:
	# Dual side-profile 22° stepped stone ramps (`tan 22° = 0.404`) at z = 1.9 so both horses stand in crisp side profile:
	#   Left wedge:  lx in [-5.3 .. -0.9] rises left-to-right from 0.0 m -> 1.62 m
	#   Right wedge: lx in [+0.9 .. +5.3] rises left-to-right from 0.0 m -> 1.62 m
	var lx := wx - 160.0
	var lz := wz - 1.9
	if absf(lz) > 1.75:
		return 0.0
	var run_up := -1.0
	if lx >= -5.3 and lx <= -0.9:
		run_up = clampf((lx - (-5.1)) / 4.0, 0.0, 1.0)
	elif lx >= 0.9 and lx <= 5.3:
		run_up = clampf((lx - 1.1) / 4.0, 0.0, 1.0)
	if run_up < 0.0:
		return 0.0
	var base_slope := run_up * 1.62
	var ledge := 0.055 * sin(run_up * PI * 4.0)
	return maxf(base_slope + ledge, 0.0)


func _build_wedge_mesh(x_start: float, x_end: float, z_center: float, z_half: float, center: Vector3, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
	var nx := 20
	var nz := 10
	for iz in range(nz):
		var z0 := z_center + lerpf(-z_half, z_half, float(iz) / float(nz))
		var z1 := z_center + lerpf(-z_half, z_half, float(iz + 1) / float(nz))
		for ix in range(nx):
			var x0 := lerpf(x_start, x_end, float(ix) / float(nx))
			var x1 := lerpf(x_start, x_end, float(ix + 1) / float(nx))
			var p00 := Vector3(x0, _ramp_height_world(center.x + x0, center.z + z0), z0)
			var p10 := Vector3(x1, _ramp_height_world(center.x + x1, center.z + z0), z0)
			var p11 := Vector3(x1, _ramp_height_world(center.x + x1, center.z + z1), z1)
			var p01 := Vector3(x0, _ramp_height_world(center.x + x0, center.z + z1), z1)
			var n := (p01 - p00).cross(p10 - p00).normalized()
			if n.y < 0.0:
				n = -n
			KProtoArch._emit_cw_quad(st, p00, p10, p11, p01, n, n, n, n,
				Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1), Color.WHITE)
			# Front & back vertical stone cheek walls so the side-profile wedge reads like solid cut masonry!
			if iz == nz - 1 and (p01.y > 0.01 or p11.y > 0.01):
				var nf := Vector3(0.0, 0.0, 1.0)
				KProtoArch._emit_cw_quad(st, Vector3(x0, 0.0, z1), Vector3(x1, 0.0, z1), p11, p01, nf, nf, nf, nf,
					Vector2(x0, 0.0), Vector2(x1, 0.0), Vector2(x1, p11.y), Vector2(x0, p01.y), Color.WHITE)
			if iz == 0 and (p00.y > 0.01 or p10.y > 0.01):
				var nb := Vector3(0.0, 0.0, -1.0)
				KProtoArch._emit_cw_quad(st, Vector3(x1, 0.0, z0), Vector3(x0, 0.0, z0), p00, p10, nb, nb, nb, nb,
					Vector2(x1, 0.0), Vector2(x0, 0.0), Vector2(x0, p00.y), Vector2(x1, p10.y), Color.WHITE)
	# Right-end vertical retaining wall at x_end
	var he := _ramp_height_world(center.x + x_end - 0.05, center.z + z_center)
	var nr := Vector3(1.0, 0.0, 0.0)
	var zf := z_center + z_half
	var zb := z_center - z_half
	KProtoArch._emit_cw_quad(st, Vector3(x_end, 0.0, zf), Vector3(x_end, 0.0, zb), Vector3(x_end, he, zb), Vector3(x_end, he, zf),
		nr, nr, nr, nr, Vector2(0.0, 0.0), Vector2(z_half * 2.0, 0.0), Vector2(z_half * 2.0, he), Vector2(0.0, he), Color.WHITE)
	st.generate_tangents()
	return st.commit()


func _build_station_5_fauna(center: Vector3) -> void:
	var st := Node3D.new()
	st.name = "Station5_Fauna"
	st.position = center
	add_child(st)

	# 1. Build twin side-profile 22° stepped stone wedges matching `_ramp_height_world`
	var rock_mat: Material = (sw_mats.get("mats") as Dictionary).get("rubble")
	var ramp_l := MeshInstance3D.new()
	ramp_l.name = "SteppedRockWedgeLeft"
	ramp_l.mesh = _build_wedge_mesh(-5.1, -1.0, 1.9, 1.5, center, rock_mat)
	st.add_child(ramp_l)

	var ramp_r := MeshInstance3D.new()
	ramp_r.name = "SteppedRockWedgeRight"
	ramp_r.mesh = _build_wedge_mesh(1.1, 5.2, 1.9, 1.5, center, rock_mat)
	st.add_child(ramp_r)

	var horse_sp := KProtoFauna.decode_species_json(repo_root + "/kits/fauna/models/horse.json", 1.18)
	var bird_sp := KProtoFauna.decode_species_json(repo_root + "/kits/fauna/models/goldbird.json", 0.85)

	if not horse_sp.is_empty():
		# --- FOREGROUND LEFT WEDGE: BASELINE RIGGED HORSE IN SIDE PROFILE ON 22° SLOPE (No Slope IK -> Hind hooves float, forelegs clip!) ---
		beast_baseline = KProtoFauna.instantiate_beast(horse_sp, "")
		var rb: Node3D = beast_baseline["root"]
		rb.name = "HorseBaselineNoIK"
		st.add_child(rb)
		var base_pos := center + Vector3(-3.1, 0.0, 1.9)
		base_pos.y = _ramp_height_world(base_pos.x, base_pos.z)
		rb.global_position = base_pos
		rb.rotation.y = PI * 0.5 # side profile facing uphill (+X)

		# --- FOREGROUND RIGHT WEDGE: PROTOTYPE HORSE WITH GODOT 4.7 `4x TwoBoneIK3D` + `SpringBoneSimulator3D` + `LookAtModifier3D` ---
		beast_ik47 = KProtoFauna.instantiate_beast(horse_sp, "")
		var rp: Node3D = beast_ik47["root"]
		rp.name = "HorseGodot47IK"
		st.add_child(rp)
		var proto_pos := center + Vector3(3.1, 0.0, 1.9)
		KProtoFauna.attach_godot47_slope_ik(
			beast_ik47,
			proto_pos,
			PI * 0.5,
			_ramp_height_world,
			center + Vector3(5.2, 2.8, 7.5)
		)

		# --- MIDGROUND: 160 ANIMATED VAT HORSES IN 1 MULTIMESH DRAW CALL ---
		var vat_data := KProtoFauna.bake_species_vat(horse_sp, [["walk", 16], ["graze", 16]], 1024)
		vat_material = vat_data["material"]
		KProtoFauna.build_vat_herd(
			st,
			vat_data,
			Vector3(0.0, 0.0, -14.5),
			Vector2(18.0, 10.5),
			160,
			func(_x: float, _z: float) -> float: return 0.0,
			77
		)
		metrics["vat_herd_count"] = 160
		metrics["vat_frames"] = int(vat_data["total_frames"])

	# --- OVERHEAD SKY: 256 COMPUTE-SHADER BOIDS (`goldbird.json` + `#version 450` RenderingDevice GLSL) ---
	if not bird_sp.is_empty():
		boids_flock = KProtoFauna.GpuBoidsFlock.new()
		boids_flock.name = "GpuComputeBoids256"
		st.add_child(boids_flock)
		# Local coordinates inside Station5_Fauna (`st.position = center`): directly overhead in camera frustum!
		boids_flock.setup(bird_sp, 256, Vector3(0.0, 6.2, -11.5), 9.5, 1.45)
		metrics["boids_count"] = boids_flock.count
		metrics["boids_gpu_compute"] = boids_flock.using_gpu_compute


# ======================================================================================================================
# SIMULATION TICK, HUD & SCREENSHOT BATCH AUTOMATION
# ======================================================================================================================

func _process(delta: float) -> void:
	var dt := clampf(delta, 0.005, 0.05)
	_step_simulations(dt)
	_handle_fly_keys(dt)
	_update_foot_metrics()
	_update_hud_text()
	_tick_screenshots()


func _step_simulations(dt: float) -> void:
	_sim_t += dt
	RenderingServer.global_shader_parameter_set("atm_time", _sim_t)

	# Patrol horse carving bold foreground trampling wake across Station 3's screen-right (-X) meadow
	if trample_field != null and trample_horse != null:
		var prev_xz := Vector2(trample_horse.global_position.x, trample_horse.global_position.z)
		trample_angle += dt * 0.72
		var rx := 2.25 * cos(trample_angle)
		var rz := -1.55 + 1.45 * sin(trample_angle)
		var new_w := Vector3(-5.6 + rx, 0.0, rz)
		var d_xz := Vector2(new_w.x, new_w.z) - prev_xz
		trample_horse.global_position = new_w
		if d_xz.length_squared() > 1e-6:
			trample_horse.rotation.y = atan2(d_xz.x, d_xz.y)
		trample_field.stamp_agent(Vector2(new_w.x, new_w.z), d_xz, 1.25, 1.0)
		trample_field.step_and_upload(dt)
		metrics["flora_trample_max"] = trample_field.max_depression()

	if vat_material != null:
		vat_material.set_shader_parameter("sim_time", _sim_t)

	if boids_flock != null:
		boids_flock.step_flock(dt)
		metrics["boids_gpu_compute"] = boids_flock.using_gpu_compute


func _update_foot_metrics() -> void:
	if not beast_baseline.is_empty():
		metrics["fauna_baseline_foot_err_m"] = KProtoFauna.measure_foot_ground_error(beast_baseline, _ramp_height_world)
	if not beast_ik47.is_empty():
		metrics["fauna_ik47_foot_err_m"] = KProtoFauna.measure_foot_ground_error(beast_ik47, _ramp_height_world)


func apply_station(st_id: String) -> void:
	if not STATIONS.has(st_id):
		return
	current_station = st_id
	var rec: Dictionary = STATIONS[st_id]
	_set_hour(float(rec["hour"]))
	cam.global_position = rec["cam"]
	cam.look_at(rec["look"], Vector3.UP)
	var e := cam.global_rotation
	_pitch = e.x
	_yaw = e.y
	_update_hud_text()


func _setup_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.name = "ProtoLabHUD"
	add_child(hud_layer)

	var banner := PanelContainer.new()
	banner.position = Vector2(14, 12)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.07, 0.09, 0.82)
	sb.border_color = Color(0.76, 0.62, 0.36, 0.75)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	banner.add_theme_stylebox_override("panel", sb)
	hud_layer.add_child(banner)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 3)
	banner.add_child(vbox)

	title_lbl = Label.new()
	title_lbl.add_theme_font_size_override("font_size", 17)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.62))
	vbox.add_child(title_lbl)

	sub_lbl = Label.new()
	sub_lbl.add_theme_font_size_override("font_size", 13)
	sub_lbl.add_theme_color_override("font_color", Color(0.86, 0.89, 0.94))
	vbox.add_child(sub_lbl)

	stats_lbl = Label.new()
	stats_lbl.add_theme_font_size_override("font_size", 12)
	stats_lbl.add_theme_color_override("font_color", Color(0.66, 0.86, 0.72))
	vbox.add_child(stats_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.position = Vector2(14, 108)
	btn_row.add_theme_constant_override("separation", 6)
	hud_layer.add_child(btn_row)

	for i in range(STATION_KEYS.size()):
		var k: String = STATION_KEYS[i]
		var b := Button.new()
		b.text = "[%d] %s" % [i + 1, k.capitalize()]
		b.pressed.connect(func(): apply_station(k))
		btn_row.add_child(b)

	var bg := Button.new()
	bg.text = "<< Gallery (F2)"
	bg.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	bg.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	bg.position = Vector2(-14, 12)
	bg.pressed.connect(func():
		if ClassDB.class_exists("KratorGalleryNav"):
			KratorGalleryNav.return_to_gallery(get_tree())
	)
	hud_layer.add_child(bg)


func _update_hud_text() -> void:
	if title_lbl == null:
		return
	var rec: Dictionary = STATIONS.get(current_station, STATIONS["arch"])
	title_lbl.text = String(rec["title"])
	sub_lbl.text = String(rec["sub"])
	stats_lbl.text = "Hour %.2f  |  L/T Roofs: %d+%d faces (%d+%d valleys)  |  AreaLight3D: %d vs Omni: %d  |  Impostor: %d views (%.0f ms) + %d forest  |  Slope Hoof Err: %.3f m (Base) -> %.3f m (4.7 IK)  |  VAT: %d horses  |  Boids: %d (%s)" % [
		hour,
		int(metrics["arch_l_faces"]), int(metrics["arch_t_faces"]),
		int(metrics["arch_l_valleys"]), int(metrics["arch_t_valleys"]),
		int(metrics["lighting_area_count"]), int(metrics["lighting_omni_count"]),
		int(metrics["impostor_views"]), float(metrics["impostor_bake_ms"]), int(metrics["impostor_forest_count"]),
		float(metrics["fauna_baseline_foot_err_m"]), float(metrics["fauna_ik47_foot_err_m"]),
		int(metrics["vat_herd_count"]),
		int(metrics["boids_count"]), "GPU SPIR-V Compute" if bool(metrics["boids_gpu_compute"]) else "CPU Twin",
	]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: int = event.keycode
		if kc >= KEY_1 and kc <= KEY_5:
			apply_station(STATION_KEYS[kc - KEY_1])
		elif kc == KEY_BRACKETLEFT or kc == KEY_H:
			_set_hour(hour - 0.35)
		elif kc == KEY_BRACKETRIGHT or kc == KEY_J:
			_set_hour(hour + 0.35)
		elif kc == KEY_F1 and hud_layer != null:
			hud_layer.visible = not hud_layer.visible
		elif kc == KEY_F2 and ClassDB.class_exists("KratorGalleryNav"):
			KratorGalleryNav.return_to_gallery(get_tree())
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		_dragging = event.pressed
	elif event is InputEventMouseMotion and _dragging:
		_yaw -= event.relative.x * 0.003
		_pitch = clampf(_pitch - event.relative.y * 0.003, -1.45, 1.45)
		cam.global_rotation = Vector3(_pitch, _yaw, 0.0)


func _handle_fly_keys(dt: float) -> void:
	var dir := Vector3.ZERO
	var b := cam.global_transform.basis
	if Input.is_key_pressed(KEY_W): dir -= b.z
	if Input.is_key_pressed(KEY_S): dir += b.z
	if Input.is_key_pressed(KEY_A): dir -= b.x
	if Input.is_key_pressed(KEY_D): dir += b.x
	if Input.is_key_pressed(KEY_E): dir += Vector3.UP
	if Input.is_key_pressed(KEY_Q): dir -= Vector3.UP
	if dir.length_squared() > 1e-4:
		var spd := 24.0 if Input.is_key_pressed(KEY_SHIFT) else 8.5
		cam.global_position += dir.normalized() * (spd * dt)


func _start_batch_job(job: Dictionary) -> void:
	if job.has("station") and STATIONS.has(String(job["station"])):
		apply_station(String(job["station"]))
	if job.has("hour"):
		_set_hour(float(job["hour"]))
	if job.has("cam") and job["cam"] is Array and (job["cam"] as Array).size() >= 3:
		var ca: Array = job["cam"]
		cam.global_position = Vector3(float(ca[0]), float(ca[1]), float(ca[2]))
	if job.has("look") and job["look"] is Array and (job["look"] as Array).size() >= 3:
		var la: Array = job["look"]
		cam.look_at(Vector3(float(la[0]), float(la[1]), float(la[2])), Vector3.UP)
	if hud_layer != null:
		hud_layer.visible = not (bool(job.get("hide_ui", _hide_hud_on_shot)))
	_wait_frames = maxi(int(job.get("warmup_frames", 6)), 2)


func _tick_screenshots() -> void:
	if _wait_frames <= 0:
		return
	_wait_frames -= 1
	if _wait_frames > 0:
		return

	if not _batch_jobs.is_empty() and _batch_idx >= 0 and _batch_idx < _batch_jobs.size():
		var job: Dictionary = _batch_jobs[_batch_idx]
		var out_p := String(job.get("out", ""))
		if out_p != "":
			_save_viewport_png(out_p)
		_batch_idx += 1
		if _batch_idx < _batch_jobs.size():
			_start_batch_job(_batch_jobs[_batch_idx])
		else:
			get_tree().quit()
	elif _shot_single != "":
		if hud_layer != null and _hide_hud_on_shot:
			hud_layer.visible = false
		_save_viewport_png(_shot_single)
		get_tree().quit()


func _save_viewport_png(path: String) -> void:
	var dir := path.get_base_dir()
	if dir != "":
		DirAccess.make_dir_recursive_absolute(dir)
	var img := get_viewport().get_texture().get_image()
	if img != null and not img.is_empty():
		img.save_png(path)
		print("ProtoLab saved shot: %s (%dx%d)" % [path, img.get_width(), img.get_height()])
