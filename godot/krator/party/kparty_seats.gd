extends Node
## The party's seats (krator/kseats.gd drawn for KParty): every free seat of the furniture is a thing the party can be
## sent to. A click on one sends the selected to sit: the one clicked takes that seat, the others the free seats nearest
## it. Each walks to where she stands to sit, turns her back to the seat and sits down onto it (the figure is told how
## high that is: its hips go there and its feet stay on the floor). Sat at a table with food in her pack, she eats
## it (a portion of it, over EAT_S); else she sits at her ease, or talks if another of them sits beside her. Any new
## order gets her up first: she stands up off the seat, then goes.
## NPCs sit by the same means (sit), and a host's crowd reads the same seat records (KSeats.frame) to draw its own.
##   var ps := KPartySeats.new(); add_child(ps); ps.setup(party, seats)    # seats: a linked krator/kseats.gd
##   ps.step(dt)                                                           # (members are posed in their own step)

const KSeats := preload("res://krator/kseats.gd")
const KItems := preload("res://krator/items/kitems.gd")

const EAT_S := 16.0                 # seconds a meal takes
const PORTION := 1                  # what a meal eats of one food item

signal said(text: String)
signal sat(m: Node3D, seat_id: String, purpose: String)
signal ate(m: Node3D, item_id: String)

var party: Node3D = null
var seats: RefCounted = null        # krator/kseats.gd
var sitters := {}                   # member -> {id, purpose, t, state ("down" | "sat" | "up"), food, eat_left, swap}
var going := {}                     # member -> {id, purpose, food}: on their way to a seat
var thing_by_seat := {}             # seat id -> the party's thing id for it
var _wired := {}


func setup(p_party: Node3D, p_seats: RefCounted) -> void:
	party = p_party
	seats = p_seats
	name = "Seats"
	var hooks: Dictionary = party.get("kind_hooks")
	hooks["seat"] = {"order": Callable(self, "seat_order"), "text": Callable(self, "seat_text"), "arrive": Callable(self, "_arrive")}
	var things: Dictionary = party.get("things")
	for s_v: Variant in seats.get("seats") as Array:
		var s: Dictionary = s_v
		var id: String = party.call("_new_id", "seat")
		things[id] = {"id": id, "kind": "seat", "node": null, "pos": s["at"], "yaw": float(s["yaw"]), "h": 0.0, "r": 0.26,
			"label": _label(s), "seat": str(s["id"])}
		thing_by_seat[str(s["id"])] = id


static func _label(s: Dictionary) -> String:
	var k := str(s["key"])
	if k.contains("diwan") or k.contains("divan"):
		return "a place on the diwan"
	if k.contains("chair") or k.contains("throne"):
		return "the chair"
	if k.contains("stool"):
		return "the stool"
	return "a place on the bench"


static func _who(m: Node3D) -> String:
	return "m%d" % m.get_instance_id()


## the food in one's pack (the first thing she carries that is food), or ""
static func food_of(m: Node3D) -> String:
	var inv: Variant = m.get("inv")
	if not (inv is RefCounted):
		return ""
	for page: String in ["body", "pack"]:
		for e: Variant in (inv as RefCounted).call("page", page) as Array:
			if e is Dictionary:
				var iid := str((e as Dictionary).get("id", ""))
				if iid != "" and KItems.has_item(iid) and (bool(KItems.get_item(iid).get("food", false)) or KItems.category(iid) == "food"):
					return iid
	return ""


## what she would do in this seat: eat (at a table, with food), else sit at her ease
func purpose_for(m: Node3D, seat_id: String) -> String:
	var s: Dictionary = (seats.get("by_id") as Dictionary).get(seat_id, {})
	if s.is_empty():
		return "relax"
	if str(s["table"]) != "" and food_of(m) != "":
		return "eat"
	return "relax"


func seat_text(id: String, who: Array) -> String:
	var t: Dictionary = (party.get("things") as Dictionary).get(id, {})
	var sid := str(t.get("seat", ""))
	var s: Dictionary = (seats.get("by_id") as Dictionary).get(sid, {})
	if s.is_empty():
		return ""
	var by := str(s["by"])
	if by != "":
		for m_v: Variant in sitters.keys() + going.keys():
			if _who(m_v as Node3D) == by:
				return "%s's seat" % str((m_v as Node3D).get("who"))
		return "Someone sits there"
	if who.is_empty():
		return "Sit on %s" % str(t["label"])
	var m: Node3D = who[0]
	if purpose_for(m, sid) == "eat":
		return "%s: sit at the table and eat %s" % [str(m.get("who")), KItems.label(food_of(m)).to_lower()]
	return "%s: sit on %s%s" % [str(m.get("who")), str(t["label"]), ("  ·  %d more beside" % (who.size() - 1)) if who.size() > 1 else ""]


## the selected sent to sit: the first in the seat clicked, the others in the free seats nearest it
func seat_order(id: String, who: Array, _haul: bool) -> Dictionary:
	var t: Dictionary = (party.get("things") as Dictionary).get(id, {})
	var sid := str(t.get("seat", ""))
	if sid == "" or who.is_empty():
		return {"ok": false, "why": "No one is selected."}
	var by_id: Dictionary = seats.get("by_id")
	if not bool(seats.call("is_free", sid)) and str((by_id[sid] as Dictionary)["by"]) != _who(who[0]):
		return {"ok": false, "why": "Someone sits there."}
	var at: Vector3 = (by_id[sid] as Dictionary)["at"]
	var room := str((by_id[sid] as Dictionary)["room"])
	var n := 0
	for i in range(who.size()):
		var m: Node3D = who[i]
		var want := sid
		if i > 0:
			seats.call("release", _who(m))
			want = str(seats.call("find", "social", at, room, 4.0))
			if want == "":
				continue
		if sit(m, want, purpose_for(m, want)):
			n += 1
	return {"ok": n > 0, "why": "" if n > 0 else "There is nowhere to sit."}


## one sent to sit in a seat for a purpose (a member, or an NPC with the member's walking: go_to, arrived, fig ...)
func sit(m: Node3D, seat_id: String, purpose: String) -> bool:
	if not bool(seats.call("claim", seat_id, _who(m))):
		return false
	var spot: Vector3 = seats.call("stand_spot", seat_id)
	going[m] = {"id": seat_id, "purpose": purpose, "food": food_of(m) if purpose == "eat" else "", "age": 0.0}
	if not (party.get("members") as Array).has(m) and not _wired.has(m):
		m.connect("arrived", Callable(party, "_on_arrived"))
		_wired[m] = true
	var from: Vector3 = m.call("feet")
	var route: Array = party.call("_route", from, spot) if not sitters.has(m) else [spot]
	if sitters.has(m):
		# (sat elsewhere: she gets up first, and goes when she is up)
		(sitters[m] as Dictionary)["next"] = {"route": route, "id": seat_id}
		stand(m)
	else:
		m.call("go_to", route, {"do": "hook", "id": str(thing_by_seat.get(seat_id, "")), "yaw": float(seats.call("facing", seat_id))})
	m.set("activity", "Going to sit down")
	return true


## at the seat: down she sits
func _arrive(m: Node3D, _thing_id: String) -> void:
	if not going.has(m):
		return
	var g: Dictionary = going[m]
	going.erase(m)
	var rec := {"id": str(g["id"]), "purpose": str(g["purpose"]), "t": 0.0, "state": "down", "food": str(g.get("food", "")), "eat_left": EAT_S, "swap": 1.0, "from": ""}
	sitters[m] = rec
	m.set("slaved", true)
	m.set("moving", false)
	m.set("pose_by", Callable(self, "_pose"))
	m.set("activity", "Eating" if str(rec["purpose"]) == "eat" else "Sitting")
	sat.emit(m, str(rec["id"]), str(rec["purpose"]))


func seated(m: Node3D) -> bool:
	return sitters.has(m) and str((sitters[m] as Dictionary)["state"]) != "up"


## up out of her seat, at once (a fight, a host's need)
func stand(m: Node3D) -> void:
	if sitters.has(m):
		var rec: Dictionary = sitters[m]
		if str(rec["state"]) != "up":
			rec["state"] = "up"
			rec["t"] = 0.0


## her figure, each frame she is in a seat: sitting down, sat (eating, then at her ease), or getting up
func _pose(m: Node3D, _vel: Vector3, dt: float) -> bool:
	var rec: Dictionary = sitters.get(m, {})
	if rec.is_empty():
		return false
	rec["t"] = float(rec["t"]) + dt
	var path: Array = m.get("path")
	if str(rec["state"]) != "up" and not path.is_empty():
		rec["state"] = "up"                 # (an order: she gets up first, the walk waits for her)
		rec["t"] = 0.0
	var id := str(rec["id"])
	var f: Dictionary
	match str(rec["state"]):
		"up":
			f = seats.call("rise", id, str(rec["purpose"]), float(rec["t"]))
			if bool(f["done"]):
				_up(m, rec)
				return false
		_:
			f = seats.call("frame", id, str(rec["purpose"]), float(rec["t"]))
			if float(rec["t"]) >= KSeats.DOWN_S:
				rec["state"] = "sat"
				_step_meal(m, rec, dt)
			# (a clip changed while sat: the origin eased from where the last had the hips)
			if str(rec.get("from", "")) != "" and float(rec["swap"]) < 1.0:
				rec["swap"] = minf(1.0, float(rec["swap"]) + dt / KSeats.SWAP_S)
				var was: Vector3 = seats.call("origin", id, str(rec["from"]))
				f["pos"] = was.lerp(f["pos"] as Vector3, smoothstep(0.0, 1.0, float(rec["swap"])))
	m.position = f["pos"]
	m.set("yaw", float(f["yaw"]))
	m.rotation = Vector3(0.0, float(f["yaw"]), 0.0)
	var fig := m.get("fig") as KCharFigure
	if fig != null:
		fig.seat_h = float(f["seat_h"])
		var clip := str(f["clip"])
		if not fig.player.has_animation(clip):
			clip = "sit" if fig.player.has_animation("sit") else "idle"
		# (a once clip, sitting down, ends on the seated loop; getting up, on standing: it is not played again then)
		var then := "idle" if str(rec["state"]) == "up" else str(seats.call("clip_at", id, str(rec["purpose"])))
		if fig._clip != clip and fig._clip != then:
			fig.play(clip)
			fig.looping = then
		fig._process(clampf(dt, 0.0, 0.05))
	return true


## eating: the meal's time, then the portion gone from her pack; then she sits on at her ease (or talks, with company)
func _step_meal(m: Node3D, rec: Dictionary, dt: float) -> void:
	var purpose := str(rec["purpose"])
	if purpose == "eat":
		rec["eat_left"] = float(rec["eat_left"]) - dt
		if float(rec["eat_left"]) <= 0.0:
			var food := str(rec["food"])
			var inv: Variant = m.get("inv")
			if food != "" and inv is RefCounted and int((inv as RefCounted).call("remove", food, PORTION)) > 0:
				said.emit("%s has eaten (%s)" % [str(m.get("who")), KItems.label(food).to_lower()])
				ate.emit(m, food)
			_swap(m, rec, "relax")
			m.set("activity", "Sitting")
	elif purpose == "relax":
		# company beside her: they talk
		var at: Vector3 = ((seats.get("by_id") as Dictionary)[str(rec["id"])] as Dictionary)["at"]
		for o_v: Variant in sitters.keys():
			if o_v != m and str((sitters[o_v] as Dictionary)["state"]) == "sat":
				var oat: Vector3 = ((seats.get("by_id") as Dictionary)[str((sitters[o_v] as Dictionary)["id"])] as Dictionary)["at"]
				if oat.distance_to(at) < 1.6:
					_swap(m, rec, "social")
					return


func _swap(_m: Node3D, rec: Dictionary, purpose: String) -> void:
	if str(rec["purpose"]) == purpose:
		return
	rec["from"] = str(seats.call("clip_at", str(rec["id"]), str(rec["purpose"])))
	rec["purpose"] = purpose
	rec["swap"] = 0.0


## up: on her feet before the seat, the seat given back, and off where she was sent (or to the next seat)
func _up(m: Node3D, rec: Dictionary) -> void:
	sitters.erase(m)
	var id := str(rec["id"])
	var spot: Vector3 = seats.call("stand_spot", id)
	if not rec.has("next") or str((rec["next"] as Dictionary).get("id", "")) != id:
		if str(((seats.get("by_id") as Dictionary)[id] as Dictionary)["by"]) == _who(m):
			seats.call("release", _who(m))
	m.set("pose_by", Callable())
	m.set("slaved", false)
	m.position = spot
	var fig := m.get("fig") as KCharFigure
	if fig != null:
		fig.looping = "idle"
		fig.play("idle")
		fig.seat_h = NAN
	m.set("activity", "Idle")
	if rec.has("next"):
		var nx: Dictionary = rec["next"]
		var sid := str(nx["id"])
		m.call("go_to", nx["route"] as Array, {"do": "hook", "id": str(thing_by_seat.get(sid, "")), "yaw": float(seats.call("facing", sid))})


## each frame: those on their way whose order was taken back (sent elsewhere) let their seat go; one walked by hand
## (`manual_vel`, the host's walking input) who steps off gets up
func step(dt: float, manual_vel: Vector3 = Vector3.ZERO) -> void:
	if manual_vel.length() > 0.2:
		for m_v: Variant in sitters.keys():
			if bool((m_v as Node3D).get("manual")):
				stand(m_v as Node3D)
	for m_v: Variant in going.keys():
		var m: Node3D = m_v
		if not is_instance_valid(m):
			going.erase(m_v)
			continue
		var g: Dictionary = going[m]
		g["age"] = float(g.get("age", 0.0)) + dt
		if float(g["age"]) < 0.25:
			continue                         # (one walked by hand arrives a frame late)
		var th: Dictionary = m.get("then")
		if (m.get("path") as Array).is_empty() and th.is_empty() and not sitters.has(m):
			# (no longer going there: another order took her)
			going.erase(m)
			if seats.call("seat_of", _who(m)) == str(g["id"]):
				seats.call("release", _who(m))
		elif not th.is_empty() and str(th.get("id", "")) != str(thing_by_seat.get(str(g["id"]), "")) and not sitters.has(m):
			going.erase(m)
			if seats.call("seat_of", _who(m)) == str(g["id"]):
				seats.call("release", _who(m))
