extends "res://esper/es_desert.gd"
## The puna round Guari (biomes/ehighlands/PLAN-PLATEAU.md section 7, G1). Esper's desert module (esper/es_desert.gd: the
## region's boulders, the stone fields, the outcrops, the worker-thread rings) with the plateau's own plants in place of the
## desert scrub, every one a species of the region's flora module (krator/catch_bowl_flora.gd), its meshes and LOD buckets,
## placed by the bake's climate and rock (ground.json's clim: the rain, the temperature at the ground's own height, the block):
##   THE OPEN PUNA     ichu (`savanna_grass`, the golden bunchgrass) a stride or two apart in clumps, thinning with the cold up
##                     the blocks; yareta (`shear_cushion`) in lumpy clusters of three to seven domes, as it grows, most on the
##                     rocky ground; poppies; the giant puya (`giant_puya`) in its own stands where a 600 m field says so.
##                     The tola (`tola`, krator/catch_bowl_flora.gd's own: the resinous dark-olive dome of fine scale leaves)
##                     in its tolares, patches on a 320 m field over the dry, milder ground, thinning out with the cold;
##                     three LODs, each plant tagged by its distance from the eye when the ring is built (TOLA_LODS)
##   THE BOFEDALES     the cushion bogs along the streams and round the lagunas (the wet field): sedge (`bobby_sedge`),
##                     cushions, poppies; nothing in a laguna's water
##   THE ROCKY SLOPES  the megabreccia's block faces: queñua (`gate_krummholz`, the twisted Polylepis) in sheltered stands,
##                     puya, yareta clusters in the rock, a tola here and there on the gentler faces, thin ichu; nothing on a cliff
##   THE STONES        the stone fields round the eye take their block's rock (the ground shader's lithology palette)
## Placed in Guari's frame by core/rand's hashes (KRand), never on the capital's ground once the town is laid (G6: the
## exclusion grid is empty until then).

const PUNA_R := 230.0
const PUNA_CELL := 3.0
## the stones' colours by the block's rock (the ground shader's litho_colour, as instance colours)
const LITHO := [Color(0.34, 0.38, 0.46), Color(0.80, 0.78, 0.73), Color(0.64, 0.33, 0.18), Color(0.58, 0.47, 0.35), Color(0.22, 0.22, 0.25)]

var counts := {"yareta_clusters": 0, "on_cliffs": 0, "tola": 0, "tola_lods": {}}

## THE ROCKS' GRAIN (tests/texture_wiring_audit.gd): the region's boulders and outcrops (krator/catch_bowl_rocks.gd on the
## catch_bowl_rock shader) bind the host's ground-layer arrays when it has them (`layer_albedo_arr`, read in bind()), and
## Esper's desert module never had, so every puna rock fell back to the shader's flat procedural colour. The plateau's own
## set (data/ground_layers/ehighlands) laid out on the shader's catch-bowl slots: 2 the tops (scree), 4 the faces
## (ignimbrite tuff); built once per run and shared
const EH_LAYERS := "res://data/ground_layers/ehighlands/"
const ROCK_SLOTS := ["puna", "turf", "scree", "scree", "ignimbrite"]
static var _eh_rock_arrs: Array = []
var layer_albedo_arr: Texture2DArray = null
var layer_nr_arr: Texture2DArray = null


func setup(p_scene: Node3D, p_ground: RefCounted, p_cam: Camera3D) -> void:
	_load_rock_layers()
	super.setup(p_scene, p_ground, p_cam)


func _load_rock_layers() -> void:
	if OS.get_environment("KRATOR_TEXWIRE") == "0":
		return
	if _eh_rock_arrs.is_empty():
		_eh_rock_arrs = [null, null]
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(EH_LAYERS + "layers.json"))
		if doc is Dictionary:
			var by_name := {}
			for L: Variant in (doc as Dictionary).get("layers", []):
				if L is Dictionary:
					by_name[str((L as Dictionary).get("name", ""))] = L
			var alb: Array[Image] = []
			var nr: Array[Image] = []
			for nm: String in ROCK_SLOTS:
				var L: Dictionary = by_name.get(nm, {})
				var ia := Image.load_from_file(EH_LAYERS + str(L.get("albedo", ""))) if not L.is_empty() else null
				var inr := Image.load_from_file(EH_LAYERS + str(L.get("normal_rough", ""))) if not L.is_empty() else null
				if ia == null or inr == null or ia.is_empty() or inr.is_empty():
					alb.clear()
					break
				ia.convert(Image.FORMAT_RGB8)
				ia.generate_mipmaps()
				inr.convert(Image.FORMAT_RGBA8)
				inr.generate_mipmaps()
				alb.append(ia)
				nr.append(inr)
			if alb.size() == ROCK_SLOTS.size():
				var ta := Texture2DArray.new()
				var tn := Texture2DArray.new()
				if ta.create_from_images(alb) == OK and tn.create_from_images(nr) == OK:
					_eh_rock_arrs = [ta, tn]
	layer_albedo_arr = _eh_rock_arrs[0]
	layer_nr_arr = _eh_rock_arrs[1]


## the exclusion grid: the town's zone (G6a, the laid records: guari/gu_town.gd) pushed 10 m out, and the buildings a scene has
## stood on the ground itself (the ground's meta "keep_outs": the plateau kits' showcase, plateau_kit.gd), 2 m round each
func _build_exclusion() -> void:
	ex_n = int(2.0 * EX_HALF / EX_CELL)
	ex.resize(ex_n * ex_n)
	ex.fill(0)
	var town: RefCounted = scene.get("town")
	var laid: Dictionary = town.get("laid") if town != null else {}
	if (laid.get("zone", []) as Array).size() > 2:
		var cen := Vector2(float((laid["centre"] as Array)[0]), float((laid["centre"] as Array)[1]))
		var zp := PackedVector2Array()
		for p_v: Variant in (laid["zone"] as Array):
			var p := Vector2(float((p_v as Array)[0]), float((p_v as Array)[1]))
			zp.append(p + (p - cen).normalized() * 10.0)
		var bb := Rect2(zp[0], Vector2.ZERO)
		for q: Vector2 in zp:
			bb = bb.expand(q)
		_mark_rect(bb, func(x: float, z: float) -> bool: return Geometry2D.is_point_in_polygon(Vector2(x, z), zp))
	# the town's works outside it (G6b): the canals' channels, the terrace flights, the storehouses
	for c_v: Variant in (laid.get("canals", []) as Array):
		var c: Dictionary = c_v
		_mark_obb(float(c["x"]), float(c["z"]), float(c["len"]) * 0.5 + 1.0, 2.2, float(c["yaw"]))
	for t_v: Variant in (laid.get("terraces", []) as Array):
		var t: Dictionary = t_v
		var L := int(t.get("steps", 5)) * float(t.get("tread", 5.5))
		var yw := float(t["yaw"])
		_mark_obb(float(t["x"]) - sin(yw) * L * 0.5, float(t["z"]) - cos(yw) * L * 0.5, float(t.get("w", 30.0)) * 0.5 + 2.0, L * 0.5 + 2.0, yw)
	# the roads out and the hamlets (G6c): in the grid where it reaches; beyond it a hash of their pieces (_far) the same test reads
	_far.clear()
	for r_v: Variant in (laid.get("roads_out", []) as Array):
		var pts: Array = (r_v as Dictionary).get("pts", [])
		var hw := float((r_v as Dictionary).get("w", 6.0)) * 0.5 + 2.0
		for i in range(1, pts.size()):
			var a := Vector2(float(pts[i - 1][0]), float(pts[i - 1][1]))
			var b := Vector2(float(pts[i][0]), float(pts[i][1]))
			if a.length() > 9600.0:
				break
			_mark_strip(a, b, hw * 2.0)
			_far_add_seg(a, b, hw)
	for h_v: Variant in (laid.get("hamlets", []) as Array):
		var h: Dictionary = h_v
		for r_v: Variant in (h.get("records", []) as Array):
			var r: Dictionary = r_v
			_mark_obb(float(r["x"]), float(r["z"]), float(r["w"]) * 0.5 + 2.0, float(r["d"]) * 0.5 + 2.0, float(r["ry"]))
			_far_add_box(float(r["x"]), float(r["z"]), float(r["w"]) * 0.5 + 2.0, float(r["d"]) * 0.5 + 2.0, float(r["ry"]))
		for l_v: Variant in (h.get("lanes", []) as Array):
			var lp: Array = (l_v as Dictionary)["pts"]
			for i in range(1, lp.size()):
				var a2 := Vector2(float(lp[i - 1][0]), float(lp[i - 1][1]))
				var b2 := Vector2(float(lp[i][0]), float(lp[i][1]))
				_mark_strip(a2, b2, float((l_v as Dictionary).get("w", 6.0)) + 2.0)
				_far_add_seg(a2, b2, float((l_v as Dictionary).get("w", 6.0)) * 0.5 + 1.0)
	if laid.get("spring") is Dictionary:
		var hs: Dictionary = (laid["spring"] as Dictionary)["house"]
		_mark_obb(float(hs["x"]), float(hs["z"]), 4.5, 6.0, float(hs["yaw"]))
	for q_v: Variant in (laid.get("stores", []) as Array):
		var q: Dictionary = q_v
		_mark_obb(float(q["x"]), float(q["z"]), 4.0, 4.0, 0.0)
	for k_v: Variant in (ground.get_meta("keep_outs", []) as Array):
		var k: Array = k_v
		_mark_obb(float(k[0]), float(k[1]), float(k[2]) + 2.0, float(k[3]) + 2.0, float(k[4]))


## beyond the exclusion grid (es_desert's 4 m cells over +-1,300 m): the roads out and the hamlets kept in a hash of 64 m cells, each
## entry a segment [ax, az, bx, bz, half width] or a box [cx, cz, hx, hz, cos, sin]; read only after setup (the rings' workers read it)
const FAR_CELL := 64.0
var _far := {}


func _far_cell(x: float, z: float) -> Vector2i:
	return Vector2i(floori(x / FAR_CELL), floori(z / FAR_CELL))


func _far_put(x0: float, z0: float, x1: float, z1: float, e: Array) -> void:
	var a := _far_cell(minf(x0, x1), minf(z0, z1))
	var b := _far_cell(maxf(x0, x1), maxf(z0, z1))
	for j in range(a.y, b.y + 1):
		for i in range(a.x, b.x + 1):
			var k := Vector2i(i, j)
			if not _far.has(k):
				_far[k] = []
			(_far[k] as Array).append(e)


func _far_add_seg(a: Vector2, b: Vector2, hw: float) -> void:
	_far_put(minf(a.x, b.x) - hw, minf(a.y, b.y) - hw, maxf(a.x, b.x) + hw, maxf(a.y, b.y) + hw, [a.x, a.y, b.x, b.y, hw])


func _far_add_box(cx: float, cz: float, hx: float, hz: float, ry: float) -> void:
	var r := sqrt(hx * hx + hz * hz)
	_far_put(cx - r, cz - r, cx + r, cz + r, [cx, cz, hx, hz, cos(ry), sin(ry)])


## the exclusion test: the grid inside +-1,300 m, then the far hash (the roads out and the hamlets)
func _ex_at(x: float, z: float) -> bool:
	if super._ex_at(x, z):
		return true
	var es: Variant = _far.get(_far_cell(x, z))
	if es == null:
		return false
	for e: Array in es:
		if e.size() == 5:
			var a := Vector2(float(e[0]), float(e[1]))
			var b := Vector2(float(e[2]), float(e[3]))
			if Geometry2D.get_closest_point_to_segment(Vector2(x, z), a, b).distance_to(Vector2(x, z)) < float(e[4]):
				return true
		else:
			var dx := x - float(e[0])
			var dz := z - float(e[1])
			if absf(dx * float(e[4]) - dz * float(e[5])) <= float(e[2]) and absf(dx * float(e[5]) + dz * float(e[4])) <= float(e[3]):
				return true
	return false


func _litho(x: float, z: float) -> Color:
	var c: Vector3 = ground.call("clim_at", x, z)
	var u: float = c.z
	var k := 0 if u < 0.28 else (1 if u < 0.45 else (2 if u < 0.62 else (3 if u < 0.86 else 4)))
	return LITHO[k]


## the ground under a boulder's foot: its block's rock
func surface_tint_at(x: float, z: float) -> Color:
	return _litho(x, z)


## the rocks and the stones keep out of the lagunas
func rock_allowed_at(x: float, z: float) -> bool:
	return super.rock_allowed_at(x, z) and (ground.call("lake_at", x, z) as Dictionary).is_empty()


func _puna_species(x: float, z: float, u: float, wet: float, slope: float, cold: float) -> String:
	if wet > 0.35:
		# the bofedal: sedge and cushions on the bog, poppies on its drier hummocks
		if u < 0.52:
			return "bobby_sedge"
		if u < 0.88:
			return "shear_cushion"
		return "alpine_poppy"
	if slope > 0.95:
		return ""
	if slope > 0.30:
		# the block faces: queñua's twisted stands where they are sheltered, puya, yareta in the rock, thin ichu
		if u > 0.88 and cold < 0.7:
			return "gate_krummholz"
		if u > 0.79:
			return "giant_puya"
		if u > 0.73:
			return "shear_cushion"
		if u > 0.62 and cold < 0.75 and slope < 0.6:
			return "tola"
		return "savanna_grass" if u < 0.40 else ""
	var puya_stand: float = smoothstep(0.66, 0.82, _vnoise(x, z, 600.0, 31))
	if u > 1.0 - 0.06 * puya_stand:
		return "giant_puya"
	# the tolares: the shrub in patches over the dry, milder puna, a third of the ground where the field is strongest
	var tolar: float = smoothstep(0.48, 0.70, _vnoise(x, z, 320.0, 47)) * (1.0 - smoothstep(0.12, 0.35, wet)) * (1.0 - smoothstep(0.55, 0.9, cold))
	if u > 0.55 and u < 0.55 + 0.34 * tolar:
		return "tola"
	if u < 0.93 - 0.25 * cold:
		return "savanna_grass"
	if u < 0.955:
		return "shear_cushion"
	return "alpine_poppy"


## the ring of plants round the camera (the desert module's scrub ring, with the puna's density, its climate and its colours)
func _compute_scrub(p: Vector3) -> Dictionary:
	var sp_tab: Dictionary = FloraScript.SPECIES
	var lists := {}
	var origin := Vector3(floor(p.x / 16.0) * 16.0, height_at(p.x, p.z), floor(p.z / 16.0) * 16.0)
	var n := int(ceil(PUNA_R / PUNA_CELL))
	var ci := int(floor(p.x / PUNA_CELL))
	var cj := int(floor(p.z / PUNA_CELL))
	var r2 := PUNA_R * PUNA_R
	var count := 0
	var clusters := 0
	var tolas := 0
	var tola_lods := {}
	for dj in range(-n, n + 1):
		for di in range(-n, n + 1):
			var i := ci + di
			var j := cj + dj
			var h := KRand.cell(SEED + 57, i, j)
			var x := (float(i) + KRand.unit(h)) * PUNA_CELL
			var z := (float(j) + KRand.unit(KRand.mix32(h + 1))) * PUNA_CELL
			if (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z) > r2:
				continue
			var wet := float(ground.wet_at(x, z))
			# the climate: the cover thins with the cold (the ground's own temperature, from the bake) and the dry
			var cl: Vector3 = ground.call("clim_at", x, z)
			var cover := 1.0
			var cold := 0.0
			if cl.x >= 0.0:
				cover = smoothstep(-4.0, 5.0, cl.y) * smoothstep(250.0, 700.0, cl.x)
				cold = 1.0 - smoothstep(-2.0, 6.0, cl.y)
			# the ichu in clumps over the open ground (a 60 m field), dense on the bog
			var clump := _vnoise(x, z, 60.0, 19)
			var dens: float = (0.42 + 0.45 * smoothstep(0.25, 0.70, clump)) * (0.25 + 0.75 * cover) + 0.30 * smoothstep(0.30, 0.65, wet)
			if KRand.unit(KRand.mix32(h + 2)) > dens:
				continue
			if _ex_at(x, z) or wet > 0.97 or not (ground.call("lake_at", x, z) as Dictionary).is_empty():
				continue
			var g := height_at(x, z)
			var slope := Vector2(height_at(x + 3.0, z) - g, height_at(x, z + 3.0) - g).length() / 3.0
			var sp_key := _puna_species(x, z, KRand.unit(KRand.mix32(h + 3)), wet, slope, cold)
			if sp_key == "" or not sp_tab.has(sp_key):
				continue
			var sp: Dictionary = sp_tab[sp_key]
			var hh := lerpf(float((sp["h"] as Array)[0]), float((sp["h"] as Array)[1]), KRand.unit(KRand.mix32(h + 4)))
			var cr := lerpf(float((sp["cr"] as Array)[0]), float((sp["cr"] as Array)[1]), KRand.unit(KRand.mix32(h + 5)))
			if sp_key == "savanna_grass":
				# the ichu is a tussock to the knee or the waist, not the savanna's head-high grass
				hh *= 0.62
				cr *= 0.70
			var sh := 0.84 + 0.28 * KRand.unit(KRand.mix32(h + 8))
			# the ichu dries gold on the dry ground and stays greener by the bog
			var col := Color(sh, sh, sh)
			if sp_key == "savanna_grass":
				col = Color(sh * 1.08, sh * (0.94 + 0.10 * wet), sh * (0.70 + 0.16 * wet))
			var tag := "lv2" if str(sp["tier"]) == "tree" else "u"
			if sp_key == "tola":
				# its level by its distance from the eye (the ring is rebuilt as the eye moves)
				var dd := sqrt((x - p.x) * (x - p.x) + (z - p.z) * (z - p.z))
				for L_v: Variant in FloraScript.TOLA_LODS:
					if dd >= float((L_v as Array)[1]):
						tag = String((L_v as Array)[0])
				tola_lods[tag] = int(tola_lods.get(tag, 0)) + 1
				tolas += 1
				# resin-dark olive, some yellower
				var ol := 0.86 + 0.26 * KRand.unit(KRand.mix32(h + 9))
				col = Color(sh * ol, sh * (0.94 + 0.08 * ol), sh * 0.82)
			if sp_key == "shear_cushion" and wet < 0.35:
				# YARETA: a lumpy cluster of three to seven domes, lime green, grown together round the first (a cushion
				# centuries old), each dome seated on the ground under it
				var nd := 3 + int(KRand.unit(KRand.mix32(h + 11)) * 5.0)
				var big := 0.9 + 0.9 * KRand.unit(KRand.mix32(h + 12))
				for q in range(nd):
					var hq := KRand.mix32(h + 20 + q * 5)
					var ang := KRand.unit(hq) * TAU
					var rr := 0.0 if q == 0 else big * (0.45 + 0.55 * KRand.unit(KRand.mix32(hq + 1)))
					var qx := x + cos(ang) * rr
					var qz := z + sin(ang) * rr
					var s := big * (1.0 if q == 0 else 0.55 + 0.35 * KRand.unit(KRand.mix32(hq + 2)))
					var bq := Basis(Vector3.UP, KRand.unit(KRand.mix32(hq + 3)) * TAU).scaled(Vector3(s * 1.25, s * 0.75, s * 1.25))
					var gq := height_at(qx, qz)
					var lime := 0.9 + 0.2 * KRand.unit(KRand.mix32(hq + 4))
					FloraScript._push_species_inst(lists, sp_key, tag, bq, Vector3(qx - origin.x, gq - origin.y - 0.12 * s, qz - origin.z), Color(0.95 * lime, 1.30 * lime, 0.55 * lime))
					count += 1
				clusters += 1
				continue
			var b := (Basis(Vector3.UP, KRand.unit(KRand.mix32(h + 6)) * TAU) * Basis(Vector3.RIGHT, (KRand.unit(KRand.mix32(h + 7)) - 0.5) * 0.08)).scaled(Vector3(cr, hh, cr))
			FloraScript._push_species_inst(lists, sp_key, tag, b, Vector3(x - origin.x, g - origin.y - 0.06, z - origin.z), col)
			count += 1
	var bufs := {}
	for bid: String in lists.keys():
		bufs[bid] = PackedFloat32Array(lists[bid])
	return {"origin": origin, "bufs": bufs, "count": count, "clusters": clusters, "tola": tolas, "tola_lods": tola_lods}


func _apply(res: Dictionary) -> void:
	super._apply(res)
	if res.has("scrub"):
		counts["yareta_clusters"] = int((res["scrub"] as Dictionary).get("clusters", 0))
		counts["tola"] = int((res["scrub"] as Dictionary).get("tola", 0))
		counts["tola_lods"] = (res["scrub"] as Dictionary).get("tola_lods", {})


## the stones round the eye, in their block's rock (the desert module's stone ring, its colours from the bake's lithology)
func _compute_stones(p: Vector3) -> Dictionary:
	var res: Dictionary = super._compute_stones(p)
	var xfs: Array = res["xfs"]
	var cols: Array = res["cols"]
	for k in range(xfs.size()):
		for q in range((xfs[k] as Array).size()):
			var o: Vector3 = ((xfs[k] as Array)[q] as Transform3D).origin
			var lc: Color = _litho(o.x, o.z)
			var shade: float = (((cols[k] as Array)[q]) as Color).r / 0.45
			(cols[k] as Array)[q] = Color(lc.r * shade, lc.g * shade, lc.b * shade)
	return res
