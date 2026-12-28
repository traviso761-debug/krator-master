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
## What it answers (TECH-TREE.md 6.2): `recipe(id)`, `techs(polity)` (levels expanded to ids, its cultural techs, the
## regional products it holds, the techs it keeps), `station(kind)`, `station_at(kind, power, tier)` (a placed station),
## `table()` (the effects for KTownWork.work_factor), `check()` (6.4's first four checks). `space(place, hour)` and
## `worker(c)` stay the host's: the drawn room and the citizen are town data.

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
