extends Node3D
## Open-World Drop-In Builder for the 8-Zone Dalab Trade Mission & Bio-Hub (`godot/thalaba_dalab/td_open_mount.gd`)
## on Thalaba's East Bench (`(412.0, datum_m + 9.0, 96.0)`, `x in [358..469], z in [44..148]`) inside
## `res://xanadu_open.tscn --drawn` (`res://xanadu/xa_thalaba_mount.gd`).
## Builds all 8 zones (`bench_court`, `healers_trade`, `reformation_clinic`, `biogel_vat`, `gene_garden`,
## `giant_hall`, `seed_vault`, `specimen_wing`) on Layer 1 (`p_bit = 0`) with volumetric `StaticBody3D`
## collision, distance-culled interior lights (`<= 145 m`), and live `[E]` hooks into `XaPlacedThalabaSim`
## (`open_token_trade` -> Thalaba/Dalab `TradeWindow`, `open_flesh_shaper` -> live `KMods` bio-grafts).

const Plan := preload("res://thalaba_dalab/td_plan.gd")
const TdMats := preload("res://thalaba_dalab/td_mats.gd")
const TdZone := preload("res://thalaba_dalab/td_zone.gd")
const TdWares := preload("res://thalaba_dalab/td_wares.gd")
const TdWords := preload("res://thalaba_dalab/td_words.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Things := preload("res://sanctum/sn_things.gd")

const BUILDERS := {
	"bench_court":        "res://thalaba_dalab/td_z_bench_court.gd",
	"healers_trade":      "res://thalaba_dalab/td_z_healers_trade.gd",
	"reformation_clinic": "res://thalaba_dalab/td_z_reformation_clinic.gd",
	"biogel_vat":         "res://thalaba_dalab/td_z_biogel_vat.gd",
	"gene_garden":        "res://thalaba_dalab/td_z_gene_garden.gd",
	"giant_hall":         "res://thalaba_dalab/td_z_giant_hall.gd",
	"seed_vault":         "res://thalaba_dalab/td_z_seed_vault.gd",
	"specimen_wing":      "res://thalaba_dalab/td_z_specimen_wing.gd",
}

const LIGHT_CULL_M := 145.0

var mats: RefCounted = null
var zones := {}
var bodies_root: Node3D = null
var sim_ref: Node = null
var open_host: Node = null
var is_open_world := true
var flags := {}
var stats := {"zones": 0, "lamps": 0}
var _all_lamps: Array[Light3D] = []
var _lights_awake := true


static func warm_materials() -> RefCounted:
	var m := Mats.new()
	m.call("common")
	TdMats.add_all(m)
	TdWares.register(m)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (m.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	m.call("load_all", keys)
	return m


func build_all(prewarmed_mats: RefCounted = null, ground_fn: Callable = Callable(), hub_origin_town := Vector3(412.0, -56.0, 96.0)) -> Dictionary:
	mats = prewarmed_mats if prewarmed_mats != null else warm_materials()
	var prev_things := Things.data
	Things.data = "res://thalaba_dalab/things.json"
	bodies_root = Node3D.new()
	bodies_root.name = "DalabBioHubBodies"
	add_child(bodies_root)
	var frames: Dictionary = Plan.zone_frames()
	var lamp_count := 0
	for id: String in Plan.ORDER:
		if not BUILDERS.has(id):
			continue
		var z_script: GDScript = load(str(BUILDERS[id]))
		var z: Node3D = TdZone.new()
		mats.set("who", id)
		# Bit 0 -> Render Layer 1 (`1 << 0 == 1`) so open-world camera & sun render all exterior/courtyard & interior meshes cleanly
		z.call("setup", id, frames[id] as Transform3D, mats, self, 0)
		add_child(z)
		z_script.call("build", z)
		z.call("finish", bodies_root)
		for l_v: Variant in (z.get("lamps") as Array):
			if l_v is Light3D:
				var l := l_v as Light3D
				l.shadow_enabled = false
				_all_lamps.append(l)
				lamp_count += 1
		zones[id] = z
	_build_west_approach_causeway(ground_fn, hub_origin_town)
	Things.data = prev_things
	stats = {"zones": zones.size(), "lamps": lamp_count}
	return stats


func _build_west_approach_causeway(ground_fn: Callable, hub_origin_town: Vector3) -> void:
	# Bridges East Bench Avenue at Thalaba x = 350.0 (`local x = -62.0`) smoothly up to the Tiwanaku Toll Trilithon
	# threshold at Thalaba x = 364.0 (`local x = -48.0, y = 0.0`) on any open-world or standalone terrain profile.
	var y_foot := -2.35
	if ground_fn.is_valid():
		var g_lo := INF
		for dz: float in [-5.0, 0.0, 5.0]:
			g_lo = minf(g_lo, float(ground_fn.call(hub_origin_town.x - 62.0, hub_origin_town.z + dz)) - hub_origin_town.y)
		y_foot = minf(-0.25, g_lo - 0.10)
	var x0 := -62.2
	var x1 := -47.8
	var run := x1 - x0
	var rise := 0.0 - y_foot
	var n_steps := maxi(4, int(ceil(absf(rise) / 0.17)))
	var step_dx := run / float(n_steps)
	var step_dy := rise / float(n_steps)
	var y_skirt := y_foot - 1.80

	mats.set("who", "bench_court")
	var mat_step: Material = mats.call("mat", "td.shumar.d") as Material
	var mat_cheek: Material = mats.call("mat", "td.andesite.d") as Material

	var ramp_root := Node3D.new()
	ramp_root.name = "WestApproachCauseway"
	add_child(ramp_root)

	for i in range(n_steps):
		var sx_mid := x0 + (float(i) + 0.5) * step_dx
		var sy_top := y_foot + float(i + 1) * step_dy
		var sh := maxf(0.25, sy_top - y_skirt)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(step_dx + 0.04, sh, 13.6)
		mi.mesh = bm
		mi.material_override = mat_step
		mi.position = Vector3(sx_mid, y_skirt + sh * 0.5, 0.0)
		ramp_root.add_child(mi)

	for side_z: float in [-7.15, 7.15]:
		var cheek := MeshInstance3D.new()
		var cbm := BoxMesh.new()
		var ch_h := maxf(0.8, 0.65 - y_skirt)
		cbm.size = Vector3(run, ch_h, 0.72)
		cheek.mesh = cbm
		cheek.material_override = mat_cheek
		cheek.position = Vector3((x0 + x1) * 0.5, y_skirt + ch_h * 0.5, side_z)
		ramp_root.add_child(cheek)

	var sb := StaticBody3D.new()
	sb.name = "WestApproachRampBody"
	sb.collision_layer = 1
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	var slope_len := sqrt(run * run + rise * rise)
	var pitch_z := atan2(rise, run) # +Z rotation tilts +X upward (+Y) and -X downward (-Y)
	bs.size = Vector3(slope_len + 0.35, 0.60, 14.2)
	cs.shape = bs
	var nrm_down := Vector3(sin(pitch_z), -cos(pitch_z), 0.0)
	cs.transform = Transform3D(Basis(Vector3(0.0, 0.0, 1.0), pitch_z), Vector3((x0 + x1) * 0.5, y_foot + rise * 0.5, 0.0) + nrm_down * 0.30)
	sb.add_child(cs)
	bodies_root.add_child(sb)


func update_lights(cam_global: Vector3) -> void:
	if not is_inside_tree() or _all_lamps.is_empty():
		return
	var want := global_position.distance_to(cam_global) <= LIGHT_CULL_M
	if want == _lights_awake:
		return
	_lights_awake = want
	for l: Light3D in _all_lamps:
		if is_instance_valid(l):
			l.visible = want


func contains_underground(world_p: Vector3) -> bool:
	if not is_inside_tree():
		return false
	var lp := global_transform.affine_inverse() * world_p
	return lp.x >= -56.0 and lp.x <= 59.0 and lp.z >= -54.0 and lp.z <= 54.0 and lp.y >= -4.8 and lp.y <= 16.0


func note(key: String) -> String:
	return str(TdWords.note(key))


func sound(_kind: String, _at: Vector3 = Vector3.ZERO, _vol: float = 0.8) -> void:
	pass


func open_token_trade() -> bool:
	if open_host != null and open_host.has_method("open_nearest_town_trade"):
		return bool(open_host.call("open_nearest_town_trade", sim_ref))
	return false


func open_flesh_shaper(mod_id: String = "mod_bio_cateye") -> Dictionary:
	if sim_ref != null and sim_ref.has_method("install_bio_mod"):
		return sim_ref.call("install_bio_mod", mod_id)
	return {"ok": false, "why": "no_sim"}


func open_chest(_chest_id: String) -> void:
	pass


func action_sulfur_valve() -> void:
	flags["sulfur_valve"] = not bool(flags.get("sulfur_valve", false))


func action_coldchain_press() -> void:
	flags["coldchain_sealed"] = int(flags.get("coldchain_sealed", 0)) + 1


func action_flue_damper() -> void:
	flags["flue_warm"] = not bool(flags.get("flue_warm", false))


func action_take_hearthseed() -> void:
	flags["took_hearthseed"] = true


func action_hormone_bell() -> void:
	flags["hormone_bell_rung"] = true


func action_find_phial_09() -> void:
	flags["found_phial_09"] = true


func action_stamp_tithe() -> void:
	flags["tithe_stamped"] = true


func action_check_reagent_drum() -> void:
	flags["checked_reagent"] = true


func action_god_terminal() -> void:
	flags["specimen_unlocked"] = true


func action_match_boot_buckle() -> void:
	flags["matched_boot_11"] = true
