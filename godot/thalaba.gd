extends "res://xanadu/xa_scene_base.gd"
## Thalaba (`res://thalaba.tscn`, `shvo49k0y2`, `xan.thalaba`, pop. ~2,400).
## Standalone Godot-native host running `XaThalabaTown` (`res://xanadu/xa_thalaba_town.gd`) on Thalaba's
## drawn open-world terrain cutout (`res://data/thalaba/town-ground.{json,bin}`), complete with:
##   - Central Market Square framed by The Rare Devisers' House (`tb_devisers`), Temple of the Decree,
##     Spring-Fed Public Bathhouse, Two Horns' Factor House & Store, Market Inns, and 24 Stalls;
##   - Sipringz & Siteps Waterworks (7 Stone-Rimmed Springs, Stepped Stone Baoli Tank, Gravity Leat,
##     Axial Spring Rill Garden, and 3 Chahar-Bagh Orchards);
##   - North Expedition Road across the Solt Sitrim (`xd.river.2`) Stone Bridge to the Road Warden's
##     Watchhouse (`tb_watchhouse`), plus 3 Downwind Calcarone Sulfur Kilns (`tb_calcarone`);
##   - West Caravan Muster Yard (`xa_muster`), East Terrace Granaries, 3 Paved Circular Threshing Floors,
##     and The Dalab Mission Compound (`5` `dalab.glb` buildings).

const XaThalabaTown := preload("res://xanadu/xa_thalaba_town.gd")
const XsLakeFlora := preload("res://xsphere/xs_lake_flora.gd")
const DalabBioHubOpen := preload("res://thalaba_dalab/td_open_mount.gd")

var thalaba_town: RefCounted = null
var biohub: Node3D = null
var flora: Node3D = null


func _ready() -> void:
	_parse_base_cli()
	_setup_sky_and_roots(Vector2(840.0, 1463.0), 1.35, 10.2, 340.0)
	_setup_player_and_camera()

	thalaba_town = XaThalabaTown.new()
	if not thalaba_town.load_data():
		push_error("thalaba: failed to load res://data/thalaba/town-{laid.json,ground.json,ground.bin}")
		return

	build_heightfield_terrain(601, 4.0, Callable(thalaba_town, "height_at"), "xanadu", -99999.0, {
		"verdure": 0.72,
		"desert_variety": 0.16,
		"slope_soft": 3.4,
		"ground_tint": Vector3(0.86, 0.93, 0.76),
		"wet_color": Vector3(0.09, 0.22, 0.07),
		"wet_mix": 0.55,
	})

	_build_solt_sitrim_stream()

	XaThalabaTown.warm_materials()
	var st: Dictionary = thalaba_town.build(town_root, null, Callable(self, "height_at"))
	XaThalabaTown.add_lamp_lights(town_root, thalaba_town.laid, Callable(self, "height_at"), 24)
	biohub = DalabBioHubOpen.new()
	biohub.name = "DalabBioHub"
	var hub_pos := Vector3(412.0, float(thalaba_town._datum_m) + 9.0, 96.0)
	biohub.position = hub_pos
	town_root.add_child(biohub)
	biohub.call("build_all", null, Callable(self, "height_at"), hub_pos)
	for k: String in st.keys():
		stats[k] = st[k]

	_build_flora()
	_build_crowd()

	var pois := [
		{"label": "Central Market Square & Rare Devisers' House (walk)", "walk": true, "walk_pos": Vector3(12.0, height_at(12.0, 126.0) + 0.5, 126.0), "yaw_deg": 0.0},
		{"label": "Sipringz Stepped Stone Baoli Tank & Leat (walk)", "walk": true, "walk_pos": Vector3(-54.0, height_at(-54.0, -28.0) + 0.5, -28.0), "yaw_deg": 0.0},
		{"label": "The Dalab Mission & Threshing Floors (walk)", "walk": true, "walk_pos": Vector3(380.0, height_at(380.0, 96.0) + 0.5, 96.0), "yaw_deg": 90.0},
		{"label": "Caravan Muster Yard — West Pher Road (walk)", "walk": true, "walk_pos": Vector3(-224.0, height_at(-224.0, 102.0) + 0.5, 102.0), "yaw_deg": 0.0},
		{"label": "Solt Sitrim Bridge & Warden's Watchhouse (walk)", "walk": true, "walk_pos": Vector3(-128.0, height_at(-128.0, -518.0) + 0.5, -518.0), "yaw_deg": 0.0},
		{"label": "Thalaba Bench & Riser Aerial Overview", "eye": Vector3(45.0, 145.0, 355.0), "target": Vector3(12.0, -52.0, -35.0)},
	]
	_setup_standard_hud(pois)
	_apply_cli_view_or_batch(Vector2(12.0, 126.0), 0.0)


func _build_solt_sitrim_stream() -> void:
	var rpts: Array = thalaba_town.laid.get("river_pts", [])
	if rpts.size() < 2:
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var v_acc := 0.0
	for i in range(1, rpts.size()):
		var a2: Array = rpts[i - 1]
		var b2: Array = rpts[i]
		var pa := Vector2(float(a2[0]), float(a2[1]))
		var pb := Vector2(float(b2[0]), float(b2[1]))
		var dir := pb - pa
		var seg_l := dir.length()
		if seg_l < 0.2:
			continue
		var nrm := Vector2(-dir.y, dir.x) / seg_l
		var sub := maxi(1, int(ceil(seg_l / 6.0)))
		for k in range(sub):
			var t0 := float(k) / float(sub)
			var t1 := float(k + 1) / float(sub)
			var q0 := pa.lerp(pb, t0)
			var q1 := pa.lerp(pb, t1)
			var y0 := height_at(q0.x, q0.y) + 0.20
			var y1 := height_at(q1.x, q1.y) + 0.20
			var hw := 4.8
			var l0 := Vector3(q0.x - nrm.x * hw, y0, q0.y - nrm.y * hw)
			var r0 := Vector3(q0.x + nrm.x * hw, y0, q0.y + nrm.y * hw)
			var l1 := Vector3(q1.x - nrm.x * hw, y1, q1.y - nrm.y * hw)
			var r1 := Vector3(q1.x + nrm.x * hw, y1, q1.y + nrm.y * hw)
			var dv := (seg_l / float(sub)) / 8.0
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(0.0, v_acc)); st.add_vertex(l0)
			st.set_uv(Vector2(1.0, v_acc)); st.add_vertex(r0)
			st.set_uv(Vector2(1.0, v_acc + dv)); st.add_vertex(r1)
			st.set_uv(Vector2(0.0, v_acc)); st.add_vertex(l0)
			st.set_uv(Vector2(1.0, v_acc + dv)); st.add_vertex(r1)
			st.set_uv(Vector2(0.0, v_acc + dv)); st.add_vertex(l1)
			v_acc += dv
	st.generate_tangents()
	var fmat := ShaderMaterial.new()
	fmat.shader = FLOW_SHADER
	fmat.set_shader_parameter("colour", Vector3(0.045, 0.125, 0.165))
	fmat.set_shader_parameter("foam_colour", Vector3(0.76, 0.84, 0.88))
	fmat.set_shader_parameter("flow_speed", 1.35)
	var mi := MeshInstance3D.new()
	mi.name = "SoltSitrimStream"
	mi.mesh = st.commit()
	mi.material_override = fmat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_root.add_child(mi)


func _build_flora() -> void:
	if OS.get_cmdline_user_args().has("--no-flora"):
		return
	flora = XsLakeFlora.new()
	flora.name = "ThalabaFlora"
	world_root.add_child(flora)
	var g: RefCounted = XsLakeFlora.LakeGround.new()
	g.set("host", self)
	g.set("level", -99999.0)
	if bool(flora.call("setup", self, g, cam)):
		flora.call("settle")
		flora.call("set_town", thalaba_town.laid)
		flora.call("settle")


func _build_crowd() -> void:
	var clip_chk := "res://data/characters/mpfb_female/clip-packs/bowl.glb"
	if not FileAccess.file_exists(clip_chk) or FileAccess.get_file_as_bytes(clip_chk).size() < 256:
		return
	var ways: Array = thalaba_town.laid.get("ways", [])
	if ways.is_empty():
		return
	var items: Array = []
	for i in range(16):
		var wy: Dictionary = ways[(i * 3) % ways.size()]
		var pts: Array = wy.get("pts", [])
		if pts.size() < 2:
			continue
		var i0 := (i * 3) % maxi(1, pts.size() - 1)
		var i1 := mini(pts.size() - 1, i0 + 6)
		var p0: Array = pts[i0]
		var p1: Array = pts[i1]
		var x0 := float(p0[0]); var z0 := float(p0[1])
		var x1 := float(p1[0]); var z1 := float(p1[1])
		items.append({
			"tier": ["town", "guild", "rich", "town"][i % 4],
			"home": Vector3(x0, height_at(x0, z0), z0),
			"work": Vector3(x1, height_at(x1, z1), z1),
		})
	spawn_xanadu_crowd(items, "TB")


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	step_crowd_safe(dt)


func _process(dt: float) -> void:
	if flora != null and _batch_wait > 0 and _batch_wait < 40:
		if int(flora.get("_task")) != -1 or not bool(flora.get("ready_once")):
			_batch_wait = 40
	var cen: Dictionary = thalaba_town.laid.get("census", {}) if thalaba_town != null else {}
	var extra := "Thalaba · Spring-Line Town of the Rare Devisers\nHouses: %d (%d citizens) · Springs: %d · Lamps: %d" % [
		int(cen.get("houses", 0)), int(cen.get("people", 0)),
		int(cen.get("springs", 0)), int(cen.get("lamps", 0)),
	]
	_tick_shots_and_cam(dt, "THALABA · Sipringz & Rare Devisers", extra)
