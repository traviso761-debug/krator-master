extends Node3D
## BLAKHED MEETING GROUNDS CROWD RENDERER (2027-01-02).
## Bridges real MakeHuman MPFB2 KratorSimCrowd (automatically active when gitignored
## `godot/data/characters/pieces/` is present) with sculpted articulated visual fallback
## figures faithfully depicting every cultural physiology & garment rule:
##   - Visiting Dalab Factors: CANONICAL GREEN SKIN (`#9cae78..#4c6436`) & ochre/turquoise coats!
##   - Visiting Tungang Fixers: STRICT 0.94x SCALE, PALE SKIN, CLEAN-SHAVEN (beard=0), ZERO BRAIDS!
##   - Fellgang Fowlers, Ice-Cutters, Drovers & Smiths: dark slate/hide coats, fur collars, hemp coils!
##   - Winterings Travellers: vivid woven wool red/teal/ochre sashes, felt hats & hammered copperware!
##   - Kradz Cavers: dark hooded coats & glowing pale cyan-green fungus-lamps!
##   - Disarmed Wildcat Envoys: crimson-trimmed war-coats with bound hemp peace-cords!
##   - Golden Tears Merchants: crimson/gold Xanadu kaftans & turbans!

const BmBodies := preload("res://blakhed_meeting/bm_sim_bodies.gd")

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
	"blakhed_town_head":      {"coat": Color(0.28, 0.32, 0.38), "trim": Color(0.84, 0.60, 0.24), "skin": Color(0.82, 0.68, 0.56), "hat": "fur_cap",   "prop": "staff",   "scale": 1.00, "beard": true },
	"blakhed_elder":          {"coat": Color(0.32, 0.34, 0.38), "trim": Color(0.76, 0.64, 0.42), "skin": Color(0.80, 0.66, 0.54), "hat": "fur_cap",   "prop": "none",    "scale": 1.00, "beard": true },
	"fowler":                 {"coat": Color(0.38, 0.34, 0.30), "trim": Color(0.78, 0.66, 0.42), "skin": Color(0.81, 0.67, 0.55), "hat": "felt_cap",  "prop": "rope",    "scale": 1.00, "beard": true },
	"ice_cutter":             {"coat": Color(0.26, 0.36, 0.44), "trim": Color(0.72, 0.80, 0.88), "skin": Color(0.82, 0.68, 0.57), "hat": "fur_cap",   "prop": "saw",     "scale": 1.00, "beard": true },
	"drover_mason":           {"coat": Color(0.42, 0.36, 0.30), "trim": Color(0.66, 0.52, 0.34), "skin": Color(0.78, 0.64, 0.52), "hat": "felt_cap",  "prop": "none",    "scale": 1.00, "beard": true },
	"ropewalk_smith":         {"coat": Color(0.30, 0.26, 0.24), "trim": Color(0.64, 0.42, 0.24), "skin": Color(0.76, 0.62, 0.50), "hat": "none",      "prop": "hammer",  "scale": 1.00, "beard": true },
	"fairfell_head_judge":    {"coat": Color(0.68, 0.22, 0.18), "trim": Color(0.90, 0.70, 0.26), "skin": Color(0.80, 0.64, 0.52), "hat": "felt_brim", "prop": "staff",   "scale": 1.00, "beard": true },
	"traveller_elder":        {"coat": Color(0.18, 0.46, 0.48), "trim": Color(0.86, 0.54, 0.22), "skin": Color(0.78, 0.62, 0.50), "hat": "felt_brim", "prop": "kettle",  "scale": 1.00, "beard": true },
	"traveller_handler":      {"coat": Color(0.58, 0.26, 0.22), "trim": Color(0.84, 0.68, 0.30), "skin": Color(0.80, 0.64, 0.52), "hat": "felt_cap",  "prop": "none",    "scale": 1.00, "beard": false},
	"kradz_deep_lamp_warden": {"coat": Color(0.20, 0.24, 0.26), "trim": Color(0.28, 0.84, 0.72), "skin": Color(0.78, 0.72, 0.66), "hat": "hood",      "prop": "klamp",   "scale": 1.00, "beard": false},
	"kradz_caver":            {"coat": Color(0.22, 0.24, 0.28), "trim": Color(0.32, 0.78, 0.66), "skin": Color(0.76, 0.70, 0.64), "hat": "hood",      "prop": "klamp",   "scale": 1.00, "beard": false},
	"wildcat_envoy":          {"coat": Color(0.34, 0.20, 0.18), "trim": Color(0.82, 0.26, 0.20), "skin": Color(0.76, 0.60, 0.48), "hat": "plume_cap", "prop": "none",    "scale": 1.00, "beard": true },
	# CANONICAL GREEN SKIN (#9cae78..#4c6436) for Visiting Dalab Factors!
	"dalab_factor":           {"coat": Color(0.68, 0.24, 0.24), "trim": Color(0.22, 0.68, 0.66), "skin": Color(0.49, 0.60, 0.36), "hat": "dalab_cap", "prop": "scroll",  "scale": 1.00, "beard": false},
	"tears_merchant":         {"coat": Color(0.22, 0.34, 0.48), "trim": Color(0.92, 0.74, 0.28), "skin": Color(0.76, 0.58, 0.44), "hat": "turban",    "prop": "scroll",  "scale": 1.00, "beard": true },
	# STRICT 0.94x SCALE, PALE SKIN, CLEAN-SHAVEN (beard=false), ZERO BRAIDS for Visiting Tungang Fixers!
	"tungang_fixer":          {"coat": Color(0.30, 0.34, 0.40), "trim": Color(0.76, 0.66, 0.42), "skin": Color(0.88, 0.85, 0.81), "hat": "goggle",    "prop": "none",    "scale": 0.94, "beard": false},
	"kimr_drover":            {"coat": Color(0.46, 0.34, 0.22), "trim": Color(0.80, 0.62, 0.30), "skin": Color(0.70, 0.50, 0.36), "hat": "felt_cap",  "prop": "none",    "scale": 1.00, "beard": false},
}


func setup(p_sim: Node3D, p_host: Node3D, p_crowd: Node = null) -> void:
	sim = p_sim
	host = p_host
	crowd = p_crowd
	for c: Dictionary in (sim.get("citizens") as Array):
		var id := str(c["id"])
		_puppets[id] = _build_puppet(c)
		_st[id] = {"at": c["pos"], "yaw": float(c["yaw"]), "on": true, "sit": 0.0, "cheer": 0.0}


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
	m.metallic_specular = 0.18 if metal < 0.1 else 0.55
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
	var rl := str(c.get("bm_role", "drover_mason"))
	var st: Dictionary = ROLE_STYLE.get(rl, ROLE_STYLE["drover_mason"])
	var sc := float(st.get("scale", 1.0))
	var h := float(sim.call("_h", int(c["i"]), 733))
	var base_coat: Color = st["coat"]
	var coat_col := Color(
		clampf(base_coat.r * (0.88 + 0.24 * h), 0.08, 0.92),
		clampf(base_coat.g * (0.88 + 0.24 * h), 0.08, 0.92),
		clampf(base_coat.b * (0.88 + 0.24 * h), 0.08, 0.92)
	)
	var skin_col: Color = st["skin"]
	if rl == "dalab_factor":
		# Cycle through canonical Dalab green skin tones (#9cae78, #7f9a5c, #647f46, #4c6436)!
		var dskins := [Color("9cae78"), Color("7f9a5c"), Color("647f46"), Color("4c6436")]
		skin_col = dskins[int(c["i"]) % dskins.size()]
	var m_coat := _mat(coat_col, 0.82)
	var m_trim := _mat(st["trim"] as Color, 0.62)
	var m_skin := _mat(skin_col, 0.68)
	var m_boot := _mat(Color(0.20, 0.16, 0.14), 0.80)
	var m_fur  := _mat(Color(0.32, 0.26, 0.22), 0.88)
	var m_cop  := _mat(Color(0.86, 0.48, 0.24), 0.30, 0.84)
	var m_hair := _mat(Color(0.18, 0.14, 0.12) if rl != "tungang_fixer" else Color(0.76, 0.74, 0.70), 0.86)

	var root := Node3D.new()
	root.name = "Folk_" + str(c["id"])
	root.scale = Vector3(sc, sc, sc)
	add_child(root)

	var body := Node3D.new(); body.position.y = 0.86; root.add_child(body)
	var cm_torso := CylinderMesh.new(); cm_torso.top_radius = 0.178; cm_torso.bottom_radius = 0.156; cm_torso.height = 0.52; cm_torso.radial_segments = 12
	_part(body, cm_torso, m_coat, Vector3(0, 0.26, 0))
	var cm_mantle := CylinderMesh.new(); cm_mantle.top_radius = 0.122; cm_mantle.bottom_radius = 0.206; cm_mantle.height = 0.15; cm_mantle.radial_segments = 12
	_part(body, cm_mantle, m_fur if rl in ["fowler", "ice_cutter", "blakhed_town_head", "blakhed_elder"] else m_trim, Vector3(0, 0.48, 0))
	var cm_sash := CylinderMesh.new(); cm_sash.top_radius = 0.164; cm_sash.bottom_radius = 0.168; cm_sash.height = 0.10; cm_sash.radial_segments = 12
	_part(body, cm_sash, m_trim, Vector3(0, 0.03, 0))

	var skirt_n := Node3D.new(); skirt_n.position = Vector3(0, 0.02, 0); body.add_child(skirt_n)
	var cm_skirt := CylinderMesh.new(); cm_skirt.top_radius = 0.158; cm_skirt.bottom_radius = 0.215; cm_skirt.height = 0.44; cm_skirt.radial_segments = 12; cm_skirt.cap_bottom = false
	_part(skirt_n, cm_skirt, m_coat, Vector3(0, -0.20, 0))

	# Neck, head, hair (STRICT beard=0 & zero braids on Tungang Fixers!)
	var cm_neck := CylinderMesh.new(); cm_neck.top_radius = 0.054; cm_neck.bottom_radius = 0.066; cm_neck.height = 0.11; cm_neck.radial_segments = 10
	_part(body, cm_neck, m_skin, Vector3(0, 0.58, 0))
	var sm_head := CapsuleMesh.new(); sm_head.radius = 0.104; sm_head.height = 0.24; sm_head.radial_segments = 12; sm_head.rings = 6
	_part(body, sm_head, m_skin, Vector3(0, 0.72, 0.01))
	var sm_hair := SphereMesh.new(); sm_hair.radius = 0.108; sm_hair.height = 0.17; sm_hair.radial_segments = 10; sm_hair.rings = 5
	_part(body, sm_hair, m_hair, Vector3(0, 0.76, -0.025))
	if bool(st.get("beard", false)) and str(c.get("sex", "m")) == "m" and rl != "tungang_fixer":
		var sm_bd := CapsuleMesh.new(); sm_bd.radius = 0.065; sm_bd.height = 0.14; sm_bd.radial_segments = 8
		_part(body, sm_bd, m_hair, Vector3(0, 0.62, 0.075))

	var hat := str(st["hat"])
	if hat == "fur_cap":
		var cm_h := CylinderMesh.new(); cm_h.top_radius = 0.118; cm_h.bottom_radius = 0.132; cm_h.height = 0.13; cm_h.radial_segments = 12
		_part(body, cm_h, m_fur, Vector3(0, 0.83, 0))
	elif hat == "felt_brim":
		var cm_c := CylinderMesh.new(); cm_c.top_radius = 0.116; cm_c.bottom_radius = 0.128; cm_c.height = 0.11; cm_c.radial_segments = 12
		_part(body, cm_c, m_boot, Vector3(0, 0.82, 0))
		var cm_b := CylinderMesh.new(); cm_b.top_radius = 0.21; cm_b.bottom_radius = 0.22; cm_b.height = 0.024; cm_b.radial_segments = 14
		_part(body, cm_b, m_boot, Vector3(0, 0.77, 0))
	elif hat == "felt_cap" or hat == "dalab_cap":
		var cm_f := CylinderMesh.new(); cm_f.top_radius = 0.105; cm_f.bottom_radius = 0.124; cm_f.height = 0.11; cm_f.radial_segments = 12
		_part(body, cm_f, m_trim if hat == "dalab_cap" else m_coat, Vector3(0, 0.82, 0))
	elif hat == "hood":
		var sm_hd := SphereMesh.new(); sm_hd.radius = 0.134; sm_hd.height = 0.25; sm_hd.radial_segments = 12; sm_hd.rings = 6
		_part(body, sm_hd, m_coat, Vector3(0, 0.75, -0.02))
	elif hat == "plume_cap":
		var cm_p := CylinderMesh.new(); cm_p.top_radius = 0.112; cm_p.bottom_radius = 0.124; cm_p.height = 0.10; cm_p.radial_segments = 12
		_part(body, cm_p, m_boot, Vector3(0, 0.82, 0))
		var bm_pl := BoxMesh.new(); bm_pl.size = Vector3(0.04, 0.24, 0.09)
		_part(body, bm_pl, _mat(Color(0.84, 0.22, 0.16), 0.74), Vector3(0.09, 0.94, 0.02), Vector3(0, 0, -0.25))
	elif hat == "turban":
		var cm_t := CylinderMesh.new(); cm_t.top_radius = 0.140; cm_t.bottom_radius = 0.146; cm_t.height = 0.12; cm_t.radial_segments = 12
		_part(body, cm_t, m_trim, Vector3(0, 0.835, 0))
	elif hat == "goggle":
		var m_br := _mat(Color(0.82, 0.66, 0.28), 0.36, 0.82)
		for ex: float in [-0.042, 0.042]:
			var cm_g := CylinderMesh.new(); cm_g.top_radius = 0.032; cm_g.bottom_radius = 0.032; cm_g.height = 0.024; cm_g.radial_segments = 10
			_part(body, cm_g, m_br, Vector3(ex, 0.77, 0.098), Vector3(PI * 0.5, 0, 0))

	# Articulated legs & boots
	var leg_l := Node3D.new(); leg_l.position = Vector3(-0.094, 0.80, 0); root.add_child(leg_l)
	var leg_r := Node3D.new(); leg_r.position = Vector3( 0.094, 0.80, 0); root.add_child(leg_r)
	var knee_l := Node3D.new(); knee_l.position = Vector3(0, -0.38, 0); leg_l.add_child(knee_l)
	var knee_r := Node3D.new(); knee_r.position = Vector3(0, -0.38, 0); leg_r.add_child(knee_r)
	var cm_th := CylinderMesh.new(); cm_th.top_radius = 0.068; cm_th.bottom_radius = 0.054; cm_th.height = 0.39; cm_th.radial_segments = 10
	var cm_sh := CylinderMesh.new(); cm_sh.top_radius = 0.054; cm_sh.bottom_radius = 0.044; cm_sh.height = 0.42; cm_sh.radial_segments = 10
	_part(leg_l, cm_th, m_coat, Vector3(0, -0.19, 0))
	_part(leg_r, cm_th, m_coat, Vector3(0, -0.19, 0))
	_part(knee_l, cm_sh, m_boot, Vector3(0, -0.21, 0))
	_part(knee_r, cm_sh, m_boot, Vector3(0, -0.21, 0))

	# Articulated arms & role hand props
	var arm_l := Node3D.new(); arm_l.position = Vector3(-0.196, 0.47, 0); body.add_child(arm_l)
	var arm_r := Node3D.new(); arm_r.position = Vector3( 0.196, 0.47, 0); body.add_child(arm_r)
	var elbow_l := Node3D.new(); elbow_l.position = Vector3(0, -0.24, 0); arm_l.add_child(elbow_l)
	var elbow_r := Node3D.new(); elbow_r.position = Vector3(0, -0.24, 0); arm_r.add_child(elbow_r)
	var cm_ua := CylinderMesh.new(); cm_ua.top_radius = 0.046; cm_ua.bottom_radius = 0.040; cm_ua.height = 0.25; cm_ua.radial_segments = 10
	var cm_fa := CylinderMesh.new(); cm_fa.top_radius = 0.038; cm_fa.bottom_radius = 0.034; cm_fa.height = 0.24; cm_fa.radial_segments = 10
	var sm_hn := SphereMesh.new(); sm_hn.radius = 0.042; sm_hn.height = 0.09; sm_hn.radial_segments = 8; sm_hn.rings = 4
	_part(arm_l, cm_ua, m_coat, Vector3(0, -0.12, 0)); _part(arm_r, cm_ua, m_coat, Vector3(0, -0.12, 0))
	_part(elbow_l, cm_fa, m_coat, Vector3(0, -0.12, 0)); _part(elbow_r, cm_fa, m_coat, Vector3(0, -0.12, 0))
	_part(elbow_l, sm_hn, m_skin, Vector3(0, -0.25, 0)); _part(elbow_r, sm_hn, m_skin, Vector3(0, -0.25, 0))

	var pr := str(st["prop"])
	if pr == "klamp":
		var cm_l := CylinderMesh.new(); cm_l.top_radius = 0.060; cm_l.bottom_radius = 0.056; cm_l.height = 0.18; cm_l.radial_segments = 8
		_part(elbow_r, cm_l, _mat(Color(0.32, 0.92, 0.78), 0.24, 0.0, Color(0.32, 0.92, 0.78), 2.4), Vector3(0, -0.34, 0.06))
	elif pr == "kettle":
		var cm_k := CylinderMesh.new(); cm_k.top_radius = 0.095; cm_k.bottom_radius = 0.11; cm_k.height = 0.16; cm_k.radial_segments = 10
		_part(elbow_r, cm_k, m_cop, Vector3(0, -0.34, 0.05))
	elif pr == "rope":
		var cm_r := CylinderMesh.new(); cm_r.top_radius = 0.12; cm_r.bottom_radius = 0.12; cm_r.height = 0.07; cm_r.radial_segments = 10
		_part(elbow_r, cm_r, _mat(Color(0.76, 0.64, 0.40), 0.86), Vector3(0, -0.30, 0.06), Vector3(0, 0, PI * 0.5))
	elif pr == "staff":
		var cm_st := CylinderMesh.new(); cm_st.top_radius = 0.022; cm_st.bottom_radius = 0.022; cm_st.height = 1.48; cm_st.radial_segments = 8
		_part(elbow_r, cm_st, m_boot, Vector3(0.02, -0.20, 0.08))

	return {
		"root": root, "body": body, "skirt": skirt_n,
		"leg_l": leg_l, "leg_r": leg_r, "knee_l": knee_l, "knee_r": knee_r,
		"arm_l": arm_l, "arm_r": arm_r, "elbow_l": elbow_l, "elbow_r": elbow_r,
		"phase": h * TAU,
	}


func draw(dt: float, viewer: Vector3, _zones := {}) -> void:
	if sim == null:
		return
	_sim_t += dt
	var cits: Array = sim.get("citizens")
	var actors: Array[Dictionary] = []
	for c: Dictionary in cits:
		var id := str(c["id"])
		var pinfo: Dictionary = sim.call("citizen_pos", id)
		var at: Vector3 = pinfo["at"]
		var yaw: float = float(pinfo["yaw"])
		var moving: bool = bool(pinfo["moving"])
		var sitting: bool = pinfo.has("seat")
		var cheering: bool = bool(pinfo.get("cheering", false))
		var moot: bool = bool(pinfo.get("moot", false))

		var st: Dictionary = _st[id]
		st["at"] = at
		st["yaw"] = yaw
		st["on"] = true
		var sit_k := clampf(lerpf(float(st["sit"]), 1.0 if sitting else 0.0, minf(1.0, dt * 8.0)), 0.0, 1.0)
		var ch_k := clampf(lerpf(float(st["cheer"]), 1.0 if cheering else 0.0, minf(1.0, dt * 8.0)), 0.0, 1.0)
		st["sit"] = sit_k
		st["cheer"] = ch_k

		if crowd != null:
			actors.append(BmBodies.build_crowd_actor(c, at, yaw, sitting, _sim_t, cheering, moot))

		var p: Dictionary = _puppets.get(id, {})
		if p.is_empty():
			continue
		var pr: Node3D = p["root"]
		var in_pool := crowd != null and bool(crowd.call("in_pool", id)) if crowd != null and crowd.has_method("in_pool") else false
		pr.visible = not in_pool
		if not pr.visible:
			continue
		var f := Vector3(sin(yaw), 0.0, cos(yaw))
		pr.global_position = at + f * (0.11 * sit_k)
		pr.rotation.y = yaw
		var body_n: Node3D = p["body"]
		body_n.position.y = lerpf(0.86, 0.50, sit_k)
		var ph := _sim_t * 3.8 + float(p["phase"])
		var stride := sin(ph) * 0.44 if moving else 0.0
		(p["leg_l"] as Node3D).rotation.x = lerpf(stride, -1.45, sit_k)
		(p["leg_r"] as Node3D).rotation.x = lerpf(-stride, -1.45, sit_k)
		(p["knee_l"] as Node3D).rotation.x = lerpf(maxf(0.0, -stride * 0.5), 1.45, sit_k)
		(p["knee_r"] as Node3D).rotation.x = lerpf(maxf(0.0, stride * 0.5), 1.45, sit_k)
		(p["skirt"] as Node3D).rotation.x = lerpf(0.0, -0.58, sit_k)
		var arm_swing := -stride * 0.65 if moving else sin(_sim_t * 1.4 + float(p["phase"])) * 0.08
		(p["arm_l"] as Node3D).rotation.x = lerpf(arm_swing, -2.55, ch_k)
		(p["arm_r"] as Node3D).rotation.x = lerpf(-arm_swing, -2.45, ch_k)
		(p["elbow_l"] as Node3D).rotation.x = lerpf(-0.22, -0.35, ch_k)
		(p["elbow_r"] as Node3D).rotation.x = lerpf(-0.28, -0.35, ch_k)

	if crowd != null and crowd.has_method("sync_crowd"):
		crowd.call("sync_crowd", actors, viewer, dt)


func facing(eye: Vector3, fwd: Vector3, reach := 3.2) -> Dictionary:
	var best := {}
	var best_d := reach
	if sim == null:
		return best
	for c: Dictionary in (sim.get("citizens") as Array):
		var id := str(c["id"])
		var s: Dictionary = _st.get(id, {})
		if not bool(s.get("on", false)):
			continue
		var at: Vector3 = (s["at"] as Vector3) + Vector3(0.0, 1.30, 0.0)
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
