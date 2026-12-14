class_name KModFurniture
extends RefCounted
## THE FURNITURE PLACER (Travis, 2026-12-13): the twin of openworld/outposts/src/22-outposts-furniture.js (KOFURN). In a
## built house of the player's (KModBuilder), a catalog piece is either PLACED (it exists: a character takes it from their
## own inventory or from a store and sets it down) or BUILT in place (its raw materials delivered to the spot, then the
## labour of one or more characters, each adding in proportion to their number and crafting skill,
## KModBuilder.work_rate). The same ops, the same refusals as the JS (godot/tests/kmod_furniture_test.gd replays
## res://data/modhouse/furniture.expect.json, written by openworld/outposts/tests/test-outposts-furniture.js).
##
##   var F := KModFurniture.new(builder)          # a KModBuilder: the houses (house ops go through here to it)
##   F.has = func(from: Dictionary, key: String, by: String) -> bool   # optional: the game's inventories and stores
##   F.apply(op) -> {ok, why}                      # FURN_* here; HOUSE_* and the settlements' ops to the builder
##   F.fit(rec, self_id) -> ""  or why not         # the placer's preview
##   F.new_id(house, at, day) / F.list(house) / F.owed(id) / F.progress(id)
##   KModFurniture.piece(key) / pieces()           # res://data/modhouse/furniture.json
##   KModFurniture.rect(piece, at) -> 4 Vector2    # the footprint in house metres
## at is {x, z, ry} in the HOUSE's metres (its draw list's frame); level the storey. A wall piece stands with its local -z
## against the wall. Skills: the crew's entries carry their skill, read from each member's progress record: KProgress's
## work skills "crafting" (furniture) and "construction" (houses), learnt only on the job (crew_of, then credit).

const KProgress := preload("res://krator/kprogress.gd")
const PIECES_FILE := "res://data/modhouse/furniture.json"
const OPS := ["FURN_PLACE", "FURN_BUILD", "FURN_DELIVER", "FURN_WORK", "FURN_FINISH", "FURN_MOVE", "FURN_TAKE", "FURN_REMOVE"]
const DOOR_DEPTH := 0.9
const DOOR_HEAD := 2.0
const WALL_GAP := 0.08
const EPS := 1e-3
const FLAT := 0.06       # a flat floor piece (a rug, a mat) lies under the rest: it blocks no door and meets only flats
const SKILL_FURNITURE := "crafting"
const SKILL_HOUSE := "construction"

static var _pieces: Dictionary = {}

var B: KModBuilder
var furniture := {}       # id -> record (the JS shape)
var gone := {}
var oplog: Array = []
var has: Callable         # optional: (from, key, by) -> bool


func _init(builder: KModBuilder) -> void:
	B = builder


static func pieces() -> Dictionary:
	if _pieces.is_empty() and FileAccess.file_exists(PIECES_FILE):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PIECES_FILE))
		if d is Dictionary:
			for p: Dictionary in (d as Dictionary).get("pieces", []):
				_pieces[String(p["key"])] = p
	return _pieces


static func piece(key: String) -> Dictionary:
	return pieces().get(key, {})


## a member's work skill for a crew entry (KProgress's WORK_SKILLS: learnt only on the job; WORK_DEFAULT when unset)
static func skill_of(member: Object, skill: String) -> float:
	var p: RefCounted = KProgress.of(member) if member else null
	return float(p.call("work_skill", skill)) if p else KProgress.WORK_DEFAULT


## a crew op's entries from party members (each member's "who" or name is its id in the log)
static func crew_of(members: Array, skill: String) -> Array:
	var out: Array = []
	for m: Object in members:
		var who: Variant = m.get("who")
		out.append({"by": str(who) if who != null and str(who) != "" else String((m as Node).name if m is Node else str(m.get_instance_id())), "skill": skill_of(m, skill)})
	return out


## after a taken HOUSE_WORK or FURN_WORK: each member learns its work skill by the hours worked (KProgress.work_use)
static func credit(members: Array, skill: String, hours: float, difficulty := -1.0) -> float:
	var got := 0.0
	for m: Object in members:
		var p: RefCounted = KProgress.of(m)
		if p:
			got += float(p.call("work_use", skill, hours, difficulty))
	return got


func get_rec(id: String) -> Dictionary:
	return furniture.get(id, {})


func list(house := "") -> Array:
	var ids := furniture.keys()
	ids.sort()
	var out: Array = []
	for id: String in ids:
		if house == "" or String(furniture[id]["house"]) == house:
			out.append(furniture[id])
	return out


static func _flat(pc: Dictionary) -> bool:
	return String(pc.get("anchor", "")) == "floor" and float(pc.get("h", 1.0)) <= FLAT


static func _standing(rec: Dictionary) -> bool:
	return String(rec.get("stage", "")) == "placed" or String(rec.get("stage", "")) == "built"


func new_id(house: String, at: Dictionary, day := 0) -> String:
	for n in 1000:
		var id := "pf-" + KModBuilder._b36(KModBuilder.khash(B.seed_id, [KModBuilder.khash(house.length(), [float(at["x"]) * 10.0, float(at["z"]) * 10.0]), day, n]))
		if not furniture.has(id) and not gone.has(id):
			return id
	push_error("KModFurniture.new_id: no free id")
	return ""


## ---------------------------------------------------------------- geometry (house metres; Basis(UP, ry))
static func _turn(u: float, v: float, ry: float) -> Vector2:
	var c := cos(ry)
	var s := sin(ry)
	return Vector2(u * c + v * s, -u * s + v * c)


static func rect(pc: Dictionary, at: Dictionary) -> Array:
	var b: Array = pc["bounds"]
	var ry := float(at.get("ry", 0.0))
	var out: Array = []
	for q: Array in [[b[0], b[2]], [b[3], b[2]], [b[3], b[5]], [b[0], b[5]]]:
		out.append(Vector2(float(at["x"]), float(at["z"])) + _turn(float(q[0]), float(q[1]), ry))
	return out


static func _box_rect(p: Dictionary) -> Array:
	var hx := float(p["s"][0]) * 0.5
	var hz := float(p["s"][2]) * 0.5
	var out: Array = []
	for q: Array in [[-hx, -hz], [hx, -hz], [hx, hz], [-hx, hz]]:
		out.append(Vector2(float(p["p"][0]), float(p["p"][2])) + _turn(q[0], q[1], float(p.get("r", 0.0))))
	return out


static func _v2(a: Variant) -> Vector2:
	return a if a is Vector2 else Vector2(float(a[0]), float(a[1]))


static func _seg_dist(P: Vector2, A: Vector2, Bv: Vector2) -> float:
	var d := Bv - A
	var L := d.length_squared()
	var t := clampf((P - A).dot(d) / L, 0.0, 1.0) if L > 0.0 else 0.0
	return (P - A - d * t).length()


static func in_poly(P: Vector2, poly: Array, eps: float) -> bool:
	var inside := false
	var n := poly.size()
	var j := n - 1
	for i in n:
		var a := _v2(poly[i])
		var b := _v2(poly[j])
		if _seg_dist(P, b, a) <= eps:
			return true
		if (a.y > P.y) != (b.y > P.y) and P.x < (b.x - a.x) * (P.y - a.y) / (b.y - a.y) + a.x:
			inside = not inside
		j = i
	return inside


static func _span(pc: Dictionary, room: Dictionary, on_piece: Dictionary) -> Array:
	var anchor := String(pc["anchor"])
	if anchor == "ceiling":
		return [float(room["h"]) - float(pc["h"]), float(room["h"])]
	if anchor == "surface":
		var y0: float = float(_span(on_piece, room, {})[1]) if not on_piece.is_empty() else 0.0
		return [y0, y0 + float(pc["h"])]
	var m := float(pc.get("mountY", 0.0)) if anchor == "wall" else 0.0
	return [m, m + float(pc["h"])]


static func _interior_of(P: Dictionary, edits: Array) -> Dictionary:
	var ix: Variant = P.get("ix")
	if not edits.is_empty():
		var r := KModDraw.apply(P, edits)
		if r["ix"] is Dictionary:
			ix = r["ix"]
	if not (ix is Dictionary):
		return {"rooms": [], "prims": []}
	return {"rooms": (ix as Dictionary).get("rooms", []), "prims": (ix as Dictionary).get("prims", [])}


static func _fmt(v: float) -> String:
	return KModBuilder._fmt(v)


## ---------------------------------------------------------------- the fit
func fit(rec: Dictionary, self_id := "") -> String:
	var H: Dictionary = B.houses.get(String(rec.get("house", "")), {})
	if H.is_empty():
		return "no house " + String(rec.get("house", ""))
	if String(H["stage"]) != "built":
		return String(rec["house"]) + " is " + String(H["stage"]) + ": furnish only a built house"
	var pc := piece(String(rec.get("piece", "")))
	if pc.is_empty():
		return "no furniture piece " + String(rec.get("piece", ""))
	var at: Variant = rec.get("at")
	if not (at is Dictionary) or not ((at as Dictionary).get("x") is float or (at as Dictionary).get("x") is int) or not ((at as Dictionary).get("z") is float or (at as Dictionary).get("z") is int):
		return "at must be {x, z, ry} in the house's metres"
	var lv: Variant = rec.get("level")
	if not ((lv is float or lv is int) and float(lv) == floorf(float(lv)) and float(lv) >= 0.0):
		return "level must be a storey (0, 1, ...)"
	var level := int(lv)
	var IX := _interior_of(KModBuilder.pack(String(H["kit"]), String(H["menu"])), H["edits"])
	var F := rect(pc, at)
	var c := Vector2(float(at["x"]), float(at["z"]))
	var room := {}
	for R: Dictionary in IX["rooms"]:
		if R.get("level") == null or int(R["level"]) != level:
			continue
		var all := true
		for k in 4:
			all = all and in_poly(F[k], R["poly"], 0.02)
		if all:
			room = R
			break
	if room.is_empty():
		return "the piece is not inside one room of storey " + str(level)
	var on_rec := {}
	var on_piece := {}
	var anchor := String(pc["anchor"])
	if anchor == "surface":
		if rec.get("on") == null:
			return "a surface piece stands on another piece (on)"
		on_rec = get_rec(String(rec["on"]))
		if on_rec.is_empty() or String(on_rec["house"]) != String(rec["house"]) or int(on_rec["level"]) != level:
			return "no piece " + String(rec["on"]) + " on this storey to stand on"
		if not _standing(on_rec):
			return String(rec["on"]) + " is not standing yet"
		on_piece = piece(String(on_rec["piece"]))
		if String(on_piece["anchor"]) == "surface" or String(on_piece["anchor"]) == "ceiling":
			return String(rec["on"]) + " has no top to stand on"
		if not in_poly(c, rect(on_piece, on_rec["at"]), EPS):
			return "the piece is off the top of " + String(rec["on"])
	elif rec.get("on") != null:
		return "only a surface piece stands on another"
	var S := _span(pc, room, on_piece)
	if float(S[1]) > float(room["h"]) + EPS:
		return "the piece is " + _fmt(float(S[1])) + " m high, the room " + _fmt(float(room["h"])) + " m"
	var ry := float(at.get("ry", 0.0))
	var poly: Array = room["poly"]
	if anchor == "wall":
		var bp := c + _turn(0.0, float(pc["bounds"][2]), ry)
		var fz := _turn(0.0, 1.0, ry)
		var on_wall := false
		for e in poly.size():
			if on_wall:
				break
			var A := _v2(poly[e])
			var Bv := _v2(poly[(e + 1) % poly.size()])
			var L := (Bv - A).length()
			if L < EPS:
				continue
			var par := absf((Bv - A).dot(fz) / L) < 0.05
			on_wall = par and _seg_dist(bp, A, Bv) <= WALL_GAP
		if not on_wall:
			return "a wall piece stands with its back on a wall of the room"
	if level > 0 and (anchor == "floor" or anchor == "wall"):
		var slabs: Array = []
		for p: Dictionary in IX["prims"]:
			if String(p.get("k", "")) == "box" and absf(float(p["p"][1]) + float(p["s"][1]) - float(room["y"])) < 0.06:
				slabs.append(_box_rect(p))
		for q in 4:
			var over := false
			for sl: Array in slabs:
				if in_poly(F[q], sl, 0.05):
					over = true
					break
			if not over:
				return "the piece is over the stairwell, not on the floor"
	if float(S[0]) < DOOR_HEAD and not _flat(pc):
		for D: Dictionary in room.get("doors", []):
			var dat := _v2(D["at"])
			var best: Array = []
			var bd := 1e9
			for e2 in poly.size():
				var A2 := _v2(poly[e2])
				var B2 := _v2(poly[(e2 + 1) % poly.size()])
				var dd := _seg_dist(dat, A2, B2)
				if dd < bd:
					bd = dd
					best = [A2, B2]
			var tl := ((best[1] as Vector2) - (best[0] as Vector2)).length()
			if tl == 0.0:
				tl = 1.0
			var t := ((best[1] as Vector2) - (best[0] as Vector2)) / tl
			var hw := float(D["w"]) * 0.5
			var Q: Array = []
			for u: Array in [[-hw, -DOOR_DEPTH], [hw, -DOOR_DEPTH], [hw, DOOR_DEPTH], [-hw, DOOR_DEPTH]]:
				Q.append(Vector2(dat.x + t.x * u[0] - t.y * u[1], dat.y + t.y * u[0] + t.x * u[1]))
			if KModBuilder.overlaps(F, Q, EPS):
				return "the piece blocks the door to " + String(D["to"])
	for p: Dictionary in IX["prims"]:
		if String(p.get("k", "")) != "box":
			continue
		var y0 := float(p["p"][1]) - float(room["y"])
		var y1 := y0 + float(p["s"][1])
		if y1 <= float(S[0]) + EPS or y0 >= float(S[1]) - EPS or y1 <= EPS or y0 >= float(room["h"]) - EPS:
			continue
		if KModBuilder.overlaps(F, _box_rect(p), EPS):
			return "the piece runs into the house's stair or a partition"
	for X: Dictionary in list(String(rec["house"])):
		if String(X["id"]) == self_id or int(X["level"]) != level or String(X["id"]) == String(rec.get("on", "")):
			continue
		var xp := piece(String(X["piece"]))
		if (String(xp["anchor"]) == "surface") != (anchor == "surface") or _flat(xp) != _flat(pc):
			continue
		if String(xp["anchor"]) == "surface" and String(X.get("on", "")) != String(rec.get("on", "")):
			continue
		var xon: Dictionary = piece(String(get_rec(String(X["on"]))["piece"])) if X.get("on") != null and not get_rec(String(X["on"])).is_empty() else {}
		var xs := _span(xp, room, xon)
		if float(xs[1]) <= float(S[0]) + EPS or float(xs[0]) >= float(S[1]) - EPS:
			continue
		if KModBuilder.overlaps(F, rect(xp, X["at"]), EPS):
			return "the piece runs into " + String(X["id"]) + " (" + String(X["piece"]) + ")"
	rec["room"] = room["id"]
	return ""


## ---------------------------------------------------------------- goods and labour
func owed(id: String) -> Dictionary:
	var R := get_rec(id)
	if R.is_empty() or String(R["stage"]) == "placed":
		return {}
	var bill: Dictionary = piece(String(R["piece"]))["bill"]
	var out := {}
	for g: String in bill:
		var d := float(bill[g]) - float((R["delivered"] as Dictionary).get(g, 0.0))
		if d > 0.0:
			out[g] = d
	return out


func progress(id: String) -> Dictionary:
	var R := get_rec(id)
	if R.is_empty() or String(R["stage"]) == "placed":
		return {}
	var pc := piece(String(R["piece"]))
	return {"work": float(R.get("work", 0.0)), "need": float(pc["work_h"]), "share": KModBuilder.share_of(pc["bill"], R["delivered"])}


static func _store(x: Variant, name: String, by: String) -> String:
	if not (x is Dictionary) or not (String((x as Dictionary).get("kind", "")) in ["inventory", "store"]) or not ((x as Dictionary).get("id") is String) or String(x["id"]) == "":
		return name + " is {kind: inventory|store, id}"
	if String(x["kind"]) == "inventory" and String(x["id"]) != by:
		return "a character carries a piece in their own inventory (" + name + ".id = by)"
	return ""


func _carries(id: String) -> String:
	var ids := furniture.keys()
	ids.sort()
	for k: String in ids:
		if String(furniture[k].get("on", "")) == id:
			return k
	return ""


func _refuse(why: String) -> Dictionary:
	return {"ok": false, "why": why}


## ---------------------------------------------------------------- the ops
func apply(op: Dictionary) -> Dictionary:
	var kind := String(op.get("op", ""))
	if not (kind in OPS):
		if (kind == "HOUSE_REMOVE" or kind == "HOUSE_EDIT") and not list(String(op.get("id", ""))).is_empty():
			if kind == "HOUSE_REMOVE":
				return _refuse("HOUSE_REMOVE: take the furniture out of " + String(op["id"]) + " first")
			var H0: Dictionary = B.houses.get(String(op["id"]), {})
			if not H0.is_empty() and op.get("edit") is Dictionary:
				var P0 := KModBuilder.pack(String(H0["kit"]), String(H0["menu"]))
				var E1: Array = (H0["edits"] as Array).duplicate(true)
				E1.append(op["edit"])
				if (KModDraw.apply(P0, E1)["stale"] as Array).is_empty() and JSON.stringify(_interior_of(P0, E1), "", false) != JSON.stringify(_interior_of(P0, H0["edits"]), "", false):
					return _refuse("HOUSE_EDIT: the edit moves the rooms of " + String(op["id"]) + ", which has furniture")
		return B.apply(op)
	var id: Variant = op.get("id")
	if not (id is String) or not (String(id).begins_with("pf-") and _id_ok(String(id))):
		return _refuse(kind + ": " + str(id) + " is not a furniture id (pf-...)")
	var day: Variant = op.get("day")
	if day != null and not ((day is float or day is int) and float(day) == floorf(float(day)) and float(day) >= 0.0):
		return _refuse("op: day must be a whole world day")
	var R := get_rec(id)
	var next: Dictionary
	var why := ""
	var by: Variant = op.get("by")
	if kind == "FURN_PLACE" or kind == "FURN_BUILD":
		if not R.is_empty():
			return _refuse(kind + ": " + id + " exists")
		if gone.has(id):
			return _refuse(kind + ": " + id + " was removed; ids are never reused")
		if not (by is String) or String(by) == "":
			return _refuse(kind + ": a character (by) does it")
		next = {"id": id, "house": op.get("house"), "piece": op.get("piece"), "level": op.get("level"), "at": (op.get("at", {}) as Dictionary).duplicate(true) if op.get("at") is Dictionary else op.get("at"), "by": by, "day": day}
		if op.get("on") != null:
			next["on"] = op["on"]
		if kind == "FURN_PLACE":
			why = _store(op.get("from"), "from", String(by))
			if why != "":
				return _refuse("FURN_PLACE: " + why)
			if has.is_valid() and not bool(has.call(op["from"], String(op.get("piece", "")), String(by))):
				return _refuse("FURN_PLACE: " + String(op["from"]["kind"]) + " " + String(op["from"]["id"]) + " holds no " + String(op.get("piece", "")))
			next["from"] = (op["from"] as Dictionary).duplicate(true)
			next["stage"] = "placed"
		else:
			next["stage"] = "planned"
			next["delivered"] = {}
			next["work"] = 0
		why = fit(next)
		if why != "":
			return _refuse(kind + ": " + why)
		furniture[id] = next
		oplog.append(op.duplicate(true))
		return {"ok": true}
	if R.is_empty():
		return _refuse(kind + ": no furniture " + id)
	next = R.duplicate(true)
	var pc := piece(String(R["piece"]))
	var stage := String(R["stage"])
	if kind == "FURN_DELIVER":
		if stage == "placed" or stage == "built":
			return _refuse("FURN_DELIVER: " + id + " is " + stage)
		var goods: Variant = op.get("goods")
		var keys: Array = (goods as Dictionary).keys() if goods is Dictionary else []
		keys.sort()
		if keys.is_empty():
			return _refuse("FURN_DELIVER: goods is {good: kg}")
		for g: String in keys:
			if not ((goods[g] is float or goods[g] is int) and float(goods[g]) > 0.0):
				return _refuse("FURN_DELIVER: " + g + " must be a positive mass in kg")
		for g: String in keys:
			next["delivered"][g] = float((next["delivered"] as Dictionary).get(g, 0.0)) + float(goods[g])
		if stage == "planned":
			next["stage"] = "building"
	elif kind == "FURN_WORK":
		if stage == "placed" or stage == "built":
			return _refuse("FURN_WORK: " + id + " is " + stage)
		why = KModBuilder.crew_work(next, op, pc["bill"], "FURN_WORK", float(pc["work_h"]))
		if why != "":
			return _refuse(why)
	elif kind == "FURN_FINISH":
		if stage == "placed" or stage == "built":
			return _refuse("FURN_FINISH: " + id + " is " + stage)
		var left := owed(id)
		var miss := left.keys()
		miss.sort()
		if not miss.is_empty():
			var parts: Array = []
			for g: String in miss:
				parts.append(g + " " + str(int(ceil(float(left[g])))) + " kg")
			return _refuse("FURN_FINISH: still owed " + ", ".join(parts))
		if float(R.get("work", 0.0)) < float(pc["work_h"]) - 1e-6:
			return _refuse("FURN_FINISH: work " + _fmt(float(R.get("work", 0.0))) + " of " + _fmt(float(pc["work_h"])) + " h done")
		next["stage"] = "built"
	elif kind == "FURN_MOVE":
		if not _standing(R):
			return _refuse("FURN_MOVE: " + id + " is " + stage + ": move a piece once it stands")
		if not (by is String) or String(by) == "":
			return _refuse("FURN_MOVE: a character (by) does it")
		var c1 := _carries(id)
		if c1 != "":
			return _refuse("FURN_MOVE: " + c1 + " stands on " + id)
		next["at"] = (op["at"] as Dictionary).duplicate(true) if op.get("at") is Dictionary else op.get("at")
		if op.get("level") != null:
			next["level"] = op["level"]
		if op.get("on") != null:
			next["on"] = op["on"]
		else:
			next.erase("on")
		why = fit(next, id)
		if why != "":
			return _refuse("FURN_MOVE: " + why)
	elif kind == "FURN_TAKE":
		if not _standing(R):
			return _refuse("FURN_TAKE: " + id + " is " + stage + ": give up a piece not built with FURN_REMOVE")
		if not (by is String) or String(by) == "":
			return _refuse("FURN_TAKE: a character (by) does it")
		why = _store(op.get("to"), "to", String(by))
		if why != "":
			return _refuse("FURN_TAKE: " + why)
		var c2 := _carries(id)
		if c2 != "":
			return _refuse("FURN_TAKE: " + c2 + " stands on " + id)
		furniture.erase(id)
		gone[id] = true
		oplog.append(op.duplicate(true))
		return {"ok": true}
	else:
		if _standing(R):
			return _refuse("FURN_REMOVE: " + id + " is " + stage + ": take it up with FURN_TAKE")
		furniture.erase(id)
		gone[id] = true
		oplog.append(op.duplicate(true))
		return {"ok": true}
	furniture[id] = next
	oplog.append(op.duplicate(true))
	return {"ok": true}


static func _id_ok(id: String) -> bool:
	var rest := id.substr(3)
	if rest.is_empty():
		return false
	for ch in rest:
		if not ((ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9")):
			return false
	return true


## ---------------------------------------------------------------- drawing the pieces (box proxies until the catalog's
## glbs are fetched: they are Git LFS files; the scene swaps in KratorVehiclesLoader's protos where they load)
func draw(parent: Node3D, house_node: Node3D, id: String) -> Node3D:
	var R := get_rec(id)
	if R.is_empty():
		return null
	var H: Dictionary = B.houses.get(String(R["house"]), {})
	var pc := piece(String(R["piece"]))
	var IX := _interior_of(KModBuilder.pack(String(H["kit"]), String(H["menu"])), H["edits"])
	var room := {}
	for r: Dictionary in IX["rooms"]:
		if String(r["id"]) == String(R.get("room", "")) and int(r["level"]) == int(R["level"]):
			room = r
	var on_piece: Dictionary = piece(String(get_rec(String(R["on"]))["piece"])) if R.get("on") != null and not get_rec(String(R["on"])).is_empty() else {}
	var S := _span(pc, room, on_piece) if not room.is_empty() else [0.0, float(pc["h"])]
	var n := Node3D.new()
	n.name = id
	n.set_meta("furniture", id)
	n.set_meta("piece", R["piece"])
	n.set_meta("stage", R["stage"])
	var b: Array = pc["bounds"]
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(float(b[3]) - float(b[0]), float(pc["h"]), float(b[5]) - float(b[2]))
	mi.mesh = bm
	mi.position = Vector3((float(b[0]) + float(b[3])) * 0.5, float(pc["h"]) * 0.5, (float(b[2]) + float(b[5])) * 0.5)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.55, 0.4, 0.25) if String(R["stage"]) in ["placed", "built"] else Color(0.9, 0.75, 0.3, 0.45)
	if not (String(R["stage"]) in ["placed", "built"]):
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = m
	n.add_child(mi)
	var y := (float(room.get("y", 0.0)) if not room.is_empty() else 0.0) + float(S[0])
	n.transform = Transform3D(Basis(Vector3.UP, float(R["at"].get("ry", 0.0))), Vector3(float(R["at"]["x"]), y, float(R["at"]["z"])))
	(house_node if house_node else parent).add_child(n)
	return n
