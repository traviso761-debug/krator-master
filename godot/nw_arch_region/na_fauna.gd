extends RefCounted
## Godot-Native Watertight `OrganicLoft` Matte-Hide Animated Fauna across the 4 Coherent NW
## Biogeological Biomes (`arch`, `steaming-seamounts`, `drownlands`, `arcflow`)
## (`godot/nw_arch_region/na_fauna.gd`).
##
## Guarantees:
##   - `roughness >= 0.82`, `clearcoat_enabled = false`, strictly `0` bioluminescence on all hides
##   - Glossy dark 3D eyes (`roughness = 0.03`, `is_fauna_eye = true`)
##   - Exact regional hexapod / native clade ratios:
##       * `arch` & `steaming-seamounts`: `9 / 12 = 75%` native 6-limbed hexapods (`verdigris_browser`,
##         `seam_wader`, `hollow_waiter`, `ash_brooder` nesting on `55-62 C` warm patches, `stack_crawler`)
##       * `drownlands`: `4 / 12 = 33.3%` native 6-limbed `chelahexapod` + `8 / 12 = 66.7%` marine/avian
##         (`brucitesnail`, `clickporpoise`, `shoaldugong`, `leviathancalf`, `snagbooby`)
##       * `arcflow`: `4 / 12 = 33.3%` native Carnelian (`silicagrazer` 6-limbed hexapod on `Mg/Ca > 8`
##         zones + buoyant `belldrifter` ruby medusoid aerostats) + `8 / 12 = 66.7%` Earth (`koskiotter`,
##         `nevacrane`, `klintfalcon`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const NaSharedFlora := preload("res://nw_arch_region/na_shared_flora.gd")

const HEXAPOD_SPECIES: Array[String] = [
	"verdigris_browser", "seam_wader", "hollow_waiter", "ash_brooder",
	"stack_crawler", "chelahexapod", "silicagrazer",
]

const CARNELIAN_NATIVE_SPECIES: Array[String] = [
	"silicagrazer", "belldrifter",
]

var _mats: Dictionary = {}
var _eye_mat: StandardMaterial3D = null
var _walkers: Array[Dictionary] = []
var _flyers: Array[Dictionary] = []
var _swimmers: Array[Dictionary] = []
var _clock: float = 0.0


func clear_state() -> void:
	_walkers.clear()
	_flyers.clear()
	_swimmers.clear()


func ensure_materials(repo: String, tf: Callable) -> void:
	if not _mats.is_empty():
		return
	var lib := repo + "/core/materials/library/"
	_mats["chitin_teal"] = _make_matte_hide(lib + "organic.chitin", Color(0.20, 0.52, 0.46), 0.84, tf)
	_mats["chitin_ash"] = _make_matte_hide(lib + "organic.chitin", Color(0.24, 0.22, 0.22), 0.86, tf)
	_mats["chitin_brucite"] = _make_matte_hide(lib + "rock.marble.white", Color(0.80, 0.84, 0.82), 0.84, tf)
	_mats["chitin_carnelian"] = _make_matte_hide(lib + "organic.chitin", Color(0.68, 0.16, 0.22), 0.84, tf)
	_mats["pleat_ruby"] = _make_matte_hide(lib + "organic.pleat.skin", Color(0.82, 0.22, 0.28), 0.84, tf)
	_mats["marine_slate"] = _make_matte_hide(lib + "skin.marine", Color(0.32, 0.38, 0.42), 0.84, tf)
	_mats["marine_dugong"] = _make_matte_hide(lib + "skin.marine.b", Color(0.46, 0.44, 0.40), 0.85, tf)
	_mats["fur_otter"] = _make_matte_hide(lib + "fur.yak", Color(0.38, 0.28, 0.20), 0.87, tf)
	_mats["plumage_white"] = _make_matte_hide(lib + "wool.fleece.soft", Color(0.86, 0.86, 0.84), 0.85, tf)
	_mats["plumage_slate"] = _make_matte_hide(lib + "wool.fleece.soft", Color(0.42, 0.46, 0.50), 0.85, tf)
	_mats["shell_chalk"] = _make_matte_hide(lib + "bone.horn", Color(0.84, 0.82, 0.76), 0.82, tf)

	_eye_mat = StandardMaterial3D.new()
	_eye_mat.albedo_color = Color(0.04, 0.04, 0.05)
	_eye_mat.roughness = 0.03
	_eye_mat.metallic = 0.04
	_eye_mat.metallic_specular = 0.76
	_eye_mat.clearcoat_enabled = false
	_eye_mat.emission_enabled = false


static func _make_matte_hide(lib_dir: String, tint: Color, rgh: float, tf: Callable) -> StandardMaterial3D:
	var m := OhSereneFauna.make_pbr(lib_dir, tf, tint, maxf(rgh, 0.82), 0.0, Vector3(2.2, 2.2, 2.2), false)
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = maxf(m.roughness, 0.82)
	m.metallic = 0.0
	m.metallic_specular = 0.10
	m.clearcoat_enabled = false
	m.emission_enabled = false
	return m


func _add_eyes(parent: Node3D, head_pos: Vector3, sep_x: float, eye_r: float) -> void:
	var sph := SphereMesh.new()
	sph.radius = eye_r
	sph.height = eye_r * 2.0
	sph.radial_segments = 8
	sph.rings = 5
	for sgn: float in [-1.0, 1.0]:
		var emi := MeshInstance3D.new()
		emi.name = "NaEyeL" if sgn < 0.0 else "NaEyeR"
		emi.mesh = sph
		emi.material_override = _eye_mat
		emi.position = head_pos + Vector3(sgn * sep_x, 0.0, 0.0)
		emi.set_meta("is_fauna_eye", true)
		parent.add_child(emi)


func _build_creature(sp: String, idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "NaFauna_%s_%d" % [sp, idx]
	var is_hex := HEXAPOD_SPECIES.has(sp)
	root.set_meta("species", sp)
	root.set_meta("is_hexapod", is_hex)
	root.set_meta("is_native_clade", is_hex or CARNELIAN_NATIVE_SPECIES.has(sp))

	if is_hex:
		# 1. NATIVE 6-LIMBED VERTEBRATE-GRADE HEXAPODS (`verdigris_browser`, `seam_wader`, `hollow_waiter`,
		#    `ash_brooder`, `stack_crawler`, `chelahexapod`, `silicagrazer`) — strictly 6 continuous welded limbs!
		var is_wader := (sp == "seam_wader")
		var is_brooder := (sp == "ash_brooder")
		var is_chela := (sp == "chelahexapod")
		var is_silica := (sp == "silicagrazer")
		var is_stack := (sp == "stack_crawler")

		var h0 := 1.18 if is_wader else (0.52 if is_brooder else (0.44 if (is_chela or is_stack) else 0.78))
		var ln := 0.72 if is_wader else (0.68 if is_brooder else (0.58 if is_chela else 0.84))
		var wid := 0.24 if is_wader else (0.36 if is_brooder else (0.30 if is_chela else 0.32))
		var m_hex: Material = _mats["chitin_carnelian"] if is_silica else (_mats["chitin_ash"] if (is_brooder or sp == "hollow_waiter") else (_mats["chitin_brucite"] if is_stack else _mats["chitin_teal"]))
		var cd := Color(0.92, 0.90, 0.88)
		var cv := Color(0.70, 0.68, 0.66)

		var body := OrganicLoft.loft_organic_body([
			[Vector3(0, h0 * 0.88, -ln), wid * 0.58, wid * 0.52, wid * 0.58, cd, cv],
			[Vector3(0, h0, -ln * 0.25), wid * 1.05, wid * 0.86, wid, cd, cv],
			[Vector3(0, h0 * 1.05, ln * 0.45), wid, wid * 0.88, wid, cd, cv],
			[Vector3(0, h0 * 1.16, ln * 0.96), wid * 0.56, wid * 0.54, wid * 0.56, cd, cv],
			[Vector3(0, h0 * 1.10, ln * 1.24), wid * 0.32, wid * 0.30, wid * 0.32, cd.darkened(0.15), cv],
		], m_hex, 16, 2)
		body.name = "HexapodCarapace"
		root.add_child(body)
		_add_eyes(root, Vector3(0, h0 * 1.17, ln * 1.08), wid * 0.38, maxf(0.018, wid * 0.11))

		# 6 welded jointed legs (`3` pairs) firmly planted on `y = 0.0`!
		for pair_i: int in range(3):
			var z_leg := lerpf(-ln * 0.62, ln * 0.54, float(pair_i) / 2.0)
			for sgn_l: float in [-1.0, 1.0]:
				var knee_x := sgn_l * (wid * 1.48)
				var foot_x := sgn_l * (wid * 1.24)
				var limb := OrganicLoft.build_continuous_limb(
					root,
					[
						Vector3(sgn_l * wid * 0.66, h0 * 0.88, z_leg),
						Vector3(knee_x, h0 * 0.52, z_leg + 0.04),
						Vector3(foot_x, 0.0, z_leg),
					],
					[wid * 0.26, wid * 0.18, wid * 0.12],
					[cd, cd, cd.darkened(0.24)],
					m_hex, 7, 2
				)
				limb.set_meta("is_hexapod_leg", true)

		if is_chela:
			# Forward pincer chelae on `chelahexapod`
			for sgn_c: float in [-1.0, 1.0]:
				OrganicLoft.build_continuous_limb(
					root,
					[Vector3(sgn_c * wid * 0.45, h0 * 1.02, ln * 0.82), Vector3(sgn_c * wid * 0.88, h0 * 0.92, ln * 1.38)],
					[wid * 0.20, wid * 0.26],
					[cd, cd],
					m_hex, 7, 1
				)
		return root

	if sp == "belldrifter":
		# 2. CARNELIAN BUOYANT MEDUSOID AEROSTAT (`belldrifter` on `arcflow` — matte ruby gas-bell + 6 trailing tendrils)
		var m_bell: Material = _mats["pleat_ruby"]
		var cd2 := Color(0.96, 0.88, 0.88)
		var cv2 := Color(0.76, 0.66, 0.68)
		var bell := OrganicLoft.loft_organic_body([
			[Vector3(0, 0.0, 0), 0.72, 0.20, 0.72, cv2, cv2],
			[Vector3(0, 0.45, 0), 0.95, 0.42, 0.95, cd2, cv2],
			[Vector3(0, 0.95, 0), 0.78, 0.36, 0.78, cd2, cd2],
			[Vector3(0, 1.28, 0), 0.28, 0.18, 0.28, cd2, cd2],
		], m_bell, 16, 2)
		bell.name = "MedusoidGasBell"
		root.add_child(bell)
		_add_eyes(root, Vector3(0, 0.36, 0.74), 0.24, 0.028)
		for ti: int in range(6):
			var ta := float(ti) * TAU / 6.0
			OrganicLoft.build_continuous_limb(
				root,
				[
					Vector3(cos(ta) * 0.56, 0.08, sin(ta) * 0.56),
					Vector3(cos(ta) * 0.64, -0.65, sin(ta) * 0.64 - 0.15),
					Vector3(cos(ta) * 0.48, -1.45, sin(ta) * 0.48 - 0.32),
				],
				[0.075, 0.045, 0.02],
				[cd2, cv2, cv2],
				_mats["chitin_carnelian"] as Material, 6, 1
			)
		return root

	if sp == "brucitesnail":
		# 3. CHALK-SHELLED BRUCITE GASTROPOD (`brucitesnail` on `drownlands`)
		var foot := OrganicLoft.loft_organic_body([
			[Vector3(0, 0.08, -0.36), 0.18, 0.10, 0.18, Color.WHITE, Color(0.8, 0.8, 0.8)],
			[Vector3(0, 0.12, 0.0), 0.26, 0.14, 0.26, Color.WHITE, Color(0.8, 0.8, 0.8)],
			[Vector3(0, 0.14, 0.38), 0.16, 0.12, 0.16, Color.WHITE, Color(0.8, 0.8, 0.8)],
		], _mats["marine_dugong"] as Material, 12, 1)
		root.add_child(foot)
		var shell := OrganicLoft.loft_organic_body([
			[Vector3(0, 0.18, -0.05), 0.30, 0.24, 0.30, Color.WHITE, Color(0.86, 0.86, 0.84)],
			[Vector3(-0.04, 0.48, -0.14), 0.20, 0.20, 0.20, Color.WHITE, Color.WHITE],
			[Vector3(-0.08, 0.72, -0.22), 0.08, 0.12, 0.08, Color.WHITE, Color.WHITE],
		], _mats["shell_chalk"] as Material, 12, 1)
		root.add_child(shell)
		_add_eyes(root, Vector3(0, 0.22, 0.38), 0.10, 0.016)
		return root

	if sp in ["clickporpoise", "shoaldugong", "leviathancalf"]:
		# 4. EARTH MARINE MAMMAL SWIMMERS (`clickporpoise`, `shoaldugong`, `leviathancalf`)
		var sc_m := 2.25 if sp == "leviathancalf" else (1.28 if sp == "shoaldugong" else 1.0)
		var m_sw: Material = _mats["marine_dugong"] if sp == "shoaldugong" else _mats["marine_slate"]
		var cd3 := Color(0.92, 0.92, 0.94)
		var cv3 := Color(0.76, 0.78, 0.80)
		var torso := OrganicLoft.loft_organic_body([
			[Vector3(0, 0, -1.25 * sc_m), 0.12 * sc_m, 0.10 * sc_m, 0.12 * sc_m, cd3, cv3],
			[Vector3(0, 0.04 * sc_m, -0.45 * sc_m), 0.32 * sc_m, 0.30 * sc_m, 0.32 * sc_m, cd3, cv3],
			[Vector3(0, 0.06 * sc_m, 0.35 * sc_m), 0.38 * sc_m, 0.36 * sc_m, 0.38 * sc_m, cd3, cv3],
			[Vector3(0, 0.02 * sc_m, 0.98 * sc_m), 0.20 * sc_m, 0.18 * sc_m, 0.20 * sc_m, cd3, cv3],
		], m_sw, 16, 2)
		root.add_child(torso)
		_add_eyes(root, Vector3(0, 0.06 * sc_m, 0.84 * sc_m), 0.16 * sc_m, 0.022 * sc_m)
		# Flukes & pectoral flippers
		for sgn_f: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(
				root,
				[Vector3(sgn_f * 0.26 * sc_m, -0.06 * sc_m, 0.34 * sc_m), Vector3(sgn_f * 0.68 * sc_m, -0.22 * sc_m, 0.12 * sc_m)],
				[0.12 * sc_m, 0.04 * sc_m],
				[cd3, cv3],
				m_sw, 7, 1
			)
			OrganicLoft.build_continuous_limb(
				root,
				[Vector3(0, 0, -1.18 * sc_m), Vector3(sgn_f * 0.44 * sc_m, 0.02 * sc_m, -1.42 * sc_m)],
				[0.10 * sc_m, 0.03 * sc_m],
				[cd3, cv3],
				m_sw, 6, 1
			)
		return root

	if sp == "koskiotter":
		# 5. SLEEK RIVER OTTER (`koskiotter` on `arcflow`)
		var m_ot: Material = _mats["fur_otter"]
		var cd4 := Color(0.90, 0.86, 0.82)
		var cv4 := Color(0.72, 0.68, 0.64)
		var obody := OrganicLoft.loft_organic_body([
			[Vector3(0, 0.18, -0.78), 0.08, 0.07, 0.08, cd4, cv4],
			[Vector3(0, 0.24, -0.32), 0.16, 0.15, 0.16, cd4, cv4],
			[Vector3(0, 0.26, 0.24), 0.17, 0.16, 0.17, cd4, cv4],
			[Vector3(0, 0.32, 0.56), 0.12, 0.11, 0.12, cd4, cv4],
		], m_ot, 14, 2)
		root.add_child(obody)
		_add_eyes(root, Vector3(0, 0.34, 0.54), 0.08, 0.016)
		for lp_o: Array in [[-0.12, 0.22], [0.12, 0.22], [-0.12, -0.28], [0.12, -0.28]]:
			OrganicLoft.build_continuous_limb(
				root,
				[Vector3(lp_o[0], 0.20, lp_o[1]), Vector3(lp_o[0], 0.0, lp_o[1])],
				[0.065, 0.045],
				[cd4, cd4.darkened(0.2)],
				m_ot, 6, 1
			)
		return root

	if sp == "nevacrane":
		# 6. TALL WADING FEN CRANE (`nevacrane` on `arcflow`)
		var m_cr: Material = _mats["plumage_white"]
		var cd5 := Color(0.94, 0.94, 0.96)
		var cv5 := Color(0.78, 0.80, 0.82)
		var cbody := OrganicLoft.loft_organic_body([
			[Vector3(0, 0.86, -0.34), 0.14, 0.14, 0.14, cv5, cv5],
			[Vector3(0, 0.92, 0.0), 0.22, 0.24, 0.22, cd5, cv5],
			[Vector3(0, 1.38, 0.28), 0.08, 0.08, 0.08, cd5, cd5],
			[Vector3(0, 1.48, 0.44), 0.07, 0.07, 0.07, Color(0.84, 0.24, 0.24), cd5],
			[Vector3(0, 1.44, 0.66), 0.025, 0.025, 0.025, cv5, cv5],
		], m_cr, 14, 2)
		root.add_child(cbody)
		_add_eyes(root, Vector3(0, 1.48, 0.46), 0.055, 0.015)
		for sgn_cr: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(
				root,
				[Vector3(sgn_cr * 0.10, 0.84, 0.0), Vector3(sgn_cr * 0.10, 0.42, -0.03), Vector3(sgn_cr * 0.10, 0.0, 0.0)],
				[0.055, 0.035, 0.028],
				[cv5, cv5, cv5.darkened(0.3)],
				_mats["plumage_slate"] as Material, 6, 1
			)
		return root

	# 7. SOARING SEABIRDS & RAPTORS (`cove_booby`, `snagbooby`, `klintfalcon`)
	var m_bd: Material = _mats["plumage_slate"] if sp == "klintfalcon" else _mats["plumage_white"]
	var cd6 := Color(0.95, 0.95, 0.96)
	var cv6 := Color(0.76, 0.78, 0.80)
	var bbody := OrganicLoft.loft_organic_body([
		[Vector3(0, 0, -0.46), 0.08, 0.06, 0.08, cv6, cv6],
		[Vector3(0, 0.02, 0.0), 0.16, 0.15, 0.16, cd6, cv6],
		[Vector3(0, 0.05, 0.36), 0.10, 0.10, 0.10, cd6, cd6],
		[Vector3(0, 0.03, 0.56), 0.03, 0.03, 0.03, Color(0.84, 0.68, 0.24), cv6],
	], m_bd, 12, 2)
	root.add_child(bbody)
	_add_eyes(root, Vector3(0, 0.06, 0.38), 0.075, 0.015)
	for sgn_w: float in [-1.0, 1.0]:
		var wing := Node3D.new()
		wing.name = "WingL" if sgn_w < 0.0 else "WingR"
		OrganicLoft.build_continuous_limb(
			wing,
			[Vector3(sgn_w * 0.12, 0.03, 0.04), Vector3(sgn_w * 0.62, 0.08, 0.02), Vector3(sgn_w * 1.18, 0.04, -0.10)],
			[0.10, 0.07, 0.025],
			[cd6, cd6, cv6.darkened(0.25)],
			m_bd, 7, 1
		)
		root.add_child(wing)
	return root


func populate_station_fauna(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	repo: String,
	tf: Callable
) -> Dictionary:
	clear_state()
	ensure_materials(repo, tf)

	var holder := Node3D.new()
	holder.name = "NaRegionalFauna"
	parent.add_child(holder)

	var rng := KRand.Stream.new(0x4E41464E + (biome_id + "/" + station_id).hash())
	var roster: Array[String] = []
	match biome_id:
		"arch":
			# 9 native 6-limbed hexapods + 3 coastal birds = 75.0% hexapods!
			if station_id == "confluence":
				roster = ["seam_wader", "seam_wader", "seam_wader", "verdigris_browser", "verdigris_browser", "verdigris_browser", "stack_crawler", "stack_crawler", "hollow_waiter", "cove_booby", "cove_booby", "cove_booby"]
			elif station_id == "sound":
				roster = ["hollow_waiter", "hollow_waiter", "hollow_waiter", "stack_crawler", "stack_crawler", "stack_crawler", "verdigris_browser", "verdigris_browser", "seam_wader", "cove_booby", "cove_booby", "cove_booby"]
			else:
				roster = ["verdigris_browser", "verdigris_browser", "verdigris_browser", "stack_crawler", "stack_crawler", "stack_crawler", "seam_wader", "seam_wader", "hollow_waiter", "cove_booby", "cove_booby", "cove_booby"]
		"steaming-seamounts":
			# 9 native 6-limbed hexapods (led by `ash_brooder` on warm ground!) + 3 seabirds = 75.0% hexapods!
			roster = ["ash_brooder", "ash_brooder", "ash_brooder", "ash_brooder", "stack_crawler", "stack_crawler", "stack_crawler", "seam_wader", "verdigris_browser", "cove_booby", "cove_booby", "cove_booby"]
		"drownlands":
			# 4 native 6-limbed `chelahexapod` + 8 marine/avian = 33.3% hexapods!
			if station_id == "drowned":
				roster = ["chelahexapod", "chelahexapod", "chelahexapod", "chelahexapod", "brucitesnail", "brucitesnail", "shoaldugong", "shoaldugong", "clickporpoise", "snagbooby", "snagbooby", "snagbooby"]
			elif station_id == "shoal":
				roster = ["chelahexapod", "chelahexapod", "chelahexapod", "chelahexapod", "brucitesnail", "clickporpoise", "clickporpoise", "shoaldugong", "leviathancalf", "snagbooby", "snagbooby", "snagbooby"]
			else:
				roster = ["chelahexapod", "chelahexapod", "chelahexapod", "chelahexapod", "brucitesnail", "brucitesnail", "clickporpoise", "shoaldugong", "leviathancalf", "snagbooby", "snagbooby", "snagbooby"]
		"arcflow":
			# 4 native Carnelian (`2` 6-limbed `silicagrazer` + `2` `belldrifter` aerostats) + 8 Earth = 33.3% native Carnelian!
			roster = ["silicagrazer", "silicagrazer", "belldrifter", "belldrifter", "koskiotter", "koskiotter", "koskiotter", "nevacrane", "nevacrane", "klintfalcon", "klintfalcon", "klintfalcon"]

	var species_counts: Dictionary = {}
	var hexapod_count := 0
	var native_clade_count := 0
	var total_spawned := 0

	for idx: int in range(roster.size()):
		var sp := roster[idx]
		var actor := _build_creature(sp, idx)
		var is_flyer := sp in ["cove_booby", "snagbooby", "klintfalcon", "belldrifter"]
		var is_swimmer := sp in ["clickporpoise", "shoaldugong", "leviathancalf"]

		var px := 0.0
		var pz := 0.0
		var py := 0.0
		var wy := -1e9
		if sp == "ash_brooder" and biome_id == "steaming-seamounts" and station_id == "coast":
			# Nest directly on the `55-62 C` warm geothermal black-sand apron at `(-46, 28)`!
			var ba := float(idx) * 1.55 + 0.3
			px = -46.0 + cos(ba) * (4.0 + 4.0 * float(rng.next()))
			pz = 28.0 + sin(ba) * (4.0 + 4.0 * float(rng.next()))
			py = float(sampler.call("terrain_h", px, pz))
		elif sp == "silicagrazer" and biome_id == "arcflow":
			# Place strictly on `Mg/Ca > 8` Carnelian outcrops where present (or high limestone ledge on `klint`)
			var found_c := false
			for _ct: int in range(80):
				var cx0 := (float(rng.next()) * 2.0 - 1.0) * 145.0
				var cz0 := (float(rng.next()) * 2.0 - 1.0) * 145.0
				var cy0 := float(sampler.call("terrain_h", cx0, cz0))
				if station_id == "klint" or NaSharedFlora.is_carnelian_zone(station_id, cx0, cy0, cz0):
					px = cx0
					pz = cz0
					py = cy0
					found_c = true
					break
			if not found_c:
				px = -78.0
				pz = 62.0
				py = float(sampler.call("terrain_h", px, pz))
		elif is_swimmer:
			var found_w := false
			for _wt: int in range(90):
				var wx0 := (float(rng.next()) * 2.0 - 1.0) * 120.0
				var wz0 := (float(rng.next()) * 2.0 - 1.0) * 120.0
				var ty0 := float(sampler.call("terrain_h", wx0, wz0))
				var wl0 := float(sampler.call("water_h", wx0, wz0))
				if wl0 > -1e8 and wl0 - ty0 > (3.5 if sp == "leviathancalf" else 1.1):
					px = wx0
					pz = wz0
					wy = wl0
					py = ty0
					found_w = true
					break
			if not found_w:
				px = -18.0 + float(idx) * 6.0
				pz = 0.0
				py = float(sampler.call("terrain_h", px, pz))
				wy = maxf(0.0, float(sampler.call("water_h", px, pz)))
		else:
			var found_g := false
			for _gt: int in range(90):
				var gx0 := (float(rng.next()) * 2.0 - 1.0) * 125.0
				var gz0 := (float(rng.next()) * 2.0 - 1.0) * 125.0
				if biome_id == "arcflow" and station_id == "auger" and sp in ["koskiotter", "nevacrane"]:
					var oa := float(rng.next()) * TAU
					var orad := 10.0 + 28.0 * float(rng.next())
					gx0 = NaSharedFlora.AUGER_CENTER.x + cos(oa) * orad
					gz0 = NaSharedFlora.AUGER_CENTER.y + sin(oa) * orad
				var gy0 := float(sampler.call("terrain_h", gx0, gz0))
				var gw0 := float(sampler.call("water_h", gx0, gz0))
				if is_flyer or gw0 < -1e8 or gy0 > gw0 + 0.35:
					px = gx0
					pz = gz0
					py = gy0
					wy = gw0
					found_g = true
					break
			if not found_g:
				px = 18.0 * cos(float(idx))
				pz = 18.0 * sin(float(idx))
				py = float(sampler.call("terrain_h", px, pz))

		var yaw0 := float(rng.next()) * TAU
		actor.rotation.y = yaw0
		holder.add_child(actor)

		if is_flyer:
			var agl := (4.8 + 3.2 * float(rng.next())) if sp == "belldrifter" else (16.0 + 11.0 * float(rng.next()))
			var base_y := maxf(py, wy if wy > -1e8 else py) + agl
			actor.position = Vector3(px, base_y, pz)
			_flyers.append({
				"node": actor,
				"cx": px,
				"cz": pz,
				"y": base_y,
				"r": 7.5 if sp == "belldrifter" else 22.0,
				"spd": 0.35 if sp == "belldrifter" else 0.85,
				"ph": float(idx) * 1.3,
				"is_bell": (sp == "belldrifter"),
			})
		elif is_swimmer:
			var swim_y := (wy if wy > -1e8 else 0.0) - (0.85 if sp == "leviathancalf" else 0.35)
			actor.position = Vector3(px, maxf(py + 0.4, swim_y), pz)
			_swimmers.append({
				"node": actor,
				"cx": px,
				"cz": pz,
				"bed_y": py,
				"base_wy": wy if wy > -1e8 else 0.0,
				"sub_m": 0.85 if sp == "leviathancalf" else 0.35,
				"r": 10.0,
				"spd": 0.55,
				"ph": float(idx) * 1.1,
			})
		else:
			actor.position = Vector3(px, py - 0.03, pz)
			_walkers.append({
				"node": actor,
				"cx": px,
				"cz": pz,
				"r": 2.4 if sp == "ash_brooder" else 5.2,
				"spd": 0.48,
				"ph": float(idx) * 1.4,
				"sampler": sampler,
			})

		species_counts[sp] = int(species_counts.get(sp, 0)) + 1
		if bool(actor.get_meta("is_hexapod", false)):
			hexapod_count += 1
		if bool(actor.get_meta("is_native_clade", false)):
			native_clade_count += 1
		total_spawned += 1

	return {
		"total_fauna": total_spawned,
		"hexapod_count": hexapod_count,
		"native_clade_count": native_clade_count,
		"hexapod_ratio": float(hexapod_count) / float(maxi(1, total_spawned)),
		"native_clade_ratio": float(native_clade_count) / float(maxi(1, total_spawned)),
		"species_counts": species_counts,
	}


func tick_fauna(dt: float, sea_offset_m: float = 0.0) -> void:
	_clock += dt
	for fd: Dictionary in _flyers:
		var fn := fd["node"] as Node3D
		if fn == null or not is_instance_valid(fn):
			continue
		var a := _clock * float(fd["spd"]) + float(fd["ph"])
		var rad := float(fd["r"])
		fn.position = Vector3(
			float(fd["cx"]) + cos(a) * rad,
			float(fd["y"]) + sin(_clock * 1.6 + float(fd["ph"])) * (0.65 if bool(fd["is_bell"]) else 1.1),
			float(fd["cz"]) + sin(a) * rad
		)
		fn.rotation.y = atan2(-sin(a), cos(a))
		if not bool(fd["is_bell"]):
			var wl := fn.get_node_or_null("WingL") as Node3D
			var wr := fn.get_node_or_null("WingR") as Node3D
			var flap := sin(_clock * 6.5 + float(fd["ph"])) * 0.34
			if wl != null:
				wl.rotation.z = flap
			if wr != null:
				wr.rotation.z = -flap

	for sd: Dictionary in _swimmers:
		var sn := sd["node"] as Node3D
		if sn == null or not is_instance_valid(sn):
			continue
		var a2 := _clock * float(sd["spd"]) + float(sd["ph"])
		var r2 := float(sd["r"])
		var cur_wy := float(sd["base_wy"]) + sea_offset_m
		var sy := maxf(float(sd["bed_y"]) + 0.35, cur_wy - float(sd["sub_m"]) + 0.18 * sin(_clock * 1.9 + float(sd["ph"])))
		sn.position = Vector3(float(sd["cx"]) + cos(a2) * r2, sy, float(sd["cz"]) + sin(a2) * r2 * 0.65)
		sn.rotation.y = atan2(cos(a2) * 0.65, -sin(a2))

	for wd: Dictionary in _walkers:
		var wn := wd["node"] as Node3D
		if wn == null or not is_instance_valid(wn):
			continue
		var smp: RefCounted = wd["sampler"]
		var a3 := _clock * float(wd["spd"]) + float(wd["ph"])
		var r3 := float(wd["r"])
		var wx := float(wd["cx"]) + cos(a3) * r3
		var wz := float(wd["cz"]) + sin(a3) * r3
		var wy_t := float(smp.call("terrain_h", wx, wz)) if smp != null else wn.position.y
		wn.position = Vector3(wx, wy_t - 0.03 + absf(sin(_clock * 4.5 + float(wd["ph"]))) * 0.04, wz)
		wn.rotation.y = atan2(cos(a3), -sin(a3))
