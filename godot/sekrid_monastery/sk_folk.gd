extends Node3D
## SEKRIḌ CRIMSON MONASTERY CROWD RENDERER (2026-12-30).
## Bridges real MakeHuman MPFB2 KratorSimCrowd (automatically active whenever gitignored
## `godot/data/characters/pieces/` is present on disk) with sculpted articulated fallback figures:
##   - Order of the Flashing Eye (monk_crimson): blazing crimson robes, saffron eye-stole,
##     STRICTLY ZERO WEAPONS (hand-mirrors, knotted tally-cords, scrolls, butter-tea ewers only!)
##   - Order of the Beacon (saffron-gold), Order of the Violet Storm (indigo-violet),
##     Rare Devisers scholars (teal-and-brass instrument coats), Sekriḍ villagers, Cataract pilgrims,
##     and Askari garrison riders in crested helmets waiting OUTSIDE the unarmed precinct!

const SkBodies := preload("res://sekrid_monastery/sk_sim_bodies.gd")

var sim: Node3D = null
var host: Node3D = null
var crowd: Node = null
var _st := {}
var _puppets := {}
var _crowd_pool := {}
var _mats_cache := {}
var _layers := 1 << 19
var _sim_t := 0.0

## STRICT CANON: Every Crimson Order monk role has prop in ["mirror","scroll","cord","ewer","none"] — ZERO weapons!
const ROLE_STYLE := {
	"abbot":           {"coat": Color(0.72, 0.14, 0.14), "trim": Color(0.94, 0.76, 0.24), "skin": Color(0.72, 0.54, 0.40), "hat": "mitre",  "prop": "scroll"},
	"archivist":       {"coat": Color(0.68, 0.16, 0.14), "trim": Color(0.88, 0.66, 0.22), "skin": Color(0.74, 0.56, 0.42), "hat": "cap",    "prop": "scroll"},
	"heliographer":    {"coat": Color(0.74, 0.18, 0.16), "trim": Color(0.90, 0.78, 0.36), "skin": Color(0.70, 0.52, 0.39), "hat": "cap",    "prop": "mirror"},
	"mirror_polisher": {"coat": Color(0.66, 0.18, 0.16), "trim": Color(0.84, 0.68, 0.30), "skin": Color(0.72, 0.54, 0.40), "hat": "band",   "prop": "mirror"},
	"kora_monk":       {"coat": Color(0.72, 0.16, 0.14), "trim": Color(0.92, 0.66, 0.20), "skin": Color(0.71, 0.53, 0.40), "hat": "cap",    "prop": "none"},
	"scout_runner":    {"coat": Color(0.64, 0.16, 0.15), "trim": Color(0.22, 0.56, 0.62), "skin": Color(0.68, 0.50, 0.38), "hat": "band",   "prop": "cord"},
	"hospice_brother": {"coat": Color(0.66, 0.20, 0.18), "trim": Color(0.86, 0.64, 0.26), "skin": Color(0.72, 0.54, 0.41), "hat": "band",   "prop": "ewer"},
	"beacon_liaison":  {"coat": Color(0.86, 0.62, 0.14), "trim": Color(0.46, 0.18, 0.12), "skin": Color(0.74, 0.56, 0.42), "hat": "mitre",  "prop": "scroll"},
	"violet_courier":  {"coat": Color(0.32, 0.18, 0.52), "trim": Color(0.88, 0.72, 0.32), "skin": Color(0.73, 0.55, 0.41), "hat": "hood",   "prop": "cord"},
	"deviser_scholar": {"coat": Color(0.16, 0.46, 0.50), "trim": Color(0.92, 0.74, 0.28), "skin": Color(0.76, 0.58, 0.44), "hat": "turban", "prop": "caliper"},
	"villager":        {"coat": Color(0.56, 0.44, 0.30), "trim": Color(0.82, 0.52, 0.20), "skin": Color(0.69, 0.51, 0.38), "hat": "felt",   "prop": "basket"},
	"pilgrim":         {"coat": Color(0.34, 0.46, 0.54), "trim": Color(0.88, 0.68, 0.28), "skin": Color(0.73, 0.55, 0.42), "hat": "turban", "prop": "none"},
	"boatman":         {"coat": Color(0.22, 0.44, 0.48), "trim": Color(0.80, 0.68, 0.42), "skin": Color(0.68, 0.50, 0.37), "hat": "felt",   "prop": "ewer"},
	"askari_rider":    {"coat": Color(0.44, 0.22, 0.18), "trim": Color(0.88, 0.70, 0.28), "skin": Color(0.71, 0.53, 0.40), "hat": "crest",  "prop": "spear"},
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
	var rl := str(c.get("sk_role", "pilgrim"))
	var st: Dictionary = ROLE_STYLE.get(rl, ROLE_STYLE["pilgrim"])
	var h := float(sim.call("_h", int(c["i"]), 919))
	var base_coat: Color = st["coat"]
	var coat_col := Color(
		clampf(base_coat.r * (0.90 + 0.20 * h), 0.08, 0.94),
		clampf(base_coat.g * (0.90 + 0.20 * h), 0.08, 0.94),
		clampf(base_coat.b * (0.90 + 0.20 * h), 0.08, 0.94)
	)
	var m_coat := _mat(coat_col, 0.80)
	var m_trim := _mat(st["trim"] as Color, 0.56, 0.24 if rl in ["abbot", "askari_rider", "deviser_scholar"] else 0.0)
	var m_skin := _mat(st["skin"] as Color, 0.68)
	var m_boot := _mat(Color(0.24, 0.17, 0.13), 0.78)
	var m_brass := _mat(Color(0.86, 0.68, 0.28), 0.34, 0.82)
	var m_spec := _mat(Color(0.88, 0.92, 0.96), 0.18, 0.92)
	var m_reed := _mat(Color(0.72, 0.58, 0.36), 0.84)

	var root := Node3D.new()
	root.name = "Folk_" + str(c["id"])
	add_child(root)

	var body := Node3D.new()
	body.position.y = 0.86
	root.add_child(body)

	# Tapered Qiblai monastic kaftan torso, shoulder eye-stole, sash & hinged open-hem skirt
	var cm_torso := CylinderMesh.new()
	cm_torso.top_radius = 0.176; cm_torso.bottom_radius = 0.154; cm_torso.height = 0.52; cm_torso.radial_segments = 12
	_part(body, cm_torso, m_coat, Vector3(0, 0.26, 0))
	var cm_mantle := CylinderMesh.new()
	cm_mantle.top_radius = 0.118; cm_mantle.bottom_radius = 0.206; cm_mantle.height = 0.16; cm_mantle.radial_segments = 12
	_part(body, cm_mantle, m_trim, Vector3(0, 0.48, 0))
	var cm_sash := CylinderMesh.new()
	cm_sash.top_radius = 0.164; cm_sash.bottom_radius = 0.168; cm_sash.height = 0.10; cm_sash.radial_segments = 12
	_part(body, cm_sash, m_trim, Vector3(0, 0.03, 0))

	var skirt_n := Node3D.new()
	skirt_n.position = Vector3(0, 0.02, 0)
	body.add_child(skirt_n)
	var cm_skirt := CylinderMesh.new()
	cm_skirt.top_radius = 0.158; cm_skirt.bottom_radius = 0.224; cm_skirt.height = 0.48; cm_skirt.radial_segments = 14
	cm_skirt.cap_bottom = false
	_part(skirt_n, cm_skirt, m_coat, Vector3(0, -0.22, 0))
	var cm_hem := CylinderMesh.new()
	cm_hem.top_radius = 0.220; cm_hem.bottom_radius = 0.230; cm_hem.height = 0.05; cm_hem.radial_segments = 14
	cm_hem.cap_bottom = false; cm_hem.cap_top = false
	_part(skirt_n, cm_hem, m_trim, Vector3(0, -0.45, 0))

	# Neck, sculpted oval head, hair & Qiblai headwear
	var cm_neck := CylinderMesh.new(); cm_neck.top_radius = 0.055; cm_neck.bottom_radius = 0.068; cm_neck.height = 0.11; cm_neck.radial_segments = 10
	_part(body, cm_neck, m_skin, Vector3(0, 0.58, 0))
	var sm_head := CapsuleMesh.new(); sm_head.radius = 0.104; sm_head.height = 0.24; sm_head.radial_segments = 12; sm_head.rings = 6
	_part(body, sm_head, m_skin, Vector3(0, 0.72, 0.01))
	var m_hair := _mat(Color(0.14, 0.11, 0.10), 0.86)
	var sm_hair := SphereMesh.new(); sm_hair.radius = 0.110; sm_hair.height = 0.18; sm_hair.radial_segments = 10; sm_hair.rings = 5
	_part(body, sm_hair, m_hair, Vector3(0, 0.76, -0.025))
	var hat := str(st["hat"])
	if hat == "mitre":
		var cm_m := CylinderMesh.new(); cm_m.top_radius = 0.085; cm_m.bottom_radius = 0.125; cm_m.height = 0.22; cm_m.radial_segments = 12
		_part(body, cm_m, m_coat, Vector3(0, 0.88, 0))
		var cm_b := CylinderMesh.new(); cm_b.top_radius = 0.134; cm_b.bottom_radius = 0.134; cm_b.height = 0.05; cm_b.radial_segments = 12
		_part(body, cm_b, m_trim, Vector3(0, 0.79, 0))
	elif hat == "turban":
		var cm_t := CylinderMesh.new(); cm_t.top_radius = 0.142; cm_t.bottom_radius = 0.150; cm_t.height = 0.12; cm_t.radial_segments = 12
		_part(body, cm_t, m_trim, Vector3(0, 0.82, 0))
	elif hat == "hood":
		var sm_hd := SphereMesh.new(); sm_hd.radius = 0.135; sm_hd.height = 0.26; sm_hd.radial_segments = 12; sm_hd.rings = 6
		_part(body, sm_hd, m_coat, Vector3(0, 0.75, -0.02))
	elif hat == "crest":
		var cm_h := CylinderMesh.new(); cm_h.top_radius = 0.116; cm_h.bottom_radius = 0.130; cm_h.height = 0.14; cm_h.radial_segments = 12
		_part(body, cm_h, m_brass, Vector3(0, 0.84, 0))
		var bm_cr := BoxMesh.new(); bm_cr.size = Vector3(0.045, 0.12, 0.24)
		_part(body, bm_cr, m_coat, Vector3(0, 0.92, 0))
	elif hat == "felt" or hat == "cap":
		var cm_c := CylinderMesh.new(); cm_c.top_radius = 0.118; cm_c.bottom_radius = 0.134; cm_c.height = 0.11; cm_c.radial_segments = 12
		_part(body, cm_c, m_coat if hat == "cap" else m_boot, Vector3(0, 0.82, 0))
		if hat == "felt":
			var cm_br := CylinderMesh.new(); cm_br.top_radius = 0.22; cm_br.bottom_radius = 0.23; cm_br.height = 0.025; cm_br.radial_segments = 14
			_part(body, cm_br, m_boot, Vector3(0, 0.78, 0))
	elif hat == "band":
		var cm_bd2 := CylinderMesh.new(); cm_bd2.top_radius = 0.118; cm_bd2.bottom_radius = 0.118; cm_bd2.height = 0.055; cm_bd2.radial_segments = 12
		_part(body, cm_bd2, m_trim, Vector3(0, 0.79, 0))

	# Articulated legs, knees & sandals/boots (barefoot scouts show skin ankles!)
	var leg_l := Node3D.new(); leg_l.position = Vector3(-0.095, 0.80, 0); root.add_child(leg_l)
	var leg_r := Node3D.new(); leg_r.position = Vector3( 0.095, 0.80, 0); root.add_child(leg_r)
	var knee_l := Node3D.new(); knee_l.position = Vector3(0, -0.38, 0); leg_l.add_child(knee_l)
	var knee_r := Node3D.new(); knee_r.position = Vector3(0, -0.38, 0); leg_r.add_child(knee_r)
	var cm_th := CylinderMesh.new(); cm_th.top_radius = 0.068; cm_th.bottom_radius = 0.054; cm_th.height = 0.39; cm_th.radial_segments = 10
	var cm_sh := CylinderMesh.new(); cm_sh.top_radius = 0.054; cm_sh.bottom_radius = 0.044; cm_sh.height = 0.42; cm_sh.radial_segments = 10
	var sm_ft := CapsuleMesh.new(); sm_ft.radius = 0.046; sm_ft.height = 0.16; sm_ft.radial_segments = 8
	var foot_m := m_skin if rl == "scout_runner" else m_boot
	_part(leg_l, cm_th, m_coat, Vector3(0, -0.19, 0))
	_part(leg_r, cm_th, m_coat, Vector3(0, -0.19, 0))
	_part(knee_l, cm_sh, foot_m, Vector3(0, -0.21, 0))
	_part(knee_r, cm_sh, foot_m, Vector3(0, -0.21, 0))
	_part(knee_l, sm_ft, foot_m, Vector3(0, -0.39, 0.04), Vector3(PI * 0.5, 0, 0))
	_part(knee_r, sm_ft, foot_m, Vector3(0, -0.39, 0.04), Vector3(PI * 0.5, 0, 0))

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

	# Role hand props (hidden automatically while seated!)
	var prop_n := Node3D.new(); arm_r.add_child(prop_n)
	var pr := str(st["prop"])
	if pr == "spear" and rl == "askari_rider":
		var cm_st := CylinderMesh.new(); cm_st.top_radius = 0.016; cm_st.bottom_radius = 0.018; cm_st.height = 1.44; cm_st.radial_segments = 8
		_part(prop_n, cm_st, m_brass, Vector3(0.33, -0.34, 0.16), Vector3(0.05, 0.0, -0.14))
		var cm_tip := CylinderMesh.new(); cm_tip.top_radius = 0.004; cm_tip.bottom_radius = 0.036; cm_tip.height = 0.18; cm_tip.radial_segments = 8
		_part(prop_n, cm_tip, m_brass, Vector3(0.44, 0.38, 0.20), Vector3(0.05, 0.0, -0.14))
	elif pr == "mirror":
		# Compact Bronze-Framed Hand-Signaling Speculum Mirror with grip (unarmed Crimson tool!)
		var cm_rim := CylinderMesh.new(); cm_rim.top_radius = 0.088; cm_rim.bottom_radius = 0.088; cm_rim.height = 0.020; cm_rim.radial_segments = 14
		_part(prop_n, cm_rim, m_brass, Vector3(0.02, -0.45, 0.09), Vector3(1.15, 0.0, 0.12))
		var cm_mr := CylinderMesh.new(); cm_mr.top_radius = 0.072; cm_mr.bottom_radius = 0.072; cm_mr.height = 0.024; cm_mr.radial_segments = 14
		_part(prop_n, cm_mr, m_spec, Vector3(0.02, -0.45, 0.092), Vector3(1.15, 0.0, 0.12))
	elif pr == "scroll":
		var cm_sc2 := CylinderMesh.new(); cm_sc2.top_radius = 0.026; cm_sc2.bottom_radius = 0.026; cm_sc2.height = 0.30; cm_sc2.radial_segments = 8
		_part(prop_n, cm_sc2, _mat(Color(0.92, 0.86, 0.70), 0.75), Vector3(0.09, -0.46, 0.14), Vector3(0.28, 0, -0.22))
	elif pr == "cord":
		var cm_cd := CylinderMesh.new(); cm_cd.top_radius = 0.018; cm_cd.bottom_radius = 0.018; cm_cd.height = 0.36; cm_cd.radial_segments = 8
		_part(prop_n, cm_cd, m_trim, Vector3(0.06, -0.52, 0.12))
	elif pr == "caliper":
		var bm_cl := BoxMesh.new(); bm_cl.size = Vector3(0.04, 0.28, 0.16)
		_part(prop_n, bm_cl, m_brass, Vector3(0, -0.48, 0.10), Vector3(-0.4, 0, 0))
	elif pr == "ewer":
		var cm_ew := CylinderMesh.new(); cm_ew.top_radius = 0.055; cm_ew.bottom_radius = 0.085; cm_ew.height = 0.26; cm_ew.radial_segments = 10
		_part(prop_n, cm_ew, m_brass, Vector3(0, -0.50, 0.12))
	elif pr == "basket":
		var cm_bk := CylinderMesh.new(); cm_bk.top_radius = 0.16; cm_bk.bottom_radius = 0.12; cm_bk.height = 0.22; cm_bk.radial_segments = 10
		_part(prop_n, cm_bk, m_reed, Vector3(0, -0.48, 0.16))

	return {
		"root": root, "body": body, "skirt": skirt_n, "prop": prop_n,
		"leg_l": leg_l, "leg_r": leg_r, "knee_l": knee_l, "knee_r": knee_r,
		"arm_l": arm_l, "arm_r": arm_r, "phase": h * TAU,
	}


func draw(dt: float, viewer: Vector3, _vis_zones: Dictionary = {}) -> void:
	if sim == null:
		return
	_sim_t += dt
	var use_crowd := crowd != null and SkBodies.pieces_present()
	var npcs: Array = (crowd.get("npcs") as Array) if use_crowd else []
	var bound_slots := {}
	var cits: Array = sim.get("citizens")
	var kora_on := float(sim.get("hour")) >= 6.0 and float(sim.get("hour")) < 17.5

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
			var act_spec := SkBodies.build_crowd_actor(c, at, yaw, sitting, _sim_t, kora_on)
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
			body.rotation.y = 0.0
			skirt_n.rotation.x = 0.0
			skirt_n.scale = Vector3.ONE
			leg_l.position.y = 0.80; leg_r.position.y = 0.80
			leg_l.position.z = 0.0;  leg_r.position.z = 0.0
			leg_l.rotation.x = sw;   leg_r.rotation.x = -sw
			knee_l.rotation.x = maxf(0.0, -sw * 0.65)
			knee_r.rotation.x = maxf(0.0,  sw * 0.65)
			arm_l.rotation.x = -sw * 0.68
			arm_r.rotation.x =  sw * 0.68
			arm_l.rotation.z = 0.0;  arm_r.rotation.z = 0.0
			body.position.y = 0.86 + absf(sin(float(p["phase"]))) * 0.030
		else:
			p["phase"] = float(p["phase"]) + dt * 1.3
			var ph := float(p["phase"])
			var idle := sin(ph) * 0.06
			var stance_k := cos(ph * 0.65)
			# Seated on low Dukhang/Tea vigil cushion vs legged Refectory bench (0.46 m seat plank -> ZERO clipping!)
			var seat_s := str(c.get("seat_id", ""))
			var is_floor_cushion := seat_s.begins_with("vigil_") or seat_s.begins_with("tea_")
			var is_ref_dining := seat_s.begins_with("ref_")
			var sit_body_y := 0.44 if is_floor_cushion else 0.72
			var sit_leg_y  := 0.38 if is_floor_cushion else 0.50
			body.position.y = lerpf(0.86, sit_body_y, sit_k)
			body.position.z = lerpf(0.0, 0.04, sit_k)
			body.rotation.y = lerpf(stance_k * 0.14, 0.0, sit_k)
			skirt_n.rotation.x = lerpf(0.0, -0.42, sit_k)
			skirt_n.scale = Vector3(1.0, lerpf(1.0, 0.38, sit_k), lerpf(1.0, 1.08, sit_k))
			leg_l.position.y = lerpf(0.80, sit_leg_y, sit_k)
			leg_r.position.y = lerpf(0.80, sit_leg_y, sit_k)
			leg_l.position.z = lerpf(0.0, 0.04, sit_k)
			leg_r.position.z = lerpf(0.0, 0.04, sit_k)
			leg_l.rotation.x = lerpf(0.0, -1.50, sit_k)
			leg_r.rotation.x = lerpf(0.0, -1.50, sit_k)
			knee_l.rotation.x = lerpf(0.0,  1.50, sit_k)
			knee_r.rotation.x = lerpf(0.0,  1.50, sit_k)
			var sit_arm_l := -0.92 if is_ref_dining else -0.58
			var sit_arm_r := -1.04 if is_ref_dining else -0.58
			var stand_arm_l := idle - (0.24 if (ci % 3 == 0) else 0.08)
			var stand_arm_r := -idle - (0.34 if (ci % 2 == 0) else 0.12)
			arm_l.rotation.x = lerpf(stand_arm_l, sit_arm_l, sit_k)
			arm_r.rotation.x = lerpf(stand_arm_r, sit_arm_r, sit_k)
			arm_l.rotation.z = lerpf(0.06, 0.14 if is_ref_dining else 0.18, sit_k)
			arm_r.rotation.z = lerpf(-0.06, -0.14 if is_ref_dining else -0.18, sit_k)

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
