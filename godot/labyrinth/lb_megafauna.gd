extends RefCounted
## LABYRINTH PLEISTOCENE MEGAFAUNA & SAPIENT TWO-SNOUT SYSTEM (`godot/labyrinth/lb_megafauna.gd`).
## Implements 10 canonical oversized Pleistocene megafauna species + The Two-Snout (`biomes/labyrinth/PLAN.md` §4)
## with 1K PBR hide/wool/horn/ivory/osteoderm materials (strictly ZERO emission!), 60 FPS articulated locomotion &
## browsing/gesturing kinematics, and Inspector (`I`) `StaticBody3D` picking:
##
##   1. `great-aurochs`       (*Bos primigenius*, 3.5 m shoulder, 7.5 m bus-sized bull & russet cow/calf herds, 1.85 m lyre horns)
##   2. `two-snout`           (Invented 4.5 m sapient two-trunked mammoth with twin independent prehensile trunks, red/yellow
##                             ochre-painted flanks, and family funeral/melon-cache vignette per History Monk Lu-Tze's report!)
##   3. `giant-ground-sloth`  (*Megatherium*, 8.4 m rearing bipedal browser reaching into 4.35 m parkland tree browse lines)
##   4. `glyptodont`          (*Doedicurus*, 5.0 m long, 2.0 m domed rosette-osteoderm shell + swinging spiked tail-club mace)
##   5. `deinothere`          (*Deinotherium*, 4.6 m shoulder gallery-wood pachyderm with downward-curved chin tusks)
##   6. `giant-elk`           (*Megaloceros*, 2.8 m shoulder with 5.0 m wide palmate scoop-and-tine antlers on chaos floors)
##   7. `woolly-mammoth`      (*Mammuthus primigenius*, 4.5 m shoulder shaggy cold-west tusker with 3.9 m spiral ivory tusks)
##   8. `woolly-rhino`        (*Coelodonta antiquitatis*, 2.8 m shoulder double-horned shaggy grazer with 1.35 m nasal horn)
##   9. `sabre-tooth`         (*Smilodon populator*, 1.6 m shoulder, 700 kg ambush cat with 28 cm curved sabre canines)
##  10. `dire-wolf`           (*Aenocyon dirus*, 1.1 m shoulder robust cursorial pack hunters following graben corridors)

const KRand := preload("res://tests/rand/krand.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")

const SPECIES_INFO := {
	"great-aurochs": {
		"name": "Great Aurochs (Bos primigenius · 3.5 m shoulder)",
		"guild": "megafauna_grazer",
		"role": "herd_bovid",
		"radius": 3.8,
		"note": "Bus-sized 3.5 m-shoulder king of beasts revered by the Kimr; sooty-black old bull leading russet cows & calves.",
	},
	"two-snout": {
		"name": "The Two-Snout (Sapient Twin-Trunked Mammoth · 4.5 m)",
		"guild": "sapient_proboscidean",
		"role": "two_snout_family",
		"radius": 4.4,
		"note": "Uncannily intelligent 4.5 m mammoth with two prehensile trunks, ochre-smeared flanks, funeral bone heaps & fermented melon caches.",
	},
	"giant-ground-sloth": {
		"name": "Giant Ground Sloth (Megatherium · 8.4 m standing)",
		"guild": "tall_browser",
		"role": "bipedal_browser",
		"radius": 3.6,
		"note": "Rears 8.4 m high on hind legs and tail tripod to pull parkland boughs down with 1 m curved ivory claws.",
	},
	"glyptodont": {
		"name": "Giant Glyptodont (Doedicurus · 5.0 m domed carapace)",
		"guild": "armored_grazer",
		"role": "wet_floor_grazer",
		"radius": 2.7,
		"note": "5 m long, 2 m high rosette-osteoderm shell dome with a heavy spiked tail club; shells roof Kimr round kivas.",
	},
	"deinothere": {
		"name": "Gallery Deinothere (Deinotherium · 4.6 m shoulder)",
		"guild": "tall_browser",
		"role": "gallery_pachyderm",
		"radius": 4.0,
		"note": "High-shouldered gallery-woodland pachyderm with downward-curving symphyseal chin tusks stripping poplar & willow bark.",
	},
	"giant-elk": {
		"name": "Giant Elk (Megaloceros · 2.8 m shoulder, 5 m antlers)",
		"guild": "megafauna_grazer",
		"role": "chaos_floor_cervid",
		"radius": 3.0,
		"note": "2.8 m shoulder Pleistocene stag carrying 5 m wide palmate ivory-tipped antlers across the open chaos floors.",
	},
	"woolly-mammoth": {
		"name": "Woolly Mammoth (Mammuthus primigenius · 4.5 m)",
		"guild": "cold_megafauna",
		"role": "pit_chain_tusker",
		"radius": 4.2,
		"note": "4.5 m shoulder cold-west mammoth with high peaked dome, long rust-umber skirt wool, and 3.9 m spiral ivory tusks.",
	},
	"woolly-rhino": {
		"name": "Woolly Rhinoceros (Coelodonta · 2.8 m shoulder)",
		"guild": "cold_megafauna",
		"role": "pit_chain_grazer",
		"radius": 3.2,
		"note": "Shaggy 2.8 m cold-steppe grazer armed with a 1.35 m flattened keratin nasal horn and secondary frontal horn.",
	},
	"sabre-tooth": {
		"name": "Sabre-Tooth Cat (Smilodon populator · 1.6 m, 700 kg)",
		"guild": "apex_predator",
		"role": "talus_ambusher",
		"radius": 1.9,
		"note": "1.6 m shoulder ambush predator of the chaos-mesa talus & bone yards, armed with 28 cm curved maxillary canines.",
	},
	"dire-wolf": {
		"name": "Dire Wolf (Aenocyon dirus · 1.1 m shoulder)",
		"guild": "pack_predator",
		"role": "corridor_pack",
		"radius": 1.4,
		"note": "1.1 m shoulder bone-crushing cursorial pack hunter shadowing Aurochs and elk herds along the graben corridors.",
	},
}

var _ready := false
var _mats := {}
var _meshes := {}
var _clock := 0.0

var animals: Array = []
var vignettes: Array = []
var by_species := {}
var species_anchors := {}
var stats := {}


func ensure_prototypes(lib_dir: String, tex_fn: Callable) -> void:
	if _ready:
		return
	_ready = true
	_build_materials(lib_dir, tex_fn)
	_build_all_species_meshes()


func _make_pbr(lib_dir: String, tex_fn: Callable, folder: String, desat: float,
		n_scale: float, r_lift: float, silk: float, norm_ext := "jpg") -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = KratorBiome.BARK
	sm.set_shader_parameter("srgb_vcol", false)
	sm.set_shader_parameter("desat_gain", desat)
	sm.set_shader_parameter("silk_back_k", silk)
	sm.set_shader_parameter("dream_k", 0.08)
	sm.set_shader_parameter("wind_a", 0.0)
	var at: Texture2D = tex_fn.call(lib_dir + folder + "/albedo.jpg", "albedo")
	if at != null:
		sm.set_shader_parameter("albedo_tex", at)
		sm.set_shader_parameter("has_tex", true)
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
	return sm


func _build_materials(lib_dir: String, tex_fn: Callable) -> void:
	# Strictly ZERO emissive materials — pure physical 1K PBR fur, woolly coat, wrinkled pachyderm hide, ivory, horn & shell!
	_mats["shaggy_wool"] = _make_pbr(lib_dir, tex_fn, "bark.ragbark", 1.88, 1.32, 0.22, 0.14)
	_mats["short_coat"] = _make_pbr(lib_dir, tex_fn, "ground.lichen.crust", 1.85, 1.16, 0.18, 0.12)
	_mats["pachy_hide"] = _make_pbr(lib_dir, tex_fn, "rock.gneiss.banded", 1.82, 1.25, 0.20, 0.08)
	_mats["glypto_shell"] = _make_pbr(lib_dir, tex_fn, "stone.geyserite", 1.80, 1.35, 0.12, 0.10)
	_mats["ivory_horn"] = _make_pbr(lib_dir, tex_fn, "organic.tube.waxy", 1.92, 0.78, -0.04, 0.26)
	_mats["ochre_paint"] = _make_pbr(lib_dir, tex_fn, "ground.lichen.crust", 1.90, 1.05, 0.24, 0.08)

	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.08, 0.06, 0.05)
	eye_mat.roughness = 0.12
	eye_mat.metallic = 0.05
	eye_mat.emission_enabled = false
	_mats["dark_eye"] = eye_mat


static func _mi(mesh: ArrayMesh, mat: Material, nm := "Part") -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = nm
	n.mesh = mesh
	n.material_override = mat
	return n


# ==============================================================================
# 1. SCULPTED 3D PLEISTOCENE MEGAFAUNA MESHES (CANONICAL `PLAN.md` §4 SCALES!)
# ==============================================================================

func _build_all_species_meshes() -> void:
	# ------------------------------------------------------------------
	# 1. GREAT AUROCHS (`3.5 m` shoulder, `7.5 m` long — bull + russet cow variants!)
	# ------------------------------------------------------------------
	for is_bull_i in 2:
		var is_bull := (is_bull_i == 0)
		var tag := "bull" if is_bull else "cow"
		var c_top := Color(0.16, 0.14, 0.13) if is_bull else Color(0.50, 0.28, 0.16)
		var c_bot := Color(0.10, 0.09, 0.09) if is_bull else Color(0.32, 0.18, 0.11)
		var c_eel := Color(0.58, 0.48, 0.34) if is_bull else Color(0.68, 0.44, 0.26)

		var au_body := RfGeo._new_buf()
		# Massive 7 m barrel + towering 3.5 m muscular thoracic shoulder hump + deep brisket dewlap!
		RfGeo._add_ellipsoid(au_body, Vector3(0.0, 2.35, -0.15), Vector3(1.08, 1.05, 2.45), c_top, c_bot, 16, 11, 1.0, 0.0, 8, 0.03)
		RfGeo._add_ellipsoid(au_body, Vector3(0.0, 3.05, 1.25), Vector3(0.92, 0.72, 1.15), c_eel, c_top, 14, 9)
		# Hanging brisket dewlap fold under neck/chest
		RfGeo._add_ellipsoid(au_body, Vector3(0.0, 1.95, 2.05), Vector3(0.32, 0.62, 0.78), c_bot, c_bot, 10, 7)
		# Muscular neck bridge
		RfGeo._add_tube(au_body, [Vector3(0.0, 2.75, 1.85), Vector3(0.0, 2.85, 2.78)],
			[0.76, 0.54], [c_top, c_top], 10, 1.2, 1.0, 1.0, 1.0, 0.0)

		var au_head := RfGeo._new_buf()
		var au_horn := RfGeo._new_buf()
		var au_eye := RfGeo._new_buf()
		# Broad bovine skull & pale muzzle ring (`KIMR.md` Aurochs features!)
		RfGeo._add_tube(au_head, [Vector3(0.0, 0.15, 0.0), Vector3(0.0, -0.18, 0.62), Vector3(0.0, -0.46, 1.18)],
			[0.48, 0.36, 0.24], [c_top, c_top, Color(0.66, 0.58, 0.48)], 9, 1.0, 1.0, 1.0, 1.0, 0.0)
		for sd in [-1.0, 1.0]:
			RfGeo._add_ellipsoid(au_eye, Vector3(sd * 0.36, 0.08, 0.36), Vector3(0.055, 0.055, 0.065), Color.BLACK, Color.BLACK, 6, 5)
			RfGeo._add_ellipsoid(au_head, Vector3(sd * 0.48, 0.18, 0.05), Vector3(0.22, 0.10, 0.12), c_top, c_bot, 7, 5)
			# Sweeping 1.85 m pale ivory-buff lyre horns with charcoal-black tips curving out, forward, and up!
			var h_sp := 1.02 if is_bull else 0.78
			RfGeo._add_tube(au_horn, [
				Vector3(sd * 0.28, 0.28, 0.04),
				Vector3(sd * (0.86 * h_sp), 0.44, 0.18),
				Vector3(sd * (1.06 * h_sp), 0.72, 0.68),
				Vector3(sd * (0.82 * h_sp), 1.12, 1.06),
			], [0.145 * h_sp, 0.105 * h_sp, 0.065 * h_sp, 0.018],
				[Color(0.36, 0.28, 0.20), Color(0.84, 0.78, 0.62), Color(0.88, 0.82, 0.66), Color(0.12, 0.11, 0.10)],
				8, 1.0, 1.0, 1.0, 1.0, 0.0)

		var au_tail := RfGeo._new_buf()
		RfGeo._add_tube(au_tail, [Vector3.ZERO, Vector3(0.0, -0.75, -0.25), Vector3(0.0, -1.45, -0.18)],
			[0.10, 0.055, 0.12], [c_top, c_bot, Color(0.10, 0.09, 0.08)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)

		var au_leg := RfGeo._new_buf()
		RfGeo._add_tube(au_leg, [Vector3.ZERO, Vector3(0.0, -0.95, -0.06), Vector3(0.0, -1.92, 0.04), Vector3(0.0, -2.18, 0.08)],
			[0.34, 0.20, 0.13, 0.17], [c_top, c_bot, c_bot, Color(0.14, 0.13, 0.12)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)

		_meshes["aurochs_" + tag] = {
			"body": RfGeo._commit_mesh(au_body, false),
			"head": RfGeo._commit_mesh(au_head, false),
			"horn": RfGeo._commit_mesh(au_horn, false),
			"eye": RfGeo._commit_mesh(au_eye, false),
			"tail": RfGeo._commit_mesh(au_tail, false),
			"leg": RfGeo._commit_mesh(au_leg, false),
		}

	# ------------------------------------------------------------------
	# 2. THE SAPIENT TWO-SNOUT (`4.5 m` shoulder twin-trunked ochre-painted mammoth!)
	# ------------------------------------------------------------------
	var ts_body := RfGeo._new_buf()
	var ts_paint := RfGeo._new_buf()
	var ts_ivory := RfGeo._new_buf()
	var ts_eye := RfGeo._new_buf()
	var c_ts0 := Color(0.32, 0.24, 0.20)
	var c_ts1 := Color(0.20, 0.15, 0.13)
	# Massive 4.5 m-shoulder woolly body + broad sapient twin-lobed cranial dome!
	RfGeo._add_ellipsoid(ts_body, Vector3(0.0, 2.95, -0.25), Vector3(1.38, 1.42, 2.55), c_ts0, c_ts1, 18, 12, 1.0, 0.0, 12, 0.04)
	RfGeo._add_ellipsoid(ts_body, Vector3(0.0, 3.85, 1.15), Vector3(1.12, 0.88, 1.15), Color(0.38, 0.28, 0.22), c_ts0, 14, 9)
	# Broad domed cranium + wide double-nasal snout shelf at (0, 3.65, 2.45)
	RfGeo._add_ellipsoid(ts_body, Vector3(0.0, 3.92, 2.28), Vector3(0.88, 0.92, 0.86), Color(0.36, 0.26, 0.20), c_ts1, 14, 10)
	RfGeo._add_ellipsoid(ts_body, Vector3(0.0, 3.25, 2.82), Vector3(0.68, 0.44, 0.56), c_ts0, c_ts1, 12, 8)
	for sd_t in [-1.0, 1.0]:
		# Small watchful lateral eyes + woolly ears
		RfGeo._add_ellipsoid(ts_eye, Vector3(sd_t * 0.72, 3.82, 2.54), Vector3(0.065, 0.065, 0.075), Color.BLACK, Color.BLACK, 6, 5)
		RfGeo._add_ellipsoid(ts_body, Vector3(sd_t * 0.96, 3.78, 1.92), Vector3(0.14, 0.48, 0.36), c_ts0, c_ts1, 9, 6)
		# Outward-curving yellowed ivory tusks!
		RfGeo._add_tube(ts_ivory, [
			Vector3(sd_t * 0.46, 3.02, 2.86),
			Vector3(sd_t * 0.84, 2.38, 3.85),
			Vector3(sd_t * 1.04, 2.42, 4.82),
			Vector3(sd_t * 0.78, 3.05, 5.38),
		], [0.17, 0.13, 0.085, 0.022],
			[Color(0.76, 0.68, 0.52), Color(0.88, 0.82, 0.66), Color(0.92, 0.86, 0.72), Color(0.94, 0.90, 0.78)],
			8, 1.0, 1.0, 1.0, 1.0, 0.0)
		# Ceremonial smeared RED-OCHRE (#9c3b23) & YELLOW-OCHRE (#d0a03c) flank bands & brow marks (`PLAN.md` §4 Lu-Tze's report!)
		for bi in 3:
			var bz := -0.85 + float(bi) * 0.85
			var is_red := (bi % 2 == 0)
			var oc := Color(0.68, 0.22, 0.12) if is_red else Color(0.84, 0.62, 0.20)
			RfGeo._add_tube(ts_paint, [
				Vector3(sd_t * 1.33, 3.55, bz - 0.14),
				Vector3(sd_t * 1.40, 2.95, bz + 0.06),
				Vector3(sd_t * 1.31, 2.30, bz - 0.05),
			], [0.11, 0.14, 0.09], [oc, oc, oc * 0.85], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
	# Brow ochre chevron on the broad forehead
	RfGeo._add_tube(ts_paint, [Vector3(-0.44, 4.16, 2.94), Vector3(0.0, 3.96, 3.08), Vector3(0.44, 4.16, 2.94)],
		[0.085, 0.105, 0.085], [Color(0.72, 0.24, 0.13), Color(0.88, 0.66, 0.22), Color(0.72, 0.24, 0.13)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)

	# Twin prehensile trunks (left & right independent meshes pivoted at `(+-0.32, 3.16, 3.05)`!)
	for side_tr in 2:
		var sgn_tr := -1.0 if side_tr == 0 else 1.0
		var tr_b := RfGeo._new_buf()
		RfGeo._add_tube(tr_b, [
			Vector3.ZERO,
			Vector3(sgn_tr * 0.14, -0.78, 0.34),
			Vector3(sgn_tr * 0.22, -1.62, 0.52),
			Vector3(sgn_tr * 0.16, -2.26, 0.86),
			Vector3(sgn_tr * 0.06, -2.08, 1.18),
		], [0.27, 0.21, 0.15, 0.105, 0.075],
			[c_ts0, c_ts0, c_ts1, c_ts1, Color(0.38, 0.26, 0.22)], 9, 1.4, 0.8, 1.0, 1.0, 0.0)
		_meshes["twosnout_trunk_" + ("l" if side_tr == 0 else "r")] = RfGeo._commit_mesh(tr_b, false)

	var ts_leg := RfGeo._new_buf()
	RfGeo._add_ellipsoid(ts_leg, Vector3(0.0, 0.04, 0.0), Vector3(0.56, 0.52, 0.62), c_ts0, c_ts0, 10, 7)
	RfGeo._add_tube(ts_leg, [Vector3.ZERO, Vector3(0.0, -1.25, 0.02), Vector3(0.0, -2.55, 0.04)],
		[0.50, 0.42, 0.46], [c_ts0, c_ts1, Color(0.18, 0.15, 0.13)], 10, 1.2, 1.0, 1.0, 1.0, 0.0)

	_meshes["two-snout"] = {
		"body": RfGeo._commit_mesh(ts_body, false),
		"paint": RfGeo._commit_mesh(ts_paint, false),
		"ivory": RfGeo._commit_mesh(ts_ivory, false),
		"eye": RfGeo._commit_mesh(ts_eye, false),
		"leg": RfGeo._commit_mesh(ts_leg, false),
	}

	# ------------------------------------------------------------------
	# 3. GIANT GROUND SLOTH (*Megatherium*, `8.4 m` tall rearing bipedal browser!)
	# ------------------------------------------------------------------
	var gs_body := RfGeo._new_buf()
	var gs_claw := RfGeo._new_buf()
	var gs_eye := RfGeo._new_buf()
	var c_gs0 := Color(0.52, 0.40, 0.26)
	var c_gs1 := Color(0.34, 0.25, 0.17)
	# Massive pear-shaped pelvis & hind legs + thick tail forming a solid 3-point tripod on the ground!
	RfGeo._add_ellipsoid(gs_body, Vector3(0.0, 2.25, -0.35), Vector3(1.48, 1.65, 1.42), c_gs0, c_gs1, 16, 11, 1.0, 0.0, 10, 0.05)
	# Rearing upper torso rising to 6.8 m + narrow browser head reaching 7.9 m!
	RfGeo._add_tube(gs_body, [
		Vector3(0.0, 2.45, -0.20),
		Vector3(0.0, 4.45, 0.35),
		Vector3(0.0, 6.25, 0.88),
		Vector3(0.0, 7.35, 1.32),
		Vector3(0.0, 7.82, 1.88),
	], [1.32, 1.02, 0.72, 0.44, 0.26], [c_gs1, c_gs0, c_gs0, Color(0.58, 0.46, 0.32), c_gs1], 12, 1.6, 0.8, 1.0, 1.0, 0.0)
	# Tripod tail braced backward onto ground
	RfGeo._add_tube(gs_body, [Vector3(0.0, 1.65, -1.15), Vector3(0.0, 0.68, -2.35), Vector3(0.0, 0.14, -3.25)],
		[0.72, 0.46, 0.20], [c_gs0, c_gs1, c_gs1], 9, 1.2, 1.0, 1.0, 1.0, 0.0)
	for sd_g in [-1.0, 1.0]:
		# Pillar hind legs planted flat on their outer soles
		RfGeo._add_tube(gs_body, [Vector3(sd_g * 0.96, 2.10, -0.25), Vector3(sd_g * 1.12, 1.05, 0.05), Vector3(sd_g * 1.15, 0.05, 0.38)],
			[0.64, 0.52, 0.56], [c_gs0, c_gs1, c_gs1], 9, 1.2, 1.0, 1.0, 1.0, 0.0)
		RfGeo._add_ellipsoid(gs_eye, Vector3(sd_g * 0.28, 7.56, 1.56), Vector3(0.055, 0.055, 0.065), Color.BLACK, Color.BLACK, 6, 5)
		# Articulated 3.2 m forelimb + three 1.0 m curved ivory hook-claws!
		var arm_b := RfGeo._new_buf()
		var claw_b := RfGeo._new_buf()
		RfGeo._add_tube(arm_b, [Vector3.ZERO, Vector3(sd_g * 0.32, 0.55, 1.28), Vector3(sd_g * 0.18, 1.15, 2.38)],
			[0.42, 0.32, 0.24], [c_gs0, c_gs0, c_gs1], 8, 1.2, 1.0, 1.0, 1.0, 0.0)
		for ci in 3:
			var cx_off := float(ci - 1) * 0.11
			RfGeo._add_tube(claw_b, [
				Vector3(sd_g * 0.18 + cx_off, 1.15, 2.34),
				Vector3(sd_g * 0.14 + cx_off, 1.02, 2.92),
				Vector3(sd_g * 0.08 + cx_off, 0.54, 3.22),
			], [0.065, 0.045, 0.012], [Color(0.76, 0.70, 0.54), Color(0.88, 0.82, 0.68), Color(0.42, 0.36, 0.28)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
		_meshes["sloth_arm_" + ("l" if sd_g < 0.0 else "r")] = RfGeo._commit_mesh(arm_b, false)
		_meshes["sloth_claw_" + ("l" if sd_g < 0.0 else "r")] = RfGeo._commit_mesh(claw_b, false)

	_meshes["giant-ground-sloth"] = {
		"body": RfGeo._commit_mesh(gs_body, false),
		"claw": RfGeo._commit_mesh(gs_claw, false),
		"eye": RfGeo._commit_mesh(gs_eye, false),
	}

	# ------------------------------------------------------------------
	# 4. GLYPTODONT (*Doedicurus*, `5.0 m` long, `2.0 m` domed shell + spiked tail mace!)
	# ------------------------------------------------------------------
	var gl_shell := RfGeo._new_buf()
	var gl_body := RfGeo._new_buf()
	var gl_eye := RfGeo._new_buf()
	# 2.05 m high domed rosette-osteoderm carapace (`KIMR.md`: roofs Kimr round kivas!)
	RfGeo._add_ellipsoid(gl_shell, Vector3(0.0, 1.08, -0.05), Vector3(1.38, 1.06, 1.86),
		Color(0.68, 0.58, 0.42), Color(0.42, 0.34, 0.24), 18, 12, 1.0, 0.0, 14, 0.045)
	# Armored cephalic head shield + blunt grazing snout
	RfGeo._add_tube(gl_body, [Vector3(0.0, 0.76, 1.68), Vector3(0.0, 0.58, 2.38)],
		[0.44, 0.26], [Color(0.46, 0.38, 0.28), Color(0.34, 0.28, 0.22)], 9, 1.0, 1.0, 1.0, 1.0, 0.0)
	RfGeo._add_ellipsoid(gl_shell, Vector3(0.0, 0.86, 2.02), Vector3(0.36, 0.16, 0.38),
		Color(0.72, 0.62, 0.46), Color(0.50, 0.42, 0.30), 10, 6)
	for sd_gl in [-1.0, 1.0]:
		RfGeo._add_ellipsoid(gl_eye, Vector3(sd_gl * 0.30, 0.74, 2.12), Vector3(0.045, 0.045, 0.05), Color.BLACK, Color.BLACK, 6, 5)

	var gl_tail := RfGeo._new_buf()
	var gl_spikes := RfGeo._new_buf()
	RfGeo._add_tube(gl_tail, [Vector3.ZERO, Vector3(0.0, -0.08, -0.95), Vector3(0.0, -0.04, -1.78)],
		[0.36, 0.22, 0.16], [Color(0.58, 0.48, 0.34), Color(0.50, 0.42, 0.30), Color(0.44, 0.36, 0.26)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)
	RfGeo._add_ellipsoid(gl_tail, Vector3(0.0, -0.04, -1.94), Vector3(0.28, 0.24, 0.36),
		Color(0.64, 0.54, 0.38), Color(0.42, 0.34, 0.24), 10, 7)
	for sp_i in 6:
		var sa := float(sp_i) / 6.0 * TAU
		var sdir := Vector3(cos(sa), sin(sa) * 0.65, -0.25).normalized()
		RfGeo._add_tube(gl_spikes, [Vector3(0.0, -0.04, -1.94) + sdir * 0.20, Vector3(0.0, -0.04, -1.94) + sdir * 0.52],
			[0.065, 0.012], [Color(0.78, 0.72, 0.56), Color(0.92, 0.88, 0.74)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)

	var gl_leg := RfGeo._new_buf()
	RfGeo._add_tube(gl_leg, [Vector3.ZERO, Vector3(0.0, -0.78, 0.04)], [0.28, 0.24],
		[Color(0.40, 0.34, 0.26), Color(0.26, 0.22, 0.18)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)

	_meshes["glyptodont"] = {
		"shell": RfGeo._commit_mesh(gl_shell, false),
		"body": RfGeo._commit_mesh(gl_body, false),
		"eye": RfGeo._commit_mesh(gl_eye, false),
		"tail": RfGeo._commit_mesh(gl_tail, false),
		"spikes": RfGeo._commit_mesh(gl_spikes, false),
		"leg": RfGeo._commit_mesh(gl_leg, false),
	}

	# ------------------------------------------------------------------
	# 5. GALLERY DEINOTHERE (*Deinotherium*, `4.6 m` shoulder downward-tusked browser!)
	# ------------------------------------------------------------------
	var dn_body := RfGeo._new_buf()
	var dn_ivory := RfGeo._new_buf()
	var dn_eye := RfGeo._new_buf()
	var c_dn0 := Color(0.38, 0.36, 0.34)
	var c_dn1 := Color(0.24, 0.22, 0.21)
	RfGeo._add_ellipsoid(dn_body, Vector3(0.0, 3.10, -0.20), Vector3(1.28, 1.32, 2.48), c_dn0, c_dn1, 16, 11)
	RfGeo._add_ellipsoid(dn_body, Vector3(0.0, 3.72, 1.35), Vector3(1.02, 0.84, 1.05), c_dn0, c_dn1, 14, 9)
	# Flatter Deinothere skull + down-curved lower jaw symphysis!
	RfGeo._add_ellipsoid(dn_body, Vector3(0.0, 3.68, 2.48), Vector3(0.74, 0.62, 0.88), c_dn0, c_dn1, 12, 8)
	RfGeo._add_tube(dn_body, [Vector3(0.0, 3.30, 2.55), Vector3(0.0, 2.95, 3.08), Vector3(0.0, 2.55, 3.02)],
		[0.44, 0.34, 0.24], [c_dn0, c_dn1, c_dn1], 8, 1.0, 1.0, 1.0, 1.0, 0.0)
	for sd_dn in [-1.0, 1.0]:
		RfGeo._add_ellipsoid(dn_eye, Vector3(sd_dn * 0.62, 3.72, 2.66), Vector3(0.06, 0.06, 0.07), Color.BLACK, Color.BLACK, 6, 5)
		RfGeo._add_ellipsoid(dn_body, Vector3(sd_dn * 0.88, 3.66, 2.02), Vector3(0.12, 0.52, 0.42), c_dn0, c_dn1, 8, 6)
		# Signature downward-and-backward hooked chin tusks!
		RfGeo._add_tube(dn_ivory, [
			Vector3(sd_dn * 0.19, 2.62, 3.02),
			Vector3(sd_dn * 0.22, 1.88, 2.96),
			Vector3(sd_dn * 0.20, 1.42, 2.58),
		], [0.115, 0.082, 0.018], [Color(0.80, 0.74, 0.58), Color(0.90, 0.86, 0.72), Color(0.94, 0.90, 0.78)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)

	var dn_trunk := RfGeo._new_buf()
	RfGeo._add_tube(dn_trunk, [Vector3.ZERO, Vector3(0.0, -0.72, 0.48), Vector3(0.0, -1.48, 0.62)],
		[0.34, 0.24, 0.15], [c_dn0, c_dn1, c_dn1], 9, 1.2, 1.0, 1.0, 1.0, 0.0)
	var dn_leg := RfGeo._new_buf()
	RfGeo._add_tube(dn_leg, [Vector3.ZERO, Vector3(0.0, -1.35, 0.02), Vector3(0.0, -2.75, 0.04)],
		[0.46, 0.36, 0.40], [c_dn0, c_dn1, Color(0.18, 0.17, 0.16)], 9, 1.2, 1.0, 1.0, 1.0, 0.0)

	_meshes["deinothere"] = {
		"body": RfGeo._commit_mesh(dn_body, false),
		"ivory": RfGeo._commit_mesh(dn_ivory, false),
		"eye": RfGeo._commit_mesh(dn_eye, false),
		"trunk": RfGeo._commit_mesh(dn_trunk, false),
		"leg": RfGeo._commit_mesh(dn_leg, false),
	}

	# ------------------------------------------------------------------
	# 6. GIANT ELK (*Megaloceros*, `2.8 m` shoulder with `5.0 m` palmate antlers!)
	# ------------------------------------------------------------------
	var ge_body := RfGeo._new_buf()
	var c_ge0 := Color(0.56, 0.38, 0.22)
	var c_ge1 := Color(0.76, 0.64, 0.46)
	RfGeo._add_ellipsoid(ge_body, Vector3(0.0, 2.15, -0.10), Vector3(0.68, 0.74, 1.65), c_ge0, c_ge1, 14, 10)
	# Dark shoulder hump + upright stag neck with pale throat ruff
	RfGeo._add_ellipsoid(ge_body, Vector3(0.0, 2.72, 0.88), Vector3(0.52, 0.44, 0.68), Color(0.36, 0.24, 0.15), c_ge0, 12, 8)
	RfGeo._add_tube(ge_body, [Vector3(0.0, 2.48, 1.18), Vector3(0.0, 3.25, 1.68), Vector3(0.0, 3.82, 1.92)],
		[0.48, 0.36, 0.26], [c_ge0, c_ge1, c_ge0], 9, 1.2, 1.0, 1.0, 1.0, 0.0)

	var ge_head := RfGeo._new_buf()
	var ge_antler := RfGeo._new_buf()
	var ge_eye := RfGeo._new_buf()
	RfGeo._add_tube(ge_head, [Vector3.ZERO, Vector3(0.0, -0.12, 0.48), Vector3(0.0, -0.24, 0.88)],
		[0.26, 0.19, 0.12], [c_ge0, c_ge0, Color(0.28, 0.22, 0.18)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)
	for sd_e in [-1.0, 1.0]:
		RfGeo._add_ellipsoid(ge_eye, Vector3(sd_e * 0.20, 0.05, 0.30), Vector3(0.045, 0.045, 0.055), Color.BLACK, Color.BLACK, 6, 5)
		RfGeo._add_ellipsoid(ge_head, Vector3(sd_e * 0.32, 0.14, -0.04), Vector3(0.22, 0.08, 0.10), c_ge0, c_ge1, 7, 5)
		# Sweeping 2.5 m per-side (`5.0 m` total span!) palmate antler beams, flattened palm paddles & 6 ivory tines!
		var b_root := Vector3(sd_e * 0.14, 0.18, 0.04)
		var b_mid := Vector3(sd_e * 1.05, 0.58, -0.12)
		var b_palm := Vector3(sd_e * 1.92, 0.96, -0.18)
		RfGeo._add_tube(ge_antler, [b_root, b_mid, b_palm], [0.085, 0.075, 0.095],
			[Color(0.62, 0.52, 0.36), Color(0.78, 0.70, 0.52), Color(0.86, 0.78, 0.62)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
		# Broad flattened palmate scoop (`0.85 x 0.08 x 0.52 m`)
		RfGeo._add_ellipsoid(ge_antler, Vector3(sd_e * 1.86, 1.02, -0.14), Vector3(0.58, 0.07, 0.44),
			Color(0.86, 0.78, 0.62), Color(0.70, 0.60, 0.44), 12, 6)
		# Brow tine + 5 outer palmate crown tines reaching `+-2.52 m` (`5.04 m` total span!)
		RfGeo._add_tube(ge_antler, [b_root.lerp(b_mid, 0.32), Vector3(sd_e * 0.52, 0.44, 0.54)],
			[0.048, 0.012], [Color(0.76, 0.68, 0.50), Color(0.94, 0.90, 0.78)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
		for ti in 5:
			var tu := float(ti) / 4.0
			var tz := lerpf(0.32, -0.56, tu)
			var t_base := Vector3(sd_e * (1.55 + 0.55 * sin(tu * PI)), 1.02, tz)
			var t_tip := t_base + Vector3(sd_e * 0.44, 0.48 + 0.16 * sin(tu * PI), tz * 0.35)
			RfGeo._add_tube(ge_antler, [t_base, t_tip], [0.046, 0.012],
				[Color(0.84, 0.76, 0.60), Color(0.96, 0.92, 0.80)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)

	var ge_leg := RfGeo._new_buf()
	RfGeo._add_tube(ge_leg, [Vector3.ZERO, Vector3(0.0, -1.02, -0.05), Vector3(0.0, -2.02, 0.04)],
		[0.24, 0.13, 0.095], [c_ge0, c_ge1, Color(0.20, 0.16, 0.14)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)

	_meshes["giant-elk"] = {
		"body": RfGeo._commit_mesh(ge_body, false),
		"head": RfGeo._commit_mesh(ge_head, false),
		"antler": RfGeo._commit_mesh(ge_antler, false),
		"eye": RfGeo._commit_mesh(ge_eye, false),
		"leg": RfGeo._commit_mesh(ge_leg, false),
	}

	# ------------------------------------------------------------------
	# 7. WOOLLY MAMMOTH (*Mammuthus primigenius*, `4.5 m` shoulder cold-west tusker!)
	# ------------------------------------------------------------------
	var wm_body := RfGeo._new_buf()
	var wm_ivory := RfGeo._new_buf()
	var wm_eye := RfGeo._new_buf()
	var c_wm0 := Color(0.42, 0.24, 0.14)
	var c_wm1 := Color(0.24, 0.14, 0.09)
	# Sloping mammoth back + long shaggy winter skirt wool + high peaked cranial dome!
	RfGeo._add_ellipsoid(wm_body, Vector3(0.0, 2.75, -0.30), Vector3(1.42, 1.56, 2.48), c_wm0, c_wm1, 18, 12, 1.0, 0.0, 14, 0.055)
	RfGeo._add_ellipsoid(wm_body, Vector3(0.0, 3.92, 1.08), Vector3(1.16, 0.96, 1.12), Color(0.48, 0.28, 0.16), c_wm0, 14, 9)
	RfGeo._add_ellipsoid(wm_body, Vector3(0.0, 4.18, 2.22), Vector3(0.78, 1.04, 0.82), Color(0.46, 0.26, 0.15), c_wm1, 14, 10)
	for sd_m in [-1.0, 1.0]:
		RfGeo._add_ellipsoid(wm_eye, Vector3(sd_m * 0.66, 3.88, 2.52), Vector3(0.06, 0.06, 0.07), Color.BLACK, Color.BLACK, 6, 5)
		# Small cold-adapted woolly ears
		RfGeo._add_ellipsoid(wm_body, Vector3(sd_m * 0.86, 3.84, 1.96), Vector3(0.10, 0.32, 0.24), c_wm0, c_wm1, 8, 5)
		# Sweeping 3.9 m inward-spiraling mammoth tusks!
		RfGeo._add_tube(wm_ivory, [
			Vector3(sd_m * 0.38, 3.05, 2.68),
			Vector3(sd_m * 0.82, 2.18, 3.78),
			Vector3(sd_m * 0.92, 2.24, 4.92),
			Vector3(sd_m * 0.36, 3.18, 5.56),
		], [0.18, 0.14, 0.095, 0.022],
			[Color(0.76, 0.68, 0.52), Color(0.88, 0.82, 0.68), Color(0.92, 0.88, 0.74), Color(0.96, 0.92, 0.80)],
			9, 1.0, 1.0, 1.0, 1.0, 0.0)

	var wm_trunk := RfGeo._new_buf()
	RfGeo._add_tube(wm_trunk, [
		Vector3.ZERO,
		Vector3(0.0, -0.86, 0.36),
		Vector3(0.0, -1.78, 0.48),
		Vector3(0.0, -2.42, 0.76),
		Vector3(0.0, -2.24, 1.08),
	], [0.34, 0.26, 0.19, 0.13, 0.09], [c_wm0, c_wm0, c_wm1, c_wm1, c_wm1], 9, 1.4, 0.8, 1.0, 1.0, 0.0)

	var wm_leg := RfGeo._new_buf()
	RfGeo._add_ellipsoid(wm_leg, Vector3(0.0, 0.04, 0.0), Vector3(0.58, 0.54, 0.64), c_wm0, c_wm0, 10, 7)
	RfGeo._add_tube(wm_leg, [Vector3.ZERO, Vector3(0.0, -1.22, 0.02), Vector3(0.0, -2.48, 0.04)],
		[0.52, 0.46, 0.48], [c_wm0, c_wm1, Color(0.18, 0.13, 0.10)], 10, 1.2, 1.0, 1.0, 1.0, 0.0)

	_meshes["woolly-mammoth"] = {
		"body": RfGeo._commit_mesh(wm_body, false),
		"ivory": RfGeo._commit_mesh(wm_ivory, false),
		"eye": RfGeo._commit_mesh(wm_eye, false),
		"trunk": RfGeo._commit_mesh(wm_trunk, false),
		"leg": RfGeo._commit_mesh(wm_leg, false),
	}

	# ------------------------------------------------------------------
	# 8. WOOLLY RHINOCEROS (*Coelodonta*, `2.8 m` shoulder double-horned grazer!)
	# ------------------------------------------------------------------
	var wr_body := RfGeo._new_buf()
	var c_wr0 := Color(0.44, 0.30, 0.20)
	var c_wr1 := Color(0.26, 0.18, 0.13)
	RfGeo._add_ellipsoid(wr_body, Vector3(0.0, 1.78, -0.15), Vector3(1.12, 1.02, 2.15), c_wr0, c_wr1, 16, 11, 1.0, 0.0, 10, 0.05)
	RfGeo._add_ellipsoid(wr_body, Vector3(0.0, 2.38, 1.05), Vector3(0.92, 0.72, 1.02), Color(0.32, 0.22, 0.15), c_wr0, 14, 9)

	var wr_head := RfGeo._new_buf()
	var wr_horn := RfGeo._new_buf()
	var wr_eye := RfGeo._new_buf()
	RfGeo._add_tube(wr_head, [Vector3.ZERO, Vector3(0.0, -0.28, 0.68), Vector3(0.0, -0.58, 1.36)],
		[0.56, 0.44, 0.34], [c_wr0, c_wr0, c_wr1], 9, 1.0, 1.0, 1.0, 1.0, 0.0)
	# 1.35 m anterior nasal sword-horn + 0.55 m secondary frontal horn!
	RfGeo._add_tube(wr_horn, [Vector3(0.0, -0.38, 1.18), Vector3(0.0, 0.24, 1.82), Vector3(0.0, 0.96, 2.08)],
		[0.19, 0.12, 0.020], [Color(0.28, 0.24, 0.18), Color(0.56, 0.48, 0.36), Color(0.76, 0.68, 0.52)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)
	RfGeo._add_tube(wr_horn, [Vector3(0.0, -0.14, 0.64), Vector3(0.0, 0.38, 0.82)],
		[0.13, 0.022], [Color(0.28, 0.24, 0.18), Color(0.68, 0.60, 0.46)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
	for sd_r in [-1.0, 1.0]:
		RfGeo._add_ellipsoid(wr_eye, Vector3(sd_r * 0.38, -0.14, 0.58), Vector3(0.05, 0.05, 0.06), Color.BLACK, Color.BLACK, 6, 5)

	var wr_leg := RfGeo._new_buf()
	RfGeo._add_tube(wr_leg, [Vector3.ZERO, Vector3(0.0, -0.78, 0.02), Vector3(0.0, -1.52, 0.04)],
		[0.38, 0.30, 0.32], [c_wr0, c_wr1, Color(0.18, 0.14, 0.12)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)

	_meshes["woolly-rhino"] = {
		"body": RfGeo._commit_mesh(wr_body, false),
		"head": RfGeo._commit_mesh(wr_head, false),
		"horn": RfGeo._commit_mesh(wr_horn, false),
		"eye": RfGeo._commit_mesh(wr_eye, false),
		"leg": RfGeo._commit_mesh(wr_leg, false),
	}

	# ------------------------------------------------------------------
	# 9. SABRE-TOOTH CAT (*Smilodon populator*, `1.6 m` shoulder, 28 cm sabre canines!)
	# ------------------------------------------------------------------
	var sm_body := RfGeo._new_buf()
	var c_sm0 := Color(0.74, 0.56, 0.30)
	var c_sm1 := Color(0.52, 0.38, 0.22)
	RfGeo._add_ellipsoid(sm_body, Vector3(0.0, 1.24, -0.05), Vector3(0.46, 0.48, 1.18), c_sm0, Color(0.84, 0.76, 0.60), 14, 9)
	# Deep muscular forequarters + short bobbed Smilodon tail!
	RfGeo._add_ellipsoid(sm_body, Vector3(0.0, 1.38, 0.68), Vector3(0.50, 0.46, 0.58), c_sm0, c_sm1, 12, 8)
	RfGeo._add_tube(sm_body, [Vector3(0.0, 1.32, -1.15), Vector3(0.0, 1.18, -1.56)],
		[0.09, 0.045], [c_sm0, Color(0.24, 0.18, 0.12)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)

	var sm_head := RfGeo._new_buf()
	var sm_fang := RfGeo._new_buf()
	var sm_eye := RfGeo._new_buf()
	RfGeo._add_ellipsoid(sm_head, Vector3(0.0, 0.06, 0.18), Vector3(0.28, 0.24, 0.30), c_sm0, c_sm1, 10, 7)
	RfGeo._add_tube(sm_head, [Vector3(0.0, 0.02, 0.28), Vector3(0.0, -0.04, 0.58)],
		[0.20, 0.14], [c_sm0, Color(0.82, 0.74, 0.58)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)
	for sd_s in [-1.0, 1.0]:
		RfGeo._add_ellipsoid(sm_head, Vector3(sd_s * 0.20, 0.26, 0.06), Vector3(0.08, 0.10, 0.05), c_sm1, c_sm0, 6, 5)
		RfGeo._add_ellipsoid(sm_eye, Vector3(sd_s * 0.14, 0.09, 0.42), Vector3(0.036, 0.036, 0.042), Color.BLACK, Color.BLACK, 6, 5)
		# Gleaming 28 cm curved ivory maxillary sabre canines!
		RfGeo._add_tube(sm_fang, [
			Vector3(sd_s * 0.095, -0.04, 0.52),
			Vector3(sd_s * 0.090, -0.20, 0.54),
			Vector3(sd_s * 0.082, -0.34, 0.48),
		], [0.034, 0.024, 0.006], [Color(0.92, 0.88, 0.76), Color(0.96, 0.94, 0.84), Color(0.98, 0.96, 0.88)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)

	var sm_leg := RfGeo._new_buf()
	RfGeo._add_tube(sm_leg, [Vector3.ZERO, Vector3(0.0, -0.58, -0.04), Vector3(0.0, -1.16, 0.06)],
		[0.20, 0.14, 0.13], [c_sm0, c_sm1, Color(0.82, 0.74, 0.58)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)

	_meshes["sabre-tooth"] = {
		"body": RfGeo._commit_mesh(sm_body, false),
		"head": RfGeo._commit_mesh(sm_head, false),
		"fang": RfGeo._commit_mesh(sm_fang, false),
		"eye": RfGeo._commit_mesh(sm_eye, false),
		"leg": RfGeo._commit_mesh(sm_leg, false),
	}

	# ------------------------------------------------------------------
	# 10. DIRE WOLF (*Aenocyon dirus*, `1.1 m` shoulder robust pack hunter!)
	# ------------------------------------------------------------------
	var dw_body := RfGeo._new_buf()
	var c_dw0 := Color(0.42, 0.38, 0.34)
	var c_dw1 := Color(0.66, 0.60, 0.52)
	RfGeo._add_ellipsoid(dw_body, Vector3(0.0, 0.88, -0.05), Vector3(0.30, 0.32, 0.82), c_dw0, c_dw1, 12, 8)
	# Thick winter shoulder ruff + bushy tail
	RfGeo._add_ellipsoid(dw_body, Vector3(0.0, 0.98, 0.52), Vector3(0.34, 0.34, 0.38), Color(0.34, 0.30, 0.26), c_dw1, 10, 7)
	RfGeo._add_tube(dw_body, [Vector3(0.0, 0.90, -0.82), Vector3(0.0, 0.66, -1.36)],
		[0.10, 0.06], [c_dw0, Color(0.22, 0.20, 0.18)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)

	var dw_head := RfGeo._new_buf()
	var dw_eye := RfGeo._new_buf()
	RfGeo._add_tube(dw_head, [Vector3.ZERO, Vector3(0.0, -0.04, 0.28), Vector3(0.0, -0.08, 0.52)],
		[0.20, 0.14, 0.075], [c_dw0, c_dw1, Color(0.18, 0.16, 0.15)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)
	for sd_w in [-1.0, 1.0]:
		RfGeo._add_tube(dw_head, [Vector3(sd_w * 0.12, 0.14, 0.06), Vector3(sd_w * 0.15, 0.32, 0.08)],
			[0.065, 0.015], [c_dw0, Color(0.24, 0.20, 0.18)], 5, 1.0, 1.0, 1.0, 1.0, 0.0)
		RfGeo._add_ellipsoid(dw_eye, Vector3(sd_w * 0.10, 0.05, 0.26), Vector3(0.026, 0.026, 0.030), Color.BLACK, Color.BLACK, 6, 5)

	var dw_leg := RfGeo._new_buf()
	RfGeo._add_tube(dw_leg, [Vector3.ZERO, Vector3(0.0, -0.44, -0.03), Vector3(0.0, -0.84, 0.04)],
		[0.12, 0.075, 0.065], [c_dw0, c_dw1, Color(0.24, 0.22, 0.20)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)

	_meshes["dire-wolf"] = {
		"body": RfGeo._commit_mesh(dw_body, false),
		"head": RfGeo._commit_mesh(dw_head, false),
		"eye": RfGeo._commit_mesh(dw_eye, false),
		"leg": RfGeo._commit_mesh(dw_leg, false),
	}


# ==============================================================================
# 2. SCENE NODE INSTANTIATION + INSPECTOR (`I`) COLLIDER WIRING
# ==============================================================================

func _attach_quad_legs(root: Node3D, leg_mesh: ArrayMesh, mat: Material, y_hip: float, x_off: float, z_front: float, z_back: float) -> Array:
	var out := []
	for pair_z: float in [z_front, z_back]:
		for sd: float in [-1.0, 1.0]:
			var piv := Node3D.new()
			piv.position = Vector3(sd * x_off, y_hip, pair_z)
			piv.add_child(_mi(leg_mesh, mat, "Leg"))
			root.add_child(piv)
			out.append(piv)
	return out


func _spawn_animal(sp: String, parent: Node3D, sc: float, phase: float, variant_flag := 0) -> Dictionary:
	var root := Node3D.new()
	root.name = "LbFauna_" + sp
	root.scale = Vector3.ONE * sc
	var info: Dictionary = SPECIES_INFO[sp]
	var meta := {
		"id": "labyrinth_fauna/" + sp,
		"name": str(info["name"]),
		"label": str(info["name"]),
		"kit": "labyrinth_fauna",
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
	sph.radius = maxf(0.8, float(info["radius"]) * 0.62)
	cs.shape = sph
	cs.position = Vector3(0.0, sph.radius * 0.78, 0.0)
	sb.add_child(cs)
	root.add_child(sb)

	var rec := {
		"species": sp,
		"guild": str(info["guild"]),
		"node": root,
		"scale": sc,
		"phase": phase,
		"mode": "roam",
		"legs": [],
		"head": null,
		"tail": null,
		"trunk_l": null,
		"trunk_r": null,
		"arm_l": null,
		"arm_r": null,
	}

	match sp:
		"great-aurochs":
			var m_au: Dictionary = _meshes["aurochs_bull" if variant_flag == 1 else "aurochs_cow"]
			root.add_child(_mi(m_au["body"], _mats["short_coat"], "Body"))
			var hp := Node3D.new(); hp.position = Vector3(0.0, 2.78, 2.86)
			hp.add_child(_mi(m_au["head"], _mats["short_coat"], "Head"))
			hp.add_child(_mi(m_au["horn"], _mats["ivory_horn"], "LyreHorns"))
			hp.add_child(_mi(m_au["eye"], _mats["dark_eye"], "Eyes"))
			root.add_child(hp); rec["head"] = hp
			var tp := Node3D.new(); tp.position = Vector3(0.0, 2.68, -2.52)
			tp.add_child(_mi(m_au["tail"], _mats["short_coat"], "Tail"))
			root.add_child(tp); rec["tail"] = tp
			rec["legs"] = _attach_quad_legs(root, m_au["leg"], _mats["short_coat"], 2.18, 0.62, 1.48, -1.65)

		"two-snout":
			var m_ts: Dictionary = _meshes["two-snout"]
			root.add_child(_mi(m_ts["body"], _mats["shaggy_wool"], "Body"))
			root.add_child(_mi(m_ts["paint"], _mats["ochre_paint"], "OchreFlankMarkings"))
			root.add_child(_mi(m_ts["ivory"], _mats["ivory_horn"], "Tusks"))
			root.add_child(_mi(m_ts["eye"], _mats["dark_eye"], "Eyes"))
			var trl := Node3D.new(); trl.position = Vector3(-0.34, 3.16, 3.05)
			trl.add_child(_mi(_meshes["twosnout_trunk_l"], _mats["pachy_hide"], "LeftTrunk"))
			var trr := Node3D.new(); trr.position = Vector3(0.34, 3.16, 3.05)
			trr.add_child(_mi(_meshes["twosnout_trunk_r"], _mats["pachy_hide"], "RightTrunk"))
			root.add_child(trl); root.add_child(trr)
			rec["trunk_l"] = trl; rec["trunk_r"] = trr
			rec["legs"] = _attach_quad_legs(root, m_ts["leg"], _mats["shaggy_wool"], 2.55, 0.58, 1.36, -1.52)

		"giant-ground-sloth":
			var m_gs: Dictionary = _meshes["giant-ground-sloth"]
			root.add_child(_mi(m_gs["body"], _mats["shaggy_wool"], "Body"))
			root.add_child(_mi(m_gs["eye"], _mats["dark_eye"], "Eyes"))
			var al := Node3D.new(); al.position = Vector3(-0.76, 5.75, 0.78)
			al.add_child(_mi(_meshes["sloth_arm_l"], _mats["shaggy_wool"], "ForearmL"))
			al.add_child(_mi(_meshes["sloth_claw_l"], _mats["ivory_horn"], "ClawsL"))
			var ar := Node3D.new(); ar.position = Vector3(0.76, 5.75, 0.78)
			ar.add_child(_mi(_meshes["sloth_arm_r"], _mats["shaggy_wool"], "ForearmR"))
			ar.add_child(_mi(_meshes["sloth_claw_r"], _mats["ivory_horn"], "ClawsR"))
			root.add_child(al); root.add_child(ar)
			rec["arm_l"] = al; rec["arm_r"] = ar
			rec["mode"] = "stationary_browser"

		"glyptodont":
			var m_gl: Dictionary = _meshes["glyptodont"]
			root.add_child(_mi(m_gl["shell"], _mats["glypto_shell"], "OsteodermCarapace"))
			root.add_child(_mi(m_gl["body"], _mats["pachy_hide"], "Head"))
			root.add_child(_mi(m_gl["eye"], _mats["dark_eye"], "Eyes"))
			var gtp := Node3D.new(); gtp.position = Vector3(0.0, 0.68, -1.78)
			gtp.add_child(_mi(m_gl["tail"], _mats["glypto_shell"], "TailTube"))
			gtp.add_child(_mi(m_gl["spikes"], _mats["ivory_horn"], "TailClubSpikes"))
			root.add_child(gtp); rec["tail"] = gtp
			rec["legs"] = _attach_quad_legs(root, m_gl["leg"], _mats["pachy_hide"], 0.78, 0.78, 0.95, -0.95)

		"deinothere":
			var m_dn: Dictionary = _meshes["deinothere"]
			root.add_child(_mi(m_dn["body"], _mats["pachy_hide"], "Body"))
			root.add_child(_mi(m_dn["ivory"], _mats["ivory_horn"], "ChinTusks"))
			root.add_child(_mi(m_dn["eye"], _mats["dark_eye"], "Eyes"))
			var dtr := Node3D.new(); dtr.position = Vector3(0.0, 3.45, 3.12)
			dtr.add_child(_mi(m_dn["trunk"], _mats["pachy_hide"], "Trunk"))
			root.add_child(dtr); rec["trunk_l"] = dtr
			rec["legs"] = _attach_quad_legs(root, m_dn["leg"], _mats["pachy_hide"], 2.75, 0.74, 1.44, -1.58)

		"giant-elk":
			var m_ge: Dictionary = _meshes["giant-elk"]
			root.add_child(_mi(m_ge["body"], _mats["short_coat"], "Body"))
			var ehp := Node3D.new(); ehp.position = Vector3(0.0, 3.84, 1.96)
			ehp.add_child(_mi(m_ge["head"], _mats["short_coat"], "Head"))
			ehp.add_child(_mi(m_ge["antler"], _mats["ivory_horn"], "PalmateAntlers5m"))
			ehp.add_child(_mi(m_ge["eye"], _mats["dark_eye"], "Eyes"))
			root.add_child(ehp); rec["head"] = ehp
			rec["legs"] = _attach_quad_legs(root, m_ge["leg"], _mats["short_coat"], 2.02, 0.42, 1.08, -1.16)

		"woolly-mammoth":
			var m_wm: Dictionary = _meshes["woolly-mammoth"]
			root.add_child(_mi(m_wm["body"], _mats["shaggy_wool"], "Body"))
			root.add_child(_mi(m_wm["ivory"], _mats["ivory_horn"], "SpiralTusks"))
			root.add_child(_mi(m_wm["eye"], _mats["dark_eye"], "Eyes"))
			var wtr := Node3D.new(); wtr.position = Vector3(0.0, 3.38, 2.86)
			wtr.add_child(_mi(m_wm["trunk"], _mats["shaggy_wool"], "Trunk"))
			root.add_child(wtr); rec["trunk_l"] = wtr
			rec["legs"] = _attach_quad_legs(root, m_wm["leg"], _mats["shaggy_wool"], 2.48, 0.58, 1.34, -1.48)

		"woolly-rhino":
			var m_wr: Dictionary = _meshes["woolly-rhino"]
			root.add_child(_mi(m_wr["body"], _mats["shaggy_wool"], "Body"))
			var rhp := Node3D.new(); rhp.position = Vector3(0.0, 1.92, 1.88)
			rhp.add_child(_mi(m_wr["head"], _mats["shaggy_wool"], "Head"))
			rhp.add_child(_mi(m_wr["horn"], _mats["ivory_horn"], "NasalHorns"))
			rhp.add_child(_mi(m_wr["eye"], _mats["dark_eye"], "Eyes"))
			root.add_child(rhp); rec["head"] = rhp
			rec["legs"] = _attach_quad_legs(root, m_wr["leg"], _mats["shaggy_wool"], 1.52, 0.66, 1.24, -1.32)

		"sabre-tooth":
			var m_sm: Dictionary = _meshes["sabre-tooth"]
			root.add_child(_mi(m_sm["body"], _mats["short_coat"], "Body"))
			var shp := Node3D.new(); shp.position = Vector3(0.0, 1.56, 1.16)
			shp.add_child(_mi(m_sm["head"], _mats["short_coat"], "Head"))
			shp.add_child(_mi(m_sm["fang"], _mats["ivory_horn"], "SabreCanines"))
			shp.add_child(_mi(m_sm["eye"], _mats["dark_eye"], "Eyes"))
			root.add_child(shp); rec["head"] = shp
			rec["legs"] = _attach_quad_legs(root, m_sm["leg"], _mats["short_coat"], 1.16, 0.28, 0.72, -0.78)

		"dire-wolf":
			var m_dw: Dictionary = _meshes["dire-wolf"]
			root.add_child(_mi(m_dw["body"], _mats["shaggy_wool"], "Body"))
			var whp := Node3D.new(); whp.position = Vector3(0.0, 1.12, 0.82)
			whp.add_child(_mi(m_dw["head"], _mats["shaggy_wool"], "Head"))
			whp.add_child(_mi(m_dw["eye"], _mats["dark_eye"], "Eyes"))
			root.add_child(whp); rec["head"] = whp
			rec["legs"] = _attach_quad_legs(root, m_dw["leg"], _mats["shaggy_wool"], 0.84, 0.19, 0.52, -0.56)

	parent.add_child(root)
	return rec


# ==============================================================================
# 3. TWO-SNOUT SAPIENT FUNERAL BONE-HEAP & FERMENTED MELON-CACHE VIGNETTE!
# ==============================================================================

func _spawn_two_snout_ritual_vignette(parent: Node3D, sampler: RefCounted, ctr: Vector3, rng: RefCounted) -> void:
	var vroot := Node3D.new()
	vroot.name = "TwoSnoutBoneHeapAndMelonCache"
	vroot.position = ctr

	# 1. Ancestral Mammoth Bone & Tusk Funeral Heap + Rock Cleft (`PLAN.md` §4 Lu-Tze's report!)
	var B_bone := RfGeo._new_buf()
	var B_cleft := RfGeo._new_buf()
	var B_melon := RfGeo._new_buf()

	# Two cleft gneiss boulders sheltering the fermented melon cache on the SE side `(+2.2, 0, +1.0)`
	for bi in 2:
		var ba := float(bi) * 1.10 - 0.35
		var bp := Vector3(2.3 + cos(ba) * 1.45, 0.52, 1.15 + sin(ba) * 1.35)
		RfGeo._add_ellipsoid(B_cleft, bp, Vector3(1.45, 0.96, 1.22),
			Color(0.48, 0.44, 0.40), Color(0.28, 0.26, 0.24), 11, 7, 1.0, 0.0, 7, 0.11)

	# Cache of 8 giant golden & fermenting amber Wild Melons tucked neatly in the rock cleft!
	for mi in 8:
		var ma := float(mi) / 8.0 * TAU
		var mr := 0.42 + 0.08 * float(mi % 2)
		var mp := Vector3(2.15 + cos(ma) * 0.96, mr * 0.72, 1.15 + sin(ma) * 0.86)
		var is_ferm := (mi >= 4)
		RfGeo._add_ellipsoid(B_melon, mp, Vector3(mr * 1.14, mr * 0.82, mr),
			Color(0.64, 0.40, 0.15) if is_ferm else Color(0.96, 0.70, 0.20),
			Color(0.40, 0.24, 0.10) if is_ferm else Color(0.76, 0.48, 0.12), 14, 9, 1.0, 0.0, 10, 0.05)

	# Weathered ivory tusks, mammoth ribs & skull dome arranged carefully in an ancestral funeral heap at `(-0.85, 0, 0.95)`!
	var bh_off := Vector3(-0.85, 0.0, 0.95)
	RfGeo._add_ellipsoid(B_bone, bh_off + Vector3(0.0, 0.58, 0.0), Vector3(0.92, 0.74, 0.82),
		Color(0.88, 0.82, 0.70), Color(0.58, 0.52, 0.42), 12, 8, 1.0, 0.0, 6, 0.08)
	for ri in 7:
		var ra := float(ri) / 7.0 * TAU
		RfGeo._add_tube(B_bone, [
			bh_off + Vector3(cos(ra) * 0.48, 0.15, sin(ra) * 0.48),
			bh_off + Vector3(cos(ra) * 1.42, 0.88, sin(ra) * 1.42),
			bh_off + Vector3(cos(ra) * 1.95, 0.24, sin(ra) * 1.95),
		], [0.10, 0.08, 0.035], [Color(0.76, 0.70, 0.58), Color(0.90, 0.86, 0.74), Color(0.68, 0.62, 0.50)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
	for ti in 2:
		var sgn_i := -1.0 if ti == 0 else 1.0
		RfGeo._add_tube(B_bone, [
			bh_off + Vector3(sgn_i * 0.55, 0.25, 0.45),
			bh_off + Vector3(sgn_i * 1.75, 0.62, 1.65),
			bh_off + Vector3(sgn_i * 1.48, 1.52, 2.48),
		], [0.17, 0.125, 0.026], [Color(0.80, 0.74, 0.58), Color(0.92, 0.88, 0.76), Color(0.96, 0.92, 0.80)], 8, 1.0, 1.0, 1.0, 1.0, 0.0)

	vroot.add_child(_mi(RfGeo._commit_mesh(B_bone, false), _mats["ivory_horn"], "AncestralBoneHeap"))
	vroot.add_child(_mi(RfGeo._commit_mesh(B_cleft, false), _mats["pachy_hide"], "MelonCacheCleftRocks"))
	vroot.add_child(_mi(RfGeo._commit_mesh(B_melon, false), _mats["ochre_paint"], "FermentedMelonCache"))

	var sb := StaticBody3D.new()
	sb.name = "InspectPick"
	sb.collision_layer = 1
	sb.collision_mask = 0
	var vmeta := {
		"id": "labyrinth_sign/two_snout_bone_heap_and_melon_cache",
		"name": "Two-Snout Funeral Bone Heap & Fermented Melon Cache",
		"label": "Two-Snout Funeral Bone Heap & Fermented Melon Cache (Lu-Tze's Account)",
		"kit": "labyrinth_sign",
		"role": "landmark:two_snout_ritual",
	}
	vroot.set_meta("krator", vmeta)
	sb.set_meta("krator", vmeta)
	var cs := CollisionShape3D.new()
	var sph := SphereShape3D.new(); sph.radius = 3.2; cs.shape = sph; cs.position = Vector3(0.0, 1.2, 0.0)
	sb.add_child(cs); vroot.add_child(sb)
	parent.add_child(vroot)
	vignettes.append(vroot)

	# 2. Family of 3 Two-Snouts (Matriarch, Bull, Juvenile) gathered in a North-facing semicircle (`z < 0`, facing South `+Z`
	#    across the bone heap & fermented melon cache!), twin trunks gesturing gently!
	var fam_angles := [-2.38, -1.52, -0.68]
	var fam_scales := [1.02, 0.94, 0.66]
	var fam_radii := [7.6, 8.2, 6.8]
	for fi in 3:
		var fa := float(fam_angles[fi])
		var fr := float(fam_radii[fi])
		var fx := ctr.x + cos(fa) * fr
		var fz := ctr.z + sin(fa) * fr
		var fy := float(sampler.call("terrain_h", fx, fz))
		var rec := _spawn_animal("two-snout", parent, float(fam_scales[fi]), float(fi) * 1.7 + float(rng.call("range_f", 0.0, 1.0)))
		rec["mode"] = "vigil"
		rec["home"] = Vector3(fx, fy, fz)
		rec["look_target"] = ctr + Vector3(0.4, 0.0, 1.4)
		rec["orbit_r"] = 0.0
		rec["speed"] = 0.0
		animals.append(rec)
		by_species["two-snout"] = int(by_species.get("two-snout", 0)) + 1


# ==============================================================================
# 4. STATION ECOLOGICAL PLACEMENT & 60 FPS ARTICULATED KINEMATICS
# ==============================================================================

func clear_fauna() -> void:
	for rec_v: Variant in animals:
		var rec: Dictionary = rec_v
		var n: Node3D = rec.get("node")
		if n != null and is_instance_valid(n):
			if n.get_parent() != null:
				n.get_parent().remove_child(n)
			n.queue_free()
	for vn_v: Variant in vignettes:
		var vn: Node3D = vn_v
		if vn != null and is_instance_valid(vn):
			if vn.get_parent() != null:
				vn.get_parent().remove_child(vn)
			vn.queue_free()
	animals.clear()
	vignettes.clear()
	by_species.clear()
	species_anchors.clear()
	stats.clear()


func _find_dry_site(sampler: RefCounted, cx: float, cz: float, r_min: float, r_max: float,
		rng: RefCounted, max_slope := 0.22, keep_out_ctr := Vector2(1e9, 1e9), keep_out_r := 0.0) -> Vector3:
	var bx: Vector4 = sampler.get("core_box")
	for _try_i in 48:
		var a := float(rng.call("range_f", 0.0, TAU))
		var r := float(rng.call("range_f", r_min, r_max))
		var wx := clampf(cx + cos(a) * r, bx.x + 28.0, bx.z - 28.0)
		var wz := clampf(cz + sin(a) * r, bx.y + 28.0, bx.w - 28.0)
		if keep_out_r > 0.0 and Vector2(wx - keep_out_ctr.x, wz - keep_out_ctr.y).length() < keep_out_r:
			continue
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		var sl := float(sampler.call("slope", wx, wz))
		if wh <= gh - 0.35 and sl <= max_slope:
			return Vector3(wx, gh, wz)
	var fx := clampf(cx + r_min, bx.x + 28.0, bx.z - 28.0)
	var fz := clampf(cz + r_min, bx.y + 28.0, bx.w - 28.0)
	return Vector3(fx, float(sampler.call("terrain_h", fx, fz)), fz)


func _register_roamer(rec: Dictionary, home: Vector3, orbit_r: float, speed: float, anchor_phase0 := false) -> void:
	var sp := str(rec["species"])
	rec["home"] = (home - Vector3(orbit_r, 0.0, 0.0)) if anchor_phase0 else home
	rec["orbit_r"] = orbit_r
	rec["speed"] = speed
	animals.append(rec)
	by_species[sp] = int(by_species.get(sp, 0)) + 1


func populate_station(station_id: String, parent: Node3D, sampler: RefCounted) -> Dictionary:
	clear_fauna()
	if parent == null or sampler == null:
		return {}

	var rng := KRand.Stream.new(730200 + station_id.hash() % 9000)
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	match station_id:
		"gate":
			# Keep herds off the 900x650 m Reflecting Pond & Hall of Heroes `(0, 0, r ~ 470)` -> graze the SW/SE/W parkland banks!
			var pond_keep := Vector2(0.0, 0.0)
			# 1. Great Aurochs herd (1 old black bull + 5 russet cows/calves) on the SW parkland bank near the Funeral Road!
			var herd_c := Vector3(-315.0, float(sampler.call("terrain_h", -315.0, 355.0)), 355.0)
			if float(sampler.call("water_h", herd_c.x, herd_c.z)) > herd_c.y - 0.3:
				herd_c = _find_dry_site(sampler, -280.0, 360.0, 20.0, 120.0, rng, 0.20, pond_keep, 340.0)
			for i in 6:
				var is_bull := (i == 0)
				var sc_a := 1.02 if is_bull else (0.58 if i == 5 else float(rng.call("range_f", 0.82, 0.92)))
				var off_a := Vector3(cos(float(i) * 1.1) * (0.0 if i == 0 else 11.5), 0.0, sin(float(i) * 1.1) * (0.0 if i == 0 else 9.5))
				var rec_a := _spawn_animal("great-aurochs", parent, sc_a, float(i) * 0.9, 1 if is_bull else 0)
				_register_roamer(rec_a, herd_c + off_a, 9.0 if is_bull else 12.0, 0.68, i == 0)

			# 2. Sapient Two-Snout ochre-painted family vignette (bone heap + fermented melon cache!) on the west Gowd Warra meadow!
			var ts_site := _find_dry_site(sampler, -440.0, 240.0, 18.0, 95.0, rng, 0.18, pond_keep, 360.0)
			_spawn_two_snout_ritual_vignette(parent, sampler, ts_site, rng)

			# 3. Bipedal 8.4 m Giant Ground Sloths rearing into parkland tree browse lines + Glyptodonts + Deinothere + Giant Elk + Dire Wolves!
			for i in 3:
				var gs_p := _find_dry_site(sampler, -260.0, 340.0, 35.0, 185.0, rng, 0.18, pond_keep, 345.0)
				var rec_gs := _spawn_animal("giant-ground-sloth", parent, float(rng.call("range_f", 0.94, 1.06)), float(i) * 1.6)
				_register_roamer(rec_gs, gs_p, 0.0, 0.0, true)
			for i in 3:
				var gl_p := _find_dry_site(sampler, -220.0, 360.0, 24.0, 165.0, rng, 0.18, pond_keep, 335.0)
				var rec_gl := _spawn_animal("glyptodont", parent, float(rng.call("range_f", 0.94, 1.08)), float(i) * 1.4)
				_register_roamer(rec_gl, gl_p, 7.5, 0.45, i == 0)
			for i in 2:
				var dn_p := _find_dry_site(sampler, -460.0, 140.0, 22.0, 110.0, rng, 0.20, pond_keep, 360.0)
				var rec_dn := _spawn_animal("deinothere", parent, float(rng.call("range_f", 0.95, 1.05)), float(i) * 1.9)
				_register_roamer(rec_dn, dn_p, 11.0, 0.58, i == 0)
			for i in 3:
				var ge_p := _find_dry_site(sampler, 290.0, 340.0, 22.0, 140.0, rng, 0.20, pond_keep, 345.0)
				var rec_ge := _spawn_animal("giant-elk", parent, float(rng.call("range_f", 0.94, 1.08)), float(i) * 1.2)
				_register_roamer(rec_ge, ge_p, 14.0, 0.95, i == 0)
			var pack_g := _find_dry_site(sampler, 360.0, 260.0, 20.0, 120.0, rng, 0.22, pond_keep, 355.0)
			for i in 4:
				var rec_dw := _spawn_animal("dire-wolf", parent, float(rng.call("range_f", 0.94, 1.08)), float(i) * 0.45)
				_register_roamer(rec_dw, pack_g + Vector3(float(i) * 2.8, 0.0, float(i % 2) * 2.4), 18.0, 1.65, i == 0)

		"paddocks":
			# Heart of the Maze (`PLAN.md` §8): Great Aurochs herd in tall steppe, rearing Ground Sloths in gallery trees,
			# Deinotheres & Glyptodonts by the Beck, Two-Snout family vignette, and stalking Sabre-Tooth!
			var herd_p := _find_dry_site(sampler, cx + 25.0, cz - 15.0, 18.0, 85.0, rng, 0.18)
			for i in 7:
				var is_b := (i == 0)
				var sc_b := 1.04 if is_b else (0.56 if i == 6 else float(rng.call("range_f", 0.82, 0.94)))
				var off_b := Vector3(cos(float(i) * 1.05) * (0.0 if i == 0 else 12.0), 0.0, sin(float(i) * 1.05) * (0.0 if i == 0 else 9.5))
				var rec_ab := _spawn_animal("great-aurochs", parent, sc_b, float(i) * 0.85, 1 if is_b else 0)
				_register_roamer(rec_ab, herd_p + off_b, 10.0, 0.70, i == 0)

			var ts_p := _find_dry_site(sampler, cx + 95.0, cz - 85.0, 20.0, 85.0, rng, 0.18)
			_spawn_two_snout_ritual_vignette(parent, sampler, ts_p, rng)

			for i in 4:
				var sl_p := (herd_p + Vector3(10.5, 0.0, -11.5)) if i == 0 else _find_dry_site(sampler, cx, cz, 32.0, 175.0, rng, 0.18)
				sl_p.y = float(sampler.call("terrain_h", sl_p.x, sl_p.z))
				var rec_sl := _spawn_animal("giant-ground-sloth", parent, float(rng.call("range_f", 0.94, 1.08)), float(i) * 1.5)
				_register_roamer(rec_sl, sl_p, 0.0, 0.0, true)
			for i in 4:
				var gp_p := _find_dry_site(sampler, cx - 25.0, cz + 35.0, 20.0, 145.0, rng, 0.18)
				var rec_gp := _spawn_animal("glyptodont", parent, float(rng.call("range_f", 0.94, 1.10)), float(i) * 1.3)
				_register_roamer(rec_gp, gp_p, 8.0, 0.46, i == 0)
			for i in 3:
				var dp_p := _find_dry_site(sampler, cx + 40.0, cz - 30.0, 28.0, 155.0, rng, 0.20)
				var rec_dp := _spawn_animal("deinothere", parent, float(rng.call("range_f", 0.94, 1.06)), float(i) * 1.7)
				_register_roamer(rec_dp, dp_p, 12.0, 0.62, i == 0)
			for i in 2:
				var sp_p := _find_dry_site(sampler, cx + 125.0, cz - 115.0, 18.0, 80.0, rng, 0.26)
				var rec_sp := _spawn_animal("sabre-tooth", parent, float(rng.call("range_f", 0.96, 1.08)), float(i) * 2.1)
				_register_roamer(rec_sp, sp_p, 11.0, 1.15, i == 0)

		"mesas":
			# Keep megafauna outside Knob 7 & the Kimr Pueblo yard `(-700, 250, r = 74 m)` — they circle the pueblo below its ladders!
			var pueblo_keep := Vector2(-685.0, 250.0)
			# 1. Giant Elk (*Megaloceros*, 5 m antlers!) herd on the open BSk chaos floor in front of the pueblo!
			for i in 5:
				var el_p := Vector3(-684.0 + float(i) * 14.0, 0.0, 298.0 + float(i) * 4.0) if i < 2 else _find_dry_site(sampler, -575.0, 285.0, 18.0, 115.0, rng, 0.18, pueblo_keep, 76.0)
				el_p.y = float(sampler.call("terrain_h", el_p.x, el_p.z))
				var rec_el := _spawn_animal("giant-elk", parent, float(rng.call("range_f", 0.94, 1.08)), float(i) * 1.15)
				_register_roamer(rec_el, el_p, 6.0 if i < 2 else 14.0, 0.96, i == 0)
			# 2. Great Aurochs bull + 3 cows passing the chaos floor!
			var au_m := _find_dry_site(sampler, -555.0, 185.0, 16.0, 95.0, rng, 0.18, pueblo_keep, 82.0)
			for i in 4:
				var rec_am := _spawn_animal("great-aurochs", parent, 1.02 if i == 0 else 0.86, float(i) * 1.0, 1 if i == 0 else 0)
				_register_roamer(rec_am, au_m + Vector3(float(i) * 8.5, 0.0, float(i % 2) * 7.0), 11.0, 0.72, i == 0)
			# 3. Sabre-Tooth (*Smilodon*) ambush pair prowling the talus bone-yard + Woolly Rhinos + Dire Wolf pack!
			for i in 3:
				var sm_p := _find_dry_site(sampler, -795.0, 140.0, 18.0, 95.0, rng, 0.28, pueblo_keep, 78.0)
				var rec_sm := _spawn_animal("sabre-tooth", parent, float(rng.call("range_f", 0.96, 1.10)), float(i) * 1.65)
				_register_roamer(rec_sm, sm_p, 10.5, 1.18, i == 0)
			for i in 2:
				var rh_m := _find_dry_site(sampler, -560.0, 390.0, 18.0, 95.0, rng, 0.20, pueblo_keep, 80.0)
				var rec_rm := _spawn_animal("woolly-rhino", parent, float(rng.call("range_f", 0.95, 1.06)), float(i) * 1.8)
				_register_roamer(rec_rm, rh_m, 9.5, 0.62, i == 0)
			var pack_m := _find_dry_site(sampler, -810.0, 370.0, 18.0, 90.0, rng, 0.22, pueblo_keep, 80.0)
			for i in 4:
				var rec_wm := _spawn_animal("dire-wolf", parent, float(rng.call("range_f", 0.95, 1.08)), float(i) * 0.5)
				_register_roamer(rec_wm, pack_m + Vector3(float(i) * 2.6, 0.0, float(i % 2) * 2.2), 16.0, 1.68, i == 0)

		"pits":
			# Cold West (`PLAN.md` §4 & §8, Dfc +1 °C): Woolly Mammoths, Woolly Rhinos, Giant Elk & Dire Wolves on the stepped pit rims (clear of the 215 m-radius Pit Tarn `(-1700, -1050)`!)
			var tarn_keep := Vector2(-1700.0, -1050.0)
			for i in 5:
				var mm_p := Vector3(-1566.0, float(sampler.call("terrain_h", -1566.0, -854.0)), -854.0) if i == 0 else _find_dry_site(sampler, cx, cz, 95.0, 240.0, rng, 0.20, tarn_keep, 224.0)
				var sc_m := 0.62 if i == 4 else float(rng.call("range_f", 0.92, 1.06))
				var rec_mm := _spawn_animal("woolly-mammoth", parent, sc_m, float(i) * 1.25)
				_register_roamer(rec_mm, mm_p, 6.5 if i == 0 else 10.5, 0.58, i == 0)
			for i in 4:
				var wr_p := Vector3(-1528.0, float(sampler.call("terrain_h", -1528.0, -876.0)), -876.0) if i == 0 else _find_dry_site(sampler, cx, cz, 95.0, 240.0, rng, 0.20, tarn_keep, 224.0)
				var rec_wr := _spawn_animal("woolly-rhino", parent, float(rng.call("range_f", 0.94, 1.08)), float(i) * 1.45)
				_register_roamer(rec_wr, wr_p, 6.0 if i == 0 else 9.0, 0.60, i == 0)
			for i in 3:
				var ep_p := _find_dry_site(sampler, cx, cz, 95.0, 240.0, rng, 0.20, tarn_keep, 224.0)
				var rec_ep := _spawn_animal("giant-elk", parent, float(rng.call("range_f", 0.94, 1.05)), float(i) * 1.35)
				_register_roamer(rec_ep, ep_p, 12.0, 0.88, i == 0)
			var pack_p := _find_dry_site(sampler, cx + 115.0, cz + 115.0, 20.0, 110.0, rng, 0.22, tarn_keep, 224.0)
			for i in 4:
				var rec_wp := _spawn_animal("dire-wolf", parent, float(rng.call("range_f", 0.95, 1.08)), float(i) * 0.45)
				_register_roamer(rec_wp, pack_p + Vector3(float(i) * 2.5, 0.0, float(i % 2) * 2.2), 15.0, 1.60, i == 0)

	# Pose frame 0 synchronously for camera close-up anchors & headless test verification!
	step(0.016, sampler, Vector3(cx, 0.0, cz))

	stats = {
		"total": animals.size(),
		"species_count": by_species.size(),
		"by_species": by_species.duplicate(),
		"vignettes": vignettes.size(),
	}
	return stats


func step(dt: float, sampler: RefCounted, _cam_pos: Vector3) -> void:
	if sampler == null or animals.is_empty():
		return
	_clock += dt
	species_anchors.clear()
	var t := _clock

	for rec_v: Variant in animals:
		var rec: Dictionary = rec_v
		var n: Node3D = rec["node"]
		if n == null or not is_instance_valid(n):
			continue
		var sp := str(rec["species"])
		var ph := float(rec["phase"])
		var home: Vector3 = rec["home"]
		var mode := str(rec.get("mode", "roam"))

		if mode == "vigil":
			# Sapient Two-Snout family standing round the ancestral bone heap & melon cache, shifting weight & gesturing with twin trunks!
			var gh_v := float(sampler.call("terrain_h", home.x, home.z))
			n.global_position = Vector3(home.x, gh_v, home.z)
			var lt: Vector3 = rec.get("look_target", home + Vector3.FORWARD)
			var yaw_v := atan2(lt.x - home.x, lt.z - home.z) + 0.05 * sin(t * 0.4 + ph)
			n.rotation = Vector3(0.0, yaw_v, 0.015 * sin(t * 0.55 + ph))
			if rec["trunk_l"] != null:
				(rec["trunk_l"] as Node3D).rotation = Vector3(-0.28 + 0.22 * sin(t * 0.95 + ph), 0.18 * cos(t * 0.7 + ph), -0.10)
			if rec["trunk_r"] != null:
				(rec["trunk_r"] as Node3D).rotation = Vector3(-0.18 + 0.24 * cos(t * 1.15 + ph * 1.4), -0.22 * sin(t * 0.8 + ph), 0.12)

		elif mode == "stationary_browser":
			# Rearing 8.4 m Giant Ground Sloth planted on hind tripod, reaching up & pulling browse-line branches!
			var gh_s := float(sampler.call("terrain_h", home.x, home.z))
			n.global_position = Vector3(home.x, gh_s, home.z)
			n.rotation = Vector3(0.03 * sin(t * 0.6 + ph), ph * 1.9, 0.02 * cos(t * 0.5 + ph))
			if rec["arm_l"] != null:
				(rec["arm_l"] as Node3D).rotation = Vector3(-0.32 + 0.24 * sin(t * 1.05 + ph), 0.10 * cos(t * 0.8 + ph), 0.0)
			if rec["arm_r"] != null:
				(rec["arm_r"] as Node3D).rotation = Vector3(-0.26 + 0.24 * cos(t * 0.95 + ph * 1.3), -0.10 * sin(t * 0.85 + ph), 0.0)

		else:
			var orb := maxf(float(rec["orbit_r"]), 3.0)
			var spd := float(rec["speed"])
			var om := spd / orb
			var pause_wave := sin(t * 0.44 + ph * 1.5)
			var walk_gate := 1.0 if sp in ["dire-wolf", "sabre-tooth"] else smoothstep(-0.22, 0.34, pause_wave)
			var ang := ph + t * om * (0.28 + 0.72 * walk_gate)
			var wx := home.x + cos(ang) * orb
			var wz := home.z + sin(ang) * orb * 0.84
			var gh := float(sampler.call("terrain_h", wx, wz))
			var wh := float(sampler.call("water_h", wx, wz))
			if wh > gh - 0.15:
				wx = home.x
				wz = home.z
				gh = float(sampler.call("terrain_h", wx, wz))
			var nrm: Vector3 = sampler.call("terrain_normal", wx, wz, 2.2)
			n.global_position = Vector3(wx, gh, wz)
			var yaw := atan2(-sin(ang) * orb, cos(ang) * orb * 0.84)
			n.rotation = Vector3(nrm.z * 0.22, yaw, -nrm.x * 0.22)

			var legs: Array = rec["legs"]
			var freq := 2.4 if sp in ["dire-wolf", "sabre-tooth"] else (1.55 if sp == "giant-elk" else 1.05)
			var amp := 0.30 if sp in ["dire-wolf", "sabre-tooth", "giant-elk"] else 0.20
			for li in legs.size():
				var lpiv := legs[li] as Node3D
				var diag_ph := 0.0 if (li == 0 or li == 3) else PI
				lpiv.rotation.x = sin(t * freq * TAU * 0.38 + ph + diag_ph) * amp * (0.22 + 0.78 * walk_gate)

			if rec["head"] != null:
				var graze := smoothstep(0.20, -0.45, pause_wave)
				if sp in ["great-aurochs", "woolly-rhino", "giant-elk"]:
					(rec["head"] as Node3D).rotation.x = lerpf(0.02, 0.30, graze)
					(rec["head"] as Node3D).rotation.y = 0.16 * sin(t * 0.75 + ph)
				else:
					(rec["head"] as Node3D).rotation.y = 0.24 * sin(t * 1.15 + ph)

			if rec["tail"] != null:
				(rec["tail"] as Node3D).rotation.y = 0.28 * sin(t * (1.3 if sp == "glyptodont" else 2.2) + ph)

			if rec["trunk_l"] != null:
				(rec["trunk_l"] as Node3D).rotation.x = -0.14 + 0.18 * sin(t * 0.9 + ph)
				(rec["trunk_l"] as Node3D).rotation.z = 0.10 * cos(t * 0.7 + ph)
			if rec["trunk_r"] != null:
				(rec["trunk_r"] as Node3D).rotation.x = -0.10 + 0.20 * cos(t * 1.05 + ph)
				(rec["trunk_r"] as Node3D).rotation.z = -0.10 * sin(t * 0.8 + ph)

		if not species_anchors.has(sp):
			species_anchors[sp] = {
				"pos": n.global_position,
				"fwd": n.global_transform.basis.z.normalized(),
				"scale": float(rec["scale"]),
			}
