extends Node3D
## THE LANDING DOCKYARDS & QUAY CROWD RENDERER (2026-12-30).
## Bridges real MakeHuman MPFB2 KratorSimCrowd (automatically active whenever gitignored
## `godot/data/characters/pieces/` is present on disk) with sculpted articulated tropical
## Xanadui harbor fallback figures (Harbormaster silk brocade, Askari crested helms & spears,
## Northern Hired Musketeers with wide-brimmed hats & long matchlocks, Shipwrights with mallets,
## Stevedores carrying cargo chests, Lighthouse Keepers with oil-cans, and Lake Boatmen!).

const LdBodies := preload("res://landing_dockyards/ld_sim_bodies.gd")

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
	"harbormaster":       {"coat": Color(0.16, 0.36, 0.56), "trim": Color(0.92, 0.76, 0.30), "skin": Color(0.75, 0.57, 0.43), "hat": "turban", "prop": "scroll"},
	"customs_clerk":      {"coat": Color(0.24, 0.46, 0.48), "trim": Color(0.88, 0.72, 0.32), "skin": Color(0.76, 0.58, 0.44), "hat": "cap",    "prop": "scroll"},
	"askari":             {"coat": Color(0.56, 0.18, 0.18), "trim": Color(0.86, 0.68, 0.28), "skin": Color(0.73, 0.55, 0.41), "hat": "crest",  "prop": "spear"},
	"hired_musketeer":    {"coat": Color(0.22, 0.26, 0.34), "trim": Color(0.78, 0.56, 0.24), "skin": Color(0.82, 0.68, 0.56), "hat": "felt",   "prop": "musket"},
	"master_shipwright":  {"coat": Color(0.48, 0.32, 0.20), "trim": Color(0.84, 0.64, 0.28), "skin": Color(0.74, 0.56, 0.42), "hat": "cap",    "prop": "mallet"},
	"shipwright":         {"coat": Color(0.56, 0.40, 0.26), "trim": Color(0.32, 0.24, 0.18), "skin": Color(0.73, 0.55, 0.41), "hat": "band",   "prop": "mallet"},
	"caulker":            {"coat": Color(0.26, 0.24, 0.22), "trim": Color(0.74, 0.44, 0.18), "skin": Color(0.71, 0.53, 0.39), "hat": "band",   "prop": "ladle"},
	"sailmaker":          {"coat": Color(0.76, 0.70, 0.58), "trim": Color(0.24, 0.52, 0.58), "skin": Color(0.75, 0.58, 0.44), "hat": "scarf",  "prop": "scroll"},
	"stevedore":          {"coat": Color(0.58, 0.48, 0.34), "trim": Color(0.78, 0.46, 0.18), "skin": Color(0.71, 0.53, 0.39), "hat": "band",   "prop": "crate"},
	"barge_pilot":        {"coat": Color(0.18, 0.42, 0.52), "trim": Color(0.86, 0.70, 0.34), "skin": Color(0.72, 0.54, 0.40), "hat": "felt",   "prop": "oar"},
	"lighthouse_keeper":  {"coat": Color(0.76, 0.50, 0.16), "trim": Color(0.22, 0.46, 0.54), "skin": Color(0.74, 0.56, 0.42), "hat": "cap",    "prop": "oilcan"},
	"lower_quay_boatman": {"coat": Color(0.18, 0.28, 0.36), "trim": Color(0.24, 0.56, 0.72), "skin": Color(0.70, 0.52, 0.38), "hat": "hood",   "prop": "oar"},
	"teamster":           {"coat": Color(0.52, 0.38, 0.24), "trim": Color(0.82, 0.58, 0.22), "skin": Color(0.73, 0.55, 0.41), "hat": "felt",   "prop": "staff"},
	"twohorns_factor":    {"coat": Color(0.46, 0.18, 0.28), "trim": Color(0.92, 0.76, 0.32), "skin": Color(0.77, 0.60, 0.46), "hat": "turban", "prop": "scroll"},
	"visiting_trader":    {"coat": Color(0.28, 0.48, 0.38), "trim": Color(0.88, 0.66, 0.28), "skin": Color(0.74, 0.56, 0.42), "hat": "turban", "prop": "none"},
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
	var rl := str(c.get("ld_role", "stevedore"))
	var st: Dictionary = ROLE_STYLE.get(rl, ROLE_STYLE["stevedore"])
	var h := float(sim.call("_h", int(c["i"]), 911))
	var base_coat: Color = st["coat"]
	var coat_col := Color(
		clampf(base_coat.r * (0.88 + 0.24 * h), 0.08, 0.94),
		clampf(base_coat.g * (0.88 + 0.24 * h), 0.08, 0.94),
		clampf(base_coat.b * (0.88 + 0.24 * h), 0.08, 0.94)
	)
	var m_coat := _mat(coat_col, 0.80)
	var m_trim := _mat(st["trim"] as Color, 0.56, 0.22 if rl in ["harbormaster", "askari", "twohorns_factor"] else 0.0)
	var m_skin := _mat(st["skin"] as Color, 0.68)
	var m_boot := _mat(Color(0.22, 0.16, 0.13), 0.78)
	var m_brass := _mat(Color(0.86, 0.68, 0.28), 0.34, 0.82)
	var m_iron := _mat(Color(0.32, 0.34, 0.38), 0.44, 0.82)
	var m_wood := _mat(Color(0.52, 0.34, 0.20), 0.78)

	var root := Node3D.new()
	root.name = "Folk_" + str(c["id"])
	add_child(root)

	var body := Node3D.new()
	body.position.y = 0.86
	root.add_child(body)

	# Sculpted tropical Xanadu tunic/kaftan torso, collar mantle, sash & open-hem skirt
	var cm_torso := CylinderMesh.new()
	cm_torso.top_radius = 0.176; cm_torso.bottom_radius = 0.154; cm_torso.height = 0.52; cm_torso.radial_segments = 12
	_part(body, cm_torso, m_coat, Vector3(0, 0.26, 0))
	var cm_mantle := CylinderMesh.new()
	cm_mantle.top_radius = 0.118; cm_mantle.bottom_radius = 0.204; cm_mantle.height = 0.16; cm_mantle.radial_segments = 12
	_part(body, cm_mantle, m_trim, Vector3(0, 0.48, 0))
	var cm_sash := CylinderMesh.new()
	cm_sash.top_radius = 0.164; cm_sash.bottom_radius = 0.168; cm_sash.height = 0.10; cm_sash.radial_segments = 12
	_part(body, cm_sash, m_trim, Vector3(0, 0.03, 0))

	# Dedicated hinged open-hem tunic skirt so seated figures drape naturally with ZERO flat disc
	var skirt_n := Node3D.new()
	skirt_n.position = Vector3(0, 0.02, 0)
	body.add_child(skirt_n)
	var cm_skirt := CylinderMesh.new()
	cm_skirt.top_radius = 0.158; cm_skirt.bottom_radius = 0.214; cm_skirt.height = 0.42; cm_skirt.radial_segments = 14
	cm_skirt.cap_bottom = false
	_part(skirt_n, cm_skirt, m_coat, Vector3(0, -0.20, 0))

	# Neck, sculpted oval head, hair & headwear
	var cm_neck := CylinderMesh.new(); cm_neck.top_radius = 0.055; cm_neck.bottom_radius = 0.068; cm_neck.height = 0.11; cm_neck.radial_segments = 10
	_part(body, cm_neck, m_skin, Vector3(0, 0.58, 0))
	var sm_head := CapsuleMesh.new(); sm_head.radius = 0.104; sm_head.height = 0.24; sm_head.radial_segments = 12; sm_head.rings = 6
	_part(body, sm_head, m_skin, Vector3(0, 0.72, 0.01))
	var m_hair := _mat(Color(0.14, 0.11, 0.10), 0.86)
	var sm_hair := SphereMesh.new(); sm_hair.radius = 0.110; sm_hair.height = 0.18; sm_hair.radial_segments = 10; sm_hair.rings = 5
	_part(body, sm_hair, m_hair, Vector3(0, 0.76, -0.025))
	var hat := str(st["hat"])
	if hat == "turban":
		var cm_t := CylinderMesh.new(); cm_t.top_radius = 0.142; cm_t.bottom_radius = 0.150; cm_t.height = 0.12; cm_t.radial_segments = 12
		_part(body, cm_t, m_trim, Vector3(0, 0.82, 0))
	elif hat == "crest":
		var cm_h := CylinderMesh.new(); cm_h.top_radius = 0.116; cm_h.bottom_radius = 0.130; cm_h.height = 0.14; cm_h.radial_segments = 12
		_part(body, cm_h, m_brass, Vector3(0, 0.84, 0))
		var bm_cr := BoxMesh.new(); bm_cr.size = Vector3(0.045, 0.12, 0.24)
		_part(body, bm_cr, m_coat, Vector3(0, 0.92, 0))
	elif hat == "felt" or hat == "cap":
		var cm_c := CylinderMesh.new(); cm_c.top_radius = 0.118; cm_c.bottom_radius = 0.134; cm_c.height = 0.11; cm_c.radial_segments = 12
		_part(body, cm_c, m_trim if hat == "cap" else m_boot, Vector3(0, 0.82, 0))
		if hat == "felt":
			var cm_br := CylinderMesh.new(); cm_br.top_radius = 0.22; cm_br.bottom_radius = 0.23; cm_br.height = 0.025; cm_br.radial_segments = 14
			_part(body, cm_br, m_boot, Vector3(0, 0.78, 0))
	elif hat == "hood":
		var sm_hd := SphereMesh.new(); sm_hd.radius = 0.136; sm_hd.height = 0.26; sm_hd.radial_segments = 12; sm_hd.rings = 6
		_part(body, sm_hd, m_coat, Vector3(0, 0.75, -0.02))
	elif hat == "scarf" or hat == "band":
		var cm_bd := CylinderMesh.new(); cm_bd.top_radius = 0.118; cm_bd.bottom_radius = 0.118; cm_bd.height = 0.055; cm_bd.radial_segments = 12
		_part(body, cm_bd, m_trim, Vector3(0, 0.79, 0))

	# Articulated cylindrical legs, knees & boots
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

	# Articulated arms & hands
	var arm_l := Node3D.new(); arm_l.position = Vector3(-0.195, 0.47, 0); body.add_child(arm_l)
	var arm_r := Node3D.new(); arm_r.position = Vector3( 0.195, 0.47, 0); body.add_child(arm_r)
	var sm_sh := SphereMesh.new(); sm_sh.radius = 0.058; sm_sh.height = 0.12; sm_sh.radial_segments = 8; sm_sh.rings = 4
	var cm_arm := CylinderMesh.new(); cm_arm.top_radius = 0.046; cm_arm.bottom_radius = 0.036; cm_arm.height = 0.50; cm_arm.radial_segments = 10
	var sm_hand := SphereMesh.new(); sm_hand.radius = 0.042; sm_hand.height = 0.09; sm_hand.radial_segments = 8; sm_hand.rings = 4
	_part(arm_l, sm_sh, m_trim, Vector3(0, 0.0, 0))
	_part(arm_r, sm_sh, m_trim, Vector3(0, 0.0, 0))
	_part(arm_l, cm_arm, m_coat, Vector3(0, -0.24, 0))
	_part(arm_r, cm_arm, m_coat, Vector3(0, -0.24, 0))
	_part(arm_l, sm_hand, m_skin, Vector3(0, -0.50, 0))
	_part(arm_r, sm_hand, m_skin, Vector3(0, -0.50, 0))

	# Role-specific harbor hand props (hidden automatically while seated!)
	var prop_n := Node3D.new(); arm_r.add_child(prop_n)
	var pr := str(st["prop"])
	if pr == "spear" or pr == "staff":
		var cm_st := CylinderMesh.new(); cm_st.top_radius = 0.016; cm_st.bottom_radius = 0.018; cm_st.height = 1.48; cm_st.radial_segments = 8
		_part(prop_n, cm_st, m_wood, Vector3(0.20, -0.38, 0.14), Vector3(0.0, 0.0, -0.08))
		if pr == "spear":
			var cm_tip := CylinderMesh.new(); cm_tip.top_radius = 0.004; cm_tip.bottom_radius = 0.036; cm_tip.height = 0.20; cm_tip.radial_segments = 8
			_part(prop_n, cm_tip, m_iron, Vector3(0.26, 0.42, 0.14), Vector3(0.0, 0.0, -0.08))
	elif pr == "musket":
		# Northern Hired Musketeer long matchlock barrel & walnut stock carried shoulder-port!
		var bm_stk := BoxMesh.new(); bm_stk.size = Vector3(0.05, 0.62, 0.08)
		_part(prop_n, bm_stk, m_wood, Vector3(0.14, -0.32, 0.14), Vector3(-0.18, 0, -0.10))
		var cm_bar := CylinderMesh.new(); cm_bar.top_radius = 0.016; cm_bar.bottom_radius = 0.018; cm_bar.height = 1.05; cm_bar.radial_segments = 8
		_part(prop_n, cm_bar, m_iron, Vector3(0.19, 0.24, 0.06), Vector3(-0.18, 0, -0.10))
	elif pr == "oar":
		var cm_o := CylinderMesh.new(); cm_o.top_radius = 0.018; cm_o.bottom_radius = 0.018; cm_o.height = 1.50; cm_o.radial_segments = 8
		_part(prop_n, cm_o, m_wood, Vector3(0.20, -0.32, 0.12), Vector3(0, 0, -0.10))
		var bm_bl := BoxMesh.new(); bm_bl.size = Vector3(0.14, 0.40, 0.025)
		_part(prop_n, bm_bl, m_wood, Vector3(0.27, 0.44, 0.12), Vector3(0, 0, -0.10))
	elif pr == "mallet" or pr == "ladle":
		var cm_h := CylinderMesh.new(); cm_h.top_radius = 0.016; cm_h.bottom_radius = 0.016; cm_h.height = 0.44; cm_h.radial_segments = 8
		_part(prop_n, cm_h, m_wood, Vector3(0.06, -0.50, 0.16), Vector3(0.5, 0, -0.15))
		var bm_hd := BoxMesh.new(); bm_hd.size = Vector3(0.16, 0.09, 0.09)
		_part(prop_n, bm_hd, m_iron if pr == "ladle" else m_wood, Vector3(0.08, -0.42, 0.34))
	elif pr == "crate":
		var bm_cr := BoxMesh.new(); bm_cr.size = Vector3(0.32, 0.24, 0.28)
		_part(prop_n, bm_cr, m_wood, Vector3(-0.14, -0.44, 0.22))
	elif pr == "oilcan":
		var cm_oc := CylinderMesh.new(); cm_oc.top_radius = 0.06; cm_oc.bottom_radius = 0.085; cm_oc.height = 0.24; cm_oc.radial_segments = 10
		_part(prop_n, cm_oc, m_brass, Vector3(0.02, -0.50, 0.12))
	elif pr == "scroll":
		var cm_sc2 := CylinderMesh.new(); cm_sc2.top_radius = 0.026; cm_sc2.bottom_radius = 0.026; cm_sc2.height = 0.30; cm_sc2.radial_segments = 8
		_part(prop_n, cm_sc2, _mat(Color(0.92, 0.86, 0.70), 0.75), Vector3(0.09, -0.46, 0.14), Vector3(0.28, 0, -0.22))

	return {
		"root": root, "body": body, "skirt": skirt_n, "prop": prop_n,
		"leg_l": leg_l, "leg_r": leg_r, "knee_l": knee_l, "knee_r": knee_r,
		"arm_l": arm_l, "arm_r": arm_r, "phase": h * TAU,
	}


func draw(dt: float, viewer: Vector3, _vis_zones: Dictionary = {}) -> void:
	if sim == null:
		return
	_sim_t += dt
	var use_crowd := crowd != null and LdBodies.pieces_present()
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
		s["on"] = at.distance_to(viewer) < 135.0
		s["sit"] = lerpf(float(s["sit"]), 1.0 if sitting else 0.0, minf(1.0, dt * 8.0))
		var sit_k := float(s["sit"])

		var mpfb_bound := false
		if use_crowd and bool(s["on"]) and ci < npcs.size():
			var act_spec := LdBodies.build_crowd_actor(c, at, yaw, sitting, _sim_t)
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
			skirt_n.scale = Vector3.ONE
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
			skirt_n.rotation.x = lerpf(0.0, -0.32, sit_k)
			skirt_n.scale = Vector3(1.0, lerpf(1.0, 0.50, sit_k), lerpf(1.0, 1.12, sit_k))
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
