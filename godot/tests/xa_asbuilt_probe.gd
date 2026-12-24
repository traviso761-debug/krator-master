extends SceneTree
## THE AS-BUILT CHECK IN GODOT (tools/asbuilt's kinds, on the drawn packs): tools/asbuilt reads an HTML page through an
## adapter, and the HTML twins are retired (owner, 2026-12-15), so the Godot-only interiors (the hollow packs drawn round
## xanadu-rooms.json's rooms: godot/xanadu/xa_rooms.gd) had no as-built read. This reads a pack's prototypes AS DRAWN (every
## mesh face, double-sided, in a physics space: a face hit from behind still stops a ray, as probe.js) against their room
## records and the furnisher's plan, and reports, by tools/asbuilt/README.md's codes:
##   H  height: the drawn floor under a room (5 points, 0.35 m) and its ceiling over it (0.5 m; open kinds have none)
##   D  door: the room's wall open at the door (0.6 m in, through, 0.6 m on; 1.2 m for a way out), coming out in the room its
##      record names (a way out: in no room)
##   R  reach: a room no walk from a way out reaches through the doors that opened
##   U  unclaimed: at each storey's floor + 1.5 m on a 1 m grid over the interior box, a point no room claims with structure
##      over it, walls all four ways within 80 m, 2 m clear on each axis and 2 m between the structure over it and the floor
##      under it; 4-connected parts of 4 m2 and more. Storeys: the rooms' floors, and 4.5 m steps over the top one up to the
##      drawn roof (space no storey is recorded at)
##   P  piece: every piece XaFurnish.plan_lot places, inside its room and over a drawn floor (within 0.7 m of the room's)
##   F  unfurnished: an indoor room of 6 m2 and more holding no piece
## Writes <out>/FINDINGS.md and <out>/findings.json. Units: --units=a,b (key#v), else the Theodiga province's new interiors
## (db682d69e: Misṭ-Gārḍan's works and grange, the scrap drum houses). --packs=<prefix>=<path>;... adds or replaces a key
## prefix's pack (an absolute path: a subset pack exported with kit_pack.py --only); the longest matching prefix wins.
##   & godot_console --headless --path godot --script res://tests/xa_asbuilt_probe.gd -- --out=../settlements/theodiga/asbuilt

const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")

const PACKS := {"qb_vt_": "res://data/kits/viridian.glb", "xa_scrap_": "res://data/kits/xanadu-scrap.glb"}
const DEFAULT_UNITS := ["qb_vt_wither#0", "qb_vt_roll_fire#0", "qb_vt_pack#0", "qb_vt_drying#0", "qb_vt_still#0", "qb_vt_curing#0",
	"qb_vt_spring#0", "qb_vt_grange#0", "qb_vt_shelter#0", "qb_vt_hermitage#0",
	"xa_scrap_mod_poor#0", "xa_scrap_mod_poor#1", "xa_scrap_mod_poor#2", "xa_scrap_mod_poor#3", "xa_scrap_mod_poor#4", "xa_scrap_mod_poor#5"]
const OPEN := ["court", "garden", "yard", "terrace", "roof", "pool", "precinct", "orchard", "cloister", "porch", "veranda", "loggia_open"]
const SPACING := 400.0       # (m between the units in the probe's space)

var space: PhysicsDirectSpaceState3D
var findings: Array = []
var counts := {"H": 0, "D": 0, "R": 0, "U": 0, "P": 0, "F": 0}
var per_unit := {}
var unit_kit := {}


func _initialize() -> void:
	_run.call_deferred()


func _arg(name: String, d: String) -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--" + name + "="):
			return a.substr(name.length() + 3)
	return d


func _run() -> void:
	var out := _arg("out", "")
	var units: Array = DEFAULT_UNITS if _arg("units", "") == "" else Array(_arg("units", "").split(","))
	var origin := {}
	var placed := 0
	var packs := PACKS.duplicate()
	for pp: String in _arg("packs", "").split(";", false):
		packs[pp.get_slice("=", 0)] = pp.substr(pp.find("=") + 1)
	# Group units by pack so each GLB loads once and is freed immediately after face extraction (safe for xanadu.glb 995 MB)
	var by_pack := {}
	var ui_of := {}
	for ui in range(units.size()):
		var u: String = units[ui]
		var key := u.get_slice("#", 0)
		var pack := ""
		var best := -1
		for pre: String in packs.keys():
			if key.begins_with(pre) and pre.length() > best:
				pack = packs[pre]
				best = pre.length()
		if pack == "" or not FileAccess.file_exists(pack):
			print("SKIP  %s: no pack (%s)" % [u, pack])
			continue
		if not by_pack.has(pack):
			by_pack[pack] = []
		(by_pack[pack] as Array).append(u)
		ui_of[u] = ui
		unit_kit[u] = pack.get_file().get_basename()
	for pack: String in by_pack.keys():
		var gd := GLTFDocument.new()
		var gs := GLTFState.new()
		if gd.append_from_file(ProjectSettings.globalize_path(pack), gs) != OK:
			print("SKIP  %s: the pack would not load" % pack)
			continue
		var doc_scene: Node = gd.generate_scene(gs)
		for u_v: Variant in (by_pack[pack] as Array):
			var u: String = str(u_v)
			var key := u.get_slice("#", 0)
			var node := doc_scene.find_child(key + "__v" + u.get_slice("#", 1), true, false) as Node3D
			if node == null:
				print("SKIP  %s: no node in %s" % [u, pack])
				continue
			var faces := PackedVector3Array()
			for ch in node.get_children():
				_faces_of(ch, Transform3D.IDENTITY, faces)      # (the prototype's own pose left out: its rooms are in its frame)
			# Married procedural grand chapels: merge xa_temple_grand_hall#v at y = floor_y - 0.3 into the same probe space
			if key == "xa_temple_grand":
				var it_g := XaRooms.item(key, int(u.get_slice("#", 1)))
				var rms_g: Array = it_g.get("rooms", [])
				if not rms_g.is_empty():
					var fy_g := float((rms_g[0] as Dictionary).get("y", 0.0))
					var hnode := doc_scene.find_child("xa_temple_grand_hall__v" + u.get_slice("#", 1), true, false) as Node3D
					if hnode != null:
						var hxf := Transform3D(Basis.IDENTITY, Vector3(0.0, fy_g - 0.3, 0.0))
						for hch in hnode.get_children():
							_faces_of(hch, hxf, faces)
			var o := Vector3(SPACING * float(ui_of[u]), 0.0, 0.0)
			var body := StaticBody3D.new()
			var cs := CollisionShape3D.new()
			var sh := ConcavePolygonShape3D.new()
			sh.backface_collision = true
			sh.set_faces(faces)
			cs.shape = sh
			body.add_child(cs)
			body.position = o
			root.add_child(body)
			origin[u] = o
			placed += 1
			print("unit %s: %d faces" % [u, faces.size() / 3])
		doc_scene.free()
	await physics_frame
	await physics_frame
	space = root.get_world_3d().direct_space_state
	for u: String in origin.keys():
		_probe(u, origin[u])
	_report(out)
	quit(0)


func _faces_of(n: Node, xf: Transform3D, out: PackedVector3Array) -> void:
	var t := xf
	if n is Node3D:
		t = xf * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var f := (n as MeshInstance3D).mesh.get_faces()
		for i in range(f.size()):
			out.append(t * f[i])
	for c in n.get_children():
		_faces_of(c, t, out)


func _ray(a: Vector3, b: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b)
	q.hit_back_faces = true
	q.hit_from_inside = true
	return space.intersect_ray(q)


## inside a closed solid (a block drawn whole: the steaming room, the Bitter Room): an odd count of faces crossed straight up
## and straight down (both: one open sheet, a cloth or a plane, flips one count only)
func _in_solid(p: Vector3) -> bool:
	return _crossings(p, 1.0) % 2 == 1 and _crossings(p, -1.0) % 2 == 1


func _crossings(p: Vector3, s: float) -> int:
	var n := 0
	var a := p
	for i in 64:
		var h := _ray(a, p + Vector3(0, 120.0 * s, 0))
		if h.is_empty():
			break
		n += 1
		a = (h["position"] as Vector3) + Vector3(0, 0.002 * s, 0)
	return n


func _add(u: String, code: String, room: String, what: String, p: Vector3) -> void:
	counts[code] += 1
	(per_unit[u] as Dictionary)[code] = int((per_unit[u] as Dictionary).get(code, 0)) + 1
	findings.append({"unit": u, "code": code, "room": room, "what": what, "at": [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)]})


func _rects(R: Dictionary) -> Array:
	if R.has("rects"):
		return R["rects"]
	return [R["box"]]


func _in_room(R: Dictionary, x: float, z: float, pad := 0.0) -> bool:
	for r_v: Variant in _rects(R):
		var r: Array = r_v
		if x >= float(r[0]) - pad and x <= float(r[2]) + pad and z >= float(r[1]) - pad and z <= float(r[3]) + pad:
			return true
	return false


func _open_kind(R: Dictionary) -> bool:
	var k := str(R.get("kind", ""))
	for o: String in OPEN:
		if o in k:
			return true
	return false


func _probe(u: String, o: Vector3) -> void:
	per_unit[u] = {}
	var key := u.get_slice("#", 0)
	var v := int(u.get_slice("#", 1))
	var it := XaRooms.item(key, v)
	var rooms: Array = it.get("rooms", [])
	var byid := {}
	for R_v: Variant in rooms:
		byid[str((R_v as Dictionary)["id"])] = R_v
	(per_unit[u] as Dictionary)["rooms"] = rooms.size()
	# H: the floor and ceiling
	for R_v: Variant in rooms:
		var R: Dictionary = R_v
		var y := float(R["y"])
		var h := float(R["h"])
		var bad_f := 0
		var bad_c := 0
		var pts: Array[Vector2] = []
		for r_v: Variant in _rects(R):
			var r: Array = r_v
			var c := Vector2((float(r[0]) + float(r[2])) * 0.5, (float(r[1]) + float(r[3])) * 0.5)
			pts.append(c)
			if r == _rects(R)[0]:
				for s: Vector2 in [Vector2(-0.25, -0.25), Vector2(0.25, -0.25), Vector2(-0.25, 0.25), Vector2(0.25, 0.25)]:
					pts.append(c + Vector2((float(r[2]) - float(r[0])) * s.x, (float(r[3]) - float(r[1])) * s.y))
		var fl := []
		var ce := []
		for p: Vector2 in pts:
			var a := o + Vector3(p.x, y + 1.0, p.y)
			var hd := _ray(a, a + Vector3(0, -3.0, 0))
			var fy: float = (hd["position"] as Vector3).y if not hd.is_empty() else NAN
			fl.append(snappedf(fy, 0.01))
			if is_nan(fy) or absf(fy - y) > 0.35:
				bad_f += 1
			if not _open_kind(R):
				var hu := _ray(a, a + Vector3(0, 80.0, 0))
				var cy: float = (hu["position"] as Vector3).y if not hu.is_empty() else INF
				ce.append(snappedf(cy, 0.01))
				if absf(cy - (y + h)) > 0.5:
					bad_c += 1
		if bad_f > 0:
			_add(u, "H", str(R["id"]), "floor: record %.2f, drawn %s" % [y, str(fl)], Vector3(pts[0].x, y, pts[0].y))
		if bad_c > 0:
			_add(u, "H", str(R["id"]), "ceiling: record %.2f, drawn %s" % [y + h, str(ce)], Vector3(pts[0].x, y + h, pts[0].y))
	# D: the doors
	var passed := {}
	for R_v: Variant in rooms:
		var R: Dictionary = R_v
		for d_v: Variant in (R.get("doors", []) as Array):
			var d: Dictionary = d_v
			var at := Vector2(float(d["at"][0]), float(d["at"][1]))
			var n := Vector2(float(d["n"][0]), float(d["n"][1]))
			var to := str(d.get("to", ""))
			var y := float(R["y"]) + 1.0
			var a := o + Vector3(at.x + n.x * 0.6, y, at.y + n.y * 0.6)
			var on := 1.2 if to == "street" else 0.6
			var b := o + Vector3(at.x - n.x * on, y, at.y - n.y * on)
			var hit := _ray(a, b)
			var ok := hit.is_empty()
			if not ok:
				_add(u, "D", str(R["id"]), "door %s to %s: drawn structure in the way at %.2f m" % [str(d.get("id", "")), to,
					(hit["position"] as Vector3).distance_to(a)], (hit["position"] as Vector3) - o)
			var q := at - n * 0.8
			var lands := ""
			for S_v: Variant in rooms:
				var S: Dictionary = S_v
				if S != R and absf(float(S["y"]) - float(R["y"])) < 1.5 and _in_room(S, q.x, q.y):
					lands = str(S["id"])
			if to == "street" and lands != "":
				_add(u, "D", str(R["id"]), "way out comes out in %s" % lands, Vector3(q.x, y, q.y))
				ok = false
			elif to != "street" and lands != to:
				_add(u, "D", str(R["id"]), "door to %s comes out in %s" % [to, lands if lands != "" else "no room"], Vector3(q.x, y, q.y))
				ok = false
			if ok:
				passed[str(R["id"]) + ">" + to] = true
	# R: reach through the doors that opened (both ways)
	var adj := {}
	var start: Array = []
	for k: String in passed.keys():
		var a := k.get_slice(">", 0)
		var b := k.get_slice(">", 1)
		if b == "street":
			start.append(a)
			continue
		if not adj.has(a):
			adj[a] = []
		if not adj.has(b):
			adj[b] = []
		(adj[a] as Array).append(b)
		(adj[b] as Array).append(a)
	# rooms on other levels: the record's flights (walk.strips, kit_rooms.py: {a: [x, z, y], b: [x, z, y], w}) link the room
	# each end lands in (0.6 m of slack: a flight's foot stands at the wall); an entry flight, one end in no room, is a door's
	for st_v: Variant in (it.get("walk", {}) as Dictionary).get("strips", []):
		var st: Dictionary = st_v
		var ends: Array = []
		for e_k: String in ["a", "b"]:
			var e: Array = st[e_k]
			var hit := ""
			for R_v: Variant in rooms:
				var R: Dictionary = R_v
				if absf(float(e[2]) - float(R["y"])) < 0.5 and _in_room(R, float(e[0]), float(e[1]), 0.6):
					hit = str(R["id"])
					break
			ends.append(hit)
		if ends[0] != "" and ends[1] != "" and ends[0] != ends[1]:
			for i in 2:
				if not adj.has(ends[i]):
					adj[ends[i]] = []
				(adj[ends[i]] as Array).append(ends[1 - i])
	# a ladder (IX.walk's rungs: floors 0.4 m apart up its line, at no room's floor; kit_rooms keeps their pts and y only): chained
	# by rises under 0.6 m within 1.5 m, its lowest rung links the room it starts in to the room its highest reaches
	var rungs: Array = []
	for f_v: Variant in (it.get("walk", {}) as Dictionary).get("floors", []):
		var f: Dictionary = f_v
		var fy := float(f.get("y", 0.0))
		if rooms.any(func(R: Variant) -> bool: return absf(float((R as Dictionary)["y"]) - fy) < 0.05):
			continue
		var c := Vector2.ZERO
		var P: Array = f.get("pts", [])
		for q: Variant in P:
			c += Vector2(float((q as Array)[0]), float((q as Array)[1]))
		rungs.append(Vector3(c.x / maxf(1.0, P.size()), fy, c.y / maxf(1.0, P.size())))
	rungs.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.y < b.y)
	var used := {}
	for i in rungs.size():
		if used.has(i):
			continue
		var chain: Array = [rungs[i]]
		used[i] = true
		for j in range(i + 1, rungs.size()):
			var last: Vector3 = chain[-1]
			var r: Vector3 = rungs[j]
			if not used.has(j) and r.y - last.y < 0.6 and Vector2(r.x - last.x, r.z - last.z).length() < 1.5:
				chain.append(r)
				used[j] = true
		if chain.size() < 2:
			continue
		var lo: Vector3 = chain[0]
		var hi: Vector3 = chain[-1]
		var below := ""
		var above := ""
		for R_v: Variant in rooms:
			var R: Dictionary = R_v
			var ry := float(R["y"])
			if below == "" and ry < lo.y and lo.y - ry < 0.6 and _in_room(R, lo.x, lo.z, 0.8):
				below = str(R["id"])
			if above == "" and ry >= hi.y - 0.05 and ry - hi.y < 0.6 and _in_room(R, hi.x, hi.z, 0.8):
				above = str(R["id"])
		if below != "" and above != "" and below != above:
			for pr: Array in [[below, above], [above, below]]:
				if not adj.has(pr[0]):
					adj[pr[0]] = []
				(adj[pr[0]] as Array).append(pr[1])
	var seen := {}
	while not start.is_empty():
		var c: String = start.pop_back()
		if seen.has(c):
			continue
		seen[c] = true
		start.append_array(adj.get(c, []))
	for R_v: Variant in rooms:
		var R: Dictionary = R_v
		if not seen.has(str(R["id"])) and not _open_kind(R):
			var b: Array = _rects(R)[0]
			_add(u, "R", str(R["id"]), "no walk from a way out reaches it", Vector3(float(b[0]), float(R["y"]), float(b[1])))
	# U: unclaimed enclosed volume
	var kid_u := str(unit_kit.get(u, "viridian" if key.begins_with("qb_vt_") else "xanadu-scrap"))
	var lt := XaFurnish.kit_lighting(kid_u, key, v)
	var ib: Array = lt.get("interiorBox", [])
	var bounds: Array = lt.get("bounds", [])
	var ext := Rect2()
	var first := true
	for R_v: Variant in rooms:
		for r_v: Variant in _rects(R_v as Dictionary):
			var r: Array = r_v
			var rr := Rect2(float(r[0]), float(r[1]), float(r[2]) - float(r[0]), float(r[3]) - float(r[1]))
			ext = rr if first else ext.merge(rr)
			first = false
	if ib.size() >= 6:
		ext = ext.merge(Rect2(float(ib[0]), float(ib[2]), float(ib[3]) - float(ib[0]), float(ib[5]) - float(ib[2])))
	var levels: Array = []
	var top := 0.0
	for R_v: Variant in rooms:
		var y := float((R_v as Dictionary)["y"])
		top = maxf(top, y + float((R_v as Dictionary)["h"]))
		if not levels.any(func(q: float) -> bool: return absf(q - y) < 0.5):
			levels.append(y)
	var roof := float(bounds[4]) if bounds.size() >= 6 else top
	var ys := top
	while ys + 2.0 < roof:
		levels.append(ys)
		ys += 4.5
	for ly: float in levels:
		var py := ly + 1.5
		var hitc := {}
		for gz in range(int(floor(ext.position.y)), int(ceil(ext.end.y)) + 1):
			for gx in range(int(floor(ext.position.x)), int(ceil(ext.end.x)) + 1):
				var x := gx + 0.5
				var z := gz + 0.5
				var claimed := false
				for R_v: Variant in rooms:
					var R: Dictionary = R_v
					if py >= float(R["y"]) - 0.3 and py <= float(R["y"]) + float(R["h"]) + 0.3 and _in_room(R, x, z, 0.3):
						claimed = true
						break
				if claimed:
					continue
				var p := o + Vector3(x, py, z)
				var up := _ray(p, p + Vector3(0, 80, 0))
				if up.is_empty() or _in_solid(p):
					continue
				var dn := _ray(p, p + Vector3(0, -80, 0))
				var dup := (up["position"] as Vector3).y - py
				var ddn := py - ((dn["position"] as Vector3).y if not dn.is_empty() else ly)
				if dup + ddn < 2.0:
					continue
				var dd := []
				for dv: Vector3 in [Vector3(80, 0, 0), Vector3(-80, 0, 0), Vector3(0, 0, 80), Vector3(0, 0, -80)]:
					var hh := _ray(p, p + dv)
					dd.append(INF if hh.is_empty() else (hh["position"] as Vector3).distance_to(p))
				if dd.any(func(q: float) -> bool: return is_inf(q)):
					continue
				if float(dd[0]) + float(dd[1]) < 2.0 or float(dd[2]) + float(dd[3]) < 2.0:
					continue
				hitc[Vector2i(gx, gz)] = true
		var done := {}
		for c: Vector2i in hitc.keys():
			if done.has(c):
				continue
			var part: Array[Vector2i] = [c]
			done[c] = true
			var qi := 0
			while qi < part.size():
				var e := part[qi]
				qi += 1
				for nb: Vector2i in [e + Vector2i(1, 0), e + Vector2i(-1, 0), e + Vector2i(0, 1), e + Vector2i(0, -1)]:
					if hitc.has(nb) and not done.has(nb):
						done[nb] = true
						part.append(nb)
			if part.size() >= 4:
				var bx := Rect2i(part[0], Vector2i.ZERO)
				for e: Vector2i in part:
					bx = bx.expand(e)
				_add(u, "U", "", "%d m2 no room claims at y %.2f, x %d..%d z %d..%d" % [part.size(), ly, bx.position.x, bx.end.x + 1,
					bx.position.y, bx.end.y + 1], Vector3(bx.get_center().x, ly, bx.get_center().y))
	# P and F: the furnisher's pieces
	var kid_p := str(unit_kit.get(u, "viridian" if key.begins_with("qb_vt_") else "xanadu"))
	var fp: Dictionary = XaFurnish.plan_lot({"id": "asb." + u, "kit": kid_p, "key": key,
		"v": v, "x": 0.0, "y": 0.0, "z": 0.0, "ry": 0.0})
	var n_in := {}
	for r_v: Variant in (fp["records"] as Array):
		var r: Dictionary = r_v
		var rid := str(r.get("rid", ""))
		n_in[rid] = int(n_in.get(rid, 0)) + 1
		var R: Dictionary = byid.get(rid, {})
		var x := float(r["x"])
		var z := float(r["z"])
		if R.is_empty() or not _in_room(R, x, z, 0.05):
			_add(u, "P", rid, "%s outside its room" % str(r["key"]), Vector3(x, float(r["y"]), z))
			continue
		var a := o + Vector3(x, float(r["y"]) + 0.5, z)
		var hd := _ray(a, a + Vector3(0, -2.0, 0))
		if hd.is_empty() or (hd["position"] as Vector3).y < float(R["y"]) - 0.35 or (hd["position"] as Vector3).y > float(r["y"]) + 0.7:
			_add(u, "P", rid, "%s over no drawn floor" % str(r["key"]), Vector3(x, float(r["y"]), z))
	(per_unit[u] as Dictionary)["pieces"] = (fp["records"] as Array).size()
	for R_v: Variant in rooms:
		var R: Dictionary = R_v
		var area := 0.0
		for r_v: Variant in _rects(R):
			var r: Array = r_v
			area += (float(r[2]) - float(r[0])) * (float(r[3]) - float(r[1]))
		if not _open_kind(R) and area >= 6.0 and int(n_in.get(str(R["id"]), 0)) == 0:
			var b: Array = _rects(R)[0]
			_add(u, "F", str(R["id"]), "%s, %.0f m2, holds no piece" % [str(R.get("kind", "")), area], Vector3(float(b[0]), float(R["y"]), float(b[1])))


func _report(out: String) -> void:
	var lines: Array[String] = ["# As-built findings (godot/tests/xa_asbuilt_probe.gd)", "",
		"The packs as drawn against xanadu-rooms.json and XaFurnish.plan_lot; codes as tools/asbuilt/README.md.", "",
		"| unit | rooms | pieces | H | D | R | U | P | F |", "|---|---|---|---|---|---|---|---|---|"]
	for u: String in per_unit.keys():
		var c: Dictionary = per_unit[u]
		lines.append("| %s | %d | %d | %d | %d | %d | %d | %d | %d |" % [u, int(c.get("rooms", 0)), int(c.get("pieces", 0)), int(c.get("H", 0)),
			int(c.get("D", 0)), int(c.get("R", 0)), int(c.get("U", 0)), int(c.get("P", 0)), int(c.get("F", 0))])
	lines.append("")
	for f_v: Variant in findings:
		var f: Dictionary = f_v
		lines.append("- **%s** %s %s: %s (at %s)" % [f["code"], f["unit"], f["room"], f["what"], str(f["at"])])
	var md := "\n".join(lines) + "\n"
	print(md)
	print("as-built: %d units, %s" % [per_unit.size(), str(counts)])
	if out != "":
		DirAccess.make_dir_recursive_absolute(out)
		var fa := FileAccess.open(out.path_join("FINDINGS.md"), FileAccess.WRITE)
		fa.store_string(md)
		fa.close()
		var fj := FileAccess.open(out.path_join("findings.json"), FileAccess.WRITE)
		fj.store_string(JSON.stringify({"counts": counts, "units": per_unit, "findings": findings}, " "))
		fj.close()
