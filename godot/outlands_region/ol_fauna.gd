extends RefCounted
## OUTLANDS & OUTLAND GATE WATERTIGHT `OrganicLoft` MATTE-HIDE FAUNA BUILDER & ANIMATOR
## (`godot/outlands_region/ol_fauna.gd`)
##
## Implements `biomes/outlands/PLAN.md` §5 ("Hexapods and plants", "Earth-like animals", & sacred
## Golden Bird taboo) and `biomes/outlandgate/PLAN.md`:
##   - 8 native 6-limbed vertebrate-grade `amb` hexapods (`plaingrazer`, `nurser`, `fogdrinker`,
##     `rockgrazer`, `pandigger`, `burrower`, `stalker`, `carrier`) — strictly 6 continuous welded limbs!
##   - 7 Earth-like & Gate ecotone species (`ostrich`, road-darting `runnerbird`, high-soaring sacred
##     `goldbird` carrying `sacred_taboo = true` & `hostility_on_kill = "coyote_tribes_hostile"`,
##     `goat`, `gazelle`, `vulture`, plus `gate_silk_spider` strictly on `outland-gate/threshold`).
##   - Enforces canonical `~66.7%` (`8 / 12`) hexapod / `~33.3%` (`4 / 12`) Earth-like ratio across all
##     7 Outlands stations, matte hides (`roughness >= 0.82`, `clearcoat_enabled = false`, `0` emission),
##     and glossy dark 3D eyes (`roughness = 0.03`, `is_fauna_eye = true`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")

const HEXAPOD_SPECIES: Array[String] = [
	"plaingrazer", "nurser", "fogdrinker", "rockgrazer",
	"pandigger", "burrower", "stalker", "carrier",
]

const FLYER_SPECIES: Array[String] = [
	"goldbird", "vulture",
]

const STATION_ROSTERS: Dictionary = {
	# Outlands: strictly `8 / 12 = 66.7%` hexapods + `4 / 12 = 33.3%` Earth-like!
	"outlands/fog-wall": [
		"fogdrinker", "fogdrinker", "fogdrinker", "rockgrazer",
		"plaingrazer", "plaingrazer", "stalker", "carrier",
		"goldbird", "goldbird", "goat", "vulture",
	],
	"outlands/river": [
		"carrier", "carrier", "carrier", "plaingrazer",
		"plaingrazer", "rockgrazer", "fogdrinker", "burrower",
		"goat", "goat", "runnerbird", "goldbird",
	],
	"outlands/gems": [
		"rockgrazer", "rockgrazer", "rockgrazer", "stalker",
		"stalker", "plaingrazer", "pandigger", "burrower",
		"goat", "goat", "vulture", "runnerbird",
	],
	"outlands/plains": [
		"plaingrazer", "plaingrazer", "plaingrazer", "pandigger",
		"pandigger", "burrower", "burrower", "stalker",
		"ostrich", "ostrich", "gazelle", "goldbird",
	],
	"outlands/nursery": [
		"nurser", "nurser", "nurser", "nurser",
		"stalker", "stalker", "rockgrazer", "plaingrazer",
		"vulture", "vulture", "goldbird", "gazelle",
	],
	"outlands/house": [
		"rockgrazer", "rockgrazer", "carrier", "carrier",
		"stalker", "stalker", "fogdrinker", "burrower",
		"runnerbird", "runnerbird", "vulture", "goldbird",
	],
	"outlands/mires": [
		"burrower", "burrower", "burrower", "carrier",
		"carrier", "carrier", "fogdrinker", "plaingrazer",
		"gazelle", "goat", "goldbird", "vulture",
	],
	# Outland Gate: Earth-dominated corridor (`tarn` carries one-way northward-washed hexapod stragglers; `threshold` has `gate_silk_spider`!)
	"outland-gate/narrows": [
		"runnerbird", "runnerbird", "runnerbird", "ostrich",
		"ostrich", "goat", "goat", "gazelle",
		"gazelle", "goldbird", "goldbird", "vulture",
	],
	"outland-gate/west-bench": [
		"goat", "goat", "goat", "runnerbird",
		"runnerbird", "gazelle", "gazelle", "ostrich",
		"goldbird", "goldbird", "vulture", "rockgrazer",
	],
	"outland-gate/tarn": [
		"rockgrazer", "rockgrazer", "burrower", "gazelle",
		"gazelle", "goat", "goat", "runnerbird",
		"runnerbird", "vulture", "vulture", "goldbird",
	],
	"outland-gate/threshold": [
		"gate_silk_spider", "gate_silk_spider", "gate_silk_spider", "gate_silk_spider",
		"runnerbird", "runnerbird", "ostrich", "goat",
		"gazelle", "goldbird", "goldbird", "vulture",
	],
}

var _mats: Dictionary = {}
var _eye_mat: StandardMaterial3D = null
var _walkers: Array[Dictionary] = []
var _flyers: Array[Dictionary] = []
var _clock: float = 0.0


func clear_state() -> void:
	_walkers.clear()
	_flyers.clear()


func ensure_materials(repo: String, tf: Callable) -> void:
	if not _mats.is_empty():
		return
	var lib := repo + "/core/materials/library/"
	_mats["hex_ochre"] = _make_matte_hide(lib + "organic.chitin", Color(0.58, 0.44, 0.30), 0.84, tf)
	_mats["hex_amber"] = _make_matte_hide(lib + "organic.pod.honeycomb", Color(0.76, 0.48, 0.22), 0.84, tf)
	_mats["hex_violet"] = _make_matte_hide(lib + "organic.pleat.skin", Color(0.46, 0.44, 0.58), 0.84, tf)
	_mats["hex_copper"] = _make_matte_hide(lib + "organic.chitin", Color(0.28, 0.56, 0.50), 0.83, tf)
	_mats["hex_salt"] = _make_matte_hide(lib + "organic.flesh.cells", Color(0.78, 0.64, 0.66), 0.85, tf)
	_mats["hex_peat"] = _make_matte_hide(lib + "organic.chitin", Color(0.26, 0.22, 0.20), 0.86, tf)
	_mats["fur_tan"] = _make_matte_hide(lib + "fur.yak", Color(0.62, 0.48, 0.34), 0.86, tf)
	_mats["fur_cream"] = _make_matte_hide(lib + "wool.fleece.soft", Color(0.84, 0.82, 0.76), 0.86, tf)
	_mats["plumage_dark"] = _make_matte_hide(lib + "wool.fleece.soft", Color(0.22, 0.21, 0.23), 0.85, tf)
	_mats["plumage_gold"] = _make_matte_hide(lib + "wool.fleece.soft", Color(0.88, 0.66, 0.20), 0.83, tf)
	_mats["horn_bone"] = _make_matte_hide(lib + "bone.horn", Color(0.78, 0.74, 0.66), 0.82, tf)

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
		emi.name = "OlEyeL" if sgn < 0.0 else "OlEyeR"
		emi.mesh = sph
		emi.material_override = _eye_mat
		emi.position = head_pos + Vector3(sgn * sep_x, 0.0, 0.0)
		emi.set_meta("is_fauna_eye", true)
		parent.add_child(emi)


func _build_creature(sp: String, idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "OlFauna_%s_%d" % [sp, idx]
	var is_hex := HEXAPOD_SPECIES.has(sp)
	root.set_meta("species", sp)
	root.set_meta("is_hexapod", is_hex)
	if sp == "goldbird":
		root.set_meta("sacred_taboo", true)
		root.set_meta("hostility_on_kill", "coyote_tribes_hostile")

	var cd := Color(0.92, 0.90, 0.88)
	var cv := Color(0.70, 0.68, 0.66)

	if is_hex:
		var h0 := 1.25 if sp == "fogdrinker" else (0.95 if sp == "plaingrazer" else (0.72 if sp in ["nurser", "stalker", "carrier"] else 0.56))
		var ln := 1.10 if sp == "plaingrazer" else (0.92 if sp == "stalker" else 0.76)
		var wid := 0.44 if sp == "plaingrazer" else (0.26 if sp == "fogdrinker" else 0.33)
		var m_hex: Material = _mats["hex_ochre"]
		match sp:
			"nurser":
				m_hex = _mats["hex_amber"]
			"fogdrinker":
				m_hex = _mats["hex_violet"]
			"rockgrazer", "carrier":
				m_hex = _mats["hex_copper"]
			"pandigger":
				m_hex = _mats["hex_salt"]
			"burrower", "stalker":
				m_hex = _mats["hex_peat"]

		var body := OrganicLoft.loft_organic_body([
			[Vector3(0, h0 * 0.86, -ln), wid * 0.52, wid * 0.48, wid * 0.52, cd.darkened(0.12), cv],
			[Vector3(0, h0, -ln * 0.28), wid * 1.08, wid * 0.88, wid, cd, cv],
			[Vector3(0, h0 * 1.04, ln * 0.42), wid, wid * 0.86, wid, cd, cv],
			[Vector3(0, h0 * 1.15, ln * 0.96), wid * 0.55, wid * 0.52, wid * 0.55, cd, cv],
			[Vector3(0, h0 * 1.08, ln * 1.26), wid * 0.30, wid * 0.28, wid * 0.30, cd.darkened(0.16), cv],
		], m_hex, 16, 2)
		body.name = "HexapodBody"
		root.add_child(body)
		_add_eyes(root, Vector3(0, h0 * 1.16, ln * 1.10), wid * 0.36, maxf(0.018, wid * 0.11))

		# Strictly 6 continuous welded jointed limbs (`3` pairs) firmly planted on `y = 0.0`!
		for pair_i: int in range(3):
			var z_leg := lerpf(-ln * 0.62, ln * 0.54, float(pair_i) / 2.0)
			for sgn_l: float in [-1.0, 1.0]:
				var limb := OrganicLoft.build_continuous_limb(
					root,
					[
						Vector3(sgn_l * wid * 0.64, h0 * 0.88, z_leg),
						Vector3(sgn_l * wid * 1.48, h0 * 0.52, z_leg + 0.05),
						Vector3(sgn_l * wid * 1.22, 0.0, z_leg),
					],
					[wid * 0.25, wid * 0.17, wid * 0.11],
					[cd, cd, cd.darkened(0.24)],
					m_hex, 7, 2
				)
				limb.set_meta("is_hexapod_leg", true)

		if sp == "stalker":
			# Raptorial crest ridge along dorsal thorax
			var crest := OrganicLoft.loft_organic_body([
				[Vector3(0, h0 * 1.22, -ln * 0.2), wid * 0.12, wid * 0.22, wid * 0.12, cd, cv],
				[Vector3(0, h0 * 1.32, ln * 0.5), wid * 0.10, wid * 0.26, wid * 0.10, cd, cv],
			], _mats["horn_bone"] as Material, 8, 1)
			root.add_child(crest)
		return root

	match sp:
		"ostrich":
			var m_os := _mats["plumage_dark"] as Material
			var m_nk := _mats["fur_cream"] as Material
			var torso := OrganicLoft.loft_organic_body([
				[Vector3(0, 1.18, -0.58), 0.22, 0.22, 0.22, Color.WHITE, cd],
				[Vector3(0, 1.26, 0.0), 0.42, 0.40, 0.42, cd, cv],
				[Vector3(0, 1.32, 0.48), 0.30, 0.30, 0.30, cd, cv],
			], m_os, 14, 2)
			root.add_child(torso)
			OrganicLoft.build_continuous_limb(
				root,
				[Vector3(0, 1.34, 0.42), Vector3(0, 1.78, 0.58), Vector3(0, 2.16, 0.66), Vector3(0, 2.18, 0.86)],
				[0.13, 0.08, 0.11, 0.04],
				[cd, cd, cd, cd.darkened(0.2)],
				m_nk, 8, 2
			)
			_add_eyes(root, Vector3(0, 2.19, 0.70), 0.075, 0.022)
			for sgn_o: float in [-1.0, 1.0]:
				OrganicLoft.build_continuous_limb(
					root,
					[Vector3(sgn_o * 0.20, 1.15, 0.02), Vector3(sgn_o * 0.22, 0.58, -0.06), Vector3(sgn_o * 0.18, 0.0, 0.04)],
					[0.12, 0.065, 0.055],
					[cd, cd, cd.darkened(0.2)],
					m_nk, 7, 2
				)

		"runnerbird":
			var m_rb := _mats["fur_tan"] as Material
			var rb_body := OrganicLoft.loft_organic_body([
				[Vector3(0, 0.44, -0.56), 0.05, 0.04, 0.05, cd.darkened(0.2), cv],
				[Vector3(0, 0.38, -0.15), 0.14, 0.13, 0.14, cd, cv],
				[Vector3(0, 0.42, 0.22), 0.12, 0.12, 0.12, cd, cv],
				[Vector3(0, 0.58, 0.38), 0.08, 0.08, 0.08, cd, cv],
				[Vector3(0, 0.57, 0.54), 0.025, 0.025, 0.025, cd.darkened(0.25), cv],
			], m_rb, 12, 2)
			root.add_child(rb_body)
			_add_eyes(root, Vector3(0, 0.59, 0.41), 0.052, 0.014)
			for sgn_r: float in [-1.0, 1.0]:
				OrganicLoft.build_continuous_limb(
					root,
					[Vector3(sgn_r * 0.08, 0.34, 0.02), Vector3(sgn_r * 0.09, 0.16, -0.03), Vector3(sgn_r * 0.08, 0.0, 0.03)],
					[0.045, 0.026, 0.022],
					[cd, cd, cd],
					m_rb, 6, 1
				)

		"goldbird", "vulture":
			var is_gold := (sp == "goldbird")
			var m_fl := (_mats["plumage_gold"] if is_gold else _mats["plumage_dark"]) as Material
			var wsp := 1.45 if is_gold else 1.30
			var fl_body := OrganicLoft.loft_organic_body([
				[Vector3(0, 0.0, -0.78 if is_gold else -0.48), 0.06, 0.04, 0.06, cd, cv],
				[Vector3(0, 0.0, 0.0), 0.18, 0.16, 0.18, cd, cv],
				[Vector3(0, 0.05, 0.44), 0.11, 0.11, 0.11, cd, cv],
				[Vector3(0, 0.03, 0.62), 0.03, 0.03, 0.03, cd.darkened(0.2), cv],
			], m_fl, 12, 2)
			root.add_child(fl_body)
			_add_eyes(root, Vector3(0, 0.07, 0.48), 0.065, 0.016)
			for sgn_w: float in [-1.0, 1.0]:
				var wing := OrganicLoft.build_continuous_limb(
					root,
					[Vector3(sgn_w * 0.14, 0.04, 0.06), Vector3(sgn_w * wsp * 0.56, 0.14, 0.02), Vector3(sgn_w * wsp, 0.05, -0.14)],
					[0.16, 0.13, 0.04],
					[cd, cd, cd.lightened(0.1)],
					m_fl, 6, 2
				)
				wing.set_meta("wing_sign", sgn_w)

		"goat", "gazelle":
			var is_gaz := (sp == "gazelle")
			var m_ug := (_mats["fur_tan"] if is_gaz else _mats["fur_cream"]) as Material
			var uh := 0.88 if is_gaz else 0.78
			var ubody := OrganicLoft.loft_organic_body([
				[Vector3(0, uh * 0.96, -0.58), 0.18, 0.20, 0.18, cd, cv],
				[Vector3(0, uh, 0.0), 0.25, 0.28, 0.25, cd, cv],
				[Vector3(0, uh * 1.06, 0.48), 0.22, 0.25, 0.22, cd, cv],
				[Vector3(0, uh * 1.44, 0.72), 0.13, 0.14, 0.13, cd, cv],
				[Vector3(0, uh * 1.40, 0.94), 0.07, 0.08, 0.07, cd.darkened(0.15), cv],
			], m_ug, 14, 2)
			root.add_child(ubody)
			_add_eyes(root, Vector3(0, uh * 1.47, 0.79), 0.095, 0.018)
			for sgn_h: float in [-1.0, 1.0]:
				OrganicLoft.build_continuous_limb(
					root,
					[Vector3(sgn_h * 0.06, uh * 1.50, 0.72), Vector3(sgn_h * 0.14, uh * 1.78, 0.56), Vector3(sgn_h * 0.18, uh * 1.86, 0.40)],
					[0.038, 0.026, 0.012],
					[cd, cd, cd],
					_mats["horn_bone"] as Material, 6, 1
				)
			for z_u: float in [-0.42, 0.38]:
				for sgn_u: float in [-1.0, 1.0]:
					OrganicLoft.build_continuous_limb(
						root,
						[Vector3(sgn_u * 0.16, uh * 0.88, z_u), Vector3(sgn_u * 0.17, uh * 0.44, z_u - 0.03), Vector3(sgn_u * 0.15, 0.0, z_u)],
						[0.085, 0.052, 0.042],
						[cd, cd, cd.darkened(0.25)],
						m_ug, 6, 2
					)

		"gate_silk_spider":
			# Golden-orb Silkhead spider strictly on `outland-gate/threshold` (`8` continuous welded legs!)
			var m_sp := _mats["plumage_gold"] as Material
			var sp_b := OrganicLoft.loft_organic_body([
				[Vector3(0, 0.26, -0.34), 0.22, 0.20, 0.22, cd, cv],
				[Vector3(0, 0.24, 0.04), 0.12, 0.11, 0.12, cd.darkened(0.2), cv],
				[Vector3(0, 0.25, 0.24), 0.14, 0.12, 0.14, cd.darkened(0.15), cv],
			], m_sp, 12, 2)
			root.add_child(sp_b)
			_add_eyes(root, Vector3(0, 0.27, 0.28), 0.05, 0.015)
			for p4: int in range(4):
				var z_s := lerpf(-0.04, 0.20, float(p4) / 3.0)
				for sgn_s: float in [-1.0, 1.0]:
					OrganicLoft.build_continuous_limb(
						root,
						[Vector3(sgn_s * 0.11, 0.24, z_s), Vector3(sgn_s * 0.38, 0.36, z_s + 0.04), Vector3(sgn_s * 0.46, 0.0, z_s)],
						[0.032, 0.022, 0.014],
						[cd.darkened(0.2), cd, cd.darkened(0.3)],
						_mats["hex_peat"] as Material, 5, 1
					)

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

	var key := biome_id + "/" + station_id
	var roster: Array = STATION_ROSTERS.get(key, STATION_ROSTERS["outlands/fog-wall"])
	var rng := KRand.Stream.new(0x4F4C464E + key.hash())

	var grp := Node3D.new()
	grp.name = "OlFaunaGroup"
	parent.add_child(grp)

	var species_counts: Dictionary = {}
	var hex_count := 0
	var sacred_count := 0

	for idx: int in range(roster.size()):
		var sp := str(roster[idx])
		var is_flyer := FLYER_SPECIES.has(sp)
		var px := 0.0
		var pz := 0.0
		var py := 0.0
		for _try_i: int in range(60):
			var rad := lerpf(24.0, 138.0, float(rng.next()))
			var ang := float(rng.next()) * TAU
			px = cos(ang) * rad
			pz = sin(ang) * rad
			py = float(sampler.call("terrain_h", px, pz))
			var wy := float(sampler.call("water_h", px, pz))
			var nrm: Vector3 = sampler.call("terrain_normal", px, pz)
			if is_flyer or (wy <= py - 0.15 and nrm.y >= 0.68):
				break

		var cr := _build_creature(sp, idx)
		var yaw := float(rng.next()) * TAU
		if is_flyer:
			var alt := (26.0 + 12.0 * float(rng.next())) if sp == "goldbird" else (18.0 + 9.0 * float(rng.next()))
			cr.position = Vector3(px, maxf(py, float(sampler.call("water_h", px, pz))) + alt, pz)
			cr.rotation.y = yaw
			grp.add_child(cr)
			_flyers.append({
				"node": cr,
				"cx": px * 0.45,
				"cz": pz * 0.45,
				"orbit_r": lerpf(28.0, 64.0, float(rng.next())),
				"alt": cr.position.y,
				"phase": float(rng.next()) * TAU,
				"omega": (0.22 if sp == "goldbird" else 0.17) * (1.0 if idx % 2 == 0 else -1.0),
			})
		else:
			cr.position = Vector3(px, py - 0.03, pz)
			cr.rotation.y = yaw
			grp.add_child(cr)
			_walkers.append({
				"node": cr,
				"ox": px,
				"oz": pz,
				"roam_r": (11.0 if sp == "runnerbird" else 6.5) + 4.5 * float(rng.next()),
				"phase": float(rng.next()) * TAU,
				"omega": (0.55 if sp == "runnerbird" else 0.24) * (1.0 if idx % 2 == 0 else -1.0),
			})

		species_counts[sp] = int(species_counts.get(sp, 0)) + 1
		if HEXAPOD_SPECIES.has(sp):
			hex_count += 1
		if sp == "goldbird":
			sacred_count += 1

	var tot := maxi(1, roster.size())
	return {
		"total_fauna": roster.size(),
		"hexapod_count": hex_count,
		"hexapod_ratio": float(hex_count) / float(tot),
		"sacred_goldbird_count": sacred_count,
		"species_counts": species_counts,
	}


func tick_fauna(dt: float, sampler: RefCounted) -> void:
	_clock += dt
	for fd: Dictionary in _flyers:
		var fn := fd["node"] as Node3D
		if fn == null or not is_instance_valid(fn):
			continue
		var a := float(fd["phase"]) + _clock * float(fd["omega"])
		var r := float(fd["orbit_r"])
		var nx := float(fd["cx"]) + cos(a) * r
		var nz := float(fd["cz"]) + sin(a) * r
		var dx := -sin(a) * float(fd["omega"])
		var dz := cos(a) * float(fd["omega"])
		fn.position = Vector3(nx, float(fd["alt"]) + 1.4 * sin(_clock * 0.8 + float(fd["phase"])), nz)
		fn.rotation.y = atan2(dx, dz)
		fn.rotation.z = -0.18 * signf(float(fd["omega"]))

	if sampler == null:
		return
	for wd: Dictionary in _walkers:
		var wn := wd["node"] as Node3D
		if wn == null or not is_instance_valid(wn):
			continue
		var aw := float(wd["phase"]) + _clock * float(wd["omega"])
		var rw := float(wd["roam_r"])
		var wx := float(wd["ox"]) + cos(aw) * rw
		var wz := float(wd["oz"]) + sin(aw) * rw
		var wy := float(sampler.call("terrain_h", wx, wz))
		if float(sampler.call("water_h", wx, wz)) > wy - 0.08:
			continue
		var dxw := -sin(aw) * float(wd["omega"])
		var dzw := cos(aw) * float(wd["omega"])
		wn.position = Vector3(wx, wy - 0.03 + 0.018 * absf(sin(_clock * 5.2 + float(wd["phase"]))), wz)
		wn.rotation.y = atan2(dxw, dzw)
