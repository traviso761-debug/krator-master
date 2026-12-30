extends RefCounted
## STRONGBOW INTERACTIVE TEXTS & VOICE (2026-12-30).
## Voice: a traveller / salvage bearer by default — dry, exact, observant, zero out-of-world jargon.
## Any premise that the player carries a messenger's dispatch from Gihon is strictly opt-in behind
## the `quest.gihon_messenger` flag (default false; wired for future quest integration).
## Carries the §10 threads (Monks' palm-polished pier, burnt hinges, washed inverted cup,
## 14 struck-out Godshearth names, King's Rope black yak hair, paymaster's stove note,
## 9 chalk rings + 10th unmarked ring).

const WHO := "Your Pack"


static func builder(zone: String) -> Script:
	var f := "res://strongbow/inside/sbi_z_%s.gd" % zone
	return load(f) if ResourceLoader.exists(f) else null


static func table(zone: String, name: String, d: Variant) -> Variant:
	var b := builder(zone)
	return b.get_script_constant_map().get(name, d) if b != null else d


static func of(zone: String) -> Array:
	var out: Array = []
	for q: Dictionary in table(zone, "NOTES", []):
		var ps: Array = q["at"] if q.has("at") else [q["p"]]
		for i in ps.size():
			var o := q.duplicate()
			o["p"] = ps[i]
			o["id"] = str(q["id"]) if ps.size() == 1 else "%s#%d" % [q["id"], i]
			out.append(o)
	return out


static func hint(zone: String, prompt: String, _at := Vector3.INF) -> Dictionary:
	return (table(zone, "HINTS", {}) as Dictionary).get(prompt, {})
