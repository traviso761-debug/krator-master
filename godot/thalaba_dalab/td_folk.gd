extends Node3D
## DALAB TRADE MISSION & BIO-HUB DUAL-SCALE CROWD RENDERER (2026-12-30).
## Bridges real MakeHuman MPFB2 KratorSimCrowd (automatically active whenever gitignored
## `godot/data/characters/pieces/` is present on disk) with bespoke articulated fallback figures:
##   - Olive-green-skinned Dalabites in celadon/ochre tunics, copper Solar-Eye mitres & lancets
##   - Towering 3.8 m Dalab Giants (scale 2.05!): 2-Arm Patrol Giants with bronze spears &
##     Tiwanaku Eye shields + 4-Arm Temple Guard Giants with real second pair of articulated arms!
##   - Thalaba locals, Salphar sulfur carters, Rare Devisers scouts, Two Horns factors & Wardens.

const TdBodies := preload("res://thalaba_dalab/td_sim_bodies.gd")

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
	"arch_biologist": {"coat": Color(0.18, 0.44, 0.42), "trim": Color(0.86, 0.64, 0.28), "skin": Color(0.42, 0.56, 0.36), "hat": "mitre",  "prop": "lancet"},
	"high_priest":    {"coat": Color(0.14, 0.36, 0.38), "trim": Color(0.92, 0.72, 0.26), "skin": Color(0.40, 0.54, 0.35), "hat": "solar",  "prop": "staff"},
	"genepriest":     {"coat": Color(0.24, 0.48, 0.40), "trim": Color(0.82, 0.58, 0.28), "skin": Color(0.44, 0.58, 0.38), "hat": "mitre",  "prop": "lancet"},
	"trade_factor":   {"coat": Color(0.58, 0.38, 0.22), "trim": Color(0.24, 0.62, 0.58), "skin": Color(0.45, 0.57, 0.39), "hat": "band",   "prop": "tablet"},
	"skinchanger":    {"coat": Color(0.22, 0.24, 0.26), "trim": Color(0.42, 0.64, 0.56), "skin": Color(0.48, 0.58, 0.42), "hat": "hood",   "prop": "none"},
	"servant":        {"coat": Color(0.56, 0.48, 0.34), "trim": Color(0.26, 0.54, 0.48), "skin": Color(0.46, 0.59, 0.40), "hat": "band",   "prop": "none"},
	"giant_patrol":   {"coat": Color(0.38, 0.26, 0.18), "trim": Color(0.82, 0.54, 0.24), "skin": Color(0.68, 0.56, 0.44), "hat": "crest",  "prop": "spear"},
	"giant_temple":   {"coat": Color(0.24, 0.34, 0.32), "trim": Color(0.90, 0.66, 0.24), "skin": Color(0.64, 0.52, 0.42), "hat": "crest",  "prop": "falx4"},
	"supplier":       {"coat": Color(0.52, 0.36, 0.24), "trim": Color(0.84, 0.72, 0.26), "skin": Color(0.76, 0.58, 0.44), "hat": "felt",   "prop": "none"},
	"patient":        {"coat": Color(0.48, 0.30, 0.26), "trim": Color(0.82, 0.74, 0.56), "skin": Color(0.78, 0.60, 0.46), "hat": "turban", "prop": "none"},
	"expedition":     {"coat": Color(0.36, 0.42, 0.28), "trim": Color(0.76, 0.56, 0.28), "skin": Color(0.74, 0.56, 0.42), "hat": "felt",   "prop": "staff"},
	"deviser_scout":  {"coat": Color(0.22, 0.46, 0.48), "trim": Color(0.88, 0.68, 0.26), "skin": Color(0.76, 0.58, 0.44), "hat": "felt",   "prop": "tablet"},
	"horns_factor":   {"coat": Color(0.54, 0.18, 0.18), "trim": Color(0.88, 0.70, 0.26), "skin": Color(0.74, 0.56, 0.42), "hat": "felt",   "prop": "tablet"},
	"warden":         {"coat": Color(0.28, 0.26, 0.32), "trim": Color(0.84, 0.64, 0.24), "skin": Color(0.75, 0.57, 0.43), "hat": "crest",  "prop": "spear"},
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
	var rl := str(c.get("td_role", "patient"))
	var st: Dictionary = ROLE_STYLE.get(rl, ROLE_STYLE["patient"])
	var is_giant := bool(c.get("is_giant", false))
	var is_4arm := (rl == "giant_temple")
	var h := float(sim.call("_h", int(c["i"]), 711))
	var base_coat: Color = st["coat"]
	var coat_col := Color(
		clampf(base_coat.r * (0.88 + 0.24 * h), 0.08, 0.94),
		clampf(base_coat.g * (0.88 + 0.24 * h), 0.08, 0.94),
		clampf(base_coat.b * (0.88 + 0.24 * h), 0.08, 0.94)
	)
	var m_coat := _mat(coat_col, 0.80)
	var m_trim := _mat(st["trim"] as Color, 0.58, 0.35 if is_giant else 0.0)
	var m_skin := _mat(st["skin"] as Color, 0.68)
	var m_boot := _mat(Color(0.20, 0.16, 0.14), 0.78)
	var m_cop := _mat(Color(0.84, 0.54, 0.28), 0.34, 0.85)
	var m_teal := _mat(Color(0.24, 0.78, 0.76), 0.38, 0.10)

	var root := Node3D.new()
	root.name = "Folk_" + str(c["id"])
	if is_giant:
		root.scale = Vector3(2.05, 2.05, 2.05)   # ~3.8 m tall Dalab Giant!
	add_child(root)

	var body := Node3D.new()
	body.position.y = 0.86
	root.add_child(body)

	# Sculpted tapered robe torso, draped shoulder mantle, waist sash & pleated flared skirt (ZERO BoxMesh bodies!)
	var cm_torso := CylinderMesh.new()
	cm_torso.top_radius = 0.215 if is_giant else 0.178
	cm_torso.bottom_radius = 0.185 if is_giant else 0.155
	cm_torso.height = 0.52
	cm_torso.radial_segments = 12
	_part(body, cm_torso, m_coat, Vector3(0, 0.26, 0))
	# Broad rounded shoulder mantle & Dalab stepped copper collar stole
	var cm_mantle := CylinderMesh.new()
	cm_mantle.top_radius = 0.12
	cm_mantle.bottom_radius = 0.245 if is_giant else 0.205
	cm_mantle.height = 0.16
	cm_mantle.radial_segments = 12
	_part(body, cm_mantle, m_trim, Vector3(0, 0.48, 0))
	var cm_sash := CylinderMesh.new()
	cm_sash.top_radius = 0.195 if is_giant else 0.164
	cm_sash.bottom_radius = 0.200 if is_giant else 0.168
	cm_sash.height = 0.10
	cm_sash.radial_segments = 12
	_part(body, cm_sash, m_trim, Vector3(0, 0.03, 0))
	# Pleated / flared lower tunic or priest robe skirt on dedicated hinge so seated figures NEVER slice through stools/benches!
	var skirt_n := Node3D.new()
	skirt_n.position = Vector3(0, 0.02, 0)
	body.add_child(skirt_n)
	var cm_skirt := CylinderMesh.new()
	cm_skirt.top_radius = 0.185 if is_giant else 0.158
	cm_skirt.bottom_radius = 0.245 if is_giant else 0.228
	cm_skirt.height = 0.48
	cm_skirt.radial_segments = 14
	_part(skirt_n, cm_skirt, m_coat, Vector3(0, -0.22, 0))
	var cm_hem := CylinderMesh.new()
	cm_hem.top_radius = 0.240 if is_giant else 0.224
	cm_hem.bottom_radius = 0.250 if is_giant else 0.234
	cm_hem.height = 0.05
	cm_hem.radial_segments = 14
	_part(skirt_n, cm_hem, m_trim, Vector3(0, -0.45, 0))

	# Neck, sculpted oval head, brow/nose profile & role headwear
	var cm_neck := CylinderMesh.new(); cm_neck.top_radius = 0.055; cm_neck.bottom_radius = 0.068; cm_neck.height = 0.11; cm_neck.radial_segments = 10
	_part(body, cm_neck, m_skin, Vector3(0, 0.58, 0))
	var sm_head := CapsuleMesh.new(); sm_head.radius = 0.105; sm_head.height = 0.24; sm_head.radial_segments = 12; sm_head.rings = 6
	_part(body, sm_head, m_skin, Vector3(0, 0.72, 0.01))
	var m_hair := _mat(Color(0.14, 0.12, 0.11) if not is_giant else Color(0.24, 0.18, 0.13), 0.86)
	var sm_hair := SphereMesh.new(); sm_hair.radius = 0.112; sm_hair.height = 0.18; sm_hair.radial_segments = 10; sm_hair.rings = 5
	_part(body, sm_hair, m_hair, Vector3(0, 0.76, -0.025))
	var hat := str(st["hat"])
	if hat == "solar":
		var cm_m := CylinderMesh.new(); cm_m.top_radius = 0.135; cm_m.bottom_radius = 0.115; cm_m.height = 0.24; cm_m.radial_segments = 12
		_part(body, cm_m, m_trim, Vector3(0, 0.89, 0))
		var sm_eye := SphereMesh.new(); sm_eye.radius = 0.058; sm_eye.height = 0.11; sm_eye.radial_segments = 10; sm_eye.rings = 5
		_part(body, sm_eye, m_teal, Vector3(0, 0.90, 0.11))
	elif hat == "mitre":
		var cm_m2 := CylinderMesh.new(); cm_m2.top_radius = 0.075; cm_m2.bottom_radius = 0.122; cm_m2.height = 0.20; cm_m2.radial_segments = 12
		_part(body, cm_m2, m_coat, Vector3(0, 0.87, 0))
		var cm_b := CylinderMesh.new(); cm_b.top_radius = 0.132; cm_b.bottom_radius = 0.132; cm_b.height = 0.05; cm_b.radial_segments = 12
		_part(body, cm_b, m_trim, Vector3(0, 0.79, 0))
	elif hat == "crest":
		var cm_h := CylinderMesh.new(); cm_h.top_radius = 0.118; cm_h.bottom_radius = 0.132; cm_h.height = 0.14; cm_h.radial_segments = 12
		_part(body, cm_h, m_cop, Vector3(0, 0.84, 0))
		var bm_cr := BoxMesh.new(); bm_cr.size = Vector3(0.05, 0.13, 0.26)
		_part(body, bm_cr, m_trim, Vector3(0, 0.93, 0))
	elif hat == "hood":
		var sm_hd := SphereMesh.new(); sm_hd.radius = 0.135; sm_hd.height = 0.26; sm_hd.radial_segments = 12; sm_hd.rings = 6
		_part(body, sm_hd, m_coat, Vector3(0, 0.75, -0.02))
	elif hat == "turban" or hat == "felt":
		var cm_t := CylinderMesh.new(); cm_t.top_radius = 0.138; cm_t.bottom_radius = 0.146; cm_t.height = 0.11; cm_t.radial_segments = 12
		_part(body, cm_t, m_trim if hat == "turban" else m_boot, Vector3(0, 0.82, 0))
		if hat == "felt":
			var cm_br := CylinderMesh.new(); cm_br.top_radius = 0.22; cm_br.bottom_radius = 0.23; cm_br.height = 0.025; cm_br.radial_segments = 14
			_part(body, cm_br, m_boot, Vector3(0, 0.78, 0))
	elif hat == "band":
		var cm_bd := CylinderMesh.new(); cm_bd.top_radius = 0.118; cm_bd.bottom_radius = 0.118; cm_bd.height = 0.055; cm_bd.radial_segments = 12
		_part(body, cm_bd, m_trim, Vector3(0, 0.79, 0))

	# Sculpted cylindrical legs with articulated knees & leather boots (crisp seated poses!)
	var leg_l := Node3D.new(); leg_l.position = Vector3(-0.095, 0.80, 0); root.add_child(leg_l)
	var leg_r := Node3D.new(); leg_r.position = Vector3( 0.095, 0.80, 0); root.add_child(leg_r)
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

	# Sculpted Primary Arms with rounded shoulder caps, tapered sleeves & hands
	var arm_l := Node3D.new(); arm_l.position = Vector3(-0.235 if is_giant else -0.195, 0.47, 0); body.add_child(arm_l)
	var arm_r := Node3D.new(); arm_r.position = Vector3( 0.235 if is_giant else  0.195, 0.47, 0); body.add_child(arm_r)
	var sm_sh := SphereMesh.new(); sm_sh.radius = 0.072 if is_giant else 0.058; sm_sh.height = 0.13; sm_sh.radial_segments = 8; sm_sh.rings = 4
	var cm_arm := CylinderMesh.new(); cm_arm.top_radius = 0.056 if is_giant else 0.046; cm_arm.bottom_radius = 0.042 if is_giant else 0.036; cm_arm.height = 0.50; cm_arm.radial_segments = 10
	var sm_hand := SphereMesh.new(); sm_hand.radius = 0.042; sm_hand.height = 0.09; sm_hand.radial_segments = 8; sm_hand.rings = 4
	var m_arm := m_skin if rl in ["servant", "giant_patrol"] else m_coat
	_part(arm_l, sm_sh, m_trim, Vector3(0, 0.0, 0))
	_part(arm_r, sm_sh, m_trim, Vector3(0, 0.0, 0))
	_part(arm_l, cm_arm, m_arm, Vector3(0, -0.24, 0))
	_part(arm_r, cm_arm, m_arm, Vector3(0, -0.24, 0))
	_part(arm_l, sm_hand, m_skin, Vector3(0, -0.50, 0))
	_part(arm_r, sm_hand, m_skin, Vector3(0, -0.50, 0))

	# REAL Second Pair of Sculpted Muscular Arms for 4-Arm Temple Guard Giants (`mod_arms_flesh`!)
	if is_4arm:
		for sx: float in [-1.0, 1.0]:
			var low_arm := Node3D.new()
			low_arm.position = Vector3(sx * 0.22, 0.23, 0.04)
			low_arm.rotation = Vector3(-0.45, 0.0, sx * 0.24)
			body.add_child(low_arm)
			_part(low_arm, sm_sh, m_skin, Vector3(0, 0.0, 0))
			_part(low_arm, cm_arm, m_skin, Vector3(0, -0.23, 0))
			_part(low_arm, sm_hand, m_skin, Vector3(0, -0.49, 0))
			var bm_fx := BoxMesh.new(); bm_fx.size = Vector3(0.03, 0.56, 0.07)
			_part(low_arm, bm_fx, m_cop, Vector3(0, -0.52, 0.14), Vector3(0.65, 0, 0))

	# Pack & hand props (hidden automatically while sitting!)
	var pack_n := Node3D.new(); body.add_child(pack_n)
	if rl in ["supplier", "expedition"]:
		var cm_pk := CylinderMesh.new(); cm_pk.top_radius = 0.14; cm_pk.bottom_radius = 0.15; cm_pk.height = 0.38; cm_pk.radial_segments = 10
		_part(pack_n, cm_pk, m_boot, Vector3(0, 0.29, -0.20))

	var prop_n := Node3D.new(); arm_r.add_child(prop_n)
	var pr := str(st["prop"])
	if pr == "staff" or pr == "spear":
		var cm_st := CylinderMesh.new(); cm_st.top_radius = 0.022; cm_st.bottom_radius = 0.022; cm_st.height = 1.68; cm_st.radial_segments = 8
		_part(prop_n, cm_st, m_cop, Vector3(0, -0.10, 0.10))
		if pr == "staff":
			var cm_hd := CylinderMesh.new(); cm_hd.top_radius = 0.09; cm_hd.bottom_radius = 0.09; cm_hd.height = 0.04; cm_hd.radial_segments = 12
			_part(prop_n, cm_hd, m_teal, Vector3(0, 0.74, 0.10), Vector3(PI * 0.5, 0, 0))
	elif pr == "falx4":
		var bm_sh := CylinderMesh.new(); bm_sh.top_radius = 0.28; bm_sh.bottom_radius = 0.28; bm_sh.height = 0.05; bm_sh.radial_segments = 12
		_part(arm_l, bm_sh, m_cop, Vector3(-0.08, -0.30, 0.14), Vector3(PI * 0.5, 0, 0))
	elif pr == "tablet":
		var bm_tb := BoxMesh.new(); bm_tb.size = Vector3(0.18, 0.24, 0.03)
		_part(prop_n, bm_tb, m_trim, Vector3(0, -0.46, 0.10), Vector3(-0.5, 0, 0))
	elif pr == "lancet":
		var cm_ln := CylinderMesh.new(); cm_ln.top_radius = 0.015; cm_ln.bottom_radius = 0.015; cm_ln.height = 0.36; cm_ln.radial_segments = 8
		_part(prop_n, cm_ln, m_teal, Vector3(0, -0.48, 0.10), Vector3(0.7, 0, 0))

	return {
		"root": root, "body": body, "skirt": skirt_n, "pack": pack_n, "prop": prop_n,
		"leg_l": leg_l, "leg_r": leg_r, "knee_l": knee_l, "knee_r": knee_r,
		"arm_l": arm_l, "arm_r": arm_r, "phase": h * TAU,
	}


func draw(dt: float, viewer: Vector3, _vis_zones: Dictionary = {}) -> void:
	if sim == null:
		return
	_sim_t += dt
	var use_crowd := crowd != null and TdBodies.pieces_present()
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
		s["on"] = at.distance_to(viewer) < 115.0
		s["sit"] = lerpf(float(s["sit"]), 1.0 if sitting else 0.0, minf(1.0, dt * 8.0))
		var sit_k := float(s["sit"])

		var mpfb_bound := false
		if use_crowd and bool(s["on"]) and ci < npcs.size():
			var act_spec := TdBodies.build_crowd_actor(c, at, yaw, sitting, _sim_t)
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
		var pack_n: Node3D = p["pack"]
		var prop_n: Node3D = p["prop"]
		var leg_l: Node3D = p["leg_l"]
		var leg_r: Node3D = p["leg_r"]
		var knee_l: Node3D = p["knee_l"]
		var knee_r: Node3D = p["knee_r"]
		var arm_l: Node3D = p["arm_l"]
		var arm_r: Node3D = p["arm_r"]
		pack_n.visible = (sit_k < 0.35)
		prop_n.visible = (sit_k < 0.35)

		if moving:
			p["phase"] = float(p["phase"]) + dt * (4.8 if bool(c["is_giant"]) else 7.2)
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
			body.position.y = lerpf(0.86, 0.62, sit_k)
			body.position.z = lerpf(0.0, 0.04, sit_k)
			# Drape lower robe smoothly forward over the lap/thighs above seat height (ZERO bench/stool clipping!)
			skirt_n.rotation.x = lerpf(0.0, -1.42, sit_k)
			skirt_n.scale.y = lerpf(1.0, 0.56, sit_k)
			leg_l.position.y = lerpf(0.80, 0.56, sit_k)
			leg_r.position.y = lerpf(0.80, 0.56, sit_k)
			leg_l.position.z = lerpf(0.0, 0.04, sit_k)
			leg_r.position.z = lerpf(0.0, 0.04, sit_k)
			leg_l.rotation.x = lerpf(0.0, -1.50, sit_k)
			leg_r.rotation.x = lerpf(0.0, -1.50, sit_k)
			knee_l.rotation.x = lerpf(0.0,  1.50, sit_k)
			knee_r.rotation.x = lerpf(0.0,  1.50, sit_k)
			arm_l.rotation.x = lerpf(idle, -0.58, sit_k)
			arm_r.rotation.x = lerpf(-idle, -0.58, sit_k)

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
		var eye_h := 2.4 if bool(c.get("is_giant", false)) else 1.35
		var at: Vector3 = s["at"] + Vector3(0.0, eye_h, 0.0)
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
