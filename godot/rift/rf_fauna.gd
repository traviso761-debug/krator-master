extends RefCounted
## NATIVE RIFT FAUNA FOR GODOT 4.7.2 (`godot/rift/rf_fauna.gd`).
## Synthesises, places strictly by barometric/elevation habitat zone, and animates at 60 FPS 10 canonical
## native Rift species (`kits/fauna/krator-fauna-wild.js` L227–246, L804–815, L978–995) onto 1K PBR textures
## (`organic.pleat.skin`, `organic.chalicecap`, `organic.tube.waxy`, `surface.cushion`, `bark.lepido`,
## `ground.lichen.crust`) with live diurnal bioluminescence:
##
## GUILD A — STEAMY ABYSSAL HYPERJUNGLE & GRABEN FLOOR (1.9–2.3 atm, +28..+35 °C; `jungle`, `floor`, `savannah`):
##   1. `gapemaw`        (Voraxichthys laciniatus)   — 4.6 m pale crimson-striped 6-limbed lace-cap apex ambusher with hinged fanged maw
##   2. `hookstalker`    (Uncinotherium grallator)   — 5.6 m tall gaunt stilt-limbed primate-headed 6-limbed open-floor & savanna stalker
##   3. `spore-drifter`  (Aerovelum translucens)     — 3.4 m span translucent glass-green 6-limbed spore-cloud filter-glider
##   4. `gloam-hanger`   (Nyctolophus esca)          — 3.4 m span dusk-violet lace-cap ambush glider with glowing forehead angler-lure
##   5. `lamp-glider`    (Photopetaurus cyanonotus)  — 1.3 m masked 6-limbed stalk-climber with 5 glowing cyan dorsal photophores
##   6. `slime-grazer`   (Limaxolux iridescens)      — 2.2 m translucent bioluminescent eyestalked mat-slug on wet algal/slime shores
##   7. `acid-pool-eel`  (Ophidacidus striatus)      — 2.2 m warning-striped chartreuse-olive sinuous brine eel in algal shallows & streams
##
## GUILD B — TEMPERATE CLOUD-FOREST SKY-ISLAND & HORST PLATEAU (1.21–1.65 atm, +12..+22 °C; `highland`, `plateau`):
##   8. `rift-sailwing`  (Quetzalpatagium altivolans)— 10.4 m span Quetzalcoatlus-scale 6-limbed horst-escarpment mega-soarer
##   9. `lichen-cropper` (Testudoplax lichenivora)   — 2.7 m domed hexagonal-plated browser overgrown with living cloud-moss & fog-lichen
##  10. `rift-stalker`   (Dolichognathus lucifer)    — 3.6 m thin-legged dark indigo-chitin crag hunter with glowing bioluminescent jaw-lure

const RfAlienFlora := preload("res://rift/rf_alien_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")

const FLOOR_SPECIES := [
	"gapemaw",
	"hookstalker",
	"spore-drifter",
	"gloam-hanger",
	"lamp-glider",
	"slime-grazer",
	"acid-pool-eel",
]
const CLOUD_SPECIES := [
	"rift-sailwing",
	"lichen-cropper",
	"rift-stalker",
]
const ALL_SPECIES := [
	"gapemaw",
	"hookstalker",
	"spore-drifter",
	"gloam-hanger",
	"lamp-glider",
	"slime-grazer",
	"acid-pool-eel",
	"rift-sailwing",
	"lichen-cropper",
	"rift-stalker",
]

const SPECIES_INFO := {
	"gapemaw": {
		"name": "Gapemaw (Voraxichthys laciniatus)",
		"guild": "floor",
		"role": "apex_ambusher",
		"radius": 2.4,
		"note": "Abyssal Hyperjungle Floor (1.9 atm) · Bulky pale crimson-striped six-limbed spore-forest apex predator built round a vast hinged fanged maw",
	},
	"hookstalker": {
		"name": "Hookstalker (Uncinotherium grallator)",
		"guild": "floor",
		"role": "stilt_predator",
		"radius": 2.8,
		"note": "Abyssal Rift Savanna & Floor (1.94 atm) · Gaunt 5.6 m stilt-limbed, brow-ridged primate-headed six-limbed stalker with hooked hands",
	},
	"spore-drifter": {
		"name": "Spore Drifter (Aerovelum translucens)",
		"guild": "floor",
		"role": "filter_glider",
		"radius": 1.6,
		"note": "Abyssal Hyperjungle Floor (1.9 atm) · Feather-light translucent glass-green six-limbed glider sieving spore-clouds on glowing green-tipped patagia",
	},
	"gloam-hanger": {
		"name": "Gloam Hanger (Nyctolophus esca)",
		"guild": "floor",
		"role": "lure_glider",
		"radius": 1.7,
		"note": "Abyssal Hyperjungle Floor (1.9 atm) · Dusk-violet six-limbed lace-cap ambush glider dangling a glowing emerald angler-lure from its forehead",
	},
	"lamp-glider": {
		"name": "Lamp Glider (Photopetaurus cyanonotus)",
		"guild": "floor",
		"role": "climber",
		"radius": 0.65,
		"note": "Abyssal Hyperjungle Floor (1.9 atm) · Masked six-limbed fungal-stalk climber & cap glider with five glowing cyan dorsal lamps",
	},
	"slime-grazer": {
		"name": "Slime-Grazer (Limaxolux iridescens)",
		"guild": "floor",
		"role": "mat_grazer",
		"radius": 1.15,
		"note": "Abyssal Algal Shore & Hyperjungle Floor (1.9 atm) · Translucent glowing slug-like mat-eater with tall eyestalks grazing bioluminescent slime films",
	},
	"acid-pool-eel": {
		"name": "Acid-Pool Eel (Ophidacidus striatus)",
		"guild": "floor",
		"role": "swimmer",
		"radius": 1.10,
		"note": "Abyssal Algal Brine & Jungle Streams (1.9 atm) · Warning-striped chartreuse-and-olive acid-proof eel swimming in sinuous tangles",
	},
	"rift-sailwing": {
		"name": "Rift Sailwing (Quetzalpatagium altivolans)",
		"guild": "cloud",
		"role": "mega_soarer",
		"radius": 4.8,
		"note": "Sky-Island Horst Escarpments (1.25–1.65 atm) · Quetzalcoatlus-scale 10.4 m six-limbed thermal mega-soarer whose wing-veins glow teal at dusk",
	},
	"lichen-cropper": {
		"name": "Lichen-Cropper (Testudoplax lichenivora)",
		"guild": "cloud",
		"role": "plated_grazer",
		"radius": 1.45,
		"note": "Temperate Cloud-Forest Sky-Island (1.28 atm) · Domed hexagonal-plated horny-beaked browser overgrown with living cloud-moss & silver fog-lichen",
	},
	"rift-stalker": {
		"name": "Rift Stalker (Dolichognathus lucifer)",
		"guild": "cloud",
		"role": "crag_predator",
		"radius": 1.85,
		"note": "Temperate Cloud-Forest Crags & Horst Rim (1.30 atm) · Tall thin-legged dark chitinous hunter whose bioluminescent jaw glows to draw prey in the fog",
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
# 1. 1K PBR MATERIALS & SHARED SCULPTED MESH PRIMITIVES
# ==============================================================================

func ensure_prototypes(lib_dir: String, tex_fn: Callable) -> void:
	if _built_protos:
		return
	_built_protos = true
	_build_materials(lib_dir, tex_fn)
	_build_all_species_meshes()


func _make_pbr(lib_dir: String, tex_fn: Callable, folder: String, desat: float, n_scale: float,
		r_lift: float, rough_k: float, silk_back := 0.0, irid := false, norm_ext := "jpg") -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = KratorBiome.BARK
	sm.set_shader_parameter("srgb_vcol", false)
	sm.set_shader_parameter("rough_k", rough_k)
	sm.set_shader_parameter("silk_back_k", silk_back)
	var at: Texture2D = tex_fn.call(lib_dir + folder + "/albedo.jpg", "albedo")
	if at != null:
		sm.set_shader_parameter("albedo_tex", at)
		sm.set_shader_parameter("has_tex", true)
		sm.set_shader_parameter("desat_gain", desat)
	var nt: Texture2D = tex_fn.call(lib_dir + folder + "/normal." + norm_ext, "normal")
	if nt != null:
		sm.set_shader_parameter("normal_tex", nt)
		sm.set_shader_parameter("has_normal", true)
		sm.set_shader_parameter("normal_scale", n_scale)
	var rt: Texture2D = tex_fn.call(lib_dir + folder + "/roughness.png", "data")
	if rt != null:
		sm.set_shader_parameter("rough_tex", rt)
		sm.set_shader_parameter("has_rough", true)
		sm.set_shader_parameter("rough_lift", r_lift)
	if irid:
		sm.set_shader_parameter("mode", 1)
		sm.set_shader_parameter("irid_a", Vector3(0.86, 1.12, 1.10))
		sm.set_shader_parameter("irid_b", Vector3(1.22, 0.84, 1.32))
	return sm


func _make_glow_mat(col: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(0.95, 1.0, 0.98)
	m.roughness = 0.22
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	return m


func _build_materials(lib_dir: String, tex_fn: Callable) -> void:
	_mats["hide_skin"] = _make_pbr(lib_dir, tex_fn, "organic.pleat.skin", 1.30, 1.12, 0.08, 0.46, 0.14, false)
	_mats["chitin_plate"] = _make_pbr(lib_dir, tex_fn, "organic.chalicecap", 1.10, 1.18, 0.06, 0.38, 0.12, true)
	_mats["glass_membrane"] = _make_pbr(lib_dir, tex_fn, "organic.tube.waxy", 1.35, 0.88, 0.03, 0.28, 0.88, true)
	_mats["fur_coat"] = _make_pbr(lib_dir, tex_fn, "surface.cushion", 1.15, 1.24, 0.24, 0.84, 0.08, false)
	_mats["scale_lepido"] = _make_pbr(lib_dir, tex_fn, "bark.lepido", 1.20, 1.22, 0.10, 0.48, 0.12, true)
	_mats["fang_ivory"] = _make_pbr(lib_dir, tex_fn, "organic.tube.waxy", 1.35, 0.65, 0.02, 0.24, 0.35, false)

	_mats["glow_cyan"] = _make_glow_mat(Color(0.24, 0.96, 0.88), 1.75)
	_mats["glow_lime"] = _make_glow_mat(Color(0.56, 1.0, 0.38), 1.85)
	_mats["glow_amber"] = _make_glow_mat(Color(1.0, 0.72, 0.20), 1.55)


func set_diurnal_glow(night_k: float) -> void:
	var k := clampf(night_k, 0.0, 1.0)
	if _mats.has("glow_cyan"):
		(_mats["glow_cyan"] as StandardMaterial3D).emission_energy_multiplier = lerpf(1.55, 3.85, k)
	if _mats.has("glow_lime"):
		(_mats["glow_lime"] as StandardMaterial3D).emission_energy_multiplier = lerpf(1.65, 4.10, k)
	if _mats.has("glow_amber"):
		(_mats["glow_amber"] as StandardMaterial3D).emission_energy_multiplier = lerpf(1.35, 3.10, k)


static func _add_wing_web(B: Dictionary, p_shoulder: Vector3, spar_tips: Array, col_inner: Color, col_outer: Color) -> void:
	# Builds a double-sided sagged patagial membrane web across 3 radial limb spars (`limbWeb` in `krator-fauna-wild.js`!)
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	for si in (spar_tips.size() - 1):
		var t_a: Vector3 = spar_tips[si]
		var t_b: Vector3 = spar_tips[si + 1]
		var nu := 5
		var nv := 5
		var base := V.size()
		for j in range(nv + 1):
			var v := float(j) / float(nv)
			for i in range(nu + 1):
				var u := float(i) / float(nu)
				var rim := t_a.lerp(t_b, u)
				# Scalloped trailing edge & aerodynamic camber sag
				var edge_scallop := -0.10 * sin(u * PI) * v * v * p_shoulder.distance_to(rim)
				var camber := 0.09 * sin(v * PI) * (1.0 - 0.35 * absf(u - 0.5)) * p_shoulder.distance_to(rim)
				var pt := p_shoulder.lerp(rim, v) + Vector3(0.0, camber + edge_scallop * 0.25, edge_scallop * 0.65)
				V.append(pt)
				N.append(Vector3(0.0, 1.0, 0.08).normalized())
				UV0.append(Vector2(u, v))
				C.append(col_inner.lerp(col_outer, pow(v, 0.85)))
		var st := nu + 1
		for j in nv:
			for i in nu:
				var a := base + j * st + i
				var b := a + 1
				var c := a + st
				var d := c + 1
				RfAlienFlora._tri(B, a, b, d, Vector3.UP)
				RfAlienFlora._tri(B, a, d, c, Vector3.UP)


static func _mi(mesh: ArrayMesh, mat: Material, nm := "Part") -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = nm
	n.mesh = mesh
	n.material_override = mat
	return n


# ==============================================================================
# 2. SPECIES-BY-SPECIES SCULPTED 3D MESH TEMPLATES
# ==============================================================================

func _build_all_species_meshes() -> void:
	# ------------------------------------------------------------------
	# 1. GAPEMAW (`4.6 m` bulky pale bone-ivory & crimson-striped 6-limbed apex ambusher)
	# ------------------------------------------------------------------
	var gm_body := RfAlienFlora._new_buf()
	var gm_fang := RfAlienFlora._new_buf()
	var gm_eye := RfAlienFlora._new_buf()
	var gm_pts: Array = []
	var gm_rads: Array = []
	var gm_cols: Array = []
	for r in 11:
		var t := float(r) / 10.0
		var z := lerpf(-2.15, 1.35, t)
		var y := 0.12 * sin(t * PI) - 0.14 * pow(1.0 - t, 2.0)
		gm_pts.append(Vector3(0.0, y, z))
		var prof := sin(clampf(t * 0.88 + 0.10, 0.05, 0.98) * PI)
		gm_rads.append(lerpf(0.14, 0.86, pow(prof, 0.62)))
		var stripe := sin(z * 6.8) > 0.30
		gm_cols.append(Color(1.05, 0.12, 0.18) if stripe else Color(1.32, 1.26, 1.20))
	RfAlienFlora._add_tube(gm_body, gm_pts, gm_rads, gm_cols, 14, 2.0, 0.6, 1.0, 1.0, 0.0, 8, 0.05, true)
	# Broad upper cranium & snout (+Z forward)
	RfAlienFlora._add_ellipsoid(gm_body, Vector3(0.0, 0.22, 1.72), Vector3(0.68, 0.38, 0.64),
		Color(1.35, 1.28, 1.22), Color(1.02, 0.16, 0.22), 14, 8, 1.0, 0.0, 6, 0.04)
	for sd in [-1.0, 1.0]:
		RfAlienFlora._add_ellipsoid(gm_eye, Vector3(sd * 0.48, 0.36, 1.88), Vector3(0.09, 0.08, 0.10),
			Color(0.95, 1.0, 0.45), Color(0.55, 0.95, 0.35), 8, 6)
	# Upper tooth row (gleaming white interlocking conical fangs!)
	for ti in 9:
		var u := lerpf(-0.85, 0.85, float(ti) / 8.0)
		var tx := sin(u * 1.35) * 0.56
		var tz := 1.62 + cos(u * 1.35) * 0.58
		RfAlienFlora._add_tube(gm_fang, [Vector3(tx, 0.06, tz), Vector3(tx * 0.96, -0.32, tz + 0.04)],
			[0.068, 0.007], [Color(1.45, 1.40, 1.30), Color(1.65, 1.62, 1.55)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)

	# Hinged lower jaw mesh (pivots at `(0, -0.04, 1.28)`)
	var gm_jaw := RfAlienFlora._new_buf()
	var gm_jfang := RfAlienFlora._new_buf()
	RfAlienFlora._add_ellipsoid(gm_jaw, Vector3(0.0, -0.10, 0.46), Vector3(0.62, 0.22, 0.62),
		Color(1.02, 0.16, 0.22), Color(1.28, 1.22, 1.16), 12, 7)
	for ti in 8:
		var u := lerpf(-0.82, 0.82, float(ti) / 7.0)
		var tx := sin(u * 1.32) * 0.52
		var tz := 0.38 + cos(u * 1.32) * 0.56
		RfAlienFlora._add_tube(gm_jfang, [Vector3(tx, 0.0, tz), Vector3(tx * 0.95, 0.34, tz + 0.03)],
			[0.062, 0.007], [Color(1.45, 1.40, 1.30), Color(1.65, 1.62, 1.55)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)

	var gm_leg := RfAlienFlora._new_buf()
	RfAlienFlora._add_tube(gm_leg,
		[Vector3.ZERO, Vector3(0.28, -0.42, 0.04), Vector3(0.38, -1.08, 0.10), Vector3(0.42, -1.32, 0.20)],
		[0.24, 0.20, 0.15, 0.18],
		[Color(0.84, 0.80, 0.76), Color(0.74, 0.18, 0.24), Color(0.82, 0.78, 0.74), Color(0.34, 0.28, 0.28)],
		8, 1.0, 1.0, 1.0, 1.0, 0.0)
	_meshes["gapemaw"] = {
		"body": RfAlienFlora._commit_mesh(gm_body, false),
		"fang": RfAlienFlora._commit_mesh(gm_fang, false),
		"eye": RfAlienFlora._commit_mesh(gm_eye, false),
		"jaw": RfAlienFlora._commit_mesh(gm_jaw, false),
		"jfang": RfAlienFlora._commit_mesh(gm_jfang, false),
		"leg": RfAlienFlora._commit_mesh(gm_leg, false),
	}

	# ------------------------------------------------------------------
	# 2. HOOKSTALKER (`5.4 m` tall gaunt primate-headed 6-limbed stilt stalker)
	# ------------------------------------------------------------------
	var hs_body := RfAlienFlora._new_buf()
	RfAlienFlora._add_tube(hs_body,
		[Vector3(0.0, 0.45, -2.85), Vector3(0.0, 0.22, -1.80), Vector3(0.0, 0.05, -0.75),
		 Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.26, 0.75)],
		[0.03, 0.07, 0.28, 0.44, 0.36],
		[Color(0.22, 0.16, 0.14), Color(0.34, 0.24, 0.18), Color(0.42, 0.30, 0.22), Color(0.46, 0.32, 0.24), Color(0.38, 0.26, 0.20)],
		10, 1.5, 0.6, 1.0, 1.0, 0.0)
	var hs_head := RfAlienFlora._new_buf()
	var hs_eye := RfAlienFlora._new_buf()
	# Brow-ridged forward-eyed primate cranium
	RfAlienFlora._add_ellipsoid(hs_head, Vector3(0.0, 0.24, 0.24), Vector3(0.32, 0.30, 0.34),
		Color(0.46, 0.34, 0.26), Color(0.24, 0.18, 0.14), 12, 8)
	RfAlienFlora._add_ellipsoid(hs_head, Vector3(0.0, 0.34, 0.48), Vector3(0.28, 0.09, 0.14),
		Color(0.28, 0.20, 0.16), Color(0.18, 0.12, 0.10), 10, 6) # heavy brow ridge
	for sd in [-1.0, 1.0]:
		RfAlienFlora._add_ellipsoid(hs_eye, Vector3(sd * 0.13, 0.25, 0.54), Vector3(0.065, 0.065, 0.05),
			Color(1.0, 0.78, 0.22), Color(0.92, 0.48, 0.12), 8, 6)
	# Impossibly long angular stilt limb (`2.85 m` drop!) ending in 4-fingered hooked claws
	var hs_leg := RfAlienFlora._new_buf()
	RfAlienFlora._add_tube(hs_leg,
		[Vector3.ZERO, Vector3(0.68, 0.42, 0.08), Vector3(0.92, -1.25, -0.10), Vector3(0.78, -2.72, 0.14)],
		[0.15, 0.12, 0.085, 0.065],
		[Color(0.42, 0.30, 0.22), Color(0.34, 0.24, 0.18), Color(0.26, 0.18, 0.15), Color(0.18, 0.14, 0.12)],
		7, 1.0, 0.6, 1.0, 1.0, 0.0)
	for fi in 3:
		var fx := 0.78 + float(fi - 1) * 0.06
		RfAlienFlora._add_tube(hs_leg,
			[Vector3(fx, -2.70, 0.14), Vector3(fx, -2.80, 0.32), Vector3(fx, -2.86, 0.24)],
			[0.032, 0.022, 0.006], [Color(0.18, 0.14, 0.12), Color(0.12, 0.10, 0.10), Color(0.08, 0.06, 0.06)], 5, 1.0, 1.0, 1.0, 1.0, 0.0)
	_meshes["hookstalker"] = {
		"body": RfAlienFlora._commit_mesh(hs_body, false),
		"head": RfAlienFlora._commit_mesh(hs_head, false),
		"eye": RfAlienFlora._commit_mesh(hs_eye, false),
		"leg": RfAlienFlora._commit_mesh(hs_leg, false),
	}

	# ------------------------------------------------------------------
	# 3. SPORE-DRIFTER (`3.4 m` span glass-green 6-limbed bioluminescent filter glider)
	# ------------------------------------------------------------------
	var sd_body := RfAlienFlora._new_buf()
	var sd_glow := RfAlienFlora._new_buf()
	RfAlienFlora._add_tube(sd_body,
		[Vector3(0.0, 0.04, -1.15), Vector3(0.0, 0.0, -0.35), Vector3(0.0, 0.02, 0.38), Vector3(0.0, 0.0, 0.72)],
		[0.012, 0.065, 0.085, 0.048],
		[Color(0.72, 0.94, 0.80), Color(0.62, 0.88, 0.72), Color(0.76, 0.96, 0.84), Color(0.84, 0.98, 0.88)],
		8, 1.0, 1.0, 1.0, 1.0, 0.0)
	for sd_e in [-1.0, 1.0]:
		RfAlienFlora._add_ellipsoid(sd_glow, Vector3(sd_e * 0.045, 0.03, 0.66), Vector3(0.028, 0.028, 0.032),
			Color(0.68, 1.0, 0.46), Color(0.38, 0.96, 0.56), 6, 5)
	for side_i in 2:
		var sgn := -1.0 if side_i == 0 else 1.0
		var w_buf := RfAlienFlora._new_buf()
		var g_buf := RfAlienFlora._new_buf()
		var tips := [
			Vector3(sgn * 1.48, 0.06, 0.62),
			Vector3(sgn * 1.72, 0.04, -0.04),
			Vector3(sgn * 1.18, 0.02, -0.68),
		]
		for tp: Vector3 in tips:
			RfAlienFlora._add_tube(w_buf, [Vector3(sgn * 0.06, 0.01, tp.z * 0.35), tp],
				[0.024, 0.009], [Color(0.68, 0.92, 0.76), Color(0.86, 0.98, 0.88)], 5, 1.0, 1.0, 1.0, 1.0, 0.0)
			RfAlienFlora._add_ellipsoid(g_buf, tp, Vector3(0.055, 0.038, 0.055),
				Color(0.68, 1.0, 0.46), Color(0.32, 0.96, 0.62), 7, 5)
		_add_wing_web(w_buf, Vector3(sgn * 0.06, 0.01, 0.05), tips, Color(0.64, 0.92, 0.76), Color(0.84, 0.98, 0.88))
		_meshes["spore_wing_" + ("l" if side_i == 0 else "r")] = RfAlienFlora._commit_mesh(w_buf, false)
		_meshes["spore_glow_" + ("l" if side_i == 0 else "r")] = RfAlienFlora._commit_mesh(g_buf, false)
	_meshes["spore-drifter"] = {
		"body": RfAlienFlora._commit_mesh(sd_body, false),
		"glow": RfAlienFlora._commit_mesh(sd_glow, false),
	}

	# ------------------------------------------------------------------
	# 4. GLOAM-HANGER (`3.4 m` span dusk-violet ambush glider with glowing forehead angler-lure!)
	# ------------------------------------------------------------------
	var gh_body := RfAlienFlora._new_buf()
	var gh_fang := RfAlienFlora._new_buf()
	var gh_lure := RfAlienFlora._new_buf()
	var gh_orb := RfAlienFlora._new_buf()
	RfAlienFlora._add_tube(gh_body,
		[Vector3(0.0, 0.04, -1.35), Vector3(0.0, 0.0, -0.45), Vector3(0.0, 0.02, 0.42), Vector3(0.0, -0.02, 0.86)],
		[0.018, 0.14, 0.18, 0.11],
		[Color(0.18, 0.12, 0.30), Color(0.26, 0.18, 0.42), Color(0.32, 0.22, 0.50), Color(0.22, 0.16, 0.36)],
		10, 1.0, 1.0, 1.0, 1.0, 0.0)
	for sd_f in [-1.0, 1.0]:
		RfAlienFlora._add_tube(gh_fang, [Vector3(sd_f * 0.065, -0.06, 0.80), Vector3(sd_f * 0.055, -0.20, 0.84)],
			[0.022, 0.004], [Color(0.95, 0.92, 0.88), Color(1.0, 1.0, 0.96)], 5, 1.0, 1.0, 1.0, 1.0, 0.0)
		RfAlienFlora._add_ellipsoid(gh_orb, Vector3(sd_f * 0.08, 0.04, 0.78), Vector3(0.034, 0.034, 0.038),
			Color(0.38, 1.0, 0.68), Color(0.18, 0.92, 0.78), 6, 5)
	# Articulated dangling forehead angler-lure!
	RfAlienFlora._add_tube(gh_lure,
		[Vector3.ZERO, Vector3(0.0, 0.16, 0.22), Vector3(0.0, 0.04, 0.44), Vector3(0.0, -0.18, 0.52)],
		[0.022, 0.016, 0.012, 0.008],
		[Color(0.28, 0.18, 0.44), Color(0.34, 0.24, 0.54), Color(0.26, 0.68, 0.64), Color(0.38, 0.98, 0.72)],
		6, 1.0, 1.0, 1.0, 1.0, 0.0)
	RfAlienFlora._add_ellipsoid(gh_orb, Vector3(0.0, -0.22, 0.53), Vector3(0.075, 0.095, 0.075),
		Color(0.46, 1.0, 0.72), Color(0.18, 0.94, 0.86), 8, 6)
	for side_g in 2:
		var sgn_g := -1.0 if side_g == 0 else 1.0
		var gw_buf := RfAlienFlora._new_buf()
		var tips_g := [
			Vector3(sgn_g * 1.52, 0.04, 0.58),
			Vector3(sgn_g * 1.74, 0.02, -0.08),
			Vector3(sgn_g * 1.16, -0.02, -0.74),
		]
		for tpg: Vector3 in tips_g:
			RfAlienFlora._add_tube(gw_buf, [Vector3(sgn_g * 0.12, 0.0, tpg.z * 0.35), tpg],
				[0.038, 0.014], [Color(0.26, 0.18, 0.42), Color(0.44, 0.32, 0.66)], 5, 1.0, 1.0, 1.0, 1.0, 0.0)
		_add_wing_web(gw_buf, Vector3(sgn_g * 0.12, 0.0, 0.04), tips_g, Color(0.24, 0.16, 0.40), Color(0.46, 0.28, 0.68))
		_meshes["gloam_wing_" + ("l" if side_g == 0 else "r")] = RfAlienFlora._commit_mesh(gw_buf, false)
	_meshes["gloam-hanger"] = {
		"body": RfAlienFlora._commit_mesh(gh_body, false),
		"fang": RfAlienFlora._commit_mesh(gh_fang, false),
		"lure": RfAlienFlora._commit_mesh(gh_lure, false),
		"orb": RfAlienFlora._commit_mesh(gh_orb, false),
	}

	# ------------------------------------------------------------------
	# 5. LAMP-GLIDER (`1.3 m` masked 6-limbed stalk-climber with 5 glowing cyan dorsal lamps)
	# ------------------------------------------------------------------
	var lg_body := RfAlienFlora._new_buf()
	var lg_lamp := RfAlienFlora._new_buf()
	RfAlienFlora._add_tube(lg_body,
		[Vector3(0.0, 0.02, -0.58), Vector3(0.0, 0.0, -0.18), Vector3(0.0, 0.02, 0.22), Vector3(0.0, 0.03, 0.44)],
		[0.018, 0.095, 0.11, 0.075],
		[Color(0.18, 0.16, 0.26), Color(0.28, 0.24, 0.40), Color(0.34, 0.28, 0.46), Color(0.76, 0.76, 0.84)],
		9, 1.0, 1.0, 1.0, 1.0, 0.0)
	# 5 glowing cyan dorsal lamps + glowing limb-tips!
	for li in 5:
		var lz := lerpf(-0.22, 0.24, float(li) / 4.0)
		RfAlienFlora._add_ellipsoid(lg_lamp, Vector3(0.0, 0.11, lz), Vector3(0.034, 0.026, 0.038),
			Color(0.36, 1.0, 0.94), Color(0.16, 0.86, 0.98), 7, 5)
	for sd_l in [-1.0, 1.0]:
		var tips_l := [
			Vector3(sd_l * 0.46, -0.06, 0.28),
			Vector3(sd_l * 0.50, -0.06, 0.02),
			Vector3(sd_l * 0.42, -0.06, -0.24),
		]
		for tpl: Vector3 in tips_l:
			RfAlienFlora._add_tube(lg_body, [Vector3(sd_l * 0.08, 0.0, tpl.z * 0.7), tpl],
				[0.026, 0.016], [Color(0.28, 0.24, 0.40), Color(0.42, 0.56, 0.72)], 5, 1.0, 1.0, 1.0, 1.0, 0.0)
			RfAlienFlora._add_ellipsoid(lg_lamp, tpl, Vector3(0.030, 0.024, 0.030),
				Color(0.36, 1.0, 0.94), Color(0.16, 0.86, 0.98), 6, 5)
		_add_wing_web(lg_body, Vector3(sd_l * 0.08, 0.0, 0.02), tips_l, Color(0.26, 0.34, 0.52), Color(0.36, 0.64, 0.78))
	_meshes["lamp-glider"] = {
		"body": RfAlienFlora._commit_mesh(lg_body, false),
		"lamp": RfAlienFlora._commit_mesh(lg_lamp, false),
	}

	# ------------------------------------------------------------------
	# 6. SLIME-GRAZER (`2.2 m` translucent glowing slug-like mat-eater with tall eyestalks)
	# ------------------------------------------------------------------
	var sg_body := RfAlienFlora._new_buf()
	var sg_glow := RfAlienFlora._new_buf()
	var sg_pts: Array = []
	var sg_rads: Array = []
	var sg_cols: Array = []
	for r in 10:
		var t := float(r) / 9.0
		var z := lerpf(-1.12, 0.98, t)
		var hump := sin(pow(t, 0.78) * PI)
		sg_pts.append(Vector3(0.0, 0.14 + 0.16 * hump, z))
		sg_rads.append(lerpf(0.08, 0.44, hump))
		sg_cols.append(Color(0.24, 0.72, 0.52).lerp(Color(0.56, 0.96, 0.78), hump))
	RfAlienFlora._add_tube(sg_body, sg_pts, sg_rads, sg_cols, 14, 1.5, 0.8, 1.0, 1.0, 0.0, 8, 0.09, true)
	# Broad undulating pedal mucus skirt
	RfAlienFlora._add_ellipsoid(sg_body, Vector3(0.0, 0.07, -0.05), Vector3(0.62, 0.11, 1.12),
		Color(0.46, 0.92, 0.76), Color(0.20, 0.56, 0.48), 16, 6, 1.0, 0.0, 12, 0.09)
	# Glowing dorsal bioluminescent cerata nodules
	for ci in 6:
		var cz := lerpf(-0.68, 0.56, float(ci) / 5.0)
		RfAlienFlora._add_ellipsoid(sg_glow, Vector3(0.0, 0.44 - absf(cz) * 0.16, cz), Vector3(0.14, 0.09, 0.14),
			Color(0.46, 1.0, 0.82), Color(0.22, 0.86, 0.96), 8, 5)
	var sg_stalk := RfAlienFlora._new_buf()
	var sg_eball := RfAlienFlora._new_buf()
	RfAlienFlora._add_tube(sg_stalk, [Vector3.ZERO, Vector3(0.06, 0.24, 0.12), Vector3(0.10, 0.44, 0.20)],
		[0.042, 0.026, 0.018], [Color(0.36, 0.82, 0.64), Color(0.54, 0.94, 0.76), Color(0.72, 0.98, 0.84)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
	RfAlienFlora._add_ellipsoid(sg_eball, Vector3(0.10, 0.46, 0.21), Vector3(0.052, 0.052, 0.052),
		Color(0.88, 1.0, 0.42), Color(0.42, 0.98, 0.68), 8, 6)
	_meshes["slime-grazer"] = {
		"body": RfAlienFlora._commit_mesh(sg_body, false),
		"glow": RfAlienFlora._commit_mesh(sg_glow, false),
		"stalk": RfAlienFlora._commit_mesh(sg_stalk, false),
		"eball": RfAlienFlora._commit_mesh(sg_eball, false),
	}

	# ------------------------------------------------------------------
	# 7. ACID-POOL EEL (`2.2 m` warning-striped chartreuse & olive brine swimmer)
	# ------------------------------------------------------------------
	var eel_seg := RfAlienFlora._new_buf()
	var eel_glow := RfAlienFlora._new_buf()
	RfAlienFlora._add_ellipsoid(eel_seg, Vector3.ZERO, Vector3(0.085, 0.11, 0.18),
		Color(0.22, 0.34, 0.16), Color(0.12, 0.20, 0.10), 10, 6)
	RfAlienFlora._add_ellipsoid(eel_glow, Vector3(0.0, 0.03, 0.0), Vector3(0.090, 0.118, 0.065),
		Color(0.78, 1.0, 0.24), Color(0.42, 0.92, 0.28), 8, 5)
	_meshes["acid-pool-eel"] = {
		"seg": RfAlienFlora._commit_mesh(eel_seg, false),
		"stripe": RfAlienFlora._commit_mesh(eel_glow, false),
	}

	# ------------------------------------------------------------------
	# 8. RIFT SAILWING (`10.4 m` span Quetzalcoatlus-scale 6-limbed sky-island escarpment mega-soarer!)
	# ------------------------------------------------------------------
	var rs_body := RfAlienFlora._new_buf()
	var rs_glow := RfAlienFlora._new_buf()
	RfAlienFlora._add_tube(rs_body,
		[Vector3(0.0, 0.08, -2.45), Vector3(0.0, 0.0, -0.85), Vector3(0.0, 0.04, 0.65),
		 Vector3(0.0, 0.22, 1.45), Vector3(0.0, 0.18, 2.45)],
		[0.035, 0.34, 0.42, 0.18, 0.045],
		[Color(0.78, 0.76, 0.82), Color(0.84, 0.82, 0.88), Color(0.90, 0.88, 0.94), Color(0.86, 0.84, 0.90), Color(0.68, 0.66, 0.74)],
		12, 1.5, 0.5, 1.0, 1.0, 0.0)
	# Swept cranial crest & dorsal teal-glowing photophores
	RfAlienFlora._add_ellipsoid(rs_body, Vector3(0.0, 0.36, 1.32), Vector3(0.08, 0.20, 0.44),
		Color(0.42, 0.72, 0.70), Color(0.82, 0.80, 0.86), 10, 6)
	for gi in 6:
		RfAlienFlora._add_ellipsoid(rs_glow, Vector3(0.0, 0.40, lerpf(-0.75, 0.65, float(gi) / 5.0)),
			Vector3(0.065, 0.045, 0.085), Color(0.48, 1.0, 0.84), Color(0.22, 0.88, 0.82), 7, 5)
	for side_s in 2:
		var sgn_s := -1.0 if side_s == 0 else 1.0
		var sw_buf := RfAlienFlora._new_buf()
		var sg_buf := RfAlienFlora._new_buf()
		var tips_s := [
			Vector3(sgn_s * 4.85, 0.24, 1.25),
			Vector3(sgn_s * 5.25, 0.14, -0.35),
			Vector3(sgn_s * 3.20, -0.05, -1.85),
		]
		for tps: Vector3 in tips_s:
			RfAlienFlora._add_tube(sw_buf, [Vector3(sgn_s * 0.32, 0.04, tps.z * 0.28), tps],
				[0.11, 0.032], [Color(0.86, 0.84, 0.90), Color(0.62, 0.84, 0.82)], 6, 1.0, 0.5, 1.0, 1.0, 0.0)
			# Glowing teal bioluminescent wing-vein lines & wingtip beacons (`krator-fauna-wild.js` L993!)
			RfAlienFlora._add_tube(sg_buf, [Vector3(sgn_s * 0.55, 0.07, tps.z * 0.30), tps],
				[0.032, 0.022], [Color(0.28, 0.94, 0.80), Color(0.56, 1.0, 0.88)], 4, 1.0, 1.0, 1.0, 1.0, 0.0)
		_add_wing_web(sw_buf, Vector3(sgn_s * 0.32, 0.04, 0.05), tips_s, Color(0.84, 0.82, 0.88), Color(0.32, 0.72, 0.68))
		_meshes["sail_wing_" + ("l" if side_s == 0 else "r")] = RfAlienFlora._commit_mesh(sw_buf, false)
		_meshes["sail_glow_" + ("l" if side_s == 0 else "r")] = RfAlienFlora._commit_mesh(sg_buf, false)
	_meshes["rift-sailwing"] = {
		"body": RfAlienFlora._commit_mesh(rs_body, false),
		"glow": RfAlienFlora._commit_mesh(rs_glow, false),
	}

	# ------------------------------------------------------------------
	# 9. LICHEN-CROPPER (`2.7 m` domed hexagonal-plated cloud-island browser overgrown with living moss!)
	# ------------------------------------------------------------------
	var lc_shell := RfAlienFlora._new_buf()
	var lc_moss := RfAlienFlora._new_buf()
	RfAlienFlora._add_ellipsoid(lc_shell, Vector3(0.0, 0.14, 0.0), Vector3(0.76, 0.52, 1.08),
		Color(0.46, 0.52, 0.44), Color(0.26, 0.30, 0.26), 16, 10, 1.0, 0.0, 10, 0.07)
	# Overlapping dorsal carapace ridge scutes + living cloud-moss & silver lichen bolsters on its back!
	for pi in 5:
		var pz := lerpf(-0.72, 0.62, float(pi) / 4.0)
		var py := 0.48 + 0.16 * sin(float(pi) / 4.0 * PI)
		RfAlienFlora._add_ellipsoid(lc_moss, Vector3(0.0, py, pz), Vector3(0.48, 0.18, 0.28),
			Color(0.44, 0.68, 0.36), Color(0.62, 0.74, 0.58), 10, 6, 1.0, 0.0, 6, 0.12)
	RfAlienFlora._add_tube(lc_shell, [Vector3(0.0, 0.0, -1.02), Vector3(0.0, -0.06, -1.42)],
		[0.18, 0.04], [Color(0.38, 0.42, 0.36), Color(0.26, 0.30, 0.26)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)

	var lc_head := RfAlienFlora._new_buf()
	var lc_eye := RfAlienFlora._new_buf()
	RfAlienFlora._add_ellipsoid(lc_head, Vector3(0.0, 0.02, 0.24), Vector3(0.30, 0.25, 0.34),
		Color(0.52, 0.58, 0.48), Color(0.32, 0.36, 0.30), 10, 7)
	# Horny lichen-shaving parrot beak
	RfAlienFlora._add_tube(lc_head, [Vector3(0.0, -0.02, 0.46), Vector3(0.0, -0.14, 0.74)],
		[0.18, 0.036], [Color(0.82, 0.78, 0.60), Color(0.92, 0.88, 0.70)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
	for sd_c in [-1.0, 1.0]:
		RfAlienFlora._add_ellipsoid(lc_eye, Vector3(sd_c * 0.24, 0.08, 0.34), Vector3(0.062, 0.062, 0.062),
			Color(0.68, 1.0, 0.52), Color(0.38, 0.92, 0.48), 6, 5)
	var lc_leg := RfAlienFlora._new_buf()
	RfAlienFlora._add_tube(lc_leg, [Vector3.ZERO, Vector3(0.16, -0.28, 0.04), Vector3(0.18, -0.62, 0.10)],
		[0.16, 0.13, 0.15], [Color(0.42, 0.46, 0.38), Color(0.32, 0.36, 0.30), Color(0.22, 0.24, 0.20)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
	_meshes["lichen-cropper"] = {
		"shell": RfAlienFlora._commit_mesh(lc_shell, false),
		"moss": RfAlienFlora._commit_mesh(lc_moss, false),
		"head": RfAlienFlora._commit_mesh(lc_head, false),
		"eye": RfAlienFlora._commit_mesh(lc_eye, false),
		"leg": RfAlienFlora._commit_mesh(lc_leg, false),
	}

	# ------------------------------------------------------------------
	# 10. RIFT STALKER (`3.6 m` tall thin-legged dark indigo-chitin crag hunter with glowing jaw-lure!)
	# ------------------------------------------------------------------
	var rst_body := RfAlienFlora._new_buf()
	var rst_spot := RfAlienFlora._new_buf()
	RfAlienFlora._add_tube(rst_body,
		[Vector3(0.0, 0.24, -1.95), Vector3(0.0, 0.08, -0.85), Vector3(0.0, 0.0, 0.0),
		 Vector3(0.0, 0.18, 0.68), Vector3(0.0, 0.52, 1.08)],
		[0.018, 0.12, 0.26, 0.22, 0.12],
		[Color(0.10, 0.07, 0.16), Color(0.18, 0.12, 0.28), Color(0.24, 0.16, 0.36), Color(0.20, 0.14, 0.32), Color(0.16, 0.12, 0.26)],
		10, 1.5, 0.8, 1.0, 1.0, 0.0)
	for si_sp in 4:
		RfAlienFlora._add_ellipsoid(rst_spot, Vector3(0.0, 0.24, lerpf(-0.55, 0.45, float(si_sp) / 3.0)),
			Vector3(0.18, 0.05, 0.07), Color(0.38, 1.0, 0.72), Color(0.18, 0.88, 0.86), 7, 5)
	var rst_head := RfAlienFlora._new_buf()
	var rst_jaw := RfAlienFlora._new_buf()
	RfAlienFlora._add_tube(rst_head, [Vector3.ZERO, Vector3(0.0, 0.04, 0.36), Vector3(0.0, -0.04, 0.78)],
		[0.13, 0.10, 0.042], [Color(0.20, 0.14, 0.32), Color(0.26, 0.18, 0.40), Color(0.18, 0.12, 0.28)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)
	# Glowing bioluminescent lower jaw-lure + piercing emerald eyes!
	RfAlienFlora._add_tube(rst_jaw, [Vector3(0.0, -0.05, 0.12), Vector3(0.0, -0.10, 0.74)],
		[0.075, 0.028], [Color(0.24, 0.94, 0.76), Color(0.52, 1.0, 0.72)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
	for sd_r in [-1.0, 1.0]:
		RfAlienFlora._add_ellipsoid(rst_jaw, Vector3(sd_r * 0.09, 0.06, 0.28), Vector3(0.036, 0.036, 0.045),
			Color(0.46, 1.0, 0.68), Color(0.22, 0.92, 0.82), 6, 5)
	var rst_leg := RfAlienFlora._new_buf()
	RfAlienFlora._add_tube(rst_leg,
		[Vector3.ZERO, Vector3(0.20, -0.58, -0.14), Vector3(0.24, -1.24, 0.08), Vector3(0.24, -1.62, 0.16)],
		[0.10, 0.068, 0.044, 0.052],
		[Color(0.22, 0.14, 0.34), Color(0.16, 0.10, 0.26), Color(0.12, 0.08, 0.20), Color(0.26, 0.88, 0.72)],
		7, 1.0, 1.0, 1.0, 1.0, 0.0)
	_meshes["rift-stalker"] = {
		"body": RfAlienFlora._commit_mesh(rst_body, false),
		"spot": RfAlienFlora._commit_mesh(rst_spot, false),
		"head": RfAlienFlora._commit_mesh(rst_head, false),
		"jaw": RfAlienFlora._commit_mesh(rst_jaw, false),
		"leg": RfAlienFlora._commit_mesh(rst_leg, false),
	}


# ==============================================================================
# 3. ARTICULATED SCENE NODE INSTANTIATION + INSPECTOR (`I`) COLLIDER WIRING
# ==============================================================================

func _spawn_animal(sp: String, parent: Node3D, sc: float, phase: float) -> Dictionary:
	var root := Node3D.new()
	root.name = "RfFauna_" + sp
	root.scale = Vector3.ONE * sc
	var info: Dictionary = SPECIES_INFO[sp]
	var meta := {
		"id": "rift_fauna/" + sp,
		"name": str(info["name"]),
		"label": str(info["name"]),
		"kit": "rift_fauna",
		"role": "fauna:" + str(info["role"]),
		"guild": str(info["guild"]),
		"note": str(info["note"]),
	}
	root.set_meta("krator", meta)

	# Attach StaticBody3D on collision_layer = 1 so BiomeTestbed Inspector (`I`) picks every Rift creature!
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
		"jaw": null,
		"lure": null,
		"stalk_l": null,
		"stalk_r": null,
		"segs": [],
	}

	match sp:
		"gapemaw":
			var m: Dictionary = _meshes["gapemaw"]
			var body_n := Node3D.new(); body_n.position = Vector3(0.0, 1.28, 0.0)
			body_n.add_child(_mi(m["body"], _mats["hide_skin"], "Body"))
			body_n.add_child(_mi(m["fang"], _mats["fang_ivory"], "UpperFangs"))
			body_n.add_child(_mi(m["eye"], _mats["glow_lime"], "Eyes"))
			var jaw_n := Node3D.new(); jaw_n.name = "LowerJaw"; jaw_n.position = Vector3(0.0, -0.02, 1.28)
			jaw_n.add_child(_mi(m["jaw"], _mats["hide_skin"], "JawFlesh"))
			jaw_n.add_child(_mi(m["jfang"], _mats["fang_ivory"], "LowerFangs"))
			body_n.add_child(jaw_n)
			rec["jaw"] = jaw_n
			var leg_zs := [0.92, 0.05, -0.86]
			for li in 3:
				for sd in [-1.0, 1.0]:
					var piv := Node3D.new()
					piv.position = Vector3(sd * 0.62, -0.06, float(leg_zs[li]))
					var lmi := _mi(m["leg"], _mats["hide_skin"], "Leg")
					if sd < 0.0:
						lmi.scale.x = -1.0
					piv.add_child(lmi)
					body_n.add_child(piv)
					(rec["legs"] as Array).append(piv)
			root.add_child(body_n)
			rec["body"] = body_n

		"hookstalker":
			var m2: Dictionary = _meshes["hookstalker"]
			var body_n2 := Node3D.new(); body_n2.position = Vector3(0.0, 2.74, 0.0)
			body_n2.add_child(_mi(m2["body"], _mats["fur_coat"], "Torso"))
			var hd2 := Node3D.new(); hd2.position = Vector3(0.0, 0.28, 0.72)
			hd2.add_child(_mi(m2["head"], _mats["fur_coat"], "Skull"))
			hd2.add_child(_mi(m2["eye"], _mats["glow_amber"], "Eyes"))
			body_n2.add_child(hd2)
			rec["head"] = hd2
			var lzs2 := [0.58, 0.0, -0.58]
			for li in 3:
				for sd in [-1.0, 1.0]:
					var piv2 := Node3D.new()
					piv2.position = Vector3(sd * 0.28, 0.0, float(lzs2[li]))
					var lmi2 := _mi(m2["leg"], _mats["fur_coat"], "StiltLeg")
					if sd < 0.0:
						lmi2.scale.x = -1.0
					piv2.add_child(lmi2)
					body_n2.add_child(piv2)
					(rec["legs"] as Array).append(piv2)
			root.add_child(body_n2)
			rec["body"] = body_n2

		"spore-drifter":
			var m3: Dictionary = _meshes["spore-drifter"]
			root.add_child(_mi(m3["body"], _mats["glass_membrane"], "Body"))
			root.add_child(_mi(m3["glow"], _mats["glow_lime"], "Eyes"))
			var wl3 := Node3D.new(); wl3.add_child(_mi(_meshes["spore_wing_l"], _mats["glass_membrane"], "WingL"))
			wl3.add_child(_mi(_meshes["spore_glow_l"], _mats["glow_lime"], "TipsL"))
			var wr3 := Node3D.new(); wr3.add_child(_mi(_meshes["spore_wing_r"], _mats["glass_membrane"], "WingR"))
			wr3.add_child(_mi(_meshes["spore_glow_r"], _mats["glow_lime"], "TipsR"))
			root.add_child(wl3); root.add_child(wr3)
			rec["wing_l"] = wl3; rec["wing_r"] = wr3

		"gloam-hanger":
			var m4: Dictionary = _meshes["gloam-hanger"]
			root.add_child(_mi(m4["body"], _mats["hide_skin"], "Body"))
			root.add_child(_mi(m4["fang"], _mats["fang_ivory"], "Fangs"))
			var lure_n := Node3D.new(); lure_n.position = Vector3(0.0, 0.08, 0.78)
			lure_n.add_child(_mi(m4["lure"], _mats["hide_skin"], "LureStalk"))
			lure_n.add_child(_mi(m4["orb"], _mats["glow_cyan"], "LureOrb"))
			root.add_child(lure_n)
			rec["lure"] = lure_n
			var wl4 := Node3D.new(); wl4.add_child(_mi(_meshes["gloam_wing_l"], _mats["chitin_plate"], "WingL"))
			var wr4 := Node3D.new(); wr4.add_child(_mi(_meshes["gloam_wing_r"], _mats["chitin_plate"], "WingR"))
			root.add_child(wl4); root.add_child(wr4)
			rec["wing_l"] = wl4; rec["wing_r"] = wr4

		"lamp-glider":
			var m5: Dictionary = _meshes["lamp-glider"]
			root.add_child(_mi(m5["body"], _mats["fur_coat"], "Body"))
			root.add_child(_mi(m5["lamp"], _mats["glow_cyan"], "CyanLamps"))

		"slime-grazer":
			var m6: Dictionary = _meshes["slime-grazer"]
			var b6 := Node3D.new()
			b6.add_child(_mi(m6["body"], _mats["glass_membrane"], "Mantle"))
			b6.add_child(_mi(m6["glow"], _mats["glow_cyan"], "BioNodules"))
			var sl := Node3D.new(); sl.position = Vector3(-0.14, 0.24, 0.78)
			var ms_l := _mi(m6["stalk"], _mats["glass_membrane"], "StalkL"); ms_l.scale.x = -1.0
			var me_l := _mi(m6["eball"], _mats["glow_lime"], "EyeL"); me_l.scale.x = -1.0
			sl.add_child(ms_l); sl.add_child(me_l)
			var sr := Node3D.new(); sr.position = Vector3(0.14, 0.24, 0.78)
			sr.add_child(_mi(m6["stalk"], _mats["glass_membrane"], "StalkR"))
			sr.add_child(_mi(m6["eball"], _mats["glow_lime"], "EyeR"))
			b6.add_child(sl); b6.add_child(sr)
			root.add_child(b6)
			rec["body"] = b6; rec["stalk_l"] = sl; rec["stalk_r"] = sr

		"acid-pool-eel":
			var m7: Dictionary = _meshes["acid-pool-eel"]
			for si in 9:
				var seg_n := Node3D.new()
				var s_k := lerpf(1.05, 0.34, float(si) / 8.0)
				seg_n.scale = Vector3(s_k, s_k, 1.0)
				seg_n.add_child(_mi(m7["seg"], _mats["scale_lepido"], "Seg"))
				if si % 2 == 0:
					seg_n.add_child(_mi(m7["stripe"], _mats["glow_lime"], "WarningStripe"))
				root.add_child(seg_n)
				(rec["segs"] as Array).append(seg_n)

		"rift-sailwing":
			var m8: Dictionary = _meshes["rift-sailwing"]
			root.add_child(_mi(m8["body"], _mats["hide_skin"], "Body"))
			root.add_child(_mi(m8["glow"], _mats["glow_cyan"], "DorsalGlow"))
			var wl8 := Node3D.new()
			wl8.add_child(_mi(_meshes["sail_wing_l"], _mats["glass_membrane"], "WingL"))
			wl8.add_child(_mi(_meshes["sail_glow_l"], _mats["glow_cyan"], "VeinsL"))
			var wr8 := Node3D.new()
			wr8.add_child(_mi(_meshes["sail_wing_r"], _mats["glass_membrane"], "WingR"))
			wr8.add_child(_mi(_meshes["sail_glow_r"], _mats["glow_cyan"], "VeinsR"))
			root.add_child(wl8); root.add_child(wr8)
			rec["wing_l"] = wl8; rec["wing_r"] = wr8

		"lichen-cropper":
			var m9: Dictionary = _meshes["lichen-cropper"]
			var b9 := Node3D.new(); b9.position = Vector3(0.0, 0.60, 0.0)
			b9.add_child(_mi(m9["shell"], _mats["chitin_plate"], "Carapace"))
			b9.add_child(_mi(m9["moss"], _mats["fur_coat"], "LivingMoss"))
			var hd9 := Node3D.new(); hd9.position = Vector3(0.0, 0.10, 1.04)
			hd9.add_child(_mi(m9["head"], _mats["chitin_plate"], "BeakHead"))
			hd9.add_child(_mi(m9["eye"], _mats["glow_lime"], "Eyes"))
			b9.add_child(hd9)
			rec["head"] = hd9
			for li in 2:
				for sd in [-1.0, 1.0]:
					var piv9 := Node3D.new()
					piv9.position = Vector3(sd * 0.54, -0.02, 0.52 if li == 0 else -0.52)
					var lmi9 := _mi(m9["leg"], _mats["chitin_plate"], "Leg")
					if sd < 0.0:
						lmi9.scale.x = -1.0
					piv9.add_child(lmi9)
					b9.add_child(piv9)
					(rec["legs"] as Array).append(piv9)
			root.add_child(b9)
			rec["body"] = b9

		"rift-stalker":
			var m10: Dictionary = _meshes["rift-stalker"]
			var b10 := Node3D.new(); b10.position = Vector3(0.0, 1.56, 0.0)
			b10.add_child(_mi(m10["body"], _mats["chitin_plate"], "Body"))
			b10.add_child(_mi(m10["spot"], _mats["glow_cyan"], "BioSpots"))
			var hd10 := Node3D.new(); hd10.position = Vector3(0.0, 0.52, 1.06)
			hd10.add_child(_mi(m10["head"], _mats["chitin_plate"], "Cranium"))
			hd10.add_child(_mi(m10["jaw"], _mats["glow_cyan"], "JawLure"))
			b10.add_child(hd10)
			rec["head"] = hd10
			for li in 2:
				for sd in [-1.0, 1.0]:
					var piv10 := Node3D.new()
					piv10.position = Vector3(sd * 0.16, 0.0, 0.44 if li == 0 else -0.46)
					var lmi10 := _mi(m10["leg"], _mats["chitin_plate"], "Leg")
					if sd < 0.0:
						lmi10.scale.x = -1.0
					piv10.add_child(lmi10)
					b10.add_child(piv10)
					(rec["legs"] as Array).append(piv10)
			root.add_child(b10)
			rec["body"] = b10

	parent.add_child(root)
	return rec


# ==============================================================================
# 4. HABITAT-SEGREGATED STATION POPULATION & 60 FPS REAL-TIME ANIMATION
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


static func _is_clear_glade(sampler: RefCounted, wx: float, wz: float, min_r: float) -> bool:
	var crowns_v: Variant = sampler.get("existing_crowns")
	if not (crowns_v is PackedVector3Array):
		return true
	var crowns: PackedVector3Array = crowns_v
	for c: Vector3 in crowns:
		var cr := min_r + clampf(c.z * 0.25, 0.0, 2.5)
		var dx := wx - c.x
		var dz := wz - c.y
		if dx * dx + dz * dz < cr * cr:
			return false
	return true


func _find_dry_site(sampler: RefCounted, cx: float, cz: float, r_min: float, r_max: float,
		rng: RefCounted, max_slope := 0.24, clear_r := 0.0, min_gh := -1e5) -> Vector3:
	var bx: Vector4 = sampler.get("core_box")
	for try_i in 36:
		var a := float(rng.call("range_f", 0.0, TAU))
		var r := float(rng.call("range_f", r_min, r_max))
		var wx := clampf(cx + cos(a) * r, bx.x + 24.0, bx.z - 24.0)
		var wz := clampf(cz + sin(a) * r, bx.y + 24.0, bx.w - 24.0)
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		var sl := float(sampler.call("slope", wx, wz))
		if gh < min_gh:
			continue
		if clear_r > 0.0 and try_i < 26 and not _is_clear_glade(sampler, wx, wz, clear_r):
			continue
		if wh <= gh - 0.18 and sl <= max_slope:
			return Vector3(wx, gh, wz)
	var fx := clampf(cx, bx.x + 28.0, bx.z - 28.0)
	var fz := clampf(cz, bx.y + 28.0, bx.w - 28.0)
	return Vector3(fx, float(sampler.call("terrain_h", fx, fz)), fz)


func _register_animal(rec: Dictionary, home: Vector3, orbit_r: float, speed: float, agl := 0.0, trunk_r := 0.0, anchor_at_phase0 := false) -> void:
	var sp := str(rec["species"])
	rec["home"] = (home - Vector3(orbit_r, 0.0, 0.0)) if anchor_at_phase0 else home
	rec["orbit_r"] = orbit_r
	rec["speed"] = speed
	rec["agl"] = agl
	rec["trunk_r"] = trunk_r
	animals.append(rec)
	by_species[sp] = int(by_species.get(sp, 0)) + 1


func populate_station(station_id: String, parent: Node3D, sampler: RefCounted,
		flora_anchors: Array, shore_sites: Array, water_sites: Array) -> Dictionary:
	clear_fauna()
	if parent == null or sampler == null:
		return {}

	var rng := KRand.Stream.new(880100 + station_id.hash() % 9000)
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	if station_id in ["jungle", "floor"]:
		# ---- STEAMY ABYSSAL HYPERJUNGLE FLOOR GUILD (1.9–2.3 atm) ----
		# 1. Gapemaw apex ambushers prowling open glades (`i == 0`) & under giant Lace-Cap Pagodas (`i >= 1`)
		var n_gape := 4
		for i in n_gape:
			var hp := _find_dry_site(sampler, cx, cz, 24.0, 155.0, rng, 0.18, 14.5 if i == 0 else 0.0)
			if i > 0 and i < flora_anchors.size():
				var fa: Vector3 = flora_anchors[i]
				hp = Vector3(fa.x + 5.5, float(sampler.call("terrain_h", fa.x + 5.5, fa.z + 4.0)), fa.z + 4.0)
			var rec := _spawn_animal("gapemaw", parent, float(rng.call("range_f", 0.96, 1.18)), float(i) * 1.7)
			_register_animal(rec, hp, float(rng.call("range_f", 7.0, 13.0)), 0.62, 0.0, 0.0, i == 0)

		# 2. Spore-Drifter translucent filter-feeding flocks floating through sub-canopy spore clouds
		for i in 10:
			var sp_home := _find_dry_site(sampler, cx, cz, 18.0, 175.0, rng, 0.35, 15.0 if i == 0 else 0.0)
			var rec_sd := _spawn_animal("spore-drifter", parent, float(rng.call("range_f", 0.92, 1.20)), float(i) * 0.95)
			_register_animal(rec_sd, sp_home, float(rng.call("range_f", 14.0, 26.0)), 1.95, float(rng.call("range_f", 7.5, 14.5)), 0.0, i == 0)

		# 3. Gloam-Hanger dusk-violet lure-gliders swooping beneath Lace-Cap canopies
		for i in 6:
			var gh_home := _find_dry_site(sampler, cx, cz, 20.0, 160.0, rng, 0.30, 14.5 if i == 0 else 0.0)
			if i > 0 and (i + 2) < flora_anchors.size():
				gh_home = flora_anchors[i + 2]
			var rec_gh := _spawn_animal("gloam-hanger", parent, float(rng.call("range_f", 0.92, 1.14)), float(i) * 1.35)
			_register_animal(rec_gh, gh_home, float(rng.call("range_f", 9.0, 16.0)), 2.85, float(rng.call("range_f", 5.2, 9.5)), 0.0, i == 0)

		# 4. Lamp-Glider cyan-lamped stalk climbers spiraling up giant Lace-Cap & Frill trunks
		var n_lamp := mini(8, maxi(4, flora_anchors.size()))
		for i in n_lamp:
			var anc: Vector3 = (flora_anchors[i % flora_anchors.size()] as Vector3) if not flora_anchors.is_empty() else _find_dry_site(sampler, cx, cz, 18.0, 120.0, rng)
			var rec_lg := _spawn_animal("lamp-glider", parent, float(rng.call("range_f", 0.92, 1.15)), float(i) * 1.2)
			_register_animal(rec_lg, anc, 0.0, 0.85, float(rng.call("range_f", 2.2, 7.2)), 1.15)

		# 5. Slime-Grazer drifts along wet algal shores & luminous slime-film mats
		for i in 8:
			var sg_p: Vector3
			if i < shore_sites.size() and (i > 0 or _is_clear_glade(sampler, (shore_sites[i] as Vector3).x, (shore_sites[i] as Vector3).z, 11.0)):
				sg_p = shore_sites[i]
			else:
				sg_p = _find_dry_site(sampler, cx, cz, 16.0, 150.0, rng, 0.16, 12.0 if i == 0 else 0.0)
			var rec_sg := _spawn_animal("slime-grazer", parent, float(rng.call("range_f", 0.88, 1.22)), float(i) * 1.1)
			_register_animal(rec_sg, sg_p, float(rng.call("range_f", 3.5, 7.5)), 0.32, 0.0, 0.0, i == 0)

		# 6. Acid-Pool Eels in the yellow algal sea & jungle streams (or Hookstalkers on `floor`!)
		if not water_sites.is_empty():
			for i in mini(7, water_sites.size()):
				var wp: Vector3 = water_sites[i]
				var rec_eel := _spawn_animal("acid-pool-eel", parent, float(rng.call("range_f", 0.92, 1.25)), float(i) * 1.4)
				_register_animal(rec_eel, wp, float(rng.call("range_f", 3.5, 7.0)), 1.25, -0.04)
		if station_id == "floor":
			for i in 3:
				var hs_p := _find_dry_site(sampler, cx, cz, 35.0, 165.0, rng, 0.15)
				var rec_hs := _spawn_animal("hookstalker", parent, float(rng.call("range_f", 0.92, 1.08)), float(i) * 2.1)
				_register_animal(rec_hs, hs_p, float(rng.call("range_f", 16.0, 26.0)), 1.35)

	elif station_id == "savannah":
		# ---- ABYSSAL RIFT SAVANNA & LEE BENCH (1.94 atm) ----
		# Towering 5.6 m Hookstalkers striding across the dry west gold-violet pediment (`gh > 1.2 m`),
		# Gapemaws hunting kopjes, and distant Rift Sailwings riding thermals high overhead!
		for i in 6:
			var hs_s := _find_dry_site(sampler, cx - 80.0, cz - 10.0, 18.0, 125.0, rng, 0.16, 15.0 if i == 0 else 0.0, 1.4)
			var rec_h2 := _spawn_animal("hookstalker", parent, float(rng.call("range_f", 0.96, 1.14)), float(i) * 1.45)
			_register_animal(rec_h2, hs_s, float(rng.call("range_f", 14.0, 26.0)), 1.45, 0.0, 0.0, i == 0)
		for i in 3:
			var gm_s := _find_dry_site(sampler, cx - 70.0, cz, 30.0, 130.0, rng, 0.16, 0.0, 0.9)
			var rec_g2 := _spawn_animal("gapemaw", parent, float(rng.call("range_f", 0.88, 1.04)), float(i) * 1.9)
			_register_animal(rec_g2, gm_s, float(rng.call("range_f", 9.0, 15.0)), 0.65)
		for i in 4:
			var sw_s := _find_dry_site(sampler, cx - 65.0, cz, 35.0, 140.0, rng, 0.35, 0.0, 0.8)
			var rec_sw0 := _spawn_animal("rift-sailwing", parent, float(rng.call("range_f", 0.95, 1.12)), float(i) * 1.6)
			_register_animal(rec_sw0, sw_s, float(rng.call("range_f", 48.0, 78.0)), 7.5, float(rng.call("range_f", 34.0, 56.0)))

	else:
		# ---- TEMPERATE CLOUD-FOREST SKY-ISLAND & HORST PLATEAU (`highland`, `plateau`, 1.21–1.65 atm) ----
		# Strictly Sky-Island cool-air & escarpment fauna: `rift-sailwing`, `lichen-cropper` herds, `rift-stalker`!
		# 1. Rift Sailwing 10.4 m mega-soarers riding orographic cloud-cliff updrafts
		for i in 6:
			var sw_home := _find_dry_site(sampler, cx, cz, 30.0, 170.0, rng, 0.48)
			var rec_sw := _spawn_animal("rift-sailwing", parent, float(rng.call("range_f", 0.92, 1.15)), float(i) * 1.25)
			_register_animal(rec_sw, sw_home, float(rng.call("range_f", 34.0, 62.0)), 6.8, float(rng.call("range_f", 18.0, 34.0)))

		# 2. Lichen-Cropper moss-overgrown plated herds grazing cloud-moss & crest heath in bands
		for band_i in 3:
			var herd_ctr := _find_dry_site(sampler, cx, cz, 22.0, 155.0, rng, 0.22, 15.0 if band_i == 0 else 0.0)
			for m_i in 4:
				var is_lead := (band_i == 0 and m_i == 0)
				var off_x := 0.0 if is_lead else (float(m_i - 1) * 4.2 + float(rng.call("range_f", -1.4, 1.4)))
				var off_z := 0.0 if is_lead else (float(band_i - 1) * 3.6 + float(rng.call("range_f", -1.4, 1.4)))
				var px := clampf(herd_ctr.x + off_x, bx.x + 20.0, bx.z - 20.0)
				var pz := clampf(herd_ctr.z + off_z, bx.y + 20.0, bx.w - 20.0)
				var hp_lc := Vector3(px, float(sampler.call("terrain_h", px, pz)), pz)
				var rec_lc := _spawn_animal("lichen-cropper", parent, float(rng.call("range_f", 0.94, 1.16)), float(band_i * 4 + m_i) * 0.85)
				_register_animal(rec_lc, hp_lc, float(rng.call("range_f", 4.5, 8.5)), 0.46, 0.0, 0.0, is_lead)

		# 3. Rift Stalker bioluminescent-jaw crag predators prowling misty boulders & rim tors
		for i in 4:
			var rs_p := _find_dry_site(sampler, cx, cz, 32.0, 165.0, rng, 0.26, 14.5 if i == 0 else 0.0)
			var rec_rs := _spawn_animal("rift-stalker", parent, float(rng.call("range_f", 0.94, 1.12)), float(i) * 1.8)
			_register_animal(rec_rs, rs_p, float(rng.call("range_f", 11.0, 19.0)), 1.25, 0.0, 0.0, i == 0)

	# Pose frame 0 synchronously so species_anchors hold exact world positions & headings for close-up inspection/shots!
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

		if sp in ["rift-sailwing", "spore-drifter", "gloam-hanger"]:
			var om := spd / maxf(orb, 4.0)
			var ang := ph + t * om
			var fig8 := 0.28 * sin(ang * 2.0)
			var wx := home.x + cos(ang) * orb
			var wz := home.z + sin(ang) * orb * (0.82 + fig8)
			var vx := -sin(ang) * orb * om
			var vz := cos(ang) * orb * om * (0.82 + fig8)
			var gh := maxf(float(sampler.call("terrain_h", wx, wz)), float(sampler.call("water_h", wx, wz)))
			var agl_base := float(rec["agl"])
			var wy := gh + agl_base + sin(t * 0.9 + ph) * (1.8 if sp == "rift-sailwing" else 0.75)
			n.global_position = Vector3(wx, wy, wz)
			var yaw := atan2(vx, vz)
			var bank := clampf(-0.34 * cos(ang), -0.42, 0.42)
			n.rotation = Vector3(0.05 * sin(t * 1.3 + ph), yaw, bank)
			var flap_f := 0.85 if sp == "rift-sailwing" else (1.45 if sp == "spore-drifter" else 1.85)
			var flap_a := 0.14 if sp == "rift-sailwing" else 0.24
			var flap := sin(t * flap_f * TAU * 0.35 + ph * 2.1) * flap_a
			if rec["wing_l"] != null:
				(rec["wing_l"] as Node3D).rotation.z = flap
			if rec["wing_r"] != null:
				(rec["wing_r"] as Node3D).rotation.z = -flap
			if rec["lure"] != null:
				(rec["lure"] as Node3D).rotation.x = 0.18 * sin(t * 3.2 + ph)
				(rec["lure"] as Node3D).rotation.y = 0.24 * cos(t * 2.5 + ph)

		elif sp == "lamp-glider":
			var tr_r := maxf(0.65, float(rec["trunk_r"]))
			var climb_a := ph + t * 0.55
			var climb_h := float(rec["agl"]) + 1.8 * sin(t * 0.42 + ph)
			var wx_c := home.x + cos(climb_a) * tr_r
			var wz_c := home.z + sin(climb_a) * tr_r
			var gh_c := float(sampler.call("terrain_h", home.x, home.z))
			n.global_position = Vector3(wx_c, gh_c + maxf(1.2, climb_h), wz_c)
			# Cling vertically to the trunk facing upward along its spiral climb!
			var out_yaw := atan2(cos(climb_a), sin(climb_a))
			n.rotation = Vector3(-PI * 0.44, out_yaw + PI, 0.08 * sin(t * 3.5 + ph))

		elif sp == "acid-pool-eel":
			var om_e := spd / maxf(orb, 2.0)
			var ang_e := ph + t * om_e
			var wx_e := home.x + cos(ang_e) * orb
			var wz_e := home.z + sin(ang_e) * orb * 0.76
			var wh_e := float(sampler.call("water_h", wx_e, wz_e))
			var gh_e := float(sampler.call("terrain_h", wx_e, wz_e))
			var surf_y := wh_e if wh_e > gh_e - 0.1 else (gh_e + 0.08)
			n.global_position = Vector3(wx_e, surf_y + float(rec["agl"]), wz_e)
			n.rotation = Vector3(0.0, atan2(-sin(ang_e), cos(ang_e) * 0.76), 0.0)
			var segs: Array = rec["segs"]
			for si in segs.size():
				var sn := segs[si] as Node3D
				var u_s := float(si) / float(maxi(1, segs.size() - 1))
				sn.position = Vector3(sin(t * 4.6 - u_s * 4.8 + ph) * 0.18 * (0.35 + u_s), 0.0, lerpf(0.95, -0.95, u_s))
				sn.rotation.y = cos(t * 4.6 - u_s * 4.8 + ph) * 0.28

		else:
			# Grounded walkers & mat-grazers (`gapemaw`, `hookstalker`, `slime-grazer`, `lichen-cropper`, `rift-stalker`)
			var om_w := spd / maxf(orb, 2.5)
			var pause_wave := sin(t * 0.45 + ph * 1.7)
			var walk_gate := smoothstep(-0.25, 0.35, pause_wave) if sp in ["gapemaw", "lichen-cropper"] else 1.0
			var ang_w := ph + t * om_w * (0.35 + 0.65 * walk_gate)
			var wx_w := home.x + cos(ang_w) * orb
			var wz_w := home.z + sin(ang_w) * orb * 0.84
			var gh_w := float(sampler.call("terrain_h", wx_w, wz_w))
			var nrm_w: Vector3 = sampler.call("terrain_normal", wx_w, wz_w, 1.8)
			n.global_position = Vector3(wx_w, gh_w, wz_w)
			var yaw_w := atan2(-sin(ang_w) * orb, cos(ang_w) * orb * 0.84)
			n.rotation = Vector3(nrm_w.z * 0.28, yaw_w, -nrm_w.x * 0.28)

			var legs: Array = rec["legs"]
			var freq := 2.4 if sp in ["hookstalker", "rift-stalker"] else 1.8
			var amp := 0.30 if sp == "hookstalker" else 0.24
			for li in legs.size():
				var lpiv := legs[li] as Node3D
				var side_ph := 0.0 if (li % 2 == 0) else PI
				var pair_ph := float(int(li / 2)) * (TAU / 3.0)
				var cyc := sin(t * freq * TAU * 0.42 + ph + side_ph + pair_ph) * amp * (0.25 + 0.75 * walk_gate)
				lpiv.rotation.x = cyc

			if sp == "gapemaw" and rec["jaw"] != null:
				# Threatening ambush jaw gape (specimen ph==0 holds wide fanged display when prowling!)
				var gape := maxf(0.48 if ph < 0.05 else 0.0, smoothstep(0.15, -0.55, pause_wave) * 0.62) + 0.10 * (0.5 + 0.5 * sin(t * 1.9 + ph))
				(rec["jaw"] as Node3D).rotation.x = gape
			elif sp == "hookstalker" and rec["head"] != null:
				(rec["head"] as Node3D).rotation.y = 0.38 * sin(t * 1.1 + ph)
				(rec["head"] as Node3D).rotation.x = 0.12 * cos(t * 0.8 + ph)
			elif sp == "lichen-cropper" and rec["head"] != null:
				var graze := smoothstep(0.2, -0.4, pause_wave)
				(rec["head"] as Node3D).rotation.x = lerpf(0.05, 0.38, graze) + 0.06 * sin(t * 4.2 + ph) * graze
			elif sp == "rift-stalker" and rec["head"] != null:
				(rec["head"] as Node3D).rotation.y = 0.30 * sin(t * 1.4 + ph)
			elif sp == "slime-grazer":
				if rec["body"] != null:
					var s_wave := 0.06 * sin(t * 2.2 + ph)
					(rec["body"] as Node3D).scale = Vector3(1.0 - s_wave * 0.5, 1.0 + s_wave * 0.4, 1.0 + s_wave)
				if rec["stalk_l"] != null:
					(rec["stalk_l"] as Node3D).rotation = Vector3(0.16 * sin(t * 2.6 + ph), 0.18 * cos(t * 1.9 + ph), 0.0)
				if rec["stalk_r"] != null:
					(rec["stalk_r"] as Node3D).rotation = Vector3(0.16 * cos(t * 2.4 + ph), -0.18 * sin(t * 2.1 + ph), 0.0)

		if not species_anchors.has(sp):
			var fwd_v := n.global_transform.basis.z.normalized()
			species_anchors[sp] = {
				"pos": n.global_position,
				"fwd": fwd_v,
				"scale": float(rec["scale"]),
			}
