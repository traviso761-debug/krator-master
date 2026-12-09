extends RefCounted
## Godot Simulation Names Adapter (`KSimNames` — GDScript twin of `core/names/40-names-sim.js` on `res://tests/names/knames.gd`).
##
## Deterministically names every simulated resident, notable, porter/hauler, party companion, and visiting/migratory
## nomad in their own ethnicity's canonical tongue (`KNames.person(culture, world, scope + ":" + id, opt)`),
## respecting:
##   - Assimilated minorities (e.g. assimilated `izani` inside `beast_riders` settlements keep `izani` naming records!),
##   - Visiting / licensed enclaves & migratory bands (`yuni` / `geomancers`, `xanadu`, `dasri`, `ashnomads`, `riders`, etc.),
##   - Household parent kinship (`father` / `mother` drawn on household heads `0` & `1` and passed to kin `2..`),
##   - Exact gender parity (`"m"` <-> `"mpfb_male"`, `"f"` <-> `"mpfb_female"`),
##   - `typed` display forms (`40-names-sim.js:21`) + `gloss` etymology meanings + `find_by_name(actors, query)`.

const KNamesCore := preload("res://tests/names/knames.gd")

static var _shared_knames: RefCounted = null


static func knames() -> RefCounted:
	if _shared_knames == null:
		var raw: Dictionary = {}
		var f := FileAccess.open("res://tests/names/names.json", FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				raw = parsed
		_shared_knames = KNamesCore.new(raw)
	return _shared_knames


static func resolve_culture(ethnicity_or_people: String, actor_id: String = "", fallback_culture: String = "riders") -> String:
	var kn: RefCounted = knames()
	var c: String = str(kn.call("culture_for", ethnicity_or_people, actor_id))
	if c != "":
		return c
	if fallback_culture != "":
		var fb: String = str(kn.call("culture_for", fallback_culture, actor_id))
		if fb != "":
			return fb
	return "riders"


static func draw_person(
	scope: String,
	actor_id: String,
	ethnicity_or_people: String,
	sex_hint: String = "",
	rank: String = "common",
	kin: Dictionary = {},
	world_seed: int = 1,
	fallback_culture: String = "riders"
) -> Dictionary:
	var kn: RefCounted = knames()
	var cult: String = resolve_culture(ethnicity_or_people, actor_id, fallback_culture)
	var sid: String = (scope + ":" + actor_id) if scope != "" else actor_id
	var opt: Dictionary = {"rank": rank if rank != "" else "common"}
	if sex_hint == "m" or sex_hint == "f":
		opt["sex"] = sex_hint
	if not kin.is_empty():
		opt["kin"] = kin
	var res: Dictionary = kn.call("person", cult, world_seed, sid, opt)
	if res.is_empty():
		return {
			"name": actor_id,
			"typed": actor_id,
			"given": actor_id,
			"gloss": "",
			"culture": cult,
			"sex": sex_hint if sex_hint != "" else "m",
			"rank": rank,
			"key": actor_id.to_lower(),
		}
	res["culture"] = cult
	return res


static func sex_from_body(body_id: String) -> String:
	if body_id.contains("female"):
		return "f"
	if body_id.contains("male"):
		return "m"
	return ""


static func body_from_sex(sex_s: String, fallback_idx: int = 0) -> String:
	if sex_s == "f":
		return "mpfb_female"
	if sex_s == "m":
		return "mpfb_male"
	return "mpfb_female" if (fallback_idx % 2 == 1) else "mpfb_male"


## Draws `father` (first adult male) and `mother` (first adult female) for a household and returns `kin` dict for children/kin.
static func make_household_kin(father_rec: Dictionary, mother_rec: Dictionary) -> Dictionary:
	var kin: Dictionary = {}
	if not father_rec.is_empty():
		kin["father"] = {"given": str(father_rec.get("given", "")), "name": str(father_rec.get("name", ""))}
	if not mother_rec.is_empty():
		kin["mother"] = {"given": str(mother_rec.get("given", "")), "name": str(mother_rec.get("name", ""))}
	return kin


static func find_by_name(actors: Array, query: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var kn: RefCounted = knames()
	var qk: String = str(kn.call("key", query))
	if qk == "":
		return out
	for a_v: Variant in actors:
		if not (a_v is Dictionary):
			continue
		var a: Dictionary = a_v
		var ak: String = str(a.get("name_key", ""))
		if ak == "":
			ak = str(kn.call("key", str(a.get("name", ""))))
		if ak.contains(qk):
			out.append(a)
	return out
