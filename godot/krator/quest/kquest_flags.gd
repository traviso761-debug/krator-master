class_name KQuestFlags
extends RefCounted
## OPT-IN ROLE-FLAG & CONDITIONAL DIALOGUE/ACTIVITY RUNTIME (2026-12-30).
## Reads core/quest/role_flags.json and core/quest/roles/<site>.json ([G data]).
## Law: EVERY role flag defaults to false. With no flags granted (flags = {}), every landmark shows
## ONLY generic stranger dialogue & public activities. Role dialogue/activities trigger ONLY when
## conferred by PC origin, active/completed KQuestRun stage, in-world event, faction standing, or
## explicit standalone CLI opt-in (--role-flag=<flag_id>).

var registry: Dictionary = {}        # flag_id -> flag dict from core/quest/role_flags.json
var gates: Dictionary = {}           # gate_id -> gate dict from core/quest/roles/<site>.json
var origins: Dictionary = {}         # flag_id -> true (PC backstory origins)
var events: Dictionary = {}          # flag_id -> true (in-world deeds / story events)
var cli_overrides: Dictionary = {}   # flag_id -> true (standalone preview --role-flag=...)
var standings: Dictionary = {}       # faction -> float
var quest_run: Object = null         # optional KQuestRun binding


static func quest_dir() -> String:
	return ProjectSettings.globalize_path("res://").path_join("../core/quest").simplify_path()


func _init() -> void:
	load_registry()


func load_registry() -> int:
	registry.clear()
	var p := quest_dir().path_join("role_flags.json")
	if not FileAccess.file_exists(p):
		push_warning("KQuestFlags: missing registry " + p)
		return 0
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	if not (data is Array):
		push_warning("KQuestFlags: " + p + " is not a JSON array")
		return 0
	for f_v: Variant in (data as Array):
		if f_v is Dictionary and str((f_v as Dictionary).get("id", "")) != "":
			registry[str((f_v as Dictionary)["id"])] = f_v
	return registry.size()


func load_site(site: String) -> int:
	var p := quest_dir().path_join("roles").path_join(site + ".json")
	if not FileAccess.file_exists(p):
		push_warning("KQuestFlags: no site role gates " + p)
		return 0
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	if not (data is Array):
		push_warning("KQuestFlags: " + p + " is not a JSON array")
		return 0
	var n := 0
	for g_v: Variant in (data as Array):
		if g_v is Dictionary and str((g_v as Dictionary).get("gate_id", "")) != "":
			gates[str((g_v as Dictionary)["gate_id"])] = g_v
			n += 1
	return n


func bind_quest_run(p_quest_run: Object) -> void:
	quest_run = p_quest_run


func grant_origin(flag_id: String) -> bool:
	if not registry.has(flag_id) or str((registry[flag_id] as Dictionary).get("kind", "")) != "origin":
		push_warning("KQuestFlags: unknown origin flag " + flag_id)
		return false
	for excl: Variant in ((registry[flag_id] as Dictionary).get("mutually_exclusive_with", []) as Array):
		origins.erase(str(excl))
	origins[flag_id] = true
	return true


func grant_event(flag_id: String) -> bool:
	if not registry.has(flag_id):
		push_warning("KQuestFlags: unknown event flag " + flag_id)
		return false
	events[flag_id] = true
	return true


func revoke_event(flag_id: String) -> void:
	events.erase(flag_id)


func set_standing(faction: String, value: float) -> void:
	standings[faction] = value


## Standalone preview/QA opt-in: reads repeatable --role-flag=<flag_id> from OS.get_cmdline_user_args().
## When omitted, ZERO role flags are active (generic stranger default!).
func apply_cli_args(args: PackedStringArray) -> Array[String]:
	var applied: Array[String] = []
	for a: String in args:
		if a.begins_with("--role-flag="):
			var raw := a.get_slice("=", 1)
			for fid: String in raw.split(",", false):
				var k := fid.strip_edges()
				if registry.has(k):
					cli_overrides[k] = true
					applied.append(k)
				else:
					push_warning("KQuestFlags: ignoring unregistered --role-flag=" + k)
	return applied


func has_flag(flag_id: String) -> bool:
	if not registry.has(flag_id):
		return false
	if cli_overrides.has(flag_id) or origins.has(flag_id) or events.has(flag_id):
		return true
	var f: Dictionary = registry[flag_id]
	var kind := str(f.get("kind", ""))
	var src: Dictionary = f.get("source", {}) as Dictionary
	if kind == "quest" and quest_run != null:
		var qid := str(src.get("quest_id", ""))
		var want_statuses: Array = src.get("status", ["active", "done"]) as Array
		var cur_status := str(quest_run.call("status", qid))
		if cur_status in want_statuses:
			var st_dict: Dictionary = (quest_run.get("state") as Dictionary).get(qid, {}) as Dictionary
			if int(st_dict.get("step", 0)) >= int(src.get("min_step", 0)):
				return true
	elif kind == "standing":
		var fac := str(src.get("faction", ""))
		if standings.has(fac) and float(standings[fac]) >= float(src.get("min_standing", 1.0)):
			return true
	return false


func can_trigger(gate_id: String) -> bool:
	if not gates.has(gate_id):
		return false
	var g: Dictionary = gates[gate_id]
	for fid_v: Variant in (g.get("forbids", []) as Array):
		if has_flag(str(fid_v)):
			return false
	var req_all: Array = g.get("requires_all", []) as Array
	if not req_all.is_empty():
		for fid_v: Variant in req_all:
			if not has_flag(str(fid_v)):
				return false
	var req_any: Array = g.get("requires_any", []) as Array
	if not req_any.is_empty():
		var hit := false
		for fid_v: Variant in req_any:
			if has_flag(str(fid_v)):
				hit = true
				break
		if not hit:
			return false
	return true


func resolve_dialogue_key(gate_id: String) -> String:
	if not gates.has(gate_id):
		return ""
	var g: Dictionary = gates[gate_id]
	if can_trigger(gate_id):
		return str((g.get("when_active", {}) as Dictionary).get("dialogue_key", ""))
	return str((g.get("fallback", {}) as Dictionary).get("dialogue_key", ""))


func active_flags() -> Array[String]:
	var out: Array[String] = []
	for fid: String in registry.keys():
		if has_flag(fid):
			out.append(fid)
	out.sort()
	return out


func to_dict() -> Dictionary:
	return {
		"origins": origins.keys(),
		"events": events.keys(),
		"standings": standings.duplicate(true),
	}


func from_dict(d: Dictionary) -> void:
	origins.clear()
	events.clear()
	standings.clear()
	for o: Variant in (d.get("origins", []) as Array):
		grant_origin(str(o))
	for e: Variant in (d.get("events", []) as Array):
		grant_event(str(e))
	if d.get("standings") is Dictionary:
		standings = (d["standings"] as Dictionary).duplicate(true)
