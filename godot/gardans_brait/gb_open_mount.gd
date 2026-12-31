extends Node3D
## Open-World Drop-In Builder for the 8-Zone Gārdans-Brāit Trio-Megalith Shrine
## ("The Terrace of the Three Watchers" / Sēh-Sang-e Charkh, `godot/gardans_brait/gb_open_mount.gd`),
## mounted on Gārdans-Brāit's elevated temple bluff in `garden` (`xl.garden`, `LakeTown_garden` at
## `(0.0, -491.5, 195.0)`, `yaw = 0.0`) inside `res://xanadu_open.tscn --drawn` (`res://xsphere/xs_lake_towns_mount.gd`).
## Faces `-Z_local` NNE across real Lake Erehwon directly toward the Broken Station's northern orbital transit
## and `+X_local` ESE across Lake Erehwon directly toward Erehwon City!
## Driven live every frame by `open_host.sky.state["station"]` (3 `KMegalith` shaders, crown arcs,
## 64 copper Kora prayer wheels, Brass Meridian Ring, Astrolabe, Choir Braziers, and `-3.6 m` Inductive Roots!).

const Plan := preload("res://gardans_brait/gb_plan.gd")
const GbMats := preload("res://gardans_brait/gb_mats.gd")
const GbZone := preload("res://gardans_brait/gb_zone.gd")
const GbWares := preload("res://gardans_brait/gb_wares.gd")
const GbWords := preload("res://gardans_brait/gb_words.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Things := preload("res://sanctum/sn_things.gd")

const BUILDERS := {
	"orchard_gate_rills":   "res://gardans_brait/gb_z_orchard_gate_rills.gd",
	"kora_cloister":        "res://gardans_brait/gb_z_kora_cloister.gd",
	"triplet_sanctum":      "res://gardans_brait/gb_z_triplet_sanctum.gd",
	"ephemeris_gallery":    "res://gardans_brait/gb_z_ephemeris_gallery.gd",
	"singers_amphitheater": "res://gardans_brait/gb_z_singers_amphitheater.gd",
	"grammarians_house":    "res://gardans_brait/gb_z_grammarians_house.gd",
	"villa_pavilion_annex": "res://gardans_brait/gb_z_villa_pavilion_annex.gd",
	"resonator_crypt":      "res://gardans_brait/gb_z_resonator_crypt.gd",
}

const LIGHT_CULL_M := 155.0
const PRECINCT_RECT := Rect2(-43.5, -36.5, 87.5, 84.5)

var mats: RefCounted = null
var zones := {}
var bodies_root: Node3D = null
var sim_ref: Node = null
var open_host: Node = null
var is_open_world := true
var flags := {"weir_mode": 1}
var stats := {"zones": 0, "lamps": 0}
var _all_lamps: Array[Light3D] = []
var _lights_awake := true
var _wheel_burst_t := 0.0
var _brazier_stoked_t := 0.0
var _pass_k := 0.0
var _is_shadow := false


static func warm_materials() -> RefCounted:
	var m := Mats.new()
	m.call("common")
	GbMats.add_all(m)
	GbWares.register(m)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (m.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	m.call("load_all", keys)
	return m


func build_all(prewarmed_mats: RefCounted = null, ground_fn: Callable = Callable(), origin_town := Vector3(0.0, -491.5, 195.0)) -> Dictionary:
	mats = prewarmed_mats if prewarmed_mats != null else warm_materials()
	var prev_things := Things.data
	Things.data = "res://gardans_brait/things.json"
	bodies_root = Node3D.new()
	bodies_root.name = "GardansBraitShrineBodies"
	add_child(bodies_root)
	var frames: Dictionary = Plan.zone_frames()
	var lamp_count := 0
	for id: String in Plan.ORDER:
		if not BUILDERS.has(id):
			continue
		var z_script: GDScript = load(str(BUILDERS[id]))
		var z: Node3D = GbZone.new()
		mats.set("who", id)
		z.call("setup", id, frames[id] as Transform3D, mats, self, 0)
		add_child(z)
		z_script.call("build", z)
		_trim_standalone_backdrop(z, PRECINCT_RECT)
		z.call("finish", bodies_root)
		for l_v: Variant in (z.get("lamps") as Array):
			if l_v is Light3D:
				var l := l_v as Light3D
				l.shadow_enabled = false
				_all_lamps.append(l)
				lamp_count += 1
		zones[id] = z
	_build_bluff_approach_stairs(ground_fn, origin_town)
	preload("res://xanadu/xa_meshy_prop.gd").ensure_textured_materials(self)
	Things.data = prev_things
	_apply_weir_visuals()
	stats = {"zones": zones.size(), "lamps": lamp_count}
	return stats


static func _trim_standalone_backdrop(z: Node3D, keep_rect: Rect2) -> void:
	if z.has_meta("exterior_scenery"):
		var sc: Variant = z.get_meta("exterior_scenery")
		if sc is Node:
			if (sc as Node).get_parent() != null:
				(sc as Node).get_parent().remove_child(sc as Node)
			(sc as Node).free()
		z.remove_meta("exterior_scenery")
	var k_obj: Variant = z.get("k")
	if k_obj != null:
		var bufs: Dictionary = k_obj.get("bufs")
		var drop_keys: Array[String] = []
		for mkey: String in bufs.keys():
			var bf: Variant = bufs[mkey]
			var vv: PackedVector3Array = bf.get("v")
			var ii: PackedInt32Array = bf.get("i")
			var ni := PackedInt32Array()
			for ti in range(0, ii.size(), 3):
				var c := (vv[ii[ti]] + vv[ii[ti + 1]] + vv[ii[ti + 2]]) / 3.0
				if keep_rect.has_point(Vector2(c.x, c.z)):
					ni.append(ii[ti]); ni.append(ii[ti + 1]); ni.append(ii[ti + 2])
			if ni.is_empty():
				drop_keys.append(mkey)
			elif ni.size() != ii.size():
				bf.set("i", ni)
		for dk: String in drop_keys:
			bufs.erase(dk)


func _build_bluff_approach_stairs(ground_fn: Callable, origin_town: Vector3) -> void:
	# Connects the South Apricot Orchard Gate (`z = +46.0, y = 0.0`) smoothly to Gārdans-Brāit's upper orchard road (`z = +54.0`).
	var y_foot := 2.40
	if ground_fn.is_valid():
		y_foot = float(ground_fn.call(origin_town.x, origin_town.z + 54.0)) - origin_town.y
	var z_ramp := GbZone.new()
	mats.set("who", "orchard_gate_rills")
	z_ramp.call("setup", "orchard_gate_rills", Transform3D.IDENTITY, mats, self, 0)
	add_child(z_ramp)
	(z_ramp.get("kit") as RefCounted).call("stair_flight", "gb.trav", Vector3(0.0, 0.0, 46.2), Vector3(0.0, y_foot, 54.0), 6.4, 12)
	z_ramp.call("finish", bodies_root)


func tick_ephemeris(dt: float, sky_node: Object, cam_global: Vector3) -> void:
	update_lights(cam_global)
	if not _lights_awake or sky_node == null:
		return
	var st_all: Variant = sky_node.get("state")
	if not (st_all is Dictionary) or not (st_all as Dictionary).has("station"):
		return
	var st: Dictionary = (st_all as Dictionary)["station"]
	var sdir_world: Vector3 = st.get("dir", Vector3(0, -1, 0))
	var sdir_local := (global_transform.basis.inverse() * sdir_world).normalized()
	var lit := float(st.get("lit", 0.0))
	var up := int(st.get("up", 0))
	var st_alt_deg := rad_to_deg(asin(clampf(sdir_world.y, -1.0, 1.0)))
	_pass_k = smoothstep(14.0, 52.0, st_alt_deg) if up == 1 else 0.0
	_is_shadow = (up == 1 and lit < 0.25 and _pass_k > 0.15)
	var glow_v := Vector3(1.00, 0.62, 0.16) if _is_shadow else Vector3(0.24, 0.94, 0.98)
	var glow_c := Color(glow_v.x, glow_v.y, glow_v.z)
	var active_phase := clampf(0.04 + 0.96 * _pass_k, 0.04, 1.0)

	if zones.has("triplet_sanctum"):
		var ts: Node3D = zones["triplet_sanctum"]
		if ts.has_meta("sanctum_rig"):
			var rig: Dictionary = ts.get_meta("sanctum_rig")
			var smat: ShaderMaterial = rig["stone_mat"]
			var slmat: ShaderMaterial = rig["slit_mat"]
			smat.set_shader_parameter("lunar_phase", active_phase)
			smat.set_shader_parameter("glow_col", glow_v)
			smat.set_shader_parameter("glow_strength", lerpf(0.20, 1.45, _pass_k))
			slmat.set_shader_parameter("lunar_phase", active_phase)
			slmat.set_shader_parameter("glow_col", glow_v)
			slmat.set_shader_parameter("glow_strength", lerpf(0.22, 3.20, _pass_k))
			var amat: StandardMaterial3D = rig["arc_mat"]
			amat.albedo_color = Color(glow_c.r, glow_c.g, glow_c.b, _pass_k * 0.92)
			amat.emission = glow_c
			amat.emission_energy_multiplier = _pass_k * 3.20
			if rig.has("arc_halo_mat"):
				var hmat: StandardMaterial3D = rig["arc_halo_mat"]
				hmat.albedo_color = Color(glow_c.r, glow_c.g, glow_c.b, _pass_k * 0.26)
				hmat.emission = glow_c
				hmat.emission_energy_multiplier = _pass_k * 1.40
			for am: Variant in (rig["arc_meshes"] as Array):
				if am is MeshInstance3D:
					(am as MeshInstance3D).visible = (_pass_k > 0.12)
			var lights: Array = rig["pass_lights"]
			for li in lights.size():
				var l: OmniLight3D = lights[li]
				l.light_color = glow_c
				l.light_energy = lerpf(0.18, 5.40 if _is_shadow else 4.50, _pass_k) if li < 3 else lerpf(0.25, 3.40, _pass_k)
			var ring: Dictionary = rig["ring"]
			(ring["pointer"] as Node3D).rotation.y = atan2(sdir_local.x, sdir_local.z)
			var rglow: StandardMaterial3D = ring["glow_mat"]
			rglow.emission = glow_c
			rglow.emission_energy_multiplier = lerpf(0.12, 2.20, _pass_k)
			var mirror: Dictionary = rig["mirror"]
			var wmat: StandardMaterial3D = mirror["mat"]
			wmat.emission = glow_c if _pass_k > 0.15 else Color(0.10, 0.34, 0.46)
			wmat.emission_energy_multiplier = lerpf(0.22, 1.95, _pass_k)
			var bmat: StandardMaterial3D = rig["brazier_mat"]
			_brazier_stoked_t = maxf(0.0, _brazier_stoked_t - dt)
			bmat.emission_energy_multiplier = 4.40 if _is_shadow else (3.10 if _brazier_stoked_t > 0.0 else 1.55)

	if zones.has("ephemeris_gallery"):
		var eg: Node3D = zones["ephemeris_gallery"]
		if eg.has_meta("astrolabe_rig"):
			var arig: Dictionary = eg.get_meta("astrolabe_rig")
			(arig["az"] as Node3D).rotation.y = atan2(sdir_local.x, sdir_local.z)
			(arig["el"] as Node3D).rotation.x = -deg_to_rad(clampf(st_alt_deg, -15.0, 85.0))
			var omat: StandardMaterial3D = arig["orb_mat"]
			omat.emission = glow_c
			omat.emission_energy_multiplier = lerpf(0.30, 2.40, _pass_k)

	if zones.has("kora_cloister"):
		var kc: Node3D = zones["kora_cloister"]
		if kc.has_meta("prayer_wheels"):
			_wheel_burst_t = maxf(0.0, _wheel_burst_t - dt)
			var w_spd := (0.65 + 1.65 * _pass_k) + (4.5 if _wheel_burst_t > 0.0 else 0.0)
			for w_v: Variant in (kc.get_meta("prayer_wheels") as Array):
				if w_v is Node3D:
					(w_v as Node3D).rotation.y += dt * w_spd

	if zones.has("resonator_crypt"):
		var rc: Node3D = zones["resonator_crypt"]
		if rc.has_meta("crypt_rig"):
			var crig: Dictionary = rc.get_meta("crypt_rig")
			var pmat: StandardMaterial3D = crig["pulse_mat"]
			pmat.emission = glow_c
			pmat.emission_energy_multiplier = lerpf(0.32, 3.10, _pass_k)
			for cl_v: Variant in (crig["lights"] as Array):
				if cl_v is OmniLight3D:
					var cl := cl_v as OmniLight3D
					cl.light_color = glow_c
					cl.light_energy = lerpf(0.95, 4.20, _pass_k)
			(crig["needle"] as Node3D).rotation.z = lerpf(0.62, -0.68, _pass_k)


func _apply_weir_visuals() -> void:
	var wm := int(flags.get("weir_mode", 1)) % 3
	if zones.has("orchard_gate_rills"):
		var oz: Node3D = zones["orchard_gate_rills"]
		if oz.has_meta("weir_rig"):
			var wr: Dictionary = oz.get_meta("weir_rig")
			(wr["pivot"] as Node3D).rotation.y = 0.96 if wm == 0 else (0.0 if wm == 1 else -0.68)


func update_lights(cam_global: Vector3) -> void:
	if not is_inside_tree() or _all_lamps.is_empty():
		return
	var want := global_position.distance_to(cam_global) <= LIGHT_CULL_M
	if want == _lights_awake:
		return
	_lights_awake = want
	for l: Light3D in _all_lamps:
		if is_instance_valid(l):
			l.visible = want


func contains_underground(world_p: Vector3) -> bool:
	if not is_inside_tree():
		return false
	var lp := global_transform.affine_inverse() * world_p
	return lp.x >= -44.0 and lp.x <= 45.0 and lp.z >= -37.0 and lp.z <= 48.0 and lp.y >= -5.2 and lp.y <= 18.0


func eye_feet() -> Vector3:
	return global_position


func note(key: String) -> String:
	return str(GbWords.note(key))


func sound(_kind: String, _at: Vector3 = Vector3.ZERO, _vol: float = 0.8) -> void:
	pass


func open_chest(_cid: String) -> void:
	pass


func action_shift_water_weir() -> void:
	flags["weir_mode"] = (int(flags.get("weir_mode", 1)) + 1) % 3
	_apply_weir_visuals()


func action_spin_prayer_wheels() -> void: _wheel_burst_t = 4.0
func action_stoke_braziers() -> void: _brazier_stoked_t = 12.0
func action_pick_apricots() -> void: flags["picked_apricots"] = true
func action_take_honey_milk() -> void: flags["took_honey_milk"] = true
func action_touch_megalith(_idx: int = 0) -> void: flags["touched_megalith"] = true
func action_gaze_mirror() -> void: flags["gazed_mirror"] = true
func action_use_astrolabe() -> void: flags["astrolabe_used"] = true
func action_use_alidade() -> void: flags["alidade_used"] = true
func action_read_transit_charts() -> void: flags["charts_read"] = true
func action_read_ephemeris_ledger() -> void: flags["ledger_read"] = true
func action_tune_acoustic_baffle() -> void: flags["crypt_chest_unlocked"] = true
func action_open_singers_locker() -> void: flags["opened_singers_locker"] = true
func action_inspect_villa_samovar() -> void: flags["inspected_samovar"] = true
func action_read_coil_meter() -> void: flags["read_coil_meter"] = true
func action_open_historian_chest() -> void: flags["opened_historian_chest"] = true
func action_touch_conduit() -> void: flags["touched_conduit"] = true
