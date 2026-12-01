extends RefCounted
## The valley's hamlets (godot/oidong.gd), drawn from the Xanadu kit's pack (res://data/kits/xanadu.glb, made by
## tools/kit_pack.py; krator/multikit_city.gd lays its prototypes out as it does a city's lots): the valley's villages are
## the Xanadu row in the region's own plan (openworld/oidong-highrift/src/48-world-site.js), and the kit is the hybrid the
## project's Godot rules ask for (native ground and set pieces, the packed cultural kit for the vernacular buildings).
## A hamlet is a LANE with the houses fronting it from both sides and its works round it, and its KIND is its site's
## (openworld/oidong-highrift/tools/valley_places.py, <station>/hamlets.json):
##   terrace   the river's terrace: farmhouses, the granary, the dairy, the pens, a teahouse; the farmyard and the corral
##             behind the rows, an orchard, and the fields beyond them
##   lake      a tarn's shore: the lane along the shore, the houses on its landward side, the boatshed, the net loft and
##             the fish racks on the water's side, the ghat at the water's edge and the dugouts on the water; fish ponds
##   spring    where a beck leaves the hills: a short lane, the watermill turned to the beck, an orchard, fields
##   foot      the foot of the hills: the lane along the contour, the apiary, the pens and the corral, a windmill above
##   balcony   a bench's lip: a few houses and a temple at the lane's head (the white monastery where the name asks for it)
##   knoll     a foothill's brow: the herders' few houses, their pens and corral
## The order of a row's houses, an extra house or works on one row (two hamlets in three), the lane's gaps and which way it
## is mirrored are the hamlet's own (KRand on its id), so no two are the same. Every piece stands on the lowest ground under its footprint (no corner hangs); a piece whose
## footprint falls more than 1.8 m (2.6 m in the hills), or touches water, is left out. THE FIELDS are plots laid on the
## ground beside the hamlet where it is gentle and dry (Esper's plot shader, esper/es_field.gdshader: grain, fodder and
## fallow in rows), in one mesh.
## PLACEMENT ONLY: no people, no interiors; this draws a proposal's sites, it moves nothing in the region's plan or the sim.
## With no pack in the checkout (godot/data/kits/*.glb is git-ignored) the plans are still made (the plants and the sward
## keep out of the footprints, the fields are drawn) and no building is.

const KIT := "xanadu"
const PACK := "res://data/kits/xanadu.glb"
const KRand := preload("res://tests/rand/krand.gd")
const FIELD_SHADER := preload("res://esper/es_field.gdshader")
const SEED := 20261202
## a piece's footprint: width along the lane, depth back from it
const SIZE := {"xa_farmhouse": [30.0, 26.0], "xa_poor_a": [18.0, 16.0], "xa_poor_b": [20.0, 14.0], "xa_poor_c": [14.0, 13.0], "xa_mid_a": [14.0, 14.0],
	"xa_mid_b": [19.0, 19.0], "xa_mid_c": [19.0, 16.0], "xa_granary": [16.0, 16.0], "xa_dairy": [10.0, 7.0], "xa_pens": [14.0, 14.0], "xa_teahouse": [16.0, 16.0],
	"xa_wayside_shrine": [6.0, 6.0], "xa_farm": [56.0, 44.0], "xa_corral": [20.0, 20.0], "xa_watermill": [20.0, 30.0], "xa_windmill": [24.0, 20.0],
	"xa_temple": [34.0, 32.0], "xa_monastery_white": [50.0, 50.0], "xa_apiary": [18.0, 14.0], "xa_boatshed": [18.0, 20.0], "xa_fish_racks": [16.0, 11.0],
	"xa_fishponds": [30.0, 26.0], "xa_net_loft": [18.0, 16.0], "xa_orchard_plot": [30.0, 24.0], "xa_ghat": [24.0, 16.0], "xa_dugout": [2.0, 8.0],
	"xa_vault_pavilion": [8.0, 8.0], "xa_smithy": [20.0, 16.0], "xa_workshop": [22.0, 18.0]}
## the rows by kind: the lane's left and right, then the works: [key, along the lane (0 its middle, 1 its upper end, in half
## lanes), out to the left (metres from the lane's axis, - right), which way it faces ("lane", "up", "down", "out")]
const KINDS := {
	"terrace": {"left": ["xa_farmhouse", "xa_poor_a", "xa_granary", "xa_poor_c", "xa_teahouse"], "right": ["xa_mid_a", "xa_poor_b", "xa_dairy", "xa_farmhouse", "xa_pens"],
		"works": [["xa_wayside_shrine", 1.18, 0.0, "down"], ["xa_farm", -0.2, 66.0, "lane"], ["xa_corral", 0.45, -50.0, "lane"], ["xa_orchard_plot", -0.75, -52.0, "lane"]], "fields": 8, "steep": 1.8},
	"lake": {"left": ["xa_poor_a", "xa_mid_b", "xa_poor_c", "xa_teahouse", "xa_poor_b"], "right": ["xa_boatshed", "xa_net_loft", "xa_fish_racks"],
		"works": [["xa_wayside_shrine", 1.2, 0.0, "down"], ["xa_fishponds", -0.6, 62.0, "lane"]], "fields": 3, "steep": 1.8, "shore": true},
	"spring": {"left": ["xa_poor_a", "xa_mid_a", "xa_poor_c"], "right": ["xa_poor_b", "xa_dairy", "xa_granary"],
		"works": [["xa_wayside_shrine", 1.3, 0.0, "down"], ["xa_watermill", -1.25, -30.0, "lane"], ["xa_orchard_plot", 0.2, 52.0, "lane"]], "fields": 4, "steep": 2.2},
	"foot": {"left": ["xa_farmhouse", "xa_poor_b", "xa_poor_c", "xa_apiary"], "right": ["xa_mid_a", "xa_poor_a", "xa_pens"],
		"works": [["xa_wayside_shrine", 1.25, 0.0, "down"], ["xa_windmill", 0.5, 58.0, "lane"], ["xa_corral", -0.5, -46.0, "lane"], ["xa_orchard_plot", -0.6, 54.0, "lane"]], "fields": 5, "steep": 2.2},
	"balcony": {"left": ["xa_poor_a", "xa_mid_c", "xa_poor_c"], "right": ["xa_mid_a", "xa_poor_b"],
		"works": [["xa_temple", 1.55, 0.0, "down"], ["xa_vault_pavilion", -1.25, 0.0, "up"]], "fields": 0, "steep": 2.6},
	"knoll": {"left": ["xa_poor_c", "xa_poor_a"], "right": ["xa_poor_b", "xa_pens"],
		"works": [["xa_corral", 0.0, 44.0, "lane"], ["xa_wayside_shrine", 1.35, 0.0, "down"]], "fields": 0, "steep": 2.6},
}
const EXTRAS := ["xa_poor_a", "xa_mid_b", "xa_smithy", "xa_poor_c", "xa_workshop", "xa_mid_a"]
const LANE_HALF := 4.5        # the lane's half width, to the houses' fronts
const PLOT := Vector2(46.0, 30.0)
const BAULK := 3.0


static func pack_present() -> bool:
	return FileAccess.file_exists(PACK) and FileAccess.file_exists(PACK + ".json")


## the lowest and the highest ground under a footprint (its centre and four corners)
static func _footing(height_fn: Callable, c: Vector2, ux: Vector2, uz: Vector2, hw: float, hd: float) -> Vector2:
	var lo := INF
	var hi := -INF
	for q: Vector2 in [Vector2.ZERO, Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var p := c + ux * (q.x * hw) + uz * (q.y * hd)
		var h := float(height_fn.call(p.x, p.y))
		lo = minf(lo, h)
		hi = maxf(hi, h)
	return Vector2(lo, hi)


static func _unit(id: String, k: int) -> float:
	return KRand.unit(KRand.mix32(KRand.cell(SEED, id.hash() & 0xFFFF, (id.hash() >> 16) & 0x7FFF) + k * 7919))


## a row's keys in the hamlet's own order (a seeded shuffle)
static func _shuffled(keys: Array, id: String, salt: int) -> Array:
	var out := keys.duplicate()
	for i in range(out.size() - 1, 0, -1):
		var j := int(_unit(id, salt + i) * float(i + 1)) % (i + 1)
		var t: Variant = out[i]
		out[i] = out[j]
		out[j] = t
	return out


## a hamlet's plan. H: its record from hamlets.json ({id, kind, x, z, and for a lake hamlet `water`: the nearest water's
## point, and `water_level`}). `wet_fn(x, z)` is the bake's wet field (over 0.9: water or a bank), `lake_fn(x, z)` returns a
## Dictionary (not empty: water). Returns {"lots", "boxes" (the footprints: [x, z, ry, half width, half depth]), "plots"
## (the fields: [x, z, ry, w, d, crop]), "left_out", "lane": [a, b], "centre", "kind", "id", "yaw"}
static func plan(H: Dictionary, height_fn: Callable, wet_fn: Callable, lake_fn: Callable) -> Dictionary:
	var id := str(H.get("id", "hamlet"))
	var kind := str(H.get("kind", "terrace"))
	var K: Dictionary = KINDS.get(kind, KINDS["terrace"])
	var centre := Vector2(float(H["x"]), float(H["z"]))
	# THE LANE: along the contour at its centre (across the ground's fall); on level ground a bearing of the hamlet's own;
	# a lake hamlet's along its shore, its left the landward side
	var gx := float(height_fn.call(centre.x + 30.0, centre.y)) - float(height_fn.call(centre.x - 30.0, centre.y))
	var gz := float(height_fn.call(centre.x, centre.y + 30.0)) - float(height_fn.call(centre.x, centre.y - 30.0))
	var yaw := atan2(gx, -gz) if Vector2(gx, gz).length() > 0.45 else TAU * _unit(id, 1)
	var u := Vector2(cos(yaw), sin(yaw))
	if bool(K.get("shore", false)) and H.get("water") is Array:
		var w := (Vector2(float((H["water"] as Array)[0]), float((H["water"] as Array)[1])) - centre).normalized()
		u = Vector2(-w.y, w.x)
		if Vector2(-u.y, u.x).dot(w) > 0.0:
			u = -u
	elif _unit(id, 2) < 0.5:
		u = -u                                      # mirrored: which end is the upper
	var n := Vector2(-u.y, u.x)                    # to the lane's left
	var lots: Array = []
	var boxes: Array = []
	var left_out := 0
	var steep := float(K.get("steep", 1.8))
	# the hamlet's own extra: one house or works more on one row or the other (two in three hamlets)
	var left_keys: Array = (K["left"] as Array).duplicate()
	var right_keys: Array = (K["right"] as Array).duplicate()
	var ex := _unit(id, 5)
	if ex < 0.67:
		var extra := str(EXTRAS[int(_unit(id, 6) * float(EXTRAS.size())) % EXTRAS.size()])
		if ex < 0.34:
			left_keys.append(extra)
		else:
			right_keys.append(extra)
	var rows := [[_shuffled(left_keys, id, 10), 1.0], [_shuffled(right_keys, id, 40), -1.0]]
	var lens := [0.0, 0.0]
	var gaps := [[], []]
	for r in range(2):
		for q in range((rows[r][0] as Array).size()):
			var g := 5.0 + 6.0 * _unit(id, 70 + r * 20 + q)
			(gaps[r] as Array).append(g)
			lens[r] = float(lens[r]) + float((SIZE[str((rows[r][0] as Array)[q])] as Array)[0]) + g
	var half: float = maxf(float(lens[0]), float(lens[1])) * 0.5
	var k := 0
	for r in range(2):
		var side := float(rows[r][1])
		var s: float = -float(lens[r]) * 0.5
		for q in range((rows[r][0] as Array).size()):
			var key := str((rows[r][0] as Array)[q])
			var w := float((SIZE[key] as Array)[0])
			var d := float((SIZE[key] as Array)[1])
			var c: Vector2 = centre + u * (s + w * 0.5) + n * (side * (LANE_HALF + d * 0.5))
			s += w + float((gaps[r] as Array)[q])
			var front := -n * side
			if _try(lots, boxes, id, k, key, c, atan2(front.x, front.y), w, d, steep, height_fn, wet_fn, lake_fn):
				k += 1
			else:
				left_out += 1
	for e_v: Variant in (K["works"] as Array):
		var e: Array = e_v
		var key := str(e[0])
		if key == "xa_temple" and str(H.get("name", "")) == "Dongkar":
			key = "xa_monastery_white"          # "white": the white house on the bench
		var w := float((SIZE[key] as Array)[0])
		var d := float((SIZE[key] as Array)[1])
		var along := float(e[1])
		var c := centre + u * (along * half + signf(along) * (d * 0.5 if absf(float(e[2])) < 1.0 else 0.0)) + n * float(e[2])
		var face := str(e[3])
		var front := -n * signf(float(e[2])) if face == "lane" and absf(float(e[2])) >= 1.0 else (-u * signf(along) if face == "down" else u * signf(along))
		if front.length() < 0.5:
			front = -u
		if _try(lots, boxes, id, k, key, c, atan2(front.x, front.y), w, d, steep, height_fn, wet_fn, lake_fn):
			k += 1
		else:
			left_out += 1
	# THE SHORE of a lake hamlet: the ghat at the water's edge and three dugouts on the water
	if bool(K.get("shore", false)):
		var w2 := -n
		var t := LANE_HALF + 24.0
		while t < 420.0 and (lake_fn.call(centre.x + w2.x * t, centre.y + w2.y * t) as Dictionary).is_empty():
			t += 2.0
		if t < 420.0:
			var edge := centre + w2 * t
			var lvl := float((lake_fn.call(edge.x, edge.y) as Dictionary)["level"])
			var gc := edge - w2 * 7.0
			lots.append({"id": "%s/%d" % [id, k], "kit": KIT, "key": "xa_ghat", "v": 0, "x": gc.x, "y": lvl - 0.9, "z": gc.y, "ry": atan2(w2.x, w2.y), "w": 24.0, "d": 16.0, "shore": true})
			boxes.append([gc.x, gc.y, atan2(w2.x, w2.y), 13.5, 9.5])
			k += 1
			for b in range(3):
				var bp := edge + w2 * (9.0 + 13.0 * _unit(id, 120 + b)) + u * ((float(b) - 1.0) * 17.0 + 8.0 * (_unit(id, 130 + b) - 0.5))
				if not (lake_fn.call(bp.x, bp.y) as Dictionary).is_empty():
					lots.append({"id": "%s/%d" % [id, k], "kit": KIT, "key": "xa_dugout", "v": 0, "x": bp.x, "y": lvl - 0.25, "z": bp.y, "ry": TAU * _unit(id, 140 + b), "w": 2.0, "d": 8.0, "afloat": true})
					k += 1
	# THE FIELDS: plots in two ranks out from the left row's works and one from the right's, where the ground is gentle and dry
	var plots: Array = []
	var want := int(K.get("fields", 0))
	var rank := 0
	while plots.size() < want and rank < 6:
		var side := 1.0 if rank % 2 == 0 else -1.0
		var out := 112.0 + float(rank / 2) * (PLOT.y + BAULK)
		for col in range(-2, 3):
			if plots.size() >= want:
				break
			var c := centre + n * (side * out) + u * (float(col) * (PLOT.x + BAULK))
			var ft := _footing(height_fn, c, u, n, PLOT.x * 0.5, PLOT.y * 0.5)
			if ft.y - ft.x > 3.2 or float(wet_fn.call(c.x, c.y)) > 0.8 or not (lake_fn.call(c.x, c.y) as Dictionary).is_empty() or inside(boxes, c.x, c.y):
				continue
			# local x along u: Basis(UP, ry) turns +x to (cos ry, -sin ry) on the ground
			plots.append([c.x, c.y, atan2(-u.y, u.x), PLOT.x, PLOT.y, [2, 1, 2, 0, 1][int(_unit(id, 200 + plots.size()) * 5.0) % 5]])
		rank += 1
	# THE LANE itself: trodden earth between the rows (a strip on the plots' mesh: bare soil and weeds), the sward kept off it
	plots.append([centre.x, centre.y, atan2(-u.y, u.x), 2.0 * half + 14.0, 2.0 * LANE_HALF - 1.5, 0])
	return {"id": id, "kind": kind, "name": str(H.get("name", id)), "lots": lots, "boxes": boxes, "plots": plots, "left_out": left_out,
		"lane": [centre - u * (half + 6.0), centre + u * (half + 6.0)], "centre": centre, "yaw": atan2(u.y, u.x)}


static func _try(lots: Array, boxes: Array, id: String, k: int, key: String, c: Vector2, ry: float, w: float, d: float, steep: float,
		height_fn: Callable, wet_fn: Callable, lake_fn: Callable) -> bool:
	var ux := Vector2(cos(ry), -sin(ry))           # the piece's local x on the ground (Basis(UP, ry) turns +x to (cos, 0, -sin))
	var uz := Vector2(sin(ry), cos(ry))            # its local z
	var ft := _footing(height_fn, c, ux, uz, w * 0.5, d * 0.5)
	if ft.y - ft.x > steep or float(wet_fn.call(c.x, c.y)) > 0.9 or not (lake_fn.call(c.x, c.y) as Dictionary).is_empty():
		return false
	for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var p := c + ux * (q.x * w * 0.5) + uz * (q.y * d * 0.5)
		if not (lake_fn.call(p.x, p.y) as Dictionary).is_empty() or inside(boxes, p.x, p.y):
			return false
	if inside(boxes, c.x, c.y):
		return false
	lots.append({"id": "%s/%d" % [id, k], "kit": KIT, "key": key, "v": 0, "x": c.x, "y": ft.x - 0.05, "z": c.y, "ry": ry, "w": w, "d": d})
	boxes.append([c.x, c.y, ry, w * 0.5 + 1.5, d * 0.5 + 1.5])
	return true


## whether (x, z) lies in one of the footprints (`boxes`): the plants and the sward keep out of the houses
static func inside(boxes: Array, x: float, z: float) -> bool:
	for b_v: Variant in boxes:
		var b: Array = b_v
		var dx := x - float(b[0])
		var dz := z - float(b[1])
		if absf(dx) > 46.0 or absf(dz) > 46.0:
			continue
		var ry := float(b[2])
		var lx := dx * cos(ry) - dz * sin(ry)
		var lz := dx * sin(ry) + dz * cos(ry)
		if absf(lx) <= float(b[3]) and absf(lz) <= float(b[4]):
			return true
	return false


## the plots' footprints as boxes (the sward and the flowers keep out of a field)
static func plot_boxes(plots: Array) -> Array:
	var out: Array = []
	for p_v: Variant in plots:
		var p: Array = p_v
		out.append([p[0], p[1], p[2], float(p[3]) * 0.5, float(p[4]) * 0.5])
	return out


## every hamlet's lots drawn from the pack in one build (one kit load; krator/multikit_city.gd: one MultiMesh a prototype's
## surface); null with no pack
static func build(parent: Node3D, lots: Array) -> Node3D:
	if not pack_present() or lots.is_empty():
		return null
	var city := KratorMultikitCity.new("res://data/kits", KIT)
	city.enable_lighting = false                    # a day scene: no lamp rig for a hundred houses
	var want := {}
	for L_v: Variant in lots:
		want["%s:%s#0" % [KIT, str((L_v as Dictionary)["key"])]] = true
	city.only_protos = want
	var node := city.build_plan({"lots": lots})
	node.name = "Hamlets"
	parent.add_child(node)
	node.set_meta("lots", lots.size())
	node.set_meta("missing", city.missing_kits.keys())
	return node


## the fields of every hamlet as one mesh on the ground (4 m quads, a hand over it), on Esper's plot shader: UV metres
## along the plot's width and depth (its rows), CUSTOM0.x the crop (0 fallow, 1 fodder, 2 grain)
static func build_fields(parent: Node3D, plots: Array, height_fn: Callable) -> MeshInstance3D:
	if plots.is_empty():
		return null
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV := PackedVector2Array()
	var CU := PackedFloat32Array()
	var I := PackedInt32Array()
	for p_v: Variant in plots:
		var p: Array = p_v
		var ry := float(p[2])
		var ux := Vector2(cos(ry), -sin(ry))
		var uz := Vector2(sin(ry), cos(ry))
		var w := float(p[3])
		var d := float(p[4])
		var nu := maxi(2, int(ceil(w / 4.0)))
		var nv := maxi(2, int(ceil(d / 4.0)))
		var base := V.size()
		for j in range(nv + 1):
			for i in range(nu + 1):
				var uu := -w * 0.5 + w * float(i) / float(nu)
				var vv := -d * 0.5 + d * float(j) / float(nv)
				var q := Vector2(float(p[0]), float(p[1])) + ux * uu + uz * vv
				V.append(Vector3(q.x, float(height_fn.call(q.x, q.y)) + 0.05, q.y))
				N.append(Vector3.UP)
				UV.append(Vector2(uu + w * 0.5, vv + d * 0.5))
				CU.append_array([float(p[5]), 0.0, 0.0, 0.0])
		for j in range(nv):
			for i in range(nu):
				var a := base + j * (nu + 1) + i
				I.append_array([a, a + 1, a + nu + 1, a + 1, a + nu + 2, a + nu + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_CUSTOM0] = CU
	arr[Mesh.ARRAY_INDEX] = I
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var mat := ShaderMaterial.new()
	mat.shader = FIELD_SHADER
	var root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	for e: Array in [["soil_albedo", "albedo.jpg"], ["soil_normal", "normal.jpg"]]:
		var img := Image.new()
		if img.load(root + "/core/materials/library/earth.floor.packed/" + str(e[1])) == OK:
			img.generate_mipmaps(str(e[0]) == "soil_normal")
			mat.set_shader_parameter(str(e[0]), ImageTexture.create_from_image(img))
	# the valley's crops: young barley and the ripening oat, the dark turned earth between
	mat.set_shader_parameter("wet_soil", Vector3(0.30, 0.22, 0.15))
	mat.set_shader_parameter("lucerne", Vector3(0.085, 0.22, 0.04))
	mat.set_shader_parameter("grain", Vector3(0.36, 0.31, 0.07))
	mat.set_shader_parameter("weeds", Vector3(0.13, 0.20, 0.06))
	var mi := MeshInstance3D.new()
	mi.name = "Fields"
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("plots", plots.size())
	parent.add_child(mi)
	return mi
