extends RefCounted
## The guild halls and mercenary halls of three kits, lit (`res://guild_halls.tscn`; core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md
## step H5). A street a kit: Xanadu, the Iziz Vernacular (the Watch and the Reliquary in their Ancient shells), the Iron Republic.
## Each hall stands as its kit's halls page has it: its body solid, and beside it the same hall cut at the ground storey and at
## the upper one (that storey's rooms opened, walls a metre high), every gate facing the street (+z).
## Everything comes from the exports of core/hall/tools/godot_halls.py --packs:
##   data/halls/kits/<kit>-halls.glb      the bodies and the cuts: a proto '<def key>~<tag>#0' a view (the drawer's own stand-ins in it)
##   data/halls/props/catalog-props.glb   the catalog pieces the layouts place (bunks, strongboxes, racks, counters, desks...)
##   data/halls/halls.json                each hall's record: its rooms, ranges, gate; each view's pieces and lights
##
## Lighting: the cut storeys are open to the sky, so their lamps and hearths shine on layer 1 with the sun (KratorTempleLights,
## indoor_layer 1); a body's gate lanterns burn by night. Nothing is lit that a record does not name: the kit pack's generic room
## lights are off (KratorMultikitCity.enable_lighting), as the grand chapels' are. `update()` runs the rigs from the sky's clock.
## Colliders: a body's ranges as boxes (the gate's way through the front range left open), a cut's upper storey stands on its
## ground storey's boxes, and a piece standing on a floor is a box.

const TempleLights := preload("res://krator/temple_lights.gd")

const DATA := "res://data/halls"
const COL := "catalog-props"
const VIEW_GAP := 8.0      # between a hall's body and its cuts
const HALL_GAP := 22.0     # between two halls along a street
const STREET_GAP := 36.0   # between two streets (the street the front of the halls face)

var doc: Dictionary = {}
var halls: Array = []        # {id, label, kit, rec, street, views: [{cut, origin, proto, rig, bounds}]}
var streets: Array = []      # {kit, name, z (the street's line: every gate on it), x0, x1}
var window_mats: Array = []  # the bodies' window panes: dark glass by day, the lamps' glow by night
var stats := {"halls": 0, "views": 0, "protos": 0, "missing_protos": [], "pieces": 0, "missing": [], "lights": 0, "flames": 0, "colliders": 0, "error": ""}


func build(host: Node3D) -> void:
	var d: Variant = KData.read_json(DATA + "/halls.json")
	if not (d is Dictionary):
		stats["error"] = "halls.json not read"
		return
	doc = d
	var town_root: Node3D = host.get("town_root")
	var body: StaticBody3D = host.get("static_body")
	_lay_out()

	# ---- the bodies and the cuts, as kit lots: one city a kit pack, its generic room lights off
	var by_kit := {}
	for h_v: Variant in halls:
		var h: Dictionary = h_v
		for v_v: Variant in (h["views"] as Array):
			var v: Dictionary = v_v
			var o: Vector3 = v["origin"]
			var b: Array = (h["rec"] as Dictionary)["bounds"]
			if not by_kit.has(h["kit"]):
				by_kit[h["kit"]] = []
			(by_kit[h["kit"]] as Array).append({"id": "%s_%s" % [str(h["rec"]["key"]), str(v["cut"]) if v["cut"] != null else "solid"], "tag": str(v["proto"]),
				"kit": h["kit"], "key": str(v["proto"]), "v": 0, "x": o.x, "y": 0.0, "z": o.z, "ry": 0.0,
				"w": float(b[1]) - float(b[0]), "d": float(b[3]) - float(b[2]), "h": 12.0})
	for kid: String in by_kit.keys():
		var city := KratorMultikitCity.new(DATA + "/kits", kid)
		city.enable_lighting = false
		for L_v: Variant in (by_kit[kid] as Array):
			city.only_protos["%s:%s#0" % [kid, str((L_v as Dictionary)["key"])]] = true
		if not city.ensure_kit(kid):
			stats["error"] = "the kit pack did not load: %s/kits/%s.glb" % [DATA, kid]
			return
		for L_v: Variant in (by_kit[kid] as Array):
			var pid := "%s:%s#0" % [kid, str((L_v as Dictionary)["key"])]
			if city.protos.has(pid):
				stats["protos"] += 1
			else:
				(stats["missing_protos"] as Array).append(pid)
		var root := city.build_plan({"lots": by_kit[kid]}, {})
		root.name = "Halls_" + kid.validate_node_name()
		town_root.add_child(root)
		_collect_windows(root)

	# ---- the catalog pieces, the lights and the colliders, a view at a time
	var loader := KratorVehiclesLoader.new(DATA + "/props")
	for k_v: Variant in (doc.get("keys", []) as Array):
		loader.only_protos["%s:%s#0" % [COL, str(k_v)]] = true
	var have_props := loader.ensure_collection(COL)
	if not have_props and not (doc.get("keys", []) as Array).is_empty():
		stats["error"] = "the props pack did not load"
	for h_v: Variant in halls:
		var h: Dictionary = h_v
		var rec: Dictionary = h["rec"]
		var b: Array = rec["bounds"]
		for v_v: Variant in (h["views"] as Array):
			var v: Dictionary = v_v
			var vr: Dictionary = v["rec"]
			var o: Vector3 = v["origin"]
			var node := Node3D.new()
			node.name = ("View_%s_%s" % [str(rec["key"]), str(v["cut"]) if v["cut"] != null else "solid"]).validate_node_name()
			node.position = o
			town_root.add_child(node)
			if have_props:
				_add_pieces(host, node, o, loader, vr.get("pieces", []), body)
			var L: Dictionary = vr["lights"]
			var rig := TempleLights.build(node, L, Transform3D.IDENTITY, {"name": "Lights", "indoor_layer": 1,
				"bounds": AABB(Vector3(float(b[0]), 0.0, float(b[2])), Vector3(float(b[1]) - float(b[0]), 14.0, float(b[3]) - float(b[2])))})
			v["rig"] = rig
			stats["lights"] += (rig["lights"] as Array).size()
			stats["flames"] += int(rig["flames"])
			_add_colliders(host, o, rec, v["cut"], body)
			stats["views"] += 1
		stats["halls"] += 1


## Where each hall stands: a street a kit, its halls along it from west to east (the body, then its cuts), every gate on the
## street's line; the streets one behind the other to the north, each centred on x = 0.
func _lay_out() -> void:
	var z := 0.0
	for k_v: Variant in (doc["kits"] as Array):
		var kid := str((k_v as Dictionary)["id"])
		var mine: Array = []
		var deep := 0.0
		for r_v: Variant in (doc["halls"] as Array):
			var r: Dictionary = r_v
			if str(r["kit"]) == kid:
				mine.append(r)
				var b: Array = r["bounds"]
				deep = maxf(deep, float(b[3]) - float(b[2]))
		if mine.is_empty():
			continue
		var x := 0.0
		var placed: Array = []
		for r_v: Variant in mine:
			var r: Dictionary = r_v
			var b: Array = r["bounds"]
			var w := float(b[1]) - float(b[0])
			var views: Array = []
			for v_v: Variant in (r["views"] as Array):
				var v: Dictionary = v_v
				views.append({"cut": v["cut"], "proto": str(v["proto"]), "rec": v, "origin": Vector3(x - float(b[0]), 0.0, z - float(b[3]))})
				x += w + VIEW_GAP
			x += HALL_GAP - VIEW_GAP
			placed.append({"id": str(r["id"]), "label": str(r["label"]), "kit": kid, "rec": r, "views": views})
		var shift := -(x - HALL_GAP) * 0.5
		for p_v: Variant in placed:
			for v_v: Variant in ((p_v as Dictionary)["views"] as Array):
				(v_v as Dictionary)["origin"] = ((v_v as Dictionary)["origin"] as Vector3) + Vector3(shift, 0.0, 0.0)
			(p_v as Dictionary)["street"] = streets.size()
			halls.append(p_v)
		streets.append({"kit": kid, "name": str((k_v as Dictionary)["name"]), "z": z, "x0": shift, "x1": shift + x - HALL_GAP})
		z -= deep + STREET_GAP


func _collect_windows(root: Node) -> void:
	for m: Node in root.find_children("*", "GeometryInstance3D", true, false):
		var mesh: Mesh = (m as MultiMeshInstance3D).multimesh.mesh if m is MultiMeshInstance3D and (m as MultiMeshInstance3D).multimesh != null else ((m as MeshInstance3D).mesh if m is MeshInstance3D else null)
		if mesh == null:
			continue
		for si in mesh.get_surface_count():
			var sm: Material = mesh.surface_get_material(si)
			if sm is BaseMaterial3D and (sm as BaseMaterial3D).shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED and (sm as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and not window_mats.has(sm):
				window_mats.append(sm)


## The catalog pieces of a cut's rooms: one MultiMesh a key and surface, in the open air (layer 1), a box for each that stands on
## a floor in the way. y is the piece's own mounting height from the record (KratorFurniture.furnAnchorY).
func _add_pieces(host: Node3D, node: Node3D, origin: Vector3, loader: KratorVehiclesLoader, pieces: Array, body: StaticBody3D) -> void:
	var by_key := {}
	for r_v: Variant in pieces:
		var r: Dictionary = r_v
		var k := str(r["key"])
		if not by_key.has(k):
			by_key[k] = []
		(by_key[k] as Array).append(Transform3D(Basis(Vector3.UP, float(r.get("ry", 0.0))), Vector3(float(r["x"]), float(r["y"]), float(r["z"]))))
	for k: String in by_key.keys():
		var P: Dictionary = loader.get_proto(COL, k, 0)
		if P.is_empty():
			if not (stats["missing"] as Array).has(k):
				(stats["missing"] as Array).append(k)
			continue
		var xfs: Array = by_key[k]
		var si := 0
		for s_v: Variant in (P["surfaces"] as Array):
			var am: ArrayMesh = (s_v as Dictionary)["array_mesh"]
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = am
			mm.instance_count = xfs.size()
			for i in range(xfs.size()):
				mm.set_instance_transform(i, xfs[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = ("%s_s%d" % [k, si]).validate_node_name()
			mmi.multimesh = mm
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mmi.visibility_range_end = 220.0
			node.add_child(mmi)
			si += 1
		stats["pieces"] += xfs.size()
		var m: Dictionary = P["meta"]
		var sz := Vector3(maxf(0.2, float(m.get("w", 1.0))), float(m.get("h", 1.0)), maxf(0.2, float(m.get("d", 1.0))))
		if sz.y < 0.45:
			continue
		for xf_v: Variant in xfs:
			var xf: Transform3D = xf_v
			host.call("add_box_collider", origin + xf.origin + Vector3(0.0, sz.y * 0.5, 0.0), sz, xf.basis.get_euler().y, body)
			stats["colliders"] += 1


## A body: every range a box to its top, the front range's box parted at the gate so its way through stays open. An upper cut:
## its ground storey's ranges (to the first floor) to stand on. A ground cut: open (its walls are a metre high).
func _add_colliders(host: Node3D, o: Vector3, rec: Dictionary, cut: Variant, body: StaticBody3D) -> void:
	if cut != null and str(cut) == "ground":
		return
	var g: Variant = rec.get("gate", null)
	for r_v: Variant in (rec.get("ranges", []) as Array):
		var r: Dictionary = r_v
		var x0 := float(r["x0"])
		var x1 := float(r["x1"])
		var z0 := float(r["z0"])
		var z1 := float(r["z1"])
		var top := float(r["h"]) if cut == null else float(r.get("h0", r["h"]))
		var spans: Array = [[x0, x1]]
		if cut == null and g is Dictionary and absf(float(g["z"]) - z1) < 0.6 and float(g["x0"]) >= x0 - 0.1 and float(g["x1"]) <= x1 + 0.1:
			spans = [[x0, float(g["x0"])], [float(g["x1"]), x1]]
			var gh := float(rec.get("plinth", 0.0)) + float(g["h"])
			if top > gh + 0.2:   # the range over the gate's way
				_box(host, o, Vector3((float(g["x0"]) + float(g["x1"])) * 0.5, (gh + top) * 0.5, (z0 + z1) * 0.5), Vector3(float(g["x1"]) - float(g["x0"]), top - gh, z1 - z0), body)
		for s_v: Variant in spans:
			var s: Array = s_v
			if float(s[1]) - float(s[0]) > 0.05:
				_box(host, o, Vector3((float(s[0]) + float(s[1])) * 0.5, top * 0.5, (z0 + z1) * 0.5), Vector3(float(s[1]) - float(s[0]), top, z1 - z0), body)


func _box(host: Node3D, o: Vector3, c: Vector3, sz: Vector3, body: StaticBody3D) -> void:
	host.call("add_box_collider", o + c, sz, 0.0, body)
	stats["colliders"] += 1


func update(sun_alt_rad: float, hour: float, t: float, cam_pos: Vector3) -> Dictionary:
	var on := 0
	var lamps := 0
	var last := {"day": 0.0, "night": 0.0, "noon": 0.0}
	for h_v: Variant in halls:
		for v_v: Variant in ((h_v as Dictionary)["views"] as Array):
			var v: Dictionary = v_v
			if not v.has("rig"):
				continue
			var r: Dictionary = TempleLights.update(v["rig"], sun_alt_rad, hour, t, cam_pos)
			on += int(r["active"])
			lamps += int(r["lamps"])
			last = r
	# a body's pane from the street: grey glass by day, by night the glow of the lamps behind it
	var wn := float(last["night"])
	var wcol := Color(0.16, 0.18, 0.21).lerp(Color(1.0, 0.70, 0.36) * 0.62, wn)
	for w_v: Variant in window_mats:
		var wm := w_v as BaseMaterial3D
		wm.albedo_color = Color(wcol.r, wcol.g, wcol.b, 0.95)
		wm.emission_enabled = false
	return {"lights_on": on, "lamps_on": lamps, "day": float(last["day"]), "night": float(last["night"]), "noon": float(last["noon"])}


## a hall by the start of its key or its owner ('goldsmiths', 'iziz-watch', 'MC-01', 'xa_hall_great'), or {}
func find(name: String) -> Dictionary:
	for h_v: Variant in halls:
		var h: Dictionary = h_v
		var rec: Dictionary = h["rec"]
		if str(rec["owner"]) == name or str(rec["key"]) == name or str(rec["id"]).begins_with(name):
			return h
	return {}
