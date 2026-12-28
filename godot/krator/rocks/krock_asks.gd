extends RefCounted
## A STATION'S BOULDERS, AS PLACES FOR THE LAND'S SCANNED ROCK (2026-12-28). The stations' builders lay their plain rock as lumps: a ball squashed
## and notched (RfGeo._add_ellipsoid: a dozen facets round, one picture stretched about the whole of it), many to a mesh, or one such lump strewn
## by a MultiMesh (SwMountainRelief's felsenmeer). Up to nine metres across, among the hero slice's scans that lie on the land round them, they
## read as eggs and as slabs of blurred paint, and they stand where a player is meant to look. In the open world a lump is only asked for: where it
## stands, how long and how deep it is, how high its top, which way it lies. Its node is hidden (not freed: a station's audit counts it), and the
## rock streamer sets a scan of that size there (krock_crag.gd _asked), of its biome's rock, let into the ground, with a collider and coarser
## stages like the land's own crags.
## What is not plain rock stays the builder's: ribs of ore, fault mirrors and the black tors under their iris lichen, stones rubbed smooth by beasts,
## basalt columns, sinter.
## Where the scans do not stand (no --soils, or --no-crags) nothing is asked and nothing hidden. --old-station-stone: as before, too.
##   rocks.ask(KRockAsks.take(look, anchor))

const LUMPS := ["HorstSkyIslandCrags", "SavannahKopjeTors", "GlassRimGraniteTors", "VeiledRimCopperTorsAndChimes", "ChimesCascadeBoulderBanks",
	"ChaosStratigraphyOutcrops"]
const STREWN := "FelsenmeerMM"
const CUT_TO := ["HorstCragMossCaps"]      # moss laid on such lumps and cut to them; the scans grow the land's own green
const FACES := 60                    # a lump has at least so many (a column of six sides and a chime's post have fewer)
const SQUAT := Vector2(0.2, 1.6)     # and is so high for its length
const LEAST := 0.8                   # metres long: what is smaller the land's own loose stones stand for


static func on() -> bool:
	return not OS.get_cmdline_user_args().has("--old-station-stone")


## the lumps of the station built under `look`, in `anchor`'s frame, and their nodes hidden: rows [x, z, half its length, half its depth, the
## height of its top, the way its length lies (radians, from x toward z)]
static func take(look: Node3D, anchor: Node3D) -> Array:
	var out: Array = []
	if not on():
		return out
	var home := _to(anchor).affine_inverse()
	for n: Node in look.find_children("*", "GeometryInstance3D", true, false):
		var nm := str(n.name)
		if n is MultiMeshInstance3D and nm.begins_with(STREWN):
			var rows := of_strewn(n as MultiMeshInstance3D, home * _to(n as Node3D))
			if not rows.is_empty():
				out.append_array(rows)
				(n as Node3D).visible = false
		elif n is MeshInstance3D and LUMPS.has(nm):
			var rest: Array = []
			var rows := of_mesh((n as MeshInstance3D).mesh, home * _to(n as Node3D), rest)
			if rows.is_empty():
				continue
			out.append_array(rows)
			(n as Node3D).visible = false
			if not rest.is_empty():
				# what in that mesh is no lump is still the builder's (the basalt columns, the chimes' posts)
				var mi := MeshInstance3D.new()
				mi.name = nm + "Rest"
				mi.mesh = _mesh(rest)
				mi.material_override = (n as MeshInstance3D).material_override
				mi.transform = (n as Node3D).transform
				n.get_parent().add_child(mi)
		elif CUT_TO.has(nm):
			(n as Node3D).visible = false
	return out


## a node's place whether or not it is in the tree yet
static func _to(n: Node3D) -> Transform3D:
	if n.is_inside_tree():
		return n.global_transform
	var t := n.transform
	var p := n.get_parent()
	while p is Node3D:
		t = (p as Node3D).transform * t
		p = p.get_parent()
	return t


static func of_strewn(mmi: MultiMeshInstance3D, xf: Transform3D) -> Array:
	var out: Array = []
	var mm := mmi.multimesh
	if mm == null or mm.mesh == null:
		return out
	var V: PackedVector3Array = mm.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	# (a headless run's renderer keeps no instances: the builder leaves them as data too)
	var kept: Array = mmi.get_meta("xforms", [])
	for i in mm.instance_count:
		var t: Transform3D = xf * (kept[i] as Transform3D if i < kept.size() else mm.get_instance_transform(i))
		_row(t * V, out)
	return out


## the lumps of a mesh of many: its parts by what hangs together. `rest` takes what is none: [the surface's arrays, the corners' numbers left]
static func of_mesh(mesh: Mesh, xf: Transform3D, rest: Array) -> Array:
	var out: Array = []
	if mesh == null or mesh.get_surface_count() == 0:
		return out
	var arr := mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	if idx.is_empty():
		return out
	var up := PackedInt32Array()
	up.resize(V.size())
	for i in V.size():
		up[i] = i
	for f in range(0, idx.size(), 3):
		var a := _head(up, idx[f])
		for k in 2:
			var b := _head(up, idx[f + 1 + k])
			if a != b:
				up[maxi(a, b)] = mini(a, b)
				a = mini(a, b)
	var faces := {}
	for f in range(0, idx.size(), 3):
		(faces.get_or_add(_head(up, idx[f]), []) as Array).append(f)
	var left := PackedInt32Array()
	for r: int in faces:
		var mine: Array = faces[r]
		var had := out.size()
		if mine.size() >= FACES:
			var P := PackedVector3Array()
			for f: int in mine:
				P.append(V[idx[f]])
				P.append(V[idx[f + 1]])
				P.append(V[idx[f + 2]])
			_row(xf * P, out)
		if out.size() == had:
			for f: int in mine:
				left.append_array(PackedInt32Array([idx[f], idx[f + 1], idx[f + 2]]))
	if not out.is_empty() and not left.is_empty():
		rest.append(arr)
		rest.append(left)
	return out


static func _head(up: PackedInt32Array, i: int) -> int:
	while up[i] != i:
		i = up[i]
	return i


static func _row(P: PackedVector3Array, out: Array) -> void:
	var n := float(P.size())
	var mid := Vector2.ZERO
	var top := -INF
	var low := INF
	for v in P:
		mid += Vector2(v.x, v.z)
		top = maxf(top, v.y)
		low = minf(low, v.y)
	mid /= n
	var xx := 0.0
	var zz := 0.0
	var xz := 0.0
	for v in P:
		var d := Vector2(v.x, v.z) - mid
		xx += d.x * d.x
		zz += d.y * d.y
		xz += d.x * d.y
	var yaw := 0.5 * atan2(2.0 * xz, xx - zz)
	var ax := Vector2.from_angle(yaw)
	var lo := Vector2(INF, INF)
	var hi := -lo
	for v in P:
		var d := Vector2(v.x, v.z) - mid
		var q := Vector2(d.dot(ax), -d.x * ax.y + d.y * ax.x)
		lo = lo.min(q)
		hi = hi.max(q)
	var half := 0.5 * (hi - lo)
	var c := 0.5 * (hi + lo)
	var long := 2.0 * half.x
	if long < LEAST or top - low < SQUAT.x * long or top - low > SQUAT.y * long:
		return
	var at := mid + ax * c.x + Vector2(-ax.y, ax.x) * c.y
	out.append([at.x, at.y, half.x, half.y, top, yaw])


static func _mesh(rest: Array) -> ArrayMesh:
	var arr: Array = (rest[0] as Array).duplicate()
	arr[Mesh.ARRAY_INDEX] = rest[1]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m
