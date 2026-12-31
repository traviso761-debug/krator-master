extends Node3D
## MĀITI-PHĀUNTAN HERO BATHHOUSE CROWD RENDERER (2026-12-30).
## Bridges real MakeHuman MPFB2 KratorSimCrowd (automatically active whenever gitignored
## `godot/data/characters/pieces/` is present on disk) with sculpted Xanadui fallback figures:
##   - Silk-robed Viziers, Pleasure-Dome courtiers, veiled Gihon envoy, White Lily monks in ivory cowls,
##     saffron-turbaned bath attendants, Askari guards, Lake Erehwon boatmen, and dark-cloaked smugglers.
##   - Hinged lower robe skirts fold smoothly over thighs when seated so robes NEVER clip benches/divans!

const MbBodies := preload("res://maiti_bathhouse/mb_sim_bodies.gd")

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
	"bath_master":  {"coat": Color(0.16, 0.44, 0.46), "trim": Color(0.92, 0.74, 0.28), "skin": Color(0.76, 0.56, 0.42), "hat": "turban_gold", "prop": "staff"},
	"steward":      {"coat": Color(0.20, 0.52, 0.50), "trim": Color(0.88, 0.70, 0.30), "skin": Color(0.78, 0.58, 0.44), "hat": "turban",      "prop": "tablet"},
	"attendant":    {"coat": Color(0.74, 0.68, 0.56), "trim": Color(0.20, 0.58, 0.58), "skin": Color(0.74, 0.54, 0.40), "hat": "band",        "prop": "towel"},
	"waiter":       {"coat": Color(0.68, 0.22, 0.24), "trim": Color(0.92, 0.74, 0.30), "skin": Color(0.76, 0.57, 0.43), "hat": "cap",         "prop": "tray"},
	"musician":     {"coat": Color(0.62, 0.18, 0.32), "trim": Color(0.94, 0.78, 0.34), "skin": Color(0.78, 0.60, 0.46), "hat": "cap",         "prop": "none"},
	"plumber":      {"coat": Color(0.36, 0.30, 0.26), "trim": Color(0.82, 0.52, 0.26), "skin": Color(0.70, 0.50, 0.38), "hat": "band",        "prop": "wrench"},
	"lily_prior":   {"coat": Color(0.88, 0.86, 0.80), "trim": Color(0.56, 0.74, 0.62), "skin": Color(0.76, 0.58, 0.45), "hat": "hood_white",  "prop": "scroll"},
	"lily_monk":    {"coat": Color(0.84, 0.82, 0.76), "trim": Color(0.48, 0.68, 0.56), "skin": Color(0.74, 0.56, 0.43), "hat": "hood_white",  "prop": "none"},
	"patient":      {"coat": Color(0.54, 0.48, 0.40), "trim": Color(0.76, 0.72, 0.60), "skin": Color(0.78, 0.60, 0.47), "hat": "band",        "prop": "none"},
	"guild_syndic": {"coat": Color(0.56, 0.20, 0.18), "trim": Color(0.94, 0.76, 0.28), "skin": Color(0.75, 0.56, 0.42), "hat": "turban_gold", "prop": "none"},
	"noble_guest":  {"coat": Color(0.24, 0.46, 0.54), "trim": Color(0.90, 0.72, 0.32), "skin": Color(0.78, 0.60, 0.46), "hat": "turban",      "prop": "none"},
	"vizier":       {"coat": Color(0.14, 0.26, 0.46), "trim": Color(0.96, 0.78, 0.28), "skin": Color(0.74, 0.54, 0.40), "hat": "turban_tall", "prop": "staff"},
	"courtier":     {"coat": Color(0.76, 0.24, 0.34), "trim": Color(0.94, 0.76, 0.32), "skin": Color(0.80, 0.62, 0.48), "hat": "veil",        "prop": "none"},
	"magnate":      {"coat": Color(0.48, 0.22, 0.38), "trim": Color(0.92, 0.74, 0.30), "skin": Color(0.75, 0.56, 0.42), "hat": "turban_gold", "prop": "none"},
	"chamberlain":  {"coat": Color(0.20, 0.42, 0.38), "trim": Color(0.90, 0.74, 0.30), "skin": Color(0.76, 0.58, 0.44), "hat": "turban",      "prop": "tablet"},
	"askari":       {"coat": Color(0.44, 0.16, 0.16), "trim": Color(0.84, 0.66, 0.26), "skin": Color(0.72, 0.52, 0.38), "hat": "helm",        "prop": "spear"},
	"veiled_envoy": {"coat": Color(0.16, 0.20, 0.34), "trim": Color(0.86, 0.68, 0.32), "skin": Color(0.78, 0.60, 0.46), "hat": "veil_dark",   "prop": "scroll"},
	"envoy_aide":   {"coat": Color(0.22, 0.26, 0.36), "trim": Color(0.78, 0.64, 0.32), "skin": Color(0.74, 0.56, 0.42), "hat": "turban",      "prop": "tablet"},
	"boatman":      {"coat": Color(0.32, 0.44, 0.50), "trim": Color(0.82, 0.68, 0.44), "skin": Color(0.70, 0.50, 0.36), "hat": "band",        "prop": "none"},
	"pilgrim":      {"coat": Color(0.64, 0.42, 0.22), "trim": Color(0.88, 0.76, 0.46), "skin": Color(0.72, 0.52, 0.38), "hat": "band",        "prop": "staff"},
	"scraper":      {"coat": Color(0.48, 0.42, 0.30), "trim": Color(0.86, 0.78, 0.28), "skin": Color(0.70, 0.50, 0.36), "hat": "band",        "prop": "none"},
	"tollman":      {"coat": Color(0.30, 0.34, 0.40), "trim": Color(0.86, 0.68, 0.28), "skin": Color(0.74, 0.55, 0.42), "hat": "cap",         "prop": "tablet"},
	"smuggler":     {"coat": Color(0.18, 0.20, 0.22), "trim": Color(0.66, 0.78, 0.26), "skin": Color(0.70, 0.52, 0.38), "hat": "hood_dark",   "prop": "none"},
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
	m.metallic_specular = 0.22 if metal < 0.1 else 0.58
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
	var rl := str(c.get("mb_role", "attendant"))
	var st: Dictionary = ROLE_STYLE.get(rl, ROLE_STYLE["attendant"])
	var h := float(sim.call("_h", int(c["i"]), 823))
	var base_coat: Color = st["coat"]
	var coat_col := Color(
		clampf(base_coat.r * (0.90 + 0.20 * h), 0.08, 0.94),
		clampf(base_coat.g * (0.90 + 0.20 * h), 0.08, 0.94),
		clampf(base_coat.b * (0.90 + 0.20 * h), 0.08, 0.94)
	)
	var m_coat := _mat(coat_col, 0.74)
	var m_trim := _mat(st["trim"] as Color, 0.48, 0.25 if rl in ["vizier", "bath_master", "guild_syndic", "courtier"] else 0.0)
	var m_skin := _mat(st["skin"] as Color, 0.66)
	var m_boot := _mat(Color(0.24, 0.18, 0.14), 0.76)
	var m_brass := _mat(Color(0.86, 0.68, 0.30), 0.30, 0.88)
	var m_linen := _mat(Color(0.92, 0.90, 0.85), 0.80)

	var root := Node3D.new()
	root.name = "Folk_" + str(c["id"])
	add_child(root)

	var body := Node3D.new()
	body.position.y = 0.86
	root.add_child(body)

	# Sculpted Xanadu kaftan torso, brocade collar shawl & braided sash
	var cm_torso := CylinderMesh.new()
	cm_torso.top_radius = 0.176; cm_torso.bottom_radius = 0.152; cm_torso.height = 0.52; cm_torso.radial_segments = 12
	_part(body, cm_torso, m_coat, Vector3(0, 0.26, 0))
	var cm_mantle := CylinderMesh.new()
	cm_mantle.top_radius = 0.118; cm_mantle.bottom_radius = 0.204; cm_mantle.height = 0.16; cm_mantle.radial_segments = 12
	_part(body, cm_mantle, m_trim, Vector3(0, 0.48, 0))
	var cm_sash := CylinderMesh.new()
	cm_sash.top_radius = 0.164; cm_sash.bottom_radius = 0.170; cm_sash.height = 0.10; cm_sash.radial_segments = 12
	_part(body, cm_sash, m_trim, Vector3(0, 0.03, 0))

	# Hinged flowing kaftan skirt (folds smoothly over lap when seated -> ZERO bench clipping!)
	var skirt_n := Node3D.new()
	skirt_n.position = Vector3(0, 0.02, 0)
	body.add_child(skirt_n)
	var cm_skirt := CylinderMesh.new()
	cm_skirt.top_radius = 0.158; cm_skirt.bottom_radius = 0.232; cm_skirt.height = 0.48; cm_skirt.radial_segments = 14
	_part(skirt_n, cm_skirt, m_coat, Vector3(0, -0.22, 0))
	var cm_hem := CylinderMesh.new()
	cm_hem.top_radius = 0.226; cm_hem.bottom_radius = 0.236; cm_hem.height = 0.05; cm_hem.radial_segments = 14
	_part(skirt_n, cm_hem, m_trim, Vector3(0, -0.45, 0))

	# Neck, sculpted oval head, hair & Xanadui headwear
	var cm_neck := CylinderMesh.new(); cm_neck.top_radius = 0.054; cm_neck.bottom_radius = 0.066; cm_neck.height = 0.11; cm_neck.radial_segments = 10
	_part(body, cm_neck, m_skin, Vector3(0, 0.58, 0))
	var sm_head := CapsuleMesh.new(); sm_head.radius = 0.104; sm_head.height = 0.235; sm_head.radial_segments = 12; sm_head.rings = 6
	_part(body, sm_head, m_skin, Vector3(0, 0.72, 0.01))
	var m_hair := _mat(Color(0.14, 0.11, 0.10), 0.86)
	var sm_hair := SphereMesh.new(); sm_hair.radius = 0.110; sm_hair.height = 0.18; sm_hair.radial_segments = 10; sm_hair.rings = 5
	_part(body, sm_hair, m_hair, Vector3(0, 0.76, -0.025))

	var hat := str(st["hat"])
	if hat in ["turban", "turban_gold", "turban_tall"]:
		var th := 0.22 if hat == "turban_tall" else 0.13
		var cm_t := CylinderMesh.new(); cm_t.top_radius = 0.142; cm_t.bottom_radius = 0.152; cm_t.height = th; cm_t.radial_segments = 14
		_part(body, cm_t, m_trim if hat != "turban" else m_linen, Vector3(0, 0.81 + th * 0.25, 0))
		if hat in ["turban_gold", "turban_tall"]:
			var sm_jewel := SphereMesh.new(); sm_jewel.radius = 0.036; sm_jewel.height = 0.072; sm_jewel.radial_segments = 8; sm_jewel.rings = 4
			_part(body, sm_jewel, m_brass, Vector3(0, 0.84, 0.145))
	elif hat in ["hood_white", "hood_dark", "veil", "veil_dark"]:
		var m_hd := m_linen if hat == "hood_white" else (m_coat if hat == "hood_dark" else m_trim)
		var sm_hd := SphereMesh.new(); sm_hd.radius = 0.136; sm_hd.height = 0.26; sm_hd.radial_segments = 12; sm_hd.rings = 6
		_part(body, sm_hd, m_hd, Vector3(0, 0.75, -0.02))
		if hat in ["veil", "veil_dark"]:
			var cm_vl := CylinderMesh.new(); cm_vl.top_radius = 0.116; cm_vl.bottom_radius = 0.132; cm_vl.height = 0.15; cm_vl.radial_segments = 12
			_part(body, cm_vl, m_coat if hat == "veil_dark" else m_linen, Vector3(0, 0.66, 0.02))
	elif hat == "helm":
		var cm_h := CylinderMesh.new(); cm_h.top_radius = 0.100; cm_h.bottom_radius = 0.128; cm_h.height = 0.17; cm_h.radial_segments = 12
		_part(body, cm_h, m_brass, Vector3(0, 0.84, 0))
	elif hat == "cap" or hat == "band":
		var cm_c := CylinderMesh.new(); cm_c.top_radius = 0.116; cm_c.bottom_radius = 0.120; cm_c.height = 0.08 if hat == "cap" else 0.05; cm_c.radial_segments = 12
		_part(body, cm_c, m_trim, Vector3(0, 0.80, 0))

	# Articulated legs & slippers/boots
	var leg_l := Node3D.new(); leg_l.position = Vector3(-0.092, 0.80, 0); root.add_child(leg_l)
	var leg_r := Node3D.new(); leg_r.position = Vector3( 0.092, 0.80, 0); root.add_child(leg_r)
	var knee_l := Node3D.new(); knee_l.position = Vector3(0, -0.38, 0); leg_l.add_child(knee_l)
	var knee_r := Node3D.new(); knee_r.position = Vector3(0, -0.38, 0); leg_r.add_child(knee_r)
	var cm_th := CylinderMesh.new(); cm_th.top_radius = 0.066; cm_th.bottom_radius = 0.052; cm_th.height = 0.39; cm_th.radial_segments = 10
	var cm_sh := CylinderMesh.new(); cm_sh.top_radius = 0.052; cm_sh.bottom_radius = 0.042; cm_sh.height = 0.42; cm_sh.radial_segments = 10
	var sm_ft := CapsuleMesh.new(); sm_ft.radius = 0.044; sm_ft.height = 0.16; sm_ft.radial_segments = 8
	_part(leg_l, cm_th, m_coat, Vector3(0, -0.19, 0))
	_part(leg_r, cm_th, m_coat, Vector3(0, -0.19, 0))
	_part(knee_l, cm_sh, m_boot, Vector3(0, -0.21, 0))
	_part(knee_r, cm_sh, m_boot, Vector3(0, -0.21, 0))
	_part(knee_l, sm_ft, m_boot, Vector3(0, -0.39, 0.04), Vector3(PI * 0.5, 0, 0))
	_part(knee_r, sm_ft, m_boot, Vector3(0, -0.39, 0.04), Vector3(PI * 0.5, 0, 0))

	# Sculpted arms & role hand props (hidden automatically while sitting!)
	var arm_l := Node3D.new(); arm_l.position = Vector3(-0.194, 0.47, 0); body.add_child(arm_l)
	var arm_r := Node3D.new(); arm_r.position = Vector3( 0.194, 0.47, 0); body.add_child(arm_r)
	var sm_sh := SphereMesh.new(); sm_sh.radius = 0.058; sm_sh.height = 0.12; sm_sh.radial_segments = 8; sm_sh.rings = 4
	var cm_arm := CylinderMesh.new(); cm_arm.top_radius = 0.046; cm_arm.bottom_radius = 0.036; cm_arm.height = 0.49; cm_arm.radial_segments = 10
	var sm_hand := SphereMesh.new(); sm_hand.radius = 0.040; sm_hand.height = 0.085; sm_hand.radial_segments = 8; sm_hand.rings = 4
	_part(arm_l, sm_sh, m_trim, Vector3(0, 0.0, 0))
	_part(arm_r, sm_sh, m_trim, Vector3(0, 0.0, 0))
	_part(arm_l, cm_arm, m_coat, Vector3(0, -0.24, 0))
	_part(arm_r, cm_arm, m_coat, Vector3(0, -0.24, 0))
	_part(arm_l, sm_hand, m_skin, Vector3(0, -0.49, 0))
	_part(arm_r, sm_hand, m_skin, Vector3(0, -0.49, 0))

	var prop_n := Node3D.new(); arm_r.add_child(prop_n)
	var pr := str(st["prop"])
	if pr == "staff" or pr == "spear":
		var cm_st := CylinderMesh.new(); cm_st.top_radius = 0.020; cm_st.bottom_radius = 0.020; cm_st.height = 1.65; cm_st.radial_segments = 8
		_part(prop_n, cm_st, m_brass, Vector3(0, -0.10, 0.10))
	elif pr == "tray":
		var cm_tr := CylinderMesh.new(); cm_tr.top_radius = 0.22; cm_tr.bottom_radius = 0.20; cm_tr.height = 0.03; cm_tr.radial_segments = 12
		_part(prop_n, cm_tr, m_brass, Vector3(-0.04, -0.44, 0.16))
	elif pr == "towel":
		var bm_tw := BoxMesh.new(); bm_tw.size = Vector3(0.26, 0.14, 0.22)
		_part(prop_n, bm_tw, m_linen, Vector3(-0.04, -0.44, 0.14))
	elif pr == "tablet" or pr == "scroll":
		var bm_tb := BoxMesh.new(); bm_tb.size = Vector3(0.18, 0.24, 0.03)
		_part(prop_n, bm_tb, m_linen if pr == "scroll" else m_trim, Vector3(0, -0.46, 0.10), Vector3(-0.5, 0, 0))
	elif pr == "wrench":
		var cm_wr := CylinderMesh.new(); cm_wr.top_radius = 0.022; cm_wr.bottom_radius = 0.022; cm_wr.height = 0.56; cm_wr.radial_segments = 8
		_part(prop_n, cm_wr, m_brass, Vector3(0, -0.48, 0.12), Vector3(0.7, 0, 0))

	return {
		"root": root, "body": body, "skirt": skirt_n, "prop": prop_n,
		"leg_l": leg_l, "leg_r": leg_r, "knee_l": knee_l, "knee_r": knee_r,
		"arm_l": arm_l, "arm_r": arm_r, "phase": h * TAU,
	}


func draw(dt: float, viewer: Vector3, _vis_zones: Dictionary = {}) -> void:
	if sim == null:
		return
	_sim_t += dt
	var use_crowd := crowd != null and MbBodies.pieces_present()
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
		s["on"] = at.distance_to(viewer) < 120.0
		s["sit"] = lerpf(float(s["sit"]), 1.0 if sitting else 0.0, minf(1.0, dt * 8.0))
		var sit_k := float(s["sit"])

		var mpfb_bound := false
		if use_crowd and bool(s["on"]) and ci < npcs.size():
			var act_spec := MbBodies.build_crowd_actor(c, at, yaw, sitting, _sim_t)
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
			body.position.y = 0.86 + absf(sin(float(p["phase"]))) * 0.028
		else:
			p["phase"] = float(p["phase"]) + dt * 1.3
			var idle := sin(float(p["phase"])) * 0.04
			body.position.y = lerpf(0.86, 0.54, sit_k)
			body.position.z = lerpf(0.0, 0.04, sit_k)
			skirt_n.rotation.x = lerpf(0.0, -0.74, sit_k)
			skirt_n.scale.y = lerpf(1.0, 0.62, sit_k)
			skirt_n.scale.z = lerpf(1.0, 0.62, sit_k)
			leg_l.position.y = lerpf(0.80, 0.45, sit_k)
			leg_r.position.y = lerpf(0.80, 0.45, sit_k)
			leg_l.position.z = lerpf(0.0, 0.05, sit_k)
			leg_r.position.z = lerpf(0.0, 0.05, sit_k)
			leg_l.rotation.x = lerpf(0.0, -1.52, sit_k)
			leg_r.rotation.x = lerpf(0.0, -1.52, sit_k)
			knee_l.rotation.x = lerpf(0.0,  1.52, sit_k)
			knee_r.rotation.x = lerpf(0.0,  1.52, sit_k)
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
