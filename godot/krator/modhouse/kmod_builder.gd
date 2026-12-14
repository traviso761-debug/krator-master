class_name KModBuilder
extends RefCounted
## THE PLAYER'S HOUSES (core/modhouse/PROPOSALS.md P8): the twin of openworld/outposts/src/20-outposts-houses.js (KOHOUSE).
## A house the player builds in one of their settlements is a record in the save's operation log: which kit, which house of
## the kit's menu (a draw-list pack, KModDraw), where (world metres), the player's edits as deltas by slot id, and the goods
## delivered. The same ops, the same refusals as the JS (godot/tests/kmod_builder_test.gd replays
## res://data/modhouse/builder.expect.json, written by openworld/outposts/tests/test-outposts-houses.js).
##
##   var B := KModBuilder.new(seed_id)                     # the save's seedId (KOUTPOST.create({seed}))
##   B.apply(op)                                            # {ok, why}: a house op, or a settlement's ADD / SET / REMOVE
##   B.new_id(outpost, at, day)                             # 'ph-...' as the JS makes it
##   B.bill(house_id) / B.owed(house_id)                    # {good: kg}
##   B.draw(parent, house_id) -> Node3D                     # the house as built and edited, placed and turned on its lot
##
## Settlements: this keeps only what the house rules read (each one's place {x, z, r} and state) from the log's ADD, SET
## (state, by KOUTPOST's MOVES table) and REMOVE; KOUTPOST stays the settlements' authority in JS.

const OPS := ["HOUSE_ADD", "HOUSE_EDIT", "HOUSE_REROLL", "HOUSE_DELIVER", "HOUSE_FINISH", "HOUSE_REMOVE"]
const LIVE := {"claimed": true, "active": true}
const MOVES := {"claimed": ["active", "abandoned"], "active": ["abandoned", "lost", "destroyed"], "abandoned": ["active", "ruined", "lost"],
	"ruined": ["active"], "lost": ["active", "destroyed"], "destroyed": []}

var seed_id := 20261109
var settlements := {}     # id -> {x, z, r, state}
var houses := {}          # id -> record (the JS shape)
var gone := {}
var oplog: Array = []


func _init(seed_value := 20261109) -> void:
	seed_id = seed_value


static func pack(kit: String, menu: String) -> Dictionary:
	return KModDraw.house(KModDraw.load_kit(kit), menu)


## ---------------------------------------------------------------- core/rand's hash (KRAND.hash), for ids the JS also makes
static func _imul(a: int, b: int) -> int:
	a &= 0xFFFFFFFF
	b &= 0xFFFFFFFF
	return ((a * (b & 0xFFFF)) + (((a * (b >> 16)) & 0xFFFF) << 16)) & 0xFFFFFFFF


static func _mix32(h: int) -> int:
	h &= 0xFFFFFFFF
	h ^= h >> 16
	h = _imul(h, 0x85ebca6b)
	h ^= h >> 13
	h = _imul(h, 0xc2b2ae35)
	h ^= h >> 16
	return h & 0xFFFFFFFF


static func khash(s0: int, vals: Array) -> int:
	var h := (s0 & 0xFFFFFFFF) ^ 0x2545F491
	for v: Variant in vals:
		var x := int(floor(float(v))) & 0xFFFFFFFF
		h = _imul(h ^ x, 0x9E3779B1)
		h = ((h << 13) | (h >> 19)) & 0xFFFFFFFF
	return _mix32(h ^ vals.size())


static func _b36(n: int) -> String:
	if n == 0:
		return "0"
	var d := "0123456789abcdefghijklmnopqrstuvwxyz"
	var s := ""
	while n > 0:
		s = d[n % 36] + s
		n /= 36
	return s


func new_id(outpost: String, at: Dictionary, day := 0) -> String:
	for n in 1000:
		var id := "ph-" + _b36(khash(seed_id, [khash(outpost.length(), [float(at["x"]), float(at["z"])]), day, n]))
		if not houses.has(id) and not gone.has(id):
			return id
	push_error("KModBuilder.new_id: no free id")
	return ""


## ---------------------------------------------------------------- geometry
static func footprint(rec: Dictionary) -> Array:
	var at: Dictionary = rec["at"]
	var ry := float(at.get("ry", 0.0))
	var c := cos(ry)
	var s := sin(ry)
	var hw := float(rec["lot"]["w"]) * 0.5
	var hd := float(rec["lot"]["d"]) * 0.5
	var out: Array = []
	for q: Array in [[-hw, -hd], [hw, -hd], [hw, hd], [-hw, hd]]:
		out.append(Vector2(float(at["x"]) + q[0] * c + q[1] * s, float(at["z"]) - q[0] * s + q[1] * c))
	return out


static func overlaps(A: Array, B: Array, eps := 1e-6) -> bool:
	var axes: Array = []
	for P: Array in [A, B]:
		for i in 2:
			var d: Vector2 = (P[i + 1] as Vector2) - (P[i] as Vector2)
			axes.append(Vector2(-d.y, d.x).normalized())
	for n: Vector2 in axes:
		var a0 := INF
		var a1 := -INF
		var b0 := INF
		var b1 := -INF
		for p: Vector2 in A:
			a0 = minf(a0, p.dot(n))
			a1 = maxf(a1, p.dot(n))
		for p: Vector2 in B:
			b0 = minf(b0, p.dot(n))
			b1 = maxf(b1, p.dot(n))
		if a1 <= b0 + eps or b1 <= a0 + eps:
			return false
	return true


## ---------------------------------------------------------------- the bill
static func bill_of(P: Dictionary, edits: Array) -> Dictionary:
	var out := KModDraw.bill(P, edits)
	for g: String in out.keys():
		if float(out[g]) <= 0.0:
			out.erase(g)
	return out


func bill(id: String) -> Dictionary:
	var H: Dictionary = houses.get(id, {})
	return {} if H.is_empty() else bill_of(pack(H["kit"], H["menu"]), H["edits"])


func owed(id: String) -> Dictionary:
	var H: Dictionary = houses.get(id, {})
	if H.is_empty():
		return {}
	var B := bill(id)
	var out := {}
	for g: String in B:
		var d := float(B[g]) - float((H["delivered"] as Dictionary).get(g, 0.0))
		if d > 0.0:
			out[g] = d
	return out


func list(outpost := "") -> Array:
	var ids := houses.keys()
	ids.sort()
	var out: Array = []
	for id: String in ids:
		if outpost == "" or String(houses[id]["outpost"]) == outpost:
			out.append(houses[id])
	return out


## ---------------------------------------------------------------- the ops
## a number as JS writes it in a message (60, not 60.0)
static func _num(v: float) -> String:
	return str(int(v)) if v == floorf(v) and absf(v) < 1e15 else str(v)


func _refuse(why: String) -> Dictionary:
	return {"ok": false, "why": why}


func _place_ok(rec: Dictionary, self_id: String) -> String:
	var o: Dictionary = settlements.get(String(rec["outpost"]), {})
	if o.is_empty():
		return "no player settlement " + String(rec["outpost"])
	if not LIVE.has(String(o["state"])):
		return String(rec["outpost"]) + " is " + String(o["state"]) + ": build only in a live settlement"
	var F := footprint(rec)
	for p: Vector2 in F:
		if p.distance_to(Vector2(float(o["x"]), float(o["z"]))) > float(o["r"]) + 1e-9:
			return "the lot leaves the settlement's claim (" + _num(float(o["r"])) + " m)"
	for other: Dictionary in list(String(rec["outpost"])):
		if String(other["id"]) == self_id:
			continue
		if overlaps(F, footprint(other)):
			return "the lot overlaps " + String(other["id"])
	return ""


func _settlement_op(op: Dictionary) -> Dictionary:
	var kind := String(op.get("op", ""))
	var id := String(op.get("id", ""))
	if kind == "ADD":
		var rec: Dictionary = op["rec"]
		var pl: Dictionary = rec["place"]
		settlements[id] = {"x": float(pl["x"]), "z": float(pl["z"]), "r": float(pl["r"]), "state": String(rec.get("state", "claimed"))}
	elif kind == "SET":
		if not settlements.has(id):
			return _refuse("no player settlement " + id)
		var st: Dictionary = op.get("set", {})
		if st.has("state"):
			var cur := String(settlements[id]["state"])
			var to := String(st["state"])
			if to != cur and not (MOVES[cur] as Array).has(to):
				return _refuse("state: " + cur + " cannot become " + to)
			settlements[id]["state"] = to
	elif kind == "MOVE":
		if settlements.has(id):
			var pl2: Dictionary = op["place"]
			settlements[id]["x"] = float(pl2["x"])
			settlements[id]["z"] = float(pl2["z"])
			settlements[id]["r"] = float(pl2["r"])
	elif kind == "REMOVE":
		settlements.erase(id)
	else:
		return _refuse("op: not a house op nor a settlement op")
	oplog.append(op.duplicate(true))
	return {"ok": true}


func apply(op: Dictionary) -> Dictionary:
	var kind := String(op.get("op", ""))
	if not OPS.has(kind):
		return _settlement_op(op)
	var id := String(op.get("id", ""))
	var re := RegEx.create_from_string("^ph-[a-z0-9]+$")
	if re.search(id) == null:
		return _refuse(kind + ": " + id + " is not a house id (ph-...)")
	var H: Dictionary = houses.get(id, {})
	if kind == "HOUSE_ADD":
		if not H.is_empty():
			return _refuse("HOUSE_ADD: " + id + " exists")
		if gone.has(id):
			return _refuse("HOUSE_ADD: " + id + " was removed; ids are never reused")
		var P := pack(String(op.get("kit", "")), String(op.get("menu", "")))
		if P.is_empty():
			return _refuse("HOUSE_ADD: no house " + String(op.get("menu", "")) + " in kit " + String(op.get("kit", "")))
		var at: Dictionary = op["at"]
		var next := {"id": id, "outpost": op["outpost"], "kit": op["kit"], "menu": op["menu"], "wealth": P["wealth"],
			"at": {"x": float(at["x"]), "z": float(at["z"]), "ry": float(at.get("ry", 0.0))},
			"lot": {"w": P["lot"]["w"], "d": P["lot"]["d"]}, "edits": [], "stage": "planned", "delivered": {}, "day": op.get("day")}
		var why := _place_ok(next, "")
		if why != "":
			return _refuse("HOUSE_ADD: " + why)
		houses[id] = next
	else:
		if H.is_empty():
			return _refuse(kind + ": no house " + id)
		var P := pack(String(H["kit"]), String(H["menu"]))
		var next: Dictionary = H.duplicate(true)
		if kind == "HOUSE_EDIT":
			var e: Dictionary = op.get("edit", {})
			if not (e.has("slot") or e.has("group") or e.has("style")):
				return _refuse("HOUSE_EDIT: edit is {slot, part}, {group, part} or {style, value}")
			var all: Array = (H["edits"] as Array).duplicate(true)
			all.append(e)
			var r := KModDraw.apply(P, all)
			if not (r["stale"] as Array).is_empty():
				return _refuse("HOUSE_EDIT: " + JSON.stringify((r["stale"] as Array).back(), "", false) + " is not allowed on this house as it stands")
			(next["edits"] as Array).append(e.duplicate(true))
			if String(next["stage"]) == "built":
				var B := bill_of(P, next["edits"])
				for g: String in B:
					if float(B[g]) > float((next["delivered"] as Dictionary).get(g, 0.0)) + 1e-9:
						next["stage"] = "building"
						break
		elif kind == "HOUSE_REROLL":
			if String(H["stage"]) != "planned":
				return _refuse("HOUSE_REROLL: " + id + " is " + String(H["stage"]) + ": only a planned house is rerolled")
			var Q := pack(String(H["kit"]), String(op.get("menu", "")))
			if Q.is_empty():
				return _refuse("HOUSE_REROLL: no house " + String(op.get("menu", "")) + " in kit " + String(H["kit"]))
			if String(Q["wealth"]) != String(H["wealth"]):
				return _refuse("HOUSE_REROLL: " + String(op["menu"]) + " is " + String(Q["wealth"]) + ", the house is " + String(H["wealth"]))
			next["menu"] = op["menu"]
			next["lot"] = {"w": Q["lot"]["w"], "d": Q["lot"]["d"]}
			next["edits"] = []
			var why2 := _place_ok(next, id)
			if why2 != "":
				return _refuse("HOUSE_REROLL: " + why2)
		elif kind == "HOUSE_DELIVER":
			var goods: Dictionary = op.get("goods", {})
			if goods.is_empty():
				return _refuse("HOUSE_DELIVER: goods is {good: kg}")
			for g: String in goods:
				if not (float(goods[g]) > 0.0):
					return _refuse("HOUSE_DELIVER: " + g + " must be a positive mass in kg")
			for g: String in goods:
				next["delivered"][g] = float((next["delivered"] as Dictionary).get(g, 0.0)) + float(goods[g])
			if String(next["stage"]) == "planned":
				next["stage"] = "building"
		elif kind == "HOUSE_FINISH":
			if String(H["stage"]) == "built":
				return _refuse("HOUSE_FINISH: " + id + " is built")
			var left := owed(id)
			var miss := left.keys()
			miss.sort()
			if not miss.is_empty():
				var parts: Array = []
				for g: String in miss:
					parts.append(g + " " + str(int(ceil(float(left[g])))) + " kg")
				return _refuse("HOUSE_FINISH: still owed " + ", ".join(parts))
			next["stage"] = "built"
		else:
			houses.erase(id)
			gone[id] = true
			oplog.append(op.duplicate(true))
			return {"ok": true}
		houses[id] = next
	oplog.append(op.duplicate(true))
	return {"ok": true}


## ---------------------------------------------------------------- drawing a house where it stands
func draw(parent: Node3D, id: String, opts := {}) -> Node3D:
	var H: Dictionary = houses.get(id, {})
	if H.is_empty():
		return null
	var n := KModDraw.new().draw(parent, pack(String(H["kit"]), String(H["menu"])), H["edits"], opts)
	n.position = Vector3(float(H["at"]["x"]), float(opts.get("y", 0.0)), float(H["at"]["z"]))
	n.rotation.y = float(H["at"].get("ry", 0.0))
	n.set_meta("ph", id)
	n.set_meta("stage", H["stage"])
	return n
