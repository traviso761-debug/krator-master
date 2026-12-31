extends Node3D
## Open-World Drop-In Builder for the 8-Zone Landing Cataract Dockyards, South Breakwater Pier & Fresnel Lighthouse
## (`godot/landing_dockyards/ld_open_mount.gd`), anchored at The Landing South Pier root `(148.0, datum_m, 62.0)`
## (`>= 68 m` clear of Qiblai's outer wall `qb_poly` and `>= 30 m` clear of `xd.river.16`) inside
## `res://xanadu_open.tscn --drawn` (`res://xanadu/xa_landing_mount.gd`).
## Builds all 8 walkable zones on Render Layer 1 (`p_bit = 0`) with volumetric `StaticBody3D` collision,
## moored 22 m Gihon Bullion Barge under the Wharf Crane, revolving Fresnel lighthouse beacon,
## distance-culled interior lights, and `-1.8 m` Sunk Graving Drydock underground safety exemption.

const Plan := preload("res://landing_dockyards/ld_plan.gd")
const LdMats := preload("res://landing_dockyards/ld_mats.gd")
const LdZone := preload("res://landing_dockyards/ld_zone.gd")
const LdWares := preload("res://landing_dockyards/ld_wares.gd")
const LdWords := preload("res://landing_dockyards/ld_words.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Things := preload("res://sanctum/sn_things.gd")

const BUILDERS := {
	"south_pier":         "res://landing_dockyards/ld_z_south_pier.gd",
	"lighthouse_tower":   "res://landing_dockyards/ld_z_lighthouse_tower.gd",
	"customs_escrow":     "res://landing_dockyards/ld_z_customs_escrow.gd",
	"harbour_warehouses": "res://landing_dockyards/ld_z_harbour_warehouses.gd",
	"portage_serai":      "res://landing_dockyards/ld_z_portage_serai.gd",
	"graving_drydock":    "res://landing_dockyards/ld_z_graving_drydock.gd",
	"shipwright_yards":   "res://landing_dockyards/ld_z_shipwright_yards.gd",
	"sail_cordage_loft":  "res://landing_dockyards/ld_z_sail_cordage_loft.gd",
}

const LIGHT_CULL_M := 160.0
const PRECINCT_RECT := Rect2(-46.5, -14.5, 113.0, 60.5)

var mats: RefCounted = null
var zones := {}
var bodies_root: Node3D = null
var sim_ref: Node = null
var open_host: Node = null
var is_open_world := true
var flags := {"beacon_on": true}
var stats := {"zones": 0, "lamps": 0}
var _all_lamps: Array[Light3D] = []
var _lights_awake := true
var _beacon_t := 0.0


static func warm_materials() -> RefCounted:
	var m := Mats.new()
	m.call("common")
	LdMats.add_all(m)
	LdWares.register(m)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (m.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	m.call("load_all", keys)
	return m


func build_all(prewarmed_mats: RefCounted = null, ground_fn: Callable = Callable(), origin_town := Vector3(148.0, -780.48, 62.0)) -> Dictionary:
	mats = prewarmed_mats if prewarmed_mats != null else warm_materials()
	var prev_things := Things.data
	Things.data = "res://landing_dockyards/things.json"
	bodies_root = Node3D.new()
	bodies_root.name = "LandingDockyardsBodies"
	add_child(bodies_root)
	var frames: Dictionary = Plan.zone_frames()
	var lamp_count := 0
	for id: String in Plan.ORDER:
		if not BUILDERS.has(id):
			continue
		var z_script: GDScript = load(str(BUILDERS[id]))
		var z: Node3D = LdZone.new()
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
	_build_portage_road_apron(ground_fn, origin_town)
	_ensure_textured_materials()
	Things.data = prev_things
	stats = {"zones": zones.size(), "lamps": lamp_count}
	return stats


static var _white_tex: ImageTexture = null


static func _fallback_white_tex() -> ImageTexture:
	if _white_tex == null:
		var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_white_tex = ImageTexture.create_from_image(img)
	return _white_tex


func _ensure_textured_materials() -> void:
	var fallback_tex := _fallback_white_tex()
	for ch: Node in find_children("*", "MeshInstance3D", true, false):
		var mi := ch as MeshInstance3D
		if mi.mesh == null:
			continue
		if mi.material_override is StandardMaterial3D:
			var sm := mi.material_override as StandardMaterial3D
			if sm.albedo_texture == null and not sm.emission_enabled and sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not sm.vertex_color_use_as_albedo:
				sm.albedo_texture = fallback_tex
		for si in range(mi.mesh.get_surface_count()):
			var ov := mi.get_surface_override_material(si)
			if ov is StandardMaterial3D:
				var so := ov as StandardMaterial3D
				if so.albedo_texture == null and not so.emission_enabled and so.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not so.vertex_color_use_as_albedo:
					so.albedo_texture = fallback_tex
			var sm2 := mi.mesh.surface_get_material(si)
			if sm2 is StandardMaterial3D:
				var s := sm2 as StandardMaterial3D
				if s.albedo_texture == null and not s.emission_enabled and s.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not s.vertex_color_use_as_albedo:
					s.albedo_texture = fallback_tex


static func _trim_standalone_backdrop(z: Node3D, keep_rect: Rect2) -> void:
	if z.has_meta("exterior_scenery"):
		var sc: Variant = z.get_meta("exterior_scenery")
		if sc is Node3D:
			var sc3 := sc as Node3D
			# Preserve moored dockside barges & skiff right alongside the South Pier (`x in [-12..46], z in [-19..-8]`),
			# while dropping standalone water planes, duplicate twin north pier, fake Qiblai wall & mountain cones.
			var keep_boats: Array[Node3D] = []
			for ch: Node in sc3.get_children():
				if ch is Node3D and not (ch is MeshInstance3D):
					var p := (ch as Node3D).position
					if p.x >= -15.0 and p.x <= 48.0 and p.z >= -20.0 and p.z <= -6.0:
						keep_boats.append(ch as Node3D)
			for kb: Node3D in keep_boats:
				sc3.remove_child(kb)
				z.add_child(kb)
			if sc3.get_parent() != null:
				sc3.get_parent().remove_child(sc3)
			sc3.free()
		z.remove_meta("exterior_scenery")
		if z.has_meta("sailing_barges"):
			z.remove_meta("sailing_barges")
		if z.has_meta("north_beacon_glow"):
			z.remove_meta("north_beacon_glow")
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


func _build_portage_road_apron(ground_fn: Callable, origin_town: Vector3) -> void:
	# Connects the South Portage Ox-Wagon Gate (`x = 36.0, z = +44.0, y = +2.40 m`) smoothly to The Landing's South Portage Road.
	var y_foot := 2.20
	if ground_fn.is_valid():
		y_foot = float(ground_fn.call(origin_town.x + 36.0, origin_town.z + 50.0)) - origin_town.y
	var z_ramp := LdZone.new()
	mats.set("who", "portage_serai")
	z_ramp.call("setup", "portage_serai", Transform3D.IDENTITY, mats, self, 0)
	add_child(z_ramp)
	(z_ramp.get("kit") as RefCounted).call("stair_flight", "ld.lime.d", Vector3(36.0, 2.40, 44.0), Vector3(36.0, y_foot, 50.0), 8.2, 6)
	z_ramp.call("finish", bodies_root)


func tick_open(dt: float, cam_global: Vector3) -> void:
	update_lights(cam_global)
	if not _lights_awake:
		return
	if bool(flags.get("beacon_on", true)) and zones.has("lighthouse_tower"):
		var lz: Node3D = zones["lighthouse_tower"]
		if lz.has_meta("fresnel_rig"):
			_beacon_t += dt
			var rig: Dictionary = lz.get_meta("fresnel_rig")
			if rig.has("rotor") and rig["rotor"] is Node3D:
				(rig["rotor"] as Node3D).rotation.y = _beacon_t * 0.85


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
	return lp.x >= -46.0 and lp.x <= 66.0 and lp.z >= -14.0 and lp.z <= 46.0 and lp.y >= -3.6 and lp.y <= 22.0


func eye_feet() -> Vector3:
	return global_position


func note(key: String) -> String:
	return str(LdWords.note(key))


func sound(_kind: String, _at: Vector3 = Vector3.ZERO, _vol: float = 0.8) -> void:
	pass


func open_chest(_cid: String) -> void:
	pass


func action_open_harbour_trade() -> bool:
	if open_host != null and open_host.has_method("open_nearest_town_trade"):
		return bool(open_host.call("open_nearest_town_trade", sim_ref))
	return false


func action_toggle_beacon() -> void: flags["beacon_on"] = not bool(flags.get("beacon_on", true))
func action_operate_crane() -> void: flags["crane_used"] = true
func action_haul_capstan() -> void: flags["capstan_hauled"] = true
func action_cycle_signal_flags() -> void: flags["signal_cycled"] = true
func action_inspect_smuggler_lantern() -> void: flags["smuggler_lantern"] = true
func action_use_assay_balance() -> void: flags["assay_used"] = true
func action_turn_badgir_crank() -> void: flags["badgir_turned"] = true
func action_inspect_manifest_vault() -> void: flags["manifest_vault"] = true
func action_read_customs_desk() -> void: flags["customs_desk"] = true
func action_inspect_oil_manifold() -> void: flags["oil_manifold"] = true
func action_ring_dispatch_bell() -> void: flags["dispatch_bell"] = true
func action_inspect_wagon_forge() -> void: flags["wagon_forge"] = true
func action_pump_drydock() -> void: flags["drydock_pumped"] = true
func action_caulk_barge_hull() -> void: flags["barge_caulked"] = true
func action_inspect_sump_coffer() -> void: flags["sump_coffer"] = true
func action_open_steam_box() -> void: flags["steam_box"] = true
func action_stir_pitch_kettle() -> void: flags["pitch_kettle"] = true
func action_inspect_slipway() -> void: flags["slipway"] = true
func action_twist_rope() -> void: flags["rope_twisted"] = true
func action_read_chart_table() -> void: flags["chart_read"] = true
func action_inspect_sail_loft() -> void: flags["sail_loft"] = true
