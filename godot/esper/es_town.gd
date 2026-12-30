extends RefCounted
## Esper's town (settlements/esper/PLAN.md stage E2), built from godot/data/esper/esper-laid.json (core/city, baked in node):
##   buildings  the kit pieces (dasri, iziz-vernacular, tents, desert-nomads) through KratorMultikitCity.build_plan: one
##              MultiMesh per proto surface, the kits' lights and doors; the serai's fired range drawn as a partial build
##              (its roofs gone) under soot; the gate-houses, the built towers, the caravan halt and the refugees' tents too
##   wall       native mudbrick: battered, mitred chains of the built runs with a parapet and merlons, gaps for the
##              gate-houses; the unbuilt runs a banco footing under timber scaffold and brick stacks (MultiMeshes)
##   streets    packed-earth strips on the ground along core/city's ways; the tracks out of the gates the same, wider
##   gardens    the plots as soil laid on the ground, date palms in rows (the region's own palm, MultiMesh), burnt plots
##              black with dead trunks
##   tanks      the leat's tanks: a mudbrick ring round still water (water_still.gdshader, gravity-fed)
## Every material a library PBR set at world-metre scale (es_triplanar.gdshader); no untextured surface.

const TRI_SHADER := preload("res://esper/es_triplanar.gdshader")
const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const BARK_SHADER := preload("res://shaders/bark.gdshader")
const FOLIAGE_SHADER := preload("res://shaders/foliage.gdshader")
const FIELD_SHADER := preload("res://esper/es_field.gdshader")
const DATA := "res://data/esper/"
const FLORA := "res://data/catch-bowl/flora-mantis/"
const FLORA_TEX := "res://data/catch-bowl/tex/"

const WALL_H := 5.4
const WALL_BASE := 0.95       # half-thickness at the foot
const WALL_TOP := 0.6         # half-thickness at the walk
const MERLON_EVERY := 2.4
const GATE_W := 13.6          # ds_jabal_bazaar_gate's frontage

var repo_root := ""
## the site's data (Solta's works run on this module: settlements/solta/PLAN.md section 3); Esper's by default
var data_dir := DATA
var laid_file := "esper-laid.json"
var default_kit := "dasri"
var preload_camel_protos := true
var own_look := true          # false: a town placed in the open world leaves the region's own weathering and detail globals alone
var kit_order := ["dasri", "iziz-vernacular", "yuni", "tents", "desert-nomads"]
## the streets' junctions as one patch each (build_streets, krator/kways.gd); --no-junctions draws the overlapping strips as before
var junction_patches := not OS.get_cmdline_user_args().has("--no-junctions")
var junction_fill := true        # the patches draped in PATCH_STEP steps and their arms' missed carriageway filled (a test's negative turns it off)
const PATCH_STEP := 2.2
var laid: Dictionary = {}
var ground: RefCounted = null
var city: KratorMultikitCity = null
var city_root: Node3D = null
var _lots_cache: Array = []
## OPT-IN (null: nobody asks): the streets and the masonry as they were built, [[vertices, indices], ...], kept for the sim to
## know what its people stand on (krator/sim/town/ktown_footing.gd, which takes them)
var laid_down: Variant = null
var mats := {}
var stats := {"lots_placed": 0, "kit_lots": 0, "massing_lots": 0, "wall_runs_built": 0, "wall_runs_scaffold": 0,
	"merlons": 0, "scaffold_poles": 0, "street_strips": 0, "street_ways": 0, "plots": 0, "palms": 0, "dead_palms": 0, "gate_houses": 0,
	"towers": 0, "tents": 0, "field_shades": 0, "field_huts": 0}


func load_data() -> bool:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(data_dir + laid_file))
	if not (doc is Dictionary):
		push_error("esper: %s will not load" % laid_file)
		return false
	laid = doc as Dictionary
	if laid_file.get_file() == "esper-laid.json":
		_add_field_shades()
	return true


## the field shades (the owner, 2026-12-13): at the drawn walking pace (1.43 m/s, a 72-minute day) a far garden is an
## hour and more from the town's shade and water, and a dead-heat afternoon strikes a field hand down before she can reach
## them. Each cluster of far gardens gets the Dasri kit's own way-shade (ds_vil_shade_loggia, the sablah: battered walls
## on three sides, a packed-earth roof, a bench and its water jars) on a bank among them, its open front to the plots.
## Added to the plan's lots, so the town draws it as a kit piece and the sim takes it as a place (kind "sablah")
const SHADE_FAR_M := 0.0        # straight metres from the nearest gate past which a garden gets a shade (every garden: a near plot's hands are still an hour from the town's shade by the lanes)
const SHADE_CLUSTER_M := 50.0   # gardens this close to the cluster's seed share its shade (every plot then within 50 m of one: 12 game minutes at 4.29 m a minute)
const SHADE_APART_M := 25.0    # one shade from the next at least this far (two side by side read as a row of buildings)
const SHADE_CLEAR_M := 6.0      # the shade's half-diagonal and a hand: clear of plots, lots and roads by this


func _add_field_shades() -> void:
	var zone := PackedVector2Array()
	for q_v: Variant in (laid.get("zone", []) as Array):
		zone.append(Vector2(float((q_v as Array)[0]), float((q_v as Array)[1])))
	var gates: Array = []
	for g_v: Variant in (laid.get("gates", []) as Array):
		gates.append(Vector2(float((g_v as Dictionary)["x"]), float((g_v as Dictionary)["z"])))
	var cen := Vector2(float((laid["centre"] as Array)[0]), float((laid["centre"] as Array)[1]))
	var far: Array = []
	for f_v: Variant in (laid.get("fields", []) as Array):
		var f: Dictionary = f_v
		var fp := Vector2(float(f["x"]), float(f["z"]))
		if Geometry2D.is_point_in_polygon(fp, zone):
			continue
		var gd := 1e18
		for g: Vector2 in gates:
			gd = minf(gd, fp.distance_to(g))
		if gd > SHADE_FAR_M:
			far.append(f)
	# seeds from the outermost in, so the farthest gardens are served first
	far.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da: float = Vector2(float(a["x"]), float(a["z"])).distance_to(cen)
		var db: float = Vector2(float(b["x"]), float(b["z"])).distance_to(cen)
		return da > db if absf(da - db) > 1e-6 else str(a["id"]) < str(b["id"]))
	var taken := {}
	var lots: Array = laid["lots"]
	var n := 0
	for f_v: Variant in far:
		var f: Dictionary = f_v
		if taken.has(str(f["id"])):
			continue
		var fp := Vector2(float(f["x"]), float(f["z"]))
		var grp: Array = []
		for g_v: Variant in far:
			var g: Dictionary = g_v
			if not taken.has(str(g["id"])) and Vector2(float(g["x"]), float(g["z"])).distance_to(fp) < SHADE_CLUSTER_M and grp.size() < 3:
				grp.append(g)
				taken[str(g["id"])] = true
		var cc := Vector2.ZERO
		for g_v: Variant in grp:
			cc += Vector2(float((g_v as Dictionary)["x"]), float((g_v as Dictionary)["z"]))
		cc /= float(grp.size())
		var best := Vector2.INF
		var bd := 1e18
		for g_v: Variant in grp:
			var g: Dictionary = g_v
			var hw0: float = Vector2(float(g["w"]), float(g["d"])).length()
			for k in range(24):
				var ang: float = TAU * float(k) / 24.0
				for rr: float in [0.6, 0.7, 0.85]:
					var p := Vector2(float(g["x"]), float(g["z"])) + Vector2(sin(ang), cos(ang)) * hw0 * rr
					if p.distance_to(cc) >= bd or not _shade_clear(p, zone):
						continue
					bd = p.distance_to(cc)
					best = p
		if best == Vector2.INF:
			continue
		var face: Vector2 = cc - best
		var ry: float = atan2(face.x, face.y) if face.length() > 1.0 else atan2(cen.x - best.x, cen.y - best.y)
		var fids: Array = []
		for g_v: Variant in grp:
			fids.append(str((g_v as Dictionary)["id"]))
		lots.append({"id": "es.sablah.%d" % n, "kit": "dasri", "key": "ds_vil_shade_loggia", "v": n % 2, "cls": "civic", "civic": true,
			"x": snappedf(best.x, 0.01), "z": snappedf(best.y, 0.01), "y": _foot_y(best.x, best.y, ry, 9.6, 6.8) if ground != null else 0.0, "ry": snappedf(ry, 0.0001), "w": 9.6, "d": 6.8, "h": 4.6,
			"people": 0, "field_shade": true, "fields": fids})
		_add_field_huts(best, ry, "es.sablah.%d" % n, fids, zone)
		n += 1
	stats["field_shades"] = n


## the field huts: a Dasri bayt pitched beside a gardens' shade, where the hands whose home is far sleep on the nights
## they stay out (es_sim_layer: every other night, home the next; C6b). One a shade, two when it serves three gardens;
## each sleeps HUT_BEDS on the bed rolls es_interiors lays at the sim's beds
const HUT_KEY := "tent-bayt-small"
const HUT_W := 8.2
const HUT_D := 9.4
func _add_field_huts(at: Vector2, face_ry: float, shade_id: String, fids: Array, zone: PackedVector2Array) -> void:
	var want: int = 2 if fids.size() >= 3 else 1
	var lots: Array = laid["lots"]
	var got := 0
	for rr: float in [11.0, 13.0, 15.0, 17.0]:
		for k in range(16):
			if got >= want:
				return
			var ang: float = face_ry + PI + TAU * float(k) / 16.0
			var p := at + Vector2(sin(ang), cos(ang)) * rr
			var face: Vector2 = at - p
			var ry: float = atan2(face.x, face.y)
			# (its whole footprint clear: the middle and the four corners)
			var ok := true
			for q: Vector2 in [Vector2.ZERO, Vector2(-HUT_W, -HUT_D) * 0.5, Vector2(HUT_W, -HUT_D) * 0.5, Vector2(-HUT_W, HUT_D) * 0.5, Vector2(HUT_W, HUT_D) * 0.5]:
				if not _hut_clear(p + q.rotated(-ry), zone):
					ok = false
					break
			if not ok:
				continue
			var id := "es.hut.%d" % int(stats.get("field_huts", 0))
			lots.append({"id": id, "kit": "desert-nomads", "key": HUT_KEY, "v": 0, "cls": "hut", "x": snappedf(p.x, 0.01),
				"z": snappedf(p.y, 0.01), "y": _foot_y(p.x, p.y, ry, HUT_W, HUT_D) if ground != null else 0.0, "ry": snappedf(ry, 0.0001),
				"w": HUT_W, "d": HUT_D, "h": 2.7, "people": 0, "field_hut": true, "shade": shade_id, "fields": fids})
			stats["field_huts"] = int(stats.get("field_huts", 0)) + 1
			got += 1


## clear for a hut's corner: outside the walls, off the gardens, the lots (the shades, the huts) and the roads; not the
## shades' own spacing (a hut stands by its shade)
func _hut_clear(p: Vector2, zone: PackedVector2Array) -> bool:
	if Geometry2D.is_point_in_polygon(p, zone):
		return false
	for f_v: Variant in (laid.get("fields", []) as Array):
		if _in_rect(p, f_v, 1.5):
			return false
	for L_v: Variant in (laid.get("lots", []) as Array):
		if _in_rect(p, L_v, 1.5):
			return false
	for w_v: Variant in (laid.get("ways", []) as Array):
		var pts: Array = (w_v as Dictionary)["pts"]
		for i in range(pts.size() - 1):
			var a := Vector2(float(pts[i][0]), float(pts[i][1]))
			var b := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
			if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < float((w_v as Dictionary).get("w", 6.0)) * 0.5 + 1.5:
				return false
	return true


## a spot for a field shade: outside the wall, clear of every plot, lot and road
func _shade_clear(p: Vector2, zone: PackedVector2Array) -> bool:
	if Geometry2D.is_point_in_polygon(p, zone):
		return false
	for L_v: Variant in (laid.get("lots", []) as Array):
		if bool((L_v as Dictionary).get("field_shade", false)) and Vector2(float(L_v["x"]), float(L_v["z"])).distance_to(p) < SHADE_APART_M:
			return false
	for f_v: Variant in (laid.get("fields", []) as Array):
		if _in_rect(p, f_v, SHADE_CLEAR_M):
			return false
	for L_v: Variant in (laid.get("lots", []) as Array):
		if _in_rect(p, L_v, SHADE_CLEAR_M + 1.0):
			return false
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var pts: Array = w["pts"]
		for i in range(pts.size() - 1):
			var a := Vector2(float((pts[i] as Array)[0]), float((pts[i] as Array)[1]))
			var b := Vector2(float((pts[i + 1] as Array)[0]), float((pts[i + 1] as Array)[1]))
			if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < float(w.get("w", 6.0)) * 0.5 + SHADE_CLEAR_M:
				return false
	return true


func _in_rect(p: Vector2, r: Dictionary, m: float) -> bool:
	var dx: float = p.x - float(r["x"])
	var dz: float = p.y - float(r["z"])
	var c := cos(float(r.get("ry", 0.0)))
	var s := sin(float(r.get("ry", 0.0)))
	return absf(dx * c - dz * s) <= float(r.get("w", 8.0)) * 0.5 + m and absf(dx * s + dz * c) <= float(r.get("d", 8.0)) * 0.5 + m


# ------------------------------------------------------------------------------------------------------------ materials
func _lib_tex(set_name: String, file: String, is_normal := false) -> Texture2D:
	var key := set_name + "/" + file
	if mats.has(key):
		return mats[key]
	var path := repo_root + "/core/materials/library/" + set_name + "/" + file
	if KratorCook.enabled():   # decoded, mipmapped and compressed once, read back after (krator/cook.gd)
		var ct: Texture2D = KratorCook.texture_file(path, "normal" if is_normal else ("data" if file.begins_with("rough") else "albedo"))
		if ct != null:
			mats[key] = ct
			return ct
	var img := Image.new()
	if img.load(path) != OK:
		push_warning("esper: missing texture " + path)
		return null
	img.generate_mipmaps(is_normal)
	var t := ImageTexture.create_from_image(img)
	mats[key] = t
	return t


func lib_mat(set_name: String, tile_m: float, tint := Vector3.ONE, tint_k := 0.0, normal_k := 1.0) -> ShaderMaterial:
	var key := "mat|%s|%.2f|%s|%.2f" % [set_name, tile_m, str(tint), tint_k]
	if mats.has(key):
		return mats[key]
	var m := ShaderMaterial.new()
	m.shader = TRI_SHADER
	m.set_shader_parameter("albedo_tex", _lib_tex(set_name, "albedo.jpg"))
	var nf := "normal.png" if FileAccess.file_exists(repo_root + "/core/materials/library/" + set_name + "/normal.png") and not FileAccess.file_exists(repo_root + "/core/materials/library/" + set_name + "/normal.jpg") else "normal.jpg"   # a set may ship its normal lossless (metal.bronze.verdigris)
	m.set_shader_parameter("normal_tex", _lib_tex(set_name, nf, true))
	m.set_shader_parameter("rough_tex", _lib_tex(set_name, "roughness.png"))
	m.set_shader_parameter("tile_m", tile_m)
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("tint_k", tint_k)
	m.set_shader_parameter("normal_k", normal_k)
	mats[key] = m
	return m


# ------------------------------------------------------------------------------------------------------------ mesh help
class MeshBuild:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var I := PackedInt32Array()

	## a triangle facing `n` (wound clockwise seen from n's side: Godot's front face)
	func tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void:
		var k := V.size()
		if ((b - a).cross(c - a)).dot(n) > 0.0:
			var t := b
			b = c
			c = t
		V.append_array([a, b, c])
		N.append_array([n, n, n])
		I.append_array([k, k + 1, k + 2])

	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3 = Vector3.ZERO) -> void:
		if n == Vector3.ZERO:
			n = ((b - a).cross(d - a)).normalized()
		tri(a, b, c, n)
		tri(a, c, d, n)

	func box(c: Vector3, half: Vector3, basis: Basis) -> void:
		var ax := basis.x * half.x
		var ay := basis.y * half.y
		var az := basis.z * half.z
		var p := func(sx: float, sy: float, sz: float) -> Vector3: return c + ax * sx + ay * sy + az * sz
		quad(p.call(1, -1, -1), p.call(1, 1, -1), p.call(1, 1, 1), p.call(1, -1, 1), basis.x)
		quad(p.call(-1, -1, 1), p.call(-1, 1, 1), p.call(-1, 1, -1), p.call(-1, -1, -1), -basis.x)
		quad(p.call(-1, 1, -1), p.call(-1, 1, 1), p.call(1, 1, 1), p.call(1, 1, -1), basis.y)
		quad(p.call(-1, -1, 1), p.call(1, -1, 1), p.call(1, -1, -1), p.call(-1, -1, -1), -basis.y)
		quad(p.call(-1, -1, 1), p.call(-1, 1, 1), p.call(1, 1, 1), p.call(1, -1, 1), basis.z)
		quad(p.call(1, -1, -1), p.call(1, 1, -1), p.call(-1, 1, -1), p.call(-1, -1, -1), -basis.z)

	func mesh(mat: Material) -> ArrayMesh:
		if I.is_empty():
			return null
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = V
		arr[Mesh.ARRAY_NORMAL] = N
		arr[Mesh.ARRAY_INDEX] = I
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		m.surface_set_material(0, mat)
		return m


func _keep(mb: MeshBuild) -> void:
	if laid_down != null:
		(laid_down as Array).append([mb.V, mb.I])


## the same of a model stood in the town as it came (a deck to walk on)
func _keep_model(model: Node3D) -> void:
	if laid_down == null:
		return
	for n: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var xf := n.transform
		var up: Node3D = n
		while up != model:
			up = up.get_parent()
			xf = up.transform * xf
		for s in n.mesh.get_surface_count():
			var A := n.mesh.surface_get_arrays(s)
			(laid_down as Array).append([xf * (A[Mesh.ARRAY_VERTEX] as PackedVector3Array), A[Mesh.ARRAY_INDEX]])


func _mi(parent: Node3D, name: String, mesh: Mesh, shadow := true) -> MeshInstance3D:
	if mesh == null:
		return null
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _mm(parent: Node3D, name: String, mesh: Mesh, xfs: Array, shadow := true) -> MultiMeshInstance3D:
	if mesh == null or xfs.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i in range(xfs.size()):
		mm.set_instance_transform(i, xfs[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = name
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi


func _gy(x: float, z: float) -> float:
	return ground.height_at(x, z)


## a footprint's lowest ground (the building is set down on it, its uphill side dug in)
func _foot_y(x: float, z: float, ry: float, w: float, d: float) -> float:
	var c := cos(ry)
	var s := sin(ry)
	var lo := _gy(x, z)
	for uv: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
		var u: float = uv.x * w
		var v: float = uv.y * d
		lo = minf(lo, _gy(x + u * c + v * s, z - u * s + v * c))
	return lo - 0.05


# ------------------------------------------------------------------------------------------------------------ buildings
func _plan_lots() -> Array:
	if not _lots_cache.is_empty():
		return _lots_cache
	var out: Array = []
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = (L_v as Dictionary).duplicate()
		L["y"] = _foot_y(float(L["x"]), float(L["z"]), float(L["ry"]), float(L["w"]), float(L["d"]))
		out.append(L)
	var cen: Array = laid.get("centre", [0, 0])
	# the gate-houses: the Bab of each gate, its front (local +z) facing out along the road
	for g_v: Variant in (laid.get("gates", []) as Array):
		var g: Dictionary = g_v
		var out_dir := Vector2(float(g["x"]) - float(cen[0]), float(g["z"]) - float(cen[1])).normalized()
		var ry: float = atan2(out_dir.x, out_dir.y)
		out.append({"id": str(g["id"]) + ".house", "kit": "dasri", "key": "ds_jabal_bazaar_gate", "v": 0, "x": g["x"], "z": g["z"],
			"ry": ry, "y": _foot_y(float(g["x"]), float(g["z"]), ry, 13.6, 8.6)})
		stats["gate_houses"] += 1
	# the towers on the built runs (the unbuilt ones are scaffold, drawn with the wall)
	for t_v: Variant in (laid.get("towers", []) as Array):
		var t: Dictionary = t_v
		if not bool(t["built"]):
			continue
		var od := Vector2(float(t["x"]) - float(cen[0]), float(t["z"]) - float(cen[1])).normalized()
		var ry2: float = atan2(od.x, od.y)
		out.append({"id": str(t["id"]), "kit": "dasri", "key": "ds_vil_watch_post", "v": 0, "x": t["x"], "z": t["z"], "ry": ry2,
			"y": _foot_y(float(t["x"]), float(t["z"]), ry2, 6.6, 6.6)})
		stats["towers"] += 1
	# the extras the kits draw: the caravan halt, the refugees' tents, the watch-tower on the rise
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = e_v
		if not e.has("key"):
			continue
		var kit := "tents" if str(e["key"]).begins_with("tn-") else ("desert-nomads" if str(e["key"]).begins_with("tent-") else "dasri")
		out.append({"id": str(e["id"]), "kit": kit, "key": e["key"], "v": 0, "x": e["x"], "z": e["z"], "ry": float(e.get("ry", 0.0)),
			"y": _foot_y(float(e["x"]), float(e["z"]), float(e.get("ry", 0.0)), 8.0, 8.0)})
		if kit != "dasri":
			stats["tents"] += 1
	_lots_cache = out
	return out


## kit pieces a town draws besides its lots ("<kit>:<key>#<v>"; the isle towns' plants): loaded with the lots' own
func _extra_protos() -> Array:
	return []


## the kit city's options (krator/multikit_city.gd: mesh LODs, shadow stand-ins ...), set before its packs load; none here
func _tune_city(_c: KratorMultikitCity) -> void:
	pass


func build_buildings(town_root: Node3D) -> void:
	if own_look:
		KratorWeather.apply({"weather": 0.55, "wet": 0.0, "aridity": 0.85})
		KratorDetail.apply({"detail": 0.55, "tangents": true})
	# Esper's own subset packs (settlements/esper/PLAN.md section 3: kit_pack.py --export-glb ... --only <its keys>), the full packs
	# as the fallback: a quarter of the bytes to parse, the build's dominant cost
	var kdir := data_dir + "kits" if (FileAccess.file_exists(data_dir + "kits/" + default_kit + ".glb") or FileAccess.file_exists(data_dir + "kits/dasri.glb")) else "res://data/kits"
	city = KratorMultikitCity.new(kdir, default_kit)
	_tune_city(city)
	stats["kit_dir"] = kdir
	var lots := _plan_lots()
	for L_v: Variant in lots:
		var Lq: Dictionary = L_v
		city.only_protos[str(Lq.get("kit", default_kit)) + ":" + str(Lq["key"]) + "#" + str(int(Lq.get("v", 0)))] = true
	for pid_x: String in _extra_protos():
		city.only_protos[pid_x] = true
	var prog := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if L.has("damage"):
			prog[str(L["id"])] = 0.72   # the fired east range: its roofs and upper courses gone
	var tk := Time.get_ticks_msec()
	# the kits the lots name (Esper's four; Solta's Dasri alone; Mantis's three with Yuni's; Erehwon's Xanadu/Citadel)
	var kits_used := {}
	for L_v: Variant in lots:
		kits_used[str((L_v as Dictionary).get("kit", default_kit))] = true
	var ordered_kits: Array = kit_order.filter(func(k: String) -> bool: return kits_used.has(k))
	var extra_kits: Array = []
	for k_v: Variant in kits_used.keys():
		var ks := str(k_v)
		if not ordered_kits.has(ks):
			extra_kits.append(ks)
	extra_kits.sort()
	ordered_kits.append_array(extra_kits)
	for kid_v: Variant in ordered_kits:
		var kid := str(kid_v)
		var t0 := Time.get_ticks_msec()
		city.ensure_kit(kid)
		stats["ms_kit_" + kid] = Time.get_ticks_msec() - t0
	_strip_kit_folk()
	var tb := Time.get_ticks_msec()
	city_root = city.build_plan({"lots": lots}, prog)
	stats["ms_build_plan"] = Time.get_ticks_msec() - tb
	stats["ms_kits_total"] = tb - tk
	city_root.name = "Buildings"
	town_root.add_child(city_root)
	var tc := Time.get_ticks_msec()
	_cull_ready(city_root.get_node_or_null("Buildings"))
	# the door leaves and the lamp fixtures are single meshes, 2,400 of them: no shadows, and drawn only near (a door at 70 m,
	# a lamp's glass to 220 m so the lit town still reads at night from the gardens)
	_range_rig(city_root.get_node_or_null("Doors"), 70.0)
	_range_rig(city_root.get_node_or_null("Lights"), 220.0)
	stats["ms_cull_ready"] = Time.get_ticks_msec() - tc
	var rep: Dictionary = city_root.get_meta("report", {})
	stats["lots_placed"] = int(rep.get("standing_lots", 0))
	stats["massing_lots"] = int(rep.get("massing_lots", 0))
	stats["kit_lots"] = stats["lots_placed"] - stats["massing_lots"]
	stats["multimesh_nodes"] = int(rep.get("multimesh_nodes", 0))
	stats["doors"] = int(rep.get("doors", 0))
	stats["light_fixtures"] = int(rep.get("light_fixtures", 0))
	# soot on the fired range: its construction-slice nodes get the burnt look on top of their kit material
	var cons := city_root.get_node_or_null("Constructing")
	if cons != null:
		for g in cons.get_children():
			for mi_v in g.get_children():
				if mi_v is MeshInstance3D:
					(mi_v as MeshInstance3D).material_overlay = _soot_overlay()


## the perf gate's fixes on the kit batches (settlements/esper/PLAN.md section 8, stage E5), done here so the shared builder
## (krator/multikit_city.gd) is unchanged:
##   CHUNKS   a batch whose lots fall in different 120 m cells is split one MultiMesh a cell, so the camera and the sun's
##            cascades cull it (a batch spanning the town is never culled and is drawn into every cascade)
##   RANGES   by the surface's size: under 2 m (trim, sills, rails, pots) ends at 90 m; under 6 m at 260 m; larger always drawn
##   SHADOWS  surfaces under 4 m cast none (windows, sills, balconies, awnings, trim): the walls, roofs and towers carry the
##            town's shadows; the detail's were 1 M of the market's 6.4 M primitives
const CHUNK_M := 120.0
const SHADOW_MIN_M := 4.0


func _cull_ready(inst_parent: Node) -> void:
	if inst_parent == null:
		return
	var split := 0
	var made := 0
	for mmi_v in inst_parent.get_children():
		var mmi := mmi_v as MultiMeshInstance3D
		if mmi == null or mmi.multimesh == null:
			continue
		var mm := mmi.multimesh
		var groups := {}
		for i in range(mm.instance_count):
			var xf := mm.get_instance_transform(i)
			var k := Vector2i(int(floor(xf.origin.x / CHUNK_M)), int(floor(xf.origin.z / CHUNK_M)))
			if not groups.has(k):
				groups[k] = []
			(groups[k] as Array).append(xf)
		if groups.size() > 1:
			split += 1
			for k: Vector2i in groups.keys():
				var xfs: Array = groups[k]
				var m2 := MultiMesh.new()
				m2.transform_format = MultiMesh.TRANSFORM_3D
				m2.mesh = mm.mesh
				m2.instance_count = xfs.size()
				for i in range(xfs.size()):
					m2.set_instance_transform(i, xfs[i])
				var n2 := MultiMeshInstance3D.new()
				n2.name = "%s_c%d_%d" % [mmi.name, k.x, k.y]
				n2.multimesh = m2
				n2.cast_shadow = mmi.cast_shadow
				for mk in mmi.get_meta_list():
					n2.set_meta(mk, mmi.get_meta(mk))
				n2.set_meta("krator_count", xfs.size())
				inst_parent.add_child(n2)
				made += 1
			inst_parent.remove_child(mmi)
			mmi.queue_free()
	var short := 0
	var mid := 0
	var noshadow := 0
	for mmi_v in inst_parent.get_children():
		var mmi := mmi_v as MultiMeshInstance3D
		if mmi == null or mmi.multimesh == null or mmi.multimesh.mesh == null:
			continue
		var sz: float = mmi.multimesh.mesh.get_aabb().size[mmi.multimesh.mesh.get_aabb().get_longest_axis_index()]
		if sz < 2.0:
			mmi.visibility_range_end = 90.0
			mmi.visibility_range_end_margin = 8.0
			short += 1
		elif sz < 6.0:
			mmi.visibility_range_end = 260.0
			mmi.visibility_range_end_margin = 20.0
			mid += 1
		if sz < SHADOW_MIN_M:
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			noshadow += 1
	stats["batches_split"] = split
	stats["chunk_nodes_made"] = made
	stats["ranged_short"] = short
	stats["ranged_mid"] = mid
	stats["shadowless_small"] = noshadow
	stats["multimesh_nodes_chunked"] = inst_parent.get_child_count() - split


## the Iziz Vernacular bakes box townsfolk into its pieces (kits/iziz-vernacular/src/69c-vern-helpers.js vnFolk: a box body
## `figB` and a ball head `figH`, family `fig`). Esper's people are the sim's rigged citizens, and the Godot rules allow no
## placeholder box people (godot/CLAUDE.md rule 7), so those surfaces are dropped from the loaded prototypes before the
## town is built. The kit itself is unchanged (its own sheet keeps them).
func _strip_kit_folk() -> void:
	var n := 0
	var tris := 0
	for pk: String in city.protos.keys():
		var P: Dictionary = city.protos[pk]
		var keep: Array = []
		for s_v: Variant in (P["surfaces"] as Array):
			var fam: String = str((s_v as Dictionary).get("fam", "")) if (s_v as Dictionary).get("fam", null) != null else ""
			if fam == "fig" or fam.ends_with(":fig") or fam.ends_with("/fig"):
				n += 1
				tris += int((s_v as Dictionary).get("tris", 0))
				continue
			keep.append(s_v)
		P["surfaces"] = keep
	stats["kit_folk_surfaces_dropped"] = n
	stats["kit_folk_tris_dropped"] = tris


func _range_rig(n: Node, end_m: float) -> void:
	if n == null:
		return
	var k := 0
	for g in n.find_children("*", "GeometryInstance3D", true, false):
		var gi := g as GeometryInstance3D
		gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gi.visibility_range_end = end_m
		gi.visibility_range_end_margin = end_m * 0.1
		k += 1
	stats["ranged_rig_" + str(n.name).to_lower()] = k


func _soot_overlay() -> StandardMaterial3D:
	if mats.has("soot"):
		return mats["soot"]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.03, 0.025, 0.02, 0.62)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 1.0
	mats["soot"] = m
	return m


# ------------------------------------------------------------------------------------------------------------ the wall
func build_wall(wall_root: Node3D) -> void:
	var runs: Array = laid.get("wall", [])
	var cen_a: Array = laid.get("centre", [0, 0])
	var cen := Vector2(float(cen_a[0]), float(cen_a[1]))
	var brick := lib_mat("brick.mud.coursed", 1.92)
	var banco := lib_mat("earth.banco.eroded", 2.4)
	var timber := lib_mat("wood.timber", 1.2)
	var mb := MeshBuild.new()
	var fb := MeshBuild.new()
	# chains of consecutive runs of one kind (built / scaffold), a gate run splitting its chain round the gate-house
	var pieces: Array = []   # [{pts: [Vector2], built: bool}]
	var cur: Array = []
	var cur_built := false
	var n := runs.size()
	for i in range(n):
		var r: Dictionary = runs[i]
		var a := Vector2(float((r["a"] as Array)[0]), float((r["a"] as Array)[1]))
		var b := Vector2(float((r["b"] as Array)[0]), float((r["b"] as Array)[1]))
		var built: bool = bool(r["built"])
		if r.get("gate") != null:
			var m := (a + b) * 0.5
			var dir := (b - a).normalized()
			var ga := m - dir * (GATE_W * 0.5 - 0.4)
			var gb := m + dir * (GATE_W * 0.5 - 0.4)
			if cur.is_empty():
				cur = [a]
				cur_built = built
			cur.append(ga)
			pieces.append({"pts": cur, "built": cur_built})
			cur = [gb, b]
			cur_built = built
			continue
		if cur.is_empty():
			cur = [a, b]
			cur_built = built
		elif built != cur_built:
			pieces.append({"pts": cur, "built": cur_built})
			cur = [a, b]
			cur_built = built
		else:
			cur.append(b)
	if not cur.is_empty():
		pieces.append({"pts": cur, "built": cur_built})
	var pole_x: Array = []
	var ledger_x: Array = []
	var stack_x: Array = []
	for pc_v: Variant in pieces:
		var pc: Dictionary = pc_v
		var pts: Array = pc["pts"]
		if pts.size() < 2:
			continue
		if bool(pc["built"]):
			_wall_chain(mb, pts, cen, WALL_H, WALL_BASE, WALL_TOP, true)
			stats["wall_runs_built"] += pts.size() - 1
		else:
			_wall_chain(fb, pts, cen, 0.9, WALL_BASE, WALL_BASE - 0.05, false)
			stats["wall_runs_scaffold"] += pts.size() - 1
			_scaffold(pts, cen, pole_x, ledger_x, stack_x)
	_mi(wall_root, "WallBuilt", mb.mesh(brick))
	_mi(wall_root, "WallFooting", fb.mesh(banco))
	var pole := CylinderMesh.new()
	pole.top_radius = 0.07
	pole.bottom_radius = 0.08
	pole.height = 6.2
	pole.radial_segments = 6
	pole.rings = 1
	pole.material = timber
	_mm(wall_root, "ScaffoldPoles", pole, pole_x)
	var ledger := BoxMesh.new()
	ledger.size = Vector3(0.09, 0.09, 3.2)
	ledger.material = timber
	_mm(wall_root, "ScaffoldLedgers", ledger, ledger_x)
	var stack := BoxMesh.new()
	stack.size = Vector3(1.3, 0.9, 1.0)
	stack.material = brick
	_mm(wall_root, "BrickStacks", stack, stack_x)
	stats["scaffold_poles"] = pole_x.size()


## a battered wall along a polyline: mitred offsets at each joint (no chord gaps), outer and inner faces, the walk, end caps;
## `merlons` adds the parapet's teeth on the outer edge. The foot runs 1.2 m under the ground so no gap opens on a slope.
func _wall_chain(mb: MeshBuild, pts: Array, cen: Vector2, h: float, hb: float, ht: float, merlons: bool) -> void:
	var m := pts.size()
	var outs: Array = []
	for i in range(m):
		var p: Vector2 = pts[i]
		var d := Vector2.ZERO
		if i > 0:
			d += (p - (pts[i - 1] as Vector2)).normalized()
		if i < m - 1:
			d += ((pts[i + 1] as Vector2) - p).normalized()
		d = d.normalized()
		var nrm := Vector2(-d.y, d.x)
		if nrm.dot(p - cen) < 0.0:
			nrm = -nrm
		outs.append(nrm)
	var y0s: Array = []
	for i in range(m):
		var p2: Vector2 = pts[i]
		y0s.append(_gy(p2.x, p2.y))
	for i in range(m - 1):
		var pa: Vector2 = pts[i]
		var pb: Vector2 = pts[i + 1]
		var na: Vector2 = outs[i]
		var nb: Vector2 = outs[i + 1]
		var ya: float = y0s[i]
		var yb: float = y0s[i + 1]
		var top_a: float = ya + h
		var top_b: float = yb + h
		var ob_a := Vector3(pa.x + na.x * hb, ya - 1.2, pa.y + na.y * hb)
		var ob_b := Vector3(pb.x + nb.x * hb, yb - 1.2, pb.y + nb.y * hb)
		var ot_a := Vector3(pa.x + na.x * ht, top_a, pa.y + na.y * ht)
		var ot_b := Vector3(pb.x + nb.x * ht, top_b, pb.y + nb.y * ht)
		var ib_a := Vector3(pa.x - na.x * hb, ya - 1.2, pa.y - na.y * hb)
		var ib_b := Vector3(pb.x - nb.x * hb, yb - 1.2, pb.y - nb.y * hb)
		var it_a := Vector3(pa.x - na.x * ht, top_a, pa.y - na.y * ht)
		var it_b := Vector3(pb.x - nb.x * ht, top_b, pb.y - nb.y * ht)
		var no3 := Vector3(na.x + nb.x, 0.35, na.y + nb.y).normalized()
		var ni3 := Vector3(-(na.x + nb.x), 0.35, -(na.y + nb.y)).normalized()
		mb.quad(ob_a, ob_b, ot_b, ot_a, no3)
		mb.quad(ib_a, it_a, it_b, ib_b, ni3)
		mb.quad(ot_a, ot_b, it_b, it_a, Vector3.UP)
		if merlons:
			var seg := pb - pa
			var L: float = seg.length()
			var dir3 := Vector3(seg.x, 0, seg.y) / maxf(L, 1e-6)
			var k: float = MERLON_EVERY * 0.5
			while k < L - 0.5:
				var t: float = k / L
				var c := Vector2(pa.x, pa.y).lerp(pb, t)
				var nn: Vector2 = na.lerp(nb, t).normalized()
				var yt: float = lerpf(top_a, top_b, t)
				var cpos := Vector3(c.x + nn.x * (ht - 0.25), yt + 0.45, c.y + nn.y * (ht - 0.25))
				var bas := Basis(dir3, Vector3.UP, dir3.cross(Vector3.UP))
				mb.box(cpos, Vector3(0.5, 0.45, 0.25), bas)
				stats["merlons"] += 1
				k += MERLON_EVERY
	# end caps
	for e in [0, m - 1]:
		var p3: Vector2 = pts[e]
		var n3: Vector2 = outs[e]
		var y3: float = y0s[e]
		var tangent: Vector2 = ((pts[1] as Vector2) - (pts[0] as Vector2)).normalized() if e == 0 else ((pts[m - 1] as Vector2) - (pts[m - 2] as Vector2)).normalized()
		var face := Vector3(-tangent.x, 0, -tangent.y) if e == 0 else Vector3(tangent.x, 0, tangent.y)
		mb.quad(Vector3(p3.x + n3.x * hb, y3 - 1.2, p3.y + n3.y * hb), Vector3(p3.x - n3.x * hb, y3 - 1.2, p3.y - n3.y * hb),
			Vector3(p3.x - n3.x * ht, y3 + h, p3.y - n3.y * ht), Vector3(p3.x + n3.x * ht, y3 + h, p3.y + n3.y * ht), face)


## the scaffold on an unbuilt chain: poles every 3 m either side, two lifts of ledgers, a brick stack every ~11 m inside
func _scaffold(pts: Array, cen: Vector2, poles: Array, ledgers: Array, stacks: Array) -> void:
	var acc := 0.0
	var next_stack := 5.0
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var seg := b - a
		var L: float = seg.length()
		var dir := seg / maxf(L, 1e-6)
		var nrm := Vector2(-dir.y, dir.x)
		if nrm.dot((a + b) * 0.5 - cen) < 0.0:
			nrm = -nrm
		var k := 0.0
		while k < L:
			var c := a + dir * k
			for side in [-1.0, 1.0]:
				var q: Vector2 = c + nrm * (1.45 * side)
				var gy: float = _gy(q.x, q.y)
				poles.append(Transform3D(Basis(), Vector3(q.x, gy + 3.0, q.y)))
				for lift in [1.9, 3.8]:
					var bas := Basis.looking_at(Vector3(dir.x, 0, dir.y), Vector3.UP)
					ledgers.append(Transform3D(bas, Vector3(q.x + dir.x * 1.5, gy + lift, q.y + dir.y * 1.5)))
			if acc + k >= next_stack:
				var s: Vector2 = c - nrm * 3.4
				var bas2 := Basis(Vector3.UP, atan2(dir.x, dir.y))
				stacks.append(Transform3D(bas2, Vector3(s.x, _gy(s.x, s.y) + 0.45, s.y)))
				next_stack += 11.0
			k += 3.0
		acc += L


# ------------------------------------------------------------------------------------------------------------ streets
func build_streets(town_root: Node3D) -> void:
	var earth := lib_mat("earth.floor.packed", 2.4)
	var track := lib_mat("earth.floor.packed", 2.4, Vector3(1.08, 0.98, 0.88), 0.6)
	var mb := MeshBuild.new()
	var tb := MeshBuild.new()
	var lift := {"avenue": 0.15, "main": 0.135, "side": 0.12, "alley": 0.105}
	var ways: Array = laid.get("ways", [])
	if junction_patches:
		# THE JUNCTIONS (2026-12-17; krator/kways.gd): each way cut where another meets it, each piece's strip stopped at its
		# junction's mouth, one patch filling the junction, so strips no longer overlap there; a free end keeps its round cap
		var G := KWays.graph(ways)
		var J := KWays.mouths(G)
		var r_at := {}   # "edge:end" -> the arm's mouth
		for j_v: Variant in J:
			for A: Dictionary in ((j_v as Dictionary)["arms"] as Array):
				r_at["%d:%d" % [int(A["edge"]), int(A["end"])]] = float(A["r"])
		var rows := {}
		var e_lift := {}
		var drawn_ways := {}   # the laid ways drawn (street_ways: a way cut at its junctions is still one way)
		var edges: Array = G["edges"]
		for e in edges.size():
			var ed: Dictionary = edges[e]
			var r0 := float(r_at.get("%d:0" % e, 0.0))
			var r1 := float(r_at.get("%d:1" % e, 0.0))
			var lf := float(lift.get(str(ed["cls"]), 0.06)) + 0.0015 * (int(ed["way"]) % 7)
			e_lift[e] = lf
			var pts := KWays.trimmed(ed["pts"], r0, r1)
			var arr: Array = []
			for q in pts:
				arr.append([q.x, q.y])
			var ends := _strip(mb, arr, float(ed["w"]), lf, [r0 <= 0.0, r1 <= 0.0])
			rows["%d:0" % e] = ends[0]
			rows["%d:1" % e] = ends[1]
			stats["street_strips"] += 1
			drawn_ways[int(ed["way"])] = true
		# a lane no longer than its junction is wide has no edge there (kways.gd graph): drawn whole, or the ground lay bare between a
		# bridge's deck and the patch (Theodiga's falls village, 1.3 m, 2026-12-24)
		for i in ways.size():
			var w1: Dictionary = ways[i]
			if drawn_ways.has(i) or (w1.get("pts", []) as Array).size() < 2:
				continue
			_strip(mb, w1["pts"], float(w1.get("w", 5.0)), float(lift.get(str(w1.get("cls", "side")), 0.06)) + 0.0015 * (i % 7))
			stats["street_strips"] += 1
			drawn_ways[i] = true
		stats["street_ways"] = drawn_ways.size()
		for j_v: Variant in J:
			if _junction_patch(mb, j_v, rows, e_lift, edges):
				stats["junction_patches"] = int(stats.get("junction_patches", 0)) + 1
			else:
				stats["junctions_bare"] = int(stats.get("junctions_bare", 0)) + 1
	else:
		var wi := 0
		for w_v: Variant in ways:
			var w: Dictionary = w_v
			_strip(mb, w["pts"], float(w.get("w", 5.0)), float(lift.get(str(w.get("cls", "side")), 0.06)) + 0.0015 * (wi % 7))
			wi += 1
			stats["street_strips"] += 1
			stats["street_ways"] += 1
	var gmeta: Dictionary = ground.get("meta")
	for t_v: Variant in ((gmeta.get("tracks", {}) as Dictionary).values()):
		var pts2: Array = []
		for p_v: Variant in (t_v as Array):
			pts2.append([float((p_v as Array)[0]), float((p_v as Array)[1])])
		_strip(tb, pts2, 7.0, 0.05)
		stats["street_strips"] += 1
	_mi(town_root, "Streets", mb.mesh(earth), false)
	_mi(town_root, "Tracks", tb.mesh(track), false)
	_keep(mb)
	_keep(tb)


## a continuous, corner-smoothed, mitered, 4-column ground-hugging strip along pts, `w` wide, `lift` over the ground; `caps`
## [start, end] round an open end off (a junction's patch meets it there). Returns its two end rows (the 7 vertices of its
## cross-section at each open end, skirts included; [] where closed), which a junction's patch joins
func _strip(mb: MeshBuild, pts: Array, w: float, lift: float, caps: Array = [true, true]) -> Array:
	if pts.size() < 2:
		return [[], []]
	var raw: Array[Vector2] = []
	for p_v: Variant in pts:
		var p_arr := p_v as Array
		var q := Vector2(float(p_arr[0]), float(p_arr[1]))
		if raw.is_empty() or raw[-1].distance_to(q) > 0.05:
			raw.append(q)
	if raw.size() < 2:
		return [[], []]
	var closed := raw.size() >= 3 and raw[0].distance_to(raw[-1]) < 0.65
	if closed and raw.size() > 3:
		raw.pop_back()
	# Two gentle corner-rounding passes on interior bends (> ~8 deg) so sharp polylines curve cleanly without moving endpoints
	for _pass in range(2):
		var m := raw.size()
		if m < 3:
			break
		var sm: Array[Vector2] = []
		for i in range(m):
			if not closed and (i == 0 or i == m - 1):
				sm.append(raw[i])
				continue
			var p_prev := raw[(i - 1 + m) % m]
			var p_cur := raw[i]
			var p_next := raw[(i + 1) % m]
			var v_in := p_cur - p_prev
			var v_out := p_next - p_cur
			var l_in := v_in.length()
			var l_out := v_out.length()
			if l_in < 0.25 or l_out < 0.25 or (v_in / l_in).dot(v_out / l_out) > 0.99:
				sm.append(p_cur)
				continue
			var cut_in := minf(2.4, l_in * 0.30)
			var cut_out := minf(2.4, l_out * 0.30)
			sm.append(p_cur - (v_in / l_in) * cut_in)
			sm.append(p_cur + (v_out / l_out) * cut_out)
		raw = sm
	# Resample longitudinally every ~2.0 m
	var line: Array[Vector2] = []
	var seg_cnt := raw.size() if closed else (raw.size() - 1)
	for i in range(seg_cnt):
		var a := raw[i]
		var b := raw[(i + 1) % raw.size()]
		var L := a.distance_to(b)
		if L < 0.04:
			continue
		var steps := maxi(1, int(ceil(L / 2.0)))
		for s in range(steps):
			line.append(a.lerp(b, float(s) / float(steps)))
	if not closed:
		line.append(raw[-1])
	var n_pts := line.size()
	if n_pts < 2:
		return [[], []]
	# Compute continuous mitered half-width vectors at every station so outer curve edges never split open
	var hw := w * 0.5
	var seg_n: Array[Vector2] = []
	var n_segs := n_pts if closed else (n_pts - 1)
	for i in range(n_segs):
		var d := line[(i + 1) % n_pts] - line[i]
		var dl := d.length()
		var dir := (d / dl) if dl > 1e-5 else Vector2.RIGHT
		seg_n.append(Vector2(-dir.y, dir.x))
	var miters: Array[Vector2] = []
	miters.resize(n_pts)
	for i in range(n_pts):
		var n0: Vector2
		var n1: Vector2
		if closed:
			n0 = seg_n[(i - 1 + n_segs) % n_segs]
			n1 = seg_n[i % n_segs]
		elif i == 0:
			n0 = seg_n[0]
			n1 = seg_n[0]
		elif i == n_pts - 1:
			n0 = seg_n[n_segs - 1]
			n1 = seg_n[n_segs - 1]
		else:
			n0 = seg_n[i - 1]
			n1 = seg_n[i]
		var bis := n0 + n1
		bis = bis.normalized() if bis.length_squared() > 1e-6 else n1
		var m_sc := clampf(1.0 / maxf(0.55, bis.dot(n1)), 1.0, 1.65)
		miters[i] = bis * (hw * m_sc)
	# Upper envelope of _gy and its +-1.8 m terrain-grid triangle diagonals so coarse ground-mesh diagonals never poke through curved hillside streets
	var road_y := func(qx: float, qz: float) -> float:
		var h0 := _gy(qx, qz)
		var hd1 := 0.5 * (_gy(qx - 1.8, qz - 1.8) + _gy(qx + 1.8, qz + 1.8))
		var hd2 := 0.5 * (_gy(qx - 1.8, qz + 1.8) + _gy(qx + 1.8, qz - 1.8))
		return maxf(h0, maxf(hd1, hd2))
	# Build 7-vertex transverse cross-sections (tucked -0.18 m outer verge skirts + 5 carriageway columns) so roads never clip OR float
	var cols := [-1.08, -1.0, -0.5, 0.0, 0.5, 1.0, 1.08]
	var rings: Array = []
	rings.resize(n_pts)
	for i in range(n_pts):
		var c_pt := line[i]
		var mv := miters[i]
		var row: Array[Vector3] = []
		for t: float in cols:
			var q := c_pt + mv * t
			if absf(t) > 1.01:
				row.append(Vector3(q.x, _gy(q.x, q.y) - 0.18, q.y))
			else:
				var crown := 0.038 * (1.0 - t * t)
				row.append(Vector3(q.x, road_y.call(q.x, q.y) + lift + crown, q.y))
		rings[i] = row
	for i in range(n_segs):
		var r0: Array = rings[i]
		var r1: Array = rings[(i + 1) % n_pts]
		for k in range(cols.size() - 1):
			mb.quad(r0[k], r1[k], r1[k + 1], r0[k + 1], Vector3.UP)
	# Draped semicircular endcaps at open endpoints so T-junctions onto curved parent avenues never leave corner notches
	if not closed:
		var cap_steps := 6
		for end_idx in [0, n_pts - 1]:
			if not bool(caps[0 if end_idx == 0 else 1]):
				continue
			var c2 := line[end_idx]
			var out_dir: Vector2
			var n_end: Vector2
			if end_idx == 0:
				out_dir = (line[0] - line[1]).normalized()
				n_end = seg_n[0]
			else:
				out_dir = (line[n_pts - 1] - line[n_pts - 2]).normalized()
				n_end = seg_n[n_segs - 1]
			var pc := Vector3(c2.x, road_y.call(c2.x, c2.y) + lift + 0.038, c2.y)
			var sign_n := -1.0 if end_idx == 0 else 1.0
			var prev_v := Vector3.ZERO
			var prev_sk := Vector3.ZERO
			for s in range(cap_steps + 1):
				var ang := -PI * 0.5 + PI * float(s) / float(cap_steps)
				var dir_a := out_dir * cos(ang) + n_end * (sin(ang) * sign_n)
				var rim2 := c2 + dir_a * hw
				var sk2 := c2 + dir_a * (hw * 1.08)
				var cur_v := Vector3(rim2.x, road_y.call(rim2.x, rim2.y) + lift, rim2.y)
				var cur_sk := Vector3(sk2.x, _gy(sk2.x, sk2.y) - 0.18, sk2.y)
				if s > 0:
					mb.tri(pc, prev_v, cur_v, Vector3.UP)
					mb.quad(prev_v, cur_v, cur_sk, prev_sk, Vector3.UP)
				prev_v = cur_v
				prev_sk = cur_sk
	if closed:
		return [[], []]
	return [rings[0], rings[n_pts - 1]]


## THE JUNCTION'S PATCH (2026-12-17; krator/kways.gd mouths): one surface over a junction, from each arm's strip end (its own
## vertices, so the seams are shared) round the corners between the arms (a curve from one arm's side to the next's, draped,
## with a tucked verge as the strips have), up to a crown over the junction's middle; drawn at its arms' own lifts, so the
## strips no longer overlap there. `rows` the strips' end rows ("edge:end"), `e_lift` each edge's lift; `edges` the graph's. An
## arm with no row (a closed way) is passed over; false where none has one.
## The fill is draped in PATCH_STEP steps: a patch is up to 24 m across, and with one ring between its middle and its edge the
## ground's swells came up through it (Solta's street corners, 2026-12-22)
func _junction_patch(mb: MeshBuild, J: Dictionary, rows: Dictionary, e_lift: Dictionary, edges: Array = []) -> bool:
	var p: Vector2 = J["p"]
	var arms: Array = J["arms"]
	var road_y := func(qx: float, qz: float) -> float:
		var h0 := _gy(qx, qz)
		var hd1 := 0.5 * (_gy(qx - 1.8, qz - 1.8) + _gy(qx + 1.8, qz + 1.8))
		var hd2 := 0.5 * (_gy(qx - 1.8, qz + 1.8) + _gy(qx + 1.8, qz - 1.8))
		return maxf(h0, maxf(hd1, hd2))
	# each arm's mouth: its five tread vertices right to left (seen looking out along the arm), its two skirts
	var mouths: Array = []
	var lift_max := 0.0
	var hw_max := 0.0
	for A: Dictionary in arms:
		var row: Array = rows.get("%d:%d" % [int(A["edge"]), int(A["end"])], [])
		if row.size() != 7:
			continue
		var dir: Vector2 = A["dir"]
		var left := Vector2(-dir.y, dir.x)
		var m := Vector2((row[3] as Vector3).x, (row[3] as Vector3).z)
		var tread: Array = row.slice(1, 6)
		tread.sort_custom(func(a: Vector3, b: Vector3) -> bool: return (Vector2(a.x, a.z) - m).dot(left) < (Vector2(b.x, b.z) - m).dot(left))
		var sk_r: Vector3 = row[0] if (Vector2((row[0] as Vector3).x, (row[0] as Vector3).z) - m).dot(left) < 0.0 else row[6]
		var sk_l: Vector3 = row[6] if sk_r == row[0] else row[0]
		var lf := float(e_lift.get(int(A["edge"]), 0.06))
		mouths.append({"tread": tread, "sk_r": sk_r, "sk_l": sk_l, "dir": dir, "lift": lf, "arm": A})
		lift_max = maxf(lift_max, lf)
		hw_max = maxf(hw_max, float(A["hw"]))
	if mouths.is_empty():
		return false
	# the boundary, counter-clockwise: each mouth right to left, then the corner to the next mouth's right side
	var loop: Array[Vector3] = []
	var k := mouths.size()
	for i in k:
		var M: Dictionary = mouths[i]
		var N: Dictionary = mouths[(i + 1) % k]
		for v: Vector3 in (M["tread"] as Array):
			loop.append(v)
		var a3: Vector3 = (M["tread"] as Array)[4]
		var b3: Vector3 = (N["tread"] as Array)[0]
		var a := Vector2(a3.x, a3.z)
		var b := Vector2(b3.x, b3.z)
		var da: Vector2 = M["dir"]
		var db: Vector2 = N["dir"]
		var c := (a + b) * 0.5
		var x: Variant = Geometry2D.line_intersects_line(a, da, b, db)
		if x != null and (x as Vector2).distance_to(p) < 2.5 * hw_max and (da.dot(db) > KWays.STRAIGHT_COS):
			c = x
		var lf := 0.5 * (float(M["lift"]) + float(N["lift"]))
		var prev_top := a3
		var prev_sk: Vector3 = M["sk_l"]
		var n_c := 4 if a.distance_to(b) > 0.6 else 0
		if junction_fill and n_c > 0:
			n_c = maxi(n_c, int(ceil((a.distance_to(c) + c.distance_to(b)) / PATCH_STEP)))
		for s in range(1, n_c + 2):
			var t := float(s) / float(n_c + 1)
			var top: Vector3
			var sk: Vector3
			if s == n_c + 1:
				top = b3
				sk = N["sk_r"]
			else:
				var q := a * (1.0 - t) * (1.0 - t) + c * 2.0 * (1.0 - t) * t + b * t * t
				top = Vector3(q.x, float(road_y.call(q.x, q.y)) + lf, q.y)
				var out_d := (q - p).normalized() if q.distance_to(p) > 1e-3 else Vector2.RIGHT
				var qs := q + out_d * maxf(0.3, hw_max * 0.08)
				sk = Vector3(qs.x, _gy(qs.x, qs.y) - 0.18, qs.y)
				loop.append(top)
			mb.quad(prev_top, top, sk, prev_sk, Vector3.UP)
			prev_top = top
			prev_sk = sk
	# the fill: a crown over the middle, a ring halfway, the boundary
	var cy := float(road_y.call(p.x, p.y))
	var C3 := Vector3(p.x, cy + lift_max + 0.038, p.y)
	var m2 := loop.size()
	var far := 0.0
	for v: Vector3 in loop:
		far = maxf(far, Vector2(v.x, v.z).distance_to(p))
	var rings := maxi(2, int(ceil(far / PATCH_STEP))) if junction_fill else 2
	var rise := PackedFloat32Array()      # each boundary vertex over the road's own ground
	for v: Vector3 in loop:
		rise.append(v.y - float(road_y.call(v.x, v.z)))
	var last: Array[Vector3] = []
	for r in range(1, rings + 1):
		var t := float(r) / float(rings)
		var ring: Array[Vector3] = []
		for vi in m2:
			var v := loop[vi]
			if r == rings:
				ring.append(v)
				continue
			var iq := p.lerp(Vector2(v.x, v.z), t)
			var over := lerpf(C3.y - cy, rise[vi], t)
			ring.append(Vector3(iq.x, float(road_y.call(iq.x, iq.y)) + over, iq.y))
		for i in m2:
			var j := (i + 1) % m2
			if r == 1:
				mb.tri(C3, ring[i], ring[j], Vector3.UP)
			else:
				mb.quad(last[i], ring[i], ring[j], last[j], Vector3.UP)
		last = ring
	if junction_fill and not edges.is_empty():
		_patch_stubs(mb, p, loop, mouths, edges)
	return true


## the arms' carriageway between their mouths and the junction that the patch's fan does not reach (streets meeting at a sharp
## angle: their mouths overlap, and the fan is thin beside them): that arm's own strip run on to the junction, a finger under
## the patch
func _patch_stubs(mb: MeshBuild, p: Vector2, loop: Array[Vector3], mouths: Array, edges: Array) -> void:
	var fan: Array[Vector2] = []
	for v: Vector3 in loop:
		fan.append(Vector2(v.x, v.z))
	for M: Dictionary in mouths:
		var A: Dictionary = M["arm"]
		var ed: Dictionary = edges[int(A["edge"])]
		var L := float(ed["len"])
		var r := minf(float(A["r"]), L)
		var stub := KWays._sub(ed["pts"], 0.0, r) if int(A["end"]) == 0 else KWays._sub(ed["pts"], L - r, L)
		if stub.size() < 2 or r < 0.5:
			continue
		var bare := false
		var hw := float(A["hw"])
		var n := maxi(1, int(ceil(r)))
		for k in n:
			var s := (float(k) + 0.5) * r / float(n)
			var q := KWays._at(stub, s)
			var d := (KWays._at(stub, minf(s + 0.3, r)) - KWays._at(stub, maxf(s - 0.3, 0.0))).normalized()
			for u: float in [-0.85, -0.45, 0.45, 0.85]:
				var c := q + Vector2(-d.y, d.x) * (u * hw)
				var hit := false
				for i in fan.size():
					# (or a finger beside it: a point on the edge two of the fan's triangles share is in neither)
					if Geometry2D.point_is_inside_triangle(c, p, fan[i], fan[(i + 1) % fan.size()]) \
							or Geometry2D.point_is_inside_triangle(c + Vector2(0.021, 0.013), p, fan[i], fan[(i + 1) % fan.size()]):
						hit = true
						break
				if not hit:
					bare = true
					break
			if bare:
				break
		if bare:
			var arr: Array = []
			for q in stub:
				arr.append([q.x, q.y])
			_strip(mb, arr, hw * 2.0, float(M["lift"]) - 0.015, [false, false])
			stats["junction_stubs"] = int(stats.get("junction_stubs", 0)) + 1


# ------------------------------------------------------------------------------------------------------------ gardens
func build_gardens(flora_root: Node3D) -> void:
	var fm := ShaderMaterial.new()
	fm.shader = FIELD_SHADER
	fm.set_shader_parameter("soil_albedo", _lib_tex("earth.floor.packed", "albedo.jpg"))
	fm.set_shader_parameter("soil_normal", _lib_tex("earth.floor.packed", "normal.jpg", true))
	var FV := PackedVector3Array()
	var FN := PackedVector3Array()
	var FU := PackedVector2Array()
	var FC := PackedFloat32Array()
	var FI := PackedInt32Array()
	var crop_code := {"dates": 0.0, "fodder": 1.0, "grain": 2.0}
	var palm_cells := {}   # "variant|cx|cz" -> transforms
	var live_n := 0
	var dead: Array = []
	var fi := 0
	for f_v: Variant in (laid.get("fields", []) as Array):
		var f: Dictionary = f_v
		var cx: float = f["x"]
		var cz: float = f["z"]
		var ry: float = f["ry"]
		var w: float = f["w"]
		var d: float = f["d"]
		var is_burnt: bool = bool(f["burnt"])
		var code: float = 3.0 if is_burnt else float(crop_code.get(str(f["crop"]), 0.0))
		var c := cos(ry)
		var s := sin(ry)
		var nu: int = maxi(2, int(ceil(w / 4.0)))
		var nv: int = maxi(2, int(ceil(d / 4.0)))
		var pt := func(u: float, v: float) -> Vector3:
			var x: float = cx + u * c + v * s
			var z: float = cz - u * s + v * c
			return Vector3(x, _gy(x, z) + 0.035, z)
		var base_i: int = FV.size()
		for j in range(nv + 1):
			for i in range(nu + 1):
				var uu: float = -w * 0.5 + w * i / nu
				var vv: float = -d * 0.5 + d * j / nv
				FV.append(pt.call(uu, vv))
				FN.append(Vector3.UP)
				FU.append(Vector2(uu + w * 0.5, vv + d * 0.5))
				FC.append_array([code, 0.0, 0.0, 0.0])
		_plot_ranges[str(f["id"])] = [base_i, (nu + 1) * (nv + 1)]
		for j in range(nv):
			for i in range(nu):
				var a: int = base_i + j * (nu + 1) + i
				# x along the plot's width (u), z along its depth (v): (a, a+1, a+nu+1) faces up wound clockwise
				FI.append_array([a, a + 1, a + nu + 1, a + 1, a + nu + 2, a + nu + 1])
		stats["plots"] += 1
		if str(f["crop"]) == "dates":
			var sp := 7.0
			var rowu := -w * 0.5 + 3.0
			var k := 0
			while rowu < w * 0.5 - 2.0:
				var rowv := -d * 0.5 + 3.0
				while rowv < d * 0.5 - 2.0:
					var h01: float = _hash01(fi, k)
					var x2: float = cx + rowu * c + rowv * s
					var z2: float = cz - rowu * s + rowv * c
					var xf := Transform3D(Basis(Vector3.UP, h01 * TAU).scaled(Vector3.ONE * (0.75 + 0.35 * h01)), Vector3(x2, _gy(x2, z2) - 0.05, z2))
					if is_burnt:
						dead.append(xf)
					else:
						# the palms in 120 m cells (the perf gate, E5): a cell behind the camera or out of the sun's cascades is
						# culled; one set of MultiMeshes over every garden was drawn and shadowed whole from anywhere
						var gk := "%d|%d|%d" % [k % 2, int(floor(x2 / CHUNK_M)), int(floor(z2 / CHUNK_M))]
						if not palm_cells.has(gk):
							palm_cells[gk] = []
						_plot_palms_add(str(f["id"]), gk, (palm_cells[gk] as Array).size(), xf)
						(palm_cells[gk] as Array).append(xf)
						live_n += 1
					k += 1
					rowv += sp
				rowu += sp
		fi += 1
	var farr := []
	farr.resize(Mesh.ARRAY_MAX)
	farr[Mesh.ARRAY_VERTEX] = FV
	farr[Mesh.ARRAY_NORMAL] = FN
	farr[Mesh.ARRAY_TEX_UV] = FU
	farr[Mesh.ARRAY_CUSTOM0] = FC
	farr[Mesh.ARRAY_INDEX] = FI
	var fmesh := ArrayMesh.new()
	fmesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, farr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	fmesh.surface_set_material(0, fm)
	_mi(flora_root, "GardenPlots", fmesh, false)
	_garden_mesh = fmesh
	_garden_arrays = farr
	_garden_mat = fm
	var palm := _load_palm()
	if not palm.is_empty():
		var keys: Array = palm_cells.keys()
		keys.sort()
		for gk: String in keys:
			var variant: String = "p0" if gk.begins_with("0|") else "p1"
			_palm_groups[gk] = []
			for si in range((palm[variant] as Array).size()):
				(_palm_groups[gk] as Array).append(_mm(flora_root, "DatePalm_%s_s%d" % [gk.replace("|", "_"), si], (palm[variant] as Array)[si], palm_cells[gk]))
		# dead palms: the trunk alone, charred. Room for every palm, so a raid can burn more (visible_instance_count grows); the
		# spare slots sit at the gardens' middle so the batch's bounds stay the gardens'
		if palm.has("trunk0"):
			var tm: Mesh = (palm["trunk0"] as Mesh).duplicate()
			tm.surface_set_material(0, _charred_bark())
			var cap: Array = dead.duplicate()
			var park: Vector3 = (dead[0] as Transform3D).origin if not dead.is_empty() else Vector3(0, _gy(0, 0) - 2.0, 0)
			for i in range(live_n):
				cap.append(Transform3D(Basis.from_scale(Vector3.ONE * 0.001), park))
			_dead_mmi = _mm(flora_root, "DeadPalms", tm, cap)
			if _dead_mmi != null:
				_dead_mmi.multimesh.visible_instance_count = dead.size()
	stats["palms"] = live_n
	stats["palm_cells"] = palm_cells.size()
	stats["dead_palms"] = dead.size()


## a hash in [0, 1) of two integers (the palms' turn and size): integer arithmetic, never a sin hash (CLAUDE.md)
func _hash01(a: int, b: int) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ 0x5bd1e995
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	h = h ^ (h >> 16)
	return float(h & 0xFFFFFF) / float(0x1000000)


func _charred_bark() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = BARK_SHADER
	m.set_shader_parameter("has_tex", true)
	m.set_shader_parameter("albedo_tex", _flora_tex("bark_palm.webp"))
	m.set_shader_parameter("colour", Vector3(0.05, 0.04, 0.035))
	m.set_shader_parameter("srgb_vcol", true)
	return m


func _flora_tex(fn: String) -> Texture2D:
	if mats.has("ftex|" + fn):
		return mats["ftex|" + fn]
	var img := Image.new()
	if img.load_webp_from_buffer(FileAccess.get_file_as_bytes(FLORA_TEX + fn)) != OK:
		return null
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	mats["ftex|" + fn] = t
	return t


## the region's date palm (godot/data/catch-bowl/flora-mantis: world.glb items named in world.json 'flora/date_palm|v/...'),
## its trunk on bark.gdshader and its fronds on foliage.gdshader with the region's own palm textures
func _load_palm() -> Dictionary:
	var wj: Variant = JSON.parse_string(FileAccess.get_file_as_string(FLORA + "world.json"))
	if not (wj is Dictionary):
		return {}
	var want := {}
	for it_v: Variant in ((wj as Dictionary)["items"] as Array):
		var it: Dictionary = it_v
		var nm: String = str(it["name"])
		if nm.begins_with("flora/date_palm|"):
			want[str((it["glb"] as Dictionary)["node"])] = {"v": int(nm.substr(16, 1)), "leaf": nm.contains("/leaf#")}
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(FLORA + "world.glb", st) != OK:
		return {}
	var scene: Node = doc.generate_scene(st)
	var bark := ShaderMaterial.new()
	bark.shader = BARK_SHADER
	bark.set_shader_parameter("has_tex", true)
	bark.set_shader_parameter("albedo_tex", _flora_tex("bark_palm.webp"))
	bark.set_shader_parameter("colour", Vector3(0.42, 0.33, 0.24) * 1.85)
	bark.set_shader_parameter("srgb_vcol", true)
	var leaf := ShaderMaterial.new()
	leaf.shader = FOLIAGE_SHADER
	leaf.set_shader_parameter("has_tex", true)
	leaf.set_shader_parameter("albedo_tex", _flora_tex("leaf_palm.webp"))
	leaf.set_shader_parameter("colour", Vector3(0.20, 0.27, 0.10) * 1.42)
	leaf.set_shader_parameter("flip_v", true)
	leaf.set_shader_parameter("alpha_test", 0.36)
	leaf.set_shader_parameter("srgb_vcol", true)
	leaf.set_shader_parameter("sway_a", 0.05)
	leaf.set_shader_parameter("sway_w", Vector3(0.0, 1.0, 0.0))
	leaf.set_shader_parameter("back_light", 0.34)
	var out := {"p0": [], "p1": []}
	for nd in scene.find_children("*", "MeshInstance3D", true, false):
		var key: String = str((nd as Node).name)
		var parent_name: String = str((nd as Node).get_parent().name) if (nd as Node).get_parent() != null else ""
		var hit: Variant = want.get(key, want.get(parent_name, null))
		if hit == null:
			continue
		var src: Mesh = (nd as MeshInstance3D).mesh
		for si in range(src.get_surface_count()):
			var am := ArrayMesh.new()
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, src.surface_get_arrays(si))
			am.surface_set_material(0, leaf if bool((hit as Dictionary)["leaf"]) else bark)
			(out["p%d" % int((hit as Dictionary)["v"])] as Array).append(am)
			if not bool((hit as Dictionary)["leaf"]) and int((hit as Dictionary)["v"]) == 0:
				out["trunk0"] = am
	scene.free()
	return out


# ------------------------------------------------------------------------------------------------------------ the tanks
func build_tanks(water_root: Node3D) -> void:
	var brick := lib_mat("brick.mud.coursed", 1.92)
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = e_v
		if str(e.get("kind", "")) != "tanks":
			continue
		var cx: float = e["x"]
		var cz: float = e["z"]
		var r: float = float(e.get("r", 16.0))
		var gmeta: Dictionary = ground.get("meta")
		var leat_pts: Array = (gmeta["leat"] as Dictionary)["pts"]
		var lvl: float = float((leat_pts[-1] as Array)[2]) - 0.25    # the tanks fill to the leat's water: gravity, not a pump
		var mb := MeshBuild.new()
		var segs := 28
		for i in range(segs):
			var a0 := TAU * i / segs
			var a1 := TAU * (i + 1) / segs
			var y0 := minf(_gy(cx + r * cos(a0), cz + r * sin(a0)), lvl) - 1.0
			var top := lvl + 0.6
			for ring in [[r, 1.0], [r - 0.7, -1.0]]:
				var rr: float = ring[0]
				var sgn: float = ring[1]
				var p0 := Vector3(cx + rr * cos(a0), y0, cz + rr * sin(a0))
				var p1 := Vector3(cx + rr * cos(a1), y0, cz + rr * sin(a1))
				mb.quad(p0, p1, Vector3(p1.x, top, p1.z), Vector3(p0.x, top, p0.z), Vector3(cos(a0), 0, sin(a0)) * sgn)
			mb.quad(Vector3(cx + r * cos(a0), top, cz + r * sin(a0)), Vector3(cx + r * cos(a1), top, cz + r * sin(a1)),
				Vector3(cx + (r - 0.7) * cos(a1), top, cz + (r - 0.7) * sin(a1)), Vector3(cx + (r - 0.7) * cos(a0), top, cz + (r - 0.7) * sin(a0)), Vector3.UP)
		_mi(water_root, "TankRing", mb.mesh(brick))
		var disc := CylinderMesh.new()
		disc.top_radius = r - 0.7
		disc.bottom_radius = r - 0.7
		disc.height = 0.05
		disc.radial_segments = 32
		var wm := ShaderMaterial.new()
		wm.shader = STILL_SHADER
		disc.material = wm
		var wmi := _mi(water_root, "TankWater", disc, false)
		wmi.position = Vector3(cx, lvl, cz)


# ------------------------------------------------------------------------------------------------------------ colliders
## a town's hook for a hollow lot: add its wall boxes with add_box.call(centre, size, ry) or its own shapes to body, and
## return how many (0 = the lot takes the one solid footprint box)
func _lot_colliders(_L: Dictionary, _add_box: Callable, _body: StaticBody3D) -> int:
	return 0


## volumetric colliders (godot/CLAUDE.md rule 3: never a one-sided trimesh for walls): a box per building on its footprint,
## the gate-houses as two boxes either side of a 4.4 m passage, a box along every wall run (the built 5.4 m, the footing 0.9 m)
func build_colliders(parent: Node3D) -> void:
	var body := StaticBody3D.new()
	body.name = "TownCollision"
	parent.add_child(body)
	var n := 0
	var add_box := func(c: Vector3, size: Vector3, ry: float) -> void:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.UP, ry), c)
		body.add_child(cs)
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		var key: String = str(L["key"])
		var ry: float = float(L.get("ry", 0.0))
		var y: float = float(L["y"])
		var dims: Dictionary = _kit_dims(str(L.get("kit", "dasri")), key)
		var w: float = float(dims.get("w", 8.0))
		var d: float = float(dims.get("d", 8.0))
		var h: float = float(dims.get("h", 6.0))
		if key.begins_with("tn-camp"):
			continue   # the halt is a camp of loose tents and wagons: walked through, not round
		if key == "ds_jabal_bazaar_gate":
			var side: float = (w - 4.4) * 0.5
			for sgn in [-1.0, 1.0]:
				var off := Vector3((2.2 + side * 0.5) * sgn, 0, 0).rotated(Vector3.UP, ry)
				add_box.call(Vector3(float(L["x"]), y + h * 0.5, float(L["z"])) + off, Vector3(side, h, d), ry)
				n += 1
			continue
		var own := _lot_colliders(L, add_box, body)
		if own > 0:
			n += own   # a hollow building a town collides by its walls (er_town: the caravan stable)
			continue
		add_box.call(Vector3(float(L["x"]), y + h * 0.5, float(L["z"])), Vector3(w * 0.92, h, d * 0.92), ry)
		n += 1
	for r_v: Variant in (laid.get("wall", []) as Array):
		var r: Dictionary = r_v
		if r.get("gate") != null:
			continue
		var a := Vector2(float((r["a"] as Array)[0]), float((r["a"] as Array)[1]))
		var b := Vector2(float((r["b"] as Array)[0]), float((r["b"] as Array)[1]))
		var m := (a + b) * 0.5
		var hh: float = WALL_H if bool(r["built"]) else 0.9
		var yb: float = minf(float(r["ya"]), float(r["yb"]))
		add_box.call(Vector3(m.x, yb + hh * 0.5 - 0.6, m.y), Vector3(a.distance_to(b) + 0.4, hh + 1.2, WALL_BASE * 1.6), atan2(-(b - a).y, (b - a).x))
		n += 1
	stats["colliders"] = n


# ------------------------------------------------------------------------------------------------------------ solids
## kit pieces walked on, not round (a landing stage is a slab), and the camps walked through: no solid
const WALKED_ON_KEYS := ["et_quay", "et_dock", "et_canal_landing", "et_fish_landing", "et_ferry_landing"]
var _fight_solids: KTownSolids = null


## the town's solids for a fight (krator/combat/ktown_solids.gd), from the records its colliders are built from: every
## plan lot on its kit piece's footprint (the gate-houses as two blocks either side of their passage), every wall run
## but the gates', and what a town adds of its own (_more_solids: its furniture records, its modular houses). Built once
func fight_solids() -> KTownSolids:
	if _fight_solids != null:
		return _fight_solids
	var S := KTownSolids.new()
	var gates: Array = []
	S.add_lots(_plan_lots(), func(L: Dictionary) -> Vector3:
		var key := str(L["key"])
		if key.begins_with("tn-camp") or key in WALKED_ON_KEYS:
			return Vector3.ZERO
		if key == "ds_jabal_bazaar_gate":
			gates.append(L)
			return Vector3.ZERO
		var dims: Dictionary = _kit_dims(str(L.get("kit", default_kit)), key)
		return Vector3(float(dims.get("w", L.get("w", 8.0))), float(dims.get("d", L.get("d", 8.0))), float(dims.get("h", L.get("h", 6.0)))))
	for g_v: Variant in gates:
		var g: Dictionary = g_v
		var dims: Dictionary = _kit_dims(str(g.get("kit", "dasri")), str(g["key"]))
		var w := float(dims.get("w", GATE_W))
		var d := float(dims.get("d", 8.6))
		var h := float(dims.get("h", 6.0))
		var ry := float(g.get("ry", 0.0))
		var y := float(g["y"])
		var side := (w - 4.4) * 0.5
		for sgn: float in [-1.0, 1.0]:
			var off := Vector3((2.2 + side * 0.5) * sgn, 0.0, 0.0).rotated(Vector3.UP, ry)
			S.add_box("lot:%s:%d" % [str(g["id"]), int(sgn)], "house", Vector2(float(g["x"]) + off.x, float(g["z"]) + off.z), side, d * 0.92, ry, y - 0.3, y + h)
	S.add_wall_runs(laid.get("wall", []) as Array, WALL_H, 0.9, WALL_BASE * 1.6)
	_more_solids(S)
	_fight_solids = S
	return S


## a town's own solids besides its plan's lots and wall (xa_furnish records, modular houses): none here
func _more_solids(_S: KTownSolids) -> void:
	pass


func _kit_dims(kit: String, key: String) -> Dictionary:
	if not mats.has("manifest"):
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/kits/kits-manifest.json"))
		mats["manifest"] = (doc as Dictionary).get("kits", {}) if doc is Dictionary else {}
	var K: Dictionary = (mats["manifest"] as Dictionary).get(kit, {})
	return (K.get("pieces", {}) as Dictionary).get(key, {})


func build_all(town_root: Node3D, wall_root: Node3D, flora_root: Node3D, water_root: Node3D) -> void:
	var steps := [["buildings", func(): build_buildings(town_root)], ["colliders", func(): build_colliders(town_root)],
		["wall", func(): build_wall(wall_root)], ["streets", func(): build_streets(town_root)],
		["gardens", func(): build_gardens(flora_root)], ["tanks", func(): build_tanks(water_root)]]
	# a site without a wall or gardens (Solta's works) skips those steps; Esper has every one
	var has := {"wall": not (laid.get("wall", []) as Array).is_empty(), "gardens": not (laid.get("fields", []) as Array).is_empty(),
		"tanks": (laid.get("extras", []) as Array).any(func(e: Variant) -> bool: return str((e as Dictionary).get("kind", "")) == "tanks")}
	steps = steps.filter(func(st: Variant) -> bool: return bool(has.get(str((st as Array)[0]), true)))
	for s_v: Variant in steps:
		var t0 := Time.get_ticks_msec()
		((s_v as Array)[1] as Callable).call()
		stats["ms_" + str((s_v as Array)[0])] = Time.get_ticks_msec() - t0
	open_gates(true)


## the gardens a raid can burn (stage E4): each plot's vertex range in the plot mesh and its palms
var _garden_mesh: ArrayMesh = null
var _garden_arrays: Array = []
var _garden_mat: ShaderMaterial = null
var _plot_ranges := {}
var _plot_palms := {}
var _palm_groups := {}   # "variant|cx|cz" -> the cell's MultiMeshInstances (one a palm surface)
var _dead_mmi: MultiMeshInstance3D = null


func _plot_palms_add(fid: String, grp: String, idx: int, xf: Transform3D) -> void:
	if not _plot_palms.has(fid):
		_plot_palms[fid] = []
	(_plot_palms[fid] as Array).append([grp, idx, xf])


## a raid burns a plot: the soil charred (the field shader's crop 3), its palms swapped for charred trunks; returns false
## when the plot was burnt already or is unknown
func burn_plot(fid: String) -> bool:
	if not _plot_ranges.has(fid) or _garden_mesh == null:
		return false
	for f_v: Variant in (laid.get("fields", []) as Array):
		var f: Dictionary = f_v
		if str(f["id"]) == fid:
			if bool(f["burnt"]):
				return false
			f["burnt"] = true
	var rg: Array = _plot_ranges[fid]
	var fc: PackedFloat32Array = _garden_arrays[Mesh.ARRAY_CUSTOM0]
	for i in range(int(rg[0]), int(rg[0]) + int(rg[1])):
		fc[i * 4] = 3.0
	_garden_arrays[Mesh.ARRAY_CUSTOM0] = fc
	_garden_mesh.clear_surfaces()
	_garden_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _garden_arrays, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	_garden_mesh.surface_set_material(0, _garden_mat)
	for p_v: Variant in _plot_palms.get(fid, []):
		var p: Array = p_v
		# shrunk where it stood, so its cell's bounds (and its culling) stay the cell's
		var gone := Transform3D(Basis.from_scale(Vector3.ONE * 0.001), (p[2] as Transform3D).origin)
		for mmi_v: Variant in _palm_groups.get(str(p[0]), []):
			if mmi_v != null:
				(mmi_v as MultiMeshInstance3D).multimesh.set_instance_transform(int(p[1]), gone)
		if _dead_mmi != null:
			var mm := _dead_mmi.multimesh
			if mm.visible_instance_count < mm.instance_count:
				mm.set_instance_transform(mm.visible_instance_count, p[2])
				mm.visible_instance_count += 1
	stats["palms"] = int(stats.get("palms", 0)) - (_plot_palms.get(fid, []) as Array).size()
	stats["dead_palms"] = int(stats.get("dead_palms", 0)) + (_plot_palms.get(fid, []) as Array).size()
	_plot_palms.erase(fid)
	return true


## the gate-houses' doors: open by day (the sim shuts them when the bell rings)
func open_gates(open: bool) -> int:
	if city_root == null or not city_root.has_meta("door_rig"):
		return 0
	var rig: Dictionary = city_root.get_meta("door_rig")
	var n := 0
	for d_v: Variant in (rig.get("doors", []) as Array):
		var d: Dictionary = d_v
		if str(d.get("id", "")).contains("es.gate.") or str(d.get("building_id", "")).contains("es.gate."):
			d["target"] = 1.0 if open else 0.0
			d["open"] = 1.0 if open else 0.0
			KratorKitDoors._pose_entry(d)
			n += 1
	KratorKitDoors.tick(rig, 0.05)
	stats["gate_doors"] = n
	return n
