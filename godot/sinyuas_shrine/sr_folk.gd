extends Node3D
## SINYUAS-RILZ MOVING REED SHRINE CROWD RENDERER (2026-12-30).
## Bridges real MakeHuman MPFB2 KratorSimCrowd (automatically active whenever gitignored
## `godot/data/characters/pieces/` is present on disk) with sculpted articulated Xanadu
## marsh-lakeside fallback figures (ochre-indigo Keeper stoles, woven reed sun-hats,
## hooded Azure Dream fishermonk robes, crimson-gold Pleasure-Dome brocades, lotus baskets,
## poling oars, glowing wax lanterns & hinged lap-draped seated skirts).

const SrBodies := preload("res://sinyuas_shrine/sr_sim_bodies.gd")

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
	"head_keeper":     {"coat": Color(0.84, 0.58, 0.16), "trim": Color(0.16, 0.34, 0.72), "skin": Color(0.76, 0.58, 0.44), "hat": "mitre",   "prop": "lantern"},
	"pole_warden":     {"coat": Color(0.24, 0.44, 0.50), "trim": Color(0.86, 0.68, 0.28), "skin": Color(0.73, 0.55, 0.41), "hat": "reedhat", "prop": "pole"},
	"reed_novice":     {"coat": Color(0.76, 0.56, 0.24), "trim": Color(0.20, 0.36, 0.68), "skin": Color(0.75, 0.57, 0.44), "hat": "band",    "prop": "censer"},
	"lantern_boatman": {"coat": Color(0.22, 0.38, 0.46), "trim": Color(0.92, 0.72, 0.28), "skin": Color(0.72, 0.54, 0.40), "hat": "reedhat", "prop": "lantern"},
	"azure_monk":      {"coat": Color(0.14, 0.26, 0.58), "trim": Color(0.32, 0.68, 0.94), "skin": Color(0.75, 0.57, 0.43), "hat": "hood",    "prop": "indigo_lamp"},
	"palace_steward":  {"coat": Color(0.68, 0.16, 0.20), "trim": Color(0.94, 0.76, 0.28), "skin": Color(0.79, 0.62, 0.48), "hat": "turban",  "prop": "ledger"},
	"palace_clerk":    {"coat": Color(0.54, 0.20, 0.26), "trim": Color(0.88, 0.72, 0.32), "skin": Color(0.78, 0.60, 0.46), "hat": "cap",     "prop": "ledger"},
	"palace_guard":    {"coat": Color(0.46, 0.18, 0.16), "trim": Color(0.88, 0.70, 0.28), "skin": Color(0.74, 0.56, 0.42), "hat": "crest",   "prop": "spear"},
	"mat_weaver":      {"coat": Color(0.62, 0.48, 0.28), "trim": Color(0.22, 0.38, 0.70), "skin": Color(0.74, 0.56, 0.42), "hat": "reedhat", "prop": "shuttle"},
	"lotus_grower":    {"coat": Color(0.32, 0.52, 0.42), "trim": Color(0.28, 0.52, 0.92), "skin": Color(0.73, 0.55, 0.41), "hat": "reedhat", "prop": "basket"},
	"lake_fisher":     {"coat": Color(0.26, 0.42, 0.44), "trim": Color(0.78, 0.64, 0.38), "skin": Color(0.72, 0.54, 0.40), "hat": "reedhat", "prop": "pole"},
	"grammarian_obs":  {"coat": Color(0.80, 0.48, 0.14), "trim": Color(0.22, 0.54, 0.68), "skin": Color(0.76, 0.58, 0.44), "hat": "mitre",   "prop": "ledger"},
	"west_trader":     {"coat": Color(0.34, 0.44, 0.54), "trim": Color(0.88, 0.70, 0.30), "skin": Color(0.77, 0.59, 0.45), "hat": "turban",  "prop": "none"},
}


func setup(p_sim: Node3D, p_host: Node3D, p_crowd: Node = null) -> void:
	sim = p_sim
	host = p_host
	crowd = p_crowd
	for c: Dictionary in (sim.get("citizens") as Array):
		var id := str(c["id"])
		_puppets[id] = _build_puppet(c)
		_st[id] = {"at": c["pos"], "yaw": float(c["yaw"]), "on": true, "sit": 0.0}


func figure_root(id: String) -> Node3D:
	if _crowd_pool.has(id) and is_instance_valid(_crowd_pool[id]):
		return _crowd_pool[id] as Node3D
	return (_puppets.get(id, {}) as Dictionary).get("root", null) as Node3D


func _mat(col: Color, rough := 0.78, metal := 0.0, emit := Color.BLACK, emit_e := 0.0) -> StandardMaterial3D:
	var key := "%d_%d_%d_%d_%d_%d" % [int(col.r * 255), int(col.g * 255), int(col.b * 255), int(rough * 100), int(metal * 100), int(emit_e * 10)]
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


func _part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot := Vector3.ZERO, cast := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.layers = _layers
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _build_puppet(c: Dictionary) -> Dictionary:
	var rl := str(c.get("sr_role", "mat_weaver"))
	var st: Dictionary = ROLE_STYLE.get(rl, ROLE_STYLE["mat_weaver"])
	var h := float(sim.call("_h", int(c["i"]), 911))
	var base_coat: Color = st["coat"]
	var coat_col := Color(
		clampf(base_coat.r * (0.88 + 0.24 * h), 0.08, 0.94),
		clampf(base_coat.g * (0.88 + 0.24 * h), 0.08, 0.94),
		clampf(base_coat.b * (0.88 + 0.24 * h), 0.08, 0.94)
	)
	var m_coat := _mat(coat_col, 0.80)
	var m_trim := _mat(st["trim"] as Color, 0.56, 0.22 if rl in ["palace_steward", "palace_guard", "head_keeper"] else 0.0)
	var m_skin := _mat(st["skin"] as Color, 0.68)
	var m_boot := _mat(Color(0.22, 0.16, 0.12), 0.78)
	var m_wood := _mat(Color(0.42, 0.24, 0.14), 0.66)
	var m_reed := _mat(Color(0.84, 0.70, 0.38), 0.84)
	var m_brass := _mat(Color(0.88, 0.70, 0.28), 0.34, 0.82)
	var m_lotus := _mat(Color(0.24, 0.56, 1.0), 0.48, 0.0, Color(0.20, 0.50, 0.96), 0.85)
	var m_lan_w := _mat(Color(1.0, 0.76, 0.30), 0.25, 0.0, Color(1.0, 0.66, 0.20), 3.0)
	var m_lan_i := _mat(Color(0.32, 0.66, 1.0), 0.25, 0.0, Color(0.24, 0.58, 1.0), 2.8)

	var root := Node3D.new()
	root.name = "Folk_" + str(c["id"])
	add_child(root)

	var body := Node3D.new()
	body.position.y = 0.86
	root.add_child(body)

	# Tapered lakeside kaftan torso, shoulder stole, waist sash & open-hem skirt
	var cm_torso := CylinderMesh.new(); cm_torso.top_radius = 0.175; cm_torso.bottom_radius = 0.152; cm_torso.height = 0.52; cm_torso.radial_segments = 12
	_part(body, cm_torso, m_coat, Vector3(0, 0.26, 0))
	var cm_mantle := CylinderMesh.new(); cm_mantle.top_radius = 0.118; cm_mantle.bottom_radius = 0.202; cm_mantle.height = 0.16; cm_mantle.radial_segments = 12
	_part(body, cm_mantle, m_trim, Vector3(0, 0.48, 0))
	var cm_sash := CylinderMesh.new(); cm_sash.top_radius = 0.164; cm_sash.bottom_radius = 0.168; cm_sash.height = 0.10; cm_sash.radial_segments = 12
	_part(body, cm_sash, m_trim, Vector3(0, 0.03, 0))

	var skirt_n := Node3D.new()
	skirt_n.position = Vector3(0, 0.02, 0)
	body.add_child(skirt_n)
	var cm_skirt := CylinderMesh.new(); cm_skirt.top_radius = 0.158; cm_skirt.bottom_radius = 0.222; cm_skirt.height = 0.48; cm_skirt.radial_segments = 14; cm_skirt.cap_bottom = false
	_part(skirt_n, cm_skirt, m_coat, Vector3(0, -0.22, 0))
	var cm_hem := CylinderMesh.new(); cm_hem.top_radius = 0.218; cm_hem.bottom_radius = 0.228; cm_hem.height = 0.05; cm_hem.radial_segments = 14; cm_hem.cap_bottom = false; cm_hem.cap_top = false
	_part(skirt_n, cm_hem, m_trim, Vector3(0, -0.45, 0))

	# Neck, sculpted oval head, hair & lakeside headwear (incl. wide conical woven reed sun-hats!)
	var cm_neck := CylinderMesh.new(); cm_neck.top_radius = 0.055; cm_neck.bottom_radius = 0.068; cm_neck.height = 0.11; cm_neck.radial_segments = 10
	_part(body, cm_neck, m_skin, Vector3(0, 0.58, 0))
	var sm_head := CapsuleMesh.new(); sm_head.radius = 0.104; sm_head.height = 0.24; sm_head.radial_segments = 12; sm_head.rings = 6
	_part(body, sm_head, m_skin, Vector3(0, 0.72, 0.01))
	var sm_hair := SphereMesh.new(); sm_hair.radius = 0.110; sm_hair.height = 0.18; sm_hair.radial_segments = 10; sm_hair.rings = 5
	_part(body, sm_hair, _mat(Color(0.14, 0.11, 0.10), 0.86), Vector3(0, 0.76, -0.025))

	var hat := str(st["hat"])
	if hat == "reedhat":
		# Iconic Sinyuas-Rilz conical woven totora sun-hat!
		var cone := CylinderMesh.new(); cone.top_radius = 0.03; cone.bottom_radius = 0.28; cone.height = 0.14; cone.radial_segments = 14
		_part(body, cone, m_reed, Vector3(0, 0.85, 0))
	elif hat == "mitre":
		var cm_m := CylinderMesh.new(); cm_m.top_radius = 0.085; cm_m.bottom_radius = 0.125; cm_m.height = 0.22; cm_m.radial_segments = 12
		_part(body, cm_m, m_coat, Vector3(0, 0.88, 0))
		var cm_b := CylinderMesh.new(); cm_b.top_radius = 0.134; cm_b.bottom_radius = 0.134; cm_b.height = 0.05; cm_b.radial_segments = 12
		_part(body, cm_b, m_trim, Vector3(0, 0.79, 0))
	elif hat == "hood":
		var sm_hd := SphereMesh.new(); sm_hd.radius = 0.138; sm_hd.height = 0.27; sm_hd.radial_segments = 12; sm_hd.rings = 6
		_part(body, sm_hd, m_coat, Vector3(0, 0.75, -0.02))
	elif hat == "turban":
		var cm_t := CylinderMesh.new(); cm_t.top_radius = 0.142; cm_t.bottom_radius = 0.150; cm_t.height = 0.12; cm_t.radial_segments = 12
		_part(body, cm_t, m_trim, Vector3(0, 0.82, 0))
	elif hat == "crest":
		var cm_h := CylinderMesh.new(); cm_h.top_radius = 0.116; cm_h.bottom_radius = 0.130; cm_h.height = 0.14; cm_h.radial_segments = 12
		_part(body, cm_h, m_brass, Vector3(0, 0.84, 0))
		var bm_cr := BoxMesh.new(); bm_cr.size = Vector3(0.045, 0.12, 0.24)
		_part(body, bm_cr, m_coat, Vector3(0, 0.92, 0))
	else:
		var cm_bd := CylinderMesh.new(); cm_bd.top_radius = 0.118; cm_bd.bottom_radius = 0.118; cm_bd.height = 0.06; cm_bd.radial_segments = 12
		_part(body, cm_bd, m_trim, Vector3(0, 0.80, 0))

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

	# Articulated arms, hands & diverse role-authentic handheld craft props (auto-hidden when seated!)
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

	var prop_n := Node3D.new()
	prop_n.name = "DayProp"
	var prop := str(st["prop"])
	if prop == "lantern" or prop == "indigo_lamp":
		arm_r.add_child(prop_n)
		var lm := CylinderMesh.new(); lm.top_radius = 0.056; lm.bottom_radius = 0.048; lm.height = 0.16; lm.radial_segments = 10
		var m_soft_lan := _mat(Color(0.96, 0.72, 0.28), 0.32, 0.0, Color(0.94, 0.62, 0.18), 1.6)
		_part(prop_n, lm, m_lan_i if prop == "indigo_lamp" else m_soft_lan, Vector3(0.0, -0.60, 0.10), Vector3.ZERO, false)
		var lcap := CylinderMesh.new(); lcap.top_radius = 0.025; lcap.bottom_radius = 0.082; lcap.height = 0.05; lcap.radial_segments = 10
		_part(prop_n, lcap, m_brass, Vector3(0.0, -0.50, 0.10))
		var lbot := CylinderMesh.new(); lbot.top_radius = 0.062; lbot.bottom_radius = 0.045; lbot.height = 0.035; lbot.radial_segments = 10
		_part(prop_n, lbot, m_brass, Vector3(0.0, -0.69, 0.10))
	elif prop == "pole" or prop == "spear":
		arm_r.add_child(prop_n)
		var pl := CylinderMesh.new(); pl.top_radius = 0.022; pl.bottom_radius = 0.024; pl.height = 2.05; pl.radial_segments = 8
		_part(prop_n, pl, m_reed if prop == "pole" else m_brass, Vector3(0.04, -0.08, 0.10))
	elif prop == "shuttle":
		arm_l.add_child(prop_n)
		# Carved dark-mahogany wooden weaver's shuttle + dyed indigo yarn skein!
		var sh := CylinderMesh.new(); sh.top_radius = 0.018; sh.bottom_radius = 0.028; sh.height = 0.34; sh.radial_segments = 8
		_part(prop_n, sh, m_wood, Vector3(-0.02, -0.50, 0.08), Vector3(PI * 0.48, 0.0, 0.20))
		var sk := SphereMesh.new(); sk.radius = 0.075; sk.height = 0.14
		_part(prop_n, sk, m_trim, Vector3(-0.04, -0.44, 0.06))
	elif prop == "censer":
		arm_r.add_child(prop_n)
		# Burnished brass incense censer with warm beeswax ember glow!
		var cn := CylinderMesh.new(); cn.top_radius = 0.055; cn.bottom_radius = 0.042; cn.height = 0.14; cn.radial_segments = 10
		_part(prop_n, cn, m_brass, Vector3(0.0, -0.58, 0.09))
		var gl := SphereMesh.new(); gl.radius = 0.040; gl.height = 0.08
		_part(prop_n, gl, m_lan_w, Vector3(0.0, -0.50, 0.09), Vector3.ZERO, false)
	elif prop == "basket":
		arm_l.add_child(prop_n)
		var bk := CylinderMesh.new(); bk.top_radius = 0.16; bk.bottom_radius = 0.11; bk.height = 0.22; bk.radial_segments = 10
		_part(prop_n, bk, m_reed, Vector3(-0.04, -0.48, 0.10))
		var lt := SphereMesh.new(); lt.radius = 0.10; lt.height = 0.12
		_part(prop_n, lt, m_lotus, Vector3(-0.04, -0.36, 0.10), Vector3.ZERO, false)
	elif prop == "ledger":
		arm_l.add_child(prop_n)
		var bd := BoxMesh.new(); bd.size = Vector3(0.20, 0.26, 0.032)
		_part(prop_n, bd, m_wood, Vector3(-0.02, -0.44, 0.10), Vector3(-0.4, 0.2, 0.0))
		var pg := BoxMesh.new(); pg.size = Vector3(0.15, 0.20, 0.036)
		_part(prop_n, pg, _mat(Color(0.76, 0.66, 0.46), 0.86), Vector3(-0.02, -0.44, 0.105), Vector3(-0.4, 0.2, 0.0))
		var cl := BoxMesh.new(); cl.size = Vector3(0.18, 0.03, 0.040)
		_part(prop_n, cl, _mat(Color(0.56, 0.14, 0.12), 0.65), Vector3(-0.02, -0.44, 0.106), Vector3(-0.4, 0.2, 0.0))
	else:
		arm_r.add_child(prop_n)

	# Warm handheld beeswax vigil lantern revealed during nocturnal Berth D vigil (Shot 17!)
	var vig_n := Node3D.new()
	vig_n.name = "VigilLantern"
	vig_n.visible = false
	arm_r.add_child(vig_n)
	var vlm := CylinderMesh.new(); vlm.top_radius = 0.068; vlm.bottom_radius = 0.056; vlm.height = 0.19; vlm.radial_segments = 10
	_part(vig_n, vlm, m_lan_w, Vector3(0.0, -0.60, 0.12), Vector3.ZERO, false)

	return {
		"root": root, "body": body, "skirt": skirt_n,
		"leg_l": leg_l, "leg_r": leg_r, "knee_l": knee_l, "knee_r": knee_r,
		"arm_l": arm_l, "arm_r": arm_r, "prop": prop_n, "vigil_lamp": vig_n,
		"phase": h * TAU, "role": rl,
	}


func draw(dt: float, _eye: Vector3, _zones := {}) -> void:
	if sim == null:
		return
	_sim_t += dt
	var vigil := bool(sim.get("vigil_lit"))
	var cits: Array = sim.get("citizens")
	var mpfb_on := crowd != null and is_instance_valid(crowd) and SrBodies.pieces_present()

	for c: Dictionary in cits:
		var id := str(c["id"])
		var cp: Dictionary = sim.call("citizen_pos", id)
		var at: Vector3 = cp["at"]
		var yaw: float = float(cp["yaw"])
		var moving: bool = bool(cp["moving"])
		var sit: bool = cp.has("seat")
		var s: Dictionary = _st.get(id, {"at": at, "yaw": yaw, "on": true, "sit": 0.0})
		s["at"] = at
		s["yaw"] = yaw
		s["on"] = true
		s["sit"] = 1.0 if sit else 0.0
		_st[id] = s

		var pup: Dictionary = _puppets.get(id, {})
		if mpfb_on and crowd.has_method("sync_external_actor"):
			var act := SrBodies.build_crowd_actor(c, at, yaw, sit, _sim_t, vigil)
			var fig: Node3D = crowd.call("sync_external_actor", act) as Node3D
			if fig != null:
				_crowd_pool[id] = fig
				if not pup.is_empty():
					(pup["root"] as Node3D).visible = false
				continue

		if pup.is_empty():
			continue
		var root: Node3D = pup["root"]
		root.visible = true
		root.position = at
		root.rotation.y = yaw
		var body: Node3D = pup["body"]
		var skirt: Node3D = pup["skirt"]
		var leg_l: Node3D = pup["leg_l"]; var leg_r: Node3D = pup["leg_r"]
		var knee_l: Node3D = pup["knee_l"]; var knee_r: Node3D = pup["knee_r"]
		var arm_l: Node3D = pup["arm_l"]; var arm_r: Node3D = pup["arm_r"]
		var prop_n: Node3D = pup["prop"]
		var vig_n: Node3D = pup["vigil_lamp"]
		var rl := str(pup["role"])
		var ph: float = float(pup["phase"])
		# Auto-hide carried props when seated (ZERO thigh/hearth prop clipping!); light vigil lanterns at dusk!
		var show_vig := vigil and not sit and rl in ["mat_weaver", "lotus_grower", "reed_novice", "west_trader"]
		prop_n.visible = (not sit) and (not show_vig)
		vig_n.visible = show_vig
		if sit:
			body.position.y = 0.56
			skirt.rotation.x = -0.78
			leg_l.position.y = 0.52; leg_r.position.y = 0.52
			leg_l.rotation.x = -1.36; leg_r.rotation.x = -1.36
			knee_l.rotation.x = 1.38; knee_r.rotation.x = 1.38
			arm_l.rotation.x = -0.46; arm_r.rotation.x = -0.48
		elif moving:
			var sw := sin(_sim_t * 5.2 + ph) * 0.42
			body.position.y = 0.86 + absf(sw) * 0.04
			skirt.rotation.x = 0.0
			leg_l.position.y = 0.80; leg_r.position.y = 0.80
			leg_l.rotation.x = sw; leg_r.rotation.x = -sw
			knee_l.rotation.x = maxf(0.0, -sw * 0.65); knee_r.rotation.x = maxf(0.0, sw * 0.65)
			arm_l.rotation.x = -sw * 0.65; arm_r.rotation.x = sw * 0.65
		else:
			var br := sin(_sim_t * 1.4 + ph) * 0.04
			body.position.y = 0.86
			skirt.rotation.x = 0.0
			leg_l.position.y = 0.80; leg_r.position.y = 0.80
			leg_l.rotation.x = 0.0; leg_r.rotation.x = 0.0
			knee_l.rotation.x = 0.0; knee_r.rotation.x = 0.0
			arm_l.rotation.x = -0.14 + br; arm_r.rotation.x = -0.18 - br


func facing(eye: Vector3, fwd: Vector3) -> Dictionary:
	var best := {}
	var best_d := 3.8
	for id: String in _st:
		var s: Dictionary = _st[id]
		if not bool(s.get("on", false)):
			continue
		var p: Vector3 = (s["at"] as Vector3) + Vector3(0.0, 1.35, 0.0)
		var dv := p - eye
		var d := dv.length()
		if d > best_d or d < 0.2:
			continue
		if dv.normalized().dot(fwd) > 0.78:
			best_d = d
			var c: Dictionary = sim.call("_cit", id)
			var desc: Array = sim.call("describe", c)
			best = {"id": id, "c": c, "says": str(desc[0]), "title": str(desc[0]), "body": str(desc[1])}
	return best
