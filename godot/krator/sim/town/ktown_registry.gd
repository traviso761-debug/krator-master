extends RefCounted
## THE SHARED REGISTRY (RECONCILE.md "The registry"; TECH-TREE.md section 6): the techs, stations, powers, recipes,
## polities and the effects table every town's works read, from `krator/sim/registry.json`. A town lists only which
## recipes its works run and its posts; it states no rate, input or output of its own (decision 6). Plain data, pure
## rules (`[G data]`): nothing here touches a node.
##
##   const KTownRegistry := preload("res://krator/sim/town/ktown_registry.gd")
##   var reg := KTownRegistry.shared()                     # read once
##   var rc := reg.recipe("flour")                          # the one record, the same in every town
##   var place := {"region": "xanadu", "techs": reg.techs("xanadu"), "station": reg.station_at("grain_mill", "water")}
##   KTownWork.can_make(rc, place)                          # "" or why not
##   KTownWork.work_factor({"recipe": rc, "worker": w, "station": place.station, "space": sp}, reg.table())
##
## What it answers (TECH-TREE.md 6.2, 6.4): `recipe(id)`, `techs(polity)` (levels expanded to ids, its cultural techs, the
## regional products it holds, the techs it keeps), `station(kind)`, `station_at(kind, power, tier)` (a placed station),
## `table()` (the effects for KTownWork.work_factor), `check()` (6.4's first four checks), and `check_town_source` /
## `check_town_files` (6.4's fifth check: no town file states its own production rate or time for a registry recipe or good).
## `space(place, hour)` and `worker(c)` stay the host's: the drawn room and the citizen are town data.

const PATH := "res://krator/sim/registry.json"

static var _shared: RefCounted = null

var families := {}
var techs_by_id := {}
var stations := {}
var powers := {}
var recipes := {}
var polities := {}
var gathered: Array = []
var energy: Array = []           # goods that are energy, not mass (power-kwh): the mass check skips them
var effects := {}
var ok := false


## the registry read once from PATH (a failed read leaves `ok` false and every table empty)
static func shared() -> RefCounted:
	if _shared == null:
		_shared = load_from(PATH)
	return _shared


static func load_from(path: String) -> RefCounted:
	var r: RefCounted = (load("res://krator/sim/town/ktown_registry.gd") as GDScript).new()
	var txt := FileAccess.get_file_as_string(path)
	var doc: Variant = JSON.parse_string(txt) if txt != "" else null
	if doc is Dictionary:
		r.call("_read", doc)
	return r


func _read(doc: Dictionary) -> void:
	for f: Dictionary in doc.get("families", []):
		families[str(f["id"])] = f
	for t: Dictionary in doc.get("techs", []):
		techs_by_id[str(t["id"])] = t
	for s: Dictionary in doc.get("stations", []):
		stations[str(s["id"])] = s
	for p: Dictionary in doc.get("powers", []):
		powers[str(p["id"])] = p
	for rc: Dictionary in doc.get("recipes", []):
		recipes[str(rc["id"])] = rc
	for po: Dictionary in doc.get("polities", []):
		polities[str(po["id"])] = po
	gathered = doc.get("gathered", [])
	energy = doc.get("energy", [])
	effects = doc.get("effects", {})
	ok = not recipes.is_empty() and not techs_by_id.is_empty()


func recipe(id: String) -> Dictionary:
	return recipes.get(id, {})


func station(kind: String) -> Dictionary:
	return stations.get(kind, {})


## a placed station (TECH-TREE 6.1: town data {station, tier, power, culture, tools}) for KTownWork: its equipment (its
## own kind and the kinds it serves), its tier (the record's unless given), the power it runs on (the first it takes
## unless given), its hand speed and its cultural workshop
func station_at(kind: String, power: String = "", tier: int = -1) -> Dictionary:
	var s := station(kind)
	if s.is_empty():
		return {}
	var takes: Array = s.get("power", ["hand"])
	var eq: Array = [kind]
	eq.append_array(s.get("serves", []))
	var ct: Array = s.get("culture_tech", [])
	return {"kind": kind, "equipment": eq, "tier": int(s["tier"]) if tier < 0 else tier,
		"power": power if power != "" else str(takes[0]), "speed": float(s.get("speed", 1.0)),
		"culture_tech": str(ct[0]) if not ct.is_empty() else ""}


## the tech ids a polity holds: each family's general techs up to its level, its cultural techs, the regional and
## cultural techs naming it a holder, and the techs it keeps (the player's polity is the same record)
func techs(polity: String) -> Array:
	var po: Dictionary = polities.get(polity, {})
	var out := {}
	var lv: Dictionary = po.get("levels", {})
	for id: String in techs_by_id:
		var t: Dictionary = techs_by_id[id]
		if str(t.get("kind", "")) == "general":
			if int(t.get("level", 0)) <= int(lv.get(str(t["family"]), 0)):
				out[id] = true
		elif polity in (t.get("holders", []) as Array):
			out[id] = true
	for id: Variant in po.get("cultural", []):
		out[str(id)] = true
	for id: Variant in po.get("kept", []):
		out[str(id)] = true
	return out.keys()


## the effects for KTownWork.work_factor: the skill curve, tool grades, the dark, the mods, the powers' gains
func table() -> Dictionary:
	var t: Dictionary = effects.duplicate(true)
	var gains := {}
	for id: String in powers:
		gains[id] = float((powers[id] as Dictionary).get("gain", 1.0))
	t["gains"] = gains
	return t


# ---------------------------------------------------------------- the checks (TECH-TREE.md 6.4, the first four)

## every problem found, as strings (empty: the registry is sound): ids named exist, no prerequisite loops, every held
## tech earned or kept, no recipe makes mass (unless it says it takes in water or air, `takes_in`, or has no inputs: a
## field, a well; energy goods, `energy`, are not mass), every input made by some recipe or gathered
func check() -> Array:
	var bad: Array = []
	for id: String in recipes:
		var rc: Dictionary = recipes[id]
		if str(rc.get("tech", "")) != "" and not techs_by_id.has(str(rc["tech"])):
			bad.append("recipe %s: no tech %s" % [id, rc["tech"]])
		for ct: Variant in rc.get("culture_tech", []):
			if not techs_by_id.has(str(ct)):
				bad.append("recipe %s: no culture tech %s" % [id, ct])
		for e: Variant in rc.get("equipment", []):
			if not stations.has(str(e)):
				bad.append("recipe %s: no station %s" % [id, e])
	for id: String in stations:
		var s: Dictionary = stations[id]
		if not techs_by_id.has(str(s.get("tech", ""))):
			bad.append("station %s: no tech %s" % [id, s.get("tech", "")])
		for pw: Variant in s.get("power", []):
			if not powers.has(str(pw)):
				bad.append("station %s: no power %s" % [id, pw])
		for e: Variant in s.get("serves", []):
			if not stations.has(str(e)):
				bad.append("station %s: serves no station %s" % [id, e])
	for id: String in techs_by_id:
		for n: Variant in (techs_by_id[id] as Dictionary).get("needs", []):
			if not techs_by_id.has(str(n)):
				bad.append("tech %s: needs no tech %s" % [id, n])
	bad.append_array(_loops())
	for pid: String in polities:
		var po: Dictionary = polities[pid]
		for id: Variant in po.get("cultural", []) + po.get("kept", []):
			if not techs_by_id.has(str(id)):
				bad.append("polity %s: no tech %s" % [pid, id])
		var held := techs(pid)
		var kept: Array = po.get("kept", [])
		for id: String in held:
			if id in kept or not techs_by_id.has(id):
				continue
			for n: Variant in (techs_by_id[id] as Dictionary).get("needs", []):
				if not (str(n) in held):
					bad.append("polity %s: holds %s without %s (not kept)" % [pid, id, n])
	var made := {}
	for id: String in recipes:
		for g: Variant in (recipes[id] as Dictionary).get("out", {}):
			made[str(g)] = true
	for id: String in recipes:
		var rc: Dictionary = recipes[id]
		var ins: Dictionary = rc.get("in", {})
		var m_in := 0.0
		var open_in := ins.is_empty() or not (rc.get("takes_in", []) as Array).is_empty()
		for k: Variant in ins:
			m_in += float(ins[k])
			for g: String in str(k).split("|"):
				if g == "water" or g == "air":
					open_in = true
			var any_made := false
			for g: String in str(k).split("|"):
				if made.has(g) or g in gathered:
					any_made = true
			if not any_made:
				bad.append("recipe %s: input %s neither made nor gathered" % [id, k])
		var m_out := 0.0
		for g: Variant in rc.get("out", {}):
			if not (str(g) in energy):
				m_out += float(rc["out"][g])
		if not open_in and m_out > m_in * 1.0001:
			bad.append("recipe %s: makes mass (%.3f kg in, %.3f out)" % [id, m_in, m_out])
	return bad


func _loops() -> Array:
	var bad: Array = []
	var state := {}                   # id -> 1 visiting, 2 done
	for id: String in techs_by_id:
		if _visit(id, state):
			bad.append("tech %s: a prerequisite loop" % id)
	return bad


func _visit(id: String, state: Dictionary) -> bool:
	if int(state.get(id, 0)) == 2:
		return false
	if int(state.get(id, 0)) == 1:
		return true
	state[id] = 1
	for n: Variant in (techs_by_id.get(id, {}) as Dictionary).get("needs", []):
		if techs_by_id.has(str(n)) and _visit(str(n), state):
			return true
	state[id] = 2
	return false


# ---------------------------------------------------------------- the fifth check (TECH-TREE.md 6.4: no town states a rate)

const TOWN_RATE_KEYS := [
	"per_hr", "per_hour", "rate_kg_hr", "kg_per_hr", "kg_h",
	"batches_per_hr", "rate_per_hr", "minutes", "work_min", "craft_min", "hold_h",
]
const TOWN_SKIP_STRS := {
	"in": true, "out": true, "recipe": true, "inputs": true, "outputs": true,
	"prod_good": true, "good": true, "min": true, "max": true, "cover": true,
}


## every registry recipe id and made output good (both hyphen and underscore forms; gathered-only goods such as `water` left out)
func _recipe_targets() -> Dictionary:
	var out := {}
	for id: String in recipes:
		out[id] = true
		out[id.replace("-", "_")] = true
		out[id.replace("_", "-")] = true
		for g: Variant in (recipes[id] as Dictionary).get("out", {}):
			var gs := str(g)
			out[gs] = true
			out[gs.replace("-", "_")] = true
			out[gs.replace("_", "-")] = true
	return out


static func _strip_comments_utf8(src: String) -> PackedByteArray:
	var buf := src.to_utf8_buffer()
	var n := buf.size()
	var i := 0
	var quote := 0
	while i < n:
		var b := buf[i]
		if quote != 0:
			if b == 92 and i + 1 < n: # '\'
				i += 2
				continue
			if b == quote:
				quote = 0
		else:
			if b == 34 or b == 39: # '"' or '\''
				quote = b
			elif b == 35: # '#'
				while i < n and buf[i] != 10: # '\n'
					buf[i] = 32
					i += 1
				continue
		i += 1
	return buf


static func _line_at(buf: PackedByteArray, byte_pos: int) -> int:
	var ln := 1
	var end := mini(byte_pos, buf.size())
	for i in range(end):
		if buf[i] == 10:
			ln += 1
	return ln


## TECH-TREE 6.4 fifth check on one script's source: returns every violation where `src` states its own production rate,
## time (`per_hr`, `per_hour`, `rate_kg_hr`, `min`, `hold_h`, `KTownWork.recipe(...)`, or inline `"recipe": {...}`) for a
## recipe or output good in `registry.json` (including any local alias declared in `NAMES`)
func check_town_source(path: String, src: String) -> Array:
	var bad: Array = []
	var cbuf := _strip_comments_utf8(src)
	var clean := cbuf.get_string_from_utf8()
	var targets := _recipe_targets()
	var re_kv := RegEx.create_from_string("\"([A-Za-z0-9_-]+)\"\\s*:\\s*\"([A-Za-z0-9_-]+)\"")
	for m: RegExMatch in re_kv.search_all(clean):
		if targets.has(m.get_string(1)):
			targets[m.get_string(2)] = true
	var re_key := RegEx.create_from_string("\"([A-Za-z0-9_-]+)\"\\s*:")
	var re_str := RegEx.create_from_string("\"([A-Za-z0-9_-]+)\"")
	var re_rc_prefix := RegEx.create_from_string("\"recipe\"\\s*:\\s*$")

	# 1. KTownWork.recipe(...) calls naming a registry recipe or made good
	var needle := "KTownWork.recipe"
	var pos := clean.find(needle)
	while pos >= 0:
		var p_open := clean.find("(", pos + needle.length())
		if p_open >= 0:
			var i := p_open + 1
			var n := clean.length()
			var depth := 1
			var q := ""
			while i < n and depth > 0:
				var ch := clean.substr(i, 1)
				if q != "":
					if ch == "\\" and i + 1 < n:
						i += 2
						continue
					if ch == q:
						q = ""
				else:
					if ch == "\"" or ch == "'":
						q = ch
					elif ch == "(":
						depth += 1
					elif ch == ")":
						depth -= 1
				i += 1
			var seg := clean.substr(pos, i - pos)
			for sm: RegExMatch in re_str.search_all(seg):
				var tok := sm.get_string(1)
				if targets.has(tok):
					bad.append("%s:%d: KTownWork.recipe states its own rate or time for '%s'" % [
						path, _line_at(cbuf, clean.left(pos).to_utf8_buffer().size()), tok])
					break
		pos = clean.find(needle, pos + needle.length())

	# 2. Balanced { ... } blocks (depth <= 1) stating a production rate/time or inline `"recipe": { ... }`
	var stack: Array = []
	var spans: Array = []
	var bn := cbuf.size()
	var bi := 0
	var bq := 0
	while bi < bn:
		var b := cbuf[bi]
		if bq != 0:
			if b == 92 and bi + 1 < bn:
				bi += 2
				continue
			if b == bq:
				bq = 0
		else:
			if b == 34 or b == 39:
				bq = b
			elif b == 123: # '{'
				stack.append([bi, 0])
			elif b == 125 and not stack.is_empty(): # '}'
				var top: Array = stack.pop_back()
				spans.append([int(top[0]), bi + 1, int(top[1])])
				if not stack.is_empty():
					var par: Array = stack[-1]
					par[1] = maxi(int(par[1]), int(top[1]) + 1)
		bi += 1

	for sp: Array in spans:
		if int(sp[2]) > 1:
			continue
		var s0 := int(sp[0])
		var s1 := int(sp[1])
		var seg := cbuf.slice(s0, s1).get_string_from_utf8()
		var p0 := maxi(0, s0 - 28)
		var pref := cbuf.slice(p0, s0).get_string_from_utf8()
		var is_inline_rc := re_rc_prefix.search(pref) != null
		var maybe_rate := is_inline_rc or seg.contains("\"min\"")
		if not maybe_rate:
			for rk: String in TOWN_RATE_KEYS:
				if seg.contains("\"" + rk + "\""):
					maybe_rate = true
					break
		if not maybe_rate:
			continue
		var key_set := {}
		for km: RegExMatch in re_key.search_all(seg):
			key_set[km.get_string(1)] = true
		var hit_keys: Array = []
		for rk2: String in TOWN_RATE_KEYS:
			if key_set.has(rk2):
				hit_keys.append(rk2)
		if key_set.has("min") and not key_set.has("max") and not key_set.has("cover"):
			hit_keys.append("min")
		if hit_keys.is_empty() and not is_inline_rc:
			continue
		for sm2: RegExMatch in re_str.search_all(seg):
			var tok2 := sm2.get_string(1)
			if TOWN_SKIP_STRS.has(tok2) or tok2 in TOWN_RATE_KEYS:
				continue
			if targets.has(tok2):
				var what := str(hit_keys[0]) if not hit_keys.is_empty() else "recipe"
				bad.append("%s:%d: states its own %s for '%s'" % [path, _line_at(cbuf, s0), what, tok2])
				break
	return bad


## runs `check_town_source` over every path in `paths` (`res://...`) -> every violation found
func check_town_files(paths: Array) -> Array:
	var bad: Array = []
	for p_v: Variant in paths:
		var p := str(p_v)
		if not FileAccess.file_exists(p):
			bad.append("%s: missing town file" % p)
			continue
		bad.append_array(check_town_source(p, FileAccess.get_file_as_string(p)))
	return bad
