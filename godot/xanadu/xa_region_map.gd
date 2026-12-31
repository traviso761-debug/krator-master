extends "res://krator/region_map_ground.gd"
## THE OPEN XANADU ON THE REGION MAP (M; krator/region_map.gd): the whole drawn world, its rivers and roads, every place in the
## views drop-down (xanadu_open.gd site_pois) and the smaller lake towns, the owner's pins, and near in the buildings and streets
## of every town laid in it. A click on a named place takes the camera to that place's view; anywhere else it is the minimap's
## click (xa_map_pins.gd: the camera flies there; with Shift it drops a pin, and the map stays open).

const RANKS := {"City": 0, "Arcology": 0, "Monastery": 1, "Town": 1, "Fort": 1, "Lake town": 2, "Theodiga": 3}
const COLS := [Color(1.0, 0.84, 0.45), Color(0.97, 0.78, 0.55), Color(0.90, 0.86, 0.66), Color(0.74, 0.88, 0.92), Color(0.74, 0.88, 0.92)]
const BANDIT_COL := Color(0.96, 0.38, 0.28)
const PIN := Color(1.0, 0.42, 0.16)

var _plan_rows: Array = []
var _bandit_plan_rows: Array = []
var _views: Array = []


func prepare() -> void:
	super.prepare()
	title = "XANADU · THE OPEN WORLD"
	_views = scene.call("site_pois")
	_plan_rows = _towns_laid()
	_bandit_plan_rows = _bandit_camps_laid()


## party mode's (xanadu/xa_party_mode.gd): the marker is the leader's, a click sends the party
func is_game() -> bool:
	return scene.get("party_mode") != null and bool((scene.get("party_mode") as Node).call("active"))


func route() -> PackedVector2Array:
	return (scene.get("party_mode") as Node).call("map_route") if is_game() else PackedVector2Array()


func click(xz: Vector2, shift: bool, place: Dictionary) -> Dictionary:
	if is_game():
		return {"say": str((scene.get("party_mode") as Node).call("map_go", place.get("p", xz))), "close": false}
	return dev_click(xz, shift, place)


func viewer() -> Array:
	if is_game():
		return (scene.get("party_mode") as Node).call("map_viewer")
	var mp: Node = scene.get("map_pins")
	var cam: Camera3D = scene.get("cam")
	if mp == null or cam == null:
		return []
	var e: Vector3 = mp.call("eye_scene")
	var f := -cam.global_transform.basis.z
	return [Vector2(e.x, e.z), Vector2(f.x, f.z)]


func dots() -> Array:
	return []


func hint() -> String:
	if is_game():
		return "PARTY   Click: send the party there on foot (bandit camps appear as you discover them)   ·   Drag: look about   ·   Wheel: zoom"
	return "DEV   Click: move the camera there (a named place: its view)   ·   Shift+click: drop a pin   ·   Drag: look about   ·   Wheel: zoom"


func places() -> Array:
	var out: Array = []
	if scene != null and scene.has_method("all_map_settlements"):
		var in_party := is_game()
		for s_v: Variant in (scene.call("all_map_settlements", in_party) as Array):
			var s_rec: Dictionary = s_v
			var rnk := clampi(int(s_rec.get("rank", 2)), 0, 3)
			var is_bdt := bool(s_rec.get("is_bandit", false))
			out.append({
				"id": str(s_rec.get("id", "")),
				"p": s_rec["p"],
				"name": str(s_rec["name"]),
				"rank": rnk,
				"col": BANDIT_COL if is_bdt else COLS[rnk],
				"is_bandit": is_bdt,
				"view": s_rec.get("view", {}),
			})
	else:
		var named := {}
		for v_v: Variant in _views:
			var v: Dictionary = v_v
			if not v.has("scene_at"):
				continue
			var full := str(v["label"])
			var kind := full.get_slice(" · ", 0)
			var nm := short_name(full.get_slice(" · ", 1)) if full.contains(" · ") else short_name(full)
			var rank := int(RANKS.get(kind, 3))
			var at: Vector3 = v["scene_at"]
			named[nm] = true
			out.append({"p": Vector2(at.x, at.z), "name": nm, "rank": rank, "col": COLS[rank], "view": v})
	var mp: Node = scene.get("map_pins")
	if mp != null:
		for pn_v: Variant in (mp.get("pins") as Array):
			var s: Array = (pn_v as Dictionary)["scene"]
			out.append({"p": Vector2(float(s[0]), float(s[2])), "name": str((pn_v as Dictionary)["name"]), "rank": 2, "col": PIN, "view": {}})
	return out


func dev_click(xz: Vector2, shift: bool, place: Dictionary) -> Dictionary:
	var mp: Node = scene.get("map_pins")
	if shift:
		if mp == null:
			return {"say": "", "close": false}
		var rec: Dictionary = mp.call("drop_pin", xz.x, xz.y)
		return {"say": "Dropped %s" % str(rec["name"]), "close": false}
	if not (place.get("view", {}) as Dictionary).is_empty():
		scene.call("go_view", place["view"])
	elif mp != null:
		var at: Vector2 = place.get("p", xz)
		mp.call("_on_map_picked", at, false, {})
	else:
		scene.call("jump_to", xz.x, xz.y, 30.0, false)
	return {"say": "", "close": true}


func plans() -> Array:
	if not is_game():
		var all_p := _plan_rows.duplicate()
		for bp_v: Variant in _bandit_plan_rows:
			all_p.append((bp_v as Dictionary)["row"])
		return all_p
	var pm: Node = scene.get("party_mode")
	var out := _plan_rows.duplicate()
	if pm != null:
		for bp_v2: Variant in _bandit_plan_rows:
			var bp: Dictionary = bp_v2
			if bool(pm.call("is_camp_discovered", str(bp["id"]))):
				out.append(bp["row"])
	return out


## every laid town with its frame in the scene: the mounts' own records
func _towns_laid() -> Array:
	var out: Array = []
	for k: String in ["erehwon_mount", "pher_mount", "thalaba_mount", "caves_of_ice_mount", "lightwall_mount", "viridian_mount", "qiblai_mount",
			"gihon_mount", "kirstabal_mount", "landing_mount", "tuatara_mount", "komodo_mount"]:
		var m: Variant = scene.get(k)
		if m is RefCounted and (m as RefCounted).get("laid") is Dictionary and (m as RefCounted).get("xf") is Transform3D \
				and not (((m as RefCounted).get("laid") as Dictionary).get("lots", []) as Array).is_empty():
			out.append(plan_row(k, (m as RefCounted).get("laid"), (m as RefCounted).get("xf")))
	for pair: Array in [["south_sites_mount", "sites", "laid"], ["lower_villages_mount", "villages", "doc"], ["upper_villages_mount", "villages", "doc"]]:
		var m2: Variant = scene.get(pair[0])
		if m2 is RefCounted:
			for S_v: Variant in ((m2 as RefCounted).get(pair[1]) as Array):
				var S: Dictionary = S_v
				if not ((S[pair[2]] as Dictionary).get("lots", []) as Array).is_empty():
					out.append(plan_row(str(S["name"]), S[pair[2]], S["xf"]))
	var psm: Variant = scene.get("placed_sites_mount")
	if psm is RefCounted:
		for PS_v: Variant in ((psm as RefCounted).get("sites") as Array):
			var PS: Dictionary = PS_v
			var prec: Dictionary = PS.get("rec", {})
			if bool(prec.get("hidden", false)):
				continue
			if PS.get("laid") is Dictionary and PS.get("xf") is Transform3D and not ((PS["laid"] as Dictionary).get("lots", []) as Array).is_empty():
				out.append(plan_row(str(PS["name"]), PS["laid"], PS["xf"]))
	var lsm: Variant = scene.get("longsong_mount")
	if lsm is RefCounted and (lsm as RefCounted).has_method("paving"):
		var lp: Dictionary = (lsm as RefCounted).call("paving")
		if not (lp.get("lots", []) as Array).is_empty() and lp.get("xf") is Transform3D:
			out.append(plan_row("Longsong", lp, lp["xf"]))
	var lt: RefCounted = scene.get("lake_towns")
	if lt != null:
		for T_v: Variant in (lt.get("towns") as Array):
			var T: Dictionary = T_v
			out.append(plan_row(str(T["name"]), T["town"], T["xf"]))
	# Theodiga's town and villages stand in the dam's frame
	var anchor: Node3D = scene.get("anchor")
	var dam: Node3D = anchor.get_node_or_null("TheodigaDam") if anchor != null else null
	if dam != null:
		var dx := Transform3D(Basis(Vector3.UP, dam.rotation.y), dam.position)
		for f: String in ["res://data/theodiga/town-laid.json", "res://data/theodiga/villages-laid.json"]:
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(f)) if FileAccess.file_exists(f) else null
			if d is Dictionary and not ((d as Dictionary).get("lots", []) as Array).is_empty():
				out.append(plan_row(f.get_file(), d, dx))
	return out


func _bandit_camps_laid() -> Array:
	var out: Array = []
	var bcm: Variant = scene.get("bandit_camps_mount")
	if bcm is RefCounted:
		for BC_v: Variant in ((bcm as RefCounted).get("camps") as Array):
			var BC: Dictionary = BC_v
			var lots: Array = BC.get("lots", [])
			if not lots.is_empty():
				var at: Vector2 = BC["at"]
				out.append({"id": str(BC["key"]), "row": plan_row(str(BC["key"]), {"lots": lots}, Transform3D(Basis.IDENTITY, Vector3(at.x, 0.0, at.y)))})
	return out
