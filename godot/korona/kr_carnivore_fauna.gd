extends RefCounted
## Stationary-"Fauna" Articulated 3D Carnivorous Flora, Live `KHazardWorld` Trap Mechanics,
## Ambient Prey Capture Loop & `KCombatBestiary.flora` Integration for Korona
## (`godot/korona/kr_carnivore_fauna.gd`).
##
## Models all 11 Tier 2-4 active predatory traps from the ground up as high-resolution, matte-organic
## multi-pivot 1K-PBR `Node3D` actors (zero plastic shine, zero disconnected teeth/hairs/lobes, zero
## necklace-ball peristomes, and soft radial-alpha spore wisps) across a 4-state predatory FSM:
##   `IDLE_LURE` (0) -> `STRIKING` (1) -> `HOLDING` (2) -> `RESETTING` (3)

const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KrFlora := preload("res://korona/kr_flora.gd")
const KrNativeFauna := preload("res://korona/kr_native_fauna.gd")

enum TrapState { IDLE_LURE = 0, STRIKING = 1, HOLDING = 2, RESETTING = 3 }

const CARNIVORE_CATALOG: Dictionary = {
	"greatsundew": {
		"name": "Tree-Fern Great Sundew",
		"threat_tier": 2,
		"mechanism": "flypaper",
		"prey_max": "medium",
		"trigger_r": 2.35,
		"strike_s": 0.65,
		"hold_s": 4.2,
		"reset_s": 2.4,
		"hazard_kind": "grab",
		"effects": [{"effect": "hold", "dose": 0.75, "danger": 0.35}],
		"move": {"speed": 0.42, "pull": 2.1},
		"reagent": "sundew_mucilage_cake",
		"bestiary_key": "greatsundew",
		"box": [3.60, 1.65, 3.60],
		"notes": "3 m rosette of 9 gland-studded fronds that curl over trapped limbs; sticky mucilage slows and drags walkers while yielding cough/antispasmodic cakes.",
	},
	"snareflower": {
		"name": "Carrion Noose-Snare Blossom",
		"threat_tier": 2,
		"mechanism": "snare",
		"prey_max": "medium",
		"trigger_r": 1.75,
		"strike_s": 0.32,
		"hold_s": 3.8,
		"reset_s": 2.2,
		"hazard_kind": "grab",
		"effects": [{"effect": "hold", "dose": 0.95, "danger": 0.50}],
		"move": {"speed": 0.24, "pull": 3.1},
		"reagent": "",
		"bestiary_key": "snareflower",
		"box": [1.55, 1.45, 1.55],
		"notes": "Scented maroon bog blossom laying 5 ribbon-tendril nooses across game trails that cinch around ankles.",
	},
	"trappad": {
		"name": "Carnivorous Victoria Trap-Pad",
		"threat_tier": 3,
		"mechanism": "snap",
		"prey_max": "large",
		"trigger_r": 2.15,
		"strike_s": 0.34,
		"hold_s": 4.8,
		"reset_s": 2.6,
		"hazard_kind": "grab",
		"effects": [{"effect": "hold", "dose": 1.15, "danger": 0.60}, {"effect": "drown", "dose": 0.85, "danger": 0.55}],
		"move": {"speed": 0.16, "pull": 3.4},
		"reagent": "",
		"bestiary_key": "trappad",
		"box": [4.20, 1.20, 4.20],
		"notes": "4 m floating blackwater lily-pad rimmed with 24 curved bone-white fangs that folds shut over waders on sucking bladder-pools.",
	},
	"groundstar": {
		"name": "Six-Jawed Crimson Ground-Star",
		"threat_tier": 3,
		"mechanism": "snap",
		"prey_max": "large",
		"trigger_r": 1.40,
		"strike_s": 0.24,
		"hold_s": 4.5,
		"reset_s": 2.2,
		"hazard_kind": "grab",
		"effects": [{"effect": "hold", "dose": 1.30, "danger": 0.65}, {"effect": "bleed", "dose": 2.6, "danger": 0.60}],
		"move": {"speed": 0.10, "pull": 3.8},
		"reagent": "",
		"bestiary_key": "groundstar",
		"box": [2.20, 0.55, 2.20],
		"notes": "2.2 m radial 6-lobed muscular starfish maw pressed flush to wet peat; all 6 toothed lobes clamp upward around a leg.",
	},
	"sporecannon": {
		"name": "Mycotoxin Blister-Puff Mortar",
		"threat_tier": 3,
		"mechanism": "spore_burst",
		"prey_max": "person",
		"trigger_r": 2.85,
		"strike_s": 0.28,
		"hold_s": 5.2,
		"reset_s": 3.0,
		"hazard_kind": "poison",
		"effects": [{"effect": "blind", "dose": 1.35, "danger": 0.65}, {"effect": "poison", "dose": 1.85, "danger": 0.70}],
		"move": {"speed": 0.68, "pull": 0.0},
		"reagent": "blister_spore_powder",
		"bestiary_key": "sporecannon",
		"box": [1.35, 1.15, 1.35],
		"notes": "Pleated orange-violet puff-calyx trio on obsidian & sima peat that swells and fires a blinding, toxic spore cloud.",
	},
	"beartrap": {
		"name": "Giant Dionaea Bear-Trap Plant",
		"threat_tier": 3,
		"mechanism": "snap",
		"prey_max": "large",
		"trigger_r": 1.35,
		"strike_s": 0.19,
		"hold_s": 5.4,
		"reset_s": 2.5,
		"hazard_kind": "grab",
		"effects": [{"effect": "hold", "dose": 1.65, "danger": 0.85}, {"effect": "bleed", "dose": 4.2, "danger": 0.80}],
		"move": {"speed": 0.04, "pull": 4.6},
		"reagent": "",
		"bestiary_key": "beartrap",
		"box": [2.10, 0.85, 2.10],
		"notes": "Two metre-wide concave bivalve jaws with 22 interlocking chitin fangs rooted along the shell margin that snap shut to the bone in 0.2 s.",
	},
	"numbthorn": {
		"name": "Venomous Lash-Flower (Numb-Thorn)",
		"threat_tier": 4,
		"mechanism": "venom_lash",
		"prey_max": "person",
		"trigger_r": 3.20,
		"strike_s": 0.25,
		"hold_s": 4.6,
		"reset_s": 2.4,
		"hazard_kind": "poison",
		"effects": [{"effect": "paralysis", "dose": 1.55, "danger": 0.82}, {"effect": "poison", "dose": 2.40, "danger": 0.78}],
		"move": {"speed": 0.30, "pull": 1.4},
		"reagent": "numbthorn_anesthetic_venom",
		"bestiary_key": "numbthorn",
		"box": [2.40, 2.25, 2.40],
		"notes": "Leaning 2.2 m thorny S-stalk with 5 tiger-orange petals fused into a fleshy calyx and a coiled 4-segment barbed stinger-tongue; milked with chitin tongs for dart venom and surgical anesthetic.",
	},
	"gallows_vine": {
		"name": "Canopy Drop-Noose Gallows-Vine",
		"threat_tier": 4,
		"mechanism": "canopy_snare",
		"prey_max": "person",
		"trigger_r": 1.90,
		"strike_s": 0.30,
		"hold_s": 4.8,
		"reset_s": 2.5,
		"hazard_kind": "grab",
		"effects": [{"effect": "hold", "dose": 1.45, "danger": 0.85}, {"effect": "corrode", "dose": 1.75, "danger": 0.80}],
		"move": {"speed": 0.08, "pull": 3.9, "to": [0.0, 1.4, 0.0]},
		"reagent": "gallows_silk_cord",
		"bestiary_key": "gallows_vine",
		"box": [1.80, 3.80, 1.80],
		"notes": "Sub-canopy sky-pitcher bell hanging from Plant-Hell boughs that trails sticky fishing filaments to snag and hoist prey.",
	},
	"coiltendril": {
		"name": "Muscular Constrictor Coil-Tendril",
		"threat_tier": 4,
		"mechanism": "constrict",
		"prey_max": "person",
		"trigger_r": 2.90,
		"strike_s": 0.32,
		"hold_s": 5.5,
		"reset_s": 2.8,
		"hazard_kind": "grab",
		"effects": [{"effect": "hold", "dose": 1.80, "danger": 1.0}, {"effect": "damage", "dose": 7.5, "danger": 0.95}],
		"move": {"speed": 0.05, "pull": 4.8},
		"reagent": "",
		"bestiary_key": "coiltendril",
		"box": [4.80, 2.40, 4.80],
		"notes": "Warty banded corm extending 3 multi-jointed barbed muscular tentacles across 5 m of jungle floor that whip and constrict around trespassers.",
	},
	"punjipit": {
		"name": "False-Floor Punji-Pit Pitcher",
		"threat_tier": 4,
		"mechanism": "pitfall_membrane",
		"prey_max": "person",
		"trigger_r": 1.18,
		"strike_s": 0.22,
		"hold_s": 6.5,
		"reset_s": 3.5,
		"hazard_kind": "pit",
		"effects": [{"effect": "bleed", "dose": 5.2, "danger": 1.0}, {"effect": "corrode", "dose": 2.4, "danger": 0.95}, {"effect": "hold", "dose": 1.5, "danger": 0.95}],
		"move": {"speed": 0.02, "pull": 5.2},
		"reagent": "punji_acid_enzyme",
		"bestiary_key": "punjipit",
		"box": [2.00, 1.50, 2.00],
		"notes": "Leaf-litter-camouflaged fibrous membrane stretched over a recessed fluted acid pitcher lined with 8 inward-angled bone-hard leaf spikes (`KORONA.pitState`).",
	},
	"maneater": {
		"name": "Apex Man-Eater Mega-Pitcher",
		"threat_tier": 4,
		"mechanism": "pitfall_operculum",
		"prey_max": "person",
		"trigger_r": 1.70,
		"strike_s": 0.36,
		"hold_s": 6.2,
		"reset_s": 3.0,
		"hazard_kind": "grab",
		"effects": [{"effect": "hold", "dose": 1.85, "danger": 1.0}, {"effect": "corrode", "dose": 3.0, "danger": 1.0}, {"effect": "drown", "dose": 1.4, "danger": 0.90}],
		"move": {"speed": 0.04, "pull": 4.6},
		"reagent": "pitcher_chitin_and_enzyme",
		"bestiary_key": "maneater",
		"box": [2.15, 2.85, 2.15],
		"notes": "2.8 m blood-mottled sculpted tower-urn with continuous fluted bioluminescent peristome collar, swept ruffled alae wings, stalked scent-lure flower, and vaulted operculum hood.",
	},
}

var _mats: Dictionary = {}
var _traps: Array[Dictionary] = []
var _prey: Array[Dictionary] = []
var _added_hazard_ids: Array[String] = []
var _hazard_world: Variant = null
var _clock: float = 0.0
var species_counts: Dictionary = {}
var captures_count: int = 0
var walker_triggers_count: int = 0
static var _soft_puff_tex: ImageTexture = null


static func all_species_keys() -> PackedStringArray:
	var out := PackedStringArray()
	for k: String in CARNIVORE_CATALOG.keys():
		out.append(k)
	return out


static func combat_spec(species: String) -> Dictionary:
	if not CARNIVORE_CATALOG.has(species):
		return {}
	return KCombatBestiary.flora(species)


## Generates a smooth 64x64 radial Gaussian-wisp alpha texture so `CPUParticles3D` spore clouds & mist
## never render as sharp-edged solid squares!
static func get_soft_puff_texture() -> ImageTexture:
	if _soft_puff_tex != null:
		return _soft_puff_tex
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y: int in range(sz):
		var ny := (float(y) + 0.5) / float(sz) * 2.0 - 1.0
		for x: int in range(sz):
			var nx := (float(x) + 0.5) / float(sz) * 2.0 - 1.0
			var r2 := nx * nx + ny * ny
			var ang := atan2(ny, nx)
			var wisp := 0.86 + 0.14 * sin(ang * 5.0 + r2 * 4.0) * cos(ang * 3.0 - nx * 3.0)
			var a := pow(clampf(1.0 - r2, 0.0, 1.0), 2.6) * wisp
			var lum := lerpf(0.82, 1.0, clampf(1.0 - r2 * 0.7, 0.0, 1.0))
			img.set_pixel(x, y, Color(lum, lum, lum, clampf(a, 0.0, 1.0)))
	img.generate_mipmaps()
	_soft_puff_tex = ImageTexture.create_from_image(img)
	return _soft_puff_tex


func clear_all() -> void:
	if _hazard_world != null:
		var hz_set: Variant = _hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("remove"):
			for hid: String in _added_hazard_ids:
				hz_set.call("remove", hid)
	_added_hazard_ids.clear()
	_traps.clear()
	_prey.clear()
	species_counts.clear()
	captures_count = 0
	walker_triggers_count = 0


static func _matte_trap_pbr(
	dir: String,
	tex_fn: Callable,
	tint: Color,
	rough_k: float,
	uv_sc: Vector3,
	use_vc: bool = false,
	two_sided: bool = false
) -> StandardMaterial3D:
	var m := OhSereneFauna.make_pbr(dir, tex_fn, tint, clampf(rough_k, 0.68, 0.94), 0.0, uv_sc, false)
	m.metallic = 0.0
	m.metallic_specular = 0.14
	m.clearcoat_enabled = false
	m.vertex_color_use_as_albedo = use_vc
	if two_sided:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func ensure_materials(repo_root: String, tex_fn: Callable) -> void:
	if not _mats.is_empty():
		return
	var lib := repo_root + "/core/materials/library/"
	var flora_m := KrFlora.make_materials(repo_root, tex_fn)
	_mats["peristome_lure"] = flora_m["peristome_cyan_lure"]
	_mats["lacefan_lure"] = flora_m["lacefan_shelf"]
	_mats["mucilage_dew"] = flora_m["mucilage_dew"]

	# Strictly matte-velvet botanical outer & inner trap tissues (`roughness = 0.72..0.92, specular = 0.14, clearcoat = false`)
	_mats["jaw_green"] = _matte_trap_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.24, 0.46, 0.16), 0.78, Vector3(2.2, 2.2, 2.2), false, true)
	_mats["gullet_crimson"] = _matte_trap_pbr(lib + "bark.flesh.red", tex_fn, Color(0.68, 0.10, 0.15), 0.74, Vector3(2.4, 2.4, 2.4), false, true)
	_mats["chitin_fang"] = _matte_trap_pbr(lib + "bone.horn", tex_fn, Color(0.90, 0.85, 0.74), 0.68, Vector3(2.4, 2.4, 2.4))
	_mats["urn_mottled"] = _matte_trap_pbr(lib + "bark.scales.hooked", tex_fn, Color(0.32, 0.44, 0.18), 0.80, Vector3(1.8, 2.2, 1.8), true, true)
	_mats["urn_wing"] = _matte_trap_pbr(lib + "bark.frill.ribbed", tex_fn, Color(0.58, 0.15, 0.17), 0.78, Vector3(2.2, 2.2, 2.2), false, true)
	_mats["tendril_banded"] = _matte_trap_pbr(lib + "bark.scales.hooked", tex_fn, Color(0.44, 0.54, 0.16), 0.78, Vector3(1.6, 2.8, 1.6))
	_mats["petal_tiger"] = _matte_trap_pbr(lib + "bark.frill.ribbed", tex_fn, Color(0.92, 0.40, 0.09), 0.76, Vector3(2.4, 2.4, 2.4), true, true)
	_mats["calyx_pink"] = _matte_trap_pbr(lib + "bark.flesh.red", tex_fn, Color(0.80, 0.18, 0.36), 0.76, Vector3(2.4, 2.4, 2.4))
	_mats["spore_violet"] = _matte_trap_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.50, 0.24, 0.58), 0.82, Vector3(2.4, 2.4, 2.4), true)
	_mats["peat_collar"] = _matte_trap_pbr(lib + "bark.mossy", tex_fn, Color(0.18, 0.20, 0.12), 0.92, Vector3(1.8, 1.8, 1.8))
	_mats["pit_membrane"] = _matte_trap_pbr(lib + "bark.coir", tex_fn, Color(0.26, 0.22, 0.15), 0.90, Vector3(2.2, 2.2, 2.2), true, true)
	_mats["prey_skin"] = _matte_trap_pbr(lib + "organic.pleat.skin", tex_fn, Color.WHITE, 0.72, Vector3(3.2, 3.2, 3.2), true)

	var acid := StandardMaterial3D.new()
	acid.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	acid.albedo_color = Color(0.24, 0.32, 0.07, 0.88)
	acid.roughness = 0.26
	acid.metallic = 0.0
	acid.metallic_specular = 0.24
	_mats["digestive_acid"] = acid

	# Tiny 3D corneal eyes for 15 cm ambient bog prey
	var eye_g := StandardMaterial3D.new()
	eye_g.albedo_color = Color(0.78, 0.58, 0.14)
	eye_g.roughness = 0.18
	eye_g.metallic_specular = 0.32
	_mats["prey_eye"] = eye_g

	var eye_p := StandardMaterial3D.new()
	eye_p.albedo_color = Color(0.02, 0.02, 0.03)
	eye_p.roughness = 0.14
	_mats["prey_pupil"] = eye_p

	# Soft radial-Gaussian mycotoxin spore cloud particles (natural ochre-amber dust, ZERO blocky purple squares!)
	var sp_part := StandardMaterial3D.new()
	sp_part.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	sp_part.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sp_part.billboard_keep_scale = true
	sp_part.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sp_part.albedo_texture = get_soft_puff_texture()
	sp_part.albedo_color = Color(0.74, 0.60, 0.34, 0.42)
	sp_part.roughness = 0.96
	sp_part.metallic_specular = 0.05
	_mats["spore_puff_mat"] = sp_part


# ==============================================================================
# SEAMLESS SPLINE-ROOTED SPIKE, SHELL, PETAL & FLUTED PERISTOME BUILDERS
# ==============================================================================

static func _el(parent: Node3D, radii: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, segs: int = 22) -> MeshInstance3D:
	return OhSereneFauna._add_ellipsoid(parent, radii, pos, mat, rot_deg, maxi(segs, 20))


## Base-rooted curved fang / cilium / trigger-bristle / stem:
## `base_pos` is placed INSIDE the host shell/rim and curves smoothly through `mid_pos` to `tip_pos`!
static func _add_rooted_spike(
	parent: Node3D,
	base_pos: Vector3,
	mid_pos: Vector3,
	tip_pos: Vector3,
	r_base: float,
	r_tip: float,
	mat: Material,
	segs: int = 10
) -> MeshInstance3D:
	return KrNativeFauna._build_continuous_limb(
		parent,
		[base_pos, mid_pos, tip_pos],
		[r_base, lerpf(r_base, r_tip, 0.56), r_tip],
		[Color.WHITE, Color.WHITE, Color.WHITE],
		mat,
		segs,
		3
	)


## Builds a continuous high-resolution (`36 x 14`) fluted rolled Nepenthes peristome collar torus
## (replaces the old necklace of 12-14 separate shiny spheres on `maneater` & `punjipit`!).
static func _build_fluted_peristome_mesh(major_r: float, tube_rx: float, tube_ry: float, ribs: int, mat: Material) -> ArrayMesh:
	var nu := 40
	var nv := 16
	var grid: Array[Array] = []
	for iu: int in range(nu + 1):
		var u_mod := iu % nu
		var th := float(u_mod) / float(nu) * TAU
		var flute := 1.0 + 0.11 * cos(th * float(ribs))
		var ca := cos(th)
		var sa := sin(th)
		var row: Array = []
		for iv: int in range(nv + 1):
			var v_mod := iv % nv
			var phi := float(v_mod) / float(nv) * TAU
			var cph := cos(phi)
			var sph := sin(phi)
			var rr := major_r + tube_rx * cph * flute
			var yy := tube_ry * sph * flute
			var pos := Vector3(sa * rr, yy, ca * rr)
			var nrm := Vector3(sa * cph, sph * (tube_rx / maxf(tube_ry, 0.01)), ca * cph).normalized()
			row.append([pos, nrm, Vector2(float(iu) / float(nu) * 4.0, float(iv) / float(nv)), Color.WHITE])
		grid.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iu2: int in range(nu):
		for iv2: int in range(nv):
			KrFlora._tri(st, grid[iu2][iv2], grid[iu2][iv2 + 1], grid[iu2 + 1][iv2])
			KrFlora._tri(st, grid[iu2][iv2 + 1], grid[iu2 + 1][iv2 + 1], grid[iu2 + 1][iv2])
	st.generate_tangents()
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


## Builds a curved 3D cupped Dionaea jaw-lobe shell (`26 x 14`) with outer green skin (`mat_outer`)
## and inner crimson digestive surface (`mat_inner`), AND roots all marginal interlocking fangs + trigger hairs
## directly into the exact shell vertices so 0% of trap hairs can ever float!
static func _build_beartrap_jaw_lobe(
	jp: Node3D,
	sgn: float,
	mat_outer: Material,
	mat_inner: Material,
	mat_fang: Material
) -> void:
	var nu := 26 # along jaw length `z in [-0.62 .. +0.62]`
	var nv := 14 # from midrib `v = 0` out to toothed margin `v = 1`
	var st_out := SurfaceTool.new()
	st_out.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_in := SurfaceTool.new()
	st_in.begin(Mesh.PRIMITIVE_TRIANGLES)

	var out_grid: Array[Array] = []
	var in_grid: Array[Array] = []
	var rim_pts: Array[Vector3] = []
	var rim_out_dirs: Array[Vector3] = []

	for iu: int in range(nu + 1):
		var u := float(iu) / float(nu) * 2.0 - 1.0 # -1 .. +1
		var z_prof := u * 0.62
		var reach_w := 0.84 * sqrt(maxf(0.04, 1.0 - u * u * 0.88))
		var row_o: Array = []
		var row_i: Array = []
		for iv: int in range(nv + 1):
			var v := float(iv) / float(nv)
			var x_loc := sgn * (v * reach_w)
			# Concave cupped profile: rises slightly out from hinge and curls upward at rim!
			var cup_y := 0.04 * sin(v * PI) * (1.0 - 0.35 * u * u) + 0.14 * pow(v, 2.2)
			var thick := lerpf(0.055, 0.022, v * v)
			var n_up := Vector3(-sgn * 0.26 * v, 1.0, -0.10 * u).normalized()
			var p_in := Vector3(x_loc, cup_y + thick * 0.35, z_prof)
			var p_out := Vector3(x_loc, cup_y - thick * 0.65, z_prof)
			row_i.append([p_in, n_up, Vector2(v, iu * 0.1), Color.WHITE])
			row_o.append([p_out, (-n_up + Vector3(sgn * 0.25, 0.0, 0.0)).normalized(), Vector2(v, iu * 0.1), Color.WHITE])
			if iv == nv:
				rim_pts.append((p_in + p_out) * 0.5)
				rim_out_dirs.append(Vector3(sgn, 0.35, u * 0.28).normalized())
		out_grid.append(row_o)
		in_grid.append(row_i)

	for iu2: int in range(nu):
		for iv2: int in range(nv):
			if sgn > 0.0:
				KrFlora._tri(st_in, in_grid[iu2][iv2], in_grid[iu2 + 1][iv2], in_grid[iu2][iv2 + 1])
				KrFlora._tri(st_in, in_grid[iu2][iv2 + 1], in_grid[iu2 + 1][iv2], in_grid[iu2 + 1][iv2 + 1])
				KrFlora._tri(st_out, out_grid[iu2][iv2], out_grid[iu2][iv2 + 1], out_grid[iu2 + 1][iv2])
				KrFlora._tri(st_out, out_grid[iu2][iv2 + 1], out_grid[iu2 + 1][iv2 + 1], out_grid[iu2 + 1][iv2])
			else:
				KrFlora._tri(st_in, in_grid[iu2][iv2], in_grid[iu2][iv2 + 1], in_grid[iu2 + 1][iv2])
				KrFlora._tri(st_in, in_grid[iu2][iv2 + 1], in_grid[iu2 + 1][iv2 + 1], in_grid[iu2 + 1][iv2])
				KrFlora._tri(st_out, out_grid[iu2][iv2], out_grid[iu2 + 1][iv2], out_grid[iu2][iv2 + 1])
				KrFlora._tri(st_out, out_grid[iu2][iv2 + 1], out_grid[iu2 + 1][iv2], out_grid[iu2 + 1][iv2 + 1])
		# Stitch bevelled rim strip connecting `in_grid` and `out_grid` along `iv = nv`!
		if sgn > 0.0:
			KrFlora._tri(st_out, in_grid[iu2][nv], in_grid[iu2 + 1][nv], out_grid[iu2][nv])
			KrFlora._tri(st_out, out_grid[iu2][nv], in_grid[iu2 + 1][nv], out_grid[iu2 + 1][nv])
		else:
			KrFlora._tri(st_out, in_grid[iu2][nv], out_grid[iu2][nv], in_grid[iu2 + 1][nv])
			KrFlora._tri(st_out, out_grid[iu2][nv], out_grid[iu2 + 1][nv], in_grid[iu2 + 1][nv])

	var lobe_mi := MeshInstance3D.new()
	lobe_mi.mesh = KrFlora._commit_pair(st_out, mat_outer, st_in, mat_inner, true)
	jp.add_child(lobe_mi)

	# 11 marginal interlocking chitin fangs rooted 3.5 cm INSIDE the exact `rim_pts` vertices!
	for fi: int in range(11):
		var r_idx := clampi(2 + fi * 2 + (1 if sgn < 0.0 and fi < 10 else 0), 1, nu - 1)
		var rp := rim_pts[r_idx]
		var rdir := rim_out_dirs[r_idx]
		var base_f := rp - rdir * 0.045
		var mid_f := rp + rdir * 0.08 + Vector3(0.0, 0.09, 0.0)
		var tip_f := rp + rdir * 0.04 + Vector3(-sgn * 0.11, 0.24, 0.0)
		_add_rooted_spike(jp, base_f, mid_f, tip_f, 0.024, 0.003, mat_fang, 9)

	# 3 sensitive trigger hairs rooted directly inside `in_grid` face!
	for ti_idx: Vector2i in [Vector2i(8, 6), Vector2i(13, 8), Vector2i(18, 6)]:
		var p_face: Vector3 = in_grid[ti_idx.x][ti_idx.y][0]
		var n_face: Vector3 = in_grid[ti_idx.x][ti_idx.y][1]
		_add_rooted_spike(jp, p_face - n_face * 0.025, p_face + n_face * 0.07, p_face + n_face * 0.15, 0.011, 0.002, mat_inner, 7)


## Builds a curved 3D ribbed botanical petal / jaw-lobe / vaulted operculum blade whose `v = 0` base originates
## at `(0, 0, 0)` so embedding the pivot inside a receptacle/collar guarantees 100% connected lobes!
static func _build_rooted_petal_mesh(
	length: float,
	max_half_w: float,
	arch_drop: float,
	cup_depth: float,
	thick: float,
	c_base: Color,
	c_tip: Color,
	mat: Material
) -> ArrayMesh:
	var nu := 12
	var nv := 14
	var top_g: Array[Array] = []
	var bot_g: Array[Array] = []
	for iv: int in range(nv + 1):
		var v := float(iv) / float(nv)
		var w := max_half_w * sin(clampf(0.14 + v * 0.84, 0.05, 0.98) * PI)
		var y_c := sin(v * PI * 0.62) * (length * 0.42) - arch_drop * v * v
		var z_c := v * length * 0.88
		var col := c_base.lerp(c_tip, v)
		var t_k := thick * (1.0 - 0.65 * v)
		var r_top: Array = []
		var r_bot: Array = []
		for iu: int in range(nu + 1):
			var s := float(iu) / float(nu) * 2.0 - 1.0
			var cup := cup_depth * (1.0 - s * s) * sin(v * PI)
			var rib := 0.012 * cos(s * PI * 3.0) * sin(v * PI)
			var px := s * w
			var nrm := Vector3(-s * 0.28, 1.0, -0.15 * v).normalized()
			r_top.append([Vector3(px, y_c + cup + rib + t_k * 0.5, z_c), nrm, Vector2(float(iu) / float(nu), v), col])
			r_bot.append([Vector3(px, y_c + cup - t_k * 0.5, z_c), -nrm, Vector2(float(iu) / float(nu), v), col.darkened(0.16)])
		top_g.append(r_top)
		bot_g.append(r_bot)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iv2: int in range(nv):
		for iu2: int in range(nu):
			KrFlora._tri(st, top_g[iv2][iu2], top_g[iv2][iu2 + 1], top_g[iv2 + 1][iu2])
			KrFlora._tri(st, top_g[iv2][iu2 + 1], top_g[iv2 + 1][iu2 + 1], top_g[iv2 + 1][iu2])
			KrFlora._tri(st, bot_g[iv2][iu2], bot_g[iv2 + 1][iu2], bot_g[iv2][iu2 + 1])
			KrFlora._tri(st, bot_g[iv2][iu2 + 1], bot_g[iv2 + 1][iu2], bot_g[iv2 + 1][iu2 + 1])
	st.generate_tangents()
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


static func _tag_meshes_for_inspector(node: Node, species: String, info: Dictionary) -> void:
	var meta := {
		"id": "korona_trap_" + species,
		"kit": "korona",
		"class": "stationary_fauna",
		"kind": species,
		"name": str(info.get("name", species)),
		"label": "%s (Tier %d %s)" % [str(info.get("name", species)), int(info.get("threat_tier", 2)), str(info.get("mechanism", "trap"))],
		"biome": "korona",
		"role": "carnivore_trap",
		"threat_tier": int(info.get("threat_tier", 2)),
		"mechanism": str(info.get("mechanism", "")),
		"prey_max": str(info.get("prey_max", "")),
		"reagent": str(info.get("reagent", "")),
		"notes": str(info.get("notes", "")),
	}
	node.set_meta("krator", meta)
	for ch: Node in node.get_children():
		if ch is MeshInstance3D:
			ch.set_meta("krator", meta)
		_tag_meshes_for_inspector(ch, species, info)


# ==============================================================================
# 1. GROUND-UP 3D MULTI-PIVOT RIG BUILDERS FOR ALL 11 ACTIVE PREDATORY TRAPS
# ==============================================================================

func build_trap_rig(species: String) -> Dictionary:
	var root := Node3D.new()
	var info: Dictionary = CARNIVORE_CATALOG.get(species, {})
	root.name = ("KoronaTrap_" + species).validate_node_name()
	var rig: Dictionary = {"root": root, "species": species}

	match species:
		"beartrap":
			# Basal 6-petiole rosette rooted into central rhizome + muscular midrib hinge + twin sculpted 3D concave bivalve shells
			# with 22 marginal chitin fangs & 6 trigger hairs rooted directly inside the shell vertices!
			var pet_mesh := _build_rooted_petal_mesh(0.76, 0.19, 0.08, 0.02, 0.035, Color.WHITE, Color.WHITE, _mats["jaw_green"])
			for bi: int in range(6):
				var ba := float(bi) / 6.0 * TAU
				var p_mi := MeshInstance3D.new()
				p_mi.mesh = pet_mesh
				p_mi.position = Vector3(0.0, 0.04, 0.0)
				p_mi.rotation.y = ba
				root.add_child(p_mi)
			_el(root, Vector3(0.14, 0.08, 0.64), Vector3(0.0, 0.06, 0.0), _mats["jaw_green"], Vector3.ZERO, 22)
			var jaws: Array[Node3D] = []
			for sgn: float in [-1.0, 1.0]:
				var jp := Node3D.new()
				jp.name = "LobeL" if sgn < 0.0 else "LobeR"
				jp.position = Vector3(sgn * 0.03, 0.08, 0.0)
				jp.rotation_degrees.z = -sgn * 14.0
				root.add_child(jp)
				_build_beartrap_jaw_lobe(jp, sgn, _mats["jaw_green"], _mats["gullet_crimson"], _mats["chitin_fang"])
				jaws.append(jp)
			rig["jaws"] = jaws

		"groundstar":
			# Sunken crimson central gullet + 6 thick radial muscular starfish jaw-lobes rooted inside the central ring!
			_el(root, Vector3(0.38, 0.08, 0.38), Vector3(0.0, 0.04, 0.0), _mats["peat_collar"], Vector3.ZERO, 24)
			_el(root, Vector3(0.26, 0.06, 0.26), Vector3(0.0, 0.07, 0.0), _mats["gullet_crimson"], Vector3.ZERO, 22)
			var gs_mesh := _build_rooted_petal_mesh(0.86, 0.21, 0.03, 0.04, 0.065, Color.WHITE, Color.WHITE, _mats["gullet_crimson"])
			var lobes: Array[Node3D] = []
			for li: int in range(6):
				var la := float(li) / 6.0 * TAU
				var lp := Node3D.new()
				lp.position = Vector3(sin(la) * 0.16, 0.06, cos(la) * 0.16)
				lp.rotation.y = la
				root.add_child(lp)
				var l_mi := MeshInstance3D.new()
				l_mi.mesh = gs_mesh
				lp.add_child(l_mi)
				for ti2: int in range(5):
					var u_t := float(ti2 + 1) / 5.6
					var fz := u_t * 0.72
					var fw := 0.17 * sin(clampf(0.14 + u_t * 0.84, 0.05, 0.98) * PI)
					for s_t: float in [-1.0, 1.0]:
						var base_t := Vector3(s_t * fw * 0.82, 0.03, fz)
						_add_rooted_spike(lp, base_t, base_t + Vector3(s_t * 0.02, 0.07, -0.02), base_t + Vector3(-s_t * 0.03, 0.14, -0.05), 0.017, 0.003, _mats["chitin_fang"], 8)
				lobes.append(lp)
			rig["lobes"] = lobes

		"trappad":
			# Unified 3D floating Victoria trap-pad: twin high-res hinged half-pads (`JawL/R`) with continuous upturned lip & 24 rooted fangs!
			var pad_jaws: Array[Node3D] = []
			for sgn_p: float in [-1.0, 1.0]:
				var pj := Node3D.new()
				pj.position = Vector3(sgn_p * 0.02, 0.02, 0.0)
				root.add_child(pj)
				_build_victoria_half_pad(pj, sgn_p, _mats["jaw_green"], _mats["urn_wing"], _mats["gullet_crimson"], _mats["chitin_fang"])
				pad_jaws.append(pj)
			rig["jaws"] = pad_jaws

		"greatsundew":
			# Ribbed trunk-corm + 9 two-joint arched fronds with socket-overlapped joints & rooted mucilage tentacles!
			KrNativeFauna._build_continuous_limb(root, [Vector3(0.0, -0.06, 0.0), Vector3(0.0, 0.24, 0.0), Vector3(0.0, 0.50, 0.0)], [0.30, 0.24, 0.19], [Color.WHITE, Color.WHITE, Color.WHITE], _mats["peat_collar"], 18, 3)
			var fronds: Array[Array] = []
			for fi2: int in range(9):
				var fa2 := float(fi2) / 9.0 * TAU
				var j0 := Node3D.new()
				j0.position = Vector3(sin(fa2) * 0.11, 0.44, cos(fa2) * 0.11)
				j0.rotation.y = fa2
				j0.rotation_degrees.x = -34.0
				root.add_child(j0)
				KrNativeFauna._build_continuous_limb(j0, [Vector3(0.0, -0.05, 0.0), Vector3(0.0, 0.46, 0.0), Vector3(0.0, 0.92, 0.0)], [0.070, 0.055, 0.045], [Color.WHITE, Color.WHITE, Color.WHITE], _mats["jaw_green"], 12, 2)
				var j1 := Node3D.new()
				j1.position = Vector3(0.0, 0.90, 0.0)
				j1.rotation_degrees.x = 46.0
				j0.add_child(j1)
				KrNativeFauna._build_continuous_limb(j1, [Vector3(0.0, -0.04, 0.0), Vector3(0.0, 0.48, 0.0), Vector3(0.0, 0.96, 0.0)], [0.046, 0.032, 0.015], [Color.WHITE, Color.WHITE, Color.WHITE], _mats["urn_wing"], 12, 2)
				for gi: int in range(6):
					var gy := 0.14 + float(gi) * 0.14
					for gs: float in [-1.0, 1.0]:
						var g_tip := Vector3(gs * 0.14, gy + 0.05, 0.08)
						_add_rooted_spike(j1, Vector3(0.0, gy, 0.0), Vector3(gs * 0.08, gy + 0.03, 0.04), g_tip, 0.011, 0.005, _mats["gullet_crimson"], 7)
						_el(j1, Vector3.ONE * 0.030, g_tip, _mats["mucilage_dew"], Vector3.ZERO, 14)
				fronds.append([j0, j1])
			rig["fronds"] = fronds

		"snareflower":
			# Carrion-maroon corm & 4 rooted fleshy petals + 5 continuous spline ribbon-tendril nooses laid out across the trail!
			_el(root, Vector3(0.30, 0.22, 0.30), Vector3(0.0, 0.15, 0.0), _mats["urn_wing"], Vector3.ZERO, 22)
			var sf_lure := MeshInstance3D.new()
			sf_lure.mesh = _build_fluted_peristome_mesh(0.16, 0.055, 0.045, 16, _mats["peristome_lure"])
			sf_lure.position = Vector3(0.0, 0.28, 0.0)
			root.add_child(sf_lure)
			var sf_pet := _build_rooted_petal_mesh(0.54, 0.18, 0.12, 0.03, 0.038, Color.WHITE, Color.WHITE, _mats["gullet_crimson"])
			for pi: int in range(4):
				var pa := float(pi) / 4.0 * TAU + 0.4
				var pm := MeshInstance3D.new()
				pm.mesh = sf_pet
				pm.position = Vector3(sin(pa) * 0.12, 0.26, cos(pa) * 0.12)
				pm.rotation.y = pa
				root.add_child(pm)
			var nooses: Array[Node3D] = []
			for ni: int in range(5):
				var na := float(ni) / 5.0 * TAU
				var np := Node3D.new()
				np.position = Vector3(sin(na) * 0.14, 0.10, cos(na) * 0.14)
				np.rotation.y = na
				root.add_child(np)
				var n_pts: Array[Vector3] = [Vector3(0.0, 0.02, -0.04), Vector3(0.0, 0.01, 0.34), Vector3(0.0, 0.02, 0.68)]
				var n_rads: Array[float] = [0.034, 0.024, 0.018]
				for ri2: int in range(9):
					var ra := -PI * 0.5 + float(ri2) / 8.0 * TAU
					n_pts.append(Vector3(cos(ra) * 0.18, 0.025, 0.86 + sin(ra) * 0.18))
					n_rads.append(0.016)
				var n_cols: Array[Color] = []
				n_cols.resize(n_pts.size())
				n_cols.fill(Color.WHITE)
				KrNativeFauna._build_continuous_limb(np, n_pts, n_rads, n_cols, _mats["tendril_banded"], 10, 2)
				nooses.append(np)
			rig["nooses"] = nooses

		"sporecannon":
			# Trio of sculpted ribbed blister-puff urn mortars + soft Gaussian-alpha ochre-amber CPUParticles3D burst!
			_el(root, Vector3(0.48, 0.11, 0.48), Vector3(0.0, 0.05, 0.0), _mats["peat_collar"], Vector3.ZERO, 24)
			var sacs: Array[Node3D] = []
			var sac_offs := [Vector3(0.0, 0.06, 0.04), Vector3(-0.26, 0.05, -0.18), Vector3(0.24, 0.05, -0.14)]
			var sac_scs := [1.0, 0.78, 0.84]
			var sac_mesh := _build_sculpted_spore_sac_mesh(_mats["spore_violet"], _mats["petal_tiger"])
			for si: int in range(3):
				var sp_piv := Node3D.new()
				sp_piv.position = sac_offs[si]
				sp_piv.scale = Vector3.ONE * float(sac_scs[si])
				root.add_child(sp_piv)
				var smi := MeshInstance3D.new()
				smi.mesh = sac_mesh
				sp_piv.add_child(smi)
				sacs.append(sp_piv)
			var puff := CPUParticles3D.new()
			puff.name = "SporeBurstParticles"
			puff.position = Vector3(0.0, 0.78, 0.0)
			puff.emitting = false
			puff.one_shot = true
			puff.explosiveness = 0.82
			puff.amount = 24
			puff.lifetime = 2.0
			var qm := QuadMesh.new()
			qm.size = Vector2(0.55, 0.55)
			qm.material = _mats["spore_puff_mat"]
			puff.mesh = qm
			puff.direction = Vector3.UP
			puff.spread = 48.0
			puff.initial_velocity_min = 1.2
			puff.initial_velocity_max = 2.8
			puff.gravity = Vector3(0.0, -0.25, 0.0)
			root.add_child(puff)
			rig["sacs"] = sacs
			rig["puff"] = puff

		"numbthorn":
			# Venomous Lash-Flower:
			# 100% connected basal rosette + continuous 24-ring S-curved thorny stalk + fleshy calyx receptacle cup
			# with ALL 5 tiger-orange petals & 3 hanging venom pods deeply rooted inside the receptacle!
			var base_leaf := _build_rooted_petal_mesh(0.92, 0.22, 0.16, 0.03, 0.035, Color.WHITE, Color.WHITE, _mats["jaw_green"])
			for li2: int in range(6):
				var la2 := float(li2) / 6.0 * TAU
				var bl_mi := MeshInstance3D.new()
				bl_mi.mesh = base_leaf
				bl_mi.position = Vector3(0.0, 0.05, 0.0)
				bl_mi.rotation.y = la2
				root.add_child(bl_mi)

			var st_pts: Array[Vector3] = [
				Vector3(0.0, -0.08, 0.0),
				Vector3(0.0, 0.44, 0.06),
				Vector3(0.0, 0.98, 0.18),
				Vector3(0.0, 1.44, 0.34),
				Vector3(0.0, 1.72, 0.48),
			]
			var st_rads: Array[float] = [0.15, 0.125, 0.105, 0.092, 0.115]
			KrNativeFauna._build_continuous_limb(root, st_pts, st_rads, [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE], _mats["jaw_green"], 18, 4)
			# 8 curved stem thorns rooted directly inside the stalk centerline!
			for th_i: int in range(8):
				var u_th := 0.18 + float(th_i) * 0.09
				var ev_th := KrFlora._eval_polyline(st_pts, st_rads, u_th)
				var p_th: Vector3 = ev_th[0]
				var r_th: float = ev_th[1]
				var ta_th := float(th_i) * 2.35
				var dir_th := Vector3(cos(ta_th), 0.25, sin(ta_th)).normalized()
				_add_rooted_spike(root, p_th, p_th + dir_th * (r_th + 0.06), p_th + dir_th * (r_th + 0.15) + Vector3(0.0, -0.03, 0.0), 0.024, 0.003, _mats["chitin_fang"], 8)

			var head_piv := Node3D.new()
			head_piv.position = Vector3(0.0, 1.70, 0.47)
			head_piv.rotation_degrees.x = 32.0
			root.add_child(head_piv)
			# Fleshy ribbed calyx receptacle bulb welded over the stalk apex!
			_el(head_piv, Vector3(0.24, 0.24, 0.28), Vector3(0.0, 0.0, 0.04), _mats["calyx_pink"], Vector3.ZERO, 24)
			_el(head_piv, Vector3(0.18, 0.18, 0.14), Vector3(0.0, 0.0, -0.10), _mats["jaw_green"], Vector3.ZERO, 20)

			var nt_petal_mesh := _build_rooted_petal_mesh(0.84, 0.22, 0.18, 0.04, 0.038, Color(0.75, 0.30, 0.12), Color(1.0, 0.76, 0.24), _mats["petal_tiger"])
			var petals: Array[Node3D] = []
			for pi2: int in range(5):
				var pa2 := float(pi2) / 5.0 * TAU
				var pp := Node3D.new()
				# Embedded INSIDE the `0.24 m` calyx receptacle at `r = 0.09` so zero gap ever appears at any angle!
				pp.position = Vector3(sin(pa2) * 0.09, cos(pa2) * 0.09, 0.08)
				pp.rotation.z = -pa2
				head_piv.add_child(pp)
				var p_mi2 := MeshInstance3D.new()
				p_mi2.mesh = nt_petal_mesh
				p_mi2.rotation_degrees.x = -58.0
				pp.add_child(p_mi2)
				petals.append(pp)

			# 4-segment articulated barbed venom stinger-tongue with overlapped ball-and-socket joints!
			var tongue_chain: Array[Node3D] = []
			var cur_p: Node3D = head_piv
			var seg_len := 0.44
			for ti3: int in range(4):
				var tp_n := Node3D.new()
				tp_n.position = Vector3(0.0, 0.0, 0.14 if ti3 == 0 else seg_len)
				cur_p.add_child(tp_n)
				var r0 := lerpf(0.056, 0.022, float(ti3) / 4.0)
				var r1 := lerpf(0.056, 0.014, float(ti3 + 1) / 4.0)
				var seg_pts: Array[Vector3] = [Vector3(0.0, 0.0, -0.04), Vector3(0.0, 0.0, seg_len * 0.5), Vector3(0.0, 0.0, seg_len + 0.02)]
				KrNativeFauna._build_continuous_limb(tp_n, seg_pts, [r0, lerpf(r0, r1, 0.5), r1], [Color.WHITE, Color.WHITE, Color.WHITE], _mats["calyx_pink"], 12, 2)
				if ti3 == 3:
					_add_rooted_spike(tp_n, Vector3(0.0, 0.0, seg_len - 0.02), Vector3(0.0, 0.01, seg_len + 0.10), Vector3(0.0, -0.02, seg_len + 0.24), 0.036, 0.003, _mats["gullet_crimson"], 10)
				tongue_chain.append(tp_n)
				cur_p = tp_n
			rig["head_piv"] = head_piv
			rig["petals"] = petals
			rig["tongue"] = tongue_chain

		"gallows_vine":
			# Overhead suspended sky-pitcher digestive bell (`y = +3.35 m`) with continuous fluted peristome & 6 sticky drop-noose filaments!
			var bell := Node3D.new()
			bell.position = Vector3(0.0, 3.35, 0.0)
			root.add_child(bell)
			KrNativeFauna._build_continuous_limb(bell, [Vector3(0.0, 1.75, 0.0), Vector3(0.03, 1.15, -0.02), Vector3(0.0, 0.56, 0.0)], [0.048, 0.054, 0.085], [Color.WHITE, Color.WHITE, Color.WHITE], _mats["tendril_banded"], 12, 2)
			var st_gv := SurfaceTool.new()
			st_gv.begin(Mesh.PRIMITIVE_TRIANGLES)
			KrFlora._add_open_vessel(st_gv, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0.0, 0.62, 0.0)), [0.0, 0.25, 0.65, 1.02], [0.08, 0.36, 0.44, 0.40], [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE], 28)
			st_gv.generate_tangents()
			var gv_mi := MeshInstance3D.new()
			gv_mi.mesh = st_gv.commit()
			gv_mi.material_override = _mats["urn_mottled"]
			bell.add_child(gv_mi)

			var gv_rim := MeshInstance3D.new()
			gv_rim.mesh = _build_fluted_peristome_mesh(0.40, 0.065, 0.055, 22, _mats["peristome_lure"])
			gv_rim.position = Vector3(0.0, -0.40, 0.0)
			bell.add_child(gv_rim)

			var strands: Array[Node3D] = []
			for si2: int in range(6):
				var sa2 := float(si2) / 6.0 * TAU
				var sp_n := Node3D.new()
				sp_n.position = Vector3(sin(sa2) * 0.36, -0.38, cos(sa2) * 0.36)
				bell.add_child(sp_n)
				KrNativeFauna._build_continuous_limb(sp_n, [Vector3(0.0, 0.04, 0.0), Vector3(0.01, -1.15, 0.01), Vector3(0.0, -2.35, 0.0)], [0.020, 0.014, 0.008], [Color.WHITE, Color.WHITE, Color.WHITE], _mats["gullet_crimson"], 8, 2)
				for di: int in range(4):
					_el(sp_n, Vector3.ONE * 0.040, Vector3(0.0, -0.45 - float(di) * 0.52, 0.0), _mats["mucilage_dew"], Vector3.ZERO, 14)
				strands.append(sp_n)
			rig["bell"] = bell
			rig["strands"] = strands

		"coiltendril":
			# Rooted warty banded corm-maw + 3 articulated 4-bone barbed muscular constrictor tentacles with overlapped joints!
			_el(root, Vector3(0.56, 0.25, 0.56), Vector3(0.0, 0.12, 0.0), _mats["peat_collar"], Vector3.ZERO, 26)
			_el(root, Vector3(0.34, 0.17, 0.34), Vector3(0.0, 0.24, 0.0), _mats["gullet_crimson"], Vector3.ZERO, 22)
			for fi3: int in range(8):
				var fa3 := float(fi3) / 8.0 * TAU
				var fb := Vector3(sin(fa3) * 0.26, 0.24, cos(fa3) * 0.26)
				_add_rooted_spike(root, fb, fb + Vector3(sin(fa3) * 0.02, 0.10, cos(fa3) * 0.02), fb + Vector3(-sin(fa3) * 0.05, 0.20, -cos(fa3) * 0.05), 0.026, 0.004, _mats["chitin_fang"], 8)
			var whips: Array[Array] = []
			for wi: int in range(3):
				var wa := float(wi) / 3.0 * TAU + 0.25
				var chain: Array[Node3D] = []
				var p_cur: Node3D = root
				var slen := 0.78
				for bi2: int in range(4):
					var bp := Node3D.new()
					if bi2 == 0:
						bp.position = Vector3(sin(wa) * 0.28, 0.16, cos(wa) * 0.28)
						bp.rotation.y = wa
					else:
						bp.position = Vector3(0.0, 0.0, slen)
					p_cur.add_child(bp)
					var rb0 := lerpf(0.135, 0.036, float(bi2) / 4.0)
					var rb1 := lerpf(0.135, 0.015, float(bi2 + 1) / 4.0)
					KrNativeFauna._build_continuous_limb(bp, [Vector3(0.0, 0.0, -0.06), Vector3(0.0, 0.02, slen * 0.5), Vector3(0.0, 0.0, slen + 0.03)], [rb0, lerpf(rb0, rb1, 0.5), rb1], [Color.WHITE, Color.WHITE, Color.WHITE], _mats["tendril_banded"], 14, 2)
					_add_rooted_spike(bp, Vector3(0.0, rb0 * 0.5, slen * 0.50), Vector3(0.0, rb0 + 0.06, slen * 0.48), Vector3(0.0, rb0 + 0.13, slen * 0.40), 0.022, 0.003, _mats["chitin_fang"], 8)
					chain.append(bp)
					p_cur = bp
				whips.append(chain)
			rig["whips"] = whips

		"punjipit":
			# Continuous mossy black-peat crater mound (`32` segs) + continuous fluted rolled Nepenthes peristome collar
			# + deep recessed dark acid shaft + 8 rooted bone spikes + matte fibrous camouflaged leaf-litter membrane!
			var st_pm := SurfaceTool.new()
			st_pm.begin(Mesh.PRIMITIVE_TRIANGLES)
			KrFlora._add_open_vessel(st_pm, Transform3D.IDENTITY, [-0.08, 0.16, 0.36, 0.42], [1.14, 0.98, 0.80, 0.68], [
				Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE
			], 32, 1.0, true)
			st_pm.generate_tangents()
			var pm_mi := MeshInstance3D.new()
			pm_mi.mesh = st_pm.commit()
			pm_mi.material_override = _mats["peat_collar"]
			root.add_child(pm_mi)

			var pp_rim := MeshInstance3D.new()
			pp_rim.mesh = _build_fluted_peristome_mesh(0.68, 0.095, 0.065, 28, _mats["peristome_lure"])
			pp_rim.position = Vector3(0.0, 0.42, 0.0)
			root.add_child(pp_rim)

			_el(root, Vector3(0.56, 0.025, 0.56), Vector3(0.0, 0.05, 0.0), _mats["digestive_acid"], Vector3.ZERO, 24)
			for si3: int in range(8):
				var sa3 := float(si3) / 8.0 * TAU + 0.2
				var wall_p := Vector3(sin(sa3) * 0.64, 0.32, cos(sa3) * 0.64)
				var tip_p := Vector3(sin(sa3) * 0.20, 0.14, cos(sa3) * 0.20)
				_add_rooted_spike(root, wall_p, (wall_p + tip_p) * 0.5 + Vector3(0.0, 0.02, 0.0), tip_p, 0.032, 0.004, _mats["chitin_fang"], 9)

			var intact := MeshInstance3D.new()
			intact.name = "IntactMembrane"
			intact.mesh = _build_camouflaged_pit_membrane_mesh(0.64, _mats["pit_membrane"])
			intact.position = Vector3(0.0, 0.38, 0.0)
			root.add_child(intact)

			var flap_mesh := _build_rooted_petal_mesh(0.58, 0.28, 0.22, 0.02, 0.020, Color(0.65, 0.58, 0.44), Color(0.42, 0.34, 0.24), _mats["pit_membrane"])
			var flaps: Array[Node3D] = []
			for fi4: int in range(4):
				var fa4 := float(fi4) / 4.0 * TAU
				var fp := Node3D.new()
				fp.position = Vector3(sin(fa4) * 0.64, 0.39, cos(fa4) * 0.64)
				fp.rotation.y = fa4 + PI
				fp.visible = false
				root.add_child(fp)
				var fmi := MeshInstance3D.new()
				fmi.mesh = flap_mesh
				fp.add_child(fmi)
				flaps.append(fp)
			rig["intact"] = intact
			rig["flaps"] = flaps

		_: # "maneater" — Apex 2.7 m Man-Eater Mega-Pitcher:
			# High-resolution (`36`-seg) sculpted hollow urn + welded ruffled ventral alae wings + continuous fluted
			# bioluminescent peristome collar + vaulted veined operculum hood + spline-rooted carrion lure blossom!
			for ri3: int in range(6):
				var ra3 := float(ri3) / 6.0 * TAU
				var r_dir := Vector3(sin(ra3), 0.0, cos(ra3))
				_add_rooted_spike(root, r_dir * 0.36 + Vector3(0.0, 0.38, 0.0), r_dir * 0.62 + Vector3(0.0, 0.14, 0.0), r_dir * 0.92 + Vector3(0.0, -0.10, 0.0), 0.13, 0.04, _mats["peat_collar"], 10)

			var urn_mi := MeshInstance3D.new()
			urn_mi.mesh = _build_sculpted_maneater_urn_mesh(_mats["urn_mottled"], _mats["urn_wing"])
			root.add_child(urn_mi)

			_el(root, Vector3(0.48, 0.025, 0.48), Vector3(0.0, 0.78, 0.0), _mats["digestive_acid"], Vector3.ZERO, 24)

			# Continuous fluted rolled Nepenthes peristome collar (`40 x 16`, matte by day, cyan vein-glow at night!)
			var me_rim := MeshInstance3D.new()
			me_rim.mesh = _build_fluted_peristome_mesh(0.57, 0.105, 0.082, 30, _mats["peristome_lure"])
			me_rim.position = Vector3(0.0, 2.06, 0.0)
			root.add_child(me_rim)
			for pi3: int in range(10):
				var pa3 := float(pi3) / 10.0 * TAU
				var p_in_rim := Vector3(sin(pa3) * 0.52, 2.02, cos(pa3) * 0.52)
				var p_tip := Vector3(sin(pa3) * 0.40, 1.82, cos(pa3) * 0.40)
				_add_rooted_spike(root, p_in_rim, (p_in_rim + p_tip) * 0.5, p_tip, 0.022, 0.003, _mats["chitin_fang"], 8)

			# Hinged vaulted veined 3D operculum hood (`LidPivot`) grown continuously out of a thick dorsal collar neck!
			var lid_piv := Node3D.new()
			lid_piv.name = "LidPivot"
			lid_piv.position = Vector3(0.0, 2.06, -0.55)
			lid_piv.rotation_degrees.x = -52.0
			root.add_child(lid_piv)
			KrNativeFauna._build_continuous_limb(lid_piv, [Vector3(0.0, -0.06, -0.02), Vector3(0.0, 0.12, 0.03), Vector3(0.0, 0.24, 0.14)], [0.11, 0.09, 0.12], [Color.WHITE, Color.WHITE, Color.WHITE], _mats["urn_wing"], 14, 2)
			var hood_mi := MeshInstance3D.new()
			hood_mi.mesh = _build_rooted_petal_mesh(1.18, 0.62, 0.18, -0.14, 0.055, Color.WHITE, Color.WHITE, _mats["urn_wing"])
			hood_mi.position = Vector3(0.0, 0.21, 0.08)
			lid_piv.add_child(hood_mi)

			# Continuous spline-rooted carrion-scent lure flower rising out of the basal urn rhizome!
			var lure_tip := Vector3(1.02, 1.78, 0.46)
			KrNativeFauna._build_continuous_limb(root, [
				Vector3(0.32, 0.12, 0.16),
				Vector3(0.68, 0.65, 0.30),
				Vector3(0.92, 1.28, 0.40),
				lure_tip,
			], [0.065, 0.045, 0.035, 0.055], [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE], _mats["tendril_banded"], 12, 3)
			_el(root, Vector3(0.16, 0.14, 0.16), lure_tip, _mats["calyx_pink"], Vector3.ZERO, 20)
			var lure_pet := _build_rooted_petal_mesh(0.36, 0.12, 0.10, 0.02, 0.024, Color.WHITE, Color.WHITE, _mats["calyx_pink"])
			for lp_i: int in range(5):
				var lpa := float(lp_i) / 5.0 * TAU
				var lpm := MeshInstance3D.new()
				lpm.mesh = lure_pet
				lpm.position = lure_tip + Vector3(sin(lpa) * 0.06, 0.04, cos(lpa) * 0.06)
				lpm.rotation.y = lpa
				root.add_child(lpm)
			_el(root, Vector3(0.10, 0.14, 0.10), lure_tip + Vector3(0.0, 0.10, 0.0), _mats["lacefan_lure"], Vector3.ZERO, 18)
			rig["lid_piv"] = lid_piv

	_tag_meshes_for_inspector(root, species, info)
	return rig


static func _build_victoria_half_pad(
	pj: Node3D,
	sgn: float,
	mat_pad: Material,
	mat_rim: Material,
	mat_gullet: Material,
	mat_fang: Material
) -> void:
	var nu := 28 # angle `-PI/2 .. +PI/2`
	var nv := 10 # radial `0 .. 1.74 m`
	var st_p := SurfaceTool.new()
	st_p.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_r := SurfaceTool.new()
	st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array[Array] = []
	var rim_top: Array[Vector3] = []
	for iu: int in range(nu + 1):
		var ang := lerpf(-PI * 0.49, PI * 0.49, float(iu) / float(nu))
		var ca := cos(ang)
		var sa := sin(ang)
		var row: Array = []
		for iv: int in range(nv + 1):
			var v := float(iv) / float(nv)
			var rr := (v * 1.72) if iv < nv - 1 else (1.72 + float(iv - (nv - 1)) * 0.03)
			var yy := 0.03 + (0.0 if iv < nv - 1 else float(iv - (nv - 1)) * 0.11) + 0.012 * cos(ang * 12.0) * v
			var nrm := Vector3.UP if iv < nv - 1 else Vector3(-sgn * ca * 0.5, 0.85, -sa * 0.5).normalized()
			var p := Vector3(sgn * ca * rr, yy, sa * rr)
			row.append([p, nrm, Vector2(p.x * 0.4, p.z * 0.4), Color.WHITE])
			if iv == nv:
				rim_top.append(p)
		grid.append(row)
	for iu2: int in range(nu):
		for iv2: int in range(nv):
			var st_dst := st_p if iv2 < nv - 2 else st_r
			if sgn > 0.0:
				KrFlora._tri(st_dst, grid[iu2][iv2], grid[iu2][iv2 + 1], grid[iu2 + 1][iv2])
				KrFlora._tri(st_dst, grid[iu2][iv2 + 1], grid[iu2 + 1][iv2 + 1], grid[iu2 + 1][iv2])
			else:
				KrFlora._tri(st_dst, grid[iu2][iv2], grid[iu2 + 1][iv2], grid[iu2][iv2 + 1])
				KrFlora._tri(st_dst, grid[iu2][iv2 + 1], grid[iu2 + 1][iv2], grid[iu2 + 1][iv2 + 1])
	var p_mi := MeshInstance3D.new()
	p_mi.mesh = KrFlora._commit_pair(st_p, mat_pad, st_r, mat_rim, true)
	pj.add_child(p_mi)
	_el(pj, Vector3(0.38, 0.045, 0.72), Vector3(sgn * 0.36, 0.04, 0.0), mat_gullet, Vector3.ZERO, 20)
	for fi: int in range(12):
		var idx := clampi(1 + fi * 2, 1, nu - 1)
		var rp := rim_top[idx]
		var in_dir := Vector3(-rp.x, 0.0, -rp.z).normalized()
		_add_rooted_spike(pj, rp - Vector3(0.0, 0.06, 0.0), rp + Vector3(0.0, 0.10, 0.0) + in_dir * 0.03, rp + Vector3(0.0, 0.24, 0.0) + in_dir * 0.12, 0.030, 0.004, mat_fang, 9)


static func _build_sculpted_spore_sac_mesh(mat_sac: Material, mat_nozzle: Material) -> ArrayMesh:
	var st0 := SurfaceTool.new()
	st0.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st1 := SurfaceTool.new()
	st1.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nu := 28
	var nv := 14
	var grid: Array[Array] = []
	for iv: int in range(nv + 1):
		var v := float(iv) / float(nv)
		var yy := v * 0.68
		var r_base := sin(clampf(0.14 + v * 0.82, 0.05, 0.96) * PI) * 0.30
		var col := Color(0.45, 0.35, 0.42).lerp(Color(1.0, 0.92, 0.96), v)
		var row: Array = []
		for iu: int in range(nu + 1):
			var th := float(iu % nu) / float(nu) * TAU
			var pleat := 1.0 + 0.09 * cos(th * 9.0) * sin(v * PI)
			var rr := r_base * pleat
			var pos := Vector3(cos(th) * rr, yy, sin(th) * rr)
			var nrm := Vector3(cos(th), 0.25 * cos(v * PI), sin(th)).normalized()
			row.append([pos, nrm, Vector2(float(iu) / float(nu) * 2.0, v), col])
		grid.append(row)
	for iv2: int in range(nv):
		for iu2: int in range(nu):
			KrFlora._tri(st0, grid[iv2][iu2], grid[iv2][iu2 + 1], grid[iv2 + 1][iu2])
			KrFlora._tri(st0, grid[iv2][iu2 + 1], grid[iv2 + 1][iu2 + 1], grid[iv2 + 1][iu2])
	KrFlora._add_open_vessel(st1, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.62, 0.0)), [0.0, 0.08, 0.16], [0.15, 0.12, 0.13], [Color.WHITE, Color.WHITE, Color.WHITE], 24)
	return KrFlora._commit_pair(st0, mat_sac, st1, mat_nozzle, true)


static func _build_camouflaged_pit_membrane_mesh(rad: float, mat: Material) -> ArrayMesh:
	var nu := 28
	var nv := 7
	var grid: Array[Array] = []
	for iv: int in range(nv + 1):
		var v := float(iv) / float(nv)
		var rr := v * rad
		# Slightly sagging organic litter-skin membrane (matte dark humus center -> mossy margin)
		var sag := -0.055 * (1.0 - v * v)
		var row: Array = []
		for iu: int in range(nu + 1):
			var th := float(iu % nu) / float(nu) * TAU
			var rip := 0.012 * sin(th * 5.0 + v * 4.0) * v
			var mottled := 0.55 + 0.35 * sin(th * 3.0 + v * 5.0) * cos(th * 4.0)
			var col := Color(0.42, 0.35, 0.24).lerp(Color(0.54, 0.62, 0.34), clampf(mottled * v, 0.0, 1.0))
			var p := Vector3(cos(th) * rr, sag + rip, sin(th) * rr)
			var nrm := Vector3(-cos(th) * 0.12 * v, 1.0, -sin(th) * 0.12 * v).normalized()
			row.append([p, nrm, Vector2(0.5 + 0.5 * cos(th) * v, 0.5 + 0.5 * sin(th) * v), col])
		grid.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iv2: int in range(nv):
		for iu2: int in range(nu):
			KrFlora._tri(st, grid[iv2][iu2], grid[iv2][iu2 + 1], grid[iv2 + 1][iu2])
			KrFlora._tri(st, grid[iv2][iu2 + 1], grid[iv2 + 1][iu2 + 1], grid[iv2 + 1][iu2])
	st.generate_tangents()
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


static func _build_sculpted_maneater_urn_mesh(mat_urn: Material, mat_wing: Material) -> ArrayMesh:
	var st_u := SurfaceTool.new()
	st_u.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_w := SurfaceTool.new()
	st_w.begin(Mesh.PRIMITIVE_TRIANGLES)

	# High-resolution (`36` radial x `24` vertical) Nepenthes rajah / truncata mega-urn with longitudinal ribbing
	var nu := 36
	var h_prof := [-0.06, 0.22, 0.55, 0.92, 1.32, 1.68, 1.94, 2.06]
	var r_prof := [0.40, 0.66, 0.75, 0.68, 0.57, 0.53, 0.55, 0.57]
	var c_prof := [
		Color(0.45, 0.42, 0.32), Color(0.66, 0.72, 0.48), Color(0.82, 0.86, 0.62),
		Color(0.88, 0.74, 0.58), Color(0.92, 0.62, 0.56), Color(0.95, 0.54, 0.52),
		Color(0.96, 0.52, 0.50), Color(0.88, 0.44, 0.46),
	]
	var h_sub: Array[float] = []
	var r_sub: Array[float] = []
	var c_sub: Array[Color] = []
	for i: int in range(h_prof.size() - 1):
		for s: int in range(3):
			var u := float(s) / 3.0
			var us := u * u * (3.0 - 2.0 * u)
			h_sub.append(lerpf(h_prof[i], h_prof[i + 1], u))
			r_sub.append(lerpf(r_prof[i], r_prof[i + 1], us))
			c_sub.append(c_prof[i].lerp(c_prof[i + 1], u))
	h_sub.append(2.06); r_sub.append(0.57); c_sub.append(c_prof[7])
	# Recessed dark hollow interior throat!
	h_sub.append(1.80); r_sub.append(0.48); c_sub.append(Color(0.24, 0.12, 0.12))
	h_sub.append(0.82); r_sub.append(0.46); c_sub.append(Color(0.05, 0.03, 0.02))

	var nv := h_sub.size()
	var grid: Array[Array] = []
	for iv: int in range(nv):
		var im := maxi(0, iv - 1)
		var ip := mini(nv - 1, iv + 1)
		var dh := h_sub[ip] - h_sub[im]
		var dr := r_sub[ip] - r_sub[im]
		var nr := dh
		var ny := -dr
		var nl := maxf(sqrt(nr * nr + ny * ny), 1e-5)
		nr /= nl; ny /= nl
		var row: Array = []
		for iu: int in range(nu + 1):
			var th := float(iu % nu) / float(nu) * TAU
			var rib := 1.0 + (0.028 * cos(th * 12.0) if iv <= nv - 3 else 0.0)
			var p := Vector3(sin(th) * r_sub[iv] * rib, h_sub[iv], cos(th) * r_sub[iv] * rib)
			var nrm := Vector3(sin(th) * nr, ny, cos(th) * nr).normalized()
			row.append([p, nrm, Vector2(float(iu) / float(nu) * 3.0, h_sub[iv] * 0.5), c_sub[iv]])
		grid.append(row)
	for iv2: int in range(nv - 1):
		for iu2: int in range(nu):
			KrFlora._tri(st_u, grid[iv2][iu2], grid[iv2 + 1][iu2], grid[iv2][iu2 + 1])
			KrFlora._tri(st_u, grid[iv2][iu2 + 1], grid[iv2 + 1][iu2], grid[iv2 + 1][iu2 + 1])

	# Twin swept ruffled ventral alae (frontal wings at `th = +-0.38 rad` around `+Z`) welded continuously into the urn wall!
	var n_wy := nv - 2
	for s_w: float in [-1.0, 1.0]:
		var th_w := s_w * 0.38
		var rad_dir := Vector3(sin(th_w), 0.0, cos(th_w))
		var lat_n := Vector3(cos(th_w) * s_w, 0.0, -sin(th_w) * s_w).normalized()
		var w_in: Array = []
		var w_out: Array = []
		for ivw: int in range(n_wy):
			var vw := float(ivw) / float(maxi(1, n_wy - 1))
			var env := sin(clampf(vw * 0.96 + 0.02, 0.0, 1.0) * PI)
			var ruffle := sin(vw * PI * 9.0) * 0.028 * env
			var p_wall := rad_dir * (r_sub[ivw] - 0.03) + Vector3(0.0, h_sub[ivw], 0.0)
			var p_edge := rad_dir * (r_sub[ivw] + 0.17 * env) + lat_n * ruffle + Vector3(0.0, h_sub[ivw], 0.0)
			w_in.append([p_wall, lat_n, Vector2(0.0, vw * 2.0), Color.WHITE])
			w_out.append([p_edge, (lat_n + rad_dir * 0.3).normalized(), Vector2(1.0, vw * 2.0), Color.WHITE])
			# Marginal cilia fringe teeth rooted along each ruffled wing!
			if ivw >= 2 and ivw <= n_wy - 3 and ivw % 2 == 0:
				var c0 := [p_edge - Vector3(0.0, 0.025, 0.0) - rad_dir * 0.02, lat_n, Vector2(0.8, vw), Color.WHITE]
				var c1 := [p_edge + Vector3(0.0, 0.025, 0.0) - rad_dir * 0.02, lat_n, Vector2(0.8, vw), Color.WHITE]
				var ct := [p_edge + rad_dir * (0.075 * env) + Vector3(0.0, 0.015, 0.0), lat_n, Vector2(1.0, vw), Color.WHITE]
				KrFlora._tri(st_w, c0, c1, ct)
		for ivw2: int in range(n_wy - 1):
			KrFlora._tri(st_w, w_in[ivw2], w_out[ivw2], w_in[ivw2 + 1])
			KrFlora._tri(st_w, w_out[ivw2], w_out[ivw2 + 1], w_in[ivw2 + 1])

	return KrFlora._commit_pair(st_u, mat_urn, st_w, mat_wing, true)


# ==============================================================================
# 2. SPAWNING, `KHazardWorld` REGISTRATION & AMBIENT BOG PREY ECOSYSTEM
# ==============================================================================

func bind_hazard_world(hazard_world: Variant) -> void:
	_hazard_world = hazard_world


func spawn_trap(
	parent: Node3D,
	sampler: RefCounted,
	species: String,
	wx: float,
	wz: float,
	yaw: float = 0.0,
	scale_k: float = 1.0,
	on_water: bool = false
) -> Node3D:
	if not CARNIVORE_CATALOG.has(species):
		return null
	var info: Dictionary = CARNIVORE_CATALOG[species]
	var gy: float = 0.0
	if sampler != null:
		var th := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		if on_water or species == "trappad":
			if not is_finite(wh) or wh < th + 0.08:
				return null
			gy = wh + 0.01
		else:
			if is_finite(wh) and wh > th + 0.04:
				return null
			gy = th - 0.02

	var rig := build_trap_rig(species)
	var root := rig["root"] as Node3D
	root.position = Vector3(wx, gy, wz)
	root.rotation.y = yaw
	root.scale = Vector3.ONE * scale_k
	parent.add_child(root)

	rig["info"] = info
	rig["pos"] = Vector3(wx, gy, wz)
	rig["scale_k"] = scale_k
	rig["state"] = TrapState.IDLE_LURE
	rig["timer"] = 0.0
	rig["anim_k"] = 0.0
	rig["phase"] = fmod(absf(wx * 0.53 + wz * 0.97) + float(_traps.size()) * 1.17, TAU)
	rig["target_dir"] = Vector3.FORWARD

	var hz_id := "kor_trap_%s_%d" % [species, _traps.size()]
	rig["hazard_id"] = hz_id
	if _hazard_world != null:
		var hz_set: Variant = _hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("add"):
			var trig_r := float(info["trigger_r"]) * scale_k
			var h_spec := {
				"kind": str(info["hazard_kind"]),
				"effects": (info["effects"] as Array).duplicate(true),
				"shape": {"type": "cyl", "r": trig_r, "y0": -0.6, "h": 3.2 if species == "gallows_vine" else 2.4},
				"move": (info["move"] as Dictionary).duplicate(true),
				"look": false,
			}
			if species == "punjipit":
				h_spec["stateFn"] = "KORONA.pitState"
				h_spec["trigger"] = {"by": "weight", "mass": 20.0, "reset": 120.0}
			var rec: Dictionary = KHazard.record(hz_id, Vector3(wx, gy, wz), h_spec, yaw)
			if species == "punjipit":
				rec["tags"] = {"trap": {"membrane": {"phase": rig["phase"]}}}
			hz_set.call("add", rec)
			_added_hazard_ids.append(hz_id)
			rig["hazard_rec"] = rec

	_traps.append(rig)
	species_counts[species] = int(species_counts.get(species, 0)) + 1
	return root


func spawn_ambient_prey(parent: Node3D, sampler: RefCounted, kind: String, wx: float, wz: float) -> Node3D:
	var gy := 0.0
	if sampler != null:
		var th := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		gy = maxf(th, wh + 0.02) if is_finite(wh) and wh > th else th
	var root := Node3D.new()
	root.name = ("KoronaPrey_" + kind).validate_node_name()
	var body_mat: Material = _mats["prey_skin"]
	var c_top := Color(0.28, 0.56, 0.22) if kind == "tepui_treefrog" else (Color(0.52, 0.36, 0.20) if kind == "mire_skink" else Color(0.32, 0.38, 0.18))
	var c_bel := Color(0.68, 0.66, 0.48)
	var is_skink := (kind == "mire_skink")
	var pr_st := [
		[Vector3(0.0, 0.045, 0.16), 0.008, 0.007, 0.006, c_top, c_bel],
		[Vector3(0.0, 0.055, 0.10), 0.048, 0.032, 0.026, c_top, c_bel],
		[Vector3(0.0, 0.062, 0.00), 0.068 if not is_skink else 0.046, 0.046, 0.040, c_top, c_bel],
		[Vector3(0.0, 0.050, -0.10), 0.044, 0.032, 0.028, c_top, c_bel],
		[Vector3(0.0, 0.028, -0.26 if is_skink else -0.14), 0.006, 0.006, 0.005, c_top, c_bel],
	]
	root.add_child(KrNativeFauna._loft_organic_body(pr_st, body_mat, 20, 2))
	for sgn: float in [-1.0, 1.0]:
		var ep := Vector3(sgn * 0.036, 0.080, 0.102)
		_el(root, Vector3.ONE * 0.014, ep, _mats["prey_eye"], Vector3.ZERO, 14)
		_el(root, Vector3.ONE * 0.007, ep + Vector3(sgn * 0.005, 0.002, 0.008), _mats["prey_pupil"], Vector3.ZERO, 12)
		KrNativeFauna._build_continuous_limb(root, [
			Vector3(sgn * 0.015, 0.052, 0.05),
			Vector3(sgn * 0.068, 0.030, 0.07),
			Vector3(sgn * 0.060, 0.002, 0.10),
		], [0.022, 0.015, 0.008], [c_top, c_top, c_bel], body_mat, 10, 2)
		KrNativeFauna._build_continuous_limb(root, [
			Vector3(sgn * 0.015, 0.052, -0.07),
			Vector3(sgn * 0.078, 0.048, -0.03),
			Vector3(sgn * 0.070, 0.002, -0.09),
		], [0.026, 0.018, 0.009], [c_top, c_top, c_bel], body_mat, 10, 2)
	root.position = Vector3(wx, gy, wz)
	parent.add_child(root)
	_prey.append({
		"node": root,
		"kind": kind,
		"home": Vector3(wx, gy, wz),
		"phase": float(_prey.size()) * 1.73,
		"captured_timer": 0.0,
	})
	return root


# ==============================================================================
# 3. LIVE PREDATORY FSM, ARTICULATED POSE EVALUATION & PREY/WALKER TRIGGERING
# ==============================================================================

func trigger_near(world_pos: Vector3, is_walker: bool = true) -> int:
	var fired := 0
	for rig: Dictionary in _traps:
		if int(rig["state"]) != TrapState.IDLE_LURE:
			continue
		var p: Vector3 = rig["pos"] as Vector3
		var r_trig: float = float((rig["info"] as Dictionary)["trigger_r"]) * float(rig["scale_k"])
		if Vector2(world_pos.x - p.x, world_pos.z - p.z).length() <= r_trig and absf(world_pos.y - p.y) <= 3.6:
			_fire_trap(rig, world_pos, is_walker)
			fired += 1
	return fired


func _fire_trap(rig: Dictionary, target_pos: Vector3, is_walker: bool) -> void:
	rig["state"] = TrapState.STRIKING
	rig["timer"] = 0.0
	var root := rig["root"] as Node3D
	if root != null:
		var local_d := (target_pos - root.global_position)
		local_d.y = 0.0
		if local_d.length_squared() > 1e-4:
			rig["target_dir"] = local_d.normalized()
	if is_walker:
		walker_triggers_count += 1
	else:
		captures_count += 1
	if str(rig["species"]) == "sporecannon":
		var puff := rig.get("puff") as CPUParticles3D
		if puff != null:
			puff.restart()
			puff.emitting = true
		if _hazard_world != null:
			var hz_set: Variant = _hazard_world.get("hazards")
			if hz_set != null and hz_set.has_method("add"):
				var t_now := float(hz_set.get("t"))
				var cloud_id := "%s_cloud_%d" % [str(rig["hazard_id"]), walker_triggers_count + captures_count]
				hz_set.call("add", KHazard.record(cloud_id, rig["pos"] as Vector3, {
					"kind": "poison",
					"effects": [{"effect": "blind", "dose": 1.6, "danger": 0.75}, {"effect": "poison", "dose": 2.2, "danger": 0.75}],
					"shape": {"type": "sphere", "r": 3.6},
					"until": t_now + 5.5,
					"look": false,
				}))


func step(dt: float, sampler: RefCounted, viewer_pos: Variant = null) -> void:
	_clock += dt

	for pr: Dictionary in _prey:
		var pn := pr["node"] as Node3D
		if pn == null or not is_instance_valid(pn):
			continue
		var cap_t := float(pr["captured_timer"])
		if cap_t > 0.0:
			cap_t -= dt
			pr["captured_timer"] = cap_t
			if cap_t <= 0.0:
				pn.visible = true
				pn.scale = Vector3.ONE
				pn.position = pr["home"] as Vector3
			continue
		var ph := float(pr["phase"])
		var ang := ph + _clock * 0.65
		var home: Vector3 = pr["home"] as Vector3
		var nx := home.x + cos(ang) * 4.2
		var nz := home.z + sin(ang * 1.4) * 3.6
		var ny := home.y + absf(sin(_clock * 4.5 + ph)) * 0.16
		if sampler != null:
			var th := float(sampler.call("terrain_h", nx, nz))
			var wh := float(sampler.call("water_h", nx, nz))
			ny = maxf(th, wh + 0.02) + absf(sin(_clock * 4.5 + ph)) * 0.14
		pn.position = Vector3(nx, ny, nz)
		pn.rotation.y = -ang
		for rig_p: Dictionary in _traps:
			if int(rig_p["state"]) == TrapState.IDLE_LURE:
				var tp_pos: Vector3 = rig_p["pos"] as Vector3
				var mr := float((rig_p["info"] as Dictionary)["trigger_r"]) * 0.75
				if Vector2(nx - tp_pos.x, nz - tp_pos.z).length() <= mr:
					_fire_trap(rig_p, pn.position, false)
					pn.position = tp_pos + Vector3(0.0, 0.18, 0.0)
					pn.scale = Vector3.ONE * 0.15
					pn.visible = false
					pr["captured_timer"] = 6.5
					break

	if viewer_pos is Vector3:
		trigger_near(viewer_pos as Vector3, true)

	for rig: Dictionary in _traps:
		var info: Dictionary = rig["info"]
		var st_i: int = int(rig["state"])
		var tmr: float = float(rig["timer"]) + dt
		rig["timer"] = tmr
		var k: float = float(rig["anim_k"])

		if st_i == TrapState.STRIKING:
			var dur_s := maxf(0.08, float(info["strike_s"]))
			k = clampf(tmr / dur_s, 0.0, 1.0)
			if tmr >= dur_s:
				rig["state"] = TrapState.HOLDING
				rig["timer"] = 0.0
				k = 1.0
		elif st_i == TrapState.HOLDING:
			k = 1.0
			if tmr >= float(info["hold_s"]):
				rig["state"] = TrapState.RESETTING
				rig["timer"] = 0.0
		elif st_i == TrapState.RESETTING:
			var dur_r := maxf(0.2, float(info["reset_s"]))
			k = 1.0 - clampf(tmr / dur_r, 0.0, 1.0)
			if tmr >= dur_r:
				rig["state"] = TrapState.IDLE_LURE
				rig["timer"] = 0.0
				k = 0.0
		else:
			k = 0.0

		rig["anim_k"] = k
		_pose_trap(rig, _clock + float(rig["phase"]), k)


static func _pose_trap(rig: Dictionary, t: float, k: float) -> void:
	var sp := str(rig["species"])
	var breath := sin(t * 1.8)

	match sp:
		"beartrap":
			var jaws: Array = rig.get("jaws", [])
			if jaws.size() == 2:
				(jaws[0] as Node3D).rotation_degrees.z = lerpf(14.0 + breath * 1.5, -62.0, k)
				(jaws[1] as Node3D).rotation_degrees.z = lerpf(-14.0 - breath * 1.5, 62.0, k)

		"trappad":
			var pjaws: Array = rig.get("jaws", [])
			if pjaws.size() == 2:
				(pjaws[0] as Node3D).rotation_degrees.z = lerpf(2.0 + breath * 1.2, -74.0, k)
				(pjaws[1] as Node3D).rotation_degrees.z = lerpf(-2.0 - breath * 1.2, 74.0, k)

		"groundstar":
			for lv: Variant in (rig.get("lobes", []) as Array):
				(lv as Node3D).rotation_degrees.x = lerpf(-3.0 + breath * 1.8, -68.0, k)

		"greatsundew":
			var idx := 0
			for pair_v: Variant in (rig.get("fronds", []) as Array):
				var pair := pair_v as Array
				var wv := sin(t * 1.3 + float(idx) * 0.7)
				(pair[0] as Node3D).rotation_degrees.x = lerpf(-34.0 + wv * 3.0, 18.0, k)
				(pair[1] as Node3D).rotation_degrees.x = lerpf(46.0 + wv * 4.0, 92.0, k)
				idx += 1

		"snareflower":
			for nv: Variant in (rig.get("nooses", []) as Array):
				var np := nv as Node3D
				np.rotation_degrees.x = lerpf(0.0, -72.0, k)
				np.scale.z = lerpf(1.0, 0.42, k)

		"sporecannon":
			var s_idx := 0
			for sv: Variant in (rig.get("sacs", []) as Array):
				var sp_n := sv as Node3D
				var swell := 1.0 + 0.06 * sin(t * 2.6 + float(s_idx)) + 0.22 * sin(k * PI)
				sp_n.scale = Vector3(swell, 1.0 - 0.14 * k, swell)
				s_idx += 1

		"numbthorn":
			var hp := rig.get("head_piv") as Node3D
			if hp != null:
				hp.rotation_degrees.x = lerpf(32.0 + breath * 3.0, 58.0, k)
			for pv: Variant in (rig.get("petals", []) as Array):
				(pv as Node3D).rotation_degrees.x = lerpf(0.0, 34.0, k)
			var t_chain: Array = rig.get("tongue", [])
			for ti: int in range(t_chain.size()):
				var tn := t_chain[ti] as Node3D
				var rest_x := -42.0 if ti < 2 else 54.0
				tn.rotation_degrees.x = lerpf(rest_x + sin(t * 2.2 + float(ti)) * 5.0, 6.0, k)

		"gallows_vine":
			var bell := rig.get("bell") as Node3D
			if bell != null:
				bell.position.y = 3.35 + sin(t * 1.2) * 0.05
			for st_v: Variant in (rig.get("strands", []) as Array):
				var sn := st_v as Node3D
				sn.scale.y = lerpf(1.0, 0.38, k)
				sn.rotation_degrees.x = lerpf(sin(t * 1.6) * 3.5, -24.0, k)

		"coiltendril":
			var whips: Array = rig.get("whips", [])
			for wi: int in range(whips.size()):
				var chain: Array = whips[wi]
				for bi: int in range(chain.size()):
					var bn := chain[bi] as Node3D
					var slither := sin(t * 2.0 + float(wi) * 2.1 + float(bi) * 0.9) * 14.0
					bn.rotation_degrees.y = lerpf(slither, 38.0, k)
					bn.rotation_degrees.x = lerpf(4.0, -28.0 - float(bi) * 12.0, k)

		"punjipit":
			var intact := rig.get("intact") as Node3D
			if intact != null:
				intact.visible = (k < 0.18)
			for fv: Variant in (rig.get("flaps", []) as Array):
				var fn := fv as Node3D
				fn.visible = (k >= 0.18)
				fn.rotation_degrees.x = lerpf(0.0, 48.0, k)

		"maneater":
			var lid := rig.get("lid_piv") as Node3D
			if lid != null:
				lid.rotation_degrees.x = lerpf(-52.0 + breath * 2.2, 4.0, k)


static func evaluate_spectrum_summary() -> Dictionary:
	var by_tier: Dictionary = {1: [], 2: [], 3: [], 4: []}
	for k1: String in KrFlora.SPECIES_META.keys():
		var m1: Dictionary = KrFlora.SPECIES_META[k1]
		if bool(m1.get("carnivore", false)):
			var t1 := int(m1.get("tier", 1))
			(by_tier[t1] as Array).append(k1)
	for k2: String in CARNIVORE_CATALOG.keys():
		var t2 := int((CARNIVORE_CATALOG[k2] as Dictionary).get("threat_tier", 2))
		(by_tier[t2] as Array).append(k2)
	return by_tier
