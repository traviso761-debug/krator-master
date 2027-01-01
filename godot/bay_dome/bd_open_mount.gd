extends Node3D
## Open-World Drop-In Builder for the 5-Zone Pleasure Dome of the Bay (`godot/bay_dome/bd_open_mount.gd`)
## on Lake Erehwon's Bay Islet (`(-20.0, -520.0, -564.0)` in Erehwon City's frame).
## Reuses the exact standalone architectural builders (`bd_z_islet`, `bd_z_ghat`, `bd_z_pavilions`,
## `bd_z_dome`, `bd_z_undercroft`, `bd_lights`) while omitting the standalone distant Erehwon backdrop,
## registering volumetric `StaticBody3D` colliders under `BayDomeBodies`, exposing `contains_underground`
## for the submerged Banquet Grotto / Oil-Dynamo Room / Servery, and driving sky-coupled night electrification.

const Plan := preload("res://bay_dome/bd_plan.gd")
const BdMats := preload("res://bay_dome/bd_mats.gd")
const Bd := preload("res://bay_dome/bd_kit.gd")
const ZIslet := preload("res://bay_dome/bd_z_islet.gd")
const ZGhat := preload("res://bay_dome/bd_z_ghat.gd")
const ZPavilions := preload("res://bay_dome/bd_z_pavilions.gd")
const ZDome := preload("res://bay_dome/bd_z_dome.gd")
const ZUndercroft := preload("res://bay_dome/bd_z_undercroft.gd")
const BdLights := preload("res://bay_dome/bd_lights.gd")

const SHADOW_CULL_M := 210.0
const LIGHT_FAR_DAY_M := 260.0
const LIGHT_FAR_NIGHT_M := 1850.0

var mats: RefCounted = null
var lights: RefCounted = null
var bodies_root: Node3D = null
var static_body: StaticBody3D = null
var stats := {}

var _barge: Node3D = null
var _barge_base_y := 0.06
var _flywheels: Array = []
var _door_l: Node3D = null
var _door_r: Node3D = null
var _doors_open := true
var _time_acc := 0.0
var _last_night_w := -1.0
var _shadows_awake := true
var _lights_awake := true


static func warm_materials() -> RefCounted:
	var m := BdMats.new()
	m.prepare_all()
	return m


func build_all(prewarmed_mats: RefCounted = null) -> Dictionary:
	mats = prewarmed_mats if prewarmed_mats != null else warm_materials()
	set_meta("inspector_building", {
		"name": "The Pleasure Dome of the Bay",
		"owner": "The Sultan's Household (Kolariji Court)",
		"nation": "Sultanate of Xanadu",
		"subfaction": "Imperial Pleasure Court & Dynamo Engineers",
		"condition": "Immaculate · Electrified veined marble, spun gold & glazed turquoise dome",
	})

	bodies_root = Node3D.new()
	bodies_root.name = "BayDomeBodies"
	add_child(bodies_root)

	static_body = StaticBody3D.new()
	static_body.name = "BayDomeColliders"
	bodies_root.add_child(static_body)

	var zones_root := Node3D.new()
	zones_root.name = "BayDomeZones"
	add_child(zones_root)

	var anim_root := Node3D.new()
	anim_root.name = "AnimatedProps"
	zones_root.add_child(anim_root)

	var k_islet := Bd.new()
	var k_ghat := Bd.new()
	var k_pav := Bd.new()
	var k_dome := Bd.new()
	var k_under := Bd.new()

	# Pass `null` for `backdrop_root` so no standalone distant Erehwon backdrop is drawn in the open world!
	var islet_info := ZIslet.build(k_islet, null, mats)
	_barge = ZGhat.build(k_ghat, anim_root, mats)
	if _barge != null:
		_barge_base_y = _barge.position.y
	ZPavilions.build(k_pav)
	var door_info := ZDome.build(k_dome, anim_root, mats)
	_door_l = door_info.get("door_l") as Node3D
	_door_r = door_info.get("door_r") as Node3D
	if _door_l != null:
		_door_l.rotation.y = deg_to_rad(-72.0)
	if _door_r != null:
		_door_r.rotation.y = deg_to_rad(72.0)
	var under_info := ZUndercroft.build(k_under, anim_root, mats)
	_flywheels = under_info.get("flywheels", []) as Array

	var total_tris := 0
	var total_meshes := 0
	var total_cols := 0
	for rec: Array in [["Zone_Islet", k_islet], ["Zone_Ghat", k_ghat], ["Zone_Pavilions", k_pav], ["Zone_Dome", k_dome], ["Zone_Undercroft", k_under]]:
		var zn := Node3D.new()
		zn.name = str(rec[0])
		zones_root.add_child(zn)
		var st: Dictionary = (rec[1] as Bd).build(zn, mats, static_body)
		total_tris += int(st.get("tris", 0))
		total_meshes += int(st.get("meshes", 0))
		total_cols += int(st.get("cols", 0))

	lights = BdLights.new()
	var light_info: Dictionary = lights.build(self)

	stats = {
		"zones": 5,
		"tris": total_tris,
		"meshes": total_meshes,
		"cols": total_cols,
		"trees": int(islet_info.get("trees", 0)),
		"boulders": int(islet_info.get("boulders", 0)),
		"lights": int(light_info.get("total_lights", 0)),
		"shadow_lights": int(light_info.get("shadow_lights", 0)),
	}
	return stats


static func _night_weight_from_sky(sky: Object, hour_fallback: float) -> float:
	if sky != null and "env" in sky and sky.get("env") != null:
		var env: Environment = sky.get("env")
		if env.sky != null and env.sky.sky_material is ShaderMaterial:
			var u_night: Variant = (env.sky.sky_material as ShaderMaterial).get_shader_parameter("uNight")
			if u_night != null:
				return clampf(float(u_night), 0.0, 1.0)
	var h := fposmod(hour_fallback, 24.0)
	if h >= 20.0 or h <= 4.5:
		return 1.0
	if h > 17.5 and h < 20.0:
		return smoothstep(17.5, 20.0, h)
	if h > 4.5 and h < 7.0:
		return 1.0 - smoothstep(4.5, 7.0, h)
	return 0.0


func tick(dt: float, hour: float, cam_global: Vector3, sky: Object = null) -> void:
	if not is_inside_tree():
		return
	_time_acc += dt
	var dist := global_position.distance_to(cam_global)
	var nw := _night_weight_from_sky(sky, hour)
	var nw_changed := absf(nw - _last_night_w) >= 0.004
	if nw_changed:
		var big_jump := _last_night_w < 0.0 or absf(nw - _last_night_w) > 0.25
		_last_night_w = nw
		if mats != null:
			mats.call("set_night", nw)
		if lights != null:
			lights.call("update_night", nw)
			if big_jump and dist < 350.0:
				lights.call("rebake_probes")
	if lights != null:
		lights.call("tick_probes")
		var max_r := lerpf(LIGHT_FAR_DAY_M, LIGHT_FAR_NIGHT_M, nw)
		var want_lights := dist <= max_r
		var want_shadows := dist <= SHADOW_CULL_M
		if want_lights != _lights_awake or want_shadows != _shadows_awake or nw_changed:
			_lights_awake = want_lights
			_shadows_awake = want_shadows
			for rec: Dictionary in (lights.get("_lights") as Array):
				var l: OmniLight3D = rec["node"]
				if not is_instance_valid(l):
					continue
				if not want_lights:
					l.visible = false
				else:
					var e := lerpf(float(rec["day_e"]), float(rec["night_e"]), nw)
					if nw < 0.005 and bool(rec.get("above_ground", true)):
						e = 0.0
					# Beyond 260 m at night, keep only exterior island lights lit so the Bay Islet gleams across the lake
					if dist > LIGHT_FAR_DAY_M and not bool(rec.get("above_ground", true)):
						e = 0.0
					l.light_energy = e
					l.visible = e > 0.01
					if l.shadow_enabled != (want_shadows and bool(rec.get("had_shadow", l.shadow_enabled))):
						if not rec.has("had_shadow"):
							rec["had_shadow"] = l.shadow_enabled
						l.shadow_enabled = want_shadows and bool(rec["had_shadow"])

	if dist <= 380.0:
		if _barge != null and is_instance_valid(_barge):
			_barge.position.y = _barge_base_y + sin(_time_acc * 1.15) * 0.08
			_barge.rotation.z = sin(_time_acc * 0.85) * 0.012
			_barge.rotation.x = cos(_time_acc * 0.72) * 0.008
		var spin_spd := lerpf(1.4, 3.6, maxf(0.0, nw))
		for fw_v: Variant in _flywheels:
			if fw_v is Node3D and is_instance_valid(fw_v):
				(fw_v as Node3D).rotate_x(dt * spin_spd)


func contains_underground(world_p: Vector3) -> bool:
	if not is_inside_tree():
		return false
	var lp := global_transform.affine_inverse() * world_p
	return lp.x >= -34.0 and lp.x <= 34.0 and lp.z >= -48.0 and lp.z <= 46.0 and lp.y >= -4.2 and lp.y <= 9.6
