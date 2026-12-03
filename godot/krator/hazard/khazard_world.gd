class_name KHazardWorld
extends Node
## A world's hazards, live, for its walker (core/hazard/GODOT.md): the export's `hazards` section (KratorWorld's
## "Hazards" node of Area3Ds) becomes a KHazardSet on the world's clock, and the one walker the host drives (a
## CharacterBody3D, a free camera on foot) stands among them as a fighter does in KPartyCombat: an exposure feeding its
## status meters, its perception spotting what hides as it walks, a trap or mine it steps on going off, a moving hazard
## dragging it and a mire slowing it. A small HUD line says what it suffers and what it has spotted. Every Godot-ported
## world takes this the same way; a world whose export has no hazards still gets the set (empty), so a host may add its
## own records (KHazard.record) and a later export fills it without a change to the host.
##
##   var hw := KHazardWorld.attach(self, world_root)        # (after KratorWorld.build; {hud: false} for none)
##   each physics frame:  var d := hw.step(dt, feet)        -> {pull: Vector3 m/s, speed: 0..1}
##                        velocity += d["pull"]; speed *= d["speed"]
##   hw.hazards (KHazardSet), hw.stats (KCombatStats), hw.known ({id: true}: what the walker has spotted)
##   a streamed world's plan records (region space, seasonal): hw.use_records(plan["hazards"], func(rec): return in season)
##   with attach(..., {frame: node}) the set lives under that node (a floating origin's frame), and `feet` are in its space
##   signal downed()  (its body gave out: the host decides; by default it is set on its feet again after REVIVE_S)

signal downed()
signal spotted(id: String, kind: String)

const REVIVE_S := 4.0
const SIDE := "walker"

var hazards: KHazardSet = null
var stats: KCombatStats = null
var ex := KHazardExposure.new()
var known := {}
var auto_revive := true
var is_down := false
var _down_t := 0.0
var _label: Label = null
var _toast := ""
var _toast_t := 0.0
var _hud_acc := 0.0
var _pool: Array = []              # use_records: every record the world has, added to the set while its gate allows
var _gate := Callable()
var _gate_acc := 1.0


## the world's hazards, from its import (or empty), added under `host`; o: {hud: true, stats: KCombatStats, perception}
static func attach(host: Node, world: Node, o: Dictionary = {}) -> KHazardWorld:
	var hw := KHazardWorld.new()
	hw.name = "HazardWorld"
	var hz_node: Node3D = world.find_child("Hazards", true, false) as Node3D if world != null else null
	hw.hazards = KHazardSet.from_import(hz_node) if hz_node != null else KHazardSet.new()
	hw.stats = o.get("stats") as KCombatStats if o.get("stats") is KCombatStats else KCombatStats.new("human", 100.0)
	if o.has("perception"):
		hw.stats.perception = float(o["perception"])
	host.add_child(hw)
	if o.get("frame") is Node3D:
		(o["frame"] as Node3D).add_child(hw.hazards)
	else:
		hw.add_child(hw.hazards)
	if bool(o.get("hud", true)) and DisplayServer.get_name() != "headless":
		hw._make_hud()
	return hw


## records the world holds outside an export (a streamed world's plan): each is in the set while gate(rec) is true
## (a season, a way closed), checked twice a second
func use_records(recs: Array, gate: Callable = Callable()) -> void:
	_pool = []
	for r_v: Variant in recs:
		if r_v is Dictionary and (r_v as Dictionary).has("id"):
			_pool.append((r_v as Dictionary).duplicate(true))
	_gate = gate
	_gate_acc = 1.0
	_regate(0.0)


func _regate(dt: float) -> void:
	_gate_acc += dt
	if _pool.is_empty() or _gate_acc < 0.5:
		return
	_gate_acc = 0.0
	for rec: Dictionary in _pool:
		var id := String(rec["id"])
		var on := not _gate.is_valid() or bool(_gate.call(rec))
		if on and not hazards.by_id.has(id):
			hazards.add(rec)
		elif not on and hazards.by_id.has(id):
			hazards.remove(id)


## how many records it carries (0: the export had none)
func count() -> int:
	return hazards.records.size() if hazards != null else 0


## one step of the walker at `feet` (its soles, world space): returns the drag {pull, speed} for the host's mover
func step(dt: float, feet: Vector3) -> Dictionary:
	var out := {"pull": Vector3.ZERO, "speed": 1.0}
	if hazards == null:
		return out
	_regate(dt)
	hazards.step(dt)
	if is_down:
		_down_t += dt
		if auto_revive and _down_t >= REVIVE_S:
			revive()
		out["speed"] = 0.0
		_hud(dt)
		return out
	ex.step(hazards, feet, dt, stats)
	stats.status.tick(dt, stats)
	stats.tick_bleed(dt)
	for id: Variant in ex.last_ids:
		_learn(String(id), "felt")
	for id: Variant in hazards.notice(feet, stats.status.sight_m, known, dt, stats.perception, SIDE, hazards.light_at(feet)):
		_learn(String(id), "spotted")
	hazards.step_on(feet)
	var dr := hazards.drift(feet + Vector3(0.0, 0.8, 0.0))
	out["pull"] = dr["pull"]
	out["speed"] = float(dr["speed"]) * stats.status.speed_mult() * (0.0 if stats.status.rooted() else 1.0)
	if stats.is_incapacitated():
		is_down = true
		_down_t = 0.0
		_say("down")
		downed.emit()
	_hud(dt)
	return out


## on its feet again, its meters cleared and its limbs mended (a host may do its own: respawn, a camp)
func revive() -> void:
	is_down = false
	stats.status.clear()
	stats._init_limbs(100.0)
	stats.recalculate_derived(true)
	ex = KHazardExposure.new()


func _learn(id: String, how: String) -> void:
	var first := not known.has(id)
	known[id] = true
	if not first and how == "felt":
		return
	var kind := String(KHazard.of(hazards.by_id.get(id, {})).get("kind", "hazard"))
	if first:
		spotted.emit(id, kind)
		_say(("%s: %s" % [how, kind.replace("_", " ")]))


func _say(s: String) -> void:
	_toast = s
	_toast_t = 4.0


func _make_hud() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 20
	add_child(cl)
	_label = Label.new()
	_label.position = Vector2(16, 0)
	_label.anchor_top = 1.0
	_label.anchor_bottom = 1.0
	_label.offset_top = -74.0
	_label.add_theme_font_size_override("font_size", 15)
	_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.7))
	_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_label.add_theme_constant_override("outline_size", 5)
	cl.add_child(_label)


func _hud(dt: float) -> void:
	_toast_t = maxf(0.0, _toast_t - dt)
	_hud_acc += dt
	if _label == null or _hud_acc < 0.2:
		return
	_hud_acc = 0.0
	var lines: Array = []
	if is_down:
		lines.append("down (up again in %.0f s)" % maxf(0.0, REVIVE_S - _down_t))
	else:
		var s := stats.status.describe()
		if s != "":
			lines.append(s)
	if _toast_t > 0.0:
		lines.append(_toast)
	if count() > 0:
		lines.append("hazards known %d of %d" % [known.size(), count()])
	_label.text = "\n".join(lines)
