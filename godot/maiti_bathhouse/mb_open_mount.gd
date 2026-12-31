extends Node3D
## Open-World Drop-In Builder for the 8-Zone Māiti-Phāuntan Hero Bathhouse & Aristocratic Retreat
## ("House of the Mighty Fountain", `godot/maiti_bathhouse/mb_open_mount.gd`), mounted on Lake Erehwon's
## NE spa shorefront in `hot-bath` (`xl.hot-bath`, `LakeTown_hot_bath` at `(14.0, -519.65, 34.0)`, `yaw = PI`)
## inside `res://xanadu_open.tscn --drawn` (`res://xsphere/xs_lake_towns_mount.gd`).
## Aligns `mb_plan.gd`'s `-0.35 m` waterline directly to Lake Erehwon `-520.00 m` so the Noble Launch Pier,
## Moored Aristocratic Launch, Pilgrims' Lustral Ghat Steps, and Smugglers' Sea-Cave open directly into
## real Lake Erehwon while the 7 opaline sinter terraces climb inland into Māiti-Phāuntan!

const Plan := preload("res://maiti_bathhouse/mb_plan.gd")
const MbMats := preload("res://maiti_bathhouse/mb_mats.gd")
const MbZone := preload("res://maiti_bathhouse/mb_zone.gd")
const MbWares := preload("res://maiti_bathhouse/mb_wares.gd")
const MbWords := preload("res://maiti_bathhouse/mb_words.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Things := preload("res://sanctum/sn_things.gd")

const BUILDERS := {
	"ghat_launch_quay":    "res://maiti_bathhouse/mb_z_ghat_launch_quay.gd",
	"fountain_forecourt":  "res://maiti_bathhouse/mb_z_fountain_forecourt.gd",
	"grand_hammam":        "res://maiti_bathhouse/mb_z_grand_hammam.gd",
	"white_lily_annex":    "res://maiti_bathhouse/mb_z_white_lily_annex.gd",
	"retreat_lobby":       "res://maiti_bathhouse/mb_z_retreat_lobby.gd",
	"aristocratic_suites": "res://maiti_bathhouse/mb_z_aristocratic_suites.gd",
	"dulcimer_pavilion":   "res://maiti_bathhouse/mb_z_dulcimer_pavilion.gd",
	"sulfur_hypocaust":    "res://maiti_bathhouse/mb_z_sulfur_hypocaust.gd",
}

const LIGHT_CULL_M := 150.0
const PRECINCT_RECT := Rect2(-43.5, -42.5, 87.5, 90.0)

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
	MbMats.add_all(m)
	MbWares.register(m)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (m.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	m.call("load_all", keys)
	return m


func build_all(prewarmed_mats: RefCounted = null) -> Dictionary:
	mats = prewarmed_mats if prewarmed_mats != null else warm_materials()
	var prev_things := Things.data
	Things.data = "res://maiti_bathhouse/things.json"
	bodies_root = Node3D.new()
	bodies_root.name = "MaitiBathhouseBodies"
	add_child(bodies_root)
	var frames: Dictionary = Plan.zone_frames()
	var lamp_count := 0
	for id: String in Plan.ORDER:
		if not BUILDERS.has(id):
			continue
		var z_script: GDScript = load(str(BUILDERS[id]))
		var z: Node3D = MbZone.new()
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
	preload("res://xanadu/xa_meshy_prop.gd").ensure_textured_materials(self)
	Things.data = prev_things
	stats = {"zones": zones.size(), "lamps": lamp_count}
	return stats


static func _trim_standalone_backdrop(z: Node3D, keep_rect: Rect2) -> void:
	var k_obj: Variant = z.get("k")
	if k_obj == null:
		return
	var bufs: Dictionary = k_obj.get("bufs")
	var drop_keys: Array[String] = []
	for mkey: String in bufs.keys():
		if mkey == "mb.lake.deep" or mkey == "mb.hill" or mkey == "mb.turf":
			drop_keys.append(mkey)
			continue
		if mkey == "mb.lake":
			# Keep only the interior Smugglers' Sea-Cave exit channel (`x in [36..43], z in [25..38]`), drop 340 m outer lake box
			var bfl: Variant = bufs[mkey]
			var vl: PackedVector3Array = bfl.get("v")
			var il: PackedInt32Array = bfl.get("i")
			var nl := PackedInt32Array()
			for ti in range(0, il.size(), 3):
				var c0 := (vl[il[ti]] + vl[il[ti + 1]] + vl[il[ti + 2]]) / 3.0
				if c0.x >= 35.0 and c0.x <= 43.0 and c0.z >= 24.0 and c0.z <= 38.0:
					nl.append(il[ti]); nl.append(il[ti + 1]); nl.append(il[ti + 2])
			if nl.is_empty():
				drop_keys.append(mkey)
			else:
				bfl.set("i", nl)
			continue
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
	var cols: Array = k_obj.get("cols")
	var kept_cols: Array = []
	for col_v: Variant in cols:
		var col: Dictionary = col_v
		var o := (col["xf"] as Transform3D).origin
		if keep_rect.has_point(Vector2(o.x, o.z)):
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
	return lp.x >= -44.0 and lp.x <= 45.0 and lp.z >= -44.0 and lp.z <= 46.0 and lp.y >= -5.0 and lp.y <= 18.0


func eye_feet() -> Vector3:
	return global_position


func note(key: String) -> String:
	return str(MbWords.note(key))


func sound(_kind: String, _at: Vector3 = Vector3.ZERO, _vol: float = 0.8) -> void:
	pass


func open_chest(_cid: String) -> void:
	pass


func action_launch_bell() -> void: flags["launch_bell"] = true
func action_bridge_ledger() -> void: flags["bridge_ledger"] = true
func action_lustral_steps() -> void: flags["lustral_steps"] = true
func action_fountain_gauge() -> void: flags["fountain_gauge"] = true
func action_samovar_tea() -> void: flags["samovar_tea"] = true
func action_gobek_tasi() -> void: flags["gobek_tasi"] = true
func action_kurna_taps() -> void: flags["kurna_taps"] = true
func action_oil_rub() -> void: flags["oil_rub"] = true
func action_cure_petition() -> void: flags["cure_petition"] = true
func action_herbal_alembic() -> void: flags["herbal_alembic"] = true
func action_jade_tally_desk() -> void: flags["jade_tally_desk"] = true
func action_silk_wardrobe() -> void: flags["silk_wardrobe"] = true
func action_salsabil_valve() -> void: flags["salsabil_valve"] = true
func action_harem_lattice() -> void: flags["harem_lattice"] = true
func action_dulcimer_mode() -> void: flags["dulcimer_mode"] = int(flags.get("dulcimer_mode", 0)) + 1
func action_nard_wager() -> void: flags["nard_wager"] = true
func action_diverter_manifold() -> void: flags["diverter_manifold"] = int(flags.get("diverter_manifold", 0)) + 1
func action_underpool_eye() -> void: flags["underpool_eye"] = true
func action_contraband_sluice() -> void: flags["contraband_sluice"] = not bool(flags.get("contraband_sluice", false))
