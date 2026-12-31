extends RefCounted
## COPPER GLACIER & FIREBLISS ENDEMIC + SHARED CALDERA FAUNA GUILDS
## (`godot/mountain_volcano_glacier/mvg_fauna.gd`).
##
## Populates `copperglacier` (4 stations) and `firebliss` (5 stations) with biologically grounded,
## terrain-seated shared neighbors and sculpted 1K-PBR signature endemics:
##   - `copperglacier`:
##       * `azurite_ice_crawler` (*Cryoskarna azurita*, signature 6-limbed Cu-skarn glacier hexapod,
##         `azurite`, `snout`, `icefield`; strict `0` bioluminescence, matte `roughness >= 0.80`)
##       * `opal_tahr` (`azurite`, `snout` — shaggy high-caldera caprine shared with Opal Valley)
##       * `frost-trunker` (`snout`, `pass` — woolly cryo-hexapod browser)
##       * `bone-eater` (`azurite`, `snout`, `pass`, `icefield` — high-caldera soaring scavenger)
##   - `firebliss`:
##       * `firebliss_char_salamander` (*Cryptobranchus ignivallis*, signature 4-legged warm-tarn
##         hydrothermal giant salamander, `east`, `vale`, `glen`; matte `roughness >= 0.78`)
##       * `ash-goat` (`east`, `vale`, `glen`, `mons` outer rim)
##       * `cinder-crawler` (`east`, `vale`, `glen`, `mons` outer ash)
##       * `steam-newt` (`vale`, `glen` warm sinter aprons)
##       * `thin-air-kite` (`east`, `vale`, `glen`, `mons`, and high thermal draft over `glass`)

const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RsFaunaSites := preload("res://ring_sea_hyperjungle/rs_fauna_and_sites.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")

static var _glb_cache: Dictionary = {}

var _mats: Dictionary = {}
var _walkers: Array = []
var _flyers: Array = []
var _crawlers: Array = []
var _salamanders: Array = []
var _clock := 0.0
var species_counts: Dictionary = {}
var trade_placed := 0


func clear_all() -> void:
	_walkers.clear()
	_flyers.clear()
	_crawlers.clear()
	_salamanders.clear()
	species_counts.clear()
	trade_placed = 0


func ensure_materials(lib_dir: String, tex_fn: Callable) -> void:
	RsFaunaSites._ensure_vloader_only()
	RsFaunaSites.ensure_shared_fauna_pbr_mats(lib_dir, tex_fn)
	if not _mats.is_empty():
		return
	_mats["opal_tahr_fleece"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tex_fn, Color(0.56, 0.60, 0.58), 0.84, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_mats["skarn_rock"] = OhFauna.make_pbr(lib_dir + "rock.cliff", tex_fn, Color(0.42, 0.46, 0.44), 0.85, 0.0, Vector3(0.26, 0.26, 0.26), true)

	var crawler_mat := StandardMaterial3D.new()
	crawler_mat.vertex_color_use_as_albedo = true
	crawler_mat.roughness = 0.81
	crawler_mat.metallic = 0.0
	crawler_mat.metallic_specular = 0.14
	crawler_mat.clearcoat_enabled = false
	crawler_mat.emission_enabled = false
	var c_nrm: Texture2D = tex_fn.call(lib_dir + "organic.chitin.shingle/normal.jpg", "normal")
	if c_nrm == null:
		c_nrm = tex_fn.call(lib_dir + "organic.chitin.shingle/normal.png", "normal")
	if c_nrm != null:
		crawler_mat.normal_enabled = true
		crawler_mat.normal_texture = c_nrm
		crawler_mat.normal_scale = 0.85
	_mats["azurite_crawler"] = crawler_mat

	var sal_mat := StandardMaterial3D.new()
	sal_mat.vertex_color_use_as_albedo = true
	sal_mat.roughness = 0.78
	sal_mat.metallic = 0.0
	sal_mat.metallic_specular = 0.18
	sal_mat.clearcoat_enabled = false
	sal_mat.emission_enabled = false
	var s_nrm: Texture2D = tex_fn.call(lib_dir + "organic.scale.terracotta/normal.jpg", "normal")
	if s_nrm == null:
		s_nrm = tex_fn.call(lib_dir + "organic.scale.terracotta/normal.png", "normal")
	if s_nrm != null:
		sal_mat.normal_enabled = true
		sal_mat.normal_texture = s_nrm
		sal_mat.normal_scale = 0.75
	_mats["char_salamander"] = sal_mat


func _instantiate_opal_tahr() -> Node3D:
	var n := RsFaunaSites._instantiate_vloader_fauna("ridge-ibex")
	if n == null:
		n = RsFaunaSites._instantiate_vloader_fauna("ash-goat")
	if n == null:
		return null
	n.name = "MvgFauna_opal_tahr"
	var bmi := n.get_node_or_null("BodyMesh") as MeshInstance3D
	if bmi != null and bmi.mesh != null:
		for si: int in bmi.mesh.get_surface_count():
			var sm := bmi.mesh.surface_get_material(si)
			if sm != RsFaunaSites._glossy_eye_mat:
				bmi.set_surface_override_material(si, _mats["opal_tahr_fleece"])
	n.set_meta("species", "opal_tahr")
	n.set_meta("krator", {"id": "opal_tahr", "class": "fauna", "biome": "copperglacier"})
	return n


func _build_azurite_ice_crawler(seed_i: int) -> Dictionary:
	var root := Node3D.new()
	root.name = "MvgEndemic_azurite_ice_crawler_%d" % (seed_i % 997)
	var mat: Material = _mats["azurite_crawler"]

	var c_azur := OrganicLoft.srgb(0.16, 0.30, 0.46)
	var c_mal := OrganicLoft.srgb(0.20, 0.42, 0.34)
	var c_slate := OrganicLoft.srgb(0.24, 0.27, 0.30)
	var c_claw := OrganicLoft.srgb(0.15, 0.17, 0.19)

	# Continuous OrganicLoft mineral-plated carapace + cephalothorax + telson (`1.08 m` long)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	OrganicLoft.append_tube_to_st(st, [
		Vector3(0.0, 0.19, 0.50),
		Vector3(0.0, 0.25, 0.28),
		Vector3(0.0, 0.28, 0.02),
		Vector3(0.0, 0.24, -0.26),
		Vector3(0.0, 0.16, -0.52),
		Vector3(0.0, 0.11, -0.66),
	], [0.11, 0.22, 0.25, 0.21, 0.11, 0.025], [c_slate, c_azur, c_mal, c_azur, c_slate, c_claw], 12, 2)

	# Dorsal malachite/azurite skarn ridge crests + paired sensory palps
	for ri: int in range(3):
		var rz := 0.22 - float(ri) * 0.22
		OrganicLoft.append_tube_to_st(st, [
			Vector3(-0.18, 0.24, rz),
			Vector3(0.0, 0.32, rz - 0.03),
			Vector3(0.18, 0.24, rz),
		], [0.025, 0.048, 0.025], [c_slate, c_mal if (ri % 2 == 0) else c_azur, c_slate], 8, 1)
	for sgn_a: float in [-1.0, 1.0]:
		OrganicLoft.append_tube_to_st(st, [
			Vector3(sgn_a * 0.06, 0.20, 0.48),
			Vector3(sgn_a * 0.14, 0.23, 0.64),
			Vector3(sgn_a * 0.20, 0.18, 0.78),
		], [0.020, 0.014, 0.006], [c_slate, c_azur, c_claw], 6, 1)

	st.generate_tangents()
	var body_am := st.commit()
	body_am.surface_set_material(0, mat)
	var body_mi := MeshInstance3D.new()
	body_mi.name = "SkarnCarapace"
	body_mi.mesh = body_am
	body_mi.scale = Vector3(1.12, 0.74, 1.0)
	root.add_child(body_mi)

	# Proud glossy 3D gaze eyes (`roughness = 0.024`)
	var eye_sph := SphereMesh.new()
	eye_sph.radius = 0.028
	eye_sph.height = 0.056
	eye_sph.radial_segments = 10
	eye_sph.rings = 6
	eye_sph.material = RsFaunaSites._glossy_eye_mat
	for sgn_e: float in [-1.0, 1.0]:
		var emi := MeshInstance3D.new()
		emi.name = "GlossyEye_%s" % ("L" if sgn_e < 0.0 else "R")
		emi.mesh = eye_sph
		emi.position = Vector3(sgn_e * 0.105, 0.20, 0.45)
		root.add_child(emi)

	# 6 Articulated Ice-Crampon Hexapod Limbs (`min_y = 0.00` seated flush on ground)
	var limbs: Array[Node3D] = []
	for li: int in range(3):
		var lz := 0.24 - float(li) * 0.23
		var sweep_z := 0.10 - float(li) * 0.10
		for sgn_l: float in [-1.0, 1.0]:
			var piv := Node3D.new()
			piv.name = "HexLimb_%d_%s" % [li, "L" if sgn_l < 0.0 else "R"]
			piv.position = Vector3(sgn_l * 0.17, 0.15, lz)
			var lst := SurfaceTool.new()
			lst.begin(Mesh.PRIMITIVE_TRIANGLES)
			OrganicLoft.append_tube_to_st(lst, [
				Vector3.ZERO,
				Vector3(sgn_l * 0.16, 0.07, sweep_z * 0.5),
				Vector3(sgn_l * 0.28, -0.04, sweep_z),
				Vector3(sgn_l * 0.33, -0.155, sweep_z * 1.15),
			], [0.036, 0.032, 0.022, 0.011], [c_slate, c_azur, c_mal, c_claw], 8, 1)
			lst.generate_tangents()
			var lam := lst.commit()
			lam.surface_set_material(0, mat)
			var lmi := MeshInstance3D.new()
			lmi.mesh = lam
			piv.add_child(lmi)
			root.add_child(piv)
			limbs.append(piv)

	root.set_meta("species", "azurite_ice_crawler")
	root.set_meta("krator", {"id": "azurite_ice_crawler", "class": "fauna", "biome": "copperglacier"})
	return {"root": root, "limbs": limbs}


func _build_firebliss_char_salamander(seed_i: int) -> Dictionary:
	var root := Node3D.new()
	root.name = "MvgEndemic_firebliss_char_salamander_%d" % (seed_i % 997)
	var mat: Material = _mats["char_salamander"]

	var c_char := OrganicLoft.srgb(0.13, 0.12, 0.13)
	var c_saff := OrganicLoft.srgb(0.82, 0.48, 0.14)
	var c_gill := OrganicLoft.srgb(0.58, 0.20, 0.16)

	# Continuous broad head + costal-banded trunk + 4 grounded amphibian limbs
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	OrganicLoft.append_tube_to_st(st, [
		Vector3(0.0, 0.09, 0.56),
		Vector3(0.0, 0.12, 0.40),
		Vector3(0.0, 0.13, 0.18),
		Vector3(0.0, 0.13, -0.08),
		Vector3(0.0, 0.11, -0.30),
	], [0.085, 0.145, 0.140, 0.135, 0.095], [c_char, c_saff, c_char, c_saff, c_char], 12, 2)

	# External feathery gill ruffs + 4 sturdy sprawling salamander limbs (`min_y = 0.00`)
	for sgn: float in [-1.0, 1.0]:
		for gi: int in range(2):
			OrganicLoft.append_tube_to_st(st, [
				Vector3(sgn * 0.10, 0.12 + float(gi) * 0.02, 0.34 - float(gi) * 0.03),
				Vector3(sgn * 0.19, 0.15 + float(gi) * 0.03, 0.30 - float(gi) * 0.04),
				Vector3(sgn * 0.24, 0.16 + float(gi) * 0.03, 0.25 - float(gi) * 0.05),
			], [0.022, 0.018, 0.007], [c_char, c_gill, c_gill], 6, 1)
		for pair_i: int in range(2):
			var lz := 0.20 if pair_i == 0 else -0.18
			var fz := 0.26 if pair_i == 0 else -0.22
			OrganicLoft.append_tube_to_st(st, [
				Vector3(sgn * 0.10, 0.09, lz),
				Vector3(sgn * 0.22, 0.06, (lz + fz) * 0.5),
				Vector3(sgn * 0.25, 0.008, fz),
				Vector3(sgn * 0.28, 0.002, fz + 0.05),
			], [0.042, 0.034, 0.026, 0.016], [c_char, c_saff, c_char, c_char], 8, 1)

	st.generate_tangents()
	var body_am := st.commit()
	body_am.surface_set_material(0, mat)
	var body_mi := MeshInstance3D.new()
	body_mi.name = "SalamanderTrunk"
	body_mi.mesh = body_am
	body_mi.scale = Vector3(1.12, 0.72, 1.0)
	root.add_child(body_mi)

	# Articulated laterally-compressed undulating tail (`0.68 m`)
	var tail_piv := Node3D.new()
	tail_piv.name = "TailPivot"
	tail_piv.position = Vector3(0.0, 0.08, -0.28)
	var tst := SurfaceTool.new()
	tst.begin(Mesh.PRIMITIVE_TRIANGLES)
	OrganicLoft.append_tube_to_st(tst, [
		Vector3.ZERO,
		Vector3(0.0, 0.0, -0.22),
		Vector3(0.0, -0.01, -0.46),
		Vector3(0.0, -0.02, -0.68),
	], [0.082, 0.068, 0.042, 0.010], [c_char, c_saff, c_char, c_saff], 10, 2)
	tst.generate_tangents()
	var tam := tst.commit()
	tam.surface_set_material(0, mat)
	var tmi := MeshInstance3D.new()
	tmi.mesh = tam
	tmi.scale = Vector3(0.55, 1.18, 1.0)
	tail_piv.add_child(tmi)
	root.add_child(tail_piv)

	# Proud glossy 3D gaze eyes (`roughness = 0.024`)
	var eye_sph := SphereMesh.new()
	eye_sph.radius = 0.024
	eye_sph.height = 0.048
	eye_sph.radial_segments = 10
	eye_sph.rings = 6
	eye_sph.material = RsFaunaSites._glossy_eye_mat
	for sgn_e2: float in [-1.0, 1.0]:
		var emi2 := MeshInstance3D.new()
		emi2.name = "GlossyEye_%s" % ("L" if sgn_e2 < 0.0 else "R")
		emi2.mesh = eye_sph
		emi2.position = Vector3(sgn_e2 * 0.086, 0.105, 0.49)
		root.add_child(emi2)

	root.set_meta("species", "firebliss_char_salamander")
	root.set_meta("krator", {"id": "firebliss_char_salamander", "class": "fauna", "biome": "firebliss"})
	return {"root": root, "tail": tail_piv}


func _load_glb_template(res_path: String) -> Node3D:
	if _glb_cache.has(res_path):
		return _glb_cache[res_path]
	var abs_p := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_p) or KratorGalleryNav.is_lfs_pointer(abs_p):
		_glb_cache[res_path] = null
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	st.base_path = abs_p.get_base_dir()
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(abs_p, st) != OK:
		_glb_cache[res_path] = null
		return null
	preload("res://krator/glb_tex_share.gd").share_file(st, abs_p)
	var root := doc.generate_scene(st) as Node3D
	if root != null:
		RsFaunaSites._upgrade_glossy_eyes_recursive(root)
	_glb_cache[res_path] = root
	return root


func _find_dry_spot(sampler: RefCounted, cx: float, cz: float, search_r: float, max_slope: float, seed_i: int) -> Vector3:
	var bx: Vector4 = sampler.get("core_box")
	for step_i: int in range(30):
		var wx := cx
		var wz := cz
		if step_i > 0:
			var a := float(step_i) * 2.39996 + float(seed_i % 23) * 0.31
			var rr := search_r * sqrt(float(step_i) / 30.0)
			wx = clampf(cx + cos(a) * rr, bx.x + 20.0, bx.z - 20.0)
			wz = clampf(cz + sin(a) * rr, bx.y + 20.0, bx.w - 20.0)
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		if not is_finite(gh) or (wh > -8500.0 and gh < wh + 0.38):
			continue
		var h_e := float(sampler.call("terrain_h", clampf(wx + 3.0, bx.x + 4.0, bx.z - 4.0), wz))
		var h_n := float(sampler.call("terrain_h", wx, clampf(wz + 3.0, bx.y + 4.0, bx.w - 4.0)))
		if maxf(absf(h_e - gh), absf(h_n - gh)) > max_slope:
			continue
		return Vector3(wx, gh, wz)
	var fbx := clampf(cx, bx.x + 22.0, bx.z - 22.0)
	var fbz := clampf(cz, bx.y + 22.0, bx.w - 22.0)
	return Vector3(fbx, float(sampler.call("terrain_h", fbx, fbz)), fbz)


func populate_station(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	hero_ov: Dictionary,
	cam: Camera3D,
	lib_dir: String,
	tex_fn: Callable,
	stats: Dictionary
) -> void:
	clear_all()
	if not (biome_id in ["copperglacier", "firebliss"]) or parent == null or sampler == null:
		return
	ensure_materials(lib_dir, tex_fn)

	var grp := Node3D.new()
	grp.name = "MvgEndemicAndCalderaFauna"
	parent.add_child(grp)

	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var eye := Vector3(cx, float(sampler.call("terrain_h", cx, cz)) + 4.0, cz + 32.0)
	var tgt := Vector3(cx, eye.y, cz)
	if hero_ov.has("eye") and hero_ov.has("target"):
		eye = hero_ov["eye"]
		tgt = hero_ov["target"]
	elif cam != null:
		eye = cam.global_position
		tgt = eye - cam.global_transform.basis.z * 36.0

	var fwd := Vector2(tgt.x - eye.x, tgt.z - eye.z)
	if fwd.length_squared() < 0.5:
		fwd = Vector2(0.0, -1.0)
	fwd = fwd.normalized()
	var right := Vector2(-fwd.y, fwd.x)
	var focus := Vector2(
		clampf(eye.x + fwd.x * 28.0, bx.x + 28.0, bx.z - 28.0),
		clampf(eye.z + fwd.y * 28.0, bx.y + 28.0, bx.w - 28.0)
	)
	var seed_b := absi((biome_id + ":" + station_id).hash()) % 10000 + 613

	if biome_id == "copperglacier":
		# 1. Signature Endemic `azurite_ice_crawler` (`azurite`, `snout`, `icefield`, plus 2 on `pass` ore ribs)
		var n_crawlers := 5 if station_id in ["azurite", "icefield"] else 3
		for ci: int in range(n_crawlers):
			var c_built := _build_azurite_ice_crawler(seed_b + ci * 29)
			var cn := c_built["root"] as Node3D
			var c_pt := focus + right * ((float(ci) - 1.8) * 6.5) - fwd * (4.0 - float(ci % 2) * 5.0)
			var spot := _find_dry_spot(sampler, c_pt.x, c_pt.y, 24.0, 2.6, seed_b + ci * 17)
			cn.position = spot - Vector3(0.0, 0.01, 0.0)
			cn.rotation.y = float(absi(seed_b + ci * 43) % 628) * 0.01
			grp.add_child(cn)
			_crawlers.append({
				"node": cn,
				"limbs": c_built["limbs"],
				"anchor": spot,
				"rad": 1.6 + 0.5 * float(ci % 3),
				"phase": float(ci) * 1.45,
			})
			species_counts["azurite_ice_crawler"] = int(species_counts.get("azurite_ice_crawler", 0)) + 1

		# 2. Shared Cold-Caldera Neighbors (`opal_tahr`, `frost-trunker`, `bone-eater`)
		if station_id in ["azurite", "snout"]:
			for ti: int in range(4):
				var tahr := _instantiate_opal_tahr()
				if tahr == null:
					continue
				var t_pt := focus + right * (10.0 + float(ti) * 4.5) + fwd * (float(ti % 2) * 6.0)
				var t_spot := _find_dry_spot(sampler, t_pt.x, t_pt.y, 28.0, 3.2, seed_b + 100 + ti)
				tahr.position = t_spot - Vector3(0.0, 0.03, 0.0)
				tahr.rotation.y = float((ti * 137) % 628) * 0.01
				grp.add_child(tahr)
				_walkers.append({"node": tahr, "anchor": t_spot, "rad": 2.5, "phase": float(ti) * 1.8, "speed": 0.30})
				species_counts["opal_tahr"] = int(species_counts.get("opal_tahr", 0)) + 1

		if station_id in ["snout", "pass"]:
			for fi: int in range(3):
				var trk := RsFaunaSites._instantiate_vloader_fauna("frost-trunker")
				if trk == null:
					continue
				trk.set_meta("species", "frost-trunker")
				var f_pt := focus - right * (9.0 + float(fi) * 5.5) + fwd * (6.0 + float(fi % 2) * 5.0)
				var f_spot := _find_dry_spot(sampler, f_pt.x, f_pt.y, 32.0, 2.2, seed_b + 200 + fi)
				trk.position = f_spot - Vector3(0.0, 0.04, 0.0)
				trk.rotation.y = float((fi * 193) % 628) * 0.01
				grp.add_child(trk)
				_walkers.append({"node": trk, "anchor": f_spot, "rad": 2.8, "phase": float(fi) * 2.1, "speed": 0.22})
				species_counts["frost-trunker"] = int(species_counts.get("frost-trunker", 0)) + 1

		for bi: int in range(2):
			var be := RsFaunaSites._instantiate_vloader_fauna("bone-eater")
			if be == null:
				continue
			be.set_meta("species", "bone-eater")
			var b_spot := _find_dry_spot(sampler, focus.x, focus.y, 30.0, 4.0, seed_b + 300 + bi)
			var fly_c := Vector3(b_spot.x, b_spot.y + 15.0 + float(bi) * 4.0, b_spot.z)
			be.position = fly_c
			grp.add_child(be)
			_flyers.append({"node": be, "center": fly_c, "rad": 18.0 + float(bi) * 5.0, "ang": float(bi) * 2.7, "omega": 0.22})
			species_counts["bone-eater"] = int(species_counts.get("bone-eater", 0)) + 1

		# Grounded Cu-skarn ore & fleece cache on `azurite` / `snout`
		if station_id in ["azurite", "snout"]:
			var c_spot := _find_dry_spot(sampler, focus.x - right.x * 11.0, focus.y - right.y * 11.0, 24.0, 1.6, seed_b + 401)
			var pl := MeshInstance3D.new()
			pl.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(2.2, 0.34, 1.7), 0.09, _mats["skarn_rock"], seed_b + 403)
			pl.position = c_spot - Vector3(0.0, 0.14, 0.0)
			grp.add_child(pl)
			var cg_paths := [
				"res://data/props/trade/copper_ingot_oxhide_stack.glb",
				"res://data/props/trade/qiviut_fleece_bale.glb",
			]
			for cgi: int in cg_paths.size():
				var tpl := _load_glb_template(cg_paths[cgi])
				if tpl != null:
					var inst := tpl.duplicate() as Node3D
					inst.position = c_spot + Vector3(-0.42 + float(cgi) * 0.84, 0.02, 0.0)
					inst.rotation.y = float(cgi) * 0.65
					grp.add_child(inst)
					trade_placed += 1

	elif biome_id == "firebliss":
		# 1. Signature Endemic `firebliss_char_salamander` on warm sinter/tarn stations (`east`, `vale`, `glen`)
		if station_id in ["east", "vale", "glen"]:
			for si_s: int in range(4):
				var s_built := _build_firebliss_char_salamander(seed_b + si_s * 31)
				var sn := s_built["root"] as Node3D
				var s_pt := focus + right * ((float(si_s) - 1.5) * 6.0) - fwd * (5.0 - float(si_s % 2) * 4.0)
				var s_spot := _find_dry_spot(sampler, s_pt.x, s_pt.y, 24.0, 2.0, seed_b + si_s * 23)
				sn.position = s_spot - Vector3(0.0, 0.01, 0.0)
				sn.rotation.y = float(absi(seed_b + si_s * 59) % 628) * 0.01
				grp.add_child(sn)
				_salamanders.append({
					"node": sn,
					"tail": s_built["tail"],
					"anchor": s_spot,
					"rad": 1.4 + 0.4 * float(si_s % 2),
					"phase": float(si_s) * 1.6,
				})
				species_counts["firebliss_char_salamander"] = int(species_counts.get("firebliss_char_salamander", 0)) + 1

		# 2. Shared Volcanic-Tarn Guild (`ash-goat`, `cinder-crawler`, `steam-newt`, `thin-air-kite`)
		if station_id != "glass":
			var fb_ground := [
				["ash-goat", 3],
				["cinder-crawler", 3],
			]
			if station_id in ["vale", "glen", "east"]:
				fb_ground.append(["steam-newt", 3])
			for gi: int in fb_ground.size():
				var g_key := str(fb_ground[gi][0])
				var g_cnt := int(fb_ground[gi][1])
				for k_i: int in range(g_cnt):
					var fn_g := RsFaunaSites._instantiate_vloader_fauna(g_key)
					if fn_g == null:
						continue
					fn_g.set_meta("species", g_key)
					var g_pt := focus + right * ((float(gi) - 1.0) * 13.0 + float(k_i) * 3.5) + fwd * (4.0 + float(k_i % 2) * 6.0)
					var g_spot := _find_dry_spot(sampler, g_pt.x, g_pt.y, 30.0, 2.8, seed_b + 500 + gi * 31 + k_i)
					fn_g.position = g_spot - Vector3(0.0, 0.03, 0.0)
					fn_g.rotation.y = float(((gi * 3 + k_i) * 151) % 628) * 0.01
					grp.add_child(fn_g)
					_walkers.append({"node": fn_g, "anchor": g_spot, "rad": 2.4, "phase": float(k_i) * 1.9 + float(gi), "speed": 0.34})
					species_counts[g_key] = int(species_counts.get(g_key, 0)) + 1

		var n_kites := 3 if station_id == "glass" else 2
		for ki: int in range(n_kites):
			var kite := RsFaunaSites._instantiate_vloader_fauna("thin-air-kite")
			if kite == null:
				continue
			kite.set_meta("species", "thin-air-kite")
			var k_spot := _find_dry_spot(sampler, focus.x, focus.y, 34.0, 4.5, seed_b + 700 + ki)
			var agl_k := (22.0 if station_id == "glass" else 15.0) + float(ki) * 3.5
			var fly_k := Vector3(k_spot.x, k_spot.y + agl_k, k_spot.z)
			kite.position = fly_k
			grp.add_child(kite)
			_flyers.append({"node": kite, "center": fly_k, "rad": 17.0 + float(ki) * 4.5, "ang": float(ki) * 2.2, "omega": 0.25})
			species_counts["thin-air-kite"] = int(species_counts.get("thin-air-kite", 0)) + 1

	var tot := 0
	for cnt_v: Variant in species_counts.values():
		tot += int(cnt_v)
	stats["fauna_total"] = tot
	stats["fauna_species"] = species_counts.size()
	stats["species_counts"] = species_counts.duplicate()
	stats["trade_cargo_placed"] = trade_placed


func step_all(dt: float, sampler: RefCounted) -> void:
	_clock += dt
	for w_v: Variant in _walkers:
		var w: Dictionary = w_v
		var nd := w["node"] as Node3D
		if nd == null or not is_instance_valid(nd):
			continue
		var anc: Vector3 = w["anchor"]
		var r := float(w["rad"])
		var ph := _clock * float(w["speed"]) * 0.36 + float(w["phase"])
		var nx := anc.x + cos(ph) * r
		var nz := anc.z + sin(ph * 0.84) * r
		var ny := anc.y
		if sampler != null:
			var gh := float(sampler.call("terrain_h", nx, nz))
			var wh := float(sampler.call("water_h", nx, nz))
			if wh <= -8500.0 or gh >= wh + 0.30:
				ny = gh - 0.03
		nd.position = Vector3(nx, ny, nz)
		nd.rotation.y = atan2(-sin(ph) * r, cos(ph * 0.84) * 0.84 * r)

	for cr_v: Variant in _crawlers:
		var cr: Dictionary = cr_v
		var cn := cr["node"] as Node3D
		if cn == null or not is_instance_valid(cn):
			continue
		var anc_c: Vector3 = cr["anchor"]
		var rc := float(cr["rad"])
		var ph_c := _clock * 0.28 + float(cr["phase"])
		var ncx := anc_c.x + cos(ph_c) * rc
		var ncz := anc_c.z + sin(ph_c * 0.86) * rc
		var ncy := anc_c.y
		if sampler != null:
			var ghc := float(sampler.call("terrain_h", ncx, ncz))
			var whc := float(sampler.call("water_h", ncx, ncz))
			if whc <= -8500.0 or ghc >= whc + 0.25:
				ncy = ghc - 0.01
		cn.position = Vector3(ncx, ncy, ncz)
		cn.rotation.y = atan2(-sin(ph_c) * rc, cos(ph_c * 0.86) * 0.86 * rc)
		var limbs: Array = cr["limbs"]
		for li: int in limbs.size():
			var lp := limbs[li] as Node3D
			if lp != null:
				var sgn := 1.0 if (li % 2 == 0) else -1.0
				lp.rotation.y = sin(_clock * 4.4 + float(li) * 1.1) * 0.18 * sgn

	for sl_v: Variant in _salamanders:
		var sl: Dictionary = sl_v
		var sn := sl["node"] as Node3D
		if sn == null or not is_instance_valid(sn):
			continue
		var anc_s: Vector3 = sl["anchor"]
		var rs := float(sl["rad"])
		var ph_s := _clock * 0.20 + float(sl["phase"])
		var nsx := anc_s.x + cos(ph_s) * rs
		var nsz := anc_s.z + sin(ph_s * 0.82) * rs
		var nsy := anc_s.y
		if sampler != null:
			var ghs := float(sampler.call("terrain_h", nsx, nsz))
			var whs := float(sampler.call("water_h", nsx, nsz))
			if whs <= -8500.0 or ghs >= whs + 0.20:
				nsy = ghs - 0.01
		sn.position = Vector3(nsx, nsy, nsz)
		sn.rotation.y = atan2(-sin(ph_s) * rs, cos(ph_s * 0.82) * 0.82 * rs)
		var tl := sl["tail"] as Node3D
		if tl != null:
			tl.rotation.y = sin(_clock * 2.8 + float(sl["phase"])) * 0.24

	for f_v: Variant in _flyers:
		var f: Dictionary = f_v
		var fn := f["node"] as Node3D
		if fn == null or not is_instance_valid(fn):
			continue
		var ang := float(f["ang"]) + float(f["omega"]) * dt
		f["ang"] = ang
		var c: Vector3 = f["center"]
		var rf := float(f["rad"])
		fn.position = Vector3(c.x + cos(ang) * rf, c.y + sin(ang * 1.8) * 1.3, c.z + sin(ang) * rf)
		fn.rotation.y = atan2(-sin(ang), cos(ang))
		fn.rotation.z = -0.15
