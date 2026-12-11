extends RefCounted
## HIGHLANDS & LOWLANDS 5-BIOME ENDEMIC FAUNA RATIOS & CULTURAL TRAILSIDE SETPIECES
## (`godot/highlands_lowlands/hl_fauna_and_sites.gd`).
##
## Enforces canonical per-biome terrestrial-vs-xeno fauna ratios across all 22 stations:
##   - `swhighlands`: 100% 6-limbed / xeno wild fauna (`rift-pack-hexapod` bald-browser,
##                    `hookstalker` lattice-stalker, `lattice-mantis` bead-weaver, `veil-glider`, `spore-drifter`)
##   - `swlowlands` : ~57% terrestrial/saurian (`br_threehorn_tricorn`, `dalab-lizard`, `long-snout-gharial`,
##                    `br_quetzalcoatlus`) + ~43% 6-limbed xeno (`reedneck`, `capstilt`, `cypress-glider`)
##   - `nwlowlands` : ~67% terrestrial (`great-aurochs`, `marsh-deer`, `giant-river-otter`, `mound-termite`)
##                    + ~33% 6-limbed xeno (`capstilt`, `savannah-glider`)
##   - `nhighlands` : 75.0% terrestrial (`chamber_climber` ridge-ibex, `crater_caribou` upland-elk,
##                    `suevite_lynx`, `fc_jarnhold_highland_garron`, `badland-bighorn`, `thin-air-kite`)
##                    + 25.0% 6-limbed xeno (`two-snout-mammoth` woolly frost-trunker, `fang-glider` gapebill)
##   - `shighlands` : 100% terrestrial alpine (`badland-bighorn` spiral-argali, `ash-goat` chamois,
##                    `condor` mountain condor, `llama`, `vicuna`, `viscacha`; off-ice dry fellfield only!).
##
## Places authentic subtle cultural trailside setpieces (`frontier_trailside_setpieces.glb` + 1K-PBR
## drystone walls, Dalab earth-mound trilithons, Vothic milestones, Talovolci spiral cairns & Shumari
## stepped *ablaq* shrines with `KScript` glyph tablets; `0` Stalker mechs, `0` Hub 01, `0` English text,
## and `swhighlands/pillars` Watch Pillar top kept 100% bare!).

const KRand := preload("res://tests/rand/krand.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RsFaunaSites := preload("res://ring_sea_hyperjungle/rs_fauna_and_sites.gd")
const HlLandforms := preload("res://highlands_lowlands/hl_materials_and_landforms.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const FRONTIER_SETPIECES_GLB := "res://data/frontier/frontier_trailside_setpieces.glb"

const ALIEN_XENO_SPECIES := {
	"rift-pack-hexapod": true,
	"two-snout-mammoth": true,
	"hookstalker": true,
	"lattice-mantis": true,
	"reedneck": true,
	"capstilt": true,
	"veil-glider": true,
	"spore-drifter": true,
	"cypress-glider": true,
	"savannah-glider": true,
	"fang-glider": true,
}

const FLYER_SPECIES := {
	"br_quetzalcoatlus": true,
	"condor": true,
	"thin-air-kite": true,
	"veil-glider": true,
	"spore-drifter": true,
	"cypress-glider": true,
	"savannah-glider": true,
	"fang-glider": true,
}

const SHORE_SPECIES := {
	"long-snout-gharial": true,
	"giant-river-otter": true,
	"reedneck": true,
	"capstilt": true,
}

static var _frontier_scene: Node3D = null
var _mats: Dictionary = {}
var _spawner: KratorCaravanSpawner = null
var _rig_walkers: Array = []
var _vloader_movers: Array = []
var _clock := 0.0
var species_counts: Dictionary = {}
var setpiece_count := 0
var structure_exclusions: Array[Vector3] = []


func clear_all() -> void:
	_rig_walkers.clear()
	_vloader_movers.clear()
	species_counts.clear()
	structure_exclusions.clear()
	setpiece_count = 0
	if _spawner != null and is_instance_valid(_spawner):
		if _spawner.get_parent() != null:
			_spawner.get_parent().remove_child(_spawner)
		_spawner.free()
	_spawner = null


func ensure_materials(lib_dir: String, tex_fn: Callable, shared_mats: Dictionary) -> void:
	RsFaunaSites._ensure_loaders()
	if _mats.is_empty():
		_mats = shared_mats.duplicate()
		_mats["plinth_stone"] = OhFauna.make_pbr(lib_dir + "rock.cliff", tex_fn, Color(0.66, 0.64, 0.60), 0.84, 0.0, Vector3(0.24, 0.24, 0.24), true)
	if _frontier_scene == null and ResourceLoader.exists(FRONTIER_SETPIECES_GLB):
		var pk := load(FRONTIER_SETPIECES_GLB)
		if pk is PackedScene:
			_frontier_scene = (pk as PackedScene).instantiate() as Node3D


func _ensure_spawner(parent: Node3D) -> KratorCaravanSpawner:
	if _spawner == null or not is_instance_valid(_spawner):
		_spawner = KratorCaravanSpawner.new()
		_spawner.name = "HighlandsLowlandsFaunaSpawner"
		parent.add_child(_spawner)
	return _spawner


func _find_dry_spot(
	sampler: RefCounted,
	cx: float,
	cz: float,
	search_r: float,
	margin_above_water: float = 0.65,
	max_slope_drop: float = 4.6,
	seed_i: int = 101
) -> Vector3:
	var bx: Vector4 = sampler.get("core_box")
	for step_i: int in range(36):
		var wx := cx
		var wz := cz
		if step_i > 0:
			var a := float(step_i) * 2.39996 + float(seed_i % 23) * 0.29
			var rr := search_r * sqrt(float(step_i) / 36.0)
			wx = clampf(cx + cos(a) * rr, bx.x + 18.0, bx.z - 18.0)
			wz = clampf(cz + sin(a) * rr, bx.y + 18.0, bx.w - 18.0)
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		if not is_finite(gh) or gh < wh + margin_above_water:
			continue
		var lo := HlLandforms._min_perimeter_y(sampler, wx, wz, 4.2)
		if gh - lo > max_slope_drop:
			continue
		var hit_ex := false
		for ex: Vector3 in structure_exclusions:
			if Vector2(wx - ex.x, wz - ex.y).length() < ex.z + 2.5:
				hit_ex = true
				break
		if hit_ex:
			continue
		return Vector3(wx, gh, wz)
	var fbx := clampf(cx, bx.x + 20.0, bx.z - 20.0)
	var fbz := clampf(cz, bx.y + 20.0, bx.w - 20.0)
	return Vector3(fbx, float(sampler.call("terrain_h", fbx, fbz)), fbz)


func _seat_with_plinth(
	parent: Node3D,
	sampler: RefCounted,
	node: Node3D,
	wx: float,
	wz: float,
	yaw: float,
	footprint_r: float,
	plinth_mat_key: String = "drystone_wall"
) -> void:
	var gh := float(sampler.call("terrain_h", wx, wz))
	var lo := HlLandforms._min_perimeter_y(sampler, wx, wz, clampf(footprint_r * 0.75, 2.2, 7.5))
	var drop := gh - lo
	var sink_m := 0.16 + (minf(drop * 0.34, 1.2) if drop > 0.32 else 0.0)
	var base_y := gh - sink_m
	node.position = Vector3(wx, base_y, wz)
	node.rotation.y = yaw
	parent.add_child(node)
	structure_exclusions.append(Vector3(wx, wz, footprint_r + 1.8))
	setpiece_count += 1
	if drop > 0.30:
		var plinth_h := maxf(1.1, (base_y + 0.12) - (lo - 1.1))
		var cyl := CylinderMesh.new()
		cyl.top_radius = clampf(footprint_r * 0.82, 1.8, 7.8)
		cyl.bottom_radius = cyl.top_radius + 0.65
		cyl.height = plinth_h
		cyl.radial_segments = 12
		cyl.material = _mats.get(plinth_mat_key, _mats.get("plinth_stone"))
		var pmi := MeshInstance3D.new()
		pmi.name = "HillsideTerracePlinth"
		pmi.mesh = cyl
		pmi.position = Vector3(wx, (base_y + 0.12) - plinth_h * 0.5, wz)
		parent.add_child(pmi)


func _place_frontier_glb_piece(
	parent: Node3D,
	sampler: RefCounted,
	piece_name: String,
	wx: float,
	wz: float,
	yaw: float,
	sc: float = 1.0
) -> bool:
	if _frontier_scene == null:
		return false
	var src := _frontier_scene.find_child(piece_name, true, false) as Node3D
	if src == null:
		return false
	var inst := src.duplicate() as Node3D
	inst.position = Vector3.ZERO
	inst.scale = Vector3.ONE * sc
	RsFaunaSites._upgrade_glossy_eyes_recursive(inst)
	var spot := _find_dry_spot(sampler, wx, wz, 48.0, 0.65, 4.2, piece_name.hash())
	_seat_with_plinth(parent, sampler, inst, spot.x, spot.z, yaw, 4.2)
	return true


func _add_kscript_tablet(parent: Node3D, pos: Vector3, tongue: String) -> void:
	var qm := QuadMesh.new()
	qm.size = Vector2(0.52, 0.32)
	qm.material = KScript.vothic_plaque_mat(tongue + " mark", "marble")
	var mi := MeshInstance3D.new()
	mi.name = "KratorScriptGlyphTablet"
	mi.mesh = qm
	mi.position = pos
	parent.add_child(mi)


func _place_cultural_monument(
	parent: Node3D,
	sampler: RefCounted,
	kind: String,
	wx: float,
	wz: float,
	yaw: float
) -> void:
	var spot := _find_dry_spot(sampler, wx, wz, 52.0, 0.70, 4.2, kind.hash())
	var grp := Node3D.new()
	grp.name = ("Trailside_" + kind).validate_node_name()

	if kind == "iron_republic_drystone_wall":
		# Coursered Iron Republic drystone pasture wall + boundary marker stele (`swhighlands/folds` N & `nhighlands/foothills`)
		for si: int in range(3):
			var seg_b := BoxMesh.new()
			seg_b.size = Vector3(3.4, 1.15, 0.68)
			seg_b.material = _mats["drystone_wall"]
			var smi := MeshInstance3D.new()
			smi.mesh = seg_b
			smi.position = Vector3((float(si) - 1.0) * 3.25, 0.52, sin(float(si) * 0.8) * 0.25)
			smi.rotation.y = (float(si) - 1.0) * 0.08
			grp.add_child(smi)
		var post := MeshInstance3D.new()
		var pbm := BoxMesh.new()
		pbm.size = Vector3(0.75, 2.05, 0.42)
		pbm.material = _mats["girder_concrete"]
		post.mesh = pbm
		post.position = Vector3(0.0, 0.98, 0.55)
		grp.add_child(post)
		_add_kscript_tablet(grp, Vector3(0.0, 1.32, 0.77), "republic")
		_seat_with_plinth(parent, sampler, grp, spot.x, spot.z, yaw, 4.8, "drystone_wall")

	elif kind == "dalab_earth_trilithon":
		# Dalab compacted-earth mound + rough limestone trilithon lintel shrine (`swlowlands/plain`)
		var mound := MeshInstance3D.new()
		var mcm := CylinderMesh.new()
		mcm.top_radius = 2.6; mcm.bottom_radius = 4.2; mcm.height = 1.15; mcm.radial_segments = 16
		mcm.material = _mats["termite_red_clay"]
		mound.mesh = mcm
		mound.position.y = 0.5
		grp.add_child(mound)
		for sx: float in [-1.05, 1.05]:
			var up := MeshInstance3D.new()
			var ubm := BoxMesh.new()
			ubm.size = Vector3(0.62, 2.25, 0.52)
			ubm.material = _mats["carbonate_shelf"]
			up.mesh = ubm
			up.position = Vector3(sx, 2.05, 0.0)
			grp.add_child(up)
		var lintel := MeshInstance3D.new()
		var lbm := BoxMesh.new()
		lbm.size = Vector3(3.15, 0.56, 0.74)
		lbm.material = _mats["carbonate_shelf"]
		lintel.mesh = lbm
		lintel.position = Vector3(0.0, 3.35, 0.0)
		grp.add_child(lintel)
		_add_kscript_tablet(grp, Vector3(0.0, 3.35, 0.38), "dalab")
		_seat_with_plinth(parent, sampler, grp, spot.x, spot.z, yaw, 4.4, "carbonate_shelf")

	elif kind in ["vothic_river_milestone", "eternia_canal_milestone"]:
		var is_et := (kind == "eternia_canal_milestone")
		var mat_k := "blue_marl_rock" if is_et else "carbonate_shelf"
		var base_c := MeshInstance3D.new()
		var bcm := CylinderMesh.new()
		bcm.top_radius = 1.15; bcm.bottom_radius = 1.45; bcm.height = 0.65; bcm.radial_segments = 8
		bcm.material = _mats[mat_k]
		base_c.mesh = bcm
		base_c.position.y = 0.3
		grp.add_child(base_c)
		var shaft := MeshInstance3D.new()
		var sbm := BoxMesh.new()
		sbm.size = Vector3(0.86, 2.65, 0.54)
		sbm.material = _mats[mat_k]
		shaft.mesh = sbm
		shaft.position.y = 1.85
		grp.add_child(shaft)
		_add_kscript_tablet(grp, Vector3(0.0, 2.05, 0.28), "eternia" if is_et else "vothic")
		_seat_with_plinth(parent, sampler, grp, spot.x, spot.z, yaw, 2.2, mat_k)

	elif kind == "talovolci_spiral_cairn":
		# Right-handed (+1) Talovolci *murus gallicus* drystone spiral cairn (`shighlands/cloud`, `conifers`)
		for ti: int in range(5):
			var cm := CylinderMesh.new()
			cm.top_radius = 1.95 - float(ti) * 0.32
			cm.bottom_radius = cm.top_radius + 0.24
			cm.height = 0.56
			cm.radial_segments = 12
			cm.material = _mats["spiral_granite"]
			var tmi := MeshInstance3D.new()
			tmi.mesh = cm
			tmi.position.y = 0.26 + float(ti) * 0.52
			tmi.rotation.y = float(ti) * 0.55 # right-handed (+1) offset
			grp.add_child(tmi)
		_add_kscript_tablet(grp, Vector3(0.0, 1.32, 1.48), "talovolci")
		_seat_with_plinth(parent, sampler, grp, spot.x, spot.z, yaw, 2.6, "spiral_granite")

	else: # `shumari_ablaq_shrine`
		# Shumari stepped *ablaq* alternating dark-basalt & pale-limestone watch-shrine (`shighlands/shumar`, `ordeal`)
		for course_i: int in range(6):
			var bm := BoxMesh.new()
			var w_c := 2.4 - float(course_i) * 0.22
			bm.size = Vector3(w_c, 0.48, w_c * 0.78)
			bm.material = _mats["ablaq_basalt" if (course_i % 2 == 0) else "ablaq_limestone"]
			var cmi := MeshInstance3D.new()
			cmi.mesh = bm
			cmi.position.y = 0.24 + float(course_i) * 0.47
			grp.add_child(cmi)
		_add_kscript_tablet(grp, Vector3(0.0, 1.65, 0.74), "shumari")
		_seat_with_plinth(parent, sampler, grp, spot.x, spot.z, yaw, 2.8, "ablaq_basalt")


func _instantiate_vloader_fauna(species_key: String) -> Node3D:
	RsFaunaSites._ensure_loaders()
	var proto_id := "fauna:" + species_key + "#0"
	var p_v: Variant = RsFaunaSites._vloader.protos.get(proto_id, null)
	if not (p_v is Dictionary):
		return null
	var surfs: Array = (p_v as Dictionary).get("surfaces", [])
	if surfs.is_empty():
		return null
	var am := ArrayMesh.new()
	var pbr_mat: Material = RsFaunaSites._fauna_pbr_mats.get(species_key, _mats.get("plinth_stone"))
	for sv: Variant in surfs:
		var sd: Dictionary = sv
		var si := am.get_surface_count()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sd["arrays"])
		var m: Material = sd.get("material", null)
		if m == null or (m is StandardMaterial3D and (m as StandardMaterial3D).albedo_texture == null and not (m as StandardMaterial3D).vertex_color_use_as_albedo):
			m = pbr_mat
		if m != null:
			am.surface_set_material(si, m)
	var root := Node3D.new()
	root.name = ("Wild_" + species_key).validate_node_name()
	var mi := MeshInstance3D.new()
	mi.mesh = am
	root.add_child(mi)
	RsFaunaSites._upgrade_glossy_eyes_recursive(root)
	return root


func _build_polyline(sampler: RefCounted, cx: float, cz: float, rx: float, rz: float, n_pts: int, shore_mode: bool) -> PackedVector3Array:
	var pts := PackedVector3Array()
	var bx: Vector4 = sampler.get("core_box")
	for i: int in range(n_pts + 1):
		var a := float(i) / float(n_pts) * TAU
		var px := clampf(cx + cos(a) * rx, bx.x + 18.0, bx.z - 18.0)
		var pz := clampf(cz + sin(a) * rz, bx.y + 18.0, bx.w - 18.0)
		var gh := float(sampler.call("terrain_h", px, pz))
		var wh := float(sampler.call("water_h", px, pz))
		var py := gh
		if wh > -8500.0:
			if shore_mode:
				py = maxf(gh, wh - 0.12)
			elif gh < wh + 0.45:
				var dry := _find_dry_spot(sampler, px, pz, 38.0, 0.55, 5.0, i * 19 + 5)
				px = dry.x; py = dry.y; pz = dry.z
		pts.append(Vector3(px, py, pz))
	return pts


func _spawn_species(
	parent: Node3D,
	sampler: RefCounted,
	species_key: String,
	count: int,
	cx: float,
	cz: float,
	spread_r: float,
	seed_base: int
) -> void:
	var is_flyer := FLYER_SPECIES.has(species_key)
	var is_shore := SHORE_SPECIES.has(species_key)
	var placed := 0

	if KratorCaravanSpawner.FAUNA_SPECS.has(species_key):
		var sp := _ensure_spawner(parent)
		var sp_hash := absi(seed_base + species_key.hash() * 31)
		var off_ang := float(sp_hash % 628) * 0.01
		var off_r := 8.5 + float(sp_hash % 17) * 1.35
		var rx_use := maxf(11.0, spread_r * (0.38 + 0.04 * float(sp_hash % 7)))
		var rz_use := maxf(10.0, spread_r * (0.32 + 0.04 * float((sp_hash / 7) % 7)))
		var pts := _build_polyline(sampler, cx + cos(off_ang) * off_r, cz + sin(off_ang) * off_r, rx_use, rz_use, 16, is_shore)
		if is_flyer:
			var agl := 18.0 if species_key in ["br_quetzalcoatlus", "condor"] else 12.0
			for pi: int in pts.size():
				pts[pi] = pts[pi] + Vector3(0.0, agl + 2.2 * sin(float(pi) * 0.8), 0.0)
		var spd := float((KratorCaravanSpawner.FAUNA_SPECS[species_key] as Dictionary).get("stride_mps", 1.45))
		var phase_d0 := float(sp_hash % 83) * 1.7
		for i: int in range(count):
			var rig := sp.spawn_hitched_rig({
				"preset": species_key,
				"fauna": species_key,
				"tack": [],
				"trailer": "",
				"trailer_slots": [],
				"loop": true,
			})
			if rig.is_empty():
				continue
			var c_node := rig.get("container") as Node3D
			if c_node != null:
				RsFaunaSites._upgrade_glossy_eyes_recursive(c_node)
			var d0 := phase_d0 + float(i) * 18.5
			sp.pose_along_polyline(rig, pts, d0, spd, 0.016)
			_rig_walkers.append({"rig": rig, "pts": pts, "dist": d0, "speed": spd})
			placed += 1
	else:
		for i: int in range(count):
			var inst := _instantiate_vloader_fauna(species_key)
			if inst == null:
				continue
			var seed_i := seed_base + i * 47 + species_key.hash()
			var pos := _find_dry_spot(
				sampler,
				cx + cos(float(i) * 2.3) * spread_r * 0.45,
				cz + sin(float(i) * 2.3) * spread_r * 0.45,
				maxf(14.0, spread_r * 0.65),
				0.05 if is_shore else 0.55,
				5.2,
				seed_i
			)
			if is_flyer:
				pos.y += 12.5 + 4.5 * float(i % 3)
			var yaw0 := float(absi(seed_i) % 628) * 0.01
			inst.position = pos
			inst.rotation.y = yaw0
			inst.scale = Vector3.ONE * (0.94 + 0.16 * float(i % 3) * 0.5)
			parent.add_child(inst)
			_vloader_movers.append({
				"node": inst,
				"anchor": pos,
				"flyer": is_flyer,
				"rad": (16.0 + 4.0 * float(i % 3)) if is_flyer else (3.5 + 1.5 * float(i % 3)),
				"phase": float(i) * 2.1 + float(absi(seed_i) % 13) * 0.4,
				"speed": 0.24 if is_flyer else 0.55,
			})
			placed += 1

	if placed > 0:
		species_counts[species_key] = int(species_counts.get(species_key, 0)) + placed


func stage_station_life_and_sites(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	cam_eye: Vector3,
	cam_tgt: Vector3,
	stats: Dictionary
) -> void:
	var root := Node3D.new()
	root.name = "HighlandsLowlandsLifeAndSites"
	parent.add_child(root)

	var fwd := Vector2(cam_tgt.x - cam_eye.x, cam_tgt.z - cam_eye.z)
	if fwd.length_squared() < 1.0:
		fwd = Vector2(0.0, -1.0)
	fwd = fwd.normalized()
	var right := Vector2(-fwd.y, fwd.x)
	var focus := Vector2(cam_eye.x, cam_eye.z) + fwd * 44.0
	var seed_b: int = absi((biome_id + ":" + station_id).hash()) % 10000 + 301

	# ------------------------------------------------------------------
	# 1. SUBTLE CULTURAL TRAILSIDE SETPIECES (Bare Watch Pillar on `pillars`!)
	# ------------------------------------------------------------------
	var site_pos := Vector2(cam_eye.x, cam_eye.z) + fwd * 36.0 + right * 18.0
	var face_yaw := atan2(cam_eye.x - site_pos.x, cam_eye.z - site_pos.y)

	match biome_id:
		"swhighlands":
			if station_id == "folds":
				_place_cultural_monument(root, sampler, "iron_republic_drystone_wall", site_pos.x, site_pos.y, face_yaw)
			elif station_id == "coast":
				if not _place_frontier_glb_piece(root, sampler, "PortVisas_BreachedCraneAndListeningHorn", site_pos.x, site_pos.y, face_yaw, 0.92):
					_place_cultural_monument(root, sampler, "iron_republic_drystone_wall", site_pos.x, site_pos.y, face_yaw)
			elif station_id == "span":
				_place_frontier_glb_piece(root, sampler, "Frontier_RangersLastCairnAndSillStones", site_pos.x, site_pos.y, face_yaw, 1.0)
			# `pillars`, `rainwall`, `caverns`, `treeline` stay pure untouched xeno wildlands (Watch Pillar top 100% bare!)
		"swlowlands":
			if station_id == "plain":
				_place_cultural_monument(root, sampler, "dalab_earth_trilithon", site_pos.x, site_pos.y, face_yaw)
			else:
				_place_cultural_monument(root, sampler, "vothic_river_milestone", site_pos.x, site_pos.y, face_yaw)
		"nwlowlands":
			if not _place_frontier_glb_piece(root, sampler, "Jimjam_HanduBoundaryAndVeilGnomon", site_pos.x, site_pos.y, face_yaw, 0.95):
				_place_cultural_monument(root, sampler, "eternia_canal_milestone", site_pos.x, site_pos.y, face_yaw)
			if station_id == "lowlands":
				var ms2 := Vector2(cam_eye.x, cam_eye.z) + fwd * 52.0 - right * 24.0
				_place_cultural_monument(root, sampler, "eternia_canal_milestone", ms2.x, ms2.y, face_yaw)
		"nhighlands":
			if station_id == "bogs":
				_place_frontier_glb_piece(root, sampler, "Ardent_PeatCruachAndTinBuddle", site_pos.x, site_pos.y, face_yaw, 0.95)
				var p2 := Vector2(cam_eye.x, cam_eye.z) + fwd * 54.0 - right * 22.0
				_place_frontier_glb_piece(root, sampler, "FreeClans_NineClanBoundaryPillar", p2.x, p2.y, face_yaw, 1.0)
			elif station_id == "foothills":
				_place_cultural_monument(root, sampler, "iron_republic_drystone_wall", site_pos.x, site_pos.y, face_yaw)
			elif station_id == "montane":
				_place_frontier_glb_piece(root, sampler, "Frontier_RangersLastCairnAndSillStones", site_pos.x, site_pos.y, face_yaw, 1.0)
			elif station_id == "oldgrowth":
				_place_frontier_glb_piece(root, sampler, "FreeClans_NineClanBoundaryPillar", site_pos.x, site_pos.y, face_yaw, 1.0)
		"shighlands":
			if station_id in ["cloud", "conifers"]:
				_place_cultural_monument(root, sampler, "talovolci_spiral_cairn", site_pos.x, site_pos.y, face_yaw)
			elif station_id in ["shumar", "ordeal"]:
				_place_cultural_monument(root, sampler, "shumari_ablaq_shrine", site_pos.x, site_pos.y, face_yaw)

	# ------------------------------------------------------------------
	# 2. CANONICAL BIOME FAUNA COHORTS
	# ------------------------------------------------------------------
	if biome_id == "swhighlands":
		# 100% 6-limbed / xeno wild fauna (`0` wild terrestrial animals!)
		var swh_roster := ["rift-pack-hexapod", "hookstalker", "lattice-mantis", "veil-glider", "spore-drifter"]
		for i: int in swh_roster.size():
			var c_pt := focus + right * ((float(i) - 2.0) * 18.0) + fwd * (float(i % 2) * 22.0)
			_spawn_species(root, sampler, swh_roster[i], 3, c_pt.x, c_pt.y, 38.0, seed_b + i * 31)

	elif biome_id == "swlowlands":
		# ~57% terrestrial/saurian (`4 x 3 = 12`) + ~43% 6-limbed xeno (`3 x 3 = 9`)
		var swl_roster := [
			"br_threehorn_tricorn", "dalab-lizard", "long-snout-gharial", "br_quetzalcoatlus",
			"reedneck", "capstilt", "cypress-glider",
		]
		for i2: int in swl_roster.size():
			var c_pt2 := focus + right * ((float(i2) - 3.0) * 16.0) + fwd * (float(i2 % 3) * 18.0)
			_spawn_species(root, sampler, swl_roster[i2], 3, c_pt2.x, c_pt2.y, 44.0, seed_b + i2 * 37)

	elif biome_id == "nwlowlands":
		# ~67% terrestrial (`4 x 3 = 12`) + ~33% 6-limbed xeno (`2 x 3 = 6`)
		var nwl_roster := [
			"great-aurochs", "marsh-deer", "giant-river-otter", "mound-termite",
			"capstilt", "savannah-glider",
		]
		for i3: int in nwl_roster.size():
			var c_pt3 := focus + right * ((float(i3) - 2.5) * 18.0) + fwd * (float(i3 % 2) * 24.0)
			_spawn_species(root, sampler, nwl_roster[i3], 3, c_pt3.x, c_pt3.y, 46.0, seed_b + i3 * 41)

	elif biome_id == "nhighlands":
		# 75.0% terrestrial (`6 x 3 = 18`) + 25.0% 6-limbed xeno (`2 x 3 = 6`)
		var nh_roster := [
			"chamber_climber", "crater_caribou", "suevite_lynx", "fc_jarnhold_highland_garron", "badland-bighorn", "thin-air-kite",
			"two-snout-mammoth", "fang-glider",
		]
		for i4: int in nh_roster.size():
			var c_pt4 := focus + right * ((float(i4) - 3.5) * 15.0) + fwd * (float(i4 % 3) * 20.0)
			_spawn_species(root, sampler, nh_roster[i4], 3, c_pt4.x, c_pt4.y, 46.0, seed_b + i4 * 43)

	elif biome_id == "shighlands":
		# 100% terrestrial alpine (`0` xeno fauna!)
		var sh_roster := ["badland-bighorn", "ash-goat", "condor", "llama", "vicuna"] if station_id != "fellfield" else ["badland-bighorn", "condor", "viscacha"]
		for i5: int in sh_roster.size():
			var c_pt5 := focus + right * ((float(i5) - 2.0) * 18.0) + fwd * (float(i5 % 2) * 22.0)
			_spawn_species(root, sampler, sh_roster[i5], 3, c_pt5.x, c_pt5.y, 42.0, seed_b + i5 * 47)

	_fill_stats(stats)


func _fill_stats(stats: Dictionary) -> void:
	var terr_ind := 0
	var xeno_ind := 0
	var terr_sp := 0
	var xeno_sp := 0
	for sk: String in species_counts.keys():
		var cnt := int(species_counts[sk])
		if cnt <= 0:
			continue
		if ALIEN_XENO_SPECIES.has(sk):
			xeno_sp += 1
			xeno_ind += cnt
		else:
			terr_sp += 1
			terr_ind += cnt
	var tot := terr_ind + xeno_ind
	stats["fauna_total"] = tot
	stats["fauna_species"] = terr_sp + xeno_sp
	stats["terrestrial_individuals"] = terr_ind
	stats["alien_individuals"] = xeno_ind
	stats["terrestrial_fauna_ratio"] = (float(terr_ind) / float(tot)) if tot > 0 else 0.0
	stats["setpieces_placed"] = setpiece_count


func step_all(dt: float, sampler: RefCounted) -> void:
	_clock += dt
	if _spawner != null and is_instance_valid(_spawner):
		for rw_v: Variant in _rig_walkers:
			var rw: Dictionary = rw_v
			var d_new := float(rw["dist"]) + float(rw["speed"]) * dt
			rw["dist"] = d_new
			_spawner.pose_along_polyline(rw["rig"] as Dictionary, rw["pts"] as PackedVector3Array, d_new, float(rw["speed"]), dt)
	for mv_v: Variant in _vloader_movers:
		var mv: Dictionary = mv_v
		var nd := mv["node"] as Node3D
		if nd == null or not is_instance_valid(nd):
			continue
		var anc: Vector3 = mv["anchor"]
		var rad := float(mv["rad"])
		var ang := _clock * float(mv["speed"]) + float(mv["phase"])
		var nx := anc.x + cos(ang) * rad
		var nz := anc.z + sin(ang) * rad
		var ny := anc.y
		if not bool(mv["flyer"]) and sampler != null:
			var gh := float(sampler.call("terrain_h", nx, nz))
			var wh := float(sampler.call("water_h", nx, nz))
			if gh >= wh - 0.12:
				ny = gh
		else:
			ny = anc.y + sin(ang * 1.7) * 1.2
		nd.position = Vector3(nx, ny, nz)
		nd.rotation.y = -ang
