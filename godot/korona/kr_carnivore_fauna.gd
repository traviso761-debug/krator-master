extends RefCounted
## Stationary-"Fauna" Articulated 3D Carnivorous Flora, Live `KHazardWorld` Trap Mechanics,
## Ambient Prey Capture Loop & `KCombatBestiary.flora` Integration for Korona
## (`godot/korona/kr_carnivore_fauna.gd`).
##
## Models all 11 Tier 2-4 active predatory traps from the ground up as multi-pivot 1K-PBR `Node3D`
## actors (zero flat 2D cards, zero stiff single-cylinder rods, zero detached teeth) across a
## 4-state predatory FSM:
##   `IDLE_LURE` (0) -> `STRIKING` (1) -> `HOLDING` (2) -> `RESETTING` (3)

const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KrFlora := preload("res://korona/kr_flora.gd")

enum TrapState { IDLE_LURE = 0, STRIKING = 1, HOLDING = 2, RESETTING = 3 }

## Complete Tier 2-4 Stationary-Fauna Predatory Carnivore Catalog (`threat_tier` 2..4; Tier 1 passive
## insect/frog traps live in `KrFlora.SPECIES_META` as 5-stage 3D MultiMesh cohorts).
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
		"notes": "Two metre-wide concave bivalve jaws with 18 interlocking chitin fangs that snap shut to the bone in 0.2 s.",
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
		"notes": "Leaning 2.2 m stalk with 5 tiger-orange petals and a coiled 4-segment barbed stinger-tongue; milked with chitin tongs for dart venom and surgical anesthetic.",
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
		"notes": "Leaf-litter-camouflaged skin membrane stretched over a buried acid pitcher lined with 8 inward-angled bone-hard leaf spikes (`KORONA.pitState`).",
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
		"notes": "2.8 m blood-mottled tower-urn with bioluminescent peristome collar, stalked scent-lure flower, and heavy slamming operculum lid; farmed in staked milking pens for enzymes and pitcher-chitin armor.",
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


static func all_species_keys() -> PackedStringArray:
	var out := PackedStringArray()
	for k: String in CARNIVORE_CATALOG.keys():
		out.append(k)
	return out


static func combat_spec(species: String) -> Dictionary:
	if not CARNIVORE_CATALOG.has(species):
		return {}
	return KCombatBestiary.flora(species)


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


func ensure_materials(repo_root: String, tex_fn: Callable) -> void:
	if not _mats.is_empty():
		return
	var lib := repo_root + "/core/materials/library/"
	var flora_m := KrFlora.make_materials(repo_root, tex_fn)
	_mats["peristome_lure"] = flora_m["peristome_cyan_lure"]
	_mats["lacefan_lure"] = flora_m["lacefan_shelf"]
	_mats["mucilage_dew"] = flora_m["mucilage_dew"]

	_mats["jaw_green"] = OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.24, 0.48, 0.16), 0.42, 0.02, Vector3(2.2, 2.2, 2.2), false)
	var gullet := OhSereneFauna.make_pbr(lib + "bark.flesh.red", tex_fn, Color(0.72, 0.08, 0.14), 0.16, 0.04, Vector3(2.4, 2.4, 2.4), false)
	gullet.clearcoat_enabled = true
	gullet.clearcoat_roughness = 0.06
	_mats["gullet_crimson"] = gullet

	var fang := OhSereneFauna.make_pbr(lib + "organic.chitin", tex_fn, Color(0.94, 0.90, 0.80), 0.24, 0.06, Vector3(2.4, 2.4, 2.4), false)
	fang.clearcoat_enabled = true
	fang.clearcoat_roughness = 0.10
	_mats["chitin_fang"] = fang

	_mats["urn_mottled"] = OhSereneFauna.make_pbr(lib + "bark.scales.hooked", tex_fn, Color(0.32, 0.44, 0.18), 0.32, 0.04, Vector3(1.8, 2.2, 1.8), false)
	_mats["urn_wing"] = OhSereneFauna.make_pbr(lib + "bark.frill.ribbed", tex_fn, Color(0.62, 0.14, 0.16), 0.36, 0.04, Vector3(2.2, 2.2, 2.2), false)
	_mats["tendril_banded"] = OhSereneFauna.make_pbr(lib + "bark.scales.hooked", tex_fn, Color(0.46, 0.56, 0.16), 0.38, 0.03, Vector3(1.6, 2.8, 1.6), false)
	_mats["petal_tiger"] = OhSereneFauna.make_pbr(lib + "bark.frill.ribbed", tex_fn, Color(0.96, 0.42, 0.08), 0.36, 0.04, Vector3(2.4, 2.4, 2.4), false)
	_mats["calyx_pink"] = OhSereneFauna.make_pbr(lib + "bark.flesh.red", tex_fn, Color(0.90, 0.18, 0.46), 0.28, 0.04, Vector3(2.4, 2.4, 2.4), false)
	_mats["spore_violet"] = OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.54, 0.22, 0.68), 0.52, 0.04, Vector3(2.4, 2.4, 2.4), false)
	_mats["peat_collar"] = OhSereneFauna.make_pbr(lib + "bark.mossy", tex_fn, Color(0.14, 0.15, 0.09), 0.92, 0.0, Vector3(1.8, 1.8, 1.8), false)
	_mats["pit_membrane"] = OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.28, 0.24, 0.15), 0.74, 0.0, Vector3(2.2, 2.2, 2.2), false)

	var acid := StandardMaterial3D.new()
	acid.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	acid.albedo_color = Color(0.38, 0.52, 0.10, 0.86)
	acid.roughness = 0.06
	acid.clearcoat_enabled = true
	acid.clearcoat_roughness = 0.04
	_mats["digestive_acid"] = acid

	# Glossy 3D corneal eyes for ambient bog prey (`roughness = 0.032, clearcoat = 1.0`)
	var eye_g := StandardMaterial3D.new()
	eye_g.albedo_color = Color(0.86, 0.64, 0.14)
	eye_g.roughness = 0.032
	eye_g.clearcoat_enabled = true
	eye_g.clearcoat_roughness = 0.02
	_mats["prey_eye"] = eye_g

	var eye_p := StandardMaterial3D.new()
	eye_p.albedo_color = Color(0.02, 0.02, 0.03)
	eye_p.roughness = 0.02
	eye_p.clearcoat_enabled = true
	eye_p.clearcoat_roughness = 0.015
	_mats["prey_pupil"] = eye_p

	# Shaded zero-night-glow vertex-lit particle material for Spore-Cannon bursts
	var sp_part := StandardMaterial3D.new()
	sp_part.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	sp_part.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sp_part.billboard_keep_scale = true
	sp_part.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sp_part.albedo_color = Color(0.68, 0.32, 0.84, 0.62)
	sp_part.roughness = 0.92
	_mats["spore_puff_mat"] = sp_part


static func _el(parent: Node3D, radii: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, segs: int = 12) -> MeshInstance3D:
	return OhSereneFauna._add_ellipsoid(parent, radii, pos, mat, rot_deg, segs)


static func _tp(parent: Node3D, r_bot: float, r_top: float, h: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, segs: int = 10) -> MeshInstance3D:
	return OhSereneFauna._add_taper(parent, r_bot, r_top, h, pos, mat, rot_deg, segs)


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
			# Basal petiole rosette + muscular midrib hinge + twin sculpted 3D concave bivalve jaws w/ 18 interlocking chitin fangs!
			for bi: int in range(6):
				var ba := float(bi) / 6.0 * TAU
				_el(root, Vector3(0.18, 0.035, 0.42), Vector3(sin(ba) * 0.44, 0.03, cos(ba) * 0.44), _mats["jaw_green"], Vector3(0.0, rad_to_deg(ba), 0.0), 10)
			_el(root, Vector3(0.14, 0.09, 0.62), Vector3(0.0, 0.07, 0.0), _mats["jaw_green"], Vector3.ZERO, 12)
			var jaws: Array[Node3D] = []
			for sgn: float in [-1.0, 1.0]:
				var jp := Node3D.new()
				jp.name = "LobeL" if sgn < 0.0 else "LobeR"
				jp.position = Vector3(sgn * 0.06, 0.09, 0.0)
				jp.rotation_degrees.z = -sgn * 14.0 # cocked flat open!
				root.add_child(jp)
				# Outer green muscular shell + inner glossy crimson digestive pad
				_el(jp, Vector3(0.46, 0.055, 0.64), Vector3(sgn * 0.44, 0.02, 0.0), _mats["jaw_green"], Vector3(0.0, 0.0, sgn * 8.0), 14)
				_el(jp, Vector3(0.40, 0.042, 0.56), Vector3(sgn * 0.42, 0.052, 0.0), _mats["gullet_crimson"], Vector3(0.0, 0.0, sgn * 8.0), 14)
				# 3 sensitive trigger bristles inside each lobe
				for ti: int in range(3):
					_tp(jp, 0.012, 0.002, 0.16, Vector3(sgn * (0.32 + float(ti % 2) * 0.12), 0.13, -0.22 + float(ti) * 0.22), _mats["gullet_crimson"])
				# 9 curved marginal chitin fangs along the jaw rim that interlock when shut!
				for fi: int in range(9):
					var fz := lerpf(-0.52, 0.52, float(fi) / 8.0)
					var fx := sgn * (0.84 - 0.18 * (fz * fz / 0.28))
					_tp(jp, 0.026, 0.004, 0.28, Vector3(fx, 0.13, fz), _mats["chitin_fang"], Vector3(0.0, 0.0, sgn * 36.0), 7)
				jaws.append(jp)
			rig["jaws"] = jaws

		"groundstar":
			# Sunken wet crimson central gullet + 6 thick radial muscular starfish jaw-lobes edged with hooked white fangs!
			_el(root, Vector3(0.36, 0.08, 0.36), Vector3(0.0, 0.05, 0.0), _mats["peat_collar"], Vector3.ZERO, 12)
			_el(root, Vector3(0.26, 0.06, 0.26), Vector3(0.0, 0.08, 0.0), _mats["gullet_crimson"], Vector3.ZERO, 12)
			var lobes: Array[Node3D] = []
			for li: int in range(6):
				var la := float(li) / 6.0 * TAU
				var lp := Node3D.new()
				lp.position = Vector3(sin(la) * 0.22, 0.07, cos(la) * 0.22)
				lp.rotation.y = la
				root.add_child(lp)
				_el(lp, Vector3(0.20, 0.055, 0.46), Vector3(0.0, 0.02, 0.42), _mats["gullet_crimson"], Vector3(-4.0, 0.0, 0.0), 12)
				_el(lp, Vector3(0.16, 0.040, 0.42), Vector3(0.0, -0.01, 0.42), _mats["urn_wing"], Vector3.ZERO, 10)
				for ti2: int in range(5):
					var u_t := float(ti2 + 1) / 5.5
					for s_t: float in [-1.0, 1.0]:
						_tp(lp, 0.018, 0.003, 0.14, Vector3(s_t * 0.15 * (1.15 - u_t * 0.5), 0.08, u_t * 0.78), _mats["chitin_fang"], Vector3(-24.0, 0.0, s_t * 22.0), 6)
				lobes.append(lp)
			rig["lobes"] = lobes

		"trappad":
			# Unified 3D floating Victoria trap-pad: twin hinged half-pads (`JawL/R`) carrying upturned rim, central gullet & 24 fangs TOGETHER!
			var pad_jaws: Array[Node3D] = []
			for sgn_p: float in [-1.0, 1.0]:
				var pj := Node3D.new()
				pj.position = Vector3(sgn_p * 0.04, 0.03, 0.0)
				root.add_child(pj)
				# Thick buoyant half-disc + crimson inner maw half
				_el(pj, Vector3(0.92, 0.045, 1.68), Vector3(sgn_p * 0.88, 0.02, 0.0), _mats["jaw_green"], Vector3.ZERO, 16)
				_el(pj, Vector3(0.42, 0.052, 0.76), Vector3(sgn_p * 0.40, 0.04, 0.0), _mats["gullet_crimson"], Vector3.ZERO, 12)
				# Upturned rim segments + attached marginal bone-white fangs (never detach during fold!)
				for ri: int in range(11):
					var ang_r := lerpf(-PI * 0.46, PI * 0.46, float(ri) / 10.0)
					var rx := sgn_p * cos(ang_r) * 1.72
					var rz := sin(ang_r) * 1.66
					_el(pj, Vector3(0.12, 0.14, 0.24), Vector3(rx, 0.11, rz), _mats["urn_wing"], Vector3(0.0, -sgn_p * rad_to_deg(ang_r), 0.0), 8)
					_tp(pj, 0.034, 0.005, 0.30, Vector3(rx, 0.24, rz), _mats["chitin_fang"], Vector3(0.0, 0.0, sgn_p * 28.0), 7)
				pad_jaws.append(pj)
			rig["jaws"] = pad_jaws

		"greatsundew":
			# Ribbed trunk-corm + 9 two-joint arched fronds studded with crimson mucilage tentacles & refractive dew globes!
			_tp(root, 0.28, 0.20, 0.52, Vector3(0.0, 0.22, 0.0), _mats["peat_collar"], Vector3.ZERO, 10)
			var fronds: Array[Array] = []
			for fi2: int in range(9):
				var fa2 := float(fi2) / 9.0 * TAU
				var j0 := Node3D.new()
				j0.position = Vector3(sin(fa2) * 0.16, 0.44, cos(fa2) * 0.16)
				j0.rotation.y = fa2
				j0.rotation_degrees.x = -34.0
				root.add_child(j0)
				_tp(j0, 0.065, 0.045, 0.92, Vector3(0.0, 0.46, 0.0), _mats["jaw_green"], Vector3.ZERO, 8)
				var j1 := Node3D.new()
				j1.position = Vector3(0.0, 0.90, 0.0)
				j1.rotation_degrees.x = 46.0
				j0.add_child(j1)
				_tp(j1, 0.045, 0.016, 0.96, Vector3(0.0, 0.48, 0.0), _mats["urn_wing"], Vector3.ZERO, 8)
				for gi: int in range(6):
					var gy := 0.14 + float(gi) * 0.14
					for gs: float in [-1.0, 1.0]:
						_tp(j1, 0.010, 0.004, 0.14, Vector3(gs * 0.08, gy, 0.04), _mats["gullet_crimson"], Vector3(26.0, 0.0, -gs * 48.0), 5)
						_el(j1, Vector3.ONE * 0.034, Vector3(gs * 0.15, gy + 0.04, 0.08), _mats["mucilage_dew"], Vector3.ZERO, 8)
				fronds.append([j0, j1])
			rig["fronds"] = fronds

		"snareflower":
			# Carrion-maroon corm & 4 fleshy petals + 5 articulated noose-arms laid out across the trail!
			_el(root, Vector3(0.28, 0.22, 0.28), Vector3(0.0, 0.16, 0.0), _mats["urn_wing"], Vector3.ZERO, 12)
			_el(root, Vector3(0.18, 0.14, 0.18), Vector3(0.0, 0.30, 0.0), _mats["peristome_lure"], Vector3.ZERO, 10)
			for pi: int in range(4):
				var pa := float(pi) / 4.0 * TAU + 0.4
				_el(root, Vector3(0.18, 0.05, 0.34), Vector3(sin(pa) * 0.28, 0.32, cos(pa) * 0.28), _mats["gullet_crimson"], Vector3(-24.0, rad_to_deg(pa), 0.0), 10)
			var nooses: Array[Node3D] = []
			for ni: int in range(5):
				var na := float(ni) / 5.0 * TAU
				var np := Node3D.new()
				np.position = Vector3(sin(na) * 0.18, 0.14, cos(na) * 0.18)
				np.rotation.y = na
				root.add_child(np)
				_tp(np, 0.032, 0.020, 0.72, Vector3(0.0, 0.02, 0.36), _mats["tendril_banded"], Vector3(86.0, 0.0, 0.0), 7)
				# Terminal cinching noose ring
				for ri2: int in range(6):
					var ra := float(ri2) / 6.0 * TAU
					_el(np, Vector3(0.024, 0.022, 0.11), Vector3(sin(ra) * 0.18, 0.04, 0.86 + cos(ra) * 0.18), _mats["gullet_crimson"], Vector3(0.0, rad_to_deg(ra) + 90.0, 0.0), 6)
				nooses.append(np)
			rig["nooses"] = nooses

		"sporecannon":
			# Trio of pleated violet-and-tiger blister-puff mortars + shaded zero-night-glow CPUParticles3D burst!
			_el(root, Vector3(0.46, 0.12, 0.46), Vector3(0.0, 0.06, 0.0), _mats["peat_collar"], Vector3.ZERO, 12)
			var sacs: Array[Node3D] = []
			var sac_offs := [Vector3(0.0, 0.08, 0.04), Vector3(-0.26, 0.06, -0.18), Vector3(0.24, 0.06, -0.14)]
			var sac_scs := [1.0, 0.78, 0.84]
			for si: int in range(3):
				var sp_piv := Node3D.new()
				sp_piv.position = sac_offs[si]
				sp_piv.scale = Vector3.ONE * float(sac_scs[si])
				root.add_child(sp_piv)
				_el(sp_piv, Vector3(0.28, 0.36, 0.28), Vector3(0.0, 0.30, 0.0), _mats["spore_violet"], Vector3.ZERO, 14)
				_tp(sp_piv, 0.16, 0.11, 0.22, Vector3(0.0, 0.64, 0.0), _mats["petal_tiger"], Vector3.ZERO, 10)
				_el(sp_piv, Vector3(0.11, 0.04, 0.11), Vector3(0.0, 0.74, 0.0), _mats["gullet_crimson"], Vector3.ZERO, 10)
				sacs.append(sp_piv)
			var puff := CPUParticles3D.new()
			puff.name = "SporeBurstParticles"
			puff.position = Vector3(0.0, 0.82, 0.0)
			puff.emitting = false
			puff.one_shot = true
			puff.explosiveness = 0.86
			puff.amount = 28
			puff.lifetime = 2.2
			var qm := QuadMesh.new()
			qm.size = Vector2(0.42, 0.42)
			qm.material = _mats["spore_puff_mat"]
			puff.mesh = qm
			puff.direction = Vector3.UP
			puff.spread = 52.0
			puff.initial_velocity_min = 1.6
			puff.initial_velocity_max = 3.4
			puff.gravity = Vector3(0.0, -0.35, 0.0)
			root.add_child(puff)
			rig["sacs"] = sacs
			rig["puff"] = puff

		"numbthorn":
			# Jumanji Venomous Lash-Flower: ribbed basal foliage, leaning segmented stalk, 5 ruffled 3D orange petals & 4-bone barbed whip-tongue!
			for li2: int in range(6):
				var la2 := float(li2) / 6.0 * TAU
				_el(root, Vector3(0.18, 0.04, 0.52), Vector3(sin(la2) * 0.46, 0.08, cos(la2) * 0.46), _mats["jaw_green"], Vector3(-12.0, rad_to_deg(la2), 0.0), 10)
			_tp(root, 0.14, 0.10, 0.95, Vector3(0.0, 0.46, 0.08), _mats["jaw_green"], Vector3(12.0, 0.0, 0.0), 10)
			var stalk_top := Node3D.new()
			stalk_top.position = Vector3(0.0, 0.90, 0.18)
			root.add_child(stalk_top)
			_tp(stalk_top, 0.10, 0.085, 0.86, Vector3(0.0, 0.42, 0.14), _mats["jaw_green"], Vector3(20.0, 0.0, 0.0), 10)
			var head_piv := Node3D.new()
			head_piv.position = Vector3(0.0, 0.82, 0.30)
			head_piv.rotation_degrees.x = 32.0
			stalk_top.add_child(head_piv)
			_el(head_piv, Vector3(0.22, 0.24, 0.26), Vector3.ZERO, _mats["calyx_pink"], Vector3.ZERO, 12)
			var petals: Array[Node3D] = []
			for pi2: int in range(5):
				var pa2 := float(pi2) / 5.0 * TAU
				var pp := Node3D.new()
				pp.position = Vector3(sin(pa2) * 0.16, cos(pa2) * 0.16, 0.12)
				pp.rotation.z = -pa2
				head_piv.add_child(pp)
				_el(pp, Vector3(0.18, 0.46, 0.045), Vector3(0.0, 0.38, 0.08), _mats["petal_tiger"], Vector3(-28.0, 0.0, 0.0), 12)
				petals.append(pp)
			# 4-segment articulated barbed venom stinger-tongue
			var tongue_chain: Array[Node3D] = []
			var cur_p: Node3D = head_piv
			var seg_len := 0.44
			for ti3: int in range(4):
				var tp_n := Node3D.new()
				tp_n.position = Vector3(0.0, 0.0, 0.16 if ti3 == 0 else seg_len)
				cur_p.add_child(tp_n)
				var r0 := lerpf(0.048, 0.018, float(ti3) / 4.0)
				var r1 := lerpf(0.048, 0.012, float(ti3 + 1) / 4.0)
				_tp(tp_n, r0, r1, seg_len, Vector3(0.0, 0.0, seg_len * 0.5), _mats["calyx_pink"], Vector3(90.0, 0.0, 0.0), 8)
				if ti3 == 3:
					# Crimson barbed venom stinger tip!
					_tp(tp_n, 0.042, 0.003, 0.24, Vector3(0.0, 0.0, seg_len + 0.10), _mats["gullet_crimson"], Vector3(90.0, 0.0, 0.0), 7)
				tongue_chain.append(tp_n)
				cur_p = tp_n
			rig["head_piv"] = head_piv
			rig["petals"] = petals
			rig["tongue"] = tongue_chain

		"gallows_vine":
			# Overhead suspended sky-pitcher digestive bell (`y = +3.35 m`) trailing 6 sticky dew-beaded drop-noose filaments!
			var bell := Node3D.new()
			bell.position = Vector3(0.0, 3.35, 0.0)
			root.add_child(bell)
			_tp(bell, 0.045, 0.055, 1.4, Vector3(0.0, 0.95, 0.0), _mats["tendril_banded"], Vector3.ZERO, 7)
			_el(bell, Vector3(0.42, 0.58, 0.42), Vector3(0.0, 0.12, 0.0), _mats["urn_mottled"], Vector3.ZERO, 14)
			_el(bell, Vector3(0.46, 0.11, 0.46), Vector3(0.0, -0.38, 0.0), _mats["peristome_lure"], Vector3.ZERO, 14)
			var strands: Array[Node3D] = []
			for si2: int in range(6):
				var sa2 := float(si2) / 6.0 * TAU
				var sp_n := Node3D.new()
				sp_n.position = Vector3(sin(sa2) * 0.34, -0.40, cos(sa2) * 0.34)
				bell.add_child(sp_n)
				_tp(sp_n, 0.018, 0.010, 2.35, Vector3(0.0, -1.17, 0.0), _mats["gullet_crimson"], Vector3.ZERO, 6)
				for di: int in range(4):
					_el(sp_n, Vector3.ONE * 0.048, Vector3(0.0, -0.45 - float(di) * 0.52, 0.0), _mats["mucilage_dew"], Vector3.ZERO, 8)
				strands.append(sp_n)
			rig["bell"] = bell
			rig["strands"] = strands

		"coiltendril":
			# Rooted warty banded corm-maw + 3 articulated 4-bone barbed muscular constrictor tentacles (zero stiff rods!)
			_el(root, Vector3(0.54, 0.26, 0.54), Vector3(0.0, 0.14, 0.0), _mats["peat_collar"], Vector3.ZERO, 14)
			_el(root, Vector3(0.34, 0.18, 0.34), Vector3(0.0, 0.26, 0.0), _mats["gullet_crimson"], Vector3.ZERO, 12)
			for fi3: int in range(8):
				var fa3 := float(fi3) / 8.0 * TAU
				_tp(root, 0.028, 0.004, 0.20, Vector3(sin(fa3) * 0.28, 0.34, cos(fa3) * 0.28), _mats["chitin_fang"], Vector3(-24.0, rad_to_deg(fa3), 0.0), 6)
			var whips: Array[Array] = []
			for wi: int in range(3):
				var wa := float(wi) / 3.0 * TAU + 0.25
				var chain: Array[Node3D] = []
				var p_cur: Node3D = root
				var slen := 0.78
				for bi2: int in range(4):
					var bp := Node3D.new()
					if bi2 == 0:
						bp.position = Vector3(sin(wa) * 0.36, 0.18, cos(wa) * 0.36)
						bp.rotation.y = wa
					else:
						bp.position = Vector3(0.0, 0.0, slen)
					p_cur.add_child(bp)
					var rb0 := lerpf(0.13, 0.032, float(bi2) / 4.0)
					var rb1 := lerpf(0.13, 0.014, float(bi2 + 1) / 4.0)
					_tp(bp, rb0, rb1, slen, Vector3(0.0, 0.0, slen * 0.5), _mats["tendril_banded"], Vector3(90.0, 0.0, 0.0), 9)
					_tp(bp, 0.022, 0.003, 0.14, Vector3(0.0, rb0 * 0.85, slen * 0.55), _mats["chitin_fang"], Vector3(-25.0, 0.0, 0.0), 6)
					chain.append(bp)
					p_cur = bp
				whips.append(chain)
			rig["whips"] = whips

		"punjipit":
			# Elevated mossy black-peat collar (`+0.46 m`) housing a real recessed 3D acid shaft + 8 inward bone spikes,
			# spanned by `IntactMembrane` that rips into 4 drooping triangular `TornFlaps`!
			for ci: int in range(12):
				var ca := float(ci) / 12.0 * TAU
				_el(root, Vector3(0.36, 0.26, 0.28), Vector3(sin(ca) * 0.82, 0.18, cos(ca) * 0.82), _mats["peat_collar"], Vector3(0.0, rad_to_deg(ca), 0.0), 10)
				_el(root, Vector3(0.22, 0.10, 0.16), Vector3(sin(ca) * 0.68, 0.42, cos(ca) * 0.68), _mats["peristome_lure"], Vector3(0.0, rad_to_deg(ca), 0.0), 8)
			# Dark inner digestive basin + olive-amber acid pool + 8 inward-angled bone-white leaf spikes!
			_el(root, Vector3(0.66, 0.04, 0.66), Vector3(0.0, 0.06, 0.0), _mats["digestive_acid"], Vector3.ZERO, 14)
			for si3: int in range(8):
				var sa3 := float(si3) / 8.0 * TAU + 0.2
				_tp(root, 0.036, 0.004, 0.46, Vector3(sin(sa3) * 0.52, 0.24, cos(sa3) * 0.52), _mats["chitin_fang"], Vector3(-54.0, rad_to_deg(sa3) + 180.0, 0.0), 7)
			var intact := _el(root, Vector3(0.68, 0.025, 0.68), Vector3(0.0, 0.42, 0.0), _mats["pit_membrane"], Vector3.ZERO, 14)
			intact.name = "IntactMembrane"
			var flaps: Array[Node3D] = []
			for fi4: int in range(4):
				var fa4 := float(fi4) / 4.0 * TAU
				var fp := Node3D.new()
				fp.position = Vector3(sin(fa4) * 0.66, 0.42, cos(fa4) * 0.66)
				fp.rotation.y = fa4 + PI
				fp.visible = false
				root.add_child(fp)
				_el(fp, Vector3(0.28, 0.022, 0.32), Vector3(0.0, -0.02, 0.28), _mats["pit_membrane"], Vector3(58.0, 0.0, 0.0), 8)
				flaps.append(fp)
			rig["intact"] = intact
			rig["flaps"] = flaps

		_: # "maneater" — Apex 2.7 m Man-Eater Mega-Pitcher w/ night-glowing peristome, hinged operculum lid & stalked 3D lure flower!
			for ri3: int in range(5):
				var ra3 := float(ri3) / 5.0 * TAU
				_tp(root, 0.14, 0.05, 0.68, Vector3(sin(ra3) * 0.56, 0.26, cos(ra3) * 0.56), _mats["peat_collar"], Vector3(-42.0, rad_to_deg(ra3), 0.0), 7)
			# Sculpted hollow mega-urn (outer mottled vessel + translucent enzyme meniscus + twin fringed ventral alae wings)
			var st_u := SurfaceTool.new()
			st_u.begin(Mesh.PRIMITIVE_TRIANGLES)
			KrFlora._add_open_vessel(st_u, Transform3D.IDENTITY, [0.0, 0.45, 1.05, 1.65, 2.05], [0.46, 0.72, 0.62, 0.54, 0.58], [
				Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE
			], 16)
			st_u.generate_tangents()
			var urn_mi := MeshInstance3D.new()
			urn_mi.mesh = st_u.commit()
			urn_mi.material_override = _mats["urn_mottled"]
			root.add_child(urn_mi)
			_el(root, Vector3(0.50, 0.03, 0.50), Vector3(0.0, 0.85, 0.0), _mats["digestive_acid"], Vector3.ZERO, 14)
			for s_w: float in [-1.0, 1.0]:
				_el(root, Vector3(0.04, 0.72, 0.16), Vector3(s_w * 0.24, 1.12, 0.62), _mats["urn_wing"], Vector3.ZERO, 10)
			# Thick rolled night-bioluminescent peristome torus + downward throat spines
			for pi3: int in range(14):
				var pa3 := float(pi3) / 14.0 * TAU
				_el(root, Vector3(0.14, 0.11, 0.18), Vector3(sin(pa3) * 0.58, 2.06, cos(pa3) * 0.58), _mats["peristome_lure"], Vector3(0.0, rad_to_deg(pa3), 0.0), 8)
				if pi3 % 2 == 0:
					_tp(root, 0.022, 0.003, 0.22, Vector3(sin(pa3) * 0.50, 1.94, cos(pa3) * 0.50), _mats["chitin_fang"], Vector3(135.0, rad_to_deg(pa3), 0.0), 6)
			# Hinged veined 3D operculum lid (`LidPivot`)
			var lid_piv := Node3D.new()
			lid_piv.name = "LidPivot"
			lid_piv.position = Vector3(0.0, 2.12, -0.56)
			lid_piv.rotation_degrees.x = -52.0 # open over mouth!
			root.add_child(lid_piv)
			_tp(lid_piv, 0.10, 0.07, 0.28, Vector3(0.0, 0.12, 0.04), _mats["urn_wing"], Vector3(18.0, 0.0, 0.0), 8)
			_el(lid_piv, Vector3(0.58, 0.08, 0.62), Vector3(0.0, 0.24, 0.56), _mats["urn_wing"], Vector3(6.0, 0.0, 0.0), 14)
			# Separate stalked 3D carrion-scent lure blossom beside the mouth!
			_tp(root, 0.045, 0.025, 1.85, Vector3(0.86, 0.90, 0.36), _mats["tendril_banded"], Vector3(-10.0, 0.0, -14.0), 7)
			_el(root, Vector3(0.22, 0.14, 0.22), Vector3(1.08, 1.82, 0.50), _mats["calyx_pink"], Vector3.ZERO, 12)
			_el(root, Vector3(0.12, 0.16, 0.12), Vector3(1.08, 1.92, 0.50), _mats["lacefan_lure"], Vector3.ZERO, 10)
			rig["lid_piv"] = lid_piv

	_tag_meshes_for_inspector(root, species, info)
	return rig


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
	rig["anim_k"] = 0.0 # 0.0 = cocked/open, 1.0 = snapped/constricted
	rig["phase"] = fmod(absf(wx * 0.53 + wz * 0.97) + float(_traps.size()) * 1.17, TAU)
	rig["target_dir"] = Vector3.FORWARD

	# Register live `KHazard.record` into `KHazardWorld` (`look: false` so natural trap 3D geometry is the tell!)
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


## Spawn CPU-stepped small bog prey (`bog_toadlet`, `tepui_treefrog`, `mire_skink`) that wander near lures
## and get visibly snapped up, pulled in, and digested by nearby Tier 2-4 traps!
func spawn_ambient_prey(parent: Node3D, sampler: RefCounted, kind: String, wx: float, wz: float) -> Node3D:
	var gy := 0.0
	if sampler != null:
		var th := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		gy = maxf(th, wh + 0.02) if is_finite(wh) and wh > th else th
	var root := Node3D.new()
	root.name = ("KoronaPrey_" + kind).validate_node_name()
	var body_mat: Material = _mats["jaw_green"] if kind != "bog_toadlet" else _mats["tendril_banded"]
	_el(root, Vector3(0.08, 0.06, 0.12), Vector3(0.0, 0.07, 0.0), body_mat, Vector3.ZERO, 10)
	_el(root, Vector3(0.065, 0.05, 0.07), Vector3(0.0, 0.09, 0.10), body_mat, Vector3.ZERO, 10)
	for sgn: float in [-1.0, 1.0]:
		var ep := Vector3(sgn * 0.048, 0.12, 0.12)
		_el(root, Vector3.ONE * 0.018, ep, _mats["prey_eye"], Vector3.ZERO, 8)
		_el(root, Vector3.ONE * 0.010, ep + Vector3(sgn * 0.006, 0.002, 0.010), _mats["prey_pupil"], Vector3.ZERO, 6)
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

	# 1. Step ambient bog prey & let idle traps catch wandering prey!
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

	# 2. Check walker / viewer trigger proximity
	if viewer_pos is Vector3:
		trigger_near(viewer_pos as Vector3, true)

	# 3. Advance trap FSM & articulated 3D pivots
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
				(jaws[0] as Node3D).rotation_degrees.z = lerpf(14.0 + breath * 1.5, -66.0, k)
				(jaws[1] as Node3D).rotation_degrees.z = lerpf(-14.0 - breath * 1.5, 66.0, k)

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
				(pv as Node3D).rotation_degrees.x = lerpf(0.0, 42.0, k)
			var t_chain: Array = rig.get("tongue", [])
			for ti: int in range(t_chain.size()):
				var tn := t_chain[ti] as Node3D
				# Coiled in S-hook at rest (`k = 0`), snapping straight forward at strike (`k = 1`)!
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
