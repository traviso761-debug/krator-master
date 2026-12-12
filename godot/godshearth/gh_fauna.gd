extends RefCounted
## GOD'S HEARTH ENDEMIC & CALDERA HEXAPOD FAUNA FOR GODOT 4.7.2 (`godot/godshearth/gh_fauna.gd`).
## Synthesises, places by hydrothermal/caldera niche, and animates in real time all 7 vertebrate-grade
## Krator hexapod species (`biomes/godshearth/PLAN.md` §4 & `biomes/hearths/PLAN.md` §8) onto the 1K PBR
## Material Library (`organic.pleat.skin`, `stone.obsidian.pancake_flaked`, `organic.chalicecap`,
## `surface.cushion`, `stone.geyserite`, `rock.sulfide.chimney`, plus diurnal copper-amber thermal glow):
##   ENDEMIC TO THE HEARTHS & CALDERA:
##     1. `fin-mouse`      (Thermomys ceravorax)    — trunk-climbing 6-limbed tallow-forager on 25-58 °C Hearth stalks
##     2. `fin-owl`        (Radiopteryx calderae)   — 6-limbed thermal-plume glider soaring in 3D banked kettles over groves & springs
##     3. `hearth-stalker` (Pyropardus caminorum)   — coal-obsidian & copper-gilled 6-limbed ambush predator on 20-42 °C coal-moss aprons
##     4. `sinter-strider` (Geyseropus grallator)   — stilt-legged geyserite-stockinged 6-limbed wader in 28-52 °C rimstone gours & shoals
##   RESIDENT CALDERA HEXAPODS:
##     5. `frost-trunker`  (Cryotherium proboscideum) — shaggy barrel-chested 6-limbed grazer in herds on cool Kobresia meadows
##     6. `cinder-crawler` (Pyrocarabus calderae)     — flat sulfur- & ember-seamed armored hexapod on 55-90 °C fumarole/spring rims
##     7. `cavern-leaper`  (Speleopus obsidianus)     — crane-hind-legged rock-fissure hexapod on obsidian crags & tibasalt talus

const GhHearthFlora := preload("res://godshearth/gh_hearth_flora.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KRand := preload("res://tests/rand/krand.gd")

const ALL_SPECIES := [
	"fin-mouse",
	"fin-owl",
	"hearth-stalker",
	"sinter-strider",
	"frost-trunker",
	"cinder-crawler",
	"cavern-leaper",
]

const SPECIES_INFO := {
	"fin-mouse": {
		"name": "Fin-mouse (Thermomys ceravorax)",
		"role": "climber",
		"radius": 0.42,
		"note": "Endemic hand-sized six-limbed Hearth-climber foraging golden tallow wax on 25-58 °C heat-pipe stalks",
	},
	"fin-owl": {
		"name": "Fin-owl (Radiopteryx calderae)",
		"role": "flyer",
		"radius": 1.15,
		"note": "Endemic six-limbed thermal-plume glider riding warm convective updrafts on copper-veined radiator patagia",
	},
	"hearth-stalker": {
		"name": "Hearth-stalker (Pyropardus caminorum)",
		"role": "predator",
		"radius": 1.35,
		"note": "Endemic coal-obsidian & copper-gilled six-limbed ambush predator camouflaged on 20-42 °C coal-moss discs",
	},
	"sinter-strider": {
		"name": "Sinter-strider (Geyseropus grallator)",
		"role": "wader",
		"radius": 1.10,
		"note": "Endemic geyserite-stockinged stilt hexapod wading 28-52 °C travertine rimstone gours for bacterial mats",
	},
	"frost-trunker": {
		"name": "Frost-trunker (Cryotherium proboscideum)",
		"role": "grazer",
		"radius": 1.25,
		"note": "Shaggy high-caldera six-limbed herd grazer of the frosty Kobresia sward & mild 16-26 °C disc margins",
	},
	"cinder-crawler": {
		"name": "Cinder-crawler (Pyrocarabus calderae)",
		"role": "scavenger",
		"radius": 0.85,
		"note": "Heat-shielded basalt & ember-sutured hexapod grazing 55-90 °C sulfur fumarole collars & hot spring lips",
	},
	"cavern-leaper": {
		"name": "Cavern-leaper (Speleopus obsidianus)",
		"role": "leaper",
		"radius": 0.95,
		"note": "Crane-hind-legged rock-fissure hexapod of obsidian-pancake coulees, ring-fault talus, and gorge ledges",
	},
}

var _mats := {}
var _templates := {}
var _built_protos := false

var animals: Array = []
var by_species := {}
var species_anchors := {}
var stats := {}
var _clock := 0.0
var _glow_mat: StandardMaterial3D = null


# ==============================================================================
# 1. 1K PBR MATERIALS & PROCEDURAL HEXAPOD GEOMETRY HELPERS
# ==============================================================================

func ensure_prototypes(lib_dir: String, tex_fn: Callable) -> void:
	if _built_protos:
		return
	_built_protos = true
	_build_materials(lib_dir, tex_fn)
	for sp: String in ALL_SPECIES:
		_templates[sp] = _build_species_template(sp)


func _make_hex_pbr(
	lib_dir: String,
	tex_fn: Callable,
	folder: String,
	rough: float,
	metal: float = 0.04,
	uv_sc: Vector3 = Vector3(2.2, 2.2, 2.2),
	use_clearcoat: bool = false
) -> StandardMaterial3D:
	var m := OhSereneFauna.make_pbr(lib_dir + folder, tex_fn, Color.WHITE, rough, metal, uv_sc, false)
	m.vertex_color_use_as_albedo = true
	if use_clearcoat:
		m.clearcoat_enabled = true
		m.clearcoat_roughness = 0.22
	return m


func _build_materials(lib_dir: String, tex_fn: Callable) -> void:
	_mats["sleek"] = _make_hex_pbr(lib_dir, tex_fn, "organic.pleat.skin", 0.44, 0.06, Vector3(2.2, 2.2, 2.2), true)
	_mats["obsidian"] = _make_hex_pbr(lib_dir, tex_fn, "stone.obsidian.pancake_flaked", 0.34, 0.12, Vector3(2.4, 2.4, 2.4), true)
	_mats["membrane"] = _make_hex_pbr(lib_dir, tex_fn, "organic.chalicecap", 0.52, 0.03, Vector3(2.0, 2.0, 2.0), false)
	_mats["shag"] = _make_hex_pbr(lib_dir, tex_fn, "surface.cushion", 0.84, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["sinter"] = _make_hex_pbr(lib_dir, tex_fn, "stone.geyserite", 0.68, 0.04, Vector3(2.4, 2.4, 2.4), false)
	_mats["sulfide"] = _make_hex_pbr(lib_dir, tex_fn, "rock.sulfide.chimney", 0.58, 0.10, Vector3(2.2, 2.2, 2.2), false)

	# Diurnal / eclipse thermal-copper radiator veins & gill slits:
	# 1K PBR burnished copper with 0 emission in full sun, ramping smoothly with `work_k` at dusk/night/eclipse!
	_glow_mat = OhSereneFauna.make_pbr(lib_dir + "bone.horn", tex_fn, Color(0.96, 0.50, 0.16), 0.34, 0.24, Vector3(2.4, 2.4, 2.4), false)
	_glow_mat.vertex_color_use_as_albedo = true
	_glow_mat.emission_enabled = false
	_glow_mat.emission = Color(0.96, 0.42, 0.10)
	_glow_mat.emission_energy_multiplier = 0.0
	_mats["glow"] = _glow_mat

	# Skull-proud 3D glossy corneal gaze eyes (`roughness <= 0.035`, `clearcoat_enabled = true`, 0 emission)
	for pair: Array in [
		["eye_amber", Color(0.76, 0.46, 0.12)],
		["eye_gold", Color(0.90, 0.68, 0.16)],
		["eye_dark", Color(0.14, 0.09, 0.06)],
	]:
		var em := StandardMaterial3D.new()
		em.albedo_color = pair[1] as Color
		em.roughness = 0.032
		em.metallic = 0.06
		em.clearcoat_enabled = true
		em.clearcoat_roughness = 0.02
		_mats[str(pair[0])] = em
	var ep := StandardMaterial3D.new()
	ep.albedo_color = Color(0.02, 0.02, 0.03)
	ep.roughness = 0.02
	ep.clearcoat_enabled = true
	ep.clearcoat_roughness = 0.015
	_mats["eye_pupil"] = ep


func set_diurnal_glow(night_k: float) -> void:
	var k := clampf(night_k, 0.0, 1.0)
	if _glow_mat != null:
		_glow_mat.emission_enabled = (k > 0.02)
		_glow_mat.emission_energy_multiplier = lerpf(0.0, 1.45, k)


func _add_corneal_eyes(head_piv: Node3D, x_off: float, y_off: float, z_fwd: float, radius: float, iris_key: String) -> void:
	var imat: Material = _mats.get(iris_key, _mats["eye_amber"])
	var pmat: Material = _mats["eye_pupil"]
	for sgn: float in [-1.0, 1.0]:
		var ep := Vector3(sgn * x_off, y_off, z_fwd)
		OhSereneFauna._add_ellipsoid(head_piv, Vector3.ONE * radius, ep, imat, Vector3.ZERO, 12)
		var gdir := Vector3(sgn * 0.62, 0.08, 0.78).normalized()
		OhSereneFauna._add_ellipsoid(head_piv, Vector3.ONE * (radius * 0.56), ep + gdir * (radius * 0.54), pmat, Vector3.ZERO, 10)


static func _add_ellipsoid(B: Dictionary, ctr: Vector3, rad: Vector3, col_top: Color, col_bot: Color, nu := 12, nv := 8) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	for j in range(nv + 1):
		var v := float(j) / float(nv)
		var phi := v * PI
		var sp := sin(phi)
		var cp := cos(phi)
		for i in range(nu + 1):
			var u := float(i) / float(nu)
			var th := u * TAU
			var dir := Vector3(sin(th) * sp, cp, cos(th) * sp)
			var p := ctr + Vector3(dir.x * rad.x, dir.y * rad.y, dir.z * rad.z)
			var nrm := Vector3(dir.x / maxf(0.01, rad.x), dir.y / maxf(0.01, rad.y), dir.z / maxf(0.01, rad.z)).normalized()
			V.append(p)
			N.append(nrm)
			UV0.append(Vector2(u * 2.0, v * 1.5))
			UV2.append(Vector2.ZERO)
			C.append(col_bot.lerp(col_top, clampf(dir.y * 0.5 + 0.5, 0.0, 1.0)))
	var stride := nu + 1
	for j in nv:
		for i in nu:
			var a := base + j * stride + i
			var b := a + 1
			var c := a + stride
			var d := c + 1
			var mid_n := (N[a] + N[d]).normalized()
			if mid_n.length_squared() < 1e-4:
				mid_n = Vector3.UP
			GhHearthFlora._tri(B, a, c, b, mid_n)
			GhHearthFlora._tri(B, b, c, d, mid_n)


static func _add_patagium_wing(B_mem: Dictionary, B_bone: Dictionary, B_glow: Dictionary, side: float, span: float, chord: float, col_mem: Color, col_bone: Color, n_fingers: int) -> void:
	var sh := Vector3(0.0, 0.0, 0.0)
	var wr := Vector3(side * span * 0.42, 0.10 * span, chord * 0.18)
	GhHearthFlora._add_tube(B_bone, [sh, (sh + wr) * 0.5 + Vector3(0.0, 0.03 * span, 0.02), wr], [0.036 * span, 0.028 * span, 0.022 * span], [col_bone, col_bone, col_bone], 6, 1.0, 2.0, 0.0, 0.0, 0.0)

	var tips: Array = []
	for f in n_fingers:
		var ft := float(f) / float(maxi(1, n_fingers - 1))
		var tx := side * span * lerpf(0.88, 1.0, sin(ft * PI * 0.65 + 0.25)) * lerpf(1.0, 0.68, ft * ft)
		var ty := span * lerpf(0.11, -0.04, ft)
		var tz := lerpf(chord * 0.10, -chord * 0.92, ft)
		var tip := Vector3(tx, ty, tz)
		tips.append(tip)
		GhHearthFlora._add_tube(B_bone, [wr, (wr + tip) * 0.5 + Vector3(0.0, 0.015 * span, 0.0), tip], [0.018 * span, 0.012 * span, 0.005 * span], [col_bone, col_bone, col_bone], 5, 1.0, 2.0, 0.0, 0.0, 0.0)
		if f < 2:
			GhHearthFlora._add_tube(B_glow, [sh.lerp(wr, 0.25), wr, wr.lerp(tip, 0.78)], [0.013 * span, 0.010 * span, 0.004 * span], [Color(1.0, 0.52, 0.14), Color(1.0, 0.62, 0.18), Color(0.92, 0.36, 0.10)], 5, 1.0, 2.0, 0.0, 0.0, 0.0)

	var hip := Vector3(0.0, -0.05 * span, -chord * 0.76)
	var panels: Array = []
	for f in range(tips.size() - 1):
		panels.append([wr, tips[f], tips[f + 1], wr])
	panels.append([sh, wr, tips[tips.size() - 1], hip])

	var V: PackedVector3Array = B_mem["v"]
	var N: PackedVector3Array = B_mem["n"]
	var UV0: PackedVector2Array = B_mem["uv"]
	var UV2: PackedVector2Array = B_mem["uv2"]
	var C: PackedColorArray = B_mem["c"]

	for pan_v: Variant in panels:
		var pan: Array = pan_v
		var p00: Vector3 = pan[0]
		var p10: Vector3 = pan[1]
		var p11: Vector3 = pan[2]
		var p01: Vector3 = pan[3]
		var nu := 7
		var nv := 7
		for pass_s in 2:
			var fsign := 1.0 if pass_s == 0 else -1.0
			var base := V.size()
			for j in range(nv + 1):
				var v := float(j) / float(nv)
				for i in range(nu + 1):
					var u := float(i) / float(nu)
					var sag := 0.14 * sin(u * PI) * sin(v * PI)
					var top_e := p00.lerp(p10, u)
					var bot_e := p01.lerp(p11, u)
					var p := top_e.lerp(bot_e, v * (1.0 - sag)) + Vector3(0.0, sag * 0.03 * span + fsign * 0.003, 0.0)
					V.append(p)
					N.append(Vector3(0.0, fsign, 0.0))
					UV0.append(Vector2(u * 1.4, v * 1.4))
					UV2.append(Vector2.ZERO)
					var vein := absf(sin(u * 14.0 + v * 5.0)) < 0.16
					var cc := col_mem.lerp(Color(0.92, 0.44, 0.14), 0.38 if vein else 0.06 * u)
					if pass_s == 1:
						cc = cc.darkened(0.18)
					C.append(cc)
			var stride := nu + 1
			for j in nv:
				for i in nu:
					var a := base + j * stride + i
					var b := a + 1
					var c := a + stride
					var d := c + 1
					GhHearthFlora._tri(B_mem, a, c, b, Vector3(0.0, fsign, 0.0))
					GhHearthFlora._tri(B_mem, b, c, d, Vector3(0.0, fsign, 0.0))


func _add_mesh_child(parent: Node3D, nm: String, B: Dictionary, mat_key: String) -> MeshInstance3D:
	var m := GhHearthFlora._commit_mesh(B, true)
	if m == null:
		return null
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = m
	if _mats.has(mat_key):
		mi.material_override = _mats[mat_key]
	mi.visibility_range_end = 850.0
	parent.add_child(mi)
	return mi


# ==============================================================================
# 2. ARTICULATED 7-SPECIES KRATOR HEXAPOD PROTOTYPE BUILDERS
# ==============================================================================

func _build_species_template(sp: String) -> Node3D:
	var root := Node3D.new()
	root.name = "Proto_" + sp
	var body_piv := Node3D.new()
	body_piv.name = "Body"
	root.add_child(body_piv)
	var head_piv := Node3D.new()
	head_piv.name = "HeadPivot"
	body_piv.add_child(head_piv)
	var tail_piv := Node3D.new()
	tail_piv.name = "TailPivot"
	body_piv.add_child(tail_piv)

	match sp:
		"hearth-stalker":
			# Sleek 2.7 m coal-obsidian & copper-gilled 6-limbed ambush predator
			var b_obs := GhHearthFlora._new_buf()
			var b_glow := GhHearthFlora._new_buf()
			var c_top := Color(0.11, 0.10, 0.12)
			var c_bot := Color(0.22, 0.19, 0.18)
			GhHearthFlora._add_tube(b_obs, [
				Vector3(0.0, 0.56, -0.95),
				Vector3(0.0, 0.64, -0.45),
				Vector3(0.0, 0.68, 0.05),
				Vector3(0.0, 0.70, 0.52),
				Vector3(0.0, 0.64, 0.82),
			], [0.13, 0.25, 0.29, 0.27, 0.17], [c_top, c_top, c_bot, c_top, c_top], 12, 2.0, 1.4, 0.0, 0.0, 0.0, 6, 0.04)
			# Overlapping armored coal-obsidian dorsal plates & glowing copper thermal gill slits
			for k in 4:
				var zz := 0.48 - float(k) * 0.30
				_add_ellipsoid(b_obs, Vector3(0.0, 0.86 - float(k) * 0.02, zz), Vector3(0.27 - float(k) * 0.015, 0.09, 0.20), Color(0.08, 0.08, 0.09), Color(0.18, 0.16, 0.16), 10, 6)
				for s: float in [-1.0, 1.0]:
					var wx := s * (0.27 - float(k) * 0.012)
					GhHearthFlora._add_tube(b_glow, [
						Vector3(wx, 0.74, zz + 0.05),
						Vector3(wx * 1.04, 0.60, zz - 0.04),
					], [0.020, 0.009], [Color(1.0, 0.48, 0.12), Color(0.92, 0.32, 0.08)], 5, 1.0, 1.0, 0.0, 0.0, 0.0)
			_add_mesh_child(body_piv, "TorsoMesh", b_obs, "obsidian")
			_add_mesh_child(body_piv, "GillGlowMesh", b_glow, "glow")

			head_piv.position = Vector3(0.0, 0.68, 0.78)
			var h_obs := GhHearthFlora._new_buf()
			GhHearthFlora._add_tube(h_obs, [
				Vector3(0.0, 0.0, 0.0),
				Vector3(0.0, 0.07, 0.22),
				Vector3(0.0, 0.04, 0.48),
				Vector3(0.0, -0.01, 0.66),
			], [0.16, 0.19, 0.14, 0.07], [c_top, c_top, c_bot, c_top], 10, 1.5, 1.5, 0.0, 0.0, 0.0)
			for s: float in [-1.0, 1.0]:
				GhHearthFlora._add_tube(h_obs, [Vector3(s * 0.07, -0.02, 0.56), Vector3(s * 0.075, -0.15, 0.60)], [0.022, 0.004], [Color(0.94, 0.90, 0.80), Color(0.94, 0.90, 0.80)], 5, 1.0, 1.0, 0.0, 0.0, 0.0)
			_add_mesh_child(head_piv, "HeadMesh", h_obs, "obsidian")
			_add_corneal_eyes(head_piv, 0.125, 0.09, 0.36, 0.026, "eye_gold")

			tail_piv.position = Vector3(0.0, 0.56, -0.92)
			var t_obs := GhHearthFlora._new_buf()
			GhHearthFlora._add_tube(t_obs, [
				Vector3.ZERO,
				Vector3(0.0, -0.06, -0.45),
				Vector3(0.0, -0.02, -0.92),
				Vector3(0.0, 0.10, -1.32),
			], [0.11, 0.075, 0.045, 0.015], [c_top, c_top, c_bot, c_top], 8, 1.5, 1.5, 0.0, 0.0, 0.0)
			_add_mesh_child(tail_piv, "TailMesh", t_obs, "obsidian")

			# 6 limbs: folded raptorial fore-scythes (0,1), lateral middle legs (2,3), muscular sprinting hind legs (4,5)
			var leg_z := [0.56, -0.02, -0.64]
			for pair_i in 3:
				for side_i in 2:
					var li := pair_i * 2 + side_i
					var s := 1.0 if side_i == 0 else -1.0
					var lp := Node3D.new()
					lp.name = "Leg_%d" % li
					lp.position = Vector3(s * 0.24, 0.58, leg_z[pair_i])
					body_piv.add_child(lp)
					var lb := GhHearthFlora._new_buf()
					if pair_i == 0:
						# Raptorial fore-scythe poised forward
						GhHearthFlora._add_tube(lb, [
							Vector3.ZERO,
							Vector3(s * 0.22, -0.14, 0.26),
							Vector3(s * 0.16, 0.08, 0.54),
							Vector3(s * 0.12, -0.26, 0.44),
						], [0.085, 0.068, 0.056, 0.014], [c_top, c_bot, Color(0.76, 0.36, 0.14), c_top], 7, 1.0, 1.5, 0.0, 0.0, 0.0)
					elif pair_i == 1:
						GhHearthFlora._add_tube(lb, [
							Vector3.ZERO,
							Vector3(s * 0.36, -0.10, 0.04),
							Vector3(s * 0.44, -0.38, -0.04),
							Vector3(s * 0.42, -0.58, 0.08),
						], [0.082, 0.062, 0.044, 0.052], [c_top, c_top, c_bot, c_top], 7, 1.0, 1.5, 0.0, 0.0, 0.0)
					else:
						GhHearthFlora._add_tube(lb, [
							Vector3.ZERO,
							Vector3(s * 0.30, 0.04, -0.22),
							Vector3(s * 0.36, -0.34, -0.34),
							Vector3(s * 0.34, -0.58, -0.10),
						], [0.115, 0.082, 0.052, 0.058], [c_top, c_top, c_bot, c_top], 8, 1.0, 1.5, 0.0, 0.0, 0.0)
					_add_mesh_child(lp, "LimbMesh", lb, "obsidian")

		"fin-owl":
			# Six-limbed thermal-plume glider with dual ribbed copper-veined radiator patagia
			var b_skin := GhHearthFlora._new_buf()
			var c_back := Color(0.24, 0.28, 0.28)
			var c_bel := Color(0.68, 0.74, 0.72)
			GhHearthFlora._add_tube(b_skin, [
				Vector3(0.0, 0.0, -0.56),
				Vector3(0.0, 0.03, -0.22),
				Vector3(0.0, 0.05, 0.14),
				Vector3(0.0, 0.04, 0.44),
			], [0.08, 0.16, 0.19, 0.12], [c_back, c_bel, c_back, c_back], 10, 1.5, 1.5, 0.0, 0.0, 0.0)
			_add_mesh_child(body_piv, "TorsoMesh", b_skin, "sleek")

			head_piv.position = Vector3(0.0, 0.06, 0.42)
			var h_b := GhHearthFlora._new_buf()
			_add_ellipsoid(h_b, Vector3(0.0, 0.02, 0.14), Vector3(0.12, 0.10, 0.15), c_back, c_bel, 10, 7)
			for s: float in [-1.0, 1.0]:
				# Thermal ear-vanes
				GhHearthFlora._add_tube(h_b, [Vector3(s * 0.08, 0.08, 0.08), Vector3(s * 0.22, 0.24, -0.06)], [0.032, 0.008], [c_back, Color(0.76, 0.42, 0.18)], 5, 1.0, 1.0, 0.0, 0.0, 0.0)
			_add_mesh_child(head_piv, "HeadMesh", h_b, "sleek")
			_add_corneal_eyes(head_piv, 0.078, 0.042, 0.22, 0.028, "eye_gold")

			tail_piv.position = Vector3(0.0, 0.0, -0.54)
			var t_b := GhHearthFlora._new_buf()
			GhHearthFlora._add_tube(t_b, [Vector3.ZERO, Vector3(0.0, -0.03, -0.46), Vector3(0.0, -0.05, -0.92)], [0.065, 0.035, 0.014], [c_back, c_back, c_bel], 7, 1.0, 1.5, 0.0, 0.0, 0.0)
			_add_ellipsoid(t_b, Vector3(0.0, -0.05, -0.86), Vector3(0.16, 0.012, 0.22), Color(0.32, 0.24, 0.20), c_back, 8, 4)
			_add_mesh_child(tail_piv, "TailMesh", t_b, "membrane")

			# Upper primary patagia wings & middle secondary patagia wings
			for side_i in 2:
				var s := 1.0 if side_i == 0 else -1.0
				var s_tag := "L" if side_i == 0 else "R"
				var w1 := Node3D.new()
				w1.name = "Wing1_" + s_tag
				w1.position = Vector3(s * 0.15, 0.06, 0.22)
				body_piv.add_child(w1)
				var wm1 := GhHearthFlora._new_buf()
				var wb1 := GhHearthFlora._new_buf()
				var wg1 := GhHearthFlora._new_buf()
				_add_patagium_wing(wm1, wb1, wg1, s, 1.25, 0.62, Color(0.24, 0.20, 0.19), c_back, 4)
				_add_mesh_child(w1, "Mem1", wm1, "membrane")
				_add_mesh_child(w1, "Bone1", wb1, "sleek")
				_add_mesh_child(w1, "Vein1", wg1, "glow")

				var w2 := Node3D.new()
				w2.name = "Wing2_" + s_tag
				w2.position = Vector3(s * 0.14, 0.01, -0.10)
				body_piv.add_child(w2)
				var wm2 := GhHearthFlora._new_buf()
				var wb2 := GhHearthFlora._new_buf()
				var wg2 := GhHearthFlora._new_buf()
				_add_patagium_wing(wm2, wb2, wg2, s, 0.68, 0.42, Color(0.30, 0.22, 0.18), c_back, 3)
				_add_mesh_child(w2, "Mem2", wm2, "membrane")
				_add_mesh_child(w2, "Bone2", wb2, "sleek")
				_add_mesh_child(w2, "Vein2", wg2, "glow")

		"fin-mouse":
			# Nimble 0.52 m six-limbed Hearth stalk-climber & tallow-forager
			var b_m := GhHearthFlora._new_buf()
			var c_top2 := Color(0.34, 0.40, 0.38)
			var c_bel2 := Color(0.82, 0.84, 0.78)
			var c_cop := Color(0.84, 0.48, 0.18)
			GhHearthFlora._add_tube(b_m, [
				Vector3(0.0, 0.14, -0.18),
				Vector3(0.0, 0.16, -0.04),
				Vector3(0.0, 0.16, 0.11),
				Vector3(0.0, 0.14, 0.20),
			], [0.045, 0.072, 0.068, 0.046], [c_top2, c_cop, c_top2, c_bel2], 9, 1.5, 2.0, 0.0, 0.0, 0.0)
			_add_mesh_child(body_piv, "TorsoMesh", b_m, "sleek")

			head_piv.position = Vector3(0.0, 0.15, 0.19)
			var hm := GhHearthFlora._new_buf()
			var hg := GhHearthFlora._new_buf()
			_add_ellipsoid(hm, Vector3(0.0, 0.01, 0.07), Vector3(0.052, 0.045, 0.075), c_top2, c_bel2, 9, 6)
			for s: float in [-1.0, 1.0]:
				_add_ellipsoid(hg, Vector3(s * 0.038, 0.022, 0.095), Vector3(0.014, 0.014, 0.014), Color(1.0, 0.72, 0.18), Color(0.95, 0.45, 0.12), 6, 4)
				_add_ellipsoid(hm, Vector3(s * 0.042, 0.052, 0.03), Vector3(0.022, 0.028, 0.010), c_cop, c_bel2, 6, 4)
			_add_mesh_child(head_piv, "HeadMesh", hm, "sleek")
			_add_mesh_child(head_piv, "PitGlow", hg, "glow")
			_add_corneal_eyes(head_piv, 0.042, 0.024, 0.072, 0.011, "eye_dark")

			tail_piv.position = Vector3(0.0, 0.14, -0.17)
			var tm := GhHearthFlora._new_buf()
			GhHearthFlora._add_tube(tm, [
				Vector3.ZERO,
				Vector3(0.02, 0.03, -0.14),
				Vector3(0.05, 0.09, -0.26),
				Vector3(0.0, 0.15, -0.34),
			], [0.028, 0.020, 0.013, 0.006], [c_top2, c_cop, c_top2, c_cop], 7, 1.0, 2.0, 0.0, 0.0, 0.0)
			_add_mesh_child(tail_piv, "TailMesh", tm, "sleek")

			var fz := [0.11, -0.01, -0.13]
			for pair_i in 3:
				for side_i in 2:
					var li := pair_i * 2 + side_i
					var s := 1.0 if side_i == 0 else -1.0
					var lp := Node3D.new()
					lp.name = "Leg_%d" % li
					lp.position = Vector3(s * 0.058, 0.13, fz[pair_i])
					body_piv.add_child(lp)
					var lb := GhHearthFlora._new_buf()
					GhHearthFlora._add_tube(lb, [
						Vector3.ZERO,
						Vector3(s * 0.085, -0.03, 0.03 if pair_i == 0 else -0.02),
						Vector3(s * 0.065, -0.13, 0.05 if pair_i == 0 else -0.01),
					], [0.022, 0.016, 0.014], [c_top2, c_cop, c_bel2], 6, 1.0, 2.0, 0.0, 0.0, 0.0)
					_add_mesh_child(lp, "LimbMesh", lb, "sleek")

		"sinter-strider":
			# 1.95 m crane-tall stilt-legged geothermal wader with geyserite mineral stockings
			var b_st := GhHearthFlora._new_buf()
			var c_jade := Color(0.76, 0.84, 0.80)
			var c_cream := Color(0.95, 0.92, 0.84)
			var c_caro := Color(0.94, 0.44, 0.14)
			GhHearthFlora._add_tube(b_st, [
				Vector3(0.0, 1.18, -0.44),
				Vector3(0.0, 1.24, -0.12),
				Vector3(0.0, 1.26, 0.20),
				Vector3(0.0, 1.22, 0.42),
			], [0.09, 0.19, 0.18, 0.11], [c_jade, c_cream, c_jade, c_cream], 10, 1.5, 1.5, 0.0, 0.0, 0.0)
			_add_mesh_child(body_piv, "TorsoMesh", b_st, "sleek")

			head_piv.position = Vector3(0.0, 1.24, 0.38)
			var hs := GhHearthFlora._new_buf()
			# S-curved neck + head + downward-swept filter-skimming bill + carotene crest
			GhHearthFlora._add_tube(hs, [
				Vector3.ZERO,
				Vector3(0.0, 0.24, 0.16),
				Vector3(0.0, 0.50, 0.10),
				Vector3(0.0, 0.62, 0.24),
				Vector3(0.0, 0.56, 0.44),
				Vector3(0.0, 0.40, 0.58),
			], [0.085, 0.062, 0.058, 0.072, 0.036, 0.014], [c_jade, c_cream, c_jade, c_cream, c_caro, Color(0.24, 0.22, 0.20)], 8, 1.0, 1.8, 0.0, 0.0, 0.0)
			for q in 3:
				GhHearthFlora._add_tube(hs, [
					Vector3(0.0, 0.65 - float(q) * 0.02, 0.20 - float(q) * 0.04),
					Vector3(0.0, 0.84 - float(q) * 0.04, 0.02 - float(q) * 0.06),
				], [0.018, 0.004], [c_caro, c_cream], 5, 1.0, 1.0, 0.0, 0.0, 0.0)
			_add_mesh_child(head_piv, "NeckHeadMesh", hs, "sleek")
			_add_corneal_eyes(head_piv, 0.056, 0.63, 0.26, 0.017, "eye_amber")

			tail_piv.position = Vector3(0.0, 1.18, -0.42)
			var ts := GhHearthFlora._new_buf()
			GhHearthFlora._add_tube(ts, [Vector3.ZERO, Vector3(0.0, 0.06, -0.26), Vector3(0.0, -0.04, -0.48)], [0.08, 0.05, 0.015], [c_jade, c_cream, c_caro], 7, 1.0, 1.5, 0.0, 0.0, 0.0)
			_add_mesh_child(tail_piv, "TailMesh", ts, "sleek")

			var sz_arr := [0.26, -0.04, -0.32]
			for pair_i in 3:
				for side_i in 2:
					var li := pair_i * 2 + side_i
					var s := 1.0 if side_i == 0 else -1.0
					var lp := Node3D.new()
					lp.name = "Leg_%d" % li
					lp.position = Vector3(s * 0.15, 1.18, sz_arr[pair_i])
					body_piv.add_child(lp)
					var l_up := GhHearthFlora._new_buf()
					var l_sin := GhHearthFlora._new_buf()
					var knee := Vector3(s * 0.18, -0.52, -0.06 if pair_i < 2 else -0.14)
					var foot := Vector3(s * 0.16, -1.18, 0.04 if pair_i == 0 else -0.04)
					GhHearthFlora._add_tube(l_up, [Vector3.ZERO, knee], [0.046, 0.032], [c_jade, c_cream], 6, 1.0, 1.5, 0.0, 0.0, 0.0)
					GhHearthFlora._add_tube(l_sin, [knee, foot, foot + Vector3(0.0, 0.0, 0.10)], [0.034, 0.026, 0.042], [c_cream, Color(0.96, 0.94, 0.88), Color(0.88, 0.82, 0.70)], 6, 1.0, 2.0, 0.0, 0.0, 0.0)
					_add_mesh_child(lp, "ThighMesh", l_up, "sleek")
					_add_mesh_child(lp, "SinterShankMesh", l_sin, "sinter")

		"frost-trunker":
			# Barrel-chested shaggy 2.1 m wool-insulated plateau hexapod grazer with heat-exchanger trunk
			var b_sh := GhHearthFlora._new_buf()
			var c_wool := Color(0.84, 0.80, 0.72)
			var c_flank := Color(0.58, 0.48, 0.36)
			GhHearthFlora._add_tube(b_sh, [
				Vector3(0.0, 0.76, -0.78),
				Vector3(0.0, 0.86, -0.34),
				Vector3(0.0, 0.90, 0.12),
				Vector3(0.0, 0.84, 0.56),
				Vector3(0.0, 0.74, 0.76),
			], [0.22, 0.44, 0.48, 0.42, 0.25], [c_flank, c_wool, c_wool, c_wool, c_flank], 12, 2.2, 1.6, 0.0, 0.0, 0.0, 8, 0.05)
			_add_mesh_child(body_piv, "WoolTorsoMesh", b_sh, "shag")

			head_piv.position = Vector3(0.0, 0.76, 0.72)
			var hf := GhHearthFlora._new_buf()
			var h_tusk := GhHearthFlora._new_buf()
			# Broad furred head tapering into flexible downward-curving prehensile trunk-snout
			GhHearthFlora._add_tube(hf, [
				Vector3.ZERO,
				Vector3(0.0, 0.02, 0.24),
				Vector3(0.0, -0.10, 0.46),
				Vector3(0.0, -0.32, 0.56),
				Vector3(0.0, -0.50, 0.52),
			], [0.24, 0.20, 0.12, 0.075, 0.055], [c_wool, c_wool, c_flank, c_flank, Color(0.36, 0.30, 0.26)], 9, 1.5, 1.5, 0.0, 0.0, 0.0)
			for s: float in [-1.0, 1.0]:
				GhHearthFlora._add_tube(h_tusk, [
					Vector3(s * 0.13, -0.08, 0.32),
					Vector3(s * 0.19, -0.12, 0.48),
					Vector3(s * 0.17, -0.02, 0.58),
				], [0.032, 0.022, 0.006], [Color(0.94, 0.90, 0.80), Color(0.96, 0.93, 0.84), Color(0.92, 0.86, 0.74)], 6, 1.0, 1.5, 0.0, 0.0, 0.0)
			_add_mesh_child(head_piv, "HeadTrunkMesh", hf, "shag")
			_add_mesh_child(head_piv, "TuskMesh", h_tusk, "sinter")
			_add_corneal_eyes(head_piv, 0.165, 0.055, 0.18, 0.024, "eye_dark")

			tail_piv.position = Vector3(0.0, 0.74, -0.76)
			var tf := GhHearthFlora._new_buf()
			GhHearthFlora._add_tube(tf, [Vector3.ZERO, Vector3(0.0, -0.16, -0.24), Vector3(0.0, -0.32, -0.30)], [0.09, 0.07, 0.03], [c_wool, c_flank, c_flank], 6, 1.0, 1.5, 0.0, 0.0, 0.0)
			_add_mesh_child(tail_piv, "TailMesh", tf, "shag")

			var tz_arr := [0.46, 0.0, -0.48]
			for pair_i in 3:
				for side_i in 2:
					var li := pair_i * 2 + side_i
					var s := 1.0 if side_i == 0 else -1.0
					var lp := Node3D.new()
					lp.name = "Leg_%d" % li
					lp.position = Vector3(s * 0.32, 0.66, tz_arr[pair_i])
					body_piv.add_child(lp)
					var lb := GhHearthFlora._new_buf()
					GhHearthFlora._add_tube(lb, [
						Vector3.ZERO,
						Vector3(s * 0.08, -0.32, 0.02),
						Vector3(s * 0.06, -0.66, 0.04),
					], [0.12, 0.09, 0.095], [c_wool, c_flank, Color(0.24, 0.20, 0.18)], 8, 1.0, 1.5, 0.0, 0.0, 0.0)
					_add_mesh_child(lp, "PillarLegMesh", lb, "shag")

		"cinder-crawler":
			# Low, broad 1.55 m sulfur- & ember-sutured armored vent hexapod
			var b_cc := GhHearthFlora._new_buf()
			var b_cg := GhHearthFlora._new_buf()
			var c_bas := Color(0.16, 0.14, 0.13)
			var c_sul := Color(0.62, 0.48, 0.18)
			_add_ellipsoid(b_cc, Vector3(0.0, 0.34, 0.0), Vector3(0.38, 0.16, 0.62), c_bas, c_sul, 14, 8)
			for k in 3:
				var zz := 0.28 - float(k) * 0.26
				GhHearthFlora._add_tube(b_cg, [
					Vector3(-0.32, 0.44, zz),
					Vector3(0.0, 0.49, zz + 0.03),
					Vector3(0.32, 0.44, zz),
				], [0.012, 0.018, 0.012], [Color(1.0, 0.42, 0.10), Color(1.0, 0.66, 0.16), Color(1.0, 0.42, 0.10)], 5, 1.0, 1.0, 0.0, 0.0, 0.0)
			_add_mesh_child(body_piv, "ShellMesh", b_cc, "sulfide")
			_add_mesh_child(body_piv, "EmberSeams", b_cg, "glow")

			head_piv.position = Vector3(0.0, 0.32, 0.56)
			var hc := GhHearthFlora._new_buf()
			_add_ellipsoid(hc, Vector3(0.0, 0.0, 0.14), Vector3(0.18, 0.10, 0.18), c_bas, c_sul, 9, 6)
			_add_mesh_child(head_piv, "HeadMesh", hc, "sulfide")
			_add_corneal_eyes(head_piv, 0.125, 0.045, 0.22, 0.020, "eye_gold")

			tail_piv.position = Vector3(0.0, 0.30, -0.58)
			var tc := GhHearthFlora._new_buf()
			GhHearthFlora._add_tube(tc, [Vector3.ZERO, Vector3(0.0, -0.04, -0.32), Vector3(0.0, -0.06, -0.58)], [0.14, 0.08, 0.02], [c_bas, c_sul, c_bas], 7, 1.0, 1.5, 0.0, 0.0, 0.0)
			_add_mesh_child(tail_piv, "TailMesh", tc, "sulfide")

			var cz_arr := [0.32, 0.0, -0.32]
			for pair_i in 3:
				for side_i in 2:
					var li := pair_i * 2 + side_i
					var s := 1.0 if side_i == 0 else -1.0
					var lp := Node3D.new()
					lp.name = "Leg_%d" % li
					lp.position = Vector3(s * 0.30, 0.30, cz_arr[pair_i])
					body_piv.add_child(lp)
					var lb := GhHearthFlora._new_buf()
					GhHearthFlora._add_tube(lb, [
						Vector3.ZERO,
						Vector3(s * 0.28, 0.02, 0.0),
						Vector3(s * 0.38, -0.30, 0.02),
					], [0.058, 0.045, 0.032], [c_bas, c_sul, c_bas], 6, 1.0, 1.5, 0.0, 0.0, 0.0)
					_add_mesh_child(lp, "LegMesh", lb, "obsidian")

		"cavern-leaper":
			# Agile 1.85 m crane-hind-legged rock-fissure hexapod with swept whisker-tendrils
			var b_cl := GhHearthFlora._new_buf()
			var c_tan := Color(0.76, 0.68, 0.56)
			var c_pale := Color(0.90, 0.86, 0.76)
			GhHearthFlora._add_tube(b_cl, [
				Vector3(0.0, 0.66, -0.52),
				Vector3(0.0, 0.72, -0.14),
				Vector3(0.0, 0.74, 0.24),
				Vector3(0.0, 0.70, 0.48),
			], [0.10, 0.20, 0.20, 0.13], [c_tan, c_pale, c_tan, c_pale], 10, 1.5, 1.5, 0.0, 0.0, 0.0)
			_add_mesh_child(body_piv, "TorsoMesh", b_cl, "sleek")

			head_piv.position = Vector3(0.0, 0.72, 0.46)
			var hl := GhHearthFlora._new_buf()
			_add_ellipsoid(hl, Vector3(0.0, 0.03, 0.16), Vector3(0.13, 0.12, 0.18), c_tan, c_pale, 9, 6)
			for s: float in [-1.0, 1.0]:
				# Swept sensory whisker-tendrils
				GhHearthFlora._add_tube(hl, [
					Vector3(s * 0.08, 0.02, 0.26),
					Vector3(s * 0.28, 0.14, 0.05),
					Vector3(s * 0.44, 0.22, -0.34),
				], [0.016, 0.010, 0.004], [c_pale, c_tan, c_pale], 5, 1.0, 1.5, 0.0, 0.0, 0.0)
			_add_mesh_child(head_piv, "HeadMesh", hl, "sleek")
			_add_corneal_eyes(head_piv, 0.105, 0.058, 0.22, 0.024, "eye_amber")

			tail_piv.position = Vector3(0.0, 0.66, -0.50)
			var tl := GhHearthFlora._new_buf()
			GhHearthFlora._add_tube(tl, [Vector3.ZERO, Vector3(0.0, 0.04, -0.38), Vector3(0.0, 0.10, -0.74)], [0.08, 0.045, 0.015], [c_tan, c_pale, c_tan], 6, 1.0, 1.5, 0.0, 0.0, 0.0)
			_add_mesh_child(tail_piv, "TailMesh", tl, "sleek")

			var lz_arr := [0.28, -0.02, -0.36]
			for pair_i in 3:
				for side_i in 2:
					var li := pair_i * 2 + side_i
					var s := 1.0 if side_i == 0 else -1.0
					var lp := Node3D.new()
					lp.name = "Leg_%d" % li
					lp.position = Vector3(s * 0.17, 0.66, lz_arr[pair_i])
					body_piv.add_child(lp)
					var lb := GhHearthFlora._new_buf()
					if pair_i == 2:
						# Long crane-like folded jumping hind legs!
						GhHearthFlora._add_tube(lb, [
							Vector3.ZERO,
							Vector3(s * 0.24, 0.34, -0.28),
							Vector3(s * 0.26, -0.36, -0.44),
							Vector3(s * 0.22, -0.66, -0.08),
						], [0.085, 0.062, 0.040, 0.046], [c_tan, c_pale, c_tan, Color(0.32, 0.28, 0.24)], 7, 1.0, 1.5, 0.0, 0.0, 0.0)
					else:
						GhHearthFlora._add_tube(lb, [
							Vector3.ZERO,
							Vector3(s * 0.24, -0.18, 0.04),
							Vector3(s * 0.22, -0.66, 0.08),
						], [0.056, 0.042, 0.038], [c_tan, c_pale, Color(0.32, 0.28, 0.24)], 6, 1.0, 1.5, 0.0, 0.0, 0.0)
					_add_mesh_child(lp, "LegMesh", lb, "sleek")

	return root


## Build an unparented `XaFauna` / `XaFaunaWorld`-compatible rig dictionary for pooling & multi-biome placement
## (God's Hearth, Oidong Cold Hearths, High Rift Cold Hearths, and open-world `poly 5` / `poly 7`).
func build_rig_for_world(sp_key: String) -> Dictionary:
	var canon := sp_key.replace("_", "-")
	if not _templates.has(canon):
		canon = "fin-mouse"
	var inst := (_templates[canon] as Node3D).duplicate() as Node3D
	var head_n := inst.get_node_or_null("Body/HeadPivot") as Node3D
	var tail_n := inst.get_node_or_null("Body/TailPivot") as Node3D
	var legs: Array[Node3D] = []
	for li: int in range(6):
		var ln := inst.get_node_or_null("Body/Leg_%d" % li) as Node3D
		if ln != null:
			legs.append(ln)
	var wings: Array[Node3D] = []
	var w1l := inst.get_node_or_null("Body/Wing1_L") as Node3D
	var w1r := inst.get_node_or_null("Body/Wing1_R") as Node3D
	if w1l != null and w1r != null:
		# Note: in `fin-owl`, `Wing1_L` is +X (`side = +1`) and `Wing1_R` is -X (`side = -1`);
		# order `[-X, +X]` to match `XaFauna.pose_rig_at_time`'s `soarer` wing convention.
		wings.append(w1r)
		wings.append(w1l)
	var kind := "soarer" if canon == "fin-owl" else "hexapod"
	var hz := 0.85 if canon == "fin-owl" else (2.4 if canon in ["fin-mouse", "cinder-crawler"] else 1.35)
	return {
		"root": inst,
		"head": head_n,
		"tail": tail_n,
		"legs": legs,
		"wings": wings,
		"kind": kind,
		"stride_hz": hz,
	}


# ==============================================================================
# 3. ECOLOGICAL THERMAL-NICHE SPAWNER ACROSS ALL 5 GODOT STATIONS
# ==============================================================================

func clear_fauna() -> void:
	animals.clear()
	by_species.clear()
	species_anchors.clear()
	stats.clear()


func populate_station(station_id: String, parent: Node3D, sampler: RefCounted,
		spring_sites: Array, terrace_sites: Array, hearth_anchors: Array) -> Dictionary:
	clear_fauna()
	for sp: String in ALL_SPECIES:
		by_species[sp] = 0

	var fauna_root := Node3D.new()
	fauna_root.name = "EndemicCalderaFauna"
	parent.add_child(fauna_root)

	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var station_salt := station_id.hash() & 0x7fffffff

	# 1. FIN-MOUSE colonies clinging vertically (`climb` pitch) to single-pipe Caldera Hearth stalks beside golden tallow wax!
	var single_pipes: Array = []
	for ha_v: Variant in hearth_anchors:
		var ha: Dictionary = ha_v
		if str(ha.get("species", "")) == "caldera_hearth":
			single_pipes.append(ha)
	var trunk_list := single_pipes if not single_pipes.is_empty() else hearth_anchors.duplicate()
	if trunk_list.is_empty():
		trunk_list.append({"pos": Vector3(cx + 22.0, float(sampler.call("terrain_h", cx + 22.0, cz + 18.0)), cz + 18.0), "r": 0.45, "h": 12.0})
	var max_trees := mini(7, trunk_list.size())
	for ti in max_trees:
		var tr: Dictionary = trunk_list[ti]
		var tp: Vector3 = tr["pos"]
		var tr_r := clampf(float(tr.get("r", 0.55)) * 0.46, 0.25, 0.36)
		var tr_h := maxf(6.0, float(tr.get("h", 11.0)))
		var n_mice := 2 + (ti % 2)
		for mi_k in n_mice:
			var u1 := KRand.unit(KRand.cell(station_salt + 101, ti, mi_k))
			var u2 := KRand.unit(KRand.cell(station_salt + 103, ti, mi_k))
			var ang := u1 * TAU
			var cy := tp.y + lerpf(1.65, minf(5.0, tr_h * 0.42), u2)
			var mp := Vector3(tp.x + cos(ang) * tr_r, cy, tp.z + sin(ang) * tr_r)
			_spawn_animal(fauna_root, "fin-mouse", mp, ang + PI, lerpf(0.88, 1.14, u2), {
				"behavior": "climb",
				"trunk_pos": tp,
				"trunk_r": tr_r,
				"trunk_ang": ang,
				"base_y": cy,
				"phase": u1 * 12.0,
			})

	# 2. FIN-OWL thermal-plume kettles wheeling & banking in 3D orbits over Hearth groves & boiling springs!
	var plume_hubs: Array = []
	if not hearth_anchors.is_empty():
		var hp: Vector3 = (hearth_anchors[0] as Dictionary)["pos"]
		plume_hubs.append(Vector3(hp.x, hp.y + 18.5, hp.z))
	if not spring_sites.is_empty():
		var sp0: Vector3 = (spring_sites[0] as Dictionary)["pos"]
		plume_hubs.append(Vector3(sp0.x, sp0.y + 21.0, sp0.z))
	if plume_hubs.size() < 2:
		plume_hubs.append(Vector3(cx, float(sampler.call("terrain_h", cx, cz)) + 20.0, cz))

	for pi in mini(3, plume_hubs.size()):
		var hub: Vector3 = plume_hubs[pi]
		var n_owls := 4 + (pi % 2)
		for oi in n_owls:
			var u1 := KRand.unit(KRand.cell(station_salt + 211, pi, oi))
			var u2 := KRand.unit(KRand.cell(station_salt + 213, pi, oi))
			var ang := float(oi) / float(n_owls) * TAU + u1 * 0.5
			var orb_r := lerpf(13.0, 28.0, u1)
			var alt := hub.y + lerpf(-2.5, 9.5, u2)
			var dir := 1.0 if (oi % 2 == 0) else -1.0
			var omega := lerpf(0.18, 0.27, u2) * dir
			var start_p := Vector3(hub.x + cos(ang) * orb_r, alt, hub.z + sin(ang) * orb_r)
			_spawn_animal(fauna_root, "fin-owl", start_p, ang + (PI * 0.5 if dir > 0.0 else -PI * 0.5), lerpf(0.94, 1.24, u1), {
				"behavior": "soar",
				"hub": Vector3(hub.x, alt, hub.z),
				"orb_r": orb_r,
				"ang0": ang,
				"omega": omega,
				"bank": -0.34 * dir,
				"phase": u1 * 10.0,
			})

	# 3. HEARTH-STALKER ambush predators crouched & prowling in open sightlines on warm 20-42 °C coal-moss aprons near Hearth groves!
	var n_stalkers := 3 if station_id == "ventgrove" else 2
	for si in n_stalkers:
		var ref_p := Vector2(cx, cz)
		if si < hearth_anchors.size():
			var hp2: Vector3 = (hearth_anchors[mini(si * 3, hearth_anchors.size() - 1)] as Dictionary)["pos"]
			ref_p = Vector2(hp2.x, hp2.z)
		var spot := _find_dry_ground_clear_of_trees(sampler, bx, spring_sites, hearth_anchors, ref_p, 8.5 + float(si) * 12.0, 155.0, 0.24, 6.8, station_salt + 307 + si)
		var sy := float(sampler.call("terrain_h", spot.x, spot.y))
		var syaw := KRand.unit(KRand.cell(station_salt + 311, si, 1)) * TAU
		_spawn_animal(fauna_root, "hearth-stalker", Vector3(spot.x, sy, spot.y), syaw, lerpf(1.02, 1.18, float(si) * 0.5), {
			"behavior": "ambush" if si == 0 else "prowl",
			"home": spot,
			"reach": 9.5,
			"speed": 1.05,
			"phase": float(si) * 3.7,
		})

	# 4. SINTER-STRIDER wading flocks in Mammoth travertine rimstone gours (`terraces`) & shallow warm shoals / pool margins!
	var wader_pts: Array = []
	if not terrace_sites.is_empty():
		for ti2 in mini(9, terrace_sites.size()):
			var ts: Dictionary = terrace_sites[ti2]
			var tp2: Vector3 = ts["pos"]
			var tr2 := maxf(2.0, float(ts.get("r", 5.0)) * 0.36)
			var u_w := KRand.unit(KRand.cell(station_salt + 401, ti2, 1))
			var a_w := u_w * TAU
			var wx := tp2.x + cos(a_w) * tr2 * 0.55
			var wz := tp2.z + sin(a_w) * tr2 * 0.55
			var wy := maxf(float(sampler.call("terrain_h", wx, wz)), tp2.y - 0.24)
			wader_pts.append(Vector3(wx, wy, wz))
	# Supplement with shallow lake shoals or hot-spring bacterial apron margins so every station has >= 4 sinter-striders!
	if wader_pts.size() < 5:
		for q in 48:
			if wader_pts.size() >= 6:
				break
			var ux := lerpf(bx.x + 28.0, bx.z - 28.0, KRand.unit(KRand.cell(station_salt + 419, q, 1)))
			var uz := lerpf(bx.y + 28.0, bx.w - 28.0, KRand.unit(KRand.cell(station_salt + 419, q, 2)))
			var gy := float(sampler.call("terrain_h", ux, uz))
			var wy2 := float(sampler.call("water_h", ux, uz))
			var depth := wy2 - gy
			if depth >= 0.04 and depth <= 0.65 and not _inside_deep_spring(ux, uz, spring_sites, -2.5):
				wader_pts.append(Vector3(ux, wy2 - minf(0.26, depth * 0.72), uz))
	if wader_pts.size() < 4 and not spring_sites.is_empty():
		var sp_ref: Dictionary = spring_sites[0]
		var sp_p: Vector3 = sp_ref["pos"]
		var sp_r := float(sp_ref["r"])
		for k_w in 5:
			var aw := float(k_w) * 0.34 + 0.4
			var rw := sp_r + 2.8 + float(k_w % 2) * 1.8
			var wx2 := sp_p.x + cos(aw) * rw
			var wz2 := sp_p.z + sin(aw) * rw
			if wx2 > bx.x + 12.0 and wx2 < bx.z - 12.0 and wz2 > bx.y + 12.0 and wz2 < bx.w - 12.0:
				var gy2 := float(sampler.call("terrain_h", wx2, wz2))
				wader_pts.append(Vector3(wx2, gy2, wz2))
	for wi in wader_pts.size():
		var wp: Vector3 = wader_pts[wi]
		var wyaw := KRand.unit(KRand.cell(station_salt + 431, wi, 1)) * TAU
		_spawn_animal(fauna_root, "sinter-strider", wp, wyaw, lerpf(0.92, 1.12, float(wi % 3) * 0.4), {
			"behavior": "wade",
			"home": Vector2(wp.x, wp.z),
			"base_y": wp.y,
			"phase": float(wi) * 2.1,
		})

	# 5. FROST-TRUNKER grazing herds (adults + calves!) on the cool Kobresia meadow clearings!
	var n_herds := 2
	for hi in n_herds:
		var h_seed := Vector2(cx + (-85.0 if hi == 0 else 92.0), cz + (74.0 if hi == 0 else -68.0))
		var h_ctr := _find_dry_ground(sampler, bx, spring_sites, h_seed, 10.0, 190.0, 0.24, station_salt + 503 + hi)
		var drift_yaw := KRand.unit(KRand.cell(station_salt + 509, hi, 1)) * TAU
		var herd_n := 6 if hi == 0 else 4
		for mi2 in herd_n:
			var u1 := KRand.unit(KRand.cell(station_salt + 521, hi, mi2))
			var u2 := KRand.unit(KRand.cell(station_salt + 523, hi, mi2))
			var a_h := float(mi2) / float(herd_n) * TAU + u1 * 0.45
			var r_h := 0.0 if mi2 == 0 else lerpf(3.6, 11.5, u2)
			var hx := clampf(h_ctr.x + cos(a_h) * r_h, bx.x + 16.0, bx.z - 16.0)
			var hz := clampf(h_ctr.y + sin(a_h) * r_h, bx.y + 16.0, bx.w - 16.0)
			var hy := float(sampler.call("terrain_h", hx, hz))
			if float(sampler.call("water_h", hx, hz)) > hy - 0.1 or _inside_deep_spring(hx, hz, spring_sites, 3.0):
				continue
			var is_calf := mi2 >= herd_n - 2
			_spawn_animal(fauna_root, "frost-trunker", Vector3(hx, hy, hz), drift_yaw + (u1 - 0.5) * 0.85,
					0.62 if is_calf else lerpf(0.95, 1.15, u2), {
				"behavior": "walk" if (mi2 % 3 == 1) else "graze",
				"home": h_ctr,
				"reach": 14.0,
				"speed": 0.65,
				"phase": u1 * 9.0 + float(mi2),
			})

	# 6. CINDER-CRAWLER clusters foraging along hot sulfur fumarole & boiling spring aprons!
	var hot_hub := Vector2(cx + 28.0, cz + 18.0)
	if not spring_sites.is_empty():
		var sp_h: Dictionary = spring_sites[mini(1, spring_sites.size() - 1)]
		var sp_hp: Vector3 = sp_h["pos"]
		var sp_hr := float(sp_h["r"])
		hot_hub = Vector2(sp_hp.x + sp_hr + 4.5, sp_hp.z + 2.5)
	hot_hub = _find_dry_ground(sampler, bx, spring_sites, hot_hub, 2.0, 95.0, 0.36, station_salt + 607)
	for ci in 4:
		var ac := float(ci) / 4.0 * TAU + 0.35
		var rc := 0.0 if ci == 0 else lerpf(1.8, 4.4, float(ci % 2))
		var ccx := clampf(hot_hub.x + cos(ac) * rc, bx.x + 12.0, bx.z - 12.0)
		var ccz := clampf(hot_hub.y + sin(ac) * rc, bx.y + 12.0, bx.w - 12.0)
		var ccy := float(sampler.call("terrain_h", ccx, ccz))
		if float(sampler.call("water_h", ccx, ccz)) <= ccy - 0.05 and not _inside_deep_spring(ccx, ccz, spring_sites, 1.0):
			_spawn_animal(fauna_root, "cinder-crawler", Vector3(ccx, ccy, ccz), ac + 1.1, lerpf(0.90, 1.12, float(ci) * 0.25), {
				"behavior": "scurry",
				"home": hot_hub,
				"reach": 6.5,
				"speed": 0.85,
				"phase": float(ci) * 1.9,
			})

	# 7. CAVERN-LEAPER colony on rocky obsidian-pancake crags, ring-fault talus, or gorge benches!
	var crag_spot := _find_rocky_ground(sampler, bx, spring_sites, Vector2(cx - 75.0, cz - 65.0), station_salt + 701)
	for li2 in 4:
		var al := float(li2) / 4.0 * TAU + 0.5
		var rl := 0.0 if li2 == 0 else lerpf(2.4, 5.8, float(li2) * 0.3)
		var lx := clampf(crag_spot.x + cos(al) * rl, bx.x + 14.0, bx.z - 14.0)
		var lz := clampf(crag_spot.y + sin(al) * rl, bx.y + 14.0, bx.w - 14.0)
		var ly := float(sampler.call("terrain_h", lx, lz))
		if float(sampler.call("water_h", lx, lz)) <= ly - 0.08:
			_spawn_animal(fauna_root, "cavern-leaper", Vector3(lx, ly, lz), al + PI * 0.55, lerpf(0.88, 1.10, float(li2) * 0.25), {
				"behavior": "perch",
				"phase": float(li2) * 2.4,
			})

	# Pre-pose every animal at t = 0.35 s so initial frame & headless checks show natural live gaits & banked wings!
	step(0.35, sampler, Vector3(cx, 20.0, cz))

	stats = {
		"total": animals.size(),
		"species_count": _count_active_species(),
		"by_species": by_species.duplicate(),
	}
	return stats


func _count_active_species() -> int:
	var n := 0
	for k: String in by_species.keys():
		if int(by_species[k]) > 0:
			n += 1
	return n


static func _inside_deep_spring(wx: float, wz: float, spring_sites: Array, margin: float) -> bool:
	for sp_v: Variant in spring_sites:
		var sp: Dictionary = sp_v
		var p: Vector3 = sp["pos"]
		var r := float(sp["r"])
		if Vector2(wx - p.x, wz - p.z).length() < r + margin:
			return true
	return false


static func _find_dry_ground_clear_of_trees(sampler: RefCounted, bx: Vector4, spring_sites: Array, hearth_anchors: Array, near: Vector2, r_min: float, r_max: float, max_slope: float, min_tree_dist: float, salt: int) -> Vector2:
	var r := r_min
	while r <= r_max:
		var n_a := maxi(16, int(round(TAU * r / 10.0)))
		for k in n_a:
			var a := float(k) / float(n_a) * TAU + KRand.unit(KRand.cell(salt, int(r), k)) * 0.4
			var x := near.x + cos(a) * r
			var z := near.y + sin(a) * r
			if x < bx.x + 18.0 or x > bx.z - 18.0 or z < bx.y + 18.0 or z > bx.w - 18.0:
				continue
			var gy := float(sampler.call("terrain_h", x, z))
			if float(sampler.call("water_h", x, z)) > gy - 0.12 or float(sampler.call("slope", x, z)) > max_slope:
				continue
			if _inside_deep_spring(x, z, spring_sites, 3.8):
				continue
			var clear_tr := true
			for ha_v: Variant in hearth_anchors:
				var hp: Vector3 = (ha_v as Dictionary)["pos"]
				if Vector2(x - hp.x, z - hp.z).length() < min_tree_dist:
					clear_tr = false
					break
			if clear_tr:
				return Vector2(x, z)
		r += 10.0
	return _find_dry_ground(sampler, bx, spring_sites, near, r_min, r_max, max_slope, salt)


static func _find_dry_ground(sampler: RefCounted, bx: Vector4, spring_sites: Array, near: Vector2, r_min: float, r_max: float, max_slope: float, salt: int) -> Vector2:
	var r := r_min
	while r <= r_max:
		var n_a := maxi(12, int(round(TAU * r / 12.0)))
		for k in n_a:
			var a := float(k) / float(n_a) * TAU + KRand.unit(KRand.cell(salt, int(r), k)) * 0.4
			var x := near.x + cos(a) * r
			var z := near.y + sin(a) * r
			if x < bx.x + 18.0 or x > bx.z - 18.0 or z < bx.y + 18.0 or z > bx.w - 18.0:
				continue
			var gy := float(sampler.call("terrain_h", x, z))
			var wy := float(sampler.call("water_h", x, z))
			if wy > gy - 0.12:
				continue
			if float(sampler.call("slope", x, z)) > max_slope:
				continue
			if _inside_deep_spring(x, z, spring_sites, 3.5):
				continue
			return Vector2(x, z)
		r += 12.0
	return Vector2(clampf(near.x, bx.x + 24.0, bx.z - 24.0), clampf(near.y, bx.y + 24.0, bx.w - 24.0))


static func _find_rocky_ground(sampler: RefCounted, bx: Vector4, spring_sites: Array, near: Vector2, salt: int) -> Vector2:
	var best := _find_dry_ground(sampler, bx, spring_sites, near, 8.0, 180.0, 0.48, salt)
	var best_score := -1e9
	for q in 56:
		var x := lerpf(bx.x + 24.0, bx.z - 24.0, KRand.unit(KRand.cell(salt + 19, q, 1)))
		var z := lerpf(bx.y + 24.0, bx.w - 24.0, KRand.unit(KRand.cell(salt + 19, q, 2)))
		var gy := float(sampler.call("terrain_h", x, z))
		var wy := float(sampler.call("water_h", x, z))
		var sl := float(sampler.call("slope", x, z))
		if wy > gy - 0.15 or sl > 0.52 or _inside_deep_spring(x, z, spring_sites, 4.0):
			continue
		var score := sl * 24.0 + gy * 0.35
		if score > best_score:
			best_score = score
			best = Vector2(x, z)
	return best


func _spawn_animal(parent: Node3D, sp: String, pos: Vector3, yaw: float, sc: float, extra: Dictionary) -> void:
	if not _templates.has(sp):
		return
	var inst := (_templates[sp] as Node3D).duplicate() as Node3D
	var idx := int(by_species.get(sp, 0))
	inst.name = "%s_%d" % [sp, idx]
	inst.position = pos
	inst.scale = Vector3.ONE * sc

	var beh := str(extra.get("behavior", "idle"))
	if beh == "climb":
		# Pitch nose-up clinging against the vertical fluted Hearth heat-pipe trunk!
		inst.rotation_order = EULER_ORDER_YXZ
		inst.rotation = Vector3(-1.26, yaw, 0.0)
	else:
		inst.rotation_order = EULER_ORDER_YXZ
		inst.rotation = Vector3(0.0, yaw, 0.0)

	# Inspector pick collider (`I` in BiomeTestbed shows full species name, binomial & thermosynthetic niche)
	var info: Dictionary = SPECIES_INFO.get(sp, {})
	var sb := StaticBody3D.new()
	sb.name = "InspectBody"
	sb.collision_layer = 1
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = float(info.get("radius", 0.9))
	cs.shape = sph
	cs.position = Vector3(0.0, sph.radius * 0.65, 0.0)
	sb.add_child(cs)
	var meta := {
		"id": "godshearth/fauna/" + sp,
		"name": str(info.get("name", sp)),
		"label": str(info.get("name", sp)),
		"inspectLabel": str(info.get("name", sp)) + " — " + str(info.get("note", "")),
		"kind": "fauna",
		"species": sp,
		"role": str(info.get("role", "fauna")),
	}
	inst.set_meta("krator", meta)
	sb.set_meta("krator", meta)
	inst.add_child(sb)
	parent.add_child(inst)

	var body_n := inst.get_node_or_null("Body") as Node3D
	var head_n := inst.get_node_or_null("Body/HeadPivot") as Node3D
	var tail_n := inst.get_node_or_null("Body/TailPivot") as Node3D
	var legs: Array = []
	for li in 6:
		var ln := inst.get_node_or_null("Body/Leg_%d" % li) as Node3D
		if ln != null:
			legs.append(ln)
	var w1_l := inst.get_node_or_null("Body/Wing1_L") as Node3D
	var w1_r := inst.get_node_or_null("Body/Wing1_R") as Node3D
	var w2_l := inst.get_node_or_null("Body/Wing2_L") as Node3D
	var w2_r := inst.get_node_or_null("Body/Wing2_R") as Node3D

	var rec := {
		"species": sp,
		"node": inst,
		"body": body_n,
		"head": head_n,
		"tail": tail_n,
		"legs": legs,
		"w1_l": w1_l,
		"w1_r": w1_r,
		"w2_l": w2_l,
		"w2_r": w2_r,
		"pos": pos,
		"yaw": yaw,
		"scale": sc,
		"behavior": beh,
		"phase": float(extra.get("phase", 0.0)),
		"extra": extra,
	}
	animals.append(rec)
	by_species[sp] = idx + 1
	if not species_anchors.has(sp):
		species_anchors[sp] = pos


# ==============================================================================
# 4. REAL-TIME ARTICULATED HEXAPOD GAIT, CLIMB, WADE, AMBUSH & SOAR ANIMATION
# ==============================================================================

func step(dt: float, sampler: RefCounted, cam_pos: Vector3) -> void:
	_clock += dt
	var t := _clock
	for a_v: Variant in animals:
		var A: Dictionary = a_v
		var n := A["node"] as Node3D
		if n == null or not is_instance_valid(n):
			continue
		if n.global_position.distance_squared_to(cam_pos) > 720.0 * 720.0:
			continue
		var beh := str(A["behavior"])
		var ph := float(A["phase"])
		var head_n := A["head"] as Node3D
		var tail_n := A["tail"] as Node3D
		var body_n := A["body"] as Node3D
		var legs: Array = A["legs"]
		var ex: Dictionary = A["extra"]

		match beh:
			"soar":
				# 3D banked circular thermal-plume orbit + slow wing-beat glide cycle
				var hub: Vector3 = ex["hub"]
				var orb_r := float(ex["orb_r"])
				var ang := float(ex["ang0"]) + t * float(ex["omega"])
				var bob := 1.4 * sin(t * 0.72 + ph)
				n.position = Vector3(hub.x + cos(ang) * orb_r, hub.y + bob, hub.z + sin(ang) * orb_r)
				var tangent_yaw := ang + (PI * 0.5 if float(ex["omega"]) > 0.0 else -PI * 0.5) + PI * 0.5
				var bank := float(ex["bank"]) + 0.08 * sin(t * 1.1 + ph)
				n.rotation = Vector3(0.06 * cos(t * 0.72 + ph), tangent_yaw, bank)
				# Occasional wing pulse between long thermal glides
				var pulse := pow(maxf(0.0, sin(t * 0.55 + ph)), 3.0)
				var flap := (0.10 + 0.34 * pulse) * sin(t * 4.2 + ph)
				var w1l := A["w1_l"] as Node3D
				var w1r := A["w1_r"] as Node3D
				var w2l := A["w2_l"] as Node3D
				var w2r := A["w2_r"] as Node3D
				if w1l != null and w1r != null:
					w1l.rotation.z = flap + 0.08
					w1r.rotation.z = -flap - 0.08
				if w2l != null and w2r != null:
					w2l.rotation.z = flap * 0.75 + 0.05
					w2r.rotation.z = -flap * 0.75 - 0.05
				if tail_n != null:
					tail_n.rotation.y = 0.12 * sin(t * 1.4 + ph)

			"climb":
				# Vertical trunk-clinging tallow-forager: subtle scurrying height bob & alternating tripod reach!
				var tp: Vector3 = ex["trunk_pos"]
				var tr_r := float(ex["trunk_r"])
				var tang := float(ex["trunk_ang"]) + 0.16 * sin(t * 0.55 + ph)
				var cy := float(ex["base_y"]) + 0.28 * sin(t * 0.8 + ph)
				n.position = Vector3(tp.x + cos(tang) * tr_r, cy, tp.z + sin(tang) * tr_r)
				n.rotation = Vector3(-1.26 + 0.06 * sin(t * 2.2 + ph), tang + PI, 0.0)
				_animate_tripod_legs(legs, t * 5.2 + ph, 0.34)
				if head_n != null:
					head_n.rotation = Vector3(0.18 * sin(t * 4.6 + ph), 0.22 * cos(t * 3.1 + ph), 0.0)
				if tail_n != null:
					tail_n.rotation.y = 0.28 * sin(t * 2.6 + ph)

			"ambush":
				# Low crouched Hearth-stalker on warm coal-moss: deep slow breathing, scanning predator head, twitching tail tip
				if body_n != null:
					body_n.position.y = -0.10 + 0.018 * sin(t * 1.6 + ph)
				if head_n != null:
					head_n.rotation = Vector3(-0.06 + 0.04 * sin(t * 1.1 + ph), 0.32 * sin(t * 0.52 + ph), 0.0)
				if tail_n != null:
					tail_n.rotation.y = 0.22 * sin(t * 1.9 + ph)
				_animate_tripod_legs(legs, ph, 0.08)

			"prowl", "walk", "scurry":
				# Active ground patrol / herd drift on terrain_h
				var home: Vector2 = ex["home"]
				var reach := float(ex.get("reach", 8.0))
				var spd := float(ex.get("speed", 0.8))
				var loop_a := ph + t * (spd / maxf(3.0, reach))
				var rx := home.x + cos(loop_a) * reach * 0.65
				var rz := home.y + sin(loop_a * 0.85) * reach * 0.55
				if sampler != null:
					var gy := float(sampler.call("terrain_h", rx, rz))
					var wy := float(sampler.call("water_h", rx, rz))
					if wy <= gy - 0.08:
						var prev_p := n.position
						n.position = Vector3(rx, gy, rz)
						var dv := Vector2(rx - prev_p.x, rz - prev_p.z)
						if dv.length_squared() > 1e-6:
							n.rotation.y = atan2(dv.x, dv.y)
				var freq := 6.5 if beh == "scurry" else 3.4
				_animate_tripod_legs(legs, t * freq + ph, 0.36 if beh != "scurry" else 0.28)
				if body_n != null:
					body_n.position.y = 0.025 * absf(sin(t * freq + ph))
				if head_n != null:
					head_n.rotation.y = 0.14 * sin(t * 1.3 + ph)
				if tail_n != null:
					tail_n.rotation.y = 0.18 * sin(t * 2.4 + ph)

			"wade":
				# Stilt-legged sinter-strider dipping curved bill to skim thermophilic bacterial mat
				var skim := smoothstep(-0.2, 0.75, sin(t * 0.85 + ph))
				if head_n != null:
					head_n.rotation = Vector3(lerpf(-0.08, 0.56, skim), 0.16 * sin(t * 1.1 + ph), 0.0)
				_animate_tripod_legs(legs, t * 1.8 + ph, 0.16 * (1.0 - skim))
				if tail_n != null:
					tail_n.rotation.x = 0.10 * skim

			"graze":
				# Frost-trunker grazing Kobresia sward with chewing trunk-bob & ear/tail swish
				var graze_bow := smoothstep(-0.35, 0.55, sin(t * 0.62 + ph))
				if head_n != null:
					head_n.rotation = Vector3(lerpf(0.04, 0.44, graze_bow) + 0.05 * sin(t * 4.2 + ph), 0.15 * sin(t * 0.9 + ph), 0.0)
				if tail_n != null:
					tail_n.rotation.z = 0.20 * sin(t * 2.1 + ph)
				_animate_tripod_legs(legs, t * 1.4 + ph, 0.10 * (1.0 - graze_bow))

			_:
				# Perched cavern-leaper scanning from obsidian crag
				if head_n != null:
					head_n.rotation = Vector3(0.06 * sin(t * 1.5 + ph), 0.28 * sin(t * 0.75 + ph), 0.0)
				if tail_n != null:
					tail_n.rotation.x = 0.12 * sin(t * 1.8 + ph)


static func _animate_tripod_legs(legs: Array, phase: float, amp: float) -> void:
	# Alternating Krator hexapod tripod gait: (L0, R1, L2) vs (R0, L1, R2) -> indices (0, 3, 4) vs (1, 2, 5)
	for li in legs.size():
		var ln := legs[li] as Node3D
		if ln == null:
			continue
		var tripod_b := (li == 1 or li == 2 or li == 5)
		var p := phase + (PI if tripod_b else 0.0)
		ln.rotation.x = sin(p) * amp
