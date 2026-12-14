extends RefCounted
## A town's crises (from Loj Twenny's blight, settlements/loj-twenny PLAN.md 1.2): a hazard that cuts a set of works'
## output for some days, with the mood it costs the people. Plain data; the town's sim asks `factor` when it makes goods
## and applies `mood` through KTownNeeds.add_mod.
##
##   var K := KTownCrisis.new({"blight": {"hits": ["beds"], "factor": 0.0, "mood": 6.0}})
##   K.start("blight", minute, 2.0)             -> the crisis record (or {} for an unknown kind)
##   K.factor("beds", minute)                    -> 0..1, the product of every live crisis that hits that work kind
##   K.active(minute)                            -> the live crises
##   K.ended(minute)                             -> crises that ran out since the last call (once each)
##   K.report()                                  -> every crisis started, with its span

const DEFAULTS := {
	"blight": {"name": "the blight", "hits": ["beds"], "factor": 0.0, "mood": 6.0},
	"flood": {"name": "the flood", "hits": ["vein"], "factor": 0.25, "mood": 4.0},
	"fever": {"name": "the fever", "hits": ["*"], "factor": 0.7, "mood": 8.0},
}

var kinds: Dictionary = {}
var list: Array = []
var _seq := 0


func _init(p_kinds: Dictionary = {}) -> void:
	kinds = DEFAULTS.duplicate(true)
	for k: Variant in p_kinds:
		kinds[str(k)] = p_kinds[k]


func start(kind: String, minute: float, days: float, opt: Dictionary = {}) -> Dictionary:
	if not kinds.has(kind):
		push_warning("KTownCrisis: no crisis kind %s" % kind)
		return {}
	var K: Dictionary = kinds[kind]
	_seq += 1
	var rec := {"id": "%s.%d" % [kind, _seq], "kind": kind, "name": str(opt.get("name", K.get("name", kind))),
		"hits": opt.get("hits", K.get("hits", ["*"])), "factor": float(opt.get("factor", K.get("factor", 0.0))),
		"mood": float(opt.get("mood", K.get("mood", 0.0))), "from": minute, "until": minute + days * 1440.0, "days": days, "done": false}
	list.append(rec)
	return rec


func _live(r: Dictionary, minute: float) -> bool:
	return minute >= float(r["from"]) and minute < float(r["until"])


func factor(work_kind: String, minute: float) -> float:
	var f := 1.0
	for r: Dictionary in list:
		if _live(r, minute) and ((r["hits"] as Array).has(work_kind) or (r["hits"] as Array).has("*")):
			f *= float(r["factor"])
	return f


func active(minute: float) -> Array:
	var out: Array = []
	for r: Dictionary in list:
		if _live(r, minute):
			out.append(r)
	return out


func ended(minute: float) -> Array:
	var out: Array = []
	for r: Dictionary in list:
		if not bool(r["done"]) and minute >= float(r["until"]):
			r["done"] = true
			out.append(r)
	return out


func report() -> Array:
	var out: Array = []
	for r: Dictionary in list:
		out.append({"id": r["id"], "name": r["name"], "hits": r["hits"], "factor": r["factor"], "days": r["days"],
			"from": r["from"], "until": r["until"]})
	return out
