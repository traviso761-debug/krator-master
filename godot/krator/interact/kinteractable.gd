## AN INTERACTABLE (2026-12-17; krator/interact/kinteract.gd): a node that [E] can act on, put as a child of what it acts
## for. It offers a candidate to the player's picker (KInteract.nodes_provider) while the viewer is within `reach`, and on
## the key it checks its gates, then does what it is for:
##   gates        {"strength": n} (the actor's KInventory strength), {"item": id} (held), {"lift_kg": m} (KInventory.can_lift)
##   lock         a KLock record: locked, the key in the inventory opens it; without one, a lockpick starts the picking
##                (ctx["on_lockpick"]: Callable(lock) the host's HUD runs; none, and the lock refuses)
##   readable     {title, body}: shown on the HUD (ctx["hud"].show_toast), as a stele, a notice, a letter
##   carry        the parent, a RigidBody3D, is picked up (ctx["carry"]: the actor's KCarry)
##   loot         {table, seed}: rolled once into ctx["inv"] (KLoot.fill), then empty
##   act          a Callable(ctx) -> bool for anything else
## Each refusal says why (refused(ctx, why), and ctx["hud"].show_toast). ctx["inv"] is the actor's KInventory.
## The idea is Cogito's interaction components (MIT, (c) 2023 Phazorknight; THIRD_PARTY_NOTICES.md); no code of it is here.
class_name KInteractable
extends Node3D

const KLockScript := preload("res://krator/interact/klock.gd")
const KLootScript := preload("res://krator/interact/kloot.gd")
const KCarryScript := preload("res://krator/interact/kcarry.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KI := preload("res://krator/interact/kinteract.gd")

signal interacted(ctx: Dictionary)
signal refused(ctx: Dictionary, why: String)

@export var prompt := "Use"
@export var sub := ""
@export var kind := "use"
@export var reach := 3.0             # m, flat, from the viewer
@export var lean := 1.15             # m taken off the score for facing it squarely
@export var bias := 0.0
@export var min_facing := 0.05       # below this (and farther than 1.8 m) it is behind the viewer: not offered
@export var enabled := true
var gates: Dictionary = {}
var lock: Dictionary = {}
var readable: Dictionary = {}
var carry := false
var loot: Dictionary = {}
var act: Callable = Callable()
var looted := false


func _ready() -> void:
	add_to_group(KI.GROUP)


## this node's candidate for the context, or {}
func candidate(c: Dictionary) -> Dictionary:
	if not enabled or not is_inside_tree():
		return {}
	var v: Vector3 = c["viewer"]
	var p := global_position
	if absf(p.y - (v.y + 0.9)) > 2.7:
		return {}
	var fd := KI.facing(c, p)
	if fd.x > reach or (fd.y < min_facing and fd.x > 1.8):
		return {}
	return KI.cand(kind, KI.score(fd.x, fd.y, lean, bias), _prompt_now(c), sub, Callable(self, "interact"), {"node": self})


func _prompt_now(c: Dictionary) -> String:
	if not lock.is_empty() and bool(lock.get("locked", false)):
		var inv: Object = c.get("inv")
		if inv != null and int(inv.call("count", KLockScript.key_item(lock))) > 0:
			return "Unlock"
		return "Pick the Lock" if KLockScript.has_pick(inv) else "Locked"
	if carry:
		return "Pick Up"
	if not readable.is_empty() and prompt == "Use":
		return "Read"
	if not loot.is_empty() and looted:
		return "Empty"
	return prompt


## the gates: "" when they pass, else why not
func gate_fail(c: Dictionary) -> String:
	var inv: Object = c.get("inv")
	var st := float(inv.get("strength")) if inv != null else 15.0
	if gates.has("strength") and st < float(gates["strength"]):
		return "Needs strength %d" % int(gates["strength"])
	if gates.has("lift_kg") and not bool(KInventory.can_lift(float(gates["lift_kg"]), [st])["ok"]):
		return "Too heavy to lift (%.0f kg)" % float(gates["lift_kg"])
	if gates.has("item") and (inv == null or int(inv.call("count", str(gates["item"]))) <= 0):
		return "Needs %s" % str(gates["item"])
	return ""


func _refuse(c: Dictionary, why: String) -> bool:
	refused.emit(c, why)
	var hud: Object = c.get("hud")
	if hud != null and hud.has_method("show_toast"):
		hud.call("show_toast", prompt, why, 3.0)
	return false


func interact(c: Dictionary) -> bool:
	if not enabled:
		return false
	var why := gate_fail(c)
	if why != "":
		return _refuse(c, why)
	var inv: Object = c.get("inv")
	if not lock.is_empty() and bool(lock.get("locked", false)):
		if KLockScript.try_key(lock, inv):
			interacted.emit(c)
			return true
		if KLockScript.has_pick(inv) and c.get("on_lockpick") is Callable:
			(c["on_lockpick"] as Callable).call(lock)
			return true
		return _refuse(c, "Locked")
	if carry:
		var kc: Object = c.get("carry")
		var b := get_parent() as RigidBody3D
		if kc == null or b == null:
			return _refuse(c, "Cannot carry it")
		var st := float(inv.get("strength")) if inv != null else 15.0
		var cp := KCarryScript.can_pick(b, st)
		if not bool(cp["ok"]):
			return _refuse(c, str(cp["why"]))
		kc.call("grab", b, st)
		interacted.emit(c)
		return true
	if not readable.is_empty():
		var hud: Object = c.get("hud")
		if hud != null and hud.has_method("show_toast"):
			hud.call("show_toast", str(readable.get("title", "")), str(readable.get("body", "")), 7.0)
	if not loot.is_empty() and not looted and inv != null:
		var r := KLootScript.fill(inv, loot.get("table", {}), int(loot.get("seed", 0)))
		c["looted"] = r
		# what did not fit stays in it (CARGO.md: nothing is dropped unsaid), for the next time
		if (r["left"] as Array).is_empty():
			looted = true
		else:
			loot = {"table": {"always": r["left"]}, "seed": 0}
			_refuse(c, "Not all of it fits")
	var ok := true
	if act.is_valid():
		ok = bool(act.call(c))
	interacted.emit(c)
	return ok
