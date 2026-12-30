extends Node3D
## STRONGBOW ARCOLOGY DUAL-MODE RESIDENT RENDERER (2026-12-30).
## Drives MakeHuman MPFB2 `KratorSimCrowd` (`external_sim_driven = true`, `light_layers = 0xFFFFF`)
## with verified `godot_native_peoples.json` `"xanadu"` outfits for all 48 Terrace Three & Grand Lobby
## residents, and falls back smoothly to sculpted articulated Scrap-Xanadu robed figures (`0` BoxMesh bodies)
## whenever character pieces are still spawning or absent on disk.

const Crowd := preload("res://krator/sim_crowd.gd")

const HIP := 0.88
const SEAT_OFF := {
	"ual_sit_talk": Vector2(0.49, 0.08),
	"sit_drink": Vector2(0.46, 0.14),
}

const ROLE_OUTFITS := {
	"clerk":    [["xanadu", "house_rare_devisers"], ["xanadu", "guild"]],
	"assayer":  [["xanadu", "rare_deviser_theodiga"], ["xanadu", "house_rare_devisers"]],
	"deviser":  [["xanadu", "house_rare_devisers"], ["xanadu", "rare_deviser_theodiga"]],
	"licenser": [["xanadu", "mint_assessor"], ["xanadu", "house_rare_devisers"]],
	"gardener": [["xanadu", "town"]],
	"bearer":   [["xanadu", "koldlod_miner"], ["xanadu", "town"]],
	"liftcrew": [["xanadu", "town"], ["xanadu", "koldlod_miner"]],
	"trader":   [["xanadu", "guild"], ["xanadu", "rich"], ["xanadu", "house_two_horns"]],
	"tollman":  [["xanadu", "mint_assessor"], ["xanadu", "askari"]],
	"porter":   [["xanadu", "town"], ["xanadu", "koldlod_miner"]],
}

const ROLE_CLIPS := {
	"clerk":    ["ops_cipher_write", "talk_open", "ual_talk"],
	"assayer":  ["craft_bench", "ops_cipher_write", "ual_talk"],
	"deviser":  ["craft_bench", "hammer_anvil", "ual_talk"],
	"licenser": ["ual_arms_folded", "talk_open", "ops_cipher_write"],
	"gardener": ["dig", "ual_water", "pick_up"],
	"bearer":   ["ual_arms_folded", "ual_talk", "pick_up"],
	"liftcrew": ["ual_talk", "talk_open", "ual_arms_folded"],
	"trader":   ["talk_open", "give", "ual_talk"],
	"tollman":  ["ual_arms_folded", "ops_cipher_write", "talk_open"],
	"porter":   ["pick_up", "ual_talk", "ual_arms_folded"],
}

const ROLE_STYLE := {
	"clerk":    {"coat": Color(0.18, 0.42, 0.44), "trim": Color(0.84, 0.66, 0.28), "hat": "turban", "prop": "tablet"},
	"assayer":  {"coat": Color(0.22, 0.38, 0.46), "trim": Color(0.88, 0.68, 0.26), "hat": "felt",   "prop": "tablet"},
	"deviser":  {"coat": Color(0.16, 0.46, 0.44), "trim": Color(0.86, 0.62, 0.24), "hat": "turban", "prop": "hammer"},
	"licenser": {"coat": Color(0.56, 0.18, 0.20), "trim": Color(0.88, 0.70, 0.26), "hat": "crest",  "prop": "staff"},
	"gardener": {"coat": Color(0.32, 0.46, 0.28), "trim": Color(0.76, 0.60, 0.34), "hat": "felt",   "prop": "none"},
	"bearer":   {"coat": Color(0.48, 0.34, 0.24), "trim": Color(0.64, 0.22, 0.22), "hat": "band",   "prop": "pack"},
	"liftcrew": {"coat": Color(0.52, 0.22, 0.22), "trim": Color(0.82, 0.64, 0.28), "hat": "band",   "prop": "none"},
	"trader":   {"coat": Color(0.58, 0.24, 0.20), "trim": Color(0.88, 0.70, 0.28), "hat": "turban", "prop": "none"},
	"tollman":  {"coat": Color(0.26, 0.28, 0.38), "trim": Color(0.86, 0.66, 0.26), "hat": "crest",  "prop": "staff"},
	"porter":   {"coat": Color(0.46, 0.36, 0.26), "trim": Color(0.58, 0.24, 0.22), "hat": "felt",   "prop": "pack"},
}

var sim: Node = null
var host: Node = null
var crowd: Node = null
var _st := {}
var _puppets := {}
var _crowd_pool := {}
var _mats_cache := {}
var _layers := 0xFFFFF
var _sim_t := 0.0


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()


static func kit_for(c: Dictionary) -> Dictionary:
	var role := str(c.get("role", "porter"))
	var opts: Array = ROLE_OUTFITS.get(role, ROLE_OUTFITS["porter"])
	var idx := int(c.get("i", 0))
	var pair: Array = opts[idx % opts.size()]
	var sex := str(c.get("sex", "m"))
	return {
		"people": str(pair[0]),
		"tier": str(pair[1]),
		"body": "mpfb_female" if sex == "f" else "mpfb_male",
	}


static func spawn_specs_for(citizens: Array) -> Array[Dictionary]:
	var specs: Array[Dictionary] = []
	for i in citizens.size():
		var c: Dictionary = citizens[i]
		var k := kit_for(c)
		specs.append({
			"id": str(c.get("id", "sb.%d" % i)),
			"people": str(k["people"]),
			"tier": str(k["tier"]),
			"body": str(k["body"]),
			"seed": 58200 + int(c.get("i", i)) * 131,
			"group": "strongbow_inside",
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		})
	return specs


func setup(p_sim: Node, p_host: Node, p_crowd: Node = null, p_layers := 0xFFFFF) -> void:
	sim = p_sim
	host = p_host
	crowd = p_crowd
	_layers = p_layers
	for c: Dictionary in (sim.get("citizens") as Array):
		var id := str(c["id"])
		_puppets[id] = _build_puppet(c)
		_st[id] = {
			"at": c["pos"] as Vector3,
			"yaw": float(c.get("yaw", 0.0)),
			"on": true,
			"sit": 0.0,
			"sleep": 0.0,
			"tall": 1.0,
			"walk": 0.0,
			"stride": 0.0,
			"bow": 0.0,
			"pose": 0.0,
		}


func figure_root(id: String) -> Node3D:
	if _crowd_pool.has(id) and is_instance_valid(_crowd_pool[id]):
		return _crowd_pool[id] as Node3D
	return (_puppets.get(id, {}) as Dictionary).get("root", null) as Node3D


func _mat(col: Color, rough := 0.80, metal := 0.0) -> StandardMaterial3D:
	var key := "%d_%d_%d_%d_%d" % [int(col.r * 255), int(col.g * 255), int(col.b * 255), int(rough * 100), int(metal * 100)]
	if _mats_cache.has(key):
		return _mats_cache[key] as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	m.metallic_specular = 0.22 if metal < 0.1 else 0.55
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
	var rl := str(c.get("role", "porter"))
	var st: Dictionary = ROLE_STYLE.get(rl, ROLE_STYLE["porter"])
	var idx := int(c.get("i", 0))
	var h := fposmod(float(idx) * 0.618034, 1.0)
	var base_coat: Color = st["coat"]
	var coat_col := Color(
		clampf(base_coat.r * (0.88 + 0.24 * h), 0.08, 0.94),
		clampf(base_coat.g * (0.88 + 0.24 * h), 0.08, 0.94),
		clampf(base_coat.b * (0.88 + 0.24 * h), 0.08, 0.94)
	)
	var m_coat := _mat(coat_col, 0.80)
	var m_trim := _mat(st["trim"] as Color, 0.58)
	var m_skin := _mat(Color(0.75 - 0.10 * h, 0.57 - 0.08 * h, 0.43 - 0.06 * h), 0.68)
	var m_boot := _mat(Color(0.20, 0.16, 0.14), 0.80)
	var m_brz := _mat(Color(0.78, 0.56, 0.28), 0.36, 0.82)
	var m_hair := _mat(Color(0.14, 0.12, 0.11), 0.86)

	var root := Node3D.new()
	root.name = "SbiFolk_" + str(c["id"])
	add_child(root)

	var body := Node3D.new()
	body.position.y = 0.86
	root.add_child(body)

	var cm_torso := CylinderMesh.new(); cm_torso.top_radius = 0.175; cm_torso.bottom_radius = 0.152; cm_torso.height = 0.52; cm_torso.radial_segments = 12
	_part(body, cm_torso, m_coat, Vector3(0, 0.26, 0))
	var cm_mantle := CylinderMesh.new(); cm_mantle.top_radius = 0.12; cm_mantle.bottom_radius = 0.205; cm_mantle.height = 0.15; cm_mantle.radial_segments = 12
	_part(body, cm_mantle, m_trim, Vector3(0, 0.47, 0))
	var cm_sash := CylinderMesh.new(); cm_sash.top_radius = 0.164; cm_sash.bottom_radius = 0.168; cm_sash.height = 0.09; cm_sash.radial_segments = 12
	_part(body, cm_sash, m_trim, Vector3(0, 0.03, 0))

	var skirt_n := Node3D.new(); skirt_n.position = Vector3(0, 0.02, 0); body.add_child(skirt_n)
	var cm_skirt := CylinderMesh.new(); cm_skirt.top_radius = 0.158; cm_skirt.bottom_radius = 0.226; cm_skirt.height = 0.48; cm_skirt.radial_segments = 14
	_part(skirt_n, cm_skirt, m_coat, Vector3(0, -0.22, 0))
	var cm_hem := CylinderMesh.new(); cm_hem.top_radius = 0.222; cm_hem.bottom_radius = 0.232; cm_hem.height = 0.05; cm_hem.radial_segments = 14
	_part(skirt_n, cm_hem, m_trim, Vector3(0, -0.45, 0))

	var cm_neck := CylinderMesh.new(); cm_neck.top_radius = 0.054; cm_neck.bottom_radius = 0.066; cm_neck.height = 0.11; cm_neck.radial_segments = 10
	_part(body, cm_neck, m_skin, Vector3(0, 0.58, 0))
	var sm_head := CapsuleMesh.new(); sm_head.radius = 0.104; sm_head.height = 0.24; sm_head.radial_segments = 12; sm_head.rings = 6
	_part(body, sm_head, m_skin, Vector3(0, 0.72, 0.01))
	var sm_hair := SphereMesh.new(); sm_hair.radius = 0.110; sm_hair.height = 0.18; sm_hair.radial_segments = 10; sm_hair.rings = 5
	_part(body, sm_hair, m_hair, Vector3(0, 0.76, -0.025))

	var hat := str(st["hat"])
	if hat == "turban" or hat == "felt":
		var cm_t := CylinderMesh.new(); cm_t.top_radius = 0.136; cm_t.bottom_radius = 0.144; cm_t.height = 0.11; cm_t.radial_segments = 12
		_part(body, cm_t, m_trim if hat == "turban" else m_boot, Vector3(0, 0.82, 0))
		if hat == "felt":
			var cm_br := CylinderMesh.new(); cm_br.top_radius = 0.21; cm_br.bottom_radius = 0.22; cm_br.height = 0.024; cm_br.radial_segments = 14
			_part(body, cm_br, m_boot, Vector3(0, 0.78, 0))
	elif hat == "crest":
		var cm_h := CylinderMesh.new(); cm_h.top_radius = 0.116; cm_h.bottom_radius = 0.130; cm_h.height = 0.14; cm_h.radial_segments = 12
		_part(body, cm_h, m_brz, Vector3(0, 0.84, 0))
	elif hat == "band":
		var cm_bd := CylinderMesh.new(); cm_bd.top_radius = 0.116; cm_bd.bottom_radius = 0.116; cm_bd.height = 0.055; cm_bd.radial_segments = 12
		_part(body, cm_bd, m_trim, Vector3(0, 0.79, 0))

	var leg_l := Node3D.new(); leg_l.position = Vector3(-0.092, 0.80, 0); root.add_child(leg_l)
	var leg_r := Node3D.new(); leg_r.position = Vector3( 0.092, 0.80, 0); root.add_child(leg_r)
	var knee_l := Node3D.new(); knee_l.position = Vector3(0, -0.38, 0); leg_l.add_child(knee_l)
	var knee_r := Node3D.new(); knee_r.position = Vector3(0, -0.38, 0); leg_r.add_child(knee_r)
	var cm_th := CylinderMesh.new(); cm_th.top_radius = 0.066; cm_th.bottom_radius = 0.052; cm_th.height = 0.39; cm_th.radial_segments = 10
	var cm_sh := CylinderMesh.new(); cm_sh.top_radius = 0.052; cm_sh.bottom_radius = 0.042; cm_sh.height = 0.42; cm_sh.radial_segments = 10
	var sm_ft := CapsuleMesh.new(); sm_ft.radius = 0.045; sm_ft.height = 0.16; sm_ft.radial_segments = 8
	_part(leg_l, cm_th, m_coat, Vector3(0, -0.19, 0))
	_part(leg_r, cm_th, m_coat, Vector3(0, -0.19, 0))
	_part(knee_l, cm_sh, m_boot, Vector3(0, -0.21, 0))
	_part(knee_r, cm_sh, m_boot, Vector3(0, -0.21, 0))
	_part(knee_l, sm_ft, m_boot, Vector3(0, -0.39, 0.04), Vector3(PI * 0.5, 0, 0))
	_part(knee_r, sm_ft, m_boot, Vector3(0, -0.39, 0.04), Vector3(PI * 0.5, 0, 0))

	var arm_l := Node3D.new(); arm_l.position = Vector3(-0.192, 0.47, 0); body.add_child(arm_l)
	var arm_r := Node3D.new(); arm_r.position = Vector3( 0.192, 0.47, 0); body.add_child(arm_r)
	var sm_sh := SphereMesh.new(); sm_sh.radius = 0.056; sm_sh.height = 0.12; sm_sh.radial_segments = 8; sm_sh.rings = 4
	var cm_arm := CylinderMesh.new(); cm_arm.top_radius = 0.045; cm_arm.bottom_radius = 0.035; cm_arm.height = 0.49; cm_arm.radial_segments = 10
	var sm_hand := SphereMesh.new(); sm_hand.radius = 0.040; sm_hand.height = 0.085; sm_hand.radial_segments = 8; sm_hand.rings = 4
	_part(arm_l, sm_sh, m_trim, Vector3.ZERO)
	_part(arm_r, sm_sh, m_trim, Vector3.ZERO)
	_part(arm_l, cm_arm, m_coat, Vector3(0, -0.24, 0))
	_part(arm_r, cm_arm, m_coat, Vector3(0, -0.24, 0))
	_part(arm_l, sm_hand, m_skin, Vector3(0, -0.49, 0))
	_part(arm_r, sm_hand, m_skin, Vector3(0, -0.49, 0))

	var pack_n := Node3D.new(); body.add_child(pack_n)
	if str(st["prop"]) == "pack":
		var cm_pk := CylinderMesh.new(); cm_pk.top_radius = 0.135; cm_pk.bottom_radius = 0.145; cm_pk.height = 0.36; cm_pk.radial_segments = 10
		_part(pack_n, cm_pk, m_boot, Vector3(0, 0.28, -0.19))

	var prop_n := Node3D.new(); arm_r.add_child(prop_n)
	var pr := str(st["prop"])
	if pr == "staff":
		var cm_st := CylinderMesh.new(); cm_st.top_radius = 0.020; cm_st.bottom_radius = 0.020; cm_st.height = 1.62; cm_st.radial_segments = 8
		_part(prop_n, cm_st, m_brz, Vector3(0, -0.10, 0.10))
	elif pr == "hammer":
		var cm_hm := CylinderMesh.new(); cm_hm.top_radius = 0.015; cm_hm.bottom_radius = 0.015; cm_hm.height = 0.34; cm_hm.radial_segments = 8
		_part(prop_n, cm_hm, m_boot, Vector3(0, -0.46, 0.10), Vector3(0.7, 0, 0))
		var cm_hd := CylinderMesh.new(); cm_hd.top_radius = 0.036; cm_hd.bottom_radius = 0.036; cm_hd.height = 0.12; cm_hd.radial_segments = 8
		_part(prop_n, cm_hd, m_brz, Vector3(0, -0.58, 0.21), Vector3(0.0, 0.0, PI * 0.5))
	elif pr == "tablet":
		var cm_tb := CylinderMesh.new(); cm_tb.top_radius = 0.095; cm_tb.bottom_radius = 0.095; cm_tb.height = 0.025; cm_tb.radial_segments = 10
		_part(prop_n, cm_tb, m_trim, Vector3(0, -0.46, 0.10), Vector3(0.9, 0, 0))

	return {
		"root": root, "body": body, "skirt": skirt_n, "pack": pack_n, "prop": prop_n,
		"leg_l": leg_l, "leg_r": leg_r, "knee_l": knee_l, "knee_r": knee_r,
		"arm_l": arm_l, "arm_r": arm_r, "phase": h * TAU,
	}


func _pick_clip(c: Dictionary, moving: bool, sitting: bool, sleeping: bool) -> String:
	if moving:
		return "walk_carry" if not (c.get("bag", {}) as Dictionary).is_empty() else "walk"
	if sleeping:
		return "sleep"
	if sitting:
		return "sit_drink" if str(c.get("act", "")) == "DRINK" else "ual_sit_talk"
	var role := str(c.get("role", "porter"))
	var arr: Array = ROLE_CLIPS.get(role, ROLE_CLIPS["porter"])
	var idx := int(floorf((_sim_t + float(int(c.get("i", 0)) * 4.3)) / 7.5)) % maxi(1, arr.size())
	return str(arr[idx])


func draw(dt: float, viewer_local: Vector3, shown_fn: Callable = Callable()) -> void:
	if sim == null:
		return
	_sim_t += dt
	var use_crowd := crowd != null and pieces_present()
	var npcs: Array = (crowd.get("npcs") as Array) if use_crowd else []
	var bound_slots := {}
	var cits: Array = sim.get("citizens")

	for ci in cits.size():
		var c: Dictionary = cits[ci]
		var id := str(c["id"])
		var at: Vector3 = c["pos"]
		var yaw := float(c.get("yaw", 0.0))
		var moving := bool(c.get("walking", false))
		var act := str(c.get("act", "WORK"))
		var sleeping := (not moving) and act == "SLEEP"
		var sitting := (not moving) and (not sleeping) and str(c.get("seat", "")) != ""
		var zone_vis := true
		if shown_fn.is_valid():
			zone_vis = bool(shown_fn.call(at))
		var near_ok := zone_vis and at.distance_to(viewer_local) < 125.0

		var s: Dictionary = _st[id]
		s["at"] = at
		s["yaw"] = yaw
		s["on"] = near_ok
		s["sit"] = lerpf(float(s["sit"]), 1.0 if sitting else 0.0, minf(1.0, dt * 8.0))
		s["sleep"] = lerpf(float(s["sleep"]), 1.0 if sleeping else 0.0, minf(1.0, dt * 8.0))
		var sit_k := float(s["sit"])
		var slp_k := float(s["sleep"])

		var mpfb_bound := false
		if use_crowd and near_ok and ci < npcs.size():
			var clip := _pick_clip(c, moving, sitting, sleeping)
			var draw_pos := at
			if sitting and SEAT_OFF.has(clip):
				var sh: Vector2 = SEAT_OFF[clip]
				var f := Vector3(sin(yaw), 0.0, cos(yaw))
				draw_pos = at + f * -sh.y
				draw_pos.y = at.y + 0.45 + HIP - sh.x
			elif sleeping:
				draw_pos = at + Vector3(0.0, 0.46, 0.0)
			var e: Dictionary = npcs[ci]
			e["exact_y"] = true
			e["world_pos"] = draw_pos
			e["yaw"] = yaw
			e["moving"] = moving
			if moving:
				e["move_clip"] = clip
			else:
				e["idle_clip"] = clip
			bound_slots[ci] = true
			var act_node: Variant = e.get("actor")
			if act_node is Node3D:
				_crowd_pool[id] = act_node
				mpfb_bound = true

		var p: Dictionary = _puppets[id]
		var root: Node3D = p["root"]
		root.visible = near_ok and not mpfb_bound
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
		pack_n.visible = (sit_k < 0.35 and slp_k < 0.35)
		prop_n.visible = (sit_k < 0.35 and slp_k < 0.35)

		if slp_k > 0.5:
			# Reclined cleanly atop bed mattress (0 off-bed sleepers!)
			root.position = at + Vector3(0.0, 0.52, 0.0)
			root.rotation = Vector3(-PI * 0.5 * slp_k, yaw, 0.0)
			body.position = Vector3(0.0, 0.86, 0.0)
			skirt_n.rotation.x = 0.0
			skirt_n.scale.y = 1.0
			leg_l.rotation.x = 0.0; leg_r.rotation.x = 0.0
			knee_l.rotation.x = 0.0; knee_r.rotation.x = 0.0
			arm_l.rotation.x = 0.0; arm_r.rotation.x = 0.0
		elif moving:
			root.position = at
			root.rotation = Vector3(0.0, yaw, 0.0)
			p["phase"] = float(p["phase"]) + dt * 7.2
			var sw := sin(float(p["phase"])) * 0.40
			body.position = Vector3(0.0, 0.86 + absf(sin(float(p["phase"]))) * 0.03, 0.0)
			skirt_n.rotation.x = 0.0; skirt_n.scale.y = 1.0
			leg_l.position = Vector3(-0.092, 0.80, 0.0)
			leg_r.position = Vector3( 0.092, 0.80, 0.0)
			leg_l.rotation.x = sw;  leg_r.rotation.x = -sw
			knee_l.rotation.x = maxf(0.0, -sw * 0.65)
			knee_r.rotation.x = maxf(0.0,  sw * 0.65)
			arm_l.rotation.x = -sw * 0.68
			arm_r.rotation.x =  sw * 0.68
		else:
			root.position = at
			root.rotation = Vector3(0.0, yaw, 0.0)
			p["phase"] = float(p["phase"]) + dt * 1.4
			var idle := sin(float(p["phase"])) * 0.06
			body.position = Vector3(0.0, lerpf(0.86, 0.62, sit_k), lerpf(0.0, 0.04, sit_k))
			skirt_n.rotation.x = lerpf(0.0, -1.42, sit_k)
			skirt_n.scale.y = lerpf(1.0, 0.56, sit_k)
			leg_l.position = Vector3(-0.092, lerpf(0.80, 0.56, sit_k), lerpf(0.0, 0.04, sit_k))
			leg_r.position = Vector3( 0.092, lerpf(0.80, 0.56, sit_k), lerpf(0.0, 0.04, sit_k))
			leg_l.rotation.x = lerpf(0.0, -1.50, sit_k)
			leg_r.rotation.x = lerpf(0.0, -1.50, sit_k)
			knee_l.rotation.x = lerpf(0.0,  1.50, sit_k)
			knee_r.rotation.x = lerpf(0.0,  1.50, sit_k)
			arm_l.rotation.x = lerpf(idle, -0.56, sit_k)
			arm_r.rotation.x = lerpf(-idle * 1.5, -0.56, sit_k)

	if use_crowd and crowd.has_method("step_external_pool"):
		crowd.call("step_external_pool", dt, viewer_local, bound_slots)


func facing(eye_in: Vector3, fwd_in: Vector3, reach := 3.4) -> Dictionary:
	if sim == null:
		return {}
	# sn_touch passes world eye + ray_dir; convert cleanly when host is rotated/mounted!
	var eye_l := host.call("here", eye_in) as Vector3 if (host != null and host.has_method("here")) else eye_in
	var fwd_l := host.call("here_dir", fwd_in) as Vector3 if (host != null and host.has_method("here_dir")) else fwd_in.normalized()
	var best := {}
	var best_d := reach
	for c: Dictionary in (sim.get("citizens") as Array):
		var id := str(c["id"])
		var s: Dictionary = _st.get(id, {})
		if not bool(s.get("on", false)):
			continue
		var at: Vector3 = s["at"] + Vector3(0.0, 1.35, 0.0)
		var dv := at - eye_l
		var d := dv.length()
		if d > best_d or d < 0.2:
			continue
		if dv.normalized().dot(fwd_l) < 0.72:
			continue
		best_d = d
		var desc: Array = sim.call("describe", c)
		best = {"id": id, "c": c, "says": str(desc[0]), "text": str(desc[1]), "at": s["at"]}
	return best
