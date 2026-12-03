extends RefCounted
## Embodied `KCharFigure` Citizens (`cflit_qbon` & `shore_kin`, `0` box NPCs!), `-85 m` Brucite-Grotto
## Free-Divers, Sacred `Clickporpoise` Pods (`aggression = 0`), and `Trench-Ray` Gliders for Deep-Ward.
## - Dynamically loads `res://data/vehicles/fleetborn_pelagic_fauna_rigged.glb` (`tmpl.duplicate()` per
##   pitfalls.md §19 OOM rule) when present on disk, with articulated PBR-textured multi-segment rigs
##   (`rough = 0.04` 3D glossy gaze eyes, acoustic melon forehead, animated cetacean flukes) when absent.
## - Drives the `260 Hz` Ghost-Tsunami Dive Reflex: sacred `clickporpoise` pods dive into the `-85 m`
##   escape trench immediately upon hearing the `260 Hz` alarm!

const CHAR_DIR: String = "res://data/characters"
const KCharNativeKits := preload("res://krator/character/kchar_native_kits.gd")

var mat_lib: RefCounted = null
var zones: RefCounted = null

var _peoples_map: Dictionary = {}
var _fauna_templates: Node3D = null
var _porpoise_tmpl: Node3D = null
var _ray_tmpl: Node3D = null

var citizens: Array[Dictionary] = []
var free_divers: Array[Dictionary] = []
var porpoises: Array[Dictionary] = []
var trench_rays: Array[Dictionary] = []

var box_npcs_visible: int = 0

var stats: Dictionary = {
	"kchar_citizens": 0,
	"free_divers": 0,
	"clickporpoises": 0,
	"trench_rays": 0,
	"box_npcs_vis": 0,
}


func build_all(people_root: Node3D, p_mats: RefCounted, p_zones: RefCounted, enable_crowd: bool = true) -> void:
	mat_lib = p_mats
	zones = p_zones
	box_npcs_visible = 0

	_fauna_templates = Node3D.new()
	_fauna_templates.name = "_PelagicFaunaTemplates"
	_fauna_templates.visible = false
	people_root.add_child(_fauna_templates)
	_load_pelagic_fauna_templates()

	if enable_crowd and _has_character_pieces():
		_load_peoples()
		_spawn_surface_citizens(people_root)
		_spawn_trench_free_divers(people_root)

	_spawn_clickporpoise_pods(people_root)
	_spawn_trench_rays(people_root)

	stats["box_npcs_vis"] = box_npcs_visible


static func _has_character_pieces() -> bool:
	return (
		(FileAccess.file_exists(CHAR_DIR + "/pieces/mpfb_male/base.glb") or ResourceLoader.exists(CHAR_DIR + "/pieces/mpfb_male/base.glb"))
		and not KratorGalleryNav.is_lfs_pointer(CHAR_DIR + "/pieces/mpfb_male/base.glb")
	)


func _load_peoples() -> void:
	_peoples_map.clear()
	var ppath: String = CHAR_DIR + "/peoples.json"
	if FileAccess.file_exists(ppath):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(ppath))
		if parsed is Dictionary:
			var arr: Array = (parsed as Dictionary).get("peoples", []) as Array
			for pv: Variant in arr:
				if pv is Dictionary:
					var pd: Dictionary = pv as Dictionary
					if pd.has("id"):
						_peoples_map[str(pd["id"])] = pd
	KCharNativeKits.merge_peoples_map(CHAR_DIR, _peoples_map)


func _make_kchar_actor(seed_i: int, people_id: String, clip_name: String) -> KCharFigure:
	var body_id: String = "mpfb_female" if (seed_i % 2 == 1) else "mpfb_male"
	var fig: KCharFigure = KCharFigure.new()
	fig.crowd_lite = true
	fig.load_body(CHAR_DIR, body_id)

	var p_dict: Dictionary = _peoples_map.get(people_id, {}) as Dictionary
	if p_dict.is_empty() and _peoples_map.has("ring_sea_mariners"):
		p_dict = _peoples_map["ring_sea_mariners"] as Dictionary

	var rec: Dictionary = KChar.stranger(seed_i, fig.kit, p_dict)
	fig.apply(rec)

	var use_clip: String = clip_name
	if fig.player != null and not fig.player.has_animation(use_clip):
		use_clip = "idle"
	fig.play(use_clip)
	fig.step_crowd_lod(0.12 + float(seed_i % 7) * 0.05, false)
	return fig


func _spawn_surface_citizens(people_root: Node3D) -> void:
	citizens.clear()
	var posts: Array = zones.get("citizen_posts") as Array
	for i: int in range(posts.size()):
		var post: Dictionary = posts[i] as Dictionary
		var people_id: String = str(post.get("people", "cflit_qbon"))
		var clip_n: String = str(post.get("clip", "idle"))
		var holder: Node3D = Node3D.new()
		holder.name = "Citizen_%02d_%s" % [i, people_id]
		people_root.add_child(holder)

		var fig: KCharFigure = _make_kchar_actor(7400 + i * 37, people_id, clip_n)
		holder.add_child(fig)

		var base_pos: Vector3 = post["pos"] as Vector3
		var yaw_v: float = float(post.get("yaw", 0.0))
		holder.rotation.y = yaw_v

		citizens.append({
			"node": holder,
			"fig": fig,
			"base_pos": base_pos,
			"floating": bool(post.get("floating", false)),
			"d1_local": bool(post.get("d1_local", false)),
			"role": str(post.get("role", "Citizen")),
			"people": people_id,
			"phase": float(i) * 0.43,
		})
		stats["kchar_citizens"] = int(stats["kchar_citizens"]) + 1


func _spawn_trench_free_divers(people_root: Node3D) -> void:
	free_divers.clear()
	var diver_centers: Array[Vector3] = [
		Vector3(163.0, -49.5, 11.0),
		Vector3(167.5, -53.5, 16.5),
		Vector3(154.0, -46.0, 20.0),
	]
	for di: int in range(diver_centers.size()):
		var cpos: Vector3 = diver_centers[di]
		var holder: Node3D = Node3D.new()
		holder.name = "TrenchFreeDiver_%d" % di
		people_root.add_child(holder)

		var fig: KCharFigure = _make_kchar_actor(8800 + di * 53, "cflit_qbon", "walk")
		# Pitch figure into horizontal breaststroke free-dive trim!
		fig.rotation.x = PI * 0.44
		holder.add_child(fig)

		# Glowing `frost-coral` paktong cage lantern held at diver's hip/hand!
		var lant: MeshInstance3D = MeshInstance3D.new()
		var cm: CylinderMesh = CylinderMesh.new()
		cm.bottom_radius = 0.12
		cm.top_radius = 0.10
		cm.height = 0.28
		cm.radial_segments = 8
		lant.mesh = cm
		lant.material_override = mat_lib.call("get_mat", "frost_coral") as Material
		lant.position = Vector3(0.32, 0.85, 0.55)
		holder.add_child(lant)

		holder.position = cpos
		free_divers.append({
			"node": holder,
			"fig": fig,
			"center": cpos,
			"radius": 4.2 + float(di) * 1.4,
			"phase": float(di) * 2.1,
		})
		stats["free_divers"] = int(stats["free_divers"]) + 1
		stats["kchar_citizens"] = int(stats["kchar_citizens"]) + 1


func _load_pelagic_fauna_templates() -> void:
	var glb_path: String = "res://data/vehicles/fleetborn_pelagic_fauna_rigged.glb"
	if FileAccess.file_exists(glb_path) and not KratorGalleryNav.is_lfs_pointer(glb_path):
		var doc: GLTFDocument = GLTFDocument.new()
		var state: GLTFState = GLTFState.new()
		if doc.append_from_file(ProjectSettings.globalize_path(glb_path), state) == OK:
			var sc: Node = doc.generate_scene(state)
			if sc is Node3D:
				zones.call("_sanitize_tree_materials", sc)
				_fauna_templates.add_child(sc)
				var p_cand: Node = sc.find_child("fb_click_porpoise", true, false)
				if p_cand is Node3D:
					_porpoise_tmpl = p_cand as Node3D
				var r_cand: Node = sc.find_child("fb_drownlands_trench_ray", true, false)
				if r_cand is Node3D:
					_ray_tmpl = r_cand as Node3D


func _make_clickporpoise_instance(idx: int) -> Dictionary:
	var root_n: Node3D = Node3D.new()
	root_n.name = "SacredClickPorpoise_%02d" % idx
	root_n.set_meta("aggression", 0)
	root_n.set_meta("species", "fb_click_porpoise")

	var tail_piv: Node3D = null
	if _porpoise_tmpl != null:
		var dup: Node3D = _porpoise_tmpl.duplicate() as Node3D
		dup.position = Vector3.ZERO
		dup.rotation = Vector3.ZERO
		dup.visible = true
		root_n.add_child(dup)
	else:
		# Procedural 2.4 m Sacred Sounder-Hound Dolphin (`fb_click_porpoise`, `aggression = 0`, `rough = 0.04` 3D eyes!)
		var body_mat: Material = mat_lib.call("get_mat", "porpoise_dorsal") as Material
		var belly_mat: Material = mat_lib.call("get_mat", "porpoise_ventral") as Material
		var eye_mat: Material = mat_lib.call("get_mat", "fauna_gloss_eye") as Material

		# Torpedo torso (`+Z` forward)
		var torso: CapsuleMesh = CapsuleMesh.new()
		torso.radius = 0.31
		torso.height = 1.68
		torso.radial_segments = 14
		torso.rings = 6
		var m_torso: MeshInstance3D = MeshInstance3D.new()
		m_torso.mesh = torso
		m_torso.material_override = body_mat
		m_torso.rotation.x = PI * 0.5
		root_n.add_child(m_torso)

		# Pale countershaded belly
		var belly: CapsuleMesh = CapsuleMesh.new()
		belly.radius = 0.25
		belly.height = 1.42
		var m_belly: MeshInstance3D = MeshInstance3D.new()
		m_belly.mesh = belly
		m_belly.material_override = belly_mat
		m_belly.position = Vector3(0.0, -0.09, 0.04)
		m_belly.rotation.x = PI * 0.5
		root_n.add_child(m_belly)

		# Bulbous echolocating acoustic melon forehead + short beak rostrum
		var melon: SphereMesh = SphereMesh.new()
		melon.radius = 0.27
		melon.height = 0.52
		var m_melon: MeshInstance3D = MeshInstance3D.new()
		m_melon.mesh = melon
		m_melon.material_override = body_mat
		m_melon.position = Vector3(0.0, 0.05, 0.72)
		root_n.add_child(m_melon)

		var beak: CylinderMesh = CylinderMesh.new()
		beak.bottom_radius = 0.12
		beak.top_radius = 0.05
		beak.height = 0.34
		var m_beak: MeshInstance3D = MeshInstance3D.new()
		m_beak.mesh = beak
		m_beak.material_override = body_mat
		m_beak.position = Vector3(0.0, -0.04, 0.98)
		m_beak.rotation.x = PI * 0.5
		root_n.add_child(m_beak)

		# Glossy `rough = 0.04` 3D gaze eyes (`pitfalls.md` / `fleet_born_and_deep_ward_scope.md` §5!)
		for sx: float in [-1.0, 1.0]:
			var eye_s: SphereMesh = SphereMesh.new()
			eye_s.radius = 0.038
			eye_s.height = 0.076
			var m_eye: MeshInstance3D = MeshInstance3D.new()
			m_eye.mesh = eye_s
			m_eye.material_override = eye_mat
			m_eye.position = Vector3(sx * 0.225, 0.02, 0.68)
			root_n.add_child(m_eye)

			# Swept pectoral flipper
			var flip_b: BoxMesh = BoxMesh.new()
			flip_b.size = Vector3(0.46, 0.045, 0.22)
			var m_flip: MeshInstance3D = MeshInstance3D.new()
			m_flip.mesh = flip_b
			m_flip.material_override = body_mat
			m_flip.position = Vector3(sx * 0.38, -0.14, 0.26)
			m_flip.rotation = Vector3(0.0, -sx * 0.32, -sx * 0.36)
			root_n.add_child(m_flip)

		# Falcate dorsal fin
		var dors_b: BoxMesh = BoxMesh.new()
		dors_b.size = Vector3(0.055, 0.38, 0.34)
		var m_dors: MeshInstance3D = MeshInstance3D.new()
		m_dors.mesh = dors_b
		m_dors.material_override = body_mat
		m_dors.position = Vector3(0.0, 0.36, -0.08)
		m_dors.rotation.x = -0.35
		root_n.add_child(m_dors)

		# Articulated peduncle tail-stock + horizontal cetacean flukes!
		tail_piv = Node3D.new()
		tail_piv.name = "Pivot_TailFlukes"
		tail_piv.position = Vector3(0.0, 0.0, -0.74)
		root_n.add_child(tail_piv)

		var ped: CylinderMesh = CylinderMesh.new()
		ped.bottom_radius = 0.08
		ped.top_radius = 0.19
		ped.height = 0.56
		var m_ped: MeshInstance3D = MeshInstance3D.new()
		m_ped.mesh = ped
		m_ped.material_override = body_mat
		m_ped.position = Vector3(0.0, 0.0, -0.26)
		m_ped.rotation.x = PI * 0.5
		tail_piv.add_child(m_ped)

		var fluke_b: BoxMesh = BoxMesh.new()
		fluke_b.size = Vector3(0.68, 0.04, 0.26)
		var m_fluke: MeshInstance3D = MeshInstance3D.new()
		m_fluke.mesh = fluke_b
		m_fluke.material_override = body_mat
		m_fluke.position = Vector3(0.0, 0.0, -0.56)
		tail_piv.add_child(m_fluke)

	return {"node": root_n, "tail": tail_piv, "aggression": 0}


func _spawn_clickporpoise_pods(people_root: Node3D) -> void:
	porpoises.clear()
	# 6 Moon-Pool surfacing porpoises (`moonpool_idx = 0..5`) + 2 Deep-Trench patrol porpoises (`moonpool_idx = -1`)!
	for pi: int in range(8):
		var inst: Dictionary = _make_clickporpoise_instance(pi)
		var nd: Node3D = inst["node"] as Node3D
		people_root.add_child(nd)

		var mp_idx: int = pi if pi < 6 else -1
		var home_c: Vector3 = Vector3(168.0, -44.0, 14.0 + float(pi - 6) * 18.0)
		var dive_target: Vector3 = Vector3(176.0 + float(pi % 3) * 8.0, -58.0 - float(pi % 4) * 3.5, -8.0 + float(pi) * 7.5)
		nd.position = home_c if mp_idx < 0 else Vector3(-38.0, -0.4, -8.0)

		porpoises.append({
			"node": nd,
			"tail": inst["tail"],
			"aggression": 0,
			"moonpool_idx": mp_idx,
			"home_center": home_c,
			"trench_dive_target": dive_target,
			"dive_blend": 0.0,
			"phase": float(pi) * 0.92,
		})
		stats["clickporpoises"] = int(stats["clickporpoises"]) + 1


func _spawn_trench_rays(people_root: Node3D) -> void:
	trench_rays.clear()
	var ray_mat: Material = mat_lib.call("get_mat", "ray_dorsal") as Material
	var eye_mat: Material = mat_lib.call("get_mat", "fauna_gloss_eye") as Material

	for ri: int in range(3):
		var rnode: Node3D = Node3D.new()
		rnode.name = "BruciteVentTrenchRay_%d" % ri
		people_root.add_child(rnode)

		var wing_l: Node3D = null
		var wing_r: Node3D = null
		if _ray_tmpl != null:
			var dup: Node3D = _ray_tmpl.duplicate() as Node3D
			dup.position = Vector3.ZERO
			dup.rotation = Vector3.ZERO
			dup.visible = true
			rnode.add_child(dup)
		else:
			var disc: BoxMesh = BoxMesh.new()
			disc.size = Vector3(1.15, 0.22, 1.55)
			var m_disc: MeshInstance3D = MeshInstance3D.new()
			m_disc.mesh = disc
			m_disc.material_override = ray_mat
			rnode.add_child(m_disc)

			wing_l = Node3D.new()
			wing_l.position = Vector3(-0.55, 0.0, 0.0)
			rnode.add_child(wing_l)
			var wb_l: BoxMesh = BoxMesh.new()
			wb_l.size = Vector3(1.10, 0.09, 1.15)
			var m_wl: MeshInstance3D = MeshInstance3D.new()
			m_wl.mesh = wb_l
			m_wl.material_override = ray_mat
			m_wl.position = Vector3(-0.50, 0.0, -0.05)
			wing_l.add_child(m_wl)

			wing_r = Node3D.new()
			wing_r.position = Vector3(0.55, 0.0, 0.0)
			rnode.add_child(wing_r)
			var m_wr: MeshInstance3D = MeshInstance3D.new()
			m_wr.mesh = wb_l
			m_wr.material_override = ray_mat
			m_wr.position = Vector3(0.50, 0.0, -0.05)
			wing_r.add_child(m_wr)

			var tail_c: CylinderMesh = CylinderMesh.new()
			tail_c.bottom_radius = 0.015
			tail_c.top_radius = 0.055
			tail_c.height = 1.45
			var m_tl: MeshInstance3D = MeshInstance3D.new()
			m_tl.mesh = tail_c
			m_tl.material_override = ray_mat
			m_tl.position = Vector3(0.0, 0.0, -1.42)
			m_tl.rotation.x = PI * 0.5
			rnode.add_child(m_tl)

			for sx: float in [-1.0, 1.0]:
				var es: SphereMesh = SphereMesh.new()
				es.radius = 0.042
				es.height = 0.084
				var me: MeshInstance3D = MeshInstance3D.new()
				me.mesh = es
				me.material_override = eye_mat
				me.position = Vector3(sx * 0.44, 0.08, 0.62)
				rnode.add_child(me)

		var rc: Vector3 = Vector3(160.0 + float(ri) * 11.0, -36.0 - float(ri) * 8.5, 4.0 + float(ri) * 14.0)
		rnode.position = rc
		trench_rays.append({
			"node": rnode,
			"wing_l": wing_l,
			"wing_r": wing_r,
			"center": rc,
			"phase": float(ri) * 1.7,
		})
		stats["trench_rays"] = int(stats["trench_rays"]) + 1


func update_life(dt: float, tide_y: float, cam_pos: Vector3, drill_active: bool, drill_porpoise_dive_u: float, anim_clock: float) -> void:
	var d1_root_pos: Vector3 = zones.call("d1_fleet_center_world") as Vector3
	var mp_centers: Array = zones.get("moonpool_world_centers") as Array

	# 1. Surface & Deck KCharFigure Citizens (ride `KTIDE` + `D1` tsunami haul-out cleanly!)
	for c_rec: Dictionary in citizens:
		var holder: Node3D = c_rec["node"] as Node3D
		var fig: KCharFigure = c_rec["fig"] as KCharFigure
		var bpos: Vector3 = c_rec["base_pos"] as Vector3
		var wpos: Vector3 = bpos
		if bool(c_rec["d1_local"]):
			wpos = d1_root_pos + bpos
		elif bool(c_rec["floating"]):
			wpos.y = bpos.y + tide_y
		holder.position = wpos
		if fig != null and dt > 0.0 and wpos.distance_to(cam_pos) < 85.0:
			fig.step_crowd_lod(minf(dt, 0.05), false)

	# 2. `-85 m` Brucite-Grotto Free-Divers
	for fd: Dictionary in free_divers:
		var dnode: Node3D = fd["node"] as Node3D
		var dfig: KCharFigure = fd["fig"] as KCharFigure
		var cen: Vector3 = fd["center"] as Vector3
		var rad: float = float(fd["radius"])
		var ang: float = anim_clock * 0.36 + float(fd["phase"])
		var nx: float = cen.x + cos(ang) * rad
		var nz: float = cen.z + sin(ang) * rad
		var ny: float = cen.y + sin(ang * 1.5) * 1.35
		dnode.position = Vector3(nx, ny, nz)
		dnode.rotation.y = atan2(-sin(ang), cos(ang))
		if dfig != null and dt > 0.0:
			dfig.step_crowd_lod(minf(dt, 0.05) * 0.65, false)

	# 3. Sacred `Clickporpoise` Pods: Moon-Pool surfacing in calm weather; immediate `-85 m` trench dive on `260 Hz` alarm!
	var want_dive: float = clampf(drill_porpoise_dive_u, 0.0, 1.0) if drill_active else 0.0
	for p_rec: Dictionary in porpoises:
		var pnode: Node3D = p_rec["node"] as Node3D
		var tail_n: Node3D = p_rec["tail"] as Node3D
		var ph: float = float(p_rec["phase"])
		var cur_blend: float = float(p_rec["dive_blend"])
		if drill_active:
			cur_blend = maxf(cur_blend, want_dive)
			if dt > 0.0:
				cur_blend = move_toward(cur_blend, 1.0, dt * 0.85)
		else:
			if dt > 0.0:
				cur_blend = move_toward(cur_blend, 0.0, dt * 0.35)
			else:
				cur_blend = 0.0
		p_rec["dive_blend"] = cur_blend

		var mp_idx: int = int(p_rec["moonpool_idx"])
		var calm_pos: Vector3 = p_rec["home_center"] as Vector3
		var yaw_ang: float = 0.0
		var pitch_ang: float = 0.0

		if mp_idx >= 0 and mp_idx < mp_centers.size():
			var mpc: Vector3 = mp_centers[mp_idx] as Vector3
			var sw_a: float = anim_clock * 1.15 + ph
			# Graceful dolphin breach/surface arc right inside the `4.4 x 3.2 m` Moon-Pool!
			var surf_arc: float = sin(sw_a)
			calm_pos = Vector3(
				mpc.x + cos(sw_a) * 1.35,
				tide_y - 0.55 + surf_arc * 0.92,
				mpc.z + sin(sw_a * 0.5) * 0.95
			)
			yaw_ang = atan2(-sin(sw_a) * 1.35, cos(sw_a * 0.5) * 0.48)
			pitch_ang = -cos(sw_a) * 0.38
		else:
			var hc: Vector3 = p_rec["home_center"] as Vector3
			var tr_a: float = anim_clock * 0.62 + ph
			calm_pos = Vector3(hc.x + cos(tr_a) * 8.5, hc.y + sin(tr_a * 1.4) * 2.2, hc.z + sin(tr_a) * 8.5)
			yaw_ang = atan2(-sin(tr_a), cos(tr_a))

		var deep_t: Vector3 = p_rec["trench_dive_target"] as Vector3
		var deep_a: float = anim_clock * 0.95 + ph
		var deep_pos: Vector3 = deep_t + Vector3(cos(deep_a) * 4.5, sin(deep_a * 1.3) * 1.5, sin(deep_a) * 4.5)

		pnode.position = calm_pos.lerp(deep_pos, cur_blend)
		if cur_blend > 0.05 and cur_blend < 0.95:
			# Steep downward dive pitch into the -85 m escape trench!
			pitch_ang = 0.65
			yaw_ang = atan2(deep_pos.x - calm_pos.x, deep_pos.z - calm_pos.z)
		pnode.rotation = Vector3(pitch_ang, yaw_ang, 0.0)

		if tail_n != null:
			var beat_spd: float = 9.5 if cur_blend > 0.1 else 5.2
			tail_n.rotation.x = sin(anim_clock * beat_spd + ph) * 0.34

	# 4. Winged Pelagic Trench Rays
	for r_rec: Dictionary in trench_rays:
		var rn: Node3D = r_rec["node"] as Node3D
		var rc: Vector3 = r_rec["center"] as Vector3
		var rph: float = float(r_rec["phase"])
		var ra: float = anim_clock * 0.38 + rph
		rn.position = Vector3(rc.x + cos(ra) * 10.5, rc.y + sin(ra * 1.2) * 1.8, rc.z + sin(ra) * 10.5)
		rn.rotation.y = atan2(-sin(ra), cos(ra))
		var wl: Node3D = r_rec["wing_l"] as Node3D
		var wr: Node3D = r_rec["wing_r"] as Node3D
		var flap: float = sin(anim_clock * 2.4 + rph) * 0.32
		if wl != null:
			wl.rotation.z = flap
		if wr != null:
			wr.rotation.z = -flap


func min_porpoise_world_y() -> float:
	var min_y: float = INF
	for p_rec: Dictionary in porpoises:
		var nd: Node3D = p_rec["node"] as Node3D
		if nd != null and nd.position.y < min_y:
			min_y = nd.position.y
	return min_y
