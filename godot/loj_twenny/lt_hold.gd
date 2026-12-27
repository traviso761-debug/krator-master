extends RefCounted
## Loj Twenny's hold drawn in Godot (godot/loj_twenny/PLAN.md section 2) from what the page exported
## (godot/tools/export_loj_twenny_godot.py -> res://data/loj_twenny/): the page's plan, not a new layout.
##   the rock       one KCAVERN (krator/kcavern.gd reads the page's bake: station 3's void and the hold's rooms and ways)
##   the station    the Line's own drawing (station.glb: lining, way, works; the hold's ways' paint bands and lamp housings)
##   the trains     the kept train at the island (static), the branch shuttle (the segment's train: moved by the sim's
##                  timetable), the trolley (each cart's drawn body)
##   the defs       the Tungang kit pack (data/kits/tungang.glb) through KratorMultikitCity, each at its front's foot
##   the furniture  the catalog's Tungang pieces TG.tg.draw laid (catalog-props.glb through KratorVehiclesLoader) at 0.94,
##                  one MultiMesh a piece a 40 m cell, a box collider a piece
##   the light      the ways' lamps and every KCAVELIGHT record as an OmniLight3D (no sky: all underground)
##   the colliders  the walk floors (rect, poly, strip) and blocks as volumetric boxes; the cavern's tubes and shaft
## Every record stays readable (`hold`: the exported document) so the sim takes its places, beds, seats and containers
## from the same pieces that are drawn.

const DATA := "res://data/loj_twenny/"
const COL := "catalog-props"
const CELL_M := 40.0
const KIT := "tungang"
const KCavernScript := preload("res://krator/kcavern.gd")
const LtGoods := preload("res://loj_twenny/lt_goods.gd")
const LtStairs := preload("res://loj_twenny/lt_stairs.gd")   # the hold's own stairs at the mezzanines' north ends
const MAT := "tungang_common_mat_bed"   # a child's bed on the family's floor
const MATS_MAX := 2
## the vehicle groups the page drew (hold.json "vehicles", by index in its scene): the shuttle at the stop is the segment's
## train; the train running through on track 3 is left out (it never stops: the page draws it passing)
const SHUTTLE_RE := "branch shuttle"
const THROUGH_X := -1.0           # the through train runs west of the island (x < this); the kept train stands east of it

var hold: Dictionary = {}
var root: Node3D = null
var cavern: Node3D = null
var station: Node3D = null
var shuttle: Node3D = null        # the segment's train (its cars), moved by the host from the sim's train state
var shuttle_home := Vector3.ZERO  # where the page drew it (at the stop)
var trolley_mesh: Array = []      # [[Mesh, Transform3D local]] the trolley's parts, centred on its own origin
var city: KratorMultikitCity = null
var loader: KratorVehiclesLoader = null
var furniture: Array = []         # [{key, x, y, z, ry, s, v, site, w, d, h}] every piece drawn, its catalog size
var lights: Array = []            # OmniLight3D
var stats := {"sites": 0, "kit_lots": 0, "pieces": 0, "missing": [], "lights": 0, "floors": 0, "colliders": 0,
	"rock_chunks": 0, "station_meshes": 0, "vehicle_meshes": 0, "ms": {}}


func load_hold() -> bool:
	var txt := FileAccess.get_file_as_string(DATA + "hold.json")
	var d: Variant = JSON.parse_string(txt)
	if not (d is Dictionary):
		return false
	hold = d
	LtStairs.splice(hold)
	return true


func build(parent: Node3D, o: Dictionary = {}) -> Node3D:
	if hold.is_empty() and not load_hold():
		push_error("lt_hold: no res://data/loj_twenny/hold.json")
		return null
	root = Node3D.new()
	root.name = "LojTwenny"
	parent.add_child(root)
	var t := Time.get_ticks_msec()
	_build_rock()
	stats["ms"]["rock"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	_build_station()
	stats["hold_stairs"] = LtStairs.build(root, station, hold)
	_build_vehicles()
	stats["ms"]["station"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	if bool(o.get("kit", true)):
		_build_defs()
	stats["ms"]["defs"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	if bool(o.get("furniture", true)):
		_build_furniture()
	stats["ms"]["furniture"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	_build_lights(bool(o.get("lights", true)))
	_build_colliders()
	stats["ms"]["lights_colliders"] = Time.get_ticks_msec() - t
	return root


# ---------------------------------------------------------------------------------------------------------------- rock
func _build_rock() -> void:
	cavern = KCavernScript.new()
	cavern.name = "Rock"
	root.add_child(cavern)
	if cavern.call("build_from_files", DATA + "rock.json", 0.0):
		stats["rock_chunks"] = int((cavern.get("stats") as Dictionary).get("chunks", 0))
		# underground through and through: no sun, the eye's own lamp off (the hold's lamps light the rock)
		var m: ShaderMaterial = cavern.get("mat_cavern")
		if m != null:
			m.set_shader_parameter("sun_col", Vector3.ZERO)
			m.set_shader_parameter("headlamp", 0.0)


# ---------------------------------------------------------------------------------------------------------------- station
func _load_glb(file: String) -> Node:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(ProjectSettings.globalize_path(DATA + file), st) != OK:
		push_warning("lt_hold: cannot read %s" % file)
		return null
	var sc := doc.generate_scene(st)
	_vertex_colours(sc)
	return sc


## the page draws its Line and its trains in vertex colours over the library's textures (three's vertexColors: the hut's
## green plate, the crates, the dark steel, the paint), and its export carries them as COLOR_0; Godot's runtime glTF
## loader leaves vertex_color_use_as_albedo off, so every surface came out its bare texture (the hut and crates white).
## The colours are linear, as glTF has them.
func _vertex_colours(sc: Node) -> void:
	var done := {}
	for mi_v: Node in sc.find_children("*", "MeshInstance3D", true, false):
		var m := (mi_v as MeshInstance3D).mesh
		if m == null:
			continue
		for i in m.get_surface_count():
			var mat := m.surface_get_material(i) as BaseMaterial3D
			if mat == null or done.has(mat):
				continue
			var a := m.surface_get_arrays(i)
			if a[Mesh.ARRAY_COLOR] == null or (a[Mesh.ARRAY_COLOR] as PackedColorArray).is_empty():
				continue
			mat.vertex_color_use_as_albedo = true
			mat.vertex_color_is_srgb = false
			done[mat] = true
			stats["vcol_materials"] = int(stats.get("vcol_materials", 0)) + 1


func _build_station() -> void:
	var sc := _load_glb("station.glb")
	if sc == null:
		return
	station = Node3D.new()
	station.name = "Station"
	root.add_child(station)
	station.add_child(sc)
	for mi: Node in sc.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stats["station_meshes"] += 1


func _veh_index(n: Node) -> int:
	var nm := str(n.name)
	if not nm.begins_with("veh"):
		return -1
	return int(nm.substr(3, nm.find("__") - 3))


func _build_vehicles() -> void:
	var sc := _load_glb("vehicles.glb")
	if sc == null:
		return
	var by_i := {}
	for v_v: Variant in (hold.get("vehicles", []) as Array):
		by_i[int((v_v as Dictionary)["i"])] = v_v
	var kept := Node3D.new()
	kept.name = "KeptTrain"
	root.add_child(kept)
	shuttle = Node3D.new()
	shuttle.name = "Shuttle"
	root.add_child(shuttle)
	var tro_c := Vector3.ZERO
	for v_v: Variant in by_i.values():
		var v: Dictionary = v_v
		if str(v["name"]).contains("tg_trolley"):
			tro_c = Vector3(float(v["x"]), float(v["y"]), float(v["z"]))
		if str(v["name"]).contains(SHUTTLE_RE) and int(v["i"]) == 8:
			shuttle_home = Vector3(float(v["x"]), float(v["y"]), float(v["z"]))
	for mi_v: Node in sc.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = mi_v
		var i := _veh_index(mi)
		if i < 0 and mi.get_parent() != null:
			i = _veh_index(mi.get_parent())
		if not by_i.has(i):
			continue
		var v2: Dictionary = by_i[i]
		var nm := str(v2["name"])
		var xf := mi.global_transform if mi.is_inside_tree() else _world_xf(mi)
		if nm.contains("tg_trolley"):
			trolley_mesh.append([mi.mesh, Transform3D(xf.basis, xf.origin - tro_c)])
			continue
		if nm.begins_with("vehicle:") and float(v2["x"]) < THROUGH_X:
			continue
		var copy := MeshInstance3D.new()
		copy.mesh = mi.mesh
		copy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if nm.contains(SHUTTLE_RE):
			copy.transform = Transform3D(xf.basis, xf.origin - shuttle_home)
			shuttle.add_child(copy)
		else:
			copy.transform = xf
			kept.add_child(copy)
		stats["vehicle_meshes"] += 1
	shuttle.position = shuttle_home
	sc.free()


func _world_xf(n: Node) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var p: Node = n
	while p != null and p is Node3D:
		xf = (p as Node3D).transform * xf
		p = p.get_parent()
	return xf


## a trolley's drawn body (the cart a haulier pushes) as a Node3D of its parts
func make_trolley() -> Node3D:
	var n := Node3D.new()
	n.name = "Trolley"
	for part: Array in trolley_mesh:
		var mi := MeshInstance3D.new()
		mi.mesh = part[0]
		mi.transform = part[1]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
	return n


# ---------------------------------------------------------------------------------------------------------------- defs
func _build_defs() -> void:
	var lots: Array = []
	for s_v: Variant in (hold["sites"] as Array):
		var s: Dictionary = s_v
		lots.append({"id": s["id"], "kit": KIT, "key": s["key"], "v": 0, "x": s["x"], "y": s["y"], "z": s["z"], "ry": s["ry"]})
		stats["sites"] += 1
	city = KratorMultikitCity.new("res://data/kits", KIT)
	for L_v: Variant in lots:
		city.only_protos["%s:%s#0" % [KIT, str((L_v as Dictionary)["key"])]] = true
	if not city.ensure_kit(KIT):
		push_warning("lt_hold: the tungang pack is missing (data/kits/tungang.glb): the defs are not drawn")
		return
	var cr := city.build_plan({"lots": lots})
	cr.name = "Defs"
	root.add_child(cr)
	var rep: Dictionary = cr.get_meta("report", {})
	stats["kit_lots"] = int(rep.get("standing_lots", 0)) - int(rep.get("massing_lots", 0))
	stats["massing_lots"] = int(rep.get("massing_lots", 0))


# ---------------------------------------------------------------------------------------------------------------- furniture
func _build_furniture() -> void:
	for s_v: Variant in (hold["sites"] as Array):
		var s: Dictionary = s_v
		for f_v: Variant in (s.get("furniture", []) as Array):
			var f: Dictionary = (f_v as Dictionary).duplicate()
			f["site"] = s["id"]
			furniture.append(f)
	# the stand-in places' store pieces (lt_goods.gd LAID: the stores, the stop, the market, the shop, the vein, the shaft's
	# foot), drawn as the page's own furniture is, at the Tungangs' 0.94
	for pid: String in LtGoods.LAID.keys():
		for r_v: Variant in (LtGoods.LAID[pid] as Array):
			var r: Array = r_v
			furniture.append({"key": r[0], "x": r[1], "y": r[2], "z": r[3], "ry": r[4], "s": 0.94, "site": pid, "laid": true})
	loader = KratorVehiclesLoader.new("res://data/vehicles")
	for f: Dictionary in furniture:
		loader.only_protos["%s:%s#%d" % [COL, str(f["key"]), int(f.get("v", 0))]] = true
		loader.only_protos["%s:%s#0" % [COL, str(f["key"])]] = true
	loader.only_protos["%s:%s#0" % [COL, MAT]] = true
	if not loader.ensure_collection(COL):
		push_warning("lt_hold: catalog-props not loaded: no furniture")
		return
	_lay_mats()
	var fr := Node3D.new()
	fr.name = "Furniture"
	root.add_child(fr)
	var body := StaticBody3D.new()
	body.name = "FurnitureColliders"
	fr.add_child(body)
	var by_piece := {}
	for f: Dictionary in furniture:
		var v := int(f.get("v", 0))
		var P: Dictionary = loader.get_proto(COL, str(f["key"]), v)
		if P.is_empty():
			v = 0
			P = loader.get_proto(COL, str(f["key"]), 0)
		if P.is_empty():
			if not (stats["missing"] as Array).has(f["key"]):
				(stats["missing"] as Array).append(f["key"])
			continue
		var m: Dictionary = P["meta"]
		var sc := float(f.get("s", 1.0))
		f["w"] = float(m.get("w", 1.0)) * sc
		f["d"] = float(m.get("d", 1.0)) * sc
		f["h"] = float(m.get("h", 1.0)) * sc
		var gk := "%s#%d@%d,%d" % [str(f["key"]), v, int(floor(float(f["x"]) / CELL_M)), int(floor(float(f["z"]) / CELL_M))]
		if not by_piece.has(gk):
			by_piece[gk] = []
		var xf := Transform3D(Basis(Vector3.UP, float(f["ry"])).scaled(Vector3.ONE * sc), Vector3(float(f["x"]), float(f["y"]), float(f["z"])))
		(by_piece[gk] as Array).append(xf)
		# a box a piece, its footprint and height from the catalog's own size (walkers stay out of the furniture)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(maxf(0.2, float(f["w"])), maxf(0.2, float(f["h"])), maxf(0.2, float(f["d"])))
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.UP, float(f["ry"])), xf.origin + Vector3(0.0, bs.size.y * 0.5, 0.0))
		body.add_child(cs)
		stats["colliders"] += 1
		stats["pieces"] += 1
	for gk2: String in by_piece.keys():
		var key := gk2.get_slice("#", 0)
		var v2 := int(gk2.get_slice("#", 1).get_slice("@", 0))
		var P2: Dictionary = loader.get_proto(COL, key, v2)
		var xfs: Array = by_piece[gk2]
		var si := 0
		for s_v: Variant in (P2["surfaces"] as Array):
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = (s_v as Dictionary)["array_mesh"]
			mm.instance_count = xfs.size()
			for i in range(xfs.size()):
				mm.set_instance_transform(i, xfs[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_s%d" % [gk2.validate_node_name(), si]
			mmi.multimesh = mm
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = 80.0
			fr.add_child(mmi)
			si += 1


## the children's mats: the page's homes sleep their grown-ups three turns to a berth, and their children (the JS hold's
## forty) on the Tungangs' own mat bed (tungang_common_mat_bed) laid on the family's floor, as many as the room's free
## floor holds (MATS_MAX), clear of every drawn piece, of the door and of each other, along the room's long side
func _lay_mats() -> void:
	var P: Dictionary = loader.get_proto(COL, MAT, 0)
	if P.is_empty():
		(stats["missing"] as Array).append(MAT)
		return
	var mm: Dictionary = P["meta"]
	var mw := float(mm.get("w", 0.9)) * 0.94
	var md := float(mm.get("d", 1.9)) * 0.94
	var n := 0
	for s_v: Variant in (hold["sites"] as Array):
		var s: Dictionary = s_v
		if not (str(s["key"]) in ["tg-set", "tg-cut"]) or str(s["state"]) == "abandoned":
			continue
		var bb: Dictionary = s.get("bbox", {})
		if bb.is_empty():
			continue
		var obs: Array = []
		for f: Dictionary in furniture:
			if str(f["site"]) != str(s["id"]):
				continue
			var Pf: Dictionary = loader.get_proto(COL, str(f["key"]), int(f.get("v", 0)))
			if Pf.is_empty():
				Pf = loader.get_proto(COL, str(f["key"]), 0)
			var fm: Dictionary = Pf.get("meta", {}) if not Pf.is_empty() else {}
			var sc := float(f.get("s", 1.0))
			obs.append([Vector2(float(f["x"]), float(f["z"])), float(f["ry"]), float(fm.get("w", 1.0)) * sc, float(fm.get("d", 1.0)) * sc])
		for d_v: Variant in (s.get("doors", []) as Array):
			var dr: Dictionary = d_v
			obs.append([Vector2(float(dr["x"]), float(dr["z"])), 0.0, 2.2, 2.2])
		var mn: Array = bb["mn"]
		var mx: Array = bb["mx"]
		var y := float(s["y"])
		var laid := 0
		for ry: float in [float(s["ry"]), float(s["ry"]) + PI * 0.5]:
			var x := float(mn[0]) + 0.5
			while x <= float(mx[0]) - 0.5 and laid < MATS_MAX:
				var z := float(mn[2]) + 0.5
				while z <= float(mx[2]) - 0.5 and laid < MATS_MAX:
					var c := Vector2(x, z)
					if _rect_inside(c, ry, mw, md, bb, 0.15) and not _rect_hits(c, ry, mw, md, obs, 0.2):
						furniture.append({"key": MAT, "x": x, "y": y, "z": z, "ry": ry, "s": 0.94, "site": s["id"], "laid": true, "mat": true})
						obs.append([c, ry, mw, md])
						laid += 1
						n += 1
					z += 0.25
				x += 0.25
	stats["mats"] = n


static func _corners(c: Vector2, ry: float, w: float, d: float) -> Array:
	var u := Vector2(cos(ry), -sin(ry))
	var v := Vector2(sin(ry), cos(ry))
	return [c + u * w * 0.5 + v * d * 0.5, c - u * w * 0.5 + v * d * 0.5, c - u * w * 0.5 - v * d * 0.5, c + u * w * 0.5 - v * d * 0.5]


static func _rect_inside(c: Vector2, ry: float, w: float, d: float, bb: Dictionary, m: float) -> bool:
	for p: Vector2 in _corners(c, ry, w, d):
		if p.x < float(bb["mn"][0]) + m or p.x > float(bb["mx"][0]) - m or p.y < float(bb["mn"][2]) + m or p.y > float(bb["mx"][2]) - m:
			return false
	return true


## two boxes on the floor overlap (separating axes), with a margin round the second
static func _rect_hits(c: Vector2, ry: float, w: float, d: float, obs: Array, m: float) -> bool:
	var A: Array = _corners(c, ry, w, d)
	for o: Array in obs:
		var B: Array = _corners(o[0], float(o[1]), float(o[2]) + 2.0 * m, float(o[3]) + 2.0 * m)
		var sep := false
		for poly: Array in [A, B]:
			for i in range(4):
				var e: Vector2 = (poly[(i + 1) % 4] as Vector2) - (poly[i] as Vector2)
				var ax := Vector2(-e.y, e.x)
				var a0 := INF
				var a1 := -INF
				var b0 := INF
				var b1 := -INF
				for p: Vector2 in A:
					a0 = minf(a0, p.dot(ax))
					a1 = maxf(a1, p.dot(ax))
				for q: Vector2 in B:
					b0 = minf(b0, q.dot(ax))
					b1 = maxf(b1, q.dot(ax))
				if a1 <= b0 or b1 <= a0:
					sep = true
					break
			if sep:
				break
		if not sep:
			return true
	return false


## the furniture of one site, by catalog key words (the sim's beds, seats, containers)
func pieces_of(site_id: String, words: Array) -> Array:
	var out: Array = []
	for f: Dictionary in furniture:
		if str(f["site"]) != site_id:
			continue
		for w: String in words:
			if str(f["key"]).contains(w):
				out.append(f)
				break
	return out


# ---------------------------------------------------------------------------------------------------------------- light
func _colour(c: Variant) -> Color:
	if c is String:
		return Color.html(str(c))
	return Color.hex((int(c) << 8) | 0xff)


func _build_lights(lit: bool) -> void:
	var lr := Node3D.new()
	lr.name = "Lights"
	root.add_child(lr)
	var kinds: Dictionary = hold.get("kinds", {})
	var recs: Array = []
	for l_v: Variant in (hold.get("lights", []) as Array):
		recs.append(l_v)
	for l_v: Variant in (hold.get("lamps", []) as Array):
		var l: Dictionary = (l_v as Dictionary).duplicate()
		var K: Dictionary = kinds.get(str(l["kind"]), {})
		l["colour"] = K.get("colour", "#ffffff")
		l["range"] = K.get("range", 5.0)
		l["intensity"] = K.get("intensity", 0.5)
		recs.append(l)
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		if not lit:
			continue
		var ol := OmniLight3D.new()
		ol.light_color = _colour(r.get("colour", "#ffffff")).srgb_to_linear()
		# KCAVELIGHT's range is the lamp's reach in the page's falloff; Godot's attenuation wants a little more
		ol.omni_range = maxf(2.5, float(r.get("range", 5.0)) * 1.6)
		ol.light_energy = float(r.get("intensity", 0.5)) * 2.6
		ol.omni_attenuation = 1.2
		ol.shadow_enabled = false
		ol.distance_fade_enabled = true
		ol.distance_fade_begin = 90.0
		ol.distance_fade_length = 30.0
		ol.position = Vector3(float(r["x"]), float(r["y"]), float(r["z"]))
		ol.name = str(r.get("id", "lamp")).validate_node_name()
		lr.add_child(ol)
		lights.append(ol)
	stats["lights"] = lights.size()


# ---------------------------------------------------------------------------------------------------------------- colliders
func _box(body: StaticBody3D, c: Vector3, size: Vector3, ry := 0.0) -> void:
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = Transform3D(Basis(Vector3.UP, ry), c)
	body.add_child(cs)
	stats["colliders"] += 1


func _build_colliders() -> void:
	var body := StaticBody3D.new()
	body.name = "WalkFloors"
	root.add_child(body)
	var W: Dictionary = hold.get("walk", {})
	const T := 0.4   # a floor's slab, its top at the walk height
	for f_v: Variant in (W.get("floors", []) as Array):
		var f: Dictionary = f_v
		var k := str(f["kind"])
		if k == "rect":
			var r: Array = f["rect"]
			var y := float(f["y"])
			_box(body, Vector3((float(r[0]) + float(r[1])) * 0.5, y - T * 0.5, (float(r[2]) + float(r[3])) * 0.5),
				Vector3(absf(float(r[1]) - float(r[0])), T, absf(float(r[3]) - float(r[2]))))
		elif k == "poly":
			# the page's polys are [x, z, y] rings: a convex slab under them
			var pts: Array = f["pts"]
			var cv := PackedVector3Array()
			for p_v: Variant in pts:
				var p: Array = p_v
				cv.append(Vector3(float(p[0]), float(p[2]), float(p[1])))
				cv.append(Vector3(float(p[0]), float(p[2]) - T, float(p[1])))
			var cs := CollisionShape3D.new()
			var sh := ConvexPolygonShape3D.new()
			sh.points = cv
			cs.shape = sh
			body.add_child(cs)
			stats["colliders"] += 1
		elif k == "strip":
			var a: Array = f["a"]
			var b: Array = f["b"]
			var A := Vector3(float(a[0]), float(a[2]), float(a[1]))
			var B := Vector3(float(b[0]), float(b[2]), float(b[1]))
			var d := B - A
			var L := Vector2(d.x, d.z).length()
			if L < 0.05:
				continue
			# a sloped strip (a stair, a ramp): a box along it, tilted to its rise
			var yaw := atan2(d.x, d.z)
			var pitch := -atan2(d.y, L)
			var bas := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
			var cs2 := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(float(f["w"]), T, d.length())
			cs2.shape = bs
			cs2.transform = Transform3D(bas, (A + B) * 0.5 - bas.y * T * 0.5)
			body.add_child(cs2)
			stats["colliders"] += 1
		stats["floors"] += 1
	for b_v: Variant in (W.get("blocks", []) as Array):
		var bx: Array = (b_v as Dictionary)["box"]
		_box(body, Vector3((float(bx[0]) + float(bx[1])) * 0.5, (float(bx[4]) + float(bx[5])) * 0.5, (float(bx[2]) + float(bx[3])) * 0.5),
			Vector3(absf(float(bx[1]) - float(bx[0])), absf(float(bx[5]) - float(bx[4])), absf(float(bx[3]) - float(bx[2]))))


## the floor height under (x, z) nearest to y (the walk floors: the decks overlap in plan)
func floor_y(x: float, z: float, near_y: float) -> float:
	var best := near_y
	var bd := INF
	var W: Dictionary = hold.get("walk", {})
	for f_v: Variant in (W.get("floors", []) as Array):
		var f: Dictionary = f_v
		if str(f["kind"]) != "rect":
			continue
		var r: Array = f["rect"]
		if x < float(r[0]) or x > float(r[1]) or z < float(r[2]) or z > float(r[3]):
			continue
		var y := float(f["y"])
		if absf(y - near_y) < bd:
			bd = absf(y - near_y)
			best = y
	return best
