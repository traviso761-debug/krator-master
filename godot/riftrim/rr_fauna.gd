extends RefCounted
## RIFT RIM THREE-SUBBIOME NATIVE FAUNA (`godot/riftrim/rr_fauna.gd`).
## Articulated, 1K-PBR-dressed, 60 FPS animated wildlife segregated strictly across the North, South, and West Rift Rim
## (`biomes/riftrim/PLAN.md` §2, §6, §8) and pickable via BiomeTestbed's Object Inspector (`I`):
##
## NORTH RIM — "THE GLASS RIM" GUILD (`guild = "north"`, stations `lakes`, `hearths`; 0.97–1.00 atm, Dsc):
##   1. `prism-skimmer`        (2.6 m span four-winged iridescent teal-violet glass-winged lake skimmer hovering &
##                              darting over algal lakes and glass-cane shallows with a glowing violet tail-lantern)
##   2. `bell-horn-stag`       (2.9 m six-limbed silver-teal winter-furred montane browser crowned with branching
##                              translucent ice-cyan crystal-keratin antlers that pipe sunlight like Frost Frill fins)
##   3. `wall-fowler-cragwing` (5.2 m span barred slate-and-teal cliff-nesting flyer of the N-Rim's 3.7 km lake walls
##                              — the quarry of the Fellgang Fowlers, `PLAN.md` L472 — with hooked wing-claws & crest)
##
## SOUTH RIM — "THE BLACK RIM" GUILD (`guild = "south"`, stations `barrens`, `pass`; 0.58–0.88 atm, ET/HF):
##   4. `black-sun-basker`     (2.6 m low armored obsidian-violet hexapod alpine grazer with raised dorsal solar-sail
##                              plates veined in glowing rust-crimson that drink the fierce high-altitude sun)
##   5. `frost-wool-strider`   (2.8 m shaggy bone-white & slate-rust six-legged high-barrens leaper with sweeping
##                              spiral dark horns and barrel thin-air chest, browsing iris-lichen & sailwort)
##   6. `lobelia-night-hunter` (3.2 m sleek frost-furred charcoal-indigo barrens predator whose glowing ice-blue
##                              bioluminescent throat-lantern mimics a `lantern_lobelia` beacon at dusk!)
##
## WEST RIFT HIGHLAND — "THE VEILED RIM" GUILD (`guild = "west"`, stations `escarpment`, `gorge`; 1.32–1.54 atm):
##   7. `veil-drake-glider`    (4.4 m span six-limbed copper-and-emerald cloud-belt glider trailing golden filament
##                              fringes that mimic `veil_thread`, banking through Mist Frill groves & Chimes Gorge)
##   8. `dalab-pack-saurian`   (3.4 m stocky crested cold-modded Dalab woolly saurian — `PLAN.md` L187 "Dalab lizards,
##                              the cold-modded strain" — clad in thick copper-russet fleece with a broad frill crest)
##   9. `mist-cup-drinker`     (1.4 m iridescent copper-emerald hovering cloud-forager with a curved proboscis-beak
##                              that sips pooled fog-water from `mist_cup` ground-bromeliad tanks)

const RfGeo := preload("res://rift/rf_alien_flora.gd")
const RfFaunaLib := preload("res://rift/rf_fauna.gd")
const KRand := preload("res://tests/rand/krand.gd")

const NORTH_SPECIES := ["prism-skimmer", "bell-horn-stag", "wall-fowler-cragwing"]
const SOUTH_SPECIES := ["black-sun-basker", "frost-wool-strider", "lobelia-night-hunter"]
const WEST_SPECIES := ["veil-drake-glider", "dalab-pack-saurian", "mist-cup-drinker"]

const SPECIES_INFO := {
	"prism-skimmer": {
		"name": "Prism-Wing Lake Skimmer (Vitropteryx lacustris)",
		"guild": "north",
		"role": "lake_skimmer",
		"radius": 1.35,
		"note": "North Glass Rim (0.97 atm) · Four-winged iridescent teal-violet lake skimmer hovering among Glass Canes with a glowing violet tail-beacon",
	},
	"bell-horn-stag": {
		"name": "Glass-Antlered Bell-Stag (Crystalloceros campanula)",
		"guild": "north",
		"role": "glass_browser",
		"radius": 1.65,
		"note": "North Glass Rim (0.97–1.00 atm) · Six-limbed silver-teal montane browser carrying translucent ice-cyan antlers that pipe low sunlight; feeds on Bell-Fir winter seeds",
	},
	"wall-fowler-cragwing": {
		"name": "North-Wall Fowler's Cragwing (Rupivolans septentrionalis)",
		"guild": "north",
		"role": "cliff_flyer",
		"radius": 2.45,
		"note": "North Glass Rim Escarpments (0.97 atm) · 5.2 m cliff-nesting thermal flyer of the 3.7 km lake walls whose eggs and down sustain the Fellgang Fowlers",
	},
	"black-sun-basker": {
		"name": "Obsidian Solar-Sail Basker (Heliopeltis melas)",
		"guild": "south",
		"role": "solar_grazer",
		"radius": 1.45,
		"note": "South Black Rim (0.58–0.88 atm) · Low armored black-violet hexapod whose dorsal crimson-veined solar plates drink fierce high-altitude sunlight beside Sun Rosettes",
	},
	"frost-wool-strider": {
		"name": "Fell-Wool Spiral-Horn Strider (Oreamnosobarus nivicola)",
		"guild": "south",
		"role": "alpine_grazer",
		"radius": 1.55,
		"note": "South Black Rim & Outer Wall Pass (0.58–0.88 atm) · Shaggy bone-white six-legged tor leaper with huge thin-air lungs and spiral horns, grazing Iris Lichen & Sailwort",
	},
	"lobelia-night-hunter": {
		"name": "Blue-Beacon Barrens Prowler (Nyctovenator lobeliae)",
		"guild": "south",
		"role": "beacon_predator",
		"radius": 1.65,
		"note": "South Black Rim (0.88 atm) · Frost-furred charcoal-indigo predator whose glowing ice-blue throat-lantern mimics a Lantern Lobelia spire in the freezing dusk",
	},
	"veil-drake-glider": {
		"name": "Copper-Veiled Mist-Drake (aurovelum nebulosum)",
		"guild": "west",
		"role": "fog_glider",
		"radius": 2.10,
		"note": "West Veiled Rim Cloud Belt (1.32–1.54 atm) · Six-limbed cloud-forest glider camouflaged with streaming copper-gold patagial fringes that mimic Veil Thread",
	},
	"dalab-pack-saurian": {
		"name": "Cold-Modded Dalab Fleece-Saurian (brontotherium dalabense)",
		"guild": "west",
		"role": "crested_browser",
		"radius": 1.85,
		"note": "West Veiled Rim & Ledge Basin (1.32–1.54 atm) · Thick-fleeced copper-russet crested saurian engineered by Dalab's genepriests for cold cloud-belt portage and Cork-Oak browsing",
	},
	"mist-cup-drinker": {
		"name": "Proboscis Mist-Cup Hummer (Nectariornis cupula)",
		"guild": "west",
		"role": "cup_hoverer",
		"radius": 0.85,
		"note": "West Veiled Rim (1.32–1.54 atm) · Iridescent emerald-and-copper hovering cloud-forager whose decurved bill sips fog-water from Mist-Cup bromeliad tanks",
	},
}

var _mats := {}
var _meshes := {}
var _built_protos := false

var animals: Array = []
var by_species := {}
var species_anchors := {}
var stats := {}
var _clock := 0.0


# ==============================================================================
# 1. 1K PBR MATERIALS & SHARED MESH HELPERS
# ==============================================================================

func ensure_prototypes(lib_dir: String, tex_fn: Callable) -> void:
	if _built_protos:
		return
	_built_protos = true
	_build_materials(lib_dir, tex_fn)
	_build_all_species_meshes()


func _make_pbr(lib_dir: String, tex_fn: Callable, folder: String, desat: float, n_scale: float,
		r_lift: float, rough_k: float, silk_back := 0.0, irid := false,
		ir_a := Vector3(0.86, 1.12, 1.10), ir_b := Vector3(1.22, 0.84, 1.32)) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = KratorBiome.BARK
	sm.set_shader_parameter("srgb_vcol", false)
	sm.set_shader_parameter("rough_k", rough_k)
	sm.set_shader_parameter("silk_back_k", silk_back)
	var at: Texture2D = tex_fn.call(lib_dir + folder + "/albedo.jpg", "albedo")
	if at != null:
		sm.set_shader_parameter("albedo_tex", at); sm.set_shader_parameter("has_tex", true); sm.set_shader_parameter("desat_gain", desat)
	var nt: Texture2D = tex_fn.call(lib_dir + folder + "/normal.jpg", "normal")
	if nt != null:
		sm.set_shader_parameter("normal_tex", nt); sm.set_shader_parameter("has_normal", true); sm.set_shader_parameter("normal_scale", n_scale)
	var rt: Texture2D = tex_fn.call(lib_dir + folder + "/roughness.png", "data")
	if rt != null:
		sm.set_shader_parameter("rough_tex", rt); sm.set_shader_parameter("has_rough", true); sm.set_shader_parameter("rough_lift", r_lift)
	if irid:
		sm.set_shader_parameter("mode", 1)
		sm.set_shader_parameter("irid_a", ir_a)
		sm.set_shader_parameter("irid_b", ir_b)
	return sm


func _make_glow_mat(col: Color, energy: float, alpha_v := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	if alpha_v < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.94, 0.98, 1.0, alpha_v)
	m.roughness = 0.14
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	return m


func _build_materials(lib_dir: String, tex_fn: Callable) -> void:
	_mats["fur_coat"] = _make_pbr(lib_dir, tex_fn, "surface.cushion", 1.15, 1.24, 0.22, 0.84, 0.10, false)
	_mats["hide_skin"] = _make_pbr(lib_dir, tex_fn, "organic.pleat.skin", 1.28, 1.14, 0.08, 0.48, 0.16, false)
	_mats["obsidian_plate"] = _make_pbr(lib_dir, tex_fn, "organic.chalicecap", 1.15, 1.20, 0.05, 0.34, 0.14, true,
		Vector3(0.92, 0.84, 1.16), Vector3(1.26, 0.86, 1.34))
	_mats["scale_copper"] = _make_pbr(lib_dir, tex_fn, "bark.lepido", 1.22, 1.22, 0.09, 0.46, 0.16, true,
		Vector3(1.12, 0.98, 0.82), Vector3(0.84, 1.12, 1.08))
	_mats["glass_wing"] = _make_pbr(lib_dir, tex_fn, "organic.tube.waxy", 1.35, 0.85, 0.03, 0.24, 0.92, true,
		Vector3(0.80, 1.18, 1.16), Vector3(1.24, 0.84, 1.38))
	_mats["horn_keratin"] = _make_pbr(lib_dir, tex_fn, "organic.tube.waxy", 1.25, 0.78, 0.04, 0.28, 0.36, false)

	_mats["crystal_antler"] = _make_glow_mat(Color(0.36, 0.88, 0.94), 0.72, 0.82)
	_mats["glow_violet"] = _make_glow_mat(Color(0.68, 0.34, 1.0), 1.75)
	_mats["glow_lobelia_blue"] = _make_glow_mat(Color(0.36, 0.72, 1.0), 1.55)
	_mats["glow_solar_ember"] = _make_glow_mat(Color(0.96, 0.36, 0.18), 1.15)
	_mats["glow_gold"] = _make_glow_mat(Color(0.98, 0.78, 0.28), 1.45)


func set_diurnal_glow(night_k: float) -> void:
	var k := clampf(night_k, 0.0, 1.0)
	if _mats.has("glow_lobelia_blue"):
		(_mats["glow_lobelia_blue"] as StandardMaterial3D).emission_energy_multiplier = lerpf(1.15, 3.65, k)
	if _mats.has("glow_violet"):
		(_mats["glow_violet"] as StandardMaterial3D).emission_energy_multiplier = lerpf(1.35, 3.40, k)
	if _mats.has("crystal_antler"):
		(_mats["crystal_antler"] as StandardMaterial3D).emission_energy_multiplier = lerpf(0.68, 1.65, k)


static func _mi(mesh: ArrayMesh, mat: Material, nm := "Part") -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = nm
	n.mesh = mesh
	n.material_override = mat
	return n


# ==============================================================================
# 2. SCULPTED 3D SPECIES MESHES (3 NORTH + 3 SOUTH + 3 WEST)
# ==============================================================================

func _build_all_species_meshes() -> void:
	# ------------------------------------------------------------------
	# N1. PRISM-SKIMMER (`2.6 m` span 4-winged iridescent teal-violet lake dragonfly/skimmer)
	# ------------------------------------------------------------------
	var ps_body := RfGeo._new_buf()
	var ps_glow := RfGeo._new_buf()
	RfGeo._add_tube(ps_body,
		[Vector3(0.0, 0.04, -1.35), Vector3(0.0, 0.02, -0.55), Vector3(0.0, 0.0, 0.15), Vector3(0.0, 0.04, 0.62)],
		[0.032, 0.068, 0.145, 0.095],
		[Color(0.42, 0.24, 0.68), Color(0.18, 0.62, 0.66), Color(0.24, 0.76, 0.78), Color(0.32, 0.88, 0.86)],
		10, 1.5, 1.0, 1.0, 1.0, 0.0)
	for sd in [-1.0, 1.0]:
		RfGeo._add_ellipsoid(ps_glow, Vector3(sd * 0.085, 0.06, 0.64), Vector3(0.055, 0.055, 0.065),
			Color(0.62, 0.96, 1.0), Color(0.58, 0.34, 0.96), 7, 5)
	RfGeo._add_ellipsoid(ps_glow, Vector3(0.0, 0.04, -1.36), Vector3(0.075, 0.075, 0.13),
		Color(0.76, 0.44, 1.0), Color(0.38, 0.88, 0.94), 8, 6)
	for side_i in 2:
		var sgn := -1.0 if side_i == 0 else 1.0
		var wb := RfGeo._new_buf()
		for pair_i in 2:
			var z_off := 0.26 if pair_i == 0 else -0.14
			var span := 1.28 if pair_i == 0 else 1.06
			var tips := [
				Vector3(sgn * span, 0.14, z_off + 0.34),
				Vector3(sgn * (span * 0.96), 0.08, z_off - 0.12),
				Vector3(sgn * (span * 0.58), 0.02, z_off - 0.42),
			]
			for tp: Vector3 in tips:
				RfGeo._add_tube(wb, [Vector3(sgn * 0.11, 0.04, z_off), tp], [0.024, 0.008],
					[Color(0.42, 0.92, 0.94), Color(0.74, 0.52, 0.98)], 5, 1.0, 1.0, 1.0, 1.0, 0.0)
			RfFaunaLib._add_wing_web(wb, Vector3(sgn * 0.11, 0.04, z_off), tips,
				Color(0.64, 0.96, 0.98), Color(0.76, 0.58, 0.98))
		_meshes["skimmer_wing_" + ("l" if side_i == 0 else "r")] = RfGeo._commit_mesh(wb, false)
	_meshes["prism-skimmer"] = {
		"body": RfGeo._commit_mesh(ps_body, false),
		"glow": RfGeo._commit_mesh(ps_glow, false),
	}

	# ------------------------------------------------------------------
	# N2. BELL-HORN-STAG (`2.9 m` tall silver-teal hexapod browser with translucent ice-cyan crystal antlers!)
	# ------------------------------------------------------------------
	var bh_body := RfGeo._new_buf()
	RfGeo._add_ellipsoid(bh_body, Vector3(0.0, 0.08, 0.05), Vector3(0.52, 0.50, 1.18),
		Color(0.62, 0.76, 0.78), Color(0.32, 0.44, 0.48), 14, 9, 1.0, 0.0, 8, 0.05)
	# Thick winter neck ruff
	RfGeo._add_tube(bh_body, [Vector3(0.0, 0.24, 0.78), Vector3(0.0, 0.74, 1.14), Vector3(0.0, 1.12, 1.34)],
		[0.36, 0.26, 0.20], [Color(0.56, 0.72, 0.74), Color(0.74, 0.86, 0.88), Color(0.66, 0.80, 0.82)], 9, 1.2, 0.8, 1.0, 1.0, 0.0)
	RfGeo._add_tube(bh_body, [Vector3(0.0, 0.18, -1.08), Vector3(0.0, 0.04, -1.52)],
		[0.16, 0.05], [Color(0.54, 0.68, 0.70), Color(0.78, 0.90, 0.92)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)

	var bh_head := RfGeo._new_buf()
	var bh_antler := RfGeo._new_buf()
	var bh_eye := RfGeo._new_buf()
	RfGeo._add_tube(bh_head, [Vector3.ZERO, Vector3(0.0, -0.04, 0.34), Vector3(0.0, -0.10, 0.64)],
		[0.20, 0.15, 0.085], [Color(0.68, 0.82, 0.84), Color(0.58, 0.74, 0.76), Color(0.28, 0.38, 0.42)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)
	for sd_b in [-1.0, 1.0]:
		RfGeo._add_ellipsoid(bh_eye, Vector3(sd_b * 0.15, 0.04, 0.22), Vector3(0.045, 0.045, 0.052),
			Color(0.56, 0.98, 1.0), Color(0.46, 0.32, 0.92), 6, 5)
		# Branching translucent ice-cyan crystal-keratin antlers!
		var b0 := Vector3(sd_b * 0.11, 0.12, 0.08)
		var b1 := Vector3(sd_b * 0.46, 0.54, -0.06)
		var b2 := Vector3(sd_b * 0.82, 1.02, -0.22)
		RfGeo._add_tube(bh_antler, [b0, b1, b2], [0.068, 0.048, 0.016],
			[Color(0.48, 0.90, 0.94), Color(0.72, 0.98, 1.0), Color(0.84, 0.72, 1.0)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
		RfGeo._add_tube(bh_antler, [b0.lerp(b1, 0.65), Vector3(sd_b * 0.48, 0.68, 0.34)], [0.044, 0.014],
			[Color(0.58, 0.94, 0.98), Color(0.86, 0.98, 1.0)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
		RfGeo._add_tube(bh_antler, [b1, Vector3(sd_b * 0.88, 0.82, 0.18)], [0.042, 0.014],
			[Color(0.64, 0.96, 0.98), Color(0.88, 0.78, 1.0)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)

	var bh_leg := RfGeo._new_buf()
	RfGeo._add_tube(bh_leg, [Vector3.ZERO, Vector3(0.14, -0.58, -0.08), Vector3(0.16, -1.24, 0.06), Vector3(0.16, -1.42, 0.10)],
		[0.14, 0.095, 0.062, 0.075], [Color(0.54, 0.68, 0.70), Color(0.42, 0.56, 0.58), Color(0.32, 0.44, 0.48), Color(0.18, 0.24, 0.28)],
		7, 1.0, 1.0, 1.0, 1.0, 0.0)
	_meshes["bell-horn-stag"] = {
		"body": RfGeo._commit_mesh(bh_body, false),
		"head": RfGeo._commit_mesh(bh_head, false),
		"antler": RfGeo._commit_mesh(bh_antler, false),
		"eye": RfGeo._commit_mesh(bh_eye, false),
		"leg": RfGeo._commit_mesh(bh_leg, false),
	}

	# ------------------------------------------------------------------
	# N3. WALL-FOWLER-CRAGWING (`5.2 m` span barred slate-and-teal cliff-nesting flyer)
	# ------------------------------------------------------------------
	var cw_body := RfGeo._new_buf()
	RfGeo._add_tube(cw_body,
		[Vector3(0.0, 0.06, -1.45), Vector3(0.0, 0.0, -0.35), Vector3(0.0, 0.02, 0.55), Vector3(0.0, 0.16, 1.15), Vector3(0.0, 0.06, 1.56)],
		[0.035, 0.18, 0.26, 0.14, 0.028],
		[Color(0.18, 0.26, 0.30), Color(0.28, 0.40, 0.44), Color(0.76, 0.86, 0.88), Color(0.24, 0.48, 0.52), Color(0.84, 0.68, 0.28)],
		10, 1.5, 1.0, 1.0, 1.0, 0.0)
	# Swept cranial crest
	RfGeo._add_tube(cw_body, [Vector3(0.0, 0.22, 1.05), Vector3(0.0, 0.48, 0.68)], [0.08, 0.018],
		[Color(0.24, 0.58, 0.62), Color(0.56, 0.88, 0.90)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
	for side_c in 2:
		var sgn_c := -1.0 if side_c == 0 else 1.0
		var cwb := RfGeo._new_buf()
		var ctips := [
			Vector3(sgn_c * 2.55, 0.22, 0.55),
			Vector3(sgn_c * 2.40, 0.10, -0.25),
			Vector3(sgn_c * 1.35, -0.04, -0.95),
		]
		for tp_c: Vector3 in ctips:
			RfGeo._add_tube(cwb, [Vector3(sgn_c * 0.22, 0.04, 0.15), tp_c], [0.075, 0.022],
				[Color(0.26, 0.36, 0.40), Color(0.46, 0.74, 0.76)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
		RfFaunaLib._add_wing_web(cwb, Vector3(sgn_c * 0.22, 0.04, 0.15), ctips,
			Color(0.30, 0.44, 0.48), Color(0.68, 0.84, 0.86))
		_meshes["crag_wing_" + ("l" if side_c == 0 else "r")] = RfGeo._commit_mesh(cwb, false)
	_meshes["wall-fowler-cragwing"] = {"body": RfGeo._commit_mesh(cw_body, false)}

	# ------------------------------------------------------------------
	# S1. BLACK-SUN-BASKER (`2.6 m` armored obsidian-violet hexapod with glowing crimson-veined dorsal solar sails!)
	# ------------------------------------------------------------------
	var sb_shell := RfGeo._new_buf()
	var sb_sail := RfGeo._new_buf()
	RfGeo._add_ellipsoid(sb_shell, Vector3(0.0, 0.12, 0.0), Vector3(0.74, 0.42, 1.16),
		Color(0.16, 0.12, 0.22), Color(0.08, 0.06, 0.12), 16, 10, 1.0, 0.0, 10, 0.08)
	RfGeo._add_tube(sb_shell, [Vector3(0.0, 0.04, -1.08), Vector3(0.0, -0.04, -1.62)], [0.22, 0.04],
		[Color(0.16, 0.12, 0.22), Color(0.28, 0.16, 0.24)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
	# Paired dorsal heat-drinking solar-sail plates veined in rust-crimson!
	for pi in 5:
		var pz := lerpf(-0.72, 0.64, float(pi) / 4.0)
		var ph_h := 0.46 * (0.65 + 0.35 * sin(float(pi) / 4.0 * PI))
		for sd_s in [-1.0, 1.0]:
			RfGeo._add_ellipsoid(sb_sail, Vector3(sd_s * 0.24, 0.48 + ph_h * 0.45, pz), Vector3(0.045, ph_h, 0.20),
				Color(0.86, 0.28, 0.18), Color(0.24, 0.12, 0.22), 8, 6)
	var sb_head := RfGeo._new_buf()
	RfGeo._add_tube(sb_head, [Vector3.ZERO, Vector3(0.0, -0.04, 0.46)], [0.24, 0.10],
		[Color(0.20, 0.14, 0.26), Color(0.32, 0.22, 0.36)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)
	for sd_e in [-1.0, 1.0]:
		RfGeo._add_ellipsoid(sb_sail, Vector3(sd_e * 0.18, 0.16, 1.24), Vector3(0.048, 0.048, 0.055),
			Color(1.0, 0.48, 0.22), Color(0.82, 0.22, 0.18), 6, 5)
	var sb_leg := RfGeo._new_buf()
	RfGeo._add_tube(sb_leg, [Vector3.ZERO, Vector3(0.24, -0.22, 0.04), Vector3(0.28, -0.62, 0.08)],
		[0.14, 0.11, 0.12], [Color(0.18, 0.14, 0.24), Color(0.14, 0.10, 0.18), Color(0.10, 0.08, 0.14)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
	_meshes["black-sun-basker"] = {
		"shell": RfGeo._commit_mesh(sb_shell, false),
		"sail": RfGeo._commit_mesh(sb_sail, false),
		"head": RfGeo._commit_mesh(sb_head, false),
		"leg": RfGeo._commit_mesh(sb_leg, false),
	}

	# ------------------------------------------------------------------
	# S2. FROST-WOOL-STRIDER (`2.8 m` shaggy bone-white & slate-rust six-legged spiral-horned barrens grazer)
	# ------------------------------------------------------------------
	var fw_body := RfGeo._new_buf()
	RfGeo._add_ellipsoid(fw_body, Vector3(0.0, 0.12, 0.04), Vector3(0.62, 0.58, 1.14),
		Color(0.90, 0.88, 0.84), Color(0.56, 0.48, 0.46), 14, 10, 1.0, 0.0, 9, 0.08)
	RfGeo._add_tube(fw_body, [Vector3(0.0, 0.28, 0.78), Vector3(0.0, 0.76, 1.08)], [0.42, 0.28],
		[Color(0.88, 0.86, 0.82), Color(0.92, 0.90, 0.86)], 8, 1.2, 0.8, 1.0, 1.0, 0.0)

	var fw_head := RfGeo._new_buf()
	var fw_horn := RfGeo._new_buf()
	RfGeo._add_tube(fw_head, [Vector3.ZERO, Vector3(0.0, -0.06, 0.52)], [0.24, 0.12],
		[Color(0.84, 0.82, 0.78), Color(0.36, 0.32, 0.34)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)
	for sd_h in [-1.0, 1.0]:
		# Sweeping 1-metre spiral argali-style dark keratin horns!
		var hpts := []
		var hrads := []
		var hcols := []
		for hi in 8:
			var u := float(hi) / 7.0
			var ang := u * PI * 1.45
			hpts.append(Vector3(sd_h * (0.12 + 0.52 * u), 0.14 + 0.36 * sin(ang), 0.04 - 0.38 * (1.0 - cos(ang))))
			hrads.append(lerpf(0.095, 0.018, u))
			hcols.append(Color(0.24, 0.20, 0.24).lerp(Color(0.12, 0.10, 0.14), u))
		RfGeo._add_tube(fw_horn, hpts, hrads, hcols, 7, 1.5, 1.5, 1.0, 1.0, 0.0, 6, 0.08)
	var fw_leg := RfGeo._new_buf()
	RfGeo._add_tube(fw_leg, [Vector3.ZERO, Vector3(0.14, -0.56, -0.06), Vector3(0.16, -1.24, 0.06)],
		[0.18, 0.12, 0.085], [Color(0.82, 0.80, 0.76), Color(0.48, 0.42, 0.42), Color(0.22, 0.20, 0.22)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
	_meshes["frost-wool-strider"] = {
		"body": RfGeo._commit_mesh(fw_body, false),
		"head": RfGeo._commit_mesh(fw_head, false),
		"horn": RfGeo._commit_mesh(fw_horn, false),
		"leg": RfGeo._commit_mesh(fw_leg, false),
	}

	# ------------------------------------------------------------------
	# S3. LOBELIA-NIGHT-HUNTER (`3.2 m` charcoal-indigo barrens predator with glowing ice-blue throat-beacon!)
	# ------------------------------------------------------------------
	var nh_body := RfGeo._new_buf()
	var nh_glow := RfGeo._new_buf()
	RfGeo._add_tube(nh_body,
		[Vector3(0.0, 0.16, -1.75), Vector3(0.0, 0.06, -0.78), Vector3(0.0, 0.04, 0.05), Vector3(0.0, 0.14, 0.82)],
		[0.032, 0.18, 0.34, 0.28],
		[Color(0.16, 0.14, 0.22), Color(0.22, 0.20, 0.30), Color(0.28, 0.26, 0.38), Color(0.24, 0.22, 0.34)],
		10, 1.5, 0.8, 1.0, 1.0, 0.0)
	for bi in 4:
		RfGeo._add_ellipsoid(nh_glow, Vector3(0.0, 0.32, lerpf(-0.52, 0.54, float(bi) / 3.0)),
			Vector3(0.16, 0.045, 0.08), Color(0.44, 0.78, 1.0), Color(0.26, 0.56, 0.96), 7, 5)
	var nh_head := RfGeo._new_buf()
	var nh_lure := RfGeo._new_buf()
	RfGeo._add_tube(nh_head, [Vector3.ZERO, Vector3(0.0, 0.04, 0.38), Vector3(0.0, -0.04, 0.76)],
		[0.22, 0.17, 0.085], [Color(0.26, 0.24, 0.36), Color(0.32, 0.30, 0.44), Color(0.18, 0.16, 0.26)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)
	# Glowing ice-blue throat pouch & eyes mimicking `lantern_lobelia`!
	RfGeo._add_ellipsoid(nh_lure, Vector3(0.0, -0.10, 0.34), Vector3(0.13, 0.11, 0.28),
		Color(0.46, 0.82, 1.0), Color(0.68, 0.94, 1.0), 8, 6)
	for sd_n in [-1.0, 1.0]:
		RfGeo._add_ellipsoid(nh_lure, Vector3(sd_n * 0.13, 0.08, 0.32), Vector3(0.042, 0.042, 0.052),
			Color(0.64, 0.92, 1.0), Color(0.38, 0.74, 1.0), 6, 5)
	var nh_leg := RfGeo._new_buf()
	RfGeo._add_tube(nh_leg, [Vector3.ZERO, Vector3(0.18, -0.52, -0.10), Vector3(0.20, -1.18, 0.08)],
		[0.13, 0.085, 0.068], [Color(0.26, 0.24, 0.36), Color(0.18, 0.16, 0.26), Color(0.76, 0.82, 0.90)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
	_meshes["lobelia-night-hunter"] = {
		"body": RfGeo._commit_mesh(nh_body, false),
		"glow": RfGeo._commit_mesh(nh_glow, false),
		"head": RfGeo._commit_mesh(nh_head, false),
		"lure": RfGeo._commit_mesh(nh_lure, false),
		"leg": RfGeo._commit_mesh(nh_leg, false),
	}

	# ------------------------------------------------------------------
	# W1. VEIL-DRAKE-GLIDER (`4.4 m` span copper-and-moss cloud glider with trailing golden veil filaments!)
	# ------------------------------------------------------------------
	var vd_body := RfGeo._new_buf()
	var vd_gold := RfGeo._new_buf()
	RfGeo._add_tube(vd_body,
		[Vector3(0.0, 0.06, -1.65), Vector3(0.0, 0.0, -0.45), Vector3(0.0, 0.02, 0.45), Vector3(0.0, 0.12, 1.05)],
		[0.025, 0.15, 0.22, 0.09],
		[Color(0.72, 0.52, 0.24), Color(0.36, 0.48, 0.28), Color(0.54, 0.44, 0.26), Color(0.78, 0.58, 0.28)],
		10, 1.5, 1.0, 1.0, 1.0, 0.0)
	for sd_v in [-1.0, 1.0]:
		RfGeo._add_ellipsoid(vd_gold, Vector3(sd_v * 0.08, 0.15, 0.98), Vector3(0.038, 0.038, 0.048),
			Color(1.0, 0.86, 0.38), Color(0.86, 0.58, 0.20), 6, 5)
	for side_v in 2:
		var sgn_v := -1.0 if side_v == 0 else 1.0
		var vwb := RfGeo._new_buf()
		var vtips := [
			Vector3(sgn_v * 2.15, 0.18, 0.52),
			Vector3(sgn_v * 2.05, 0.08, -0.24),
			Vector3(sgn_v * 1.15, -0.06, -0.92),
		]
		for tp_v2: Vector3 in vtips:
			RfGeo._add_tube(vwb, [Vector3(sgn_v * 0.18, 0.04, 0.12), tp_v2], [0.065, 0.020],
				[Color(0.46, 0.38, 0.22), Color(0.84, 0.64, 0.30)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
			# Trailing copper-gold veil-thread camouflage streamers!
			RfGeo._add_tube(vwb, [tp_v2, tp_v2 + Vector3(0.0, -0.32, -0.65)], [0.022, 0.006],
				[Color(0.88, 0.68, 0.32), Color(0.96, 0.80, 0.46)], 5, 1.0, 1.0, 1.0, 1.0, 0.0)
		RfFaunaLib._add_wing_web(vwb, Vector3(sgn_v * 0.18, 0.04, 0.12), vtips,
			Color(0.38, 0.52, 0.30), Color(0.82, 0.62, 0.28))
		_meshes["veil_wing_" + ("l" if side_v == 0 else "r")] = RfGeo._commit_mesh(vwb, false)
	_meshes["veil-drake-glider"] = {
		"body": RfGeo._commit_mesh(vd_body, false),
		"gold": RfGeo._commit_mesh(vd_gold, false),
	}

	# ------------------------------------------------------------------
	# W2. DALAB-PACK-SAURIAN (`3.4 m` cold-modded woolly copper-russet crested saurian of Ledge & Chimes!)
	# ------------------------------------------------------------------
	var ds_body := RfGeo._new_buf()
	var ds_crest := RfGeo._new_buf()
	RfGeo._add_ellipsoid(ds_body, Vector3(0.0, 0.14, 0.0), Vector3(0.76, 0.66, 1.38),
		Color(0.62, 0.38, 0.22), Color(0.34, 0.22, 0.16), 16, 10, 1.0, 0.0, 10, 0.07)
	# Heavy muscular saurian tail
	RfGeo._add_tube(ds_body, [Vector3(0.0, 0.10, -1.24), Vector3(0.0, 0.02, -2.05), Vector3(0.0, 0.06, -2.65)],
		[0.42, 0.22, 0.05], [Color(0.56, 0.34, 0.20), Color(0.44, 0.28, 0.18), Color(0.36, 0.46, 0.26)], 9, 1.2, 0.8, 1.0, 1.0, 0.0)

	var ds_head := RfGeo._new_buf()
	RfGeo._add_tube(ds_head, [Vector3.ZERO, Vector3(0.0, -0.06, 0.48), Vector3(0.0, -0.14, 0.88)],
		[0.34, 0.26, 0.18], [Color(0.58, 0.36, 0.22), Color(0.46, 0.42, 0.26), Color(0.38, 0.44, 0.28)], 9, 1.0, 1.0, 1.0, 1.0, 0.0)
	# Resonating duckbill/ceratopsian copper-teal head crest + brow horns!
	RfGeo._add_ellipsoid(ds_crest, Vector3(0.0, 0.36, -0.06), Vector3(0.48, 0.36, 0.12),
		Color(0.84, 0.62, 0.28), Color(0.28, 0.56, 0.52), 12, 7, 1.0, 0.0, 9, 0.10)
	for sd_d in [-1.0, 1.0]:
		RfGeo._add_tube(ds_crest, [Vector3(sd_d * 0.18, 0.14, 0.28), Vector3(sd_d * 0.30, 0.36, 0.64)],
			[0.068, 0.016], [Color(0.78, 0.72, 0.56), Color(0.92, 0.88, 0.74)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
	var ds_leg := RfGeo._new_buf()
	RfGeo._add_tube(ds_leg, [Vector3.ZERO, Vector3(0.16, -0.58, 0.04), Vector3(0.18, -1.28, 0.08)],
		[0.24, 0.17, 0.18], [Color(0.54, 0.34, 0.20), Color(0.38, 0.24, 0.16), Color(0.24, 0.18, 0.14)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)
	_meshes["dalab-pack-saurian"] = {
		"body": RfGeo._commit_mesh(ds_body, false),
		"head": RfGeo._commit_mesh(ds_head, false),
		"crest": RfGeo._commit_mesh(ds_crest, false),
		"leg": RfGeo._commit_mesh(ds_leg, false),
	}

	# ------------------------------------------------------------------
	# W3. MIST-CUP-DRINKER (`1.4 m` iridescent emerald-copper hovering cloud-hummer with curved proboscis!)
	# ------------------------------------------------------------------
	var mc_body := RfGeo._new_buf()
	RfGeo._add_ellipsoid(mc_body, Vector3(0.0, 0.0, 0.0), Vector3(0.15, 0.16, 0.34),
		Color(0.22, 0.68, 0.52), Color(0.84, 0.56, 0.24), 10, 7)
	RfGeo._add_tube(mc_body, [Vector3(0.0, 0.04, 0.28), Vector3(0.0, 0.06, 0.52), Vector3(0.0, -0.10, 0.86)],
		[0.09, 0.032, 0.008], [Color(0.26, 0.74, 0.58), Color(0.76, 0.54, 0.24), Color(0.18, 0.16, 0.14)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
	RfGeo._add_tube(mc_body, [Vector3(0.0, 0.02, -0.30), Vector3(0.0, 0.10, -0.82)],
		[0.09, 0.018], [Color(0.82, 0.58, 0.24), Color(0.68, 0.26, 0.58)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
	for side_m in 2:
		var sgn_m := -1.0 if side_m == 0 else 1.0
		var mwb := RfGeo._new_buf()
		var mtips := [
			Vector3(sgn_m * 0.72, 0.14, 0.22),
			Vector3(sgn_m * 0.68, 0.06, -0.08),
			Vector3(sgn_m * 0.38, -0.02, -0.28),
		]
		RfFaunaLib._add_wing_web(mwb, Vector3(sgn_m * 0.12, 0.04, 0.06), mtips,
			Color(0.36, 0.82, 0.68), Color(0.92, 0.68, 0.32))
		_meshes["hummer_wing_" + ("l" if side_m == 0 else "r")] = RfGeo._commit_mesh(mwb, false)
	_meshes["mist-cup-drinker"] = {"body": RfGeo._commit_mesh(mc_body, false)}


# ==============================================================================
# 3. SCENE NODE INSTANTIATION + INSPECTOR (`I`) COLLIDER WIRING
# ==============================================================================

func _spawn_animal(sp: String, parent: Node3D, sc: float, phase: float) -> Dictionary:
	var root := Node3D.new()
	root.name = "RrFauna_" + sp
	root.scale = Vector3.ONE * sc
	var info: Dictionary = SPECIES_INFO[sp]
	var meta := {
		"id": "riftrim_fauna/" + sp,
		"name": str(info["name"]),
		"label": str(info["name"]),
		"kit": "riftrim_fauna",
		"role": "fauna:" + str(info["role"]),
		"guild": str(info["guild"]),
		"note": str(info["note"]),
	}
	root.set_meta("krator", meta)

	var sb := StaticBody3D.new()
	sb.name = "InspectPick"
	sb.collision_layer = 1
	sb.collision_mask = 0
	sb.set_meta("krator", meta)
	var cs := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = maxf(0.45, float(info["radius"]) * 0.65)
	cs.shape = sph
	cs.position = Vector3(0.0, sph.radius * 0.65, 0.0)
	sb.add_child(cs)
	root.add_child(sb)

	var rec := {
		"species": sp,
		"guild": str(info["guild"]),
		"node": root,
		"scale": sc,
		"phase": phase,
		"legs": [],
		"wing_l": null,
		"wing_r": null,
		"head": null,
	}

	match sp:
		"prism-skimmer":
			var m1: Dictionary = _meshes["prism-skimmer"]
			root.add_child(_mi(m1["body"], _mats["obsidian_plate"], "Body"))
			root.add_child(_mi(m1["glow"], _mats["glow_violet"], "Lantern"))
			var wl1 := Node3D.new(); wl1.add_child(_mi(_meshes["skimmer_wing_l"], _mats["glass_wing"], "WingsL"))
			var wr1 := Node3D.new(); wr1.add_child(_mi(_meshes["skimmer_wing_r"], _mats["glass_wing"], "WingsR"))
			root.add_child(wl1); root.add_child(wr1)
			rec["wing_l"] = wl1; rec["wing_r"] = wr1

		"bell-horn-stag":
			var m2: Dictionary = _meshes["bell-horn-stag"]
			var b2 := Node3D.new(); b2.position = Vector3(0.0, 1.38, 0.0)
			b2.add_child(_mi(m2["body"], _mats["fur_coat"], "Body"))
			var hd2 := Node3D.new(); hd2.position = Vector3(0.0, 1.12, 1.34)
			hd2.add_child(_mi(m2["head"], _mats["fur_coat"], "Head"))
			hd2.add_child(_mi(m2["antler"], _mats["crystal_antler"], "GlassAntlers"))
			hd2.add_child(_mi(m2["eye"], _mats["glow_violet"], "Eyes"))
			b2.add_child(hd2); rec["head"] = hd2
			for zl: float in [0.74, 0.0, -0.74]:
				for sd in [-1.0, 1.0]:
					var p2 := Node3D.new(); p2.position = Vector3(sd * 0.36, 0.0, zl)
					var lm2 := _mi(m2["leg"], _mats["fur_coat"], "Leg")
					if sd < 0.0: lm2.scale.x = -1.0
					p2.add_child(lm2); b2.add_child(p2); (rec["legs"] as Array).append(p2)
			root.add_child(b2)

		"wall-fowler-cragwing":
			var m3: Dictionary = _meshes["wall-fowler-cragwing"]
			root.add_child(_mi(m3["body"], _mats["fur_coat"], "Body"))
			var wl3 := Node3D.new(); wl3.add_child(_mi(_meshes["crag_wing_l"], _mats["hide_skin"], "WingL"))
			var wr3 := Node3D.new(); wr3.add_child(_mi(_meshes["crag_wing_r"], _mats["hide_skin"], "WingR"))
			root.add_child(wl3); root.add_child(wr3)
			rec["wing_l"] = wl3; rec["wing_r"] = wr3

		"black-sun-basker":
			var m4: Dictionary = _meshes["black-sun-basker"]
			var b4 := Node3D.new(); b4.position = Vector3(0.0, 0.60, 0.0)
			b4.add_child(_mi(m4["shell"], _mats["obsidian_plate"], "Carapace"))
			b4.add_child(_mi(m4["sail"], _mats["glow_solar_ember"], "SolarSails"))
			var hd4 := Node3D.new(); hd4.position = Vector3(0.0, 0.06, 1.08)
			hd4.add_child(_mi(m4["head"], _mats["obsidian_plate"], "Head"))
			b4.add_child(hd4); rec["head"] = hd4
			for zl4: float in [0.64, 0.0, -0.64]:
				for sd in [-1.0, 1.0]:
					var p4 := Node3D.new(); p4.position = Vector3(sd * 0.56, -0.02, zl4)
					var lm4 := _mi(m4["leg"], _mats["obsidian_plate"], "Leg")
					if sd < 0.0: lm4.scale.x = -1.0
					p4.add_child(lm4); b4.add_child(p4); (rec["legs"] as Array).append(p4)
			root.add_child(b4)

		"frost-wool-strider":
			var m5: Dictionary = _meshes["frost-wool-strider"]
			var b5 := Node3D.new(); b5.position = Vector3(0.0, 1.22, 0.0)
			b5.add_child(_mi(m5["body"], _mats["fur_coat"], "FleeceBody"))
			var hd5 := Node3D.new(); hd5.position = Vector3(0.0, 0.78, 1.12)
			hd5.add_child(_mi(m5["head"], _mats["fur_coat"], "Head"))
			hd5.add_child(_mi(m5["horn"], _mats["horn_keratin"], "SpiralHorns"))
			b5.add_child(hd5); rec["head"] = hd5
			for zl5: float in [0.68, 0.0, -0.68]:
				for sd in [-1.0, 1.0]:
					var p5 := Node3D.new(); p5.position = Vector3(sd * 0.42, 0.0, zl5)
					var lm5 := _mi(m5["leg"], _mats["fur_coat"], "Leg")
					if sd < 0.0: lm5.scale.x = -1.0
					p5.add_child(lm5); b5.add_child(p5); (rec["legs"] as Array).append(p5)
			root.add_child(b5)

		"lobelia-night-hunter":
			var m6: Dictionary = _meshes["lobelia-night-hunter"]
			var b6 := Node3D.new(); b6.position = Vector3(0.0, 1.14, 0.0)
			b6.add_child(_mi(m6["body"], _mats["fur_coat"], "Body"))
			b6.add_child(_mi(m6["glow"], _mats["glow_lobelia_blue"], "DorsalBeacons"))
			var hd6 := Node3D.new(); hd6.position = Vector3(0.0, 0.22, 0.86)
			hd6.add_child(_mi(m6["head"], _mats["fur_coat"], "Head"))
			hd6.add_child(_mi(m6["lure"], _mats["glow_lobelia_blue"], "ThroatBeacon"))
			b6.add_child(hd6); rec["head"] = hd6
			for zl6: float in [0.56, -0.04, -0.62]:
				for sd in [-1.0, 1.0]:
					var p6 := Node3D.new(); p6.position = Vector3(sd * 0.26, 0.0, zl6)
					var lm6 := _mi(m6["leg"], _mats["fur_coat"], "Leg")
					if sd < 0.0: lm6.scale.x = -1.0
					p6.add_child(lm6); b6.add_child(p6); (rec["legs"] as Array).append(p6)
			root.add_child(b6)

		"veil-drake-glider":
			var m7: Dictionary = _meshes["veil-drake-glider"]
			root.add_child(_mi(m7["body"], _mats["scale_copper"], "Body"))
			root.add_child(_mi(m7["gold"], _mats["glow_gold"], "Eyes"))
			var wl7 := Node3D.new(); wl7.add_child(_mi(_meshes["veil_wing_l"], _mats["scale_copper"], "WingL"))
			var wr7 := Node3D.new(); wr7.add_child(_mi(_meshes["veil_wing_r"], _mats["scale_copper"], "WingR"))
			root.add_child(wl7); root.add_child(wr7)
			rec["wing_l"] = wl7; rec["wing_r"] = wr7

		"dalab-pack-saurian":
			var m8: Dictionary = _meshes["dalab-pack-saurian"]
			var b8 := Node3D.new(); b8.position = Vector3(0.0, 1.24, 0.0)
			b8.add_child(_mi(m8["body"], _mats["fur_coat"], "WoolBody"))
			var hd8 := Node3D.new(); hd8.position = Vector3(0.0, 0.42, 1.28)
			hd8.add_child(_mi(m8["head"], _mats["hide_skin"], "Head"))
			hd8.add_child(_mi(m8["crest"], _mats["scale_copper"], "FrillCrest"))
			b8.add_child(hd8); rec["head"] = hd8
			for zl8: float in [0.76, -0.76]:
				for sd in [-1.0, 1.0]:
					var p8 := Node3D.new(); p8.position = Vector3(sd * 0.54, 0.0, zl8)
					var lm8 := _mi(m8["leg"], _mats["fur_coat"], "Leg")
					if sd < 0.0: lm8.scale.x = -1.0
					p8.add_child(lm8); b8.add_child(p8); (rec["legs"] as Array).append(p8)
			root.add_child(b8)

		"mist-cup-drinker":
			var m9: Dictionary = _meshes["mist-cup-drinker"]
			root.add_child(_mi(m9["body"], _mats["scale_copper"], "Body"))
			var wl9 := Node3D.new(); wl9.add_child(_mi(_meshes["hummer_wing_l"], _mats["glass_wing"], "WingL"))
			var wr9 := Node3D.new(); wr9.add_child(_mi(_meshes["hummer_wing_r"], _mats["glass_wing"], "WingR"))
			root.add_child(wl9); root.add_child(wr9)
			rec["wing_l"] = wl9; rec["wing_r"] = wr9

	parent.add_child(root)
	return rec


# ==============================================================================
# 4. RIM-SEGREGATED STATION POPULATION & 60 FPS REAL-TIME ANIMATION
# ==============================================================================

func clear_fauna() -> void:
	for rec_v: Variant in animals:
		var rec: Dictionary = rec_v
		var n: Node3D = rec.get("node")
		if n != null and is_instance_valid(n):
			if n.get_parent() != null:
				n.get_parent().remove_child(n)
			n.queue_free()
	animals.clear()
	by_species.clear()
	species_anchors.clear()
	stats.clear()


func _find_site(sampler: RefCounted, cx: float, cz: float, r_min: float, r_max: float,
		rng: RefCounted, max_slope := 0.26, clear_r := 0.0, min_dist_from := Vector2(1e9, 1e9), min_dist_r := 0.0) -> Vector3:
	var bx: Vector4 = sampler.get("core_box")
	for try_i in 38:
		var a := float(rng.call("range_f", 0.0, TAU))
		var r := float(rng.call("range_f", r_min, r_max))
		var wx := clampf(cx + cos(a) * r, bx.x + 24.0, bx.z - 24.0)
		var wz := clampf(cz + sin(a) * r, bx.y + 24.0, bx.w - 24.0)
		if min_dist_r > 0.0 and Vector2(wx - min_dist_from.x, wz - min_dist_from.y).length() < min_dist_r:
			continue
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		var sl := float(sampler.call("slope", wx, wz))
		if clear_r > 0.0 and try_i < 26 and not RfFaunaLib._is_clear_glade(sampler, wx, wz, clear_r):
			continue
		if wh <= gh - 0.15 and sl <= max_slope:
			return Vector3(wx, gh, wz)
	var fx := clampf(cx + 35.0, bx.x + 28.0, bx.z - 28.0)
	var fz := clampf(cz + 35.0, bx.y + 28.0, bx.w - 28.0)
	return Vector3(fx, float(sampler.call("terrain_h", fx, fz)), fz)


func _register(rec: Dictionary, home: Vector3, orbit_r: float, speed: float, agl := 0.0, anchor_phase0 := false) -> void:
	var sp := str(rec["species"])
	rec["home"] = (home - Vector3(orbit_r, 0.0, 0.0)) if anchor_phase0 else home
	rec["orbit_r"] = orbit_r
	rec["speed"] = speed
	rec["agl"] = agl
	animals.append(rec)
	by_species[sp] = int(by_species.get(sp, 0)) + 1


func populate_station(rim_id: String, station_id: String, parent: Node3D, sampler: RefCounted, water_sites: Array) -> Dictionary:
	clear_fauna()
	if parent == null or sampler == null:
		return {}

	var rng := KRand.Stream.new(610200 + station_id.hash() % 9000)
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	if rim_id == "north":
		# ---- NORTH RIFT RIM: THE GLASS RIM (`lakes`, `hearths`) ----
		var keep_ctr := Vector2(0.0, 0.0) if station_id == "hearths" else Vector2(1e9, 1e9)
		var keep_r := 42.0 if station_id == "hearths" else 0.0 # keep stags off the boiling 96 °C center apron!
		for i in 8:
			var sk_p: Vector3
			if i < water_sites.size():
				sk_p = water_sites[i]
			else:
				sk_p = _find_site(sampler, cx, cz, 16.0, 165.0, rng, 0.30, 13.0 if i == 0 else 0.0)
			var rec_sk := _spawn_animal("prism-skimmer", parent, float(rng.call("range_f", 0.90, 1.18)), float(i) * 1.1)
			_register(rec_sk, sk_p, float(rng.call("range_f", 8.0, 16.0)), 3.2, float(rng.call("range_f", 1.8, 4.6)), i == 0)
		for i in 7:
			var st_p := _find_site(sampler, cx, cz, 26.0, 165.0, rng, 0.22, 14.5 if i == 0 else 0.0, keep_ctr, keep_r)
			var rec_st := _spawn_animal("bell-horn-stag", parent, float(rng.call("range_f", 0.92, 1.15)), float(i) * 1.35)
			_register(rec_st, st_p, float(rng.call("range_f", 8.0, 15.0)), 0.72, 0.0, i == 0)
		for i in 6:
			var cw_p := _find_site(sampler, cx, cz, 28.0, 175.0, rng, 0.45, 14.0 if i == 0 else 0.0)
			var rec_cw := _spawn_animal("wall-fowler-cragwing", parent, float(rng.call("range_f", 0.94, 1.16)), float(i) * 1.25)
			_register(rec_cw, cw_p, float(rng.call("range_f", 26.0, 48.0)), 5.8, float(rng.call("range_f", 14.0, 26.0)), i == 0)

	elif rim_id == "south":
		# ---- SOUTH RIFT RIM: THE BLACK RIM (`barrens`, `pass`) ----
		for i in 8:
			var sb_p := _find_site(sampler, cx, cz, 18.0, 165.0, rng, 0.24, 14.0 if i == 0 else 0.0)
			var rec_sb := _spawn_animal("black-sun-basker", parent, float(rng.call("range_f", 0.92, 1.16)), float(i) * 1.2)
			_register(rec_sb, sb_p, float(rng.call("range_f", 5.5, 10.5)), 0.48, 0.0, i == 0)
		for i in 8:
			var fw_p := _find_site(sampler, cx, cz, 24.0, 170.0, rng, 0.28, 14.0 if i == 0 else 0.0)
			var rec_fw := _spawn_animal("frost-wool-strider", parent, float(rng.call("range_f", 0.94, 1.16)), float(i) * 1.05)
			_register(rec_fw, fw_p, float(rng.call("range_f", 9.0, 16.0)), 0.85, 0.0, i == 0)
		for i in 4:
			var nh_p := _find_site(sampler, cx, cz, 28.0, 165.0, rng, 0.26, 14.0 if i == 0 else 0.0)
			var rec_nh := _spawn_animal("lobelia-night-hunter", parent, float(rng.call("range_f", 0.94, 1.12)), float(i) * 1.7)
			_register(rec_nh, nh_p, float(rng.call("range_f", 11.0, 18.0)), 1.18, 0.0, i == 0)

	else:
		# ---- WEST RIFT HIGHLAND: THE VEILED RIM (`escarpment`, `gorge`) ----
		for i in 6:
			var vd_p := _find_site(sampler, cx, cz, 22.0, 170.0, rng, 0.42, 14.0 if i == 0 else 0.0)
			var rec_vd := _spawn_animal("veil-drake-glider", parent, float(rng.call("range_f", 0.94, 1.16)), float(i) * 1.3)
			_register(rec_vd, vd_p, float(rng.call("range_f", 18.0, 34.0)), 4.6, float(rng.call("range_f", 9.0, 18.0)), i == 0)
		for i in 6:
			var ds_p := _find_site(sampler, cx, cz, 22.0, 160.0, rng, 0.22, 15.0 if i == 0 else 0.0)
			var rec_ds := _spawn_animal("dalab-pack-saurian", parent, float(rng.call("range_f", 0.94, 1.16)), float(i) * 1.4)
			_register(rec_ds, ds_p, float(rng.call("range_f", 7.5, 13.5)), 0.64, 0.0, i == 0)
		for i in 9:
			var mc_p := _find_site(sampler, cx, cz, 16.0, 155.0, rng, 0.30, 13.5 if i == 0 else 0.0)
			var rec_mc := _spawn_animal("mist-cup-drinker", parent, float(rng.call("range_f", 0.92, 1.20)), float(i) * 0.95)
			_register(rec_mc, mc_p, float(rng.call("range_f", 5.5, 11.0)), 2.2, float(rng.call("range_f", 1.4, 3.0)), i == 0)

	# Pose frame 0 synchronously for wildlife anchors & deterministic tests!
	step(0.016, sampler, Vector3(cx, 0.0, cz))

	stats = {
		"total": animals.size(),
		"species_count": by_species.size(),
		"by_species": by_species.duplicate(),
	}
	return stats


func step(dt: float, sampler: RefCounted, _cam_pos: Vector3) -> void:
	if sampler == null or animals.is_empty():
		return
	_clock += dt
	species_anchors.clear()

	for rec_v: Variant in animals:
		var rec: Dictionary = rec_v
		var n: Node3D = rec["node"]
		if n == null or not is_instance_valid(n):
			continue
		var sp := str(rec["species"])
		var ph := float(rec["phase"])
		var home: Vector3 = rec["home"]
		var orb := float(rec["orbit_r"])
		var spd := float(rec["speed"])
		var t := _clock

		if sp in ["prism-skimmer", "wall-fowler-cragwing", "veil-drake-glider", "mist-cup-drinker"]:
			var om := spd / maxf(orb, 3.5)
			var ang := ph + t * om
			var fig8 := 0.24 * sin(ang * 2.0)
			var wx := home.x + cos(ang) * orb
			var wz := home.z + sin(ang) * orb * (0.82 + fig8)
			var vx := -sin(ang) * orb * om
			var vz := cos(ang) * orb * om * (0.82 + fig8)
			var gh := maxf(float(sampler.call("terrain_h", wx, wz)), float(sampler.call("water_h", wx, wz)))
			var bob := 0.22 * sin(t * 3.4 + ph) if sp in ["prism-skimmer", "mist-cup-drinker"] else 1.15 * sin(t * 0.9 + ph)
			n.global_position = Vector3(wx, gh + float(rec["agl"]) + bob, wz)
			var bank := clampf(-0.32 * cos(ang), -0.38, 0.38)
			n.rotation = Vector3(0.04 * sin(t * 1.5 + ph), atan2(vx, vz), bank)
			var flap_hz := 9.5 if sp in ["prism-skimmer", "mist-cup-drinker"] else 1.15
			var flap_a := 0.36 if sp in ["prism-skimmer", "mist-cup-drinker"] else 0.18
			var flap := sin(t * flap_hz * TAU * 0.4 + ph * 2.0) * flap_a
			if rec["wing_l"] != null:
				(rec["wing_l"] as Node3D).rotation.z = flap
			if rec["wing_r"] != null:
				(rec["wing_r"] as Node3D).rotation.z = -flap
		else:
			var om_w := spd / maxf(orb, 2.5)
			var pause_wave := sin(t * 0.48 + ph * 1.6)
			var walk_gate := smoothstep(-0.20, 0.35, pause_wave) if sp != "lobelia-night-hunter" else 1.0
			var ang_w := ph + t * om_w * (0.32 + 0.68 * walk_gate)
			var wx_w := home.x + cos(ang_w) * orb
			var wz_w := home.z + sin(ang_w) * orb * 0.84
			var gh_w := float(sampler.call("terrain_h", wx_w, wz_w))
			var nrm_w: Vector3 = sampler.call("terrain_normal", wx_w, wz_w, 1.8)
			n.global_position = Vector3(wx_w, gh_w, wz_w)
			var yaw_w := atan2(-sin(ang_w) * orb, cos(ang_w) * orb * 0.84)
			n.rotation = Vector3(nrm_w.z * 0.26, yaw_w, -nrm_w.x * 0.26)

			var legs: Array = rec["legs"]
			var freq := 2.2 if sp in ["lobelia-night-hunter", "frost-wool-strider"] else 1.55
			var amp := 0.26
			for li in legs.size():
				var lpiv := legs[li] as Node3D
				var side_ph := 0.0 if (li % 2 == 0) else PI
				var pair_ph := float(int(li / 2)) * (TAU / 3.0)
				lpiv.rotation.x = sin(t * freq * TAU * 0.42 + ph + side_ph + pair_ph) * amp * (0.25 + 0.75 * walk_gate)

			if rec["head"] != null:
				var graze := smoothstep(0.20, -0.45, pause_wave)
				if sp in ["bell-horn-stag", "frost-wool-strider", "dalab-pack-saurian"]:
					(rec["head"] as Node3D).rotation.x = lerpf(0.04, 0.34, graze)
					(rec["head"] as Node3D).rotation.y = 0.22 * sin(t * 0.9 + ph)
				else:
					(rec["head"] as Node3D).rotation.y = 0.28 * sin(t * 1.2 + ph)

		if not species_anchors.has(sp):
			species_anchors[sp] = {
				"pos": n.global_position,
				"fwd": n.global_transform.basis.z.normalized(),
				"scale": float(rec["scale"]),
			}
