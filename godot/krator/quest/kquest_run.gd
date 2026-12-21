## THE QUEST RUNTIME (2026-12-17): the hooks a place offers (core/quest/hooks/<site>.json, read by KQuestHooks) run as
## quests the player takes, works through and finishes. State is plain data keyed by the hook's id (the save: to_dict);
## the site resolves each giver and step to a place (the resolver KQuestHooks.resolve takes).
##   var Q := KQuestRun.new(KQuestHooks.load_site("pinnacle-rock"), resolver)
##   Q.accept(id)                        # at the giver (the giver's KInteractable: "Ask about: <title>")
##   Q.notify({"kind": "reach", "pos": feet, "inv": inv})   # each step: the player at its place (STEP_R m)
##   Q.target(id) -> Vector3             # where the next step is (a HUD's marker)
## A step is done where the player reaches its place; the hook's "carry: N kg of <good>" needs are checked on the step
## that delivers (any step after the first) against the actor's KInventory (amount, by the good's id); the last step done,
## the quest is done and its rewards are paid by the host's callback (on_reward: Callable(id, rewards)), so money moves
## through the host's KMoney books, never minted here. The idea is Cogito's quest system (MIT, (c) 2023 Phazorknight;
## THIRD_PARTY_NOTICES.md); no code of it is here.
class_name KQuestRun
extends RefCounted

const KQuestHooksScript := preload("res://krator/quest/kquest_hooks.gd")
const KItems := preload("res://krator/items/kitems.gd")
const STEP_R := 4.0

signal changed(id: String, status: String, step: int)

var hooks: Dictionary = {}        # id -> hook
var state: Dictionary = {}        # id -> {status: offered|active|done, step: int}
var resolver: Callable = Callable()
var on_reward: Callable = Callable()
var order: Array = []


func _init(p_hooks: Array = [], p_resolver: Callable = Callable()) -> void:
	resolver = p_resolver
	for h_v: Variant in p_hooks:
		if h_v is Dictionary and str((h_v as Dictionary).get("id", "")) != "":
			var id := str(h_v["id"])
			hooks[id] = h_v
			order.append(id)
			state[id] = {"status": "offered", "step": 0}


func status(id: String) -> String:
	return str((state.get(id, {}) as Dictionary).get("status", ""))


func accept(id: String) -> bool:
	if status(id) != "offered":
		return false
	state[id] = {"status": "active", "step": 0}
	changed.emit(id, "active", 0)
	return true


func active() -> Array:
	return order.filter(func(i: String) -> bool: return status(i) == "active")


## the next step's record, or {}
func step_of(id: String) -> Dictionary:
	var h: Dictionary = hooks.get(id, {})
	var steps: Array = h.get("steps", [])
	var k := int((state.get(id, {}) as Dictionary).get("step", 0))
	return steps[k] if k < steps.size() else {}


## where the next step is done (null where it does not resolve)
func target(id: String) -> Variant:
	var s := step_of(id)
	return KQuestHooksScript.resolve(s.get("at", null), resolver) if not s.is_empty() else null


## the "carry: N kg of <good>" needs: [{good, kg}]
static func carry_needs(h: Dictionary) -> Array:
	var out: Array = []
	var re := RegEx.create_from_string("carry:\\s*([0-9.]+)\\s*kg of ([a-z_ -]+)")
	for n_v: Variant in (h.get("needs", []) as Array):
		var m := re.search(str(n_v).to_lower())
		if m != null:
			out.append({"good": m.get_string(2).strip_edges().split(" ")[0], "kg": float(m.get_string(1))})
	return out


## whether the actor carries what the quest needs (by the good's id's kilograms: KInventory amount x the item's kg)
static func carries(h: Dictionary, inv: Object) -> bool:
	for n: Dictionary in carry_needs(h):
		if inv == null:
			return false
		var kg := float(inv.call("amount", str(n["good"]))) * maxf(0.001, KItems.kg(str(n["good"])))
		if kg + 1e-6 < float(n["kg"]):
			return false
	return true


## an event: {kind: "reach", pos, inv}. The steps it finishes: [{id, step, done}]
func notify(ev: Dictionary) -> Array:
	var out: Array = []
	if str(ev.get("kind", "")) != "reach":
		return out
	var pos: Vector3 = ev.get("pos", Vector3(INF, 0, INF))
	for id: String in active():
		var t: Variant = target(id)
		if t == null:
			continue
		var tv := t as Vector3
		if Vector2(tv.x - pos.x, tv.z - pos.z).length() > STEP_R or absf(tv.y - pos.y) > 6.0:
			continue
		var k := int(state[id]["step"])
		if k > 0 and not carries(hooks[id], ev.get("inv")):
			continue   # the delivery waits for the goods
		var n_steps := (hooks[id].get("steps", []) as Array).size()
		k += 1
		var done := k >= n_steps
		state[id] = {"status": "done" if done else "active", "step": k}
		out.append({"id": id, "step": k, "done": done})
		changed.emit(id, "done" if done else "active", k)
		if done and on_reward.is_valid():
			on_reward.call(id, hooks[id].get("rewards", {}))
	return out


func to_dict() -> Dictionary:
	return state.duplicate(true)


func from_dict(d: Dictionary) -> void:
	for id_v: Variant in d:
		if hooks.has(str(id_v)):
			state[str(id_v)] = (d[id_v] as Dictionary).duplicate()
