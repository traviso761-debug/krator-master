extends Node3D
## THE SE BASINS' SETTLEMENTS ON THE MAP (openworld/se-basins/PLAN.md step 2; the owner, 2026-12-23: every planned settlement, as a town).
## Under the scene's anchor (the scene frame). Each settlement of godot/se_basins/places.json but Darling (Kyrene's: sb_kyrene.gd) is laid out
## on the drawn ground by sb_town_plan.gd from its spec (sb_town_specs.gd) and drawn through the kit packs (one shared KratorMultikitCity, so
## each pack is parsed once), on stone plinths, with its streets as ground-hugging ribbons (shaders/road.gdshader) and its pieces solid near the
## walker (kyrene_fall/kf_collide.gd, the kit pieces as volumetric boxes).
##
## Where: its drawn point, moved clear of a station's page (the station's own builder draws its edge of the settlement: the polynya's quay,
## the scarp's tollhouse, the spindle fan's homestead) and of Kyrene's pieces and the other towns, the least way (CLEAR_PAD).
## Where a settlement has a planned site (kits/yuni YSITES, openworld/PLAN-YUNI-SITES.md 5.1, 5.3, 5.4: Spindle Fan, Ostrukh-on-Water,
## Pit-Head 04; exported by openworld/se-basins/tools/ysites_export.js into ysites.json) its record is drawn as it stands: every building,
## fixture, wall and field where the plan put it, its site pieces from the yuni-sites pack (tools/kit_pack.py --export-glb yuni-sites), each
## seated on the drawn ground. The plan's ground pieces (bench, riser and terrace fills, ramps, the quay's fill, the water) are not drawn: the
## drawn ground is the ground here. Pit-Head's rim part (2 km above its floor) stands at the rim's own point. Darling's YSITES record is
## replaced by Kyrene's Darling (openworld/kyrene-fall/PLAN-DARLING.md). The planner (sb_town_plan.gd) lays out the settlements no one has
## planned yet.
## --no-se-towns: none. --se-towns-only=<id,...>: those (tests, shots).

const Plan := preload("res://se_basins/sb_town_plan.gd")
const Specs := preload("res://se_basins/sb_town_specs.gd")
const Collide := preload("res://kyrene_fall/kf_collide.gd")
const ROAD := preload("res://shaders/road.gdshader")
const PLACES := "res://se_basins/places.json"
const YSITES := "res://se_basins/ysites.json"
const YS_SKIP_KINDS := ["ground"]
const KITS := "res://data/kits"
const CLEAR_PAD := 40.0
const STONE := Color(0.42, 0.39, 0.35)
const COLLIDE_NEAR := 400.0

var region: RefCounted = null
var places: Dictionary = {}
var ysites: Dictionary = {}
var city: KratorMultikitCity = null
var towns := {}                             # id -> {node, origin (scene), plan, collide, rect}
var report := {}                            # [G data] id -> {at, moved, stats, missing}
var notes: Array = []
var dims := {}
const PLINTH_TEX := "res://data/ground_layers/tex/layer_4_rock_granite.albedo.webp"
var _plinth_mat := StandardMaterial3D.new()
var _road_mat := ShaderMaterial.new()


## the town's frame node: kf_collide.gd stands its boxes under h._piece
class TownNode extends Node3D:
	var _piece := Node3D.new()
	func _init() -> void:
		add_child(_piece)


func setup(p_region: RefCounted, avoid: Array, only: Array = []) -> void:
	region = p_region
	places = JSON.parse_string(FileAccess.get_file_as_string(PLACES))
	if FileAccess.file_exists(YSITES):
		ysites = JSON.parse_string(FileAccess.get_file_as_string(YSITES))
	_plinth_mat.albedo_color = STONE.lerp(Color.WHITE, 0.55)
	_plinth_mat.roughness = 0.95
	# laid stone, not a flat grey: the ground layers' granite at world metres (godot/data is not imported: read the webp itself)
	var im := Image.load_from_file(PLINTH_TEX)
	if im != null and not im.is_empty():
		if im.is_compressed():
			im.decompress()
		im.generate_mipmaps()
		_plinth_mat.albedo_texture = ImageTexture.create_from_image(im)
		_plinth_mat.uv1_triplanar = true
		_plinth_mat.uv1_world_triplanar = true
		_plinth_mat.uv1_scale = Vector3.ONE / 2.4
	_road_mat.shader = ROAD
	_dims()
	city = KratorMultikitCity.new(KITS, "yuni")
	city.lazy_lighting = true
	city.light_full_m = 80.0
	city.light_fade_m = 110.0
	var taken: Array = avoid.duplicate()
	for sid: String in Specs.SPECS:
		if not only.is_empty() and not only.has(sid):
			continue
		var rec: Dictionary = places.settlements.get(sid, {})
		if rec.is_empty():
			notes.append("%s: no place in places.json" % sid)
			continue
		if (ysites.get("sites", {}) as Dictionary).has(sid):
			_ysite(sid, rec, taken)
			continue
		var spec: Dictionary = (Specs.SPECS[sid] as Dictionary).duplicate(true)
		spec["id"] = sid
		_town(sid, spec, rec.drawn, taken)
		for part: String in (spec.get("also", {}) as Dictionary):
			var sub: Dictionary = (spec.also[part] as Dictionary).duplicate(true)
			sub["id"] = sid + "/" + part
			var at: Variant = (rec.get("also", {}) as Dictionary).get(part)
			if at != null:
				_town(sub.id, sub, at, taken)


func _dims() -> void:
	for kit: String in ["yuni", "yuni-sites", "tents", "post-apoc", "abyss-salvage"]:
		var p := "%s/%s.glb.json" % [KITS, kit]
		if not FileAccess.file_exists(p):
			notes.append("no %s pack: python tools/kit_pack.py --export-glb %s" % [kit, kit])
			continue
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(p))
		for pid: String in d.prototypes:
			var q: Dictionary = d.prototypes[pid]
			if kit == "yuni" and str(q.key).begins_with("site_"):
				continue
			var k := "%s:%s" % [kit, q.key]
			if not dims.has(k):
				dims[k] = Vector3(float(q.w), float(q.h), float(q.d))


## lay out and draw one settlement (or one part of one) near its drawn point by the planner
func _town(id: String, spec: Dictionary, drawn: Array, taken: Array) -> void:
	var start: Vector2 = region.call("sphere_to_scene", float(drawn[0]), float(drawn[1]))
	var reach := clampf(sqrt(float(spec.people) / Plan.HOUSEHOLD) * 26.0 + 60.0, 70.0, 520.0)
	var o := _clear_spot(start, reach, taken)
	var gr := _ground_at(o)
	var wt := func(x: float, z: float) -> bool:
		var L: Dictionary = region.call("lake_at", o.x + x, o.y + z)
		return not L.is_empty() and float(region.call("height_at", o.x + x, o.y + z)) < float(L.get("level", -INF)) + 0.3
	var pl := Plan.new(spec, gr, wt, dims)
	pl.plan()
	var st: Dictionary = pl.stats.duplicate()
	st["source"] = "planner"
	_draw(id, o, start, reach, pl.lots, pl.streets, st, int(spec.people), taken)


## a part's point in places.json: its own key, or the first "also" key that begins with the group's name ("rim gantries" for "rim")
func _also_point(rec: Dictionary, part: String) -> Variant:
	var also: Dictionary = rec.get("also", {})
	if also.has(part):
		return also[part]
	for k: String in also:
		if k.begins_with(part):
			return also[k]
	return null


## a planned site's record (YSITES), drawn as it stands; Pit-Head's rim part at its own point
func _ysite(sid: String, rec: Dictionary, taken: Array) -> void:
	var S: Dictionary = ysites.sites[sid]
	var parts := {"": []}
	for p: Dictionary in S.pieces:
		if str(p.get("group", "")) == "rim":
			if not parts.has("rim"):
				parts["rim"] = []
			parts["rim"].append(p)
		else:
			parts[""].append(p)
	for part: String in parts:
		var pcs: Array = parts[part]
		var at: Variant = rec.drawn if part == "" else _also_point(rec, part)
		if at == null or pcs.is_empty():
			notes.append("%s: no point for its %s part" % [sid, part])
			continue
		# the part's own frame: the plan's origin, or the rim's pieces' middle
		var mid := Vector2.ZERO
		if part != "":
			for p: Dictionary in pcs:
				mid += Vector2(float(p.x), float(p.z))
			mid /= pcs.size()
		var reach := 40.0
		for p: Dictionary in pcs:
			reach = maxf(reach, Vector2(float(p.x) - mid.x, float(p.z) - mid.y).length() + 0.5 * maxf(float(p.w), float(p.d)) + 30.0)
		var start: Vector2 = region.call("sphere_to_scene", float(at[0]), float(at[1]))
		var o := _clear_spot(start, reach, taken)
		var gr := _ground_at(o)
		var lots: Array = []
		var skipped := 0
		var housed := 0
		for p: Dictionary in pcs:
			if YS_SKIP_KINDS.has(str(p.get("kind", ""))):
				skipped += 1
				continue
			var key := str(p.key)
			var kit := "yuni-sites" if key.begins_with("site_") else "yuni"
			var L := {"id": str(p.id), "kit": kit, "key": key, "v": int(p.get("v", 0)), "x": float(p.x) - mid.x, "z": float(p.z) - mid.y,
				"ry": float(p.ry), "w": float(p.w), "d": float(p.d), "h": float(p.h), "role": str(p.get("role", "")), "kind": str(p.get("kind", ""))}
			var hl := _hi_lo(L, gr)
			L["y"] = hl.x
			L["plinth"] = hl.x - hl.y
			lots.append(L)
			if str(p.get("kind", "")) == "building" and (ysites.get("rooms", {}) as Dictionary).has(key):
				housed += 1
		var streets: Array = []
		for w: Dictionary in S.get("ways", []):
			var pts: Array = w.pts
			for i in pts.size() - 1:
				var a := Vector2(float(pts[i][0]) - mid.x, float(pts[i][1]) - mid.y)
				var b := Vector2(float(pts[i + 1][0]) - mid.x, float(pts[i + 1][1]) - mid.y)
				if part == "" or (a.length() < reach and b.length() < reach):
					streets.append({"pts": PackedVector2Array([a, b]), "w": float(w.w)})
		var id := sid if part == "" else sid + "/" + part
		var st := {"source": "ysites", "lots": lots.size(), "ground_pieces_left_out": skipped, "buildings_with_rooms": housed,
			"households": lots.size(), "households_wanted": lots.size()}
		_draw(id, o, start, reach, lots, streets, st, int(S.get("people", 0)), taken)


## the highest and lowest drawn ground under a lot's footprint (its corners and middle)
func _hi_lo(L: Dictionary, gr: Callable) -> Vector2:
	var face := Vector2(sin(float(L.ry)), cos(float(L.ry)))
	var along := Vector2(-face.y, face.x)
	var c := Vector2(float(L.x), float(L.z))
	var hi := -INF
	var lo := INF
	for k: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(-0.5, 0.5), Vector2(0.5, 0.5), Vector2.ZERO]:
		var q := c + along * (k.x * float(L.w)) + face * (k.y * float(L.d))
		var h := float(gr.call(q.x, q.y))
		hi = maxf(hi, h)
		lo = minf(lo, h)
	return Vector2(hi, lo)


func _ground_at(o: Vector2) -> Callable:
	return func(x: float, z: float) -> float: return float(region.call("height_at", o.x + x, o.y + z))


## the least move that takes a square of half-size `reach` at `start` off every rect in `taken`
func _clear_spot(start: Vector2, reach: float, taken: Array) -> Vector2:
	var o := start
	for round_i in 8:
		var hit := false
		for rc: Rect2 in taken:
			var mine := Rect2(o.x - reach, o.y - reach, 2.0 * reach, 2.0 * reach)
			if not mine.intersects(rc):
				continue
			hit = true
			var outs := [rc.position.x - CLEAR_PAD - (o.x + reach), rc.end.x + CLEAR_PAD - (o.x - reach), rc.position.y - CLEAR_PAD - (o.y + reach), rc.end.y + CLEAR_PAD - (o.y - reach)]
			var best := 0
			for k in 4:
				if absf(outs[k]) < absf(outs[best]):
					best = k
			if best < 2:
				o.x += outs[best]
			else:
				o.y += outs[best]
		if not hit:
			break
	return o


func _draw(id: String, o: Vector2, start: Vector2, reach: float, lots: Array, streets: Array, st: Dictionary, people: int, taken: Array) -> void:
	var node := TownNode.new()
	node.name = id.replace("/", "_")
	node.position = Vector3(o.x, 0.0, o.y)
	add_child(node)
	var missing := {}
	for L: Dictionary in lots:
		if not dims.has(L.kit + ":" + L.key):
			missing[L.kit + ":" + L.key] = true
	if not lots.is_empty():
		node.add_child(city.build_plan({"lots": lots}, {}))
	node.add_child(_plinths(lots))
	node.add_child(_streets(streets, _ground_at(o)))
	var col := Collide.new()
	col.setup(node, city, lots)
	var rect := Rect2(o.x - reach, o.y - reach, 2.0 * reach, 2.0 * reach)
	taken.append(rect)
	towns[id] = {"node": node, "origin": o, "lots": lots, "streets": streets, "stats": st, "collide": col, "rect": rect}
	report[id] = {"at": [snappedf(o.x, 0.1), snappedf(o.y, 0.1)], "moved": snappedf(o.distance_to(start), 0.1), "stats": st, "people": people,
		"missing": missing.keys()}
	if o.distance_to(start) > 1.0:
		notes.append("%s moved %.0f m clear of a station, a piece of Kyrene or a town" % [id, o.distance_to(start)])


## a stone footing under each piece, from a little under its lowest ground to its floor
func _plinths(lots: Array) -> MultiMeshInstance3D:
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = box
	var rows := []
	for L: Dictionary in lots:
		var p := float(L.plinth)
		if p < 0.12:
			continue
		var hgt := p + 0.6
		var b := Basis(Vector3.UP, float(L.ry)).scaled(Vector3(float(L.w) + 0.4, hgt, float(L.d) + 0.4))
		rows.append(Transform3D(b, Vector3(float(L.x), float(L.y) - hgt * 0.5, float(L.z))))
	mm.instance_count = rows.size()
	for i in rows.size():
		mm.set_instance_transform(i, rows[i])
	var mi := MultiMeshInstance3D.new()
	mi.name = "Plinths"
	mi.multimesh = mm
	mi.material_override = _plinth_mat
	return mi


## the streets: ground-hugging ribbons, 4 m a step, a hand's breadth over the ground
func _streets(streets: Array, gr: Callable) -> MeshInstance3D:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	for s: Dictionary in streets:
		var pts: PackedVector2Array = s.pts
		var a := pts[0]
		var b := pts[1]
		var d := b - a
		var f := d.normalized()
		var g := Vector2(-f.y, f.x)
		var hw := float(s.w) * 0.5 * 1.45
		var steps := maxi(1, int(d.length() / 4.0))
		var base := v.size()
		for i in steps + 1:
			var c := a + d * (float(i) / steps)
			for k in [-1.0, 1.0]:
				var q: Vector2 = c + g * (k * hw)
				v.append(Vector3(q.x, float(gr.call(q.x, q.y)) + 0.08, q.y))
				n.append(Vector3.UP)
				uv.append(Vector2(k * 1.45, d.length() * float(i) / steps))
		for i in steps:
			var p := base + i * 2
			ix.append_array([p, p + 2, p + 1, p + 1, p + 2, p + 3])
	var mi := MeshInstance3D.new()
	mi.name = "Streets"
	if v.is_empty():
		return mi
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	m.surface_set_material(0, _road_mat)
	mi.mesh = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## every town's ground, for the plants and boulders to keep off
func keep_rects() -> Array:
	var out: Array = []
	for id: String in towns:
		out.append(towns[id].rect)
	return out


var _col_t := 0.0
func _process(dt: float) -> void:
	_col_t -= dt
	if _col_t > 0.0:
		return
	_col_t = 0.25
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var e := to_local(cam.global_position)
	for id: String in towns:
		var t: Dictionary = towns[id]
		var o: Vector2 = t.origin
		if Vector2(e.x, e.z).distance_to(o) < COLLIDE_NEAR + t.rect.size.x * 0.5:
			var col: RefCounted = t.collide
			if col.call("ready"):
				col.call("near", e - Vector3(o.x, 0.0, o.y))
