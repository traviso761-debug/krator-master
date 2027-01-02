extends Node3D
## LIGHTWALL HALF-UNDERGROUND GLAZIERS' TEMPLE CROWD RENDERER (2026-12-30).
## Bridges real MakeHuman MPFB2 KratorSimCrowd (automatically active when gitignored
## `godot/data/characters/pieces/` is installed) with sculpted articulated visual fallback
## figures faithfully rendering Tungang-Xanadu cultural physiology & dress:
##   - Glaziers (0.94x symmetric scale): ZERO beards, cropped brow-clearing hair, huge luminous
##     nocturnal eyes, turbans over brass-rimmed opal goggles, open-fingertip lapidary gloves,
##     faded-orange Steward's sash + glass "shine" beads, and LIVE RAISED-HAND SHADOW-VOTE pose!
##   - Oidong History Monks (1.0x): deep Order-blue (#2a4f8a) robes with gilt edge trim.
##   - Xanadui of the Bench (1.0x): rich crimson/teal/saffron kaftans & turbans.

const LwBodies := preload("res://lightwall_temple/lw_sim_bodies.gd")

var sim: Node3D = null
var host: Node3D = null
var crowd: Node = null
var _st := {}
var _puppets := {}
var _crowd_pool := {}
var _mats_cache := {}
var _layers := 1 << 19
var _sim_t := 0.0

const ROLE_STYLE := {
	# 38 Glaziers of the Wall (0.94x, zero beards, opal goggles + turban, open-fingertip gloves!)
	"steward":              {"coat": Color(0.28, 0.34, 0.44), "trim": Color(0.88, 0.48, 0.18), "skin": Color(0.84, 0.78, 0.72), "hat": "glazier_turban", "prop": "shine_sash", "glazier": true},
	"count_wall_elder":     {"coat": Color(0.36, 0.24, 0.42), "trim": Color(0.88, 0.68, 0.26), "skin": Color(0.83, 0.77, 0.71), "hat": "glazier_turban", "prop": "scroll",     "glazier": true},
	"master_glazier":       {"coat": Color(0.22, 0.46, 0.48), "trim": Color(0.86, 0.64, 0.24), "skin": Color(0.84, 0.78, 0.72), "hat": "glazier_turban", "prop": "caliper",    "glazier": true},
	"scarp_watchman":       {"coat": Color(0.34, 0.42, 0.46), "trim": Color(0.86, 0.68, 0.28), "skin": Color(0.82, 0.76, 0.70), "hat": "glazier_turban", "prop": "mirror",     "glazier": true},
	"glassblower":          {"coat": Color(0.46, 0.32, 0.26), "trim": Color(0.84, 0.56, 0.22), "skin": Color(0.84, 0.76, 0.70), "hat": "glazier_goggle", "prop": "blowpipe",   "glazier": true},
	"lapidary":             {"coat": Color(0.26, 0.42, 0.48), "trim": Color(0.76, 0.66, 0.44), "skin": Color(0.85, 0.79, 0.73), "hat": "glazier_goggle", "prop": "caliper",    "glazier": true},
	"vein_miner":           {"coat": Color(0.32, 0.30, 0.34), "trim": Color(0.30, 0.80, 0.56), "skin": Color(0.84, 0.78, 0.72), "hat": "glazier_goggle", "prop": "lantern",    "glazier": true},
	"tea_host":             {"coat": Color(0.54, 0.28, 0.36), "trim": Color(0.86, 0.68, 0.30), "skin": Color(0.84, 0.78, 0.72), "hat": "glazier_turban", "prop": "ewer",       "glazier": true},
	"delegate":             {"coat": Color(0.36, 0.30, 0.44), "trim": Color(0.84, 0.52, 0.22), "skin": Color(0.84, 0.78, 0.72), "hat": "glazier_turban", "prop": "none",       "glazier": true},

	# 10 Oidong History Monks (Order-blue #2a4f8a robes + gilt edge!)
	"oidong_archivist":     {"coat": Color(0.16, 0.31, 0.54), "trim": Color(0.88, 0.72, 0.28), "skin": Color(0.76, 0.60, 0.46), "hat": "oidong_cap",     "prop": "scroll",     "glazier": false},
	"oidong_miller":        {"coat": Color(0.18, 0.33, 0.52), "trim": Color(0.72, 0.64, 0.42), "skin": Color(0.74, 0.58, 0.44), "hat": "oidong_hood",    "prop": "none",       "glazier": false},
	"oidong_contemplative": {"coat": Color(0.15, 0.29, 0.52), "trim": Color(0.84, 0.70, 0.32), "skin": Color(0.76, 0.60, 0.46), "hat": "oidong_cap",     "prop": "none",       "glazier": false},

	# 18 Xanadui of the Bench (1.0x)
	"fifth_assessor":       {"coat": Color(0.62, 0.20, 0.26), "trim": Color(0.92, 0.76, 0.30), "skin": Color(0.78, 0.60, 0.46), "hat": "xan_turban",     "prop": "scroll",     "glazier": false},
	"bazaar_merchant":      {"coat": Color(0.20, 0.48, 0.48), "trim": Color(0.88, 0.68, 0.26), "skin": Color(0.76, 0.58, 0.44), "hat": "xan_turban",     "prop": "none",       "glazier": false},
	"barge_agent":          {"coat": Color(0.46, 0.34, 0.24), "trim": Color(0.82, 0.60, 0.24), "skin": Color(0.74, 0.56, 0.42), "hat": "felt",           "prop": "none",       "glazier": false},
	"surface_visitor":      {"coat": Color(0.56, 0.34, 0.24), "trim": Color(0.86, 0.72, 0.36), "skin": Color(0.78, 0.60, 0.46), "hat": "xan_turban",     "prop": "none",       "glazier": false},
}


func setup(p_sim: Node3D, p_host: Node3D, p_crowd: Node = null) -> void:
	sim = p_sim
	host = p_host
	crowd = p_crowd
	for c: Dictionary in (sim.get("citizens") as Array):
		var id := str(c["id"])
		_puppets[id] = _build_puppet(c)
		_st[id] = {"at": c["pos"], "yaw": float(c["yaw"]), "on": true, "sit": 0.0, "vote": 0.0}


func figure_root(id: String) -> Node3D:
	if _crowd_pool.has(id) and is_instance_valid(_crowd_pool[id]):
		return _crowd_pool[id] as Node3D
	return (_puppets.get(id, {}) as Dictionary).get("root", null) as Node3D


func _mat(col: Color, rough := 0.78, metal := 0.0, emit := Color.BLACK, emit_e := 0.0) -> StandardMaterial3D:
	var key := "%d_%d_%d_%d_%d_%d" % [int(col.r * 255), int(col.g * 255), int(col.b * 255), int(rough * 100), int(metal * 100), int(emit_e * 100)]
	if _mats_cache.has(key):
		return _mats_cache[key] as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	m.metallic_specular = 0.20 if metal < 0.1 else 0.55
	if emit_e > 0.01:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_e
	_mats_cache[key] = m
	return m


func _part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.layers = _layers
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mi)
	return mi


func _build_puppet(c: Dictionary) -> Dictionary:
	var rl := str(c.get("lw_role", "delegate"))
	var st: Dictionary = ROLE_STYLE.get(rl, ROLE_STYLE["delegate"])
	var is_glaz := bool(st.get("glazier", false))
	var h := float(sim.call("_h", int(c["i"]), 919))
	var base_coat: Color = st["coat"]
	var coat_col := Color(
		clampf(base_coat.r * (0.88 + 0.24 * h), 0.08, 0.94),
		clampf(base_coat.g * (0.88 + 0.24 * h), 0.08, 0.94),
		clampf(base_coat.b * (0.88 + 0.24 * h), 0.08, 0.94)
	)
	var m_coat := _mat(coat_col, 0.80)
	var m_trim := _mat(st["trim"] as Color, 0.54, 0.20 if rl in ["steward", "count_wall_elder", "fifth_assessor"] else 0.0)
	var m_skin := _mat(st["skin"] as Color, 0.68)
	var m_boot := _mat(Color(0.22, 0.16, 0.14), 0.78)
	var m_brass := _mat(Color(0.86, 0.68, 0.28), 0.34, 0.82)
	var m_glove := _mat(Color(0.28, 0.22, 0.18), 0.74)
	var m_eye_glaz := _mat(Color(0.76, 0.92, 0.96), 0.22, 0.0, Color(0.60, 0.84, 0.92), 0.65)
	var m_goggle_lens := _mat(Color(0.82, 0.90, 0.95), 0.18, 0.15, Color(0.55, 0.78, 0.86), 0.35)

	var root := Node3D.new()
	root.name = "Folk_" + str(c["id"])
	if is_glaz:
		# Symmetric 0.94x Tungang-Glazier proportion!
		root.scale = Vector3(0.94, 0.94, 0.94)
	add_child(root)

	var body := Node3D.new()
	body.position.y = 0.86
	root.add_child(body)

	# Tapered tunic/kaftan torso, stole & waist sash
	var cm_torso := CylinderMesh.new()
	cm_torso.top_radius = 0.174; cm_torso.bottom_radius = 0.152; cm_torso.height = 0.52; cm_torso.radial_segments = 12
	_part(body, cm_torso, m_coat, Vector3(0, 0.26, 0))
	var cm_mantle := CylinderMesh.new()
	cm_mantle.top_radius = 0.116; cm_mantle.bottom_radius = 0.200; cm_mantle.height = 0.15; cm_mantle.radial_segments = 12
	_part(body, cm_mantle, m_trim, Vector3(0, 0.48, 0))
	var cm_sash := CylinderMesh.new()
	cm_sash.top_radius = 0.162; cm_sash.bottom_radius = 0.166; cm_sash.height = 0.10; cm_sash.radial_segments = 12
	_part(body, cm_sash, m_trim, Vector3(0, 0.03, 0))

	# Steward's faded-orange diagonal sash hung with iridescent glass "shine" beads!
	if rl == "steward":
		var bm_sash := BoxMesh.new(); bm_sash.size = Vector3(0.10, 0.56, 0.34)
		_part(body, bm_sash, _mat(Color(0.88, 0.48, 0.18), 0.72), Vector3(0.0, 0.28, 0.0), Vector3(0, 0, 0.52))
		for bi in 4:
			var sm_bd := SphereMesh.new(); sm_bd.radius = 0.026; sm_bd.height = 0.05; sm_bd.radial_segments = 8; sm_bd.rings = 4
			_part(body, sm_bd, m_eye_glaz, Vector3(-0.14 + float(bi) * 0.08, 0.02, 0.17))

	# Hinged open-hem skirt/coat-tail (drapes cleanly when seated!)
	var skirt_n := Node3D.new()
	skirt_n.position = Vector3(0, 0.02, 0)
	body.add_child(skirt_n)
	var cm_skirt := CylinderMesh.new()
	cm_skirt.top_radius = 0.156; cm_skirt.bottom_radius = 0.220; cm_skirt.height = 0.46; cm_skirt.radial_segments = 14
	cm_skirt.cap_bottom = false
	_part(skirt_n, cm_skirt, m_coat, Vector3(0, -0.21, 0))
	var cm_hem := CylinderMesh.new()
	cm_hem.top_radius = 0.216; cm_hem.bottom_radius = 0.226; cm_hem.height = 0.05; cm_hem.radial_segments = 14
	cm_hem.cap_bottom = false; cm_hem.cap_top = false
	_part(skirt_n, cm_hem, m_trim, Vector3(0, -0.43, 0))

	# Neck, sculpted beardless head, cropped hair, luminous nocturnal Glazier eyes & headwear
	var cm_neck := CylinderMesh.new(); cm_neck.top_radius = 0.054; cm_neck.bottom_radius = 0.066; cm_neck.height = 0.11; cm_neck.radial_segments = 10
	_part(body, cm_neck, m_skin, Vector3(0, 0.58, 0))
	var sm_head := CapsuleMesh.new(); sm_head.radius = 0.104; sm_head.height = 0.24; sm_head.radial_segments = 12; sm_head.rings = 6
	_part(body, sm_head, m_skin, Vector3(0, 0.72, 0.01))
	var m_hair := _mat(Color(0.14, 0.12, 0.12), 0.86)
	var sm_hair := SphereMesh.new(); sm_hair.radius = 0.108; sm_hair.height = 0.17; sm_hair.radial_segments = 10; sm_hair.rings = 5
	_part(body, sm_hair, m_hair, Vector3(0, 0.76, -0.025))

	if is_glaz:
		# Signature huge luminous nocturnal Glazier eyes (strictly ZERO beards!) + brass-rimmed opal goggles!
		for ex: float in [-0.042, 0.042]:
			var sm_eye := SphereMesh.new(); sm_eye.radius = 0.020; sm_eye.height = 0.036; sm_eye.radial_segments = 8; sm_eye.rings = 4
			_part(body, sm_eye, m_eye_glaz, Vector3(ex, 0.728, 0.102))
			# Round brass-rimmed opal goggles pushed onto the brow under the turban!
			var cm_gr := CylinderMesh.new(); cm_gr.top_radius = 0.034; cm_gr.bottom_radius = 0.034; cm_gr.height = 0.026; cm_gr.radial_segments = 10
			_part(body, cm_gr, m_brass, Vector3(ex, 0.778, 0.098), Vector3(PI * 0.5, 0, 0))
			var cm_gl := CylinderMesh.new(); cm_gl.top_radius = 0.026; cm_gl.bottom_radius = 0.026; cm_gl.height = 0.030; cm_gl.radial_segments = 10
			_part(body, cm_gl, m_goggle_lens, Vector3(ex, 0.778, 0.100), Vector3(PI * 0.5, 0, 0))

	var hat := str(st["hat"])
	if hat == "glazier_turban" or hat == "xan_turban":
		var cm_t := CylinderMesh.new(); cm_t.top_radius = 0.138; cm_t.bottom_radius = 0.146; cm_t.height = 0.11; cm_t.radial_segments = 12
		_part(body, cm_t, m_trim if hat == "xan_turban" else _mat(Color(0.84, 0.80, 0.74), 0.82), Vector3(0, 0.835, 0))
	elif hat == "glazier_goggle":
		var cm_bd := CylinderMesh.new(); cm_bd.top_radius = 0.120; cm_bd.bottom_radius = 0.122; cm_bd.height = 0.075; cm_bd.radial_segments = 12
		_part(body, cm_bd, m_trim, Vector3(0, 0.82, 0))
	elif hat == "oidong_cap":
		var cm_oc := CylinderMesh.new(); cm_oc.top_radius = 0.095; cm_oc.bottom_radius = 0.126; cm_oc.height = 0.16; cm_oc.radial_segments = 12
		_part(body, cm_oc, m_coat, Vector3(0, 0.85, 0))
		var cm_ob := CylinderMesh.new(); cm_ob.top_radius = 0.132; cm_ob.bottom_radius = 0.132; cm_ob.height = 0.04; cm_ob.radial_segments = 12
		_part(body, cm_ob, m_trim, Vector3(0, 0.79, 0))
	elif hat == "oidong_hood":
		var sm_hd := SphereMesh.new(); sm_hd.radius = 0.132; sm_hd.height = 0.25; sm_hd.radial_segments = 12; sm_hd.rings = 6
		_part(body, sm_hd, m_coat, Vector3(0, 0.75, -0.02))
	elif hat == "felt":
		var cm_c := CylinderMesh.new(); cm_c.top_radius = 0.118; cm_c.bottom_radius = 0.132; cm_c.height = 0.10; cm_c.radial_segments = 12
		_part(body, cm_c, m_boot, Vector3(0, 0.82, 0))
		var cm_br := CylinderMesh.new(); cm_br.top_radius = 0.21; cm_br.bottom_radius = 0.22; cm_br.height = 0.024; cm_br.radial_segments = 14
		_part(body, cm_br, m_boot, Vector3(0, 0.78, 0))

	# Articulated cylindrical legs, knees & boots
	var leg_l := Node3D.new(); leg_l.position = Vector3(-0.094, 0.80, 0); root.add_child(leg_l)
	var leg_r := Node3D.new(); leg_r.position = Vector3( 0.094, 0.80, 0); root.add_child(leg_r)
	var knee_l := Node3D.new(); knee_l.position = Vector3(0, -0.38, 0); leg_l.add_child(knee_l)
	var knee_r := Node3D.new(); knee_r.position = Vector3(0, -0.38, 0); leg_r.add_child(knee_r)
	var cm_th := CylinderMesh.new(); cm_th.top_radius = 0.068; cm_th.bottom_radius = 0.054; cm_th.height = 0.39; cm_th.radial_segments = 10
	var cm_sh := CylinderMesh.new(); cm_sh.top_radius = 0.054; cm_sh.bottom_radius = 0.044; cm_sh.height = 0.42; cm_sh.radial_segments = 10
	var sm_ft := CapsuleMesh.new(); sm_ft.radius = 0.046; sm_ft.height = 0.16; sm_ft.radial_segments = 8
	_part(leg_l, cm_th, m_coat, Vector3(0, -0.19, 0))
	_part(leg_r, cm_th, m_coat, Vector3(0, -0.19, 0))
	_part(knee_l, cm_sh, m_boot, Vector3(0, -0.21, 0))
	_part(knee_r, cm_sh, m_boot, Vector3(0, -0.21, 0))
	_part(knee_l, sm_ft, m_boot, Vector3(0, -0.39, 0.04), Vector3(PI * 0.5, 0, 0))
	_part(knee_r, sm_ft, m_boot, Vector3(0, -0.39, 0.04), Vector3(PI * 0.5, 0, 0))

	# Articulated upper-arms + elbow joints + forearms & open-fingertip lapidary gloves for Glaziers!
	var arm_l := Node3D.new(); arm_l.position = Vector3(-0.194, 0.47, 0); body.add_child(arm_l)
	var arm_r := Node3D.new(); arm_r.position = Vector3( 0.194, 0.47, 0); body.add_child(arm_r)
	var elbow_l := Node3D.new(); elbow_l.position = Vector3(0, -0.24, 0); arm_l.add_child(elbow_l)
	var elbow_r := Node3D.new(); elbow_r.position = Vector3(0, -0.24, 0); arm_r.add_child(elbow_r)
	var sm_sh := SphereMesh.new(); sm_sh.radius = 0.056; sm_sh.height = 0.11; sm_sh.radial_segments = 8; sm_sh.rings = 4
	var cm_uarm := CylinderMesh.new(); cm_uarm.top_radius = 0.046; cm_uarm.bottom_radius = 0.040; cm_uarm.height = 0.25; cm_uarm.radial_segments = 10
	var cm_farm := CylinderMesh.new(); cm_farm.top_radius = 0.039; cm_farm.bottom_radius = 0.034; cm_farm.height = 0.24; cm_farm.radial_segments = 10
	var sm_hand := SphereMesh.new(); sm_hand.radius = 0.042; sm_hand.height = 0.09; sm_hand.radial_segments = 8; sm_hand.rings = 4
	_part(arm_l, sm_sh, m_trim, Vector3(0, 0.0, 0))
	_part(arm_r, sm_sh, m_trim, Vector3(0, 0.0, 0))
	_part(arm_l, cm_uarm, m_coat, Vector3(0, -0.12, 0))
	_part(arm_r, cm_uarm, m_coat, Vector3(0, -0.12, 0))
	_part(elbow_l, cm_farm, m_coat, Vector3(0, -0.12, 0))
	_part(elbow_r, cm_farm, m_coat, Vector3(0, -0.12, 0))
	if is_glaz:
		# Open-fingertip lapidary glove cuff + bare fingertips!
		var cm_glv := CylinderMesh.new(); cm_glv.top_radius = 0.040; cm_glv.bottom_radius = 0.040; cm_glv.height = 0.10; cm_glv.radial_segments = 8
		_part(elbow_l, cm_glv, m_glove, Vector3(0, -0.21, 0))
		_part(elbow_r, cm_glv, m_glove, Vector3(0, -0.21, 0))
		_part(elbow_l, sm_hand, m_skin, Vector3(0, -0.27, 0))
		_part(elbow_r, sm_hand, m_skin, Vector3(0, -0.27, 0))
	else:
		_part(elbow_l, sm_hand, m_skin, Vector3(0, -0.25, 0))
		_part(elbow_r, sm_hand, m_skin, Vector3(0, -0.25, 0))

	# Role hand props (strictly parented to elbow_r; molten gather is direct child of blowpipe tip — ZERO floating!)
	var prop_n := Node3D.new(); elbow_r.add_child(prop_n)
	var pr := str(st["prop"])
	if pr == "blowpipe":
		var bp_piv := Node3D.new(); bp_piv.position = Vector3(0.02, -0.24, 0.06); bp_piv.rotation = Vector3(1.18, 0, 0); prop_n.add_child(bp_piv)
		var cm_bp := CylinderMesh.new(); cm_bp.top_radius = 0.014; cm_bp.bottom_radius = 0.016; cm_bp.height = 0.96; cm_bp.radial_segments = 8
		_part(bp_piv, cm_bp, m_brass, Vector3(0.0, 0.36, 0.0))
		var sm_gth := SphereMesh.new(); sm_gth.radius = 0.065; sm_gth.height = 0.13; sm_gth.radial_segments = 8; sm_gth.rings = 4
		_part(bp_piv, sm_gth, _mat(Color(1.0, 0.56, 0.14), 0.3, 0.0, Color(1.0, 0.45, 0.08), 2.6), Vector3(0.0, 0.86, 0.0))
	elif pr == "lantern":
		var cm_lt := CylinderMesh.new(); cm_lt.top_radius = 0.062; cm_lt.bottom_radius = 0.056; cm_lt.height = 0.18; cm_lt.radial_segments = 8
		_part(prop_n, cm_lt, _mat(Color(0.24, 0.94, 0.62), 0.25, 0.0, Color(0.24, 0.92, 0.60), 2.4), Vector3(0.0, -0.34, 0.06))
	elif pr == "scroll":
		var cm_sc := CylinderMesh.new(); cm_sc.top_radius = 0.026; cm_sc.bottom_radius = 0.026; cm_sc.height = 0.28; cm_sc.radial_segments = 8
		_part(prop_n, cm_sc, _mat(Color(0.92, 0.86, 0.70), 0.75), Vector3(0.04, -0.22, 0.10), Vector3(0.28, 0, -0.22))
	elif pr == "caliper" or pr == "mirror":
		var bm_cl := BoxMesh.new(); bm_cl.size = Vector3(0.05, 0.22, 0.12)
		_part(prop_n, bm_cl, m_brass, Vector3(0, -0.24, 0.08), Vector3(-0.35, 0, 0))
	elif pr == "ewer":
		var cm_ew := CylinderMesh.new(); cm_ew.top_radius = 0.055; cm_ew.bottom_radius = 0.084; cm_ew.height = 0.24; cm_ew.radial_segments = 10
		_part(prop_n, cm_ew, m_brass, Vector3(0, -0.26, 0.10))

	return {
		"root": root, "body": body, "skirt": skirt_n, "prop": prop_n, "prop_kind": pr,
		"leg_l": leg_l, "leg_r": leg_r, "knee_l": knee_l, "knee_r": knee_r,
		"arm_l": arm_l, "arm_r": arm_r, "elbow_l": elbow_l, "elbow_r": elbow_r,
		"phase": h * TAU, "h": h, "idx": int(c["i"]),
	}


func draw(dt: float, viewer: Vector3, _vis_zones: Dictionary = {}) -> void:
	if sim == null:
		return
	_sim_t += dt
	var use_crowd := crowd != null and LwBodies.pieces_present()
	var npcs: Array = (crowd.get("npcs") as Array) if use_crowd else []
	var bound_slots := {}
	var cits: Array = sim.get("citizens")
	var lit_on := bool(sim.call("is_liturgy_time"))

	for ci in cits.size():
		var c: Dictionary = cits[ci]
		var id := str(c["id"])
		var cp: Dictionary = sim.call("citizen_pos", id)
		var at: Vector3 = cp["at"]
		var yaw := float(cp["yaw"])
		var moving := bool(cp["moving"])
		var voting := (not moving) and bool(cp.get("voting", false)) and str(c["lw_role"]) != "steward" and (at.x < -2.4)
		var sitting := (not moving) and (cp.has("seat") or (str(c.get("seat_id", "")) != "" and bool(c.get("seated", false))))

		var s: Dictionary = _st[id]
		s["at"] = at
		s["yaw"] = yaw
		s["on"] = at.distance_to(viewer) < 120.0
		s["sit"] = lerpf(float(s["sit"]), 1.0 if sitting else 0.0, minf(1.0, dt * 8.0))
		s["vote"] = lerpf(float(s["vote"]), 1.0 if voting else 0.0, minf(1.0, dt * 8.0))
		var sit_k := float(s["sit"])
		var vote_k := float(s["vote"])

		var mpfb_bound := false
		if use_crowd and bool(s["on"]) and ci < npcs.size():
			var act_spec := LwBodies.build_crowd_actor(c, at, yaw, sitting, _sim_t, voting, lit_on)
			var e: Dictionary = npcs[ci]
			e["exact_y"] = true
			e["world_pos"] = act_spec["pos"]
			e["yaw"] = yaw
			e["moving"] = moving
			if moving:
				e["move_clip"] = str(act_spec["move_clip"])
			else:
				e["idle_clip"] = str(act_spec["clip"])
			bound_slots[ci] = true
			var act_node: Variant = e.get("actor")
			if act_node is Node3D:
				_crowd_pool[id] = act_node
				mpfb_bound = true

		var p: Dictionary = _puppets[id]
		var root: Node3D = p["root"]
		var hh := float(p["h"])
		root.visible = bool(s["on"]) and not mpfb_bound
		root.position = at
		# Natural human yaw jitter when standing/voting (never identical robotic soldiers!)
		var yaw_jit := ((hh - 0.5) * 0.28) if (not moving and not sitting) else 0.0
		root.rotation.y = yaw + yaw_jit
		if not root.visible:
			continue

		var body: Node3D = p["body"]
		var skirt_n: Node3D = p["skirt"]
		var prop_n: Node3D = p["prop"]
		var pr_kind := str(p["prop_kind"])
		var leg_l: Node3D = p["leg_l"]
		var leg_r: Node3D = p["leg_r"]
		var knee_l: Node3D = p["knee_l"]
		var knee_r: Node3D = p["knee_r"]
		var arm_l: Node3D = p["arm_l"]
		var arm_r: Node3D = p["arm_r"]
		var elbow_l: Node3D = p["elbow_l"]
		var elbow_r: Node3D = p["elbow_r"]

		# Blowpipe ONLY visible inside the Gloryhole furnace bay (NEVER in Temple liturgy or at Wet Gangsaw!)
		var prop_ok := (sit_k < 0.35 and vote_k < 0.35 and not lit_on)
		if pr_kind == "blowpipe":
			prop_ok = prop_ok and (at.x < -22.5 and at.z < -6.5 and at.z > -15.0)
		prop_n.visible = prop_ok

		if moving:
			p["phase"] = float(p["phase"]) + dt * 7.2
			var sw := sin(float(p["phase"])) * 0.40
			body.position.z = 0.0
			skirt_n.rotation.x = 0.0
			skirt_n.scale = Vector3.ONE
			leg_l.position.y = 0.80; leg_r.position.y = 0.80
			leg_l.position.z = 0.0;  leg_r.position.z = 0.0
			leg_l.rotation.x = sw;   leg_r.rotation.x = -sw
			knee_l.rotation.x = maxf(0.0, -sw * 0.65)
			knee_r.rotation.x = maxf(0.0,  sw * 0.65)
			arm_l.rotation = Vector3(-sw * 0.68, 0.0, 0.0)
			arm_r.rotation = Vector3( sw * 0.68, 0.0, 0.0)
			elbow_l.rotation = Vector3(-0.22, 0.0, 0.0)
			elbow_r.rotation = Vector3(-0.22, 0.0, 0.0)
			body.position.y = 0.86 + absf(sin(float(p["phase"]))) * 0.030
		else:
			p["phase"] = float(p["phase"]) + dt * 1.3
			var idle := sin(float(p["phase"])) * 0.04
			# Seated cleanly ON TOP of cushions with skirts lifted clear & thighs horizontal (ZERO cushion clipping!)
			body.position.y = lerpf(0.86, 0.80, sit_k)
			body.position.z = lerpf(0.0, 0.11, sit_k)
			skirt_n.rotation.x = lerpf(0.0, -0.52, sit_k)
			skirt_n.scale = Vector3(1.0, lerpf(1.0, 0.42, sit_k), lerpf(1.0, 1.12, sit_k))
			leg_l.position.y = lerpf(0.80, 0.68, sit_k)
			leg_r.position.y = lerpf(0.80, 0.68, sit_k)
			leg_l.position.z = lerpf(0.0, 0.25, sit_k)
			leg_r.position.z = lerpf(0.0, 0.25, sit_k)
			leg_l.rotation.x = lerpf(0.0, -1.48, sit_k)
			leg_r.rotation.x = lerpf(0.0, -1.48, sit_k)
			knee_l.rotation.x = lerpf(0.0,  1.48, sit_k)
			knee_r.rotation.x = lerpf(0.0,  1.48, sit_k)

			# Authentic solemn Sa'arḍē Shadow-Vote folk pose:
			# ~78% raise ONE arm nearly straight vertically overhead (bent elbow, varied height, alternating L/R hand!)
			# ~22% abstain/listen with forearms clasped calmly at waist — ZERO stiff military forward-diagonal salute!
			var idx_i := int(p["idx"])
			var is_voter_yes := (idx_i % 5 != 0)
			var use_left := (idx_i % 2 == 0)
			if vote_k > 0.05 and is_voter_yes:
				var lift_z := (2.68 + (hh - 0.5) * 0.28) * (1.0 if use_left else -1.0)
				var bend_e := -0.42 - hh * 0.26
				if use_left:
					arm_l.rotation = Vector3(lerpf(idle, -0.18 + (hh - 0.5) * 0.22, vote_k), 0.0, lerpf(0.0, -lift_z, vote_k))
					elbow_l.rotation = Vector3(lerpf(-0.12, bend_e, vote_k), 0.0, 0.0)
					arm_r.rotation = Vector3(lerpf(-idle, -0.24, vote_k), 0.0, 0.0)
					elbow_r.rotation = Vector3(lerpf(-0.14, -0.68, vote_k), 0.0, 0.0)
				else:
					arm_r.rotation = Vector3(lerpf(-idle, -0.18 + (hh - 0.5) * 0.22, vote_k), 0.0, lerpf(0.0, -lift_z, vote_k))
					elbow_r.rotation = Vector3(lerpf(-0.12, bend_e, vote_k), 0.0, 0.0)
					arm_l.rotation = Vector3(lerpf(idle, -0.24, vote_k), 0.0, 0.0)
					elbow_l.rotation = Vector3(lerpf(-0.14, -0.68, vote_k), 0.0, 0.0)
			elif vote_k > 0.05:
				# Abstaining / deliberating voter: hands folded quietly at chest
				arm_l.rotation = Vector3(-0.34, 0.0, -0.14)
				arm_r.rotation = Vector3(-0.34, 0.0,  0.14)
				elbow_l.rotation = Vector3(-1.05, 0.0, 0.0)
				elbow_r.rotation = Vector3(-1.05, 0.0, 0.0)
			else:
				arm_l.rotation = Vector3(lerpf(idle, -0.52, sit_k), 0.0, 0.0)
				arm_r.rotation = Vector3(lerpf(-idle, -0.52, sit_k), 0.0, 0.0)
				elbow_l.rotation = Vector3(lerpf(-0.18, -0.78, sit_k), 0.0, 0.0)
				elbow_r.rotation = Vector3(lerpf(-0.18, -0.78, sit_k), 0.0, 0.0)

	if use_crowd and crowd.has_method("step_external_pool"):
		crowd.call("step_external_pool", dt, viewer, bound_slots)


func facing(eye: Vector3, fwd: Vector3, reach := 3.2) -> Dictionary:
	var best := {}
	var best_d := reach
	for c: Dictionary in (sim.get("citizens") as Array):
		var id := str(c["id"])
		var s: Dictionary = _st.get(id, {})
		if not bool(s.get("on", false)):
			continue
		var at: Vector3 = s["at"] + Vector3(0.0, 1.30, 0.0)
		var dv := at - eye
		var d := dv.length()
		if d > best_d or d < 0.2:
			continue
		if dv.normalized().dot(fwd) < 0.76:
			continue
		best_d = d
		var desc: Array = sim.call("describe", c)
		best = {"id": id, "c": c, "says": str(desc[0]), "at": s["at"]}
	return best
