extends Node
## The fallen and the taken (krator/party's side of what is done with those who go down). One who is put out of a fight
## is dead, or out cold (KCombatStats: bled out, or a vital part cut to well past nothing, is dead; a vital part just
## past nothing is senseless, and comes to after a while). Either can be picked up and carried: one carrier takes a body
## over the shoulder (a body rides on the frame, not in the arms: CARRY_EASE of what she lifts), two between them (the
## rear under the arms, the front under the knees). The carrying is the party's haul (KParty.hauls): the selected are
## sent with the mouse as with any load, and NPCs carry by the same means (npc_carry).
## One out cold who is not the party's can be made a captive: carried to a restraint (a prisoner pole, a cage or a
## cell, add_restraint) and tied or locked in. A captive comes to bound; then he can be questioned (gently, or with
## threats: what he knows, a fact at a time as his will gives), held for ransom (word sent; his people's messenger comes
## with silver, and they go), offered a place (recruited: he joins the party, if his will is low and his grudge not
## too deep), or let go. Unbound, one who comes to gets up and runs (a party member gets up and is hers again).
##   var cap := KCaptives.new(); add_child(cap); cap.setup(party, combat, law)
##   cap.add_restraint("pole", Vector3(...), yaw)         # and "cage", "cell"
##   cap.step(dt)                                         # after the party, the fight and the law
## Hosts: `exit_at` is where those who leave walk off to (then `gone` is emitted and they are freed); `time_scale` the
## world's seconds to a second here; `intel` a Callable(rec) -> Array[String] of what a captive knows.

const KInventory := preload("res://krator/items/kinventory.gd")
const KItems := preload("res://krator/items/kitems.gd")
const Member := preload("res://krator/party/kparty_member.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")

const WAKE_S := Vector2(45.0, 110.0)      # seconds out cold, before one comes to (each body its own, between these)
const CARRY_EASE := 1.3                   # one carrier, a body over the shoulder: this much more than she lifts as a load
const BODY_KG := Vector2(58.0, 92.0)      # a body's weight, by its build (and what it wears on top)
const RANSOM_S := 40.0                    # seconds from word sent to the messenger at the gate
const RANSOM_ITEM := "silver"             # what a ransom is paid in (KItems goods: a hundredth of a kilo each)
const VITAL := ["head", "chest", "stomach"]
const HAND_M := 2.4                       # walked by hand: a body this near is picked up, a restraint this far past its reach dealt with
const KNEEL_CLIP := "guari_captive_kneel_bound"
const SIT_CLIP := "sit_floor"
const GETUP_CLIP := "ual_get_up"
## one out cold at a restraint (_slump), in degrees below level or below his chest's front. Taken from the skin of the man's
## and the woman's body: with the face lower than about 55 below the chest's front the chin goes into the chest
const SLUMP_CHEST := 15.0                 # the chest's front, below level, at least (the sitting clip leans him back)
const SLUMP_NECK := 10.0                  # from the neck to the head, below level
const SLUMP_FACE := 45.0                  # the face, below the chest's front: the chin on the chest
## a restraint's places: where each captive is held, in its own frame (+Z its front), and how he is held there
const KINDS := {
	"pole": {"label": "prisoner pole", "places": [Vector3(0.0, 0.0, 0.42)], "hold": "kneel", "r": 0.75, "h": 0.7, "verb": "Tie %s to the pole"},
	"cage": {"label": "cage", "places": [Vector3(0.0, 0.08, -0.15)], "hold": "sit", "r": 0.95, "h": 0.8, "verb": "Lock %s in the cage"},
	"cell": {"label": "cell", "places": [Vector3(-0.9, 0.06, -0.65), Vector3(0.0, 0.06, -0.7), Vector3(0.9, 0.06, -0.65)], "hold": "sit", "r": 1.5, "h": 1.0, "verb": "Lock %s in the cell"},
}

signal said(text: String)
signal captive_opened(rec: Dictionary, by: Node3D)
signal woke(m: Node3D)
signal gone(m: Node3D)

var party: Node3D = null
var combat: Node = null
var law: Node = null
var exit_at := Vector3(0.0, 0.0, 30.0)
var time_scale := 1.0
var intel: Callable = Callable()
var allies_take_captives := true          # an allied NPC, the fight over, carries the out-cold foes to a free place
var party_takes_captives := false         # ... and so do the party's own not walked by hand (a host where no one gives them orders)
var recruit_fn: Callable = Callable()     # (m) -> Node3D: a host's own making of a recruit into a party member (else KParty.adopt)
var t := 0.0
var fallen: Dictionary = {}               # member -> {m, as ("dead" | "out"), t_down, wake_at, thing, lying: {bones, xf}}
var restraints: Dictionary = {}           # thing id -> {id, kind, node, at, yaw, held: [member or null per place]}
var captives: Dictionary = {}             # member -> record (see _bind)
var carries: Dictionary = {}              # body thing id -> {m, mode ("shoulder" | "pair"), to (restraint id or ""), lifted}
var walkers: Array = []                   # [{m, path, then}]: those walked here (no one else steps them)
var _wired: Dictionary = {}               # NPC carriers whose arrival is wired to the party


func setup(p_party: Node3D, p_combat: Node, p_law: Node = null) -> void:
	party = p_party
	combat = p_combat
	law = p_law
	name = "Captives"
	if not KItems.has_item(RANSOM_ITEM):
		KItems.register_goods({RANSOM_ITEM: {"label": "Silver", "unit_kg": 0.01, "stack": 2000}})
	set_combat(p_combat)
	party.set("body_hooks", {"order": Callable(self, "carry_order"), "text": Callable(self, "carry_text")})
	var hooks: Dictionary = party.get("kind_hooks")
	hooks["restraint"] = {"order": Callable(self, "restraint_order"), "text": Callable(self, "restraint_text"), "arrive": Callable(self, "_arrive_restraint")}
	party.connect("thing_changed", _on_thing_changed)


## the fight followed (a host whose fights come and go, Esper's raids: each new one given here, null before it is freed)
func set_combat(c: Node) -> void:
	if combat != null and is_instance_valid(combat) and c != combat:
		# (the fallen out of the old one's hands first: its ragdolls stopped, each pose kept as it lies)
		for m_v: Variant in fallen.keys():
			if is_instance_valid(m_v):
				_take_from_fight(m_v as Node3D)
	if combat != null and is_instance_valid(combat):
		if combat.get("keeper") == self:
			combat.set("keeper", null)
		if combat.is_connected("fighter_down", _on_down):
			combat.disconnect("fighter_down", _on_down)
		if combat.is_connected("fight_over", _on_fight_over):
			combat.disconnect("fight_over", _on_fight_over)
	combat = c
	if combat != null:
		combat.set("keeper", self)            # (once a fight is over, the knocked out come to on our clock, not the fight's)
		combat.connect("fighter_down", _on_down)
		combat.connect("fight_over", _on_fight_over)


static func h01(a: String, b: String, k: int = 0) -> float:
	return float(absi(hash("%s|%s|%d" % [a, b, k])) % 100000) / 100000.0


func now_min() -> float:
	return t / 60.0


# ---------------------------------------------------------------------------
# the fallen: dead, or out cold
# ---------------------------------------------------------------------------

## dead or senseless, by the harm done: bled out, a vital part severed or cut to half its strength past nothing, is
## dead; just past nothing is out cold; between, a coin of the body's own
static func dies(stats: Object, who: String) -> bool:
	if stats == null:
		return true
	if float(stats.get("blood_pool")) <= 0.0:
		return true
	var limbs: Dictionary = stats.get("limbs")
	var worst := 1.0
	for v: String in VITAL:
		if not limbs.has(v):
			continue
		var l: Dictionary = limbs[v]
		if bool(l.get("severed", false)):
			return true
		worst = minf(worst, float(l["hp"]) / maxf(1.0, float(l["max_hp"])))
	if worst <= -0.5:
		return true
	if worst <= -0.2:
		return h01(who, "dies") < 0.5
	return false


func _on_down(m: Node3D, _by: Node3D, _zone: String) -> void:
	if m == null or fallen.has(m):
		return
	var f: Dictionary = combat.call("fighter", m)
	var dead := dies(f.get("stats") as Object if not f.is_empty() else null, str(m.get("who")))
	var who := str(m.get("who"))
	m.set_meta("down_as", "dead" if dead else "out")
	fallen[m] = {"m": m, "as": "dead" if dead else "out", "t_down": t, "wake_at": t + lerpf(WAKE_S.x, WAKE_S.y, h01(who, "wake")), "thing": ""}
	if not dead:
		said.emit("%s is out cold" % who)


## the thing that is this body (made here for one the law makes none of: the party's own)
func body_thing(m: Node3D) -> String:
	var things: Dictionary = party.get("things")
	for id: String in things:
		if (things[id] as Dictionary).get("body_of") == m:
			return id
	if not fallen.has(m):
		return ""
	var inv := KInventory.new(0.0)
	var id2: String = party.call("add_body", m, str(m.get("who")), inv)
	(things[id2] as Dictionary)["no_search"] = true
	return id2


func is_down(m: Node3D) -> bool:
	return fallen.has(m)


func is_out_cold(m: Node3D) -> bool:
	return fallen.has(m) and str((fallen[m] as Dictionary)["as"]) == "out"


## a body's weight: its build (the preset's weight morph, when it has one) and its gear
func body_kg(m: Node3D) -> float:
	var who := str(m.get("who"))
	var k := h01(who, "build")
	var pre: Variant = m.get("preset")
	if pre is Dictionary:
		var morphs: Dictionary = (pre as Dictionary).get("morphs", {})
		if morphs.has("weight"):
			k = clampf(0.5 + float(morphs["weight"]) * 0.5, 0.0, 1.0)
	var kg := lerpf(BODY_KG.x, BODY_KG.y, k)
	var inv: Variant = m.get("inv")
	if inv is RefCounted and (inv as RefCounted).has_method("gross_kg"):
		kg += float((inv as RefCounted).call("gross_kg"))
	return kg


# ---------------------------------------------------------------------------
# carrying
# ---------------------------------------------------------------------------

## the tooltip's line for a body: who can carry it, and how
func carry_text(id: String, who: Array) -> String:
	var things: Dictionary = party.get("things")
	var tb: Dictionary = things.get(id, {})
	var m: Node3D = tb.get("body_of")
	if m == null or not fallen.has(m) or who.is_empty():
		return ""
	var kg := body_kg(m)
	var state := "dead" if str((fallen[m] as Dictionary)["as"]) == "dead" else "out cold"
	var c1 := KInventory.lift_cap_kg(float((who[0] as Node3D).get("strength"))) * CARRY_EASE
	if who.size() == 1:
		if kg <= c1:
			return "Right click: carry %s over the shoulder  ·  %s, %.0f kg" % [str(m.get("who")), state, kg]
		return "%s is too heavy for %s alone (%.0f kg, %.0f over the shoulder)  ·  two can carry him" % [str(m.get("who")), str((who[0] as Node3D).get("who")), kg, c1]
	return "Right click: carry %s between two  ·  %s, %.0f kg" % [str(m.get("who")), state, kg]


## the selected sent to carry a body (KParty asks this of a right click on one): one over the shoulder if she can, else
## the first two between them
func carry_order(id: String, who: Array) -> Dictionary:
	var things: Dictionary = party.get("things")
	if not things.has(id):
		return {"ok": false, "why": "Nothing there."}
	var tb: Dictionary = things[id]
	var m: Node3D = tb.get("body_of")
	if m == null or not fallen.has(m):
		return {"ok": false, "why": "There is no one to carry."}
	if captives.has(m):
		return {"ok": false, "why": "%s is held: untie him first." % str(m.get("who"))}
	if who.is_empty():
		return {"ok": false, "why": "No one is selected."}
	var kg := body_kg(m)
	var carriers: Array = [who[0]]
	if KInventory.lift_cap_kg(float((who[0] as Node3D).get("strength"))) * CARRY_EASE < kg:
		if who.size() < 2:
			return {"ok": false, "why": "%s is too heavy for %s alone: %.0f kg. Send two." % [str(m.get("who")), str((who[0] as Node3D).get("who")), kg]}
		carriers = [who[0], who[1]]
	var hand := _by_hand(carriers)
	if hand != null:
		var hf: Vector3 = hand.call("feet")
		var bp: Vector3 = tb["pos"]
		if Vector2(hf.x - bp.x, hf.z - bp.z).length() > HAND_M:
			return {"ok": false, "why": "Go nearer %s to pick him up." % str(m.get("who"))}
	return _carry(m, id, carriers, "")


## an NPC (or two) sent to pick up a body and take it to a restraint (`to`, "" to carry it and wait for orders)
func npc_carry(carriers: Array, m: Node3D, to: String = "") -> Dictionary:
	var id := body_thing(m)
	if id == "":
		return {"ok": false, "why": "No body."}
	for c_v: Variant in carriers:
		var c: Node3D = c_v
		if not (party.get("members") as Array).has(c) and not _wired.has(c):
			c.connect("arrived", Callable(party, "_on_arrived"))
			_wired[c] = true
	return _carry(m, id, carriers, to)


func _carry(m: Node3D, id: String, carriers: Array, to: String) -> Dictionary:
	var things: Dictionary = party.get("things")
	var tb: Dictionary = things[id]
	var kg := body_kg(m)
	var mode := "shoulder" if carriers.size() == 1 else "pair"
	# the body made a load for the party's haul: a stand-in node it walks (the body is put where the carriers have it)
	var proxy := Node3D.new()
	proxy.name = "Load_" + id
	party.add_child(proxy)
	var hips := _bone_world(m, "Hips")
	var head := _bone_world(m, "Head")
	var at: Vector3 = hips if not is_nan(hips.x) else (tb["pos"] as Vector3)
	at.y = float((party.get("ground_y") as Callable).call(at.x, at.z))
	var axis := Vector3(head.x - hips.x, 0.0, head.z - hips.z) if not is_nan(head.x) else Vector3.FORWARD
	# (the load lies with its long side across its own x: turned so that its x is the body's length, the head at -x)
	var yaw := atan2(-axis.x, -axis.z) - PI * 0.5
	proxy.position = at
	proxy.rotation.y = yaw
	tb.merge({"kind": "haul", "node": proxy, "pos": at, "yaw": yaw, "fixed": false, "half": Vector3(0.9, 0.3, 0.3), "mass_kg": kg, "tare_kg": kg,
		"ease": CARRY_EASE, "store_inv": tb.get("inv")}, true)
	tb.erase("inv")
	var res: Dictionary = party.call("order_interact", id, carriers, true)
	if not bool(res.get("ok", false)):
		_unmake_load(id)
		return res
	carries[id] = {"m": m, "mode": mode, "to": to, "lifted": false, "proxy": proxy}
	var h := _haul(id)
	if mode == "shoulder" and not h.is_empty():
		# one carrier stands at the body's middle to take it up, not at its end
		(h["offsets"] as Array)[0] = Vector3(0.0, 0.0, -0.45)
		var c: Node3D = carriers[0]
		var stand: Vector3 = at + Basis(Vector3.UP, float(h["yaw"])) * Vector3(0.0, 0.0, -0.45)
		c.call("go_to", [stand], {"do": "grip", "id": id, "yaw": float(h["yaw"])})
	for c_v: Variant in carriers:
		(c_v as Node3D).set("activity", "Going to pick up %s" % str(m.get("who")))
	return {"ok": true, "why": ""}


func _haul(id: String) -> Dictionary:
	for h_v: Variant in party.get("hauls") as Array:
		if str((h_v as Dictionary)["thing"]) == id:
			return h_v
	return {}


## the load's stand-in gone: the body is a body to search again where it lies
func _unmake_load(id: String) -> void:
	var things: Dictionary = party.get("things")
	if not things.has(id):
		return
	var tb: Dictionary = things[id]
	var proxy: Node3D = tb.get("node")
	tb["kind"] = "store"
	tb["node"] = null
	tb["fixed"] = true
	if tb.has("store_inv"):
		tb["inv"] = tb["store_inv"]
		tb.erase("store_inv")
	if proxy != null and is_instance_valid(proxy):
		proxy.queue_free()


## the party's haul of a body ended (put down, or let go): it is laid where they were
func _on_thing_changed(id: String) -> void:
	if not carries.has(id):
		return
	var c: Dictionary = carries[id]
	var things: Dictionary = party.get("things")
	var tb: Dictionary = things.get(id, {})
	if tb.is_empty() or bool(tb.get("carried", false)) or not _haul(id).is_empty():
		return
	var m: Node3D = c["m"]
	var to := str(c.get("to", ""))
	var at: Vector3 = tb["pos"]
	carries.erase(id)
	_unmake_load(id)
	if bool(c["lifted"]):
		if to != "" and restraints.has(to) and _near_restraint(at, to):
			if not bind(m, to):
				_lay(m, at, float(tb.get("yaw", 0.0)))
		else:
			_lay(m, at, float(tb.get("yaw", 0.0)))


func _near_restraint(at: Vector3, rid: String) -> bool:
	var r: Dictionary = restraints[rid]
	return Vector2(at.x - (r["at"] as Vector3).x, at.z - (r["at"] as Vector3).z).length() < float((KINDS[str(r["kind"])] as Dictionary)["r"]) + 2.2


## the body put down where it is: as it lay when it was taken up, turned the way it was carried
func _lay(m: Node3D, at: Vector3, yaw: float) -> void:
	var fr: Dictionary = fallen.get(m, {})
	var fig := m.get("fig") as KCharFigure
	m.set("pose_by", Callable(self, "_pose_still"))
	if fig == null or fig.skeleton == null:
		return
	var lying: Dictionary = fr.get("lying", {})
	var sk := fig.skeleton
	if lying.has("bones"):
		_set_pose(sk, lying["bones"] as Array)
		var xf: Transform3D = lying["xf"]
		var turn := yaw - float(lying["yaw"])
		m.global_transform = Transform3D(Basis(Vector3.UP, turn) * xf.basis, xf.origin)
	else:
		sk.reset_bone_poses()
		_still_clip(fig, "knock_down", 1.0)
		m.global_transform = Transform3D(Basis(Vector3.UP, yaw) * body_axes(m).inverse(), at)
	# the hips over the spot, the body on the ground
	var hips := _bone_world(m, "Hips")
	var gy := float((party.get("ground_y") as Callable).call(at.x, at.z))
	if not is_nan(hips.x):
		var lift := float(lying.get("hips_up", 0.18))
		m.global_position += Vector3(at.x - hips.x, gy + lift - hips.y, at.z - hips.z)
	_sync_thing(m)


# ---------------------------------------------------------------------------
# restraints
# ---------------------------------------------------------------------------

## a prisoner pole, a cage or a cell stood at `at` facing `yaw` (its front: where the captive faces out). -> its id
func add_restraint(kind: String, at: Vector3, yaw: float = 0.0, node: Node3D = null) -> String:
	if not KINDS.has(kind):
		return ""
	var spec: Dictionary = KINDS[kind]
	if node == null:
		node = make_restraint(kind)
	var id: String = party.call("_new_id", kind)
	party.call("_seat", node, at, yaw)
	node.name = id
	var held: Array = []
	held.resize((spec["places"] as Array).size())
	(party.get("things") as Dictionary)[id] = {"id": id, "kind": "restraint", "node": node, "pos": node.position, "yaw": yaw, "h": float(spec["h"]), "r": float(spec["r"]),
		"label": str(spec["label"]), "rkind": kind}
	restraints[id] = {"id": id, "kind": kind, "node": node, "at": node.position, "yaw": yaw, "held": held}
	return id


func free_place(rid: String) -> int:
	var held: Array = (restraints[rid] as Dictionary)["held"]
	for i in range(held.size()):
		if held[i] == null:
			return i
	return -1


## the nearest restraint with a free place (or "")
func nearest_free(at: Vector3) -> String:
	var best := ""
	var bd := 1e9
	for rid: String in restraints:
		if free_place(rid) < 0:
			continue
		var d := ((restraints[rid] as Dictionary)["at"] as Vector3).distance_to(at)
		if d < bd:
			bd = d
			best = rid
	return best


func restraint_text(id: String, who: Array) -> String:
	var r: Dictionary = restraints.get(id, {})
	if r.is_empty():
		return ""
	var spec: Dictionary = KINDS[str(r["kind"])]
	var carried := _carried_by(who)
	var lines := PackedStringArray()
	if carried != null:
		if free_place(id) < 0:
			lines.append("The %s is full" % str(spec["label"]))
		elif not is_out_cold(carried):
			lines.append("%s is dead: the dead are not held" % str(carried.get("who")))
		else:
			lines.append(str(spec["verb"]) % str(carried.get("who")))
	var names := PackedStringArray()
	for h_v: Variant in r["held"] as Array:
		if h_v != null:
			var rec: Dictionary = captives.get(h_v, {})
			names.append("%s (%s)" % [str((h_v as Node3D).get("who")), "awake" if bool(rec.get("awake", false)) else "out cold"])
	if not names.is_empty():
		lines.append("%s: %s  ·  left click to deal with %s" % [str(spec["label"]).capitalize(), ", ".join(names), "him" if names.size() == 1 else "them"])
	elif carried == null:
		lines.append("An empty %s" % str(spec["label"]))
	return "\n".join(lines)


## who of these has a body in hand (or null)
func _carried_by(who: Array) -> Node3D:
	for id: String in carries:
		var h := _haul(id)
		if h.is_empty():
			continue
		for m_v: Variant in who:
			if (h["members"] as Array).has(m_v):
				return (carries[id] as Dictionary)["m"]
	return null


## the selected sent to a restraint: with a body in hand, to put it there; else the first goes to deal with who is held
func restraint_order(id: String, who: Array, _haul_flag: bool) -> Dictionary:
	var r: Dictionary = restraints.get(id, {})
	if r.is_empty() or who.is_empty():
		return {"ok": false, "why": "No one is selected."}
	var body := _carried_by(who)
	if body != null:
		if not is_out_cold(body):
			return {"ok": false, "why": "%s is dead: the dead are not held." % str(body.get("who"))}
		if free_place(id) < 0:
			return {"ok": false, "why": "The %s is full." % str((KINDS[str(r["kind"])] as Dictionary)["label"])}
		var bid := body_thing(body)
		var h := _haul(bid)
		var hand := _by_hand(h["members"] as Array)
		if hand != null and not _within_hand(hand, id):
			return {"ok": false, "why": "Carry %s nearer the %s." % [str(body.get("who")), str((KINDS[str(r["kind"])] as Dictionary)["label"])]}
		(carries[bid] as Dictionary)["to"] = id
		h["path"] = [_stand_at(id, free_place(id))]
		return {"ok": true, "why": ""}
	var m: Node3D = who[0]
	if bool(m.get("manual")):
		# (walked by hand: dealt with from where she stands, if she is near enough)
		if not _within_hand(m, id):
			return {"ok": false, "why": "Go nearer the %s." % str((KINDS[str(r["kind"])] as Dictionary)["label"])}
		_arrive_restraint(m, id)
		return {"ok": true, "why": ""}
	var stand := _stand_at(id, 0) + Basis(Vector3.UP, float(r["yaw"])) * Vector3(0.0, 0.0, 1.1)
	m.call("go_to", [stand], {"do": "hook", "id": id, "yaw": float(r["yaw"]) + PI})
	m.set("activity", "Going to the %s" % str((KINDS[str(r["kind"])] as Dictionary)["label"]))
	return {"ok": true, "why": ""}


## the one of these walked by hand (the player, first person), or null
static func _by_hand(who: Array) -> Node3D:
	for m_v: Variant in who:
		if bool((m_v as Node3D).get("manual")):
			return m_v
	return null


## one walked by hand near enough to a restraint to deal with it where she stands
func _within_hand(m: Node3D, rid: String) -> bool:
	var r: Dictionary = restraints[rid]
	var f: Vector3 = m.call("feet")
	return Vector2(f.x - (r["at"] as Vector3).x, f.z - (r["at"] as Vector3).z).length() <= float((KINDS[str(r["kind"])] as Dictionary)["r"]) + HAND_M


## where a carrier stops to put a captive in place i: before it
func _stand_at(rid: String, i: int) -> Vector3:
	var r: Dictionary = restraints[rid]
	var place: Vector3 = ((KINDS[str(r["kind"])] as Dictionary)["places"] as Array)[maxi(0, i)]
	var b := Basis(Vector3.UP, float(r["yaw"]))
	var front := 1.0 if str(r["kind"]) == "pole" else 1.7
	return (r["at"] as Vector3) + b * Vector3(place.x, 0.0, maxf(place.z, 0.0) + front)


func _arrive_restraint(m: Node3D, id: String) -> void:
	var r: Dictionary = restraints.get(id, {})
	for h_v: Variant in r.get("held", []) as Array:
		if h_v != null:
			m.set("activity", "At the %s" % str((KINDS[str(r["kind"])] as Dictionary)["label"]))
			captive_opened.emit(captives[h_v], m)
			return
	said.emit("No one is held there")


## one out cold made a captive in a restraint's free place: tied to the pole, or locked in. -> false if he cannot be
func bind(m: Node3D, rid: String) -> bool:
	if not restraints.has(rid) or not is_out_cold(m) or captives.has(m) or (party.get("members") as Array).has(m):
		return false
	if carries.has(_thing_of(m)) and not _haul(_thing_of(m)).is_empty():
		return false                              # (one in someone's arms is put in by them)
	var i := free_place(rid)
	if i < 0:
		return false
	var r: Dictionary = restraints[rid]
	(r["held"] as Array)[i] = m
	var who := str(m.get("who"))
	var skill := float(m.get_meta("skill", 0.6))
	var rec := {
		"m": m, "who": who, "faction": _faction(m), "restraint": rid, "place": i, "awake": false,
		"will": clampf(40.0 + 50.0 * skill + 10.0 * h01(who, "will"), 20.0, 100.0), "fear": 0.0, "grudge": 0.0,
		"told": [], "ransom": {"state": "", "amount": ransom_value(m), "due": 0.0}, "asked": 0,
	}
	captives[m] = rec
	_take_from_fight(m)
	_hold_pose(rec)
	var things: Dictionary = party.get("things")
	var bid := body_thing(m)
	if things.has(bid):
		(things[bid] as Dictionary)["nopick"] = true          # (the captive is dealt with at the restraint)
	said.emit("%s: %s" % [str((KINDS[str(r["kind"])] as Dictionary)["verb"]) % who, "out cold still" if not bool(rec["awake"]) else "awake"])
	return true


func _faction(m: Node3D) -> String:
	var f := str(law.call("faction_of", m)) if law != null else str(m.get_meta("faction", ""))
	return f if f != "" else str(m.get_meta("band", ""))


## a people's name as it is said ("fellgang": the law's, or the band's own words)
func people_name(fac: String) -> String:
	if law != null:
		return str(law.call("people_name", fac))
	return fac.capitalize()


## what his people would pay for him: more for the skilled and the well armed
func ransom_value(m: Node3D) -> int:
	var skill := float(m.get_meta("skill", 0.6))
	var gear := 0.0
	var inv: Variant = m.get("inv")
	if inv is RefCounted and (inv as RefCounted).has_method("gross_kg"):
		gear = float((inv as RefCounted).call("gross_kg"))
	return int(round((60.0 + 240.0 * skill + gear * 4.0) / 10.0)) * 10


## a captive posed as he is held: kneeling bound at the pole, sitting in a cage or cell; slumped while out cold
func _hold_pose(rec: Dictionary) -> void:
	var m: Node3D = rec["m"]
	var r: Dictionary = restraints[str(rec["restraint"])]
	var spec: Dictionary = KINDS[str(r["kind"])]
	var place: Vector3 = (spec["places"] as Array)[int(rec["place"])]
	var b := Basis(Vector3.UP, float(r["yaw"]))
	var at: Vector3 = (r["at"] as Vector3) + b * place
	at.y = float((party.get("ground_y") as Callable).call(at.x, at.z)) + place.y
	m.set("slaved", true)
	m.set("yaw", float(r["yaw"]))
	m.global_transform = Transform3D(b * body_axes(m).inverse(), at)
	m.set("pose_by", Callable(self, "_pose_captive"))
	var fig := m.get("fig") as KCharFigure
	if fig == null or fig.skeleton == null:
		return
	fig.skeleton.reset_bone_poses()
	fig.hold({})
	var clip := KNEEL_CLIP if str(spec["hold"]) == "kneel" else SIT_CLIP
	if not fig.player.has_animation(clip):
		clip = "kneel" if str(spec["hold"]) == "kneel" and fig.player.has_animation("kneel") else ("sit_crosslegged" if fig.player.has_animation("sit_crosslegged") else "idle")
	rec["clip"] = clip
	if bool(rec["awake"]):
		fig.play(clip)
		fig.looping = clip
	else:
		_slump(fig, clip)


## a captive's figure, each frame: awake, his held clip plays; out cold, he is still
func _pose_captive(m: Node3D, _vel: Vector3, dt: float) -> bool:
	var rec: Dictionary = captives.get(m, {})
	var fig := m.get("fig") as KCharFigure
	if not rec.is_empty() and bool(rec["awake"]) and fig != null:
		if fig._clip != str(rec.get("clip", "")):
			fig.play(str(rec["clip"]))
			fig.looping = str(rec["clip"])
		fig._process(clampf(dt, 0.0, 0.05))
	return true


## a body's figure, each frame: left as it is (it is posed where it is carried or laid)
func _pose_still(_m: Node3D, _vel: Vector3, _dt: float) -> bool:
	return true


## out of the fight's hands for good: its brain, its ragdoll, its stepping
func _take_from_fight(m: Node3D) -> void:
	if combat == null:
		return
	var rds: Dictionary = combat.get("ragdolls")
	var fig := m.get("fig") as KCharFigure
	if rds.has(m):
		# (a ragdoll's stop puts the bones back at rest: the pose it left is kept)
		var keep: Array = _get_pose(fig.skeleton) if fig != null and fig.skeleton != null else []
		(rds[m] as Object).call("stop")
		rds.erase(m)
		if not keep.is_empty():
			_set_pose(fig.skeleton, keep)
	if not (combat.call("fighter", m) as Dictionary).is_empty():
		combat.call("discharge", m)
	(combat.get("bodies") as Array).erase(m)
	(combat.get("foes") as Array).erase(m)
	if m.has_node("FoeRing"):
		(m.get_node("FoeRing") as Node3D).visible = false


# ---------------------------------------------------------------------------
# dealing with a captive
# ---------------------------------------------------------------------------

## what a captive knows: the host's (intel), else what the world here can tell of his people: how many of them are about,
## what of theirs is near and where, who of them stood with him
func facts(rec: Dictionary) -> Array:
	if intel.is_valid():
		return intel.call(rec)
	var out: Array = []
	var fac := str(rec["faction"])
	var m: Node3D = rec["m"]
	var standing_n := 0
	if combat != null:
		for f_v: Variant in combat.get("fighters") as Array:
			var f: Dictionary = f_v
			var o: Node3D = f["member"]
			if o != m and _faction(o) == fac and not (f["ai"] as KCombatAI).out:
				standing_n += 1
	out.append("%d more of the %s are about" % [standing_n, people_name(fac)] if standing_n > 0 else "None of the %s are left about here" % people_name(fac))
	if law != null:
		var owned: Array = []
		for id: String in party.get("things") as Dictionary:
			var th: Dictionary = (party.get("things") as Dictionary)[id]
			if str(th.get("owner", "")) == fac and not th.has("body_of"):
				owned.append(th)
		for th_v: Variant in owned:
			var th2: Dictionary = th_v
			var p: Vector3 = th2["pos"]
			out.append("The %s's %s, at %.0f, %.0f" % [people_name(fac), str(th2["label"]).to_lower(), p.x, p.z])
	var ransom: Dictionary = rec["ransom"]
	out.append("His people would pay %d silver for him" % int(ransom["amount"]))
	return out


## questioned (harsh: with threats). His will gives a little each time, more to threats (which leave fear, and a grudge);
## as it gives he tells what he knows, a fact at a time. -> {ok, said: [lines]}
func question(m: Node3D, by: Node3D, harsh: bool = false) -> Dictionary:
	var rec: Dictionary = captives.get(m, {})
	if rec.is_empty():
		return {"ok": false, "said": ["No one is held."]}
	if not bool(rec["awake"]):
		return {"ok": false, "said": ["%s is out cold." % str(rec["who"])]}
	var k := int(rec["asked"])
	rec["asked"] = k + 1
	var by_s := float(by.get_meta("skill", 0.7)) if by != null else 0.7
	var give := (12.0 + 10.0 * h01(str(rec["who"]), "q", k)) * (0.8 + 0.4 * by_s)
	if harsh:
		give = 26.0 + 12.0 * h01(str(rec["who"]), "t", k)
		rec["fear"] = minf(100.0, float(rec["fear"]) + 22.0)
		rec["grudge"] = minf(100.0, float(rec["grudge"]) + 16.0)
	rec["will"] = maxf(0.0, float(rec["will"]) - give)
	var all := facts(rec)
	var w := float(rec["will"])
	var n := 0 if w >= 55.0 else (1 if w >= 30.0 else (2 if w >= 10.0 else all.size()))
	var told: Array = rec["told"]
	var lines: Array = []
	for f_v: Variant in all:
		if told.size() >= n:
			break
		if not told.has(f_v):
			told.append(f_v)
			lines.append(str(f_v))
	if lines.is_empty():
		lines.append("%s says nothing" % str(rec["who"]) if told.is_empty() else "%s has nothing more to tell" % str(rec["who"]) if told.size() >= all.size() else "%s will not say more yet" % str(rec["who"]))
	for l: Variant in lines:
		said.emit("%s: %s" % [str(rec["who"]), str(l)])
	return {"ok": true, "said": lines}


## word sent to his people: they will pay, unless they are at war with the party. The messenger comes later
func ask_ransom(m: Node3D, by: Node3D) -> Dictionary:
	var rec: Dictionary = captives.get(m, {})
	if rec.is_empty():
		return {"ok": false, "why": "No one is held."}
	var rs: Dictionary = rec["ransom"]
	if str(rs["state"]) != "":
		return {"ok": false, "why": "Word has gone already."}
	if not bool(rec["awake"]):
		return {"ok": false, "why": "%s is out cold: he cannot say who to send to." % str(rec["who"])}
	var fac := str(rec["faction"])
	if law != null and float(law.call("standing", fac)) <= float(law.get("HOSTILE_AT")):
		rs["state"] = "refused"
		said.emit("The %s will pay nothing to the party: they would rather come for him" % people_name(fac))
		return {"ok": false, "why": "They will not pay."}
	rs["state"] = "sent"
	rs["due"] = t + RANSOM_S
	rs["to"] = by
	said.emit("Word goes to the %s: %d silver for %s" % [people_name(fac), int(rs["amount"]), str(rec["who"])])
	return {"ok": true, "why": ""}


## offered a place in the party: he takes it if his will is low and his grudge not too deep (each refusal hardens him)
func recruit(m: Node3D, by: Node3D) -> Dictionary:
	var rec: Dictionary = captives.get(m, {})
	if rec.is_empty():
		return {"ok": false, "why": "No one is held."}
	if not bool(rec["awake"]):
		return {"ok": false, "why": "%s is out cold." % str(rec["who"])}
	var chance := recruit_chance(rec)
	var k := int(rec.get("offers", 0))
	rec["offers"] = k + 1
	if h01(str(rec["who"]), "recruit", k) < chance:
		var who := str(rec["who"])
		_untie(rec)
		m.set("pose_by", Callable())
		m.set("slaved", false)
		m.call("play_once", GETUP_CLIP, 1.6)
		fallen.erase(m)
		var bid := body_thing(m)
		if bid != "":
			party.call("remove_thing", bid)
		if law != null:
			(law.get("bodies") as Dictionary).erase(m)
		if recruit_fn.is_valid():
			recruit_fn.call(m)
		elif combat != null:
			combat.call("set_stance", m, "player")
		else:
			party.call("adopt", m)
		said.emit("%s takes the offer: %s is one of the party" % [who, who])
		return {"ok": true, "why": ""}
	rec["will"] = minf(100.0, float(rec["will"]) + 6.0)
	said.emit("%s will not turn on his own" % str(rec["who"]))
	return {"ok": false, "why": "He refuses."}


static func recruit_chance(rec: Dictionary) -> float:
	return clampf(1.0 - float(rec["will"]) / 70.0, 0.0, 1.0) * clampf(1.0 - float(rec["grudge"]) / 120.0, 0.0, 1.0)


## let go: untied, he walks off
func release(m: Node3D) -> Dictionary:
	var rec: Dictionary = captives.get(m, {})
	if rec.is_empty():
		return {"ok": false, "why": "No one is held."}
	_untie(rec)
	if not bool(rec["awake"]):
		_lay(m, m.global_position, float(m.get("yaw")))
		fallen[m]["wake_at"] = t             # (he comes to now, and goes)
		said.emit("%s is untied, out cold still" % str(rec["who"]))
		return {"ok": true, "why": ""}
	said.emit("%s is let go" % str(rec["who"]))
	_walk_off(m)
	return {"ok": true, "why": ""}


func _untie(rec: Dictionary) -> void:
	var m: Node3D = rec["m"]
	var r: Dictionary = restraints.get(str(rec["restraint"]), {})
	if not r.is_empty():
		(r["held"] as Array)[int(rec["place"])] = null
	captives.erase(m)
	var bid := body_thing(m)
	var things: Dictionary = party.get("things")
	if things.has(bid):
		(things[bid] as Dictionary).erase("nopick")


## one who leaves: up, and off to the exit, then gone (his body thing too)
func _walk_off(m: Node3D) -> void:
	var bid := body_thing(m) if fallen.has(m) else ""
	fallen.erase(m)
	if bid != "":
		party.call("remove_thing", bid)
	if law != null:
		(law.get("bodies") as Dictionary).erase(m)
	m.set("pose_by", Callable())
	m.set("slaved", false)
	var fig := m.get("fig") as KCharFigure
	if fig != null and fig.skeleton != null:
		fig.skeleton.reset_bone_poses()
	m.call("place", m.global_position, float(m.get("yaw")))
	m.call("play_once", GETUP_CLIP, 1.6)
	m.call("go_to", [exit_at], {})
	walkers.append({"m": m, "then": "gone", "wait": 1.6})


# ---------------------------------------------------------------------------
# the frame
# ---------------------------------------------------------------------------

func step(dt: float) -> void:
	t += dt * time_scale
	_purge()
	_step_carries()
	# (a body in someone's arms: his clothes hang to the ground as he is carried, his limbs held as he is shaped)
	for id: String in carries:
		var c: Dictionary = carries[id]
		if bool(c.get("lifted", false)) and is_instance_valid(c["m"]):
			var cf := (c["m"] as Node3D).get("fig") as KCharFigure
			if cf != null:
				cf.settle_cloth(clampf(dt, 0.0, 0.05))
	_step_wakes()
	_step_ransoms()
	_step_walkers(dt)
	for m_v: Variant in captives.keys():
		var m: Node3D = m_v
		if not (party.get("members") as Array).has(m) and not (combat != null and (combat.get("bodies") as Array).has(m)):
			m.call("step", dt)                 # (no one else steps him: his figure plays as he is held)
		_sync_thing(m)


## each body being carried: where its carriers have it, and their hands on it
func _step_carries() -> void:
	for id: String in carries.keys():
		var c: Dictionary = carries[id]
		var h := _haul(id)
		var m: Node3D = c["m"]
		if h.is_empty():
			continue
		if str(h["state"]) != "carried":
			continue
		if not bool(c["lifted"]):
			c["lifted"] = true
			_lift(m, c)
			for hm_v: Variant in h["members"] as Array:
				var hm: Node3D = hm_v
				hm.call("play_once", "pick_up", 0.8)
				hm.set("carry_walk", "walk")
				hm.set("activity", "Carrying %s" % str(m.get("who")))
			# (one sent with a place to take him to, an NPC's errand: off there once he is up)
			var to0 := str(c.get("to", ""))
			if to0 != "" and restraints.has(to0) and free_place(to0) >= 0 and (h["path"] as Array).is_empty():
				h["path"] = [_stand_at(to0, free_place(to0))]
		if str(c["mode"]) == "shoulder":
			_frame_shoulder(m, h, c)
		else:
			_frame_pair(m, h, c)
		# with a place to put him in and the carriers there: in he goes
		var to := str(c.get("to", ""))
		var things: Dictionary = party.get("things")
		var at: Vector3 = (things[id] as Dictionary)["pos"]
		if to != "" and restraints.has(to) and free_place(to) < 0:
			# (filled by another on the way: on to the nearest free place, or held in her arms till she is told)
			var alt := nearest_free(at)
			var was := str((KINDS[str((restraints[to] as Dictionary)["kind"])] as Dictionary)["label"])
			c["to"] = alt
			if alt != "":
				h["path"] = [_stand_at(alt, free_place(alt))]
				said.emit("The %s is taken: on to the %s" % [was, str((KINDS[str((restraints[alt] as Dictionary)["kind"])] as Dictionary)["label"])])
			else:
				h["path"] = []
				said.emit("The %s is taken, and there is nowhere free to hold him" % was)
			continue
		if to != "" and (h["path"] as Array).is_empty() and restraints.has(to):
			if at.distance_to(_stand_at(to, free_place(to))) < 0.9:
				party.call("put_down", id)


## taken up: the lying pose kept (to lay him down again as he was), the fight let go of him, and his shape for carrying
func _lift(m: Node3D, c: Dictionary) -> void:
	_take_from_fight(m)
	m.set("pose_by", Callable(self, "_pose_still"))
	m.set("slaved", true)
	var fig := m.get("fig") as KCharFigure
	if fig == null or fig.skeleton == null:
		return
	var sk := fig.skeleton
	var hips := _bone_world(m, "Hips")
	var fr: Dictionary = fallen.get(m, {})
	var gy := float((party.get("ground_y") as Callable).call(hips.x, hips.z)) if not is_nan(hips.x) else 0.0
	fr["lying"] = {"bones": _get_pose(sk), "xf": m.global_transform, "yaw": float(c["proxy"].rotation.y), "hips_up": clampf(hips.y - gy, 0.08, 0.4) if not is_nan(hips.x) else 0.18}
	# the shape: from his rest pose (upright and square: a clip's stance turns the hips), bent as he is carried
	sk.reset_bone_poses()
	c["shaped"] = false


## over one carrier's right shoulder: his middle on it, head and arms down her back, legs down her front, her right arm
## round his thighs
func _frame_shoulder(m: Node3D, h: Dictionary, c: Dictionary) -> void:
	var carrier: Node3D = (h["members"] as Array)[0]
	var cy := float(carrier.get("yaw"))
	var f := Vector3(sin(cy), 0.0, cos(cy))
	var right := f.cross(Vector3.UP)
	var shoulder := _bone_world(carrier, "RightArm")
	if is_nan(shoulder.x):
		shoulder = (carrier.call("feet") as Vector3) + Vector3(0.0, 1.42, 0.0) + right * 0.17
	var lift := smoothstep(0.0, 1.0, float(h.get("up", 1.0)))
	# his frame: his left to her right, his head behind her, his front down on her shoulder
	m.global_transform = Transform3D(Basis(right, -f, Vector3.DOWN) * body_axes(m).inverse(), m.global_position)
	var fig := m.get("fig") as KCharFigure
	if fig != null and fig.skeleton != null and not bool(c.get("shaped", false)):
		c["shaped"] = true
		_shape(fig.skeleton, 55.0, 55.0, 20.0, 0.95, 0.7)
	var hips := _bone_world(m, "Hips")
	var want := shoulder + Vector3.UP * 0.16 - f * 0.02
	var low: Vector3 = (party.get("things") as Dictionary)[_thing_of(m)]["pos"] if _thing_of(m) != "" else want
	want = low.lerp(want, lift) if lift < 1.0 else want
	if not is_nan(hips.x):
		m.global_position += want - hips
	# her right hand round the backs of his thighs
	var thigh := _mid(m, "RightUpLeg", "RightLeg").lerp(_mid(m, "LeftUpLeg", "LeftLeg"), 0.5)
	if not is_nan(thigh.x):
		_grip(h, 0, {"R": thigh + f * 0.06})


## between two: face up, his head toward the one behind (her hands under his arms), his knees in the front one's hands
func _frame_pair(m: Node3D, h: Dictionary, c: Dictionary) -> void:
	var yaw := float(h["yaw"])
	var f := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := f.cross(Vector3.UP)
	var things: Dictionary = party.get("things")
	var pos: Vector3 = things[_thing_of(m)]["pos"]
	var gy := float((party.get("ground_y") as Callable).call(pos.x, pos.z))
	m.global_transform = Transform3D(Basis(-right, -f, Vector3.UP) * body_axes(m).inverse(), m.global_position)
	var fig := m.get("fig") as KCharFigure
	if fig != null and fig.skeleton != null and not bool(c.get("shaped", false)):
		c["shaped"] = true
		_shape(fig.skeleton, 18.0, 35.0, 55.0, 0.9, 0.45)
	var lift := smoothstep(0.0, 1.0, float(h.get("up", 1.0)))
	var hips := _bone_world(m, "Hips")
	var want := Vector3(pos.x, gy + lerpf(0.2, 0.72, lift), pos.z) + f * 0.1
	if not is_nan(hips.x):
		m.global_position += want - hips
	var la := _bone_world(m, "LeftArm")
	var ra := _bone_world(m, "RightArm")
	var lk := _bone_world(m, "LeftLeg")
	var rk := _bone_world(m, "RightLeg")
	if not is_nan(la.x):
		_grip(h, 0, {"L": la + Vector3.DOWN * 0.08, "R": ra + Vector3.DOWN * 0.08})
	if not is_nan(lk.x) and (h["members"] as Array).size() > 1:
		_grip(h, 1, {"L": lk + Vector3.DOWN * 0.06, "R": rk + Vector3.DOWN * 0.06})


## a carrier's hands put on world points: as the haul's handholds, in its load's frame (KParty sets them each frame)
func _grip(h: Dictionary, i: int, world: Dictionary) -> void:
	var things: Dictionary = party.get("things")
	var tb: Dictionary = things.get(str(h["thing"]), {})
	if tb.is_empty():
		return
	var b := Basis(Vector3.UP, float(h["yaw"]))
	var toward := ((h["offsets"] as Array)[i] as Vector3)
	toward.y = 0.0
	toward = toward.normalized() * 0.07 if toward.length() > 0.01 else Vector3.ZERO
	var g := {}
	for side: String in world:
		g[side] = b.inverse() * ((world[side] as Vector3) - (tb["pos"] as Vector3)) - toward
	(h["grips"] as Array)[i] = g
	# (this frame too: the party gave her hands their goals before the body was moved)
	var fig: Object = ((h["members"] as Array)[i] as Node3D).get("fig")
	if fig != null:
		fig.set("hands_on", world)


func _thing_of(m: Node3D) -> String:
	for id: String in carries:
		if (carries[id] as Dictionary)["m"] == m:
			return id
	return body_thing(m)


## the fallen and the held whose figures are gone (a host's fight freed them: Esper's raids give back all but those it
## keeps for us) dropped, and their body things with them
func _purge() -> void:
	for m_v: Variant in fallen.keys():
		if not is_instance_valid(m_v):
			var tid := str((fallen[m_v] as Dictionary).get("thing", ""))
			fallen.erase(m_v)
			if tid != "" and (party.get("things") as Dictionary).has(tid) and not carries.has(tid):
				party.call("remove_thing", tid)
	for m_v2: Variant in captives.keys():
		if not is_instance_valid(m_v2):
			captives.erase(m_v2)
	# (a body freed while in someone's arms: the carry ends, its carriers' hands empty)
	for id: String in carries.keys():
		if not is_instance_valid((carries[id] as Dictionary).get("m")):
			carries.erase(id)
			party.call("remove_thing", id)
			party.call("put_down", id)


## those out cold come to: bound, they wake where they are held; carried, they are put down first; lying free, one of
## the party gets up and is hers again, anyone else gets up and runs
func _step_wakes() -> void:
	for m_v: Variant in fallen.keys():
		var m: Node3D = m_v
		if not is_instance_valid(m):
			fallen.erase(m_v)
			continue
		var fr: Dictionary = fallen[m]
		# (the fight's own word on him, KPartyCombat's: knocked out by pain and come to in the fight, he is up; or,
		# knocked out and bled to death, dead)
		if str(fr["as"]) == "out" and not captives.has(m) and not carries.values().any(func(c): return (c as Dictionary)["m"] == m):
			if str(m.get_meta("down_as", "")) == "dead":
				fr["as"] = "dead"
			elif combat != null and not m.has_meta("down_as"):
				var cf: Dictionary = combat.call("fighter", m)
				if not cf.is_empty() and not (cf["ai"] as KCombatAI).out:
					var things: Dictionary = party.get("things")
					for id: String in things.keys():
						if (things[id] as Dictionary).get("body_of") == m:
							party.call("remove_thing", id)
					fallen.erase(m)
					continue
		if str(fr["as"]) != "out" or t < float(fr["wake_at"]):
			continue
		if combat != null and bool(combat.get("fighting")) and not captives.has(m):
			continue                              # (no one stands up into a fight still going on)
		if captives.has(m):
			var rec: Dictionary = captives[m]
			if not bool(rec["awake"]):
				rec["awake"] = true
				_hold_pose(rec)
				said.emit("%s comes to, %s" % [str(m.get("who")), "tied to the pole" if str((restraints[str(rec["restraint"])] as Dictionary)["kind"]) == "pole" else "locked in"])
				woke.emit(m)
			continue
		var id := _thing_of(m)
		if carries.has(id):
			party.call("put_down", id)
			said.emit("%s comes to and struggles free" % str(m.get("who")))
			continue
		fr["as"] = "woken"
		woke.emit(m)
		if (party.get("members") as Array).has(m):
			_rise(m)
		else:
			said.emit("%s comes to and runs" % str(m.get("who")))
			_take_from_fight(m)
			_walk_off(m)


## one of the party comes to: up, bruised, hers again
func _rise(m: Node3D) -> void:
	var bid := body_thing(m)
	fallen.erase(m)
	if bid != "":
		party.call("remove_thing", bid)
	_take_from_fight(m)
	m.set("pose_by", Callable())
	m.set("slaved", false)
	var fig := m.get("fig") as KCharFigure
	var at := _bone_world(m, "Hips")
	if fig != null and fig.skeleton != null:
		fig.skeleton.reset_bone_poses()
	m.call("place", at if not is_nan(at.x) else m.global_position, float(m.get("yaw")))
	m.call("play_once", GETUP_CLIP, 1.6)
	m.set_meta("status", ["wounded", "exhausted"])
	said.emit("%s comes to: bruised, but on her feet" % str(m.get("who")))


func _step_ransoms() -> void:
	for m_v: Variant in captives.keys():
		var rec: Dictionary = captives[m_v]
		var rs: Dictionary = rec["ransom"]
		if str(rs["state"]) == "sent" and t >= float(rs["due"]):
			rs["state"] = "coming"
			var mess := _messenger(rec)
			if mess == null:
				# (no one to send: the silver comes by other hands)
				_pay(rec, null)
				continue
			rs["messenger"] = mess
			var r: Dictionary = restraints[str(rec["restraint"])]
			mess.call("go_to", [_stand_at(str(rec["restraint"]), int(rec["place"])) + Basis(Vector3.UP, float(r["yaw"])) * Vector3(0.6, 0.0, 0.3)], {})
			walkers.append({"m": mess, "then": "pay", "rec": rec})
			said.emit("A messenger of the %s comes with the silver for %s" % [people_name(str(rec["faction"])), str(rec["who"])])


## the ransom's bearer: one of his people, in at the exit
func _messenger(rec: Dictionary) -> Node3D:
	var fac := str(rec["faction"])
	var ppl := str((rec["m"] as Node3D).get_meta("people", fac)) if is_instance_valid(rec["m"]) else fac
	var preset := PlayerAvatar.roll_random_preset(9100 + int(rec["asked"]) + absi(hash(str(rec["who"]))) % 997, ppl if ppl != "" else "jimjam", "male", "messenger_%s" % str(rec["who"]))
	if preset.is_empty():
		return null
	var m := Member.new()
	party.add_child(m)
	m.setup(preset, party.get("ground_y") as Callable)
	if m.get("fig") == null:
		m.queue_free()
		return null
	m.call("place", exit_at, PI)
	m.set_meta("faction", fac)
	return m


func _pay(rec: Dictionary, mess: Node3D) -> void:
	var rs: Dictionary = rec["ransom"]
	var to: Node3D = rs.get("to")
	if to == null or not is_instance_valid(to):
		to = party.call("leader")
	var inv: RefCounted = to.get("inv")
	inv.call("add", RANSOM_ITEM, int(rs["amount"]))
	rs["state"] = "paid"
	var m: Node3D = rec["m"]
	said.emit("%d silver paid for %s: %s goes with %s" % [int(rs["amount"]), str(rec["who"]), str(rec["who"]), "the messenger" if mess != null else "his people"])
	_untie(rec)
	_walk_off(m)
	if mess != null:
		mess.call("go_to", [exit_at], {})
		walkers.append({"m": mess, "then": "gone", "wait": 0.0})


func _step_walkers(dt: float) -> void:
	for w_v: Variant in walkers.duplicate():
		var w: Dictionary = w_v
		var m: Node3D = w["m"]
		if not is_instance_valid(m):
			walkers.erase(w)
			continue
		if float(w.get("wait", 0.0)) > 0.0:
			w["wait"] = float(w["wait"]) - dt
			m.call("step", dt)
			continue
		m.call("step", dt)
		if not (m.get("path") as Array).is_empty():
			continue
		match str(w["then"]):
			"pay":
				walkers.erase(w)
				_pay(w["rec"] as Dictionary, m)
			"gone":
				walkers.erase(w)
				gone.emit(m)
				m.queue_free()


## the fight over and won: an ally with nothing to do carries an out-cold foe to a free place
func _on_fight_over(winner: String) -> void:
	if not (allies_take_captives or party_takes_captives) or winner != "party" or combat == null:
		return
	_purge()
	var taken: Array = []
	for id: String in carries:
		taken.append((carries[id] as Dictionary)["m"])
	for f_v: Variant in combat.get("fighters") as Array:
		var f: Dictionary = f_v
		var a: Node3D = f["member"]
		var mine := party_takes_captives and (party.get("members") as Array).has(a) and not bool(a.get("manual"))
		var ally := allies_take_captives and str(combat.call("stance_of", a)) == "ally"
		if (f["ai"] as KCombatAI).out or not (ally or mine) or not _haul_of(a).is_empty():
			continue
		var best: Node3D = null
		var bd := 1e9
		for m_v: Variant in fallen:
			var m: Node3D = m_v
			if is_out_cold(m) and not captives.has(m) and not taken.has(m) and str(combat.call("stance_of", m)) == "hostile":
				var d := m.global_position.distance_to(a.global_position)
				if d < bd:
					bd = d
					best = m
		if best == null:
			break
		var rid := nearest_free(best.global_position)
		if rid == "":
			break
		if KInventory.lift_cap_kg(float(a.get("strength"))) * CARRY_EASE < body_kg(best):
			continue
		if bool(npc_carry([a], best, rid).get("ok", false)):
			taken.append(best)
			said.emit("%s carries %s off to the %s" % [str(a.get("who")), str(best.get("who")), str((KINDS[str((restraints[rid] as Dictionary)["kind"])] as Dictionary)["label"])])


func _haul_of(m: Node3D) -> Dictionary:
	for h_v: Variant in party.get("hauls") as Array:
		if ((h_v as Dictionary)["members"] as Array).has(m):
			return h_v
	return {}


## the body thing kept where the body is (to search it there)
func _sync_thing(m: Node3D) -> void:
	var id := body_thing(m) if fallen.has(m) else ""
	if id == "" or carries.has(id):
		return
	var things: Dictionary = party.get("things")
	if not things.has(id):
		return
	var hips := _bone_world(m, "Hips")
	if not is_nan(hips.x):
		(things[id] as Dictionary)["pos"] = Vector3(hips.x, float((party.get("ground_y") as Callable).call(hips.x, hips.z)), hips.z)
	var fr: Dictionary = fallen.get(m, {})
	var label := "%s (%s)" % [str(m.get("who")), "dead" if str(fr.get("as", "")) == "dead" else "out cold"]
	(things[id] as Dictionary)["label"] = label


# ---------------------------------------------------------------------------
# bones
# ---------------------------------------------------------------------------

## a body's own frame in its node's space (its left, up and front, from its bones at rest: whichever way its figure was
## built to face), measured once
func body_axes(m: Node3D) -> Basis:
	if m.has_meta("body_axes"):
		return m.get_meta("body_axes")
	var fig := m.get("fig") as KCharFigure
	var ax := Basis()
	if fig != null and fig.skeleton != null:
		var sk := fig.skeleton
		var keep := _get_pose(sk)
		sk.reset_bone_poses()
		var to_node := m.global_transform.affine_inverse()
		var lu := to_node * _bone_world(m, "LeftUpLeg")
		var ru := to_node * _bone_world(m, "RightUpLeg")
		var hp := to_node * _bone_world(m, "Hips")
		var hd := to_node * _bone_world(m, "Head")
		_set_pose(sk, keep)
		if not is_nan(lu.x) and not is_nan(hd.x):
			var l := (lu - ru).normalized()
			var u := hd - hp
			u = (u - l * u.dot(l)).normalized()
			ax = Basis(l, u, l.cross(u))
	m.set_meta("body_axes", ax)
	return ax


func _bone_world(m: Node3D, bone: String) -> Vector3:
	var fig := m.get("fig") as KCharFigure
	if fig == null or fig.skeleton == null:
		return Vector3(NAN, NAN, NAN)
	var sk := fig.skeleton
	var b := sk.find_bone(bone)
	if b < 0:
		return Vector3(NAN, NAN, NAN)
	return sk.global_transform * sk.get_bone_global_pose(b).origin


func _mid(m: Node3D, a: String, b: String) -> Vector3:
	return _bone_world(m, a).lerp(_bone_world(m, b), 0.5)


static func _get_pose(sk: Skeleton3D) -> Array:
	var out: Array = []
	for b in range(sk.get_bone_count()):
		out.append([sk.get_bone_pose_position(b), sk.get_bone_pose_rotation(b), sk.get_bone_pose_scale(b)])
	return out


static func _set_pose(sk: Skeleton3D, pose: Array) -> void:
	for b in range(mini(pose.size(), sk.get_bone_count())):
		var p: Array = pose[b]
		sk.set_bone_pose_position(b, p[0])
		sk.set_bone_pose_rotation(b, p[1])
		sk.set_bone_pose_scale(b, p[2])


## a clip's frame put on the figure and held there (`at`: how far through, 0 to 1)
static func _still_clip(fig: KCharFigure, clip: String, at: float) -> void:
	if not fig.player.has_animation(clip):
		return
	# (stopped first: play() fades from the clip before over a quarter second, and a still figure is never advanced
	# through it, so it would be left in that one, a knocked down body lying flat at the pole)
	fig.player.stop()
	fig.play(clip)
	var len := fig.player.get_animation(clip).length
	fig.player.seek(len * clampf(at, 0.0, 1.0), true)


## a bone turned about an axis of the skeleton's own space, at its joint (what hangs from it turns with it)
static func _turn(sk: Skeleton3D, bone: String, axis_s: Vector3, ang: float) -> void:
	var b := sk.find_bone(bone)
	if b < 0 or axis_s.length() < 1e-6 or absf(ang) < 1e-5:
		return
	var p := sk.get_bone_parent(b)
	var gp := sk.get_bone_global_pose(p).basis.orthonormalized() if p >= 0 else Basis()
	var g := gp * Basis(sk.get_bone_pose_rotation(b))
	var g2 := Basis(axis_s.normalized(), ang) * g
	sk.set_bone_pose_rotation(b, (gp.inverse() * g2).get_rotation_quaternion())


## a bone turned so that it points (toward its child) along `dir_s` (skeleton space), `k` of the way
static func _aim(sk: Skeleton3D, bone: String, child: String, dir_s: Vector3, k: float) -> void:
	var b := sk.find_bone(bone)
	var c := sk.find_bone(child)
	if b < 0 or c < 0:
		return
	var cur := (sk.get_bone_global_pose(c).origin - sk.get_bone_global_pose(b).origin).normalized()
	var want := cur.slerp(dir_s.normalized(), clampf(k, 0.0, 1.0))
	var axis := cur.cross(want)
	if axis.length() < 1e-5:
		return
	_turn(sk, bone, axis.normalized(), cur.angle_to(want))


## one out cold at a restraint: a frame of his held clip, his back let forward and his head down, the chin on the chest
static func _slump(fig: KCharFigure, clip: String) -> void:
	var sk := fig.skeleton
	# (his own joints: reset_bone_poses leaves the base body's, and the chin meets the chest where his own are)
	for i in range((fig.morph["t"] as Array).size()):
		sk.set_bone_pose_position(i, fig.morph["t"][i])
	_still_clip(fig, clip, 0.35)
	# (what the awake one has over the clip each frame, once: the posture, without which the man's clip has his chin in his
	# chest, and the clothes' push, which still has the legs where the fall left them)
	fig._pose_fade = KCharFigure.POSTURE_FADE
	fig._process(0.0)
	var chest := sk.find_bone("Spine2")
	if chest < 0:
		return
	var up := (sk.global_transform.basis.inverse() * Vector3.UP).normalized()
	var turned := fig._turned(chest)
	var left := turned * Vector3.RIGHT
	var front := turned * Vector3.BACK
	# his back, where the clip leans him back; his hands stay where it lays them
	var over := asin(clampf(front.dot(up), -1.0, 1.0)) + deg_to_rad(SLUMP_CHEST)
	if over > 0.0:
		var laid: Array = []
		for side: String in fig._hands():
			var arm: Array = fig.skel["hands"][side]["arm"]
			laid.append([arm, sk.get_bone_global_pose(int(arm[2]))])
		for sb: String in ["Spine", "Spine1", "Spine2"]:
			_turn(sk, sb, left, over / 3.0)
		for l_v: Variant in laid:
			var a: Array = (l_v as Array)[0]
			var hand: Transform3D = (l_v as Array)[1]
			fig._reach_arm(int(a[0]), int(a[1]), int(a[2]), hand.origin, hand.basis.get_rotation_quaternion())
		front = front.rotated(left, over)
	# his head, against his own chest however he leans. (No joint ends the head: it is turned by the way the face looks)
	_aim(sk, "Neck", "Head", left.cross(up).rotated(left, deg_to_rad(SLUMP_NECK)), 1.0)
	var face := fig.face_forward()
	var down := front.rotated(left, deg_to_rad(SLUMP_FACE))
	_turn(sk, "Head", face.cross(down), face.angle_to(down))
	# his coat as it falls in that pose (nothing steps it from here on; it still hung as he stood or lay)
	fig.drape()


## a body bent as it is carried: the spine forward by `spine_deg` (spread down it), the hips by `hips_deg` (the legs
## toward the front), the knees by `knee_deg`; then the arms let hang (`arms_k` of the way to straight down) and the
## head (`head_k`). The body's frame must be set first: down is its world's down
static func _shape(sk: Skeleton3D, spine_deg: float, hips_deg: float, knee_deg: float, arms_k: float, head_k: float) -> void:
	var lu := sk.find_bone("LeftUpLeg")
	var ru := sk.find_bone("RightUpLeg")
	var hb := sk.find_bone("Hips")
	var hd := sk.find_bone("Head")
	if lu < 0 or ru < 0 or hb < 0 or hd < 0:
		return
	var left := (sk.get_bone_global_pose(lu).origin - sk.get_bone_global_pose(ru).origin).normalized()
	var up := (sk.get_bone_global_pose(hd).origin - sk.get_bone_global_pose(hb).origin)
	up = (up - left * up.dot(left)).normalized()
	for sb: String in ["Spine", "Spine1", "Spine2"]:
		_turn(sk, sb, left, deg_to_rad(spine_deg / 3.0))
	for lb: String in ["LeftUpLeg", "RightUpLeg"]:
		_turn(sk, lb, left, -deg_to_rad(hips_deg))
	for kb: String in ["LeftLeg", "RightLeg"]:
		_turn(sk, kb, left, deg_to_rad(knee_deg))
	var down_s := (sk.global_transform.basis.inverse() * Vector3.DOWN).normalized()
	for side: String in ["Left", "Right"]:
		_aim(sk, side + "Arm", side + "ForeArm", down_s, arms_k)
		_aim(sk, side + "ForeArm", side + "Hand", down_s, arms_k)
	_aim(sk, "Neck", "Head", down_s, head_k)
	_aim(sk, "Head", "HeadTop_End", down_s, head_k * 0.6)


# ---------------------------------------------------------------------------
# the restraints' look
# ---------------------------------------------------------------------------

static func _mat(c: Color, rough: float, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


static func _box(parent: Node3D, size: Vector3, at: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = at
	mi.rotation = rot
	parent.add_child(mi)
	return mi


static func _rod(parent: Node3D, r: float, a: Vector3, b: Vector3, mat: Material, sides: int = 8) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = a.distance_to(b)
	cm.radial_segments = sides
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = mat
	parent.add_child(mi)
	var mid := (a + b) * 0.5
	var dir := (b - a).normalized()
	var axis := Vector3.UP.cross(dir)
	var basis := Basis() if axis.length() < 1e-5 else Basis(axis.normalized(), Vector3.UP.angle_to(dir))
	mi.transform = Transform3D(basis, mid)
	return mi


## a restraint's model, built here: a pole of rough timber with its rope; a cage of lashed poles; a cell of stone and iron
static func make_restraint(kind: String) -> Node3D:
	var root := Node3D.new()
	var wood := _mat(Color(0.33, 0.23, 0.14), 0.88)
	var dark := _mat(Color(0.22, 0.15, 0.09), 0.9)
	var rope := _mat(Color(0.58, 0.49, 0.32), 0.95)
	var iron := _mat(Color(0.16, 0.16, 0.17), 0.45, 0.75)
	var stone := _mat(Color(0.47, 0.44, 0.40), 0.92)
	match kind:
		"pole":
			_rod(root, 0.11, Vector3(0.0, -0.3, 0.0), Vector3(0.0, 2.25, 0.0), wood, 9)
			_rod(root, 0.135, Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.16, 0.0), dark, 9)
			for i in range(5):
				var a := float(i) * TAU / 5.0
				_box(root, Vector3(0.26, 0.12, 0.2), Vector3(cos(a) * 0.3, 0.06, sin(a) * 0.3), stone, Vector3(0.0, a, 0.1))
			# the rope wound round the pole at the captive's wrists, and its loose end
			for k in range(3):
				var y := 0.62 + 0.06 * float(k)
				var tm := TorusMesh.new()
				tm.inner_radius = 0.105
				tm.outer_radius = 0.135
				var ri := MeshInstance3D.new()
				ri.mesh = tm
				ri.material_override = rope
				ri.position = Vector3(0.0, y, 0.0)
				ri.rotation = Vector3(0.12 * float(k - 1), 0.0, 0.08)
				root.add_child(ri)
			_rod(root, 0.018, Vector3(0.12, 0.62, 0.05), Vector3(0.2, 0.05, 0.18), rope, 5)
			# an iron ring at the top, for a second rope
			var ring := MeshInstance3D.new()
			var rm := TorusMesh.new()
			rm.inner_radius = 0.05
			rm.outer_radius = 0.07
			ring.mesh = rm
			ring.material_override = iron
			ring.position = Vector3(0.0, 1.9, 0.12)
			ring.rotation = Vector3(PI * 0.5, 0.0, 0.0)
			root.add_child(ring)
		"cage":
			var w := 0.8
			var d := 0.8
			var hgt := 1.75
			# the floor of planks on two sills, and the frame
			for sx: float in [-w + 0.08, w - 0.08]:
				_box(root, Vector3(0.12, 0.1, d * 2.0), Vector3(sx, 0.05, 0.0), dark)
			for k in range(7):
				_box(root, Vector3(w * 2.0, 0.04, d * 2.0 / 7.0 - 0.02), Vector3(0.0, 0.12, -d + d * 2.0 / 7.0 * (float(k) + 0.5)), wood)
			for cx: float in [-w, w]:
				for cz: float in [-d, d]:
					_rod(root, 0.06, Vector3(cx, 0.0, cz), Vector3(cx, hgt, cz), dark, 7)
			for y: float in [0.16, hgt]:
				for cz2: float in [-d, d]:
					_rod(root, 0.045, Vector3(-w, y, cz2), Vector3(w, y, cz2), dark, 6)
				for cx2: float in [-w, w]:
					_rod(root, 0.045, Vector3(cx2, y, -d), Vector3(cx2, y, d), dark, 6)
			# the bars: on every side but the door's middle, lashed at the top
			for i in range(1, 8):
				var u := -w + w * 2.0 * float(i) / 8.0
				for cz3: float in [-d, d]:
					if cz3 > 0.0 and absf(u) < 0.3:
						continue
					_rod(root, 0.028, Vector3(u, 0.16, cz3), Vector3(u, hgt, cz3), wood, 6)
				for cx3: float in [-w, w]:
					_rod(root, 0.028, Vector3(cx3, 0.16, u), Vector3(cx3, hgt, u), wood, 6)
				_rod(root, 0.032, Vector3(u, hgt + 0.02, -d), Vector3(u, hgt + 0.02, d), wood, 6)
			# the door: a frame of bars on rope hinges, shut, with its iron hasp
			var door := Node3D.new()
			door.name = "Door"
			door.position = Vector3(-0.3, 0.0, d)
			root.add_child(door)
			for k2 in range(4):
				var u2 := 0.075 + float(k2) * 0.15
				_rod(door, 0.028, Vector3(u2, 0.18, 0.02), Vector3(u2, hgt - 0.06, 0.02), wood, 6)
			for y2: float in [0.3, 0.95, hgt - 0.12]:
				_rod(door, 0.03, Vector3(0.0, y2, 0.03), Vector3(0.6, y2, 0.03), dark, 6)
			_box(door, Vector3(0.1, 0.14, 0.05), Vector3(0.6, 0.95, 0.06), iron)
			for y3: float in [0.3, hgt - 0.12]:
				var hinge := MeshInstance3D.new()
				var htm := TorusMesh.new()
				htm.inner_radius = 0.03
				htm.outer_radius = 0.05
				hinge.mesh = htm
				hinge.material_override = rope
				hinge.position = Vector3(0.0, y3, 0.02)
				hinge.rotation = Vector3(0.0, 0.0, PI * 0.5)
				door.add_child(hinge)
		"cell":
			var cw := 1.6
			var cd := 1.1
			var ch := 2.35
			# a stone floor and three walls of coursed stone, open to the front where the bars are
			_box(root, Vector3(cw * 2.0 + 0.5, 0.12, cd * 2.0 + 0.4), Vector3(0.0, 0.0, 0.0), stone)
			for c in range(7):
				var y4 := 0.06 + 0.34 * float(c)
				var off := 0.12 if c % 2 == 0 else -0.12
				_box(root, Vector3(cw * 2.0 + 0.5, 0.33, 0.36), Vector3(off * 0.3, y4 + 0.17, -cd - 0.18), stone)
				_box(root, Vector3(0.36, 0.33, cd * 2.0 + 0.4), Vector3(-cw - 0.07, y4 + 0.17, off * 0.3), stone)
				_box(root, Vector3(0.36, 0.33, cd * 2.0 + 0.4), Vector3(cw + 0.07, y4 + 0.17, off * 0.3), stone)
			_box(root, Vector3(cw * 2.0 + 0.9, 0.22, cd * 2.0 + 0.8), Vector3(0.0, ch + 0.1, 0.0), stone)
			# the iron bars and their two rails, the door among them with its lock
			_rod(root, 0.035, Vector3(-cw, 0.1, cd), Vector3(cw, 0.1, cd), iron, 6)
			_rod(root, 0.035, Vector3(-cw, ch - 0.05, cd), Vector3(cw, ch - 0.05, cd), iron, 6)
			for i2 in range(17):
				var x2 := -cw + 0.1 + float(i2) * (cw * 2.0 - 0.2) / 16.0
				_rod(root, 0.022, Vector3(x2, 0.1, cd), Vector3(x2, ch - 0.05, cd), iron, 6)
			_rod(root, 0.03, Vector3(-cw, 1.15, cd), Vector3(cw, 1.15, cd), iron, 6)
			_box(root, Vector3(0.14, 0.2, 0.08), Vector3(0.55, 1.15, cd + 0.03), iron)
			# a bench of planks along the back wall, and straw on the floor
			_box(root, Vector3(cw * 1.7, 0.06, 0.38), Vector3(0.0, 0.42, -cd + 0.2), wood)
			for bx: float in [-cw * 0.7, 0.0, cw * 0.7]:
				_box(root, Vector3(0.08, 0.36, 0.3), Vector3(bx, 0.24, -cd + 0.2), dark)
			var straw := _mat(Color(0.66, 0.55, 0.30), 1.0)
			for s in range(14):
				var sx2 := -cw + 0.2 + h01("straw", "x", s) * (cw * 2.0 - 0.4)
				var sz2 := -cd + 0.5 + h01("straw", "z", s) * (cd * 1.4)
				_box(root, Vector3(0.3, 0.02, 0.05), Vector3(sx2, 0.065, sz2), straw, Vector3(0.0, h01("straw", "r", s) * PI, 0.0))
	return root
