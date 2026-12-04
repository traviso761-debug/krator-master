extends RefCounted
## The sim's parameter table in Godot: KPARAMS's twin (core/simulation/params/kparams.js; README.md there). Reads
## params.json beside this file, which godot/tools/sync_core.py copies from core/simulation/params/params.json (res://
## cannot reach outside godot/). Same ids, same values, same field names as the JS side.
##
##   const KParams := preload("res://krator/sim/kparams.gd")
##   static var RATE: Dictionary = KParams.value("needs.rate")
##
## An unknown id is an error and returns null: a typo is never a silent default.

const PATH := "res://krator/sim/params.json"

static var _doc: Dictionary = {}


static func _load() -> Dictionary:
	if _doc.is_empty():
		if not FileAccess.file_exists(PATH):
			push_error("kparams: no %s (run godot/tools/sync_core.py)" % PATH)
			return {}
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if typeof(d) != TYPE_DICTIONARY or not (d as Dictionary).has("params"):
			push_error("kparams: %s is not a parameter table" % PATH)
			return {}
		_doc = d
	return _doc


## an entry's value, a deep copy
static func value(id: String) -> Variant:
	var p: Dictionary = _load().get("params", {})
	if not p.has(id):
		push_error("kparams: no parameter %s" % id)
		return null
	var v: Variant = (p[id] as Dictionary)["value"]
	if v is Dictionary or v is Array:
		return v.duplicate(true)
	return v


static func has(id: String) -> bool:
	return (_load().get("params", {}) as Dictionary).has(id)
