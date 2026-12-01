extends SceneTree
## Vulkan Forward+ Showcase Renderer for Eastern Highlands (Guari, Hill Talei) & Mantis Props, Stations, Fauna & Animations.

const HeroStationRig := preload("res://krator/hero_station_rig.gd")
const ItemCatalog := preload("res://krator/item_catalog.gd")

var out_dir: String = ""
var stage_root: Node3D
var cam: Camera3D
var _cur: Node3D = null
var _idx: int = 0
var _wait: int = 0

var SHOTS := [
	{"kind": "station", "id": "guari_blowpipe_furnace_station", "label": "01_guari_huayra_furnace"},
	{"kind": "station", "id": "guari_backstrap_loom_station", "label": "02_guari_backstrap_loom"},
	{"kind": "station", "id": "htalei_burdinola_forge_station", "label": "03_htalei_burdinola_forge"},
	{"kind": "station", "id": "htalei_txalaparta_station", "label": "04_htalei_txalaparta"},
	{"kind": "glb_node", "glb": "res://data/vehicles/catalog-props.glb", "node": "guari_sacred_offering_altar", "label": "05_guari_offering_altar"},
	{"kind": "glb_node", "glb": "res://data/vehicles/catalog-props.glb", "node": "htalei_sacred_oxhide_altar", "label": "06_htalei_oxhide_altar"},
	{"kind": "glb_node", "glb": "res://data/vehicles/catalog-props.glb", "node": "mantis_work_steelyard_weigh_beam", "label": "07_mantis_weigh_beam"},
	{"kind": "glb_node", "glb": "res://data/vehicles/catalog-props.glb", "node": "mantis_trade_lake_boat", "label": "08_mantis_lake_boat"},
	{"kind": "fauna", "node": "llama", "tack": "Slot_Tack_GuariPack", "clip": "walk", "label": "09_llama_guari_pack"},
	{"kind": "fauna", "node": "hill_pony", "tack": "Slot_Tack_HerderTent", "clip": "trot", "label": "10_pony_herder_tent"},
	{"kind": "fauna", "node": "condor", "tack": "", "clip": "soar_glide", "label": "11_highland_condor"},
	{"kind": "fauna", "node": "donkey", "tack": "Slot_Tack_QirbaFull", "clip": "walk", "label": "12_donkey_qirba_full"},
	{"kind": "anim", "clip": "guari_duel_guard", "hold": {"R": "guari_mace_club", "L": "guari_round_shield"}, "t": 0.4, "label": "13_anim_guari_duel_guard"},
	{"kind": "anim", "clip": "foot_plough_dig", "hold": {"R": "guari_foot_plough"}, "t": 0.9, "label": "14_anim_foot_plough_dig"},
	{"kind": "anim", "clip": "seer_lituus_sky", "hold": {"R": "htalei_seer_lituus", "L": "htalei_bronze_liver"}, "t": 1.1, "label": "15_anim_seer_lituus_sky"},
	{"kind": "anim", "clip": "tap_frankincense_bark", "hold": {"R": "mn_mingaf_scoring_knife", "L": "mn_resin_tapper_basket"}, "t": 0.8, "label": "16_anim_tap_frankincense"},
]

var _vloader: KratorVehiclesLoader = null
var _fauna_scene: Node3D = null


func _initialize() -> void:
	for raw in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := String(raw).strip_edges()
		if a.begins_with("--out-dir="):
			out_dir = a.trim_prefix("--out-dir=").strip_edges().trim_prefix("\"").trim_suffix("\"")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("user://ehighlands_shots")
	DirAccess.make_dir_recursive_absolute(out_dir)

	DisplayServer.window_set_size(Vector2i(640, 560))
	root.content_scale_size = Vector2i(640, 560)

	stage_root = Node3D.new()
	root.add_child(stage_root)

	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.18, 0.22, 0.32)
	psm.sky_horizon_color = Color(0.36, 0.32, 0.28)
	psm.ground_horizon_color = Color(0.18, 0.16, 0.14)
	psm.ground_bottom_color = Color(0.09, 0.08, 0.07)
	sky.sky_material = psm
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.13, 0.12, 0.11)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.95
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_agx_contrast = 1.12
	we.environment = env
	stage_root.add_child(we)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-36.0, 34.0, 0.0)
	key.light_color = Color(1.0, 0.96, 0.90)
	key.light_energy = 1.85
	key.shadow_enabled = true
	stage_root.add_child(key)

	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-20.0, -142.0, 0.0)
	rim.light_color = Color(0.76, 0.88, 1.0)
	rim.light_energy = 0.85
	stage_root.add_child(rim)

	var floor_mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(18.0, 18.0)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.19, 0.17, 0.15)
	fm.roughness = 0.92
	pm.material = fm
	floor_mi.mesh = pm
	stage_root.add_child(floor_mi)

	cam = Camera3D.new()
	cam.fov = 34.0
	cam.current = true
	stage_root.add_child(cam)


func _load_glb_scene(res_path: String) -> Node3D:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(res_path), st) != OK:
		return null
	return doc.generate_scene(st) as Node3D


func _frame_node(n: Node3D, yaw_deg: float = 32.0, pitch_deg: float = 18.0) -> void:
	var bmin := Vector3(1e9, 1e9, 1e9)
	var bmax := Vector3(-1e9, -1e9, -1e9)
	var any_m := false
	var stack: Array = [n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			if mi.visible and mi.mesh != null and not String(mi.name).to_lower().contains("collider"):
				var ab := mi.mesh.get_aabb()
				var xf := mi.global_transform
				for ix in 2:
					for iy in 2:
						for iz in 2:
							var p := xf * (ab.position + Vector3(ab.size.x * ix, ab.size.y * iy, ab.size.z * iz))
							bmin = bmin.min(p)
							bmax = bmax.max(p)
							any_m = true
		for ch in cur.get_children():
			stack.append(ch)
	if not any_m:
		bmin = Vector3(-0.8, 0.0, -0.8)
		bmax = Vector3(0.8, 1.8, 0.8)
	var ctr := (bmin + bmax) * 0.5
	var sz := (bmax - bmin)
	var rad := maxf(0.45, maxf(sz.y * 0.58, maxf(sz.x, sz.z) * 0.52))
	var dist := rad / tan(deg_to_rad(cam.fov * 0.5)) * 1.18
	var yr := deg_to_rad(yaw_deg)
	var pr := deg_to_rad(pitch_deg)
	var dir := Vector3(sin(yr) * cos(pr), sin(pr), cos(yr) * cos(pr))
	cam.look_at_from_position(ctr + dir * dist, ctr, Vector3.UP)


func _spawn_shot(s: Dictionary) -> void:
	if _cur != null and is_instance_valid(_cur):
		stage_root.remove_child(_cur)
		_cur.free()
	_cur = Node3D.new()
	stage_root.add_child(_cur)

	var kind := String(s["kind"])
	if kind == "station":
		var rig := HeroStationRig.make(String(s["id"]))
		_cur.add_child(rig)
		rig.trigger_interaction(null)
		rig.step_station(0.45)
		_frame_node(_cur, 34.0, 20.0)
	elif kind == "glb_node":
		if _vloader == null:
			_vloader = KratorVehiclesLoader.new()
		var want := String(s["node"])
		var P: Dictionary = _vloader.get_proto("catalog-props", want, 0)
		for s_v in (P.get("surfaces", []) as Array):
			var sd: Dictionary = s_v
			var am: ArrayMesh = sd.get("array_mesh", null)
			if am != null:
				var mi := MeshInstance3D.new()
				mi.mesh = am
				_cur.add_child(mi)
		_frame_node(_cur, 32.0, 20.0)
	elif kind == "fauna":
		if _fauna_scene == null:
			_fauna_scene = _load_glb_scene("res://data/vehicles/fauna_rigged.glb")
		if _fauna_scene != null:
			var fnode := _fauna_scene.get_node_or_null(String(s["node"]))
			if fnode is Node3D:
				var dupf := (fnode as Node3D).duplicate() as Node3D
				dupf.transform = Transform3D.IDENTITY
				_cur.add_child(dupf)
				var want_tack := String(s.get("tack", ""))
				for ch in dupf.find_children("Slot_Tack_*", "Node3D", true, false):
					(ch as Node3D).visible = (want_tack != "" and String(ch.name) == want_tack)
				var ap := _fauna_scene.find_child("AnimationPlayer", true, false) as AnimationPlayer
				if ap != null:
					# Duplicate full scene briefly if shared AnimationPlayer sits at root
					dupf.free()
					var full_dup := _fauna_scene.duplicate() as Node3D
					_cur.add_child(full_dup)
					for ch_top in full_dup.get_children():
						if ch_top is Node3D:
							(ch_top as Node3D).visible = (String(ch_top.name) == String(s["node"]))
							if (ch_top as Node3D).visible:
								(ch_top as Node3D).transform = Transform3D.IDENTITY
								for tk in ch_top.find_children("Slot_Tack_*", "Node3D", true, false):
									(tk as Node3D).visible = (want_tack != "" and String(tk.name) == want_tack)
					var ap2 := full_dup.find_child("AnimationPlayer", true, false) as AnimationPlayer
					if ap2 != null:
						var cname := String(s.get("clip", "idle"))
						for anim_nm in ap2.get_animation_list():
							if String(anim_nm) == cname or String(anim_nm).ends_with("_" + cname):
								ap2.play(anim_nm)
								ap2.seek(0.35, true)
								break
		_frame_node(_cur, 52.0, 16.0)
	elif kind == "anim":
		var fg := KratorSimCrowd.create_cached_figure("mpfb_male")
		fg.set_process(false)
		_cur.add_child(fg)
		var rec := KratorSimCrowd.build_cultural_record(42, fg.kit, "izani", "")
		fg.apply(rec)
		fg.hold(s.get("hold", {}) as Dictionary)
		fg.play(String(s["clip"]))
		var t_adv := float(s.get("t", 0.5))
		var steps := maxi(1, int(round(t_adv * 30.0)))
		for _i in steps:
			fg._process(1.0 / 30.0)
		_frame_node(_cur, 28.0, 14.0)


func _process(_dt: float) -> bool:
	if _idx >= SHOTS.size():
		_vloader = null
		if _fauna_scene != null:
			_fauna_scene.free()
		print("SHOWCASE_DONE count=", SHOTS.size())
		quit(0)
		return true
	if _wait == 0:
		_spawn_shot(SHOTS[_idx] as Dictionary)
	_wait += 1
	if _wait >= 4:
		var img := root.get_viewport().get_texture().get_image()
		var p := "%s/%s.png" % [out_dir, String((SHOTS[_idx] as Dictionary)["label"])]
		img.save_png(p)
		print("SHOT_OK ", p)
		_idx += 1
		_wait = 0
	return false
