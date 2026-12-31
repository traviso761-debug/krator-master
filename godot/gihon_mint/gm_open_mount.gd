extends Node3D
## Open-World Drop-In Builder for the 8-Zone Gihon Inner Forbidden City, Royal Qud Mint & Sultan's Heir's Palace
## (`godot/gihon_mint/gm_open_mount.gd`), anchored on Gihon's `+52.0 m` Forbidden City Imperial Axis
## at `(401.0, datum_m + 52.0, 1146.0)` inside `res://xanadu_open.tscn --drawn` (`res://xanadu/xa_gihon_mount.gd`).
## Builds all 8 walkable zones (`outer_gate_court`, `assay_court`, `royal_mint`, `bullion_treasury`,
## `heirs_throne_hall`, `privy_map_gallery`, `heirs_garden_pavilion`, `rampart_tears_bastion`) on Render Layer 1
## (`p_bit = 0`) with volumetric `StaticBody3D` collision, `-3.4 m` inner slate moat, `-4.2 m` Subterranean
## Gold Bullion & Fire-Opal Vault, distance-culled interior lights, and live `[E]` hooks into `PlacedGihonSim`.

const Plan := preload("res://gihon_mint/gm_plan.gd")
const GmMats := preload("res://gihon_mint/gm_mats.gd")
const GmZone := preload("res://gihon_mint/gm_zone.gd")
const GmWares := preload("res://gihon_mint/gm_wares.gd")
const GmWords := preload("res://gihon_mint/gm_words.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Things := preload("res://sanctum/sn_things.gd")

const BUILDERS := {
	"outer_gate_court":      "res://gihon_mint/gm_z_outer_gate_court.gd",
	"assay_court":           "res://gihon_mint/gm_z_assay_court.gd",
	"royal_mint":            "res://gihon_mint/gm_z_royal_mint.gd",
	"bullion_treasury":      "res://gihon_mint/gm_z_bullion_treasury.gd",
	"heirs_throne_hall":     "res://gihon_mint/gm_z_heirs_throne_hall.gd",
	"privy_map_gallery":     "res://gihon_mint/gm_z_privy_map_gallery.gd",
	"heirs_garden_pavilion": "res://gihon_mint/gm_z_heirs_garden_pavilion.gd",
	"rampart_tears_bastion": "res://gihon_mint/gm_z_rampart_tears_bastion.gd",
}

const LIGHT_CULL_M := 155.0
const PRECINCT_RECT := Rect2(-66.8, -59.8, 133.6, 120.2)

var mats: RefCounted = null
var zones := {}
var bodies_root: Node3D = null
var sim_ref: Node = null
var open_host: Node = null
var is_open_world := true
var flags := {}
var stats := {"zones": 0, "lamps": 0}
var _all_lamps: Array[Light3D] = []
var _lights_awake := true


static func warm_materials() -> RefCounted:
	var m := Mats.new()
	m.call("common")
	GmMats.add_all(m)
	GmWares.register(m)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (m.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	m.call("load_all", keys)
	return m


func build_all(prewarmed_mats: RefCounted = null, _ground_fn: Callable = Callable(), _origin_town := Vector3(401.0, -728.48, 1146.0)) -> Dictionary:
	mats = prewarmed_mats if prewarmed_mats != null else warm_materials()
	var prev_things := Things.data
	Things.data = "res://gihon_mint/things.json"
	bodies_root = Node3D.new()
	bodies_root.name = "GihonForbiddenMintBodies"
	add_child(bodies_root)
	var frames: Dictionary = Plan.zone_frames()
	var lamp_count := 0
	for id: String in Plan.ORDER:
		if not BUILDERS.has(id):
			continue
		var z_script: GDScript = load(str(BUILDERS[id]))
		var z: Node3D = GmZone.new()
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
	# 1. Strip standalone distant mountain ring MeshInstance3D nodes (`Parts.strongwall_mountain_range`)
	var drop_nodes: Array[Node] = []
	for ch: Node in z.get_children():
		if ch is MeshInstance3D and (ch as MeshInstance3D).mesh != null:
			var ab := (ch as MeshInstance3D).get_aabb()
			if ab.size.x > 160.0 or ab.size.z > 160.0:
				drop_nodes.append(ch)
	for dn: Node in drop_nodes:
		z.remove_child(dn)
		dn.free()
	# 2. Strip standalone surrounding city_blocks, lake slab & hill aprons outside the counterscarp moat (`PRECINCT_RECT`)
	#    AND open the North Drawbridge barrier (`x in [-4.0..+4.0], z < -52.5, y > 0.25`) so players walk straight in from Gihon!
	var k_obj: Variant = z.get("k")
	if k_obj != null:
		var bufs: Dictionary = k_obj.get("bufs")
		var drop_keys: Array[String] = []
		for mkey: String in bufs.keys():
			if mkey == "gm.water.lake" or mkey == "gm.hill":
				drop_keys.append(mkey)
				continue
			var bf: Variant = bufs[mkey]
			var vv: PackedVector3Array = bf.get("v")
			var ii: PackedInt32Array = bf.get("i")
			var ni := PackedInt32Array()
			for ti in range(0, ii.size(), 3):
				var c := (vv[ii[ti]] + vv[ii[ti + 1]] + vv[ii[ti + 2]]) / 3.0
				if not keep_rect.has_point(Vector2(c.x, c.z)):
					continue
				if mkey == "gm.beam" and absf(c.x) < 4.2 and c.z < -52.5 and c.y > 0.3:
					continue
				ni.append(ii[ti]); ni.append(ii[ti + 1]); ni.append(ii[ti + 2])
			if ni.is_empty():
				drop_keys.append(mkey)
			elif ni.size() != ii.size():
				bf.set("i", ni)
		for dk: String in drop_keys:
			bufs.erase(dk)
		var cols: Array = k_obj.get("cols")
		var kept_cols: Array = []
		for col_v: Variant in cols:
			var col: Dictionary = col_v
			var o := (col["xf"] as Transform3D).origin
			if not keep_rect.has_point(Vector2(o.x, o.z)):
				continue
			if absf(o.x) < 3.6 and o.z < -52.5 and o.y > 0.3:
				continue
			kept_cols.append(col)
		k_obj.set("cols", kept_cols)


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
	return lp.x >= -64.0 and lp.x <= 64.0 and lp.z >= -58.0 and lp.z <= 58.0 and lp.y >= -5.6 and lp.y <= 18.0


func eye_feet() -> Vector3:
	return global_position


func note(key: String) -> String:
	return str(GmWords.note(key))


func sound(_kind: String, _at: Vector3 = Vector3.ZERO, _vol: float = 0.8) -> void:
	pass


func open_chest(_cid: String) -> void:
	pass


func open_coin_exchange() -> bool:
	if open_host != null and open_host.has_method("open_nearest_town_trade"):
		return bool(open_host.call("open_nearest_town_trade", sim_ref))
	return false


func action_barbican_winch() -> void: flags["barbican_winch"] = true
func action_fifth_scale() -> void: flags["seal_verified"] = true
func action_rolling_mill() -> void: flags["rolling_mill"] = true
func action_blank_cutter() -> void: flags["blank_cutter"] = true
func action_annealing_bellows() -> void: flags["annealing_bellows"] = true
func action_strike_qud() -> void: flags["qud_struck"] = true
func action_oil_dynamo() -> void: flags["oil_dynamo"] = true
func action_audit_bullion_chute() -> void: flags["bullion_chute"] = true
func action_countermark_seal() -> void: flags["seal_verified"] = true
func action_vault_alarm() -> void: flags["vault_alarm"] = true
func action_heir_inner_screen() -> void: flags["inner_screen"] = true
func action_heir_audience() -> void: flags["heir_audience"] = true
func action_chahar_sluice() -> void: flags["chahar_sluice"] = true
func action_match_gorget() -> void: flags["gorget_matched"] = true
