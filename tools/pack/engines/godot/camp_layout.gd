class_name CampLayout
extends RefCounted
## A camp from a head count, as a list of pieces to place: the same rule as Tools/camp_layout.py and
## Tools/CampLayout.cs, so the three give the same camp (checked to a millimetre on every camp in Camps/).
##
##   var man: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pack + "/manifest.json"))
##   var styles: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pack + "/Camps/styles.json"))
##   var camp: Dictionary = CampLayout.layout(man, styles, 40, "steppe", "horseshoe")
##   CampLayout.place(camp, pack, $Camp)
##
## A camp is {heads, style, formation, gap, records: [{id, role, piece, file, x, z, ry, ...}], short: [ids not
## placed], overlaps}. Place each record's file at (x, 0, z), turned ry radians about +Y; the way in is +Z, the hearth
## at the origin. Formations: ring, horseshoe, rows, halt (Camps/README in CAMPS.md says what each is). A style names
## the piece each role takes (Camps/styles.json): edit it, or add your own. Nothing is random.

const GAP := 2.0
const COMMON := 14.0
const HOUSEHOLD := 5
const RANK := {"leader": 0, "council": 1, "sleep": 3, "guard": 4, "workshop": 5, "store": 5, "mess": 6}
const OUTSIDE := ["latrine", "pickets"]
const TRIES := [[0.0, 0.0], [2.0, 0.0], [0.0, 0.03], [0.0, -0.03], [4.0, 0.0], [2.0, 0.05], [2.0, -0.05], [6.0, 0.0],
	[4.0, 0.08], [4.0, -0.08], [9.0, 0.0], [12.0, 0.0], [9.0, 0.1], [9.0, -0.1], [16.0, 0.0], [20.0, 0.0], [26.0, 0.0],
	[32.0, 0.0]]


## [[role, count], ...] for a head count.
static func program(heads: int) -> Array:
	var out: Array = [["leader", 1]]
	if heads >= 40:
		out.append(["council", 1])
	out.append(["sleep", maxi(1, int(ceil(maxi(0, heads - HOUSEHOLD) / float(HOUSEHOLD))))])
	out.append(["mess", _per(heads, 40)])
	out.append(["store", _per(heads, 40)])
	if heads >= 12:
		out.append(["guard", _per(heads, 30)])
	if heads >= 40:
		out.append(["workshop", 2 if heads >= 120 else 1])
	out.append(["latrine", _per(heads, 40)])
	out.append(["pickets", _per(heads, 40)])
	return out


static func _per(heads: int, k: int) -> int:
	return maxi(1, int(ceil(heads / float(k))))


## The footprint's four corners on the ground, turned by ry (+Z local is (sin ry, cos ry)).
static func corners(r: Dictionary, pad: float = 0.0) -> Array:
	var c: float = cos(float(r["ry"]))
	var s: float = sin(float(r["ry"]))
	var ox: float = float(r["x"]) + c * float(r["cx"]) + s * float(r["cz"])
	var oz: float = float(r["z"]) - s * float(r["cx"]) + c * float(r["cz"])
	var hw: float = float(r["w"]) / 2.0 + pad
	var hd: float = float(r["d"]) / 2.0 + pad
	var out: Array = []
	for ab: Array in [[-1.0, -1.0], [1.0, -1.0], [1.0, 1.0], [-1.0, 1.0]]:
		out.append(Vector2(ox + c * hw * ab[0] + s * hd * ab[1], oz - s * hw * ab[0] + c * hd * ab[1]))
	return out


## True when two convex quads are separated (an exact test on both quads' edge normals).
static func apart(a: Array, b: Array) -> bool:
	for poly: Array in [a, b]:
		for j: int in 4:
			var p: Vector2 = poly[j]
			var q: Vector2 = poly[(j + 1) % 4]
			var nx: float = -(q.y - p.y)
			var nz: float = q.x - p.x
			var amin: float = INF
			var amax: float = -INF
			var bmin: float = INF
			var bmax: float = -INF
			for k: int in 4:
				var pa: float = a[k].x * nx + a[k].y * nz
				var pb: float = b[k].x * nx + b[k].y * nz
				amin = minf(amin, pa)
				amax = maxf(amax, pa)
				bmin = minf(bmin, pb)
				bmax = maxf(bmax, pb)
			if amax <= bmin + 1e-6 or bmax <= amin + 1e-6:
				return true
	return false


static func overlaps(a: Dictionary, b: Dictionary, gap: float) -> bool:
	return not apart(corners(a, gap / 2.0), corners(b, gap / 2.0))


static func _span(t: Dictionary) -> float:
	return maxf(float(t["w"]), float(t["d"]))


static func _face(t: Dictionary, x: float, z: float, tx: float, tz: float) -> Dictionary:
	var r: Dictionary = t.duplicate()
	r["x"] = x
	r["z"] = z
	r["ry"] = atan2(tx - x, tz - z)
	return r


static func _fits(r: Dictionary, placed: Array, gap: float) -> bool:
	for q: Dictionary in placed:
		if overlaps(r, q, gap):
			return false
	return true


## The camp for `heads` people in a style and a formation. `man` is the pack's manifest (each piece's bounds),
## `styles` the table of Camps/styles.json.
static func layout(man: Dictionary, styles: Dictionary, heads: int, style: String, formation: String,
		gap: float = GAP, way: Vector2 = Vector2(0.0, 1.0), wind: Vector2 = Vector2(0.7071, -0.7071)) -> Dictionary:
	var pieces: Dictionary = {}
	for p: Dictionary in man["pieces"]:
		pieces[p["id"]] = p
	var roles: Dictionary = styles[style]
	var want: Array = []
	for rn: Array in program(heads):
		var pid: String = roles[rn[0]]
		if not pieces.has(pid):
			push_error("the style %s names %s, which the pack does not have" % [style, pid])
			return {}
		var lo: Array = pieces[pid]["bounds"]["min"]
		var hi: Array = pieces[pid]["bounds"]["max"]
		for k: int in int(rn[1]):
			want.append({"id": "%s_%d" % [rn[0], k + 1], "role": rn[0], "piece": pid, "file": pieces[pid]["file"],
				"w": float(hi[0]) - float(lo[0]), "d": float(hi[2]) - float(lo[2]),
				"cx": (float(lo[0]) + float(hi[0])) / 2.0, "cz": (float(lo[2]) + float(hi[2])) / 2.0})
	var placed: Array = []
	var short: Array = []
	var inner: Array = []
	var outer: Array = []
	for t: Dictionary in want:
		if OUTSIDE.has(t["role"]):
			outer.append(t)
		else:
			inner.append(t)
	var order: Array = inner.duplicate()
	order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if RANK[a["role"]] != RANK[b["role"]]:
			return RANK[a["role"]] < RANK[b["role"]]
		if float(a["w"]) != float(b["w"]):
			return float(a["w"]) > float(b["w"])
		return String(a["id"]) < String(b["id"]))
	var reach: float = 0.0
	var ox: float = 0.0
	var oz: float = 0.0
	if formation == "ring" or formation == "horseshoe":
		var opening: float = PI / 2.0 if formation == "horseshoe" else 0.55
		var total: float = 0.0
		var maxd: float = 0.0
		for t: Dictionary in order:
			total += _span(t) + gap + 1.5
			maxd = maxf(maxd, _span(t))
		var R: float = maxf(COMMON + maxd / 2.0, total / (2.0 * PI - opening))
		var a0: float = atan2(-way.y, -way.x)
		var left: Array = []
		var right: Array = []
		var ul: float = 0.0
		var ur: float = 0.0
		for i: int in range(1, order.size()):
			var t: Dictionary = order[i]
			if ul <= ur:
				left.append(t)
				ul += _span(t) + gap + 1.5
			else:
				right.append(t)
				ur += _span(t) + gap + 1.5
		var slots: Array = [[order[0], a0]]
		for sd: Array in [[left, 1.0], [right, -1.0]]:
			var a: float = (_span(order[0]) + gap + 1.5) / 2.0 / R
			for t: Dictionary in sd[0]:
				var da: float = (_span(t) + gap + 1.5) / R
				slots.append([t, a0 + float(sd[1]) * (a + da / 2.0)])
				a += da
		for sl: Array in slots:
			var t: Dictionary = sl[0]
			var done := false
			for tr: Array in TRIES:
				var half: float = _span(t) / 2.0
				var r0: float = R + half + float(tr[0])
				if r0 - half < COMMON:
					continue
				var ang: float = float(sl[1]) + float(tr[1])
				var r: Dictionary = _face(t, cos(ang) * r0, sin(ang) * r0, 0.0, 0.0)
				if _fits(r, placed, gap):
					placed.append(r)
					done = true
					break
			if not done:
				short.append(t["id"])
		reach = R + maxd + 6.0
	elif formation == "rows":
		var street := 6.0
		var lines: Array = order.duplicate()
		var grp := func(t: Dictionary) -> int:
			if t["role"] == "leader" or t["role"] == "council":
				return 0
			if t["role"] == "mess" or t["role"] == "store" or t["role"] == "workshop":
				return 2
			return 1
		lines.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			if grp.call(a) != grp.call(b):
				return grp.call(a) < grp.call(b)
			return String(a["id"]) < String(b["id"]))
		var per_line: int = maxi(4, int(ceil(sqrt(lines.size() * 1.5))))
		var width: float = 0.0
		for t: Dictionary in lines:
			width = maxf(width, _span(t))
		width += gap
		var col := 0
		var k := 0
		while k < lines.size():
			var sx: float = col * (2.0 * width + street + gap)
			var zl := 0.0
			var zr := 0.0
			for n: int in per_line * 2:
				if k >= lines.size():
					break
				var t: Dictionary = lines[k]
				var side: float = 1.0 if n % 2 == 0 else -1.0
				var zz: float = zl if side == 1.0 else zr
				var half: float = _span(t) / 2.0
				var done := false
				for step: int in 60:
					var x: float = sx + side * (street / 2.0 + half)
					var z: float = -(zz + half + step * 0.5)
					var r: Dictionary = _face(t, x, z, sx, z)
					if _fits(r, placed, gap):
						placed.append(r)
						if side == 1.0:
							zl = zz + 2.0 * half + step * 0.5 + gap
						else:
							zr = zz + 2.0 * half + step * 0.5 + gap
						done = true
						break
				if not done:
					short.append(t["id"])
				k += 1
			col += 1
		for r: Dictionary in placed:
			r["x"] = -float(r["x"])
			r["z"] = -float(r["z"])
			r["ry"] = float(r["ry"]) + PI
		# the arcs for the latrines and pickets centre on the lines' middle, not on the hearth at their head
		if not placed.is_empty():
			var x0 := INF
			var x1 := -INF
			var z0 := INF
			var z1 := -INF
			for r: Dictionary in placed:
				var h: float = _span(r) / 2.0
				x0 = minf(x0, float(r["x"]) - h)
				x1 = maxf(x1, float(r["x"]) + h)
				z0 = minf(z0, float(r["z"]) - h)
				z1 = maxf(z1, float(r["z"]) + h)
			ox = (x0 + x1) / 2.0
			oz = (z0 + z1) / 2.0
		reach = 10.0 if placed.is_empty() else -INF
		for r: Dictionary in placed:
			reach = maxf(reach, Vector2(float(r["x"]) - ox, float(r["z"]) - oz).length() + _span(r))
	elif formation == "halt":
		var road := 5.0
		var guards: Array = []
		var rest: Array = []
		for t: Dictionary in order:
			if t["role"] == "guard":
				guards.append(t)
			else:
				rest.append(t)
		var line: Array = guards.slice(0, 1) + rest + guards.slice(1)
		var zl := 0.0
		var zr := 0.0
		for n: int in line.size():
			var t: Dictionary = line[n]
			var side: float = 1.0 if n % 2 == 0 else -1.0
			var zz: float = zl if side == 1.0 else zr
			var half: float = _span(t) / 2.0
			var done := false
			for step: int in 80:
				var x: float = side * (road / 2.0 + half)
				var zc: float = zz + half + step * 0.5
				var r: Dictionary = _face(t, x, zc, 0.0, zc)
				if _fits(r, placed, gap):
					placed.append(r)
					if side == 1.0:
						zl = zc + half + gap
					else:
						zr = zc + half + gap
					done = true
					break
			if not done:
				short.append(t["id"])
		if not placed.is_empty():
			var zmin := INF
			var zmax := -INF
			for r: Dictionary in placed:
				zmin = minf(zmin, float(r["z"]))
				zmax = maxf(zmax, float(r["z"]))
			var mid: float = (zmin + zmax) / 2.0
			for r: Dictionary in placed:
				r["z"] = float(r["z"]) - mid
		reach = 10.0 if placed.is_empty() else -INF
		for r: Dictionary in placed:
			reach = maxf(reach, absf(float(r["x"])) + _span(r))
	else:
		push_error("no formation %s" % formation)
		return {}
	# the latrines and pickets: outside, downwind, the first fit on arcs out from the camp
	var aw: float = atan2(wind.y, wind.x)
	for t: Dictionary in outer:
		var done := false
		for ring: int in 12:
			var r0: float = reach + ring * 7.0 + _span(t) / 2.0
			var n: int = maxi(3, int(r0 * 2.2 / 6.0))
			for j: int in n + 1:
				var s: int = 0 if j == 0 else (1 if j % 2 == 1 else -1) * int(ceil(j / 2.0))
				if absf(s * 6.0 / r0) > 1.4:
					continue
				var a: float = aw + s * 6.0 / r0
				var r: Dictionary = _face(t, ox + cos(a) * r0, oz + sin(a) * r0, ox, oz)
				if _fits(r, placed, gap):
					placed.append(r)
					done = true
					break
			if done:
				break
		if not done:
			short.append(t["id"])
	var n_over := 0
	for i: int in placed.size():
		for j: int in range(i + 1, placed.size()):
			if overlaps(placed[i], placed[j], gap - 0.01):
				n_over += 1
	return {"heads": heads, "style": style, "formation": formation, "gap": gap, "records": placed, "short": short,
		"overlaps": n_over}


## A scene of Scenes/ (its records, lights and cameras) built under `parent`; returns the pieces placed. The first
## camera is made current.
static func place_scene(scene: Dictionary, pack_dir: String, parent: Node3D) -> Array:
	var made: Array = place(scene, pack_dir, parent)
	for i: int in (scene.get("lights", []) as Array).size():
		var l: Dictionary = scene["lights"][i]
		var o := OmniLight3D.new()
		o.name = "Light_%d" % (i + 1)
		o.position = Vector3(l["position"][0], l["position"][1], l["position"][2])
		o.light_color = Color(l["colour"][0], l["colour"][1], l["colour"][2])
		o.light_energy = float(l["intensity"])
		o.omni_range = float(l["range"])
		o.shadow_enabled = float(l["intensity"]) >= 2.0
		parent.add_child(o)
	var first := true
	for c: Dictionary in scene.get("cameras", []):
		var cam := Camera3D.new()
		cam.name = String(c["name"])
		cam.fov = float(c["fov"])
		var at := Vector3(c["position"][0], c["position"][1], c["position"][2])
		var to := Vector3(c["look_at"][0], c["look_at"][1], c["look_at"][2])
		cam.transform = Transform3D(Basis.looking_at(to - at, Vector3.UP), at)
		parent.add_child(cam)
		if first:
			cam.current = true
			first = false
	return made


## Every record's file put under `parent` at (x, y, z), turned ry about +Y (a camp, or a scene's instance list).
## A file under res:// (imported into the project) is instanced as a scene; any other path is read at run time.
static func place(camp: Dictionary, pack_dir: String, parent: Node3D) -> Array:
	var made: Array = []
	var cache: Dictionary = {}
	for r: Dictionary in camp["records"]:
		var path: String = pack_dir.path_join(String(r["file"]))
		if not cache.has(path):
			var proto: Node = null
			if path.begins_with("res://") and ResourceLoader.exists(path):
				var ps: PackedScene = load(path) as PackedScene
				if ps != null:
					proto = ps.instantiate()
			else:
				var doc := GLTFDocument.new()
				var state := GLTFState.new()
				if doc.append_from_file(path, state) == OK:
					proto = doc.generate_scene(state)
			if proto == null:
				push_error("cannot load %s" % path)
				continue
			cache[path] = proto
		var n: Node3D = (cache[path] as Node).duplicate() as Node3D
		n.name = String(r["id"])
		n.transform = Transform3D(Basis(Vector3.UP, float(r.get("ry", 0.0))),
			Vector3(float(r["x"]), float(r.get("y", 0.0)), float(r["z"])))
		if r.has("scale"):
			n.scale = Vector3.ONE * float(r["scale"])
		parent.add_child(n)
		made.append(n)
	for p: Node in cache.values():
		p.free()
	return made
