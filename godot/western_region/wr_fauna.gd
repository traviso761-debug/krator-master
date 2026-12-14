extends RefCounted
## Godot-Native Watertight `OrganicLoft` Matte-Hide Animated Fauna across the 4 Interconnected
## Western Geocultural Biomes (`wouterwall`, `farside`, `crook`, `veiledmountains`)
## (`godot/western_region/wr_fauna.gd`).
##
## Guarantees:
##   - `roughness >= 0.78`, `clearcoat_enabled = false`, `0` bioluminescence on all body/limb hides
##   - Glossy dark 3D eyes (`roughness = 0.03`, `is_fauna_eye = true`)
##   - Exact hexapod counts: `0` on `wouterwall`, `farside`, and `veiledmountains`; `>= 4` (`chordmoth` +
##     `jadebeetle`, 6-limbed) on every `crook` station
##   - Great Hush acoustic turn-back on `crook/head`: `chordmoth` spawns and patrols strictly west of
##     `x = +95.0 m` (`chordmoth_east_violations == 0` at boot and across animation ticks!)

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")

const HUSH_LINE_X: float = 95.0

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
	_mats["fur_brown"] = _make_matte_hide(lib + "fur.camel", Color(0.46, 0.37, 0.28), 0.86, tf)
	_mats["fur_dark"] = _make_matte_hide(lib + "fur.wolf", Color(0.24, 0.19, 0.16), 0.88, tf)
	_mats["fur_snow"] = _make_matte_hide(lib + "fur.wolf", Color(0.76, 0.74, 0.70), 0.85, tf)
	_mats["plumage"] = _make_matte_hide(lib + "fur.boar", Color(0.36, 0.32, 0.28), 0.84, tf)
	_mats["plumage_white"] = _make_matte_hide(lib + "fur.wolf", Color(0.84, 0.83, 0.80), 0.84, tf)
	_mats["horn_bone"] = _make_matte_hide(lib + "bone.horn", Color(0.76, 0.71, 0.62), 0.80, tf)
	_mats["ceph_hide"] = _make_matte_hide(lib + "rock.laterite", Color(0.54, 0.26, 0.22), 0.82, tf)
	_mats["amphib_matte"] = _make_matte_hide(lib + "bark.mossy", Color(0.32, 0.42, 0.28), 0.82, tf)
	_mats["crimson_velvet"] = _make_matte_hide(lib + "rock.laterite", Color(0.58, 0.18, 0.16), 0.82, tf)
	_mats["shell_matte"] = _make_matte_hide(lib + "rock.marble012", Color(0.68, 0.62, 0.54), 0.80, tf)
	_mats["jade_chitin"] = _make_matte_hide(lib + "rock.marble012", Color(0.22, 0.50, 0.38), 0.80, tf)
	_mats["moth_velvet"] = _make_matte_hide(lib + "fur.boar", Color(0.48, 0.42, 0.54), 0.86, tf)
	_mats["salmon_scale"] = _make_matte_hide(lib + "rock.marble012", Color(0.56, 0.34, 0.32), 0.80, tf)

	_eye_mat = StandardMaterial3D.new()
	_eye_mat.albedo_color = Color(0.05, 0.05, 0.06)
	_eye_mat.roughness = 0.03
	_eye_mat.metallic = 0.04
	_eye_mat.metallic_specular = 0.75
	_eye_mat.clearcoat_enabled = false
	_eye_mat.emission_enabled = false


static func _make_matte_hide(lib_dir: String, tint: Color, rgh: float, tf: Callable) -> StandardMaterial3D:
	var m := OhSereneFauna.make_pbr(lib_dir, tf, tint, maxf(rgh, 0.80), 0.0, Vector3(2.2, 2.2, 2.2), false)
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = maxf(m.roughness, 0.80)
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
		emi.name = "WrEyeL" if sgn < 0.0 else "WrEyeR"
		emi.mesh = sph
		emi.material_override = _eye_mat
		emi.position = head_pos + Vector3(sgn * sep_x, 0.0, 0.0)
		emi.set_meta("is_fauna_eye", true)
		parent.add_child(emi)


func _build_creature(sp: String, idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "WrFauna_%s_%d" % [sp, idx]
	var is_hex := sp in ["chordmoth", "jadebeetle"]
	root.set_meta("species", sp)
	root.set_meta("is_hexapod", is_hex)

	# 1. QUADRUPED UNGULATES & CARNIVORES (`scarp_ibex`, `reindeer`, `kelpgoat`, `cragserow`, `veil_elk`, `kamuy_bear`, `outerwall_snow_leopard`, `talus_marmot`)
	if sp in ["scarp_ibex", "reindeer", "kelpgoat", "cragserow", "veil_elk", "kamuy_bear", "outerwall_snow_leopard", "talus_marmot"]:
		var is_bear := (sp == "kamuy_bear")
		var is_marmot := (sp == "talus_marmot")
		var is_cat := (sp == "outerwall_snow_leopard")
		var is_elk := (sp == "veil_elk")
		var h0 := 0.24 if is_marmot else (0.64 if is_cat else (0.98 if is_bear else (1.28 if is_elk else 0.88)))
		var ln := 0.28 if is_marmot else (0.76 if is_cat else (0.95 if is_bear else (1.05 if is_elk else 0.72)))
		var wid := 0.13 if is_marmot else (0.20 if is_cat else (0.44 if is_bear else (0.34 if is_elk else 0.23)))
		var m_hide: Material = _mats["fur_dark"] if (is_bear or sp == "cragserow") else (_mats["fur_snow"] if (is_cat or sp == "kelpgoat") else _mats["fur_brown"])
		var cd := Color(0.88, 0.86, 0.82)
		var cv := Color(0.68, 0.65, 0.60)
		var head_y := h0 * (1.05 if (is_bear or is_marmot or is_cat) else 1.38)
		var head_z := ln * 1.26

		var body := OrganicLoft.loft_organic_body([
			[Vector3(0.0, h0 * 0.92, -ln), wid * 0.72, wid * 0.78, wid * 0.72, cd, cv],
			[Vector3(0.0, h0, -ln * 0.25), wid, wid * 1.12, wid, cd, cv],
			[Vector3(0.0, h0 * 1.04, ln * 0.55), wid * 0.96, wid * 1.14, wid, cd, cv],
			[Vector3(0.0, head_y, ln * 0.98), wid * 0.55, wid * 0.62, wid * 0.55, cd, cv],
			[Vector3(0.0, head_y * 0.97, head_z), wid * 0.34, wid * 0.38, wid * 0.34, cd.darkened(0.16), cv],
		], m_hide, 18, 3)
		root.add_child(body)
		_add_eyes(root, Vector3(0.0, head_y * 1.01, ln * 1.08), wid * 0.42, maxf(0.014, wid * 0.11))

		for lp: Array in [
			[-wid * 0.64, ln * 0.52], [wid * 0.64, ln * 0.52],
			[-wid * 0.64, -ln * 0.70], [wid * 0.64, -ln * 0.70],
		]:
			OrganicLoft.build_continuous_limb(
				root,
				[Vector3(lp[0], h0 * 0.86, lp[1]), Vector3(lp[0], h0 * 0.44, lp[1] - 0.03), Vector3(lp[0], 0.0, lp[1])],
				[wid * 0.36, wid * 0.24, wid * 0.18],
				[cd, cd, cd.darkened(0.25)],
				m_hide, 8, 2
			)

		if is_cat or is_marmot:
			OrganicLoft.build_continuous_limb(
				root,
				[Vector3(0.0, h0 * 0.92, -ln * 0.95), Vector3(0.0, h0 * 0.55, -ln * 1.55), Vector3(0.08, h0 * 0.42, -ln * 1.95)],
				[wid * 0.28, wid * 0.24, wid * 0.18],
				[cd, cd, cd.darkened(0.2)],
				m_hide, 8, 2
			)
		elif sp in ["scarp_ibex", "kelpgoat", "cragserow", "reindeer", "veil_elk"]:
			var h_span := 0.55 if is_elk else (0.38 if sp in ["scarp_ibex", "reindeer"] else 0.22)
			for sgn: float in [-1.0, 1.0]:
				OrganicLoft.build_continuous_limb(
					root,
					[
						Vector3(sgn * wid * 0.22, head_y + wid * 0.32, ln * 1.02),
						Vector3(sgn * (wid * 0.35 + h_span * 0.6), head_y + h_span * 0.85, ln * 0.82),
						Vector3(sgn * (wid * 0.25 + h_span), head_y + h_span * (1.15 if is_elk else 0.55), ln * (0.95 if is_elk else 0.48)),
					],
					[0.042, 0.028, 0.015],
					[Color.WHITE, Color.WHITE, Color.WHITE],
					_mats["horn_bone"], 7, 2
				)

	# 2. FARSIDE TERRESTRIAL LUNG-OCTOPUS (`lungoctopus` — domed mantle + 8 grounded walking arms!)
	elif sp == "lungoctopus":
		var co := Color(0.84, 0.58, 0.52)
		var cv_o := Color(0.66, 0.42, 0.38)
		var mantle := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.62, -0.52), 0.22, 0.24, 0.22, co, cv_o],
			[Vector3(0.0, 0.68, -0.15), 0.38, 0.40, 0.36, co, cv_o],
			[Vector3(0.0, 0.46, 0.24), 0.30, 0.28, 0.30, co, cv_o],
			[Vector3(0.0, 0.32, 0.44), 0.22, 0.20, 0.22, co, cv_o],
		], _mats["ceph_hide"], 16, 3)
		root.add_child(mantle)
		_add_eyes(root, Vector3(0.0, 0.48, 0.34), 0.21, 0.042)
		for ai: int in range(8):
			var ang := float(ai) * TAU / 8.0 + 0.38
			var dir := Vector3(sin(ang), 0.0, cos(ang))
			OrganicLoft.build_continuous_limb(
				root,
				[
					Vector3(dir.x * 0.16, 0.28, 0.26 + dir.z * 0.16),
					Vector3(dir.x * 0.52, 0.12, 0.26 + dir.z * 0.52),
					Vector3(dir.x * 0.92, 0.02, 0.26 + dir.z * 0.92),
				],
				[0.095, 0.058, 0.022],
				[co, co, cv_o],
				_mats["ceph_hide"], 8, 2
			)

	# 3. PELAGIC-TO-LAND GASTROPODS, CHITONS, SLUGS & SALAMANDERS (`strandwhelk`, `seahare`, `bloomslug`, `rockchiton`, `spongechiton`, `mist_slug`, `skarnsalamander`, `crimson_salamander`, `mudfish`)
	elif sp in ["strandwhelk", "seahare", "bloomslug", "rockchiton", "spongechiton", "mist_slug", "skarnsalamander", "crimson_salamander", "mudfish"]:
		var is_sal := sp in ["skarnsalamander", "crimson_salamander", "mudfish"]
		var m_sl: Material = _mats["crimson_velvet"] if sp in ["crimson_salamander", "bloomslug"] else (_mats["shell_matte"] if sp in ["strandwhelk", "rockchiton", "spongechiton"] else _mats["amphib_matte"])
		var cs := Color(0.88, 0.84, 0.78)
		var b_sl := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.09, -0.44), 0.08, 0.07, 0.08, cs, cs * 0.75],
			[Vector3(0.0, 0.16, -0.05), 0.22, 0.18, 0.22, cs, cs * 0.75],
			[Vector3(0.0, 0.14, 0.30), 0.16, 0.14, 0.16, cs, cs * 0.75],
			[Vector3(0.0, 0.11, 0.48), 0.09, 0.08, 0.09, cs, cs * 0.75],
		], m_sl, 14, 3)
		root.add_child(b_sl)
		_add_eyes(root, Vector3(0.0, 0.16, 0.42), 0.07, 0.018)
		if sp == "strandwhelk":
			# Conical spired gastropod shell carried continuously on dorsal mantle!
			OrganicLoft.build_continuous_limb(
				root,
				[Vector3(0.0, 0.18, 0.04), Vector3(0.0, 0.38, -0.14), Vector3(0.0, 0.56, -0.34)],
				[0.21, 0.13, 0.03],
				[cs, cs * 0.9, cs * 0.8],
				_mats["shell_matte"], 10, 2
			)
		elif sp == "bloomslug":
			for ci_b: int in range(6):
				var side_b := -1.0 if (ci_b % 2 == 0) else 1.0
				var zb := -0.22 + float(ci_b) * 0.09
				OrganicLoft.build_continuous_limb(
					root,
					[Vector3(side_b * 0.08, 0.20, zb), Vector3(side_b * 0.22, 0.36, zb - 0.04)],
					[0.045, 0.016], [cs, Color(0.95, 0.65, 0.72)], m_sl, 6, 1
				)
		elif is_sal:
			for lp_s: Array in [[-0.16, 0.20], [0.16, 0.20], [-0.15, -0.22], [0.15, -0.22]]:
				OrganicLoft.build_continuous_limb(
					root,
					[Vector3(lp_s[0] * 0.6, 0.11, lp_s[1]), Vector3(lp_s[0] * 1.25, 0.02, lp_s[1] + 0.04)],
					[0.048, 0.024], [cs, cs * 0.8], m_sl, 6, 1
				)

	# 4. 6-LIMBED CROOK HEXAPODS (`chordmoth`, `jadebeetle`)
	elif is_hex:
		var is_moth := (sp == "chordmoth")
		var m_hx: Material = _mats["moth_velvet"] if is_moth else _mats["jade_chitin"]
		var chx := Color(0.86, 0.84, 0.88)
		var h_y := 0.34 if is_moth else 0.24
		var hx_body := OrganicLoft.loft_organic_body([
			[Vector3(0.0, h_y, -0.46), 0.14, 0.13, 0.14, chx, chx * 0.75],
			[Vector3(0.0, h_y + 0.05, -0.08), 0.24, 0.20, 0.24, chx, chx * 0.75],
			[Vector3(0.0, h_y + 0.03, 0.24), 0.18, 0.16, 0.18, chx, chx * 0.75],
			[Vector3(0.0, h_y, 0.44), 0.11, 0.10, 0.11, chx, chx * 0.75],
		], m_hx, 14, 3)
		root.add_child(hx_body)
		_add_eyes(root, Vector3(0.0, h_y + 0.03, 0.39), 0.085, 0.024)
		# True 6-Limbed Hexapod Thoracic Legs!
		for li_h: int in range(3):
			var zl := -0.18 + float(li_h) * 0.20
			for sgn_h: float in [-1.0, 1.0]:
				OrganicLoft.build_continuous_limb(
					root,
					[
						Vector3(sgn_h * 0.14, h_y, zl),
						Vector3(sgn_h * 0.34, h_y + 0.06, zl + 0.03),
						Vector3(sgn_h * 0.42, 0.0 if not is_moth else (h_y - 0.18), zl),
					],
					[0.042, 0.028, 0.015], [chx, chx, chx * 0.7], m_hx, 6, 2
				)
		if is_moth:
			for sgn_w: float in [-1.0, 1.0]:
				var wing := OrganicLoft.loft_organic_body([
					[Vector3(sgn_w * 0.10, h_y + 0.08, 0.02), 0.05, 0.03, 0.26, chx, chx],
					[Vector3(sgn_w * 0.56, h_y + 0.18, -0.04), 0.04, 0.025, 0.38, Color(0.76, 0.68, 0.84), chx],
					[Vector3(sgn_w * 0.96, h_y + 0.14, -0.14), 0.02, 0.018, 0.18, Color(0.62, 0.56, 0.74), chx],
				], m_hx, 10, 2)
				root.add_child(wing)

	# 5. BIRDS (`slump_lammergeier`, `trench_goose`, `gorgedipper`, `hearthptarmigan`, `oculus_swallow`)
	elif sp in ["slump_lammergeier", "trench_goose", "gorgedipper", "hearthptarmigan", "oculus_swallow"]:
		var is_flyer := sp in ["slump_lammergeier", "oculus_swallow", "gorgedipper"]
		var m_bd: Material = _mats["plumage_white"] if sp == "hearthptarmigan" else _mats["plumage"]
		var sc_b := 1.35 if sp == "slump_lammergeier" else (0.72 if sp in ["trench_goose", "hearthptarmigan"] else 0.48)
		var by0 := 0.0 if is_flyer else 0.34 * sc_b
		var cb := Color(0.88, 0.85, 0.80)
		var b_bd := OrganicLoft.loft_organic_body([
			[Vector3(0.0, by0, -0.45 * sc_b), 0.10 * sc_b, 0.08 * sc_b, 0.10 * sc_b, cb, cb * 0.8],
			[Vector3(0.0, by0 + 0.04 * sc_b, 0.0), 0.22 * sc_b, 0.20 * sc_b, 0.22 * sc_b, cb, cb * 0.8],
			[Vector3(0.0, by0 + 0.16 * sc_b, 0.32 * sc_b), 0.12 * sc_b, 0.12 * sc_b, 0.12 * sc_b, cb, cb * 0.8],
			[Vector3(0.0, by0 + 0.14 * sc_b, 0.50 * sc_b), 0.04 * sc_b, 0.04 * sc_b, 0.04 * sc_b, Color(0.76, 0.58, 0.22), cb],
		], m_bd, 12, 2)
		root.add_child(b_bd)
		_add_eyes(root, Vector3(0.0, by0 + 0.18 * sc_b, 0.36 * sc_b), 0.07 * sc_b, maxf(0.012, 0.022 * sc_b))
		if is_flyer:
			for sgn_f: float in [-1.0, 1.0]:
				OrganicLoft.build_continuous_limb(
					root,
					[
						Vector3(sgn_f * 0.12 * sc_b, by0 + 0.06 * sc_b, 0.04 * sc_b),
						Vector3(sgn_f * 0.72 * sc_b, by0 + 0.14 * sc_b, 0.02 * sc_b),
						Vector3(sgn_f * 1.28 * sc_b, by0 + 0.08 * sc_b, -0.14 * sc_b),
					],
					[0.14 * sc_b, 0.10 * sc_b, 0.03 * sc_b], [cb, cb, cb * 0.75], m_bd, 6, 2
				)
		else:
			for sgn_l: float in [-1.0, 1.0]:
				OrganicLoft.build_continuous_limb(
					root,
					[Vector3(sgn_l * 0.09 * sc_b, by0, 0.0), Vector3(sgn_l * 0.09 * sc_b, 0.0, 0.02)],
					[0.035 * sc_b, 0.022 * sc_b], [Color(0.72, 0.52, 0.20), Color(0.72, 0.52, 0.20)], m_bd, 6, 1
				)

	# 6. SPAWNING VEIL SALMON (`veil_salmon`)
	else:
		var csal := Color(0.86, 0.62, 0.58)
		var fish := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.0, -0.44), 0.03, 0.11, 0.03, csal, Color(0.84, 0.84, 0.86)],
			[Vector3(0.0, 0.0, -0.12), 0.09, 0.16, 0.09, csal, Color(0.84, 0.84, 0.86)],
			[Vector3(0.0, 0.0, 0.20), 0.08, 0.14, 0.08, Color(0.42, 0.52, 0.44), Color(0.84, 0.84, 0.86)],
			[Vector3(0.0, 0.0, 0.42), 0.04, 0.07, 0.04, Color(0.36, 0.46, 0.38), Color(0.80, 0.80, 0.82)],
		], _mats["salmon_scale"], 12, 3)
		root.add_child(fish)
		_add_eyes(root, Vector3(0.0, 0.03, 0.34), 0.045, 0.014)

	return root


func spawn_station_fauna(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted
) -> Dictionary:
	clear_state()
	var grp := Node3D.new()
	grp.name = "WrRegionalFauna"
	parent.add_child(grp)

	var roster: Array = []
	match biome_id:
		"wouterwall":
			roster = [
				["scarp_ibex", 3], ["talus_marmot", 3], ["slump_lammergeier", 2],
				["outerwall_snow_leopard", 1], ["trench_goose", 2], ["reindeer", 2],
			]
		"farside":
			roster = [
				["kelpgoat", 3], ["lungoctopus", 2], ["mudfish", 2],
				["strandwhelk", 2], ["seahare", 2], ["bloomslug", 2], ["rockchiton", 2],
			]
		"crook":
			if station_id == "shore":
				roster = [
					["chordmoth", 3], ["jadebeetle", 2], ["spongechiton", 4],
					["cragserow", 2], ["gorgedipper", 2],
				]
			elif station_id == "wash":
				roster = [
					["chordmoth", 3], ["jadebeetle", 3], ["skarnsalamander", 4],
					["cragserow", 2], ["gorgedipper", 2],
				]
			else: # `head`
				roster = [
					["chordmoth", 4], ["jadebeetle", 2], ["hearthptarmigan", 4],
					["cragserow", 2], ["gorgedipper", 2],
				]
		"veiledmountains":
			roster = [
				["veil_elk", 3], ["kamuy_bear", 2], ["crimson_salamander", 3],
				["mist_slug", 2], ["oculus_swallow", 3], ["veil_salmon", 3],
			]

	var rng := KRand.Stream.new(0x5752464E + (biome_id + "/" + station_id).hash())
	var total_fauna := 0
	var hexapod_count := 0
	var species_counts: Dictionary = {}
	var chordmoth_east_violations := 0

	for entry: Array in roster:
		var sp := str(entry[0])
		var want_n := int(entry[1])
		var is_flyer := sp in ["slump_lammergeier", "oculus_swallow", "gorgedipper", "chordmoth"]
		var is_swimmer := (sp == "veil_salmon")
		var placed := 0

		for _try_i: int in range(want_n * 18):
			if placed >= want_n:
				break
			var px := (rng.next() * 2.0 - 1.0) * 165.0
			var pz := (rng.next() * 2.0 - 1.0) * 165.0

			# Strict Ecological & Acoustic Habitat Zoning!
			if biome_id == "crook":
				if station_id == "head" and sp == "chordmoth":
					# Acoustic `chordmoth` CANNOT cross east of the Great Hush (`x = +95.0 m`)!
					px = -95.0 + rng.next() * 168.0 # strictly `<= +73.0 m` center so patrol radius never crosses `+94.0 m`!
				elif station_id == "head" and sp == "hearthptarmigan":
					px = -38.0 + rng.next() * 116.0
				elif station_id == "shore" and sp == "spongechiton":
					pz = -68.0 + rng.next() * 74.0 # `< +65 m` basalt spray bench
				elif station_id == "shore" and sp == "cragserow":
					pz = 42.0 + rng.next() * 88.0 # `>= +65 m` forested cliff terrace
				elif station_id == "wash" and sp == "skarnsalamander":
					px = -84.0 + rng.next() * 96.0
					pz = -52.0 + rng.next() * 34.0

			var py := float(sampler.call("terrain_h", px, pz))
			var wh := float(sampler.call("water_h", px, pz))

			if is_swimmer:
				if wh < py + 0.18:
					# Fallback to known station stream/tarn coordinates on `veiledmountains`
					if station_id == "hall":
						px = -40.0 + float(placed) * 32.0
						pz = 12.0 * sin(px * 0.018)
					elif station_id == "gorge":
						px = 16.0 + float(placed) * 5.0
						pz = (float(placed) - 1.0) * 4.0
					elif station_id == "kanopi":
						px = 10.0 + float(placed) * 10.0
						pz = (float(placed) - 1.0) * 8.0
					elif station_id == "veilpass":
						px = -30.0 + float(placed) * 28.0
						pz = 4.5 * sin(px * 0.024)
					else:
						px = -28.0 + (float(placed) - 1.0) * 6.0
						pz = -44.0 + (float(placed) - 1.0) * 5.0
					py = float(sampler.call("terrain_h", px, pz))
					wh = maxf(float(sampler.call("water_h", px, pz)), py + 0.25)
			elif not is_flyer:
				if wh > py - 0.08:
					continue
				if biome_id == "crook" and station_id == "shore" and sp == "spongechiton" and py >= 64.5:
					continue

			var node := _build_creature(sp, total_fauna)
			var yaw := rng.next() * TAU
			node.rotation.y = yaw

			if is_flyer:
				var agl := (4.2 + rng.next() * 3.5) if sp == "chordmoth" else (14.0 + rng.next() * 14.0)
				var base_y := maxf(py, wh) + agl
				var orbit_r := (6.5 + rng.next() * 5.5) if sp == "chordmoth" else (16.0 + rng.next() * 12.0)
				if biome_id == "crook" and station_id == "head" and sp == "chordmoth":
					orbit_r = minf(orbit_r, maxf(2.0, (HUSH_LINE_X - 4.0) - px))
				node.position = Vector3(px + orbit_r, base_y, pz)
				if biome_id == "crook" and station_id == "head" and sp == "chordmoth" and node.position.x >= HUSH_LINE_X:
					node.position.x = HUSH_LINE_X - 3.5
				_flyers.append({
					"node": node,
					"species": sp,
					"cx": px,
					"cz": pz,
					"y": base_y,
					"r": orbit_r,
					"om": 0.42 + rng.next() * 0.28,
					"ph": rng.next() * TAU,
					"hush_clamp": (biome_id == "crook" and station_id == "head" and sp == "chordmoth"),
				})
			elif is_swimmer:
				var sy := wh - 0.14
				node.position = Vector3(px, sy, pz)
				_swimmers.append({
					"node": node,
					"cx": px,
					"cz": pz,
					"y": sy,
					"r": 2.4 + rng.next() * 2.2,
					"om": 0.85 + rng.next() * 0.35,
					"ph": rng.next() * TAU,
				})
			else:
				node.position = Vector3(px, py - 0.02, pz)
				_walkers.append({
					"node": node,
					"cx": px,
					"cz": pz,
					"r": 2.2 + rng.next() * 3.4,
					"om": 0.24 + rng.next() * 0.18,
					"ph": rng.next() * TAU,
					"sampler": sampler,
				})

			if biome_id == "crook" and station_id == "head" and sp == "chordmoth" and node.position.x >= HUSH_LINE_X:
				chordmoth_east_violations += 1

			grp.add_child(node)
			placed += 1
			total_fauna += 1
			if bool(node.get_meta("is_hexapod", false)):
				hexapod_count += 1
			species_counts[sp] = int(species_counts.get(sp, 0)) + 1

	return {
		"total_fauna": total_fauna,
		"hexapod_count": hexapod_count,
		"species_counts": species_counts,
		"chordmoth_east_violations": chordmoth_east_violations,
	}


func step_fauna(dt: float) -> int:
	_clock += dt
	var hush_violations := 0

	for f: Dictionary in _flyers:
		var nd := f["node"] as Node3D
		if nd == null or not is_instance_valid(nd):
			continue
		var a := float(f["ph"]) + _clock * float(f["om"])
		var r := float(f["r"])
		var nx := float(f["cx"]) + cos(a) * r
		var nz := float(f["cz"]) + sin(a) * r
		if bool(f["hush_clamp"]) and nx > HUSH_LINE_X - 2.5:
			# Acoustic turn-back at the Great Hush threshold (`x = +95.0 m`)!
			nx = (HUSH_LINE_X - 2.5) - absf(nx - (HUSH_LINE_X - 2.5))
		nd.position = Vector3(nx, float(f["y"]) + 0.45 * sin(a * 2.0), nz)
		nd.rotation.y = atan2(-sin(a), cos(a))
		if bool(f["hush_clamp"]) and nd.position.x >= HUSH_LINE_X:
			hush_violations += 1

	for s: Dictionary in _swimmers:
		var sn := s["node"] as Node3D
		if sn == null or not is_instance_valid(sn):
			continue
		var asw := float(s["ph"]) + _clock * float(s["om"])
		var rsw := float(s["r"])
		var leap := maxf(0.0, sin(asw * 2.3) - 0.72) * 1.4
		sn.position = Vector3(float(s["cx"]) + cos(asw) * rsw, float(s["y"]) + leap, float(s["cz"]) + sin(asw) * rsw * 0.45)
		sn.rotation.y = atan2(-sin(asw) * rsw, cos(asw) * rsw * 0.45)

	for w: Dictionary in _walkers:
		var wn := w["node"] as Node3D
		if wn == null or not is_instance_valid(wn):
			continue
		var smp: RefCounted = w["sampler"]
		var aw := float(w["ph"]) + _clock * float(w["om"])
		var rw := float(w["r"]) * 0.25
		var wx := float(w["cx"]) + cos(aw) * rw
		var wz := float(w["cz"]) + sin(aw) * rw
		var wy := float(smp.call("terrain_h", wx, wz))
		if float(smp.call("water_h", wx, wz)) <= wy - 0.05:
			wn.position = Vector3(wx, wy - 0.02, wz)
			wn.rotation.y = atan2(-sin(aw), cos(aw))

	return hush_violations
