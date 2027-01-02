extends Node3D
## EREWHON IZIZ EMBASSY CROWD RENDERER.
## Bridges real MakeHuman MPFB2 KratorSimCrowd (automatically active whenever gitignored
## `godot/data/characters/pieces/` is on disk) with richly sculpted Iziz/Xanadu/Dasri/Dalab
## fallback figures:
##   - Imperial Legate & Heralds in cream/crimson/Iziz-orange diplomatic mantles & gilt laurels
##   - Rival Noble Houses: Getmastarz (deep crimson & brass) vs. Goldanda (rich teal & gilt)
##   - Izani Watch MC-02 in gleaming copper sallets, orange surcoats & halberds/muskets
##   - Hex-Plate Praetorians in fluted orange-bronze cuirasses & crested helms
##   - Salvage Forgemasters in leather aprons with brass calipers & hammers
##   - Dalab Reciprocal Attachés with CANONICAL GREEN SKIN (#9cae78..#4c6436 -> #7f9a5c / #647f46)!
## Hinged seated drapes ensure ZERO bench/chair/klinae clipping!

const IzBodies := preload("res://erewhon_iziz/iz_sim_bodies.gd")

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
	"imperial_legate":   {"coat": Color(0.86, 0.78, 0.62), "trim": Color(0.86, 0.44, 0.16), "skin": Color(0.75, 0.56, 0.42), "hat": "laurel",  "prop": "scepter"},
	"chancery_scribe":   {"coat": Color(0.22, 0.36, 0.40), "trim": Color(0.86, 0.68, 0.28), "skin": Color(0.76, 0.58, 0.44), "hat": "band",    "prop": "scroll"},
	"solar_flamen":      {"coat": Color(0.88, 0.84, 0.74), "trim": Color(0.88, 0.70, 0.28), "skin": Color(0.74, 0.55, 0.41), "hat": "flamen",  "prop": "staff"},
	"herald_attache":    {"coat": Color(0.84, 0.44, 0.16), "trim": Color(0.90, 0.74, 0.30), "skin": Color(0.76, 0.58, 0.44), "hat": "band",    "prop": "scroll"},
	"watch_quiet_copy":  {"coat": Color(0.18, 0.22, 0.24), "trim": Color(0.22, 0.60, 0.56), "skin": Color(0.74, 0.56, 0.42), "hat": "hood",    "prop": "scroll"},
	"chancery_clerk":    {"coat": Color(0.56, 0.44, 0.30), "trim": Color(0.82, 0.46, 0.18), "skin": Color(0.76, 0.58, 0.44), "hat": "band",    "prop": "scroll"},
	"getmastarz_chief":  {"coat": Color(0.58, 0.14, 0.14), "trim": Color(0.88, 0.70, 0.28), "skin": Color(0.74, 0.54, 0.40), "hat": "cap",     "prop": "scroll"},
	"getmastarz_clerk":  {"coat": Color(0.52, 0.18, 0.16), "trim": Color(0.82, 0.64, 0.28), "skin": Color(0.76, 0.56, 0.42), "hat": "band",    "prop": "scroll"},
	"goldanda_chief":    {"coat": Color(0.14, 0.46, 0.44), "trim": Color(0.90, 0.72, 0.30), "skin": Color(0.76, 0.58, 0.44), "hat": "cap",     "prop": "scroll"},
	"goldanda_clerk":    {"coat": Color(0.18, 0.44, 0.42), "trim": Color(0.84, 0.66, 0.28), "skin": Color(0.74, 0.56, 0.42), "hat": "band",    "prop": "scroll"},
	"forgemaster":       {"coat": Color(0.36, 0.24, 0.18), "trim": Color(0.86, 0.46, 0.18), "skin": Color(0.72, 0.52, 0.38), "hat": "goggles", "prop": "hammer"},
	"watch_mc02":        {"coat": Color(0.78, 0.38, 0.14), "trim": Color(0.78, 0.48, 0.28), "skin": Color(0.74, 0.54, 0.40), "hat": "sallet",  "prop": "spear"},
	"praetorian":        {"coat": Color(0.68, 0.22, 0.14), "trim": Color(0.90, 0.72, 0.28), "skin": Color(0.74, 0.54, 0.40), "hat": "crest",   "prop": "spear"},
	"hired_musketeer":   {"coat": Color(0.28, 0.32, 0.36), "trim": Color(0.86, 0.46, 0.18), "skin": Color(0.76, 0.58, 0.44), "hat": "sallet",  "prop": "musket"},
	"courier_crew":      {"coat": Color(0.62, 0.50, 0.34), "trim": Color(0.84, 0.44, 0.16), "skin": Color(0.72, 0.53, 0.39), "hat": "goggles", "prop": "none"},
	"xanadu_envoy":      {"coat": Color(0.66, 0.46, 0.18), "trim": Color(0.20, 0.60, 0.64), "skin": Color(0.75, 0.56, 0.42), "hat": "turban",  "prop": "scroll"},
	"two_horns_clerk":   {"coat": Color(0.42, 0.34, 0.26), "trim": Color(0.86, 0.64, 0.24), "skin": Color(0.74, 0.55, 0.41), "hat": "turban",  "prop": "scroll"},
	"dasri_merchant":    {"coat": Color(0.64, 0.30, 0.22), "trim": Color(0.86, 0.72, 0.38), "skin": Color(0.72, 0.52, 0.38), "hat": "turban",  "prop": "none"},
	"deviser_broker":    {"coat": Color(0.26, 0.38, 0.44), "trim": Color(0.78, 0.64, 0.34), "skin": Color(0.76, 0.58, 0.44), "hat": "goggles", "prop": "scroll"},
	# Canonical Dalabite green skin (#9cae78 .. #4c6436 -> #7f9a5c = Color(0.498, 0.604, 0.361))!
	"dalab_attache":     {"coat": Color(0.20, 0.44, 0.34), "trim": Color(0.90, 0.74, 0.28), "skin": Color(0.498, 0.604, 0.361), "hat": "cap",  "prop": "scroll"},
}


func setup(p_sim: Node3D, p_host: Node3D, p_crowd: Node = null) -> void:
	sim = p_sim
	host = p_host
	crowd = p_crowd
	for c: Dictionary in (sim.get("citizens") as Array):
		var id := str(c["id"])
		_puppets[id] = _build_puppet(c)
		_st[id] = {"at": c["pos"], "yaw": float(c["yaw"]), "on": true, "sit": 0.0}


func bind_crowd(p_crowd: Node) -> void:
	crowd = p_crowd


func figure_root(id: String) -> Node3D:
	if _crowd_pool.has(id) and is_instance_valid(_crowd_pool[id]):
		return _crowd_pool[id] as Node3D
	return (_puppets.get(id, {}) as Dictionary).get("root", null) as Node3D


func _mat(col: Color, rough := 0.78, metal := 0.0) -> StandardMaterial3D:
	var key := "%d_%d_%d_%d_%d" % [int(col.r * 255), int(col.g * 255), int(col.b * 255), int(rough * 100), int(metal * 100)]
	if _mats_cache.has(key):
		return _mats_cache[key] as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	m.metallic_specular = 0.20 if metal < 0.1 else 0.55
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
	var rl := str(c.get("iz_role", "chancery_clerk"))
	var st: Dictionary = ROLE_STYLE.get(rl, ROLE_STYLE["chancery_clerk"])
	var h := float(sim.call("_h", int(c["i"]), 919))
	var h2 := float(sim.call("_h", int(c["i"]), 431))
	var base_coat: Color = st["coat"]
	var coat_col := Color(
		clampf(base_coat.r * (0.82 + 0.30 * h) + (h2 - 0.5) * 0.14, 0.08, 0.92),
		clampf(base_coat.g * (0.82 + 0.30 * h) + (0.5 - h2) * 0.10, 0.08, 0.92),
		clampf(base_coat.b * (0.82 + 0.30 * h) + (h2 - 0.5) * 0.16, 0.08, 0.92)
	)
	var base_trim: Color = st["trim"]
	var trim_col := Color(
		clampf(base_trim.r * (0.88 + 0.22 * h2), 0.10, 0.94),
		clampf(base_trim.g * (0.88 + 0.22 * h),  0.10, 0.94),
		clampf(base_trim.b * (0.88 + 0.22 * (1.0 - h2)), 0.10, 0.94)
	)
	var m_coat := _mat(coat_col, 0.78)
	var m_trim := _mat(trim_col, 0.48, 0.34 if rl in ["imperial_legate", "praetorian", "watch_mc02"] else 0.0)
	var m_skin := _mat(st["skin"] as Color, 0.68)
	var m_boot := _mat(Color(0.20, 0.14, 0.11), 0.78)
	var m_copper := _mat(Color(0.84, 0.48, 0.28), 0.30, 0.86)
	var m_steel := _mat(Color(0.56, 0.60, 0.64), 0.34, 0.85)
	var m_gilt := _mat(Color(0.86, 0.68, 0.28), 0.28, 0.88)
	var m_wood := _mat(Color(0.36, 0.22, 0.13), 0.74)

	var root := Node3D.new()
	root.name = "Folk_" + str(c["id"])
	add_child(root)

	var body := Node3D.new()
	body.position.y = 0.86
	root.add_child(body)

	# Tapered Roman-Izani / Xanadui diplomatic tunic torso, shoulder mantle & sash (ZERO BoxMesh bodies!)
	var cm_torso := CylinderMesh.new()
	cm_torso.top_radius = 0.176; cm_torso.bottom_radius = 0.154; cm_torso.height = 0.52; cm_torso.radial_segments = 12
	_part(body, cm_torso, m_coat, Vector3(0, 0.26, 0))
	var cm_mantle := CylinderMesh.new()
	cm_mantle.top_radius = 0.118; cm_mantle.bottom_radius = 0.204; cm_mantle.height = 0.16; cm_mantle.radial_segments = 12
	_part(body, cm_mantle, m_trim, Vector3(0, 0.48, 0))
	var cm_sash := CylinderMesh.new()
	cm_sash.top_radius = 0.164; cm_sash.bottom_radius = 0.168; cm_sash.height = 0.10; cm_sash.radial_segments = 12
	_part(body, cm_sash, m_trim, Vector3(0, 0.03, 0))

	# Hinged lower tunic drape (drapes smoothly forward over lap when seated -> ZERO bench clipping!)
	var skirt_n := Node3D.new()
	skirt_n.position = Vector3(0, 0.02, 0)
	body.add_child(skirt_n)
	var cm_skirt := CylinderMesh.new()
	cm_skirt.top_radius = 0.156; cm_skirt.bottom_radius = 0.222; cm_skirt.height = 0.48; cm_skirt.radial_segments = 14
	_part(skirt_n, cm_skirt, m_coat, Vector3(0, -0.22, 0))
	var cm_hem := CylinderMesh.new()
	cm_hem.top_radius = 0.218; cm_hem.bottom_radius = 0.228; cm_hem.height = 0.05; cm_hem.radial_segments = 14
	_part(skirt_n, cm_hem, m_trim, Vector3(0, -0.45, 0))

	# Neck, sculpted oval head, hair & role headwear
	var cm_neck := CylinderMesh.new(); cm_neck.top_radius = 0.055; cm_neck.bottom_radius = 0.068; cm_neck.height = 0.11; cm_neck.radial_segments = 10
	_part(body, cm_neck, m_skin, Vector3(0, 0.58, 0))
	var sm_head := CapsuleMesh.new(); sm_head.radius = 0.104; sm_head.height = 0.24; sm_head.radial_segments = 12; sm_head.rings = 6
	_part(body, sm_head, m_skin, Vector3(0, 0.72, 0.01))
	var m_hair := _mat(Color(0.14, 0.11, 0.10), 0.86)
	var sm_hair := SphereMesh.new(); sm_hair.radius = 0.110; sm_hair.height = 0.18; sm_hair.radial_segments = 10; sm_hair.rings = 5
	_part(body, sm_hair, m_hair, Vector3(0, 0.76, -0.025))

	var hat := str(st["hat"])
	if hat == "laurel":
		var cm_l := CylinderMesh.new(); cm_l.top_radius = 0.118; cm_l.bottom_radius = 0.114; cm_l.height = 0.045; cm_l.radial_segments = 14
		_part(body, cm_l, m_gilt, Vector3(0, 0.80, 0))
	elif hat == "sallet":
		# Gleaming Copper Sallet helm of the MC-02 Izani Watch!
		var sm_sl := SphereMesh.new(); sm_sl.radius = 0.128; sm_sl.height = 0.19; sm_sl.radial_segments = 12; sm_sl.rings = 6
		_part(body, sm_sl, m_copper, Vector3(0, 0.79, -0.01))
		var cm_br := CylinderMesh.new(); cm_br.top_radius = 0.132; cm_br.bottom_radius = 0.162; cm_br.height = 0.06; cm_br.radial_segments = 12
		_part(body, cm_br, m_copper, Vector3(0, 0.73, -0.04))
	elif hat == "crest":
		var sm_cr := SphereMesh.new(); sm_cr.radius = 0.130; sm_cr.height = 0.20; sm_cr.radial_segments = 12; sm_cr.rings = 6
		_part(body, sm_cr, m_gilt, Vector3(0, 0.79, 0))
		var bm_pl := BoxMesh.new(); bm_pl.size = Vector3(0.04, 0.14, 0.26)
		_part(body, bm_pl, _mat(Color(0.86, 0.42, 0.14), 0.72), Vector3(0, 0.92, -0.02))
	elif hat == "flamen":
		var cm_fl := CylinderMesh.new(); cm_fl.top_radius = 0.122; cm_fl.bottom_radius = 0.126; cm_fl.height = 0.12; cm_fl.radial_segments = 14
		_part(body, cm_fl, m_coat, Vector3(0, 0.82, 0))
		var cm_sp := CylinderMesh.new(); cm_sp.top_radius = 0.010; cm_sp.bottom_radius = 0.024; cm_sp.height = 0.13; cm_sp.radial_segments = 8
		_part(body, cm_sp, m_gilt, Vector3(0, 0.94, 0))
	elif hat == "turban":
		var cm_t := CylinderMesh.new(); cm_t.top_radius = 0.142; cm_t.bottom_radius = 0.148; cm_t.height = 0.13; cm_t.radial_segments = 14
		_part(body, cm_t, m_trim, Vector3(0, 0.83, 0))
	elif hat == "cap":
		var cm_cp := CylinderMesh.new(); cm_cp.top_radius = 0.132; cm_cp.bottom_radius = 0.124; cm_cp.height = 0.12; cm_cp.radial_segments = 12
		_part(body, cm_cp, m_coat, Vector3(0, 0.82, 0))
		var cm_bd := CylinderMesh.new(); cm_bd.top_radius = 0.136; cm_bd.bottom_radius = 0.136; cm_bd.height = 0.036; cm_bd.radial_segments = 12
		_part(body, cm_bd, m_gilt, Vector3(0, 0.78, 0))
	elif hat == "goggles":
		var cm_bd2 := CylinderMesh.new(); cm_bd2.top_radius = 0.118; cm_bd2.bottom_radius = 0.118; cm_bd2.height = 0.045; cm_bd2.radial_segments = 12
		_part(body, cm_bd2, m_boot, Vector3(0, 0.79, 0))
		var cm_g := CylinderMesh.new(); cm_g.top_radius = 0.032; cm_g.bottom_radius = 0.032; cm_g.height = 0.03; cm_g.radial_segments = 10
		_part(body, cm_g, m_gilt, Vector3(-0.042, 0.80, 0.105), Vector3(PI * 0.5, 0, 0))
		_part(body, cm_g, m_gilt, Vector3( 0.042, 0.80, 0.105), Vector3(PI * 0.5, 0, 0))
	elif hat == "hood":
		var sm_hd := SphereMesh.new(); sm_hd.radius = 0.136; sm_hd.height = 0.26; sm_hd.radial_segments = 12; sm_hd.rings = 6
		_part(body, sm_hd, m_coat, Vector3(0, 0.75, -0.02))
	elif hat == "band":
		var cm_bd3 := CylinderMesh.new(); cm_bd3.top_radius = 0.118; cm_bd3.bottom_radius = 0.118; cm_bd3.height = 0.05; cm_bd3.radial_segments = 12
		_part(body, cm_bd3, m_trim, Vector3(0, 0.79, 0))

	# Articulated cylindrical legs & boots
	var leg_l := Node3D.new(); leg_l.position = Vector3(-0.095, 0.80, 0); root.add_child(leg_l)
	var leg_r := Node3D.new(); leg_r.position = Vector3( 0.095, 0.80, 0); root.add_child(leg_r)
	var knee_l := Node3D.new(); knee_l.position = Vector3(0, -0.38, 0); leg_l.add_child(knee_l)
	var knee_r := Node3D.new(); knee_r.position = Vector3(0, -0.38, 0); leg_r.add_child(knee_r)
	var cm_th := CylinderMesh.new(); cm_th.top_radius = 0.066; cm_th.bottom_radius = 0.054; cm_th.height = 0.39; cm_th.radial_segments = 10
	var cm_sh := CylinderMesh.new(); cm_sh.top_radius = 0.054; cm_sh.bottom_radius = 0.044; cm_sh.height = 0.42; cm_sh.radial_segments = 10
	var sm_ft := CapsuleMesh.new(); sm_ft.radius = 0.046; sm_ft.height = 0.16; sm_ft.radial_segments = 8
	_part(leg_l, cm_th, m_coat, Vector3(0, -0.19, 0))
	_part(leg_r, cm_th, m_coat, Vector3(0, -0.19, 0))
	_part(knee_l, cm_sh, m_boot, Vector3(0, -0.21, 0))
	_part(knee_r, cm_sh, m_boot, Vector3(0, -0.21, 0))
	_part(knee_l, sm_ft, m_boot, Vector3(0, -0.39, 0.04), Vector3(PI * 0.5, 0, 0))
	_part(knee_r, sm_ft, m_boot, Vector3(0, -0.39, 0.04), Vector3(PI * 0.5, 0, 0))

	# Articulated arms & sleeves
	var arm_l := Node3D.new(); arm_l.position = Vector3(-0.195, 0.47, 0); body.add_child(arm_l)
	var arm_r := Node3D.new(); arm_r.position = Vector3( 0.195, 0.47, 0); body.add_child(arm_r)
	var sm_sh := SphereMesh.new(); sm_sh.radius = 0.058; sm_sh.height = 0.12; sm_sh.radial_segments = 8; sm_sh.rings = 4
	var cm_arm := CylinderMesh.new(); cm_arm.top_radius = 0.046; cm_arm.bottom_radius = 0.036; cm_arm.height = 0.50; cm_arm.radial_segments = 10
	var sm_hand := SphereMesh.new(); sm_hand.radius = 0.040; sm_hand.height = 0.08; sm_hand.radial_segments = 8; sm_hand.rings = 4
	_part(arm_l, sm_sh, m_trim, Vector3.ZERO)
	_part(arm_r, sm_sh, m_trim, Vector3.ZERO)
	_part(arm_l, cm_arm, m_coat, Vector3(0, -0.24, 0))
	_part(arm_r, cm_arm, m_coat, Vector3(0, -0.24, 0))
	_part(arm_l, sm_hand, m_skin, Vector3(0, -0.50, 0))
	_part(arm_r, sm_hand, m_skin, Vector3(0, -0.50, 0))

	# Role hand props (hidden cleanly while sitting!)
	var prop_n := Node3D.new(); arm_r.add_child(prop_n)
	var pr := str(st["prop"])
	if pr == "spear":
		var cm_st := CylinderMesh.new(); cm_st.top_radius = 0.018; cm_st.bottom_radius = 0.018; cm_st.height = 1.78; cm_st.radial_segments = 8
		_part(prop_n, cm_st, m_wood, Vector3(0, -0.05, 0.10))
		var cm_tp := CylinderMesh.new(); cm_tp.top_radius = 0.005; cm_tp.bottom_radius = 0.028; cm_tp.height = 0.24; cm_tp.radial_segments = 8
		_part(prop_n, cm_tp, m_steel, Vector3(0, 0.92, 0.10))
	elif pr == "musket":
		var cm_br := CylinderMesh.new(); cm_br.top_radius = 0.016; cm_br.bottom_radius = 0.018; cm_br.height = 1.48; cm_br.radial_segments = 8
		_part(prop_n, cm_br, m_steel, Vector3(0, 0.02, 0.10))
		var bm_sk := BoxMesh.new(); bm_sk.size = Vector3(0.04, 0.54, 0.07)
		_part(prop_n, bm_sk, m_wood, Vector3(0, -0.45, 0.10))
	elif pr == "hammer":
		var cm_hm := CylinderMesh.new(); cm_hm.top_radius = 0.014; cm_hm.bottom_radius = 0.014; cm_hm.height = 0.42; cm_hm.radial_segments = 8
		_part(prop_n, cm_hm, m_wood, Vector3(0, -0.46, 0.10), Vector3(0.85, 0, 0))
		var bm_hd := BoxMesh.new(); bm_hd.size = Vector3(0.08, 0.07, 0.14)
		_part(prop_n, bm_hd, m_steel, Vector3(0, -0.34, 0.24), Vector3(0.85, 0, 0))
	elif pr == "scepter" or pr == "staff":
		var cm_sc := CylinderMesh.new(); cm_sc.top_radius = 0.018; cm_sc.bottom_radius = 0.018; cm_sc.height = 1.25; cm_sc.radial_segments = 8
		_part(prop_n, cm_sc, m_gilt if pr == "scepter" else m_wood, Vector3(0, -0.18, 0.10))
		var sm_ob := SphereMesh.new(); sm_ob.radius = 0.048; sm_ob.height = 0.096; sm_ob.radial_segments = 10; sm_ob.rings = 5
		_part(prop_n, sm_ob, m_gilt, Vector3(0, 0.48, 0.10))
	elif pr == "scroll":
		var cm_sr := CylinderMesh.new(); cm_sr.top_radius = 0.022; cm_sr.bottom_radius = 0.022; cm_sr.height = 0.24; cm_sr.radial_segments = 8
		_part(prop_n, cm_sr, _mat(Color(0.90, 0.84, 0.68), 0.80), Vector3(0.04, -0.49, 0.11), Vector3(0.48, 0.0, 0.16))

	return {
		"root": root, "body": body, "skirt": skirt_n, "prop": prop_n,
		"leg_l": leg_l, "leg_r": leg_r, "knee_l": knee_l, "knee_r": knee_r,
		"arm_l": arm_l, "arm_r": arm_r, "phase": h * TAU,
	}


func draw(dt: float, viewer: Vector3, _vis_zones: Dictionary = {}) -> void:
	if sim == null:
		return
	_sim_t += dt
	var use_crowd := crowd != null and IzBodies.pieces_present()
	var npcs: Array = (crowd.get("npcs") as Array) if use_crowd else []
	var bound_slots := {}
	var cits: Array = sim.get("citizens")

	for ci in cits.size():
		var c: Dictionary = cits[ci]
		var id := str(c["id"])
		var cp: Dictionary = sim.call("citizen_pos", id)
		var at: Vector3 = cp["at"]
		var yaw := float(cp["yaw"])
		var moving := bool(cp["moving"])
		var sitting := (not moving) and (cp.has("seat") or (str(c.get("seat_id", "")) != "" and bool(c.get("seated", false))))

		var s: Dictionary = _st[id]
		s["at"] = at
		s["yaw"] = yaw
		s["on"] = at.distance_to(viewer) < 130.0
		s["sit"] = lerpf(float(s["sit"]), 1.0 if sitting else 0.0, minf(1.0, dt * 8.0))
		var sit_k := float(s["sit"])

		var mpfb_bound := false
		if use_crowd and bool(s["on"]) and ci < npcs.size():
			var act_spec := IzBodies.build_crowd_actor(c, at, yaw, sitting, _sim_t)
			var e: Dictionary = npcs[ci]
			e["exact_y"] = true
			e["world_pos"] = act_spec["pos"]
			e["yaw"] = yaw
			e["moving"] = moving
			if moving:
				e["move_clip"] = "walk"
			else:
				e["idle_clip"] = str(act_spec["clip"])
			bound_slots[ci] = true
			var act_node: Variant = e.get("actor")
			if act_node is Node3D:
				_crowd_pool[id] = act_node
				mpfb_bound = true

		var p: Dictionary = _puppets[id]
		var root: Node3D = p["root"]
		root.visible = bool(s["on"]) and not mpfb_bound
		root.position = at
		root.rotation.y = yaw
		if not root.visible:
			continue

		var body: Node3D = p["body"]
		var skirt_n: Node3D = p["skirt"]
		var prop_n: Node3D = p["prop"]
		var leg_l: Node3D = p["leg_l"]
		var leg_r: Node3D = p["leg_r"]
		var knee_l: Node3D = p["knee_l"]
		var knee_r: Node3D = p["knee_r"]
		var arm_l: Node3D = p["arm_l"]
		var arm_r: Node3D = p["arm_r"]
		prop_n.visible = (sit_k < 0.35)

		if moving:
			p["phase"] = float(p["phase"]) + dt * 7.2
			var sw := sin(float(p["phase"])) * 0.40
			body.position.z = 0.0
			skirt_n.rotation.x = 0.0
			skirt_n.scale.y = 1.0
			leg_l.position.y = 0.80; leg_r.position.y = 0.80
			leg_l.position.z = 0.0;  leg_r.position.z = 0.0
			leg_l.rotation.x = sw;   leg_r.rotation.x = -sw
			knee_l.rotation.x = maxf(0.0, -sw * 0.65)
			knee_r.rotation.x = maxf(0.0,  sw * 0.65)
			arm_l.rotation.x = -sw * 0.68
			arm_r.rotation.x =  sw * 0.68
			body.position.y = 0.86 + absf(sin(float(p["phase"]))) * 0.030
		else:
			p["phase"] = float(p["phase"]) + dt * 1.3
			var idle := sin(float(p["phase"])) * 0.04
			body.position.y = lerpf(0.86, 0.54, sit_k)
			body.position.z = lerpf(0.0, -0.02, sit_k)
			skirt_n.rotation.x = lerpf(0.0, -0.52, sit_k)
			skirt_n.scale = Vector3(lerpf(1.0, 0.88, sit_k), lerpf(1.0, 0.56, sit_k), lerpf(1.0, 0.72, sit_k))
			leg_l.position.y = lerpf(0.80, 0.52, sit_k)
			leg_r.position.y = lerpf(0.80, 0.52, sit_k)
			leg_l.position.z = lerpf(0.0, -0.02, sit_k)
			leg_r.position.z = lerpf(0.0, -0.02, sit_k)
			leg_l.rotation.x = lerpf(0.0, -1.52, sit_k)
			leg_r.rotation.x = lerpf(0.0, -1.52, sit_k)
			knee_l.rotation.x = lerpf(0.0,  1.52, sit_k)
			knee_r.rotation.x = lerpf(0.0,  1.52, sit_k)
			arm_l.rotation.x = lerpf(idle, -0.56, sit_k)
			arm_r.rotation.x = lerpf(-idle, -0.56, sit_k)

	if use_crowd and crowd.has_method("step_external_pool"):
		crowd.call("step_external_pool", dt, viewer, bound_slots)


func facing(eye: Vector3, fwd: Vector3, reach := 3.5) -> Dictionary:
	var best := {}
	var best_d := reach
	for c: Dictionary in (sim.get("citizens") as Array):
		var id := str(c["id"])
		var s: Dictionary = _st.get(id, {})
		if not bool(s.get("on", false)):
			continue
		var at: Vector3 = s["at"] + Vector3(0.0, 1.35, 0.0)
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
