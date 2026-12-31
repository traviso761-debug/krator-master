extends RefCounted
## STRONGBOW'S PEOPLE-SIZED PARTS on a design stood up at another scale (Greater Xanadu: 69%). The owner, 2026-12-22: "if need be,
## we can adjust the number of floors/window rows rather than make things awkwardly sized for people". So the shell keeps its
## shape and what people use keeps its size:
##   - rows():   the dwelling pattern (7 storeys a repeat) laid with 5: fewer, full-height storeys and wider windows;
##   - town():   every house at its own full size on its own plot, front on its street; those that no longer fit left out;
##   - stalls(): the lobby's bazaar stalls at full size;
##   - carve():  a doorway cut through the shell's faces at full height.
## Everything works on the design KratorWorld.build returns, in the DESIGN's metres (sb_seat.gd), before it is scaled: g = 1 / scale
## is how much a people-sized thing grows there. The plots are strongbow/sb_town.json (node godot/tools/strongbow_town_data.js).

const DATA := "res://strongbow/sb_town.json"
const PAGE := Vector3(0.0, -900.0, 31.876)     # a point of the page (floor y 0, face foot z 0) in the design's frame
const ROWS := 7                                # the storeys in one repeat of the dwelling pattern (kits/ancients D.STO = 25.6 / 7)
const STOREY := 25.6 / 7.0
const LOBBY := Vector2(0.0, 127.872)           # page x, z
const TOWN_TOP := 60.0                         # nothing of a house stands higher over the floor
## how tall the town's low buildings stand (metres, the page's): a house may stand in a hill to half its height
const TALL := {"xa_scrap_shacks": 3.3, "xa_scrap_hull": 4.9, "xa_scrap_bazaar": 7.7, "xa_scrap_store": 7.9, "xa_scrap_farm": 8.8, "xa_scrap_tank_house": 9.1,
	"xa_scrap_granary": 9.7}
const GAP := 0.3                               # houses keep this far apart, and this far off a street (design metres)


static func data() -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	return d if d is Dictionary else {}


# ---------------------------------------------------------------- instance rows, by their buffer (a headless run keeps only that)

static func stride(mm: MultiMesh) -> int:
	return 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)


static func get_xf(b: PackedFloat32Array, o: int) -> Transform3D:
	return Transform3D(Vector3(b[o], b[o + 4], b[o + 8]), Vector3(b[o + 1], b[o + 5], b[o + 9]), Vector3(b[o + 2], b[o + 6], b[o + 10]),
		Vector3(b[o + 3], b[o + 7], b[o + 11]))


static func put_xf(b: PackedFloat32Array, o: int, t: Transform3D) -> void:
	for r in 3:
		b[o + r * 4] = t.basis.x[r]
		b[o + r * 4 + 1] = t.basis.y[r]
		b[o + r * 4 + 2] = t.basis.z[r]
		b[o + r * 4 + 3] = t.origin[r]


## out of sight, its row kept (the rows' level of detail counts them: krator/lod_prefix.gd)
static func hide_xf(t: Transform3D) -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(t.origin.x, -960.0, t.origin.z))


static func multis(design: Node3D) -> Array:
	return design.get_node("Items").get_children().filter(func(n: Node) -> bool:
		return n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null)


static func unit_box(mm: MultiMesh) -> bool:
	return mm.mesh != null and mm.mesh.get_aabb().size.is_equal_approx(Vector3.ONE) and mm.mesh.get_faces().size() == 36


# ---------------------------------------------------------------- the storeys

## how many storeys a repeat of the pattern carries at scale k: whole, so a drum of whole repeats keeps whole storeys
static func rows_at(k: float) -> int:
	return clampi(int(round(float(ROWS) * k)), 1, ROWS)


static func rows(design: Node3D, k: float) -> Dictionary:
	var n := rows_at(k)
	var f := float(n) / float(ROWS)
	var rep := {"rows": n, "storey_m": snappedf(STOREY * k / f, 0.01), "buckets": 0}
	for b: Node in design.get_node("Buckets").get_children():
		var mi := b as MeshInstance3D
		if mi == null or not is_dwelling(mi):
			continue
		var m := (mi.material_override as ShaderMaterial).duplicate() as ShaderMaterial
		var s: Variant = m.get_shader_parameter("uv_scale")
		var u: Vector3 = s if s is Vector3 else Vector3.ONE
		m.set_shader_parameter("uv_scale", Vector3(u.x * f, u.y * f, u.z))
		mi.material_override = m
		mi.set_meta("sb_rows", n)
		rep["buckets"] = int(rep["buckets"]) + 1
	return rep


## the bucket that wears the dwelling pattern (dark windows in concrete: the page's `res` list, colour a49a8a in the ruin)
static func is_dwelling(mi: MeshInstance3D) -> bool:
	var m := mi.material_override as ShaderMaterial
	if m == null or mi.mesh == null or mi.mesh.get_aabb().size.y < 500.0 or m.get_shader_parameter("albedo_tex") == null:
		return false
	var c: Variant = m.get_shader_parameter("colour")
	var want := Color("a49a8a")
	var lin := want.srgb_to_linear()
	if not (c is Vector3):
		return false
	var v: Vector3 = c
	return v.distance_to(Vector3(want.r, want.g, want.b)) < 0.02 or v.distance_to(Vector3(lin.r, lin.g, lin.b)) < 0.02


# ---------------------------------------------------------------- the town

## a plot as an oriented box: middle, along its front, toward its street, half sizes; grown g times with its front kept on its line
static func plot(L: Dictionary, g: float, slide := 0.0) -> Dictionary:
	var n := Vector2(sin(float(L["ry"])), cos(float(L["ry"])))
	var t := Vector2(n.y, -n.x)
	return {"o": Vector2(L["x"], L["z"]) - n * float(L["d"]) * 0.5 * (g - 1.0) + t * slide, "t": t, "n": n, "a": float(L["w"]) * 0.5 * g, "b": float(L["d"]) * 0.5 * g}


## two oriented boxes closer than `gap`
static func touch(A: Dictionary, B: Dictionary, gap := 0.0) -> bool:
	var ao: Vector2 = A["o"]
	var d: Vector2 = (B["o"] as Vector2) - ao
	var r := float(A["a"]) + float(A["b"]) + float(B["a"]) + float(B["b"]) + gap
	if d.length_squared() > r * r:
		return false
	for ax: Vector2 in [A["t"], A["n"], B["t"], B["n"]]:
		var ra := float(A["a"]) * absf((A["t"] as Vector2).dot(ax)) + float(A["b"]) * absf((A["n"] as Vector2).dot(ax))
		var rb := float(B["a"]) * absf((B["t"] as Vector2).dot(ax)) + float(B["b"]) * absf((B["n"] as Vector2).dot(ax))
		if absf(d.dot(ax)) > ra + rb + gap:
			return false
	return true


static func lots(D: Dictionary) -> Array:
	var out := []
	for r: Array in D["lots"]:
		out.append({"id": r[0], "key": r[1], "x": float(r[2]), "z": float(r[3]), "ry": float(r[4]), "w": float(r[5]), "d": float(r[6]), "y": float(r[7]),
			"civic": int(r[8]) == 1, "ring": int(r[9]), "extra": false})
	for r: Array in D["extras"]:
		out.append({"id": r[0], "key": r[0], "x": float(r[1]), "z": float(r[2]), "ry": 0.0, "w": float(r[3]), "d": float(r[4]), "y": float(r[5]),
			"civic": true, "ring": -1, "extra": true})
	return out


## the streets and the line's bed as oriented boxes, one a stretch
static func streets(D: Dictionary) -> Array:
	var out := []
	for r: Array in (D["ways"] as Array) + [D["line"]]:
		for i in range(1, r.size() - 3, 2):
			var a := Vector2(r[i], r[i + 1])
			var b := Vector2(r[i + 2], r[i + 3])
			var l := a.distance_to(b)
			if l < 0.01:
				continue
			var t := (b - a) / l
			out.append({"o": (a + b) * 0.5, "t": t, "n": Vector2(-t.y, t.x), "a": l * 0.5, "b": float(r[0]) * 0.5})
	return out


## which houses stand at g times their page size, and where: the town's own buildings first, then ring by ring; a house that will
## not go on its plot tries half a step and a step either way along its street, and is left out if none is free (a public building
## then takes the nearest other frontage). `fits` (plot, house) -> bool: the ground will take a house there. {id: plot}
static func choose(D: Dictionary, g: float, fits := Callable()) -> Dictionary:
	var S := streets(D)
	var L := lots(D)
	var order := range(L.size())
	order.sort_custom(func(i: int, j: int) -> bool:
		var a: Dictionary = L[i]
		var b: Dictionary = L[j]
		if a["civic"] != b["civic"]:
			return bool(a["civic"])
		return i < j if a["ring"] == b["ring"] else int(a["ring"]) < int(b["ring"]))
	var kept := {}
	var boxes := []
	for i: int in order:
		var q: Dictionary = L[i]
		if q["extra"]:                       # the plaza's three: about their own middles, on the open plaza
			var e := plot(q, g)
			e["o"] = Vector2(q["x"], q["z"])
			kept[q["id"]] = e
			boxes.append(e)
			continue
		var tries := []
		for f: float in [0.0, 0.5, -0.5, 1.0, -1.0]:
			tries.append(plot(q, g, f * float(q["w"]) * (g - 1.0) * 0.5))
		if q["civic"]:                       # the town keeps its public buildings: on the nearest other frontage that takes one
			var by := L.filter(func(o: Dictionary) -> bool: return not (o["civic"] or o["extra"]))
			var c := Vector2(q["x"], q["z"])
			by.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
				return c.distance_squared_to(Vector2(a["x"], a["z"])) < c.distance_squared_to(Vector2(b["x"], b["z"])))
			for o: Dictionary in by:
				var e := plot(o, 1.0)
				e["o"] = (e["o"] as Vector2) + (e["n"] as Vector2) * (float(e["b"]) - float(q["d"]) * 0.5 * g)
				e["a"] = float(q["w"]) * 0.5 * g
				e["b"] = float(q["d"]) * 0.5 * g
				tries.append(e)
		for p: Dictionary in tries:
			if S.any(func(s: Dictionary) -> bool: return touch(p, s, -GAP)) or boxes.any(func(b: Dictionary) -> bool: return touch(p, b, GAP)):
				continue
			if fits.is_valid() and not fits.call(p, q):
				continue
			kept[q["id"]] = p
			boxes.append(p)
			break
	return kept


## every house and the plaza's three on their own plots, at the page's size (a host that stands the design at full scale)
static func all_plots() -> Array:
	var out := []
	for q: Dictionary in lots(data()):
		out.append({"id": q["id"], "key": q["key"], "y": q["y"], "plot": plot(q, 1.0), "w": q["w"], "d": q["d"], "extra": q["extra"]})
	return out


const CELL := 24.0

## the design's town: each house's faces and pieces grown g times about its own ground, the rest of them gone
static func town(design: Node3D, k: float, fits := Callable()) -> Dictionary:
	var rep := {"houses": 0, "kept": 0, "tris": 0, "tris_dropped": 0, "pieces": 0, "plots": []}
	var D := data()
	if D.is_empty() or k > 0.98:
		return rep
	var g := 1.0 / k
	var L := lots(D)
	var kept := choose(D, g, fits)
	rep["houses"] = L.size() - (D["extras"] as Array).size()
	rep["kept"] = kept.size() - (D["extras"] as Array).size()
	var hash := {}
	for i in L.size():
		var q: Dictionary = L[i]
		var p := plot(q, 1.0)
		q["o"] = p["o"]
		q["t"] = p["t"]
		q["n"] = p["n"]
		q["to"] = kept.get(q["id"])
		if q["to"] != null:
			(rep["plots"] as Array).append({"id": q["id"], "key": q["key"], "y": q["y"], "plot": q["to"], "w": q["w"], "d": q["d"], "extra": q["extra"]})
		var r := Vector2(float(q["w"]), float(q["d"])).length() * 0.5 + 3.0
		for cx in range(int(floorf((float(q["x"]) - r) / CELL)), int(floorf((float(q["x"]) + r) / CELL)) + 1):
			for cz in range(int(floorf((float(q["z"]) - r) / CELL)), int(floorf((float(q["z"]) + r) / CELL)) + 1):
				(hash.get_or_add(Vector2i(cx, cz), []) as Array).append(i)
	for b: Node in design.get_node("Buckets").get_children():
		var mi := b as MeshInstance3D
		if mi == null or mi.mesh == null or not is_town(mi):
			continue
		_grow_mesh(mi, L, hash, g, rep)
	for n: MultiMeshInstance3D in multis(design):
		var mm := n.multimesh
		var st := stride(mm)
		var B := mm.buffer
		var hit := 0
		for r in mm.instance_count:
			var T := get_xf(B, r * st)
			if T.origin.y > -900.0 + TOWN_TOP or T.basis.get_scale().length() > 40.0:
				continue
			var i := lot_at(T.origin, L, hash, 1.5)
			if i < 0:
				continue
			var q: Dictionary = L[i]
			if bool(q["extra"]) and is_ground_piece(T):
				continue
			T = hide_xf(T) if q["to"] == null else Transform3D(turn_of(q) * T.basis.scaled(Vector3.ONE * g), move(T.origin, q, g))
			put_xf(B, r * st, T)
			hit += 1
		if hit > 0:
			mm.buffer = B
			rep["pieces"] = int(rep["pieces"]) + hit
	return rep


## the ground under a plot (`ground` as sb_seat.gd's): its height before the middle of the front, its lowest and its highest
static func plot_ground(p: Dictionary, ground: Callable) -> Vector3:
	var lo := INF
	var hi := -INF
	var front := 0.0
	for a: float in [-1.0, 0.0, 1.0]:
		for b: float in [-1.0, 0.0, 1.0]:
			var q := (p["o"] as Vector2) + (p["t"] as Vector2) * a * float(p["a"]) + (p["n"] as Vector2) * b * float(p["b"])
			var h := float(ground.call(q.x + PAGE.x, q.y + PAGE.z))
			lo = minf(lo, h)
			hi = maxf(hi, h)
			if a == 0.0 and b == 1.0:
				front = h
	return Vector3(front, lo, hi)


## each standing house's floor on the ground before its door ("level"), and the lowest ground under it ("low"); on a slope its back
## stands in the hill, or on a footing (sb_refit.gd). A house `fits` let through deeper than `bury` is raised to that
static func level(plots: Array, ground: Callable, bury: float, lift := 0.12) -> void:
	for q: Dictionary in plots:
		var h := plot_ground(q["plot"], ground)
		q["level"] = maxf(h.x, h.z - bury) + lift
		q["front"] = h.x
		q["low"] = h.y
		q["high"] = h.z


## the plots by CELL, for house_at
static func plot_hash(plots: Array) -> Dictionary:
	var hash := {}
	for i in plots.size():
		var p: Dictionary = plots[i]["plot"]
		var o: Vector2 = p["o"]
		var r := Vector2(p["a"], p["b"]).length() + 5.0
		for cx in range(int(floorf((o.x - r) / CELL)), int(floorf((o.x + r) / CELL)) + 1):
			for cz in range(int(floorf((o.y - r) / CELL)), int(floorf((o.y + r) / CELL)) + 1):
				(hash.get_or_add(Vector2i(cx, cz), []) as Array).append(i)
	return hash


## the house (an index of plots) a point of the grown town belongs to: the nearest within a yard's reach, or -1
static func house_at(p: Vector3, plots: Array, hash: Dictionary, reach := 4.5) -> int:
	var u := Vector2(p.x - PAGE.x, p.z - PAGE.z)
	var best := reach
	var at := -1
	for i: int in hash.get(Vector2i(int(floorf(u.x / CELL)), int(floorf(u.y / CELL))), []):
		var q: Dictionary = plots[i]["plot"]
		var d := u - (q["o"] as Vector2)
		var e := maxf(absf(d.dot(q["t"])) - float(q["a"]), absf(d.dot(q["n"])) - float(q["b"]))
		if e < best:
			best = e
			at = i
	return at


## the plaza's own paving and steps (wide, flat): not a building's
static func is_ground_piece(T: Transform3D) -> bool:
	var s := T.basis.get_scale()
	return maxf(s.x, s.z) > 30.0


## a bucket the town's houses are drawn in (its label says so: strongbow:town big ...)
static func is_town(mi: MeshInstance3D) -> bool:
	return str((mi.get_meta("krator", {}) as Dictionary).get("label", "")).contains("town big")


## the plot a point stands on: the nearest within `reach` of its box, or -1
static func lot_at(p: Vector3, L: Array, hash: Dictionary, reach := 3.0) -> int:
	var u := p.x - PAGE.x
	var v := p.z - PAGE.z
	var best := reach
	var at := -1
	for i: int in hash.get(Vector2i(int(floorf(u / CELL)), int(floorf(v / CELL))), []):
		var q: Dictionary = L[i]
		var d := Vector2(u, v) - (q["o"] as Vector2)
		var e := maxf(absf(d.dot(q["t"])) - float(q["w"]) * 0.5, absf(d.dot(q["n"])) - float(q["d"]) * 0.5)
		if e < best:
			best = e
			at = i
	return at


## how a house is turned from its own plot to the one it stands on (none, but for a public building moved to another frontage)
static func turn_of(q: Dictionary) -> Basis:
	var a: Vector2 = q["n"]
	var b: Vector2 = (q["to"] as Dictionary)["n"]
	return Basis(Vector3.UP, atan2(b.x, b.y) - atan2(a.x, a.y))


static func move(p: Vector3, q: Dictionary, g: float) -> Vector3:
	var to: Dictionary = q["to"]
	var c := (Vector2(p.x - PAGE.x, p.z - PAGE.z) - (q["o"] as Vector2)) * g
	var d := (to["o"] as Vector2) + (to["t"] as Vector2) * c.dot(q["t"]) + (to["n"] as Vector2) * c.dot(q["n"])
	var y0 := PAGE.y + float(q["y"])
	return Vector3(d.x + PAGE.x, y0 + (p.y - y0) * g, d.y + PAGE.z)


static func _grow_mesh(mi: MeshInstance3D, L: Array, hash: Dictionary, g: float, rep: Dictionary) -> void:
	var out := ArrayMesh.new()
	for s in mi.mesh.get_surface_count():
		var arr := mi.mesh.surface_get_arrays(s)
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var I := index_of(arr)
		var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var TG: PackedFloat32Array = arr[Mesh.ARRAY_TANGENT] if arr[Mesh.ARRAY_TANGENT] != null else PackedFloat32Array()
		var who := PackedInt32Array()
		who.resize(V.size())
		for i in V.size():
			who[i] = lot_at(V[i], L, hash) if V[i].y < -900.0 + TOWN_TOP else -1
		var keep := PackedInt32Array()
		for t in range(0, I.size(), 3):
			var a := who[I[t]]
			# a face of a house left out, or one strung between two plots (a line hung across), goes
			if a != who[I[t + 1]] or a != who[I[t + 2]] or (a >= 0 and (L[a] as Dictionary)["to"] == null):
				rep["tris_dropped"] = int(rep["tris_dropped"]) + 1
				continue
			keep.append(I[t])
			keep.append(I[t + 1])
			keep.append(I[t + 2])
		for i in V.size():
			if who[i] >= 0 and (L[who[i]] as Dictionary)["to"] != null:
				var q: Dictionary = L[who[i]]
				V[i] = move(V[i], q, g)
				if not (q["n"] as Vector2).is_equal_approx((q["to"] as Dictionary)["n"]):
					var R := turn_of(q)
					N[i] = R * N[i]
					if not TG.is_empty():
						var x := R * Vector3(TG[i * 4], TG[i * 4 + 1], TG[i * 4 + 2])
						TG[i * 4] = x.x
						TG[i * 4 + 1] = x.y
						TG[i * 4 + 2] = x.z
		rep["tris"] = int(rep["tris"]) + keep.size() / 3
		if keep.is_empty():
			continue
		arr[Mesh.ARRAY_VERTEX] = V
		arr[Mesh.ARRAY_NORMAL] = N
		if not TG.is_empty():
			arr[Mesh.ARRAY_TANGENT] = TG
		arr[Mesh.ARRAY_INDEX] = keep
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mi.mesh = KratorCook.cook_mesh(out)


static func index_of(arr: Array) -> PackedInt32Array:
	if arr[Mesh.ARRAY_INDEX] != null and not (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
		return arr[Mesh.ARRAY_INDEX]
	return PackedInt32Array(range((arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()))


# ---------------------------------------------------------------- the lobby

## the bazaar's stalls (a cloth 3.2 m up on a counter: 8ax0-sb-reclaim.js) at full size; those standing in `clear` (page
## x, z) taken out
static func stalls(design: Node3D, k: float, clear := Rect2()) -> Dictionary:
	var rep := {"grown": 0, "cleared": 0}
	var g := 1.0 / k
	for n: MultiMeshInstance3D in multis(design):
		var mm := n.multimesh
		if not unit_box(mm):
			continue
		var st := stride(mm)
		var B := mm.buffer
		var hit := false
		for r in mm.instance_count:
			var T := get_xf(B, r * st)
			var p := T.origin - PAGE
			var rr := Vector2(p.x, p.z).distance_to(LOBBY)
			var s := T.basis.get_scale()
			var cloth := absf(p.y - 3.2) < 0.02 and absf(s.x - 5.0) < 0.05 and absf(s.z - 4.0) < 0.05
			var counter := absf(p.y - 0.6) < 0.02 and absf(s.x - 2.4) < 0.05 and absf(s.z - 1.6) < 0.05
			if rr < 32.0 or rr > 59.0 or not (cloth or counter):
				continue
			hit = true
			if clear.has_area() and clear.has_point(Vector2(p.x, p.z)):
				T = hide_xf(T)
				rep["cleared"] = int(rep["cleared"]) + 1
			else:
				T = Transform3D(T.basis.scaled(Vector3.ONE * g), Vector3(T.origin.x, PAGE.y + 0.25 + (p.y - 0.25) * g, T.origin.z))
				rep["grown"] = int(rep["grown"]) + 1
			put_xf(B, r * st, T)
		if hit:
			mm.buffer = B
	return rep


# ---------------------------------------------------------------- doorways

## cut boxes (AABBs, design metres) out of the shell's faces: what of a face lies in a box goes, the rest stays as it was; an
## instance whose middle or whole sheet covers a box (the scrap glass hung over the lobby's door) goes. Returns faces cut.
## `rounds` are cut out of the faces alike: [middle x, z, radius, y0, y1], an upright drum of 64 sides, or [its corners (x, z), y0, y1],
## an upright prism of any convex plan
static func carve(design: Node3D, boxes: Array, rounds: Array = []) -> Dictionary:
	var rep := {"cut": 0, "sheets": 0}
	var all := []                          # [its box, its planes]
	for q: AABB in boxes:
		var qa := q.abs()
		all.append([qa, _sides(qa)])
	for r: Array in rounds:
		if r[0] is PackedVector2Array:
			all.append(_prism(r[0], float(r[1]), float(r[2])))
			continue
		var ry0 := minf(float(r[3]), float(r[4]))
		var ry1 := maxf(float(r[3]), float(r[4]))
		var q := AABB(Vector3(r[0] - r[2], ry0, r[1] - r[2]), Vector3(r[2] * 2.0, ry1 - ry0, r[2] * 2.0))
		var pl := [Plane(Vector3.DOWN, -ry0), Plane(Vector3.UP, ry1)]
		for i in 64:
			var n := Vector3(cos(TAU * i / 64.0), 0.0, sin(TAU * i / 64.0))
			pl.append(Plane(n, n.dot(Vector3(r[0], 0.0, r[1])) + float(r[2]) * cos(PI / 64.0)))
		all.append([q, pl])
	for b: Node in design.get_node("Buckets").get_children():
		var mi := b as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var A := mi.mesh.get_aabb()
		if not all.any(func(q: Array) -> bool: return A.intersects(q[0])):
			continue
		_carve_mesh(mi, all, rep)
	for n: MultiMeshInstance3D in multis(design):
		var mm := n.multimesh
		if mm.mesh == null or mm.mesh.get_aabb().size[mm.mesh.get_aabb().size.min_axis_index()] > 0.001:
			continue
		var st := stride(mm)
		var B := mm.buffer
		var hit := false
		for r in mm.instance_count:
			var T := get_xf(B, r * st)
			var A := T * mm.mesh.get_aabb()
			for q: AABB in boxes:
				if A.size.length() < 60.0 and A.grow(0.3).intersects(q):
					put_xf(B, r * st, hide_xf(T))
					rep["sheets"] = int(rep["sheets"]) + 1
					hit = true
					break
		if hit:
			mm.buffer = B
	return rep


static func _prism(P: PackedVector2Array, y0: float, y1: float) -> Array:
	var ya := minf(y0, y1)
	var yb := maxf(y0, y1)
	var q := AABB(Vector3(P[0].x, ya, P[0].y), Vector3(0.0, yb - ya, 0.0))
	var mid := Vector2.ZERO
	for p: Vector2 in P:
		q = q.expand(Vector3(p.x, ya, p.y))
		mid += p / float(P.size())
	var pl := [Plane(Vector3.DOWN, -ya), Plane(Vector3.UP, yb)]
	for i in P.size():
		var n := (P[(i + 1) % P.size()] - P[i]).orthogonal().normalized()
		if n.dot(mid - P[i]) > 0.0:
			n = -n
		pl.append(Plane(Vector3(n.x, 0.0, n.y), n.dot(P[i])))
	return [q, pl]


static func _sides(q: AABB) -> Array:
	return [Plane(Vector3.LEFT, -q.position.x), Plane(Vector3.RIGHT, q.end.x), Plane(Vector3.DOWN, -q.position.y), Plane(Vector3.UP, q.end.y),
		Plane(Vector3.FORWARD, -q.position.z), Plane(Vector3.BACK, q.end.z)]


static func _carve_mesh(mi: MeshInstance3D, all: Array, rep: Dictionary) -> void:
	var out := ArrayMesh.new()
	var cut := 0
	for s in mi.mesh.get_surface_count():
		var arr := mi.mesh.surface_get_arrays(s)
		cut += cut_arrays(arr, all)
		if (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
			continue
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	if cut > 0:
		mi.mesh = KratorCook.cook_mesh(out)
		rep["cut"] = int(rep["cut"]) + cut


## a surface's arrays (changed in place) less what of its faces lies in any of `all` ([box, planes], as _sides gives): how many it cut
static func cut_arrays(arr: Array, all: Array) -> int:
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var I := index_of(arr)
	var cut := 0
	var keep := PackedInt32Array()
	var add := []                      # [i0, i1, i2, weights]: a new vertex on a face
	var base := V.size()
	for t in range(0, I.size(), 3):
		var tri := [I[t], I[t + 1], I[t + 2]]
		var A := AABB(V[I[t]], Vector3.ZERO).expand(V[I[t + 1]]).expand(V[I[t + 2]]).grow(0.0005)
		var polys := [[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)]]
		var touched := false
		for q: Array in all:
			if not A.intersects(q[0]):
				continue
			var next := []
			for p: Array in polys:
				var o := _outside(p, V[tri[0]], V[tri[1]], V[tri[2]], q[1])
				if o[1]:
					touched = true
					next.append_array(o[0])
				else:
					next.append(p)
			polys = next
		if not touched:
			keep.append_array(PackedInt32Array(tri))
			continue
		cut += 1
		for p: Array in polys:
			for j in range(1, p.size() - 1):
				for w: Vector3 in [p[0], p[j], p[j + 1]]:
					keep.append(base + add.size())
					add.append([tri[0], tri[1], tri[2], w])
	if not add.is_empty():
		_append(arr, add)
	arr[Mesh.ARRAY_INDEX] = keep
	return cut


## a face's piece p (corners as weights of the face's own) less what lies within the planes: [the pieces left, whether they took any of it]
static func _outside(p: Array, a: Vector3, b: Vector3, c: Vector3, planes: Array) -> Array:
	var left := []
	var inside := p
	for q: Plane in planes:
		var da := q.distance_to(a)
		var db := q.distance_to(b)
		var dc := q.distance_to(c)
		var o := []
		var n := []
		for i in inside.size():
			var w0: Vector3 = inside[i]
			var w1: Vector3 = inside[(i + 1) % inside.size()]
			var d0 := da * w0.x + db * w0.y + dc * w0.z
			var d1 := da * w1.x + db * w1.y + dc * w1.z
			if d0 > 0.0:
				o.append(w0)
			else:
				n.append(w0)
			if (d0 > 0.0) != (d1 > 0.0):
				var m := w0.lerp(w1, d0 / (d0 - d1))
				o.append(m)
				n.append(m)
		if o.size() >= 3:
			left.append(o)
		inside = n
		if inside.size() < 3:
			return [left, false]
	return [left, true]


static func _append(arr: Array, add: Array) -> void:
	for ch: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:
		if arr[ch] == null:
			continue
		var src: Variant = arr[ch]
		for r: Array in add:
			var w: Vector3 = r[3]
			var v: Variant = src[r[0]] * w.x + src[r[1]] * w.y + src[r[2]] * w.z
			src.append((v as Vector3).normalized() if ch == Mesh.ARRAY_NORMAL else v)
		arr[ch] = src
	if arr[Mesh.ARRAY_TANGENT] != null:
		var T: PackedFloat32Array = arr[Mesh.ARRAY_TANGENT]
		for r: Array in add:
			for j in 4:
				T.append(T[int(r[0]) * 4 + j])
		arr[Mesh.ARRAY_TANGENT] = T
	for ch in range(Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_INDEX):
		arr[ch] = null
