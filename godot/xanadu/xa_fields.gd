extends RefCounted
## THE FIELDS (settlements/theodiga/PLAN-PROVINCE.md, "Fields", 2026-12-16): the town's fields (lay_town.js `fields`) and the
## villages' farmland (settlements/theodiga/world/village_kit.js layFarmland: core/hamlet's parcels, `fields` in a laid file) drawn
## on the ground the laid-town drawer stands its lots on. A field is {id, crop, bucket, cropName, kind ('field' | 'paddy'),
## corners [[x, z] x 4]}.
##   A FIELD is its quad laid over the ground on a grid of about CELL metres, FIELD_LIFT over it, in the library's tilled soil
##   (ground.tilled), its crop the library's crop card (card.crop.grainhead, .bean, .yam, .greens) as crossed cards in rows
##   across the field, MultiMeshes a CHUNK cell, drawn to CROP_RANGE.
##   A PADDY steps down its slope in level plots (halved until no plot's ground falls more than PADDY_DROP across it): each
##   plot's floor is level just over the highest ground under it, in the library's wet paddy mud (ground.paddy.wet) under core/water's still
##   surface, ringed by a grassed bund whose outer face runs down to the ground; its rice the library's rice card.
## No collider: a field is walked on the region's ground (a paddy's floor stands at most PADDY_DROP over it: wading depth).
## `town` is the laid-town drawer (esper/es_town.gd: lib_mat, repo_root); `h` the ground's height in the drawer's frame.

const CELL := 5.0
const FIELD_LIFT := 0.08
const PADDY_DROP := 0.5
const BUND_W := 0.45
const BUND_UP := 0.22
const WATER_UP := 0.07
const ROW_GAP := 1.4
const PLANT_GAP := 1.1
const PADDY_ROW_GAP := 1.0
const PADDY_PLANT_GAP := 0.8
## the soil under a crop, the library's tilled soil multiplied toward the crop's colour (es_triplanar's tint), so a field reads
## as its crop from past CROP_RANGE, where its plants are not drawn: [tint, tint_k]
const SOIL_TINT := {
	"grain": [Vector3(0.95, 0.86, 0.46), 0.8],
	"pulse": [Vector3(0.52, 0.8, 0.36), 0.85],
	"tuber": [Vector3(0.46, 0.7, 0.32), 0.85],
	"greens": [Vector3(0.5, 0.82, 0.38), 0.85],
	"bank": [Vector3(0.86, 0.76, 0.6), 0.6],
}
const CHUNK := 120.0
const CROP_RANGE := 260.0

## what each crop is drawn with: the card, its height (m) and width
const CARDS := {
	"rice": ["card.crop.rice", 0.75, 0.9],
	"grain": ["card.crop.grainhead", 0.95, 1.0],
	"pulse": ["card.crop.bean", 0.6, 0.9],
	"tuber": ["card.crop.yam", 0.5, 1.0],
	"greens": ["card.crop.greens", 0.4, 0.8],
}


static func card_of(f: Dictionary) -> Array:
	if str(f.get("crop", "")) == "rice":
		return CARDS["rice"]
	return CARDS.get(str(f.get("bucket", "")), CARDS["grain"])


## a field's box as a lot ({x, z, w, d, ry}: the drawers' and the sampler's convention, a point at x + u cos ry + v sin ry,
## z - u sin ry + v cos ry), for the plants and the sward kept off it
static func box_of(f: Dictionary) -> Dictionary:
	var c: Array = f["corners"]
	var p0 := Vector2(float(c[0][0]), float(c[0][1]))
	var p1 := Vector2(float(c[1][0]), float(c[1][1]))
	var p3 := Vector2(float(c[3][0]), float(c[3][1]))
	var cen := Vector2.ZERO
	for q: Variant in c:
		cen += Vector2(float((q as Array)[0]), float((q as Array)[1]))
	cen /= float(c.size())
	var u := p1 - p0
	return {"x": cen.x, "z": cen.y, "w": u.length(), "d": (p3 - p0).length(), "ry": atan2(-u.y, u.x), "field": true}


const WAY_EASE := 12.0       # (m from a way's middle where the held ground has eased back into the open world's)


## THE GROUND UNDER THE FIELDS IN THE OPEN WORLD: the region draws its ground in 4, 8 and 16 m levels with its gullies, finer than
## the drawer's 8 m bake, so a field laid over the bake was bitten through (the first shots: the Dhom village's fields buried
## whole). A cut record a village's farmland (the lake towns' cut: krator/xa_region_ground.gd set_town_cuts, xsphere/xs_lake_mount.gd
## cut_h), as the mounts' benches and pads: its grid the drawer's own ground (`G.height_at`, the drawer's frame) on `gcell`, its
## weight 1 on the `mcell` mask's nodes within `near` of a field and 0 elsewhere, so the open world's ground under a field is
## the one it is laid on (ploughed level of the gullies). The villages' ways go in too (`ways`), bucketed by `tile`; the weight
## eases out from each item (`mcell` fine enough to hold a lane: the mounts pass 4 m). `to_region` takes the drawer's frame to the region root's
static func cut_records(fields: Array, G: Object, to_region: Transform3D, key: String, gcell: float, mcell: float, near := 24.0,
		ways: Array = [], tile := 512.0) -> Array:
	# the items, each a shape and its ramp: a field's rectangle held whole to `near`/2 and eased out to `near`; a way's tread
	# (2026-12-16, the owner: "a road disconnect here", "weird kinks in the road by the bridge": the strips follow the bake, the
	# open world's 4 m ground stood through them) held to its edge and 2 m past, eased out over WAY_EASE
	var items: Array = []
	for f_v: Variant in fields:
		var c := _corners(f_v as Dictionary)
		var r := Rect2(c[0], Vector2.ZERO)
		for p: Vector2 in c:
			r = r.expand(p)
		items.append({"rect": r, "hold": near * 0.5, "ease": near})
	for w_v: Variant in ways:
		var w: Dictionary = w_v
		var P: Array = w.get("pts", [])
		var hw := float(w.get("w", 4.0)) * 0.5
		for q in range(P.size() - 1):
			var a := _pxz(P[q])
			var b := _pxz(P[q + 1])
			items.append({"seg": [a, b], "rect": Rect2(a, Vector2.ZERO).expand(b), "hold": hw + 2.0, "ease": hw + WAY_EASE})
	# bucketed by `tile` (a record's grid is a square round its items: one round a 1.8 km road would be 2 km wide)
	var by := {}
	for it_v: Variant in items:
		var r: Rect2 = (it_v as Dictionary)["rect"]
		var c := r.get_center()
		var k := "%d_%d" % [floori(c.x / tile), floori(c.y / tile)]
		if not by.has(k):
			by[k] = []
		(by[k] as Array).append(it_v)
	var out: Array = []
	for k: String in by.keys():
		var I: Array = by[k]
		var R := Rect2()
		var first := true
		for it_v: Variant in I:
			var r: Rect2 = ((it_v as Dictionary)["rect"] as Rect2).grow(float((it_v as Dictionary)["ease"]))
			R = r if first else R.merge(r)
			first = false
		var cen := R.get_center()
		var ghalf := ceilf((maxf(R.size.x, R.size.y) * 0.5) / mcell) * mcell + mcell
		var gn := int(round(2.0 * ghalf / gcell)) + 1
		var grid := PackedFloat32Array()
		grid.resize(gn * gn)
		for j in range(gn):
			for i in range(gn):
				grid[j * gn + i] = float(G.call("height_at", cen.x - ghalf + i * gcell, cen.y - ghalf + j * gcell))
		var mn := int(round(2.0 * ghalf / mcell)) + 1
		var mask := PackedFloat32Array()
		mask.resize(mn * mn)
		for it_v: Variant in I:
			var it: Dictionary = it_v
			var hold: float = it["hold"]
			var ease: float = it["ease"]
			var r: Rect2 = (it["rect"] as Rect2).grow(ease)
			var seg: Array = it.get("seg", [])
			var rr: Rect2 = it["rect"]
			for j in range(maxi(0, int(floor((r.position.y - cen.y + ghalf) / mcell))), mini(mn, int(ceil((r.end.y - cen.y + ghalf) / mcell)) + 1)):
				for i in range(maxi(0, int(floor((r.position.x - cen.x + ghalf) / mcell))), mini(mn, int(ceil((r.end.x - cen.x + ghalf) / mcell)) + 1)):
					var p := Vector2(cen.x - ghalf + i * mcell, cen.y - ghalf + j * mcell)
					var d: float
					if seg.is_empty():
						d = Vector2(maxf(0.0, maxf(rr.position.x - p.x, p.x - rr.end.x)), maxf(0.0, maxf(rr.position.y - p.y, p.y - rr.end.y))).length()
					else:
						d = p.distance_to(Geometry2D.get_closest_point_to_segment(p, seg[0], seg[1]))
					var v := 1.0 - clampf((d - hold) / maxf(ease - hold, 0.01), 0.0, 1.0)
					if v > mask[j * mn + i]:
						mask[j * mn + i] = v
		var on := 0
		for v: float in mask:
			if v > 0.0:
				on += 1
		var bx := Rect2(Vector2(to_region.origin.x, to_region.origin.z), Vector2.ZERO)
		var bfirst := true
		for sx: float in [-ghalf, ghalf]:
			for sz: float in [-ghalf, ghalf]:
				var p3 := to_region * Vector3(cen.x + sx, 0.0, cen.y + sz)
				bx = Rect2(Vector2(p3.x, p3.z), Vector2.ZERO) if bfirst else bx.expand(Vector2(p3.x, p3.z))
				bfirst = false
		out.append({"key": key + ":" + k, "pin": Vector2(to_region.origin.x, to_region.origin.z), "rot": to_region.basis.get_euler().y + PI,
			"c0": cen.x, "c1": cen.y, "level": to_region.origin.y, "grid": grid, "gn": gn, "gcell": gcell, "ghalf": ghalf, "mn": mn,
			"mcell": mcell, "mask": mask, "box": bx, "mask_on": on})
	return out


static func _pxz(p_v: Variant) -> Vector2:
	var p: Array = p_v
	return Vector2(float(p[0]), float(p[2] if p.size() >= 3 else p[1]))


static func boxes(fields: Array) -> Array:
	var out: Array = []
	for f_v: Variant in fields:
		out.append(box_of(f_v as Dictionary))
	return out


## a growing triangle list with per-vertex normals (wound clockwise seen from the normal's side: Godot's front face)
class Tris:
	var V := PackedVector3Array()
	var N := PackedVector3Array()

	func tri(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3) -> void:
		var n := na + nb + nc
		if ((b - a).cross(c - a)).dot(n) > 0.0:
			V.append_array([a, c, b])
			N.append_array([na, nc, nb])
		else:
			V.append_array([a, b, c])
			N.append_array([na, nb, nc])

	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
		tri(a, b, c, n, n, n)
		tri(a, c, d, n, n, n)

	func mesh(mat: Material) -> ArrayMesh:
		if V.is_empty():
			return null
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = V
		arr[Mesh.ARRAY_NORMAL] = N
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		m.surface_set_material(0, mat)
		return m


static func _corners(f: Dictionary) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for q: Variant in (f["corners"] as Array):
		out.append(Vector2(float((q as Array)[0]), float((q as Array)[1])))
	return out


static func _bil(c: Array[Vector2], s: float, t: float) -> Vector2:
	return c[0].lerp(c[1], s).lerp(c[3].lerp(c[2], s), t)


static func _normal(h: Callable, x: float, z: float) -> Vector3:
	var e := 1.5
	return Vector3(float(h.call(x - e, z)) - float(h.call(x + e, z)), 2.0 * e, float(h.call(x, z - e)) - float(h.call(x, z + e))).normalized()


## a field laid over the ground: its quad on a grid, FIELD_LIFT over it
static func _drape(T: Tris, c: Array[Vector2], h: Callable) -> void:
	var nu := maxi(1, int(ceil(maxf(c[0].distance_to(c[1]), c[3].distance_to(c[2])) / CELL)))
	var nv := maxi(1, int(ceil(maxf(c[0].distance_to(c[3]), c[1].distance_to(c[2])) / CELL)))
	var P: Array[Vector3] = []
	var Nn: Array[Vector3] = []
	for j in range(nv + 1):
		for i in range(nu + 1):
			var q := _bil(c, float(i) / nu, float(j) / nv)
			P.append(Vector3(q.x, float(h.call(q.x, q.y)) + FIELD_LIFT, q.y))
			Nn.append(_normal(h, q.x, q.y))
	for j in range(nv):
		for i in range(nu):
			var a := j * (nu + 1) + i
			var b := a + 1
			var d := a + nu + 1
			var e := d + 1
			T.tri(P[a], P[b], P[e], Nn[a], Nn[b], Nn[e])
			T.tri(P[a], P[e], P[d], Nn[a], Nn[e], Nn[d])


## the ground's highest and lowest over a quad (sampled on about 2.5 m)
static func _range_over(c: Array[Vector2], h: Callable) -> Vector2:
	var n := maxi(2, int(ceil(maxf(c[0].distance_to(c[1]), c[0].distance_to(c[3])) / 2.5)))
	var lo := INF
	var hi := -INF
	for j in range(n + 1):
		for i in range(n + 1):
			var q := _bil(c, float(i) / n, float(j) / n)
			var y := float(h.call(q.x, q.y))
			lo = minf(lo, y)
			hi = maxf(hi, y)
	return Vector2(lo, hi)


## a paddy's plots: the parcel split in halves, again and again along whichever way its ground still falls more, until no plot's
## ground falls more than PADDY_DROP across it (or a plot is MIN_PLOT across); each plot a level floor just over the highest
## ground under it, its water, and a bund round it whose outer face runs down to the ground. Returns the plots, each
## [s0, s1, t0, t1, level] in the parcel's own (a bank's level -INF) (s along its first side, t along its fourth) for a plant to find its plot
const MIN_PLOT := 5.0
const BANK_OVER := 0.25
static func plots_of(c: Array[Vector2], h: Callable) -> Array:
	var out: Array = []
	var todo: Array = [[0.0, 1.0, 0.0, 1.0]]
	while not todo.is_empty():
		var r: Array = todo.pop_back()
		var q := _sub(c, r)
		var rg := _range_over(q, h)
		var lu := q[0].distance_to(q[1])
		var lv := q[0].distance_to(q[3])
		if rg.y - rg.x > PADDY_DROP and maxf(lu, lv) > MIN_PLOT * 1.5:
			var gu := absf(float(h.call(q[1].x, q[1].y)) + float(h.call(q[2].x, q[2].y)) - float(h.call(q[0].x, q[0].y)) - float(h.call(q[3].x, q[3].y)))
			var gv := absf(float(h.call(q[3].x, q[3].y)) + float(h.call(q[2].x, q[2].y)) - float(h.call(q[0].x, q[0].y)) - float(h.call(q[1].x, q[1].y)))
			if (gu >= gv and lu > MIN_PLOT * 1.5) or lv <= MIN_PLOT * 1.5:
				var sm := (float(r[0]) + float(r[1])) * 0.5
				todo.append([r[0], sm, r[2], r[3]])
				todo.append([sm, r[1], r[2], r[3]])
			else:
				var tm := (float(r[2]) + float(r[3])) * 0.5
				todo.append([r[0], r[1], r[2], tm])
				todo.append([r[0], r[1], tm, r[3]])
			continue
		# a plot the least size still too steep for a level floor is left a bank of the field's soil (no water, no rice)
		if rg.y - rg.x > PADDY_DROP + BANK_OVER:
			r.append(true)
		out.append(r)
	out.sort_custom(func(A: Array, B2: Array) -> bool: return float(A[2]) < float(B2[2]) or (float(A[2]) == float(B2[2]) and float(A[0]) < float(B2[0])))
	return out


## the quad of a parcel's (s0, s1, t0, t1)
static func _sub(c: Array[Vector2], r: Array) -> Array[Vector2]:
	return [_bil(c, float(r[0]), float(r[2])), _bil(c, float(r[1]), float(r[2])), _bil(c, float(r[1]), float(r[3])), _bil(c, float(r[0]), float(r[3]))]


## a plot's bund ring (inset BUND_W * 0.75 inside it, so two neighbours' bunds stand side by side, never in one plane) and floor
static func _rings(q: Array[Vector2]) -> Array:
	var cen := (q[0] + q[1] + q[2] + q[3]) * 0.25
	var r: Array[Vector2] = []
	var inner: Array[Vector2] = []
	for p: Vector2 in q:
		r.append(p + (cen - p).normalized() * BUND_W * 0.75)
	for p: Vector2 in r:
		inner.append(p + (cen - p).normalized() * BUND_W * 1.42)
	return [r, inner]


static func _paddy(F: Tris, W: Tris, B: Tris, c: Array[Vector2], h: Callable, S: Tris = null) -> Array:
	var plots := plots_of(c, h)
	for P_v: Variant in plots:
		var P: Array = P_v
		if P.size() > 4:   # a bank: [s0, s1, t0, t1, true] -> its level -INF, its soil laid over the ground
			P[4] = -INF
			if S != null:
				_drape(S, _sub(c, P), h)
			continue
		var RI := _rings(_sub(c, P))
		var r: Array[Vector2] = RI[0]
		var inner: Array[Vector2] = RI[1]
		var y := _range_over(r, h).y + 0.06
		P.append(y)
		F.quad(Vector3(inner[0].x, y, inner[0].y), Vector3(inner[1].x, y, inner[1].y), Vector3(inner[2].x, y, inner[2].y), Vector3(inner[3].x, y, inner[3].y), Vector3.UP)
		var yw := y + WATER_UP
		W.quad(Vector3(inner[0].x, yw, inner[0].y), Vector3(inner[1].x, yw, inner[1].y), Vector3(inner[2].x, yw, inner[2].y), Vector3(inner[3].x, yw, inner[3].y), Vector3.UP)
		var top := y + BUND_UP
		for e in range(4):
			var a := r[e]
			var b := r[(e + 1) % 4]
			var ia := inner[e]
			var ib := inner[(e + 1) % 4]
			var out_n := Vector3((a + b - ia - ib).x, 0.0, (a + b - ia - ib).y).normalized()
			# the bund's top
			B.quad(Vector3(a.x, top, a.y), Vector3(b.x, top, b.y), Vector3(ib.x, top, ib.y), Vector3(ia.x, top, ia.y), Vector3.UP)
			# its inner face, down to the floor
			B.quad(Vector3(ia.x, top, ia.y), Vector3(ib.x, top, ib.y), Vector3(ib.x, y, ib.y), Vector3(ia.x, y, ia.y), -out_n)
			# its outer face, down into the ground, in pieces along the edge
			var m := maxi(1, int(ceil(a.distance_to(b) / 2.5)))
			for s in range(m):
				var p0 := a.lerp(b, float(s) / m)
				var p1 := a.lerp(b, float(s + 1) / m)
				var g0 := float(h.call(p0.x, p0.y)) - 0.25
				var g1 := float(h.call(p1.x, p1.y)) - 0.25
				B.quad(Vector3(p0.x, top, p0.y), Vector3(p1.x, top, p1.y), Vector3(p1.x, minf(g1, y), p1.y), Vector3(p0.x, minf(g0, y), p0.y), out_n)
	return plots


## the plot (s, t) falls in, or null
static func plot_at(plots: Array, s: float, t: float) -> Variant:
	for P_v: Variant in plots:
		var P: Array = P_v
		if s >= float(P[0]) and s <= float(P[1]) and t >= float(P[2]) and t <= float(P[3]):
			return P
	return null


static func _card_mesh(town: Object, card: String, ht: float, wd: float) -> ArrayMesh:
	var m := StandardMaterial3D.new()
	var img := Image.new()
	var path := str(town.get("repo_root")) + "/core/materials/library/" + card + "/albedo.png"
	if img.load(path) == OK:
		img.resize(256, 256, Image.INTERPOLATE_BILINEAR)
		img.generate_mipmaps()
		m.albedo_texture = ImageTexture.create_from_image(img)
	else:
		push_warning("xa_fields: no " + path)
		m.albedo_color = Color(0.3, 0.42, 0.16)
	# alpha hash, not scissor: a thin card (the grain's heads) loses its alpha in the far mipmaps and a scissored field went bare
	# past about 60 m; the hash keeps the coverage
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_HASH
	m.alpha_hash_scale = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.85
	var T := Tris.new()
	var uv := PackedVector2Array()
	for a: float in [0.0, PI * 0.5]:
		var dx := Vector3(cos(a), 0.0, sin(a)) * wd * 0.5
		var p0 := -dx
		var p1 := dx
		T.V.append_array([p0, p1, p1 + Vector3.UP * ht, p0, p1 + Vector3.UP * ht, p0 + Vector3.UP * ht])
		T.N.append_array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
		uv.append_array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(0, 0)])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = T.V
	arr[Mesh.ARRAY_NORMAL] = T.N
	arr[Mesh.ARRAY_TEX_UV] = uv
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mesh.surface_set_material(0, m)
	return mesh


static func _hash(a: int, b: int) -> float:
	var x := (a * 73856093) ^ (b * 19349663)
	x = (x ^ (x >> 13)) * 1274126177
	return float((x ^ (x >> 16)) & 0xffff) / 65535.0


## the fields under `parent`; returns {fields, paddies, terraces, plants, chunks}
static func build(parent: Node3D, fields: Array, h: Callable, town: Object, name := "Fields") -> Dictionary:
	var st := {"fields": 0, "paddies": 0, "terraces": 0, "plants": 0, "chunks": 0}
	if fields.is_empty():
		return st
	var root := Node3D.new()
	root.name = name
	parent.add_child(root)
	var soils := {}   # tint key -> Tris
	var soil_of := func(k: String) -> Tris:
		if not soils.has(k):
			soils[k] = Tris.new()
		return soils[k]
	var floor_t := Tris.new()
	var water_t := Tris.new()
	var bund := Tris.new()
	var plants := {}   # card key -> {Vector2i chunk -> [Transform3D]}
	var fi := 0
	for f_v: Variant in fields:
		var f: Dictionary = f_v
		var c := _corners(f)
		if c.size() != 4:
			continue
		fi += 1
		var paddy := str(f.get("kind", "field")) == "paddy"
		var levels: Array = []
		if paddy:
			levels = _paddy(floor_t, water_t, bund, c, h, soil_of.call("bank"))
			st["paddies"] += 1
			st["terraces"] += levels.size()
		else:
			var tk := str(f.get("bucket", "grain")) if str(f.get("state", "crop")) == "crop" else "bank"
			_drape(soil_of.call(tk if SOIL_TINT.has(tk) else "grain"), c, h)
			st["fields"] += 1
		if str(f.get("state", "crop")) != "crop":
			continue
		# the crop: rows across v, every ROW_GAP, a plant every PLANT_GAP along u (the rows inset a metre from the edge)
		var card := card_of(f)
		var key := str(card[0])
		if not plants.has(key):
			plants[key] = {}
		var lu := c[0].distance_to(c[1])
		var lv := c[0].distance_to(c[3])
		var rg := PADDY_ROW_GAP if paddy else ROW_GAP
		var pg := PADDY_PLANT_GAP if paddy else PLANT_GAP
		var nr := maxi(1, int(floor((lv - 2.0) / rg)))
		var np := maxi(1, int(floor((lu - 2.0) / pg)))
		var ht := float(card[1])
		for r in range(nr + 1):
			var t := (1.0 + r * rg) / lv
			for p in range(np + 1):
				var jit := _hash(fi * 131 + r, p)
				var s := (1.0 + p * pg + (jit - 0.5) * 0.4) / lu
				var q := _bil(c, s, t)
				var y := 0.0
				if paddy:
					# the plot a plant stands in, at its floor; none on a bund
					var Pl: Variant = plot_at(levels, s, t)
					if Pl == null or float((Pl as Array)[4]) == -INF:
						continue
					y = float((Pl as Array)[4]) + 0.02
				else:
					y = float(h.call(q.x, q.y)) + FIELD_LIFT
				var sc := 0.8 + 0.4 * _hash(p * 7 + r, fi)
				var xf := Transform3D(Basis(Vector3.UP, jit * TAU).scaled(Vector3(sc, sc * (0.9 + 0.2 * jit), sc)), Vector3(q.x, y, q.y))
				var ck := Vector2i(floori(q.x / CHUNK), floori(q.y / CHUNK))
				if not (plants[key] as Dictionary).has(ck):
					(plants[key] as Dictionary)[ck] = []
				((plants[key] as Dictionary)[ck] as Array).append(xf)
				st["plants"] += 1
	var add := func(n: String, mesh: Mesh, shadow: bool) -> void:
		if mesh == null:
			return
		var mi := MeshInstance3D.new()
		mi.name = n
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	for tk: String in soils.keys():
		var T2: Array = SOIL_TINT[tk]
		var sm: Material = town.call("lib_mat", "ground.tilled", 3.0, T2[0], float(T2[1]))
		# --fields-debug: the soil magenta and over everything (a field hidden under the drawn ground shows through)
		if OS.get_cmdline_user_args().has("--fields-debug"):
			var dm := StandardMaterial3D.new()
			dm.albedo_color = Color(1, 0, 1)
			dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			dm.no_depth_test = true
			sm = dm
		add.call("Soil_" + tk, (soils[tk] as Tris).mesh(sm), false)
	add.call("PaddyFloors", floor_t.mesh(town.call("lib_mat", "ground.paddy.wet", 3.0) as Material), false)
	add.call("Bunds", bund.mesh(town.call("lib_mat", "ground.grass_ground", 2.0) as Material), true)
	var water := ShaderMaterial.new()
	water.shader = load("res://shaders/water_still.gdshader")
	water.set_shader_parameter("colour", Vector3(0.05, 0.09, 0.04))
	add.call("PaddyWater", water_t.mesh(water), false)
	# the crops: a MultiMesh a card a chunk, drawn to CROP_RANGE
	var cards := {}
	for f_v: Variant in fields:
		var cd := card_of(f_v as Dictionary)
		cards[str(cd[0])] = cd
	for key: String in plants.keys():
		var cd: Array = cards[key]
		var mesh := _card_mesh(town, key, float(cd[1]), float(cd[2]))
		for ck_v: Variant in (plants[key] as Dictionary).keys():
			var xfs: Array = (plants[key] as Dictionary)[ck_v]
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mesh
			mm.instance_count = xfs.size()
			for i in range(xfs.size()):
				mm.set_instance_transform(i, xfs[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "Crop_%s_%d_%d" % [key.get_extension(), (ck_v as Vector2i).x, (ck_v as Vector2i).y]
			mmi.multimesh = mm
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = CROP_RANGE
			mmi.visibility_range_end_margin = 30.0
			mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
			root.add_child(mmi)
			st["chunks"] += 1
	root.set_meta("stats", st)
	return st
