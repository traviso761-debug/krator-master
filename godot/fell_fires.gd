extends "res://xanadu/xa_scene_base.gd"
## The Fellgang raider bands' fell-fires and sub-camps in Godot (`res://fell_fires.tscn`; kits/tungang/PLAN-FELLBANDS.md, FB6).
## The camps are the records the Tungang sheet draws (`KCAMP.fellBand`, `KCAMP.fellBand.subCamp`, kits/tungang/opt/51s and 91f),
## exported with their ground by `python3 kits/tungang/export_fellfires.py` to `res://data/fellgangs/fellfires.json`, and drawn
## here from the Tungang kit's pack (`python3 tools/kit_pack.py --export-glb tungang --variants 4 --out godot/data/kits`):
## the same record draws the same camp. One camp at a time, on its own ground, centred on the origin:
##   fb-wildcat (Wildcat's Pack, the Cat's Bowl), fb-skalphorn (the Hornbairns, the Neck), fb-kraghoul (the Crag Drove, the Notch),
##   and the seven sub-camp legs (fb-wildcat:sledge-road ...), each hidden behind its ridge from its road.
##
##   <godot> --path godot res://fell_fires.tscn -- --camp=<id>            walk about (the HUD's case list switches camps)
##   ... --camp=<id> --view=<overview|fire|gate|road> --shot=<png>          a still, then quit (take the RTX lane)
## A lot's variant is folded into the pack's four (v % 4): the page draws v from a hash, the pack holds 0-3.

const DATA := "res://data/fellgangs/fellfires.json"
const MANIFEST := "res://data/kits/kits-manifest.json"
const VARIANTS := 4
const KIT := "tungang"

var doc: Dictionary = {}
var camps := {}
var order: Array = []
var current_id := "fb-wildcat"
var cur: Dictionary = {}
var dims := {}
var _origin := Vector2.ZERO
var _g: Dictionary = {}
var _gh := PackedFloat32Array()
var _cli_camp := ""
var _cli_view := ""


## the page's ground under a point of the sheet: bilinear on the export's grid g (h row-major in z), held at its edge
static func grid_h(g: Dictionary, H: PackedFloat32Array, x: float, z: float) -> float:
	if g.is_empty() or H.is_empty():
		return 0.0
	var st := float(g["step"])
	var nx := int(g["nx"])
	var nz := int(g["nz"])
	var u := clampf((x - float(g["x0"])) / st, 0.0, nx - 1.001)
	var v := clampf((z - float(g["z0"])) / st, 0.0, nz - 1.001)
	var i := int(u)
	var j := int(v)
	var fu := u - i
	var fv := v - j
	var a := lerpf(H[j * nx + i], H[j * nx + i + 1], fu)
	var b := lerpf(H[(j + 1) * nx + i], H[(j + 1) * nx + i + 1], fu)
	return lerpf(a, b, fv)


## the camp's ground: the grid with every pitch dug level, as the page digs it (kits/tungang/opt/91f-ff-sheet.js FG_FF.padded):
## inside a lot's seating box (sw x sd, 0.3 m round it) the lot's floor, blended back to the grid over 2 m. On the grid's own
## 2.5 m (1.25 m) sampling a slope would otherwise rise into a pitch's uphill edge. Lots in the sheet's frame.
static func ground_at(g: Dictionary, H: PackedFloat32Array, lots: Array, x: float, z: float) -> float:
	var base := grid_h(g, H, x, z)
	var best_e := INF
	var best_y := 0.0
	for lv: Variant in lots:
		var l: Dictionary = lv
		var dx := x - float(l["x"])
		var dz := z - float(l["z"])
		if absf(dx) > 40.0 or absf(dz) > 40.0:
			continue
		var ry := float(l.get("ry", 0.0))
		var co := cos(ry)
		var si := sin(ry)
		var lx := dx * co - dz * si
		var lz := dx * si + dz * co
		var e := maxf(absf(lx) - float(l.get("sw", 4.0)) * 0.5 - 0.3, absf(lz) - float(l.get("sd", 4.0)) * 0.5 - 0.3)
		if e < 2.0 and e < best_e:
			best_e = e
			best_y = float(l["y"])
	if best_e == INF:
		return base
	if best_e <= 0.0:
		return best_y
	var t := best_e / 2.0
	return best_y + (base - best_y) * t * t * (3.0 - 2.0 * t)


## the scene's ground: the camp's frame (origin at the camp's centre)
func _camp_h(x: float, z: float) -> float:
	return ground_at(_g, _gh, cur.get("lots", []), x + _origin.x, z + _origin.y)


## pressure from height (the scale model's rule of thumb: 0.6 atm at 4,240 m)
static func pressure_at(m: float) -> float:
	return exp(-maxf(m, -2000.0) / 8400.0)


## the camp's lots in the scene's frame, as KratorMultikitCity takes them
static func lots_of(c: Dictionary, origin: Vector2, d: Dictionary) -> Array:
	var out: Array = []
	for lv: Variant in (c.get("lots", []) as Array):
		var l: Dictionary = lv
		var key := str(l["key"])
		var B: Dictionary = d.get(key, {})
		out.append({"kit": KIT, "key": key, "v": int(l.get("v", 0)) % maxi(1, int(B.get("variants", VARIANTS))), "id": str(l.get("id", "")),
			"x": float(l["x"]) - origin.x, "y": float(l["y"]), "z": float(l["z"]) - origin.y, "ry": float(l.get("ry", 0.0)),
			"w": float(B.get("w", 6.0)), "d": float(B.get("d", 6.0)), "h": float(B.get("h", 4.0)), "slot": str(l.get("slot", ""))})
	return out


func _read() -> void:
	var raw: Variant = KData.read_json(DATA)
	if not (raw is Dictionary):
		push_error("fell_fires: no export at %s (python3 kits/tungang/export_fellfires.py)" % DATA)
		return
	doc = raw
	for cv: Variant in (doc.get("camps", []) as Array):
		var c: Dictionary = cv
		camps[str(c["id"])] = c
		order.append(str(c["id"]))
	var m: Variant = KData.read_json(MANIFEST)
	if m is Dictionary:
		var P: Variant = (((m as Dictionary).get("kits", {}) as Dictionary).get(KIT, {}) as Dictionary).get("pieces", {})
		if P is Dictionary:
			dims = P


func _ready() -> void:
	_parse_base_cli()
	for a: String in (OS.get_cmdline_args() + OS.get_cmdline_user_args()):
		if a.begins_with("--camp="):
			_cli_camp = a.trim_prefix("--camp=")
		elif a.begins_with("--view="):
			_cli_view = a.trim_prefix("--view=")
	_read()
	if camps.is_empty():
		return
	if camps.has(_cli_camp):
		current_id = _cli_camp
	cur = camps[current_id]
	var px: Array = cur.get("px", [432, 1428])
	_setup_sky_and_roots(Vector2(float(px[0]), float(px[1])), pressure_at(float(cur.get("m", 3000.0))), 10.4, 300.0)
	_setup_player_and_camera()
	_load_camp(current_id)
	var cases: Array = []
	for id: String in order:
		var c: Dictionary = camps[id]
		var label := "%s: %s" % [str(c["band"]), str(c["name"])] if str(c["kind"]) == "fellfire" else "%s: the %s leg" % [str(c["band"]), str(c["name"])]
		cases.append({"path": id, "label": label})
	_setup_standard_hud(_make_pois(), cases, current_id)
	if ui.has_signal("case_selected"):
		ui.case_selected.connect(func(cid: String) -> void:
			if camps.has(cid) and cid != current_id:
				_load_camp(cid)
				ui.set_custom_pois(_make_pois())
		)
	var view := _view(_cli_view)
	if not view.is_empty() and not _cli_has_eye:
		_cli_has_eye = true
		_cli_eye = view["eye"]
		_cli_at = view["target"]
	_apply_cli_view_or_batch(Vector2(0.0, 0.0), 0.0)


func _load_camp(id: String) -> void:
	current_id = id
	cur = camps[id]
	_clear_world_children()
	stats = {"kit_lots": 0, "massing_lots": 0, "box_colliders": 0, "trimesh_colliders": 0}
	_g = cur["ground"] if cur.has("ground") else (doc.get("field", {}) as Dictionary).get("ground", {})
	_gh = PackedFloat32Array(_g.get("h", []))
	var b: Array = cur.get("box", [0, 0, 0, 0])
	_origin = Vector2((float(b[0]) + float(b[1])) * 0.5, (float(b[2]) + float(b[3])) * 0.5)
	var px: Array = cur.get("px", [432, 1428])
	if sky != null:
		sky.site_px = Vector2(float(px[0]), float(px[1]))
		sky.pressure = pressure_at(float(cur.get("m", 3000.0)))
		sky._constants()
		sky._update()
	var span := maxf(float(b[1]) - float(b[0]), float(b[3]) - float(b[2]))
	var n := int(ceil(span / 2.5)) + 1
	build_heightfield_terrain(n, 2.5, Callable(self, "_camp_h"), "riftrim", -99999.0, {"verdure": 0.18, "desert_variety": 0.3,
		"ground_tint": Vector3(0.66, 0.66, 0.58)})
	var t0 := Time.get_ticks_msec()
	var lots := lots_of(cur, _origin, dims)
	place_multidir_kit_lots({KIT: "res://data/kits"}, lots, "FellFire")
	stats["lots"] = lots.size()
	print("fell_fires: %s, %d lots drawn (%d from the pack, %d as massing boxes) in %d ms" % [id, lots.size(), int(stats.get("kit_lots", 0)),
		int(stats.get("massing_lots", 0)), Time.get_ticks_msec() - t0])


## a named eye on the camp: the overview, the fire, the gate, the road (a sub-camp's)
func _view(name: String) -> Dictionary:
	if name == "":
		return {}
	var lots := lots_of(cur, _origin, dims)
	var find := func(pred: Callable) -> Dictionary:
		for L: Dictionary in lots:
			if pred.call(L):
				return L
		return {}
	var c := Vector3(0.0, _camp_h(0.0, 0.0), 0.0)
	match name:
		"fire":
			var f: Dictionary = find.call(func(L: Dictionary) -> bool: return str(L["key"]) == "fg-ff-fire")
			if not f.is_empty():
				var p := Vector3(float(f["x"]), float(f["y"]), float(f["z"]))
				return {"eye": p + Vector3(10.0, 4.0, 12.0), "target": p + Vector3(0.0, 1.4, 0.0)}
		"gate":
			var g: Dictionary = find.call(func(L: Dictionary) -> bool: return str(L["key"]) == "fg-ff-gate" or str(L["key"]) == "fg-ff-featherpost")
			if not g.is_empty():
				var q := Vector3(float(g["x"]), float(g["y"]), float(g["z"]))
				var out := Vector3(q.x, 0.0, q.z).normalized() * 18.0 if Vector2(q.x, q.z).length() > 1.0 else Vector3(0.0, 0.0, 18.0)
				return {"eye": q + out + Vector3(0.0, 5.0, 0.0), "target": q + Vector3(0.0, 2.5, 0.0)}
		"road":
			return {"eye": Vector3(-30.0, _camp_h(0.0, 110.0) + 26.0, 125.0), "target": Vector3(0.0, _camp_h(0.0, 0.0) + 2.0, 0.0)}
	var R := 0.0
	for L: Dictionary in lots:
		R = maxf(R, Vector2(float(L["x"]), float(L["z"])).length())
	return {"eye": c + Vector3(-R * 0.9, R * 0.55 + 25.0, R * 1.1 + 20.0), "target": c + Vector3(0.0, 2.0, 0.0)}


func _make_pois() -> Array:
	var pois: Array = []
	for nm: String in ["overview", "fire", "gate", "road"]:
		if nm == "road" and str(cur.get("kind", "")) != "sub":
			continue
		if nm == "fire" and str(cur.get("kind", "")) == "sub":
			continue
		var v := _view(nm)
		if not v.is_empty():
			pois.append({"label": nm.capitalize(), "eye": v["eye"], "target": v["target"]})
	pois.append({"label": "Walk the camp", "walk": true, "walk_pos": Vector3(0.0, 0.0, 0.0), "yaw_deg": 0.0})
	return pois


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)


func _process(dt: float) -> void:
	var c: Dictionary = cur
	var extra := "%s · %d lots" % [str(c.get("name", "")), int(stats.get("lots", 0))]
	if str(c.get("kind", "")) == "fellfire":
		extra += " · fell-fire, %s m" % str(c.get("m", ""))
	else:
		extra += " · sub-camp leg"
	_tick_shots_and_cam(dt, "FELL-FIRES · the Fellgang raider bands", extra)
