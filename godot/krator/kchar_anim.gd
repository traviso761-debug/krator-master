# Procedural Cultural Character Animation Builder (`KCharAnim`)
# Synthesizes `14` multi-keyframe procedural `Animation` clips for Zeijani (`3`),
# Andarū (`2`), Ring Sea Islanders (`4`), Hookfleet (`2`), and Mariners & Pirates (`3`)
# using the exact figure-space `_q_ax` + `_fk_pose_for_skel` bone-track conventions
# (`Skeleton3D:Hips` position + `Skeleton3D:<Bone>` quaternion rotation tracks with
# continuous hemisphere sign alignment).
class_name KCharAnim
extends RefCounted

const CLIP_NAMES: Array[String] = [
	# Zeijani (3)
	"zeijani_skylight_mirror_signal",
	"zeijani_canary_dead_air_check",
	"zeijani_obsidian_atlatl_cast",
	# Andarū (2)
	"andaru_gag_cake_fume_lob",
	"andaru_beetle_lance_couch",
	# Islanders (4)
	"islander_tebutebu_shark_sweep",
	"islander_karakoa_war_paddle_stroke",
	"islander_kava_cup_clap_toast",
	"islander_conch_pu_blast",
	# Hookfleet (2)
	"hookfleet_salvage_torch_cut",
	"hookfleet_truce_seal_decree",
	# Mariners & Pirates (3)
	"pirate_lantaka_swivel_brace_fire",
	"pirate_grapnel_pike_board_pull",
	"pirate_grog_jug_raucous_toast",
	# Visionary Order of the Needle / Seers (5) & Court of the Amber Seal (1)
	"seer_flux_staff_divine",
	"seer_bismuth_plumb_steady",
	"seer_alloy_resonance_anneal",
	"seer_extraplanar_ward_plant",
	"seer_punch_tape_read",
	"as_amber_tally_stamp",
]

const CLIP_META: Dictionary = {
	"zeijani_skylight_mirror_signal": {
		"culture": "zeijani",
		"duration": 2.40,
		"loop": true,
		"combat": false,
		"prop_hint": "zj_bronze_skylight_mirror",
	},
	"zeijani_canary_dead_air_check": {
		"culture": "zeijani",
		"duration": 2.60,
		"loop": true,
		"combat": false,
		"prop_hint": "zj_co2_canary_wicker_cage",
	},
	"zeijani_obsidian_atlatl_cast": {
		"culture": "zeijani",
		"duration": 1.15,
		"loop": false,
		"combat": true,
		"hit_t": 0.54,
		"dist_m": 14.0,
		"prop_hint": "msh_zeijani_tube_boar_spear",
	},
	"andaru_gag_cake_fume_lob": {
		"culture": "andaru",
		"duration": 1.25,
		"loop": false,
		"combat": true,
		"hit_t": 0.58,
		"dist_m": 12.0,
		"prop_hint": "and_brimstone_gag_cake_pot",
	},
	"andaru_beetle_lance_couch": {
		"culture": "andaru",
		"duration": 1.60,
		"loop": true,
		"combat": true,
		"hit_t": 0.45,
		"dist_m": 2.35,
		"prop_hint": "and_beetle_chitin_lance",
	},
	"islander_tebutebu_shark_sweep": {
		"culture": "islanders",
		"duration": 1.08,
		"loop": false,
		"combat": true,
		"hit_t": 0.46,
		"dist_m": 1.45,
		"prop_hint": "msh_isl_tebutebu_sword",
	},
	"islander_karakoa_war_paddle_stroke": {
		"culture": "islanders",
		"duration": 1.30,
		"loop": true,
		"combat": false,
		"prop_hint": "msh_isl_valapo_war_paddle",
	},
	"islander_kava_cup_clap_toast": {
		"culture": "islanders",
		"duration": 2.50,
		"loop": false,
		"combat": false,
		"prop_hint": "Sip_IslanderCoconutKavaCup",
	},
	"islander_conch_pu_blast": {
		"culture": "islanders",
		"duration": 2.80,
		"loop": false,
		"combat": false,
		"prop_hint": "isl_triton_conch_trumpet",
	},
	"hookfleet_salvage_torch_cut": {
		"culture": "hookfleet",
		"duration": 2.00,
		"loop": true,
		"combat": true,
		"hit_t": 0.60,
		"dist_m": 1.35,
		"prop_hint": "hf_salvage_cutting_torch",
	},
	"hookfleet_truce_seal_decree": {
		"culture": "hookfleet",
		"duration": 2.40,
		"loop": false,
		"combat": false,
		"prop_hint": "hf_port_mira_truce_charter_seal",
	},
	"pirate_lantaka_swivel_brace_fire": {
		"culture": "ring_sea_pirates",
		"duration": 1.45,
		"loop": false,
		"combat": true,
		"hit_t": 0.52,
		"dist_m": 24.0,
		"prop_hint": "msh_mariner_dragon_lantaka",
	},
	"pirate_grapnel_pike_board_pull": {
		"culture": "ring_sea_pirates",
		"duration": 1.35,
		"loop": false,
		"combat": true,
		"hit_t": 0.48,
		"dist_m": 2.25,
		"prop_hint": "msh_mariner_grapnel_boarding_pike",
	},
	"pirate_grog_jug_raucous_toast": {
		"culture": "ring_sea_pirates",
		"duration": 2.30,
		"loop": false,
		"combat": false,
		"prop_hint": "Sip_PirateStonewareGrogJug",
	},
	"seer_flux_staff_divine": {
		"culture": "seers",
		"duration": 2.80,
		"loop": true,
		"combat": false,
		"prop_hint": "seer_floating_lodestone_staff",
	},
	"seer_bismuth_plumb_steady": {
		"culture": "seers",
		"duration": 2.60,
		"loop": true,
		"combat": false,
		"prop_hint": "seer_bismuth_diamagnetic_plumb",
	},
	"seer_alloy_resonance_anneal": {
		"culture": "seers",
		"duration": 2.20,
		"loop": true,
		"combat": false,
		"prop_hint": "seer_nonferrous_flux_anneal_tongs",
	},
	"seer_extraplanar_ward_plant": {
		"culture": "seers",
		"duration": 1.40,
		"loop": false,
		"combat": true,
		"hit_t": 0.52,
		"dist_m": 2.15,
		"prop_hint": "seer_extraplanar_phase_ward_rod",
	},
	"seer_punch_tape_read": {
		"culture": "seers",
		"duration": 2.50,
		"loop": true,
		"combat": false,
		"prop_hint": "seer_context_window_punch_reel",
	},
	"as_amber_tally_stamp": {
		"culture": "amber_seal",
		"duration": 1.65,
		"loop": false,
		"combat": false,
		"prop_hint": "as_seal_bank_wax_matrix",
	},
}

const TRACKED_BONES := [
	"Hips", "Spine", "Spine1", "Spine2", "Neck", "Head",
	"LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot",
	"LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand",
	"RightShoulder", "RightArm", "RightForeArm", "RightHand",
]

static var _clip_cache: Dictionary = {}   # "<body_key>|<clip_name>" -> Animation


static func clear_cache() -> void:
	_clip_cache.clear()


static func _q_ax(ax: Vector3, deg: float) -> Quaternion:
	return Quaternion(ax.normalized(), deg_to_rad(deg))


static func _v3_from_arr(a: Array) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


static func _q_from_arr(a: Array) -> Quaternion:
	return Quaternion(float(a[0]), float(a[1]), float(a[2]), float(a[3])).normalized()


## Exact canonical 22-joint MPFB rest hierarchy (`godot/data/characters/mpfb_male/skeleton.json`)
## used whenever `skel_json` is omitted so `build_clip()` works both standalone and per-body.
static func _default_mpfb_skel() -> Dictionary:
	return {
		"joints": [
			{"name": "Hips", "parent": -1, "t": [-0.001752, 1.003768, 0.009623], "r": [0.0785709, -0.010391, -0.0101752, 0.9968024]},
			{"name": "LeftUpLeg", "parent": 0, "t": [0.113499, -0.050096, -0.011245], "r": [-0.0293063, 0.1147055, 0.9908171, -0.0653097]},
			{"name": "LeftLeg", "parent": 1, "t": [-0.0, 0.440099, -0.0], "r": [-0.0554582, 0.0281974, -0.002278, 0.9980602]},
			{"name": "LeftFoot", "parent": 2, "t": [0.0, 0.445893, 0.0], "r": [0.6022103, 0.0695478, 0.1071721, 0.7880482]},
			{"name": "LeftToeBase", "parent": 3, "t": [-0.0, 0.154586, -0.0], "r": [-0.0334926, 0.9811796, 0.0014604, 0.1901649]},
			{"name": "RightUpLeg", "parent": 0, "t": [-0.108438, -0.054237, -0.00629], "r": [0.0492492, 0.1166616, 0.9909629, 0.0442395]},
			{"name": "RightLeg", "parent": 5, "t": [0.0, 0.440099, -0.0], "r": [-0.0554582, -0.0282074, 0.0022769, 0.9980599]},
			{"name": "RightFoot", "parent": 6, "t": [-0.0, 0.445893, 0.0], "r": [0.5701148, -0.2206462, -0.2216127, 0.7597185]},
			{"name": "RightToeBase", "parent": 7, "t": [-0.0, 0.154586, -0.0], "r": [-0.0080947, 0.2888984, -0.0325325, 0.9567726]},
			{"name": "Spine", "parent": 0, "t": [-0.0, 0.093912, 0.0], "r": [-0.1695896, 0.0075817, 0.0114003, 0.9854197]},
			{"name": "Spine1", "parent": 9, "t": [-0.0, 0.102715, -0.0], "r": [-0.1155542, 0.0018475, 0.0002149, 0.9932994]},
			{"name": "Spine2", "parent": 10, "t": [-0.0, 0.13776, -0.0], "r": [0.3429711, 0.0, -0.0, 0.939346]},
			{"name": "LeftShoulder", "parent": 11, "t": [0.064911, 0.185517, 0.010538], "r": [-0.4572129, -0.1857809, 0.7210588, -0.4863291]},
			{"name": "LeftArm", "parent": 12, "t": [-0.0, 0.143774, 0.0], "r": [0.1293066, -0.2853823, -0.1127313, 0.9429361]},
			{"name": "LeftForeArm", "parent": 13, "t": [-0.0, 0.26245, 0.0], "r": [0.2626867, 0.0556147, 0.2931923, 0.9175734]},
			{"name": "LeftHand", "parent": 14, "t": [-0.0, 0.274412, -0.0], "r": [0.0157093, -0.04044, -0.0651276, 0.9969334]},
			{"name": "Neck", "parent": 11, "t": [0.0, 0.2194, -0.0], "r": [-0.2859814, -0.0, -0.0, 0.9582352]},
			{"name": "Head", "parent": 16, "t": [0.002484, 0.03898, 0.019201], "r": [0.1549307, 0.0049736, 0.0067102, 0.98789]},
			{"name": "RightShoulder", "parent": 11, "t": [-0.063705, 0.175885, 0.017271], "r": [0.4661871, -0.2346501, 0.6956406, 0.4936528]},
			{"name": "RightArm", "parent": 18, "t": [0.0, 0.13965, 0.0], "r": [0.1715125, 0.3162664, 0.115186, 0.9259002]},
			{"name": "RightForeArm", "parent": 19, "t": [0.0, 0.26245, -0.0], "r": [0.2617383, -0.0544768, -0.2940393, 0.9176417]},
			{"name": "RightHand", "parent": 20, "t": [0.0, 0.274412, -0.0], "r": [0.0327074, 0.1537105, 0.0705851, 0.9850488]},
		],
	}


static func _fk_pose_for_skel(skel_json: Dictionary, hips_delta: Vector3, fig_turns: Array) -> Dictionary:
	var J: Array = skel_json.get("joints", [])
	if J.is_empty():
		J = _default_mpfb_skel()["joints"]
	var n := J.size()
	var name_to_idx := {}
	var local_r: Array[Quaternion] = []
	var local_t: Array[Vector3] = []
	for i in range(n):
		var jd: Dictionary = J[i]
		name_to_idx[String(jd["name"])] = i
		local_r.append(_q_from_arr(jd["r"] as Array))
		local_t.append(_v3_from_arr(jd["t"] as Array))
	var hips_i: int = int(name_to_idx.get("Hips", 0))
	local_t[hips_i] += hips_delta

	var compute_globals := func() -> Array:
		var gp_t: Array[Vector3] = []
		var gp_q: Array[Quaternion] = []
		gp_t.resize(n)
		gp_q.resize(n)
		for i in range(n):
			var jd_g: Dictionary = J[i]
			var p := int(jd_g["parent"])
			if p < 0:
				gp_t[i] = local_t[i]
				gp_q[i] = local_r[i]
			else:
				gp_t[i] = gp_t[p] + gp_q[p] * local_t[i]
				gp_q[i] = (gp_q[p] * local_r[i]).normalized()
		return [gp_t, gp_q]

	for step_v: Variant in fig_turns:
		var step: Array = step_v as Array
		var bname := String(step[0])
		if not name_to_idx.has(bname):
			continue
		var bi: int = int(name_to_idx[bname])
		var q_fig: Quaternion = step[1] as Quaternion
		var g: Array = compute_globals.call()
		var gp_q: Array[Quaternion] = g[1]
		var jd_b: Dictionary = J[bi]
		var par := int(jd_b["parent"])
		var pq: Quaternion = gp_q[par] if par >= 0 else Quaternion.IDENTITY
		local_r[bi] = (pq.inverse() * q_fig * pq * local_r[bi]).normalized()

	return {"local_r": local_r, "hips_pos": local_t[hips_i], "names": name_to_idx}


static func _bake_fk_clip(skel_json: Dictionary, duration: float, is_loop: bool, keyframes: Array) -> Animation:
	var solved: Array[Dictionary] = []
	for kf_v: Variant in keyframes:
		var kf: Dictionary = kf_v as Dictionary
		solved.append(_fk_pose_for_skel(skel_json, kf["hips"] as Vector3, kf["turns"] as Array))

	var anim := Animation.new()
	anim.length = duration
	anim.loop_mode = Animation.LOOP_LINEAR if is_loop else Animation.LOOP_NONE

	var p_trk := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(p_trk, NodePath("Skeleton3D:Hips"))
	anim.track_set_interpolation_type(p_trk, Animation.INTERPOLATION_CUBIC)
	for ki in range(keyframes.size()):
		var kd_p: Dictionary = keyframes[ki]
		anim.position_track_insert_key(p_trk, float(kd_p["t"]), solved[ki]["hips_pos"] as Vector3)

	var nm_map: Dictionary = solved[0]["names"]
	for bname: String in TRACKED_BONES:
		if not nm_map.has(bname):
			continue
		var bi: int = int(nm_map[bname])
		var r_trk := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(r_trk, NodePath("Skeleton3D:" + bname))
		anim.track_set_interpolation_type(r_trk, Animation.INTERPOLATION_CUBIC)
		var prev_q := Quaternion.IDENTITY
		var has_prev := false
		for ki in range(keyframes.size()):
			var kd_r: Dictionary = keyframes[ki]
			var lr: Array = solved[ki]["local_r"]
			var q: Quaternion = (lr[bi] as Quaternion).normalized()
			if has_prev and prev_q.dot(q) < 0.0:
				q = -q
			prev_q = q
			has_prev = true
			anim.rotation_track_insert_key(r_trk, float(kd_r["t"]), q)
	return anim


static func _keyframes_for_clip(clip_name: String) -> Array:
	var X := Vector3(1, 0, 0)
	var Y := Vector3(0, 1, 0)
	var Z := Vector3(0, 0, 1)

	match clip_name:
		# ======================================================================
		# ZEIJANI (3)
		# ======================================================================
		"zeijani_skylight_mirror_signal":
			# Dhelv tube-scout angles a polished bronze/copper mirror toward an overhead
			# kipuka skylight and shutters three flash pulses with the off-hand.
			var base_mirror := [
				["Hips", _q_ax(Y, -14.0)],
				["Spine", _q_ax(X, -8.0)], ["Spine1", _q_ax(X, -6.0)],
				["Neck", _q_ax(X, -14.0)], ["Head", _q_ax(X, -16.0) * _q_ax(Y, 10.0)],
				["LeftUpLeg", _q_ax(X, -10.0)], ["LeftLeg", _q_ax(X, 18.0)], ["LeftFoot", _q_ax(X, -8.0)],
				["RightUpLeg", _q_ax(X, 8.0)], ["RightLeg", _q_ax(X, 14.0)], ["RightFoot", _q_ax(X, -18.0)],
				["RightShoulder", _q_ax(Z, 12.0)],
				["RightArm", _q_ax(X, -102.0) * _q_ax(Z, 16.0)],
				["RightForeArm", _q_ax(X, -48.0)],
				["RightHand", _q_ax(X, -24.0) * _q_ax(Y, -22.0)],
			]
			var open_l := [["LeftArm", _q_ax(X, -86.0) * _q_ax(Z, -22.0)], ["LeftForeArm", _q_ax(X, -58.0)], ["LeftHand", _q_ax(Z, -18.0)]]
			var shut_l := [["LeftArm", _q_ax(X, -98.0) * _q_ax(Y, -24.0)], ["LeftForeArm", _q_ax(X, -74.0)], ["LeftHand", _q_ax(Z, 12.0)]]
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.03, 0.0), "turns": base_mirror + open_l},
				{"t": 0.45, "hips": Vector3(0.0, -0.02, 0.01), "turns": base_mirror + shut_l},
				{"t": 0.85, "hips": Vector3(0.0, -0.03, 0.0), "turns": base_mirror + open_l},
				{"t": 1.25, "hips": Vector3(0.0, -0.02, 0.01), "turns": base_mirror + shut_l},
				{"t": 1.65, "hips": Vector3(0.0, -0.03, 0.0), "turns": base_mirror + open_l},
				{"t": 2.00, "hips": Vector3(0.0, -0.02, 0.01), "turns": base_mirror + shut_l},
				{"t": 2.40, "hips": Vector3(0.0, -0.03, 0.0), "turns": base_mirror + open_l},
			]

		"zeijani_canary_dead_air_check":
			# Crouches low to lava-tube floor, lowering a cave-canary / glow-fungus cage into
			# heavy brimstone/CO2 dead-air pockets while shielding mouth with LeftHand.
			var stand_k := [
				["Hips", _q_ax(Y, 10.0)], ["Spine", _q_ax(X, 8.0)], ["Head", _q_ax(X, 12.0)],
				["LeftUpLeg", _q_ax(X, -12.0)], ["LeftLeg", _q_ax(X, 22.0)], ["LeftFoot", _q_ax(X, -10.0)],
				["RightUpLeg", _q_ax(X, -10.0)], ["RightLeg", _q_ax(X, 20.0)], ["RightFoot", _q_ax(X, -10.0)],
				["RightArm", _q_ax(X, -44.0) * _q_ax(Z, 12.0)], ["RightForeArm", _q_ax(X, -52.0)],
				["LeftArm", _q_ax(X, -38.0) * _q_ax(Z, -14.0)], ["LeftForeArm", _q_ax(X, -64.0)],
			]
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.04, 0.0), "turns": stand_k},
				{"t": 0.72, "hips": Vector3(0.0, -0.36, 0.08), "turns": [
					["Hips", _q_ax(Y, 14.0)],
					["Spine", _q_ax(X, 28.0)], ["Spine1", _q_ax(X, 16.0)],
					["Neck", _q_ax(X, -12.0)], ["Head", _q_ax(X, 18.0) * _q_ax(Y, -12.0)],
					["LeftUpLeg", _q_ax(X, -68.0)], ["LeftLeg", _q_ax(X, 114.0)], ["LeftFoot", _q_ax(X, -42.0)],
					["RightUpLeg", _q_ax(X, -62.0)], ["RightLeg", _q_ax(X, 108.0)], ["RightFoot", _q_ax(X, -40.0)],
					["RightArm", _q_ax(X, -28.0) * _q_ax(Z, 8.0)], ["RightForeArm", _q_ax(X, -12.0)], ["RightHand", _q_ax(X, 18.0)],
					["LeftArm", _q_ax(X, -76.0) * _q_ax(Y, -28.0)], ["LeftForeArm", _q_ax(X, -104.0)],
				]},
				{"t": 1.48, "hips": Vector3(0.02, -0.38, 0.10), "turns": [
					["Hips", _q_ax(Y, 8.0)],
					["Spine", _q_ax(X, 30.0)], ["Spine1", _q_ax(X, 16.0)],
					["Neck", _q_ax(X, -10.0)], ["Head", _q_ax(X, 20.0) * _q_ax(Y, 14.0)],
					["LeftUpLeg", _q_ax(X, -70.0)], ["LeftLeg", _q_ax(X, 116.0)], ["LeftFoot", _q_ax(X, -43.0)],
					["RightUpLeg", _q_ax(X, -64.0)], ["RightLeg", _q_ax(X, 110.0)], ["RightFoot", _q_ax(X, -41.0)],
					["RightArm", _q_ax(X, -34.0) * _q_ax(Y, 16.0)], ["RightForeArm", _q_ax(X, -16.0)], ["RightHand", _q_ax(X, 22.0)],
					["LeftArm", _q_ax(X, -76.0) * _q_ax(Y, -28.0)], ["LeftForeArm", _q_ax(X, -104.0)],
				]},
				{"t": 2.12, "hips": Vector3(0.0, -0.05, 0.02), "turns": [
					["Hips", _q_ax(Y, 10.0)], ["Spine", _q_ax(X, 6.0)], ["Head", _q_ax(X, -8.0)],
					["LeftUpLeg", _q_ax(X, -12.0)], ["LeftLeg", _q_ax(X, 22.0)], ["LeftFoot", _q_ax(X, -10.0)],
					["RightUpLeg", _q_ax(X, -10.0)], ["RightLeg", _q_ax(X, 20.0)], ["RightFoot", _q_ax(X, -10.0)],
					["RightArm", _q_ax(X, -62.0) * _q_ax(Z, 12.0)], ["RightForeArm", _q_ax(X, -68.0)],
					["LeftArm", _q_ax(X, -38.0) * _q_ax(Z, -14.0)], ["LeftForeArm", _q_ax(X, -64.0)],
				]},
				{"t": 2.60, "hips": Vector3(0.0, -0.04, 0.0), "turns": stand_k},
			]

		"zeijani_obsidian_atlatl_cast":
			# Zero-iron obsidian spear-thrower (`atlatl`) whip-cast: deep rear weight transfer,
			# high overhead lever arc, snap wrist release at t=0.54, balanced follow-through.
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.05, 0.0), "turns": [
					["Hips", _q_ax(Y, -28.0)], ["Spine", _q_ax(Y, -10.0) * _q_ax(X, 6.0)], ["Head", _q_ax(Y, 34.0)],
					["LeftUpLeg", _q_ax(X, -22.0)], ["LeftLeg", _q_ax(X, 32.0)], ["LeftFoot", _q_ax(X, -10.0)],
					["RightUpLeg", _q_ax(X, 12.0)], ["RightLeg", _q_ax(X, 24.0)], ["RightFoot", _q_ax(X, -24.0)],
					["LeftArm", _q_ax(X, -68.0) * _q_ax(Z, -12.0)], ["LeftForeArm", _q_ax(X, -28.0)],
					["RightArm", _q_ax(X, -82.0) * _q_ax(Z, 28.0)], ["RightForeArm", _q_ax(X, -76.0)],
				]},
				{"t": 0.30, "hips": Vector3(-0.04, -0.09, -0.14), "turns": [
					["Hips", _q_ax(Y, -46.0)],
					["Spine", _q_ax(Y, -18.0) * _q_ax(X, -14.0)], ["Spine1", _q_ax(X, -10.0)],
					["Neck", _q_ax(Y, 28.0)], ["Head", _q_ax(Y, 32.0) * _q_ax(X, 8.0)],
					["LeftUpLeg", _q_ax(X, -32.0)], ["LeftLeg", _q_ax(X, 20.0)], ["LeftFoot", _q_ax(X, 8.0)],
					["RightUpLeg", _q_ax(X, 8.0)], ["RightLeg", _q_ax(X, 46.0)], ["RightFoot", _q_ax(X, -34.0)],
					["LeftArm", _q_ax(X, -84.0) * _q_ax(Z, -16.0)], ["LeftForeArm", _q_ax(X, -18.0)],
					["RightShoulder", _q_ax(Y, -16.0) * _q_ax(Z, 14.0)],
					["RightArm", _q_ax(X, -124.0) * _q_ax(Z, 34.0)], ["RightForeArm", _q_ax(X, -92.0)], ["RightHand", _q_ax(X, -28.0)],
				]},
				{"t": 0.54, "hips": Vector3(0.03, -0.07, 0.14), "turns": [
					["Hips", _q_ax(Y, 28.0)],
					["Spine", _q_ax(Y, 16.0) * _q_ax(X, 22.0)], ["Spine1", _q_ax(X, 14.0)],
					["Neck", _q_ax(Y, -22.0) * _q_ax(X, -14.0)], ["Head", _q_ax(Y, -16.0)],
					["LeftUpLeg", _q_ax(X, -38.0)], ["LeftLeg", _q_ax(X, 52.0)], ["LeftFoot", _q_ax(X, -16.0)],
					["RightUpLeg", _q_ax(X, 26.0)], ["RightLeg", _q_ax(X, 16.0)], ["RightFoot", _q_ax(X, -36.0)],
					["LeftArm", _q_ax(X, -24.0) * _q_ax(Z, -26.0)], ["LeftForeArm", _q_ax(X, -68.0)],
					["RightShoulder", _q_ax(Y, 18.0)],
					["RightArm", _q_ax(X, -96.0) * _q_ax(Y, -18.0)], ["RightForeArm", _q_ax(X, -14.0)], ["RightHand", _q_ax(X, 46.0)],
				]},
				{"t": 0.78, "hips": Vector3(0.04, -0.10, 0.18), "turns": [
					["Hips", _q_ax(Y, 38.0)],
					["Spine", _q_ax(Y, 18.0) * _q_ax(X, 28.0)],
					["Head", _q_ax(Y, -34.0) * _q_ax(X, -16.0)],
					["LeftUpLeg", _q_ax(X, -42.0)], ["LeftLeg", _q_ax(X, 58.0)], ["LeftFoot", _q_ax(X, -18.0)],
					["RightUpLeg", _q_ax(X, 30.0)], ["RightLeg", _q_ax(X, 22.0)], ["RightFoot", _q_ax(X, -38.0)],
					["LeftArm", _q_ax(X, 12.0) * _q_ax(Z, -24.0)], ["LeftForeArm", _q_ax(X, -74.0)],
					["RightArm", _q_ax(X, -44.0) * _q_ax(Y, -34.0)], ["RightForeArm", _q_ax(X, -26.0)], ["RightHand", _q_ax(X, 32.0)],
				]},
				{"t": 1.15, "hips": Vector3(0.0, -0.05, 0.0), "turns": [
					["Hips", _q_ax(Y, -22.0)], ["Spine", _q_ax(X, 8.0)], ["Head", _q_ax(Y, 20.0)],
					["LeftUpLeg", _q_ax(X, -20.0)], ["LeftLeg", _q_ax(X, 30.0)], ["LeftFoot", _q_ax(X, -10.0)],
					["RightUpLeg", _q_ax(X, 10.0)], ["RightLeg", _q_ax(X, 22.0)], ["RightFoot", _q_ax(X, -20.0)],
					["LeftArm", _q_ax(X, -52.0) * _q_ax(Z, -14.0)], ["LeftForeArm", _q_ax(X, -48.0)],
					["RightArm", _q_ax(X, -48.0) * _q_ax(Z, 18.0)], ["RightForeArm", _q_ax(X, -64.0)],
				]},
			]

		# ======================================================================
		# ANDARŪ (2)
		# ======================================================================
		"andaru_gag_cake_fume_lob":
			# Uncaps & lobs a smoldering brimstone gag-cake pot underhand-arc while LeftHand
			# presses ash-veil tightly over nose/mouth against acrid sulfur fumes.
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.06, 0.0), "turns": [
					["Hips", _q_ax(Y, -18.0)], ["Spine", _q_ax(X, 12.0)], ["Head", _q_ax(Y, 16.0)],
					["LeftUpLeg", _q_ax(X, -22.0)], ["LeftLeg", _q_ax(X, 34.0)], ["LeftFoot", _q_ax(X, -12.0)],
					["RightUpLeg", _q_ax(X, 8.0)], ["RightLeg", _q_ax(X, 24.0)], ["RightFoot", _q_ax(X, -22.0)],
					["LeftArm", _q_ax(X, -74.0) * _q_ax(Y, -26.0)], ["LeftForeArm", _q_ax(X, -102.0)],
					["RightArm", _q_ax(X, -32.0) * _q_ax(Z, 16.0)], ["RightForeArm", _q_ax(X, -66.0)],
				]},
				{"t": 0.34, "hips": Vector3(-0.03, -0.18, -0.10), "turns": [
					["Hips", _q_ax(Y, -42.0)],
					["Spine", _q_ax(Y, -14.0) * _q_ax(X, 20.0)],
					["Head", _q_ax(Y, 38.0) * _q_ax(X, -8.0)],
					["LeftUpLeg", _q_ax(X, -34.0)], ["LeftLeg", _q_ax(X, 52.0)], ["LeftFoot", _q_ax(X, -18.0)],
					["RightUpLeg", _q_ax(X, -12.0)], ["RightLeg", _q_ax(X, 58.0)], ["RightFoot", _q_ax(X, -36.0)],
					["LeftArm", _q_ax(X, -78.0) * _q_ax(Y, -30.0)], ["LeftForeArm", _q_ax(X, -108.0)],
					["RightArm", _q_ax(X, 38.0) * _q_ax(Z, 22.0)], ["RightForeArm", _q_ax(X, -24.0)], ["RightHand", _q_ax(X, -22.0)],
				]},
				{"t": 0.58, "hips": Vector3(0.02, -0.04, 0.14), "turns": [
					["Hips", _q_ax(Y, 26.0)],
					["Spine", _q_ax(Y, 14.0) * _q_ax(X, 10.0)], ["Spine1", _q_ax(X, -6.0)],
					["Head", _q_ax(Y, -26.0) * _q_ax(X, -10.0)],
					["LeftUpLeg", _q_ax(X, -28.0)], ["LeftLeg", _q_ax(X, 36.0)], ["LeftFoot", _q_ax(X, -10.0)],
					["RightUpLeg", _q_ax(X, 24.0)], ["RightLeg", _q_ax(X, 18.0)], ["RightFoot", _q_ax(X, -34.0)],
					["LeftArm", _q_ax(X, -72.0) * _q_ax(Y, -28.0)], ["LeftForeArm", _q_ax(X, -104.0)],
					["RightArm", _q_ax(X, -98.0) * _q_ax(Z, 10.0)], ["RightForeArm", _q_ax(X, -28.0)], ["RightHand", _q_ax(X, 34.0)],
				]},
				{"t": 0.86, "hips": Vector3(0.03, -0.06, 0.16), "turns": [
					["Hips", _q_ax(Y, 32.0)], ["Spine", _q_ax(X, 14.0)], ["Head", _q_ax(Y, -30.0)],
					["LeftUpLeg", _q_ax(X, -30.0)], ["LeftLeg", _q_ax(X, 42.0)], ["LeftFoot", _q_ax(X, -12.0)],
					["RightUpLeg", _q_ax(X, 26.0)], ["RightLeg", _q_ax(X, 22.0)], ["RightFoot", _q_ax(X, -34.0)],
					["LeftArm", _q_ax(X, -70.0) * _q_ax(Y, -26.0)], ["LeftForeArm", _q_ax(X, -100.0)],
					["RightArm", _q_ax(X, -112.0) * _q_ax(Y, -16.0)], ["RightForeArm", _q_ax(X, -42.0)],
				]},
				{"t": 1.25, "hips": Vector3(0.0, -0.06, 0.0), "turns": [
					["Hips", _q_ax(Y, -18.0)], ["Spine", _q_ax(X, 12.0)], ["Head", _q_ax(Y, 16.0)],
					["LeftUpLeg", _q_ax(X, -22.0)], ["LeftLeg", _q_ax(X, 34.0)], ["LeftFoot", _q_ax(X, -12.0)],
					["RightUpLeg", _q_ax(X, 8.0)], ["RightLeg", _q_ax(X, 24.0)], ["RightFoot", _q_ax(X, -22.0)],
					["LeftArm", _q_ax(X, -74.0) * _q_ax(Y, -26.0)], ["LeftForeArm", _q_ax(X, -102.0)],
					["RightArm", _q_ax(X, -32.0) * _q_ax(Z, 16.0)], ["RightForeArm", _q_ax(X, -66.0)],
				]},
			]

		"andaru_beetle_lance_couch":
			# Braced chitin-lance shock couch: RightArm clamps lance shaft under armpit,
			# LeftArm locks ash-nomad curved shield across chest, rhythmic mount/stride surge.
			var couch_a := [
				["Hips", _q_ax(Y, -24.0)],
				["Spine", _q_ax(X, 22.0) * _q_ax(Y, 10.0)], ["Spine1", _q_ax(X, 10.0)],
				["Neck", _q_ax(X, -18.0)], ["Head", _q_ax(Y, 14.0) * _q_ax(X, -10.0)],
				["LeftUpLeg", _q_ax(Y, 18.0) * _q_ax(X, -36.0)], ["LeftLeg", _q_ax(X, 58.0)], ["LeftFoot", _q_ax(X, -20.0)],
				["RightUpLeg", _q_ax(Y, -16.0) * _q_ax(X, -12.0)], ["RightLeg", _q_ax(X, 42.0)], ["RightFoot", _q_ax(X, -28.0)],
				["LeftArm", _q_ax(X, -64.0) * _q_ax(Y, -32.0)], ["LeftForeArm", _q_ax(X, -88.0)],
				["RightShoulder", _q_ax(Y, 12.0)],
				["RightArm", _q_ax(X, 14.0) * _q_ax(Z, 8.0)], ["RightForeArm", _q_ax(X, -96.0)], ["RightHand", _q_ax(X, 14.0)],
			]
			var couch_b := [
				["Hips", _q_ax(Y, -20.0)],
				["Spine", _q_ax(X, 26.0) * _q_ax(Y, 12.0)], ["Spine1", _q_ax(X, 12.0)],
				["Neck", _q_ax(X, -20.0)], ["Head", _q_ax(Y, 10.0) * _q_ax(X, -12.0)],
				["LeftUpLeg", _q_ax(Y, 18.0) * _q_ax(X, -40.0)], ["LeftLeg", _q_ax(X, 64.0)], ["LeftFoot", _q_ax(X, -22.0)],
				["RightUpLeg", _q_ax(Y, -16.0) * _q_ax(X, -8.0)], ["RightLeg", _q_ax(X, 38.0)], ["RightFoot", _q_ax(X, -30.0)],
				["LeftArm", _q_ax(X, -68.0) * _q_ax(Y, -34.0)], ["LeftForeArm", _q_ax(X, -92.0)],
				["RightShoulder", _q_ax(Y, 16.0)],
				["RightArm", _q_ax(X, 6.0) * _q_ax(Z, 6.0)], ["RightForeArm", _q_ax(X, -92.0)], ["RightHand", _q_ax(X, 18.0)],
			]
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.14, 0.0), "turns": couch_a},
				{"t": 0.45, "hips": Vector3(0.0, -0.17, 0.07), "turns": couch_b},
				{"t": 0.95, "hips": Vector3(0.0, -0.13, -0.02), "turns": couch_a},
				{"t": 1.30, "hips": Vector3(0.0, -0.16, 0.05), "turns": couch_b},
				{"t": 1.60, "hips": Vector3(0.0, -0.14, 0.0), "turns": couch_a},
			]

		# ======================================================================
		# ISLANDERS (4)
		# ======================================================================
		"islander_tebutebu_shark_sweep":
			# Fierce shark-tooth `tebutebu` diagonal sweep & saw-tooth draw-rip while
			# LeftArm parries high-center with shell `kapkap` buckler.
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.07, 0.0), "turns": [
					["Hips", _q_ax(Y, -22.0)], ["Spine", _q_ax(X, 10.0)], ["Head", _q_ax(Y, 20.0)],
					["LeftUpLeg", _q_ax(X, -24.0)], ["LeftLeg", _q_ax(X, 38.0)], ["LeftFoot", _q_ax(X, -14.0)],
					["RightUpLeg", _q_ax(X, 6.0)], ["RightLeg", _q_ax(X, 26.0)], ["RightFoot", _q_ax(X, -24.0)],
					["LeftArm", _q_ax(X, -58.0) * _q_ax(Y, -24.0)], ["LeftForeArm", _q_ax(X, -76.0)],
					["RightArm", _q_ax(X, -52.0) * _q_ax(Z, 26.0)], ["RightForeArm", _q_ax(X, -72.0)],
				]},
				{"t": 0.24, "hips": Vector3(-0.04, -0.12, -0.06), "turns": [
					["Hips", _q_ax(Y, -44.0)],
					["Spine", _q_ax(Y, -18.0) * _q_ax(X, 6.0)], ["Head", _q_ax(Y, 44.0)],
					["LeftUpLeg", _q_ax(X, -28.0)], ["LeftLeg", _q_ax(X, 42.0)], ["LeftFoot", _q_ax(X, -14.0)],
					["RightUpLeg", _q_ax(X, -6.0)], ["RightLeg", _q_ax(X, 46.0)], ["RightFoot", _q_ax(X, -32.0)],
					["LeftArm", _q_ax(X, -72.0) * _q_ax(Y, -32.0)], ["LeftForeArm", _q_ax(X, -86.0)],
					["RightShoulder", _q_ax(Z, 16.0) * _q_ax(Y, -18.0)],
					["RightArm", _q_ax(X, -108.0) * _q_ax(Z, 44.0)], ["RightForeArm", _q_ax(X, -84.0)], ["RightHand", _q_ax(X, -18.0)],
				]},
				{"t": 0.46, "hips": Vector3(0.05, -0.14, 0.16), "turns": [
					["Hips", _q_ax(Y, 34.0)],
					["Spine", _q_ax(Y, 22.0) * _q_ax(X, 20.0)], ["Spine1", _q_ax(Y, 12.0)],
					["Head", _q_ax(Y, -42.0) * _q_ax(X, -10.0)],
					["LeftUpLeg", _q_ax(X, -44.0)], ["LeftLeg", _q_ax(X, 64.0)], ["LeftFoot", _q_ax(X, -20.0)],
					["RightUpLeg", _q_ax(X, 24.0)], ["RightLeg", _q_ax(X, 22.0)], ["RightFoot", _q_ax(X, -38.0)],
					["LeftArm", _q_ax(X, -28.0) * _q_ax(Z, -32.0)], ["LeftForeArm", _q_ax(X, -72.0)],
					["RightArm", _q_ax(X, -68.0) * _q_ax(Y, -48.0)], ["RightForeArm", _q_ax(X, -22.0)], ["RightHand", _q_ax(X, 28.0)],
				]},
				{"t": 0.72, "hips": Vector3(-0.02, -0.11, 0.06), "turns": [
					# Signature shark-tooth ripping back-draw across flank!
					["Hips", _q_ax(Y, -18.0)],
					["Spine", _q_ax(Y, -14.0) * _q_ax(X, 14.0)], ["Head", _q_ax(Y, 26.0)],
					["LeftUpLeg", _q_ax(X, -32.0)], ["LeftLeg", _q_ax(X, 48.0)], ["LeftFoot", _q_ax(X, -16.0)],
					["RightUpLeg", _q_ax(X, 12.0)], ["RightLeg", _q_ax(X, 30.0)], ["RightFoot", _q_ax(X, -28.0)],
					["LeftArm", _q_ax(X, -64.0) * _q_ax(Y, -28.0)], ["LeftForeArm", _q_ax(X, -82.0)],
					["RightArm", _q_ax(X, -36.0) * _q_ax(Z, 38.0)], ["RightForeArm", _q_ax(X, -58.0)], ["RightHand", _q_ax(X, 16.0)],
				]},
				{"t": 1.08, "hips": Vector3(0.0, -0.07, 0.0), "turns": [
					["Hips", _q_ax(Y, -22.0)], ["Spine", _q_ax(X, 10.0)], ["Head", _q_ax(Y, 20.0)],
					["LeftUpLeg", _q_ax(X, -24.0)], ["LeftLeg", _q_ax(X, 38.0)], ["LeftFoot", _q_ax(X, -14.0)],
					["RightUpLeg", _q_ax(X, 6.0)], ["RightLeg", _q_ax(X, 26.0)], ["RightFoot", _q_ax(X, -24.0)],
					["LeftArm", _q_ax(X, -58.0) * _q_ax(Y, -24.0)], ["LeftForeArm", _q_ax(X, -76.0)],
					["RightArm", _q_ax(X, -52.0) * _q_ax(Z, 26.0)], ["RightForeArm", _q_ax(X, -72.0)],
				]},
			]

		"islander_karakoa_war_paddle_stroke":
			# Outrigger `karakoa` / `korakora` war-galley synchronized `valapo` paddle stroke:
			# top T-grip in RightHand, lower shaft in LeftHand, deep gunwale catch & drive!
			var catch_p := [
				["Hips", _q_ax(Y, -16.0)],
				["Spine", _q_ax(X, 32.0) * _q_ax(Y, -14.0)], ["Spine1", _q_ax(X, 14.0)],
				["Neck", _q_ax(X, -24.0)], ["Head", _q_ax(X, -12.0) * _q_ax(Y, 18.0)],
				["LeftUpLeg", _q_ax(X, -48.0) * _q_ax(Y, 14.0)], ["LeftLeg", _q_ax(X, 74.0)], ["LeftFoot", _q_ax(X, -24.0)],
				["RightUpLeg", _q_ax(X, -28.0)], ["RightLeg", _q_ax(X, 54.0)], ["RightFoot", _q_ax(X, -22.0)],
				["RightArm", _q_ax(X, -104.0) * _q_ax(Y, -18.0)], ["RightForeArm", _q_ax(X, -46.0)],
				["LeftArm", _q_ax(X, -68.0) * _q_ax(Z, -18.0)], ["LeftForeArm", _q_ax(X, -16.0)],
			]
			return [
				{"t": 0.00, "hips": Vector3(0.02, -0.18, 0.06), "turns": catch_p},
				{"t": 0.42, "hips": Vector3(0.0, -0.20, -0.04), "turns": [
					["Hips", _q_ax(Y, -6.0)],
					["Spine", _q_ax(X, 14.0) * _q_ax(Y, 6.0)], ["Spine1", _q_ax(X, 6.0)],
					["Neck", _q_ax(X, -10.0)], ["Head", _q_ax(Y, -4.0)],
					["LeftUpLeg", _q_ax(X, -42.0) * _q_ax(Y, 14.0)], ["LeftLeg", _q_ax(X, 66.0)], ["LeftFoot", _q_ax(X, -22.0)],
					["RightUpLeg", _q_ax(X, -32.0)], ["RightLeg", _q_ax(X, 58.0)], ["RightFoot", _q_ax(X, -24.0)],
					["RightArm", _q_ax(X, -76.0) * _q_ax(Y, -10.0)], ["RightForeArm", _q_ax(X, -62.0)],
					["LeftArm", _q_ax(X, -18.0) * _q_ax(Z, -22.0)], ["LeftForeArm", _q_ax(X, -38.0)],
				]},
				{"t": 0.78, "hips": Vector3(-0.02, -0.16, -0.10), "turns": [
					["Hips", _q_ax(Y, 8.0)],
					["Spine", _q_ax(X, -8.0) * _q_ax(Y, 14.0)],
					["Head", _q_ax(X, 8.0) * _q_ax(Y, -14.0)],
					["LeftUpLeg", _q_ax(X, -34.0) * _q_ax(Y, 14.0)], ["LeftLeg", _q_ax(X, 58.0)], ["LeftFoot", _q_ax(X, -20.0)],
					["RightUpLeg", _q_ax(X, -36.0)], ["RightLeg", _q_ax(X, 62.0)], ["RightFoot", _q_ax(X, -24.0)],
					["RightArm", _q_ax(X, -48.0) * _q_ax(Z, 14.0)], ["RightForeArm", _q_ax(X, -78.0)],
					["LeftArm", _q_ax(X, 24.0) * _q_ax(Z, -20.0)], ["LeftForeArm", _q_ax(X, -64.0)], ["LeftHand", _q_ax(Y, 32.0)],
				]},
				{"t": 1.06, "hips": Vector3(0.01, -0.15, -0.01), "turns": [
					["Hips", _q_ax(Y, -8.0)], ["Spine", _q_ax(X, 18.0)], ["Head", _q_ax(Y, 8.0)],
					["LeftUpLeg", _q_ax(X, -42.0) * _q_ax(Y, 14.0)], ["LeftLeg", _q_ax(X, 66.0)], ["LeftFoot", _q_ax(X, -22.0)],
					["RightUpLeg", _q_ax(X, -30.0)], ["RightLeg", _q_ax(X, 56.0)], ["RightFoot", _q_ax(X, -22.0)],
					["RightArm", _q_ax(X, -88.0) * _q_ax(Y, -14.0)], ["RightForeArm", _q_ax(X, -58.0)],
					["LeftArm", _q_ax(X, -42.0) * _q_ax(Z, -22.0)], ["LeftForeArm", _q_ax(X, -44.0)],
				]},
				{"t": 1.30, "hips": Vector3(0.02, -0.18, 0.06), "turns": catch_p},
			]

		"islander_kava_cup_clap_toast":
			# Ceremonial `cobocobo` cupped-palm clap (x2), respectful two-hand raise of
			# coconut `kava` bowl to brow, drink, and ancestor libation tilt!
			var clap_open := [
				["Spine", _q_ax(X, 8.0)], ["Head", _q_ax(X, 10.0)],
				["LeftUpLeg", _q_ax(X, -10.0)], ["LeftLeg", _q_ax(X, 18.0)], ["LeftFoot", _q_ax(X, -8.0)],
				["RightUpLeg", _q_ax(X, -10.0)], ["RightLeg", _q_ax(X, 18.0)], ["RightFoot", _q_ax(X, -8.0)],
				["LeftArm", _q_ax(X, -48.0) * _q_ax(Z, -18.0)], ["LeftForeArm", _q_ax(X, -76.0)],
				["RightArm", _q_ax(X, -48.0) * _q_ax(Z, 18.0)], ["RightForeArm", _q_ax(X, -76.0)],
			]
			var clap_shut := [
				["Spine", _q_ax(X, 12.0)], ["Head", _q_ax(X, 14.0)],
				["LeftUpLeg", _q_ax(X, -12.0)], ["LeftLeg", _q_ax(X, 22.0)], ["LeftFoot", _q_ax(X, -10.0)],
				["RightUpLeg", _q_ax(X, -12.0)], ["RightLeg", _q_ax(X, 22.0)], ["RightFoot", _q_ax(X, -10.0)],
				["LeftArm", _q_ax(X, -56.0) * _q_ax(Y, -26.0)], ["LeftForeArm", _q_ax(X, -86.0)],
				["RightArm", _q_ax(X, -56.0) * _q_ax(Y, 26.0)], ["RightForeArm", _q_ax(X, -86.0)],
			]
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.03, 0.0), "turns": clap_open},
				{"t": 0.28, "hips": Vector3(0.0, -0.04, 0.0), "turns": clap_shut},
				{"t": 0.52, "hips": Vector3(0.0, -0.03, 0.0), "turns": clap_open},
				{"t": 0.78, "hips": Vector3(0.0, -0.04, 0.0), "turns": clap_shut},
				{"t": 1.32, "hips": Vector3(0.0, -0.02, 0.0), "turns": [
					["Spine", _q_ax(X, -6.0)], ["Head", _q_ax(X, -18.0)],
					["LeftUpLeg", _q_ax(X, -8.0)], ["LeftLeg", _q_ax(X, 16.0)], ["LeftFoot", _q_ax(X, -8.0)],
					["RightUpLeg", _q_ax(X, -8.0)], ["RightLeg", _q_ax(X, 16.0)], ["RightFoot", _q_ax(X, -8.0)],
					["LeftArm", _q_ax(X, -86.0) * _q_ax(Y, -24.0)], ["LeftForeArm", _q_ax(X, -98.0)],
					["RightArm", _q_ax(X, -86.0) * _q_ax(Y, 24.0)], ["RightForeArm", _q_ax(X, -98.0)],
				]},
				{"t": 1.92, "hips": Vector3(0.0, -0.06, 0.03), "turns": [
					["Spine", _q_ax(X, 16.0)], ["Head", _q_ax(X, 18.0)],
					["LeftUpLeg", _q_ax(X, -16.0)], ["LeftLeg", _q_ax(X, 28.0)], ["LeftFoot", _q_ax(X, -12.0)],
					["RightUpLeg", _q_ax(X, -16.0)], ["RightLeg", _q_ax(X, 28.0)], ["RightFoot", _q_ax(X, -12.0)],
					["LeftArm", _q_ax(X, -34.0) * _q_ax(Z, -12.0)], ["LeftForeArm", _q_ax(X, -52.0)],
					["RightArm", _q_ax(X, -42.0) * _q_ax(Z, 8.0)], ["RightForeArm", _q_ax(X, -36.0)], ["RightHand", _q_ax(Z, 48.0)],
				]},
				{"t": 2.50, "hips": Vector3(0.0, -0.03, 0.0), "turns": clap_open},
			]

		"islander_conch_pu_blast":
			# Deep diaphragm inhale, raising a giant Triton conch shell (`pu`) with both hands
			# to lips and arching skyward for a resonant reef-fleet signal blast!
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.04, 0.0), "turns": [
					["Hips", _q_ax(Y, -10.0)], ["Spine", _q_ax(X, 6.0)],
					["LeftUpLeg", _q_ax(Y, 12.0) * _q_ax(X, -14.0)], ["LeftLeg", _q_ax(X, 24.0)], ["LeftFoot", _q_ax(X, -10.0)],
					["RightUpLeg", _q_ax(Y, -12.0) * _q_ax(X, -10.0)], ["RightLeg", _q_ax(X, 20.0)], ["RightFoot", _q_ax(X, -10.0)],
					["LeftArm", _q_ax(X, -38.0) * _q_ax(Z, -14.0)], ["LeftForeArm", _q_ax(X, -68.0)],
					["RightArm", _q_ax(X, -40.0) * _q_ax(Z, 14.0)], ["RightForeArm", _q_ax(X, -70.0)],
				]},
				{"t": 0.55, "hips": Vector3(0.0, -0.06, -0.02), "turns": [
					["Hips", _q_ax(Y, -12.0)], ["Spine", _q_ax(X, 14.0)], ["Head", _q_ax(X, 12.0)],
					["LeftUpLeg", _q_ax(Y, 12.0) * _q_ax(X, -18.0)], ["LeftLeg", _q_ax(X, 30.0)], ["LeftFoot", _q_ax(X, -12.0)],
					["RightUpLeg", _q_ax(Y, -12.0) * _q_ax(X, -14.0)], ["RightLeg", _q_ax(X, 26.0)], ["RightFoot", _q_ax(X, -12.0)],
					["LeftArm", _q_ax(X, -58.0) * _q_ax(Y, -22.0)], ["LeftForeArm", _q_ax(X, -92.0)],
					["RightArm", _q_ax(X, -60.0) * _q_ax(Y, 22.0)], ["RightForeArm", _q_ax(X, -94.0)],
				]},
				{"t": 1.15, "hips": Vector3(0.0, -0.02, 0.04), "turns": [
					["Hips", _q_ax(Y, -8.0)],
					["Spine", _q_ax(X, -14.0)], ["Spine1", _q_ax(X, -10.0)], ["Spine2", _q_ax(X, -6.0)],
					["Neck", _q_ax(X, -14.0)], ["Head", _q_ax(X, -20.0)],
					["LeftUpLeg", _q_ax(Y, 12.0) * _q_ax(X, -12.0)], ["LeftLeg", _q_ax(X, 20.0)], ["LeftFoot", _q_ax(X, -8.0)],
					["RightUpLeg", _q_ax(Y, -12.0) * _q_ax(X, -6.0)], ["RightLeg", _q_ax(X, 16.0)], ["RightFoot", _q_ax(X, -10.0)],
					["LeftArm", _q_ax(X, -96.0) * _q_ax(Y, -24.0)], ["LeftForeArm", _q_ax(X, -106.0)],
					["RightArm", _q_ax(X, -102.0) * _q_ax(Y, 22.0)], ["RightForeArm", _q_ax(X, -96.0)],
				]},
				{"t": 2.15, "hips": Vector3(0.0, -0.02, 0.05), "turns": [
					["Hips", _q_ax(Y, 6.0)],
					["Spine", _q_ax(X, -16.0) * _q_ax(Y, 8.0)], ["Spine1", _q_ax(X, -10.0)],
					["Neck", _q_ax(X, -14.0)], ["Head", _q_ax(X, -22.0) * _q_ax(Y, 8.0)],
					["LeftUpLeg", _q_ax(Y, 12.0) * _q_ax(X, -12.0)], ["LeftLeg", _q_ax(X, 20.0)], ["LeftFoot", _q_ax(X, -8.0)],
					["RightUpLeg", _q_ax(Y, -12.0) * _q_ax(X, -6.0)], ["RightLeg", _q_ax(X, 16.0)], ["RightFoot", _q_ax(X, -10.0)],
					["LeftArm", _q_ax(X, -98.0) * _q_ax(Y, -24.0)], ["LeftForeArm", _q_ax(X, -106.0)],
					["RightArm", _q_ax(X, -104.0) * _q_ax(Y, 22.0)], ["RightForeArm", _q_ax(X, -96.0)],
				]},
				{"t": 2.80, "hips": Vector3(0.0, -0.04, 0.0), "turns": [
					["Hips", _q_ax(Y, -10.0)], ["Spine", _q_ax(X, 6.0)],
					["LeftUpLeg", _q_ax(Y, 12.0) * _q_ax(X, -14.0)], ["LeftLeg", _q_ax(X, 24.0)], ["LeftFoot", _q_ax(X, -10.0)],
					["RightUpLeg", _q_ax(Y, -12.0) * _q_ax(X, -10.0)], ["RightLeg", _q_ax(X, 20.0)], ["RightFoot", _q_ax(X, -10.0)],
					["LeftArm", _q_ax(X, -38.0) * _q_ax(Z, -14.0)], ["LeftForeArm", _q_ax(X, -68.0)],
					["RightArm", _q_ax(X, -40.0) * _q_ax(Z, 14.0)], ["RightForeArm", _q_ax(X, -70.0)],
				]},
			]

		# ======================================================================
		# HOOKFLEET (2)
		# ======================================================================
		"hookfleet_salvage_torch_cut":
			# Braced Port Mira salvage-crew crouch tracing a steady oxy-naphtha cutting torch
			# vertically and horizontally through Ancient hull plate, head tilted back from slag sparks.
			var cut_hi := [
				["Hips", _q_ax(Y, -18.0)],
				["Spine", _q_ax(X, 18.0)], ["Spine1", _q_ax(X, 8.0)],
				["Neck", _q_ax(X, -10.0)], ["Head", _q_ax(Y, 18.0) * _q_ax(Z, -10.0)],
				["LeftUpLeg", _q_ax(X, -38.0) * _q_ax(Y, 14.0)], ["LeftLeg", _q_ax(X, 62.0)], ["LeftFoot", _q_ax(X, -22.0)],
				["RightUpLeg", _q_ax(X, -18.0)], ["RightLeg", _q_ax(X, 46.0)], ["RightFoot", _q_ax(X, -28.0)],
				["RightArm", _q_ax(X, -78.0) * _q_ax(Y, -12.0)], ["RightForeArm", _q_ax(X, -44.0)],
				["LeftArm", _q_ax(X, -82.0) * _q_ax(Y, -28.0)], ["LeftForeArm", _q_ax(X, -52.0)],
			]
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.16, 0.02), "turns": cut_hi},
				{"t": 0.68, "hips": Vector3(0.0, -0.22, 0.05), "turns": [
					["Hips", _q_ax(Y, -16.0)],
					["Spine", _q_ax(X, 26.0)], ["Spine1", _q_ax(X, 12.0)],
					["Neck", _q_ax(X, -8.0)], ["Head", _q_ax(Y, 16.0) * _q_ax(X, 10.0)],
					["LeftUpLeg", _q_ax(X, -46.0) * _q_ax(Y, 14.0)], ["LeftLeg", _q_ax(X, 74.0)], ["LeftFoot", _q_ax(X, -26.0)],
					["RightUpLeg", _q_ax(X, -26.0)], ["RightLeg", _q_ax(X, 58.0)], ["RightFoot", _q_ax(X, -32.0)],
					["RightArm", _q_ax(X, -54.0) * _q_ax(Y, -10.0)], ["RightForeArm", _q_ax(X, -36.0)],
					["LeftArm", _q_ax(X, -58.0) * _q_ax(Y, -26.0)], ["LeftForeArm", _q_ax(X, -44.0)],
				]},
				{"t": 1.36, "hips": Vector3(0.03, -0.20, 0.04), "turns": [
					["Hips", _q_ax(Y, -4.0)],
					["Spine", _q_ax(X, 22.0) * _q_ax(Y, 10.0)], ["Spine1", _q_ax(X, 10.0)],
					["Neck", _q_ax(X, -10.0)], ["Head", _q_ax(Y, 4.0) * _q_ax(Z, -12.0)],
					["LeftUpLeg", _q_ax(X, -42.0) * _q_ax(Y, 14.0)], ["LeftLeg", _q_ax(X, 68.0)], ["LeftFoot", _q_ax(X, -24.0)],
					["RightUpLeg", _q_ax(X, -22.0)], ["RightLeg", _q_ax(X, 52.0)], ["RightFoot", _q_ax(X, -30.0)],
					["RightArm", _q_ax(X, -66.0) * _q_ax(Y, 8.0)], ["RightForeArm", _q_ax(X, -40.0)],
					["LeftArm", _q_ax(X, -70.0) * _q_ax(Y, -12.0)], ["LeftForeArm", _q_ax(X, -50.0)],
				]},
				{"t": 2.00, "hips": Vector3(0.0, -0.16, 0.02), "turns": cut_hi},
			]

		"hookfleet_truce_seal_decree":
			# Admiralty / Port Mira Truce Enforcer snaps to attention, rests LeftHand on
			# boarding-cutlass pommel, and thrusts the brass-sealed Truce Charter overhead!
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.03, 0.0), "turns": [
					["Hips", _q_ax(Y, -10.0)], ["Spine", _q_ax(X, 4.0)],
					["LeftUpLeg", _q_ax(X, -10.0)], ["LeftLeg", _q_ax(X, 18.0)], ["LeftFoot", _q_ax(X, -8.0)],
					["RightUpLeg", _q_ax(X, -8.0)], ["RightLeg", _q_ax(X, 16.0)], ["RightFoot", _q_ax(X, -8.0)],
					["LeftArm", _q_ax(X, -18.0) * _q_ax(Z, -18.0)], ["LeftForeArm", _q_ax(X, -72.0)],
					["RightArm", _q_ax(X, -42.0) * _q_ax(Z, 12.0)], ["RightForeArm", _q_ax(X, -78.0)],
				]},
				{"t": 0.48, "hips": Vector3(0.0, -0.05, 0.04), "turns": [
					["Hips", _q_ax(Y, -6.0)], ["Spine", _q_ax(X, -4.0)], ["Head", _q_ax(X, -6.0)],
					["LeftUpLeg", _q_ax(X, -14.0)], ["LeftLeg", _q_ax(X, 24.0)], ["LeftFoot", _q_ax(X, -10.0)],
					["RightUpLeg", _q_ax(X, 6.0)], ["RightLeg", _q_ax(X, 14.0)], ["RightFoot", _q_ax(X, -20.0)],
					["LeftArm", _q_ax(X, 14.0) * _q_ax(Z, -26.0)], ["LeftForeArm", _q_ax(X, -88.0)],
					["RightArm", _q_ax(X, -68.0) * _q_ax(Y, 16.0)], ["RightForeArm", _q_ax(X, -86.0)],
				]},
				{"t": 1.05, "hips": Vector3(0.0, -0.01, 0.06), "turns": [
					["Hips", _q_ax(Y, 12.0)],
					["Spine", _q_ax(X, -10.0)], ["Spine1", _q_ax(X, -6.0)],
					["Head", _q_ax(Y, -10.0) * _q_ax(X, -10.0)],
					["LeftUpLeg", _q_ax(X, -10.0)], ["LeftLeg", _q_ax(X, 18.0)], ["LeftFoot", _q_ax(X, -8.0)],
					["RightUpLeg", _q_ax(X, 8.0)], ["RightLeg", _q_ax(X, 12.0)], ["RightFoot", _q_ax(X, -20.0)],
					["LeftArm", _q_ax(X, 16.0) * _q_ax(Z, -28.0)], ["LeftForeArm", _q_ax(X, -92.0)],
					["RightShoulder", _q_ax(Z, 18.0)],
					["RightArm", _q_ax(X, -138.0) * _q_ax(Z, 14.0)], ["RightForeArm", _q_ax(X, -18.0)], ["RightHand", _q_ax(Y, -24.0)],
				]},
				{"t": 1.85, "hips": Vector3(0.0, -0.01, 0.06), "turns": [
					["Hips", _q_ax(Y, 8.0)],
					["Spine", _q_ax(X, -8.0)], ["Spine1", _q_ax(X, -6.0)],
					["Head", _q_ax(Y, 12.0) * _q_ax(X, -8.0)],
					["LeftUpLeg", _q_ax(X, -10.0)], ["LeftLeg", _q_ax(X, 18.0)], ["LeftFoot", _q_ax(X, -8.0)],
					["RightUpLeg", _q_ax(X, 8.0)], ["RightLeg", _q_ax(X, 12.0)], ["RightFoot", _q_ax(X, -20.0)],
					["LeftArm", _q_ax(X, 16.0) * _q_ax(Z, -28.0)], ["LeftForeArm", _q_ax(X, -92.0)],
					["RightShoulder", _q_ax(Z, 18.0)],
					["RightArm", _q_ax(X, -134.0) * _q_ax(Z, 16.0)], ["RightForeArm", _q_ax(X, -22.0)], ["RightHand", _q_ax(Y, -18.0)],
				]},
				{"t": 2.40, "hips": Vector3(0.0, -0.03, 0.0), "turns": [
					["Hips", _q_ax(Y, -10.0)], ["Spine", _q_ax(X, 4.0)],
					["LeftUpLeg", _q_ax(X, -10.0)], ["LeftLeg", _q_ax(X, 18.0)], ["LeftFoot", _q_ax(X, -8.0)],
					["RightUpLeg", _q_ax(X, -8.0)], ["RightLeg", _q_ax(X, 16.0)], ["RightFoot", _q_ax(X, -8.0)],
					["LeftArm", _q_ax(X, -18.0) * _q_ax(Z, -18.0)], ["LeftForeArm", _q_ax(X, -72.0)],
					["RightArm", _q_ax(X, -42.0) * _q_ax(Z, 12.0)], ["RightForeArm", _q_ax(X, -78.0)],
				]},
			]

		# ======================================================================
		# MARINERS & PIRATES (3)
		# ======================================================================
		"pirate_lantaka_swivel_brace_fire":
			# Wide sea-legs brace aiming a rail-mounted bronze `lantaka` swivel with LeftHand,
			# touching linstock to vent with RightHand, and absorbing cannon recoil at t=0.52!
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.10, 0.0), "turns": [
					["Hips", _q_ax(Y, -26.0)], ["Spine", _q_ax(X, 16.0)], ["Head", _q_ax(Y, 24.0) * _q_ax(X, 8.0)],
					["LeftUpLeg", _q_ax(Y, 16.0) * _q_ax(X, -32.0)], ["LeftLeg", _q_ax(X, 52.0)], ["LeftFoot", _q_ax(X, -18.0)],
					["RightUpLeg", _q_ax(Y, -16.0) * _q_ax(X, 8.0)], ["RightLeg", _q_ax(X, 34.0)], ["RightFoot", _q_ax(X, -32.0)],
					["LeftArm", _q_ax(X, -76.0) * _q_ax(Z, -12.0)], ["LeftForeArm", _q_ax(X, -32.0)],
					["RightArm", _q_ax(X, -58.0) * _q_ax(Z, 24.0)], ["RightForeArm", _q_ax(X, -64.0)],
				]},
				{"t": 0.36, "hips": Vector3(0.0, -0.12, 0.04), "turns": [
					["Hips", _q_ax(Y, -22.0)], ["Spine", _q_ax(X, 22.0)], ["Head", _q_ax(Y, 22.0) * _q_ax(X, 12.0)],
					["LeftUpLeg", _q_ax(Y, 16.0) * _q_ax(X, -36.0)], ["LeftLeg", _q_ax(X, 58.0)], ["LeftFoot", _q_ax(X, -20.0)],
					["RightUpLeg", _q_ax(Y, -16.0) * _q_ax(X, 10.0)], ["RightLeg", _q_ax(X, 36.0)], ["RightFoot", _q_ax(X, -34.0)],
					["LeftArm", _q_ax(X, -78.0) * _q_ax(Z, -10.0)], ["LeftForeArm", _q_ax(X, -28.0)],
					["RightArm", _q_ax(X, -82.0) * _q_ax(Y, -16.0)], ["RightForeArm", _q_ax(X, -36.0)], ["RightHand", _q_ax(X, 24.0)],
				]},
				{"t": 0.52, "hips": Vector3(-0.03, -0.15, -0.12), "turns": [
					# Cannon discharge recoil jolt!
					["Hips", _q_ax(Y, -34.0)],
					["Spine", _q_ax(X, -18.0) * _q_ax(Y, -14.0)], ["Spine1", _q_ax(X, -10.0)],
					["Neck", _q_ax(X, -12.0)], ["Head", _q_ax(Y, 34.0) * _q_ax(Z, 12.0)],
					["LeftUpLeg", _q_ax(Y, 16.0) * _q_ax(X, -22.0)], ["LeftLeg", _q_ax(X, 38.0)], ["LeftFoot", _q_ax(X, -10.0)],
					["RightUpLeg", _q_ax(Y, -16.0) * _q_ax(X, -8.0)], ["RightLeg", _q_ax(X, 56.0)], ["RightFoot", _q_ax(X, -38.0)],
					["LeftArm", _q_ax(X, -52.0) * _q_ax(Z, -24.0)], ["LeftForeArm", _q_ax(X, -78.0)],
					["RightArm", _q_ax(X, -104.0) * _q_ax(Z, 38.0)], ["RightForeArm", _q_ax(X, -62.0)],
				]},
				{"t": 0.92, "hips": Vector3(-0.02, -0.13, -0.06), "turns": [
					["Hips", _q_ax(Y, -28.0)], ["Spine", _q_ax(X, 6.0)], ["Head", _q_ax(Y, 26.0)],
					["LeftUpLeg", _q_ax(Y, 16.0) * _q_ax(X, -28.0)], ["LeftLeg", _q_ax(X, 46.0)], ["LeftFoot", _q_ax(X, -16.0)],
					["RightUpLeg", _q_ax(Y, -16.0) * _q_ax(X, 4.0)], ["RightLeg", _q_ax(X, 42.0)], ["RightFoot", _q_ax(X, -34.0)],
					["LeftArm", _q_ax(X, -66.0) * _q_ax(Z, -16.0)], ["LeftForeArm", _q_ax(X, -54.0)],
					["RightArm", _q_ax(X, -64.0) * _q_ax(Z, 26.0)], ["RightForeArm", _q_ax(X, -68.0)],
				]},
				{"t": 1.45, "hips": Vector3(0.0, -0.10, 0.0), "turns": [
					["Hips", _q_ax(Y, -26.0)], ["Spine", _q_ax(X, 16.0)], ["Head", _q_ax(Y, 24.0) * _q_ax(X, 8.0)],
					["LeftUpLeg", _q_ax(Y, 16.0) * _q_ax(X, -32.0)], ["LeftLeg", _q_ax(X, 52.0)], ["LeftFoot", _q_ax(X, -18.0)],
					["RightUpLeg", _q_ax(Y, -16.0) * _q_ax(X, 8.0)], ["RightLeg", _q_ax(X, 34.0)], ["RightFoot", _q_ax(X, -32.0)],
					["LeftArm", _q_ax(X, -76.0) * _q_ax(Z, -12.0)], ["LeftForeArm", _q_ax(X, -32.0)],
					["RightArm", _q_ax(X, -58.0) * _q_ax(Z, 24.0)], ["RightForeArm", _q_ax(X, -64.0)],
				]},
			]

		"pirate_grapnel_pike_board_pull":
			# Thrusts a hooked `grapnel_boarding_pike` forward to snag gunwale/shield at t=0.42,
			# then digs heels in and wrenches violently backward to haul target off-balance!
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.07, 0.0), "turns": [
					["Hips", _q_ax(Y, 24.0)], ["Spine", _q_ax(X, 10.0)], ["Head", _q_ax(Y, -22.0)],
					["LeftUpLeg", _q_ax(X, -24.0)], ["LeftLeg", _q_ax(X, 38.0)], ["LeftFoot", _q_ax(X, -14.0)],
					["RightUpLeg", _q_ax(X, 10.0)], ["RightLeg", _q_ax(X, 24.0)], ["RightFoot", _q_ax(X, -26.0)],
					["LeftArm", _q_ax(X, -64.0) * _q_ax(Y, -16.0)], ["LeftForeArm", _q_ax(X, -54.0)],
					["RightArm", _q_ax(X, -22.0) * _q_ax(Z, 16.0)], ["RightForeArm", _q_ax(X, -76.0)],
				]},
				{"t": 0.42, "hips": Vector3(0.02, -0.14, 0.22), "turns": [
					["Hips", _q_ax(Y, 12.0)],
					["Spine", _q_ax(X, 28.0)], ["Spine1", _q_ax(X, 12.0)], ["Head", _q_ax(Y, -12.0) * _q_ax(X, -16.0)],
					["LeftUpLeg", _q_ax(X, -52.0)], ["LeftLeg", _q_ax(X, 72.0)], ["LeftFoot", _q_ax(X, -20.0)],
					["RightUpLeg", _q_ax(X, 28.0)], ["RightLeg", _q_ax(X, 18.0)], ["RightFoot", _q_ax(X, -38.0)],
					["LeftArm", _q_ax(X, -92.0) * _q_ax(Y, -10.0)], ["LeftForeArm", _q_ax(X, -14.0)],
					["RightArm", _q_ax(X, -78.0) * _q_ax(Y, 10.0)], ["RightForeArm", _q_ax(X, -24.0)],
				]},
				{"t": 0.56, "hips": Vector3(0.01, -0.15, 0.16), "turns": [
					# Hook sets & wrists twist lock!
					["Hips", _q_ax(Y, 18.0)], ["Spine", _q_ax(X, 20.0)], ["Head", _q_ax(Y, -18.0) * _q_ax(X, -10.0)],
					["LeftUpLeg", _q_ax(X, -44.0)], ["LeftLeg", _q_ax(X, 62.0)], ["LeftFoot", _q_ax(X, -18.0)],
					["RightUpLeg", _q_ax(X, 20.0)], ["RightLeg", _q_ax(X, 28.0)], ["RightFoot", _q_ax(X, -34.0)],
					["LeftArm", _q_ax(X, -82.0) * _q_ax(Y, -14.0)], ["LeftForeArm", _q_ax(X, -36.0)], ["LeftHand", _q_ax(Z, -26.0)],
					["RightArm", _q_ax(X, -56.0) * _q_ax(Y, 12.0)], ["RightForeArm", _q_ax(X, -52.0)], ["RightHand", _q_ax(Z, -26.0)],
				]},
				{"t": 0.92, "hips": Vector3(-0.03, -0.18, -0.18), "turns": [
					# Heavy two-handed boarding heave backward!
					["Hips", _q_ax(Y, 34.0)],
					["Spine", _q_ax(X, -22.0) * _q_ax(Y, 12.0)], ["Spine1", _q_ax(X, -10.0)],
					["Head", _q_ax(Y, -34.0) * _q_ax(X, 12.0)],
					["LeftUpLeg", _q_ax(X, -24.0)], ["LeftLeg", _q_ax(X, 18.0)], ["LeftFoot", _q_ax(X, 12.0)],
					["RightUpLeg", _q_ax(X, -16.0)], ["RightLeg", _q_ax(X, 64.0)], ["RightFoot", _q_ax(X, -40.0)],
					["LeftArm", _q_ax(X, -26.0) * _q_ax(Y, -24.0)], ["LeftForeArm", _q_ax(X, -98.0)],
					["RightArm", _q_ax(X, 28.0) * _q_ax(Z, 20.0)], ["RightForeArm", _q_ax(X, -96.0)],
				]},
				{"t": 1.35, "hips": Vector3(0.0, -0.07, 0.0), "turns": [
					["Hips", _q_ax(Y, 24.0)], ["Spine", _q_ax(X, 10.0)], ["Head", _q_ax(Y, -22.0)],
					["LeftUpLeg", _q_ax(X, -24.0)], ["LeftLeg", _q_ax(X, 38.0)], ["LeftFoot", _q_ax(X, -14.0)],
					["RightUpLeg", _q_ax(X, 10.0)], ["RightLeg", _q_ax(X, 24.0)], ["RightFoot", _q_ax(X, -26.0)],
					["LeftArm", _q_ax(X, -64.0) * _q_ax(Y, -16.0)], ["LeftForeArm", _q_ax(X, -54.0)],
					["RightArm", _q_ax(X, -22.0) * _q_ax(Z, 16.0)], ["RightForeArm", _q_ax(X, -76.0)],
				]},
			]

		"pirate_grog_jug_raucous_toast":
			# Boisterous Corsair `Ranjrum` grog-jug skyward salute, head-back swig,
			# and back-of-forearm mouth wipe!
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.04, 0.0), "turns": [
					["Hips", _q_ax(Y, -12.0)], ["Spine", _q_ax(X, 4.0)],
					["LeftUpLeg", _q_ax(Y, 14.0) * _q_ax(X, -12.0)], ["LeftLeg", _q_ax(X, 22.0)], ["LeftFoot", _q_ax(X, -10.0)],
					["RightUpLeg", _q_ax(Y, -14.0) * _q_ax(X, -10.0)], ["RightLeg", _q_ax(X, 20.0)], ["RightFoot", _q_ax(X, -10.0)],
					["LeftArm", _q_ax(X, 12.0) * _q_ax(Z, -26.0)], ["LeftForeArm", _q_ax(X, -84.0)],
					["RightArm", _q_ax(X, -48.0) * _q_ax(Z, 16.0)], ["RightForeArm", _q_ax(X, -74.0)],
				]},
				{"t": 0.58, "hips": Vector3(0.04, -0.02, 0.03), "turns": [
					["Hips", _q_ax(Y, 14.0) * _q_ax(Z, -6.0)],
					["Spine", _q_ax(X, -14.0) * _q_ax(Z, 8.0)], ["Head", _q_ax(X, -16.0) * _q_ax(Y, -12.0)],
					["LeftUpLeg", _q_ax(Y, 14.0) * _q_ax(X, -10.0)], ["LeftLeg", _q_ax(X, 18.0)], ["LeftFoot", _q_ax(X, -8.0)],
					["RightUpLeg", _q_ax(Y, -14.0) * _q_ax(X, -6.0)], ["RightLeg", _q_ax(X, 16.0)], ["RightFoot", _q_ax(X, -10.0)],
					["LeftArm", _q_ax(X, 14.0) * _q_ax(Z, -30.0)], ["LeftForeArm", _q_ax(X, -88.0)],
					["RightShoulder", _q_ax(Z, 20.0)],
					["RightArm", _q_ax(X, -134.0) * _q_ax(Z, 22.0)], ["RightForeArm", _q_ax(X, -28.0)],
				]},
				{"t": 1.32, "hips": Vector3(-0.02, -0.05, -0.02), "turns": [
					["Hips", _q_ax(Y, -8.0)],
					["Spine", _q_ax(X, -18.0)], ["Spine1", _q_ax(X, -8.0)],
					["Neck", _q_ax(X, -16.0)], ["Head", _q_ax(X, -26.0)],
					["LeftUpLeg", _q_ax(Y, 14.0) * _q_ax(X, -14.0)], ["LeftLeg", _q_ax(X, 24.0)], ["LeftFoot", _q_ax(X, -10.0)],
					["RightUpLeg", _q_ax(Y, -14.0) * _q_ax(X, -12.0)], ["RightLeg", _q_ax(X, 22.0)], ["RightFoot", _q_ax(X, -10.0)],
					["LeftArm", _q_ax(X, 12.0) * _q_ax(Z, -26.0)], ["LeftForeArm", _q_ax(X, -84.0)],
					["RightArm", _q_ax(X, -108.0) * _q_ax(Y, 24.0)], ["RightForeArm", _q_ax(X, -112.0)], ["RightHand", _q_ax(Z, 36.0)],
				]},
				{"t": 1.84, "hips": Vector3(0.02, -0.05, 0.02), "turns": [
					# Back-of-LeftForeArm mouth wipe!
					["Hips", _q_ax(Y, -14.0)], ["Spine", _q_ax(X, 10.0)], ["Head", _q_ax(Y, -22.0) * _q_ax(X, 8.0)],
					["LeftUpLeg", _q_ax(Y, 14.0) * _q_ax(X, -14.0)], ["LeftLeg", _q_ax(X, 24.0)], ["LeftFoot", _q_ax(X, -10.0)],
					["RightUpLeg", _q_ax(Y, -14.0) * _q_ax(X, -12.0)], ["RightLeg", _q_ax(X, 22.0)], ["RightFoot", _q_ax(X, -10.0)],
					["LeftArm", _q_ax(X, -82.0) * _q_ax(Y, -34.0)], ["LeftForeArm", _q_ax(X, -104.0)],
					["RightArm", _q_ax(X, -32.0) * _q_ax(Z, 22.0)], ["RightForeArm", _q_ax(X, -58.0)],
				]},
				{"t": 2.30, "hips": Vector3(0.0, -0.04, 0.0), "turns": [
					["Hips", _q_ax(Y, -12.0)], ["Spine", _q_ax(X, 4.0)],
					["LeftUpLeg", _q_ax(Y, 14.0) * _q_ax(X, -12.0)], ["LeftLeg", _q_ax(X, 22.0)], ["LeftFoot", _q_ax(X, -10.0)],
					["RightUpLeg", _q_ax(Y, -14.0) * _q_ax(X, -10.0)], ["RightLeg", _q_ax(X, 20.0)], ["RightFoot", _q_ax(X, -10.0)],
					["LeftArm", _q_ax(X, 12.0) * _q_ax(Z, -26.0)], ["LeftForeArm", _q_ax(X, -84.0)],
					["RightArm", _q_ax(X, -48.0) * _q_ax(Z, 16.0)], ["RightForeArm", _q_ax(X, -74.0)],
				]},
			]

		"seer_flux_staff_divine":
			# Slow arc-sweeping divination holding `seer_floating_lodestone_staff` aloft while tracking flux lines.
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.02, 0.0), "turns": [
					["Hips", _q_ax(Y, -10.0)], ["Spine", _q_ax(X, 4.0) * _q_ax(Y, -8.0)], ["Head", _q_ax(Y, -12.0) * _q_ax(X, -6.0)],
					["LeftArm", _q_ax(X, -24.0) * _q_ax(Z, -18.0)], ["LeftForeArm", _q_ax(X, -58.0)],
					["RightArm", _q_ax(X, -78.0) * _q_ax(Y, -18.0) * _q_ax(Z, 14.0)], ["RightForeArm", _q_ax(X, -38.0)],
				]},
				{"t": 1.40, "hips": Vector3(0.02, -0.01, 0.01), "turns": [
					["Hips", _q_ax(Y, 12.0)], ["Spine", _q_ax(X, -4.0) * _q_ax(Y, 12.0)], ["Head", _q_ax(Y, 14.0) * _q_ax(X, -10.0)],
					["LeftArm", _q_ax(X, -32.0) * _q_ax(Z, -22.0)], ["LeftForeArm", _q_ax(X, -66.0)],
					["RightArm", _q_ax(X, -92.0) * _q_ax(Y, 22.0) * _q_ax(Z, 18.0)], ["RightForeArm", _q_ax(X, -28.0)],
				]},
				{"t": 2.80, "hips": Vector3(0.0, -0.02, 0.0), "turns": [
					["Hips", _q_ax(Y, -10.0)], ["Spine", _q_ax(X, 4.0) * _q_ax(Y, -8.0)], ["Head", _q_ax(Y, -12.0) * _q_ax(X, -6.0)],
					["LeftArm", _q_ax(X, -24.0) * _q_ax(Z, -18.0)], ["LeftForeArm", _q_ax(X, -58.0)],
					["RightArm", _q_ax(X, -78.0) * _q_ax(Y, -18.0) * _q_ax(Z, 14.0)], ["RightForeArm", _q_ax(X, -38.0)],
				]},
			]

		"seer_bismuth_plumb_steady":
			# Calm diamagnetic plumb-bob sighting posture: left arm extended steady, right hand stabilizing elbow.
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.03, 0.0), "turns": [
					["Spine", _q_ax(X, 6.0)], ["Head", _q_ax(X, 10.0) * _q_ax(Y, -8.0)],
					["LeftArm", _q_ax(X, -82.0) * _q_ax(Z, -8.0)], ["LeftForeArm", _q_ax(X, -18.0)],
					["RightArm", _q_ax(X, -42.0) * _q_ax(Y, 24.0)], ["RightForeArm", _q_ax(X, -86.0)],
				]},
				{"t": 1.30, "hips": Vector3(0.0, -0.035, 0.01), "turns": [
					["Spine", _q_ax(X, 8.0) * _q_ax(Y, 4.0)], ["Head", _q_ax(X, 14.0) * _q_ax(Y, 6.0)],
					["LeftArm", _q_ax(X, -86.0) * _q_ax(Z, -6.0)], ["LeftForeArm", _q_ax(X, -14.0)],
					["RightArm", _q_ax(X, -46.0) * _q_ax(Y, 28.0)], ["RightForeArm", _q_ax(X, -90.0)],
				]},
				{"t": 2.60, "hips": Vector3(0.0, -0.03, 0.0), "turns": [
					["Spine", _q_ax(X, 6.0)], ["Head", _q_ax(X, 10.0) * _q_ax(Y, -8.0)],
					["LeftArm", _q_ax(X, -82.0) * _q_ax(Z, -8.0)], ["LeftForeArm", _q_ax(X, -18.0)],
					["RightArm", _q_ax(X, -42.0) * _q_ax(Y, 24.0)], ["RightForeArm", _q_ax(X, -86.0)],
				]},
			]

		"seer_alloy_resonance_anneal":
			# Rhythmic non-ferrous hearth crucible dip, lift, and nephrite quench stroke using bronze tongs.
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.05, 0.0), "turns": [
					["Spine", _q_ax(X, 14.0) * _q_ax(Y, -12.0)], ["Head", _q_ax(X, 16.0)],
					["LeftArm", _q_ax(X, -38.0) * _q_ax(Z, -16.0)], ["LeftForeArm", _q_ax(X, -62.0)],
					["RightArm", _q_ax(X, -56.0) * _q_ax(Z, 12.0)], ["RightForeArm", _q_ax(X, -44.0)],
				]},
				{"t": 1.05, "hips": Vector3(0.02, -0.02, 0.02), "turns": [
					["Spine", _q_ax(X, 6.0) * _q_ax(Y, 16.0)], ["Head", _q_ax(X, 8.0) * _q_ax(Y, 14.0)],
					["LeftArm", _q_ax(X, -52.0) * _q_ax(Z, -12.0)], ["LeftForeArm", _q_ax(X, -76.0)],
					["RightArm", _q_ax(X, -84.0) * _q_ax(Y, 18.0)], ["RightForeArm", _q_ax(X, -28.0)],
				]},
				{"t": 2.20, "hips": Vector3(0.0, -0.05, 0.0), "turns": [
					["Spine", _q_ax(X, 14.0) * _q_ax(Y, -12.0)], ["Head", _q_ax(X, 16.0)],
					["LeftArm", _q_ax(X, -38.0) * _q_ax(Z, -16.0)], ["LeftForeArm", _q_ax(X, -62.0)],
					["RightArm", _q_ax(X, -56.0) * _q_ax(Z, 12.0)], ["RightForeArm", _q_ax(X, -44.0)],
				]},
			]

		"seer_extraplanar_ward_plant":
			# Defensive anti-extraplanar combat action: raise bronze phase-ward rod high, then drive it into the earth.
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.04, 0.0), "turns": [
					["Hips", _q_ax(Y, -14.0)], ["Spine", _q_ax(X, 8.0)],
					["LeftUpLeg", _q_ax(X, -14.0)], ["LeftLeg", _q_ax(X, 24.0)],
					["RightUpLeg", _q_ax(X, -10.0)], ["RightLeg", _q_ax(X, 18.0)],
					["LeftArm", _q_ax(X, -52.0) * _q_ax(Z, -18.0)], ["LeftForeArm", _q_ax(X, -72.0)],
					["RightArm", _q_ax(X, -62.0) * _q_ax(Z, 14.0)], ["RightForeArm", _q_ax(X, -68.0)],
				]},
				{"t": 0.34, "hips": Vector3(0.0, 0.02, -0.03), "turns": [
					["Hips", _q_ax(Y, 8.0)], ["Spine", _q_ax(X, -14.0)], ["Head", _q_ax(X, -14.0)],
					["LeftArm", _q_ax(X, -138.0) * _q_ax(Z, -14.0)], ["LeftForeArm", _q_ax(X, -24.0)],
					["RightArm", _q_ax(X, -144.0) * _q_ax(Z, 14.0)], ["RightForeArm", _q_ax(X, -22.0)],
				]},
				{"t": 0.56, "hips": Vector3(0.0, -0.14, 0.08), "turns": [
					["Hips", _q_ax(Y, -6.0)], ["Spine", _q_ax(X, 24.0)], ["Head", _q_ax(X, 10.0)],
					["LeftUpLeg", _q_ax(X, -32.0)], ["LeftLeg", _q_ax(X, 46.0)],
					["RightUpLeg", _q_ax(X, 12.0)], ["RightLeg", _q_ax(X, 22.0)],
					["LeftArm", _q_ax(X, -42.0) * _q_ax(Z, -10.0)], ["LeftForeArm", _q_ax(X, -34.0)],
					["RightArm", _q_ax(X, -46.0) * _q_ax(Z, 10.0)], ["RightForeArm", _q_ax(X, -32.0)],
				]},
				{"t": 1.40, "hips": Vector3(0.0, -0.04, 0.0), "turns": [
					["Hips", _q_ax(Y, -14.0)], ["Spine", _q_ax(X, 8.0)],
					["LeftArm", _q_ax(X, -52.0) * _q_ax(Z, -18.0)], ["LeftForeArm", _q_ax(X, -72.0)],
					["RightArm", _q_ax(X, -62.0) * _q_ax(Z, 14.0)], ["RightForeArm", _q_ax(X, -68.0)],
				]},
			]

		"seer_punch_tape_read":
			# Two-handed inspection of `seer_context_window_punch_reel` with subtle head scan & indexing crank.
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.02, 0.0), "turns": [
					["Spine", _q_ax(X, 10.0)], ["Head", _q_ax(X, 22.0) * _q_ax(Y, -10.0)],
					["LeftArm", _q_ax(X, -52.0) * _q_ax(Z, -14.0)], ["LeftForeArm", _q_ax(X, -82.0)],
					["RightArm", _q_ax(X, -48.0) * _q_ax(Z, 14.0)], ["RightForeArm", _q_ax(X, -88.0)],
				]},
				{"t": 1.25, "hips": Vector3(0.0, -0.025, 0.01), "turns": [
					["Spine", _q_ax(X, 12.0)], ["Head", _q_ax(X, 24.0) * _q_ax(Y, 12.0)],
					["LeftArm", _q_ax(X, -54.0) * _q_ax(Z, -12.0)], ["LeftForeArm", _q_ax(X, -84.0)],
					["RightArm", _q_ax(X, -56.0) * _q_ax(Z, 18.0)], ["RightForeArm", _q_ax(X, -76.0)],
				]},
				{"t": 2.50, "hips": Vector3(0.0, -0.02, 0.0), "turns": [
					["Spine", _q_ax(X, 10.0)], ["Head", _q_ax(X, 22.0) * _q_ax(Y, -10.0)],
					["LeftArm", _q_ax(X, -52.0) * _q_ax(Z, -14.0)], ["LeftForeArm", _q_ax(X, -82.0)],
					["RightArm", _q_ax(X, -48.0) * _q_ax(Z, 14.0)], ["RightForeArm", _q_ax(X, -88.0)],
				]},
			]

		"as_amber_tally_stamp":
			# Official Court of the Amber Seal chancery wax-matrix strike & firm downward seal press.
			return [
				{"t": 0.00, "hips": Vector3(0.0, -0.03, 0.0), "turns": [
					["Spine", _q_ax(X, 8.0)], ["Head", _q_ax(X, 16.0)],
					["LeftArm", _q_ax(X, -44.0) * _q_ax(Z, -16.0)], ["LeftForeArm", _q_ax(X, -78.0)],
					["RightArm", _q_ax(X, -48.0) * _q_ax(Z, 16.0)], ["RightForeArm", _q_ax(X, -76.0)],
				]},
				{"t": 0.45, "hips": Vector3(0.0, -0.01, -0.01), "turns": [
					["Spine", _q_ax(X, 4.0) * _q_ax(Y, -8.0)], ["Head", _q_ax(X, 12.0)],
					["LeftArm", _q_ax(X, -44.0) * _q_ax(Z, -16.0)], ["LeftForeArm", _q_ax(X, -80.0)],
					["RightArm", _q_ax(X, -98.0) * _q_ax(Z, 18.0)], ["RightForeArm", _q_ax(X, -52.0)],
				]},
				{"t": 0.85, "hips": Vector3(0.0, -0.07, 0.03), "turns": [
					["Spine", _q_ax(X, 18.0) * _q_ax(Y, 6.0)], ["Head", _q_ax(X, 22.0)],
					["LeftArm", _q_ax(X, -48.0) * _q_ax(Z, -14.0)], ["LeftForeArm", _q_ax(X, -82.0)],
					["RightArm", _q_ax(X, -46.0) * _q_ax(Z, 10.0)], ["RightForeArm", _q_ax(X, -58.0)],
				]},
				{"t": 1.65, "hips": Vector3(0.0, -0.03, 0.0), "turns": [
					["Spine", _q_ax(X, 8.0)], ["Head", _q_ax(X, 16.0)],
					["LeftArm", _q_ax(X, -44.0) * _q_ax(Z, -16.0)], ["LeftForeArm", _q_ax(X, -78.0)],
					["RightArm", _q_ax(X, -48.0) * _q_ax(Z, 16.0)], ["RightForeArm", _q_ax(X, -76.0)],
				]},
			]

	return []


static func build_clip(clip_name: String, skel_json: Dictionary = {}, body_key: String = "mpfb_default") -> Animation:
	if not CLIP_META.has(clip_name):
		push_warning("KCharAnim: unknown procedural clip '%s'" % clip_name)
		return null
	var ckey := "%s|%s" % [body_key, clip_name]
	if _clip_cache.has(ckey):
		return _clip_cache[ckey] as Animation
	var meta: Dictionary = CLIP_META[clip_name]
	var kfs := _keyframes_for_clip(clip_name)
	if kfs.is_empty():
		return null
	var anim := _bake_fk_clip(skel_json, float(meta["duration"]), bool(meta["loop"]), kfs)
	_clip_cache[ckey] = anim
	return anim


static func build_all_clips(skel_json: Dictionary = {}, body_key: String = "mpfb_default") -> Dictionary:
	var out := {}
	for cn: String in CLIP_NAMES:
		var anim := build_clip(cn, skel_json, body_key)
		if anim != null:
			out[cn] = anim
	return out


static func build_animation_library(skel_json: Dictionary = {}, body_key: String = "mpfb_default") -> AnimationLibrary:
	var lib := AnimationLibrary.new()
	for cn: String in CLIP_NAMES:
		var anim := build_clip(cn, skel_json, body_key)
		if anim != null:
			lib.add_animation(StringName(cn), anim)
	return lib


## Installs all `14` procedural cultural clips onto a `KCharFigure` (or any object exposing
## `player: AnimationPlayer` + optional `skel: Dictionary` & `body: String`).
static func install_all_on(figure_or_player: Object, skel_json: Dictionary = {}, body_key: String = "") -> int:
	if figure_or_player == null:
		return 0
	var ap: AnimationPlayer = null
	var sk := skel_json
	var bk := body_key
	if figure_or_player is AnimationPlayer:
		ap = figure_or_player as AnimationPlayer
	else:
		var p_val: Variant = figure_or_player.get("player")
		if p_val is AnimationPlayer:
			ap = p_val as AnimationPlayer
		if sk.is_empty():
			var s_val: Variant = figure_or_player.get("skel")
			if s_val is Dictionary:
				sk = s_val as Dictionary
		if bk == "":
			var b_val: Variant = figure_or_player.get("body")
			if b_val != null:
				bk = String(b_val)
	if ap == null:
		return 0
	if bk == "":
		bk = "mpfb_default"

	var lib: AnimationLibrary = null
	if ap.has_animation_library(&""):
		lib = ap.get_animation_library(&"")
	else:
		lib = AnimationLibrary.new()
		ap.add_animation_library(&"", lib)

	var added := 0
	for cn: String in CLIP_NAMES:
		var anim := build_clip(cn, sk, bk)
		if anim != null:
			if lib.has_animation(StringName(cn)):
				lib.remove_animation(StringName(cn))
			lib.add_animation(StringName(cn), anim)
			added += 1
	return added
